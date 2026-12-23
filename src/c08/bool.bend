import Base
import ../c00/types.bend as T
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c04/types.bend as Ty
import ../c04/ops.bend as B4
import ../base/par.bend as B
import ../base/ex.bend as E
import ../c06/iv.bend as I
import ../c06/prof.bend as F
import ../c06/build.bend as BD
import ../c07/sol.bend as SO
import ../c07/hx.bend as HX7
import ../c07/ivx.bend as X
import ../c07/emb.bend as EM
import ../c07/xs.bend as S
import ../c07/im.bend as MM
import ../c07/mem.bend as Mm
import ../c07/rb.bend as R
import ../k1/asm.bend as K1
import ../k1/gb.bend as GB
import ../k1/vi.bend as VI
import ../c03/bpi.bend as BI
import ../c03/ops.bend as GOP
import ../k1/sf.bend as KS
import ../k1/px.bend as KP

def tag_union() -> U64:
  14u64

def tag_diff() -> U64:
  15u64

def tag_inter() -> U64:
  16u64

def op_name(+op: U64) -> String:
  Bool.pick(String, U64.is_eq(op, tag_union()), "union",
    Bool.pick(String, U64.is_eq(op, tag_diff()), "difference", "intersection"))

def is_bool_op(+op: U64) -> Bool:
  Bool.or(U64.is_eq(op, tag_union()), Bool.or(U64.is_eq(op, tag_diff()), U64.is_eq(op, tag_inter())))

def fc_out() -> U64:
  0u64

def fc_in() -> U64:
  1u64

def fc_same() -> U64:
  2u64

def fc_opp() -> U64:
  3u64

def fc_unc() -> U64:
  4u64

def keep_frag(+op: U64, +code: U64) -> U64:
  Bool.pick(U64, U64.is_eq(code, fc_unc()), 2u64,
    Bool.pick(U64, U64.is_eq(op, tag_union()),
      Bool.pick(U64, Bool.or(U64.is_eq(code, fc_out()), U64.is_eq(code, fc_same())), 1u64, 0u64),
      Bool.pick(U64, U64.is_eq(op, tag_diff()),
        Bool.pick(U64, Bool.or(U64.is_eq(code, fc_out()), U64.is_eq(code, fc_opp())), 1u64, 0u64),
        Bool.pick(U64, Bool.or(U64.is_eq(code, fc_in()), U64.is_eq(code, fc_same())), 1u64, 0u64))))

def agg_of(+has_in: Bool, +has_out: Bool, +has_on: Bool) -> U64:
  Bool.pick(U64, has_in, Bool.pick(U64, has_out, 3u64, 1u64), Bool.pick(U64, has_out, 2u64, 0u64))

def agg_in() -> U64:
  1u64

def agg_out() -> U64:
  2u64

def agg_ok(+a: U64) -> Bool:
  Bool.or(U64.is_eq(a, agg_in()), U64.is_eq(a, agg_out()))

def dec_sep() -> U64:
  0u64

def dec_ainb() -> U64:
  1u64

def dec_bina() -> U64:
  2u64

def decide(+agga: U64, +aggb: U64) -> U64:
  Bool.pick(U64, Bool.and(U64.is_eq(agga, agg_out()), U64.is_eq(aggb, agg_out())), dec_sep(),
    Bool.pick(U64, Bool.and(U64.is_eq(agga, agg_in()), U64.is_eq(aggb, agg_out())), dec_ainb(),
      Bool.pick(U64, Bool.and(U64.is_eq(agga, agg_out()), U64.is_eq(aggb, agg_in())), dec_bina(), 3u64)))

def agg_code(+a: U64) -> U64:
  Bool.pick(U64, U64.is_eq(a, agg_in()), fc_in(), fc_out())

def dec_aggA(+dec: U64) -> U64:
  Bool.pick(U64, U64.is_eq(dec, dec_ainb()), agg_in(), agg_out())

def dec_aggB(+dec: U64) -> U64:
  Bool.pick(U64, U64.is_eq(dec, dec_bina()), agg_in(), agg_out())

def outcome_go(+op: U64, +dec: U64) -> U64:
  +ka = keep_frag(op, agg_code(dec_aggA(dec)))
  +kb = keep_frag(op, agg_code(dec_aggB(dec)))
  Bool.pick(U64, U64.is_eq(op, tag_union()),
    Bool.pick(U64, U64.is_eq(ka, 1u64), Bool.pick(U64, U64.is_eq(kb, 1u64), 2u64, 0u64),
      Bool.pick(U64, U64.is_eq(kb, 1u64), 1u64, 5u64)),
    Bool.pick(U64, U64.is_eq(op, tag_inter()),
      Bool.pick(U64, U64.is_eq(ka, 1u64), Bool.pick(U64, U64.is_eq(kb, 1u64), 5u64, 0u64),
        Bool.pick(U64, U64.is_eq(kb, 1u64), 1u64, 3u64)),
      Bool.pick(U64, U64.is_eq(ka, 1u64), Bool.pick(U64, U64.is_eq(kb, 1u64), 0u64, 4u64), 3u64)))

def outcome(+op: U64, +dec: U64) -> U64:
  Bool.pick(U64, U64.is_eq(dec, 3u64), 5u64, outcome_go(op, dec))

def fk_invalid() -> U64:
  0u64

def fk_uncertain() -> U64:
  1u64

def fk_unsupported() -> U64:
  2u64

def is_contact(+c: String) -> Bool:
  Bool.or(String.eq(c, "contact-edge-edge"), Bool.or(String.eq(c, "contact-edge-face"),
    String.eq(c, "contact-face-face")))

def is_uncertain_code(+c: String) -> Bool:
  Bool.or(String.eq(c, "edge-crossing-uncertain"), Bool.or(String.eq(c, "edge-face-uncertain"),
    Bool.or(String.eq(c, "face-face-uncertain"), Bool.or(String.eq(c, "face-overlap-uncertain"),
      Bool.or(String.eq(c, "orientation-uncertain"), String.eq(c, "nesting-uncertain"))))))

def is_unsupported_code(+c: String) -> Bool:
  Bool.or(String.eq(c, "edge-check-unsupported"),
    Bool.or(String.eq(c, "face-check-unsupported"), String.eq(c, "edge-face-unsupported")))

def is_transverse_code(+c: String) -> Bool:
  Bool.or(String.eq(c, "edge-crossing"),
    Bool.or(String.eq(c, "edge-overlap"),
      Bool.or(String.eq(c, "edge-face-penetration"),
        Bool.or(String.eq(c, "edge-face-overlap"),
          Bool.or(String.eq(c, "face-penetration"),
            Bool.or(String.eq(c, "face-overlap"),
              Bool.or(String.eq(c, "inverted-shell"),
                Bool.or(String.eq(c, "cavities-nested"), String.eq(c, "cavity-outside")))))))))

def stage_why(+c: U64) -> String:
  match c:
    case 2u64: "incidence"
    case 3u64: "edge-use"
    case 4u64: "loop-closure-or-trim"
    case 5u64: "face-kind"
    case 6u64: "ownership"
    case 7u64: "embedding"
    case 8u64: "vertex-link"
    case 9u64: "shell-connectivity"
    case 10u64: "coincident-vertices"
    case 11u64: "segment-crossing"
    case 12u64: "orientation"
    case _: "stage-unknown"

def fuel_of(+b: Ty.Brep) -> Nat:
  Nat.add(Nat.mul(4n, Nat.add(List.length(&2, Ty.Coedge, Ty.brep_ces(b)), List.length(&2, Ty.Vertex, Ty.brep_vs(b)))), 64n)

def okc(+c: Nat, +s: U64) -> U64:
  Bool.pick(U64, Ty.okd_ok(c), 0u64, s)

def pk0(+a: U64, +b: U64) -> U64:
  Bool.pick(U64, U64.is_eq(a, 0u64), b, a)

def st_lo(+b: Ty.Brep, +fuel: Nat) -> U64:
  pk0(okc(B4.brep_incid_c(b, fuel), 2u64), pk0(okc(B4.brep_use_c(b, Ty.P_manifold_solid{}, fuel), 3u64),
    pk0(okc(B4.brep_loop_c(b, fuel), 4u64), okc(B4.brep_facekind_c(b, fuel), 5u64))))

def st_mid(+b: Ty.Brep, +fuel: Nat) -> U64:
  pk0(okc(B4.brep_prof_c(b, Ty.P_manifold_solid{}, fuel), 6u64), pk0(okc(B4.brep_embed_c(b, fuel), 7u64),
    okc(B4.brep_link_c(b, Ty.P_manifold_solid{}, fuel), 8u64)))

def st_hi(+b: Ty.Brep, +fuel: Nat) -> U64:
  pk0(okc(B4.brep_conn_c(b, fuel), 9u64), pk0(okc(B4.brep_xing_c(b, fuel), 11u64), okc(B4.brep_orient_c(b, fuel), 12u64)))

def st_mh(+b: Ty.Brep, +fuel: Nat) -> U64:
  m h = st_mid(b, fuel) st_hi(b, fuel)
  pk0(m, h)

def stage10_of(+b: Ty.Brep, +fuel: Nat) -> U64:
  l r = st_lo(b, fuel) st_mh(b, fuel)
  pk0(l, r)

type BX is Data:
  BX{ x0: F64, x1: F64, y0: F64, y1: F64, z0: F64, z1: F64 }

def bx_disjoint(a: BX, b: BX) -> Bool:
  BX{+ax0, +ax1, +ay0, +ay1, +az0, +az1} = a
  BX{+bx0, +bx1, +by0, +by1, +bz0, +bz1} = b
  Bool.or(F64.is_lt(ax1, bx0), Bool.or(F64.is_lt(bx1, ax0), Bool.or(F64.is_lt(ay1, by0),
    Bool.or(F64.is_lt(by1, ay0), Bool.or(F64.is_lt(az1, bz0), F64.is_lt(bz1, az0))))))

def bx_hull(a: BX, b: BX) -> BX:
  BX{+ax0, +ax1, +ay0, +ay1, +az0, +az1} = a
  BX{+bx0, +bx1, +by0, +by1, +bz0, +bz1} = b
  BX{F64.min(ax0, bx0), F64.max(ax1, bx1), F64.min(ay0, by0), F64.max(ay1, by1), F64.min(az0, bz0),
    F64.max(az1, bz1)}

def bx_meet(a: BX, b: BX) -> BX:
  BX{+ax0, +ax1, +ay0, +ay1, +az0, +az1} = a
  BX{+bx0, +bx1, +by0, +by1, +bz0, +bz1} = b
  BX{F64.max(ax0, bx0), F64.min(ax1, bx1), F64.max(ay0, by0), F64.min(ay1, by1), F64.max(az0, bz0),
    F64.min(az1, bz1)}

def bx_zero() -> BX:
  BX{0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64}

def bx_show(b: BX) -> String:
  BX{x0, x1, y0, y1, z0, z1} = b
  "[" ++ F64.show(x0) ++ ", " ++ F64.show(x1) ++ "]x[" ++ F64.show(y0) ++ ", " ++ F64.show(y1) ++
    "]x[" ++ F64.show(z0) ++ ", " ++ F64.show(z1) ++ "]"

def bx_diag(b: BX) -> F64:
  BX{x0, x1, y0, y1, z0, z1} = b
  F64.add(F64.sub(x1, x0), F64.add(F64.sub(y1, y0), F64.sub(z1, z0)))

def bx_mag(+b: BX) -> F64:
  BX{x0, x1, y0, y1, z0, z1} = b
  F64.max(F64.max(F64.abs(x0), F64.abs(x1)),
    F64.max(F64.max(F64.abs(y0), F64.abs(y1)), F64.max(F64.abs(z0), F64.abs(z1))))

def bake_eps(+bb: BX, +lin: F64) -> F64:
  F64.add(lin, F64.mul(F64.add(bx_mag(bb), 1.0f64), 8.881784197001252e-16f64))

def bx_widen(+b: BX, +e: F64) -> BX:
  BX{+x0, +x1, +y0, +y1, +z0, +z1} = b
  BX{I.dn(F64.sub(x0, e)), I.up(F64.add(x1, e)), I.dn(F64.sub(y0, e)), I.up(F64.add(y1, e)),
    I.dn(F64.sub(z0, e)), I.up(F64.add(z1, e))}

def iv_nth(xs: List<&2, I.I>, +i: Nat) -> I.I:
  match xs:
    case []: I.ipt(0.0f64)
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: iv_nth(t, j)

def iv_bx(+xs: List<&2, I.I>) -> BX:
  +x = iv_nth(xs, 0n)
  +y = iv_nth(xs, 1n)
  +z = iv_nth(xs, 2n)
  BX{I.i_lo(x), I.i_hi(x), I.i_lo(y), I.i_hi(y), I.i_lo(z), I.i_hi(z)}

def bx_iv(b: BX) -> List<&2, I.I>:
  BX{x0, x1, y0, y1, z0, z1} = b
  [I.I{x0, x1}, I.I{y0, y1}, I.I{z0, z1}]

def zbox_go(disj: Bool, +wa: BX, +wb: BX, +tol: F64) -> List<&2, I.I>:
  match disj:
    case True{}: []
    case False{}: bx_iv(bx_widen(bx_meet(wa, wb), F64.mul(tol, 8.0f64)))

def zbox_of(+wa: BX, +wb: BX, +tol: F64) -> List<&2, I.I>:
  zbox_go(bx_disjoint(wa, wb), wa, wb, tol)

def pair_skip(+ta: U64, +sa: U64, +oa: Bool, +tb: U64, +sb: U64, +ob: Bool) -> Bool:
  EM.pair_skip(ta, sa, oa, tb, sb, ob)

def bx_hull_iv(+acc: BX, +xs: List<&2, I.I>) -> BX:
  bx_hull(acc, iv_bx(xs))

def wbox_fds(fs: List<&2, SO.Fd>, +acc: BX) -> BX:
  match fs:
    case []: acc
    case +f <> t: wbox_fds(t, bx_hull_iv(acc, SO.fd_bx(f)))

def wbox_of_go(fs: List<&2, SO.Fd>) -> BX:
  match fs:
    case []: bx_zero()
    case +f <> t: wbox_fds(t, iv_bx(SO.fd_bx(f)))

def wbox_of(+b: Ty.Brep) -> BX:
  wbox_of_go(SO.fds_of(b))

def world_box_go(+w0: BX, +lin: F64) -> BX:
  bx_widen(w0, bake_eps(w0, lin))

def world_box_f(+fs: List<&2, SO.Fd>, +lin: F64) -> BX:
  world_box_go(wbox_of_go(fs), lin)

def world_box(+b: Ty.Brep, +lin: F64) -> BX:
  world_box_go(wbox_of(b), lin)

type In is Data:
  In{ brep: Ty.Brep, cells: List<&2, BD.Cl>, fns: List<&2, BD.Fn>, m: V.Mat3, tx: F64, ty: F64,
    tz: F64, rv: List<&2, F.Lp>, vol: I.I, area: I.I, bb: BX, lin: F64, bo: Bool, px: Bool, fk: B.Tb<&2, SO.KF> }

type Del is Data:
  Del{ f: BD.Fn, why: U64 }

type Out is Data:
  Out{ ok: Bool, kind: U64, what: String, loc: String, why: String, fix: String, carry: U64,
    brep: Ty.Brep, cells: List<&2, BD.Cl>, fns: List<&2, BD.Fn>, rv: List<&2, F.Lp>, nc: Nat,
    vol: I.I, area: I.I, bb: BX, lin: F64, hasm: Bool, mat: U64, fc: Nat, fm: Nat, sh: Nat,
    ho: Nat, nct: Nat, proof: String, del: List<&2, Del>, fk: List<&2, SO.KF> }

def out_fail(+kind: U64, +what: String, +loc: String, +why: String, +fix: String) -> Out:
  Out{False{}, kind, what, loc, why, fix, 0u64, Ty.brep_empty(), [], [], [], 0n, I.ipt(0.0f64),
    I.ipt(0.0f64), bx_zero(), 0.0f64, False{}, 4u64, 0n, 0n, 0n, 0n, 0n, "", [], []}

def role_created() -> U64:
  4u64

def fn_created(+nd: U64, +k: Nat, +src: Nat, +tool: U64) -> BD.Fn:
  BD.Fn{nd, k, role_created(), src, U64.to_nat(tool)}

def fn_nd(f: BD.Fn) -> U64:
  BD.Fn{nd, k, role, i, j} = f
  nd

def fn_k(f: BD.Fn) -> Nat:
  BD.Fn{nd, k, role, i, j} = f
  k

def fn_role(f: BD.Fn) -> U64:
  BD.Fn{nd, k, role, i, j} = f
  role

def fn_i(f: BD.Fn) -> Nat:
  BD.Fn{nd, k, role, i, j} = f
  i

def fn_j(f: BD.Fn) -> Nat:
  BD.Fn{nd, k, role, i, j} = f
  j

def fn_created_n(fns: List<&2, BD.Fn>) -> Nat:
  match fns:
    case []: 0n
    case f <> t: Nat.add(Bool.pick(Nat, U64.is_eq(fn_role(f), role_created()), 1n, 0n), fn_created_n(t))

def fn_show(+f: BD.Fn) -> String:
  BD.Fn{+nd, +k, +role, +i, +j} = f
  Bool.pick(String, U64.is_eq(role, 0u64), "n" ++ U64.show(nd) ++ ".c" ++ Nat.show(k) ++ ".top",
    Bool.pick(String, U64.is_eq(role, 1u64), "n" ++ U64.show(nd) ++ ".c" ++ Nat.show(k) ++ ".bottom",
      Bool.pick(String, U64.is_eq(role, 2u64),
        "n" ++ U64.show(nd) ++ ".c" ++ Nat.show(k) ++ ".wall." ++ Nat.show(i) ++ "." ++ Nat.show(j),
        Bool.pick(String, U64.is_eq(role, 3u64),
          "n" ++ U64.show(nd) ++ ".c" ++ Nat.show(k) ++ ".wall." ++ Nat.show(i) ++ "." ++ Nat.show(j),
          "n" ++ U64.show(nd) ++ ".cav." ++ Nat.show(k) ++ "." ++ Nat.show(i) ++ "." ++ Nat.show(j)))))

def del_classified(fs: List<&2, BD.Fn>) -> List<&2, Del>:
  match fs:
    case []: []
    case +f <> t: Del{f, 0u64} <> del_classified(t)

def del_why_s(w: U64) -> String:
  match w:
    case 0u64: "classified-away"
    case 1u64: "regularized-away"
    case 2u64: "merged"
    case 3u64: "chamfered"
    case 4u64: "filleted"
    case 5u64: "drafted"
    case 6u64: "offset"
    case 7u64: "shelled"
    case 8u64: "thickened"
    case _: "patterned"

def del_show(d: Del) -> String:
  Del{f, w} = d
  fn_show(f) ++ " " ++ del_why_s(w)

type Rs is Data:
  R_one{ i: Nat }
  R_set{ js: List<&2, Nat> }
  R_miss{ cands: Nat }
  R_amb{ js: List<&2, Nat> }

def fn_full_eq(+f: BD.Fn, +nd: U64, +k: Nat, +role: U64, +i: Nat, +j: Nat) -> Bool:
  Bool.and(U64.is_eq(fn_nd(f), nd), Bool.and(Nat.is_eq(fn_k(f), k), Bool.and(U64.is_eq(fn_role(f), role),
    Bool.and(Nat.is_eq(fn_i(f), i), Nat.is_eq(fn_j(f), j)))))

def fn_pre_eq(+f: BD.Fn, +nd: U64, +k: Nat, +role: U64) -> Bool:
  Bool.and(U64.is_eq(fn_nd(f), nd), Bool.and(Nat.is_eq(fn_k(f), k), U64.is_eq(fn_role(f), role)))

def res_full(fns: List<&2, BD.Fn>, +nd: U64, +k: Nat, +role: U64, +i: Nat, +j: Nat, +at: Nat,
    +found: Nat, +n: Nat, +tot: Nat, +acc: List<&2, Nat>) -> Rs:
  match fns:
    case []:
      Bool.pick(Rs, Nat.is_eq(n, 0n), R_miss{tot},
        Bool.pick(Rs, Nat.is_eq(n, 1n), R_one{found}, R_amb{List.reverse(&2, Nat, acc)}))
    case f <> +t:
      +eq = fn_full_eq(f, nd, k, role, i, j)
      res_full(t, nd, k, role, i, j, Nat.add(at, 1n), Bool.pick(Nat, eq, at, found), Bool.pick(Nat, eq, Nat.add(n, 1n), n), tot,
        Bool.pick(List<&2, Nat>, eq, at <> acc, acc))

def res_pre_go(fns: List<&2, BD.Fn>, +nd: U64, +k: Nat, +role: U64, +at: Nat, +acc: List<&2, Nat>) -> List<&2, Nat>:
  match fns:
    case []: List.reverse(&2, Nat, acc)
    case f <> t:
      res_pre_go(t, nd, k, role, Nat.add(at, 1n),
        Bool.pick(List<&2, Nat>, fn_pre_eq(f, nd, k, role), at <> acc, acc))

def resolve(+fns: List<&2, BD.Fn>, +nd: U64, +k: Nat, +role: U64, +i: Nat, +j: Nat, +full: Bool) -> Rs:
  match full:
    case True{}: res_full(fns, nd, k, role, i, j, 0n, 0n, 0n, List.length(&2, BD.Fn, fns), [])
    case False{}:
      +m = res_pre_go(fns, nd, k, role, 0n, [])
      Bool.pick(Rs, Nat.is_eq(List.length(&2, Nat, m), 0n), R_miss{List.length(&2, BD.Fn, fns)}, R_set{m})

def nth_vx(xs: List<&2, Ty.Vertex>, +i: Nat) -> Ty.Vertex:
  match xs:
    case []: Ty.Vx{0u64, V.Pt{0.0f64, 0.0f64, 0.0f64}}
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: nth_vx(t, j)

def nth_ed(xs: List<&2, Ty.Edge>, +i: Nat) -> Ty.Edge:
  match xs:
    case []: Ty.Ed{0u64, Ty.HV{0n, 0u64}, Ty.HV{0n, 0u64}, Ty.EK_degenerate{}}
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: nth_ed(t, j)

def nth_ce(xs: List<&2, Ty.Coedge>, +i: Nat) -> Ty.Coedge:
  match xs:
    case []: Ty.Ce{0u64, Ty.HE{0n, 0u64}, True{}, Ty.trim_zero()}
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: nth_ce(t, j)

def nth_lp(xs: List<&2, Ty.Loop>, +i: Nat) -> Ty.Loop:
  match xs:
    case []: Ty.Lp{0u64, [], Ty.LK_outer{}}
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: nth_lp(t, j)

def nth_fa(xs: List<&2, Ty.Face>, +i: Nat) -> Ty.Face:
  match xs:
    case []: Ty.Fa{0u64, G.GV_f{0.0f64}, [], True{}, 0.0f64, 0.0f64}
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: nth_fa(t, j)

def nth_sh(xs: List<&2, Ty.Shell>, +i: Nat) -> Ty.Shell:
  match xs:
    case []: Ty.Sh{0u64, [], Ty.SK_open{}}
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: nth_sh(t, j)

def nth_fn(xs: List<&2, BD.Fn>, +i: Nat) -> BD.Fn:
  match xs:
    case []: BD.Fn{0u64, 0n, 0u64, 0n, 0n}
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: nth_fn(t, j)

def res_names(+fns: List<&2, BD.Fn>, js: List<&2, Nat>) -> String:
  match js:
    case []: ""
    case i <> t: " " ++ fn_show(nth_fn(fns, i)) ++ res_names(fns, t)

def res_show(r: Rs, +fns: List<&2, BD.Fn>) -> String:
  match r:
    case R_one{+i}: "one " ++ fn_show(nth_fn(fns, i))
    case R_set{+js}: "set " ++ Nat.show(List.length(&2, Nat, js)) ++ res_names(fns, js)
    case R_miss{+cands}: "missing (no face matches; " ++ Nat.show(cands) ++ " faces stored)"
    case R_amb{+js}: "ambiguous (" ++ Nat.show(List.length(&2, Nat, js)) ++ " faces match)" ++ res_names(fns, js)

def nth_nat(xs: List<&2, Nat>, +i: Nat) -> Nat:
  match xs:
    case []: 0n
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: nth_nat(t, j)

def br_counts(+b: Ty.Brep) -> List<&2, Nat>:
  [List.length(&2, Ty.Vertex, Ty.brep_vs(b)), List.length(&2, Ty.Edge, Ty.brep_es(b)),
    List.length(&2, Ty.Face, Ty.brep_fas(b)), List.length(&2, Ty.Loop, Ty.brep_lps(b)),
    List.length(&2, Ty.Shell, Ty.brep_shs(b)), List.length(&2, Ty.Solid, Ty.brep_sos(b))]

def genus_of(+b: Ty.Brep) -> Nat:
  +c = br_counts(b)
  +v = nth_nat(c, 0n)
  +e = nth_nat(c, 1n)
  +f = nth_nat(c, 2n)
  +l = nth_nat(c, 3n)
  +s = nth_nat(c, 4n)
  +r = Nat.sub(l, f)
  Nat.div(Nat.sub(Nat.add(Nat.add(Nat.mul(2n, s), e), r), Nat.add(v, f)), 2n)

def nsolids(+b: Ty.Brep) -> Nat:
  List.length(&2, Ty.Solid, Ty.brep_sos(b))

def xf_pt(+m: V.Mat3, +tx: F64, +ty: F64, +tz: F64, +p: V.Point) -> V.Point:
  V.M3{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7, +a8} = m
  V.Pt{+x, +y, +z} = p
  V.Pt{F64.add(F64.add(F64.add(F64.mul(a0, x), F64.mul(a1, y)), F64.mul(a2, z)), tx),
    F64.add(F64.add(F64.add(F64.mul(a3, x), F64.mul(a4, y)), F64.mul(a5, z)), ty),
    F64.add(F64.add(F64.add(F64.mul(a6, x), F64.mul(a7, y)), F64.mul(a8, z)), tz)}

def xf_dr(+m: V.Mat3, +d: V.Dir) -> V.Dir:
  V.M3{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7, +a8} = m
  V.Dr{+x, +y, +z} = d
  V.Dr{F64.add(F64.add(F64.mul(a0, x), F64.mul(a1, y)), F64.mul(a2, z)),
    F64.add(F64.add(F64.mul(a3, x), F64.mul(a4, y)), F64.mul(a5, z)),
    F64.add(F64.add(F64.mul(a6, x), F64.mul(a7, y)), F64.mul(a8, z))}

def xf_pts(+m: V.Mat3, +tx: F64, +ty: F64, +tz: F64, ps: List<&2, V.Point>) -> List<&2, V.Point>:
  match ps:
    case []: []
    case p <> t: xf_pt(m, tx, ty, tz, p) <> xf_pts(m, tx, ty, tz, t)

def bb_lo(ps: List<&2, V.Point>, +lo: V.Point) -> V.Point:
  match ps:
    case []: lo
    case +p <> t:
      bb_lo(t, V.Pt{F64.min(V.pt_x(lo), V.pt_x(p)), F64.min(V.pt_y(lo), V.pt_y(p)),
        F64.min(V.pt_z(lo), V.pt_z(p))})

def bb_hi(ps: List<&2, V.Point>, +hi: V.Point) -> V.Point:
  match ps:
    case []: hi
    case +p <> t:
      bb_hi(t, V.Pt{F64.max(V.pt_x(hi), V.pt_x(p)), F64.max(V.pt_y(hi), V.pt_y(p)),
        F64.max(V.pt_z(hi), V.pt_z(p))})

def bb_of_pts(ps: List<&2, V.Point>) -> G.GVal:
  match ps:
    case []: G.GV_bb{G.Bb{V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Pt{0.0f64, 0.0f64, 0.0f64}}}
    case +p <> +t: G.GV_bb{G.Bb{bb_lo(t, p), bb_hi(t, p)}}

def xf_gval(+m: V.Mat3, +tx: F64, +ty: F64, +tz: F64, +g: G.GVal) -> G.GVal:
  match g:
    case G.GV_ln{G.Ln{p, d}}:
      G.GV_ln{G.Ln{xf_pt(m, tx, ty, tz, p), xf_dr(m, d)}}
    case G.GV_pl{G.Pl{o, u, v}}:
      G.GV_pl{G.Pl{xf_pt(m, tx, ty, tz, o), xf_dr(m, u), xf_dr(m, v)}}
    case G.GV_cc{G.Cc{c, u, v, r}}:
      G.GV_cc{G.Cc{xf_pt(m, tx, ty, tz, c), xf_dr(m, u), xf_dr(m, v), r}}
    case G.GV_bz{G.Bz{p0, p1, p2, p3}}:
      G.GV_bz{G.Bz{xf_pt(m, tx, ty, tz, p0), xf_pt(m, tx, ty, tz, p1), xf_pt(m, tx, ty, tz, p2),
        xf_pt(m, tx, ty, tz, p3)}}
    case G.GV_rq{G.Rq{p0, p1, p2, w0, w1, w2}}:
      G.GV_rq{G.Rq{xf_pt(m, tx, ty, tz, p0), xf_pt(m, tx, ty, tz, p1), xf_pt(m, tx, ty, tz, p2), w0,
        w1, w2}}
    case G.GV_bp{G.Bp{p00, p01, p02, p03, p10, p11, p12, p13, p20, p21, p22, p23, p30, p31, p32, p33}}:
      G.GV_bp{G.Bp{xf_pt(m, tx, ty, tz, p00), xf_pt(m, tx, ty, tz, p01), xf_pt(m, tx, ty, tz, p02),
        xf_pt(m, tx, ty, tz, p03), xf_pt(m, tx, ty, tz, p10), xf_pt(m, tx, ty, tz, p11),
        xf_pt(m, tx, ty, tz, p12), xf_pt(m, tx, ty, tz, p13), xf_pt(m, tx, ty, tz, p20),
        xf_pt(m, tx, ty, tz, p21), xf_pt(m, tx, ty, tz, p22), xf_pt(m, tx, ty, tz, p23),
        xf_pt(m, tx, ty, tz, p30), xf_pt(m, tx, ty, tz, p31), xf_pt(m, tx, ty, tz, p32),
        xf_pt(m, tx, ty, tz, p33)}}
    case G.GV_sp{G.Sp{c, r}}:
      G.GV_sp{G.Sp{xf_pt(m, tx, ty, tz, c), r}}
    case G.GV_cy{G.Cy{o, a, r}}:
      G.GV_cy{G.Cy{xf_pt(m, tx, ty, tz, o), xf_dr(m, a), r}}
    case G.GV_co{G.Co{o, a, k}}:
      G.GV_co{G.Co{xf_pt(m, tx, ty, tz, o), xf_dr(m, a), k}}
    case G.GV_to{G.To{o, a, bigr, r}}:
      G.GV_to{G.To{xf_pt(m, tx, ty, tz, o), xf_dr(m, a), bigr, r}}
    case G.GV_bb{G.Bb{+lo, +hi}}:
      +x0 = V.pt_x(lo)
      +y0 = V.pt_y(lo)
      +z0 = V.pt_z(lo)
      +x1 = V.pt_x(hi)
      +y1 = V.pt_y(hi)
      +z1 = V.pt_z(hi)
      bb_of_pts(xf_pts(m, tx, ty, tz, [V.Pt{x0, y0, z0}, V.Pt{x0, y0, z1}, V.Pt{x0, y1, z0},
        V.Pt{x0, y1, z1}, V.Pt{x1, y0, z0}, V.Pt{x1, y0, z1}, V.Pt{x1, y1, z0}, V.Pt{x1, y1, z1}]))
    case G.GV_nb{G.Nb{ks, ps, ws}}:
      G.GV_nb{G.Nb{ks, xf_pts(m, tx, ty, tz, ps), ws}}
    case G.GV_hx{G.Hx{o, u, v, a, c, r0, z0, dr, dz}}:
      G.GV_hx{G.Hx{xf_pt(m, tx, ty, tz, o), xf_dr(m, u), xf_dr(m, v), xf_dr(m, a), c, r0, z0, dr, dz}}
    case G.GV_sh{G.Sh{o, u, v, a, r0, kr, z0, kz}}:
      G.GV_sh{G.Sh{xf_pt(m, tx, ty, tz, o), xf_dr(m, u), xf_dr(m, v), xf_dr(m, a), r0, kr, z0, kz}}
    case _: g

def xf_ek(+m: V.Mat3, +tx: F64, +ty: F64, +tz: F64, +k: Ty.EdgeKind) -> Ty.EdgeKind:
  match k:
    case Ty.EK_curve{c, d}: Ty.EK_curve{xf_gval(m, tx, ty, tz, c), d}
    case Ty.EK_degenerate{}: Ty.EK_degenerate{}

def xf_vs(+m: V.Mat3, +tx: F64, +ty: F64, +tz: F64, xs: List<&2, Ty.Vertex>) -> List<&2, Ty.Vertex>:
  match xs:
    case []: []
    case Ty.Vx{g, p} <> t:
      Ty.Vx{g, xf_pt(m, tx, ty, tz, p)} <> xf_vs(m, tx, ty, tz, t)

def xf_es(+m: V.Mat3, +tx: F64, +ty: F64, +tz: F64, xs: List<&2, Ty.Edge>) -> List<&2, Ty.Edge>:
  match xs:
    case []: []
    case Ty.Ed{g, v0, v1, k} <> t:
      Ty.Ed{g, v0, v1, xf_ek(m, tx, ty, tz, k)} <> xf_es(m, tx, ty, tz, t)

def xf_fas(+m: V.Mat3, +tx: F64, +ty: F64, +tz: F64, xs: List<&2, Ty.Face>) -> List<&2, Ty.Face>:
  match xs:
    case []: []
    case Ty.Fa{g, s, ls, same, slv, sla} <> t:
      Ty.Fa{g, xf_gval(m, tx, ty, tz, s), ls, same, slv, sla} <> xf_fas(m, tx, ty, tz, t)

def gp1(+g: G.GVal, +p: V.Point, +t: V.Vec2) -> F64:
  match g:
    case G.GV_pl{w}: BI.pl_gap(w, p, V.v2_x(t), V.v2_y(t))
    case G.GV_bp{w}: BI.bp_gap(w, p, V.v2_x(t), V.v2_y(t))
    case _: 0.0f64

def gp_go(ex: Bool, +g: G.GVal, +ts: V.Vec2, +te: V.Vec2, +ps: V.Point, +pe: V.Point) -> F64:
  match ex:
    case True{}: 0.0f64
    case False{}: F64.max(gp1(g, ps, ts), gp1(g, pe, te))

def qd1(on: Bool, +g: G.GVal, +p: V.Point) -> F64:
  match on:
    case True{}: 0.0f64
    case False{}:
      +k = KS.sf_of(g)
      +gl = KS.dlen(KS.sf_grad(k, p))
      +sc = F64.add(1.0f64, F64.max(F64.abs(V.pt_x(p)), F64.max(F64.abs(V.pt_y(p)), F64.abs(V.pt_z(p)))))
      +d = F64.add(F64.mul(4.0f64, F64.div(F64.abs(KS.sf_f(k, p)), gl)), F64.mul(1.0e-15f64, sc))
      Bool.pick(F64, Bool.and(F64.is_lt(0.0f64, gl), F64.is_lt(d, F64.mul(1.0e-9f64, sc))), d, 0.0f64)

def qd_ce(+g: G.GVal, +x: Ty.Ix, +h: Ty.HCoedge) -> F64:
  +ce = Ty.tres_ce(Ty.ix_ce(x, h))
  +ed = Ty.tres_ed(Ty.ix_ed(x, Ty.ce_edge(ce)))
  +ps = Ty.vx_p(Ty.tres_vx(Ty.ix_vx(x, Ty.ed_v0(ed))))
  +pe = Ty.vx_p(Ty.tres_vx(Ty.ix_vx(x, Ty.ed_v1(ed))))
  F64.max(qd1(GOP.q_on_s(g, ps), g, ps), qd1(GOP.q_on_s(g, pe), g, pe))

def gp_ce(+g: G.GVal, +x: Ty.Ix, +h: Ty.HCoedge) -> F64:
  +ce = Ty.tres_ce(Ty.ix_ce(x, h))
  +ed = Ty.tres_ed(Ty.ix_ed(x, Ty.ce_edge(ce)))
  +fw = Ty.ce_fwd(ce)
  +ts = B4.trim_o_start(Ty.ce_trim(ce), fw)
  +te = B4.trim_o_end(Ty.ce_trim(ce), fw)
  +ps = Ty.vx_p(Ty.tres_vx(Ty.ix_vx(x, B4.o_v_start(ed, fw))))
  +pe = Ty.vx_p(Ty.tres_vx(Ty.ix_vx(x, B4.o_v_end(ed, fw))))
  gp_go(B4.coinc_ex([g], ts, te, ps, pe), g, ts, te, ps, pe)

def gq_ce(q: Bool, +g: G.GVal, +x: Ty.Ix, +h: Ty.HCoedge) -> F64:
  match q:
    case True{}: qd_ce(g, x, h)
    case False{}: gp_ce(g, x, h)

def gp_ces(xs: List<&2, Ty.HCoedge>, +g: G.GVal, +x: Ty.Ix) -> F64:
  match xs:
    case []: 0.0f64
    case +h <> t: F64.max(gq_ce(B4.surf_quad(g), g, x, h), gp_ces(t, g, x))

def gp_lps(xs: List<&2, Ty.HLoop>, +g: G.GVal, +x: Ty.Ix) -> F64:
  match xs:
    case []: 0.0f64
    case +h <> t: F64.max(gp_ces(Ty.lp_ces(Ty.tres_lp(Ty.ix_lp(x, h))), g, x), gp_lps(t, g, x))

def sl_fas(xs: List<&2, Ty.Face>, +x: Ty.Ix) -> List<&2, Ty.Face>:
  match xs:
    case []: []
    case Ty.Fa{g, +s, +ls, same, +slv, sla} <> t:
      Ty.Fa{g, s, ls, same, F64.max(slv, F64.mul(Bool.pick(F64, B4.surf_quad(s), 1.0f64, 2.0f64), gp_lps(ls, s, x))), sla} <> sl_fas(t, x)

def is_ln(+k: Ty.EdgeKind) -> Bool:
  match k:
    case Ty.EK_curve{c, d}:
      match c:
        case G.GV_ln{w}: True{}
        case _: False{}
    case _: False{}

def is_bz(+k: Ty.EdgeKind) -> Bool:
  match k:
    case Ty.EK_curve{c, d}:
      match c:
        case G.GV_bz{w}: True{}
        case _: False{}
    case _: False{}

def bz_of(+k: Ty.EdgeKind) -> G.Bez3:
  match k:
    case Ty.EK_curve{c, d}:
      match c:
        case G.GV_bz{+w}: w
        case _: G.Bz{V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Pt{0.0f64, 0.0f64, 0.0f64}}
    case _: G.Bz{V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Pt{0.0f64, 0.0f64, 0.0f64}}

def dom_of(+k: Ty.EdgeKind) -> G.Dom:
  match k:
    case Ty.EK_curve{c, +d}: d
    case _: G.Dom{0.0f64, 1.0f64}

def bz_near(+a: V.Point, +b: V.Point) -> Bool:
  +e = F64.mul(1.0e-9f64, F64.add(1.0f64, F64.max(B4.p_scale(a), B4.p_scale(b))))
  Bool.and(F64.is_le(F64.abs(F64.sub(V.pt_x(a), V.pt_x(b))), e),
    Bool.and(F64.is_le(F64.abs(F64.sub(V.pt_y(a), V.pt_y(b))), e), F64.is_le(F64.abs(F64.sub(V.pt_z(a), V.pt_z(b))), e)))

def bz_fx(near: Bool, +w: G.Bez3, +d: G.Dom, +p0: V.Point, +p1: V.Point) -> Ty.EdgeKind:
  match near:
    case True{}: GB.bz_rebuild(w, G.dom_lo(d), G.dom_hi(d), p0, p1)
    case False{}: Ty.EK_curve{G.GV_bz{w}, d}

def bz_ok(+w: G.Bez3, +d: G.Dom, +p0: V.Point, +p1: V.Point) -> Bool:
  Bool.and(bz_near(G.gres_p(B4.curve_at(G.GV_bz{w}, G.dom_lo(d), 64n)), p0),
    bz_near(G.gres_p(B4.curve_at(G.GV_bz{w}, G.dom_hi(d), 64n)), p1))

def bz_fix(+w: G.Bez3, +d: G.Dom, +p0: V.Point, +p1: V.Point) -> Ty.EdgeKind:
  bz_fx(bz_ok(w, d, p0, p1), w, d, p0, p1)

def el_k2(bz: Bool, +k: Ty.EdgeKind, +p0: V.Point, +p1: V.Point) -> Ty.EdgeKind:
  match bz:
    case True{}: bz_fix(bz_of(k), dom_of(k), p0, p1)
    case False{}: KP.ln_kind(p0, p1)

def el_k(bad: Bool, +k: Ty.EdgeKind, +p0: V.Point, +p1: V.Point) -> Ty.EdgeKind:
  match bad:
    case True{}: el_k2(is_bz(k), k, p0, p1)
    case False{}: k

def el_fix(xs: List<&2, Ty.Edge>, +x: Ty.Ix) -> List<&2, Ty.Edge>:
  match xs:
    case []: []
    case Ty.Ed{tg, +a, +b, +k} <> t:
      +p0 = Ty.vx_p(Ty.tres_vx(Ty.ix_vx(x, a)))
      +p1 = Ty.vx_p(Ty.tres_vx(Ty.ix_vx(x, b)))
      +bad = Bool.and(Bool.or(is_ln(k), is_bz(k)), Bool.not(B4.edge_ends_on_curve(k, p0, p1, 1000n)))
      Ty.Ed{tg, a, b, el_k(bad, k, p0, p1)} <> el_fix(t, x)

def k1_el(+b: Ty.Brep) -> Ty.Brep:
  Ty.Br{Ty.brep_vs(b), el_fix(Ty.brep_es(b), Ty.ix_of(b)), Ty.brep_ces(b), Ty.brep_lps(b), Ty.brep_fas(b),
    Ty.brep_shs(b), Ty.brep_sos(b), Ty.brep_top(b), Ty.brep_stamp(b)}

def xf_sl(+b: Ty.Brep) -> Ty.Brep:
  Ty.Br{Ty.brep_vs(b), el_fix(Ty.brep_es(b), Ty.ix_of(b)), Ty.brep_ces(b), Ty.brep_lps(b), sl_fas(Ty.brep_fas(b), Ty.ix_of(b)),
    Ty.brep_shs(b), Ty.brep_sos(b), Ty.brep_top(b), Ty.brep_stamp(b)}

def xf_brep(+m: V.Mat3, +tx: F64, +ty: F64, +tz: F64, +b: Ty.Brep) -> Ty.Brep:
  xf_sl(Ty.Br{xf_vs(m, tx, ty, tz, Ty.brep_vs(b)), xf_es(m, tx, ty, tz, Ty.brep_es(b)), Ty.brep_ces(b),
    Ty.brep_lps(b), xf_fas(m, tx, ty, tz, Ty.brep_fas(b)), Ty.brep_shs(b), Ty.brep_sos(b),
    Ty.brep_top(b), Ty.brep_stamp(b)})

def sh_hv(+s: Nat, +h: Ty.HVertex) -> Ty.HVertex:
  Ty.HV{i, g} = h
  Ty.HV{Nat.add(i, s), g}

def sh_he(+s: Nat, +h: Ty.HEdge) -> Ty.HEdge:
  Ty.HE{i, g} = h
  Ty.HE{Nat.add(i, s), g}

def sh_hc(+s: Nat, +h: Ty.HCoedge) -> Ty.HCoedge:
  Ty.HC{i, g} = h
  Ty.HC{Nat.add(i, s), g}

def sh_hl(+s: Nat, +h: Ty.HLoop) -> Ty.HLoop:
  Ty.HL{i, g} = h
  Ty.HL{Nat.add(i, s), g}

def sh_hf(+s: Nat, +h: Ty.HFace) -> Ty.HFace:
  Ty.HF{i, g} = h
  Ty.HF{Nat.add(i, s), g}

def sh_hs(+s: Nat, +h: Ty.HShell) -> Ty.HShell:
  Ty.HS{i, g} = h
  Ty.HS{Nat.add(i, s), g}

def sh_hso(+s: Nat, +h: Ty.HSolid) -> Ty.HSolid:
  Ty.HSo{i, g} = h
  Ty.HSo{Nat.add(i, s), g}

def sh_hcs(+s: Nat, xs: List<&2, Ty.HCoedge>) -> List<&2, Ty.HCoedge>:
  match xs:
    case []: []
    case h <> t: sh_hc(s, h) <> sh_hcs(s, t)

def sh_hls(+s: Nat, xs: List<&2, Ty.HLoop>) -> List<&2, Ty.HLoop>:
  match xs:
    case []: []
    case h <> t: sh_hl(s, h) <> sh_hls(s, t)

def sh_hfs(+s: Nat, xs: List<&2, Ty.HFace>) -> List<&2, Ty.HFace>:
  match xs:
    case []: []
    case h <> t: sh_hf(s, h) <> sh_hfs(s, t)

def sh_hss(+s: Nat, xs: List<&2, Ty.HShell>) -> List<&2, Ty.HShell>:
  match xs:
    case []: []
    case h <> t: sh_hs(s, h) <> sh_hss(s, t)

def sh_hsos(+s: Nat, xs: List<&2, Ty.HSolid>) -> List<&2, Ty.HSolid>:
  match xs:
    case []: []
    case h <> t: sh_hso(s, h) <> sh_hsos(s, t)

def sh_es(+s: Nat, xs: List<&2, Ty.Edge>) -> List<&2, Ty.Edge>:
  match xs:
    case []: []
    case Ty.Ed{g, v0, v1, k} <> t:
      Ty.Ed{g, sh_hv(s, v0), sh_hv(s, v1), k} <> sh_es(s, t)

def sh_ces(+s: Nat, xs: List<&2, Ty.Coedge>) -> List<&2, Ty.Coedge>:
  match xs:
    case []: []
    case Ty.Ce{g, e, fwd, tr} <> t:
      Ty.Ce{g, sh_he(s, e), fwd, tr} <> sh_ces(s, t)

def sh_lps(+s: Nat, xs: List<&2, Ty.Loop>) -> List<&2, Ty.Loop>:
  match xs:
    case []: []
    case Ty.Lp{g, hs, k} <> t:
      Ty.Lp{g, sh_hcs(s, hs), k} <> sh_lps(s, t)

def sh_fas(+s: Nat, xs: List<&2, Ty.Face>) -> List<&2, Ty.Face>:
  match xs:
    case []: []
    case Ty.Fa{g, su, ls, same, slv, sla} <> t:
      Ty.Fa{g, su, sh_hls(s, ls), same, slv, sla} <> sh_fas(s, t)

def sh_shs(+s: Nat, xs: List<&2, Ty.Shell>) -> List<&2, Ty.Shell>:
  match xs:
    case []: []
    case Ty.Sh{g, fs, k} <> t:
      Ty.Sh{g, sh_hfs(s, fs), k} <> sh_shs(s, t)

def sh_sos(+s: Nat, xs: List<&2, Ty.Solid>) -> List<&2, Ty.Solid>:
  match xs:
    case []: []
    case Ty.So{g, ou, cs} <> t:
      Ty.So{g, sh_hs(s, ou), sh_hss(s, cs)} <> sh_sos(s, t)

def gen_at(+i: Nat) -> U64:
  U64.from_nat(Nat.add(i, 1n))

def rs_vs(xs: List<&2, Ty.Vertex>, +i: Nat) -> List<&2, Ty.Vertex>:
  match xs:
    case []: []
    case Ty.Vx{g, p} <> t:
      Ty.Vx{gen_at(i), p} <> rs_vs(t, Nat.add(i, 1n))

def rs_hv(+h: Ty.HVertex) -> Ty.HVertex:
  Ty.HV{+i, g} = h
  Ty.HV{i, gen_at(i)}

def rs_he(+h: Ty.HEdge) -> Ty.HEdge:
  Ty.HE{+i, g} = h
  Ty.HE{i, gen_at(i)}

def rs_hc(+h: Ty.HCoedge) -> Ty.HCoedge:
  Ty.HC{+i, g} = h
  Ty.HC{i, gen_at(i)}

def rs_hl(+h: Ty.HLoop) -> Ty.HLoop:
  Ty.HL{+i, g} = h
  Ty.HL{i, gen_at(i)}

def rs_hf(+h: Ty.HFace) -> Ty.HFace:
  Ty.HF{+i, g} = h
  Ty.HF{i, gen_at(i)}

def rs_hs(+h: Ty.HShell) -> Ty.HShell:
  Ty.HS{+i, g} = h
  Ty.HS{i, gen_at(i)}

def rs_hso(+h: Ty.HSolid) -> Ty.HSolid:
  Ty.HSo{+i, g} = h
  Ty.HSo{i, gen_at(i)}

def rs_hcs(xs: List<&2, Ty.HCoedge>) -> List<&2, Ty.HCoedge>:
  match xs:
    case []: []
    case h <> t: rs_hc(h) <> rs_hcs(t)

def rs_hls(xs: List<&2, Ty.HLoop>) -> List<&2, Ty.HLoop>:
  match xs:
    case []: []
    case h <> t: rs_hl(h) <> rs_hls(t)

def rs_hfs(xs: List<&2, Ty.HFace>) -> List<&2, Ty.HFace>:
  match xs:
    case []: []
    case h <> t: rs_hf(h) <> rs_hfs(t)

def rs_hss(xs: List<&2, Ty.HShell>) -> List<&2, Ty.HShell>:
  match xs:
    case []: []
    case h <> t: rs_hs(h) <> rs_hss(t)

def rs_hsos(xs: List<&2, Ty.HSolid>) -> List<&2, Ty.HSolid>:
  match xs:
    case []: []
    case h <> t: rs_hso(h) <> rs_hsos(t)

def rs_es(xs: List<&2, Ty.Edge>, +i: Nat) -> List<&2, Ty.Edge>:
  match xs:
    case []: []
    case Ty.Ed{g, v0, v1, k} <> t:
      Ty.Ed{gen_at(i), rs_hv(v0), rs_hv(v1), k} <> rs_es(t, Nat.add(i, 1n))

def rs_ces(xs: List<&2, Ty.Coedge>, +i: Nat) -> List<&2, Ty.Coedge>:
  match xs:
    case []: []
    case Ty.Ce{g, e, fwd, tr} <> t:
      Ty.Ce{gen_at(i), rs_he(e), fwd, tr} <> rs_ces(t, Nat.add(i, 1n))

def rs_lps(xs: List<&2, Ty.Loop>, +i: Nat) -> List<&2, Ty.Loop>:
  match xs:
    case []: []
    case Ty.Lp{g, hs, k} <> t:
      Ty.Lp{gen_at(i), rs_hcs(hs), k} <> rs_lps(t, Nat.add(i, 1n))

def rs_fas(xs: List<&2, Ty.Face>, +i: Nat) -> List<&2, Ty.Face>:
  match xs:
    case []: []
    case Ty.Fa{g, su, ls, same, slv, sla} <> t:
      Ty.Fa{gen_at(i), su, rs_hls(ls), same, slv, sla} <> rs_fas(t, Nat.add(i, 1n))

def rs_shs(xs: List<&2, Ty.Shell>, +i: Nat) -> List<&2, Ty.Shell>:
  match xs:
    case []: []
    case Ty.Sh{g, fs, k} <> t:
      Ty.Sh{gen_at(i), rs_hfs(fs), k} <> rs_shs(t, Nat.add(i, 1n))

def rs_sos(xs: List<&2, Ty.Solid>, +i: Nat) -> List<&2, Ty.Solid>:
  match xs:
    case []: []
    case Ty.So{g, ou, cs} <> t:
      Ty.So{gen_at(i), rs_hs(ou), rs_hss(cs)} <> rs_sos(t, Nat.add(i, 1n))

def stamp_of(+b: Ty.Brep) -> U64:
  U64.from_nat(Nat.add(List.length(&2, Ty.Vertex, Ty.brep_vs(b)), Nat.add(List.length(&2, Ty.Edge,
    Ty.brep_es(b)), Nat.add(List.length(&2, Ty.Coedge, Ty.brep_ces(b)), Nat.add(List.length(&2, Ty.Loop,
    Ty.brep_lps(b)), Nat.add(List.length(&2, Ty.Face, Ty.brep_fas(b)),
    List.length(&2, Ty.Shell, Ty.brep_shs(b))))))))

def restamp_top(+b: Ty.Brep, t: Ty.Compound) -> Ty.Brep:
  Ty.Cp{sos, shs} = t
  Ty.Br{rs_vs(Ty.brep_vs(b), 0n), rs_es(Ty.brep_es(b), 0n), rs_ces(Ty.brep_ces(b), 0n),
    rs_lps(Ty.brep_lps(b), 0n), rs_fas(Ty.brep_fas(b), 0n), rs_shs(Ty.brep_shs(b), 0n),
    rs_sos(Ty.brep_sos(b), 0n), Ty.Cp{rs_hsos(sos), rs_hss(shs)},
    U64.add(stamp_of(b), 1u64)}

def restamp(+b: Ty.Brep) -> Ty.Brep:
  restamp_top(b, Ty.brep_top(b))

def brep_append_go(+a: Ty.Brep, +b: Ty.Brep, ta: Ty.Compound, tb: Ty.Compound) -> Ty.Brep:
  Ty.Cp{+asos, +ashs} = ta
  Ty.Cp{+bsos, +bshs} = tb
  +nv = List.length(&2, Ty.Vertex, Ty.brep_vs(a))
  +ne = List.length(&2, Ty.Edge, Ty.brep_es(a))
  +nc = List.length(&2, Ty.Coedge, Ty.brep_ces(a))
  +nl = List.length(&2, Ty.Loop, Ty.brep_lps(a))
  +nf = List.length(&2, Ty.Face, Ty.brep_fas(a))
  +nh = List.length(&2, Ty.Shell, Ty.brep_shs(a))
  +nso = List.length(&2, Ty.Solid, Ty.brep_sos(a))
  restamp(Ty.Br{List.append(&2, Ty.Vertex, Ty.brep_vs(a), Ty.brep_vs(b)),
    List.append(&2, Ty.Edge, Ty.brep_es(a), sh_es(nv, Ty.brep_es(b))),
    List.append(&2, Ty.Coedge, Ty.brep_ces(a), sh_ces(ne, Ty.brep_ces(b))),
    List.append(&2, Ty.Loop, Ty.brep_lps(a), sh_lps(nc, Ty.brep_lps(b))),
    List.append(&2, Ty.Face, Ty.brep_fas(a), sh_fas(nl, Ty.brep_fas(b))),
    List.append(&2, Ty.Shell, Ty.brep_shs(a), sh_shs(nf, Ty.brep_shs(b))),
    List.append(&2, Ty.Solid, Ty.brep_sos(a), sh_sos(nh, Ty.brep_sos(b))),
    Ty.Cp{List.append(&2, Ty.HSolid, asos, sh_hsos(nso, bsos)),
      List.append(&2, Ty.HShell, ashs, sh_hss(nh, bshs))}, 0u64})

def brep_append(+a: Ty.Brep, +b: Ty.Brep) -> Ty.Brep:
  brep_append_go(a, b, Ty.brep_top(a), Ty.brep_top(b))

type VS is Data:
  VS{ v: Nat, s: Nat }

type VT is Data:
  VT{ te: B.Tb<&2, Ty.Edge>, ne: Nat, tc: B.Tb<&2, Ty.Coedge>, nc: Nat, tl: B.Tb<&2, Ty.Loop>, nl: Nat,
    tf: B.Tb<&2, Ty.Face>, nf: Nat, tm: B.Tb<&2, Nat>, nm: Nat }

def ed_dz() -> Ty.Edge:
  Ty.Ed{0u64, Ty.HV{0n, 0u64}, Ty.HV{0n, 0u64}, Ty.EK_degenerate{}}

def ce_dz() -> Ty.Coedge:
  Ty.Ce{0u64, Ty.HE{0n, 0u64}, True{}, Ty.trim_zero()}

def lp_dz() -> Ty.Loop:
  Ty.Lp{0u64, [], Ty.LK_outer{}}

def fa_dz() -> Ty.Face:
  Ty.Fa{0u64, G.GV_f{0.0f64}, [], True{}, 0.0f64, 0.0f64}

def vt_of(+b: Ty.Brep) -> VT:
  +es = Ty.brep_es(b)
  +cs = Ty.brep_ces(b)
  +ls = Ty.brep_lps(b)
  +fs = Ty.brep_fas(b)
  +ms = Ty.shmap_of(b)
  VT{B.tb_of(Ty.Edge, es, ed_dz()), List.length(&2, Ty.Edge, es), B.tb_of(Ty.Coedge, cs, ce_dz()),
    List.length(&2, Ty.Coedge, cs), B.tb_of(Ty.Loop, ls, lp_dz()), List.length(&2, Ty.Loop, ls),
    B.tb_of(Ty.Face, fs, fa_dz()), List.length(&2, Ty.Face, fs), B.tb_of(Nat, ms, 0n), List.length(&2, Nat, ms)}

def vt_ed_go(ok: Bool, +t: B.Tb<&2, Ty.Edge>, +i: Nat) -> Ty.Edge:
  match ok:
    case True{}: B.tb_get(Ty.Edge, t, U32.from_nat(i))
    case False{}: ed_dz()

def vt_ed(+t: VT, +i: Nat) -> Ty.Edge:
  VT{+te, +ne, tc, nc, tl, nl, tf, nf, tm, nm} = t
  vt_ed_go(Nat.is_lt(i, ne), te, i)

def vt_ce_go(ok: Bool, +t: B.Tb<&2, Ty.Coedge>, +i: Nat) -> Ty.Coedge:
  match ok:
    case True{}: B.tb_get(Ty.Coedge, t, U32.from_nat(i))
    case False{}: ce_dz()

def vt_ce(+t: VT, +i: Nat) -> Ty.Coedge:
  VT{te, ne, +tc, +nc, tl, nl, tf, nf, tm, nm} = t
  vt_ce_go(Nat.is_lt(i, nc), tc, i)

def vt_lp_go(ok: Bool, +t: B.Tb<&2, Ty.Loop>, +i: Nat) -> Ty.Loop:
  match ok:
    case True{}: B.tb_get(Ty.Loop, t, U32.from_nat(i))
    case False{}: lp_dz()

def vt_lp(+t: VT, +i: Nat) -> Ty.Loop:
  VT{te, ne, tc, nc, +tl, +nl, tf, nf, tm, nm} = t
  vt_lp_go(Nat.is_lt(i, nl), tl, i)

def vt_fa_go(ok: Bool, +t: B.Tb<&2, Ty.Face>, +i: Nat) -> Ty.Face:
  match ok:
    case True{}: B.tb_get(Ty.Face, t, U32.from_nat(i))
    case False{}: fa_dz()

def vt_fa(+t: VT, +i: Nat) -> Ty.Face:
  VT{te, ne, tc, nc, tl, nl, +tf, +nf, tm, nm} = t
  vt_fa_go(Nat.is_lt(i, nf), tf, i)

def vt_m_go(ok: Bool, +t: B.Tb<&2, Nat>, +i: Nat) -> Nat:
  match ok:
    case True{}: B.tb_get(Nat, t, U32.from_nat(i))
    case False{}: 0n

def vt_m(+t: VT, +i: Nat) -> Nat:
  VT{te, ne, tc, nc, tl, nl, tf, nf, +tm, +nm} = t
  vt_m_go(Nat.is_lt(i, nm), tm, i)

def vs_of_ces(+vt: VT, hs: List<&2, Ty.HCoedge>, +so: Nat, +acc: List<&2, VS>) -> List<&2, VS>:
  match hs:
    case []: acc
    case Ty.HC{+ci, g} <> t:
      +e = vt_ed(vt, Ty.he_idx(Ty.ce_edge(vt_ce(vt, ci))))
      vs_of_ces(vt, t, so, VS{Ty.hv_idx(Ty.ed_v0(e)), so} <> VS{Ty.hv_idx(Ty.ed_v1(e)), so} <> acc)

def vs_of_lps(+vt: VT, hs: List<&2, Ty.HLoop>, +so: Nat, +acc: List<&2, VS>) -> List<&2, VS>:
  match hs:
    case []: acc
    case Ty.HL{+li, g} <> t:
      vs_of_lps(vt, t, so, vs_of_ces(vt, Ty.lp_ces(vt_lp(vt, li)), so, acc))

def vs_of_hs(+vt: VT, hs: List<&2, Ty.HFace>, +sh: Nat, +acc: List<&2, VS>) -> List<&2, VS>:
  match hs:
    case []: acc
    case Ty.HF{+fi, g} <> t:
      vs_of_hs(vt, t, sh, vs_of_lps(vt, Ty.fa_loops(vt_fa(vt, fi)), vt_m(vt, sh), acc))

def vs_of_shs(+vt: VT, +shs: List<&2, Ty.Shell>, +at: Nat, +acc: List<&2, VS>) -> List<&2, VS>:
  match shs:
    case []: acc
    case Ty.Sh{g, fs, k} <> t:
      vs_of_shs(vt, t, Nat.add(at, 1n), vs_of_hs(vt, fs, at, acc))

def vsmap_of(+b: Ty.Brep) -> List<&2, VS>:
  vs_of_shs(vt_of(b), Ty.brep_shs(b), 0n, [])

def vs_set(ok: Bool, +tb: B.Tb<&2, Nat>, +w: Nat, +s: Nat) -> B.Tb<&2, Nat>:
  match ok:
    case True{}: B.tb_set(Nat, tb, U32.from_nat(w), s)
    case False{}: tb

def vs_put(xs: List<&2, VS>, +n: Nat, +tb: B.Tb<&2, Nat>) -> B.Tb<&2, Nat>:
  match xs:
    case []: tb
    case VS{+w, +s} <> t: vs_put(t, n, vs_set(Nat.is_lt(w, n), tb, w, s))

type PV is Data:
  PV{ p: V.Point, s: Nat, v: Nat }

def pv_of(+vs: List<&2, Ty.Vertex>, +tb: B.Tb<&2, Nat>, +at: Nat) -> List<&2, PV>:
  match vs:
    case []: []
    case Ty.Vx{g, p} <> t:
      PV{p, B.tb_get(Nat, tb, U32.from_nat(at)), at} <> pv_of(t, tb, Nat.add(at, 1n))

def pt_lt(+p: V.Point, +q: V.Point) -> Bool:
  Bool.pick(Bool, F64.is_lt(V.pt_x(p), V.pt_x(q)), True{},
    Bool.pick(Bool, F64.is_lt(V.pt_x(q), V.pt_x(p)), False{},
      Bool.pick(Bool, F64.is_lt(V.pt_y(p), V.pt_y(q)), True{},
        Bool.pick(Bool, F64.is_lt(V.pt_y(q), V.pt_y(p)), False{},
          Bool.pick(Bool, F64.is_lt(V.pt_z(p), V.pt_z(q)), True{},
            Bool.pick(Bool, F64.is_lt(V.pt_z(q), V.pt_z(p)), False{}, False{}))))))

def pt_eq3(+p: V.Point, +q: V.Point) -> Bool:
  Bool.and(F64.is_eq(V.pt_x(p), V.pt_x(q)), Bool.and(F64.is_eq(V.pt_y(p), V.pt_y(q)),
    F64.is_eq(V.pt_z(p), V.pt_z(q))))

def pv_lt(a: PV, b: PV) -> B.Sgn:
  PV{+pa, +sa, +va} = a
  PV{+pb, +sb, +vb} = b
  Bool.pick(B.Sgn, pt_lt(pa, pb), B.Sn{},
    Bool.pick(B.Sgn, pt_lt(pb, pa), B.Sp{},
      Bool.pick(B.Sgn, Nat.is_eq(sa, sb), B.sgn_pick(Nat.is_lt(va, vb), Nat.is_lt(vb, va)),
        B.sgn_pick(Nat.is_lt(sa, sb), Nat.is_lt(sb, sa)))))

def pv_so(s: B.So<&2, PV>) -> List<&2, PV>:
  B.So{ok, xs} = s
  xs

type CR is Data:
  CR{ ok: Bool, nc: Nat, a: Nat, b: Nat }

def surf_admit_nb(+s: G.GVal) -> U64:
  match s:
    case G.GV_nb{w}: 2u64
    case G.GV_bp{w}: 0u64
    case G.GV_hx{w}: 0u64
    case _: 3u64

def surf_admit_go(m: Maybe<&2, MM.Im>, +s: G.GVal) -> U64:
  match m:
    case Some{im}: 0u64
    case None{}: surf_admit_nb(s)

def surf_admit(+s: G.GVal) -> U64:
  surf_admit_go(S.gv_im(s), s)

def surf_why(+c: U64) -> String:
  match c:
    case 1u64: "bezier-patch-operand"
    case 2u64: "nurbs-operand"
    case _: "face-kind-not-supported"

def admit_fas_zz(fs: List<&2, Ty.Face>, done: Bool, +acc: U64, +at: Nat) -> U64:
  match fs:
    case []: acc
    case Ty.Fa{g, s, ls, same, slv, sla} <> t:
      match done:
        case True{}: acc
        case False{}:
          +c = surf_admit(s)
          +bad = Bool.not(U64.is_eq(c, 0u64))
          admit_fas_zz(t, bad, Bool.pick(U64, bad, c, acc), Nat.add(at, 1n))

def admit_fas(fs: List<&2, Ty.Face>, +at: Nat) -> U64:
  admit_fas_zz(fs, False{}, 0u64, at)

def admit_fas_at_zz(fs: List<&2, Ty.Face>, done: Bool, +acc: Nat, +at: Nat) -> Nat:
  match fs:
    case []: acc
    case Ty.Fa{g, s, ls, same, slv, sla} <> t:
      match done:
        case True{}: acc
        case False{}:
          +bad = Bool.not(U64.is_eq(surf_admit(s), 0u64))
          admit_fas_at_zz(t, bad, Bool.pick(Nat, bad, at, acc), Nat.add(at, 1n))

def admit_fas_at(fs: List<&2, Ty.Face>, +at: Nat) -> Nat:
  admit_fas_at_zz(fs, False{}, 0n, at)

def edge_code(+k: Ty.EdgeKind) -> U64:
  match k:
    case Ty.EK_degenerate{}: 0u64
    case Ty.EK_curve{G.GV_ln{w}, d}: 0u64
    case Ty.EK_curve{G.GV_bz{w}, d}: 0u64
    case Ty.EK_curve{G.GV_cc{w}, d}: 0u64
    case Ty.EK_curve{G.GV_rq{w}, d}: 0u64
    case Ty.EK_curve{G.GV_sh{w}, d}: 0u64
    case _: 1u64

def admit_eds_zz(es: List<&2, Ty.Edge>, done: Bool, +acc: U64) -> U64:
  match es:
    case []: acc
    case Ty.Ed{g, v0, v1, k} <> t:
      match done:
        case True{}: acc
        case False{}:
          +bad = Bool.not(U64.is_eq(edge_code(k), 0u64))
          admit_eds_zz(t, bad, Bool.pick(U64, bad, 1u64, acc))

def admit_eds(es: List<&2, Ty.Edge>) -> U64:
  admit_eds_zz(es, False{}, 0u64)

def admit_eds_at_zz(es: List<&2, Ty.Edge>, done: Bool, +acc: Nat, +at: Nat) -> Nat:
  match es:
    case []: acc
    case Ty.Ed{g, v0, v1, k} <> t:
      match done:
        case True{}: acc
        case False{}:
          +bad = Bool.not(U64.is_eq(edge_code(k), 0u64))
          admit_eds_at_zz(t, bad, Bool.pick(Nat, bad, at, acc), Nat.add(at, 1n))

def admit_eds_at(es: List<&2, Ty.Edge>, +at: Nat) -> Nat:
  admit_eds_at_zz(es, False{}, 0n, at)

def shell_open(+k: Ty.ShellKind) -> Bool:
  match k:
    case Ty.SK_open{}: True{}
    case _: False{}

def admit_shs_zz(ss: List<&2, Ty.Shell>, zz: Bool) -> Bool:
  match ss:
    case []: zz
    case Ty.Sh{g, fs, k} <> t:
      match zz:
        case True{}: True{}
        case False{}: admit_shs_zz(t, shell_open(k))

def admit_shs(ss: List<&2, Ty.Shell>) -> Bool:
  admit_shs_zz(ss, False{})

def ce_v0(+b: Ty.Brep, +h: Ty.HCoedge) -> V.Point:
  Ty.HC{+ci, g} = h
  +e = nth_ed(Ty.brep_es(b), Ty.he_idx(Ty.ce_edge(nth_ce(Ty.brep_ces(b), ci))))
  Ty.vx_p(nth_vx(Ty.brep_vs(b), Ty.hv_idx(Ty.ed_v0(e))))

def lp_v0(+b: Ty.Brep, hs: List<&2, Ty.HCoedge>) -> Maybe<&2, V.Point>:
  match hs:
    case []: None{}
    case h <> t: Some{ce_v0(b, h)}

def fa_v0(+b: Ty.Brep, hs: List<&2, Ty.HLoop>) -> Maybe<&2, V.Point>:
  match hs:
    case []: None{}
    case Ty.HL{+li, g} <> t:
      lp_v0(b, Ty.lp_ces(nth_lp(Ty.brep_lps(b), li)))

def face_pts_go(+mp: Maybe<&2, V.Point>, +rest: List<&2, V.Point>) -> List<&2, V.Point>:
  match mp:
    case None{}: rest
    case Some{p}: p <> rest

def mid_pt(+q: List<&2, I.I>) -> V.Point:
  V.Pt{I.imid(X.vn(q, 0n)), I.imid(X.vn(q, 1n)), I.imid(X.vn(q, 2n))}

def cv_mid(+m: Maybe<&2, R.Cv>) -> Maybe<&2, V.Point>:
  match m:
    case None{}: None{}
    case Some{+c}: Some{mid_pt(R.cv_box(c, I.ipt(0.5f64)))}

def ed_mid_c(g: G.GVal, +d: G.Dom) -> Maybe<&2, V.Point>:
  match g:
    case G.GV_sh{w}: Some{HX7.sh_pt(w, F64.mul(0.5f64, F64.add(G.dom_lo(d), G.dom_hi(d))))}
    case _: cv_mid(S.gv_cv(g, d))

def ed_mid(+k: Ty.EdgeKind) -> Maybe<&2, V.Point>:
  match k:
    case Ty.EK_curve{+g, +d}: ed_mid_c(g, d)
    case _: None{}

def ce_mid(+b: Ty.Brep, +h: Ty.HCoedge) -> Maybe<&2, V.Point>:
  Ty.HC{+ci, g} = h
  +e = nth_ed(Ty.brep_es(b), Ty.he_idx(Ty.ce_edge(nth_ce(Ty.brep_ces(b), ci))))
  ed_mid(Ty.ed_kind(e))

def mid_cons(+mp: Maybe<&2, V.Point>, +rest: List<&2, V.Point>) -> List<&2, V.Point>:
  match mp:
    case None{}: rest
    case Some{p}: p <> rest

def lp_mids(+b: Ty.Brep, hs: List<&2, Ty.HCoedge>) -> List<&2, V.Point>:
  match hs:
    case []: []
    case h <> t: mid_cons(ce_mid(b, h), lp_mids(b, t))

def fa_mids(+b: Ty.Brep, hs: List<&2, Ty.HLoop>) -> List<&2, V.Point>:
  match hs:
    case []: []
    case Ty.HL{+li, g} <> t:
      List.append(&2, V.Point, lp_mids(b, Ty.lp_ces(nth_lp(Ty.brep_lps(b), li))), fa_mids(b, t))

def face_pts(+b: Ty.Brep, hs: List<&2, Ty.HFace>) -> List<&2, V.Point>:
  match hs:
    case []: []
    case Ty.HF{+fi, g} <> t:
      +lps = Ty.fa_loops(nth_fa(Ty.brep_fas(b), fi))
      face_pts_go(fa_v0(b, lps), List.append(&2, V.Point, fa_mids(b, lps), face_pts(b, t)))

def solid_pts(+b: Ty.Brep, +o: Ty.HShell) -> List<&2, V.Point>:
  face_pts(b, Ty.sh_faces(nth_sh(Ty.brep_shs(b), Ty.hsh_idx(o))))

def ag_mask(+m: U64, +c: U64) -> U64:
  Bool.pick(U64, U64.is_eq(c, 1u64), U64.or(m, 1u64),
    Bool.pick(U64, U64.is_eq(c, 0u64), U64.or(m, 2u64), U64.or(m, 4u64)))

def ag_set(ms: List<&2, U64>, +s: Nat, +c: U64, +at: Nat) -> List<&2, U64>:
  match ms:
    case []: []
    case +m <> t:
      Bool.pick(U64, Nat.is_eq(at, s), ag_mask(m, c), m) <> ag_set(t, s, c, Nat.add(at, 1n))

type SM is Data:
  SM{ p: V.Point, s: Nat }

def sm_tag(ps: List<&2, V.Point>, +s: Nat) -> List<&2, SM>:
  match ps:
    case []: []
    case p <> t: SM{p, s} <> sm_tag(t, s)

def sm_of(+b: Ty.Brep, ss: List<&2, Ty.Solid>, +at: Nat) -> List<&2, SM>:
  match ss:
    case []: []
    case Ty.So{g, ou, cs} <> t:
      List.append(&2, SM, sm_tag(solid_pts(b, ou), at), sm_of(b, t, Nat.add(at, 1n)))

def sm_has_zz(ps: List<&2, SM>, zz: Bool, +p: V.Point, +s: Nat) -> Bool:
  match ps:
    case []: zz
    case SM{+q, +r} <> t:
      match zz:
        case True{}: True{}
        case False{}: sm_has_zz(t, Bool.and(Nat.is_eq(r, s), pt_eq3(p, q)), p, s)

def sm_has(ps: List<&2, SM>, +p: V.Point, +s: Nat) -> Bool:
  sm_has_zz(ps, False{}, p, s)

def ag_masks(+n: Nat) -> List<&2, U64>:
  match n:
    case 0n: []
    case 1n+m: 0u64 <> ag_masks(m)

type Cj is Data:
  Cj{ fds: List<&2, SO.Fd>, bb: List<&2, I.I> }

def cj_class(c: Cj, x: SM) -> U64:
  Cj{fds, bb} = c
  SM{p, s} = x
  SO.classify_in(fds, bb, p)

def cj_run(+fds: List<&2, SO.Fd>, +bb: List<&2, I.I>, +xs: List<&2, SM>) -> List<&2, U64>:
  B.pmap_g(~SM, ~Cj, ~U64, ~cj_class, 2, Cj{fds, bb}, xs)

type AG is Data:
  AG{ ok: Bool, unc: Bool, bad: Nat, masks: List<&2, U64> }

def ag_agg(+m: U64) -> U64:
  Bool.pick(U64, U64.is_eq(U64.and(m, 3u64), 3u64), 3u64,
    Bool.pick(U64, U64.is_eq(U64.and(m, 1u64), 1u64), agg_in(),
      Bool.pick(U64, U64.is_eq(U64.and(m, 2u64), 2u64), agg_out(), 0u64)))

def fd_in_shs_zz(hs: List<&2, Nat>, zz: Bool, +sh: Nat) -> Bool:
  match hs:
    case []: zz
    case h <> t:
      match zz:
        case True{}: True{}
        case False{}: fd_in_shs_zz(t, Nat.is_eq(h, sh), sh)

def fd_in_shs(+sh: Nat, hs: List<&2, Nat>) -> Bool:
  fd_in_shs_zz(hs, False{}, sh)

def fds_sub(fs: List<&2, SO.Fd>, +hs: List<&2, Nat>) -> List<&2, SO.Fd>:
  match fs:
    case []: []
    case +f <> t:
      +rest = fds_sub(t, hs)
      Bool.pick(List<&2, SO.Fd>, fd_in_shs(SO.fd_sh(f), hs), f <> rest, rest)

def sh_ids_go(cs: List<&2, Ty.HShell>) -> List<&2, Nat>:
  match cs:
    case []: []
    case h <> t: Ty.hsh_idx(h) <> sh_ids_go(t)

def sh_ids(o: Ty.HShell, cs: List<&2, Ty.HShell>) -> List<&2, Nat>:
  Ty.hsh_idx(o) <> sh_ids_go(cs)

def sm_mid_pt(+m: Maybe<&2, List<&2, I.I>>, +at: Nat) -> List<&2, SM>:
  match m:
    case None{}: []
    case Some{+q}: [SM{V.Pt{I.imid(X.vn(q, 0n)), I.imid(X.vn(q, 1n)), I.imid(X.vn(q, 2n))}, at}]

def sm_int_fd(fs: List<&2, SO.Fd>, +at: Nat) -> List<&2, SM>:
  match fs:
    case []: []
    case +f <> t: List.append(&2, SM, sm_mid_pt(SO.interior(f), at), sm_int_fd(t, at))

def container_zz(ss: List<&2, Ty.Solid>, done: Bool, +acc: Nat, +fs: List<&2, SO.Fd>, +p: V.Point, +at: Nat, +nso: Nat) -> Nat:
  match ss:
    case []: acc
    case Ty.So{g, ou, cs} <> t:
      match done:
        case True{}: acc
        case False{}:
          +sub = fds_sub(fs, sh_ids(ou, cs))
          +hit = U64.is_eq(SO.classify_in(sub, SO.bbox(sub, []), p), 1u64)
          container_zz(t, hit, Bool.pick(Nat, hit, at, acc), fs, p, Nat.add(at, 1n), nso)

def container_go(ss: List<&2, Ty.Solid>, +fs: List<&2, SO.Fd>, +p: V.Point, +at: Nat, +nso: Nat) -> Nat:
  container_zz(ss, False{}, nso, fs, p, at, nso)

def container_of(+m: Ty.Brep, +fs: List<&2, SO.Fd>, +p: V.Point) -> Nat:
  container_go(Ty.brep_sos(m), fs, p, 0n, nsolids(m))

def CR_ok(c: CR) -> Bool:
  CR{ok, nc, a, b} = c
  ok

def CR_nc(c: CR) -> Nat:
  CR{ok, nc, a, b} = c
  nc

def CR_a(c: CR) -> Nat:
  CR{ok, nc, a, b} = c
  a

def CR_b(c: CR) -> Nat:
  CR{ok, nc, a, b} = c
  b

def rel_list(ms: List<&2, U64>) -> List<&2, U64>:
  match ms:
    case []: []
    case m <> t: ag_agg(m) <> rel_list(t)

type VR is Data:
  VR{ ok: Bool, stage: U64, nc: Nat, code: String, a: Nat, b: Nat }

def vr_fail(+stage: U64, +code: String, +a: Nat, +b: Nat) -> VR:
  VR{False{}, stage, 0n, code, a, b}

def fi_partition(fs: List<&2, SO.Fi>, +acc: VR) -> VR:
  match fs:
    case []: acc
    case SO.Fi{+c, +a, +b} <> t:
      VR{+ok, +st, +nc, +co, +ca, +cb} = acc
      fi_partition(t, Bool.pick(VR, is_contact(c), VR{ok, st, Nat.add(nc, 1n), co, ca, cb},
        Bool.pick(VR, ok, VR{False{}, st, nc, c, a, b}, acc)))

def vr_fi_z(+bad: Bool, +cr: CR, +b: Ty.Brep, +fds: List<&2, SO.Fd>, +tg: List<&2, U64>, +et: List<&2, U64>,
    +sk: List<&2, Bool>, +st: List<&2, U64>, +zb: List<&2, I.I>) -> VR:
  match bad:
    case True{}: vr_fail(10u64, "coincident-vertices", CR_a(cr), CR_b(cr))
    case False{}:
      sf ef = SO.solid_fi_s(b, fds, sk) EM.emb_fi_z(b, fds, tg, et, st, zb)
      fi_partition(List.append(&2, SO.Fi, sf, ef), VR{True{}, 0u64, CR_nc(cr), "", 0n, 0n})

def vr_stage_z_go(+bad10: Bool, +f10: U64, +cr: CR, +b: Ty.Brep, +fds: List<&2, SO.Fd>, +tg: List<&2, U64>, +et: List<&2, U64>,
    +sk: List<&2, Bool>, +st: List<&2, U64>, +zb: List<&2, I.I>) -> VR:
  match bad10:
    case True{}: vr_fail(f10, "c04-" ++ stage_why(f10), 0n, 0n)
    case False{}: vr_fi_z(Bool.not(CR_ok(cr)), cr, b, fds, tg, et, sk, st, zb)

def vr_stage_z(+f10: U64, +cr: CR, +b: Ty.Brep, +fds: List<&2, SO.Fd>, +tg: List<&2, U64>, +et: List<&2, U64>,
    +sk: List<&2, Bool>, +st: List<&2, U64>, +zb: List<&2, I.I>) -> VR:
  vr_stage_z_go(Bool.not(U64.is_eq(f10, 0u64)), f10, cr, b, fds, tg, et, sk, st, zb)

def vr_fi(+bad: Bool, +cr: CR, +b: Ty.Brep, +fds: List<&2, SO.Fd>, +tg: List<&2, U64>, +et: List<&2, U64>, +sk: List<&2, Bool>) -> VR:
  vr_fi_z(bad, cr, b, fds, tg, et, sk, [], [])

def VR_ok(v: VR) -> Bool:
  VR{ok, stage, nc, code, a, b} = v
  ok

def rel_class(rs: List<&2, U64>, +nin: Nat, +nout: Nat, +nbad: Nat) -> U64:
  match rs:
    case []:
      Bool.pick(U64, Nat.is_eq(nbad, 0n),
        Bool.pick(U64, Nat.is_eq(nin, 0n), Bool.pick(U64, Nat.is_eq(nout, 0n), 6u64, 2u64),
          Bool.pick(U64, Nat.is_eq(nout, 0n), 1u64, 5u64)), 6u64)
    case +r <> t:
      rel_class(t, Nat.add(nin, Bool.pick(Nat, U64.is_eq(r, agg_in()), 1n, 0n)),
        Nat.add(nout, Bool.pick(Nat, U64.is_eq(r, agg_out()), 1n, 0n)),
        Nat.add(nbad, Bool.pick(Nat, agg_ok(r), 0n, 1n)))

def n_has_zz(xs: List<&2, Nat>, zz: Bool, +i: Nat) -> Bool:
  match xs:
    case []: zz
    case x <> t:
      match zz:
        case True{}: True{}
        case False{}: n_has_zz(t, Nat.is_eq(x, i), i)

def n_has(xs: List<&2, Nat>, +i: Nat) -> Bool:
  n_has_zz(xs, False{}, i)

def n_pos_zz(xs: List<&2, Nat>, done: Bool, +acc: Nat, +i: Nat, +at: Nat, +dflt: Nat) -> Nat:
  match xs:
    case []: acc
    case x <> t:
      match done:
        case True{}: acc
        case False{}:
          +hit = Nat.is_eq(x, i)
          n_pos_zz(t, hit, Bool.pick(Nat, hit, at, acc), i, Nat.add(at, 1n), dflt)

def n_pos(xs: List<&2, Nat>, +i: Nat, +at: Nat, +dflt: Nat) -> Nat:
  n_pos_zz(xs, False{}, dflt, i, at, dflt)

def pos_vol(+v: I.I) -> Bool:
  F64.is_lt(0.0f64, I.i_lo(v))

def bool_mat(+op: U64, +outc: U64, +va: I.I, +vb: I.I, +tool: U64) -> U64:
  Bool.pick(U64, Bool.and(U64.is_eq(outc, 2u64), U64.is_eq(op, tag_union())),
    Bool.pick(U64, Bool.and(pos_vol(va), pos_vol(vb)), 1u64, 4u64),
    Bool.pick(U64, Bool.and(U64.is_eq(outc, 4u64), U64.is_eq(op, tag_diff())),
      Bool.pick(U64, pos_vol(Bool.pick(I.I, U64.is_eq(tool, 0u64), va, vb)), 2u64, 4u64),
      Bool.pick(U64, Bool.or(Bool.or(U64.is_eq(outc, 0u64), U64.is_eq(outc, 1u64)), U64.is_eq(outc, 3u64)),
        3u64, 4u64)))

def vol_same(+a: I.I, +b: I.I) -> Bool:
  +w = F64.sub(F64.max(I.i_hi(a), I.i_hi(b)), F64.min(I.i_lo(a), I.i_lo(b)))
  Bool.and(Bool.and(F64.is_le(I.i_lo(a), I.i_hi(b)), F64.is_le(I.i_lo(b), I.i_hi(a))), F64.is_le(w, F64.mul(1.0e-9f64, F64.abs(I.i_hi(a)))))

def k1_mat(+op: U64, +sure: Bool, +was: U64, +v: I.I, +va: I.I, +vb: I.I) -> U64:
  +idle = Bool.or(vol_same(v, va), Bool.and(U64.is_eq(op, tag_union()), vol_same(v, vb)))
  Bool.pick(U64, Bool.and(Bool.not(U64.is_eq(op, tag_inter())), Bool.and(sure, idle)), 3u64, was)

def bake_lin(+la: F64, +lb: F64, +bb: BX) -> F64:
  F64.add(F64.max(la, lb), F64.mul(F64.add(bx_diag(bb), 1.0f64), 2.220446049250313e-16f64))

def ow_in_zz(hs: List<&2, Ty.HFace>, zz: Bool, +j: Nat) -> Bool:
  match hs:
    case []: zz
    case Ty.HF{+fi, g} <> t:
      match zz:
        case True{}: True{}
        case False{}: ow_in_zz(t, Nat.is_eq(fi, j), j)

def ow_in(+j: Nat, hs: List<&2, Ty.HFace>) -> Bool:
  ow_in_zz(hs, False{}, j)

def cav_sample_zz(ps: List<&2, V.Point>, done: Bool, +acc: Maybe<&2, V.Point>, +mfds: List<&2, SO.Fd>, +mbb: List<&2, I.I>) -> Maybe<&2, V.Point>:
  match ps:
    case []: acc
    case +p <> t:
      match done:
        case True{}: acc
        case False{}:
          +hit = U64.is_eq(SO.classify_in(mfds, mbb, p), 1u64)
          cav_sample_zz(t, hit, Bool.pick(Maybe<&2, V.Point>, hit, Some{p}, acc), mfds, mbb)

def cav_sample_go(ps: List<&2, V.Point>, +mfds: List<&2, SO.Fd>, +mbb: List<&2, I.I>) -> Maybe<&2, V.Point>:
  cav_sample_zz(ps, False{}, None{}, mfds, mbb)

def cav_cont_hit(+m: Ty.Brep, +mfds: List<&2, SO.Fd>, mp: Maybe<&2, V.Point>) -> Nat:
  match mp:
    case None{}: nsolids(m)
    case Some{p}: container_of(m, mfds, p)

def cav_conts(+t: Ty.Brep, ss: List<&2, Ty.Solid>, +mfds: List<&2, SO.Fd>, +mbb: List<&2, I.I>,
    +m: Ty.Brep) -> List<&2, Nat>:
  match ss:
    case []: []
    case Ty.So{g, ou, cs} <> s:
      +mp = cav_sample_go(solid_pts(t, ou), mfds, mbb)
      cav_cont_hit(m, mfds, mp) <> cav_conts(t, s, mfds, mbb, m)

def cav_cavs(+t: Ty.Brep, ss: List<&2, Ty.Solid>) -> List<&2, Nat>:
  match ss:
    case []: []
    case Ty.So{g, ou, cs} <> s:
      List.append(&2, Nat, sh_ids_go(cs), cav_cavs(t, s))

def cav_outs(+t: Ty.Brep, ss: List<&2, Ty.Solid>) -> List<&2, Nat>:
  match ss:
    case []: []
    case Ty.So{g, ou, cs} <> s:
      Ty.hsh_idx(ou) <> cav_outs(t, s)

type OW is Data:
  OW{ ti: Nat, sh: Nat, out: Bool, hit: Bool }

def ow_cav_zz(cs: List<&2, Ty.HShell>, done: Bool, +acc: OW, +t: Ty.Brep, +j: Nat, +ti: Nat) -> OW:
  match cs:
    case []: acc
    case +h <> +u:
      match done:
        case True{}: acc
        case False{}:
          +hit = ow_in(j, Ty.sh_faces(nth_sh(Ty.brep_shs(t), Ty.hsh_idx(h))))
          ow_cav_zz(u, hit, Bool.pick(OW, hit, OW{ti, Ty.hsh_idx(h), False{}, True{}}, acc), t, j, ti)

def ow_cav(+t: Ty.Brep, +j: Nat, cs: List<&2, Ty.HShell>, +ti: Nat) -> OW:
  ow_cav_zz(cs, False{}, OW{ti, 0n, False{}, False{}}, t, j, ti)

def cav_flip_fas(xs: List<&2, Ty.Face>, +nf: Nat, +at: Nat) -> List<&2, Ty.Face>:
  match xs:
    case []: []
    case Ty.Fa{g, su, ls, +same, slv, sla} <> t:
      Ty.Fa{g, su, ls, Bool.pick(Bool, Nat.is_lt(at, nf), same, Bool.not(same)), slv, sla} <>
        cav_flip_fas(t, nf, Nat.add(at, 1n))

def hl_ids_go(hs: List<&2, Ty.HLoop>, +acc: List<&2, Nat>) -> List<&2, Nat>:
  match hs:
    case []: acc
    case h <> t: hl_ids_go(t, Ty.hlp_idx(h) <> acc)

def cav_floops(fs: List<&2, Ty.Face>, +nf: Nat, +at: Nat) -> List<&2, Nat>:
  match fs:
    case []: []
    case Ty.Fa{g, su, ls, same, slv, sla} <> t:
      List.append(&2, Nat, Bool.pick(List<&2, Nat>, Nat.is_lt(at, nf), [], hl_ids_go(ls, [])),
        cav_floops(t, nf, Nat.add(at, 1n)))

def hc_ids_go(hs: List<&2, Ty.HCoedge>, +acc: List<&2, Nat>) -> List<&2, Nat>:
  match hs:
    case []: acc
    case h <> t: hc_ids_go(t, Ty.hc_idx(h) <> acc)

def cav_fces(ls: List<&2, Ty.Loop>, +fl: List<&2, Nat>, +at: Nat) -> List<&2, Nat>:
  match ls:
    case []: []
    case Ty.Lp{g, ces, k} <> t:
      List.append(&2, Nat, Bool.pick(List<&2, Nat>, n_has(fl, at), hc_ids_go(ces, []), []),
        cav_fces(t, fl, Nat.add(at, 1n)))

def ce_flip(c: Ty.Coedge) -> Ty.Coedge:
  Ty.Ce{g, e, f, tr} = c
  Ty.Ce{g, e, Bool.not(f), tr}

def ces_mir(xs: List<&2, Ty.Coedge>) -> List<&2, Ty.Coedge>:
  match xs:
    case []: []
    case h <> t: ce_flip(h) <> ces_mir(t)

def lps_mir(xs: List<&2, Ty.Loop>) -> List<&2, Ty.Loop>:
  match xs:
    case []: []
    case Ty.Lp{g, ces, k} <> t: Ty.Lp{g, List.reverse(&2, Ty.HCoedge, ces), k} <> lps_mir(t)

def mir_same(s: G.GVal, +same: Bool) -> Bool:
  match s:
    case G.GV_pl{w}: Bool.not(same)
    case G.GV_bp{w}: Bool.not(same)
    case _: same

def fas_mir(xs: List<&2, Ty.Face>) -> List<&2, Ty.Face>:
  match xs:
    case []: []
    case Ty.Fa{g, +s, ls, same, slv, sla} <> t: Ty.Fa{g, s, ls, mir_same(s, same), slv, sla} <> fas_mir(t)

def mir_mat() -> V.Mat3:
  V.M3{F64.neg(1.0f64), 0.0f64, 0.0f64, 0.0f64, 1.0f64, 0.0f64, 0.0f64, 0.0f64, 1.0f64}

def mir_brep(+b: Ty.Brep) -> Ty.Brep:
  +m = mir_mat()
  Ty.Br{xf_vs(m, 0.0f64, 0.0f64, 0.0f64, Ty.brep_vs(b)), xf_es(m, 0.0f64, 0.0f64, 0.0f64, Ty.brep_es(b)), ces_mir(Ty.brep_ces(b)),
    lps_mir(Ty.brep_lps(b)), fas_mir(xf_fas(m, 0.0f64, 0.0f64, 0.0f64, Ty.brep_fas(b))), Ty.brep_shs(b), Ty.brep_sos(b),
    Ty.brep_top(b), Ty.brep_stamp(b)}

def cav_flip_ces(xs: List<&2, Ty.Coedge>, +fc: List<&2, Nat>, +at: Nat) -> List<&2, Ty.Coedge>:
  match xs:
    case []: []
    case +h <> t:
      Bool.pick(Ty.Coedge, n_has(fc, at), ce_flip(h), h) <> cav_flip_ces(t, fc, Nat.add(at, 1n))

def cav_flip_lps(xs: List<&2, Ty.Loop>, +fl: List<&2, Nat>, +at: Nat) -> List<&2, Ty.Loop>:
  match xs:
    case []: []
    case Ty.Lp{g, +ces, k} <> t:
      Ty.Lp{g, Bool.pick(List<&2, Ty.HCoedge>, n_has(fl, at), List.reverse(&2, Ty.HCoedge, ces), ces), k} <>
        cav_flip_lps(t, fl, Nat.add(at, 1n))

def cav_kind_shs(xs: List<&2, Ty.Shell>, +outs: List<&2, Nat>, +nh: Nat, +at: Nat) -> List<&2, Ty.Shell>:
  match xs:
    case []: []
    case Ty.Sh{g, fs, k} <> t:
      +tool = Bool.not(Nat.is_lt(at, nh))
      +outer = n_has(outs, Nat.sub(at, nh))
      Ty.Sh{g, fs, Bool.pick(Ty.ShellKind, tool, Bool.pick(Ty.ShellKind, outer, Ty.SK_inner{},
        Ty.SK_outer{}), k)} <> cav_kind_shs(t, outs, nh, Nat.add(at, 1n))

def cav_add_cav(ss: List<&2, Ty.Solid>, +mi: Nat, +sh: Nat, +at: Nat) -> List<&2, Ty.Solid>:
  match ss:
    case []: []
    case Ty.So{g, ou, +cs} <> t:
      Ty.So{g, ou, Bool.pick(List<&2, Ty.HShell>, Nat.is_eq(at, mi), Ty.HS{sh, 0u64} <> cs, cs)} <>
        cav_add_cav(t, mi, sh, Nat.add(at, 1n))

def cav_add_cavs(+outs: List<&2, Nat>, +conts: List<&2, Nat>, +ss: List<&2, Ty.Solid>, +nh: Nat) -> List<&2, Ty.Solid>:
  match outs:
    case []: ss
    case o <> t:
      match conts:
        case []: ss
        case c <> u: cav_add_cavs(t, u, cav_add_cav(ss, c, Nat.add(o, nh), 0n), nh)

def cav_islands(cs: List<&2, Nat>, +nh: Nat) -> List<&2, Ty.Solid>:
  match cs:
    case []: []
    case c <> t: Ty.So{0u64, Ty.HS{Nat.add(c, nh), 0u64}, []} <> cav_islands(t, nh)

def cav_topsos(rem: Nat, +at: Nat) -> List<&2, Ty.HSolid>:
  match rem:
    case 0n: []
    case 1n+m: Ty.HSo{at, 0u64} <> cav_topsos(m, Nat.add(at, 1n))

def cav_fns_k(w: OW, +conts: List<&2, Nat>, +cavs: List<&2, Nat>, +nso: Nat) -> Nat:
  OW{+ti, +sh, +out, +hit} = w
  Bool.pick(Nat, Bool.and(hit, Bool.not(out)), Nat.add(nso, n_pos(cavs, sh, 0n, 0n)),
    nth_nat(conts, ti))

def cav_ok_conts_zz(cs: List<&2, Nat>, zz: Bool, +nso: Nat) -> Bool:
  match cs:
    case []: zz
    case c <> t:
      match zz:
        case False{}: False{}
        case True{}: cav_ok_conts_zz(t, Nat.is_lt(c, nso), nso)

def cav_ok_conts(cs: List<&2, Nat>, +nso: Nat) -> Bool:
  cav_ok_conts_zz(cs, True{}, nso)

def PV_p(x: PV) -> V.Point:
  PV{p, s, v} = x
  p

def PV_s(x: PV) -> Nat:
  PV{p, s, v} = x
  s

def PV_v(x: PV) -> Nat:
  PV{p, s, v} = x
  v

def cr_go(xs: List<&2, PV>, +prev: PV, first: Bool, +acc: CR) -> CR:
  match xs:
    case []: acc
    case +x <> t:
      +p = PV_p(x)
      +s = PV_s(x)
      +v = PV_v(x)
      +pp = PV_p(prev)
      +sp = PV_s(prev)
      +vp = PV_v(prev)
      +eq = Bool.and(Bool.not(first), pt_eq3(p, pp))
      +intra = Bool.and(eq, Nat.is_eq(s, sp))
      +inter = Bool.and(eq, Bool.not(Nat.is_eq(s, sp)))
      cr_go(t, x, False{},
        CR{Bool.and(CR_ok(acc), Bool.not(intra)), Nat.add(CR_nc(acc), Bool.pick(Nat, inter, 1n, 0n)),
          Bool.pick(Nat, Bool.and(intra, CR_ok(acc)), vp, CR_a(acc)),
          Bool.pick(Nat, Bool.and(intra, CR_ok(acc)), v, CR_b(acc))})

def coin_contact(+b: Ty.Brep) -> CR:
  +nso = nsolids(b)
  +vs = Ty.brep_vs(b)
  +nv = List.length(&2, Ty.Vertex, vs)
  +tb = vs_put(List.reverse(&2, VS, vsmap_of(b)), nv, B.tb_of(Nat, B.rep_n(Nat, nv, nso), nso))
  +ps = pv_so(B.msort(~PV, ~pv_lt, pv_of(vs, tb, 0n)))
  cr_go(ps, PV{V.Pt{0.0f64, 0.0f64, 0.0f64}, nso, 0n}, True{}, CR{True{}, 0n, 0n, 0n})

def vcore_z(+b: Ty.Brep, +fds: List<&2, SO.Fd>, +tg: List<&2, U64>, +et: List<&2, U64>, +sk: List<&2, Bool>,
    +st: List<&2, U64>, +zb: List<&2, I.I>) -> VR:
  f10 cr = stage10_of(b, fuel_of(b)) coin_contact(b)
  vr_stage_z(f10, cr, b, fds, tg, et, sk, st, zb)

def vcore_s(+b: Ty.Brep, +fds: List<&2, SO.Fd>, +tg: List<&2, U64>, +et: List<&2, U64>, +sk: List<&2, Bool>) -> VR:
  vcore_z(b, fds, tg, et, sk, [], [])

def vcore_t(+b: Ty.Brep, +fds: List<&2, SO.Fd>, +tg: List<&2, U64>, +et: List<&2, U64>) -> VR:
  vcore_s(b, fds, tg, et, [])

def vcore_f(+b: Ty.Brep, +fds: List<&2, SO.Fd>) -> VR:
  vcore_t(b, fds, [], [])

def vcore(+b: Ty.Brep) -> VR:
  vcore_f(b, SO.fds_of(b))

def SM_p(x: SM) -> V.Point:
  SM{p, s} = x
  p

def SM_s(x: SM) -> Nat:
  SM{p, s} = x
  s

type CV is Data:
  CV{ ok: Bool, brep: Ty.Brep, fns: List<&2, BD.Fn> }

def sm_dedup_go(+dup: Bool, +x: SM, rest: List<&2, SM>) -> List<&2, SM>:
  match dup:
    case True{}: rest
    case False{}: x <> rest

def sm_dedup(ps: List<&2, SM>) -> List<&2, SM>:
  match ps:
    case []: []
    case +x <> +t:
      sm_dedup_go(sm_has(t, SM_p(x), SM_s(x)), x, sm_dedup(t))

def ag_fold(xs: List<&2, SM>, cs: List<&2, U64>, +acc: AG) -> AG:
  match xs:
    case []: acc
    case x <> t:
      match cs:
        case []: acc
        case +c <> u:
          AG{+ok, +unc, +bad, +ms} = acc
          ag_fold(t, u, AG{ok, Bool.or(unc, U64.is_eq(c, 2u64)), bad, ag_set(ms, SM_s(x), c, 0n)})

def face_p1(+b: Ty.Brep, hs: List<&2, Ty.HFace>) -> Maybe<&2, V.Point>:
  match hs:
    case []: None{}
    case Ty.HF{+fi, g} <> t: fa_v0(b, Ty.fa_loops(nth_fa(Ty.brep_fas(b), fi)))

def fds_clear_zz(fs: List<&2, SO.Fd>, zz: Bool, +bx: List<&2, I.I>) -> Bool:
  match fs:
    case []: zz
    case +f <> t:
      match zz:
        case False{}: False{}
        case True{}: fds_clear_zz(t, Bool.and(SO.fd_ok(f), X.vdisj(SO.fd_bx(f), bx)), bx)

def fds_clear(fs: List<&2, SO.Fd>, +bx: List<&2, I.I>) -> Bool:
  fds_clear_zz(fs, True{}, bx)

def sm_full(+b: Ty.Brep, +ou: Ty.HShell, +sub: List<&2, SO.Fd>, +at: Nat) -> List<&2, SM>:
  sm_dedup(List.append(&2, SM, sm_tag(solid_pts(b, ou), at), sm_int_fd(sub, at)))

def sm_one(mp: Maybe<&2, V.Point>, +b: Ty.Brep, +ou: Ty.HShell, +sub: List<&2, SO.Fd>, +at: Nat) -> List<&2, SM>:
  match mp:
    case None{}: sm_full(b, ou, sub, at)
    case Some{p}: [SM{p, at}]

def sm_sol(clear: Bool, +b: Ty.Brep, +ou: Ty.HShell, +sub: List<&2, SO.Fd>, +at: Nat) -> List<&2, SM>:
  match clear:
    case True{}: sm_one(face_p1(b, Ty.sh_faces(nth_sh(Ty.brep_shs(b), Ty.hsh_idx(ou)))), b, ou, sub, at)
    case False{}: sm_full(b, ou, sub, at)

def sm_clear(+sub: List<&2, SO.Fd>, +fds: List<&2, SO.Fd>, +eps: F64) -> Bool:
  +bs = SO.bbox(sub, [])
  Bool.and(Nat.is_eq(List.length(&2, I.I, bs), 3n), fds_clear(fds, SO.wide(bs, eps)))

def sm_all(+b: Ty.Brep, +fds: List<&2, SO.Fd>, +eps: F64, +own: List<&2, SO.Fd>, ss: List<&2, Ty.Solid>, +at: Nat) -> List<&2, SM>:
  match ss:
    case []: []
    case Ty.So{g, +ou, +cs} <> t:
      +sub = fds_sub(own, sh_ids(ou, cs))
      List.append(&2, SM, sm_sol(sm_clear(sub, fds, eps), b, ou, sub, at),
        sm_all(b, fds, eps, own, t, Nat.add(at, 1n)))

def ag_run(+b: Ty.Brep, +fds: List<&2, SO.Fd>, +bb: List<&2, I.I>, +own: List<&2, SO.Fd>) -> AG:
  +xs = sm_all(b, fds, F64.mul(SO.eps_of(bb), 4.0f64), own, Ty.brep_sos(b), 0n)
  ag_fold(xs, cj_run(fds, bb, xs), AG{True{}, False{}, 0n, ag_masks(nsolids(b))})

def CV_ok(c: CV) -> Bool:
  CV{ok, brep, fns} = c
  ok

def CV_brep(c: CV) -> Ty.Brep:
  CV{ok, brep, fns} = c
  brep

def CV_fns(c: CV) -> List<&2, BD.Fn>:
  CV{ok, brep, fns} = c
  fns

def OW_hit(w: OW) -> Bool:
  OW{ti, sh, out, hit} = w
  hit

def ow_so_step(in_ou: Bool, +t: Ty.Brep, +j: Nat, +ou: Ty.HShell, +cs: List<&2, Ty.HShell>, +ti: Nat) -> OW:
  match in_ou:
    case True{}: OW{ti, Ty.hsh_idx(ou), True{}, True{}}
    case False{}: ow_cav(t, j, cs, ti)

def ow_go_zz(ss: List<&2, Ty.Solid>, done: Bool, +acc: OW, +t: Ty.Brep, +j: Nat, +ti: Nat) -> OW:
  match ss:
    case []: Bool.pick(OW, done, acc, OW{ti, 0n, True{}, False{}})
    case Ty.So{g, +ou, +cs} <> s:
      match done:
        case True{}: acc
        case False{}:
          +w = ow_so_step(ow_in(j, Ty.sh_faces(nth_sh(Ty.brep_shs(t), Ty.hsh_idx(ou)))), t, j, ou, cs, ti)
          +hit = OW_hit(w)
          ow_go_zz(s, hit, Bool.pick(OW, hit, w, acc), t, j, Nat.add(ti, 1n))

def ow_go(+t: Ty.Brep, +j: Nat, ss: List<&2, Ty.Solid>, +ti: Nat) -> OW:
  ow_go_zz(ss, False{}, OW{ti, 0n, True{}, False{}}, t, j, ti)

def cav_fns_go(+t: Ty.Brep, +nd: U64, +tool: U64, +conts: List<&2, Nat>, +cavs: List<&2, Nat>,
    +nso: Nat, rem: Nat, +at: Nat) -> List<&2, BD.Fn>:
  match rem:
    case 0n: []
    case 1n+m:
      fn_created(nd, cav_fns_k(ow_go(t, at, Ty.brep_sos(t), 0n), conts, cavs, nso), at, tool) <>
        cav_fns_go(t, nd, tool, conts, cavs, nso, m, Nat.add(at, 1n))

def cav_build(+m: Ty.Brep, +mfns: List<&2, BD.Fn>, +t: Ty.Brep, +nd: U64, +tool: U64,
    +conts: List<&2, Nat>) -> CV:
  +bc = brep_append(m, t)
  +nf = List.length(&2, Ty.Face, Ty.brep_fas(m))
  +nh = List.length(&2, Ty.Shell, Ty.brep_shs(m))
  +nso = nsolids(m)
  +outs = cav_outs(t, Ty.brep_sos(t))
  +cavs = cav_cavs(t, Ty.brep_sos(t))
  +msos = cav_add_cavs(outs, conts, Ty.brep_sos(m), nh)
  +iss = cav_islands(cavs, nh)
  +shl = Ty.cp_shells(Ty.brep_top(m))
  +fas = Ty.brep_fas(bc)
  +lps = Ty.brep_lps(bc)
  +fl = cav_floops(fas, nf, 0n)
  CV{True{},
    restamp(Ty.Br{Ty.brep_vs(bc), Ty.brep_es(bc), cav_flip_ces(Ty.brep_ces(bc), cav_fces(lps, fl, 0n), 0n),
      cav_flip_lps(lps, fl, 0n),
      cav_flip_fas(fas, nf, 0n), cav_kind_shs(Ty.brep_shs(bc), outs, nh, 0n),
      List.append(&2, Ty.Solid, msos, iss),
      Ty.Cp{cav_topsos(Nat.add(nso, List.length(&2, Ty.Solid, iss)), 0n), shl}, 0u64}),
    List.append(&2, BD.Fn, mfns,
      cav_fns_go(t, nd, tool, conts, cavs, nso, List.length(&2, Ty.Face, Ty.brep_fas(t)), 0n))}

def cavity_go(ok: Bool, +m: Ty.Brep, +mfns: List<&2, BD.Fn>, +t: Ty.Brep, +nd: U64, +tool: U64,
    +conts: List<&2, Nat>) -> CV:
  match ok:
    case True{}: cav_build(m, mfns, t, nd, tool, conts)
    case False{}: CV{False{}, Ty.brep_empty(), []}

def cavity(+m: Ty.Brep, +mfns: List<&2, BD.Fn>, +t: Ty.Brep, +mfds: List<&2, SO.Fd>,
    +mbb: List<&2, I.I>, +nd: U64, +tool: U64) -> CV:
  +conts = cav_conts(t, Ty.brep_sos(t), mfds, mbb, m)
  cavity_go(cav_ok_conts(conts, nsolids(m)), m, mfns, t, nd, tool, conts)

def VR_stage(v: VR) -> U64:
  VR{ok, stage, nc, code, a, b} = v
  stage

def VR_nc(v: VR) -> Nat:
  VR{ok, stage, nc, code, a, b} = v
  nc

def VR_code(v: VR) -> String:
  VR{ok, stage, nc, code, a, b} = v
  code

def VR_a(v: VR) -> Nat:
  VR{ok, stage, nc, code, a, b} = v
  a

def VR_b(v: VR) -> Nat:
  VR{ok, stage, nc, code, a, b} = v
  b

def AG_unc(g: AG) -> Bool:
  AG{ok, unc, bad, masks} = g
  unc

def AG_masks(g: AG) -> List<&2, U64>:
  AG{ok, unc, bad, masks} = g
  masks

def BX_x0(b: BX) -> F64:
  BX{x0, x1, y0, y1, z0, z1} = b
  x0

def BX_x1(b: BX) -> F64:
  BX{x0, x1, y0, y1, z0, z1} = b
  x1

def BX_y0(b: BX) -> F64:
  BX{x0, x1, y0, y1, z0, z1} = b
  y0

def BX_y1(b: BX) -> F64:
  BX{x0, x1, y0, y1, z0, z1} = b
  y1

def BX_z0(b: BX) -> F64:
  BX{x0, x1, y0, y1, z0, z1} = b
  z0

def BX_z1(b: BX) -> F64:
  BX{x0, x1, y0, y1, z0, z1} = b
  z1

def Out_fk(o: Out) -> List<&2, SO.KF>:
  Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat, fc, fm, sh, ho, nct, proof, del, fk} = o
  fk

def Out_ok(o: Out) -> Bool:
  Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat,
    fc, fm, sh, ho, nct, proof, del, fk1} = o
  ok

def Out_kind(o: Out) -> U64:
  Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat,
    fc, fm, sh, ho, nct, proof, del, fk2} = o
  kind

def Out_what(o: Out) -> String:
  Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat,
    fc, fm, sh, ho, nct, proof, del, fk3} = o
  what

def Out_loc(o: Out) -> String:
  Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat,
    fc, fm, sh, ho, nct, proof, del, fk4} = o
  loc

def Out_why(o: Out) -> String:
  Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat,
    fc, fm, sh, ho, nct, proof, del, fk5} = o
  why

def Out_fix(o: Out) -> String:
  Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat,
    fc, fm, sh, ho, nct, proof, del, fk6} = o
  fix

def Out_carry(o: Out) -> U64:
  Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat,
    fc, fm, sh, ho, nct, proof, del, fk7} = o
  carry

def Out_brep(o: Out) -> Ty.Brep:
  Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat,
    fc, fm, sh, ho, nct, proof, del, fk8} = o
  brep

def Out_cells(o: Out) -> List<&2, BD.Cl>:
  Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat,
    fc, fm, sh, ho, nct, proof, del, fk9} = o
  cells

def Out_fns(o: Out) -> List<&2, BD.Fn>:
  Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat,
    fc, fm, sh, ho, nct, proof, del, fk10} = o
  fns

def Out_rv(o: Out) -> List<&2, F.Lp>:
  Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat,
    fc, fm, sh, ho, nct, proof, del, fk11} = o
  rv

def Out_nc(o: Out) -> Nat:
  Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat,
    fc, fm, sh, ho, nct, proof, del, fk12} = o
  nc

def Out_vol(o: Out) -> I.I:
  Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat,
    fc, fm, sh, ho, nct, proof, del, fk13} = o
  vol

def Out_area(o: Out) -> I.I:
  Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat,
    fc, fm, sh, ho, nct, proof, del, fk14} = o
  area

def Out_bb(o: Out) -> BX:
  Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat,
    fc, fm, sh, ho, nct, proof, del, fk15} = o
  bb

def Out_lin(o: Out) -> F64:
  Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat,
    fc, fm, sh, ho, nct, proof, del, fk16} = o
  lin

def Out_hasm(o: Out) -> Bool:
  Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat,
    fc, fm, sh, ho, nct, proof, del, fk17} = o
  hasm

def Out_mat(o: Out) -> U64:
  Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat,
    fc, fm, sh, ho, nct, proof, del, fk18} = o
  mat

def Out_fc(o: Out) -> Nat:
  Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat,
    fc, fm, sh, ho, nct, proof, del, fk19} = o
  fc

def Out_fm(o: Out) -> Nat:
  Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat,
    fc, fm, sh, ho, nct, proof, del, fk20} = o
  fm

def Out_sh(o: Out) -> Nat:
  Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat,
    fc, fm, sh, ho, nct, proof, del, fk21} = o
  sh

def Out_ho(o: Out) -> Nat:
  Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat,
    fc, fm, sh, ho, nct, proof, del, fk22} = o
  ho

def Out_proof(o: Out) -> String:
  Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat,
    fc, fm, sh, ho, nct, proof, del, fk24} = o
  proof

def Out_del(o: Out) -> List<&2, Del>:
  Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat,
    fc, fm, sh, ho, nct, proof, del, fk25} = o
  del

def cells_shift(cs: List<&2, BD.Cl>, +n: Nat) -> List<&2, BD.Cl>:
  match cs:
    case []: []
    case BD.Cl{id, +par, nd, k, lp, mat, lo, hi} <> t:
      BD.Cl{Nat.add(id, n), Bool.pick(Nat, Nat.is_eq(par, 0n), 0n, Nat.add(par, n)), nd, k, lp, mat,
        lo, hi} <> cells_shift(t, n)

def fn_created_here(fs: List<&2, BD.Fn>, +nd: U64) -> Nat:
  match fs:
    case []: 0n
    case +f <> t:
      Nat.add(Bool.pick(Nat, Bool.and(U64.is_eq(fn_role(f), role_created()), U64.is_eq(fn_nd(f), nd)),
        1n, 0n), fn_created_here(t, nd))

def in_brep(x: In) -> Ty.Brep:
  In{brep, cells, fns, m, tx, ty, tz, rv, vol, area, bb, lin, bo, px, fk27} = x
  brep

def in_bo(x: In) -> Bool:
  In{brep, cells, fns, m, tx, ty, tz, rv, vol, area, bb, lin, bo, px, fk28} = x
  bo

def in_lin(x: In) -> F64:
  In{brep, cells, fns, m, tx, ty, tz, rv, vol, area, bb, lin, bo, px, fk29} = x
  lin

def in_bb(x: In) -> BX:
  In{brep, cells, fns, m, tx, ty, tz, rv, vol, area, bb, lin, bo, px, fk30} = x
  bb

def in_fns(x: In) -> List<&2, BD.Fn>:
  In{brep, cells, fns, m, tx, ty, tz, rv, vol, area, bb, lin, bo, px, fk32} = x
  fns

def empty_eab(+op: U64, sameab: Bool) -> U64:
  match sameab:
    case True{}: Bool.pick(U64, U64.is_eq(op, tag_diff()), 3u64, 0u64)
    case False{}: Bool.pick(U64, U64.is_eq(op, tag_union()), 1u64, 3u64)

def empty_ea(+op: U64, eb: Bool, sameab: Bool) -> U64:
  match eb:
    case True{}: 3u64
    case False{}: empty_eab(op, sameab)

def empty_fab(+op: U64, sameab: Bool) -> U64:
  match sameab:
    case True{}: Bool.pick(U64, U64.is_eq(op, tag_diff()), 3u64, 0u64)
    case False{}: Bool.pick(U64, U64.is_eq(op, tag_inter()), 3u64, 0u64)

def empty_fabb(+op: U64, sameab: Bool) -> U64:
  match sameab:
    case True{}: Bool.pick(U64, U64.is_eq(op, tag_diff()), 3u64, 0u64)
    case False{}: 10u64

def empty_fa(+op: U64, eb: Bool, +sameab: Bool) -> U64:
  match eb:
    case True{}: empty_fab(op, sameab)
    case False{}: empty_fabb(op, sameab)

def empty_outcome(+op: U64, +ea: Bool, +eb: Bool, +sameab: Bool) -> U64:
  match ea:
    case True{}: empty_ea(op, eb, sameab)
    case False{}: empty_fa(op, eb, sameab)

def out_empty(+nd: U64, +proof: String, +del: List<&2, Del>) -> Out:
  Out{True{}, 0u64, "", "", "", "", 0u64, Ty.brep_empty(), [], [], [], 0n, I.ipt(0.0f64),
    I.ipt(0.0f64), bx_zero(), 0.0f64, True{}, 3u64, 0n, 0n, 0n, 0n, 0n, proof, del, []}

def out_carry_direct(x: In, +side: U64, +proof: String, +del: List<&2, Del>) -> Out:
  In{+brep, cells, fns, m, tx, ty, tz, rv, vol, area, bb, lin, bo, px, fk33} = x
  Out{True{}, 0u64, "", "", "", "", side, brep, cells, fns, rv, 0n, vol, area, bb, lin, False{}, 3u64,
    0n, 0n, nsolids(brep), genus_of(brep), 0n, proof, del, []}

def out_carry_nct(x: In, +side: U64, +nc: Nat, +proof: String, +del: List<&2, Del>) -> Out:
  In{+brep, cells, fns, m, tx, ty, tz, rv, vol, area, bb, lin, bo, px, fk34} = x
  Out{True{}, 0u64, "", "", "", "", side, brep, cells, fns, rv, 0n, vol, area, bb, lin, False{}, 3u64,
    0n, 0n, nsolids(brep), genus_of(brep), nc, proof, del, []}

def op_carry_nm(+side: U64) -> String:
  Bool.pick(String, U64.is_eq(side, 1u64), "carry-A", "carry-B")

def carry_check_go(ok: Bool, +x: In, +side: U64, +nd: U64, +nc: Nat, +code: String, +a: Nat, +b: Nat,
    +proof: String, +del: List<&2, Del>) -> Out:
  match ok:
    case True{}: out_carry_nct(x, side, nc, proof, del)
    case False{}:
      out_fail(fk_uncertain(), op_carry_nm(side), "node " ++ U64.show(nd),
        "operand-failed-check: " ++ code ++ " " ++ Nat.show(a) ++ " " ++ Nat.show(b),
        "fix the operand so it passes check, then retry the boolean")

def carry_check(+x: In, +side: U64, +nd: U64, v: VR, +proof: String, +del: List<&2, Del>) -> Out:
  VR{+ok, +stage, +nc, +code, +a, +b} = v
  carry_check_go(ok, x, side, nd, nc, code, a, b, proof, del)

def carry_out_go(+bo: Bool, +x: In, +side: U64, +nd: U64, +proof: String, +del: List<&2, Del>) -> Out:
  match bo:
    case True{}: out_carry_direct(x, side, proof, del)
    case False{}: carry_check(x, side, nd, vcore(in_brep(x)), proof, del)

def carry_out(+x: In, +side: U64, +nd: U64, +proof: String, +del: List<&2, Del>) -> Out:
  carry_out_go(in_bo(x), x, side, nd, proof, del)

def in_px(x: In) -> Bool:
  In{brep, cells, fns, m, tx, ty, tz, rv, vol, area, bb, lin, bo, px, fk31} = x
  px

def admit_code(+sha: Bool, +shb: Bool, +faa: U64, +fab: U64, +eda: U64, +edb: U64) -> U64:
  Bool.pick(U64, sha, 1u64, Bool.pick(U64, shb, 2u64,
    Bool.pick(U64, Bool.not(U64.is_eq(faa, 0u64)), 3u64, Bool.pick(U64, Bool.not(U64.is_eq(fab, 0u64)), 4u64,
      Bool.pick(U64, Bool.not(U64.is_eq(eda, 0u64)), 5u64, Bool.pick(U64, Bool.not(U64.is_eq(edb, 0u64)),
        6u64, 0u64))))))

def admit_fail(+op: U64, +code: U64, +a: In, +b: In, +nd: U64, +an: U64, +bn: U64) -> Out:
  +nm = op_name(op)
  Bool.pick(Out, U64.is_eq(code, 1u64),
    out_fail(fk_unsupported(), nm, "node " ++ U64.show(an),
      "open-shell-operand: booleans are closed-solid operators", "close the shell or pick a solid operand"),
    Bool.pick(Out, U64.is_eq(code, 2u64),
      out_fail(fk_unsupported(), nm, "node " ++ U64.show(bn),
        "open-shell-operand: booleans are closed-solid operators", "close the shell or pick a solid operand"),
      Bool.pick(Out, U64.is_eq(code, 3u64),
        out_fail(fk_unsupported(), nm,
          "node " ++ U64.show(an) ++ " face " ++ Nat.show(admit_fas_at(Ty.brep_fas(in_brep(a)), 0n)),
          surf_why(admit_fas(Ty.brep_fas(in_brep(a)), 0n)) ++ ": face outside the admitted domain",
          "boolean operands need plane, cylinder, cone, sphere, torus or flat-patch faces"),
        Bool.pick(Out, U64.is_eq(code, 4u64),
          out_fail(fk_unsupported(), nm,
            "node " ++ U64.show(bn) ++ " face " ++ Nat.show(admit_fas_at(Ty.brep_fas(in_brep(b)), 0n)),
            surf_why(admit_fas(Ty.brep_fas(in_brep(b)), 0n)) ++ ": face outside the admitted domain",
            "boolean operands need plane, cylinder, cone, sphere, torus or flat-patch faces"),
          Bool.pick(Out, U64.is_eq(code, 5u64),
            out_fail(fk_unsupported(), nm,
              "node " ++ U64.show(an) ++ " edge " ++ Nat.show(admit_eds_at(Ty.brep_es(in_brep(a)), 0n)),
              "edge-kind-not-supported: edge outside the admitted domain",
              "boolean operands need line, cubic, circle or rational-quadratic edges"),
            out_fail(fk_unsupported(), nm,
              "node " ++ U64.show(bn) ++ " edge " ++ Nat.show(admit_eds_at(Ty.brep_es(in_brep(b)), 0n)),
              "edge-kind-not-supported: edge outside the admitted domain",
              "boolean operands need line, cubic, circle or rational-quadratic edges"))))))

def in_fk(x: In) -> B.Tb<&2, SO.KF>:
  In{brep, cells, fns, m, tx, ty, tz, rv, vol, area, bb, lin, bo, px, fk} = x
  fk

def bake_of(x: In) -> Ty.Brep:
  In{brep, cells, fns, m, tx, ty, tz, rv, vol, area, bb, lin, bo, px, fk35} = x
  xf_brep(m, tx, ty, tz, brep)

def intersect_fail(+nd: U64, +an: U64, +bn: U64, v: VR) -> Out:
  VR{ok, +stage, nc, +code, +a, +b} = v
  Bool.pick(Out, Bool.and(Bool.not(U64.is_eq(stage, 0u64)), Bool.not(U64.is_eq(stage, 10u64))),
    out_fail(fk_uncertain(), "intersect", "node " ++ U64.show(nd),
      "intersect-rejected: c04-" ++ stage_why(stage) ++ " on the combined boundary",
      "the two bodies meet too closely to tell apart here; overlap them clearly or move them apart"),
    Bool.pick(Out, U64.is_eq(stage, 10u64),
      out_fail(fk_uncertain(), "intersect", "node " ++ U64.show(nd),
        "coincident-vertices " ++ Nat.show(a) ++ " " ++ Nat.show(b) ++ " within one operand after baking",
        "the two bodies meet too closely to tell apart here; overlap them clearly or move them apart"),
      Bool.pick(Out, is_uncertain_code(code),
        out_fail(fk_uncertain(), "intersect", "node " ++ U64.show(nd),
          code ++ " " ++ Nat.show(a) ++ " " ++ Nat.show(b) ++ " between nodes " ++ U64.show(an) ++
            " and " ++ U64.show(bn),
          "separate the operands or nest one inside the other"),
        Bool.pick(Out, is_unsupported_code(code),
          out_fail(fk_unsupported(), "intersect", "node " ++ U64.show(nd),
            code ++ " " ++ Nat.show(a) ++ " " ++ Nat.show(b), "the two bodies meet too closely to tell apart here; overlap them clearly or move them apart"),
          Bool.pick(Out, is_transverse_code(code),
            out_fail(fk_unsupported(), "intersect", "node " ++ U64.show(nd),
              "boundaries-cross-or-overlap: " ++ code ++ " " ++ Nat.show(a) ++ " " ++ Nat.show(b) ++
                " between nodes " ++ U64.show(an) ++ " and " ++ U64.show(bn),
              "move the operands apart or nest one inside the other; general intersecting booleans need face splitting"),
            out_fail(fk_uncertain(), "intersect", "node " ++ U64.show(nd),
              "unknown-finding: " ++ code ++ " " ++ Nat.show(a) ++ " " ++ Nat.show(b) ++
                " between nodes " ++ U64.show(an) ++ " and " ++ U64.show(bn),
              "the two bodies meet too closely to tell apart here; overlap them clearly or move them apart"))))))

def rel_has_zz(rs: List<&2, U64>, zz: Bool, +c: U64) -> Bool:
  match rs:
    case []: zz
    case r <> t:
      match zz:
        case True{}: True{}
        case False{}: rel_has_zz(t, U64.is_eq(r, c), c)

def rel_has(rs: List<&2, U64>, +c: U64) -> Bool:
  rel_has_zz(rs, False{}, c)

def rel_why(+ra: List<&2, U64>, +rb: List<&2, U64>) -> String:
  Bool.pick(String, Bool.or(rel_has(ra, 3u64), rel_has(rb, 3u64)),
    "boundaries-cross-or-overlap: one solid samples strictly inside and outside the other",
    "contact-not-certified")

def vcode(v: VR) -> String:
  VR{ok, +stage, nc, +code, +a, +b} = v
  Bool.pick(String, Bool.not(U64.is_eq(stage, 0u64)), "c04-" ++ stage_why(stage),
    code ++ " " ++ Nat.show(a) ++ " " ++ Nat.show(b))

def k1vol(+op: U64, +va: I.I, +vb: I.I) -> I.I:
  +la = I.i_lo(va)
  +lb = I.i_lo(vb)
  +ha = I.i_hi(va)
  +hb = I.i_hi(vb)
  +lo = F64.max(la, lb)
  +hi = F64.add(ha, hb)
  Bool.pick(I.I, U64.is_eq(op, tag_union()), I.I{lo, hi},
    Bool.pick(I.I, U64.is_eq(op, tag_diff()), I.I{0.0f64, ha},
      I.I{0.0f64, F64.min(ha, hb)}))

def k1area(+aa: I.I, +ab: I.I) -> I.I:
  +ha = I.i_hi(aa)
  +hb = I.i_hi(ab)
  +s = F64.add(ha, hb)
  I.I{0.0f64, s}

def k1outc(+op: U64) -> U64:
  Bool.pick(U64, U64.is_eq(op, tag_union()), 2u64,
    Bool.pick(U64, U64.is_eq(op, tag_diff()), 4u64, 0u64))

def k1proof(+r: K1.KR) -> String:
  "k1-crossing-certified V" ++ Nat.show(K1.kr_nv(r)) ++ " E" ++ Nat.show(K1.kr_ne(r))
    ++ " F" ++ Nat.show(K1.kr_nf(r)) ++ " S" ++ Nat.show(K1.kr_nc(r))

type LK is Data:
  LK{ sd: U64, j: Nat, f: BD.Fn }

def lk_sd(+x: LK) -> U64:
  LK{sd, j, f} = x
  sd

def lk_j(+x: LK) -> Nat:
  LK{sd, j, f} = x
  j

def lk_f(+x: LK) -> BD.Fn:
  LK{sd, j, f} = x
  f

def fd_cmp(a: SO.Fd, b: SO.Fd) -> B.Sgn:
  +ia = SO.fd_fi(a)
  +ib = SO.fd_fi(b)
  B.sgn_pick(Nat.is_lt(ia, ib), Nat.is_lt(ib, ia))

def fd_so(s: B.So<&2, SO.Fd>) -> List<&2, SO.Fd>:
  B.So{ok, xs} = s
  xs

def fd_tb(+fs: List<&2, SO.Fd>) -> B.Tb<&2, SO.Fd>:
  B.tb_of(SO.Fd, fd_so(B.msort(~SO.Fd, ~fd_cmp, fs)), SO.fd_dflt())

def fd_at(+t: B.Tb<&2, SO.Fd>, +i: Nat) -> SO.Fd:
  B.tb_get(SO.Fd, t, U32.from_nat(i))

def fn_tb(+fs: List<&2, BD.Fn>) -> B.Tb<&2, BD.Fn>:
  B.tb_of(BD.Fn, fs, BD.Fn{0u64, 0n, role_created(), 0n, 0n})

def fn_at(+t: B.Tb<&2, BD.Fn>, +i: Nat) -> BD.Fn:
  B.tb_get(BD.Fn, t, U32.from_nat(i))

def src_in(same: Bool, +q: List<&2, I.I>, +f: SO.Fd) -> Bool:
  match same:
    case True{}: U64.is_eq(Mm.member(SO.fd_fc(f), q, SO.fd_im(f)), 1u64)
    case False{}: False{}

def src_hit_go(disj: Bool, +q: List<&2, I.I>, +g: G.GVal, +f: SO.Fd) -> Bool:
  match disj:
    case True{}: False{}
    case False{}: src_in(S.coincide(SO.fd_g(f), g), q, f)

def src_hit(+q: List<&2, I.I>, +g: G.GVal, +f: SO.Fd) -> Bool:
  src_hit_go(X.vdisj(SO.fd_bx(f), q), q, g, f)

def src_found(+q: List<&2, I.I>, +fns: B.Tb<&2, BD.Fn>, +sd: U64, +i: Nat) -> LK:
  LK{sd, Nat.sub(i, 1n), fn_at(fns, Nat.sub(i, 1n))}

def src_pick(hit: Bool, +q: List<&2, I.I>, +fns: B.Tb<&2, BD.Fn>, +sd: U64, +i: Nat, +dflt: LK) -> LK:
  match hit:
    case True{}: src_found(q, fns, sd, i)
    case False{}: dflt

def src_pick_m(hit: Bool, +q: List<&2, I.I>, +fns: B.Tb<&2, BD.Fn>, +sd: U64, +i: Nat) -> Maybe<&2, LK>:
  match hit:
    case True{}: Some{src_found(q, fns, sd, i)}
    case False{}: None{}

def src_go(+n: Nat, +hit: Bool, +q: List<&2, I.I>, +g: G.GVal, +fds: B.Tb<&2, SO.Fd>, +fns: B.Tb<&2, BD.Fn>, +sd: U64,
    +i: Nat, +dflt: LK) -> LK:
  match n:
    case 0n: src_pick(hit, q, fns, sd, i, dflt)
    case 1n+m:
      match hit:
        case True{}: src_found(q, fns, sd, i)
        case False{}: src_go(m, src_hit(q, g, fd_at(fds, i)), q, g, fds, fns, sd, Nat.add(i, 1n), dflt)

def src_go_m(+n: Nat, +hit: Bool, +q: List<&2, I.I>, +g: G.GVal, +fds: B.Tb<&2, SO.Fd>, +fns: B.Tb<&2, BD.Fn>, +sd: U64,
    +i: Nat) -> Maybe<&2, LK>:
  match n:
    case 0n: src_pick_m(hit, q, fns, sd, i)
    case 1n+m:
      match hit:
        case True{}: Some{src_found(q, fns, sd, i)}
        case False{}: src_go_m(m, src_hit(q, g, fd_at(fds, i)), q, g, fds, fns, sd, Nat.add(i, 1n))

def src_or_b(ma: Maybe<&2, LK>, +q: List<&2, I.I>, +g: G.GVal, +fb: B.Tb<&2, SO.Fd>, +nb: B.Tb<&2, BD.Fn>,
    +kb: Nat, +nd: U64, +fi: Nat) -> LK:
  match ma:
    case Some{lk}: lk
    case None{}: src_go(kb, False{}, q, g, fb, nb, 1u64, 0n, LK{2u64, fi, BD.Fn{nd, 0n, role_created(), fi, 0n}})

def src_of(m: Maybe<&2, List<&2, I.I>>, +g: G.GVal, +fa: B.Tb<&2, SO.Fd>, +na: B.Tb<&2, BD.Fn>, +ka: Nat,
    +fb: B.Tb<&2, SO.Fd>, +nb: B.Tb<&2, BD.Fn>, +kb: Nat, +nd: U64, +fi: Nat) -> LK:
  match m:
    case None{}: LK{2u64, fi, BD.Fn{nd, 0n, role_created(), fi, 0n}}
    case Some{+q}:
      src_or_b(src_go_m(ka, False{}, q, g, fa, na, 0u64, 0n), q, g, fb, nb, kb, nd, fi)

def nats(n: Nat, +i: Nat) -> List<&2, Nat>:
  match n:
    case 0n: []
    case 1n+m: i <> nats(m, Nat.add(i, 1n))

type LC is Data:
  LC{ fr: B.Tb<&2, SO.Fd>, fa: B.Tb<&2, SO.Fd>, na: B.Tb<&2, BD.Fn>, ka: Nat, fb: B.Tb<&2, SO.Fd>,
    nb: B.Tb<&2, BD.Fn>, kb: Nat, nd: U64, xc: Ty.Ix, ta: B.Tr<&2, SO.KF>, tb: B.Tr<&2, SO.KF> }

def lk_fb(mb: Maybe<&2, Nat>, +fr: B.Tb<&2, SO.Fd>, +fa: B.Tb<&2, SO.Fd>, +na: B.Tb<&2, BD.Fn>, +ka: Nat,
    +fb: B.Tb<&2, SO.Fd>, +nb: B.Tb<&2, BD.Fn>, +kb: Nat, +nd: U64, +i: Nat) -> LK:
  match mb:
    case Some{+j}: LK{1u64, j, fn_at(nb, j)}
    case None{}:
      +f = fd_at(fr, i)
      src_of(SO.interior(f), SO.fd_g(f), fa, na, ka, fb, nb, kb, nd, i)

def lk_fa(ma: Maybe<&2, Nat>, +fk: SO.KA, +tb: B.Tr<&2, SO.KF>, +fr: B.Tb<&2, SO.Fd>, +fa: B.Tb<&2, SO.Fd>,
    +na: B.Tb<&2, BD.Fn>, +ka: Nat, +fb: B.Tb<&2, SO.Fd>, +nb: B.Tb<&2, BD.Fn>, +kb: Nat, +nd: U64, +i: Nat) -> LK:
  match ma:
    case Some{+j}: LK{0u64, j, fn_at(na, j)}
    case None{}: lk_fb(SO.kfind_fi(fk, tb), fr, fa, na, ka, fb, nb, kb, nd, i)

def lk_one(+c: LC, +i: Nat) -> LK:
  LC{+fr, +fa, +na, +ka, +fb, +nb, +kb, +nd, +xc, +ta, +tb} = c
  +fk = SO.fkey(Ty.ix_fa_raw(xc, i), xc)
  lk_fa(SO.kfind_fi(fk, ta), fk, tb, fr, fa, na, ka, fb, nb, kb, nd, i)

def lk_job(c: LC, i: Nat) -> LK:
  lk_one(c, i)

def lks_go(+n: Nat, +i: Nat, +fr: B.Tb<&2, SO.Fd>, +bc: Ty.Brep, +fa: B.Tb<&2, SO.Fd>, +na: B.Tb<&2, BD.Fn>,
    +ka: Nat, +fb: B.Tb<&2, SO.Fd>, +nb: B.Tb<&2, BD.Fn>, +kb: Nat, +nd: U64,
    +ta: B.Tr<&2, SO.KF>, +tb: B.Tr<&2, SO.KF>) -> List<&2, LK>:
  B.pmap_g(~Nat, ~LC, ~LK, ~lk_job, 1, LC{fr, fa, na, ka, fb, nb, kb, nd, Ty.ix_of(bc), ta, tb}, nats(n, i))

def lk_same(+a: LK, +b: LK) -> Bool:
  Bool.and(U64.is_eq(lk_sd(a), lk_sd(b)), Nat.is_eq(lk_j(a), lk_j(b)))

def lk_count(xs: List<&2, LK>, +x: LK, +n: Nat) -> Nat:
  match xs:
    case []: n
    case +h <> +t: lk_count(t, x, Bool.pick(Nat, lk_same(h, x), Nat.add(n, 1n), n))

def fn_piece(+f: BD.Fn, +p: Nat) -> BD.Fn:
  BD.Fn{+nd, +k, +role, +i, +j} = f
  BD.Fn{nd, k, U64.add(role, U64.mul(8u64, U64.from_nat(Nat.add(p, 1n)))), i, j}

def lk_fns(xs: List<&2, LK>, +all: List<&2, LK>, +seen: List<&2, LK>) -> List<&2, BD.Fn>:
  match xs:
    case []: []
    case +h <> +t:
      +tot = lk_count(all, h, 0n)
      +p = lk_count(seen, h, 0n)
      Bool.pick(BD.Fn, Nat.is_lt(1n, tot), fn_piece(lk_f(h), p), lk_f(h)) <> lk_fns(t, all, h <> seen)

def k1_fns_fk(+bc: Ty.Brep, +fdc: List<&2, SO.Fd>, +ba: Ty.Brep, +fda: List<&2, SO.Fd>, +na: List<&2, BD.Fn>,
    +kfsa: List<&2, SO.KF>, +bb: Ty.Brep, +fdb: List<&2, SO.Fd>, +nb: List<&2, BD.Fn>, +kfsb: List<&2, SO.KF>, +nd: U64) -> List<&2, BD.Fn>:
  ta tb = SO.tb_tr(SO.pool_kf(kfsa)) SO.tb_tr(SO.pool_kf(kfsb))
  +ls = lks_go(List.length(&2, Ty.Face, Ty.brep_fas(bc)), 0n, fd_tb(fdc), bc, fd_tb(fda), fn_tb(na),
    List.length(&2, Ty.Face, Ty.brep_fas(ba)), fd_tb(fdb), fn_tb(nb), List.length(&2, Ty.Face, Ty.brep_fas(bb)), nd, ta, tb)
  lk_fns(ls, ls, [])

def k1_fns_f(+bc: Ty.Brep, +fdc: List<&2, SO.Fd>, +ba: Ty.Brep, +fda: List<&2, SO.Fd>, +na: List<&2, BD.Fn>,
    +bb: Ty.Brep, +fdb: List<&2, SO.Fd>, +nb: List<&2, BD.Fn>, +nd: U64) -> List<&2, BD.Fn>:
  kfsa0 kfsb0 = SO.kfs_of(ba, fda) SO.kfs_of(bb, fdb)
  +kfsa = kfsa0
  +kfsb = kfsb0
  k1_fns_fk(bc, fdc, ba, fda, na, kfsa, bb, fdb, nb, kfsb, nd)

def k1_box(+op: U64, +wa: BX, +wb: BX) -> BX:
  Bool.pick(BX, U64.is_eq(op, tag_union()), bx_hull(wa, wb),
    Bool.pick(BX, U64.is_eq(op, tag_inter()), bx_meet(wa, wb), wa))

def k1_out_ok(+op: U64, a: In, b: In, +bc: Ty.Brep, +nd: U64, +nc: Nat, +wa: BX, +wb: BX,
    +proof: String, +ba: Ty.Brep, +bbr: Ty.Brep, +fdc: List<&2, SO.Fd>, +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>,
    +kfsa: List<&2, SO.KF>, +kfsb: List<&2, SO.KF>) -> Out:
  In{brep, +cells, +fns, m, tx, ty, tz, +rv, +vol, area, bb, +lin, bo, pxa, fk36} = a
  In{brep2, cells2, +fns2, m2, tx2, ty2, tz2, +rv2, +vol2, area2, bb2, +lin2, bo2, pxb, fk37} = b
  fn0 tm0 = k1_fns_fk(bc, fdc, ba, fda, fns, kfsa, bbr, fdb, fns2, kfsb, nd) VI.brep_vol(bc)
  +fn = fn0
  +tm = tm0
  +bbx = bx_meet(world_box_f(fdc, F64.max(lin, lin2)), k1_box(op, wa, wb))
  +tok = VI.vr_ok(tm)
  +tvol = Bool.pick(I.I, tok, VI.vr_vol(tm), k1vol(op, vol, vol2))
  +tar = Bool.pick(I.I, tok, VI.vr_ar(tm), k1area(area, area2))
  Out{True{}, 0u64, "", "", "", "", 0u64, bc,
    List.append(&2, BD.Cl, cells, cells_shift(cells2, List.length(&2, BD.Cl, cells))), fn,
    [], 0n, tvol, tar, bbx,
    bake_lin(lin, lin2, bbx), True{}, k1_mat(op, tok, bool_mat(op, k1outc(op), vol, vol2, 1u64), tvol, vol, vol2),
    fn_created_here(fn, nd), 0n, nsolids(bc), genus_of(bc), nc, proof, [], SO.kfs_of(bc, fdc)}

def k1_out_f_fail(is_vl: Bool, +nd: U64, +v: VR) -> Out:
  match is_vl:
    case True{}:
      out_fail(fk_unsupported(), "validate", "node " ++ U64.show(nd),
        "non-manifold-result: the regularized result meets itself at isolated points",
        "BendCAD solids are manifold; change a radius or offset an operand so the contact is not tangent")
    case False{}:
      out_fail(fk_uncertain(), "validate", "node " ++ U64.show(nd),
        "validation-rejected: " ++ vcode(v), "the two bodies meet too closely to tell apart here; overlap them clearly or move them apart")

def k1_out_f_go(ok: Bool, +kr: K1.KR, +op: U64, +a: In, +b: In, +bc: Ty.Brep, +nd: U64, +v: VR,
    +wa: BX, +wb: BX, +ba: Ty.Brep, +bb: Ty.Brep, +fdc: List<&2, SO.Fd>, +fda: List<&2, SO.Fd>,
    +fdb: List<&2, SO.Fd>, +kfsa: List<&2, SO.KF>, +kfsb: List<&2, SO.KF>) -> Out:
  match ok:
    case True{}: k1_out_ok(op, a, b, bc, nd, VR_nc(v), wa, wb, k1proof(kr), ba, bb, fdc, fda, fdb, kfsa, kfsb)
    case False{}: k1_out_f_fail(String.eq(vcode(v), "c04-vertex-link"), nd, v)

def k1_out_f(+kr: K1.KR, +op: U64, +a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep, +nd: U64, +fda: List<&2, SO.Fd>,
    +fdb: List<&2, SO.Fd>) -> Out:
  +wa0 = world_box_f(fda, in_lin(a))
  +wb0 = world_box_f(fdb, in_lin(b))
  +wa = bx_meet(wa0, in_bb(a))
  +wb = bx_meet(wb0, in_bb(b))
  +bc = restamp(k1_el(K1.kr_brep(kr)))
  kfsa0 kfsb0 = SO.kfs_of(ba, fda) SO.kfs_of(bb, fdb)
  +kfsa = kfsa0
  +kfsb = kfsb0
  +fdc = SO.fds_re(bc, SO.pool_kf(List.append(&2, SO.KF, K1.kr_fk(kr),
    List.append(&2, SO.KF, kfsa, kfsb))))
  r0 e0 = SO.rtags_of(bc, SO.vpool(ba, in_fk(a)), SO.vpool(bb, in_fk(b))) SO.etags_of(bc, SO.epool(ba, in_fk(a)), SO.epool(bb, in_fk(b)))
  +tg = SO.tags_or(r0, SO.ltags(bc, ba, bb))
  +zb = zbox_of(wa0, wb0, EM.tol_of(SO.bbox(fdc, [])))
  st sk = SO.ztags_of(bc, fdc, ba, fda, in_fk(a), bb, fdb, in_fk(b), tg, zb) SO.sk_of_any(bc, fdc, tg)
  +v = vcore_z(bc, fdc, tg, e0, sk, st, zb)
  k1_out_f_go(VR_ok(v), kr, op, a, b, bc, nd, v, wa, wb, ba, bb, fdc, fda, fdb, kfsa, kfsb)


def k1_out(+kr: K1.KR, +op: U64, +a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep, +nd: U64) -> Out:
  k1_out_f(kr, op, a, b, ba, bb, nd, SO.fds_of(ba), SO.fds_of(bb))

def k1_curved(+kr: K1.KR) -> Bool:
  U64.is_eq(K1.kr_why(kr), 2u64)

def k1_hxcut(+kr: K1.KR) -> Bool:
  U64.is_eq(K1.kr_why(kr), 88u64)

def k1_curved_out(+nd: U64, +stage: String) -> Out:
  out_fail(fk_unsupported(), stage, "node " ++ U64.show(nd),
    "curved-surface-operand: freeform (curved Bezier or NURBS) faces are not admitted",
    "use plane, cylinder, cone, sphere, torus or flat-patch operands")

def k1_hxcut_out(+nd: U64, +stage: String) -> Out:
  out_fail(fk_unsupported(), stage, "node " ++ U64.show(nd),
    "thread-shell-intersection: boolean tool intersects a modelled helical thread zone",
    "keep downstream features outside the thread root/crest annulus or apply the thread after the intersecting cut")

def out_why_add(o: Out, +x: String) -> Out:
  Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat,
    fc, fm, sh, ho, nct, proof, del, fk26} = o
  Out{ok, kind, what, loc, why ++ x, fix, carry, brep, cells, fns, rv, nc, vol, area, bb, lin, hasm, mat,
    fc, fm, sh, ho, nct, proof, del, []}

def k1_note(+kr: K1.KR) -> String:
  " [k1 reason " ++ U64.show(K1.kr_why(kr)) ++ "]"

def run_k1v_go(ok: Bool, +kr: K1.KR, +op: U64, +a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep, +nd: U64,
    +an: U64, +bn: U64, +v: VR) -> Out:
  match ok:
    case True{}: k1_out(kr, op, a, b, ba, bb, nd)
    case False{}:
      Bool.pick(Out, k1_hxcut(kr), k1_hxcut_out(nd, "intersect"),
        Bool.pick(Out, k1_curved(kr), k1_curved_out(nd, "intersect"),
          out_why_add(intersect_fail(nd, an, bn, v), k1_note(kr))))

def run_k1v(+op: U64, +a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep, +nd: U64, +an: U64,
    +bn: U64, +v: VR) -> Out:
  +kr = GB.gbrun(op, ba, bb)
  run_k1v_go(K1.kr_ok(kr), kr, op, a, b, ba, bb, nd, an, bn, v)

def run_k1r_fb(+has3: Bool, +ra: List<&2, U64>, +rb: List<&2, U64>, +nd: U64, +an: U64,
    +bn: U64) -> Out:
  match has3:
    case True{}:
      out_fail(fk_unsupported(), "classify", "node " ++ U64.show(nd),
        rel_why(ra, rb) ++ " between nodes " ++ U64.show(an) ++ " and " ++ U64.show(bn),
        "move the operands apart or nest one inside the other; general intersecting booleans need face splitting")
    case False{}:
      out_fail(fk_uncertain(), "classify", "node " ++ U64.show(nd),
        rel_why(ra, rb) ++ " between nodes " ++ U64.show(an) ++ " and " ++ U64.show(bn),
        "separate the operands or nest one strictly inside the other")

def run_k1r_hx(hx: Bool, +kr: K1.KR, +has3: Bool, +ra: List<&2, U64>, +rb: List<&2, U64>, +nd: U64,
    +an: U64, +bn: U64) -> Out:
  match hx:
    case True{}: k1_hxcut_out(nd, "classify")
    case False{}: out_why_add(run_k1r_fb(has3, ra, rb, nd, an, bn), k1_note(kr))

def run_k1r_err(cv: Bool, +kr: K1.KR, +has3: Bool, +ra: List<&2, U64>, +rb: List<&2, U64>, +nd: U64,
    +an: U64, +bn: U64) -> Out:
  match cv:
    case True{}: k1_curved_out(nd, "classify")
    case False{}: run_k1r_hx(k1_hxcut(kr), kr, has3, ra, rb, nd, an, bn)

def run_k1r_go(ok: Bool, +kr: K1.KR, +has3: Bool, +ra: List<&2, U64>, +rb: List<&2, U64>, +nd: U64,
    +an: U64, +bn: U64, +op: U64, +a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep) -> Out:
  match ok:
    case True{}: k1_out(kr, op, a, b, ba, bb, nd)
    case False{}: run_k1r_err(k1_curved(kr), kr, has3, ra, rb, nd, an, bn)

def run_k1r(+has3: Bool, +ra: List<&2, U64>, +rb: List<&2, U64>, +nd: U64, +an: U64,
    +bn: U64, +op: U64, +a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep) -> Out:
  +kr = GB.gbrun(op, ba, bb)
  run_k1r_go(K1.kr_ok(kr), kr, has3, ra, rb, nd, an, bn, op, a, b, ba, bb)

def run_k1m_go(ok: Bool, +kr: K1.KR, +op: U64, +a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep, +nd: U64) -> Out:
  match ok:
    case True{}: k1_out(kr, op, a, b, ba, bb, nd)
    case False{}:
      Bool.pick(Out, k1_hxcut(kr), k1_hxcut_out(nd, "classify"),
        Bool.pick(Out, k1_curved(kr), k1_curved_out(nd, "classify"),
          out_why_add(out_fail(fk_unsupported(), "classify", "node " ++ U64.show(nd),
            "mixed-solid-relations: one operand has solids both inside and outside the other",
            "boolean operands with mixed containment need per-solid measures (a C11 item)"), k1_note(kr))))

def run_k1m(+op: U64, +a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep, +nd: U64, +an: U64,
    +bn: U64) -> Out:
  +kr = GB.gbrun(op, ba, bb)
  run_k1m_go(K1.kr_ok(kr), kr, op, a, b, ba, bb, nd)

def append_out(+op: U64, a: In, b: In, +bc: Ty.Brep, +nd: U64, +nc: Nat, +wa: BX, +wb: BX,
    +proof: String, +fk: List<&2, SO.KF>) -> Out:
  In{brep, +cells, fns, m, tx, ty, tz, +rv, +vol, area, bb, lin, bo, pxa, fk38} = a
  In{brep2, cells2, fns2, m2, tx2, ty2, tz2, +rv2, +vol2, area2, bb2, lin2, bo2, pxb, fk39} = b
  +fn = List.append(&2, BD.Fn, fns, fns2)
  +bbx = bx_hull(wa, wb)
  Out{True{}, 0u64, "", "", "", "", 0u64, bc,
    List.append(&2, BD.Cl, cells, cells_shift(cells2, List.length(&2, BD.Cl, cells))), fn,
    [], 0n, I.iadd(vol, vol2), I.iadd(area, area2), bbx,
    bake_lin(lin, lin2, bbx), True{}, bool_mat(op, 2u64, vol, vol2, 0u64),
    fn_created_here(fn, nd), 0n, nsolids(bc), genus_of(bc), nc, proof, [], fk}

def append_valid_go(ok: Bool, +a: In, +b: In, +bc: Ty.Brep, +nd: U64, +wa: BX, +wb: BX, +proof: String,
    +fdc: List<&2, SO.Fd>, +v: VR) -> Out:
  match ok:
    case True{}: append_out(tag_union(), a, b, bc, nd, VR_nc(v), wa, wb, proof, SO.kfs_of(bc, fdc))
    case False{}:
      out_fail(fk_uncertain(), "validate", "node " ++ U64.show(nd),
        "validation-rejected: " ++ vcode(v), "the two bodies meet too closely to tell apart here; overlap them clearly or move them apart")

def append_valid(+a: In, +b: In, +bc: Ty.Brep, +ba: Ty.Brep, +bb: Ty.Brep, +nd: U64, +wa: BX, +wb: BX, +proof: String,
    +fdc: List<&2, SO.Fd>) -> Out:
  r0 e0 = SO.rtags_of(bc, SO.vpool(ba, in_fk(a)), SO.vpool(bb, in_fk(b))) SO.etags_of(bc, SO.epool(ba, in_fk(a)), SO.epool(bb, in_fk(b)))
  +tg = SO.tags_or(r0, SO.ltags(bc, ba, bb))
  +v = vcore_s(bc, fdc, tg, e0, SO.sk_of_any(bc, fdc, tg))
  append_valid_go(VR_ok(v), a, b, bc, nd, wa, wb, proof, fdc, v)

def append_rebox(+op: U64, +a: In, +b: In, +bc: Ty.Brep, +ba: Ty.Brep, +bb: Ty.Brep, +nd: U64,
    +nc: Nat, +pool: B.Tb<&2, SO.KF>) -> Out:
  append_out(op, a, b, bc, nd, nc, world_box(ba, in_lin(a)), world_box(bb, in_lin(b)), "", SO.kfs_of(bc, SO.fds_re(bc, pool)))

def run_append(+a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep, +wa: BX, +wb: BX, +nd: U64,
    +proof: String, +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>) -> Out:
  +bc = brep_append(ba, bb)
  append_valid(a, b, bc, ba, bb, nd, wa, wb, proof,
    SO.fds_re(bc, SO.pool_kf(List.append(&2, SO.KF, SO.kfs_of(ba, fda), SO.kfs_of(bb, fdb)))))

def run_disjoint_go(+is_union: Bool, +is_diff: Bool, +a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep,
    +wa: BX, +wb: BX, +nd: U64, +proof: String, +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>) -> Out:
  match is_union:
    case True{}: run_append(a, b, ba, bb, wa, wb, nd, proof, fda, fdb)
    case False{}:
      match is_diff:
        case True{}: carry_out(a, 1u64, nd, proof, del_classified(in_fns(b)))
        case False{}:
          out_empty(nd, proof, List.append(&2, Del, del_classified(in_fns(a)), del_classified(in_fns(b))))

def run_disjoint(+op: U64, +a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep, +wa: BX, +wb: BX, +nd: U64,
    +an: U64, +bn: U64, +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>) -> Out:
  +proof = "disjoint-boxes A" ++ bx_show(wa) ++ " B" ++ bx_show(wb)
  run_disjoint_go(U64.is_eq(op, tag_union()), U64.is_eq(op, tag_diff()), a, b, ba, bb, wa, wb, nd, proof, fda, fdb)

def cavity_valid_go(ok: Bool, +op: U64, +cells: List<&2, BD.Cl>, +vol: I.I, +area: I.I, +lin: F64,
    +vol2: I.I, +area2: I.I, +lin2: F64, +rb: Ty.Brep, +rf: List<&2, BD.Fn>, +fdc: List<&2, SO.Fd>,
    +nd: U64, +wm: BX, +v: VR) -> Out:
  match ok:
    case True{}:
      Out{True{}, 0u64, "", "", "", "", 0u64, rb, cells, rf, [],
        0n, I.isub(vol, vol2), I.iadd(area, area2), wm, bake_lin(lin, lin2, wm),
        True{}, bool_mat(op, 4u64, vol, vol2, 1u64), fn_created_here(rf, nd), 0n, nsolids(rb),
        genus_of(rb), VR_nc(v), "", [], SO.kfs_of(rb, fdc)}
    case False{}:
      out_fail(fk_uncertain(), "validate", "node " ++ U64.show(nd),
        "validation-rejected: " ++ vcode(v), "the two bodies meet too closely to tell apart here; overlap them clearly or move them apart")

def cavity_valid(+op: U64, a: In, b: In, +ba: Ty.Brep, +cv: CV, +nd: U64, +wm: BX, +pool: B.Tb<&2, SO.KF>) -> Out:
  In{brep, cells, fns, m, tx, ty, tz, +rv, +vol, area, +bb, lin, bo, pxa, +fk40} = a
  In{brep2, cells2, fns2, m2, tx2, ty2, tz2, +rv2, +vol2, area2, bb2, lin2, bo2, pxb, fk41} = b
  +rb = CV_brep(cv)
  +rf = CV_fns(cv)
  +fdc = SO.fds_re(rb, pool)
  +emp = SO.pool_kf([])
  r0 e0 = SO.rtags_of(rb, SO.vpool(ba, fk40), emp) SO.etags_of(rb, SO.epool(ba, fk40), emp)
  +v = vcore_t(rb, fdc, r0, e0)
  cavity_valid_go(VR_ok(v), op, cells, vol, area, lin, vol2, area2, lin2, rb, rf, fdc, nd, wm, v)

def run_cavity_go(+ok: Bool, +op: U64, +a: In, +b: In, +ba: Ty.Brep, +cv: CV, +nd: U64, +wm: BX, +pool: B.Tb<&2, SO.KF>) -> Out:
  match ok:
    case True{}: cavity_valid(op, a, b, ba, cv, nd, wm, pool)
    case False{}:
      out_fail(fk_uncertain(), "assemble",
        "node " ++ U64.show(nd), "no-container-sample: a tool solid has no strictly-inside sample",
        "nest the tool strictly inside the minuend")

def run_cavity(+op: U64, +a: In, +b: In, +ba: Ty.Brep, +bx: Ty.Brep, +nd: U64, +fa: List<&2, SO.Fd>, +pool: B.Tb<&2, SO.KF>) -> Out:
  In{brep, cells, fns, m, tx, ty, tz, rv, vol, area, bb, lin, bo, pxa, fk42} = a
  In{brep2, cells2, fns2, m2, tx2, ty2, tz2, rv2, vol2, area2, bb2, lin2, bo2, pxb, fk43} = b
  +cv = cavity(ba, fns, bx, fa, SO.bbox(fa, []), nd, 1u64)
  run_cavity_go(CV_ok(cv), op, a, b, ba, cv, nd, world_box_f(fa, in_lin(a)), pool)

def run_assemble(+op: U64, +outc: U64, +a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep, +bc: Ty.Brep,
    +nd: U64, +nc: Nat, +fa: List<&2, SO.Fd>, +pool: B.Tb<&2, SO.KF>) -> Out:
  match outc:
    case 0u64: carry_out(a, 1u64, nd, "", del_classified(in_fns(b)))
    case 1u64: carry_out(b, 2u64, nd, "", del_classified(in_fns(a)))
    case 3u64: out_empty(nd, "", List.append(&2, Del, del_classified(in_fns(a)), del_classified(in_fns(b))))
    case 2u64: append_rebox(op, a, b, bc, ba, bb, nd, nc, pool)
    case _: run_cavity(op, a, b, ba, bb, nd, fa, pool)

def run_outcome_go(+bad: Bool, +op: U64, +a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep, +bc: Ty.Brep,
    +outc: U64, +nd: U64, +an: U64, +bn: U64, +nc: Nat, +fa: List<&2, SO.Fd>, +pool: B.Tb<&2, SO.KF>) -> Out:
  match bad:
    case True{}:
      out_fail(fk_uncertain(), "classify", "node " ++ U64.show(nd),
        "inconsistent-classification between nodes " ++ U64.show(an) ++ " and " ++ U64.show(bn),
        "separate the operands or nest one strictly inside the other")
    case False{}: run_assemble(op, outc, a, b, ba, bb, bc, nd, nc, fa, pool)

def run_outcome(+op: U64, a: In, b: In, +ba: Ty.Brep, +bb: Ty.Brep, +bc: Ty.Brep, +ca: U64,
    +cb: U64, +nd: U64, +an: U64, +bn: U64, +nc: Nat, +fa: List<&2, SO.Fd>, +pool: B.Tb<&2, SO.KF>) -> Out:
  +agga = Bool.pick(U64, U64.is_eq(ca, 1u64), agg_in(), agg_out())
  +aggb = Bool.pick(U64, U64.is_eq(cb, 1u64), agg_in(), agg_out())
  +outc = outcome(op, decide(agga, aggb))
  run_outcome_go(U64.is_eq(outc, 5u64), op, a, b, ba, bb, bc, outc, nd, an, bn, nc, fa, pool)

def run_rels_has(+has3: Bool, +ra: List<&2, U64>, +rb: List<&2, U64>, +nd: U64, +an: U64,
    +bn: U64, +op: U64, +a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep) -> Out:
  run_k1r(has3, ra, rb, nd, an, bn, op, a, b, ba, bb)

def run_rels_mix(+mix: Bool, +op: U64, +a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep, +bc: Ty.Brep,
    +nd: U64, +an: U64, +bn: U64, +nc: Nat, +ca: U64, +cb: U64, +fa: List<&2, SO.Fd>, +pool: B.Tb<&2, SO.KF>) -> Out:
  match mix:
    case True{}: run_k1m(op, a, b, ba, bb, nd, an, bn)
    case False{}: run_outcome(op, a, b, ba, bb, bc, ca, cb, nd, an, bn, nc, fa, pool)

def run_rels_bad(+bad6: Bool, +has3: Bool, +mix5: Bool, +op: U64, +a: In, +b: In, +ba: Ty.Brep,
    +bb: Ty.Brep, +bc: Ty.Brep, +ra: List<&2, U64>, +rb: List<&2, U64>, +nd: U64, +an: U64, +bn: U64,
    +nc: Nat, +ca: U64, +cb: U64, +fa: List<&2, SO.Fd>, +pool: B.Tb<&2, SO.KF>) -> Out:
  match bad6:
    case True{}: run_rels_has(has3, ra, rb, nd, an, bn, op, a, b, ba, bb)
    case False{}: run_rels_mix(mix5, op, a, b, ba, bb, bc, nd, an, bn, nc, ca, cb, fa, pool)

def run_rels(+op: U64, +a: In, b: In, +ba: Ty.Brep, +bb: Ty.Brep, +bc: Ty.Brep, +ra: List<&2, U64>,
    +rb: List<&2, U64>, +nd: U64, +an: U64, +bn: U64, +nc: Nat, +fa: List<&2, SO.Fd>, +pool: B.Tb<&2, SO.KF>) -> Out:
  +ca = rel_class(ra, 0n, 0n, 0n)
  +cb = rel_class(rb, 0n, 0n, 0n)
  run_rels_bad(Bool.or(U64.is_eq(ca, 6u64), U64.is_eq(cb, 6u64)),
    Bool.or(rel_has(ra, 3u64), rel_has(rb, 3u64)), Bool.or(U64.is_eq(ca, 5u64), U64.is_eq(cb, 5u64)),
    op, a, b, ba, bb, bc, ra, rb, nd, an, bn, nc, ca, cb, fa, pool)

def run_classify_go(+bad: Bool, +op: U64, +a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep, +bc: Ty.Brep,
    +nd: U64, +an: U64, +bn: U64, +unca: Bool, +aga: AG, +agb: AG, +nc: Nat, +fa: List<&2, SO.Fd>, +pool: B.Tb<&2, SO.KF>) -> Out:
  match bad:
    case True{}:
      out_fail(fk_uncertain(), "classify", "node " ++ U64.show(nd),
        "uncertain-classification against node " ++ U64.show(Bool.pick(U64, unca, bn, an)),
        "separate the operands or nest one inside the other")
    case False{}:
      run_rels(op, a, b, ba, bb, bc, rel_list(AG_masks(aga)), rel_list(AG_masks(agb)), nd, an, bn, nc, fa, pool)

def run_classify(+op: U64, +a: In, b: In, +ba: Ty.Brep, +bb: Ty.Brep, +bc: Ty.Brep, +nd: U64,
    +an: U64, +bn: U64, +nc: Nat, +fa: List<&2, SO.Fd>, +fb: List<&2, SO.Fd>, +pool: B.Tb<&2, SO.KF>) -> Out:
  +aga = ag_run(ba, fb, SO.bbox(fb, []), fa)
  +agb = ag_run(bb, fa, SO.bbox(fa, []), fb)
  +unca = AG_unc(aga)
  +uncb = AG_unc(agb)
  run_classify_go(Bool.or(unca, uncb), op, a, b, ba, bb, bc, nd, an, bn, unca, aga, agb, nc, fa, pool)

def merge_pick(+better: Bool, +k: Out, +o: Out) -> Out:
  match better:
    case True{}: k
    case False{}: o

def k1_first_or(ok: Bool, +kr: K1.KR, +op: U64, +a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep, +nd: U64, +o: Out,
    +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>) -> Out:
  match ok:
    case True{}: k1_out_f(kr, op, a, b, ba, bb, nd, fda, fdb)
    case False{}: o

def k1_or_f(+kr: K1.KR, +op: U64, +a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep, +nd: U64, +o: Out,
    +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>) -> Out:
  k1_first_or(K1.kr_ok(kr), kr, op, a, b, ba, bb, nd, o, fda, fdb)

def merge_try(+try: Bool, +o: Out, +op: U64, +a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep, +nd: U64,
    +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>) -> Out:
  match try:
    case False{}: o
    case True{}:
      +k = k1_or_f(GB.gbrun_f(False{}, op, ba, bb, fda, fdb), op, a, b, ba, bb, nd, o, fda, fdb)
      merge_pick(Bool.and(Out_ok(k), Nat.is_lt(Out_sh(k), Out_sh(o))), k, o)

def cls_or_k1(+ok: Bool, +o: Out, +op: U64, +a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep, +nd: U64,
    +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>, +apart: Bool) -> Out:
  match ok:
    case True{}: merge_try(Bool.and(Bool.not(apart), Bool.and(U64.is_eq(op, tag_union()), Nat.is_lt(1n, Out_sh(o)))), o, op, a, b, ba, bb, nd, fda, fdb)
    case False{}: k1_or_f(GB.gbrun_f(False{}, op, ba, bb, fda, fdb), op, a, b, ba, bb, nd, o, fda, fdb)

def run_intersect_go(+ok: Bool, +op: U64, +a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep, +bc: Ty.Brep,
    +nd: U64, +an: U64, +bn: U64, +v: VR, +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>, +pool: B.Tb<&2, SO.KF>, +apart: Bool) -> Out:
  match ok:
    case True{}:
      +o = run_classify(op, a, b, ba, bb, bc, nd, an, bn, VR_nc(v), fda, fdb, pool)
      cls_or_k1(Out_ok(o), o, op, a, b, ba, bb, nd, fda, fdb, Bool.or(apart, Nat.is_eq(VR_nc(v), 0n)))
    case False{}: run_k1v(op, a, b, ba, bb, nd, an, bn, v)

def k1_first(ok: Bool, +kr: K1.KR, +op: U64, +a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep, +nd: U64,
    +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>) -> Out:
  match ok:
    case True{}: k1_out_f(kr, op, a, b, ba, bb, nd, fda, fdb)
    case False{}: out_fail(fk_unsupported(), "k1", "node " ++ U64.show(nd), "k1-refused", "")

def run_intersect_cls(ok: Bool, +o: Out, +op: U64, +a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep, +nd: U64, +an: U64,
    +bn: U64, +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>, +apart: Bool) -> Out:
  match ok:
    case True{}: o
    case False{}:
      +bc = brep_append(ba, bb)
      +pool = SO.pool_kf(List.append(&2, SO.KF, SO.kfs_of(ba, fda), SO.kfs_of(bb, fdb)))
      +fdc = SO.fds_re(bc, pool)
      r0 e0 = SO.rtags_of(bc, SO.vpool(ba, in_fk(a)), SO.vpool(bb, in_fk(b))) SO.etags_of(bc, SO.epool(ba, in_fk(a)), SO.epool(bb, in_fk(b)))
      +rt = r0
      l0 k0 = SO.ltags(bc, ba, bb) SO.sk_of(bc, fdc, rt, nsolids(ba))
      +v = vcore_s(bc, fdc, SO.tags_or(rt, l0), e0, k0)
      run_intersect_go(VR_ok(v), op, a, b, ba, bb, bc, nd, an, bn, v, fda, fdb, pool, apart)

def sos_clear_zz(ss: List<&2, Ty.Solid>, zz: Bool, +own: List<&2, SO.Fd>, +fds: List<&2, SO.Fd>, +eps: F64) -> Bool:
  match ss:
    case []: zz
    case Ty.So{g, +ou, +cs} <> t:
      match zz:
        case False{}: False{}
        case True{}: sos_clear_zz(t, sm_clear(fds_sub(own, sh_ids(ou, cs)), fds, eps), own, fds, eps)

def sos_clear(ss: List<&2, Ty.Solid>, +own: List<&2, SO.Fd>, +fds: List<&2, SO.Fd>, +eps: F64) -> Bool:
  sos_clear_zz(ss, True{}, own, fds, eps)

def far_apart_go(ok3: Bool, +ba: Ty.Brep, +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>, +bx: List<&2, I.I>) -> Bool:
  match ok3:
    case False{}: False{}
    case True{}: sos_clear(Ty.brep_sos(ba), fda, fdb, F64.mul(F64.add(X.vwid(bx), 1.0f64), 1.0e-6f64))

def far_apart(+ba: Ty.Brep, +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>) -> Bool:
  +bx = SO.bbox(List.append(&2, SO.Fd, fda, fdb), [])
  far_apart_go(Nat.is_eq(List.length(&2, I.I, bx), 3n), ba, fda, fdb, bx)

def run_intersect_hx(hxc: Bool, +kr: K1.KR, +op: U64, +a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep, +nd: U64,
    +an: U64, +bn: U64, +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>) -> Out:
  match hxc:
    case True{}: k1_hxcut_out(nd, "intersect")
    case False{}:
      +o = k1_first(K1.kr_ok(kr), kr, op, a, b, ba, bb, nd, fda, fdb)
      run_intersect_cls(Out_ok(o), o, op, a, b, ba, bb, nd, an, bn, fda, fdb, U64.is_eq(K1.kr_why(kr), 98u64))

def run_intersect_k(far: Bool, +op: U64, +a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep, +nd: U64, +an: U64,
    +bn: U64, +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>) -> Out:
  match far:
    case True{}:
      run_intersect_cls(False{}, out_fail(fk_unsupported(), "k1", "node " ++ U64.show(nd), "k1-refused", ""), op, a, b, ba, bb, nd, an, bn, fda, fdb, True{})
    case False{}:
      +kr = GB.gbrun_f(True{}, op, ba, bb, fda, fdb)
      run_intersect_hx(k1_hxcut(kr), kr, op, a, b, ba, bb, nd, an, bn, fda, fdb)

def run_intersect(+op: U64, +a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep, +nd: U64, +an: U64,
    +bn: U64, +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>) -> Out:
  run_intersect_k(far_apart(ba, fda, fdb), op, a, b, ba, bb, nd, an, bn, fda, fdb)

def run_broad_go(+disj: Bool, +op: U64, +a: In, +b: In, +ba: Ty.Brep, +bb: Ty.Brep, +wa: BX,
    +wb: BX, +nd: U64, +an: U64, +bn: U64, +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>) -> Out:
  match disj:
    case True{}: run_disjoint(op, a, b, ba, bb, wa, wb, nd, an, bn, fda, fdb)
    case False{}: run_intersect(op, a, b, ba, bb, nd, an, bn, fda, fdb)

def run_broad(+op: U64, +a: In, +b: In, +nd: U64, +an: U64, +bn: U64) -> Out:
  +ba = bake_of(a)
  +bb = bake_of(b)
  +fda = SO.fds_re(ba, in_fk(a))
  +fdb = SO.fds_re(bb, in_fk(b))
  +wa = world_box_f(fda, in_lin(a))
  +wb = world_box_f(fdb, in_lin(b))
  run_broad_go(bx_disjoint(wa, wb), op, a, b, ba, bb, wa, wb, nd, an, bn, fda, fdb)

def run_admit_go(+ok: Bool, +op: U64, +a: In, +b: In, +nd: U64, +an: U64, +bn: U64, +code: U64) -> Out:
  match ok:
    case True{}: run_broad(op, a, b, nd, an, bn)
    case False{}: admit_fail(op, code, a, b, nd, an, bn)

def run_admit(+op: U64, +a: In, +b: In, +nd: U64, +an: U64, +bn: U64) -> Out:
  +br = in_brep(a)
  +bb = in_brep(b)
  +code = admit_code(admit_shs(Ty.brep_shs(br)), admit_shs(Ty.brep_shs(bb)), admit_fas(Ty.brep_fas(br), 0n),
    admit_fas(Ty.brep_fas(bb), 0n), admit_eds(Ty.brep_es(br)), admit_eds(Ty.brep_es(bb)))
  run_admit_go(U64.is_eq(code, 0u64), op, a, b, nd, an, bn, code)

def carry_dels(same: Bool, +gone: List<&2, Del>) -> List<&2, Del>:
  match same:
    case True{}: []
    case False{}: gone

def empty_dels(same: Bool, +a: List<&2, Del>, +b: List<&2, Del>) -> List<&2, Del>:
  match same:
    case True{}: a
    case False{}: List.append(&2, Del, a, b)

def run_empty_go(+eo: U64, +op: U64, +a: In, +b: In, +nd: U64, +an: U64, +bn: U64,
    +sameab: Bool) -> Out:
  match eo:
    case 10u64: run_admit(op, a, b, nd, an, bn)
    case 3u64: out_empty(nd, "", empty_dels(sameab, del_classified(in_fns(a)), del_classified(in_fns(b))))
    case 0u64: carry_out(a, 1u64, nd, "", carry_dels(sameab, del_classified(in_fns(b))))
    case _: carry_out(b, 2u64, nd, "", carry_dels(sameab, del_classified(in_fns(a))))

def run_empty(+op: U64, +a: In, +b: In, +nd: U64, +an: U64, +bn: U64, +sameab: Bool) -> Out:
  +ea = Nat.is_eq(nsolids(in_brep(a)), 0n)
  +eb = Nat.is_eq(nsolids(in_brep(b)), 0n)
  +eo = empty_outcome(op, ea, eb, sameab)
  run_empty_go(eo, op, a, b, nd, an, bn, sameab)

def run(+op: U64, a: In, b: In, +nd: U64, +an: U64, +bn: U64, +sameab: Bool) -> Out:
  run_empty(op, a, b, nd, an, bn, sameab)
