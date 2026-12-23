import Base
import ../../src/c00/types.bend as T
import ../../src/c01/types.bend as V
import ../../src/c03/types.bend as G
import ../../src/c04/types.bend as Ty
import ../../src/c06/xp.bend as X
import ../../src/c06/prof.bend as F
import ../../src/c06/sketch.bend as SK2
import ../../src/c06/model.bend as M
import ../../src/c06/loft.bend as LO
import ../../src/c16/skin.bend as SK

def ce_ids(cs: List<&2, M.CE>) -> List<&2, U64>:
  match cs:
    case []: []
    case c <> t: M.ce_id(c) <> ce_ids(t)

def nr_failed(r: M.NR) -> Bool:
  match r:
    case M.NR_ok{b, fx}: False{}
    case M.NR_err{kind, d}: True{}

def imp_b(a: Bool, b: Bool) -> Bool:
  match a:
    case False{}: True{}
    case True{}: b

type Curved is Data:
  Cv_cy{ w: G.Cyl }
  Cv_co{ w: G.Cone }
  Cv_sp{ w: G.Sphere }
  Cv_to{ w: G.Torus }
  Cv_hx{ w: G.Helicoid }

def curved_gv(c: Curved) -> G.GVal:
  match c:
    case Cv_cy{w}: G.GV_cy{w}
    case Cv_co{w}: G.GV_co{w}
    case Cv_sp{w}: G.GV_sp{w}
    case Cv_to{w}: G.GV_to{w}
    case Cv_hx{w}: G.GV_hx{w}

type BoolOp is Data:
  BO_u{ a: U64, b: U64 }
  BO_d{ a: U64, b: U64 }
  BO_i{ a: U64, b: U64 }

def bool_op_m(x: BoolOp) -> M.Op:
  match x:
    case BO_u{a, b}: M.O_union{a, b}
    case BO_d{a, b}: M.O_difference{a, b}
    case BO_i{a, b}: M.O_intersection{a, b}

law eval_one_entry_per_node:
  for +ns: List<&2, M.Node>
  for +e: X.Env
  for +old: List<&2, M.CE>
  for +all: List<&2, M.Node>
  {ce_ids(M.ev_nodes(ns, e, old, all)) == M.nd_ids(ns) : List<&2, U64>}

law duplicate_ids_evaluate_nothing:
  for p: M.Part
  for old: List<&2, M.CE>
  {ce_ids(M.ev_go(False{}, p, old)) == [0u64] : List<&2, U64>}

law failed_input_refused:
  for o: M.Op
  for hasb: Bool
  for b: M.Body
  for b2: M.Body
  for e: X.Env
  for it: M.It
  for nd: U64
  for key: List<&2, U64>
  for old: List<&2, M.CE>
  for ns: List<&2, M.Node>
  {nr_failed(M.node_go(False{}, o, hasb, b, b2, e, it, nd, key, old, ns)) == True{} : Bool}

law build_error_not_masked:
  for k: T.FailKind
  for d: M.Dg
  for o: M.Op
  for hasb: Bool
  for b: M.Body
  for it: M.It
  for nd: U64
  {M.publish(M.NR_err{k, d}, o, hasb, b, it, nd) == M.NR_err{k, d} : M.NR}

law intent_mismatch_refused:
  for r: M.Body
  for f: M.Fx
  for it: M.It
  for nd: U64
  {nr_failed(M.gate_go(False{}, r, f, it, nd)) == True{} : Bool}

law cache_hit_reuses_entry:
  for +old: M.CE
  for o: M.Op
  for hasb: Bool
  for b: M.Body
  for b2: M.Body
  for e: X.Env
  for it: M.It
  for nd: U64
  for ns: List<&2, M.Node>
  {M.hit_go(True{}, old, o, hasb, b, b2, e, it, nd, ns) == M.ce_r(old) : M.NR}

law fr_gate_implies_cert:
  for cert: Bool
  for extra: Bool
  for +o: V.Point
  for +u: V.Dir
  for +w: V.Dir
  for +n: V.Dir
  {imp_b(M.fr_ok(M.fr_gate(cert, extra, o, u, w, n)), Bool.and(cert, extra)) == True{} : Bool}

law fr_gate_preserves_frame:
  for +o: V.Point
  for +u: V.Dir
  for +w: V.Dir
  for +n: V.Dir
  {M.fr_gate(True{}, True{}, o, u, w, n) == M.FR{True{}, o, u, w, n} : M.FR}

law fr_gate_uncertified_refused:
  for extra: Bool
  for +o: V.Point
  for +u: V.Dir
  for +w: V.Dir
  for +n: V.Dir
  {M.fr_ok(M.fr_gate(False{}, extra, o, u, w, n)) == False{} : Bool}

law fr_check_false_refused:
  for +o: V.Point
  for +u: V.Dir
  for +w: V.Dir
  for +n: V.Dir
  {M.fr_ok(M.fr_check_go(False{}, o, u, w, n)) == False{} : Bool}

law fr_nonplanar_refused:
  for g: U64
  for c: Curved
  for ls: List<&2, Ty.HLoop>
  for same: Bool
  for slv: F64
  for sla: F64
  {M.fr_ok(M.frame_of(Ty.Fa{g, curved_gv(c), ls, same, slv, sla})) == False{} : Bool}

law fa_planar_nonplanar_refused:
  for g: U64
  for c: Curved
  for ls: List<&2, Ty.HLoop>
  for same: Bool
  for slv: F64
  for sla: F64
  {M.fa_planar(Ty.Fa{g, curved_gv(c), ls, same, slv, sla}) == False{} : Bool}

law fa_planar_plane_true:
  for g: U64
  for w: G.Plane3
  for ls: List<&2, Ty.HLoop>
  for same: Bool
  for slv: F64
  for sla: F64
  {M.fa_planar(Ty.Fa{g, G.GV_pl{w}, ls, same, slv, sla}) == True{} : Bool}

law fr_std_invalid_axis_refused:
  for +d: F64
  {M.fr_ok(M.fr_std(9u64, d)) == False{} : Bool}

law datum_plane_is_plane:
  for +p: M.Pl
  {M.bd_is_plane(M.plane_body(p)) == True{} : Bool}

law datum_plane_zero_material:
  for kind: U64
  for base: U64
  for f: M.Sel
  for ax: U64
  for xs: List<&2, X.Xp>
  for hasb: Bool
  for b: M.Body
  for r: M.Body
  {M.fx_of(M.O_plane{kind, base, f, ax, xs}, hasb, b, r) == M.Fx{M.M_same{}, 0n, 0n, 0n, 0n} : M.Fx}

law datum_plane_refused_as_solid:
  for +p: M.Pl
  for +fx: M.Fx
  for +w: String
  for +id: U64
  {nr_failed(M.pl_nr(M.NR_ok{M.plane_body(p), fx}, w, id)) == True{} : Bool}

law datum_plane_refused_in_bools:
  for x: BoolOp
  {Bool.and(M.op_is_bool(bool_op_m(x)), Bool.not(M.op_takes_plane(bool_op_m(x)))) == True{} : Bool}

law pl_guard_rejects_plane:
  for issk: Bool
  for hx: Bool
  for o: M.Op
  for b: M.Body
  for b2: M.Body
  for e: X.Env
  for nd: U64
  for ns: List<&2, M.Node>
  {nr_failed(M.pl_guard(True{}, issk, hx, o, b, b2, e, nd, ns)) == True{} : Bool}

law sk_guard_rejects_sketch:
  for hx: Bool
  for o: M.Op
  for b: M.Body
  for b2: M.Body
  for e: X.Env
  for nd: U64
  for ns: List<&2, M.Node>
  {nr_failed(M.sk_guard(True{}, hx, o, b, b2, e, nd, ns)) == True{} : Bool}

law sketch_gate_underconstrained_refused:
  for m: Nat
  for r: SK2.SkRes
  {SK2.sk_res_ok(SK2.sk_gate(True{}, 1n+m, r)) == False{} : Bool}

law sketch_gate_zero_dof_preserves:
  for +r: SK2.SkRes
  {SK2.sk_gate(True{}, 0n, r) == r : SK2.SkRes}

law sketch_gate_disabled_preserves:
  for dof: Nat
  for +r: SK2.SkRes
  {SK2.sk_gate(False{}, dof, r) == r : SK2.SkRes}

law sketch_conflict_never_ok:
  for ids: List<&2, U64>
  for cert: Bool
  {SK2.sk_res_ok(SK2.SK_conflict{ids, cert}) == False{} : Bool}

law sketch_conflict_fails_node:
  for ids: List<&2, U64>
  for cert: Bool
  for pl: M.Pl
  for nd: U64
  {nr_failed(M.op_sketch_res(SK2.SK_conflict{ids, cert}, pl, nd)) == True{} : Bool}

law sketch_body_is_sketch:
  for +pl: M.Pl
  for +dof: Nat
  for +red: List<&2, U64>
  for +rgs: List<&2, F.Region>
  {M.bd_is_sketch(M.sketch_body(pl, dof, red, rgs)) == True{} : Bool}

law sketch_zero_material:
  for hh: Bool
  for host: M.Sel
  for sk: SK2.Sk
  for hasb: Bool
  for b: M.Body
  for r: M.Body
  {M.fx_of(M.O_sketch{hh, host, sk}, hasb, b, r) == M.Fx{M.M_same{}, 0n, 0n, 0n, 0n} : M.Fx}

law sketch_refused_as_solid:
  for +pl: M.Pl
  for +dof: Nat
  for +red: List<&2, U64>
  for +rgs: List<&2, F.Region>
  for +fx: M.Fx
  for +w: String
  for +id: U64
  {nr_failed(M.pl_nr(M.NR_ok{M.sketch_body(pl, dof, red, rgs), fx}, w, id)) == True{} : Bool}

law sketch_refused_in_bools:
  for x: BoolOp
  {Bool.and(M.op_is_bool(bool_op_m(x)), Bool.not(M.op_takes_sketch(bool_op_m(x)))) == True{} : Bool}

law prism_sk_empty_refused:
  for pl: M.Pl
  for sk: U64
  for z0: X.Xp
  for z1: X.Xp
  for e: X.Env
  for nd: U64
  {nr_failed(M.op_prism_sk_rgs(True{}, [], pl, sk, z0, z1, e, nd)) == True{} : Bool}

law rev_sk_empty_refused:
  for pl: M.Pl
  for sk: U64
  for deg: X.Xp
  for e: X.Env
  for nd: U64
  {nr_failed(M.op_rev_sk_rgs(True{}, [], pl, sk, deg, e, nd)) == True{} : Bool}

law lfillet_has_base:
  for base: U64
  for nd: U64
  for n1: String
  for n2: String
  for r0: X.Xp
  for r1: X.Xp
  {M.op_has_base(M.O_lfillet{base, nd, n1, n2, r0, r1}) == True{} : Bool}

law lfillet_base:
  for +base: U64
  for nd: U64
  for n1: String
  for n2: String
  for r0: X.Xp
  for r1: X.Xp
  {M.op_base(M.O_lfillet{base, nd, n1, n2, r0, r1}) == base : U64}

law draft_f_plane_b2:
  for base: U64
  for pnd: U64
  for deg: X.Xp
  for fs: List<&2, String>
  {M.op_has_b2(M.O_draft_f{base, M.Sel{pnd, 0n, 2u64, ""}, deg, fs}) == True{} : Bool}

law draft_f_face_no_b2:
  for base: U64
  for fnd: U64
  for fnm: String
  for deg: X.Xp
  for fs: List<&2, String>
  {M.op_has_b2(M.O_draft_f{base, M.Sel{fnd, 0n, 0u64, fnm}, deg, fs}) == False{} : Bool}

law shell_f_has_base:
  for base: U64
  for t: X.Xp
  for fs: List<&2, String>
  {M.op_has_base(M.O_shell_f{base, t, fs}) == True{} : Bool}

law shell_f_base:
  for +base: U64
  for t: X.Xp
  for fs: List<&2, String>
  {M.op_base(M.O_shell_f{base, t, fs}) == base : U64}

law hx_guard_allows_downstream:
  for hx: Bool
  for o: M.Op
  for b: M.Body
  for b2: M.Body
  for e: X.Env
  for nd: U64
  for ns: List<&2, M.Node>
  {M.hx_guard(hx, o, b, b2, e, nd, ns) == M.op_build(o, b, b2, e, nd, ns) : M.NR}

law part_ref_name:
  for +nm: String
  for nd: U64
  {M.pr_name(M.PR{nm, nd}) == nm : String}

law part_ref_node:
  for nm: String
  for +nd: U64
  {M.pr_node(M.PR{nm, nd}) == nd : U64}

law asm_def_name:
  for +nm: String
  for body: String
  {M.ad_name(M.AD{nm, body}) == nm : String}

law asm_def_body:
  for nm: String
  for +body: String
  {M.ad_body(M.AD{nm, body}) == body : String}

law screw_semk_root_tag:
  for std: String
  for +sz: String
  for +l: X.Xp
  {M.op_semk(M.O_screw{std, sz, l, True{}}, True{}) == M.O_screw{"__root__", sz, l, False{}} : M.Op}

law screw_semk_nonroot_preserves_std:
  for +std: String
  for +sz: String
  for +l: X.Xp
  for thr: Bool
  {M.op_semk(M.O_screw{std, sz, l, thr}, False{}) == M.O_screw{std, sz, l, False{}} : M.Op}

law xthread_semk_root_tag:
  for +base: U64
  for +f: M.Sel
  for +sz: String
  for cls: String
  {M.op_semk(M.O_xthread{base, f, sz, cls}, True{}) == M.O_xthread{base, f, sz, "__root__"} : M.Op}

def tags_off(xs: List<&2, M.Tag>, +n: U64) -> Bool:
  match xs:
    case []: True{}
    case +h <> +t: Bool.and(Bool.not(U64.is_eq(M.tg_node(h), n)), tags_off(t, n))

law deleted_node_keeps_no_tag:
  for xs: List<&2, M.Tag>
  for +n: U64
  {tags_off(M.tg_drop(xs, n), n) == True{} : Bool}

def tags_without(xs: List<&2, M.Tag>, +n: U64, +k: String) -> Bool:
  match xs:
    case []: True{}
    case +h <> +t: Bool.and(Bool.not(M.tg_same(h, n, k)), tags_without(t, n, k))

law deleted_tag_is_gone:
  for xs: List<&2, M.Tag>
  for +n: U64
  for +k: String
  {tags_without(M.tg_del(xs, n, k), n, k) == True{} : Bool}

law blend_past_its_face_is_refused:
  for r: M.NR
  for +far: F64
  for +lim: F64
  for +sb: F64
  for +nm: String
  for +wh: String
  for +nd: U64
  {M.nr_ok(M.blend_ok(False{}, r, far, lim, sb, nm, wh, nd)) == False{} : Bool}

law blend_that_fits_is_unchanged:
  for +r: M.NR
  for +far: F64
  for +lim: F64
  for +sb: F64
  for +nm: String
  for +wh: String
  for +nd: U64
  {M.blend_ok(True{}, r, far, lim, sb, nm, wh, nd) == r : M.NR}

law loft_of_two_outlines_in_one_sketch_is_refused:
  for a: F.Region
  for b: F.Region
  for t: List<&2, F.Region>
  {M.one_loop(a <> b <> t) == False{} : Bool}

law loft_refuses_a_non_sketch:
  for b: M.Body
  for b2: M.Body
  for e: X.Env
  for nd: U64
  {nr_failed(M.op_loft_sk_go(1u64, b, b2, e, nd)) == True{} : Bool}

law loft_with_unmatched_edges_is_refused:
  for cs: List<&2, SK.Sc>
  for nd: U64
  {nr_failed(M.loft_ls(LO.Ls{False{}, cs}, nd)) == True{} : Bool}

law turning_a_loft_outline_keeps_every_edge:
  for us: List<&2, LO.Ru>
  {List.length(&2, LO.Ru, LO.step(us)) == List.length(&2, LO.Ru, us) : Nat}

law mirror_reads_the_body_it_mirrors:
  for base: U64
  for ax: U64
  for f: M.Sel
  {M.op_has_base(M.O_mirror{base, ax, f}) == True{} : Bool}

law sweep_refuses_a_non_sketch:
  for rs: List<&2, F.Region>
  for b: M.Body
  for path: M.Body
  for e: X.Env
  for nd: U64
  {nr_failed(M.op_sw_sk_go(M.osw_code(False{}, path), rs, b, e, nd)) == True{} : Bool}

law sweep_needs_a_path_in_its_sketch:
  for rs: List<&2, F.Region>
  for e: X.Env
  for nd: U64
  {nr_failed(M.osw_first([], rs, e, nd)) == True{} : Bool}

law sweep_section_is_one_outline:
  for rs: List<&2, F.Region>
  for sr: F.SR
  for e: X.Env
  for nd: U64
  {nr_failed(M.osw_one(False{}, rs, sr, e, nd)) == True{} : Bool}
