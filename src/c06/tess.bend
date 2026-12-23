import Base
import ../c00/types.bend as T
import ../c01/types.bend as V
import ../c02/types.bend as P
import ../c02/ops.bend as P2
import ../c03/types.bend as G
import ../c03/ops.bend as GO
import ../c04/types.bend as Ty
import ../base/par.bend as B
import ../c05/exact.bend as XE
import ../base/ex.bend as E
import ./ear.bend as EA
import ./prof.bend as F
import ./model.bend as M
import ../c10/mesh.bend as M10
import ../k1/sf.bend as KS
import ./iv.bend as IV
import ./build.bend as BD
import ../c09/hx.bend as HX
import ../c09/edge.bend as ED














type QP is Data:
  QP{ id: Nat, x: F64, y: F64 }














type TP is Data:
  TP{ id: Nat, p: V.Point }














type Tri is Data:
  Tri{ a: Nat, b: Nat, c: Nat }














type Ctx is Data:
  Ctx{ vs: B.Tb<&2, V.Point>, es: B.Tb<&2, Ty.Edge>, ces: B.Tb<&2, Ty.Coedge>, lps: B.Tb<&2, Ty.Loop>,
    sb: B.Tb<&2, Nat>, smp: B.Tb<&2, List<&2, V.Point>> }














type LXT is Data:
  LXT{ bl: List<&2, List<&2, Tri>>, tg: List<&2, String> }

type LA is Data:
  LA{ b: Nat, ps: List<&2, V.Point>, ts: List<&2, Tri>, s: List<&2, LXT>, np: Nat }














type MQ is Data:
  MQ{ chord: F64, ang: F64, n: Nat }














type VX is Data:
  VX{ u: F64, v: F64, p: V.Point }














type FW is Data:
  FW{ i: Nat, b: F64, ok: Bool }

type FS is Data:
  FS{ ch: F64, cs: F64, pd: Nat, pg: Nat, pr: Nat, rl: List<&2, FW> }

type TGO is Data:
  TGO{ ts: List<&2, Tri>, ps: List<&2, V.Point>, ok: Bool, st: FS }

type FG is Data:
  FG{ g: TGO, ns: List<&2, Nat>, ks: List<&2, String> }

type ER2 is Data:
  ER2{ k: U64, t: Nat, a: Nat, b: Nat }




























type CM4 is Data:
  CM4{ su: F64, cu: F64, sv: F64, cv: F64 }














type GS is Data:
  GS{ sf: KS.SF, ur: F64, vr: F64, pu: Bool, pv: Bool }
  GS_st{ sf: KS.SF, c: V.Dir, e1: V.Dir, e2: V.Dir }
  GS_eq{ sf: KS.SF, c: V.Dir, e1: V.Dir, e2: V.Dir }














type TL is Data:
  TL{ ch: F64, ca: F64, sd: Bool }


type RF is Type:
  RF{ ts: List<&2, Tri>, vt: Array<VX>, nv: Nat }

def nf(+n: Nat) -> F64:
  U64.to_f64(U64.from_nat(n))

def dm_at(+lo: F64, +hi: F64, +f: F64) -> F64:
  F64.add(lo, F64.mul(F64.sub(hi, lo), f))

def rq_pts(+w: G.RQBez, +j: Nat, +k: Nat, +lo: F64, +hi: F64, +acc: List<&2, V.Point>) -> List<&2, V.Point>:
  match j:
    case 0n: acc
    case 1n+i: rq_pts(w, i, k, lo, hi, G.gres_p(GO.rqb_eval(w, dm_at(lo, hi, F64.div(nf(j), nf(Nat.add(k, 1n)))))) <> acc)

def cc_pts(+w: G.Circle3, +j: Nat, +n: Nat, +lo: F64, +hi: F64, +acc: List<&2, V.Point>) -> List<&2, V.Point>:
  match j:
    case 0n: acc
    case 1n+i: cc_pts(w, i, n, lo, hi, G.gres_p(GO.circ_eval(w, M10.cc_par(lo, hi, F64.div(nf(j), nf(n))))) <> acc)

def bz_pts(+w: G.Bez3, +j: Nat, +k: Nat, +lo: F64, +hi: F64, +acc: List<&2, V.Point>) -> List<&2, V.Point>:
  match j:
    case 0n: acc
    case 1n+i: bz_pts(w, i, k, lo, hi, G.gres_p(GO.bez3_eval(w, dm_at(lo, hi, F64.div(nf(j), nf(Nat.add(k, 1n)))))) <> acc)

def rq_go(+w: G.RQBez, +d: G.Dom, +q: M10.Q, +n: Nat) -> List<&2, V.Point>:
  G.Dom{+lo, +hi} = d
  +s = M10.nat_max(n, M10.segs_edge(G.GV_rq{w}, G.Dom{lo, hi}, q))
  +m = Nat.sub(s, 1n)
  rq_pts(w, m, m, lo, hi, [])

def cc_go2(+w: G.Circle3, +d: G.Dom, +q: M10.Q, +n: Nat) -> List<&2, V.Point>:
  G.Dom{+lo, +hi} = d
  +s0 = M10.nat_max(n, M10.segs_edge(G.GV_cc{w}, d, q))
  +s = Bool.pick(Nat, M10.edge_closed(G.GV_cc{w}, d), M10.even_up(s0), s0)
  cc_pts(w, Nat.sub(s, 1n), s, lo, hi, [])

def pt_eq(+a: V.Point, +b: V.Point) -> Bool:
  V.Pt{+ax, +ay, +az} = a
  V.Pt{+bx, +by, +bz} = b
  Bool.and(F64.is_eq(ax, bx), Bool.and(F64.is_eq(ay, by), F64.is_eq(az, bz)))

def bz_line(+w: G.Bez3) -> Bool:
  G.Bz{+p0, +p1, +p2, +p3} = w
  Bool.and(pt_eq(p0, p1), pt_eq(p2, p3))

def bz_pick(+line: Bool, +w: G.Bez3, +m: Nat, +lo: F64, +hi: F64) -> List<&2, V.Point>:
  match line:
    case True{}: []
    case False{}: bz_pts(w, m, m, lo, hi, [])

def bz_go(+w: G.Bez3, +d: G.Dom, +q: M10.Q, +n: Nat) -> List<&2, V.Point>:
  G.Dom{+lo, +hi} = d
  +s = M10.nat_max(n, M10.segs_edge(G.GV_bz{w}, G.Dom{lo, hi}, q))
  bz_pick(Bool.and(bz_line(w), Nat.is_le(n, 1n)), w, Nat.sub(s, 1n), lo, hi)

def ln_pts(+w: G.Line3, +j: Nat, +n: Nat, +lo: F64, +hi: F64, +acc: List<&2, V.Point>) -> List<&2, V.Point>:
  match j:
    case 0n: acc
    case 1n+i: ln_pts(w, i, n, lo, hi, G.gres_p(GO.line_eval(w, dm_at(lo, hi, F64.div(nf(j), nf(n))))) <> acc)

def ln_go(+w: G.Line3, +d: G.Dom, +n: Nat) -> List<&2, V.Point>:
  G.Dom{+lo, +hi} = d
  ln_pts(w, Nat.sub(M10.nat_max(n, 1n), 1n), M10.nat_max(n, 1n), lo, hi, [])

type SH2 is Data:
  SH2{ p2: F64, p1: F64 }

def sh_p2(+b: SH2) -> F64:
  SH2{+p2, p1} = b
  p2

def sh_p1(+b: SH2) -> F64:
  SH2{p2, +p1} = b
  p1

def sh_d(+w: G.SpiralHelix, +lo: F64, +hi: F64) -> SH2:
  G.Sh{o, u, v, a, +r0, +kr, z0, +kz} = w
  +ra = F64.abs(F64.add(r0, F64.mul(kr, lo)))
  +rb = F64.abs(F64.add(r0, F64.mul(kr, hi)))
  SH2{F64.sqrt(F64.add(F64.mul(4.0f64, F64.mul(kr, kr)), F64.mul(F64.max(ra, rb), F64.max(ra, rb)))),
    F64.sqrt(F64.add(F64.add(F64.mul(kr, kr), F64.mul(F64.min(ra, rb), F64.min(ra, rb))), F64.mul(kz, kz)))}

def sh_segs(+w: G.SpiralHelix, +lo: F64, +hi: F64, +q: M10.Q) -> Nat:
  +b = sh_d(w, lo, hi)
  +sp = F64.abs(F64.sub(hi, lo))
  M10.nat_max(M10.segs_of(F64.mul(sp, F64.sqrt(F64.div(F64.mul(2.0f64, sh_p2(b)), M10.q_chord(q))))),
    M10.segs_of(F64.div(F64.mul(sp, sh_p2(b)), F64.mul(sh_p1(b), M10.q_angle(q)))))

def sh_pts(+w: G.SpiralHelix, +j: Nat, +n: Nat, +lo: F64, +hi: F64, +acc: List<&2, V.Point>) -> List<&2, V.Point>:
  match j:
    case 0n: acc
    case 1n+i: sh_pts(w, i, n, lo, hi, HX.sh_at(w, dm_at(lo, hi, F64.div(nf(j), nf(n)))) <> acc)

def sh_go(+w: G.SpiralHelix, +d: G.Dom, +q: M10.Q, +n: Nat) -> List<&2, V.Point>:
  G.Dom{+lo, +hi} = d
  +s = M10.nat_max(n, sh_segs(w, lo, hi, q))
  sh_pts(w, Nat.sub(s, 1n), s, lo, hi, [])

def cv_pts(+c: G.GVal, +d: G.Dom, +q: M10.Q, +n: Nat) -> List<&2, V.Point>:
  match c:
    case G.GV_rq{+w}: rq_go(w, d, q, n)
    case G.GV_cc{+w}: cc_go2(w, d, q, n)
    case G.GV_bz{+w}: bz_go(w, d, q, n)
    case G.GV_sh{+w}: sh_go(w, d, q, n)
    case G.GV_ln{+w}: ln_go(w, d, n)
    case _: []

def ek_pts(k: Ty.EdgeKind, +q: M10.Q, +n: Nat) -> List<&2, V.Point>:
  match k:
    case Ty.EK_curve{c, d}: cv_pts(c, d, q, n)
    case Ty.EK_degenerate{}: []

def ed_pts(e: Ty.Edge, +q: M10.Q, +n: Nat) -> List<&2, V.Point>:
  Ty.Ed{g, v0, v1, k} = e
  ek_pts(k, q, n)

def bases(ss: List<&2, List<&2, V.Point>>, +b: Nat) -> List<&2, Nat>:
  match ss:
    case []: []
    case +s <> t: b <> bases(t, Nat.add(b, List.length(&2, V.Point, s)))

def vx_pts(vs: List<&2, Ty.Vertex>) -> List<&2, V.Point>:
  match vs:
    case []: []
    case v <> t:
      Ty.Vx{g, p} = v
      p <> vx_pts(t)

def pz() -> V.Point:
  V.Pt{0.0f64, 0.0f64, 0.0f64}

type TBS is Data:
  TBS{ vt: B.Tb<&2, V.Point>, et: B.Tb<&2, Ty.Edge>, ct: B.Tb<&2, Ty.Coedge>, lt: B.Tb<&2, Ty.Loop> }

type TVE is Data:
  TVE{ vt: B.Tb<&2, V.Point>, et: B.Tb<&2, Ty.Edge> }

type TCL is Data:
  TCL{ ct: B.Tb<&2, Ty.Coedge>, lt: B.Tb<&2, Ty.Loop> }

type TSS is Data:
  TSS{ sb: B.Tb<&2, Nat>, smp: B.Tb<&2, List<&2, V.Point>> }

def tb_ve(+b: Ty.Brep) -> TVE:
  v e = B.tb_of(V.Point, vx_pts(Ty.brep_vs(b)), pz()) B.tb_of(Ty.Edge, Ty.brep_es(b), Ty.Ed{0u64, Ty.HV{0n, 0u64}, Ty.HV{0n, 0u64}, Ty.EK_degenerate{}})
  TVE{v, e}

def tb_cl(+b: Ty.Brep) -> TCL:
  c l = B.tb_of(Ty.Coedge, Ty.brep_ces(b), Ty.Ce{0u64, Ty.HE{0n, 0u64}, True{}, G.GV_f{0.0f64}}) B.tb_of(Ty.Loop, Ty.brep_lps(b), Ty.Lp{0u64, [], Ty.LK_outer{}})
  TCL{c, l}

def tbs_go(ve: TVE, cl: TCL) -> TBS:
  TVE{v, e} = ve
  TCL{c, l} = cl
  TBS{v, e, c, l}

def tbs_of(+b: Ty.Brep) -> TBS:
  ve cl = tb_ve(b) tb_cl(b)
  tbs_go(ve, cl)

def tss_of(+ss: List<&2, List<&2, V.Point>>, +nv: Nat) -> TSS:
  a c = B.tb_of(Nat, bases(ss, nv), 0n) B.tb_of(List<&2, V.Point>, ss, [])
  TSS{a, c}

def ctx_go(t: TBS, s: TSS) -> Ctx:
  TBS{vt, et, ct, lt} = t
  TSS{sb, smp} = s
  Ctx{vt, et, ct, lt, sb, smp}

def ctx_t(+b: Ty.Brep, +ss: List<&2, List<&2, V.Point>>, +t: TBS) -> Ctx:
  ctx_go(t, tss_of(ss, List.length(&2, Ty.Vertex, Ty.brep_vs(b))))

def ctx_of(+b: Ty.Brep, +ss: List<&2, List<&2, V.Point>>) -> Ctx:
  ctx_t(b, ss, tbs_of(b))

def cat_pts(ss: List<&2, List<&2, V.Point>>) -> List<&2, V.Point>:
  match ss:
    case []: []
    case s <> t: List.append(&2, V.Point, s, cat_pts(t))

def all_pts(+b: Ty.Brep, +ss: List<&2, List<&2, V.Point>>) -> List<&2, V.Point>:
  List.append(&2, V.Point, vx_pts(Ty.brep_vs(b)), cat_pts(ss))

def ux(+i: Nat) -> U32:
  U32.from_nat(i)

def tps_of(ps: List<&2, V.Point>, +b: Nat) -> List<&2, TP>:
  match ps:
    case []: []
    case p <> t: TP{b, p} <> tps_of(t, Nat.add(b, 1n))

def tp_rev(xs: List<&2, TP>, +acc: List<&2, TP>) -> List<&2, TP>:
  match xs:
    case []: acc
    case x <> t: tp_rev(t, x <> acc)

def hv_i(h: Ty.HVertex) -> Nat:
  Ty.HV{idx, gen} = h
  idx

def he_i(h: Ty.HEdge) -> Nat:
  Ty.HE{idx, gen} = h
  idx

def hc_i(h: Ty.HCoedge) -> Nat:
  Ty.HC{idx, gen} = h
  idx

def hl_i(h: Ty.HLoop) -> Nat:
  Ty.HL{idx, gen} = h
  idx

def ce_pts(+x: Ctx, +h: Ty.HCoedge) -> List<&2, TP>:
  Ctx{+vs, +es, +ces, +lps, +sb, +smp} = x
  +ce = B.tb_get(Ty.Coedge, ces, ux(hc_i(h)))
  +fwd = Ty.ce_fwd(ce)
  +ei = he_i(Ty.ce_edge(ce))
  +e = B.tb_get(Ty.Edge, es, ux(ei))
  +s = tps_of(B.tb_get(List<&2, V.Point>, smp, ux(ei)), B.tb_get(Nat, sb, ux(ei)))
  +st = Bool.pick(Ty.HVertex, fwd, Ty.ed_v0(e), Ty.ed_v1(e))
  TP{hv_i(st), B.tb_get(V.Point, vs, ux(hv_i(st)))} <> Bool.pick(List<&2, TP>, fwd, s, tp_rev(s, []))

def ring_go(hs: List<&2, Ty.HCoedge>, +x: Ctx) -> List<&2, TP>:
  match hs:
    case []: []
    case h <> t: List.append(&2, TP, ce_pts(x, h), ring_go(t, x))

def ring(+x: Ctx, +h: Ty.HLoop) -> List<&2, TP>:
  Ctx{vs, es, ces, +lps, sb, smp} = x
  ring_go(Ty.lp_ces(B.tb_get(Ty.Loop, lps, ux(hl_i(h)))), x)

def rings(hs: List<&2, Ty.HLoop>, +x: Ctx) -> List<&2, List<&2, TP>>:
  match hs:
    case []: []
    case h <> t: ring(x, h) <> rings(t, x)

def qx(q: QP) -> F64:
  QP{id, x, y} = q
  x

def qy(q: QP) -> F64:
  QP{id, x, y} = q
  y

def tp_id(+t: TP) -> Nat:
  TP{+id, p} = t
  id

def tp_p(+t: TP) -> V.Point:
  TP{id, +p} = t
  p

def nw_add(+n: V.Point, +a: V.Point, +b: V.Point) -> V.Point:
  V.Pt{F64.add(V.pt_x(n), F64.mul(F64.sub(V.pt_y(a), V.pt_y(b)), F64.add(V.pt_z(a), V.pt_z(b)))),
    F64.add(V.pt_y(n), F64.mul(F64.sub(V.pt_z(a), V.pt_z(b)), F64.add(V.pt_x(a), V.pt_x(b)))),
    F64.add(V.pt_z(n), F64.mul(F64.sub(V.pt_x(a), V.pt_x(b)), F64.add(V.pt_y(a), V.pt_y(b))))}

def nw_go(xs: List<&2, TP>, +first: V.Point, +prev: V.Point, +n: V.Point) -> V.Point:
  match xs:
    case []: nw_add(n, prev, first)
    case +x <> t: nw_go(t, first, tp_p(x), nw_add(n, prev, tp_p(x)))

def newell(r: List<&2, TP>) -> V.Point:
  match r:
    case []: pz()
    case +x <> t: nw_go(t, tp_p(x), tp_p(x), pz())

def ax_of(+n: V.Point) -> U64:
  +ax = F64.abs(V.pt_x(n))
  +ay = F64.abs(V.pt_y(n))
  +az = F64.abs(V.pt_z(n))
  Bool.pick(U64, Bool.and(F64.is_le(ay, ax), F64.is_le(az, ax)), 0u64, Bool.pick(U64, F64.is_le(az, ay), 1u64, 2u64))

def proj(+t: TP, +ax: U64) -> QP:
  match ax:
    case 0u64: QP{tp_id(t), V.pt_y(tp_p(t)), V.pt_z(tp_p(t))}
    case 1u64: QP{tp_id(t), V.pt_z(tp_p(t)), V.pt_x(tp_p(t))}
    case _: QP{tp_id(t), V.pt_x(tp_p(t)), V.pt_y(tp_p(t))}

def projs(xs: List<&2, TP>, +ax: U64) -> List<&2, QP>:
  match xs:
    case []: []
    case x <> t: proj(x, ax) <> projs(t, ax)

def q_area_go(xs: List<&2, QP>, +first: QP, +prev: QP, +acc: E.Ex) -> E.Ex:
  match xs:
    case []: E.ex_add(acc, F.cr_ex(qx(prev), qy(prev), qx(first), qy(first)))
    case +x <> t: q_area_go(t, first, x, E.ex_add(acc, F.cr_ex(qx(prev), qy(prev), qx(x), qy(x))))

def q_ccw(r: List<&2, QP>) -> Bool:
  match r:
    case []: True{}
    case +x <> t: F.sgn_pos(E.ex_sign(q_area_go(t, x, x, E.ex_zero())))

def q_rev(xs: List<&2, QP>, +acc: List<&2, QP>) -> List<&2, QP>:
  match xs:
    case []: acc
    case x <> t: q_rev(t, x <> acc)

def tri_flip(xs: List<&2, Tri>) -> List<&2, Tri>:
  match xs:
    case []: []
    case x <> t:
      Tri{a, b, c} = x
      Tri{a, c, b} <> tri_flip(t)

def qrevs(hs: List<&2, List<&2, QP>>) -> List<&2, List<&2, QP>>:
  match hs:
    case []: []
    case h <> t: q_rev(h, []) <> qrevs(t)

def to_ea(xs: List<&2, QP>) -> List<&2, EA.QP>:
  match xs:
    case []: []
    case q <> t:
      QP{id, x, y} = q
      EA.QP{id, x, y} <> to_ea(t)

def to_eas(hs: List<&2, List<&2, QP>>) -> List<&2, List<&2, EA.QP>>:
  match hs:
    case []: []
    case h <> t: to_ea(h) <> to_eas(t)

def of_ea(ts: List<&2, EA.Tri>) -> List<&2, Tri>:
  match ts:
    case []: []
    case x <> t:
      EA.Tri{a, b, c} = x
      Tri{a, b, c} <> of_ea(t)

def tri_poly(+o: List<&2, QP>, +hs: List<&2, List<&2, QP>>) -> List<&2, Tri>:
  of_ea(EA.tri_poly(to_ea(o), to_eas(hs)))

def clip_rings(+o: List<&2, QP>, +hs: List<&2, List<&2, QP>>) -> List<&2, Tri>:
  +ccw = q_ccw(o)
  +fo = Bool.pick(List<&2, QP>, ccw, o, q_rev(o, []))
  +fh = Bool.pick(List<&2, List<&2, QP>>, ccw, hs, qrevs(hs))
  +ts = tri_poly(fo, fh)
  Bool.pick(List<&2, Tri>, ccw, ts, tri_flip(ts))

def projs_all(rs: List<&2, List<&2, TP>>, +ax: U64) -> List<&2, List<&2, QP>>:
  match rs:
    case []: []
    case r <> t: projs(r, ax) <> projs_all(t, ax)

def r_hd(rs: List<&2, List<&2, TP>>) -> List<&2, TP>:
  match rs:
    case []: []
    case r <> t: r

def r_tl(rs: List<&2, List<&2, TP>>) -> List<&2, List<&2, TP>>:
  match rs:
    case []: []
    case r <> t: t

def ql_hd(rs: List<&2, List<&2, QP>>) -> List<&2, QP>:
  match rs:
    case []: []
    case r <> t: r

def ql_tl(rs: List<&2, List<&2, QP>>) -> List<&2, List<&2, QP>>:
  match rs:
    case []: []
    case r <> t: t

def planar_tris(+rs: List<&2, List<&2, TP>>) -> List<&2, Tri>:
  +qs = projs_all(rs, ax_of(newell(r_hd(rs))))
  clip_rings(ql_hd(qs), ql_tl(qs))

def bp_n() -> Nat:
  8n

def bp_dsub(+a: V.Point, +b: V.Point) -> V.Dir:
  V.Dr{F64.sub(V.pt_x(a), V.pt_x(b)), F64.sub(V.pt_y(a), V.pt_y(b)), F64.sub(V.pt_z(a), V.pt_z(b))}

def bp_cros(+a: V.Dir, +b: V.Dir) -> V.Dir:
  V.Dr{F64.sub(F64.mul(V.dr_y(a), V.dr_z(b)), F64.mul(V.dr_z(a), V.dr_y(b))),
    F64.sub(F64.mul(V.dr_z(a), V.dr_x(b)), F64.mul(V.dr_x(a), V.dr_z(b))),
    F64.sub(F64.mul(V.dr_x(a), V.dr_y(b)), F64.mul(V.dr_y(a), V.dr_x(b)))}

def bp_nr2(+d: V.Dir) -> F64:
  F64.add(F64.add(F64.mul(V.dr_x(d), V.dr_x(d)), F64.mul(V.dr_y(d), V.dr_y(d))),
    F64.mul(V.dr_z(d), V.dr_z(d)))

def bp_dot(+a: V.Dir, +b: V.Dir) -> F64:
  F64.add(F64.add(F64.mul(V.dr_x(a), V.dr_x(b)), F64.mul(V.dr_y(a), V.dr_y(b))),
    F64.mul(V.dr_z(a), V.dr_z(b)))

def bp_dev(+p: V.Point, +o: V.Point, +n: V.Dir, +tol: F64) -> Bool:
  F64.is_le(F64.abs(bp_dot(bp_dsub(p, o), n)), tol)

def bp_flat(+w: G.BezP, +o: V.Point, +n: V.Dir, +tol: F64) -> Bool:
  G.Bp{+p00, +p01, +p02, +p03, +p10, +p11, +p12, +p13, +p20, +p21, +p22, +p23, +p30,
    +p31, +p32, +p33} = w
  Bool.and(bp_dev(p00, o, n, tol),
    Bool.and(bp_dev(p01, o, n, tol),
      Bool.and(bp_dev(p02, o, n, tol),
        Bool.and(bp_dev(p03, o, n, tol),
          Bool.and(bp_dev(p10, o, n, tol),
            Bool.and(bp_dev(p11, o, n, tol),
              Bool.and(bp_dev(p12, o, n, tol),
                Bool.and(bp_dev(p13, o, n, tol),
                  Bool.and(bp_dev(p20, o, n, tol),
                    Bool.and(bp_dev(p21, o, n, tol),
                      Bool.and(bp_dev(p22, o, n, tol),
                        Bool.and(bp_dev(p23, o, n, tol),
                          Bool.and(bp_dev(p30, o, n, tol),
                            Bool.and(bp_dev(p31, o, n, tol),
                              Bool.and(bp_dev(p32, o, n, tol), bp_dev(p33, o, n, tol))))))))))))))))

def bp_planar(+w: G.BezP) -> Bool:
  G.Bp{+p00, +p01, +p02, +p03, +p10, +p11, +p12, +p13, +p20, +p21, +p22, +p23, +p30,
    +p31, +p32, +p33} = w
  +e1 = bp_dsub(p03, p00)
  +e2 = bp_dsub(p30, p00)
  +n = bp_cros(e1, e2)
  +nl = F64.sqrt(bp_nr2(n))
  +ex = F64.max(F64.sqrt(bp_nr2(e1)), F64.sqrt(bp_nr2(e2)))
  Bool.pick(Bool, F64.is_eq(nl, 0.0f64), False{},
    bp_flat(G.Bp{p00, p01, p02, p03, p10, p11, p12, p13, p20, p21, p22, p23, p30, p31, p32, p33},
      p00, n, F64.mul(1.0e-9f64, F64.mul(nl, ex))))

def bp_curved(+s: G.GVal) -> Bool:
  match s:
    case G.GV_bp{+w}: Bool.not(bp_planar(w))
    case _: False{}

def bp_ev(+b: G.BezP, +u: F64, +v: F64) -> V.Point:
  G.gres_p(GO.bezp_eval(b, u, v))

def bp_cell(+i: Nat, +j: Nat, +base: Nat, +w: Nat) -> List<&2, Tri>:
  +a = Nat.add(base, Nat.add(Nat.mul(j, w), i))
  +b = Nat.add(a, 1n)
  +c = Nat.add(a, w)
  +d = Nat.add(c, 1n)
  [Tri{a, b, d}, Tri{a, d, c}]

def bp_trow_go(+k: Nat, +j: Nat, +base: Nat, +w: Nat, +n: Nat) -> List<&2, Tri>:
  match k:
    case 0n: []
    case 1n+t: List.append(&2, Tri, bp_cell(Nat.sub(n, k), j, base, w), bp_trow_go(t, j, base, w, n))

def bp_tgrid_go(+k: Nat, +base: Nat, +w: Nat, +n: Nat) -> List<&2, Tri>:
  match k:
    case 0n: []
    case 1n+t: List.append(&2, Tri, bp_trow_go(n, Nat.sub(n, k), base, w, n),
      bp_tgrid_go(t, base, w, n))

def bp_tris(+base: Nat) -> List<&2, Tri>:
  +n = bp_n()
  bp_tgrid_go(n, base, Nat.add(n, 1n), n)

def bp_used() -> Nat:
  +w = Nat.add(bp_n(), 1n)
  Nat.mul(w, w)

def bp_est() -> Nat:
  Nat.mul(2n, Nat.mul(bp_n(), bp_n()))

def bp_solo(ls: List<&2, Ty.HLoop>) -> Bool:
  Nat.is_eq(List.length(&2, Ty.HLoop, ls), 1n)

type BpT is Data:
  BpE{}
  BpL{ b: G.BezP }
  BpN{ a: BpT, b: BpT }

def bp_row_pts(rem: Nat, +i: U32, +n: U32, +b: G.BezP, +v: F64, +acc: List<&2, V.Point>) -> List<&2, V.Point>:
  match rem:
    case 0n: bp_ev(b, 0.0f64, v) <> acc
    case 1n+j:
      bp_row_pts(j, U32.sub(i, 1), n, b, v,
        bp_ev(b, F64.div(U64.to_f64(U64{i, 0}), U64.to_f64(U64{n, 0})), v) <> acc)

def bp_row_one(ok: Bool, +lo: U32, +n: Nat, +nu: U32, +b: G.BezP) -> List<&2, V.Point>:
  match ok:
    case False{}: []
    case True{}: bp_row_pts(n, nu, nu, b, F64.div(U64.to_f64(U64{lo, 0}), U64.to_f64(U64{nu, 0})), [])

def bp_rows_par(d: Nat, +lo: U32, +hi: U32, +n: Nat, +nu: U32, +b: G.BezP) -> List<&2, V.Point>:
  match d:
    case 0n: bp_row_one(U32.is_lt(lo, hi), lo, n, nu, b)
    case 1n+(+p):
      +mid = U32.add(lo, U32.div(U32.sub(hi, lo), 2))
      a c = bp_rows_par(p, lo, mid, n, nu, b) bp_rows_par(p, mid, hi, n, nu, b)
      List.append(&2, V.Point, a, c)

def bp_batch_go(t: BpT, +n: Nat, +nu: U32) -> List<&2, V.Point>:
  match t:
    case BpE{}: []
    case BpL{+b}: bp_rows_par(4n, 0, U32.add(nu, 1), n, nu, b)
    case BpN{a, b}:
      pa pb = bp_batch_go(a, n, nu) bp_batch_go(b, n, nu)
      List.append(&2, V.Point, pa, pb)

def bp_batch_gpu(t: BpT, +n: Nat) -> List<&2, V.Point>:
  bp_batch_go(t, n, U32.from_nat(n))

def bp_pair(xs: List<&2, BpT>) -> List<&2, BpT>:
  match xs:
    case []: []
    case a <> t:
      match t:
        case []: [a]
        case b <> r: BpN{a, b} <> bp_pair(r)

def bp_fold_t(f: Nat, xs: List<&2, BpT>) -> BpT:
  match f:
    case 0n: BpE{}
    case 1n+p:
      match xs:
        case []: BpE{}
        case a <> t:
          match t:
            case []: a
            case b <> r: bp_fold_t(p, BpN{a, b} <> bp_pair(r))

def bp_collect_pl(pl: Bool, +w: G.BezP, rest: List<&2, BpT>) -> List<&2, BpT>:
  match pl:
    case True{}: rest
    case False{}: BpL{w} <> rest

def bp_collect_solo(solo: Bool, +s: G.GVal, rest: List<&2, BpT>) -> List<&2, BpT>:
  match solo:
    case False{}: rest
    case True{}:
      match s:
        case G.GV_bp{+w}: bp_collect_pl(bp_planar(w), w, rest)
        case _: rest

def bp_collect(fs: List<&2, Ty.Face>) -> List<&2, BpT>:
  match fs:
    case []: []
    case f <> t:
      Ty.Fa{g, +s, ls, +same, slv, sla} = f
      bp_collect_solo(bp_solo(ls), s, bp_collect(t))

def bp_ps_run(ts: List<&2, BpT>) -> List<&2, V.Point>:
  match ts:
    case []: []
    case a <> t: bp_batch_gpu!(bp_fold_t(32n, a <> t), bp_n())

def bp_ps_of(fs: List<&2, Ty.Face>) -> List<&2, V.Point>:
  bp_ps_run(bp_collect(fs))

def tp_ids(r: List<&2, TP>) -> List<&2, Nat>:
  match r:
    case []: []
    case +h <> t: tp_id(h) <> tp_ids(t)

def n_rot(xs: List<&2, Nat>) -> List<&2, Nat>:
  match xs:
    case []: []
    case x <> t: List.append(&2, Nat, t, [x])

def n_rev(xs: List<&2, Nat>, +acc: List<&2, Nat>) -> List<&2, Nat>:
  match xs:
    case []: acc
    case x <> t: n_rev(t, x <> acc)

def n_last(xs: List<&2, Nat>, +d: Nat) -> Nat:
  match xs:
    case []: d
    case x <> t: n_last(t, x)

def n_init(xs: List<&2, Nat>) -> List<&2, Nat>:
  match xs:
    case []: []
    case x <> t:
      match t:
        case []: []
        case y <> u: x <> n_init(y <> u)

def n_rotr(+xs: List<&2, Nat>) -> List<&2, Nat>:
  Bool.pick(List<&2, Nat>, Nat.is_eq(List.length(&2, Nat, xs), 0n), [], n_last(xs, 0n) <> n_init(xs))

def n_take(xs: List<&2, Nat>, +k: Nat) -> List<&2, Nat>:
  match xs:
    case []: []
    case x <> t:
      match k:
        case 0n: []
        case 1n+j: x <> n_take(t, j)

def n_drop(xs: List<&2, Nat>, +k: Nat) -> List<&2, Nat>:
  match xs:
    case []: []
    case x <> +t:
      match k:
        case 0n: x <> t
        case 1n+j: n_drop(t, j)

def n_hd(xs: List<&2, Nat>) -> Nat:
  match xs:
    case []: 0n
    case x <> t: x

def strip_open(as: List<&2, Nat>, +bs: List<&2, Nat>) -> List<&2, Tri>:
  match as:
    case []: []
    case +a <> at:
      match at:
        case []: []
        case +a2 <> au:
          +b = n_hd(bs)
          +b2 = n_hd(n_drop(bs, 1n))
          Tri{a, a2, b2} <> Tri{a, b2, b} <> strip_open(a2 <> au, n_drop(bs, 1n))

def same_xy(+p: V.Point, +q: V.Point) -> Bool:
  Bool.and(F64.is_eq(V.pt_x(p), V.pt_x(q)), F64.is_eq(V.pt_y(p), V.pt_y(q)))

def tp_nth(xs: List<&2, TP>, +i: Nat) -> TP:
  match xs:
    case []: TP{0n, pz()}
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: tp_nth(t, j)

def cyl1_tris(+r: List<&2, TP>) -> List<&2, Tri>:
  +ids0 = tp_ids(r)
  +vfirst = same_xy(tp_p(tp_nth(r, 0n)), tp_p(tp_nth(r, 1n)))
  +ids = Bool.pick(List<&2, Nat>, vfirst, n_rot(ids0), ids0)
  +k = Nat.div(List.length(&2, Nat, ids), 2n)
  strip_open(n_take(ids, k), n_rev(n_drop(ids, k), []))

def strip_go(bs: List<&2, Nat>, ts: List<&2, Nat>, +b0: Nat, +t0: Nat) -> List<&2, Tri>:
  match bs:
    case []: []
    case +b <> +bt:
      match ts:
        case []: []
        case +t <> +tt:
          +bn = Bool.pick(Nat, Nat.is_eq(List.length(&2, Nat, bt), 0n), b0, n_hd(bt))
          +tn = Bool.pick(Nat, Nat.is_eq(List.length(&2, Nat, tt), 0n), t0, n_hd(tt))
          Tri{b, bn, tn} <> Tri{b, tn, t} <> strip_go(bt, tt, b0, t0)

def band_tris(+rs: List<&2, List<&2, TP>>) -> List<&2, Tri>:
  +b = tp_ids(r_hd(rs))
  +t = n_rotr(n_rev(tp_ids(r_hd(r_tl(rs))), []))
  strip_go(b, t, n_hd(b), n_hd(t))

def cyl_c(s: G.GVal) -> V.Point:
  match s:
    case G.GV_cy{w}:
      G.Cy{o, a, r} = w
      o
    case _: pz()

def tri_n(+ps: B.Tb<&2, V.Point>, t: Tri) -> V.Point:
  Tri{+a, +b, +c} = t
  +pa = B.tb_get(V.Point, ps, ux(a))
  +pb = B.tb_get(V.Point, ps, ux(b))
  +pc = B.tb_get(V.Point, ps, ux(c))
  nw_add(nw_add(nw_add(pz(), pa, pb), pb, pc), pc, pa)

def tri_c(+ps: B.Tb<&2, V.Point>, t: Tri) -> V.Point:
  Tri{+a, +b, +c} = t
  +pa = B.tb_get(V.Point, ps, ux(a))
  +pb = B.tb_get(V.Point, ps, ux(b))
  +pc = B.tb_get(V.Point, ps, ux(c))
  V.Pt{F64.add(F64.add(V.pt_x(pa), V.pt_x(pb)), V.pt_x(pc)), F64.add(F64.add(V.pt_y(pa), V.pt_y(pb)), V.pt_y(pc)), 0.0f64}

def dot3(+a: V.Point, +b: V.Point) -> F64:
  F64.add(F64.add(F64.mul(V.pt_x(a), V.pt_x(b)), F64.mul(V.pt_y(a), V.pt_y(b))), F64.mul(V.pt_z(a), V.pt_z(b)))

def out_n(+k: U64, +same: Bool, +n: V.Point, +c: V.Point, +ctr: V.Point) -> V.Point:
  +sg = Bool.pick(F64, same, 1.0f64, F64.neg(1.0f64))
  Bool.pick(V.Point, U64.is_eq(k, 1u64),
    V.Pt{F64.mul(sg, F64.sub(V.pt_x(ctr), F64.mul(3.0f64, V.pt_x(c)))), F64.mul(sg, F64.sub(V.pt_y(ctr), F64.mul(3.0f64, V.pt_y(c)))), 0.0f64}, n)

def tri_one_flip(t: Tri) -> Tri:
  Tri{a, b, c} = t
  Tri{a, c, b}

def fix_go(ts: List<&2, Tri>, +ps: B.Tb<&2, V.Point>, +k: U64, +same: Bool, +n: V.Point, +c: V.Point) -> List<&2, Tri>:
  match ts:
    case []: []
    case +t <> r:
      +d = dot3(tri_n(ps, t), out_n(k, same, n, c, tri_c(ps, t)))
      Bool.pick(Tri, F64.is_lt(d, 0.0f64), tri_one_flip(t), t) <> fix_go(r, ps, k, same, n, c)

def surf_k(s: G.GVal) -> U64:
  match s:
    case G.GV_cy{w}: 1u64
    case G.GV_bp{w}: 2u64
    case _: 0u64

def face_go(+k: U64, +rs: List<&2, List<&2, TP>>, +c: V.Point) -> List<&2, Tri>:
  match k:
    case 1u64:
      Bool.pick(List<&2, Tri>, Nat.is_eq(List.length(&2, List<&2, TP>, rs), 2n), band_tris(rs),
        cyl1_tris(r_hd(rs)))
    case _: planar_tris(rs)

def face_bp_used(f: Ty.Face) -> Nat:
  Ty.Fa{g, +s, ls, +same, slv, sla} = f
  Bool.pick(Nat, Bool.and(Bool.and(U64.is_eq(surf_k(s), 2u64), bp_solo(ls)), bp_curved(s)), bp_used(), 0n)

def face_tris(f: Ty.Face, +x: Ctx, +ps: B.Tb<&2, V.Point>, +base: Nat) -> List<&2, Tri>:
  Ty.Fa{g, +s, +ls, +same, slv, sla} = f
  +rs = rings(ls, x)
  +c = cyl_c(s)
  +k = surf_k(s)
  +isbp = Bool.and(Bool.and(U64.is_eq(k, 2u64), bp_solo(ls)), bp_curved(s))
  fix_go(Bool.pick(List<&2, Tri>, isbp, bp_tris(base), face_go(k, rs, c)), ps, k, same,
    newell(r_hd(rs)), c)

def rings_n(rs: List<&2, List<&2, TP>>) -> Nat:
  match rs:
    case []: 0n
    case r <> t: Nat.add(List.length(&2, TP, r), rings_n(t))

def rings_h(rs: List<&2, List<&2, TP>>) -> Nat:
  match rs:
    case []: 0n
    case r <> t: Nat.add(1n, rings_h(t))

def est_face(f: Ty.Face, +x: Ctx) -> Nat:
  Ty.Fa{g, +s, ls, +same, slv, sla} = f
  +rs = rings(ls, x)
  +n = rings_n(rs)
  +h = rings_h(rs)
  +k = surf_k(s)
  Bool.pick(Nat, U64.is_eq(k, 1u64), M10.tri_est_strip(n),
    Bool.pick(Nat, Bool.and(Bool.and(U64.is_eq(k, 2u64), Nat.is_eq(h, 1n)), bp_curved(s)), bp_est(),
      M10.tri_est_add(n, Nat.mul(2n, h))))

def mq_chord(+m: MQ) -> F64:
  MQ{chord, ang, n} = m
  chord

def mq_ang(+m: MQ) -> F64:
  MQ{chord, ang, n} = m
  ang

def mq_n(+m: MQ) -> Nat:
  MQ{chord, ang, n} = m
  n

def pt_mid(+a: V.Point, +b: V.Point) -> V.Point:
  V.Pt{F64.mul(0.5f64, F64.add(V.pt_x(a), V.pt_x(b))), F64.mul(0.5f64, F64.add(V.pt_y(a), V.pt_y(b))),
    F64.mul(0.5f64, F64.add(V.pt_z(a), V.pt_z(b)))}

def ev_at(+c: G.GVal, +t: F64) -> V.Point:
  match c:
    case G.GV_rq{+w}: G.gres_p(GO.rqb_eval(w, t))
    case G.GV_cc{+w}: G.gres_p(GO.circ_eval(w, t))
    case G.GV_bz{+w}: G.gres_p(GO.bez3_eval(w, t))
    case G.GV_sh{+w}: HX.sh_at(w, t)
    case _: pz()

def nt_at(+c: G.GVal, +t: F64) -> V.Point:
  match c:
    case G.GV_ln{+w}: G.gres_p(GO.line_eval(w, t))
    case _: ev_at(c, t)

def nt_go(n: Nat, +c: G.GVal, +lo: F64, +hi: F64, +k: Nat, +j: Nat) -> List<&2, V.Point>:
  match n:
    case 0n: []
    case 1n+m: nt_at(c, dm_at(lo, hi, F64.div(nf(j), nf(k)))) <> nt_go(m, c, lo, hi, k, Nat.add(j, 1n))

def nt_nrm(+w: G.BezP, +p: V.Point) -> V.Point:
  +q = KS.bp_uv(w, p)
  +u = F64.add(V.v2_x(q), F64.mul(1.0e-3f64, F64.sub(0.5f64, V.v2_x(q))))
  +v = F64.add(V.v2_y(q), F64.mul(1.0e-3f64, F64.sub(0.5f64, V.v2_y(q))))
  +n = KS.bp_nrm(w, u, v)
  V.Pt{V.dr_x(n), V.dr_y(n), V.dr_z(n)}

def nt_sum(ps: List<&2, V.Point>, +w: G.BezP, +prev: V.Point, +acc: F64) -> F64:
  match ps:
    case []: acc
    case +p <> t:
      +n = nt_nrm(w, p)
      nt_sum(t, w, n, F64.add(acc, M10.turn(prev, n)))

def nt_turn(ps: List<&2, V.Point>, +w: G.BezP) -> F64:
  match ps:
    case []: 0.0f64
    case +p <> t: nt_sum(t, w, nt_nrm(w, p), 0.0f64)

def nt_k(k: Ty.EdgeKind, +w: G.BezP, +q: M10.Q) -> Nat:
  match k:
    case Ty.EK_degenerate{}: 0n
    case Ty.EK_curve{+c, +d}:
      G.Dom{+lo, +hi} = d
      M10.segs_ang(nt_turn(nt_go(7n, c, lo, hi, 6n, 0n), w), M10.q_angle(q))

def nt_ed(e: Ty.Edge, +w: G.BezP, +q: M10.Q) -> Nat:
  Ty.Ed{g, v0, v1, +k} = e
  nt_k(k, w, q)

type NJ is Data:
  NJ{ w: G.BezP, ei: Nat }

type NC is Data:
  NC{ es: B.Tb<&2, Ty.Edge>, q: M10.Q }

type NE is Data:
  NE{ ei: Nat, n: Nat }

def nj_ces(cs: List<&2, Ty.HCoedge>, +w: G.BezP, +ces: B.Tb<&2, Ty.Coedge>, +acc: List<&2, NJ>) -> List<&2, NJ>:
  match cs:
    case []: acc
    case +h <> t: nj_ces(t, w, ces, NJ{w, he_i(Ty.ce_edge(B.tb_get(Ty.Coedge, ces, ux(hc_i(h)))))} <> acc)

def nj_lps(ls: List<&2, Ty.HLoop>, +w: G.BezP, +lps: B.Tb<&2, Ty.Loop>, +ces: B.Tb<&2, Ty.Coedge>, +acc: List<&2, NJ>) -> List<&2, NJ>:
  match ls:
    case []: acc
    case +h <> t: nj_lps(t, w, lps, ces, nj_ces(Ty.lp_ces(B.tb_get(Ty.Loop, lps, ux(hl_i(h)))), w, ces, acc))

def nj_fa(s: G.GVal, +ls: List<&2, Ty.HLoop>, +lps: B.Tb<&2, Ty.Loop>, +ces: B.Tb<&2, Ty.Coedge>, +acc: List<&2, NJ>) -> List<&2, NJ>:
  match s:
    case G.GV_bp{+w}: nj_lps(ls, w, lps, ces, acc)
    case _: acc

def nj_fas(fs: List<&2, Ty.Face>, +lps: B.Tb<&2, Ty.Loop>, +ces: B.Tb<&2, Ty.Coedge>, +acc: List<&2, NJ>) -> List<&2, NJ>:
  match fs:
    case []: acc
    case f <> t:
      Ty.Fa{g, +s, +ls, same, slv, sla} = f
      nj_fas(t, lps, ces, nj_fa(s, ls, lps, ces, acc))

def nt_job(c: NC, j: NJ) -> NE:
  NC{+es, +q} = c
  NJ{+w, +ei} = j
  NE{ei, nt_ed(B.tb_get(Ty.Edge, es, ux(ei)), w, q)}

def nt_put(xs: List<&2, NE>, +tb: B.Tb<&2, Nat>) -> B.Tb<&2, Nat>:
  match xs:
    case []: tb
    case +x <> t:
      NE{+ei, +n} = x
      nt_put(t, B.tb_set(Nat, tb, ux(ei), M10.nat_max(n, B.tb_get(Nat, tb, ux(ei)))))

def nt_fas(fs: List<&2, Ty.Face>, +lps: B.Tb<&2, Ty.Loop>, +ces: B.Tb<&2, Ty.Coedge>, +es: B.Tb<&2, Ty.Edge>, +q: M10.Q, +tb: B.Tb<&2, Nat>) -> B.Tb<&2, Nat>:
  nt_put(B.pmap_g(~NJ, ~NC, ~NE, ~nt_job, 1, NC{es, q}, nj_fas(fs, lps, ces, [])), tb)

def nt_zero(n: Nat) -> List<&2, Nat>:
  match n:
    case 0n: []
    case 1n+m: 0n <> nt_zero(m)

type EQS is Data:
  EQS{ q: M10.Q, tb: B.Tb<&2, Nat> }

type EI is Data:
  EI{ e: Ty.Edge, i: Nat }

def eis(es: List<&2, Ty.Edge>, +i: Nat) -> List<&2, EI>:
  match es:
    case []: []
    case +e <> t: EI{e, i} <> eis(t, Nat.add(i, 1n))

def ei_pts(c: EQS, x: EI) -> List<&2, V.Point>:
  EQS{+q, +tb} = c
  EI{e, +i} = x
  ed_pts(e, q, B.tb_get(Nat, tb, U32.from_nat(i)))

def smps_t(+br: Ty.Brep, +q: M10.Q, +t: TBS) -> List<&2, List<&2, V.Point>>:
  TBS{vt, +et, +ct, +lt} = t
  +es = Ty.brep_es(br)
  +tb = nt_fas(Ty.brep_fas(br), lt, ct, et, q, B.tb_of(Nat, nt_zero(List.length(&2, Ty.Edge, es)), 0n))
  B.pmap_g(~EI, ~EQS, ~List<&2, V.Point>, ~ei_pts, 1, EQS{q, tb}, eis(es, 0n))

def smps_b(+br: Ty.Brep, +q: M10.Q) -> List<&2, List<&2, V.Point>>:
  smps_t(br, q, tbs_of(br))

def seg_tm(c: G.GVal, +lo: F64, +hi: F64, +f: F64) -> F64:
  match c:
    case G.GV_cc{w}: M10.cc_par(lo, hi, f)
    case _: F64.add(lo, F64.mul(F64.sub(hi, lo), f))

def segs_walk(+c: G.GVal, ps: List<&2, V.Point>, +a: V.Point, +lo: F64, +hi: F64, +s: Nat, +i: Nat, +acc: F64) -> F64:
  match ps:
    case []: acc
    case +b <> +t:
      segs_walk(c, t, b, lo, hi, s, Nat.add(i, 1n), F64.max(acc, M10.pt_dist(ev_at(c, seg_tm(c, lo, hi, F64.div(F64.add(nf(i), 0.5f64), nf(s)))), pt_mid(a, b))))

def segs_go(+c: G.GVal, ps: List<&2, V.Point>, +lo: F64, +hi: F64, +s: Nat, +acc: F64) -> F64:
  match ps:
    case []: acc
    case +a <> +t: segs_walk(c, t, a, lo, hi, s, 0n, acc)

def edge_ang_step(+c: G.GVal, +d: G.Dom, +s: Nat) -> F64:
  match c:
    case G.GV_cc{w}: F64.div(M10.cc_span(d), nf(s))
    case _: 0.0f64

def meas_cc(+w: G.Circle3, +d: G.Dom, +ps: List<&2, V.Point>, +s: Nat) -> MQ:
  G.Dom{+lo, +hi} = d
  MQ{segs_go(G.GV_cc{w}, ps, lo, hi, s, 0.0f64), edge_ang_step(G.GV_cc{w}, d, s), s}

def meas_bz_go(+line: Bool, +w: G.Bez3, +ps: List<&2, V.Point>, +s: Nat, +lo: F64, +hi: F64) -> MQ:
  match line:
    case True{}: MQ{0.0f64, 0.0f64, 1n}
    case False{}: MQ{segs_go(G.GV_bz{w}, ps, lo, hi, s, 0.0f64), 0.0f64, s}

def meas_bz(+w: G.Bez3, +ps: List<&2, V.Point>, +s: Nat, +lo: F64, +hi: F64) -> MQ:
  meas_bz_go(bz_line(w), w, ps, s, lo, hi)

def meas_rq(+w: G.RQBez, +d: G.Dom, +ps: List<&2, V.Point>, +s: Nat) -> MQ:
  G.Dom{+lo, +hi} = d
  MQ{segs_go(G.GV_rq{w}, ps, lo, hi, s, 0.0f64), F64.div(F64.mul(M10.rq_turn(w), F64.abs(F64.sub(hi, lo))), nf(s)), s}

def meas_bzd(+w: G.Bez3, +d: G.Dom, +ps: List<&2, V.Point>, +s: Nat) -> MQ:
  G.Dom{+lo, +hi} = d
  meas_bz(w, ps, s, lo, hi)

def meas_sh(+w: G.SpiralHelix, +d: G.Dom, +ps: List<&2, V.Point>, +s: Nat) -> MQ:
  G.Dom{+lo, +hi} = d
  +b = sh_d(w, lo, hi)
  MQ{segs_go(G.GV_sh{w}, ps, lo, hi, s, 0.0f64), F64.div(F64.div(F64.mul(F64.abs(F64.sub(hi, lo)), sh_p2(b)), sh_p1(b)), nf(s)), s}

def meas_curve(+c: G.GVal, +d: G.Dom, +ps: List<&2, V.Point>, +s: Nat) -> MQ:
  match c:
    case G.GV_sh{+w}: meas_sh(w, d, ps, s)
    case G.GV_ln{l}: MQ{0.0f64, 0.0f64, 1n}
    case G.GV_rq{+w}: meas_rq(w, d, ps, s)
    case G.GV_cc{+w}: meas_cc(w, d, ps, s)
    case G.GV_bz{+w}: meas_bzd(w, d, ps, s)
    case _: MQ{0.0f64, 0.0f64, s}

def meas_kind(k: Ty.EdgeKind, +ss: List<&2, V.Point>, +vt: B.Tb<&2, V.Point>, +v0: Ty.HVertex, +v1: Ty.HVertex) -> MQ:
  match k:
    case Ty.EK_degenerate{}: MQ{0.0f64, 0.0f64, 0n}
    case Ty.EK_curve{c, d}:
      +ps = List.append(&2, V.Point, [B.tb_get(V.Point, vt, ux(hv_i(v0)))],
        List.append(&2, V.Point, ss, [B.tb_get(V.Point, vt, ux(hv_i(v1)))]))
      +s = Nat.sub(List.length(&2, V.Point, ps), 1n)
      meas_curve(c, d, ps, s)

type MJ is Data:
  MJ{ e: Ty.Edge, s: List<&2, V.Point> }

def mj_of(es: List<&2, Ty.Edge>, ss: List<&2, List<&2, V.Point>>) -> List<&2, MJ>:
  match es:
    case []: []
    case e <> t:
      match ss:
        case []: []
        case s <> u: MJ{e, s} <> mj_of(t, u)

def meas_job(vt: B.Tb<&2, V.Point>, j: MJ) -> MQ:
  MJ{e, +s} = j
  Ty.Ed{g, v0, v1, k} = e
  meas_kind(k, s, vt, v0, v1)

def mq_max(+a: MQ, +b: MQ) -> MQ:
  MQ{F64.max(mq_chord(a), mq_chord(b)), F64.max(mq_ang(a), mq_ang(b)), Nat.add(mq_n(a), mq_n(b))}

def mq_fold(xs: List<&2, MQ>) -> MQ:
  match xs:
    case []: MQ{0.0f64, 0.0f64, 0n}
    case +h <> t: mq_max(h, mq_fold(t))

def meas_go(es: List<&2, Ty.Edge>, ss: List<&2, List<&2, V.Point>>, +vs: List<&2, V.Point>) -> MQ:
  mq_fold(B.pmap_g(~MJ, ~B.Tb<&2, V.Point>, ~MQ, ~meas_job, 1, B.tb_of(V.Point, vs, pz()), mj_of(es, ss)))

def pl_pt(+p: V.Point, +pl: M.Pl) -> V.Point:
  M.Pl{m, +tx, +ty, +tz, mi, ti} = pl
  +v = M.m3_ap(m, V.pt_x(p), V.pt_y(p), V.pt_z(p))
  V.Pt{F64.add(M.f_nth(v, 0n), tx), F64.add(M.f_nth(v, 1n), ty), F64.add(M.f_nth(v, 2n), tz)}

def s_tail(s: String) -> String:
  match s:
    case SNil{}: SNil{}
    case SCon{h, t}: t

def fx_sign(neg: Bool, +s: String) -> String:
  match neg:
    case True{}: SCon{'-', s}
    case False{}: s

def fx_small_push(+x: F64, +acc: String) -> String:
  +n = F64.to_u64(F64.add(F64.mul(F64.abs(x), 1.0e12f64), 0.5f64))
  +ip = U64.div(n, 1000000000000u64)
  +fp = U64.mod(n, 1000000000000u64)
  fx_sign(Bool.and(F64.is_lt(x, 0.0f64), Bool.not(U64.is_eq(n, 0u64))), U64.show(ip) ++ SCon{'.', s_tail(U64.show(U64.add(fp, 1000000000000u64))) ++ acc})

def fx_pick_push(big: Bool, +x: F64, +acc: String) -> String:
  match big:
    case True{}: F64.show(x) ++ acc
    case False{}: fx_small_push(x, acc)

def fx_push(+x: F64, +acc: String) -> String:
  fx_pick_push(Bool.not(F64.is_lt(F64.abs(x), 1.0e6f64)), x, acc)

def fx_show(+x: F64) -> String:
  fx_push(x, "")

def obj_v_push(+p: V.Point, +pl: M.Pl, +acc: String) -> String:
  +q = pl_pt(p, pl)
  SCon{'v', SCon{' ', fx_push(V.pt_x(q), SCon{' ', fx_push(V.pt_y(q), SCon{' ', fx_push(V.pt_z(q), SCon{'\n', acc})})})}}

def obj_vs_rev(ps: List<&2, V.Point>, +pl: M.Pl, +acc: String) -> String:
  match ps:
    case []: acc
    case +p <> t: obj_vs_rev(t, pl, obj_v_push(p, pl, acc))

def obj_vs(ps: List<&2, V.Point>, +pl: M.Pl, +rest: String) -> String:
  obj_vs_rev(List.reverse(&2, V.Point, ps), pl, rest)

def tri_push(+t: Tri, +acc: String) -> String:
  Tri{a, b, c} = t
  SCon{'f', SCon{' ', Nat.show(Nat.add(a, 1n)) ++ SCon{' ', Nat.show(Nat.add(b, 1n)) ++ SCon{' ', Nat.show(Nat.add(c, 1n)) ++ SCon{'\n', acc}}}}}

def obj_fs_rev(ts: List<&2, Tri>, +acc: String) -> String:
  match ts:
    case []: acc
    case +t <> r: obj_fs_rev(r, tri_push(t, acc))

def obj_fs(ts: List<&2, Tri>, +rest: String) -> String:
  obj_fs_rev(List.reverse(&2, Tri, ts), rest)

def ek(+a: Nat, +b: Nat) -> U64:
  U64.add(U64.mul(U64.from_nat(a), 4294967296u64), U64.from_nat(b))

def dir_es(ts: List<&2, Tri>, +fw: List<&2, U64>, +bk: List<&2, U64>) -> List<&2, List<&2, U64>>:
  match ts:
    case []: [fw, bk]
    case t <> +r:
      Tri{+a, +b, +c} = t
      dir_es(r, ek(a, b) <> ek(b, c) <> ek(c, a) <> fw, ek(b, a) <> ek(c, b) <> ek(a, c) <> bk)

def u_cmp_go(+a: U64, +b: U64) -> B.Sgn:
  B.sgn_pick(U64.is_lt(a, b), U64.is_lt(b, a))

def u_cmp(a: U64, b: U64) -> B.Sgn:
  u_cmp_go(a, b)

def so_u(s: B.So<&2, U64>) -> List<&2, U64>:
  B.So{ok, xs} = s
  xs

def es_hd(xs: List<&2, List<&2, U64>>) -> List<&2, U64>:
  match xs:
    case []: []
    case +x <> t: x

def es_tl(xs: List<&2, List<&2, U64>>) -> List<&2, U64>:
  match xs:
    case []: []
    case x <> +t: es_hd(t)

def uk(+a: Nat, +b: Nat) -> U64:
  Bool.pick(U64, Nat.is_lt(b, a), U64.add(U64.mul(ek(b, a), 2u64), 1u64), U64.mul(ek(a, b), 2u64))

def uk_self(+x: U64) -> Bool:
  +k = U64.div(x, 2u64)
  U64.is_eq(U64.div(k, 4294967296u64), U64.mod(k, 4294967296u64))

def cs_go(xs: List<&2, U64>, +prev: U64, +need: Bool, +ok: Bool, +first: Bool) -> Bool:
  match xs:
    case []: Bool.and(ok, Bool.not(need))
    case +x <> +t:
      +inc = Bool.or(first, U64.is_lt(prev, x))
      +odd = U64.is_eq(U64.mod(x, 2u64), 1u64)
      +pair = Bool.pick(Bool, need, U64.is_eq(x, U64.add(prev, 1u64)), Bool.not(odd))
      cs_go(t, x, Bool.and(Bool.not(need), Bool.and(Bool.not(odd), Bool.not(uk_self(x)))), Bool.and(ok, Bool.and(inc, pair)), False{})

def und_es_bb(ts: List<&2, Tri>, acc: ByteBuf) -> ByteBuf:
  match ts:
    case []: acc
    case t <> +r:
      Tri{+a, +b, +c} = t
      und_es_bb(r, ByteBuf.push_u64_le(ByteBuf.push_u64_le(ByteBuf.push_u64_le(acc, uk(a, b)), uk(b, c)), uk(c, a)))

def u64s_to_bb(xs: List<&2, U64>, acc: ByteBuf) -> ByteBuf:
  match xs:
    case []: acc
    case +x <> t: u64s_to_bb(t, ByteBuf.push_u64_le(acc, x))

def cs_go_bb(rem: Nat, +i: U32, +ks: ByteBuf, +prev: U64, +need: Bool, +ok: Bool, +first: Bool) -> Bool:
  match rem:
    case 0n: Bool.and(ok, Bool.not(need))
    case 1n+m:
      +x = ByteBuf.get_u64_le(ks, i)
      +inc = Bool.or(first, U64.is_lt(prev, x))
      +odd = U64.is_eq(U64.mod(x, 2u64), 1u64)
      +pair = Bool.pick(Bool, need, U64.is_eq(x, U64.add(prev, 1u64)), Bool.not(odd))
      cs_go_bb(m, U32.add(i, 1), ks, x, Bool.and(Bool.not(need), Bool.and(Bool.not(odd), Bool.not(uk_self(x)))), Bool.and(ok, Bool.and(inc, pair)), False{})

def closed(+ts: List<&2, Tri>) -> Bool:
  +nt = U32.from_nat(List.length(&2, Tri, ts))
  +ks = ByteBuf.sort_u64_le(und_es_bb(ts, ByteBuf.with_cap(U32.mul(nt, 24))))
  cs_go_bb(U32.to_nat(U32.div(ByteBuf.len(ks), 8)), 0, ks, 0u64, False{}, True{}, True{})

def use_gen(f: Ty.Face, +x: Ctx) -> Bool:
  Ty.Fa{g, +s, +ls, same, slv, sla} = f
  +k = KS.sf_kind(KS.sf_of(s))
  Bool.or(U64.is_le(k, 6u64), Bool.not(Nat.is_eq(List.length(&2, Ty.HLoop, ls), 0n)))

def fs0() -> FS:
  FS{0.0f64, 1.0f64, 0n, 0n, 0n, []}

def fs_add(+a: FS, +b: FS) -> FS:
  FS{+ca, +na, +da, +ga, +ra, +la} = a
  FS{+cb, +nb, +db, +gb, +rb, +lb} = b
  FS{F64.max(ca, cb), F64.min(na, nb), Nat.add(da, db), Nat.add(ga, gb), Nat.add(ra, rb), List.append(&2, FW, la, lb)}

def fw_at(xs: List<&2, FW>, +i: Nat) -> List<&2, FW>:
  match xs:
    case []: []
    case +x <> t:
      FW{j, +b, +ok} = x
      FW{i, b, ok} <> fw_at(t, i)

def fs_at(+s: FS, +i: Nat) -> FS:
  FS{+c, +n, +d, +g, +r, l} = s
  FS{c, n, d, g, r, fw_at(l, i)}

def tg_at(+t: TGO, +i: Nat) -> TGO:
  TGO{+ts, +ps, +ok, +st} = t
  TGO{ts, ps, ok, fs_at(st, i)}

def tg_st(+t: TGO, +s: FS) -> TGO:
  TGO{+ts, +ps, +ok, st} = t
  TGO{ts, ps, ok, s}

def gt_add(+a: TGO, +b: TGO) -> TGO:
  TGO{+ta, +pa, +oa, +sa} = a
  TGO{+tb, +pb, +ob, +sb} = b
  TGO{List.append(&2, Tri, ta, tb), List.append(&2, V.Point, pa, pb), Bool.and(oa, ob), fs_add(sa, sb)}

def gt_np(+a: TGO) -> Nat:
  TGO{ts, +ps, ok, st} = a
  List.length(&2, V.Point, ps)

def gr_of(+n: U32) -> U32:
  +g = U32.div(n, 256)
  Bool.pick(U32, U32.is_lt(g, 8), 8, g)

def gp_of(+n: U32) -> U32:
  +g = U32.div(n, 64)
  Bool.pick(U32, U32.is_lt(g, 256), 256, g)

def tps_ps(r: List<&2, TP>) -> List<&2, V.Point>:
  match r:
    case []: []
    case +h <> t: tp_p(h) <> tps_ps(t)

def cm_job(sf: KS.SF, p: V.Point) -> CM4:
  +w = KS.sf_uv(sf, p)
  CM4{KS.fsin(V.v2_x(w)), KS.fcos(V.v2_x(w)), KS.fsin(V.v2_y(w)), KS.fcos(V.v2_y(w))}

def cm_fold(xs: List<&2, CM4>, +acc: CM4) -> CM4:
  match xs:
    case []: acc
    case x <> t:
      CM4{+a, +b, +c, +d} = x
      CM4{+su, +cu, +sv, +cv} = acc
      cm_fold(t, CM4{F64.add(su, a), F64.add(cu, b), F64.add(sv, c), F64.add(cv, d)})

def cm_ring_p(+sf: KS.SF, +r: List<&2, TP>, +acc: CM4) -> CM4:
  +ps = tps_ps(r)
  cm_fold(B.pmap_g(~V.Point, ~KS.SF, ~CM4, ~cm_job, gp_of(B.ulen(V.Point, ps)), sf, ps), acc)

def cm_rings(rs: List<&2, List<&2, TP>>, +sf: KS.SF, +acc: CM4) -> CM4:
  match rs:
    case []: acc
    case +r <> t: cm_rings(t, sf, cm_ring_p(sf, r, acc))

def g_pu(+sf: KS.SF) -> Bool:
  +k = KS.sf_kind(sf)
  Bool.and(U64.is_le(2u64, k), U64.is_le(k, 5u64))

def g_pv(+sf: KS.SF) -> Bool:
  U64.is_eq(KS.sf_kind(sf), 5u64)

def gs_mk(+sf: KS.SF, +c: CM4) -> GS:
  CM4{+su, +cu, +sv, +cv} = c
  GS{sf, KS.fatan2(su, cu), KS.fatan2(sv, cv), g_pu(sf), g_pv(sf)}

def gs_pu(+g: GS) -> Bool:
  match g:
    case GS{sf, ur, vr, +pu, pv}: pu
    case GS_st{sf, c, e1, e2}: False{}
    case GS_eq{sf, c, e1, e2}: False{}

def gs_pv(+g: GS) -> Bool:
  match g:
    case GS{sf, ur, vr, pu, +pv}: pv
    case GS_st{sf, c, e1, e2}: False{}
    case GS_eq{sf, c, e1, e2}: False{}

def gs_of(+sf: KS.SF, +rs: List<&2, List<&2, TP>>) -> GS:
  gs_mk(sf, cm_rings(rs, sf, CM4{0.0f64, 0.0f64, 0.0f64, 0.0f64}))

def gs_sf(+g: GS) -> KS.SF:
  match g:
    case GS{+sf, ur, vr, pu, pv}: sf
    case GS_st{+sf, c, e1, e2}: sf
    case GS_eq{+sf, c, e1, e2}: sf

def st_uv(+sf: KS.SF, +c: V.Dir, +e1: V.Dir, +e2: V.Dir, +p: V.Point) -> V.Vec2:
  +d = KS.dscale(F64.div(1.0f64, KS.sf_r(sf)), KS.psub(p, KS.sf_o(sf)))
  +k = F64.add(1.0f64, KS.dot(d, c))
  V.V2{F64.div(KS.dot(d, e1), k), F64.div(KS.dot(d, e2), k)}

def st_at(+sf: KS.SF, +c: V.Dir, +e1: V.Dir, +e2: V.Dir, +x: F64, +y: F64) -> V.Point:
  +q = F64.add(F64.mul(x, x), F64.mul(y, y))
  +r = F64.div(KS.sf_r(sf), F64.add(1.0f64, q))
  KS.padd(KS.padd(KS.padd(KS.sf_o(sf), F64.mul(r, F64.sub(1.0f64, q)), c), F64.mul(r, F64.mul(2.0f64, x)), e1), F64.mul(r, F64.mul(2.0f64, y)), e2)

def eq_uv(+sf: KS.SF, +c: V.Dir, +e1: V.Dir, +e2: V.Dir, +p: V.Point) -> V.Vec2:
  +d = KS.dscale(F64.div(1.0f64, KS.sf_r(sf)), KS.psub(p, KS.sf_o(sf)))
  +x = KS.dot(d, e1)
  +y = KS.dot(d, e2)
  +s = F64.sqrt(F64.add(F64.mul(x, x), F64.mul(y, y)))
  +k = Bool.pick(F64, F64.is_lt(s, 1.0e-12f64), 1.0f64, F64.div(KS.fatan2(s, KS.dot(d, c)), s))
  V.V2{F64.mul(k, x), F64.mul(k, y)}

def eq_at(+sf: KS.SF, +c: V.Dir, +e1: V.Dir, +e2: V.Dir, +x: F64, +y: F64) -> V.Point:
  +t = F64.sqrt(F64.add(F64.mul(x, x), F64.mul(y, y)))
  +k = Bool.pick(F64, F64.is_lt(t, 1.0e-12f64), 1.0f64, F64.div(KS.fsin(t), t))
  +r = KS.sf_r(sf)
  KS.padd(KS.padd(KS.padd(KS.sf_o(sf), F64.mul(r, KS.fcos(t)), c), F64.mul(r, F64.mul(k, x)), e1), F64.mul(r, F64.mul(k, y)), e2)

def snap01(+x: F64) -> F64:
  Bool.pick(F64, F64.is_lt(F64.abs(x), 1.0e-9f64), 0.0f64, Bool.pick(F64, F64.is_lt(F64.abs(F64.sub(x, 1.0f64)), 1.0e-9f64), 1.0f64, x))

def uv_snap(bp: Bool, +w: V.Vec2) -> V.Vec2:
  match bp:
    case True{}: V.V2{snap01(V.v2_x(w)), snap01(V.v2_y(w))}
    case False{}: w

def g_uvw(+g: GS, +p: V.Point) -> V.Vec2:
  match g:
    case GS{+sf, +ur, +vr, +pu, +pv}:
      +w = uv_snap(U64.is_eq(KS.sf_kind(sf), 6u64), KS.sf_uv(sf, p))
      V.V2{Bool.pick(F64, pu, KS.ang_diff(ur, V.v2_x(w)), V.v2_x(w)), Bool.pick(F64, pv, KS.ang_diff(vr, V.v2_y(w)), V.v2_y(w))}
    case GS_st{+sf, +c, +e1, +e2}: st_uv(sf, c, e1, e2, p)
    case GS_eq{+sf, +c, +e1, +e2}: eq_uv(sf, c, e1, e2, p)

def g_uv(+g: GS, +p: V.Point) -> V.Vec2:
  g_uvw(g, p)

def rw_job(g: GS, p: V.Point) -> V.Vec2:
  g_uv(g, p)

def rw_ring(+g: GS, +r: List<&2, TP>) -> List<&2, V.Vec2>:
  +ps = tps_ps(r)
  B.pmap_g(~V.Point, ~GS, ~V.Vec2, ~rw_job, gp_of(B.ulen(V.Point, ps)), g, ps)

def rw_rings(rs: List<&2, List<&2, TP>>, +g: GS) -> List<&2, List<&2, V.Vec2>>:
  match rs:
    case []: []
    case +r <> t: rw_ring(g, r) <> rw_rings(t, g)

def g_qp(r: List<&2, TP>, +g: GS, +i: Nat) -> List<&2, QP>:
  match r:
    case []: []
    case +h <> t:
      +w = g_uv(g, tp_p(h))
      QP{i, V.v2_x(w), V.v2_y(w)} <> g_qp(t, g, Nat.add(i, 1n))

def g_qps(rs: List<&2, List<&2, TP>>, +g: GS, +i: Nat) -> List<&2, List<&2, QP>>:
  match rs:
    case []: []
    case +r <> t: g_qp(r, g, i) <> g_qps(t, g, Nat.add(i, List.length(&2, TP, r)))

def g_vx(r: List<&2, TP>, +g: GS) -> List<&2, VX>:
  match r:
    case []: []
    case +h <> t:
      +w = g_uv(g, tp_p(h))
      VX{V.v2_x(w), V.v2_y(w), tp_p(h)} <> g_vx(t, g)

def g_vxs(rs: List<&2, List<&2, TP>>, +g: GS) -> List<&2, VX>:
  match rs:
    case []: []
    case +r <> t: List.append(&2, VX, g_vx(r, g), g_vxs(t, g))

def g_ids(rs: List<&2, List<&2, TP>>) -> List<&2, Nat>:
  match rs:
    case []: []
    case +r <> t: List.append(&2, Nat, tp_ids(r), g_ids(t))

def g_links(n: Nat, +b: Nat, +i: Nat, +len: Nat) -> List<&2, Nat>:
  match n:
    case 0n: []
    case 1n+m: Nat.add(b, Bool.pick(Nat, Nat.is_eq(Nat.add(i, 1n), len), 0n, Nat.add(i, 1n))) <> g_links(m, b, Nat.add(i, 1n), len)

def g_nx(rs: List<&2, List<&2, TP>>, +b: Nat) -> List<&2, Nat>:
  match rs:
    case []: []
    case +r <> t:
      +n = List.length(&2, TP, r)
      List.append(&2, Nat, g_links(n, b, 0n, n), g_nx(t, Nat.add(b, n)))

def vx0() -> VX:
  VX{0.0f64, 0.0f64, V.Pt{0.0f64, 0.0f64, 0.0f64}}

def rep_vx(n: Nat) -> List<&2, VX>:
  match n:
    case 0n: []
    case 1n+m: vx0() <> rep_vx(m)

def ekey(+a: Nat, +b: Nat) -> U64:
  +lo = Bool.pick(Nat, Nat.is_lt(a, b), a, b)
  +hi = Bool.pick(Nat, Nat.is_lt(a, b), b, a)
  U64.add(U64.mul(U64.from_nat(lo), 4294967296u64), U64.from_nat(hi))

def tri_ers(ts: List<&2, Tri>, +i: Nat) -> List<&2, ER2>:
  match ts:
    case []: []
    case +t <> r:
      Tri{+a, +b, +c} = t
      ER2{ekey(a, b), i, a, b} <> ER2{ekey(b, c), i, b, c} <> ER2{ekey(c, a), i, c, a} <> tri_ers(r, Nat.add(i, 1n))

def so_er(s: B.So<&2, ER2>) -> List<&2, ER2>:
  B.So{ok, xs} = s
  xs

def g_at(+g: GS, +u: F64, +v: F64) -> V.Point:
  match g:
    case GS{+sf, +ur, +vr, +pu, +pv}: KS.sf_at(sf, Bool.pick(F64, pu, F64.add(u, ur), u), Bool.pick(F64, pv, F64.add(v, vr), v))
    case GS_st{+sf, +c, +e1, +e2}: st_at(sf, c, e1, e2, u, v)
    case GS_eq{+sf, +c, +e1, +e2}: eq_at(sf, c, e1, e2, u, v)

def p_mid(+a: V.Point, +b: V.Point) -> V.Point:
  V.Pt{F64.mul(0.5f64, F64.add(V.pt_x(a), V.pt_x(b))), F64.mul(0.5f64, F64.add(V.pt_y(a), V.pt_y(b))), F64.mul(0.5f64, F64.add(V.pt_z(a), V.pt_z(b)))}

def p_dist(+a: V.Point, +b: V.Point) -> F64:
  +x = F64.sub(V.pt_x(a), V.pt_x(b))
  +y = F64.sub(V.pt_y(a), V.pt_y(b))
  +z = F64.sub(V.pt_z(a), V.pt_z(b))
  F64.sqrt(F64.add(F64.mul(x, x), F64.add(F64.mul(y, y), F64.mul(z, z))))

def vx_u(+x: VX) -> F64:
  VX{+u, v, p} = x
  u

def vx_v(+x: VX) -> F64:
  VX{u, +v, p} = x
  v

def vx_p(+x: VX) -> V.Point:
  VX{u, v, +p} = x
  p

def e_dev(+g: GS, +va: VX, +vb: VX) -> F64:
  p_dist(g_at(g, F64.mul(0.5f64, F64.add(vx_u(va), vx_u(vb))), F64.mul(0.5f64, F64.add(vx_v(va), vx_v(vb)))), p_mid(vx_p(va), vx_p(vb)))

def er_k(+e: ER2) -> U64:
  ER2{+k, t, a, b} = e
  k

def er_t(+e: ER2) -> Nat:
  ER2{k, +t, a, b} = e
  t

def er_a(+e: ER2) -> Nat:
  ER2{k, t, +a, b} = e
  a

def bp_nrm_go(deg: Bool, +w: G.BezP, +u: F64, +v: F64, +n: V.Dir) -> V.Dir:
  match deg:
    case True{}:
      +u2 = F64.add(u, F64.mul(1.0e-3f64, F64.sub(0.5f64, u)))
      +v2 = F64.add(v, F64.mul(1.0e-3f64, F64.sub(0.5f64, v)))
      KS.bp_nrm(w, u2, v2)
    case False{}: KS.dunit(n)

def bp_nrm_r(+w: G.BezP, +u: F64, +v: F64) -> V.Dir:
  +su = KS.bp_su(w, u, v)
  +sv = KS.bp_sv(w, u, v)
  +n = KS.cross(su, sv)
  bp_nrm_go(F64.is_le(KS.dlen(n), F64.mul(1.0e-6f64, F64.mul(KS.dlen(su), KS.dlen(sv)))), w, u, v, n)

def sf_nrm(+sf: KS.SF, +w: VX) -> V.Dir:
  match sf:
    case KS.SF_bp{gw}: bp_nrm_r(KS.gbp(gw), vx_u(w), vx_v(w))
    case _: KS.sf_normal(sf, vx_p(w))

def eb_k(dev: Bool, long: Bool, +sf: KS.SF, +va: VX, +vb: VX, +ca: F64) -> Bool:
  match dev long:
    case True{} _: True{}
    case False{} False{}: False{}
    case False{} True{}: F64.is_lt(KS.dot(sf_nrm(sf, va), sf_nrm(sf, vb)), ca)

def e_bad(+g: GS, +va: VX, +vb: VX, +tol: TL) -> Bool:
  TL{+ch, +ca, sd} = tol
  +sf = gs_sf(g)
  eb_k(F64.is_lt(ch, e_dev(g, va, vb)), F64.is_lt(ch, p_dist(vx_p(va), vx_p(vb))), sf, va, vb, ca)

def t_arr_dep_go(rem: Nat, done: Bool, +n: U32, +cap: U32, +d: Nat) -> Nat:
  match rem:
    case 0n: d
    case 1n+j:
      match done:
        case True{}: d
        case False{}:
          +c2 = U32.mul(cap, 2)
          t_arr_dep_go(j, U32.is_le(n, c2), n, c2, Nat.add(d, 1n))

def t_arr_dep(+n: U32) -> Nat:
  t_arr_dep_go(30n, U32.is_le(n, 1), n, 1, 0n)

def arr_fill_tri(ts: List<&2, Tri>, +i: U32, a: Array<Tri>) -> Array<Tri>:
  match ts:
    case []: a
    case +t <> r: arr_fill_tri(r, U32.add(i, 1), Array.set(Tri, a, i, t))

def arr_fill_vx(vs: List<&2, VX>, +i: U32, a: Array<VX>) -> Array<VX>:
  match vs:
    case []: a
    case +v <> r: arr_fill_vx(r, U32.add(i, 1), Array.set(VX, a, i, v))

def pick_arr_vx(c: Bool, a: Array<VX>, b: Array<VX>) -> Array<VX>:
  match c:
    case True{}: a
    case False{}: b

type VX2 is Type:
  VX2{ vt: Array<VX>, a: VX, b: VX }

type VX3 is Type:
  VX3{ vt: Array<VX>, a: VX, b: VX, c: VX }

type VX4 is Type:
  VX4{ vt: Array<VX>, a: VX, b: VX, c: VX, d: VX }

def vx2_b(g: Array<VX> & VX, +a: VX) -> VX2:
  (vt, b) = g
  VX2{vt, a, b}

def vx2_a(g: Array<VX> & VX, +bi: Nat) -> VX2:
  (vt, a) = g
  vx2_b(Array.get(VX, vt, U32.from_nat(bi)), a)

def vx_get2(vt: Array<VX>, +ai: Nat, +bi: Nat) -> VX2:
  vx2_a(Array.get(VX, vt, U32.from_nat(ai)), bi)

def vx3_c(g: Array<VX> & VX, +a: VX, +b: VX) -> VX3:
  (vt, c) = g
  VX3{vt, a, b, c}

def vx3_b(g: Array<VX> & VX, +a: VX, +ci: Nat) -> VX3:
  (vt, b) = g
  vx3_c(Array.get(VX, vt, U32.from_nat(ci)), a, b)

def vx3_a(g: Array<VX> & VX, +bi: Nat, +ci: Nat) -> VX3:
  (vt, a) = g
  vx3_b(Array.get(VX, vt, U32.from_nat(bi)), a, ci)

def vx_get3(vt: Array<VX>, +ai: Nat, +bi: Nat, +ci: Nat) -> VX3:
  vx3_a(Array.get(VX, vt, U32.from_nat(ai)), bi, ci)

def vx4_d(g: Array<VX> & VX, +a: VX, +b: VX, +c: VX) -> VX4:
  (vt, d) = g
  VX4{vt, a, b, c, d}

def vx4_c(g: Array<VX> & VX, +a: VX, +b: VX, +di: Nat) -> VX4:
  (vt, c) = g
  vx4_d(Array.get(VX, vt, U32.from_nat(di)), a, b, c)

def vx4_b(g: Array<VX> & VX, +a: VX, +ci: Nat, +di: Nat) -> VX4:
  (vt, b) = g
  vx4_c(Array.get(VX, vt, U32.from_nat(ci)), a, b, di)

def vx4_a(g: Array<VX> & VX, +bi: Nat, +ci: Nat, +di: Nat) -> VX4:
  (vt, a) = g
  vx4_b(Array.get(VX, vt, U32.from_nat(bi)), a, ci, di)

def vx_get4(vt: Array<VX>, +ai: Nat, +bi: Nat, +ci: Nat, +di: Nat) -> VX4:
  vx4_a(Array.get(VX, vt, U32.from_nat(ai)), bi, ci, di)

type TR2 is Type:
  TR2{ tt: Array<Tri>, p: Tri, q: Tri }

def tr2_b(g: Array<Tri> & Tri, +p: Tri) -> TR2:
  (tt, q) = g
  TR2{tt, p, q}

def tr2_a(g: Array<Tri> & Tri, +ui: U32) -> TR2:
  (tt, p) = g
  tr2_b(Array.get(Tri, tt, ui), p)

def tt_get2(tt: Array<Tri>, +ti: U32, +ui: U32) -> TR2:
  tr2_a(Array.get(Tri, tt, ti), ui)

type N4 is Type:
  N4{ tw: Array<Nat>, v0: Nat, v1: Nat, v2: Nat, v3: Nat }

def n4_d(g: Array<Nat> & Nat, +v0: Nat, +v1: Nat, +v2: Nat) -> N4:
  (tw, v3) = g
  N4{tw, v0, v1, v2, v3}

def n4_c(g: Array<Nat> & Nat, +v0: Nat, +v1: Nat, +i3: U32) -> N4:
  (tw, v2) = g
  n4_d(Array.get(Nat, tw, i3), v0, v1, v2)

def n4_b(g: Array<Nat> & Nat, +v0: Nat, +i2: U32, +i3: U32) -> N4:
  (tw, v1) = g
  n4_c(Array.get(Nat, tw, i2), v0, v1, i3)

def n4_a(g: Array<Nat> & Nat, +i1: U32, +i2: U32, +i3: U32) -> N4:
  (tw, v0) = g
  n4_b(Array.get(Nat, tw, i1), v0, i2, i3)

def tw_get4(tw: Array<Nat>, +i0: U32, +i1: U32, +i2: U32, +i3: U32) -> N4:
  n4_a(Array.get(Nat, tw, i0), i1, i2, i3)

type B3 is Type:
  B3{ mk: Array<Bool>, b0: Bool, b1: Bool, b2: Bool }

def b3_c(g: Array<Bool> & Bool, +b0: Bool, +b1: Bool) -> B3:
  (mk, b2) = g
  B3{mk, b0, b1, b2}

def b3_b(g: Array<Bool> & Bool, +b0: Bool, +i2: U32) -> B3:
  (mk, b1) = g
  b3_c(Array.get(Bool, mk, i2), b0, b1)

def b3_a(g: Array<Bool> & Bool, +i1: U32, +i2: U32) -> B3:
  (mk, b0) = g
  b3_b(Array.get(Bool, mk, i1), b0, i2)

def mk_get3(mk: Array<Bool>, +e0: U32) -> B3:
  b3_a(Array.get(Bool, mk, e0), U32.add(e0, 1), U32.add(e0, 2))

type B2 is Type:
  B2{ fat: Array<Bool>, b0: Bool, b1: Bool }

def b2_b(g: Array<Bool> & Bool, +b0: Bool) -> B2:
  (fat, b1) = g
  B2{fat, b0, b1}

def b2_a(g: Array<Bool> & Bool, +i1: U32) -> B2:
  (fat, b0) = g
  b2_b(Array.get(Bool, fat, i1), b0)

def fat_get2(fat: Array<Bool>, +i0: U32, +i1: U32) -> B2:
  b2_a(Array.get(Bool, fat, i0), i1)

def vx_mid(+g: GS, +va: VX, +vb: VX) -> VX:
  +um = F64.mul(0.5f64, F64.add(vx_u(va), vx_u(vb)))
  +wm = F64.mul(0.5f64, F64.add(vx_v(va), vx_v(vb)))
  VX{um, wm, g_at(g, um, wm)}

def k_cmp(+x: U64, +y: U64) -> B.Sgn:
  B.sgn_pick(U64.is_lt(x, y), U64.is_lt(y, x))

def er_cmp(a: ER2, b: ER2) -> B.Sgn:
  k_cmp(er_k(a), er_k(b))

def rep_bl(n: Nat) -> List<&2, Bool>:
  match n:
    case 0n: []
    case 1n+m: False{} <> rep_bl(m)

def rep_nn(n: Nat, +x: Nat) -> List<&2, Nat>:
  match n:
    case 0n: []
    case 1n+m: x <> rep_nn(m, x)

def ed_a(+t: Tri, +l: Nat) -> Nat:
  Tri{+a, +b, +c} = t
  Bool.pick(Nat, Nat.is_eq(l, 0n), a, Bool.pick(Nat, Nat.is_eq(l, 1n), b, c))

def ed_b(+t: Tri, +l: Nat) -> Nat:
  Tri{+a, +b, +c} = t
  Bool.pick(Nat, Nat.is_eq(l, 0n), b, Bool.pick(Nat, Nat.is_eq(l, 1n), c, a))

def l_nx(+l: Nat) -> Nat:
  Bool.pick(Nat, Nat.is_eq(l, 2n), 0n, Nat.add(l, 1n))

def loc(+t: Tri, +x: Nat) -> Nat:
  Tri{+a, +b, c} = t
  Bool.pick(Nat, Nat.is_eq(x, a), 0n, Bool.pick(Nat, Nat.is_eq(x, b), 1n, 2n))

def ent_get(g: Array<Tri> & Tri, +et: Nat, +ea: Nat) -> Array<Tri> & Nat:
  (tt, t) = g
  (tt, Nat.add(Nat.mul(3n, et), loc(t, ea)))

def ent_a(tt: Array<Tri>, +e: ER2) -> Array<Tri> & Nat:
  +et = er_t(e)
  ent_get(Array.get(Tri, tt, U32.from_nat(et)), et, er_a(e))

type TTW is Type:
  TTW{ tt: Array<Tri>, tw: Array<Nat> }

type TWS is Type:
  TWS{ es: List<&2, ER2>, tt: Array<Tri>, tw: Array<Nat> }

def tw_step_2(g2: Array<Tri> & Nat, +ie: Nat, +t2: List<&2, ER2>, tw: Array<Nat>) -> TWS:
  (tt2, +jf) = g2
  TWS{t2, tt2, Array.set(Nat, Array.set(Nat, tw, U32.from_nat(ie), jf), U32.from_nat(jf), ie)}

def tw_step_1(g1: Array<Tri> & Nat, +f: ER2, +t2: List<&2, ER2>, tw: Array<Nat>) -> TWS:
  (tt1, +ie) = g1
  tw_step_2(ent_a(tt1, f), ie, t2, tw)

def tw_step(pair: Bool, +e: ER2, +f: ER2, +t2: List<&2, ER2>, tt: Array<Tri>, tw: Array<Nat>) -> TWS:
  match pair:
    case False{}: TWS{f <> t2, tt, tw}
    case True{}: tw_step_1(ent_a(tt, e), f, t2, tw)

def tw_go_unpack(m: Nat, s: TWS) -> TTW:
  match m:
    case 0n:
      TWS{es2, tt2, tw2} = s
      TTW{tt2, tw2}
    case 1n+(+m2):
      TWS{es2, tt2, tw2} = s
      match es2:
        case []: TTW{tt2, tw2}
        case +e <> +t:
          match t:
            case []: TTW{tt2, tw2}
            case +f <> +t2: tw_go_unpack(m2, tw_step(U64.is_eq(er_k(e), er_k(f)), e, f, t2, tt2, tw2))

def tw_go(n: Nat, es: List<&2, ER2>, tt: Array<Tri>, tw: Array<Nat>) -> TTW:
  tw_go_unpack(n, TWS{es, tt, tw})

def er_pack(+a: Nat, +b: Nat, +he: U64) -> U64:
  +ua = U64.from_nat(a)
  +ub = U64.from_nat(b)
  +lo = Bool.pick(U64, U64.is_lt(ua, ub), ua, ub)
  +hi = Bool.pick(U64, U64.is_lt(ua, ub), ub, ua)
  U64.or(U64.or(U64.mul(lo, 8796093022208u64), U64.mul(hi, 4194304u64)), he)

type PKE is Data:
  PKE{ ok: Bool, bb: ByteBuf }

def tri_ers_push(fit: Bool, +a: Nat, +b: Nat, +c: Nat, +he: U64, bb: ByteBuf) -> PKE:
  match fit:
    case False{}: PKE{False{}, bb}
    case True{}:
      +b1 = ByteBuf.push_u64_le(bb, er_pack(a, b, he))
      +b2 = ByteBuf.push_u64_le(b1, er_pack(b, c, U64.add(he, 1u64)))
      PKE{True{}, ByteBuf.push_u64_le(b2, er_pack(c, a, U64.add(he, 2u64)))}

def tri_ers_bb_go(ts: List<&2, Tri>, p: PKE, +he: U64) -> PKE:
  match ts:
    case []: p
    case +t <> +r:
      Tri{+a, +b, +c} = t
      PKE{ok, bb} = p
      match ok:
        case False{}: PKE{False{}, bb}
        case True{}:
          tri_ers_bb_go(r,
            tri_ers_push(
              Bool.and(Bool.and(Nat.is_lt(a, 2097152n), Bool.and(Nat.is_lt(b, 2097152n), Nat.is_lt(c, 2097152n))),
                Bool.and(Bool.not(Nat.is_eq(a, b)), Bool.and(Bool.not(Nat.is_eq(b, c)), Bool.not(Nat.is_eq(c, a))))),
              a, b, c, he, bb),
            U64.add(he, 3u64))

def tri_ers_bb(ts: List<&2, Tri>, +he: U64, bb: ByteBuf) -> PKE:
  tri_ers_bb_go(ts, PKE{True{}, bb}, he)

type TBB is Type:
  TBB{ go: Bool, ni: U32, tw: Array<Nat> }

def tw_bb_eq(eq: Bool, +i: U32, +k0: U64, +k1: U64, tw: Array<Nat>) -> TBB:
  match eq:
    case True{}:
      +ie = U64.to_u32(U64.and(k0, 4194303u64))
      +jf = U64.to_u32(U64.and(k1, 4194303u64))
      TBB{True{}, U32.add(i, 2), Array.set(Nat, Array.set(Nat, tw, ie, U32.to_nat(jf)), jf, U32.to_nat(ie))}
    case False{}: TBB{True{}, U32.add(i, 1), tw}

def tw_bb_chk(lt: Bool, +i: U32, +bb: ByteBuf, tw: Array<Nat>) -> TBB:
  match lt:
    case False{}: TBB{False{}, i, tw}
    case True{}:
      +k0 = ByteBuf.get_u64_le(bb, i)
      +k1 = ByteBuf.get_u64_le(bb, U32.add(i, 1))
      tw_bb_eq(U64.is_eq(U64.div(k0, 4194304u64), U64.div(k1, 4194304u64)), i, k0, k1, tw)

def tw_bb_loop(rem: Nat, s: TBB, +n: U32, +bb: ByteBuf) -> Array<Nat>:
  match rem:
    case 0n:
      TBB{go, i, tw} = s
      tw
    case 1n+r:
      TBB{go, +i, tw} = s
      match go:
        case False{}: tw
        case True{}: tw_bb_loop(r, tw_bb_chk(U32.is_lt(U32.add(i, 1), n), i, bb, tw), n, bb)

def tw_bb_go(rem: Nat, +i: U32, +n: U32, +bb: ByteBuf, tw: Array<Nat>) -> Array<Nat>:
  tw_bb_loop(rem, TBB{True{}, i, tw}, n, bb)

def tw_build_slow(+ne: Nat, +ts: List<&2, Tri>, tt: Array<Tri>, tw0: Array<Nat>) -> TTW:
  +ers = tri_ers(ts, 0n)
  +nu = B.ulen(ER2, ers)
  tw_go(ne, so_er(B.ms_seq(~ER2, ~er_cmp, 40n, U32.is_lt(nu, 2), nu, ers)), tt, tw0)

def tw_build_pke(p: PKE, +ne: Nat, +ts: List<&2, Tri>, tt: Array<Tri>, tw0: Array<Nat>) -> TTW:
  PKE{ok, bb} = p
  match ok:
    case True{}: TTW{tt, tw_bb_go(ne, 0, U32.from_nat(ne), ByteBuf.sort_u64_le(bb), tw0)}
    case False{}: tw_build_slow(ne, ts, tt, tw0)

def tw_build_fit(fit: Bool, +ne: Nat, +ts: List<&2, Tri>, tt: Array<Tri>, tw0: Array<Nat>) -> TTW:
  match fit:
    case True{}: tw_build_pke(tri_ers_bb(ts, 0u64, ByteBuf.with_cap(U32.mul(U32.from_nat(ne), 8))), ne, ts, tt, tw0)
    case False{}: tw_build_slow(ne, ts, tt, tw0)

def tw_build(+ne: Nat, +ts: List<&2, Tri>, tt: Array<Tri>, tw0: Array<Nat>) -> TTW:
  tw_build_fit(Nat.is_lt(ne, 4194304n), ne, ts, tt, tw0)

def t_fat_vx(+va: VX, +vb: VX, +vc: VX) -> Bool:
  +pa = vx_p(va)
  +pb = vx_p(vb)
  +pc = vx_p(vc)
  +u = KS.psub(pb, pa)
  +v = KS.psub(pc, pa)
  +w = KS.psub(pc, pb)
  +l2 = F64.max(KS.dot(u, u), F64.max(KS.dot(v, v), KS.dot(w, w)))
  F64.is_lt(F64.mul(1.0e-4f64, l2), KS.dlen(KS.cross(u, v)))

type FTS is Type:
  FTS{ vt: Array<VX>, fat: Array<Bool> }

def fats_step(g: VX3, +i: U32, fat: Array<Bool>) -> FTS:
  VX3{vt, +va, +vb, +vc} = g
  FTS{vt, Array.set(Bool, fat, i, t_fat_vx(va, vb, vc))}

def fats_go(ts: List<&2, Tri>, +i: U32, st: FTS) -> FTS:
  match ts:
    case []: st
    case +t <> r:
      Tri{+a, +b, +c} = t
      FTS{vt, fat} = st
      fats_go(r, U32.add(i, 1), fats_step(vx_get3(vt, a, b, c), i, fat))

type MKS is Type:
  MKS{ vt: Array<VX>, tw: Array<Nat>, fat: Array<Bool>, mk: Array<Bool> }

def mk_set(hit: Bool, +e: Nat, +o: Nat, mk: Array<Bool>) -> Array<Bool>:
  match hit:
    case False{}: mk
    case True{}: Array.set(Bool, Array.set(Bool, mk, U32.from_nat(e), True{}), U32.from_nat(o), True{})

def mk_hit_eval(gv: VX2, +e: Nat, +o: Nat, +g: GS, +tol: TL, tw: Array<Nat>, fat: Array<Bool>, mk: Array<Bool>) -> MKS:
  VX2{vt2, +va, +vb} = gv
  MKS{vt2, tw, fat, mk_set(e_bad(g, va, vb, tol), e, o, mk)}

def mk_hit_vx(c: Bool, +t: Tri, +l: Nat, +e: Nat, +o: Nat, +g: GS, +tol: TL, vt: Array<VX>, tw: Array<Nat>, fat: Array<Bool>, mk: Array<Bool>) -> MKS:
  match c:
    case False{}: MKS{vt, tw, fat, mk}
    case True{}: mk_hit_eval(vx_get2(vt, ed_a(t, l), ed_b(t, l)), e, o, g, tol, tw, fat, mk)

def mk_fat_chk(bf: B2, +t: Tri, +l: Nat, +e: Nat, +o: Nat, +g: GS, +tol: TL, vt: Array<VX>, tw: Array<Nat>, mk: Array<Bool>) -> MKS:
  B2{fat2, +b0, +b1} = bf
  mk_hit_vx(Bool.and(b0, b1), t, l, e, o, g, tol, vt, tw, fat2, mk)

def mk_k(first: Bool, +t: Tri, +i: Nat, +l: Nat, +e: Nat, +o: Nat, +g: GS, +tol: TL, vt: Array<VX>, tw: Array<Nat>, fat: Array<Bool>, mk: Array<Bool>) -> MKS:
  match first:
    case False{}: MKS{vt, tw, fat, mk}
    case True{}: mk_fat_chk(fat_get2(fat, U32.from_nat(i), U32.from_nat(Nat.div(o, 3n))), t, l, e, o, g, tol, vt, tw, mk)

def mk_l_got(gtw: Array<Nat> & Nat, +t: Tri, +i: Nat, +l: Nat, +e: Nat, +g: GS, +sent: Nat, +tol: TL, vt: Array<VX>, fat: Array<Bool>, mk: Array<Bool>) -> MKS:
  (tw2, +o) = gtw
  mk_k(Bool.and(Nat.is_lt(o, sent), Nat.is_lt(e, o)), t, i, l, e, o, g, tol, vt, tw2, fat, mk)

def mk_l(+t: Tri, +i: Nat, +l: Nat, +g: GS, +sent: Nat, +tol: TL, st: MKS) -> MKS:
  MKS{vt, tw, fat, mk} = st
  +e = Nat.add(Nat.mul(3n, i), l)
  mk_l_got(Array.get(Nat, tw, U32.from_nat(e)), t, i, l, e, g, sent, tol, vt, fat, mk)

def mk_go(ts: List<&2, Tri>, +i: Nat, +g: GS, +sent: Nat, +tol: TL, st: MKS) -> MKS:
  match ts:
    case []: st
    case +t <> r:
      mk_go(r, Nat.add(i, 1n), g, sent, tol, mk_l(t, i, 2n, g, sent, tol, mk_l(t, i, 1n, g, sent, tol, mk_l(t, i, 0n, g, sent, tol, st))))

def t_ll(+w0: F64, +w1: F64, +w2: F64) -> Nat:
  Bool.pick(Nat, Bool.and(F64.is_le(w1, w0), F64.is_le(w2, w0)), 0n, Bool.pick(Nat, F64.is_le(w2, w1), 1n, 2n))

type CNS is Type:
  CNS{ mk: Array<Bool>, tw: Array<Nat>, acc: Nat }

def cnt_tw(gtw: Array<Nat> & Nat, +e: Nat, mk: Array<Bool>, +acc: Nat) -> CNS:
  (tw2, +o) = gtw
  CNS{mk, tw2, Bool.pick(Nat, Nat.is_lt(e, o), Nat.add(acc, 1n), acc)}

def cnt_mk(gmk: Array<Bool> & Bool, +e: Nat, tw: Array<Nat>, +acc: Nat) -> CNS:
  (mk2, b) = gmk
  match b:
    case False{}: CNS{mk2, tw, acc}
    case True{}: cnt_tw(Array.get(Nat, tw, U32.from_nat(e)), e, mk2, acc)

def cnt_go(n: Nat, +e: Nat, st: CNS) -> CNS:
  match n:
    case 0n: st
    case 1n+(+m):
      CNS{mk, tw, +acc} = st
      cnt_go(m, Nat.add(e, 1n), cnt_mk(Array.get(Bool, mk, U32.from_nat(e)), e, tw, acc))

type MDS is Type:
  MDS{ md: Array<Nat>, vt: Array<VX>, mk: Array<Bool>, tw: Array<Nat>, k: Nat }

def md_put_vx(gv: VX2, +e: Nat, +o: Nat, +g: GS, md: Array<Nat>, mk: Array<Bool>, tw: Array<Nat>, +k: Nat) -> MDS:
  VX2{vt2, +va, +vb} = gv
  +m = vx_mid(g, va, vb)
  MDS{Array.set(Nat, Array.set(Nat, md, U32.from_nat(e), k), U32.from_nat(o), k),
    Array.set(VX, vt2, U32.from_nat(k), m), mk, tw, Nat.add(k, 1n)}

def md_put(on: Bool, +t: Tri, +l: Nat, +e: Nat, +o: Nat, +g: GS, md: Array<Nat>, vt: Array<VX>, mk: Array<Bool>, tw: Array<Nat>, +k: Nat) -> MDS:
  match on:
    case False{}: MDS{md, vt, mk, tw, k}
    case True{}: md_put_vx(vx_get2(vt, ed_a(t, l), ed_b(t, l)), e, o, g, md, mk, tw, k)

def md_tw(gtw: Array<Nat> & Nat, +t: Tri, +l: Nat, +e: Nat, +g: GS, md: Array<Nat>, vt: Array<VX>, mk: Array<Bool>, +k: Nat) -> MDS:
  (tw2, +o) = gtw
  md_put(Nat.is_lt(e, o), t, l, e, o, g, md, vt, mk, tw2, k)

def md_mk(gmk: Array<Bool> & Bool, +t: Tri, +l: Nat, +e: Nat, +g: GS, md: Array<Nat>, vt: Array<VX>, tw: Array<Nat>, +k: Nat) -> MDS:
  (mk2, b) = gmk
  match b:
    case False{}: MDS{md, vt, mk2, tw, k}
    case True{}: md_tw(Array.get(Nat, tw, U32.from_nat(e)), t, l, e, g, md, vt, mk2, k)

def md_l(+t: Tri, +i: Nat, +l: Nat, +g: GS, st: MDS) -> MDS:
  MDS{md, vt, mk, tw, +k} = st
  +e = Nat.add(Nat.mul(3n, i), l)
  md_mk(Array.get(Bool, mk, U32.from_nat(e)), t, l, e, g, md, vt, tw, k)

def md_go(ts: List<&2, Tri>, +i: Nat, +g: GS, st: MDS) -> MDS:
  match ts:
    case []: st
    case +t <> rest: md_go(rest, Nat.add(i, 1n), g, md_l(t, i, 2n, g, md_l(t, i, 1n, g, md_l(t, i, 0n, g, st))))

def sub_half_acc(on: Bool, +x: Nat, +y: Nat, +z: Nat, +h: Nat, +acc: List<&2, Tri>) -> List<&2, Tri>:
  match on:
    case False{}: Tri{x, y, z} <> acc
    case True{}: Tri{x, h, z} <> Tri{x, y, h} <> acc

def w_pick(on: Bool, +d: F64) -> F64:
  Bool.pick(F64, on, d, F64.neg(1.0f64))

type SBS is Type:
  SBS{ mk: Array<Bool>, md: Array<Nat>, vt: Array<VX>, acc: List<&2, Tri> }

def sub_md_finish(gmd2: Array<Nat> & Nat, +b_lr: Bool, +b_lq: Bool, +m: Nat, +p: Nat, +q: Nat, +rr: Nat, +mlr: Nat,
    mk: Array<Bool>, vt: Array<VX>, +acc: List<&2, Tri>) -> SBS:
  (md3, +mlq) = gmd2
  +acc1 = sub_half_acc(b_lr, m, rr, p, mlr, acc)
  SBS{mk, md3, vt, sub_half_acc(b_lq, m, q, rr, mlq, acc1)}

def sub_md_2(gmd1: Array<Nat> & Nat, +e0: U32, +lq: Nat, +b_lr: Bool, +b_lq: Bool, +m: Nat, +p: Nat, +q: Nat, +rr: Nat,
    mk: Array<Bool>, vt: Array<VX>, +acc: List<&2, Tri>) -> SBS:
  (md2, +mlr) = gmd1
  sub_md_finish(Array.get(Nat, md2, U32.add(e0, U32.from_nat(lq))), b_lr, b_lq, m, p, q, rr, mlr, mk, vt, acc)

def sub_md_1(gmd0: Array<Nat> & Nat, +e0: U32, +lq: Nat, +lr: Nat, +b_lr: Bool, +b_lq: Bool, +p: Nat, +q: Nat, +rr: Nat,
    mk: Array<Bool>, vt: Array<VX>, +acc: List<&2, Tri>) -> SBS:
  (md1, +m) = gmd0
  sub_md_2(Array.get(Nat, md1, U32.add(e0, U32.from_nat(lr))), e0, lq, b_lr, b_lq, m, p, q, rr, mk, vt, acc)

def b_at(+l: Nat, +b0: Bool, +b1: Bool, +b2: Bool) -> Bool:
  Bool.pick(Bool, Nat.is_eq(l, 0n), b0, Bool.pick(Bool, Nat.is_eq(l, 1n), b1, b2))

def sub_any_vx(gv: VX3, +t: Tri, +e0: U32, +b0: Bool, +b1: Bool, +b2: Bool, mk: Array<Bool>, md: Array<Nat>, +acc: List<&2, Tri>) -> SBS:
  VX3{vt2, +va, +vb, +vc} = gv
  +pa = vx_p(va)
  +pb = vx_p(vb)
  +pc = vx_p(vc)
  +l = t_ll(w_pick(b0, p_dist(pa, pb)), w_pick(b1, p_dist(pb, pc)), w_pick(b2, p_dist(pc, pa)))
  +lq = l_nx(l)
  +lr = l_nx(lq)
  sub_md_1(Array.get(Nat, md, U32.add(e0, U32.from_nat(l))), e0, lq, lr, b_at(lr, b0, b1, b2), b_at(lq, b0, b1, b2),
    ed_a(t, l), ed_b(t, l), ed_b(t, lq), mk, vt2, acc)

def sub_any(on: Bool, +t: Tri, +e0: U32, +b0: Bool, +b1: Bool, +b2: Bool, mk: Array<Bool>, md: Array<Nat>, vt: Array<VX>, +acc: List<&2, Tri>) -> SBS:
  match on:
    case False{}: SBS{mk, md, vt, t <> acc}
    case True{}:
      Tri{+a, +b, +c} = t
      sub_any_vx(vx_get3(vt, a, b, c), t, e0, b0, b1, b2, mk, md, acc)

def sub_tri_b3(gb: B3, +t: Tri, +e0: U32, md: Array<Nat>, vt: Array<VX>, +acc: List<&2, Tri>) -> SBS:
  B3{mk2, +b0, +b1, +b2} = gb
  sub_any(Bool.or(b0, Bool.or(b1, b2)), t, e0, b0, b1, b2, mk2, md, vt, acc)

def sub_tri(+t: Tri, +e0: U32, st: SBS) -> SBS:
  SBS{mk, md, vt, +acc} = st
  sub_tri_b3(mk_get3(mk, e0), t, e0, md, vt, acc)

def sub_go(ts: List<&2, Tri>, +e0: U32, st: SBS) -> SBS:
  match ts:
    case []: st
    case +t <> r: sub_go(r, U32.add(e0, 3), sub_tri(t, e0, st))

def uvo_vx(+pa: VX, +pb: VX, +pc: VX) -> F64:
  F64.sub(F64.mul(F64.sub(vx_u(pb), vx_u(pa)), F64.sub(vx_v(pc), vx_v(pa))), F64.mul(F64.sub(vx_v(pb), vx_v(pa)), F64.sub(vx_u(pc), vx_u(pa))))

def opq_vx(+pa: VX, +pb: VX, +pc: VX) -> F64:
  +u = KS.psub(vx_p(pa), vx_p(pc))
  +v = KS.psub(vx_p(pb), vx_p(pc))
  F64.div(KS.dot(u, v), F64.max(KS.dlen(KS.cross(u, v)), 1.0e-300f64))

def uvl2_vx(+pa: VX, +pb: VX) -> F64:
  +du = F64.sub(vx_u(pb), vx_u(pa))
  +dv = F64.sub(vx_v(pb), vx_v(pa))
  F64.add(F64.mul(du, du), F64.mul(dv, dv))

def uv_fat_vx(+s: F64, +pa: VX, +pb: VX, +pc: VX) -> Bool:
  F64.is_lt(F64.mul(1.0e-9f64, F64.max(uvl2_vx(pa, pb), F64.max(uvl2_vx(pb, pc), uvl2_vx(pc, pa)))), F64.mul(s, uvo_vx(pa, pb, pc)))

def fl_ok_2(ok2: Bool, +va: VX, +vb: VX, +vc: VX, +vd: VX) -> Bool:
  match ok2:
    case False{}: False{}
    case True{}: F64.is_lt(F64.add(opq_vx(va, vb, vc), opq_vx(va, vb, vd)), F64.neg(1.0e-9f64))

def fl_ok_1(ok1: Bool, +s: F64, +va: VX, +vb: VX, +vc: VX, +vd: VX) -> Bool:
  match ok1:
    case False{}: False{}
    case True{}: fl_ok_2(uv_fat_vx(s, vd, vb, vc), va, vb, vc, vd)

def fl_ok_vx(+va: VX, +vb: VX, +vc: VX, +vd: VX) -> Bool:
  +o = F64.sub(uvo_vx(va, vb, vc), uvo_vx(va, vb, vd))
  +s = Bool.pick(F64, F64.is_lt(0.0f64, o), 1.0f64, F64.neg(1.0f64))
  fl_ok_1(uv_fat_vx(s, va, vd, vc), s, va, vb, vc, vd)

def at_tip(+sf: KS.SF, +p: V.Point) -> Bool:
  +o = KS.sf_o(sf)
  F64.is_le(KS.dist(p, o), F64.mul(1.0e-9f64, F64.add(1.0f64, F64.add(F64.abs(V.pt_x(o)), F64.add(F64.abs(V.pt_y(o)), F64.abs(V.pt_z(o)))))))

def two_of(+a: Bool, +b: Bool, +c: Bool) -> Bool:
  Bool.or(Bool.and(a, b), Bool.or(Bool.and(b, c), Bool.and(c, a)))

def pinched(+k: U64, +sf: KS.SF, +a: VX, +b: VX, +c: VX) -> Bool:
  Bool.and(U64.is_eq(k, 3u64), two_of(at_tip(sf, vx_p(a)), at_tip(sf, vx_p(b)), at_tip(sf, vx_p(c))))

def tip_u(+sf: KS.SF, +a: VX, +b: VX, +c: VX) -> F64:
  +sp = F64.sub(F64.max(vx_u(b), vx_u(c)), F64.min(vx_u(b), vx_u(c)))
  Bool.pick(F64, at_tip(sf, vx_p(a)), sp, 1.0e300f64)

def cone_du(+sf: KS.SF, +a: VX, +b: VX, +c: VX, +du: F64) -> F64:
  F64.min(du, F64.min(tip_u(sf, a, b, c), F64.min(tip_u(sf, b, c, a), tip_u(sf, c, a, b))))

def ct_cn(+sf: KS.SF, +nf: V.Dir, +ln: F64, +p: V.Point) -> F64:
  +g = KS.sf_grad(sf, p)
  +lg = KS.dlen(g)
  Bool.pick(F64, F64.is_lt(lg, 1.0e-12f64), 1.0f64, F64.div(F64.abs(KS.dot(nf, g)), F64.max(F64.mul(ln, lg), 1.0e-300f64)))

def ct_cs(+k: U64, +sf: KS.SF, +a: VX, +b: VX, +c: VX) -> F64:
  +nf = KS.cross(KS.psub(vx_p(b), vx_p(a)), KS.psub(vx_p(c), vx_p(a)))
  +ln = KS.dlen(nf)
  Bool.pick(F64, Bool.or(U64.is_eq(k, 1u64), pinched(k, sf, a, b, c)), 1.0f64, F64.min(ct_cn(sf, nf, ln, vx_p(a)), F64.min(ct_cn(sf, nf, ln, vx_p(b)), ct_cn(sf, nf, ln, vx_p(c)))))

type FM is Data:
  FM_cot{}
  FM_nrm{ k: U64, gb: ByteBuf }

def gb_dir(+gb: ByteBuf, +i: Nat) -> V.Dir:
  +o = U32.mul(U32.from_nat(i), 4)
  V.Dr{EA.f_of(ByteBuf.get_u64_le(gb, o)), EA.f_of(ByteBuf.get_u64_le(gb, U32.add(o, 1))), EA.f_of(ByteBuf.get_u64_le(gb, U32.add(o, 2)))}

def gb_len(+gb: ByteBuf, +i: Nat) -> F64:
  EA.f_of(ByteBuf.get_u64_le(gb, U32.add(U32.mul(U32.from_nat(i), 4), 3)))

def ct_cn_g(+nf: V.Dir, +ln: F64, +g: V.Dir, +lg: F64) -> F64:
  Bool.pick(F64, F64.is_lt(lg, 1.0e-12f64), 1.0f64, F64.div(F64.abs(KS.dot(nf, g)), F64.max(F64.mul(ln, lg), 1.0e-300f64)))

def ct_cs_n(+k: U64, +gb: ByteBuf, +ia: Nat, +ib: Nat, +ic: Nat, +a: VX, +b: VX, +c: VX) -> F64:
  +nf = KS.cross(KS.psub(vx_p(b), vx_p(a)), KS.psub(vx_p(c), vx_p(a)))
  +ln = KS.dlen(nf)
  Bool.pick(F64, U64.is_eq(k, 1u64), 1.0f64, F64.min(ct_cn_g(nf, ln, gb_dir(gb, ia), gb_len(gb, ia)), F64.min(ct_cn_g(nf, ln, gb_dir(gb, ib), gb_len(gb, ib)), ct_cn_g(nf, ln, gb_dir(gb, ic), gb_len(gb, ic)))))

def ct_cs_g(+k: U64, +gb: ByteBuf, +ia: Nat, +ib: Nat, +ic: Nat, +a: VX, +b: VX, +c: VX) -> F64:
  +z = two_of(F64.is_lt(gb_len(gb, ia), 1.0e-12f64), F64.is_lt(gb_len(gb, ib), 1.0e-12f64), F64.is_lt(gb_len(gb, ic), 1.0e-12f64))
  Bool.pick(F64, Bool.and(U64.is_eq(k, 3u64), z), 1.0f64, ct_cs_n(k, gb, ia, ib, ic, a, b, c))

def fn_ok_2(ok2: Bool, +k: U64, +gb: ByteBuf, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +va: VX, +vb: VX, +vc: VX, +vd: VX) -> Bool:
  match ok2:
    case False{}: False{}
    case True{}:
      +q0 = F64.min(ct_cs_g(k, gb, a, b, c, va, vb, vc), ct_cs_g(k, gb, a, b, d, va, vb, vd))
      +q1 = F64.min(ct_cs_g(k, gb, a, d, c, va, vd, vc), ct_cs_g(k, gb, d, b, c, vd, vb, vc))
      F64.is_lt(F64.add(q0, 1.0e-9f64), q1)

def fn_ok_1(ok1: Bool, +s: F64, +k: U64, +gb: ByteBuf, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +va: VX, +vb: VX, +vc: VX, +vd: VX) -> Bool:
  match ok1:
    case False{}: False{}
    case True{}: fn_ok_2(uv_fat_vx(s, vd, vb, vc), k, gb, a, b, c, d, va, vb, vc, vd)

def fn_ok_vx(+k: U64, +gb: ByteBuf, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +va: VX, +vb: VX, +vc: VX, +vd: VX) -> Bool:
  +o = F64.sub(uvo_vx(va, vb, vc), uvo_vx(va, vb, vd))
  +s = Bool.pick(F64, F64.is_lt(0.0f64, o), 1.0f64, F64.neg(1.0f64))
  fn_ok_1(uv_fat_vx(s, va, vd, vc), s, k, gb, a, b, c, d, va, vb, vc, vd)

def fl_pick_vx(md: FM, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +va: VX, +vb: VX, +vc: VX, +vd: VX) -> Bool:
  match md:
    case FM_cot{}: fl_ok_vx(va, vb, vc, vd)
    case FM_nrm{+k, +gb}: fn_ok_vx(k, gb, a, b, c, d, va, vb, vc, vd)

def arr_tris_push(g: Array<Tri> & Tri, +acc: List<&2, Tri>) -> Array<Tri> & List<&2, Tri>:
  (tt, t) = g
  (tt, t <> acc)

def arr_tris_go(rem: Nat, +i: U32, st: Array<Tri> & List<&2, Tri>) -> Array<Tri> & List<&2, Tri>:
  match rem:
    case 0n: st
    case 1n+j:
      (tt, +acc) = st
      +p = U32.sub(i, 1)
      arr_tris_go(j, p, arr_tris_push(Array.get(Tri, tt, p), acc))

def arr_tris(+nt: Nat, tt: Array<Tri>) -> Array<Tri> & List<&2, Tri>:
  arr_tris_go(nt, U32.from_nat(nt), (tt, []))

def lw_ids(n: Nat, +i: Nat) -> List<&2, Nat>:
  match n:
    case 0n: []
    case 1n+m: i <> lw_ids(m, Nat.add(i, 1n))

def lw_nin(+x: Nat, +t: Nat, +u: Nat) -> Bool:
  +q = Nat.div(x, 3n)
  Bool.not(Bool.or(Nat.is_eq(q, t), Nat.is_eq(q, u)))

def lw_back(on: Bool, tw: Array<Nat>, +x: Nat, +i: Nat) -> Array<Nat>:
  match on:
    case True{}: Array.set(Nat, tw, U32.from_nat(x), i)
    case False{}: tw

def lw_link(tw: Array<Nat>, +i: Nat, +x: Nat, +ne: Nat) -> Array<Nat>:
  lw_back(Nat.is_lt(x, ne), Array.set(Nat, tw, U32.from_nat(i), x), x, i)

def lw_tw(ok: Bool, tw: Array<Nat>, +t0: Nat, +u0: Nat, +xad: Nat, +xca: Nat, +xdb: Nat, +xbc: Nat, +ne: Nat) -> Array<Nat>:
  match ok:
    case False{}: tw
    case True{}:
      lw_link(lw_link(lw_link(lw_link(lw_link(tw, Nat.add(t0, 1n), Nat.add(u0, 2n), ne),
        t0, xad, ne), Nat.add(t0, 2n), xca, ne), u0, xdb, ne), Nat.add(u0, 1n), xbc, ne)

def lw_tt(ok: Bool, tt: Array<Tri>, +t: Nat, +u: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat) -> Array<Tri>:
  match ok:
    case False{}: tt
    case True{}: Array.set(Tri, Array.set(Tri, tt, U32.from_nat(t), Tri{a, d, c}), U32.from_nat(u), Tri{d, b, c})

def lw_st(ok: Bool, +t0: Nat, +u0: Nat, +r: List<&2, Nat>) -> List<&2, Nat>:
  match ok:
    case False{}: r
    case True{}: t0 <> Nat.add(t0, 2n) <> u0 <> Nat.add(u0, 1n) <> r

type LWS is Type:
  LWS{ st: List<&2, Nat>, tt: Array<Tri>, tw: Array<Nat>, vt: Array<VX> }

type LWR is Type:
  LWR{ tt: Array<Tri>, tw: Array<Nat>, vt: Array<VX> }

def lw_next_n4(gn: N4, +r: List<&2, Nat>, tt: Array<Tri>, vt: Array<VX>, +t: Nat, +u: Nat, +t0: Nat, +u0: Nat,
    +a: Nat, +b: Nat, +c: Nat, +d: Nat, +ne: Nat) -> LWS:
  N4{tw2, +xbc, +xca, +xad, +xdb} = gn
  +ok = Bool.and(Bool.and(lw_nin(xbc, t, u), lw_nin(xca, t, u)), Bool.and(lw_nin(xad, t, u), lw_nin(xdb, t, u)))
  LWS{lw_st(ok, t0, u0, r), lw_tt(ok, tt, t, u, a, b, c, d), lw_tw(ok, tw2, t0, u0, xad, xca, xdb, xbc, ne), vt}

def lw_next(cand: Bool, +r: List<&2, Nat>, tt: Array<Tri>, tw: Array<Nat>, vt: Array<VX>, +t: Nat, +u: Nat, +l: Nat, +m: Nat,
    +a: Nat, +b: Nat, +c: Nat, +d: Nat, +ne: Nat) -> LWS:
  match cand:
    case False{}: LWS{r, tt, tw, vt}
    case True{}:
      +t0 = Nat.mul(3n, t)
      +u0 = Nat.mul(3n, u)
      lw_next_n4(tw_get4(tw, U32.from_nat(Nat.add(t0, l_nx(l))), U32.from_nat(Nat.add(t0, l_nx(l_nx(l)))),
        U32.from_nat(Nat.add(u0, l_nx(m))), U32.from_nat(Nat.add(u0, l_nx(l_nx(m))))), r, tt, vt, t, u, t0, u0, a, b, c, d, ne)

def lw_cand_vx(gv: VX4, +md: FM, +r: List<&2, Nat>, tt: Array<Tri>, tw: Array<Nat>, +t: Nat, +u: Nat, +l: Nat, +m: Nat,
    +a: Nat, +b: Nat, +c: Nat, +d: Nat, +ne: Nat) -> LWS:
  VX4{vt2, +va, +vb, +vc, +vd} = gv
  lw_next(fl_pick_vx(md, a, b, c, d, va, vb, vc, vd), r, tt, tw, vt2, t, u, l, m, a, b, c, d, ne)

def lw_cand_go(sane: Bool, +md: FM, +r: List<&2, Nat>, tt: Array<Tri>, tw: Array<Nat>, vt: Array<VX>, +t: Nat, +u: Nat, +l: Nat, +m: Nat,
    +a: Nat, +b: Nat, +c: Nat, +d: Nat, +ne: Nat) -> LWS:
  match sane:
    case False{}: LWS{r, tt, tw, vt}
    case True{}: lw_cand_vx(vx_get4(vt, a, b, c, d), md, r, tt, tw, t, u, l, m, a, b, c, d, ne)

def lw_edge_tr(gt: TR2, +t: Nat, +u: Nat, +l: Nat, +m: Nat, +r: List<&2, Nat>, +md: FM, tw: Array<Nat>, +ne: Nat, vt: Array<VX>) -> LWS:
  TR2{tt2, +p, +q} = gt
  +a = ed_a(p, l)
  +b = ed_b(p, l)
  +c = ed_b(p, l_nx(l))
  +d = ed_b(q, l_nx(m))
  +sane = Bool.and(Bool.and(Nat.is_eq(ed_a(q, m), b), Nat.is_eq(ed_b(q, m), a)), Bool.not(Nat.is_eq(c, d)))
  lw_cand_go(sane, md, r, tt2, tw, vt, t, u, l, m, a, b, c, d, ne)

def lw_edge_ne(same: Bool, +e: Nat, +o: Nat, +t: Nat, +u: Nat, +r: List<&2, Nat>, +md: FM, tt: Array<Tri>, tw: Array<Nat>, +ne: Nat, vt: Array<VX>) -> LWS:
  match same:
    case True{}: LWS{r, tt, tw, vt}
    case False{}:
      +l = Nat.sub(e, Nat.mul(3n, t))
      +m = Nat.sub(o, Nat.mul(3n, u))
      lw_edge_tr(tt_get2(tt, U32.from_nat(t), U32.from_nat(u)), t, u, l, m, r, md, tw, ne, vt)

def lw_edge(has_o: Bool, +e: Nat, +o: Nat, +r: List<&2, Nat>, +md: FM, tt: Array<Tri>, tw: Array<Nat>, +ne: Nat, vt: Array<VX>) -> LWS:
  match has_o:
    case False{}: LWS{r, tt, tw, vt}
    case True{}:
      +t = Nat.div(e, 3n)
      +u = Nat.div(o, 3n)
      lw_edge_ne(Nat.is_eq(t, u), e, o, t, u, r, md, tt, tw, ne, vt)

def lw_step_o(gtw: Array<Nat> & Nat, +e: Nat, +r: List<&2, Nat>, +md: FM, tt: Array<Tri>, +ne: Nat, vt: Array<VX>) -> LWS:
  (tw2, +o) = gtw
  lw_edge(Nat.is_lt(o, ne), e, o, r, md, tt, tw2, ne, vt)

def lw_go(fuel: Nat, s: LWS, +md: FM, +ne: Nat) -> LWR:
  match fuel:
    case 0n:
      LWS{st, tt, tw, vt} = s
      LWR{tt, tw, vt}
    case 1n+(+f):
      LWS{st, tt, tw, vt} = s
      match st:
        case []: LWR{tt, tw, vt}
        case +e <> +r:
          lw_go(f, lw_step_o(Array.get(Nat, tw, U32.from_nat(e)), e, r, md, tt, ne, vt), md, ne)

def lawson_r_run(w: TTW, +md: FM, +ne: Nat, vt: Array<VX>) -> LWR:
  TTW{tt, tw} = w
  lw_go(Nat.add(Nat.mul(64n, ne), 64n), LWS{lw_ids(ne, 0n), tt, tw, vt}, md, ne)

def lawson_r(+md: FM, +ts: List<&2, Tri>, vt: Array<VX>) -> LWR:
  +nt = List.length(&2, Tri, ts)
  +ne = Nat.mul(3n, nt)
  tt0 = arr_fill_tri(ts, 0, Array.new(Tri, t_arr_dep(U32.from_nat(Nat.add(nt, 1n))), Tri{0n, 0n, 0n}))
  tw0 = Array.new(Nat, t_arr_dep(U32.from_nat(Nat.add(ne, 1n))), ne)
  lawson_r_run(tw_build(ne, ts, tt0, tw0), md, ne, vt)

def lawson_fin_2(g: Array<Tri> & List<&2, Tri>, vt: Array<VX>) -> Array<VX> & List<&2, Tri>:
  (tt2, ts2) = g
  (vt, ts2)

def lawson_fin(nt: Nat, r: LWR) -> Array<VX> & List<&2, Tri>:
  LWR{tt, tw, vt} = r
  lawson_fin_2(arr_tris(nt, tt), vt)

def lawson(+md: FM, +ts: List<&2, Tri>, vt: Array<VX>) -> Array<VX> & List<&2, Tri>:
  lawson_fin(List.length(&2, Tri, ts), lawson_r(md, ts, vt))

def rf_sub_fin(s: SBS, +nv: Nat) -> RF:
  SBS{mk2, md2, vt2, +acc} = s
  RF{List.reverse(&2, Tri, acc), vt2, nv}

def rf_sub(+ts: List<&2, Tri>, d: MDS) -> RF:
  MDS{md, vt, mk, tw, +nv} = d
  rf_sub_fin(sub_go(ts, 0, SBS{mk, md, vt, []}), nv)

def rf_step(go: Bool, +ts: List<&2, Tri>, vt: Array<VX>, +nv: Nat, +g: GS, mk: Array<Bool>, tw: Array<Nat>, +ne: Nat) -> RF:
  match go:
    case False{}: RF{ts, vt, nv}
    case True{}:
      rf_sub(ts, md_go(ts, 0n, g, MDS{Array.new(Nat, t_arr_dep(U32.from_nat(Nat.add(ne, 1n))), 0n), vt, mk, tw, nv}))

def cw_mk(need: Bool, mk: Array<Bool>, +el: Nat, +o: Nat) -> Array<Bool>:
  match need:
    case False{}: mk
    case True{}: Array.set(Bool, Array.set(Bool, mk, U32.from_nat(el), True{}), U32.from_nat(o), True{})

def cw_st(need: Bool, +j: Nat, +r: List<&2, Nat>) -> List<&2, Nat>:
  match need:
    case False{}: r
    case True{}: j <> r

type CWS is Type:
  CWS{ st: List<&2, Nat>, tt: Array<Tri>, vt: Array<VX>, tw: Array<Nat>, mk: Array<Bool> }

type CWR is Type:
  CWR{ tt: Array<Tri>, vt: Array<VX>, tw: Array<Nat>, mk: Array<Bool> }

def cw_mk_chk(gmk: Array<Bool> & Bool, +el: Nat, +o: Nat, +r: List<&2, Nat>, tt: Array<Tri>, vt: Array<VX>, tw: Array<Nat>, +sent: Nat) -> CWS:
  (mk2, +already) = gmk
  +need = Bool.and(Bool.not(already), Nat.is_lt(o, sent))
  CWS{cw_st(need, Nat.div(o, 3n), r), tt, vt, tw, cw_mk(need, mk2, el, o)}

def cw_tw_chk(gtw: Array<Nat> & Nat, +el: Nat, +r: List<&2, Nat>, tt: Array<Tri>, vt: Array<VX>, mk: Array<Bool>, +sent: Nat) -> CWS:
  (tw2, +o) = gtw
  cw_mk_chk(Array.get(Bool, mk, U32.from_nat(el)), el, o, r, tt, vt, tw2, sent)

def cw_tri_vx(gv: VX3, +e0: Nat, +r: List<&2, Nat>, tt2: Array<Tri>, tw: Array<Nat>, mk: Array<Bool>, +sent: Nat) -> CWS:
  VX3{vt2, +va, +vb, +vc} = gv
  +pa = vx_p(va)
  +pb = vx_p(vb)
  +pc = vx_p(vc)
  +el = Nat.add(e0, t_ll(p_dist(pa, pb), p_dist(pb, pc), p_dist(pc, pa)))
  cw_tw_chk(Array.get(Nat, tw, U32.from_nat(el)), el, r, tt2, vt2, mk, sent)

def cw_tri_got(gtt: Array<Tri> & Tri, +e0: Nat, +r: List<&2, Nat>, vt: Array<VX>, tw: Array<Nat>, mk: Array<Bool>, +sent: Nat) -> CWS:
  (tt2, +t) = gtt
  Tri{+a, +b, +c} = t
  cw_tri_vx(vx_get3(vt, a, b, c), e0, r, tt2, tw, mk, sent)

def cw_next(any: Bool, +i: Nat, +e0: Nat, +r: List<&2, Nat>, tt: Array<Tri>, vt: Array<VX>, tw: Array<Nat>, +sent: Nat, mk: Array<Bool>) -> CWS:
  match any:
    case False{}: CWS{r, tt, vt, tw, mk}
    case True{}: cw_tri_got(Array.get(Tri, tt, U32.from_nat(i)), e0, r, vt, tw, mk, sent)

def cw_go_b3(gb: B3, +i: Nat, +e0: Nat, +r: List<&2, Nat>, tt: Array<Tri>, vt: Array<VX>, tw: Array<Nat>, +sent: Nat) -> CWS:
  B3{mk2, +b0, +b1, +b2} = gb
  cw_next(Bool.or(b0, Bool.or(b1, b2)), i, e0, r, tt, vt, tw, sent, mk2)

def cw_go(fuel: Nat, s: CWS, +sent: Nat) -> CWR:
  match fuel:
    case 0n:
      CWS{st, tt, vt, tw, mk} = s
      CWR{tt, vt, tw, mk}
    case 1n+(+f):
      CWS{st, tt, vt, tw, mk} = s
      match st:
        case []: CWR{tt, vt, tw, mk}
        case +i <> +r:
          +e0 = Nat.mul(3n, i)
          cw_go(f, cw_go_b3(mk_get3(mk, U32.from_nat(e0)), i, e0, r, tt, vt, tw, sent), sent)

def mk_cl(cl: Bool, +nt: Nat, tt: Array<Tri>, vt: Array<VX>, tw: Array<Nat>, +ne: Nat, mk0: Array<Bool>) -> CWR:
  match cl:
    case True{}: cw_go(Nat.add(Nat.add(nt, ne), 64n), CWS{lw_ids(nt, 0n), tt, vt, tw, mk0}, ne)
    case False{}: CWR{tt, vt, tw, mk0}

type RFS is Type:
  RFS{ done: Bool, r: RF }

def ref_go_cnt(cn: CNS, +ts: List<&2, Tri>, vt: Array<VX>, +nv: Nat, +ne: Nat, +g: GS, +cap: Nat) -> RFS:
  CNS{mk2, tw2, +k} = cn
  +fits = Nat.is_le(Nat.add(nv, k), cap)
  +go = Bool.and(Nat.is_lt(0n, k), fits)
  RFS{Bool.not(go), rf_step(go, ts, vt, nv, g, mk2, tw2, ne)}

def ref_go_after(c: CWR, +ts: List<&2, Tri>, +nv: Nat, +ne: Nat, +g: GS, +cap: Nat) -> RFS:
  CWR{tt, vt, tw, mk} = c
  ref_go_cnt(cnt_go(ne, 0n, CNS{mk, tw, 0n}), ts, vt, nv, ne, g, cap)

def ref_go_mk(m: MKS, tt2: Array<Tri>, +ts: List<&2, Tri>, +nt: Nat, +ne: Nat, +nv: Nat, +g: GS, +cap: Nat, +cl: Bool) -> RFS:
  MKS{vt3, tw2, fat2, mk0} = m
  ref_go_after(mk_cl(cl, nt, tt2, vt3, tw2, ne, mk0), ts, nv, ne, g, cap)

def ref_go_ft(ft: FTS, tt2: Array<Tri>, tw: Array<Nat>, +ts: List<&2, Tri>, +nt: Nat, +ne: Nat, +nv: Nat, +g: GS, +cap: Nat, +tol: TL, +cl: Bool) -> RFS:
  FTS{vt2, fat} = ft
  ref_go_mk(mk_go(ts, 0n, g, ne, tol, MKS{vt2, tw, fat, Array.new(Bool, t_arr_dep(U32.from_nat(Nat.add(ne, 1n))), False{})}), tt2, ts, nt, ne, nv, g, cap, cl)

def ref_go_ts(gt: Array<Tri> & List<&2, Tri>, tw: Array<Nat>, vt: Array<VX>, +nt: Nat, +ne: Nat, +nv: Nat, +g: GS, +cap: Nat, +tol: TL, +cl: Bool) -> RFS:
  (tt2, +ts) = gt
  ref_go_ft(fats_go(ts, 0, FTS{vt, Array.new(Bool, t_arr_dep(U32.from_nat(Nat.add(nt, 1n))), False{})}), tt2, tw, ts, nt, ne, nv, g, cap, tol, cl)

def ref_go_lr(lr: LWR, +nt: Nat, +ne: Nat, +nv: Nat, +g: GS, +cap: Nat, +tol: TL, +cl: Bool) -> RFS:
  LWR{tt, tw, vt} = lr
  ref_go_ts(arr_tris(nt, tt), tw, vt, nt, ne, nv, g, cap, tol, cl)

def ref_go_step(r: RF, +g: GS, +cap: Nat, +tol: TL, +cl: Bool) -> RFS:
  RF{+ts0, vt, +nv} = r
  +nt = List.length(&2, Tri, ts0)
  ref_go_lr(lawson_r(FM_cot{}, ts0, vt), nt, Nat.mul(3n, nt), nv, g, cap, tol, cl)

def ref_go_loop(n: Nat, s: RFS, +g: GS, +nx: B.Tb<&2, Nat>, +nb: Nat, +cap: Nat, +tol: TL, +cl: Bool) -> RF:
  match n:
    case 0n:
      RFS{done, r} = s
      r
    case 1n+(+m):
      RFS{done, r} = s
      match done:
        case True{}: r
        case False{}: ref_go_loop(m, ref_go_step(r, g, cap, tol, cl), g, nx, nb, cap, tol, cl)

def ref_go(n: Nat, done: Bool, r: RF, +g: GS, +nx: B.Tb<&2, Nat>, +nb: Nat, +cap: Nat, +tol: TL, +cl: Bool) -> RF:
  ref_go_loop(n, RFS{done, r}, g, nx, nb, cap, tol, cl)

def v3sub(+a: V.Point, +b: V.Point) -> V.Dir:
  V.Dr{F64.sub(V.pt_x(a), V.pt_x(b)), F64.sub(V.pt_y(a), V.pt_y(b)), F64.sub(V.pt_z(a), V.pt_z(b))}

def v3cross(+a: V.Dir, +b: V.Dir) -> V.Dir:
  V.Dr{F64.sub(F64.mul(V.dr_y(a), V.dr_z(b)), F64.mul(V.dr_z(a), V.dr_y(b))),
    F64.sub(F64.mul(V.dr_z(a), V.dr_x(b)), F64.mul(V.dr_x(a), V.dr_z(b))),
    F64.sub(F64.mul(V.dr_x(a), V.dr_y(b)), F64.mul(V.dr_y(a), V.dr_x(b)))}

def v3dot(+a: V.Dir, +b: V.Dir) -> F64:
  F64.add(F64.add(F64.mul(V.dr_x(a), V.dr_x(b)), F64.mul(V.dr_y(a), V.dr_y(b))), F64.mul(V.dr_z(a), V.dr_z(b)))

def p3c(+a: V.Point, +b: V.Point, +c: V.Point) -> V.Point:
  V.Pt{F64.div(F64.add(F64.add(V.pt_x(a), V.pt_x(b)), V.pt_x(c)), 3.0f64), F64.div(F64.add(F64.add(V.pt_y(a), V.pt_y(b)), V.pt_y(c)), 3.0f64),
    F64.div(F64.add(F64.add(V.pt_z(a), V.pt_z(b)), V.pt_z(c)), 3.0f64)}

def t_dot_vx(+va: VX, +vb: VX, +vc: VX, +sf: KS.SF) -> F64:
  +pa = vx_p(va)
  +pb = vx_p(vb)
  +pc = vx_p(vc)
  v3dot(v3cross(v3sub(pb, pa), v3sub(pc, pa)), KS.sf_grad(sf, p3c(pa, pb, pc)))

def ts_dot_step(gv: VX3, +sf: KS.SF, +acc: F64) -> Array<VX> & F64:
  VX3{vt2, +va, +vb, +vc} = gv
  (vt2, F64.add(acc, t_dot_vx(va, vb, vc, sf)))

def ts_dot_loop(ts: List<&2, Tri>, st: Array<VX> & F64, +sf: KS.SF) -> Array<VX> & F64:
  match ts:
    case []: st
    case +t <> r:
      Tri{+a, +b, +c} = t
      (vt, +acc) = st
      ts_dot_loop(r, ts_dot_step(vx_get3(vt, a, b, c), sf, acc), sf)

def ts_dot(ts: List<&2, Tri>, vt: Array<VX>, +sf: KS.SF, +acc: F64) -> Array<VX> & F64:
  ts_dot_loop(ts, (vt, acc), sf)

def g_flip(+t: Tri, +rev: Bool) -> Tri:
  Tri{+a, +b, +c} = t
  Bool.pick(Tri, rev, Tri{a, c, b}, Tri{a, b, c})

def g_ids_map(+i: Nat, +gid: B.Tb<&2, Nat>, +nb: Nat, +base: Nat) -> Nat:
  Bool.pick(Nat, Nat.is_lt(i, nb), B.tb_get(Nat, gid, U32.from_nat(i)), Nat.add(base, Nat.sub(i, nb)))

def g_map(+t: Tri, +gid: B.Tb<&2, Nat>, +nb: Nat, +base: Nat) -> Tri:
  Tri{+a, +b, +c} = t
  Tri{g_ids_map(a, gid, nb, base), g_ids_map(b, gid, nb, base), g_ids_map(c, gid, nb, base)}

def g_out(ts: List<&2, Tri>, +rev: Bool, +gid: B.Tb<&2, Nat>, +nb: Nat, +base: Nat) -> List<&2, Tri>:
  match ts:
    case []: []
    case +t <> r:
      g_map(g_flip(t, rev), gid, nb, base) <> g_out(r, rev, gid, nb, base)

def g_newps_push(g: Array<VX> & VX, +acc: List<&2, V.Point>) -> Array<VX> & List<&2, V.Point>:
  (vt, v) = g
  (vt, vx_p(v) <> acc)

def g_newps_go(rem: Nat, +i: U32, st: Array<VX> & List<&2, V.Point>) -> Array<VX> & List<&2, V.Point>:
  match rem:
    case 0n: st
    case 1n+j:
      (vt, +acc) = st
      +p = U32.sub(i, 1)
      g_newps_go(j, p, g_newps_push(Array.get(VX, vt, p), acc))

def g_newps_fin(g: Array<VX> & List<&2, V.Point>) -> List<&2, V.Point>:
  (vt2, ps) = g
  ps

def g_newps(+n: Nat, vt: Array<VX>, +base: Nat) -> List<&2, V.Point>:
  g_newps_fin(g_newps_go(n, U32.from_nat(Nat.add(base, n)), (vt, [])))

def nx_is(+x: Nat, +y: Nat, +nx: B.Tb<&2, Nat>, +nb: Nat) -> Nat:
  Bool.pick(Nat, Bool.and(Bool.and(Nat.is_lt(x, nb), Nat.is_lt(y, nb)), Nat.is_eq(B.tb_get(Nat, nx, U32.from_nat(x)), y)), 1n, 0n)

def t_fw(+t: Tri, +nx: B.Tb<&2, Nat>, +nb: Nat) -> Nat:
  Tri{+a, +b, +c} = t
  Nat.add(nx_is(a, b, nx, nb), Nat.add(nx_is(b, c, nx, nb), nx_is(c, a, nx, nb)))

def t_bw(+t: Tri, +nx: B.Tb<&2, Nat>, +nb: Nat) -> Nat:
  Tri{+a, +b, +c} = t
  Nat.add(nx_is(b, a, nx, nb), Nat.add(nx_is(c, b, nx, nb), nx_is(a, c, nx, nb)))

def ts_fw(ts: List<&2, Tri>, +nx: B.Tb<&2, Nat>, +nb: Nat, +acc: Nat) -> Nat:
  match ts:
    case []: acc
    case +t <> r: ts_fw(r, nx, nb, Nat.add(acc, t_fw(t, nx, nb)))

def ts_bw(ts: List<&2, Tri>, +nx: B.Tb<&2, Nat>, +nb: Nat, +acc: Nat) -> Nat:
  match ts:
    case []: acc
    case +t <> r: ts_bw(r, nx, nb, Nat.add(acc, t_bw(t, nx, nb)))

def gen_fin_go(gd: Array<VX> & F64, +ts: List<&2, Tri>, +nv: Nat, +fw: Nat, +bw: Nat, +same: Bool, +gid: B.Tb<&2, Nat>, +nb: Nat, +base: Nat, +ok: Bool) -> TGO:
  (vt2, +d) = gd
  +rev = Bool.pick(Bool, Nat.is_eq(fw, bw), F64.is_lt(Bool.pick(F64, same, d, F64.neg(d)), 0.0f64), Nat.is_lt(fw, bw))
  TGO{g_out(ts, rev, gid, nb, base), g_newps(Nat.sub(nv, nb), vt2, nb), ok, fs0()}

def gen_fin(r: RF, +sf: KS.SF, +same: Bool, +gid: B.Tb<&2, Nat>, +nb: Nat, +base: Nat, +ok: Bool, +nx: B.Tb<&2, Nat>) -> TGO:
  RF{+ts, vt, +nv} = r
  +fw = ts_fw(ts, nx, nb, 0n)
  +bw = ts_bw(ts, nx, nb, 0n)
  gen_fin_go(ts_dot(ts, vt, sf, 0.0f64), ts, nv, fw, bw, same, gid, nb, base, ok)

def uw_next(+g: GS, +prev: V.Vec2, +w: V.Vec2) -> V.Vec2:
  +pu = gs_pu(g)
  +pv = gs_pv(g)
  V.V2{Bool.pick(F64, pu, F64.add(V.v2_x(prev), KS.ang_diff(V.v2_x(prev), V.v2_x(w))), V.v2_x(w)),
    Bool.pick(F64, pv, F64.add(V.v2_y(prev), KS.ang_diff(V.v2_y(prev), V.v2_y(w))), V.v2_y(w))}

def uw_q(r: List<&2, TP>, +g: GS, +prev: V.Vec2, +i: Nat) -> List<&2, QP>:
  match r:
    case []: []
    case +h <> t:
      +w = uw_next(g, prev, g_uv(g, tp_p(h)))
      QP{i, V.v2_x(w), V.v2_y(w)} <> uw_q(t, g, w, Nat.add(i, 1n))

def uw_v(r: List<&2, TP>, +g: GS, +prev: V.Vec2) -> List<&2, VX>:
  match r:
    case []: []
    case +h <> t:
      +w = uw_next(g, prev, g_uv(g, tp_p(h)))
      VX{V.v2_x(w), V.v2_y(w), tp_p(h)} <> uw_v(t, g, w)

def tp0(r: List<&2, TP>) -> TP:
  match r:
    case []: TP{0n, V.Pt{0.0f64, 0.0f64, 0.0f64}}
    case +h <> t: h

def r_mu(r: List<&2, TP>, +g: GS, +prev: V.Vec2, +n: F64, +acc: F64) -> F64:
  match r:
    case []: F64.div(acc, F64.max(n, 1.0f64))
    case +h <> t:
      +w = uw_next(g, prev, g_uv(g, tp_p(h)))
      r_mu(t, g, w, F64.add(n, 1.0f64), F64.add(acc, V.v2_x(w)))


def w_hd(ws: List<&2, V.Vec2>, +g: GS) -> V.Vec2:
  match ws:
    case []: g_uv(g, V.Pt{0.0f64, 0.0f64, 0.0f64})
    case +h <> t: h

def uw_end_w(ws: List<&2, V.Vec2>, +g: GS, +prev: V.Vec2) -> V.Vec2:
  match ws:
    case []: prev
    case +h <> t: uw_end_w(t, g, uw_next(g, prev, h))

def r_wrap_w(+ws: List<&2, V.Vec2>, +g: GS) -> F64:
  +w0 = w_hd(ws, g)
  +we = uw_next(g, uw_end_w(ws, g, w0), w0)
  F64.sub(V.v2_x(we), V.v2_x(w0))

def r_mu_w(ws: List<&2, V.Vec2>, +g: GS, +prev: V.Vec2, +n: F64, +acc: F64) -> F64:
  match ws:
    case []: F64.div(acc, F64.max(n, 1.0f64))
    case +h <> t:
      +w = uw_next(g, prev, h)
      r_mu_w(t, g, w, F64.add(n, 1.0f64), F64.add(acc, V.v2_x(w)))

def r_w0_w(+ws: List<&2, V.Vec2>, +g: GS, +ref: F64, +first: Bool) -> V.Vec2:
  +w = w_hd(ws, g)
  +m = r_mu_w(ws, g, w, 0.0f64, 0.0f64)
  +sh = F64.sub(F64.sub(ref, m), KS.ang_diff(m, ref))
  Bool.pick(V.Vec2, Bool.or(first, Bool.not(gs_pu(g))), w, V.V2{F64.add(V.v2_x(w), sh), V.v2_y(w)})

def rw_wraps(wss: List<&2, List<&2, V.Vec2>>, +g: GS) -> List<&2, F64>:
  match wss:
    case []: []
    case +ws <> t: r_wrap_w(ws, g) <> rw_wraps(t, g)

def wv_sel(xs: List<&2, F64>) -> List<&2, F64>:
  match xs:
    case []: []
    case +x <> t:
      +rest = wv_sel(t)
      Bool.pick(List<&2, F64>, F64.is_lt(KS.pi(), F64.abs(x)), x <> rest, rest)

def wv_at(xs: List<&2, F64>, +i: Nat, +d: F64) -> F64:
  match xs:
    case []: d
    case +h <> t:
      match i:
        case 0n: h
        case 1n+(+j): wv_at(t, j, d)

def r_w0(+r: List<&2, TP>, +g: GS, +ref: F64, +first: Bool) -> V.Vec2:
  +w = g_uv(g, tp_p(tp0(r)))
  +m = r_mu(r, g, w, 0.0f64, 0.0f64)
  +sh = F64.sub(F64.sub(ref, m), KS.ang_diff(m, ref))
  Bool.pick(V.Vec2, Bool.or(first, Bool.not(gs_pu(g))), w, V.V2{F64.add(V.v2_x(w), sh), V.v2_y(w)})

def uw_end(r: List<&2, TP>, +g: GS, +prev: V.Vec2) -> V.Vec2:
  match r:
    case []: prev
    case +h <> t: uw_end(t, g, uw_next(g, prev, g_uv(g, tp_p(h))))

def r_wrap(+r: List<&2, TP>, +g: GS) -> F64:
  +w0 = g_uv(g, tp_p(tp0(r)))
  +we = uw_next(g, uw_end(r, g, w0), w0)
  F64.sub(V.v2_x(we), V.v2_x(w0))

def rs_at(rs: List<&2, List<&2, TP>>, +i: Nat) -> List<&2, TP>:
  match rs:
    case []: []
    case +h <> t:
      match i:
        case 0n: h
        case 1n+(+j): rs_at(t, j)

def wr_sel(rs: List<&2, List<&2, TP>>, +g: GS, +want: Bool) -> List<&2, List<&2, TP>>:
  match rs:
    case []: []
    case +r <> t:
      +w = F64.is_lt(KS.pi(), F64.abs(r_wrap(r, g)))
      +rest = wr_sel(t, g, want)
      Bool.pick(List<&2, List<&2, TP>>, Bool.xor(w, want), rest, r <> rest)

def band_of(+g: GS, +rs: List<&2, List<&2, TP>>) -> Bool:
  +sel = wv_sel(rw_wraps(rw_rings(rs, g), g))
  +d = r_wrap_w([], g)
  +a = wv_at(sel, 0n, d)
  +b = wv_at(sel, 1n, d)
  Bool.and(Bool.and(gs_pu(g), Nat.is_eq(List.length(&2, F64, sel), 2n)), F64.is_lt(F64.mul(a, b), 0.0f64))

def near_j(r: List<&2, TP>, +g: GS, +u0: F64, +i: Nat, +bi: Nat, +bd: F64) -> Nat:
  match r:
    case []: bi
    case +h <> t:
      +d = F64.abs(KS.ang_diff(u0, V.v2_x(g_uv(g, tp_p(h)))))
      near_j(t, g, u0, Nat.add(i, 1n), Bool.pick(Nat, F64.is_lt(d, bd), i, bi), F64.min(d, bd))

def tp_take(r: List<&2, TP>, +n: Nat) -> List<&2, TP>:
  match r:
    case []: []
    case +h <> t:
      match n:
        case 0n: []
        case 1n+(+m): h <> tp_take(t, m)

def tp_drop(r: List<&2, TP>, +n: Nat) -> List<&2, TP>:
  match r:
    case []: []
    case +h <> +t:
      match n:
        case 0n: h <> t
        case 1n+(+m): tp_drop(t, m)

def bd_ring(+rs: List<&2, List<&2, TP>>, +g: GS) -> List<&2, TP>:
  +ra = rs_at(rs, 0n)
  +rb = rs_at(rs, 1n)
  +a0 = tp0(ra)
  +j = near_j(rb, g, V.v2_x(g_uv(g, tp_p(a0))), 0n, 0n, F64.div(1.0f64, 0.0f64))
  +rb2 = List.append(&2, TP, tp_drop(rb, j), tp_take(rb, j))
  List.append(&2, TP, ra, a0 <> List.append(&2, TP, rb2, [tp0(rb2)]))

type GD is Data:
  GD{ u0: F64, v0: F64, du: F64, dv: F64, nu: Nat, nv: Nat, mg: F64 }
  GG{ us: B.Tb<&2, F64>, vs: B.Tb<&2, F64>, cu: B.Tb<&2, F64>, cv: B.Tb<&2, F64>, nu: Nat, nv: Nat }

type CR is Data:
  CR{ j: Nat, u: F64 }

type UP is Data:
  UP{ us: List<&2, F64>, par: Bool }

type ED is Data:
  ED{ a: Nat, b: Nat }

type LV is Data:
  LV{ ns: List<&2, Nat>, vis: B.Tb<&2, Bool> }

type DR is Data:
  DR{ ts: List<&2, Tri>, gt: List<&2, Tri>, vs: List<&2, VX>, ok: Bool }

type HA is Data:
  HA{ h: List<&2, QP>, k: Nat }

def f_inf() -> F64:
  F64.div(1.0f64, 0.0f64)

def f_tr(+x: F64) -> Nat:
  U64.to_nat(F64.to_u64(F64.max(x, 0.0f64)))

def f_ceil(+x: F64) -> Nat:
  +t = f_tr(x)
  Bool.pick(Nat, F64.is_lt(nf(t), x), Nat.add(t, 1n), t)

def tl_an(+tol: TL) -> F64:
  TL{ch, +ca, sd} = tol
  KS.fatan2(F64.sqrt(F64.max(0.0f64, F64.sub(1.0f64, F64.mul(ca, ca)))), ca)

def tl_ch(+tol: TL) -> F64:
  TL{+ch, ca, sd} = tol
  ch

def gs_isst(+g: GS) -> Bool:
  match g:
    case GS{sf, ur, vr, pu, pv}: False{}
    case GS_st{sf, c, e1, e2}: True{}
    case GS_eq{sf, c, e1, e2}: False{}

def gs_iseq(+g: GS) -> Bool:
  match g:
    case GS{sf, ur, vr, pu, pv}: False{}
    case GS_st{sf, c, e1, e2}: False{}
    case GS_eq{sf, c, e1, e2}: True{}

def dx_wq(+sf: KS.SF) -> EA.Wq:
  +k = KS.sf_kind(sf)
  +r = F64.abs(KS.sf_r(sf))
  +r2 = F64.abs(KS.sf_r2(sf))
  Bool.pick(EA.Wq, U64.is_eq(k, 2u64), EA.Wq{r, 0.0f64, 0.0f64, 0.0f64},
    Bool.pick(EA.Wq, U64.is_eq(k, 3u64), EA.Wq{0.0f64, r, 0.0f64, 0.0f64},
      Bool.pick(EA.Wq, U64.is_eq(k, 4u64), EA.Wq{r, 0.0f64, 0.0f64, r},
        Bool.pick(EA.Wq, U64.is_eq(k, 5u64), EA.Wq{F64.add(r, r2), 0.0f64, F64.mul(2.0f64, r2), r2}, EA.Wq{0.0f64, 0.0f64, 0.0f64, 0.0f64}))))

def dx_steps(+sf: KS.SF, +g: GS, +tol: TL) -> V.Vec2:
  +k = KS.sf_kind(sf)
  +an = tl_an(tol)
  +ch = F64.mul(0.25f64, tl_ch(tol))
  +r = F64.abs(KS.sf_r(sf))
  +r2 = F64.abs(KS.sf_r2(sf))
  +st = F64.min(F64.mul(0.5f64, an), F64.sqrt(F64.div(ch, F64.mul(2.0f64, r))))
  +sa = F64.min(an, F64.sqrt(F64.div(F64.mul(2.0f64, ch), r)))
  Bool.pick(V.Vec2, U64.is_eq(k, 5u64), V.V2{F64.min(an, F64.sqrt(F64.div(F64.mul(2.0f64, ch), F64.add(r, r2)))), F64.min(an, F64.sqrt(F64.div(F64.mul(2.0f64, ch), r2)))},
    Bool.pick(V.Vec2, U64.is_eq(k, 4u64), Bool.pick(V.Vec2, gs_isst(g), V.V2{st, st}, Bool.pick(V.Vec2, gs_iseq(g), V.V2{sa, sa}, V.V2{sa, F64.mul(r, sa)})), V.V2{f_inf(), f_inf()}))

type I3 is Data:
  I3{ x: IV.I, y: IV.I, z: IV.I }

def i3p(+p: V.Point) -> I3:
  I3{IV.ipt(V.pt_x(p)), IV.ipt(V.pt_y(p)), IV.ipt(V.pt_z(p))}

def i3d(+d: V.Dir) -> I3:
  I3{IV.ipt(V.dr_x(d)), IV.ipt(V.dr_y(d)), IV.ipt(V.dr_z(d))}

def i3sub(+a: I3, +b: I3) -> I3:
  I3{+ax, +ay, +az} = a
  I3{+bx, +by, +bz} = b
  I3{IV.isub(ax, bx), IV.isub(ay, by), IV.isub(az, bz)}

def i3dot(+a: I3, +b: I3) -> IV.I:
  I3{+ax, +ay, +az} = a
  I3{+bx, +by, +bz} = b
  IV.iadd(IV.iadd(IV.imul(ax, bx), IV.imul(ay, by)), IV.imul(az, bz))

def i3cross(+a: I3, +b: I3) -> I3:
  I3{+ax, +ay, +az} = a
  I3{+bx, +by, +bz} = b
  I3{IV.isub(IV.imul(ay, bz), IV.imul(az, by)), IV.isub(IV.imul(az, bx), IV.imul(ax, bz)), IV.isub(IV.imul(ax, by), IV.imul(ay, bx))}

def iabs_hi(+a: IV.I) -> F64:
  F64.max(F64.abs(IV.i_lo(a)), F64.abs(IV.i_hi(a)))

def imx(+a: IV.I, +b: IV.I) -> IV.I:
  IV.I{F64.max(IV.i_lo(a), IV.i_lo(b)), F64.max(IV.i_hi(a), IV.i_hi(b))}

def ct_off(+k: U64, +sf: KS.SF, +p: V.Point) -> F64:
  +w = i3sub(i3p(p), i3p(KS.sf_o(sf)))
  +ax = i3d(KS.sf_a(sf))
  +h = i3dot(w, ax)
  +ww = i3dot(w, w)
  +rho = IV.isqrt(IV.isub(ww, IV.isq(h)))
  +r = IV.ipt(F64.abs(KS.sf_r(sf)))
  +r2 = IV.ipt(F64.abs(KS.sf_r2(sf)))
  Bool.pick(F64, U64.is_eq(k, 1u64), iabs_hi(h),
    Bool.pick(F64, U64.is_eq(k, 2u64), iabs_hi(IV.isub(rho, r)),
      Bool.pick(F64, U64.is_eq(k, 3u64), iabs_hi(IV.isub(rho, IV.imul(r, IV.ipt(iabs_hi(h))))),
        Bool.pick(F64, U64.is_eq(k, 4u64), iabs_hi(IV.isub(IV.isqrt(ww), r)),
          iabs_hi(IV.isub(IV.isqrt(IV.iadd(IV.isq(IV.isub(rho, r)), IV.isq(h))), r2))))))

def ct_sph(+r: F64, +a: V.Point, +b: V.Point, +c: V.Point) -> F64:
  +pa = i3p(a)
  +pb = i3p(b)
  +pc = i3p(c)
  +la = i3dot(i3sub(pb, pc), i3sub(pb, pc))
  +lb = i3dot(i3sub(pc, pa), i3sub(pc, pa))
  +lc = i3dot(i3sub(pa, pb), i3sub(pa, pb))
  +cr = i3cross(i3sub(pb, pa), i3sub(pc, pa))
  +cr2 = i3dot(cr, cr)
  +lm = imx(la, imx(lb, lc))
  +obt = F64.is_lt(IV.i_hi(IV.isub(IV.iadd(IV.iadd(la, lb), lc), lm)), IV.i_lo(lm))
  +m2 = Bool.pick(IV.I, obt, IV.iscale(lm, 0.25f64), IV.idiv(IV.imul(IV.imul(la, lb), lc), IV.iscale(cr2, 4.0f64)))
  +ir = IV.ipt(r)
  +x = IV.i_hi(IV.idiv(m2, IV.iadd(ir, IV.isqrt(IV.isub(IV.isq(ir), m2)))))
  Bool.pick(F64, F64.is_eq(x, x), x, f_inf())

def tl_sd(+tol: TL) -> Bool:
  TL{ch, ca, +sd} = tol
  sd

def tl_off(+tol: TL) -> TL:
  TL{+ch, +ca, sd} = tol
  TL{ch, ca, False{}}

def tl_c2(+tol: TL) -> F64:
  TL{ch, +ca, sd} = tol
  ca

def ct_tri(+k: U64, +sf: KS.SF, +a: VX, +b: VX, +c: VX) -> F64:
  +du = IV.isub(IV.ipt(F64.max(vx_u(a), F64.max(vx_u(b), vx_u(c)))), IV.ipt(F64.min(vx_u(a), F64.min(vx_u(b), vx_u(c)))))
  +dc = IV.ipt(IV.up(cone_du(sf, a, b, c, IV.i_hi(du))))
  +dv = IV.isub(IV.ipt(F64.max(vx_v(a), F64.max(vx_v(b), vx_v(c)))), IV.ipt(F64.min(vx_v(a), F64.min(vx_v(b), vx_v(c)))))
  +vm = F64.max(F64.abs(vx_v(a)), F64.max(F64.abs(vx_v(b)), F64.abs(vx_v(c))))
  +r = IV.ipt(F64.abs(KS.sf_r(sf)))
  +r2 = IV.ipt(F64.abs(KS.sf_r2(sf)))
  +wide = F64.is_le(KS.pi(), IV.i_hi(du))
  +flat = F64.is_le(KS.dlen(KS.cross(KS.psub(vx_p(b), vx_p(a)), KS.psub(vx_p(c), vx_p(a)))), 4.0e-12f64)
  +rul = IV.i_hi(IV.iscale(IV.imul(r, IV.isq(du)), 0.125f64))
  +con = IV.i_hi(IV.iscale(IV.imul(IV.imul(r, IV.ipt(vm)), IV.isq(dc)), 0.125f64))
  +tor = IV.i_hi(IV.iscale(IV.iadd(IV.iadd(IV.imul(IV.iadd(r, r2), IV.isq(du)), IV.imul(IV.iscale(r2, 2.0f64), IV.imul(du, dv))), IV.imul(r2, IV.isq(dv))), 0.125f64))
  +off = F64.max(ct_off(k, sf, vx_p(a)), F64.max(ct_off(k, sf, vx_p(b)), ct_off(k, sf, vx_p(c))))
  +x = Bool.pick(F64, flat, Bool.pick(F64, pinched(k, sf, a, b, c), 0.0f64, f_inf()), Bool.pick(F64, U64.is_eq(k, 1u64), 0.0f64,
    Bool.pick(F64, U64.is_eq(k, 2u64), Bool.pick(F64, wide, f_inf(), rul),
      Bool.pick(F64, U64.is_eq(k, 3u64), Bool.pick(F64, F64.is_le(KS.pi(), IV.i_hi(dc)), f_inf(), con),
        Bool.pick(F64, U64.is_eq(k, 4u64), ct_sph(F64.abs(KS.sf_r(sf)), vx_p(a), vx_p(b), vx_p(c)),
          Bool.pick(F64, U64.is_eq(k, 5u64), tor, f_inf()))))))
  IV.up(F64.add(x, off))

type CT is Data:
  CT{ ch: F64, cs: F64 }

def ct_ch(+x: CT) -> F64:
  CT{+ch, cs} = x
  ch

def ct_mc(+x: CT) -> F64:
  CT{ch, +cs} = x
  cs

type CtV is Data:
  CtV{ t: F64, c: F64 }

type CtJ is Data:
  CtJ{ a: VX, b: VX, c: VX }

type CtC is Data:
  CtC{ k: U64, sf: KS.SF }

def cj_job(x: CtC, j: CtJ) -> CtV:
  CtC{+k, +sf} = x
  CtJ{+a, +b, +c} = j
  CtV{ct_tri(k, sf, a, b, c), ct_cs(k, sf, a, b, c)}

def cv_fold(xs: List<&2, CtV>, +acc: CT) -> CT:
  match xs:
    case []: acc
    case x <> t:
      CtV{+tv, +cv} = x
      CT{+ch, +cs} = acc
      cv_fold(t, CT{F64.max(ch, tv), F64.min(cs, cv)})

def cj_step(gv: VX3, acc: List<&2, CtJ>) -> Array<VX> & List<&2, CtJ>:
  VX3{vt2, +va, +vb, +vc} = gv
  (vt2, CtJ{va, vb, vc} <> acc)

def cj_loop(ts: List<&2, Tri>, st: Array<VX> & List<&2, CtJ>) -> Array<VX> & List<&2, CtJ>:
  match ts:
    case []: st
    case +t <> r:
      Tri{+a, +b, +c} = t
      (vt, acc) = st
      cj_loop(r, cj_step(vx_get3(vt, a, b, c), acc))

def ct_fin(r: Array<VX> & List<&2, CtJ>, +k: U64, +sf: KS.SF, +acc: CT) -> Array<VX> & CT:
  (vt, js) = r
  +xs = List.reverse(&2, CtJ, js)
  (vt, cv_fold(B.pmap_g(~CtJ, ~CtC, ~CtV, ~cj_job, gr_of(B.ulen(CtJ, xs)), CtC{k, sf}, xs), acc))

def ct_go(ts: List<&2, Tri>, +k: U64, +sf: KS.SF, vt: Array<VX>, +acc: CT) -> Array<VX> & CT:
  ct_fin(cj_loop(ts, (vt, [])), k, sf, acc)

type CtJG is Data:
  CtJG{ ia: Nat, ib: Nat, ic: Nat, a: VX, b: VX, c: VX }

type CtCG is Data:
  CtCG{ k: U64, sf: KS.SF, gb: ByteBuf }

def cj_job_g(x: CtCG, j: CtJG) -> CtV:
  CtCG{+k, +sf, +gb} = x
  CtJG{+ia, +ib, +ic, +a, +b, +c} = j
  CtV{ct_tri(k, sf, a, b, c), ct_cs_g(k, gb, ia, ib, ic, a, b, c)}

def cj_step_g(gv: VX3, +ia: Nat, +ib: Nat, +ic: Nat, acc: List<&2, CtJG>) -> Array<VX> & List<&2, CtJG>:
  VX3{vt2, +va, +vb, +vc} = gv
  (vt2, CtJG{ia, ib, ic, va, vb, vc} <> acc)

def cj_loop_g(ts: List<&2, Tri>, st: Array<VX> & List<&2, CtJG>) -> Array<VX> & List<&2, CtJG>:
  match ts:
    case []: st
    case +t <> r:
      Tri{+a, +b, +c} = t
      (vt, acc) = st
      cj_loop_g(r, cj_step_g(vx_get3(vt, a, b, c), a, b, c, acc))

def ct_fin_g(r: Array<VX> & List<&2, CtJG>, +k: U64, +sf: KS.SF, +gb: ByteBuf, +acc: CT) -> Array<VX> & CT:
  (vt, js) = r
  +xs = List.reverse(&2, CtJG, js)
  (vt, cv_fold(B.pmap_g(~CtJG, ~CtCG, ~CtV, ~cj_job_g, gr_of(B.ulen(CtJG, xs)), CtCG{k, sf, gb}, xs), acc))

def ct_go_g(ts: List<&2, Tri>, +k: U64, +sf: KS.SF, +gb: ByteBuf, vt: Array<VX>, +acc: CT) -> Array<VX> & CT:
  ct_fin_g(cj_loop_g(ts, (vt, [])), k, sf, gb, acc)

def cq_ts(+c: EA.CQ) -> List<&2, Tri>:
  EA.CQ{+ts, ok} = c
  of_ea(ts)

def cq_ok(+c: EA.CQ) -> Bool:
  EA.CQ{ts, +ok} = c
  ok

def q_bb(r: List<&2, QP>, +acc: List<&2, F64>) -> List<&2, F64>:
  match r:
    case []: acc
    case +q <> t: q_bb(t, [F64.min(EA.f4(acc, 0n), qx(q)), F64.max(EA.f4(acc, 1n), qx(q)), F64.min(EA.f4(acc, 2n), qy(q)), F64.max(EA.f4(acc, 3n), qy(q))])

def qs_bb(rs: List<&2, List<&2, QP>>, +acc: List<&2, F64>) -> List<&2, F64>:
  match rs:
    case []: acc
    case +r <> t: qs_bb(t, q_bb(r, acc))

def gd_of(+bb: List<&2, F64>, +st: V.Vec2, +mg: F64) -> GD:
  +w = F64.sub(EA.f4(bb, 1n), EA.f4(bb, 0n))
  +h = F64.sub(EA.f4(bb, 3n), EA.f4(bb, 2n))
  +nu = Nat.max(1n, f_ceil(F64.div(w, V.v2_x(st))))
  +nv = Nat.max(1n, f_ceil(F64.div(h, V.v2_y(st))))
  +du = F64.div(w, nf(nu))
  +dv = F64.div(h, nf(nv))
  GD{F64.add(EA.f4(bb, 0n), F64.mul(0.5f64, du)), F64.add(EA.f4(bb, 2n), F64.mul(0.5f64, dv)), du, dv, Nat.max(1n, Nat.sub(nu, 1n)), Nat.max(1n, Nat.sub(nv, 1n)), mg}

def gd_nu(+g: GD) -> Nat:
  match g:
    case GD{u0, v0, du, dv, +nu, nv, mg}: nu
    case GG{us, vs, cu, cv, +nu, nv}: nu

def gd_nv(+g: GD) -> Nat:
  match g:
    case GD{u0, v0, du, dv, nu, +nv, mg}: nv
    case GG{us, vs, cu, cv, nu, +nv}: nv

def bs_go(fuel: Nat, go: Bool, +t: B.Tb<&2, F64>, +x: F64, +lo: Nat, +hi: Nat) -> Nat:
  match fuel go:
    case 0n _: lo
    case 1n++f False{}: lo
    case 1n++f True{}:
      +mid = Nat.div(Nat.add(lo, hi), 2n)
      +lt = F64.is_lt(B.tb_get(F64, t, U32.from_nat(mid)), x)
      +nlo = Bool.pick(Nat, lt, Nat.add(mid, 1n), lo)
      +nhi = Bool.pick(Nat, lt, hi, mid)
      bs_go(f, Nat.is_lt(nlo, nhi), t, x, nlo, nhi)

def bs_lt(+t: B.Tb<&2, F64>, +n: Nat, +x: F64) -> Nat:
  bs_go(64n, Nat.is_lt(0n, n), t, x, 0n, n)

def gg_ci(+t: B.Tb<&2, F64>, +n: Nat, +x: F64) -> Nat:
  Nat.min(Nat.sub(n, 1n), Nat.sub(bs_lt(t, Nat.add(n, 1n), x), 1n))

def gd_cil(+g: GD, +x: F64) -> Nat:
  match g:
    case GD{+u0, v0, +du, dv, +nu, nv, +mg}: Nat.min(Nat.sub(nu, 1n), f_tr(F64.div(F64.sub(F64.sub(x, F64.mul(mg, du)), u0), du)))
    case GG{+us, vs, cu, cv, +nu, nv}: Nat.sub(gg_ci(us, nu, x), 1n)

def gd_cih(+g: GD, +x: F64) -> Nat:
  match g:
    case GD{+u0, v0, +du, dv, +nu, nv, +mg}: Nat.min(Nat.sub(nu, 1n), f_tr(F64.div(F64.sub(F64.add(x, F64.mul(mg, du)), u0), du)))
    case GG{+us, vs, cu, cv, +nu, nv}: Nat.min(Nat.sub(nu, 1n), Nat.add(gg_ci(us, nu, x), 1n))

def gd_cjl(+g: GD, +y: F64) -> Nat:
  match g:
    case GD{u0, +v0, du, +dv, nu, +nv, +mg}: Nat.min(Nat.sub(nv, 1n), f_tr(F64.div(F64.sub(F64.sub(y, F64.mul(mg, dv)), v0), dv)))
    case GG{us, +vs, cu, cv, nu, +nv}: Nat.sub(gg_ci(vs, nv, y), 1n)

def gd_cjh(+g: GD, +y: F64) -> Nat:
  match g:
    case GD{u0, +v0, du, +dv, nu, +nv, +mg}: Nat.min(Nat.sub(nv, 1n), f_tr(F64.div(F64.sub(F64.add(y, F64.mul(mg, dv)), v0), dv)))
    case GG{us, +vs, cu, cv, nu, +nv}: Nat.min(Nat.sub(nv, 1n), Nat.add(gg_ci(vs, nv, y), 1n))

def gd_uc(+g: GD, +i: Nat) -> F64:
  match g:
    case GD{+u0, v0, +du, dv, nu, nv, mg}: F64.add(u0, F64.mul(F64.add(nf(i), 0.5f64), du))
    case GG{us, vs, +cu, cv, nu, nv}: B.tb_get(F64, cu, U32.from_nat(i))

def gd_vc(+g: GD, +j: Nat) -> F64:
  match g:
    case GD{u0, +v0, du, +dv, nu, nv, mg}: F64.add(v0, F64.mul(F64.add(nf(j), 0.5f64), dv))
    case GG{us, vs, cu, +cv, nu, nv}: B.tb_get(F64, cv, U32.from_nat(j))

def gd_vlo(+g: GD, +y: F64) -> Nat:
  match g:
    case GD{u0, +v0, du, +dv, nu, +nv, mg}: Nat.min(nv, f_ceil(F64.sub(F64.div(F64.sub(y, v0), dv), 0.5f64)))
    case GG{us, vs, cu, +cv, nu, +nv}: bs_lt(cv, nv, y)

def bl_row(n: Nat, +i: Nat, +j: Nat, +nu: Nat, +t: B.Tb<&2, Bool>) -> B.Tb<&2, Bool>:
  match n:
    case 0n: t
    case 1n+m: bl_row(m, Nat.add(i, 1n), j, nu, B.tb_set(Bool, t, U32.from_nat(Nat.add(Nat.mul(j, nu), i)), True{}))

def bl_box(n: Nat, +i0: Nat, +w: Nat, +j: Nat, +nu: Nat, +t: B.Tb<&2, Bool>) -> B.Tb<&2, Bool>:
  match n:
    case 0n: t
    case 1n+m: bl_box(m, i0, w, Nat.add(j, 1n), nu, bl_row(w, i0, j, nu, t))

def bl_seg(+g: GD, +a: QP, +b: QP, +t: B.Tb<&2, Bool>) -> B.Tb<&2, Bool>:
  +i0 = gd_cil(g, F64.min(qx(a), qx(b)))
  +i1 = gd_cih(g, F64.max(qx(a), qx(b)))
  +j0 = gd_cjl(g, F64.min(qy(a), qy(b)))
  +j1 = gd_cjh(g, F64.max(qy(a), qy(b)))
  bl_box(Nat.add(Nat.sub(j1, j0), 1n), i0, Nat.add(Nat.sub(i1, i0), 1n), j0, gd_nu(g), t)

def bl_ring(r: List<&2, QP>, +first: QP, +g: GD, +t: B.Tb<&2, Bool>) -> B.Tb<&2, Bool>:
  match r:
    case []: t
    case +a <> u:
      match u:
        case []: bl_seg(g, a, first, t)
        case +b <> w: bl_ring(b <> w, first, g, bl_seg(g, a, b, t))

def q_hd(r: List<&2, QP>) -> QP:
  match r:
    case []: QP{0n, 0.0f64, 0.0f64}
    case +q <> t: q

def bl_rings(rs: List<&2, List<&2, QP>>, +g: GD, +t: B.Tb<&2, Bool>) -> B.Tb<&2, Bool>:
  match rs:
    case []: t
    case +r <> u: bl_rings(u, g, bl_ring(r, q_hd(r), g, t))

def cr_rows(n: Nat, +j: Nat, +a: QP, +b: QP, +g: GD) -> List<&2, CR>:
  match n:
    case 0n: []
    case 1n+m:
      +vc = gd_vc(g, j)
      +uc = F64.add(qx(a), F64.div(F64.mul(F64.sub(vc, qy(a)), F64.sub(qx(b), qx(a))), F64.sub(qy(b), qy(a))))
      CR{j, uc} <> cr_rows(m, Nat.add(j, 1n), a, b, g)

def cr_seg(+g: GD, +a: QP, +b: QP) -> List<&2, CR>:
  +lo = gd_vlo(g, F64.min(qy(a), qy(b)))
  +hi = gd_vlo(g, F64.max(qy(a), qy(b)))
  cr_rows(Nat.sub(hi, lo), lo, a, b, g)

def cr_ring(r: List<&2, QP>, +first: QP, +g: GD) -> List<&2, CR>:
  match r:
    case []: []
    case +a <> u:
      match u:
        case []: cr_seg(g, a, first)
        case +b <> w: List.append(&2, CR, cr_seg(g, a, b), cr_ring(b <> w, first, g))

def cr_rings(rs: List<&2, List<&2, QP>>, +g: GD) -> List<&2, CR>:
  match rs:
    case []: []
    case +r <> u: List.append(&2, CR, cr_ring(r, q_hd(r), g), cr_rings(u, g))

def cr_cmp_go(+a: CR, +b: CR) -> B.Sgn:
  CR{+ja, +ua} = a
  CR{+jb, +ub} = b
  B.sgn_pick(Bool.or(Nat.is_lt(ja, jb), Bool.and(Nat.is_eq(ja, jb), F64.is_lt(ua, ub))), Bool.or(Nat.is_lt(jb, ja), Bool.and(Nat.is_eq(ja, jb), F64.is_lt(ub, ua))))

def cr_cmp(a: CR, b: CR) -> B.Sgn:
  cr_cmp_go(a, b)

def so_cr(s: B.So<&2, CR>) -> List<&2, CR>:
  B.So{ok, xs} = s
  xs

def cr_j(+x: CR) -> Nat:
  CR{+j, u} = x
  j

def cr_u(+x: CR) -> F64:
  CR{j, +u} = x
  u

def cr_hj(xs: List<&2, CR>) -> Nat:
  match xs:
    case []: 0n
    case +x <> t: Nat.add(cr_j(x), 1n)

def row_us(f: Nat, go: Bool, xs: List<&2, CR>, +j: Nat) -> List<&2, F64>:
  match f:
    case 0n: []
    case 1n+(+m):
      match go:
        case False{}: []
        case True{}:
          match xs:
            case []: []
            case +x <> +t: cr_u(x) <> row_us(m, Nat.is_eq(cr_hj(t), Nat.add(j, 1n)), t, j)

def row_rest(f: Nat, go: Bool, xs: List<&2, CR>, +j: Nat) -> List<&2, CR>:
  match f:
    case 0n: xs
    case 1n+(+m):
      match go:
        case False{}: xs
        case True{}:
          match xs:
            case []: []
            case +x <> +t: row_rest(m, Nat.is_eq(cr_hj(t), Nat.add(j, 1n)), t, j)

def f_hd(xs: List<&2, F64>) -> F64:
  match xs:
    case []: f_inf()
    case +x <> t: x

def up_drop(f: Nat, go: Bool, us: List<&2, F64>, +x: F64, +par: Bool) -> UP:
  match f:
    case 0n: UP{us, par}
    case 1n+(+m):
      match go:
        case False{}: UP{us, par}
        case True{}:
          match us:
            case []: UP{[], par}
            case +h <> +t: up_drop(m, F64.is_lt(f_hd(t), x), t, x, Bool.not(par))

def up_us(+x: UP) -> List<&2, F64>:
  UP{+us, par} = x
  us

def up_par(+x: UP) -> Bool:
  UP{us, +par} = x
  par

def rf_go(n: Nat, +i: Nat, +us: List<&2, F64>, +par: Bool, +g: GD) -> List<&2, Bool>:
  match n:
    case 0n: []
    case 1n+m:
      +uc = gd_uc(g, i)
      +r = up_drop(List.length(&2, F64, us), F64.is_lt(f_hd(us), uc), us, uc, par)
      up_par(r) <> rf_go(m, Nat.add(i, 1n), up_us(r), up_par(r), g)

def ins_rows(n: Nat, +j: Nat, +xs: List<&2, CR>, +g: GD) -> List<&2, List<&2, Bool>>:
  match n:
    case 0n: []
    case 1n+m:
      +go = Nat.is_eq(cr_hj(xs), Nat.add(j, 1n))
      +f = List.length(&2, CR, xs)
      rf_go(gd_nu(g), 0n, row_us(f, go, xs, j), False{}, g) <> ins_rows(m, Nat.add(j, 1n), row_rest(f, go, xs, j), g)

def cell_and(xs: List<&2, Bool>, +i: Nat, +bl: B.Tb<&2, Bool>) -> List<&2, Bool>:
  match xs:
    case []: []
    case +x <> t: Bool.and(x, Bool.not(B.tb_get(Bool, bl, U32.from_nat(i)))) <> cell_and(t, Nat.add(i, 1n), bl)

def rows_and(rs: List<&2, List<&2, Bool>>, +i: Nat, +nu: Nat, +bl: B.Tb<&2, Bool>) -> List<&2, List<&2, Bool>>:
  match rs:
    case []: []
    case +r <> t: cell_and(r, i, bl) <> rows_and(t, Nat.add(i, nu), nu, bl)

def fx_go(prev: List<&2, Bool>, cur: List<&2, Bool>, +a: Bool, +cp: Bool) -> List<&2, Bool>:
  match prev:
    case []: [cp]
    case +b <> pt:
      match cur:
        case []: [cp]
        case +d <> ct:
          +c1 = Bool.and(Bool.and(a, d), Bool.and(Bool.not(b), Bool.not(cp)))
          +c2 = Bool.and(Bool.and(b, cp), Bool.and(Bool.not(a), Bool.not(d)))
          Bool.and(cp, Bool.not(c2)) <> fx_go(pt, ct, b, Bool.and(d, Bool.not(c1)))

def bl_hd(xs: List<&2, Bool>) -> Bool:
  match xs:
    case []: False{}
    case +x <> t: x

def bl_tl(xs: List<&2, Bool>) -> List<&2, Bool>:
  match xs:
    case []: []
    case x <> +t: t

def fx_rows(rs: List<&2, List<&2, Bool>>, +prev: List<&2, Bool>) -> List<&2, List<&2, Bool>>:
  match rs:
    case []: []
    case +r <> t:
      +f = fx_go(bl_tl(prev), bl_tl(r), bl_hd(prev), bl_hd(r))
      f <> fx_rows(t, f)

def rows_rev(rs: List<&2, List<&2, Bool>>, +acc: List<&2, List<&2, Bool>>) -> List<&2, List<&2, Bool>>:
  match rs:
    case []: acc
    case +r <> t: rows_rev(t, r <> acc)

def rows_cat_go(rs: List<&2, List<&2, Bool>>, +acc: List<&2, Bool>) -> List<&2, Bool>:
  match rs:
    case []: acc
    case +r <> t: rows_cat_go(t, List.append(&2, Bool, r, acc))

def rows_cat(+rs: List<&2, List<&2, Bool>>) -> List<&2, Bool>:
  rows_cat_go(rows_rev(rs, []), [])

def fx_all(+rs: List<&2, List<&2, Bool>>, +nu: Nat) -> List<&2, Bool>:
  rows_cat(fx_rows(rs, EA.rep_b(nu, False{})))

def cin(+c: B.Tb<&2, Bool>, +nu: Nat, +nv: Nat, +i: Nat, +j: Nat, +ok: Bool) -> Bool:
  Bool.and(ok, Bool.and(Bool.and(Nat.is_lt(i, nu), Nat.is_lt(j, nv)), B.tb_get(Bool, c, U32.from_nat(Nat.add(Nat.mul(j, nu), i)))))

def nd(+nu: Nat, +i: Nat, +j: Nat) -> Nat:
  Nat.add(Nat.mul(j, Nat.add(nu, 1n)), i)

def ed_if(+on: Bool, +a: Nat, +b: Nat, +acc: List<&2, ED>) -> List<&2, ED>:
  Bool.pick(List<&2, ED>, on, ED{a, b} <> acc, acc)

def c_edges(+c: B.Tb<&2, Bool>, +nu: Nat, +nv: Nat, +i: Nat, +j: Nat, +acc: List<&2, ED>) -> List<&2, ED>:
  +up = Nat.is_lt(0n, j)
  +lf = Nat.is_lt(0n, i)
  +b0 = Bool.not(cin(c, nu, nv, i, Nat.sub(j, 1n), up))
  +r0 = Bool.not(cin(c, nu, nv, Nat.add(i, 1n), j, True{}))
  +t0 = Bool.not(cin(c, nu, nv, i, Nat.add(j, 1n), True{}))
  +l0 = Bool.not(cin(c, nu, nv, Nat.sub(i, 1n), j, lf))
  ed_if(b0, nd(nu, i, j), nd(nu, Nat.add(i, 1n), j), ed_if(r0, nd(nu, Nat.add(i, 1n), j), nd(nu, Nat.add(i, 1n), Nat.add(j, 1n)),
    ed_if(t0, nd(nu, Nat.add(i, 1n), Nat.add(j, 1n)), nd(nu, i, Nat.add(j, 1n)), ed_if(l0, nd(nu, i, Nat.add(j, 1n)), nd(nu, i, j), acc))))

def c_tris(+nu: Nat, +i: Nat, +j: Nat, +acc: List<&2, Tri>) -> List<&2, Tri>:
  +a = nd(nu, i, j)
  +b = nd(nu, Nat.add(i, 1n), j)
  +c = nd(nu, Nat.add(i, 1n), Nat.add(j, 1n))
  +d = nd(nu, i, Nat.add(j, 1n))
  Tri{a, b, c} <> Tri{a, c, d} <> acc

type CG is Data:
  CG{ es: List<&2, ED>, ts: List<&2, Tri> }

def cg_go(xs: List<&2, Bool>, +k: Nat, +c: B.Tb<&2, Bool>, +nu: Nat, +nv: Nat, +acc: CG) -> CG:
  match xs:
    case []: acc
    case +x <> t:
      CG{+es, +ts} = acc
      +i = Nat.mod(k, nu)
      +j = Nat.div(k, nu)
      cg_go(t, Nat.add(k, 1n), c, nu, nv, Bool.pick(CG, x, CG{c_edges(c, nu, nv, i, j, es), c_tris(nu, i, j, ts)}, CG{es, ts}))

def nx_set(es: List<&2, ED>, +t: B.Tb<&2, Nat>) -> B.Tb<&2, Nat>:
  match es:
    case []: t
    case +e <> r:
      ED{+a, +b} = e
      nx_set(r, B.tb_set(Nat, t, U32.from_nat(a), b))

def follow(f: Nat, done: Bool, +cur: Nat, +s: Nat, +nx: B.Tb<&2, Nat>, +vis: B.Tb<&2, Bool>, +acc: List<&2, Nat>) -> LV:
  match f:
    case 0n: LV{acc, vis}
    case 1n+m:
      match done:
        case True{}: LV{acc, vis}
        case False{}:
          +nxt = B.tb_get(Nat, nx, U32.from_nat(cur))
          follow(m, Nat.is_eq(nxt, s), nxt, s, nx, B.tb_set(Bool, vis, U32.from_nat(cur), True{}), cur <> acc)

def lv_ns(+x: LV) -> List<&2, Nat>:
  LV{+ns, vis} = x
  ns

def lv_vis(+x: LV) -> B.Tb<&2, Bool>:
  LV{ns, +vis} = x
  vis

def lp_one(seen: Bool, +a: Nat, +f: Nat, +nx: B.Tb<&2, Nat>, +vis: B.Tb<&2, Bool>) -> LV:
  match seen:
    case True{}: LV{[], vis}
    case False{}: follow(f, False{}, a, a, nx, vis, [])

def lps_nrev(ls: List<&2, List<&2, Nat>>, +acc: List<&2, List<&2, Nat>>) -> List<&2, List<&2, Nat>>:
  match ls:
    case []: acc
    case +h <> t: lps_nrev(t, h <> acc)

def loops_go(es: List<&2, ED>, +f: Nat, +nx: B.Tb<&2, Nat>, +vis: B.Tb<&2, Bool>, +acc: List<&2, List<&2, Nat>>) -> List<&2, List<&2, Nat>>:
  match es:
    case []: lps_nrev(acc, [])
    case +e <> r:
      ED{+a, b} = e
      +lv = lp_one(B.tb_get(Bool, vis, U32.from_nat(a)), a, f, nx, vis)
      +ns = lv_ns(lv)
      +nacc = Bool.pick(List<&2, List<&2, Nat>>, Nat.is_eq(List.length(&2, Nat, ns), 0n), acc, n_rev(ns, []) <> acc)
      loops_go(r, f, nx, lv_vis(lv), nacc)

def loops(es: List<&2, ED>, +f: Nat, +nx: B.Tb<&2, Nat>, +vis: B.Tb<&2, Bool>) -> List<&2, List<&2, Nat>>:
  loops_go(es, f, nx, vis, [])

def cg_es(+c: CG) -> List<&2, ED>:
  CG{+es, ts} = c
  es

def cg_ts(+c: CG) -> List<&2, Tri>:
  CG{es, +ts} = c
  ts

def used_set(ts: List<&2, Tri>, +u: B.Tb<&2, Bool>) -> B.Tb<&2, Bool>:
  match ts:
    case []: u
    case +t <> r:
      Tri{+a, +b, +c} = t
      used_set(r, B.tb_set(Bool, B.tb_set(Bool, B.tb_set(Bool, u, U32.from_nat(a), True{}), U32.from_nat(b), True{}), U32.from_nat(c), True{}))

def ids_go(n: Nat, +k: Nat, +c: Nat, +used: B.Tb<&2, Bool>) -> List<&2, Nat>:
  match n:
    case 0n: []
    case 1n+m:
      +on = B.tb_get(Bool, used, U32.from_nat(k))
      Bool.pick(Nat, on, c, 0n) <> ids_go(m, Nat.add(k, 1n), Bool.pick(Nat, on, Nat.add(c, 1n), c), used)

def gd_u(+g: GD, +i: Nat) -> F64:
  match g:
    case GD{+u0, v0, +du, dv, nu, nv, mg}: F64.add(u0, F64.mul(nf(i), du))
    case GG{+us, vs, cu, cv, nu, nv}: B.tb_get(F64, us, U32.from_nat(i))

def gd_v(+g: GD, +j: Nat) -> F64:
  match g:
    case GD{u0, +v0, du, +dv, nu, nv, mg}: F64.add(v0, F64.mul(nf(j), dv))
    case GG{us, +vs, cu, cv, nu, nv}: B.tb_get(F64, vs, U32.from_nat(j))

def nd_vx(+g: GD, +gs: GS, +k: Nat) -> VX:
  +w = Nat.add(gd_nu(g), 1n)
  +u = gd_u(g, Nat.mod(k, w))
  +v = gd_v(g, Nat.div(k, w))
  VX{u, v, g_at(gs, u, v)}

def vs_pick(on: Bool, +g: GD, +gs: GS, +k: Nat, +rest: List<&2, VX>) -> List<&2, VX>:
  match on:
    case False{}: rest
    case True{}: nd_vx(g, gs, k) <> rest

def vs_go(n: Nat, +used: B.Tb<&2, Bool>, +g: GD, +gs: GS, +acc: List<&2, VX>) -> List<&2, VX>:
  match n:
    case 0n: acc
    case 1n+(+m): vs_go(m, used, g, gs, vs_pick(B.tb_get(Bool, used, U32.from_nat(m)), g, gs, m, acc))

def tri_map(ts: List<&2, Tri>, +cm: B.Tb<&2, Nat>) -> List<&2, Tri>:
  match ts:
    case []: []
    case +t <> r:
      Tri{+a, +b, +c} = t
      Tri{B.tb_get(Nat, cm, U32.from_nat(a)), B.tb_get(Nat, cm, U32.from_nat(b)), B.tb_get(Nat, cm, U32.from_nat(c))} <> tri_map(r, cm)

def lp_q(ns: List<&2, Nat>, +cm: B.Tb<&2, Nat>, +g: GD) -> List<&2, QP>:
  match ns:
    case []: []
    case +k <> t:
      +w = Nat.add(gd_nu(g), 1n)
      QP{B.tb_get(Nat, cm, U32.from_nat(k)), gd_u(g, Nat.mod(k, w)), gd_v(g, Nat.div(k, w))} <> lp_q(t, cm, g)

def lps_q(ls: List<&2, List<&2, Nat>>, +cm: B.Tb<&2, Nat>, +g: GD) -> List<&2, List<&2, QP>>:
  match ls:
    case []: []
    case +l <> t: lp_q(l, cm, g) <> lps_q(t, cm, g)

def ar_go(r: List<&2, QP>, +first: QP, +prev: QP, +acc: F64) -> F64:
  match r:
    case []: F64.add(acc, F64.sub(F64.mul(qx(prev), qy(first)), F64.mul(qx(first), qy(prev))))
    case +q <> t: ar_go(t, first, q, F64.add(acc, F64.sub(F64.mul(qx(prev), qy(q)), F64.mul(qx(q), qy(prev)))))

def q_area(+r: List<&2, QP>) -> F64:
  ar_go(r, q_hd(r), q_hd(r), 0.0f64)

def lps_sel(ls: List<&2, List<&2, QP>>, +pos: Bool) -> List<&2, List<&2, QP>>:
  match ls:
    case []: []
    case +l <> t:
      +rest = lps_sel(t, pos)
      Bool.pick(List<&2, List<&2, QP>>, Bool.xor(F64.is_lt(0.0f64, q_area(l)), pos), rest, q_rev(l, []) <> rest)

def pip_x(+a: QP, +b: QP, +x: F64, +y: F64) -> Bool:
  +st = Bool.xor(F64.is_lt(y, qy(a)), F64.is_lt(y, qy(b)))
  +xc = F64.add(qx(a), F64.div(F64.mul(F64.sub(y, qy(a)), F64.sub(qx(b), qx(a))), F64.sub(qy(b), qy(a))))
  Bool.and(st, F64.is_lt(x, xc))

def pip_go(r: List<&2, QP>, +first: QP, +prev: QP, +x: F64, +y: F64, +acc: Bool) -> Bool:
  match r:
    case []: Bool.xor(acc, pip_x(prev, first, x, y))
    case +q <> t: pip_go(t, first, q, x, y, Bool.xor(acc, pip_x(prev, q, x, y)))

def pip(+r: List<&2, QP>, +p: QP) -> Bool:
  pip_go(r, q_hd(r), q_hd(r), qx(p), qy(p), False{})

def best_o(os: List<&2, List<&2, QP>>, +k: Nat, +p: QP, +bk: Nat, +ba: F64) -> Nat:
  match os:
    case []: bk
    case +o <> t:
      +a = F64.abs(q_area(o))
      +hit = Bool.and(pip(o, p), F64.is_lt(a, ba))
      best_o(t, Nat.add(k, 1n), p, Bool.pick(Nat, hit, k, bk), Bool.pick(F64, hit, a, ba))

def assign(hs: List<&2, List<&2, QP>>, +os: List<&2, List<&2, QP>>) -> List<&2, HA>:
  match hs:
    case []: []
    case +h <> t: HA{h, best_o(os, 0n, q_hd(h), 0n, f_inf())} <> assign(t, os)

def ha_of(hs: List<&2, HA>, +k: Nat) -> List<&2, List<&2, QP>>:
  match hs:
    case []: []
    case +x <> t:
      HA{+h, +j} = x
      +rest = ha_of(t, k)
      Bool.pick(List<&2, List<&2, QP>>, Nat.is_eq(j, k), h <> rest, rest)

def cq_ets(+c: EA.CQ) -> List<&2, EA.Tri>:
  EA.CQ{+ts, ok} = c
  ts

def clip_all(os: List<&2, List<&2, QP>>, +k: Nat, +hk: List<&2, HA>, +w: EA.Wq) -> EA.CQ:
  match os:
    case []: EA.CQ{[], True{}}
    case +o <> t:
      +c = EA.tri_poly_q(to_ea(o), to_eas(ha_of(hk, k)), w)
      +r = clip_all(t, Nat.add(k, 1n), hk, w)
      EA.CQ{List.append(&2, EA.Tri, cq_ets(c), cq_ets(r)), Bool.and(cq_ok(c), cq_ok(r))}

def dx_full(+no: List<&2, QP>, +nh: List<&2, List<&2, QP>>, +gd: GD, +gs: GS, +nb: Nat, +w: EA.Wq) -> DR:
  +nu = gd_nu(gd)
  +nv = gd_nv(gd)
  +rs = {no <> nh : List<&2, List<&2, QP>>}
  +bl = bl_rings(rs, gd, B.tb_of(Bool, rep_bl(Nat.mul(nu, nv)), False{}))
  +ins = ins_rows(nv, 0n, so_cr(B.msort(~CR, ~cr_cmp, cr_rings(rs, gd))), gd)
  +cells = fx_all(rows_and(ins, 0n, nu, bl), nu)
  +cg = cg_go(cells, 0n, B.tb_of(Bool, cells, False{}), nu, nv, CG{[], []})
  +nn = Nat.mul(Nat.add(nu, 1n), Nat.add(nv, 1n))
  +used = used_set(cg_ts(cg), B.tb_of(Bool, rep_bl(nn), False{}))
  +cm = B.tb_of(Nat, ids_go(nn, 0n, nb, used), 0n)
  +es = cg_es(cg)
  +ls = lps_q(loops(es, Nat.add(List.length(&2, ED, es), 1n), nx_set(es, B.tb_of(Nat, rep_nn(nn, nn), nn)), B.tb_of(Bool, rep_bl(nn), False{})), cm, gd)
  +os = {no <> lps_sel(ls, False{}) : List<&2, List<&2, QP>>}
  +hs = List.append(&2, List<&2, QP>, nh, lps_sel(ls, True{}))
  +c = clip_all(os, 0n, assign(hs, os), w)
  DR{of_ea(cq_ets(c)), tri_map(cg_ts(cg), cm), vs_go(nn, used, gd, gs, []), cq_ok(c)}

def dx_grid(on: Bool, +no: List<&2, QP>, +nh: List<&2, List<&2, QP>>, +gd: GD, +gs: GS, +nb: Nat, +w: EA.Wq) -> DR:
  match on:
    case False{}:
      +c = EA.tri_poly_q(to_ea(no), to_eas(nh), w)
      DR{cq_ts(c), [], [], cq_ok(c)}
    case True{}: dx_full(no, nh, gd, gs, nb, w)

def dx_steps2(+sf: KS.SF, +g: GS, +tol: TL, +bb: List<&2, F64>, +hh: Bool) -> V.Vec2:
  +k = KS.sf_kind(sf)
  +an = tl_an(tol)
  +ch = F64.mul(0.25f64, tl_ch(tol))
  +vm = F64.max(F64.abs(EA.f4(bb, 2n)), F64.abs(EA.f4(bb, 3n)))
  +re = Bool.pick(F64, U64.is_eq(k, 3u64), F64.mul(F64.abs(KS.sf_r(sf)), vm), F64.abs(KS.sf_r(sf)))
  +su = F64.min(an, F64.sqrt(F64.div(F64.mul(2.0f64, ch), re)))
  +h = dx_steps(sf, g, tol)
  Bool.pick(V.Vec2, Bool.or(U64.is_eq(k, 2u64), U64.is_eq(k, 3u64)), V.V2{su, F64.max(F64.mul(re, su), Bool.pick(F64, hh, F64.min(F64.mul(4.0f64, F64.mul(re, su)), F64.div(F64.sub(EA.f4(bb, 3n), EA.f4(bb, 2n)), 6.0f64)), F64.div(F64.sub(EA.f4(bb, 3n), EA.f4(bb, 2n)), 6.0f64)))},
    V.V2{F64.mul(0.5f64, V.v2_x(h)), F64.mul(0.5f64, V.v2_y(h))})

def bn_ang(+a: V.Dir, +b: V.Dir) -> F64:
  KS.fatan2(KS.dlen(KS.cross(a, b)), KS.dot(a, b))

def gl_at(+dir: Bool, +s: F64, +t: F64) -> V.Vec2:
  Bool.pick(V.Vec2, dir, V.V2{s, t}, V.V2{t, s})

def gl_one(+w: G.BezP, +dir: Bool, +s0: F64, +s1: F64, +t: F64, +an: F64, +ch: F64) -> F64:
  +a = gl_at(dir, s0, t)
  +b = gl_at(dir, s1, t)
  +th = bn_ang(bp_nrm_r(w, V.v2_x(a), V.v2_y(a)), bp_nrm_r(w, V.v2_x(b), V.v2_y(b)))
  +ln = p_dist(bp_ev(w, V.v2_x(a), V.v2_y(a)), bp_ev(w, V.v2_x(b), V.v2_y(b)))
  F64.max(F64.div(th, an), F64.sqrt(F64.div(F64.mul(ln, th), F64.mul(8.0f64, ch))))

def gl_max(k: Nat, +w: G.BezP, +dir: Bool, +s0: F64, +s1: F64, +t0: F64, +dt: F64, +an: F64, +ch: F64, +acc: F64) -> F64:
  match k:
    case 0n: acc
    case 1n+(+m): gl_max(m, w, dir, s0, s1, t0, dt, an, ch, F64.max(acc, gl_one(w, dir, s0, s1, F64.add(t0, F64.mul(nf(m), dt)), an, ch)))

def gl_cum(k: Nat, +i: Nat, +n: Nat, +w: G.BezP, +dir: Bool, +lo: F64, +hi: F64, +t0: F64, +t1: F64, +an: F64, +ch: F64, +c: F64) -> List<&2, F64>:
  match k:
    case 0n: []
    case 1n+m:
      +ds = F64.div(F64.sub(hi, lo), nf(n))
      +s0 = F64.add(lo, F64.mul(nf(i), ds))
      +c2 = F64.add(F64.add(c, F64.div(4.0f64, nf(n))), gl_max(5n, w, dir, s0, F64.add(s0, ds), t0, F64.div(F64.sub(t1, t0), 4.0f64), an, ch, 0.0f64))
      c2 <> gl_cum(m, Nat.add(i, 1n), n, w, dir, lo, hi, t0, t1, an, ch, c2)

def gl_find_zz(cs: List<&2, F64>, done: Bool, +acc: F64, +tg: F64, +k: Nat, +cp: F64, +lo: F64, +ds: F64) -> F64:
  match cs:
    case []:
      match done:
        case True{}: acc
        case False{}: F64.add(lo, F64.mul(nf(k), ds))
    case +c <> t:
      match done:
        case True{}: acc
        case False{}:
          +hit = F64.is_le(tg, c)
          +f = F64.div(F64.sub(tg, cp), F64.max(F64.sub(c, cp), 1.0e-300f64))
          gl_find_zz(t, hit, Bool.pick(F64, hit, F64.add(lo, F64.mul(F64.add(nf(k), f), ds)), acc), tg, Nat.add(k, 1n), c, lo, ds)

def gl_find(cs: List<&2, F64>, +tg: F64, +k: Nat, +cp: F64, +lo: F64, +ds: F64) -> F64:
  gl_find_zz(cs, False{}, 0.0f64, tg, k, cp, lo, ds)

def gl_walk(k: Nat, +j: Nat, +m: Nat, +cs: List<&2, F64>, +tot: F64, +lo: F64, +ds: F64) -> List<&2, F64>:
  match k:
    case 0n: []
    case 1n+r: gl_find(cs, F64.mul(tot, F64.div(nf(j), nf(m))), 0n, 0.0f64, lo, ds) <> gl_walk(r, Nat.add(j, 1n), m, cs, tot, lo, ds)

def gl_last(xs: List<&2, F64>, +d: F64) -> F64:
  match xs:
    case []: d
    case +x <> t: gl_last(t, x)

def gl_mid(xs: List<&2, F64>, +prev: F64) -> List<&2, F64>:
  match xs:
    case []: []
    case +x <> t: F64.mul(0.5f64, F64.add(prev, x)) <> gl_mid(t, x)

def gl_lines(+w: G.BezP, +dir: Bool, +lo: F64, +hi: F64, +t0: F64, +t1: F64, +an: F64, +ch: F64) -> List<&2, F64>:
  +cs = gl_cum(48n, 0n, 48n, w, dir, lo, hi, t0, t1, an, ch, 0.0f64)
  +tot = gl_last(cs, 0.0f64)
  +m = Nat.max(4n, f_ceil(tot))
  gl_mid(List.append(&2, F64, gl_walk(Nat.sub(m, 1n), 1n, m, cs, tot, lo, F64.div(F64.sub(hi, lo), 48.0f64)), [hi]), lo)

def bp_cap(+w: G.BezP, +tol: TL) -> Nat:
  +an = F64.mul(0.7f64, tl_an(tol))
  +ch = F64.mul(0.7f64, tl_ch(tol))
  +n = Nat.mul(List.length(&2, F64, gl_lines(w, True{}, 0.0f64, 1.0f64, 0.0f64, 1.0f64, an, ch)), List.length(&2, F64, gl_lines(w, False{}, 0.0f64, 1.0f64, 0.0f64, 1.0f64, an, ch)))
  Nat.add(n, Nat.div(n, 4n))

def sf_cap(+sf: KS.SF, +nb: Nat, +tol: TL) -> Nat:
  match sf:
    case KS.SF_bp{gw}: bp_cap(KS.gbp(gw), tol)
    case _: Nat.add(Nat.mul(6n, nb), 8192n)

def gg_mk(+us: List<&2, F64>, +vs: List<&2, F64>) -> GD:
  +nu = Nat.sub(List.length(&2, F64, us), 1n)
  +nv = Nat.sub(List.length(&2, F64, vs), 1n)
  GG{B.tb_of(F64, us, 0.0f64), B.tb_of(F64, vs, 0.0f64), B.tb_of(F64, gl_mid(B.drop_u(F64, us, 1, False{}), f_hd(us)), 0.0f64),
    B.tb_of(F64, gl_mid(B.drop_u(F64, vs, 1, False{}), f_hd(vs)), 0.0f64), nu, nv}

def gg_of(+w: G.BezP, +bb: List<&2, F64>, +tol: TL, +fa: F64) -> GD:
  +an = F64.mul(fa, tl_an(tol))
  +ch = F64.mul(fa, tl_ch(tol))
  +u0 = EA.f4(bb, 0n)
  +u1 = EA.f4(bb, 1n)
  +v0 = EA.f4(bb, 2n)
  +v1 = EA.f4(bb, 3n)
  gg_mk(gl_lines(w, True{}, u0, u1, v0, v1, an, ch), gl_lines(w, False{}, v0, v1, u0, u1, an, ch))

def dx_gd(+sf: KS.SF, +bb: List<&2, F64>, +st: V.Vec2, +mg: F64, +tol: TL, +lvl: Nat) -> GD:
  match sf:
    case KS.SF_bp{gw}: gg_of(KS.gbp(gw), bb, tol, Bool.pick(F64, Nat.is_eq(lvl, 0n), 0.7f64, Bool.pick(F64, Nat.is_eq(lvl, 1n), 0.5f64, 0.35f64)))
    case _: gd_of(bb, st, mg)

def dx_try(+qs: List<&2, List<&2, QP>>, +nb: Nat, +g: GS, +sf: KS.SF, +tol: TL, +lvl: Nat) -> DR:
  +o = ql_hd(qs)
  +hs = ql_tl(qs)
  +ccw = q_ccw(o)
  +no = Bool.pick(List<&2, QP>, ccw, o, q_rev(o, []))
  +nh = Bool.pick(List<&2, List<&2, QP>>, ccw, hs, qrevs(hs))
  +bb = qs_bb(qs, [f_inf(), F64.neg(f_inf()), f_inf(), F64.neg(f_inf())])
  +ks = KS.sf_kind(sf)
  +sc = Bool.pick(F64, Nat.is_le(lvl, 1n), 1.0f64, Bool.pick(F64, Nat.is_eq(lvl, 2n), 0.5f64, 0.25f64))
  +st = dx_steps2(sf, g, tol, bb, Bool.not(Nat.is_eq(List.length(&2, List<&2, QP>, hs), 0n)))
  +gd = dx_gd(sf, bb, Bool.pick(V.Vec2, Nat.is_eq(lvl, 0n), dx_steps(sf, g, tol), V.V2{F64.mul(sc, V.v2_x(st)), F64.mul(sc, V.v2_y(st))}), Bool.pick(F64, Bool.or(U64.is_eq(ks, 2u64), U64.is_eq(ks, 3u64)), 0.5f64, 1.0f64), tol, lvl)
  dx_grid(Bool.and(Nat.is_le(3n, gd_nu(gd)), Nat.is_le(3n, gd_nv(gd))), no, nh, gd, g, nb, dx_wq(sf))

def dr_st(+d: DR) -> List<&2, Tri>:
  DR{+ts, gt, vs, ok} = d
  ts

def dr_gt(+d: DR) -> List<&2, Tri>:
  DR{ts, +gt, vs, ok} = d
  gt

def dr_ts(+d: DR) -> List<&2, Tri>:
  DR{+ts, +gt, vs, ok} = d
  List.append(&2, Tri, ts, gt)

type FQ is Type:
  FQ{ ts: List<&2, Tri>, ct: CT, vt: Array<VX> }

def fq_dl(on: Bool, +st: List<&2, Tri>, vt: Array<VX>) -> Array<VX> & List<&2, Tri>:
  match on:
    case False{}: (vt, st)
    case True{}: lawson(FM_cot{}, st, vt)

def fq_ct_fin(g: Array<VX> & CT, +t2: List<&2, Tri>) -> FQ:
  (vt, ct) = g
  FQ{t2, ct, vt}

def fq_nrm_fin(g: Array<VX> & List<&2, Tri>, +gt: List<&2, Tri>, +k: U64, +sf: KS.SF, +gb: ByteBuf) -> FQ:
  (vt, +s2) = g
  +t2 = List.append(&2, Tri, s2, gt)
  fq_ct_fin(ct_go_g(t2, k, sf, gb, vt, CT{0.0f64, 1.0f64}), t2)

type GL is Data:
  GL{ x: F64, y: F64, z: F64, l: F64 }

def gl_job(c: CtC, p: V.Point) -> GL:
  CtC{k, +sf} = c
  +g = KS.sf_grad(sf, p)
  GL{KS.dx(g), KS.dy(g), KS.dz(g), KS.dlen(g)}

def gb_push(xs: List<&2, GL>, b: ByteBuf) -> ByteBuf:
  match xs:
    case []: b
    case x <> t:
      GL{gx, gy, gz, l} = x
      gb_push(t, ByteBuf.push_u64_le(ByteBuf.push_u64_le(ByteBuf.push_u64_le(ByteBuf.push_u64_le(b, F64.bits(gx)), F64.bits(gy)), F64.bits(gz)), F64.bits(l)))

def vp_push(g: Array<VX> & VX, acc: List<&2, V.Point>) -> Array<VX> & List<&2, V.Point>:
  (vt, x) = g
  (vt, vx_p(x) <> acc)

def vp_go(rem: Nat, +i: U32, st: Array<VX> & List<&2, V.Point>) -> Array<VX> & List<&2, V.Point>:
  match rem:
    case 0n: st
    case 1n+j:
      (vt, acc) = st
      +p = U32.sub(i, 1)
      vp_go(j, p, vp_push(Array.get(VX, vt, p), acc))

def tri_mx(ts: List<&2, Tri>, +m: Nat) -> Nat:
  match ts:
    case []: m
    case +t <> r:
      Tri{+a, +b, +c} = t
      tri_mx(r, Nat.max(m, Nat.max(a, Nat.max(b, c))))

def gb_fin(r: Array<VX> & List<&2, V.Point>, +nv: Nat, +k: U64, +sf: KS.SF) -> Array<VX> & ByteBuf:
  (vt, ps) = r
  (vt, gb_push(B.pmap_g(~V.Point, ~CtC, ~GL, ~gl_job, gr_of(U32.from_nat(nv)), CtC{k, sf}, ps), ByteBuf.with_cap(U32.mul(U32.from_nat(nv), 32))))

def fq_gb(r: Array<VX> & ByteBuf, +s1: List<&2, Tri>, +gt: List<&2, Tri>, +k: U64, +sf: KS.SF) -> FQ:
  (vt, +gb) = r
  fq_nrm_fin(lawson(FM_nrm{k, gb}, s1, vt), gt, k, sf, gb)

def fq_dl_fin(g: Array<VX> & List<&2, Tri>, +gt: List<&2, Tri>, +k: U64, +sf: KS.SF) -> FQ:
  (vt, +s1) = g
  +nv = Nat.add(tri_mx(gt, tri_mx(s1, 0n)), 1n)
  fq_gb(gb_fin(vp_go(nv, U32.from_nat(nv), (vt, [])), nv, k, sf), s1, gt, k, sf)

def fq_go(bad: Bool, +dl: Bool, +st: List<&2, Tri>, +gt: List<&2, Tri>, +ts: List<&2, Tri>, +ct: CT, +k: U64, +sf: KS.SF, vt: Array<VX>) -> FQ:
  match bad:
    case False{}: FQ{ts, ct, vt}
    case True{}: fq_dl_fin(fq_dl(dl, st, vt), gt, k, sf)

def dr_vs(+d: DR) -> List<&2, VX>:
  DR{ts, gt, +vs, ok} = d
  vs

def dr_ok(+d: DR) -> Bool:
  DR{ts, gt, vs, +ok} = d
  ok

type UVS is Type:
  UVS{ vt: Array<VX>, p: Nat, n: Nat }

def uv_sgn_step(gv: VX3, +p: Nat, +n: Nat) -> UVS:
  VX3{vt2, +va, +vb, +vc} = gv
  +o = uvo_vx(va, vb, vc)
  UVS{vt2, Bool.pick(Nat, F64.is_lt(0.0f64, o), Nat.add(p, 1n), p), Bool.pick(Nat, F64.is_lt(0.0f64, o), n, Nat.add(n, 1n))}

def uv_sgn_loop(ts: List<&2, Tri>, s: UVS) -> Array<VX> & Bool:
  match ts:
    case []:
      UVS{vt, +p, +n} = s
      (vt, Bool.or(Nat.is_eq(p, 0n), Nat.is_eq(n, 0n)))
    case +t <> r:
      Tri{+a, +b, +c} = t
      UVS{vt, +p, +n} = s
      uv_sgn_loop(r, uv_sgn_step(vx_get3(vt, a, b, c), p, n))

def uv_sgn(ts: List<&2, Tri>, vt: Array<VX>, +p: Nat, +n: Nat) -> Array<VX> & Bool:
  uv_sgn_loop(ts, UVS{vt, p, n})

def t_sound_vx(+va: VX, +vb: VX, +vc: VX) -> Bool:
  +pa = vx_p(va)
  +pb = vx_p(vb)
  +pc = vx_p(vc)
  +u = KS.psub(pb, pa)
  +v = KS.psub(pc, pa)
  +w = KS.psub(pc, pb)
  +l2 = F64.min(KS.dot(u, u), F64.min(KS.dot(v, v), KS.dot(w, w)))
  +m2 = F64.max(KS.dot(u, u), F64.max(KS.dot(v, v), KS.dot(w, w)))
  Bool.and(F64.is_lt(1.0e-10f64, l2), F64.is_lt(F64.mul(1.0e-12f64, m2), KS.dlen(KS.cross(u, v))))

def ts_sound_step(gv: VX3) -> Array<VX> & Bool:
  VX3{vt2, +va, +vb, +vc} = gv
  (vt2, t_sound_vx(va, vb, vc))

def ts_sound_one(+t: Tri, vt: Array<VX>) -> Array<VX> & Bool:
  Tri{+a, +b, +c} = t
  ts_sound_step(vx_get3(vt, a, b, c))

def ts_sound_loop(ts: List<&2, Tri>, st: Array<VX> & Bool) -> Array<VX> & Bool:
  match ts:
    case []: st
    case +t <> r:
      (vt, zz) = st
      match zz:
        case False{}: (vt, False{})
        case True{}: ts_sound_loop(r, ts_sound_one(t, vt))

def rf_fall_lw(g: Array<VX> & List<&2, Tri>, +g0: GS, +nx: B.Tb<&2, Nat>, +nb: Nat, +cap: Nat, +tol: TL) -> RF:
  (vt, +td) = g
  ref_go(48n, False{}, RF{td, vt, nb}, g0, nx, nb, Nat.add(nb, cap), tol, True{})

def rf_fall(bad: Bool, r1: RF, +qs: List<&2, List<&2, QP>>, +g: GS, +nx: B.Tb<&2, Nat>, +nb: Nat, +cap: Nat, +tol: TL) -> RF:
  match bad:
    case False{}: r1
    case True{}:
      RF{ts1, vt, nv1} = r1
      rf_fall_lw(lawson(FM_cot{}, clip_rings(ql_hd(qs), ql_tl(qs)), vt), g, nx, nb, cap, tol)

def rf_fall_got(gs: Array<VX> & Bool, +ts: List<&2, Tri>, +nv: Nat, +qs: List<&2, List<&2, QP>>, +g: GS, +nx: B.Tb<&2, Nat>, +nb: Nat, +cap: Nat, +tol: TL) -> RF:
  (vt2, +ok) = gs
  rf_fall(Bool.not(ok), RF{ts, vt2, nv}, qs, g, nx, nb, cap, tol)

def rf_fall_chk(use: Bool, r1: RF, +qs: List<&2, List<&2, QP>>, +g: GS, +nx: B.Tb<&2, Nat>, +nb: Nat, +cap: Nat, +tol: TL) -> RF:
  match use:
    case False{}: r1
    case True{}:
      RF{+ts, vt, +nv} = r1
      rf_fall_got(ts_sound_loop(ts, (vt, True{})), ts, nv, qs, g, nx, nb, cap, tol)

def rf_seed_on(on: Bool, +sf: KS.SF, +qs: List<&2, List<&2, QP>>, +nb: Nat, +g: GS, +tol: TL) -> DR:
  match on:
    case True{}: dx_try(qs, nb, g, sf, tol, 0n)
    case False{}: DR{[], [], [], False{}}

def rf_seed(+sf: KS.SF, +qs: List<&2, List<&2, QP>>, +nb: Nat, +g: GS, +tol: TL) -> DR:
  match sf:
    case KS.SF_bp{gw}: rf_seed_on(tl_sd(tol), KS.SF_bp{gw}, qs, nb, g, tol)
    case _: DR{[], [], [], False{}}

def gen_ref_run(lw: Array<VX> & List<&2, Tri>, +use: Bool, +has_t0: Bool, +nv: Nat, +rs: List<&2, List<&2, TP>>, +g: GS, +qs: List<&2, List<&2, QP>>,
    +sf: KS.SF, +same: Bool, +nb: Nat, +cap: Nat, +base: Nat, +tol: TL, +nx: B.Tb<&2, Nat>) -> TGO:
  (vt, +td) = lw
  gen_fin(rf_fall_chk(use, ref_go(48n, False{}, RF{td, vt, nv}, g, nx, nb, Nat.add(nb, cap), tol, Bool.not(use)), qs, g, nx, nb, cap, tol),
    sf, same, B.tb_of(Nat, g_ids(rs), 0n), nb, base, has_t0, nx)

def gen_ref_uv(guv: Array<VX> & Bool, +d: DR, +ng: Nat, +rs: List<&2, List<&2, TP>>, +g: GS, +qs: List<&2, List<&2, QP>>,
    +sf: KS.SF, +same: Bool, +nb: Nat, +cap: Nat, +base: Nat, +tol: TL) -> TGO:
  (vt, +uvok) = guv
  +use = Bool.and(Bool.and(dr_ok(d), Nat.is_le(ng, cap)), uvok)
  +t0 = Bool.pick(List<&2, Tri>, use, dr_ts(d), clip_rings(ql_hd(qs), ql_tl(qs)))
  +nv = Bool.pick(Nat, use, Nat.add(nb, ng), nb)
  +nx = B.tb_of(Nat, g_nx(rs, 0n), 0n)
  gen_ref_run(lawson(FM_cot{}, t0, vt), use, Bool.not(Nat.is_eq(List.length(&2, Tri, t0), 0n)), nv, rs, g, qs, sf, same, nb, cap, base, tol, nx)

def gen_ref(+rs: List<&2, List<&2, TP>>, +g: GS, +qs: List<&2, List<&2, QP>>, +vxs: List<&2, VX>, +sf: KS.SF, +same: Bool, +base: Nat, +tol: TL) -> TGO:
  +nb = rings_n(rs)
  +nvx = List.length(&2, VX, vxs)
  +d = rf_seed(sf, qs, nvx, g, tol)
  +vs = Bool.pick(List<&2, VX>, dr_ok(d), dr_vs(d), [])
  +ng = List.length(&2, VX, vs)
  +cap = sf_cap(sf, nb, tol)
  +tot = Nat.add(Nat.add(Nat.max(nb, nvx), ng), cap)
  vt0 = arr_fill_vx(vs, U32.from_nat(nvx), arr_fill_vx(vxs, 0, Array.new(VX, t_arr_dep(U32.from_nat(Nat.add(tot, 1n))), vx0())))
  gen_ref_uv(uv_sgn(dr_ts(d), vt0, 0n, 0n), d, ng, rs, g, qs, sf, same, nb, cap, base, tol)

def gen_end(ok: Bool, +ts: List<&2, Tri>, +ng: Nat, +dok: Bool, vt: Array<VX>, +ch: F64, +cs: F64, +rs: List<&2, List<&2, TP>>, +g: GS, +qs: List<&2, List<&2, QP>>, +vxs: List<&2, VX>, +sf: KS.SF, +same: Bool, +base: Nat, +tol: TL) -> TGO:
  match ok:
    case True{}:
      +nb = List.length(&2, VX, vxs)
      +gr = Nat.is_lt(0n, ng)
      tg_st(gen_fin(RF{ts, vt, Nat.add(nb, ng)}, sf, same, B.tb_of(Nat, g_ids(rs), 0n), nb, base, True{}, B.tb_of(Nat, g_nx(rs, 0n), 0n)),
        FS{ch, cs, Bool.pick(Nat, gr, 0n, 1n), Bool.pick(Nat, gr, 1n, 0n), 0n, []})
    case False{}: tg_st(gen_ref(rs, g, qs, vxs, sf, same, base, tol), FS{0.0f64, 1.0f64, 0n, 0n, 1n, [FW{0n, ch, dok}]})

type GAS is Type:
  GAS{ ok: Bool, skip: Bool, keep: Bool, ts: List<&2, Tri>, ng: Nat, dok: Bool, vt: Array<VX>, ch: F64, cs: F64 }

def gen_at_fin(+m: Nat, fq: FQ, +k: U64, +dk: Bool, +nvs: Nat, +keep: Bool, +ts: List<&2, Tri>, +ng: Nat, +dok: Bool, vt: Array<VX>, +ch: F64, +cs: F64, +tol: TL) -> GAS:
  FQ{+ts2, +ct2, vt2} = fq
  +ch2 = ct_ch(ct2)
  +cs2 = ct_mc(ct2)
  +chk = Bool.and(dk, F64.is_le(ch2, tl_ch(tol)))
  +acc = Bool.and(chk, Bool.or(U64.is_eq(k, 5u64), F64.is_le(tl_c2(tol), cs2)))
  +old = Bool.and(keep, Bool.or(Bool.not(chk), Bool.and(Bool.not(acc), F64.is_lt(cs2, cs))))
  GAS{Bool.or(acc, Bool.and(Bool.or(chk, keep), Nat.is_eq(m, 0n))), U64.is_eq(k, 1u64), Bool.or(chk, keep),
    Bool.pick(List<&2, Tri>, old, ts, ts2), Bool.pick(Nat, old, ng, nvs),
    Bool.pick(Bool, old, dok, dk), pick_arr_vx(old, vt, vt2), Bool.pick(F64, old, ch, ch2), Bool.pick(F64, old, cs, cs2)}

def gen_at_ct(+m: Nat, gct: Array<VX> & CT, +d: DR, +ts1: List<&2, Tri>, +k: U64, +dk: Bool, +nvs: Nat, +keep: Bool, +ts: List<&2, Tri>, +ng: Nat, +dok: Bool, vt: Array<VX>, +ch: F64, +cs: F64, +sf: KS.SF, +tol: TL) -> GAS:
  (vt2, +ct1) = gct
  +over = F64.is_lt(tl_ch(tol), ct_ch(ct1))
  +ruled = Bool.and(over, Bool.or(U64.is_eq(k, 2u64), U64.is_eq(k, 3u64)))
  +bad = Bool.or(ruled, Bool.and(U64.is_le(2u64, k), Bool.or(Bool.and(U64.is_le(4u64, k), over), Bool.and(Bool.not(over), F64.is_lt(ct_mc(ct1), tl_c2(tol))))))
  gen_at_fin(m, fq_go(bad, ruled, dr_st(d), dr_gt(d), ts1, ct1, k, sf, vt2), k, dk, nvs, keep, ts, ng, dok, vt, ch, cs, tol)

def gen_at_step(+m: Nat, +keep: Bool, +ts: List<&2, Tri>, +ng: Nat, +dok: Bool, vt: Array<VX>, +ch: F64, +cs: F64, +g: GS, +qs: List<&2, List<&2, QP>>, +vxs: List<&2, VX>, +sf: KS.SF, +tol: TL) -> GAS:
  +nvx = List.length(&2, VX, vxs)
  +d = dx_try(qs, nvx, g, sf, tol, Nat.sub(3n, m))
  +vs = dr_vs(d)
  +nvs = List.length(&2, VX, vs)
  +dk = dr_ok(d)
  vt2 = arr_fill_vx(vs, U32.from_nat(nvx), arr_fill_vx(vxs, 0, Array.new(VX, t_arr_dep(U32.from_nat(Nat.add(Nat.add(nvx, nvs), 1n))), vx0())))
  +k = KS.sf_kind(sf)
  +ts1 = dr_ts(d)
  gen_at_ct(m, ct_go(ts1, k, sf, vt2, CT{0.0f64, 1.0f64}), d, ts1, k, dk, nvs, keep, ts, ng, dok, vt, ch, cs, sf, tol)

def gen_at_loop(f: Nat, s: GAS, +rs: List<&2, List<&2, TP>>, +g: GS, +qs: List<&2, List<&2, QP>>, +vxs: List<&2, VX>, +sf: KS.SF, +same: Bool, +base: Nat, +tol: TL) -> TGO:
  match f:
    case 0n:
      GAS{ok, skip, keep, +ts, +ng, +dok, vt, +ch, +cs} = s
      gen_end(ok, ts, ng, dok, vt, ch, cs, rs, g, qs, vxs, sf, same, base, tol)
    case 1n+(+m):
      GAS{ok, skip, +keep, +ts, +ng, +dok, vt, +ch, +cs} = s
      match ok:
        case True{}: gen_end(True{}, ts, ng, dok, vt, ch, cs, rs, g, qs, vxs, sf, same, base, tol)
        case False{}:
          match skip:
            case True{}: gen_end(False{}, ts, ng, dok, vt, ch, cs, rs, g, qs, vxs, sf, same, base, tol)
            case False{}: gen_at_loop(m, gen_at_step(m, keep, ts, ng, dok, vt, ch, cs, g, qs, vxs, sf, tol), rs, g, qs, vxs, sf, same, base, tol)

def gen_dir(an: Bool, +rs: List<&2, List<&2, TP>>, +g: GS, +qs: List<&2, List<&2, QP>>, +vxs: List<&2, VX>, +sf: KS.SF, +same: Bool, +base: Nat, +tol: TL) -> TGO:
  match an:
    case False{}: tg_st(gen_ref(rs, g, qs, vxs, sf, same, base, tol), FS{0.0f64, 1.0f64, 0n, 0n, 1n, [FW{0n, F64.neg(1.0f64), False{}}]})
    case True{}: gen_at_loop(4n, GAS{False{}, False{}, False{}, [], 0n, False{}, Array.new(VX, 0n, vx0()), 0.0f64, 1.0f64}, rs, g, qs, vxs, sf, same, base, tol)

def ax_e1(+c: V.Dir) -> V.Dir:
  +x = F64.abs(V.dr_x(c))
  +y = F64.abs(V.dr_y(c))
  +z = F64.abs(V.dr_z(c))
  +e = Bool.pick(V.Dir, Bool.and(F64.is_le(x, y), F64.is_le(x, z)), V.Dr{1.0f64, 0.0f64, 0.0f64}, Bool.pick(V.Dir, F64.is_le(y, z), V.Dr{0.0f64, 1.0f64, 0.0f64}, V.Dr{0.0f64, 0.0f64, 1.0f64}))
  KS.dunit(KS.cross(e, c))

def st_of(+sf: KS.SF, +c: V.Dir) -> GS:
  +e1 = ax_e1(c)
  GS_st{sf, c, e1, KS.cross(c, e1)}

def eq_of(+sf: KS.SF, +c: V.Dir) -> GS:
  +e1 = ax_e1(c)
  GS_eq{sf, c, e1, KS.cross(c, e1)}

def nw_sum(rs: List<&2, List<&2, TP>>, +acc: V.Dir) -> V.Dir:
  match rs:
    case []: acc
    case +r <> t:
      +n = newell(r)
      nw_sum(t, V.Dr{F64.add(V.dr_x(acc), V.pt_x(n)), F64.add(V.dr_y(acc), V.pt_y(n)), F64.add(V.dr_z(acc), V.pt_z(n))})

def qs_area(qs: List<&2, List<&2, QP>>, +acc: F64) -> F64:
  match qs:
    case []: acc
    case +q <> t: qs_area(t, F64.add(acc, q_area(q)))

def eq_pick(+sf: KS.SF, +c: V.Dir, +rs: List<&2, List<&2, TP>>, +same: Bool) -> GS:
  +ga = eq_of(sf, c)
  Bool.pick(GS, Bool.xor(F64.is_lt(qs_area(g_qps(rs, ga, 0n), 0.0f64), 0.0f64), same), ga, eq_of(sf, KS.dscale(F64.neg(1.0f64), c)))


def tp_ddg(r: List<&2, TP>, +prev: Nat) -> List<&2, TP>:
  match r:
    case []: []
    case +h <> t:
      +rest = tp_ddg(t, tp_id(h))
      Bool.pick(List<&2, TP>, Nat.is_eq(tp_id(h), prev), rest, h <> rest)

def tp_last(r: List<&2, TP>, +d: Nat) -> Nat:
  match r:
    case []: d
    case +h <> t: tp_last(t, tp_id(h))

def tp_dd(+r: List<&2, TP>) -> List<&2, TP>:
  tp_ddg(r, tp_last(r, 4294967295n))

def rs_dd(rs: List<&2, List<&2, TP>>) -> List<&2, List<&2, TP>>:
  match rs:
    case []: []
    case +r <> t: tp_dd(r) <> rs_dd(t)

def big_i(qs: List<&2, List<&2, QP>>, +i: Nat, +bi: Nat, +ba: F64) -> Nat:
  match qs:
    case []: bi
    case +q <> t:
      +a = F64.abs(q_area(q))
      big_i(t, Nat.add(i, 1n), Bool.pick(Nat, F64.is_lt(ba, a), i, bi), F64.max(a, ba))

def ring_rm(rs: List<&2, List<&2, TP>>, +i: Nat) -> List<&2, List<&2, TP>>:
  match rs:
    case []: []
    case +h <> +t:
      match i:
        case 0n: t
        case 1n+(+m): h <> ring_rm(t, m)

def gen_sph(on: Bool, +rs: List<&2, List<&2, TP>>, +g: GS, +qs: List<&2, List<&2, QP>>, +vxs: List<&2, VX>, +sf: KS.SF, +same: Bool, +base: Nat, +tol: TL) -> TGO:
  match on:
    case False{}: gen_dir(True{}, rs, g, qs, vxs, sf, same, base, tol)
    case True{}:
      +r2 = rs_dd(rs)
      +gs = eq_pick(sf, KS.dunit(nw_sum(r2, V.Dr{0.0f64, 0.0f64, 0.0f64})), r2, same)
      +bi = big_i(g_qps(r2, gs, 0n), 0n, 0n, F64.neg(1.0f64))
      +r3 = {rs_at(r2, bi) <> ring_rm(r2, bi) : List<&2, List<&2, TP>>}
      gen_dir(True{}, r3, gs, g_qps(r3, gs, 0n), g_vxs(r3, gs), sf, same, base, tol)

def gen_cs(an: Bool, sp: Bool, +rs: List<&2, List<&2, TP>>, +g: GS, +qs: List<&2, List<&2, QP>>, +vxs: List<&2, VX>, +sf: KS.SF, +same: Bool, +base: Nat, +tol: TL) -> TGO:
  match an:
    case False{}: gen_dir(False{}, rs, g, qs, vxs, sf, same, base, tol)
    case True{}: gen_sph(sp, rs, g, qs, vxs, sf, same, base, tol)

def gen_core(+rs: List<&2, List<&2, TP>>, +g: GS, +qs: List<&2, List<&2, QP>>, +vxs: List<&2, VX>, +sf: KS.SF, +same: Bool, +base: Nat, +tol: TL) -> TGO:
  +k = KS.sf_kind(sf)
  +lean = F64.is_lt(F64.mul(1.0e-6f64, F64.mul(KS.sf_r(sf), KS.sf_r(sf))), KS.dlen(nw_sum(rs, V.Dr{0.0f64, 0.0f64, 0.0f64})))
  gen_cs(Bool.and(U64.is_le(1u64, k), U64.is_le(k, 5u64)), Bool.and(U64.is_eq(k, 4u64), lean), rs, g, qs, vxs, sf, same, base, tol)

def is_pole(+g: GS, +p: V.Point) -> Bool:
  +sf = gs_sf(g)
  +h = F64.abs(KS.dot(KS.psub(p, KS.sf_o(sf)), KS.sf_a(sf)))
  Bool.and(gs_pu(g), Bool.or(Bool.and(KS.is_sph(sf), F64.is_le(F64.mul(KS.sf_r(sf), F64.sub(1.0f64, 1.0e-9f64)), h)),
    Bool.and(U64.is_eq(KS.sf_kind(sf), 3u64), at_tip(sf, p))))

def pole_k() -> Nat:
  16n

def tp_rep(n: Nat, +h: TP) -> List<&2, TP>:
  match n:
    case 0n: [h]
    case 1n+(+m): h <> tp_rep(m, h)

def dup_poles(r: List<&2, TP>, +g: GS) -> List<&2, TP>:
  match r:
    case []: []
    case +h <> t: List.append(&2, TP, Bool.pick(List<&2, TP>, is_pole(g, tp_p(h)), tp_rep(pole_k(), h), [h]), dup_poles(t, g))

def pole_end(r: List<&2, TP>, +zz: Bool, +g: GS) -> Bool:
  match r:
    case []: zz
    case +h <> t: pole_end(t, is_pole(g, tp_p(h)), g)

def pole_tip(+r: List<&2, TP>, +g: GS) -> Bool:
  Bool.or(is_pole(g, tp_p(tp0(r))), pole_end(r, False{}, g))

def off_pole_go(n: Nat, r: List<&2, TP>, pl: Bool, +g: GS) -> List<&2, TP>:
  match n:
    case 0n: r
    case 1n+m:
      match r:
        case []: []
        case +h <> +t:
          match pl:
            case False{}: h <> t
            case True{}:
              +u = List.append(&2, TP, t, [h])
              off_pole_go(m, u, pole_tip(u, g), g)

def off_pole(+r: List<&2, TP>, +g: GS) -> List<&2, TP>:
  off_pole_go(List.length(&2, TP, r), r, pole_tip(r, g), g)

def dup_rings(rs: List<&2, List<&2, TP>>, +g: GS) -> List<&2, List<&2, TP>>:
  match rs:
    case []: []
    case +r <> t: dup_poles(off_pole(r, g), g) <> dup_rings(t, g)

def jmp(+a: F64, +b: F64, +ch: F64) -> F64:
  +d = KS.ang_diff(a, b)
  Bool.pick(F64, F64.is_lt(F64.sub(KS.pi(), 1.0e-6f64), F64.abs(d)), F64.mul(ch, KS.pi()), d)

def nx_np_val(hit: Bool, +g: GS, +h: TP, +acc: V.Vec2) -> V.Vec2:
  match hit:
    case True{}: g_uv(g, tp_p(h))
    case False{}: acc

def nx_np_zz(r: List<&2, TP>, done: Bool, +acc: V.Vec2, +g: GS) -> V.Vec2:
  match r:
    case []: acc
    case +h <> t:
      match done:
        case True{}: acc
        case False{}:
          +hit = Bool.not(is_pole(g, tp_p(h)))
          nx_np_zz(t, hit, nx_np_val(hit, g, h, acc), g)

def nx_np(r: List<&2, TP>, +g: GS) -> V.Vec2:
  nx_np_zz(r, False{}, V.V2{0.0f64, 0.0f64}, g)

def pole_w(pl: Bool, +first: Bool, +a: F64, t: List<&2, TP>, +g: GS, +ch: F64, +pi: Nat, +raw: V.Vec2, +prev: V.Vec2) -> V.Vec2:
  match pl:
    case False{}: uw_next(g, prev, raw)
    case True{}:
      +d = jmp(a, V.v2_x(nx_np(t, g)), ch)
      V.V2{Bool.pick(F64, first, a, F64.add(a, F64.div(F64.mul(d, U64.to_f64(U64.from_nat(pi))), U64.to_f64(U64.from_nat(pole_k()))))), V.v2_y(raw)}

def uw_ws(r: List<&2, TP>, +g: GS, +prev: V.Vec2, +pi: Nat, +u0: F64, +ch: F64) -> List<&2, V.Vec2>:
  match r:
    case []: []
    case +h <> +t:
      +raw = g_uv(g, tp_p(h))
      +pl = is_pole(g, tp_p(h))
      +first = Nat.is_eq(pi, 0n)
      +a = Bool.pick(F64, first, V.v2_x(prev), u0)
      +w = pole_w(pl, first, a, t, g, ch, pi, raw, prev)
      +last = Bool.and(pl, Nat.is_eq(pi, pole_k()))
      +pi2 = Bool.pick(Nat, Bool.and(pl, Bool.not(last)), Nat.add(pi, 1n), 0n)
      w <> uw_ws(t, g, w, pi2, a, Bool.pick(F64, last, F64.neg(ch), ch))

def uw_ws_w(r: List<&2, TP>, ws: List<&2, V.Vec2>, +g: GS, +prev: V.Vec2, +pi: Nat, +u0: F64, +ch: F64) -> List<&2, V.Vec2>:
  match r:
    case []: []
    case +h <> +t:
      match ws:
        case []: []
        case +raw <> u:
          +pl = is_pole(g, tp_p(h))
          +first = Nat.is_eq(pi, 0n)
          +a = Bool.pick(F64, first, V.v2_x(prev), u0)
          +w = pole_w(pl, first, a, t, g, ch, pi, raw, prev)
          +last = Bool.and(pl, Nat.is_eq(pi, pole_k()))
          +pi2 = Bool.pick(Nat, Bool.and(pl, Bool.not(last)), Nat.add(pi, 1n), 0n)
          w <> uw_ws_w(t, u, g, w, pi2, a, Bool.pick(F64, last, F64.neg(ch), ch))

def ref_nx(first: Bool, +ws: List<&2, V.Vec2>, +g: GS, +w0: V.Vec2, +ref: F64) -> F64:
  match first:
    case True{}: r_mu_w(ws, g, w0, 0.0f64, 0.0f64)
    case False{}: ref

def rings_ws_w(rs: List<&2, List<&2, TP>>, wss: List<&2, List<&2, V.Vec2>>, +g: GS, +ref: F64, +first: Bool, +ch: F64) -> List<&2, List<&2, V.Vec2>>:
  match rs:
    case []: []
    case +r <> t:
      match wss:
        case []: []
        case +ws <> u:
          +w0 = r_w0_w(ws, g, ref, first)
          uw_ws_w(r, ws, g, w0, 0n, 0.0f64, ch) <> rings_ws_w(t, u, g, ref_nx(first, ws, g, w0, ref), False{}, ch)

def ws_first(rs: List<&2, List<&2, TP>>, wss: List<&2, List<&2, V.Vec2>>, +g: GS) -> List<&2, V.Vec2>:
  match rs:
    case []: []
    case +r <> t:
      match wss:
        case []: []
        case +ws <> u: uw_ws_w(r, ws, g, r_w0_w(ws, g, 0.0f64, True{}), 0n, 0.0f64, 1.0f64)

def rings_ws(rs: List<&2, List<&2, TP>>, +g: GS, +ref: F64, +first: Bool, +ch: F64) -> List<&2, List<&2, V.Vec2>>:
  match rs:
    case []: []
    case +r <> t:
      +w0 = r_w0(r, g, ref, first)
      +ref2 = Bool.pick(F64, first, r_mu(r, g, w0, 0.0f64, 0.0f64), ref)
      uw_ws(r, g, w0, 0n, 0.0f64, ch) <> rings_ws(t, g, ref2, False{}, ch)

def ws_q(ws: List<&2, V.Vec2>, +i: Nat) -> List<&2, QP>:
  match ws:
    case []: []
    case +w <> t: QP{i, V.v2_x(w), V.v2_y(w)} <> ws_q(t, Nat.add(i, 1n))

def wss_q(ws: List<&2, List<&2, V.Vec2>>, +i: Nat) -> List<&2, List<&2, QP>>:
  match ws:
    case []: []
    case +w <> t: ws_q(w, i) <> wss_q(t, Nat.add(i, List.length(&2, V.Vec2, w)))

def ws_v(ws: List<&2, V.Vec2>, r: List<&2, TP>) -> List<&2, VX>:
  match ws:
    case []: []
    case +w <> t:
      match r:
        case []: []
        case +h <> u: VX{V.v2_x(w), V.v2_y(w), tp_p(h)} <> ws_v(t, u)

def wss_v(ws: List<&2, List<&2, V.Vec2>>, rs: List<&2, List<&2, TP>>) -> List<&2, VX>:
  match ws:
    case []: []
    case +w <> t:
      match rs:
        case []: []
        case +r <> u: List.append(&2, VX, ws_v(w, r), wss_v(t, u))

def ws_hd(ws: List<&2, V.Vec2>) -> V.Vec2:
  match ws:
    case []: V.V2{0.0f64, 0.0f64}
    case +w <> t: w

def ws_area(ws: List<&2, V.Vec2>, +first: V.Vec2, +acc: F64) -> F64:
  match ws:
    case []: acc
    case +w <> +t:
      +n = Bool.pick(V.Vec2, Nat.is_eq(List.length(&2, V.Vec2, t), 0n), first, ws_hd(t))
      ws_area(t, first, F64.add(acc, F64.sub(F64.mul(V.v2_x(w), V.v2_y(n)), F64.mul(V.v2_x(n), V.v2_y(w)))))

def wss_hd(ws: List<&2, List<&2, V.Vec2>>) -> List<&2, V.Vec2>:
  match ws:
    case []: []
    case +w <> t: w

def gen_np(+rs0: List<&2, List<&2, TP>>, +g: GS, +sf: KS.SF, +same: Bool, +base: Nat, +tol: TL) -> TGO:
  +rs = dup_rings(rs0, g)
  +rw = rw_rings(rs, g)
  +w1 = ws_first(rs, rw, g)
  +pos = F64.is_lt(0.0f64, ws_area(w1, ws_hd(w1), 0.0f64))
  +ch = Bool.pick(F64, Bool.xor(pos, same), F64.neg(1.0f64), 1.0f64)
  +wss = rings_ws_w(rs, rw, g, 0.0f64, True{}, ch)
  gen_core(rs, g, wss_q(wss, 0n), wss_v(wss, rs), sf, same, base, tol)

type UI is Data:
  UI{ lo: F64, hi: F64 }

def r_ui(r: List<&2, TP>, +g: GS, +prev: V.Vec2, +lo: F64, +hi: F64) -> UI:
  match r:
    case []: UI{lo, hi}
    case +h <> t:
      +w = uw_next(g, prev, g_uv(g, tp_p(h)))
      r_ui(t, g, w, F64.min(lo, V.v2_x(w)), F64.max(hi, V.v2_x(w)))

def hs_ui(hs: List<&2, List<&2, TP>>, +g: GS) -> List<&2, UI>:
  match hs:
    case []: []
    case +h <> t: r_ui(h, g, g_uv(g, tp_p(tp0(h))), f_inf(), F64.neg(f_inf())) <> hs_ui(t, g)

def ui_d(uis: List<&2, UI>, +u: F64, +acc: F64) -> F64:
  match uis:
    case []: acc
    case +x <> t:
      UI{+lo, +hi} = x
      ui_d(t, u, F64.min(acc, F64.max(0.0f64, F64.sub(F64.abs(KS.ang_diff(F64.mul(0.5f64, F64.add(lo, hi)), u)), F64.mul(0.5f64, F64.sub(hi, lo))))))

def cut_i(r: List<&2, TP>, +g: GS, +uis: List<&2, UI>, +i: Nat, +bi: Nat, +bd: F64) -> Nat:
  match r:
    case []: bi
    case +h <> t:
      +d = ui_d(uis, V.v2_x(g_uv(g, tp_p(h))), f_inf())
      cut_i(t, g, uis, Nat.add(i, 1n), Bool.pick(Nat, F64.is_lt(bd, d), i, bi), F64.max(d, bd))

def gen_bd(band: Bool, +rs0: List<&2, List<&2, TP>>, +g: GS, +sf: KS.SF, +same: Bool, +base: Nat, +tol: TL) -> TGO:
  match band:
    case False{}: gen_np(rs0, g, sf, same, base, tol)
    case True{}:
      +wr = wr_sel(rs0, g, True{})
      +hs = wr_sel(rs0, g, False{})
      +ra = rs_at(wr, 0n)
      +ci = cut_i(ra, g, hs_ui(hs, g), 0n, 0n, F64.neg(1.0f64))
      +r = bd_ring([List.append(&2, TP, tp_drop(ra, ci), tp_take(ra, ci)), rs_at(wr, 1n)], g)
      +w0 = g_uv(g, tp_p(tp0(r)))
      +qr = uw_q(r, g, w0, 0n)
      +bb = q_bb(qr, [f_inf(), F64.neg(f_inf()), f_inf(), F64.neg(f_inf())])
      +hw = rings_ws(hs, g, F64.mul(0.5f64, F64.add(EA.f4(bb, 0n), EA.f4(bb, 1n))), False{}, 1.0f64)
      gen_core(r <> hs, g, qr <> wss_q(hw, List.length(&2, TP, r)), List.append(&2, VX, uw_v(r, g, w0), wss_v(hw, hs)), sf, same, base, tol)

def sph_ax(+sf: KS.SF, +ax: Nat) -> KS.SF:
  +o = KS.sf_o(sf)
  +r = KS.sf_r(sf)
  Bool.pick(KS.SF, Nat.is_eq(ax, 1n), KS.SF{KS.k_sph(), o, V.Dr{0.0f64, 1.0f64, 0.0f64}, V.Dr{1.0f64, 0.0f64, 0.0f64}, r, 0.0f64, 0.0f64},
    Bool.pick(KS.SF, Nat.is_eq(ax, 2n), KS.SF{KS.k_sph(), o, V.Dr{0.0f64, 0.0f64, 1.0f64}, V.Dr{0.0f64, 1.0f64, 0.0f64}, r, 0.0f64, 0.0f64},
      KS.SF{KS.k_sph(), o, V.Dr{1.0f64, 0.0f64, 0.0f64}, V.Dr{0.0f64, 0.0f64, 1.0f64}, r, 0.0f64, 0.0f64}))

def rs_wrap_zz(rs: List<&2, List<&2, TP>>, zz: Bool, +g: GS) -> Bool:
  match rs:
    case []: zz
    case +r <> t:
      match zz:
        case True{}: True{}
        case False{}: rs_wrap_zz(t, F64.is_lt(KS.pi(), F64.abs(r_wrap_w(rw_ring(g, r), g))), g)

def rs_wrap(rs: List<&2, List<&2, TP>>, +g: GS) -> Bool:
  rs_wrap_zz(rs, False{}, g)

def sph_try(+sf: KS.SF, +rs: List<&2, List<&2, TP>>, +ax: Nat) -> Bool:
  rs_wrap(rs, gs_of(sph_ax(sf, ax), rs))

def sph_p2(w1: Bool, +sf: KS.SF, +rs: List<&2, List<&2, TP>>) -> KS.SF:
  match w1:
    case False{}: sph_ax(sf, 1n)
    case True{}: Bool.pick(KS.SF, Bool.not(sph_try(sf, rs, 2n)), sph_ax(sf, 2n), sf)

def sph_p1(w0: Bool, +sf: KS.SF, +rs: List<&2, List<&2, TP>>) -> KS.SF:
  match w0:
    case False{}: sph_ax(sf, 0n)
    case True{}: sph_p2(sph_try(sf, rs, 1n), sf, rs)

def sph_p0(sp: Bool, +sf: KS.SF, +rs: List<&2, List<&2, TP>>) -> KS.SF:
  match sp:
    case False{}: sf
    case True{}: sph_p1(sph_try(sf, rs, 0n), sf, rs)

def sph_pick(+sf: KS.SF, +rs: List<&2, List<&2, TP>>) -> KS.SF:
  sph_p0(KS.is_sph(sf), sf, rs)

def st_area(rs: List<&2, List<&2, TP>>, +g: GS, +acc: F64) -> F64:
  match rs:
    case []: acc
    case +r <> t:
      +ws = uw_ws(r, g, V.V2{0.0f64, 0.0f64}, 0n, 0.0f64, 1.0f64)
      st_area(t, g, F64.add(acc, ws_area(ws, ws_hd(ws), 0.0f64)))

def st_ok(+g: GS, +rs: List<&2, List<&2, TP>>, +same: Bool) -> Bool:
  Bool.xor(F64.is_lt(st_area(rs, g, 0.0f64), 0.0f64), same)

def gen_ax(+rs0: List<&2, List<&2, TP>>, +sf0: KS.SF, +same: Bool, +base: Nat, +tol: TL) -> TGO:
  +sf = sph_pick(sf0, rs0)
  +g0 = gs_of(sf, rs0)
  gen_bd(band_of(g0, rs0), rs0, g0, sf, same, base, tol)

def gen_pick(st: Bool, +gs: GS, +rs0: List<&2, List<&2, TP>>, +sf0: KS.SF, +same: Bool, +base: Nat, +tol: TL) -> TGO:
  match st:
    case True{}: gen_np(rs0, gs, sf0, same, base, tol)
    case False{}: gen_ax(rs0, sf0, same, base, tol)

def gen_st(+rs0: List<&2, List<&2, TP>>, +sf: KS.SF, +same: Bool, +base: Nat, +tol: TL) -> TGO:
  +m = nw_sum(rs0, V.Dr{0.0f64, 0.0f64, 0.0f64})
  +c = KS.dunit(m)
  +ga = st_of(sf, c)
  +gb = st_of(sf, KS.dscale(F64.neg(1.0f64), c))
  +lean = F64.is_lt(F64.mul(1.0e-6f64, F64.mul(KS.sf_r(sf), KS.sf_r(sf))), KS.dlen(m))
  +oka = Bool.and(lean, st_ok(ga, rs0, same))
  +okb = Bool.and(lean, st_ok(gb, rs0, same))
  gen_pick(Bool.or(oka, okb), Bool.pick(GS, oka, ga, gb), rs0, sf, same, base, tol)

def gen_sp(sph: Bool, +rs0: List<&2, List<&2, TP>>, +sf0: KS.SF, +same: Bool, +base: Nat, +tol: TL) -> TGO:
  match sph:
    case True{}: gen_st(rs0, sf0, same, base, tol)
    case False{}: gen_ax(rs0, sf0, same, base, tol)

def gen_rs(+rs0: List<&2, List<&2, TP>>, +sf0: KS.SF, +same: Bool, +base: Nat, +tol: TL) -> TGO:
  gen_sp(KS.is_sph(sf0), rs0, sf0, same, base, tol)

type ZP is Data:
  ZP{ id: Nat, th: F64, s: F64, p: V.Point }

def zp_id(+z: ZP) -> Nat:
  ZP{+id, th, s, p} = z
  id

def zp_th(+z: ZP) -> F64:
  ZP{id, +th, s, p} = z
  th

def zp_s(+z: ZP) -> F64:
  ZP{id, th, +s, p} = z
  s

def zp_p(+z: ZP) -> V.Point:
  ZP{id, th, s, +p} = z
  p

type Hk is Data:
  Hk{ w: G.Helicoid, zl: F64, zh: F64 }

def hk_w(+k: Hk) -> G.Helicoid:
  Hk{+w, zl, zh} = k
  w

def hk_zl(+k: Hk) -> F64:
  Hk{w, +zl, zh} = k
  zl

def hk_zh(+k: Hk) -> F64:
  Hk{w, zl, +zh} = k
  zh

def hx_c(+w: G.Helicoid) -> F64:
  G.Hx{o, u, v, a, +c, r0, z0, dr, dz} = w
  c

def hx_z0(+w: G.Helicoid) -> F64:
  G.Hx{o, u, v, a, c, r0, +z0, dr, dz} = w
  z0

def hx_dz(+w: G.Helicoid) -> F64:
  G.Hx{o, u, v, a, c, r0, z0, dr, +dz} = w
  dz

def hx_lz(+w: G.Helicoid, +p: V.Point) -> F64:
  G.Hx{+o, u, v, +a, c, r0, z0, dr, dz} = w
  KS.dot(KS.psub(p, o), a)

def hx_sig2(+r: F64, +ph: F64, +z: F64, +c: F64, +r0: F64, +z0: F64, +dr: F64, +dz: F64) -> F64:
  +s0 = F64.div(F64.sub(F64.sub(z, z0), F64.mul(c, ph)), dz)
  +st = F64.div(F64.mul(KS.two_pi(), c), dz)
  Bool.pick(F64, F64.is_eq(dr, 0.0f64), F64.sub(s0, F64.mul(KS.f_round(F64.div(F64.sub(s0, 0.5f64), st)), st)), F64.div(F64.sub(r, r0), dr))

def hx_sig(+w: G.Helicoid, +p: V.Point) -> F64:
  G.Hx{+o, +u, +v, +a, +c, +r0, +z0, +dr, +dz} = w
  +d = KS.psub(p, o)
  +x = KS.dot(d, u)
  +y = KS.dot(d, v)
  hx_sig2(F64.sqrt(F64.add(F64.mul(x, x), F64.mul(y, y))), KS.fatan2(y, x), KS.dot(d, a), c, r0, z0, dr, dz)

def hx_zoff(+z: F64, +ph: F64, +s: F64, +c: F64, +z0: F64, +dz: F64) -> F64:
  +e = F64.sub(F64.sub(z, z0), F64.mul(dz, s))
  +k = KS.f_round(F64.div(F64.sub(F64.div(e, c), ph), KS.two_pi()))
  F64.abs(F64.sub(e, F64.mul(c, F64.add(ph, F64.mul(k, KS.two_pi())))))

def hx_off(+w: G.Helicoid, +p: V.Point) -> F64:
  G.Hx{+o, +u, +v, +a, +c, +r0, +z0, +dr, +dz} = w
  +d = KS.psub(p, o)
  +x = KS.dot(d, u)
  +y = KS.dot(d, v)
  +r = F64.sqrt(F64.add(F64.mul(x, x), F64.mul(y, y)))
  Bool.pick(F64, F64.is_eq(dr, 0.0f64), F64.abs(F64.sub(r, r0)), hx_zoff(KS.dot(d, a), KS.fatan2(y, x), F64.div(F64.sub(r, r0), dr), c, z0, dz))

def hx_nrm(+w: G.Helicoid, +th: F64, +s: F64) -> V.Dir:
  G.Hx{o, +u, +v, +a, +c, +r0, z0, +dr, +dz} = w
  +r = F64.add(r0, F64.mul(dr, s))
  +ct = KS.fcos(th)
  +st = KS.fsin(th)
  KS.dadd(KS.dadd(KS.dscale(F64.neg(F64.mul(r, dr)), a), F64.mul(r, dz), KS.dadd(KS.dscale(ct, u), st, v)), F64.mul(c, dr), KS.dadd(KS.dscale(F64.neg(st), u), ct, v))

def hk_th(+k: Hk, +t: F64, +s: F64) -> F64:
  Hk{+w, +zl, +zh} = k
  F64.div(F64.sub(F64.sub(F64.add(zl, F64.mul(t, F64.sub(zh, zl))), hx_z0(w)), F64.mul(hx_dz(w), s)), hx_c(w))

def hk_tau(+k: Hk, +p: V.Point) -> F64:
  F64.div(F64.sub(hx_lz(hk_w(k), p), hk_zl(k)), F64.sub(hk_zh(k), hk_zl(k)))

def mx3(+a: F64, +b: F64, +c: F64) -> F64:
  F64.max(a, F64.max(b, c))

def mn3(+a: F64, +b: F64, +c: F64) -> F64:
  F64.min(a, F64.min(b, c))

def hk_bd(+k: Hk, +dt: F64, +s0: F64, +s1: F64) -> F64:
  Hk{+w, zl, zh} = k
  G.Hx{o, u, v, a, c, +r0, z0, +dr, dz} = w
  +rm = F64.max(F64.abs(F64.add(r0, F64.mul(dr, s0))), F64.abs(F64.add(r0, F64.mul(dr, s1))))
  F64.mul(0.125f64, F64.add(F64.mul(rm, F64.mul(dt, dt)), F64.mul(F64.mul(2.0f64, F64.abs(dr)), F64.mul(dt, F64.sub(s1, s0)))))

def tri_bd(+k: Hk, +a: ZP, +b: ZP, +c: ZP) -> F64:
  hk_bd(k, F64.sub(mx3(zp_th(a), zp_th(b), zp_th(c)), mn3(zp_th(a), zp_th(b), zp_th(c))), mn3(zp_s(a), zp_s(b), zp_s(c)), mx3(zp_s(a), zp_s(b), zp_s(c)))

def v_cs(+k: Hk, +n: V.Dir, +z: ZP) -> F64:
  +m = hx_nrm(hk_w(k), zp_th(z), zp_s(z))
  +d = F64.mul(KS.dlen(n), KS.dlen(m))
  Bool.pick(F64, F64.is_lt(0.0f64, d), F64.neg(F64.div(KS.dot(n, m), d)), F64.neg(1.0f64))

def tri_cs(+k: Hk, +a: ZP, +b: ZP, +c: ZP) -> F64:
  +n = KS.cross(KS.psub(zp_p(b), zp_p(a)), KS.psub(zp_p(c), zp_p(a)))
  F64.min(v_cs(k, n, a), F64.min(v_cs(k, n, b), v_cs(k, n, c)))

type Zs is Data:
  Zs{ ts: List<&2, Tri>, ch: F64, cs: F64, ok: Bool }

def zs_add(+z: Zs, +k: Hk, +a: ZP, +b: ZP, +c: ZP) -> Zs:
  Zs{+ts, +ch, +cs, +ok} = z
  Zs{Tri{zp_id(a), zp_id(b), zp_id(c)} <> ts, F64.max(ch, tri_bd(k, a, b, c)), F64.min(cs, tri_cs(k, a, b, c)), ok}

def zs_chk(+z: Zs, +good: Bool) -> Zs:
  Zs{+ts, +ch, +cs, +ok} = z
  Zs{ts, ch, cs, Bool.and(ok, good)}

def zl_hd(xs: List<&2, ZP>) -> ZP:
  match xs:
    case []: ZP{0n, f_inf(), 0.0f64, pz()}
    case h <> t: h

def zl_tl(xs: List<&2, ZP>) -> List<&2, ZP>:
  match xs:
    case []: []
    case h <> t: t

def zl_more(xs: List<&2, ZP>) -> Bool:
  match xs:
    case []: False{}
    case h <> t:
      match t:
        case []: False{}
        case x <> y: True{}

def zip_go(f: Nat, +a: List<&2, ZP>, +b: List<&2, ZP>, +k: Hk, +z: Zs) -> Zs:
  match f:
    case 0n: z
    case 1n+g:
      +adv = Bool.and(zl_more(a), Bool.or(Bool.not(zl_more(b)), F64.is_le(zp_th(zl_hd(zl_tl(a))), zp_th(zl_hd(zl_tl(b))))))
      zip_go(g, Bool.pick(List<&2, ZP>, adv, zl_tl(a), a), Bool.pick(List<&2, ZP>, adv, b, zl_tl(b)), k,
        zs_add(z, k, zl_hd(a), zl_hd(b), Bool.pick(ZP, adv, zl_hd(zl_tl(a)), zl_hd(zl_tl(b)))))

def zl_any(xs: List<&2, ZP>) -> Bool:
  match xs:
    case []: False{}
    case h <> t: True{}

def zip_ab(+a: List<&2, ZP>, +b: List<&2, ZP>, +k: Hk, +z: Zs) -> Zs:
  zs_chk(zip_go(Nat.add(Nat.sub(List.length(&2, ZP, a), 1n), Nat.sub(List.length(&2, ZP, b), 1n)), a, b, k, z),
    Bool.and(zl_more(a), zl_any(b)))

def tp_zp(+x: TP, +k: Hk) -> ZP:
  +p = tp_p(x)
  +sg = hx_sig(hk_w(k), p)
  ZP{tp_id(x), hk_th(k, hk_tau(k, p), sg), sg, p}

def tps_zp(xs: List<&2, TP>, +k: Hk) -> List<&2, ZP>:
  match xs:
    case []: []
    case +x <> r: tp_zp(x, k) <> tps_zp(r, k)

def g_row(c: Nat, +m: Nat, +j: Nat, +s: F64, +k: Hk, +base: Nat, +acc: List<&2, ZP>) -> List<&2, ZP>:
  match c:
    case 0n: acc
    case 1n+(+i):
      +th = hk_th(k, F64.div(nf(Nat.add(i, 1n)), nf(m)), s)
      g_row(i, m, j, s, k, base, ZP{Nat.add(base, Nat.add(Nat.mul(Nat.sub(j, 1n), Nat.sub(m, 1n)), i)), th, s, HX.hx_at(hk_w(k), th, s)} <> acc)

def tp_at(+tb: B.Tb<&2, TP>, +i: Nat) -> TP:
  B.tb_get(TP, tb, ux(i))

def zmap(xs: List<&2, ZP>) -> List<&2, V.Point>:
  match xs:
    case []: []
    case +x <> t: zp_p(x) <> zmap(t)

def zl_init(xs: List<&2, ZP>) -> List<&2, ZP>:
  match xs:
    case []: []
    case x <> t:
      match t:
        case []: []
        case y <> u: x <> zl_init(y <> u)

def zl_mid1(xs: List<&2, ZP>) -> List<&2, ZP>:
  zl_init(zl_tl(xs))

def bt_pt(+j: Nat, +n: Nat, +lt: B.Tb<&2, TP>, +s1h: TP) -> TP:
  Bool.pick(TP, Nat.is_lt(j, n), tp_at(lt, j), s1h)

def tp_ptop(+j: Nat, +n: Nat, +rt: B.Tb<&2, TP>, +s3h: TP) -> TP:
  Bool.pick(TP, Nat.is_lt(0n, j), tp_at(rt, Nat.sub(n, j)), s3h)

def tl_ang(+tol: TL) -> F64:
  TL{ch, +ca, sd} = tol
  KS.fatan2(F64.sqrt(F64.max(0.0f64, F64.sub(1.0f64, F64.mul(ca, ca)))), ca)

def dth_of(+rm: F64, +tol: TL) -> F64:
  F64.min(tl_ang(tol), F64.sqrt(F64.div(tl_ch(tol), F64.mul(2.0f64, rm))))

def m_of(+k: Hk, +tol: TL) -> Nat:
  Hk{+w, +zl, +zh} = k
  G.Hx{o, u, v, a, +c, +r0, z0, +dr, dz} = w
  M10.nat_max(2n, M10.segs_of(F64.div(F64.div(F64.sub(zh, zl), c), dth_of(F64.max(F64.abs(r0), F64.abs(F64.add(r0, dr))), tol))))

def k_of(+k: Hk, +tol: TL, +n: Nat) -> Nat:
  Hk{+w, zl, zh} = k
  G.Hx{o, u, v, a, c, +r0, z0, +dr, dz} = w
  +kk = M10.segs_of(F64.div(F64.mul(F64.abs(dr), F64.mul(2.0f64, dth_of(F64.max(F64.abs(r0), F64.abs(F64.add(r0, dr))), tol))), F64.mul(2.0f64, tl_ch(tol))))
  Bool.pick(Nat, Nat.is_lt(n, kk), n, kk)

type Sd is Data:
  Sd{ s0: List<&2, TP>, s1: List<&2, TP>, s2: List<&2, TP>, s3: List<&2, TP>, ok: Bool }

def sd_n0(+d: Sd) -> Nat:
  Sd{+a, b, c, e, ok} = d
  List.length(&2, TP, a)

def tl_nil(xs: List<&2, TP>) -> Bool:
  match xs:
    case []: True{}
    case h <> t: False{}

def tl_hd1(xs: List<&2, TP>) -> List<&2, TP>:
  match xs:
    case []: []
    case h <> t: [h]

def tl_tl(xs: List<&2, TP>) -> List<&2, TP>:
  match xs:
    case []: []
    case h <> t: t

def sd_sel(+sd: U64, +a: List<&2, TP>, +b: List<&2, TP>, +c: List<&2, TP>, +e: List<&2, TP>) -> List<&2, TP>:
  Bool.pick(List<&2, TP>, U64.is_eq(sd, 0u64), a, Bool.pick(List<&2, TP>, U64.is_eq(sd, 1u64), b, Bool.pick(List<&2, TP>, U64.is_eq(sd, 2u64), c, e)))

def sd_put(+d: Sd, +sd: U64, +xs: List<&2, TP>) -> Sd:
  Sd{+a, +b, +c, +e, +ok} = d
  Sd{Bool.pick(List<&2, TP>, U64.is_eq(sd, 0u64), xs, a), Bool.pick(List<&2, TP>, U64.is_eq(sd, 1u64), xs, b),
    Bool.pick(List<&2, TP>, U64.is_eq(sd, 2u64), xs, c), Bool.pick(List<&2, TP>, U64.is_eq(sd, 3u64), xs, e),
    Bool.and(ok, Bool.and(U64.is_lt(sd, 4u64), tl_nil(sd_sel(sd, a, b, c, e))))}

def cv_endc(c: G.GVal) -> U64:
  match c:
    case G.GV_sh{w}:
      G.Sh{o, u, v, a, r0, kr, z0, +kz} = w
      Bool.pick(U64, F64.is_eq(kz, 0.0f64), 0u64, 1u64)
    case _: 2u64

def ek_endc(k: Ty.EdgeKind) -> U64:
  match k:
    case Ty.EK_curve{c, d}: cv_endc(c)
    case _: 2u64

def ed_kd(+e: Ty.Edge) -> U64:
  Ty.Ed{g, v0, v1, +k} = e
  ek_endc(k)

def ce_kd(+x: Ctx, +h: Ty.HCoedge) -> U64:
  Ctx{vs, +es, +ces, lps, sb, smp} = x
  ed_kd(B.tb_get(Ty.Edge, es, ux(he_i(Ty.ce_edge(B.tb_get(Ty.Coedge, ces, ux(hc_i(h))))))))

def ce_side(+kd: U64, +p0: V.Point, +k: Hk) -> U64:
  Bool.pick(U64, U64.is_eq(kd, 0u64), Bool.pick(U64, F64.is_lt(hk_tau(k, p0), 0.5f64), 0u64, 2u64),
    Bool.pick(U64, U64.is_eq(kd, 1u64), Bool.pick(U64, F64.is_lt(0.5f64, hx_sig(hk_w(k), p0)), 1u64, 3u64), 9u64))

def sd_go(hs: List<&2, Ty.HCoedge>, +x: Ctx, +k: Hk, +d: Sd) -> Sd:
  match hs:
    case []: d
    case +h <> t:
      +xs = ce_pts(x, h)
      sd_go(t, x, k, sd_put(d, ce_side(ce_kd(x, h), tp_p(tp0(xs)), k), xs))

def zr_go(xs: List<&2, TP>, +w: G.Helicoid, +acc: V.Vec2) -> V.Vec2:
  match xs:
    case []: acc
    case +x <> r:
      +z = hx_lz(w, tp_p(x))
      zr_go(r, w, V.V2{F64.min(V.v2_x(acc), z), F64.max(V.v2_y(acc), z)})

def zr_rs(rs: List<&2, List<&2, TP>>, +w: G.Helicoid, +acc: V.Vec2) -> V.Vec2:
  match rs:
    case []: acc
    case +r <> t: zr_rs(t, w, zr_go(r, w, acc))

def off_ps(ps: List<&2, V.Point>, +w: G.Helicoid, +acc: F64) -> F64:
  match ps:
    case []: acc
    case +p <> t: off_ps(t, w, F64.max(acc, hx_off(w, p)))

def tp_rv(xs: List<&2, TP>, +acc: List<&2, TP>) -> List<&2, TP>:
  match xs:
    case []: acc
    case x <> t: tp_rv(t, x <> acc)

type HS is Data:
  HS{ k: Hk, n: Nat, kk: Nat, m: Nat, base: Nat, lt: B.Tb<&2, TP>, rt: B.Tb<&2, TP>, s1h: TP, s3h: TP, r0: List<&2, ZP>, rn: List<&2, ZP> }

def hs_k(+h: HS) -> Hk:
  HS{+k, n, kk, m, base, lt, rt, s1h, s3h, r0, rn} = h
  k

def hs_lv(+h: HS, +q: Nat) -> Nat:
  HS{k, +n, +kk, m, base, lt, rt, s1h, s3h, r0, rn} = h
  Nat.div(Nat.mul(q, n), kk)

def hs_code(+h: HS, +q: Nat) -> U64:
  HS{k, n, +kk, m, base, lt, rt, s1h, s3h, r0, rn} = h
  Bool.pick(U64, Nat.is_eq(q, 0n), 0u64, Bool.pick(U64, Nat.is_eq(q, kk), 1u64, 2u64))

def g_int(+h: HS, +q: Nat) -> List<&2, ZP>:
  HS{+k, +n, +kk, +m, +base, lt, rt, s1h, s3h, r0, rn} = h
  g_row(Nat.sub(m, 1n), m, q, F64.div(nf(Nat.div(Nat.mul(q, n), kk)), nf(n)), k, base, [])

def row_int(+h: HS, +q: Nat) -> List<&2, ZP>:
  HS{+k, +n, kk, m, base, +lt, +rt, +s1h, +s3h, r0, rn} = h
  +j = hs_lv(h, q)
  List.append(&2, ZP, tp_zp(bt_pt(j, n, lt, s1h), k) <> g_int(h, q), [tp_zp(tp_ptop(j, n, rt, s3h), k)])

def row_c(code: U64, +h: HS, +q: Nat) -> List<&2, ZP>:
  match code:
    case 0u64:
      HS{k, n, kk, m, base, lt, rt, s1h, s3h, +r0, rn} = h
      r0
    case 1u64:
      HS{k, n, kk, m, base, lt, rt, s1h, s3h, r0, +rn} = h
      rn
    case _: row_int(h, q)

def row_lv(+h: HS, +q: Nat) -> List<&2, ZP>:
  row_c(hs_code(h, q), h, q)

def bt_seq(c: Nat, +j: Nat, +h: HS) -> List<&2, ZP>:
  match c:
    case 0n: []
    case 1n+(+d):
      HS{+k, +n, kk, m, base, +lt, rt, +s1h, s3h, r0, rn} = h
      tp_zp(bt_pt(j, n, lt, s1h), k) <> bt_seq(d, Nat.sub(j, 1n), h)

def tp_seq(c: Nat, +j: Nat, +h: HS) -> List<&2, ZP>:
  match c:
    case 0n: []
    case 1n+(+d):
      HS{+k, +n, kk, m, base, lt, +rt, s1h, +s3h, r0, rn} = h
      tp_zp(tp_ptop(j, n, rt, s3h), k) <> tp_seq(d, Nat.sub(j, 1n), h)

def strip1(+h: HS, +q: Nat, +z: Zs) -> Zs:
  +j0 = hs_lv(h, q)
  +j1 = hs_lv(h, Nat.add(q, 1n))
  zip_ab(List.append(&2, ZP, bt_seq(Nat.sub(j1, j0), j1, h), row_lv(h, q)),
    zl_mid1(List.append(&2, ZP, row_lv(h, Nat.add(q, 1n)), tp_seq(Nat.sub(j1, j0), Nat.sub(j1, 1n), h))), hs_k(h), z)

def hstrip_go(c: Nat, +q: Nat, +h: HS, +z: Zs) -> Zs:
  match c:
    case 0n: z
    case 1n+(+d): hstrip_go(d, Nat.add(q, 1n), h, strip1(h, q, z))

def gp_go(c: Nat, +q: Nat, +h: HS) -> List<&2, V.Point>:
  match c:
    case 0n: []
    case 1n+(+d): List.append(&2, V.Point, zmap(g_int(h, q)), gp_go(d, Nat.add(q, 1n), h))

def off_tp(xs: List<&2, TP>, +w: G.Helicoid, +acc: F64) -> F64:
  match xs:
    case []: acc
    case +x <> r: off_tp(r, w, F64.max(acc, hx_off(w, tp_p(x))))

def off_rs(rs: List<&2, List<&2, TP>>, +w: G.Helicoid, +acc: F64) -> F64:
  match rs:
    case []: acc
    case +r <> t: off_rs(t, w, off_tp(r, w, acc))

def hx_fin(+z: Zs, +gp: List<&2, V.Point>, +k: Hk, +rs: List<&2, List<&2, TP>>, +same: Bool) -> TGO:
  Zs{+ts, +ch, +cs, +ok} = z
  +off = F64.max(off_rs(rs, hk_w(k), 0.0f64), off_ps(gp, hk_w(k), 0.0f64))
  TGO{Bool.pick(List<&2, Tri>, same, tri_flip(ts), ts), gp, ok,
    Bool.pick(FS, ok, FS{IV.up(F64.add(F64.add(ch, off), 1.0e-12f64)), cs, 0n, 1n, 0n, []}, FS{0.0f64, 1.0f64, 0n, 0n, 1n, [FW{0n, F64.neg(1.0f64), False{}}]})}

def hx_run(+h: HS, +kk: Nat, +ok: Bool, +rs: List<&2, List<&2, TP>>, +same: Bool) -> TGO:
  hx_fin(zs_chk(hstrip_go(kk, 0n, h, Zs{[], 0.0f64, 1.0f64, True{}}), ok), gp_go(Nat.sub(kk, 1n), 1n, h), hs_k(h), rs, same)

def hx_mesh(+k: Hk, +tol: TL, +s0: List<&2, TP>, +s1: List<&2, TP>, +s2: List<&2, TP>, +s3: List<&2, TP>, +rs: List<&2, List<&2, TP>>, +same: Bool, +base: Nat) -> TGO:
  +n = List.length(&2, TP, s0)
  +kk = k_of(k, tol, n)
  hx_run(HS{k, n, kk, m_of(k, tol), base, B.tb_of(TP, s0, TP{0n, pz()}), B.tb_of(TP, s2, TP{0n, pz()}), tp0(s1), tp0(s3),
      tps_zp(List.append(&2, TP, tl_hd1(s0), List.append(&2, TP, tp_rv(tl_tl(s3), []), tl_hd1(s3))), k), tps_zp(List.append(&2, TP, s1, tl_hd1(s2)), k)},
    kk, Bool.and(Nat.is_lt(0n, n), Nat.is_eq(List.length(&2, TP, s2), n)), rs, same)

def hx_ok(good: Bool, +s0: List<&2, TP>, +s1: List<&2, TP>, +s2: List<&2, TP>, +s3: List<&2, TP>, +k: Hk, +rs: List<&2, List<&2, TP>>, +same: Bool, +base: Nat, +tol: TL) -> TGO:
  match good:
    case False{}: TGO{[], [], False{}, FS{0.0f64, 1.0f64, 0n, 0n, 1n, [FW{0n, F64.neg(1.0f64), False{}}]}}
    case True{}: hx_mesh(k, tol, s0, s1, s2, s3, rs, same, base)

def sd_flip(+x: List<&2, TP>, +prv: List<&2, TP>) -> List<&2, TP>:
  List.append(&2, TP, tl_hd1(prv), tp_rv(tl_tl(x), []))

def sd_norm(rev: Bool, +d: Sd) -> Sd:
  match rev:
    case False{}: d
    case True{}:
      Sd{+a, +b, +c, +e, +ok} = d
      Sd{sd_flip(a, e), sd_flip(b, a), sd_flip(c, b), sd_flip(e, c), ok}

def sd_rev(+d: Sd, +k: Hk) -> Bool:
  Sd{+a, b, c, e, ok} = d
  Bool.and(Bool.not(tl_nil(a)), F64.is_lt(0.5f64, hx_sig(hk_w(k), tp_p(tp0(a)))))

def hx_sd2(+d: Sd, +one: Bool, +k: Hk, +rs: List<&2, List<&2, TP>>, +same: Bool, +base: Nat, +tol: TL) -> TGO:
  Sd{+a, +b, +c, +e, +ok} = d
  hx_ok(Bool.and(Bool.and(ok, one), Bool.and(Bool.and(Bool.not(tl_nil(a)), Bool.not(tl_nil(b))), Bool.and(Bool.not(tl_nil(c)), Bool.not(tl_nil(e))))),
    a, b, c, e, k, rs, same, base, tol)

def hx_sd(+d: Sd, +one: Bool, +k: Hk, +rs: List<&2, List<&2, TP>>, +same: Bool, +base: Nat, +tol: TL) -> TGO:
  hx_sd2(sd_norm(sd_rev(d, k), d), one, k, rs, same, base, tol)

def hl_hd(xs: List<&2, Ty.HLoop>) -> Ty.HLoop:
  match xs:
    case []: Ty.HL{0n, 0u64}
    case h <> t: h

def ctx_lps(+x: Ctx) -> B.Tb<&2, Ty.Loop>:
  Ctx{vs, es, ces, +lps, sb, smp} = x
  lps

def hk_of(+w: G.Helicoid, +rs: List<&2, List<&2, TP>>) -> Hk:
  +zr = zr_rs(rs, w, V.V2{f_inf(), F64.neg(f_inf())})
  Hk{w, V.v2_x(zr), V.v2_y(zr)}

def ctx_lp_at(+x: Ctx, +i: Nat) -> Ty.Loop:
  Ctx{vt, et, ct, +lt, sb, smp} = x
  B.tb_get(Ty.Loop, lt, ux(i))

def hx_tg(+w: G.Helicoid, +ls: List<&2, Ty.HLoop>, +x: Ctx, +same: Bool, +base: Nat, +tol: TL) -> TGO:
  +rs = rings(ls, x)
  +k = hk_of(w, rs)
  hx_sd(sd_go(Ty.lp_ces(ctx_lp_at(x, hl_i(hl_hd(ls)))), x, k, Sd{[], [], [], [], True{}}),
    Nat.is_eq(List.length(&2, Ty.HLoop, ls), 1n), k, rs, same, base, tol)

def gen_sf(s: G.GVal, +ls: List<&2, Ty.HLoop>, +x: Ctx, +same: Bool, +base: Nat, +tol: TL) -> TGO:
  match s:
    case G.GV_hx{+w}: hx_tg(w, ls, x, same, base, tol)
    case _: gen_rs(rings(ls, x), KS.sf_of(s), same, base, tol)

def gen_face(f: Ty.Face, +x: Ctx, +base: Nat, +tol: TL) -> TGO:
  Ty.Fa{g, +s, +ls, +same, slv, sla} = f
  gen_sf(s, ls, x, same, base, tol)

def face_tg(use: Bool, f: Ty.Face, +x: Ctx, +ps: B.Tb<&2, V.Point>, +bbase: Nat, +gbase: Nat, +tol: TL) -> TGO:
  match use:
    case True{}: gen_face(f, x, gbase, tol)
    case False{}: TGO{face_tris(f, x, ps, bbase), [], True{}, fs0()}

def gt_nt(+a: TGO) -> Nat:
  TGO{+ts, ps, ok, st} = a
  List.length(&2, Tri, ts)

def sk_s(s: G.GVal) -> String:
  match s:
    case G.GV_pl{w}: "plane"
    case G.GV_cy{w}: "cylinder"
    case G.GV_co{w}: "cone"
    case G.GV_sp{w}: "sphere"
    case G.GV_to{w}: "torus"
    case G.GV_bp{w}: "bicubic"
    case G.GV_nb{w}: "nurbs"
    case G.GV_hx{w}: "helicoid"
    case _: "other"

def fa_sk(f: Ty.Face) -> String:
  Ty.Fa{g, +s, ls, same, slv, sla} = f
  sk_s(s)

def fg_add(+r: TGO, +k: String, +b: FG) -> FG:
  FG{+g, +ns, +ks} = b
  FG{gt_add(r, g), gt_nt(r) <> ns, k <> ks}

type FI is Data:
  FI{ f: Ty.Face, bb: Nat, i: Nat, w: Nat }

type FC is Data:
  FC{ x: Ctx, ps: B.Tb<&2, V.Point>, g0: Nat, tol: TL }

type FR is Data:
  FR{ r: TGO, k: String }

def fa_w(f: Ty.Face) -> Nat:
  Ty.Fa{g, s, +ls, same, slv, sla} = f
  +n = List.length(&2, Ty.HLoop, ls)
  Nat.mul(n, n)

def est_grid_go(on: Bool, +s: G.GVal, +ls: List<&2, Ty.HLoop>, +x: Ctx, +tol: TL) -> Nat:
  match on:
    case False{}: 0n
    case True{}:
      +rs = rings(ls, x)
      +sf = sph_pick(KS.sf_of(s), rs)
      +g = gs_of(sf, rs)
      +qs = wss_q(rings_ws_w(rs, rw_rings(rs, g), g, 0.0f64, True{}, 1.0f64), 0n)
      +gd = gd_of(qs_bb(qs, [f_inf(), F64.neg(f_inf()), f_inf(), F64.neg(f_inf())]), dx_steps(sf, g, tol), 1.0f64)
      Nat.mul(2n, Nat.mul(gd_nu(gd), gd_nv(gd)))

def est_hx(s: G.GVal, +ls: List<&2, Ty.HLoop>, +x: Ctx, +tol: TL) -> Nat:
  match s:
    case G.GV_hx{+w}:
      +rs = rings(ls, x)
      +k = hk_of(w, rs)
      +n = sd_n0(sd_go(Ty.lp_ces(ctx_lp_at(x, hl_i(hl_hd(ls)))), x, k, Sd{[], [], [], [], True{}}))
      Nat.add(Nat.mul(Nat.mul(2n, m_of(k, tol)), k_of(k, tol, n)), Nat.mul(2n, rings_n(rs)))
    case _: 0n

def est_bp(s: G.GVal, +tol: TL) -> Nat:
  match s:
    case G.GV_bp{+w}: Nat.mul(2n, bp_cap(w, tol))
    case _: 0n

def est_grid(f: Ty.Face, +x: Ctx, +tol: TL) -> Nat:
  Ty.Fa{g, +s, +ls, same, slv, sla} = f
  +k = KS.sf_kind(KS.sf_of(s))
  Nat.add(Nat.add(est_grid_go(Bool.or(U64.is_eq(k, 4u64), U64.is_eq(k, 5u64)), s, ls, x, tol), est_hx(s, ls, x, tol)), est_bp(s, tol))

type EG is Data:
  EG{ e: Nat, g: Nat }

type EGC is Data:
  EGC{ x: Ctx, tol: TL }

def eg_job(c: EGC, f: Ty.Face) -> EG:
  EGC{+x, +tol} = c
  Ty.Fa{+g, +s, +ls, +same, +slv, +sla} = f
  +h = {Ty.Fa{g, s, ls, same, slv, sla} : Ty.Face}
  EG{est_face(h, x), est_grid(h, x, tol)}

def egs_of(+fs: List<&2, Ty.Face>, +x: Ctx, +tol: TL) -> List<&2, EG>:
  B.pmap_g(~Ty.Face, ~EGC, ~EG, ~eg_job, 1, EGC{x, tol}, fs)

def eg_sum(xs: List<&2, EG>) -> Nat:
  match xs:
    case []: 0n
    case +h <> t:
      EG{+e, +g} = h
      Nat.add(Nat.add(e, g), eg_sum(t))

def fis_e(fs: List<&2, Ty.Face>, es: List<&2, EG>, +bb: Nat, +x: Ctx, +i: Nat) -> List<&2, FI>:
  match fs:
    case []: []
    case +f <> t:
      match es:
        case []: []
        case +h <> u:
          EG{+e, +g} = h
          FI{f, bb, i, Nat.add(Nat.mul(fa_w(f), e), g)} <> fis_e(t, u, Nat.add(bb, Bool.pick(Nat, use_gen(f, x), 0n, face_bp_used(f))), x, Nat.add(i, 1n))

def fis(+fs: List<&2, Ty.Face>, +bb: Nat, +x: Ctx, +tol: TL, +i: Nat) -> List<&2, FI>:
  fis_e(fs, egs_of(fs, x, tol), bb, x, i)

def face_par(c: FC, i: FI) -> FR:
  FC{+x, +ps, +g0, +tol} = c
  FI{+f, +bb, +fi, w} = i
  FR{tg_at(face_tg(use_gen(f, x), f, x, ps, bb, g0, tol), fi), fa_sk(f)}

def fi_w(+x: FI) -> Nat:
  FI{f, bb, i, +w} = x
  w

def fi_cmp_go(+a: FI, +b: FI) -> B.Sgn:
  B.sgn_pick(Nat.is_lt(fi_w(b), fi_w(a)), Nat.is_lt(fi_w(a), fi_w(b)))

def fi_cmp(a: FI, b: FI) -> B.Sgn:
  fi_cmp_go(a, b)

def so_fi(s: B.So<&2, FI>) -> List<&2, FI>:
  B.So{ok, xs} = s
  xs

type FRI is Data:
  FRI{ i: Nat, r: FR }

def fri_i(+x: FRI) -> Nat:
  FRI{+i, r} = x
  i

def fri_cmp_go(+a: FRI, +b: FRI) -> B.Sgn:
  B.sgn_pick(Nat.is_lt(fri_i(a), fri_i(b)), Nat.is_lt(fri_i(b), fri_i(a)))

def fri_cmp(a: FRI, b: FRI) -> B.Sgn:
  fri_cmp_go(a, b)

def so_fri(s: B.So<&2, FRI>) -> List<&2, FRI>:
  B.So{ok, xs} = s
  xs

def fri_rs(xs: List<&2, FRI>) -> List<&2, FR>:
  match xs:
    case []: []
    case +x <> t:
      FRI{i, +r} = x
      r <> fri_rs(t)

def face_pi(c: FC, x: FI) -> FRI:
  FI{+f, +bb, +i, +w} = x
  FRI{i, face_par(c, FI{f, bb, i, w})}

def pile(+r: Nat) -> Nat:
  +m = Nat.mod(r, 32n)
  Bool.pick(Nat, Nat.is_lt(m, 16n), m, Nat.sub(31n, m))

def fp_sp(+c: FC, xs: List<&2, FI>) -> List<&2, FRI>:
  match xs:
    case []: []
    case x <> t:
      a b = face_pi(c, x) fp_sp(c, t)
      a <> b

def fp_all(+c: FC, +xs: List<&2, FI>) -> List<&2, FR>:
  fri_rs(so_fri(B.msort(~FRI, ~fri_cmp, fp_sp(c, so_fi(B.msort(~FI, ~fi_cmp, xs))))))

def ix_sh(+i: Nat, +g0: Nat, +d: Nat) -> Nat:
  Bool.pick(Nat, Nat.is_lt(i, g0), i, Nat.add(i, d))

def ts_sh_rev(ts: List<&2, Tri>, +g0: Nat, +d: Nat, +acc: List<&2, Tri>) -> List<&2, Tri>:
  match ts:
    case []: List.reverse(&2, Tri, acc)
    case +t <> r:
      Tri{+a, +b, +c} = t
      ts_sh_rev(r, g0, d, Tri{ix_sh(a, g0, d), ix_sh(b, g0, d), ix_sh(c, g0, d)} <> acc)

def ts_sh(ts: List<&2, Tri>, +g0: Nat, +d: Nat) -> List<&2, Tri>:
  ts_sh_rev(ts, g0, d, [])

def fr_fold(rs: List<&2, FR>, +g0: Nat, +d: Nat) -> FG:
  match rs:
    case []: FG{TGO{[], [], True{}, fs0()}, [], []}
    case +h <> t:
      FR{+tg, +k} = h
      TGO{+ts, +ps, +ok, +st} = tg
      fg_add(TGO{ts_sh(ts, g0, d), ps, ok, st}, k, fr_fold(t, g0, Nat.add(d, List.length(&2, V.Point, ps))))


def fl_show(xs: List<&2, Nat>) -> String:
  match xs:
    case []: ""
    case +x <> t: " f" ++ Nat.show(x) ++ fl_show(t)

def fw_show(xs: List<&2, FW>) -> String:
  match xs:
    case []: ""
    case +x <> t:
      FW{+i, +b, +ok} = x
      Bool.pick(String, F64.is_lt(b, 0.0f64), "", " f" ++ Nat.show(i) ++ Bool.pick(String, ok, "(bound " ++ F64.show(b) ++ ")", "(direct triangulation failed)")) ++ fw_show(t)

def fw_nf(xs: List<&2, FW>) -> Nat:
  match xs:
    case []: 0n
    case +x <> t:
      FW{i, +b, ok} = x
      Nat.add(Bool.pick(Nat, F64.is_lt(b, 0.0f64), 1n, 0n), fw_nf(t))

type EF is Data:
  EF{ k: U64, d: Bool, f: Nat }

def ef_k(+x: EF) -> U64:
  EF{+k, d, f} = x
  k

def ef_cmp(a: EF, b: EF) -> B.Sgn:
  k_cmp(ef_k(a), ef_k(b))

def ef_tri(+t: Tri, +f: Nat, +acc: List<&2, EF>) -> List<&2, EF>:
  Tri{+a, +b, +c} = t
  EF{ekey(a, b), Nat.is_lt(a, b), f} <> EF{ekey(b, c), Nat.is_lt(b, c), f} <> EF{ekey(c, a), Nat.is_lt(c, a), f} <> acc

def ef_go(f: Nat, ts: List<&2, Tri>, +ns: List<&2, Nat>, +k: Nat, +fi: Nat, +acc: List<&2, EF>) -> List<&2, EF>:
  match f:
    case 0n: acc
    case 1n+(+m):
      match ts:
        case []: acc
        case +t <> +r:
          match k:
            case 0n: ef_go(m, t <> r, n_drop(ns, 1n), n_hd(ns), Nat.add(fi, 1n), acc)
            case 1n+(+j): ef_go(m, r, ns, j, fi, ef_tri(t, Nat.sub(fi, 1n), acc))

def og_flush(+a: Nat, +b: Nat, +fs: List<&2, Nat>, +acc: List<&2, Nat>) -> List<&2, Nat>:
  Bool.pick(List<&2, Nat>, Bool.and(Nat.is_eq(a, 1n), Nat.is_eq(b, 1n)), acc, List.append(&2, Nat, fs, acc))

def og_go(xs: List<&2, EF>, +k: U64, +na: Nat, +nb: Nat, +fs: List<&2, Nat>, +acc: List<&2, Nat>) -> List<&2, Nat>:
  match xs:
    case []: og_flush(na, nb, fs, acc)
    case +x <> t:
      EF{+kx, +dx, +fx} = x
      +same = U64.is_eq(kx, k)
      +a0 = Bool.pick(Nat, same, na, 0n)
      +b0 = Bool.pick(Nat, same, nb, 0n)
      og_go(t, kx, Bool.pick(Nat, dx, Nat.add(a0, 1n), a0), Bool.pick(Nat, dx, b0, Nat.add(b0, 1n)),
        Bool.pick(List<&2, Nat>, same, fx <> fs, [fx]), Bool.pick(List<&2, Nat>, same, acc, og_flush(na, nb, fs, acc)))

def so_ef(s: B.So<&2, EF>) -> List<&2, EF>:
  B.So{ok, xs} = s
  xs

def n_cmp_go(+a: Nat, +b: Nat) -> B.Sgn:
  B.sgn_pick(Nat.is_lt(a, b), Nat.is_lt(b, a))

def n_cmp(a: Nat, b: Nat) -> B.Sgn:
  n_cmp_go(a, b)

def so_n(s: B.So<&2, Nat>) -> List<&2, Nat>:
  B.So{ok, xs} = s
  xs

def n_uniq(xs: List<&2, Nat>, +prev: Nat) -> List<&2, Nat>:
  match xs:
    case []: []
    case +x <> t:
      +rest = n_uniq(t, x)
      Bool.pick(List<&2, Nat>, Nat.is_eq(x, prev), rest, x <> rest)

def open_faces(+ts: List<&2, Tri>, +ns: List<&2, Nat>) -> String:
  +es = so_ef(B.msort(~EF, ~ef_cmp, ef_go(Nat.add(Nat.add(List.length(&2, Tri, ts), List.length(&2, Nat, ns)), 1n), ts, ns, 0n, 0n, [])))
  +fs = so_n(B.msort(~Nat, ~n_cmp, og_go(es, 0u64, 0n, 0n, [], [])))
  Bool.pick(String, Nat.is_eq(List.length(&2, Nat, fs), 0n), "", ": open edges on faces" ++ fl_show(n_take(n_uniq(fs, 4294967295n), 12n)))

def fr_ts(rs: List<&2, FR>, +g0: Nat, +d: Nat) -> List<&2, Tri>:
  match rs:
    case []: []
    case +h <> t:
      FR{+tg, k} = h
      TGO{+ts, +ps, ok, st} = tg
      List.append(&2, Tri, ts_sh(ts, g0, d), fr_ts(t, g0, Nat.add(d, List.length(&2, V.Point, ps))))

def fr_ns(rs: List<&2, FR>) -> List<&2, Nat>:
  match rs:
    case []: []
    case +h <> t:
      FR{+tg, k} = h
      gt_nt(tg) <> fr_ns(t)

def fr_is_bicubic(h: FR) -> Bool:
  FR{tg, +k} = h
  String.eq(k, "bicubic")

def fr_seeded_zz(rs: List<&2, FR>, zz: Bool) -> Bool:
  match rs:
    case []: zz
    case +h <> t:
      match zz:
        case True{}: True{}
        case False{}: fr_seeded_zz(t, fr_is_bicubic(h))

def fr_seeded(rs: List<&2, FR>) -> Bool:
  fr_seeded_zz(rs, False{})

def bad_ts(+ts: List<&2, Tri>, +ns: List<&2, Nat>) -> List<&2, Nat>:
  n_uniq(so_n(B.msort(~Nat, ~n_cmp, og_go(so_ef(B.msort(~EF, ~ef_cmp, ef_go(Nat.add(Nat.add(List.length(&2, Tri, ts), List.length(&2, Nat, ns)), 1n), ts, ns, 0n, 0n, []))), 0u64, 0n, 0n, [], []))), 4294967295n)

def bad_cl(cl: Bool, +rs: List<&2, FR>, +g0: Nat) -> List<&2, Nat>:
  match cl:
    case True{}: []
    case False{}: bad_ts(fr_ts(rs, g0, 0n), fr_ns(rs))

type FK is Data:
  FK{ r: FR, d: Nat }

def fr_np(z: Nat, r: FR) -> Nat:
  FR{+tg, k} = r
  TGO{ts, +ps, ok, st} = tg
  List.length(&2, V.Point, ps)

def fk_of(rs: List<&2, FR>, ns: List<&2, Nat>, +d: Nat) -> List<&2, FK>:
  match rs:
    case []: []
    case +r <> t:
      match ns:
        case []: []
        case +n <> u: FK{r, d} <> fk_of(t, u, Nat.add(d, n))

def bb_cat(xs: List<&2, ByteBuf>, acc: ByteBuf) -> ByteBuf:
  match xs:
    case []: acc
    case x <> t: bb_cat(t, ByteBuf.append(acc, x))

type CK is Data:
  CK{ ok: Bool, bb: ByteBuf }

def ck_base(+x: U64, +lim: U64) -> Bool:
  U64.is_lt(U64.mod(U64.div(x, 2u64), 4294967296u64), lim)

type CKS is Data:
  CKS{ prev: U64, need: Bool, ok: Bool, first: Bool, bb: ByteBuf }

def ck_step(base: Bool, +x: U64, st: CKS) -> CKS:
  match base:
    case True{}:
      CKS{+prev, +need, +ok, +first, bb} = st
      CKS{prev, need, ok, first, ByteBuf.push_u64_le(bb, x)}
    case False{}:
      CKS{+prev, +need, +ok, +first, bb} = st
      +inc = Bool.or(first, U64.is_lt(prev, x))
      +odd = U64.is_eq(U64.mod(x, 2u64), 1u64)
      +pair = Bool.pick(Bool, need, U64.is_eq(x, U64.add(prev, 1u64)), Bool.not(odd))
      CKS{x, Bool.and(Bool.not(need), Bool.and(Bool.not(odd), Bool.not(uk_self(x)))), Bool.and(ok, Bool.and(inc, pair)), False{}, bb}

def ck_go(rem: Nat, +i: U32, +ks: ByteBuf, +lim: U64, st: CKS) -> CK:
  match rem:
    case 0n:
      CKS{prev, need, ok, first, bb} = st
      CK{Bool.and(ok, Bool.not(need)), bb}
    case 1n+m:
      +x = ByteBuf.get_u64_le(ks, i)
      ck_go(m, U32.add(i, 1), ks, lim, ck_step(ck_base(x, lim), x, st))

def fk_ck(g0: Nat, x: FK) -> CK:
  FK{+r, +d} = x
  FR{+tg, k} = r
  TGO{+ts, ps, ok, st} = tg
  +g = g0
  +sh = ts_sh(ts, g, d)
  +ks = ByteBuf.sort_u64_le(und_es_bb(sh, ByteBuf.with_cap(U32.mul(U32.from_nat(List.length(&2, Tri, sh)), 24))))
  +lim = U64.from_nat(g)
  ck_go(U32.to_nat(U32.div(ByteBuf.len(ks), 8)), 0, ks, lim, CKS{0u64, False{}, True{}, True{}, ByteBuf.empty()})

def ck_all(xs: List<&2, CK>) -> Bool:
  match xs:
    case []: True{}
    case x <> t:
      match x:
        case CK{ok, bb}:
          match ok:
            case False{}: False{}
            case True{}: ck_all(t)

def ck_bbs(xs: List<&2, CK>) -> List<&2, ByteBuf>:
  match xs:
    case []: []
    case +x <> t:
      CK{ok, +bb} = x
      bb <> ck_bbs(t)

def closed_rs(+rs: List<&2, FR>, +g0: Nat) -> Bool:
  +ns = B.pmap_g(~FR, ~Nat, ~Nat, ~fr_np, 1, 0n, rs)
  +cks = B.pmap_g(~FK, ~Nat, ~CK, ~fk_ck, 1, g0, fk_of(rs, ns, 0n))
  +ks = ByteBuf.sort_u64_le(bb_cat(ck_bbs(cks), ByteBuf.empty()))
  Bool.and(ck_all(cks), cs_go_bb(U32.to_nat(U32.div(ByteBuf.len(ks), 8)), 0, ks, 0u64, False{}, True{}, True{}))

def bad_go(seeded: Bool, +rs: List<&2, FR>, +g0: Nat) -> List<&2, Nat>:
  match seeded:
    case False{}: []
    case True{}: bad_cl(closed_rs(rs, g0), rs, g0)

def bad_of(+rs: List<&2, FR>, +g0: Nat) -> List<&2, Nat>:
  bad_go(fr_seeded(rs), rs, g0)

def n_has_zz(xs: List<&2, Nat>, zz: Bool, +v: Nat) -> Bool:
  match xs:
    case []: zz
    case +h <> t:
      match zz:
        case True{}: True{}
        case False{}: n_has_zz(t, Nat.is_eq(h, v), v)

def n_has(xs: List<&2, Nat>, +v: Nat) -> Bool:
  n_has_zz(xs, False{}, v)

def fi_idx(+x: FI) -> Nat:
  FI{f, bb, +i, w} = x
  i

def fi_sel(xs: List<&2, FI>, +bad: List<&2, Nat>, +acc: List<&2, FI>) -> List<&2, FI>:
  match xs:
    case []: acc
    case +x <> t: fi_sel(t, bad, Bool.pick(List<&2, FI>, n_has(bad, fi_idx(x)), x <> acc, acc))

def fr_hd(xs: List<&2, FR>, +d: FR) -> FR:
  match xs:
    case []: d
    case +h <> t: h

def fr_tl(xs: List<&2, FR>) -> List<&2, FR>:
  match xs:
    case []: []
    case h <> +t: t

def fr_rev(xs: List<&2, FR>, +acc: List<&2, FR>) -> List<&2, FR>:
  match xs:
    case []: acc
    case +h <> +t: fr_rev(t, h <> acc)

def fr_merge(rs: List<&2, FR>, +i: Nat, +bad: List<&2, Nat>, +fx: List<&2, FR>, +acc: List<&2, FR>) -> List<&2, FR>:
  match rs:
    case []: fr_rev(acc, [])
    case +r <> +rt:
      +hit = n_has(bad, i)
      fr_merge(rt, Nat.add(i, 1n), bad, Bool.pick(List<&2, FR>, hit, fr_tl(fx), fx), Bool.pick(FR, hit, fr_hd(fx, r), r) <> acc)

def fr_fix(bad: List<&2, Nat>, +rs: List<&2, FR>, +it: List<&2, FI>, +x: Ctx, +ps: B.Tb<&2, V.Point>, +g0: Nat, +tol: TL) -> List<&2, FR>:
  match bad:
    case []: rs
    case +h <> +t: fr_merge(rs, 0n, h <> t, fp_all(FC{x, ps, g0, tl_off(tol)}, fi_sel(it, h <> t, [])), [])

def faces_tg(fs: List<&2, Ty.Face>, +x: Ctx, +ps: B.Tb<&2, V.Point>, +bbase: Nat, +gbase: Nat, +tol: TL) -> FG:
  +it = fis(fs, bbase, x, tol, 0n)
  +rs = fp_all(FC{x, ps, gbase, tol}, it)
  fr_fold(fr_fix(bad_of(rs, gbase), rs, it, x, ps, gbase, tol), gbase, 0n)

def pri_out(ok: Bool, +ts: List<&2, Tri>, +ns: List<&2, Nat>, +r: M10.Tres) -> M10.Tres:
  match ok:
    case True{}: r
    case False{}:
      M10.Tres{+k, +w, +obj, +nv, +nt, +est, +chord, +ang, +nsamp} = r
      M10.Tres{False{}, "tess-mesh-not-closed" ++ open_faces(ts, ns), obj, nv, nt, est, chord, ang, nsamp}

def fs_ch(+s: FS) -> F64:
  FS{+ch, cs, pd, pg, pr, rl} = s
  ch

def fs_note(+s: FS) -> String:
  FS{ch, +cs, +pd, +pg, +pr, +rl} = s
  "faces direct=" ++ Nat.show(pd) ++ " grid=" ++ Nat.show(pg) ++ " refined=" ++ Nat.show(Nat.sub(pr, fw_nf(rl))) ++ fw_show(rl) ++ " freeform=" ++ Nat.show(fw_nf(rl)) ++
    Bool.pick(String, Nat.is_eq(pr, 0n), " chord-bound=certified", Bool.pick(String, Nat.is_eq(pr, fw_nf(rl)), " chord-bound=certified-on-analytic-faces,sampled-on-freeform", " chord-bound=sampled-on-refined-faces")) ++
    " normal-dev=" ++ F64.show(KS.fatan2(F64.sqrt(F64.max(0.0f64, F64.sub(1.0f64, F64.mul(cs, cs)))), cs))

type WP is Data:
  WP{ k: F64, x: F64, y: F64, z: F64, i: Nat }

def wp_k(+a: WP) -> F64:
  WP{+k, x, y, z, i} = a
  k

def wp_cmp_go(+a: WP, +b: WP) -> B.Sgn:
  +ka = wp_k(a)
  +kb = wp_k(b)
  B.sgn_pick(F64.is_lt(ka, kb), F64.is_lt(kb, ka))

def wp_cmp(a: WP, b: WP) -> B.Sgn:
  wp_cmp_go(a, b)

def so_wp(s: B.So<&2, WP>) -> List<&2, WP>:
  B.So{ok, xs} = s
  xs

def wp_d(+a: WP, +b: WP) -> F64:
  WP{ak, +ax, +ay, +az, ai} = a
  WP{bk, +bx, +by, +bz, bi} = b
  +dx = F64.sub(ax, bx)
  +dy = F64.sub(ay, by)
  +dz = F64.sub(az, bz)
  F64.sqrt(F64.add(F64.mul(dx, dx), F64.add(F64.mul(dy, dy), F64.mul(dz, dz))))

def wp_i(+a: WP) -> Nat:
  WP{k, x, y, z, +i} = a
  i

def win_cut_acc(stop: Bool, +w: WP, acc: List<&2, WP>) -> List<&2, WP>:
  match stop:
    case True{}: acc
    case False{}: w <> acc

def win_cut_zz(ws: List<&2, WP>, done: Bool, acc: List<&2, WP>, +kmin: F64) -> List<&2, WP>:
  match ws:
    case []: List.reverse(&2, WP, acc)
    case +w <> t:
      match done:
        case True{}: List.reverse(&2, WP, acc)
        case False{}:
          +stop = F64.is_lt(wp_k(w), kmin)
          win_cut_zz(t, stop, win_cut_acc(stop, w, acc), kmin)

def win_cut(ws: List<&2, WP>, +kmin: F64) -> List<&2, WP>:
  win_cut_zz(ws, False{}, [], kmin)

def win_rep(ws: List<&2, WP>, +x: WP, +eps: F64, +own: Nat) -> Nat:
  match ws:
    case []: own
    case +w <> t:
      +r = win_rep(t, x, eps, own)
      Bool.pick(Nat, F64.is_lt(wp_d(w, x), eps), wp_i(w), r)

def wm(+m: B.Tb<&2, Nat>, +i: Nat) -> Nat:
  B.tb_get(Nat, m, U32.from_nat(i))

def wt_deg(+t: Tri) -> Bool:
  Tri{+a, +b, +c} = t
  Bool.or(Nat.is_eq(a, b), Bool.or(Nat.is_eq(b, c), Nat.is_eq(c, a)))

type FO is Data:
  FO{ r: FR, d: Nat }

type FOL is Data:
  FOL{ xs: List<&2, FO>, ok: Bool, st: FS }

def fol_xs(+x: FOL) -> List<&2, FO>:
  FOL{+xs, ok, st} = x
  xs

def fol_ok(+x: FOL) -> Bool:
  FOL{xs, +ok, st} = x
  ok

def fol_st(+x: FOL) -> FS:
  FOL{xs, ok, +st} = x
  st

def ns_tl(xs: List<&2, Nat>) -> List<&2, Nat>:
  match xs:
    case []: []
    case x <> +t: t

def fo_go(rs: List<&2, FR>, +ns: List<&2, Nat>, +d: Nat) -> FOL:
  match rs:
    case []: FOL{[], True{}, fs0()}
    case +h <> t:
      FR{+tg, +k} = h
      TGO{+ts, +ps, +ok, +st} = tg
      +r = fo_go(t, ns_tl(ns), Nat.add(d, n_hd(ns)))
      FOL{FO{FR{TGO{ts, ps, ok, st}, k}, d} <> fol_xs(r), Bool.and(ok, fol_ok(r)), fs_add(st, fol_st(r))}

def fol_of(+r2: List<&2, FR>) -> FOL:
  fo_go(r2, B.pmap_g(~FR, ~Nat, ~Nat, ~fr_np, 1, 0n, r2), 0n)

def faces_fo(fs: List<&2, Ty.Face>, eg: List<&2, EG>, +x: Ctx, +ps: B.Tb<&2, V.Point>, +bbase: Nat, +gbase: Nat, +tol: TL) -> FOL:
  +it = fis_e(fs, eg, bbase, x, 0n)
  +rs = fp_all(FC{x, ps, gbase, tol}, it)
  fol_of(fr_fix(bad_of(rs, gbase), rs, it, x, ps, gbase, tol))

type PF is Data:
  PF{ ts: List<&2, Tri>, ps: List<&2, V.Point>, k: String, nt: Nat }

def pf_sh(g0: Nat, x: FO) -> PF:
  FO{+r, +d} = x
  FR{+tg, +k} = r
  TGO{+ts, +ps, ok, st} = tg
  +t2 = ts_sh(ts, g0, d)
  PF{t2, ps, k, List.length(&2, Tri, t2)}

type WM is Data:
  WM{ i: Nat, r: Nat }

def wd_sp(xs: List<&2, WP>, +win: List<&2, WP>, +eps: F64, +acc: List<&2, WM>) -> List<&2, WM>:
  match xs:
    case []: acc
    case +x <> t:
      +w2 = win_cut(win, F64.sub(wp_k(x), F64.mul(2.0f64, eps)))
      +r = win_rep(w2, x, eps, wp_i(x))
      +own = Nat.is_eq(r, wp_i(x))
      wd_sp(t, Bool.pick(List<&2, WP>, own, x <> w2, w2), eps, Bool.pick(List<&2, WM>, own, acc, WM{wp_i(x), r} <> acc))

def n_tl(h: Bool, xs: List<&2, Nat>) -> List<&2, Nat>:
  match h:
    case False{}: xs
    case True{}:
      match xs:
        case []: []
        case x <> +t: t

type CL is Data:
  CL{ ok: Bool, es: List<&2, U64> }

type PW is Data:
  PW{ ts: List<&2, Tri>, ps: List<&2, V.Point>, k: String, n: Nat, ok: Bool, es: List<&2, U64> }

def pw_ts(+x: PW) -> List<&2, Tri>:
  PW{+ts, ps, k, n, ok, es} = x
  ts

def pw_n(+x: PW) -> Nat:
  PW{ts, ps, k, +n, ok, es} = x
  n

def cl_ok(+x: CL) -> Bool:
  CL{+ok, es} = x
  ok

def cl_es(+x: CL) -> List<&2, U64>:
  CL{ok, +es} = x
  es

type PWS is Data:
  PWS{ ns: List<&2, Nat>, es: ByteBuf, ok: Bool, nt: Nat }

def pws_ns(+s: PWS) -> List<&2, Nat>:
  PWS{+ns, es, ok, nt} = s
  ns

def pws_es(+s: PWS) -> ByteBuf:
  PWS{ns, +es, ok, nt} = s
  es

def pws_ok(+s: PWS) -> Bool:
  PWS{ns, es, +ok, nt} = s
  ok

def pws_nt(+s: PWS) -> Nat:
  PWS{ns, es, ok, +nt} = s
  nt

def pw_es_bb(z: U32, x: PW) -> ByteBuf:
  PW{ts, ps, k, n, ok, +es} = x
  u64s_to_bb(es, ByteBuf.with_cap(U32.mul(B.ulen(U64, es), 8)))

def pws_acc(xs: List<&2, PW>, +ns: List<&2, Nat>, +ok: Bool, +nt: Nat, bb: ByteBuf) -> PWS:
  match xs:
    case []: PWS{List.reverse(&2, Nat, ns), bb, ok, nt}
    case +x <> t:
      PW{ts, ps, k, +n, +ok1, es} = x
      pws_acc(t, n <> ns, Bool.and(ok1, ok), Nat.add(n, nt), bb)

def pws_go(+xs: List<&2, PW>) -> PWS:
  pws_acc(xs, [], True{}, 0n, bb_cat(B.pmap_g(~PW, ~U32, ~ByteBuf, ~pw_es_bb, 1, 0, xs), ByteBuf.empty()))

def pw_cat(xs: List<&2, PW>) -> List<&2, Tri>:
  match xs:
    case []: []
    case +x <> t: List.append(&2, Tri, pw_ts(x), pw_cat(t))

def pws_closed_go(ok: Bool, es: ByteBuf) -> Bool:
  match ok:
    case False{}: False{}
    case True{}:
      +ks = ByteBuf.sort_u64_le(es)
      cs_go_bb(U32.to_nat(U32.div(ByteBuf.len(ks), 8)), 0, ks, 0u64, False{}, True{}, True{})

def pws_closed(+s: PWS) -> Bool:
  pws_closed_go(pws_ok(s), pws_es(s))

type PS is Data:
  PS{ x: PW, h: Bool, i: Nat }

type HF is Data:
  HF{ xs: List<&2, PS>, any: Bool }

def hf_xs(+x: HF) -> List<&2, PS>:
  HF{+xs, any} = x
  xs

def hf_any(+x: HF) -> Bool:
  HF{xs, +any} = x
  any

def hf_go(xs: List<&2, PW>, +i: Nat) -> HF:
  match xs:
    case []: HF{[], False{}}
    case +x <> t:
      +r = hf_go(t, Nat.add(i, 1n))
      +a = Bool.or(Nat.is_lt(0n, pw_n(x)), hf_any(r))
      HF{PS{x, a, i} <> hf_xs(r), a}

type SS is Data:
  SS{ v: String, f: String }

def ps_str(pl: M.Pl, y: PS) -> SS:
  PS{+x, +h, +i} = y
  PW{+ts, +ps, +k, n, ok, es} = x
  SS{obj_vs(ps, pl, ""), Bool.pick(String, h, "g f" ++ Nat.show(i) ++ " " ++ k ++ "\n", "") ++ obj_fs(ts, "")}

def ss_vcat(xs: List<&2, SS>, +tail: List<&2, String>) -> List<&2, String>:
  match xs:
    case []: tail
    case +x <> t:
      SS{+v, f} = x
      v <> ss_vcat(t, tail)

def ss_fcat(xs: List<&2, SS>, +tail: List<&2, String>) -> List<&2, String>:
  match xs:
    case []: tail
    case +x <> t:
      SS{v, +f} = x
      f <> ss_fcat(t, tail)

def pws_out(ok: Bool, +xs: List<&2, PW>, +s: PWS, +r: M10.Tres) -> M10.Tres:
  match ok:
    case True{}: r
    case False{}: pri_out(False{}, pw_cat(xs), pws_ns(s), r)

def wa_init(rem: Nat, +i: U32, a: Array<U64>) -> Array<U64>:
  match rem:
    case 0n: a
    case 1n+j: wa_init(j, U32.add(i, 1), Array.set(U64, a, i, U64{i, 0}))

def wa_set_rep(g: Array<U64> & U64, +iu: U32, +ru: U32) -> Array<U64>:
  (a, cur) = g
  U64{lo, +hi} = cur
  Array.set(U64, a, iu, U64{ru, hi})

def wa_set_tg(g: Array<U64> & U64, +ru: U32) -> Array<U64>:
  (a, cur) = g
  U64{+lo, hi} = cur
  Array.set(U64, a, ru, U64{lo, 1})

def wa_apply(ws: List<&2, WM>, a: Array<U64>) -> Array<U64>:
  match ws:
    case []: a
    case +w <> t:
      WM{+i, +r} = w
      +iu = U32.from_nat(i)
      +ru = U32.from_nat(r)
      wa_apply(t, wa_set_tg(Array.get(U64, wa_set_rep(Array.get(U64, a, iu), iu, ru), ru), ru))

def wk_of(+x: F64, +y: F64, +z: F64) -> F64:
  F64.add(F64.mul(0.8017f64, x), F64.add(F64.mul(0.4561f64, y), F64.mul(0.3863f64, z)))

def wk_ord(+k: F64) -> U64:
  +b = F64.bits(F64.add(k, 0.0f64))
  +s = U64.shln(1u64, 63n)
  Bool.pick(U64, U64.is_lt(b, s), U64.or(b, s), U64.not(b))

type WJ is Data:
  WJ{ ps: List<&2, V.Point>, o: Nat }

type WB is Data:
  WB{ kb: ByteBuf, db: ByteBuf }

def wb_go(ps: List<&2, V.Point>, +b: Nat, +i: Nat, kb: ByteBuf, db: ByteBuf) -> WB:
  match ps:
    case []: WB{kb, db}
    case +p <> t:
      +x = V.pt_x(p)
      +y = V.pt_y(p)
      +z = V.pt_z(p)
      +k = wk_of(x, y, z)
      wb_go(t, b, Nat.add(i, 1n), ByteBuf.push_u64_le(kb, U64.or(U64.shln(U64.shrn(wk_ord(k), b), b), U64.from_nat(i))),
        ByteBuf.push_u64_le(ByteBuf.push_u64_le(ByteBuf.push_u64_le(ByteBuf.push_u64_le(db, F64.bits(k)), F64.bits(x)), F64.bits(y)), F64.bits(z)))

def wb_job(b: Nat, j: WJ) -> WB:
  WJ{+ps, +o} = j
  +n = U32.from_nat(List.length(&2, V.Point, ps))
  wb_go(ps, b, o, ByteBuf.with_cap(U32.mul(n, 8)), ByteBuf.with_cap(U32.mul(n, 32)))

def wb_kbs(xs: List<&2, WB>) -> List<&2, ByteBuf>:
  match xs:
    case []: []
    case +x <> t:
      WB{+kb, db} = x
      kb <> wb_kbs(t)

def wb_dbs(xs: List<&2, WB>) -> List<&2, ByteBuf>:
  match xs:
    case []: []
    case +x <> t:
      WB{kb, +db} = x
      db <> wb_dbs(t)

def wj_ch(cs: List<&2, List<&2, V.Point>>, +o: Nat, +tail: List<&2, WJ>) -> List<&2, WJ>:
  match cs:
    case []: tail
    case +c <> t: WJ{c, o} <> wj_ch(t, Nat.add(o, List.length(&2, V.Point, c)), tail)

def wj_fos(xs: List<&2, FO>, +g0: Nat) -> List<&2, WJ>:
  match xs:
    case []: []
    case +x <> t:
      FO{+r, +d} = x
      FR{+tg, k} = r
      TGO{ts, +ps, ok, st} = tg
      WJ{ps, Nat.add(g0, d)} <> wj_fos(t, g0)

def fo_one(+x: FO) -> Nat:
  FO{+r, +d} = x
  FR{+tg, k} = r
  TGO{ts, +ps, ok, st} = tg
  Nat.add(d, List.length(&2, V.Point, ps))

def fo_end(xs: List<&2, FO>) -> Nat:
  match xs:
    case []: 0n
    case +x <> +t:
      match t:
        case []: fo_one(x)
        case _: fo_end(t)

def nb_go(f: Nat, done: Bool, +n: U64, +b: Nat) -> Nat:
  match f:
    case 0n: b
    case 1n+m:
      match done:
        case True{}: b
        case False{}:
          +b1 = Nat.add(b, 1n)
          nb_go(m, Bool.not(U64.is_lt(U64.shln(1u64, b1), n)), n, b1)

def nb_of(+nv: Nat) -> Nat:
  +n = U64.from_nat(nv)
  nb_go(64n, Bool.not(U64.is_lt(1u64, n)), n, 0n)

type WX is Data:
  WX{ ks: ByteBuf, db: ByteBuf, b: Nat, nv: Nat }

type WR is Data:
  WR{ s: Nat, e: Nat }

type RK is Data:
  RK{ q: Nat, k: F64 }

def rk_q(+r: RK) -> Nat:
  RK{+q, k} = r
  q

def wx_nv(+x: WX) -> Nat:
  WX{ks, db, b, +nv} = x
  nv

def wx_co(+ks: ByteBuf, +b: Nat, +p: Nat) -> U64:
  U64.shrn(ByteBuf.get_u64_le(ks, U32.from_nat(p)), b)

def wx_k(+ks: ByteBuf, +db: ByteBuf, +m: U64, +p: Nat) -> F64:
  F64{ByteBuf.get_u64_le(db, U32.mul(U64.to_u32(U64.and(ByteBuf.get_u64_le(ks, U32.from_nat(p)), m)), 4))}

def wp_at(+db: ByteBuf, +i: U32) -> WP:
  +o = U32.mul(i, 4)
  WP{F64{ByteBuf.get_u64_le(db, o)}, F64{ByteBuf.get_u64_le(db, U32.add(o, 1))}, F64{ByteBuf.get_u64_le(db, U32.add(o, 2))}, F64{ByteBuf.get_u64_le(db, U32.add(o, 3))}, U32.to_nat(i)}

def rk_fwd(f: Nat, go: Bool, +x: WX, +m: U64, +c: U64, +q: Nat, +mn: F64) -> RK:
  match f:
    case 0n: RK{q, mn}
    case 1n+g:
      match go:
        case False{}: RK{q, mn}
        case True{}:
          WX{+ks, +db, +b, +nv} = x
          +q1 = Nat.add(q, 1n)
          rk_fwd(g, Bool.and(Nat.is_lt(q1, nv), U64.is_eq(wx_co(ks, b, q1), c)), WX{ks, db, b, nv}, m, c, q1, F64.min(mn, wx_k(ks, db, m, q)))

def mx_bwd(f: Nat, go: Bool, +x: WX, +m: U64, +c: U64, +q: Nat, +mx: F64) -> F64:
  match f:
    case 0n: mx
    case 1n+g:
      match go:
        case False{}: mx
        case True{}:
          WX{+ks, +db, +b, +nv} = x
          +q0 = Nat.sub(q, 1n)
          mx_bwd(g, Bool.and(Nat.is_lt(0n, q0), U64.is_eq(wx_co(ks, b, Nat.sub(q0, 1n)), c)), WX{ks, db, b, nv}, m, c, q0, F64.max(mx, wx_k(ks, db, m, q0)))

def rk_at(+x: WX, +m: U64, +p: Nat) -> RK:
  WX{+ks, +db, +b, +nv} = x
  rk_fwd(nv, True{}, WX{ks, db, b, nv}, m, wx_co(ks, b, p), p, F64.div(1.0f64, 0.0f64))

def rk_clean(+x: WX, +m: U64, +p: Nat, +mn: F64) -> Bool:
  WX{+ks, +db, +b, +nv} = x
  +q = Nat.sub(p, 1n)
  +c = wx_co(ks, b, q)
  +mx = mx_bwd(nv, Bool.and(Nat.is_lt(0n, q), U64.is_eq(wx_co(ks, b, Nat.sub(q, 1n)), c)), WX{ks, db, b, nv}, m, c, q, wx_k(ks, db, m, q))
  F64.is_lt(mx, F64.sub(mn, F64.mul(2.0f64, 1.0e-6f64)))

def rk_k(+r: RK) -> F64:
  RK{q, +k} = r
  k

type BD is Data:
  BD{ live: Bool, hit: Bool, p: Nat, q: Nat }

def bd_chk(live: Bool, +x: WX, +m: U64, +p: Nat) -> BD:
  match live:
    case False{}: BD{False{}, False{}, p, p}
    case True{}:
      +r = rk_at(x, m, p)
      BD{True{}, rk_clean(x, m, p, rk_k(r)), p, rk_q(r)}

def bd_go(f: Nat, s: BD, +x: WX, +m: U64, +lim: Nat) -> Nat:
  match f:
    case 0n: lim
    case 1n+g:
      match s:
        case BD{live, hit, +p, +q}:
          match live:
            case False{}: lim
            case True{}:
              match hit:
                case True{}: p
                case False{}: bd_go(g, bd_chk(Nat.is_lt(q, lim), x, m, q), x, m, lim)

def bd_start(same: Bool, +y: WX, +m: U64, +t: Nat, +lim: Nat) -> Nat:
  match same:
    case True{}:
      +p = rk_q(rk_at(y, m, t))
      bd_go(wx_nv(y), bd_chk(Nat.is_lt(p, lim), y, m, p), y, m, lim)
    case False{}: bd_go(wx_nv(y), bd_chk(Nat.is_lt(t, lim), y, m, t), y, m, lim)

def bd_of(+x: WX, +m: U64, +t: Nat, +lim: Nat) -> Nat:
  WX{+ks, +db, +b, +nv} = x
  bd_start(U64.is_eq(wx_co(ks, b, t), wx_co(ks, b, Nat.sub(t, 1n))), WX{ks, db, b, nv}, m, t, lim)

def wr_go(f: Nat, +x: WX, +m: U64, +c: Nat, +j: Nat, +s: Nat) -> List<&2, WR>:
  match f:
    case 0n: [WR{s, wx_nv(x)}]
    case 1n+g:
      +nv = wx_nv(x)
      +lim = Nat.div(Nat.mul(Nat.add(j, 1n), nv), c)
      +p = bd_of(x, m, Nat.div(Nat.mul(j, nv), c), lim)
      +e = Bool.pick(Nat, Nat.is_lt(p, lim), p, s)
      WR{s, e} <> wr_go(g, x, m, c, Nat.add(j, 1n), e)

type WD is Data:
  WD{ co: U64, run: List<&2, WP>, n: Nat, out: List<&2, WP> }

def wd_co(+d: WD) -> U64:
  WD{+co, run, n, out} = d
  co

def rev_onto(xs: List<&2, WP>, +acc: List<&2, WP>) -> List<&2, WP>:
  match xs:
    case []: acc
    case +x <> t: rev_onto(t, x <> acc)

def wr_fl(many: Bool, +run: List<&2, WP>, +out: List<&2, WP>) -> List<&2, WP>:
  match many:
    case False{}: rev_onto(run, out)
    case True{}: rev_onto(so_wp(B.msort(~WP, ~wp_cmp, List.reverse(&2, WP, run))), out)

def wd_push(same: Bool, +c: U64, +w: WP, +d: WD) -> WD:
  match same:
    case True{}:
      WD{co, +run, +n, +out} = d
      WD{c, w <> run, Nat.add(n, 1n), out}
    case False{}:
      WD{co, +run, +n, +out} = d
      WD{c, [w], 1n, wr_fl(Nat.is_lt(1n, n), run, out)}

def wd_dec(f: Nat, +ks: ByteBuf, +db: ByteBuf, +b: Nat, +m: U64, +p: Nat, +d: WD) -> List<&2, WP>:
  match f:
    case 0n:
      WD{co, +run, +n, +out} = d
      List.reverse(&2, WP, wr_fl(Nat.is_lt(1n, n), run, out))
    case 1n+g:
      +key = ByteBuf.get_u64_le(ks, U32.from_nat(p))
      +c = U64.shrn(key, b)
      wd_dec(g, ks, db, b, m, Nat.add(p, 1n), wd_push(U64.is_eq(c, wd_co(d)), c, wp_at(db, U64.to_u32(U64.and(key, m))), d))

def wr_job(x: WX, r: WR) -> List<&2, WM>:
  WX{+ks, +db, +b, nv} = x
  WR{+s, +e} = r
  wd_sp(wd_dec(Nat.sub(e, s), ks, db, b, U64.sub(U64.shln(1u64, b), 1u64), s, WD{0u64, [], 0n, []}), [], 1.0e-6f64, [])

def wa_apps(xs: List<&2, List<&2, WM>>, a: Array<U64>) -> Array<U64>:
  match xs:
    case []: a
    case +h <> t: wa_apps(t, wa_apply(h, a))

def wa_of(+ks: ByteBuf, +db: ByteBuf, +b: Nat, +nv: Nat) -> Array<U64>:
  +x = {WX{ks, db, b, nv} : WX}
  +c = Nat.min(64n, Nat.max(1n, Nat.div(nv, 1024n)))
  wa_apps(B.pmap_g(~WR, ~WX, ~List<&2, WM>, ~wr_job, 1, x, wr_go(Nat.sub(c, 1n), x, U64.sub(U64.shln(1u64, b), 1u64), c, 1n, 0n)),
    wa_init(nv, 0, Array.new(U64, t_arr_dep(U32.from_nat(nv)), U64{0, 0})))

def wa_rep(v: U64) -> Nat:
  U64{+lo, hi} = v
  U32.to_nat(lo)

def wa_is_tg(v: U64) -> Bool:
  U64{lo, +hi} = v
  U32.is_eq(hi, 1)

def wt_tri_c(gc: Array<U64> & U64, +ra: Nat, +rb: Nat) -> Array<U64> & Tri:
  (a3, vc) = gc
  (a3, Tri{ra, rb, wa_rep(vc)})

def wt_tri_b(gb: Array<U64> & U64, +ra: Nat, +c: Nat) -> Array<U64> & Tri:
  (a2, vb) = gb
  wt_tri_c(Array.get(U64, a2, U32.from_nat(c)), ra, wa_rep(vb))

def wt_tri_a(ga: Array<U64> & U64, +b: Nat, +c: Nat) -> Array<U64> & Tri:
  (a1, va) = ga
  wt_tri_b(Array.get(U64, a1, U32.from_nat(b)), wa_rep(va), c)

def wf_push_a(tr: Array<U64> & Tri, +acc: List<&2, Tri>) -> Array<U64> & List<&2, Tri>:
  (a, +w) = tr
  (a, Bool.pick(List<&2, Tri>, wt_deg(w), acc, w <> acc))

def wf_go_a(ts: List<&2, Tri>, st: Array<U64> & List<&2, Tri>) -> Array<U64> & List<&2, Tri>:
  match ts:
    case []:
      (a, +acc) = st
      (a, List.reverse(&2, Tri, acc))
    case +t <> u:
      Tri{+i0, +i1, +i2} = t
      (a, +acc) = st
      wf_go_a(u, wf_push_a(wt_tri_a(Array.get(U64, a, U32.from_nat(i0)), i1, i2), acc))

def v_sh_get(g: Array<U64> & U64) -> Array<U64> & Bool:
  (a, v) = g
  (a, wa_is_tg(v))

def v_sh_lt(lt: Bool, +v: U32, a: Array<U64>) -> Array<U64> & Bool:
  match lt:
    case True{}: (a, True{})
    case False{}: v_sh_get(Array.get(U64, a, v))

def uk_sh_b(ra: Array<U64> & Bool, +b: U32, +g0u: U32) -> Array<U64> & Bool:
  (a, ba) = ra
  match ba:
    case False{}: (a, False{})
    case True{}: v_sh_lt(U32.is_lt(b, g0u), b, a)

def uk_sh_go(k: U64, a: Array<U64>, +g0u: U32) -> Array<U64> & Bool:
  U64{+vb, +va} = k
  uk_sh_b(v_sh_lt(U32.is_lt(va, g0u), va, a), vb, g0u)

def uk_sh_a(+x: U64, a: Array<U64>, +g0u: U32) -> Array<U64> & Bool:
  uk_sh_go(U64.div(x, 2u64), a, g0u)

def cl_push_r(r: Array<U64> & Bool, +x: U64, +acc: List<&2, U64>) -> Array<U64> & List<&2, U64>:
  (a, sh) = r
  match sh:
    case True{}: (a, x <> U64.add(x, 1u64) <> acc)
    case False{}: (a, acc)

def cl_push_a(pr: Bool, +x: U64, a: Array<U64>, +g0u: U32, +acc: List<&2, U64>) -> Array<U64> & List<&2, U64>:
  match pr:
    case False{}: (a, x <> acc)
    case True{}: cl_push_r(uk_sh_a(x, a, g0u), x, acc)

def pf_weld_fin(r: Array<U64> & CL, +w: List<&2, Tri>, +ps: List<&2, V.Point>, +k: String) -> Array<U64> & PW:
  (a, +cl) = r
  (a, PW{w, ps, k, List.length(&2, Tri, w), cl_ok(cl), cl_es(cl)})

def cl_go_bb(rem: Nat, done: Bool, +i: U32, +n: U32, +ks: ByteBuf, +prev: U64, +first: Bool, +ok: Bool, +g0u: U32, st: Array<U64> & List<&2, U64>) -> Array<U64> & CL:
  match rem:
    case 0n:
      (a, +acc) = st
      (a, CL{ok, acc})
    case 1n+m:
      match done:
        case True{}:
          (a, +acc) = st
          (a, CL{ok, acc})
        case False{}:
          (a, +acc) = st
          +x = ByteBuf.get_u64_le(ks, i)
          +i1 = U32.add(i, 1)
          +has_y = U32.is_lt(i1, n)
          +y = Bool.pick(U64, has_y, ByteBuf.get_u64_le(ks, i1), 0u64)
          +pr = Bool.and(Bool.and(U64.is_eq(U64.mod(x, 2u64), 0u64), has_y), U64.is_eq(y, U64.add(x, 1u64)))
          +ni = Bool.pick(U32, pr, U32.add(i, 2), i1)
          cl_go_bb(m, U32.is_ge(ni, n), ni, n, ks, Bool.pick(U64, pr, y, x), False{}, Bool.and(ok, Bool.or(first, U64.is_lt(prev, x))), g0u, cl_push_a(pr, x, a, g0u, acc))

def pf_weld_cl(r: Array<U64> & List<&2, Tri>, +ps: List<&2, V.Point>, +k: String, +g0u: U32) -> Array<U64> & PW:
  (a, +w) = r
  +nt = U32.from_nat(List.length(&2, Tri, w))
  +ks = ByteBuf.sort_u64_le(und_es_bb(w, ByteBuf.with_cap(U32.mul(nt, 24))))
  +n = U32.div(ByteBuf.len(ks), 8)
  pf_weld_fin(cl_go_bb(U32.to_nat(U32.add(n, 1)), U32.is_zero(n), 0, n, ks, 0u64, True{}, True{}, g0u, (a, [])), w, ps, k)

def pf_weld_a(+g0u: U32, +x: PF, a: Array<U64>) -> Array<U64> & PW:
  PF{+ts, +ps, +k, nt} = x
  pf_weld_cl(wf_go_a(ts, (a, [])), ps, k, g0u)

type PFI is Data:
  PFI{ idx: Nat, nt: Nat, pf: PF }

type PWI is Data:
  PWI{ idx: Nat, pw: PW }

type PFD is Data:
  PFD{ b: Nat, x: PFI }

def pfi_of(xs: List<&2, PF>, +i: Nat) -> List<&2, PFI>:
  match xs:
    case []: []
    case +x <> t:
      PF{+ts, +ps, +k, +nt} = x
      PFI{i, nt, PF{ts, ps, k, nt}} <> pfi_of(t, Nat.add(i, 1n))

def pfi_nt(+x: PFI) -> Nat:
  PFI{idx, +nt, pf} = x
  nt

def pfi_cmp_go(+a: PFI, +b: PFI) -> B.Sgn:
  B.sgn_pick(Nat.is_lt(pfi_nt(b), pfi_nt(a)), Nat.is_lt(pfi_nt(a), pfi_nt(b)))

def pfi_cmp(a: PFI, b: PFI) -> B.Sgn:
  pfi_cmp_go(a, b)

def so_pfi(s: B.So<&2, PFI>) -> List<&2, PFI>:
  B.So{ok, xs} = s
  xs

def pfd_deal(xs: List<&2, PFI>, +r: Nat) -> List<&2, PFD>:
  match xs:
    case []: []
    case +x <> t: PFD{pile(r), x} <> pfd_deal(t, Nat.add(r, 1n))

type PFP is Data:
  PFP{ lo: List<&2, PFD>, hi: List<&2, PFD> }

def pfd_split(xs: List<&2, PFD>, +mid: Nat, +lo: List<&2, PFD>, +hi: List<&2, PFD>) -> PFP:
  match xs:
    case []: PFP{lo, hi}
    case +d <> t:
      PFD{+b, +x} = d
      +lt = Nat.is_lt(b, mid)
      pfd_split(t, mid, Bool.pick(List<&2, PFD>, lt, PFD{b, x} <> lo, lo), Bool.pick(List<&2, PFD>, lt, hi, PFD{b, x} <> hi))

def pfd_un(xs: List<&2, PFD>) -> List<&2, PFI>:
  match xs:
    case []: []
    case +d <> t:
      PFD{b, +x} = d
      x <> pfd_un(t)

def pfi_push(r: Array<U64> & PW, +idx: Nat, +acc: List<&2, PWI>) -> Array<U64> & List<&2, PWI>:
  (a, +pw) = r
  (a, PWI{idx, pw} <> acc)

def pfi_weld_go(xs: List<&2, PFI>, +g0u: U32, st: Array<U64> & List<&2, PWI>) -> Array<U64> & List<&2, PWI>:
  match xs:
    case []: st
    case +h <> t:
      PFI{+idx, nt, +pf} = h
      (a, +acc) = st
      pfi_weld_go(t, g0u, pfi_push(pf_weld_a(g0u, pf, a), idx, acc))

def tw_join(r1: Array<U64> & List<&2, PWI>, r2: Array<U64> & List<&2, PWI>) -> Array<U64> & List<&2, PWI>:
  (a1, +xs1) = r1
  (a2, +xs2) = r2
  (a1, List.append(&2, PWI, xs1, xs2))

def tw2_fork(ps: Array<U64> & Array<U64>, +lo: List<&2, PFD>, +hi: List<&2, PFD>, +g0u: U32) -> Array<U64> & List<&2, PWI>:
  (a1, a2) = ps
  r1 r2 = pfi_weld_go(pfd_un(lo), g0u, (a1, [])) pfi_weld_go(pfd_un(hi), g0u, (a2, []))
  tw_join(r1, r2)

def tw2_go(p: PFP, +g0u: U32, a: Array<U64>) -> Array<U64> & List<&2, PWI>:
  PFP{lo, hi} = p
  tw2_fork(Array.clone(U64, a), lo, hi, g0u)

def tw2_run(xs: List<&2, PFD>, +mid: Nat, +g0u: U32, a: Array<U64>) -> Array<U64> & List<&2, PWI>:
  tw2_go(pfd_split(xs, mid, [], []), g0u, a)

def tw4_fork(ps: Array<U64> & Array<U64>, +lo: List<&2, PFD>, +hi: List<&2, PFD>, +m1: Nat, +m2: Nat, +g0u: U32) -> Array<U64> & List<&2, PWI>:
  (a1, a2) = ps
  r1 r2 = tw2_run(lo, m1, g0u, a1) tw2_run(hi, m2, g0u, a2)
  tw_join(r1, r2)

def tw4_go(p: PFP, +m1: Nat, +m2: Nat, +g0u: U32, a: Array<U64>) -> Array<U64> & List<&2, PWI>:
  PFP{lo, hi} = p
  tw4_fork(Array.clone(U64, a), lo, hi, m1, m2, g0u)

def tw4_run(xs: List<&2, PFD>, +mid: Nat, +m1: Nat, +m2: Nat, +g0u: U32, a: Array<U64>) -> Array<U64> & List<&2, PWI>:
  tw4_go(pfd_split(xs, mid, [], []), m1, m2, g0u, a)

def tw8_fork(ps: Array<U64> & Array<U64>, +lo: List<&2, PFD>, +hi: List<&2, PFD>, +m1: Nat, +m1a: Nat, +m1b: Nat, +m2: Nat, +m2a: Nat, +m2b: Nat, +g0u: U32) -> Array<U64> & List<&2, PWI>:
  (a1, a2) = ps
  r1 r2 = tw4_run(lo, m1, m1a, m1b, g0u, a1) tw4_run(hi, m2, m2a, m2b, g0u, a2)
  tw_join(r1, r2)

def tw8_go(p: PFP, +m1: Nat, +m1a: Nat, +m1b: Nat, +m2: Nat, +m2a: Nat, +m2b: Nat, +g0u: U32, a: Array<U64>) -> Array<U64> & List<&2, PWI>:
  PFP{lo, hi} = p
  tw8_fork(Array.clone(U64, a), lo, hi, m1, m1a, m1b, m2, m2a, m2b, g0u)

def tw8_run(xs: List<&2, PFD>, +mid: Nat, +m1: Nat, +m1a: Nat, +m1b: Nat, +m2: Nat, +m2a: Nat, +m2b: Nat, +g0u: U32, a: Array<U64>) -> Array<U64> & List<&2, PWI>:
  tw8_go(pfd_split(xs, mid, [], []), m1, m1a, m1b, m2, m2a, m2b, g0u, a)

def tw16_fork(ps: Array<U64> & Array<U64>, +lo: List<&2, PFD>, +hi: List<&2, PFD>, +g0u: U32) -> Array<U64> & List<&2, PWI>:
  (a1, a2) = ps
  r1 r2 = tw8_run(lo, 4n, 2n, 1n, 3n, 6n, 5n, 7n, g0u, a1) tw8_run(hi, 12n, 10n, 9n, 11n, 14n, 13n, 15n, g0u, a2)
  tw_join(r1, r2)

def pwi_idx(+x: PWI) -> Nat:
  PWI{+idx, pw} = x
  idx

def pwi_cmp_go(+a: PWI, +b: PWI) -> B.Sgn:
  B.sgn_pick(Nat.is_lt(pwi_idx(a), pwi_idx(b)), Nat.is_lt(pwi_idx(b), pwi_idx(a)))

def pwi_cmp(a: PWI, b: PWI) -> B.Sgn:
  pwi_cmp_go(a, b)

def so_pwi(s: B.So<&2, PWI>) -> List<&2, PWI>:
  B.So{ok, xs} = s
  xs

def pwi_un(xs: List<&2, PWI>) -> List<&2, PW>:
  match xs:
    case []: []
    case +h <> t:
      PWI{idx, +pw} = h
      pw <> pwi_un(t)

def tw16_fin(r: Array<U64> & List<&2, PWI>) -> List<&2, PW>:
  (a, +xs) = r
  pwi_un(so_pwi(B.msort(~PWI, ~pwi_cmp, xs)))

def pfd_z(c: U32, x: PFD) -> Nat:
  0n

def tw16_end(zs: List<&2, Nat>, r: Array<U64> & List<&2, PWI>) -> List<&2, PW>:
  tw16_fin(r)

def tw16_go(p: PFP, +g0u: U32, a: Array<U64>) -> List<&2, PW>:
  PFP{+lo, +hi} = p
  r = tw16_fork(Array.clone(U64, a), lo, hi, g0u)
  tw16_end(B.pmap_g(~PFD, ~U32, ~Nat, ~pfd_z, 8, 0, List.append(&2, PFD, lo, hi)), r)

type VPC is Data:
  VPC{ ch: List<&2, V.Point>, rest: List<&2, V.Point> }

def vpc_ch(+r: VPC) -> List<&2, V.Point>:
  VPC{ch, rest} = r
  ch

def vpc_rest(+r: VPC) -> List<&2, V.Point>:
  VPC{ch, rest} = r
  rest

def vp_take(n: Nat, xs: List<&2, V.Point>, +acc: List<&2, V.Point>) -> VPC:
  match n:
    case 0n: VPC{List.reverse(&2, V.Point, acc), xs}
    case 1n+m:
      match xs:
        case []: VPC{List.reverse(&2, V.Point, acc), []}
        case +h <> t: vp_take(m, t, h <> acc)

def vp_split_go(fuel: Nat, xs: List<&2, V.Point>, +sz: Nat, +acc: List<&2, List<&2, V.Point>>) -> List<&2, List<&2, V.Point>>:
  match fuel:
    case 0n: List.reverse(&2, List<&2, V.Point>, acc)
    case 1n+m:
      match xs:
        case []: List.reverse(&2, List<&2, V.Point>, acc)
        case +h <> t:
          +r = vp_take(sz, h <> t, [])
          vp_split_go(m, vpc_rest(r), sz, vpc_ch(r) <> acc)

def vp_split(+xs: List<&2, V.Point>, +sz: Nat) -> List<&2, List<&2, V.Point>>:
  vp_split_go(Nat.add(Nat.div(List.length(&2, V.Point, xs), sz), 2n), xs, sz, [])

def pfs_weld_arr(+g0: Nat, +pfs: List<&2, PF>, a: Array<U64>) -> List<&2, PW>:
  +ds = pfd_deal(so_pfi(B.msort(~PFI, ~pfi_cmp, pfi_of(pfs, 0n))), 0n)
  tw16_go(pfd_split(ds, 8n, [], []), U32.from_nat(g0), a)

type PC is Data:
  PC{ nv: Nat, pws: List<&2, PW>, s: PWS, ok: Bool }

def wa_all(+xs: List<&2, FO>, +all: List<&2, V.Point>, +g0: Nat, +nv: Nat) -> Array<U64>:
  +b = nb_of(nv)
  +wbs = B.pmap_g(~WJ, ~Nat, ~WB, ~wb_job, 1, b, wj_ch(vp_split(all, 2048n), 0n, wj_fos(xs, g0)))
  wa_of(ByteBuf.sort_u64_le(bb_cat(wb_kbs(wbs), ByteBuf.empty())), bb_cat(wb_dbs(wbs), ByteBuf.empty()), b, nv)

def pc_of_n(+xs: List<&2, FO>, +ok0: Bool, +all: List<&2, V.Point>, +g0: Nat) -> PC:
  +nv = Nat.add(g0, fo_end(xs))
  a pfs = wa_all(xs, all, g0, nv) B.pmap_g(~FO, ~Nat, ~PF, ~pf_sh, 1, g0, xs)
  +pws = pfs_weld_arr(g0, pfs, a)
  +s = pws_go(pws)
  PC{nv, pws, s, ok0}

def pc_cl(pc: PC) -> PC:
  PC{+nv, +pws, +s, +ok} = pc
  PC{nv, pws, s, Bool.and(ok, pws_closed(s))}

def pc_of(+xs: List<&2, FO>, +ok0: Bool, +all: List<&2, V.Point>, +g0: Nat) -> PC:
  pc_cl(pc_of_n(xs, ok0, all, g0))

type PSD is Data:
  PSD{ k: Nat, y: PS }

type SSI is Data:
  SSI{ i: Nat, s: SS }

def ps_w(+y: PS) -> Nat:
  PS{+x, h, i} = y
  pw_n(x)

def ps_cmp_go(+a: PS, +b: PS) -> B.Sgn:
  B.sgn_pick(Nat.is_lt(ps_w(b), ps_w(a)), Nat.is_lt(ps_w(a), ps_w(b)))

def ps_cmp(a: PS, b: PS) -> B.Sgn:
  ps_cmp_go(a, b)

def so_ps(s: B.So<&2, PS>) -> List<&2, PS>:
  B.So{ok, xs} = s
  xs

def psd_deal(xs: List<&2, PS>, +r: Nat) -> List<&2, PSD>:
  match xs:
    case []: []
    case +y <> t: PSD{Nat.add(Nat.mul(pile(r), 1048576n), r), y} <> psd_deal(t, Nat.add(r, 1n))

def psd_k(+d: PSD) -> Nat:
  PSD{+k, y} = d
  k

def psd_cmp_go(+a: PSD, +b: PSD) -> B.Sgn:
  B.sgn_pick(Nat.is_lt(psd_k(a), psd_k(b)), Nat.is_lt(psd_k(b), psd_k(a)))

def psd_cmp(a: PSD, b: PSD) -> B.Sgn:
  psd_cmp_go(a, b)

def psd_un(xs: List<&2, PSD>) -> List<&2, PS>:
  match xs:
    case []: []
    case +d <> t:
      PSD{k, +y} = d
      y <> psd_un(t)

def so_psd(s: B.So<&2, PSD>) -> List<&2, PS>:
  B.So{ok, xs} = s
  psd_un(xs)

def ps_str_i(pl: M.Pl, y: PS) -> SSI:
  PS{+x, +h, +i} = y
  SSI{i, ps_str(pl, PS{x, h, i})}

def ssi_i(+x: SSI) -> Nat:
  SSI{+i, s} = x
  i

def ssi_cmp_go(+a: SSI, +b: SSI) -> B.Sgn:
  B.sgn_pick(Nat.is_lt(ssi_i(a), ssi_i(b)), Nat.is_lt(ssi_i(b), ssi_i(a)))

def ssi_cmp(a: SSI, b: SSI) -> B.Sgn:
  ssi_cmp_go(a, b)

def ssi_un(xs: List<&2, SSI>) -> List<&2, SS>:
  match xs:
    case []: []
    case +h <> t:
      SSI{i, +s} = h
      s <> ssi_un(t)

def so_ssi(s: B.So<&2, SSI>) -> List<&2, SS>:
  B.So{ok, xs} = s
  ssi_un(xs)

def obj_ss(+all: List<&2, V.Point>, +pl: M.Pl, pws: List<&2, PW>, +es: String) -> List<&2, String>:
  +ws = so_psd(B.msort(~PSD, ~psd_cmp, psd_deal(so_ps(B.msort(~PS, ~ps_cmp, hf_xs(hf_go(pws, 0n)))), 0n)))
  +ss = so_ssi(B.msort(~SSI, ~ssi_cmp, B.pmap_g(~PS, ~M.Pl, ~SSI, ~ps_str_i, 1, pl, ws)))
  obj_vs(all, pl, "") <> ss_vcat(ss, ss_fcat(ss, [es]))

def tr_obj(+r: M10.Tres, +obj: List<&2, String>) -> M10.Tres:
  M10.Tres{+k, +w, o, +nv, +nt, +est, +chord, +ang, +nsamp} = r
  M10.Tres{k, w, obj, nv, nt, est, chord, ang, nsamp}

def fin_go(ok: Bool, pws: List<&2, PW>, +s: PWS, +r: M10.Tres, +all: List<&2, V.Point>, +pl: M.Pl, +es: String) -> M10.Tres:
  match ok:
    case True{}: tr_obj(r, obj_ss(all, pl, pws, es))
    case False{}:
      +p2 = pws
      pri_out(False{}, pw_cat(p2), pws_ns(s), tr_obj(r, obj_ss(all, pl, p2, es)))

def pri_pc(pc: PC, +st: FS, +all: List<&2, V.Point>, +b: M.Body, +est: Nat, +mq: MQ, +es: String) -> M10.Tres:
  PC{+nv, pws, +s, +ok} = pc
  fin_go(ok, pws, s, M10.Tres{True{}, fs_note(st), [], nv, pws_nt(s), est, F64.max(mq_chord(mq), fs_ch(st)), mq_ang(mq), mq_n(mq)}, all, M.bd_pl(b), es)

def pri_fin(+fol: FOL, +all: List<&2, V.Point>, +g0: Nat, +b: M.Body, +est: Nat, +mq: MQ, +es: String) -> M10.Tres:
  FOL{xs, +ok0, +st} = fol
  pri_pc(pc_of(xs, ok0, all, g0), st, all, b, est, mq, es)

def e_pt(+p: V.Point, +pl: M.Pl) -> String:
  +q = pl_pt(p, pl)
  " " ++ fx_show(V.pt_x(q)) ++ " " ++ fx_show(V.pt_y(q)) ++ " " ++ fx_show(V.pt_z(q))

def e_pts(ps: List<&2, V.Point>, +pl: M.Pl, +rest: String) -> String:
  match ps:
    case []: rest
    case +p <> t: e_pt(p, pl) ++ e_pts(t, pl, rest)

def e_kind(k: Ty.EdgeKind, +ei: Nat, +adj: B.Tb<&2, ED.EF2>, +ftb: B.Tb<&2, String>, +nf: Nat,
    +a: V.Point, +b: V.Point, +s: List<&2, V.Point>, +pl: M.Pl, +rest: String) -> String:
  match k:
    case Ty.EK_degenerate{}: rest
    case _: ED.edge_group_str(ei, adj, ftb, nf) ++ "e" ++ e_pt(a, pl) ++ e_pts(s, pl, e_pt(b, pl) ++ "\n" ++ rest)

def e_line(e: Ty.Edge, +ei: Nat, +adj: B.Tb<&2, ED.EF2>, +ftb: B.Tb<&2, String>, +nf: Nat,
    +s: List<&2, V.Point>, +vt: B.Tb<&2, V.Point>, +pl: M.Pl, +rest: String) -> String:
  Ty.Ed{g, v0, v1, k} = e
  e_kind(k, ei, adj, ftb, nf, B.tb_get(V.Point, vt, ux(hv_i(v0))), B.tb_get(V.Point, vt, ux(hv_i(v1))), s, pl, rest)

def obj_es_go(es: List<&2, Ty.Edge>, ss: List<&2, List<&2, V.Point>>, +ei: Nat, +adj: B.Tb<&2, ED.EF2>, +ftb: B.Tb<&2, String>, +nf: Nat,
    +vt: B.Tb<&2, V.Point>, +pl: M.Pl) -> String:
  match es:
    case []: ""
    case e <> t:
      match ss:
        case []: ""
        case +s <> u: e_line(e, ei, adj, ftb, nf, s, vt, pl, obj_es_go(t, u, Nat.add(ei, 1n), adj, ftb, nf, vt, pl))

def obj_es(+br: Ty.Brep, +fns: List<&2, BD.Fn>, ss: List<&2, List<&2, V.Point>>, +vt: B.Tb<&2, V.Point>, +pl: M.Pl) -> String:
  obj_es_go(Ty.brep_es(br), ss, 0n, ED.adj_soft(br), ED.fns_tb_of(fns), List.length(&2, BD.Fn, fns), vt, pl)

def pri_emit(+b: M.Body, +q: M10.Q, +est: Nat, +ss: List<&2, List<&2, V.Point>>, +x: Ctx, +eg: List<&2, EG>) -> M10.Tres:
  +br = M.bd_brep(b)
  +ps = all_pts(br, ss)
  +all = List.append(&2, V.Point, ps, bp_ps_of(Ty.brep_fas(br)))
  +tb = B.tb_of(V.Point, all, pz())
  +mq = meas_go(Ty.brep_es(br), ss, vx_pts(Ty.brep_vs(br)))
  +g0 = List.length(&2, V.Point, all)
  pri_fin(faces_fo(Ty.brep_fas(br), eg, x, tb, List.length(&2, V.Point, ps), g0, TL{M10.q_chord(q), KS.fcos(M10.q_angle(q)), True{}}), all, g0, b, est, mq,
    obj_es(br, M.bd_fns(b), ss, tb, M.bd_pl(b)))

def pri_go(+ok: Bool, +b: M.Body, +q: M10.Q, +est: Nat, +ss: List<&2, List<&2, V.Point>>, +x: Ctx) -> M10.Tres:
  match ok:
    case False{}: M10.tres_fail_est("tess-budget-exceeded", est)
    case True{}: pri_emit(b, q, est, ss, x, egs_of(Ty.brep_fas(M.bd_brep(b)), x, TL{M10.q_chord(q), KS.fcos(M10.q_angle(q)), True{}}))

def rq2(j: Nat, +w: G.RQBez, +k: Nat) -> List<&2, V.Vec2>:
  match j:
    case 0n: []
    case 1n+(+i):
      +q = G.gres_p(GO.rqb_eval(w, F64.div(nf(Nat.sub(k, i)), nf(Nat.add(k, 1n)))))
      V.V2{V.pt_x(q), V.pt_z(q)} <> rq2(i, w, k)

def arc_segs(+ax: F64, +ay: F64, +px: F64, +py: F64, +w: F64, +bx: F64, +by: F64,
    +q: M10.Q) -> Nat:
  M10.segs_edge(G.GV_rq{G.Rq{V.Pt{ax, 0.0f64, ay}, V.Pt{px, 0.0f64, py}, V.Pt{bx, 0.0f64, by}, 1.0f64, w, 1.0f64}},
    G.Dom{0.0f64, 1.0f64}, q)

def s_rep(n: Nat, +x: String) -> List<&2, String>:
  match n:
    case 0n: []
    case 1n+m: x <> s_rep(m, x)

def ln_kind(+ax: F64, +ay: F64, +bx: F64, +by: F64) -> String:
  Bool.pick(String, F64.is_eq(ax, bx), Bool.pick(String, F64.is_eq(ax, 0.0f64), "axis", "cylinder"),
    Bool.pick(String, F64.is_eq(ay, by), "plane", "cone"))

def ar_kind(+ax: F64, +px: F64, +w: F64, +bx: F64) -> String:
  +mx = F64.mul(0.5f64, F64.add(ax, bx))
  +cx = F64.sub(px, F64.div(F64.sub(px, mx), F64.sub(1.0f64, F64.mul(w, w))))
  Bool.pick(String, F64.is_lt(F64.abs(cx), 0.0000001f64), "sphere", "torus")

def pc_h(+pi: Nat) -> String:
  "g f" ++ Nat.show(pi) ++ " "

def on_axis(+ax: F64, +bx: F64) -> Bool:
  Bool.and(F64.is_eq(ax, 0.0f64), F64.is_eq(bx, 0.0f64))

def sg_w(s: F.Sg) -> Nat:
  match s:
    case F.G_ln{p}:
      match p:
        case F.P_ln{+ax, ay, +bx, by}: Bool.pick(Nat, on_axis(ax, bx), 0n, 2n)
        case _: 2n
    case _: 2n

def sgs_w(ss: List<&2, F.Sg>, +n: Nat) -> Nat:
  match ss:
    case []: n
    case s <> +t: sgs_w(t, Nat.add(n, sg_w(s)))

def pc_tags(p: F.Pc, +q: M10.Q, +pi: Nat) -> List<&2, String>:
  match p:
    case F.P_ln{+ax, +ay, +bx, +by}: [Bool.pick(String, on_axis(ax, bx), "", pc_h(pi) ++ ln_kind(ax, ay, bx, by) ++ "\n")]
    case F.P_ar{+ax, +ay, +px, +py, +w, +bx, +by}:
      (pc_h(pi) ++ ar_kind(ax, px, w, bx) ++ "\n") <> s_rep(Nat.sub(arc_segs(ax, ay, px, py, w, bx, by, q), 1n), "")

def pcs_tags(ps: List<&2, F.Pc>, +q: M10.Q, +pi: Nat, +first: Bool) -> List<&2, String>:
  match ps:
    case []: []
    case +p <> t:
      +ts = pc_tags(p, q, pi)
      List.append(&2, String, Bool.pick(List<&2, String>, first, ts, s_rep(List.length(&2, String, ts), "")), pcs_tags(t, q, pi, False{}))

def lath_tags(ss: List<&2, F.Sg>, +q: M10.Q, +pi: Nat) -> List<&2, String>:
  match ss:
    case []: []
    case +s <> t: List.append(&2, String, pcs_tags(F.sg_pcs(s), q, pi, True{}), lath_tags(t, q, Nat.add(pi, sg_w(s))))

def loop_sgs(l: F.Lp) -> List<&2, F.Sg>:
  match l:
    case F.K_path{sgs}: sgs
    case _: []

def lath_pcs(ps: List<&2, F.Pc>, +q: M10.Q) -> List<&2, V.Vec2>:
  match ps:
    case []: []
    case p <> +t:
      match p:
        case F.P_ln{ax, ay, bx, by}: V.V2{ax, ay} <> lath_pcs(t, q)
        case F.P_ar{+ax, +ay, +px, +py, +w, +bx, +by}:
          +m = Nat.sub(arc_segs(ax, ay, px, py, w, bx, by, q), 1n)
          List.append(&2, V.Vec2, V.V2{ax, ay} <> rq2(m, G.Rq{V.Pt{ax, 0.0f64, ay}, V.Pt{px, 0.0f64, py}, V.Pt{bx, 0.0f64, by}, 1.0f64, w, 1.0f64}, m),
            lath_pcs(t, q))

def ring_segs(+r: F64, +q: M10.Q) -> Nat:
  M10.even_up(M10.nat_max(3n, M10.nat_max(M10.segs_arc(r, 6.283185307179586f64, M10.q_chord(q)),
    M10.segs_ang(6.283185307179586f64, M10.q_angle(q)))))

def rings_max(qs: List<&2, V.Vec2>, +q: M10.Q) -> Nat:
  match qs:
    case []: 3n
    case v <> t: M10.nat_max(ring_segs(V.v2_x(v), q), rings_max(t, q))

def ring_pts_go(i: Nat, +r: F64, +h: F64, +n: Nat, +acc: List<&2, V.Point>) -> List<&2, V.Point>:
  match i:
    case 0n: acc
    case 1n+(+j):
      +t = M10.cc_par(F64.neg(1.0f64), 1.0f64, F64.div(nf(j), nf(n)))
      ring_pts_go(j, r, h, n, G.gres_p(GO.circ_eval(G.Cc{V.Pt{0.0f64, 0.0f64, h}, V.Dr{1.0f64, 0.0f64, 0.0f64}, V.Dr{0.0f64, 1.0f64, 0.0f64}, r}, t)) <> acc)

def ring_pts(i: Nat, +r: F64, +h: F64, +n: Nat) -> List<&2, V.Point>:
  ring_pts_go(i, r, h, n, [])

def lath_ring_go(pos: Bool, +q: V.Vec2, +n: Nat) -> List<&2, V.Point>:
  match pos:
    case True{}: ring_pts(n, V.v2_x(q), V.v2_y(q), n)
    case False{}: [V.Pt{0.0f64, 0.0f64, V.v2_y(q)}]

def lath_ring(+q: V.Vec2, +n: Nat) -> List<&2, V.Point>:
  lath_ring_go(F64.is_lt(0.0f64, V.v2_x(q)), q, n)

def lath_ring_f(n: Nat, q: V.Vec2) -> List<&2, V.Point>:
  lath_ring(q, n)

def lath_rings(qs: List<&2, V.Vec2>, +n: Nat) -> List<&2, List<&2, V.Point>>:
  B.pmap_g(~V.Vec2, ~Nat, ~List<&2, V.Point>, ~lath_ring_f, 1, n, qs)

def n_rep(n: Nat, +b: Nat) -> List<&2, Nat>:
  match n:
    case 0n: []
    case 1n+m: b <> n_rep(m, b)

def n_seq(n: Nat, +b: Nat) -> List<&2, Nat>:
  match n:
    case 0n: []
    case 1n+m: b <> n_seq(m, Nat.add(b, 1n))

def ring_ids(pts: List<&2, V.Point>, +b: Nat, +n: Nat) -> List<&2, Nat>:
  match pts:
    case []: n_seq(n, b)
    case _ <> t:
      match t:
        case []: n_rep(n, b)
        case _ <> _: n_seq(n, b)

def ids_of(rs: List<&2, List<&2, V.Point>>, +b: Nat, +n: Nat) -> List<&2, List<&2, Nat>>:
  match rs:
    case []: []
    case +r <> t: ring_ids(r, b, n) <> ids_of(t, Nat.add(b, List.length(&2, V.Point, r)), n)

def n_hd_or(xs: List<&2, Nat>, +d: Nat) -> Nat:
  match xs:
    case []: d
    case h <> t: h

def band_go(as: List<&2, Nat>, bs: List<&2, Nat>, +a0: Nat, +b0: Nat, +acc: List<&2, Tri>) -> List<&2, Tri>:
  match as:
    case []: List.reverse(&2, Tri, acc)
    case +a <> +at:
      match bs:
        case []: List.reverse(&2, Tri, acc)
        case +b <> +bt:
          +a2 = n_hd_or(at, a0)
          +b2 = n_hd_or(bt, b0)
          +acc1 = Bool.pick(List<&2, Tri>, Nat.is_eq(a, a2), acc, Tri{a, a2, b} <> acc)
          +acc2 = Bool.pick(List<&2, Tri>, Nat.is_eq(b, b2), acc1, Tri{a2, b2, b} <> acc1)
          band_go(at, bt, a0, b0, acc2)

def band(as: List<&2, Nat>, +bs: List<&2, Nat>, +a0: Nat, +b0: Nat) -> List<&2, Tri>:
  band_go(as, bs, a0, b0, [])

def nl_hd(xs: List<&2, List<&2, Nat>>) -> List<&2, Nat>:
  match xs:
    case []: []
    case x <> t: x

def bands_nx(t: List<&2, List<&2, Nat>>, +first: List<&2, Nat>) -> List<&2, Nat>:
  match t:
    case []: first
    case h <> u: h

def band_if(ax: Bool, +r: List<&2, Nat>, +nx: List<&2, Nat>) -> List<&2, Tri>:
  match ax:
    case True{}: []
    case False{}: band(r, nx, n_hd(r), n_hd(nx))

def bands(rs: List<&2, List<&2, Nat>>, +first: List<&2, Nat>) -> List<&2, List<&2, Tri>>:
  match rs:
    case []: []
    case +r <> +t:
      +nx = bands_nx(t, first)
      +ax = Bool.and(Nat.is_eq(n_hd(r), n_hd(n_drop(r, 1n))), Nat.is_eq(n_hd(nx), n_hd(n_drop(nx, 1n))))
      band_if(ax, r, nx) <> bands(t, first)

def tl_cat(xs: List<&2, List<&2, Tri>>) -> List<&2, Tri>:
  match xs:
    case []: []
    case x <> t: List.append(&2, Tri, x, tl_cat(t))

def obj_tag(bl: List<&2, List<&2, Tri>>, +tags: List<&2, String>, +rest: String) -> String:
  match bl:
    case []: rest
    case x <> t:
      match tags:
        case []: obj_fs(x, obj_tag(t, [], rest))
        case g <> u: g ++ obj_fs(x, obj_tag(t, u, rest))

def lt_cat(xs: List<&2, LXT>, +acc: String) -> String:
  match xs:
    case []: acc
    case x <> t:
      LXT{+bl, +tg} = x
      lt_cat(t, obj_tag(bl, tg, acc))

def lath_rmax(qs: List<&2, V.Vec2>) -> F64:
  match qs:
    case []: 0.0f64
    case v <> t: F64.max(F64.abs(V.v2_x(v)), lath_rmax(t))

def lath_est(+pcs: List<&2, V.Vec2>, +n: Nat) -> Nat:
  Nat.mul(Nat.mul(2n, n), List.length(&2, V.Vec2, pcs))

def lath_chord(+pcs: List<&2, V.Vec2>, +n: Nat) -> F64:
  F64.div(F64.mul(4.934802200544679f64, lath_rmax(pcs)), F64.mul(nf(n), nf(n)))

def lath_ang(+n: Nat) -> F64:
  F64.div(6.283185307179586f64, nf(n))

def la_add(a: LA, +l: F.Lp, +q: M10.Q) -> LA:
  LA{+b, +ps, +ts, +s, +np} = a
  +pcs = lath_pcs(F.lp_pcs(l), q)
  +n = rings_max(pcs, q)
  +rs = lath_rings(pcs, n)
  +p = cat_pts(rs)
  +ids = ids_of(rs, b, n)
  +bl = bands(ids, nl_hd(ids))
  LA{Nat.add(b, List.length(&2, V.Point, p)), List.append(&2, V.Point, ps, p),
    List.append(&2, Tri, ts, tl_cat(bl)), LXT{bl, lath_tags(loop_sgs(l), q, np)} <> s,
    sgs_w(loop_sgs(l), np)}

def lath_go(ls: List<&2, F.Lp>, +a: LA, +q: M10.Q) -> LA:
  match ls:
    case []: a
    case l <> t: lath_go(t, la_add(a, l, q), q)

def la_obj(a: LA, +pl: M.Pl) -> String:
  LA{b, +ps, ts, +s, np} = a
  obj_vs(ps, pl, lt_cat(s, ""))

def rev_est_go(ls: List<&2, F.Lp>, +q: M10.Q) -> Nat:
  match ls:
    case []: 0n
    case l <> t:
      +pcs = lath_pcs(F.lp_pcs(l), q)
      M10.tri_est_add(lath_est(pcs, rings_max(pcs, q)), rev_est_go(t, q))

def rev_mq_go(ls: List<&2, F.Lp>, +q: M10.Q) -> MQ:
  match ls:
    case []: MQ{0.0f64, 0.0f64, 0n}
    case l <> t:
      +pcs = lath_pcs(F.lp_pcs(l), q)
      +n = rings_max(pcs, q)
      mq_max(MQ{lath_chord(pcs, n), lath_ang(n), n}, rev_mq_go(t, q))

def la_ps(+a: LA) -> List<&2, V.Point>:
  LA{b, ps, ts, s, np} = a
  ps

def la_ts(+a: LA) -> List<&2, Tri>:
  LA{b, ps, ts, s, np} = a
  ts

def rev_emit2(+a: LA, +b: M.Body, +q: M10.Q, +est: Nat) -> M10.Tres:
  +mq = rev_mq_go(M.bd_rv(b), q)
  M10.tres_ok(la_obj(a, M.bd_pl(b)), List.length(&2, V.Point, la_ps(a)), List.length(&2, Tri, la_ts(a)), est,
    mq_chord(mq), mq_ang(mq), mq_n(mq))

def rev_emit(+b: M.Body, +q: M10.Q, +est: Nat) -> M10.Tres:
  rev_emit2(lath_go(M.bd_rv(b), LA{0n, [], [], [], 0n}, q), b, q, est)

def rev_go(+ok: Bool, +b: M.Body, +q: M10.Q, +est: Nat) -> M10.Tres:
  match ok:
    case False{}: M10.tres_fail_est("tess-budget-exceeded", est)
    case True{}: rev_emit(b, q, est)

type TPM is Data:
  TPM{ t: M10.Tres, ps: List<&2, V.Point>, ts: List<&2, Tri> }

def tp_t(+p: TPM) -> M10.Tres:
  TPM{+t, ps, ts} = p
  t

def tp_ps(+p: TPM) -> List<&2, V.Point>:
  TPM{t, +ps, ts} = p
  ps

def tp_ts(+p: TPM) -> List<&2, Tri>:
  TPM{t, ps, +ts} = p
  ts

def pl_pts(ps: List<&2, V.Point>, +pl: M.Pl, +acc: List<&2, V.Point>) -> List<&2, V.Point>:
  match ps:
    case []: List.reverse(&2, V.Point, acc)
    case +p <> t: pl_pts(t, pl, pl_pt(p, pl) <> acc)

def pw_pts(xs: List<&2, PW>, +tail: List<&2, V.Point>) -> List<&2, V.Point>:
  match xs:
    case []: tail
    case +x <> t:
      PW{ts, +ps, k, n, ok, es} = x
      List.append(&2, V.Point, ps, pw_pts(t, tail))

def pm_pc(pc: PC, +st: FS, +b: M.Body, +est: Nat, +mq: MQ, +all: List<&2, V.Point>) -> TPM:
  PC{+nv, +pws, +s, +ok} = pc
  TPM{pws_out(ok, pws, s, M10.Tres{True{}, fs_note(st), [], nv, pws_nt(s), est,
    F64.max(mq_chord(mq), fs_ch(st)), mq_ang(mq), mq_n(mq)}), pl_pts(List.append(&2, V.Point, all, pw_pts(pws, [])), M.bd_pl(b), []), pw_cat(pws)}

def pm_fin(+fol: FOL, +all: List<&2, V.Point>, +g0: Nat, +b: M.Body, +est: Nat, +mq: MQ) -> TPM:
  FOL{xs, +ok0, +st} = fol
  pm_pc(pc_of(xs, ok0, all, g0), st, b, est, mq, all)

def pm_emit(+b: M.Body, +q: M10.Q, +est: Nat, +ss: List<&2, List<&2, V.Point>>, +x: Ctx, +eg: List<&2, EG>) -> TPM:
  +br = M.bd_brep(b)
  +ps = all_pts(br, ss)
  +all = List.append(&2, V.Point, ps, bp_ps_of(Ty.brep_fas(br)))
  +tb = B.tb_of(V.Point, all, pz())
  +mq = meas_go(Ty.brep_es(br), ss, vx_pts(Ty.brep_vs(br)))
  +g0 = List.length(&2, V.Point, all)
  pm_fin(faces_fo(Ty.brep_fas(br), eg, x, tb, List.length(&2, V.Point, ps), g0, TL{M10.q_chord(q), KS.fcos(M10.q_angle(q)), True{}}), all, g0, b, est, mq)

def pm_go(+ok: Bool, +b: M.Body, +q: M10.Q, +est: Nat, +ss: List<&2, List<&2, V.Point>>, +x: Ctx, +eg: List<&2, EG>) -> TPM:
  match ok:
    case False{}: TPM{M10.tres_fail_est("tess-budget-exceeded", est), [], []}
    case True{}: pm_emit(b, q, est, ss, x, eg)

def pri_mesh(+b: M.Body, +q: M10.Q) -> TPM:
  +br = M.bd_brep(b)
  +t = tbs_of(br)
  +ss = smps_t(br, q, t)
  +x = ctx_t(br, ss, t)
  +eg = egs_of(Ty.brep_fas(br), x, TL{M10.q_chord(q), KS.fcos(M10.q_angle(q)), True{}})
  +est = eg_sum(eg)
  pm_go(M10.budget_ok(est, M10.q_max(q)), b, q, est, ss, x, eg)

def body_norev(+b: M.Body) -> Bool:
  Nat.is_eq(List.length(&2, F.Lp, M.bd_rv(b)), 0n)

def rev_mesh_add(a: LA, +l: F.Lp, +q: M10.Q) -> LA:
  LA{+b, +ps, +ts, s, np} = a
  +pcs = lath_pcs(F.lp_pcs(l), q)
  +n = rings_max(pcs, q)
  +rs = lath_rings(pcs, n)
  +p = cat_pts(rs)
  +ids = ids_of(rs, b, n)
  +bl = bands(ids, nl_hd(ids))
  LA{Nat.add(b, List.length(&2, V.Point, p)), List.append(&2, V.Point, ps, p),
    List.append(&2, Tri, ts, tl_cat(bl)), [], 0n}

def rev_mesh_go_l(ls: List<&2, F.Lp>, +a: LA, +q: M10.Q) -> LA:
  match ls:
    case []: a
    case l <> t: rev_mesh_go_l(t, rev_mesh_add(a, l, q), q)

def rev_mesh_emit(+a: LA, +b: M.Body, +q: M10.Q, +est: Nat) -> TPM:
  +mq = rev_mq_go(M.bd_rv(b), q)
  +ps = pl_pts(la_ps(a), M.bd_pl(b), [])
  +ts = la_ts(a)
  TPM{M10.Tres{True{}, "", [], List.length(&2, V.Point, ps), List.length(&2, Tri, ts), est,
    mq_chord(mq), mq_ang(mq), mq_n(mq)}, ps, ts}

def rev_mesh_ok(+ok: Bool, +b: M.Body, +q: M10.Q, +est: Nat) -> TPM:
  match ok:
    case False{}: TPM{M10.tres_fail_est("tess-budget-exceeded", est), [], []}
    case True{}: rev_mesh_emit(rev_mesh_go_l(M.bd_rv(b), LA{0n, [], [], [], 0n}, q), b, q, est)

def rev_mesh(+b: M.Body, +q: M10.Q) -> TPM:
  +est = rev_est_go(M.bd_rv(b), q)
  rev_mesh_ok(M10.budget_ok(est, M10.q_max(q)), b, q, est)

def body_mesh_go(+norev: Bool, +b: M.Body, +q: M10.Q) -> TPM:
  match norev:
    case False{}: rev_mesh(b, q)
    case True{}: pri_mesh(b, q)

def body_mesh(+b: M.Body, +q: M10.Q) -> TPM:
  body_mesh_go(body_norev(b), b, q)

type Mp is Data:
  Mp{ ps: List<&2, V.Point>, ts: List<&2, Tri>, ns: List<&2, Nat>, es: List<&2, Ty.Edge>, ss: List<&2, List<&2, V.Point>>, ok: Bool }

def mp_ps(+m: Mp) -> List<&2, V.Point>:
  Mp{+ps, ts, ns, es, ss, ok} = m
  ps

def mp_ts(+m: Mp) -> List<&2, Tri>:
  Mp{ps, +ts, ns, es, ss, ok} = m
  ts

def mp_ns(+m: Mp) -> List<&2, Nat>:
  Mp{ps, ts, +ns, es, ss, ok} = m
  ns

def mp_es(+m: Mp) -> List<&2, Ty.Edge>:
  Mp{ps, ts, ns, +es, ss, ok} = m
  es

def mp_ss(+m: Mp) -> List<&2, List<&2, V.Point>>:
  Mp{ps, ts, ns, es, +ss, ok} = m
  ss

def mp_ok(+m: Mp) -> Bool:
  Mp{ps, ts, ns, es, ss, +ok} = m
  ok

def ta(+t: Tri) -> Nat:
  Tri{+a, b, c} = t
  a

def tb(+t: Tri) -> Nat:
  Tri{a, +b, c} = t
  b

def tc(+t: Tri) -> Nat:
  Tri{a, b, +c} = t
  c

def mp_fin(+fg: FG, +all: List<&2, V.Point>, +br: Ty.Brep, +ss: List<&2, List<&2, V.Point>>) -> Mp:
  FG{+gt, +ns, ks} = fg
  TGO{+ts, +gp, +gok, st} = gt
  Mp{List.append(&2, V.Point, all, gp), ts, ns, Ty.brep_es(br), ss, Bool.and(gok, closed(ts))}

def mesh_of(+b: M.Body, +q: M10.Q) -> Mp:
  +br = M.bd_brep(b)
  +t = tbs_of(br)
  +ss = smps_t(br, q, t)
  +ps = all_pts(br, ss)
  +all = List.append(&2, V.Point, ps, bp_ps_of(Ty.brep_fas(br)))
  +tb = B.tb_of(V.Point, all, pz())
  mp_fin(faces_tg(Ty.brep_fas(br), ctx_t(br, ss, t), tb, List.length(&2, V.Point, ps), List.length(&2, V.Point, all), TL{M10.q_chord(q), KS.fcos(M10.q_angle(q)), True{}}),
    all, br, ss)


type TresB is Data:
  TresB{ t: M10.Tres, bufs: List<&2, ByteBuf> }

def fx_sign_buf(neg: Bool, b: ByteBuf) -> ByteBuf:
  match neg:
    case True{}: ByteBuf.push_u8(b, 45)
    case False{}: b

def fx_small_buf(b: ByteBuf, +x: F64) -> ByteBuf:
  +n = F64.to_u64(F64.add(F64.mul(F64.abs(x), 1.0e12f64), 0.5f64))
  +ip = U64.div(n, 1000000000000u64)
  +fp = U64.mod(n, 1000000000000u64)
  +b1 = fx_sign_buf(Bool.and(F64.is_lt(x, 0.0f64), Bool.not(U64.is_eq(n, 0u64))), b)
  ByteBuf.push_u64_pad(ByteBuf.push_u8(ByteBuf.push_u64(b1, ip), 46), fp, 12)

def fx_pick_buf(big: Bool, b: ByteBuf, +x: F64) -> ByteBuf:
  match big:
    case True{}: ByteBuf.push_f64(b, x)
    case False{}: fx_small_buf(b, x)

def fx_buf(b: ByteBuf, +x: F64) -> ByteBuf:
  fx_pick_buf(Bool.not(F64.is_lt(F64.abs(x), 1.0e6f64)), b, x)

def obj_v_buf(b: ByteBuf, +p: V.Point, +pl: M.Pl) -> ByteBuf:
  +q = pl_pt(p, pl)
  +b1 = fx_buf(ByteBuf.push_u8(ByteBuf.push_u8(b, 118), 32), V.pt_x(q))
  +b2 = fx_buf(ByteBuf.push_u8(b1, 32), V.pt_y(q))
  ByteBuf.push_u8(fx_buf(ByteBuf.push_u8(b2, 32), V.pt_z(q)), 10)

def obj_vs_buf_go(ps: List<&2, V.Point>, +pl: M.Pl, acc: ByteBuf) -> ByteBuf:
  match ps:
    case []: acc
    case +p <> t: obj_vs_buf_go(t, pl, obj_v_buf(acc, p, pl))

def obj_vs_buf(ps: List<&2, V.Point>, +pl: M.Pl) -> ByteBuf:
  obj_vs_buf_go(ps, pl, ByteBuf.with_cap(4096))

def tri_buf(b: ByteBuf, +t: Tri) -> ByteBuf:
  Tri{a, b2, c} = t
  +b1 = ByteBuf.push_u64(ByteBuf.push_u8(ByteBuf.push_u8(b, 102), 32), U64.add(U64.from_nat(a), 1u64))
  +b2b = ByteBuf.push_u64(ByteBuf.push_u8(b1, 32), U64.add(U64.from_nat(b2), 1u64))
  ByteBuf.push_u8(ByteBuf.push_u64(ByteBuf.push_u8(b2b, 32), U64.add(U64.from_nat(c), 1u64)), 10)

def obj_fs_buf_go(ts: List<&2, Tri>, acc: ByteBuf) -> ByteBuf:
  match ts:
    case []: acc
    case +t <> r: obj_fs_buf_go(r, tri_buf(acc, t))

def obj_fs_buf(ts: List<&2, Tri>, acc: ByteBuf) -> ByteBuf:
  obj_fs_buf_go(ts, acc)

type SB is Data:
  SB{ v: ByteBuf, f: ByteBuf }

type SBI is Data:
  SBI{ i: Nat, s: SB }

def ps_hdr_buf(h: Bool, +i: Nat, +k: String, b: ByteBuf) -> ByteBuf:
  match h:
    case False{}: b
    case True{}: ByteBuf.push_u8(ByteBuf.push_str(ByteBuf.push_u8(ByteBuf.push_u64(ByteBuf.push_str(b, "g f"), U64.from_nat(i)), 32), k), 10)

def ps_buf(pl: M.Pl, y: PS) -> SB:
  PS{+x, +h, +i} = y
  PW{+ts, +ps, +k, n, ok, es} = x
  SB{obj_vs_buf(ps, pl), obj_fs_buf(ts, ps_hdr_buf(h, i, k, ByteBuf.with_cap(4096)))}

def ps_buf_i(pl: M.Pl, y: PS) -> SBI:
  PS{+x, +h, +i} = y
  SBI{i, ps_buf(pl, PS{x, h, i})}

def sbi_i(+x: SBI) -> Nat:
  SBI{+i, s} = x
  i

def sbi_cmp_go(+a: SBI, +b: SBI) -> B.Sgn:
  B.sgn_pick(Nat.is_lt(sbi_i(a), sbi_i(b)), Nat.is_lt(sbi_i(b), sbi_i(a)))

def sbi_cmp(a: SBI, b: SBI) -> B.Sgn:
  sbi_cmp_go(a, b)

def sbi_un(xs: List<&2, SBI>) -> List<&2, SB>:
  match xs:
    case []: []
    case +h <> t:
      SBI{i, +s} = h
      s <> sbi_un(t)

def so_sbi(s: B.So<&2, SBI>) -> List<&2, SB>:
  B.So{ok, xs} = s
  sbi_un(xs)

def sb_vcat(xs: List<&2, SB>, +tail: List<&2, ByteBuf>) -> List<&2, ByteBuf>:
  match xs:
    case []: tail
    case +x <> t:
      SB{+v, f} = x
      v <> sb_vcat(t, tail)

def sb_fcat(xs: List<&2, SB>, +tail: List<&2, ByteBuf>) -> List<&2, ByteBuf>:
  match xs:
    case []: tail
    case +x <> t:
      SB{v, +f} = x
      f <> sb_fcat(t, tail)

def obj_vs_ch_f(pl: M.Pl, ps: List<&2, V.Point>) -> ByteBuf:
  obj_vs_buf_go(ps, pl, ByteBuf.with_cap(65536))

def obj_vs_buf_par(+ps: List<&2, V.Point>, +pl: M.Pl) -> List<&2, ByteBuf>:
  B.pmap_g(~List<&2, V.Point>, ~M.Pl, ~ByteBuf, ~obj_vs_ch_f, 1, pl, vp_split(ps, 512n))

def obj_bufs(vb: List<&2, ByteBuf>, +pl: M.Pl, pws: List<&2, PW>, eb: ByteBuf) -> List<&2, ByteBuf>:
  +ws = so_psd(B.msort(~PSD, ~psd_cmp, psd_deal(so_ps(B.msort(~PS, ~ps_cmp, hf_xs(hf_go(pws, 0n)))), 0n)))
  +ss = so_sbi(B.msort(~SBI, ~sbi_cmp, B.pmap_g(~PS, ~M.Pl, ~SBI, ~ps_buf_i, 1, pl, ws)))
  List.append(&2, ByteBuf, vb, sb_vcat(ss, sb_fcat(ss, [eb])))

def e_pt_buf(b: ByteBuf, +p: V.Point, +pl: M.Pl) -> ByteBuf:
  +q = pl_pt(p, pl)
  +b1 = fx_buf(ByteBuf.push_u8(b, 32), V.pt_x(q))
  +b2 = fx_buf(ByteBuf.push_u8(b1, 32), V.pt_y(q))
  fx_buf(ByteBuf.push_u8(b2, 32), V.pt_z(q))

def e_pts_buf(ps: List<&2, V.Point>, +pl: M.Pl, acc: ByteBuf) -> ByteBuf:
  match ps:
    case []: acc
    case +p <> t: e_pts_buf(t, pl, e_pt_buf(acc, p, pl))

def e_kind_buf(k: Ty.EdgeKind, +ei: Nat, +adj: B.Tb<&2, ED.EF2>, +ftb: B.Tb<&2, String>, +nf: Nat,
    +a: V.Point, +b2: V.Point, +s: List<&2, V.Point>, +pl: M.Pl, acc: ByteBuf) -> ByteBuf:
  match k:
    case Ty.EK_degenerate{}: acc
    case _: ByteBuf.push_u8(e_pt_buf(e_pts_buf(s, pl, e_pt_buf(ByteBuf.push_u8(ED.edge_group_buf(acc, ei, adj, ftb, nf), 101), a, pl)), b2, pl), 10)

def e_line_buf(e: Ty.Edge, +ei: Nat, +adj: B.Tb<&2, ED.EF2>, +ftb: B.Tb<&2, String>, +nf: Nat,
    +s: List<&2, V.Point>, +vt: B.Tb<&2, V.Point>, +pl: M.Pl, acc: ByteBuf) -> ByteBuf:
  Ty.Ed{g, v0, v1, k} = e
  e_kind_buf(k, ei, adj, ftb, nf, B.tb_get(V.Point, vt, ux(hv_i(v0))), B.tb_get(V.Point, vt, ux(hv_i(v1))), s, pl, acc)

def obj_es_buf_go(es: List<&2, Ty.Edge>, ss: List<&2, List<&2, V.Point>>, +ei: Nat, +adj: B.Tb<&2, ED.EF2>, +ftb: B.Tb<&2, String>, +nf: Nat,
    +vt: B.Tb<&2, V.Point>, +pl: M.Pl, acc: ByteBuf) -> ByteBuf:
  match es:
    case []: acc
    case e <> t:
      match ss:
        case []: acc
        case +s <> u: obj_es_buf_go(t, u, Nat.add(ei, 1n), adj, ftb, nf, vt, pl, e_line_buf(e, ei, adj, ftb, nf, s, vt, pl, acc))

def obj_es_buf(+br: Ty.Brep, +fns: List<&2, BD.Fn>, ss: List<&2, List<&2, V.Point>>, +vt: B.Tb<&2, V.Point>, +pl: M.Pl) -> ByteBuf:
  obj_es_buf_go(Ty.brep_es(br), ss, 0n, ED.adj_soft(br), ED.fns_tb_of(fns), List.length(&2, BD.Fn, fns), vt, pl, ByteBuf.with_cap(4096))

def pw_z(c: U32, x: PW) -> Nat:
  0n

def pw_end(zs: List<&2, Nat>, +bs: List<&2, ByteBuf>) -> List<&2, ByteBuf>:
  bs

def fin_go_buf(ok: Bool, pws: List<&2, PW>, +s: PWS, +r: M10.Tres, bs: List<&2, ByteBuf>) -> TresB:
  match ok:
    case True{}: TresB{r, pw_end(B.pmap_g(~PW, ~U32, ~Nat, ~pw_z, 8, 0, pws), bs)}
    case False{}: TresB{pri_out(False{}, pw_cat(pws), pws_ns(s), r), bs}

type EVB is Data:
  EVB{ eb: ByteBuf, vb: List<&2, ByteBuf> }

def evb_go(+br: Ty.Brep, +fns: List<&2, BD.Fn>, ss: List<&2, List<&2, V.Point>>, +vt: B.Tb<&2, V.Point>, +pl: M.Pl, +all: List<&2, V.Point>) -> EVB:
  eb vb = obj_es_buf(br, fns, ss, vt, pl) obj_vs_buf_par(all, pl)
  EVB{eb, vb}

def pc_ok(+ok0: Bool, +s: PWS) -> Bool:
  Bool.and(ok0, pws_closed(s))

def pri_pc_buf(pc: PC, +st: FS, +b: M.Body, +est: Nat, +mq: MQ, evb: EVB) -> TresB:
  PC{+nv, +pws, +s, +ok0} = pc
  EVB{eb, vb} = evb
  ok bs = pc_ok(ok0, s) obj_bufs(vb, M.bd_pl(b), pws, eb)
  fin_go_buf(ok, pws, s, M10.Tres{True{}, fs_note(st), [], nv, pws_nt(s), est, F64.max(mq_chord(mq), fs_ch(st)), mq_ang(mq), mq_n(mq)}, bs)

type SP is Data:
  SP{ st: FS, pc: PC }

def sp_of(+fol: FOL, +all: List<&2, V.Point>, +g0: Nat) -> SP:
  FOL{xs, +ok0, +st} = fol
  SP{st, pc_of_n(xs, ok0, all, g0)}

type JK is Data:
  JK{ rs: List<&2, FR>, it: List<&2, FI>, ps: B.Tb<&2, V.Point> }

type SPJ is Data:
  SPJ{ sp: SP, jk: JK }

def sp_fix(bad: List<&2, Nat>, sp: SP, +rs: List<&2, FR>, +it: List<&2, FI>, +x: Ctx, +ps: B.Tb<&2, V.Point>, +g0: Nat, +tol: TL, +all: List<&2, V.Point>) -> SPJ:
  match bad:
    case []: SPJ{sp, JK{rs, it, ps}}
    case +h <> +t: SPJ{sp_of(fol_of(fr_fix(h <> t, rs, it, x, ps, g0, tol)), all, g0), JK{rs, it, ps}}

def faces_sp(fs: List<&2, Ty.Face>, eg: List<&2, EG>, +x: Ctx, +ps: B.Tb<&2, V.Point>, +bbase: Nat, +gbase: Nat, +tol: TL, +all: List<&2, V.Point>) -> SPJ:
  +it = fis_e(fs, eg, bbase, x, 0n)
  +rs = fp_all(FC{x, ps, gbase, tol}, it)
  bad sp = bad_of(rs, gbase) sp_of(fol_of(rs), all, gbase)
  sp_fix(bad, sp, rs, it, x, ps, gbase, tol, all)

def pri_fin_buf(+sp: SP, +b: M.Body, +est: Nat, +mq: MQ, evb: EVB) -> TresB:
  SP{+st, pc} = sp
  pri_pc_buf(pc, st, b, est, mq, evb)

def tb_end(z: Nat, r: TresB) -> TresB:
  r

def jk_z(x: Ctx, jk: JK) -> Nat:
  List.length(&2, Ctx, [x])

def spj_fin(spj: SPJ, +x: Ctx, +b: M.Body, +est: Nat, +mq: MQ, evb: EVB) -> TresB:
  SPJ{sp, jk} = spj
  z r = jk_z(x, jk) pri_fin_buf(sp, b, est, mq, evb)
  tb_end(z, r)

def pri_emit_buf(+b: M.Body, +q: M10.Q, +est: Nat, +ss: List<&2, List<&2, V.Point>>, +x: Ctx, +eg: List<&2, EG>) -> TresB:
  +br = M.bd_brep(b)
  +ps = all_pts(br, ss)
  +all = List.append(&2, V.Point, ps, bp_ps_of(Ty.brep_fas(br)))
  tb0 mq0 = B.tb_of(V.Point, all, pz()) meas_go(Ty.brep_es(br), ss, vx_pts(Ty.brep_vs(br)))
  +tb = tb0
  +mq = mq0
  +g0 = List.length(&2, V.Point, all)
  fo evb = faces_sp(Ty.brep_fas(br), eg, x, tb, List.length(&2, V.Point, ps), g0, TL{M10.q_chord(q), KS.fcos(M10.q_angle(q)), True{}}, all) evb_go(br, M.bd_fns(b), ss, tb, M.bd_pl(b), all)
  spj_fin(fo, x, b, est, mq, evb)

def pri_go_buf(+ok: Bool, +b: M.Body, +q: M10.Q, +est: Nat, +ss: List<&2, List<&2, V.Point>>, +x: Ctx, +eg: List<&2, EG>) -> TresB:
  match ok:
    case False{}: TresB{M10.tres_fail_est("tess-budget-exceeded", est), []}
    case True{}: pri_emit_buf(b, q, est, ss, x, eg)

def pri_q_buf(+b: M.Body, +q: M10.Q) -> TresB:
  +br = M.bd_brep(b)
  +t = tbs_of(br)
  +ss = smps_t(br, q, t)
  +x = ctx_t(br, ss, t)
  +eg = egs_of(Ty.brep_fas(br), x, TL{M10.q_chord(q), KS.fcos(M10.q_angle(q)), True{}})
  +est = eg_sum(eg)
  pri_go_buf(M10.budget_ok(est, M10.q_max(q)), b, q, est, ss, x, eg)

type BTP is Data:
  BTP{ tg: String, ts: List<&2, Tri> }

def btp_pair(bl: List<&2, List<&2, Tri>>, tags: List<&2, String>) -> List<&2, BTP>:
  match bl:
    case []: []
    case x <> t:
      match tags:
        case []: BTP{"", x} <> btp_pair(t, [])
        case g <> u: BTP{g, x} <> btp_pair(t, u)

def btp_fmt_f(u: U32, x: BTP) -> ByteBuf:
  BTP{+tg, +ts} = x
  obj_fs_buf(ts, ByteBuf.push_str(ByteBuf.with_cap(32768), tg))

def lt_btps(xs: List<&2, LXT>) -> List<&2, BTP>:
  match xs:
    case []: []
    case x <> t:
      LXT{+bl, +tg} = x
      List.append(&2, BTP, btp_pair(bl, tg), lt_btps(t))

def la_obj_buf(a: LA, +pl: M.Pl) -> List<&2, ByteBuf>:
  LA{b, +ps, ts, +s, np} = a
  +vbs = obj_vs_buf_par(ps, pl)
  +fbs = B.pmap_g(~BTP, ~U32, ~ByteBuf, ~btp_fmt_f, 1, 0, lt_btps(List.reverse(&2, LXT, s)))
  List.append(&2, ByteBuf, vbs, fbs)

def rev_emit2_buf(+a: LA, +b: M.Body, +q: M10.Q, +est: Nat) -> TresB:
  +mq = rev_mq_go(M.bd_rv(b), q)
  TresB{M10.Tres{True{}, "", [], List.length(&2, V.Point, la_ps(a)), List.length(&2, Tri, la_ts(a)), est,
    mq_chord(mq), mq_ang(mq), mq_n(mq)}, la_obj_buf(a, M.bd_pl(b))}

def rev_emit_buf(+b: M.Body, +q: M10.Q, +est: Nat) -> TresB:
  rev_emit2_buf(lath_go(M.bd_rv(b), LA{0n, [], [], [], 0n}, q), b, q, est)

def rev_go_buf(+ok: Bool, +b: M.Body, +q: M10.Q, +est: Nat) -> TresB:
  match ok:
    case False{}: TresB{M10.tres_fail_est("tess-budget-exceeded", est), []}
    case True{}: rev_emit_buf(b, q, est)

def rev_q_buf(+b: M.Body, +q: M10.Q) -> TresB:
  +est = rev_est_go(M.bd_rv(b), q)
  rev_go_buf(M10.budget_ok(est, M10.q_max(q)), b, q, est)

def body_q_buf_go(+norev: Bool, +b: M.Body, +q: M10.Q) -> TresB:
  match norev:
    case False{}: rev_q_buf(b, q)
    case True{}: pri_q_buf(b, q)

def body_q_buf(+b: M.Body, +q: M10.Q) -> TresB:
  body_q_buf_go(body_norev(b), b, q)

