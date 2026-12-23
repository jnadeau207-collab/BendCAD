import { parse, show } from './features.js';
import { esc, post } from './api.js';
import { icon } from './icons.js';
import { toKernel, toText, show as len2, unit, scale } from './units.js';
import { polygon, slot, corner, mirror, chainOf, offset, project, packAux, takeAux, own as alone, free, names as ptsOf, back, through, oval } from './skops.js';

const r9 = x => { const v = +(+x).toFixed(9); return String(v === 0 ? 0 : v); };
const r3 = x => String(+(+x).toFixed(3));
const NAMES = { coincident: 2, horizontal: 2, vertical: 2, dist: 2, hdist: 2, vdist: 2, radius: 1, angle: 4, parallel: 4, perp: 4, tangent: 4, 'tangent-cc': 4, 'on-circle': 3, fix: 1, 'fix-x': 1, 'fix-y': 1, 'on-line': 3, midpoint: 3, equal: 4, same: 2, symmetric: 4 };
const ALIAS = { horiz: 'horizontal', vert: 'vertical', distance: 'dist', 'fix-var': 'radius', par: 'parallel', perpendicular: 'perp', sym: 'symmetric' };
const GLYPH = { horizontal: 'H', vertical: 'V', parallel: '∥', perp: '⟂', equal: '=', same: '=', tangent: 'T', 'tangent-cc': 'T', midpoint: 'M', symmetric: 'S', 'on-line': '·', 'on-circle': '·', fix: '⌖', 'fix-x': '⌖', 'fix-y': '⌖' };
const DIMS = new Set(['dist', 'hdist', 'vdist', 'radius', 'angle']);
const sub = (a, b) => [a[0] - b[0], a[1] - b[1]], len = a => Math.hypot(a[0], a[1]), dot = (a, b) => a[0] * b[0] + a[1] * b[1], crs = (a, b) => a[0] * b[1] - a[1] * b[0];
const TAU = Math.PI * 2, mod = a => ((a % TAU) + TAU) % TAU;

export const empty = () => ({ pts: {}, vars: {}, cons: [], crv: [], n: 0 });

export function read(text, aux = '') {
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
    const open = l[0] === 'trace';
    if (l[0] === 'region') return l.slice(1).forEach(loop);
    if (l[0] === 'circle') return void m.crv.push({ t: 'circle', o: l[1], r: varOf(show(l[2])) });
    if (l[0] === 'ellipse') return void m.crv.push({ t: 'ell', o: l[1], a: l[2], b: l[3] });
    let at = l[1];
    for (const s of l.slice(2)) {
      if (s[0] === 'line') { m.crv.push({ t: 'line', a: at, b: s[1] }); at = s[1]; }
      else if (s[0] === 'spline') { const v = s.slice(1), b = v.pop(); m.crv.push({ t: 'spl', a: at, b, via: v }); at = b; }
      else { m.crv.push({ t: 'arc', o: s[1], r: varOf(show(s[2])), a: at, b: s[3], ccw: s[4] !== 'cw' }); at = s[3]; }
    }
    if (at !== l[1] && !open) m.crv.push({ t: 'line', a: at, b: l[1] });
  };
  for (const c of op.slice(i)) {
    if (c[0] === 'pt') { m.pts[c[1]] = [+c[2] || 0, +c[3] || 0]; if (c[4]) m.cons.push({ k: 'fix', a: [c[1], show(c[2]), show(c[3])] }); }
    else if (c[0] === 'var') { m.vars[c[1]] = +c[2] || 1; if (c[3]) m.cons.push({ k: 'radius', a: [c[1], show(c[2])] }); }
    else if (['region', 'path', 'circle', 'ellipse', 'trace'].includes(c[0])) loop(c);
    else if (c[0] !== 'fully-constrained') m.cons.push({ k: ALIAS[c[0]] || c[0], a: c.slice(1).map(show) });
  }
  takeAux(m, aux);
  for (const n of [...Object.keys(m.pts), ...Object.keys(m.vars)]) { const k = n.match(/^[a-z]+(\d+)$/); if (k) m.n = Math.max(m.n, +k[1]); }
  return { m, host };
}

export function loops(m) {
  const at = {}, out = [], used = new Set();
  m.crv.forEach((c, i) => { if (c.k) return; if (alone(c)) out.push([{ i, c }]); else for (const p of [c.a, c.b]) (at[p] = at[p] || []).push(i); });
  const open = Object.keys(at).filter(p => at[p].length === 1), many = Object.keys(at).filter(p => at[p].length > 2);
  if (open.length || many.length) return { loops: out, open, many };
  m.crv.forEach((c, i) => {
    if (c.k || alone(c) || used.has(i)) return;
    const l = [], p0 = c.a;
    let p = p0, k = i;
    do {
      const d = m.crv[k], fwd = d.a === p;
      used.add(k);
      l.push({ i: k, c: fwd ? d : back(d) });
      p = fwd ? d.b : d.a;
      k = at[p].find(j => !used.has(j));
    } while (p !== p0 && k !== undefined);
    out.push(l);
  });
  return { loops: out, open: [], many: [] };
}

const piece = c => c.t === 'line' ? `(line ${c.b})` : c.t === 'spl' ? `(spline ${[...c.via, c.b].join(' ')})` : `(arc ${c.o} ${c.r} ${c.b} ${c.ccw ? 'ccw' : 'cw'})`;
export function pathOf(m) {
  const cs = m.crv.filter(c => !c.k), g = loops(m), at = {};
  if (g.open.length !== 2 || g.many.length || cs.some(alone)) return null;
  for (const c of cs) for (const p of [c.a, c.b]) (at[p] = at[p] || []).push(c);
  const out = [], start = cs.map(c => c.a).find(p => g.open.includes(p)) || g.open[0];
  for (let p = start, c = at[p][0]; c; c = at[p].find(d => !out.some(o => o.c === d))) { const fwd = c.a === p; out.push({ c, s: fwd ? c : back(c), to: fwd ? c.b : c.a }); p = out[out.length - 1].to; }
  return out.length === cs.length ? { start, n: out.length, text: `(trace ${start} ${out.map(x => piece(x.s)).join(' ')})` } : null;
}

export function curvePts(m, c, n = 48) {
  if (c.t === 'pt') return [m.pts[c.a], m.pts[c.a]];
  if (c.t === 'line') return [m.pts[c.a], m.pts[c.b]];
  if (c.t === 'spl') return through([c.a, ...c.via, c.b].map(p => m.pts[p]));
  if (c.t === 'ell') return oval(m.pts[c.o], m.pts[c.a], m.pts[c.b], n);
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
  if (g.open.length || g.many.length) { const p = pathOf(m); return { ...g, text: p ? [p.text] : [] }; }
  const poly = g.loops.map(l => l.flatMap(s => curvePts(m, s.c).slice(0, -1)));
  const up = poly.map((p, i) => poly.map((q, j) => j).filter(j => j !== i && inside(p[0], poly[j])));
  const txt = l => {
    if (l[0].c.t === 'circle') return `(circle ${l[0].c.o} ${l[0].c.r})`;
    if (l[0].c.t === 'ell') return `(ellipse ${l[0].c.o} ${l[0].c.a} ${l[0].c.b})`;
    const s = l.map(x => x.c), body = s[s.length - 1].t === 'line' ? s.slice(0, -1) : s;
    return `(path ${s[0].a} ${body.map(piece).join(' ')})`;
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
  for (const c of m.crv) for (const n of ptsOf(c)) used.add(n);
  for (const c of m.cons) c.a.slice(0, NAMES[c.k]).forEach(n => used.add(n));
  for (const p of Object.keys(m.pts)) if (used.has(p)) names.push(`(pt ${p} ${r9(m.pts[p][0])} ${r9(m.pts[p][1])})`);
  for (const v of Object.keys(m.vars)) if (m.crv.some(c => c.r === v)) names.push(`(var ${v} ${r9(m.vars[v])})`);
  return `(sketch ${[host, ...names, ...m.cons.map(c => `(${c.k} ${c.a.join(' ')})`), ...(withLoops ? regions(m).text : [])].filter(Boolean).join(' ')})`;
}

const hits = (m, i) => {
  const c = m.crv[i], out = [];
  if (free(c)) return out;
  const flat = d => d.t === 'line';
  const onArc = (d, p) => { if (d.t === 'circle') return true; if (d.t === 'line') { const v = sub(m.pts[d.b], m.pts[d.a]), t = dot(sub(p, m.pts[d.a]), v) / dot(v, v); return t > -1e-9 && t < 1 + 1e-9; } const o = m.pts[d.o], a = x => Math.atan2(x[1] - o[1], x[0] - o[0]), a0 = a(m.pts[d.a]), s = d.ccw ? mod(a(m.pts[d.b]) - a0) : mod(a0 - a(m.pts[d.b])), t = d.ccw ? mod(a(p) - a0) : mod(a0 - a(p)); return t < s + 1e-9; };
  const lc = (l, d) => { const p = m.pts[l.a], v = sub(m.pts[l.b], p), w = sub(p, m.pts[d.o]), a = dot(v, v), b = 2 * dot(v, w), e = dot(w, w) - m.vars[d.r] ** 2, q = b * b - 4 * a * e; if (q < 1e-12) return []; return [-1, 1].map(s => (-b + s * Math.sqrt(q)) / (2 * a)).map(t => [p[0] + t * v[0], p[1] + t * v[1]]); };
  m.crv.forEach((d, j) => {
    if (j === i || d.t === 'pt' || free(d)) return;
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
  if (m.crv[i].t === 'pt' || free(m.crv[i])) { m.crv.splice(i, 1); return prune(m); }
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
    m.crv[i] = { t: 'arc', o: c.o, r: c.r, a, b, ccw: true, ...(c.k ? { k: true } : {}) };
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
  for (const c of m.crv) for (const n of ptsOf(c)) live.add(n);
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
  for (const c of m.crv) { for (const k of ['a', 'b', 'o']) if (c[k] === b) c[k] = a; if (c.via) c.via = c.via.map(x => x === b ? a : x).filter((x, i, v) => x !== (i ? v[i - 1] : c.a) && (x !== c.b || i < v.length - 1)); }
  for (const c of m.cons) c.a = c.a.map((x, i) => i < NAMES[c.k] && x === b ? a : x);
  m.crv = m.crv.filter(c => c.t === 'circle' || c.t === 'pt' || c.a !== c.b || (c.t === 'spl' && c.via.length > 1));
  m.cons = m.cons.filter(c => new Set(c.a.slice(0, 2)).size === Math.min(2, NAMES[c.k]) || NAMES[c.k] === 1);
  delete m.pts[b];
  return prune(m);
}

const TOOLS = [['select', 'Select', 'Esc'], ['line', 'Line', 'L'], ['rect', 'Rectangle', 'R'], ['crect', 'Centre rectangle', 'E'], ['circle', 'Circle', 'C'], ['arc', 'Arc', 'A'], ['spline', 'Spline', 'N'], ['ellipse', 'Ellipse', 'I'], ['poly', 'Polygon', 'P'], ['slot', 'Slot', 'S'], ['point', 'Point', 'O'], ['trim', 'Trim', 'T'], ['corner', 'Round corner', 'B'], ['offset', 'Offset', 'J'], ['project', 'Use edge', 'U'], ['dim', 'Dimension', 'D']];
const GROUPS = [['Draw', ['line', 'rect', 'crect', 'circle', 'arc', 'spline', 'ellipse', 'poly', 'slot', 'point']], ['Change', ['select', 'trim', 'corner', 'offset', 'project']], ['Size', ['dim']]];
const SHORT = { crect: 'Centre rect', corner: 'Round' };
const SAY = { line: 'Click points to draw connected lines. Enter ends the chain', rect: 'Click two opposite corners', crect: 'Click the centre, then a corner', circle: 'Click the centre, then a point on the circle', arc: 'Click the start, the end, then a point on the arc. Start on a line end for a smooth arc', spline: 'Click the points it runs through. Enter or a second click on the last point ends it; click the first point to close it', ellipse: 'Click the centre, the end of one axis, then the width of the other', poly: 'Click the centre, then a corner', slot: 'Click both end centres, then the width', point: 'Click to place a point', trim: 'Click the piece to remove', corner: 'Click a corner and type its radius', offset: 'Click an outline, then click the side to offset to', project: 'Click an edge of the model to copy it at its place', dim: 'Click a line, a circle, or two things, then type the size', select: 'Click to select, drag to move. Double-click a size to change it' };
const DRAWS = new Set(['line', 'rect', 'crect', 'circle', 'arc', 'spline', 'ellipse', 'poly', 'slot', 'point']);
const RULES = [['coincident', 'Coincident', '⊙'], ['horizontal', 'Horizontal', 'H'], ['vertical', 'Vertical', 'V'], ['parallel', 'Parallel', '∥'], ['perp', 'Perpendicular', '⟂'], ['equal', 'Equal', '='], ['tangent', 'Tangent', 'T'], ['midpoint', 'Midpoint', 'M'], ['symmetric', 'Symmetric', 'S'], ['fix', 'Fix', '⌖']];
const RULE = { horizontal: 'Horizontal', vertical: 'Vertical', parallel: 'Parallel', perp: 'Perpendicular', tangent: 'Tangent', 'tangent-cc': 'Tangent', 'on-circle': 'On curve', 'on-line': 'On line', midpoint: 'Midpoint', equal: 'Equal', same: 'Equal radius', symmetric: 'Symmetric', fix: 'Fixed', 'fix-x': 'Fixed across', 'fix-y': 'Fixed up', dist: 'Length', hdist: 'Across', vdist: 'Up', radius: 'Radius', angle: 'Angle', coincident: 'Coincident' };
const WORLD = { xy: { o: [0, 0, 0], x: [1, 0, 0], y: [0, 1, 0] }, xz: { o: [0, 0, 0], x: [1, 0, 0], y: [0, 0, 1] }, yz: { o: [0, 0, 0], x: [0, 1, 0], y: [0, 0, 1] } };

export function sketcher(ctx) {
  const { THREE, wb, live, st, cv, camera } = ctx, $ = id => document.getElementById(id);
  const S = { on: false }, bar = $('skbar'), pan = $('skp'), inp = $('skdim');
  const v = a => new THREE.Vector3(...a);
  const w = p => { const f = S.f; return [0, 1, 2].map(k => f.o[k] + p[0] * f.x[k] + p[1] * f.y[k]); };
  const scr = p => { const s = wb.toScreen(null, w(p)); return [s[0], s[1]]; };
  const loc = (x, y) => { const ray = new THREE.Raycaster(), r = cv.getBoundingClientRect(); ray.setFromCamera(new THREE.Vector2((x - r.left) / r.width * 2 - 1, 1 - (y - r.top) / r.height * 2), camera()); const n = v(S.f.x).cross(v(S.f.y)), h = ray.ray.intersectPlane(new THREE.Plane().setFromNormalAndCoplanarPoint(n, v(S.f.o)), new THREE.Vector3()); if (!h) return [0, 0]; h.sub(v(S.f.o)); return [h.dot(v(S.f.x)), h.dot(v(S.f.y))]; };
  const px = () => { const a = scr([0, 0]), b = scr([1, 0]); return 1 / Math.max(1e-9, Math.hypot(b[0] - a[0], b[1] - a[1])); };

  function edges(part) {
    const on = [], all = [], f = S.f, n = v(f.x).cross(v(f.y)).toArray();
    for (const p of part ? [part] : st.parts.filter(q => q.root.visible)) for (const e of p.info.brep || []) { if (e.soft || e.flow) continue;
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
      if (o.edit != null) { const q = read(live.doc.nodes.find(n => n.id === o.edit).text, (live.doc.tags[o.edit] || {}).aux); m = q.m; host = q.host; for (const k in r.solve.pts) if (m.pts[k]) m.pts[k] = r.solve.pts[k]; for (const k in r.solve.vars) if (k in m.vars) m.vars[k] = r.solve.vars[k]; }
      else host = `(plane ${o.node})`;
    }
    if (!f) return ctx.status('this has no flat frame to sketch on');
    Object.assign(S, { on: true, f, m, host, aux: false, sides: S.sides || 6, err: '', add: false, title: o.title || (o.world ? { xy: 'Top plane', xz: 'Front plane', yz: 'Side plane' }[o.world] : o.node != null ? wb.nameOf(live.doc.nodes.find(n => n.id === (o.edit ?? o.node))) : ''), world: o.world, edit: o.edit ?? null, base: o.base ?? null, tool: o.edit != null ? 'select' : 'line', sel: [], hov: null, chain: null, tmp: null, dof: null, bad: [], red: [], back: [], msg: '', make: null, val: { Distance: toText('5') } });
    edges(o.part);
    wb.set([]);
    S.hint = $('hint').innerHTML; document.body.classList.add('sketching'); bar.hidden = pan.hidden = false;
    S.cam = ctx.lock(f, S.ref.flat());
    draw(); await solve();
  };
  S.close = () => { S.on = false; $('hint').innerHTML = S.hint; inp.hidden = true; document.body.classList.remove('sketching'); bar.hidden = pan.hidden = true; ctx.unlock(S.cam); ctx.dirty(); };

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
  const edit = async f => { keep(); S.err = ''; try { f(S.m); } catch (e) { S.m = JSON.parse(S.back.pop()); S.err = e.message; S.tmp = S.chain = null; return draw(); } prune(S.m, S.chain ? [S.chain.at, S.chain.first] : []); draw(); await solve(); };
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
  const degree = n => S.m.crv.filter(c => !c.k && c.t !== 'pt' && (c.a === n || c.b === n)), aux = () => S.aux ? { k: true } : {};
  function tangentAt(n) { const c = degree(n); if (c.length !== 1) return null; const d = c[0]; if (d.t === 'spl') { const q = curvePts(S.m, d.b === n ? d : back(d)), t = sub(q[q.length - 1], q[q.length - 2]); return { t: [t[0] / len(t), t[1] / len(t)], c: d }; } if (d.t === 'line') { const o = d.a === n ? d.b : d.a, t = sub(S.m.pts[n], S.m.pts[o]); return { t: [t[0] / len(t), t[1] / len(t)], c: d }; } const r = sub(S.m.pts[n], S.m.pts[d.o]), s = (d.b === n) === d.ccw ? 1 : -1; return { t: [-r[1] * s / len(r), r[0] * s / len(r)], c: d }; }
  function arcFrom(a, t, b) { const n = [-t[1], t[0]], e = sub(b, a), k = 2 * dot(n, e); if (Math.abs(k) < 1e-9) return null; const h = dot(e, e) / k; return { o: [a[0] + n[0] * h, a[1] + n[1] * h], r: Math.abs(h), ccw: h > 0 }; }

  async function click(p, e) {
    const m = S.m, u = px(), t = S.tool;
    if (t === 'line') {
      const c = S.chain, s = snap(p, c && m.pts[c.at]);
      if (!c) { keep(); const n = mk(m, s); S.chain = { at: n, first: n }; return draw(); }
      if (s.n === c.at) return;
      await edit(m2 => { const n = mk(m2, s); m2.crv.push({ t: 'line', a: c.at, b: n, ...aux() }); if (s.rule && !s.n) m2.cons.push({ k: s.rule, a: [c.at, n] }); S.chain = n === c.first || degree(n).length > 1 ? null : { at: n, first: c.first }; });
    } else if (t === 'rect') {
      const s = snap(p);
      if (!S.tmp) { S.tmp = { s }; return draw(); }
      const a = S.tmp.s, b = s; S.tmp = null;
      if (Math.abs(a.p[0] - b.p[0]) < u || Math.abs(a.p[1] - b.p[1]) < u) return draw();
      await edit(m2 => { const A = mk(m2, a), C = mk(m2, b), B = mk(m2, { p: [b.p[0], a.p[1]] }), D = mk(m2, { p: [a.p[0], b.p[1]] }); m2.crv.push(...[[A, B], [B, C], [C, D], [D, A]].map(([a2, b2]) => ({ t: 'line', a: a2, b: b2, ...aux() }))); m2.cons.push({ k: 'horizontal', a: [A, B] }, { k: 'vertical', a: [B, C] }, { k: 'horizontal', a: [D, C] }, { k: 'vertical', a: [A, D] }); });
    } else if (t === 'circle') {
      const s = snap(p);
      if (!S.tmp) { S.tmp = { s }; return draw(); }
      const a = S.tmp.s, r = len(sub(s.p, a.p)); S.tmp = null;
      if (r < 2 * u) return draw();
      await edit(m2 => { const o = mk(m2, a), q = `r${++m2.n}`; m2.vars[q] = r; m2.crv.push({ t: 'circle', o, r: q, ...aux() }); });
    } else if (t === 'arc') {
      const s = snap(p);
      if (!S.tmp) { S.tmp = { s, tan: s.n ? tangentAt(s.n) : null }; return draw(); }
      const a = S.tmp;
      if (a.tan) {
        const g = arcFrom(a.s.p, a.tan.t, s.p); S.tmp = null;
        if (!g) return draw();
        await edit(m2 => { const A = a.s.n, B = mk(m2, s), o = `p${++m2.n}`, q = `r${++m2.n}`; m2.pts[o] = g.o; m2.vars[q] = g.r; m2.crv.push({ t: 'arc', o, r: q, a: A, b: B, ccw: g.ccw, ...aux() }); m2.cons.push({ k: 'on-circle', a: [A, o, q] }, { k: 'on-circle', a: [B, o, q] }); if (a.tan.c.t !== 'spl') m2.cons.push(a.tan.c.t === 'line' ? { k: 'perp', a: [a.tan.c.a, a.tan.c.b, o, A] } : { k: 'on-line', a: [o, a.tan.c.o, A] }); });
      } else if (!a.e) { a.e = s; draw(); } else {
        const o = centre(a.s.p, p, a.e.p); S.tmp = null;
        if (!o) return draw();
        await edit(m2 => { const A = mk(m2, a.s), B = mk(m2, a.e), O = `p${++m2.n}`, q = `r${++m2.n}`; m2.pts[O] = o; m2.vars[q] = len(sub(o, a.s.p)); m2.crv.push({ t: 'arc', o: O, r: q, a: A, b: B, ccw: crs(sub(p, a.s.p), sub(a.e.p, p)) > 0, ...aux() }); m2.cons.push({ k: 'on-circle', a: [A, O, q] }, { k: 'on-circle', a: [B, O, q] }); });
      }
    } else if (t === 'spline') {
      const s = snap(p), ch = S.tmp;
      if (!ch) { S.tmp = { ps: [s] }; return draw(); }
      const L = ch.ps[ch.ps.length - 1], first = ch.ps[0], home = ch.ps.length > 2 && len(sub(first.p, s.p)) < 9 * u;
      if (e.detail > 1 || len(sub(L.p, s.p)) < 3 * u) return S.endSpline();
      ch.ps.push(home ? first : s);
      if (home || (s.n && degree(s.n).length)) return S.endSpline();
      draw();
    } else if (t === 'ellipse') {
      const s = snap(p, S.tmp && !S.tmp.e ? S.tmp.s.p : null);
      if (!S.tmp) { S.tmp = { s }; return draw(); }
      if (!S.tmp.e) { if (len(sub(s.p, S.tmp.s.p)) > 2 * u) S.tmp.e = s; return draw(); }
      const { s: o, e: a } = S.tmp, b = tip(o.p, a.p, s.p); S.tmp = null;
      if (len(sub(b, o.p)) < 2 * u) return draw();
      await edit(m2 => { const O = mk(m2, o), A = mk(m2, a), B = mk(m2, { p: b }); m2.crv.push({ t: 'ell', o: O, a: A, b: B, ...aux() }, { t: 'line', a: O, b: A, k: true }, { t: 'line', a: O, b: B, k: true }); m2.cons.push({ k: 'perp', a: [O, A, O, B] }); if (a.rule && !a.n) m2.cons.push({ k: a.rule, a: [O, A] }); });
    } else if (t === 'crect') {
      const s = snap(p);
      if (!S.tmp) { S.tmp = { s }; return draw(); }
      const o = S.tmp.s, d = sub(s.p, o.p); S.tmp = null;
      if (Math.abs(d[0]) < u || Math.abs(d[1]) < u) return draw();
      await edit(m2 => { const O = mk(m2, o), C = mk(m2, s), [A, B, D] = [[-1, -1], [1, -1], [-1, 1]].map(k => mk(m2, { p: [o.p[0] + k[0] * d[0], o.p[1] + k[1] * d[1]] })); m2.crv.push(...[[A, B], [B, C], [C, D], [D, A]].map(([a2, b2]) => ({ t: 'line', a: a2, b: b2, ...aux() })), { t: 'line', a: A, b: C, k: true }); m2.cons.push({ k: 'horizontal', a: [A, B] }, { k: 'vertical', a: [B, C] }, { k: 'horizontal', a: [D, C] }, { k: 'vertical', a: [A, D] }, { k: 'midpoint', a: [O, A, C] }); });
    } else if (t === 'poly') {
      const s = snap(p);
      if (!S.tmp) { S.tmp = { s }; return draw(); }
      const o = S.tmp.s; S.tmp = null;
      if (len(sub(s.p, o.p)) < 2 * u) return draw();
      await edit(m2 => polygon(m2, mk(m2, o), mk(m2, s), S.sides, aux()));
    } else if (t === 'slot') {
      const s = snap(p, S.tmp && !S.tmp.e ? S.tmp.s.p : null);
      if (!S.tmp) { S.tmp = { s }; return draw(); }
      if (!S.tmp.e) { if (len(sub(s.p, S.tmp.s.p)) > 2 * u) S.tmp.e = s; return draw(); }
      const { s: a, e: b } = S.tmp, r = slotR(a.p, b.p, s.p); S.tmp = null;
      if (r < u) return draw();
      await edit(m2 => { const A = mk(m2, a), B = mk(m2, b); slot(m2, A, B, r, aux()); if (b.rule && !b.n) m2.cons.push({ k: b.rule, a: [A, B] }); });
    } else if (t === 'point') {
      const s = snap(p); await edit(m2 => { m2.crv.push({ t: 'pt', a: mk(m2, s), k: true }); });
    } else if (t === 'corner') {
      const n = pointAt(p, 11 * u);
      if (!n) return;
      prompt2(scr(m.pts[n]), S.round || toText('2'), v => { S.round = v; return edit(m2 => { const k = kern(v); corner(m2, n, valueOf(k), k); }); });
    } else if (t === 'offset') {
      if (!S.tmp) { const c = curveAt(p, 9 * u); if (!c || m.crv[c.i].t === 'pt') return; S.tmp = { i: c.i }; S.sel = [{ c: c.i }]; return draw(); }
      const { i } = S.tmp, d = away(i, p); S.tmp = null; S.sel = [];
      prompt2(scr(p), toText(r3(Math.abs(d))), v => edit(m2 => { const k = kern(v), h = valueOf(k); if (!(h > 0)) throw new Error('Enter a distance above zero'); offset(m2, i, Math.sign(d) * h, /^[\d.]+$/.test(k) ? null : k); }));
    } else if (t === 'project') {
      const a = refAt(p, 9 * u); if (a) await edit(m2 => project(m2, a, centre));
    } else if (t === 'trim') {
      const c = curveAt(p, 9 * u); if (c) await edit(m2 => trim(m2, c.i, c.q));
    } else {
      const l = labelAt(e);
      if (l != null) return ask(l);
      const n = pointAt(p, 9 * u), c = n ? null : curveAt(p, 8 * u), it = n ? { p: n } : c ? { c: c.i } : null;
      if (t === 'dim') return dimClick(it);
      const eq = x => x.p === (it && it.p) && x.c === (it && it.c);
      if (e.detail === 2 && c && !S.sel.length) { S.sel = chainOf(m, c.i).seq.length > 1 ? m.crv.map((x, k) => k).filter(k => chainOf(m, c.i).seq.some(q => q.t === m.crv[k].t && [q.a, q.b].includes(m.crv[k].a) && [q.a, q.b].includes(m.crv[k].b))).map(k => ({ c: k })) : [it]; return draw(); }
      if (!it) S.sel = []; else if (S.sel.some(eq)) S.sel = S.sel.filter(x => !eq(x)); else S.sel = e.ctrlKey || e.metaKey || e.shiftKey || S.sel.length ? [...S.sel, it] : [it];
      draw();
    }
  }
  const kern = (v, d = 1) => toKernel(v, live.doc.params.map(p => p.name), d), valueOf = k => ctx.value(k);
  const tip = (o, a, p) => { const e = sub(a, o), l = len(e), r = crs(e, sub(p, o)) / l; return [o[0] - e[1] * r / l, o[1] + e[0] * r / l]; };
  S.endSpline = async () => { const ps = S.tool === 'spline' && S.tmp ? S.tmp.ps : []; S.tmp = null; if (ps.length < 2) return draw(); await edit(m => { const at = new Map(), n = ps.map(s => { if (!at.has(s)) at.set(s, mk(m, s)); return at.get(s); }); m.crv.push({ t: 'spl', a: n[0], b: n[n.length - 1], via: n.slice(1, -1), ...aux() }); }); };
  const slotR = (a, b, p) => { const d = sub(b, a); return Math.abs(crs(d, sub(p, a))) / len(d); };
  const refAt = (p, tol) => { let b = null; for (const a of S.ref) for (let k = 1; k < a.length; k++) { const s = seg(p, a[k - 1], a[k]); if (s.d < tol && (!b || s.d < b.d)) b = { d: s.d, a }; } return b && b.a; };
  const away = (i, p) => {
    const c = S.m.crv[i];
    if (c.t === 'circle') return len(sub(p, S.m.pts[c.o])) - S.m.vars[c.r];
    if (free(c)) return 1;
    const { seq } = chainOf(S.m, i); let b = null;
    for (const x of seq) { const q = curvePts(S.m, x, 96); for (let k = 1; k < q.length; k++) { const s = seg(p, q[k - 1], q[k]); if (!b || s.d < b.d) b = { d: s.d, side: crs(sub(q[k], q[k - 1]), sub(p, q[k - 1])) < 0 ? 1 : -1 }; } }
    return b.side * Math.max(b.d, 1e-6);
  };
  function prompt2(at, val, run) {
    inp.hidden = false; inp.innerHTML = `<input spellcheck="false" autocomplete="off" value="${esc(val)}">`;
    inp.style.left = `${at[0] + 12}px`; inp.style.top = `${at[1] - 14}px`;
    const box = inp.querySelector('input'); box.focus(); box.select();
    const done = async ok => { if (inp.hidden) return; box.blur(); inp.hidden = true; const v = box.value.trim(); if (ok && v) await run(v); else draw(); };
    box.onkeydown = e => { e.stopPropagation(); if (e.key === 'Enter') done(true); if (e.key === 'Escape') done(false); };
    S.done = done;
  }
  const lineOf = x => x && x.c != null && S.m.crv[x.c] && S.m.crv[x.c].t === 'line' ? S.m.crv[x.c] : null, roundOf = x => x && x.c != null && S.m.crv[x.c] && S.m.crv[x.c].r ? S.m.crv[x.c] : null;
  function dimClick(it) {
    if (!it) { S.sel = []; inp.hidden = true; return draw(); }
    const P = S.m.pts, last = S.sel[S.sel.length - 1], l = lineOf(it), r = roundOf(it);
    let c = null;
    const gap = (n, q) => { const h = Math.abs(crs(sub(P[q.b], P[q.a]), sub(P[n], P[q.a]))) / len(sub(P[q.b], P[q.a])); if (h > 1e-6) c = { k: 'radius', gap: [n, q.a, q.b], a: ['', r9(h)] }; };
    if (r) c = { k: 'radius', a: [r.r, r9(S.m.vars[r.r])] };
    else if (it.p && lineOf(last)) gap(it.p, lineOf(last));
    else if (l && last && last.p) gap(last.p, l);
    else if (l && lineOf(last) && last.c !== it.c) { const q = lineOf(last), a = sub(P[q.b], P[q.a]), b = sub(P[l.b], P[l.a]), d = Math.atan2(crs(a, b), dot(a, b)) * 180 / Math.PI; if (Math.abs(crs(a, b)) > 1e-6 * len(a) * len(b)) c = { k: 'angle', a: [q.a, q.b, l.a, l.b, r3(d)] }; else gap(q.a, l); }
    else if (l) c = { k: 'dist', a: [l.a, l.b, r9(len(sub(P[l.b], P[l.a])))] };
    else if (it.p && last && last.p && last.p !== it.p) c = { k: 'dist', a: [last.p, it.p, r9(len(sub(P[it.p], P[last.p])))] };
    S.sel = [...S.sel.slice(-1), it];
    draw();
    if (c) ask(null, c);
  }
  function ask(i, fresh) {
    const c = fresh || S.m.cons[i], n = NAMES[c.k], q = label(c), P = S.m.pts, round = full(c);
    inp.hidden = false;
    inp.innerHTML = `<input spellcheck="false" value="${esc(textOf(c, true))}">${fresh && c.k === 'dist' ? '<button data-k="hdist" title="Horizontal distance">↔</button><button data-k="vdist" title="Vertical distance">↕</button>' : ''}`;
    inp.style.left = `${q[0] - 40}px`; inp.style.top = `${q[1] - 14}px`;
    const box = inp.querySelector('input'); box.focus(); box.select();
    const done = async ok => {
      if (inp.hidden) return;
      box.blur(); inp.hidden = true; let val = box.value.trim(); S.sel = [];
      if (!ok || !val) return draw();
      try { val = kern(val, c.k === 'angle' ? 0 : 1); if (round) val = /^-?[\d.]+$/.test(val) ? r9(val / 2) : `(/ ${val} 2)`; } catch (e) { S.err = e.message; return draw(); }
      let old = -1;
      if (fresh && !c.gap) old = S.m.cons.findIndex(d => d.k === c.k && d.a.slice(0, n).join() === c.a.slice(0, n).join());
      await edit(m2 => { if (c.gap) { const [p, a, b] = c.gap, w = `r${++m2.n}`; m2.vars[w] = +c.a[1]; m2.crv.push({ t: 'pt', a: p, r: w, k: true }); m2.cons.push({ k: 'tangent', a: [a, b, p, w] }, { k: 'radius', a: [w, val] }); return; } const d = { k: c.k, a: [...c.a.slice(0, n), val] }; if (fresh && old < 0) m2.cons.push(d); else m2.cons[fresh ? old : i] = d; });
    };
    box.onkeydown = e => { e.stopPropagation(); if (e.key === 'Enter') done(true); if (e.key === 'Escape') done(false); };
    inp.querySelectorAll('[data-k]').forEach(b => { b.onclick = () => { const k = b.dataset.k === 'hdist' ? 0 : 1; let [a, z] = c.a; if (P[z][k] < P[a][k]) [a, z] = [z, a]; inp.hidden = true; ask(null, { k: b.dataset.k, a: [a, z, r9(P[z][k] - P[a][k])] }); }; });
    S.done = done;
  }
  const full = c => c.k === 'radius' && !c.gap && S.m.crv.some(x => x.t === 'circle' && x.r === c.a[0]);
  const gapOf = c => { if (c.gap) return c.gap; if (c.k !== 'radius') return null; const x = S.m.crv.find(q => q.r === c.a[0]); if (!x || x.t !== 'pt') return null; const t = S.m.cons.find(q => q.k === 'tangent' && q.a[3] === c.a[0]); return t ? [t.a[2], t.a[0], t.a[1]] : null; };
  const footOf = g => { const [n, a, b] = g.map(k => S.m.pts[k]), d = sub(b, a), t = dot(sub(n, a), d) / dot(d, d); return [a[0] + t * d[0], a[1] + t * d[1]]; };
  function textOf(c, bare) {
    const v = c.a[NAMES[c.k]], fine = x => x.startsWith('(') || !/^-?[\d.]+$/.test(x) ? toText(x) : String(+(+toText(x)).toFixed(unit.len === 'in' ? 4 : 3));
    if (c.k === 'angle') return bare ? v : `${v}°`;
    if (full(c)) { const t = /^-?[\d.]+$/.test(v) ? fine(r9(v * 2)) : /^\(\/ .* 2\)$/.test(v) ? toText(v.slice(3, -3)) : `2*${toText(v)}`; return bare ? t : `⌀${t}`; }
    return `${bare || c.k !== 'radius' || gapOf(c) ? '' : 'R'}${fine(v)}`;
  }
  const mid = (a, b) => [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2];
  function spot(c) {
    const P = S.m.pts, a = c.a;
    const g0 = gapOf(c); if (g0) return { q: scr(mid(P[g0[0]], footOf(g0))) };
    if (c.k === 'radius') { const d = S.m.crv.find(x => x.r === a[0]), o = d && P[d.o], r = S.m.vars[a[0]]; return { q: o ? scr([o[0] + r * 0.75, o[1] + r * 0.75]) : [0, 0] }; }
    if (c.k === 'angle') { const q = mid(P[a[0]], P[a[1]]), s = mid(P[a[2]], P[a[3]]); return { q: scr(mid(q, s)) }; }
    const s = scr(P[a[0]]), t = scr(P[a[1]]);
    if (c.k === 'hdist') return { q: [(s[0] + t[0]) / 2, Math.max(s[1], t[1]) + 26], out: [0, 1], half: [(t[0] - s[0]) / 2, 0] };
    if (c.k === 'vdist') return { q: [Math.max(s[0], t[0]) + 34, (s[1] + t[1]) / 2], out: [1, 0], half: [0, (t[1] - s[1]) / 2] };
    const d = sub(t, s), L = len(d) || 1; let nrm = [d[1] / L, -d[0] / L];
    const g = centroid(); if (g && dot(nrm, sub(g, mid(s, t))) > 0) nrm = [-nrm[0], -nrm[1]];
    return { q: [(s[0] + t[0]) / 2 + nrm[0] * 24, (s[1] + t[1]) / 2 + nrm[1] * 24], out: nrm, half: [d[0] / 2, d[1] / 2] };
  }
  const clash = (a, b) => a[0] < b[2] && b[0] < a[2] && a[1] < b[3] && b[1] < a[3];
  const inked = (o, w) => { const [x, y] = o.q, [i, j] = (o.half || [0, 0]).map(Math.abs), r = [[x - w, y - 11, x + w, y + 11]]; if (o.half && Math.min(i, j) < 1) r.push([x - i - 2, y - j - 2, x + i + 2, y + j + 2]); return r; };
  function spots() {
    const at = new Map(), used = [], all = S.m.cons.filter(c => DIMS.has(c.k)).map(c => ({ c, o: spot(c), w: textOf(c).length * 3.8 + 7 }));
    all.sort((a, b) => (a.o.out ? Math.hypot(...a.o.half) : 0) - (b.o.out ? Math.hypot(...b.o.half) : 0));
    for (const { c, o, w } of all) {
      let ink = inked(o, w);
      for (let k = 0; k < 12 && o.out && ink.some(x => used.some(y => clash(x, y))); k++) { o.q = [o.q[0] + o.out[0] * 12, o.q[1] + o.out[1] * 12]; ink = inked(o, w); }
      used.push(...ink); at.set(c, o.q);
    }
    return at;
  }
  const label = c => spots().get(c) || spot(c).q;
  const centroid = () => { const q = Object.values(S.m.pts).map(scr); return q.length ? [q.reduce((s, x) => s + x[0], 0) / q.length, q.reduce((s, x) => s + x[1], 0) / q.length] : null; };
  const labelAt = e => { let b = null; const at = spots(); S.m.cons.forEach((c, i) => { if (!DIMS.has(c.k)) return; const q = at.get(c), d = Math.hypot(q[0] - e.clientX, (q[1] - e.clientY) * 1.6); if (d < 20 && (!b || d < b.d)) b = { d, i }; }); return b ? b.i : null; };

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
    if (ls.length && n > 1 && ps.length === 0) { const ax = lineOf(s[n - 1]); if (ax) o.mirror = m => mirror(m, s.slice(0, -1).map(x => m.crv[x.c]), m.crv[s[n - 1].c]); }
    return o;
  };
  S.construction = async () => { const cs = S.sel.filter(x => x.c != null).map(x => x.c); if (!cs.length) { S.aux = !S.aux; return draw(); } await edit(m => { const on = cs.some(i => !m.crv[i].k); for (const i of cs) { if (m.crv[i].t === 'pt') continue; if (on) m.crv[i].k = true; else delete m.crv[i].k; } }); };
  S.rule = async k => { const f = rules()[k]; if (!f) return; S.sel = S.sel.slice(); await edit(m => { f(m); S.sel = []; }); };
  S.setTool = t => { S.tool = t; S.chain = S.tmp = null; S.sel = []; inp.hidden = true; S.err = ''; prune(S.m); draw(); };
  S.remove = async () => { if (!S.sel.length) return; const cs = new Set(S.sel.filter(x => x.c != null).map(x => x.c)), ps = new Set(S.sel.filter(x => x.p).map(x => x.p)); S.sel = []; await edit(m => { m.crv.forEach(c => { if (c.t === 'spl') { c.via = c.via.filter(n => !ps.has(n)); if (c.a !== c.b && ps.has(c.a) && c.via.length) c.a = c.via.shift(); if (c.a !== c.b && ps.has(c.b) && c.via.length) c.b = c.via.pop(); } }); m.crv = m.crv.filter((c, i) => !cs.has(i) && !ptsOf(c).some(n => ps.has(n))); }); };

  S.down = e => { const p = loc(e.clientX, e.clientY); S.press = { x: e.clientX, y: e.clientY, p }; if (S.done && !inp.hidden && S.tool !== 'dim') S.done(true); if (S.tool === 'select') { const n = pointAt(p, 9 * px()); if (n) S.press.n = n; else { const c = curveAt(p, 8 * px()); if (c && S.m.crv[c.i].r) S.press.r = S.m.crv[c.i]; else if (c) S.press.l = S.m.crv[c.i]; } } };
  S.move = e => {
    const p = loc(e.clientX, e.clientY), q = S.press;
    if (q && S.tool === 'select' && (S.drag || Math.hypot(e.clientX - q.x, e.clientY - q.y) > 3) && (q.n || q.r || q.l)) {
      if (!S.drag) { keep(); S.drag = { p: q.n, at: q.p }; }
      if (q.n) S.m.pts[q.n] = p;
      else if (q.r) S.m.vars[q.r.r] = Math.max(1e-3, len(sub(p, S.m.pts[q.r.o])));
      else { const d = sub(p, S.drag.at); for (const n of new Set(ptsOf(q.l))) S.m.pts[n] = [S.m.pts[n][0] + d[0], S.m.pts[n][1] + d[1]]; S.drag.at = p; }
      for (const k of q.n ? [q.n] : q.r ? [q.r.r] : ptsOf(q.l)) moved.add(k);
      solve(); return;
    }
    S.at = p; S.hov = DRAWS.has(S.tool) ? { s: snap(p, S.chain ? S.m.pts[S.chain.at] : ['slot', 'ellipse'].includes(S.tool) && S.tmp && !S.tmp.e ? S.tmp.s.p : null) } : { n: pointAt(p, 9 * px()), c: (curveAt(p, 8 * px()) || {}).i };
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
    else if (k === 'enter' && S.tool === 'spline' && S.tmp) S.endSpline();
    else if (k === 'enter') { S.chain = null; prune(S.m); draw(); }
    else if (k === 'delete' || k === 'backspace') S.remove();
    else if (k === 'x') S.construction();
    else if (k === 'f') ctx.lock(S.f, [...S.ref.flat(), ...S.m.crv.flatMap(c => curvePts(S.m, c))]);
    else if (k === 'h' || k === 'v') S.rule(k === 'h' ? 'horizontal' : 'vertical');
    else { const t = TOOLS.find(x => x[2].toLowerCase() === k); if (t) S.setTool(t[0]); }
    return true;
  };

  const lineNo = (a, b) => { const i = S.m.crv.findIndex(c => c.t === 'line' && ((c.a === a && c.b === b) || (c.a === b && c.b === a))); return i < 0 ? 'two points' : `line ${i + 1}`; };
  const curveNo = r => { const i = S.m.crv.findIndex(c => c.r === r); return i < 0 ? 'a curve' : `${S.m.crv[i].t} ${i + 1}`; };
  const says = c => {
    const a = c.a, g = gapOf(c), arc = c.k === 'perp' ? S.m.crv.findIndex(x => x.t === 'arc' && x.o === a[2] && (x.a === a[3] || x.b === a[3])) : -1;
    if (arc >= 0) return `Tangent<i>${lineNo(a[0], a[1])}, arc ${arc + 1}</i>`;
    const name = g ? 'Distance' : full(c) ? 'Diameter' : RULE[c.k] || c.k;
    const on = g ? lineNo(g[1], g[2]) : ['parallel', 'perp', 'equal', 'angle'].includes(c.k) ? `${lineNo(a[0], a[1])}, ${lineNo(a[2], a[3])}`.replace('two points, two points', 'an arc end') : c.k === 'tangent' ? `${lineNo(a[0], a[1])}, ${curveNo(a[3])}` : c.k === 'tangent-cc' ? `${curveNo(a[1])}, ${curveNo(a[3])}` : c.k === 'same' ? `${curveNo(a[0])}, ${curveNo(a[1])}` : c.k === 'radius' ? curveNo(a[0]) : c.k === 'on-circle' ? curveNo(a[2]) : ['on-line', 'midpoint'].includes(c.k) ? lineNo(a[1], a[2]) : c.k === 'symmetric' ? `about ${lineNo(a[2], a[3])}` : c.k.startsWith('fix') ? 'a point' : lineNo(a[0], a[1]);
    return `${name}${DIMS.has(c.k) ? ` ${textOf(c).replace(/^[R⌀]/, '')}` : ''}<i>${on}</i>`;
  };
  function state() {
    const m = S.m, g = loops(m);
    if (!m.crv.some(c => !c.k)) return ['', 'Draw a closed outline'];
    if (S.bad.length || S.msg) return ['fail', S.msg];
    if (g.many.length) return ['na', `More than two curves meet at ${g.many.length} point${g.many.length > 1 ? 's' : ''}; trim one`];
    if (g.open.length && pathOf(m)) return ['ok', `One open path of ${pathOf(m).n} piece${pathOf(m).n === 1 ? '' : 's'}: sweep along it, or close it to make an outline`];
    if (g.open.length) return ['na', `The outline is open at ${g.open.length} point${g.open.length === 1 ? '' : 's'}`];
    if (S.dof === 0) return ['ok', 'Fully constrained'];
    return ['na', S.dof == null ? 'Solving' : `${S.dof} size${S.dof === 1 ? '' : 's'} or position${S.dof === 1 ? '' : 's'} still free`];
  }
  function draw() {
    if (!S.on) return;
    const [cls, txt] = state(), ok = rules(), g = loops(S.m), rail = pathOf(S.m), closed = S.m.crv.some(c => !c.k) && (!g.open.length || rail) && !g.many.length && !S.bad.length && !S.msg;
    const btn = k => { const t = TOOLS.find(x => x[0] === k); return `<button data-tool="${k}" class="${S.tool === k ? 'on' : ''}" title="${t[1]} (${t[2]})">${icon('sk-' + k)}<span>${SHORT[k] || t[1]}</span></button>`; };
    bar.innerHTML = GROUPS.map(([g, ks]) => `<div class="rg"><div class="rb">${ks.map(btn).join('')}</div><label>${g}</label></div>`).join('') + `<div class="rg"><div class="rb"><button data-x="aux" class="${S.aux ? 'on' : ''}" title="Construction (X): guide lines that are not part of the outline">${icon('sk-aux')}<span>Construction</span></button><button data-x="mirror"${ok.mirror ? '' : ' disabled'} title="Select curves, then the mirror line last">${icon('sk-mirror')}<span>Mirror</span></button></div><label>Helpers</label></div>${S.tool === 'poly' ? `<div class="rg opt"><label class="prm"><span>Sides</span><input id="sk-n" value="${S.sides}"></label></div>` : ''}`;
    bar.querySelectorAll('[data-tool]').forEach(b => { b.onclick = () => S.setTool(b.dataset.tool); });
    bar.querySelector('[data-x=aux]').onclick = S.construction; bar.querySelector('[data-x=mirror]').onclick = () => S.rule('mirror');
    const sn = bar.querySelector('#sk-n'); if (sn) { sn.onkeydown = e => { e.stopPropagation(); if (e.key === 'Enter') sn.blur(); }; sn.onchange = () => { const n = +sn.value; if (Number.isInteger(n) && n >= 3 && n <= 64) S.sides = n; draw(); }; }
    $('hint').textContent = `${SAY[S.tool]} · Right drag pan · Wheel zoom · Ctrl+Z undo`;
    const has = S.base != null || live.doc.parts.length, makes = S.edit != null ? [['save', 'Save sketch']] : rail ? [['sweep', 'Sweep'], ['none', 'Sketch only']] : [...(has ? [['add', 'Join'], ['remove', 'Cut']] : []), ['create', 'New body'], ['spin', 'Revolve'], ['none', 'Sketch only']];
    if (!S.make || !makes.some(x => x[0] === S.make)) S.make = makes[0][0];
    const keepIn = document.activeElement && document.activeElement.id === 'sk-h';
    pan.innerHTML = `<h3>${S.edit != null ? esc(S.title) : 'New sketch'}</h3>${S.edit == null && S.title ? `<div class="sub">on ${esc(S.title)}</div>` : ''}
      <div class="skst ${cls}" data-dof="${S.dof ?? ''}">${esc(txt)}</div>
      <h4>Constraints</h4><div class="rules">${RULES.map(([k, n]) => `<button data-rule="${k}" title="${n}"${ok[k] ? '' : ' disabled'}>${n}</button>`).join('')}</div><h4>Applied<em>${S.m.cons.length}</em></h4><div class="cons">${S.m.cons.map((c, i) => `<div class="con${S.bad.includes(i + 1) ? ' bad' : S.red.includes(i + 1) ? ' red' : ''}" data-c="${i}"><span>${says(c)}</span>${S.red.includes(i + 1) ? '<em>redundant</em>' : ''}<button data-x="${i}" title="Remove">×</button></div>`).join('') || '<div class="none">none</div>'}</div>
      <h4>Finish</h4>${makes.length > 1 ? `<div class="seg skmk">${makes.map(([k, n]) => `<button data-mk="${k}" class="${S.make === k ? 'on' : ''}">${n}</button>`).join('')}</div>` : ''}
      ${['add', 'remove', 'create'].includes(S.make) && !(S.make === 'remove' && S.thru) ? `<label class="prm"><span>${S.make === 'remove' ? 'Depth' : 'Height'}</span><input id="sk-h" value="${esc(S.val.Distance)}" spellcheck="false"><em>${unit.len}</em></label>` : ''}
      ${S.make === 'remove' ? `<label class="chk"><input type="checkbox" id="sk-thru"${S.thru ? ' checked' : ''}>Through all</label>` : ''}${S.make === 'create' ? `<label class="chk"><input type="checkbox" id="sk-both"${S.both ? ' checked' : ''}>Half to each side</label>` : ''}${S.make === 'spin' ? '<p class="tip">Finish opens the revolve with a live preview. It turns about the vertical axis of the sketch, so keep the outline on one side of it.</p>' : ''}${S.make === 'sweep' ? '<p class="tip">Finish opens the sweep with a live preview. Lines and arcs must run smoothly into each other.</p>' : ''}
      ${S.err ? `<div class="fnote bad"><span>${esc(S.err)}</span></div>` : ''}
      <div class="acts"><button id="sk-ok" class="go"${closed ? '' : ' disabled'}>Finish</button><button id="sk-no">Cancel</button></div>`;
    pan.querySelectorAll('[data-rule]').forEach(b => { b.onclick = () => S.rule(b.dataset.rule); });
    for (const [k, v] of [['thru', '#sk-thru'], ['both', '#sk-both']]) { const i = pan.querySelector(v); if (i) i.onchange = () => { S[k] = i.checked; draw(); }; }
    pan.querySelectorAll('.con').forEach(r => { r.onmouseenter = () => { S.look = +r.dataset.c; ctx.dirty(); }; r.onmouseleave = () => { S.look = null; ctx.dirty(); }; });
    pan.querySelectorAll('[data-x]').forEach(b => { b.onclick = () => edit(m => { m.cons.splice(+b.dataset.x, 1); }); });
    pan.querySelectorAll('[data-mk]').forEach(b => { b.onclick = () => { S.make = b.dataset.mk; draw(); }; });
    const h = pan.querySelector('#sk-h');
    if (h) { h.oninput = () => { S.val.Distance = h.value.trim(); }; h.onkeydown = e => { if (e.key === 'Enter') S.finish(); }; if (keepIn) h.focus(); }
    pan.querySelector('#sk-ok').onclick = S.finish; pan.querySelector('#sk-no').onclick = S.close;
    ctx.dirty();
  }
  const half = (h, s) => /^[\d.]+$/.test(h) ? r9(s * h / 2) : s < 0 ? `(- 0 (/ ${h} 2))` : `(/ ${h} 2)`;
  S.finish = async () => {
    if (ctx.blocked()) return null;
    if (busy) await busy;
    const text = write(S.m, S.host), same = '(intent same 0 0 0 0)', tag = id => { const v = packAux(S.m), had = S.edit != null && (live.doc.tags[id] || {}).aux; return v ? [`(tag ${id} aux ${v})`] : had ? [`(delete-tag ${id} aux)`] : []; };
    let r, H;
    try { H = kern(S.val.Distance || '5'); } catch (e) { S.err = e.message; draw(); return null; }
    if (S.edit != null) r = await ctx.apply([`(node ${S.edit} ${text} ${same})`, ...tag(S.edit)], `edit ${S.title}`);
    else {
      const steps = [], base = S.base ?? live.doc.parts[live.doc.parts.length - 1], first = S.world && S.world !== 'xy' ? 1 : 0;
      if (first) steps.push({ make: () => `(plane ${S.world})`, mat: 'same' });
      steps.push({ make: ids => first ? write(S.m, `(plane ${ids[0]})`) : text, mat: 'same' });
      if (S.make === 'add') steps.push({ make: ids => `(pad ${base} (sketch ${ids[first]}) ${H})`, mat: 'add', base });
      if (S.make === 'remove') steps.push({ make: ids => `(pocket ${base} (sketch ${ids[first]}) ${S.thru ? 'through' : H})`, mat: 'remove', base });
      if (S.make === 'create') steps.push({ make: ids => `(prism (sketch ${ids[first]}) ${S.both ? `${half(H, -1)} ${half(H, 1)}` : `0 ${H}`})`, mat: 'create' });
      r = await wb.many(steps, ['none', 'spin', 'sweep'].includes(S.make) ? 'sketch' : `sketch and ${{ add: 'join', remove: 'cut', create: 'new body', spin: 'revolve' }[S.make]}`, ids => tag(ids[first]));
    }
    if (r.ok) { const to = S.edit == null && { spin: 'Revolve sketch', sweep: 'Swept bar' }[S.make]; S.close(); if (to) wb.startNamed(to); } else { S.err = ctx.why((r.why || [])[0] || r.out); draw(); }
    return r;
  };

  const poly = (q, cls) => `<polyline class="${cls}" points="${q.map(p => scr(p).map(x => x.toFixed(1)).join()).join(' ')}"/>`;
  const dotAt = (p, cls, r = 3.5) => { const s = scr(p); return `<circle class="${cls}" cx="${s[0].toFixed(1)}" cy="${s[1].toFixed(1)}" r="${r}"/>`; };
  S.layer = () => {
    if (!S.on) return '';
    const m = S.m, badOf = new Set(S.bad.flatMap(i => (m.cons[i - 1] || { a: [] }).a.slice(0, NAMES[(m.cons[i - 1] || {}).k] || 0)));
    const hot = c => S.bad.length && (c.t === 'line' ? badOf.has(c.a) && badOf.has(c.b) : badOf.has(c.r));
    let h = S.ref.map(a => poly(a, S.tool === 'project' ? 'skr use' : 'skr')).join('') + dotAt([0, 0], 'sko', 4);
    const lk = S.look != null && m.cons[S.look] ? new Set(m.cons[S.look].a.slice(0, NAMES[m.cons[S.look].k])) : null, seen = c => lk && (c.t === 'line' ? lk.has(c.a) && lk.has(c.b) : c.r && lk.has(c.r));
    h += m.crv.map((c, i) => c.t === 'pt' ? '' : poly(curvePts(m, c, 96), `skc${c.k ? ' aux' : ''}${seen(c) ? ' hv' : ''}${hot(c) ? ' bad' : S.dof === 0 ? ' done' : ''}${S.sel.some(x => x.c === i) ? ' on' : ''}${S.hov && S.hov.c === i ? ' hv' : ''}`)).join('');
    for (const n in m.pts) h += dotAt(m.pts[n], `skd${S.sel.some(x => x.p === n) ? ' on' : ''}${S.hov && S.hov.n === n ? ' hv' : ''}${badOf.has(n) && S.bad.length ? ' bad' : ''}`);
    const count = {}, at = spots();
    m.cons.forEach((c, i) => {
      const cls = S.bad.includes(i + 1) ? ' bad' : S.red.includes(i + 1) ? ' red' : '';
      if (DIMS.has(c.k)) {
        const q = at.get(c) || label(c), P = m.pts, a = c.a;
        if (c.k === 'dist' || c.k === 'hdist' || c.k === 'vdist') { const s = scr(P[a[0]]), t = scr(P[a[1]]); let s1, t1; if (c.k === 'hdist') { s1 = [s[0], q[1]]; t1 = [t[0], q[1]]; } else if (c.k === 'vdist') { s1 = [q[0], s[1]]; t1 = [q[0], t[1]]; } else { const o = sub(q, mid(s, t)); s1 = [s[0] + o[0], s[1] + o[1]]; t1 = [t[0] + o[0], t[1] + o[1]]; } h += `<path class="skl${cls}" d="M${s}L${s1}L${t1}L${t}"/>`; }
        const g0 = gapOf(c); if (g0) h += `<path class="skl${cls}" d="M${scr(P[g0[0]])}L${scr(footOf(g0))}"/>`;
        const tx = textOf(c);
        h += `<rect class="skb${cls}" x="${q[0] - tx.length * 3.8 - 5}" y="${q[1] - 9}" width="${tx.length * 7.6 + 10}" height="18" rx="4"/><text class="skt${cls}" x="${q[0]}" y="${q[1] + 4}">${esc(tx)}</text>`;
      } else if (GLYPH[c.k] !== '·') {
        const ps = c.a.slice(0, NAMES[c.k]).filter(n => m.pts[n]).map(n => scr(m.pts[n])), two = c.k === 'parallel' || c.k === 'perp' || c.k === 'equal' ? [ps.slice(0, 2), ps.slice(2, 4)] : [ps.slice(0, 2)];
        for (const t of two) { if (!t.length) continue; const q = t.length > 1 ? mid(t[0], t[1]) : [t[0][0] + 6, t[0][1] - 4], k = q.map(x => Math.round(x / 8)).join(), o = count[k] = (count[k] || 0) + 1; h += `<text class="skg${cls}" x="${q[0] + 8 + (o - 1) * 12}" y="${q[1] - 6}">${GLYPH[c.k]}</text>`; }
      }
    });
    if (S.tool === 'spline' && S.tmp) h += S.tmp.ps.map(s => dotAt(s.p, 'skd')).join('');
    if (S.hov && S.hov.s && DRAWS.has(S.tool)) {
      const s = S.hov.s, p = s.p, t = S.tmp; let note = s.what || '';
      if (S.tool === 'line' && S.chain) { const a = m.pts[S.chain.at]; h += poly([a, p], 'skp'); note = `${len2(len(sub(p, a)))}${s.rule ? ' ' + GLYPH[s.rule] : ''}${note ? ' · ' + note : ''}`; }
      if (S.tool === 'rect' && t) { const a = t.s.p; h += poly([a, [p[0], a[1]], p, [a[0], p[1]], a], 'skp'); note = `${len2(Math.abs(p[0] - a[0]))} × ${len2(Math.abs(p[1] - a[1]))}`; }
      if (S.tool === 'circle' && t) { const r = len(sub(p, t.s.p)); h += poly(curvePts({ pts: { o: t.s.p }, vars: { r } }, { t: 'circle', o: 'o', r: 'r' }, 96), 'skp'); note = `⌀ ${len2(2 * r)}`; }
      if (S.tool === 'arc' && t) { const g = t.tan ? arcFrom(t.s.p, t.tan.t, p) : t.e ? (o => o && { o, r: len(sub(o, t.s.p)), ccw: crs(sub(S.at, t.s.p), sub(t.e.p, S.at)) > 0 })(centre(t.s.p, S.at, t.e.p)) : null, e = t.e ? t.e.p : p; h += g ? poly(curvePts({ pts: { o: g.o, a: t.s.p, b: e }, vars: { r: g.r } }, { t: 'arc', o: 'o', r: 'r', a: 'a', b: 'b', ccw: g.ccw }, 96), 'skp') : poly([t.s.p, e], 'skp'); note = g ? `R ${len2(g.r)}` : note; }
      if (S.tool === 'spline' && t) { const q = t.ps.map(x => x.p), z = len(sub(q[q.length - 1], p)) > 1e-6 ? [...q, p] : q; h += poly(z.length > 1 ? through(z) : z, 'skp'); }
      if (S.tool === 'ellipse' && t) { const o = t.s.p, a = t.e ? t.e.p : p, b = t.e ? tip(o, a, p) : null; h += poly([o, a], 'skp') + (b ? poly(oval(o, a, b), 'skp') : ''); note = b ? `${len2(2 * len(sub(a, o)))} × ${len2(2 * len(sub(b, o)))}` : len2(len(sub(a, o))); }
      if (S.tool === 'crect' && t) { const o = t.s.p, d = sub(p, o); h += poly([[-1, -1], [1, -1], [1, 1], [-1, 1], [-1, -1]].map(k => [o[0] + k[0] * d[0], o[1] + k[1] * d[1]]), 'skp'); note = `${len2(2 * Math.abs(d[0]))} × ${len2(2 * Math.abs(d[1]))}`; }
      if (S.tool === 'poly' && t) { const o = t.s.p, d = sub(p, o), a0 = Math.atan2(d[1], d[0]), r = len(d); h += poly(Array.from({ length: S.sides + 1 }, (_, k) => [o[0] + r * Math.cos(a0 + TAU * k / S.sides), o[1] + r * Math.sin(a0 + TAU * k / S.sides)]), 'skp'); note = `R ${len2(r)}`; }
      if (S.tool === 'slot' && t) { const b = t.e ? t.e.p : p, a = t.s.p, L = len(sub(b, a)); if (L > 1e-9) { const r = t.e ? slotR(a, b, p) : 0, a0 = Math.atan2(b[1] - a[1], b[0] - a[0]), half2 = (o, s) => Array.from({ length: 17 }, (_, k) => [o[0] + r * Math.cos(a0 + s + Math.PI * k / 16), o[1] + r * Math.sin(a0 + s + Math.PI * k / 16)]); const q = [...half2(b, -Math.PI / 2), ...half2(a, Math.PI / 2)]; h += poly([...q, q[0]], 'skp'); note = t.e ? `${len2(2 * r)} wide` : len2(L); } }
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
      const { m } = read(n.text, (d.tags[n.id] || {}).aux); Object.assign(m.pts, r.solve.pts); Object.assign(m.vars, r.solve.vars);
      S.loose.push({ id: n.id, lines: m.crv.filter(c => !c.k).map(c => curvePts(m, c, 96).map(p => [0, 1, 2].map(j => r.frame.o[j] + p[0] * r.frame.x[j] + p[1] * r.frame.y[j]))) });
    }
    ctx.dirty();
  };
  S.looseLayer = () => S.on ? '' : (S.loose || []).flatMap(s => s.lines).map(l => `<polyline class="skf" points="${l.map(p => { const s = wb.toScreen(null, p); return `${s[0].toFixed(1)},${s[1].toFixed(1)}`; }).join(' ')}"/>`).join('');
  return S;
}
