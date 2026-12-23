import { FORMS, familyOf, kindOf, fieldsOf, autoFields, putFields, fill, slots, split, nodeText, insertMany, across, halved, doubled } from './features.js';
import { toKernel, toText, evalKernel, unit, scale, showLen } from './units.js';
import { icon, opIcon } from './icons.js';
import { esc, post } from './api.js';

const WORDS = {
  'path-too-close-to-itself': 'The path passes too close to itself for that section',
  'outline-is-open': 'That sketch is an open path, not a closed outline',
  'sketch-has-no-path': 'That sketch holds no path to follow',
  'sweep-needs-one-path': 'The path sketch must hold exactly one path',
  'sweep-needs-one-outline': 'The section must be one closed outline; it may have holes',
  'profile-reaches-path-turn-axis': 'The section is wider than the tightest bend of the path allows',
  'loft-outlines-differ': 'The two outlines have different numbers of edges',
  'loft-needs-one-outline': 'Each sketch must hold one closed outline without holes',
  'skin-self-intersection-uncertain': 'The surface between the sketches would fold or touch itself',
  'mirrored-thread-is-left-handed': 'A mirrored thread would be left-handed. Mirror the body first, then cut its threads',
  'blend-wider-than-face': 'The face next to this edge is too narrow for that size',
  'curves-cross-or-touch': 'The outline touches or crosses an edge of the face',
  'pattern-copies-overlap': 'The copies overlap. Use a larger step',
  'depth-reaches-opposite-face': 'That depth reaches the far side. Use through instead',
  'nonpositive-amount': 'The size must be more than zero',
  'features-need-an-extruded-body': 'This works only on a body with straight extruded sides',
  'feature-sealed-cavity': 'The cut would leave a closed void inside the part',
  'std-no-record': 'The standard has no entry for that size',
  'keyway-outside-face': 'The keyway does not fit on that face',
  'groove-outside-face': 'The groove does not fit on that face',
  'non-manifold-result': 'The result would touch itself at a single point',
  'thread-diameter-above-major': 'The shaft is too thick for that thread',
  'xthread-diameter-above-major': 'The shaft is too thick for that thread',
  'xthread-diameter-below-minor': 'The shaft is too thin for that thread',
  'xthread-needs-a-plain-cylinder': 'A thread needs a plain cylinder between two flat ends',
  'nonpositive-radius': 'A radius must be more than zero',
  'nonfinite-coordinate': 'One of the sizes is not a usable number',
  'zero-length-segment': 'Two points of the outline are in the same place',
  'repeated-point': 'Two points of the outline are in the same place',
  'loop-encloses-no-area': 'The outline encloses no area',
  'adjacent-segments-overlap': 'Two lines of the outline lie on each other',
  'segment-crossing': 'The outline crosses itself',
  'regions-overlap': 'Two outlines overlap',
  'hole-outside-outer': 'A cut-out lies outside its outline',
  'holes-nested': 'One cut-out lies inside another',
  'footprint-outside-face': 'It does not fit inside that face',
  'footprint-contains-or-meets-existing-feature': 'It runs into a feature that is already there',
  'feature-on-compound': 'The body is in several pieces, so this cannot be placed on it',
  'feature-on-empty-compound': 'There is no body left to work on',
  'no-such-face': 'The face it was built on is gone',
  'face-not-found': 'The face it was built on is gone',
  'faces-share-no-edge': 'The edge it was built on is gone',
  'input-node-missing-or-failed': 'It is built on a feature that no longer works',
  'input-node-missing': 'It is built on a feature that no longer exists',
  'fillet-consumes-face': 'That radius uses up a whole face',
  'chamfer-consumes-face': 'That chamfer uses up a whole face',
  'fillet-edge-not-admitted': 'This kind of edge cannot be rounded yet',
  'rim-needs-a-flat-face': 'Smooth edges can be followed only around a flat face',
  'rim-wall-not-straight': 'The wall beside this rim is too strongly curved to blend',
  'rim-taller-than-wall': 'The wall beside this rim is too short for that size',
  'rim-meets-another-edge': 'That size runs into another edge of the face',
  'rim-ends-against-wall': 'The rim runs into a neighbouring wall at a slant',
  'rim-corner-too-tight': 'A corner of this rim is too tight for that size',
  'edge-not-convex': 'A chamfer cannot fill an inside edge. Use a fillet',
  'fillet-base-not-admitted': 'This body cannot be rounded yet',
  'chamfer-base-not-admitted': 'This body cannot be chamfered yet',
  'fillet-circle-variable-not-supported': 'A changing radius works only on straight edges',
  'continuity-not-met': 'The smooth join asked for cannot be reached here',
  'shell-consumes-solid': 'The wall is too thick here. It uses up a face, a rounding or the whole body',
  'shell-surface-not-supported': 'A free-form face cannot be hollowed yet',
  'shell-smooth-neighbour-left-behind': 'Also choose the faces that run smoothly into this one',
  'draft-surface-not-supported': 'A free-form face cannot be leaned yet',
  'draft-smooth-neighbour-left-behind': 'Also choose the faces that run smoothly into this one',
  'draft-face-not-a-straight-wall': 'Choose walls that stand up from the neutral face',
  'offset-surface-not-supported': 'A free-form face cannot be offset yet',
  'shell-base-not-admitted': 'This body cannot be hollowed yet',
  'draft-consumes-face': 'That angle uses up a whole face',
  'draft-base-not-admitted': 'This body cannot take a draft yet',
  'draft-identity': 'A draft of zero changes nothing',
  'offset-base-not-admitted': 'This body cannot be offset yet',
  'offset-self-intersection': 'That distance uses up a face, a rounding or a hole',
  'offset-identity': 'An offset of zero changes nothing',
  'pattern-count-not-admitted': 'Ask for two or more copies',
  'pattern-angle-not-certified': 'That angle cannot be used for a pattern',
  'pattern-identity': 'The copies land on each other',
  'revolve-angle-out-of-range': 'The angle must be more than 0° and at most 360°',
  'profile-crosses-revolve-axis': 'The outline crosses the axis it turns about',
  'hole-touches-revolve-axis': 'A cut-out touches the axis it turns about',
  'axis-pinch': 'The outline touches the axis at a single point',
  'consecutive-axis-segments': 'Two lines lie on the axis in a row',
  'loft-topology-mismatch': 'Both outlines need the same number of sides',
  'loft-not-certified': 'The kernel could not prove that shape',
  'loft-self-intersection': 'The shape runs into itself',
  'twist-not-admitted': 'That twist is too strong',
  'path-not-tangent-continuous': 'The path has a sharp corner',
  'sweep-needs-one-loop': 'Use a single outline without cut-outs',
  'bend-radius-too-tight': 'The bend is too tight for this thickness',
  'bend-edge-not-admitted': 'Select a straight outer edge of the sheet',
  'plan-overlap': 'The flat pattern would overlap itself',
  'thread-model-needs-a-through-hole': 'A modelled thread needs a hole that goes right through',
  'plane-points-collinear': 'Those three points lie on one line',
  'loft-face-not-planar': 'The end faces must be flat',
  'sketch-has-no-volume': 'A sketch has no volume. Extrude or revolve it',
  'datum-plane-has-no-volume': 'A plane has no volume',
  'datum-plane-not-a-solid': 'A plane is not a body',
  'unknown-parameter': 'A size uses a parameter that does not exist',
  'duplicate-node-or-parameter-id': 'That name is already used',
  'topology-not-certified-over-zone': 'The shape changes within the tolerance range',
  'feature-moves-over-zone': 'A feature leaves its face within the tolerance range',
  'feature-meets-zoned-geometry': 'Features meet each other within the tolerance range',
  'dimension-not-certified-positive-over-zone': 'A size reaches zero within the tolerance range',
  'zone-not-ordered': 'The lower limit must be below the upper one',
  'clearance-not-certified': 'The kernel could not prove the gap',
  'numerical-uncertainty': 'The kernel could not decide this safely',
  'orientation-uncertain': 'The kernel could not decide this safely',
  'node-budget-exceeded': 'This is too large to work out in one step',
  'tess-budget-exceeded': 'The picture of this body needs too many triangles',
  'import-format-unknown': 'That file type cannot be read',
  'surface-not-representable': 'That surface cannot be built exactly',
  'degenerate-feature': 'One of the sizes collapses to nothing',
  'gear-module-not-positive': 'The tooth size must be more than zero',
  'arc-start-off-circle': 'An arc does not start on its circle',
  'arc-end-off-circle': 'An arc does not end on its circle',
  'request-cancelled': 'The request was cancelled'
};
const HINTS = {
  'profile-reaches-path-turn-axis': 'Make the section smaller or the bends wider',
  'path-too-close-to-itself': 'Make the section smaller or move the path apart',
  'path-not-tangent-continuous': 'Round every corner of the path',
  'loft-outlines-differ': 'Give both outlines the same number of edges'
};
const human = t => /[()<>=]|\b(node|intent|apply|MCP)\b|\w-\w+-\w/.test(t) ? '' : t && t[0].toUpperCase() + t.slice(1);
export function plainWhy(line) {
  const m = String(line).match(/why: (.*?)(?: \| fix: (.*))?$/), why = m ? m[1].trim() : String(line), fix = m && m[2] ? m[2].trim() : '';
  const g = why.match(/but measured material=(\S+) faces_created=(\d+) faces_modified=(\d+) solids=(\d+)/);
  if (g) return g[4] === '0' ? { text: 'That would remove the whole body', fix: '' } : +g[4] > 1 ? { text: `That would split the body into ${g[4]} pieces`, fix: '' } : g[1] === 'same' ? { text: 'That would change nothing', fix: 'Move or resize it so it meets the body' } : { text: `That does not do what the feature says: it ${{ remove: 'takes material away', add: 'adds material', create: 'makes a new body' }[g[1]] || 'does something else'}`, fix: '' };
  const code = Object.keys(WORDS).filter(k => why.includes(k)).sort((a, b) => b.length - a.length)[0], at = fix.match(/use at most ([0-9.eE+-]+)/);
  return { text: code ? WORDS[code] : /^[a-z0-9]+(-[a-z0-9]+)+$/.test(why) ? why[0].toUpperCase() + why.slice(1).replace(/-/g, ' ') : why, detail: code ? why : '', fix: at ? `Use at most ${showLen(Math.floor(+at[1] * 1e4) / 1e4, 4)}` : HINTS[code] || human(fix), most: at ? Math.floor(+at[1] * 1e4) / 1e4 : null };
}
const same = t => FORMS.find(f => f.name === t);

export function dialogs(wb, c) {
  const { st, live } = c, box = () => document.getElementById('dlg');
  const params = () => live.doc.params.map(p => p.name);
  const nodeOf = id => live.doc.nodes.find(n => n.id === id);
  const faceOf = e => (live.doc.faces[e.part.node] || [])[e.id] || {};
  const partNode = () => { const e = wb.ents[0], s = [...st.sel][0]; return e ? e.part.node : s ? s.node : live.doc.parts[live.doc.parts.length - 1]; };
  const drawn = () => live.doc.nodes.filter(n => n.op === 'sketch'), traced = n => n.text.includes('(trace ');
  const sketches = (path = false) => drawn().filter(n => path || !traced(n)).map(n => n.id);
  const rail = () => (drawn().filter(traced).slice(-1)[0] || drawn().slice(-1)[0] || {}).id;
  const enough = f => f.path ? drawn().length > (f.two ? 1 : 0) && (!f.two || sketches().some(n => n !== rail())) : sketches().length > (f.two ? 1 : 0);
  const ROLE = {
    face: { mode: 'face', fits: e => e.kind === 'face' && !!faceOf(e).frame, ask: 'a flat face' },
    cyl: { mode: 'face', fits: e => e.kind === 'face' && faceOf(e).kind === 'cylinder', ask: 'a cylindrical face' },
    edge: { mode: 'edge', fits: e => e.kind === 'edge', ask: 'one or more edges' },
    mirror: { mode: 'face', fits: e => e.kind === 'face' && !!faceOf(e).frame, ask: 'a flat face', free: true },
    part: { mode: 'part' }, parts: { mode: 'part' }, sketch: { mode: 'part' }, body: { mode: null }
  };
  const planeOf = e => `(face ${e.part.node} ${faceOf(e).name})`;
  const num = v => { const x = evalKernel(v, live.doc.params); return Number.isFinite(x) ? x : null; };
  wb.form = null;
  let timer = null, turn = 0;

  wb.many = async (steps, label, more) => {
    const p = insertMany(live.doc, steps, live.roll ?? null), was = live.doc.upto ?? null;
    if (live.roll != null) live.roll = p.ids[p.ids.length - 1];
    const r = await c.apply([...p.edits, ...(more ? more(p.ids) : [])], label);
    if (!r.ok && live.roll !== was) await c.roll(was);
    return { ...r, ids: p.ids, id: p.ids[p.ids.length - 1] };
  };
  wb.editsOf = steps => insertMany(live.doc, steps, live.roll ?? null).edits;
  wb.startNamed = n => wb.start(same(n));
  const hitXY = () => {
    const e = wb.ents[0], f = e && e.kind === 'face' && faceOf(e).frame;
    if (!f || !wb.at) return {};
    const w = wb.at.map((x, k) => x - f.o[k]), d = a => toText(String(+(w[0] * a[0] + w[1] * a[1] + w[2] * a[2]).toFixed(1)));
    return { X: d(f.x), Y: d(f.y) };
  };
  wb.usable = f => {
    const e = wb.ents[0], R = ROLE[f.on], n = live.doc.parts.length;
    return f.on === 'body' || (f.on === 'sketch' ? enough(f) && (f.mat === 'create' || n > 0) : f.on === 'parts' ? n > 1 : f.on === 'part' || f.on === 'mirror' ? n > 0 : !!e && R.fits(e));
  };
  wb.possible = f => f.on === 'body' || (f.on === 'sketch' ? enough(f) && (f.mat === 'create' || live.doc.parts.length > 0) : live.doc.parts.length > (f.on === 'parts' ? 1 : 0));

  const defaults = f => Object.fromEntries(slots(f.tpl).map(([k, d]) => [k, kindOf(f, k) === 'length' && /^-?[\d.]+$/.test(d) && scale() !== 1 ? String(+(+d / scale()).toPrecision(2)) : d]));
  wb.start = (f, over = {}) => {
    if (c.blocked()) return;
    if (wb.tool) wb.tool.close();
    if (wb.form) wb.stop(true);
    const R = ROLE[f.on], base = partNode(), xy = f.on === 'face' ? hitXY() : {}, was = st.selMode, vals = defaults(f);
    for (const k of ['X', 'Y']) if (k in vals && xy[k] !== undefined && f.on === 'face') vals[k] = xy[k];
    wb.form = { f, was, base, other: live.doc.parts.find(p => p !== base), sketch: f.path ? rail() : f.two ? sketches().slice(-2)[0] : sketches().slice(-1)[0], sketch2: sketches().filter(n => !f.path || n !== rail()).slice(-1)[0], vals: { ...vals, ...over }, msg: '', state: '' };
    if (R.fits && !(wb.ents.length && wb.ents.every(R.fits))) wb.set([]);
    if (f.on === 'mirror') wb.form.vals['@plane'] = wb.ents[0] ? planeOf(wb.ents[0]) : 'yz';
    if (R.mode && st.selMode !== R.mode) { const keep = wb.ents; c.mode(R.mode); if (keep.length && R.fits) wb.set(keep); }
    wb.dialog(); changed();
  };
  wb.startEdit = id => {
    const n = nodeOf(id);
    if (!n || c.blocked()) return;
    if (n.op === 'sketch') return wb.sk.open({ node: id, edit: id });
    if (wb.tool) wb.tool.close();
    if (wb.form) wb.stop(true);
    const s = split(n), g = fieldsOf(s.op);
    wb.form = { edit: id, node: n, s, f: g ? g.form : null, was: st.selMode, raw: null, msg: '', state: '' };
    if (g) { wb.form.vals = Object.fromEntries(g.vals.map(([k, v]) => [k, k[0] === '@' || kindOf(g.form, k) === 'pick' || (g.form.word && g.form.word[k] || []).includes(v) ? v : toText(across(k) ? doubled(v) : v, kindOf(g.form, k) === 'length' ? 1 : 0)])); wb.form.was0 = { ...wb.form.vals }; }
    else wb.form.auto = autoFields(s.op).map(a => ({ ...a, text: a.kind === 'pick' ? a.value : toText(across(a.label) ? doubled(a.value) : a.value, a.kind === 'length' ? 1 : 0) }));
    wb.dialog();
  };
  wb.stop = quiet => {
    const m = wb.form;
    clearTimeout(timer); turn++;
    wb.form = null; c.preview(null);
    if (m && st.selMode !== m.was && !quiet) c.mode(m.was);
    if (wb.formed) wb.formed();
    wb.dialog();
    if (!quiet) c.render();
  };

  function value(f, k, t) {
    const kind = f ? kindOf(f, k) : k.kind, text = String(t ?? '').trim();
    if (f && f.word && (f.word[k] || []).includes(text)) return text;
    if (kind === 'pick') return text;
    try {
      const v = toKernel(text, params(), kind === 'length' ? 1 : 0);
      if (kind === 'count') { const x = num(v); if (!(Number.isInteger(x) && x > 0)) throw new Error('enter a whole number'); return String(x); }
      return across(f ? k : k.label) ? halved(v) : v;
    } catch (e) { throw Object.assign(e, { field: f ? k : k.label }); }
  }
  const kernelVals = m => Object.fromEntries(Object.entries(m.vals).map(([k, v]) => [k, k[0] === '@' ? v : value(m.f, k, v)]));
  const refs = m => {
    const f = m.f, R = ROLE[f.on], es = wb.ents;
    if (R.fits && !R.free && (!es.length || !es.every(R.fits))) throw Object.assign(new Error(`Select ${R.ask}`), { ask: true });
    const face = planeOf;
    if (f.tpl.includes('{@neutral}')) { if (es.length < 2) throw Object.assign(new Error('Select the face that stays put, then the faces to tilt'), { ask: true }); return { '@neutral': face(es[0]), '@faces': es.slice(1).flatMap(wb.pieces).map(face).join(' ') }; }
    if (f.on === 'parts' && m.base === m.other) throw Object.assign(new Error('Select two different bodies'), { ask: true });
    if (f.two && m.sketch === m.sketch2) throw Object.assign(new Error('Select two different sketches'), { ask: true });
    return { '@face': es[0] && es[0].kind === 'face' ? face(es[0]) : '', '@faces': es.filter(e => e.kind === 'face').flatMap(wb.pieces).map(face).join(' '), '@sketch': m.sketch, '@sketch2': m.sketch2, '@other': m.other };
  };
  const chains = f => f && f.on === 'edge' && f.name !== 'Variable fillet';
  const runs = m => chains(m.f) ? wb.rims(wb.ents) : wb.ents.map(e => ({ es: [e], e }));
  function plan(m) {
    if (m.edit != null) {
      let op;
      if (m.raw != null) op = m.raw.trim();
      else if (m.f) op = fill(m.f.tpl, kernelVals(m));
      else op = putFields(m.s.op, m.auto.map(a => ({ ...a, value: value(null, a, a.text) })));
      return { op, edits: [m.s.off ? nodeText(m.edit, `(suppressed ${m.node.base[0]} ${op} ${m.s.intent})`, '(intent same any any any any)') : nodeText(m.edit, op, m.s.intent)], label: `edit ${wb.nameOf(m.node)}` };
    }
    const f = m.f, r = refs(m), v = kernelVals(m), base0 = ['face', 'cyl', 'edge'].includes(f.on) ? wb.ents[0].part.node : m.base;
    if (f.on === 'mirror') { const steps = [{ make: () => fill(f.tpl, { ...v, '@base': m.base }), mat: 'same', base: null }, ...(f.joined ? [{ make: ids => `(union ${m.base} ${ids[0]})`, mat: 'add', base: m.base }] : [])]; return { steps, base: m.base, edits: insertMany(live.doc, steps, live.roll ?? null).edits, label: f.name }; }
    const own = f.tpl.includes('{@base}') && f.mat !== 'create' && f.name !== 'Offset plane';
    const steps = f.on === 'edge'
      ? runs(m).map((r, i) => { const base = ids => i ? ids[i - 1] : base0; return { make: ids => fill(f.tpl, { ...v, '@base': base(ids), '@edge': wb.edgeRef(r, base(ids)) }), mat: wb.inside(r) ? 'add' : f.mat, base }; })
      : [{ make: () => fill(f.tpl, { ...v, ...r, '@base': base0 }), mat: f.mat, base: own ? base0 : null }];
    return { steps, base: base0, edits: insertMany(live.doc, steps, live.roll ?? null).edits, label: f.name + (f.on === 'edge' && steps.length > 1 ? ` on ${steps.length} edges` : '') };
  }
  const showing = () => localStorage.getItem('bc.preview') !== 'off';
  function changed() {
    const m = wb.form;
    if (!m) return;
    clearTimeout(timer);
    const id = ++turn;
    if (wb.formed) wb.formed();
    m.bad = null;
    let p;
    try { p = plan(m); } catch (e) { m.bad = e.field || null; m.msg = e.message; m.state = e.ask ? 'ask' : 'bad'; m.why = null; c.preview(null); return note(); }
    const quiet = m.edit != null && p.edits[0] === m.node.text;
    if (quiet || !showing()) { m.msg = ''; m.state = 'ok'; m.why = null; c.preview(null); return note(); }
    m.state = 'wait'; m.msg = 'Previewing'; m.why = null; note();
    timer = setTimeout(async () => {
      let r;
      try { r = await post('/api/preview', { edits: p.edits, upto: live.roll != null ? live.doc.nodes.length ? Math.max(...p.edits.map(e => +(e.match(/^\(node (\d+)/) || [])[1] || 0)) : null : null }); } catch (e) { r = { ok: false, why: [String(e)] }; }
      if (id !== turn || wb.form !== m || r.stale) return;
      m.ms = r.ms;
      if (!r.ok) { m.state = 'bad'; m.why = plainWhy(r.why[0]); m.msg = m.why.text; c.preview(null); return note(); }
      await c.preview(r.parts);
      if (id !== turn || wb.form !== m) return;
      const v = r.parts.filter(q => live.doc.keys[q.node] !== q.key && q.volume), mid = x => (x[0] + x[1]) / 2, a = v.reduce((s, q) => s + mid(q.volume), 0), b = live.doc.parts.filter(k => !r.parts.some(q => q.node === k && q.key === live.doc.keys[k])).reduce((s, k) => { const n = nodeOf(k); return s + (n && n.volume ? mid(n.volume) : 0); }, 0);
      m.state = 'ok'; m.msg = v.length ? `Volume ${a >= b && b ? '+' : ''}${((a - b) / scale() ** 3).toLocaleString(undefined, { maximumFractionDigits: unit.len === 'in' ? 4 : 1 })} ${unit.len}³` : 'Ready';
      note();
    }, 90);
  }
  function note() {
    const m = wb.form, el = box().querySelector('.fnote');
    if (!m || !el) return;
    el.className = `fnote ${m.state}`;
    el.innerHTML = `<span>${esc(m.msg)}${m.state === 'wait' ? '…' : ''}</span>${m.why && m.why.fix ? `<i>${esc(m.why.fix)}</i>` : ''}${m.why && m.why.detail ? `<small>${esc(m.why.detail)}</small>` : ''}${m.why && m.why.most && m.f && slots(m.f.tpl).length ? '<button data-do="most">Use it</button>' : ''}`;
    const b = el.querySelector('[data-do=most]');
    if (b) b.onclick = () => { const k = slots(m.f.tpl).slice(-1)[0][0]; m.vals[k] = toText(String(m.why.most)); wb.dialog(); changed(); };
    box().querySelectorAll('[data-f]').forEach(i => i.classList.toggle('bad', m.bad === i.dataset.f));
    const ok = box().querySelector('[data-do=ok]');
    if (ok) ok.disabled = m.state === 'ask' || (m.state === 'bad' && !m.why);
  }
  wb.recheck = changed;
  wb.commit = async () => {
    const m = wb.form;
    if (!m || c.blocked()) return null;
    let p;
    try { p = plan(m); } catch (e) { m.bad = e.field || null; m.msg = e.message; m.state = e.ask ? 'ask' : 'bad'; note(); return null; }
    clearTimeout(timer); turn++;
    if (m.edit != null && p.edits[0] === m.node.text) { wb.stop(); return { ok: true }; }
    c.preview(null);
    const r = m.edit != null ? await c.apply(p.edits, p.label) : await wb.many(p.steps, p.label);
    if (r.ok) { wb.stop(); return r; }
    m.why = plainWhy((r.why || [r.out])[0]); m.msg = m.why.text; m.state = 'bad';
    wb.dialog();
    return r;
  };
  wb.pickFor = (x, add) => {
    const m = wb.form;
    if (!m || m.edit != null) return false;
    const f = m.f, R = ROLE[f.on];
    if (!R.fits) return false;
    if (!R.fits(x)) { m.state = 'ask'; m.msg = `That is not ${R.ask.replace('one or more edges', 'an edge')}. Select ${R.ask}`; m.why = null; note(); return true; }
    const eq = o => o.id === x.id, many = f.on === 'edge' || f.many, mine = wb.ents.filter(o => o.part === x.part);
    const run = chains(f) ? mine.filter(o => wb.rim(o).es.some(q => q.id === x.id)) : mine.filter(eq);
    wb.set(many ? run.length ? mine.filter(o => !run.includes(o)) : [...mine, x] : [x]);
    if (f.on === 'mirror') m.vals['@plane'] = planeOf(x);
    if (f.on === 'face' && 'X' in m.vals && !m.typed) Object.assign(m.vals, hitXY());
    wb.dialog(); changed();
    return true;
  };
  wb.pickPart = p => {
    const m = wb.form;
    if (!m || m.edit != null || !['part', 'parts', 'sketch'].includes(m.f.on) || !p) return false;
    if (m.f.on === 'parts' && m.slot === 'other') { m.other = p.node; m.slot = 'base'; } else { m.base = p.node; m.slot = 'other'; if (m.other === m.base) m.other = live.doc.parts.find(k => k !== m.base); }
    c.mark([m.base, m.f.on === 'parts' ? m.other : null]);
    wb.dialog(); changed();
    return true;
  };

  const opt = (o, v) => { const [k, t] = Array.isArray(o) ? o : [o, o]; return `<option value="${esc(k)}"${String(k) === String(v) ? ' selected' : ''}>${esc(t)}</option>`; };
  const fieldHtml = (m, k) => {
    const f = m.f, v = m.vals[k], kind = kindOf(f, k), w = f.word && f.word[k];
    if (kind === 'pick') return `<label class="prm"><span>${esc(k)}</span><select data-f="${esc(k)}">${f.pick[k].map(o => opt(o, v)).join('')}</select></label>`;
    const thru = w && w.includes(v);
    return `<label class="prm"><span>${esc(k)}</span><input data-f="${esc(k)}" value="${esc(thru ? '' : v)}" placeholder="${thru ? 'through all' : ''}" spellcheck="false" autocomplete="off"><em>${kind === 'length' ? unit.len : kind === 'angle' ? '°' : ''}</em></label>${w ? `<label class="chk"><input type="checkbox" data-w="${esc(k)}"${thru ? ' checked' : ''}>Through all</label>` : ''}`;
  };
  const edgeChip = (m, e, d) => { const n = chains(m.f) ? wb.rim(e).es.length : 1; return n > 1 ? `Rim · ${n} edges` : `Edge ${e.id + 1}${d.len ? ` · ${showLen(d.len, 2)}` : ''}`; };
  const slotHtml = m => {
    const f = m.f, parts = live.doc.parts, bodies = (k, label) => `<label class="prm"><span>${label}</span><select data-s="${k}">${parts.map(p => opt([p, wb.bodyName(p)], m[k])).join('')}</select></label>`;
    let h = '';
    if (ROLE[f.on].fits && !ROLE[f.on].free) {
      const lab = f.on === 'edge' ? ['Edges', 'edge'] : f.tpl.includes('{@neutral}') ? ['Faces', 'face'] : f.many ? ['Open faces', 'face'] : ['Face', 'face'];
      const chips = wb.ents.map((e, i) => { const d = wb.describe(e); return `<button class="chip" data-un="${i}" title="Remove ${esc(d.name || `${d.a} | ${d.b}`)}">${f.tpl.includes('{@neutral}') ? i ? 'tilt ' : 'fixed ' : ''}${esc(e.kind === 'edge' ? edgeChip(m, e, d) : wb.faceName(e))}<b>×</b></button>`; }).join('');
      h += `<div class="slot${wb.ents.length ? '' : ' empty'}"><span>${lab[0]}</span><div>${chips || `<i>Select ${esc(ROLE[f.on].ask)}</i>`}</div></div>${chains(f) ? `<label class="chk" title="Take every edge that runs on smoothly from the one you pick"><input type="checkbox" data-do="chain"${localStorage.getItem('bc.chain') === 'off' ? '' : ' checked'}>Follow smooth edges</label>` : ''}`;
    }
    for (const [k, label] of [['sketch', (f.ends || [f.two ? 'From' : 'Sketch'])[0]], ['sketch2', (f.ends || [])[1] || 'To']]) if (f.tpl.includes(`{@${k}}`)) h += `<label class="prm"><span>${label}</span><select data-s="${k}">${sketches(f.path && k === 'sketch').map(n => opt([n, wb.nameOf(nodeOf(n))], m[k])).join('')}</select></label>`;
    if (f.path && f.two) h += '<p class="fhint">The section\'s origin rides on the path; its vertical axis follows the normal of the path sketch</p>';
    if (['part', 'parts', 'mirror'].includes(f.on) || (f.on === 'sketch' && f.tpl.includes('{@base}'))) h += bodies('base', f.on === 'parts' ? 'Target body' : 'Body');
    if (f.on === 'parts') h += bodies('other', 'Tool body');
    return h;
  };
  const planeHtml = m => {
    const at = m.vals['@plane'], [, n, nm] = at.match(/^\(face (\d+) (\S+)\)$/) || [], p = nm && st.parts.find(q => q.node === +n), i = p ? (live.doc.faces[+n] || []).findIndex(q => q.name === nm) : -1;
    const from = [['yz', 'YZ plane, left to right'], ['xz', 'XZ plane, front to back'], ['xy', 'XY plane, top to bottom'], ...live.doc.nodes.filter(q => q.op === 'plane').map(q => [`(plane ${q.id})`, wb.nameOf(q)]), ...(nm ? [[at, i >= 0 ? wb.faceName({ kind: 'face', part: p, id: i }) : nm]] : [])];
    return `<label class="prm"><span>Mirror about</span><select data-plane>${from.map(o => opt(o, at)).join('')}</select></label>${m.edit == null ? '<p class="fhint">Or click a flat face</p>' : ''}`;
  };
  wb.dialog = () => {
    const m = wb.form, el = box();
    document.body.classList.toggle('dialog', !!m || !!wb.tool);
    if (wb.tool) return;
    if (!m) { el.hidden = true; el.innerHTML = ''; return; }
    el.hidden = false;
    const f = m.f, fam = f ? familyOf(f) : [], at = document.activeElement && el.contains(document.activeElement) ? document.activeElement.dataset.f : null;
    const title = m.edit != null ? wb.nameOf(m.node) : f.family || f.name;
    el.innerHTML = `<div class="fform" id="${m.edit != null ? 'fedit' : 'fform'}"><header>${m.edit != null ? opIcon(m.s.op.match(/^\((\S+)/)[1]) : icon(f.icon)}<h3>${esc(title)}</h3><button class="x" data-do="no" title="Cancel (Esc)">${icon('close')}</button></header>
      ${m.edit == null && fam.length > 1 ? `<div class="seg kinds">${fam.map(x => `<button data-v="${esc(x.name)}" class="${x === f ? 'on' : ''}"${wb.possible(x) ? '' : ' disabled'}>${esc(x.as)}</button>`).join('')}</div>` : ''}
      ${m.edit == null ? slotHtml(m) : ''}
      ${f && f.on === 'mirror' ? planeHtml(m) : ''}
      ${f ? slots(f.tpl).map(([k]) => fieldHtml(m, k)).join('') : (m.auto || []).map((a, i) => a.kind === 'pick' ? `<label class="prm"><span>${esc(a.label)}</span><select data-a="${i}">${a.of.map(o => opt(o, a.text)).join('')}</select></label>` : `<label class="prm"><span>${esc(a.label)}</span><input data-a="${i}" data-f="${esc(a.label)}" value="${esc(a.text)}" spellcheck="false"><em>${a.kind === 'length' ? unit.len : ''}</em></label>`).join('')}
      ${m.edit != null ? `<details${m.raw != null || (!f && !(m.auto || []).length) ? ' open' : ''}><summary>Kernel form</summary><textarea spellcheck="false" rows="${Math.min(8, 2 + Math.ceil(m.s.op.length / 38))}">${esc(m.raw ?? m.s.op)}</textarea></details>` : ''}
      <div class="fnote ${m.state}"></div>
      <div class="acts"><button data-do="ok" class="go">OK</button><button data-do="no">Cancel</button><label class="chk pvw" title="Show the kernel's result while you edit"><input type="checkbox" data-do="pv"${showing() ? ' checked' : ''}>Preview</label></div></div>`;
    const q = s => el.querySelectorAll(s);
    q('[data-v]').forEach(b => { b.onclick = () => { const to = same(b.dataset.v), had = m.vals; m.f = to; m.vals = { ...defaults(to), ...(had['@plane'] ? { '@plane': had['@plane'] } : {}) }; for (const k in m.vals) if (had[k] !== undefined && (kindOf(to, k) !== 'pick' || to.pick[k].some(o => (Array.isArray(o) ? o[0] : o) === had[k])) && !(had[k] === 'through' && !(to.word && to.word[k]))) m.vals[k] = had[k]; const R = ROLE[to.on]; if (R.mode && st.selMode !== R.mode) c.mode(R.mode); if (R.fits && !wb.ents.every(R.fits)) wb.set([]); wb.dialog(); changed(); }; });
    q('input[data-f]:not([data-a]),select[data-f]').forEach(i => { i.oninput = () => { m.vals[i.dataset.f] = i.value.trim(); if (/^[XY]$/.test(i.dataset.f)) m.typed = true; const w = el.querySelector(`[data-w="${CSS.escape(i.dataset.f)}"]`); if (w) w.checked = false; sync(); changed(); }; });
    q('[data-w]').forEach(i => { i.onchange = () => { const k = i.dataset.w; m.vals[k] = i.checked ? 'through' : toText('5'); wb.dialog(); sync(); changed(); }; });
    q('[data-a]').forEach(i => { i.oninput = () => { m.auto[+i.dataset.a].text = i.value.trim(); sync(); changed(); }; });
    q('[data-s]').forEach(i => { i.onchange = () => { m[i.dataset.s] = +i.value; c.mark([m.base, m.f.on === 'parts' ? m.other : null]); changed(); }; });
    q('[data-un]').forEach(b => { b.onclick = () => { wb.set(wb.ents.filter((_, i) => i !== +b.dataset.un)); wb.dialog(); changed(); }; });
    q('[data-plane]').forEach(i => { i.onchange = () => { m.vals['@plane'] = i.value; if (m.edit == null) wb.set([]); sync(); changed(); }; });
    const ta = el.querySelector('textarea');
    const sync = () => { if (!ta) return; m.raw = null; try { ta.value = plan(m).op; } catch {} };
    if (ta) ta.oninput = () => { m.raw = ta.value; changed(); };
    q('[data-do=ok]').forEach(b => { b.onclick = wb.commit; });
    q('[data-do=no]').forEach(b => { b.onclick = () => wb.stop(); });
    q('[data-do=chain]').forEach(b => { b.onchange = () => { localStorage.setItem('bc.chain', b.checked ? 'on' : 'off'); wb.dialog(); changed(); c.dirty(); }; });
    q('[data-do=pv]').forEach(b => { b.onchange = () => { localStorage.setItem('bc.preview', b.checked ? 'on' : 'off'); changed(); }; });
    q('input:not([type=checkbox]),textarea,select').forEach(i => { i.onkeydown = e => { if (e.key === 'Enter' && (i.tagName !== 'TEXTAREA' || e.ctrlKey)) { e.preventDefault(); wb.commit(); } if (e.key === 'Escape') { e.stopPropagation(); wb.stop(); } }; });
    note();
    const to = at ? el.querySelector(`[data-f="${CSS.escape(at)}"]`) : null;
    if (to) to.focus();
    else if (!m.shown) { const i = el.querySelector('input[data-f]'); if (i && (m.edit != null || !ROLE[f.on].fits || wb.ents.length)) { i.focus(); i.select(); } }
    m.shown = true;
  };
}
