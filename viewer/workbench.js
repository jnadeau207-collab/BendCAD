import { gizmos } from './gizmo.js';
import { sketcher } from './sketcher.js';
import { FORMS } from './features.js';
import { dialogs, plainWhy } from './dialog.js';
import { tree } from './tree.js';
import { show as len, unit, scale, evalKernel } from './units.js';
import { esc } from './api.js';

const num = (x, d = 3) => String(+(+x).toFixed(d));
const v3 = a => a.map(x => len(x)).join(', ');

export function workbench(c) {
  const { THREE, st, cv, live } = c, over = document.getElementById('over');
  const wb = { ents: [], hov: null, layers: [] };
  wb.ctx = Object.assign(c, { wb });
  let kept = null;
  const V = new THREE.Vector4();
  const facesOf = p => live.doc.faces[p.node] || [], edgesOf = p => live.doc.edges[p.node] || [];
  const toScreen = (p, a) => {
    const r = cv.getBoundingClientRect();
    const k = c.camera();
    V.set(a[0], a[1], a[2], 1);
    if (p) V.applyMatrix4(p.mesh.matrixWorld);
    V.applyMatrix4(k.matrixWorldInverse).applyMatrix4(k.projectionMatrix);
    return [r.left + (V.x / V.w * 0.5 + 0.5) * r.width, r.top + (-V.y / V.w * 0.5 + 0.5) * r.height, V.w > 0 ? V.z / V.w : 2, V.w];
  };
  wb.toScreen = toScreen;
  const vertsOf = p => {
    if (p.verts && p.vertsOf === p.info) return p.verts;
    const m = new Map(), within = new Set(p.info.brep.filter(e => e.flow).flatMap(e => [e.pts.slice(0, 3), e.pts.slice(-3)].map(q => [...q].map(x => x.toFixed(6)).join())));
    for (const e of p.info.brep) {
      if (e.soft || e.flow) continue;
      const n = e.pts.length, a = [...e.pts.slice(0, 3)], b = [...e.pts.slice(n - 3)];
      if (Math.hypot(a[0] - b[0], a[1] - b[1], a[2] - b[2]) < 1e-9) continue;
      for (const q of [a, b]) { const k = q.map(x => x.toFixed(6)).join(); if (within.has(k)) continue; const o = m.get(k) || { p: q, edges: [] }; o.edges.push(e); m.set(k, o); }
    }
    p.vertsOf = p.info;
    return (p.verts = [...m.values()]);
  };
  const seen = (p, a, s) => {
    const h = c.pick(s[0], s[1]);
    if (!h) return true;
    const w = new THREE.Vector3(...a).applyMatrix4(p.mesh.matrixWorld), cam = c.camera(), d = cam.getWorldDirection(new THREE.Vector3());
    return w.clone().sub(h.point).dot(d) < st.radius * 0.012;
  };
  function near(x, y, kind) {
    const c0 = [];
    for (const p of st.parts) {
      if (!p.root.visible || !p.info.brep) continue;
      if (kind === 'vertex') {
        vertsOf(p).forEach((q, i) => { const s = toScreen(p, q.p), d = Math.hypot(s[0] - x, s[1] - y); if (d < 12 && s[2] < 1) c0.push({ d, a: q.p, s, ent: { kind, part: p, id: i } }); });
        continue;
      }
      p.info.brep.forEach((e, i) => {
        if (e.soft || e.flow) return;
        let best = null, q = null;
        for (let k = 0; k < e.pts.length; k += 3) {
          const a = [e.pts[k], e.pts[k + 1], e.pts[k + 2]], s = toScreen(p, a);
          if (q && s[2] < 1 && q.s[2] < 1) {
            const dx = s[0] - q.s[0], dy = s[1] - q.s[1], t = Math.max(0, Math.min(1, ((x - q.s[0]) * dx + (y - q.s[1]) * dy) / (dx * dx + dy * dy || 1)));
            const sx = q.s[0] + t * dx, sy = q.s[1] + t * dy, d = Math.hypot(sx - x, sy - y);
            const u = t * q.s[3] / ((1 - t) * s[3] + t * q.s[3]);
            if (d < 9 && (!best || d < best.d)) best = { d, a: a.map((v, j) => q.a[j] + u * (v - q.a[j])), s: [sx, sy], ent: { kind, part: p, id: i } };
          }
          q = { a, s };
        }
        if (best) c0.push(best);
      });
    }
    c0.sort((a, b) => a.d - b.d);
    for (const o of c0.slice(0, 8)) if (seen(o.ent.part, o.a, o.s)) return o.ent;
    return null;
  }
  wb.near = near;
  const same = (a, b) => a && b && a.kind === b.kind && a.part === b.part && a.id === b.id;
  wb.entAt = (hit, x, y) => wb.tool && wb.tool.any && st.selMode !== 'part' ? (wb.tool.any !== 'axis' && near(x, y, 'vertex')) || near(x, y, 'edge') || (hit && hit.face >= 0 && facesOf(hit.part)[hit.face] ? { kind: 'face', part: hit.part, id: hit.face } : null) : st.selMode === 'face' ? hit && hit.face >= 0 && facesOf(hit.part)[hit.face] ? { kind: 'face', part: hit.part, id: hit.face } : null
    : st.selMode === 'edge' || st.selMode === 'vertex' ? near(x, y, st.selMode) : null;
  wb.set = es => {
    wb.ents = es;
    st.sel.clear();
    if (es.length) st.sel.add(es[0].part);
    st.face = es.length && es[0].kind === 'face' ? { part: es[0].part, face: es[0].id } : null;
    document.querySelectorAll('#tree .row').forEach(r => r.classList.toggle('sel', st.sel.has(st.parts[+r.dataset.i])));
    c.props(); c.applyLook();
    if (wb.changed) wb.changed();
  };
  wb.click = (hit, e) => {
    if (st.selMode === 'part') return wb.pickPart(hit && hit.part) || (wb.tool && wb.tool.pick ? (wb.tool.pick(hit && { kind: 'part', part: hit.part, at: hit.point.toArray() }), true) : false);
    const x = wb.entAt(hit, e.clientX, e.clientY);
    wb.at = hit && hit.point.toArray();
    wb.lit = null;
    if (x && wb.tool && wb.tool.pick) { wb.tool.pick(x); return true; }
    if (wb.form && wb.form.edit == null) { if (x) wb.pickFor(x); return true; }
    if (!x) { if (!(e.ctrlKey || e.metaKey)) wb.set([]); return true; }
    const had = wb.ents.some(o => same(o, x));
    wb.set(e.ctrlKey || e.metaKey ? had ? wb.ents.filter(o => !same(o, x)) : [...wb.ents.filter(o => o.kind === x.kind && o.part === x.part), x] : [x]);
    return true;
  };
  wb.why = id => { const l = live.last && !live.last.ok && live.last.why.find(w => w.startsWith(`node ${id}:`)); return l ? (l.match(/why: ([^|]*)/) || [, l])[1].trim() : ''; };
  dialogs(wb, c);
  tree(wb, c);
  wb.clear = () => { if (wb.ents.length) { wb.ents = []; if (wb.changed) wb.changed(); } wb.hov = null; };
  wb.hover = (hit, q) => {
    const h = wb.tool && wb.tool.any && st.selMode !== 'part' ? (wb.tool.any !== 'axis' && near(q[0], q[1], 'vertex')) || near(q[0], q[1], 'edge') : st.selMode === 'edge' || st.selMode === 'vertex' ? near(q[0], q[1], st.selMode) : null;
    if (same(h, wb.hov) || (!h && !wb.hov)) return;
    wb.hov = h; c.dirty();
    const t = document.getElementById('tip');
    if (h) { t.hidden = false; t.innerHTML = label(h); }
  };
  const faceOf = e => facesOf(e.part)[e.id] || {};
  const edgeOf = e => { const b = e.part.info.brep[e.id]; return edgesOf(e.part).find(x => x.id === b.id) || { sel: `(edge ${e.part.node} ${b.a} ${b.b})`, a: b.a, b: b.b, kind: 'edge', len: null, sense: '' }; };
  const ringed = d => !!d.dia && d.len > 3.1415 * d.dia, edgeName = d => d.curve === 'line' ? 'Straight edge' : ringed(d) ? 'Circular edge' : d.dia ? 'Arc edge' : 'Curved edge';
  wb.ringed = ringed;
  wb.describe = e => e.kind === 'face' ? { ...faceOf(e), surface: faceOf(e).kind, kind: 'face', node: e.part.node } : e.kind === 'edge' ? { node: e.part.node, ...edgeOf(e), curve: edgeOf(e).kind, kind: 'edge' }
    : { kind: 'vertex', node: e.part.node, at: vertsOf(e.part)[e.id].p };
  const LEAF = x => x[0] * x[0] + x[1] * x[1] + x[2] * x[2];
  const endOf = (b, back) => {
    const n = b.pts.length / 3, at = k => { const i = 3 * (back ? n - 1 - k : k); return [b.pts[i], b.pts[i + 1], b.pts[i + 2]]; }, p = at(0);
    const q = [1, n - 1].map(k => { const d = at(k).map((x, i) => x - p[i]), s = LEAF(d); return d.map(x => x / s); });
    const t = n > 2 ? q[0].map((x, i) => x - q[1][i]) : q[0], l = Math.sqrt(LEAF(t)), t0 = Math.sqrt(LEAF(q[0]));
    return { p, t: l < 1e-9 * t0 ? q[0].map(x => x / t0) : t.map(x => x / l) };
  };
  const walk = (list, e) => {
    const shut = b => { const a = endOf(b, false).p, z = endOf(b, true).p; return Math.hypot(...a.map((x, i) => x - z[i])) < 1e-9; };
    const got = [e];
    if (shut(e)) return got;
    for (const back of [true, false]) {
      let end = endOf(e, back);
      for (;;) {
        let hit = null;
        for (const b of list) if (!got.includes(b) && !shut(b)) for (const k of [false, true]) { const o = endOf(b, k); if (Math.hypot(...o.p.map((x, i) => x - end.p[i])) < 1e-6 && o.t.reduce((s, x, i) => s + x * end.t[i], 0) < -1 + 1e-9) hit = { b, k }; }
        if (!hit) break;
        got.push(hit.b); end = endOf(hit.b, !hit.k);
      }
    }
    return got;
  };
  wb.rim = e => {
    const one = { es: [e] };
    if (e.kind !== 'edge' || localStorage.getItem('bc.chain') === 'off') return one;
    const all = e.part.info.brep, b = all[e.id], runs = [[b.a, b.b], [b.b, b.a]].filter(([f]) => { const x = facesOf(e.part).find(q => q.name === f); return x && x.kind === 'plane'; })
      .map(([face, wall]) => ({ face, wall, es: walk(all.filter(x => !x.soft && !x.flow && (x.a === face || x.b === face)), b) })).filter(r => r.es.length > 1).sort((x, y) => y.es.length - x.es.length);
    return runs.length ? { ...runs[0], es: runs[0].es.map(x => ({ ...e, id: all.indexOf(x) })) } : one;
  };
  wb.rims = es => { const seen = new Set(), out = []; for (const e of es) { if (seen.has(e.id)) continue; const r = wb.rim(e); r.es.forEach(x => seen.add(x.id)); out.push({ ...r, e }); } return out; };
  wb.inside = r => r.es.some(x => wb.describe(x).sense === 'concave');
  wb.edgeRef = (r, base) => { const d = wb.describe(r.e); return r.face ? `(rim ${base} ${r.face} ${r.wall})` : `(edge ${base} ${d.a} ${d.b})`; };
  const label = e => { const d = wb.describe(e); return e.kind === 'face' ? `${esc(wb.faceName(e))}<span>${esc(facesOf(e.part)[e.id].kind)}</span>` : e.kind === 'edge' ? `${esc(edgeName(d))}<span>${d.len == null ? '' : `${ringed(d) ? `⌀ ${len(d.dia)}` : len(d.len)} ${unit.len}`}</span>` : `Point<span>${v3(d.at)}</span>`; };
  wb.tip = (p, face) => wb.hov ? label(wb.hov) : st.selMode === 'face' && facesOf(p)[face] ? label({ kind: 'face', part: p, id: face }) : esc(p.label);
  wb.tint = p => { const u = p.mat.userData.u.sfs.value; u.fill(-9); if (wb.marks && wb.marks.length) { wb.marks.filter(e => e.part === p).slice(0, 8).forEach((e, i) => { u[i] = e.id; }); return; } if (wb.lit && wb.lit.part === p && !wb.ents.length) wb.lit.ids.forEach((id, i) => { u[i] = id; }); wb.ents.filter(e => e.kind === 'face' && e.part === p).slice(0, 8).forEach((e, i) => { u[i] = e.id; }); };
  wb.keep = () => { if (kept) return; kept = wb.ents.map(e => ({ d: wb.describe(e), id: e.id })); wb.ents = []; wb.hov = null; };
  wb.heir = id => {
    if (st.parts.some(p => p.node === id)) return id;
    const by = new Map(live.doc.nodes.map(n => [n.id, n])), up = k => { const seen = new Set(), todo = [k]; while (todo.length) { const j = todo.pop(); if (seen.has(j)) continue; seen.add(j); todo.push(...((by.get(j) || {}).base || [])); } return seen; };
    const own = up(id), hit = st.parts.filter(p => up(p.node).has(id)), back = hit.length ? hit : st.parts.filter(p => own.has(p.node));
    return back.length === 1 ? back[0].node : null;
  };
  wb.whole = (p, i) => (p.info.rep || [])[i] ?? i;
  wb.pieces = e => { const r = e.part.info.rep || []; return r.some((q, i) => q === e.id && i !== e.id) ? r.flatMap((q, i) => q === e.id ? [{ ...e, id: i }] : []) : [e]; };
  wb.restore = () => {
    const out = [];
    for (const { d } of kept || []) {
      const to = wb.heir(d.node), part = st.parts.find(p => p.node === to);
      if (!part) continue;
      const id = d.kind === 'face' ? wb.whole(part, facesOf(part).findIndex(f => f.name === d.name)) : d.kind === 'edge' ? part.info.brep.findIndex(b => b.a === d.a && b.b === d.b) : vertsOf(part).findIndex(q => q.p.every((x, i) => Math.abs(x - d.at[i]) < 1e-6));
      if (id >= 0) out.push({ kind: d.kind, part, id });
    }
    wb.ents = out; kept = null;
    if (wb.changed) wb.changed();
  };
  wb.sketchOn = () => sketchOn();
  const sketchOn = () => { const e = wb.ents[0], f = faceOf(e); wb.sk.open({ host: `(face ${e.part.node} ${f.name})`, frame: f.frame, part: e.part, base: e.part.node, title: wb.faceName(e) }); };
  wb.actions = () => wb.ents.length ? [...(wb.ents.length === 1 && wb.ents[0].kind === 'face' && faceOf(wb.ents[0]).frame ? [{ name: 'Sketch', icon: 'sketch', run: sketchOn }] : []), ...FORMS.filter(f => ['face', 'edge', 'cyl'].includes(f.on) && wb.usable(f) && (!f.family || FORMS.find(x => x.family === f.family) === f)).map(f => ({ name: f.family || f.name, icon: f.icon, run: () => wb.start(f) }))] : [];
  wb.panel = el => {
    if (!wb.ents.length) return false;
    const e = wb.ents[0], d = wb.describe(e), row = (k, v, t = '') => `<dt>${k}</dt><dd>${v}</dd><dd>${t ? `<em class="pv ${t}">${t}</em>` : ''}</dd>`;
    const many = wb.ents.length > 1;
    let h;
    if (many) h = `<h3>${wb.ents.length} ${e.kind === 'vertex' ? 'vertices' : e.kind + 's'}</h3><div class="sub">on ${esc(wb.bodyName(e.part.node))}</div><dl class="lv">${wb.ents.slice(0, 12).map(x => { const y = wb.describe(x); return row(esc(x.kind === 'face' ? wb.faceName(x) : x.kind === 'edge' ? `Edge ${x.id + 1}` : `Point ${x.id + 1}`), y.len != null ? `${len(y.len)} ${unit.len}` : x.kind === 'face' ? `${num(x.part.info.farea[x.id] / scale() ** 2, 3)} ${unit.len}²` : y.at ? v3(y.at) : ''); }).join('')}</dl>`;
    else if (e.kind === 'face') h = `<h3>${esc(wb.faceName(e))}</h3><div class="sub">on ${esc(wb.bodyName(e.part.node))} · <code title="The kernel's name for this face">${esc(d.name)}</code></div><dl class="lv">
      ${row('Surface', esc(faceOf(e).kind))}${row('Loops', d.loops)}${row('Area', `${num(e.part.info.farea[e.id] / scale() ** 2, 3)} ${unit.len}²`, 'mesh')}
      ${d.frame ? row('Origin', v3(d.frame.o)) + row('Normal', v3(d.frame.n)) : ''}${d.axis ? row('Axis point', v3(d.axis.o)) + row('Direction', v3(d.axis.d)) : ''}
      ${d.radius ? row('Diameter', `${len(d.radius[0] + d.radius[1])} ${unit.len}`, 'certified') : ''}${d.side ? row('Side', d.side) : ''}</dl>`;
    else if (e.kind === 'edge') h = `<h3>${esc(edgeName(d))}</h3><div class="sub">on ${esc(wb.bodyName(e.part.node))}</div><dl class="lv">
      ${[['Between', d.a], ['and', d.b]].map(([k, n]) => row(k, `<span title="The kernel calls it ${esc(n)}">${esc(wb.called(e.part, n))}</span>`)).join('')}${d.dia ? row(ringed(d) ? 'Diameter' : 'Radius', `${len(ringed(d) ? d.dia : d.dia / 2)} ${unit.len}`) : ''}${d.len == null ? '' : row('Length', `${len(d.len)} ${unit.len}`)}${row('Sense', esc(d.sense))}${d.deg == null ? '' : row('Angle', `${num(d.deg)}°`)}</dl>`;
    else h = `<h3>Point</h3><div class="sub">on ${esc(wb.bodyName(e.part.node))}</div><dl class="lv">${['X', 'Y', 'Z'].map((k, i) => row(k, `${len(d.at[i])} ${unit.len}`)).join('')}</dl>`;
    const acts = wb.actions();
    el.innerHTML = h + (acts.length ? `<div class="acts wrap">${acts.map((a, i) => `<button data-wa="${i}">${esc(a.name)}</button>`).join('')}</div>` : '');
    el.querySelectorAll('[data-wa]').forEach(b => { b.onclick = ev => { ev.stopPropagation(); acts[+b.dataset.wa].run(); }; });
    return true;
  };
  const path = (p, pts) => { const o = []; for (let k = 0; k < pts.length; k += 3) { const s = toScreen(p, [pts[k], pts[k + 1], pts[k + 2]]); o.push(`${s[0].toFixed(1)},${s[1].toFixed(1)}`); } return o.join(' '); };
  const mark = (e, cls) => {
    if (e.kind === 'edge') return `<polyline class="${cls}" points="${path(e.part, e.part.info.brep[e.id].pts)}"/>`;
    if (e.kind === 'vertex') { const s = toScreen(e.part, vertsOf(e.part)[e.id].p); return `<circle class="${cls}" cx="${s[0].toFixed(1)}" cy="${s[1].toFixed(1)}" r="5.5"/>`; }
    return '';
  };
  const lined = () => wb.form && wb.form.edit == null && wb.form.f.on === 'edge' && wb.form.f.name !== 'Variable fillet' ? wb.rims(wb.ents).flatMap(r => r.es) : wb.ents;
  wb.draw = () => { over.innerHTML = [...lined(), ...(wb.pins || [])].map(e => mark(e, 'sel')).join('') + (wb.hov ? mark(wb.hov, 'hov') : '') + wb.layers.map(f => f()).join(''); };
  wb.sk = sketcher({ ...c, wb, value: k => evalKernel(k, live.doc.params), why: t => { const q = plainWhy(t); return `${q.text}${q.fix ? `. ${q.fix}` : ''}`; } });
  wb.gz = gizmos({ ...c, wb });
  wb.changed = () => { wb.gz.refresh(); if (wb.also) wb.also(); if (wb.tool && wb.tool.changed) wb.tool.changed(); }; wb.formed = wb.gz.formed;
  wb.layers.push(wb.sk.looseLayer, wb.sk.layer, wb.gz.layer);
  return wb;
}
