import http from 'node:http';
import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { spawn } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const HOST = path.join(path.dirname(fileURLToPath(import.meta.url)), 'host.mjs');
const inWsl = bin => process.platform === 'win32' && bin.startsWith('/');
export const toWsl = p => /^[A-Za-z]:[\\/]/.test(p) ? '/mnt/' + p[0].toLowerCase() + p.slice(2).replace(/\\/g, '/') : p.replace(/\\/g, '/');
export function portsOf(bin) {
  const h = 18000 + 2 * (crypto.createHash('sha1').update(bin).digest().readUInt16BE(0) % 2000);
  const p = +(process.env.BENDCAD_HOST_PORT || h);
  return [p, +(process.env.BENDCAD_PORT || p + 1)];
}

export function workspace(bin) {
  const [port, kport] = portsOf(bin);
  let ready = null;
  const send = (method, url, body, onRes) => new Promise((res, rej) => {
    const r = http.request({ host: '127.0.0.1', port, method, path: url, agent: false, headers: { 'x-bendcad': '1', 'content-type': 'application/json' } }, onRes ? m => onRes(m, res) : m => {
      const b = [];
      m.on('data', d => b.push(d)); m.on('error', rej);
      m.on('end', () => res({ code: m.statusCode, type: m.headers['content-type'], buf: Buffer.concat(b) }));
    });
    r.on('error', rej);
    r.end(body === undefined ? undefined : JSON.stringify(body));
  });
  const hello = async () => { try { return JSON.parse((await send('GET', '/id')).buf.toString()); } catch { return null; } };
  async function boot() {
    let id = await hello();
    const code = crypto.createHash('sha1').update(fs.readFileSync(HOST)).digest('hex').slice(0, 12);
    if (id && id.bin === bin && id.code !== code) {
      try { await send('POST', '/quit', {}); } catch {}
      for (let i = 0; i < 50 && await hello(); i++) await new Promise(z => setTimeout(z, 100));
      id = await hello();
    }
    if (!id) {
      const a = [inWsl(bin) ? toWsl(HOST) : HOST, bin, String(port), String(kport)];
      const p = inWsl(bin) ? spawn('wsl.exe', ['--cd', '/', '-e', 'node', ...a], { stdio: 'ignore', detached: true, windowsHide: true }) : spawn(process.execPath, a, { stdio: 'ignore', detached: true });
      p.on('error', () => {}); p.unref();
      for (let i = 0; i < 150 && !id; i++) { await new Promise(z => setTimeout(z, 100)); id = await hello(); }
    }
    if (!id) throw new Error(`the BendCAD workspace host did not start on port ${port}`);
    if (id.bin !== bin) throw new Error(`port ${port} serves kernel ${id.bin}, not ${bin}; set BENDCAD_HOST_PORT`);
    return id;
  }
  const up = () => ready || (ready = boot().catch(e => { ready = null; throw e; }));
  async function post(url, body) {
    await up();
    try { return await send('POST', url, body); } catch (e) {
      ready = null;
      if (e.code !== 'ECONNREFUSED') throw e;
      await up();
      return send('POST', url, body);
    }
  }
  const json = async (url, body) => { const r = await post(url, body), o = JSON.parse(r.buf.toString()); if (r.code >= 400) throw new Error(o.out); return o; };
  return {
    port, kport, id: up,
    call: (args, o = {}) => json('/call', { args, ...o }),
    side: (args, timeout) => json('/side', { args, timeout }),
    undo: (design, by) => json('/undo', { design, by }),
    redo: (design, by) => json('/redo', { design, by }),
    restore: (design, rev, by) => json('/restore', { design, rev, by }),
    ask: (design, prompt, context) => json('/ask', { design, prompt, context }),
    next: (design, seconds) => json('/next', { design, seconds }),
    say: (design, id, text, done) => json('/say', { design, id, text, done }),
    reverted: (design, id) => json('/reverted', { design, id }),
    files: (op, o) => json('/files/' + op, o),
    state: design => json('/state', { design }),
    read: async file => { const r = await post('/read', { file }); return r.code === 200 ? r.buf : null; },
    watch(design, fn) {
      let stop = false, cur = null;
      const loop = async () => {
        while (!stop) {
          try {
            await up();
            await send('GET', '/events?design=' + encodeURIComponent(design), undefined, (m, done) => {
              cur = m; let buf = '';
              m.setEncoding('utf8');
              m.on('data', d => { buf += d; let i; while ((i = buf.indexOf('\n\n')) >= 0) { fn(JSON.parse(buf.slice(6, i))); buf = buf.slice(i + 2); } });
              m.on('close', done); m.on('error', done);
            });
          } catch {}
          ready = null;
          if (!stop) await new Promise(z => setTimeout(z, 300));
        }
      };
      loop();
      return () => { stop = true; if (cur) cur.destroy(); };
    }
  };
}
