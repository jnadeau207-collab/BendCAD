import { split, toggle, remove, tagText, nodeText } from './features.js';
import { icon, opIcon } from './icons.js';
import { esc } from './api.js';

const WORD = { box: 'Box', cylinder: 'Cylinder', cone: 'Cone', sphere: 'Sphere', torus: 'Torus', prism: 'Extrude', pad: 'Boss', pocket: 'Pocket', holes: 'Hole', 'pattern-holes': 'Hole pattern', revolve: 'Revolve', sketch: 'Sketch', plane: 'Plane', fillet: 'Fillet', chamfer: 'Chamfer', shell: 'Shell', draft: 'Draft', offset: 'Offset', thicken: 'Thicken', move: 'Move', rotate: 'Rotate', mirror: 'Mirror', union: 'Join', difference: 'Cut', intersection: 'Common', pattern: 'Pattern', sheet: 'Sheet metal', bend: 'Bend', hem: 'Hem', flat: 'Sheet', screw: 'Screw', bearing: 'Bearing', gear: 'Gear', xthread: 'Thread', groove: 'Groove', keyway: 'Keyway', loft: 'Loft', sweep: 'Sweep', import: 'Imported body' };
const HOLE = { clearance: 'Clearance hole', counterbore: 'Counterbore', countersink: 'Countersink', tapped: 'Tapped hole', insert: 'Insert hole', dbore: 'D-bore' };
const PLACE = new Set(['move', 'rotate']);
export function namer(live) {
  const byId = id => live.doc.nodes.find(n => n.id === id);
  const kind = n => { const op = n.op === 'suppressed' ? split(n).op.match(/^\((\S+)/)[1] : n.op, h = op === 'holes' && n.text.match(/\((clearance|counterbore|countersink|tapped|insert|dbore) /); return h ? HOLE[h[1]] : WORD[op] || op; };
  const tag = (id, k) => (live.doc.tags[id] || {})[k];
  const name = n => tag(n.id, 'name') || `${kind(n)} ${n.id}`;
  const up = (id, k) => { for (let n = byId(id); n; n = n.base.length && !(k === 'body' && n.op === 'mirror') ? byId(n.base[0]) : null) { const t = tag(n.id, k); if (t) return { at: n.id, value: t }; } return null; };
  const root = id => { let n = byId(id); while (n && n.base.length && n.op !== 'mirror' && (PLACE.has(n.op) || byId(n.base[0]))) n = byId(n.base[0]); return n; };
  const body = id => { const b = up(id, 'body'), p = live.doc.names.find(x => x.node === id), r = root(id); return b ? b.value : p ? p.name : r ? name(r) : `Body ${id}`; };
  return { kind, tag, name, up, root, body };
}

export function tree(wb, c) {
  const { st, live } = c, N = namer(live);
  Object.assign(wb, { nameOf: N.name, bodyName: N.body, chain: N.up, kindOfNode: N.kind });
  const FACE = { top: 'Top', bottom: 'Bottom', wall: 'Side' };
  wb.faceName = e => { const f = (live.doc.faces[e.part.node] || [])[e.id] || {}, m = (f.name || '').match(/^n(\d+)\.c\d+\.(top|bottom|wall)(?:\.(\d+))?/), q = m ? null : (f.name || '').match(/^n(\d+)\.(cav)?/), n = (m || q) && live.doc.nodes.find(x => x.id === +(m || q)[1]); return q ? `${q[2] ? 'Cavity face' : 'Face'} ${e.id + 1}${n ? ` of ${N.name(n)}` : ''}` : m ? `${f.kind === 'cylinder' ? 'Cylinder' : FACE[m[2]]}${m[3] && f.kind !== 'cylinder' ? ` ${+m[3] + 1}` : ''}${n ? ` of ${N.name(n)}` : ''}` : f.name || 'Face'; };
  wb.called = (part, name) => { const i = (live.doc.faces[part.node] || []).findIndex(f => f.name === name); return i < 0 ? name : wb.faceName({ part, id: i }); };
  wb.renaming = null;
  wb.removal = id => remove(live.doc, id);
  wb.rename = (id, text) => c.apply([text.trim() ? tagText(id, 'name', text.trim()) : `(delete-tag ${id} name)`], `rename to ${text.trim() || 'default'}`);
  wb.renameBody = (part, text) => { const r = N.root(part) || { id: part }; return c.apply([tagText(r.id, 'body', text.trim() || `Body ${part}`)], `rename body to ${text.trim()}`); };
  wb.setFinish = (parts, key) => c.apply(parts.map(id => tagText((N.root(id) || { id }).id, 'finish', key)), `appearance ${key}`);
  wb.featureMenu = id => {
    const n = live.doc.nodes.find(x => x.id === id), off = n.op === 'suppressed';
    return [
      { name: n.op === 'sketch' ? 'Edit sketch' : 'Edit feature', icon: 'sketch', run: () => wb.startEdit(id) },
      { name: 'Rename', icon: 'rename', key: 'F2', run: () => { wb.renaming = id; c.render(); } },
      ...(n.base.length || off ? [{ name: off ? 'Switch on' : 'Suppress', icon: 'off', run: () => c.apply([toggle(n)], `${off ? 'switch on' : 'suppress'} ${N.name(n)}`) }] : []),
      { name: 'Roll back to here', icon: 'history', run: () => c.roll(id === live.doc.nodes[live.doc.nodes.length - 1].id ? null : id) },
      ...(live.roll != null ? [{ name: 'Roll to the end', icon: 'history', run: () => c.roll(null) }] : []),
      { name: 'Delete', icon: 'trash', key: 'Del', run: () => c.apply(remove(live.doc, id), `delete ${N.name(n)}`) }
    ];
  };
  wb.tree = (el, d) => {
    const at = d.upto == null ? d.nodes.length : d.nodes.findIndex(n => n.id === d.upto) + 1;
    const row = (n, i) => {
      const off = n.op === 'suppressed', why = wb.why(n.id), sel = [...st.sel].some(p => p.node === n.id), bad = why || n.status !== 'ok', op = off ? split(n).op.match(/^\((\S+)/)[1] : n.op;
      const nm = wb.renaming === n.id ? `<input class="ren" value="${esc(N.name(n))}" spellcheck="false">` : `<span class="op">${esc(N.name(n))}</span>`;
      return `<div class="feat${d.parts.includes(n.id) ? ' part' : ''}${bad ? ' bad' : ''}${off ? ' off' : ''}${i >= at ? ' later' : ''}${sel ? ' sel' : ''}${wb.form && wb.form.edit === n.id ? ' open' : ''}" data-n="${n.id}" title="${esc(why || `${N.kind(n)}, node ${n.id}`)}">
        <span class="ic">${opIcon(op)}</span>${nm}
        <span class="tools">${n.op === 'sketch' || n.op === 'plane' ? `<button data-t="sk" title="${n.op === 'plane' ? 'Sketch on this plane' : 'Open in the sketcher'}">${icon('sketch')}</button>` : ''}${n.op === 'sketch' ? '' : `<button data-t="edit" title="Edit">${icon('param')}</button>`}${n.base.length || off ? `<button data-t="supp" title="${off ? 'Switch on' : 'Suppress'}">${icon('off')}</button>` : ''}<button data-t="del" title="Delete">${icon('trash')}</button></span>
        <b class="st ${off ? 'na' : bad ? 'fail' : 'ok'}">${off ? 'off' : bad ? 'fail' : 'ok'}</b></div>`;
    };
    const bar = '<div id="rollbar" title="Drag to roll the design back"><i></i></div>';
    el.innerHTML = `<h4>Features</h4>${d.nodes.map((n, i) => (i === at ? bar : '') + row(n, i)).join('')}${at === d.nodes.length ? bar : ''}${d.nodes.length ? '' : '<div class="none">Start with a sketch or a primitive body</div>'}`;
    const q = s => el.querySelectorAll(s), nodeOf = id => live.doc.nodes.find(n => n.id === id);
    q('.feat').forEach(r => {
      const n = nodeOf(+r.dataset.n);
      r.onclick = e => {
        const b = e.target.closest('button'), t = b && b.dataset.t;
        if (e.target.tagName === 'INPUT' || c.blocked()) return;
        if (t === 'sk') return wb.sk.open(n.op === 'plane' ? { node: n.id } : { node: n.id, edit: n.id });
        if (t === 'edit') return wb.form && wb.form.edit === n.id ? wb.stop() : wb.startEdit(n.id);
        if (t === 'supp') return c.apply([toggle(n)], `${n.op === 'suppressed' ? 'switch on' : 'suppress'} ${N.name(n)}`);
        if (t === 'del') return c.apply(remove(live.doc, n.id), `delete ${N.name(n)}`);
        wb.focus = n.id;
        const p = st.parts.find(x => x.node === wb.heir(n.id));
        if (p) { c.select(p, false); wb.touch(n.id, p); }
        q('.feat').forEach(x => x.classList.toggle('focus', x === r));
      };
      r.ondblclick = e => { if (e.target.closest('button,input')) return; wb.startEdit(n.id); };
      r.oncontextmenu = e => { e.preventDefault(); e.stopPropagation(); if (!c.blocked()) c.menu(e.clientX, e.clientY, wb.featureMenu(n.id)); };
      const i = r.querySelector('.ren');
      if (i) { i.focus(); i.select(); let done = false; const end = ok => { if (done) return; done = true; wb.renaming = null; if (ok && i.value.trim() !== N.name(n)) wb.rename(n.id, i.value); else c.render(); }; i.onkeydown = e => { e.stopPropagation(); if (e.key === 'Enter') end(true); if (e.key === 'Escape') end(false); }; i.onblur = () => end(true); }
    });
    const B = el.querySelector('#rollbar');
    if (B) B.onpointerdown = e => {
      e.preventDefault(); if (c.blocked()) return;
      const rows = [...q('.feat')];
      let to = at;
      B.classList.add('drag');
      const mv = v => { to = Math.max(1, rows.filter(r => { const b = r.getBoundingClientRect(); return b.top + b.height / 2 < v.clientY; }).length); el.insertBefore(B, rows[to] || null); rows.forEach((r, i) => r.classList.toggle('later', i >= to)); };
      const upr = () => { removeEventListener('pointermove', mv); removeEventListener('pointerup', upr); B.classList.remove('drag'); if (to !== at) c.roll(to >= rows.length ? null : +rows[to - 1].dataset.n); };
      addEventListener('pointermove', mv); addEventListener('pointerup', upr);
    };
  };
  wb.touch = (id, p) => { const pre = `n${id}.`, fs = live.doc.faces[p.node] || []; wb.lit = { part: p, ids: fs.map((f, i) => f.name.startsWith(pre) ? i : -1).filter(i => i >= 0).slice(0, 8) }; c.applyLook(); };
}
