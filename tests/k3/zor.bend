import Base
import ../../src/c06/model.bend as M
import ../../src/c06/sx.bend as S
import ../../src/c06/iv.bend as I
import ../../src/k1/gb.bend as GB
import ../../src/c07/ivx.bend as X
import ../../src/c03/types.bend as G
import ../../src/c01/types.bend as V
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

def hs_dbg(hs: List<&2, XS.Hit>, +fc: Mm.Fc, +im: IM.Im, +fi: Nat) -> String:
  match hs:
    case []: ""
    case +h <> +t:
      match h:
        case XS.H_pt{+sp, tt, +pb, c}: "      f" ++ Nat.show(fi) ++ " pt t=" ++ iv_s(sp) ++ " p=" ++ bx_s(pb) ++ " mem=" ++ U64.show(Mm.member(fc, pb, im)) ++ "
" ++ hs_dbg(t, fc, im, fi)
        case XS.H_un{+sp, tt, +pb}: "      f" ++ Nat.show(fi) ++ " un t=" ++ iv_s(sp) ++ " mem=" ++ U64.show(Mm.member(fc, pb, im)) ++ "
" ++ hs_dbg(t, fc, im, fi)
        case _: "      f" ++ Nat.show(fi) ++ " other
" ++ hs_dbg(t, fc, im, fi)

def rf_dbg(fs: List<&2, SO.Fd>, +p: V.Point, +d: V.Dir, +tmax: F64, +sb: List<&2, I.I>, +i: Nat) -> String:
  match fs:
    case []: ""
    case +f <> +t:
      +k = SO.face_code(f, sb, p, d, tmax)
      +fc = SO.fd_fc(f)
      Bool.pick(String, U64.is_eq(k, 1u64), hs_dbg(SO.hits_any(G.GV_ln{G.Ln{p, d}}, G.Dom{0.0f64, tmax}, SO.fd_g(f), Mm.fc_s(fc)), fc, Mm.fc_s(fc), i), "") ++ rf_dbg(t, p, d, tmax, sb, Nat.add(i, 1n))

def or_dbg(ds: List<&2, V.Dir>, +fs: List<&2, SO.Fd>, +bb: List<&2, I.I>, +ip: SO.Ip) -> String:
  match ds:
    case []: ""
    case +g <> +t:
      SO.Ip{+i, +q, +nv} = ip
      +d = SO.dr_of(SO.off_dir(nv, g))
      +ok = X.ipos(X.vdot(IM.d3(d), nv))
      +r = SO.or_shot(ok, fs, bb, SO.pt_of(q), d, i)
      +tmax = SO.reach(bb, SO.pt_of(q), d)
      "    dir ok=" ++ b_s(ok) ++ " st=" ++ U64.show(SO.rc_st(r)) ++ " n=" ++ Nat.show(SO.rc_n(r)) ++ " d=(" ++ F64.show(V.dr_x(d)) ++ "," ++ F64.show(V.dr_y(d)) ++ "," ++ F64.show(V.dr_z(d)) ++ ")
" ++ rf_dbg(fs, SO.pt_of(q), d, tmax, SO.seg_box(SO.pt_of(q), d, tmax), 0n) ++ or_dbg(t, fs, bb, ip)

def ip_dbg(m: Maybe<&2, SO.Ip>, +fs: List<&2, SO.Fd>, +bb: List<&2, I.I>) -> String:
  match m:
    case None{}: "  no interior point
"
    case Some{+ip}:
      SO.Ip{+i, +q, +nv} = ip
      "  face " ++ Nat.show(i) ++ " q=" ++ bx_s(q) ++ " nv=" ++ bx_s(nv) ++ "
" ++ or_dbg(SO.dirs(), fs, bb, ip)

def tq() -> List<&2, I.I>:
  [I.ipt(10.26772974319668f64), I.ipt(0.4764716542088988f64), I.ipt(F64.neg(5.011639376835271f64))]

def tq2() -> List<&2, I.I>:
  [I.ipt(0.0f64), I.ipt(6.476433855292466f64), I.ipt(F64.neg(9.424735172834179f64))]

def fds_s(fs: List<&2, SO.Fd>, +i: Nat) -> String:
  match fs:
    case []: ""
    case +f <> +t:
      "  f" ++ Nat.show(i) ++ " sh=" ++ Nat.show(SO.fd_sh(f)) ++ " " ++ gk(SO.fd_g(f)) ++ " same=" ++ b_s(Mm.fc_same(SO.fd_fc(f))) ++ " nes=" ++ Nat.show(List.length(&2, Mm.Er, Mm.fc_es(SO.fd_fc(f)))) ++ " memq=" ++ U64.show(Mm.member(SO.fd_fc(f), tq(), SO.fd_im(f))) ++ " memq2=" ++ U64.show(Mm.member(SO.fd_fc(f), tq2(), SO.fd_im(f))) ++ " bx=" ++ bx_s(SO.fd_bx(f)) ++ "
" ++ fds_s(t, Nat.add(i, 1n))

def placed(+cs: List<&2, M.CE>, +id: U64) -> Ty.Brep:
  +b = M.nr_body(M.ce_r(M.ce_find(cs, id)))
  +pl = M.bd_pl(b)
  B8.xf_brep(M.pl_m(pl), M.pl_tx(pl), M.pl_ty(pl), M.pl_tz(pl), M.bd_brep(b))

def run(+src: String, +op: String, +nb: U64) -> String:
  +cs = M.ev_part(S.part_of(S.ps_xs(S.parse(src))), [])
  +ba = placed(cs, 1u64)
  +bb = placed(cs, nb)
  +tg = Bool.pick(U64, String.eq(op, "i"), B8.tag_inter(), Bool.pick(U64, String.eq(op, "d"), B8.tag_diff(), B8.tag_union()))
  +kr = GB.gbrun(tg, ba, bb)
  +bc = B8.restamp(B8.k1_el(K1.kr_brep(kr)))
  +fds = SO.fds_of(bc)
  +bb2 = SO.bbox(fds, [])
  "k1 " ++ U64.show(K1.kr_why(kr)) ++ " shells " ++ Nat.show(List.length(&2, Ty.Shell, Ty.brep_shs(bc))) ++ " faces " ++ Nat.show(List.length(&2, SO.Fd, fds)) ++ "
" ++ fds_s(fds, 0n) ++ ip_dbg(SO.ip_find(fds, None{}, 0n, 0n), fds, bb2)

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
