const esc = t => String(t).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const num = (x, d = 3) => String(+(+x).toFixed(d));
const v3 = a => a.map(x => num(x)).join(', ');

export function workbench(c) {
  const { THREE, st, cv, live } = c, over = document.getElementById('over');
  const wb = { ents: [], hov: null, layers: [] };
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
    const m = new Map();
    for (const e of p.info.brep) {
      const n = e.pts.length, a = [...e.pts.slice(0, 3)], b = [...e.pts.slice(n - 3)];
      if (Math.hypot(a[0] - b[0], a[1] - b[1], a[2] - b[2]) < 1e-9) continue;
      for (const q of [a, b]) { const k = q.map(x => x.toFixed(6)).join(); const o = m.get(k) || { p: q, edges: [] }; o.edges.push(e); m.set(k, o); }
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
  wb.entAt = (hit, x, y) => st.selMode === 'face' ? hit && hit.face >= 0 && facesOf(hit.part)[hit.face] ? { kind: 'face', part: hit.part, id: hit.face } : null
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
    if (st.selMode === 'part') return false;
    const x = wb.entAt(hit, e.clientX, e.clientY);
    if (!x) { if (!(e.ctrlKey || e.metaKey)) wb.set([]); return true; }
    const had = wb.ents.some(o => same(o, x));
    wb.set(e.ctrlKey || e.metaKey ? had ? wb.ents.filter(o => !same(o, x)) : [...wb.ents.filter(o => o.kind === x.kind && o.part === x.part), x] : [x]);
    return true;
  };
  wb.clear = () => { if (wb.ents.length) { wb.ents = []; if (wb.changed) wb.changed(); } wb.hov = null; };
  wb.hover = (hit, q) => {
    const h = st.selMode === 'edge' || st.selMode === 'vertex' ? near(q[0], q[1], st.selMode) : null;
    if (same(h, wb.hov) || (!h && !wb.hov)) return;
    wb.hov = h; c.dirty();
    const t = document.getElementById('tip');
    if (h) { t.hidden = false; t.innerHTML = label(h); }
  };
  const faceOf = e => facesOf(e.part)[e.id];
  const edgeOf = e => { const b = e.part.info.brep[e.id]; return edgesOf(e.part).find(x => x.id === b.id) || { sel: `(edge ${e.part.node} ${b.a} ${b.b})`, a: b.a, b: b.b, kind: 'edge', len: null, sense: '' }; };
  wb.describe = e => e.kind === 'face' ? { ...faceOf(e), surface: faceOf(e).kind, kind: 'face', node: e.part.node } : e.kind === 'edge' ? { node: e.part.node, ...edgeOf(e), curve: edgeOf(e).kind, kind: 'edge' }
    : { kind: 'vertex', node: e.part.node, at: vertsOf(e.part)[e.id].p };
  const label = e => { const d = wb.describe(e); return e.kind === 'face' ? `${esc(d.name)}<span>${esc(facesOf(e.part)[e.id].kind)}</span>` : e.kind === 'edge' ? `${esc(d.a)} | ${esc(d.b)}<span>${esc(d.curve)}${d.len == null ? '' : ` · ${num(d.len)} mm`}</span>` : `Vertex<span>${v3(d.at)}</span>`; };
  wb.tip = (p, face) => wb.hov ? label(wb.hov) : st.selMode === 'face' && facesOf(p)[face] ? label({ kind: 'face', part: p, id: face }) : esc(p.label);
  wb.tint = p => { const u = p.mat.userData.u.sfs.value; u.fill(-9); wb.ents.filter(e => e.kind === 'face' && e.part === p).slice(0, 8).forEach((e, i) => { u[i] = e.id; }); };
  wb.keep = () => { kept = wb.ents.map(e => ({ d: wb.describe(e), id: e.id })); wb.ents = []; wb.hov = null; };
  wb.restore = () => {
    const out = [];
    for (const { d } of kept || []) {
      const part = st.parts.find(p => p.node === d.node);
      if (!part) continue;
      const id = d.kind === 'face' ? facesOf(part).findIndex(f => f.name === d.name) : d.kind === 'edge' ? part.info.brep.findIndex(b => b.a === d.a && b.b === d.b) : vertsOf(part).findIndex(q => q.p.every((x, i) => Math.abs(x - d.at[i]) < 1e-6));
      if (id >= 0) out.push({ kind: d.kind, part, id });
    }
    wb.ents = out; kept = null;
    if (wb.changed) wb.changed();
  };
  wb.actions = () => [];
  wb.panel = el => {
    if (!wb.ents.length) return false;
    const e = wb.ents[0], d = wb.describe(e), row = (k, v, t = '') => `<dt>${k}</dt><dd>${v}</dd><dd>${t ? `<em class="pv ${t}">${t}</em>` : ''}</dd>`;
    const many = wb.ents.length > 1;
    let h;
    if (many) h = `<h3>${wb.ents.length} ${e.kind === 'vertex' ? 'vertices' : e.kind + 's'}</h3><div class="sub">node ${e.part.node}</div><dl class="lv">${wb.ents.slice(0, 12).map(x => { const y = wb.describe(x); return row(esc(y.name || (y.a ? `${y.a} | ${y.b}` : 'vertex')), y.len != null ? `${num(y.len)} mm` : y.at ? v3(y.at) : ''); }).join('')}</dl>`;
    else if (e.kind === 'face') h = `<h3>${esc(d.name)}</h3><div class="sub">${esc(faceOf(e).kind)} face of node ${d.node}</div><dl class="lv">
      ${row('Surface', esc(faceOf(e).kind))}${row('Loops', d.loops)}${row('Area', `${num(e.part.info.farea[e.id], 2)} mm²`, 'mesh')}
      ${d.frame ? row('Origin', v3(d.frame.o)) + row('Normal', v3(d.frame.n)) : ''}${d.axis ? row('Axis point', v3(d.axis.o)) + row('Direction', v3(d.axis.d)) : ''}
      ${d.radius ? row('Diameter', `${num(d.radius[0] + d.radius[1])} mm`, 'certified') : ''}${d.side ? row('Side', d.side) : ''}</dl>`;
    else if (e.kind === 'edge') h = `<h3>${esc(d.curve[0].toUpperCase() + d.curve.slice(1))} edge</h3><div class="sub">node ${d.node}</div><dl class="lv">
      ${row('Between', esc(d.a))}${row('and', esc(d.b))}${d.len == null ? '' : row(d.curve === 'circle' ? 'Diameter' : 'Length', `${num(d.len)} mm`)}${row('Sense', esc(d.sense))}${d.deg == null ? '' : row('Angle', `${num(d.deg)}°`)}</dl>`;
    else h = `<h3>Vertex</h3><div class="sub">node ${d.node}</div><dl class="lv">${row('X', num(d.at[0]))}${row('Y', num(d.at[1]))}${row('Z', num(d.at[2]))}</dl>`;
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
  wb.draw = () => { over.innerHTML = wb.ents.map(e => mark(e, 'sel')).join('') + (wb.hov ? mark(wb.hov, 'hov') : '') + wb.layers.map(f => f()).join(''); };
  return wb;
}
