import { gizmos } from './gizmo.js';
import { sketcher } from './sketcher.js';
import { FORMS, fieldsOf, fill, slots, split, nodeText, insertMany, remove, toggle } from './features.js';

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
    wb.at = hit && hit.point.toArray();
    if (!x) { if (!(e.ctrlKey || e.metaKey)) wb.set([]); return true; }
    const had = wb.ents.some(o => same(o, x));
    wb.set(e.ctrlKey || e.metaKey ? had ? wb.ents.filter(o => !same(o, x)) : [...wb.ents.filter(o => o.kind === x.kind && o.part === x.part), x] : [x]);
    return true;
  };
  wb.form = null;
  const nodeOf = id => live.doc.nodes.find(n => n.id === id);
  const partNode = () => { const e = wb.ents[0], s = [...st.sel][0]; return e ? e.part.node : s ? s.node : live.doc.parts[live.doc.parts.length - 1]; };
  const tail = () => live.roll ?? null;
  wb.why = id => { const l = live.last && !live.last.ok && live.last.why.find(w => w.startsWith(`node ${id}:`)); return l ? (l.match(/why: ([^|]*)/) || [, l])[1].trim() : ''; };
  wb.many = async (steps, label) => {
    const p = insertMany(live.doc, steps, tail()), was = live.doc.upto ?? null;
    if (live.roll != null) live.roll = p.ids[p.ids.length - 1];
    const r = await c.apply(p.edits, label);
    if (!r.ok && live.roll !== was) await c.roll(was);
    return { ...r, ids: p.ids, id: p.ids[p.ids.length - 1] };
  };
  const hitXY = () => {
    const e = wb.ents[0], f = e && e.kind === 'face' && faceOf(e).frame;
    if (!f || !wb.at) return {};
    const w = wb.at.map((x, k) => x - f.o[k]), d = a => num(w[0] * a[0] + w[1] * a[1] + w[2] * a[2], 1);
    return { X: d(f.x), Y: d(f.y) };
  };
  const sketches = () => live.doc.nodes.filter(n => n.op === 'sketch').map(n => n.id);
  wb.usable = f => {
    const k = wb.ents[0] && wb.ents[0].kind, flat = k === 'face' && !!faceOf(wb.ents[0]).frame;
    return f.on === 'body' || (f.on === 'sketch' ? sketches().length > 0 && (f.mat === 'create' || live.doc.parts.length > 0) : f.on === 'face' ? flat && wb.ents.length === 1 : f.on === 'edge' ? k === 'edge' : f.on === 'parts' ? live.doc.parts.length > 1 : live.doc.parts.length > 0);
  };
  wb.start = f => {
    const e = wb.ents[0], base = partNode(), xy = hitXY();
    wb.form = { f, base, face: e && e.kind === 'face' ? `(face ${base} ${faceOf(e).name})` : '', edges: e && e.kind === 'edge' ? wb.ents.map(x => { const d = wb.describe(x); return [d.a, d.b]; }) : [],
      vals: Object.fromEntries(slots(f.tpl).map(([k, d]) => [k, xy[k] ?? d])), sketch: sketches().slice(-1)[0], other: live.doc.parts.find(p => p !== base) };
    if (wb.formed) wb.formed();
    c.render();
  };
  wb.stop = () => { wb.form = null; if (wb.formed) wb.formed(); c.render(); };
  wb.commit = async () => {
    const m = wb.form;
    if (!m || c.blocked()) return null;
    const own = m.f.tpl.includes('{@base}') && m.f.mat !== 'create' && m.f.name !== 'Offset plane';
    const steps = m.f.on === 'edge'
      ? m.edges.map(([a, b], i) => { const base = ids => i ? ids[i - 1] : m.base; return { make: ids => fill(m.f.tpl, { ...m.vals, '@base': base(ids), '@edge': `(edge ${base(ids)} ${a} ${b})` }), mat: m.f.mat, base }; })
      : [{ make: () => fill(m.f.tpl, { ...m.vals, '@base': m.base, '@face': m.face, '@sketch': m.sketch, '@other': m.other }), mat: m.f.mat, base: own ? m.base : null }];
    const r = await wb.many(steps, m.f.name + (m.edges.length > 1 ? ` ${m.edges.length} edges` : ''));
    if (r.ok) wb.stop();
    return r;
  };
  const field = (k, v) => `<label class="prm"><span>${esc(k)}</span><input data-f="${esc(k)}" value="${esc(v)}" spellcheck="false"></label>`;
  const formHtml = () => {
    const m = wb.form, pick = (k, xs, v) => `<label class="prm"><span>${k}</span><select data-s="${k}">${xs.map(x => `<option${x === v ? ' selected' : ''}>${x}</option>`).join('')}</select></label>`;
    return `<div class="fform" id="fform"><h4>${esc(m.f.name)}</h4>${m.f.tpl.includes('{@base}') ? `<div class="none">on node ${m.base}${m.face ? ` · ${esc(m.face.split(' ')[2].slice(0, -1))}` : ''}${m.edges.length ? ` · ${m.edges.length} edge${m.edges.length > 1 ? 's' : ''}` : ''}</div>` : ''}
      ${m.f.tpl.includes('{@sketch}') ? pick('sketch', sketches(), m.sketch) : ''}${m.f.tpl.includes('{@other}') ? pick('other', live.doc.parts.filter(p => p !== m.base), m.other) : ''}
      ${slots(m.f.tpl).map(([k]) => field(k, m.vals[k])).join('')}<div class="acts"><button data-do="ok">Apply</button><button data-do="no">Cancel</button></div></div>`;
  };
  const editHtml = n => {
    const s = split(n), g = fieldsOf(s.op);
    return `<div class="fform" id="fedit">${g ? g.vals.filter(([k]) => k[0] !== '@').map(([k, v]) => field(k, v)).join('') : ''}
      <textarea spellcheck="false" rows="${Math.min(8, 2 + Math.ceil(s.op.length / 38))}">${esc(s.op)}</textarea>
      <div class="acts"><button data-do="ok">Apply</button><button data-do="no">Cancel</button></div></div>`;
  };
  wb.editing = null;
  wb.tree = (el, d) => {
    const at = d.upto == null ? d.nodes.length : d.nodes.findIndex(n => n.id === d.upto) + 1;
    const row = (n, i) => {
      const off = n.op === 'suppressed', why = wb.why(n.id), sel = [...st.sel].some(p => p.node === n.id);
      return `<div class="feat${d.parts.includes(n.id) ? ' part' : ''}${n.status !== 'ok' || why ? ' bad' : ''}${off ? ' off' : ''}${i >= at ? ' later' : ''}${sel ? ' sel' : ''}" data-n="${n.id}" title="${esc(why || n.text)}">
        <span class="id">${n.id}</span><span class="op">${esc(off ? split(n).op.match(/^\((\S+)/)[1] : n.op)}</span>${n.base.length ? `<span class="on">← ${n.base.join(', ')}</span>` : ''}
        <span class="tools">${n.op === 'sketch' || n.op === 'plane' ? `<button data-t="sk" title="${n.op === 'plane' ? 'Sketch on this plane' : 'Open in the sketcher'}">Sketch</button>` : ''}<button data-t="edit" title="Edit">Edit</button>${n.base.length || off ? `<button data-t="supp" title="${off ? 'Switch on' : 'Suppress'}">${off ? 'On' : 'Off'}</button>` : ''}<button data-t="del" title="Delete">Del</button></span>
        <b class="st ${off ? 'na' : why || n.status !== 'ok' ? 'fail' : 'ok'}">${off ? 'off' : why || n.status !== 'ok' ? 'fail' : 'ok'}</b></div>${wb.editing === n.id ? editHtml(n) : ''}`;
    };
    const bar = '<div id="rollbar" title="Drag to roll the design back"><i></i></div>';
    const use = FORMS.filter(wb.usable);
    el.innerHTML = `<h4>Features<button id="b-add"${c.blocked() ? ' disabled' : ''}>+ Add</button></h4><div id="addmenu" hidden>${['xy', 'xz', 'yz'].map(p => `<button data-sk="${p}">Sketch on ${p.toUpperCase()}</button>`).join('')}${use.map(f => `<button data-add="${esc(f.name)}">${esc(f.name)}</button>`).join('')}</div>${wb.form ? formHtml() : ''}
      ${d.nodes.map((n, i) => (i === at ? bar : '') + row(n, i)).join('')}${at === d.nodes.length ? bar : ''}`;
    const q = s => el.querySelectorAll(s);
    el.querySelector('#b-add').onclick = () => { const m = el.querySelector('#addmenu'); m.hidden = !m.hidden; };
    q('[data-sk]').forEach(b => { b.onclick = () => wb.sk.open({ world: b.dataset.sk }); });
    q('[data-add]').forEach(b => { b.onclick = () => wb.start(FORMS.find(f => f.name === b.dataset.add)); });
    q('.feat').forEach(r => {
      const n = nodeOf(+r.dataset.n);
      r.onclick = e => {
        const t = e.target.dataset.t;
        if (c.blocked()) return;
        if (t === 'sk') return wb.sk.open(n.op === 'plane' ? { node: n.id } : { node: n.id, edit: n.id });
        if (t === 'edit') { wb.editing = wb.editing === n.id ? null : n.id; return c.render(); }
        if (t === 'supp') return c.apply([toggle(n)], `${n.op === 'suppressed' ? 'switch on' : 'suppress'} node ${n.id}`);
        if (t === 'del') return c.apply(remove(live.doc, n.id), `delete node ${n.id}`);
        const p = st.parts.find(x => x.node === n.id);
        if (p) c.select(p, false);
      };
      r.ondblclick = () => { wb.editing = n.id; c.render(); };
    });
    const F = el.querySelector('#fform'), E = el.querySelector('#fedit');
    const keys = (b, ok, no) => b.querySelectorAll('input,textarea').forEach(i => { i.onkeydown = e => { if (e.key === 'Enter' && (i.tagName === 'INPUT' || e.ctrlKey)) { e.preventDefault(); ok(); } if (e.key === 'Escape') { e.stopPropagation(); no(); } }; });
    if (F) {
      F.querySelectorAll('[data-f]').forEach(i => { i.oninput = () => { wb.form.vals[i.dataset.f] = i.value.trim(); if (wb.formed) wb.formed(); }; });
      F.querySelectorAll('[data-s]').forEach(i => { i.onchange = () => { wb.form[i.dataset.s] = +i.value; }; });
      F.querySelector('[data-do=ok]').onclick = wb.commit; F.querySelector('[data-do=no]').onclick = wb.stop;
      keys(F, wb.commit, wb.stop);
    }
    if (E) {
      const n = nodeOf(wb.editing), s = split(n), g = fieldsOf(s.op), ta = E.querySelector('textarea');
      E.querySelectorAll('[data-f]').forEach(i => { i.oninput = () => { const v = Object.fromEntries(g.vals); E.querySelectorAll('[data-f]').forEach(j => { v[j.dataset.f] = j.value.trim(); }); ta.value = fill(g.form.tpl, v); }; });
      const stop = () => { wb.editing = null; c.render(); };
      const ok = async () => {
        if (c.blocked()) return;
        const op = ta.value.trim();
        if (op === s.op) return stop();
        const r = await c.apply([s.off ? nodeText(n.id, `(suppressed ${n.base[0]} ${op} ${s.intent})`, '(intent same any any any any)') : nodeText(n.id, op, s.intent)], `edit node ${n.id}`);
        if (r.ok) stop();
      };
      E.querySelector('[data-do=ok]').onclick = ok; E.querySelector('[data-do=no]').onclick = stop;
      keys(E, ok, stop);
    }
    const B = el.querySelector('#rollbar');
    B.onpointerdown = e => {
      e.preventDefault(); if (c.blocked()) return;
      const rows = [...q('.feat')];
      let to = at;
      B.classList.add('drag');
      const mv = v => { to = Math.max(1, rows.filter(r => { const b = r.getBoundingClientRect(); return b.top + b.height / 2 < v.clientY; }).length); el.insertBefore(B, rows[to] || null); rows.forEach((r, i) => r.classList.toggle('later', i >= to)); };
      const upr = () => { removeEventListener('pointermove', mv); removeEventListener('pointerup', upr); B.classList.remove('drag'); if (to !== at) c.roll(to >= rows.length ? null : +rows[to - 1].dataset.n); };
      addEventListener('pointermove', mv); addEventListener('pointerup', upr);
    };
  };
  wb.clear = () => { if (wb.ents.length) { wb.ents = []; if (wb.changed) wb.changed(); } wb.hov = null; };
  wb.hover = (hit, q) => {
    const h = st.selMode === 'edge' || st.selMode === 'vertex' ? near(q[0], q[1], st.selMode) : null;
    if (same(h, wb.hov) || (!h && !wb.hov)) return;
    wb.hov = h; c.dirty();
    const t = document.getElementById('tip');
    if (h) { t.hidden = false; t.innerHTML = label(h); }
  };
  const faceOf = e => facesOf(e.part)[e.id] || {};
  const edgeOf = e => { const b = e.part.info.brep[e.id]; return edgesOf(e.part).find(x => x.id === b.id) || { sel: `(edge ${e.part.node} ${b.a} ${b.b})`, a: b.a, b: b.b, kind: 'edge', len: null, sense: '' }; };
  wb.describe = e => e.kind === 'face' ? { ...faceOf(e), surface: faceOf(e).kind, kind: 'face', node: e.part.node } : e.kind === 'edge' ? { node: e.part.node, ...edgeOf(e), curve: edgeOf(e).kind, kind: 'edge' }
    : { kind: 'vertex', node: e.part.node, at: vertsOf(e.part)[e.id].p };
  const label = e => { const d = wb.describe(e); return e.kind === 'face' ? `${esc(d.name)}<span>${esc(facesOf(e.part)[e.id].kind)}</span>` : e.kind === 'edge' ? `${esc(d.a)} | ${esc(d.b)}<span>${esc(d.curve)}${d.len == null ? '' : ` · ${num(d.len)} mm`}</span>` : `Vertex<span>${v3(d.at)}</span>`; };
  wb.tip = (p, face) => wb.hov ? label(wb.hov) : st.selMode === 'face' && facesOf(p)[face] ? label({ kind: 'face', part: p, id: face }) : esc(p.label);
  wb.tint = p => { const u = p.mat.userData.u.sfs.value; u.fill(-9); wb.ents.filter(e => e.kind === 'face' && e.part === p).slice(0, 8).forEach((e, i) => { u[i] = e.id; }); };
  wb.keep = () => { if (kept) return; kept = wb.ents.map(e => ({ d: wb.describe(e), id: e.id })); wb.ents = []; wb.hov = null; };
  wb.heir = id => {
    if (st.parts.some(p => p.node === id)) return id;
    const by = new Map(live.doc.nodes.map(n => [n.id, n])), up = k => { const seen = new Set(), todo = [k]; while (todo.length) { const j = todo.pop(); if (seen.has(j)) continue; seen.add(j); todo.push(...((by.get(j) || {}).base || [])); } return seen; };
    const own = up(id), hit = st.parts.filter(p => up(p.node).has(id)), back = hit.length ? hit : st.parts.filter(p => own.has(p.node));
    return back.length === 1 ? back[0].node : null;
  };
  wb.restore = () => {
    const out = [];
    for (const { d } of kept || []) {
      const to = wb.heir(d.node), part = st.parts.find(p => p.node === to);
      if (!part) continue;
      const id = d.kind === 'face' ? facesOf(part).findIndex(f => f.name === d.name) : d.kind === 'edge' ? part.info.brep.findIndex(b => b.a === d.a && b.b === d.b) : vertsOf(part).findIndex(q => q.p.every((x, i) => Math.abs(x - d.at[i]) < 1e-6));
      if (id >= 0) out.push({ kind: d.kind, part, id });
    }
    wb.ents = out; kept = null;
    if (wb.changed) wb.changed();
  };
  const sketchOn = () => { const e = wb.ents[0], f = faceOf(e); wb.sk.open({ host: `(face ${e.part.node} ${f.name})`, frame: f.frame, part: e.part, base: e.part.node }); };
  wb.actions = () => wb.ents.length ? [...(wb.ents.length === 1 && wb.ents[0].kind === 'face' && faceOf(wb.ents[0]).frame ? [{ name: 'Sketch', run: sketchOn }] : []), ...FORMS.filter(f => (f.on === 'face' || f.on === 'edge') && wb.usable(f)).map(f => ({ name: f.name, run: () => wb.start(f) }))] : [];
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
  wb.sk = sketcher({ ...c, wb });
  wb.gz = gizmos({ ...c, wb });
  wb.changed = () => { wb.gz.refresh(); if (wb.also) wb.also(); }; wb.formed = wb.gz.formed;
  wb.layers.push(wb.sk.looseLayer, wb.sk.layer, wb.gz.layer);
  return wb;
}
