import Base
import ../../src/c06/model.bend as M
import ../../src/c06/sx.bend as S
import ../../src/k1/gb.bend as GB
import ../../src/c04/types.bend as Ty
import ../../src/c01/types.bend as V
import ../../src/c03/types.bend as G
import ../../src/k1/ls.bend as L
import ../../src/k1/asm.bend as K1
import ../../src/c08/bool.bend as B8
import ../../src/k1/ss.bend as SS
import ../../src/k1/sf.bend as KS
import ../../src/k1/fb.bend as FB
import ../../src/k1/px.bend as PX
import ../../src/k1/ef.bend as EF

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

def p_s(+p: V.Point) -> String:
  "(" ++ F64.show(V.pt_x(p)) ++ "," ++ F64.show(V.pt_y(p)) ++ "," ++ F64.show(V.pt_z(p)) ++ ")"

def b_s(+b: Bool) -> String:
  Bool.pick(String, b, "1", "0")

def cert_bad(ps: List<&2, V.Point>, +s1: KS.SF, +s2: KS.SF, +gs: List<&2, G.GVal>, +bx: SS.BX, +i: Nat) -> String:
  match ps:
    case []: ""
    case +h <> +t:
      +c = EF.cert_gs(gs, h)
      +need = SS.bx_in(bx, h)
      +bad = Bool.and(need, Bool.not(EF.ct_ok(c)))
      Bool.pick(String, bad, "      certfail i=" ++ Nat.show(i) ++ " p=" ++ p_s(h) ++ " f1=" ++ F64.show(KS.sf_f(s1, h)) ++ " f2=" ++ F64.show(KS.sf_f(s2, h)) ++ "
", "") ++ cert_bad(t, s1, s2, gs, bx, Nat.add(i, 1n))

type SR is Data:
  SR{ s: String, seen: List<&2, V.Point> }

def sr_s(+r: SR) -> String:
  SR{s, seen} = r
  s

def sr_seen(+r: SR) -> List<&2, V.Point>:
  SR{s, seen} = r
  seen

def sd_one(skip: Bool, +p: V.Point, +s1: KS.SF, +s2: KS.SF, +h: F64, +gs: List<&2, G.GVal>, +bx: SS.BX, +tb: SS.BX, +seen: List<&2, V.Point>) -> SR:
  match skip:
    case True{}: SR{"", seen}
    case False{}:
      +tr = SS.fr_seed(s1, s2, h, p, tb)
      +ps = SS.tr_pts(tr)
      SR{"    trace seed=" ++ p_s(p) ++ " ok=" ++ b_s(SS.tr_ok(tr)) ++ " closed=" ++ b_s(SS.tr_closed(tr)) ++ " n=" ++ Nat.show(List.length(&2, V.Point, ps)) ++ " last=" ++ p_s(L.last_p(ps, p)) ++ "
" ++ cert_bad(ps, s1, s2, gs, bx, 0n), List.append(&2, V.Point, ps, seen)}

def seeds_dbg(qs: List<&2, V.Vec2>, +sb: KS.SF, +s1: KS.SF, +s2: KS.SF, +h: F64, +gs: List<&2, G.GVal>, +bx: SS.BX, +vd: SS.PD, +tb: SS.BX, +seen: List<&2, V.Point>) -> String:
  match qs:
    case []: ""
    case +q <> +t:
      +p1 = SS.fr_pt(sb, V.v2_x(q), V.v2_y(q), vd)
      +tn = KS.dunit(SS.fr_tan(s1, s2, p1))
      +p = KS.newton2(10n, s1, s2, p1, tn, p1)
      +on = F64.is_lt(F64.max(F64.abs(KS.sf_f(s1, p)), F64.abs(KS.sf_f(s2, p))), F64.mul(1.0e-6f64, h))
      +r = sd_one(Bool.or(Bool.not(on), SS.fr_near(seen, p, F64.mul(1.5f64, h))), p, s1, s2, h, gs, bx, tb, seen)
      sr_s(r) ++ seeds_dbg(t, sb, s1, s2, h, gs, bx, vd, tb, sr_seen(r))

def tor_dbg(+g1: G.GVal, +g2: G.GVal, +bx: SS.BX) -> String:
  +s1 = KS.sf_of(g1)
  +s2 = KS.sf_of(g2)
  +t1 = KS.is_tor(s1)
  +st = Bool.pick(KS.SF, t1, s1, s2)
  +so = Bool.pick(KS.SF, t1, s2, s1)
  +vd = SS.vd_tor(bx, st)
  +gs = {[g1, g2] : List<&2, G.GVal>}
  "  h=" ++ F64.show(SS.fr_h(so, st)) ++ "
" ++ seeds_dbg(SS.fr_seeds(st, so, vd), st, so, st, SS.fr_h(so, st), gs, bx, vd, SS.bx_all(), [])

def pair_go(fbs: List<&2, Nat>, +ba: FB.KB, +fa: Nat, +bb: FB.KB) -> String:
  match fbs:
    case []: ""
    case +fb <> +t:
      +g1 = FB.face_surf(ba, fa)
      +g2 = FB.face_surf(bb, fb)
      +bx = PX.pj_box(FB.face_bb(ba, fa), FB.face_bb(bb, fb))
      +r = SS.ssi_b(g1, g2, bx)
      +w = SS.ics_why(r)
      +tor = Bool.or(KS.is_tor(KS.sf_of(g1)), KS.is_tor(KS.sf_of(g2)))
      Bool.pick(String, U64.is_eq(w, 0u64), "",
        "pair " ++ Nat.show(fa) ++ " " ++ Nat.show(fb) ++ " kinds " ++ U64.show(KS.sf_kind(KS.sf_of(g1))) ++ "/" ++ U64.show(KS.sf_kind(KS.sf_of(g2))) ++ " why " ++ U64.show(w) ++ " nics " ++ Nat.show(List.length(&2, SS.IC, SS.ics_ics(r))) ++ "
" ++ Bool.pick(String, tor, tor_dbg(g1, g2, bx), "")) ++ pair_go(t, ba, fa, bb)

def all_go(fas: List<&2, Nat>, +ba: FB.KB, +bb: FB.KB) -> String:
  match fas:
    case []: "done"
    case +fa <> +t: pair_go(L.nat_range(FB.nfaces(bb)), ba, fa, bb) ++ all_go(t, ba, bb)

def placed(+cs: List<&2, M.CE>, +id: U64) -> Ty.Brep:
  +b = M.nr_body(M.ce_r(M.ce_find(cs, id)))
  +pl = M.bd_pl(b)
  B8.xf_brep(M.pl_m(pl), M.pl_tx(pl), M.pl_ty(pl), M.pl_tz(pl), M.bd_brep(b))

def go(+args: List<&2, String>, +src: String) -> IO(Unit):
  +p = S.part_of(S.ps_xs(S.parse(src)))
  +ia = S.u64_of(S.Sx_a{S.arg_at(args, 2n)})
  +ib = S.u64_of(S.Sx_a{S.arg_at(args, 3n)})
  +cs = M.ev_for(p, [ia, ib], [])
  +ba = FB.kb_poly(FB.kb_of(placed(cs, ia)))
  +bb = FB.kb_poly(FB.kb_of(placed(cs, ib)))
  IO.print(all_go(L.nat_range(FB.nfaces(ba)), ba, bb))

def run(+args: List<&2, String>) -> IO(Unit):
  do IO<Unit>:
    src : String <- read_file(S.arg_at(args, 1n))
    go(args, src)

def main() -> IO(Unit):
  do IO<Unit>:
    args : List<String> <- IO.args()
    run(S.args_l(args))
