import Base
import ../../src/c01/types.bend as V
import ../../src/c03/types.bend as G
import ../../src/c06/build.bend as BD
import ../../src/c07/mem.bend as Mm
import ../../src/c08/bool.bend as B8
import ../../src/k1/fb.bend as FB
import ../../src/k1/sf.bend as SF
import ../../src/k1/ss.bend as SS

law box_disjoint_symmetric:
  for a: FB.BB
  for b: FB.BB
  {FB.bb_dis(a, b) == FB.bb_dis(b, a) : Bool}

law exact_faces_keep_path_membership:
  for g: G.GVal
  for es: List<&2, Mm.Er>
  for slv: F64
  {Mm.uv_has(Mm.uv_of(False{}, g, es, slv)) == False{} : Bool}

law lineage_one_name_per_face:
  for xs: List<&2, B8.LK>
  for all: List<&2, B8.LK>
  for seen: List<&2, B8.LK>
  {List.length(&2, BD.Fn, B8.lk_fns(xs, all, seen)) == List.length(&2, B8.LK, xs) : Nat}

law k5_unbounded_refuses_kind:
  for s1: SF.SF
  for s2: SF.SF
  for gs: List<&2, G.GVal>
  for bx: SS.BX
  for hs: List<&2, V.Point>
  {SS.k5_run(False{}, s1, s2, gs, bx, hs) == SS.ICS{[], SS.why_kind()} : SS.ICS}

law k5_skip_preserves_state:
  for p: V.Point
  for s1: SF.SF
  for s2: SF.SF
  for h: F64
  for gs: List<&2, G.GVal>
  for bx: SS.BX
  for tb: SS.BX
  for trs: List<&2, SS.TR>
  for rest: SS.ICS
  {SS.k5_one(True{}, p, s1, s2, h, gs, bx, tb, trs, rest) == SS.K5S{rest, trs} : SS.K5S}

law k5_out_of_box_trace_skipped:
  for tr: SS.TR
  for s1: SF.SF
  for s2: SF.SF
  for gs: List<&2, G.GVal>
  for bx: SS.BX
  for rest: SS.ICS
  {SS.k5_add_go(False{}, tr, s1, s2, gs, bx, rest) == rest : SS.ICS}

law k5_far_pairs_empty:
  for g1: G.GVal
  for g2: G.GVal
  for bx: SS.BX
  for hs: List<&2, V.Point>
  {SS.ssi_bh_f(True{}, g1, g2, bx, hs) == SS.ICS{[], 0u64} : SS.ICS}

law k5_ssi_b_delegates_to_ssi_bh:
  for g1: G.GVal
  for g2: G.GVal
  for bx: SS.BX
  {SS.ssi_b(g1, g2, bx) == SS.ssi_bh(g1, g2, bx, []) : SS.ICS}

law k5_ssi_delegates_to_bx_all:
  for g1: G.GVal
  for g2: G.GVal
  {SS.ssi(g1, g2) == SS.ssi_b(g1, g2, SS.bx_all()) : SS.ICS}

law k5_seen_empty_false:
  for p: V.Point
  for tp: V.Dir
  {SS.k5_seen([], p, tp) == False{} : Bool}

law k5_bp_domain_unit:
  for s: SF.SF
  for bx: SS.BX
  {SS.pd_of_k(6u64, s, bx) == SS.PD{0.0f64, 1.0f64, 0.0f64, 1.0f64} : SS.PD}
