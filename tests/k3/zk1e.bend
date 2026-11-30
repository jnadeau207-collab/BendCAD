import Base
import ../../src/c06/model.bend as M
import ../../src/c06/sx.bend as S
import ../../src/k1/gb.bend as GB
import ../../src/c04/types.bend as Ty
import ../../src/c01/types.bend as V
import ../../src/k1/asm.bend as K1
import ../../src/c08/bool.bend as B8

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

def cnt(cs: List<&2, Ty.Coedge>, +i: Nat, +acc: Nat) -> Nat:
  match cs:
    case []: acc
    case +h <> +t: cnt(t, i, Bool.pick(Nat, Nat.is_eq(Ty.he_idx(Ty.ce_edge(h)), i), Nat.add(acc, 1n), acc))

def p_s(+p: V.Point) -> String:
  "(" ++ F64.show(V.pt_x(p)) ++ "," ++ F64.show(V.pt_y(p)) ++ "," ++ F64.show(V.pt_z(p)) ++ ")"

def vx_nth(xs: List<&2, Ty.Vertex>, +i: Nat) -> V.Point:
  match xs:
    case []: V.Pt{0.0f64, 0.0f64, 0.0f64}
    case +h <> +t:
      match i:
        case 0n: Ty.vx_p(h)
        case 1n+(+j): vx_nth(t, j)

def k_s(+k: Ty.EdgeKind) -> String:
  match k:
    case Ty.EK_curve{+c, +d}: Bool.pick(String, GB.line_k(k), "line", "curve")
    case Ty.EK_degenerate{}: "degen"

def es_s(es: List<&2, Ty.Edge>, +i: Nat, +vs: List<&2, Ty.Vertex>, +cs: List<&2, Ty.Coedge>) -> String:
  match es:
    case []: ""
    case +h <> +t:
      +n = cnt(cs, i, 0n)
      +a = Ty.hv_idx(Ty.ed_v0(h))
      +b = Ty.hv_idx(Ty.ed_v1(h))
      +line = "  e " ++ Nat.show(i) ++ " use " ++ Nat.show(n) ++ " " ++ k_s(Ty.ed_kind(h)) ++ " v" ++ Nat.show(a) ++ p_s(vx_nth(vs, a)) ++ " v" ++ Nat.show(b) ++ p_s(vx_nth(vs, b)) ++ "
"
      Bool.pick(String, Nat.is_eq(n, 2n), "", line) ++ es_s(t, Nat.add(i, 1n), vs, cs)

def bad_es(es: List<&2, Ty.Edge>, +i: Nat, +cs: List<&2, Ty.Coedge>) -> List<&2, Nat>:
  match es:
    case []: []
    case +h <> +t:
      +rest = bad_es(t, Nat.add(i, 1n), cs)
      Bool.pick(List<&2, Nat>, Nat.is_eq(cnt(cs, i, 0n), 2n), rest, i <> rest)

def nat_in(+x: Nat, xs: List<&2, Nat>) -> Bool:
  match xs:
    case []: False{}
    case +h <> +t: Bool.or(Nat.is_eq(h, x), nat_in(x, t))

def hces_es(hs: List<&2, Ty.HCoedge>, +cs: List<&2, Ty.Coedge>) -> List<&2, Nat>:
  match hs:
    case []: []
    case +h <> +t: Ty.he_idx(Ty.ce_edge(K1.nth_ce0(cs, Ty.hc_idx(h)))) <> hces_es(t, cs)

def hls_es(hs: List<&2, Ty.HLoop>, +ls: List<&2, Ty.Loop>, +cs: List<&2, Ty.Coedge>) -> List<&2, Nat>:
  match hs:
    case []: []
    case +h <> +t: List.append(&2, Nat, hces_es(Ty.lp_ces(K1.nth_lp0(ls, Ty.hlp_idx(h))), cs), hls_es(t, ls, cs))

def ns_s(xs: List<&2, Nat>) -> String:
  match xs:
    case []: ""
    case +h <> +t: " " ++ Nat.show(h) ++ ns_s(t)

def any_in(xs: List<&2, Nat>, +bs: List<&2, Nat>) -> Bool:
  match xs:
    case []: False{}
    case +h <> +t: Bool.or(nat_in(h, bs), any_in(t, bs))

def fas_s(fs: List<&2, Ty.Face>, +i: Nat, +ls: List<&2, Ty.Loop>, +cs: List<&2, Ty.Coedge>, +bs: List<&2, Nat>) -> String:
  match fs:
    case []: ""
    case +h <> +t:
      +es = hls_es(Ty.fa_loops(h), ls, cs)
      Bool.pick(String, any_in(es, bs), "  f " ++ Nat.show(i) ++ " same " ++ Bool.pick(String, Ty.fa_same(h), "1", "0") ++ " :" ++ ns_s(es) ++ "
", "") ++ fas_s(t, Nat.add(i, 1n), ls, cs, bs)

def dbg(+kr: K1.KR) -> String:
  +b = K1.kr_brep(kr)
  +vs = Ty.brep_vs(b)
  +es = Ty.brep_es(b)
  +cs = Ty.brep_ces(b)
  "why " ++ U64.show(K1.kr_why(kr)) ++ " nv " ++ Nat.show(List.length(&2, Ty.Vertex, vs)) ++ " ne " ++ Nat.show(List.length(&2, Ty.Edge, es)) ++ " nc " ++ Nat.show(List.length(&2, Ty.Coedge, cs)) ++ "
" ++ es_s(es, 0n, vs, cs) ++ fas_s(Ty.brep_fas(b), 0n, Ty.brep_lps(b), cs, bad_es(es, 0n, cs))

def placed(+cs: List<&2, M.CE>, +id: U64) -> Ty.Brep:
  +b = M.nr_body(M.ce_r(M.ce_find(cs, id)))
  +pl = M.bd_pl(b)
  B8.xf_brep(M.pl_m(pl), M.pl_tx(pl), M.pl_ty(pl), M.pl_tz(pl), M.bd_brep(b))

def go(+args: List<&2, String>, +src: String) -> IO(Unit):
  +p = S.part_of(S.ps_xs(S.parse(src)))
  +ia = S.u64_of(S.Sx_a{S.arg_at(args, 2n)})
  +ib = S.u64_of(S.Sx_a{S.arg_at(args, 3n)})
  +op = S.u64_of(S.Sx_a{S.arg_at(args, 4n)})
  +cs = M.ev_for(p, [ia, ib], [])
  IO.print(dbg(GB.gbrun(op, placed(cs, ia), placed(cs, ib))))

def run(+args: List<&2, String>) -> IO(Unit):
  do IO<Unit>:
    src : String <- read_file(S.arg_at(args, 1n))
    go(args, src)

def main() -> IO(Unit):
  do IO<Unit>:
    args : List<String> <- IO.args()
    run(S.args_l(args))
