const HELV = '278 278 355 556 556 889 667 191 333 333 389 584 278 333 278 278 556 556 556 556 556 556 556 556 556 556 278 278 584 584 584 556 1015 667 667 722 722 667 611 778 722 278 500 667 556 833 722 778 667 778 722 667 611 722 667 944 667 667 611 278 278 278 469 556 333 556 556 500 556 556 278 556 556 222 222 500 222 833 556 556 556 556 333 500 278 556 500 722 500 500 500 334 260 334 584'.split(' ').map(Number);
const wide = (s, h) => [...s].reduce((t, c) => t + (HELV[c.charCodeAt(0) - 32] || (c === 'Ø' ? 778 : 556)), 0) * h / 1000;
const SCALES = [100, 50, 20, 10, 5, 2, 1, 1 / 2, 1 / 5, 1 / 10, 1 / 20, 1 / 50, 1 / 100, 1 / 200, 1 / 500];
export const PAPER = { A4: [297, 210], A3: [420, 297], A2: [594, 420], Letter: [279.4, 215.9], Tabloid: [431.8, 279.4] };
export const scaleName = s => s >= 1 ? `${+s.toFixed(3)}:1` : `1:${+(1 / s).toFixed(3)}`;

export function readDxf(dxf) {
  const l = dxf.split(/\r?\n/).map(x => x.trim()), out = [];
  let on = false, e = null;
  for (let i = 0; i + 1 < l.length; i += 2) {
    const k = +l[i], v = l[i + 1];
    if (k === 2 && v === 'ENTITIES') { on = true; continue; }
    if (k === 0) { if (e) out.push(e); e = null; if (v === 'ENDSEC') on = false; if (on) e = { t: v }; continue; }
    if (e) e[k] = v;
  }
  return out.map(x => x.t === 'LINE' ? { t: 'line', on: x[8], a: [+x[10], +x[20]], b: [+x[11], +x[21]] } : { t: 'text', on: x[8], a: [+x[10], +x[20]], h: +x[40], s: x[1] || '' });
}

function chain(segs) {
  const key = p => `${Math.round(p[0] * 1e4)},${Math.round(p[1] * 1e4)}`, at = new Map(), used = new Set(), out = [];
  segs.forEach((s, i) => { for (const p of s) { const k = key(p); if (!at.has(k)) at.set(k, []); at.get(k).push(i); } });
  const next = (p, i) => { const c = at.get(key(p)); if (c.length !== 2) return -1; const j = c[0] === i ? c[1] : c[0]; return used.has(j) ? -1 : j; };
  const walk = (i, p) => { const l = []; for (let j = i, q = p; ;) { j = next(q, j); if (j < 0) break; used.add(j); q = key(segs[j][0]) === key(q) ? segs[j][1] : segs[j][0]; l.push(q); } return l; };
  segs.forEach((s, i) => { if (used.has(i)) return; used.add(i); const f = walk(i, s[1]), b = walk(i, s[0]); out.push([...b.reverse(), s[0], s[1], ...f]); });
  return out;
}

export function readViews(dxf) {
  const all = readDxf(dxf), name = n => all.find(e => e.t === 'text' && e.s === n && e.h === 3.5), at = {};
  for (const n of ['FRONT', 'TOP', 'LEFT']) { const e = name(n); at[n] = { o: [e.a[0], e.a[1] + 14] }; }
  const ink = all.filter(e => e.t === 'line' && /VISIBLE|HIDDEN|THIN|CENTER/.test(e.on));
  const of = p => p[1] >= at.FRONT.o[1] - 4 ? p[0] >= at.LEFT.o[0] - 4 ? 'LEFT' : 'FRONT' : 'TOP';
  const V = {};
  for (const n of ['FRONT', 'TOP', 'LEFT']) {
    const mine = ink.filter(e => of([(e.a[0] + e.b[0]) / 2, (e.a[1] + e.b[1]) / 2]) === n), hard = mine.filter(e => e.on !== 'CENTER').flatMap(e => [e.a, e.b]);
    const [ox, oy] = at[n].o, x1 = Math.max(...hard.map(p => p[0])), y1 = Math.max(...hard.map(p => p[1])), rel = p => [p[0] - ox, p[1] - oy], lines = {};
    for (const k of ['VISIBLE', 'HIDDEN', 'THIN', 'CENTER']) { const s = mine.filter(e => e.on === k).map(e => [rel(e.a), rel(e.b)]); lines[k] = k === 'CENTER' ? s : chain(s); }
    V[n] = { w: x1 - ox, h: y1 - oy, lines };
  }
  const head = all.find(e => e.t === 'text' && e.s === 'HOLES AND DIAMETERS'), rows = [];
  if (head) {
    const cells = all.filter(e => e.t === 'text' && e.a[1] < head.a[1] - 8 && e.a[0] >= head.a[0] - 1e-6);
    for (const y of [...new Set(cells.map(e => e.a[1]))].sort((a, b) => b - a)) { const r = cells.filter(e => e.a[1] === y).sort((a, b) => a.a[0] - b.a[0]).map(e => e.s); rows.push(r.length === 5 ? { tag: r[0], view: r[1], x: +r[2], y: +r[3], size: r[4] } : { tag: r[0], size: r[1] }); }
    for (const e of all.filter(q => q.t === 'text' && q.h === 2.5 && rows.some(r => r.tag === q.s) && (q.a[0] < head.a[0] - 1e-6 || q.a[1] > head.a[1]))) { const n = of(e.a); (V[n].tags = V[n].tags || []).push({ s: e.s, at: [e.a[0] - at[n].o[0], e.a[1] - at[n].o[1]] }); }
  }
  return { V, rows };
}

export function pictorial(m) {
  const s = Math.SQRT1_2, r = [s, s, 0], u = [-1 / Math.sqrt(6), 1 / Math.sqrt(6), 2 / Math.sqrt(6)], d = [1 / Math.sqrt(3), -1 / Math.sqrt(3), 1 / Math.sqrt(3)];
  const dot = (a, x, y, z) => a[0] * x + a[1] * y + a[2] * z, n = m.pos.length / 3, P = new Float64Array(3 * n);
  let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
  for (let i = 0; i < n; i++) { const a = [m.pos[3 * i], m.pos[3 * i + 1], m.pos[3 * i + 2]]; P[3 * i] = dot(r, ...a); P[3 * i + 1] = dot(u, ...a); P[3 * i + 2] = dot(d, ...a); x0 = Math.min(x0, P[3 * i]); x1 = Math.max(x1, P[3 * i]); y0 = Math.min(y0, P[3 * i + 1]); y1 = Math.max(y1, P[3 * i + 1]); }
  const N = 1100, k = N / Math.max(x1 - x0, y1 - y0, 1e-9), W = Math.ceil((x1 - x0) * k) + 3, H = Math.ceil((y1 - y0) * k) + 3, Z = new Float32Array(W * H).fill(-Infinity);
  const X = i => (P[3 * i] - x0) * k + 1, Y = i => (P[3 * i + 1] - y0) * k + 1, nt = m.idx.length / 3, side = new Int8Array(nt);
  for (let t = 0; t < nt; t++) {
    const [a, b, c] = [m.idx[3 * t], m.idx[3 * t + 1], m.idx[3 * t + 2]], ax = X(a), ay = Y(a), bx = X(b), by = Y(b), cx = X(c), cy = Y(c), A = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax);
    side[t] = A > 0 ? 1 : -1;
    if (Math.abs(A) < 1e-9) continue;
    for (let y = Math.max(0, Math.floor(Math.min(ay, by, cy))); y <= Math.min(H - 1, Math.ceil(Math.max(ay, by, cy))); y++) for (let x = Math.max(0, Math.floor(Math.min(ax, bx, cx))); x <= Math.min(W - 1, Math.ceil(Math.max(ax, bx, cx))); x++) {
      const w0 = ((bx - x) * (cy - y) - (by - y) * (cx - x)) / A, w1 = ((cx - x) * (ay - y) - (cy - y) * (ax - x)) / A, w2 = 1 - w0 - w1;
      if (w0 < -1e-6 || w1 < -1e-6 || w2 < -1e-6) continue;
      const z = w0 * P[3 * a + 2] + w1 * P[3 * b + 2] + w2 * P[3 * c + 2], q = y * W + x;
      if (z > Z[q]) Z[q] = z;
    }
  }
  const eps = 6 / k, segs = [];
  const seen = (x, y, z) => { const i = Math.round((x - x0) * k + 1), j = Math.round((y - y0) * k + 1); for (let q = -1; q <= 1; q++) for (let w = -1; w <= 1; w++) { const a = i + w, b = j + q; if (a < 0 || b < 0 || a >= W || b >= H || Z[b * W + a] <= z + eps) return true; } return false; };
  const put = (a, b) => {
    const c = Math.max(1, Math.ceil(Math.hypot(b[0] - a[0], b[1] - a[1]) * k / 4)), at = t => a.map((v, i) => v + (b[i] - v) * t);
    let from = null;
    for (let i = 0; i <= c; i++) { const ok = i < c && seen(...at((i + 0.5) / c)); if (ok && from === null) from = i; if (!ok && from !== null) { segs.push([at(from / c).slice(0, 2), at(i / c).slice(0, 2)]); from = null; } }
  };
  const turn = (x, y, z) => [dot(r, x, y, z), dot(u, x, y, z), dot(d, x, y, z)];
  for (let i = 0; i + 5 < m.edges.length; i += 6) put(turn(m.edges[i], m.edges[i + 1], m.edges[i + 2]), turn(m.edges[i + 3], m.edges[i + 4], m.edges[i + 5]));
  const half = new Map(), id = i => `${m.pos[3 * i]},${m.pos[3 * i + 1]},${m.pos[3 * i + 2]}`;
  for (let t = 0; t < nt; t++) for (let e = 0; e < 3; e++) {
    const a = m.idx[3 * t + e], b = m.idx[3 * t + (e + 1) % 3], back = half.get(`${id(b)}|${id(a)}`);
    if (back === undefined) half.set(`${id(a)}|${id(b)}`, t); else if (side[back] !== side[t] && m.fid[m.idx[3 * back]] === m.fid[a]) put([P[3 * a], P[3 * a + 1], P[3 * a + 2]], [P[3 * b], P[3 * b + 1], P[3 * b + 2]]);
  }
  const rel = p => [p[0] - x0, p[1] - y0];
  return { w: x1 - x0, h: y1 - y0, lines: chain(segs.map(q => q.map(rel))) };
}

const inches = (v, dp = 3) => { const s = (v / 25.4).toFixed(dp); return s.replace(/0+$/, '').replace(/\.$/, ''); };
export function compose({ views, iso, paper = 'A4', scale = null, third = false, inch = false, info }) {
  const { V, rows } = views, [W, H] = PAPER[paper], P = [], M = 10, num = v => inch ? inches(v) : String(+v.toFixed(3));
  const size = s => s.replaceAll('%%c', 'Ø').replace(/ THRU [\d.]+/g, ' THRU').replace(/\s+/g, ' ').replace(/(Ø| x | DEEP |, )(\d+(?:\.\d+)?)/g, (_, a, v) => a + num(+v));
  const line = (pts, w = 0.35, dash = null) => P.push({ t: 'line', pts, w, dash }), rule = (x1, y1, x2, y2, w = 0.25) => line([[x1, y1], [x2, y2]], w);
  const text = (x, y, h, s, a = 'l', bold = false, up = false) => P.push({ t: 'text', x, y, h, s: String(s), a, bold, up });
  const frame = (x, y, w, h, t = 0.25) => line([[x, y], [x + w, y], [x + w, y + h], [x, y + h], [x, y]], t);
  const arrow = (x, y, dx, dy) => P.push({ t: 'fill', pts: [[x, y], [x - 2.6 * dx - 0.45 * dy, y - 2.6 * dy + 0.45 * dx], [x - 2.6 * dx + 0.45 * dy, y - 2.6 * dy - 0.45 * dx]] });
  frame(M, M, W - 2 * M, H - 2 * M, 0.7);
  const cols = Math.round((W - 2 * M) / 50), rws = Math.round((H - 2 * M) / 50);
  for (let i = 0; i < cols; i++) { const x = M + (W - 2 * M) * i / cols, c = x + (W - 2 * M) / cols / 2; if (i) { rule(x, M - 4, x, M); rule(x, H - M, x, H - M + 4); } text(c, M - 4, 2.5, i + 1, 'm'); text(c, H - M + 1.6, 2.5, i + 1, 'm'); }
  for (let i = 0; i < rws; i++) { const y = M + (H - 2 * M) * i / rws, c = y + (H - 2 * M) / rws / 2 - 0.9, s = 'ABCDEFGH'[rws - 1 - i]; if (i) { rule(M - 4, y, M, y); rule(W - M, y, W - M + 4, y); } text(M - 3, c, 2.5, s, 'm'); text(W - M + 3, c, 2.5, s, 'm'); }
  const TW = 130, TH = 36, TX = W - M - TW, wx = V.FRONT.w, wz = V.FRONT.h, wy = V.TOP.h, gap = 20, pad = 16;
  const rowH = 5, tabW = rows.length ? 96 : 0, fold = r => size(r.size).split(', ').reduce((o, t) => { const l = o[o.length - 1]; if (l !== undefined && wide(`${l}, ${t}`, 2.5) < (r.view ? 36 : 82)) o[o.length - 1] = `${l}, ${t}`; else o.push(t); return o; }, []), notes = [...rows].sort((a, b) => a.tag.localeCompare(b.tag, 'en', { numeric: true })).map(r => ({ ...r, l: fold(r) })), rh = r => rowH + 3.6 * (r.l.length - 1), tabH = rows.length ? 7 + rowH + notes.reduce((t, r) => t + rh(r), 0) : 0;
  const area = { x: M + 2, y: M + 2, w: W - 2 * M - 4, h: H - 2 * M - 4 };
  const place = s => {
    const ww = s * (wx + wy) + gap, hh = s * (wz + wy) + gap, x = area.x + pad + (third ? s * wy + gap : 0), y = area.y + pad + Math.max(0, (area.h - hh - pad - 8) * 0.55);
    const at = third ? { FRONT: [x, y], TOP: [x, y + s * wz + gap], LEFT: [x - gap - s * wy, y] } : { TOP: [x, y], FRONT: [x, y + s * wy + gap], LEFT: [x + s * wx + gap, y + s * wy + gap] };
    const taken = [[TX, M + TH], ...(tabH ? [[area.x + area.w - tabW, M + TH + 3 + tabH]] : [])], low = { FRONT: 16, TOP: third ? 6 : 16, LEFT: 6 };
    const clash = Object.entries(at).some(([n, q]) => taken.some(([l, t]) => q[0] + s * V[n].w + 4 > l && q[1] - low[n] < t));
    return { at, ok: ww + pad + 4 <= area.w && hh + pad + 4 <= area.h && !clash };
  };
  const s = scale || SCALES.find(k => place(k).ok) || SCALES[SCALES.length - 1], { at, ok } = place(s), over = !ok;
  const INK = { VISIBLE: [0.5, null], THIN: [0.18, null], HIDDEN: [0.25, [2.4, 1.2]], CENTER: [0.18, [5, 1, 1, 1]] };
  for (const n of ['TOP', 'FRONT', 'LEFT']) {
    const v = V[n], [ox, oy] = at[n], to = p => [ox + s * p[0], oy + s * p[1]];
    for (const k of ['HIDDEN', 'THIN', 'CENTER', 'VISIBLE']) for (const l of v.lines[k]) line(l.map(to), ...INK[k]);
    for (const g of v.tags || []) { const p = to(g.at); text(p[0], p[1], 2.8, g.s); }
    text(ox + s * v.w / 2, oy - (n === 'TOP' || (third && n === 'LEFT') ? 6 : 15.5), 2.5, n, 'm');
  }
  const across = (x, y, w, v, off) => { const Y = y - off; rule(x, y - 1, x, Y - 1.5, 0.18); rule(x + w, y - 1, x + w, Y - 1.5, 0.18); const tight = w < wide(v, 3.2) + 7; if (tight) { rule(x - 6, Y, x, Y, 0.18); rule(x + w, Y, x + w + 6 + wide(v, 3.2) + 2, Y, 0.18); arrow(x, Y, 1, 0); arrow(x + w, Y, -1, 0); text(x + w + 7, Y + 0.9, 3.2, v); } else { rule(x, Y, x + w, Y, 0.18); arrow(x, Y, -1, 0); arrow(x + w, Y, 1, 0); text(x + w / 2, Y + 0.9, 3.2, v, 'm'); } };
  const updown = (x, y, h, v, off) => { const X = x - off; rule(x - 1, y, X - 1.5, y, 0.18); rule(x - 1, y + h, X - 1.5, y + h, 0.18); const tight = h < wide(v, 3.2) + 7; if (tight) { rule(X, y - 6, X, y, 0.18); rule(X, y + h, X, y + h + 6 + wide(v, 3.2) + 2, 0.18); arrow(X, y, 0, 1); arrow(X, y + h, 0, -1); text(X - 0.9, y + h + 7, 3.2, v, 'l', false, true); } else { rule(X, y, X, y + h, 0.18); arrow(X, y, 0, -1); arrow(X, y + h, 0, 1); text(X - 0.9, y + h / 2, 3.2, v, 'm', false, true); } };
  across(at.FRONT[0], at.FRONT[1], s * wx, num(wx), 9);
  updown(at.FRONT[0], at.FRONT[1], s * wz, num(wz), 9);
  updown(at.TOP[0], at.TOP[1], s * wy, num(wy), 9);
  if (rows.length) {
    const beside = area.x + area.w - tabW, tx = beside, ty = M + TH + 3 + tabH;
    text(tx, ty - 4, 3, 'HOLES AND DIAMETERS', 'l', true);
    const c = [0, 11, 26, 42, 58], top = ty - 6;
    ['TAG', 'VIEW', 'X', 'Y', 'SIZE'].forEach((h, i) => text(tx + c[i] + 1.2, top - 3.6, 2.3, h, 'l', true));
    let y = top - rowH;
    rule(tx, top, tx + tabW, top, 0.18); rule(tx, y, tx + tabW, y, 0.18);
    for (const r of notes) { const b = y - 3.6; [r.tag, ...(r.view ? [r.view, num(r.x), num(r.y)] : [])].forEach((v, i) => text(tx + c[i] + 1.2, b, 2.5, v)); r.l.forEach((v, i) => text(tx + (r.view ? c[4] : c[1]) + 1.2, b - 3.6 * i, 2.5, v)); y -= rh(r); rule(tx, y, tx + tabW, y, 0.18); }
    for (const x of [0, tabW]) rule(tx + x, top, tx + x, y, 0.18);
    text(tx, y - 2.6, 1.8, 'X and Y from the lower left corner of the view');
  }
  if (iso) {
    const low = M + TH + (rows.length ? tabH + 8 : 4), right = area.x + area.w, left = third ? at.FRONT[0] + s * wx + 8 : at.TOP[0] + s * wx + 8, up = third ? area.y + area.h : at.LEFT[1] - 19, wide2 = right - left, tall = up - low;
    const alt = third ? null : { l: at.LEFT[0] + s * wy + 8, b: low, w: right - at.LEFT[0] - s * wy - 8, h: area.y + area.h - low };
    const box = alt && alt.w * alt.h > wide2 * tall * 1.6 && alt.w > 30 ? alt : { l: left, b: low, w: wide2, h: tall }, q = Math.min(s, 0.86 * box.w / iso.w, 0.8 * box.h / iso.h);
    if (box.w > 22 && box.h > 18) { const k = SCALES.find(z => z <= q * 1.0001) || q, ox = box.l + (box.w - k * iso.w) / 2, oy = box.b + (box.h - k * iso.h) / 2 + 2; for (const l of iso.lines) line(l.map(p => [ox + k * p[0], oy + k * p[1]]), 0.3); text(ox + k * iso.w / 2, oy - 5, 2.5, k === s ? 'ISOMETRIC' : `ISOMETRIC ${scaleName(k)}`, 'm'); }
  }
  P.push({ t: 'fill', pts: [[TX, M], [TX + TW, M], [TX + TW, M + TH], [TX, M + TH]], white: true });
  frame(TX, M, TW, TH, 0.7);
  const cell = (x, y, w, h, k, v, big = 3, bold = false) => { frame(TX + x, M + y, w, h, 0.25); text(TX + x + 1.2, M + y + h - 2.6, 1.8, k); let z = big; const t = String(v ?? ''); while (z > 1.6 && wide(t, z) * (bold ? 1.08 : 1) > w - 3) z -= 0.1; text(TX + x + 1.4, M + y + 1.7, z, t, 'l', bold); };
  cell(0, 24, 90, 12, 'TITLE', info.title, 5, true); cell(90, 24, 40, 12, 'NUMBER', info.number, 3.4);
  cell(0, 16, 50, 8, 'MATERIAL', info.material); cell(50, 16, 40, 8, 'MASS', info.mass); cell(90, 16, 40, 8, 'GENERAL TOLERANCE', info.tolerance);
  cell(0, 8, 50, 8, 'DRAWN BY', info.by); cell(50, 8, 40, 8, 'DATE', info.date); cell(90, 8, 20, 8, 'SCALE', scaleName(s)); cell(110, 8, 20, 8, 'UNITS', inch ? 'inch' : 'mm');
  cell(0, 0, 50, 8, 'DESIGN', info.design); cell(50, 0, 40, 8, 'MADE WITH', 'BendCAD'); cell(110, 0, 20, 8, 'SHEET', `1/1  ${paper}`);
  frame(TX + 90, M, 20, 8, 0.25);
  const ring = (x, y, r) => line(Array.from({ length: 41 }, (_, i) => [x + r * Math.cos(i * Math.PI / 20), y + r * Math.sin(i * Math.PI / 20)]), 0.25), cx = TX + 100, cy = M + 4, cone = third ? cx + 4 : cx - 4, eye = third ? cx - 4 : cx + 4;
  ring(eye, cy, 1.3); ring(eye, cy, 2.5); line([[cone - 3, cy - 1.3], [cone + 3, cy - 2.5], [cone + 3, cy + 2.5], [cone - 3, cy + 1.3], [cone - 3, cy - 1.3]], 0.25);
  return { W, H, prims: P, scale: s, over, paper };
}

const e2 = x => +x.toFixed(3), xml = s => s.replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
export function toSvg({ W, H, prims }) {
  const f = p => `${e2(p[0])} ${e2(H - p[1])}`;
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${W} ${H}" preserveAspectRatio="xMidYMid meet"><rect width="${W}" height="${H}" fill="#fff"/>${prims.map(p => p.t === 'line' ? `<path d="M${p.pts.map(f).join('L')}" fill="none" stroke="#111" stroke-width="${p.w}" stroke-linecap="round" stroke-linejoin="round"${p.dash ? ` stroke-dasharray="${p.dash.join(' ')}"` : ''}/>` : p.t === 'fill' ? `<path d="M${p.pts.map(f).join('L')}Z" fill="${p.white ? '#fff' : '#111'}"/>` : `<text x="${e2(p.x)}" y="${e2(H - p.y)}" font-size="${p.h}" font-family="Helvetica, Arial, sans-serif" fill="#111"${p.bold ? ' font-weight="700"' : ''}${p.a === 'm' ? ' text-anchor="middle"' : ''}${p.up ? ` transform="rotate(-90 ${e2(p.x)} ${e2(H - p.y)})"` : ''}>${xml(p.s)}</text>`).join('')}</svg>`;
}

export function toPdf({ W, H, prims }, title = 'Drawing') {
  const k = 72 / 25.4, n = x => (x * k).toFixed(3).replace(/\.?0+$/, ''), lat = s => [...s].map(c => c.charCodeAt(0) < 256 ? c : '?').join(''), str = s => `(${lat(s).replace(/[\\()]/g, c => '\\' + c)})`, out = ['1 J 1 j'];
  for (const p of prims) {
    if (p.t === 'text') { const w = wide(p.s, p.h) * (p.bold ? 1.06 : 1), d = p.a === 'm' ? w / 2 : 0, [x, y] = p.up ? [p.x, p.y - d] : [p.x - d, p.y]; out.push(`BT /${p.bold ? 'B' : 'F'} ${n(p.h)} Tf ${p.up ? `0 1 -1 0 ${n(x)} ${n(y)}` : `1 0 0 1 ${n(x)} ${n(y)}`} Tm ${str(p.s)} Tj ET`); continue; }
    const path = p.pts.map((q, i) => `${n(q[0])} ${n(q[1])} ${i ? 'l' : 'm'}`).join(' ');
    out.push(p.t === 'fill' ? `${p.white ? '1 g' : '0 g'} ${path} h f 0 g` : `${n(p.w)} w [${(p.dash || []).map(n).join(' ')}] 0 d ${path} S`);
  }
  const body = out.join('\n'), now = new Date(), day = `D:${now.getFullYear()}${String(now.getMonth() + 1).padStart(2, '0')}${String(now.getDate()).padStart(2, '0')}`;
  const objs = ['<< /Type /Catalog /Pages 2 0 R >>', '<< /Type /Pages /Kids [3 0 R] /Count 1 >>', `<< /Type /Page /Parent 2 0 R /MediaBox [0 0 ${n(W)} ${n(H)}] /Contents 4 0 R /Resources << /Font << /F 5 0 R /B 6 0 R >> >> >>`, `<< /Length ${body.length} >>\nstream\n${body}\nendstream`, ...['Helvetica', 'Helvetica-Bold'].map(f => `<< /Type /Font /Subtype /Type1 /BaseFont /${f} /Encoding /WinAnsiEncoding >>`), `<< /Title ${str(title)} /Producer (BendCAD) /CreationDate (${day}) >>`];
  let t = '%PDF-1.4\n%\xe2\xe3\xcf\xd3\n'; const at = [];
  objs.forEach((o, i) => { at.push(t.length); t += `${i + 1} 0 obj\n${o}\nendobj\n`; });
  const x = t.length;
  t += `xref\n0 ${objs.length + 1}\n0000000000 65535 f \n${at.map(a => `${String(a).padStart(10, '0')} 00000 n \n`).join('')}trailer\n<< /Size ${objs.length + 1} /Root 1 0 R /Info 7 0 R >>\nstartxref\n${x}\n%%EOF\n`;
  return Uint8Array.from(t, c => c.charCodeAt(0));
}
