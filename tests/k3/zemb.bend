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

def fi_s(fs: List<&2, SO.Fi>) -> String:
  match fs:
    case []: ""
    case +f <> +t:
      SO.Fi{+c, +a, +b} = f
      " " ++ c ++ ":" ++ Nat.show(a) ++ "/" ++ Nat.show(b) ++ fi_s(t)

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

def eg_s(+cx: EM.Cx, +i: Nat) -> String:
  EM.Cx{+te, tf, tef, tol, ns, sfs, sbx} = cx
  +e = B.tb_get(EM.Eg, te, U32.from_nat(i))
  "
    e" ++ Nat.show(i) ++ " " ++ gk(EM.eg_g(e)) ++ " dom=[" ++ F64.show(XS.dlo(EM.eg_d(e))) ++ "," ++ F64.show(XS.dhi(EM.eg_d(e))) ++ "] v" ++ Nat.show(EM.eg_a(e)) ++ "=" ++ bx_s(EM.eg_pa(e)) ++ " v" ++ Nat.show(EM.eg_b(e)) ++ "=" ++ bx_s(EM.eg_pb(e))

def det_s(+k: U64, +n: Nat, +cx: EM.Cx, +a: Nat, +b: Nat) -> String:
  Bool.pick(String, Bool.and(U64.is_eq(k, 0u64), Nat.is_lt(0n, n)), eg_s(cx, a) ++ eg_s(cx, b), "")

def pr_s(+p: EM.Pr, +r: EM.Fs, +cx: EM.Cx) -> String:
  EM.Pr{+k, +a, +b} = p
  EM.Fs{+xs} = r
  U64.show(k) ++ " " ++ Nat.show(a) ++ " " ++ Nat.show(b) ++ fi_s(xs) ++ det_s(k, List.length(&2, SO.Fi, xs), cx, a, b)

def pr_k(+p: EM.Pr) -> String:
  EM.Pr{+k, +a, +b} = p
  U64.show(k) ++ " " ++ Nat.show(a) ++ " " ++ Nat.show(b)

def loop(ps: List<&2, EM.Pr>, +cx: EM.Cx) -> IO(Unit):
  match ps:
    case []: IO.print("done")
    case +p <> +t:
      do IO<Unit>:
        y : Unit <- IO.print("> " ++ pr_k(p))
        x : Unit <- IO.print(pr_s(p, EM.chk(cx, p), cx))
        loop(t, cx)

def placed(+cs: List<&2, M.CE>, +id: U64) -> Ty.Brep:
  +b = M.nr_body(M.ce_r(M.ce_find(cs, id)))
  +pl = M.bd_pl(b)
  B8.xf_brep(M.pl_m(pl), M.pl_tx(pl), M.pl_ty(pl), M.pl_tz(pl), M.bd_brep(b))

def run2(+src: String, +op: String, +nb: U64) -> IO(Unit):
  +cs = M.ev_part(S.part_of(S.ps_xs(S.parse(src))), [])
  +ba = placed(cs, 1u64)
  +bb = placed(cs, nb)
  +tg = Bool.pick(U64, String.eq(op, "i"), B8.tag_inter(), Bool.pick(U64, String.eq(op, "d"), B8.tag_diff(), B8.tag_union()))
  +kr = GB.gbrun(tg, ba, bb)
  +bc = B8.restamp(B8.k1_el(K1.kr_brep(kr)))
  +fds = SO.fds_of(bc)
  +xx = Ty.ix_of(bc)
  +egs = EM.egs_go(Ty.brep_es(bc), Ty.ix_tv(xx))
  +fgs = EM.shs_fg(Ty.brep_shs(bc), xx, fds, Ty.shmap_of(bc), 0n)
  +cx = EM.mk_cx(egs, fgs, EM.tol_of(SO.bbox(fds, [])), List.length(&2, Ty.Solid, Ty.brep_sos(bc)))
  +fka = SO.pool_kf(SO.kfs_of(ba, SO.fds_of(ba)))
  +fkb = SO.pool_kf(SO.kfs_of(bb, SO.fds_of(bb)))
  +tg = SO.tags_or(SO.rtags_of(bc, SO.vpool(ba, fka), SO.vpool(bb, fkb)), SO.ltags(bc, ba, bb))
  +et = SO.etags_of(bc, SO.epool(ba, fka), SO.epool(bb, fkb))
  +prs = EM.keep_new(EM.sweep(EM.its_of(egs, fgs)), B.tb_of(U64, tg, 0u64), B.tb_of(U64, et, 0u64), EM.em_of(egs, fgs, B.tb_of(U64, tg, 0u64)))
  do IO<Unit>:
    x : Unit <- IO.print("k1 " ++ U64.show(K1.kr_why(kr)) ++ " pairs " ++ Nat.show(List.length(&2, EM.Pr, prs)))
    loop(prs, cx)

law go2:
  for a: String
  for o: String
  for n: String
  IO(Unit)

def go2(a, o, n):
  do IO<Unit>:
    src : String <- read_file(a)
    run2(src, o, S.u64_of(S.Sx_a{n}))

def go(+xs: List<&2, String>) -> IO(Unit):
  go2(S.arg_at(xs, 1n), S.arg_at(xs, 2n), S.arg_at(xs, 3n))

def main() -> IO(Unit):
  do IO<Unit>:
    args : List<String> <- IO.args()
    go(S.args_l(args))
