import http from 'node:http';
import net from 'node:net';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import crypto from 'node:crypto';
import { spawn } from 'node:child_process';

const [BIN, PORT, KPORT] = [process.argv[2], +process.argv[3], +process.argv[4]];
const IDLE = +(process.env.BENDCAD_IDLE_MS || 1800000);
const STATE = path.join(process.env.XDG_STATE_HOME || path.join(os.homedir(), '.local', 'state'), 'bendcad');
const REQ = fs.mkdtempSync(path.join(os.tmpdir(), 'bcw-'));
const LONG = new Set(['modes', 'spin', 'forced', 'load', 'field', 'machine', 'wall']);
const KEEP = 500;
const CODE = crypto.createHash('sha1').update(fs.readFileSync(process.argv[1])).digest('hex').slice(0, 12);
const sha = b => crypto.createHash('sha1').update(b).digest('hex').slice(0, 12);
const stamp = () => { const p = fs.realpathSync(BIN), s = fs.statSync(p); return `${p}:${s.mtimeMs}:${s.size}`; };
const sleep = ms => new Promise(r => setTimeout(r, ms));

let kernel = null, built = '', seq = 0, last = Date.now(), chain = Promise.resolve();
const docs = new Map(), sides = new Set();
const locked = f => { const r = chain.then(f, f); chain = r.catch(() => {}); return r; };

function start() {
  const now = stamp();
  if (kernel && built === now) return;
  if (kernel) kernel.kill('SIGKILL');
  built = now;
  const k = spawn(BIN, ['serve', String(KPORT)], { stdio: 'ignore' });
  k.on('exit', () => { if (kernel === k) kernel = null; });
  k.on('error', () => { if (kernel === k) kernel = null; });
  kernel = k;
}
const ask = file => new Promise(res => {
  const s = net.connect(KPORT, '127.0.0.1');
  let out = '', up = false;
  s.setEncoding('utf8');
  s.on('connect', () => { up = true; s.write(file + '\n'); });
  s.on('data', d => { out += d; });
  s.on('error', () => {});
  s.on('close', () => res({ up, out }));
});
function direct(args, timeout, ephemeral) {
  return new Promise(res => {
    const p = spawn(BIN, args, { stdio: ['ignore', 'pipe', 'pipe'] }), out = [];
    const job = { p, design: args[0], ephemeral, stopped: false };
    let late = false;
    sides.add(job);
    const t = timeout ? setTimeout(() => { late = true; p.kill('SIGKILL'); }, timeout) : null;
    p.stdout.on('data', d => out.push(d)); p.stderr.on('data', d => out.push(d));
    p.on('error', e => out.push(Buffer.from(String(e))));
    p.on('close', (code, signal) => {
      clearTimeout(t); sides.delete(job);
      res({ out: Buffer.concat(out).toString('utf8'), status: code, state: late ? 'timeout' : signal ? 'signal' : 'exit', signal: signal || null, stale: job.stopped });
    });
  });
}
async function served(args, timeout) {
  start();
  const file = path.join(REQ, `${++seq}.req`), k = kernel;
  fs.writeFileSync(file, [...args, '<<end>>'].join('\n') + '\n');
  let late = false;
  const t = timeout ? setTimeout(() => { late = true; k.kill('SIGKILL'); }, timeout) : null;
  try {
    for (let i = 0; i < 600 && kernel === k; i++) {
      const r = await ask(file);
      if (r.up) return r.out !== '' ? { out: r.out, status: 0, state: 'exit', signal: null } : { out: '', status: null, state: late ? 'timeout' : 'signal', signal: 'server-closed' };
      await sleep(50);
    }
    return { out: '', status: null, state: 'signal', signal: 'server-unreachable' };
  } finally { clearTimeout(t); fs.rmSync(file, { force: true }); }
}

const read = f => { try { return fs.readFileSync(f); } catch { return null; } };
function put(file, data) {
  const t = `${file}.${process.pid}.tmp`;
  fs.writeFileSync(t, data);
  if (fs.existsSync(file)) fs.chmodSync(t, fs.statSync(file).mode);
  fs.renameSync(t, file);
}
function open(design) {
  let file = path.resolve(design);
  try { file = fs.realpathSync(file); } catch {}
  let d = docs.get(file);
  if (!d) {
    const dir = path.join(STATE, sha(file));
    d = { file, dir, cur: -1, items: [], subs: new Set(), poll: null, turns: [], heard: 0 };
    const j = read(path.join(dir, 'index.json'));
    if (j) try { const o = JSON.parse(j); d.cur = o.cur; d.items = o.items; } catch {}
    const t = read(path.join(dir, 'chat.json'));
    if (t) try { d.turns = JSON.parse(t).map(x => x.state === 'working' ? { ...x, state: 'waiting' } : x); } catch {}
    docs.set(file, d);
  }
  return d;
}
const view = d => ({ design: d.file, rev: d.cur >= 0 ? d.items[d.cur].rev : null, cur: d.cur, undo: d.cur > 0 ? d.items[d.cur].label : null, redo: d.cur + 1 < d.items.length ? d.items[d.cur + 1].label : null, history: d.items });
const save = d => put(path.join(d.dir, 'index.json'), JSON.stringify({ design: d.file, cur: d.cur, items: d.items }));
function tell(d, type, extra) {
  for (const j of sides) if (j.ephemeral && open(j.design) === d) { j.stopped = true; j.p.kill('SIGKILL'); }
  const m = `data: ${JSON.stringify({ type, ...view(d), ...extra })}\n\n`;
  for (const s of d.subs) s.write(m);
}
function sync(d, label, by) {
  const b = read(d.file);
  if (!b) return false;
  const rev = sha(b);
  if (d.cur >= 0 && d.items[d.cur].rev === rev) return false;
  const first = d.cur < 0;
  fs.mkdirSync(d.dir, { recursive: true });
  fs.writeFileSync(path.join(d.dir, rev + '.bcd'), b);
  d.items = [...d.items.slice(0, d.cur + 1), { rev, label: first ? 'opened' : label, by, at: new Date().toISOString() }];
  if (d.items.length > KEEP) d.items = d.items.slice(-KEEP);
  d.cur = d.items.length - 1;
  const used = new Set(d.items.map(i => i.rev + '.bcd'));
  for (const f of fs.readdirSync(d.dir)) if (f.endsWith('.bcd') && !used.has(f)) fs.rmSync(path.join(d.dir, f));
  save(d);
  if (!first) tell(d, 'change', { label, by });
  return true;
}
function jump(d, i, by) {
  sync(d, 'edited outside the workspace', 'file');
  const it = d.items[i], b = it && read(path.join(d.dir, it.rev + '.bcd'));
  if (!b) return { ok: false, out: 'nothing to restore', ...view(d) };
  put(d.file, b);
  d.cur = i; save(d);
  tell(d, 'change', { label: `restored: ${it.label}`, by });
  return { ok: true, out: `restored ${it.rev}`, ...view(d) };
}
const step = (design, k, by) => locked(async () => {
  const d = open(design);
  sync(d, 'edited outside the workspace', 'file');
  const i = d.cur + k;
  if (i < 0 || i >= d.items.length) return { ok: false, out: k < 0 ? 'nothing to undo' : 'nothing to redo', ...view(d) };
  return jump(d, i, by);
});
const restore = (design, rev, by) => locked(async () => {
  const d = open(design);
  sync(d, 'edited outside the workspace', 'file');
  if (d.cur >= 0 && d.items[d.cur].rev === rev) return { ok: true, out: `already at ${rev}`, ...view(d) };
  const b = /^[0-9a-f]{12}$/.test(rev) && read(path.join(d.dir, rev + '.bcd'));
  if (!b) return { ok: false, out: `no snapshot ${rev}`, ...view(d) };
  put(d.file, b);
  sync(d, `reverted to ${rev}`, by);
  return { ok: true, out: `restored ${rev}`, ...view(d) };
});
const NAME = /^[^\\/:*?"<>|\x00-\x1f]{1,120}\.bcd$/;
const files = {
  list: ({ dir }) => {
    fs.mkdirSync(dir, { recursive: true });
    const items = fs.readdirSync(dir).filter(f => f.endsWith('.bcd')).map(f => {
      const p = path.join(dir, f), s = fs.statSync(p), t = String(read(p) || ''), th = path.join(STATE, sha(fs.realpathSync(p)), 'thumb.png');
      return { name: f.slice(0, -4), path: p, at: s.mtimeMs, nodes: (t.match(/^\(node /gm) || []).length, parts: (t.match(/^\(part /gm) || []).length, thumb: fs.existsSync(th) ? 'data:image/png;base64,' + fs.readFileSync(th).toString('base64') : null };
    });
    return { ok: true, dir, items: items.sort((a, b) => b.at - a.at) };
  },
  create: ({ design, from, data }) => {
    if (!NAME.test(path.basename(design))) return { ok: false, out: 'that name cannot be used for a file' };
    if (fs.existsSync(design)) return { ok: false, out: `${path.basename(design, '.bcd')} already exists` };
    const b = from ? read(from) : Buffer.from(data || '(bendcad 1)\n');
    if (!b) return { ok: false, out: `no file ${from}` };
    fs.mkdirSync(path.dirname(design), { recursive: true });
    fs.writeFileSync(design, b, { flag: 'wx' });
    return { ok: true, path: design };
  },
  move: ({ design, to }) => {
    if (!NAME.test(path.basename(to))) return { ok: false, out: 'that name cannot be used for a file' };
    if (fs.existsSync(to)) return { ok: false, out: `${path.basename(to, '.bcd')} already exists` };
    if (!fs.existsSync(design)) return { ok: false, out: `no file ${design}` };
    const d = open(design), had = fs.existsSync(d.dir), key = d.file;
    fs.mkdirSync(path.dirname(to), { recursive: true });
    fs.renameSync(d.file, to);
    docs.delete(key);
    d.file = fs.realpathSync(to);
    const dir = path.join(STATE, sha(d.file));
    if (had) { fs.rmSync(dir, { recursive: true, force: true }); fs.renameSync(d.dir, dir); }
    d.dir = dir; docs.set(d.file, d);
    if (had) save(d);
    return { ok: true, path: d.file };
  },
  thumb: ({ design, png }) => {
    const d = open(design);
    fs.mkdirSync(d.dir, { recursive: true });
    put(path.join(d.dir, 'thumb.png'), Buffer.from(png, 'base64'));
    return { ok: true };
  },
  scratch: ({ design, file }) => {
    if (!file.startsWith('/var/tmp/bcl-live-') && !file.startsWith(path.join(os.tmpdir(), 'bcl-live-'))) return { ok: false, out: 'outside the mesh cache' };
    const b = read(design);
    if (!b) return { ok: false, out: `no file ${design}` };
    fs.writeFileSync(file, b);
    return { ok: true };
  },
  drop: ({ file, data }) => {
    if (!file.startsWith('/var/tmp/bcl-live-') && !file.startsWith(path.join(os.tmpdir(), 'bcl-live-'))) return { ok: false, out: 'outside the mesh cache' };
    fs.writeFileSync(file, Buffer.from(data, 'base64'));
    return { ok: true };
  }
};
files.trash = ({ design }) => files.move({ design, to: path.join(path.dirname(design), '.trash', `${path.basename(design, '.bcd')} ${new Date().toISOString().slice(0, 19).replace(/[T:]/g, '-')}.bcd`) });
const waiters = new Set();
const chatOf = d => ({ turns: d.turns.map(({ context, ...t }) => t), agents: [...waiters].filter(w => !w.d || w.d === d).length || (Date.now() - d.heard < 60000 || d.turns.some(t => t.state === 'working') ? 1 : 0) });
function gossip(d) {
  fs.mkdirSync(d.dir, { recursive: true });
  put(path.join(d.dir, 'chat.json'), JSON.stringify(d.turns.slice(-100)));
  const m = `data: ${JSON.stringify({ type: 'chat', ...chatOf(d) })}\n\n`;
  for (const s of d.subs) s.write(m);
}
function deal() {
  for (const w of waiters) for (const d of w.d ? [w.d] : docs.values()) {
    const t = d.turns.find(x => x.state === 'waiting');
    if (!t) continue;
    waiters.delete(w); clearTimeout(w.t);
    t.state = 'working'; t.rev0 = view(d).rev; d.heard = Date.now();
    w.done({ design: d.file, id: t.id, prompt: t.prompt, context: t.context });
    gossip(d);
    break;
  }
}
const tellAll = w => { for (const d of w.d ? [w.d] : docs.values()) { d.heard = waiters.size ? Date.now() : d.heard; gossip(d); } };
const turnOf = q => { const d = open(q.design); return [d, d.turns.find(t => t.id === q.id)]; };
const verbOf = args => { const i = args[1] === '--max-nodes' ? 3 : 1; return args[i]; };
async function call({ args, timeout = 0, by = 'agent', label, base, turn }) {
  const geom = args[0] === 'geom', verb = verbOf(args);
  if (!geom && LONG.has(verb)) { await chain; return direct(args, timeout, false); }
  return locked(async () => {
    const d = geom ? null : open(args[0]);
    if (d) sync(d, 'edited outside the workspace', 'file');
    if (d && base && view(d).rev !== base) return { out: `rejected: the design changed to ${view(d).rev} after this edit was started`, status: 1, state: 'exit', signal: null, conflict: true, ...view(d) };
    const plain = geom || verb === 'new' || args[1] === '--max-nodes' || args.some(a => a.includes('\n'));
    const r = await (plain ? direct(args, timeout, false) : served(args, timeout));
    if (d) { r.changed = verb === 'apply' || verb === 'new' ? sync(d, label || [verb, ...args.slice(2)].join(' ').slice(0, 300), by) : sync(d, 'edited outside the workspace', 'file'); Object.assign(r, view(d)); }
    const t = d && turn && d.turns.find(x => x.id === turn && x.state === 'working');
    if (t) {
      const ok = r.status === 0 && !/^error|^node \d+: error|^rejected/m.test(r.out);
      if (verb === 'apply' || !ok) { t.steps.push({ verb, ok, text: ok ? args.slice(2).join(' ').slice(0, 400) : (r.out.match(/why: ([^|]*)/) || [, r.out])[1].trim().slice(0, 400), rev: r.rev }); }
      if (r.changed && by === 'agent') { t.rev1 = r.rev; for (const m of args.slice(2).join(' ').matchAll(/\(node (\d+)/g)) if (!t.nodes.includes(+m[1])) t.nodes.push(+m[1]); }
      gossip(d);
    }
    return r;
  });
}

const body = req => new Promise(r => { const b = []; req.on('data', x => b.push(x)); req.on('end', () => r(Buffer.concat(b).toString('utf8'))); });
const send = (res, code, o) => { res.writeHead(code, { 'content-type': 'application/json' }); res.end(JSON.stringify(o)); };
const server = http.createServer(async (req, res) => {
  last = Date.now();
  if (req.headers['x-bendcad'] !== '1') return send(res, 403, { ok: false, out: 'missing x-bendcad header' });
  try {
    const u = new URL(req.url, 'http://x');
    if (u.pathname === '/id') return send(res, 200, { bin: BIN, kernel: stamp().split(':')[0], stamp: stamp(), code: CODE, pid: process.pid });
    if (u.pathname === '/events') {
      const d = open(u.searchParams.get('design'));
      await locked(async () => sync(d, 'edited outside the workspace', 'file'));
      res.writeHead(200, { 'content-type': 'text/event-stream', 'cache-control': 'no-store' });
      res.write(`data: ${JSON.stringify({ type: 'open', ...view(d) })}\n\n`);
      res.write(`data: ${JSON.stringify({ type: 'chat', ...chatOf(d) })}\n\n`);
      d.subs.add(res);
      if (!d.poll) { d.poll = () => locked(async () => sync(d, 'edited outside the workspace', 'file')); fs.watchFile(d.file, { interval: 200 }, d.poll); }
      res.on('close', () => { d.subs.delete(res); last = Date.now(); if (!d.subs.size) { fs.unwatchFile(d.file, d.poll); d.poll = null; } });
      return;
    }
    if (req.method !== 'POST') return send(res, 404, { ok: false, out: 'not found' });
    const q = JSON.parse(await body(req));
    if (u.pathname === '/call') return send(res, 200, await call({ ...q, args: q.args.map(String) }));
    if (u.pathname === '/side') { await chain; return send(res, 200, await direct(q.args.map(String), q.timeout || 0, true)); }
    if (u.pathname === '/undo') return send(res, 200, await step(q.design, -1, q.by || 'agent'));
    if (u.pathname === '/redo') return send(res, 200, await step(q.design, 1, q.by || 'agent'));
    if (u.pathname === '/restore') return send(res, 200, await restore(q.design, String(q.rev), q.by || 'agent'));
    if (u.pathname === '/state') return send(res, 200, await locked(async () => { const d = open(q.design); sync(d, 'edited outside the workspace', 'file'); return view(d); }));
    if (u.pathname === '/ask') {
      const d = open(q.design), prompt = String(q.prompt || '').trim().slice(0, 8000);
      if (!prompt) return send(res, 400, { ok: false, out: 'empty prompt' });
      const t = { id: Math.max(0, ...d.turns.map(x => x.id)) + 1, at: new Date().toISOString(), prompt, context: q.context || {}, state: 'waiting', steps: [], nodes: [], reply: '', rev0: null, rev1: null, reverted: false };
      d.turns.push(t); gossip(d); deal();
      return send(res, 200, { ok: true, id: t.id });
    }
    if (u.pathname === '/next') {
      const w = { d: q.design ? open(q.design) : null, done: o => send(res, 200, o) };
      w.t = setTimeout(() => { waiters.delete(w); w.done({}); tellAll(w); }, Math.min(600, Math.max(1, +q.seconds || 50)) * 1000);
      waiters.add(w); res.on('close', () => { if (waiters.delete(w)) { clearTimeout(w.t); tellAll(w); } });
      tellAll(w); return deal();
    }
    if (u.pathname === '/say') {
      const [d, t] = turnOf(q);
      if (!t) return send(res, 404, { ok: false, out: `no request ${q.id}` });
      t.reply = String(q.text || '').slice(0, 20000); d.heard = Date.now(); if (q.done !== false) t.state = 'done';
      gossip(d); return send(res, 200, { ok: true, out: 'shown' });
    }
    if (u.pathname === '/reverted') { const [d, t] = turnOf(q); if (t) { t.reverted = true; gossip(d); } return send(res, 200, { ok: !!t }); }
    if (u.pathname.startsWith('/files/') && Object.hasOwn(files, u.pathname.slice(7))) return send(res, 200, await locked(async () => files[u.pathname.slice(7)](q)));
    if (u.pathname === '/quit') { send(res, 200, { ok: true }); return void chain.then(() => setTimeout(() => quit(0), 50)); }
    if (u.pathname === '/read') {
      const f = path.resolve(q.file);
      if (!f.startsWith('/var/tmp/bcl-live-') && !f.startsWith(path.join(os.tmpdir(), 'bcl-live-'))) return send(res, 403, { ok: false, out: 'outside the mesh cache' });
      const b = read(f);
      if (!b) return send(res, 404, { ok: false, out: `no file ${f}` });
      res.writeHead(200, { 'content-type': 'application/octet-stream' }); return res.end(b);
    }
    send(res, 404, { ok: false, out: 'not found' });
  } catch (e) { send(res, 500, { ok: false, out: String(e && e.stack || e) }); }
});
function quit(code) {
  for (const j of sides) j.p.kill('SIGKILL');
  if (kernel) kernel.kill('SIGKILL');
  fs.rmSync(REQ, { recursive: true, force: true });
  process.exit(code);
}
for (const f of (fs.existsSync('/var/tmp') ? fs.readdirSync('/var/tmp') : [])) if (f.startsWith('bcl-live-')) { const p = path.join('/var/tmp', f); try { if (Date.now() - fs.statSync(p).mtimeMs > 86400000) fs.rmSync(p, { recursive: true }); } catch {} }
for (const s of ['SIGINT', 'SIGTERM', 'SIGHUP']) process.on(s, () => quit(0));
server.on('error', e => { console.error(String(e)); quit(1); });
server.requestTimeout = 0;
server.listen(PORT, '127.0.0.1', () => { console.log(`BendCAD workspace 127.0.0.1:${PORT} kernel ${BIN}`); });
setInterval(() => { if (![...docs.values()].some(d => d.subs.size) && !sides.size && Date.now() - last > IDLE) chain.then(() => quit(0)); }, 1000).unref();
