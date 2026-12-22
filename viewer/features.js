export const FORMS = [
  ['Box', 'body', '(box {Width X:40} {Depth Y:30} {Height Z:10})', 'create'],
  ['Cylinder', 'body', '(cylinder {Radius:10} {Height:20})', 'create'],
  ['Cone', 'body', '(cone {Base radius:10} {Height:20})', 'create'],
  ['Sphere', 'body', '(sphere {Radius:10})', 'create'],
  ['Torus', 'body', '(torus {Ring radius:20} {Tube radius:4})', 'create'],
  ['Extrude sketch', 'sketch', '(prism (sketch {@sketch}) {From:0} {To:10})', 'create'],
  ['Revolve sketch', 'sketch', '(revolve (sketch {@sketch}))', 'create'],
  ['Join sketch', 'sketch', '(pad {@base} (sketch {@sketch}) {Height:5})', 'add'],
  ['Cut sketch', 'sketch', '(pocket {@base} (sketch {@sketch}) {Depth:through})', 'remove'],
  ['Round boss', 'face', '(pad {@base} {@face} {Height:5} (region (circle {X:0} {Y:0} {Radius:5})))', 'add'],
  ['Round pocket', 'face', '(pocket {@base} {@face} {Depth:3} (region (circle {X:0} {Y:0} {Radius:5})))', 'remove'],
  ['Hole', 'face', '(holes {@base} {@face} {Depth:through} (hole {X:0} {Y:0} {Radius:2.5}))', 'remove'],
  ['Counterbored hole', 'face', '(holes {@base} {@face} {Depth:through} (counterbore {Size:M4} {X:0} {Y:0}))', 'remove'],
  ['Fillet', 'edge', '(fillet {@base} {@edge} {Radius:1})', 'remove'],
  ['Chamfer', 'edge', '(chamfer {@base} {@edge} {Setback:1})', 'remove'],
  ['Shell', 'face', '(shell {@base} {Wall:2} {@face})', 'remove'],
  ['Offset plane', 'face', '(plane offset {@base} {@face} {Distance:10})', 'same'],
  ['Move', 'part', '(move {@base} {X:0} {Y:0} {Z:0} {Quarter turn:0})', 'same'],
  ['Rotate', 'part', '(rotate {@base} {Axis:z} {Degrees:45})', 'same'],
  ['Join', 'parts', '(union {@base} {@other})', 'add'],
  ['Cut with', 'parts', '(difference {@base} {@other})', 'remove'],
  ['Common', 'parts', '(intersection {@base} {@other})', 'remove'],
  ['Linear pattern', 'part', '(pattern {@base} (linear {Count X:2} {Step X:50} {Count Y:1} {Step Y:0} {Count Z:1} {Step Z:0}))', 'add'],
  ['Circular pattern', 'part', '(pattern {@base} (circular {Count:6} {Radius:0}))', 'add']
].map(([name, on, tpl, mat]) => ({ name, on, tpl, mat }));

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
  if (Array.isArray(t)) return Array.isArray(x) && t.length === x.length && t.every((y, i) => unify(y, x[i], out));
  if (t[0] !== '{') return t === x;
  out.push([t.slice(1, -1).split(':')[0], show(x)]);
  return true;
};
export function fieldsOf(text) {
  const x = parse(text)[0];
  if (x[0] === 'fillet' && x.length === 5 && x[3] === x[4]) x.pop();
  for (const f of FORMS) { const out = []; if (unify(parse(f.tpl)[0], x, out)) return { form: f, vals: out }; }
  return null;
}
export const fill = (tpl, v) => tpl.replace(/\{([^}:]*)(?::([^}]*))?\}/g, (_, k, d) => v[k] === undefined || v[k] === '' ? d ?? '' : v[k]);
export const slots = tpl => [...tpl.matchAll(/\{([^}@:]+):([^}]*)\}/g)].map(m => [m[1], m[2]]);
export function split(node) {
  const x = parse(node.text)[0];
  const off = x[2][0] === 'suppressed';
  return { op: show(off ? x[2][2] : x[2]), intent: show(off ? x[2][3] : x[3]), off };
}
export const nodeText = (id, op, intent) => `(node ${id} ${op} ${intent})`;
export const intentOf = (m, make = '', solids = 'any') => m === 'same' ? /^\((move|rotate) /.test(make) ? '(intent same any any any any)' : '(intent same 0 0 0 0)' : /^\((fillet|chamfer) \d+ \(edge/.test(make) ? `(intent ${m} 1 2 ${solids} any)` : `(intent ${m} any any ${/^\((pattern|union|difference|intersection) /.test(make) ? 'any' : m === 'create' ? 1 : solids} any)`;

const BOOLS = new Set(['union', 'difference', 'intersection']);
export function retarget(text, from, to, base) {
  const x = parse(text)[0], op = x[2], F = String(from), T = String(to);
  const go = l => { for (const y of l) if (Array.isArray(y)) { if (['face', 'edge', 'plane', 'sketch'].includes(y[0])) for (let i = 1; i < Math.min(3, y.length); i++) if (y[i] === F && (i === 1 || /^(offset|angle)$/.test(y[1]))) y[i] = T; go(y); } };
  if (base) for (let i = 1; i <= (BOOLS.has(op[0]) ? 2 : 1); i++) if (op[i] === F) op[i] = T;
  if (op[0] === 'plane' && /^(offset|angle)$/.test(op[1]) && op[2] === F) op[2] = T;
  go(op);
  return show(x);
}
export function plan(was, now) {
  let i = 0;
  while (i < was.length && i < now.length && was[i].id === now[i].id) i++;
  const head = now.slice(0, i).filter((n, k) => n.text !== was[k].text).map(n => n.text);
  return [...head, ...was.slice(i).reverse().map(n => `(delete ${n.id})`), ...now.slice(i).map(n => n.text)];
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
  return { ids, edits: plan(was, ns) };
}
export function remove(d, id) {
  const ns = list(d), b = d.nodes.find(n => n.id === id).base[0];
  return plan(ns, ns.filter(n => n.id !== id).map(n => b == null ? n : { ...n, text: retarget(n.text, id, b, true) }));
}
export function toggle(node) {
  const s = split(node);
  return s.off ? nodeText(node.id, s.op, s.intent) : nodeText(node.id, `(suppressed ${node.base[0]} ${s.op} ${s.intent})`, "(intent same any any any any)");
}
