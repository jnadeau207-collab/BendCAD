import { parse, show, insertMany } from './features.js';

const esc = t => String(t).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const r9 = x => { const v = +(+x).toFixed(9); return String(v === 0 ? 0 : v); };
const r3 = x => String(+(+x).toFixed(3));
const NAMES = { coincident: 2, horizontal: 2, vertical: 2, dist: 2, hdist: 2, vdist: 2, radius: 1, angle: 4, parallel: 4, perp: 4, tangent: 4, 'tangent-cc': 4, 'on-circle': 3, fix: 1, 'fix-x': 1, 'fix-y': 1, 'on-line': 3, midpoint: 3, equal: 4, same: 2, symmetric: 4 };
const ALIAS = { horiz: 'horizontal', vert: 'vertical', distance: 'dist', 'fix-var': 'radius', par: 'parallel', perpendicular: 'perp', sym: 'symmetric' };
const GLYPH = { horizontal: 'H', vertical: 'V', parallel: '∥', perp: '⟂', equal: '=', same: '=', tangent: 'T', 'tangent-cc': 'T', midpoint: 'M', symmetric: 'S', 'on-line': '·', 'on-circle': '·', fix: '⌖', 'fix-x': '⌖', 'fix-y': '⌖' };
const DIMS = new Set(['dist', 'hdist', 'vdist', 'radius', 'angle']);
const sub = (a, b) => [a[0] - b[0], a[1] - b[1]], len = a => Math.hypot(a[0], a[1]), dot = (a, b) => a[0] * b[0] + a[1] * b[1], crs = (a, b) => a[0] * b[1] - a[1] * b[0];
const TAU = Math.PI * 2, mod = a => ((a % TAU) + TAU) % TAU;

export const empty = () => ({ pts: {}, vars: {}, cons: [], crv: [], n: 0 });

export function read(text) {
  const x = parse(text)[0], op = x[0] === 'node' ? x[2] : x, m = empty();
  const lit = {};
  let i = 1;
  let host = '';
  if (Array.isArray(op[1]) && (op[1][0] === 'plane' || op[1][0] === 'face')) { host = show(op[1]); i = 2; }
  const varOf = r => {
    if (m.vars[r] !== undefined || Object.hasOwn(lit, r)) return lit[r] || r;
    const n = `r${++m.n}`; m.vars[n] = +r || 1; m.cons.push({ k: 'radius', a: [n, show(r)] }); lit[r] = n; return n;
  };
  const loop = l => {
    if (l[0] === 'region') return l.slice(1).forEach(loop);
    if (l[0] === 'circle') return void m.crv.push({ t: 'circle', o: l[1], r: varOf(show(l[2])) });
    let at = l[1];
    for (const s of l.slice(2)) {
      if (s[0] === 'line') { m.crv.push({ t: 'line', a: at, b: s[1] }); at = s[1]; }
      else { m.crv.push({ t: 'arc', o: s[1], r: varOf(show(s[2])), a: at, b: s[3], ccw: s[4] !== 'cw' }); at = s[3]; }
    }
    if (at !== l[1]) m.crv.push({ t: 'line', a: at, b: l[1] });
  };
  for (const c of op.slice(i)) {
    if (c[0] === 'pt') { m.pts[c[1]] = [+c[2] || 0, +c[3] || 0]; if (c[4]) m.cons.push({ k: 'fix', a: [c[1], show(c[2]), show(c[3])] }); }
    else if (c[0] === 'var') { m.vars[c[1]] = +c[2] || 1; if (c[3]) m.cons.push({ k: 'radius', a: [c[1], show(c[2])] }); }
    else if (['region', 'path', 'circle'].includes(c[0])) loop(c);
    else if (c[0] !== 'fully-constrained') m.cons.push({ k: ALIAS[c[0]] || c[0], a: c.slice(1).map(show) });
  }
  for (const n of [...Object.keys(m.pts), ...Object.keys(m.vars)]) { const k = n.match(/^[a-z]+(\d+)$/); if (k) m.n = Math.max(m.n, +k[1]); }
  return { m, host };
}

export function loops(m) {
  const at = {}, out = [], used = new Set();
  m.crv.forEach((c, i) => { if (c.t === 'circle') out.push([{ i, c }]); else for (const p of [c.a, c.b]) (at[p] = at[p] || []).push(i); });
  const open = Object.keys(at).filter(p => at[p].length === 1), many = Object.keys(at).filter(p => at[p].length > 2);
  if (open.length || many.length) return { loops: out, open, many };
  m.crv.forEach((c, i) => {
    if (c.t === 'circle' || used.has(i)) return;
    const l = [], p0 = c.a;
    let p = p0, k = i;
    do {
      const d = m.crv[k], fwd = d.a === p;
      used.add(k);
      l.push({ i: k, c: fwd ? d : { ...d, a: d.b, b: d.a, ccw: !d.ccw } });
      p = fwd ? d.b : d.a;
      k = at[p].find(j => !used.has(j));
    } while (p !== p0 && k !== undefined);
    out.push(l);
  });
  return { loops: out, open: [], many: [] };
}

export function curvePts(m, c, n = 48) {
  if (c.t === 'line') return [m.pts[c.a], m.pts[c.b]];
  const o = m.pts[c.o], r = m.vars[c.r];
  let a0 = 0, sw = TAU;
  if (c.t === 'arc') {
    a0 = Math.atan2(m.pts[c.a][1] - o[1], m.pts[c.a][0] - o[0]);
    const a1 = Math.atan2(m.pts[c.b][1] - o[1], m.pts[c.b][0] - o[0]);
    sw = c.ccw ? mod(a1 - a0) : -mod(a0 - a1);
  }
  const k = Math.max(2, Math.ceil(n * Math.abs(sw) / TAU));
  return Array.from({ length: k + 1 }, (_, i) => [o[0] + r * Math.cos(a0 + sw * i / k), o[1] + r * Math.sin(a0 + sw * i / k)]);
}
const inside = (p, q) => { let r = false; for (let i = 0, j = q.length - 1; i < q.length; j = i++) if ((q[i][1] > p[1]) !== (q[j][1] > p[1]) && p[0] < (q[j][0] - q[i][0]) * (p[1] - q[i][1]) / (q[j][1] - q[i][1]) + q[i][0]) r = !r; return r; };

export function regions(m) {
  const g = loops(m);
  if (g.open.length || g.many.length) return { ...g, text: [] };
  const poly = g.loops.map(l => l.flatMap(s => curvePts(m, s.c).slice(0, -1)));
  const up = poly.map((p, i) => poly.map((q, j) => j).filter(j => j !== i && inside(p[0], poly[j])));
  const txt = l => {
    if (l[0].c.t === 'circle') return `(circle ${l[0].c.o} ${l[0].c.r})`;
    const s = l.map(x => x.c), body = s[s.length - 1].t === 'line' ? s.slice(0, -1) : s;
    return `(path ${s[0].a} ${body.map(c => c.t === 'line' ? `(line ${c.b})` : `(arc ${c.o} ${c.r} ${c.b} ${c.ccw ? 'ccw' : 'cw'})`).join(' ')})`;
  };
  const text = [];
  g.loops.forEach((l, i) => {
    if (up[i].length % 2) return;
    const holes = g.loops.filter((_, j) => up[j].length === up[i].length + 1 && up[j].includes(i));
    text.push(`(region ${[l, ...holes].map(txt).join(' ')})`);
  });
  return { ...g, text };
}

export function write(m, host, withLoops = true) {
  const used = new Set();
  const names = [];
  for (const c of m.crv) for (const k of ['a', 'b', 'o']) if (c[k]) used.add(c[k]);
  for (const c of m.cons) c.a.slice(0, NAMES[c.k]).forEach(n => used.add(n));
  for (const p of Object.keys(m.pts)) if (used.has(p)) names.push(`(pt ${p} ${r9(m.pts[p][0])} ${r9(m.pts[p][1])})`);
  for (const v of Object.keys(m.vars)) if (m.crv.some(c => c.r === v)) names.push(`(var ${v} ${r9(m.vars[v])})`);
  return `(sketch ${[host, ...names, ...m.cons.map(c => `(${c.k} ${c.a.join(' ')})`), ...(withLoops ? regions(m).text : [])].filter(Boolean).join(' ')})`;
}

const hits = (m, i) => {
  const c = m.crv[i], out = [];
  const flat = d => d.t === 'line';
  const onArc = (d, p) => { if (d.t === 'circle') return true; if (d.t === 'line') { const v = sub(m.pts[d.b], m.pts[d.a]), t = dot(sub(p, m.pts[d.a]), v) / dot(v, v); return t > -1e-9 && t < 1 + 1e-9; } const o = m.pts[d.o], a = x => Math.atan2(x[1] - o[1], x[0] - o[0]), a0 = a(m.pts[d.a]), s = d.ccw ? mod(a(m.pts[d.b]) - a0) : mod(a0 - a(m.pts[d.b])), t = d.ccw ? mod(a(p) - a0) : mod(a0 - a(p)); return t < s + 1e-9; };
  const lc = (l, d) => { const p = m.pts[l.a], v = sub(m.pts[l.b], p), w = sub(p, m.pts[d.o]), a = dot(v, v), b = 2 * dot(v, w), e = dot(w, w) - m.vars[d.r] ** 2, q = b * b - 4 * a * e; if (q < 1e-12) return []; return [-1, 1].map(s => (-b + s * Math.sqrt(q)) / (2 * a)).map(t => [p[0] + t * v[0], p[1] + t * v[1]]); };
  m.crv.forEach((d, j) => {
    if (j === i) return;
    let ps = [];
    if (flat(c) && flat(d)) { const u = sub(m.pts[c.b], m.pts[c.a]), v = sub(m.pts[d.b], m.pts[d.a]), k = crs(u, v); if (Math.abs(k) > 1e-9) { const t = crs(sub(m.pts[d.a], m.pts[c.a]), v) / k; ps = [[m.pts[c.a][0] + t * u[0], m.pts[c.a][1] + t * u[1]]]; } }
    else if (flat(c)) ps = lc(c, d);
    else if (flat(d)) ps = lc(d, c);
    else { const o = m.pts[c.o], w = sub(m.pts[d.o], o), L = len(w), a = m.vars[c.r], b = m.vars[d.r]; if (L > 1e-9 && L < a + b && L > Math.abs(a - b)) { const x = (L * L + a * a - b * b) / (2 * L), h = Math.sqrt(Math.max(0, a * a - x * x)), u = [w[0] / L, w[1] / L]; ps = [1, -1].map(s => [o[0] + x * u[0] - s * h * u[1], o[1] + x * u[1] + s * h * u[0]]); } }
    ps.filter(p => onArc(c, p) && onArc(d, p)).forEach(p => out.push({ p, j }));
  });
  return out;
};

export function trim(m, i, at) {
  const c = m.crv[i], pos = p => { if (c.t === 'line') { const v = sub(m.pts[c.b], m.pts[c.a]); return dot(sub(p, m.pts[c.a]), v) / dot(v, v); } const o = m.pts[c.o], a = x => Math.atan2(x[1] - o[1], x[0] - o[0]); return c.t === 'circle' ? mod(a(p)) / TAU : (c.ccw ? mod(a(p) - a(m.pts[c.a])) / mod(a(m.pts[c.b]) - a(m.pts[c.a])) : mod(a(m.pts[c.a]) - a(p)) / mod(a(m.pts[c.a]) - a(m.pts[c.b]))); };
  let h = hits(m, i).map(x => ({ ...x, t: pos(x.p) })).sort((a, b) => a.t - b.t);
  if (c.t !== 'circle') h = h.filter(x => x.t > 1e-6 && x.t < 1 - 1e-6);
  h = h.filter((x, k) => !k || x.t - h[k - 1].t > 1e-7);
  const t = pos(at), point = x => {
    const d = m.crv[x.j], n = `p${++m.n}`;
    for (const e of [d.a, d.b]) if (e && len(sub(m.pts[e], x.p)) < 1e-7) { m.n--; return e; }
    m.pts[n] = x.p;
    m.cons.push(d.t === 'line' ? { k: 'on-line', a: [n, d.a, d.b] } : { k: 'on-circle', a: [n, d.o, d.r] });
    return n;
  };
  const own = n => { m.cons.push(c.t === 'line' ? { k: 'on-line', a: [n, c.a, c.b] } : { k: 'on-circle', a: [n, c.o, c.r] }); };
  if (c.t === 'circle') {
    if (h.length < 2) { m.crv.splice(i, 1); return prune(m); }
    const nx = h.find(x => x.t > t) || h[0], pv = [...h].reverse().find(x => x.t < t) || h[h.length - 1];
    const a = point(nx), b = point(pv); own(a); own(b);
    m.crv[i] = { t: 'arc', o: c.o, r: c.r, a, b, ccw: true };
    return prune(m);
  }
  const lo = [...h].reverse().find(x => x.t < t), hi = h.find(x => x.t > t);
  if (!lo && !hi) { m.crv.splice(i, 1); return prune(m); }
  const a = lo && point(lo), b = hi && point(hi);
  if (lo && hi) { own(a); own(b); m.crv.splice(i, 1, { ...c, b: a }, { ...c, a: b }); return prune(m, [c.a, c.b]); }
  const gone = lo ? c.b : c.a, keep = lo ? a : b, left = lo ? { ...c, b: a } : { ...c, a: b };
  m.crv[i] = left;
  if (m.crv.some(d => d.a === gone || d.b === gone)) own(keep);
  else if (c.t === 'line') { const other = lo ? c.a : c.b; for (const k of m.cons) if (['horizontal', 'vertical', 'parallel', 'perp', 'tangent', 'on-line'].includes(k.k) && k.a.includes(gone) && k.a.includes(other)) k.a = k.a.map(x => x === gone ? keep : x); }
  else own(keep);
  return prune(m);
}
export function prune(m, keep = []) {
  const live = new Set(keep), rs = new Set(m.crv.map(c => c.r).filter(Boolean));
  for (const c of m.crv) for (const k of ['a', 'b', 'o']) if (c[k]) live.add(c[k]);
  const ok = n => live.has(n) || rs.has(n), anchor = c => c.k === 'fix' || (['midpoint', 'on-line', 'on-circle'].includes(c.k) && !live.has(c.a[0]));
  m.cons = m.cons.filter(c => { const ns = c.a.slice(0, NAMES[c.k]); return ns.every(ok) && !(anchor(c) && !live.has(c.a[0])) && !(c.k === 'on-line' && (c.a[0] === c.a[1] || c.a[0] === c.a[2])); });
  const seen = new Set();
  m.cons = m.cons.filter(c => { const k = `${c.k} ${c.a.join(' ')}`; if (seen.has(k)) return false; seen.add(k); return true; });
  const all = new Set(live); m.cons.forEach(c => c.a.slice(0, NAMES[c.k]).forEach(n => all.add(n)));
  for (const p of Object.keys(m.pts)) if (!all.has(p)) delete m.pts[p];
  for (const v of Object.keys(m.vars)) if (!rs.has(v)) delete m.vars[v];
  return m;
}
export function merge(m, a, b) {
  for (const c of m.crv) { for (const k of ['a', 'b', 'o']) if (c[k] === b) c[k] = a; }
  for (const c of m.cons) c.a = c.a.map((x, i) => i < NAMES[c.k] && x === b ? a : x);
  m.crv = m.crv.filter(c => c.t === 'circle' || c.a !== c.b);
  m.cons = m.cons.filter(c => new Set(c.a.slice(0, 2)).size === Math.min(2, NAMES[c.k]) || NAMES[c.k] === 1);
  delete m.pts[b];
  return prune(m);
}

const TOOLS = [['select', 'Select', 'Esc'], ['line', 'Line', 'L'], ['rect', 'Rectangle', 'R'], ['circle', 'Circle', 'C'], ['arc', 'Arc', 'A'], ['trim', 'Trim', 'T'], ['dim', 'Dimension', 'D']];
const RULES = [['coincident', 'Coincident'], ['horizontal', 'Horizontal'], ['vertical', 'Vertical'], ['parallel', 'Parallel'], ['perp', 'Perpendicular'], ['equal', 'Equal'], ['tangent', 'Tangent'], ['midpoint', 'Midpoint'], ['symmetric', 'Symmetric'], ['fix', 'Fix']];
const WORLD = { xy: { o: [0, 0, 0], x: [1, 0, 0], y: [0, 1, 0] }, xz: { o: [0, 0, 0], x: [1, 0, 0], y: [0, 0, 1] }, yz: { o: [0, 0, 0], x: [0, 1, 0], y: [0, 0, 1] } };

export function sketcher(ctx) {
  const { THREE, wb, live, st, cv, camera } = ctx, $ = id => document.getElementById(id);
  const S = { on: false }, bar = $('skbar'), pan = $('skp'), inp = $('skdim');
  const post = async (u, b) => (await fetch(u, { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify(b) })).json();
  const v = a => new THREE.Vector3(...a);
  const w = p => { const f = S.f; return [0, 1, 2].map(k => f.o[k] + p[0] * f.x[k] + p[1] * f.y[k]); };
  const scr = p => { const s = wb.toScreen(null, w(p)); return [s[0], s[1]]; };
  const loc = (x, y) => { const ray = new THREE.Raycaster(), r = cv.getBoundingClientRect(); ray.setFromCamera(new THREE.Vector2((x - r.left) / r.width * 2 - 1, 1 - (y - r.top) / r.height * 2), camera()); const n = v(S.f.x).cross(v(S.f.y)), h = ray.ray.intersectPlane(new THREE.Plane().setFromNormalAndCoplanarPoint(n, v(S.f.o)), new THREE.Vector3()); if (!h) return [0, 0]; h.sub(v(S.f.o)); return [h.dot(v(S.f.x)), h.dot(v(S.f.y))]; };
  const px = () => { const a = scr([0, 0]), b = scr([1, 0]); return 1 / Math.max(1e-9, Math.hypot(b[0] - a[0], b[1] - a[1])); };

  function edges(part) {
    const on = [], all = [], f = S.f, n = v(f.x).cross(v(f.y)).toArray();
    for (const p of part ? [part] : st.parts.filter(q => q.root.visible)) for (const e of p.info.brep || []) {
      const a = []; let flat = true;
      for (let k = 0; k < e.pts.length; k += 3) { const d = [0, 1, 2].map(j => e.pts[k + j] - f.o[j]), g = u => d[0] * u[0] + d[1] * u[1] + d[2] * u[2]; if (Math.abs(g(n)) > 1e-4) flat = false; a.push([g(f.x), g(f.y)]); }
      (flat ? on : all).push(a);
    }
    S.ref = on.length ? on : all;
    S.snaps = [{ p: [0, 0], what: 'origin' }];
    const seen = new Set(['0.0000,0.0000']), add = (p, what) => { const k = p.map(x => (x + 0).toFixed(4)).join(); if (!seen.has(k)) { seen.add(k); S.snaps.push({ p, what }); } };
    for (const a of S.ref) {
      const b = a[a.length - 1];
      if (len(sub(a[0], b)) > 1e-6) { add(a[0], 'corner'); add(b, 'corner'); }
      if (a.length === 2) add([(a[0][0] + b[0]) / 2, (a[0][1] + b[1]) / 2], 'middle');
      else { const c = centre(a[0], a[Math.floor(a.length / 3)], a[Math.floor(2 * a.length / 3)]); if (c) { const r = len(sub(a[0], c)); if (a.every(q => Math.abs(len(sub(q, c)) - r) < 1e-3 * r)) add(c, 'centre'); } }
    }
  }
  function centre(a, b, c) { const d = 2 * (a[0] * (b[1] - c[1]) + b[0] * (c[1] - a[1]) + c[0] * (a[1] - b[1])); if (Math.abs(d) < 1e-12) return null; const s = p => p[0] * p[0] + p[1] * p[1]; return [(s(a) * (b[1] - c[1]) + s(b) * (c[1] - a[1]) + s(c) * (a[1] - b[1])) / d, (s(a) * (c[0] - b[0]) + s(b) * (a[0] - c[0]) + s(c) * (b[0] - a[0])) / d]; }

  S.open = async o => {
    if (S.on || ctx.blocked()) return;
    let f = o.frame, m = empty(), host = o.host || '';
    if (o.world) f = WORLD[o.world];
    if (o.node != null) {
      const r = await post('/api/sketch', { node: o.edit ?? o.node, upto: live.roll });
      f = r.frame;
      if (o.edit != null) { const q = read(live.doc.nodes.find(n => n.id === o.edit).text); m = q.m; host = q.host; for (const k in r.solve.pts) if (m.pts[k]) m.pts[k] = r.solve.pts[k]; for (const k in r.solve.vars) if (k in m.vars) m.vars[k] = r.solve.vars[k]; }
      else host = `(plane ${o.node})`;
    }
    if (!f) return ctx.status('this has no flat frame to sketch on');
    Object.assign(S, { on: true, f, m, host, world: o.world, edit: o.edit ?? null, base: o.base ?? null, tool: o.edit != null ? 'select' : 'line', sel: [], hov: null, chain: null, tmp: null, dof: null, bad: [], red: [], back: [], msg: '', make: null, val: { Distance: '5' } });
    edges(o.part);
    wb.set([]);
    S.hint = $('hint').textContent; $('hint').textContent = 'Click to draw · Right drag pan · Wheel zoom · F fit · Enter ends a chain · H / V constrain · Del remove · Esc tool off · Ctrl+Z undo'; document.body.classList.add('sketching'); bar.hidden = pan.hidden = false;
    S.cam = ctx.lock(f, S.ref.flat());
    draw(); await solve();
  };
  S.close = () => { S.on = false; $('hint').textContent = S.hint; inp.hidden = true; document.body.classList.remove('sketching'); bar.hidden = pan.hidden = true; ctx.unlock(S.cam); ctx.dirty(); };

  let busy = null, again = false;
  const moved = new Set();
  async function solve() {
    if (busy) { again = true; return busy; }
    busy = (async () => {
      await null;
      do {
        again = false;
        const rev = S.rev = (S.rev || 0) + 1, m = S.m;
        const has = m.crv.length;
        if (!has) { S.dof = null; S.bad = []; S.red = []; break; }
        moved.clear();
        const t = performance.now(), r = await post('/api/sketch', { text: write(m, '', false) });
        S.ms = performance.now() - t;
        if (S.m !== m || rev !== S.rev) continue;
        const s = r.solve;
        S.bad = []; S.red = [];
        if (s.status === 'ok') {
          S.dof = s.dof; S.red = s.red; S.msg = '';
          for (const k in s.pts) if (m.pts[k] && !moved.has(k)) m.pts[k] = s.pts[k];
          for (const k in s.vars) if (k in m.vars && !moved.has(k)) m.vars[k] = s.vars[k];
        } else { S.dof = null; S.bad = s.ids; S.msg = s.ids.length ? 'These constraints contradict each other' : s.why || 'The sketch has no solution'; }
        draw();
      } while (again);
      busy = null; draw();
    })();
    return busy;
  }
  S.solve = solve;
  const keep = () => { S.back.push(JSON.stringify(S.m)); if (S.back.length > 200) S.back.shift(); };
  const edit = async f => { keep(); f(S.m); prune(S.m, S.chain ? [S.chain.at, S.chain.first] : []); draw(); await solve(); };
  S.undo = async () => { if (!S.back.length) return; S.m = JSON.parse(S.back.pop()); S.sel = []; S.chain = S.tmp = null; draw(); await solve(); };

  const seg = (p, a, b) => { const d = sub(b, a), t = Math.max(0, Math.min(1, dot(sub(p, a), d) / (dot(d, d) || 1))), q = [a[0] + t * d[0], a[1] + t * d[1]]; return { d: len(sub(p, q)), q }; };
  function curveAt(p, tol) { let b = null; S.m.crv.forEach((c, i) => { const q = curvePts(S.m, c, 96); for (let k = 1; k < q.length; k++) { const s = seg(p, q[k - 1], q[k]); if (s.d < tol && (!b || s.d < b.d)) b = { ...s, i }; } }); return b; }
  function pointAt(p, tol, skip) { let b = null; for (const n in S.m.pts) { if (n === skip) continue; const d = len(sub(S.m.pts[n], p)); if (d < tol && (!b || d < b.d)) b = { n, d }; } return b && b.n; }
  function snap(p, from) {
    const u = px(), n = pointAt(p, 9 * u);
    if (n) return { p: S.m.pts[n], n, what: 'point' };
    let b = null;
    for (const s of S.snaps) { const d = len(sub(s.p, p)); if (d < 10 * u && (!b || d < b.d)) b = { d, ...s }; }
    if (b) return { p: b.p, fix: ['x', 'y'], what: b.what };
    const r = { p: [...p] };
    if (from) { const d = sub(p, from), a = Math.abs(Math.atan2(d[1], d[0])) * 180 / Math.PI; if (a < 2.5 || a > 177.5) { r.p[1] = from[1]; r.rule = 'horizontal'; } else if (Math.abs(a - 90) < 2.5) { r.p[0] = from[0]; r.rule = 'vertical'; } }
    for (const a of S.ref) if (a.length === 2) { const s = seg(r.p, a[0], a[1]), d = sub(a[1], a[0]); if (s.d < 7 * u) { if (Math.abs(d[1]) < 1e-9 && r.rule !== 'horizontal') { r.p[1] = a[0][1]; r.fix = ['y']; r.what = 'edge'; } else if (Math.abs(d[0]) < 1e-9 && r.rule !== 'vertical') { r.p[0] = a[0][0]; r.fix = ['x']; r.what = 'edge'; } } }
    const g = Math.pow(10, Math.ceil(Math.log10(u * 2.5)));
    if (!r.rule || r.rule === 'horizontal') if (!(r.fix || []).includes('x')) r.p[0] = Math.round(r.p[0] / g) * g;
    if (!r.rule || r.rule === 'vertical') if (!(r.fix || []).includes('y')) r.p[1] = Math.round(r.p[1] / g) * g;
    return r;
  }
  const mk = (m, s) => {
    if (s.n && m.pts[s.n]) return s.n;
    const n = `p${++m.n}`; m.pts[n] = [...s.p];
    if (s.fix) m.cons.push(s.fix.length === 2 ? { k: 'fix', a: [n, r9(s.p[0]), r9(s.p[1])] } : { k: `fix-${s.fix[0]}`, a: [n, r9(s.p[s.fix[0] === 'x' ? 0 : 1])] });
    return n;
  };
  const degree = n => S.m.crv.filter(c => c.a === n || c.b === n);
  function tangentAt(n) { const c = degree(n); if (c.length !== 1) return null; const d = c[0]; if (d.t === 'line') { const o = d.a === n ? d.b : d.a, t = sub(S.m.pts[n], S.m.pts[o]); return { t: [t[0] / len(t), t[1] / len(t)], c: d }; } const r = sub(S.m.pts[n], S.m.pts[d.o]), s = (d.b === n) === d.ccw ? 1 : -1; return { t: [-r[1] * s / len(r), r[0] * s / len(r)], c: d }; }
  function arcFrom(a, t, b) { const n = [-t[1], t[0]], e = sub(b, a), k = 2 * dot(n, e); if (Math.abs(k) < 1e-9) return null; const h = dot(e, e) / k; return { o: [a[0] + n[0] * h, a[1] + n[1] * h], r: Math.abs(h), ccw: h > 0 }; }

  async function click(p, e) {
    const m = S.m, u = px(), t = S.tool;
    if (t === 'line') {
      const c = S.chain, s = snap(p, c && m.pts[c.at]);
      if (!c) { keep(); const n = mk(m, s); S.chain = { at: n, first: n }; return draw(); }
      if (s.n === c.at) return;
      await edit(m2 => { const n = mk(m2, s); m2.crv.push({ t: 'line', a: c.at, b: n }); if (s.rule && !s.n) m2.cons.push({ k: s.rule, a: [c.at, n] }); S.chain = n === c.first || degree(n).length > 1 ? null : { at: n, first: c.first }; });
    } else if (t === 'rect') {
      const s = snap(p);
      if (!S.tmp) { S.tmp = { s }; return draw(); }
      const a = S.tmp.s, b = s; S.tmp = null;
      if (Math.abs(a.p[0] - b.p[0]) < u || Math.abs(a.p[1] - b.p[1]) < u) return draw();
      await edit(m2 => { const A = mk(m2, a), C = mk(m2, b), B = mk(m2, { p: [b.p[0], a.p[1]] }), D = mk(m2, { p: [a.p[0], b.p[1]] }); m2.crv.push({ t: 'line', a: A, b: B }, { t: 'line', a: B, b: C }, { t: 'line', a: C, b: D }, { t: 'line', a: D, b: A }); m2.cons.push({ k: 'horizontal', a: [A, B] }, { k: 'vertical', a: [B, C] }, { k: 'horizontal', a: [D, C] }, { k: 'vertical', a: [A, D] }); });
    } else if (t === 'circle') {
      const s = snap(p);
      if (!S.tmp) { S.tmp = { s }; return draw(); }
      const a = S.tmp.s, r = len(sub(s.p, a.p)); S.tmp = null;
      if (r < 2 * u) return draw();
      await edit(m2 => { const o = mk(m2, a), q = `r${++m2.n}`; m2.vars[q] = r; m2.crv.push({ t: 'circle', o, r: q }); });
    } else if (t === 'arc') {
      const s = snap(p);
      if (!S.tmp) { S.tmp = { s, tan: s.n ? tangentAt(s.n) : null }; return draw(); }
      const a = S.tmp;
      if (a.tan) {
        const g = arcFrom(a.s.p, a.tan.t, s.p); S.tmp = null;
        if (!g) return draw();
        await edit(m2 => { const A = a.s.n, B = mk(m2, s), o = `p${++m2.n}`, q = `r${++m2.n}`; m2.pts[o] = g.o; m2.vars[q] = g.r; m2.crv.push({ t: 'arc', o, r: q, a: A, b: B, ccw: g.ccw }); m2.cons.push({ k: 'on-circle', a: [A, o, q] }, { k: 'on-circle', a: [B, o, q] }, a.tan.c.t === 'line' ? { k: 'perp', a: [a.tan.c.a, a.tan.c.b, o, A] } : { k: 'on-line', a: [o, a.tan.c.o, A] }); });
      } else if (!a.e) { a.e = s; draw(); } else {
        const o = centre(a.s.p, p, a.e.p); S.tmp = null;
        if (!o) return draw();
        await edit(m2 => { const A = mk(m2, a.s), B = mk(m2, a.e), O = `p${++m2.n}`, q = `r${++m2.n}`; m2.pts[O] = o; m2.vars[q] = len(sub(o, a.s.p)); m2.crv.push({ t: 'arc', o: O, r: q, a: A, b: B, ccw: crs(sub(p, a.s.p), sub(a.e.p, p)) > 0 }); m2.cons.push({ k: 'on-circle', a: [A, O, q] }, { k: 'on-circle', a: [B, O, q] }); });
      }
    } else if (t === 'trim') {
      const c = curveAt(p, 9 * u); if (c) await edit(m2 => trim(m2, c.i, c.q));
    } else {
      const l = labelAt(e);
      if (l != null) return ask(l);
      const n = pointAt(p, 9 * u), c = n ? null : curveAt(p, 8 * u), it = n ? { p: n } : c ? { c: c.i } : null;
      if (t === 'dim') return dimClick(it);
      const eq = x => x.p === (it && it.p) && x.c === (it && it.c);
      if (!it) S.sel = []; else if (S.sel.some(eq)) S.sel = S.sel.filter(x => !eq(x)); else S.sel = e.ctrlKey || e.metaKey || e.shiftKey || S.sel.length ? [...S.sel, it] : [it];
      draw();
    }
  }
  const lineOf = x => x && x.c != null && S.m.crv[x.c] && S.m.crv[x.c].t === 'line' ? S.m.crv[x.c] : null, roundOf = x => x && x.c != null && S.m.crv[x.c] && S.m.crv[x.c].t !== 'line' ? S.m.crv[x.c] : null;
  function dimClick(it) {
    if (!it) { S.sel = []; inp.hidden = true; return draw(); }
    const P = S.m.pts, last = S.sel[S.sel.length - 1], l = lineOf(it), r = roundOf(it);
    let c = null;
    if (r) c = { k: 'radius', a: [r.r, r3(S.m.vars[r.r])] };
    else if (l && lineOf(last) && last.c !== it.c) { const q = lineOf(last), a = sub(P[q.b], P[q.a]), b = sub(P[l.b], P[l.a]), d = Math.atan2(crs(a, b), dot(a, b)) * 180 / Math.PI; if (Math.abs(crs(a, b)) > 1e-6 * len(a) * len(b)) c = { k: 'angle', a: [q.a, q.b, l.a, l.b, r3(d)] }; }
    else if (l) c = { k: 'dist', a: [l.a, l.b, r3(len(sub(P[l.b], P[l.a])))] };
    else if (it.p && last && last.p && last.p !== it.p) c = { k: 'dist', a: [last.p, it.p, r3(len(sub(P[it.p], P[last.p])))] };
    S.sel = [...S.sel.slice(-1), it];
    draw();
    if (c) ask(null, c);
  }
  function ask(i, fresh) {
    const c = fresh || S.m.cons[i], n = NAMES[c.k], q = label(c), P = S.m.pts;
    inp.hidden = false;
    inp.innerHTML = `<input spellcheck="false" value="${esc(c.a[n])}">${fresh && c.k === 'dist' ? '<button data-k="hdist" title="Horizontal distance">↔</button><button data-k="vdist" title="Vertical distance">↕</button>' : ''}`;
    inp.style.left = `${q[0] - 40}px`; inp.style.top = `${q[1] - 14}px`;
    const box = inp.querySelector('input'); box.focus(); box.select();
    const done = async ok => {
      if (inp.hidden) return;
      box.blur(); inp.hidden = true; const val = box.value.trim(); S.sel = [];
      if (!ok || !val) return draw();
      let old = -1;
      if (fresh) old = S.m.cons.findIndex(d => d.k === c.k && d.a.slice(0, n).join() === c.a.slice(0, n).join());
      await edit(m2 => { const d = { k: c.k, a: [...c.a.slice(0, n), val] }; if (fresh && old < 0) m2.cons.push(d); else m2.cons[fresh ? old : i] = d; });
    };
    box.onkeydown = e => { e.stopPropagation(); if (e.key === 'Enter') done(true); if (e.key === 'Escape') done(false); };
    inp.querySelectorAll('[data-k]').forEach(b => { b.onclick = () => { const k = b.dataset.k === 'hdist' ? 0 : 1; let [a, z] = c.a; if (P[z][k] < P[a][k]) [a, z] = [z, a]; inp.hidden = true; ask(null, { k: b.dataset.k, a: [a, z, r3(P[z][k] - P[a][k])] }); }; });
    S.done = done;
  }
  const mid = (a, b) => [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2];
  function label(c) {
    const P = S.m.pts, a = c.a;
    if (c.k === 'radius') { const d = S.m.crv.find(x => x.r === a[0]), o = d && P[d.o], r = S.m.vars[a[0]]; return o ? scr([o[0] + r * 0.75, o[1] + r * 0.75]) : [0, 0]; }
    if (c.k === 'angle') { const q = mid(P[a[0]], P[a[1]]), s = mid(P[a[2]], P[a[3]]); return scr(mid(q, s)); }
    const s = scr(P[a[0]]), t = scr(P[a[1]]);
    if (c.k === 'hdist') return [(s[0] + t[0]) / 2, Math.max(s[1], t[1]) + 26];
    if (c.k === 'vdist') return [Math.max(s[0], t[0]) + 34, (s[1] + t[1]) / 2];
    const d = sub(t, s), L = len(d) || 1; let nrm = [d[1] / L, -d[0] / L];
    const g = centroid(); if (g && dot(nrm, sub(g, mid(s, t))) > 0) nrm = [-nrm[0], -nrm[1]];
    return [(s[0] + t[0]) / 2 + nrm[0] * 24, (s[1] + t[1]) / 2 + nrm[1] * 24];
  }
  const centroid = () => { const q = Object.values(S.m.pts).map(scr); return q.length ? [q.reduce((s, x) => s + x[0], 0) / q.length, q.reduce((s, x) => s + x[1], 0) / q.length] : null; };
  const labelAt = e => { let b = null; S.m.cons.forEach((c, i) => { if (!DIMS.has(c.k)) return; const q = label(c), d = Math.hypot(q[0] - e.clientX, (q[1] - e.clientY) * 1.6); if (d < 20 && (!b || d < b.d)) b = { d, i }; }); return b ? b.i : null; };

  const rules = () => {
    const s = S.sel, ps = s.filter(x => x.p).map(x => x.p), ls = s.map(lineOf).filter(Boolean), rs = s.map(roundOf).filter(Boolean), n = s.length;
    const o = {}, P = S.m.pts, shared = (l, r) => [r.a, r.b].find(q => q && (q === l.a || q === l.b));
    const two = ps.length === 2 && n === 2 ? ps : ls.length === 1 && n === 1 ? [ls[0].a, ls[0].b] : null;
    if (two) { o.horizontal = m => m.cons.push({ k: 'horizontal', a: two }); o.vertical = m => m.cons.push({ k: 'vertical', a: two }); }
    if (ps.length === 2 && n === 2) o.coincident = m => merge(m, ps[0], ps[1]);
    if (ps.length === 1 && ls.length === 1 && n === 2) { o.coincident = m => m.cons.push({ k: 'on-line', a: [ps[0], ls[0].a, ls[0].b] }); o.midpoint = m => m.cons.push({ k: 'midpoint', a: [ps[0], ls[0].a, ls[0].b] }); }
    if (ps.length === 1 && rs.length === 1 && n === 2) o.coincident = m => m.cons.push({ k: 'on-circle', a: [ps[0], rs[0].o, rs[0].r] });
    if (rs.length === 2 && n === 2) { o.coincident = m => merge(m, rs[0].o, rs[1].o); o.equal = m => m.cons.push({ k: 'same', a: [rs[0].r, rs[1].r] }); o.tangent = m => m.cons.push({ k: 'tangent-cc', a: [rs[0].o, rs[0].r, rs[1].o, rs[1].r] }); }
    if (ls.length === 2 && n === 2) for (const k of ['parallel', 'perp', 'equal']) o[k] = m => m.cons.push({ k, a: [ls[0].a, ls[0].b, ls[1].a, ls[1].b] });
    if (ls.length === 1 && rs.length === 1 && n === 2) { const q = shared(ls[0], rs[0]); o.tangent = m => m.cons.push(q ? { k: 'perp', a: [ls[0].a, ls[0].b, rs[0].o, q] } : { k: 'tangent', a: [ls[0].a, ls[0].b, rs[0].o, rs[0].r] }); }
    if (ps.length === 2 && ls.length === 1 && n === 3) o.symmetric = m => m.cons.push({ k: 'symmetric', a: [ps[0], ps[1], ls[0].a, ls[0].b] });
    if (ps.length && ps.length === n) o.fix = m => ps.forEach(p => m.cons.push({ k: 'fix', a: [p, r9(P[p][0]), r9(P[p][1])] }));
    return o;
  };
  S.rule = async k => { const f = rules()[k]; if (!f) return; S.sel = S.sel.slice(); await edit(m => { f(m); S.sel = []; }); };
  S.setTool = t => { S.tool = t; S.chain = S.tmp = null; S.sel = []; inp.hidden = true; prune(S.m); draw(); };
  S.remove = async () => { if (!S.sel.length) return; const cs = new Set(S.sel.filter(x => x.c != null).map(x => x.c)), ps = new Set(S.sel.filter(x => x.p).map(x => x.p)); S.sel = []; await edit(m => { m.crv = m.crv.filter((c, i) => !cs.has(i) && !ps.has(c.a) && !ps.has(c.b) && !ps.has(c.o)); }); };

  S.down = e => { const p = loc(e.clientX, e.clientY); S.press = { x: e.clientX, y: e.clientY, p }; if (S.done && !inp.hidden && S.tool !== 'dim') S.done(true); if (S.tool === 'select') { const n = pointAt(p, 9 * px()); if (n) S.press.n = n; else { const c = curveAt(p, 8 * px()); if (c && S.m.crv[c.i].t !== 'line') S.press.r = S.m.crv[c.i]; else if (c) S.press.l = S.m.crv[c.i]; } } };
  S.move = e => {
    const p = loc(e.clientX, e.clientY), q = S.press;
    if (q && S.tool === 'select' && (S.drag || Math.hypot(e.clientX - q.x, e.clientY - q.y) > 3) && (q.n || q.r || q.l)) {
      if (!S.drag) { keep(); S.drag = { p: q.n, at: q.p }; }
      if (q.n) S.m.pts[q.n] = p;
      else if (q.r) S.m.vars[q.r.r] = Math.max(1e-3, len(sub(p, S.m.pts[q.r.o])));
      else { const d = sub(p, S.drag.at); for (const n of [q.l.a, q.l.b]) S.m.pts[n] = [S.m.pts[n][0] + d[0], S.m.pts[n][1] + d[1]]; S.drag.at = p; }
      for (const k of q.n ? [q.n] : q.r ? [q.r.r] : [q.l.a, q.l.b]) moved.add(k);
      solve(); return;
    }
    S.at = p; S.hov = ['line', 'rect', 'circle', 'arc'].includes(S.tool) ? { s: snap(p, S.chain && S.m.pts[S.chain.at]) } : { n: pointAt(p, 9 * px()), c: (curveAt(p, 8 * px()) || {}).i };
    ctx.dirty();
  };
  S.up = async e => {
    const q = S.press; S.press = null;
    if (S.drag) { S.drag = null; await solve(); return; }
    if (q && Math.hypot(e.clientX - q.x, e.clientY - q.y) < 5) await click(loc(e.clientX, e.clientY), e);
  };
  S.key = e => {
    const k = e.key.toLowerCase();
    if ((e.ctrlKey || e.metaKey) && k === 'z') { S.undo(); return true; }
    if (e.ctrlKey || e.metaKey) return true;
    if (k === 'escape') { if (S.chain || S.tmp) { S.chain = S.tmp = null; prune(S.m); draw(); } else if (S.tool !== 'select') S.setTool('select'); else { S.sel = []; draw(); } }
    else if (k === 'enter') { S.chain = null; prune(S.m); draw(); }
    else if (k === 'delete' || k === 'backspace') S.remove();
    else if (k === 'f') ctx.lock(S.f, [...S.ref.flat(), ...S.m.crv.flatMap(c => curvePts(S.m, c))]);
    else if (k === 'h' || k === 'v') S.rule(k === 'h' ? 'horizontal' : 'vertical');
    else { const t = TOOLS.find(x => x[2].toLowerCase() === k); if (t) S.setTool(t[0]); }
    return true;
  };

  const says = c => { const n = NAMES[c.k], nm = c.a.slice(0, n).join(' '); return DIMS.has(c.k) ? `${c.k} ${c.a.slice(n).join(' ')} · ${nm}` : `${c.k} · ${nm}`; };
  function state() {
    const m = S.m, g = loops(m);
    if (!m.crv.length) return ['', 'Draw a closed outline'];
    if (S.bad.length || S.msg) return ['fail', S.msg];
    if (g.many.length) return ['na', `More than two curves meet at ${g.many.length} point${g.many.length > 1 ? 's' : ''}; trim one`];
    if (g.open.length) return ['na', `Outline is open at ${g.open.length} points`];
    if (S.dof === 0) return ['ok', 'Fully constrained'];
    return ['na', S.dof == null ? 'Solving' : `${S.dof} degree${S.dof === 1 ? '' : 's'} of freedom left`];
  }
  function draw() {
    if (!S.on) return;
    const [cls, txt] = state(), ok = rules(), g = loops(S.m), closed = S.m.crv.length > 0 && !g.open.length && !g.many.length && !S.bad.length && !S.msg;
    bar.innerHTML = `<div class="grp seg">${TOOLS.map(([k, n, h]) => `<button data-tool="${k}" class="${S.tool === k ? 'on' : ''}" title="${n} (${h})">${n}</button>`).join('')}</div>`;
    bar.querySelectorAll('[data-tool]').forEach(b => { b.onclick = () => S.setTool(b.dataset.tool); });
    const has = S.base != null || live.doc.parts.length, makes = S.edit != null ? [['save', 'Save sketch']] : [...(has ? [['add', 'Join'], ['remove', 'Cut']] : []), ['create', 'New body'], ['none', 'Sketch only']];
    if (!S.make || !makes.some(x => x[0] === S.make)) S.make = makes[0][0];
    const keepIn = document.activeElement && document.activeElement.id === 'sk-h';
    pan.innerHTML = `<h3>${S.edit != null ? `Sketch ${S.edit}` : 'New sketch'}</h3><div class="sub">${esc(S.host || `${(S.world || 'xy').toUpperCase()} plane`)}</div>
      <div class="skst ${cls}" data-dof="${S.dof ?? ''}">${esc(txt)}</div>
      <h4>Constraints</h4><div class="rules">${RULES.map(([k, n]) => `<button data-rule="${k}" title="${n}"${ok[k] ? '' : ' disabled'}>${n}</button>`).join('')}</div><div class="cons">${S.m.cons.map((c, i) => `<div class="con${S.bad.includes(i + 1) ? ' bad' : S.red.includes(i + 1) ? ' red' : ''}" data-c="${i}"><span>${esc(says(c))}</span>${S.red.includes(i + 1) ? '<em>redundant</em>' : ''}<button data-x="${i}" title="Remove">×</button></div>`).join('') || '<div class="none">none</div>'}</div>
      <h4>Finish</h4>${makes.length > 1 ? `<div class="seg skmk">${makes.map(([k, n]) => `<button data-mk="${k}" class="${S.make === k ? 'on' : ''}">${n}</button>`).join('')}</div>` : ''}
      ${['add', 'remove', 'create'].includes(S.make) ? `<label class="prm"><span>${S.make === 'remove' ? 'Depth' : 'Height'}</span><input id="sk-h" value="${esc(S.val.Distance)}" spellcheck="false"></label>` : ''}
      ${S.err ? `<div class="kmsg bad">${esc(S.err)}</div>` : ''}
      <div class="acts"><button id="sk-ok"${closed ? '' : ' disabled'}>Finish</button><button id="sk-no">Cancel</button></div>`;
    pan.querySelectorAll('[data-rule]').forEach(b => { b.onclick = () => S.rule(b.dataset.rule); });
    pan.querySelectorAll('[data-x]').forEach(b => { b.onclick = () => edit(m => { m.cons.splice(+b.dataset.x, 1); }); });
    pan.querySelectorAll('[data-mk]').forEach(b => { b.onclick = () => { S.make = b.dataset.mk; draw(); }; });
    const h = pan.querySelector('#sk-h');
    if (h) { h.oninput = () => { S.val.Distance = h.value.trim(); }; h.onkeydown = e => { if (e.key === 'Enter') S.finish(); }; if (keepIn) h.focus(); }
    pan.querySelector('#sk-ok').onclick = S.finish; pan.querySelector('#sk-no').onclick = S.close;
    ctx.dirty();
  }
  S.finish = async () => {
    if (ctx.blocked()) return null;
    if (busy) await busy;
    const text = write(S.m, S.host), same = '(intent same 0 0 0 0)', H = S.val.Distance || '5';
    let r;
    if (S.edit != null) r = await ctx.apply([`(node ${S.edit} ${text} ${same})`], `edit sketch ${S.edit}`);
    else {
      const steps = [], base = S.base ?? live.doc.parts[live.doc.parts.length - 1], first = S.world && S.world !== 'xy' ? 1 : 0;
      if (first) steps.push({ make: () => `(plane ${S.world})`, mat: 'same' });
      steps.push({ make: ids => first ? write(S.m, `(plane ${ids[0]})`) : text, mat: 'same' });
      if (S.make === 'add') steps.push({ make: ids => `(pad ${base} (sketch ${ids[first]}) ${H})`, mat: 'add', base });
      if (S.make === 'remove') steps.push({ make: ids => `(pocket ${base} (sketch ${ids[first]}) ${H})`, mat: 'remove', base });
      if (S.make === 'create') steps.push({ make: ids => `(prism (sketch ${ids[first]}) 0 ${H})`, mat: 'create' });
      r = await wb.many(steps, S.make === 'none' ? 'sketch' : `sketch and ${{ add: 'join', remove: 'cut', create: 'new body' }[S.make]}`);
    }
    if (r.ok) S.close(); else { S.err = (r.why || []).join('\n') || r.out; draw(); }
    return r;
  };

  const poly = (q, cls) => `<polyline class="${cls}" points="${q.map(p => scr(p).map(x => x.toFixed(1)).join()).join(' ')}"/>`;
  const dotAt = (p, cls, r = 3.5) => { const s = scr(p); return `<circle class="${cls}" cx="${s[0].toFixed(1)}" cy="${s[1].toFixed(1)}" r="${r}"/>`; };
  S.layer = () => {
    if (!S.on) return '';
    const m = S.m, badOf = new Set(S.bad.flatMap(i => (m.cons[i - 1] || { a: [] }).a.slice(0, NAMES[(m.cons[i - 1] || {}).k] || 0)));
    const hot = c => S.bad.length && (c.t === 'line' ? badOf.has(c.a) && badOf.has(c.b) : badOf.has(c.r));
    let h = S.ref.map(a => poly(a, 'skr')).join('') + dotAt([0, 0], 'sko', 4);
    h += m.crv.map((c, i) => poly(curvePts(m, c, 96), `skc${hot(c) ? ' bad' : S.dof === 0 ? ' done' : ''}${S.sel.some(x => x.c === i) ? ' on' : ''}${S.hov && S.hov.c === i ? ' hv' : ''}`)).join('');
    for (const n in m.pts) h += dotAt(m.pts[n], `skd${S.sel.some(x => x.p === n) ? ' on' : ''}${S.hov && S.hov.n === n ? ' hv' : ''}${badOf.has(n) && S.bad.length ? ' bad' : ''}`);
    const count = {};
    m.cons.forEach((c, i) => {
      const cls = S.bad.includes(i + 1) ? ' bad' : S.red.includes(i + 1) ? ' red' : '';
      if (DIMS.has(c.k)) {
        const q = label(c), P = m.pts, a = c.a;
        if (c.k === 'dist' || c.k === 'hdist' || c.k === 'vdist') { const s = scr(P[a[0]]), t = scr(P[a[1]]); let s1, t1; if (c.k === 'hdist') { s1 = [s[0], q[1]]; t1 = [t[0], q[1]]; } else if (c.k === 'vdist') { s1 = [q[0], s[1]]; t1 = [q[0], t[1]]; } else { const o = sub(q, mid(s, t)); s1 = [s[0] + o[0], s[1] + o[1]]; t1 = [t[0] + o[0], t[1] + o[1]]; } h += `<path class="skl${cls}" d="M${s}L${s1}L${t1}L${t}"/>`; }
        const tx = `${c.k === 'radius' ? 'R' : ''}${c.a[NAMES[c.k]]}${c.k === 'angle' ? '°' : ''}`;
        h += `<rect class="skb${cls}" x="${q[0] - tx.length * 3.8 - 5}" y="${q[1] - 9}" width="${tx.length * 7.6 + 10}" height="18" rx="4"/><text class="skt${cls}" x="${q[0]}" y="${q[1] + 4}">${esc(tx)}</text>`;
      } else if (GLYPH[c.k] !== '·') {
        const ps = c.a.slice(0, NAMES[c.k]).filter(n => m.pts[n]).map(n => scr(m.pts[n])), two = c.k === 'parallel' || c.k === 'perp' || c.k === 'equal' ? [ps.slice(0, 2), ps.slice(2, 4)] : [ps.slice(0, 2)];
        for (const t of two) { if (!t.length) continue; const q = t.length > 1 ? mid(t[0], t[1]) : [t[0][0] + 6, t[0][1] - 4], k = q.map(x => Math.round(x / 8)).join(), o = count[k] = (count[k] || 0) + 1; h += `<text class="skg${cls}" x="${q[0] + 8 + (o - 1) * 12}" y="${q[1] - 6}">${GLYPH[c.k]}</text>`; }
      }
    });
    if (S.hov && S.hov.s && ['line', 'rect', 'circle', 'arc'].includes(S.tool)) {
      const s = S.hov.s, p = s.p, t = S.tmp; let note = s.what || '';
      if (S.tool === 'line' && S.chain) { const a = m.pts[S.chain.at]; h += poly([a, p], 'skp'); note = `${r3(len(sub(p, a)))}${s.rule ? ' ' + GLYPH[s.rule] : ''}${note ? ' · ' + note : ''}`; }
      if (S.tool === 'rect' && t) { const a = t.s.p; h += poly([a, [p[0], a[1]], p, [a[0], p[1]], a], 'skp'); note = `${r3(Math.abs(p[0] - a[0]))} × ${r3(Math.abs(p[1] - a[1]))}`; }
      if (S.tool === 'circle' && t) { const r = len(sub(p, t.s.p)); h += poly(curvePts({ pts: { o: t.s.p }, vars: { r } }, { t: 'circle', o: 'o', r: 'r' }, 96), 'skp'); note = `R ${r3(r)}`; }
      if (S.tool === 'arc' && t) { const g = t.tan ? arcFrom(t.s.p, t.tan.t, p) : t.e ? (o => o && { o, r: len(sub(o, t.s.p)), ccw: crs(sub(S.at, t.s.p), sub(t.e.p, S.at)) > 0 })(centre(t.s.p, S.at, t.e.p)) : null, e = t.e ? t.e.p : p; h += g ? poly(curvePts({ pts: { o: g.o, a: t.s.p, b: e }, vars: { r: g.r } }, { t: 'arc', o: 'o', r: 'r', a: 'a', b: 'b', ccw: g.ccw }, 96), 'skp') : poly([t.s.p, e], 'skp'); note = g ? `R ${r3(g.r)}` : note; }
      h += dotAt(p, 'skh', s.what ? 6 : 4); const q = scr(p); if (note) h += `<text class="skn" x="${q[0] + 14}" y="${q[1] - 10}">${esc(note)}</text>`;
    }
    return h;
  };
  S.screen = p => scr(p);
  S.info = () => S.on ? { tool: S.tool, dof: S.dof, bad: S.bad, red: S.red, msg: S.msg, m: S.m, ms: S.ms, busy: !!busy, text: write(S.m, S.host), open: loops(S.m).open, snaps: S.snaps, frame: S.f } : null;

  const flats = new Map();
  S.flats = async d => {
    const cut = d.upto == null ? d.nodes.length : d.nodes.findIndex(n => n.id === d.upto) + 1, ns = d.nodes.slice(0, cut);
    const want = ns.filter(n => n.op === 'sketch' && !ns.some(o => new RegExp(`\\(sketch ${n.id}\\)`).test(o.text)));
    S.loose = [];
    for (const n of want) {
      const k = `${d.rev} ${n.id}`;
      if (!flats.has(k)) { const r = await post('/api/sketch', { node: n.id, upto: d.upto }); flats.set(k, r); if (flats.size > 100) flats.delete(flats.keys().next().value); }
      const r = flats.get(k); if (!r.frame || r.solve.status !== 'ok') continue;
      const { m } = read(n.text); Object.assign(m.pts, r.solve.pts); Object.assign(m.vars, r.solve.vars);
      S.loose.push({ id: n.id, lines: m.crv.map(c => curvePts(m, c, 96).map(p => [0, 1, 2].map(j => r.frame.o[j] + p[0] * r.frame.x[j] + p[1] * r.frame.y[j]))) });
    }
    ctx.dirty();
  };
  S.looseLayer = () => S.on ? '' : (S.loose || []).flatMap(s => s.lines).map(l => `<polyline class="skf" points="${l.map(p => { const s = wb.toScreen(null, p); return `${s[0].toFixed(1)},${s[1].toFixed(1)}`; }).join(' ')}"/>`).join('');
  return S;
}
