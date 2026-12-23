import Base
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c04/types.bend as Ty
import ../base/par.bend as B
import ../c06/build.bend as BD
import ../c06/prof.bend as F
import ../c06/xp.bend as X
import ../c06/spl.bend as SP
import ../c07/sol.bend as SO
import ../k1/sf.bend as KSF
import ./edge.bend as ED

type Pi is Data:
  Pi{ ok: Bool, ei: Nat, a: V.Vec2, b: V.Vec2, turn: Bool, c: V.Vec2, r: F64, ccw: Bool, da: V.Vec2, db: V.Vec2, wa: V.Vec2, wb: V.Vec2, hi: F64 }

type Ch is Data:
  Ch{ shut: Bool, ps: List<&2, Pi>, pre: V.Vec2, nxt: V.Vec2, off: List<&2, Pi> }

type Rm is Data:
  Rm{ code: U64, lim: F64, cvx: Bool, shut: Bool, fr: ED.EFr, path: F.Loop, prof: F.Loop }

type Hit is Data:
  Hit{ code: U64, ei: Nat, f1: Nat, f2: Nat }

type Ar is Data:
  Ar{ ok: Bool, turn: Bool, c: V.Vec2, r: F64, ccw: Bool }

type Pd is Data:
  Pd{ ok: Bool, len: F64 }

type Cx is Data:
  Cx{ tf: B.Tb<&2, Ty.Face>, tl: B.Tb<&2, Ty.Loop>, tc: B.Tb<&2, Ty.Coedge>, te: B.Tb<&2, Ty.Edge>, tv: B.Tb<&2, Ty.Vertex>, adj: B.Tb<&2, ED.EF2> }

def v2(+x: F64, +y: F64) -> V.Vec2:
  V.V2{x, y}

def vx(+p: V.Vec2) -> F64:
  V.v2_x(p)

def vy(+p: V.Vec2) -> F64:
  V.v2_y(p)

def add2(+a: V.Vec2, +k: F64, +b: V.Vec2) -> V.Vec2:
  v2(F64.add(vx(a), F64.mul(k, vx(b))), F64.add(vy(a), F64.mul(k, vy(b))))

def sub2(+a: V.Vec2, +b: V.Vec2) -> V.Vec2:
  add2(a, F64.neg(1.0f64), b)

def dot2(+a: V.Vec2, +b: V.Vec2) -> F64:
  F64.add(F64.mul(vx(a), vx(b)), F64.mul(vy(a), vy(b)))

def crs2(+a: V.Vec2, +b: V.Vec2) -> F64:
  F64.sub(F64.mul(vx(a), vy(b)), F64.mul(vy(a), vx(b)))

def len2(+a: V.Vec2) -> F64:
  F64.sqrt(dot2(a, a))

def mul2(+k: F64, +a: V.Vec2) -> V.Vec2:
  v2(F64.mul(k, vx(a)), F64.mul(k, vy(a)))

def unit2(+a: V.Vec2) -> V.Vec2:
  mul2(F64.div(1.0f64, F64.max(len2(a), 1.0e-300f64)), a)

def sg(+up: Bool) -> F64:
  Bool.pick(F64, up, 1.0f64, F64.neg(1.0f64))

def round_dir(+p: V.Vec2, +c: V.Vec2, +ccw: Bool) -> V.Vec2:
  +q = unit2(sub2(p, c))
  mul2(sg(ccw), v2(F64.neg(vy(q)), vx(q)))

def near2(+a: V.Vec2, +b: V.Vec2, +tol: F64) -> Bool:
  F64.is_le(len2(sub2(a, b)), tol)

def cx_of(+br: Ty.Brep) -> Cx:
  Cx{B.tb_of(Ty.Face, Ty.brep_fas(br), Ty.Fa{0u64, G.GV_f{0.0f64}, [], True{}, 0.0f64, 0.0f64}),
    B.tb_of(Ty.Loop, Ty.brep_lps(br), Ty.Lp{0u64, [], Ty.LK_outer{}}),
    B.tb_of(Ty.Coedge, Ty.brep_ces(br), Ty.Ce{0u64, Ty.HE{0n, 0u64}, True{}, G.GV_f{0.0f64}}),
    B.tb_of(Ty.Edge, Ty.brep_es(br), Ty.Ed{0u64, Ty.HV{0n, 0u64}, Ty.HV{0n, 0u64}, Ty.EK_degenerate{}}),
    B.tb_of(Ty.Vertex, Ty.brep_vs(br), Ty.Vx{0u64, V.Pt{0.0f64, 0.0f64, 0.0f64}}), ED.adj_of(br)}

def face_at(x: Cx, +i: Nat) -> Ty.Face:
  Cx{tf, tl, tc, te, tv, adj} = x
  B.tb_get(Ty.Face, tf, U32.from_nat(i))

def frame_of(+n: V.Dir, +o: V.Point, +ok: Bool) -> ED.EFr:
  +u = KSF.perp_of(n)
  ED.EFr{ok, o, u, ED.dcross(n, u), n}

def flat_fr(f: ED.EFr) -> ED.EFr:
  ED.EFr{+ok, +o, u, w, +n} = f
  frame_of(n, o, ok)

def to2(+f: ED.EFr, +p: V.Point) -> V.Vec2:
  +d = ED.vsub(p, ED.efr_o(f))
  v2(ED.ddot(d, ED.efr_u(f)), ED.ddot(d, ED.efr_w(f)))

def rq_ok(+w0: F64, +w1: F64, +w2: F64, +s: F64, +t: F64, +h: F64) -> Bool:
  Bool.and(F64.is_le(F64.abs(F64.sub(w0, w2)), F64.mul(1.0e-9f64, w0)), Bool.and(F64.is_le(F64.abs(F64.sub(s, t)), F64.mul(1.0e-9f64, F64.add(s, t))),
    F64.is_le(F64.abs(F64.sub(F64.mul(w1, F64.sqrt(F64.add(F64.mul(h, h), F64.mul(t, t)))), F64.mul(w0, t))), F64.mul(1.0e-9f64, F64.add(F64.mul(w0, t), h)))))

def sp2(+p: V.Vec2) -> SP.P:
  SP.P{vx(p), vy(p)}

def rq_ar(+a: V.Vec2, +q: V.Vec2, +b: V.Vec2, +w0: F64, +w1: F64, +w2: F64) -> Ar:
  +m = mul2(0.5f64, add2(a, 1.0f64, b))
  +h = len2(sub2(q, m))
  +t = len2(sub2(q, a))
  +half = len2(sub2(b, m))
  +r = F64.div(F64.mul(t, half), h)
  +ccw = F64.is_lt(0.0f64, crs2(sub2(q, a), sub2(b, a)))
  +d = unit2(sub2(b, a))
  +c = add2(m, F64.mul(sg(ccw), F64.sqrt(F64.max(0.0f64, F64.mul(F64.sub(r, half), F64.add(r, half))))), v2(F64.neg(vy(d)), vx(d)))
  Ar{Bool.and(F64.is_lt(0.0f64, h), rq_ok(w0, w1, w2, t, len2(sub2(q, b)), F64.div(F64.mul(t, h), half))), True{}, c,
    SP.trued(sp2(sub2(a, c)), sp2(sub2(b, c)), r), ccw}

def no_ar(+ok: Bool) -> Ar:
  Ar{ok, False{}, v2(0.0f64, 0.0f64), 0.0f64, True{}}

def ar_of(k: Ty.EdgeKind, +f: ED.EFr, +fwd: Bool) -> Ar:
  match k:
    case Ty.EK_curve{G.GV_ln{w}, d}: no_ar(True{})
    case Ty.EK_curve{G.GV_cc{G.Cc{+c, +u, +v, +r}}, d}:
      Ar{True{}, True{}, to2(f, c), r, F64.is_lt(0.0f64, F64.mul(sg(fwd), ED.ddot(ED.dcross(u, v), ED.efr_n(f))))}
    case Ty.EK_curve{G.GV_rq{G.Rq{+p0, +p1, +p2, +w0, +w1, +w2}}, d}:
      rq_ar(to2(f, Bool.pick(V.Point, fwd, p0, p2)), to2(f, p1), to2(f, Bool.pick(V.Point, fwd, p2, p0)), w0, w1, w2)
    case _: no_ar(False{})

def straight(+s: KSF.SF, +n: V.Dir) -> Bool:
  +k = KSF.sf_kind(s)
  Bool.or(U64.is_eq(k, KSF.k_plane()), Bool.and(Bool.or(U64.is_eq(k, KSF.k_cyl()), U64.is_eq(k, KSF.k_cone())),
    F64.is_le(ED.dlen(ED.dcross(ED.dunit(KSF.sf_a(s)), n)), 1.0e-9f64)))

def lift(+f: ED.EFr, +d: V.Vec2) -> V.Dir:
  ED.dadd(ED.dsc(vx(d), ED.efr_u(f)), ED.dsc(vy(d), ED.efr_w(f)))

def wall_dir(+s: KSF.SF, +same: Bool, +f: ED.EFr, +p: V.Point, +d: V.Vec2) -> V.Vec2:
  +n = ED.dsc(sg(same), KSF.sf_normal(s, p))
  unit2(v2(F64.neg(ED.ddot(n, ED.efr_n(f))), ED.ddot(n, ED.dcross(ED.efr_n(f), lift(f, d)))))

def hi_ces(hs: List<&2, Ty.HCoedge>, +x: Cx, +f: ED.EFr, +m: F64) -> F64:
  match hs:
    case []: m
    case +h <> t:
      Cx{tf, tl, +tc, +te, +tv, adj} = x
      +e = B.tb_get(Ty.Edge, te, U32.from_nat(Ty.he_idx(Ty.ce_edge(B.tb_get(Ty.Coedge, tc, U32.from_nat(Ty.hc_idx(h)))))))
      +a = F64.abs(ED.ddot(ED.vsub(ED.vx_at(tv, Ty.ed_v0(e)), ED.efr_o(f)), ED.efr_n(f)))
      +b = F64.abs(ED.ddot(ED.vsub(ED.vx_at(tv, Ty.ed_v1(e)), ED.efr_o(f)), ED.efr_n(f)))
      hi_ces(t, x, f, F64.max(m, F64.max(a, b)))

def cx_hs(x: Cx, +h: Ty.HLoop) -> List<&2, Ty.HCoedge>:
  Cx{tf, tl, tc, te, tv, adj} = x
  Ty.lp_ces(B.tb_get(Ty.Loop, tl, U32.from_nat(Ty.hlp_idx(h))))

def hi_lps(ls: List<&2, Ty.HLoop>, +x: Cx, +f: ED.EFr, +m: F64) -> F64:
  match ls:
    case []: m
    case +h <> t:
      hi_lps(t, x, f, hi_ces(cx_hs(x, h), x, f, m))

def pi_mk(q: Ar, +ei: Nat, +w: Ty.Face, +x: Cx, +f: ED.EFr, +pa: V.Point, +pb: V.Point, +two: Bool) -> Pi:
  Ar{+ok, +turn, +c, +r, +ccw} = q
  +a = to2(f, pa)
  +b = to2(f, pb)
  +ln = unit2(sub2(b, a))
  +da = Bool.pick(V.Vec2, turn, round_dir(a, c, ccw), ln)
  +db = Bool.pick(V.Vec2, turn, round_dir(b, c, ccw), ln)
  +s = KSF.sf_of(Ty.fa_surf(w))
  Pi{Bool.and(Bool.and(ok, two), straight(s, ED.efr_n(f))), ei, a, b, turn, c, r, ccw, da, db, wall_dir(s, Ty.fa_same(w), f, pa, da), wall_dir(s, Ty.fa_same(w), f, pb, db),
    hi_lps(Ty.fa_loops(w), x, f, 0.0f64)}

def ef_two(x: ED.EF2) -> Bool:
  ED.EF2{n, +a, +b} = x
  Bool.and(Nat.is_eq(n, 2n), Bool.not(Nat.is_eq(a, b)))

def ef_other(x: ED.EF2, +fi: Nat) -> Nat:
  ED.EF2{n, +a, +b} = x
  Bool.pick(Nat, Nat.is_eq(a, fi), b, a)

def pi_of(+x: Cx, +h: Ty.HCoedge, +f: ED.EFr, +fi: Nat) -> Pi:
  Cx{+tf, tl, +tc, +te, +tv, +adj} = x
  +ce = B.tb_get(Ty.Coedge, tc, U32.from_nat(Ty.hc_idx(h)))
  +ei = Ty.he_idx(Ty.ce_edge(ce))
  +e = B.tb_get(Ty.Edge, te, U32.from_nat(ei))
  +fwd = Ty.ce_fwd(ce)
  +p = ED.vx_at(tv, Ty.ed_v0(e))
  +q = ED.vx_at(tv, Ty.ed_v1(e))
  +ef = B.tb_get(ED.EF2, adj, U32.from_nat(ei))
  pi_mk(ar_of(Ty.ed_kind(e), f, fwd), ei, B.tb_get(Ty.Face, tf, U32.from_nat(ef_other(ef, fi))), x, f,
    Bool.pick(V.Point, fwd, p, q), Bool.pick(V.Point, fwd, q, p), ef_two(ef))

def pis_of(hs: List<&2, Ty.HCoedge>, +x: Cx, +f: ED.EFr, +fi: Nat) -> List<&2, Pi>:
  match hs:
    case []: []
    case +h <> t: pi_of(x, h, f, fi) <> pis_of(t, x, f, fi)

def lps_of(ls: List<&2, Ty.HLoop>, +x: Cx, +f: ED.EFr, +fi: Nat) -> List<&2, List<&2, Pi>>:
  match ls:
    case []: []
    case +h <> t:
      pis_of(cx_hs(x, h), x, f, fi) <> lps_of(t, x, f, fi)

def pi_ei(p: Pi) -> Nat:
  Pi{ok, +ei, a, b, turn, c, r, ccw, da, db, wa, wb, hi} = p
  ei

def pi_ok(p: Pi) -> Bool:
  Pi{ok, ei, a, b, turn, c, r, ccw, da, db, wa, wb, hi} = p
  ok

def pi_da(p: Pi) -> V.Vec2:
  Pi{ok, ei, a, b, turn, c, r, ccw, da, db, wa, wb, hi} = p
  da

def pi_db(p: Pi) -> V.Vec2:
  Pi{ok, ei, a, b, turn, c, r, ccw, da, db, wa, wb, hi} = p
  db

def pi_a(p: Pi) -> V.Vec2:
  Pi{ok, ei, a, b, turn, c, r, ccw, da, db, wa, wb, hi} = p
  a

def pi_b(p: Pi) -> V.Vec2:
  Pi{ok, ei, a, b, turn, c, r, ccw, da, db, wa, wb, hi} = p
  b

def pi_wa(p: Pi) -> V.Vec2:
  Pi{ok, ei, a, b, turn, c, r, ccw, da, db, wa, wb, hi} = p
  wa

def pi_wb(p: Pi) -> V.Vec2:
  Pi{ok, ei, a, b, turn, c, r, ccw, da, db, wa, wb, hi} = p
  wb

def pi_hi(p: Pi) -> F64:
  Pi{ok, ei, a, b, turn, c, r, ccw, da, db, wa, wb, hi} = p
  hi

def pi_c(p: Pi) -> V.Vec2:
  Pi{ok, ei, a, b, turn, c, r, ccw, da, db, wa, wb, hi} = p
  c

def pi_r(p: Pi) -> F64:
  Pi{ok, ei, a, b, turn, c, r, ccw, da, db, wa, wb, hi} = p
  r

def pi_ccw(p: Pi) -> Bool:
  Pi{ok, ei, a, b, turn, c, r, ccw, da, db, wa, wb, hi} = p
  ccw

def pi_turn(p: Pi) -> Bool:
  Pi{ok, ei, a, b, turn, c, r, ccw, da, db, wa, wb, hi} = p
  turn

def pi0() -> Pi:
  +z = v2(0.0f64, 0.0f64)
  Pi{False{}, 0n, z, z, False{}, z, 0.0f64, True{}, z, z, z, z, 0.0f64}

def runs_on(+a: Pi, +b: Pi) -> Bool:
  Bool.and(Bool.and(pi_ok(a), pi_ok(b)), Bool.and(near2(pi_db(a), pi_da(b), 1.0e-9f64), Bool.and(near2(pi_wb(a), pi_wa(b), 1.0e-9f64), near2(pi_wa(a), pi_wb(b), 1.0e-9f64))))

type Sp is Data:
  Sp{ hit: Bool, pre: List<&2, Pi>, post: List<&2, Pi> }

def cut_at(ps: List<&2, Pi>, +ei: Nat, +pre: List<&2, Pi>) -> Sp:
  match ps:
    case []: Sp{False{}, pre, []}
    case +p <> +t:
      Bool.pick(Sp, Nat.is_eq(pi_ei(p), ei), Sp{True{}, pre, p <> t}, cut_at(t, ei, p <> pre))

def spun(s: Sp) -> List<&2, Pi>:
  Sp{hit, pre, post} = s
  List.append(&2, Pi, post, List.reverse(&2, Pi, pre))

type Gr is Data:
  Gr{ got: List<&2, Pi>, last: Pi, rest: List<&2, Pi> }

def grow(ps: List<&2, Pi>, +back: Bool, +last: Pi, +got: List<&2, Pi>) -> Gr:
  match ps:
    case []: Gr{got, last, []}
    case +p <> +t:
      Bool.pick(Gr, Bool.pick(Bool, back, runs_on(p, last), runs_on(last, p)), grow(t, back, p, p <> got), Gr{got, last, p <> t})

def first_pi(ps: List<&2, Pi>, +d: Pi) -> Pi:
  match ps:
    case []: d
    case p <> t: p

def last_pi(ps: List<&2, Pi>, +d: Pi) -> Pi:
  match ps:
    case []: d
    case +p <> t: last_pi(t, p)

def ch_back(g: Gr, +fwd: List<&2, Pi>, +nxt: V.Vec2) -> Ch:
  Gr{+got, last, +rest} = g
  Ch{False{}, List.append(&2, Pi, got, List.reverse(&2, Pi, fwd)), pi_db(first_pi(rest, first_pi(fwd, pi0()))), nxt, rest}

def ch_open(+fwd: List<&2, Pi>, +rest: List<&2, Pi>, +p: Pi) -> Ch:
  ch_back(grow(List.reverse(&2, Pi, rest), True{}, p, []), fwd, pi_da(first_pi(rest, p)))

def ch_fwd(g: Gr, +p: Pi) -> Ch:
  Gr{+got, +last, +rest} = g
  +all = Bool.and(Nat.is_eq(List.length(&2, Pi, rest), 0n), runs_on(last, p))
  Bool.pick(Ch, all, Ch{True{}, List.reverse(&2, Pi, got), pi_db(last), pi_da(p), []}, ch_open(got, rest, p))

def ch_of(ps: List<&2, Pi>) -> Ch:
  match ps:
    case []: Ch{False{}, [], v2(0.0f64, 0.0f64), v2(0.0f64, 0.0f64), []}
    case +p <> t: ch_fwd(grow(t, False{}, p, [p]), p)

def arc_turn(p: Pi) -> F64:
  Pi{ok, ei, +a, +b, +turn, +c, r, +ccw, da, db, wa, wb, hi} = p
  +u = sub2(a, c)
  +v = sub2(b, c)
  +t = KSF.fatan2(F64.mul(sg(ccw), crs2(u, v)), dot2(u, v))
  Bool.pick(F64, turn, F64.mul(sg(ccw), Bool.pick(F64, F64.is_lt(1.0e-12f64, t), t, F64.add(t, F64.mul(2.0f64, KSF.pi())))), 0.0f64)

def turns(ps: List<&2, Pi>, +s: F64) -> F64:
  match ps:
    case []: s
    case +p <> t: turns(t, F64.add(s, arc_turn(p)))

def pi_back(p: Pi) -> Pi:
  Pi{ok, ei, a, b, turn, c, r, ccw, +da, +db, wa, wb, hi} = p
  Pi{ok, ei, b, a, turn, c, r, Bool.not(ccw), mul2(F64.neg(1.0f64), db), mul2(F64.neg(1.0f64), da), wb, wa, hi}

def pis_back(ps: List<&2, Pi>, +acc: List<&2, Pi>) -> List<&2, Pi>:
  match ps:
    case []: acc
    case +p <> t: pis_back(t, pi_back(p) <> acc)

def seg_of(p: Pi) -> F.Seg:
  Pi{ok, ei, a, +b, +turn, +c, +r, +ccw, da, db, wa, wb, hi} = p
  Bool.pick(F.Seg, turn, F.S_arc{X.X_k{vx(c)}, X.X_k{vy(c)}, X.X_k{r}, X.X_k{vx(b)}, X.X_k{vy(b)}, ccw}, F.S_line{X.X_k{vx(b)}, X.X_k{vy(b)}})

def segs_of(ps: List<&2, Pi>) -> List<&2, F.Seg>:
  match ps:
    case []: []
    case +p <> t: seg_of(p) <> segs_of(t)

def ln_to(+p: V.Vec2) -> F.Seg:
  F.S_line{X.X_k{vx(p)}, X.X_k{vy(p)}}

def tail1(ps: List<&2, F.Seg>, +on: Bool) -> List<&2, F.Seg>:
  match ps:
    case []: []
    case +p <> +t: Bool.pick(List<&2, F.Seg>, on, t, p <> t)

def lead(+p: Pi, +pad: F64) -> V.Vec2:
  add2(pi_a(p), F64.neg(pad), pi_da(p))

def open_path(+ps: List<&2, Pi>, +p0: F64, +p1: F64) -> F.Loop:
  +h = first_pi(ps, pi0())
  +l = last_pi(ps, pi0())
  +s = lead(h, p0)
  +e = add2(pi_b(l), p1, pi_db(l))
  +pre = Bool.pick(List<&2, F.Seg>, Bool.and(F64.is_lt(0.0f64, p0), pi_turn(h)), [ln_to(pi_a(h))], [])
  +mid = List.reverse(&2, F.Seg, tail1(List.reverse(&2, F.Seg, segs_of(ps)), Bool.and(F64.is_lt(0.0f64, p1), Bool.not(pi_turn(l)))))
  +post = Bool.pick(List<&2, F.Seg>, F64.is_lt(0.0f64, p1), [ln_to(e)], [])
  F.L_open{X.X_k{vx(s)}, X.X_k{vy(s)}, List.append(&2, F.Seg, pre, List.append(&2, F.Seg, mid, post))}

def shut_path(+ps: List<&2, Pi>) -> F.Loop:
  +s = pi_a(first_pi(ps, pi0()))
  F.L_path{X.X_k{vx(s)}, X.X_k{vy(s)}, segs_of(ps)}

type Cs is Data:
  Cs{ a: V.Vec2, b: V.Vec2, c: V.Vec2, r: F64 }

def cs_of(+w: V.Vec2, +z: F64, +fl: Bool) -> Cs:
  +s = Bool.pick(F64, fl, F64.div(F64.mul(z, F64.add(1.0f64, vx(w))), F64.abs(vy(w))), z)
  Cs{v2(s, 0.0f64), mul2(s, w), v2(s, F64.mul(sg(F64.is_lt(0.0f64, vy(w))), z)), z}

def cs_len(c: Cs) -> F64:
  Cs{a, b, c1, r} = c
  vx(a)

def flip(+k: F64, +p: V.Vec2) -> V.Vec2:
  v2(F64.mul(k, vx(p)), vy(p))

def area5(+a: V.Vec2, +b: V.Vec2, +c: V.Vec2, +d: V.Vec2, +e: V.Vec2) -> F64:
  F64.add(F64.add(crs2(sub2(b, a), sub2(c, a)), crs2(sub2(c, a), sub2(d, a))), crs2(sub2(d, a), sub2(e, a)))

def last_seg(+fl: Bool, +from: V.Vec2, +to: V.Vec2, +c: V.Vec2, +r: F64) -> F.Seg:
  Bool.pick(F.Seg, fl, F.S_arc{X.X_k{vx(c)}, X.X_k{vy(c)}, X.X_k{r}, X.X_k{vx(to)}, X.X_k{vy(to)}, F64.is_lt(0.0f64, crs2(sub2(from, c), sub2(to, c)))}, ln_to(to))

def ring5(+fwd: Bool, +fl: Bool, +b: V.Vec2, +b1: V.Vec2, +o: V.Vec2, +a1: V.Vec2, +a: V.Vec2, +c: V.Vec2, +r: F64) -> F.Loop:
  Bool.pick(F.Loop, fwd,
    F.L_path{X.X_k{vx(b)}, X.X_k{vy(b)}, [ln_to(b1), ln_to(o), ln_to(a1), ln_to(a), last_seg(fl, a, b, c, r)]},
    F.L_path{X.X_k{vx(a)}, X.X_k{vy(a)}, [ln_to(a1), ln_to(o), ln_to(b1), ln_to(b), last_seg(fl, b, a, c, r)]})

def prof_of(cs: Cs, +w: V.Vec2, +cvx: Bool, +fl: Bool, +k: F64, +e: F64) -> F.Loop:
  Cs{+a, +b, +c, +r} = cs
  +o = mul2(F64.neg(F64.div(e, F64.abs(vy(w)))), add2(w, 1.0f64, v2(1.0f64, 0.0f64)))
  +n = v2(vy(w), F64.neg(vx(w)))
  +b1 = flip(k, add2(b, F64.mul(sg(cvx), e), n))
  +a1 = flip(k, add2(a, F64.mul(sg(cvx), e), v2(0.0f64, 1.0f64)))
  +a2 = flip(k, a)
  +b2 = flip(k, b)
  +o2 = flip(k, o)
  ring5(F64.is_lt(0.0f64, area5(b2, b1, o2, a1, a2)), fl, b2, b1, o2, a1, a2, flip(k, c), r)

def hi_min(ps: List<&2, Pi>, +m: F64) -> F64:
  match ps:
    case []: m
    case +p <> t: hi_min(t, F64.min(m, F64.div(pi_hi(p), F64.abs(vy(pi_wa(p))))))

def tight(ps: List<&2, Pi>, +left: Bool, +m: F64) -> F64:
  match ps:
    case []: m
    case +p <> t:
      Pi{ok, ei, a, b, +turn, c, +r, +ccw, da, db, wa, wb, hi} = p
      tight(t, left, Bool.pick(F64, Bool.and(turn, Bool.not(Bool.xor(ccw, left))), F64.min(m, r), m))

def on_arc(+p: Pi, +q: V.Vec2) -> Bool:
  Pi{ok, ei, +a, +b, turn, +c, r, +ccw, +da, +db, wa, wb, hi} = p
  +u = sub2(a, c)
  +t = KSF.fatan2(F64.mul(sg(ccw), crs2(u, sub2(q, c))), dot2(u, sub2(q, c)))
  +s = Bool.pick(F64, F64.is_lt(t, 0.0f64), F64.add(t, F64.mul(2.0f64, KSF.pi())), t)
  F64.is_le(s, F64.abs(arc_turn(Pi{True{}, 0n, a, b, True{}, c, 1.0f64, ccw, da, db, da, db, 0.0f64})))

def seg_far(+q: V.Vec2, +a: V.Vec2, +b: V.Vec2) -> F64:
  +d = sub2(b, a)
  +t = F64.max(0.0f64, F64.min(1.0f64, F64.div(dot2(sub2(q, a), d), F64.max(dot2(d, d), 1.0e-300f64))))
  len2(sub2(q, add2(a, t, d)))

def pi_far(+p: Pi, +q: V.Vec2) -> F64:
  Pi{ok, ei, +a, +b, +turn, +c, +r, ccw, da, db, wa, wb, hi} = p
  Bool.pick(F64, turn, Bool.pick(F64, on_arc(p, q), F64.abs(F64.sub(len2(sub2(q, c)), r)), F64.min(len2(sub2(q, a)), len2(sub2(q, b)))), seg_far(q, a, b))

def pis_far(ps: List<&2, Pi>, +q: V.Vec2, +m: F64) -> F64:
  match ps:
    case []: m
    case +p <> t: pis_far(t, q, F64.min(m, pi_far(p, q)))

def pi_at(p: Pi, +s: F64) -> V.Vec2:
  Pi{ok, +ei, +a, +b, +turn, +c, +r, +ccw, +da, +db, wa, wb, hi} = p
  +t = F64.mul(s, arc_turn(Pi{True{}, 0n, a, b, turn, c, r, ccw, da, db, da, db, 0.0f64}))
  +u = sub2(a, c)
  Bool.pick(V.Vec2, turn, add2(add2(c, KSF.fcos(t), u), KSF.fsin(t), v2(F64.neg(vy(u)), vx(u))), add2(a, s, sub2(b, a)))

def walk_far(n: Nat, +p: Pi, +ch: List<&2, Pi>, +m: F64) -> F64:
  match n:
    case 0n: m
    case 1n+(+k): walk_far(k, p, ch, pis_far(ch, pi_at(p, F64.div(U64.to_f64(U64.from_nat(k)), 32.0f64)), m))

def others_far(ps: List<&2, Pi>, +ch: List<&2, Pi>, +m: F64) -> F64:
  match ps:
    case []: m
    case +p <> t: others_far(t, ch, walk_far(33n, p, ch, m))

def heads_far(ps: List<&2, Pi>, +ch: List<&2, Pi>, +m: F64) -> F64:
  match ps:
    case []: m
    case +p <> t: heads_far(t, ch, pis_far(ch, pi_a(p), m))

def tail_pis(ps: List<&2, Pi>) -> List<&2, Pi>:
  match ps:
    case []: []
    case p <> t: t

def sp_hit(s: Sp) -> Bool:
  Sp{hit, pre, post} = s
  hit

def own_far(own: Bool, +l: List<&2, Pi>, +ch: List<&2, Pi>, +m: F64) -> F64:
  match own:
    case True{}: m
    case False{}: others_far(l, ch, m)

def loops_far(ls: List<&2, List<&2, Pi>>, +ei: Nat, +ch: List<&2, Pi>, +m: F64) -> F64:
  match ls:
    case []: m
    case +l <> t: loops_far(t, ei, ch, own_far(sp_hit(cut_at(l, ei, [])), l, ch, m))

def loop_with(ls: List<&2, List<&2, Pi>>, +ei: Nat) -> List<&2, Pi>:
  match ls:
    case []: []
    case +l <> t:
      +s = cut_at(l, ei, [])
      Bool.pick(List<&2, Pi>, sp_hit(s), spun(s), loop_with(t, ei))

def inside(+fds: List<&2, SO.Fd>, +p: V.Point) -> Bool:
  U64.is_eq(SO.classify(fds, p), 1u64)

def spot(+f: ED.EFr, +p: V.Vec2, +z: F64) -> V.Point:
  ED.pmove(ED.pmove(ED.pmove(ED.efr_o(f), vx(p), ED.efr_u(f)), vy(p), ED.efr_w(f)), z, ED.efr_n(f))

def pad_at(+fds: List<&2, SO.Fd>, +f: ED.EFr, +cvx: Bool, +p: V.Vec2, +d: V.Vec2, +w: V.Vec2, +t: F64, +k: F64) -> Pd:
  +c = F64.mul(k, crs2(d, w))
  +left = F64.is_lt(1.0e-6f64, KSF.fatan2(c, dot2(d, w)))
  +past = F64.mul(t, Bool.pick(F64, left, F64.max(0.0f64, F64.div(dot2(d, w), F64.max(c, 1.0e-6f64))), 0.0f64))
  +eps = F64.mul(0.05f64, t)
  +q = add2(p, eps, d)
  +stop = Bool.or(inside(fds, spot(f, q, eps)), inside(fds, spot(f, add2(q, F64.mul(k, eps), v2(vy(d), F64.neg(vx(d)))), F64.neg(eps))))
  +open = Bool.and(cvx, Bool.and(left, Bool.not(stop)))
  Pd{Bool.not(Bool.and(Bool.and(cvx, stop), F64.is_lt(F64.mul(1.0e-6f64, t), past))), F64.add(past, Bool.pick(F64, open, F64.mul(0.25f64, t), 0.0f64))}

def rm_bad(+code: U64, +lim: F64) -> Rm:
  +z = {X.X_k{0.0f64} : X.Xp}
  Rm{code, lim, True{}, False{}, ED.EFr{False{}, V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Dr{1.0f64, 0.0f64, 0.0f64}, V.Dr{0.0f64, 1.0f64, 0.0f64}, V.Dr{0.0f64, 0.0f64, 1.0f64}}, F.L_circ{z, z, z}, F.L_circ{z, z, z}}

def rm_ends(a: Pd, b: Pd, +f: ED.EFr, +cvx: Bool, +ps: List<&2, Pi>, +prof: F.Loop) -> Rm:
  Pd{+oka, +la} = a
  Pd{+okb, +lb} = b
  Bool.pick(Rm, Bool.and(oka, okb), Rm{0u64, 0.0f64, cvx, False{}, f, open_path(ps, la, lb), prof}, rm_bad(10u64, 0.0f64))

def rm_open(+br: Ty.Brep, +f: ED.EFr, +cvx: Bool, +ps: List<&2, Pi>, +pre: V.Vec2, +nxt: V.Vec2, +t: F64, +prof: F.Loop) -> Rm:
  +fds = SO.fds_of(br)
  +h = first_pi(ps, pi0())
  +l = last_pi(ps, pi0())
  +m = F64.neg(1.0f64)
  rm_ends(pad_at(fds, f, cvx, pi_a(h), mul2(m, pi_da(h)), mul2(m, pre), t, m), pad_at(fds, f, cvx, pi_b(l), pi_db(l), nxt, t, 1.0f64), f, cvx, ps, prof)

def rm_shut(back: Bool, +f: ED.EFr, +cvx: Bool, +ps: List<&2, Pi>, +cs: Cs, +w: V.Vec2, +fl: Bool, +e: F64) -> Rm:
  match back:
    case True{}: Rm{0u64, 0.0f64, cvx, True{}, f, shut_path(pis_back(ps, [])), prof_of(cs, w, cvx, fl, 1.0f64, e)}
    case False{}: Rm{0u64, 0.0f64, cvx, True{}, f, shut_path(ps), prof_of(cs, w, cvx, fl, F64.neg(1.0f64), e)}

def rm_way(shut: Bool, +br: Ty.Brep, +f: ED.EFr, +cvx: Bool, +ps: List<&2, Pi>, +pre: V.Vec2, +nxt: V.Vec2, +cs: Cs, +w: V.Vec2, +fl: Bool, +e: F64) -> Rm:
  match shut:
    case True{}: rm_shut(F64.is_lt(turns(ps, 0.0f64), 0.0f64), f, cvx, ps, cs, w, fl, e)
    case False{}: rm_open(br, f, cvx, ps, pre, nxt, cs_len(cs), prof_of(cs, w, cvx, fl, F64.neg(1.0f64), e))

def rm_go(+shut: Bool, +br: Ty.Brep, +f: ED.EFr, +cvx: Bool, +ps: List<&2, Pi>, +pre: V.Vec2, +nxt: V.Vec2, +cs: Cs, +w: V.Vec2, +fl: Bool) -> Rm:
  rm_way(shut, br, f, cvx, ps, pre, nxt, cs, w, fl, F64.min(F64.min(F64.mul(0.1f64, cs_len(cs)), 0.2f64), F64.mul(0.4f64, tight(ps, False{}, 1.0e6f64))))

def rm_fit(ok: U64, +lim: F64, +br: Ty.Brep, +f: ED.EFr, +cvx: Bool, +shut: Bool, +ps: List<&2, Pi>, +pre: V.Vec2, +nxt: V.Vec2, +cs: Cs, +w: V.Vec2, +fl: Bool) -> Rm:
  match ok:
    case 0u64: rm_go(shut, br, f, cvx, ps, pre, nxt, cs, w, fl)
    case +c: rm_bad(c, lim)

def rm_size(solo: Bool, +br: Ty.Brep, +f: ED.EFr, +ls: List<&2, List<&2, Pi>>, +ei: Nat, +shut: Bool, +ps: List<&2, Pi>, +pre: V.Vec2, +nxt: V.Vec2, +off: List<&2, Pi>, +z: F64, +fl: Bool) -> Rm:
  match solo:
    case True{}: rm_bad(9u64, 0.0f64)
    case False{}:
      +w = pi_wa(first_pi(ps, pi0()))
      +cs = cs_of(w, z, fl)
      +s = cs_len(cs)
      +cvx = F64.is_lt(vy(w), 0.0f64)
      +near = tight(ps, True{}, 1.0e30f64)
      +tall = hi_min(ps, 1.0e30f64)
      +gap = loops_far(ls, ei, ps, heads_far(tail_pis(List.reverse(&2, Pi, off)), ps, 1.0e30f64))
      +code = Bool.pick(U64, Bool.and(Bool.not(fl), Bool.not(cvx)), 12u64, Bool.pick(U64, F64.is_le(near, s), 13u64,
        Bool.pick(U64, F64.is_lt(tall, F64.mul(F64.mul(s, F64.abs(vy(w))), 0.999999999f64)), 7u64, Bool.pick(U64, F64.is_le(gap, s), 8u64, 0u64))))
      +lim = Bool.pick(F64, U64.is_eq(code, 13u64), F64.mul(0.99f64, near), Bool.pick(F64, U64.is_eq(code, 7u64), F64.div(tall, F64.abs(vy(w))), F64.mul(0.99f64, gap)))
      rm_fit(code, F64.div(F64.mul(lim, z), s), br, f, cvx, shut, ps, pre, nxt, cs, w, fl)

def rm_ch(c: Ch, +br: Ty.Brep, +f: ED.EFr, +ls: List<&2, List<&2, Pi>>, +ei: Nat, +z: F64, +fl: Bool) -> Rm:
  Ch{+shut, +ps, +pre, +nxt, +off} = c
  rm_size(Bool.and(Nat.is_eq(List.length(&2, Pi, ps), 1n), Bool.or(shut, Bool.not(pi_turn(first_pi(ps, pi0()))))), br, f, ls, ei, shut, ps, pre, nxt, off, z, fl)

def rm_lp(ok: Bool, +br: Ty.Brep, +f: ED.EFr, +ls: List<&2, List<&2, Pi>>, +lp: List<&2, Pi>, +ei: Nat, +z: F64, +fl: Bool) -> Rm:
  match ok:
    case False{}: rm_bad(4u64, 0.0f64)
    case True{}: rm_ch(ch_of(lp), br, f, ls, ei, z, fl)

def rm_ls(+br: Ty.Brep, +f: ED.EFr, +ls: List<&2, List<&2, Pi>>, +ei: Nat, +z: F64, +fl: Bool) -> Rm:
  +lp = loop_with(ls, ei)
  rm_lp(pi_ok(first_pi(lp, pi0())), br, f, ls, lp, ei, z, fl)

def on_axis(+f: ED.EFr, +s: KSF.SF) -> ED.EFr:
  +n = ED.efr_n(f)
  +o = KSF.sf_o(s)
  ED.EFr{ED.efr_ok(f), ED.pmove(o, ED.ddot(ED.vsub(ED.efr_o(f), o), n), n), ED.efr_u(f), ED.efr_w(f), n}

def centred(+f: ED.EFr, +s: KSF.SF) -> ED.EFr:
  Bool.pick(ED.EFr, Bool.and(Bool.not(U64.is_eq(KSF.sf_kind(s), KSF.k_plane())), straight(s, ED.efr_n(f))), on_axis(f, s), f)

def rm_face(ok: Bool, +br: Ty.Brep, +x: Cx, +fi: Nat, +wi: Nat, +ei: Nat, +z: F64, +fl: Bool) -> Rm:
  match ok:
    case False{}: rm_bad(3u64, 0.0f64)
    case True{}:
      +f = centred(flat_fr(ED.fa_out_n(face_at(x, fi))), KSF.sf_of(Ty.fa_surf(face_at(x, wi))))
      rm_ls(br, f, lps_of(Ty.fa_loops(face_at(x, fi)), x, f, fi), ei, z, fl)

def rm_hit(h: Hit, +br: Ty.Brep, +z: F64, +fl: Bool) -> Rm:
  Hit{+code, +ei, +f1, +f2} = h
  match code:
    case 0u64:
      +x = cx_of(br)
      +p1 = ED.efr_ok(ED.fa_out_n(face_at(x, f1)))
      rm_face(Bool.or(p1, ED.efr_ok(ED.fa_out_n(face_at(x, f2)))), br, x, Bool.pick(Nat, p1, f1, f2), Bool.pick(Nat, p1, f2, f1), ei, z, fl)
    case +c: rm_bad(c, 0.0f64)

def hit_ef(x: ED.EF2, +d: U64, +ei: Nat) -> Hit:
  ED.EF2{n, +a, +b} = x
  Hit{0u64, ei, Bool.pick(Nat, U64.is_eq(d, 2u64), b, a), Bool.pick(Nat, U64.is_eq(d, 2u64), a, b)}

def hit_split(+br: Ty.Brep, +fns: List<&2, BD.Fn>, +ne: Nat, +n1: String, +n2: String) -> Hit:
  +adj = ED.adj_of(br)
  +tb = ED.fns_tb_of(fns)
  +nf = List.length(&2, BD.Fn, fns)
  +ei = ED.split_edge_zz(ne, False{}, 0n, adj, tb, nf, n1, n2)
  +x = B.tb_get(ED.EF2, adj, U32.from_nat(ei))
  Bool.pick(Hit, Nat.is_lt(ei, ne), hit_ef(x, ED.piece_pair_match(x, tb, nf, n1, n2), ei), Hit{2u64, 0n, 0n, 0n})

def hit_go(both: Bool, +br: Ty.Brep, +fns: List<&2, BD.Fn>, +ne: Nat, +f1: Nat, +f2: Nat, +n1: String, +n2: String) -> Hit:
  match both:
    case True{}:
      +ei = ED.shared_edge_zz(ne, False{}, 0n, ED.adj_of(br), f1, f2)
      Bool.pick(Hit, Nat.is_lt(ei, ne), Hit{0u64, ei, f1, f2}, Hit{2u64, 0n, 0n, 0n})
    case False{}:
      Bool.pick(Hit, Bool.and(ED.fn_has_piece(fns, n1), ED.fn_has_piece(fns, n2)), hit_split(br, fns, ne, n1, n2), Hit{1u64, 0n, 0n, 0n})

def hit_of(+br: Ty.Brep, +fns: List<&2, BD.Fn>, +n1: String, +n2: String) -> Hit:
  +nf = List.length(&2, BD.Fn, fns)
  +f1 = ED.fn_find(fns, n1)
  +f2 = ED.fn_find(fns, n2)
  hit_go(Bool.and(Nat.is_lt(f1, nf), Nat.is_lt(f2, nf)), br, fns, List.length(&2, Ty.Edge, Ty.brep_es(br)), f1, f2, n1, n2)

def rim(+br: Ty.Brep, +fns: List<&2, BD.Fn>, +n1: String, +n2: String, +z: F64, +fl: Bool) -> Rm:
  rm_hit(hit_of(br, fns, n1, n2), br, z, fl)
