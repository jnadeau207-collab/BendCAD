import Base
import ./xp.bend as X
import ./prof.bend as F

type P is Data:
  P{ x: F64, y: F64 }

type Kn is Data:
  Kn{ cl: F64, cd: F64, cr: F64, r: P }

type Hp is Data:
  Hp{ a: P, b: P, da: P, db: P }

type Arc is Data:
  Arc{ ln: Bool, c: P, r: F64, ccw: Bool, to: P }

type Bi is Data:
  Bi{ m: P, tm: P, u: Arc, v: Arc }

def px(+p: P) -> F64:
  P{+x, y} = p
  x

def py(+p: P) -> F64:
  P{x, +y} = p
  y

def lin(+a: F64, +p: P, +b: F64, +q: P) -> P:
  P{F64.add(F64.mul(a, px(p)), F64.mul(b, px(q))), F64.add(F64.mul(a, py(p)), F64.mul(b, py(q)))}

def psub(+p: P, +q: P) -> P:
  P{F64.sub(px(p), px(q)), F64.sub(py(p), py(q))}

def turn(+k: F64, +p: P) -> P:
  P{F64.neg(F64.mul(k, py(p))), F64.mul(k, px(p))}

def dot(+p: P, +q: P) -> F64:
  F64.add(F64.mul(px(p), px(q)), F64.mul(py(p), py(q)))

def len(+p: P) -> F64:
  F64.sqrt(dot(p, p))

def unit(+p: P) -> P:
  +l = len(p)
  P{F64.div(px(p), l), F64.div(py(p), l)}

def zero() -> P:
  P{0.0f64, 0.0f64}

def hd(ps: List<&2, P>, +z: P) -> P:
  match ps:
    case []: z
    case +p <> +t: p

def last(ps: List<&2, P>, +z: P) -> P:
  match ps:
    case []: z
    case +p <> +t: last(t, p)

def nth1(ps: List<&2, P>, +z: P) -> P:
  match ps:
    case []: z
    case +p <> +t: hd(t, z)

def pen(ps: List<&2, P>, +z: P) -> P:
  nth1(List.reverse(&2, P, ps), z)

def tl(ps: List<&2, P>) -> List<&2, P>:
  match ps:
    case []: []
    case p <> t: t

def slope(+a: P, +b: P) -> P:
  +d = psub(b, a)
  +l = len(d)
  P{F64.div(px(d), l), F64.div(py(d), l)}

def kn_mid(+a: P, +b: P, +c: P) -> Kn:
  +h0 = len(psub(b, a))
  +h1 = len(psub(c, b))
  Kn{h1, F64.mul(2.0f64, F64.add(h0, h1)), h0, lin(F64.mul(3.0f64, h1), slope(a, b), F64.mul(3.0f64, h0), slope(b, c))}

def kn_first(+a: P, +b: P) -> Kn:
  Kn{0.0f64, 2.0f64, 1.0f64, lin(3.0f64, slope(a, b), 0.0f64, a)}

def kn_last(+a: P, +b: P) -> Kn:
  Kn{1.0f64, 2.0f64, 0.0f64, lin(3.0f64, slope(a, b), 0.0f64, a)}

def kn_go(ps: List<&2, P>, +a: P, +b: P, +fin: Kn) -> List<&2, Kn>:
  match ps:
    case []: [fin]
    case +c <> +t: kn_mid(a, b, c) <> kn_go(t, b, c, fin)

def kn_rest(ps: List<&2, P>, +a: P, +fin: Kn) -> List<&2, Kn>:
  match ps:
    case []: []
    case +b <> +t: kn_go(t, a, b, fin)

def knots(shut: Bool, +ps: List<&2, P>) -> List<&2, Kn>:
  match shut:
    case True{}:
      +a = hd(ps, zero())
      +e = kn_mid(pen(ps, zero()), a, nth1(ps, zero()))
      e <> kn_rest(tl(ps), a, e)
    case False{}:
      +a = hd(ps, zero())
      kn_first(a, nth1(ps, zero())) <> kn_rest(tl(ps), a, kn_last(pen(ps, zero()), last(ps, zero())))

def relax(+k: Kn, +d0: P, +d1: P) -> P:
  Kn{+cl, +cd, +cr, +r} = k
  +q = lin(cl, d0, cr, d1)
  P{F64.div(F64.sub(px(r), px(q)), cd), F64.div(F64.sub(py(r), py(q)), cd)}

def sweep(ks: List<&2, Kn>, +ds: List<&2, P>, +prev: P, +wrap: P) -> List<&2, P>:
  match ks:
    case []: []
    case +k <> +t: relax(k, prev, hd(tl(ds), wrap)) <> sweep(t, tl(ds), hd(ds, wrap), wrap)

def slopes(n: Nat, +ks: List<&2, Kn>, +ds: List<&2, P>) -> List<&2, P>:
  match n:
    case 0n: ds
    case 1n+(+m): slopes(m, ks, sweep(ks, ds, pen(ds, zero()), nth1(ds, zero())))

def zeros(ks: List<&2, Kn>) -> List<&2, P>:
  match ks:
    case []: []
    case +k <> +t: zero() <> zeros(t)

def herm(ps: List<&2, P>, +ds: List<&2, P>, +a: P, +da: P) -> List<&2, Hp>:
  match ps:
    case []: []
    case +b <> +t:
      +h = len(psub(b, a))
      +db = hd(ds, zero())
      Hp{a, b, lin(h, da, 0.0f64, da), lin(h, db, 0.0f64, db)} <> herm(t, tl(ds), b, db)

def straight(+to: P) -> Arc:
  Arc{True{}, to, 0.0f64, True{}, to}

def excess(+q: P, +r: F64) -> F64:
  +u = F64.max(F64.abs(px(q)), F64.abs(py(q)))
  +v = F64.min(F64.abs(px(q)), F64.abs(py(q)))
  +uu = F64.mul(u, u)
  +vv = F64.mul(v, v)
  +rr = F64.mul(r, r)
  +low = F64.sub(F64.add(F64.fma(u, u, F64.neg(uu)), F64.fma(v, v, F64.neg(vv))), F64.fma(r, r, F64.neg(rr)))
  F64.add(F64.add(F64.sub(uu, rr), vv), low)

def trued(+p: P, +q: P, +r: F64) -> F64:
  F64.add(r, F64.div(F64.add(excess(p, r), excess(q, r)), F64.mul(4.0f64, r)))

def bend(flat: Bool, +a: P, +n: P, +s: F64, +cc: F64, +to: P) -> Arc:
  match flat:
    case True{}: straight(to)
    case False{}:
      +c = lin(1.0f64, a, F64.div(cc, F64.mul(2.0f64, s)), n)
      Arc{False{}, c, trued(psub(a, c), psub(to, c), F64.mul(0.5f64, F64.add(len(psub(a, c)), len(psub(to, c))))), F64.is_lt(0.0f64, s), to}

def flattest() -> F64:
  3.0e4f64

def arc_of(+a: P, +t: P, +to: P) -> Arc:
  +d = psub(to, a)
  +n = turn(1.0f64, t)
  +s = dot(d, n)
  bend(F64.is_lt(F64.mul(F64.mul(2.0f64, flattest()), F64.abs(s)), dot(d, d)), a, n, s, dot(d, d), to)

def joint(+a: P, +t0: P, +b: P, +t1: P) -> Bi:
  +d = psub(b, a)
  +dd = dot(d, d)
  +g = dot(d, lin(1.0f64, t0, 1.0f64, t1))
  +k = F64.div(dd, F64.add(g, F64.sqrt(F64.add(F64.mul(g, g), F64.mul(F64.mul(2.0f64, F64.sub(1.0f64, dot(t0, t1))), dd)))))
  +p = lin(1.0f64, a, k, t0)
  +q = lin(1.0f64, b, F64.neg(k), t1)
  +m = lin(0.5f64, p, 0.5f64, q)
  Bi{m, psub(q, p), arc_of(a, t0, m), arc_of(m, unit(psub(q, p)), b)}

def biarc(+h: Hp) -> Bi:
  Hp{+a, +b, +da, +db} = h
  joint(a, unit(da), b, unit(db))

def off(+w: Arc, +a: P, +p: P) -> F64:
  Arc{+ln, +c, +r, ccw, +to} = w
  +d = psub(to, a)
  +q = psub(p, a)
  Bool.pick(F64, ln, F64.abs(F64.div(F64.sub(F64.mul(px(d), py(q)), F64.mul(py(d), px(q))), len(d))), F64.abs(F64.sub(len(psub(p, c)), r)))

def at(+h: Hp, +u: F64) -> P:
  Hp{+a, +b, +da, +db} = h
  +v = F64.sub(1.0f64, u)
  +e = lin(F64.mul(F64.mul(v, v), F64.add(1.0f64, F64.mul(2.0f64, u))), a, F64.mul(F64.mul(u, u), F64.add(1.0f64, F64.mul(2.0f64, v))), b)
  +f = lin(F64.mul(F64.mul(u, v), v), da, F64.neg(F64.mul(F64.mul(u, u), v)), db)
  lin(1.0f64, e, 1.0f64, f)

def gap(us: List<&2, F64>, +h: Hp, +a: P, +w: Bi, +acc: F64) -> F64:
  match us:
    case []: acc
    case +u <> +t:
      Bi{+m, +tm, +w0, +w1} = w
      +p = at(h, u)
      gap(t, h, a, w, F64.max(acc, Bool.pick(F64, F64.is_lt(dot(psub(p, m), tm), 0.0f64), off(w0, a, p), off(w1, m, p))))

def hp_a(+h: Hp) -> P:
  Hp{+a, b, da, db} = h
  a

def hp_b(+h: Hp) -> P:
  Hp{a, +b, da, db} = h
  b

def hp_da(+h: Hp) -> P:
  Hp{a, b, +da, db} = h
  da

def hp_db(+h: Hp) -> P:
  Hp{a, b, da, +db} = h
  db

def fits(+h: Hp, +w: Bi) -> Bool:
  F64.is_lt(gap([0.125f64, 0.25f64, 0.375f64, 0.5f64, 0.625f64, 0.75f64, 0.875f64], h, hp_a(h), w, 0.0f64), 1.0e-3f64)

def half0(+h: Hp) -> Hp:
  Hp{+a, +b, +da, +db} = h
  Hp{a, at(h, 0.5f64), lin(0.5f64, da, 0.0f64, da), lin(0.5f64, lin(1.5f64, psub(b, a), 0.0f64, a), F64.neg(0.125f64), lin(1.0f64, da, 1.0f64, db))}

def half1(+h: Hp) -> Hp:
  Hp{+a, +b, +da, +db} = h
  Hp{at(h, 0.5f64), b, lin(0.5f64, lin(1.5f64, psub(b, a), 0.0f64, a), F64.neg(0.125f64), lin(1.0f64, da, 1.0f64, db)), lin(0.5f64, db, 0.0f64, db)}

def seg(+w: Arc) -> F.Seg:
  Arc{+ln, +c, +r, +ccw, +to} = w
  Bool.pick(F.Seg, ln, F.S_line{X.X_k{px(to)}, X.X_k{py(to)}},
    F.S_arc{X.X_k{px(c)}, X.X_k{py(c)}, X.X_k{r}, X.X_k{px(to)}, X.X_k{py(to)}, ccw})

def bi_segs(+w: Bi, +acc: List<&2, F.Seg>) -> List<&2, F.Seg>:
  Bi{m, tm, +u, +v} = w
  seg(u) <> seg(v) <> acc

type Nd is Data:
  Nd{ p: P, t: P }

def pieces(n: Nat, ok: Bool, +h: Hp, +acc: List<&2, Nd>) -> List<&2, Nd>:
  match n:
    case 0n: Nd{hp_b(h), unit(hp_db(h))} <> acc
    case 1n+(+m):
      match ok:
        case True{}: Nd{hp_b(h), unit(hp_db(h))} <> acc
        case False{}:
          +x = half0(h)
          +y = half1(h)
          pieces(m, fits(x, biarc(x)), x, pieces(m, fits(y, biarc(y)), y, acc))

def nodes(hs: List<&2, Hp>) -> List<&2, Nd>:
  match hs:
    case []: []
    case +h <> +t: pieces(10n, fits(h, biarc(h)), h, nodes(t))

def fair(+a: P, +t: P, +to: P) -> Bool:
  +d = psub(to, a)
  +s = F64.abs(dot(d, turn(1.0f64, t)))
  Bool.or(F64.is_le(dot(d, d), F64.mul(F64.mul(2.0f64, flattest()), s)), F64.is_le(s, F64.mul(1.0e-11f64, len(d))))

def fair_bi(w: Bi, +a: P, +t: P, +b: P) -> Bool:
  Bi{+m, +tm, u, v} = w
  Bool.and(fair(a, t, m), fair(m, unit(tm), b))

def fair_to(+a: P, +t: P, +n: Nd) -> Bool:
  Nd{+b, +u} = n
  fair_bi(joint(a, t, b, u), a, t, b)

def tilted(+n: Nd, +w: F64) -> Nd:
  Nd{+p, +t} = n
  Nd{p, unit(lin(1.0f64, t, w, turn(1.0f64, t)))}

def nd_p(n: Nd) -> P:
  Nd{+p, t} = n
  p

def nd_t(n: Nd) -> P:
  Nd{p, +t} = n
  t

def fair_on(u: List<&2, Nd>, +n: Nd) -> Bool:
  match u:
    case +z <> []: fair_to(nd_p(n), nd_t(n), z)
    case _: True{}

def settle(ks: List<&2, F64>, hit: Bool, +cur: Nd, +a: P, +t: P, +n: Nd, +w: F64, +u: List<&2, Nd>) -> Nd:
  match ks:
    case []: Bool.pick(Nd, hit, cur, n)
    case +k <> +rest:
      match hit:
        case True{}: cur
        case False{}:
          +x = tilted(n, F64.mul(k, w))
          settle(rest, Bool.and(fair_to(a, t, x), fair_on(u, x)), x, a, t, n, w, u)

def tries(u: List<&2, Nd>) -> List<&2, F64>:
  match u:
    case []: []
    case n <> t: [0.0f64, 1.0f64, F64.neg(1.0f64), 2.0f64, F64.neg(2.0f64), 3.0f64, F64.neg(3.0f64), 4.0f64, F64.neg(4.0f64)]

def lay(ns: List<&2, Nd>, +a: P, +t: P, +acc: List<&2, F.Seg>) -> List<&2, F.Seg>:
  match ns:
    case []: acc
    case +n <> +u:
      +x = settle(tries(u), False{}, n, a, t, n, F64.div(F64.mul(2.5f64, len(psub(nd_p(n), a))), flattest()), u)
      bi_segs(joint(a, t, nd_p(x), nd_t(x)), lay(u, nd_p(x), nd_t(x), acc))

def walk(hs: List<&2, Hp>, +acc: List<&2, F.Seg>) -> List<&2, F.Seg>:
  match hs:
    case []: acc
    case +h <> +t: lay(nodes(h <> t), hp_a(h), unit(hp_da(h)), acc)

def bunched(ps: List<&2, P>, bad: Bool, +a: P) -> Bool:
  match ps:
    case []: bad
    case +b <> +t: bunched(t, Bool.or(bad, F64.is_lt(len(psub(b, a)), 1.0e-3f64)), b)

def through(+shut: Bool, +ps: List<&2, P>, +acc: List<&2, F.Seg>) -> List<&2, F.Seg>:
  +ks = knots(shut, ps)
  +ds = slopes(60n, ks, zeros(ks))
  +a = hd(ps, zero())
  walk(herm(tl(ps), tl(ds), a, hd(ds, zero())), acc)

def ell_go(n: Nat, +c: P, +e: P, +f: P, +cs: F64, +sn: F64, +a: P, +da: P, +z: P) -> List<&2, Hp>:
  match n:
    case 0n: []
    case 1n+(+m):
      +g = {0.2617993877991494f64 : F64}
      +c1 = F64.sub(F64.mul(cs, 0.9659258262890683f64), F64.mul(sn, 0.25881904510252074f64))
      +s1 = F64.add(F64.mul(sn, 0.9659258262890683f64), F64.mul(cs, 0.25881904510252074f64))
      +b = Bool.pick(P, Nat.is_eq(m, 0n), z, lin(1.0f64, c, 1.0f64, lin(c1, e, s1, f)))
      +db = lin(F64.neg(F64.mul(g, s1)), e, F64.mul(g, c1), f)
      Hp{a, b, da, db} <> ell_go(m, c, e, f, c1, s1, b, db, z)

def ellipse(+c: P, +a: P, +r: F64) -> List<&2, F.Seg>:
  +e = psub(a, c)
  +k = F64.div(r, len(e))
  +f = turn(k, e)
  walk(ell_go(24n, c, e, f, 1.0f64, 0.0f64, a, lin(0.2617993877991494f64, f, 0.0f64, f), a), [])
