import Base
import ../c00/types.bend as T
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c06/iv.bend as I
import ../base/ex.bend as E
import ./ivx.bend as X
import ./rb.bend as R
import ./im.bend as M
import ./poly.bend as P
import ./eng.bend as N
import ../base/par.bend as B

type Hit is Data:
  H_pt{ s: I.I, t: I.I, p: List<&2, I.I>, cls: U64 }
  H_ov{ s: I.I, t: I.I }
  H_un{ s: I.I, t: I.I, p: List<&2, I.I> }
  H_no{ why: String }

type Df is Data:
  Df{ es: List<&2, E.Ex>, m: Nat }

type Pn is Data:
  Pn{ o: V.Point, n: List<&2, E.Ex>, ok: Bool }

def dom_i(d: G.Dom) -> I.I:
  G.Dom{lo, hi} = d
  I.I{lo, hi}

def dlo(d: G.Dom) -> F64:
  G.Dom{lo, hi} = d
  lo

def dhi(d: G.Dom) -> F64:
  G.Dom{lo, hi} = d
  hi

def gv_cv(g: G.GVal, +d: G.Dom) -> Maybe<&2, R.Cv>:
  match g:
    case G.GV_ln{l}:
      G.Ln{p, v} = l
      Some{R.cv_line(p, v, dlo(d), dhi(d))}
    case G.GV_cc{c}:
      G.Cc{o, u, v, r} = c
      Some{R.cv_circle(o, u, v, r, dlo(d), dhi(d))}
    case G.GV_bz{b}:
      G.Bz{p0, p1, p2, p3} = b
      Some{R.cv_bez([p0, p1, p2, p3], dlo(d), dhi(d))}
    case G.GV_rq{q}:
      G.Rq{p0, p1, p2, w0, w1, w2} = q
      Some{R.cv_rat([p0, p1, p2], [w0, w1, w2], dlo(d), dhi(d))}
    case _: None{}

def gv_xc(g: G.GVal) -> Maybe<&2, P.Xc>:
  match g:
    case G.GV_ln{l}:
      G.Ln{p, v} = l
      Some{P.xc_line(p, v)}
    case G.GV_cc{c}:
      G.Cc{o, u, v, r} = c
      Some{P.xc_circle(o, u, v, r)}
    case G.GV_bz{b}:
      G.Bz{p0, p1, p2, p3} = b
      Some{P.xc_bez(p0, p1, p2, p3)}
    case G.GV_rq{q}:
      G.Rq{p0, p1, p2, w0, w1, w2} = q
      Some{P.xc_rq(p0, p1, p2, w0, w1, w2)}
    case _: None{}

type E3 is Data:
  E3{ x: E.Ex, y: E.Ex, z: E.Ex }

def pd_x(a: V.Point, b: V.Point) -> E.Ex:
  V.Pt{ax, ay, az} = a
  V.Pt{bx, by, bz} = b
  E.ex_dif(bx, ax)

def pd_y(a: V.Point, b: V.Point) -> E.Ex:
  V.Pt{ax, ay, az} = a
  V.Pt{bx, by, bz} = b
  E.ex_dif(by, ay)

def pd_z(a: V.Point, b: V.Point) -> E.Ex:
  V.Pt{ax, ay, az} = a
  V.Pt{bx, by, bz} = b
  E.ex_dif(bz, az)

def bp_nrm(+a: V.Point, +b: V.Point, +c: V.Point) -> E3:
  +ux = pd_x(a, b)
  +uy = pd_y(a, b)
  +uz = pd_z(a, b)
  +vx = pd_x(a, c)
  +vy = pd_y(a, c)
  +vz = pd_z(a, c)
  E3{E.ex_sub(E.ex_mul(uy, vz), E.ex_mul(uz, vy)), E.ex_sub(E.ex_mul(uz, vx), E.ex_mul(ux, vz)),
    E.ex_sub(E.ex_mul(ux, vy), E.ex_mul(uy, vx))}

def sgn_zero(s: B.Sgn) -> Bool:
  match s:
    case B.Sz{}: True{}
    case _: False{}

def e3_zero(n: E3) -> Bool:
  E3{x, y, z} = n
  Bool.and(sgn_zero(E.ex_sign(x)), Bool.and(sgn_zero(E.ex_sign(y)), sgn_zero(E.ex_sign(z))))

def dot_ex(+nx: E.Ex, +ny: E.Ex, +nz: E.Ex, +dx: E.Ex, +dy: E.Ex, +dz: E.Ex) -> E.Ex:
  E.ex_add(E.ex_add(E.ex_mul(nx, dx), E.ex_mul(ny, dy)), E.ex_mul(nz, dz))

def e3_x(n: E3) -> E.Ex:
  E3{x, y, z} = n
  x

def e3_y(n: E3) -> E.Ex:
  E3{x, y, z} = n
  y

def e3_z(n: E3) -> E.Ex:
  E3{x, y, z} = n
  z

def bp_copl(+n: E3, +a: V.Point, +p: V.Point) -> Bool:
  sgn_zero(E.ex_sign(dot_ex(e3_x(n), e3_y(n), e3_z(n), pd_x(a, p), pd_y(a, p), pd_z(a, p))))

def bp_all_copl_zz(ps: List<&2, V.Point>, zz: Bool, +n: E3, +a: V.Point) -> Bool:
  match ps:
    case []: zz
    case p <> t:
      match zz:
        case False{}: False{}
        case True{}: bp_all_copl_zz(t, bp_copl(n, a, p), n, a)

def bp_all_copl(+n: E3, +a: V.Point, ps: List<&2, V.Point>) -> Bool:
  bp_all_copl_zz(ps, True{}, n, a)

def bp_try_go(+ok: Bool, +n: E3) -> Maybe<&2, E3>:
  match ok:
    case True{}: Some{n}
    case False{}: None{}

def bp_try(+a: V.Point, +b: V.Point, +c: V.Point, +ps: List<&2, V.Point>) -> Maybe<&2, E3>:
  +n = bp_nrm(a, b, c)
  bp_try_go(Bool.and(Bool.not(e3_zero(n)), bp_all_copl(n, a, ps)), n)

def bp_pick4(m3: Maybe<&2, E3>, +a: V.Point, +b: V.Point, +c: V.Point, +ps: List<&2, V.Point>) -> Maybe<&2, E3>:
  match m3:
    case Some{n}: Some{n}
    case None{}: bp_try(a, b, c, ps)

def bp_pick3(m2: Maybe<&2, E3>, +p00: V.Point, +p03: V.Point, +p30: V.Point, +p33: V.Point,
    +ps: List<&2, V.Point>) -> Maybe<&2, E3>:
  match m2:
    case Some{n}: Some{n}
    case None{}: bp_pick4(bp_try(p00, p33, p30, ps), p03, p33, p30, ps)

def bp_pick2(m1: Maybe<&2, E3>, +p00: V.Point, +p03: V.Point, +p30: V.Point, +p33: V.Point,
    +ps: List<&2, V.Point>) -> Maybe<&2, E3>:
  match m1:
    case Some{n}: Some{n}
    case None{}: bp_pick3(bp_try(p00, p03, p33, ps), p00, p03, p30, p33, ps)

def bp_pick(+p00: V.Point, +p03: V.Point, +p30: V.Point, +p33: V.Point, +ps: List<&2, V.Point>) -> Maybe<&2, E3>:
  bp_pick2(bp_try(p00, p03, p30, ps), p00, p03, p30, p33, ps)

def bp_mk(+n: E3, +o: V.Point) -> M.Im:
  E3{nx, ny, nz} = n
  M.M_pl{M.p3(o), [I.of_ex(nx), I.of_ex(ny), I.of_ex(nz)]}

def bp_fin(m: Maybe<&2, E3>, +o: V.Point) -> Maybe<&2, M.Im>:
  match m:
    case None{}: None{}
    case Some{n}: Some{bp_mk(n, o)}

type BpN is Data:
  BpN{ n: Maybe<&2, E3>, o: V.Point }

def bp_n(+b: G.BezP) -> BpN:
  G.Bp{+p00, p01, p02, +p03, p10, p11, p12, p13, p20, p21, p22, p23, +p30, p31, p32, +p33} = b
  BpN{bp_pick(p00, p03, p30, p33, [p00, p01, p02, p03, p10, p11, p12, p13, p20, p21, p22, p23, p30,
    p31, p32, p33]), p00}

def bp_im_of(k: BpN) -> Maybe<&2, M.Im>:
  BpN{n, o} = k
  bp_fin(n, o)

def bp_im_opt(+b: G.BezP) -> Maybe<&2, M.Im>:
  bp_im_of(bp_n(b))

def bp_xs_fin(m: Maybe<&2, E3>, +o: V.Point) -> Maybe<&2, P.Xs>:
  match m:
    case None{}: None{}
    case Some{n}:
      E3{nx, ny, nz} = n
      Some{P.X_pl{o, [nx, ny, nz]}}

def bp_xs_of(k: BpN) -> Maybe<&2, P.Xs>:
  BpN{n, o} = k
  bp_xs_fin(n, o)

def bp_xs(+b: G.BezP) -> Maybe<&2, P.Xs>:
  bp_xs_of(bp_n(b))

def xs_yes(s: P.Xs) -> Bool:
  match s:
    case _: True{}

def xs_is(m: Maybe<&2, P.Xs>) -> Bool:
  match m:
    case None{}: False{}
    case Some{s}: xs_yes(s)

def gv_im(g: G.GVal) -> Maybe<&2, M.Im>:
  match g:
    case G.GV_bp{w}: bp_im_opt(w)
    case G.GV_pl{w}:
      G.Pl{o, u, v} = w
      Some{M.im_plane(o, u, v)}
    case G.GV_sp{w}:
      G.Sp{c, r} = w
      Some{M.im_sphere(c, r)}
    case G.GV_cy{w}:
      G.Cy{o, a, r} = w
      Some{M.im_cyl(o, a, r)}
    case G.GV_co{w}:
      G.Co{o, a, k} = w
      Some{M.im_cone(o, a, k)}
    case G.GV_to{w}:
      G.To{o, a, bigr, r} = w
      Some{M.im_torus(o, a, bigr, r)}
    case _: None{}

def gv_xs(g: G.GVal) -> Maybe<&2, P.Xs>:
  match g:
    case G.GV_bp{w}: bp_xs(w)
    case G.GV_pl{w}:
      G.Pl{o, u, v} = w
      Some{P.xs_plane(o, u, v)}
    case G.GV_sp{w}:
      G.Sp{c, +r} = w
      Some{P.X_sp{c, E.ex_mul(E.ex_of(r), E.ex_of(r))}}
    case G.GV_cy{w}:
      G.Cy{o, a, r} = w
      Some{P.X_cy{o, a, r}}
    case G.GV_co{w}:
      G.Co{o, a, k} = w
      Some{P.X_co{o, a, k}}
    case G.GV_to{w}:
      G.To{o, a, bigr, r} = w
      Some{P.X_to{o, a, bigr, r}}
    case _: None{}

def gv_xs_is(+g: G.GVal) -> Bool:
  xs_is(gv_xs(g))

def is_closed(g: G.GVal, +d: G.Dom) -> Bool:
  match g:
    case G.GV_cc{c}: Bool.and(F64.is_eq(dlo(d), F64.neg(1.0f64)), F64.is_eq(dhi(d), 1.0f64))
    case _: False{}

def merge1(rs: List<&2, I.I>, +cur: I.I, +open: Bool) -> List<&2, I.I>:
  match rs:
    case []: Bool.pick(List<&2, I.I>, open, [cur], [])
    case +r <> t:
      +j = Bool.and(open, F64.is_le(I.i_lo(r), I.i_hi(cur)))
      +rest = merge1(t, Bool.pick(I.I, j, I.ihull(cur, r), r), True{})
      Bool.pick(List<&2, I.I>, Bool.or(j, Bool.not(open)), rest, cur <> rest)

def un1(rs: List<&2, N.Res>) -> List<&2, I.I>:
  match rs:
    case []: []
    case r <> +t:
      match r:
        case N.R_un{x}: X.vn(x, 0n) <> un1(t)
        case _: un1(t)

def pts_of(rs: List<&2, N.Res>) -> List<&2, List<&2, I.I>>:
  match rs:
    case []: []
    case r <> +t:
      match r:
        case N.R_pt{x}: x <> pts_of(t)
        case _: pts_of(t)

def dup_step(sub: Bool, +k: List<&2, I.I>, +b: List<&2, I.I>) -> U64:
  match sub:
    case True{}: 1u64
    case False{}: Bool.pick(U64, X.vdisj(k, b), 0u64, 2u64)

def dup_in_zz(ks: List<&2, List<&2, I.I>>, st: U64, +b: List<&2, I.I>) -> U64:
  match ks:
    case []: st
    case +k <> t:
      match st:
        case 0u64: dup_in_zz(t, dup_step(X.vsub_of(k, b), k, b), b)
        case _: st

def dup_in(ks: List<&2, List<&2, I.I>>, +b: List<&2, I.I>) -> U64:
  dup_in_zz(ks, 0u64, b)

def rescue(+p: N.Pb, +u: List<&2, I.I>) -> List<&2, I.I>:
  N.refine(12n, p, X.vinfl(u, 1.0f64))

def rescued(+p: N.Pb, +u: List<&2, I.I>) -> Bool:
  +b = X.vinfl(u, 1.0f64)
  X.vin(N.kraw(p, b, N.pb_j(p, b), N.pb_n(p)), b)

def dom01() -> I.I:
  I.I{0.0f64, 1.0f64}

def side_ok(s: M.Im, +p: List<&2, I.I>) -> U64:
  +v = M.im_side(s, p)
  Bool.pick(U64, F64.is_le(0.0f64, I.i_lo(v)), 0u64, Bool.pick(U64, F64.is_lt(I.i_hi(v), 0.0f64), 1u64, 2u64))

def seam_go(hs: List<&2, Hit>, +first: Bool) -> List<&2, Hit>:
  match hs:
    case []: []
    case +h <> +t:
      match h:
        case H_pt{+s, +tt, +p, +cls}:
          +k = U64.and(cls, 31u64)
          +rest = seam_go(t, first)
          Bool.pick(List<&2, Hit>, U64.is_eq(k, 2u64), rest,
            Bool.pick(List<&2, Hit>, U64.is_eq(k, 1u64), H_pt{s, tt, p, U64.add(16u64, U64.sub(cls, k))} <> rest, H_pt{s, tt, p, cls} <> rest))
        case _: h <> seam_go(t, first)

def hit_is_cls(h: Hit, +c: U64) -> Bool:
  match h:
    case H_pt{s, tt, p, cls}: U64.is_eq(U64.and(cls, 31u64), c)
    case _: False{}

def has_cls_zz(hs: List<&2, Hit>, zz: Bool, +c: U64) -> Bool:
  match hs:
    case []: zz
    case h <> +t:
      match zz:
        case True{}: True{}
        case False{}: has_cls_zz(t, hit_is_cls(h, c), c)

def has_cls(hs: List<&2, Hit>, +c: U64) -> Bool:
  has_cls_zz(hs, False{}, c)

def seam(+hs: List<&2, Hit>, closed: Bool) -> List<&2, Hit>:
  Bool.pick(List<&2, Hit>, Bool.and(closed, Bool.and(has_cls(hs, 1u64), has_cls(hs, 2u64))), seam_go(hs, True{}), hs)

def exl(es: List<&2, E.Ex>) -> List<&2, I.I>:
  match es:
    case []: []
    case e <> t: I.of_ex(e) <> exl(t)

def bern(+es: List<&2, E.Ex>, +lo: F64, +hi: F64) -> List<&2, I.I>:
  R.p2b(R.tshift(exl(es), lo, hi))

def mk_h(+h: List<&2, I.I>, +e: List<&2, E.Ex>, +a: F64, +b: F64) -> N.Pb:
  N.P_h{h, e, a, b}

def on_go(m: Maybe<&2, P.Xc>, n: Maybe<&2, P.Xs>) -> Bool:
  match m:
    case None{}: False{}
    case Some{xc}:
      match n:
        case None{}: False{}
        case Some{xs}: P.on_surf(xc, xs)

def on_iv(+c: R.Cv, +s: M.Im, +lo: F64, +hi: F64) -> List<&2, Hit>:
  +p = R.cv_box(c, dom01())
  +sd = side_ok(s, p)
  Bool.pick(List<&2, Hit>, U64.is_eq(sd, 0u64), [H_ov{I.I{lo, hi}, X.iz()}],
    Bool.pick(List<&2, Hit>, U64.is_eq(sd, 1u64), [], [H_un{I.I{lo, hi}, X.iz(), p}]))

def ez(+e: E.Ex) -> Bool:
  P.is_z(E.ex_sign(e))

def sgn3(+e: E.Ex) -> U64:
  +g = E.ex_est(e)
  Bool.pick(U64, ez(e), 0u64, Bool.pick(U64, F64.is_lt(0.0f64, g), 1u64, 2u64))

def lin_pick(k: U64, +c: R.Cv, +ts: I.I, +lo: F64, +hi: F64) -> List<&2, Hit>:
  match k:
    case 0u64: [H_un{I.I{lo, hi}, X.iz(), R.cv_box(c, dom01())}]
    case 1u64: [H_ov{I.I{lo, hi}, X.iz()}]
    case 2u64: [H_pt{I.ipt(lo), X.iz(), R.cv_box(c, I.ipt(0.0f64)), 1u64}]
    case 3u64: [H_ov{I.I{lo, hi}, X.iz()}]
    case 4u64: [H_ov{I.I{lo, hi}, X.iz()}]
    case 5u64: [H_ov{I.I{lo, I.i_hi(ts)}, X.iz()}]
    case 6u64: [H_pt{I.ipt(hi), X.iz(), R.cv_box(c, I.ipt(1.0f64)), 2u64}]
    case 7u64: [H_ov{I.I{I.i_lo(ts), hi}, X.iz()}]
    case _: []

def lin_side(+c: R.Cv, +sp: List<&2, E.Ex>, +lo: F64, +hi: F64) -> List<&2, Hit>:
  +c0 = P.nth_e(sp, 0n)
  +c1 = P.nth_e(sp, 1n)
  +s0 = sgn3(E.ex_add(c0, E.ex_scale(c1, lo)))
  +s1 = sgn3(E.ex_add(c0, E.ex_scale(c1, hi)))
  +ts = I.ineg(I.idiv(I.of_ex(c0), I.of_ex(c1)))
  +k = U64.add(U64.mul(s0, 3u64), s1)
  lin_pick(k, c, ts, lo, hi)

def on_sel(k: U64, +c: R.Cv, +s: M.Im, +sp: List<&2, E.Ex>, +lo: F64, +hi: F64) -> List<&2, Hit>:
  match k:
    case 0u64: [H_ov{I.I{lo, hi}, X.iz()}]
    case 1u64: lin_side(c, sp, lo, hi)
    case _: on_iv(c, s, lo, hi)

def on_res(+c: R.Cv, +s: M.Im, +sp: List<&2, E.Ex>, +lo: F64, +hi: F64) -> List<&2, Hit>:
  +lin = Bool.and(P.pzero_all(P.pdrop2(sp)), Bool.not(Nat.is_eq(List.length(&2, E.Ex, sp), 0n)))
  on_sel(Bool.pick(U64, Nat.is_eq(List.length(&2, E.Ex, sp), 0n), 0u64, Bool.pick(U64, lin, 1u64, 2u64)), c, s, sp, lo, hi)

def ci_hit(+c: R.Cv, +s: M.Im, +k: List<&2, I.I>, +cls: U64, +lo: F64, +hi: F64) -> List<&2, Hit>:
  +tk = X.vn(k, 0n)
  +p = R.cv_box(c, N.tau(lo, hi, tk))
  +sd = side_ok(s, p)
  Bool.pick(List<&2, Hit>, U64.is_eq(sd, 1u64), [], Bool.pick(List<&2, Hit>, U64.is_eq(sd, 0u64), [H_pt{tk, X.iz(), p, cls}], [H_un{tk, X.iz(), p}]))

def ci_pts(ks: List<&2, List<&2, I.I>>, +c: R.Cv, +s: M.Im, +lo: F64, +hi: F64) -> List<&2, Hit>:
  match ks:
    case []: []
    case +k <> t: List.append(&2, Hit, ci_hit(c, s, k, 0u64, lo, hi), ci_pts(t, c, s, lo, hi))

def cls_of(+k: I.I, +bit: U64, +lo: F64, +hi: F64) -> U64:
  U64.add(Bool.pick(U64, F64.is_le(I.i_lo(k), lo), bit, 0u64), Bool.pick(U64, F64.is_le(hi, I.i_hi(k)), U64.mul(bit, 2u64), 0u64))

def ex_horner(es: List<&2, E.Ex>, +t: F64) -> E.Ex:
  match es:
    case []: E.ex_zero()
    case c <> u: E.ex_add(c, E.ex_scale(ex_horner(u, t), t))

def ex_rev(es: List<&2, E.Ex>, +acc: List<&2, E.Ex>) -> List<&2, E.Ex>:
  match es:
    case []: acc
    case e <> t: ex_rev(t, e <> acc)

def syn(hs: List<&2, E.Ex>, +r: F64, +b: E.Ex, +acc: List<&2, E.Ex>) -> List<&2, E.Ex>:
  match hs:
    case []: acc
    case h <> t:
      +nb = E.ex_add(h, E.ex_scale(b, r))
      syn(t, r, nb, nb <> acc)

def tl_ex(es: List<&2, E.Ex>) -> List<&2, E.Ex>:
  match es:
    case []: []
    case e <> t: t

def div_go(hs: List<&2, E.Ex>, +r: F64) -> List<&2, E.Ex>:
  match hs:
    case []: []
    case +a <> t: tl_ex(syn(t, r, a, [a]))

def ex_div(+es: List<&2, E.Ex>, +r: F64) -> List<&2, E.Ex>:
  div_go(ex_rev(es, []), r)

def ex_iv_go(cs: List<&2, F64>, +acc: I.I) -> I.I:
  match cs:
    case []: acc
    case +c <> t: ex_iv_go(t, I.iadd(acc, I.ipt(c)))

def ex_iv(+e: E.Ex) -> I.I:
  Bool.pick(I.I, E.ex_ok(e), ex_iv_go(E.ex_cs(e), I.ipt(0.0f64)), I.I{F64.nan(), F64.nan()})

type Tx is Data:
  Tx{ e: E.Ex, r: F64 }

type Dr is Data:
  Dr{ cs: List<&2, F64>, s: F64 }

def drop_go(n: Nat, +cs: List<&2, F64>, +s: F64) -> Dr:
  match n:
    case 0n: Dr{cs, s}
    case 1n+m:
      match cs:
        case []: Dr{[], s}
        case +c <> +t: drop_go(m, t, F64.add(s, F64.abs(c)))

def dr_cs(+d: Dr) -> List<&2, F64>:
  Dr{+cs, s} = d
  cs

def dr_s(+d: Dr) -> F64:
  Dr{cs, +s} = d
  s

def tx_cut(+e: E.Ex, +r: F64) -> Tx:
  +cs = E.ex_cs(e)
  +n = List.length(&2, F64, cs)
  +d = drop_go(Bool.pick(Nat, Nat.is_lt(4n, n), Nat.sub(n, 4n), 0n), cs, 0.0f64)
  Tx{E.Ex{E.ex_ok(e), dr_cs(d)}, F64.mul(F64.add(r, dr_s(d)), 1.000000000000002f64)}

def tx_add(+x: Tx, +y: Tx) -> Tx:
  Tx{+ex, +rx} = x
  Tx{+ey, +ry} = y
  tx_cut(E.ex_add(ex, ey), F64.add(rx, ry))

def tx_scale(+x: Tx, +a: F64) -> Tx:
  Tx{+ex, +rx} = x
  tx_cut(E.ex_scale(ex, a), F64.mul(rx, F64.abs(a)))

def tx_iv(+x: Tx) -> I.I:
  Tx{+ex, +rx} = x
  I.iwiden(ex_iv(ex), F64.mul(rx, 1.000000000000002f64))

def txs_of(es: List<&2, E.Ex>) -> List<&2, Tx>:
  match es:
    case []: []
    case +e <> t: tx_cut(e, 0.0f64) <> txs_of(t)

def tx_horner(es: List<&2, Tx>, +t: F64) -> Tx:
  match es:
    case []: Tx{E.ex_zero(), 0.0f64}
    case +c <> u: tx_add(c, tx_scale(tx_horner(u, t), t))

def tx_rev(es: List<&2, Tx>, +acc: List<&2, Tx>) -> List<&2, Tx>:
  match es:
    case []: acc
    case +e <> t: tx_rev(t, e <> acc)

def tx_syn(hs: List<&2, Tx>, +r: F64, +b: Tx, +acc: List<&2, Tx>) -> List<&2, Tx>:
  match hs:
    case []: acc
    case +h <> t:
      +nb = tx_add(h, tx_scale(b, r))
      tx_syn(t, r, nb, nb <> acc)

def tx_tl(es: List<&2, Tx>) -> List<&2, Tx>:
  match es:
    case []: []
    case +e <> t: t

def tx_dgo(hs: List<&2, Tx>, +r: F64) -> List<&2, Tx>:
  match hs:
    case []: []
    case +a <> t: tx_tl(tx_syn(t, r, a, [a]))

def tx_div(+es: List<&2, Tx>, +r: F64) -> List<&2, Tx>:
  tx_dgo(tx_rev(es, []), r)

def tsx_go(n: Nat, +es: List<&2, Tx>, +a: F64, +hp: I.I, +h: I.I) -> List<&2, I.I>:
  match n:
    case 0n: []
    case 1n+m: I.imul(tx_iv(tx_horner(es, a)), hp) <> tsx_go(m, tx_div(es, a), a, I.imul(hp, h), h)

def un_hs(us: List<&2, I.I>, +c: R.Cv, +lo: F64, +hi: F64) -> List<&2, Hit>:
  match us:
    case []: []
    case +u <> t: H_un{u, X.iz(), R.cv_box(c, N.tau(lo, hi, u))} <> un_hs(t, c, lo, hi)

def ci_loc(+c: R.Cv, +s: M.Im, +e: List<&2, E.Ex>, +u: I.I, +lo: F64, +hi: F64, +d: Nat) -> List<&2, Hit>:
  +ul = I.i_lo(u)
  +uh = I.i_hi(u)
  +h = R.p2b(tsx_go(List.length(&2, E.Ex, e), txs_of(e), ul, I.ipt(1.0f64), I.isub(I.ipt(uh), I.ipt(ul))))
  +rs = N.solve(d, mk_h(h, e, ul, uh), [I.I{ul, uh}])
  List.append(&2, Hit, ci_pts(pts_of(rs), c, s, lo, hi), un_hs(un1(rs), c, lo, hi))

def un_loc(big: Bool, +c: R.Cv, +s: M.Im, +e: List<&2, E.Ex>, +u: I.I, +lo: F64, +hi: F64, +d: Nat) -> List<&2, Hit>:
  match big:
    case False{}: [H_un{u, X.iz(), R.cv_box(c, N.tau(lo, hi, u))}]
    case True{}: ci_loc(c, s, e, u, lo, hi, d)

def un_one(ok: Bool, +k: List<&2, I.I>, +out: Bool, +dup: U64, +c: R.Cv, +s: M.Im, +e: List<&2, E.Ex>, +u: I.I,
    +lo: F64, +hi: F64, +d: Nat) -> List<&2, Hit>:
  match ok:
    case True{}:
      Bool.pick(List<&2, Hit>, U64.is_eq(dup, 1u64), [],
        Bool.pick(List<&2, Hit>, out, [],
          Bool.pick(List<&2, Hit>, U64.is_eq(dup, 0u64), ci_hit(c, s, k, cls_of(X.vn(k, 0n), 1u64, lo, hi), lo, hi),
            [H_un{u, X.iz(), R.cv_box(c, N.tau(lo, hi, u))}])))
    case False{}: un_loc(Nat.is_lt(6n, List.length(&2, E.Ex, e)), c, s, e, u, lo, hi, d)

def ci_un(us: List<&2, I.I>, +c: R.Cv, +s: M.Im, +ks: List<&2, List<&2, I.I>>, +p: N.Pb, +e: List<&2, E.Ex>,
    +lo: F64, +hi: F64, +d: Nat) -> List<&2, Hit>:
  match us:
    case []: []
    case +u <> t:
      +k = rescue(p, [u])
      +kt = X.vn(k, 0n)
      +out = Bool.or(F64.is_lt(I.i_hi(kt), lo), F64.is_lt(hi, I.i_lo(kt)))
      List.append(&2, Hit, un_one(rescued(p, [u]), k, out, dup_in(ks, X.vinfl([u], 1.0f64)), c, s, e, u, lo, hi, d),
        ci_un(t, c, s, ks, p, e, lo, hi, d))

def ci_run(+c: R.Cv, +s: M.Im, +h: List<&2, I.I>, +e: List<&2, E.Ex>, +lo: F64, +hi: F64, +d: Nat) -> List<&2, Hit>:
  +p = mk_h(h, e, lo, hi)
  +rs = N.solve(d, p, [I.I{lo, hi}])
  +ks = pts_of(rs)
  List.append(&2, Hit, ci_pts(ks, c, s, lo, hi), ci_un(merge1(un1(rs), dom01(), False{}), c, s, ks, p, e, lo, hi, d))

def zero_at(+es: List<&2, E.Ex>, +r: F64) -> Bool:
  Bool.and(Nat.is_lt(1n, List.length(&2, E.Ex, es)), ez(ex_horner(es, r)))

def defl(n: Nat, z: Bool, +es: List<&2, E.Ex>, +r: F64, +m: Nat) -> Df:
  match n:
    case 0n: Df{es, m}
    case 1n+k:
      match z:
        case False{}: Df{es, m}
        case True{}:
          +e2 = ex_div(es, r)
          defl(k, zero_at(e2, r), e2, r, Nat.add(m, 1n))

def df_es(d: Df) -> List<&2, E.Ex>:
  Df{es, m} = d
  es

def df_m(d: Df) -> Nat:
  Df{es, m} = d
  m

def end_hit(+m: Nat, +c: R.Cv, +s: M.Im, +r: F64, +lo: F64, +hi: F64) -> List<&2, Hit>:
  Bool.pick(List<&2, Hit>, Nat.is_eq(m, 0n), [], ci_hit(c, s, [I.ipt(r)], U64.add(cls_of(I.ipt(r), 1u64, lo, hi), Bool.pick(U64, Nat.is_lt(1n, m), 32u64, 0u64)), lo, hi))

def ci_pick(on: Bool, +c: R.Cv, +s: M.Im, +es: List<&2, E.Ex>, +sp: List<&2, E.Ex>, +lo: F64, +hi: F64, +d: Nat, +closed: Bool) -> List<&2, Hit>:
  match on:
    case True{}: on_res(c, s, sp, lo, hi)
    case False{}:
      +dl = defl(32n, zero_at(es, lo), es, lo, 0n)
      +e1 = df_es(dl)
      +dh = defl(32n, zero_at(e1, hi), e1, hi, 0n)
      +e2 = df_es(dh)
      +ends = List.append(&2, Hit, end_hit(df_m(dl), c, s, lo, lo, hi), end_hit(df_m(dh), c, s, hi, lo, hi))
      seam(List.append(&2, Hit, ends, ci_run(c, s, bern(e2, lo, hi), e2, lo, hi, d)), closed)

def ci_main(mc: Maybe<&2, R.Cv>, ms: Maybe<&2, M.Im>, +es: List<&2, E.Ex>, +sp: List<&2, E.Ex>, +d: Nat, +lo: F64, +hi: F64, +closed: Bool) -> List<&2, Hit>:
  match mc:
    case None{}: [H_no{"curve-kind-not-supported"}]
    case Some{+c}:
      match ms:
        case None{}: [H_no{"surface-kind-not-supported"}]
        case Some{+s}:
          ci_pick(P.pzero_all(es), c, s, es, sp, lo, hi, d, closed)

def comp_go(m: Maybe<&2, P.Xc>, n: Maybe<&2, P.Xs>) -> List<&2, E.Ex>:
  match m:
    case None{}: [E.ex_of(1.0f64)]
    case Some{xc}:
      match n:
        case None{}: [E.ex_of(1.0f64)]
        case Some{xs}: P.comp(xc, xs)

def side_go(m: Maybe<&2, P.Xc>, n: Maybe<&2, P.Xs>) -> List<&2, E.Ex>:
  match m:
    case None{}: []
    case Some{xc}:
      match n:
        case None{}: []
        case Some{xs}: P.side(xc, xs)

def inter_cs(+g: G.GVal, +d: G.Dom, +s: G.GVal, +depth: Nat) -> List<&2, Hit>:
  ci_main(gv_cv(g, d), gv_im(s), comp_go(gv_xc(g), gv_xs(s)), side_go(gv_xc(g), gv_xs(s)), depth, dlo(d), dhi(d), is_closed(g, d))

def inv_t_h(+h: I.I) -> I.I:
  I.idiv(h, I.iadd(I.ipt(1.0f64), I.isqrt(I.iadd(I.ipt(1.0f64), I.isq(h)))))

def inv_t_g(+g: I.I) -> I.I:
  +s = I.isqrt(I.iadd(I.isq(g), I.ipt(1.0f64)))
  Bool.pick(I.I, F64.is_lt(0.0f64, I.i_lo(g)), I.idiv(I.ipt(1.0f64), I.iadd(g, s)),
    Bool.pick(I.I, F64.is_lt(I.i_hi(g), 0.0f64), I.idiv(I.ipt(1.0f64), I.isub(g, s)), I.I{F64.neg(1.0f64), 1.0f64}))

def inv_circ(+cs: I.I, +sn: I.I) -> I.I:
  Bool.pick(I.I, F64.is_lt(F64.neg(0.5f64), I.i_lo(cs)), inv_t_h(I.idiv(sn, I.iadd(I.ipt(1.0f64), cs))),
    inv_t_g(I.idiv(I.iadd(I.ipt(1.0f64), cs), sn)))

def circ_par(+p: List<&2, I.I>, c: V.Point, u: V.Dir, v: V.Dir, +r: F64) -> I.I:
  +m = X.vsub(p, M.p3(c))
  +uu = M.d3(u)
  +vv = M.d3(v)
  +den = I.imul(I.ipt(r), X.vdot(uu, uu))
  inv_circ(I.idiv(X.vdot(m, uu), den), I.idiv(X.vdot(m, vv), den))

def esub3(+a: V.Point, +b: V.Point) -> List<&2, E.Ex>:
  [E.ex_dif(P.ptx(a), P.ptx(b)), E.ex_dif(P.pty(a), P.pty(b)), E.ex_dif(P.ptz(a), P.ptz(b))]

def ecr(+a: List<&2, E.Ex>, +b: List<&2, E.Ex>) -> List<&2, E.Ex>:
  [E.ex_sub(E.ex_mul(P.nth_e(a, 1n), P.nth_e(b, 2n)), E.ex_mul(P.nth_e(a, 2n), P.nth_e(b, 1n))),
    E.ex_sub(E.ex_mul(P.nth_e(a, 2n), P.nth_e(b, 0n)), E.ex_mul(P.nth_e(a, 0n), P.nth_e(b, 2n))),
    E.ex_sub(E.ex_mul(P.nth_e(a, 0n), P.nth_e(b, 1n)), E.ex_mul(P.nth_e(a, 1n), P.nth_e(b, 0n)))]

def edir(+d: V.Dir) -> List<&2, E.Ex>:
  [E.ex_of(P.drx(d)), E.ex_of(P.dry(d)), E.ex_of(P.drz(d))]

def nz3(+n: List<&2, E.Ex>) -> Bool:
  Bool.not(P.pzero_all(n))

def pn_none() -> Pn:
  Pn{V.Pt{0.0f64, 0.0f64, 0.0f64}, [], False{}}

def pn_pick(+a: Pn, +b: Pn) -> Pn:
  Pn{o, n, ok} = a
  Bool.pick(Pn, ok, a, b)

def pn3(+p0: V.Point, +p1: V.Point, +p2: V.Point) -> Pn:
  +n = ecr(esub3(p1, p0), esub3(p2, p0))
  Bool.pick(Pn, nz3(n), Pn{p0, n, True{}}, pn_none())

def plane_of(g: G.GVal) -> Pn:
  match g:
    case G.GV_cc{c}:
      G.Cc{o, u, v, r} = c
      Pn{o, ecr(edir(u), edir(v)), True{}}
    case G.GV_bz{b}:
      G.Bz{+p0, +p1, +p2, +p3} = b
      pn_pick(pn3(p0, p1, p2), pn_pick(pn3(p0, p1, p3), pn3(p0, p2, p3)))
    case G.GV_rq{q}:
      G.Rq{p0, p1, p2, w0, w1, w2} = q
      pn3(p0, p1, p2)
    case _: pn_none()

def ln_pd(g: G.GVal) -> Pn:
  match g:
    case G.GV_ln{l}:
      G.Ln{p, d} = l
      Pn{p, edir(d), True{}}
    case _: pn_none()

def pn_ok(p: Pn) -> Bool:
  Pn{o, n, ok} = p
  ok

def pn_xs(p: Pn) -> P.Xs:
  Pn{o, n, ok} = p
  P.X_pl{o, n}

def pn_n(p: Pn) -> List<&2, E.Ex>:
  Pn{o, n, ok} = p
  n

def pn_o(p: Pn) -> V.Point:
  Pn{o, n, ok} = p
  o

def line_line_plane(+a: Pn, +b: Pn) -> Pn:
  +n = ecr(pn_n(a), pn_n(b))
  Bool.pick(Pn, nz3(n), Pn{pn_o(a), n, True{}}, pn_none())

def cc_plane(+ga: G.GVal, +gb: G.GVal) -> Pn:
  +la = ln_pd(ga)
  +lb = ln_pd(gb)
  Bool.pick(Pn, Bool.and(pn_ok(la), pn_ok(lb)), line_line_plane(la, lb), pn_pick(plane_of(ga), plane_of(gb)))

def both_on(+pn: Pn, +xa: Maybe<&2, P.Xc>, +xb: Maybe<&2, P.Xc>) -> Bool:
  Bool.and(pn_ok(pn), Bool.and(on_go(xa, Some{pn_xs(pn)}), on_go(xb, Some{pn_xs(pn)})))

def eabs(+e: E.Ex) -> F64:
  F64.abs(E.ex_est(e))

def drop_k(+n: List<&2, E.Ex>) -> Nat:
  +a = eabs(P.nth_e(n, 0n))
  +b = eabs(P.nth_e(n, 1n))
  +c = eabs(P.nth_e(n, 2n))
  Bool.pick(Nat, Bool.and(F64.is_le(b, a), F64.is_le(c, a)), 0n, Bool.pick(Nat, F64.is_le(c, b), 1n, 2n))

def cc_res(rs: List<&2, N.Res>, +a: R.Cv, +b: R.Cv) -> List<&2, Hit>:
  match rs:
    case []: []
    case r <> +t:
      match r:
        case N.R_pt{+x}:
          +ks = X.vn(x, 0n)
          +kt = X.vn(x, 1n)
          H_pt{R.cv_par(a, ks), R.cv_par(b, kt), R.cv_box(a, ks), U64.add(cls_of(ks, 1u64, 0.0f64, 1.0f64), cls_of(kt, 4u64, 0.0f64, 1.0f64))} <> cc_res(t, a, b)
        case N.R_un{+x}: H_un{R.cv_par(a, X.vn(x, 0n)), R.cv_par(b, X.vn(x, 1n)), R.cv_box(a, X.vn(x, 0n))} <> cc_res(t, a, b)
        case N.R_pc{x, k}: cc_res(t, a, b)

def mk_cc(+a: R.Cv, +b: R.Cv, +i: Nat, +j: Nat) -> N.Pb:
  N.P_cc{a, b, i, j}

def mk_c3(+a: R.Cv, +b: R.Cv) -> N.Pb:
  N.P_c3{a, b}

def solve_r(+d: Nat, +p: N.Pb, +x: List<&2, I.I>) -> List<&2, N.Res>:
  N.solve_e(d, p, x)

def i_other(+k: Nat) -> List<&2, Nat>:
  Bool.pick(List<&2, Nat>, Nat.is_eq(k, 0n), [1n, 2n], Bool.pick(List<&2, Nat>, Nat.is_eq(k, 1n), [0n, 2n], [0n, 1n]))

def nn(xs: List<&2, Nat>, +i: Nat) -> Nat:
  match xs:
    case []: 0n
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: nn(t, j)

def cc_2d_in(+a: R.Cv, +b: R.Cv, +k: Nat, +d: Nat, +bx: List<&2, I.I>) -> List<&2, Hit>:
  +o = i_other(k)
  cc_res(solve_r(d, mk_cc(a, b, nn(o, 0n), nn(o, 1n)), bx), a, b)

def cc_2d(+a: R.Cv, +b: R.Cv, +k: Nat, +d: Nat) -> List<&2, Hit>:
  cc_2d_in(a, b, k, d, [dom01(), dom01()])

def cc_3d_in(+a: R.Cv, +b: R.Cv, +d: Nat, +bx: List<&2, I.I>) -> List<&2, Hit>:
  cc_res(N.solve(d, mk_c3(a, b), bx), a, b)

def cc_3d(+a: R.Cv, +b: R.Cv, +d: Nat) -> List<&2, Hit>:
  cc_3d_in(a, b, d, [dom01(), dom01()])

def edot(+a: List<&2, E.Ex>, +b: List<&2, E.Ex>) -> E.Ex:
  E.ex_add(E.ex_add(E.ex_mul(P.nth_e(a, 0n), P.nth_e(b, 0n)), E.ex_mul(P.nth_e(a, 1n), P.nth_e(b, 1n))), E.ex_mul(P.nth_e(a, 2n), P.nth_e(b, 2n)))

def R_scale(+s: I.I, xs: List<&2, I.I>) -> List<&2, I.I>:
  match xs:
    case []: []
    case x <> t: I.imul(s, x) <> R_scale(s, t)

def lpar(+p: V.Point, +d: V.Dir, +q: V.Point, +e: V.Dir, +t: F64) -> I.I:
  +dd = M.d3(d)
  +pt = X.vadd(M.p3(q), R_scale(I.ipt(t), M.d3(e)))
  I.idiv(X.vdot(X.vsub(pt, M.p3(p)), dd), X.vdot(dd, dd))

def b_of(+s: I.I, +a: I.I, +b: I.I, +ta: F64, +tb: F64) -> I.I:
  I.iadd(I.ipt(ta), I.imul(I.idiv(I.isub(s, a), I.isub(b, a)), I.isub(I.ipt(tb), I.ipt(ta))))

def arc_hit(+ca: R.Cv, +a: I.I, +b: I.I, +lo: F64, +hi: F64, +ta: F64, +tb: F64) -> List<&2, Hit>:
  +l = X.iof(F64.max(I.i_lo(a), lo), F64.max(I.i_hi(a), lo))
  +h = X.iof(F64.min(I.i_lo(b), hi), F64.min(I.i_hi(b), hi))
  +sp = I.ihull(l, h)
  Bool.pick(List<&2, Hit>, F64.is_lt(I.i_hi(l), I.i_lo(h)), [H_ov{X.iof(I.i_lo(l), I.i_hi(h)), I.ihull(b_of(l, a, b, ta, tb), b_of(h, a, b, ta, tb))}],
    Bool.pick(List<&2, Hit>, F64.is_lt(I.i_hi(h), I.i_lo(l)), [],
      [H_pt{sp, b_of(sp, a, b, ta, tb), R.cv_box(ca, I.idiv(I.isub(sp, I.ipt(lo)), I.ipt(F64.sub(hi, lo)))), 0u64}]))

def hit_in(h: Hit, +s: I.I) -> Bool:
  match h:
    case H_ov{+os, tt}: X.isub_of(s, os)
    case _: False{}

def pt_in_zz(hs: List<&2, Hit>, zz: Bool, +s: I.I) -> Bool:
  match hs:
    case []: zz
    case h <> t:
      match zz:
        case True{}: True{}
        case False{}: pt_in_zz(t, hit_in(h, s), s)

def pt_in(+s: I.I, hs: List<&2, Hit>) -> Bool:
  pt_in_zz(hs, False{}, s)

def drop_in(hs: List<&2, Hit>, +all: List<&2, Hit>) -> List<&2, Hit>:
  match hs:
    case []: []
    case h <> +t:
      match h:
        case H_pt{+s, +tt, +p, +c}:
          +r = drop_in(t, all)
          Bool.pick(List<&2, Hit>, pt_in(s, all), r, H_pt{s, tt, p, c} <> r)
        case H_ov{+s, +tt}: H_ov{s, tt} <> drop_in(t, all)
        case H_un{+s, +tt, +p}: H_un{s, tt, p} <> drop_in(t, all)
        case H_no{+w}: H_no{w} <> drop_in(t, all)

def ll_ov(+ca: R.Cv, +p: V.Point, +d: V.Dir, +da: G.Dom, +q: V.Point, +e: V.Dir, +db: G.Dom) -> List<&2, Hit>:
  +a = lpar(p, d, q, e, dlo(db))
  +b = lpar(p, d, q, e, dhi(db))
  +sw = F64.is_lt(I.i_lo(b), I.i_lo(a))
  +lo = Bool.pick(I.I, sw, b, a)
  +hi = Bool.pick(I.I, sw, a, b)
  +ta = Bool.pick(F64, sw, dhi(db), dlo(db))
  +tb = Bool.pick(F64, sw, dlo(db), dhi(db))
  arc_hit(ca, lo, hi, dlo(da), dhi(da), ta, tb)

def ll_pick(k: U64, +p: V.Point, +d: V.Dir, +da: G.Dom, +q: V.Point, +e: V.Dir, +db: G.Dom, +ca: R.Cv, +cb: R.Cv, +n: List<&2, E.Ex>, +depth: Nat) -> List<&2, Hit>:
  match k:
    case 1u64: ll_ov(ca, p, d, da, q, e, db)
    case 2u64: cc_2d(ca, cb, drop_k(n), depth)
    case _: []

def ll_go(+p: V.Point, +d: V.Dir, +da: G.Dom, +q: V.Point, +e: V.Dir, +db: G.Dom, +ca: R.Cv, +cb: R.Cv, +depth: Nat) -> List<&2, Hit>:
  +n = ecr(edir(d), edir(e))
  +w = esub3(q, p)
  +par = P.pzero_all(n)
  +col = P.pzero_all(ecr(w, edir(d)))
  +cop = ez(edot(w, n))
  ll_pick(Bool.pick(U64, par, Bool.pick(U64, col, 1u64, 0u64), Bool.pick(U64, cop, 2u64, 0u64)), p, d, da, q, e, db, ca, cb, n, depth)

def true_circle(+u: V.Dir, +v: V.Dir) -> Bool:
  +eu = edir(u)
  +ev = edir(v)
  Bool.and(ez(edot(eu, ev)), ez(E.ex_sub(edot(eu, eu), edot(ev, ev))))

def cc_same(+c: V.Point, +u: V.Dir, +v: V.Dir, +r: F64, +xb: Maybe<&2, P.Xc>) -> Bool:
  +rr = E.ex_mul(E.ex_mul(E.ex_of(r), E.ex_of(r)), edot(edir(u), edir(u)))
  Bool.and(true_circle(u, v), Bool.and(on_go(xb, Some{P.X_pl{c, ecr(edir(u), edir(v))}}), on_go(xb, Some{P.X_sp{c, rr}})))

def seam_snap(+e: I.I, +m: I.I) -> I.I:
  +at = Bool.or(F64.is_le(I.i_hi(e), F64.neg(0.999999999999f64)), F64.is_le(0.999999999999f64, I.i_lo(e)))
  +wide = Bool.and(F64.is_le(I.i_lo(e), F64.neg(0.999999999999f64)), F64.is_le(0.999999999999f64, I.i_hi(e)))
  Bool.pick(I.I, Bool.or(Bool.or(at, wide), Bool.not(X.ifin(e))), Bool.pick(I.I, F64.is_lt(I.i_hi(m), 0.0f64), I.ipt(F64.neg(1.0f64)), I.ipt(1.0f64)), e)

def circ_ov(+ca: R.Cv, +cb: R.Cv, +c: V.Point, +u: V.Dir, +v: V.Dir, +r: F64, +da: G.Dom, +db: G.Dom) -> List<&2, Hit>:
  +sm = circ_par(R.cv_box(cb, I.ipt(0.5f64)), c, u, v, r)
  +s0 = seam_snap(circ_par(R.cv_box(cb, I.ipt(0.0f64)), c, u, v, r), sm)
  +s1 = seam_snap(circ_par(R.cv_box(cb, I.ipt(1.0f64)), c, u, v, r), sm)
  +lo = dlo(da)
  +hi = dhi(da)
  +up = Bool.and(F64.is_lt(I.i_hi(s0), I.i_lo(sm)), F64.is_lt(I.i_hi(sm), I.i_lo(s1)))
  +dn = Bool.and(F64.is_lt(I.i_hi(s1), I.i_lo(sm)), F64.is_lt(I.i_hi(sm), I.i_lo(s0)))
  +t0 = dlo(db)
  +t1 = dhi(db)
  +s0_lt = F64.is_lt(I.i_lo(s0), I.i_lo(s1))
  +a = Bool.pick(I.I, s0_lt, s0, s1)
  +b = Bool.pick(I.I, s0_lt, s1, s0)
  +ta0 = Bool.pick(F64, s0_lt, t0, t1)
  +tb0 = Bool.pick(F64, s0_lt, t1, t0)
  +w = Bool.or(up, dn)
  +l = Bool.pick(I.I, w, a, b)
  +uu = Bool.pick(I.I, w, b, I.iadd(a, I.ipt(2.0f64)))
  +ta = Bool.pick(F64, w, ta0, tb0)
  +tb = Bool.pick(F64, w, tb0, ta0)
  +raw = List.append(&2, Hit, arc_hit(ca, l, uu, lo, hi, ta, tb),
    List.append(&2, Hit, arc_hit(ca, I.isub(l, I.ipt(2.0f64)), I.isub(uu, I.ipt(2.0f64)), lo, hi, ta, tb), arc_hit(ca, I.iadd(l, I.ipt(2.0f64)), I.iadd(uu, I.ipt(2.0f64)), lo, hi, ta, tb)))
  drop_in(raw, raw)

def same_circ(ga: G.GVal, +xb: Maybe<&2, P.Xc>) -> Bool:
  match ga:
    case G.GV_cc{w}:
      G.Cc{c, u, v, r} = w
      cc_same(c, u, v, r, xb)
    case _: False{}

def circ_ov_g(ga: G.GVal, +ca: R.Cv, +cb: R.Cv, +da: G.Dom, +db: G.Dom) -> List<&2, Hit>:
  match ga:
    case G.GV_cc{w}:
      G.Cc{c, u, v, r} = w
      circ_ov(ca, cb, c, u, v, r, da, db)
    case _: []

def gen_pick(k: U64, +ga: G.GVal, +ca: R.Cv, +cb: R.Cv, +da: G.Dom, +db: G.Dom, +pn: Pn, +depth: Nat) -> List<&2, Hit>:
  match k:
    case 1u64: circ_ov_g(ga, ca, cb, da, db)
    case 2u64: cc_2d(ca, cb, drop_k(pn_n(pn)), depth)
    case _: cc_3d(ca, cb, depth)

def gen_cc(+ga: G.GVal, +gb: G.GVal, +ca: R.Cv, +cb: R.Cv, +da: G.Dom, +db: G.Dom, +depth: Nat) -> List<&2, Hit>:
  +xa = gv_xc(ga)
  +xb = gv_xc(gb)
  +pn = cc_plane(ga, gb)
  gen_pick(Bool.pick(U64, same_circ(ga, xb), 1u64, Bool.pick(U64, both_on(pn, xa, xb), 2u64, 3u64)), ga, ca, cb, da, db, pn, depth)

def lines_go(ga: G.GVal, gb: G.GVal, +da: G.Dom, +db: G.Dom, +ca: R.Cv, +cb: R.Cv, +depth: Nat) -> List<&2, Hit>:
  match ga:
    case G.GV_ln{la}:
      G.Ln{p, d} = la
      match gb:
        case G.GV_ln{lb}:
          G.Ln{q, e} = lb
          ll_go(p, d, da, q, e, db, ca, cb, depth)
        case _: []
    case _: []

def is_line(g: G.GVal) -> Bool:
  match g:
    case G.GV_ln{l}: True{}
    case _: False{}

def cc_pick(ll: Bool, +ga: G.GVal, +gb: G.GVal, +da: G.Dom, +db: G.Dom, +ca: R.Cv, +cb: R.Cv, +depth: Nat) -> List<&2, Hit>:
  match ll:
    case True{}: lines_go(ga, gb, da, db, ca, cb, depth)
    case False{}: gen_cc(ga, gb, ca, cb, da, db, depth)

def cc_main(+ga: G.GVal, +gb: G.GVal, +da: G.Dom, +db: G.Dom, ma: Maybe<&2, R.Cv>, mb: Maybe<&2, R.Cv>, +depth: Nat) -> List<&2, Hit>:
  match ma:
    case None{}: [H_no{"curve-kind-not-supported"}]
    case Some{+ca}:
      match mb:
        case None{}: [H_no{"curve-kind-not-supported"}]
        case Some{+cb}:
          cc_pick(Bool.and(is_line(ga), is_line(gb)), ga, gb, da, db, ca, cb, depth)

def inter_cc(+ga: G.GVal, +da: G.Dom, +gb: G.GVal, +db: G.Dom, +depth: Nat) -> List<&2, Hit>:
  cc_main(ga, gb, da, db, gv_cv(ga, da), gv_cv(gb, db), depth)

def mk_ii(+a: M.Im, +b: M.Im) -> N.Pb:
  N.P_ii{a, b}

def p_eq(+a: V.Point, +b: V.Point) -> Bool:
  Bool.and(F64.is_eq(P.ptx(a), P.ptx(b)), Bool.and(F64.is_eq(P.pty(a), P.pty(b)), F64.is_eq(P.ptz(a), P.ptz(b))))

def par_dirs(+a: V.Dir, +b: V.Dir) -> Bool:
  P.pzero_all(ecr(edir(a), edir(b)))

def on_axis(+o: V.Point, +a: V.Dir, +q: V.Point) -> Bool:
  P.pzero_all(ecr(esub3(q, o), edir(a)))

def same_dir(+a: V.Dir, +b: V.Dir) -> Bool:
  Bool.and(par_dirs(a, b), F64.is_lt(0.0f64, E.ex_est(edot(edir(a), edir(b)))))

def coincide(g1: G.GVal, +g2: G.GVal) -> Bool:
  match g1:
    case G.GV_pl{w1}:
      G.Pl{o1, u1, v1} = w1
      match g2:
        case G.GV_pl{w2}:
          G.Pl{+o2, u2, v2} = w2
          +n1 = ecr(edir(u1), edir(v1))
          Bool.and(P.pzero_all(ecr(n1, ecr(edir(u2), edir(v2)))), ez(edot(n1, esub3(o2, o1))))
        case _: False{}
    case G.GV_sp{w1}:
      G.Sp{c1, r1} = w1
      match g2:
        case G.GV_sp{w2}:
          G.Sp{c2, r2} = w2
          Bool.and(p_eq(c1, c2), F64.is_eq(r1, r2))
        case _: False{}
    case G.GV_cy{w1}:
      G.Cy{+o1, +a1, r1} = w1
      match g2:
        case G.GV_cy{w2}:
          G.Cy{o2, a2, r2} = w2
          Bool.and(par_dirs(a1, a2), Bool.and(on_axis(o1, a1, o2), F64.is_eq(r1, r2)))
        case _: False{}
    case G.GV_co{w1}:
      G.Co{o1, a1, k1} = w1
      match g2:
        case G.GV_co{w2}:
          G.Co{o2, a2, k2} = w2
          Bool.and(p_eq(o1, o2), Bool.and(same_dir(a1, a2), F64.is_eq(k1, k2)))
        case _: False{}
    case G.GV_to{w1}:
      G.To{o1, a1, b1, r1} = w1
      match g2:
        case G.GV_to{w2}:
          G.To{o2, a2, b2, r2} = w2
          Bool.and(p_eq(o1, o2), Bool.and(par_dirs(a1, a2), Bool.and(F64.is_eq(b1, b2), F64.is_eq(r1, r2))))
        case _: False{}
    case _: False{}

def cc_exact(+ga: G.GVal, +gb: G.GVal) -> Bool:
  Bool.or(Bool.and(is_line(ga), is_line(gb)), same_circ(ga, gv_xc(gb)))

def bb_sel(on: Bool, +ca: R.Cv, +cb: R.Cv, +pn: Pn, +d: Nat, +bx: List<&2, I.I>) -> List<&2, Hit>:
  match on:
    case True{}: cc_2d_in(ca, cb, drop_k(pn_n(pn)), d, bx)
    case False{}: cc_3d_in(ca, cb, d, bx)

def cc_bb(+ga: G.GVal, +gb: G.GVal, +ca: R.Cv, +cb: R.Cv, +d: Nat, +bx: List<&2, I.I>) -> List<&2, Hit>:
  +pn = cc_plane(ga, gb)
  bb_sel(both_on(pn, gv_xc(ga), gv_xc(gb)), ca, cb, pn, d, bx)
