const sub = (a, b) => [a[0] - b[0], a[1] - b[1]], add = (a, b, k = 1) => [a[0] + b[0] * k, a[1] + b[1] * k], len = a => Math.hypot(a[0], a[1]), dot = (a, b) => a[0] * b[0] + a[1] * b[1], crs = (a, b) => a[0] * b[1] - a[1] * b[0], unit = a => { const l = len(a) || 1; return [a[0] / l, a[1] / l]; };
const r9 = x => { const v = +(+x).toFixed(9); return String(v === 0 ? 0 : v); };
const P = (m, p) => { const n = `p${++m.n}`; m.pts[n] = [...p]; return n; };
const R = (m, r) => { const n = `r${++m.n}`; m.vars[n] = r; return n; };
export const own = c => c.t === 'circle' || c.t === 'ell' || (c.t === 'spl' && c.a === c.b);
export const free = c => c.t === 'spl' || c.t === 'ell';
export const names = c => [c.a, c.b, c.o, ...(c.via || [])].filter(Boolean);
export const back = c => ({ ...c, a: c.b, b: c.a, ccw: !c.ccw, ...(c.via ? { via: [...c.via].reverse() } : {}) });
export function through(ps, n = 16) {
  const shut = ps.length > 3 && len(sub(ps[0], ps[ps.length - 1])) < 1e-12, N = ps.length - 1, h = ps.slice(1).map((p, i) => len(sub(p, ps[i])) || 1e-9), s = h.map((x, i) => [(ps[i + 1][0] - ps[i][0]) / x, (ps[i + 1][1] - ps[i][1]) / x]);
  if (N < 1) return ps;
  let d = ps.map(() => [0, 0]);
  const at = (i, k) => {
    if (!shut && (i === 0 || i === N)) return (3 * s[i ? N - 1 : 0][k] - d[i ? N - 1 : 1][k]) / 2;
    const p = i === 0 ? N - 1 : i - 1, q = i === N ? 0 : i;
    return (3 * (h[q] * s[p][k] + h[p] * s[q][k]) - h[q] * d[p][k] - h[p] * d[i === N ? 1 : i + 1][k]) / (2 * (h[p] + h[q]));
  };
  for (let t = 0; t < 60; t++) d = d.map((_, i) => [at(i, 0), at(i, 1)]);
  const out = [ps[0]];
  for (let i = 0; i < N; i++) for (let j = 1; j <= n; j++) { const u = j / n, v = 1 - u; out.push([0, 1].map(k => v * v * (1 + 2 * u) * ps[i][k] + u * u * (1 + 2 * v) * ps[i + 1][k] + h[i] * u * v * (v * d[i][k] - u * d[i + 1][k]))); }
  return out;
}
export function oval(o, a, b, n = 96) {
  const e = sub(a, o), l = len(e) || 1, r = crs(e, sub(b, o)) / l, f = [-e[1] * r / l, e[0] * r / l];
  return Array.from({ length: n + 1 }, (_, i) => { const t = 2 * Math.PI * i / n; return [0, 1].map(k => o[k] + Math.cos(t) * e[k] + Math.sin(t) * f[k]); });
}
const say = t => { throw new Error(t); };

export function polygon(m, o, v, n, k) {
  const c = m.pts[o], a = m.pts[v], d = sub(a, c), r = len(d), a0 = Math.atan2(d[1], d[0]), q = R(m, r), ps = [v];
  for (let i = 1; i < n; i++) { const t = a0 + 2 * Math.PI * i / n; ps.push(P(m, [c[0] + r * Math.cos(t), c[1] + r * Math.sin(t)])); }
  m.crv.push({ t: 'circle', o, r: q, k: true });
  ps.forEach((p, i) => { m.crv.push({ t: 'line', a: p, b: ps[(i + 1) % n], ...k }); m.cons.push({ k: 'on-circle', a: [p, o, q] }); });
  for (let i = 1; i < n; i++) m.cons.push({ k: 'equal', a: [ps[0], ps[1], ps[i], ps[(i + 1) % n]] });
}
export function slot(m, A, B, r, k) {
  const a = m.pts[A], b = m.pts[B], u = unit(sub(b, a)), n = [-u[1], u[0]], q = R(m, r);
  const p = [P(m, add(a, n, -r)), P(m, add(b, n, -r)), P(m, add(b, n, r)), P(m, add(a, n, r))];
  m.crv.push({ t: 'line', a: p[0], b: p[1], ...k }, { t: 'arc', o: B, r: q, a: p[1], b: p[2], ccw: true, ...k }, { t: 'line', a: p[2], b: p[3], ...k }, { t: 'arc', o: A, r: q, a: p[3], b: p[0], ccw: true, ...k }, { t: 'line', a: A, b: B, k: true });
  for (const [x, o] of [[p[0], A], [p[1], B], [p[2], B], [p[3], A]]) m.cons.push({ k: 'on-circle', a: [x, o, q] });
  m.cons.push({ k: 'perp', a: [p[0], p[1], A, p[0]] }, { k: 'perp', a: [p[0], p[1], B, p[1]] }, { k: 'perp', a: [p[2], p[3], B, p[2]] }, { k: 'perp', a: [p[2], p[3], A, p[3]] });
}
export function corner(m, n, r, text) {
  const at = m.crv.filter(c => !c.k && (c.a === n || c.b === n));
  if (at.length !== 2 || at.some(c => c.t !== 'line')) say('Pick a corner where two straight lines meet');
  const o = m.pts[n], ends = at.map(c => c.a === n ? c.b : c.a), d = ends.map(e => unit(sub(m.pts[e], o))), half = Math.acos(Math.max(-1, Math.min(1, dot(d[0], d[1])))) / 2;
  if (half < 1e-4 || Math.PI / 2 - half < 1e-4) say('Those lines run straight on, so there is no corner to round');
  const t = r / Math.tan(half), room = Math.min(...ends.map(e => len(sub(m.pts[e], o))));
  if (t >= room - 1e-9) say(`That radius is too large here. Use less than ${(room * Math.tan(half)).toFixed(3).replace(/\.?0+$/, '')} mm`);
  const [A, B] = d.map(x => P(m, add(o, x, t))), b = unit(add(d[0], d[1])), O = P(m, add(o, b, r / Math.sin(half))), q = R(m, r);
  at.forEach((c, i) => { if (c.a === n) c.a = [A, B][i]; else c.b = [A, B][i]; });
  m.crv.push({ t: 'arc', o: O, r: q, a: A, b: B, ccw: crs(sub(m.pts[A], m.pts[O]), sub(m.pts[B], m.pts[O])) > 0 }, { t: 'pt', a: n, k: true });
  m.cons.push({ k: 'on-line', a: [n, ends[0], A] }, { k: 'on-line', a: [n, ends[1], B] }, { k: 'on-circle', a: [A, O, q] }, { k: 'on-circle', a: [B, O, q] }, { k: 'perp', a: [ends[0], A, O, A] }, { k: 'perp', a: [ends[1], B, O, B] }, { k: 'radius', a: [q, text || r9(r)] });
}
export function mirror(m, set, axis) {
  const [X, Y] = [axis.a, axis.b], o = m.pts[X], u = unit(sub(m.pts[Y], o)), map = new Map();
  const over = p => { const d = sub(p, o), h = dot(d, u), v = [d[0] - h * u[0], d[1] - h * u[1]]; return { p: [p[0] - 2 * v[0], p[1] - 2 * v[1]], off: len(v) }; };
  const to = n => { if (!map.has(n)) { const q = over(m.pts[n]); if (q.off < 1e-7) map.set(n, n); else { const k = P(m, q.p); map.set(n, k); m.cons.push({ k: 'symmetric', a: [n, k, X, Y] }); } } return map.get(n); };
  for (const c of set) {
    if (c === axis) continue;
    const e = { ...c, ...(c.via ? { via: c.via.map(to) } : {}) }; for (const k of ['a', 'b', 'o']) if (c[k]) e[k] = to(c[k]);
    if (c.t === 'arc') e.ccw = !c.ccw;
    if (c.t === 'line' && ((e.a === c.a && e.b === c.b) || (e.a === c.b && e.b === c.a))) continue;
    if (own(c) && names(e).every(n => names(c).includes(n))) continue;
    m.crv.push(e);
  }
}
export function chainOf(m, i) {
  const at = {}; m.crv.forEach((c, k) => { if (!c.k && !own(c)) for (const p of [c.a, c.b]) (at[p] = at[p] || []).push(k); });
  const out = [i], go = (p, front) => { let k = out[front ? 0 : out.length - 1]; while (at[p] && at[p].length === 2) { const j = at[p].find(x => x !== k); if (out.includes(j)) return true; front ? out.unshift(j) : out.push(j); const c = m.crv[j]; p = c.a === p ? c.b : c.a; k = j; } return false; };
  const c = m.crv[i], closed = go(c.b, false); if (!closed) go(c.a, true);
  let p = null; const seq = out.map((k, n) => { const d = m.crv[k], nx = m.crv[out[(n + 1) % out.length]]; if (p === null) p = out.length === 1 || (nx && (d.b === nx.a || d.b === nx.b) && (out.length > 2 || n || true)) ? d.a : d.b; const f = d.a === p, r = f ? { ...d } : back(d); p = r.b; return r; });
  return { seq, closed };
}
export function offset(m, i, d, text) {
  const c = m.crv[i], s = Math.sign(d), h = Math.abs(d);
  if (c.t === 'circle') { const r = m.vars[c.r] + d; if (r <= 1e-6) say('The offset is larger than the circle'); m.crv.push({ t: 'circle', o: c.o, r: R(m, r), ...(c.k ? { k: true } : {}) }); m.cons.push({ k: 'radius', a: [m.crv[m.crv.length - 1].r, r9(r)] }); return; }
  if (free(c) || (!own(c) && chainOf(m, i).seq.some(free))) say('Offset works on lines, circles and arcs. To thicken a spline, make the body and use Shell');
  const { seq, closed } = chainOf(m, i), N = seq.length, nrm = u => [u[1] * s, -u[0] * s];
  const dir = (x, end) => { if (x.t === 'line') return unit(sub(m.pts[x.b], m.pts[x.a])); const r = unit(sub(m.pts[end ? x.b : x.a], m.pts[x.o])); return x.ccw ? [-r[1], r[0]] : [r[1], -r[0]]; };
  const radius = x => m.vars[x.r] + (x.ccw ? 1 : -1) * s * h;
  if (seq.some(x => x.t === 'arc' && radius(x) <= 1e-6)) say('An arc is too tight for that offset');
  const lines = seq.some(x => x.t === 'line'), w = R(m, h), base = seq[0].a, pts = [], join = [];
  if (lines) { m.crv.push({ t: 'pt', a: base, r: w, k: true }); m.cons.push({ k: 'radius', a: [w, text || r9(h)] }); }
  for (let k = 0; k <= N; k++) {
    if (k === N && closed) { pts.push(pts[0]); break; }
    const x = seq[(k - 1 + N) % N], y = seq[k % N], end = !closed && (k === 0 || k === N), v = m.pts[k === N ? seq[N - 1].b : y.a];
    if (end) { const t = k ? dir(x, true) : dir(y, false); pts.push(P(m, add(v, nrm(t), h))); join.push('end'); continue; }
    const p = dir(x, true), q = dir(y, false), z = crs(p, q);
    if (Math.abs(z) < 1e-6 && dot(p, q) > 0) { pts.push(P(m, add(v, nrm(p), h))); join.push('smooth'); }
    else if (x.t === 'line' && y.t === 'line' && Math.abs(z) > 1e-6) { const a = add(v, nrm(p), h), b = add(v, nrm(q), h); pts.push(P(m, add(a, p, crs(sub(b, a), q) / z))); join.push('corner'); }
    else say('Offset works on lines, circles and arcs that run on smoothly');
  }
  seq.forEach((x, k) => {
    const a = pts[k], b = pts[k + 1];
    if (x.t === 'line') {
      if (dot(sub(m.pts[b], m.pts[a]), sub(m.pts[x.b], m.pts[x.a])) <= 0) say('That offset is wider than the outline');
      m.crv.push({ t: 'line', a, b, ...(x.k ? { k: true } : {}) }); m.cons.push({ k: 'parallel', a: [x.a, x.b, a, b] }, { k: 'tangent', a: [a, b, x.a, w] });
      if (join[k] === 'end' && k === 0) m.cons.push({ k: 'perp', a: [x.a, x.b, x.a, a] });
      if (!closed && k === N - 1) m.cons.push({ k: 'perp', a: [x.a, x.b, x.b, b] });
    } else {
      const q = R(m, radius(x)); m.crv.push({ t: 'arc', o: x.o, r: q, a, b, ccw: x.ccw }); const L = closed || k ? seq[(k - 1 + N) % N] : null, T = closed || k < N - 1 ? seq[(k + 1) % N] : null, round = closed && !lines;
      m.cons.push({ k: 'on-circle', a: [a, x.o, q] });
      if (!(T && T.t === 'line') && !(round && k === N - 1)) m.cons.push({ k: 'on-circle', a: [b, x.o, q] });
      if (!L || L.t === 'line') m.cons.push({ k: 'on-line', a: [a, x.o, x.a] });
      m.cons.push({ k: 'on-line', a: [b, x.o, x.b] });
      if (!lines && !k) m.cons.push({ k: 'radius', a: [q, r9(radius(x))] });
    }
  });
}
export function project(m, a, centre) {
  const z = a[a.length - 1], fix = p => { for (const n in m.pts) if (len(sub(m.pts[n], p)) < 1e-6) return n; const n = P(m, p); m.cons.push({ k: 'fix', a: [n, r9(p[0]), r9(p[1])] }); return n; };
  if (a.length === 2) { const x = fix(a[0]), y = fix(z); if (!m.crv.some(c => c.t === 'line' && ((c.a === x && c.b === y) || (c.a === y && c.b === x)))) m.crv.push({ t: 'line', a: x, b: y }); return; }
  const c = centre(a[0], a[Math.floor(a.length / 3)], a[Math.floor(2 * a.length / 3)]), r = c && len(sub(a[0], c));
  if (!c || !a.every(q => Math.abs(len(sub(q, c)) - r) < 1e-3 * r)) say('Only straight and round edges can be used');
  const o = fix(c);
  if (len(sub(a[0], z)) < 1e-6) { const q = R(m, r); m.crv.push({ t: 'circle', o, r: q }); m.cons.push({ k: 'radius', a: [q, r9(r)] }); return; }
  const q = R(m, r), A = fix(a[0]), B = fix(z); m.crv.push({ t: 'arc', o, r: q, a: A, b: B, ccw: crs(sub(a[1], a[0]), sub(a[2], a[1])) > 0 }); m.cons.push({ k: 'radius', a: [q, r9(r)] });
}
const enc = c => [c.t, c.a || '', c.b || '', c.o || '', c.r || '', c.t === 'arc' && c.ccw ? 1 : '', ...(c.via ? [c.via.join('+')] : [])].join('.');
export const packAux = m => m.crv.filter(c => c.k).map(enc).join('_');
export function takeAux(m, text) {
  for (const s of (text || '').split('_').filter(Boolean)) {
    const [t, a, b, o, r, w, via] = s.split('.'), c = { t, k: true, ...(a ? { a } : {}), ...(b ? { b } : {}), ...(o ? { o } : {}), ...(r ? { r } : {}), ...(t === 'arc' ? { ccw: !!w } : {}), ...(t === 'spl' ? { via: (via || '').split('+').filter(Boolean) } : {}) };
    if (names(c).every(n => m.pts[n]) && (!r || r in m.vars)) m.crv.push(c);
  }
}
