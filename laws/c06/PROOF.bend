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
import ./LAWS.bend as Laws

def ord_ids(ns: List<&2, M.Node>, +cs: List<&2, M.CE>) -> {Laws.ce_ids(M.ce_ord(ns, cs)) == M.nd_ids(ns) : List<&2, U64>}:
  match ns:
    case []: {==}
    case n <> t:
      %ord_ids(t, cs) : {M.nd_id(n) <> Laws.ce_ids(M.ce_ord(t, cs)) == M.nd_id(n) <> _ : List<&2, U64>}
      {==}

def Laws.eval_one_entry_per_node(ns, e, old, all):
  ord_ids(ns, M.ev_lvls(M.ew_max(M.ews(ns, [])), 1n, M.ews(ns, []), e, old, [], all))

def Laws.duplicate_ids_evaluate_nothing(p, old):
  {==}

def Laws.failed_input_refused(o, hasb, b, b2, e, it, nd, key, old, ns):
  {==}

def Laws.build_error_not_masked(k, d, o, hasb, b, it, nd):
  {==}

def Laws.intent_mismatch_refused(r, f, it, nd):
  {==}

def Laws.cache_hit_reuses_entry(old, o, hasb, b, b2, e, it, nd, ns):
  {==}

def Laws.fr_gate_implies_cert(cert, extra, o, u, w, n):
  match cert extra:
    case False{} False{}: {==}
    case False{} True{}: {==}
    case True{} False{}: {==}
    case True{} True{}: {==}

def Laws.fr_gate_preserves_frame(o, u, w, n):
  {==}

def Laws.fr_gate_uncertified_refused(extra, o, u, w, n):
  {==}

def Laws.fr_check_false_refused(o, u, w, n):
  {==}

def Laws.fr_nonplanar_refused(g, c, ls, same, slv, sla):
  match c:
    case Laws.Cv_cy{w}: {==}
    case Laws.Cv_co{w}: {==}
    case Laws.Cv_sp{w}: {==}
    case Laws.Cv_to{w}: {==}
    case Laws.Cv_hx{w}: {==}

def Laws.fa_planar_nonplanar_refused(g, c, ls, same, slv, sla):
  match c:
    case Laws.Cv_cy{w}: {==}
    case Laws.Cv_co{w}: {==}
    case Laws.Cv_sp{w}: {==}
    case Laws.Cv_to{w}: {==}
    case Laws.Cv_hx{w}: {==}

def Laws.fa_planar_plane_true(g, w, ls, same, slv, sla):
  {==}

def Laws.fr_std_invalid_axis_refused(d):
  {==}

def Laws.datum_plane_is_plane(p):
  match p:
    case M.Pl{m, tx, ty, tz, mi, ti}:
      match m:
        case V.M3{a0, a1, a2, a3, a4, a5, a6, a7, a8}: {==}

def Laws.datum_plane_zero_material(kind, base, f, ax, xs, hasb, b, r):
  {==}

def Laws.datum_plane_refused_as_solid(p, fx, w, id):
  match p:
    case M.Pl{m, tx, ty, tz, mi, ti}:
      match m:
        case V.M3{a0, a1, a2, a3, a4, a5, a6, a7, a8}: {==}

def Laws.datum_plane_refused_in_bools(x):
  match x:
    case Laws.BO_u{a, b}: {==}
    case Laws.BO_d{a, b}: {==}
    case Laws.BO_i{a, b}: {==}

def Laws.pl_guard_rejects_plane(issk, hx, o, b, b2, e, nd, ns):
  {==}

def Laws.sk_guard_rejects_sketch(hx, o, b, b2, e, nd, ns):
  {==}

def Laws.sketch_gate_underconstrained_refused(m, r):
  {==}

def Laws.sketch_gate_zero_dof_preserves(r):
  {==}

def Laws.sketch_gate_disabled_preserves(dof, r):
  {==}

def Laws.sketch_conflict_never_ok(ids, cert):
  {==}

def Laws.sketch_conflict_fails_node(ids, cert, pl, nd):
  {==}

def Laws.sketch_body_is_sketch(pl, dof, red, rgs):
  {==}

def Laws.sketch_zero_material(hh, host, sk, hasb, b, r):
  {==}

def Laws.sketch_refused_as_solid(pl, dof, red, rgs, fx, w, id):
  {==}

def Laws.sketch_refused_in_bools(x):
  match x:
    case Laws.BO_u{a, b}: {==}
    case Laws.BO_d{a, b}: {==}
    case Laws.BO_i{a, b}: {==}

def Laws.prism_sk_empty_refused(pl, sk, z0, z1, e, nd):
  {==}

def Laws.rev_sk_empty_refused(pl, sk, deg, e, nd):
  {==}

def Laws.lfillet_has_base(base, nd, n1, n2, r0, r1):
  {==}

def Laws.lfillet_base(base, nd, n1, n2, r0, r1):
  {==}

def Laws.draft_f_plane_b2(base, pnd, deg, fs):
  {==}

def Laws.draft_f_face_no_b2(base, fnd, fnm, deg, fs):
  {==}

def Laws.shell_f_has_base(base, t, fs):
  {==}

def Laws.shell_f_base(base, t, fs):
  {==}

def Laws.hx_guard_allows_downstream(hx, o, b, b2, e, nd, ns):
  {==}

def Laws.part_ref_name(nm, nd):
  {==}

def Laws.part_ref_node(nm, nd):
  {==}

def Laws.asm_def_name(nm, body):
  {==}

def Laws.asm_def_body(nm, body):
  {==}

def Laws.screw_semk_root_tag(std, sz, l):
  {==}

def Laws.screw_semk_nonroot_preserves_std(std, sz, l, thr):
  {==}

def Laws.xthread_semk_root_tag(base, f, sz, cls):
  {==}

def off_push(b: Bool, +r: List<&2, M.Tag>, +h: M.Tag, +n: U64) -> {Laws.tags_off(Bool.pick(List<&2, M.Tag>, b, r, h <> r), n) == Bool.pick(Bool, b, Laws.tags_off(r, n), Bool.and(Bool.not(U64.is_eq(M.tg_node(h), n)), Laws.tags_off(r, n))) : Bool}:
  match b:
    case True{}: {==}
    case False{}: {==}

def off_step(b: Bool, +o: Bool, e: {o == True{} : Bool}) -> {Bool.pick(Bool, b, o, Bool.and(Bool.not(b), o)) == True{} : Bool}:
  match b:
    case True{}: e
    case False{}: e

def Laws.deleted_node_keeps_no_tag(xs, n):
  match xs:
    case []: {==}
    case +h <> +t:
      Equal.trans(Bool, Laws.tags_off(M.tg_drop(h <> t, n), n), Bool.pick(Bool, U64.is_eq(M.tg_node(h), n), Laws.tags_off(M.tg_drop(t, n), n), Bool.and(Bool.not(U64.is_eq(M.tg_node(h), n)), Laws.tags_off(M.tg_drop(t, n), n))), True{},
        off_push(U64.is_eq(M.tg_node(h), n), M.tg_drop(t, n), h, n), off_step(U64.is_eq(M.tg_node(h), n), Laws.tags_off(M.tg_drop(t, n), n), Laws.deleted_node_keeps_no_tag(t, n)))

def gone_push(b: Bool, +r: List<&2, M.Tag>, +h: M.Tag, +n: U64, +k: String) -> {Laws.tags_without(Bool.pick(List<&2, M.Tag>, b, r, h <> r), n, k) == Bool.pick(Bool, b, Laws.tags_without(r, n, k), Bool.and(Bool.not(M.tg_same(h, n, k)), Laws.tags_without(r, n, k))) : Bool}:
  match b:
    case True{}: {==}
    case False{}: {==}

def gone_step(b: Bool, +o: Bool, e: {o == True{} : Bool}) -> {Bool.pick(Bool, b, o, Bool.and(Bool.not(b), o)) == True{} : Bool}:
  match b:
    case True{}: e
    case False{}: e

def Laws.deleted_tag_is_gone(xs, n, k):
  match xs:
    case []: {==}
    case +h <> +t:
      Equal.trans(Bool, Laws.tags_without(M.tg_del(h <> t, n, k), n, k), Bool.pick(Bool, M.tg_same(h, n, k), Laws.tags_without(M.tg_del(t, n, k), n, k), Bool.and(Bool.not(M.tg_same(h, n, k)), Laws.tags_without(M.tg_del(t, n, k), n, k))), True{},
        gone_push(M.tg_same(h, n, k), M.tg_del(t, n, k), h, n, k), gone_step(M.tg_same(h, n, k), Laws.tags_without(M.tg_del(t, n, k), n, k), Laws.deleted_tag_is_gone(t, n, k)))

def Laws.blend_past_its_face_is_refused(r, far, lim, sb, nm, wh, nd):
  {==}

def Laws.blend_that_fits_is_unchanged(r, far, lim, sb, nm, wh, nd):
  {==}

def Laws.loft_of_two_outlines_in_one_sketch_is_refused(a, b, t):
  {==}

def Laws.loft_refuses_a_non_sketch(b, b2, e, nd):
  {==}

def Laws.loft_with_unmatched_edges_is_refused(cs, nd):
  {==}

def push_end(+u: LO.Ru, us: List<&2, LO.Ru>) -> {List.length(&2, LO.Ru, List.append(&2, LO.Ru, us, [u])) == 1n+List.length(&2, LO.Ru, us) : Nat}:
  match us:
    case []: {==}
    case +h <> +t:
      %push_end(u, t) : {1n+List.length(&2, LO.Ru, List.append(&2, LO.Ru, t, [u])) == 1n+_ : Nat}
      {==}

def Laws.turning_a_loft_outline_keeps_every_edge(us):
  match us:
    case []: {==}
    case +h <> +t: push_end(h, t)

def Laws.mirror_reads_the_body_it_mirrors(base, ax, f):
  {==}

def Laws.sweep_refuses_a_non_sketch(rs, b, path, e, nd):
  {==}

def Laws.sweep_needs_a_path_in_its_sketch(rs, e, nd):
  {==}

def Laws.sweep_section_is_one_outline(rs, sr, e, nd):
  {==}
