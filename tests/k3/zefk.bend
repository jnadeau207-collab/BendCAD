import Base
import ../../src/c06/model.bend as M
import ../../src/c06/sx.bend as S
import ../../src/c06/iv.bend as I
import ../../src/k1/gb.bend as GB
import ../../src/c07/ivx.bend as X
import ../../src/c03/types.bend as G
import ../../src/c07/sol.bend as SO
import ../../src/c04/types.bend as Ty
import ../../src/k1/asm.bend as K1
import ../../src/c08/bool.bend as B8
import ../../src/base/par.bend as B
import ../../src/c07/emb.bend as EM
import ../../src/c07/mem.bend as Mm
import ../../src/c07/xs.bend as XS
import ../../src/c07/im.bend as IM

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

def b_s(+b: Bool) -> String:
  Bool.pick(String, b, "1", "0")

def iv_s(+x: I.I) -> String:
  "[" ++ F64.show(I.i_lo(x)) ++ "," ++ F64.show(I.i_hi(x)) ++ "]"

def bx_s(+bx: List<&2, I.I>) -> String:
  iv_s(X.vn(bx, 0n)) ++ "x" ++ iv_s(X.vn(bx, 1n)) ++ "x" ++ iv_s(X.vn(bx, 2n))

def gk(g: G.GVal) -> String:
  match g:
    case G.GV_ln{w}: "line"
    case G.GV_pl{w}: "plane"
    case G.GV_cc{w}: "circle"
    case G.GV_bz{w}: "bez3"
    case G.GV_rq{w}: "rquad"
    case G.GV_bp{w}: "bezpatch"
    case G.GV_sp{w}: "sphere"
    case G.GV_cy{w}: "cyl"
    case G.GV_co{w}: "cone"
    case G.GV_to{w}: "torus"
    case G.GV_nb{w}: "nurb"
    case G.GV_ts{w}: "tseg"
    case G.GV_tb{w}: "tbez"
    case _: "other"

def mk(m: IM.Im) -> String:
  match m:
    case IM.M_pl{o, n}: "M_pl"
    case IM.M_sp{c, r}: "M_sp"
    case IM.M_cy{o, a, r}: "M_cy"
    case IM.M_co{o, a, k}: "M_co"
    case IM.M_to{o, a, bigr, r}: "M_to"
    case IM.M_no{}: "M_no"

def hit_s(h: XS.Hit, +fd: SO.Fd) -> String:
  match h:
    case XS.H_pt{+s, t, +p, +k}: "   pt s=" ++ iv_s(s) ++ " fin=" ++ b_s(X.vfin(p)) ++ " p=" ++ bx_s(p) ++ " cls=" ++ U64.show(k) ++ " member=" ++ U64.show(Mm.member(SO.fd_fc(fd), p, SO.fd_im(fd))) ++ "
"
    case XS.H_un{+s, t, +p}: "   un s=" ++ iv_s(s) ++ " fin=" ++ b_s(X.vfin(p)) ++ " p=" ++ bx_s(p) ++ "
"
    case XS.H_ov{+s, t}: "   ov s=" ++ iv_s(s) ++ "
"
    case XS.H_no{+w}: "   no " ++ w ++ "
"

def hits_s(hs: List<&2, XS.Hit>, +fd: SO.Fd) -> String:
  match hs:
    case []: ""
    case +h <> +t: hit_s(h, fd) ++ hits_s(t, fd)

def placed(+cs: List<&2, M.CE>, +id: U64) -> Ty.Brep:
  +b = M.nr_body(M.ce_r(M.ce_find(cs, id)))
  +pl = M.bd_pl(b)
  B8.xf_brep(M.pl_m(pl), M.pl_tx(pl), M.pl_ty(pl), M.pl_tz(pl), M.bd_brep(b))

def eg_parts(+x: EM.Eg, +fd: SO.Fd) -> String:
  EM.Eg{+g, +d, +a0, +a1, +pa0, +pa1, c, bx, u, so} = x
  " curve=" ++ gk(SO.g1(g)) ++ " dom=[" ++ F64.show(XS.dlo(d)) ++ "," ++ F64.show(XS.dhi(d)) ++ "] v" ++ Nat.show(a0) ++ "=" ++ bx_s(pa0) ++ " v" ++ Nat.show(a1) ++ "=" ++ bx_s(pa1) ++ "
" ++
    hits_s(SO.hits_any(SO.g1(g), d, SO.fd_g(fd), SO.fd_im(fd)), fd)

def fe_s(es: List<&2, Nat>, +te: B.Tb<&2, EM.Eg>) -> String:
  match es:
    case []: ""
    case +i <> +t:
      +e = B.tb_get(EM.Eg, te, U32.from_nat(i))
      "    e" ++ Nat.show(i) ++ " " ++ gk(EM.eg_g(e)) ++ " v" ++ Nat.show(EM.eg_a(e)) ++ "=" ++ bx_s(EM.eg_pa(e)) ++ " v" ++ Nat.show(EM.eg_b(e)) ++ "=" ++ bx_s(EM.eg_pb(e)) ++ "
" ++ fe_s(t, te)

def pair_s(+cx: EM.Cx, +ia: Nat, +jb: Nat) -> String:
  EM.Cx{+te, +tf, tef, tol, ns, sfs, sbx} = cx
  +x = B.tb_get(EM.Eg, te, U32.from_nat(ia))
  +f = B.tb_get(EM.Fg, tf, U32.from_nat(jb))
  +fd = EM.fg_fd(f)
  " surf=" ++ gk(SO.fd_g(fd)) ++ " im=" ++ mk(SO.fd_im(fd)) ++ " so e/f=" ++ Nat.show(EM.eg_so(x)) ++ "/" ++ Nat.show(EM.fg_so(f)) ++ " face-has-a=" ++ b_s(EM.has(EM.fg_vs(f), EM.eg_a(x))) ++ " face-has-b=" ++ b_s(EM.has(EM.fg_vs(f), EM.eg_b(x))) ++ eg_parts(x, fd) ++ "   face edges:
" ++ fe_s(EM.fg_es(f), te)

def fis_s(fs: List<&2, SO.Fi>, +cx: EM.Cx, +n: Nat) -> String:
  match fs:
    case []: ""
    case +f <> +t:
      SO.Fi{+c, +a, +b} = f
      +dbg = Bool.and(Nat.is_lt(n, 6n), String.eq(c, "edge-face-uncertain"))
      "fi " ++ c ++ " " ++ Nat.show(a) ++ " " ++ Nat.show(b) ++ Bool.pick(String, dbg, pair_s(cx, a, b), "
") ++ fis_s(t, cx, Bool.pick(Nat, dbg, Nat.add(n, 1n), n))

def run(+src: String, +op: String, +nb: U64) -> String:
  +cs = M.ev_part(S.part_of(S.ps_xs(S.parse(src))), [])
  +ba = placed(cs, 1u64)
  +bb = placed(cs, nb)
  +tg = Bool.pick(U64, String.eq(op, "i"), B8.tag_inter(), Bool.pick(U64, String.eq(op, "d"), B8.tag_diff(), B8.tag_union()))
  +kr = GB.gbrun(tg, ba, bb)
  +bc = B8.restamp(K1.kr_brep(kr))
  +fds = SO.fds_of(bc)
  +xx = Ty.ix_of(bc)
  +egs = EM.egs_go(Ty.brep_es(bc), Ty.ix_tv(xx))
  +fgs = EM.shs_fg(Ty.brep_shs(bc), xx, fds, Ty.shmap_of(bc), 0n)
  +cx = EM.mk_cx(egs, fgs, EM.tol_of(SO.bbox(fds, [])), List.length(&2, Ty.Solid, Ty.brep_sos(bc)))
  "k1 ok=" ++ b_s(K1.kr_ok(kr)) ++ " why=" ++ U64.show(K1.kr_why(kr)) ++ " tol=" ++ F64.show(EM.tol_of(SO.bbox(fds, []))) ++ "
" ++ fis_s(EM.emb_fi(bc, fds), cx, 0n)

law go2:
  for a: String
  for o: String
  for n: String
  IO(String)

def go2(a, o, n):
  do IO<String>:
    src : String <- read_file(a)
    return run(src, o, S.u64_of(S.Sx_a{n}))

def go(+xs: List<&2, String>) -> IO(String):
  go2(S.arg_at(xs, 1n), S.arg_at(xs, 2n), S.arg_at(xs, 3n))

def main() -> IO(Unit):
  do IO<Unit>:
    args : List<String> <- IO.args()
    r : String <- go(S.args_l(args))
    IO.print(r)
