import Base
import ../base/num.bend as N
import ../base/par.bend as B
import ../c00/types.bend as T
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c04/types.bend as Ty
import ../c06/model.bend as M
import ../c06/tess.bend as TS
import ./blob.bend as BL
import ../k1/sf.bend as KS
import ../c09/hx.bend as HX
import ../c09/edge.bend as ED

type WS is Data:
  WS{ ok: Bool, s: String, why: String, nent: Nat, nprod: Nat }

type ER is Data:
  ER{ ok: Bool, s: String, why: String, n: Nat }

type ER2 is Data:
  ER2{ ok: Bool, s: String, why: String, n: Nat, ids: List<&2, Nat> }

def ws_mk(+ok: Bool, +s: String, +why: String, +nent: Nat, +nprod: Nat) -> WS:
  WS{ok, s, why, nent, nprod}

def ws_ok(+r: WS) -> Bool:
  WS{ok, s, why, nent, nprod} = r
  ok

def ws_s(+r: WS) -> String:
  WS{ok, s, why, nent, nprod} = r
  s

def ws_why(+r: WS) -> String:
  WS{ok, s, why, nent, nprod} = r
  why

def ws_nent(+r: WS) -> Nat:
  WS{ok, s, why, nent, nprod} = r
  nent

def ws_nprod(+r: WS) -> Nat:
  WS{ok, s, why, nent, nprod} = r
  nprod

def er_ok(+s: String, +n: Nat) -> ER:
  ER{True{}, s, "", n}

def er_fail(+why: String, +n: Nat) -> ER:
  ER{False{}, "", why, n}

def er_ok_of(+r: ER) -> Bool:
  ER{ok, s, why, n} = r
  ok

def er_s(+r: ER) -> String:
  ER{ok, s, why, n} = r
  s

def er_why(+r: ER) -> String:
  ER{ok, s, why, n} = r
  why

def er_n(+r: ER) -> Nat:
  ER{ok, s, why, n} = r
  n

def er2_ok(+s: String, +n: Nat, +ids: List<&2, Nat>) -> ER2:
  ER2{True{}, s, "", n, ids}

def er2_fail(+why: String, +n: Nat) -> ER2:
  ER2{False{}, "", why, n, []}

def er2_ok_of(+r: ER2) -> Bool:
  ER2{ok, s, why, n, ids} = r
  ok

def er2_s(+r: ER2) -> String:
  ER2{ok, s, why, n, ids} = r
  s

def er2_why(+r: ER2) -> String:
  ER2{ok, s, why, n, ids} = r
  why

def er2_n(+r: ER2) -> Nat:
  ER2{ok, s, why, n, ids} = r
  n

def er2_ids(+r: ER2) -> List<&2, Nat>:
  ER2{ok, s, why, n, ids} = r
  ids

def er2_er(+r: ER2) -> ER:
  ER{er2_ok_of(r), er2_s(r), er2_why(r), er2_n(r)}

def er_cat_t2(+w: Bool, +a: ER, +b: ER) -> ER:
  match w:
    case True{}: ER{True{}, er_s(a) ++ er_s(b), "", er_n(b)}
    case False{}: b

def er_cat_t(+w: Bool, +a: ER, +b: ER) -> ER:
  match w:
    case True{}: er_cat_t2(er_ok_of(b), a, b)
    case False{}: a

def er_cat(+a: ER, +b: ER) -> ER:
  er_cat_t(er_ok_of(a), a, b)

def er2_cat_t2(+w: Bool, +a: ER2, +b: ER2) -> ER2:
  match w:
    case True{}: ER2{True{}, er2_s(a) ++ er2_s(b), "", er2_n(b), er2_ids(b)}
    case False{}: b

def er2_cat_t(+w: Bool, +a: ER2, +b: ER2) -> ER2:
  match w:
    case True{}: er2_cat_t2(er2_ok_of(b), a, b)
    case False{}: a

def er2_cat_s(+a: ER2, +b: ER2) -> ER2:
  er2_cat_t(er2_ok_of(a), a, b)

def st_has_dot_zz(s: String, zz: Bool) -> Bool:
  match s:
    case SNil{}: zz
    case SCon{h, t}:
      match zz:
        case True{}: True{}
        case False{}:
          +c = N.chr_code(h)
          st_has_dot_zz(t, Bool.or(U32.is_eq(c, 46), Bool.or(U32.is_eq(c, 101), U32.is_eq(c, 69))))

def st_has_dot(s: String) -> Bool:
  st_has_dot_zz(s, False{})

def st_fix_go(+dot: Bool, +s: String) -> String:
  match dot:
    case True{}: s
    case False{}: s ++ ".0"

def st_fix(+s: String) -> String:
  st_fix_go(st_has_dot(s), s)

def st_fin(+v: F64) -> Bool:
  Bool.and(F64.is_le(F64.neg(1.7976931348623157e308f64), v),
    F64.is_le(v, 1.7976931348623157e308f64))

def sw_f_t2(+w: Bool, +r: BL.NS) -> BL.NS:
  match w:
    case True{}: BL.ns_mk(True{}, st_fix(BL.ns_s(r)))
    case False{}: BL.ns_mk(False{}, BL.ns_s(r))

def sw_f_t(+r: BL.NS, +v: F64) -> BL.NS:
  sw_f_t2(Bool.and(BL.ns_ok(r), st_fin(v)), r)

def sw_f(+v: F64) -> BL.NS:
  sw_f_t(BL.st_num(v), v)

def sw_why1(+r: BL.NS) -> String:
  "step-float-not-exact " ++ BL.ns_s(r)

def sw_why_pick(+w: Bool, +a: BL.NS, +b: BL.NS) -> String:
  match w:
    case True{}: sw_why1(b)
    case False{}: sw_why1(a)

def sw_why_pick3(+wa: Bool, +wb: Bool, +a: BL.NS, +b: BL.NS, +c: BL.NS) -> String:
  match wa:
    case False{}: sw_why1(a)
    case True{}: sw_why_pick(wb, b, c)

def sw_es3_t(+w: Bool, +a: BL.NS, +b: BL.NS, +c: BL.NS, +o: String, +m: String, +p: String,
    +e: String) -> BL.ES:
  match w:
    case True{}: BL.es_ok(o ++ BL.ns_s(a) ++ m ++ BL.ns_s(b) ++ p ++ BL.ns_s(c) ++ e)
    case False{}: BL.es_fail(sw_why_pick3(BL.ns_ok(a), BL.ns_ok(b), a, b, c))

def sw_es3(+a: BL.NS, +b: BL.NS, +c: BL.NS, +o: String, +m: String, +p: String, +e: String) -> BL.ES:
  sw_es3_t(Bool.and(BL.ns_ok(a), Bool.and(BL.ns_ok(b), BL.ns_ok(c))), a, b, c, o, m, p, e)

def sw_pt(+p: V.Point) -> BL.ES:
  sw_es3(sw_f(V.pt_x(p)), sw_f(V.pt_y(p)), sw_f(V.pt_z(p)), "(", ",", ",", ")")

def sw_dir(+d: V.Dir) -> BL.ES:
  sw_es3(sw_f(V.dr_x(d)), sw_f(V.dr_y(d)), sw_f(V.dr_z(d)), "(", ",", ",", ")")

def sw_ent(+id: Nat, +body: String) -> String:
  "#" ++ Nat.show(id) ++ "=" ++ body ++ ";\n"

def sw_ref(+id: Nat) -> String:
  "#" ++ Nat.show(id)

def sw_dmap(+d: V.Dir, +pl: M.Pl) -> V.Dir:
  M.Pl{+m, +tx, +ty, +tz, +mi, +ti} = pl
  +v = M.m3_ap(m, V.dr_x(d), V.dr_y(d), V.dr_z(d))
  V.Dr{M.f_nth(v, 0n), M.f_nth(v, 1n), M.f_nth(v, 2n)}

def sw_norm(+d: V.Dir) -> V.Dir:
  BL.norm3(V.dr_x(d), V.dr_y(d), V.dr_z(d))

def sw_vpt_t2(+w: Bool, +e: BL.ES, +ctr: Nat) -> ER:
  match w:
    case True{}: er_ok(sw_ent(ctr, "CARTESIAN_POINT(''," ++ BL.es_s(e) ++ ")"), Nat.add(ctr, 1n))
    case False{}: er_fail(BL.es_why(e), Nat.add(ctr, 1n))

def sw_vpt_t(+e: BL.ES, +ctr: Nat) -> ER:
  sw_vpt_t2(BL.es_ok_of(e), e, ctr)

def sw_vpt(+v: Ty.Vertex, +pl: M.Pl, +ctr: Nat) -> ER:
  sw_vpt_t(sw_pt(TS.pl_pt(Ty.vx_p(v), pl)), ctr)

def sw_vpts_go(vs: List<&2, Ty.Vertex>, +pl: M.Pl, +ctr: Nat) -> ER:
  match vs:
    case []: ER{True{}, "", "", ctr}
    case v <> t:
      +r = sw_vpt(v, pl, ctr)
      +rr = sw_vpts_go(t, pl, er_n(r))
      er_cat(r, rr)

def sw_line_t(+w: Bool, +e: BL.ES, +i0: Nat, +vbase: Nat, +ctr: Nat) -> ER2:
  match w:
    case False{}: er2_fail(BL.es_why(e), Nat.add(ctr, 3n))
    case True{}:
      er2_ok(sw_ent(ctr, "DIRECTION(''," ++ BL.es_s(e) ++ ")") ++
        sw_ent(Nat.add(ctr, 1n), "VECTOR(''," ++ sw_ref(ctr) ++ ",1.0)") ++
        sw_ent(Nat.add(ctr, 2n), "LINE(''," ++ sw_ref(Nat.add(vbase, i0)) ++ "," ++
          sw_ref(Nat.add(ctr, 1n)) ++ ")"),
        Nat.add(ctr, 3n), [Nat.add(ctr, 2n)])

def sw_line(+w: G.Line3, +i0: Nat, +pl: M.Pl, +vbase: Nat, +ctr: Nat) -> ER2:
  G.Ln{+p, +d} = w
  +e = sw_dir(sw_norm(sw_dmap(d, pl)))
  sw_line_t(BL.es_ok_of(e), e, i0, vbase, ctr)

def sw_ns(+r: BL.ES) -> BL.NS:
  BL.ns_mk(BL.es_ok_of(r), BL.es_s(r))

def sw_axis2_t(+w: Bool, +a: BL.ES, +b: BL.ES, +c: BL.ES, +ctr: Nat) -> BL.ES:
  match w:
    case False{}: BL.es_fail(sw_why_pick3(BL.es_ok_of(a), BL.es_ok_of(b), sw_ns(a), sw_ns(b), sw_ns(c)))
    case True{}:
      BL.es_ok(sw_ent(ctr, "CARTESIAN_POINT(''," ++ BL.es_s(a) ++ ")") ++
        sw_ent(Nat.add(ctr, 1n), "DIRECTION(''," ++ BL.es_s(b) ++ ")") ++
        sw_ent(Nat.add(ctr, 2n), "DIRECTION(''," ++ BL.es_s(c) ++ ")") ++
        sw_ent(Nat.add(ctr, 3n), "AXIS2_PLACEMENT_3D(''," ++ sw_ref(ctr) ++ "," ++
          sw_ref(Nat.add(ctr, 1n)) ++ "," ++ sw_ref(Nat.add(ctr, 2n)) ++ ")"))

def sw_axis2(+loc: V.Point, +ax: V.Dir, +rf: V.Dir, +ctr: Nat) -> BL.ES:
  +a = sw_pt(loc)
  +b = sw_dir(ax)
  +c = sw_dir(rf)
  sw_axis2_t(Bool.and(BL.es_ok_of(a), Bool.and(BL.es_ok_of(b), BL.es_ok_of(c))), a, b, c, ctr)

def sw_circ_full_t(+w: Bool, +e: BL.ES, +f: BL.NS, +ctr: Nat) -> ER2:
  match w:
    case False{}: er2_fail(sw_why_pick(BL.es_ok_of(e), sw_ns(e), f), Nat.add(ctr, 5n))
    case True{}:
      er2_ok(BL.es_s(e) ++ sw_ent(Nat.add(ctr, 4n), "CIRCLE(''," ++ sw_ref(Nat.add(ctr, 3n)) ++ "," ++
        BL.ns_s(f) ++ ")"),
        Nat.add(ctr, 5n), [Nat.add(ctr, 4n)])

def sw_circ_full(+cc: G.Circle3, +pl: M.Pl, +ctr: Nat) -> ER2:
  G.Cc{+c, +u, +v, +r} = cc
  +mc = TS.pl_pt(c, pl)
  +mu = sw_dmap(u, pl)
  +mv = sw_dmap(v, pl)
  +ax = BL.cross3(V.dr_x(mu), V.dr_y(mu), V.dr_z(mu), V.dr_x(mv), V.dr_y(mv), V.dr_z(mv))
  +e = sw_axis2(mc, ax, mu, ctr)
  +f = sw_f(r)
  sw_circ_full_t(Bool.and(BL.es_ok_of(e), BL.ns_ok(f)), e, f, ctr)

def sw_circ_trim_t(+w: Bool, +e: BL.ES, +f: BL.NS, +i0: Nat, +i1: Nat, +vbase: Nat, +ctr: Nat) -> ER2:
  match w:
    case False{}: er2_fail(sw_why_pick(BL.es_ok_of(e), sw_ns(e), f), Nat.add(ctr, 6n))
    case True{}:
      er2_ok(BL.es_s(e) ++
        sw_ent(Nat.add(ctr, 4n), "CIRCLE(''," ++ sw_ref(Nat.add(ctr, 3n)) ++ "," ++ BL.ns_s(f) ++
          ")") ++
        sw_ent(Nat.add(ctr, 5n), "TRIMMED_CURVE(''," ++ sw_ref(Nat.add(ctr, 4n)) ++ ",(" ++
          sw_ref(Nat.add(vbase, i0)) ++ "),(" ++ sw_ref(Nat.add(vbase, i1)) ++ "),.T.,.CARTESIAN.)"),
        Nat.add(ctr, 6n), [Nat.add(ctr, 5n)])

def sw_circ_trim(+cc: G.Circle3, +i0: Nat, +i1: Nat, +pl: M.Pl, +vbase: Nat, +ctr: Nat) -> ER2:
  G.Cc{+c, +u, +v, +r} = cc
  +mc = TS.pl_pt(c, pl)
  +mu = sw_dmap(u, pl)
  +mv = sw_dmap(v, pl)
  +ax = BL.cross3(V.dr_x(mu), V.dr_y(mu), V.dr_z(mu), V.dr_x(mv), V.dr_y(mv), V.dr_z(mv))
  +e = sw_axis2(mc, ax, mu, ctr)
  +f = sw_f(r)
  sw_circ_trim_t(Bool.and(BL.es_ok_of(e), BL.ns_ok(f)), e, f, i0, i1, vbase, ctr)

def sw_circ_t(+w: Bool, +cc: G.Circle3, +i0: Nat, +i1: Nat, +pl: M.Pl, +vbase: Nat, +ctr: Nat) -> ER2:
  match w:
    case True{}: sw_circ_full(cc, pl, ctr)
    case False{}: sw_circ_trim(cc, i0, i1, pl, vbase, ctr)

def sw_circ(+w: G.Circle3, +lo: F64, +hi: F64, +i0: Nat, +i1: Nat, +pl: M.Pl, +vbase: Nat,
    +ctr: Nat) -> ER2:
  sw_circ_t(Bool.and(Nat.is_eq(i0, i1),
    Bool.and(F64.is_eq(lo, F64.neg(1.0f64)), F64.is_eq(hi, 1.0f64))), w, i0, i1, pl, vbase, ctr)

def sw_ns_bc_t(+w: Bool, +b: BL.ES, +c: BL.ES) -> BL.NS:
  match w:
    case True{}: BL.ns_mk(True{}, "")
    case False{}: BL.ns_mk(False{}, sw_why_pick(BL.es_ok_of(b), sw_ns(b), sw_ns(c)))

def sw_ns_bc(+b: BL.ES, +c: BL.ES) -> BL.NS:
  sw_ns_bc_t(Bool.and(BL.es_ok_of(b), BL.es_ok_of(c)), b, c)

def sw_ns_w_t(+w: Bool, +d: BL.NS, +e: BL.NS, +f: BL.NS) -> BL.NS:
  match w:
    case True{}: BL.ns_mk(True{}, "")
    case False{}: BL.ns_mk(False{}, sw_why_pick3(BL.ns_ok(d), BL.ns_ok(e), d, e, f))

def sw_ns_w(+d: BL.NS, +e: BL.NS, +f: BL.NS) -> BL.NS:
  sw_ns_w_t(Bool.and(BL.ns_ok(d), Bool.and(BL.ns_ok(e), BL.ns_ok(f))), d, e, f)

def sw_why_rq(+a: BL.ES, +b: BL.ES, +c: BL.ES, +d: BL.NS, +e: BL.NS, +f: BL.NS) -> String:
  sw_why_pick3(BL.es_ok_of(a), Bool.and(BL.es_ok_of(b), BL.es_ok_of(c)), sw_ns(a), sw_ns_bc(b, c),
    sw_ns_w(d, e, f))

def sw_rq_go(+w: Bool, +a: BL.ES, +b: BL.ES, +c: BL.ES, +d: BL.NS, +e: BL.NS, +f: BL.NS,
    +ctr: Nat) -> ER2:
  match w:
    case False{}: er2_fail(sw_why_rq(a, b, c, d, e, f), Nat.add(ctr, 4n))
    case True{}:
      er2_ok(sw_ent(ctr, "CARTESIAN_POINT(''," ++ BL.es_s(a) ++ ")") ++
        sw_ent(Nat.add(ctr, 1n), "CARTESIAN_POINT(''," ++ BL.es_s(b) ++ ")") ++
        sw_ent(Nat.add(ctr, 2n), "CARTESIAN_POINT(''," ++ BL.es_s(c) ++ ")") ++
        sw_ent(Nat.add(ctr, 3n), "(BOUNDED_CURVE()B_SPLINE_CURVE(2,(" ++ sw_ref(ctr) ++ "," ++
          sw_ref(Nat.add(ctr, 1n)) ++ "," ++ sw_ref(Nat.add(ctr, 2n)) ++ "),.UNSPECIFIED.,.F.,.F.)" ++
          "B_SPLINE_CURVE_WITH_KNOTS((3,3),(0.,1.),.PIECEWISE_BEZIER_KNOTS.)CURVE()" ++
          "GEOMETRIC_REPRESENTATION_ITEM()RATIONAL_B_SPLINE_CURVE((" ++ BL.ns_s(d) ++ "," ++
          BL.ns_s(e) ++ "," ++ BL.ns_s(f) ++ "))REPRESENTATION_ITEM(''))"),
        Nat.add(ctr, 4n), [Nat.add(ctr, 3n)])

def sw_lp(+p: V.Point, +q: V.Point, +t: F64) -> V.Point:
  +x = F64.add(V.pt_x(p), F64.mul(t, F64.sub(V.pt_x(q), V.pt_x(p))))
  +y = F64.add(V.pt_y(p), F64.mul(t, F64.sub(V.pt_y(q), V.pt_y(p))))
  +z = F64.add(V.pt_z(p), F64.mul(t, F64.sub(V.pt_z(q), V.pt_z(p))))
  V.Pt{x, y, z}

def sw_sc(+p: V.Point, +s: F64) -> V.Point:
  +x = F64.mul(V.pt_x(p), s)
  +y = F64.mul(V.pt_y(p), s)
  +z = F64.mul(V.pt_z(p), s)
  V.Pt{x, y, z}

def sw_fl(+a: F64, +b: F64, +t: F64) -> F64:
  F64.add(a, F64.mul(t, F64.sub(b, a)))

def sw_bl2(+a: V.Point, +b: V.Point, +c: V.Point, +t1: F64, +t2: F64) -> V.Point:
  sw_lp(sw_lp(a, b, t1), sw_lp(b, c, t1), t2)

def sw_wl2(+a: F64, +b: F64, +c: F64, +t1: F64, +t2: F64) -> F64:
  sw_fl(sw_fl(a, b, t1), sw_fl(b, c, t1), t2)

def sw_rq_pt(+h0: V.Point, +h1: V.Point, +h2: V.Point, +w: F64, +t1: F64, +t2: F64) -> V.Point:
  sw_sc(sw_bl2(h0, h1, h2, t1, t2), F64.div(1.0f64, w))

def sw_rq_sub(+rq: G.RQBez, +lo: F64, +hi: F64) -> G.RQBez:
  G.Rq{+p0, +p1, +p2, +w0, +w1, +w2} = rq
  +h0 = sw_sc(p0, w0)
  +h1 = sw_sc(p1, w1)
  +h2 = sw_sc(p2, w2)
  +a = sw_wl2(w0, w1, w2, lo, lo)
  +b = sw_wl2(w0, w1, w2, lo, hi)
  +c = sw_wl2(w0, w1, w2, hi, hi)
  +q0 = sw_rq_pt(h0, h1, h2, a, lo, lo)
  +q1 = sw_rq_pt(h0, h1, h2, b, lo, hi)
  +q2 = sw_rq_pt(h0, h1, h2, c, hi, hi)
  G.Rq{q0, q1, q2, a, b, c}

def sw_rq_d(+unit: Bool, +rq: G.RQBez, +lo: F64, +hi: F64) -> G.RQBez:
  match unit:
    case True{}: rq
    case False{}: sw_rq_sub(rq, lo, hi)

def sw_bl3(+bz: G.Bez3, +t1: F64, +t2: F64, +t3: F64) -> V.Point:
  G.Bz{+p0, +p1, +p2, +p3} = bz
  +a = sw_lp(p0, p1, t1)
  +b = sw_lp(p1, p2, t1)
  +c = sw_lp(p2, p3, t1)
  sw_lp(sw_lp(a, b, t2), sw_lp(b, c, t2), t3)

def sw_bz_sub(+bz: G.Bez3, +lo: F64, +hi: F64) -> G.Bez3:
  +q0 = sw_bl3(bz, lo, lo, lo)
  +q1 = sw_bl3(bz, lo, lo, hi)
  +q2 = sw_bl3(bz, lo, hi, hi)
  +q3 = sw_bl3(bz, hi, hi, hi)
  G.Bz{q0, q1, q2, q3}

def sw_bz_d(+unit: Bool, +bz: G.Bez3, +lo: F64, +hi: F64) -> G.Bez3:
  match unit:
    case True{}: bz
    case False{}: sw_bz_sub(bz, lo, hi)

def sw_unit(+lo: F64, +hi: F64) -> Bool:
  Bool.and(F64.is_eq(lo, 0.0f64), F64.is_eq(hi, 1.0f64))

def sw_rq_pos(+rq: G.RQBez) -> Bool:
  Bool.and(F64.is_lt(0.0f64, G.rq_w0(rq)), Bool.and(F64.is_lt(0.0f64, G.rq_w1(rq)),
    F64.is_lt(0.0f64, G.rq_w2(rq))))

def sw_rq_t(+w: Bool, +rq: G.RQBez, +pl: M.Pl, +ctr: Nat) -> ER2:
  match w:
    case False{}: er2_fail("step-bspline-dom-invalid", Nat.add(ctr, 4n))
    case True{}:
      G.Rq{+p0, +p1, +p2, +w0, +w1, +w2} = rq
      +a = sw_pt(TS.pl_pt(p0, pl))
      +b = sw_pt(TS.pl_pt(p1, pl))
      +c = sw_pt(TS.pl_pt(p2, pl))
      +d = sw_f(w0)
      +e = sw_f(w1)
      +f = sw_f(w2)
      sw_rq_go(Bool.and(BL.es_ok_of(a), Bool.and(BL.es_ok_of(b), Bool.and(BL.es_ok_of(c),
        Bool.and(BL.ns_ok(d), Bool.and(BL.ns_ok(e), BL.ns_ok(f)))))), a, b, c, d, e, f, ctr)

def sw_rq_w(+q: G.RQBez, +lo: F64, +hi: F64, +pl: M.Pl, +ctr: Nat) -> ER2:
  sw_rq_t(Bool.and(F64.is_lt(lo, hi), sw_rq_pos(q)), q, pl, ctr)

def sw_rq(+w: G.RQBez, +lo: F64, +hi: F64, +pl: M.Pl, +ctr: Nat) -> ER2:
  sw_rq_w(sw_rq_d(sw_unit(lo, hi), w, lo, hi), lo, hi, pl, ctr)

def sw_why_bz(+a: BL.ES, +b: BL.ES, +c: BL.ES, +d: BL.ES) -> String:
  sw_why_pick3(BL.es_ok_of(a), Bool.and(BL.es_ok_of(b), BL.es_ok_of(c)), sw_ns(a), sw_ns_bc(b, c),
    sw_ns(d))

def sw_bz_go(+w: Bool, +a: BL.ES, +b: BL.ES, +c: BL.ES, +d: BL.ES, +ctr: Nat) -> ER2:
  match w:
    case False{}: er2_fail(sw_why_bz(a, b, c, d), Nat.add(ctr, 5n))
    case True{}:
      er2_ok(sw_ent(ctr, "CARTESIAN_POINT(''," ++ BL.es_s(a) ++ ")") ++
        sw_ent(Nat.add(ctr, 1n), "CARTESIAN_POINT(''," ++ BL.es_s(b) ++ ")") ++
        sw_ent(Nat.add(ctr, 2n), "CARTESIAN_POINT(''," ++ BL.es_s(c) ++ ")") ++
        sw_ent(Nat.add(ctr, 3n), "CARTESIAN_POINT(''," ++ BL.es_s(d) ++ ")") ++
        sw_ent(Nat.add(ctr, 4n), "B_SPLINE_CURVE_WITH_KNOTS('',3,(" ++ sw_ref(ctr) ++ "," ++
          sw_ref(Nat.add(ctr, 1n)) ++ "," ++ sw_ref(Nat.add(ctr, 2n)) ++ "," ++
          sw_ref(Nat.add(ctr, 3n)) ++ "),.UNSPECIFIED.,.F.,.F.,(4,4),(0.,1.),.PIECEWISE_BEZIER_KNOTS.)"),
        Nat.add(ctr, 5n), [Nat.add(ctr, 4n)])

def sw_bz_t(+w: Bool, +bz: G.Bez3, +pl: M.Pl, +ctr: Nat) -> ER2:
  match w:
    case False{}: er2_fail("step-bspline-dom-invalid", Nat.add(ctr, 5n))
    case True{}:
      G.Bz{+p0, +p1, +p2, +p3} = bz
      +a = sw_pt(TS.pl_pt(p0, pl))
      +b = sw_pt(TS.pl_pt(p1, pl))
      +c = sw_pt(TS.pl_pt(p2, pl))
      +d = sw_pt(TS.pl_pt(p3, pl))
      sw_bz_go(Bool.and(BL.es_ok_of(a), Bool.and(BL.es_ok_of(b), Bool.and(BL.es_ok_of(c),
        BL.es_ok_of(d)))), a, b, c, d, ctr)

def sw_bz(+w: G.Bez3, +lo: F64, +hi: F64, +pl: M.Pl, +ctr: Nat) -> ER2:
  sw_bz_t(F64.is_lt(lo, hi), sw_bz_d(sw_unit(lo, hi), w, lo, hi), pl, ctr)

def nfl(+n: Nat) -> F64:
  U64.to_f64(U64.from_nat(n))

def hm_eps() -> F64:
  1.0e-6f64

def hm_n(+m4: F64, +sp: F64) -> Nat:
  Nat.add(U64.to_nat(F64.to_u64(F64.min(F64.div(sp, F64.sqrt(F64.sqrt(F64.div(F64.mul(384.0f64, hm_eps()), F64.max(m4, 1.0e-300f64))))), 1.0e7f64))), 1n)

def sh_dv(+w: G.SpiralHelix, +t: F64) -> V.Dir:
  G.Sh{o, +u, +v, +a, +r0, +kr, z0, +kz} = w
  +ct = KS.fcos(t)
  +st = KS.fsin(t)
  KS.dadd(KS.dadd(KS.dscale(kr, KS.dadd(KS.dscale(ct, u), st, v)), F64.add(r0, F64.mul(kr, t)), KS.dadd(KS.dscale(F64.neg(st), u), ct, v)), kz, a)

def sh_m4(+w: G.SpiralHelix, +lo: F64, +hi: F64) -> F64:
  G.Sh{o, u, v, a, +r0, +kr, z0, kz} = w
  +rm = F64.max(F64.abs(F64.add(r0, F64.mul(kr, lo))), F64.abs(F64.add(r0, F64.mul(kr, hi))))
  F64.sqrt(F64.add(F64.mul(rm, rm), F64.mul(16.0f64, F64.mul(kr, kr))))

def hm_go(c: Nat, +w: G.SpiralHelix, +lo: F64, +h: F64, +acc: List<&2, V.Point>) -> List<&2, V.Point>:
  match c:
    case 0n: acc
    case 1n+(+i):
      +ta = F64.add(lo, F64.mul(h, nfl(i)))
      +tb = F64.add(lo, F64.mul(h, nfl(Nat.add(i, 1n))))
      +h3 = F64.div(h, 3.0f64)
      +pa = HX.sh_at(w, ta)
      hm_go(i, w, lo, h, pa <> HX.pd(pa, h3, sh_dv(w, ta)) <> HX.pd(HX.sh_at(w, tb), F64.neg(h3), sh_dv(w, tb)) <> acc)

def hm_pts(+w: G.SpiralHelix, +n: Nat, +lo: F64, +h: F64) -> List<&2, V.Point>:
  hm_go(n, w, lo, h, [HX.sh_at(w, F64.add(lo, F64.mul(h, nfl(n))))])

def hp_ok_zz(ps: List<&2, V.Point>, zz: Bool, +pl: M.Pl) -> Bool:
  match ps:
    case []: zz
    case +p <> t:
      match zz:
        case False{}: False{}
        case True{}: hp_ok_zz(t, BL.es_ok_of(sw_pt(TS.pl_pt(p, pl))), pl)

def hp_ok(ps: List<&2, V.Point>, +pl: M.Pl) -> Bool:
  hp_ok_zz(ps, True{}, pl)

def hp_s(ps: List<&2, V.Point>, +pl: M.Pl, +ctr: Nat) -> String:
  match ps:
    case []: ""
    case +p <> t: sw_ent(ctr, "CARTESIAN_POINT(''," ++ BL.es_s(sw_pt(TS.pl_pt(p, pl))) ++ ")") ++ hp_s(t, pl, Nat.add(ctr, 1n))

def hr_tail(c: Nat, +ctr: Nat) -> String:
  match c:
    case 0n: ""
    case 1n+d: "," ++ sw_ref(ctr) ++ hr_tail(d, Nat.add(ctr, 1n))

def hr_s(c: Nat, +ctr: Nat) -> String:
  match c:
    case 0n: ""
    case 1n+d: sw_ref(ctr) ++ hr_tail(d, Nat.add(ctr, 1n))

def hr2_tail(c: Nat, +ctr: Nat) -> String:
  match c:
    case 0n: ""
    case 1n+d: ",(" ++ sw_ref(ctr) ++ "," ++ sw_ref(Nat.add(ctr, 1n)) ++ ")" ++ hr2_tail(d, Nat.add(ctr, 2n))

def hr2_s(c: Nat, +ctr: Nat) -> String:
  match c:
    case 0n: ""
    case 1n+d: "(" ++ sw_ref(ctr) ++ "," ++ sw_ref(Nat.add(ctr, 1n)) ++ ")" ++ hr2_tail(d, Nat.add(ctr, 2n))

def hk_mu(c: Nat) -> String:
  match c:
    case 0n: ""
    case 1n+d: ",3" ++ hk_mu(d)

def hk_mults(+n: Nat) -> String:
  "4" ++ hk_mu(Nat.sub(n, 1n)) ++ ",4"

def hk_ok_zz(c: Nat, zz: Bool, +lo: F64, +h: F64, +i: Nat) -> Bool:
  match c:
    case 0n: zz
    case 1n+d:
      match zz:
        case False{}: False{}
        case True{}: hk_ok_zz(d, BL.ns_ok(sw_f(F64.add(lo, F64.mul(h, nfl(i))))), lo, h, Nat.add(i, 1n))

def hk_ok(c: Nat, +lo: F64, +h: F64, +i: Nat) -> Bool:
  hk_ok_zz(c, True{}, lo, h, i)

def hk_tail(c: Nat, +lo: F64, +h: F64, +i: Nat) -> String:
  match c:
    case 0n: ""
    case 1n+d: "," ++ BL.ns_s(sw_f(F64.add(lo, F64.mul(h, nfl(i))))) ++ hk_tail(d, lo, h, Nat.add(i, 1n))

def hk_s(c: Nat, +lo: F64, +h: F64, +i: Nat) -> String:
  match c:
    case 0n: ""
    case 1n+d: BL.ns_s(sw_f(F64.add(lo, F64.mul(h, nfl(i))))) ++ hk_tail(d, lo, h, Nat.add(i, 1n))

def sw_bsc(+ps: List<&2, V.Point>, +n: Nat, +lo: F64, +h: F64, +pl: M.Pl, +ctr: Nat) -> ER2:
  +np = Nat.add(Nat.mul(3n, n), 1n)
  +cid = Nat.add(ctr, np)
  Bool.pick(ER2, Bool.and(hp_ok(ps, pl), hk_ok(Nat.add(n, 1n), lo, h, 0n)),
    er2_ok(hp_s(ps, pl, ctr) ++ sw_ent(cid, "B_SPLINE_CURVE_WITH_KNOTS('',3,(" ++ hr_s(np, ctr) ++ "),.UNSPECIFIED.,.F.,.F.,(" ++ hk_mults(n) ++ "),(" ++
      hk_s(Nat.add(n, 1n), lo, h, 0n) ++ "),.UNSPECIFIED.)"), Nat.add(cid, 1n), [cid]),
    er2_fail("step-float-not-exact helix-control-point", Nat.add(cid, 1n)))

def sw_sh(+w: G.SpiralHelix, +lo: F64, +hi: F64, +pl: M.Pl, +ctr: Nat) -> ER2:
  +n = hm_n(sh_m4(w, lo, hi), F64.sub(hi, lo))
  +h = F64.div(F64.sub(hi, lo), nfl(n))
  Bool.pick(ER2, F64.is_lt(lo, hi), sw_bsc(hm_pts(w, n, lo, h), n, lo, h, pl, ctr), er2_fail("step-bspline-dom-invalid", ctr))

def sw_bez(straight: Bool, +w: G.Bez3, +lo: F64, +hi: F64, +i0: Nat, +pl: M.Pl, +vbase: Nat, +ctr: Nat) -> ER2:
  match straight:
    case False{}: sw_bz(w, lo, hi, pl, ctr)
    case True{}: sw_line(G.Ln{G.bz_p0(w), KS.psub(G.bz_p3(w), G.bz_p0(w))}, i0, pl, vbase, ctr)

def sw_curve_cv(+curve: G.GVal, +lo: F64, +hi: F64, +i0: Nat, +i1: Nat, +pl: M.Pl, +vbase: Nat,
    +ctr: Nat) -> ER2:
  match curve:
    case G.GV_ln{w}: sw_line(w, i0, pl, vbase, ctr)
    case G.GV_cc{w}: sw_circ(w, lo, hi, i0, i1, pl, vbase, ctr)
    case G.GV_rq{w}: sw_rq(w, lo, hi, pl, ctr)
    case G.GV_bz{+w}: sw_bez(ED.bz_is_line(w), w, lo, hi, i0, pl, vbase, ctr)
    case G.GV_sh{w}: sw_sh(w, lo, hi, pl, ctr)
    case _: er2_fail("step-curve-not-in-profile " ++ BL.gv_nm(curve), ctr)

def sw_curve_kind(+k: Ty.EdgeKind, +e: Ty.Edge, +i0: Nat, +i1: Nat, +pl: M.Pl, +vbase: Nat,
    +ctr: Nat) -> ER2:
  match k:
    case Ty.EK_degenerate{}: er2_fail("step-degenerate-edge-not-in-profile", ctr)
    case Ty.EK_curve{+curve, +dom}: sw_curve_cv(curve, G.dom_lo(dom), G.dom_hi(dom), i0, i1, pl,
      vbase, ctr)

def sw_curve_t2(+w: Bool, +e: Ty.Edge, +i0: Nat, +i1: Nat, +pl: M.Pl, +vbase: Nat, +ctr: Nat) -> ER2:
  match w:
    case False{}: er2_fail("step-index-out-of-range", ctr)
    case True{}: sw_curve_kind(Ty.ed_kind(e), e, i0, i1, pl, vbase, ctr)

def sw_curve(+e: Ty.Edge, +nv: Nat, +pl: M.Pl, +vbase: Nat, +ctr: Nat) -> ER2:
  +i0 = BL.hv_i(Ty.ed_v0(e))
  +i1 = BL.hv_i(Ty.ed_v1(e))
  sw_curve_t2(Bool.and(Nat.is_lt(i0, nv), Nat.is_lt(i1, nv)), e, i0, i1, pl, vbase, ctr)

def sw_curves_go(es: List<&2, Ty.Edge>, +nv: Nat, +pl: M.Pl, +vbase: Nat, +ctr: Nat,
    +acc: List<&2, Nat>) -> ER2:
  match es:
    case []: ER2{True{}, "", "", ctr, List.reverse(&2, Nat, acc)}
    case e <> t:
      +r = sw_curve(e, nv, pl, vbase, ctr)
      +rr = sw_curves_go(t, nv, pl, vbase, er2_n(r), List.append(&2, Nat, er2_ids(r), acc))
      er2_cat_s(r, rr)

def sw_surf_pl_t(+w: Bool, +e: BL.ES, +ctr: Nat) -> ER2:
  match w:
    case False{}: er2_fail(BL.es_why(e), Nat.add(ctr, 5n))
    case True{}:
      er2_ok(BL.es_s(e) ++ sw_ent(Nat.add(ctr, 4n), "PLANE(''," ++ sw_ref(Nat.add(ctr, 3n)) ++ ")"),
        Nat.add(ctr, 5n), [Nat.add(ctr, 4n)])

def sw_surf_pl(+w: G.Plane3, +pl: M.Pl, +ctr: Nat) -> ER2:
  G.Pl{+o, +u, +v} = w
  +mo = TS.pl_pt(o, pl)
  +mu = sw_dmap(u, pl)
  +mv = sw_dmap(v, pl)
  +ax = BL.cross3(V.dr_x(mu), V.dr_y(mu), V.dr_z(mu), V.dr_x(mv), V.dr_y(mv), V.dr_z(mv))
  +e = sw_axis2(mo, ax, mu, ctr)
  sw_surf_pl_t(BL.es_ok_of(e), e, ctr)

def sw_surf_sp_t(+w: Bool, +e: BL.ES, +f: BL.NS, +ctr: Nat) -> ER2:
  match w:
    case False{}: er2_fail(sw_why_pick(BL.es_ok_of(e), sw_ns(e), f), Nat.add(ctr, 5n))
    case True{}:
      er2_ok(BL.es_s(e) ++ sw_ent(Nat.add(ctr, 4n), "SPHERICAL_SURFACE(''," ++ sw_ref(Nat.add(ctr,
        3n)) ++ "," ++ BL.ns_s(f) ++ ")"),
        Nat.add(ctr, 5n), [Nat.add(ctr, 4n)])

def sw_seg_d(+a: V.Point, +b: V.Point, +p: V.Point) -> F64:
  +d = KS.psub(b, a)
  +l2 = KS.dot(d, d)
  +t0 = Bool.pick(F64, F64.is_lt(0.0f64, l2), F64.div(KS.dot(KS.psub(p, a), d), l2), 0.0f64)
  +t = F64.min(1.0f64, F64.max(0.0f64, t0))
  KS.dist(p, KS.padd(a, t, d))

def sw_rq_mid(+w: G.RQBez, +pl: M.Pl) -> V.Point:
  G.Rq{+p0, +p1, +p2, +w0, +w1, +w2} = w
  +a = TS.pl_pt(p0, pl)
  +b = TS.pl_pt(p1, pl)
  +c = TS.pl_pt(p2, pl)
  +d = F64.add(F64.add(w0, F64.mul(2.0f64, w1)), w2)
  +k = F64.mul(2.0f64, w1)
  V.Pt{F64.div(F64.add(F64.add(F64.mul(w0, V.pt_x(a)), F64.mul(k, V.pt_x(b))), F64.mul(w2, V.pt_x(c))), d),
    F64.div(F64.add(F64.add(F64.mul(w0, V.pt_y(a)), F64.mul(k, V.pt_y(b))), F64.mul(w2, V.pt_y(c))), d),
    F64.div(F64.add(F64.add(F64.mul(w0, V.pt_z(a)), F64.mul(k, V.pt_z(b))), F64.mul(w2, V.pt_z(c))), d)}

def sw_bz_mid(+w: G.Bez3, +pl: M.Pl) -> V.Point:
  G.Bz{+p0, +p1, +p2, +p3} = w
  +a = TS.pl_pt(p0, pl)
  +b = TS.pl_pt(p1, pl)
  +c = TS.pl_pt(p2, pl)
  +d = TS.pl_pt(p3, pl)
  V.Pt{F64.add(F64.add(F64.mul(0.125f64, V.pt_x(a)), F64.mul(0.375f64, V.pt_x(b))), F64.add(F64.mul(0.375f64, V.pt_x(c)), F64.mul(0.125f64, V.pt_x(d)))),
    F64.add(F64.add(F64.mul(0.125f64, V.pt_y(a)), F64.mul(0.375f64, V.pt_y(b))), F64.add(F64.mul(0.375f64, V.pt_y(c)), F64.mul(0.125f64, V.pt_y(d)))),
    F64.add(F64.add(F64.mul(0.125f64, V.pt_z(a)), F64.mul(0.375f64, V.pt_z(b))), F64.add(F64.mul(0.375f64, V.pt_z(c)), F64.mul(0.125f64, V.pt_z(d))))}

def sw_cc_d(+cc: G.Circle3, +pl: M.Pl, +p: V.Point) -> F64:
  G.Cc{+c0, +u, +v, +r} = cc
  +mc = TS.pl_pt(c0, pl)
  +mu = sw_dmap(u, pl)
  +mv = sw_dmap(v, pl)
  +n = KS.dunit(KS.cross(mu, mv))
  +q = KS.psub(p, mc)
  +h = KS.dot(q, n)
  +rad = KS.dlen(KS.dadd(q, F64.neg(h), n))
  +dr = F64.sub(rad, r)
  F64.sqrt(F64.add(F64.mul(dr, dr), F64.mul(h, h)))

def sw_ek_d(+k: Ty.EdgeKind, +pa: V.Point, +pb: V.Point, +pl: M.Pl, +p: V.Point) -> F64:
  match k:
    case Ty.EK_degenerate{}: sw_seg_d(pa, pb, p)
    case Ty.EK_curve{c, d}:
      match c:
        case G.GV_rq{w}:
          +m = sw_rq_mid(w, pl)
          F64.min(sw_seg_d(pa, m, p), sw_seg_d(m, pb, p))
        case G.GV_bz{w}:
          +m = sw_bz_mid(w, pl)
          F64.min(sw_seg_d(pa, m, p), sw_seg_d(m, pb, p))
        case G.GV_cc{w}: sw_cc_d(w, pl, p)
        case _: sw_seg_d(pa, pb, p)

def sw_ces_d(hs: List<&2, Ty.HCoedge>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>, +pl: M.Pl, +p: V.Point, +best: F64) -> F64:
  match hs:
    case []: best
    case +h <> +t:
      +ed = B.tb_get(Ty.Edge, te, U32.from_nat(Ty.he_idx(Ty.ce_edge(B.tb_get(Ty.Coedge, tc, U32.from_nat(Ty.hc_idx(h)))))))
      +pa = TS.pl_pt(M.vpt(tv, Ty.ed_v0(ed), M.pl_id()), pl)
      +pb = TS.pl_pt(M.vpt(tv, Ty.ed_v1(ed), M.pl_id()), pl)
      sw_ces_d(t, tc, te, tv, pl, p, F64.min(best, sw_ek_d(Ty.ed_kind(ed), pa, pb, pl, p)))

def sw_lps_d(ls: List<&2, Ty.HLoop>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>, +pl: M.Pl, +p: V.Point, +best: F64) -> F64:
  match ls:
    case []: best
    case +l <> t: sw_lps_d(t, tl, tc, te, tv, pl, p, sw_ces_d(Ty.lp_ces(B.tb_get(Ty.Loop, tl, U32.from_nat(Ty.hlp_idx(l)))), tc, te, tv, pl, p, best))

def sw_sph_axes() -> List<&2, V.Dir>:
  +k = {0.5773502691896258f64 : F64}
  [V.Dr{0.0f64, 0.0f64, 1.0f64}, V.Dr{1.0f64, 0.0f64, 0.0f64}, V.Dr{0.0f64, 1.0f64, 0.0f64},
    V.Dr{k, k, k}, V.Dr{k, F64.neg(k), k}, V.Dr{F64.neg(k), k, k}, V.Dr{k, k, F64.neg(k)}]

def sw_best_sp(xs: List<&2, V.Dir>, +ls: List<&2, Ty.HLoop>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>,
    +pl: M.Pl, +mc: V.Point, +r: F64, +best: V.Dir, +bd: F64) -> V.Dir:
  match xs:
    case []: best
    case +h <> +t:
      +inf = F64.div(1.0f64, 0.0f64)
      +d = F64.min(sw_lps_d(ls, tl, tc, te, tv, pl, KS.padd(mc, r, h), inf),
        sw_lps_d(ls, tl, tc, te, tv, pl, KS.padd(mc, F64.neg(r), h), inf))
      +ok = F64.is_lt(bd, d)
      sw_best_sp(t, ls, tl, tc, te, tv, pl, mc, r, Bool.pick(V.Dir, ok, h, best), Bool.pick(F64, ok, d, bd))

type SpFr is Data:
  SpFr{ ax: V.Dir, rf: V.Dir }

type SpGc is Data:
  SpGc{ has: Bool, n: V.Dir, ps: List<&2, V.Dir>, vs: V.Dir }

def sw_dadd3(+a: V.Dir, +b: V.Dir) -> V.Dir:
  V.Dr{F64.add(V.dr_x(a), V.dr_x(b)), F64.add(V.dr_y(a), V.dr_y(b)), F64.add(V.dr_z(a), V.dr_z(b))}

def sw_gc_add2(same: Bool, +n: V.Dir, +gn: V.Dir, +a: V.Dir, +b: V.Dir, +ps: List<&2, V.Dir>, +vs: V.Dir) -> SpGc:
  match same:
    case True{}: SpGc{True{}, gn, KS.dunit(a) <> (KS.dunit(b) <> ps), vs}
    case False{}: SpGc{True{}, gn, ps, vs}

def sw_gc_add1(has: Bool, +n: V.Dir, +gn: V.Dir, +a: V.Dir, +b: V.Dir, +ps: List<&2, V.Dir>, +vs: V.Dir) -> SpGc:
  match has:
    case False{}: SpGc{True{}, n, KS.dunit(a) <> (KS.dunit(b) <> ps), vs}
    case True{}: sw_gc_add2(F64.is_lt(0.999999f64, F64.abs(KS.dot(n, gn))), n, gn, a, b, ps, vs)

def sw_gc_add(is_gc: Bool, +n: V.Dir, +a: V.Dir, +b: V.Dir, +acc: SpGc) -> SpGc:
  match is_gc:
    case False{}: acc
    case True{}:
      SpGc{+has, +gn, +ps, +vs} = acc
      sw_gc_add1(has, n, gn, a, b, ps, vs)

def sw_gc_rq(+w: G.RQBez, +pl: M.Pl, +mc: V.Point, +r: F64, +acc: SpGc) -> SpGc:
  G.Rq{+p0, +p1, +p2, w0, w1, w2} = w
  +q0 = TS.pl_pt(p0, pl)
  +q1 = TS.pl_pt(p1, pl)
  +q2 = TS.pl_pt(p2, pl)
  +a = KS.psub(q0, mc)
  +b = KS.psub(q2, mc)
  +cr = KS.cross(KS.psub(q1, q0), KS.psub(q2, q1))
  +nl = KS.dlen(cr)
  +n = KS.dunit(cr)
  +ok = Bool.and(F64.is_lt(F64.mul(1.0e-12f64, F64.mul(r, r)), nl),
    F64.is_lt(F64.abs(KS.dot(a, n)), F64.mul(1.0e-5f64, r)))
  sw_gc_add(ok, n, a, b, acc)

def sw_gc_ek(k: Ty.EdgeKind, +pl: M.Pl, +mc: V.Point, +r: F64, +acc: SpGc) -> SpGc:
  match k:
    case Ty.EK_degenerate{}: acc
    case Ty.EK_curve{c, d}:
      match c:
        case G.GV_rq{w}: sw_gc_rq(w, pl, mc, r, acc)
        case _: acc

def sw_gc_vadd(acc: SpGc, +dv: V.Dir) -> SpGc:
  SpGc{has, gn, ps, vs} = acc
  SpGc{has, gn, ps, sw_dadd3(vs, dv)}

def sw_gc_ces(hs: List<&2, Ty.HCoedge>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>,
    +pl: M.Pl, +mc: V.Point, +r: F64, +acc: SpGc) -> SpGc:
  match hs:
    case []: acc
    case +h <> +t:
      +ed = B.tb_get(Ty.Edge, te, U32.from_nat(Ty.he_idx(Ty.ce_edge(B.tb_get(Ty.Coedge, tc, U32.from_nat(Ty.hc_idx(h)))))))
      +pa = TS.pl_pt(M.vpt(tv, Ty.ed_v0(ed), M.pl_id()), pl)
      +pb = TS.pl_pt(M.vpt(tv, Ty.ed_v1(ed), M.pl_id()), pl)
      +acc1 = sw_gc_vadd(acc, sw_dadd3(KS.psub(pa, mc), KS.psub(pb, mc)))
      sw_gc_ces(t, tc, te, tv, pl, mc, r, sw_gc_ek(Ty.ed_kind(ed), pl, mc, r, acc1))

def sw_gc_lps(ls: List<&2, Ty.HLoop>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>,
    +tv: B.Tb<&2, Ty.Vertex>, +pl: M.Pl, +mc: V.Point, +r: F64, +acc: SpGc) -> SpGc:
  match ls:
    case []: acc
    case +l <> +t:
      sw_gc_lps(t, tl, tc, te, tv, pl, mc, r,
        sw_gc_ces(Ty.lp_ces(B.tb_get(Ty.Loop, tl, U32.from_nat(Ty.hlp_idx(l)))), tc, te, tv, pl, mc, r, acc))

def sw_has_z_zz(ps: List<&2, V.Dir>, zz: Bool) -> Bool:
  match ps:
    case []: zz
    case +u <> t:
      match zz:
        case True{}: True{}
        case False{}: sw_has_z_zz(t, F64.is_lt(0.999999999f64, F64.abs(V.dr_z(u))))

def sw_has_anti_zz(xs: List<&2, V.Dir>, zz: Bool, +u: V.Dir) -> Bool:
  match xs:
    case []: zz
    case +v <> t:
      match zz:
        case True{}: True{}
        case False{}: sw_has_anti_zz(t, F64.is_lt(KS.dot(u, v), F64.neg(0.99999f64)), u)

def sw_pick_ax_zz(xs: List<&2, V.Dir>, done: Bool, +cur: V.Dir, +all: List<&2, V.Dir>) -> V.Dir:
  match xs:
    case []: cur
    case +u <> t:
      match done:
        case True{}: cur
        case False{}:
          +hit = sw_has_anti_zz(all, False{}, u)
          sw_pick_ax_zz(t, hit, Bool.pick(V.Dir, hit, u, cur), all)

def sw_hd_d(xs: List<&2, V.Dir>) -> V.Dir:
  match xs:
    case []: V.Dr{0.0f64, 0.0f64, 1.0f64}
    case +h <> t: h

def sw_sp_canon() -> SpFr:
  SpFr{V.Dr{0.0f64, 0.0f64, 1.0f64}, V.Dr{1.0f64, 0.0f64, 0.0f64}}

type SpSp is Data:
  SpSp{ lo: F64, hi: F64 }

def sw_sp_acc(s: SpSp, +d: F64) -> SpSp:
  SpSp{lo, hi} = s
  SpSp{F64.min(lo, d), F64.max(hi, d)}

def sw_span_ces(hs: List<&2, Ty.HCoedge>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>,
    +pl: M.Pl, +mc: V.Point, +gn: V.Dir, +acc: SpSp) -> SpSp:
  match hs:
    case []: acc
    case +h <> +t:
      +ed = B.tb_get(Ty.Edge, te, U32.from_nat(Ty.he_idx(Ty.ce_edge(B.tb_get(Ty.Coedge, tc, U32.from_nat(Ty.hc_idx(h)))))))
      +da = KS.dot(KS.psub(TS.pl_pt(M.vpt(tv, Ty.ed_v0(ed), M.pl_id()), pl), mc), gn)
      +db = KS.dot(KS.psub(TS.pl_pt(M.vpt(tv, Ty.ed_v1(ed), M.pl_id()), pl), mc), gn)
      sw_span_ces(t, tc, te, tv, pl, mc, gn, sw_sp_acc(sw_sp_acc(acc, da), db))

def sw_span_lps(ls: List<&2, Ty.HLoop>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>,
    +tv: B.Tb<&2, Ty.Vertex>, +pl: M.Pl, +mc: V.Point, +gn: V.Dir, +acc: SpSp) -> SpSp:
  match ls:
    case []: acc
    case +l <> +t:
      sw_span_lps(t, tl, tc, te, tv, pl, mc, gn,
        sw_span_ces(Ty.lp_ces(B.tb_get(Ty.Loop, tl, U32.from_nat(Ty.hlp_idx(l)))), tc, te, tv, pl, mc, gn, acc))

def sw_dneg(+d: V.Dir) -> V.Dir:
  V.Dr{F64.neg(V.dr_x(d)), F64.neg(V.dr_y(d)), F64.neg(V.dr_z(d))}

def sw_sp_anti_rf(cut: Bool, +hi: F64, +nlo: F64, +gn: V.Dir, +dflt_rf: V.Dir) -> V.Dir:
  match cut:
    case False{}: dflt_rf
    case True{}: Bool.pick(V.Dir, F64.is_lt(nlo, hi), sw_dneg(gn), gn)

def sw_sp_anti_sp(sp: SpSp, +ax: V.Dir, +gn: V.Dir, +dflt_rf: V.Dir, +r: F64) -> SpFr:
  SpSp{+lo, +hi} = sp
  +nlo = F64.neg(lo)
  SpFr{ax, sw_sp_anti_rf(F64.is_lt(F64.mul(1.0e-4f64, r), F64.max(hi, nlo)), hi, nlo, gn, dflt_rf)}

def sw_sp_anti(+ax: V.Dir, +gn: V.Dir, +dflt_rf: V.Dir, +ls: List<&2, Ty.HLoop>, +tl: B.Tb<&2, Ty.Loop>,
    +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>, +pl: M.Pl, +mc: V.Point, +r: F64) -> SpFr:
  sw_sp_anti_sp(sw_span_lps(ls, tl, tc, te, tv, pl, mc, gn, SpSp{0.0f64, 0.0f64}), ax, gn, dflt_rf, r)

def sw_sp_rot(+gn: V.Dir, +ps: List<&2, V.Dir>, +ls: List<&2, Ty.HLoop>, +tl: B.Tb<&2, Ty.Loop>,
    +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>, +pl: M.Pl, +mc: V.Point, +r: F64) -> SpFr:
  +ax = sw_pick_ax_zz(ps, False{}, sw_hd_d(ps), ps)
  sw_sp_anti(ax, gn, KS.dunit(KS.cross(gn, ax)), ls, tl, tc, te, tv, pl, mc, r)

def sw_sp_gc_d(ok: Bool, +gn: V.Dir, +ps: List<&2, V.Dir>, +ls: List<&2, Ty.HLoop>, +tl: B.Tb<&2, Ty.Loop>,
    +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>, +pl: M.Pl, +mc: V.Point, +r: F64) -> SpFr:
  match ok:
    case True{}: sw_sp_anti(V.Dr{0.0f64, 0.0f64, 1.0f64}, gn, V.Dr{1.0f64, 0.0f64, 0.0f64}, ls, tl, tc, te, tv, pl, mc, r)
    case False{}: sw_sp_rot(gn, ps, ls, tl, tc, te, tv, pl, mc, r)

def sw_sp_gc_z(hz: Bool, +gn: V.Dir, +ps: List<&2, V.Dir>, +ls: List<&2, Ty.HLoop>, +tl: B.Tb<&2, Ty.Loop>,
    +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>, +pl: M.Pl, +mc: V.Point, +r: F64) -> SpFr:
  match hz:
    case True{}: sw_sp_anti(V.Dr{0.0f64, 0.0f64, 1.0f64}, gn, V.Dr{1.0f64, 0.0f64, 0.0f64}, ls, tl, tc, te, tv, pl, mc, r)
    case False{}:
      +z = {V.Dr{0.0f64, 0.0f64, 1.0f64} : V.Dir}
      +inf = F64.div(1.0f64, 0.0f64)
      +d0 = F64.min(sw_lps_d(ls, tl, tc, te, tv, pl, KS.padd(mc, r, z), inf),
        sw_lps_d(ls, tl, tc, te, tv, pl, KS.padd(mc, F64.neg(r), z), inf))
      sw_sp_gc_d(F64.is_le(F64.mul(1.0e-4f64, r), d0), gn, ps, ls, tl, tc, te, tv, pl, mc, r)

def sw_sp_gc_y(cy: Bool, +gn: V.Dir, +ps: List<&2, V.Dir>, +ls: List<&2, Ty.HLoop>, +tl: B.Tb<&2, Ty.Loop>,
    +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>, +pl: M.Pl, +mc: V.Point, +r: F64) -> SpFr:
  match cy:
    case True{}: sw_sp_gc_z(sw_has_z_zz(ps, False{}), gn, ps, ls, tl, tc, te, tv, pl, mc, r)
    case False{}: sw_sp_rot(gn, ps, ls, tl, tc, te, tv, pl, mc, r)

def sw_sp_cap_v(ok: Bool, +vu: V.Dir, +ls: List<&2, Ty.HLoop>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>,
    +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>, +pl: M.Pl, +mc: V.Point, +r: F64, +d0: F64) -> SpFr:
  match ok:
    case True{}:
      +ax = BL.perp_of(V.dr_x(vu), V.dr_y(vu), V.dr_z(vu))
      SpFr{ax, BL.perp_of(V.dr_x(ax), V.dr_y(ax), V.dr_z(ax))}
    case False{}:
      +z = {V.Dr{0.0f64, 0.0f64, 1.0f64} : V.Dir}
      +ax = sw_best_sp(sw_sph_axes(), ls, tl, tc, te, tv, pl, mc, r, z, d0)
      SpFr{ax, BL.perp_of(V.dr_x(ax), V.dr_y(ax), V.dr_z(ax))}

def sw_sp_cap_c(ok: Bool, +vl: F64, +vs: V.Dir, +ls: List<&2, Ty.HLoop>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>,
    +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>, +pl: M.Pl, +mc: V.Point, +r: F64, +d0: F64) -> SpFr:
  match ok:
    case True{}: sw_sp_canon()
    case False{}: sw_sp_cap_v(F64.is_lt(F64.mul(1.0e-6f64, r), vl), KS.dunit(vs), ls, tl, tc, te, tv, pl, mc, r, d0)

def sw_sp_frame(has: Bool, +gn: V.Dir, +ps: List<&2, V.Dir>, +vs: V.Dir, +ls: List<&2, Ty.HLoop>, +tl: B.Tb<&2, Ty.Loop>,
    +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>, +pl: M.Pl, +mc: V.Point, +r: F64) -> SpFr:
  match has:
    case True{}: sw_sp_gc_y(F64.is_lt(0.999999999f64, F64.abs(V.dr_y(gn))), gn, ps, ls, tl, tc, te, tv, pl, mc, r)
    case False{}:
      +z = {V.Dr{0.0f64, 0.0f64, 1.0f64} : V.Dir}
      +inf = F64.div(1.0f64, 0.0f64)
      +d0 = F64.min(sw_lps_d(ls, tl, tc, te, tv, pl, KS.padd(mc, r, z), inf),
        sw_lps_d(ls, tl, tc, te, tv, pl, KS.padd(mc, F64.neg(r), z), inf))
      +vl = KS.dlen(vs)
      +z_ok = Bool.and(F64.is_le(F64.mul(0.05f64, r), d0),
        Bool.or(F64.is_le(vl, F64.mul(1.0e-6f64, r)), F64.is_lt(F64.abs(V.dr_z(KS.dunit(vs))), 0.7f64)))
      sw_sp_cap_c(z_ok, vl, vs, ls, tl, tc, te, tv, pl, mc, r, d0)

def sw_sp_fr_of(gc: SpGc, +ls: List<&2, Ty.HLoop>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>,
    +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>, +pl: M.Pl, +mc: V.Point, +r: F64) -> SpFr:
  SpGc{has, gn, ps, vs} = gc
  sw_sp_frame(has, gn, ps, vs, ls, tl, tc, te, tv, pl, mc, r)

def sw_surf_sp_fr(fr: SpFr, +mc: V.Point, +r: F64, +ctr: Nat) -> ER2:
  SpFr{ax, rf} = fr
  +e = sw_axis2(mc, ax, rf, ctr)
  +fn = sw_f(r)
  sw_surf_sp_t(Bool.and(BL.es_ok_of(e), BL.ns_ok(fn)), e, fn, ctr)

type Ga is Data:
  Ga{ ok: Bool, n: V.Dir, a: V.Dir, b: V.Dir }

def ga_rq(+w: G.RQBez, +pl: M.Pl, +mc: V.Point, +r: F64) -> Ga:
  G.Rq{+p0, +p1, +p2, w0, w1, w2} = w
  +q0 = TS.pl_pt(p0, pl)
  +q1 = TS.pl_pt(p1, pl)
  +q2 = TS.pl_pt(p2, pl)
  +a = KS.psub(q0, mc)
  +cr = KS.cross(KS.psub(q1, q0), KS.psub(q2, q1))
  +n = KS.dunit(cr)
  Ga{Bool.and(F64.is_lt(F64.mul(1.0e-12f64, F64.mul(r, r)), KS.dlen(cr)), F64.is_lt(F64.abs(KS.dot(a, n)), F64.mul(1.0e-9f64, r))),
    n, KS.dunit(a), KS.dunit(KS.psub(q2, mc))}

def ga_no() -> Ga:
  Ga{False{}, V.Dr{0.0f64, 0.0f64, 1.0f64}, V.Dr{0.0f64, 0.0f64, 1.0f64}, V.Dr{0.0f64, 0.0f64, 1.0f64}}

def ga_ek(k: Ty.EdgeKind, +pl: M.Pl, +mc: V.Point, +r: F64) -> Ga:
  match k:
    case Ty.EK_curve{G.GV_rq{+w}, d}: ga_rq(w, pl, mc, r)
    case _: ga_no()

def ga_ces(hs: List<&2, Ty.HCoedge>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +pl: M.Pl, +mc: V.Point, +r: F64) -> List<&2, Ga>:
  match hs:
    case []: []
    case +h <> +t:
      ga_ek(Ty.ed_kind(B.tb_get(Ty.Edge, te, U32.from_nat(Ty.he_idx(Ty.ce_edge(B.tb_get(Ty.Coedge, tc, U32.from_nat(Ty.hc_idx(h)))))))), pl, mc, r)
        <> ga_ces(t, tc, te, pl, mc, r)

def ga_lps(ls: List<&2, Ty.HLoop>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +pl: M.Pl, +mc: V.Point, +r: F64) -> List<&2, Ga>:
  match ls:
    case []: []
    case +l <> +t:
      List.append(&2, Ga, ga_ces(Ty.lp_ces(B.tb_get(Ty.Loop, tl, U32.from_nat(Ty.hlp_idx(l)))), tc, te, pl, mc, r), ga_lps(t, tl, tc, te, pl, mc, r))

def ga_fit(gs: List<&2, Ga>, ok: Bool, +u: V.Dir) -> Bool:
  match gs:
    case []: ok
    case Ga{+o, +n, a, b} <> +t:
      match ok:
        case False{}: False{}
        case True{}:
          +c = F64.abs(KS.dot(n, u))
          ga_fit(t, Bool.and(o, Bool.or(F64.is_lt(c, 1.0e-9f64), F64.is_lt(0.999999999999f64, c))), u)

def ga_mid(gs: List<&2, Ga>, +acc: V.Dir) -> V.Dir:
  match gs:
    case []: acc
    case Ga{o, n, +a, +b} <> +t: ga_mid(t, sw_dadd3(acc, sw_dadd3(a, b)))

def ga_fr(+u: V.Dir, +m: V.Dir) -> SpFr:
  +k = F64.neg(KS.dot(m, u))
  SpFr{u, sw_dneg(KS.dunit(sw_dadd3(m, KS.dscale(k, u))))}

def ga_ends(gs: List<&2, Ga>) -> List<&2, V.Dir>:
  match gs:
    case []: []
    case Ga{o, n, +a, +b} <> +t: a <> b <> ga_ends(t)

def ga_pick(ds: List<&2, V.Dir>, done: Bool, +fr: SpFr, +all: List<&2, Ga>, +m: V.Dir) -> SpFr:
  match ds:
    case []: fr
    case +a <> +t:
      match done:
        case True{}: fr
        case False{}:
          +hit = ga_fit(all, True{}, a)
          ga_pick(t, hit, Bool.pick(SpFr, hit, ga_fr(a, m), fr), all, m)

def sf_ax(f: SpFr) -> V.Dir:
  SpFr{+ax, rf} = f
  ax

def ga_tri(+gs: List<&2, Ga>, +fr: SpFr) -> SpFr:
  ga_pick(ga_ends(gs), Bool.or(Bool.not(Nat.is_eq(List.length(&2, Ga, gs), 3n)), ga_fit(gs, True{}, sf_ax(fr))), fr, gs, ga_mid(gs, V.Dr{0.0f64, 0.0f64, 0.0f64}))

def sw_surf_sp(+w: G.Sphere, +f: Ty.Face, +br: Ty.Brep, +pl: M.Pl, +ctr: Nat) -> ER2:
  G.Sp{+c, +r} = w
  +mc = TS.pl_pt(c, pl)
  +ls = Ty.fa_loops(f)
  +tl = M.tl_of(br)
  +tc = M.tc_of(br)
  +te = M.te_of(br)
  +tv = M.tv_of(br)
  +gc = sw_gc_lps(ls, tl, tc, te, tv, pl, mc, r,
    SpGc{False{}, V.Dr{0.0f64, 1.0f64, 0.0f64}, [], V.Dr{0.0f64, 0.0f64, 0.0f64}})
  sw_surf_sp_fr(ga_tri(ga_lps(ls, tl, tc, te, pl, mc, r), sw_sp_fr_of(gc, ls, tl, tc, te, tv, pl, mc, r)), mc, r, ctr)

def sw_surf_cy_t(+w: Bool, +e: BL.ES, +f: BL.NS, +ctr: Nat) -> ER2:
  match w:
    case False{}: er2_fail(sw_why_pick(BL.es_ok_of(e), sw_ns(e), f), Nat.add(ctr, 5n))
    case True{}:
      er2_ok(BL.es_s(e) ++ sw_ent(Nat.add(ctr, 4n), "CYLINDRICAL_SURFACE(''," ++ sw_ref(Nat.add(ctr,
        3n)) ++ "," ++ BL.ns_s(f) ++ ")"),
        Nat.add(ctr, 5n), [Nat.add(ctr, 4n)])

def sw_ax_al(+d: V.Dir) -> Bool:
  +nz = U64.add(Bool.pick(U64, F64.is_eq(V.dr_x(d), 0.0f64), 0u64, 1u64),
    U64.add(Bool.pick(U64, F64.is_eq(V.dr_y(d), 0.0f64), 0u64, 1u64),
      Bool.pick(U64, F64.is_eq(V.dr_z(d), 0.0f64), 0u64, 1u64)))
  U64.is_eq(nz, 1u64)

def sw_cy_ref_ces(cs: List<&2, Ty.HCoedge>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>,
    +pl: M.Pl, +mo: V.Point, +ma: V.Dir, +dflt: V.Dir) -> V.Dir:
  match cs:
    case []: dflt
    case +h <> ht:
      +ed = B.tb_get(Ty.Edge, te, U32.from_nat(Ty.he_idx(Ty.ce_edge(B.tb_get(Ty.Coedge, tc, U32.from_nat(Ty.hc_idx(h)))))))
      +vp = TS.pl_pt(M.vpt(tv, Ty.ed_v0(ed), M.pl_id()), pl)
      +d = KS.psub(vp, mo)
      +dp = KS.dadd(d, F64.neg(KS.dot(d, ma)), ma)
      Bool.pick(V.Dir, F64.is_lt(1.0e-9f64, KS.dlen(dp)), KS.dunit(dp), dflt)

def sw_cy_ref_go(ls: List<&2, Ty.HLoop>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>,
    +pl: M.Pl, +mo: V.Point, +ma: V.Dir, +dflt: V.Dir) -> V.Dir:
  match ls:
    case []: dflt
    case +l <> lt:
      sw_cy_ref_ces(Ty.lp_ces(B.tb_get(Ty.Loop, tl, U32.from_nat(Ty.hlp_idx(l)))), tc, te, tv, pl, mo, ma, dflt)

def sw_cy_ref(al: Bool, +f: Ty.Face, +br: Ty.Brep, +pl: M.Pl, +mo: V.Point, +ma: V.Dir, +dflt: V.Dir) -> V.Dir:
  match al:
    case True{}: dflt
    case False{}: sw_cy_ref_go(Ty.fa_loops(f), M.tl_of(br), M.tc_of(br), M.te_of(br), M.tv_of(br), pl, mo, ma, dflt)

def sw_surf_cy(+w: G.Cyl, +f: Ty.Face, +br: Ty.Brep, +pl: M.Pl, +ctr: Nat) -> ER2:
  G.Cy{+o, +a, +r} = w
  +mo = TS.pl_pt(o, pl)
  +ma = sw_norm(sw_dmap(a, pl))
  +dflt = BL.perp_of(V.dr_x(ma), V.dr_y(ma), V.dr_z(ma))
  +rf = sw_cy_ref(sw_ax_al(ma), f, br, pl, mo, ma, dflt)
  +e = sw_axis2(mo, ma, rf, ctr)
  +fn = sw_f(r)
  sw_surf_cy_t(Bool.and(BL.es_ok_of(e), BL.ns_ok(fn)), e, fn, ctr)

def sw_surf_co_t(+w: Bool, +e: BL.ES, +f: BL.NS, +g: BL.NS, +ctr: Nat) -> ER2:
  match w:
    case False{}: er2_fail(sw_why_pick3(BL.es_ok_of(e), BL.ns_ok(f), sw_ns(e), f, g),
      Nat.add(ctr, 5n))
    case True{}:
      er2_ok(BL.es_s(e) ++ sw_ent(Nat.add(ctr, 4n), "CONICAL_SURFACE(''," ++ sw_ref(Nat.add(ctr,
        3n)) ++ "," ++ BL.ns_s(f) ++ "," ++ BL.ns_s(g) ++ ")"),
        Nat.add(ctr, 5n), [Nat.add(ctr, 4n)])

def sw_surf_co(+w: G.Cone, +pl: M.Pl, +ctr: Nat) -> ER2:
  G.Co{+o, +a, +k} = w
  +ma = sw_norm(sw_dmap(a, pl))
  +e = sw_axis2(TS.pl_pt(o, pl), ma, BL.perp_of(V.dr_x(ma), V.dr_y(ma), V.dr_z(ma)), ctr)
  +f = sw_f(0.0f64)
  +g = sw_f(KS.fatan2(k, 1.0f64))
  sw_surf_co_t(Bool.and(BL.es_ok_of(e), Bool.and(BL.ns_ok(f), BL.ns_ok(g))), e, f, g, ctr)

def sw_surf_to_t(+w: Bool, +e: BL.ES, +f: BL.NS, +g: BL.NS, +ctr: Nat) -> ER2:
  match w:
    case False{}: er2_fail(sw_why_pick3(BL.es_ok_of(e), BL.ns_ok(f), sw_ns(e), f, g),
      Nat.add(ctr, 5n))
    case True{}:
      er2_ok(BL.es_s(e) ++ sw_ent(Nat.add(ctr, 4n), "TOROIDAL_SURFACE(''," ++ sw_ref(Nat.add(ctr,
        3n)) ++ "," ++ BL.ns_s(f) ++ "," ++ BL.ns_s(g) ++ ")"),
        Nat.add(ctr, 5n), [Nat.add(ctr, 4n)])

def sw_spin_t(+w: Bool, +e: BL.ES, +f: BL.NS, +lo: BL.NS, +hi: BL.NS, +p: BL.ES, +d: BL.ES, +ctr: Nat) -> ER2:
  match w:
    case False{}: er2_fail(sw_why_pick3(BL.es_ok_of(e), BL.ns_ok(f), sw_ns(e), f, f), Nat.add(ctr, 10n))
    case True{}:
      er2_ok(BL.es_s(e) ++ sw_ent(Nat.add(ctr, 4n), "CIRCLE(''," ++ sw_ref(Nat.add(ctr, 3n)) ++ "," ++ BL.ns_s(f) ++ ")") ++
        sw_ent(Nat.add(ctr, 5n), "CARTESIAN_POINT(''," ++ BL.es_s(p) ++ ")") ++
        sw_ent(Nat.add(ctr, 6n), "DIRECTION(''," ++ BL.es_s(d) ++ ")") ++
        sw_ent(Nat.add(ctr, 7n), "AXIS1_PLACEMENT(''," ++ sw_ref(Nat.add(ctr, 5n)) ++ "," ++ sw_ref(Nat.add(ctr, 6n)) ++ ")") ++
        sw_ent(Nat.add(ctr, 8n), "TRIMMED_CURVE(''," ++ sw_ref(Nat.add(ctr, 4n)) ++ ",(PARAMETER_VALUE(" ++ BL.ns_s(lo) ++ ")),(PARAMETER_VALUE(" ++ BL.ns_s(hi) ++ ")),.T.,.PARAMETER.)") ++
        sw_ent(Nat.add(ctr, 9n), "SURFACE_OF_REVOLUTION(''," ++ sw_ref(Nat.add(ctr, 8n)) ++ "," ++ sw_ref(Nat.add(ctr, 7n)) ++ ")"),
        Nat.add(ctr, 10n), [Nat.add(ctr, 9n)])

def sw_spin(+o: V.Point, +a: V.Dir, +R: F64, +r: F64, +ctr: Nat) -> ER2:
  +e = BL.perp_of(V.dr_x(a), V.dr_y(a), V.dr_z(a))
  +x = sw_axis2(KS.padd(o, R, e), KS.cross(e, a), e, ctr)
  +f = sw_f(r)
  +w = KS.fatan2(F64.sqrt(F64.max(0.0f64, F64.mul(F64.sub(r, R), F64.add(r, R)))), F64.neg(R))
  +lo = sw_f(F64.neg(w))
  +hi = sw_f(w)
  +p = sw_pt(o)
  +d = sw_dir(a)
  sw_spin_t(Bool.and(Bool.and(Bool.and(BL.es_ok_of(x), BL.ns_ok(f)), Bool.and(BL.ns_ok(lo), BL.ns_ok(hi))), Bool.and(BL.es_ok_of(p), BL.es_ok_of(d))), x, f, lo, hi, p, d, ctr)

def sw_surf_to_k(past: Bool, +o: V.Point, +ma: V.Dir, +R: F64, +r: F64, +ctr: Nat) -> ER2:
  match past:
    case True{}: sw_spin(o, ma, R, r, ctr)
    case False{}:
      +e = sw_axis2(o, ma, BL.perp_of(V.dr_x(ma), V.dr_y(ma), V.dr_z(ma)), ctr)
      +f = sw_f(R)
      +g = sw_f(r)
      sw_surf_to_t(Bool.and(BL.es_ok_of(e), Bool.and(BL.ns_ok(f), BL.ns_ok(g))), e, f, g, ctr)

def sw_surf_to(+w: G.Torus, +pl: M.Pl, +ctr: Nat) -> ER2:
  G.To{+o, +a, +R, +r} = w
  sw_surf_to_k(F64.is_lt(R, r), TS.pl_pt(o, pl), sw_norm(sw_dmap(a, pl)), R, r, ctr)

def sw_bp_ok(+e00: BL.ES, +e01: BL.ES, +e02: BL.ES, +e03: BL.ES, +e10: BL.ES, +e11: BL.ES,
    +e12: BL.ES, +e13: BL.ES, +e20: BL.ES, +e21: BL.ES, +e22: BL.ES, +e23: BL.ES, +e30: BL.ES,
    +e31: BL.ES, +e32: BL.ES, +e33: BL.ES) -> Bool:
  Bool.and(BL.es_ok_of(e00), Bool.and(BL.es_ok_of(e01), Bool.and(BL.es_ok_of(e02),
    Bool.and(BL.es_ok_of(e03), Bool.and(BL.es_ok_of(e10), Bool.and(BL.es_ok_of(e11),
      Bool.and(BL.es_ok_of(e12), Bool.and(BL.es_ok_of(e13), Bool.and(BL.es_ok_of(e20),
        Bool.and(BL.es_ok_of(e21), Bool.and(BL.es_ok_of(e22), Bool.and(BL.es_ok_of(e23),
          Bool.and(BL.es_ok_of(e30), Bool.and(BL.es_ok_of(e31), Bool.and(BL.es_ok_of(e32),
            BL.es_ok_of(e33))))))))))))))))

def sw_bp_row(+e0: BL.ES, +e1: BL.ES, +e2: BL.ES, +e3: BL.ES, +ctr: Nat) -> String:
  sw_ent(ctr, "CARTESIAN_POINT(''," ++ BL.es_s(e0) ++ ")") ++
    sw_ent(Nat.add(ctr, 1n), "CARTESIAN_POINT(''," ++ BL.es_s(e1) ++ ")") ++
    sw_ent(Nat.add(ctr, 2n), "CARTESIAN_POINT(''," ++ BL.es_s(e2) ++ ")") ++
    sw_ent(Nat.add(ctr, 3n), "CARTESIAN_POINT(''," ++ BL.es_s(e3) ++ ")")

def sw_bp_why3_pick(+w: Bool, +e: BL.ES, +rest: String) -> String:
  match w:
    case False{}: BL.es_why(e)
    case True{}: rest

def sw_bp_why3(es: List<&2, BL.ES>) -> String:
  match es:
    case []: "step-float-not-exact"
    case +e <> t: sw_bp_why3_pick(BL.es_ok_of(e), e, sw_bp_why3(t))

def sw_bp_why_t2(+w: Bool, +e01: BL.ES, +e02: BL.ES, +e03: BL.ES, +e10: BL.ES, +e11: BL.ES,
    +e12: BL.ES, +e13: BL.ES, +e20: BL.ES, +e21: BL.ES, +e22: BL.ES, +e23: BL.ES, +e30: BL.ES,
    +e31: BL.ES, +e32: BL.ES, +e33: BL.ES) -> String:
  match w:
    case False{}: BL.es_why(e01)
    case True{}: sw_bp_why3([e02, e03, e10, e11, e12, e13, e20, e21, e22, e23, e30, e31, e32, e33])

def sw_bp_why2(+e01: BL.ES, +e02: BL.ES, +e03: BL.ES, +e10: BL.ES, +e11: BL.ES, +e12: BL.ES,
    +e13: BL.ES, +e20: BL.ES, +e21: BL.ES, +e22: BL.ES, +e23: BL.ES, +e30: BL.ES, +e31: BL.ES,
    +e32: BL.ES, +e33: BL.ES) -> String:
  sw_bp_why_t2(BL.es_ok_of(e01), e01, e02, e03, e10, e11, e12, e13, e20, e21, e22, e23, e30, e31, e32,
    e33)

def sw_bp_why_t(+w: Bool, +e00: BL.ES, +e01: BL.ES, +e02: BL.ES, +e03: BL.ES, +e10: BL.ES, +e11: BL.ES,
    +e12: BL.ES, +e13: BL.ES, +e20: BL.ES, +e21: BL.ES, +e22: BL.ES, +e23: BL.ES, +e30: BL.ES,
    +e31: BL.ES, +e32: BL.ES, +e33: BL.ES) -> String:
  match w:
    case False{}: BL.es_why(e00)
    case True{}: sw_bp_why2(e01, e02, e03, e10, e11, e12, e13, e20, e21, e22, e23, e30, e31, e32, e33)

def sw_bp_why(+e00: BL.ES, +e01: BL.ES, +e02: BL.ES, +e03: BL.ES, +e10: BL.ES, +e11: BL.ES,
    +e12: BL.ES, +e13: BL.ES, +e20: BL.ES, +e21: BL.ES, +e22: BL.ES, +e23: BL.ES, +e30: BL.ES,
    +e31: BL.ES, +e32: BL.ES, +e33: BL.ES) -> String:
  sw_bp_why_t(BL.es_ok_of(e00), e00, e01, e02, e03, e10, e11, e12, e13, e20, e21, e22, e23, e30, e31,
    e32, e33)

def sw_bp_pts_t(+w: Bool, +e00: BL.ES, +e01: BL.ES, +e02: BL.ES, +e03: BL.ES, +e10: BL.ES, +e11: BL.ES,
    +e12: BL.ES, +e13: BL.ES, +e20: BL.ES, +e21: BL.ES, +e22: BL.ES, +e23: BL.ES, +e30: BL.ES,
    +e31: BL.ES, +e32: BL.ES, +e33: BL.ES, +ctr: Nat) -> ER2:
  match w:
    case False{}: er2_fail(sw_bp_why(e00, e01, e02, e03, e10, e11, e12, e13, e20, e21, e22, e23, e30,
      e31, e32, e33), Nat.add(ctr, 17n))
    case True{}:
      er2_ok(sw_bp_row(e00, e01, e02, e03, ctr) ++ sw_bp_row(e10, e11, e12, e13, Nat.add(ctr, 4n)) ++
        sw_bp_row(e20, e21, e22, e23, Nat.add(ctr, 8n)) ++
        sw_bp_row(e30, e31, e32, e33, Nat.add(ctr, 12n)) ++
        sw_ent(Nat.add(ctr, 16n), "B_SPLINE_SURFACE_WITH_KNOTS('',3,3,((" ++ sw_ref(ctr) ++ "," ++
          sw_ref(Nat.add(ctr, 1n)) ++ "," ++ sw_ref(Nat.add(ctr, 2n)) ++ "," ++
          sw_ref(Nat.add(ctr, 3n)) ++ "),(" ++ sw_ref(Nat.add(ctr, 4n)) ++ "," ++
          sw_ref(Nat.add(ctr, 5n)) ++ "," ++ sw_ref(Nat.add(ctr, 6n)) ++ "," ++
          sw_ref(Nat.add(ctr, 7n)) ++ "),(" ++ sw_ref(Nat.add(ctr, 8n)) ++ "," ++
          sw_ref(Nat.add(ctr, 9n)) ++ "," ++ sw_ref(Nat.add(ctr, 10n)) ++ "," ++
          sw_ref(Nat.add(ctr, 11n)) ++ "),(" ++ sw_ref(Nat.add(ctr, 12n)) ++ "," ++
          sw_ref(Nat.add(ctr, 13n)) ++ "," ++ sw_ref(Nat.add(ctr, 14n)) ++ "," ++
          sw_ref(Nat.add(ctr, 15n)) ++ ")),.UNSPECIFIED.,.F.,.F.,.F.,(4,4),(4,4),(0.,1.)," ++
          "(0.,1.),.PIECEWISE_BEZIER_KNOTS.)"),
        Nat.add(ctr, 17n), [Nat.add(ctr, 16n)])

def sw_bp_pts(+w: G.BezP, +pl: M.Pl, +ctr: Nat) -> ER2:
  G.Bp{+p00, +p01, +p02, +p03, +p10, +p11, +p12, +p13, +p20, +p21, +p22, +p23, +p30, +p31, +p32,
    +p33} = w
  +e00 = sw_pt(TS.pl_pt(p00, pl))
  +e01 = sw_pt(TS.pl_pt(p01, pl))
  +e02 = sw_pt(TS.pl_pt(p02, pl))
  +e03 = sw_pt(TS.pl_pt(p03, pl))
  +e10 = sw_pt(TS.pl_pt(p10, pl))
  +e11 = sw_pt(TS.pl_pt(p11, pl))
  +e12 = sw_pt(TS.pl_pt(p12, pl))
  +e13 = sw_pt(TS.pl_pt(p13, pl))
  +e20 = sw_pt(TS.pl_pt(p20, pl))
  +e21 = sw_pt(TS.pl_pt(p21, pl))
  +e22 = sw_pt(TS.pl_pt(p22, pl))
  +e23 = sw_pt(TS.pl_pt(p23, pl))
  +e30 = sw_pt(TS.pl_pt(p30, pl))
  +e31 = sw_pt(TS.pl_pt(p31, pl))
  +e32 = sw_pt(TS.pl_pt(p32, pl))
  +e33 = sw_pt(TS.pl_pt(p33, pl))
  sw_bp_pts_t(sw_bp_ok(e00, e01, e02, e03, e10, e11, e12, e13, e20, e21, e22, e23, e30, e31, e32, e33),
    e00, e01, e02, e03, e10, e11, e12, e13, e20, e21, e22, e23, e30, e31, e32, e33, ctr)

def sw_bp_t(flat: Bool, +s: KS.SF, +w: G.BezP, +pl: M.Pl, +ctr: Nat) -> ER2:
  match flat:
    case True{}:
      +a = KS.sf_a(s)
      +u = KS.sf_e1(s)
      sw_surf_pl(G.Pl{KS.sf_o(s), u, BL.cross3(V.dr_x(a), V.dr_y(a), V.dr_z(a), V.dr_x(u), V.dr_y(u), V.dr_z(u))}, pl, ctr)
    case False{}: sw_bp_pts(w, pl, ctr)

def sw_bp(+w: G.BezP, +pl: M.Pl, +ctr: Nat) -> ER2:
  +s = KS.sf_of(G.GV_bp{w})
  sw_bp_t(U64.is_eq(KS.sf_kind(s), KS.k_plane()), s, w, pl, ctr)

def sw_surf_kind(+g: G.GVal, +f: Ty.Face, +br: Ty.Brep, +pl: M.Pl, +ctr: Nat) -> ER2:
  match g:
    case G.GV_pl{w}: sw_surf_pl(w, pl, ctr)
    case G.GV_sp{w}: sw_surf_sp(w, f, br, pl, ctr)
    case G.GV_cy{w}: sw_surf_cy(w, f, br, pl, ctr)
    case G.GV_to{w}: sw_surf_to(w, pl, ctr)
    case G.GV_co{w}: sw_surf_co(w, pl, ctr)
    case G.GV_bp{w}: sw_bp(w, pl, ctr)
    case _: er2_fail("step-surface-not-in-profile " ++ BL.gv_nm(g), ctr)

def zip2(xs: List<&2, V.Point>, ys: List<&2, V.Point>) -> List<&2, V.Point>:
  match xs:
    case []: []
    case +x <> t:
      match ys:
        case []: []
        case +y <> u: x <> y <> zip2(t, u)

def sw_bss(+ps: List<&2, V.Point>, +n: Nat, +lo: F64, +h: F64, +pl: M.Pl, +ctr: Nat) -> ER2:
  +np = Nat.add(Nat.mul(3n, n), 1n)
  +sid = Nat.add(ctr, Nat.mul(2n, np))
  Bool.pick(ER2, Bool.and(hp_ok(ps, pl), hk_ok(Nat.add(n, 1n), lo, h, 0n)),
    er2_ok(hp_s(ps, pl, ctr) ++ sw_ent(sid, "B_SPLINE_SURFACE_WITH_KNOTS('',3,1,(" ++ hr2_s(np, ctr) ++ "),.UNSPECIFIED.,.F.,.F.,.F.,(" ++ hk_mults(n) ++ "),(2,2),(" ++
      hk_s(Nat.add(n, 1n), lo, h, 0n) ++ "),(0.,1.),.UNSPECIFIED.)"), Nat.add(sid, 1n), [sid]),
    er2_fail("step-float-not-exact helicoid-control-point", Nat.add(sid, 1n)))

def sw_hx(+w: G.Helicoid, +th: V.Vec2, +pl: M.Pl, +ctr: Nat) -> ER2:
  G.Hx{+o, +u, +v, +a, +c, +r0, +z0, +dr, +dz} = w
  +lo = V.v2_x(th)
  +hi = V.v2_y(th)
  +n = hm_n(F64.max(F64.abs(r0), F64.abs(F64.add(r0, dr))), F64.sub(hi, lo))
  +h = F64.div(F64.sub(hi, lo), nfl(n))
  Bool.pick(ER2, F64.is_lt(lo, hi),
    sw_bss(zip2(hm_pts(G.Sh{o, u, v, a, r0, 0.0f64, z0, c}, n, lo, h), hm_pts(G.Sh{o, u, v, a, F64.add(r0, dr), 0.0f64, F64.add(z0, dz), c}, n, lo, h)), n, lo, h, pl, ctr),
    er2_fail("step-helicoid-domain-empty", ctr))

def th_of(+w: G.Helicoid, +p: V.Point) -> F64:
  F64.div(F64.sub(F64.sub(TS.hx_lz(w, p), TS.hx_z0(w)), F64.mul(TS.hx_dz(w), TS.hx_sig(w, p))), TS.hx_c(w))

def th_add(+acc: V.Vec2, +t: F64) -> V.Vec2:
  V.V2{F64.min(V.v2_x(acc), t), F64.max(V.v2_y(acc), t)}

def ces_th(hs: List<&2, Ty.HCoedge>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>, +w: G.Helicoid, +acc: V.Vec2) -> V.Vec2:
  match hs:
    case []: acc
    case +h <> +t:
      +ed = B.tb_get(Ty.Edge, te, U32.from_nat(Ty.he_idx(Ty.ce_edge(B.tb_get(Ty.Coedge, tc, U32.from_nat(Ty.hc_idx(h)))))))
      ces_th(t, tc, te, tv, w, th_add(th_add(acc, th_of(w, M.vpt(tv, Ty.ed_v0(ed), M.pl_id()))), th_of(w, M.vpt(tv, Ty.ed_v1(ed), M.pl_id()))))

def lps_th(ls: List<&2, Ty.HLoop>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>, +w: G.Helicoid, +acc: V.Vec2) -> V.Vec2:
  match ls:
    case []: acc
    case +l <> t: lps_th(t, tl, tc, te, tv, w, ces_th(Ty.lp_ces(B.tb_get(Ty.Loop, tl, U32.from_nat(Ty.hlp_idx(l)))), tc, te, tv, w, acc))

def fa_th(+f: Ty.Face, +br: Ty.Brep, +w: G.Helicoid) -> V.Vec2:
  +r = lps_th(Ty.fa_loops(f), M.tl_of(br), M.tc_of(br), M.te_of(br), M.tv_of(br), w, V.V2{1.0e300f64, F64.neg(1.0e300f64)})
  +e = F64.mul(1.0e-9f64, F64.add(1.0f64, F64.max(F64.abs(V.v2_x(r)), F64.abs(V.v2_y(r)))))
  V.V2{F64.sub(V.v2_x(r), e), F64.add(V.v2_y(r), e)}

def sw_surf_hx(g: G.GVal, +f: Ty.Face, +br: Ty.Brep, +pl: M.Pl, +ctr: Nat) -> ER2:
  match g:
    case G.GV_hx{+w}: sw_hx(w, fa_th(f, br, w), pl, ctr)
    case _: sw_surf_kind(g, f, br, pl, ctr)

def hx_note(+b: M.Body) -> String:
  Bool.pick(String, M.has_hx(b), " | helicoid faces and helix edges written as C1 cubic B-splines, deviation <= " ++ BL.ns_s(sw_f(hm_eps())) ++
    " mm (cubic Hermite bound h^4/384 times the fourth-derivative bound)", "")

def sw_surf(+f: Ty.Face, +br: Ty.Brep, +pl: M.Pl, +ctr: Nat) -> ER2:
  sw_surf_hx(Ty.fa_surf(f), f, br, pl, ctr)

def sw_surfs_go(fs: List<&2, Ty.Face>, +br: Ty.Brep, +pl: M.Pl, +ctr: Nat, +acc: List<&2, Nat>) -> ER2:
  match fs:
    case []: ER2{True{}, "", "", ctr, List.reverse(&2, Nat, acc)}
    case f <> t:
      +r = sw_surf(f, br, pl, ctr)
      +rr = sw_surfs_go(t, br, pl, er2_n(r), List.append(&2, Nat, er2_ids(r), acc))
      er2_cat_s(r, rr)

def sw_vx(+i: Nat, +vbase: Nat, +ctr: Nat) -> ER:
  er_ok(sw_ent(ctr, "VERTEX_POINT(''," ++ sw_ref(Nat.add(vbase, i)) ++ ")"), Nat.add(ctr, 1n))

def sw_vxs_go(+k: Nat, +nv: Nat, +vbase: Nat, +ctr: Nat) -> ER:
  match k:
    case 0n: ER{True{}, "", "", ctr}
    case 1n+j:
      +r = sw_vx(Nat.sub(nv, k), vbase, ctr)
      +rr = sw_vxs_go(j, nv, vbase, er_n(r))
      er_cat(r, rr)

def sw_ecurve(+cid: Nat, +i0: Nat, +i1: Nat, +vxs: Nat, +ctr: Nat) -> ER:
  er_ok(sw_ent(ctr, "EDGE_CURVE(''," ++ sw_ref(Nat.add(vxs, i0)) ++ "," ++ sw_ref(Nat.add(vxs, i1)) ++
    "," ++ sw_ref(cid) ++ ",.T.)"), Nat.add(ctr, 1n))

def sw_ecurve_t2(+w: Bool, +cid: Nat, +i0: Nat, +i1: Nat, +vxs: Nat, +ctr: Nat) -> ER:
  match w:
    case False{}: er_fail("step-index-out-of-range", Nat.add(ctr, 1n))
    case True{}: sw_ecurve(cid, i0, i1, vxs, ctr)

def sw_ecurves_go(es: List<&2, Ty.Edge>, +ids: List<&2, Nat>, +nv: Nat, +vxs: Nat, +ctr: Nat) -> ER:
  match es:
    case []: ER{True{}, "", "", ctr}
    case +e <> t:
      match ids:
        case []: ER{False{}, "", "step-internal-id-mismatch", ctr}
        case +cid <> tids:
          +i0 = BL.hv_i(Ty.ed_v0(e))
          +i1 = BL.hv_i(Ty.ed_v1(e))
          +r = sw_ecurve_t2(Bool.and(Nat.is_lt(i0, nv), Nat.is_lt(i1, nv)), cid, i0, i1, vxs, ctr)
          +rr = sw_ecurves_go(t, tids, nv, vxs, er_n(r))
          er_cat(r, rr)

def sw_oedge_fw(+fwd: Bool, +i: Nat, +ecbase: Nat, +ctr: Nat) -> ER:
  match fwd:
    case True{}: er_ok(sw_ent(ctr, "ORIENTED_EDGE('',*,*," ++ sw_ref(Nat.add(ecbase, i)) ++ ",.T.)"),
      Nat.add(ctr, 1n))
    case False{}: er_ok(sw_ent(ctr, "ORIENTED_EDGE('',*,*," ++ sw_ref(Nat.add(ecbase, i)) ++ ",.F.)"),
      Nat.add(ctr, 1n))

def sw_oedge_t2(+w: Bool, +ce: Ty.Coedge, +i: Nat, +ecbase: Nat, +ctr: Nat) -> ER:
  match w:
    case False{}: er_fail("step-index-out-of-range", Nat.add(ctr, 1n))
    case True{}: sw_oedge_fw(Ty.ce_fwd(ce), i, ecbase, ctr)

def sw_oedge(+ce: Ty.Coedge, +ne: Nat, +ecbase: Nat, +ctr: Nat) -> ER:
  +i = BL.he_i(Ty.ce_edge(ce))
  sw_oedge_t2(Nat.is_lt(i, ne), ce, i, ecbase, ctr)

def sw_oedges_go(es: List<&2, Ty.Coedge>, +ne: Nat, +ecbase: Nat, +ctr: Nat) -> ER:
  match es:
    case []: ER{True{}, "", "", ctr}
    case e <> t:
      +r = sw_oedge(e, ne, ecbase, ctr)
      +rr = sw_oedges_go(t, ne, ecbase, er_n(r))
      er_cat(r, rr)

def sw_bok_go_zz(hs: List<&2, Ty.HCoedge>, zz: Bool, +nce: Nat) -> Bool:
  match hs:
    case []: zz
    case h <> t:
      match zz:
        case False{}: False{}
        case True{}: sw_bok_go_zz(t, Nat.is_lt(BL.hc_i(h), nce), nce)

def sw_bok_go(hs: List<&2, Ty.HCoedge>, +nce: Nat) -> Bool:
  sw_bok_go_zz(hs, True{}, nce)

def sw_bref_go(hs: List<&2, Ty.HCoedge>, +oebase: Nat, +acc: List<&2, String>) -> BL.ES:
  match hs:
    case []: BL.es_ok("(" ++ BL.jn(List.reverse(&2, String, acc), ",") ++ ")")
    case h <> t: sw_bref_go(t, oebase, sw_ref(Nat.add(oebase, BL.hc_i(h))) <> acc)

def sw_bref_t(+w: Bool, hs: List<&2, Ty.HCoedge>, +oebase: Nat, +acc: List<&2, String>) -> BL.ES:
  match w:
    case False{}: BL.es_fail("step-index-out-of-range")
    case True{}: sw_bref_go(hs, oebase, acc)

def sw_bound_refs(+hs: List<&2, Ty.HCoedge>, +nce: Nat, +oebase: Nat, +acc: List<&2, String>) ->
    BL.ES:
  sw_bref_t(sw_bok_go(hs, nce), hs, oebase, acc)

def sw_loop_t(+w: Bool, +e: BL.ES, +ctr: Nat) -> ER:
  match w:
    case False{}: er_fail(BL.es_why(e), Nat.add(ctr, 1n))
    case True{}: er_ok(sw_ent(ctr, "EDGE_LOOP(''," ++ BL.es_s(e) ++ ")"), Nat.add(ctr, 1n))

def sw_loop_e(+empty: Bool, +lp: Ty.Loop, +nce: Nat, +oebase: Nat, +ctr: Nat) -> ER:
  match empty:
    case True{}: er_fail("step-empty-loop-not-in-profile", Nat.add(ctr, 1n))
    case False{}:
      +e = sw_bound_refs(Ty.lp_ces(lp), nce, oebase, [])
      sw_loop_t(BL.es_ok_of(e), e, ctr)

def sw_loop(+lp: Ty.Loop, +nce: Nat, +oebase: Nat, +ctr: Nat) -> ER:
  sw_loop_e(Nat.is_eq(List.length(&2, Ty.HCoedge, Ty.lp_ces(lp)), 0n), lp, nce, oebase, ctr)

def er2_lift(+r: ER, +ids: List<&2, Nat>) -> ER2:
  ER2{er_ok_of(r), er_s(r), er_why(r), er_n(r), ids}

def sw_loops_go(ls: List<&2, Ty.Loop>, +nce: Nat, +oebase: Nat, +ctr: Nat,
    +acc: List<&2, Nat>) -> ER2:
  match ls:
    case []: ER2{True{}, "", "", ctr, List.reverse(&2, Nat, acc)}
    case l <> t:
      +r = sw_loop(l, nce, oebase, ctr)
      +rr = sw_loops_go(t, nce, oebase, er_n(r), ctr <> acc)
      er2_cat_s(er2_lift(r, []), rr)

def sw_bound_kind(+k: Ty.LoopKind, +lid: Nat, +ctr: Nat) -> ER:
  match k:
    case Ty.LK_outer{}: er_ok(sw_ent(ctr, "FACE_OUTER_BOUND(''," ++ sw_ref(lid) ++ ",.T.)"),
      Nat.add(ctr, 1n))
    case Ty.LK_inner{}: er_ok(sw_ent(ctr, "FACE_BOUND(''," ++ sw_ref(lid) ++ ",.T.)"),
      Nat.add(ctr, 1n))

def sw_bound(+lp: Ty.Loop, +lid: Nat, +ctr: Nat) -> ER:
  sw_bound_kind(Ty.lp_kind(lp), lid, ctr)

def sw_bounds_go(ls: List<&2, Ty.Loop>, +lids: List<&2, Nat>, +ctr: Nat,
    +acc: List<&2, Nat>) -> ER2:
  match ls:
    case []: ER2{True{}, "", "", ctr, List.reverse(&2, Nat, acc)}
    case l <> t:
      match lids:
        case []: ER2{False{}, "", "step-internal-id-mismatch", ctr, []}
        case +lid <> tids:
          +r = sw_bound(l, lid, ctr)
          +rr = sw_bounds_go(t, tids, er_n(r), ctr <> acc)
          er2_cat_s(er2_lift(r, []), rr)

def sw_fok_go_zz(hs: List<&2, Ty.HLoop>, zz: Bool, +nlp: Nat) -> Bool:
  match hs:
    case []: zz
    case h <> t:
      match zz:
        case False{}: False{}
        case True{}: sw_fok_go_zz(t, Nat.is_lt(BL.hl_i(h), nlp), nlp)

def sw_fok_go(hs: List<&2, Ty.HLoop>, +nlp: Nat) -> Bool:
  sw_fok_go_zz(hs, True{}, nlp)

def sw_fref_go(hs: List<&2, Ty.HLoop>, +lbbase: Nat, +acc: List<&2, String>) -> BL.ES:
  match hs:
    case []: BL.es_ok("(" ++ BL.jn(List.reverse(&2, String, acc), ",") ++ ")")
    case h <> t: sw_fref_go(t, lbbase, sw_ref(Nat.add(lbbase, BL.hl_i(h))) <> acc)

def sw_fref_t(+w: Bool, hs: List<&2, Ty.HLoop>, +lbbase: Nat, +acc: List<&2, String>) -> BL.ES:
  match w:
    case False{}: BL.es_fail("step-index-out-of-range")
    case True{}: sw_fref_go(hs, lbbase, acc)

def sw_face_refs(+hs: List<&2, Ty.HLoop>, +nlp: Nat, +lbbase: Nat, +acc: List<&2, String>) -> BL.ES:
  sw_fref_t(sw_fok_go(hs, nlp), hs, lbbase, acc)

def sw_face_sm(+sm: Bool, +e: BL.ES, +sid: Nat, +ctr: Nat) -> ER:
  match sm:
    case True{}: er_ok(sw_ent(ctr, "ADVANCED_FACE(''," ++ BL.es_s(e) ++ "," ++ sw_ref(sid) ++
      ",.T.)"), Nat.add(ctr, 1n))
    case False{}: er_ok(sw_ent(ctr, "ADVANCED_FACE(''," ++ BL.es_s(e) ++ "," ++ sw_ref(sid) ++
      ",.F.)"), Nat.add(ctr, 1n))

def sw_face_t(+w: Bool, +e: BL.ES, +f: Ty.Face, +sid: Nat, +ctr: Nat) -> ER:
  match w:
    case False{}: er_fail(BL.es_why(e), Nat.add(ctr, 1n))
    case True{}: sw_face_sm(Ty.fa_same(f), e, sid, ctr)

def sw_face(+f: Ty.Face, +sid: Nat, +nlp: Nat, +lbbase: Nat, +ctr: Nat) -> ER:
  +e = sw_face_refs(Ty.fa_loops(f), nlp, lbbase, [])
  sw_face_t(BL.es_ok_of(e), e, f, sid, ctr)

def sw_faces_go(fs: List<&2, Ty.Face>, +ids: List<&2, Nat>, +nlp: Nat, +lbbase: Nat, +ctr: Nat) ->
    ER:
  match fs:
    case []: ER{True{}, "", "", ctr}
    case f <> t:
      match ids:
        case []: ER{False{}, "", "step-internal-id-mismatch", ctr}
        case +sid <> tids:
          +r = sw_face(f, sid, nlp, lbbase, ctr)
          +rr = sw_faces_go(t, tids, nlp, lbbase, er_n(r))
          er_cat(r, rr)

def sw_sok_go_zz(hs: List<&2, Ty.HFace>, zz: Bool, +nf: Nat) -> Bool:
  match hs:
    case []: zz
    case h <> t:
      match zz:
        case False{}: False{}
        case True{}: sw_sok_go_zz(t, Nat.is_lt(BL.hf_i(h), nf), nf)

def sw_sok_go(hs: List<&2, Ty.HFace>, +nf: Nat) -> Bool:
  sw_sok_go_zz(hs, True{}, nf)

def sw_sref_go(hs: List<&2, Ty.HFace>, +fabase: Nat, +acc: List<&2, String>) -> BL.ES:
  match hs:
    case []: BL.es_ok("(" ++ BL.jn(List.reverse(&2, String, acc), ",") ++ ")")
    case h <> t: sw_sref_go(t, fabase, sw_ref(Nat.add(fabase, BL.hf_i(h))) <> acc)

def sw_sref_t(+w: Bool, hs: List<&2, Ty.HFace>, +fabase: Nat, +acc: List<&2, String>) -> BL.ES:
  match w:
    case False{}: BL.es_fail("step-index-out-of-range")
    case True{}: sw_sref_go(hs, fabase, acc)

def sw_shell_refs(+hs: List<&2, Ty.HFace>, +nf: Nat, +fabase: Nat, +acc: List<&2, String>) -> BL.ES:
  sw_sref_t(sw_sok_go(hs, nf), hs, fabase, acc)

def sw_shell_kind(+k: Ty.ShellKind, +e: BL.ES, +ctr: Nat) -> ER:
  match k:
    case Ty.SK_open{}: er_fail("step-open-shell-not-in-profile", Nat.add(ctr, 1n))
    case Ty.SK_outer{}: er_ok(sw_ent(ctr, "CLOSED_SHELL(''," ++ BL.es_s(e) ++ ")"), Nat.add(ctr, 1n))
    case Ty.SK_inner{}: er_ok(sw_ent(ctr, "CLOSED_SHELL(''," ++ BL.es_s(e) ++ ")"), Nat.add(ctr, 1n))

def sw_shell_t(+w: Bool, +e: BL.ES, +sh: Ty.Shell, +ctr: Nat) -> ER:
  match w:
    case False{}: er_fail(BL.es_why(e), Nat.add(ctr, 1n))
    case True{}: sw_shell_kind(Ty.sh_kind(sh), e, ctr)

def sw_shell(+sh: Ty.Shell, +nf: Nat, +fabase: Nat, +ctr: Nat) -> ER:
  +e = sw_shell_refs(Ty.sh_faces(sh), nf, fabase, [])
  sw_shell_t(BL.es_ok_of(e), e, sh, ctr)

def sw_shells_go(ss: List<&2, Ty.Shell>, +nf: Nat, +fabase: Nat, +ctr: Nat) -> ER:
  match ss:
    case []: ER{True{}, "", "", ctr}
    case s <> t:
      +r = sw_shell(s, nf, fabase, ctr)
      +rr = sw_shells_go(t, nf, fabase, er_n(r))
      er_cat(r, rr)

def sw_solid_t2(+w: Bool, +i: Nat, +shbase: Nat, +ctr: Nat) -> ER:
  match w:
    case False{}: er_fail("step-index-out-of-range", Nat.add(ctr, 1n))
    case True{}: er_ok(sw_ent(ctr, "MANIFOLD_SOLID_BREP(''," ++ sw_ref(Nat.add(shbase, i)) ++ ")"),
      Nat.add(ctr, 1n))

def sw_vtail(n: Nat, +k: Nat) -> String:
  match n:
    case 0n: ""
    case 1n+m: "," ++ sw_ref(k) ++ sw_vtail(m, Nat.add(k, 1n))

def sw_vrefs(n: Nat, +k: Nat) -> String:
  match n:
    case 0n: ""
    case 1n+m: sw_ref(k) ++ sw_vtail(m, Nat.add(k, 1n))

def sw_cav_ok_zz(hs: List<&2, Ty.HShell>, zz: Bool, +nsh: Nat) -> Bool:
  match hs:
    case []: zz
    case +h <> +t:
      match zz:
        case False{}: False{}
        case True{}: sw_cav_ok_zz(t, Nat.is_lt(Ty.hsh_idx(h), nsh), nsh)

def sw_cav_ok(hs: List<&2, Ty.HShell>, +nsh: Nat) -> Bool:
  sw_cav_ok_zz(hs, True{}, nsh)

def sw_solid_v(+w: Bool, +i: Nat, +nc: Nat, +shbase: Nat, +ob: Nat, +ctr: Nat) -> ER:
  match w:
    case False{}: er_fail("step-index-out-of-range", Nat.add(ctr, 1n))
    case True{}: er_ok(sw_ent(ctr, "BREP_WITH_VOIDS(''," ++ sw_ref(Nat.add(shbase, i)) ++ ",(" ++ sw_vrefs(nc, ob) ++ "))"),
      Nat.add(ctr, 1n))

def sw_solid_cav(hs: List<&2, Ty.HShell>, +so: Ty.Solid, +nsh: Nat, +shbase: Nat, +ob: Nat, +ctr: Nat) -> ER:
  match hs:
    case []:
      +i = Ty.hsh_idx(Ty.so_outer(so))
      sw_solid_t2(Nat.is_lt(i, nsh), i, shbase, ctr)
    case +h <> +t:
      +i = Ty.hsh_idx(Ty.so_outer(so))
      sw_solid_v(Bool.and(Nat.is_lt(i, nsh), sw_cav_ok(h <> t, nsh)), i, List.length(&2, Ty.HShell, h <> t), shbase, ob, ctr)

def sw_solid(+so: Ty.Solid, +nsh: Nat, +shbase: Nat, +ob: Nat, +ctr: Nat) -> ER:
  sw_solid_cav(Ty.so_cavities(so), so, nsh, shbase, ob, ctr)

def sw_solids_v(ss: List<&2, Ty.Solid>, +nsh: Nat, +shbase: Nat, +ob: Nat, +ctr: Nat) -> ER:
  match ss:
    case []: ER{True{}, "", "", ctr}
    case +s <> t:
      +r = sw_solid(s, nsh, shbase, ob, ctr)
      +rr = sw_solids_v(t, nsh, shbase, Nat.add(ob, List.length(&2, Ty.HShell, Ty.so_cavities(s))), er_n(r))
      er_cat(r, rr)

def sw_ocs(hs: List<&2, Ty.HShell>, +shbase: Nat, +ctr: Nat) -> ER:
  match hs:
    case []: ER{True{}, "", "", ctr}
    case +h <> +t:
      +r = er_ok(sw_ent(ctr, "ORIENTED_CLOSED_SHELL('',*," ++ sw_ref(Nat.add(shbase, Ty.hsh_idx(h))) ++ ",.F.)"), Nat.add(ctr, 1n))
      er_cat(r, sw_ocs(t, shbase, er_n(r)))

def sw_ocs_go(ss: List<&2, Ty.Solid>, +shbase: Nat, +ctr: Nat) -> ER:
  match ss:
    case []: ER{True{}, "", "", ctr}
    case s <> t:
      +r = sw_ocs(Ty.so_cavities(s), shbase, ctr)
      er_cat(r, sw_ocs_go(t, shbase, er_n(r)))

def sw_solids_go(+ss: List<&2, Ty.Solid>, +nsh: Nat, +shbase: Nat, +ctr: Nat) -> ER:
  +r = sw_solids_v(ss, nsh, shbase, Nat.add(ctr, List.length(&2, Ty.Solid, ss)), ctr)
  er_cat(r, sw_ocs_go(ss, shbase, er_n(r)))

def sw_head() -> String:
  "ISO-10303-21;\nHEADER;\nFILE_DESCRIPTION(('BendCAD export'),'2;1');\nFILE_NAME('bendcad.step','',('BendCAD'),('BendCAD'),'BendCAD','BendCAD','');\nFILE_SCHEMA(('AUTOMOTIVE_DESIGN'));\nENDSEC;\nDATA;\n"

def sw_foot() -> String:
  "ENDSEC;\nEND-ISO-10303-21;\n"

def sw_vlen_go(xs: List<&2, Ty.Vertex>, +n: Nat) -> Nat:
  match xs:
    case []: n
    case _ <> t: sw_vlen_go(t, Nat.add(n, 1n))

def sw_list_len(xs: List<&2, Ty.Vertex>) -> Nat:
  sw_vlen_go(xs, 0n)

def sw_elen_go(xs: List<&2, Ty.Edge>, +n: Nat) -> Nat:
  match xs:
    case []: n
    case _ <> t: sw_elen_go(t, Nat.add(n, 1n))

def sw_clen_go(xs: List<&2, Ty.Coedge>, +n: Nat) -> Nat:
  match xs:
    case []: n
    case _ <> t: sw_clen_go(t, Nat.add(n, 1n))

def sw_llen_go(xs: List<&2, Ty.Loop>, +n: Nat) -> Nat:
  match xs:
    case []: n
    case _ <> t: sw_llen_go(t, Nat.add(n, 1n))

def sw_flen_go(xs: List<&2, Ty.Face>, +n: Nat) -> Nat:
  match xs:
    case []: n
    case _ <> t: sw_flen_go(t, Nat.add(n, 1n))

def sw_slen_go(xs: List<&2, Ty.Shell>, +n: Nat) -> Nat:
  match xs:
    case []: n
    case _ <> t: sw_slen_go(t, Nat.add(n, 1n))

def sw_olen_go(xs: List<&2, Ty.Solid>, +n: Nat) -> Nat:
  match xs:
    case []: n
    case _ <> t: sw_olen_go(t, Nat.add(n, 1n))

def sw_sids_go(+k: Nat, +base: Nat, +acc: List<&2, Nat>) -> List<&2, Nat>:
  match k:
    case 0n: List.reverse(&2, Nat, acc)
    case 1n+j: sw_sids_go(j, Nat.add(base, 1n), base <> acc)

def sw_sids(+base: Nat, +n: Nat) -> List<&2, Nat>:
  sw_sids_go(n, base, [])

def sw_stage_cat(+r1: ER, +r2: ER2, +r3: ER2, +r4: ER, +r5: ER, +r6: ER, +r7: ER2, +r8: ER2, +r9: ER,
    +r10: ER, +r11: ER, +sobase: Nat, +nso: Nat) -> ER2:
  +a = er2_cat_s(er2_lift(r1, []), r2)
  +b = er2_cat_s(a, r3)
  +c = er2_cat_s(b, er2_lift(r4, []))
  +d = er2_cat_s(c, er2_lift(r5, []))
  +e = er2_cat_s(d, er2_lift(r6, []))
  +f = er2_cat_s(e, r7)
  +g = er2_cat_s(f, r8)
  +h = er2_cat_s(g, er2_lift(r9, []))
  +k = er2_cat_s(h, er2_lift(r10, []))
  +m = er2_cat_s(k, er2_lift(r11, []))
  ER2{er2_ok_of(m), er2_s(m), er2_why(m), er2_n(m), sw_sids(sobase, nso)}

def sw_stage_go(+b: Ty.Brep, +pl: M.Pl, +ctr: Nat, +nv: Nat, +ne: Nat, +nce: Nat, +nlp: Nat, +nf: Nat,
    +nsh: Nat, +nso: Nat) -> ER2:
  +vbase = ctr
  +r1 = sw_vpts_go(Ty.brep_vs(b), pl, ctr)
  +r2 = sw_curves_go(Ty.brep_es(b), nv, pl, vbase, er_n(r1), [])
  +r3 = sw_surfs_go(Ty.brep_fas(b), b, pl, er2_n(r2), [])
  +r4 = sw_vxs_go(nv, nv, vbase, er2_n(r3))
  +r5 = sw_ecurves_go(Ty.brep_es(b), er2_ids(r2), nv, er2_n(r3), er_n(r4))
  +r6 = sw_oedges_go(Ty.brep_ces(b), ne, er_n(r4), er_n(r5))
  +r7 = sw_loops_go(Ty.brep_lps(b), nce, er_n(r5), er_n(r6), [])
  +r8 = sw_bounds_go(Ty.brep_lps(b), er2_ids(r7), er2_n(r7), [])
  +r9 = sw_faces_go(Ty.brep_fas(b), er2_ids(r3), nlp, er2_n(r7), er2_n(r8))
  +r10 = sw_shells_go(Ty.brep_shs(b), nf, er2_n(r8), er_n(r9))
  +r11 = sw_solids_go(Ty.brep_sos(b), nsh, er_n(r9), er_n(r10))
  sw_stage_cat(r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, er_n(r10), nso)

def sw_stage_nso(+w: Bool, +b: Ty.Brep, +pl: M.Pl, +ctr: Nat, +nv: Nat, +ne: Nat, +nce: Nat,
    +nlp: Nat, +nf: Nat, +nsh: Nat, +nso: Nat) -> ER2:
  match w:
    case False{}: er2_fail("step-no-solid", ctr)
    case True{}: sw_stage_go(b, pl, ctr, nv, ne, nce, nlp, nf, nsh, nso)

def sw_stage(+b: Ty.Brep, +pl: M.Pl, +ctr: Nat) -> ER2:
  +nv = sw_vlen_go(Ty.brep_vs(b), 0n)
  +ne = sw_elen_go(Ty.brep_es(b), 0n)
  +nce = sw_clen_go(Ty.brep_ces(b), 0n)
  +nlp = sw_llen_go(Ty.brep_lps(b), 0n)
  +nf = sw_flen_go(Ty.brep_fas(b), 0n)
  +nsh = sw_slen_go(Ty.brep_shs(b), 0n)
  +nso = sw_olen_go(Ty.brep_sos(b), 0n)
  sw_stage_nso(Nat.is_lt(0n, nso), b, pl, ctr, nv, ne, nce, nlp, nf, nsh, nso)

def sw_sid_cat(+w: Bool, +r: ER2, +a: ER2, +b: ER2) -> ER2:
  match w:
    case False{}: r
    case True{}: ER2{True{}, er2_s(r), "", er2_n(r), List.append(&2, Nat, er2_ids(a), er2_ids(b))}

def sw_stages_acc_t(+w: Bool, +p: BL.PR, +pl: M.Pl, +acc: ER2) -> ER2:
  match w:
    case False{}: ER2{False{}, er2_s(acc), BL.pr_why(p), er2_n(acc), er2_ids(acc)}
    case True{}:
      +b = sw_stage(BL.pr_b(p), pl, er2_n(acc))
      +r = er2_cat_s(acc, b)
      sw_sid_cat(er2_ok_of(r), r, acc, b)

def sw_stages_acc(+p: BL.PR, +pl: M.Pl, +acc: ER2) -> ER2:
  sw_stages_acc_t(BL.pr_ok_of(p), p, pl, acc)

def sw_stages_go(ps: List<&2, BL.PR>, +pl: M.Pl, +acc: ER2) -> ER2:
  match ps:
    case []: acc
    case p <> t: sw_stages_go(t, pl, sw_stages_acc(p, pl, acc))

def sw_units(+n: Nat) -> String:
  "#" ++ Nat.show(n) ++ " = ( LENGTH_UNIT() NAMED_UNIT(*) SI_UNIT(.MILLI.,.METRE.) );\n" ++
    "#" ++ Nat.show(Nat.add(n, 1n)) ++
    " = ( NAMED_UNIT(*) PLANE_ANGLE_UNIT() SI_UNIT($,.RADIAN.) );\n" ++
    "#" ++ Nat.show(Nat.add(n, 2n)) ++
    " = ( NAMED_UNIT(*) SI_UNIT($,.STERADIAN.) SOLID_ANGLE_UNIT() );\n"

def sw_env_sids_go(xs: List<&2, Nat>, +acc: String) -> String:
  match xs:
    case []: acc
    case h <> t: sw_env_sids_go(t, acc ++ "," ++ sw_ref(h))

def sw_env_sids(+xs: List<&2, Nat>) -> String:
  sw_env_sids_go(xs, "")

def sw_env(+u0: Nat, +e0: Nat, +sids: List<&2, Nat>) -> String:
  sw_ent(e0, "APPLICATION_CONTEXT('core data for automotive mechanical design processes')") ++
    sw_ent(Nat.add(e0, 1n), "APPLICATION_PROTOCOL_DEFINITION('international standard','automotive_design',2000," ++
      sw_ref(e0) ++ ")") ++
    sw_ent(Nat.add(e0, 2n), "PRODUCT_CONTEXT(''," ++ sw_ref(e0) ++ ",'mechanical')") ++
    sw_ent(Nat.add(e0, 3n), "PRODUCT_DEFINITION_CONTEXT('part definition'," ++ sw_ref(e0) ++
      ",'design')") ++
    sw_ent(Nat.add(e0, 4n), "PRODUCT('BENDCAD','BENDCAD','',(" ++ sw_ref(Nat.add(e0, 2n)) ++ "))") ++
    sw_ent(Nat.add(e0, 5n), "PRODUCT_DEFINITION_FORMATION('',''," ++ sw_ref(Nat.add(e0, 4n)) ++ ")") ++
    sw_ent(Nat.add(e0, 6n), "PRODUCT_DEFINITION('design',''," ++ sw_ref(Nat.add(e0, 5n)) ++ "," ++
      sw_ref(Nat.add(e0, 3n)) ++ ")") ++
    sw_ent(Nat.add(e0, 7n), "PRODUCT_DEFINITION_SHAPE('',''," ++ sw_ref(Nat.add(e0, 6n)) ++ ")") ++
    sw_ent(Nat.add(e0, 8n), "CARTESIAN_POINT('',(0.0,0.0,0.0))") ++
    sw_ent(Nat.add(e0, 9n), "DIRECTION('',(0.0,0.0,1.0))") ++
    sw_ent(Nat.add(e0, 10n), "DIRECTION('',(1.0,0.0,0.0))") ++
    sw_ent(Nat.add(e0, 11n), "AXIS2_PLACEMENT_3D(''," ++ sw_ref(Nat.add(e0, 8n)) ++ "," ++
      sw_ref(Nat.add(e0, 9n)) ++ "," ++ sw_ref(Nat.add(e0, 10n)) ++ ")") ++
    sw_ent(Nat.add(e0, 12n), "ADVANCED_BREP_SHAPE_REPRESENTATION('',(" ++ sw_ref(Nat.add(e0, 11n)) ++
      sw_env_sids(sids) ++ ")," ++ sw_ref(Nat.add(e0, 13n)) ++ ")") ++
    sw_ent(Nat.add(e0, 13n), "( GEOMETRIC_REPRESENTATION_CONTEXT(3) " ++
      "GLOBAL_UNCERTAINTY_ASSIGNED_CONTEXT((" ++ sw_ref(Nat.add(e0, 15n)) ++ ")) " ++
      "GLOBAL_UNIT_ASSIGNED_CONTEXT((" ++ sw_ref(u0) ++ "," ++ sw_ref(Nat.add(u0, 1n)) ++ "," ++
      sw_ref(Nat.add(u0, 2n)) ++ ")) REPRESENTATION_CONTEXT('','') )") ++
    sw_ent(Nat.add(e0, 14n), "SHAPE_DEFINITION_REPRESENTATION(" ++ sw_ref(Nat.add(e0, 7n)) ++ "," ++
      sw_ref(Nat.add(e0, 12n)) ++ ")") ++
    sw_ent(Nat.add(e0, 15n), "UNCERTAINTY_MEASURE_WITH_UNIT(LENGTH_MEASURE(0.0000001)," ++
      sw_ref(u0) ++ ",'distance_accuracy_value','confusion accuracy')") ++
    sw_ent(Nat.add(e0, 16n), "PRODUCT_RELATED_PRODUCT_CATEGORY('part',$,(" ++
      sw_ref(Nat.add(e0, 4n)) ++ "))")

def sw_wrap_t(+w: Bool, +r: ER2, +np: Nat) -> WS:
  match w:
    case False{}: WS{False{}, "", er2_why(r), 0n, 0n}
    case True{}: WS{True{}, sw_head() ++ er2_s(r) ++ sw_units(er2_n(r)) ++
      sw_env(er2_n(r), Nat.add(er2_n(r), 3n), er2_ids(r)) ++ sw_foot(), "",
      Nat.add(er2_n(r), 19n), np}

def sw_wrap(+r: ER2, +np: Nat) -> WS:
  sw_wrap_t(er2_ok_of(r), r, np)

def sw_ms(+b: M.Body) -> WS:
  sw_wrap(sw_stage(M.bd_brep(b), M.bd_pl(b), 1n), 1n)

def sw_pr_go(+w: Bool, +p: BL.PR, +pl: M.Pl) -> WS:
  match w:
    case False{}: WS{False{}, "", BL.pr_why(p), 0n, 0n}
    case True{}: sw_wrap(sw_stage(BL.pr_b(p), pl, 1n), 1n)

def sw_pr(+p: BL.PR, +pl: M.Pl) -> WS:
  sw_pr_go(BL.pr_ok_of(p), p, pl)

def sw_head42() -> String:
  "ISO-10303-21;\nHEADER;\nFILE_DESCRIPTION(('BendCAD AP242 PMI export'),'2;1');\nFILE_NAME('bendcad.step','',('BendCAD'),('BendCAD'),'BendCAD','BendCAD','');\nFILE_SCHEMA(('AP242_MANAGED_MODEL_BASED_3D_ENGINEERING_MIM_LF'));\nENDSEC;\nDATA;\n"

def sw_env42(+u0: Nat, +e0: Nat, +sids: List<&2, Nat>) -> String:
  sw_ent(e0, "APPLICATION_CONTEXT('managed model based 3d engineering')") ++
    sw_ent(Nat.add(e0, 1n), "APPLICATION_PROTOCOL_DEFINITION('international standard','managed_model_based_3d_engineering',2020," ++
      sw_ref(e0) ++ ")") ++
    sw_ent(Nat.add(e0, 2n), "PRODUCT_CONTEXT(''," ++ sw_ref(e0) ++ ",'mechanical')") ++
    sw_ent(Nat.add(e0, 3n), "PRODUCT_DEFINITION_CONTEXT('part definition'," ++ sw_ref(e0) ++
      ",'design')") ++
    sw_ent(Nat.add(e0, 4n), "PRODUCT('BENDCAD','BENDCAD','',(" ++ sw_ref(Nat.add(e0, 2n)) ++ "))") ++
    sw_ent(Nat.add(e0, 5n), "PRODUCT_DEFINITION_FORMATION('',''," ++ sw_ref(Nat.add(e0, 4n)) ++ ")") ++
    sw_ent(Nat.add(e0, 6n), "PRODUCT_DEFINITION('design',''," ++ sw_ref(Nat.add(e0, 5n)) ++ "," ++
      sw_ref(Nat.add(e0, 3n)) ++ ")") ++
    sw_ent(Nat.add(e0, 7n), "PRODUCT_DEFINITION_SHAPE('',''," ++ sw_ref(Nat.add(e0, 6n)) ++ ")") ++
    sw_ent(Nat.add(e0, 8n), "CARTESIAN_POINT('',(0.0,0.0,0.0))") ++
    sw_ent(Nat.add(e0, 9n), "DIRECTION('',(0.0,0.0,1.0))") ++
    sw_ent(Nat.add(e0, 10n), "DIRECTION('',(1.0,0.0,0.0))") ++
    sw_ent(Nat.add(e0, 11n), "AXIS2_PLACEMENT_3D(''," ++ sw_ref(Nat.add(e0, 8n)) ++ "," ++
      sw_ref(Nat.add(e0, 9n)) ++ "," ++ sw_ref(Nat.add(e0, 10n)) ++ ")") ++
    sw_ent(Nat.add(e0, 12n), "ADVANCED_BREP_SHAPE_REPRESENTATION('',(" ++ sw_ref(Nat.add(e0, 11n)) ++
      sw_env_sids(sids) ++ ")," ++ sw_ref(Nat.add(e0, 13n)) ++ ")") ++
    sw_ent(Nat.add(e0, 13n), "( GEOMETRIC_REPRESENTATION_CONTEXT(3) " ++
      "GLOBAL_UNCERTAINTY_ASSIGNED_CONTEXT((" ++ sw_ref(Nat.add(e0, 15n)) ++ ")) " ++
      "GLOBAL_UNIT_ASSIGNED_CONTEXT((" ++ sw_ref(u0) ++ "," ++ sw_ref(Nat.add(u0, 1n)) ++ "," ++
      sw_ref(Nat.add(u0, 2n)) ++ ")) REPRESENTATION_CONTEXT('','') )") ++
    sw_ent(Nat.add(e0, 14n), "SHAPE_DEFINITION_REPRESENTATION(" ++ sw_ref(Nat.add(e0, 7n)) ++ "," ++
      sw_ref(Nat.add(e0, 12n)) ++ ")") ++
    sw_ent(Nat.add(e0, 15n), "UNCERTAINTY_MEASURE_WITH_UNIT(LENGTH_MEASURE(0.0000001)," ++
      sw_ref(u0) ++ ",'distance_accuracy_value','confusion accuracy')") ++
    sw_ent(Nat.add(e0, 16n), "PRODUCT_RELATED_PRODUCT_CATEGORY('part',$,(" ++
      sw_ref(Nat.add(e0, 4n)) ++ "))")

def sw_wrap42_t(+w: Bool, +r: ER2, +np: Nat, +pmi_s: String, +pmi_n: Nat) -> WS:
  match w:
    case False{}: WS{False{}, "", er2_why(r), 0n, 0n}
    case True{}: WS{True{}, sw_head42() ++ er2_s(r) ++ sw_units(er2_n(r)) ++
      sw_env42(er2_n(r), Nat.add(er2_n(r), 3n), er2_ids(r)) ++ pmi_s ++ sw_foot(), "",
      Nat.add(Nat.add(er2_n(r), 19n), pmi_n), np}

def sw_wrap42(+r: ER2, +np: Nat, +pmi_s: String, +pmi_n: Nat) -> WS:
  sw_wrap42_t(er2_ok_of(r), r, np, pmi_s, pmi_n)

def sw_ms42(+b: M.Body, +pmi_s: String, +pmi_n: Nat) -> WS:
  sw_wrap42(sw_stage(M.bd_brep(b), M.bd_pl(b), 1n), 1n, pmi_s, pmi_n)

def sw_plen_go(ps: List<&2, BL.PR>, +n: Nat) -> Nat:
  match ps:
    case []: n
    case _ <> t: sw_plen_go(t, Nat.add(n, 1n))

def sw_two(+b: M.Body, +ps: List<&2, BL.PR>, +pl: M.Pl) -> WS:
  sw_wrap(sw_stages_go(ps, pl, sw_stage(M.bd_brep(b), M.bd_pl(b), 1n)), Nat.add(1n, sw_plen_go(ps, 0n)))
