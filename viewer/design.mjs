import path from 'node:path';
import crypto from 'node:crypto';
import { parse, encode } from './mesh-worker.js';

const PRIM = new Set(['plane', 'sketch', 'prism', 'box', 'cylinder', 'revolve', 'cone', 'sphere', 'torus', 'import', 'flat', 'naca4', 'blade', 'loft', 'loft-open', 'sweep', 'sweep-open', 'patch', 'sheet', 'screw', 'bearing', 'gear', 'skin']);
const BOOL = new Set(['union', 'difference', 'intersection']);
const NEAR = 1, CAP = 20;
function parseShow(txt, upto) {
  const params = [], nodes = [], tags = {}, names = [], materials = {}, assemblies = [];
  const plain = t => { try { return decodeURIComponent(t); } catch { return t; } };
  for (const ln of txt.split('\n')) {
    let m = ln.match(/^\(param (\d+) (\S+) (\S+) (\S+) (\S+)(?: (\S+))?\)$/);
    if (m) { params.push({ id: +m[1], name: m[2], value: m[3], lo: m[4], hi: m[5], cls: m[6] || null }); continue; }
    m = ln.match(/^\(node (\d+) \((\S+)(.*)\)$/);
    if (m) { nodes.push({ id: +m[1], op: m[2], text: ln }); continue; }
    m = ln.match(/^\(tag (\d+) (\S+) (\S+)\)$/);
    if (m) { (tags[m[1]] = tags[m[1]] || {})[m[2]] = plain(m[3]); continue; }
    m = ln.match(/^\(part (\S+) (\d+)\)$/);
    if (m) { names.push({ name: m[1], node: +m[2] }); continue; }
    m = ln.match(/^\(material (\d+) (\S+)(.*)\)$/);
    if (m) { materials[m[1]] = { grade: m[2], own: m[3].trim() }; continue; }
    m = ln.match(/^\(assembly (\S+) (.*)\)$/);
    if (m) assemblies.push({ name: m[1], text: ln });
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
  for (const n of nodes.slice(0, cut)) if (n.op !== 'plane' && n.op !== 'mirror') n.base.forEach(x => used.add(x));
  return { upto: cut < nodes.length ? upto : null, params, nodes, tags, names, materials, assemblies, parts: nodes.slice(0, cut).filter(n => !n.flat && !used.has(n.id)).map(n => n.id) };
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
    const m = ln.match(/^e(\d+) (\(edge \d+ (\S+) (\S+)\)) (\S+) len=(\S+) (\S+)(?: deg=(\S+))?/), dia = ln.match(/ dia=(\S+)/);
    if (m) r.push({ ...(dia && { dia: +dia[1] }), id: +m[1], sel: m[2], a: m[3], b: m[4], kind: m[5], len: +m[6], sense: m[7], deg: m[8] === undefined ? null : +m[8] });
  }
  return r;
}
const statusOf = ln => (ln.match(/status=(pass|fail|not-analyzed)$/) || [])[1];
const ivs = t => [...t.matchAll(/\[(\S+), (\S+)\]/g)].map(x => [+x[1], +x[2]]);
function parseMass(txt) {
  const mo = txt.match(/^moments (.*) status=(\S+) method=(\S+)$/m), ma = txt.match(/^material (\S+) density=(\S+) cte=(\S+) mass=\[(\S+), (\S+)\] kg status=(\S+)$/m);
  const c = mo ? ivs(mo[1].slice(mo[1].indexOf('centroid'), mo[1].indexOf('inertia-centroid'))) : [];
  return { centroid: c.length === 3 ? c : null, cstatus: mo ? mo[2] : 'not-analyzed', method: mo ? mo[3] : '',
    material: ma ? { grade: ma[1], density: +ma[2], cte: +ma[3], mass: [+ma[4], +ma[5]], status: ma[6] } : null };
}
export const whyLines = out => { const w = out.split('\n').map(l => l.trim()).filter(l => /^node \d+: (error|refused)/.test(l) || /^(refused|error)\b/.test(l)); return w.length ? w : [out.trim().split('\n').pop()]; };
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

export function designs(WS, PROC, CACHE) {
  const store = new Map(), kbuild = WS.id().then(i => i.stamp), all = new Map();
  const fileOf = (key, q) => `${CACHE}-${key}-${q}.obj`;
  return file => all.get(file) || (all.set(file, one(file)), all.get(file));

  function one(DESIGN) {
    let gen = 0, now = null;
    const clients = new Set();
    const kernel = async (args, o) => { const t0 = Date.now(), r = await WS.call([DESIGN, ...args], { by: 'person', ...o }); r.ms = Date.now() - t0; return r; };
    const kernelIf = async (g, ...a) => {
      if (g !== gen) return { skipped: true, out: '', ms: 0 };
      const t0 = Date.now(), r = await WS.side([DESIGN, ...a], CAP * 1000);
      return { out: r.out, late: r.state === 'timeout', skipped: r.stale, ms: Date.now() - t0 };
    };

    const batch = (...vs) => kernel(['batch', ...vs.flatMap((v, i) => i ? ['::', ...v] : v)]);
    let last = null;
    const docs = new Map(), loads = new Map();
    async function keysOf(d) {
      const lines = d.text.split('\n').filter(Boolean), byId = new Map(d.nodes.map(n => [n.id, n])), prm = new Map(d.params.map(p => [p.name, `${p.value} ${p.lo} ${p.hi} ${p.cls}`]));
      const other = lines.filter(l => !/^\((node|param|part|assembly|tag|material) /.test(l)).join('\n') + await kbuild;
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
      Object.assign(d, { rev: s.rev, text: s.out, file: DESIGN, name: path.posix.basename(DESIGN, '.bcd'), proc: PROC, history: hist(s) });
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
    async function checks(node, proc) {
      const n = String(node), b = await batch(['mass', n, '0'], ['check', n], ['std', n], ['make', n, proc]);
      const sg = segs(b.out), [k, c, s, m] = [0, 1, 2, 3].map(i => sg[i] === undefined ? b.out.trim() : sg[i]);
      const ok = /^ok:/.test(c);
      const std = s.split('\n').filter(l => /^std (hole|groove|key|thread)/.test(l) || /status=/.test(l)).map(l => ({ text: l.trim(), status: (l.match(/status=(\S+)/) || [])[1] }));
      const mk = m.split('\n').filter(l => /^make (face|corner|wall|cavity)/.test(l)).map(l => ({ text: l.trim(), status: statusOf(l.trim()) }));
      const verdict = (m.match(/^verdict (\S+)/m) || [])[1] || 'refused';
      return { node, proc, ms: b.ms, mass: parseMass(k), check: { status: ok ? 'pass' : 'fail', text: c.split('\n')[0] },
        std: { lines: std, summary: (s.match(/^std node .*$/m) || [''])[0] },
        make: { verdict, lines: mk, summary: (m.match(/^make node \d+: .*$/m) || [''])[0], head: mk.length ? '' : m.slice(0, 300) } };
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

    let turn = 0;
    const mine = crypto.createHash('sha1').update(DESIGN).digest('hex').slice(0, 8);
    async function preview(edits, upto) {
      const id = ++turn, file = `${CACHE}-v${mine}-${id % 4}.bcd`, t0 = Date.now(), gone = () => ({ stale: true, ms: Date.now() - t0 });
      const c = await WS.files('scratch', { design: DESIGN, file });
      if (!c.ok) return { ok: false, why: [c.out], ms: 0 };
      const a = await WS.side([file, 'apply', ...edits], 60000);
      if (id !== turn || a.stale) return gone();
      if (a.state === 'timeout') return { ok: false, late: true, why: ['the preview took longer than 60 s'], ms: Date.now() - t0 };
      if (!/^committed/m.test(a.out)) return { ok: false, why: whyLines(a.out), ms: Date.now() - t0 };
      const s = await WS.side([file, 'show'], 60000), d = parseShow(s.out, upto), ev = parseEval(a.out);
      d.text = s.out;
      const keys = await keysOf(d), todo = [...new Set(d.parts)].filter(k => !store.has(keys.get(k)));
      if (todo.length) {
        const b = await WS.side([file, 'batch', ...todo.flatMap((k, i) => [...(i ? ['::'] : []), 'tess', String(k), fileOf(keys.get(k), 0), '0', '::', 'faces', String(k), '-f', '::', 'edges', String(k)])], 60000);
        if (id !== turn || b.stale) return gone();
        const sg = segs(b.out);
        todo.forEach((k, i) => { const key = keys.get(k); store.set(key, { node: k, mesh: [meshOf(fileOf(key, 0), sg[3 * i] || b.out.trim()), null], faces: parseFaces(sg[3 * i + 1] || ''), edges: parseEdges(sg[3 * i + 2] || '') }); });
      }
      const sent = new Set(edits.map(e => (e.match(/^\(node (\d+)/) || [])[1]).filter(Boolean)), own = new Set(d.nodes.filter(n => sent.has(String(n.id)) && !(last && docs.get(null) && docs.get(null).nodes.some(o => o.id === n.id))).map(n => String(n.id)));
      if (!own.size) sent.forEach(k => own.add(k));
      return { ok: true, why: [], parts: d.parts.map(k => ({ node: k, key: keys.get(k), fresh: ((store.get(keys.get(k)) || {}).faces || []).map((f, i) => own.has((f.name.match(/^n(\d+)\./) || [])[1]) ? i : -1).filter(i => i >= 0), from: (d.nodes.find(n => n.id === k) || { base: [] }).base[0] ?? k, volume: (ev[k] || {}).volume || null, op: (d.nodes.find(n => n.id === k) || {}).op })), ms: Date.now() - t0 };
    }
    let swing = 0;
    async function motion(edits, sets) {
      const id = ++swing, file = `${CACHE}-m${mine}-${id % 2}.bcd`, gone = () => ({ ok: false, stale: true });
      const c = await WS.files('scratch', { design: DESIGN, file });
      if (!c.ok) return { ok: false, why: [c.out] };
      const a = edits.length ? await WS.side([file, 'apply', ...edits], 120000) : { out: 'committed' };
      if (id !== swing || a.stale) return gone();
      if (!/^committed/m.test(a.out)) return { ok: false, why: whyLines(a.out) };
      const out = new Array(sets.length), lanes = Math.min(4, sets.length);
      const work = async k => {
        const own = sets.map((s, i) => [s, i]).filter((_, i) => i % lanes === k), r = await WS.side([file, 'batch', ...own.flatMap(([s]) => s).flatMap(([x, y], i) => [...(i ? ['::'] : []), 'clearance', String(x), String(y)])], 120000), sg = segs(r.out);
        let i = 0;
        for (const [s, at] of own) out[at] = s.map(() => { const t = sg[i++]; return t === undefined ? { kind: 'timeout', status: 'not-analyzed' } : parseClear(t, false); });
        return r;
      };
      const done = await Promise.all(Array.from({ length: lanes }, (_, k) => work(k)));
      return id !== swing || done.some(r => r.stale) ? gone() : { ok: true, sets: out };
    }
    const step = (k, q) => k === 'restore' ? WS.restore(DESIGN, q.rev, 'person') : WS[k](DESIGN, 'person');
    return { file: DESIGN, kernel, batch, loadDoc, refine, checks, sketch, near, preview, motion, step, clients, greet: () => ({ now, chat }), mesh: k => store.get(k) };
  }
}
