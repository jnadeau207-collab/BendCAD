import Base
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c04/types.bend as Ty
import ../c06/iv.bend as I
import ../c06/model.bend as M
import ../c06/build.bend as BD
import ../c06/sx.bend as S
import ../k1/sf.bend as KS
import ../k1/fb.bend as FB
import ../k1/ef.bend as EF
import ../c07/sol.bend as SO
import ../c11/qinterf.bend as QI
import ../base/par.bend as B

type TR is Data:
  TR{ k: U64, ax: F64, ay: F64, bx: F64, by: F64, r: F64, t0: F64, t1: F64, z0: F64, z1: F64, ex: Bool }

type DI is Data:
  DI{ lo: F64, hi: F64 }

type TL is Data:
  TL{ ok: Bool, why: String, ts: List<&2, TR> }

type BX is Data:
  BX{ m: V.Mat3, tx: F64, ty: F64, tz: F64, b: FB.KB }

type TF is Data:
  TF{ code: U64, tr: TR }

type FP is Data:
  FP{ ps: List<&2, V.Point>, curved: Bool, ncs: Nat }

type MG is Data:
  MG{ a: List<&2, TR>, b: List<&2, TR>, ax: F64, ay: F64, bx: F64, by: F64, k: F64, l: F64 }

type RT is Data:
  RT{ ca: F64, sa: F64, ta: F64, cb: F64, sb: F64, tb: F64 }

type AP is Data:
  AP{ a: TR, b: TR, l: F64, d0: F64, d1: F64 }

type AM is Data:
  AM{ p: AP, m: DI }

type EV is Data:
  EV{ ms: List<&2, AM>, hi: F64 }

type KD is Data:
  KD{ l: List<&2, AP>, r: List<&2, AP> }

type RB is Data:
  RB{ ps: List<&2, AP>, hi: F64 }

def ev_ms(+e: EV) -> List<&2, AM>:
  EV{+ms, +hi} = e
  ms

def ev_hi(+e: EV) -> F64:
  EV{+ms, +hi} = e
  hi

def kd_l(+k: KD) -> List<&2, AP>:
  KD{+l, +r} = k
  l

def kd_r(+k: KD) -> List<&2, AP>:
  KD{+l, +r} = k
  r

def rb_ps(+x: RB) -> List<&2, AP>:
  RB{+ps, +hi} = x
  ps

def rb_hi(+x: RB) -> F64:
  RB{+ps, +hi} = x
  hi

def inf() -> F64:
  F64.div(1.0f64, 0.0f64)

def di_min(+a: DI, +b: DI) -> DI:
  DI{+al, +ah} = a
  DI{+bl, +bh} = b
  DI{F64.min(al, bl), F64.min(ah, bh)}

def di_lo(+a: DI) -> F64:
  DI{+l, +h} = a
  l

def di_hi(+a: DI) -> F64:
  DI{+l, +h} = a
  h

def iv2(+x: F64, +y: F64) -> I.I:
  I.iadd(I.isq(I.ipt(x)), I.isq(I.ipt(y)))

def ilen(+x: F64, +y: F64) -> I.I:
  I.isqrt(iv2(x, y))

def iabs(+a: I.I) -> I.I:
  Bool.pick(I.I, F64.is_le(0.0f64, I.i_lo(a)), a, Bool.pick(I.I, F64.is_le(I.i_hi(a), 0.0f64), I.ineg(a),
    I.I{0.0f64, F64.max(F64.neg(I.i_lo(a)), I.i_hi(a))}))

def eps_of(+x: F64) -> F64:
  F64.mul(1.0e-12f64, F64.add(1.0f64, F64.abs(x)))

def di_of(+a: I.I, +e: F64) -> DI:
  DI{F64.max(0.0f64, F64.sub(I.i_lo(a), e)), F64.add(I.i_hi(a), e)}

def pp(+ax: F64, +ay: F64, +bx: F64, +by: F64, +e: F64) -> DI:
  di_of(ilen(F64.sub(bx, ax), F64.sub(by, ay)), e)

def tr_k(+t: TR) -> U64:
  TR{+k, +ax, +ay, +bx, +by, +r, +t0, +t1, +z0, +z1, +xe} = t
  k

def in_rng(+t: F64, +t0: F64, +t1: F64, +tol: F64) -> Bool:
  +full = F64.is_le(F64.sub(KS.two_pi(), 1.0e-9f64), F64.sub(t1, t0))
  +u = F64.add(t0, KS.wrap_to(F64.sub(t, t0), F64.neg(tol)))
  Bool.or(full, F64.is_le(u, F64.add(t1, tol)))

def pt_seg(+px: F64, +py: F64, +ax: F64, +ay: F64, +bx: F64, +by: F64) -> DI:
  +ex = F64.sub(bx, ax)
  +ey = F64.sub(by, ay)
  +dx = F64.sub(px, ax)
  +dy = F64.sub(py, ay)
  +l2 = F64.add(F64.mul(ex, ex), F64.mul(ey, ey))
  +t = F64.div(F64.add(F64.mul(dx, ex), F64.mul(dy, ey)), l2)
  +e = eps_of(F64.max(F64.max(F64.abs(px), F64.abs(py)), F64.max(F64.abs(ax), F64.abs(bx))))
  +ends = di_min(pp(px, py, ax, ay, e), pp(px, py, bx, by, e))
  +cr = I.isub(I.imul(I.ipt(ex), I.ipt(dy)), I.imul(I.ipt(ey), I.ipt(dx)))
  +line = di_of(I.idiv(iabs(cr), I.isqrt(iv2(ex, ey))), e)
  +maybe = Bool.and(F64.is_le(F64.neg(1.0e-9f64), t), F64.is_le(t, F64.add(1.0f64, 1.0e-9f64)))
  +sure = Bool.and(F64.is_lt(1.0e-9f64, t), F64.is_lt(t, F64.sub(1.0f64, 1.0e-9f64)))
  DI{Bool.pick(F64, maybe, F64.min(di_lo(line), di_lo(ends)), di_lo(ends)),
    Bool.pick(F64, sure, F64.min(di_hi(line), di_hi(ends)), di_hi(ends))}

def arc_end(+cx: F64, +cy: F64, +r: F64, +t: F64) -> V.Vec2:
  V.V2{F64.add(cx, F64.mul(r, KS.fcos(t))), F64.add(cy, F64.mul(r, KS.fsin(t)))}

def pt_arc(+px: F64, +py: F64, +cx: F64, +cy: F64, +r: F64, +t0: F64, +t1: F64) -> DI:
  +e = F64.mul(4.0f64, eps_of(F64.add(F64.add(F64.abs(cx), F64.abs(cy)), r)))
  +th = KS.fatan2(F64.sub(py, cy), F64.sub(px, cx))
  +circ = di_of(iabs(I.isub(ilen(F64.sub(px, cx), F64.sub(py, cy)), I.ipt(r))), e)
  +pa = arc_end(cx, cy, r, t0)
  +pb = arc_end(cx, cy, r, t1)
  +ends = di_min(pp(px, py, V.v2_x(pa), V.v2_y(pa), e), pp(px, py, V.v2_x(pb), V.v2_y(pb), e))
  +maybe = in_rng(th, t0, t1, 1.0e-9f64)
  +sure = in_rng(th, t0, t1, F64.neg(1.0e-9f64))
  DI{Bool.pick(F64, maybe, F64.min(di_lo(circ), di_lo(ends)), di_lo(ends)), Bool.pick(F64, sure, F64.min(di_hi(circ), di_hi(ends)), di_hi(ends))}

def orient(+ax: F64, +ay: F64, +bx: F64, +by: F64, +cx: F64, +cy: F64) -> F64:
  F64.sub(F64.mul(F64.sub(bx, ax), F64.sub(cy, ay)), F64.mul(F64.sub(by, ay), F64.sub(cx, ax)))

def cross_maybe(+a1x: F64, +a1y: F64, +b1x: F64, +b1y: F64, +a2x: F64, +a2y: F64, +b2x: F64, +b2y: F64, +tol: F64) -> Bool:
  +o1 = orient(a1x, a1y, b1x, b1y, a2x, a2y)
  +o2 = orient(a1x, a1y, b1x, b1y, b2x, b2y)
  +o3 = orient(a2x, a2y, b2x, b2y, a1x, a1y)
  +o4 = orient(a2x, a2y, b2x, b2y, b1x, b1y)
  Bool.and(F64.is_le(F64.mul(o1, o2), tol), F64.is_le(F64.mul(o3, o4), tol))

def cross_sure(+a1x: F64, +a1y: F64, +b1x: F64, +b1y: F64, +a2x: F64, +a2y: F64, +b2x: F64, +b2y: F64, +tol: F64) -> Bool:
  +o1 = orient(a1x, a1y, b1x, b1y, a2x, a2y)
  +o2 = orient(a1x, a1y, b1x, b1y, b2x, b2y)
  +o3 = orient(a2x, a2y, b2x, b2y, a1x, a1y)
  +o4 = orient(a2x, a2y, b2x, b2y, b1x, b1y)
  Bool.and(F64.is_lt(F64.mul(o1, o2), F64.neg(tol)), F64.is_lt(F64.mul(o3, o4), F64.neg(tol)))

def seg_seg(+t: TR, +u: TR) -> DI:
  TR{+k, +ax, +ay, +bx, +by, +r, +t0, +t1, +z0, +z1, +xe} = t
  TR{+k2, +cx, +cy, +dx, +dy, +r2, +s0, +s1, +w0, +w1, +ye} = u
  +tol = F64.mul(1.0e-12f64, F64.add(1.0f64, F64.mul(F64.add(F64.abs(ax), F64.abs(bx)), F64.add(F64.abs(cx), F64.abs(dx)))))
  +m = di_min(di_min(pt_seg(ax, ay, cx, cy, dx, dy), pt_seg(bx, by, cx, cy, dx, dy)),
    di_min(pt_seg(cx, cy, ax, ay, bx, by), pt_seg(dx, dy, ax, ay, bx, by)))
  +gx = F64.max(F64.sub(F64.min(cx, dx), F64.max(ax, bx)), F64.sub(F64.min(ax, bx), F64.max(cx, dx)))
  +gy = F64.max(F64.sub(F64.min(cy, dy), F64.max(ay, by)), F64.sub(F64.min(ay, by), F64.max(cy, dy)))
  +sep = Bool.or(F64.is_lt(tol, gx), F64.is_lt(tol, gy))
  DI{Bool.pick(F64, Bool.and(Bool.not(sep), cross_maybe(ax, ay, bx, by, cx, cy, dx, dy, tol)), 0.0f64, di_lo(m)),
    Bool.pick(F64, cross_sure(ax, ay, bx, by, cx, cy, dx, dy, tol), 0.0f64, di_hi(m))}

def root_t(+ax: F64, +ay: F64, +ex: F64, +ey: F64, +cx: F64, +cy: F64, +r: F64, +plus: Bool) -> F64:
  +fx = F64.sub(ax, cx)
  +fy = F64.sub(ay, cy)
  +qa = F64.add(F64.mul(ex, ex), F64.mul(ey, ey))
  +qb = F64.mul(2.0f64, F64.add(F64.mul(fx, ex), F64.mul(fy, ey)))
  +qc = F64.sub(F64.add(F64.mul(fx, fx), F64.mul(fy, fy)), F64.mul(r, r))
  +dd = F64.sub(F64.mul(qb, qb), F64.mul(4.0f64, F64.mul(qa, qc)))
  Bool.pick(F64, F64.is_lt(dd, 0.0f64), F64.nan(),
    F64.div(F64.add(F64.neg(qb), Bool.pick(F64, plus, F64.sqrt(dd), F64.neg(F64.sqrt(dd)))), F64.mul(2.0f64, qa)))

def hit_arc(+t: F64, +ax: F64, +ay: F64, +ex: F64, +ey: F64, +cx: F64, +cy: F64, +t0: F64, +t1: F64, +tol: F64) -> Bool:
  +px = F64.add(ax, F64.mul(t, ex))
  +py = F64.add(ay, F64.mul(t, ey))
  Bool.and(Bool.and(F64.is_le(F64.neg(tol), t), F64.is_le(t, F64.add(1.0f64, tol))), in_rng(KS.fatan2(F64.sub(py, cy), F64.sub(px, cx)), t0, t1, tol))

def seg_arc(+s: TR, +a: TR) -> DI:
  TR{+k, +ax, +ay, +bx, +by, +r0, +q0, +q1, +z0, +z1, +xe} = s
  TR{+k2, +cx, +cy, +dx, +dy, +r, +t0, +t1, +w0, +w1, +ye} = a
  +ex = F64.sub(bx, ax)
  +ey = F64.sub(by, ay)
  +pa = arc_end(cx, cy, r, t0)
  +pb = arc_end(cx, cy, r, t1)
  +ends = di_min(di_min(pt_arc(ax, ay, cx, cy, r, t0, t1), pt_arc(bx, by, cx, cy, r, t0, t1)),
    di_min(pt_seg(V.v2_x(pa), V.v2_y(pa), ax, ay, bx, by), pt_seg(V.v2_x(pb), V.v2_y(pb), ax, ay, bx, by)))
  +l2 = F64.add(F64.mul(ex, ex), F64.mul(ey, ey))
  +tf = F64.div(F64.add(F64.mul(F64.sub(cx, ax), ex), F64.mul(F64.sub(cy, ay), ey)), l2)
  +e = F64.mul(4.0f64, eps_of(F64.add(F64.add(F64.abs(cx), F64.abs(cy)), F64.add(r, F64.add(F64.abs(ax), F64.abs(bx))))))
  +cr = I.isub(I.imul(I.ipt(ex), I.ipt(F64.sub(cy, ay))), I.imul(I.ipt(ey), I.ipt(F64.sub(cx, ax))))
  +h = I.idiv(iabs(cr), I.isqrt(iv2(ex, ey)))
  +foot = di_of(iabs(I.isub(h, I.ipt(r))), e)
  +fin = hit_arc(tf, ax, ay, ex, ey, cx, cy, t0, t1, 1.0e-9f64)
  +fsure = Bool.and(hit_arc(tf, ax, ay, ex, ey, cx, cy, t0, t1, F64.neg(1.0e-9f64)), F64.is_le(0.0f64, I.i_lo(I.isub(h, I.ipt(r)))))
  +ta = root_t(ax, ay, ex, ey, cx, cy, r, True{})
  +tb = root_t(ax, ay, ex, ey, cx, cy, r, False{})
  +hits = Bool.or(hit_arc(ta, ax, ay, ex, ey, cx, cy, t0, t1, 1.0e-9f64), hit_arc(tb, ax, ay, ex, ey, cx, cy, t0, t1, 1.0e-9f64))
  +hsure = Bool.or(hit_arc(ta, ax, ay, ex, ey, cx, cy, t0, t1, F64.neg(1.0e-6f64)), hit_arc(tb, ax, ay, ex, ey, cx, cy, t0, t1, F64.neg(1.0e-6f64)))
  +lo1 = Bool.pick(F64, fin, F64.min(di_lo(foot), di_lo(ends)), di_lo(ends))
  +hi1 = Bool.pick(F64, fsure, F64.min(di_hi(foot), di_hi(ends)), di_hi(ends))
  DI{Bool.pick(F64, hits, 0.0f64, lo1), Bool.pick(F64, hsure, 0.0f64, hi1)}

def circ_hit(+c1x: F64, +c1y: F64, +r1: F64, +a0: F64, +a1: F64, +c2x: F64, +c2y: F64, +r2: F64, +b0: F64, +b1: F64,
    +tol: F64, +sgn: F64) -> Bool:
  +dx = F64.sub(c2x, c1x)
  +dy = F64.sub(c2y, c1y)
  +d = F64.sqrt(F64.add(F64.mul(dx, dx), F64.mul(dy, dy)))
  +x = F64.div(F64.add(F64.mul(d, d), F64.sub(F64.mul(r1, r1), F64.mul(r2, r2))), F64.mul(2.0f64, d))
  +y2 = F64.sub(F64.mul(r1, r1), F64.mul(x, x))
  +y = F64.mul(sgn, F64.sqrt(F64.max(0.0f64, y2)))
  +px = F64.add(c1x, F64.div(F64.sub(F64.mul(x, dx), F64.mul(y, dy)), d))
  +py = F64.add(c1y, F64.div(F64.add(F64.mul(x, dy), F64.mul(y, dx)), d))
  Bool.and(F64.is_le(F64.neg(tol), y2), Bool.and(in_rng(KS.fatan2(F64.sub(py, c1y), F64.sub(px, c1x)), a0, a1, tol),
    in_rng(KS.fatan2(F64.sub(py, c2y), F64.sub(px, c2x)), b0, b1, tol)))

def line_cand(+c1x: F64, +c1y: F64, +r1: F64, +a0: F64, +a1: F64, +c2x: F64, +c2y: F64, +r2: F64, +b0: F64, +b1: F64,
    +s1: F64, +s2: F64, +e: F64) -> DI:
  +dx = F64.sub(c2x, c1x)
  +dy = F64.sub(c2y, c1y)
  +th = KS.fatan2(dy, dx)
  +t1 = Bool.pick(F64, F64.is_lt(0.0f64, s1), th, F64.add(th, KS.pi()))
  +t2 = Bool.pick(F64, F64.is_lt(0.0f64, s2), F64.add(th, KS.pi()), th)
  +d = ilen(dx, dy)
  +v = di_of(iabs(I.isub(I.isub(d, I.imul(I.ipt(s1), I.ipt(r1))), I.imul(I.ipt(s2), I.ipt(r2)))), e)
  +maybe = Bool.and(in_rng(t1, a0, a1, 1.0e-9f64), in_rng(t2, b0, b1, 1.0e-9f64))
  +sure = Bool.and(in_rng(t1, a0, a1, F64.neg(1.0e-9f64)), in_rng(t2, b0, b1, F64.neg(1.0e-9f64)))
  DI{Bool.pick(F64, maybe, di_lo(v), inf()), Bool.pick(F64, sure, di_hi(v), inf())}

def aa_ends(+cx: F64, +cy: F64, +r: F64, +t0: F64, +t1: F64, +ex: F64, +ey: F64, +q: F64, +s0: F64, +s1: F64) -> DI:
  +pa = arc_end(cx, cy, r, t0)
  +pb = arc_end(cx, cy, r, t1)
  +qa = arc_end(ex, ey, q, s0)
  +qb = arc_end(ex, ey, q, s1)
  di_min(di_min(pt_arc(V.v2_x(pa), V.v2_y(pa), ex, ey, q, s0, s1), pt_arc(V.v2_x(pb), V.v2_y(pb), ex, ey, q, s0, s1)),
    di_min(pt_arc(V.v2_x(qa), V.v2_y(qa), cx, cy, r, t0, t1), pt_arc(V.v2_x(qb), V.v2_y(qb), cx, cy, r, t0, t1)))

def aa_line(+cx: F64, +cy: F64, +r: F64, +t0: F64, +t1: F64, +ex: F64, +ey: F64, +q: F64, +s0: F64, +s1: F64, +e: F64) -> DI:
  di_min(di_min(line_cand(cx, cy, r, t0, t1, ex, ey, q, s0, s1, 1.0f64, 1.0f64, e), line_cand(cx, cy, r, t0, t1, ex, ey, q, s0, s1, 1.0f64, F64.neg(1.0f64), e)),
    line_cand(cx, cy, r, t0, t1, ex, ey, q, s0, s1, F64.neg(1.0f64), 1.0f64, e))

def aa_hit(+cx: F64, +cy: F64, +r: F64, +t0: F64, +t1: F64, +ex: F64, +ey: F64, +q: F64, +s0: F64, +s1: F64, +tol: F64) -> Bool:
  Bool.or(circ_hit(cx, cy, r, t0, t1, ex, ey, q, s0, s1, tol, 1.0f64), circ_hit(cx, cy, r, t0, t1, ex, ey, q, s0, s1, tol, F64.neg(1.0f64)))

def aa_gen(+m: DI, +hit: Bool, +hsure: Bool) -> DI:
  DI{Bool.pick(F64, hit, 0.0f64, di_lo(m)), Bool.pick(F64, hsure, 0.0f64, di_hi(m))}

def aa_same(+ends: DI, +dr: F64, +e: F64, +ov: Bool, +ovm: Bool) -> DI:
  DI{Bool.pick(F64, ovm, F64.min(F64.max(0.0f64, F64.sub(dr, e)), di_lo(ends)), di_lo(ends)), F64.min(di_hi(ends), Bool.pick(F64, ov, F64.add(dr, e), inf()))}

def arc_arc(+a: TR, +b: TR) -> DI:
  TR{+k, +cx, +cy, +dx0, +dy0, +r, +t0, +t1, +z0, +z1, +xe} = a
  TR{+k2, +ex, +ey, +fx0, +fy0, +q, +s0, +s1, +w0, +w1, +ye} = b
  +e = F64.mul(8.0f64, eps_of(F64.add(F64.add(F64.abs(cx), F64.abs(ex)), F64.add(F64.add(F64.abs(cy), F64.abs(ey)), F64.add(r, q)))))
  +ends = aa_ends(cx, cy, r, t0, t1, ex, ey, q, s0, s1)
  +same = Bool.and(F64.is_eq(cx, ex), F64.is_eq(cy, ey))
  +ov = Bool.or(in_rng(t0, s0, s1, F64.neg(1.0e-9f64)), in_rng(s0, t0, t1, F64.neg(1.0e-9f64)))
  +ovm = Bool.or(in_rng(t0, s0, s1, 1.0e-9f64), in_rng(s0, t0, t1, 1.0e-9f64))
  Bool.pick(DI, same, aa_same(ends, F64.abs(F64.sub(r, q)), e, ov, ovm),
    aa_gen(di_min(ends, aa_line(cx, cy, r, t0, t1, ex, ey, q, s0, s1, e)), aa_hit(cx, cy, r, t0, t1, ex, ey, q, s0, s1, 1.0e-9f64),
      aa_hit(cx, cy, r, t0, t1, ex, ey, q, s0, s1, F64.neg(1.0e-6f64))))

def tr_z0(+t: TR) -> F64:
  TR{+k, +ax, +ay, +bx, +by, +r, +t0, +t1, +z0, +z1, +xe} = t
  z0

def tr_z1(+t: TR) -> F64:
  TR{+k, +ax, +ay, +bx, +by, +r, +t0, +t1, +z0, +z1, +xe} = t
  z1

def tr_dk(+code: U64, +a: TR, +b: TR) -> DI:
  match code:
    case 0u64: DI{inf(), inf()}
    case 1u64: seg_seg(a, b)
    case 2u64: seg_arc(a, b)
    case 3u64: seg_arc(b, a)
    case _: arc_arc(a, b)

def tr_ex(+t: TR) -> Bool:
  TR{+k, +ax, +ay, +bx, +by, +r, +t0, +t1, +z0, +z1, +xe} = t
  xe

def tr_d(+a: TR, +b: TR) -> DI:
  +zo = F64.is_lt(F64.add(F64.max(tr_z0(a), tr_z0(b)), 1.0e-9f64), F64.min(tr_z1(a), tr_z1(b)))
  +ka = tr_k(a)
  +kb = tr_k(b)
  +d = tr_dk(Bool.pick(U64, Bool.not(zo), 0u64, Bool.pick(U64, Bool.and(U64.is_eq(ka, 1u64), U64.is_eq(kb, 1u64)), 1u64,
    Bool.pick(U64, U64.is_eq(ka, 1u64), 2u64, Bool.pick(U64, U64.is_eq(kb, 1u64), 3u64, 4u64)))), a, b)
  DI{di_lo(d), Bool.pick(F64, Bool.and(tr_ex(a), tr_ex(b)), di_hi(d), inf())}

def tr_box(+t: TR) -> List<&2, F64>:
  TR{+k, +ax, +ay, +bx, +by, +r, +t0, +t1, +z0, +z1, +xe} = t
  Bool.pick(List<&2, F64>, U64.is_eq(k, 1u64), [F64.min(ax, bx), F64.max(ax, bx), F64.min(ay, by), F64.max(ay, by)],
    [F64.sub(ax, r), F64.add(ax, r), F64.sub(ay, r), F64.add(ay, r)])

def f4(xs: List<&2, F64>, +i: Nat) -> F64:
  match xs:
    case []: 0.0f64
    case +h <> +t:
      match i:
        case 0n: h
        case 1n+j: f4(t, j)

def box_gap(+p: List<&2, F64>, +q: List<&2, F64>) -> F64:
  +gx = F64.max(0.0f64, F64.max(F64.sub(f4(q, 0n), f4(p, 1n)), F64.sub(f4(p, 0n), f4(q, 1n))))
  +gy = F64.max(0.0f64, F64.max(F64.sub(f4(q, 2n), f4(p, 3n)), F64.sub(f4(p, 2n), f4(q, 3n))))
  F64.mul(F64.sqrt(F64.add(F64.mul(gx, gx), F64.mul(gy, gy))), F64.sub(1.0f64, 1.0e-9f64))

def d_pair(+far: Bool, +a: TR, +h: TR, +acc: DI) -> DI:
  match far:
    case True{}: acc
    case False{}: di_min(acc, tr_d(a, h))

def d_one(+a: TR, +ba: List<&2, F64>, bs: List<&2, TR>, +acc: DI) -> DI:
  match bs:
    case []: acc
    case +h <> +t: d_one(a, ba, t, d_pair(F64.is_lt(di_hi(acc), box_gap(ba, tr_box(h))), a, h, acc))

def d_all(as: List<&2, TR>, +bs: List<&2, TR>, +acc: DI) -> DI:
  match as:
    case []: acc
    case +h <> +t: d_all(t, bs, d_one(h, tr_box(h), bs, acc))

def wpt(+m: V.Mat3, +tx: F64, +ty: F64, +tz: F64, +p: V.Point) -> V.Point:
  V.M3{+a, +b, +c, +e, +f, +g, +h, +i, +j} = m
  +x = V.pt_x(p)
  +y = V.pt_y(p)
  +z = V.pt_z(p)
  V.Pt{F64.add(F64.add(F64.add(F64.mul(a, x), F64.mul(b, y)), F64.mul(c, z)), tx),
    F64.add(F64.add(F64.add(F64.mul(e, x), F64.mul(f, y)), F64.mul(g, z)), ty),
    F64.add(F64.add(F64.add(F64.mul(h, x), F64.mul(i, y)), F64.mul(j, z)), tz)}

def wdr(+m: V.Mat3, +d: V.Dir) -> V.Dir:
  V.M3{+a, +b, +c, +e, +f, +g, +h, +i, +j} = m
  V.Dr{F64.add(F64.add(F64.mul(a, V.dr_x(d)), F64.mul(b, V.dr_y(d))), F64.mul(c, V.dr_z(d))),
    F64.add(F64.add(F64.mul(e, V.dr_x(d)), F64.mul(f, V.dr_y(d))), F64.mul(g, V.dr_z(d))),
    F64.add(F64.add(F64.mul(h, V.dr_x(d)), F64.mul(i, V.dr_y(d))), F64.mul(j, V.dr_z(d)))}

def bx_of(+b: M.Body) -> BX:
  +pl = M.bd_pl(b)
  BX{M.pl_m(pl), M.pl_tx(pl), M.pl_ty(pl), M.pl_tz(pl), FB.kb_of(M.bd_brep(b))}

def bx_pt(+x: BX, +p: V.Point) -> V.Point:
  BX{+m, +tx, +ty, +tz, +b} = x
  wpt(m, tx, ty, tz, p)

def bx_dr(+x: BX, +d: V.Dir) -> V.Dir:
  BX{+m, +tx, +ty, +tz, +b} = x
  wdr(m, d)

def bx_b(+x: BX) -> FB.KB:
  BX{+m, +tx, +ty, +tz, +b} = x
  b

def zr(ps: List<&2, V.Point>, +acc: V.Vec2) -> V.Vec2:
  match ps:
    case []: acc
    case +h <> +t: zr(t, V.V2{F64.min(V.v2_x(acc), V.pt_z(h)), F64.max(V.v2_y(acc), V.pt_z(h))})

def sr(ps: List<&2, V.Point>, +hx: F64, +hy: F64, +acc: V.Vec2) -> V.Vec2:
  match ps:
    case []: acc
    case +h <> +t:
      +v = F64.add(F64.mul(V.pt_x(h), hx), F64.mul(V.pt_y(h), hy))
      sr(t, hx, hy, V.V2{F64.min(V.v2_x(acc), v), F64.max(V.v2_y(acc), v)})

def big() -> V.Vec2:
  V.V2{inf(), F64.neg(inf())}

def bb_pts(+bb: FB.BB, +x: BX, +acc: List<&2, V.Point>) -> List<&2, V.Point>:
  FB.BB{+x0, +x1, +y0, +y1, +z0, +z1} = bb
  bx_pt(x, V.Pt{x0, y0, z0}) <> bx_pt(x, V.Pt{x1, y0, z0}) <> bx_pt(x, V.Pt{x0, y1, z0}) <> bx_pt(x, V.Pt{x1, y1, z0}) <>
    bx_pt(x, V.Pt{x0, y0, z1}) <> bx_pt(x, V.Pt{x1, y0, z1}) <> bx_pt(x, V.Pt{x0, y1, z1}) <> bx_pt(x, V.Pt{x1, y1, z1}) <> acc

def bz_line(g: G.GVal) -> Bool:
  match g:
    case G.GV_bz{w}:
      G.Bz{+p0, +p1, +p2, +p3} = w
      +d = KS.psub(p3, p0)
      +l2 = KS.dot(d, d)
      +t = F64.mul(1.0e-14f64, l2)
      +c1 = KS.dlen(KS.cross(KS.psub(p1, p0), d))
      +c2 = KS.dlen(KS.cross(KS.psub(p2, p0), d))
      Bool.and(F64.is_lt(0.0f64, l2), Bool.and(F64.is_le(c1, t), F64.is_le(c2, t)))
    case _: False{}

def ek_bzl(+k: Ty.EdgeKind) -> Bool:
  match k:
    case Ty.EK_degenerate{}: False{}
    case Ty.EK_curve{+curve, +dom}: bz_line(curve)

def fp_ce(cs: List<&2, FB.CE>, +x: BX, +acc: FP) -> FP:
  match cs:
    case []: acc
    case +h <> +t:
      FP{+ps, +cv, +n} = acc
      +b = bx_b(x)
      +k = Ty.ed_kind(FB.edge_at(b, FB.ce_e(h)))
      +ln = Bool.or(FB.is_line(k), ek_bzl(k))
      +ed = FB.edge_at(b, FB.ce_e(h))
      +nps = Bool.pick(List<&2, V.Point>, ln, bx_pt(x, FB.vpt(b, Ty.ed_v0(ed))) <> bx_pt(x, FB.vpt(b, Ty.ed_v1(ed))) <> ps, bb_pts(FB.ek_bb(k), x, ps))
      fp_ce(t, x, FP{nps, Bool.or(cv, Bool.not(ln)), Nat.add(n, 1n)})

def fp_ls(ls: List<&2, List<&2, FB.CE>>, +x: BX, +acc: FP) -> FP:
  match ls:
    case []: acc
    case +h <> +t: fp_ls(t, x, fp_ce(h, x, acc))

def ang_rng(ps: List<&2, V.Point>, +cx: F64, +cy: F64, +ref: F64, +acc: V.Vec2) -> V.Vec2:
  match ps:
    case []: acc
    case +h <> +t:
      +a = F64.add(ref, KS.wrap_to(F64.sub(KS.fatan2(F64.sub(V.pt_y(h), cy), F64.sub(V.pt_x(h), cx)), ref), F64.neg(KS.pi())))
      ang_rng(t, cx, cy, ref, V.V2{F64.min(V.v2_x(acc), a), F64.max(V.v2_y(acc), a)})

def xr_of(ps: List<&2, V.Point>, +acc: V.Vec2) -> V.Vec2:
  match ps:
    case []: acc
    case +h <> +t: xr_of(t, V.V2{F64.min(V.v2_x(acc), V.pt_x(h)), F64.max(V.v2_y(acc), V.pt_x(h))})

def yr_of(ps: List<&2, V.Point>, +acc: V.Vec2) -> V.Vec2:
  match ps:
    case []: acc
    case +h <> +t: yr_of(t, V.V2{F64.min(V.v2_x(acc), V.pt_y(h)), F64.max(V.v2_y(acc), V.pt_y(h))})

def in_xy(+ps: List<&2, V.Point>, +cx: F64, +cy: F64) -> Bool:
  +xr = xr_of(ps, big())
  +yr = yr_of(ps, big())
  Bool.and(Bool.and(F64.is_le(V.v2_x(xr), cx), F64.is_le(cx, V.v2_y(xr))), Bool.and(F64.is_le(V.v2_x(yr), cy), F64.is_le(cy, V.v2_y(yr))))

def tr0() -> TR:
  TR{0u64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, False{}}

def fp_ps(+f: FP) -> List<&2, V.Point>:
  FP{+ps, +cv, +n} = f
  ps

def fp_cv(+f: FP) -> Bool:
  FP{+ps, +cv, +n} = f
  cv

def fp_n(+f: FP) -> Nat:
  FP{+ps, +cv, +n} = f
  n

def L_p0(ps: List<&2, V.Point>) -> V.Point:
  match ps:
    case []: V.Pt{0.0f64, 0.0f64, 0.0f64}
    case +h <> +t: h

def pl_trace(+x: BX, +fi: Nat, +o: V.Point, +n: V.Dir) -> TF:
  +nw = bx_dr(x, n)
  +l = F64.sqrt(F64.add(F64.mul(V.dr_x(nw), V.dr_x(nw)), F64.mul(V.dr_y(nw), V.dr_y(nw))))
  +az = F64.abs(V.dr_z(nw))
  +vert = F64.is_le(az, F64.mul(1.0e-12f64, F64.add(l, az)))
  +horz = F64.is_le(l, F64.mul(1.0e-12f64, F64.add(l, az)))
  +nx = F64.div(V.dr_x(nw), l)
  +ny = F64.div(V.dr_y(nw), l)
  +hx = F64.neg(ny)
  +hy = nx
  +ow = bx_pt(x, o)
  +c = F64.add(F64.mul(V.pt_x(ow), nx), F64.mul(V.pt_y(ow), ny))
  +f = fp_ls(FB.face_ce(bx_b(x), fi), x, FP{[], False{}, 0n})
  +sv = sr(fp_ps(f), hx, hy, big())
  +z = zr(fp_ps(f), big())
  Bool.pick(TF, horz, TF{0u64, tr0()}, Bool.pick(TF, Bool.not(vert), TF{2u64, tr0()},
    TF{1u64, TR{1u64, F64.add(F64.mul(c, nx), F64.mul(V.v2_x(sv), hx)), F64.add(F64.mul(c, ny), F64.mul(V.v2_x(sv), hy)),
      F64.add(F64.mul(c, nx), F64.mul(V.v2_y(sv), hx)), F64.add(F64.mul(c, ny), F64.mul(V.v2_y(sv), hy)), 0.0f64, 0.0f64, 0.0f64,
      V.v2_x(z), V.v2_y(z), Bool.not(fp_cv(f))}}))

def any_wrap_zz(ls: List<&2, List<&2, FB.CE>>, zz: Bool, +sf: KS.SF, +b: FB.KB) -> Bool:
  match ls:
    case []: zz
    case +h <> +t:
      match zz:
        case True{}: True{}
        case False{}: any_wrap_zz(t, F64.is_lt(KS.pi(), F64.abs(FB.lp_turn(h, sf, b, 0.0f64))), sf, b)

def any_wrap(ls: List<&2, List<&2, FB.CE>>, +sf: KS.SF, +b: FB.KB) -> Bool:
  any_wrap_zz(ls, False{}, sf, b)

def ln_angs(cs: List<&2, FB.CE>, +x: BX, +cx: F64, +cy: F64, +acc: List<&2, F64>) -> List<&2, F64>:
  match cs:
    case []: acc
    case +h <> +t:
      +ed = FB.edge_at(bx_b(x), FB.ce_e(h))
      +p = bx_pt(x, FB.vpt(bx_b(x), Ty.ed_v0(ed)))
      ln_angs(t, x, cx, cy, Bool.pick(List<&2, F64>, FB.is_line(Ty.ed_kind(ed)), KS.fatan2(F64.sub(V.pt_y(p), cy), F64.sub(V.pt_x(p), cx)) <> acc, acc))

def ek_mid(+k: Ty.EdgeKind, +x: BX) -> V.Point:
  bx_pt(x, EF.ev(EF.ek_curve(k), F64.mul(0.5f64, F64.add(EF.ek_lo(k), EF.ek_hi(k)))))

def mid_go(cs: List<&2, FB.CE>, +x: BX, +acc: V.Point, +got: Bool) -> V.Point:
  match cs:
    case []: acc
    case +h <> +t:
      +k = Ty.ed_kind(FB.edge_at(bx_b(x), FB.ce_e(h)))
      +take = Bool.and(Bool.not(got), Bool.and(EF.ek_is_curve(k), Bool.not(FB.is_line(k))))
      mid_go(t, x, Bool.pick(V.Point, take, ek_mid(k, x), acc), Bool.or(got, take))

def L_hd(ls: List<&2, List<&2, FB.CE>>) -> List<&2, FB.CE>:
  match ls:
    case []: []
    case +h <> +t: h

def ex_rng(+as: List<&2, F64>, +m: V.Point, +cx: F64, +cy: F64) -> V.Vec2:
  +ta = f4(as, 0n)
  +tb = f4(as, 1n)
  +s = KS.wrap_to(F64.sub(tb, ta), 0.0f64)
  +mm = KS.wrap_to(F64.sub(KS.fatan2(F64.sub(V.pt_y(m), cy), F64.sub(V.pt_x(m), cx)), ta), 0.0f64)
  Bool.pick(V.Vec2, F64.is_lt(mm, s), V.V2{ta, F64.add(ta, s)}, V.V2{tb, F64.add(tb, F64.sub(KS.two_pi(), s))})

def cy_trace(+x: BX, +fi: Nat, +o: V.Point, +a: V.Dir, +r: F64) -> TF:
  +aw = bx_dr(x, a)
  +vert = F64.is_le(F64.add(F64.abs(V.dr_x(aw)), F64.abs(V.dr_y(aw))), F64.mul(1.0e-12f64, F64.abs(V.dr_z(aw))))
  +cw = bx_pt(x, o)
  +cx = V.pt_x(cw)
  +cy = V.pt_y(cw)
  +ls = FB.face_ce(bx_b(x), fi)
  +f = fp_ls(ls, x, FP{[], False{}, 0n})
  +ps = fp_ps(f)
  +wraps = any_wrap(ls, FB.face_sf(bx_b(x), fi), bx_b(x))
  +ref = KS.fatan2(F64.sub(V.pt_y(L_p0(ps)), cy), F64.sub(V.pt_x(L_p0(ps)), cx))
  +ar = ang_rng(ps, cx, cy, ref, big())
  +full = Bool.or(Bool.or(wraps, in_xy(ps, cx, cy)), F64.is_le(KS.pi(), F64.sub(V.v2_y(ar), V.v2_x(ar))))
  +z = zr(ps, big())
  +nl = List.length(&2, List<&2, FB.CE>, ls)
  +as = ln_angs(L_hd(ls), x, cx, cy, [])
  +two = Bool.and(Bool.and(Nat.is_eq(nl, 1n), Nat.is_eq(fp_n(f), 4n)), Nat.is_eq(List.length(&2, F64, as), 2n))
  +er = ex_rng(as, mid_go(L_hd(ls), x, V.Pt{F64.nan(), F64.nan(), F64.nan()}, False{}), cx, cy)
  +ex = Bool.or(Bool.and(Nat.is_eq(nl, 2n), wraps), two)
  Bool.pick(TF, Bool.not(vert), TF{2u64, tr0()},
    TF{1u64, TR{2u64, cx, cy, 0.0f64, 0.0f64, r, Bool.pick(F64, two, V.v2_x(er), Bool.pick(F64, full, 0.0f64, V.v2_x(ar))),
      Bool.pick(F64, two, V.v2_y(er), Bool.pick(F64, full, KS.two_pi(), V.v2_y(ar))), V.v2_x(z), V.v2_y(z), ex}})

def sf_trace(+flat: Bool, +s: KS.SF, +x: BX, +fi: Nat) -> TF:
  match flat:
    case True{}: pl_trace(x, fi, KS.sf_o(s), KS.sf_a(s))
    case False{}: TF{3u64, tr0()}

def bp_trace(+s: KS.SF, +x: BX, +fi: Nat) -> TF:
  sf_trace(U64.is_eq(KS.sf_kind(s), KS.k_plane()), s, x, fi)

def face_trace(g: G.GVal, +x: BX, +fi: Nat) -> TF:
  match g:
    case G.GV_pl{w}:
      G.Pl{+o, +u, +v} = w
      pl_trace(x, fi, o, KS.cross(u, v))
    case G.GV_cy{w}:
      G.Cy{+o, +a, +r} = w
      cy_trace(x, fi, o, a, r)
    case G.GV_bp{w}: bp_trace(KS.sf_of(G.GV_bp{w}), x, fi)
    case _: TF{3u64, tr0()}

def s_mem_zz(xs: List<&2, String>, zz: Bool, +s: String) -> Bool:
  match xs:
    case []: zz
    case +h <> +t:
      match zz:
        case True{}: True{}
        case False{}: s_mem_zz(t, String.eq(h, s), s)

def s_mem(xs: List<&2, String>, +s: String) -> Bool:
  s_mem_zz(xs, False{}, s)

def tl_add(+use: Bool, +tf: TF, +nm: String, +acc: TL) -> TL:
  TF{+code, +tr} = tf
  TL{+ok, +why, +ts} = acc
  Bool.pick(TL, Bool.not(use), TL{ok, why, ts},
    Bool.pick(TL, U64.is_eq(code, 1u64), TL{ok, why, tr <> ts},
      Bool.pick(TL, U64.is_eq(code, 2u64), TL{False{}, Bool.pick(String, ok, "gap-axes-not-parallel: face " ++ nm ++ " is not parallel to z", why), ts},
        Bool.pick(TL, U64.is_eq(code, 3u64), TL{False{}, Bool.pick(String, ok, "gap-faces-not-extruded: face " ++ nm, why), ts}, TL{ok, why, ts}))))

def traces_go(fs: List<&2, BD.Fn>, +x: BX, +sel: List<&2, String>, +fi: Nat, +acc: TL) -> TL:
  match fs:
    case []: acc
    case +f <> +t:
      TL{+ok, +why, +ts} = acc
      +nm = BD.fn_name(f)
      +use = Bool.or(Nat.is_eq(List.length(&2, String, sel), 0n), s_mem(sel, nm))
      +tf = face_trace(FB.face_surf(bx_b(x), fi), x, fi)
      traces_go(t, x, sel, Nat.add(fi, 1n), tl_add(use, tf, nm, TL{ok, why, ts}))

def traces(+b: M.Body, +sel: List<&2, String>) -> TL:
  traces_go(M.bd_fns(b), bx_of(b), sel, 0n, TL{True{}, "", []})

def tl_ok(+t: TL) -> Bool:
  TL{+ok, +why, +ts} = t
  ok

def tl_why(+t: TL) -> String:
  TL{+ok, +why, +ts} = t
  why

def tl_ts(+t: TL) -> List<&2, TR>:
  TL{+ok, +why, +ts} = t
  ts

def verdict(+d: DI) -> String:
  Bool.pick(String, F64.is_lt(0.0f64, di_lo(d)), "verdict=clearance status=certified",
    Bool.pick(String, F64.is_le(di_hi(d), 0.0f64), "verdict=interference status=certified", "verdict=contact status=uncertain"))

def gap_s(+na: String, +nb: String, +ta: TL, +tb: TL) -> String:
  +d = d_all(tl_ts(ta), tl_ts(tb), DI{inf(), inf()})
  Bool.pick(String, Bool.not(tl_ok(ta)), "error invalid-input | asm gap | why: " ++ tl_why(ta) ++ " on " ++ na ++ " | fix: gap measures parts extruded along z",
    Bool.pick(String, Bool.not(tl_ok(tb)), "error invalid-input | asm gap | why: " ++ tl_why(tb) ++ " on " ++ nb ++ " | fix: gap measures parts extruded along z; name the faces to measure against",
      "gap " ++ na ++ " " ++ nb ++ " gap=[" ++ S.f_show(di_lo(d)) ++ ", " ++ S.f_show(di_hi(d)) ++ "] traces=" ++
        Nat.show(List.length(&2, TR, tl_ts(ta))) ++ "/" ++ Nat.show(List.length(&2, TR, tl_ts(tb))) ++ " " ++ verdict(d)))

def rot_tr(+t: TR, +cx: F64, +cy: F64, +c: F64, +s: F64, +th: F64) -> TR:
  TR{+k, +ax, +ay, +bx, +by, +r, +t0, +t1, +z0, +z1, +xe} = t
  +ux = F64.sub(ax, cx)
  +uy = F64.sub(ay, cy)
  +vx = F64.sub(bx, cx)
  +vy = F64.sub(by, cy)
  +full = F64.is_le(F64.sub(KS.two_pi(), 1.0e-9f64), F64.sub(t1, t0))
  TR{k, F64.add(cx, F64.sub(F64.mul(c, ux), F64.mul(s, uy))), F64.add(cy, F64.add(F64.mul(s, ux), F64.mul(c, uy))),
    F64.add(cx, F64.sub(F64.mul(c, vx), F64.mul(s, vy))), F64.add(cy, F64.add(F64.mul(s, vx), F64.mul(c, vy))), r,
    Bool.pick(F64, full, t0, F64.add(t0, th)), Bool.pick(F64, full, t1, F64.add(t1, th)), z0, z1, xe}

def tr_reach(+t: TR, +cx: F64, +cy: F64) -> F64:
  TR{+k, +ax, +ay, +bx, +by, +r, +t0, +t1, +z0, +z1, +xe} = t
  +da = F64.sqrt(F64.add(F64.mul(F64.sub(ax, cx), F64.sub(ax, cx)), F64.mul(F64.sub(ay, cy), F64.sub(ay, cy))))
  +db = F64.sqrt(F64.add(F64.mul(F64.sub(bx, cx), F64.sub(bx, cx)), F64.mul(F64.sub(by, cy), F64.sub(by, cy))))
  +full = F64.is_le(F64.sub(KS.two_pi(), 1.0e-9f64), F64.sub(t1, t0))
  +sym = Bool.and(full, F64.is_le(da, F64.mul(1.0e-12f64, F64.add(1.0f64, r))))
  Bool.pick(F64, U64.is_eq(k, 1u64), F64.max(da, db), Bool.pick(F64, sym, 0.0f64, F64.add(da, r)))

def reach(ts: List<&2, TR>, +cx: F64, +cy: F64, +acc: F64) -> F64:
  match ts:
    case []: acc
    case +h <> +t: reach(t, cx, cy, F64.max(acc, tr_reach(h, cx, cy)))

def mg_ax(+g: MG) -> F64:
  MG{+a, +b, +ax, +ay, +bx, +by, +k, +l} = g
  ax

def mg_ay(+g: MG) -> F64:
  MG{+a, +b, +ax, +ay, +bx, +by, +k, +l} = g
  ay

def mg_bx(+g: MG) -> F64:
  MG{+a, +b, +ax, +ay, +bx, +by, +k, +l} = g
  bx

def mg_by(+g: MG) -> F64:
  MG{+a, +b, +ax, +ay, +bx, +by, +k, +l} = g
  by

def mg_l(+g: MG) -> F64:
  MG{+a, +b, +ax, +ay, +bx, +by, +k, +l} = g
  l

def mg_k(+g: MG) -> F64:
  MG{+a, +b, +ax, +ay, +bx, +by, +k, +l} = g
  k

def mg_a(+g: MG) -> List<&2, TR>:
  MG{+a, +b, +ax, +ay, +bx, +by, +k, +l} = g
  a

def mg_b(+g: MG) -> List<&2, TR>:
  MG{+a, +b, +ax, +ay, +bx, +by, +k, +l} = g
  b

def ap_a(+p: AP) -> TR:
  AP{+a, +b, +l, +d0, +d1} = p
  a

def ap_b(+p: AP) -> TR:
  AP{+a, +b, +l, +d0, +d1} = p
  b

def ap_new(+a: TR, +b: TR, +l: F64, +d0: F64, +d1: F64) -> AP:
  AP{a, b, l, d0, d1}

def rt_of(+g: MG, +th: F64) -> RT:
  +tb = F64.neg(F64.mul(mg_k(g), th))
  RT{KS.fcos(th), KS.fsin(th), th, KS.fcos(tb), KS.fsin(tb), tb}

def pair_d(+far: Bool, +gap: F64, +ra: TR, +rb: TR) -> DI:
  match far:
    case True{}: DI{gap, inf()}
    case False{}: tr_d(ra, rb)

def pair_at(+g: MG, +r: RT, +a: TR, +b: TR, +hi: F64) -> DI:
  RT{+ca, +sa, +ta, +cb, +sb, +tb} = r
  +ra = rot_tr(a, mg_ax(g), mg_ay(g), ca, sa, ta)
  +rb = rot_tr(b, mg_bx(g), mg_by(g), cb, sb, tb)
  +gap = box_gap(tr_box(ra), tr_box(rb))
  pair_d(F64.is_lt(hi, gap), gap, ra, rb)

def rb_add(+p: AP, +hi: F64, +acc: RB) -> RB:
  RB{+ps, +h} = acc
  RB{p <> ps, hi}

def root_one(+a: TR, +b: TR, +la: F64, +g: MG, +r0: RT, +r1: RT, +acc: RB) -> RB:
  +hi = rb_hi(acc)
  +e0 = pair_at(g, r0, a, b, hi)
  +h0 = F64.min(hi, di_hi(e0))
  +e1 = pair_at(g, r1, a, b, h0)
  +lp = F64.add(la, F64.mul(mg_k(g), tr_reach(b, mg_bx(g), mg_by(g))))
  rb_add(ap_new(a, b, lp, di_lo(e0), di_lo(e1)), F64.min(h0, di_hi(e1)), acc)

def root_b(bs: List<&2, TR>, +a: TR, +la: F64, +g: MG, +r0: RT, +r1: RT, +acc: RB) -> RB:
  match bs:
    case []: acc
    case +h <> +t: root_b(t, a, la, g, r0, r1, root_one(a, h, la, g, r0, r1, acc))

def root_a(as: List<&2, TR>, +bs: List<&2, TR>, +g: MG, +r0: RT, +r1: RT, +acc: RB) -> RB:
  match as:
    case []: acc
    case +h <> +t: root_a(t, bs, g, r0, r1, root_b(bs, h, tr_reach(h, mg_ax(g), mg_ay(g)), g, r0, r1, acc))

def ap_lb(+p: AP, +w: F64) -> F64:
  AP{+a, +b, +l, +d0, +d1} = p
  F64.sub(F64.min(d0, d1), F64.mul(0.5f64, F64.mul(l, w)))

def node_lb(aps: List<&2, AP>, +w: F64, +acc: F64) -> F64:
  match aps:
    case []: acc
    case +h <> +t: node_lb(t, w, F64.min(acc, ap_lb(h, w)))

def mesh_tol() -> F64:
  1.0e-4f64

def close_of(+l: F64, +aps: List<&2, AP>, +w: F64, +hi: F64) -> Bool:
  +flat = F64.is_le(F64.mul(0.5f64, F64.mul(l, w)), mesh_tol())
  Bool.or(Bool.or(F64.is_eq(hi, inf()), flat), F64.is_le(F64.sub(hi, node_lb(aps, w, inf())), mesh_tol()))

def eval_go(aps: List<&2, AP>, +g: MG, +r: RT, +acc: EV) -> EV:
  match aps:
    case []: acc
    case +h <> +t:
      EV{+ms, +hi} = acc
      +m = pair_at(g, r, ap_a(h), ap_b(h), hi)
      eval_go(t, g, r, EV{AM{h, m} <> ms, F64.min(hi, di_hi(m))})

def kid1(+p: AP, +dm: F64, +hi: F64, +wl: F64, +wr: F64, +acc: KD) -> KD:
  AP{+a, +b, +l, +d0, +d1} = p
  KD{+ls, +rs} = acc
  +pl = ap_new(a, b, l, d0, dm)
  +pr = ap_new(a, b, l, dm, d1)
  +kl = F64.is_le(ap_lb(pl, wl), hi)
  +kr = F64.is_le(ap_lb(pr, wr), hi)
  KD{Bool.pick(List<&2, AP>, kl, pl <> ls, ls), Bool.pick(List<&2, AP>, kr, pr <> rs, rs)}

def am_p(+x: AM) -> AP:
  AM{+p, +m} = x
  p

def am_m(+x: AM) -> DI:
  AM{+p, +m} = x
  m

def kids(ms: List<&2, AM>, +hi: F64, +wl: F64, +wr: F64, +acc: KD) -> KD:
  match ms:
    case []: acc
    case +h <> +t: kids(t, hi, wl, wr, kid1(am_p(h), di_lo(am_m(h)), hi, wl, wr, acc))

def bb(n: Nat, done: Bool, +g: MG, +t0: F64, +t1: F64, +aps: List<&2, AP>, +best: DI) -> DI:
  match n:
    case 0n: DI{F64.min(di_lo(best), node_lb(aps, F64.sub(t1, t0), inf())), di_hi(best)}
    case 1n+(+m):
      match done:
        case True{}: DI{F64.min(di_lo(best), node_lb(aps, F64.sub(t1, t0), inf())), di_hi(best)}
        case False{}:
          +tm = F64.mul(0.5f64, F64.add(t0, t1))
          +ev = eval_go(aps, g, rt_of(g, tm), EV{[], di_hi(best)})
          +hi = ev_hi(ev)
          +kd = kids(ev_ms(ev), hi, F64.sub(tm, t0), F64.sub(t1, tm), KD{[], []})
          +bl = bb(m, close_of(mg_l(g), kd_l(kd), F64.sub(tm, t0), hi), g, t0, tm, kd_l(kd), DI{di_lo(best), hi})
          bb(m, close_of(mg_l(g), kd_r(kd), F64.sub(t1, tm), di_hi(bl)), g, tm, t1, kd_r(kd), bl)

def mg_of(+ta: List<&2, TR>, +tb: List<&2, TR>, +k: F64, +pa: V.Point, +pb: V.Point) -> MG:
  +ax = V.pt_x(pa)
  +ay = V.pt_y(pa)
  +bx = V.pt_x(pb)
  +by = V.pt_y(pb)
  MG{ta, tb, ax, ay, bx, by, k, F64.add(reach(ta, ax, ay, 0.0f64), F64.mul(k, reach(tb, bx, by, 0.0f64)))}

def mesh_d(+g: MG, +za: F64) -> DI:
  +pitch = F64.div(KS.two_pi(), za)
  +r = root_a(mg_a(g), mg_b(g), g, rt_of(g, 0.0f64), rt_of(g, pitch), RB{[], inf()})
  bb(24n, close_of(mg_l(g), rb_ps(r), pitch, rb_hi(r)), g, 0.0f64, pitch, rb_ps(r), DI{inf(), rb_hi(r)})

def mesh_line(+na: String, +nb: String, +d: DI, +g: MG) -> String:
  MG{+a, +b, +ax, +ay, +bx, +by, +k, +l} = g
  +lo = F64.max(0.0f64, di_lo(d))
  "mesh " ++ na ++ " " ++ nb ++ " gap=[" ++ S.f_show(lo) ++ ", " ++ S.f_show(di_hi(d)) ++ "] over=pitch ratio=" ++ S.f_show(k) ++
    " lipschitz=" ++ S.f_show(l) ++ " " ++ verdict(DI{lo, di_hi(d)})

def mesh_ok(+na: String, +nb: String, +g: MG, +za: F64) -> String:
  mesh_line(na, nb, mesh_d(g, za), g)

def mesh_k(+code: U64, +na: String, +nb: String, +ta: TL, +tb: TL, +za: F64, +zb: F64, +pa: V.Point, +pb: V.Point) -> String:
  match code:
    case 1u64: "error invalid-input | asm mesh | why: " ++ tl_why(ta) ++ " on " ++ na ++ " | fix: mesh measures gears extruded along z"
    case 2u64: "error invalid-input | asm mesh | why: " ++ tl_why(tb) ++ " on " ++ nb ++ " | fix: mesh measures gears extruded along z"
    case 3u64: "error invalid-input | asm mesh | why: bad-tooth-count | fix: asm mesh INST TEETH INST TEETH (assembly ...)"
    case _: mesh_ok(na, nb, mg_of(tl_ts(ta), tl_ts(tb), F64.div(za, zb), pa, pb), za)

def mesh_s(+na: String, +nb: String, +ta: TL, +tb: TL, +za: F64, +zb: F64, +pa: V.Point, +pb: V.Point) -> String:
  +bad = Bool.or(Bool.not(F64.is_lt(0.0f64, za)), Bool.not(F64.is_lt(0.0f64, zb)))
  mesh_k(Bool.pick(U64, Bool.not(tl_ok(ta)), 1u64, Bool.pick(U64, Bool.not(tl_ok(tb)), 2u64, Bool.pick(U64, bad, 3u64, 0u64))),
    na, nb, ta, tb, za, zb, pa, pb)

def vx_hd(vs: List<&2, Ty.Vertex>) -> V.Point:
  match vs:
    case []: V.Pt{F64.nan(), F64.nan(), F64.nan()}
    case +v <> t: Ty.vx_p(v)

def out_of(+p: V.Point, +b: M.Body) -> Bool:
  U64.is_eq(SO.classify(SO.fds_of(M.bd_brep(b)), QI.loc_pt(M.bd_pl(b), V.pt_x(p), V.pt_y(p), V.pt_z(p))), 0u64)

def wvx(+b: M.Body) -> V.Point:
  M.pl_pt(vx_hd(Ty.brep_vs(M.bd_brep(b))), M.bd_pl(b))

def ln_x(+ax: F64, +ay: F64, +bx: F64, +by: F64, +px: F64, +py: F64) -> Nat:
  +cr = Bool.not(Bool.xor(F64.is_lt(py, ay), F64.is_lt(py, by)))
  Bool.pick(Nat, Bool.or(cr, F64.is_eq(ay, by)), 0n,
    Bool.pick(Nat, F64.is_lt(px, F64.add(ax, F64.div(F64.mul(F64.sub(py, ay), F64.sub(bx, ax)), F64.sub(by, ay)))), 1n, 0n))

def arc_x1(+cx: F64, +cy: F64, +x: F64, +py: F64, +t0: F64, +t1: F64, +px: F64) -> Nat:
  Bool.pick(Nat, Bool.and(F64.is_lt(px, x), in_rng(KS.fatan2(F64.sub(py, cy), F64.sub(x, cx)), t0, t1, 0.0f64)), 1n, 0n)

def arc_x(+cx: F64, +cy: F64, +r: F64, +t0: F64, +t1: F64, +px: F64, +py: F64) -> Nat:
  +dy = F64.sub(py, cy)
  +h2 = F64.sub(F64.mul(r, r), F64.mul(dy, dy))
  +h = F64.sqrt(F64.max(h2, 0.0f64))
  Bool.pick(Nat, F64.is_le(h2, 0.0f64), 0n, Nat.add(arc_x1(cx, cy, F64.add(cx, h), py, t0, t1, px), arc_x1(cx, cy, F64.sub(cx, h), py, t0, t1, px)))

def tr_x(+t: TR, +px: F64, +py: F64) -> Nat:
  TR{+k, +ax, +ay, +bx, +by, +r, +t0, +t1, +z0, +z1, +xe} = t
  Bool.pick(Nat, U64.is_eq(k, 1u64), ln_x(ax, ay, bx, by, px, py), arc_x(ax, ay, r, t0, t1, px, py))

def xs_go(ts: List<&2, TR>, +px: F64, +py: F64, +acc: Nat) -> Nat:
  match ts:
    case []: acc
    case +h <> +t: xs_go(t, px, py, Nat.add(acc, tr_x(h, px, py)))

def out2(+ts: List<&2, TR>, +p: V.Point) -> Bool:
  Nat.is_eq(Nat.mod(xs_go(ts, V.pt_x(p), V.pt_y(p), 0n), 2n), 0n)

def rot_all(ts: List<&2, TR>, +cx: F64, +cy: F64, +c: F64, +s: F64, +th: F64) -> List<&2, TR>:
  match ts:
    case []: []
    case +h <> +t: rot_tr(h, cx, cy, c, s, th) <> rot_all(t, cx, cy, c, s, th)

def ray_th() -> F64:
  0.6180339887498949f64

def out2r(+ts: List<&2, TR>, +p: V.Point) -> Bool:
  out2(rot_all(ts, V.pt_x(p), V.pt_y(p), KS.fcos(ray_th()), KS.fsin(ray_th()), ray_th()), p)

def tr_d2(+a: TR, +b: TR) -> DI:
  +ka = tr_k(a)
  +kb = tr_k(b)
  +d = tr_dk(Bool.pick(U64, Bool.and(U64.is_eq(ka, 1u64), U64.is_eq(kb, 1u64)), 1u64,
    Bool.pick(U64, U64.is_eq(ka, 1u64), 2u64, Bool.pick(U64, U64.is_eq(kb, 1u64), 3u64, 4u64))), a, b)
  DI{di_lo(d), Bool.pick(F64, Bool.and(tr_ex(a), tr_ex(b)), di_hi(d), inf())}

def d_pair2(+far: Bool, +a: TR, +h: TR, +acc: DI) -> DI:
  match far:
    case True{}: acc
    case False{}: di_min(acc, tr_d2(a, h))

def d_one2(+a: TR, +ba: List<&2, F64>, bs: List<&2, TR>, +acc: DI) -> DI:
  match bs:
    case []: acc
    case +h <> +t: d_one2(a, ba, t, d_pair2(F64.is_lt(di_hi(acc), box_gap(ba, tr_box(h))), a, h, acc))

def d_all2(as: List<&2, TR>, +bs: List<&2, TR>, +acc: DI) -> DI:
  match as:
    case []: acc
    case +h <> +t: d_all2(t, bs, d_one2(h, tr_box(h), bs, acc))

def zx_v2(+d: DI, +ta: List<&2, TR>, +tb: List<&2, TR>, +a: M.Body, +b: M.Body) -> String:
  Bool.pick(String, Bool.and(F64.is_lt(0.0f64, di_lo(d)), Bool.and(out2r(tb, wvx(a)), out2r(ta, wvx(b)))),
    "relation disjoint status=certified method=z-prism-sections (plan sections apart by gap=[" ++ S.f_show(di_lo(d)) ++ ", " ++ S.f_show(di_hi(d)) ++ "])", "")

def zr_tol(+z0: F64, +z1: F64) -> F64:
  F64.mul(1.0e-6f64, F64.add(1.0f64, F64.max(F64.abs(z0), F64.abs(z1))))

def zr_go_zz(ts: List<&2, TR>, zz: Bool, +z0: F64, +z1: F64) -> Bool:
  match ts:
    case []: zz
    case +h <> +t:
      match zz:
        case False{}: False{}
        case True{}: zr_go_zz(t, Bool.and(F64.is_le(F64.abs(F64.sub(tr_z0(h), z0)), zr_tol(z0, z1)), F64.is_le(F64.abs(F64.sub(tr_z1(h), z1)), zr_tol(z0, z1))), z0, z1)

def zr_go(ts: List<&2, TR>, +z0: F64, +z1: F64) -> Bool:
  zr_go_zz(ts, True{}, z0, z1)

def tr_hd(ts: List<&2, TR>) -> V.Vec2:
  match ts:
    case []: V.V2{F64.nan(), F64.nan()}
    case +h <> t: V.V2{tr_z0(h), tr_z1(h)}

def zx_one(+ts: List<&2, TR>, +z: V.Vec2) -> Bool:
  Bool.and(F64.is_lt(V.v2_x(z), V.v2_y(z)), zr_go(ts, V.v2_x(z), V.v2_y(z)))

def zx_d(ok: Bool, +ta: TL, +tb: TL, +a: M.Body, +b: M.Body, +z: V.Vec2) -> String:
  match ok:
    case False{}: ""
    case True{}: zx_v2(d_all2(tl_ts(ta), tl_ts(tb), DI{inf(), inf()}), tl_ts(ta), tl_ts(tb), a, b)

def zx_ok(+ta: TL, +tb: TL) -> Bool:
  Bool.and(Bool.and(tl_ok(ta), tl_ok(tb)), Bool.and(zx_one(tl_ts(ta), tr_hd(tl_ts(ta))), zx_one(tl_ts(tb), tr_hd(tl_ts(tb)))))

def zx_rel(+a: M.Body, +b: M.Body) -> String:
  +ta = traces(a, [])
  +tb = traces(b, [])
  zx_d(zx_ok(ta, tb), ta, tb, a, b, tr_hd(tl_ts(ta)))

def rel_pick(e: Bool, +z: String, +a: M.NR, +b: M.NR) -> String:
  match e:
    case True{}: QI.rel_s(a, b)
    case False{}: z

def nr_okb(+r: M.NR) -> Bool:
  M.nr_ok(r)

def rel_zx(ok: Bool, +a: M.NR, +b: M.NR) -> String:
  match ok:
    case False{}: ""
    case True{}: zx_rel(M.nr_body(a), M.nr_body(b))

def rel_fast(+a: M.NR, +b: M.NR) -> String:
  +z = rel_zx(Bool.and(nr_okb(a), nr_okb(b)), a, b)
  rel_pick(String.is_empty(z), z, a, b)

type Sl is Data:
  Sl{ za: F64, zb: F64 }

type Sb is Data:
  Sb{ lo: F64, hi: F64, n: Nat, w: String }

def ins_z_hit(eq: Bool, lt: Bool, +pre: List<&2, F64>, +z: F64, +h: F64, +t: List<&2, F64>) -> List<&2, F64>:
  match eq:
    case True{}: List.append(&2, F64, List.reverse(&2, F64, pre), h <> t)
    case False{}:
      match lt:
        case True{}: List.append(&2, F64, List.reverse(&2, F64, pre), z <> h <> t)
        case False{}: []

def ins_z_zz(xs: List<&2, F64>, done: Bool, +res: List<&2, F64>, +pre: List<&2, F64>, +z: F64) -> List<&2, F64>:
  match xs:
    case []:
      match done:
        case True{}: res
        case False{}: List.reverse(&2, F64, z <> pre)
    case +h <> +t:
      match done:
        case True{}: res
        case False{}:
          +eq = F64.is_le(F64.abs(F64.sub(z, h)), 1.0e-7f64)
          +lt = F64.is_lt(z, h)
          ins_z_zz(t, Bool.or(eq, lt), ins_z_hit(eq, lt, pre, z, h, t), h <> pre, z)

def ins_z(+z: F64, xs: List<&2, F64>) -> List<&2, F64>:
  ins_z_zz(xs, False{}, [], [], z)

def zs_go(ts: List<&2, TR>, +acc: List<&2, F64>) -> List<&2, F64>:
  match ts:
    case []: acc
    case +h <> +t: zs_go(t, ins_z(tr_z0(h), ins_z(tr_z1(h), acc)))

def sl_go(zs: List<&2, F64>, +acc: List<&2, Sl>) -> List<&2, Sl>:
  match zs:
    case []: acc
    case +a <> +t:
      match t:
        case []: acc
        case +b <> +u: sl_go(b <> u, Bool.pick(List<&2, Sl>, F64.is_lt(1.0e-7f64, F64.sub(b, a)), Sl{a, b} <> acc, acc))

def tr_zz(+t: TR) -> TR:
  TR{+k, +ax, +ay, +bx, +by, +r, +t0, +t1, z0, z1, +xe} = t
  TR{k, ax, ay, bx, by, r, t0, t1, 0.0f64, 1.0f64, xe}

type VE is Data:
  VE{ x: F64, y: F64, z0: F64, z1: F64 }

type TV is Data:
  TV{ t: TR, es: List<&2, VE> }

type SP is Data:
  SP{ s: F64, x: F64, y: F64 }

def mid_or(cur: Bool, +k: Ty.EdgeKind, +x: BX, +p: V.Point) -> V.Point:
  match cur:
    case True{}: ek_mid(k, x)
    case False{}: p

def dxy(+p: V.Point, +q: V.Point) -> F64:
  F64.add(F64.abs(F64.sub(V.pt_x(q), V.pt_x(p))), F64.abs(F64.sub(V.pt_y(q), V.pt_y(p))))

def ve_of(+ed: Ty.Edge, +x: BX) -> List<&2, VE>:
  +b = bx_b(x)
  +p = bx_pt(x, FB.vpt(b, Ty.ed_v0(ed)))
  +q = bx_pt(x, FB.vpt(b, Ty.ed_v1(ed)))
  +dz = F64.abs(F64.sub(V.pt_z(q), V.pt_z(p)))
  +k = Ty.ed_kind(ed)
  +m = mid_or(EF.ek_is_curve(k), k, x, p)
  +tl = F64.mul(1.0e-9f64, dz)
  Bool.pick(List<&2, VE>, Bool.and(F64.is_lt(0.0f64, dz), Bool.and(F64.is_le(dxy(p, q), tl), F64.is_le(dxy(p, m), tl))),
    [VE{V.pt_x(p), V.pt_y(p), F64.min(V.pt_z(p), V.pt_z(q)), F64.max(V.pt_z(p), V.pt_z(q))}], [])

def ves_ce(cs: List<&2, FB.CE>, +x: BX, +acc: List<&2, VE>) -> List<&2, VE>:
  match cs:
    case []: acc
    case +h <> +t: ves_ce(t, x, List.append(&2, VE, ve_of(FB.edge_at(bx_b(x), FB.ce_e(h)), x), acc))

def ves_ls(ls: List<&2, List<&2, FB.CE>>, +x: BX, +acc: List<&2, VE>) -> List<&2, VE>:
  match ls:
    case []: acc
    case +h <> +t: ves_ls(t, x, ves_ce(h, x, acc))

def tv_add(+tf: TF, +es: List<&2, VE>, +acc: List<&2, TV>) -> List<&2, TV>:
  TF{+code, +tr} = tf
  Bool.pick(List<&2, TV>, U64.is_eq(code, 1u64), TV{tr, es} <> acc, acc)

def tvs_go(fs: List<&2, BD.Fn>, +x: BX, +fi: Nat, +acc: List<&2, TV>) -> List<&2, TV>:
  match fs:
    case []: acc
    case +f <> +t: tvs_go(t, x, Nat.add(fi, 1n), tv_add(face_trace(FB.face_surf(bx_b(x), fi), x, fi), ves_ls(FB.face_ce(bx_b(x), fi), x, []), acc))

def tvs_of(+b: M.Body) -> List<&2, TV>:
  tvs_go(M.bd_fns(b), bx_of(b), 0n, [])

def tv_t(+v: TV) -> TR:
  TV{+t, es} = v
  t

def ve_z0(+e: VE) -> F64:
  VE{x, y, +z0, z1} = e
  z0

def ve_z1(+e: VE) -> F64:
  VE{x, y, z0, +z1} = e
  z1

def vz_go(es: List<&2, VE>, +acc: List<&2, F64>) -> List<&2, F64>:
  match es:
    case []: acc
    case +h <> +t: vz_go(t, ins_z(ve_z0(h), ins_z(ve_z1(h), acc)))

def ves_z(vs: List<&2, TV>, +acc: List<&2, F64>) -> List<&2, F64>:
  match vs:
    case []: acc
    case +h <> +t:
      TV{+tr, +es} = h
      ves_z(t, vz_go(es, ins_z(tr_z0(tr), ins_z(tr_z1(tr), acc))))

def sp_of(+t: TR, +e: VE) -> SP:
  TR{+k, +ax, +ay, +bx, +by, +r, +t0, +t1, z0, z1, xe} = t
  VE{+x, +y, ez0, ez1} = e
  +dx = F64.sub(bx, ax)
  +dy = F64.sub(by, ay)
  +sl = F64.div(F64.add(F64.mul(F64.sub(x, ax), dx), F64.mul(F64.sub(y, ay), dy)), F64.add(F64.mul(dx, dx), F64.mul(dy, dy)))
  +sa = F64.sub(F64.add(t0, KS.wrap_to(F64.add(F64.sub(KS.fatan2(F64.sub(y, ay), F64.sub(x, ax)), t0), 1.0e-9f64), 0.0f64)), 1.0e-9f64)
  SP{Bool.pick(F64, U64.is_eq(k, 1u64), sl, sa), x, y}

def sp_s(+p: SP) -> F64:
  SP{+s, x, y} = p
  s

def sp_cmp(a: SP, b: SP) -> B.Sgn:
  +x = sp_s(a)
  +y = sp_s(b)
  B.sgn_pick(F64.is_lt(x, y), F64.is_lt(y, x))

def span_go(es: List<&2, VE>, +t: TR, +zm: F64, +acc: List<&2, SP>) -> List<&2, SP>:
  match es:
    case []: acc
    case +h <> +u: span_go(u, t, zm, Bool.pick(List<&2, SP>, Bool.and(F64.is_lt(ve_z0(h), zm), F64.is_lt(zm, ve_z1(h))), sp_of(t, h) <> acc, acc))

def cc_go(xs: List<&2, SP>, +pend: SP, +has: Bool, +acc: List<&2, SP>) -> List<&2, SP>:
  match xs:
    case []: Bool.pick(List<&2, SP>, has, pend <> acc, acc)
    case +x <> +t:
      +eq = Bool.and(has, F64.is_le(F64.abs(F64.sub(sp_s(pend), sp_s(x))), 1.0e-12f64))
      cc_go(t, x, Bool.not(eq), Bool.pick(List<&2, SP>, Bool.and(has, Bool.not(eq)), pend <> acc, acc))

def sub_tr(+t: TR, +a: SP, +b: SP) -> TR:
  TR{+k, +ax, +ay, bx, by, +r, t0, t1, z0, z1, +xe} = t
  SP{+sa, +xa, +ya} = a
  SP{+sb, +xb, +yb} = b
  Bool.pick(TR, U64.is_eq(k, 1u64), TR{1u64, xa, ya, xb, yb, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 1.0f64, xe},
    TR{2u64, ax, ay, 0.0f64, 0.0f64, r, F64.sub(sa, 1.0e-12f64), F64.add(sb, 1.0e-12f64), 0.0f64, 1.0f64, xe})

def sub_go(xs: List<&2, SP>, +t: TR, +acc: List<&2, TR>) -> List<&2, TR>:
  match xs:
    case []: acc
    case +a <> +u:
      match u:
        case []: acc
        case +b <> +w: sub_go(w, t, sub_tr(t, a, b) <> acc)

def tr_nx(+t: TR) -> TR:
  TR{+k, +ax, +ay, +bx, +by, +r, +t0, +t1, +z0, +z1, xe} = t
  TR{k, ax, ay, bx, by, r, t0, t1, z0, z1, False{}}

def so_xs(s: B.So<&2, SP>) -> List<&2, SP>:
  B.So{ok, xs} = s
  xs

def tv_sec(+v: TV, +zm: F64, +acc: List<&2, TR>) -> List<&2, TR>:
  TV{+t, +es} = v
  +sp = List.reverse(&2, SP, cc_go(so_xs(B.msort(~SP, ~sp_cmp, span_go(es, t, zm, []))), SP{0.0f64, 0.0f64, 0.0f64}, False{}, []))
  +n = List.length(&2, SP, sp)
  Bool.pick(List<&2, TR>, Nat.is_eq(n, 0n), tr_zz(t) <> acc, Bool.pick(List<&2, TR>, Nat.is_eq(Nat.mod(n, 2n), 1n), tr_nx(tr_zz(t)) <> acc, sub_go(sp, t, acc)))

def sec_k(cv: Bool, +v: TV, +zm: F64, +acc: List<&2, TR>) -> List<&2, TR>:
  match cv:
    case True{}: tv_sec(v, zm, acc)
    case False{}: acc

def sec(vs: List<&2, TV>, +s: Sl, +acc: List<&2, TR>) -> List<&2, TR>:
  match vs:
    case []: acc
    case +h <> +t:
      Sl{+za, +zb} = s
      +tr = tv_t(h)
      +cv = Bool.and(F64.is_le(tr_z0(tr), F64.add(za, 1.0e-7f64)), F64.is_le(F64.sub(zb, 1.0e-7f64), tr_z1(tr)))
      sec(t, s, sec_k(cv, h, F64.mul(0.5f64, F64.add(za, zb)), acc))

def tr_pt(+t: TR) -> V.Point:
  TR{+k, +ax, +ay, +bx, +by, +r, +t0, +t1, +z0, +z1, +xe} = t
  Bool.pick(V.Point, U64.is_eq(k, 1u64), V.Pt{ax, ay, 0.0f64}, V.Pt{F64.add(ax, F64.mul(r, KS.fcos(t0))), F64.add(ay, F64.mul(r, KS.fsin(t0))), 0.0f64})

def ts_pt(ts: List<&2, TR>) -> V.Point:
  match ts:
    case []: V.Pt{F64.nan(), F64.nan(), 0.0f64}
    case +h <> t: tr_pt(h)

def rot_ts(ts: List<&2, TR>, +cx: F64, +cy: F64, +th: F64) -> List<&2, TR>:
  match ts:
    case []: []
    case +h <> +t: rot_tr(h, cx, cy, KS.fcos(th), KS.fsin(th), th) <> rot_ts(t, cx, cy, th)

def sw_d(+g: MG, +t0: F64, +t1: F64) -> DI:
  +r = root_a(mg_a(g), mg_b(g), g, rt_of(g, t0), rt_of(g, t1), RB{[], inf()})
  bb(24n, close_of(mg_l(g), rb_ps(r), F64.sub(t1, t0), rb_hi(r)), g, t0, t1, rb_ps(r), DI{inf(), rb_hi(r)})

def sl_dz(+a: Sl, +b: Sl) -> F64:
  Sl{+a0, +a1} = a
  Sl{+b0, +b1} = b
  F64.max(0.0f64, F64.max(F64.sub(b0, a1), F64.sub(a0, b1)))

def pr_go(+same: Bool, +dz: F64, +d: DI, +nest: Bool) -> Sb:
  +lo = F64.max(0.0f64, di_lo(d))
  +hi = di_hi(d)
  Bool.pick(Sb, same,
    Bool.pick(Sb, nest, Sb{0.0f64, 0.0f64, 1n, "nested"}, Sb{lo, hi, 1n, "plan"}),
    Bool.pick(Sb, Bool.or(nest, F64.is_le(lo, 0.0f64)), Sb{dz, Bool.pick(F64, nest, dz, inf()), 1n, Bool.pick(String, nest, "nested", "plan-overlap")},
      Sb{F64.sqrt(F64.add(F64.mul(lo, lo), F64.mul(dz, dz))), inf(), 1n, "plan+axial"}))

def pr_lb(+xa: List<&2, TR>, +xb: List<&2, TR>, +same: Bool, +dz: F64, +px: F64, +py: F64, +t0: F64, +t1: F64) -> Sb:
  +b0 = rot_ts(xb, px, py, t0)
  +nest = Bool.or(Bool.not(out2r(b0, ts_pt(xa))), Bool.not(out2r(xa, ts_pt(b0))))
  pr_go(same, dz, sw_d(mg_of(xb, xa, 0.0f64, V.Pt{px, py, 0.0f64}, V.Pt{px, py, 0.0f64}), t0, t1), nest)

def sb_min(+a: Sb, +b: Sb) -> Sb:
  Sb{+al, +ah, +an, +aw} = a
  Sb{+bl, +bh, +bn, +bw} = b
  Sb{F64.min(al, bl), F64.min(ah, bh), Nat.add(an, bn), Bool.pick(String, F64.is_lt(bl, al), bw, aw)}

type SJ is Data:
  SJ{ xa: List<&2, TR>, xb: List<&2, TR>, same: Bool, dz: F64, sa: Sl, sb: Sl }

type SC is Data:
  SC{ px: F64, py: F64, t0: F64, t1: F64 }

type SS is Data:
  SS{ sl: Sl, xa: List<&2, TR>, xb: List<&2, TR> }

def ss_go(sls: List<&2, Sl>, +ta: List<&2, TV>, +tb: List<&2, TV>) -> List<&2, SS>:
  match sls:
    case []: []
    case +s <> +t: SS{s, sec(ta, s, []), sec(tb, s, [])} <> ss_go(t, ta, tb)

def sj_add(+a: SS, +b: SS, +same: Bool, +acc: List<&2, SJ>) -> List<&2, SJ>:
  SS{+sa, +xa, xb0} = a
  SS{+sb, xa1, +xb} = b
  +empty = Bool.or(Nat.is_eq(List.length(&2, TR, xa), 0n), Nat.is_eq(List.length(&2, TR, xb), 0n))
  Bool.pick(List<&2, SJ>, empty, acc, SJ{xa, xb, same, sl_dz(sa, sb), sa, sb} <> acc)

def sj_j(sj: List<&2, SS>, +si: SS, +i: Nat, +j: Nat, +acc: List<&2, SJ>) -> List<&2, SJ>:
  match sj:
    case []: acc
    case +s <> +t: sj_j(t, si, i, Nat.add(j, 1n), sj_add(si, s, Nat.is_eq(i, j), acc))

def sj_i(si: List<&2, SS>, +i: Nat, +all: List<&2, SS>, +acc: List<&2, SJ>) -> List<&2, SJ>:
  match si:
    case []: acc
    case +s <> +t: sj_i(t, Nat.add(i, 1n), all, sj_j(all, s, i, 0n, acc))

def sl_s(+s: Sl) -> String:
  Sl{+a, +b} = s
  "[" ++ S.f_show(a) ++ ", " ++ S.f_show(b) ++ "]"

def sb_tag(+r: Sb, +d: String) -> Sb:
  Sb{+lo, +hi, +n, +w} = r
  Sb{lo, hi, n, w ++ " " ++ d}

def sj_one2(+c: SC, +x: SJ) -> Sb:
  SC{+px, +py, +t0, +t1} = c
  SJ{+xa, +xb, +same, +dz, +sa, +sb} = x
  sb_tag(pr_lb(xa, xb, same, dz, px, py, t0, t1), "fixed z" ++ sl_s(sa) ++ " " ++ Nat.show(List.length(&2, TR, xa)) ++ " traces, moving z" ++ sl_s(sb) ++ " " ++ Nat.show(List.length(&2, TR, xb)) ++ " traces")

def sj_one(c: SC, x: SJ) -> Sb:
  sj_one2(c, x)

def sb_fold(xs: List<&2, Sb>, +acc: Sb) -> Sb:
  match xs:
    case []: acc
    case +h <> +t: sb_fold(t, sb_min(acc, h))

def sw_sb(+ta: List<&2, TV>, +tb: List<&2, TV>, +px: F64, +py: F64, +t0: F64, +t1: F64) -> Sb:
  +sl = sl_go(ves_z(ta, ves_z(tb, [])), [])
  +ss = ss_go(sl, ta, tb)
  sb_fold(B.pmap_g(~SJ, ~SC, ~Sb, ~sj_one, 1, SC{px, py, t0, t1}, sj_i(ss, 0n, ss, [])), Sb{inf(), inf(), 0n, ""})

def sw_line(+nb: String, +na: String, +px: F64, +py: F64, +d0: F64, +d1: F64, +s: Sb) -> String:
  Sb{+lo, +hi, +n, +w} = s
  "swing " ++ nb ++ " about (" ++ S.f_show(px) ++ "," ++ S.f_show(py) ++ ") axis z from " ++ S.f_show(d0) ++ " to " ++ S.f_show(d1) ++ " deg against " ++ na ++
    ": clearance [" ++ S.f_show(lo) ++ ", " ++ S.f_show(hi) ++ "] over the whole range, " ++ Nat.show(n) ++ " z-slab section pairs, lowest bound from " ++ w ++ " " ++
    Bool.pick(String, F64.is_lt(0.0f64, lo), "verdict=clearance status=certified", "verdict=contact status=uncertain")

def sw_k(+code: U64, +nb: String, +na: String, +tb: TL, +ta: TL, +vb: List<&2, TV>, +va: List<&2, TV>, +px: F64, +py: F64, +d0: F64, +d1: F64) -> String:
  match code:
    case 1u64: "error invalid-input | asm swing | why: " ++ tl_why(tb) ++ " on " ++ nb ++ " | fix: swing measures parts extruded along z turning about a z axis"
    case 2u64: "error invalid-input | asm swing | why: " ++ tl_why(ta) ++ " on " ++ na ++ " | fix: swing measures parts extruded along z turning about a z axis"
    case 3u64: "error invalid-input | asm swing | why: empty-angle-range | fix: give the start angle below the end angle in degrees"
    case _: sw_line(nb, na, px, py, d0, d1, sw_sb(va, vb, px, py, F64.mul(d0, 0.017453292519943295f64), F64.mul(d1, 0.017453292519943295f64)))

def swing_s(+nb: String, +na: String, +bb: M.Body, +ba: M.Body, +px: F64, +py: F64, +d0: F64, +d1: F64) -> String:
  +tb = traces(bb, [])
  +ta = traces(ba, [])
  sw_k(Bool.pick(U64, Bool.not(tl_ok(tb)), 1u64, Bool.pick(U64, Bool.not(tl_ok(ta)), 2u64, Bool.pick(U64, Bool.not(F64.is_lt(d0, d1)), 3u64, 0u64))),
    nb, na, tb, ta, tvs_of(bb), tvs_of(ba), px, py, d0, d1)
