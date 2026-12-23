import Base
import ../../src/c06/iv.bend as I
import ../../src/c06/model.bend as M
import ../../src/k2/fit.bend as F
import ../../src/k2/mat.bend as KM

law press_verdict_is_interference_at_every_state:
  for cs: List<&2, I.I>
  {F.verdict_of("press", cs) == Bool.pick(String, F.all_neg(cs), "verdict=press-certified", "fit-not-press") : String}

law clearance_verdict_is_clearance_at_every_state:
  for cs: List<&2, I.I>
  {F.verdict_of("clearance", cs) == Bool.pick(String, F.all_pos(cs), "verdict=clearance-certified", "fit-not-clearance") : String}

law transition_verdict_is_both_at_every_state:
  for cs: List<&2, I.I>
  {F.verdict_of("transition", cs) == Bool.pick(String, F.all_mixed(cs), "verdict=transition-certified", "fit-not-transition") : String}

law interference_states_compose:
  for xs: List<&2, I.I>
  for ys: List<&2, I.I>
  {F.all_neg(List.append(&2, I.I, xs, ys)) == Bool.and(F.all_neg(xs), F.all_neg(ys)) : Bool}

law clearance_states_compose:
  for xs: List<&2, I.I>
  for ys: List<&2, I.I>
  {F.all_pos(List.append(&2, I.I, xs, ys)) == Bool.and(F.all_pos(xs), F.all_pos(ys)) : Bool}

law transition_states_compose:
  for xs: List<&2, I.I>
  for ys: List<&2, I.I>
  {F.all_mixed(List.append(&2, I.I, xs, ys)) == Bool.and(F.all_mixed(xs), F.all_mixed(ys)) : Bool}

law mat_explicit_wins:
  for g: M.Grade
  for ms: List<&2, M.Grade>
  for ns: List<&2, M.Node>
  for n: U64
  {KM.mat_of_go(Some{g}, ms, ns, n) == Some{g} : Maybe<&2, M.Grade>}

law mat_mix_absorbing:
  for g: M.Grade
  {KM.ma_add(KM.MA_mix{}, g) == KM.MA_mix{} : KM.MatAcc}

law mat_mix_yields_none:
  {KM.ma_res(KM.MA_mix{}) == None{} : Maybe<&2, M.Grade>}

law mat_one_yields_some:
  for g: M.Grade
  {KM.ma_res(KM.MA_one{g}) == Some{g} : Maybe<&2, M.Grade>}

law mat_diff_inherits_base_only:
  for a: U64
  for b: U64
  {KM.op_mat_mode(M.O_difference{a, b}) == 1u64 : U64}

law mat_union_checks_both:
  for a: U64
  for b: U64
  {KM.op_mat_mode(M.O_union{a, b}) == 2u64 : U64}

law mat_xthread_inherits_base:
  for base: U64
  for f: M.Sel
  for sz: String
  for cls: String
  {KM.op_mat_mode(M.O_xthread{base, f, sz, cls}) == 1u64 : U64}

def grades_off(ms: List<&2, M.Grade>, +n: U64) -> Bool:
  match ms:
    case []: True{}
    case +h <> +t: Bool.and(Bool.not(U64.is_eq(KM.mt_node(h), n)), grades_off(t, n))

law deleted_material_is_gone:
  for ms: List<&2, M.Grade>
  for +n: U64
  {grades_off(KM.mat_del(ms, n), n) == True{} : Bool}
