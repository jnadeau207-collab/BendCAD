import { esc, post } from './api.js';
import { plainWhy } from './dialog.js';
const REF = /\[(?:(node|param|edge|corner) ([\w.-]+)|(n\d+\.[\w.]+))\]/g;

export function copilot(ctx) {
  const { wb, live, st, scene, THREE, dirty } = ctx, $ = id => document.getElementById(id), el = $('acol');
  const A = { open: false, turns: [], agents: 0, lit: [] };
  const facesOf = p => live.doc.faces[p.node] || [];

  A.context = () => {
    const sel = wb.ents.map(e => { const d = wb.describe(e), f = e.kind === 'face' ? facesOf(e.part)[e.id] : null; return { kind: e.kind, node: e.part.node, selector: e.kind === 'face' ? `(face ${e.part.node} ${f.name})` : e.kind === 'edge' ? `(edge ${e.part.node} ${d.a} ${d.b})` : undefined, ...d, ...(f ? { surface: f.kind, area_mm2: +e.part.info.farea[e.id].toFixed(3), local_bounds: bounds(e, f) } : {}) }; });
    const m = st.meas && st.meas.length === 2 ? { points: st.meas.map(x => x.p.toArray()), distance_mm: st.meas[0].p.distanceTo(st.meas[1].p) } : wb.measured || null;
    return { rev: live.doc.rev, rolled_back_to: live.roll ?? null, parts: live.doc.parts, names: Object.fromEntries(live.doc.parts.map(p => [p, wb.bodyName(p)])), params: live.doc.params.map(p => `${p.name}=${p.value}`), selected_parts: [...st.sel].map(p => p.node), selection: sel, clicked_at: sel.length ? wb.at : null, measurement: m, process: live.proc, checks: live.checks && live.checks.node === live.node ? live.checks : live.checks };
  };
  const bounds = (e, f) => {
    if (!f.frame) return undefined;
    const g = e.part.mesh.geometry, ps = g.attributes.position.array, id = g.index.array, fid = g.attributes.fid.array, b = [Infinity, Infinity, -Infinity, -Infinity];
    for (let i = 0; i < id.length; i++) if (Math.round(fid[id[i]]) === e.id) { const v = [0, 1, 2].map(k => ps[3 * id[i] + k] - f.frame.o[k]), x = v.reduce((s, q, k) => s + q * f.frame.x[k], 0), y = v.reduce((s, q, k) => s + q * f.frame.y[k], 0); b[0] = Math.min(b[0], x); b[1] = Math.min(b[1], y); b[2] = Math.max(b[2], x); b[3] = Math.max(b[3], y); }
    return { x: [+b[0].toFixed(4), +b[2].toFixed(4)], y: [+b[1].toFixed(4), +b[3].toFixed(4)] };
  };

  const clear = () => { for (const m of A.lit) { scene.remove(m); m.geometry.dispose(); m.material.dispose(); } A.lit = []; A.on = null; A.pairs = null; dirty(); };
  A.swap = p => { if (A.pairs && A.pairs.some(x => x[0] === p)) paint(A.pairs); };
  A.light = (pairs, ms) => { clearTimeout(A.t); paint(pairs); if (ms) A.t = setTimeout(clear, ms); };
  const paint = pairs => {
    clear(); A.pairs = pairs;
    A.on = pairs.map(([p, i]) => facesOf(p)[i] && facesOf(p)[i].name);
    for (const p of new Set(pairs.map(x => x[0]))) {
      const ids = new Set(pairs.filter(x => x[0] === p).map(x => wb.whole(p, x[1]))), g = p.mesh.geometry, id = g.index.array, fid = g.attributes.fid.array, idx = [];
      for (let t = 0; t < id.length; t += 3) if (ids.has(Math.round(fid[id[t]]))) idx.push(id[t], id[t + 1], id[t + 2]);
      const q = new THREE.BufferGeometry(); q.setAttribute('position', g.attributes.position.clone()); q.setIndex(idx);
      const m = new THREE.Mesh(q, new THREE.MeshBasicMaterial({ color: 0x46D88C, transparent: true, opacity: 0.5, side: THREE.DoubleSide, depthWrite: false, polygonOffset: true, polygonOffsetFactor: -2, polygonOffsetUnits: -2 }));
      m.matrixAutoUpdate = false; m.matrix.copy(p.mesh.matrixWorld); m.renderOrder = 6; m.frustumCulled = false; scene.add(m); A.lit.push(m);
    }
    dirty();
  };
  const sign = d => new Map(d.parts.map(n => { const p = st.parts.find(x => x.node === n), f = new Map(); if (p) (d.faces[n] || []).forEach((x, i) => { const a = p.info.farea[i]; f.set(x.name, [a || 0, ctx.fine.has(p.key), `${x.kind} ${x.loops} ${x.radius ? x.radius[0].toPrecision(9) : ''} ${x.frame ? (x.frame.o[0] * x.frame.n[0] + x.frame.o[1] * x.frame.n[1] + x.frame.o[2] * x.frame.n[2]).toPrecision(9) : ''}`]); }); return [n, f]; }));
  const same = (a, b) => a && a[2] === b[2] && Math.abs(a[0] - b[0]) <= (a[1] === b[1] ? 1e-4 : 0.03) * Math.max(a[0], b[0]);
  A.before = () => { A.was = live.doc && st.parts.length ? { rev: live.doc.rev, sig: sign(live.doc) } : null; };
  A.after = mine => {
    const w = A.was; A.was = null;
    if (mine) clear();
    if (!w || w.rev === live.doc.rev || mine) return;
    const now = sign(live.doc), out = [];
    for (const [n, f] of now) {
      const old = w.sig.get(n) || [...w.sig.values()].find(o => [...f.keys()].some(k => o.has(k))) || new Map(), p = st.parts.find(x => x.node === n);
      if (p) facesOf(p).forEach((x, i) => { if (!same(old.get(x.name), f.get(x.name))) out.push([p, i]); });
    }
    if (out.length) A.light(out, 9000);
  };

  A.go = (kind, id) => {
    const parts = st.parts.filter(p => p.root.visible);
    if (kind === 'node') { const p = st.parts.find(x => x.node === wb.heir(+id)); if (!p) return false; ctx.mode('part'); ctx.select(p, false); ctx.fit([p]); return true; }
    if (kind === 'param') { const i = document.querySelector(`[data-p="${CSS.escape(id)}"]`); if (i) { i.focus(); i.select(); } return !!i; }
    const near = [...st.sel][0], order = near ? [near, ...parts.filter(p => p !== near)] : parts;
    for (const p of order) {
      const face = kind === 'face', i = face ? facesOf(p).findIndex(f => f.name === id) : (live.doc.edges[p.node] || []).findIndex(e => e.id === +id);
      if (i < 0) continue;
      ctx.mode(face ? 'face' : 'edge'); wb.set([{ kind: face ? 'face' : 'edge', part: p, id: face ? wb.whole(p, i) : i }]); ctx.fit([p]); return true;
    }
    return false;
  };
  const nodeAt = id => live.doc.nodes.find(n => n.id === +id);
  const title = (k, a) => {
    if (k === 'node') { const n = nodeAt(a); return n ? wb.nameOf(n) : `node ${a}`; }
    if (k) return k === 'param' ? a : `${k} ${a}`;
    const p = st.parts.find(x => facesOf(x).some(f => f.name === a)); return p ? wb.called(p, a) : a;
  };
  const rich = t => esc(t).replace(REF, (m, k, a, f) => `<a class="ref" title="${esc(m.slice(1, -1))}" data-k="${k === 'corner' ? 'edge' : k || 'face'}" data-r="${esc(f || a)}">${esc(title(k, f || a))}</a>`).replace(/\n/g, '<br>');
  const VERB = { eval: 'Checked the design', faces: 'Looked at the faces', edges: 'Looked at the edges', mass: 'Worked out the mass', measure: 'Measured', make: 'Checked how it is made', check: 'Checked the design', std: 'Looked up a standard', load: 'Solved a load', modes: 'Solved the vibration modes', view: 'Looked at the model', tess: 'Looked at the model' };
  const did = s => {
    if (!s.ok) return `One try refused, nothing changed: ${plainWhy(s.text).text}`;
    if (s.verb !== 'apply') return VERB[s.verb] || `Ran ${s.verb}`;
    const ids = [...new Set([...s.text.matchAll(/\(node (\d+)/g)].map(m => +m[1]))].map(i => nodeAt(i) ? wb.nameOf(nodeAt(i)) : null).filter(Boolean), ps = [...s.text.matchAll(/\(param (\w+)/g)].map(m => m[1]);
    return ids.length + ps.length ? `Wrote ${[...ids, ...ps].join(', ')}` : 'Changed the design';
  };
  const later = t => { const h = live.doc.history.items || []; const i = h.findIndex(x => x.rev === t.rev1); return i < 0 ? 0 : live.doc.history.cur - i; };
  A.render = () => {
    el.hidden = !A.open; document.body.classList.toggle('aopen', A.open); $('b-ai').classList.toggle('on', A.open);
    if (!A.open) return;
    const typed = $('ai-in') ? $('ai-in').value : '', had = document.activeElement && document.activeElement.id === 'ai-in';
    const sel = wb.ents.map(e => { const d = wb.describe(e); return e.kind === 'face' ? [wb.faceName(e), d.name] : d.a ? [`Edge of ${wb.called(e.part, d.a)}`, `${d.a} | ${d.b}`] : ['Point', '']; }), chips = sel.length ? sel.slice(0, 3).map(s => `<span class="chip" title="${esc(s[1])}">${esc(s[0])}</span>`).join('') + (sel.length > 3 ? `<span class="chip">+${sel.length - 3}</span>` : '') : [...st.sel].slice(0, 2).map(p => `<span class="chip">${esc(wb.bodyName(p.node))}</span>`).join('') || '<span class="none">nothing selected</span>';
    el.innerHTML = `<h3>Assistant<span class="ag ${A.agents ? 'ok' : ''}">${A.agents ? 'connected' : 'not connected'}</span></h3>
      <div class="log">${A.turns.map(t => `<div class="turn ${t.state}" data-t="${t.id}"><div class="you">${esc(t.prompt)}</div>
        ${t.steps.length ? `<div class="steps">${t.steps.map(s => `<div class="${s.ok ? '' : 'bad'}" title="${esc(s.text)}">${esc(did(s))}</div>`).join('')}</div>` : ''}
        ${t.reply ? `<div class="say">${rich(t.reply)}</div>` : t.state === 'waiting' ? '<div class="none">waiting for the assistant</div>' : t.state === 'working' ? '<div class="none">working</div>' : ''}
        ${t.rev1 && t.rev1 !== t.rev0 ? `<div class="acts">${t.reverted && live.doc.rev !== t.rev1 ? '<span class="none">reverted</span>' : `<button data-rv="${t.id}">Revert${later(t) > 0 ? ` (and ${later(t)} later)` : ''}</button>`}<button data-in="${t.id}">Inspect</button></div>` : ''}</div>`).join('') || `<div class="none">Ask for a change in plain words. The current selection goes with it.</div>`}</div>
      ${A.agents || !A.turns.some(t => t.state === 'waiting') ? '' : '<div class="none hint">To connect, tell a Claude session that has the bendcad MCP server: “be the co-pilot in my BendCAD viewer”.</div>'}
      <div class="ctx">${chips}</div><textarea id="ai-in" rows="3" placeholder="Add 4 M4 counterbored holes on this face" spellcheck="false"></textarea><div class="acts"><button id="ai-go">Send</button></div>`;
    const inp = $('ai-in'), log = el.querySelector('.log');
    inp.value = typed; if (had) { inp.focus(); inp.setSelectionRange(typed.length, typed.length); }
    log.scrollTop = log.scrollHeight;
    const go = async () => { const p = inp.value.trim(); if (!p) return; inp.value = ''; await post('/api/ask', { prompt: p, context: A.context() }); };
    $('ai-go').onclick = go; inp.onkeydown = e => { e.stopPropagation(); if (e.key === 'Enter' && !e.shiftKey) { e.preventDefault(); go(); } };
    el.querySelectorAll('.ref').forEach(a => { a.onclick = () => { if (!A.go(a.dataset.k, a.dataset.r)) a.classList.add('gone'); }; });
    el.querySelectorAll('[data-rv]').forEach(b => { b.onclick = async () => { const t = A.turns.find(x => x.id === +b.dataset.rv); b.disabled = true; clear(); await ctx.restore(t.rev0); await post('/api/reverted', { id: t.id }); }; });
    el.querySelectorAll('[data-in]').forEach(b => { b.onclick = () => { const t = A.turns.find(x => x.id === +b.dataset.in), own = new RegExp(`^n(${t.nodes.join('|')})\\.`), hit = []; for (const p of st.parts) facesOf(p).forEach((f, i) => { if (t.nodes.length && own.test(f.name)) hit.push([p, i]); }); A.light(hit); if (hit.length) ctx.fit([...new Set(hit.map(x => x[0]))]); }; });
  };
  A.chat = m => { A.turns = m.turns; A.agents = m.agents; const n = $('b-ai'); n.classList.toggle('new', !A.open && A.turns.some(t => t.state === 'done')); A.render(); };
  A.toggle = () => { A.open = !A.open; A.render(); if (A.open) $('ai-in').focus(); };
  $('b-ai').onclick = A.toggle;
  A.clear = clear;
  A.info = () => ({ open: A.open, turns: A.turns, agents: A.agents, lit: A.on });
  return A;
}
