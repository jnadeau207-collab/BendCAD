const M = 'M1.6 M2 M2.5 M3 M4 M5 M6 M8 M10 M12 M16 M20'.split(' ');
const CSK = M.slice(3), INS = ['M2', 'M2.5', 'M3', 'M4', 'M5', 'M6', 'M8'];
const FIT = ['fine', 'medium', 'coarse'], SIDE = ['+x', '-x', '+y', '-y', '+z', '-z'];
export const FORMS = [
  ['Box', 'body', '(box {Width X:40} {Depth Y:30} {Height Z:10})', 'create', { icon: 'box', group: 'Primitive' }],
  ['Cylinder', 'body', '(cylinder {Diameter:20} {Height:20})', 'create', { icon: 'cylinder', group: 'Primitive' }],
  ['Cone', 'body', '(cone {Base radius:10} {Height:20})', 'create', { icon: 'cone', group: 'Primitive' }],
  ['Sphere', 'body', '(sphere {Diameter:20})', 'create', { icon: 'sphere', group: 'Primitive' }],
  ['Torus', 'body', '(torus {Ring radius:20} {Tube radius:4})', 'create', { icon: 'torus', group: 'Primitive' }],
  ['Extrude sketch', 'sketch', '(prism (sketch {@sketch}) {From:0} {To:10})', 'create', { family: 'Extrude', as: 'New body', icon: 'extrude' }],
  ['Join sketch', 'sketch', '(pad {@base} (sketch {@sketch}) {Height:5})', 'add', { family: 'Extrude', as: 'Join', icon: 'extrude' }],
  ['Cut sketch', 'sketch', '(pocket {@base} (sketch {@sketch}) {Depth:through})', 'remove', { family: 'Extrude', as: 'Cut', icon: 'cut', word: { Depth: ['through'] } }],
  ['Revolve sketch', 'sketch', '(revolve (sketch {@sketch}) {Angle:360})', 'create', { icon: 'revolve', angle: ['Angle'] }],
  ['Loft', 'sketch', '(loft (sketch {@sketch}) (sketch {@sketch2}))', 'create', { icon: 'loft', two: true }],
  ['Sweep sketch', 'sketch', '(sweep (sketch {@sketch}) (sketch {@sketch2}))', 'create', { family: 'Sweep', as: 'Sketch', icon: 'sweep', two: true, path: true, ends: ['Path', 'Section'] }],
  ['Swept bar', 'sketch', '(sweep (sketch {@sketch}) (region (circle 0 0 {Diameter:10})))', 'create', { family: 'Sweep', as: 'Bar', icon: 'sweep', path: true, ends: ['Path'] }],
  ['Swept tube', 'sketch', '(sweep (sketch {@sketch}) (region (circle 0 0 {Outer diameter:10}) (circle 0 0 {Inner diameter:8})))', 'create', { family: 'Sweep', as: 'Tube', icon: 'sweep', path: true, ends: ['Path'] }],
  ['Round boss', 'face', '(pad {@base} {@face} {Height:5} (region (circle {X:0} {Y:0} {Diameter:10})))', 'add', { icon: 'boss' }],
  ['Round pocket', 'face', '(pocket {@base} {@face} {Depth:3} (region (circle {X:0} {Y:0} {Diameter:10})))', 'remove', { icon: 'pocket', word: { Depth: ['through'] } }],
  ['Hole', 'face', '(holes {@base} {@face} {Depth:through} (hole {X:0} {Y:0} {Diameter:5}))', 'remove', { family: 'Hole', as: 'Plain', icon: 'hole', word: { Depth: ['through'] } }],
  ['Clearance hole', 'face', '(holes {@base} {@face} {Depth:through} (clearance {Size:M4} {Fit:medium} {X:0} {Y:0}))', 'remove', { family: 'Hole', as: 'Clearance', icon: 'hole', word: { Depth: ['through'] }, pick: { Size: M, Fit: FIT } }],
  ['Counterbored hole', 'face', '(holes {@base} {@face} {Depth:through} (counterbore {Size:M4} {X:0} {Y:0}))', 'remove', { family: 'Hole', as: 'Counterbore', icon: 'cbore', word: { Depth: ['through'] }, pick: { Size: M } }],
  ['Countersunk hole', 'face', '(holes {@base} {@face} {Depth:through} (countersink {Size:M4} {X:0} {Y:0}))', 'remove', { family: 'Hole', as: 'Countersink', icon: 'csink', word: { Depth: ['through'] }, pick: { Size: CSK } }],
  ['Tapped hole', 'face', '(holes {@base} {@face} {Depth:through} (tapped {Size:M4} {X:0} {Y:0}))', 'remove', { family: 'Hole', as: 'Tapped', icon: 'tap', word: { Depth: ['through'] }, pick: { Size: M } }],
  ['Heat-set insert hole', 'face', '(holes {@base} {@face} {Depth:through} (insert {Size:M3} {X:0} {Y:0}))', 'remove', { family: 'Hole', as: 'Heat-set insert', icon: 'hole', word: { Depth: ['through'] }, pick: { Size: INS } }],
  ['Hole grid', 'face', '(pattern-holes {@base} {@face} (linear {Count X:2} {Count Y:2} {Step X:10} {Step Y:10} {First X:0} {First Y:0}) (hole {Diameter:4}) {Depth:through})', 'remove', { family: 'Hole pattern', as: 'Grid', icon: 'grid', word: { Depth: ['through'] }, count: ['Count X', 'Count Y'] }],
  ['Bolt circle', 'face', '(pattern-holes {@base} {@face} (circular {Count:6} {Circle diameter:20} {Centre X:0} {Centre Y:0}) (hole {Diameter:4}) {Depth:through})', 'remove', { family: 'Hole pattern', as: 'Bolt circle', icon: 'bolts', word: { Depth: ['through'] }, count: ['Count'] }],
  ['Thread', 'cyl', '(xthread {@base} {@face} {Size:M8} {Class:6g})', 'remove', { icon: 'thread', pick: { Size: M, Class: ['4h', '6h', '6g', '6f', '6e'] } }],
  ['Retaining-ring groove', 'cyl', '(groove {@base} {@face} (ring {Ring:DIN471}) {Position:5})', 'remove', { icon: 'groove', pick: { Ring: ['DIN471', 'DIN472'] } }],
  ['Keyway in shaft', 'cyl', '(keyway {@base} {@face} {Side:+y} {Length:10} {Position:5})', 'remove', { family: 'Keyway', as: 'Shaft', icon: 'key', pick: { Side: SIDE } }],
  ['Keyway in bore', 'cyl', '(keyway {@base} {@face} {Side:+y} through)', 'remove', { family: 'Keyway', as: 'Bore', icon: 'key', pick: { Side: SIDE } }],
  ['Fillet', 'edge', '(fillet {@base} {@edge} {Radius:1})', 'remove', { family: 'Fillet', as: 'Constant', icon: 'fillet' }],
  ['Variable fillet', 'edge', '(fillet {@base} {@edge} {Start radius:1} {End radius:2})', 'remove', { family: 'Fillet', as: 'Variable', icon: 'fillet' }],
  ['Chamfer', 'edge', '(chamfer {@base} {@edge} {Setback:1})', 'remove', { icon: 'chamfer' }],
  ['Shell', 'face', '(shell {@base} {Wall:2} {@faces})', 'remove', { icon: 'shell', many: true }],
  ['Draft', 'face', '(draft {@base} {@neutral} {Degrees:3} {@faces})', 'remove', { icon: 'draft', many: true, angle: ['Degrees'] }],
  ['Offset body', 'part', '(offset {@base} {Distance:1})', 'add', { icon: 'offset' }],
  ['Offset plane', 'face', '(plane offset {@base} {@face} {Distance:10})', 'same', { icon: 'plane' }],
  ['Move', 'part', '(move {@base} {X:0} {Y:0} {Z:0} {Quarter turn:0})', 'same', { icon: 'move', pick: { 'Quarter turn': [['0', 'none'], ['1', '+90° about Z'], ['2', '180° about Z'], ['3', '-90° about Z'], ['4', '+90° about X'], ['5', '+90° about Y']] } }],
  ['Rotate', 'part', '(rotate {@base} {Axis:z} {Degrees:45})', 'same', { icon: 'rotate', pick: { Axis: ['x', 'y', 'z'] }, angle: ['Degrees'] }],
  ['Mirror and join', 'mirror', '(mirror {@base} {@plane})', 'same', { family: 'Mirror', as: 'Join to original', icon: 'mirror', joined: true }],
  ['Mirror as new body', 'mirror', '(mirror {@base} {@plane})', 'same', { family: 'Mirror', as: 'New body', icon: 'mirror' }],
  ['Join', 'parts', '(union {@base} {@other})', 'add', { family: 'Combine', as: 'Join', icon: 'join' }],
  ['Cut with', 'parts', '(difference {@base} {@other})', 'remove', { family: 'Combine', as: 'Cut', icon: 'subtract' }],
  ['Common', 'parts', '(intersection {@base} {@other})', 'remove', { family: 'Combine', as: 'Common', icon: 'common' }],
  ['Linear pattern', 'part', '(pattern {@base} (linear {Count X:2} {Step X:50} {Count Y:1} {Step Y:0} {Count Z:1} {Step Z:0}))', 'add', { family: 'Pattern', as: 'Linear', icon: 'grid', count: ['Count X', 'Count Y', 'Count Z'] }],
  ['Circular pattern', 'part', '(pattern {@base} (circular {Count:6} {Radius:0}))', 'add', { family: 'Pattern', as: 'Circular', icon: 'bolts', count: ['Count'] }],
  ['Sheet metal', 'body', '(sheet {Thickness:2} {Width:30} {Base length:40} (up {Bend radius:3} {Flange:20}))', 'create', { icon: 'sheet' }],
  ['Socket head screw', 'body', '(screw ISO4762 {Size:M6} {Length:20})', 'create', { icon: 'screw', group: 'Standard part', pick: { Size: M.slice(3) } }],
  ['Ball bearing', 'body', '(bearing {Bearing:608} {Piece:inner})', 'create', { icon: 'bearing', group: 'Standard part', pick: { Bearing: ['608'], Piece: ['inner', 'outer'] } }],
  ['Spur gear', 'body', '(gear {Module:1} {Teeth:20} {Face width:8} {Tooth thinning:0.05} {Bore diameter:6})', 'create', { icon: 'gear', group: 'Standard part', count: ['Teeth'] }]
].map(([name, on, tpl, mat, o = {}]) => ({ name, on, tpl, mat, ...o }));
const BOOLS = new Set(['union', 'difference', 'intersection']);
const PRIMS = new Set(['box', 'cylinder', 'cone', 'sphere', 'torus', 'prism', 'revolve', 'sheet', 'screw', 'bearing', 'gear', 'loft', 'sweep', 'flat', 'plane', 'sketch', 'import', 'naca4', 'blade', 'skin', 'patch', 'loft-open', 'sweep-open']);
export const familyOf = f => f.family ? FORMS.filter(x => x.family === f.family) : [f];
export const kindOf = (f, k) => f.pick && f.pick[k] ? 'pick' : f.count && f.count.includes(k) ? 'count' : f.angle && f.angle.includes(k) ? 'angle' : 'length';

export const across = k => /diameter$/i.test(k);
const digits = x => String(+x.toPrecision(15));
export const halved = v => { const m = v.match(/^\(\* 2 (.*)\)$/s); return /^-?[\d.]+(e[+-]?\d+)?$/i.test(v) ? digits(v / 2) : m ? m[1] : `(/ ${v} 2)`; };
export const doubled = v => { const m = v.match(/^\(\/ (.*) 2\)$/s); return /^-?[\d.]+(e[+-]?\d+)?$/i.test(v) ? digits(v * 2) : m ? m[1] : `(* 2 ${v})`; };

export function parse(t) {
  const root = [], up = [root];
  for (const m of t.matchAll(/\(|\)|\{[^}]*\}|[^\s()]+/g)) {
    if (m[0] === '(') { const l = []; up[up.length - 1].push(l); up.push(l); }
    else if (m[0] === ')') { up.pop(); if (!up.length) throw new Error('unbalanced )'); }
    else up[up.length - 1].push(m[0]);
  }
  if (up.length !== 1) throw new Error('missing )');
  return root;
}
export const show = x => Array.isArray(x) ? `(${x.map(show).join(' ')})` : x;
const unify = (t, x, out) => {
  if (Array.isArray(t)) {
    if (!Array.isArray(x)) return false;
    const k = t.length - 1;
    if (t[k] === '{@faces}') { if (x.length <= k || !t.slice(0, k).every((y, i) => unify(y, x[i], out))) return false; out.push(['@faces', x.slice(k).map(show).join(' ')]); return true; }
    return t.length === x.length && t.every((y, i) => unify(y, x[i], out));
  }
  if (t[0] !== '{') return t === x;
  if (/^\{@(base|other|sketch|sketch2)\}$/.test(t) ? Array.isArray(x) : /^\{@(face|edge|neutral)\}$/.test(t) && !Array.isArray(x)) return false;
  out.push([t.slice(1, -1).split(':')[0], show(x)]);
  return true;
};
export function fieldsOf(text) {
  const x = parse(text)[0];
  if (x[0] === 'fillet' && x.length === 5 && x[3] === x[4]) x.pop();
  if (x[0] === 'revolve' && x.length === 2 && x[1][0] === 'sketch') x.push('360');
  for (const f of FORMS) { const out = []; if (unify(parse(f.tpl)[0], x, out) && out.every(([k, v]) => kindOf(f, k) !== 'pick' || f.pick[k].some(o => (Array.isArray(o) ? o[0] : o) === v))) return { form: f, vals: out }; }
  return null;
}
const ARGS = { circle: ['X', 'Y', 'Diameter'], hole: ['X', 'Y', 'Diameter'], clearance: ['Size', 'X', 'Y'], counterbore: ['Size', 'X', 'Y'], countersink: ['Size', 'X', 'Y'], tapped: ['Size', 'X', 'Y'], insert: ['Size', 'X', 'Y'], dbore: ['Size', 'X', 'Y', 'Allowance'], line: ['X', 'Y'], arc: ['Centre X', 'Centre Y', 'Radius', 'X', 'Y'], path: ['Start X', 'Start Y'], up: ['Bend radius', 'Flange'], down: ['Bend radius', 'Flange'], linear: ['Count X', 'Step X', 'Count Y', 'Step Y', 'Count Z', 'Step Z'], circular: ['Count', 'Radius'] };
const REFS = new Set(['face', 'edge', 'rim', 'plane', 'sketch', 'pt', 'var']), LEAD = { prism: ['From', 'To'], pad: ['Height'], pocket: ['Depth'], holes: ['Depth'], sheet: ['Thickness', 'Width', 'Base length'], shell: ['Wall'], thicken: ['Thickness'], loft: ['Height'] };
export function autoFields(text) {
  const x = parse(text)[0], out = [], seen = {};
  if (x[0] === 'sketch' || x[0] === 'import') return [];
  const walk = (l, at, top) => {
    const h = l[0], n = top ? 0 : (seen[h] = (seen[h] || 0) + 1);
    let k = 0;
    l.forEach((y, i) => {
      if (!i) return;
      if (Array.isArray(y)) { if (!REFS.has(y[0]) && !/^[-+*/]$/.test(y[0])) return walk(y, [...at, i], false); if (REFS.has(y[0])) return; }
      if (top && i === 1 && /^\d+$/.test(y) && !PRIMS.has(h) || (top && i === 2 && BOOLS.has(h))) return;
      const names = top ? LEAD[h] || [] : ARGS[h] || [], nm = names[k++] || (top ? `Value ${k}` : `value ${k}`);
      if (typeof y === 'string' && !/^-?[\d.]/.test(y) && !/^[A-Za-z_]\w*$/.test(y)) return;
      if (/^(ccw|cw|through|x|y|z)$/.test(y)) return;
      out.push({ path: [...at, i], label: top ? nm : `${h[0].toUpperCase() + h.slice(1)} ${n} ${nm.toLowerCase()}`, value: show(y), kind: /^Count/.test(nm) ? 'count' : /^Size/.test(nm) ? 'pick' : 'length', of: /^Size/.test(nm) ? M : null });
    });
  };
  walk(x, [], true);
  return out.length <= 80 ? out : [];
}
export function putFields(text, fs) {
  const x = parse(text)[0];
  for (const f of fs) { let l = x; for (const i of f.path.slice(0, -1)) l = l[i]; l[f.path[f.path.length - 1]] = f.value; }
  return show(x);
}
export const fill = (tpl, v) => tpl.replace(/\{([^}:]*)(?::([^}]*))?\}/g, (_, k, d) => v[k] === undefined || v[k] === '' ? d ?? '' : v[k]);
export const slots = tpl => [...tpl.matchAll(/\{([^}@:]+):([^}]*)\}/g)].map(m => [m[1], m[2]]);
export function split(node) {
  const x = parse(node.text)[0];
  const off = x[2][0] === 'suppressed';
  return { op: show(off ? x[2][2] : x[2]), intent: show(off ? x[2][3] : x[3]), off };
}
export const nodeText = (id, op, intent) => `(node ${id} ${op} ${intent})`;
export const intentOf = (m, make = '', solids = 'any') => m === 'same' ? /^\((move|rotate|mirror) /.test(make) ? '(intent same any any any any)' : '(intent same 0 0 0 0)' : /^\((fillet|chamfer) \d+ \((edge|rim)/.test(make) ? `(intent ${m} any any ${solids} any)` : `(intent ${m} any any ${/^\((pattern|union|difference|intersection) |^\((prism|revolve|loft|sweep) \(sketch /.test(make) ? 'any' : m === 'create' ? 1 : solids} any)`;

export function retarget(text, from, to, base) {
  const x = parse(text)[0], op = x[2], F = String(from), T = String(to);
  const go = l => { for (const y of l) if (Array.isArray(y)) { if (['face', 'edge', 'rim', 'plane', 'sketch'].includes(y[0])) for (let i = 1; i < Math.min(3, y.length); i++) if (y[i] === F && (i === 1 || /^(offset|angle)$/.test(y[1]))) y[i] = T; go(y); } };
  if (base) for (let i = 1; i <= (BOOLS.has(op[0]) ? 2 : 1); i++) if (op[i] === F) op[i] = T;
  if (op[0] === 'plane' && /^(offset|angle)$/.test(op[1]) && op[2] === F) op[2] = T;
  go(op);
  return show(x);
}
const tagText = (id, k, v) => `(tag ${id} ${k} ${encodeURIComponent(v).replace(/[()']/g, c => '%' + c.charCodeAt(0).toString(16))})`;
export { tagText };
export function plan(was, now, tags = {}) {
  let i = 0;
  while (i < was.length && i < now.length && was[i].id === now[i].id) i++;
  const head = now.slice(0, i).filter((n, k) => n.text !== was[k].text).map(n => n.text);
  return [...head, ...was.slice(i).reverse().map(n => `(delete ${n.id})`), ...now.slice(i).map(n => n.text), ...now.slice(i).flatMap(n => Object.entries(tags[n.id] || {}).map(([k, v]) => tagText(n.id, k, v)))];
}
const list = d => d.nodes.map(n => ({ id: n.id, text: n.text, base: n.base, op: n.op }));
export const nextId = d => Math.max(0, ...d.nodes.map(n => n.id)) + 1;
const needs = make => {
  const x = parse(make)[0], r = BOOLS.has(x[0]) ? [+x[1], +x[2]] : [];
  for (const m of make.matchAll(/\((?:face|edge|plane|sketch) (?:offset |angle )?(\d+)(?=[\s)])/g)) r.push(+m[1]);
  return r;
};
export function insertMany(d, steps, after) {
  const was = list(d), solids = new Map(d.nodes.map(n => [n.id, n.solids])), ids = [];
  let ns = was, id = nextId(d);
  for (const s of steps) {
    const make = s.make(ids), base = typeof s.base === 'function' ? s.base(ids) : s.base ?? null, tail = ids.length ? ids[ids.length - 1] : after;
    const at = tail == null && base == null ? ns.length : Math.max(...[tail, base, ...needs(make)].filter(k => k != null).map(k => ns.findIndex(n => n.id === k))) + 1;
    const me = { id, text: nodeText(id, make, intentOf(s.mat, make, solids.get(base))), base: base == null ? [] : [base], op: parse(make)[0][0] };
    ns = [...ns.slice(0, at), me, ...ns.slice(at).map(n => base != null && n.base.includes(base) ? { ...n, text: retarget(n.text, base, me.id, true), base: n.base.map(x => x === base ? me.id : x) } : n)];
    solids.set(id, solids.get(base)); ids.push(id++);
  }
  return { ids, edits: plan(was, ns, d.tags) };
}
export function remove(d, id) {
  const ns = list(d), without = (xs, k) => { const b = xs.find(n => n.id === k).base[0]; return xs.filter(n => n.id !== k).map(n => b == null ? n : { ...n, text: retarget(n.text, k, b, true), base: n.base.map(x => x === k ? b : x) }); };
  const itself = n => { const o = parse(n.text)[0][2]; return BOOLS.has(o[0]) && o[1] === o[2]; };
  let now = without(ns, id);
  for (let n; (n = now.find(itself));) now = without(now, n.id);
  return plan(ns, now, d.tags);
}
export function toggle(node) {
  const s = split(node);
  return s.off ? nodeText(node.id, s.op, s.intent) : nodeText(node.id, `(suppressed ${node.base[0]} ${s.op} ${s.intent})`, "(intent same any any any any)");
}

export function remap(text, map) {
  const x = parse(text)[0], to = v => map.has(+v) ? String(map.get(+v)) : v;
  const inner = l => { l.forEach((y, i) => { if (Array.isArray(y)) return inner(y); if (/^n\d+\./.test(y)) l[i] = y.replace(/^n(\d+)/, (_, k) => `n${to(k)}`); }); if (REFS.has(l[0])) { if (/^\d+$/.test(l[1])) l[1] = to(l[1]); if (/^(offset|angle)$/.test(l[1]) && /^\d+$/.test(l[2])) l[2] = to(l[2]); } };
  const op = o => { inner(o); if (!PRIMS.has(o[0]) && /^\d+$/.test(o[1])) o[1] = to(o[1]); if (BOOLS.has(o[0]) && /^\d+$/.test(o[2])) o[2] = to(o[2]); if (o[0] === 'suppressed') op(o[2]); };
  x[1] = to(x[1]); op(x[2]);
  return show(x);
}
export function merged(d, other) {
  const first = nextId(d), map = new Map(other.nodes.map((n, i) => [n.id, first + i])), has = new Set(d.params.map(p => p.name)), ren = new Map();
  for (const p of other.params) { let n = p.name, k = 2; while (has.has(n)) n = `${p.name}_${k++}`; has.add(n); ren.set(p.name, n); }
  const words = t => t.replace(/([\s(])([A-Za-z_]\w*)(?=[\s)])/g, (m, a, w, at) => a === ' ' && ren.has(w) ? a + ren.get(w) : m);
  const prm = other.params.map(p => `(param ${ren.get(p.name)} ${p.value}${p.cls ? ` ${p.cls}` : p.lo !== p.hi ? ` ${p.lo} ${p.hi}` : ''})`);
  const mats = Object.entries(other.materials).map(([n, m]) => `(material ${map.get(+n)} ${m.grade}${m.own ? ` ${m.own}` : ''})`);
  const tags = Object.entries(other.tags).flatMap(([n, t]) => map.has(+n) ? Object.entries(t).map(([k, v]) => tagText(map.get(+n), k, v)) : []);
  return { edits: [...prm, ...other.nodes.map(n => words(remap(n.text, map))), ...mats, ...tags], ids: other.parts.map(id => map.get(id)) };
}
