import Base
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c06/iv.bend as I
import ../c07/xs.bend as XS

type D4 is Data:
  D4{ l: List<&2, I.I>, r: List<&2, I.I> }

type NP is Data:
  NP{ l: List<&2, I.I>, r: List<&2, I.I> }

type BX is Data:
  BX{ u0: F64, u1: F64, v0: F64, v1: F64, f: List<&2, I.I>, g: List<&2, I.I>, h: List<&2, I.I> }

type CT is Data:
  CT{ f: List<&2, I.I>, g: List<&2, I.I>, h: List<&2, I.I>, dd: I.I, len: F64, p: V.Point, d: V.Dir }

type KR is Data:
  KR{ st: Nat, ku: I.I, kv: I.I }

type SR is Data:
  SR{ ok: Bool, hs: List<&2, XS.Hit> }

def ni(xs: List<&2, I.I>, +k: Nat) -> I.I:
  match xs:
    case []: I.ipt(0.0f64)
    case +x <> +t:
      match k:
        case 0n: x
        case 1n+j: ni(t, j)

def hlf(+a: I.I, +b: I.I) -> I.I:
  I.iscale(I.iadd(a, b), 0.5f64)

def dc4(+c0: I.I, +c1: I.I, +c2: I.I, +c3: I.I) -> D4:
  +a = hlf(c0, c1)
  +b = hlf(c1, c2)
  +c = hlf(c2, c3)
  +d = hlf(a, b)
  +e = hlf(b, c)
  +m = hlf(d, e)
  D4{c0 <> a <> d <> m <> [], m <> e <> c <> c3 <> []}

def d4_l(+x: D4) -> List<&2, I.I>:
  D4{+l, r} = x
  l

def d4_r(+x: D4) -> List<&2, I.I>:
  D4{l, +r} = x
  r

def dcl(+xs: List<&2, I.I>, +o: Nat, +s: Nat) -> D4:
  dc4(ni(xs, o), ni(xs, Nat.add(o, s)), ni(xs, Nat.add(o, Nat.mul(2n, s))), ni(xs, Nat.add(o, Nat.mul(3n, s))))

def split_v(+n: List<&2, I.I>) -> NP:
  +a = dcl(n, 0n, 1n)
  +b = dcl(n, 4n, 1n)
  +c = dcl(n, 8n, 1n)
  +d = dcl(n, 12n, 1n)
  NP{List.append(&2, I.I, d4_l(a), List.append(&2, I.I, d4_l(b), List.append(&2, I.I, d4_l(c), d4_l(d)))),
    List.append(&2, I.I, d4_r(a), List.append(&2, I.I, d4_r(b), List.append(&2, I.I, d4_r(c), d4_r(d))))}

def rows4(+c0: List<&2, I.I>, +c1: List<&2, I.I>, +c2: List<&2, I.I>, +c3: List<&2, I.I>, +i: Nat) -> List<&2, I.I>:
  ni(c0, i) <> ni(c1, i) <> ni(c2, i) <> ni(c3, i) <> []

def tr4(+c0: List<&2, I.I>, +c1: List<&2, I.I>, +c2: List<&2, I.I>, +c3: List<&2, I.I>) -> List<&2, I.I>:
  List.append(&2, I.I, rows4(c0, c1, c2, c3, 0n), List.append(&2, I.I, rows4(c0, c1, c2, c3, 1n),
    List.append(&2, I.I, rows4(c0, c1, c2, c3, 2n), rows4(c0, c1, c2, c3, 3n))))

def split_u(+n: List<&2, I.I>) -> NP:
  +a = dcl(n, 0n, 4n)
  +b = dcl(n, 1n, 4n)
  +c = dcl(n, 2n, 4n)
  +d = dcl(n, 3n, 4n)
  NP{tr4(d4_l(a), d4_l(b), d4_l(c), d4_l(d)), tr4(d4_r(a), d4_r(b), d4_r(c), d4_r(d))}

def np_l(+x: NP) -> List<&2, I.I>:
  NP{+l, r} = x
  l

def np_r(+x: NP) -> List<&2, I.I>:
  NP{l, +r} = x
  r

def rng(xs: List<&2, I.I>, +acc: I.I) -> I.I:
  match xs:
    case []: acc
    case +x <> +t: rng(t, I.ihull(acc, x))

def hull(+xs: List<&2, I.I>) -> I.I:
  rng(xs, ni(xs, 0n))

def has0(+a: I.I) -> Bool:
  Bool.and(F64.is_le(I.i_lo(a), 0.0f64), F64.is_le(0.0f64, I.i_hi(a)))

def du_go(+n: List<&2, I.I>, +k: Nat, +s: Nat, +acc: I.I) -> I.I:
  I.ihull(acc, I.iscale(I.isub(ni(n, Nat.add(k, s)), ni(n, k)), 3.0f64))

def dv_rng(+n: List<&2, I.I>) -> I.I:
  +a = du_go(n, 0n, 1n, du_go(n, 1n, 1n, du_go(n, 2n, 1n, I.iscale(I.isub(ni(n, 1n), ni(n, 0n)), 3.0f64))))
  +b = du_go(n, 4n, 1n, du_go(n, 5n, 1n, du_go(n, 6n, 1n, a)))
  +c = du_go(n, 8n, 1n, du_go(n, 9n, 1n, du_go(n, 10n, 1n, b)))
  du_go(n, 12n, 1n, du_go(n, 13n, 1n, du_go(n, 14n, 1n, c)))

def du_rng(+n: List<&2, I.I>) -> I.I:
  +a = du_go(n, 0n, 4n, du_go(n, 1n, 4n, du_go(n, 2n, 4n, du_go(n, 3n, 4n, I.iscale(I.isub(ni(n, 4n), ni(n, 0n)), 3.0f64)))))
  +b = du_go(n, 4n, 4n, du_go(n, 5n, 4n, du_go(n, 6n, 4n, du_go(n, 7n, 4n, a))))
  du_go(n, 8n, 4n, du_go(n, 9n, 4n, du_go(n, 10n, 4n, du_go(n, 11n, 4n, b))))

def b3(+x: I.I) -> List<&2, I.I>:
  +y = I.isub(I.ipt(1.0f64), x)
  I.imul(y, I.imul(y, y)) <> I.iscale(I.imul(x, I.imul(y, y)), 3.0f64) <> I.iscale(I.imul(I.imul(x, x), y), 3.0f64) <> I.imul(x, I.imul(x, x)) <> []

def db3(+x: I.I) -> List<&2, I.I>:
  +y = I.isub(I.ipt(1.0f64), x)
  +xy = I.imul(x, y)
  I.iscale(I.imul(y, y), F64.neg(3.0f64)) <> I.isub(I.iscale(I.imul(y, y), 3.0f64), I.iscale(xy, 6.0f64)) <>
    I.isub(I.iscale(xy, 6.0f64), I.iscale(I.imul(x, x), 3.0f64)) <> I.iscale(I.imul(x, x), 3.0f64) <> []

def ev_row(+n: List<&2, I.I>, +i: Nat, +bv: List<&2, I.I>) -> I.I:
  +k = Nat.mul(4n, i)
  I.iadd(I.iadd(I.imul(ni(n, k), ni(bv, 0n)), I.imul(ni(n, Nat.add(k, 1n)), ni(bv, 1n))),
    I.iadd(I.imul(ni(n, Nat.add(k, 2n)), ni(bv, 2n)), I.imul(ni(n, Nat.add(k, 3n)), ni(bv, 3n))))

def ev(+n: List<&2, I.I>, +bu: List<&2, I.I>, +bv: List<&2, I.I>) -> I.I:
  I.iadd(I.iadd(I.imul(ni(bu, 0n), ev_row(n, 0n, bv)), I.imul(ni(bu, 1n), ev_row(n, 1n, bv))),
    I.iadd(I.imul(ni(bu, 2n), ev_row(n, 2n, bv)), I.imul(ni(bu, 3n), ev_row(n, 3n, bv))))

def ct_f(+c: CT) -> List<&2, I.I>:
  CT{+f, g, h, dd, len, p, d} = c
  f

def ct_g(+c: CT) -> List<&2, I.I>:
  CT{f, +g, h, dd, len, p, d} = c
  g

def ct_h(+c: CT) -> List<&2, I.I>:
  CT{f, g, +h, dd, len, p, d} = c
  h

def ct_dd(+c: CT) -> I.I:
  CT{f, g, h, +dd, len, p, d} = c
  dd

def ct_len(+c: CT) -> F64:
  CT{f, g, h, dd, +len, p, d} = c
  len

def ct_p(+c: CT) -> V.Point:
  CT{f, g, h, dd, len, +p, d} = c
  p

def ct_d(+c: CT) -> V.Dir:
  CT{f, g, h, dd, len, p, +d} = c
  d

def inner(+k: I.I, +x: I.I) -> Bool:
  Bool.and(F64.is_lt(I.i_lo(x), I.i_lo(k)), F64.is_lt(I.i_hi(k), I.i_hi(x)))

def apart(+k: I.I, +x: I.I) -> Bool:
  Bool.or(F64.is_lt(I.i_hi(k), I.i_lo(x)), F64.is_lt(I.i_hi(x), I.i_lo(k)))

type YM is Data:
  YM{ ok: Bool, a: F64, b: F64, c: F64, d: F64 }

def ym_of(+a: F64, +b: F64, +c: F64, +d: F64) -> YM:
  +det = F64.sub(F64.mul(a, d), F64.mul(b, c))
  +good = Bool.and(F64.is_lt(0.0f64, F64.abs(det)), F64.is_lt(F64.abs(det), 1.0e300f64))
  +sd = Bool.pick(F64, good, det, 1.0f64)
  YM{good, F64.div(d, sd), F64.neg(F64.div(b, sd)), F64.neg(F64.div(c, sd)), F64.div(a, sd)}

def ym_ok(+y: YM) -> Bool:
  YM{+ok, a, b, c, d} = y
  ok

def ym_a(+y: YM) -> I.I:
  YM{ok, +a, b, c, d} = y
  I.ipt(a)

def ym_b(+y: YM) -> I.I:
  YM{ok, a, +b, c, d} = y
  I.ipt(b)

def ym_c(+y: YM) -> I.I:
  YM{ok, a, b, +c, d} = y
  I.ipt(c)

def ym_d(+y: YM) -> I.I:
  YM{ok, a, b, c, +d} = y
  I.ipt(d)

def lin2(+p: I.I, +x: I.I, +q: I.I, +y: I.I) -> I.I:
  I.iadd(I.imul(p, x), I.imul(q, y))

def krow(+m: F64, +p: I.I, +q: I.I, +f0: I.I, +g0: I.I, +j0: I.I, +j1: I.I, +k0: I.I, +k1: I.I, +e0: F64, +e1: F64, +du: I.I, +dv: I.I) -> I.I:
  I.iadd(I.isub(I.ipt(m), lin2(p, f0, q, g0)),
    I.iadd(I.imul(I.isub(I.ipt(e0), lin2(p, j0, q, k0)), du), I.imul(I.isub(I.ipt(e1), lin2(p, j1, q, k1)), dv)))

def kr_of(+good: Bool, +ku: I.I, +kv: I.I, +xu: I.I, +xv: I.I) -> KR:
  KR{Bool.pick(Nat, Bool.not(good), 2n, Bool.pick(Nat, Bool.or(apart(ku, xu), apart(kv, xv)), 0n,
    Bool.pick(Nat, Bool.and(inner(ku, xu), inner(kv, xv)), 1n, 2n))), ku, kv}

def kraw_y(+y: YM, +xu: I.I, +xv: I.I, +f0: I.I, +g0: I.I, +j00: I.I, +j01: I.I, +j10: I.I, +j11: I.I) -> KR:
  +du = I.isub(xu, I.ipt(I.imid(xu)))
  +dv = I.isub(xv, I.ipt(I.imid(xv)))
  kr_of(ym_ok(y), krow(I.imid(xu), ym_a(y), ym_b(y), f0, g0, j00, j01, j10, j11, 1.0f64, 0.0f64, du, dv),
    krow(I.imid(xv), ym_c(y), ym_d(y), f0, g0, j00, j01, j10, j11, 0.0f64, 1.0f64, du, dv), xu, xv)

def kraw(+xu: I.I, +xv: I.I, +f0: I.I, +g0: I.I, +j00: I.I, +j01: I.I, +j10: I.I, +j11: I.I) -> KR:
  kraw_y(ym_of(I.imid(j00), I.imid(j01), I.imid(j10), I.imid(j11)), xu, xv, f0, g0, j00, j01, j10, j11)

def kr_st(+k: KR) -> Nat:
  KR{+st, ku, kv} = k
  st

type NW is Data:
  NW{ u: F64, v: F64 }

def nw_u(+w: NW) -> F64:
  NW{+u, v} = w
  u

def nw_v(+w: NW) -> F64:
  NW{u, +v} = w
  v

def clampf(+x: F64, +lo: F64, +hi: F64) -> F64:
  F64.max(lo, F64.min(hi, x))

type FJ is Data:
  FJ{ f: F64, g: F64, a: F64, b: F64, c: F64, e: F64 }

def fj_at(+c: CT, +bu: List<&2, I.I>, +bv: List<&2, I.I>, +du: List<&2, I.I>, +dv: List<&2, I.I>) -> FJ:
  FJ{I.imid(ev(ct_f(c), bu, bv)), I.imid(ev(ct_g(c), bu, bv)), I.imid(ev(ct_f(c), du, bv)), I.imid(ev(ct_f(c), bu, dv)),
    I.imid(ev(ct_g(c), du, bv)), I.imid(ev(ct_g(c), bu, dv))}

def nstep_fj(+j: FJ, +u: F64, +v: F64, +lo_u: F64, +hi_u: F64, +lo_v: F64, +hi_v: F64) -> NW:
  FJ{+f, +g, +a, +b, +c, +e} = j
  +det = F64.sub(F64.mul(a, e), F64.mul(b, c))
  +sd = Bool.pick(F64, F64.is_lt(0.0f64, F64.abs(det)), det, 1.0f64)
  NW{clampf(F64.sub(u, F64.div(F64.sub(F64.mul(e, f), F64.mul(b, g)), sd)), lo_u, hi_u), clampf(F64.sub(v, F64.div(F64.sub(F64.mul(a, g), F64.mul(c, f)), sd)), lo_v, hi_v)}

def nstep(+c: CT, +u: F64, +v: F64, +lo_u: F64, +hi_u: F64, +lo_v: F64, +hi_v: F64) -> NW:
  nstep_fj(fj_at(c, b3(I.ipt(u)), b3(I.ipt(v)), db3(I.ipt(u)), db3(I.ipt(v))), u, v, lo_u, hi_u, lo_v, hi_v)

def newton_w(n: Nat, +c: CT, +w: NW, +lo_u: F64, +hi_u: F64, +lo_v: F64, +hi_v: F64) -> NW:
  match n:
    case 0n: w
    case 1n+k: newton_w(k, c, nstep(c, nw_u(w), nw_v(w), lo_u, hi_u, lo_v, hi_v), lo_u, hi_u, lo_v, hi_v)

def newton(+n: Nat, +c: CT, +u: F64, +v: F64, +lo_u: F64, +hi_u: F64, +lo_v: F64, +hi_v: F64) -> NW:
  newton_w(n, c, NW{u, v}, lo_u, hi_u, lo_v, hi_v)

def bx_kr(+c: CT, +b: BX) -> KR:
  BX{+u0, +u1, +v0, +v1, +f, +g, h} = b
  +wu = F64.sub(u1, u0)
  +wv = F64.sub(v1, v0)
  +xu = {I.I{u0, u1} : I.I}
  +xv = {I.I{v0, v1} : I.I}
  +bu = b3(I.ipt(I.imid(xu)))
  +bv = b3(I.ipt(I.imid(xv)))
  kraw(xu, xv, ev(ct_f(c), bu, bv), ev(ct_g(c), bu, bv), I.iscale(du_rng(f), F64.div(1.0f64, wu)), I.iscale(dv_rng(f), F64.div(1.0f64, wv)),
    I.iscale(du_rng(g), F64.div(1.0f64, wu)), I.iscale(dv_rng(g), F64.div(1.0f64, wv)))

def tiny_kr(+c: CT, +xu: I.I, +xv: I.I) -> KR:
  +bu = b3(xu)
  +bv = b3(xv)
  +du = db3(xu)
  +dv = db3(xv)
  +pu = b3(I.ipt(I.imid(xu)))
  +pv = b3(I.ipt(I.imid(xv)))
  kraw(xu, xv, ev(ct_f(c), pu, pv), ev(ct_g(c), pu, pv), ev(ct_f(c), du, bv), ev(ct_f(c), bu, dv), ev(ct_g(c), du, bv), ev(ct_g(c), bu, dv))

def t_of(+c: CT, +xu: I.I, +xv: I.I) -> I.I:
  I.idiv(ev(ct_h(c), b3(xu), b3(xv)), ct_dd(c))

def pbox(+c: CT, +t: I.I) -> List<&2, I.I>:
  +p = ct_p(c)
  +d = ct_d(c)
  I.iadd(I.ipt(V.pt_x(p)), I.iscale(t, V.dr_x(d))) <> I.iadd(I.ipt(V.pt_y(p)), I.iscale(t, V.dr_y(d))) <> I.iadd(I.ipt(V.pt_z(p)), I.iscale(t, V.dr_z(d))) <> []

def sr_add(+h: XS.Hit, +s: SR) -> SR:
  SR{+ok, +hs} = s
  SR{ok, h <> hs}

def sr_bad(+s: SR) -> SR:
  SR{ok, +hs} = s
  SR{False{}, hs}

def root_go(ok: Bool, +c: CT, +xu: I.I, +xv: I.I, +acc: SR) -> SR:
  match ok:
    case True{}:
      +t = t_of(c, xu, xv)
      Bool.pick(SR, Bool.or(F64.is_lt(I.i_hi(t), 0.0f64), F64.is_lt(ct_len(c), I.i_lo(t))), acc,
        Bool.pick(SR, Bool.and(F64.is_le(0.0f64, I.i_lo(t)), F64.is_le(I.i_hi(t), ct_len(c))), sr_add(XS.H_pt{t, xu, pbox(c, t), 0u64}, acc), sr_bad(acc)))
    case False{}: sr_bad(acc)

def root(+c: CT, +b: BX, +acc: SR) -> SR:
  BX{+u0, +u1, +v0, +v1, f, g, h} = b
  +w = newton(40n, c, F64.mul(0.5f64, F64.add(u0, u1)), F64.mul(0.5f64, F64.add(v0, v1)), u0, u1, v0, v1)
  +eu = F64.mul(1.0e-9f64, F64.max(F64.sub(u1, u0), 1.0e-6f64))
  +ev_ = F64.mul(1.0e-9f64, F64.max(F64.sub(v1, v0), 1.0e-6f64))
  +xu = {I.I{F64.max(u0, F64.sub(nw_u(w), eu)), F64.min(u1, F64.add(nw_u(w), eu))} : I.I}
  +xv = {I.I{F64.max(v0, F64.sub(nw_v(w), ev_)), F64.min(v1, F64.add(nw_v(w), ev_))} : I.I}
  root_go(Nat.is_eq(kr_st(tiny_kr(c, xu, xv)), 1n), c, xu, xv, acc)

def bx_split(+c: CT, +b: BX) -> List<&2, BX>:
  BX{+u0, +u1, +v0, +v1, +f, +g, +h} = b
  +um = F64.mul(0.5f64, F64.add(u0, u1))
  +vm = F64.mul(0.5f64, F64.add(v0, v1))
  +su = F64.is_le(F64.sub(v1, v0), F64.sub(u1, u0))
  +fu = split_u(f)
  +gu = split_u(g)
  +hu = split_u(h)
  +fv = split_v(f)
  +gv = split_v(g)
  +hv = split_v(h)
  Bool.pick(List<&2, BX>, su,
    BX{u0, um, v0, v1, np_l(fu), np_l(gu), np_l(hu)} <> BX{um, u1, v0, v1, np_r(fu), np_r(gu), np_r(hu)} <> [],
    BX{u0, u1, v0, vm, np_l(fv), np_l(gv), np_l(hv)} <> BX{u0, u1, vm, v1, np_r(fv), np_r(gv), np_r(hv)} <> [])

def bx_out(+c: CT, +b: BX) -> Bool:
  BX{u0, u1, v0, v1, +f, +g, +h} = b
  +t = I.idiv(hull(h), ct_dd(c))
  Bool.or(Bool.or(Bool.not(has0(hull(f))), Bool.not(has0(hull(g)))), Bool.or(F64.is_lt(I.i_hi(t), 0.0f64), F64.is_lt(ct_len(c), I.i_lo(t))))

def bx_go(out: Bool, +c: CT, +b: BX) -> Nat:
  match out:
    case True{}: 0n
    case False{}: kr_st(bx_kr(c, b))

def bx_code(+c: CT, +b: BX) -> Nat:
  bx_go(bx_out(c, b), c, b)

def kids(sp: Bool, +c: CT, +b: BX) -> List<&2, BX>:
  match sp:
    case True{}: bx_split(c, b)
    case False{}: []

def hit(rt: Bool, +c: CT, +b: BX, +acc: SR) -> SR:
  match rt:
    case True{}: root(c, b, acc)
    case False{}: acc

def srch(n: Nat, +c: CT, bs: List<&2, BX>, +acc: SR) -> SR:
  match n:
    case 0n:
      match bs:
        case []: acc
        case +b <> +t: sr_bad(acc)
    case 1n+k:
      match bs:
        case []: acc
        case +b <> +t:
          +code = bx_code(c, b)
          srch(k, c, List.append(&2, BX, kids(Nat.is_eq(code, 2n), c, b), t), hit(Nat.is_eq(code, 1n), c, b, acc))

def net(+ps: List<&2, V.Point>, +a: V.Dir, +p: V.Point) -> List<&2, I.I>:
  match ps:
    case []: []
    case +q <> +t:
      I.iadd(I.iadd(I.imul(I.ipt(V.dr_x(a)), I.isub(I.ipt(V.pt_x(q)), I.ipt(V.pt_x(p)))), I.imul(I.ipt(V.dr_y(a)), I.isub(I.ipt(V.pt_y(q)), I.ipt(V.pt_y(p))))),
        I.imul(I.ipt(V.dr_z(a)), I.isub(I.ipt(V.pt_z(q)), I.ipt(V.pt_z(p))))) <> net(t, a, p)

def pts(+b: G.BezP) -> List<&2, V.Point>:
  G.Bp{+p00, +p01, +p02, +p03, +p10, +p11, +p12, +p13, +p20, +p21, +p22, +p23, +p30, +p31, +p32, +p33} = b
  p00 <> p01 <> p02 <> p03 <> p10 <> p11 <> p12 <> p13 <> p20 <> p21 <> p22 <> p23 <> p30 <> p31 <> p32 <> p33 <> []

def crs(+a: V.Dir, +b: V.Dir) -> V.Dir:
  V.Dr{F64.sub(F64.mul(V.dr_y(a), V.dr_z(b)), F64.mul(V.dr_z(a), V.dr_y(b))), F64.sub(F64.mul(V.dr_z(a), V.dr_x(b)), F64.mul(V.dr_x(a), V.dr_z(b))),
    F64.sub(F64.mul(V.dr_x(a), V.dr_y(b)), F64.mul(V.dr_y(a), V.dr_x(b)))}

def axis_of(+d: V.Dir) -> V.Dir:
  +x = F64.abs(V.dr_x(d))
  +y = F64.abs(V.dr_y(d))
  +z = F64.abs(V.dr_z(d))
  Bool.pick(V.Dir, Bool.and(F64.is_le(x, y), F64.is_le(x, z)), V.Dr{1.0f64, 0.0f64, 0.0f64},
    Bool.pick(V.Dir, F64.is_le(y, z), V.Dr{0.0f64, 1.0f64, 0.0f64}, V.Dr{0.0f64, 0.0f64, 1.0f64}))

def on_axis(+d: V.Dir) -> Bool:
  Bool.and(F64.is_eq(V.dr_y(d), 0.0f64), F64.is_eq(V.dr_z(d), 0.0f64))

def ray_bp(+b: G.BezP, +p: V.Point, +d: V.Dir, +len: F64, +fuel: Nat) -> SR:
  +ps = pts(b)
  +ax = on_axis(d)
  +a = Bool.pick(V.Dir, ax, V.Dr{0.0f64, 1.0f64, 0.0f64}, crs(d, axis_of(d)))
  +e = Bool.pick(V.Dir, ax, V.Dr{0.0f64, 0.0f64, 1.0f64}, crs(d, a))
  +dd = I.iadd(I.iadd(I.isq(I.ipt(V.dr_x(d))), I.isq(I.ipt(V.dr_y(d)))), I.isq(I.ipt(V.dr_z(d))))
  +f = net(ps, a, p)
  +g = net(ps, e, p)
  +h = net(ps, d, p)
  +c = {CT{f, g, h, dd, len, p, d} : CT}
  srch(fuel, c, BX{0.0f64, 1.0f64, 0.0f64, 1.0f64, f, g, h} <> [], SR{True{}, []})

def sr_ok(+s: SR) -> Bool:
  SR{+ok, hs} = s
  ok

def sr_hs(+s: SR) -> List<&2, XS.Hit>:
  SR{ok, +hs} = s
  hs
