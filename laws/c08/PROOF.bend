import Base
import ../../src/c08/bool.bend as B
import ../../src/c03/types.bend as G
import ../../src/c04/types.bend as Ty
import ./LAWS.bend as Laws

def Laws.outcome_is_regularized(o, c):
  match o c:
    case Laws.O_union{} Laws.C_apart{}:
      {==}
    case Laws.O_union{} Laws.C_a_in_b{}:
      {==}
    case Laws.O_union{} Laws.C_b_in_a{}:
      {==}
    case Laws.O_union{} Laws.C_crossing{}:
      {==}
    case Laws.O_diff{} Laws.C_apart{}:
      {==}
    case Laws.O_diff{} Laws.C_a_in_b{}:
      {==}
    case Laws.O_diff{} Laws.C_b_in_a{}:
      {==}
    case Laws.O_diff{} Laws.C_crossing{}:
      {==}
    case Laws.O_inter{} Laws.C_apart{}:
      {==}
    case Laws.O_inter{} Laws.C_a_in_b{}:
      {==}
    case Laws.O_inter{} Laws.C_b_in_a{}:
      {==}
    case Laws.O_inter{} Laws.C_crossing{}:
      {==}

def Laws.empty_algebra(o, ea, eb, same):
  match o ea eb same:
    case Laws.O_union{} True{} True{} True{}:
      {==}
    case Laws.O_union{} True{} True{} False{}:
      {==}
    case Laws.O_union{} True{} False{} True{}:
      {==}
    case Laws.O_union{} True{} False{} False{}:
      {==}
    case Laws.O_union{} False{} True{} True{}:
      {==}
    case Laws.O_union{} False{} True{} False{}:
      {==}
    case Laws.O_union{} False{} False{} True{}:
      {==}
    case Laws.O_union{} False{} False{} False{}:
      {==}
    case Laws.O_diff{} True{} True{} True{}:
      {==}
    case Laws.O_diff{} True{} True{} False{}:
      {==}
    case Laws.O_diff{} True{} False{} True{}:
      {==}
    case Laws.O_diff{} True{} False{} False{}:
      {==}
    case Laws.O_diff{} False{} True{} True{}:
      {==}
    case Laws.O_diff{} False{} True{} False{}:
      {==}
    case Laws.O_diff{} False{} False{} True{}:
      {==}
    case Laws.O_diff{} False{} False{} False{}:
      {==}
    case Laws.O_inter{} True{} True{} True{}:
      {==}
    case Laws.O_inter{} True{} True{} False{}:
      {==}
    case Laws.O_inter{} True{} False{} True{}:
      {==}
    case Laws.O_inter{} True{} False{} False{}:
      {==}
    case Laws.O_inter{} False{} True{} True{}:
      {==}
    case Laws.O_inter{} False{} True{} False{}:
      {==}
    case Laws.O_inter{} False{} False{} True{}:
      {==}
    case Laws.O_inter{} False{} False{} False{}:
      {==}

def Laws.uncertain_fragment_fails(o):
  match o:
    case Laws.O_union{}:
      {==}
    case Laws.O_diff{}:
      {==}
    case Laws.O_inter{}:
      {==}

def Laws.samples_decide_regularized(o, a, b):
  match o a b:
    case Laws.O_union{} Laws.G_in{} Laws.G_in{}:
      {==}
    case Laws.O_union{} Laws.G_in{} Laws.G_out{}:
      {==}
    case Laws.O_union{} Laws.G_in{} Laws.G_on{}:
      {==}
    case Laws.O_union{} Laws.G_in{} Laws.G_mixed{}:
      {==}
    case Laws.O_union{} Laws.G_out{} Laws.G_in{}:
      {==}
    case Laws.O_union{} Laws.G_out{} Laws.G_out{}:
      {==}
    case Laws.O_union{} Laws.G_out{} Laws.G_on{}:
      {==}
    case Laws.O_union{} Laws.G_out{} Laws.G_mixed{}:
      {==}
    case Laws.O_union{} Laws.G_on{} Laws.G_in{}:
      {==}
    case Laws.O_union{} Laws.G_on{} Laws.G_out{}:
      {==}
    case Laws.O_union{} Laws.G_on{} Laws.G_on{}:
      {==}
    case Laws.O_union{} Laws.G_on{} Laws.G_mixed{}:
      {==}
    case Laws.O_union{} Laws.G_mixed{} Laws.G_in{}:
      {==}
    case Laws.O_union{} Laws.G_mixed{} Laws.G_out{}:
      {==}
    case Laws.O_union{} Laws.G_mixed{} Laws.G_on{}:
      {==}
    case Laws.O_union{} Laws.G_mixed{} Laws.G_mixed{}:
      {==}
    case Laws.O_diff{} Laws.G_in{} Laws.G_in{}:
      {==}
    case Laws.O_diff{} Laws.G_in{} Laws.G_out{}:
      {==}
    case Laws.O_diff{} Laws.G_in{} Laws.G_on{}:
      {==}
    case Laws.O_diff{} Laws.G_in{} Laws.G_mixed{}:
      {==}
    case Laws.O_diff{} Laws.G_out{} Laws.G_in{}:
      {==}
    case Laws.O_diff{} Laws.G_out{} Laws.G_out{}:
      {==}
    case Laws.O_diff{} Laws.G_out{} Laws.G_on{}:
      {==}
    case Laws.O_diff{} Laws.G_out{} Laws.G_mixed{}:
      {==}
    case Laws.O_diff{} Laws.G_on{} Laws.G_in{}:
      {==}
    case Laws.O_diff{} Laws.G_on{} Laws.G_out{}:
      {==}
    case Laws.O_diff{} Laws.G_on{} Laws.G_on{}:
      {==}
    case Laws.O_diff{} Laws.G_on{} Laws.G_mixed{}:
      {==}
    case Laws.O_diff{} Laws.G_mixed{} Laws.G_in{}:
      {==}
    case Laws.O_diff{} Laws.G_mixed{} Laws.G_out{}:
      {==}
    case Laws.O_diff{} Laws.G_mixed{} Laws.G_on{}:
      {==}
    case Laws.O_diff{} Laws.G_mixed{} Laws.G_mixed{}:
      {==}
    case Laws.O_inter{} Laws.G_in{} Laws.G_in{}:
      {==}
    case Laws.O_inter{} Laws.G_in{} Laws.G_out{}:
      {==}
    case Laws.O_inter{} Laws.G_in{} Laws.G_on{}:
      {==}
    case Laws.O_inter{} Laws.G_in{} Laws.G_mixed{}:
      {==}
    case Laws.O_inter{} Laws.G_out{} Laws.G_in{}:
      {==}
    case Laws.O_inter{} Laws.G_out{} Laws.G_out{}:
      {==}
    case Laws.O_inter{} Laws.G_out{} Laws.G_on{}:
      {==}
    case Laws.O_inter{} Laws.G_out{} Laws.G_mixed{}:
      {==}
    case Laws.O_inter{} Laws.G_on{} Laws.G_in{}:
      {==}
    case Laws.O_inter{} Laws.G_on{} Laws.G_out{}:
      {==}
    case Laws.O_inter{} Laws.G_on{} Laws.G_on{}:
      {==}
    case Laws.O_inter{} Laws.G_on{} Laws.G_mixed{}:
      {==}
    case Laws.O_inter{} Laws.G_mixed{} Laws.G_in{}:
      {==}
    case Laws.O_inter{} Laws.G_mixed{} Laws.G_out{}:
      {==}
    case Laws.O_inter{} Laws.G_mixed{} Laws.G_on{}:
      {==}
    case Laws.O_inter{} Laws.G_mixed{} Laws.G_mixed{}:
      {==}

def tag_and_nz(+a: Laws.Tag, +b: Laws.Tag) -> {Laws.tag_share(a, b) == Bool.not(U64.is_eq(U64.and(Laws.tag_bits(a), Laws.tag_bits(b)), 0u64)) : Bool}:
  match a b:
    case Laws.T_none{} Laws.T_none{}: {==}
    case Laws.T_none{} Laws.T_a{}: {==}
    case Laws.T_none{} Laws.T_b{}: {==}
    case Laws.T_none{} Laws.T_both{}: {==}
    case Laws.T_a{} Laws.T_none{}: {==}
    case Laws.T_a{} Laws.T_a{}: {==}
    case Laws.T_a{} Laws.T_b{}: {==}
    case Laws.T_a{} Laws.T_both{}: {==}
    case Laws.T_b{} Laws.T_none{}: {==}
    case Laws.T_b{} Laws.T_a{}: {==}
    case Laws.T_b{} Laws.T_b{}: {==}
    case Laws.T_b{} Laws.T_both{}: {==}
    case Laws.T_both{} Laws.T_none{}: {==}
    case Laws.T_both{} Laws.T_a{}: {==}
    case Laws.T_both{} Laws.T_b{}: {==}
    case Laws.T_both{} Laws.T_both{}: {==}

def or_false_r(+x: Bool) -> {Bool.or(x, False{}) == x : Bool}:
  match x:
    case True{}: {==}
    case False{}: {==}

def or_false_r_sym(+x: Bool) -> {x == Bool.or(x, False{}) : Bool}:
  match x:
    case True{}: {==}
    case False{}: {==}

def or_comm(+x: Bool, +y: Bool) -> {Bool.or(x, y) == Bool.or(y, x) : Bool}:
  match x y:
    case True{} True{}: {==}
    case True{} False{}: {==}
    case False{} True{}: {==}
    case False{} False{}: {==}

def tag_share_comm(+a: Laws.Tag, +b: Laws.Tag) -> {Laws.tag_share(a, b) == Laws.tag_share(b, a) : Bool}:
  match a b:
    case Laws.T_none{} Laws.T_none{}: {==}
    case Laws.T_none{} Laws.T_a{}: {==}
    case Laws.T_none{} Laws.T_b{}: {==}
    case Laws.T_none{} Laws.T_both{}: {==}
    case Laws.T_a{} Laws.T_none{}: {==}
    case Laws.T_a{} Laws.T_a{}: {==}
    case Laws.T_a{} Laws.T_b{}: {==}
    case Laws.T_a{} Laws.T_both{}: {==}
    case Laws.T_b{} Laws.T_none{}: {==}
    case Laws.T_b{} Laws.T_a{}: {==}
    case Laws.T_b{} Laws.T_b{}: {==}
    case Laws.T_b{} Laws.T_both{}: {==}
    case Laws.T_both{} Laws.T_none{}: {==}
    case Laws.T_both{} Laws.T_a{}: {==}
    case Laws.T_both{} Laws.T_b{}: {==}
    case Laws.T_both{} Laws.T_both{}: {==}

def Laws.carry_inside_z_sound(ta, tb, sa, sb):
  %tag_and_nz(ta, tb) : {Bool.or(_, False{}) == Laws.tag_share(ta, tb) : Bool}
  or_false_r(Laws.tag_share(ta, tb))

def Laws.carry_outside_a_sound(ta, tb, sb, sa):
  %tag_and_nz(ta, tb) : {Bool.or(_, Bool.or(Bool.not(U64.is_eq(U64.and(Laws.tag_bits(ta), Laws.tag_bits(sb)), 0u64)), False{})) == Bool.or(Laws.tag_share(ta, tb), Laws.tag_share(ta, sb)) : Bool}
  %tag_and_nz(ta, sb) : {Bool.or(Laws.tag_share(ta, tb), Bool.or(_, False{})) == Bool.or(Laws.tag_share(ta, tb), Laws.tag_share(ta, sb)) : Bool}
  %or_false_r_sym(Laws.tag_share(ta, sb)) : {Bool.or(Laws.tag_share(ta, tb), _) == Bool.or(Laws.tag_share(ta, tb), Laws.tag_share(ta, sb)) : Bool}
  {==}

def Laws.carry_outside_b_sound(ta, sa, tb, sb):
  %tag_and_nz(ta, tb) : {Bool.or(_, Bool.not(U64.is_eq(U64.and(Laws.tag_bits(tb), Laws.tag_bits(sa)), 0u64))) == Bool.or(Laws.tag_share(ta, tb), Laws.tag_share(tb, sa)) : Bool}
  %tag_and_nz(tb, sa) : {Bool.or(Laws.tag_share(ta, tb), _) == Bool.or(Laws.tag_share(ta, tb), Laws.tag_share(tb, sa)) : Bool}
  {==}

def or_and_false(+oa: Bool, +ob: Bool) -> {Bool.or(Bool.and(oa, False{}), Bool.and(ob, False{})) == False{} : Bool}:
  match oa ob:
    case True{} True{}: {==}
    case True{} False{}: {==}
    case False{} True{}: {==}
    case False{} False{}: {==}

def tag_share_none_l(+b: Laws.Tag) -> {False{} == Laws.tag_share(Laws.T_none{}, b) : Bool}:
  match b:
    case Laws.T_none{}: {==}
    case Laws.T_a{}: {==}
    case Laws.T_b{}: {==}
    case Laws.T_both{}: {==}

def tag_share_none_r(+a: Laws.Tag) -> {False{} == Laws.tag_share(a, Laws.T_none{}) : Bool}:
  match a:
    case Laws.T_none{}: {==}
    case Laws.T_a{}: {==}
    case Laws.T_b{}: {==}
    case Laws.T_both{}: {==}

def Laws.carry_fresh_never_skips(tb, sb, oa, ob):
  %tag_and_nz(Laws.T_none{}, tb) : {Bool.or(_, Bool.or(Bool.and(oa, Bool.not(U64.is_eq(U64.and(0u64, Laws.tag_bits(sb)), 0u64))), Bool.and(ob, Bool.not(U64.is_eq(U64.and(Laws.tag_bits(tb), 0u64), 0u64))))) == False{} : Bool}
  %tag_and_nz(Laws.T_none{}, sb) : {Bool.or(Laws.tag_share(Laws.T_none{}, tb), Bool.or(Bool.and(oa, _), Bool.and(ob, Bool.not(U64.is_eq(U64.and(Laws.tag_bits(tb), 0u64), 0u64))))) == False{} : Bool}
  %tag_and_nz(tb, Laws.T_none{}) : {Bool.or(Laws.tag_share(Laws.T_none{}, tb), Bool.or(Bool.and(oa, Laws.tag_share(Laws.T_none{}, sb)), Bool.and(ob, _))) == False{} : Bool}
  %tag_share_none_l(tb) : {Bool.or(_, Bool.or(Bool.and(oa, Laws.tag_share(Laws.T_none{}, sb)), Bool.and(ob, Laws.tag_share(tb, Laws.T_none{})))) == False{} : Bool}
  %tag_share_none_l(sb) : {Bool.or(Bool.and(oa, _), Bool.and(ob, Laws.tag_share(tb, Laws.T_none{}))) == False{} : Bool}
  %tag_share_none_r(tb) : {Bool.or(Bool.and(oa, False{}), Bool.and(ob, _)) == False{} : Bool}
  or_and_false(oa, ob)

def Laws.carry_cross_operand_never_skips(ma, mb, oa, ob):
  match ma mb oa ob:
    case True{} True{} True{} True{}: {==}
    case True{} True{} True{} False{}: {==}
    case True{} True{} False{} True{}: {==}
    case True{} True{} False{} False{}: {==}
    case True{} False{} True{} True{}: {==}
    case True{} False{} True{} False{}: {==}
    case True{} False{} False{} True{}: {==}
    case True{} False{} False{} False{}: {==}
    case False{} True{} True{} True{}: {==}
    case False{} True{} True{} False{}: {==}
    case False{} True{} False{} True{}: {==}
    case False{} True{} False{} False{}: {==}
    case False{} False{} True{} True{}: {==}
    case False{} False{} True{} False{}: {==}
    case False{} False{} False{} True{}: {==}
    case False{} False{} False{} False{}: {==}

def Laws.carry_skip_sound(ta, sa, oa, tb, sb, ob):
  %tag_and_nz(ta, tb) : {Bool.or(_, Bool.or(Bool.and(oa, Bool.not(U64.is_eq(U64.and(Laws.tag_bits(ta), Laws.tag_bits(sb)), 0u64))), Bool.and(ob, Bool.not(U64.is_eq(U64.and(Laws.tag_bits(tb), Laws.tag_bits(sa)), 0u64))))) == Laws.z_skip_spec(ta, sa, oa, tb, sb, ob) : Bool}
  %tag_and_nz(ta, sb) : {Bool.or(Laws.tag_share(ta, tb), Bool.or(Bool.and(oa, _), Bool.and(ob, Bool.not(U64.is_eq(U64.and(Laws.tag_bits(tb), Laws.tag_bits(sa)), 0u64))))) == Laws.z_skip_spec(ta, sa, oa, tb, sb, ob) : Bool}
  %tag_and_nz(tb, sa) : {Bool.or(Laws.tag_share(ta, tb), Bool.or(Bool.and(oa, Laws.tag_share(ta, sb)), Bool.and(ob, _))) == Laws.z_skip_spec(ta, sa, oa, tb, sb, ob) : Bool}
  {==}

def skip_sound_sym(+ta: Laws.Tag, +sa: Laws.Tag, +oa: Bool, +tb: Laws.Tag, +sb: Laws.Tag, +ob: Bool) -> {Laws.z_skip_spec(ta, sa, oa, tb, sb, ob) == B.pair_skip(Laws.tag_bits(ta), Laws.tag_bits(sa), oa, Laws.tag_bits(tb), Laws.tag_bits(sb), ob) : Bool}:
  %Laws.carry_skip_sound(ta, sa, oa, tb, sb, ob) : {_ == B.pair_skip(Laws.tag_bits(ta), Laws.tag_bits(sa), oa, Laws.tag_bits(tb), Laws.tag_bits(sb), ob) : Bool}
  {==}

def Laws.carry_skip_symmetric(ta, sa, oa, tb, sb, ob):
  %skip_sound_sym(ta, sa, oa, tb, sb, ob) : {_ == B.pair_skip(Laws.tag_bits(tb), Laws.tag_bits(sb), ob, Laws.tag_bits(ta), Laws.tag_bits(sa), oa) : Bool}
  %skip_sound_sym(tb, sb, ob, ta, sa, oa) : {Laws.z_skip_spec(ta, sa, oa, tb, sb, ob) == _ : Bool}
  %tag_share_comm(tb, ta) : {Bool.or(_, Bool.or(Bool.and(oa, Laws.tag_share(ta, sb)), Bool.and(ob, Laws.tag_share(tb, sa)))) == Laws.z_skip_spec(tb, sb, ob, ta, sa, oa) : Bool}
  %or_comm(Bool.and(ob, Laws.tag_share(tb, sa)), Bool.and(oa, Laws.tag_share(ta, sb))) : {Bool.or(Laws.tag_share(tb, ta), _) == Laws.z_skip_spec(tb, sb, ob, ta, sa, oa) : Bool}
  {==}

def Laws.mirror_turns_a_plane_over(w, same):
  {==}

def Laws.mirror_turns_a_patch_over(w, same):
  {==}

def not_not(b: Bool) -> {Bool.not(Bool.not(b)) == b : Bool}:
  match b:
    case True{}: {==}
    case False{}: {==}

def Laws.mirror_twice_restores_every_face(s, same):
  match s:
    case G.GV_pl{w}: not_not(same)
    case G.GV_bp{w}: not_not(same)
    case G.GV_f{w}: {==}
    case G.GV_p{w}: {==}
    case G.GV_d{w}: {==}
    case G.GV_v2{w}: {==}
    case G.GV_dom{w}: {==}
    case G.GV_ln{w}: {==}
    case G.GV_cc{w}: {==}
    case G.GV_bz{w}: {==}
    case G.GV_rq{w}: {==}
    case G.GV_sp{w}: {==}
    case G.GV_cy{w}: {==}
    case G.GV_co{w}: {==}
    case G.GV_to{w}: {==}
    case G.GV_bb{w}: {==}
    case G.GV_nb{w}: {==}
    case G.GV_ts{w}: {==}
    case G.GV_tb{w}: {==}
    case G.GV_hx{w}: {==}
    case G.GV_sh{w}: {==}

def ce_twice(c: Ty.Coedge) -> {B.ce_flip(B.ce_flip(c)) == c : Ty.Coedge}:
  match c:
    case Ty.Ce{+g, +e, f, +tr}:
      match f:
        case True{}: {==}
        case False{}: {==}

def Laws.mirror_twice_restores_every_coedge(xs):
  match xs:
    case []: {==}
    case +h <> +t:
      %ce_twice(h) : {B.ce_flip(B.ce_flip(h)) <> B.ces_mir(B.ces_mir(t)) == _ <> t : List<&2, Ty.Coedge>}
      %Laws.mirror_twice_restores_every_coedge(t) : {B.ce_flip(B.ce_flip(h)) <> B.ces_mir(B.ces_mir(t)) == B.ce_flip(B.ce_flip(h)) <> _ : List<&2, Ty.Coedge>}
      {==}
