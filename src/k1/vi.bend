import Base
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c03/ops.bend as GO
import ../c04/types.bend as Ty
import ../c06/iv.bend as I
import ./sf.bend as S
import ./ef.bend as EF
import ./fb.bend as FB
import ./ls.bend as L
import ../base/par.bend as B
import ../c07/hx.bend as HX

type VA is Data:
  VA{ vol: F64, ar: F64, slv: F64, sla: F64, ok: Bool }

type VR is Data:
  VR{ vol: I.I, ar: I.I, ok: Bool }

def va_vol(+a: VA) -> F64:
  VA{vol, ar, slv, sla, ok} = a
  vol

def va_ar(+a: VA) -> F64:
  VA{vol, ar, slv, sla, ok} = a
  ar

def va_slv(+a: VA) -> F64:
  VA{vol, ar, slv, sla, ok} = a
  slv

def va_sla(+a: VA) -> F64:
  VA{vol, ar, slv, sla, ok} = a
  sla

def va_ok(+a: VA) -> Bool:
  VA{vol, ar, slv, sla, ok} = a
  ok

def va_add(+a: VA, +b: VA) -> VA:
  VA{F64.add(va_vol(a), va_vol(b)), F64.add(va_ar(a), va_ar(b)), F64.add(va_slv(a), va_slv(b)),
    F64.add(va_sla(a), va_sla(b)), Bool.and(va_ok(a), va_ok(b))}

def va0() -> VA:
  VA{0.0f64, 0.0f64, 0.0f64, 0.0f64, True{}}

def va_bad() -> VA:
  VA{0.0f64, 0.0f64, 0.0f64, 0.0f64, False{}}

def ek_tag(+k: Ty.EdgeKind) -> U64:
  match k:
    case Ty.EK_curve{+c, +d}:
      match c:
        case G.GV_ln{w}: 1u64
        case G.GV_cc{w}: 2u64
        case G.GV_rq{+w}: Bool.pick(U64, EF.rq_round(w), 3u64, 6u64)
        case G.GV_bz{w}: 4u64
        case G.GV_sh{w}: 5u64
        case _: 9u64
    case Ty.EK_degenerate{}: 0u64

def rq_of(+g: G.GVal) -> G.RQBez:
  match g:
    case G.GV_rq{w}: w
    case _: G.Rq{S.pt(0.0f64, 0.0f64, 0.0f64), S.pt(0.0f64, 0.0f64, 0.0f64), S.pt(0.0f64, 0.0f64, 0.0f64), 1.0f64, 1.0f64, 1.0f64}

def bz_straight(+g: G.GVal) -> Bool:
  match g:
    case G.GV_bz{w}:
      G.Bz{+p0, +p1, +p2, +p3} = w
      +d = S.psub(p3, p0)
      +e1 = S.dlen(S.cross(d, S.psub(p1, p0)))
      +e2 = S.dlen(S.cross(d, S.psub(p2, p0)))
      +tol = F64.mul(1.0e-12f64, F64.add(1.0f64, S.dot(d, d)))
      Bool.and(F64.is_le(e1, tol), F64.is_le(e2, tol))
    case _: False{}

def arc_center(+p0: V.Point, +cp: V.Point, +p2: V.Point, +w: F64) -> V.Point:
  +m = S.padd(p0, 0.5f64, S.psub(p2, p0))
  +k = F64.div(F64.mul(w, w), F64.sub(1.0f64, F64.mul(w, w)))
  S.padd(m, k, S.psub(m, cp))

def uv_pl(+s: S.SF, +p: V.Point) -> V.Vec2:
  FB.uv_raw(s, p)

def pl_line(+s: S.SF, +a: V.Point, +b: V.Point) -> VA:
  +ua = uv_pl(s, a)
  +ub = uv_pl(s, b)
  +i = F64.mul(F64.mul(0.5f64, F64.add(V.v2_x(ua), V.v2_x(ub))), F64.sub(V.v2_y(ub), V.v2_y(ua)))
  VA{i, i, 0.0f64, 0.0f64, True{}}

def pl_arc(+s: S.SF, +c: V.Point, +a: V.Point, +b: V.Point, +dphi: F64) -> VA:
  +uc = uv_pl(s, c)
  +ua = uv_pl(s, a)
  +ub = uv_pl(s, b)
  +cu = V.v2_x(uc)
  +ax = F64.sub(V.v2_x(ua), cu)
  +ay = F64.sub(V.v2_y(ua), V.v2_y(uc))
  +bx = F64.sub(V.v2_x(ub), cu)
  +by = F64.sub(V.v2_y(ub), V.v2_y(uc))
  +rr = F64.sqrt(F64.add(F64.mul(ax, ax), F64.mul(ay, ay)))
  +p0 = S.fatan2(ay, ax)
  +p1 = F64.add(p0, dphi)
  +i = F64.add(F64.mul(F64.mul(cu, rr), F64.sub(S.fsin(p1), S.fsin(p0))),
    F64.mul(F64.mul(rr, rr), F64.add(F64.mul(0.5f64, dphi), F64.mul(0.25f64, F64.sub(S.fsin(F64.mul(2.0f64, p1)), S.fsin(F64.mul(2.0f64, p0)))))))
  VA{i, i, 0.0f64, 0.0f64, True{}}

def arc_dphi(+s: S.SF, +c: V.Point, +a: V.Point, +b: V.Point, +m: V.Point) -> F64:
  +uc = uv_pl(s, c)
  +ua = uv_pl(s, a)
  +ub = uv_pl(s, b)
  +um = uv_pl(s, m)
  +pa = S.fatan2(F64.sub(V.v2_y(ua), V.v2_y(uc)), F64.sub(V.v2_x(ua), V.v2_x(uc)))
  +pb = S.fatan2(F64.sub(V.v2_y(ub), V.v2_y(uc)), F64.sub(V.v2_x(ub), V.v2_x(uc)))
  +pm = S.fatan2(F64.sub(V.v2_y(um), V.v2_y(uc)), F64.sub(V.v2_x(um), V.v2_x(uc)))
  F64.add(S.ang_diff(pa, pm), S.ang_diff(pm, pb))

def cyl_seg(+s: S.SF, +c: V.Point, +ta: V.Vec2, +tb: V.Vec2) -> VA:
  +r = S.sf_r(s)
  +d = S.psub(S.sf_o(s), c)
  +c1 = S.dot(d, S.sf_e1(s))
  +c2 = S.dot(d, S.sf_e2(s))
  +t0 = V.v2_x(ta)
  +t1 = V.v2_x(tb)
  +h0 = V.v2_y(ta)
  +h1 = V.v2_y(tb)
  +dt = F64.sub(t1, t0)
  +dh = F64.sub(h1, h0)
  +parea = F64.neg(F64.mul(F64.mul(0.5f64, F64.add(h0, h1)), dt))
  +g0 = F64.sub(F64.neg(F64.mul(c1, S.fcos(t0))), F64.mul(c2, S.fsin(t0)))
  +g1 = F64.sub(F64.neg(F64.mul(c1, S.fcos(t1))), F64.mul(c2, S.fsin(t1)))
  +f0 = F64.sub(F64.mul(c1, S.fsin(t0)), F64.mul(c2, S.fcos(t0)))
  +small = F64.is_lt(F64.abs(dt), 1.0e-9f64)
  +f2 = Bool.pick(F64, small, F64.mul(f0, dh), F64.mul(F64.div(dh, dt), F64.sub(g1, g0)))
  +v = F64.add(F64.mul(F64.div(F64.mul(r, r), 3.0f64), parea), F64.mul(F64.div(r, 3.0f64), f2))
  VA{v, F64.mul(r, parea), 0.0f64, 0.0f64, True{}}

def seg_poly_go(ps: List<&2, V.Vec2>, +s: S.SF, +c: V.Point, +prev: V.Vec2, +acc: VA) -> VA:
  match ps:
    case []: acc
    case +h <> +t: seg_poly_go(t, s, c, h, va_add(acc, cyl_seg(s, c, prev, h)))

def cyl_poly(+ps: List<&2, V.Vec2>, +s: S.SF, +c: V.Point) -> VA:
  match ps:
    case []: va0()
    case +h <> +t: seg_poly_go(t, s, c, h, va0())

def cyl_curve(+s: S.SF, +c: V.Point, +k: Ty.EdgeKind, +fw: Bool) -> VA:
  +lo = EF.ek_lo(k)
  +hi = EF.ek_hi(k)
  +a = Bool.pick(F64, fw, lo, hi)
  +b = Bool.pick(F64, fw, hi, lo)
  +p0 = FB.uv_raw(s, EF.ev(EF.ek_curve(k), a))
  cyl_poly(FB.poly_of(s, k, a, b, p0), s, c)

def cc_of(+g: G.GVal) -> G.Circle3:
  match g:
    case G.GV_cc{w}: w
    case _: G.Cc{S.pt(0.0f64, 0.0f64, 0.0f64), S.dr(1.0f64, 0.0f64, 0.0f64), S.dr(0.0f64, 1.0f64, 0.0f64), 1.0f64}

def pc_geo(+k: Ty.EdgeKind) -> List<&2, V.Point>:
  +g = EF.ek_curve(k)
  +lo = EF.ek_lo(k)
  +hi = EF.ek_hi(k)
  +ctr = Bool.pick(V.Point, U64.is_eq(ek_tag(k), 2u64), G.cc_c(cc_of(g)),
    arc_center(G.rq_p0(rq_of(g)), G.rq_p1(rq_of(g)), G.rq_p2(rq_of(g)), G.rq_w1(rq_of(g))))
  [ctr, EF.ev(g, lo), EF.ev(g, hi), EF.ev(g, F64.mul(0.5f64, F64.add(lo, hi))), EF.ev(g, F64.add(lo, F64.mul(0.25f64, F64.sub(hi, lo)))),
    EF.ev(g, F64.add(lo, F64.mul(0.75f64, F64.sub(hi, lo))))]

def pc_full(+k: Ty.EdgeKind) -> Bool:
  Bool.and(U64.is_eq(ek_tag(k), 2u64), F64.is_eq(F64.sub(EF.ek_hi(k), EF.ek_lo(k)), 2.0f64))

def pl_curve_go(+s: S.SF, +gp: List<&2, V.Point>, +full: Bool, +fw: Bool, +pa: V.Point, +pb: V.Point) -> VA:
  +ctr = L.nth_p(gp, 0n)
  +q0 = L.nth_p(gp, 1n)
  +q1 = L.nth_p(gp, 2n)
  +m = L.nth_p(gp, 3n)
  +q3 = L.nth_p(gp, 4n)
  +q4 = L.nth_p(gp, 5n)
  +dfw = Bool.pick(F64, full,
    F64.add(F64.add(arc_dphi(s, ctr, q0, m, q3), arc_dphi(s, ctr, m, q1, q4)), 0.0f64),
    arc_dphi(s, ctr, q0, q1, m))
  +d = Bool.pick(F64, fw, dfw, F64.neg(dfw))
  pl_arc(s, ctr, pa, pb, d)

def pl_curve(+s: S.SF, +k: Ty.EdgeKind, +fw: Bool, +pa: V.Point, +pb: V.Point) -> VA:
  +full = pc_full(k)
  pl_curve_go(s, pc_geo(k), full, fw, pa, pb)

def bz_of(+g: G.GVal) -> G.Bez3:
  match g:
    case G.GV_bz{w}: w
    case _: G.Bz{S.pt(0.0f64, 0.0f64, 0.0f64), S.pt(0.0f64, 0.0f64, 0.0f64), S.pt(0.0f64, 0.0f64, 0.0f64), S.pt(0.0f64, 0.0f64, 0.0f64)}

def bern_d(+a: F64, +b: F64, +c: F64, +d: F64, +t: F64) -> F64:
  +s = F64.sub(1.0f64, t)
  F64.mul(3.0f64, F64.add(F64.add(F64.mul(F64.mul(s, s), F64.sub(b, a)), F64.mul(F64.mul(2.0f64, F64.mul(s, t)), F64.sub(c, b))),
    F64.mul(F64.mul(t, t), F64.sub(d, c))))

def bern(+a: F64, +b: F64, +c: F64, +d: F64, +t: F64) -> F64:
  +s = F64.sub(1.0f64, t)
  F64.add(F64.add(F64.mul(F64.mul(s, F64.mul(s, s)), a), F64.mul(F64.mul(3.0f64, F64.mul(s, F64.mul(s, t))), b)),
    F64.add(F64.mul(F64.mul(3.0f64, F64.mul(s, F64.mul(t, t))), c), F64.mul(F64.mul(t, F64.mul(t, t)), d)))

def gl_term(+u0: F64, +u1: F64, +u2: F64, +u3: F64, +v0: F64, +v1: F64, +v2: F64, +v3: F64, +t: F64) -> F64:
  F64.mul(bern(u0, u1, u2, u3, t), bern_d(v0, v1, v2, v3, t))

def gl3(+lo: F64, +hi: F64, +u0: F64, +u1: F64, +u2: F64, +u3: F64, +v0: F64, +v1: F64, +v2: F64, +v3: F64) -> F64:
  +r = {0.7745966692414834f64 : F64}
  +m = F64.mul(0.5f64, F64.add(lo, hi))
  +hw = F64.mul(0.5f64, F64.sub(hi, lo))
  +a = F64.sub(m, F64.mul(hw, r))
  +b = F64.add(m, F64.mul(hw, r))
  +w = F64.div(5.0f64, 9.0f64)
  +w2 = F64.div(8.0f64, 9.0f64)
  F64.mul(hw, F64.add(F64.add(F64.mul(w, gl_term(u0, u1, u2, u3, v0, v1, v2, v3, a)),
    F64.mul(w2, gl_term(u0, u1, u2, u3, v0, v1, v2, v3, m))), F64.mul(w, gl_term(u0, u1, u2, u3, v0, v1, v2, v3, b))))

def pl_bz(+s: S.SF, +k: Ty.EdgeKind, +fw: Bool) -> VA:
  +bz = bz_of(EF.ek_curve(k))
  +q0 = uv_pl(s, G.bz_p0(bz))
  +q1 = uv_pl(s, G.bz_p1(bz))
  +q2 = uv_pl(s, G.bz_p2(bz))
  +q3 = uv_pl(s, G.bz_p3(bz))
  +i = gl3(EF.ek_lo(k), EF.ek_hi(k), V.v2_x(q0), V.v2_x(q1), V.v2_x(q2), V.v2_x(q3), V.v2_y(q0), V.v2_y(q1), V.v2_y(q2), V.v2_y(q3))
  +si = Bool.pick(F64, fw, i, F64.neg(i))
  VA{si, si, 0.0f64, 0.0f64, True{}}

type GQ is Data:
  GQ{ x: F64, w: F64 }

def gl4() -> List<&2, GQ>:
  [GQ{F64.neg(0.8611363115940526f64), 0.3478548451374538f64}, GQ{F64.neg(0.3399810435848563f64), 0.6521451548625461f64},
    GQ{0.3399810435848563f64, 0.6521451548625461f64}, GQ{0.8611363115940526f64, 0.3478548451374538f64}]

def gl8() -> List<&2, GQ>:
  [GQ{F64.neg(0.9602898564975363f64), 0.1012285362903763f64}, GQ{F64.neg(0.7966664774136267f64), 0.2223810344533745f64},
    GQ{F64.neg(0.5255324099163290f64), 0.3137066458778873f64}, GQ{F64.neg(0.1834346424956498f64), 0.3626837833783620f64},
    GQ{0.1834346424956498f64, 0.3626837833783620f64}, GQ{0.5255324099163290f64, 0.3137066458778873f64},
    GQ{0.7966664774136267f64, 0.2223810344533745f64}, GQ{0.9602898564975363f64, 0.1012285362903763f64}]

def bz_der(+g: G.GVal, +t: F64) -> V.Dir:
  +bz = bz_of(g)
  +p0 = G.bz_p0(bz)
  +p1 = G.bz_p1(bz)
  +p2 = G.bz_p2(bz)
  +p3 = G.bz_p3(bz)
  S.dr(bern_d(S.px(p0), S.px(p1), S.px(p2), S.px(p3), t), bern_d(S.py(p0), S.py(p1), S.py(p2), S.py(p3), t),
    bern_d(S.pz(p0), S.pz(p1), S.pz(p2), S.pz(p3), t))

def bzsh_der(+g: G.GVal, +t: F64) -> V.Dir:
  match g:
    case G.GV_sh{w}: HX.sh_der(w, t)
    case _: bz_der(g, t)

def sh_pl_node(+s: S.SF, +w: G.SpiralHelix, +t: F64) -> F64:
  +u = S.dot(S.psub(HX.sh_pt(w, t), S.sf_o(s)), S.sf_e1(s))
  +vp = S.dot(HX.sh_der(w, t), S.sf_e2(s))
  F64.mul(u, vp)

def sh_pl_q(qs: List<&2, GQ>, +s: S.SF, +w: G.SpiralHelix, +m: F64, +hw: F64, +acc: F64) -> F64:
  match qs:
    case []: acc
    case +q <> +t:
      GQ{+x, +wt} = q
      sh_pl_q(t, s, w, m, hw, F64.add(acc, F64.mul(F64.mul(wt, hw), sh_pl_node(s, w, F64.add(m, F64.mul(hw, x))))))

def sh_pl_sub(n: Nat, +s: S.SF, +w: G.SpiralHelix, +lo: F64, +dt: F64, +k: F64, +a8: F64, +sl: F64) -> V.Vec2:
  match n:
    case 0n: V.V2{a8, sl}
    case 1n+m:
      +mid = F64.add(lo, F64.mul(F64.add(k, 0.5f64), dt))
      +hw = F64.mul(0.5f64, dt)
      +v8 = sh_pl_q(gl8(), s, w, mid, hw, 0.0f64)
      +v4 = sh_pl_q(gl4(), s, w, mid, hw, 0.0f64)
      sh_pl_sub(m, s, w, lo, dt, F64.add(k, 1.0f64), F64.add(a8, v8), F64.add(sl, F64.abs(F64.sub(v8, v4))))

def pl_sh_g(g: G.GVal, +s: S.SF, +c: V.Point, +lo: F64, +hi: F64, +fw: Bool) -> VA:
  match g:
    case G.GV_sh{w}:
      +dt = F64.div(F64.sub(hi, lo), 8.0f64)
      +r = sh_pl_sub(8n, s, w, lo, dt, 0.0f64, 0.0f64, 0.0f64)
      +sg = Bool.pick(F64, fw, 1.0f64, F64.neg(1.0f64))
      +si = F64.mul(sg, V.v2_x(r))
      +sl = V.v2_y(r)
      +d = F64.max(1.0f64, F64.abs(S.dot(S.psub(S.sf_o(s), c), S.sf_a(s))))
      VA{si, si, F64.mul(F64.div(d, 3.0f64), sl), sl, True{}}
    case _: va_bad()

def pl_sh(+s: S.SF, +c: V.Point, +k: Ty.EdgeKind, +fw: Bool) -> VA:
  pl_sh_g(EF.ek_curve(k), s, c, EF.ek_lo(k), EF.ek_hi(k), fw)

def cn_q(qs: List<&2, GQ>, +w: F64, +m: F64, +hw: F64, +acc: F64) -> F64:
  match qs:
    case []: acc
    case GQ{+x, +g} <> +t:
      +u = F64.add(m, F64.mul(hw, x))
      +s = F64.sub(1.0f64, u)
      +d = F64.add(F64.add(F64.mul(s, s), F64.mul(u, u)), F64.mul(F64.mul(2.0f64, w), F64.mul(u, s)))
      cn_q(t, w, m, hw, F64.add(acc, F64.mul(F64.mul(g, hw), F64.div(F64.mul(F64.mul(2.0f64, w), F64.mul(u, u)), F64.mul(d, d)))))

def cn_part(n: Nat, +w: F64, +acc: F64) -> F64:
  match n:
    case 0n: acc
    case 1n+(+m): cn_part(m, w, cn_q(gl8(), w, F64.mul(0.0625f64, F64.add(U64.to_f64(U64.from_nat(m)), 0.5f64)), 0.03125f64, acc))

def cn_fill(+w: G.RQBez) -> F64:
  cn_part(16n, EF.rq_nw(w), 0.0f64)

def pl_cn(+s: S.SF, +w: G.RQBez, +fw: Bool) -> VA:
  +a = uv_pl(s, G.rq_p0(w))
  +b = uv_pl(s, G.rq_p1(w))
  +c = uv_pl(s, G.rq_p2(w))
  +k = F64.mul(F64.mul(0.5f64, cn_fill(w)), F64.sub(F64.mul(F64.sub(V.v2_x(b), V.v2_x(a)), F64.sub(V.v2_y(c), V.v2_y(a))),
    F64.mul(F64.sub(V.v2_y(b), V.v2_y(a)), F64.sub(V.v2_x(c), V.v2_x(a)))))
  +i = F64.add(k, F64.mul(F64.mul(0.5f64, F64.add(V.v2_x(a), V.v2_x(c))), F64.sub(V.v2_y(c), V.v2_y(a))))
  +j = Bool.pick(F64, fw, i, F64.neg(i))
  VA{j, j, 0.0f64, 0.0f64, True{}}

def cn_j(+w: G.RQBez) -> V.Dir:
  +a = G.rq_p0(w)
  S.dadd(S.cross(S.psub(a, S.pt(0.0f64, 0.0f64, 0.0f64)), S.psub(G.rq_p2(w), S.pt(0.0f64, 0.0f64, 0.0f64))), cn_fill(w), S.cross(S.psub(G.rq_p1(w), a), S.psub(G.rq_p2(w), a)))

def cyl_node(+s: S.SF, +c1: F64, +c2: F64, +g: G.GVal, +t: F64) -> VA:
  +r = S.sf_r(s)
  +d = S.psub(EF.ev(g, t), S.sf_o(s))
  +dd = bzsh_der(g, t)
  +x = S.dot(d, S.sf_e1(s))
  +y = S.dot(d, S.sf_e2(s))
  +h = S.dot(d, S.sf_a(s))
  +xp = S.dot(dd, S.sf_e1(s))
  +yp = S.dot(dd, S.sf_e2(s))
  +hp = S.dot(dd, S.sf_a(s))
  +rho2 = F64.add(F64.mul(x, x), F64.mul(y, y))
  +rho = F64.sqrt(rho2)
  +thp = F64.div(F64.sub(F64.mul(x, yp), F64.mul(y, xp)), rho2)
  +pa = F64.mul(F64.neg(h), thp)
  +f2 = F64.mul(F64.sub(F64.mul(c1, F64.div(y, rho)), F64.mul(c2, F64.div(x, rho))), hp)
  VA{F64.add(F64.mul(F64.div(F64.mul(r, r), 3.0f64), pa), F64.mul(F64.div(r, 3.0f64), f2)), F64.mul(r, pa), 0.0f64, 0.0f64, True{}}

def cyl_q(qs: List<&2, GQ>, +s: S.SF, +c1: F64, +c2: F64, +g: G.GVal, +m: F64, +hw: F64, +acc: VA) -> VA:
  match qs:
    case []: acc
    case +q <> +t:
      GQ{+x, +w} = q
      +v = cyl_node(s, c1, c2, g, F64.add(m, F64.mul(hw, x)))
      +k = F64.mul(w, hw)
      cyl_q(t, s, c1, c2, g, m, hw, va_add(acc, VA{F64.mul(k, va_vol(v)), F64.mul(k, va_ar(v)), 0.0f64, 0.0f64, True{}}))

def cyl_bz(+s: S.SF, +c: V.Point, +k: Ty.EdgeKind, +fw: Bool) -> VA:
  +d = S.psub(S.sf_o(s), c)
  +c1 = S.dot(d, S.sf_e1(s))
  +c2 = S.dot(d, S.sf_e2(s))
  +g = EF.ek_curve(k)
  +lo = EF.ek_lo(k)
  +hi = EF.ek_hi(k)
  +m = F64.mul(0.5f64, F64.add(lo, hi))
  +hw = F64.mul(0.5f64, F64.sub(hi, lo))
  +a8 = cyl_q(gl8(), s, c1, c2, g, m, hw, va0())
  +a4 = cyl_q(gl4(), s, c1, c2, g, m, hw, va0())
  +sg = Bool.pick(F64, fw, 1.0f64, F64.neg(1.0f64))
  VA{F64.mul(sg, va_vol(a8)), F64.mul(sg, va_ar(a8)), F64.abs(F64.sub(va_vol(a8), va_vol(a4))),
    F64.abs(F64.sub(va_ar(a8), va_ar(a4))), True{}}

def ek1(ks: List<&2, Ty.EdgeKind>) -> Ty.EdgeKind:
  match ks:
    case []: Ty.EK_degenerate{}
    case +h <> +t: h

def ks_tag(+ks: List<&2, Ty.EdgeKind>) -> U64:
  ek_tag(ek1(ks))

def coedge_disp(+code: U64, +s: S.SF, +c: V.Point, +ks: List<&2, Ty.EdgeKind>, +fw: Bool,
    +pp: List<&2, V.Point>) -> VA:
  match code:
    case 0u64: va_bad()
    case 1u64: pl_line(s, L.nth_p(pp, 0n), L.nth_p(pp, 1n))
    case 2u64: pl_curve(s, ek1(ks), fw, L.nth_p(pp, 0n), L.nth_p(pp, 1n))
    case 4u64: pl_bz(s, ek1(ks), fw)
    case 5u64: cyl_bz(s, c, ek1(ks), fw)
    case 6u64: pl_sh(s, c, ek1(ks), fw)
    case 7u64: pl_cn(s, rq_of(EF.ek_curve(ek1(ks))), fw)
    case _: cyl_curve(s, c, ek1(ks), fw)

def cva_code(+tag: U64, +isp: Bool) -> U64:
  +ok = Bool.and(Bool.not(U64.is_eq(tag, 0u64)), Bool.not(U64.is_eq(tag, 9u64)))
  Bool.pick(U64, Bool.not(ok), 0u64,
    Bool.pick(U64, isp,
      Bool.pick(U64, U64.is_eq(tag, 1u64), 1u64,
        Bool.pick(U64, U64.is_eq(tag, 4u64), 4u64,
          Bool.pick(U64, U64.is_eq(tag, 5u64), 6u64, Bool.pick(U64, U64.is_eq(tag, 6u64), 7u64, 2u64)))),
      Bool.pick(U64, Bool.or(U64.is_eq(tag, 4u64), U64.is_eq(tag, 5u64)), 5u64, 3u64)))

def coedge_va(+s: S.SF, +c: V.Point, +ks: List<&2, Ty.EdgeKind>, +fw: Bool, +pp: List<&2, V.Point>) -> VA:
  +code = cva_code(ks_tag(ks), U64.is_eq(S.sf_kind(s), S.k_plane()))
  coedge_disp(code, s, c, ks, fw, pp)

def curve_dev(+s1: S.SF, +s2: S.SF, +g: G.GVal) -> F64:
  +a = EF.ev(g, 0.0f64)
  +b = EF.ev(g, 1.0f64)
  +t = S.dunit(S.psub(b, a))
  +m1 = EF.ev(g, 0.25f64)
  +m2 = EF.ev(g, 0.5f64)
  +m3 = EF.ev(g, 0.75f64)
  F64.max(S.dist(m1, S.newton2(8n, s1, s2, m1, t, m1)),
    F64.max(S.dist(m2, S.newton2(8n, s1, s2, m2, t, m2)), S.dist(m3, S.newton2(8n, s1, s2, m3, t, m3))))

def samp_dev_go(n: Nat, +s: S.SF, +g: G.GVal, +lo: F64, +dt: F64, +k: F64, +best: F64) -> F64:
  match n:
    case 0n: best
    case 1n+m:
      +t0 = F64.add(lo, F64.mul(k, dt))
      +ua = FB.uv_raw(s, EF.ev(g, t0))
      +ub = FB.unwrap(s, ua, FB.uv_raw(s, EF.ev(g, F64.add(t0, dt))))
      +um = FB.unwrap(s, ua, FB.uv_raw(s, EF.ev(g, F64.add(t0, F64.mul(0.5f64, dt)))))
      +sc = S.sf_rad(s, V.v2_y(um))
      +du = F64.mul(sc, F64.sub(V.v2_x(um), F64.mul(0.5f64, F64.add(V.v2_x(ua), V.v2_x(ub)))))
      +dv = F64.sub(V.v2_y(um), F64.mul(0.5f64, F64.add(V.v2_y(ua), V.v2_y(ub))))
      samp_dev_go(m, s, g, lo, dt, F64.add(k, 1.0f64), F64.max(best, F64.sqrt(F64.add(F64.mul(du, du), F64.mul(dv, dv)))))

def samp_dev(+s: S.SF, +k: Ty.EdgeKind) -> F64:
  +lo = EF.ek_lo(k)
  +n = FB.nseg(k)
  +dt = F64.div(F64.sub(EF.ek_hi(k), lo), L.f64_of(n))
  Bool.pick(F64, Bool.or(U64.is_eq(S.sf_kind(s), S.k_plane()), U64.is_eq(S.sf_kind(s), S.k_cyl())), 0.0f64,
    F64.mul(2.0f64, samp_dev_go(n, s, EF.ek_curve(k), lo, dt, 0.0f64, 0.0f64)))

def is_chord(+k: Ty.EdgeKind) -> Bool:
  Bool.and(U64.is_eq(ek_tag(k), 4u64), Bool.not(bz_straight(EF.ek_curve(k))))

def chord_sl(+b: FB.KB, +e: Nat, +s: S.SF, +c: V.Point, +pa: V.Point, +pb: V.Point) -> VA:
  +fs = FB.edge_faces(b, e)
  +s1 = S.sf_of(FB.face_surf(b, L.nth_n(fs, 0n)))
  +s2 = S.sf_of(FB.face_surf(b, L.nth_n(fs, 1n)))
  +k = Ty.ed_kind(FB.edge_at(b, e))
  +g = EF.ek_curve(k)
  +d = F64.add(F64.add(F64.mul(2.0f64, curve_dev(s1, s2, g)), samp_dev(s, k)), 1.0e-12f64)
  +l = F64.mul(1.1f64, S.dist(pa, pb))
  +rm = F64.add(F64.max(S.dist(pa, c), S.dist(pb, c)), d)
  VA{0.0f64, 0.0f64, F64.div(F64.mul(F64.mul(d, l), rm), 3.0f64), F64.mul(d, l), True{}}

def chord_maybe(+isc: Bool, +b: FB.KB, +e: Nat, +s: S.SF, +c: V.Point, +pa: V.Point, +pb: V.Point) -> VA:
  match isc:
    case True{}: chord_sl(b, e, s, c, pa, pb)
    case False{}: va0()

def ces_va(cs: List<&2, FB.CE>, +b: FB.KB, +s: S.SF, +c: V.Point, +acc: VA) -> VA:
  match cs:
    case []: acc
    case +h <> +t:
      +ed = FB.edge_at(b, FB.ce_e(h))
      +fw = FB.ce_fw(h)
      +p0 = FB.vpt(b, Ty.ed_v0(ed))
      +p1 = FB.vpt(b, Ty.ed_v1(ed))
      +pa = Bool.pick(V.Point, fw, p0, p1)
      +pb = Bool.pick(V.Point, fw, p1, p0)
      +x = coedge_va(s, c, [Ty.ed_kind(ed)], fw, [pa, pb])
      +sl = chord_maybe(is_chord(Ty.ed_kind(ed)), b, FB.ce_e(h), s, c, pa, pb)
      ces_va(t, b, s, c, va_add(va_add(acc, x), sl))

def lps_va(ls: List<&2, List<&2, FB.CE>>, +b: FB.KB, +s: S.SF, +c: V.Point, +acc: VA) -> VA:
  match ls:
    case []: acc
    case +h <> +t: lps_va(t, b, s, c, ces_va(h, b, s, c, acc))

def face_va_go(+b: FB.KB, +fi: Nat, +c: V.Point) -> VA:
  +g = FB.face_surf(b, fi)
  +s = S.sf_of(g)
  +raw = lps_va(FB.face_ce(b, fi), b, s, c, va0())
  +isp = U64.is_eq(S.sf_kind(s), S.k_plane())
  +d = S.dot(S.psub(S.sf_o(s), c), S.sf_a(s))
  +vol = Bool.pick(F64, isp, F64.mul(F64.div(d, 3.0f64), va_vol(raw)), va_vol(raw))
  VA{vol, F64.abs(va_ar(raw)), va_slv(raw), va_sla(raw), Bool.and(va_ok(raw), S.sf_ok(s))}

def pv(+p: V.Point) -> V.Dir:
  S.psub(p, S.pt(0.0f64, 0.0f64, 0.0f64))

def ang_at(+c: V.Point, +u: V.Dir, +w: V.Dir, +p: V.Point) -> F64:
  +d = S.psub(p, c)
  S.fatan2(S.dot(d, w), S.dot(d, u))

def arc_j(+c: V.Point, +a: V.Point, +m: V.Point, +b: V.Point, +q3: V.Point, +q4: V.Point, +full: Bool) -> V.Dir:
  +u = S.dunit(S.psub(a, c))
  +nm = S.dunit(S.cross(S.psub(a, c), S.psub(Bool.pick(V.Point, full, q3, m), c)))
  +w = S.cross(nm, u)
  +fm = ang_at(c, u, w, m)
  +f3 = ang_at(c, u, w, q3)
  +f4 = ang_at(c, u, w, q4)
  +fb = ang_at(c, u, w, b)
  +dphi = Bool.pick(F64, full,
    F64.add(F64.add(S.ang_diff(0.0f64, f3), S.ang_diff(f3, fm)), F64.add(S.ang_diff(fm, f4), S.ang_diff(f4, fb))),
    F64.add(S.ang_diff(0.0f64, fm), S.ang_diff(fm, fb)))
  +rr = S.dist(a, c)
  S.dadd(S.cross(pv(c), S.psub(b, a)), F64.mul(F64.mul(rr, rr), dphi), nm)

def bz_j(+g: G.GVal, +lo: F64, +hi: F64) -> V.Dir:
  +bz = bz_of(g)
  +p0 = G.bz_p0(bz)
  +p1 = G.bz_p1(bz)
  +p2 = G.bz_p2(bz)
  +p3 = G.bz_p3(bz)
  +x = F64.sub(gl3(lo, hi, S.py(p0), S.py(p1), S.py(p2), S.py(p3), S.pz(p0), S.pz(p1), S.pz(p2), S.pz(p3)),
    gl3(lo, hi, S.pz(p0), S.pz(p1), S.pz(p2), S.pz(p3), S.py(p0), S.py(p1), S.py(p2), S.py(p3)))
  +y = F64.sub(gl3(lo, hi, S.pz(p0), S.pz(p1), S.pz(p2), S.pz(p3), S.px(p0), S.px(p1), S.px(p2), S.px(p3)),
    gl3(lo, hi, S.px(p0), S.px(p1), S.px(p2), S.px(p3), S.pz(p0), S.pz(p1), S.pz(p2), S.pz(p3)))
  +z = F64.sub(gl3(lo, hi, S.px(p0), S.px(p1), S.px(p2), S.px(p3), S.py(p0), S.py(p1), S.py(p2), S.py(p3)),
    gl3(lo, hi, S.py(p0), S.py(p1), S.py(p2), S.py(p3), S.px(p0), S.px(p1), S.px(p2), S.px(p3)))
  S.dr(x, y, z)

def edge_j_c(+k: Ty.EdgeKind) -> V.Dir:
  +tag = ek_tag(k)
  +g = EF.ek_curve(k)
  +lo = EF.ek_lo(k)
  +hi = EF.ek_hi(k)
  +q0 = EF.ev(g, lo)
  +q1 = EF.ev(g, hi)
  +m = EF.ev(g, F64.mul(0.5f64, F64.add(lo, hi)))
  +q3 = EF.ev(g, F64.add(lo, F64.mul(0.25f64, F64.sub(hi, lo))))
  +q4 = EF.ev(g, F64.add(lo, F64.mul(0.75f64, F64.sub(hi, lo))))
  +ctr = Bool.pick(V.Point, U64.is_eq(tag, 2u64), G.cc_c(cc_of(g)),
    arc_center(G.rq_p0(rq_of(g)), G.rq_p1(rq_of(g)), G.rq_p2(rq_of(g)), G.rq_w1(rq_of(g))))
  +full = Bool.and(U64.is_eq(tag, 2u64), F64.is_eq(F64.sub(hi, lo), 2.0f64))
  Bool.pick(V.Dir, U64.is_eq(tag, 1u64), S.cross(pv(q0), pv(q1)),
    Bool.pick(V.Dir, U64.is_eq(tag, 4u64), bz_j(g, lo, hi), arc_j(ctr, q0, m, q1, q3, q4, full)))

def edge_j_of(cn: Bool, +k: Ty.EdgeKind) -> V.Dir:
  match cn:
    case True{}: cn_j(rq_of(EF.ek_curve(k)))
    case False{}: edge_j_c(k)

def edge_j(+k: Ty.EdgeKind) -> V.Dir:
  edge_j_of(U64.is_eq(ek_tag(k), 6u64), k)

def ces_j(cs: List<&2, FB.CE>, +b: FB.KB, +acc: V.Dir) -> V.Dir:
  match cs:
    case []: acc
    case +h <> +t:
      +j = edge_j(Ty.ed_kind(FB.edge_at(b, FB.ce_e(h))))
      ces_j(t, b, S.dadd(acc, Bool.pick(F64, FB.ce_fw(h), 1.0f64, F64.neg(1.0f64)), j))

def lps_j(ls: List<&2, List<&2, FB.CE>>, +b: FB.KB, +acc: V.Dir) -> V.Dir:
  match ls:
    case []: acc
    case +h <> +t: lps_j(t, b, ces_j(h, b, acc))

def cone_seg(+kq: F64, +ta: V.Vec2, +tb: V.Vec2) -> F64:
  +h0 = V.v2_y(ta)
  +h1 = V.v2_y(tb)
  +dt = F64.sub(V.v2_x(tb), V.v2_x(ta))
  F64.mul(kq, F64.neg(F64.div(F64.mul(dt, F64.add(F64.add(F64.mul(h0, h0), F64.mul(h0, h1)), F64.mul(h1, h1))), 6.0f64)))

def cone_pg(ps: List<&2, V.Vec2>, +kq: F64, +prev: V.Vec2, +acc: F64) -> F64:
  match ps:
    case []: acc
    case +h <> +t: cone_pg(t, kq, h, F64.add(acc, cone_seg(kq, prev, h)))

def cone_poly(+ps: List<&2, V.Vec2>, +kq: F64) -> F64:
  match ps:
    case []: 0.0f64
    case +h <> +t: cone_pg(t, kq, h, 0.0f64)

def cone_ces(cs: List<&2, FB.CE>, +b: FB.KB, +s: S.SF, +c: V.Point, +kq: F64, +acc: VA) -> VA:
  match cs:
    case []: acc
    case +h <> +t:
      +ed = FB.edge_at(b, FB.ce_e(h))
      +fw = FB.ce_fw(h)
      +k = Ty.ed_kind(ed)
      +p0 = FB.vpt(b, Ty.ed_v0(ed))
      +p1 = FB.vpt(b, Ty.ed_v1(ed))
      +pa = Bool.pick(V.Point, fw, p0, p1)
      +pb = Bool.pick(V.Point, fw, p1, p0)
      +lo = EF.ek_lo(k)
      +hi = EF.ek_hi(k)
      +a0 = Bool.pick(F64, fw, lo, hi)
      +b0 = Bool.pick(F64, fw, hi, lo)
      +ar = cone_poly(FB.poly_of(s, k, a0, b0, FB.uv_raw(s, EF.ev(EF.ek_curve(k), a0))), kq)
      +sl = chord_maybe(is_chord(k), b, FB.ce_e(h), s, c, pa, pb)
      cone_ces(t, b, s, c, kq, va_add(acc, va_add(VA{0.0f64, ar, 0.0f64, 0.0f64, True{}}, sl)))

def cone_lps(ls: List<&2, List<&2, FB.CE>>, +b: FB.KB, +s: S.SF, +c: V.Point, +kq: F64, +acc: VA) -> VA:
  match ls:
    case []: acc
    case +h <> +t: cone_lps(t, b, s, c, kq, cone_ces(h, b, s, c, kq, acc))

def cone_va(+b: FB.KB, +fi: Nat, +s: S.SF, +c: V.Point) -> VA:
  +k = S.sf_r(s)
  +kq = F64.mul(k, F64.sqrt(F64.add(1.0f64, F64.mul(k, k))))
  +ls = FB.face_ce(b, fi)
  +j = lps_j(ls, b, S.dr(0.0f64, 0.0f64, 0.0f64))
  +raw = cone_lps(ls, b, s, c, kq, va0())
  +vol = F64.div(S.dot(S.psub(S.sf_o(s), c), j), 6.0f64)
  VA{vol, F64.abs(va_ar(raw)), va_slv(raw), va_sla(raw), va_ok(raw)}

def cv_der(+g: G.GVal, +t: F64) -> V.Dir:
  match g:
    case G.GV_ln{w}: G.gres_d(GO.line_der(w))
    case G.GV_cc{w}: G.gres_d(GO.circ_der(w, t))
    case G.GV_rq{w}: G.gres_d(GO.rqb_der(w, t))
    case G.GV_bz{w}: bz_der(G.GV_bz{w}, t)
    case G.GV_sh{w}: HX.sh_der(w, t)
    case _: S.dr(0.0f64, 0.0f64, 0.0f64)

def sph_node(+s: S.SF, +g: G.GVal, +t: F64) -> F64:
  +d = S.psub(EF.ev(g, t), S.sf_o(s))
  +dd = cv_der(g, t)
  +x = S.dot(d, S.sf_e1(s))
  +y = S.dot(d, S.sf_e2(s))
  +rho2 = F64.add(F64.mul(x, x), F64.mul(y, y))
  +thp = F64.div(F64.sub(F64.mul(x, S.dot(dd, S.sf_e2(s))), F64.mul(y, S.dot(dd, S.sf_e1(s)))), rho2)
  Bool.pick(F64, F64.is_lt(0.0f64, rho2), F64.mul(F64.neg(S.dot(d, S.sf_a(s))), thp), 0.0f64)

def sph_q(qs: List<&2, GQ>, +s: S.SF, +g: G.GVal, +m: F64, +hw: F64, +acc: F64) -> F64:
  match qs:
    case []: acc
    case +q <> +t:
      GQ{+x, +w} = q
      sph_q(t, s, g, m, hw, F64.add(acc, F64.mul(F64.mul(w, hw), sph_node(s, g, F64.add(m, F64.mul(hw, x))))))

def sph_sub(n: Nat, +s: S.SF, +g: G.GVal, +lo: F64, +dt: F64, +k: F64, +a8: F64, +a4: F64) -> V.Vec2:
  match n:
    case 0n: V.V2{a8, F64.abs(F64.sub(a8, a4))}
    case 1n+m:
      +c = F64.add(lo, F64.mul(F64.add(k, 0.5f64), dt))
      +hw = F64.mul(0.5f64, dt)
      sph_sub(m, s, g, lo, dt, F64.add(k, 1.0f64), F64.add(a8, sph_q(gl8(), s, g, c, hw, 0.0f64)),
        F64.add(a4, sph_q(gl4(), s, g, c, hw, 0.0f64)))

def sph_edge(+s: S.SF, +k: Ty.EdgeKind, +fw: Bool) -> V.Vec2:
  +lo = EF.ek_lo(k)
  +dt = F64.div(F64.sub(EF.ek_hi(k), lo), 8.0f64)
  +r = sph_sub(8n, s, EF.ek_curve(k), lo, dt, 0.0f64, 0.0f64, 0.0f64)
  V.V2{Bool.pick(F64, fw, V.v2_x(r), F64.neg(V.v2_x(r))), V.v2_y(r)}

def sph_ces(cs: List<&2, FB.CE>, +b: FB.KB, +s: S.SF, +c: V.Point, +acc: VA) -> VA:
  match cs:
    case []: acc
    case +h <> +t:
      +ed = FB.edge_at(b, FB.ce_e(h))
      +fw = FB.ce_fw(h)
      +k = Ty.ed_kind(ed)
      +p0 = FB.vpt(b, Ty.ed_v0(ed))
      +p1 = FB.vpt(b, Ty.ed_v1(ed))
      +x = sph_edge(s, k, fw)
      +sl = chord_maybe(is_chord(k), b, FB.ce_e(h), s, c, Bool.pick(V.Point, fw, p0, p1), Bool.pick(V.Point, fw, p1, p0))
      sph_ces(t, b, s, c, va_add(acc, va_add(VA{V.v2_y(x), V.v2_x(x), 0.0f64, 0.0f64, True{}}, sl)))

def sph_lps(ls: List<&2, List<&2, FB.CE>>, +b: FB.KB, +s: S.SF, +c: V.Point, +acc: VA) -> VA:
  match ls:
    case []: acc
    case +h <> +t: sph_lps(t, b, s, c, sph_ces(h, b, s, c, acc))

def sph_va(+b: FB.KB, +fi: Nat, +c: V.Point) -> VA:
  +s = FB.face_sf(b, fi)
  +r = S.sf_r(s)
  +ls = FB.face_ce(b, fi)
  +j = lps_j(ls, b, S.dr(0.0f64, 0.0f64, 0.0f64))
  +raw = sph_lps(ls, b, s, c, va0())
  +w = F64.abs(S.f_round(F64.div(FB.lps_turn(ls, s, b, 0.0f64), S.two_pi())))
  +sg = Bool.pick(F64, FB.face_same(b, fi), 1.0f64, F64.neg(1.0f64))
  +auv = F64.add(va_ar(raw), F64.mul(F64.mul(sg, w), F64.mul(S.two_pi(), r)))
  +ar = F64.mul(r, auv)
  +eu = F64.mul(r, va_vol(raw))
  +vol = F64.add(F64.div(S.dot(S.psub(S.sf_o(s), c), j), 6.0f64), F64.div(F64.mul(r, ar), 3.0f64))
  VA{vol, F64.abs(ar), F64.add(va_slv(raw), F64.div(F64.mul(r, eu), 3.0f64)), F64.add(eu, va_sla(raw)), va_ok(raw)}

def tor_node(+s: S.SF, +c: V.Point, +g: G.GVal, +t: F64) -> V.Vec2:
  +dp = S.psub(EF.ev(g, t), S.sf_o(s))
  +dd = cv_der(g, t)
  +x = S.dot(dp, S.sf_e1(s))
  +y = S.dot(dp, S.sf_e2(s))
  +h = S.dot(dp, S.sf_a(s))
  +rho2 = F64.add(F64.mul(x, x), F64.mul(y, y))
  +rho = F64.sqrt(rho2)
  +up = F64.div(F64.sub(F64.mul(x, S.dot(dd, S.sf_e2(s))), F64.mul(y, S.dot(dd, S.sf_e1(s)))), rho2)
  +bigr = S.sf_r(s)
  +r = S.sf_r2(s)
  +t0 = S.sf_t0(s)
  +ph = F64.add(t0, S.wrap_to(F64.sub(S.fatan2(h, F64.sub(rho, bigr)), t0), F64.neg(S.pi())))
  +d = S.psub(S.sf_o(s), c)
  +aa = F64.add(bigr, F64.div(F64.add(F64.mul(S.dot(d, S.sf_e1(s)), x), F64.mul(S.dot(d, S.sf_e2(s)), y)), rho))
  +cc = S.dot(d, S.sf_a(s))
  +sp = S.fsin(ph)
  +cp = S.fcos(ph)
  +fv = F64.mul(F64.div(r, 3.0f64), F64.add(F64.add(F64.add(F64.mul(F64.mul(aa, bigr), sp),
    F64.mul(F64.mul(aa, r), F64.add(F64.mul(0.5f64, ph), F64.mul(0.5f64, F64.mul(sp, cp))))),
    F64.add(F64.mul(F64.mul(r, bigr), ph), F64.mul(F64.mul(r, r), sp))),
    F64.add(F64.neg(F64.mul(F64.mul(cc, bigr), cp)), F64.mul(F64.mul(cc, r), F64.mul(0.5f64, F64.mul(sp, sp))))))
  +fa = F64.mul(r, F64.add(F64.mul(bigr, ph), F64.mul(r, sp)))
  V.V2{F64.neg(F64.mul(fv, up)), F64.neg(F64.mul(fa, up))}

def tor_q(qs: List<&2, GQ>, +s: S.SF, +c: V.Point, +g: G.GVal, +m: F64, +hw: F64, +acc: V.Vec2) -> V.Vec2:
  match qs:
    case []: acc
    case +q <> +t:
      GQ{+x, +w} = q
      +n = tor_node(s, c, g, F64.add(m, F64.mul(hw, x)))
      +k = F64.mul(w, hw)
      tor_q(t, s, c, g, m, hw, V.V2{F64.add(V.v2_x(acc), F64.mul(k, V.v2_x(n))), F64.add(V.v2_y(acc), F64.mul(k, V.v2_y(n)))})

def tor_sub(n: Nat, +s: S.SF, +c: V.Point, +g: G.GVal, +lo: F64, +dt: F64, +k: F64, +acc: VA) -> VA:
  match n:
    case 0n: acc
    case 1n+m:
      +mid = F64.add(lo, F64.mul(F64.add(k, 0.5f64), dt))
      +hw = F64.mul(0.5f64, dt)
      +a8 = tor_q(gl8(), s, c, g, mid, hw, V.V2{0.0f64, 0.0f64})
      +a4 = tor_q(gl4(), s, c, g, mid, hw, V.V2{0.0f64, 0.0f64})
      tor_sub(m, s, c, g, lo, dt, F64.add(k, 1.0f64), va_add(acc, VA{V.v2_x(a8), V.v2_y(a8),
        F64.abs(F64.sub(V.v2_x(a8), V.v2_x(a4))), F64.abs(F64.sub(V.v2_y(a8), V.v2_y(a4))), True{}}))

def tor_edge(+s: S.SF, +c: V.Point, +k: Ty.EdgeKind, +fw: Bool) -> VA:
  +lo = EF.ek_lo(k)
  +dt = F64.div(F64.sub(EF.ek_hi(k), lo), 8.0f64)
  +r = tor_sub(8n, s, c, EF.ek_curve(k), lo, dt, 0.0f64, va0())
  +sg = Bool.pick(F64, fw, 1.0f64, F64.neg(1.0f64))
  VA{F64.mul(sg, va_vol(r)), F64.mul(sg, va_ar(r)), va_slv(r), va_sla(r), True{}}

def tor_ces(cs: List<&2, FB.CE>, +b: FB.KB, +s: S.SF, +c: V.Point, +acc: VA) -> VA:
  match cs:
    case []: acc
    case +h <> +t:
      +ed = FB.edge_at(b, FB.ce_e(h))
      +fw = FB.ce_fw(h)
      +k = Ty.ed_kind(ed)
      +p0 = FB.vpt(b, Ty.ed_v0(ed))
      +p1 = FB.vpt(b, Ty.ed_v1(ed))
      +sl = chord_maybe(is_chord(k), b, FB.ce_e(h), s, c, Bool.pick(V.Point, fw, p0, p1), Bool.pick(V.Point, fw, p1, p0))
      tor_ces(t, b, s, c, va_add(acc, va_add(tor_edge(s, c, k, fw), sl)))

def tor_lps(ls: List<&2, List<&2, FB.CE>>, +b: FB.KB, +s: S.SF, +c: V.Point, +acc: VA) -> VA:
  match ls:
    case []: acc
    case +h <> +t: tor_lps(t, b, s, c, tor_ces(h, b, s, c, acc))

def tor_va(+b: FB.KB, +fi: Nat, +c: V.Point) -> VA:
  +raw = tor_lps(FB.face_ce(b, fi), b, FB.face_sf(b, fi), c, va0())
  VA{va_vol(raw), F64.abs(va_ar(raw)), va_slv(raw), va_sla(raw), va_ok(raw)}

def gl5() -> List<&2, V.Vec2>:
  [V.V2{0.5f64, 0.28444444444444444f64}, V.V2{0.23076534494715845f64, 0.23931433524968324f64},
    V.V2{0.7692346550528415f64, 0.23931433524968324f64}, V.V2{0.04691007703066802f64, 0.11846344252809454f64},
    V.V2{0.953089922969332f64, 0.11846344252809454f64}]

def bg_go(ns: List<&2, V.Vec2>, +w: G.BezP, +c: V.Point, +u: F64, +v: F64, +acc: V.Vec2) -> V.Vec2:
  match ns:
    case []: acc
    case +h <> +t:
      +x = F64.mul(V.v2_x(h), u)
      +n = S.cross(S.bp_su(w, x, v), S.bp_sv(w, x, v))
      +gv = S.dot(S.psub(S.bp_at(w, x, v), c), n)
      +wt = V.v2_y(h)
      bg_go(t, w, c, u, v, V.V2{F64.add(V.v2_x(acc), F64.mul(wt, gv)), F64.add(V.v2_y(acc), F64.mul(wt, S.dlen(n)))})

def bg_at(+w: G.BezP, +c: V.Point, +q: V.Vec2) -> V.Vec2:
  +u = V.v2_x(q)
  +r = bg_go(gl5(), w, c, u, V.v2_y(q), V.V2{0.0f64, 0.0f64})
  V.V2{F64.mul(u, V.v2_x(r)), F64.mul(u, V.v2_y(r))}

def bw_fix(ok: Bool, +a: V.Vec2, +w: G.BezP, +p: V.Point) -> V.Vec2:
  match ok:
    case True{}: a
    case False{}: S.bp_uv(w, p)

def bw_proj(+w: G.BezP, +p: V.Point, +q: V.Vec2) -> V.Vec2:
  +a = S.bp_newton(6n, w, p, q)
  +m = F64.max(F64.abs(S.px(p)), F64.max(F64.abs(S.py(p)), F64.abs(S.pz(p))))
  bw_fix(F64.is_le(S.dist(S.bp_at(w, V.v2_x(a), V.v2_y(a)), p), F64.mul(1.0e-4f64, F64.add(1.0f64, m))), a, w, p)

def t_in(+t: F64, +a: F64, +b: F64) -> F64:
  F64.max(F64.min(a, b), F64.min(F64.max(a, b), t))

def bw_go(n: Nat, +w: G.BezP, +c: V.Point, +g: G.GVal, +t0: F64, +dt: F64, +te: F64, +k: F64, +q: V.Vec2, +gq: V.Vec2,
    +acc: V.Vec2) -> V.Vec2:
  match n:
    case 0n: acc
    case 1n+m:
      +p = EF.ev(g, t_in(F64.add(t0, F64.mul(k, dt)), t0, te))
      +q1 = bw_proj(w, p, q)
      +g1 = bg_at(w, c, q1)
      +dv = F64.sub(V.v2_y(q1), V.v2_y(q))
      bw_go(m, w, c, g, t0, dt, te, F64.add(k, 1.0f64), q1, g1,
        V.V2{F64.add(V.v2_x(acc), F64.mul(F64.mul(0.5f64, F64.add(V.v2_x(gq), V.v2_x(g1))), dv)),
          F64.add(V.v2_y(acc), F64.mul(F64.mul(0.5f64, F64.add(V.v2_y(gq), V.v2_y(g1))), dv))})

def bw_k(+n: Nat, +w: G.BezP, +c: V.Point, +k: Ty.EdgeKind, +fw: Bool) -> V.Vec2:
  +g = EF.ek_curve(k)
  +lo = EF.ek_lo(k)
  +hi = EF.ek_hi(k)
  +t0 = Bool.pick(F64, fw, lo, hi)
  +dt = F64.div(Bool.pick(F64, fw, F64.sub(hi, lo), F64.sub(lo, hi)), L.f64_of(n))
  +q0 = S.bp_uv(w, EF.ev(g, t0))
  bw_go(n, w, c, g, t0, dt, Bool.pick(F64, fw, hi, lo), 1.0f64, q0, bg_at(w, c, q0), V.V2{0.0f64, 0.0f64})

def bw_ce(cur: Bool, +n: Nat, +w: G.BezP, +c: V.Point, +k: Ty.EdgeKind, +fw: Bool) -> V.Vec2:
  match cur:
    case True{}: bw_k(n, w, c, k, fw)
    case False{}: V.V2{0.0f64, 0.0f64}

def v2add(+a: V.Vec2, +b: V.Vec2) -> V.Vec2:
  V.V2{F64.add(V.v2_x(a), V.v2_x(b)), F64.add(V.v2_y(a), V.v2_y(b))}

def bw_ces(cs: List<&2, FB.CE>, +n: Nat, +b: FB.KB, +w: G.BezP, +c: V.Point, +acc: V.Vec2) -> V.Vec2:
  match cs:
    case []: acc
    case +h <> +t:
      +k = Ty.ed_kind(FB.edge_at(b, FB.ce_e(h)))
      bw_ces(t, n, b, w, c, v2add(acc, bw_ce(EF.ek_is_curve(k), n, w, c, k, FB.ce_fw(h))))

def bw_lps(ls: List<&2, List<&2, FB.CE>>, +n: Nat, +b: FB.KB, +w: G.BezP, +c: V.Point, +acc: V.Vec2) -> V.Vec2:
  match ls:
    case []: acc
    case +h <> +t: bw_lps(t, n, b, w, c, bw_ces(h, n, b, w, c, acc))

def gap_go(n: Nat, +w: G.BezP, +c: V.Point, +g: G.GVal, +t0: F64, +dt: F64, +te: F64, +k: F64, +q: V.Vec2, +p: V.Point, +d: F64, +acc: V.Vec2) -> V.Vec2:
  match n:
    case 0n: acc
    case 1n+m:
      +p1 = EF.ev(g, t_in(F64.add(t0, F64.mul(k, dt)), t0, te))
      +q1 = bw_proj(w, p1, q)
      +d1 = S.dist(S.bp_at(w, V.v2_x(q1), V.v2_y(q1)), p1)
      +a = F64.mul(F64.mul(2.0f64, F64.max(d, d1)), S.dist(p, p1))
      gap_go(m, w, c, g, t0, dt, te, F64.add(k, 1.0f64), q1, p1, d1,
        V.V2{F64.add(V.v2_x(acc), F64.mul(a, F64.max(S.dist(p, c), S.dist(p1, c)))), F64.add(V.v2_y(acc), a)})

def gap_k(+w: G.BezP, +c: V.Point, +k: Ty.EdgeKind) -> V.Vec2:
  +g = EF.ek_curve(k)
  +lo = EF.ek_lo(k)
  +hi = EF.ek_hi(k)
  +p = EF.ev(g, lo)
  +q = S.bp_uv(w, p)
  gap_go(37n, w, c, g, lo, F64.div(F64.sub(hi, lo), 37.0f64), hi, 1.0f64, q, p, S.dist(S.bp_at(w, V.v2_x(q), V.v2_y(q)), p), V.V2{0.0f64, 0.0f64})

def gap_ce(cur: Bool, +w: G.BezP, +c: V.Point, +k: Ty.EdgeKind) -> V.Vec2:
  match cur:
    case True{}: gap_k(w, c, k)
    case False{}: V.V2{0.0f64, 0.0f64}

def gap_ces(cs: List<&2, FB.CE>, +b: FB.KB, +w: G.BezP, +c: V.Point, +acc: V.Vec2) -> V.Vec2:
  match cs:
    case []: acc
    case +h <> +t:
      +k = Ty.ed_kind(FB.edge_at(b, FB.ce_e(h)))
      gap_ces(t, b, w, c, v2add(acc, gap_ce(EF.ek_is_curve(k), w, c, k)))

def gap_lps(ls: List<&2, List<&2, FB.CE>>, +b: FB.KB, +w: G.BezP, +c: V.Point, +acc: V.Vec2) -> V.Vec2:
  match ls:
    case []: acc
    case +h <> +t: gap_lps(t, b, w, c, gap_ces(h, b, w, c, acc))

def rich(+f: F64, +h: F64) -> F64:
  F64.add(f, F64.div(F64.sub(f, h), 3.0f64))

def rich_e(+f: F64, +h: F64, +r: F64) -> F64:
  F64.add(F64.abs(F64.sub(rich(f, h), rich(h, r))), F64.mul(1.0e-12f64, F64.abs(f)))

def bp_va_w(+w: G.BezP, +b: FB.KB, +fi: Nat, +c: V.Point) -> VA:
  +ls = FB.face_ce(b, fi)
  +f = bw_lps(ls, 96n, b, w, c, V.V2{0.0f64, 0.0f64})
  +h = bw_lps(ls, 48n, b, w, c, V.V2{0.0f64, 0.0f64})
  +r = bw_lps(ls, 24n, b, w, c, V.V2{0.0f64, 0.0f64})
  +gp = gap_lps(ls, b, w, c, V.V2{0.0f64, 0.0f64})
  +dv = F64.sub(V.v2_x(f), V.v2_x(h))
  +da = F64.sub(V.v2_y(f), V.v2_y(h))
  VA{F64.div(F64.add(V.v2_x(f), F64.div(dv, 3.0f64)), 3.0f64), F64.abs(F64.add(V.v2_y(f), F64.div(da, 3.0f64))),
    F64.div(F64.add(rich_e(V.v2_x(f), V.v2_x(h), V.v2_x(r)), V.v2_x(gp)), 3.0f64),
    F64.add(rich_e(V.v2_y(f), V.v2_y(h), V.v2_y(r)), V.v2_y(gp)), True{}}

def bp_va(+s: S.SF, +b: FB.KB, +fi: Nat, +c: V.Point) -> VA:
  match s:
    case S.SF_bp{gw}: bp_va_w(S.gbp(gw), b, fi, c)
    case _: VA{0.0f64, 0.0f64, 0.0f64, 0.0f64, False{}}

def hx_jac(+w: G.Helicoid, +s: F64) -> F64:
  G.Hx{o, u, v, a, +ch, +r0, z0, +dr, +dz} = w
  +r = F64.add(r0, F64.mul(dr, s))
  F64.sqrt(F64.add(F64.mul(F64.mul(r, r), F64.add(F64.mul(dr, dr), F64.mul(dz, dz))), F64.mul(F64.mul(ch, ch), F64.mul(dr, dr))))

def hx_ar_q(qs: List<&2, GQ>, +w: G.Helicoid, +acc: F64) -> F64:
  match qs:
    case []: acc
    case +q <> +t:
      GQ{+x, +wt} = q
      +s = F64.mul(0.5f64, F64.add(1.0f64, x))
      hx_ar_q(t, w, F64.add(acc, F64.mul(F64.mul(0.5f64, wt), hx_jac(w, s))))

def hx_vn(+w: G.Helicoid, +c: V.Point, +t: F64, +s: F64) -> F64:
  S.dot(S.psub(HX.hx_pt(w, t, s), c), HX.hx_nrm_raw(w, t, s))

def hx_vt_q(qs: List<&2, GQ>, +w: G.Helicoid, +c: V.Point, +s: F64, +m: F64, +hw: F64, +acc: F64) -> F64:
  match qs:
    case []: acc
    case +q <> +t:
      GQ{+x, +wt} = q
      hx_vt_q(t, w, c, s, m, hw, F64.add(acc, F64.mul(F64.mul(wt, hw), hx_vn(w, c, F64.add(m, F64.mul(hw, x)), s))))

def hx_vt_sub(n: Nat, +w: G.Helicoid, +c: V.Point, +s: F64, +lo: F64, +dt: F64, +k: F64, +acc: V.Vec2) -> V.Vec2:
  match n:
    case 0n: acc
    case 1n+m:
      +mid = F64.add(lo, F64.mul(F64.add(k, 0.5f64), dt))
      +hw = F64.mul(0.5f64, dt)
      +qw = F64.mul(0.5f64, hw)
      +f8 = hx_vt_q(gl8(), w, c, s, mid, hw, 0.0f64)
      +h8 = F64.add(hx_vt_q(gl8(), w, c, s, F64.sub(mid, qw), qw, 0.0f64), hx_vt_q(gl8(), w, c, s, F64.add(mid, qw), qw, 0.0f64))
      hx_vt_sub(m, w, c, s, lo, dt, F64.add(k, 1.0f64), V.V2{F64.add(V.v2_x(acc), h8), F64.add(V.v2_y(acc), F64.abs(F64.sub(h8, f8)))})

def hx_nt(+span: F64) -> Nat:
  +raw = F64.add(F64.div(span, 1.5707963267948966f64), 1.0f64)
  Nat.max(4n, Nat.min(4096n, U64.to_nat(F64.to_u64(F64.max(1.0f64, F64.min(4096.0f64, raw))))))

def hx_vs_at(+w: G.Helicoid, +c: V.Point, +z0: F64, +z1: F64, +s: F64) -> V.Vec2:
  G.Hx{o, u, v, a, +ch, r0, +hz0, dr, +dz} = w
  +ta = F64.div(F64.sub(F64.sub(z0, hz0), F64.mul(dz, s)), ch)
  +tb = F64.div(F64.sub(F64.sub(z1, hz0), F64.mul(dz, s)), ch)
  +tlo = F64.min(ta, tb)
  +thi = F64.max(ta, tb)
  +n = hx_nt(F64.sub(thi, tlo))
  hx_vt_sub(n, w, c, s, tlo, F64.div(F64.sub(thi, tlo), L.f64_of(n)), 0.0f64, V.V2{0.0f64, 0.0f64})

def hx_vs_q(qs: List<&2, GQ>, +w: G.Helicoid, +c: V.Point, +z0: F64, +z1: F64, +acc: V.Vec2) -> V.Vec2:
  match qs:
    case []: acc
    case +q <> +t:
      GQ{+x, +wt} = q
      +s = F64.mul(0.5f64, F64.add(1.0f64, x))
      +r = hx_vs_at(w, c, z0, z1, s)
      +k = F64.mul(0.5f64, wt)
      hx_vs_q(t, w, c, z0, z1, V.V2{F64.add(V.v2_x(acc), F64.mul(k, V.v2_x(r))), F64.add(V.v2_y(acc), F64.mul(k, V.v2_y(r)))})

def hx_va_ok(ok: Bool, +w: G.Helicoid, +c: V.Point, +z0: F64, +z1: F64, +same: Bool) -> VA:
  match ok:
    case False{}: va0()
    case True{}:
      G.Hx{o, u, v, a, +ch, r0, hz0, dr, dz} = w
      +dt = F64.div(F64.sub(z1, z0), F64.abs(ch))
      +a8 = hx_ar_q(gl8(), w, 0.0f64)
      +a4 = hx_ar_q(gl4(), w, 0.0f64)
      +ar = F64.mul(dt, a8)
      +sla = F64.mul(dt, F64.abs(F64.sub(a8, a4)))
      +vr = hx_vs_q(gl4(), w, c, z0, z1, V.V2{0.0f64, 0.0f64})
      +sg = Bool.pick(F64, same, 1.0f64, F64.neg(1.0f64))
      VA{F64.div(F64.mul(sg, V.v2_x(vr)), 3.0f64), ar, F64.div(V.v2_y(vr), 3.0f64), sla, True{}}

def hx_va_w(+w: G.Helicoid, +b: FB.KB, +fi: Nat, +c: V.Point) -> VA:
  G.Hx{o, u, v, a, +ch, r0, hz0, dr, dz} = w
  +zs = HX.hx_zspan(w, FB.kb_f(b, fi), FB.kb_x(b))
  +z0 = V.v2_x(zs)
  +z1 = V.v2_y(zs)
  hx_va_ok(Bool.and(F64.is_lt(0.0f64, F64.abs(ch)), F64.is_lt(z0, z1)), w, c, z0, z1, FB.face_same(b, fi))

def hx_va(+s: S.SF, +b: FB.KB, +fi: Nat, +c: V.Point) -> VA:
  match s:
    case S.SF_hx{gw}: hx_va_w(S.ghx(gw), b, fi, c)
    case _: va_bad()

def face_kv(+kd: U64, +b: FB.KB, +fi: Nat, +c: V.Point) -> VA:
  match kd:
    case 3u64: cone_va(b, fi, S.sf_of(FB.face_surf(b, fi)), c)
    case 4u64: sph_va(b, fi, c)
    case 5u64: tor_va(b, fi, c)
    case 6u64: bp_va(S.sf_of(FB.face_surf(b, fi)), b, fi, c)
    case 7u64: hx_va(S.sf_of(FB.face_surf(b, fi)), b, fi, c)
    case _: face_va_go(b, fi, c)

def face_va(+b: FB.KB, +fi: Nat, +c: V.Point) -> VA:
  face_kv(S.sf_kind(S.sf_of(FB.face_surf(b, fi))), b, fi, c)

type VQ is Data:
  VQ{ b: FB.KB, c: V.Point }

def va_job(q: VQ, fi: Nat) -> VA:
  VQ{+b, +c} = q
  +i = fi
  face_va(b, i, c)

def vas_fold(xs: List<&2, VA>, +acc: VA) -> VA:
  match xs:
    case []: acc
    case +v <> t: vas_fold(t, va_add(acc, v))

def faces_va(+fs: List<&2, Nat>, +b: FB.KB, +c: V.Point, +acc: VA) -> VA:
  vas_fold(B.pmap_g(~Nat, ~VQ, ~VA, ~va_job, 1, VQ{b, c}, fs), acc)

def vs_box(vs: List<&2, Ty.Vertex>, +lo: V.Point, +hi: V.Point) -> List<&2, V.Point>:
  match vs:
    case []: [lo, hi]
    case +h <> +t:
      +p = Ty.vx_p(h)
      vs_box(t, S.pt(F64.min(S.px(lo), S.px(p)), F64.min(S.py(lo), S.py(p)), F64.min(S.pz(lo), S.pz(p))),
        S.pt(F64.max(S.px(hi), S.px(p)), F64.max(S.py(hi), S.py(p)), F64.max(S.pz(hi), S.pz(p))))

def center_of(+b: FB.KB) -> V.Point:
  +p0 = Ty.vx_p(FB.kb_v(b, 0n))
  +bx = vs_box(Ty.brep_vs(FB.kb_br(b)), p0, p0)
  +lo = L.nth_p(bx, 0n)
  +hi = L.nth_p(bx, 1n)
  S.padd(lo, 0.5f64, S.psub(hi, lo))

def vr_vol(+r: VR) -> I.I:
  VR{vol, ar, ok} = r
  vol

def vr_ar(+r: VR) -> I.I:
  VR{vol, ar, ok} = r
  ar

def vr_ok(+r: VR) -> Bool:
  VR{vol, ar, ok} = r
  ok

def widen(+x: F64, +e: F64) -> I.I:
  +m = F64.add(F64.add(e, F64.mul(F64.abs(x), 1.0e-12f64)), 1.0e-12f64)
  I.I{F64.sub(x, m), F64.add(x, m)}

def brep_vol_k(+b: FB.KB) -> VR:
  +c = center_of(b)
  +a = faces_va(L.nat_range(FB.nfaces(b)), b, c, va0())
  VR{widen(va_vol(a), va_slv(a)), widen(va_ar(a), va_sla(a)), va_ok(a)}


def brep_vol(+b: Ty.Brep) -> VR:
  brep_vol_k(FB.kb_of(b))