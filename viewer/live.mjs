import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import { fileURLToPath } from 'node:url';
import { parse, encode } from './mesh-worker.js';
import { workspace, toWsl } from '../tools/workspace/client.mjs';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const args = process.argv.slice(2);
const opt = (k, d) => { const i = args.indexOf(k); return i >= 0 ? args.splice(i, 2)[1] : d; };
const PORT = +opt('--port', process.env.BCL_PORT || 8790);
const BIN = opt('--bin', process.env.BENDCAD_BIN || '/home/jesse/bc/bendcad');
const PROC = opt('--proc', 'mill');
const DESIGN = toWsl(args[0] || '');
if (!DESIGN) { console.error('usage: node viewer/live.mjs DESIGN.bcd [--port N] [--bin KERNEL] [--proc mill|lathe|fdm|sla]'); process.exit(2); }
const CACHE = '/var/tmp/bcl-live-' + crypto.createHash('sha1').update(DESIGN + PORT).digest('hex').slice(0, 10);
const PRIM = new Set(['plane', 'sketch', 'prism', 'box', 'cylinder', 'revolve', 'cone', 'sphere', 'torus', 'import', 'flat', 'naca4', 'blade', 'loft', 'loft-open', 'sweep', 'sweep-open', 'patch']);
const BOOL = new Set(['union', 'difference', 'intersection']);
const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.css': 'text/css', '.svg': 'image/svg+xml', '.png': 'image/png', '.json': 'application/json' };

const WS = workspace(BIN);
let gen = 0, now = null;
const clients = new Set();
const kernel = async (args, o) => { const t0 = Date.now(), r = await WS.call([DESIGN, ...args], { by: 'person', ...o }); r.ms = Date.now() - t0; return r; };
const NEAR = 1, CAP = 20;
const kernelIf = async (g, ...a) => {
  if (g !== gen) return { skipped: true, out: '', ms: 0 };
  const t0 = Date.now(), r = await WS.side([DESIGN, ...a], CAP * 1000);
  return { out: r.out, late: r.state === 'timeout', skipped: r.stale, ms: Date.now() - t0 };
};

function parseShow(txt, upto) {
  const params = [], nodes = [];
  for (const ln of txt.split('\n')) {
    let m = ln.match(/^\(param (\d+) (\S+) (\S+) (\S+) (\S+)(?: (\S+))?\)$/);
    if (m) { params.push({ id: +m[1], name: m[2], value: m[3], lo: m[4], hi: m[5], cls: m[6] || null }); continue; }
    m = ln.match(/^\(node (\d+) \((\S+)(.*)\)$/);
    if (m) nodes.push({ id: +m[1], op: m[2], text: ln });
  }
  const byId = new Map(nodes.map(n => [n.id, n])), used = new Set();
  for (const n of nodes) {
    const t = n.text.replace(/ \(intent [^()]*\)\)$/, ''), head = PRIM.has(n.op) ? null : t.match(/^\(node \d+ \(\S+ (\d+)(?: (\d+))?/);
    const base = head ? [head[1], ...(BOOL.has(n.op) && head[2] ? [head[2]] : [])] : [];
    const more = [...t.matchAll(/\((?:face|edge|plane|sketch) (?:offset |angle )?(\d+)(?=[\s)])|\bn(\d+)\./g)].map(m => m[1] || m[2]);
    const own = n.op === 'plane' && (t.match(/\(plane (?:offset|angle) (\d+)/) || [])[1];
    const known = xs => [...new Set(xs.map(Number))].filter(x => x !== n.id && byId.has(x));
    n.base = known(own ? [own] : base); n.refs = known([...n.base, ...more]);
  }
  const root = n => n.op === 'move' || n.op === 'rotate' ? root(byId.get(n.base[0]) || { op: '' }) : n.op;
  for (const n of nodes) n.flat = ['plane', 'sketch'].includes(root(n));
  const cut = upto == null ? nodes.length : nodes.findIndex(n => n.id === upto) + 1 || nodes.length;
  used.clear();
  for (const n of nodes.slice(0, cut)) if (n.op !== 'plane') n.base.forEach(x => used.add(x));
  return { upto: cut < nodes.length ? upto : null, params, nodes, parts: nodes.slice(0, cut).filter(n => !n.flat && !used.has(n.id)).map(n => n.id) };
}
function parseEval(txt) {
  const r = {};
  for (const ln of txt.split('\n')) {
    const m = ln.match(/^node (\d+): (\S+)(.*)$/);
    if (!m) continue;
    const e = { status: m[2], line: ln.trim() };
    const v = ln.match(/volume=\[(\S+), (\S+)\]/), b = ln.match(/bbox=\[(\S+), (\S+)\]x\[(\S+), (\S+)\]x\[(\S+), (\S+)\]/);
    const a = ln.match(/ area=\[(\S+), (\S+)\]/);
    if (v) e.volume = [+v[1], +v[2]];
    if (a) e.area = [+a[1], +a[2]];
    if (b) e.bbox = b.slice(1).map(Number);
    const k = ln.match(/ vertices=.* solids=(\d+)/); if (k) e.solids = +k[1];
    const w = ln.match(/why: ([^|]*)/); if (w) e.why = w[1].trim();
    r[+m[1]] = e;
  }
  return r;
}
const segs = out => {
  const p = out.split(/^== (.*)$/m), r = [];
  for (let i = 1; i < p.length; i += 2) r.push(p[i + 1].replace(/^batch done\s*$/m, '').trim());
  return r;
};
const batch = (...vs) => kernel(['batch', ...vs.flatMap((v, i) => i ? ['::', ...v] : v)]);
const vec = t => t.slice(1, -1).split(',').map(Number);
function parseFaces(txt) {
  const r = [];
  for (const ln of txt.split('\n')) {
    const m = ln.match(/^(\S+) (\S+) loops=(\d+)(.*)$/);
    if (!m) continue;
    const f = { name: m[1], kind: m[2], loops: +m[3] }, t = m[4];
    const fr = t.match(/frame o=(\S+) x=(\S+) y=(\S+) n=(\S+)/), ax = t.match(/axis o=(\S+) d=(\S+)/), ra = t.match(/radius=\[(\S+), (\S+)\]/);
    if (fr) f.frame = { o: vec(fr[1]), x: vec(fr[2]), y: vec(fr[3]), n: vec(fr[4]) };
    if (ax) f.axis = { o: vec(ax[1]), d: vec(ax[2]) };
    if (ra) f.radius = [+ra[1], +ra[2]];
    const side = t.match(/\b(concave|convex)\b/); if (side) f.side = side[1];
    r.push(f);
  }
  return r;
}
function parseEdges(txt) {
  const r = [];
  for (const ln of txt.split('\n')) {
    const m = ln.match(/^e(\d+) (\(edge \d+ (\S+) (\S+)\)) (\S+) len=(\S+) (\S+)(?: deg=(\S+))?/);
    if (m) r.push({ id: +m[1], sel: m[2], a: m[3], b: m[4], kind: m[5], len: +m[6], sense: m[7], deg: m[8] === undefined ? null : +m[8] });
  }
  return r;
}
let last = null;
const docs = new Map(), loads = new Map();
const store = new Map();
const kbuild = WS.id().then(i => i.stamp);
async function keysOf(d) {
  const lines = d.text.split('\n').filter(Boolean), byId = new Map(d.nodes.map(n => [n.id, n])), prm = new Map(d.params.map(p => [p.name, `${p.value} ${p.lo} ${p.hi} ${p.cls}`]));
  const other = lines.filter(l => !/^\((node|param|part|assembly) /.test(l)).join('\n') + await kbuild;
  return new Map(d.parts.map(id => {
    const seen = new Set(), used = new Set(), todo = [id];
    while (todo.length) {
      const n = todo.pop();
      if (seen.has(n)) continue;
      seen.add(n);
      for (const t of byId.get(n).text.match(/[A-Za-z_][\w.-]*/g) || []) if (prm.has(t)) used.add(t);
      todo.push(...byId.get(n).refs);
    }
    const h = crypto.createHash('sha1').update(other);
    for (const n of [...seen].sort((a, b) => a - b)) h.update(byId.get(n).text);
    for (const p of [...used].sort()) h.update(p + prm.get(p));
    return [id, h.digest('hex').slice(0, 16)];
  }));
}
const fileOf = (key, q) => `${CACHE}-${key}-${q}.obj`;
const meshOf = async (f, t) => {
  if (!/^wrote /.test(t)) return { ok: false, out: t };
  const b = await WS.read(f);
  return b ? { ok: true, bin: Buffer.from(encode(parse(b.toString('latin1'))).buffer) } : { ok: false, out: `the mesh file ${f} is gone` };
};
async function build(upto) {
  const s = await kernel(['show']);
  if (last && last.rev !== s.rev) docs.clear();
  const had = docs.get(upto);
  if (had) return Object.assign(had, { history: hist(s) });
  const d = parseShow(s.out, upto);
  Object.assign(d, { rev: s.rev, text: s.out, file: DESIGN, name: path.basename(DESIGN, '.bcd'), proc: PROC, history: hist(s) });
  const keys = await keysOf(d), todo = [...new Set(d.parts)].filter(id => !store.has(keys.get(id)));
  const known = last && last.rev === d.rev;
  const b = known && !todo.length ? { rev: d.rev, out: '', ms: 0 } : await batch([known ? 'show' : 'eval'], ...todo.flatMap(id => [['tess', String(id), fileOf(keys.get(id), 0), '0'], ['faces', String(id), '-f'], ['edges', String(id)]]));
  if (b.rev !== d.rev) return build(upto);
  const sg = segs(b.out), ev = known ? last.ev : parseEval(sg[0] || '');
  d.eval_ms = b.ms;
  for (const n of d.nodes) Object.assign(n, ev[n.id] || { status: 'unknown' });
  todo.forEach((id, i) => {
    const k = keys.get(id), t = sg[3 * i + 1] || b.out.trim();
    store.set(k, { node: id, mesh: [meshOf(fileOf(k, 0), t), null], faces: parseFaces(sg[3 * i + 2] || ''), edges: parseEdges(sg[3 * i + 3] || '') });
  });
  d.keys = {}; d.faces = {}; d.edges = {};
  for (const id of d.parts) { const k = keys.get(id), e = store.get(k); store.delete(k); store.set(k, e); d.keys[id] = k; d.faces[id] = e.faces; d.edges[id] = e.edges; }
  for (const k of [...store.keys()].slice(0, Math.max(0, store.size - 600))) store.delete(k);
  last = { rev: d.rev, ev };
  docs.set(upto, d);
  return d;
}
const uptoOf = u => { const v = u.searchParams.get('upto'); return /^\d+$/.test(v || '') ? +v : null; };
const loadDoc = upto => loads.get(upto) || (loads.set(upto, build(upto).finally(() => loads.delete(upto))), loads.get(upto));
const hist = s => ({ undo: s.undo, redo: s.redo, cur: s.cur - Math.max(0, (s.history || []).length - 60), items: (s.history || []).slice(-60) });
async function refine(upto) {
  const d = await loadDoc(upto), todo = d.parts.filter(id => { const e = store.get(d.keys[id]); return e && !e.mesh[1]; });
  if (todo.length) {
    const r = await WS.side([DESIGN, 'batch', ...todo.flatMap((id, i) => [...(i ? ['::'] : []), 'tess', String(id), fileOf(d.keys[id], 1), (d.faces[id] || []).length > 200 ? '1' : '2'])], 600000);
    if (r.stale || last.rev !== d.rev) return { rev: d.rev, stale: true, keys: [] };
    const sg = segs(r.out);
    todo.forEach((id, i) => { const e = store.get(d.keys[id]); if (e && /^wrote /.test(sg[i] || '')) e.mesh[1] = meshOf(fileOf(d.keys[id], 1), sg[i]); });
  }
  return { rev: d.rev, stale: false, keys: d.parts.filter(id => store.get(d.keys[id])?.mesh[1]).map(id => d.keys[id]) };
}
let chat = null;
WS.watch(DESIGN, m => {
  if (m.type === 'chat') { chat = `data: ${JSON.stringify(m)}\n\n`; for (const c of clients) c.write(chat); return; }
  if (now === m.rev && m.type === 'open') return;
  now = m.rev; gen++;
  const t = `data: ${JSON.stringify({ type: m.type, rev: m.rev, label: m.label || '', by: m.by || '', history: hist(m) })}\n\n`;
  for (const c of clients) c.write(t);
});
const statusOf = ln => (ln.match(/status=(pass|fail|not-analyzed)$/) || [])[1];
const ivs = t => [...t.matchAll(/\[(\S+), (\S+)\]/g)].map(x => [+x[1], +x[2]]);
function parseMass(txt) {
  const mo = txt.match(/^moments (.*) status=(\S+) method=(\S+)$/m), ma = txt.match(/^material (\S+) density=(\S+) cte=(\S+) mass=\[(\S+), (\S+)\] kg status=(\S+)$/m);
  const c = mo ? ivs(mo[1].slice(mo[1].indexOf('centroid'), mo[1].indexOf('inertia-centroid'))) : [];
  return { centroid: c.length === 3 ? c : null, cstatus: mo ? mo[2] : 'not-analyzed', method: mo ? mo[3] : '',
    material: ma ? { grade: ma[1], density: +ma[2], cte: +ma[3], mass: [+ma[4], +ma[5]], status: ma[6] } : null };
}
async function checks(node, proc) {
  const n = String(node), b = await batch(['mass', n, '0'], ['check', n], ['std', n], ['make', n, proc]);
  const sg = segs(b.out), [k, c, s, m] = [0, 1, 2, 3].map(i => sg[i] === undefined ? b.out.trim() : sg[i]);
  const ok = /^ok:/.test(c);
  const std = s.split('\n').filter(l => /^std (hole|groove|key|thread)/.test(l) || /status=/.test(l)).map(l => ({ text: l.trim(), status: (l.match(/status=(\S+)/) || [])[1] }));
  const mk = m.split('\n').filter(l => /^make (face|corner)/.test(l)).map(l => ({ text: l.trim(), status: statusOf(l.trim()) }));
  const verdict = (m.match(/^verdict (\S+)/m) || [])[1] || 'refused';
  return { node, proc, ms: b.ms, mass: parseMass(k), check: { status: ok ? 'pass' : 'fail', text: c.split('\n')[0] },
    std: { lines: std, summary: (s.match(/^std node .*$/m) || [''])[0] },
    make: { verdict, lines: mk, summary: (m.match(/^make node \d+: .*$/m) || [''])[0], head: mk.length ? '' : m.slice(0, 300) } };
}
const boxGap = (a, b) => Math.max(0, b[0] - a[1], a[0] - b[1], b[2] - a[3], a[2] - b[3], b[4] - a[5], a[4] - b[5]);
function parseClear(out, late) {
  const m = out.match(/^clearance \[(\S+), (\S+)\] (\S+)(.*)$/m);
  if (m) return { kind: /state=inside/.test(m[4]) ? 'inside' : 'clearance', lo: +m[1], hi: +m[2], status: m[3], text: m[0] };
  const z = out.match(/^clearance 0 status=(\S+) state=(\S+)$/m);
  if (z) return { kind: z[2], lo: 0, hi: 0, status: z[1], text: z[0] };
  if (late) return { kind: 'timeout', status: 'not-analyzed', text: `no answer in ${CAP} s` };
  return { kind: 'error', status: 'not-analyzed', text: out.trim().split('\n').pop() };
}
function parseSolve(t) {
  const h = t.match(/^sketch status=(\S+)(?: dof=(\d+) red=\[([^\]]*)\])?/m), ids = t.match(/ids=\[([^\]]*)\]/), pts = {}, vars = {}, L = x => (x || '').split(',').filter(Boolean).map(Number);
  for (const m of t.matchAll(/^pt (\S+) (\S+) (\S+)/gm)) pts[m[1]] = [+m[2], +m[3]];
  for (const m of t.matchAll(/^var (\S+) (\S+)/gm)) vars[m[1]] = +m[2];
  return { status: h ? h[1] : 'error', dof: h && h[2] !== undefined ? +h[2] : null, red: L(h && h[3]), ids: L(ids && ids[1]), pts, vars, why: h && h[1] === 'ok' ? '' : (t.match(/why: ([^|\n]*)/) || [, ''])[1].trim() };
}
async function sketch({ text, node }) {
  if (text) return { solve: parseSolve((await kernel(['solve_sketch', text])).out) };
  const s = segs((await batch(['faces', String(+node), '-f'], ['solve_sketch', String(+node)])).out), m = (s[0] || '').match(/frame o=(\S+) x=(\S+) y=(\S+)/);
  return { frame: m ? { o: vec(m[1]), x: vec(m[2]), y: vec(m[3]) } : null, solve: parseSolve(s[1] || '') };
}
async function near(node, upto) {
  const d = await loadDoc(upto), g = gen, me = d.nodes.find(n => n.id === node);
  const rows = [];
  for (const id of d.parts.filter(p => p !== node)) {
    const o = d.nodes.find(n => n.id === id), gap = me && me.bbox && o.bbox ? boxGap(me.bbox, o.bbox) : 0;
    if (gap > NEAR) { rows.push({ node: id, op: o.op, kind: 'apart', lo: gap, status: 'certified', text: `enclosing boxes ${gap.toFixed(3)} mm apart`, ms: 0 }); continue; }
    const r = await kernelIf(g, 'clearance', String(node), String(id));
    if (r.skipped) return { node, rev: d.rev, stale: true, rows };
    rows.push(Object.assign({ node: id, op: o.op, ms: r.ms }, parseClear(r.out, r.late)));
  }
  return { node, rev: d.rev, stale: false, rows };
}
const send = (res, code, body, type = 'application/json') => { res.writeHead(code, { 'content-type': type, 'cache-control': 'no-store' }); res.end(typeof body === 'string' || Buffer.isBuffer(body) ? body : JSON.stringify(body)); };
const body = req => new Promise(r => { const b = []; req.on('data', d => b.push(d)); req.on('end', () => r(Buffer.concat(b).toString('utf8'))); });

http.createServer(async (req, res) => {
  try {
    const u = new URL(req.url, 'http://x');
    if (!/^(127\.0\.0\.1|localhost)(:\d+)?$/.test(req.headers.host || '')) return send(res, 403, 'local use only', 'text/plain');
    if (req.method === 'POST' && !/^application\/json/.test(req.headers['content-type'] || '')) return send(res, 415, 'send application/json', 'text/plain');
    if (u.pathname === '/api/doc') return send(res, 200, await loadDoc(uptoOf(u)));
    if (req.method === 'POST' && u.pathname === '/api/ask') { const q = JSON.parse(await body(req)); return send(res, 200, await WS.ask(DESIGN, q.prompt, q.context)); }
    if (req.method === 'POST' && u.pathname === '/api/reverted') return send(res, 200, await WS.reverted(DESIGN, +JSON.parse(await body(req)).id));
    if (req.method === 'POST' && u.pathname === '/api/sketch') {
      const q = JSON.parse(await body(req));
      if (q.text !== undefined && !/^\(sketch[ )]/.test(q.text)) return send(res, 400, { error: 'pass a (sketch ...) form' });
      return send(res, 200, await sketch(q));
    }
    if (u.pathname === '/api/edit' && req.method === 'POST') {
      const { edit, base, upto = null, label } = JSON.parse(await body(req)), edits = [].concat(edit);
      if (!edits.length || edits.some(e => typeof e !== 'string' || !e.startsWith('('))) return send(res, 400, { ok: false, out: 'edit must be one s-expression' });
      const r = await kernel(['apply', ...edits.map(e => e.replace(/\s+/g, ' '))], { base, label, timeout: 60000 });
      const ok = /^committed/m.test(r.out);
      const why = r.out.split('\n').map(l => l.trim()).filter(l => /^node \d+: (error|refused)/.test(l) || /^(rejected|refused|error)\b/.test(l));
      const d = await loadDoc(upto);
      return send(res, 200, { ok, out: r.out.trim(), conflict: !!r.conflict, why: ok ? [] : why.length ? why : [r.out.trim().split('\n').pop()], ms: r.ms, doc: d });
    }
    const tm = u.pathname.match(/^\/api\/(undo|redo|restore)$/);
    if (tm && req.method === 'POST') {
      const q = JSON.parse(await body(req) || '{}'), t0 = Date.now();
      const r = tm[1] === 'restore' ? await WS.restore(DESIGN, q.rev, 'person') : await WS[tm[1]](DESIGN, 'person');
      return send(res, 200, { ok: r.ok, out: r.out, why: r.ok ? [] : [r.out], ms: Date.now() - t0, doc: await loadDoc(q.upto ?? null) });
    }
    if (u.pathname === '/api/events') {
      res.writeHead(200, { 'content-type': 'text/event-stream', 'cache-control': 'no-store' });
      res.write(`data: ${JSON.stringify({ type: 'open', rev: now })}\n\n`);
      if (chat) res.write(chat);
      clients.add(res); res.on('close', () => clients.delete(res));
      return;
    }
    if (u.pathname === '/api/refine' && req.method === 'POST') return send(res, 200, await refine(uptoOf(u)));
    let m = u.pathname.match(/^\/api\/mesh\/([0-9a-f]{16})-([01])\.bin$/);
    if (m) {
      const e = store.get(m[1]), r = e && await e.mesh[+m[2]];
      if (!r) return send(res, 404, 'no such mesh', 'text/plain');
      if (!r.ok) return send(res, 422, r.out, 'text/plain');
      res.writeHead(200, { 'content-type': 'application/octet-stream', 'cache-control': 'max-age=31536000, immutable' });
      return res.end(r.bin);
    }
    m = u.pathname.match(/^\/api\/checks\/(\d+)$/);
    if (m) return send(res, 200, await checks(+m[1], u.searchParams.get('proc') || PROC));
    m = u.pathname.match(/^\/api\/near\/(\d+)$/);
    if (m) return send(res, 200, await near(+m[1], uptoOf(u)));
    const rel = decodeURIComponent(u.pathname === '/' ? '/index.html' : u.pathname);
    const f = path.normalize(path.join(HERE, rel));
    if (!f.startsWith(HERE) || !fs.existsSync(f) || fs.statSync(f).isDirectory()) return send(res, 404, 'not found', 'text/plain');
    return send(res, 200, fs.readFileSync(f), TYPES[path.extname(f)] || 'application/octet-stream');
  } catch (e) { send(res, 500, { ok: false, out: String(e && e.stack || e) }); }
}).listen(PORT, '127.0.0.1', () => console.log(`BendCAD live: http://127.0.0.1:${PORT}/?live=1  design ${DESIGN}  kernel ${BIN}`));
