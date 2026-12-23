import http from 'node:http';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import crypto from 'node:crypto';
import { fileURLToPath } from 'node:url';
import { workspace, toWsl } from '../tools/workspace/client.mjs';
import { designs, whyLines } from './design.mjs';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const args = process.argv.slice(2);
const opt = (k, d) => { const i = args.indexOf(k); return i >= 0 ? args.splice(i, 2)[1] : d; };
const PORT = +opt('--port', process.env.BCL_PORT || 8790);
const BIN = opt('--bin', process.env.BENDCAD_BIN || '/home/jesse/bc/bendcad');
const PROC = opt('--proc', 'mill');
const HOME = toWsl(opt('--home', process.env.BENDCAD_HOME || path.join(os.homedir(), 'Documents', 'BendCAD')));
const FIRST = toWsl(args[0] || '');
const CACHE = '/var/tmp/bcl-live-' + crypto.createHash('sha1').update(HOME + PORT).digest('hex').slice(0, 10);
const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.css': 'text/css', '.svg': 'image/svg+xml', '.png': 'image/png', '.json': 'application/json' };
const WS = workspace(BIN), get = designs(WS, PROC, CACHE);

const FORMATS = {
  step: { name: 'STEP', ext: 'step', run: (n, f) => [['step', n, f]] },
  stl: { name: 'STL', ext: 'stl', run: (n, f, q) => [['stl', n, f, q]] },
  '3mf': { name: '3MF', ext: '3mf', run: (n, f, q) => [['3mf', n, f, q]] },
  obj: { name: 'OBJ', ext: 'obj', run: (n, f, q) => [['tess', n, f, q]] },
  dxf: { name: 'DXF drawing', ext: 'dxf', run: (n, f) => [['drawing', n, f]] },
  flat: { name: 'DXF flat pattern', ext: 'dxf', run: (n, f, q, o) => [['flat', n, o.klo || '0.33', o.khi || '0.5', f]] },
  bcad: { name: 'BendCAD solid', ext: 'bcad', run: (n, f) => [['archive', n, f]] }
};
const READS = new Set(['faces', 'edges', 'measure', 'mass', 'extrema', 'dist', 'clearance', 'interf', 'wall', 'section', 'zone', 'sens', 'threads', 'std', 'check', 'classify', 'balance', 'load', 'field', 'modes', 'spin', 'forced', 'asm', 'fasten', 'make', 'machine', 'surf', 'diag', 'pmi']);

const fail = (code, out) => Object.assign(new Error(out), { code });
const uptoOf = u => { const v = u.searchParams.get('upto'); return /^\d+$/.test(v || '') ? +v : null; };
const pathOf = d => { const p = d ? path.posix.normalize(toWsl(d.includes('/') || /^[A-Za-z]:/.test(d) ? d : `${HOME}/${d}.bcd`)) : FIRST; if (!/^\/.*\.bcd$/.test(p) && !(FIRST && p === FIRST)) throw fail(400, 'name a .bcd design'); return p; };
const inHome = name => pathOf(String(name || '').trim());
const free = async name => { const has = new Set((await WS.files('list', { dir: HOME })).items.map(i => i.name.toLowerCase())); let n = name, k = 2; while (has.has(n.toLowerCase())) n = `${name} ${k++}`; return n; };
const send = (res, code, body, type = 'application/json', more = {}) => { res.writeHead(code, { 'content-type': type, 'cache-control': 'no-store', ...more }); res.end(typeof body === 'string' || Buffer.isBuffer(body) ? body : JSON.stringify(body)); };
const body = req => new Promise(r => { const b = []; req.on('data', d => b.push(d)); req.on('end', () => r(Buffer.concat(b).toString('utf8'))); });
const tmp = ext => `${CACHE}-x${crypto.randomBytes(6).toString('hex')}.${ext}`;
const whyOf = out => { const m = out.match(/why: ([^|\n]*)(?:\| fix: ([^\n]*))?/); return m ? `${m[1].trim()}${m[2] ? `. ${m[2].trim()}` : ''}` : out.trim().split('\n').pop(); };

async function bring({ name, data }) {
  const ext = path.extname(name).toLowerCase(), base = await free(path.basename(name, path.extname(name)).replace(/[\\/:*?"<>|]/g, ' ').trim() || 'Imported');
  if (ext === '.bcd') {
    const to = inHome(base), r = await WS.files('create', { design: to, data: Buffer.from(data, 'base64').toString('utf8') });
    return r.ok ? { ok: true, name: base, path: to } : r;
  }
  if (!['.step', '.stp', '.bcad'].includes(ext)) return { ok: false, out: `BendCAD opens .bcd, .step, .stp and .bcad files, not ${ext || 'files without an extension'}` };
  const src = tmp('in'), arc = ext === '.bcad' ? src : tmp('bcad');
  await WS.files('drop', { file: src, data });
  if (ext !== '.bcad') {
    const r = await WS.side(['geom', 'step_import', src, arc], 300000);
    if (!/^wrote /m.test(r.out)) return { ok: false, out: whyOf(r.out) };
  }
  const b = await WS.read(arc), at = b ? b.toString('utf8').match(/\bB1\|\S*/) : null;
  if (!at) return { ok: false, out: 'the file holds no solid' };
  const to = inHome(base), c = await WS.files('create', { design: to });
  if (!c.ok) return c;
  const r = await get(to).kernel(['apply', `(node 1 (import 1 ${at[0]}) (intent create any any any any))`], { label: `import ${path.basename(name)}`, timeout: 300000 });
  if (/^committed/m.test(r.out)) return { ok: true, name: base, path: to };
  await WS.files('trash', { design: to });
  return { ok: false, out: whyOf(r.out) };
}

async function take(d, q) {
  const f = FORMATS[q.format];
  if (!f || !/^\d+$/.test(String(q.node))) throw fail(400, 'pick a part and a file format');
  const file = tmp(f.ext), r = await d.kernel(...f.run(String(q.node), file, String(q.quality ?? 2), q));
  if (!/^wrote |\bwrote /m.test(r.out)) return { ok: false, out: whyOf(r.out) };
  const b = await WS.read(file);
  return b ? { ok: true, data: b, out: r.out.trim().split('\n').pop(), ext: f.ext } : { ok: false, out: 'the export file could not be read' };
}

const GRADES = (() => { const m = JSON.parse(fs.readFileSync(path.join(HERE, '..', 'data', 'std', 'materials.json'), 'utf8')); return Object.entries(m.grades).map(([id, g]) => ({ id, name: g.name, spec: g.spec, page: g.page, table: g.table, basis: g.basis || '', rho: g.rho * 27679.904710191, e: g.e * 6894.757293168, nu: g.nu, fty: g.fty == null ? null : g.fty * 6.894757293168, ftu: g.ftu == null ? null : g.ftu * 6.894757293168 })); })();
const library = {
  'GET /api/grades': async () => GRADES,
  'GET /api/files': async () => WS.files('list', { dir: HOME }),
  'POST /api/files/new': async q => { const name = q.name ? String(q.name).trim() : await free('Untitled'), r = await WS.files('create', { design: inHome(name) }); return { ...r, name }; },
  'POST /api/files/copy': async q => { const name = q.name ? String(q.name).trim() : await free(`${path.basename(q.path, '.bcd')} copy`), r = await WS.files('create', { design: inHome(name), from: pathOf(q.path) }); return { ...r, name }; },
  'POST /api/files/rename': async q => WS.files('move', { design: pathOf(q.path), to: path.posix.join(path.posix.dirname(pathOf(q.path)), `${String(q.name).trim()}.bcd`) }),
  'POST /api/files/trash': async q => WS.files('trash', { design: pathOf(q.path) }),
  'POST /api/files/import': bring
};

http.createServer(async (req, res) => {
  try {
    const u = new URL(req.url, 'http://x');
    if (!/^(127\.0\.0\.1|localhost)(:\d+)?$/.test(req.headers.host || '')) return send(res, 403, 'local use only', 'text/plain');
    if (req.method === 'POST' && !/^application\/json/.test(req.headers['content-type'] || '')) return send(res, 415, 'send application/json', 'text/plain');
    const lib = library[`${req.method} ${u.pathname}`];
    if (lib) return send(res, 200, await lib(req.method === 'POST' ? JSON.parse(await body(req) || '{}') : null));
    if (u.pathname.startsWith('/api/')) {
      const d = get(pathOf(u.searchParams.get('d'))), post = req.method === 'POST', q = post ? JSON.parse(await body(req) || '{}') : null, p = u.pathname.slice(5);
      if (p === 'doc') return send(res, 200, await d.loadDoc(uptoOf(u)));
      if (post && p === 'ask') return send(res, 200, await WS.ask(d.file, q.prompt, q.context));
      if (post && p === 'reverted') return send(res, 200, await WS.reverted(d.file, +q.id));
      if (post && p === 'thumb') return send(res, 200, await WS.files('thumb', { design: d.file, png: String(q.png) }));
      if (post && p === 'query') {
        const a = (q.args || []).map(String);
        if (!READS.has(a[0]) || a.some(x => /\.(dxf|obj|step|stl|3mf)$/i.test(x))) return send(res, 400, { out: 'not a read-only query' });
        const t0 = Date.now(), r = await WS.side([d.file, ...a], q.timeout || 120000);
        return send(res, 200, { out: r.out, late: r.state === 'timeout', stale: !!r.stale, ms: Date.now() - t0 });
      }
      if (post && p === 'preview') {
        const edits = [].concat(q.edits || []);
        if (!edits.length || edits.some(e => typeof e !== 'string' || !e.startsWith('('))) return send(res, 400, { ok: false, why: ['nothing to preview'] });
        return send(res, 200, await d.preview(edits.map(e => e.replace(/\s+/g, ' ')), q.upto ?? null));
      }
      if (post && p === 'motion') {
        const edits = [].concat(q.edits || []), sets = q.sets || [];
        if (edits.some(e => !/^\(node \d+ \((rotate|move) /.test(e)) || !sets.length || sets.flat(2).some(n => !Number.isInteger(n))) return send(res, 400, { ok: false, why: ['nothing to move'] });
        return send(res, 200, await d.motion(edits, sets));
      }
      if (post && p === 'export') {
        const r = await take(d, q);
        if (!r.ok) return send(res, 422, r);
        return send(res, 200, r.data, 'application/octet-stream', { 'x-kernel': encodeURIComponent(r.out), 'x-ext': r.ext });
      }
      if (post && p === 'sketch') {
        if (q.text !== undefined && !/^\(sketch[ )]/.test(q.text)) return send(res, 400, { error: 'pass a (sketch ...) form' });
        return send(res, 200, await d.sketch(q));
      }
      if (post && p === 'edit') {
        const { edit, base, upto = null, label } = q, edits = [].concat(edit);
        if (!edits.length || edits.some(e => typeof e !== 'string' || !e.startsWith('('))) return send(res, 400, { ok: false, out: 'edit must be one s-expression' });
        const r = await d.kernel(['apply', ...edits.map(e => e.replace(/\s+/g, ' '))], { base, label, timeout: 60000 }), ok = /^committed/m.test(r.out);
        return send(res, 200, { ok, out: r.out.trim(), conflict: !!r.conflict, why: ok ? [] : whyLines(r.out), ms: r.ms, doc: await d.loadDoc(upto) });
      }
      if (post && /^(undo|redo|restore)$/.test(p)) {
        const t0 = Date.now(), r = await d.step(p, q);
        return send(res, 200, { ok: r.ok, out: r.out, why: r.ok ? [] : [r.out], ms: Date.now() - t0, doc: await d.loadDoc(q.upto ?? null) });
      }
      if (p === 'events') {
        const g = d.greet();
        res.writeHead(200, { 'content-type': 'text/event-stream', 'cache-control': 'no-store' });
        res.write(`data: ${JSON.stringify({ type: 'open', rev: g.now })}\n\n`);
        if (g.chat) res.write(g.chat);
        d.clients.add(res); res.on('close', () => d.clients.delete(res));
        return;
      }
      if (post && p === 'refine') return send(res, 200, await d.refine(uptoOf(u)));
      let m = p.match(/^mesh\/([0-9a-f]{16})-([01])\.bin$/);
      if (m) {
        const e = d.mesh(m[1]), r = e && await e.mesh[+m[2]];
        if (!r) return send(res, 404, 'no such mesh', 'text/plain');
        if (!r.ok) return send(res, 422, r.out, 'text/plain');
        return send(res, 200, r.bin, 'application/octet-stream', { 'cache-control': 'max-age=31536000, immutable' });
      }
      m = p.match(/^checks\/(\d+)$/);
      if (m) return send(res, 200, await d.checks(+m[1], u.searchParams.get('proc') || PROC));
      m = p.match(/^near\/(\d+)$/);
      if (m) return send(res, 200, await d.near(+m[1], uptoOf(u)));
      return send(res, 404, 'not found', 'text/plain');
    }
    const home = u.pathname === '/' && !u.searchParams.has('d') && !u.searchParams.has('live') && !u.searchParams.has('scene');
    const rel = home ? '/home.html' : decodeURIComponent(u.pathname === '/' ? '/index.html' : u.pathname);
    const f = path.normalize(path.join(HERE, rel));
    if (!f.startsWith(HERE) || !fs.existsSync(f) || fs.statSync(f).isDirectory()) return send(res, 404, 'not found', 'text/plain');
    return send(res, 200, fs.readFileSync(f), TYPES[path.extname(f)] || 'application/octet-stream');
  } catch (e) { send(res, e.code >= 400 && e.code < 500 ? e.code : 500, { ok: false, out: e.code >= 400 && e.code < 500 ? e.message : String(e && e.stack || e) }); }
}).listen(PORT, '127.0.0.1', () => console.log(FIRST ? `BendCAD live: http://127.0.0.1:${PORT}/?live=1  design ${FIRST}  kernel ${BIN}` : `BendCAD live: http://127.0.0.1:${PORT}/  designs ${HOME}  kernel ${BIN}`));
