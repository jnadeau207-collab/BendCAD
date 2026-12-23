import Base
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c04/types.bend as Ty
import ./sf.bend as S
import ./ef.bend as EF
import ./ls.bend as L
import ../base/par.bend as B
import ../c06/iv.bend as I
import ../c07/ivx.bend as X
import ../c07/hx.bend as HX




type CE is Data:
  CE{ e: Nat, fwd: Bool }




type KB is Data:
  KB{ b: Ty.Brep, x: Ty.Ix, ef: B.Tb<&2, List<&2, Nat>>, box: List<&2, KB>, pl: B.Tb<&2, List<&2, List<&2, V.Vec2>>>, np: Bool }




type BB is Data:
  BB{ x0: F64, x1: F64, y0: F64, y1: F64, z0: F64, z1: F64 }

def ce_e(+c: CE) -> Nat:
  CE{e, fwd} = c
  e

def ce_fw(+c: CE) -> Bool:
  CE{e, fwd} = c
  fwd

def kb_br(+k: KB) -> Ty.Brep:
  KB{+b, x, ef, box, pl, np} = k
  b

def kb_x(+k: KB) -> Ty.Ix:
  KB{b, +x, ef, box, pl, np} = k
  x

def kb_ef(+k: KB) -> B.Tb<&2, List<&2, Nat>>:
  KB{b, x, +ef, box, pl, np} = k
  ef

def kb_np(+k: KB) -> Bool:
  KB{b, x, ef, box, pl, +np} = k
  np

def kb_pl(+k: KB) -> B.Tb<&2, List<&2, List<&2, V.Vec2>>>:
  KB{b, x, ef, box, +pl, np} = k
  pl

def kb_v(+k: KB, +i: Nat) -> Ty.Vertex:
  KB{b, +x, ef, box, pl, np} = k
  Ty.Ix{+tv, +nv, te, ne, tc, nc, tl, nl, tf, nf, ts, ns, to, no} = x
  Bool.pick(Ty.Vertex, Nat.is_lt(i, nv), B.tb_get(Ty.Vertex, tv, U32.from_nat(i)), L.nth_v([], 0n))

def kb_e(+k: KB, +i: Nat) -> Ty.Edge:
  KB{b, +x, ef, box, pl, np} = k
  Ty.Ix{tv, nv, +te, +ne, tc, nc, tl, nl, tf, nf, ts, ns, to, no} = x
  Bool.pick(Ty.Edge, Nat.is_lt(i, ne), B.tb_get(Ty.Edge, te, U32.from_nat(i)), L.nth_e([], 0n))

def kb_c(+k: KB, +i: Nat) -> Ty.Coedge:
  KB{b, +x, ef, box, pl, np} = k
  Ty.Ix{tv, nv, te, ne, +tc, +nc, tl, nl, tf, nf, ts, ns, to, no} = x
  Bool.pick(Ty.Coedge, Nat.is_lt(i, nc), B.tb_get(Ty.Coedge, tc, U32.from_nat(i)), L.nth_c([], 0n))

def kb_l(+k: KB, +i: Nat) -> Ty.Loop:
  KB{b, +x, ef, box, pl, np} = k
  Ty.Ix{tv, nv, te, ne, tc, nc, +tl, +nl, tf, nf, ts, ns, to, no} = x
  Bool.pick(Ty.Loop, Nat.is_lt(i, nl), B.tb_get(Ty.Loop, tl, U32.from_nat(i)), L.nth_l([], 0n))

def kb_f(+k: KB, +i: Nat) -> Ty.Face:
  KB{b, +x, ef, box, pl, np} = k
  Ty.Ix{tv, nv, te, ne, tc, nc, tl, nl, +tf, +nf, ts, ns, to, no} = x
  Bool.pick(Ty.Face, Nat.is_lt(i, nf), B.tb_get(Ty.Face, tf, U32.from_nat(i)), L.nth_f([], 0n))

def kb_nv(+k: KB) -> Nat:
  KB{b, +x, ef, box, pl, np} = k
  Ty.Ix{tv, +nv, te, ne, tc, nc, tl, nl, tf, nf, ts, ns, to, no} = x
  nv

def kb_nf(+k: KB) -> Nat:
  KB{b, +x, ef, box, pl, np} = k
  Ty.Ix{tv, nv, te, ne, tc, nc, tl, nl, tf, +nf, ts, ns, to, no} = x
  nf

def kb_ne(+k: KB) -> Nat:
  Ty.ix_ne(kb_x(k))

def hl_i(+h: Ty.HLoop) -> Nat:
  Ty.HL{+i, +g} = h
  i

def hcs_ce(hs: List<&2, Ty.HCoedge>, +k: KB) -> List<&2, CE>:
  match hs:
    case []: []
    case +h <> +t:
      +c = kb_c(k, Ty.hc_idx(h))
      CE{Ty.he_idx(Ty.ce_edge(c)), Ty.ce_fwd(c)} <> hcs_ce(t, k)

def hls_ce(hs: List<&2, Ty.HLoop>, +b: KB) -> List<&2, List<&2, CE>>:
  match hs:
    case []: []
    case +h <> +t:
      hcs_ce(Ty.lp_ces(kb_l(b, hl_i(h))), b) <> hls_ce(t, b)

def face_ce(+b: KB, +fi: Nat) -> List<&2, List<&2, CE>>:
  hls_ce(Ty.fa_loops(kb_f(b, fi)), b)

def hcs_has_zz(hs: List<&2, Ty.HCoedge>, zz: Bool, +k: KB, +e: Nat) -> Bool:
  match hs:
    case []: zz
    case +h <> +t:
      match zz:
        case True{}: True{}
        case False{}: hcs_has_zz(t, Nat.is_eq(Ty.he_idx(Ty.ce_edge(kb_c(k, Ty.hc_idx(h)))), e), k, e)

def hcs_has(hs: List<&2, Ty.HCoedge>, +k: KB, +e: Nat) -> Bool:
  hcs_has_zz(hs, False{}, k, e)

def hls_has_zz(hs: List<&2, Ty.HLoop>, zz: Bool, +k: KB, +e: Nat) -> Bool:
  match hs:
    case []: zz
    case +h <> +t:
      match zz:
        case True{}: True{}
        case False{}: hls_has_zz(t, hcs_has(Ty.lp_ces(kb_l(k, hl_i(h))), k, e), k, e)

def hls_has(hs: List<&2, Ty.HLoop>, +k: KB, +e: Nat) -> Bool:
  hls_has_zz(hs, False{}, k, e)

def efaces_go(fs: List<&2, Ty.Face>, +k: KB, +e: Nat, +i: Nat) -> List<&2, Nat>:
  match fs:
    case []: []
    case +h <> +t:
      +rest = efaces_go(t, k, e, Nat.add(i, 1n))
      Bool.pick(List<&2, Nat>, hls_has(Ty.fa_loops(h), k, e), i <> rest, rest)

def ef_in(inr: Bool, +b: KB, +e: Nat) -> List<&2, Nat>:
  match inr:
    case True{}: B.tb_get(List<&2, Nat>, kb_ef(b), U32.from_nat(e))
    case False{}: efaces_go(Ty.brep_fas(kb_br(b)), b, e, 0n)

def edge_faces(+b: KB, +e: Nat) -> List<&2, Nat>:
  ef_in(Nat.is_lt(e, kb_ne(b)), b, e)

def ef_push(+xs: List<&2, Nat>, +fi: Nat) -> List<&2, Nat>:
  match xs:
    case []: [fi]
    case +h <> +t: Bool.pick(List<&2, Nat>, Nat.is_eq(h, fi), h <> t, fi <> h <> t)

def ef_set(inr: Bool, +t: B.Tb<&2, List<&2, Nat>>, +e: Nat, +fi: Nat) -> B.Tb<&2, List<&2, Nat>>:
  match inr:
    case True{}: B.tb_set(List<&2, Nat>, t, U32.from_nat(e), ef_push(B.tb_get(List<&2, Nat>, t, U32.from_nat(e)), fi))
    case False{}: t

def ef_hcs(hs: List<&2, Ty.HCoedge>, +k: KB, +fi: Nat, +t: B.Tb<&2, List<&2, Nat>>) -> B.Tb<&2, List<&2, Nat>>:
  match hs:
    case []: t
    case +h <> +r:
      +e = Ty.he_idx(Ty.ce_edge(kb_c(k, Ty.hc_idx(h))))
      ef_hcs(r, k, fi, ef_set(Nat.is_lt(e, kb_ne(k)), t, e, fi))

def ef_hls(hs: List<&2, Ty.HLoop>, +k: KB, +fi: Nat, +t: B.Tb<&2, List<&2, Nat>>) -> B.Tb<&2, List<&2, Nat>>:
  match hs:
    case []: t
    case +h <> +r: ef_hls(r, k, fi, ef_hcs(Ty.lp_ces(kb_l(k, hl_i(h))), k, fi, t))

def ef_go(n: Nat, +k: KB, +t: B.Tb<&2, List<&2, Nat>>) -> B.Tb<&2, List<&2, Nat>>:
  match n:
    case 0n: t
    case 1n+(+i): ef_go(i, k, ef_hls(Ty.fa_loops(kb_f(k, i)), k, i, t))

def kb_of(+b: Ty.Brep) -> KB:
  +x = Ty.ix_of(b)
  +z = {[] : List<&2, Nat>}
  +zp = {[] : List<&2, List<&2, V.Vec2>>}
  +k0 = {KB{b, x, B.tb_of(List<&2, Nat>, [], z), [], B.tb_of(List<&2, List<&2, V.Vec2>>, [], zp), False{}} : KB}
  {KB{b, x, ef_go(Ty.ix_nf(x), k0, B.tb_of(List<&2, Nat>, B.rep_n(List<&2, Nat>, Ty.ix_ne(x), z), z)), [], B.tb_of(List<&2, List<&2, V.Vec2>>, [], zp), False{}} : KB}

def face_surf(+b: KB, +fi: Nat) -> G.GVal:
  Ty.fa_surf(kb_f(b, fi))

def face_same(+b: KB, +fi: Nat) -> Bool:
  Ty.fa_same(kb_f(b, fi))

def nfaces(+b: KB) -> Nat:
  kb_nf(b)

def nedges(+b: KB) -> Nat:
  kb_ne(b)

def edge_at(+b: KB, +e: Nat) -> Ty.Edge:
  kb_e(b, e)

def vpt(+b: KB, +v: Ty.HVertex) -> V.Point:
  Ty.vx_p(kb_v(b, Ty.hv_idx(v)))

def is_line(+k: Ty.EdgeKind) -> Bool:
  match k:
    case Ty.EK_curve{+c, +d}:
      match c:
        case G.GV_ln{w}: True{}
        case _: False{}
    case Ty.EK_degenerate{}: False{}

def nseg(+k: Ty.EdgeKind) -> Nat:
  Bool.pick(Nat, is_line(k), 1n, 32n)

def uv_raw(+s: S.SF, +p: V.Point) -> V.Vec2:
  S.sf_uv(s, p)

def at_pole(+s: S.SF, +q: V.Vec2) -> Bool:
  Bool.and(S.is_sph(s), F64.is_le(F64.sub(S.sf_r(s), F64.abs(V.v2_y(q))), F64.mul(1.0e-12f64, S.sf_r(s))))

def unwrap(+s: S.SF, +prev: V.Vec2, +q: V.Vec2) -> V.Vec2:
  Bool.pick(V.Vec2, at_pole(s, q), V.V2{V.v2_x(prev), V.v2_y(q)},
    Bool.pick(V.Vec2, S.sf_periodic(s),
      V.V2{F64.add(V.v2_x(prev), S.ang_diff(V.v2_x(prev), V.v2_x(q))), V.v2_y(q)}, q))

def samp_go(n: Nat, +s: S.SF, +c: G.GVal, +t0: F64, +dt: F64, +k: F64, +prev: V.Vec2,
    +acc: List<&2, V.Vec2>) -> List<&2, V.Vec2>:
  match n:
    case 0n: acc
    case 1n+m:
      +q = unwrap(s, prev, uv_raw(s, EF.ev(c, F64.add(t0, F64.mul(k, dt)))))
      samp_go(m, s, c, t0, dt, F64.add(k, 1.0f64), q, q <> acc)

def pole_head(+s: S.SF, xs: List<&2, V.Vec2>) -> List<&2, V.Vec2>:
  match xs:
    case []: []
    case +h <> +t:
      match t:
        case []: [h]
        case +h2 <> +t2:
          Bool.pick(List<&2, V.Vec2>, at_pole(s, h), V.V2{V.v2_x(h2), V.v2_y(h)} <> h2 <> t2, h <> h2 <> t2)

def poly_of(+s: S.SF, +k: Ty.EdgeKind, +t0: F64, +t1: F64, +start: V.Vec2) -> List<&2, V.Vec2>:
  +n = nseg(k)
  +c = EF.ek_curve(k)
  +dt = F64.div(F64.sub(t1, t0), L.f64_of(n))
  pole_head(s, List.reverse(&2, V.Vec2, samp_go(n, s, c, t0, dt, 1.0f64, start, [start])))

def ce_poly(+s: S.SF, +b: KB, +c: CE, +start: V.Vec2) -> List<&2, V.Vec2>:
  +ed = edge_at(b, ce_e(c))
  +k = Ty.ed_kind(ed)
  +fw = ce_fw(c)
  poly_of(s, k, Bool.pick(F64, fw, EF.ek_lo(k), EF.ek_hi(k)), Bool.pick(F64, fw, EF.ek_hi(k), EF.ek_lo(k)), start)

def ce_start3(+b: KB, +c: CE) -> V.Point:
  +ed = edge_at(b, ce_e(c))
  vpt(b, Bool.pick(Ty.HVertex, ce_fw(c), Ty.ed_v0(ed), Ty.ed_v1(ed)))

def drop1(xs: List<&2, V.Vec2>) -> List<&2, V.Vec2>:
  match xs:
    case []: []
    case +h <> +t: t

def loop_poly_go(cs: List<&2, CE>, +s: S.SF, +b: KB, +start: V.Vec2,
    +acc: List<&2, V.Vec2>) -> List<&2, V.Vec2>:
  match cs:
    case []: acc
    case +h <> +t:
      +p = ce_poly(s, b, h, start)
      loop_poly_go(t, s, b, L.last_v2(p, start), List.append(&2, V.Vec2, acc, drop1(p)))

def loop_poly(+s: S.SF, +b: KB, +cs: List<&2, CE>) -> List<&2, V.Vec2>:
  match cs:
    case []: []
    case +h <> +t:
      +st = uv_raw(s, ce_start3(b, h))
      loop_poly_go(h <> t, s, b, st, [st])

def face_polys_go(ls: List<&2, List<&2, CE>>, +s: S.SF, +b: KB) -> List<&2, List<&2, V.Vec2>>:
  match ls:
    case []: []
    case +h <> +t: loop_poly(s, b, h) <> face_polys_go(t, s, b)

def per_q(+lo: F64, +qx: F64) -> F64:
  +k = S.f_round(F64.div(F64.sub(lo, qx), S.two_pi()))
  +q0 = F64.add(qx, F64.mul(k, S.two_pi()))
  Bool.pick(F64, F64.is_lt(q0, lo), F64.add(qx, F64.mul(F64.add(k, 1.0f64), S.two_pi())), q0)

def close_short(is_last: Bool, +first: V.Vec2, +h: V.Vec2) -> V.Vec2:
  match is_last:
    case False{}: h
    case True{}:
      Bool.pick(V.Vec2, F64.is_lt(F64.abs(S.ang_diff(V.v2_x(first), V.v2_x(h))), 1.0e-6f64),
        V.V2{V.v2_x(first), V.v2_y(h)}, h)

def close_wide(is_last: Bool, +first: V.Vec2, +h: V.Vec2) -> V.Vec2:
  match is_last:
    case False{}: h
    case True{}:
      +w = S.f_round(F64.div(F64.sub(V.v2_x(h), V.v2_x(first)), S.two_pi()))
      +ex = F64.add(V.v2_x(first), F64.mul(w, S.two_pi()))
      Bool.pick(V.Vec2, F64.is_lt(F64.abs(F64.sub(V.v2_x(h), ex)), 1.0e-6f64),
        V.V2{ex, V.v2_y(h)}, h)

def seg_cross_short(+a: V.Vec2, +bb: V.Vec2, +q: V.Vec2) -> Bool:
  +da = S.ang_diff(V.v2_x(q), V.v2_x(a))
  +db = S.ang_diff(V.v2_x(q), V.v2_x(bb))
  +short = F64.is_lt(F64.abs(F64.sub(db, da)), S.pi())
  +str = Bool.or(Bool.and(F64.is_le(da, 0.0f64), F64.is_lt(0.0f64, db)),
    Bool.and(F64.is_le(db, 0.0f64), F64.is_lt(0.0f64, da)))
  +t = F64.div(F64.neg(da), F64.sub(db, da))
  +y = F64.add(V.v2_y(a), F64.mul(t, F64.sub(V.v2_y(bb), V.v2_y(a))))
  Bool.and(Bool.and(short, str), F64.is_lt(V.v2_y(q), y))

def seg_cross_wide(+a: V.Vec2, +bb: V.Vec2, +q: V.Vec2) -> Bool:
  +ax = V.v2_x(a)
  +bx = V.v2_x(bb)
  +lo = F64.min(ax, bx)
  +hi = F64.max(ax, bx)
  +qx = per_q(lo, V.v2_x(q))
  +str = Bool.and(F64.is_le(lo, qx), F64.is_lt(qx, hi))
  +t = F64.div(F64.sub(qx, ax), F64.sub(bx, ax))
  +y = F64.add(V.v2_y(a), F64.mul(t, F64.sub(V.v2_y(bb), V.v2_y(a))))
  Bool.and(str, F64.is_lt(V.v2_y(q), y))

def seg_cross_per_m(is_short: Bool, +is_last: Bool, +first: V.Vec2, +a: V.Vec2, +bb: V.Vec2, +q: V.Vec2) -> Bool:
  match is_short:
    case True{}: seg_cross_short(a, close_short(is_last, first, bb), q)
    case False{}: seg_cross_wide(a, close_wide(is_last, first, bb), q)

def seg_cross_per(+is_last: Bool, +first: V.Vec2, +a: V.Vec2, +bb: V.Vec2, +q: V.Vec2) -> Bool:
  seg_cross_per_m(F64.is_lt(F64.abs(F64.sub(V.v2_x(bb), V.v2_x(a))), S.pi()), is_last, first, a, bb, q)

def seg_cross_pl(+a: V.Vec2, +bb: V.Vec2, +q: V.Vec2) -> Bool:
  +ax = V.v2_x(a)
  +bx = V.v2_x(bb)
  +qx = V.v2_x(q)
  +str = Bool.or(Bool.and(F64.is_le(ax, qx), F64.is_lt(qx, bx)), Bool.and(F64.is_le(bx, qx), F64.is_lt(qx, ax)))
  +t = F64.div(F64.sub(qx, ax), F64.sub(bx, ax))
  +y = F64.add(V.v2_y(a), F64.mul(t, F64.sub(V.v2_y(bb), V.v2_y(a))))
  Bool.and(str, F64.is_lt(V.v2_y(q), y))

def seg_cross_k(per: Bool, +is_last: Bool, +first: V.Vec2, +a: V.Vec2, +bb: V.Vec2, +q: V.Vec2) -> Bool:
  match per:
    case True{}: seg_cross_per(is_last, first, a, bb, q)
    case False{}: seg_cross_pl(a, bb, q)

def seg_cross(+s: S.SF, +a: V.Vec2, +bb: V.Vec2, +q: V.Vec2) -> Bool:
  seg_cross_k(S.sf_periodic(s), False{}, a, a, bb, q)

def poly_cross_go(ps: List<&2, V.Vec2>, +s: S.SF, +q: V.Vec2, +first: V.Vec2, +prev: V.Vec2, +n: Nat) -> Nat:
  match ps:
    case []: n
    case +h <> +t:
      match t:
        case []: Bool.pick(Nat, seg_cross_k(S.sf_periodic(s), True{}, first, prev, h, q), Nat.add(n, 1n), n)
        case +h2 <> +t2:
          poly_cross_go(h2 <> t2, s, q, first, h, Bool.pick(Nat, seg_cross(s, prev, h, q), Nat.add(n, 1n), n))

def poly_cross(ps: List<&2, V.Vec2>, +s: S.SF, +q: V.Vec2, +prev: V.Vec2, +n: Nat) -> Nat:
  poly_cross_go(ps, s, q, prev, prev, n)

def polys_cross(ls: List<&2, List<&2, V.Vec2>>, +s: S.SF, +q: V.Vec2) -> Nat:
  match ls:
    case []: 0n
    case +h <> +t:
      match h:
        case []: polys_cross(t, s, q)
        case +a <> +r: Nat.add(poly_cross(r, s, q, a, 0n), polys_cross(t, s, q))

def pip(+s: S.SF, +ls: List<&2, List<&2, V.Vec2>>, +q: V.Vec2) -> Bool:
  Nat.is_eq(Nat.mod(polys_cross(ls, s, q), 2n), 1n)

def circ_dist(+c0: V.Point, +n: V.Dir, +r: F64, +p: V.Point) -> F64:
  +q = S.psub(p, c0)
  +oop = S.dot(q, n)
  +rad = S.dlen(S.dadd(q, F64.neg(oop), n))
  +dr = F64.sub(rad, r)
  F64.sqrt(F64.add(F64.mul(dr, dr), F64.mul(oop, oop)))

def seg3_dist(+a: V.Point, +b: V.Point, +p: V.Point) -> F64:
  +d = S.psub(b, a)
  +l2 = S.dot(d, d)
  +t0 = Bool.pick(F64, F64.is_lt(0.0f64, l2), F64.div(S.dot(S.psub(p, a), d), l2), 0.0f64)
  +t = F64.min(1.0f64, F64.max(0.0f64, t0))
  S.dist(p, S.padd(a, t, d))

def ang(+a: V.Dir, +d: V.Dir, +n: V.Dir) -> F64:
  +t = S.fatan2(S.dot(S.cross(a, d), n), S.dot(a, d))
  Bool.pick(F64, F64.is_lt(t, 0.0f64), F64.add(t, 6.283185307179586f64), t)

def arc_dist(+c0: V.Point, +n: V.Dir, +r: F64, +pa: V.Point, +pb: V.Point, +pm: V.Point, +p: V.Point) -> F64:
  +a = S.psub(pa, c0)
  +q = S.psub(p, c0)
  +d = S.dadd(q, F64.neg(S.dot(q, n)), n)
  +tb = ang(a, S.psub(pb, c0), n)
  +tm = ang(a, S.psub(pm, c0), n)
  +td = ang(a, d, n)
  +inside = Bool.pick(Bool, F64.is_le(tm, tb), F64.is_le(td, tb), F64.is_le(tb, td))
  Bool.pick(F64, inside, circ_dist(c0, n, r, p), F64.min(S.dist(p, pa), S.dist(p, pb)))

def rq_dist(round: Bool, w: G.RQBez, +p: V.Point) -> F64:
  match round:
    case False{}: EF.cn_dist(w, p)
    case True{}:
      G.Rq{+p0, +p1, +p2, +w0, +w1, +w2} = w
      +m = S.padd(p0, 0.5f64, S.psub(p2, p0))
      +kk = F64.div(F64.mul(w1, w1), F64.sub(1.0f64, F64.mul(w1, w1)))
      +c0 = S.padd(m, kk, S.psub(m, p1))
      +n = S.dunit(S.cross(S.psub(p0, c0), S.psub(p1, c0)))
      arc_dist(c0, n, S.dist(p0, c0), p0, p2, S.padd(c0, S.dist(p0, c0), S.dunit(S.psub(p1, c0))), p)

def sh_dist_go(n: Nat, +w: G.SpiralHelix, +t0: F64, +dt: F64, +k: F64, +prev: V.Point, +p: V.Point, +best: F64) -> F64:
  match n:
    case 0n: best
    case 1n+m:
      +q = HX.sh_pt(w, F64.add(t0, F64.mul(k, dt)))
      sh_dist_go(m, w, t0, dt, F64.add(k, 1.0f64), q, p, F64.min(best, seg3_dist(prev, q, p)))

def sh_dist(+w: G.SpiralHelix, +lo: F64, +hi: F64, +p: V.Point) -> F64:
  sh_dist_go(16n, w, lo, F64.div(F64.sub(hi, lo), 16.0f64), 1.0f64, HX.sh_pt(w, lo), p, F64.div(1.0f64, 0.0f64))

def curve_dist(+c: G.GVal, +lo: F64, +hi: F64, +p: V.Point) -> F64:
  match c:
    case G.GV_ln{w}:
      G.Ln{+p0, +d} = w
      seg3_dist(S.padd(p0, lo, d), S.padd(p0, hi, d), p)
    case G.GV_cc{w}:
      G.Cc{+c0, +u, +v, +r} = w
      +full = F64.is_le(6.283185307179586f64, F64.sub(hi, lo))
      Bool.pick(F64, full, circ_dist(c0, S.dunit(S.cross(u, v)), r, p),
        arc_dist(c0, S.dunit(S.cross(u, v)), r, EF.ev(G.GV_cc{G.Cc{c0, u, v, r}}, lo), EF.ev(G.GV_cc{G.Cc{c0, u, v, r}}, hi),
          EF.ev(G.GV_cc{G.Cc{c0, u, v, r}}, F64.mul(0.5f64, F64.add(lo, hi))), p))
    case G.GV_rq{+w}: rq_dist(EF.rq_round(w), w, p)
    case G.GV_bz{w}:
      G.Bz{+p0, +p1, +p2, +p3} = w
      seg3_dist(p0, p3, p)
    case G.GV_sh{w}: sh_dist(w, lo, hi, p)
    case _: F64.div(1.0f64, 0.0f64)

def ces_dist(cs: List<&2, CE>, +b: KB, +p: V.Point, +best: F64) -> F64:
  match cs:
    case []: best
    case +h <> +t:
      +k = Ty.ed_kind(edge_at(b, ce_e(h)))
      ces_dist(t, b, p, F64.min(best, curve_dist(EF.ek_curve(k), EF.ek_lo(k), EF.ek_hi(k), p)))

def lps_dist(ls: List<&2, List<&2, CE>>, +b: KB, +p: V.Point, +best: F64) -> F64:
  match ls:
    case []: best
    case +h <> +t: lps_dist(t, b, p, ces_dist(h, b, p, best))

def sph_axes() -> List<&2, V.Dir>:
  +k = {0.5773502691896258f64 : F64}
  [S.dr(0.0f64, 0.0f64, 1.0f64), S.dr(1.0f64, 0.0f64, 0.0f64), S.dr(0.0f64, 1.0f64, 0.0f64), S.dr(k, k, k),
    S.dr(k, F64.neg(k), k), S.dr(F64.neg(k), k, k), S.dr(k, k, F64.neg(k))]

def pole_clear(+ls: List<&2, List<&2, CE>>, +b: KB, +o: V.Point, +r: F64, +a: V.Dir) -> F64:
  F64.min(lps_dist(ls, b, S.padd(o, r, a), F64.div(1.0f64, 0.0f64)),
    lps_dist(ls, b, S.padd(o, F64.neg(r), a), F64.div(1.0f64, 0.0f64)))

def best_ax(xs: List<&2, V.Dir>, +ls: List<&2, List<&2, CE>>, +b: KB, +o: V.Point, +r: F64,
    +best: V.Dir, +bd: F64) -> V.Dir:
  match xs:
    case []: best
    case +h <> +t:
      +d = pole_clear(ls, b, o, r, h)
      +better = F64.is_lt(bd, d)
      best_ax(t, ls, b, o, r, Bool.pick(V.Dir, better, h, best), Bool.pick(F64, better, d, bd))

def sph_frame(+s: S.SF, +ls: List<&2, List<&2, CE>>, +b: KB) -> S.SF:
  +a = best_ax(sph_axes(), ls, b, S.sf_o(s), S.sf_r(s), S.sf_a(s), F64.neg(1.0f64))
  +e1 = S.perp_of(a)
  S.SF{S.k_sph(), S.sf_o(s), e1, a, S.sf_r(s), 0.0f64, 0.0f64}

def tor_acc(cs: List<&2, CE>, +s: S.SF, +b: KB, +acc: V.Vec2) -> V.Vec2:
  match cs:
    case []: acc
    case +h <> +t:
      +v = S.tor_v(s, S.psub(ce_start3(b, h), S.sf_o(s)))
      tor_acc(t, s, b, V.V2{F64.add(V.v2_x(acc), S.fcos(v)), F64.add(V.v2_y(acc), S.fsin(v))})

def tor_accs(ls: List<&2, List<&2, CE>>, +s: S.SF, +b: KB, +acc: V.Vec2) -> V.Vec2:
  match ls:
    case []: acc
    case +h <> +t: tor_accs(t, s, b, tor_acc(h, s, b, acc))

def tor_frame(+s: S.SF, +ls: List<&2, List<&2, CE>>, +b: KB) -> S.SF:
  +m = tor_accs(ls, s, b, V.V2{0.0f64, 0.0f64})
  S.SF{S.k_tor(), S.sf_o(s), S.sf_e1(s), S.sf_a(s), S.sf_r(s), S.sf_r2(s), S.fatan2(V.v2_y(m), V.v2_x(m))}

def sf_pick(+k: U64, +s: S.SF, +b: KB, +fi: Nat) -> S.SF:
  match k:
    case 4u64: sph_frame(s, face_ce(b, fi), b)
    case 5u64: tor_frame(s, face_ce(b, fi), b)
    case _: s

def face_sf(+b: KB, +fi: Nat) -> S.SF:
  +s = S.sf_of(face_surf(b, fi))
  sf_pick(S.sf_kind(s), s, b, fi)

def face_polys_c(+b: KB, +fi: Nat) -> List<&2, List<&2, V.Vec2>>:
  face_polys_go(face_ce(b, fi), face_sf(b, fi), b)

def face_polys_k(c: Bool, +b: KB, +fi: Nat) -> List<&2, List<&2, V.Vec2>>:
  match c:
    case True{}: B.tb_get(List<&2, List<&2, V.Vec2>>, kb_pl(b), U32.from_nat(fi))
    case False{}: face_polys_c(b, fi)

def face_an(+b: KB, +fi: Nat) -> Bool:
  +k = S.sf_kind(face_sf(b, fi))
  Bool.and(Bool.not(U64.is_eq(k, 6u64)), Bool.not(U64.is_eq(k, 7u64)))

def face_polys(+b: KB, +fi: Nat) -> List<&2, List<&2, V.Vec2>>:
  face_polys_k(Bool.and(kb_np(b), face_an(b, fi)), b, fi)

def pl_one(c: Bool, +b: KB, +fi: Nat) -> List<&2, List<&2, V.Vec2>>:
  match c:
    case True{}: face_polys_c(b, fi)
    case False{}: []

def pl_job(c: KB, i: Nat) -> List<&2, List<&2, V.Vec2>>:
  KB{+b, +x, +ef, +box, +pl, +np} = c
  +at = i
  +k = {KB{b, x, ef, box, pl, np} : KB}
  pl_one(face_an(k, at), k, at)

def kb_poly(+k: KB) -> KB:
  KB{+b, +x, +ef, +box, pl, np} = k
  +zp = {[] : List<&2, List<&2, V.Vec2>>}
  KB{b, x, ef, box, B.tb_of(List<&2, List<&2, V.Vec2>>, B.pmap_g(~Nat, ~KB, ~List<&2, List<&2, V.Vec2>>, ~pl_job, 1, KB{b, x, ef, box, B.tb_of(List<&2, List<&2, V.Vec2>>, [], zp), False{}}, L.nat_range(Ty.ix_nf(x))), zp), True{}}

def bnd_near(+b: KB, +fi: Nat, +p: V.Point) -> Bool:
  F64.is_lt(lps_dist(face_ce(b, fi), b, p, F64.div(1.0f64, 0.0f64)), 1.0e-7f64)

def bb_pt(+p: V.Point) -> BB:
  BB{V.pt_x(p), V.pt_x(p), V.pt_y(p), V.pt_y(p), V.pt_z(p), V.pt_z(p)}

def bb_join(+a: BB, +b: BB) -> BB:
  BB{+ax0, +ax1, +ay0, +ay1, +az0, +az1} = a
  BB{+bx0, +bx1, +by0, +by1, +bz0, +bz1} = b
  BB{F64.min(ax0, bx0), F64.max(ax1, bx1), F64.min(ay0, by0), F64.max(ay1, by1), F64.min(az0, bz0), F64.max(az1, bz1)}

def bb_pad(+a: BB, +e: F64) -> BB:
  BB{+x0, +x1, +y0, +y1, +z0, +z1} = a
  BB{F64.sub(x0, e), F64.add(x1, e), F64.sub(y0, e), F64.add(y1, e), F64.sub(z0, e), F64.add(z1, e)}

def bb_span(+a: BB) -> F64:
  BB{+x0, +x1, +y0, +y1, +z0, +z1} = a
  F64.max(F64.sub(x1, x0), F64.max(F64.sub(y1, y0), F64.sub(z1, z0)))

def bb_dis(+a: BB, +b: BB) -> Bool:
  BB{+ax0, +ax1, +ay0, +ay1, +az0, +az1} = a
  BB{+bx0, +bx1, +by0, +by1, +bz0, +bz1} = b
  Bool.or(F64.is_lt(ax1, bx0), Bool.or(F64.is_lt(bx1, ax0), Bool.or(F64.is_lt(ay1, by0),
    Bool.or(F64.is_lt(by1, ay0), Bool.or(F64.is_lt(az1, bz0), F64.is_lt(bz1, az0))))))

def bb_empty() -> BB:
  BB{1.0e300f64, F64.neg(1.0e300f64), 1.0e300f64, F64.neg(1.0e300f64), 1.0e300f64, F64.neg(1.0e300f64)}

def bb_huge() -> BB:
  BB{F64.neg(1.0e300f64), 1.0e300f64, F64.neg(1.0e300f64), 1.0e300f64, F64.neg(1.0e300f64), 1.0e300f64}

def half_of(+u: F64, +v: F64, +r: F64) -> F64:
  F64.mul(r, F64.sqrt(F64.add(F64.mul(u, u), F64.mul(v, v))))

def cc_bb(+c: G.Circle3) -> BB:
  G.Cc{+o, +e1, +e2, +r} = c
  +hx = half_of(V.dr_x(e1), V.dr_x(e2), r)
  +hy = half_of(V.dr_y(e1), V.dr_y(e2), r)
  +hz = half_of(V.dr_z(e1), V.dr_z(e2), r)
  BB{F64.sub(V.pt_x(o), hx), F64.add(V.pt_x(o), hx), F64.sub(V.pt_y(o), hy), F64.add(V.pt_y(o), hy),
    F64.sub(V.pt_z(o), hz), F64.add(V.pt_z(o), hz)}

def iv3_bb(+bx: List<&2, I.I>) -> BB:
  +ix = X.vn(bx, 0n)
  +iy = X.vn(bx, 1n)
  +iz = X.vn(bx, 2n)
  BB{I.i_lo(ix), I.i_hi(ix), I.i_lo(iy), I.i_hi(iy), I.i_lo(iz), I.i_hi(iz)}

def curve_bb(+g: G.GVal, +lo: F64, +hi: F64) -> BB:
  match g:
    case G.GV_ln{w}: bb_join(bb_pt(EF.ev(g, lo)), bb_pt(EF.ev(g, hi)))
    case G.GV_cc{w}: cc_bb(w)
    case G.GV_rq{w}:
      G.Rq{+p0, +p1, +p2, w0, w1, w2} = w
      bb_join(bb_pt(p0), bb_join(bb_pt(p1), bb_pt(p2)))
    case G.GV_bz{w}:
      G.Bz{+p0, +p1, +p2, +p3} = w
      bb_join(bb_join(bb_pt(p0), bb_pt(p1)), bb_join(bb_pt(p2), bb_pt(p3)))
    case G.GV_sh{w}: iv3_bb(HX.sh_sub_bx(w, lo, hi))
    case _: bb_huge()

def ek_bb(+k: Ty.EdgeKind) -> BB:
  match k:
    case Ty.EK_curve{+c, +d}: curve_bb(c, EF.ek_lo(k), EF.ek_hi(k))
    case Ty.EK_degenerate{}: bb_huge()

def ces_bb(cs: List<&2, CE>, +b: KB, +acc: BB) -> BB:
  match cs:
    case []: acc
    case +h <> +t: ces_bb(t, b, bb_join(acc, ek_bb(Ty.ed_kind(edge_at(b, ce_e(h))))))

def lps_bb(ls: List<&2, List<&2, CE>>, +b: KB, +acc: BB) -> BB:
  match ls:
    case []: acc
    case +h <> +t: lps_bb(t, b, ces_bb(h, b, acc))

def ce_turn(+s: S.SF, +b: KB, +h: CE) -> F64:
  +k = Ty.ed_kind(edge_at(b, ce_e(h)))
  +lo = EF.ek_lo(k)
  +hi = EF.ek_hi(k)
  +a = Bool.pick(F64, ce_fw(h), lo, hi)
  +z = Bool.pick(F64, ce_fw(h), hi, lo)
  +ps = poly_of(s, k, a, z, uv_raw(s, EF.ev(EF.ek_curve(k), a)))
  F64.sub(V.v2_x(L.nth_v2(ps, Nat.sub(List.length(&2, V.Vec2, ps), 1n))), V.v2_x(L.nth_v2(ps, 0n)))

def lp_turn(cs: List<&2, CE>, +s: S.SF, +b: KB, +acc: F64) -> F64:
  match cs:
    case []: acc
    case +h <> +t: lp_turn(t, s, b, F64.add(acc, ce_turn(s, b, h)))

def wraps_go(ls: List<&2, List<&2, CE>>, +s: S.SF, +b: KB, +n: Nat) -> Nat:
  match ls:
    case []: n
    case +h <> +t:
      +w = F64.is_lt(3.0f64, F64.abs(lp_turn(h, s, b, 0.0f64)))
      wraps_go(t, s, b, Bool.pick(Nat, w, Nat.add(n, 1n), n))

def lps_turn(ls: List<&2, List<&2, CE>>, +s: S.SF, +b: KB, +acc: F64) -> F64:
  match ls:
    case []: acc
    case +h <> +t: lps_turn(t, s, b, F64.add(acc, lp_turn(h, s, b, 0.0f64)))

def north_x(+b: KB, +fi: Nat, +s: S.SF) -> Bool:
  +w = S.f_round(F64.div(lps_turn(face_ce(b, fi), s, b, 0.0f64), S.two_pi()))
  +sg = Bool.pick(F64, face_same(b, fi), w, F64.neg(w))
  Bool.and(S.is_sph(s), F64.is_lt(0.0f64, sg))

def north_k(sp: Bool, +b: KB, +fi: Nat, +s: S.SF) -> Bool:
  match sp:
    case False{}: False{}
    case True{}: north_x(b, fi, s)

def north(+b: KB, +fi: Nat, +s: S.SF) -> Bool:
  north_k(S.is_sph(s), b, fi, s)

def xr_up(+a: V.Vec2, +bb: V.Vec2, +q: V.Vec2) -> Bool:
  +ax = V.v2_x(a)
  +bx = V.v2_x(bb)
  +qx = V.v2_x(q)
  Bool.or(Bool.and(F64.is_le(ax, qx), F64.is_lt(qx, bx)), Bool.and(F64.is_le(bx, qx), F64.is_lt(qx, ax)))

def xr_chord(+a: V.Vec2, +bb: V.Vec2, +q: V.Vec2) -> Nat:
  +ax = V.v2_x(a)
  +bx = V.v2_x(bb)
  +t = F64.div(F64.sub(V.v2_x(q), ax), F64.sub(bx, ax))
  +y = F64.add(V.v2_y(a), F64.mul(t, F64.sub(V.v2_y(bb), V.v2_y(a))))
  Bool.pick(Nat, Bool.and(xr_up(a, bb, q), F64.is_lt(V.v2_y(q), y)), 1n, 0n)

def xr_pad(+a: V.Vec2, +bb: V.Vec2, +m: V.Vec2) -> F64:
  +dx = F64.sub(V.v2_x(m), F64.mul(0.5f64, F64.add(V.v2_x(a), V.v2_x(bb))))
  +dy = F64.sub(V.v2_y(m), F64.mul(0.5f64, F64.add(V.v2_y(a), V.v2_y(bb))))
  +sc = F64.add(1.0f64, F64.max(F64.max(F64.abs(V.v2_x(a)), F64.abs(V.v2_y(a))), F64.max(F64.abs(V.v2_x(bb)), F64.abs(V.v2_y(bb)))))
  F64.add(F64.mul(2.0f64, F64.sqrt(F64.add(F64.mul(dx, dx), F64.mul(dy, dy)))), F64.mul(1.0e-12f64, sc))

def min3(+a: F64, +b: F64, +c: F64) -> F64:
  F64.min(a, F64.min(b, c))

def max3(+a: F64, +b: F64, +c: F64) -> F64:
  F64.max(a, F64.max(b, c))

def xr_code(+a: V.Vec2, +bb: V.Vec2, +m: V.Vec2, +q: V.Vec2) -> U64:
  +pad = xr_pad(a, bb, m)
  +qx = V.v2_x(q)
  +qy = V.v2_y(q)
  +miss = Bool.or(Bool.or(F64.is_lt(qx, F64.sub(min3(V.v2_x(a), V.v2_x(bb), V.v2_x(m)), pad)),
    F64.is_lt(F64.add(max3(V.v2_x(a), V.v2_x(bb), V.v2_x(m)), pad), qx)), F64.is_lt(F64.add(max3(V.v2_y(a), V.v2_y(bb), V.v2_y(m)), pad), qy))
  +above = F64.is_lt(qy, F64.sub(min3(V.v2_y(a), V.v2_y(bb), V.v2_y(m)), pad))
  Bool.pick(U64, miss, 0u64, Bool.pick(U64, above, 1u64, 2u64))

def xr_mid(+s: S.SF, +c: G.GVal, +t0: F64, +t1: F64) -> V.Vec2:
  uv_raw(s, EF.ev(c, F64.mul(0.5f64, F64.add(t0, t1))))

def xr_arc(n: Nat, code: U64, +s: S.SF, +c: G.GVal, +t0: F64, +t1: F64, +a: V.Vec2, +bb: V.Vec2, +m: V.Vec2, +q: V.Vec2) -> Nat:
  match n:
    case 0n: xr_chord(a, bb, q)
    case 1n+(+k):
      match code:
        case 0u64: 0n
        case 1u64: Bool.pick(Nat, xr_up(a, bb, q), 1n, 0n)
        case _:
          +tm = F64.mul(0.5f64, F64.add(t0, t1))
          +m0 = xr_mid(s, c, t0, tm)
          +m1 = xr_mid(s, c, tm, t1)
          Nat.add(xr_arc(k, xr_code(a, m, m0, q), s, c, t0, tm, a, m, m0, q), xr_arc(k, xr_code(m, bb, m1, q), s, c, tm, t1, m, bb, m1, q))

def xr_kind(cv: Bool, +s: S.SF, +k: Ty.EdgeKind, +a: V.Vec2, +bb: V.Vec2, +q: V.Vec2) -> Nat:
  match cv:
    case False{}: xr_chord(a, bb, q)
    case True{}:
      +m = xr_mid(s, EF.ek_curve(k), EF.ek_lo(k), EF.ek_hi(k))
      xr_arc(30n, xr_code(a, bb, m, q), s, EF.ek_curve(k), EF.ek_lo(k), EF.ek_hi(k), a, bb, m, q)

def xr_ce(+s: S.SF, +b: KB, +c: CE, +q: V.Vec2) -> Nat:
  +ed = edge_at(b, ce_e(c))
  +k = Ty.ed_kind(ed)
  +a = uv_raw(s, vpt(b, Ty.ed_v0(ed)))
  +bb = uv_raw(s, vpt(b, Ty.ed_v1(ed)))
  +cv = Bool.and(Ty.ekind_is_curve(k), Bool.not(is_line(k)))
  xr_kind(cv, s, k, a, bb, q)

def xr_ces(cs: List<&2, CE>, +s: S.SF, +b: KB, +q: V.Vec2, +n: Nat) -> Nat:
  match cs:
    case []: n
    case +h <> +t: xr_ces(t, s, b, q, Nat.add(n, xr_ce(s, b, h, q)))

def xr_lps(ls: List<&2, List<&2, CE>>, +s: S.SF, +b: KB, +q: V.Vec2, +n: Nat) -> Nat:
  match ls:
    case []: n
    case +h <> +t: xr_lps(t, s, b, q, xr_ces(h, s, b, q, n))

def pip_pl(+b: KB, +fi: Nat, +s: S.SF, +q: V.Vec2) -> Bool:
  Nat.is_eq(Nat.mod(xr_lps(face_ce(b, fi), s, b, q, 0n), 2n), 1n)

def seg_near(+a: V.Vec2, +bb: V.Vec2, +q: V.Vec2) -> Bool:
  +dx = F64.sub(V.v2_x(bb), V.v2_x(a))
  +dy = F64.sub(V.v2_y(bb), V.v2_y(a))
  +l2 = F64.add(F64.mul(dx, dx), F64.mul(dy, dy))
  +qx = F64.sub(V.v2_x(q), V.v2_x(a))
  +qy = F64.sub(V.v2_y(q), V.v2_y(a))
  +t = F64.min(1.0f64, F64.max(0.0f64, Bool.pick(F64, F64.is_lt(0.0f64, l2), F64.div(F64.add(F64.mul(qx, dx), F64.mul(qy, dy)), l2), 0.0f64)))
  +ex = F64.sub(qx, F64.mul(t, dx))
  +ey = F64.sub(qy, F64.mul(t, dy))
  +band = F64.add(F64.mul(0.0025f64, l2), F64.mul(1.0e-18f64, F64.add(1.0f64, F64.add(F64.mul(V.v2_x(a), V.v2_x(a)), F64.mul(V.v2_y(a), V.v2_y(a))))))
  F64.is_le(F64.add(F64.mul(ex, ex), F64.mul(ey, ey)), band)

def poly_near_zz(ps: List<&2, V.Vec2>, zz: Bool, +prev: V.Vec2, +q: V.Vec2) -> Bool:
  match ps:
    case []: zz
    case +h <> +t:
      match zz:
        case True{}: True{}
        case False{}: poly_near_zz(t, seg_near(prev, h, q), h, q)

def poly_near(ps: List<&2, V.Vec2>, +prev: V.Vec2, +q: V.Vec2) -> Bool:
  poly_near_zz(ps, False{}, prev, q)

def poly_one_near(h: List<&2, V.Vec2>, +q: V.Vec2) -> Bool:
  match h:
    case []: False{}
    case +a <> +r: poly_near(r, a, q)

def polys_near_zz(ls: List<&2, List<&2, V.Vec2>>, zz: Bool, +q: V.Vec2) -> Bool:
  match ls:
    case []: zz
    case +h <> +t:
      match zz:
        case True{}: True{}
        case False{}: polys_near_zz(t, poly_one_near(h, q), q)

def polys_near(ls: List<&2, List<&2, V.Vec2>>, +q: V.Vec2) -> Bool:
  polys_near_zz(ls, False{}, q)

def pip_pq(near: Bool, +b: KB, +fi: Nat, +s: S.SF, +q: V.Vec2, +ps: List<&2, List<&2, V.Vec2>>) -> Bool:
  match near:
    case True{}: pip_pl(b, fi, s, q)
    case False{}: pip(s, ps, q)

def pip_p0(+b: KB, +fi: Nat, +s: S.SF, +q: V.Vec2) -> Bool:
  +ps = face_polys(b, fi)
  pip_pq(polys_near(ps, q), b, fi, s, q, ps)

def pip_go(pl: Bool, +b: KB, +fi: Nat, +s: S.SF, +q: V.Vec2) -> Bool:
  match pl:
    case True{}: pip_p0(b, fi, s, q)
    case False{}: Bool.xor(pip(s, face_polys(b, fi), q), north(b, fi, s))

def pip_face(+b: KB, +fi: Nat, +s: S.SF, +q: V.Vec2) -> Bool:
  pip_go(U64.is_eq(S.sf_kind(s), S.k_plane()), b, fi, s, q)

def nappe_ok(+s: S.SF, +q: V.Vec2) -> Bool:
  Bool.or(Bool.not(U64.is_eq(S.sf_kind(s), S.k_cone())),
    F64.is_le(F64.neg(1.0e-9f64), F64.mul(S.sf_r(s), V.v2_y(q))))

def pt_in_face(+b: KB, +fi: Nat, +p: V.Point) -> Bool:
  +s = face_sf(b, fi)
  +q = uv_raw(s, p)
  Bool.and(nappe_ok(s, q), pip_face(b, fi, s, q))

def tor_bb(+s: S.SF) -> BB:
  +o = S.sf_o(s)
  +a = S.sf_a(s)
  +w = F64.add(S.sf_r(s), S.sf_r2(s))
  +r2 = S.sf_r2(s)
  +hx = F64.add(F64.mul(w, F64.sqrt(F64.max(0.0f64, F64.sub(1.0f64, F64.mul(S.dx(a), S.dx(a)))))), F64.mul(r2, F64.abs(S.dx(a))))
  +hy = F64.add(F64.mul(w, F64.sqrt(F64.max(0.0f64, F64.sub(1.0f64, F64.mul(S.dy(a), S.dy(a)))))), F64.mul(r2, F64.abs(S.dy(a))))
  +hz = F64.add(F64.mul(w, F64.sqrt(F64.max(0.0f64, F64.sub(1.0f64, F64.mul(S.dz(a), S.dz(a)))))), F64.mul(r2, F64.abs(S.dz(a))))
  BB{F64.sub(V.pt_x(o), hx), F64.add(V.pt_x(o), hx), F64.sub(V.pt_y(o), hy), F64.add(V.pt_y(o), hy),
    F64.sub(V.pt_z(o), hz), F64.add(V.pt_z(o), hz)}

def sph_bb(+s: S.SF) -> BB:
  +r = S.sf_r(s)
  +o = S.sf_o(s)
  BB{F64.sub(V.pt_x(o), r), F64.add(V.pt_x(o), r), F64.sub(V.pt_y(o), r), F64.add(V.pt_y(o), r),
    F64.sub(V.pt_z(o), r), F64.add(V.pt_z(o), r)}

def bb_meet(+a: BB, +b: BB) -> BB:
  BB{+ax0, +ax1, +ay0, +ay1, +az0, +az1} = a
  BB{+bx0, +bx1, +by0, +by1, +bz0, +bz1} = b
  BB{F64.max(ax0, bx0), F64.min(ax1, bx1), F64.max(ay0, by0), F64.min(ay1, by1), F64.max(az0, bz0), F64.min(az1, bz1)}

def pts_bb(ps: List<&2, V.Point>, +acc: BB) -> BB:
  match ps:
    case []: acc
    case +h <> +t: pts_bb(t, bb_join(acc, bb_pt(h)))

def cnet_bb(+w: G.BezP) -> BB:
  G.Bp{+p00, +p01, +p02, +p03, +p10, +p11, +p12, +p13, +p20, +p21, +p22, +p23, +p30, +p31, +p32, +p33} = w
  pts_bb([p00, p01, p02, p03, p10, p11, p12, p13, p20, p21, p22, p23, p30, p31, p32, p33], bb_empty())

def sf_xbb(+s: S.SF, +e: BB) -> BB:
  match s:
    case S.SF_bp{gw}: bb_join(e, cnet_bb(S.gbp(gw)))
    case _: e

def face_bb(+b: KB, +fi: Nat) -> BB:
  +s = S.sf_of(face_surf(b, fi))
  +ls = face_ce(b, fi)
  +e0 = lps_bb(ls, b, bb_empty())
  +tip = Bool.and(U64.is_eq(S.sf_kind(s), S.k_cone()), Nat.is_eq(Nat.mod(wraps_go(ls, s, b, 0n), 2n), 1n))
  +e1 = Bool.pick(BB, tip, bb_join(e0, bb_pt(S.sf_o(s))), Bool.pick(BB, S.is_sph(s), bb_join(e0, sph_bb(s)),
    Bool.pick(BB, S.is_tor(s), bb_meet(bb_pad(e0, F64.mul(2.0f64, S.sf_r2(s))), bb_join(e0, tor_bb(s))), e0)))
  +e2 = sf_xbb(s, e1)
  bb_pad(e2, F64.add(F64.add(F64.mul(1.0e-7f64, F64.add(1.0f64, bb_span(e2))), Ty.fa_slv(kb_f(b, fi))), 1.0e-9f64))

def plane_n(+g: G.GVal) -> V.Dir:
  S.sf_a(S.sf_of(g))

def is_plane(+g: G.GVal) -> Bool:
  U64.is_eq(S.sf_kind(S.sf_of(g)), S.k_plane())

def cop_eps() -> F64:
  9.094947017729282e-13f64

def cop_mag(+p: V.Point) -> F64:
  F64.max(F64.abs(V.pt_x(p)), F64.max(F64.abs(V.pt_y(p)), F64.abs(V.pt_z(p))))

def cop_par(+na: V.Dir, +nb: V.Dir) -> Bool:
  F64.is_le(S.dlen(S.cross(na, nb)), cop_eps())

def cop_on(+oa: V.Point, +ob: V.Point, +na: V.Dir) -> Bool:
  F64.is_le(F64.abs(S.dot(S.psub(ob, oa), na)), F64.mul(cop_eps(), F64.add(1.0f64, F64.add(cop_mag(oa), cop_mag(ob)))))

def cop_sf(+sa: S.SF, +sb: S.SF) -> Bool:
  +na = S.dunit(S.sf_a(sa))
  Bool.and(cop_par(na, S.dunit(S.sf_a(sb))), cop_on(S.sf_o(sa), S.sf_o(sb), na))

def cop_go(both: Bool, +ga: G.GVal, +gb: G.GVal) -> Bool:
  match both:
    case False{}: False{}
    case True{}: cop_sf(S.sf_of(ga), S.sf_of(gb))

def coplanar(+ga: G.GVal, +gb: G.GVal) -> Bool:
  cop_go(Bool.and(is_plane(ga), is_plane(gb)), ga, gb)
