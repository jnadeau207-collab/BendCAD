import Base
import ../c00/types.bend as T
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c03/ops.bend as GO
import ./sf.bend as S
import ../c03/bpi.bend as BI
import ./ef.bend as EF
import ./ls.bend as L

type BX is Data:
  BX{ x0: F64, x1: F64, y0: F64, y1: F64, z0: F64, z1: F64 }

type MP is Data:
  MP{ cir: Bool, ph: F64, pr: F64, dh: F64, dr: F64, rad: F64 }

type RX is Data:
  RX{ hs: List<&2, V.Vec2>, bad: Bool }

type IC is Data:
  IC{ kind: U64, curve: G.GVal, closed: Bool, pts: List<&2, V.Point>, why: U64 }

type PL is Data:
  PL{ pts: List<&2, V.Point>, ok: Bool }

type ICS is Data:
  ICS{ ics: List<&2, IC>, why: U64 }

type PD is Data:
  PD{ u0: F64, u1: F64, v0: F64, v1: F64 }

type TR is Data:
  TR{ pts: List<&2, V.Point>, closed: Bool, ok: Bool }

type K5S is Data:
  K5S{ ics: ICS, trs: List<&2, TR> }

type K5P is Data:
  K5P{ sb: S.SF, s1: S.SF, s2: S.SF, h: F64, gs: List<&2, G.GVal>, bx: BX, vd: PD, tb: BX }

type AW is Data:
  AW{ lo: F64, hi: F64, hit: Bool }

type BpTan is Data:
  BpTan_none{}
  BpTan_empty{}
  BpTan_line{ p0: V.Point, p3: V.Point }

def ic_none() -> U64:
  0u64

def ic_line() -> U64:
  1u64

def ic_circle() -> U64:
  2u64

def ic_poly() -> U64:
  3u64

def ic_coinc() -> U64:
  4u64

def ic_refuse() -> U64:
  5u64

def ic_brk() -> U64:
  6u64

def ic_kind(+c: IC) -> U64:
  IC{kind, curve, closed, pts, why} = c
  kind

def ic_curve(+c: IC) -> G.GVal:
  IC{kind, curve, closed, pts, why} = c
  curve

def ic_closed(+c: IC) -> Bool:
  IC{kind, curve, closed, pts, why} = c
  closed

def ic_pts(+c: IC) -> List<&2, V.Point>:
  IC{kind, curve, closed, pts, why} = c
  pts

def ic_why(+c: IC) -> U64:
  IC{kind, curve, closed, pts, why} = c
  why

def ics_ics(+c: ICS) -> List<&2, IC>:
  ICS{ics, why} = c
  ics

def ics_why(+c: ICS) -> U64:
  ICS{ics, why} = c
  why

def ics_of(cs: List<&2, IC>) -> ICS:
  ICS{cs, 0u64}

def gnone() -> G.GVal:
  G.GV_f{0.0f64}

def none_ic() -> IC:
  IC{ic_none(), gnone(), False{}, [], 0u64}

def refuse_ic(+why: U64) -> IC:
  IC{ic_refuse(), gnone(), False{}, [], why}

def why_tangent() -> U64:
  71u64

def why_cert() -> U64:
  72u64

def why_kind() -> U64:
  73u64

def par_eps() -> F64:
  9.094947017729282e-13f64

def par_d(+a: V.Dir, +b: V.Dir) -> Bool:
  F64.is_le(S.dlen(S.cross(a, b)), F64.mul(par_eps(), F64.mul(S.dlen(a), S.dlen(b))))

def par_14(+a: V.Dir, +b: V.Dir) -> Bool:
  F64.is_le(S.dlen(S.cross(a, b)), F64.mul(1.0e-14f64, F64.mul(S.dlen(a), S.dlen(b))))

def perp_14(+a: V.Dir, +b: V.Dir) -> Bool:
  F64.is_le(F64.abs(S.dot(a, b)), F64.mul(1.0e-14f64, F64.mul(S.dlen(a), S.dlen(b))))

def on_ax_14(+p: V.Point, +o: V.Point, +a: V.Dir) -> Bool:
  F64.is_le(S.dlen(S.cross(S.psub(p, o), a)), F64.mul(1.0e-14f64, F64.mul(S.dlen(a), F64.add(1.0f64, S.dist(p, o)))))

def coax(+o1: V.Point, +a1: V.Dir, +o2: V.Point, +a2: V.Dir) -> Bool:
  Bool.and(par_14(a1, a2), on_ax_14(o2, o1, a1))

def eq_12(+x: F64, +sc: F64) -> Bool:
  F64.is_le(F64.abs(x), F64.mul(1.0e-12f64, F64.add(1.0f64, F64.abs(sc))))

def pt_mag(+p: V.Point) -> F64:
  F64.max(F64.abs(S.px(p)), F64.max(F64.abs(S.py(p)), F64.abs(S.pz(p))))

def touch_tol(+x: F64, +y: F64) -> F64:
  F64.mul(1.0e-12f64, F64.add(1.0f64, F64.add(F64.abs(x), F64.abs(y))))

def pt_fin(+p: V.Point) -> Bool:
  Bool.and(F64.is_lt(F64.abs(S.px(p)), 1.0e150f64),
    Bool.and(F64.is_lt(F64.abs(S.py(p)), 1.0e150f64), F64.is_lt(F64.abs(S.pz(p)), 1.0e150f64)))

def pp_same(+o1: V.Point, +o2: V.Point, +n1: V.Dir) -> Bool:
  F64.is_le(F64.abs(S.dot(S.psub(o2, o1), S.dunit(n1))), F64.mul(par_eps(), F64.add(1.0f64, F64.add(pt_mag(o1), pt_mag(o2)))))

def axis_aligned(+d: V.Dir) -> Bool:
  +nz = U64.add(Bool.pick(U64, F64.is_eq(S.dx(d), 0.0f64), 0u64, 1u64),
    U64.add(Bool.pick(U64, F64.is_eq(S.dy(d), 0.0f64), 0u64, 1u64),
      Bool.pick(U64, F64.is_eq(S.dz(d), 0.0f64), 0u64, 1u64)))
  U64.is_eq(nz, 1u64)

def snap_plane(+s: S.SF, +p: V.Point) -> V.Point:
  +n = S.sf_a(s)
  +c = S.dot(S.psub(S.sf_o(s), S.pt(0.0f64, 0.0f64, 0.0f64)), n)
  +x = Bool.pick(F64, F64.is_eq(F64.abs(S.dx(n)), 1.0f64), F64.mul(S.dx(n), c), S.px(p))
  +y = Bool.pick(F64, F64.is_eq(F64.abs(S.dy(n)), 1.0f64), F64.mul(S.dy(n), c), S.py(p))
  +z = Bool.pick(F64, F64.is_eq(F64.abs(S.dz(n)), 1.0f64), F64.mul(S.dz(n), c), S.pz(p))
  S.pt(x, y, z)

def snap_both(+s1: S.SF, +s2: S.SF, +q: V.Point) -> V.Point:
  +q1 = Bool.pick(V.Point, U64.is_eq(S.sf_kind(s1), S.k_plane()), snap_plane(s1, q), q)
  Bool.pick(V.Point, U64.is_eq(S.sf_kind(s2), S.k_plane()), snap_plane(s2, q1), q1)

def pl_pts(+p: PL) -> List<&2, V.Point>:
  PL{pts, ok} = p
  pts

def pl_ok(+p: PL) -> Bool:
  PL{pts, ok} = p
  ok

def one(+c: IC) -> ICS:
  Bool.pick(ICS, U64.is_eq(ic_kind(c), ic_refuse()), ICS{[], ic_why(c)},
    Bool.pick(ICS, U64.is_eq(ic_kind(c), ic_none()), ICS{[], 0u64}, ICS{[c], 0u64}))

def ln_of(+g: G.GVal) -> G.Line3:
  match g:
    case G.GV_ln{w}: w
    case _: G.Ln{S.pt(0.0f64, 0.0f64, 0.0f64), S.dr(1.0f64, 0.0f64, 0.0f64)}

def bx_all() -> BX:
  +inf = F64.div(1.0f64, 0.0f64)
  BX{F64.neg(inf), inf, F64.neg(inf), inf, F64.neg(inf), inf}

def bx_in(+b: BX, +p: V.Point) -> Bool:
  BX{+x0, +x1, +y0, +y1, +z0, +z1} = b
  Bool.and(Bool.and(Bool.and(F64.is_le(x0, S.px(p)), F64.is_le(S.px(p), x1)), Bool.and(F64.is_le(y0, S.py(p)), F64.is_le(S.py(p), y1))),
    Bool.and(F64.is_le(z0, S.pz(p)), F64.is_le(S.pz(p), z1)))

def bx_diag(+b: BX) -> F64:
  BX{+x0, +x1, +y0, +y1, +z0, +z1} = b
  S.dist(S.pt(x0, y0, z0), S.pt(x1, y1, z1))

def bx_is_fin(+b: BX) -> Bool:
  BX{+x0, +x1, +y0, +y1, +z0, +z1} = b
  +d = bx_diag(BX{x0, x1, y0, y1, z0, z1})
  Bool.and(Bool.and(F64.is_lt(0.0f64, d), F64.is_lt(d, 1.0e150f64)),
    Bool.and(F64.is_le(x0, x1), Bool.and(F64.is_le(y0, y1), F64.is_le(z0, z1))))

def bx_pad_k5(+b: BX, +h: F64) -> BX:
  BX{+x0, +x1, +y0, +y1, +z0, +z1} = b
  +e = F64.max(F64.mul(0.05f64, bx_diag(BX{x0, x1, y0, y1, z0, z1})), F64.mul(4.0f64, h))
  BX{F64.sub(x0, e), F64.add(x1, e), F64.sub(y0, e), F64.add(y1, e), F64.sub(z0, e), F64.add(z1, e)}

def bx_cube(+c: V.Point, +e: F64) -> BX:
  BX{F64.sub(S.px(c), e), F64.add(S.px(c), e), F64.sub(S.py(c), e), F64.add(S.py(c), e), F64.sub(S.pz(c), e), F64.add(S.pz(c), e)}

def bx_join_p(ps: List<&2, V.Point>, +b: BX) -> BX:
  match ps:
    case []: b
    case +p <> +t:
      BX{+x0, +x1, +y0, +y1, +z0, +z1} = b
      bx_join_p(t, BX{F64.min(x0, S.px(p)), F64.max(x1, S.px(p)), F64.min(y0, S.py(p)), F64.max(y1, S.py(p)), F64.min(z0, S.pz(p)), F64.max(z1, S.pz(p))})

def bp_bx(+w: G.BezP) -> BX:
  G.Bp{+p00, +p01, +p02, +p03, +p10, +p11, +p12, +p13, +p20, +p21, +p22, +p23, +p30, +p31, +p32, +p33} = w
  +b0 = bx_join_p([p01, p02, p03, p10, p11, p12, p13, p20, p21, p22, p23, p30, p31, p32, p33],
    BX{S.px(p00), S.px(p00), S.py(p00), S.py(p00), S.pz(p00), S.pz(p00)})
  bx_pad_k5(b0, F64.mul(1.0e-3f64, F64.add(1.0f64, bx_diag(b0))))

def sf_bx(+s: S.SF) -> BX:
  match s:
    case S.SF_bp{gw}: bp_bx(S.gbp(gw))
    case _:
      +k = S.sf_kind(s)
      +o = S.sf_o(s)
      +rs = F64.mul(1.02f64, S.sf_r(s))
      +rt = F64.mul(1.02f64, F64.add(S.sf_r(s), S.sf_r2(s)))
      Bool.pick(BX, U64.is_eq(k, S.k_sph()), bx_cube(o, rs),
        Bool.pick(BX, U64.is_eq(k, S.k_tor()), bx_cube(o, rt), bx_all()))

def bx_inter(+a: BX, +b: BX) -> BX:
  BX{+ax0, +ax1, +ay0, +ay1, +az0, +az1} = a
  BX{+bx0, +bx1, +by0, +by1, +bz0, +bz1} = b
  +x0 = F64.max(ax0, bx0)
  +x1 = F64.min(ax1, bx1)
  +y0 = F64.max(ay0, by0)
  +y1 = F64.min(ay1, by1)
  +z0 = F64.max(az0, bz0)
  +z1 = F64.min(az1, bz1)
  +e = {1.0e-3f64 : F64}
  BX{F64.sub(x0, e), F64.add(x1, e), F64.sub(y0, e), F64.add(y1, e), F64.sub(z0, e), F64.add(z1, e)}

def pc_unb_bx(+sp: S.SF, +sc: S.SF) -> BX:
  +n = S.sf_a(sp)
  +a = S.sf_a(sc)
  +an = S.dot(a, n)
  +ok = Bool.and(Bool.not(par_14(a, n)), Bool.not(perp_14(a, n)))
  +hc = F64.div(S.dot(S.psub(S.sf_o(sp), S.sf_o(sc)), n), an)
  +pc = S.padd(S.sf_o(sc), hc, a)
  +ext = F64.add(F64.mul(F64.mul(S.sf_r(sc), F64.add(1.0f64, F64.div(1.0f64, F64.abs(an)))), 1.15f64), 1.0f64)
  Bool.pick(BX, ok, bx_cube(pc, ext), bx_all())

def cc_unb_bx(+s1: S.SF, +s2: S.SF) -> BX:
  +a1 = S.sf_a(s1)
  +a2 = S.sf_a(s2)
  +sn = S.dlen(S.cross(a1, a2))
  +c = S.dot(a1, a2)
  +den = F64.sub(1.0f64, F64.mul(c, c))
  +d = S.psub(S.sf_o(s2), S.sf_o(s1))
  +d1 = S.dot(d, a1)
  +d2 = S.dot(d, a2)
  +t1 = F64.div(F64.sub(d1, F64.mul(c, d2)), den)
  +t2 = F64.div(F64.sub(F64.mul(c, d1), d2), den)
  +p1 = S.padd(S.sf_o(s1), t1, a1)
  +p2 = S.padd(S.sf_o(s2), t2, a2)
  +mid = S.padd(p1, 0.5f64, S.psub(p2, p1))
  +sr = F64.add(S.sf_r(s1), S.sf_r(s2))
  +ext = F64.add(F64.add(F64.mul(F64.mul(sr, F64.add(1.0f64, F64.div(1.0f64, sn))), 1.25f64), S.dist(p1, p2)), 1.0f64)
  Bool.pick(BX, Bool.not(par_14(a1, a2)), bx_cube(mid, ext), bx_all())

def pk_unb_bx(+sp: S.SF, +sk: S.SF) -> BX:
  +n = S.sf_a(sp)
  +num = S.dot(S.psub(S.sf_o(sp), S.sf_o(sk)), n)
  +c = S.dot(n, S.sf_a(sk))
  +ne1 = S.dot(n, S.sf_e1(sk))
  +ne2 = S.dot(n, S.sf_e2(sk))
  +sw = F64.mul(S.sf_r(sk), F64.sqrt(F64.add(F64.mul(ne1, ne1), F64.mul(ne2, ne2))))
  +gap = F64.sub(F64.abs(c), sw)
  +ok = Bool.and(F64.is_lt(1.0e-12f64, gap), F64.is_le(0.0f64, F64.mul(num, c)))
  +hm = F64.div(F64.abs(num), gap)
  +ext = F64.add(F64.mul(F64.mul(hm, F64.add(1.0f64, S.sf_r(sk))), 1.15f64), 1.0f64)
  Bool.pick(BX, ok, bx_cube(S.sf_o(sk), ext), bx_all())

def k5_unb_pair(+s1: S.SF, +s2: S.SF) -> BX:
  +k1 = S.sf_kind(s1)
  +k2 = S.sf_kind(s2)
  +pl = S.k_plane()
  +cy = S.k_cyl()
  +co = S.k_cone()
  Bool.pick(BX, Bool.and(U64.is_eq(k1, pl), U64.is_eq(k2, cy)), pc_unb_bx(s1, s2),
    Bool.pick(BX, Bool.and(U64.is_eq(k1, cy), U64.is_eq(k2, pl)), pc_unb_bx(s2, s1),
      Bool.pick(BX, Bool.and(U64.is_eq(k1, cy), U64.is_eq(k2, cy)), cc_unb_bx(s1, s2),
        Bool.pick(BX, Bool.and(U64.is_eq(k1, pl), U64.is_eq(k2, co)), pk_unb_bx(s1, s2),
          Bool.pick(BX, Bool.and(U64.is_eq(k1, co), U64.is_eq(k2, pl)), pk_unb_bx(s2, s1), bx_all())))))

def k5_box(+s1: S.SF, +s2: S.SF, +bx: BX) -> BX:
  +b1 = sf_bx(s1)
  +b2 = sf_bx(s2)
  +f1 = bx_is_fin(b1)
  +f2 = bx_is_fin(b2)
  Bool.pick(BX, bx_is_fin(bx), bx,
    Bool.pick(BX, Bool.and(f1, f2), bx_inter(b1, b2),
      Bool.pick(BX, f1, b1,
        Bool.pick(BX, f2, b2, k5_unb_pair(s1, s2)))))

def bp_err(+w: G.BezP, +p: V.Point) -> F64:
  +q = S.bp_uv(w, p)
  S.dist(p, S.bp_at(w, V.v2_x(q), V.v2_y(q)))

def sf_err(+s: S.SF, +p: V.Point) -> F64:
  match s:
    case S.SF_bp{gw}: bp_err(S.gbp(gw), p)
    case _: S.sf_dist(s, p)

def k5_on_s2(ok: Bool, +s2: S.SF, +p: V.Point, +tol: F64) -> Bool:
  match ok:
    case False{}: False{}
    case True{}: F64.is_le(sf_err(s2, p), tol)

def k5_on_s1(ok: Bool, +s1: S.SF, +s2: S.SF, +p: V.Point, +tol: F64) -> Bool:
  match ok:
    case False{}: False{}
    case True{}: k5_on_s2(F64.is_le(sf_err(s1, p), tol), s2, p, tol)

def k5_on(+s1: S.SF, +s2: S.SF, +p: V.Point) -> Bool:
  +tol = F64.mul(1.0e-7f64, F64.add(1.0f64, pt_mag(p)))
  k5_on_s1(pt_fin(p), s1, s2, p, tol)

def fr_rad(+s: S.SF) -> F64:
  +k = S.sf_kind(s)
  Bool.pick(F64, Bool.or(U64.is_eq(k, S.k_cyl()), S.is_sph(s)), S.sf_r(s),
    Bool.pick(F64, S.is_tor(s), S.sf_r2(s), F64.div(1.0f64, 0.0f64)))

def fr_side(+w: G.BezP) -> F64:
  G.Bp{+p00, p01, p02, +p03, p10, p11, p12, p13, p20, p21, p22, p23, +p30, p31, p32, +p33} = w
  +sp = BI.bp_span(w)
  +m = F64.min(F64.min(S.dist(p00, p03), S.dist(p30, p33)), F64.min(S.dist(p00, p30), S.dist(p03, p33)))
  F64.min(F64.div(sp, 48.0f64), F64.max(F64.div(m, 8.0f64), F64.mul(1.0e-4f64, sp)))

def fr_span(+s: S.SF) -> F64:
  match s:
    case S.SF_bp{gw}: fr_side(S.gbp(gw))
    case _: F64.div(1.0f64, 0.0f64)

def k5_h(+s1: S.SF, +s2: S.SF, +bx: BX) -> F64:
  +hsf = F64.min(F64.min(fr_span(s1), fr_span(s2)), F64.min(F64.div(fr_rad(s1), 8.0f64), F64.div(fr_rad(s2), 8.0f64)))
  F64.min(hsf, F64.div(bx_diag(bx), 24.0f64))

def pd_at(+lo: F64, +hi: F64, +t: F64) -> F64:
  F64.add(lo, F64.mul(F64.sub(hi, lo), t))

def fr_pt(+s: S.SF, +a: F64, +b: F64, +vd: PD) -> V.Point:
  match s:
    case S.SF_bp{gw}: S.bp_at(S.gbp(gw), a, b)
    case _:
      PD{+u0, +u1, +v0, +v1} = vd
      S.sf_at(s, pd_at(u0, u1, a), pd_at(v0, v1, b))

def fr_tan(+s1: S.SF, +s2: S.SF, +p: V.Point) -> V.Dir:
  S.cross(S.sf_grad(s1, p), S.sf_grad(s2, p))

def k5_tok_g(+g1: V.Dir, +g2: V.Dir, +cr: V.Dir) -> Bool:
  +l1 = S.dlen(g1)
  +l2 = S.dlen(g2)
  Bool.and(Bool.and(F64.is_lt(0.0f64, l1), F64.is_lt(0.0f64, l2)),
    F64.is_lt(F64.mul(1.0e-8f64, F64.mul(l1, l2)), S.dlen(cr)))

def k5_tok(+s1: S.SF, +s2: S.SF, +p: V.Point) -> Bool:
  +g1 = S.sf_grad(s1, p)
  +g2 = S.sf_grad(s2, p)
  k5_tok_g(g1, g2, S.cross(g1, g2))

def fr_dom(+x: F64) -> Bool:
  Bool.and(F64.is_le(F64.neg(0.02f64), x), F64.is_le(x, 1.02f64))

def fr_dom_core(+x: F64) -> Bool:
  Bool.and(F64.is_le(0.0f64, x), F64.is_le(x, 1.0f64))

def fr_in(+s: S.SF, +p: V.Point) -> Bool:
  match s:
    case S.SF_bp{gw}:
      +q = S.bp_uv(S.gbp(gw), p)
      Bool.and(fr_dom(V.v2_x(q)), fr_dom(V.v2_y(q)))
    case _: True{}

def k5_in_core(+s: S.SF, +p: V.Point) -> Bool:
  match s:
    case S.SF_bp{gw}:
      +q = S.bp_uv(S.gbp(gw), p)
      Bool.and(fr_dom_core(V.v2_x(q)), fr_dom_core(V.v2_y(q)))
    case _: True{}

def ang_of(+s: S.SF, +p: V.Point) -> F64:
  +d = S.psub(p, S.sf_o(s))
  S.fatan2(S.dot(d, S.sf_e2(s)), S.dot(d, S.sf_e1(s)))

def rho_of(+s: S.SF, +p: V.Point) -> F64:
  +d = S.psub(p, S.sf_o(s))
  +a = S.sf_a(s)
  S.dlen(S.dadd(d, F64.neg(S.dot(d, a)), a))

def ang_wrap(+t: F64) -> F64:
  Bool.pick(F64, F64.is_lt(S.pi(), t), F64.sub(t, S.two_pi()), Bool.pick(F64, F64.is_le(t, F64.neg(S.pi())), F64.add(t, S.two_pi()), t))

def ang_ds(ps: List<&2, V.Point>, +s: S.SF, +c: F64, +lo: F64, +hi: F64, +hit: Bool) -> AW:
  match ps:
    case []: AW{lo, hi, hit}
    case +h <> +t:
      +d = ang_wrap(F64.sub(ang_of(s, h), c))
      +nh = Bool.or(hit, F64.is_le(rho_of(s, h), 1.0e-9f64))
      ang_ds(t, s, c, F64.min(lo, d), F64.max(hi, d), nh)

def full_win() -> V.Vec2:
  V.V2{0.0f64, S.two_pi()}

def win_of(+c: F64, +aw: AW, +dflt: V.Vec2) -> V.Vec2:
  AW{+lo, +hi, +hit} = aw
  +m = F64.add(F64.mul(0.05f64, F64.sub(hi, lo)), 1.0e-6f64)
  +a = F64.add(c, F64.sub(lo, m))
  +b = F64.add(c, F64.add(hi, m))
  +w = F64.sub(b, a)
  Bool.pick(V.Vec2, Bool.and(Bool.not(hit), Bool.and(F64.is_le(0.0f64, w), F64.is_lt(w, S.pi()))), V.V2{a, b}, dflt)

def bx_corners(+b: BX) -> List<&2, V.Point>:
  BX{+x0, +x1, +y0, +y1, +z0, +z1} = b
  [S.pt(x0, y0, z0), S.pt(x1, y0, z0), S.pt(x0, y1, z0), S.pt(x1, y1, z0),
    S.pt(x0, y0, z1), S.pt(x1, y0, z1), S.pt(x0, y1, z1), S.pt(x1, y1, z1)]

def bx_center(+b: BX) -> V.Point:
  BX{+x0, +x1, +y0, +y1, +z0, +z1} = b
  S.pt(F64.mul(0.5f64, F64.add(x0, x1)), F64.mul(0.5f64, F64.add(y0, y1)), F64.mul(0.5f64, F64.add(z0, z1)))

def bx_win(+b: BX, +s: S.SF) -> V.Vec2:
  +ctr = bx_center(b)
  +c = ang_of(s, ctr)
  +hit0 = F64.is_le(rho_of(s, ctr), 1.0e-9f64)
  +inf = F64.div(1.0f64, 0.0f64)
  win_of(c, ang_ds(bx_corners(b), s, c, inf, F64.neg(inf), hit0), full_win())

def pd_of(+w: V.Vec2, +v: V.Vec2) -> PD:
  PD{V.v2_x(w), V.v2_y(w), V.v2_x(v), V.v2_y(v)}

def bx_hr(+b: BX, +o: V.Point, +a: V.Dir) -> V.Vec2:
  BX{+x0, +x1, +y0, +y1, +z0, +z1} = b
  +c = S.dot(S.psub(bx_center(BX{x0, x1, y0, y1, z0, z1}), o), a)
  +r = F64.mul(0.5f64, F64.add(F64.mul(F64.abs(S.dx(a)), F64.sub(x1, x0)), F64.add(F64.mul(F64.abs(S.dy(a)), F64.sub(y1, y0)), F64.mul(F64.abs(S.dz(a)), F64.sub(z1, z0)))))
  +e = F64.mul(1.0e-9f64, F64.add(F64.abs(c), r))
  V.V2{F64.sub(F64.sub(c, r), e), F64.add(F64.add(c, r), e)}

def max_rho(ps: List<&2, V.Point>, +s: S.SF, +acc: F64) -> F64:
  match ps:
    case []: acc
    case +h <> +t: max_rho(t, s, F64.max(acc, rho_of(s, h)))

def tor_vwin(+bx: BX, +st: S.SF) -> V.Vec2:
  +hr = bx_hr(bx, S.sf_o(st), S.sf_a(st))
  +hlo = V.v2_x(hr)
  +hhi = V.v2_y(hr)
  +rhi = max_rho(bx_corners(bx), st, 0.0f64)
  +rlo = F64.max(0.0f64, F64.sub(rho_of(st, bx_center(bx)), F64.mul(0.5f64, bx_diag(bx))))
  +bigr = S.sf_r(st)
  +t0 = S.sf_t0(st)
  +e = {1.0e-9f64 : F64}
  +intb = Bool.and(Bool.and(F64.is_le(rlo, F64.add(bigr, e)), F64.is_le(F64.sub(bigr, e), rhi)),
    Bool.and(F64.is_le(hlo, e), F64.is_le(F64.neg(e), hhi)))
  +c = F64.sub(S.fatan2(F64.mul(0.5f64, F64.add(hlo, hhi)), F64.sub(F64.mul(0.5f64, F64.add(rlo, rhi)), bigr)), t0)
  +d1 = ang_wrap(F64.sub(F64.sub(S.fatan2(hlo, F64.sub(rlo, bigr)), t0), c))
  +d2 = ang_wrap(F64.sub(F64.sub(S.fatan2(hlo, F64.sub(rhi, bigr)), t0), c))
  +d3 = ang_wrap(F64.sub(F64.sub(S.fatan2(hhi, F64.sub(rlo, bigr)), t0), c))
  +d4 = ang_wrap(F64.sub(F64.sub(S.fatan2(hhi, F64.sub(rhi, bigr)), t0), c))
  +lo = F64.min(F64.min(d1, d2), F64.min(d3, d4))
  +hi = F64.max(F64.max(d1, d2), F64.max(d3, d4))
  win_of(c, AW{lo, hi, intb}, V.V2{F64.neg(S.pi()), S.pi()})

def tor_uwin(ring: Bool, +bx: BX, +st: S.SF) -> V.Vec2:
  match ring:
    case True{}: bx_win(bx, st)
    case False{}: full_win()

def vd_tor(+bx: BX, +st: S.SF) -> PD:
  pd_of(tor_uwin(F64.is_lt(S.sf_r2(st), S.sf_r(st)), bx, st), tor_vwin(bx, st))

def vd_sph(+bx: BX, +ss: S.SF) -> PD:
  +hr = bx_hr(bx, S.sf_o(ss), S.sf_a(ss))
  +r = S.sf_r(ss)
  +v0 = F64.max(F64.neg(r), V.v2_x(hr))
  +v1 = F64.min(r, V.v2_y(hr))
  +vd = Bool.pick(V.Vec2, F64.is_lt(v0, v1), V.V2{v0, v1}, V.V2{F64.neg(r), r})
  pd_of(bx_win(bx, ss), vd)

def cone_win(+w: V.Vec2, +a: F64, +b: F64) -> V.Vec2:
  +pos = Bool.and(F64.is_lt(0.0f64, a), F64.is_lt(0.0f64, b))
  +neg = Bool.and(F64.is_lt(a, 0.0f64), F64.is_lt(b, 0.0f64))
  Bool.pick(V.Vec2, pos, w, Bool.pick(V.Vec2, neg, V.V2{F64.add(V.v2_x(w), S.pi()), F64.add(V.v2_y(w), S.pi())}, full_win()))

def cone_pd(+bx: BX, +sk: S.SF) -> PD:
  +vd = bx_hr(bx, S.sf_o(sk), S.sf_a(sk))
  +k = S.sf_r(sk)
  pd_of(cone_win(bx_win(bx, sk), F64.mul(k, V.v2_x(vd)), F64.mul(k, V.v2_y(vd))), vd)

def pd_of_k(+k: U64, +s: S.SF, +bx: BX) -> PD:
  match k:
    case 6u64: PD{0.0f64, 1.0f64, 0.0f64, 1.0f64}
    case 5u64: vd_tor(bx, s)
    case 4u64: vd_sph(bx, s)
    case 2u64: pd_of(bx_win(bx, s), bx_hr(bx, S.sf_o(s), S.sf_a(s)))
    case 3u64: cone_pd(bx, s)
    case _: pd_of(bx_hr(bx, S.sf_o(s), S.sf_e1(s)), bx_hr(bx, S.sf_o(s), S.sf_e2(s)))

def pd_of_sf(+s: S.SF, +bx: BX) -> PD:
  pd_of_k(S.sf_kind(s), s, bx)

def k5_rank(+s: S.SF) -> U64:
  +k = S.sf_kind(s)
  Bool.pick(U64, U64.is_eq(k, S.k_bp()), 0u64,
    Bool.pick(U64, U64.is_eq(k, S.k_tor()), 1u64,
      Bool.pick(U64, U64.is_eq(k, S.k_sph()), 1u64,
        Bool.pick(U64, U64.is_eq(k, S.k_cyl()), 3u64,
          Bool.pick(U64, U64.is_eq(k, S.k_cone()), 4u64, 5u64)))))

def k5_bound_r(+s: S.SF) -> F64:
  Bool.pick(F64, S.is_tor(s), F64.add(S.sf_r(s), S.sf_r2(s)), S.sf_r(s))

def k5_pick_s1(+s1: S.SF, +s2: S.SF) -> Bool:
  +r1 = k5_rank(s1)
  +r2 = k5_rank(s2)
  Bool.pick(Bool, Bool.and(U64.is_eq(r1, 1u64), U64.is_eq(r2, 1u64)),
    F64.is_le(k5_bound_r(s1), k5_bound_r(s2)),
    U64.is_le(r1, r2))

def pt_seg_d(+a: V.Point, +b: V.Point, +p: V.Point) -> F64:
  +ab = S.psub(b, a)
  +l2 = S.dot(ab, ab)
  +t0 = Bool.pick(F64, F64.is_lt(1.0e-300f64, l2), F64.div(S.dot(S.psub(p, a), ab), l2), 0.0f64)
  +t = F64.max(0.0f64, F64.min(1.0f64, t0))
  S.dist(p, S.padd(a, t, ab))

def seg_match(+a: V.Point, +b: V.Point, +p: V.Point, +tp: V.Dir) -> Bool:
  +ab = S.psub(b, a)
  +l = S.dlen(ab)
  +tol = F64.add(F64.mul(0.12f64, l), F64.mul(1.0e-5f64, F64.add(1.0f64, pt_mag(p))))
  +d = pt_seg_d(a, b, p)
  +al = Bool.pick(Bool, F64.is_lt(1.0e-12f64, l), F64.is_le(0.7f64, F64.abs(S.dot(tp, S.dscale(F64.div(1.0f64, l), ab)))), True{})
  Bool.and(F64.is_le(d, tol), al)

def poly_near_zz(ps: List<&2, V.Point>, zz: Bool, +prev: V.Point, +first: V.Point, +cl: Bool, +p: V.Point, +tp: V.Dir) -> Bool:
  match ps:
    case []:
      match zz:
        case True{}: True{}
        case False{}: Bool.and(cl, seg_match(prev, first, p, tp))
    case +h <> +t:
      match zz:
        case True{}: True{}
        case False{}: poly_near_zz(t, seg_match(prev, h, p, tp), h, first, cl, p, tp)

def tr_near(ps: List<&2, V.Point>, +cl: Bool, +p: V.Point, +tp: V.Dir) -> Bool:
  match ps:
    case []: False{}
    case +h <> +t: poly_near_zz(t, False{}, h, h, cl, p, tp)

def tr_pts(+r: TR) -> List<&2, V.Point>:
  TR{pts, closed, ok} = r
  pts

def tr_closed(+r: TR) -> Bool:
  TR{pts, closed, ok} = r
  closed

def tr_ok(+r: TR) -> Bool:
  TR{pts, closed, ok} = r
  ok

def k5_seen_zz(trs: List<&2, TR>, zz: Bool, +p: V.Point, +tp: V.Dir) -> Bool:
  match trs:
    case []: zz
    case +h <> +t:
      match zz:
        case True{}: True{}
        case False{}: k5_seen_zz(t, tr_near(tr_pts(h), tr_closed(h), p, tp), p, tp)

def k5_seen(trs: List<&2, TR>, +p: V.Point, +tp: V.Dir) -> Bool:
  k5_seen_zz(trs, False{}, p, tp)

def k5_proj(+s1: S.SF, +s2: S.SF, +p0: V.Point) -> V.Point:
  +g1 = S.sf_grad(s1, p0)
  +g2 = S.sf_grad(s2, p0)
  +cr = S.cross(g1, g2)
  +tn = Bool.pick(V.Dir, k5_tok_g(g1, g2, cr), S.dunit(cr), S.perp_of(S.dunit(g1)))
  +q = S.newton2(10n, s1, s2, p0, tn, p0)
  +t2 = S.dunit(fr_tan(s1, s2, q))
  snap_both(s1, s2, S.newton2(4n, s1, s2, q, t2, q))

def fr_dir(+s1: S.SF, +s2: S.SF, +p: V.Point, +d: V.Dir) -> V.Dir:
  +t = S.dunit(fr_tan(s1, s2, p))
  Bool.pick(V.Dir, F64.is_lt(S.dot(t, d), 0.0f64), S.dscale(F64.neg(1.0f64), t), t)

def fr_in2_s2(ok: Bool, +s2: S.SF, +p: V.Point) -> Bool:
  match ok:
    case False{}: False{}
    case True{}: fr_in(s2, p)

def fr_in2_b(inb: Bool, +s1: S.SF, +s2: S.SF, +p: V.Point) -> Bool:
  match inb:
    case False{}: False{}
    case True{}: fr_in2_s2(fr_in(s1, p), s2, p)

def k5_core_s2(ok: Bool, +s2: S.SF, +p: V.Point) -> Bool:
  match ok:
    case False{}: False{}
    case True{}: k5_in_core(s2, p)

def k5_core_b(inb: Bool, +s1: S.SF, +s2: S.SF, +p: V.Point) -> Bool:
  match inb:
    case False{}: False{}
    case True{}: k5_core_s2(k5_in_core(s1, p), s2, p)

def k5_hm_ok(isbp: Bool, +s1: S.SF, +s2: S.SF, +p: V.Point, +q: V.Point, +t: V.Dir, +tq: V.Dir) -> Bool:
  match isbp:
    case True{}: True{}
    case False{}:
      +tqa = Bool.pick(V.Dir, F64.is_lt(S.dot(tq, t), 0.0f64), S.dscale(F64.neg(1.0f64), tq), tq)
      +l = S.dist(p, q)
      +hm = S.padd(S.padd(p, 0.5f64, S.psub(q, p)), F64.mul(0.125f64, l), S.dadd(t, F64.neg(1.0f64), tqa))
      +htol = F64.mul(2.0e-6f64, F64.add(1.0f64, pt_mag(p)))
      Bool.and(F64.is_le(S.sf_dist(s1, hm), htol), F64.is_le(S.sf_dist(s2, hm), htol))

def k5_code(+s1: S.SF, +s2: S.SF, +h: F64, +p: V.Point, +t: V.Dir, +q0: V.Point, +q: V.Point, +st: V.Point, +t0: V.Dir, +cc: Bool, +k: Nat, +tb: BX) -> U64:
  +g1 = S.sf_grad(s1, p)
  +g2 = S.sf_grad(s2, p)
  +gq1 = S.sf_grad(s1, q)
  +gq2 = S.sf_grad(s2, q)
  +crq = S.cross(gq1, gq2)
  +tq = S.dunit(crq)
  +tok = Bool.and(k5_tok_g(g1, g2, S.cross(g1, g2)), k5_tok_g(gq1, gq2, crq))
  +step_ok = Bool.and(k5_on(s1, s2, q), Bool.and(F64.is_le(S.dist(q, q0), F64.mul(0.35f64, h)), F64.is_le(F64.mul(0.5f64, h), S.dot(S.psub(q, p), t))))
  +turn_ok = Bool.and(F64.is_le(0.985f64, F64.abs(S.dot(tq, t))), k5_hm_ok(Bool.or(S.is_bp(s1), S.is_bp(s2)), s1, s2, p, q, t, tq))
  +good = Bool.and(tok, Bool.and(step_ok, turn_ok))
  +cl_tol = F64.add(F64.mul(0.5f64, h), F64.mul(1.0e-5f64, F64.add(1.0f64, pt_mag(st))))
  +cl_cross = Bool.and(F64.is_lt(0.0f64, S.dot(S.psub(st, p), t)), Bool.and(F64.is_le(S.dot(S.psub(st, q), t), 0.0f64), F64.is_le(pt_seg_d(p, q, st), cl_tol)))
  +cl_hit = F64.is_le(S.dist(q, st), F64.mul(0.15f64, h))
  +cl = Bool.and(cc, Bool.and(Nat.is_le(3n, k), Bool.and(F64.is_le(0.5f64, F64.abs(S.dot(tq, t0))), Bool.or(cl_cross, cl_hit))))
  +inq = fr_in2_b(bx_in(tb, q), s1, s2, q)
  Bool.pick(U64, Bool.not(good), 3u64, Bool.pick(U64, cl, 1u64, Bool.pick(U64, inq, 0u64, 2u64)))

def k5_halve(+h0: F64, +h: F64, +s1: S.SF, +s2: S.SF, +bx: BX, +p: V.Point) -> U64:
  +more = F64.is_lt(F64.div(h0, 4096.0f64), h)
  +inb = k5_core_b(bx_in(bx, p), s1, s2, p)
  Bool.pick(U64, more, 9u64, Bool.pick(U64, inb, 7u64, 8u64))

def k5_march(n: Nat, +mode: U64, +s1: S.SF, +s2: S.SF, +h0: F64, +h: F64, +p: V.Point, +q: V.Point, +d: V.Dir, +st: V.Point, +t0: V.Dir,
    +cc: Bool, +k: Nat, +bx: BX, +tb: BX, +acc: List<&2, V.Point>) -> TR:
  match n:
    case 0n: TR{acc, False{}, False{}}
    case 1n+(+m):
      match mode:
        case 9u64:
          +t = fr_dir(s1, s2, p, d)
          +q0 = S.padd(p, h, t)
          +r = snap_both(s1, s2, S.newton2(8n, s1, s2, q0, t, q0))
          k5_march(m, k5_code(s1, s2, h, p, t, q0, r, st, t0, cc, k, tb), s1, s2, h0, h, p, r, t, st, t0, cc, k, bx, tb, acc)
        case 0u64: k5_march(m, 9u64, s1, s2, h0, F64.min(h0, F64.mul(1.5f64, h)), q, q, d, st, t0, cc, Nat.add(k, 1n), bx, tb, q <> acc)
        case 1u64: TR{acc, True{}, True{}}
        case 2u64: TR{q <> acc, False{}, True{}}
        case 3u64: k5_march(m, k5_halve(h0, h, s1, s2, bx, p), s1, s2, h0, F64.mul(0.5f64, h), p, q, d, st, t0, cc, k, bx, tb, acc)
        case 8u64: TR{acc, False{}, True{}}
        case _: TR{acc, False{}, False{}}

def k5_back(cl: Bool, +f: TR, +s1: S.SF, +s2: S.SF, +h: F64, +p0: V.Point, +t0: V.Dir, +bx: BX, +tb: BX) -> TR:
  match cl:
    case True{}: TR{List.reverse(&2, V.Point, tr_pts(f)), True{}, tr_ok(f)}
    case False{}:
      +b = k5_march(3600n, 9u64, s1, s2, h, h, p0, p0, S.dscale(F64.neg(1.0f64), t0), p0, t0, False{}, 0n, bx, tb, [])
      TR{List.append(&2, V.Point, tr_pts(b), List.reverse(&2, V.Point, tr_pts(f))), False{}, Bool.and(tr_ok(f), tr_ok(b))}

def k5_trace(+s1: S.SF, +s2: S.SF, +h: F64, +p0: V.Point, +bx: BX, +tb: BX) -> TR:
  +t0 = S.dunit(fr_tan(s1, s2, p0))
  +f = k5_march(3600n, 9u64, s1, s2, h, h, p0, p0, t0, p0, t0, True{}, 0n, bx, tb, [p0])
  k5_back(tr_closed(f), f, s1, s2, h, p0, t0, bx, tb)

def seg_hits_bx(+a: V.Point, +b: V.Point, +bx: BX) -> Bool:
  BX{+x0, +x1, +y0, +y1, +z0, +z1} = bx
  +okx = Bool.and(F64.is_le(x0, F64.max(S.px(a), S.px(b))), F64.is_le(F64.min(S.px(a), S.px(b)), x1))
  +oky = Bool.and(F64.is_le(y0, F64.max(S.py(a), S.py(b))), F64.is_le(F64.min(S.py(a), S.py(b)), y1))
  +okz = Bool.and(F64.is_le(z0, F64.max(S.pz(a), S.pz(b))), F64.is_le(F64.min(S.pz(a), S.pz(b)), z1))
  Bool.and(okx, Bool.and(oky, okz))

def tr_hits_zz(ps: List<&2, V.Point>, zz: Bool, +prev: V.Point, +first: V.Point, +cl: Bool, +bx: BX) -> Bool:
  match ps:
    case []:
      match zz:
        case True{}: True{}
        case False{}: Bool.or(bx_in(bx, prev), Bool.and(cl, seg_hits_bx(prev, first, bx)))
    case +h <> +t:
      match zz:
        case True{}: True{}
        case False{}: tr_hits_zz(t, seg_hits_bx(prev, h, bx), h, first, cl, bx)

def tr_hits_bx(ps: List<&2, V.Point>, +cl: Bool, +bx: BX) -> Bool:
  match ps:
    case []: False{}
    case +h <> +t: tr_hits_zz(t, bx_in(bx, h), h, h, cl, bx)

def fr_cert(ps: List<&2, V.Point>, +s1: S.SF, +s2: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +acc: List<&2, V.Point>, +ok: Bool) -> PL:
  match ps:
    case []: PL{List.reverse(&2, V.Point, acc), ok}
    case +h <> +t:
      +c = EF.cert_gs(gs, h)
      +need = fr_in2_b(bx_in(bx, h), s1, s2, h)
      fr_cert(t, s1, s2, gs, bx, Bool.pick(V.Point, EF.ct_ok(c), EF.ct_p(c), h) <> acc, Bool.and(ok, Bool.or(Bool.not(need), EF.ct_ok(c))))

def k5_add_go(hit: Bool, +tr: TR, +s1: S.SF, +s2: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +rest: ICS) -> ICS:
  match hit:
    case False{}: rest
    case True{}:
      +pl = fr_cert(tr_pts(tr), s1, s2, gs, bx, [], tr_ok(tr))
      +n = List.length(&2, V.Point, pl_pts(pl))
      +minn = Bool.pick(Nat, tr_closed(tr), 3n, 2n)
      Bool.pick(ICS, Bool.and(pl_ok(pl), Nat.is_le(minn, n)),
        ICS{IC{ic_poly(), gnone(), tr_closed(tr), pl_pts(pl), 0u64} <> ics_ics(rest), ics_why(rest)},
        ICS{ics_ics(rest), why_cert()})

def k5_add(+tr: TR, +s1: S.SF, +s2: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +rest: ICS) -> ICS:
  k5_add_go(tr_hits_bx(tr_pts(tr), tr_closed(tr), bx), tr, s1, s2, gs, bx, rest)

def k5_one(skip: Bool, +p: V.Point, +s1: S.SF, +s2: S.SF, +h: F64, +gs: List<&2, G.GVal>, +bx: BX, +tb: BX, +trs: List<&2, TR>,
    +rest: ICS) -> K5S:
  match skip:
    case True{}: K5S{rest, trs}
    case False{}:
      +tr = k5_trace(s1, s2, h, p, bx, tb)
      K5S{k5_add(tr, s1, s2, gs, bx, rest), tr <> trs}

def k5s_ics(+s: K5S) -> ICS:
  K5S{ics, trs} = s
  ics

def k5s_trs(+s: K5S) -> List<&2, TR>:
  K5S{ics, trs} = s
  trs

def k5_skip_seen(ok: Bool, +trs: List<&2, TR>, +s1: S.SF, +s2: S.SF, +p: V.Point) -> Bool:
  match ok:
    case False{}: True{}
    case True{}: k5_seen(trs, p, S.dunit(fr_tan(s1, s2, p)))

def k5_seed_ok_tok(ok: Bool, +s1: S.SF, +s2: S.SF, +p: V.Point) -> Bool:
  match ok:
    case False{}: False{}
    case True{}: k5_tok(s1, s2, p)

def k5_seed_ok_in(ok: Bool, +s1: S.SF, +s2: S.SF, +p: V.Point, +tb: BX) -> Bool:
  match ok:
    case False{}: False{}
    case True{}: k5_seed_ok_tok(fr_in2_b(bx_in(tb, p), s1, s2, p), s1, s2, p)

def k5_try_pts(ps: List<&2, V.Point>, +c: K5P, +st: K5S) -> K5S:
  match ps:
    case []: st
    case +p0 <> +t:
      K5P{+sb, +s1, +s2, +h, +gs, +bx, +vd, +tb} = c
      +p = k5_proj(s1, s2, p0)
      +ok = k5_seed_ok_in(k5_on(s1, s2, p), s1, s2, p, tb)
      +skip = k5_skip_seen(ok, k5s_trs(st), s1, s2, p)
      k5_try_pts(t, K5P{sb, s1, s2, h, gs, bx, vd, tb}, k5_one(skip, p, s1, s2, h, gs, bx, tb, k5s_trs(st), k5s_ics(st)))

def fr_flip(+a: F64, +b: F64) -> Bool:
  Bool.or(Bool.and(F64.is_lt(a, 0.0f64), F64.is_le(0.0f64, b)), Bool.and(F64.is_le(0.0f64, a), F64.is_lt(b, 0.0f64)))

def fr_frac(+a: F64, +b: F64) -> F64:
  +d = F64.sub(a, b)
  Bool.pick(F64, F64.is_eq(d, 0.0f64), 0.5f64, F64.div(a, d))

def k5_n() -> F64:
  16.0f64

def k5_push_if(+ok: Bool, +p: V.Point, +tb: BX, +acc: List<&2, V.Point>) -> List<&2, V.Point>:
  Bool.pick(List<&2, V.Point>, Bool.and(ok, bx_in(tb, p)), p <> acc, acc)

def k5_leaf(+u0: F64, +u1: F64, +v0: F64, +v1: F64, +sb: S.SF, +so: S.SF, +vd: PD, +tb: BX, +acc: List<&2, V.Point>) -> List<&2, V.Point>:
  +um = F64.mul(0.5f64, F64.add(u0, u1))
  +vm = F64.mul(0.5f64, F64.add(v0, v1))
  +du = F64.sub(u1, u0)
  +dv = F64.sub(v1, v0)
  +p00 = fr_pt(sb, u0, v0, vd)
  +p10 = fr_pt(sb, u1, v0, vd)
  +p01 = fr_pt(sb, u0, v1, vd)
  +p11 = fr_pt(sb, u1, v1, vd)
  +pm = fr_pt(sb, um, vm, vd)
  +f00 = S.sf_f(so, p00)
  +f10 = S.sf_f(so, p10)
  +f01 = S.sf_f(so, p01)
  +f11 = S.sf_f(so, p11)
  +fm = S.sf_f(so, pm)
  +pu = fr_pt(sb, F64.add(u0, F64.mul(du, fr_frac(f00, f10))), v0, vd)
  +pv = fr_pt(sb, u0, F64.add(v0, F64.mul(dv, fr_frac(f00, f01))), vd)
  +pt = fr_pt(sb, F64.add(u0, F64.mul(du, fr_frac(f01, f11))), v1, vd)
  +pr = fr_pt(sb, u1, F64.add(v0, F64.mul(dv, fr_frac(f10, f11))), vd)
  +pd = fr_pt(sb, F64.add(u0, F64.mul(F64.mul(0.5f64, du), fr_frac(f00, fm))), F64.add(v0, F64.mul(F64.mul(0.5f64, dv), fr_frac(f00, fm))), vd)
  +a1 = k5_push_if(fr_flip(f00, f10), pu, tb, acc)
  +a2 = k5_push_if(fr_flip(f00, f01), pv, tb, a1)
  +a3 = k5_push_if(fr_flip(f01, f11), pt, tb, a2)
  +a4 = k5_push_if(fr_flip(f10, f11), pr, tb, a3)
  +a5 = k5_push_if(fr_flip(f00, fm), pd, tb, a4)
  +fmin = F64.min(F64.min(F64.abs(f00), F64.abs(f10)), F64.min(F64.abs(f01), F64.abs(f11)))
  +dip = F64.is_lt(F64.abs(fm), fmin)
  +po = fr_pt(sb, F64.add(u0, F64.mul(0.28f64, du)), F64.add(v0, F64.mul(0.37f64, dv)), vd)
  k5_push_if(dip, po, tb, k5_push_if(dip, pm, tb, a5))

def k5_sub1_go(go: Bool, +u0: F64, +um: F64, +u1: F64, +v0: F64, +vm: F64, +v1: F64, +sb: S.SF, +so: S.SF, +vd: PD, +tb: BX, +acc: List<&2, V.Point>) -> List<&2, V.Point>:
  match go:
    case False{}: acc
    case True{}:
      +a1 = k5_leaf(u0, um, v0, vm, sb, so, vd, tb, acc)
      +a2 = k5_leaf(um, u1, v0, vm, sb, so, vd, tb, a1)
      +a3 = k5_leaf(u0, um, vm, v1, sb, so, vd, tb, a2)
      k5_leaf(um, u1, vm, v1, sb, so, vd, tb, a3)

def k5_sub1(+u0: F64, +u1: F64, +v0: F64, +v1: F64, +sb: S.SF, +so: S.SF, +vd: PD, +tb: BX, +acc: List<&2, V.Point>) -> List<&2, V.Point>:
  +um = F64.mul(0.5f64, F64.add(u0, u1))
  +vm = F64.mul(0.5f64, F64.add(v0, v1))
  +du = F64.sub(u1, u0)
  +dv = F64.sub(v1, v0)
  +p00 = fr_pt(sb, u0, v0, vd)
  +p10 = fr_pt(sb, u1, v0, vd)
  +p01 = fr_pt(sb, u0, v1, vd)
  +p11 = fr_pt(sb, u1, v1, vd)
  +pm = fr_pt(sb, um, vm, vd)
  +f00 = S.sf_f(so, p00)
  +f10 = S.sf_f(so, p10)
  +f01 = S.sf_f(so, p01)
  +f11 = S.sf_f(so, p11)
  +fm = S.sf_f(so, pm)
  +fl1 = fr_flip(f00, f10)
  +fl2 = fr_flip(f00, f01)
  +fl3 = fr_flip(f01, f11)
  +fl4 = fr_flip(f10, f11)
  +flm = fr_flip(f00, fm)
  +anyf = Bool.or(fl1, Bool.or(fl2, Bool.or(fl3, Bool.or(fl4, flm))))
  +pu = fr_pt(sb, F64.add(u0, F64.mul(du, fr_frac(f00, f10))), v0, vd)
  +pv = fr_pt(sb, u0, F64.add(v0, F64.mul(dv, fr_frac(f00, f01))), vd)
  +pt = fr_pt(sb, F64.add(u0, F64.mul(du, fr_frac(f01, f11))), v1, vd)
  +pr = fr_pt(sb, u1, F64.add(v0, F64.mul(dv, fr_frac(f10, f11))), vd)
  +pd = fr_pt(sb, F64.add(u0, F64.mul(F64.mul(0.5f64, du), fr_frac(f00, fm))), F64.add(v0, F64.mul(F64.mul(0.5f64, dv), fr_frac(f00, fm))), vd)
  +a1 = k5_push_if(fl1, pu, tb, acc)
  +a2 = k5_push_if(fl2, pv, tb, a1)
  +a3 = k5_push_if(fl3, pt, tb, a2)
  +a4 = k5_push_if(fl4, pr, tb, a3)
  +a5 = k5_push_if(flm, pd, tb, a4)
  +diag = F64.max(S.dist(p00, p11), S.dist(p10, p01))
  +go = Bool.and(Bool.not(anyf), Bool.and(bx_in(tb, pm), F64.is_le(S.sf_dist(so, pm), F64.mul(0.65f64, diag))))
  k5_sub1_go(go, u0, um, u1, v0, vm, v1, sb, so, vd, tb, a5)

def k5_sub2_go(go: Bool, +u0: F64, +um: F64, +u1: F64, +v0: F64, +vm: F64, +v1: F64, +sb: S.SF, +so: S.SF, +vd: PD, +tb: BX, +acc: List<&2, V.Point>) -> List<&2, V.Point>:
  match go:
    case False{}: acc
    case True{}:
      +a1 = k5_sub1(u0, um, v0, vm, sb, so, vd, tb, acc)
      +a2 = k5_sub1(um, u1, v0, vm, sb, so, vd, tb, a1)
      +a3 = k5_sub1(u0, um, vm, v1, sb, so, vd, tb, a2)
      k5_sub1(um, u1, vm, v1, sb, so, vd, tb, a3)

def k5_cell(+i: F64, +j: F64, +last_i: Bool, +last_j: Bool, +sb: S.SF, +so: S.SF, +vd: PD, +tb: BX, +acc: List<&2, V.Point>) -> List<&2, V.Point>:
  +n = k5_n()
  +u0 = F64.div(i, n)
  +u1 = F64.div(F64.add(i, 1.0f64), n)
  +v0 = F64.div(j, n)
  +v1 = F64.div(F64.add(j, 1.0f64), n)
  +um = F64.div(F64.add(i, 0.5f64), n)
  +vm = F64.div(F64.add(j, 0.5f64), n)
  +p00 = fr_pt(sb, u0, v0, vd)
  +p10 = fr_pt(sb, u1, v0, vd)
  +p01 = fr_pt(sb, u0, v1, vd)
  +p11 = fr_pt(sb, u1, v1, vd)
  +pm = fr_pt(sb, um, vm, vd)
  +f00 = S.sf_f(so, p00)
  +f10 = S.sf_f(so, p10)
  +f01 = S.sf_f(so, p01)
  +f11 = S.sf_f(so, p11)
  +fm = S.sf_f(so, pm)
  +fl1 = fr_flip(f00, f10)
  +fl2 = fr_flip(f00, f01)
  +fl3 = fr_flip(f01, f11)
  +fl4 = fr_flip(f10, f11)
  +flm = fr_flip(f00, fm)
  +anyf = Bool.or(fl1, Bool.or(fl2, Bool.or(fl3, Bool.or(fl4, flm))))
  +pu = fr_pt(sb, F64.div(F64.add(i, fr_frac(f00, f10)), n), v0, vd)
  +pv = fr_pt(sb, u0, F64.div(F64.add(j, fr_frac(f00, f01)), n), vd)
  +pt = fr_pt(sb, F64.div(F64.add(i, fr_frac(f01, f11)), n), v1, vd)
  +pr = fr_pt(sb, u1, F64.div(F64.add(j, fr_frac(f10, f11)), n), vd)
  +a1 = k5_push_if(fl1, pu, tb, acc)
  +a2 = k5_push_if(fl2, pv, tb, a1)
  +a3 = k5_push_if(Bool.and(last_j, fl3), pt, tb, a2)
  +a4 = k5_push_if(Bool.and(last_i, fl4), pr, tb, a3)
  +fmin = F64.min(F64.min(F64.abs(f00), F64.abs(f10)), F64.min(F64.abs(f01), F64.abs(f11)))
  +dip = Bool.or(flm, F64.is_lt(F64.abs(fm), fmin))
  +po = fr_pt(sb, F64.div(F64.add(i, 0.28f64), n), F64.div(F64.add(j, 0.37f64), n), vd)
  +a5 = k5_push_if(dip, po, tb, k5_push_if(dip, pm, tb, a4))
  +diag = F64.max(S.dist(p00, p11), S.dist(p10, p01))
  +go = Bool.and(Bool.not(S.is_bp(so)), Bool.and(Bool.not(anyf), Bool.and(bx_in(tb, pm), F64.is_le(S.sf_dist(so, pm), F64.mul(0.65f64, diag)))))
  k5_sub2_go(go, u0, um, u1, v0, vm, v1, sb, so, vd, tb, a5)

def k5_col(i: Nat, +j: F64, +last_j: Bool, +sb: S.SF, +so: S.SF, +vd: PD, +tb: BX, +acc: List<&2, V.Point>) -> List<&2, V.Point>:
  match i:
    case 0n: acc
    case 1n+(+m):
      k5_col(m, j, last_j, sb, so, vd, tb, k5_cell(L.f64_of(m), j, Nat.is_eq(m, 15n), last_j, sb, so, vd, tb, acc))

def k5_rows(j: Nat, +sb: S.SF, +so: S.SF, +vd: PD, +tb: BX, +acc: List<&2, V.Point>) -> List<&2, V.Point>:
  match j:
    case 0n: acc
    case 1n+(+m):
      k5_rows(m, sb, so, vd, tb, k5_col(16n, L.f64_of(m), Nat.is_eq(m, 15n), sb, so, vd, tb, acc))

def k5_run(fin: Bool, +s1: S.SF, +s2: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  match fin:
    case False{}: ICS{[], why_kind()}
    case True{}:
      +p1 = k5_pick_s1(s1, s2)
      +sb = Bool.pick(S.SF, p1, s1, s2)
      +so = Bool.pick(S.SF, p1, s2, s1)
      +h = k5_h(s1, s2, bx)
      +tb = bx_pad_k5(bx, h)
      +vd = pd_of_sf(sb, bx)
      +cp = {K5P{sb, s1, s2, h, gs, bx, vd, tb} : K5P}
      +st1 = k5_try_pts(hs, cp, K5S{ICS{[], 0u64}, []})
      +st2 = k5_try_pts(k5_rows(16n, sb, so, vd, tb, []), cp, st1)
      k5s_ics(st2)

def k5_solve(+s1: S.SF, +s2: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  +b = k5_box(s1, s2, bx)
  k5_run(bx_is_fin(b), s1, s2, gs, b, hs)

def pp_line(+s1: S.SF, +s2: S.SF) -> IC:
  +n1 = S.sf_a(s1)
  +n2 = S.sf_a(s2)
  +d = S.cross(n1, n2)
  +o1 = S.sf_o(s1)
  +o2 = S.sf_o(s2)
  +c1 = S.dot(S.psub(o1, S.pt(0.0f64, 0.0f64, 0.0f64)), n1)
  +c2 = S.dot(S.psub(o2, S.pt(0.0f64, 0.0f64, 0.0f64)), n2)
  +same = pp_same(o1, o2, n1)
  +p0 = S.pt(Bool.pick(F64, F64.is_eq(S.dx(d), 0.0f64),
      F64.add(F64.mul(S.dx(n1), c1), F64.mul(S.dx(n2), c2)), 0.0f64),
    Bool.pick(F64, F64.is_eq(S.dy(d), 0.0f64), F64.add(F64.mul(S.dy(n1), c1), F64.mul(S.dy(n2), c2)), 0.0f64),
    Bool.pick(F64, F64.is_eq(S.dz(d), 0.0f64), F64.add(F64.mul(S.dz(n1), c1), F64.mul(S.dz(n2), c2)), 0.0f64))
  +ok = Bool.and(axis_aligned(n1), axis_aligned(n2))
  +n12 = S.dot(n1, n2)
  +n11 = S.dot(n1, n1)
  +n22 = S.dot(n2, n2)
  +dd = S.dot(d, d)
  +g = S.padd(S.padd(S.pt(0.0f64, 0.0f64, 0.0f64), F64.div(F64.sub(F64.mul(c1, n22), F64.mul(c2, n12)), dd), n1),
    F64.div(F64.sub(F64.mul(c2, n11), F64.mul(c1, n12)), dd), n2)
  Bool.pick(IC, par_d(n1, n2), Bool.pick(IC, same, IC{ic_coinc(), gnone(), False{}, [], 0u64}, none_ic()),
    IC{ic_line(), G.GV_ln{G.Ln{Bool.pick(V.Point, ok, p0, g), d}}, False{}, [], 0u64})

def pc_delta(+sp: S.SF, +sc: S.SF) -> F64:
  S.dot(S.psub(S.sf_o(sc), S.sf_o(sp)), S.sf_a(sp))

def pc_q(+sp: S.SF, +sc: S.SF) -> F64:
  +d = pc_delta(sp, sc)
  F64.sub(F64.mul(S.sf_r(sc), S.sf_r(sc)), F64.mul(d, d))

def pc_code(+sp: S.SF, +sc: S.SF) -> U64:
  +n = S.sf_a(sp)
  +a = S.sf_a(sc)
  +q = pc_q(sp, sc)
  +r = S.sf_r(sc)
  +tq = F64.mul(1.0e-12f64, F64.mul(r, r))
  Bool.pick(U64, par_14(a, n), 1u64,
    Bool.pick(U64, perp_14(a, n),
      Bool.pick(U64, F64.is_le(F64.abs(q), tq), 3u64, Bool.pick(U64, F64.is_lt(0.0f64, q), 2u64, 4u64)),
      5u64))

def pc_circle(+sp: S.SF, +sc: S.SF) -> IC:
  +o = S.sf_o(sc)
  +a = S.sf_a(sc)
  +n = S.sf_a(sp)
  +h = F64.div(S.dot(S.psub(S.sf_o(sp), o), n), S.dot(a, n))
  IC{ic_circle(), G.GV_cc{G.Cc{S.padd(o, h, a), S.sf_e1(sc), S.sf_e2(sc), S.sf_r(sc)}}, True{}, [], 0u64}

def pc_two(+sp: S.SF, +sc: S.SF) -> ICS:
  +n = S.sf_a(sp)
  +a = S.sf_a(sc)
  +o = S.sf_o(sc)
  +delta = pc_delta(sp, sc)
  +s = F64.sqrt(F64.max(pc_q(sp, sc), 0.0f64))
  +w = S.dunit(S.cross(a, n))
  +l1 = S.padd(S.padd(o, s, w), F64.neg(delta), n)
  +l2 = S.padd(S.padd(o, F64.neg(s), w), F64.neg(delta), n)
  ics_of([IC{ic_line(), G.GV_ln{G.Ln{l1, a}}, False{}, [], 0u64}, IC{ic_line(), G.GV_ln{G.Ln{l2, a}}, False{}, [], 0u64}])

def pc_tan(+sp: S.SF, +sc: S.SF) -> IC:
  +n = S.sf_a(sp)
  +a = S.sf_a(sc)
  IC{ic_line(), G.GV_ln{G.Ln{S.padd(S.sf_o(sc), F64.neg(pc_delta(sp, sc)), n), a}}, False{}, [], 0u64}

def pc_ics_d(+code: U64, +sp: S.SF, +sc: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  match code:
    case 1u64: one(pc_circle(sp, sc))
    case 2u64: pc_two(sp, sc)
    case 3u64: one(pc_tan(sp, sc))
    case 4u64: ICS{[], 0u64}
    case _: k5_solve(sp, sc, gs, bx, hs)

def pc_ics(+sp: S.SF, +sc: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  pc_ics_d(pc_code(sp, sc), sp, sc, gs, bx, hs)

def k_dir(+sk: S.SF, +th: F64) -> V.Dir:
  +k = S.sf_r(sk)
  S.dadd(S.dadd(S.sf_a(sk), F64.mul(k, S.fcos(th)), S.sf_e1(sk)), F64.mul(k, S.fsin(th)), S.sf_e2(sk))

def k_circ(+sk: S.SF, +h: F64) -> IC:
  +o = S.sf_o(sk)
  IC{ic_circle(), G.GV_cc{G.Cc{S.padd(o, h, S.sf_a(sk)), S.sf_e1(sk), S.sf_e2(sk), F64.mul(S.sf_r(sk), h)}}, True{}, [], 0u64}

def pk_code(+sp: S.SF, +sk: S.SF) -> U64:
  +n = S.sf_a(sp)
  +num = S.dot(S.psub(S.sf_o(sp), S.sf_o(sk)), n)
  +c = S.dot(n, S.sf_a(sk))
  +ne1 = S.dot(n, S.sf_e1(sk))
  +ne2 = S.dot(n, S.sf_e2(sk))
  +sw = F64.mul(S.sf_r(sk), F64.sqrt(F64.add(F64.mul(ne1, ne1), F64.mul(ne2, ne2))))
  +side = F64.mul(num, c)
  +sc = F64.add(pt_mag(S.sf_o(sp)), pt_mag(S.sf_o(sk)))
  Bool.pick(U64, eq_12(num, sc), 3u64,
    Bool.pick(U64, F64.is_le(F64.abs(c), sw), 5u64,
      Bool.pick(U64, F64.is_lt(side, 0.0f64), 4u64,
        Bool.pick(U64, par_14(n, S.sf_a(sk)), 1u64, 2u64))))

def apex_ln(+sk: S.SF, +th: F64) -> IC:
  IC{ic_line(), G.GV_ln{G.Ln{S.sf_o(sk), S.dunit(k_dir(sk, th))}}, False{}, [], 0u64}

def pk_apex(+sp: S.SF, +sk: S.SF) -> ICS:
  +n = S.sf_a(sp)
  +c = S.dot(n, S.sf_a(sk))
  +ne1 = S.dot(n, S.sf_e1(sk))
  +ne2 = S.dot(n, S.sf_e2(sk))
  +sw = F64.mul(S.sf_r(sk), F64.sqrt(F64.add(F64.mul(ne1, ne1), F64.mul(ne2, ne2))))
  +x = F64.div(F64.neg(c), sw)
  +phi = S.fatan2(ne2, ne1)
  +dth = S.fatan2(F64.sqrt(F64.max(0.0f64, F64.sub(1.0f64, F64.mul(x, x)))), x)
  +eqs = eq_12(F64.sub(F64.abs(c), sw), sw)
  Bool.pick(ICS, eqs, ics_of([apex_ln(sk, phi)]),
    Bool.pick(ICS, F64.is_lt(F64.abs(c), sw), ics_of([apex_ln(sk, F64.add(phi, dth)), apex_ln(sk, F64.sub(phi, dth))]), ICS{[], 0u64}))

def pk_ics_d(+code: U64, +sp: S.SF, +sk: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  match code:
    case 1u64: one(k_circ(sk, F64.div(S.dot(S.psub(S.sf_o(sp), S.sf_o(sk)), S.sf_a(sp)), S.dot(S.sf_a(sp), S.sf_a(sk)))))
    case 3u64: pk_apex(sp, sk)
    case 4u64: ICS{[], 0u64}
    case _: k5_solve(sp, sk, gs, bx, hs)

def pk_ics(+sp: S.SF, +sk: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  pk_ics_d(pk_code(sp, sk), sp, sk, gs, bx, hs)

def ck_go(+sc: S.SF, +sk: S.SF) -> IC:
  +ok = coax(S.sf_o(sc), S.sf_a(sc), S.sf_o(sk), S.sf_a(sk))
  Bool.pick(IC, ok, k_circ(sk, F64.div(S.sf_r(sc), S.sf_r(sk))), refuse_ic(why_kind()))

def kk_x(+s1: S.SF, +s2: S.SF) -> F64:
  +sg = S.dot(S.sf_a(s1), S.sf_a(s2))
  +x2 = S.dot(S.psub(S.sf_o(s2), S.sf_o(s1)), S.sf_a(s1))
  +k1 = S.sf_r(s1)
  +k2 = S.sf_r(s2)
  F64.div(F64.neg(F64.mul(F64.mul(k2, sg), x2)), F64.sub(k1, F64.mul(k2, sg)))

def kk_go(+s1: S.SF, +s2: S.SF) -> IC:
  +ok = coax(S.sf_o(s1), S.sf_a(s1), S.sf_o(s2), S.sf_a(s2))
  +sg = S.dot(S.sf_a(s1), S.sf_a(s2))
  +x2 = S.dot(S.psub(S.sf_o(s2), S.sf_o(s1)), S.sf_a(s1))
  +den = F64.sub(S.sf_r(s1), F64.mul(S.sf_r(s2), sg))
  +x = kk_x(s1, s2)
  +h2 = F64.mul(sg, F64.sub(x, x2))
  +hit = Bool.and(F64.is_lt(0.0f64, x), F64.is_lt(0.0f64, h2))
  Bool.pick(IC, Bool.not(ok), refuse_ic(why_kind()),
    Bool.pick(IC, eq_12(den, F64.max(S.sf_r(s1), S.sf_r(s2))),
      Bool.pick(IC, eq_12(x2, F64.add(pt_mag(S.sf_o(s1)), pt_mag(S.sf_o(s2)))), IC{ic_coinc(), gnone(), False{}, [], 0u64}, none_ic()),
      Bool.pick(IC, hit, k_circ(s1, x), none_ic())))

def ck_ics(co: Bool, +sc: S.SF, +sk: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  match co:
    case True{}: one(Bool.pick(IC, U64.is_eq(S.sf_kind(sc), S.k_cone()), kk_go(sc, sk), ck_go(sc, sk)))
    case False{}: k5_solve(sc, sk, gs, bx, hs)

def stein_ok(+s1: S.SF, +s2: S.SF) -> Bool:
  +n = S.cross(S.sf_a(s1), S.sf_a(s2))
  +d = S.psub(S.sf_o(s2), S.sf_o(s1))
  +sc = F64.add(F64.max(S.sf_r(s1), S.sf_r(s2)), S.dlen(d))
  Bool.and(Bool.not(par_14(S.sf_a(s1), S.sf_a(s2))),
    Bool.and(eq_12(F64.sub(S.sf_r(s1), S.sf_r(s2)), S.sf_r(s1)), eq_12(S.dot(d, S.dunit(n)), sc)))

def stein_o(+s1: S.SF, +s2: S.SF) -> V.Point:
  +a1 = S.sf_a(s1)
  +a2 = S.sf_a(s2)
  +d = S.psub(S.sf_o(s2), S.sf_o(s1))
  +c = S.dot(a1, a2)
  +den = F64.sub(1.0f64, F64.mul(c, c))
  +t = F64.div(F64.sub(S.dot(d, a1), F64.mul(c, S.dot(d, a2))), den)
  S.padd(S.sf_o(s1), t, a1)

def stein_pt(+s1: S.SF, +o: V.Point, +m: V.Dir, +th: F64) -> V.Point:
  +a = S.sf_a(s1)
  +r = S.sf_r(s1)
  +k = S.dot(S.psub(o, S.sf_o(s1)), m)
  +h = F64.div(F64.sub(k, F64.mul(r, F64.add(F64.mul(S.fcos(th), S.dot(S.sf_e1(s1), m)), F64.mul(S.fsin(th), S.dot(S.sf_e2(s1), m))))), S.dot(a, m))
  S.sf_at(s1, th, h)

def stein_go(n: Nat, +s1: S.SF, +gs: List<&2, G.GVal>, +o: V.Point, +m: V.Dir, +k: F64, +step: F64,
    +acc: List<&2, V.Point>, +ok: Bool) -> PL:
  match n:
    case 0n: PL{List.reverse(&2, V.Point, acc), ok}
    case 1n+mm:
      +c = EF.cert_gs(gs, stein_pt(s1, o, m, F64.mul(k, step)))
      stein_go(mm, s1, gs, o, m, F64.add(k, 1.0f64), step, EF.ct_p(c) <> acc, Bool.and(ok, EF.ct_ok(c)))

def stein(+s1: S.SF, +s2: S.SF, +gs: List<&2, G.GVal>) -> ICS:
  +o = stein_o(s1, s2)
  +a1 = S.sf_a(s1)
  +a2 = S.sf_a(s2)
  +m1 = S.dunit(S.dadd(a1, 1.0f64, a2))
  +m2 = S.dunit(S.dadd(a1, F64.neg(1.0f64), a2))
  +n = S.dunit(S.cross(a1, a2))
  +r = S.sf_r(s1)
  +pp = S.padd(o, r, n)
  +pm = S.padd(o, F64.neg(r), n)
  +step = F64.div(S.two_pi(), 128.0f64)
  +l1 = stein_go(128n, s1, gs, o, m1, 0.0f64, step, [], True{})
  +l2 = stein_go(128n, s1, gs, o, m2, 0.0f64, step, [], True{})
  +okp = Bool.and(EF.on_all(gs, pp), EF.on_all(gs, pm))
  Bool.pick(ICS, Bool.and(okp, Bool.and(pl_ok(l1), pl_ok(l2))),
    ICS{[IC{ic_poly(), gnone(), True{}, pl_pts(l1), 0u64}, IC{ic_poly(), gnone(), True{}, pl_pts(l2), 0u64},
      IC{ic_brk(), gnone(), False{}, [pp, pm], 0u64}], 0u64},
    ICS{[], why_cert()})

def cc_skew_go(st: Bool, +s1: S.SF, +s2: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  match st:
    case True{}: stein(s1, s2, gs)
    case False{}: k5_solve(s1, s2, gs, bx, hs)

def bx_slab(+b: BX) -> Bool:
  BX{+x0, +x1, +y0, +y1, +z0, +z1} = b
  +m = F64.max(F64.max(F64.max(F64.abs(x0), F64.abs(x1)), F64.max(F64.abs(y0), F64.abs(y1))), F64.max(F64.abs(z0), F64.abs(z1)))
  F64.is_le(F64.min(F64.sub(x1, x0), F64.min(F64.sub(y1, y0), F64.sub(z1, z0))), F64.mul(1.0e-5f64, F64.add(1.0f64, m)))

def cc_kiss_d(+d: F64, +r1: F64, +r2: F64, +tol: F64, +slab: Bool) -> Bool:
  Bool.or(F64.is_le(F64.sub(F64.add(r1, r2), tol), d), Bool.and(slab, F64.is_le(F64.abs(F64.sub(d, F64.abs(F64.sub(r1, r2)))), tol)))

def cc_kiss(+s1: S.SF, +s2: S.SF, +bx: BX) -> Bool:
  +o1 = S.sf_o(s1)
  +o2 = S.sf_o(s2)
  +d = F64.abs(S.dot(S.psub(o2, o1), S.dunit(S.cross(S.sf_a(s1), S.sf_a(s2)))))
  cc_kiss_d(d, S.sf_r(s1), S.sf_r(s2), touch_tol(d, F64.add(pt_mag(o1), pt_mag(o2))), bx_slab(bx))

def cc_skew_k(kiss: Bool, +s1: S.SF, +s2: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  match kiss:
    case True{}: ICS{[], 0u64}
    case False{}: cc_skew_go(stein_ok(s1, s2), s1, s2, gs, bx, hs)

def cc_skew(+s1: S.SF, +s2: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  cc_skew_k(cc_kiss(s1, s2, bx), s1, s2, gs, bx, hs)

def cc_par(+s1: S.SF, +s2: S.SF) -> ICS:
  +a = S.sf_a(s1)
  +d = S.psub(S.sf_o(s2), S.sf_o(s1))
  +dp = S.dadd(d, F64.neg(S.dot(d, a)), a)
  +dd = S.dlen(dp)
  +r1 = S.sf_r(s1)
  +r2 = S.sf_r(s2)
  +rm = F64.max(r1, r2)
  +is_coax = eq_12(dd, rm)
  +x = F64.div(F64.add(F64.sub(F64.mul(dd, dd), F64.mul(r2, r2)), F64.mul(r1, r1)), F64.mul(2.0f64, dd))
  +y2 = F64.sub(F64.mul(r1, r1), F64.mul(x, x))
  +ty = F64.mul(1.0e-12f64, F64.mul(rm, rm))
  +y = F64.sqrt(F64.max(0.0f64, y2))
  +u = S.dunit(dp)
  +w = S.cross(a, u)
  +l0 = S.padd(S.sf_o(s1), x, u)
  +l1 = S.padd(l0, y, w)
  +l2 = S.padd(l0, F64.neg(y), w)
  Bool.pick(ICS, is_coax,
    Bool.pick(ICS, eq_12(F64.sub(r1, r2), rm), ics_of([IC{ic_coinc(), gnone(), False{}, [], 0u64}]), ICS{[], 0u64}),
    Bool.pick(ICS, F64.is_le(F64.abs(y2), ty), ics_of([IC{ic_line(), G.GV_ln{G.Ln{l0, a}}, False{}, [], 0u64}]),
      Bool.pick(ICS, F64.is_lt(0.0f64, y2),
        ics_of([IC{ic_line(), G.GV_ln{G.Ln{l1, a}}, False{}, [], 0u64}, IC{ic_line(), G.GV_ln{G.Ln{l2, a}}, False{}, [], 0u64}]),
        ICS{[], 0u64})))

def sp_circ(+c: V.Point, +n: V.Dir, +rho: F64) -> IC:
  +e1 = S.perp_of(n)
  IC{ic_circle(), G.GV_cc{G.Cc{c, e1, S.cross(n, e1), rho}}, True{}, [], 0u64}

def q_ic(+q: F64, +ic: IC) -> IC:
  Bool.pick(IC, F64.is_lt(0.0f64, q), ic, Bool.pick(IC, F64.is_eq(q, 0.0f64), refuse_ic(why_tangent()), none_ic()))

def ps_go(+sp: S.SF, +ss: S.SF) -> IC:
  +n = S.sf_a(sp)
  +dl = S.dot(S.psub(S.sf_o(ss), S.sf_o(sp)), n)
  +r = S.sf_r(ss)
  +q = F64.mul(F64.add(r, dl), F64.sub(r, dl))
  +e1 = S.sf_e1(sp)
  q_ic(q, IC{ic_circle(), G.GV_cc{G.Cc{S.padd(S.sf_o(ss), F64.neg(dl), n), e1, S.cross(n, e1), F64.sqrt(F64.max(0.0f64, q))}}, True{}, [], 0u64})

def sss_go(+s1: S.SF, +s2: S.SF) -> IC:
  +v = S.psub(S.sf_o(s2), S.sf_o(s1))
  +d = S.dlen(v)
  +r1 = S.sf_r(s1)
  +r2 = S.sf_r(s2)
  +x = F64.div(F64.add(F64.mul(d, d), F64.mul(F64.add(r1, r2), F64.sub(r1, r2))), F64.mul(2.0f64, d))
  +q = F64.mul(F64.add(r1, x), F64.sub(r1, x))
  +u = S.dunit(v)
  Bool.pick(IC, F64.is_eq(d, 0.0f64),
    Bool.pick(IC, F64.is_eq(r1, r2), IC{ic_coinc(), gnone(), False{}, [], 0u64}, none_ic()),
    q_ic(q, sp_circ(S.padd(S.sf_o(s1), x, u), u, F64.sqrt(F64.max(0.0f64, q)))))

def two_ics(+a: IC, +b: IC) -> ICS:
  Bool.pick(ICS, U64.is_eq(ic_kind(a), ic_refuse()), ICS{[], ic_why(a)},
    Bool.pick(ICS, U64.is_eq(ic_kind(a), ic_none()), ICS{[], 0u64}, ICS{[a, b], 0u64}))

def cs_coax(+sc: S.SF, +ss: S.SF) -> ICS:
  +a = S.sf_a(sc)
  +hc = S.dot(S.psub(S.sf_o(ss), S.sf_o(sc)), a)
  +rs = S.sf_r(ss)
  +rc = S.sf_r(sc)
  +q = F64.mul(F64.add(rs, rc), F64.sub(rs, rc))
  +tq = F64.mul(1.0e-12f64, F64.mul(F64.max(rs, rc), F64.max(rs, rc)))
  +t = F64.sqrt(F64.max(0.0f64, q))
  +o = S.sf_o(sc)
  Bool.pick(ICS, F64.is_le(F64.abs(q), tq), ics_of([sp_circ(S.padd(o, hc, a), a, rc)]),
    two_ics(q_ic(q, sp_circ(S.padd(o, F64.add(hc, t), a), a, rc)), sp_circ(S.padd(o, F64.sub(hc, t), a), a, rc)))

def cs_go_d(on: Bool, +sc: S.SF, +ss: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  match on:
    case True{}: cs_coax(sc, ss)
    case False{}: k5_solve(sc, ss, gs, bx, hs)

def cs_go_b(+sc: S.SF, +ss: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  cs_go_d(on_ax_14(S.sf_o(ss), S.sf_o(sc), S.sf_a(sc)), sc, ss, gs, bx, hs)

def cs_go(+sc: S.SF, +ss: S.SF, +gs: List<&2, G.GVal>) -> ICS:
  cs_go_b(sc, ss, gs, bx_all(), [])

def ks_root(+k: F64, +hc: F64, +rs: F64, +plus: Bool) -> F64:
  +qa = F64.add(1.0f64, F64.mul(k, k))
  +qq = F64.sub(F64.mul(hc, hc), F64.mul(qa, F64.sub(F64.mul(hc, hc), F64.mul(rs, rs))))
  +sq = F64.sqrt(F64.max(0.0f64, qq))
  F64.div(F64.add(hc, Bool.pick(F64, plus, sq, F64.neg(sq))), qa)

def ks_one(+sk: S.SF, +h: F64) -> IC:
  Bool.pick(IC, F64.is_lt(0.0f64, F64.mul(S.sf_r(sk), h)), k_circ(sk, h), none_ic())

def ks_list(+a: IC, +b: IC) -> ICS:
  +la = Bool.pick(List<&2, IC>, U64.is_eq(ic_kind(a), ic_circle()), [a], [])
  +lb = Bool.pick(List<&2, IC>, U64.is_eq(ic_kind(b), ic_circle()), [b], [])
  ICS{List.append(&2, IC, la, lb), 0u64}

def ks_coax(+sk: S.SF, +ss: S.SF) -> ICS:
  +a = S.sf_a(sk)
  +k = S.sf_r(sk)
  +hc = S.dot(S.psub(S.sf_o(ss), S.sf_o(sk)), a)
  +rs = S.sf_r(ss)
  +qa = F64.add(1.0f64, F64.mul(k, k))
  +qq = F64.sub(F64.mul(hc, hc), F64.mul(qa, F64.sub(F64.mul(hc, hc), F64.mul(rs, rs))))
  +tq = F64.mul(1.0e-12f64, F64.add(1.0f64, F64.mul(qa, F64.add(F64.mul(hc, hc), F64.mul(rs, rs)))))
  Bool.pick(ICS, F64.is_le(F64.abs(qq), tq), ks_list(ks_one(sk, F64.div(hc, qa)), none_ic()),
    Bool.pick(ICS, F64.is_lt(qq, 0.0f64), ICS{[], 0u64},
      ks_list(ks_one(sk, ks_root(k, hc, rs, True{})), ks_one(sk, ks_root(k, hc, rs, False{})))))

def ks_sel_d(on: Bool, +sk: S.SF, +ss: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  match on:
    case True{}: ks_coax(sk, ss)
    case False{}: k5_solve(sk, ss, gs, bx, hs)

def ks_sel(+sk: S.SF, +ss: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  ks_sel_d(on_ax_14(S.sf_o(ss), S.sf_o(sk), S.sf_a(sk)), sk, ss, gs, bx, hs)

def tc(+o: V.Point, +a: V.Dir, +h: F64, +rho: F64) -> IC:
  sp_circ(S.padd(o, h, a), a, rho)

def tc_on(+o: V.Point, +a: V.Dir, +h: F64, +rho: F64, +rest: List<&2, IC>) -> List<&2, IC>:
  Bool.pick(List<&2, IC>, F64.is_lt(0.0f64, rho), tc(o, a, h, rho) <> rest, rest)

def tp_perp(+st: S.SF, +h: F64) -> ICS:
  +o = S.sf_o(st)
  +a = S.sf_a(st)
  +bigr = S.sf_r(st)
  +r = S.sf_r2(st)
  +q = F64.mul(F64.add(r, h), F64.sub(r, h))
  +tq = F64.mul(1.0e-12f64, F64.mul(r, r))
  +w = F64.sqrt(F64.max(0.0f64, q))
  Bool.pick(ICS, F64.is_le(F64.abs(q), tq), ics_of(tc_on(o, a, h, bigr, [])),
    Bool.pick(ICS, F64.is_lt(q, 0.0f64), ICS{[], 0u64},
      ics_of(tc_on(o, a, h, F64.add(bigr, w), tc_on(o, a, h, F64.sub(bigr, w), [])))))

def tp_axial(+sp: S.SF, +st: S.SF) -> ICS:
  +n = S.sf_a(sp)
  +o = S.sf_o(st)
  +w = S.dunit(S.cross(S.sf_a(st), n))
  +bigr = S.sf_r(st)
  +r = S.sf_r2(st)
  ics_of([sp_circ(S.padd(o, bigr, w), n, r), sp_circ(S.padd(o, F64.neg(bigr), w), n, r)])

def ax_dist(+p: V.Point, +o: V.Point, +a: V.Dir) -> F64:
  +v = S.psub(p, o)
  F64.div(S.dlen(S.cross(v, a)), S.dlen(a))

def tp_sep_d(far: Bool, +sp: S.SF, +st: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  match far:
    case True{}: ICS{[], 0u64}
    case False{}: k5_solve(sp, st, gs, bx, hs)

def tp_sep(+n: V.Dir, +a: V.Dir, +dl: F64, +sp: S.SF, +st: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  +c = F64.div(S.dot(a, n), F64.mul(S.dlen(a), S.dlen(n)))
  +ext = F64.add(F64.mul(S.sf_r(st), F64.sqrt(F64.max(0.0f64, F64.sub(1.0f64, F64.mul(c, c))))), S.sf_r2(st))
  +d = F64.div(F64.abs(dl), S.dlen(n))
  +mag = F64.add(pt_mag(S.sf_o(sp)), pt_mag(S.sf_o(st)))
  tp_sep_d(F64.is_lt(F64.sub(ext, touch_tol(ext, mag)), d), sp, st, gs, bx, hs)

def tp_go_d(+code: U64, +dl: F64, +sp: S.SF, +st: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  match code:
    case 1u64: tp_perp(st, S.dot(S.psub(S.sf_o(sp), S.sf_o(st)), S.sf_a(st)))
    case 2u64: tp_axial(sp, st)
    case _: tp_sep(S.sf_a(sp), S.sf_a(st), dl, sp, st, gs, bx, hs)

def tp_go_b(+sp: S.SF, +st: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  +n = S.sf_a(sp)
  +a = S.sf_a(st)
  +dl = S.dot(S.psub(S.sf_o(sp), S.sf_o(st)), n)
  +sc = F64.add(pt_mag(S.sf_o(sp)), pt_mag(S.sf_o(st)))
  +perp = par_14(a, n)
  +axial = Bool.and(perp_14(a, n), eq_12(dl, sc))
  tp_go_d(Bool.pick(U64, perp, 1u64, Bool.pick(U64, axial, 2u64, 0u64)), dl, sp, st, gs, bx, hs)

def tp_go(+sp: S.SF, +st: S.SF, +gs: List<&2, G.GVal>, +bx: BX) -> ICS:
  tp_go_b(sp, st, gs, bx, [])

def tcy_sep_d(far: Bool, +sc: S.SF, +st: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  match far:
    case True{}: ICS{[], 0u64}
    case False{}: k5_solve(sc, st, gs, bx, hs)

def tcy_sep(+sc: S.SF, +st: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  +ac = S.sf_a(sc)
  +at = S.sf_a(st)
  +bigr = S.sf_r(st)
  +r = S.sf_r2(st)
  +rc = S.sf_r(sc)
  +d = ax_dist(S.sf_o(st), S.sf_o(sc), ac)
  +par = F64.is_le(S.dlen(S.cross(ac, at)), F64.mul(1.0e-12f64, F64.mul(S.dlen(ac), S.dlen(at))))
  +mag = F64.add(pt_mag(S.sf_o(sc)), pt_mag(S.sf_o(st)))
  +tol = touch_tol(F64.add(d, bigr), mag)
  +out = F64.is_lt(F64.sub(F64.add(F64.add(bigr, r), rc), tol), d)
  +hole = Bool.and(par, F64.is_lt(F64.sub(F64.add(F64.add(d, r), rc), tol), bigr))
  tcy_sep_d(Bool.or(out, hole), sc, st, gs, bx, hs)

def tcy_c(+sc: S.SF, +c: V.Point, +rc: F64) -> IC:
  IC{ic_circle(), G.GV_cc{G.Cc{c, S.sf_e1(sc), S.sf_e2(sc), rc}}, True{}, [], 0u64}

def tcy_coax(+sc: S.SF, +st: S.SF) -> ICS:
  +o = S.sf_o(st)
  +a = S.sf_a(st)
  +dr = F64.sub(S.sf_r(sc), S.sf_r(st))
  +r = S.sf_r2(st)
  +q = F64.mul(F64.add(r, dr), F64.sub(r, dr))
  +tq = F64.mul(1.0e-12f64, F64.mul(r, r))
  +w = F64.sqrt(F64.max(0.0f64, q))
  +rc = S.sf_r(sc)
  Bool.pick(ICS, F64.is_le(F64.abs(q), tq), ics_of([tcy_c(sc, o, rc)]),
    Bool.pick(ICS, F64.is_lt(q, 0.0f64), ICS{[], 0u64},
      ics_of([tcy_c(sc, S.padd(o, w, a), rc), tcy_c(sc, S.padd(o, F64.neg(w), a), rc)])))

def tcy_go_d(ok: Bool, +sc: S.SF, +st: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  match ok:
    case True{}: tcy_coax(sc, st)
    case False{}: tcy_sep(sc, st, gs, bx, hs)

def tcy_go_b(+sc: S.SF, +st: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  tcy_go_d(coax(S.sf_o(sc), S.sf_a(sc), S.sf_o(st), S.sf_a(st)), sc, st, gs, bx, hs)

def tcy_go(+sc: S.SF, +st: S.SF, +gs: List<&2, G.GVal>, +bx: BX) -> ICS:
  tcy_go_b(sc, st, gs, bx, [])

def bp_d(+p: V.Point, +o: V.Point, +n: V.Dir) -> F64:
  S.dot(S.psub(p, o), n)

def bp_on4(+a: V.Point, +b: V.Point, +c: V.Point, +d: V.Point, +o: V.Point, +n: V.Dir, +tol: F64) -> Bool:
  Bool.and(F64.is_le(F64.abs(bp_d(a, o, n)), tol),
    Bool.and(F64.is_le(F64.abs(bp_d(b, o, n)), tol),
      Bool.and(F64.is_le(F64.abs(bp_d(c, o, n)), tol), F64.is_le(F64.abs(bp_d(d, o, n)), tol))))

def bp_ge4(+a: V.Point, +b: V.Point, +c: V.Point, +d: V.Point, +o: V.Point, +n: V.Dir, +lim: F64) -> Bool:
  Bool.and(F64.is_le(lim, bp_d(a, o, n)),
    Bool.and(F64.is_le(lim, bp_d(b, o, n)),
      Bool.and(F64.is_le(lim, bp_d(c, o, n)), F64.is_le(lim, bp_d(d, o, n)))))

def bp_le4(+a: V.Point, +b: V.Point, +c: V.Point, +d: V.Point, +o: V.Point, +n: V.Dir, +lim: F64) -> Bool:
  Bool.and(F64.is_le(bp_d(a, o, n), lim),
    Bool.and(F64.is_le(bp_d(b, o, n), lim),
      Bool.and(F64.is_le(bp_d(c, o, n), lim), F64.is_le(bp_d(d, o, n), lim))))

def bp_gt4(+a: V.Point, +b: V.Point, +c: V.Point, +d: V.Point, +o: V.Point, +n: V.Dir, +lim: F64) -> Bool:
  Bool.and(F64.is_lt(lim, bp_d(a, o, n)),
    Bool.and(F64.is_lt(lim, bp_d(b, o, n)),
      Bool.and(F64.is_lt(lim, bp_d(c, o, n)), F64.is_lt(lim, bp_d(d, o, n)))))

def bp_lt4(+a: V.Point, +b: V.Point, +c: V.Point, +d: V.Point, +o: V.Point, +n: V.Dir, +lim: F64) -> Bool:
  Bool.and(F64.is_lt(bp_d(a, o, n), lim),
    Bool.and(F64.is_lt(bp_d(b, o, n), lim),
      Bool.and(F64.is_lt(bp_d(c, o, n), lim), F64.is_lt(bp_d(d, o, n), lim))))

def bp_lin4(+a: V.Point, +b: V.Point, +c: V.Point, +d: V.Point, +tol: F64) -> Bool:
  +v = S.psub(d, a)
  +vl = S.dlen(v)
  +t = F64.mul(tol, vl)
  Bool.and(F64.is_lt(tol, vl),
    Bool.and(F64.is_le(S.dlen(S.cross(S.psub(b, a), v)), t),
      F64.is_le(S.dlen(S.cross(S.psub(c, a), v)), t)))

def bp_side_tan(+b0: V.Point, +b1: V.Point, +b2: V.Point, +b3: V.Point,
    +a0: V.Point, +a1: V.Point, +a2: V.Point, +a3: V.Point,
    +c0: V.Point, +c1: V.Point, +c2: V.Point, +c3: V.Point,
    +d0: V.Point, +d1: V.Point, +d2: V.Point, +d3: V.Point,
    +o: V.Point, +n: V.Dir, +tol: F64) -> BpTan:
  +on = bp_on4(b0, b1, b2, b3, o, n, tol)
  +nt = F64.neg(tol)
  +pos = Bool.and(bp_ge4(a0, a1, a2, a3, o, n, nt), Bool.and(bp_gt4(c0, c1, c2, c3, o, n, tol), bp_gt4(d0, d1, d2, d3, o, n, tol)))
  +neg = Bool.and(bp_le4(a0, a1, a2, a3, o, n, tol), Bool.and(bp_lt4(c0, c1, c2, c3, o, n, nt), bp_lt4(d0, d1, d2, d3, o, n, nt)))
  +hit = Bool.and(on, Bool.or(pos, neg))
  Bool.pick(BpTan, hit,
    Bool.pick(BpTan, bp_lin4(b0, b1, b2, b3, tol), BpTan_line{b0, b3}, BpTan_empty{}),
    BpTan_none{})

def bp_tan_or(a: BpTan, +b: BpTan) -> BpTan:
  match a:
    case BpTan_none{}: b
    case BpTan_empty{}: BpTan_empty{}
    case BpTan_line{p0, p3}: BpTan_line{p0, p3}

def bp_pl_tan(+w: G.BezP, +o: V.Point, +n: V.Dir) -> BpTan:
  G.Bp{+p00, +p01, +p02, +p03, +p10, +p11, +p12, +p13, +p20, +p21, +p22, +p23, +p30, +p31, +p32, +p33} = w
  +tol = F64.mul(1.0e-9f64, F64.add(1.0f64, BI.bp_span(w)))
  +tu0 = bp_side_tan(p00, p10, p20, p30, p01, p11, p21, p31, p02, p12, p22, p32, p03, p13, p23, p33, o, n, tol)
  +tu1 = bp_side_tan(p03, p13, p23, p33, p02, p12, p22, p32, p01, p11, p21, p31, p00, p10, p20, p30, o, n, tol)
  +tv0 = bp_side_tan(p00, p01, p02, p03, p10, p11, p12, p13, p20, p21, p22, p23, p30, p31, p32, p33, o, n, tol)
  +tv1 = bp_side_tan(p30, p31, p32, p33, p20, p21, p22, p23, p10, p11, p12, p13, p00, p01, p02, p03, o, n, tol)
  bp_tan_or(tu0, bp_tan_or(tu1, bp_tan_or(tv0, tv1)))

def bp_tan_ln(+p0: V.Point, +p3: V.Point) -> ICS:
  ics_of([IC{ic_line(), G.GV_ln{G.Ln{p0, S.dunit(S.psub(p3, p0))}}, False{}, [], 0u64}])

def bp_ssi_tan(r: BpTan, +s1: S.SF, +s2: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  match r:
    case BpTan_line{p0, p3}: bp_tan_ln(p0, p3)
    case BpTan_empty{}: ICS{[], 0u64}
    case BpTan_none{}: k5_solve(s1, s2, gs, bx, hs)

def bp_ssi_pl(ispl: Bool, +sb: S.SF, +so: S.SF, +s1: S.SF, +s2: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  match ispl:
    case False{}: k5_solve(s1, s2, gs, bx, hs)
    case True{}:
      match sb:
        case S.SF_bp{gw}: bp_ssi_tan(bp_pl_tan(S.gbp(gw), S.sf_o(so), S.dunit(S.sf_a(so))), s1, s2, gs, bx, hs)
        case _: k5_solve(s1, s2, gs, bx, hs)

def bp_ssi(+s1: S.SF, +s2: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  +b1 = S.is_bp(s1)
  +sb = Bool.pick(S.SF, b1, s1, s2)
  +so = Bool.pick(S.SF, b1, s2, s1)
  bp_ssi_pl(U64.is_eq(S.sf_kind(so), S.k_plane()), sb, so, s1, s2, gs, bx, hs)

def mp_of(+s: S.SF, +o: V.Point, +a: V.Dir) -> List<&2, MP>:
  +hc = S.dot(S.psub(S.sf_o(s), o), a)
  +k = S.sf_kind(s)
  +r = S.sf_r(s)
  Bool.pick(List<&2, MP>, U64.is_eq(k, S.k_plane()), [MP{False{}, hc, 0.0f64, 0.0f64, 1.0f64, 0.0f64}],
    Bool.pick(List<&2, MP>, U64.is_eq(k, S.k_cyl()), [MP{False{}, 0.0f64, r, 1.0f64, 0.0f64, 0.0f64}],
      Bool.pick(List<&2, MP>, U64.is_eq(k, S.k_cone()), [MP{False{}, hc, 0.0f64, 1.0f64, r, 0.0f64}, MP{False{}, hc, 0.0f64, 1.0f64, F64.neg(r), 0.0f64}],
        Bool.pick(List<&2, MP>, U64.is_eq(k, S.k_sph()), [MP{True{}, hc, 0.0f64, 0.0f64, 0.0f64, r}],
          [MP{True{}, hc, r, 0.0f64, 0.0f64, S.sf_r2(s)}]))))

def rx_add(+x: RX, +y: RX) -> RX:
  RX{+a, +p} = x
  RX{+b, +q} = y
  RX{List.append(&2, V.Vec2, a, b), Bool.or(p, q)}

def mp_ll(+m: MP, +n: MP, +sc: F64) -> RX:
  MP{c1, +p1h, +p1r, +d1h, +d1r, r1} = m
  MP{c2, +p2h, +p2r, +d2h, +d2r, r2} = n
  +det = F64.sub(F64.mul(d1r, d2h), F64.mul(d1h, d2r))
  +ex = F64.sub(p2h, p1h)
  +ey = F64.sub(p2r, p1r)
  +t = F64.div(F64.sub(F64.mul(ey, d2h), F64.mul(ex, d2r)), det)
  +par = F64.is_le(F64.abs(det), F64.mul(1.0e-12f64, F64.add(F64.abs(F64.mul(d1r, d2h)), F64.abs(F64.mul(d1h, d2r)))))
  +off = F64.abs(F64.sub(F64.mul(ex, d1r), F64.mul(ey, d1h)))
  Bool.pick(RX, par, RX{[], F64.is_le(off, F64.mul(1.0e-12f64, sc))}, RX{[V.V2{F64.add(p1h, F64.mul(t, d1h)), F64.add(p1r, F64.mul(t, d1r))}], False{}})

def mp_lc(+m: MP, +n: MP, +sc: F64) -> RX:
  MP{c1, +ph, +pr, +dh, +dr, r1} = m
  MP{c2, +ch, +cr, d2h, d2r, +rr} = n
  +fh = F64.sub(ph, ch)
  +fr = F64.sub(pr, cr)
  +qa = F64.add(F64.mul(dh, dh), F64.mul(dr, dr))
  +qb = F64.mul(2.0f64, F64.add(F64.mul(fh, dh), F64.mul(fr, dr)))
  +qc = F64.sub(F64.add(F64.mul(fh, fh), F64.mul(fr, fr)), F64.mul(rr, rr))
  +disc = F64.sub(F64.mul(qb, qb), F64.mul(4.0f64, F64.mul(qa, qc)))
  +tan = F64.is_le(F64.abs(disc), F64.mul(1.0e-10f64, F64.mul(qb, qb)))
  +sq = F64.sqrt(F64.max(disc, 0.0f64))
  +t1 = F64.div(F64.sub(F64.neg(qb), sq), F64.mul(2.0f64, qa))
  +t2 = F64.div(F64.add(F64.neg(qb), sq), F64.mul(2.0f64, qa))
  Bool.pick(RX, tan, RX{[], True{}}, Bool.pick(RX, F64.is_lt(disc, 0.0f64), RX{[], False{}},
    RX{[V.V2{F64.add(ph, F64.mul(t1, dh)), F64.add(pr, F64.mul(t1, dr))}, V.V2{F64.add(ph, F64.mul(t2, dh)), F64.add(pr, F64.mul(t2, dr))}], False{}}))

def mp_cc(+m: MP, +n: MP, +sc: F64) -> RX:
  MP{c1, +ah, +ar, d1h, d1r, +r1} = m
  MP{c2, +bh, +br, d2h, d2r, +r2} = n
  +dh = F64.sub(bh, ah)
  +dr = F64.sub(br, ar)
  +d = F64.sqrt(F64.add(F64.mul(dh, dh), F64.mul(dr, dr)))
  +far = Bool.or(F64.is_lt(F64.add(r1, r2), d), F64.is_lt(d, F64.abs(F64.sub(r1, r2))))
  +e = F64.mul(1.0e-12f64, sc)
  +tan = Bool.or(F64.is_le(F64.abs(F64.sub(d, F64.add(r1, r2))), e), F64.is_le(F64.abs(F64.sub(d, F64.abs(F64.sub(r1, r2)))), e))
  +l = F64.div(F64.add(F64.sub(F64.mul(r1, r1), F64.mul(r2, r2)), F64.mul(d, d)), F64.mul(2.0f64, d))
  +hh = F64.sqrt(F64.max(F64.sub(F64.mul(r1, r1), F64.mul(l, l)), 0.0f64))
  +mh = F64.add(ah, F64.mul(F64.div(l, d), dh))
  +mr = F64.add(ar, F64.mul(F64.div(l, d), dr))
  +ux = F64.div(F64.neg(dr), d)
  +uy = F64.div(dh, d)
  Bool.pick(RX, tan, RX{[], True{}}, Bool.pick(RX, Bool.or(far, F64.is_le(d, e)), RX{[], F64.is_le(d, e)},
    RX{[V.V2{F64.add(mh, F64.mul(hh, ux)), F64.add(mr, F64.mul(hh, uy))}, V.V2{F64.sub(mh, F64.mul(hh, ux)), F64.sub(mr, F64.mul(hh, uy))}], False{}}))

def mp_c(+m: MP) -> Bool:
  MP{+c, ph, pr, dh, dr, rad} = m
  c

def mp_x1(a: Bool, b: Bool, +m: MP, +n: MP, +sc: F64) -> RX:
  match a:
    case True{}:
      match b:
        case True{}: mp_cc(m, n, sc)
        case False{}: mp_lc(n, m, sc)
    case False{}:
      match b:
        case True{}: mp_lc(m, n, sc)
        case False{}: mp_ll(m, n, sc)

def mp_x(+m: MP, +n: MP, +sc: F64) -> RX:
  mp_x1(mp_c(m), mp_c(n), m, n, sc)

def mp_row(+m: MP, ns: List<&2, MP>, +sc: F64) -> RX:
  match ns:
    case []: RX{[], False{}}
    case +n <> t: rx_add(mp_x(m, n, sc), mp_row(m, t, sc))

def mp_all(ms: List<&2, MP>, +ns: List<&2, MP>, +sc: F64) -> RX:
  match ms:
    case []: RX{[], False{}}
    case +m <> t: rx_add(mp_row(m, ns, sc), mp_all(t, ns, sc))

def rx_circ(hs: List<&2, V.Vec2>, +o: V.Point, +a: V.Dir, +sc: F64) -> List<&2, IC>:
  match hs:
    case []: []
    case +h <> t:
      +rest = rx_circ(t, o, a, sc)
      Bool.pick(List<&2, IC>, F64.is_lt(F64.mul(1.0e-9f64, sc), V.v2_y(h)), tc(o, a, V.v2_x(h), V.v2_y(h)) <> rest, rest)

def rx_ics(+x: RX, +o: V.Point, +a: V.Dir, +sc: F64) -> ICS:
  RX{+hs, +bad} = x
  Bool.pick(ICS, bad, ICS{[], why_tangent()}, ICS{rx_circ(hs, o, a, sc), 0u64})

def rev_sc(+s1: S.SF, +s2: S.SF) -> F64:
  F64.add(1.0f64, F64.add(F64.add(S.dlen(S.psub(S.sf_o(s1), S.sf_o(s2))), F64.abs(S.sf_r(s1))), F64.add(F64.abs(S.sf_r(s2)), F64.add(F64.abs(S.sf_r2(s1)), F64.abs(S.sf_r2(s2))))))

def rev_ok(+st: S.SF, +so: S.SF) -> Bool:
  Bool.pick(Bool, U64.is_eq(S.sf_kind(so), S.k_sph()), on_ax_14(S.sf_o(so), S.sf_o(st), S.sf_a(st)),
    coax(S.sf_o(st), S.sf_a(st), S.sf_o(so), S.sf_a(so)))

def rev_go2(ok: Bool, +st: S.SF, +so: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  match ok:
    case False{}: k5_solve(st, so, gs, bx, hs)
    case True{}:
      +o = S.sf_o(st)
      +a = S.sf_a(st)
      +sc = rev_sc(st, so)
      rx_ics(mp_all(mp_of(st, o, a), mp_of(so, o, a), sc), o, a, sc)

def rev_go(+s1: S.SF, +s2: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  +t1 = S.is_tor(s1)
  +st = Bool.pick(S.SF, t1, s1, s2)
  +so = Bool.pick(S.SF, t1, s2, s1)
  rev_go2(Bool.and(S.is_tor(st), rev_ok(st, so)), st, so, gs, bx, hs)

def ssi_disp(+code: U64, +s1: S.SF, +s2: S.SF, +gs: List<&2, G.GVal>, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  match code:
    case 0u64: one(pp_line(s1, s2))
    case 1u64: pc_ics(s1, s2, gs, bx, hs)
    case 2u64: pc_ics(s2, s1, gs, bx, hs)
    case 3u64: cc_par(s1, s2)
    case 4u64: cc_skew(s1, s2, gs, bx, hs)
    case 5u64: pk_ics(s1, s2, gs, bx, hs)
    case 6u64: pk_ics(s2, s1, gs, bx, hs)
    case 7u64: ck_ics(coax(S.sf_o(s1), S.sf_a(s1), S.sf_o(s2), S.sf_a(s2)), s1, s2, gs, bx, hs)
    case 8u64: ck_ics(coax(S.sf_o(s1), S.sf_a(s1), S.sf_o(s2), S.sf_a(s2)), s2, s1, gs, bx, hs)
    case 9u64: ck_ics(coax(S.sf_o(s1), S.sf_a(s1), S.sf_o(s2), S.sf_a(s2)), s1, s2, gs, bx, hs)
    case 11u64: one(ps_go(s1, s2))
    case 12u64: one(ps_go(s2, s1))
    case 13u64: one(sss_go(s1, s2))
    case 14u64: cs_go_b(s1, s2, gs, bx, hs)
    case 15u64: cs_go_b(s2, s1, gs, bx, hs)
    case 16u64: ks_sel(s1, s2, gs, bx, hs)
    case 17u64: ks_sel(s2, s1, gs, bx, hs)
    case 18u64: tp_go_b(s1, s2, gs, bx, hs)
    case 19u64: tp_go_b(s2, s1, gs, bx, hs)
    case 20u64: tcy_go_b(s1, s2, gs, bx, hs)
    case 21u64: tcy_go_b(s2, s1, gs, bx, hs)
    case 22u64: bp_ssi(s1, s2, gs, bx, hs)
    case 10u64: rev_go(s1, s2, gs, bx, hs)
    case _: ICS{[], why_kind()}

def to_code(+k1: U64, +k2: U64) -> U64:
  +to = S.k_tor()
  +pl = S.k_plane()
  +cy = S.k_cyl()
  Bool.pick(U64, Bool.and(U64.is_eq(k1, pl), U64.is_eq(k2, to)), 18u64,
    Bool.pick(U64, Bool.and(U64.is_eq(k1, to), U64.is_eq(k2, pl)), 19u64,
      Bool.pick(U64, Bool.and(U64.is_eq(k1, cy), U64.is_eq(k2, to)), 20u64,
        Bool.pick(U64, Bool.and(U64.is_eq(k1, to), U64.is_eq(k2, cy)), 21u64, 10u64))))

def sp_code(+k1: U64, +k2: U64) -> U64:
  +sp = S.k_sph()
  +pl = S.k_plane()
  +cy = S.k_cyl()
  +co = S.k_cone()
  Bool.pick(U64, Bool.and(U64.is_eq(k1, pl), U64.is_eq(k2, sp)), 11u64,
    Bool.pick(U64, Bool.and(U64.is_eq(k1, sp), U64.is_eq(k2, pl)), 12u64,
      Bool.pick(U64, Bool.and(U64.is_eq(k1, sp), U64.is_eq(k2, sp)), 13u64,
        Bool.pick(U64, Bool.and(U64.is_eq(k1, cy), U64.is_eq(k2, sp)), 14u64,
          Bool.pick(U64, Bool.and(U64.is_eq(k1, sp), U64.is_eq(k2, cy)), 15u64,
            Bool.pick(U64, Bool.and(U64.is_eq(k1, co), U64.is_eq(k2, sp)), 16u64,
              Bool.pick(U64, Bool.and(U64.is_eq(k1, sp), U64.is_eq(k2, co)), 17u64, to_code(k1, k2))))))))

def ssi_code_a(+s1: S.SF, +s2: S.SF) -> U64:
  +k1 = S.sf_kind(s1)
  +k2 = S.sf_kind(s2)
  +pl = S.k_plane()
  +cy = S.k_cyl()
  +co = S.k_cone()
  Bool.pick(U64, Bool.and(U64.is_eq(k1, pl), U64.is_eq(k2, pl)), 0u64,
    Bool.pick(U64, Bool.and(U64.is_eq(k1, pl), U64.is_eq(k2, cy)), 1u64,
      Bool.pick(U64, Bool.and(U64.is_eq(k1, cy), U64.is_eq(k2, pl)), 2u64,
        Bool.pick(U64, Bool.and(U64.is_eq(k1, cy), U64.is_eq(k2, cy)),
          Bool.pick(U64, par_14(S.sf_a(s1), S.sf_a(s2)), 3u64, 4u64),
          Bool.pick(U64, Bool.and(U64.is_eq(k1, pl), U64.is_eq(k2, co)), 5u64,
            Bool.pick(U64, Bool.and(U64.is_eq(k1, co), U64.is_eq(k2, pl)), 6u64,
              Bool.pick(U64, Bool.and(U64.is_eq(k1, cy), U64.is_eq(k2, co)), 7u64,
                Bool.pick(U64, Bool.and(U64.is_eq(k1, co), U64.is_eq(k2, cy)), 8u64,
                  Bool.pick(U64, Bool.and(U64.is_eq(k1, co), U64.is_eq(k2, co)), 9u64, sp_code(k1, k2))))))))))

def ssi_code(+s1: S.SF, +s2: S.SF) -> U64:
  Bool.pick(U64, Bool.or(S.is_bp(s1), S.is_bp(s2)), 22u64, ssi_code_a(s1, s2))

def ssi_bh_f(far: Bool, +g1: G.GVal, +g2: G.GVal, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  match far:
    case True{}: ICS{[], 0u64}
    case False{}:
      +s1 = S.sf_of(g1)
      +s2 = S.sf_of(g2)
      ssi_disp(ssi_code(s1, s2), s1, s2, {[g1, g2] : List<&2, G.GVal>}, bx, hs)

def ssi_bh(+g1: G.GVal, +g2: G.GVal, +bx: BX, +hs: List<&2, V.Point>) -> ICS:
  ssi_bh_f(EF.gg_far(g1, g2), g1, g2, bx, hs)

def ssi_b(+g1: G.GVal, +g2: G.GVal, +bx: BX) -> ICS:
  ssi_bh(g1, g2, bx, [])

def ssi(+g1: G.GVal, +g2: G.GVal) -> ICS:
  ssi_b(g1, g2, bx_all())
