import Base
import ../../src/c06/sx.bend as S
import ../../src/c06/model.bend as M
import ../../src/c08/bool.bend as B8
import ../../src/k1/gb.bend as GB
import ../../src/k1/asm.bend as K1
import ../../src/c04/types.bend as Ty
import ../../src/base/par.bend as B
import ../../src/c07/sol.bend as SO
import ../../src/c07/emb.bend as EM
import ../../src/k1/fb.bend as FB
import ../../src/k1/px.bend as PX
import ../../src/k1/co.bend as CO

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

def placed(+cs: List<&2, M.CE>, +id: U64) -> Ty.Brep:
  +b = M.nr_body(M.ce_r(M.ce_find(cs, id)))
  +pl = M.bd_pl(b)
  B8.xf_brep(M.pl_m(pl), M.pl_tx(pl), M.pl_ty(pl), M.pl_tz(pl), M.bd_brep(b))

def nf(+b: Ty.Brep) -> String:
  Nat.show(List.length(&2, Ty.Face, Ty.brep_fas(b)))

def ok_s(+cs: List<&2, M.CE>, +id: U64) -> String:
  +r = M.ce_r(M.ce_find(cs, id))
  Bool.pick(String, M.nr_ok(r), "ok faces " ++ nf(M.bd_brep(M.nr_body(r))), "err")

def fd_n(+fs: List<&2, SO.Fd>) -> String:
  Nat.show(List.length(&2, SO.Fd, fs))

def ms(+a: Nat, +b: Nat) -> String:
  Nat.show(Nat.sub(b, a)) ++ " ms"

def kr_s(+kr: K1.KR) -> String:
  "k1 ok " ++ Bool.pick(String, K1.kr_ok(kr), "1", "0") ++ " why " ++ U64.show(K1.kr_why(kr))

def out_s(+o: B8.Out) -> String:
  Bool.pick(String, B8.Out_ok(o), "ok solids " ++ Nat.show(B8.Out_sh(o)), "fail")

def body_of(+cs: List<&2, M.CE>, +id: U64) -> M.Body:
  M.nr_body(M.ce_r(M.ce_find(cs, id)))

type P is Data:
  P{ ia: B8.In, ib: B8.In, ba: Ty.Brep, bb: Ty.Brep, fda: List<&2, SO.Fd>, fdb: List<&2, SO.Fd>, bc: Ty.Brep, pool: B.Tb<&2, SO.KF>, fdc: List<&2, SO.Fd> }

def p_bc(+x: P) -> Ty.Brep:
  P{ia, ib, ba, bb, fda, fdb, +bc, pool, fdc} = x
  bc

def p_fdc(+x: P) -> List<&2, SO.Fd>:
  P{ia, ib, ba, bb, fda, fdb, bc, pool, +fdc} = x
  fdc

def p_rt(+x: P) -> List<&2, U64>:
  P{+ia, +ib, +ba, +bb, fda, fdb, +bc, pool, fdc} = x
  SO.rtags_of(bc, SO.vpool(ba, B8.in_fk(ia)), SO.vpool(bb, B8.in_fk(ib)))

def p_tg(+x: P) -> List<&2, U64>:
  P{ia, ib, +ba, +bb, fda, fdb, +bc, pool, fdc} = x
  SO.tags_or(p_rt(x), SO.ltags(bc, ba, bb))

def p_et(+x: P) -> List<&2, U64>:
  P{+ia, +ib, +ba, +bb, fda, fdb, +bc, pool, fdc} = x
  SO.etags_of(bc, SO.epool(ba, B8.in_fk(ia)), SO.epool(bb, B8.in_fk(ib)))

def p_sk(+x: P) -> List<&2, Bool>:
  P{ia, ib, +ba, bb, fda, fdb, +bc, pool, +fdc} = x
  SO.sk_of(bc, fdc, p_rt(x), B8.nsolids(ba))

def p_cls(+x: P) -> B8.Out:
  P{+ia, +ib, +ba, +bb, +fda, +fdb, +bc, +pool, fdc} = x
  B8.run_classify(B8.tag_union(), ia, ib, ba, bb, bc, 1u64, 2u64, 3u64, 0n, fda, fdb, pool)

def u_n(+xs: List<&2, U64>) -> String:
  Nat.show(List.length(&2, U64, xs))

def st_cls(+x: P, +t: Nat) -> IO(Unit):
  do IO<Unit>:
    a : Unit <- IO.print("cls " ++ out_s(p_cls(x)))
    t2 : Nat <- IO.now()
    IO.print("  run_classify " ++ ms(t, t2))

def st_emb(+x: P, +t: Nat) -> IO(Unit):
  do IO<Unit>:
    a : Unit <- IO.print("emb fi " ++ Nat.show(List.length(&2, SO.Fi, EM.emb_fi_t(p_bc(x), p_fdc(x), p_tg(x), p_et(x)))))
    t2 : Nat <- IO.now()
    b : Unit <- IO.print("  emb_fi_t " ++ ms(t, t2))
    t3 : Nat <- IO.now()
    st_cls(x, t3)

def st_sol(+x: P, +t: Nat) -> IO(Unit):
  do IO<Unit>:
    a : Unit <- IO.print("sol fi " ++ Nat.show(List.length(&2, SO.Fi, SO.solid_fi_s(p_bc(x), p_fdc(x), p_sk(x)))))
    t2 : Nat <- IO.now()
    b : Unit <- IO.print("  solid_fi_s+tags " ++ ms(t, t2))
    t3 : Nat <- IO.now()
    st_emb(x, t3)

def st_tags(+x: P, +t: Nat) -> IO(Unit):
  do IO<Unit>:
    a : Unit <- IO.print("tags " ++ u_n(p_tg(x)) ++ " " ++ u_n(p_et(x)))
    t2 : Nat <- IO.now()
    b : Unit <- IO.print("  tags " ++ ms(t, t2))
    t3 : Nat <- IO.now()
    st_sol(x, t3)

def st_coin(+x: P, +t: Nat) -> IO(Unit):
  do IO<Unit>:
    a : Unit <- IO.print("coin nc " ++ Nat.show(B8.CR_nc(B8.coin_contact(p_bc(x)))))
    t2 : Nat <- IO.now()
    b : Unit <- IO.print("  coin_contact " ++ ms(t, t2))
    t3 : Nat <- IO.now()
    st_tags(x, t3)

def st_10(+x: P, +t: Nat) -> IO(Unit):
  do IO<Unit>:
    a : Unit <- IO.print("stage10 " ++ U64.show(B8.stage10_of(p_bc(x), B8.fuel_of(p_bc(x)))))
    t2 : Nat <- IO.now()
    b : Unit <- IO.print("  stage10_of " ++ ms(t, t2))
    t3 : Nat <- IO.now()
    st_coin(x, t3)

def st_app(+x: P, +t: Nat) -> IO(Unit):
  do IO<Unit>:
    a : Unit <- IO.print("append fds " ++ Nat.show(List.length(&2, SO.Fd, p_fdc(x))))
    t2 : Nat <- IO.now()
    b : Unit <- IO.print("  append+fds_re " ++ ms(t, t2))
    t3 : Nat <- IO.now()
    st_10(x, t3)

def p_mk(+ia: B8.In, +ib: B8.In, +ba: Ty.Brep, +bb: Ty.Brep, +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>) -> P:
  +bc = B8.brep_append(ba, bb)
  +pool = SO.pool_kf(List.append(&2, SO.KF, SO.kfs_of(ba, fda), SO.kfs_of(bb, fdb)))
  P{ia, ib, ba, bb, fda, fdb, bc, pool, SO.fds_re(bc, pool)}

def s_ko(+ia: B8.In, +ib: B8.In, +ba: Ty.Brep, +bb: Ty.Brep, +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>, +kr: K1.KR, +t: Nat) -> IO(Unit):
  do IO<Unit>:
    x : Unit <- IO.print("k1_out " ++ out_s(B8.k1_out_f(kr, B8.tag_union(), ia, ib, ba, bb, 1u64, fda, fdb)))
    t2 : Nat <- IO.now()
    y : Unit <- IO.print("  k1_out_f " ++ ms(t, t2))
    t3 : Nat <- IO.now()
    st_app(p_mk(ia, ib, ba, bb, fda, fdb), t3)

def s_k1b(+ia: B8.In, +ib: B8.In, +ba: Ty.Brep, +bb: Ty.Brep, +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>, +kr: K1.KR, +t: Nat) -> IO(Unit):
  do IO<Unit>:
    x : Unit <- IO.print(kr_s(kr))
    t2 : Nat <- IO.now()
    y : Unit <- IO.print("  gbrun " ++ ms(t, t2))
    t3 : Nat <- IO.now()
    s_ko(ia, ib, ba, bb, fda, fdb, kr, t3)

def k_ch(+ka: FB.KB, +kb: FB.KB, +g: PX.GV, +hs: List<&2, PX.HX>, +t: Nat) -> IO(Unit):
  do IO<Unit>:
    a : Unit <- IO.print("  chains " ++ Nat.show(List.length(&2, PX.CH, PX.cr_chs(PX.all_chains(hs, ka, kb, g)))))
    t2 : Nat <- IO.now()
    IO.print("  k1.all_chains " ++ ms(t, t2))

def k_cx(+ka: FB.KB, +kb: FB.KB, +hs: PX.HS, +cps: List<&2, CO.CP>, +t: Nat) -> IO(Unit):
  +cx = CO.crossings(cps, ka, kb, PX.hs_g(hs))
  +tj = CO.tjunctions(cps, ka, kb, CO.cx_g(cx))
  do IO<Unit>:
    a : Unit <- IO.print("  cx " ++ Nat.show(List.length(&2, PX.HX, CO.cx_hs(cx))) ++ " tj " ++ Nat.show(List.length(&2, PX.HX, CO.cx_hs(tj))))
    t2 : Nat <- IO.now()
    b : Unit <- IO.print("  k1.crossings " ++ ms(t, t2))
    t3 : Nat <- IO.now()
    k_ch(ka, kb, CO.cx_g(tj), List.append(&2, PX.HX, PX.hs_hs(hs), List.append(&2, PX.HX, CO.cx_hs(cx), CO.cx_hs(tj))), t3)

def k_cp2(+ka: FB.KB, +kb: FB.KB, +hs: PX.HS, +cps: List<&2, CO.CP>, +t: Nat) -> IO(Unit):
  do IO<Unit>:
    a : Unit <- IO.print("  cps " ++ Nat.show(List.length(&2, CO.CP, cps)))
    t2 : Nat <- IO.now()
    b : Unit <- IO.print("  k1.coin_pairs " ++ ms(t, t2))
    t3 : Nat <- IO.now()
    k_cx(ka, kb, hs, cps, t3)

def k_cp(+ka: FB.KB, +kb: FB.KB, +hs: PX.HS, +t: Nat) -> IO(Unit):
  k_cp2(ka, kb, hs, CO.coin_pairs(ka, kb), t)

def k_hs(+ka: FB.KB, +kb: FB.KB, +hs: PX.HS, +t: Nat) -> IO(Unit):
  do IO<Unit>:
    a : Unit <- IO.print("  hits " ++ Nat.show(List.length(&2, PX.HX, PX.hs_hs(hs))))
    t2 : Nat <- IO.now()
    b : Unit <- IO.print("  k1.all_hits " ++ ms(t, t2))
    t3 : Nat <- IO.now()
    k_cp(ka, kb, hs, t3)

def k_vs(+ka: FB.KB, +kb: FB.KB, +ra: Ty.Brep, +rb: Ty.Brep, +t: Nat) -> IO(Unit):
  +va = PX.add_vs(Ty.brep_vs(ra), PX.gv_empty(), [])
  +vb = PX.add_vs(Ty.brep_vs(rb), PX.vm_g(va), [])
  do IO<Unit>:
    a : Unit <- IO.print("  kb faces " ++ Nat.show(FB.nfaces(ka)) ++ " " ++ Nat.show(FB.nfaces(kb)))
    t2 : Nat <- IO.now()
    b : Unit <- IO.print("  k1.kb_of+poly " ++ ms(t, t2))
    t3 : Nat <- IO.now()
    k_hs(ka, kb, PX.all_hits(ka, kb, PX.vm_g(vb)), t3)

def s_k1(+ia: B8.In, +ib: B8.In, +ba: Ty.Brep, +bb: Ty.Brep, +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>, +t: Nat) -> IO(Unit):
  do IO<Unit>:
    a : Unit <- k_vs(FB.kb_poly(FB.kb_of(ba)), FB.kb_poly(FB.kb_of(bb)), ba, bb, t)
    t2 : Nat <- IO.now()
    s_k1b(ia, ib, ba, bb, fda, fdb, GB.gbrun_f(True{}, B8.tag_union(), ba, bb, fda, fdb), t2)

def s_fds2(+ia: B8.In, +ib: B8.In, +ba: Ty.Brep, +bb: Ty.Brep, +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>, +t: Nat) -> IO(Unit):
  do IO<Unit>:
    x : Unit <- IO.print("fds " ++ fd_n(fda) ++ " " ++ fd_n(fdb))
    t2 : Nat <- IO.now()
    y : Unit <- IO.print("  fds_re " ++ ms(t, t2))
    t3 : Nat <- IO.now()
    s_k1(ia, ib, ba, bb, fda, fdb, t3)

def s_fds(+ia: B8.In, +ib: B8.In, +t: Nat) -> IO(Unit):
  s_fds2(ia, ib, B8.bake_of(ia), B8.bake_of(ib), SO.fds_re(B8.bake_of(ia), B8.in_fk(ia)), SO.fds_re(B8.bake_of(ib), B8.in_fk(ib)), t)

def g2(+cs: List<&2, M.CE>, +a: U64, +b: U64, +t0: Nat) -> IO(Unit):
  do IO<Unit>:
    x : Unit <- IO.print("operands " ++ ok_s(cs, a) ++ " / " ++ ok_s(cs, b))
    t1 : Nat <- IO.now()
    y : Unit <- IO.print("  operands " ++ ms(t0, t1))
    t2 : Nat <- IO.now()
    s_fds(M.bool_in(body_of(cs, a)), M.bool_in(body_of(cs, b)), t2)

def go(+src: String, +a: U64, +b: U64) -> IO(Unit):
  +p = S.part_of(S.ps_xs(S.parse(src)))
  do IO<Unit>:
    t0 : Nat <- IO.now()
    g2(M.ev_for(p, [a, b], []), a, b, t0)

def run(+args: List<&2, String>) -> IO(Unit):
  do IO<Unit>:
    src : String <- read_file(S.arg_at(args, 1n))
    go(src, S.u64_of(S.Sx_a{S.arg_at(args, 2n)}), S.u64_of(S.Sx_a{S.arg_at(args, 3n)}))

def main() -> IO(Unit):
  do IO<Unit>:
    args : List<String> <- IO.args()
    run(S.args_l(args))
