const LEN = { mm: 1, cm: 10, m: 1000, um: 0.001, in: 25.4, ft: 304.8, thou: 0.0254, '"': 25.4 };
const ANG = { deg: 1, rad: 180 / Math.PI, '°': 1 };
const tidy = x => { const s = String(+(+x).toPrecision(15)); return /e/.test(s) ? (+x).toFixed(12).replace(/0+$/, '').replace(/\.$/, '') : s; };
export const unit = { len: localStorage.getItem('bc.unit') === 'in' ? 'in' : 'mm' };
export const setUnit = u => { unit.len = u; localStorage.setItem('bc.unit', u); };
export const scale = () => LEN[unit.len];

function lex(t) {
  const out = [], re = /\s*(?:(\d+(?:\.\d*)?(?:[eE][+-]?\d+)?|\.\d+(?:[eE][+-]?\d+)?)|([A-Za-z_°"][\w.]*|"|°)|([-+*/()]))/y;
  let i = 0;
  while (i < t.length) {
    re.lastIndex = i;
    const m = re.exec(t);
    if (!m) { if (/^\s*$/.test(t.slice(i))) break; throw new Error(`"${t.slice(i).trim()[0]}" is not part of a formula`); }
    i = re.lastIndex;
    out.push(m[1] !== undefined ? { n: +m[1] } : m[2] !== undefined ? { w: m[2] } : { o: m[3] });
  }
  return out;
}
const num = (v, d) => ({ v, d, s: tidy(v) });
const join = (o, a, b, d) => {
  if (a.v !== undefined && b.v !== undefined) { const v = o === '+' ? a.v + b.v : o === '-' ? a.v - b.v : o === '*' ? a.v * b.v : a.v / b.v; if (!Number.isFinite(v)) throw new Error('that divides by zero'); return num(v, d); }
  return { d, s: `(${o} ${a.s} ${b.s})` };
};

export function toKernel(text, params, dim = 1) {
  const t = String(text).trim();
  if (t.startsWith('(') && /^\([-+*/] /.test(t)) return t;
  const q = lex(t), names = new Set(params), table = dim === 0 ? ANG : LEN;
  let i = 0;
  const as = (a, d) => a.d === d || a.d === null ? a : a.d === 0 && d === 1 ? (a.v !== undefined ? num(a.v * scale(), 1) : scale() === 1 ? { ...a, d: 1 } : { d: 1, s: `(* ${a.s} ${tidy(scale())})` }) : a;
  const atom = () => {
    const k = q[i++];
    if (!k) throw new Error('the formula ends too early');
    if (k.o === '(') { const a = sum(); if (!q[i] || q[i].o !== ')') throw new Error('a closing ) is missing'); i++; return a; }
    if (k.o === '-') { const a = atom(); return a.v !== undefined ? num(-a.v, a.d) : { d: a.d, s: `(- ${a.s})` }; }
    if (k.o === '+') return atom();
    if (k.o) throw new Error(`"${k.o}" is out of place`);
    if (k.n !== undefined) {
      const w = q[i + 2], frac = q[i] && q[i].o === '/' && q[i + 1] && q[i + 1].n !== undefined && w && w.w && !names.has(w.w) && table[w.w.toLowerCase()] !== undefined;
      if (frac) { const f = table[w.w.toLowerCase()], b = q[i + 1].n; if (!b) throw new Error('that divides by zero'); i += 3; return num(k.n / b * f, dim === 0 ? 0 : 1); }
      const u = q[i];
      if (u && u.w && !names.has(u.w)) {
        const f = table[u.w] ?? table[u.w.toLowerCase()];
        if (f === undefined) throw new Error(`"${u.w}" is not a unit here`);
        i++; return num(k.n * f, dim === 0 ? 0 : 1);
      }
      return num(k.n, 0);
    }
    if (!names.has(k.w)) throw new Error(`there is no parameter named ${k.w}`);
    return { d: dim === 0 ? null : 1, s: k.w };
  };
  const mul = () => { let a = atom(); while (q[i] && /[*/]/.test(q[i].o || '')) { const o = q[i++].o, b = atom(), d = a.d === null || b.d === null ? null : o === '*' ? a.d + b.d : a.d - b.d; a = join(o, a, b, d); } return a; };
  const sum = () => { let a = mul(); while (q[i] && /[+-]/.test(q[i].o || '')) { const o = q[i++].o; let b = mul(); const d = Math.max(a.d ?? 0, b.d ?? 0); a = as(a, d); b = as(b, d); a = join(o, a, b, d); } return a; };
  if (!q.length) throw new Error('enter a value');
  const r = sum();
  if (i < q.length) throw new Error(`"${q[i].w ?? q[i].o ?? q[i].n}" is out of place`);
  return (dim === 1 ? as(r, 1) : r).s;
}
export function toText(k, dim = 1) {
  const t = String(k).trim();
  if (/^-?[\d.]+(e[+-]?\d+)?$/i.test(t)) return dim === 1 && scale() !== 1 ? String(+(+t / scale()).toFixed(6)) : t;
  if (!t.startsWith('(')) return t;
  const q = t.match(/[()]|[^\s()]+/g);
  let i = 0;
  const P = { '+': 1, '-': 1, '*': 2, '/': 2 };
  const go = up => {
    const x = q[i++];
    if (x !== '(') return /^-/.test(x) && up > 0 ? `(${x})` : x;
    const o = q[i++], a = go(P[o] - (P[o] === 1 && o === '-' ? 0 : 0.5));
    if (q[i] === ')') { i++; return `-${a}`; }
    const b = go(P[o] + (o === '-' || o === '/' ? 0.5 : 0));
    i++;
    const s = P[o] === 1 ? `${a} ${o} ${b}` : `${a}${o}${b}`;
    return P[o] <= up ? `(${s})` : s;
  };
  const plain = go(0);
  return dim === 1 && scale() !== 1 ? plain.replace(/(^|[+\-] )(\d+(?:\.\d+)?)(?= [+\-]|$)/g, (_, a, n) => `${a}${+(n / scale()).toFixed(6)}`) : plain;
}
export const evalKernel = (k, params) => {
  const q = String(k).match(/[()]|[^\s()]+/g) || [], by = new Map(params.map(p => [p.name, +p.value]));
  let i = 0;
  const go = () => { const x = q[i++]; if (x !== '(') return by.has(x) ? by.get(x) : +x; const o = q[i++], a = []; while (i < q.length && q[i] !== ')') a.push(go()); i++; return a.length === 1 ? -a[0] : o === '+' ? a[0] + a[1] : o === '-' ? a[0] - a[1] : o === '*' ? a[0] * a[1] : a[0] / a[1]; };
  return go();
};
export const show = (x, d = 3) => String(+(x / scale()).toFixed(unit.len === 'in' ? d + 1 : d));
export const showLen = (x, d = 3) => `${show(x, d)} ${unit.len}`;
