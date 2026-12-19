import Base
import ../../src/c00/types.bend as T
import ../../src/c01/types.bend as V
import ../../src/c03/types.bend as G
import ../../src/c04/types.bend as Ty
import ../../src/c06/xp.bend as X
import ../../src/c06/prof.bend as F
import ../../src/c06/sketch.bend as SK2
import ../../src/c06/model.bend as M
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

def Laws.rev_sk_empty_refused(pl, sk, e, nd):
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
