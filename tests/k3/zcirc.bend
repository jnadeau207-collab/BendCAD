import Base
import ../../src/c06/model.bend as M
import ../../src/c06/sx.bend as S
import ../../src/c06/iv.bend as I
import ../../src/k1/gb.bend as GB
import ../../src/c07/ivx.bend as X
import ../../src/c04/ops.bend as C4
import ../../src/c03/types.bend as G
import ../../src/k1/px.bend as PX
import ../../src/k1/ss.bend as SS
import ../../src/k1/ef.bend as EF
import ../../src/k1/co.bend as CO
import ../../src/k1/gw.bend as W
import ../../src/k1/fb.bend as FB
import ../../src/k1/sf.bend as SF
import ../../src/k1/ls.bend as L
import ../../src/c07/sol.bend as SO
import ../../src/c04/types.bend as Ty
import ../../src/c01/types.bend as V
import ../../src/k1/asm.bend as K1
import ../../src/c08/bool.bend as B8
import ../../src/base/par.bend as B

law read_go:
  for m: File & Result<&1, &1, (U32 & String), String>
  IO(String)

def read_go(m):
  (f, r) = m
  do IO<String>:
    data : String <- IO.pass(String, r)
    x : Unit <- File.close(f)
    return data

law size_go:
  for m: File & Result<&1, &1, (U32 & String), U32>
  IO(String)

def size_go(m):
  (f, r) = m
  do IO<String>:
    n : U32 <- IO.pass(U32, r)
    d : File & Result<&1, &1, (U32 & String), String> <- File.read(f, U32.add(n, 1))
    read_go(d)

law read_file:
  for path: String
  IO(String)

def read_file(path):
  do IO<String>:
    f : File <- IO.try(File, File.open(path, "r"))
    m : File & Result<&1, &1, (U32 & String), U32> <- File.size(f)
    size_go(m)

def bps_s(bs: List<&2, PX.BP>) -> String:
  match bs:
    case []: ""
    case +b <> +t: " v" ++ Nat.show(PX.bp_v(b)) ++ "@" ++ F64.show(PX.bp_s(b)) ++ bps_s(t)

def ics_dbg(cs: List<&2, SS.IC>, +hs: List<&2, PX.HX>, +ba: FB.KB, +fa: Nat, +bb: FB.KB, +fb: Nat, +g: PX.GV) -> String:
  match cs:
    case []: ""
    case +c <> +t:
      +k = SS.ic_kind(c)
      +cc = PX.cc_of(SS.ic_curve(c))
      Bool.pick(String, U64.is_eq(k, 2u64), "  pair " ++ Nat.show(fa) ++ " " ++ Nat.show(fb) ++ " circle hb:" ++ bps_s(PX.dedup_bp(PX.bp_sort(PX.bps_circ(hs, cc)))) ++ " | va:" ++ bps_s(PX.vbps_circ(PX.face_es(ba, fa), ba, cc, g, ba, fa, bb, fb)) ++ " | vb:" ++ bps_s(PX.vbps_circ(PX.face_es(bb, fb), bb, cc, g, ba, fa, bb, fb)) ++ "
", "") ++ ics_dbg(t, hs, ba, fa, bb, fb, g)

def pairs_dbg(fbs: List<&2, Nat>, +hs: List<&2, PX.HX>, +ba: FB.KB, +fa: Nat, +bb: FB.KB, +g: PX.GV) -> String:
  match fbs:
    case []: ""
    case +fb <> +t:
      +ph = PX.pair_hits(hs, PX.face_es(ba, fa), fa, PX.face_es(bb, fb), fb)
      +r = SS.ssi_b(FB.face_surf(ba, fa), FB.face_surf(bb, fb), PX.pj_box(FB.face_bb(ba, fa), FB.face_bb(bb, fb)))
      ics_dbg(SS.ics_ics(r), ph, ba, fa, bb, fb, g) ++ pairs_dbg(t, hs, ba, fa, bb, g)

def dbg(+ba0: FB.KB, +bb0: FB.KB, +fa: Nat) -> String:
  +ba = FB.kb_poly(ba0)
  +bb = FB.kb_poly(bb0)
  +va = PX.add_vs(Ty.brep_vs(FB.kb_br(ba)), PX.gv_empty(), [])
  +vb = PX.add_vs(Ty.brep_vs(FB.kb_br(bb)), PX.vm_g(va), [])
  +hs = PX.all_hits(ba, bb, PX.vm_g(vb))
  +cps = CO.coin_pairs(ba, bb)
  +cx0 = CO.crossings(cps, ba, bb, PX.hs_g(hs))
  +tj = CO.tjunctions(cps, ba, bb, CO.cx_g(cx0))
  +hs2 = List.append(&2, PX.HX, PX.hs_hs(hs), List.append(&2, PX.HX, CO.cx_hs(cx0), CO.cx_hs(tj)))
  pairs_dbg(L.nat_range(FB.nfaces(bb)), hs2, ba, fa, bb, CO.cx_g(tj))

def placed(+cs: List<&2, M.CE>, +id: U64) -> Ty.Brep:
  +b = M.nr_body(M.ce_r(M.ce_find(cs, id)))
  +pl = M.bd_pl(b)
  B8.xf_brep(M.pl_m(pl), M.pl_tx(pl), M.pl_ty(pl), M.pl_tz(pl), M.bd_brep(b))

def go(+args: List<&2, String>, +src: String) -> IO(Unit):
  +p = S.part_of(S.ps_xs(S.parse(src)))
  +ia = S.u64_of(S.Sx_a{S.arg_at(args, 2n)})
  +ib = S.u64_of(S.Sx_a{S.arg_at(args, 3n)})
  +fa = U64.to_nat(S.u64_of(S.Sx_a{S.arg_at(args, 4n)}))
  +cs = M.ev_for(p, [ia, ib], [])
  IO.print(dbg(FB.kb_of(placed(cs, ia)), FB.kb_of(placed(cs, ib)), fa))

def run(+args: List<&2, String>) -> IO(Unit):
  do IO<Unit>:
    src : String <- read_file(S.arg_at(args, 1n))
    go(args, src)

def main() -> IO(Unit):
  do IO<Unit>:
    args : List<String> <- IO.args()
    run(S.args_l(args))
