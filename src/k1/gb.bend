import Base
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c04/types.bend as Ty
import ../c07/sol.bend as SO
import ../c07/isect.bend as Y
import ../c06/iv.bend as I
import ./sf.bend as S
import ../c03/bpi.bend as BI
import ./ef.bend as EF
import ./fb.bend as FB
import ./px.bend as PX
import ./gw.bend as W
import ./ls.bend as L
import ./co.bend as CO
import ./asm.bend as K1
import ./vi.bend as VI
import ../base/par.bend as B
import ../c07/hx.bend as HX








type RY is Data:
  RY{ n: Nat, st: U64 }








type BK is Data:
  BK{ t: F64, v: Nat }








type FR is Data:
  FR{ rgs: List<&2, W.RG>, pcs: List<&2, W.PC>, keep: List<&2, Bool>, ok: Bool, why: U64 }








type KC is Data:
  KC{ ks: List<&2, Bool>, ok: Bool, why: U64 }








type EM is Data:
  EM{ st: K1.AS, ok: Bool, why: U64 }








type EM2 is Data:
  EM2{ m: EM, cs: List<&2, Nat> }








type GR is Data:
  GR{ ok: Bool, why: U64, brep: Ty.Brep, st: K1.AS }








type IP is Data:
  IP{ i: Nat, p: W.PC }








type CK is Data:
  CK{ bp: Bool, bx: FB.BB, fbs: List<&2, FB.BB> }

type FC is Data:
  FC{ b: FB.KB, sd: U64, vmap: List<&2, Nat>, hs: List<&2, PX.HX>, chs: List<&2, PX.CH>, fdo: List<&2, SO.Fd>,
    bbo: List<&2, I.I>, op: U64, cps: List<&2, CO.CP>, ob: FB.KB, vmo: List<&2, Nat>, gv: PX.GV, ck: CK }

def key_sub(+sd: U64, +e: Nat, +j: Nat) -> Nat:
  Nat.mul(2n, Nat.add(Nat.mul(Nat.add(Nat.mul(U64.to_nat(sd), 100000n), e), 4096n), j))

def key_ch(+ci: Nat, +j: Nat) -> Nat:
  Nat.add(Nat.mul(2n, Nat.add(Nat.mul(ci, 100000n), j)), 1n)

def bk_t(+b: BK) -> F64:
  BK{t, v} = b
  t

def bk_v(+b: BK) -> Nat:
  BK{t, v} = b
  v

def edge_bks(hs: List<&2, PX.HX>, +sd: U64, +e: Nat) -> List<&2, PX.BP>:
  match hs:
    case []: []
    case +h <> +t:
      +rest = edge_bks(t, sd, e)
      +m = Bool.and(U64.is_eq(PX.hx_side(h), sd), Nat.is_eq(PX.hx_e(h), e))
      Bool.pick(List<&2, PX.BP>, m, PX.BP{PX.hx_t(h), PX.hx_v(h), PX.hx_p(h)} <> rest, rest)

def mk_bp(+t: F64, +v: Nat) -> PX.BP:
  PX.BP{t, v, S.pt(0.0f64, 0.0f64, 0.0f64)}

def sub_kind(+k: Ty.EdgeKind, +a: F64, +b: F64) -> Ty.EdgeKind:
  Ty.EK_curve{EF.ek_curve(k), G.Dom{a, b}}

def mk_er(+key: Nat, +va: Nat, +vb: Nat, +k: Ty.EdgeKind, +fwd: Bool) -> W.ER:
  W.ER{key, va, vb, k, fwd}

def mk_pc(+va: Nat, +vb: Nat, +poly: List<&2, V.Vec2>, +bnd: Bool, +ers: List<&2, W.ER>, +dv: F64) -> W.PC:
  W.PC{va, vb, poly, bnd, ers, dv}

def arc_rebuild(+c0: V.Point, +n: V.Dir, +pa: V.Point, +pb: V.Point, +pm: V.Point) -> List<&2, Ty.EdgeKind>:
  +r = S.dist(pa, c0)
  +u = S.dunit(S.psub(pa, c0))
  +v = S.cross(n, u)
  +cc = {G.Cc{c0, u, v, r} : G.Circle3}
  +ab = S.fatan2(S.dot(S.psub(pb, c0), v), S.dot(S.psub(pb, c0), u))
  +am = S.fatan2(S.dot(S.psub(pm, c0), v), S.dot(S.psub(pm, c0), u))
  +span = F64.add(S.ang_diff(0.0f64, am), S.ang_diff(am, ab))
  Bool.pick(List<&2, Ty.EdgeKind>, F64.is_lt(F64.abs(span), 2.9f64), [PX.rq_arc(cc, pa, pb, 0.0f64, span)], [])

def bz_d(+p0: V.Point, +p1: V.Point, +p2: V.Point, +p3: V.Point, +t: F64) -> V.Dir:
  +s = F64.sub(1.0f64, t)
  S.dscale(3.0f64, S.dadd(S.dadd(S.dscale(F64.mul(s, s), S.psub(p1, p0)), F64.mul(2.0f64, F64.mul(s, t)), S.psub(p2, p1)), F64.mul(t, t), S.psub(p3, p2)))

def bz_rebuild(+w: G.Bez3, +a: F64, +b: F64, +pa: V.Point, +pb: V.Point) -> Ty.EdgeKind:
  G.Bz{+p0, +p1, +p2, +p3} = w
  +h = F64.div(F64.sub(b, a), 3.0f64)
  Ty.EK_curve{G.GV_bz{G.Bz{pa, S.padd(pa, h, bz_d(p0, p1, p2, p3, a)), S.padd(pb, F64.neg(h), bz_d(p0, p1, p2, p3, b)), pb}}, G.Dom{0.0f64, 1.0f64}}

def rq_rebuild(round: Bool, w: G.RQBez, +a: F64, +b: F64, +pa: V.Point, +pb: V.Point, +pm: V.Point) -> List<&2, Ty.EdgeKind>:
  match round:
    case False{}: [EF.cn_sub(w, a, b, pa, pb)]
    case True{}:
      G.Rq{+p0, +p1, +p2, +w0, +w1, +w2} = w
      +m = S.padd(p0, 0.5f64, S.psub(p2, p0))
      +kk = F64.div(F64.mul(w1, w1), F64.sub(1.0f64, F64.mul(w1, w1)))
      +c0 = S.padd(m, kk, S.psub(m, p1))
      arc_rebuild(c0, S.dunit(S.cross(S.psub(p0, c0), S.psub(p1, c0))), pa, pb, pm)

def rebuild_go(+c: G.GVal, +a: F64, +b: F64, +pa: V.Point, +pb: V.Point, +pm: V.Point) -> List<&2, Ty.EdgeKind>:
  match c:
    case G.GV_bz{w}: [bz_rebuild(w, a, b, pa, pb)]
    case G.GV_ln{w}: [PX.ln_kind(pa, pb)]
    case G.GV_cc{w}:
      G.Cc{+c0, +u, +v, +r} = w
      arc_rebuild(c0, S.dunit(S.cross(u, v)), pa, pb, pm)
    case G.GV_rq{+w}: rq_rebuild(EF.rq_round(w), w, a, b, pa, pb, pm)
    case G.GV_sh{w}: [Ty.EK_curve{G.GV_sh{w}, G.Dom{a, b}}]
    case _: []

def k1l(xs: List<&2, Ty.EdgeKind>) -> Ty.EdgeKind:
  match xs:
    case []: Ty.EK_degenerate{}
    case +h <> +t: h

def sub_kind_x(+k: Ty.EdgeKind, +a: F64, +b: F64, +pa: V.Point, +pb: V.Point) -> Ty.EdgeKind:
  +c = EF.ek_curve(k)
  +exact = Bool.and(PX.peq(EF.ev(c, a), pa), PX.peq(EF.ev(c, b), pb))
  +rb = rebuild_go(c, a, b, pa, pb, EF.ev(c, F64.mul(0.5f64, F64.add(a, b))))
  Bool.pick(Ty.EdgeKind, VI.bz_straight(c), PX.ln_kind(pa, pb), Bool.pick(Ty.EdgeKind, exact, sub_kind(k, a, b), k1l(rb)))

def ek1(ks: List<&2, Ty.EdgeKind>) -> Ty.EdgeKind:
  match ks:
    case []: Ty.EK_degenerate{}
    case +h <> +t: h

def sub_pc(+s: S.SF, +ks: List<&2, Ty.EdgeKind>, +er: W.ER, +fw: Bool, +h: PX.BP, +h2: PX.BP) -> W.PC:
  +ta = Bool.pick(F64, fw, PX.bp_s(h), PX.bp_s(h2))
  +tb = Bool.pick(F64, fw, PX.bp_s(h2), PX.bp_s(h))
  +poly = FB.poly_of(s, ek1(ks), ta, tb, FB.uv_raw(s, EF.ev(EF.ek_curve(ek1(ks)), ta)))
  mk_pc(Bool.pick(Nat, fw, PX.bp_v(h), PX.bp_v(h2)), Bool.pick(Nat, fw, PX.bp_v(h2), PX.bp_v(h)), poly, True{}, [er], 0.0f64)

def sub_er(+ks: List<&2, Ty.EdgeKind>, +sd: U64, +e: Nat, +j: Nat, +fw: Bool, +gv: PX.GV, +h: PX.BP, +h2: PX.BP) -> W.ER:
  mk_er(key_sub(sd, e, j), PX.bp_v(h), PX.bp_v(h2),
    sub_kind_x(ek1(ks), PX.bp_s(h), PX.bp_s(h2), PX.gv_pt(gv, PX.bp_v(h)), PX.gv_pt(gv, PX.bp_v(h2))), fw)

def sub_if(last: Bool, +s: S.SF, +ks: List<&2, Ty.EdgeKind>, +sd: U64, +e: Nat, +j: Nat, +fw: Bool, +gv: PX.GV,
    +h: PX.BP, +h2: PX.BP, +rest: List<&2, W.PC>) -> List<&2, W.PC>:
  match last:
    case True{}: []
    case False{}: sub_pc(s, ks, sub_er(ks, sd, e, j, fw, gv, h, h2), fw, h, h2) <> rest

def sub_pcs(bs: List<&2, PX.BP>, +s: S.SF, +ks: List<&2, Ty.EdgeKind>, +sd: U64, +e: Nat, +j: Nat,
    +fw: Bool, +gv: PX.GV) -> List<&2, W.PC>:
  match bs:
    case []: []
    case +h <> +t:
      +h2 = PX.L_bp0(t, h)
      +last = Nat.is_eq(List.length(&2, PX.BP, t), 0n)
      sub_if(last, s, ks, sd, e, j, fw, gv, h, h2, sub_pcs(t, s, ks, sd, e, Nat.add(j, 1n), fw, gv))

def not_ends(xs: List<&2, PX.BP>, +v0: Nat, +v1: Nat) -> List<&2, PX.BP>:
  match xs:
    case []: []
    case +h <> +t:
      +e0 = Nat.is_eq(PX.bp_v(h), v0)
      +e1 = Nat.is_eq(PX.bp_v(h), v1)
      +rest = not_ends(t, v0, v1)
      Bool.pick(List<&2, PX.BP>, Bool.or(e0, e1), rest, h <> rest)

def ce_pcs(+c: FB.CE, +b: FB.KB, +s: S.SF, +sd: U64, +vmap: List<&2, Nat>, +hs: List<&2, PX.HX>,
    +gv: PX.GV) -> List<&2, W.PC>:
  +e = FB.ce_e(c)
  +ed = FB.edge_at(b, e)
  +k = Ty.ed_kind(ed)
  +v0 = L.nth_n(vmap, Ty.hv_idx(Ty.ed_v0(ed)))
  +v1 = L.nth_n(vmap, Ty.hv_idx(Ty.ed_v1(ed)))
  +mid = not_ends(PX.dedup_bp(PX.bp_sort(edge_bks(hs, sd, e))), v0, v1)
  +bs = List.append(&2, PX.BP, mk_bp(EF.ek_lo(k), v0) <> mid, [mk_bp(EF.ek_hi(k), v1)])
  +ps = sub_pcs(bs, s, [k], sd, e, 0n, FB.ce_fw(c), gv)
  Bool.pick(List<&2, W.PC>, FB.ce_fw(c), ps, List.reverse(&2, W.PC, ps))

def loop_pcs(cs: List<&2, FB.CE>, +b: FB.KB, +s: S.SF, +sd: U64, +vmap: List<&2, Nat>,
    +hs: List<&2, PX.HX>, +gv: PX.GV) -> List<&2, W.PC>:
  match cs:
    case []: []
    case +h <> +t: List.append(&2, W.PC, ce_pcs(h, b, s, sd, vmap, hs, gv), loop_pcs(t, b, s, sd, vmap, hs, gv))

def loops_pcs(ls: List<&2, List<&2, FB.CE>>, +b: FB.KB, +s: S.SF, +sd: U64, +vmap: List<&2, Nat>,
    +hs: List<&2, PX.HX>, +gv: PX.GV) -> List<&2, W.PC>:
  match ls:
    case []: []
    case +h <> +t: List.append(&2, W.PC, loop_pcs(h, b, s, sd, vmap, hs, gv), loops_pcs(t, b, s, sd, vmap, hs, gv))

def neg_ers(xs: List<&2, W.ER>) -> List<&2, W.ER>:
  match xs:
    case []: []
    case +h <> +t: mk_er(W.er_key(h), W.er_va(h), W.er_vb(h), W.er_k(h), Bool.not(W.er_fwd(h))) <> neg_ers(t)

def rev_pc(+p: W.PC) -> W.PC:
  mk_pc(W.pc_vb(p), W.pc_va(p), W.rev_v2(W.pc_poly(p)), W.pc_bnd(p), List.reverse(&2, W.ER, neg_ers(W.pc_ers(p))), W.pc_dv(p))

def rev_all(xs: List<&2, W.PC>) -> List<&2, W.PC>:
  match xs:
    case []: []
    case +h <> +t: rev_pc(h) <> rev_all(t)

def pts_uv(ps: List<&2, V.Point>, +s: S.SF, +prev: V.Vec2, +first: Bool) -> List<&2, V.Vec2>:
  match ps:
    case []: []
    case +h <> +t:
      +q0 = FB.uv_raw(s, h)
      +q = Bool.pick(V.Vec2, first, q0, FB.unwrap(s, prev, q0))
      q <> pts_uv(t, s, q, False{})

def seg_ers(ss: List<&2, PX.SEG>, +ci: Nat, +j: Nat) -> List<&2, W.ER>:
  match ss:
    case []: []
    case +h <> +t: mk_er(key_ch(ci, j), PX.seg_va(h), PX.seg_vb(h), PX.seg_k(h), True{}) <> seg_ers(t, ci, Nat.add(j, 1n))

def arc_k(+k: Ty.EdgeKind) -> Bool:
  match k:
    case Ty.EK_curve{+c, +d}:
      match c:
        case G.GV_rq{w}: True{}
        case G.GV_cc{w}: True{}
        case _: False{}
    case Ty.EK_degenerate{}: False{}

def L_v2tail(xs: List<&2, V.Vec2>) -> List<&2, V.Vec2>:
  match xs:
    case []: []
    case +h <> +t: t

def L_v2last(xs: List<&2, V.Vec2>, +d: V.Vec2) -> V.Vec2:
  match xs:
    case []: d
    case +h <> +t: L_v2last(t, h)

def seg_pts(arc: Bool, +k: Ty.EdgeKind, +s: S.SF, +prev: V.Vec2) -> List<&2, V.Vec2>:
  match arc:
    case True{}: FB.poly_of(s, k, EF.ek_lo(k), EF.ek_hi(k), prev)
    case False{}: [prev, FB.unwrap(s, prev, FB.uv_raw(s, EF.ev(EF.ek_curve(k), EF.ek_hi(k))))]

def seg_poly(+k: Ty.EdgeKind, +s: S.SF, +prev: V.Vec2) -> List<&2, V.Vec2>:
  L_v2tail(seg_pts(arc_k(k), k, s, prev))

def segs_poly(ss: List<&2, PX.SEG>, +s: S.SF, +prev: V.Vec2, +acc: List<&2, V.Vec2>) -> List<&2, V.Vec2>:
  match ss:
    case []: List.reverse(&2, V.Vec2, acc)
    case +h <> +t:
      +ps = seg_poly(PX.seg_k(h), s, prev)
      segs_poly(t, s, L_v2last(ps, prev), List.append(&2, V.Vec2, List.reverse(&2, V.Vec2, ps), acc))

def ch_pc(+c: PX.CH, +ci: Nat, +s: S.SF) -> W.PC:
  +ss = PX.ch_segs(c)
  +va = PX.seg_va(PX.L_last_seg(ss))
  +vb = PX.seg_vb(PX.L_last_seg(List.reverse(&2, PX.SEG, ss)))
  +p0 = FB.uv_raw(s, EF.ev(EF.ek_curve(PX.seg_k(PX.L_last_seg(ss))), EF.ek_lo(PX.seg_k(PX.L_last_seg(ss)))))
  +poly = segs_poly(ss, s, p0, [p0])
  mk_pc(va, vb, poly, False{}, seg_ers(ss, ci, 0n), PX.ch_dv(c))

def ch_if(mine: Bool, +h: PX.CH, +ci: Nat, +s: S.SF, +rest: List<&2, W.PC>) -> List<&2, W.PC>:
  match mine:
    case True{}: ch_pc(h, ci, s) <> rest
    case False{}: rest

def chain_pcs(cs: List<&2, PX.CH>, +sd: U64, +fi: Nat, +s: S.SF, +ci: Nat) -> List<&2, W.PC>:
  match cs:
    case []: []
    case +h <> +t:
      +mine = Bool.pick(Bool, U64.is_eq(sd, 0u64), Nat.is_eq(PX.ch_fa(h), fi), Nat.is_eq(PX.ch_fb(h), fi))
      ch_if(mine, h, ci, s, chain_pcs(t, sd, fi, s, Nat.add(ci, 1n)))

def cut_of(+p: W.PC) -> W.PC:
  mk_pc(W.pc_va(p), W.pc_vb(p), W.pc_poly(p), False{}, W.pc_ers(p), W.pc_dv(p))

def poly_mid(+poly: List<&2, V.Vec2>) -> V.Vec2:
  +n = List.length(&2, V.Vec2, poly)
  +a = L.nth_v2(poly, 0n)
  +b = L.nth_v2(poly, 1n)
  Bool.pick(V.Vec2, Nat.is_le(n, 2n),
    V.V2{F64.mul(0.5f64, F64.add(V.v2_x(a), V.v2_x(b))), F64.mul(0.5f64, F64.add(V.v2_y(a), V.v2_y(b)))},
    L.nth_v2(poly, Nat.div(n, 2n)))

def pip_in(pip: Bool, +b: FB.KB, +fi: Nat, +p3: V.Point) -> Bool:
  match pip:
    case False{}: False{}
    case True{}: Bool.not(FB.bnd_near(b, fi, p3))

def inside_pcs(ps: List<&2, W.PC>, +s: S.SF, +b: FB.KB, +fi: Nat) -> List<&2, W.PC>:
  match ps:
    case []: []
    case +h <> +t:
      +q = poly_mid(W.pc_poly(h))
      +p3 = S.sf_at(s, V.v2_x(q), V.v2_y(q))
      +ins = pip_in(FB.pip_face(b, fi, s, q), b, fi, p3)
      +rest = inside_pcs(t, s, b, fi)
      Bool.pick(List<&2, W.PC>, ins, cut_of(h) <> rest, rest)

def ip_i(+x: IP) -> Nat:
  IP{i, p} = x
  i

def ip_p(+x: IP) -> W.PC:
  IP{i, p} = x
  p

def ips_of(xs: List<&2, W.PC>, +i: Nat) -> List<&2, IP>:
  match xs:
    case []: []
    case +h <> +t: IP{i, h} <> ips_of(t, Nat.add(i, 1n))

def pc_lo(+p: W.PC) -> Nat:
  Bool.pick(Nat, Nat.is_lt(W.pc_va(p), W.pc_vb(p)), W.pc_va(p), W.pc_vb(p))

def pc_hi(+p: W.PC) -> Nat:
  Bool.pick(Nat, Nat.is_lt(W.pc_va(p), W.pc_vb(p)), W.pc_vb(p), W.pc_va(p))

def nat_sgn(+a: Nat, +b: Nat) -> B.Sgn:
  Bool.pick(B.Sgn, Nat.is_lt(a, b), B.Sn{}, Bool.pick(B.Sgn, Nat.is_lt(b, a), B.Sp{}, B.Sz{}))

def key_sgn(+a: W.PC, +b: W.PC) -> B.Sgn:
  +c = nat_sgn(pc_lo(a), pc_lo(b))
  Bool.pick(B.Sgn, B.sgn_is(c, B.Sz{}), nat_sgn(pc_hi(a), pc_hi(b)), c)

def ip_cmp_go(+a: IP, +b: IP) -> B.Sgn:
  +c = key_sgn(ip_p(a), ip_p(b))
  Bool.pick(B.Sgn, B.sgn_is(c, B.Sz{}), nat_sgn(ip_i(a), ip_i(b)), c)

def ip_cmp(a: IP, b: IP) -> B.Sgn:
  ip_cmp_go(a, b)

def so_ip(+s: B.So<&2, IP>) -> List<&2, IP>:
  B.So{ok, xs} = s
  xs

def v2_near(+a: V.Vec2, +b: V.Vec2) -> Bool:
  +tol = F64.mul(1.0e-9f64, F64.add(1.0f64, F64.max(F64.abs(V.v2_x(a)), F64.abs(V.v2_y(a)))))
  Bool.and(F64.is_le(F64.abs(F64.sub(V.v2_x(a), V.v2_x(b))), tol), F64.is_le(F64.abs(F64.sub(V.v2_y(a), V.v2_y(b))), tol))

def pc_same(+a: W.PC, +b: W.PC) -> Bool:
  +m = poly_mid(W.pc_poly(a))
  Bool.and(B.sgn_is(key_sgn(a, b), B.Sz{}),
    Bool.or(v2_near(m, poly_mid(W.pc_poly(b))), v2_near(m, poly_mid(W.rev_v2(W.pc_poly(b))))))

def dup_marks(xs: List<&2, IP>, +kept: List<&2, IP>, +tb: B.Tb<&2, Bool>) -> B.Tb<&2, Bool>:
  match xs:
    case []: tb
    case +h <> +t:
      match kept:
        case []: dup_marks(t, [h], tb)
        case +k <> +u:
          +dup = pc_same(ip_p(k), ip_p(h))
          dup_marks(t, Bool.pick(List<&2, IP>, dup, kept, [h]), Bool.pick(B.Tb<&2, Bool>, dup, B.tb_set(Bool, tb, U32.from_nat(ip_i(h)), True{}), tb))

def keep_unmarked(xs: List<&2, W.PC>, +i: Nat, +tb: B.Tb<&2, Bool>) -> List<&2, W.PC>:
  match xs:
    case []: []
    case +h <> +t:
      +rest = keep_unmarked(t, Nat.add(i, 1n), tb)
      Bool.pick(List<&2, W.PC>, B.tb_get(Bool, tb, U32.from_nat(i)), rest, h <> rest)

def pcs_dedup(+xs: List<&2, W.PC>) -> List<&2, W.PC>:
  +n = List.length(&2, W.PC, xs)
  +tb = dup_marks(so_ip(B.msort(~IP, ~ip_cmp, ips_of(xs, 0n))), [], B.tb_of(Bool, W.false_list(n), False{}))
  keep_unmarked(xs, 0n, tb)

def partner_pcs(cs: List<&2, CO.CP>, +sd: U64, +s: S.SF, +b: FB.KB, +fi: Nat, +ob: FB.KB,
    +vmo: List<&2, Nat>, +hs: List<&2, PX.HX>, +gv: PX.GV) -> List<&2, W.PC>:
  match cs:
    case []: []
    case +h <> +t:
      +pf = Bool.pick(Nat, U64.is_eq(sd, 0u64), CO.cp_fb(h), CO.cp_fa(h))
      +osd = Bool.pick(U64, U64.is_eq(sd, 0u64), 1u64, 0u64)
      +ps = loops_pcs(FB.face_ce(ob, pf), ob, s, osd, vmo, hs, gv)
      List.append(&2, W.PC, inside_pcs(ps, s, b, fi), partner_pcs(t, sd, s, b, fi, ob, vmo, hs, gv))

def face_pcs(+b: FB.KB, +fi: Nat, +sd: U64, +vmap: List<&2, Nat>, +hs: List<&2, PX.HX>,
    +chs: List<&2, PX.CH>, +cps: List<&2, CO.CP>, +ob: FB.KB, +vmo: List<&2, Nat>, +gv: PX.GV) -> List<&2, W.PC>:
  +s = FB.face_sf(b, fi)
  +bp = loops_pcs(FB.face_ce(b, fi), b, s, sd, vmap, hs, gv)
  +bp2 = Bool.pick(List<&2, W.PC>, FB.face_same(b, fi), bp, rev_all(bp))
  +cp = chain_pcs(chs, sd, fi, s, 0n)
  +pp = partner_pcs(CO.partner_of(cps, sd, fi), sd, s, b, fi, ob, vmo, hs, gv)
  List.append(&2, W.PC, bp2, pcs_dedup(List.append(&2, W.PC, cp, pp)))

def fr_rgs(+r: FR) -> List<&2, W.RG>:
  FR{rgs, pcs, keep, ok, why} = r
  rgs

def fr_pcs(+r: FR) -> List<&2, W.PC>:
  FR{rgs, pcs, keep, ok, why} = r
  pcs

def fr_keep(+r: FR) -> List<&2, Bool>:
  FR{rgs, pcs, keep, ok, why} = r
  keep

def fr_ok(+r: FR) -> Bool:
  FR{rgs, pcs, keep, ok, why} = r
  ok

def fr_why(+r: FR) -> U64:
  FR{rgs, pcs, keep, ok, why} = r
  why

def keep_of(+op: U64, +sd: U64, +c: U64) -> Bool:
  +onk = Bool.and(U64.is_eq(sd, 0u64),
    Bool.pick(Bool, U64.is_eq(c, 4u64), Bool.not(U64.is_eq(op, 15u64)), U64.is_eq(op, 15u64)))
  Bool.pick(Bool, U64.is_le(4u64, c), onk,
    Bool.pick(Bool, U64.is_eq(op, 14u64), U64.is_eq(c, 0u64),
      Bool.pick(Bool, U64.is_eq(op, 16u64), U64.is_eq(c, 1u64),
        Bool.pick(Bool, U64.is_eq(sd, 0u64), U64.is_eq(c, 0u64), U64.is_eq(c, 1u64)))))

def kc_ks(+k: KC) -> List<&2, Bool>:
  KC{ks, ok, why} = k
  ks

def kc_ok(+k: KC) -> Bool:
  KC{ks, ok, why} = k
  ok

def kc_why(+k: KC) -> U64:
  KC{ks, ok, why} = k
  why

def ry_n(+r: RY) -> Nat:
  RY{n, st} = r
  n

def ry_st(+r: RY) -> U64:
  RY{n, st} = r
  st

def ry_bad(+r: RY, +st: U64) -> RY:
  RY{ry_n(r), U64.max(ry_st(r), st)}

def ry_hits(hs: List<&2, EF.EH>, +ob: FB.KB, +fi: Nat, +p: V.Point, +tol: F64, +r: RY) -> RY:
  match hs:
    case []: r
    case +h <> +t:
      +q = EF.eh_p(h)
      +on = F64.is_lt(S.dist(q, p), tol)
      +nb = FB.bnd_near(ob, fi, q)
      +inf = FB.pt_in_face(ob, fi, q)
      +r1 = Bool.pick(RY, Bool.not(EF.eh_ok(h)), ry_bad(r, 2u64),
        Bool.pick(RY, Bool.and(on, Bool.or(inf, nb)), ry_bad(r, 1u64), Bool.pick(RY, nb, ry_bad(r, 2u64),
          Bool.pick(RY, inf, RY{Nat.add(ry_n(r), 1n), ry_st(r)}, r))))
      ry_hits(t, ob, fi, p, tol, r1)

def hx_mid(+b: List<&2, I.I>) -> V.Point:
  SO.pt_of(b)

def ry_hx(hs: List<&2, Y.Hx>, +ob: FB.KB, +fi: Nat, +p: V.Point, +tol: F64, +r: RY) -> RY:
  match hs:
    case []: r
    case +h <> +t:
      match h:
        case Y.Hx_uv{s, u, v, +b, c}:
          +q = hx_mid(b)
          +on = F64.is_lt(S.dist(q, p), tol)
          +nb = FB.bnd_near(ob, fi, q)
          +inf = FB.pt_in_face(ob, fi, q)
          ry_hx(t, ob, fi, p, tol, Bool.pick(RY, Bool.and(on, Bool.or(inf, nb)), ry_bad(r, 1u64), Bool.pick(RY, nb, ry_bad(r, 2u64),
            Bool.pick(RY, inf, RY{Nat.add(ry_n(r), 1n), ry_st(r)}, r))))
        case _: ry_hx(t, ob, fi, p, tol, ry_bad(r, 2u64))

def ry_bp(far: Bool, +w: G.BezP, +ob: FB.KB, +fi: Nat, +p: V.Point, +d: V.Dir, +len: F64, +tol: F64, +r: RY) -> RY:
  match far:
    case True{}: r
    case False{}: ry_hx(Y.inter_cs_w(G.GV_ln{G.Ln{p, d}}, G.Dom{0.0f64, len}, G.GV_bp{w}, 40n), ob, fi, p, tol, r)

def ry_hx_sf(+w: G.Helicoid, +ob: FB.KB, +fi: Nat, +p: V.Point, +d: V.Dir, +len: F64, +tol: F64, +r: RY) -> RY:
  +zs = HX.hx_zspan(w, FB.kb_f(ob, fi), FB.kb_x(ob))
  +rc = HX.hx_ray(w, V.v2_x(zs), V.v2_y(zs), p, d, len, False{}, tol)
  RY{Nat.add(ry_n(r), HX.hxrc_n(rc)), U64.max(ry_st(r), HX.hxrc_st(rc))}

def ry_sf(+s: S.SF, +ob: FB.KB, +fi: Nat, +k: Ty.EdgeKind, +p: V.Point, +d: V.Dir, +len: F64, +tol: F64, +r: RY) -> RY:
  match s:
    case S.SF_bp{gw}: ry_bp(EF.cs_far(G.GV_ln{G.Ln{p, d}}, 0.0f64, len, S.gbp(gw)), S.gbp(gw), ob, fi, p, d, len, tol, r)
    case S.SF_hx{gw}: ry_hx_sf(S.ghx(gw), ob, fi, p, d, len, tol, r)
    case _:
      +e = EF.edge_hits(k, s, [FB.face_surf(ob, fi)])
      ry_hits(EF.ehs_hs(e), ob, fi, p, tol, Bool.pick(RY, EF.ehs_near(e), ry_bad(r, 2u64), r))

def ry_face(far: Bool, +ob: FB.KB, +fi: Nat, +k: Ty.EdgeKind, +p: V.Point, +d: V.Dir, +len: F64, +tol: F64, +r: RY) -> RY:
  match far:
    case True{}: r
    case False{}: ry_sf(FB.face_sf(ob, fi), ob, fi, k, p, d, len, tol, r)

def ry_miss(+x: FB.BB, +p: V.Point, +d: V.Dir, +len: F64) -> Bool:
  FB.BB{+x0, +x1, +y0, +y1, +z0, +z1} = x
  SO.rm_box(x0, x1, y0, y1, z0, z1, p, d, len)

def ry_faces(fs: List<&2, Nat>, bs: List<&2, FB.BB>, +ob: FB.KB, +k: Ty.EdgeKind, +sb: FB.BB, +p: V.Point, +d: V.Dir, +len: F64, +tol: F64,
    +r: RY) -> RY:
  match fs:
    case []: r
    case +h <> +t:
      match bs:
        case []: r
        case +x <> +u: ry_faces(t, u, ob, k, sb, p, d, len, tol, ry_face(Bool.or(FB.bb_dis(x, sb), ry_miss(x, p, d, len)), ob, h, k, p, d, len, tol, r))

def face_bbs(fs: List<&2, Nat>, +ob: FB.KB) -> List<&2, FB.BB>:
  match fs:
    case []: []
    case +h <> +t: FB.face_bb(ob, h) <> face_bbs(t, ob)

def ob_bb(bs: List<&2, FB.BB>, +acc: FB.BB) -> FB.BB:
  match bs:
    case []: acc
    case +h <> +t: ob_bb(t, FB.bb_join(acc, h))

def bb_reach(+x: FB.BB, +p: V.Point) -> F64:
  FB.BB{+x0, +x1, +y0, +y1, +z0, +z1} = x
  +dx = F64.max(F64.abs(F64.sub(x0, V.pt_x(p))), F64.abs(F64.sub(x1, V.pt_x(p))))
  +dy = F64.max(F64.abs(F64.sub(y0, V.pt_y(p))), F64.abs(F64.sub(y1, V.pt_y(p))))
  +dz = F64.max(F64.abs(F64.sub(z0, V.pt_z(p))), F64.abs(F64.sub(z1, V.pt_z(p))))
  F64.add(F64.sqrt(F64.add(F64.mul(dx, dx), F64.add(F64.mul(dy, dy), F64.mul(dz, dz)))), 1.0f64)

def ry_dir(+ob: FB.KB, +fbs: List<&2, FB.BB>, +p: V.Point, +d: V.Dir, +len: F64, +tol: F64) -> RY:
  +q = S.padd(p, len, d)
  +sb = FB.bb_pad(FB.bb_join(FB.bb_pt(p), FB.bb_pt(q)), tol)
  +k = {Ty.EK_curve{G.GV_ln{G.Ln{p, d}}, G.Dom{0.0f64, len}} : Ty.EdgeKind}
  ry_faces(L.nat_range(FB.nfaces(ob)), fbs, ob, k, sb, p, d, len, tol, RY{0n, 0u64})

def ry_res(+r: RY) -> U64:
  Bool.pick(U64, U64.is_eq(ry_st(r), 1u64), 3u64,
    Bool.pick(U64, U64.is_eq(ry_st(r), 0u64), Bool.pick(U64, Nat.is_eq(Nat.mod(ry_n(r), 2n), 1n), 1u64, 0u64), 4u64))

def ry_zz(ds: List<&2, V.Dir>, +res: U64, +ob: FB.KB, +fbs: List<&2, FB.BB>, +p: V.Point, +len: F64, +tol: F64) -> U64:
  match ds:
    case []: Bool.pick(U64, U64.is_eq(res, 4u64), 2u64, res)
    case +d <> +t:
      match res:
        case 4u64: ry_zz(t, ry_res(ry_dir(ob, fbs, p, d, len, tol)), ob, fbs, p, len, tol)
        case _: ry_zz(t, res, ob, fbs, p, len, tol)

def ry_go(ds: List<&2, V.Dir>, +ob: FB.KB, +fbs: List<&2, FB.BB>, +p: V.Point, +len: F64, +tol: F64) -> U64:
  ry_zz(ds, 4u64, ob, fbs, p, len, tol)

def k1_cls(+ob: FB.KB, +bx: FB.BB, +fbs: List<&2, FB.BB>, +p: V.Point) -> U64:
  +len = bb_reach(bx, p)
  ry_go(SO.dirs(), ob, fbs, p, len, F64.mul(1.0e-9f64, len))

def has_bp_zz(fs: List<&2, Nat>, zz: Bool, +ob: FB.KB) -> Bool:
  match fs:
    case []: zz
    case +h <> +t:
      match zz:
        case True{}: True{}
        case False{}: has_bp_zz(t, S.is_bp(S.sf_of(FB.face_surf(ob, h))), ob)

def has_bp(fs: List<&2, Nat>, +ob: FB.KB) -> Bool:
  has_bp_zz(fs, False{}, ob)

def ck_of(+ob: FB.KB) -> CK:
  +fbs = face_bbs(L.nat_range(FB.nfaces(ob)), ob)
  CK{has_bp(L.nat_range(FB.nfaces(ob)), ob), ob_bb(fbs, FB.bb_empty()), fbs}

def cls_k(bp: Bool, +bx: FB.BB, +fbs: List<&2, FB.BB>, +fdo: List<&2, SO.Fd>, +bbo: List<&2, I.I>, +p: V.Point, +ob: FB.KB) -> U64:
  match bp:
    case True{}: k1_cls(ob, bx, fbs, p)
    case False{}: SO.classify_in(fdo, bbo, p)

def cls_ck(ck: CK, +fdo: List<&2, SO.Fd>, +bbo: List<&2, I.I>, +p: V.Point, +ob: FB.KB) -> U64:
  CK{+bp, +bx, +fbs} = ck
  cls_k(bp, bx, fbs, fdo, bbo, p, ob)

def cls_or(un: Bool, +fdo: List<&2, SO.Fd>, +bbo: List<&2, I.I>, +p: V.Point, +oc: U64, +ob: FB.KB, +ck: CK) -> U64:
  match un:
    case True{}: cls_ck(ck, fdo, bbo, p, ob)
    case False{}: oc

def classify_rgs(rs: List<&2, W.RG>, +s: S.SF, +fdo: List<&2, SO.Fd>, +bbo: List<&2, I.I>, +op: U64,
    +sd: U64, +pcp: List<&2, CO.CP>, +ob: FB.KB, +ck: CK) -> KC:
  match rs:
    case []: KC{[], True{}, 0u64}
    case +h <> +t:
      +sp = W.sample_pt(s, h)
      +p = S.sf_at(s, V.v2_x(W.sp_q(sp)), V.v2_y(W.sp_q(sp)))
      +oc = CO.on_code(pcp, sd, ob, p)
      +c = cls_or(U64.is_eq(oc, 0u64), fdo, bbo, p, oc, ob, ck)
      +rest = classify_rgs(t, s, fdo, bbo, op, sd, pcp, ob, ck)
      +good = Bool.and(W.sp_ok(sp), Bool.or(U64.is_le(c, 1u64), U64.is_le(4u64, c)))
      KC{keep_of(op, sd, c) <> kc_ks(rest), Bool.and(good, kc_ok(rest)),
        Bool.pick(U64, good, kc_why(rest), Bool.pick(U64, W.sp_ok(sp), 92u64, 91u64))}

def hx_ce_pc(+c: FB.CE, +b: FB.KB, +sd: U64, +vmap: List<&2, Nat>) -> W.PC:
  +e = FB.ce_e(c)
  +ed = FB.edge_at(b, e)
  +k = Ty.ed_kind(ed)
  +v0 = L.nth_n(vmap, Ty.hv_idx(Ty.ed_v0(ed)))
  +v1 = L.nth_n(vmap, Ty.hv_idx(Ty.ed_v1(ed)))
  +fw = FB.ce_fw(c)
  +er = mk_er(key_sub(sd, e, 0n), v0, v1, k, fw)
  mk_pc(Bool.pick(Nat, fw, v0, v1), Bool.pick(Nat, fw, v1, v0), [], True{}, [er], 0.0f64)

def hx_lp_pcs(cs: List<&2, FB.CE>, +b: FB.KB, +sd: U64, +vmap: List<&2, Nat>) -> List<&2, W.PC>:
  match cs:
    case []: []
    case +h <> +t: hx_ce_pc(h, b, sd, vmap) <> hx_lp_pcs(t, b, sd, vmap)

def hx_hes_fwd(n: Nat, +i: Nat) -> List<&2, W.HE>:
  match n:
    case 0n: []
    case 1n+m: W.HE{i, True{}} <> hx_hes_fwd(m, Nat.add(i, 1n))

def hx_hes_rev(n: Nat) -> List<&2, W.HE>:
  match n:
    case 0n: []
    case 1n+(+m): W.HE{m, False{}} <> hx_hes_rev(m)

def hx_hes(same: Bool, +n: Nat) -> List<&2, W.HE>:
  match same:
    case True{}: hx_hes_fwd(n, 0n)
    case False{}: hx_hes_rev(n)

def hx_cys(ls: List<&2, List<&2, FB.CE>>, +b: FB.KB, +sd: U64, +vmap: List<&2, Nat>, +same: Bool) -> FR:
  match ls:
    case []: FR{[], [], [], False{}, 93u64}
    case +h <> t:
      +pcs = hx_lp_pcs(h, b, sd, vmap)
      +cy = {W.CY{hx_hes(same, List.length(&2, W.PC, pcs)), [], 0.0f64, 0.0f64} : W.CY}
      FR{[W.RG{[cy], False{}}], pcs, [], True{}, 0u64}

def face_run_hx(+w: G.Helicoid, +b: FB.KB, +fi: Nat, +sd: U64, +vmap: List<&2, Nat>, +fdo: List<&2, SO.Fd>,
    +bbo: List<&2, I.I>, +op: U64, +ob: FB.KB, +ck: CK) -> FR:
  G.Hx{o, u, v, a, +ch, r0, +hz0, dr, +dz} = w
  +zs = HX.hx_zspan(w, FB.kb_f(b, fi), FB.kb_x(b))
  +zm = F64.mul(0.5f64, F64.add(V.v2_x(zs), V.v2_y(zs)))
  +tm = F64.div(F64.sub(F64.sub(zm, hz0), F64.mul(0.5f64, dz)), ch)
  +p = HX.hx_pt(w, tm, 0.5f64)
  +c = cls_ck(ck, fdo, bbo, p, ob)
  +good = U64.is_le(c, 1u64)
  +base = hx_cys(FB.face_ce(b, fi), b, sd, vmap, FB.face_same(b, fi))
  +ok = Bool.and(fr_ok(base), good)
  FR{fr_rgs(base), fr_pcs(base), [keep_of(op, sd, c)], ok, Bool.pick(U64, fr_ok(base), Bool.pick(U64, good, 0u64, 92u64), 93u64)}

def sf_hx_m(s: S.SF) -> Maybe<&2, G.Helicoid>:
  match s:
    case S.SF_hx{gw}: Some{S.ghx(gw)}
    case _: None{}

def face_run_sf(mh: Maybe<&2, G.Helicoid>, +s: S.SF, +b: FB.KB, +fi: Nat, +sd: U64, +vmap: List<&2, Nat>, +hs: List<&2, PX.HX>,
    +chs: List<&2, PX.CH>, +fdo: List<&2, SO.Fd>, +bbo: List<&2, I.I>, +op: U64,
    +cps: List<&2, CO.CP>, +ob: FB.KB, +vmo: List<&2, Nat>, +gv: PX.GV, +ck: CK) -> FR:
  match mh:
    case Some{w}: face_run_hx(w, b, fi, sd, vmap, fdo, bbo, op, ob, ck)
    case None{}:
      +pcs = face_pcs(b, fi, sd, vmap, hs, chs, cps, ob, vmo, gv)
      +cs = W.face_cycles(s, pcs)
      +rs = W.regions(s, W.cs_cys(cs))
      +kc = classify_rgs(W.rs_rgs(rs), s, fdo, bbo, op, sd, CO.partner_of(cps, sd, fi), ob, ck)
      +ok = Bool.and(W.cs_ok(cs), Bool.and(W.rs_ok(rs), kc_ok(kc)))
      FR{W.rs_rgs(rs), pcs, kc_ks(kc), ok,
        Bool.pick(U64, W.cs_ok(cs), Bool.pick(U64, W.rs_ok(rs), kc_why(kc), 94u64), 93u64)}

def face_run(+b: FB.KB, +fi: Nat, +sd: U64, +vmap: List<&2, Nat>, +hs: List<&2, PX.HX>,
    +chs: List<&2, PX.CH>, +fdo: List<&2, SO.Fd>, +bbo: List<&2, I.I>, +op: U64,
    +cps: List<&2, CO.CP>, +ob: FB.KB, +vmo: List<&2, Nat>, +gv: PX.GV, +ck: CK) -> FR:
  +s = FB.face_sf(b, fi)
  face_run_sf(sf_hx_m(s), s, b, fi, sd, vmap, hs, chs, fdo, bbo, op, cps, ob, vmo, gv, ck)

def em_st(+m: EM) -> K1.AS:
  EM{st, ok, why} = m
  st

def em_ok(+m: EM) -> Bool:
  EM{st, ok, why} = m
  ok

def em_why(+m: EM) -> U64:
  EM{st, ok, why} = m
  why

def trim_go(pl: Bool, +g: G.GVal, +s: S.SF, +pa: V.Point, +pb: V.Point) -> G.GVal:
  match pl:
    case True{}:
      +ua = EF.pl_uv(g, pa)
      +ub = EF.pl_uv(g, pb)
      G.GV_ts{G.Ts{V.V2{EF.uv_u(ua), EF.uv_v(ua)}, V.V2{EF.uv_u(ub), EF.uv_v(ub)}}}
    case False{}: G.GV_ts{G.Ts{FB.uv_raw(s, pa), FB.uv_raw(s, pb)}}

def trim_of(+g: G.GVal, +s: S.SF, +pa: V.Point, +pb: V.Point) -> G.GVal:
  trim_go(U64.is_eq(S.sf_kind(s), S.k_plane()), g, s, pa, pb)

def pl_near(+s: S.SF, +p: V.Point) -> Bool:
  +d = F64.abs(S.dot(S.psub(p, S.sf_o(s)), S.sf_a(s)))
  F64.is_le(d, F64.mul(1.0e-9f64, F64.add(1.0f64, F64.max(F64.abs(S.px(p)), F64.max(F64.abs(S.py(p)), F64.abs(S.pz(p)))))))

def tk_pt(on: Bool, +s: S.SF, +p: V.Point) -> Bool:
  match on:
    case True{}: True{}
    case False{}: pl_near(s, p)

def tk_b(a: Bool, +g: G.GVal, +s: S.SF, +pb: V.Point) -> Bool:
  match a:
    case False{}: False{}
    case True{}: tk_pt(EF.on_g(g, pb), s, pb)

def tk_pl(pl: Bool, +g: G.GVal, +s: S.SF, +pa: V.Point, +pb: V.Point) -> Bool:
  match pl:
    case False{}: True{}
    case True{}: tk_b(tk_pt(EF.on_g(g, pa), s, pa), g, s, pb)

def trim_ok(+g: G.GVal, +s: S.SF, +pa: V.Point, +pb: V.Point) -> Bool:
  tk_pl(U64.is_eq(S.sf_kind(s), S.k_plane()), g, s, pa, pb)

def mk_ed(+va: Nat, +vb: Nat, +e: W.ER) -> Ty.Edge:
  Ty.Ed{0u64, K1.hv(va), K1.hv(vb), W.er_k(e)}

def mk_ce(+ei: Nat, +fw: Bool, +gl: List<&2, G.GVal>, +s: S.SF, +pa: V.Point, +pb: V.Point) -> Ty.Coedge:
  Ty.Ce{0u64, K1.he(ei), fw, trim_of(PX.nth_g(gl, 0n), s, pa, pb)}

def line_k(+k: Ty.EdgeKind) -> Bool:
  match k:
    case Ty.EK_curve{+c, +d}:
      match c:
        case G.GV_ln{w}: True{}
        case _: VI.bz_straight(c)
    case Ty.EK_degenerate{}: False{}

def canon_id(+a: Nat, +b: Nat) -> Nat:
  Nat.add(Nat.mul(a, 1000000000n), b)

def qn(+x: F64) -> Nat:
  U64.to_nat(F64.to_u64(F64.add(F64.mul(x, 1048576.0f64), 1000000000000.5f64)))

def bis_g(+c: G.GVal, +pa: V.Point, +pb: V.Point, +t: F64) -> F64:
  +p = EF.ev(c, t)
  F64.sub(S.dot(S.psub(p, pa), S.psub(p, pa)), S.dot(S.psub(p, pb), S.psub(p, pb)))

def bis_t(n: Nat, +c: G.GVal, +pa: V.Point, +pb: V.Point, +lo: F64, +hi: F64) -> F64:
  match n:
    case 0n: F64.mul(0.5f64, F64.add(lo, hi))
    case 1n+m:
      +mid = F64.mul(0.5f64, F64.add(lo, hi))
      +neg = F64.is_lt(bis_g(c, pa, pb, mid), 0.0f64)
      bis_t(m, c, pa, pb, Bool.pick(F64, neg, mid, lo), Bool.pick(F64, neg, hi, mid))

def ring_pt(+c: G.GVal, +d: V.Point) -> V.Point:
  match c:
    case G.GV_cc{w}:
      G.Cc{+o, +u, +v, +r} = w
      +n = S.dunit(S.cross(u, v))
      +x = Bool.pick(V.Dir, F64.is_lt(F64.abs(S.dx(n)), 0.9f64), S.dr(1.0f64, 0.0f64, 0.0f64), S.dr(0.0f64, 1.0f64, 0.0f64))
      S.padd(o, r, S.dunit(S.dadd(x, F64.neg(S.dot(x, n)), n)))
    case _: d

def arc_mid_go(closed: Bool, +c: G.GVal, +lo: F64, +hi: F64) -> V.Point:
  match closed:
    case True{}: ring_pt(c, EF.ev(c, F64.mul(0.5f64, F64.add(lo, hi))))
    case False{}: EF.ev(c, bis_t(60n, c, EF.ev(c, lo), EF.ev(c, hi), lo, hi))

def arc_mid(+k: Ty.EdgeKind, +closed: Bool) -> V.Point:
  arc_mid_go(closed, EF.ek_curve(k), EF.ek_lo(k), EF.ek_hi(k))

def mixq(+h: Nat, +q: Nat) -> Nat:
  +m = {2147483647n : Nat}
  Nat.mod(Nat.add(Nat.mul(h, 31337n), Nat.mod(q, m)), m)

def arc_id(+m: V.Point) -> Nat:
  mixq(mixq(mixq(7n, qn(S.px(m))), qn(S.py(m))), qn(S.pz(m)))

def er_cid(+e: W.ER) -> Nat:
  arc_id(arc_mid(W.er_k(e), Nat.is_eq(W.er_va(e), W.er_vb(e))))

def ce_add(+r: K1.ER, +fw: Bool, +straight: Bool, +v0: Nat, +gl: List<&2, G.GVal>, +s: S.SF, +pa: V.Point,
    +pb: V.Point) -> K1.AS:
  +st = K1.er_st(r)
  +i = K1.er_idx(r)
  +rv = Bool.and(Bool.not(straight), Bool.not(Nat.is_eq(K1.ekx_v0(K1.as_eks(st), i, v0), v0)))
  K1.as_add_ce(st, mk_ce(i, Bool.xor(fw, rv), gl, s, Bool.pick(V.Point, rv, pb, pa), Bool.pick(V.Point, rv, pa, pb)))

def emit_er2(+m: EM, +e: W.ER, +gl: List<&2, G.GVal>, +s: S.SF, +gv: PX.GV, +cid: Nat) -> EM:
  +v0 = W.er_va(e)
  +v1 = W.er_vb(e)
  +straight = line_k(W.er_k(e))
  +sw = Bool.and(straight, Nat.is_lt(v1, v0))
  +va = Bool.pick(Nat, sw, v1, v0)
  +vb = Bool.pick(Nat, sw, v0, v1)
  +fw = Bool.xor(W.er_fwd(e), sw)
  +pa = PX.gv_pt(gv, va)
  +pb = PX.gv_pt(gv, vb)
  +ln = {Ty.Ed{0u64, K1.hv(va), K1.hv(vb), PX.ln_kind(pa, pb)} : Ty.Edge}
  +r = K1.eemit(em_st(m), va, vb, Bool.pick(U64, straight, 1u64, 2u64), 0u64,
    Bool.pick(Nat, straight, canon_id(va, vb), cid), Bool.pick(Ty.Edge, straight, ln, mk_ed(v0, v1, e)))
  +tok = trim_ok(PX.nth_g(gl, 0n), s, pa, pb)
  +st2 = ce_add(r, fw, straight, v0, gl, s, pa, pb)
  EM{st2, Bool.and(em_ok(m), tok), Bool.pick(U64, Bool.and(em_ok(m), Bool.not(tok)), 95u64, em_why(m))}

def emit_er(+m: EM, +e: W.ER, +gl: List<&2, G.GVal>, +s: S.SF, +gv: PX.GV) -> EM:
  emit_er2(m, e, gl, s, gv, er_cid(e))

def emit_ers(xs: List<&2, W.ER>, +m: EM, +g: List<&2, G.GVal>, +s: S.SF, +gv: PX.GV, +acc: List<&2, Nat>) -> EM2:
  match xs:
    case []: EM2{m, List.reverse(&2, Nat, acc)}
    case +h <> +t:
      +ci = K1.as_nc(em_st(m))
      emit_ers(t, emit_er(m, h, g, s, gv), g, s, gv, ci <> acc)

def em2_m(+x: EM2) -> EM:
  EM2{m, cs} = x
  m

def em2_cs(+x: EM2) -> List<&2, Nat>:
  EM2{m, cs} = x
  cs

def he_ers(+pcs: List<&2, W.PC>, +h: W.HE, +rev: Bool) -> List<&2, W.ER>:
  +p = W.nth_pc(pcs, W.he_i(h))
  +f = Bool.xor(W.he_fw(h), rev)
  Bool.pick(List<&2, W.ER>, f, W.pc_ers(p), List.reverse(&2, W.ER, neg_ers(W.pc_ers(p))))

def cyc_ers(hs: List<&2, W.HE>, +pcs: List<&2, W.PC>, +rev: Bool) -> List<&2, W.ER>:
  match hs:
    case []: []
    case +h <> +t: List.append(&2, W.ER, he_ers(pcs, h, rev), cyc_ers(t, pcs, rev))

def hcs_of(xs: List<&2, Nat>) -> List<&2, Ty.HCoedge>:
  match xs:
    case []: []
    case +h <> +t: K1.hc(h) <> hcs_of(t)

def emit_cys(cs: List<&2, W.CY>, +pcs: List<&2, W.PC>, +rev: Bool, +m: EM, +g: List<&2, G.GVal>, +s: S.SF,
    +gv: PX.GV, +first: Bool, +acc: List<&2, Nat>) -> EM2:
  match cs:
    case []: EM2{m, List.reverse(&2, Nat, acc)}
    case +h <> +t:
      +hes = Bool.pick(List<&2, W.HE>, rev, List.reverse(&2, W.HE, W.cy_hes(h)), W.cy_hes(h))
      +r = emit_ers(cyc_ers(hes, pcs, rev), m, g, s, gv, [])
      +st = em_st(em2_m(r))
      +li = K1.as_nl(st)
      +st2 = K1.as_add_lp(st, Ty.Lp{0u64, hcs_of(em2_cs(r)), Bool.pick(Ty.LoopKind, first, Ty.LK_outer{}, Ty.LK_inner{})})
      emit_cys(t, pcs, rev, EM{st2, em_ok(em2_m(r)), em_why(em2_m(r))}, g, s, gv, False{}, li <> acc)

def hls_of(xs: List<&2, Nat>) -> List<&2, Ty.HLoop>:
  match xs:
    case []: []
    case +h <> +t: K1.hlp(h) <> hls_of(t)

def mk_fa(+g: List<&2, G.GVal>, +ls: List<&2, Ty.HLoop>, +so: Bool, +dv: F64) -> Ty.Face:
  Ty.Fa{0u64, PX.nth_g(g, 0n), ls, so, dv, 0.0f64}

def hes_dv(hs: List<&2, W.HE>, +pcs: List<&2, W.PC>, +best: F64) -> F64:
  match hs:
    case []: best
    case +h <> +t: hes_dv(t, pcs, F64.max(best, W.pc_dv(W.nth_pc(pcs, W.he_i(h)))))

def cys_dv(cs: List<&2, W.CY>, +pcs: List<&2, W.PC>, +best: F64) -> F64:
  match cs:
    case []: best
    case +h <> +t: cys_dv(t, pcs, hes_dv(W.cy_hes(h), pcs, best))

def sf_tol(+s: S.SF) -> F64:
  match s:
    case S.SF_bp{gw}: BI.bp_tol(S.gbp(gw))
    case _: 0.0f64

def pl_tg_go(+g: G.GVal, +p: V.Point, +uv: EF.UV) -> F64:
  match g:
    case G.GV_pl{w}: BI.pl_gap(w, p, EF.uv_u(uv), EF.uv_v(uv))
    case G.GV_bp{w}: BI.bp_gap(w, p, EF.uv_u(uv), EF.uv_v(uv))
    case _: 0.0f64

def pl_tg(+g: G.GVal, +p: V.Point) -> F64:
  pl_tg_go(g, p, EF.pl_uv(g, p))

def pl_off_go(off: Bool, +g: G.GVal, +s: S.SF, +p: V.Point) -> F64:
  match off:
    case False{}: 0.0f64
    case True{}: F64.mul(2.0f64, F64.max(F64.abs(S.dot(S.psub(p, S.sf_o(s)), S.sf_a(s))), pl_tg(g, p)))

def pl_off_k(pl: Bool, +g: G.GVal, +s: S.SF, +p: V.Point) -> F64:
  match pl:
    case False{}: 0.0f64
    case True{}: pl_off_go(Bool.not(EF.on_g(g, p)), g, s, p)

def pl_off(+g: G.GVal, +s: S.SF, +p: V.Point) -> F64:
  pl_off_k(U64.is_eq(S.sf_kind(s), S.k_plane()), g, s, p)

def hes_pl(hs: List<&2, W.HE>, +pcs: List<&2, W.PC>, +g: G.GVal, +s: S.SF, +gv: PX.GV, +best: F64) -> F64:
  match hs:
    case []: best
    case +h <> +t:
      +pc = W.nth_pc(pcs, W.he_i(h))
      hes_pl(t, pcs, g, s, gv, F64.max(best, F64.max(pl_off(g, s, PX.gv_pt(gv, W.pc_va(pc))), pl_off(g, s, PX.gv_pt(gv, W.pc_vb(pc))))))

def cys_pl(cs: List<&2, W.CY>, +pcs: List<&2, W.PC>, +g: G.GVal, +s: S.SF, +gv: PX.GV, +best: F64) -> F64:
  match cs:
    case []: best
    case +h <> +t: cys_pl(t, pcs, g, s, gv, hes_pl(W.cy_hes(h), pcs, g, s, gv, best))

def emit_rg(+r: W.RG, +pcs: List<&2, W.PC>, +same: Bool, +flip: Bool, +g: List<&2, G.GVal>, +s: S.SF,
    +gv: PX.GV, +sl: F64, +m: EM) -> EM:
  +so = Bool.xor(same, flip)
  +dv = F64.max(F64.max(F64.max(cys_dv(W.rg_cys(r), pcs, 0.0f64), sf_tol(s)), cys_pl(W.rg_cys(r), pcs, PX.nth_g(g, 0n), s, gv, 0.0f64)), sl)
  +x = emit_cys(W.rg_cys(r), pcs, Bool.not(so), m, g, s, gv, True{}, [])
  +st = em_st(em2_m(x))
  EM{K1.as_add_fa(st, mk_fa(g, hls_of(em2_cs(x)), so, dv)), em_ok(em2_m(x)), em_why(em2_m(x))}

def L_b0(xs: List<&2, Bool>) -> Bool:
  match xs:
    case []: False{}
    case +h <> +t: h

def L_btail(xs: List<&2, Bool>) -> List<&2, Bool>:
  match xs:
    case []: []
    case +h <> +t: t

def emit_rg_if(keep: Bool, +h: W.RG, +pcs: List<&2, W.PC>, +same: Bool, +flip: Bool,
    +g: List<&2, G.GVal>, +s: S.SF, +gv: PX.GV, +sl: F64, +m: EM) -> EM:
  match keep:
    case True{}: emit_rg(h, pcs, same, flip, g, s, gv, sl, m)
    case False{}: m

def emit_face(rs: List<&2, W.RG>, +ks: List<&2, Bool>, +pcs: List<&2, W.PC>, +same: Bool, +flip: Bool,
    +g: List<&2, G.GVal>, +s: S.SF, +gv: PX.GV, +sl: F64, +m: EM) -> EM:
  match rs:
    case []: m
    case +h <> +t:
      +m2 = emit_rg_if(L_b0(ks), h, pcs, same, flip, g, s, gv, sl, m)
      emit_face(t, L_btail(ks), pcs, same, flip, g, s, gv, sl, m2)

def fr_job(c: FC, fi: Nat) -> FR:
  FC{+b, +sd, +vmap, +hs, +chs, +fdo, +bbo, +op, +cps, +ob, +vmo, +gv, +ck} = c
  face_run(b, fi, sd, vmap, hs, chs, fdo, bbo, op, cps, ob, vmo, gv, ck)

def side_em(fs: List<&2, Nat>, frs: List<&2, FR>, +b: FB.KB, +sd: U64, +op: U64, +gv: PX.GV, +m: EM) -> EM:
  match fs:
    case []: m
    case +h <> +t:
      match frs:
        case []: m
        case +fr <> +rt:
          +g = {[FB.face_surf(b, h)] : List<&2, G.GVal>}
          +flip = Bool.and(U64.is_eq(op, 15u64), U64.is_eq(sd, 1u64))
          +m2 = emit_face(fr_rgs(fr), fr_keep(fr), fr_pcs(fr), FB.face_same(b, h), flip, g, S.sf_of(PX.nth_g(g, 0n)), gv, Ty.fa_slv(FB.kb_f(b, h)), m)
          +m3 = Bool.pick(EM, fr_ok(fr), m2, EM{em_st(m2), False{}, Bool.pick(U64, em_ok(m), fr_why(fr), em_why(m))})
          side_em(t, rt, b, sd, op, gv, m3)

def side_frs(+fs: List<&2, Nat>, +b: FB.KB, +sd: U64, +vmap: List<&2, Nat>, +hs: List<&2, PX.HX>,
    +chs: List<&2, PX.CH>, +fdo: List<&2, SO.Fd>, +bbo: List<&2, I.I>, +op: U64, +gv: PX.GV,
    +cps: List<&2, CO.CP>, +ob: FB.KB, +vmo: List<&2, Nat>) -> List<&2, FR>:
  B.pmap_g(~Nat, ~FC, ~FR, ~fr_job, 1, FC{b, sd, vmap, hs, chs, fdo, bbo, op, cps, ob, vmo, gv, ck_of(ob)}, fs)

def side_go(+fs: List<&2, Nat>, +b: FB.KB, +sd: U64, +vmap: List<&2, Nat>, +hs: List<&2, PX.HX>,
    +chs: List<&2, PX.CH>, +fdo: List<&2, SO.Fd>, +bbo: List<&2, I.I>, +op: U64, +gv: PX.GV, +m: EM,
    +cps: List<&2, CO.CP>, +ob: FB.KB, +vmo: List<&2, Nat>) -> EM:
  +frs = side_frs(fs, b, sd, vmap, hs, chs, fdo, bbo, op, gv, cps, ob, vmo)
  side_em(fs, frs, b, sd, op, gv, m)

def add_vs_go(ps: List<&2, V.Point>, +st: K1.AS) -> K1.AS:
  match ps:
    case []: st
    case +h <> +t: add_vs_go(t, K1.as_add_v(st, h))

def gr_ok(+r: GR) -> Bool:
  GR{ok, why, brep, st} = r
  ok

def gr_why(+r: GR) -> U64:
  GR{ok, why, brep, st} = r
  why

def gr_brep(+r: GR) -> Ty.Brep:
  GR{ok, why, brep, st} = r
  brep

def run_emit_f(+op: U64, +ba: FB.KB, +bb: FB.KB, +vma: List<&2, Nat>, +vmb: List<&2, Nat>,
    +hs: List<&2, PX.HX>, +chs: List<&2, PX.CH>, +gv: PX.GV, +cps: List<&2, CO.CP>, +fda: List<&2, SO.Fd>,
    +fdb: List<&2, SO.Fd>) -> EM:
  +fsa = L.nat_range(FB.nfaces(ba))
  +fsb = L.nat_range(FB.nfaces(bb))
  +bba = SO.bbox(fda, [])
  +bbb = SO.bbox(fdb, [])
  frsa frsb = side_frs(fsa, ba, 0u64, vma, hs, chs, fdb, bbb, op, gv, cps, bb, vmb) side_frs(fsb, bb, 1u64, vmb, hs, chs, fda, bba, op, gv, cps, ba, vma)
  +st0 = add_vs_go(List.reverse(&2, V.Point, PX.gv_ps(gv)), K1.as_empty())
  +m1 = side_em(fsa, frsa, ba, 0u64, op, gv, EM{st0, True{}, 0u64})
  side_em(fsb, frsb, bb, 1u64, op, gv, m1)

def run_emit(+op: U64, +ba: FB.KB, +bb: FB.KB, +vma: List<&2, Nat>, +vmb: List<&2, Nat>,
    +hs: List<&2, PX.HX>, +chs: List<&2, PX.CH>, +gv: PX.GV, +cps: List<&2, CO.CP>) -> EM:
  run_emit_f(op, ba, bb, vma, vmb, hs, chs, gv, cps, SO.fds_of(FB.kb_br(ba)), SO.fds_of(FB.kb_br(bb)))

def finish_go(+ok: Bool, +m: EM, +ba: Ty.Brep, +pool: B.Tb<&2, SO.KF>, +rpool: B.Tb<&2, SO.KF>) -> K1.KR:
  match ok:
    case False{}: K1.KR{False{}, em_why(m), ba, 0n, 0n, 0n, 0n, []}
    case True{}:
      +asb = K1.k1assemble_p(em_st(m), pool, rpool)
      K1.k1run_d(K1.kab_ok(asb), K1.kab_why(asb), K1.kab_brep(asb), K1.kab_fk(asb))

def finish_p(+m: EM, +ba: Ty.Brep, +pool: B.Tb<&2, SO.KF>, +rpool: B.Tb<&2, SO.KF>) -> K1.KR:
  finish_go(em_ok(m), m, ba, pool, rpool)

def finish(+m: EM, +ba: Ty.Brep) -> K1.KR:
  finish_p(m, ba, SO.pool_kf([]), SO.pool_kf([]))

def is_cc(+k: Ty.EdgeKind) -> Bool:
  match k:
    case Ty.EK_curve{+c, +d}:
      match c:
        case G.GV_cc{w}: True{}
        case _: False{}
    case Ty.EK_degenerate{}: False{}

def mid_hx(+side: U64, +e: Nat, +k: Ty.EdgeKind, +gs: List<&2, G.GVal>, +a: F64, +b: F64, +g: PX.GV) -> PX.HXG:
  +t = F64.mul(0.5f64, F64.add(a, b))
  +p = EF.ct_p(EF.cert_gs(gs, EF.ev(EF.ek_curve(k), t)))
  +r = PX.gv_add(g, p)
  PX.HXG{[PX.HX{side, e, t, p, PX.vi_i(r), PX.no_face()}], PX.vi_g(r)}

def cc_ang(+a: F64, +b: F64) -> F64:
  F64.mul(4.0f64, F64.sub(S.fatan2(b, 1.0f64), S.fatan2(a, 1.0f64)))

def mid_if(n: Nat, big: Bool, +side: U64, +e: Nat, +k: Ty.EdgeKind, +gs: List<&2, G.GVal>, +a: F64, +b: F64, +g: PX.GV, +acc: List<&2, PX.HX>) -> PX.HXG:
  match n:
    case 0n: PX.HXG{acc, g}
    case 1n+(+j):
      match big:
        case False{}: PX.HXG{acc, g}
        case True{}:
          +t = F64.mul(0.5f64, F64.add(a, b))
          +m = mid_hx(side, e, k, gs, a, b, g)
          +l = mid_if(j, F64.is_le(2.9f64, cc_ang(a, t)), side, e, k, gs, a, t, PX.hxg_g(m), List.append(&2, PX.HX, PX.hxg_hs(m), acc))
          mid_if(j, F64.is_le(2.9f64, cc_ang(t, b)), side, e, k, gs, t, b, PX.hxg_g(l), PX.hxg_hs(l))

def mids_go(bs: List<&2, PX.BP>, +side: U64, +e: Nat, +k: Ty.EdgeKind, +gs: List<&2, G.GVal>, +prev: F64, +pp: V.Point, +g: PX.GV,
    +acc: List<&2, PX.HX>) -> PX.HXG:
  match bs:
    case []: PX.HXG{acc, g}
    case +h <> +t:
      +q = PX.gv_pt(g, PX.bp_v(h))
      +big = Bool.and(F64.is_le(2.9f64, cc_ang(prev, PX.bp_s(h))), Bool.not(Bool.and(PX.peq(EF.ev(EF.ek_curve(k), prev), pp), PX.peq(EF.ev(EF.ek_curve(k), PX.bp_s(h)), q))))
      +m = mid_if(4n, big, side, e, k, gs, prev, PX.bp_s(h), g, acc)
      mids_go(t, side, e, k, gs, PX.bp_s(h), q, PX.hxg_g(m), PX.hxg_hs(m))

def edge_mids(+side: U64, +b: FB.KB, +e: Nat, +hs: List<&2, PX.HX>, +g: PX.GV, +vmap: List<&2, Nat>, +acc: List<&2, PX.HX>) -> PX.HXG:
  +ed = FB.edge_at(b, e)
  +k = Ty.ed_kind(ed)
  +mid = PX.dedup_bp(PX.bp_sort(edge_bks(hs, side, e)))
  +go = is_cc(k)
  +i0 = L.nth_n(vmap, Ty.hv_idx(Ty.ed_v0(ed)))
  +i1 = L.nth_n(vmap, Ty.hv_idx(Ty.ed_v1(ed)))
  +bs = List.append(&2, PX.BP, mid, [PX.BP{EF.ek_hi(k), i1, PX.gv_pt(g, i1)}])
  mids_go(Bool.pick(List<&2, PX.BP>, go, bs, []), side, e, k, PX.surfs_of(FB.edge_faces(b, e), b), EF.ek_lo(k), PX.gv_pt(g, i0), g, acc)

def arc_mids(es: List<&2, Nat>, +side: U64, +b: FB.KB, +hs: List<&2, PX.HX>, +g: PX.GV, +vmap: List<&2, Nat>, +acc: List<&2, PX.HX>) -> PX.HXG:
  match es:
    case []: PX.HXG{acc, g}
    case +e <> +t:
      +r = edge_mids(side, b, e, hs, g, vmap, acc)
      arc_mids(t, side, b, hs, PX.hxg_g(r), vmap, PX.hxg_hs(r))

def gbrun_fin(ok: Bool, +why: U64, +op: U64, +ra: Ty.Brep, +rb: Ty.Brep, +ba: FB.KB, +bb: FB.KB, +va: PX.VM, +vb: PX.VM,
    +hs2: List<&2, PX.HX>, +cr: PX.CR, +cps: List<&2, CO.CP>, +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>) -> K1.KR:
  match ok:
    case False{}: K1.KR{False{}, why, ra, 0n, 0n, 0n, 0n, []}
    case True{}:
      +hs3 = PX.chain_hits(PX.cr_chs(cr), ba, bb, PX.cr_g(cr), hs2)
      +m0 = arc_mids(L.nat_range(FB.nedges(ba)), 0u64, ba, hs3, PX.cr_g(cr), PX.vm_mp(va), [])
      +m1 = arc_mids(L.nat_range(FB.nedges(bb)), 1u64, bb, hs3, PX.hxg_g(m0), PX.vm_mp(vb), PX.hxg_hs(m0))
      +cr2 = {PX.CR{PX.cr_chs(cr), PX.hxg_g(m1), PX.cr_ok(cr), PX.cr_why(cr)} : PX.CR}
      finish_p(run_emit_f(op, ba, bb, PX.vm_mp(va), PX.vm_mp(vb), List.append(&2, PX.HX, hs3, PX.hxg_hs(m1)), PX.cr_chs(cr2), PX.cr_g(cr2), cps, fda, fdb), ra,
        SO.pool_kf(List.append(&2, SO.KF, SO.kfs_of(ra, fda), SO.kfs_of(rb, fdb))),
        SO.pool_kf(List.append(&2, SO.KF, SO.rkfs_of(ra, fda), SO.rkfs_of(rb, fdb))))

def gbrun_ch(none: Bool, +hok: Bool, +hwhy: U64, +cok: Bool, +op: U64, +ra: Ty.Brep, +rb: Ty.Brep, +ba: FB.KB, +bb: FB.KB,
    +va: PX.VM, +vb: PX.VM, +hs2: List<&2, PX.HX>, +g: PX.GV, +cps: List<&2, CO.CP>, +fda: List<&2, SO.Fd>,
    +fdb: List<&2, SO.Fd>) -> K1.KR:
  match none:
    case True{}: K1.KR{False{}, Bool.pick(U64, hok, Bool.pick(U64, cok, 98u64, 97u64), hwhy), ra, 0n, 0n, 0n, 0n, []}
    case False{}:
      +cr = PX.part_chains(op, ba, bb, PX.all_chains(hs2, ba, bb, g))
      +ok = Bool.and(Bool.and(hok, cok), PX.cr_ok(cr))
      +why = Bool.pick(U64, hok, Bool.pick(U64, cok, PX.cr_why(cr), 97u64), hwhy)
      gbrun_fin(ok, why, op, ra, rb, ba, bb, va, vb, hs2, cr, cps, fda, fdb)

def bb_iv3(+x: FB.BB) -> List<&2, I.I>:
  FB.BB{+x0, +x1, +y0, +y1, +z0, +z1} = x
  [I.I{x0, x1}, I.I{y0, y1}, I.I{z0, z1}]

def hx_clear_bbs_zz(bs: List<&2, FB.BB>, zz: Bool, +w: G.Helicoid, +z0: F64, +z1: F64) -> Bool:
  match bs:
    case []: zz
    case +h <> +t:
      match zz:
        case False{}: False{}
        case True{}: hx_clear_bbs_zz(t, HX.hx_shell_clear_bx(w, z0, z1, bb_iv3(h)), w, z0, z1)

def hx_clear_fa(s: S.SF, +b: FB.KB, +fi: Nat, +obs: List<&2, FB.BB>) -> Bool:
  match s:
    case S.SF_hx{gw}:
      +w = S.ghx(gw)
      +zs = HX.hx_zspan(w, FB.kb_f(b, fi), FB.kb_x(b))
      hx_clear_bbs_zz(obs, True{}, w, V.v2_x(zs), V.v2_y(zs))
    case _: True{}

def hx_clear_fs_zz(fs: List<&2, Nat>, zz: Bool, +b: FB.KB, +obs: List<&2, FB.BB>) -> Bool:
  match fs:
    case []: zz
    case +h <> +t:
      match zz:
        case False{}: False{}
        case True{}: hx_clear_fs_zz(t, hx_clear_fa(S.sf_of(FB.face_surf(b, h)), b, h, obs), b, obs)

def has_hx_zz(fs: List<&2, Nat>, zz: Bool, +b: FB.KB) -> Bool:
  match fs:
    case []: zz
    case +h <> +t:
      match zz:
        case True{}: True{}
        case False{}: has_hx_zz(t, S.is_hx(S.sf_of(FB.face_surf(b, h))), b)

def hx_clear_side(has: Bool, +b: FB.KB, +ob: FB.KB) -> Bool:
  match has:
    case False{}: True{}
    case True{}: hx_clear_fs_zz(L.nat_range(FB.nfaces(b)), True{}, b, face_bbs(L.nat_range(FB.nfaces(ob)), ob))

def hx_clear_both(ok_a: Bool, +ba: FB.KB, +bb: FB.KB) -> Bool:
  match ok_a:
    case False{}: False{}
    case True{}: hx_clear_side(has_hx_zz(L.nat_range(FB.nfaces(bb)), False{}, bb), bb, ba)

def gbrun_hx(clear: Bool, +strict: Bool, +op: U64, +ra: Ty.Brep, +rb: Ty.Brep, +ba: FB.KB, +bb: FB.KB,
    +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>) -> K1.KR:
  match clear:
    case False{}: K1.KR{False{}, 88u64, ra, 0n, 0n, 0n, 0n, []}
    case True{}:
      +va = PX.add_vs(Ty.brep_vs(ra), PX.gv_empty(), [])
      +vb = PX.add_vs(Ty.brep_vs(rb), PX.vm_g(va), [])
      +hs = PX.all_hits(ba, bb, PX.vm_g(vb))
      +cps = CO.coin_pairs(ba, bb)
      +cx0 = CO.crossings(cps, ba, bb, PX.hs_g(hs))
      +tj = CO.tjunctions(cps, ba, bb, CO.cx_g(cx0))
      +cok = Bool.and(CO.cx_ok(cx0), CO.cx_ok(tj))
      +hs2 = List.append(&2, PX.HX, PX.hs_hs(hs), List.append(&2, PX.HX, CO.cx_hs(cx0), CO.cx_hs(tj)))
      +none = Bool.and(strict, Bool.and(Nat.is_eq(List.length(&2, PX.HX, hs2), 0n), Nat.is_eq(List.length(&2, CO.CP, cps), 0n)))
      gbrun_ch(none, PX.hs_ok(hs), PX.hs_why(hs), cok, op, ra, rb, ba, bb, va, vb, hs2, CO.cx_g(tj), cps, fda, fdb)

def gbrun_go(+strict: Bool, +op: U64, +ra: Ty.Brep, +rb: Ty.Brep, +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>) -> K1.KR:
  +ba = FB.kb_poly(FB.kb_of(ra))
  +bb = FB.kb_poly(FB.kb_of(rb))
  +cl = hx_clear_both(hx_clear_side(has_hx_zz(L.nat_range(FB.nfaces(ba)), False{}, ba), ba, bb), ba, bb)
  gbrun_hx(cl, strict, op, ra, rb, ba, bb, fda, fdb)

def fas_sup(fs: List<&2, Ty.Face>, +ok: Bool) -> Bool:
  match fs:
    case []: ok
    case +h <> +t: fas_sup(t, Bool.and(ok, S.sf_ok(S.sf_of(Ty.fa_surf(h)))))

def gbrun_s(+sup: Bool, +strict: Bool, +op: U64, +ba: Ty.Brep, +bb: Ty.Brep, +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>) -> K1.KR:
  match sup:
    case False{}: K1.KR{False{}, 2u64, ba, 0n, 0n, 0n, 0n, []}
    case True{}: gbrun_go(strict, op, ba, bb, fda, fdb)

def sup_of(+ba: Ty.Brep, +bb: Ty.Brep) -> Bool:
  Bool.and(fas_sup(Ty.brep_fas(ba), True{}), fas_sup(Ty.brep_fas(bb), True{}))

def gbrun_f(+strict: Bool, +op: U64, +ba: Ty.Brep, +bb: Ty.Brep, +fda: List<&2, SO.Fd>, +fdb: List<&2, SO.Fd>) -> K1.KR:
  gbrun_s(sup_of(ba, bb), strict, op, ba, bb, fda, fdb)

def gbrun_kf(sup: Bool, +strict: Bool, +op: U64, +ba: Ty.Brep, +bb: Ty.Brep) -> K1.KR:
  match sup:
    case False{}: K1.KR{False{}, 2u64, ba, 0n, 0n, 0n, 0n, []}
    case True{}: gbrun_go(strict, op, ba, bb, SO.fds_of(ba), SO.fds_of(bb))

def gbrun_k(+strict: Bool, +op: U64, +ba: Ty.Brep, +bb: Ty.Brep) -> K1.KR:
  gbrun_kf(sup_of(ba, bb), strict, op, ba, bb)

def gbrun(+op: U64, +ba: Ty.Brep, +bb: Ty.Brep) -> K1.KR:
  gbrun_k(False{}, op, ba, bb)
