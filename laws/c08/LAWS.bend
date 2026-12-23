import Base
import ../../src/c08/bool.bend as B
import ../../src/c03/types.bend as G
import ../../src/c04/types.bend as Ty

type BOp is Data:
  O_union{}
  O_diff{}
  O_inter{}

type Cfg is Data:
  C_apart{}
  C_a_in_b{}
  C_b_in_a{}
  C_crossing{}

type Res is Data:
  R_carry_a{}
  R_carry_b{}
  R_both{}
  R_empty{}
  R_cavity{}
  R_fail{}
  R_continue{}

def tag(o: BOp) -> U64:
  match o:
    case O_union{}: B.tag_union()
    case O_diff{}: B.tag_diff()
    case O_inter{}: B.tag_inter()

def dec(c: Cfg) -> U64:
  match c:
    case C_apart{}: B.dec_sep()
    case C_a_in_b{}: B.dec_ainb()
    case C_b_in_a{}: B.dec_bina()
    case C_crossing{}: 3u64

def res_code(r: Res) -> U64:
  match r:
    case R_carry_a{}: 0u64
    case R_carry_b{}: 1u64
    case R_both{}: 2u64
    case R_empty{}: 3u64
    case R_cavity{}: 4u64
    case R_fail{}: 5u64
    case R_continue{}: 10u64

def regularized(o: BOp, c: Cfg) -> Res:
  match o c:
    case O_union{} C_apart{}: R_both{}
    case O_union{} C_a_in_b{}: R_carry_b{}
    case O_union{} C_b_in_a{}: R_carry_a{}
    case O_diff{} C_apart{}: R_carry_a{}
    case O_diff{} C_a_in_b{}: R_empty{}
    case O_diff{} C_b_in_a{}: R_cavity{}
    case O_inter{} C_apart{}: R_empty{}
    case O_inter{} C_a_in_b{}: R_carry_a{}
    case O_inter{} C_b_in_a{}: R_carry_b{}
    case _ C_crossing{}: R_fail{}

def with_empty(ea: Bool, eb: Bool, same: Bool, o: BOp) -> Res:
  match ea eb:
    case True{} True{}: R_empty{}
    case True{} False{}:
      match same o:
        case True{} O_diff{}: R_empty{}
        case True{} _: R_carry_a{}
        case False{} O_union{}: R_carry_b{}
        case False{} _: R_empty{}
    case False{} True{}:
      match same o:
        case True{} O_diff{}: R_empty{}
        case True{} _: R_carry_a{}
        case False{} O_inter{}: R_empty{}
        case False{} _: R_carry_a{}
    case False{} False{}:
      match same o:
        case True{} O_diff{}: R_empty{}
        case True{} _: R_carry_a{}
        case False{} _: R_continue{}

type Agg is Data:
  G_in{}
  G_out{}
  G_on{}
  G_mixed{}

def agg(g: Agg) -> U64:
  match g:
    case G_in{}: B.agg_in()
    case G_out{}: B.agg_out()
    case G_on{}: 0u64
    case G_mixed{}: 3u64

def cfg(a: Agg, b: Agg) -> Cfg:
  match a b:
    case G_out{} G_out{}: C_apart{}
    case G_in{} G_out{}: C_a_in_b{}
    case G_out{} G_in{}: C_b_in_a{}
    case _ _: C_crossing{}

law outcome_is_regularized:
  for +o: BOp
  for +c: Cfg
  {B.outcome(tag(o), dec(c)) == res_code(regularized(o, c)) : U64}

law empty_algebra:
  for +o: BOp
  for +ea: Bool
  for +eb: Bool
  for +same: Bool
  {B.empty_outcome(tag(o), ea, eb, same) == res_code(with_empty(ea, eb, same, o)) : U64}

law uncertain_fragment_fails:
  for o: BOp
  {B.keep_frag(tag(o), B.fc_unc()) == 2u64 : U64}

law samples_decide_regularized:
  for +o: BOp
  for +a: Agg
  for +b: Agg
  {B.outcome(tag(o), B.decide(agg(a), agg(b))) == res_code(regularized(o, cfg(a, b))) : U64}

type Tag is Data:
  T_none{}
  T_a{}
  T_b{}
  T_both{}

def tag_bits(t: Tag) -> U64:
  match t:
    case T_none{}: 0u64
    case T_a{}: 1u64
    case T_b{}: 2u64
    case T_both{}: 3u64

def tag_share(a: Tag, b: Tag) -> Bool:
  match a b:
    case T_none{} _: False{}
    case _ T_none{}: False{}
    case T_a{} T_b{}: False{}
    case T_b{} T_a{}: False{}
    case _ _: True{}

def z_skip_spec(+ta: Tag, +sa: Tag, +oa: Bool, +tb: Tag, +sb: Tag, +ob: Bool) -> Bool:
  Bool.or(tag_share(ta, tb), Bool.or(Bool.and(oa, tag_share(ta, sb)), Bool.and(ob, tag_share(tb, sa))))

law carry_inside_z_sound:
  for +ta: Tag
  for +tb: Tag
  for +sa: U64
  for +sb: U64
  {B.pair_skip(tag_bits(ta), sa, False{}, tag_bits(tb), sb, False{}) == tag_share(ta, tb) : Bool}

law carry_outside_a_sound:
  for +ta: Tag
  for +tb: Tag
  for +sb: Tag
  for +sa: U64
  {B.pair_skip(tag_bits(ta), sa, True{}, tag_bits(tb), tag_bits(sb), False{}) == Bool.or(tag_share(ta, tb), tag_share(ta, sb)) : Bool}

law carry_outside_b_sound:
  for +ta: Tag
  for +sa: Tag
  for +tb: Tag
  for +sb: U64
  {B.pair_skip(tag_bits(ta), tag_bits(sa), False{}, tag_bits(tb), sb, True{}) == Bool.or(tag_share(ta, tb), tag_share(tb, sa)) : Bool}

law carry_fresh_never_skips:
  for +tb: Tag
  for +sb: Tag
  for +oa: Bool
  for +ob: Bool
  {B.pair_skip(0u64, 0u64, oa, tag_bits(tb), tag_bits(sb), ob) == False{} : Bool}

law carry_cross_operand_never_skips:
  for +ma: Bool
  for +mb: Bool
  for +oa: Bool
  for +ob: Bool
  {B.pair_skip(Bool.pick(U64, ma, 0u64, 1u64), 1u64, oa, Bool.pick(U64, mb, 0u64, 2u64), 2u64, ob) == False{} : Bool}

law carry_skip_sound:
  for +ta: Tag
  for +sa: Tag
  for +oa: Bool
  for +tb: Tag
  for +sb: Tag
  for +ob: Bool
  {B.pair_skip(tag_bits(ta), tag_bits(sa), oa, tag_bits(tb), tag_bits(sb), ob) == z_skip_spec(ta, sa, oa, tb, sb, ob) : Bool}

law carry_skip_symmetric:
  for +ta: Tag
  for +sa: Tag
  for +oa: Bool
  for +tb: Tag
  for +sb: Tag
  for +ob: Bool
  {B.pair_skip(tag_bits(ta), tag_bits(sa), oa, tag_bits(tb), tag_bits(sb), ob) == B.pair_skip(tag_bits(tb), tag_bits(sb), ob, tag_bits(ta), tag_bits(sa), oa) : Bool}

law mirror_turns_a_plane_over:
  for w: G.Plane3
  for +same: Bool
  {B.mir_same(G.GV_pl{w}, same) == Bool.not(same) : Bool}

law mirror_turns_a_patch_over:
  for w: G.BezP
  for +same: Bool
  {B.mir_same(G.GV_bp{w}, same) == Bool.not(same) : Bool}

law mirror_twice_restores_every_face:
  for +s: G.GVal
  for +same: Bool
  {B.mir_same(s, B.mir_same(s, same)) == same : Bool}

law mirror_twice_restores_every_coedge:
  for xs: List<&2, Ty.Coedge>
  {B.ces_mir(B.ces_mir(xs)) == xs : List<&2, Ty.Coedge>}
