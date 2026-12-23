import { icon } from './icons.js';
import { api, esc, get, post, query, save } from './api.js';
import { toKernel, toText, evalKernel, unit, scale, show, showLen } from './units.js';
import { modal, toast } from './chrome.js';
import { plainWhy } from './dialog.js';
import { FINISHES } from './studio.js';
import { bar, plot, readField } from './field.js';
import { motion } from './motion.js';
import { PAPER, compose, pictorial, readViews, scaleName, toPdf, toSvg } from './sheet.js';

const $ = id => document.getElementById(id);
const add = (a, b, k = 1) => a.map((x, i) => x + b[i] * k), dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2], len = a => Math.hypot(...a);
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]], unitv = a => { const l = len(a) || 1; return a.map(x => x / l); }, less = (a, b) => add(a, b, -1);
const mid = v => v[0] <= 0 && v[1] >= 0 && Math.abs(v[0] + v[1]) <= v[1] - v[0] ? 0 : (v[0] + v[1]) / 2, sig = (x, n = 4) => x === 0 ? '0' : Math.abs(x) >= 1e5 || Math.abs(x) < 1e-4 ? x.toExponential(n - 1) : String(+x.toPrecision(n));
const pairs = t => [...t.matchAll(/\[(\S+), (\S+)\]/g)].map(m => [+m[1], +m[2]]);
const pv = t => `<em class="pv ${t.split('-')[0]}">${esc(t)}</em>`;
const row = (k, v, t = '') => `<dt>${k}</dt><dd>${v}</dd><dd>${t ? pv(t) : ''}</dd>`;
const whyOf = out => { const p = plainWhy((out.split('\n').find(l => /why:/.test(l)) || out.trim().split('\n').pop())); return `${p.text}${p.fix ? `. ${p.fix}` : ''}`; };

export function between(a, b) {
  if (a.t === 'point' && b.t === 'point') { const d = less(b.p, a.p); return { d: len(d), a: a.p, b: b.p, delta: d }; }
  if (b.t === 'point') { const r = between(b, a); return { ...r, a: r.b, b: r.a, delta: r.delta && r.delta.map(x => -x) }; }
  if (a.t === 'point') {
    if (b.t === 'plane') { const h = dot(less(a.p, b.p), b.n), q = add(a.p, b.n, -h); return { d: Math.abs(h), a: a.p, b: q, delta: less(q, a.p) }; }
    const q = add(b.p, b.d, dot(less(a.p, b.p), b.d)), v = less(q, a.p); return { d: len(v), a: a.p, b: q, delta: v };
  }
  const u = a.n || a.d, w = b.n || b.d, c = Math.min(1, Math.abs(dot(u, w))), same = !!a.n === !!b.n, ang = Math.acos(c) * 180 / Math.PI, deg = same ? ang : 90 - ang;
  if (a.t === 'plane' && b.t === 'plane') { if (ang > 1e-6) return { deg }; const r = between({ t: 'point', p: a.p }, b); return { ...r, deg: 0 }; }
  if (a.t === 'line' && b.t === 'line') {
    if (ang < 1e-6) { const r = between({ t: 'point', p: a.p }, b); return { ...r, deg: 0 }; }
    const n = unitv(cross(a.d, b.d)), h = dot(less(b.p, a.p), n), r = less(b.p, a.p), den = 1 - c * c, k = dot(a.d, b.d), s = (dot(r, a.d) - k * dot(r, b.d)) / den, q = add(a.p, a.d, s);
    return { d: Math.abs(h), a: q, b: add(q, n, h), deg, delta: n.map(x => x * h) };
  }
  if (deg > 1e-6) return { deg };
  const [l, p] = a.t === 'line' ? [a, b] : [b, a], r = between({ t: 'point', p: l.p }, p);
  return { ...r, deg: 0 };
}

export function tools(wb, c) {
  const { live, st } = c, T = {}, el = $('dlg');
  const faces = p => live.doc.faces[p.node] || [], facet = e => faces(e.part)[e.id] || {};
  const partOf = id => st.parts.find(p => p.node === id), sel = () => [...st.sel][0] || (st.parts.length === 1 ? st.parts[0] : null);
  const cur = () => sel() || st.parts[st.parts.length - 1];
  wb.marks = []; wb.shapes = '';
  const open = (o) => {
    if (c.blocked()) { toast('Still working on the last change'); return null; }
    if (wb.form) wb.stop(true);
    if (wb.tool) wb.tool.close();
    const was = st.selMode, t = { ...o, live: true };
    t.close = () => { t.live = false; wb.tool = null; wb.marks = []; wb.shapes = ''; c.preview(null); if (t.end) t.end(); wb.hov = null; wb.dialog(); if (st.selMode !== was) c.mode(was); else c.applyLook(); c.ribbon(); wb.gz.refresh(); };
    t.paint = () => {
      if (!t.live) return;
      el.hidden = false;
      el.innerHTML = `<div class="fform tool"><header>${icon(o.icon)}<h3>${esc(o.title)}</h3><button class="x" data-do="no" title="Close (Esc)">${icon('close')}</button></header>${t.body()}</div>`;
      el.querySelector('[data-do=no]').onclick = t.close;
      if (t.wire) t.wire(el);
      el.querySelectorAll('input:not([type=checkbox]),select').forEach(i => { i.addEventListener('keydown', e => { if (e.key === 'Escape') { e.stopPropagation(); t.close(); } if (e.key === 'Enter' && t.go) { e.preventDefault(); t.go(); } }); });
      c.applyLook(); c.dirty();
    };
    wb.tool = t; document.body.classList.add('dialog');
    if (o.mode && st.selMode !== o.mode) c.mode(o.mode); else wb.set([]);
    t.paint(); c.ribbon(); wb.gz.refresh();
    return t;
  };
  const bodies = (id, now, label = 'Body') => `<label class="prm"><span>${label}</span><select id="${id}">${live.doc.parts.map(p => `<option value="${p}"${p === now ? ' selected' : ''}>${esc(wb.bodyName(p))}</option>`).join('')}</select></label>`;
  const slot = (label, e, ask, k, on) => `<div class="slot${e ? '' : ' empty'}${on ? ' on' : ''}" data-slot="${k}"><span>${label}</span><div>${e ? `<button class="chip" data-clear="${k}">${esc(e.kind === 'face' ? wb.faceName(e) : e.kind === 'edge' ? `Edge ${e.id + 1}` : e.kind === 'vertex' ? 'Vertex' : wb.bodyName(e.part.node))}<b>×</b></button>` : `<i>${ask}</i>`}</div></div>`;
  const field = (id, label, v, u = unit.len) => `<label class="prm"><span>${label}</span><input id="${id}" value="${esc(v)}" spellcheck="false" autocomplete="off"><em>${u}</em></label>`;

  function shapeOf(e) {
    if (e.kind === 'vertex') return { t: 'point', p: wb.describe(e).at };
    if (e.kind === 'face') { const f = facet(e); return f.frame ? { t: 'plane', p: f.frame.o, n: unitv(f.frame.n) } : f.axis ? { t: 'line', p: f.axis.o, d: unitv(f.axis.d), r: f.radius && mid(f.radius) } : null; }
    const b = e.part.info.brep[e.id].pts, n = b.length / 3, P = k => [b[3 * k], b[3 * k + 1], b[3 * k + 2]], d = wb.describe(e);
    if (n === 2) return { t: 'line', p: P(0), d: unitv(less(P(1), P(0))), len: len(less(P(1), P(0))) };
    if (d.curve === 'circle') { const f = faces(e.part).find(x => (x.name === d.a || x.name === d.b) && x.axis), g = faces(e.part).find(x => (x.name === d.a || x.name === d.b) && x.frame); if (f) { const q = f.axis.o, u = unitv(f.axis.d), h = g ? dot(less(g.frame.o, q), g.frame.n) / (dot(u, g.frame.n) || 1) : dot(less(P(0), q), u); return { t: 'point', p: add(q, u, h), circle: d.dia }; } }
    return null;
  }
  const axisOf = e => { if (e.kind !== 'edge') return null; const d = wb.describe(e), f = d.curve === 'circle' && faces(e.part).find(x => (x.name === d.a || x.name === d.b) && x.axis); return f ? { t: 'line', p: f.axis.o, d: unitv(f.axis.d) } : null; };
  const line2 = (a, b, cls = 'ml') => { const p = wb.toScreen(null, a), q = wb.toScreen(null, b); return `<line class="${cls}" x1="${p[0].toFixed(1)}" y1="${p[1].toFixed(1)}" x2="${q[0].toFixed(1)}" y2="${q[1].toFixed(1)}"/>`; };
  const dotAt = (a, cls = 'md') => { const p = wb.toScreen(null, a); return `<circle class="${cls}" cx="${p[0].toFixed(1)}" cy="${p[1].toFixed(1)}" r="4"/>`; };
  const tagAt = (a, t) => { const p = wb.toScreen(null, a), W = t.length * 7.4 + 16; return `<g class="gzh"><rect x="${(p[0] - W / 2).toFixed(1)}" y="${(p[1] - 32).toFixed(1)}" width="${W}" height="24" rx="6"/><text x="${(p[0] - W / 2 + 8).toFixed(1)}" y="${(p[1] - 15.500).toFixed(1)}">${esc(t)}</text></g>`; };
  const layer = () => wb.tool && wb.tool.layer ? wb.tool.layer() : '';
  wb.layers.push(layer);

  T.measure = () => {
    const m = { got: [], res: null };
    const start = wb.ents.length ? wb.ents.slice(0, 2) : [...st.sel].length === 2 ? [...st.sel].map(p => ({ kind: 'part', part: p })) : [];
    const name = e => e.kind === 'face' ? facet(e).kind === 'cylinder' ? 'axis' : 'plane' : e.kind;
    const t = open({ title: 'Measure', icon: 'measure', mode: 'face', any: true,
      body: () => {
        const [a, b] = m.got, r = m.res;
        const one = a && !b ? (() => { const part = a.kind === 'part', d = part ? null : wb.describe(a), s = part ? null : shapeOf(a); return a.kind === 'face' ? `<dl class="lv">${row('Area', `${(a.part.info.farea[a.id] / scale() ** 2).toFixed(3)} ${unit.len}²`, 'mesh')}${facet(a).radius ? row('Diameter', showLen(facet(a).radius[0] + facet(a).radius[1], 4), 'certified') : ''}</dl>` : a.kind === 'edge' ? `<dl class="lv">${d.dia ? row(wb.ringed(d) ? 'Diameter' : 'Radius', showLen(wb.ringed(d) ? d.dia : d.dia / 2, 4), 'kernel') : ''}${d.len == null ? '' : row('Length', showLen(d.len, 4), 'kernel')}${d.deg == null ? '' : row('Angle between faces', `${sig(d.deg, 6)}°`, 'kernel')}</dl>` : a.kind === 'vertex' ? `<dl class="lv">${row('Position', d.at.map(x => show(x, 3)).join(', '), 'kernel')}</dl>` : s ? '' : ''; })() : '';
        const out = r ? r.err ? `<div class="fnote bad">${esc(r.err)}</div>` : `<dl class="lv big">${r.iv ? row(r.iv[1] === 0 ? 'Clearance' : 'Clearance', r.iv[1] === 0 ? r.text : `${showLen(mid(r.iv), 4)}`, 'certified') : ''}${r.d !== undefined ? row(m.got.some(e => e.kind === 'edge' && wb.describe(e).curve === 'circle') || m.got.some(e => e.kind === 'face' && facet(e).axis) ? 'Between centres' : 'Distance', showLen(r.d, 4), 'kernel') : ''}${r.deg !== undefined && r.deg !== 0 ? row('Angle', `${sig(r.deg, 6)}°`, 'kernel') : ''}${r.deg === 0 ? row('Direction', 'parallel', 'kernel') : ''}${r.delta ? ['X', 'Y', 'Z'].map((k, i) => row(`Δ${k}`, showLen(r.delta[i], 4))).join('') : ''}</dl>` : '';
        return `<div class="seg kinds"><button data-mm="face" class="${st.selMode !== 'part' ? 'on' : ''}">Faces, edges, points</button><button data-mm="part" class="${st.selMode === 'part' ? 'on' : ''}">Whole bodies</button></div>
          ${slot('From', a, 'Select anything', 0)}${slot('To', b, a ? 'Select a second item' : '', 1)}${one}${out}${m.got.length ? '<div class="acts"><button data-again>Start over</button></div>' : ''}`;
      },
      wire: x => { x.querySelectorAll('[data-mm]').forEach(b => { b.onclick = () => { m.got = []; m.res = null; wb.set([]); c.mode(b.dataset.mm); t.paint(); }; }); x.querySelectorAll('[data-clear]').forEach(b => { b.onclick = () => { m.got.splice(+b.dataset.clear, 1); m.res = null; done(); }; }); const r = x.querySelector('[data-again]'); if (r) r.onclick = () => { m.got = []; m.res = null; done(); }; },
      pick: e => { if (!e) return; if (m.got.length === 2) { m.got = []; m.res = null; } m.got.push(e); done(); },
      layer: () => m.res && m.res.a ? line2(m.res.a, m.res.b) + dotAt(m.res.a) + dotAt(m.res.b) + (m.res.d !== undefined ? tagAt(add(m.res.a, less(m.res.b, m.res.a), 0.5), showLen(m.res.d, 3)) : '') : '' });
    if (!t) return;
    const done = async () => {
      wb.marks = m.got.filter(e => e.kind === 'face'); wb.pins = m.got.filter(e => e.kind === 'edge' || e.kind === 'vertex');
      if (m.got.length === 2) {
        const [a, b] = m.got;
        if (a.kind === 'part') {
          t.paint();
          const r = a.part === b.part ? { out: '' } : await query(['clearance', a.part.node, b.part.node], 60000), k = r.out.match(/^clearance \[(\S+), (\S+)\]/m), z = r.out.match(/state=(\S+)/);
          m.res = a.part === b.part ? { err: 'Select two different bodies' } : k ? { iv: [+k[1], +k[2]] } : z ? { iv: [0, 0], text: z[1] === 'touching' ? 'Touching' : 'Overlapping' } : { err: whyOf(r.out) };
        } else { const A = shapeOf(a), B = shapeOf(b); m.res = A && B ? between(A, B) : { err: 'That surface has no plane, axis or point to measure from. Measure whole bodies instead.' }; }
      }
      wb.measured = m.res && !m.res.err ? { from: name(m.got[0]), to: name(m.got[1]), distance_mm: m.res.iv ? mid(m.res.iv) : m.res.d, angle_deg: m.res.deg } : null;
      t.paint();
    };
    t.end = () => { wb.pins = []; };
    t.state = () => m;
    start.forEach(e => m.got.push(e)); if (m.got.length) done();
  };

  T.mass = () => {
    let at = 'all', got = null;
    const load = async () => { got = null; t.paint(); const ids = at === 'all' ? live.doc.parts : [+at], rs = await Promise.all(ids.map(p => query(['mass', p, 0], 60000))); got = ids.map((p, i) => { const o = rs[i].out, mo = o.match(/^moments (.*) status=(\S+)/m), mt = o.match(/^material (\S+) density=(\S+) .*?mass=\[(\S+), (\S+)\] kg status=(\S+)/m), v = mo ? pairs(mo[1]) : [], n = live.doc.nodes.find(x => x.id === p); return { p, volume: v[0] || n.volume, area: n.area, cen: v.slice(1, 4), ine: v.slice(4, 10), st: mo ? mo[2] : 'not-analyzed', grade: mt && mt[1], rho: mt && +mt[2], mass: mt && [+mt[3], +mt[4]], ms: mt && mt[5] }; }); t.paint(); };
    const body = () => {
      if (!got) return pick() + '<div class="fnote wait"><span>Measuring…</span></div>';
      const heavy = got.every(g => g.mass), V = got.reduce((s, g) => s + mid(g.volume), 0), M = got.reduce((s, g) => s + (g.mass ? mid(g.mass) : 0), 0), w = g => heavy ? mid(g.mass) : mid(g.volume), W = got.reduce((s, g) => s + w(g), 0);
      const C = got.every(g => g.cen.length === 3) ? [0, 1, 2].map(k => got.reduce((s, g) => s + w(g) * mid(g.cen[k]), 0) / W) : null, one = got.length === 1 ? got[0] : null, k = scale();
      const status = got.every(g => g.st === 'certified') ? 'certified' : 'incomplete';
      m.rep = [['Volume', `${sig(V / k ** 3, 7)} ${unit.len}³`, status], ['Surface area', `${sig(got.reduce((s, g) => s + mid(g.area || [0, 0]), 0) / k ** 2, 7)} ${unit.len}²`, 'certified'], ['Mass', heavy ? M < 1 ? `${sig(M * 1000, 5)} g` : `${sig(M, 5)} kg` : `no material on ${got.filter(g => !g.mass).length} of ${got.length}`, heavy ? status : ''], ...(C ? [[heavy ? 'Centre of mass' : 'Centre of volume', C.map(x => show(x, 3)).join(', '), status]] : []), ...(one && one.ine.length === 6 ? ['Ixx', 'Iyy', 'Izz', 'Ixy', 'Iyz', 'Izx'].map((n, i) => [n, one.mass ? `${sig(mid(one.ine[i]) * one.rho * 1e-9, 5)} kg·mm²` : `${sig(mid(one.ine[i]) / k ** 5, 5)} ${unit.len}⁵`, status]) : [])];
      m.C = C;
      return `${pick()}<dl class="lv">${m.rep.map(r => row(...r)).join('')}</dl>${heavy ? '' : '<p class="tip">Set a material to get the mass.</p>'}<div class="acts"><button data-copy>Copy</button><button data-mat>Material</button></div>`;
    }, m = {};
    const pick = () => `<label class="prm"><span>Bodies</span><select id="ms-b"><option value="all">All ${live.doc.parts.length}</option>${live.doc.parts.map(p => `<option value="${p}"${String(p) === String(at) ? ' selected' : ''}>${esc(wb.bodyName(p))}</option>`).join('')}</select></label>`;
    if ([...st.sel].length === 1) at = String([...st.sel][0].node);
    const t = open({ title: 'Mass properties', icon: 'mass', body, layer: () => m.C ? (() => { const s = wb.toScreen(null, m.C); return `<g class="com" transform="translate(${s[0].toFixed(1)} ${s[1].toFixed(1)})"><circle r="8"/><path d="M0 0V-8A8 8 0 0 1 8 0ZM0 0V8A8 8 0 0 1 -8 0Z"/></g>`; })() : '',
      wire: x => { x.querySelector('#ms-b').onchange = e => { at = e.target.value; load(); }; const b = x.querySelector('[data-copy]'); if (b) b.onclick = () => { navigator.clipboard.writeText(m.rep.map(r => `${r[0]}\t${r[1]}`).join('\n')); toast('Copied', 'ok'); }; const g = x.querySelector('[data-mat]'); if (g) g.onclick = () => T.material(); } });
    if (t) load();
  };

  const near = (a, b) => { const A = live.doc.nodes.find(n => n.id === a).bbox, B = live.doc.nodes.find(n => n.id === b).bbox; return !A || !B || [0, 2, 4].every(k => A[k] <= B[k + 1] + 1e-6 && B[k] <= A[k + 1] + 1e-6); };
  T.clash = async () => {
    const ps = live.doc.parts, all = ps.flatMap((a, i) => ps.slice(i + 1).map(b => [a, b])), todo = all.filter(([a, b]) => near(a, b)), rows = [];
    let done = 0;
    const word = { interference: 'overlap', touching: 'touch', disjoint: 'clear', inside: 'one inside the other' };
    const t = open({ title: 'Interference', icon: 'clash', body: () => { const bad = rows.filter(r => r.rel === 'interference' || r.rel === 'inside'); return `<div class="fnote ${done < todo.length ? 'wait' : bad.length ? 'bad' : 'ok'}"><span>${done < todo.length ? `Checking pair ${done + 1} of ${todo.length}…` : bad.length ? `${bad.length} pair${bad.length > 1 ? 's' : ''} overlap` : `No overlaps in ${all.length} pair${all.length === 1 ? '' : 's'}`}</span></div><div class="lst">${rows.map((r, i) => `<button data-r="${i}" class="${bad.includes(r) ? 'bad' : ''}"><span>${esc(wb.bodyName(r.a))} and ${esc(wb.bodyName(r.b))}</span><em>${esc(word[r.rel] || r.rel)}</em>${pv(r.st)}</button>`).join('')}</div>${all.length > todo.length ? `<p class="tip">${all.length - todo.length} pair${all.length - todo.length > 1 ? 's are' : ' is'} apart by their enclosing boxes.</p>` : ''}`; },
      wire: x => x.querySelectorAll('[data-r]').forEach(b => { b.onclick = () => { const r = rows[+b.dataset.r], ps = [partOf(r.a), partOf(r.b)]; st.sel.clear(); ps.forEach(p => st.sel.add(p)); c.applyLook(); c.fit(ps); }; }) });
    if (!t) return;
    let k = 0;
    const work = async () => { while (k < todo.length && t.live) { const [a, b] = todo[k++], r = await query(['interf', a, b], 60000), m = r.out.match(/^relation (\S+)(?: state=(\S+))? status=(\S+)/m) || r.out.match(/^relation (\S+).*?()status=(\S+)/m); rows.push({ a, b, rel: m ? /inside|contain/.test(r.out.split('\n')[0]) ? 'inside' : m[1] : 'not decided', st: m ? m[3] : 'not-analyzed' }); done++; rows.sort((p, q) => (q.rel === 'interference') - (p.rel === 'interference')); if (t.live) t.paint(); } };
    await Promise.all([work(), work(), work(), work()]);
    t.rows = rows;
  };

  T.wall = () => {
    let at = cur().node, res = null;
    const go = async () => { res = null; t.paint(); const r = await query(['wall', at], 60000), m = r.out.match(/^min-wall \[(\S+), (\S+)\] (\S+)/m); res = m ? { iv: [+m[1], +m[2]], st: m[3] } : { err: r.late ? 'No answer in 60 s' : whyOf(r.out) }; t.paint(); };
    const t = open({ title: 'Thinnest wall', icon: 'wall', body: () => `${bodies('wl-b', at)}${!res ? '<div class="fnote wait"><span>Searching…</span></div>' : res.err ? `<div class="fnote bad">${esc(res.err)}</div>` : `<dl class="lv big">${row('Thinnest wall', showLen(mid(res.iv), 4), res.st)}${row('Interval', `${show(res.iv[0], 6)} to ${show(res.iv[1], 6)}`)}</dl>`}`, wire: x => { x.querySelector('#wl-b').onchange = e => { at = +e.target.value; go(); }; } });
    if (t) go();
  };

  T.zone = () => {
    let at = cur().node, res = null;
    const go = async () => { res = null; t.paint(); const r = await query(['zone', at], 60000), v = r.out.match(/volume=\[(\S+), (\S+)\] area=\[(\S+), (\S+)\]/); res = v ? { v: [+v[1], +v[2]], a: [+v[3], +v[4]], rho: (live.checks && live.checks.node === at && live.checks.mass.material || {}).density } : { err: r.late ? 'No answer in 60 s' : whyOf(r.out) }; t.paint(); };
    const t = open({ title: 'Tolerance study', icon: 'zone', body: () => { const wide = live.doc.params.filter(p => p.lo !== p.hi), k = scale() ** 3; return `${bodies('zn-b', at)}<div class="lst plain">${wide.map(p => `<div><span>${esc(p.name)}</span><em>${show(+p.lo, 4)} to ${show(+p.hi, 4)} ${unit.len}</em></div>`).join('') || '<div class="none">No dimension has a tolerance yet. Give a parameter a tolerance to see its effect.</div>'}</div>${!res ? '<div class="fnote wait"><span>Certifying the whole range…</span></div>' : res.err ? `<div class="fnote bad"><span>${esc(res.err)}</span></div>` : `<div class="fnote ok"><span>The body stays valid over the whole range</span></div><dl class="lv">${row('Volume', `${sig(res.v[0] / k, 7)} to ${sig(res.v[1] / k, 7)} ${unit.len}³`, 'certified')}${row('Spread', `±${sig((res.v[1] - res.v[0]) / (res.v[1] + res.v[0]) * 100, 3)} %`, 'certified')}</dl>`}`; }, wire: x => { x.querySelector('#zn-b').onchange = e => { at = +e.target.value; go(); }; } });
    if (t) go();
  };

  T.checks = () => { c.checks(!document.body.classList.contains('showchecks')); };

  let grades = null;
  T.grades = async () => grades || (grades = await get('/api/grades'));
  const gradeOf = id => { const o = live.doc.materials; for (let n = live.doc.nodes.find(x => x.id === id); n; n = n.base.length ? live.doc.nodes.find(x => x.id === n.base[0]) : null) if (o[n.id]) return { ...o[n.id], at: n.id }; return null; };
  wb.gradeOf = gradeOf;
  T.material = async () => {
    const G = await T.grades(), ps = [...st.sel].length ? [...st.sel].map(p => p.node) : live.doc.parts, now = gradeOf(ps[0]);
    if (!ps.length) return toast('Make a body first');
    const set = [...new Set(ps.map(p => (gradeOf(p) || {}).at).filter(x => x != null))];
    let on = now ? now.grade : G[0].id;
    const custom = now && !G.some(g => g.id === now.grade) ? now : null, cu = custom ? custom.own.split(' ') : [];
    modal({ title: 'Material', wide: true, ok: 'Apply', body: `<p>${ps.length === 1 ? esc(wb.bodyName(ps[0])) : `${ps.length} bodies`}</p><div class="mats"><div class="ml">${G.map(g => `<button data-g="${g.id}">${esc(g.name.replace(/\s*\([^)]*\)/g, '').replace(/^./, x => x.toUpperCase()))}<small>${esc(g.id)}</small></button>`).join('')}<button data-g="">Your own material<small>Enter its properties</small></button>${set.length ? '<button data-g="none">No material<small>Take it off</small></button>' : ''}</div><div class="mr" id="mr"></div></div>`,
      open: b => { const draw = () => { const g = G.find(x => x.id === on); b.querySelectorAll('[data-g]').forEach(k => k.classList.toggle('on', k.dataset.g === (g || on === 'none' ? on : ''))); b.querySelector('#mr').innerHTML = on === 'none' ? '<h4>No material</h4><p class="tip">Mass and strength need a material, so they are not given without one.</p>' : g ? `<h4>${esc(g.id)}</h4><dl class="lv">${row('Density', `${Math.round(g.rho)} kg/m³`)}${row('Young’s modulus', `${(g.e / 1000).toFixed(1)} GPa`)}${row('Poisson’s ratio', g.nu)}${g.fty ? row('Yield strength', `${g.fty.toFixed(0)} MPa`) : ''}${g.ftu ? row('Tensile strength', `${g.ftu.toFixed(0)} MPa`) : ''}</dl><p class="tip">${esc(g.spec)}, MIL-HDBK-5J table ${esc(g.table)}, page ${esc(String(g.page))}${g.basis ? `. ${esc(g.basis)} basis` : ''}</p>` : `${[['mn', 'Name', custom ? custom.grade : 'S235', ''], ['mr2', 'Density', cu[0] || '7850', 'kg/m³'], ['mc', 'Expansion', cu[1] ? String(+cu[1] * 1e6) : '12', 'µm/m·K'], ['me', 'Young’s modulus', cu[2] ? String(+cu[2] / 1000) : '210', 'GPa'], ['mv', 'Poisson’s ratio', cu[3] || '0.3', '']].map(([i, l, v, u]) => `<label class="prm"><span>${l}</span><input id="${i}" value="${esc(v)}" spellcheck="false"><em>${u}</em></label>`).join('')}`; }; b.querySelectorAll('[data-g]').forEach(k => { k.onclick = () => { on = k.dataset.g; draw(); }; }); if (custom) on = ''; draw(); },
      run: async b => {
        let form = on;
        if (on === 'none') { const r = await c.apply(set.map(n => `(delete-material ${n})`), 'remove material'); if (r.ok && wb.tool && wb.tool.fresh) wb.tool.fresh(); return r.ok ? null : plainWhy((r.why || [r.out])[0]).text; }
        if (!G.some(g => g.id === on)) { const v = i => b.querySelector(`#${i}`).value.trim(), n = v('mn').replace(/\s+/g, '-'); if (!/^[A-Za-z][\w.-]*$/.test(n)) return 'A name uses letters, digits, dots and dashes'; if (G.some(g => g.id === n)) return 'That name belongs to a listed material'; const q = ['mr2', 'mc', 'me', 'mv'].map(i => +v(i)); if (!q.every(x => Number.isFinite(x) && x > 0)) return 'Every property must be a number above zero'; form = `${n} ${q[0]} ${sig(q[1] * 1e-6, 6)} ${q[2] * 1000} ${q[3]}`; }
        const r = await c.apply(ps.map(p => `(material ${(gradeOf(p) || {}).at && live.doc.parts.length === 1 ? gradeOf(p).at : p} ${form})`), `material ${form.split(' ')[0]}`);
        if (!r.ok) return plainWhy((r.why || [r.out])[0]).text;
        toast(`${form.split(' ')[0]} on ${ps.length === 1 ? wb.bodyName(ps[0]) : `${ps.length} bodies`}`, 'ok'); if (wb.tool && wb.tool.fresh) wb.tool.fresh();
      } });
  };
  T.appearance = () => {
    const ps = [...st.sel].length ? [...st.sel].map(p => p.node) : live.doc.parts;
    if (!ps.length) return toast('Make a body first');
    const now = (wb.chain(ps[0], 'finish') || {}).value || 'part';
    const t = open({ title: 'Appearance', icon: 'colour', body: () => `<p class="tip">${ps.length === 1 ? esc(wb.bodyName(ps[0])) : `${ps.length} bodies`}</p><div class="fins">${Object.entries(FINISHES).map(([k, f]) => `<button data-fin="${k}" class="${k === now ? 'on' : ''}"><i style="background:${f.color}"></i>${esc(f.label)}</button>`).join('')}</div>`, wire: x => x.querySelectorAll('[data-fin]').forEach(b => { b.onclick = async () => { t.close(); const r = await wb.setFinish(ps, b.dataset.fin); if (!r.ok) toast('The appearance was not changed', 'bad', (r.why || [])[0]); }; }) });
  };

  const rotFrom = (a, b) => {
    const v = cross(a, b), k = dot(a, b);
    if (k > 1 - 1e-12) return null;
    const ax = k < -1 + 1e-12 ? unitv(cross(a, Math.abs(a[0]) < 0.9 ? [1, 0, 0] : [0, 1, 0])) : unitv(v), th = Math.acos(Math.max(-1, Math.min(1, k))), s = Math.sin(th), q = 1 - Math.cos(th), [x, y, z] = ax, C = Math.cos(th);
    return [[C + x * x * q, x * y * q - z * s, x * z * q + y * s], [y * x * q + z * s, C + y * y * q, y * z * q - x * s], [z * x * q - y * s, z * y * q + x * s, C + z * z * q]];
  };
  const mul = (R, p) => R ? R.map(r => dot(r, p)) : p.slice();
  const nice = x => { const v = +x.toFixed(9); return String(v === 0 ? 0 : v); };
  {
    T.turns = R => {
      if (!R) return [];
      const y = Math.asin(Math.max(-1, Math.min(1, -R[2][0]))), flat = Math.abs(R[2][0]) > 1 - 1e-9, x = flat ? Math.atan2(-R[1][2], R[1][1]) : Math.atan2(R[2][1], R[2][2]), z = flat ? 0 : Math.atan2(R[1][0], R[0][0]);
      return [['x', x], ['y', y], ['z', z]].map(([k, a]) => [k, +(a * 180 / Math.PI).toFixed(9)]).filter(a => Math.abs(a[1]) > 1e-8);
    };
  }
  const mean = e => { const g = e.part.mesh.geometry, ps = g.attributes.position.array, id = g.index.array, fid = g.attributes.fid.array; let A = 0, C = [0, 0, 0]; for (let i = 0; i < id.length; i += 3) if (Math.round(fid[id[i]]) === e.id) { const q = [0, 1, 2].map(k => [ps[3 * id[i + k]], ps[3 * id[i + k] + 1], ps[3 * id[i + k] + 2]]), a = len(cross(less(q[1], q[0]), less(q[2], q[0]))); A += a; C = add(C, add(add(q[0], q[1]), q[2]), a / 3); } return C.map(x => x / (A || 1)); };
  T.align = () => {
    const m = { a: null, b: null, flip: false, centre: true, gap: '0', state: '', msg: '' };
    let turn = 0, timer = 0;
    const ok = e => e && e.kind === 'face' && (facet(e).frame || facet(e).kind === 'cylinder');
    const plan = () => {
      const A = facet(m.a), B = facet(m.b), pa = !!A.frame, pb = !!B.frame;
      if (pa !== pb) throw new Error('Pair a flat face with a flat face, or a cylinder with a cylinder');
      const da = unitv(pa ? A.frame.n : A.axis.d), db = unitv(pb ? B.frame.n : B.axis.d), gap = evalKernel(toKernel(m.gap || '0', live.doc.params.map(p => p.name)), live.doc.params);
      if (!Number.isFinite(gap)) throw new Error('Enter a gap');
      const same = dot(da, db) > 0, want = pa ? db.map(x => m.flip ? x : -x) : db.map(x => (same !== m.flip ? x : -x)), R = rotFrom(da, want), ca = mean(m.a), cb = mean(m.b);
      let from, to;
      if (pa) { from = mul(R, ca); to = m.centre ? cb : add(from, db, dot(less(B.frame.o, from), db)); to = add(to, db, gap); if (m.centre) to = add(to, db, dot(less(B.frame.o, cb), db)); from = add(from, db, dot(less(mul(R, A.frame.o), from), db)); }
      else { const oa = mul(R, add(A.axis.o, da, dot(less(ca, A.axis.o), da))); from = oa; to = add(B.axis.o, db, dot(less(m.centre ? cb : oa, B.axis.o), db)); to = add(to, db, gap); }
      const d = less(to, from), n = m.a.part.node, tr = T.turns(R), steps = tr.map(([k, a], i) => { const base = ids => i ? ids[i - 1] : n; return { make: ids => `(rotate ${base(ids)} ${k} ${nice(a)})`, mat: 'same', base }; });
      if (len(d) > 1e-9 || !steps.length) { const base = ids => tr.length ? ids[tr.length - 1] : n; steps.push({ make: ids => `(move ${base(ids)} ${d.map(nice).join(' ')} 0)`, mat: 'same', base }); }
      return steps;
    };
    const change = () => {
      clearTimeout(timer); const id = ++turn;
      wb.marks = [m.a, m.b].filter(Boolean);
      if (!m.a || !m.b) { m.state = 'ask'; m.msg = m.a ? 'Now select the face it should meet' : 'Select a face on the body to move'; c.preview(null); return t.paint(); }
      let s; try { s = plan(); } catch (e) { m.state = 'bad'; m.msg = e.message; c.preview(null); return t.paint(); }
      m.state = 'wait'; m.msg = 'Previewing…'; t.paint();
      timer = setTimeout(async () => { const r = await post('/api/preview', { edits: wb.editsOf(s) }); if (id !== turn || !t.live || r.stale) return; if (r.ok) { await c.preview(r.parts); m.state = 'ok'; m.msg = 'Ready'; } else { c.preview(null); m.state = 'bad'; m.msg = plainWhy(r.why[0]).text; } t.paint(); }, 80);
    };
    const t = open({ title: 'Align', icon: 'align', mode: 'face', body: () => `${slot('Move', m.a, 'A face on the body to move', 'a', !m.a)}${slot('To meet', m.b, 'A face on another body', 'b', m.a && !m.b)}${field('al-g', 'Gap', m.gap)}<label class="chk"><input type="checkbox" id="al-c"${m.centre ? ' checked' : ''}>Line up the centres</label><label class="chk"><input type="checkbox" id="al-f"${m.flip ? ' checked' : ''}>Flip</label><div class="fnote ${m.state}"><span>${esc(m.msg)}</span></div><div class="acts"><button class="go" data-ok${m.state === 'ok' ? '' : ' disabled'}>OK</button><button data-no>Cancel</button></div>`,
      wire: x => { x.querySelector('#al-g').onchange = e => { m.gap = e.target.value.trim(); change(); }; x.querySelector('#al-c').onchange = e => { m.centre = e.target.checked; change(); }; x.querySelector('#al-f').onchange = e => { m.flip = e.target.checked; change(); }; x.querySelectorAll('[data-clear]').forEach(b => { b.onclick = () => { m[b.dataset.clear] = null; change(); }; }); x.querySelector('[data-no]').onclick = () => t.close(); x.querySelector('[data-ok]').onclick = () => t.go(); },
      pick: e => { if (!ok(e)) { m.state = 'bad'; m.msg = 'Select a flat face or a cylinder'; return t.paint(); } if (!m.a) m.a = e; else if (e.part === m.a.part) { m.a = e; } else m.b = e; change(); } });
    if (!t) return;
    t.go = async () => { if (!m.a || !m.b) return; let s; try { s = plan(); } catch { return; } const names = [wb.bodyName(m.a.part.node), wb.bodyName(m.b.part.node)]; t.close(); const r = await wb.many(s, `align ${names[0]} to ${names[1]}`); if (!r.ok) toast('The body was not moved', 'bad', plainWhy((r.why || [r.out])[0]).text); };
    t.state = () => m; change();
  };

  T.motion = motion(c, wb, { open, field, shapeOf, axisOf, turns: T.turns, toScreen: p => wb.toScreen(null, p) });

  const boxOf = e => { const g = e.part.mesh.geometry, ps = g.attributes.position.array, id = g.index.array, fid = g.attributes.fid.array, lo = [1e99, 1e99, 1e99], hi = [-1e99, -1e99, -1e99]; for (let i = 0; i < id.length; i++) if (Math.round(fid[id[i]]) === e.id) for (let k = 0; k < 3; k++) { const v = ps[3 * id[i] + k]; lo[k] = Math.min(lo[k], v); hi[k] = Math.max(hi[k], v); } return [lo, hi]; };
  const spills = e => { const [lo, hi] = boxOf(e), g = e.part.mesh.geometry, ps = g.attributes.position.array, id = g.index.array, fid = g.attributes.fid.array, E = 0.01; for (let i = 0; i < id.length; i += 3) { if (Math.round(fid[id[i]]) === e.id) continue; const q = [0, 1, 2].map(k => (ps[3 * id[i] + k] + ps[3 * id[i + 1] + k] + ps[3 * id[i + 2] + k]) / 3); if (q.every((v, k) => v > lo[k] - E && v < hi[k] + E)) return faces(e.part)[Math.round(fid[id[i]])]; } return null; };
  const sizeOf = p => len(less(p.info.hi, p.info.lo)), MESH = { Quick: 18, Normal: 30, Fine: 48 };
  const triple = (o, k) => { const m = o.match(new RegExp(`^${k} \\[([^\\]]*)\\] est=(\\S+) bound=(\\S+) status=(\\S+)`, 'm')); return m ? { v: m[1].split(',').map(Number), est: +m[2], bound: +m[3], st: m[4] } : null; };
  const verdict = q => q.st.startsWith('estimated-') ? 'estimated' : q.st;
  function study(o) {
    const m = { fix: null, load: null, force: '100', dir: 'push', mesh: 'Quick', n: '4', free: false, res: null, busy: false, msg: '' };
    const start = wb.ents[0] && wb.ents[0].kind === 'face' && facet(wb.ents[0]).frame ? wb.ents[0] : null;
    const DIR = [['push', 'Into the face'], ['pull', 'Out of the face'], ['x', '+X'], ['-x', '-X'], ['y', '+Y'], ['-y', '-Y'], ['z', '+Z'], ['-z', '-Z']];
    const vec = () => { const F = facet(m.load), n = F.frame ? unitv(F.frame.n) : null; if (m.dir === 'push' || m.dir === 'pull') return n && n.map(x => m.dir === 'push' ? -x : x); const s = m.dir[0] === '-' ? -1 : 1, k = 'xyz'.indexOf(m.dir.slice(-1)); return [0, 1, 2].map(i => i === k ? s : 0); };
    const part = () => (m.fix || m.load || {}).part || cur();
    const mark = () => { wb.marks = [m.fix, m.load].filter(Boolean); };
    let at = null;
    const drop = () => { if (m.plot) m.plot.end(); m.plot = null; at = null; }, vals = v => m.plot.by === 'stress' ? `${sig(v, 3)} MPa` : `${sig(v / scale(), 3)} ${unit.len}`;
    const onmove = e => { if (!m.plot) return; const was = at; at = e.buttons ? null : m.plot.probe(e.clientX, e.clientY); if (at || was) wb.draw(); };
    c.cv.addEventListener('pointermove', onmove);
    const panel = () => {
      const P = m.plot; if (!P) return '';
      const seg = (k, l, on) => `<button data-plot="${k}" class="${on ? 'on' : ''}">${l}</button>`;
      return `${o.load ? `<div class="seg">${seg('stress', 'Stress', P.by === 'stress')}${seg('move', 'Deflection', P.by === 'move')}</div>` : ''}<div class="leg"><i style="background:${bar}"></i><ol>${[1, 0.75, 0.5, 0.25, 0].map(k => `<li>${o.load ? vals(P.max * k) : `${k * 100} %`}</li>`).join('')}</ol><p>${o.load ? P.by === 'stress' ? `Von Mises stress, averaged at the nodes of the finest mesh.${P.clamped ? ' The scale leaves out the held edge, where the ideal clamp makes a false peak.' : ''}` : 'How far each point moves.' : 'Movement as a share of the largest.'}${o.load && P.gain > 1 ? ` Drawn ${(+sig(P.gain, 2)).toLocaleString()} times larger than life.` : ''}</p></div>
        <label class="prm"><span>Shape</span><select id="st-g"><option value="auto"${P.gain > 1 || !o.load ? ' selected' : ''}>Magnified</option>${o.load ? `<option value="1"${P.gain === 1 ? ' selected' : ''}>True size</option>` : ''}<option value="0"${P.gain === 0 ? ' selected' : ''}>Undeformed</option></select></label><label class="chk"><input type="checkbox" id="st-play"${P.play ? ' checked' : ''}>Animate</label>`;
    };
    const t = open({ title: o.title, icon: o.icon, mode: 'face', end: () => { drop(); c.cv.removeEventListener('pointermove', onmove); }, body: () => {
      if (!m.res) drop();
      const p = part(), g = p && gradeOf(p.node), need = o.load ? !m.fix || !m.load : !m.free && !m.fix;
      return `<div class="prm static"><span>Material</span><button data-mat class="lnk">${g ? esc(g.grade) : 'Choose'}</button></div>
        ${o.load ? '' : `<label class="chk"><input type="checkbox" id="st-free"${m.free ? ' checked' : ''}>Nothing held</label>`}
        ${m.free ? '' : slot('Held face', m.fix, 'Select a flat face to hold', 'fix', !m.fix)}
        ${o.load ? slot('Loaded face', m.load, 'Select the face that takes the force', 'load', m.fix && !m.load) + field('st-f', 'Force', m.force, 'N') + `<label class="prm"><span>Direction</span><select id="st-d">${DIR.map(([k, n]) => `<option value="${k}"${k === m.dir ? ' selected' : ''}>${n}</option>`).join('')}</select></label>` : field('st-n', 'Modes', m.n, '')}
        <label class="prm"><span>Mesh</span><select id="st-m">${Object.keys(MESH).map(k => `<option${k === m.mesh ? ' selected' : ''}>${k}</option>`).join('')}</select></label>
        ${m.msg ? `<div class="fnote ${m.busy ? 'wait' : 'bad'}"><span>${esc(m.msg)}</span></div>` : ''}${m.res ? o.show(m, g) + panel() : ''}
        <div class="acts"><button class="go" data-ok${need || !g || m.busy ? ' disabled' : ''}>Solve</button><button data-no>Close</button></div>`;
    },
      wire: x => { const on = (id, k, ev = 'onchange') => { const i = x.querySelector(id); if (i) i[ev] = e => { m[k] = e.target.type === 'checkbox' ? e.target.checked : e.target.value.trim(); m.res = null; if (ev === 'onchange') { mark(); t.paint(); } }; }; on('#st-f', 'force', 'oninput'); on('#st-n', 'n', 'oninput'); on('#st-d', 'dir'); on('#st-m', 'mesh'); on('#st-free', 'free'); x.querySelectorAll('[data-clear]').forEach(b => { b.onclick = () => { m[b.dataset.clear] = null; m.res = null; mark(); t.paint(); }; }); x.querySelector('[data-mat]').onclick = () => { const p = part(); if (p) { st.sel.clear(); st.sel.add(p); } T.material(); }; x.querySelector('[data-no]').onclick = () => t.close(); x.querySelector('[data-ok]').onclick = () => t.go(); const P = m.plot; if (P) { x.querySelectorAll('[data-plot]').forEach(b => { b.onclick = () => { P.set({ by: b.dataset.plot }); t.paint(); }; }); x.querySelectorAll('[data-mode]').forEach(b => { b.onclick = () => { P.set({ shape: +b.dataset.mode }); P.set({ gain: P.auto() }); t.paint(); }; }); x.querySelector('#st-g').onchange = e => { P.set({ gain: e.target.value === 'auto' ? P.auto() : +e.target.value }); t.paint(); }; x.querySelector('#st-play').onchange = e => { P.set({ play: e.target.checked }); }; } },
      pick: e => { if (m.plot) return; m.msg = ''; m.res = null; if (e.kind !== 'face') return; if (!m.fix && !m.free) { if (!facet(e).frame) m.msg = 'The held face must be flat'; else m.fix = e; } else if (o.load) { if (m.fix && e.part !== m.fix.part) m.msg = 'Both faces must be on the same body'; else if (m.fix && e.id === m.fix.id) m.msg = 'That face is held'; else { m.load = e; if (!facet(e).frame && /^pu/.test(m.dir)) m.dir = '-z'; const s = spills(e); if (s) { m.load = null; m.msg = 'Another face fills the same space, so the load cannot be kept to this one. Select a face that stands clear.'; } } } mark(); t.paint(); },
      layer: () => { if (m.plot) { const P = m.plot; return (P.play || !o.load ? '' : tagAt(P.top(), `Max ${vals(P.max)}`)) + (at && o.load && !P.play ? tagAt(at.p, vals(at.v)) : ''); } if (!m.load) return ''; const v = vec(); if (!v) return ''; const q = mean(m.load), L = sizeOf(m.load.part) * 0.22, a = add(q, v, -L), s = wb.toScreen(null, a), e = wb.toScreen(null, q), d = [e[0] - s[0], e[1] - s[1]], l = Math.hypot(...d) || 1, u = [d[0] / l, d[1] / l], n = [-u[1], u[0]], b = [e[0] - u[0] * 13, e[1] - u[1] * 13]; return `<g class="frc"><path d="M${s[0]} ${s[1]}L${b[0]} ${b[1]}"/><path class="h" d="M${e[0]} ${e[1]}L${b[0] + n[0] * 6} ${b[1] + n[1] * 6}L${b[0] - n[0] * 6} ${b[1] - n[1] * 6}Z"/></g>${tagAt(a, `${m.force} N`)}`; } });
    if (!t) return;
    t.fresh = () => t.paint();
    t.state = () => m;
    t.go = async () => {
      const p = part(), h = sizeOf(p) / MESH[m.mesh], F = m.fix && facet(m.fix).frame, f = +m.force, n = +m.n;
      if (o.load && !(Number.isFinite(f) && f > 0)) { m.msg = 'Enter a force above zero'; return t.paint(); }
      if (!o.load && !(Number.isInteger(n) && n >= 1 && n <= 40)) { m.msg = 'Ask for 1 to 40 modes'; return t.paint(); }
      const clamp = m.free ? [] : ['plane', ...F.o, ...unitv(F.n), Math.max(1e-3, h * 0.02)];
      let args;
      if (o.load) { const [lo, hi] = boxOf(m.load); args = ['load', p.node, nice(h), ...vec().map(x => nice(x * f)), ...lo.map(x => x - 0.01), ...hi.map(x => x + 0.01), ...clamp]; } else args = ['modes', p.node, n, nice(h), ...clamp];
      m.busy = true; m.msg = 'Solving on three meshes…'; m.res = null; t.paint();
      const r = await query(['field', ...args], 300000);
      m.busy = false; m.args = args;
      m.res = o.read(r.out); m.msg = m.res ? '' : r.stale ? 'The design changed while solving. Solve again.' : r.late ? 'No answer in 5 minutes. Use a coarser mesh.' : whyOf(r.out); m.ms = r.ms;
      const fld = m.res && t.live && readField(r.out);
      if (fld) { if (o.load) fld.vm = fld.vm.map(v => Math.min(v, m.res.s.est)); wb.marks = []; m.plot = plot(c, p, fld); m.plot.set({ shape: 0 }); m.plot.set({ gain: m.plot.auto(), play: !o.load }); }
      t.paint();
    };
    if (start) { m.fix = start; mark(); t.paint(); }
  }
  T.load = async () => {
    const G = await T.grades();
    study({ title: 'Static load', icon: 'load', load: true, read: o => { const s = triple(o, 'max_von_mises_away_from_clamp_mpa'), top = triple(o, 'max_von_mises_mpa'), d = triple(o, 'max_displacement_mm'); return s && d ? { s, top, d } : null; },
      show: (m, g) => { const q = G.find(x => x.id === (g || {}).grade), r = m.res, hi = r.s.est + r.s.bound, k = q && q.fty ? q.fty / hi : null; return `<dl class="lv big">${row('Peak stress', `${sig(r.s.est, 3)} ± ${sig(r.s.bound, 2)} MPa`, verdict(r.s))}${row('Deflection', `${show(r.d.est, 5)} ${unit.len}`, verdict(r.d))}${k ? row('Safety on yield', `${k >= 100 ? 'over 100' : k.toFixed(2)}`, 'estimated') : ''}</dl><div class="fnote ${k ? k < 1 ? 'bad' : k < 1.5 ? 'warn' : 'ok' : ''}"><span>${k ? k < 1 ? `It yields: ${q.fty.toFixed(0)} MPa is the limit` : k < 1.5 ? 'It holds with little margin' : `It holds: ${sig(100 / k, 2)} % of yield at worst` : 'This material has no yield strength on file, so only the stress is given'}</span></div><p class="tip">Peak stress leaves out the elements that touch the held face. Solved on three meshes in ${(m.ms / 1000).toFixed(1)} s.</p>`; } });
  };
  T.modes = () => study({ title: 'Vibration modes', icon: 'modes', read: o => { const r = [...o.matchAll(/^mode (\d+) hz=\[[^\]]*\] est=(\S+) bound=(\S+) status=(\S+)/gm)].map(x => ({ n: +x[1], est: +x[2], bound: +x[3], st: x[4] })); return r.length ? r : null; },
    show: m => `<dl class="lv">${m.res.map(r => row(`<button class="lnk" data-mode="${r.n - 1}"${m.plot && m.plot.shape === r.n - 1 ? ' aria-current="true"' : ''}>Mode ${r.n}</button>`, `${sig(r.est, 5)} ± ${sig(r.bound, 2)} Hz`, verdict(r))).join('')}</dl><p class="tip">${m.res[0].est * 60 > 1 ? `The first mode is at ${Math.round(m.res[0].est * 60).toLocaleString()} rpm. ` : ''}Solved on three meshes in ${(m.ms / 1000).toFixed(1)} s.</p>` });
  T.rename = () => { const p = sel(); if (!p) return toast('Select a body first'); modal({ title: 'Rename body', ok: 'Rename', body: `<label class="fld"><span>Name</span><input id="nm" value="${esc(wb.bodyName(p.node))}" spellcheck="false"></label>`, run: async b => { const v = b.querySelector('#nm').value.trim(); if (!v) return 'Enter a name'; const r = await wb.renameBody(p.node, v); return r.ok ? null : plainWhy((r.why || [r.out])[0]).text; } }); };
  T.drawing = () => {
    const keep = JSON.parse(localStorage.getItem('bc.sheet') || '{}'), o = { paper: unit.len === 'in' ? 'Letter' : 'A4', third: unit.len === 'in', by: '', tolerance: '', ...keep, scale: null, node: cur().node, number: '', title: null }, m = {}, today = new Date().toLocaleDateString('en-CA');
    const pick = (k, label, list) => `<label class="prm"><span>${label}</span><select data-k="${k}">${list.map(([v, n]) => `<option value="${v}"${String(o[k] ?? '') === String(v) ? ' selected' : ''}>${esc(n)}</option>`).join('')}</select></label>`;
    const field = (k, label, hint) => `<label class="prm"><span>${label}</span><input data-k="${k}" value="${esc(o[k] || '')}" placeholder="${esc(hint)}" spellcheck="false"></label>`;
    const draw = b => {
      if (!m.views) return;
      const g = gradeOf(o.node);
      m.sheet = compose({ views: m.views, iso: m.iso, paper: o.paper, scale: o.scale, third: o.third, inch: unit.len === 'in', info: { title: o.title || wb.bodyName(o.node), number: o.number, material: g ? g.grade : 'Not set', mass: m.mass || 'Not set', tolerance: o.tolerance, by: o.by, date: today, design: live.doc.name } });
      b.querySelector('.drw').innerHTML = toSvg(m.sheet);
      b.querySelector('.drn').textContent = m.sheet.over ? 'The views do not fit this paper at that scale. Choose a smaller scale or larger paper.' : `${o.paper} at ${scaleName(m.sheet.scale)}. Views, hidden lines and hole sizes come from the exact kernel model.`;
    };
    const load = async b => {
      const at = o.node; m.views = null; b.querySelector('.drw').innerHTML = '<i>Drawing the views</i>'; b.querySelector('.merr').textContent = '';
      const [r, w] = await Promise.all([fetch(api('/api/export'), { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ node: at, format: 'dxf' }) }), query(['mass', at, 0], 60000)]);
      if (at !== o.node || !b.isConnected) return;
      if (!r.ok) { b.querySelector('.drw').innerHTML = ''; b.querySelector('.merr').textContent = plainWhy((await r.json()).out).text; return; }
      const k = w.out.match(/ mass=\[(\S+), (\S+)\]/), kg = k ? (+k[1] + +k[2]) / 2 : 0;
      m.mass = kg ? unit.len === 'in' ? `${sig(kg / 0.45359237, 4)} lb` : kg < 1 ? `${sig(kg * 1000, 4)} g` : `${sig(kg, 4)} kg` : null;
      m.dxf = await r.text(); m.views = readViews(m.dxf); m.iso = partOf(at) ? pictorial(partOf(at).info) : null; draw(b);
    };
    const name = () => `${wb.bodyName(o.node).replace(/[^\w.-]+/g, '-')}`;
    modal({ title: 'Drawing', wide: 'sheetw', ok: 'Save PDF', cancel: 'Close', body: `<div class="drg"><div><div class="drw"></div><p class="tip drn"></p></div><div class="dro">${bodies('dr-b', o.node)}${pick('paper', 'Paper', Object.keys(PAPER).map(k => [k, k]))}${pick('scale', 'Scale', [['', 'Best fit'], ...[10, 5, 2, 1, 1 / 2, 1 / 5, 1 / 10, 1 / 20, 1 / 50].map(k => [k, scaleName(k)])])}${pick('third', 'Projection', [['false', 'First angle'], ['true', 'Third angle']])}<h4>Title block</h4>${field('title', 'Title', wb.bodyName(o.node))}${field('number', 'Number', 'optional')}${field('by', 'Drawn by', 'optional')}${field('tolerance', 'Tolerance', 'e.g. ISO 2768-m')}<button class="alt" data-dxf>Save the views as DXF, 1:1</button></div></div>`,
      open: b => {
        b.querySelector('#dr-b').onchange = e => { o.node = +e.target.value; b.querySelector('[data-k=title]').placeholder = wb.bodyName(o.node); load(b); };
        b.querySelectorAll('[data-k]').forEach(i => { i.oninput = () => { const k = i.dataset.k, v = i.value; o[k] = k === 'third' ? v === 'true' : k === 'scale' ? +v || null : v; localStorage.setItem('bc.sheet', JSON.stringify({ paper: o.paper, third: o.third, by: o.by, tolerance: o.tolerance })); draw(b); }; });
        b.querySelector('[data-dxf]').onclick = () => m.dxf && save(new Blob([m.dxf], { type: 'application/dxf' }), `${name()}.dxf`);
        load(b);
      },
      run: async () => { if (!m.sheet || !m.views) return 'The drawing is not ready yet'; save(new Blob([toPdf(m.sheet, o.title || wb.bodyName(o.node))], { type: 'application/pdf' }), `${name()}.pdf`); return null; } });
  };
  T.param = (p = null) => modal({ title: p ? `Parameter ${p.name}` : 'New parameter', ok: p ? 'Save' : 'Add', body: `<label class="fld"><span>Name</span><input id="pn" value="${esc(p ? p.name : '')}" placeholder="Width" spellcheck="false"></label><label class="fld"><span>Value</span><input id="pv" value="${p ? esc(toText(p.value)) : ''}" placeholder="40" spellcheck="false"><em>${unit.len}</em></label>
      <label class="fld"><span>Tolerance</span><select id="pt"><option value="">None</option><option value="pm"${p && p.lo !== p.hi && !p.cls ? ' selected' : ''}>Limits</option><option value="cls"${p && p.cls ? ' selected' : ''}>ISO 286 class</option></select></label><div id="ptf"></div>`,
    open: b => { const d = () => { const v = b.querySelector('#pt').value; b.querySelector('#ptf').innerHTML = v === 'pm' ? `<label class="fld"><span>Minus</span><input id="lo" value="${p && p.lo !== p.hi ? show(+p.value - +p.lo, 6) : scale() === 1 ? '0.1' : '0.005'}"></label><label class="fld"><span>Plus</span><input id="hi" value="${p && p.lo !== p.hi ? show(+p.hi - +p.value, 6) : scale() === 1 ? '0.1' : '0.005'}"></label>` : v === 'cls' ? `<label class="fld"><span>Class</span><input id="cl" value="${esc(p && p.cls || 'H7')}" placeholder="H7"></label>` : ''; }; b.querySelector('#pt').onchange = d; d(); },
    run: async b => {
      const q = i => b.querySelector(i), n = q('#pn').value.trim(), others = live.doc.params.map(x => x.name), edits = [];
      if (!/^[A-Za-z_]\w*$/.test(n)) return 'A name starts with a letter and uses letters, digits and underscores';
      if ((!p || n !== p.name) && others.includes(n)) return `${n} is already a parameter`;
      let v; try { v = evalKernel(toKernel(q('#pv').value, others), live.doc.params); } catch (e) { return e.message; }
      if (!Number.isFinite(v)) return 'Enter a value';
      const f = x => nice(x), k = q('#pt').value; let tol = '';
      if (k === 'pm') { const lo = +q('#lo').value * scale(), hi = +q('#hi').value * scale(); if (!(lo >= 0 && hi >= 0)) return 'Limits are amounts below and above the value'; tol = ` ${f(v - lo)} ${f(v + hi)}`; }
      if (k === 'cls') tol = ` ${q('#cl').value.trim()}`;
      if (p && n !== p.name) edits.push(`(rename-param ${p.name} ${n})`);
      edits.push(`(param ${n} ${f(v)}${tol})`);
      const r = await c.apply(edits, p ? `edit ${n}` : `add parameter ${n}`);
      return r.ok ? null : plainWhy((r.why || [r.out])[0]).text;
    } });
  T.dropParam = async p => { const r = await c.apply([`(delete-param ${p.name})`], `delete ${p.name}`); if (!r.ok) toast(`${p.name} was not deleted`, 'bad', plainWhy((r.why || [r.out])[0]).text); };
  return T;
}
