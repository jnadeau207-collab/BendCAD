import Base
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c04/types.bend as Ty
import ../c06/model.bend as M
import ../c06/xp.bend as X
import ../c06/sx.bend as S
import ../k1/sf.bend as KS
import ./std.bend as SD
import ./thr.bend as KT
import ./mat.bend as KM
import ./kstd.bend as KSD
import ../base/num.bend as NU
import ../c07/sol.bend as SO
import ../c11/qinterf.bend as QI

type Sw is Data:
  Sw{ ok: Bool, sz: String, l: F64 }

def sw_go(fuel: Nat, o: M.Op, +ns: List<&2, M.Node>, +e: X.Env) -> Sw:
  match fuel:
    case 0n: Sw{False{}, "", 0.0f64}
    case 1n+k:
      match o:
        case M.O_screw{std, +sz, +l, thr}: Sw{True{}, sz, X.xp_ev(l, e)}
        case M.O_move{+base, tx, ty, tz, q}: sw_go(k, M.nd_op(ns, base), ns, e)
        case M.O_rot{+base, ax, deg}: sw_go(k, M.nd_op(ns, base), ns, e)
        case _: Sw{False{}, "", 0.0f64}

def sw_ok(+s: Sw) -> Bool:
  Sw{+ok, sz, l} = s
  ok

def sw_sz(+s: Sw) -> String:
  Sw{ok, +sz, l} = s
  sz

def sw_l(+s: Sw) -> F64:
  Sw{ok, sz, +l} = s
  l

type It is Data:
  It{ ok: Bool, nd: U64, what: String, lo: F64, hi: F64, mod: Bool }

def it_none() -> It:
  It{False{}, 0u64, "", 0.0f64, 0.0f64, False{}}

def it_ok(+t: It) -> Bool:
  It{+ok, nd, what, lo, hi, mod} = t
  ok

def it_nd(+t: It) -> U64:
  It{ok, +nd, what, lo, hi, mod} = t
  nd

def it_what(+t: It) -> String:
  It{ok, nd, +what, lo, hi, mod} = t
  what

def it_lo(+t: It) -> F64:
  It{ok, nd, what, +lo, hi, mod} = t
  lo

def it_hi(+t: It) -> F64:
  It{ok, nd, what, lo, +hi, mod} = t
  hi

def it_mod(+t: It) -> Bool:
  It{ok, nd, what, lo, hi, +mod} = t
  mod

def ov(+lo: F64, +hi: F64, +l: F64) -> F64:
  F64.max(0.0f64, F64.sub(F64.min(hi, l), F64.max(lo, 0.0f64)))

def it_best(+a: It, +b: It, +l: F64) -> It:
  Bool.pick(It, Bool.and(it_ok(b), Bool.or(Bool.not(it_ok(a)), F64.is_lt(ov(it_lo(a), it_hi(a), l), ov(it_lo(b), it_hi(b), l)))), b, a)

def at_t(+p: V.Point, +o: V.Point, +d: V.Dir) -> F64:
  KS.dot(KS.psub(p, o), d)

def coax_w(+ow: V.Point, +aw: V.Dir, +o: V.Point, +d: V.Dir) -> Bool:
  Bool.and(F64.is_lt(KS.dlen(KS.cross(aw, d)), 1.0e-6f64), F64.is_lt(KS.dlen(KS.cross(KS.psub(o, ow), aw)), 1.0e-4f64))

def z_pt(+tg: KT.TG, +z: F64) -> V.Point:
  KS.padd(KT.tg_o(tg), F64.sub(z, KS.dot(KS.psub(KT.tg_o(tg), V.Pt{0.0f64, 0.0f64, 0.0f64}), KT.tg_ax(tg))), KT.tg_ax(tg))

def same_size(+a: String, +b: String) -> Bool:
  String.eq(KT.ds_name(KT.desig(a)), KT.ds_name(KT.desig(b)))

def th_it(+th: M.Thr, +b: M.Body, +o: V.Point, +d: V.Dir, +sz: String) -> It:
  +tg = KT.tg_named(b, KT.th_face(th))
  +pl = M.bd_pl(b)
  +z = KT.th_z(th)
  +t0 = at_t(M.pl_pt(z_pt(tg, V.v2_x(z)), pl), o, d)
  +t1 = at_t(M.pl_pt(z_pt(tg, V.v2_y(z)), pl), o, d)
  It{Bool.and(Bool.and(KT.tg_ok(tg), KT.tg_inner(tg)), Bool.and(same_size(KT.th_d(th), sz), coax_w(M.pl_pt(KT.tg_o(tg), pl), M.pl_dir(KT.tg_ax(tg), pl), o, d))),
    KT.th_node(th), KT.ds_name(KT.desig(KT.th_d(th))) ++ " " ++ KT.th_c(th) ++ " (thread " ++ KT.th_name(th) ++ ")", F64.min(t0, t1), F64.max(t0, t1), False{}}

def ths_it(ts: List<&2, M.Thr>, +n: U64, +b: M.Body, +o: V.Point, +d: V.Dir, +sz: String, +l: F64, +acc: It) -> It:
  match ts:
    case []: acc
    case +h <> t: ths_it(t, n, b, o, d, sz, l, Bool.pick(It, U64.is_eq(KT.th_node(h), n), it_best(acc, th_it(h, b, o, d, sz), l), acc))

def cf_hit(h: KSD.Cf, +r: F64) -> Bool:
  KSD.Cf{+c, +rr, o, nm, +lo, +hi} = h
  Bool.and(Bool.not(c), KSD.near(rr, r))

def cf_rng(h: KSD.Cf) -> V.Vec2:
  KSD.Cf{+c, +rr, o, nm, +lo, +hi} = h
  V.V2{lo, hi}

def cyl_span_zz(xs: List<&2, KSD.Cf>, done: Bool, +acc: V.Vec2, +r: F64) -> V.Vec2:
  match xs:
    case []: acc
    case +h <> t:
      match done:
        case True{}: acc
        case False{}:
          +hit = cf_hit(h, r)
          cyl_span_zz(t, hit, Bool.pick(V.Vec2, hit, cf_rng(h), acc), r)

def cyl_span(xs: List<&2, KSD.Cf>, +r: F64) -> V.Vec2:
  cyl_span_zz(xs, False{}, V.V2{1.0e300f64, F64.neg(1.0e300f64)}, r)

def hx_span_m(m: Maybe<&2, KSD.Hf>) -> V.Vec2:
  match m:
    case None{}: V.V2{1.0e300f64, F64.neg(1.0e300f64)}
    case Some{+h}: V.V2{F64.min(KSD.hf_lo(h), KSD.hf_hi(h)), F64.max(KSD.hf_lo(h), KSD.hf_hi(h))}

def en_span(ismod: Bool, +b: M.Body, +a: KSD.Ax, +rb: F64) -> V.Vec2:
  match ismod:
    case True{}: hx_span_m(KSD.hf_band(KSD.hfs(b, a), rb))
    case False{}: cyl_span(KSD.cfs(b, a), rb)

def en_it(+en: KSD.Ent, +b: M.Body, +o: V.Point, +d: V.Dir, +sz: String, +pn: U64) -> It:
  KSD.Ent{nd, i, +k, +h, +a, +rb, std, g} = en
  M.Hs{kk, +hsz, +cls, x, y, r} = h
  +sp = en_span(U64.is_eq(k, 5u64), b, KSD.Ax{o, M.dneg(d)}, rb)
  It{Bool.and(Bool.or(U64.is_eq(k, 4u64), U64.is_eq(k, 5u64)), Bool.and(same_size(hsz, sz), coax_w(KSD.ax_p(a), KSD.ax_n(a), o, d))),
    pn, KT.ds_name(KT.desig(hsz)) ++ " " ++ M.hs_cls(cls) ++ Bool.pick(String, U64.is_eq(k, 5u64), " (modelled tapped hole)", " (tapped hole)"),
    V.v2_x(sp), V.v2_y(sp), U64.is_eq(k, 5u64)}

def ens_it(es: List<&2, KSD.Ent>, +b: M.Body, +o: V.Point, +d: V.Dir, +sz: String, +l: F64, +pn: U64, +acc: It) -> It:
  match es:
    case []: acc
    case +h <> t: ens_it(t, b, o, d, sz, l, pn, it_best(acc, en_it(h, b, o, d, sz, pn), l))

def has_pre_zz(ps: List<&2, String>, zz: Bool, +s: String) -> Bool:
  match ps:
    case []: zz
    case +h <> t:
      match zz:
        case True{}: True{}
        case False{}: has_pre_zz(t, String.starts_with(s, h), s)

def has_pre(+s: String, +ps: List<&2, String>) -> Bool:
  has_pre_zz(ps, False{}, s)

def fam(+g: String) -> U64:
  Bool.pick(U64, has_pre(g, ["EN AW", "AW-", "1050", "2024", "5083", "5754", "6060", "6061", "6063", "6082", "7020", "7075", "AlMg", "AlSi", "AlCu", "AlZn"]), 2u64,
    Bool.pick(U64, has_pre(g, ["S235", "S275", "S355", "E295", "E335", "C15", "C22", "C35", "C45", "C60", "11SMn", "16MnCr5", "34CrNiMo6", "42CrMo4", "1.0", "1.1", "1.4", "1.5", "1.6", "1.7", "1.8", "AISI", "SAE", "304", "316", "1018", "1045", "4140"]), 1u64, 0u64))

def mat_g(m: Maybe<&2, M.Grade>) -> String:
  match m:
    case None{}: ""
    case Some{+g}:
      M.Gr{nd, +grade, rho, cte, e, nu} = g
      grade

type Ck is Data:
  Ck{ st: Nat, s: String }

def ck_st(+c: Ck) -> Nat:
  Ck{+st, s} = c
  st

def ck_s(+c: Ck) -> String:
  Ck{st, +s} = c
  s

def st_s(+k: Nat) -> String:
  Bool.pick(String, Nat.is_eq(k, 0n), "pass", Bool.pick(String, Nat.is_eq(k, 1n), "not-analyzed", "fail"))

def th_req(+g: String, +d: F64, +eng: F64, +what: String, +nd: U64) -> Ck:
  +f = fam(g)
  +req = F64.mul(d, Bool.pick(F64, U64.is_eq(f, 2u64), 2.0f64, 1.0f64))
  +st = Bool.pick(Nat, U64.is_eq(f, 0u64), 1n, Bool.pick(Nat, F64.is_le(F64.sub(req, 1.0e-9f64), eng), 0n, 2n))
  Ck{st, "fasten thread into " ++ what ++ " node " ++ U64.show(nd) ++ ": engaged=" ++ KSD.n_s(eng) ++
    Bool.pick(String, U64.is_eq(f, 0u64),
      Bool.pick(String, String.is_empty(g), " required=unknown: no material is declared on node " ++ U64.show(nd),
        " required=unknown: " ++ g ++ " is not a steel or aluminium designation the rule covers") ++ " (the Nord-Lock rule covers steel, 1 x d, and aluminium, 2 x d)",
      " required=" ++ KSD.n_s(req) ++ Bool.pick(String, U64.is_eq(f, 2u64), " (2 x d in aluminium, ", " (1 x d in steel, ") ++ g ++ " by designation; Nord-Lock 2015)") ++
    " status=" ++ st_s(st) ++ "\n"}

def th_ck(+t: It, +ms: List<&2, M.Grade>, +nds: List<&2, M.Node>, +d: F64, +tl: F64, +sz: String) -> Ck:
  Bool.pick(Ck, Bool.not(it_ok(t)), Ck{2n, "fasten thread: no internal " ++ KT.ds_name(KT.desig(sz)) ++ " thread in the listed parts is coaxial with the screw status=fail\n"},
    th_req(mat_g(KM.mat_of(ms, nds, it_nd(t))), d, ov(it_lo(t), it_hi(t), tl), it_what(t), it_nd(t)))

type Pl2 is Data:
  Pl2{ seat: Bool, cut: F64, below: F64 }

def pl_go(xs: List<&2, KSD.Pf>, +o: V.Point, +d: V.Dir, +l: F64, +h: F64, +acc: Pl2) -> Pl2:
  match xs:
    case []: acc
    case +x <> t:
      KSD.Pf{+po, +n, ls} = x
      Pl2{+seat, +cut, +below} = acc
      +par = F64.is_lt(KS.dlen(KS.cross(n, d)), 1.0e-6f64)
      +tz = at_t(po, o, d)
      pl_go(t, o, d, l, h, Pl2{Bool.or(seat, Bool.and(par, F64.is_lt(F64.abs(F64.sub(tz, l)), 1.0e-6f64))),
        Bool.pick(F64, Bool.and(par, Bool.and(F64.is_lt(F64.add(l, 1.0e-6f64), tz), F64.is_lt(tz, F64.sub(h, 1.0e-6f64)))), F64.max(cut, F64.sub(tz, l)), cut),
        Bool.pick(F64, Bool.and(par, F64.is_lt(tz, F64.sub(l, 1.0e-6f64))), F64.max(below, tz), below)})

def pl2_cut(+p: Pl2) -> F64:
  Pl2{seat, +cut, below} = p
  cut

def cy_go(xs: List<&2, KSD.Cf>, +lo: F64, +hi: F64, +acc: F64) -> F64:
  match xs:
    case []: acc
    case +x <> t:
      KSD.Cf{c, +r, o, nm, +clo, +chi} = x
      cy_go(t, lo, hi, Bool.pick(F64, Bool.and(F64.is_lt(clo, F64.sub(hi, 1.0e-6f64)), F64.is_lt(F64.add(lo, 1.0e-6f64), chi)), F64.min(acc, r), acc))

def pts_pl(ns: List<&2, U64>, +cs: List<&2, M.CE>, +acc: List<&2, KSD.Pf>) -> List<&2, KSD.Pf>:
  match ns:
    case []: acc
    case +n <> t:
      +b = M.nr_body(M.ce_r(M.ce_find(cs, n)))
      pts_pl(t, cs, KSD.pfa_go(Ty.brep_fas(M.bd_brep(b)), M.bd_pl(b), acc))

def pts_cy(ns: List<&2, U64>, +cs: List<&2, M.CE>, +o: V.Point, +d: V.Dir, +lo: F64, +hi: F64, +acc: F64) -> F64:
  match ns:
    case []: acc
    case +n <> t: pts_cy(t, cs, o, d, lo, hi, cy_go(KSD.cfs(M.nr_body(M.ce_r(M.ce_find(cs, n))), KSD.Ax{o, M.dneg(d)}), lo, hi, acc))

def cs12() -> List<&2, V.Vec2>:
  [V.V2{1.0f64, 0.0f64}, V.V2{0.8660254037844387f64, 0.5f64}, V.V2{0.5f64, 0.8660254037844387f64}, V.V2{0.0f64, 1.0f64},
   V.V2{F64.neg(0.5f64), 0.8660254037844387f64}, V.V2{F64.neg(0.8660254037844387f64), 0.5f64}, V.V2{F64.neg(1.0f64), 0.0f64}, V.V2{F64.neg(0.8660254037844387f64), F64.neg(0.5f64)},
   V.V2{F64.neg(0.5f64), F64.neg(0.8660254037844387f64)}, V.V2{0.0f64, F64.neg(1.0f64)}, V.V2{0.5f64, F64.neg(0.8660254037844387f64)}, V.V2{0.8660254037844387f64, F64.neg(0.5f64)}]

def ring(cs: List<&2, V.Vec2>, +c: V.Point, +e1: V.Dir, +e2: V.Dir, +r: F64, +acc: List<&2, V.Point>) -> List<&2, V.Point>:
  match cs:
    case []: acc
    case +q <> t: ring(t, c, e1, e2, r, KS.padd(KS.padd(c, F64.mul(r, V.v2_x(q)), e1), F64.mul(r, V.v2_y(q)), e2) <> acc)

def ring_at(+o: V.Point, +d: V.Dir, +r: F64, +t: F64, +acc: List<&2, V.Point>) -> List<&2, V.Point>:
  ring(cs12(), KS.padd(o, t, d), KS.perp_of(d), KS.cross(d, KS.perp_of(d)), r, acc)

def rings(+o: V.Point, +d: V.Dir, +r: F64, +lo: F64, +hi: F64) -> List<&2, V.Point>:
  +w = F64.sub(hi, lo)
  ring_at(o, d, r, F64.add(lo, F64.mul(0.2f64, w)), ring_at(o, d, r, F64.add(lo, F64.mul(0.5f64, w)), ring_at(o, d, r, F64.add(lo, F64.mul(0.8f64, w)), [])))

def in_go(ps: List<&2, V.Point>, +fs: List<&2, SO.Fd>, +pl: M.Pl, +acc: Nat) -> Nat:
  match ps:
    case []: acc
    case +q <> t: in_go(t, fs, pl, Bool.pick(Nat, U64.is_eq(SO.classify(fs, QI.loc_pt(pl, V.pt_x(q), V.pt_y(q), V.pt_z(q))), 1u64), Nat.add(acc, 1n), acc))

def pts_in(ns: List<&2, U64>, +cs: List<&2, M.CE>, +ps: List<&2, V.Point>, +acc: Nat) -> Nat:
  match ns:
    case []: acc
    case +n <> t:
      +b = M.nr_body(M.ce_r(M.ce_find(cs, n)))
      pts_in(t, cs, ps, in_go(ps, SO.fds_of(M.bd_brep(b)), M.bd_pl(b), acc))

def hit_s(+n: Nat, +m: Nat) -> String:
  Bool.pick(String, Nat.is_eq(m, 0n), "", " interference-samples=" ++ Nat.show(n) ++ "/" ++ Nat.show(m))

def hd_ck(+p2: Pl2, +rmin: F64, +dk: F64, +k: F64, +l: F64, +hit: Nat) -> Ck:
  Pl2{+seat, +cut, +below} = p2
  +room = Bool.pick(F64, F64.is_lt(rmin, 1.0e299f64), F64.sub(rmin, F64.mul(0.5f64, dk)), 1.0e300f64)
  +inter = Bool.or(Bool.or(F64.is_lt(room, F64.neg(1.0e-9f64)), F64.is_lt(0.0f64, cut)), Nat.is_lt(0n, hit))
  +st = Bool.pick(Nat, Bool.and(seat, Bool.not(inter)), 0n, 2n)
  Ck{st, "fasten head dk=" ++ KSD.n_s(dk) ++ " k=" ++ KSD.n_s(k) ++ ":" ++
    Bool.pick(String, F64.is_lt(room, 1.0e299f64), " counterbore d=" ++ KSD.n_s(F64.mul(2.0f64, rmin)) ++ " radial-clearance=" ++ KSD.n_s(room), " no bore around the head (seated proud)") ++
    Bool.pick(String, seat, " seat-gap=0", Bool.pick(String, F64.is_lt(0.0f64, cut), " seat-gap=-" ++ KSD.n_s(cut) ++ " (the head cuts into the seat)",
      Bool.pick(String, F64.is_lt(F64.neg(1.0e299f64), below), " seat-gap=" ++ KSD.n_s(F64.sub(l, below)) ++ " (the head is clear of its seat, not tightened)", " seat=missing"))) ++
    hit_s(hit, 36n) ++ " status=" ++ st_s(st) ++ "\n"}

def sh_ck(+rmin: F64, +rc: F64, +lo: F64, +hi: F64, +hit: Nat, +m: Nat) -> Ck:
  +room = F64.sub(rmin, rc)
  +st = Bool.pick(Nat, Bool.or(F64.is_lt(room, F64.neg(1.0e-9f64)), Nat.is_lt(0n, hit)), 2n, 0n)
  Ck{st, "fasten shank d=" ++ KSD.n_s(F64.mul(2.0f64, rc)) ++ " clamp=[" ++ KSD.n_s(lo) ++ ", " ++ KSD.n_s(hi) ++ "]" ++
    Bool.pick(String, F64.is_lt(rmin, 1.0e299f64), " through d=" ++ KSD.n_s(F64.mul(2.0f64, rmin)) ++ " radial-clearance=" ++ KSD.n_s(room), " no bore along the clamp length") ++
    hit_s(hit, m) ++ " status=" ++ st_s(st) ++ "\n"}

def ser_s(+d: F64, +sz: String) -> String:
  +f = SD.fa(sz)
  Bool.pick(String, KSD.near(d, SD.fv(f, 2n)), "fine", Bool.pick(String, KSD.near(d, SD.fv(f, 3n)), "medium", Bool.pick(String, KSD.near(d, SD.fv(f, 4n)), "coarse", "")))

def hl_ck(+rh: F64, +rs: F64, +sz: String) -> Ck:
  +cd = SD.fv(SD.fa(sz), 8n)
  +hb = F64.is_lt(rh, 1.0e299f64)
  +sb = F64.is_lt(rs, 1.0e299f64)
  +cb = Bool.and(hb, KSD.near(F64.mul(2.0f64, rh), cd))
  +cl = ser_s(F64.mul(2.0f64, rs), sz)
  +st = Bool.pick(Nat, Bool.not(sb), 1n, Bool.pick(Nat, Bool.and(Bool.or(Bool.not(hb), cb), Bool.not(String.is_empty(cl))), 0n, 2n))
  Ck{st, "fasten holes" ++
    Bool.pick(String, hb, " counterbore d=" ++ KSD.n_s(F64.mul(2.0f64, rh)) ++ Bool.pick(String, cb, " (DIN 974-1 for ISO 4762 " ++ sz ++ ")", " (DIN 974-1 wants " ++ KSD.n_s(cd) ++ " for ISO 4762 " ++ sz ++ ")"),
      " no counterbore (head seated on the face)") ++
    Bool.pick(String, sb, " clearance d=" ++ KSD.n_s(F64.mul(2.0f64, rs)) ++ Bool.pick(String, String.is_empty(cl), " (not an ISO 273 size for " ++ sz ++ ")", " (ISO 273 " ++ cl ++ ")"),
      " no clearance bore along the clamp length") ++ " status=" ++ st_s(st) ++ "\n"}

def ck_add(+c: Ck, +acc: Ck) -> Ck:
  Ck{+st, +s} = c
  Ck{+ast, +ss} = acc
  Ck{Bool.pick(Nat, Nat.is_lt(ast, st), st, ast), ss ++ s}

def cnt_go(cs: List<&2, Ck>, +k: Nat, +acc: Nat) -> Nat:
  match cs:
    case []: acc
    case +c <> t: cnt_go(t, k, Bool.pick(Nat, Nat.is_eq(ck_st(c), k), Nat.add(acc, 1n), acc))

def ids_s(ns: List<&2, U64>) -> String:
  match ns:
    case []: ""
    case +n <> t: " " ++ U64.show(n) ++ ids_s(t)

def lst_hd(cs: List<&2, Ck>, +i: Nat) -> Ck:
  match cs:
    case []: Ck{0n, ""}
    case +c <> t:
      match i:
        case 0n: c
        case 1n+j: lst_hd(t, j)

type Gp is Data:
  Gp{ ok: Bool, g0: Nat, g1: Nat }

def gp_ph(+ph: Nat, +solid: Bool, +void: Bool) -> Nat:
  Bool.pick(Nat, Nat.is_eq(ph, 0n), Bool.pick(Nat, solid, 1n, 0n),
    Bool.pick(Nat, Nat.is_eq(ph, 1n), Bool.pick(Nat, void, 2n, 1n),
      Bool.pick(Nat, Nat.is_eq(ph, 2n), Bool.pick(Nat, solid, 3n, Bool.pick(Nat, void, 2n, 1n)), 3n)))

def gp_go(xs: List<&2, Nat>, +k: Nat, +ph: Nat, +g0: Nat, +g1: Nat) -> Gp:
  match xs:
    case []: Gp{Nat.is_eq(ph, 3n), g0, g1}
    case +c <> t:
      +void = Nat.is_eq(c, 0n)
      +start = Bool.and(Nat.is_eq(ph, 1n), void)
      +more = Bool.and(Nat.is_eq(ph, 2n), void)
      gp_go(t, Nat.add(k, 1n), gp_ph(ph, Nat.is_eq(c, 12n), void), Bool.pick(Nat, start, k, g0), Bool.pick(Nat, Bool.or(start, more), k, g1))

def st_cnts(n: Nat, +k: Nat, +t0: F64, +dt: F64, +o: V.Point, +d: V.Dir, +r: F64, +fs: List<&2, SO.Fd>, +pl: M.Pl) -> List<&2, Nat>:
  match n:
    case 0n: []
    case 1n+(+m): in_go(ring_at(o, d, r, F64.add(t0, F64.mul(dt, M.n2f(k))), []), fs, pl, 0n) <> st_cnts(m, Nat.add(k, 1n), t0, dt, o, d, r, fs, pl)

type Cz is Data:
  Cz{ ok: Bool, o: V.Point, a: V.Dir, r: F64 }

def cz_no() -> Cz:
  Cz{False{}, V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Dr{0.0f64, 0.0f64, 1.0f64}, 0.0f64}

def cz_ok(+c: Cz) -> Bool:
  Cz{+ok, o, a, r} = c
  ok

def cz_o(+c: Cz) -> V.Point:
  Cz{ok, +o, a, r} = c
  o

def cz_a(+c: Cz) -> V.Dir:
  Cz{ok, o, +a, r} = c
  a

def cz_r(+c: Cz) -> F64:
  Cz{ok, o, a, +r} = c
  r

def cz_coax(+ax: Cz, +ow: V.Point, +aw: V.Dir) -> Bool:
  Bool.or(Bool.not(cz_ok(ax)), Bool.and(F64.is_lt(KS.dlen(KS.cross(aw, cz_a(ax))), 1.0e-6f64), F64.is_lt(KS.dlen(KS.cross(KS.psub(ow, cz_o(ax)), cz_a(ax))), 1.0e-6f64)))

def cz_take(+ok: Bool, +ow: V.Point, +aw: V.Dir, +r: F64, +acc: Cz) -> Cz:
  Bool.pick(Cz, Bool.and(ok, Bool.or(Bool.not(cz_ok(acc)), F64.is_lt(cz_r(acc), r))), Cz{True{}, ow, aw, r}, acc)

def cz_sf(s: G.GVal, +want: Bool, +pl: M.Pl, +d: V.Dir, +ax: Cz, +acc: Cz) -> Cz:
  match s:
    case G.GV_cy{w}:
      G.Cy{+o, +a, +r} = w
      +ow = M.pl_pt(o, pl)
      +aw = KS.dunit(M.pl_dir(a, pl))
      cz_take(Bool.and(Bool.and(want, F64.is_lt(F64.abs(KS.dot(aw, d)), 1.0e-6f64)), cz_coax(ax, ow, aw)), ow, aw, F64.abs(r), acc)
    case _: acc

def cz_go(fas: List<&2, Ty.Face>, +inner: Bool, +pl: M.Pl, +d: V.Dir, +ax: Cz, +acc: Cz) -> Cz:
  match fas:
    case []: acc
    case +fa <> u:
      Ty.Fa{g, +sf, ls, +same, slv, sla} = fa
      cz_go(u, inner, pl, d, ax, cz_sf(sf, Bool.pick(Bool, inner, Bool.not(same), same), pl, d, ax, acc))

def th_d2(+d: F64, +p: F64) -> F64:
  F64.sub(d, F64.mul(0.649519052838329f64, p))

def th_d0(+d: F64, +p: F64) -> F64:
  F64.mul(0.5f64, F64.add(th_d2(d, p), F64.sub(d, F64.mul(1.226869322027955f64, p))))

def fm_k(+d2: F64, +d0: F64, +p: F64, +mug: F64) -> F64:
  F64.mul(F64.mul(1.5f64, F64.div(d2, d0)), F64.add(F64.div(p, F64.mul(3.141592653589793f64, d2)), F64.mul(1.155f64, mug)))

def fm_go(+a0: F64, +k: F64, +nu: F64, +rp: F64) -> F64:
  F64.div(F64.mul(F64.mul(a0, nu), rp), F64.sqrt(F64.add(1.0f64, F64.mul(3.0f64, F64.mul(k, k)))))

def fm_zul(+d: F64, +p: F64, +rp: F64, +mug: F64, +nu: F64) -> F64:
  fm_go(F64.mul(0.7853981633974483f64, F64.mul(th_d0(d, p), th_d0(d, p))), fm_k(th_d2(d, p), th_d0(d, p), p, mug), nu, rp)

def ma_of(+fm: F64, +d: F64, +p: F64, +mug: F64, +muk: F64, +dkm: F64) -> F64:
  F64.mul(fm, F64.add(F64.add(F64.mul(0.16f64, p), F64.mul(F64.mul(0.58f64, th_d2(d, p)), mug)), F64.mul(muk, F64.mul(0.5f64, dkm))))

def row0(rs: List<&2, List<&2, F64>>) -> List<&2, F64>:
  match rs:
    case []: []
    case +r <> t: r

def kn_s(+f: F64) -> String:
  KSD.n_s(F64.div(KS.f_round(F64.mul(f, 100.0f64)), 100000.0f64))

def nm_s(+t: F64) -> String:
  KSD.n_s(F64.div(KS.f_round(F64.mul(t, 100.0f64)), 100000.0f64))

def mpa_s(+x: F64) -> String:
  KSD.n_s(KS.f_round(x))

def cl_pr(+fm: F64, +dk: F64, +dh: F64) -> F64:
  F64.div(fm, F64.mul(0.7853981633974483f64, F64.sub(F64.mul(dk, dk), F64.mul(dh, dh))))

def cl_txt(+g: String, +bore: Cz, +out: Cz, +xs: F64, +g0: F64, +g1: F64, +sz: String, +rp: F64, +fm: F64, +ma: F64, +fmin: F64, +pr: F64, +reh: F64,
    +jaw: F64, +fax: F64, +b: List<&2, F64>) -> String:
  "fasten clamp split part: bore d=" ++ KSD.n_s(F64.mul(2.0f64, cz_r(bore))) ++ " outer d=" ++ KSD.n_s(F64.mul(2.0f64, cz_r(out))) ++ " screw offset=" ++ KSD.n_s(xs) ++
    " gap along the screw=[" ++ KSD.n_s(g0) ++ ", " ++ KSD.n_s(g1) ++ "] | screw ISO 4762 " ++ sz ++ " class 8.8 (the lowest class ISO 4762 admits) Rp0.2=" ++ mpa_s(rp) ++
    " MPa (ISO 898-1); assembly preload FM=" ++ kn_s(fm) ++ " kN at " ++ KSD.n_s(SD.fv_go(b, 4n)) ++ " of Rp0.2 in combined stress (mu_G=" ++ KSD.n_s(SD.fv_go(b, 0n)) ++
    " assumed), tightening torque MA=" ++ nm_s(ma) ++ " N m (mu_K=" ++ KSD.n_s(SD.fv_go(b, 1n)) ++ " assumed); FM,min=" ++ kn_s(fmin) ++ " kN (alpha_A=" ++ KSD.n_s(SD.fv_go(b, 3n)) ++
    " assumed, torque wrench) | head pressure " ++ mpa_s(pr) ++ " MPa against ReH " ++ Bool.pick(String, F64.is_lt(0.0f64, reh), mpa_s(reh) ++ " MPa (" ++ g ++ " +N, EN 10083-2)", "unknown: no strength record for " ++ g) ++
    " | rigid-lever clamp, hinge at the far outer edge: jaw force " ++ kn_s(jaw) ++ " kN, holding axial >= " ++ kn_s(fax) ++ " kN, torque >= " ++ nm_s(F64.mul(fax, cz_r(bore))) ++
    " N m (clamp friction mu=" ++ KSD.n_s(SD.fv_go(b, 2n)) ++ " assumed)"

def cl_ck(+g: String, +bore: Cz, +out: Cz, +xs: F64, +g0: F64, +g1: F64, +sz: String, +dk: F64, +dh: F64) -> Ck:
  +f = SD.fa(sz)
  +b = row0(SD.tab("clamp_basis"))
  +rp = SD.fv_go(SD.row("iso898_1", 8.8f64), 2n)
  +fm = fm_zul(SD.fv(f, 0n), SD.fv(f, 1n), rp, SD.fv_go(b, 0n), SD.fv_go(b, 4n))
  +fmin = F64.div(fm, SD.fv_go(b, 3n))
  +jaw = F64.div(F64.mul(fmin, F64.add(xs, cz_r(out))), cz_r(out))
  +fax = F64.mul(SD.fv_go(b, 2n), F64.mul(2.0f64, jaw))
  +rr = SD.row("c45_normalized", F64.sub(cz_r(out), cz_r(bore)))
  +reh = Bool.pick(F64, Bool.and(String.starts_with(g, "C45"), SD.row_ok(rr)), SD.fv_go(rr, 3n), 0.0f64)
  +pr = cl_pr(fm, dk, dh)
  +st = Bool.pick(Nat, F64.is_le(reh, 0.0f64), 1n, Bool.pick(Nat, F64.is_le(pr, reh), 0n, 2n))
  Ck{st, cl_txt(g, bore, out, xs, g0, g1, sz, rp, fm, ma_of(fm, SD.fv(f, 0n), SD.fv(f, 1n), SD.fv_go(b, 0n), SD.fv_go(b, 1n), F64.mul(0.5f64, F64.add(dk, dh))),
    fmin, pr, reh, jaw, fax, b) ++ " status=" ++ st_s(st) ++ "\n"}

def cl_xs(+o: V.Point, +d: V.Dir, +bore: Cz) -> F64:
  F64.abs(KS.dot(KS.psub(o, cz_o(bore)), KS.dunit(KS.cross(d, cz_a(bore)))))

def cl_gap(+gp: Gp, +g: String, +bore: Cz, +out: Cz, +o: V.Point, +d: V.Dir, +t0: F64, +dt: F64, +sz: String, +dk: F64, +dh: F64) -> List<&2, Ck>:
  Gp{+ok, +g0, +g1} = gp
  Bool.pick(List<&2, Ck>, Bool.and(ok, Bool.and(cz_ok(bore), cz_ok(out))),
    [cl_ck(g, bore, out, cl_xs(o, d, bore), F64.add(t0, F64.mul(dt, M.n2f(g0))), F64.add(t0, F64.mul(dt, M.n2f(g1))), sz, dk, dh)], [])

def cl_body(+b: M.Body, +g: String, +o: V.Point, +d: V.Dir, +t0: F64, +t1: F64, +r: F64, +sz: String, +dk: F64, +dh: F64) -> List<&2, Ck>:
  +n = Nat.add(U64.to_nat(F64.to_u64(F64.div(F64.sub(t1, t0), 0.05f64))), 1n)
  +dt = F64.div(F64.sub(t1, t0), M.n2f(Nat.max(n, 1n)))
  +pl = M.bd_pl(b)
  +fas = Ty.brep_fas(M.bd_brep(b))
  +bore = cz_go(fas, True{}, pl, d, cz_no(), cz_no())
  cl_gap(gp_go(st_cnts(Nat.add(n, 1n), 0n, t0, dt, o, d, r, SO.fds_of(M.bd_brep(b)), pl), 0n, 0n, 0n, 0n), g, bore,
    cz_go(fas, False{}, pl, d, bore, cz_no()), o, d, t0, dt, sz, dk, dh)

def cl_of(+t: It, +p: M.Part, +cs: List<&2, M.CE>, +o: V.Point, +d: V.Dir, +te: F64, +l: F64, +rs: F64, +sz: String, +dk: F64) -> List<&2, Ck>:
  M.Pt{ps, +nds, +ms, ts, pts, asms, tgs} = p
  Bool.pick(List<&2, Ck>, Bool.and(it_ok(t), F64.is_lt(rs, 1.0e299f64)),
    cl_body(M.nr_body(M.ce_r(M.ce_find(cs, it_nd(t)))), mat_g(KM.mat_of(ms, nds, it_nd(t))), o, d, F64.max(0.0f64, F64.sub(te, 1.0f64)), l,
      F64.mul(0.5f64, F64.add(rs, F64.mul(0.5f64, dk))), sz, dk, F64.mul(2.0f64, rs)), [])

def ck_more(xs: List<&2, Ck>, +acc: Ck) -> Ck:
  match xs:
    case []: acc
    case +c <> t: ck_more(t, ck_add(c, acc))

def fz_out(+cks0: List<&2, Ck>, +more: List<&2, Ck>, +head: String, +s: U64) -> String:
  +cks = List.append(&2, Ck, cks0, more)
  head ++ ck_s(ck_more(more, ck_add(lst_hd(cks0, 0n), ck_add(lst_hd(cks0, 1n), ck_add(lst_hd(cks0, 2n), lst_hd(cks0, 3n)))))) ++
    "fasten node " ++ U64.show(s) ++ ": " ++ Nat.show(List.length(&2, Ck, cks)) ++ " checks, " ++ Nat.show(cnt_go(cks, 0n, 0n)) ++ " pass, " ++ Nat.show(cnt_go(cks, 2n, 0n)) ++ " fail, " ++ Nat.show(cnt_go(cks, 1n, 0n)) ++ " not-analyzed\n" ++
    "verdict " ++ Bool.pick(String, Nat.is_lt(0n, cnt_go(cks, 2n, 0n)), "fail", Bool.pick(String, Nat.is_lt(0n, cnt_go(cks, 1n, 0n)), "not-analyzed", "pass"))

def fz_it(ns: List<&2, U64>, +p: M.Part, +cs: List<&2, M.CE>, +o: V.Point, +d: V.Dir, +sz: String, +l: F64, +acc: It) -> It:
  match ns:
    case []: acc
    case +n <> t:
      M.Pt{ps, nds, ms, +ts, pts, asms, tgs} = p
      +b = M.nr_body(M.ce_r(M.ce_find(cs, n)))
      fz_it(t, p, cs, o, d, sz, l, ens_it(KSD.ents_of(p, n, cs), b, o, d, sz, l, n, ths_it(ts, n, b, o, d, sz, l, acc)))

def fz_go(+p: M.Part, +cs: List<&2, M.CE>, +s: U64, +ns: List<&2, U64>, +sz: String, +l: F64) -> String:
  M.Pt{ps, +nds, +ms, ts, pts, asms, tgs} = p
  +f = SD.fa(sz)
  +dn = SD.fv(f, 0n)
  +dk = SD.fv(f, 6n)
  +k = SD.fv(f, 7n)
  +bb = SD.fv(f, 16n)
  +tl = F64.min(l, bb)
  +rc = M.sc_rc(dn, SD.fv(f, 1n))
  +rsh = Bool.pick(F64, F64.is_lt(F64.add(bb, 1.0e-9f64), l), F64.mul(0.5f64, dn), rc)
  +pl = M.bd_pl(M.nr_body(M.ce_r(M.ce_find(cs, s))))
  +o = M.pl_pt(V.Pt{0.0f64, 0.0f64, 0.0f64}, pl)
  +d = M.pl_dir(V.Dr{0.0f64, 0.0f64, 1.0f64}, pl)
  +th = fz_it(ns, p, cs, o, d, sz, tl, it_none())
  +te = Bool.pick(F64, it_ok(th), F64.max(0.0f64, F64.min(it_hi(th), l)), 0.0f64)
  +tb = Bool.pick(F64, it_ok(th), F64.max(0.0f64, F64.min(it_lo(th), l)), 0.0f64)
  +sp = List.append(&2, V.Point, rings(o, d, F64.mul(0.98f64, rsh), te, l), Bool.pick(List<&2, V.Point>, F64.is_lt(0.1f64, tb), rings(o, d, F64.mul(0.98f64, rc), 0.0f64, tb), []))
  +p2 = pl_go(pts_pl(ns, cs, []), o, d, l, F64.add(l, k), Pl2{False{}, 0.0f64, F64.neg(1.0e300f64)})
  +rh = pts_cy(ns, cs, o, d, F64.add(l, F64.max(pl2_cut(p2), 0.0f64)), F64.add(l, k), 1.0e300f64)
  +rs = pts_cy(ns, cs, o, d, te, l, 1.0e300f64)
  fz_out([hl_ck(rh, rs, sz), hd_ck(p2, rh, dk, k, l,
        pts_in(ns, cs, rings(o, d, F64.mul(0.49f64, dk), l, F64.add(l, k)), 0n)),
      sh_ck(rs, rsh, te, l, pts_in(ns, cs, sp, 0n), List.length(&2, V.Point, sp)),
      th_ck(th, ms, nds, dn, tl, sz)], cl_of(th, p, cs, o, d, te, l, rs, sz, dk),
    "fasten screw " ++ U64.show(s) ++ " ISO 4762 " ++ sz ++ "x" ++ KSD.n_s(l) ++ " tip=(" ++ KSD.n_s(V.pt_x(o)) ++ "," ++ KSD.n_s(V.pt_y(o)) ++ "," ++ KSD.n_s(V.pt_z(o)) ++ ")" ++
      " along=" ++ KSD.dir_s(d) ++ " parts" ++ ids_s(ns) ++ "\n", s)

def tl_u(xs: List<&2, U64>) -> List<&2, U64>:
  match xs:
    case []: []
    case +h <> t: t

def ids_of(xs: List<&2, String>) -> List<&2, U64>:
  match xs:
    case []: []
    case +x <> t: S.u64_of(S.Sx_a{x}) <> ids_of(t)

def fz_sw2(ok: Bool, +w: Sw, +p: M.Part, +cs: List<&2, M.CE>, +s: U64, +ns: List<&2, U64>) -> String:
  match ok:
    case True{}: fz_go(p, cs, s, ns, sw_sz(w), sw_l(w))
    case False{}:
      "error invalid-input | fasten @ node " ++ U64.show(s) ++ " | why: fasten-not-a-screw: node " ++ U64.show(s) ++ " is not a (screw ...) part or a move or rotation of one | fix: give a screw node first, then the parts it passes through"

def fz_sw(+w: Sw, +p: M.Part, +cs: List<&2, M.CE>, +s: U64, +ns: List<&2, U64>) -> String:
  fz_sw2(sw_ok(w), w, p, cs, s, ns)

def fasten_out(+p: M.Part, +args: List<&2, String>, +old: List<&2, M.CE>) -> String:
  M.Pt{+ps, +ns, ms, ts, pts, asms, tgs} = p
  +ids = ids_of(args)
  +s = S.u64_of(S.Sx_a{S.arg_at(args, 0n)})
  +rest = tl_u(ids)
  fz_sw(sw_go(Nat.add(List.length(&2, M.Node, ns), 1n), M.nd_op(ns, s), ns, X.env_of(M.pvs_of(ps))), p, M.ev_for(p, ids, old), s, rest)

type Hc is Data:
  Hc{ ok: Bool, r: F64, dist: F64 }

def hc_ok(+h: Hc) -> Bool:
  Hc{+ok, r, dist} = h
  ok

def hc_r(+h: Hc) -> F64:
  Hc{ok, +r, dist} = h
  r

def hc_d(+h: Hc) -> F64:
  Hc{ok, r, +dist} = h
  dist

def hc_m(+h: Hc, +need: F64) -> F64:
  F64.sub(F64.sub(hc_r(h), hc_d(h)), need)

def hc_cy(+ow: V.Point, +aw: V.Dir, +r: F64, +same: Bool, +q: V.Point, +d: V.Dir, +need: F64, +acc: Hc) -> Hc:
  +dist = KS.dlen(KS.cross(KS.psub(q, ow), aw))
  +ok = Bool.and(Bool.not(same), Bool.and(F64.is_lt(KS.dlen(KS.cross(aw, d)), 1.0e-6f64), F64.is_lt(dist, r)))
  Bool.pick(Hc, Bool.and(ok, Bool.or(Bool.not(hc_ok(acc)), F64.is_lt(hc_m(acc, need), F64.sub(F64.sub(r, dist), need)))), Hc{True{}, r, dist}, acc)

def hc_sf(s: G.GVal, +same: Bool, +pl: M.Pl, +q: V.Point, +d: V.Dir, +need: F64, +acc: Hc) -> Hc:
  match s:
    case G.GV_cy{w}:
      G.Cy{+o, +a, +r} = w
      hc_cy(M.pl_pt(o, pl), KS.dunit(M.pl_dir(a, pl)), r, same, q, d, need, acc)
    case _: acc

def hc_go(fas: List<&2, Ty.Face>, +pl: M.Pl, +q: V.Point, +d: V.Dir, +need: F64, +acc: Hc) -> Hc:
  match fas:
    case []: acc
    case +fa <> u:
      Ty.Fa{g, +sf, ls, +same, slv, sla} = fa
      hc_go(u, pl, q, d, need, hc_sf(sf, same, pl, q, d, need, acc))

def hc_of(+b: M.Body, +q: V.Point, +d: V.Dir, +need: F64) -> Hc:
  hc_go(Ty.brep_fas(M.bd_brep(b)), M.bd_pl(b), q, d, need, Hc{False{}, 0.0f64, 0.0f64})

def p3_s(+q: V.Point) -> String:
  "(" ++ KSD.n_s(V.pt_x(q)) ++ "," ++ KSD.n_s(V.pt_y(q)) ++ "," ++ KSD.n_s(V.pt_z(q)) ++ ")"

def bolt_ck(+i: Nat, +q: V.Point, +h: Hc, +need: F64) -> Ck:
  +st = Bool.pick(Nat, Bool.and(hc_ok(h), F64.is_le(0.0f64, hc_m(h, need))), 0n, 2n)
  Ck{st, "iface bolt " ++ Nat.show(i) ++ " at=" ++ p3_s(q) ++
    Bool.pick(String, hc_ok(h), " hole d=" ++ KSD.n_s(F64.mul(2.0f64, hc_r(h))) ++ " offset=" ++ KSD.n_s(hc_d(h)) ++ " margin=" ++ KSD.n_s(hc_m(h, need)),
      " no hole around the bolt position") ++ " status=" ++ st_s(st) ++ "\n"}

def pil_ck(+h: Hc, +nmax: F64) -> Ck:
  +st = Bool.pick(Nat, Bool.and(hc_ok(h), F64.is_le(0.0f64, hc_m(h, F64.mul(0.5f64, nmax)))), 0n, 2n)
  Ck{st, "iface pilot" ++
    Bool.pick(String, hc_ok(h), " bore d=" ++ KSD.n_s(F64.mul(2.0f64, hc_r(h))) ++ " offset=" ++ KSD.n_s(hc_d(h)) ++ " radial-clearance=" ++ KSD.n_s(hc_m(h, F64.mul(0.5f64, nmax))),
      " no bore around the pilot") ++ " status=" ++ st_s(st) ++ "\n"}

def nm_find_zz(rs: List<&2, List<&2, F64>>, done: Bool, +acc: List<&2, F64>, +nm: String) -> List<&2, F64>:
  match rs:
    case []: acc
    case +r <> t:
      match done:
        case True{}: acc
        case False{}:
          +hit = String.eq(nm, "NEMA" ++ NU.f_show(SD.fv_go(r, 0n)))
          nm_find_zz(t, hit, Bool.pick(List<&2, F64>, hit, r, acc), nm)

def nm_find(rs: List<&2, List<&2, F64>>, +nm: String) -> List<&2, F64>:
  nm_find_zz(rs, False{}, [], nm)

def nm_keys(rs: List<&2, List<&2, F64>>) -> String:
  match rs:
    case []: ""
    case +r <> t: " NEMA" ++ NU.f_show(SD.fv_go(r, 0n)) ++ nm_keys(t)

def ck4_s(+cs: List<&2, Ck>) -> String:
  match cs:
    case []: ""
    case +c <> t: ck_s(c) ++ ck4_s(t)

def inch_mm() -> F64:
  25.4f64

def z_dir() -> V.Dir:
  V.Dr{0.0f64, 0.0f64, 1.0f64}

def if_q(+c: V.Point, +h: F64, +sx: F64, +sy: F64) -> V.Point:
  V.Pt{F64.add(V.pt_x(c), F64.mul(sx, h)), F64.add(V.pt_y(c), F64.mul(sy, h)), V.pt_z(c)}

def bolt_at(+i: Nat, +b: M.Body, +q: V.Point, +need: F64) -> Ck:
  bolt_ck(i, q, hc_of(b, q, z_dir(), need), need)

def if_cks(+b: M.Body, +c: V.Point, +h: F64, +nmax: F64, +need: F64) -> List<&2, Ck>:
  [pil_ck(hc_of(b, c, z_dir(), F64.mul(0.5f64, nmax)), nmax), bolt_at(1n, b, if_q(c, h, 1.0f64, 1.0f64), need),
   bolt_at(2n, b, if_q(c, h, F64.neg(1.0f64), 1.0f64), need), bolt_at(3n, b, if_q(c, h, F64.neg(1.0f64), F64.neg(1.0f64)), need),
   bolt_at(4n, b, if_q(c, h, 1.0f64, F64.neg(1.0f64)), need)]

def if_head(+r: List<&2, F64>, +n: U64, +c: V.Point) -> String:
  "iface NEMA " ++ NU.f_show(SD.fv_go(r, 0n)) ++ " on node " ++ U64.show(n) ++ " at=" ++ p3_s(c) ++ " along=(0,0,1): bolt circle " ++ KSD.n_s(F64.mul(inch_mm(), SD.fv_go(r, 1n))) ++
    " (" ++ NU.f_show(SD.fv_go(r, 1n)) ++ " in) pilot " ++ KSD.n_s(F64.mul(inch_mm(), SD.fv_go(r, 2n))) ++ " max (" ++ NU.f_show(SD.fv_go(r, 2n)) ++ " in) screw " ++
    KSD.n_s(F64.mul(inch_mm(), SD.fv_go(r, 7n))) ++ " (the C flange's tapped thread; NEMA ICS 16 Table 4)\n"

def if_tail(+n: U64, +cks: List<&2, Ck>) -> String:
  ck4_s(cks) ++ "iface node " ++ U64.show(n) ++ ": 5 checks, " ++ Nat.show(cnt_go(cks, 0n, 0n)) ++ " pass, " ++ Nat.show(cnt_go(cks, 2n, 0n)) ++ " fail\n" ++
    "verdict " ++ Bool.pick(String, Nat.is_lt(0n, cnt_go(cks, 2n, 0n)), "fail", "pass")

def if_go(+r: List<&2, F64>, +b: M.Body, +n: U64, +c: V.Point) -> String:
  if_head(r, n, c) ++ if_tail(n, if_cks(b, c, F64.div(F64.mul(F64.mul(0.5f64, inch_mm()), SD.fv_go(r, 1n)), F64.sqrt(2.0f64)),
    F64.mul(inch_mm(), SD.fv_go(r, 2n)), F64.mul(F64.mul(0.5f64, inch_mm()), SD.fv_go(r, 7n))))

def if_row(ok: Bool, +r: List<&2, F64>, +nm: String, +b: M.Body, +n: U64, +c: V.Point) -> String:
  match ok:
    case True{}: if_go(r, b, n, c)
    case False{}: "error invalid-input | iface | why: iface-frame-unknown: " ++ nm ++ " | fix: frames with records:" ++ nm_keys(SD.tab("nema_flange"))

def f_at(+xs: List<&2, String>, +i: Nat) -> F64:
  +m = S.num(S.arg_at(xs, i))
  Bool.pick(F64, S.is_some(m), S.some_v(m), F64.nan())

def iface_out(+p: M.Part, +args: List<&2, String>, +old: List<&2, M.CE>) -> String:
  +nm = S.arg_at(args, 0n)
  +n = S.u64_of(S.Sx_a{S.arg_at(args, 1n)})
  +r = nm_find(SD.tab("nema_flange"), nm)
  if_row(SD.row_ok(r), r, nm, M.nr_body(M.ce_r(M.ce_find(M.ev_for(p, [n], old), n))), n, V.Pt{f_at(args, 2n), f_at(args, 3n), f_at(args, 4n)})
