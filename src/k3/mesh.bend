import Base
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c06/iv.bend as I
import ../c07/ivx.bend as X
import ../c07/xs.bend as XS
import ../c07/isect.bend as Y
import ../c07/mem.bend as Mm
import ../c07/im.bend as MI
import ../c07/sol.bend as SO
import ../base/par.bend as B
import fem.bend as F
import ../k1/sf.bend as S
import ./rayp.bend as RP

type LX is Data:
  LX{ ok: Bool, w: U64, ts: List<&2, F64> }

type GR is Data:
  GR{ ox: F64, oy: F64, oz: F64, h: F64, nx: Nat, ny: Nat, nz: Nat }

def lx_ok(+l: LX) -> Bool:
  LX{ok, w, ts} = l
  ok

def lx_w(+l: LX) -> U64:
  LX{ok, w, ts} = l
  w

def w_set(+w: U64, +k: U64, +fi: Nat) -> U64:
  Bool.pick(U64, U64.is_eq(w, 0u64), U64.add(k, U64.mul(8u64, U64.from_nat(Nat.add(fi, 1n)))), w)

def lx_ts(+l: LX) -> List<&2, F64>:
  LX{ok, w, ts} = l
  ts

def pt_t(+s: I.I, +m: U64, +fi: Nat, +acc: LX) -> LX:
  LX{+ok, +w, +ts} = acc
  Bool.pick(LX, U64.is_eq(m, 0u64), LX{ok, w, ts}, Bool.pick(LX, U64.is_eq(m, 1u64), LX{ok, w, I.imid(s) <> ts}, LX{False{}, w_set(w, 1u64, fi), ts}))

def bad_t(+k: U64, +fi: Nat, +acc: LX) -> LX:
  LX{ok, +w, +ts} = acc
  LX{False{}, w_set(w, k, fi), ts}

def hit_t(h: XS.Hit, +fc: Mm.Fc, +im: MI.Im, +fi: Nat, +acc: LX) -> LX:
  match h:
    case XS.H_pt{+s, t, +pb, c}: pt_t(s, Mm.member(fc, pb, im), fi, acc)
    case XS.H_ov{s, t}: bad_t(2u64, fi, acc)
    case XS.H_un{s, t, pb}: bad_t(3u64, fi, acc)
    case XS.H_no{why}: bad_t(4u64, fi, acc)

def hits_t(hs: List<&2, XS.Hit>, +fc: Mm.Fc, +im: MI.Im, +fi: Nat, +acc: LX) -> LX:
  match hs:
    case []: acc
    case +h <> t: hits_t(t, fc, im, fi, hit_t(h, fc, im, fi, acc))

def hx_hit(h: Y.Hx) -> XS.Hit:
  match h:
    case Y.Hx_c{+x}: x
    case Y.Hx_uv{+s, +u, v, +q, +c}: XS.H_pt{s, u, q, c}
    case Y.Hx_un3{+s, +u, v}: XS.H_un{s, u, []}

def hx_hits(hs: List<&2, Y.Hx>) -> List<&2, XS.Hit>:
  match hs:
    case []: []
    case +h <> +t: hx_hit(h) <> hx_hits(t)

def ln_hits(imp: Bool, +g: G.GVal, +dm: G.Dom, +s: G.GVal) -> List<&2, XS.Hit>:
  match imp:
    case True{}: XS.inter_cs(g, dm, s, 40n)
    case False{}: hx_hits(Y.inter_cs_w(g, dm, s, 40n))

def bp_of(g: G.GVal) -> Maybe<&2, G.BezP>:
  match g:
    case G.GV_bp{+w}: Some{w}
    case _: None{}

def fast_or(ok: Bool, +hs: List<&2, XS.Hit>, +f: SO.Fd, +p: V.Point, +d: V.Dir, +len: F64) -> List<&2, XS.Hit>:
  match ok:
    case True{}: hs
    case False{}: ln_hits(XS.gv_xs_is(SO.fd_g(f)), G.GV_ln{G.Ln{p, d}}, G.Dom{0.0f64, len}, SO.fd_g(f))

def rp_fuel(+len: F64) -> Nat:
  U64.to_nat(F64.to_u64(F64.add(F64.mul(0.0f64, len), 4096.0f64)))

def bp_hits(m: Maybe<&2, G.BezP>, +f: SO.Fd, +p: V.Point, +d: V.Dir, +len: F64) -> List<&2, XS.Hit>:
  match m:
    case None{}: ln_hits(XS.gv_xs_is(SO.fd_g(f)), G.GV_ln{G.Ln{p, d}}, G.Dom{0.0f64, len}, SO.fd_g(f))
    case Some{+b}:
      +r = RP.ray_bp(b, p, d, len, rp_fuel(len))
      fast_or(RP.sr_ok(r), RP.sr_hs(r), f, p, d, len)

def face_go(out: Bool, +f: SO.Fd, +p: V.Point, +d: V.Dir, +len: F64, +fi: Nat, +acc: LX) -> LX:
  match out:
    case True{}: acc
    case False{}: hits_t(bp_hits(bp_of(SO.fd_g(f)), f, p, d, len), SO.fd_fc(f), SO.fd_im(f), fi, acc)

def face_t(+f: SO.Fd, +p: V.Point, +d: V.Dir, +len: F64, +sb: List<&2, I.I>, +fi: Nat, +acc: LX) -> LX:
  face_go(X.vdisj(SO.fd_bx(f), sb), f, p, d, len, fi, acc)

def faces_t(fs: List<&2, SO.Fd>, +p: V.Point, +d: V.Dir, +len: F64, +sb: List<&2, I.I>, +fi: Nat, +acc: LX) -> LX:
  match fs:
    case []: acc
    case +f <> t: faces_t(t, p, d, len, sb, Nat.add(fi, 1n), face_t(f, p, d, len, sb, fi, acc))

def fcmp2(+a: F64, +b: F64) -> B.Sgn:
  Bool.pick(B.Sgn, F64.is_lt(a, b), B.Sn{}, Bool.pick(B.Sgn, F64.is_lt(b, a), B.Sp{}, B.Sz{}))

def fcmp(a: F64, b: F64) -> B.Sgn:
  fcmp2(a, b)

def so_f(s: B.So<&2, F64>) -> List<&2, F64>:
  B.So{ok, xs} = s
  xs

def seg_xs(+fs: List<&2, SO.Fd>, +p: V.Point, +d: V.Dir, +len: F64) -> LX:
  +sb = SO.seg_box(p, d, len)
  +r = faces_t(fs, p, d, len, sb, 0n, LX{True{}, 0u64, []})
  LX{lx_ok(r), lx_w(r), so_f(B.msort(~F64, ~fcmp, lx_ts(r)))}

def below_zz(ts: List<&2, F64>, done: Bool, +t: F64, +n: Nat) -> Nat:
  match ts:
    case []: n
    case +x <> r:
      match done:
        case True{}: n
        case False{}:
          +lt = F64.is_lt(x, t)
          below_zz(r, Bool.not(lt), t, Bool.pick(Nat, lt, Nat.add(n, 1n), n))

def below(ts: List<&2, F64>, +t: F64, +n: Nat) -> Nat:
  below_zz(ts, False{}, t, n)

def nat_f(+n: Nat) -> F64:
  U64.to_f64(U64.from_nat(n))

def line_signs(i: Nat, +n: Nat, +h: F64, +ts: List<&2, F64>) -> List<&2, Bool>:
  match i:
    case 0n: []
    case 1n+(+j):
      +t = F64.mul(h, nat_f(Nat.sub(Nat.sub(n, 1n), j)))
      Nat.is_eq(Nat.mod(below(ts, t, 0n), 2n), 1n) <> line_signs(j, n, h, ts)

type GS is Data:
  GS{ ok: Bool, w: U64, s: List<&2, Bool> }

def xdir() -> V.Dir:
  V.Dr{1.0f64, 0.0f64, 0.0f64}

type LN is Data:
  LN{ p: V.Point, n: Nat, h: F64 }

type FX is Data:
  FX{ fs: List<&2, SO.Fd> }

def line_f(c: FX, l: LN) -> GS:
  FX{+fs} = c
  LN{+p, +n, +h} = l
  +r = seg_xs(fs, p, xdir(), F64.mul(h, nat_f(n)))
  GS{lx_ok(r), lx_w(r), line_signs(n, n, h, lx_ts(r))}

def gs_join(+x: GS, +y: GS) -> GS:
  GS{+ok, +w, +s} = x
  GS{+ok2, +w2, +s2} = y
  GS{Bool.and(ok, ok2), Bool.pick(U64, U64.is_eq(w, 0u64), w2, w), List.append(&2, Bool, s, s2)}

def gs_cat(xs: List<&2, GS>) -> GS:
  match xs:
    case []: GS{True{}, 0u64, []}
    case +x <> t: gs_join(x, gs_cat(t))

def ln_j(j: Nat, +x0: F64, +y0: F64, +z: F64, +h: F64, +n: Nat, +acc: List<&2, LN>) -> List<&2, LN>:
  match j:
    case 0n: acc
    case 1n+(+m): ln_j(m, x0, y0, z, h, n, LN{V.Pt{x0, F64.add(y0, F64.mul(h, nat_f(m))), z}, n, h} <> acc)

def ln_k(k: Nat, +x0: F64, +y0: F64, +z0: F64, +h: F64, +n: Nat, +nj: Nat, +acc: List<&2, LN>) -> List<&2, LN>:
  match k:
    case 0n: acc
    case 1n+(+m): ln_k(m, x0, y0, z0, h, n, nj, ln_j(nj, x0, y0, F64.add(z0, F64.mul(h, nat_f(m))), h, n, acc))

def rows(+fs: List<&2, SO.Fd>, +x0: F64, +y0: F64, +z0: F64, +h: F64, +n: Nat, +nj: Nat, +nk: Nat) -> GS:
  gs_cat(B.pmap_g(~LN, ~FX, ~GS, ~line_f, 4, FX{fs}, ln_k(nk, x0, y0, z0, h, n, nj, [])))

def signs_a(+fs: List<&2, SO.Fd>, +gr: GR) -> GS:
  GR{+ox, +oy, +oz, +h, +nx, +ny, +nz} = gr
  rows(fs, ox, oy, oz, h, nx, ny, nz)

def signs_b(+fs: List<&2, SO.Fd>, +gr: GR) -> GS:
  GR{+ox, +oy, +oz, +h, +nx, +ny, +nz} = gr
  +hh = F64.mul(0.5f64, h)
  rows(fs, F64.add(ox, hh), F64.add(oy, hh), F64.add(oz, hh), h, Nat.sub(nx, 1n), Nat.sub(ny, 1n), Nat.sub(nz, 1n))

def ceil_n(+x: F64) -> Nat:
  U64.to_nat(F64.to_u64(F64.add(F64.max(0.0f64, x), 0.999999f64)))

def grid_k(+bb: List<&2, I.I>, +h: F64, +k: F64) -> GR:
  +lx = X.vn(bb, 0n)
  +ly = X.vn(bb, 1n)
  +lz = X.vn(bb, 2n)
  +ox = F64.sub(I.i_lo(lx), F64.mul(h, F64.add(1.6180339887498949f64, F64.mul(k, 0.3183098861837907f64))))
  +oy = F64.sub(I.i_lo(ly), F64.mul(h, F64.add(1.4142135623730951f64, F64.mul(k, 0.5772156649015329f64))))
  +oz = F64.sub(I.i_lo(lz), F64.mul(h, F64.add(1.7320508075688772f64, F64.mul(k, 0.2614972128476428f64))))
  GR{ox, oy, oz, h, Nat.add(ceil_n(F64.div(F64.sub(I.i_hi(lx), ox), h)), 2n), Nat.add(ceil_n(F64.div(F64.sub(I.i_hi(ly), oy), h)), 2n),
    Nat.add(ceil_n(F64.div(F64.sub(I.i_hi(lz), oz), h)), 2n)}

def grid_of(+bb: List<&2, I.I>, +h: F64) -> GR:
  grid_k(bb, h, 0.0f64)

def n_in(xs: List<&2, Bool>, +n: Nat) -> Nat:
  match xs:
    case []: n
    case +x <> t: n_in(t, Bool.pick(Nat, x, Nat.add(n, 1n), n))

type GD is Data:
  GD{ gr: GR, na: Nat, nb: Nat, sg: B.Tb<&2, Bool> }

def gr_nx(+g: GR) -> Nat:
  GR{ox, oy, oz, h, nx, ny, nz} = g
  nx

def gr_ny(+g: GR) -> Nat:
  GR{ox, oy, oz, h, nx, ny, nz} = g
  ny

def gr_nz(+g: GR) -> Nat:
  GR{ox, oy, oz, h, nx, ny, nz} = g
  nz

def gr_h(+g: GR) -> F64:
  GR{ox, oy, oz, h, nx, ny, nz} = g
  h

def gd_of(+gr: GR, +sa: List<&2, Bool>, +sb: List<&2, Bool>) -> GD:
  +na = Nat.mul(gr_nx(gr), Nat.mul(gr_ny(gr), gr_nz(gr)))
  +nb = Nat.mul(Nat.sub(gr_nx(gr), 1n), Nat.mul(Nat.sub(gr_ny(gr), 1n), Nat.sub(gr_nz(gr), 1n)))
  GD{gr, na, nb, B.tb_of(Bool, List.append(&2, Bool, sa, sb), False{})}

def gd_gr(+g: GD) -> GR:
  GD{gr, na, nb, sg} = g
  gr

def gd_na(+g: GD) -> Nat:
  GD{gr, na, nb, sg} = g
  na

def gd_in(+g: GD, +v: Nat) -> Bool:
  GD{gr, na, nb, +sg} = g
  B.tb_get(Bool, sg, U32.from_nat(v))

def ida(+g: GR, +i: Nat, +j: Nat, +k: Nat) -> Nat:
  Nat.add(i, Nat.mul(gr_nx(g), Nat.add(j, Nat.mul(gr_ny(g), k))))

def idb(+gd: GD, +i: Nat, +j: Nat, +k: Nat) -> Nat:
  +g = gd_gr(gd)
  Nat.add(gd_na(gd), Nat.add(i, Nat.mul(Nat.sub(gr_nx(g), 1n), Nat.add(j, Nat.mul(Nat.sub(gr_ny(g), 1n), k)))))

def vpos_g(+g: GR, +na: Nat, +v: Nat) -> V.Point:
  GR{+ox, +oy, +oz, +h, +nx, +ny, +nz} = g
  +isb = Nat.is_le(na, v)
  +w = Bool.pick(Nat, isb, Nat.sub(v, na), v)
  +mx = Bool.pick(Nat, isb, Nat.sub(nx, 1n), nx)
  +my = Bool.pick(Nat, isb, Nat.sub(ny, 1n), ny)
  +off = Bool.pick(F64, isb, F64.mul(0.5f64, h), 0.0f64)
  +i = Nat.mod(w, mx)
  +j = Nat.mod(Nat.div(w, mx), my)
  +k = Nat.div(w, Nat.mul(mx, my))
  V.Pt{F64.add(F64.add(ox, off), F64.mul(h, nat_f(i))), F64.add(F64.add(oy, off), F64.mul(h, nat_f(j))), F64.add(F64.add(oz, off), F64.mul(h, nat_f(k)))}

def vpos(+gd: GD, +v: Nat) -> V.Point:
  vpos_g(gd_gr(gd), gd_na(gd), v)

type EG is Data:
  EG{ a: Nat, b: Nat, red: Bool }

def eg_if(+gd: GD, +a: Nat, +b: Nat, +red: Bool, +acc: List<&2, EG>) -> List<&2, EG>:
  Bool.pick(List<&2, EG>, Bool.xor(gd_in(gd, a), gd_in(gd, b)), EG{a, b, red} <> acc, acc)

def a_edges(+gd: GD, +i: Nat, +j: Nat, +k: Nat, +acc: List<&2, EG>) -> List<&2, EG>:
  +g = gd_gr(gd)
  +a = ida(g, i, j, k)
  +x = Bool.pick(List<&2, EG>, Nat.is_lt(Nat.add(i, 1n), gr_nx(g)), eg_if(gd, a, ida(g, Nat.add(i, 1n), j, k), False{}, acc), acc)
  +y = Bool.pick(List<&2, EG>, Nat.is_lt(Nat.add(j, 1n), gr_ny(g)), eg_if(gd, a, ida(g, i, Nat.add(j, 1n), k), False{}, x), x)
  Bool.pick(List<&2, EG>, Nat.is_lt(Nat.add(k, 1n), gr_nz(g)), eg_if(gd, a, ida(g, i, j, Nat.add(k, 1n)), False{}, y), y)

def b_reds(+gd: GD, +b: Nat, +i: Nat, +j: Nat, +k: Nat, +acc: List<&2, EG>) -> List<&2, EG>:
  +g = gd_gr(gd)
  +i1 = Nat.add(i, 1n)
  +j1 = Nat.add(j, 1n)
  +k1 = Nat.add(k, 1n)
  eg_if(gd, ida(g, i, j, k), b, True{}, eg_if(gd, ida(g, i1, j, k), b, True{}, eg_if(gd, ida(g, i, j1, k), b, True{},
    eg_if(gd, ida(g, i1, j1, k), b, True{}, eg_if(gd, ida(g, i, j, k1), b, True{}, eg_if(gd, ida(g, i1, j, k1), b, True{},
      eg_if(gd, ida(g, i, j1, k1), b, True{}, eg_if(gd, ida(g, i1, j1, k1), b, True{}, acc))))))))

def b_edges(+gd: GD, +i: Nat, +j: Nat, +k: Nat, +acc: List<&2, EG>) -> List<&2, EG>:
  +g = gd_gr(gd)
  +b = idb(gd, i, j, k)
  +r = b_reds(gd, b, i, j, k, acc)
  +x = Bool.pick(List<&2, EG>, Nat.is_lt(Nat.add(i, 2n), gr_nx(g)), eg_if(gd, b, idb(gd, Nat.add(i, 1n), j, k), False{}, r), r)
  +y = Bool.pick(List<&2, EG>, Nat.is_lt(Nat.add(j, 2n), gr_ny(g)), eg_if(gd, b, idb(gd, i, Nat.add(j, 1n), k), False{}, x), x)
  Bool.pick(List<&2, EG>, Nat.is_lt(Nat.add(k, 2n), gr_nz(g)), eg_if(gd, b, idb(gd, i, j, Nat.add(k, 1n)), False{}, y), y)

def ab_edges(ab: Bool, +gd: GD, +i: Nat, +j: Nat, +k: Nat, +acc: List<&2, EG>) -> List<&2, EG>:
  match ab:
    case True{}: a_edges(gd, i, j, k, acc)
    case False{}: b_edges(gd, i, j, k, acc)

def loop_i(n: Nat, +ab: Bool, +gd: GD, +j: Nat, +k: Nat, +acc: List<&2, EG>) -> List<&2, EG>:
  match n:
    case 0n: acc
    case 1n+(+i): loop_i(i, ab, gd, j, k, ab_edges(ab, gd, i, j, k, acc))

def loop_j(n: Nat, +ni: Nat, +ab: Bool, +gd: GD, +k: Nat, +acc: List<&2, EG>) -> List<&2, EG>:
  match n:
    case 0n: acc
    case 1n+(+j): loop_j(j, ni, ab, gd, k, loop_i(ni, ab, gd, j, k, acc))

def loop_k(n: Nat, +ni: Nat, +nj: Nat, +ab: Bool, +gd: GD, +acc: List<&2, EG>) -> List<&2, EG>:
  match n:
    case 0n: acc
    case 1n+(+k): loop_k(k, ni, nj, ab, gd, loop_j(nj, ni, ab, gd, k, acc))

def cross_edges(+gd: GD) -> List<&2, EG>:
  +g = gd_gr(gd)
  loop_k(Nat.sub(gr_nz(g), 1n), Nat.sub(gr_nx(g), 1n), Nat.sub(gr_ny(g), 1n), False{}, gd,
    loop_k(gr_nz(g), gr_nx(g), gr_ny(g), True{}, gd, []))

type CT is Data:
  CT{ key: Nat, a: Nat, b: Nat, p: V.Point, f: F64, len: F64, red: Bool, ok: Bool }

def psub(+p: V.Point, +q: V.Point) -> V.Dir:
  V.Dr{F64.sub(V.pt_x(p), V.pt_x(q)), F64.sub(V.pt_y(p), V.pt_y(q)), F64.sub(V.pt_z(p), V.pt_z(q))}

def dlen(+d: V.Dir) -> F64:
  F64.sqrt(F64.add(F64.add(F64.mul(V.dr_x(d), V.dr_x(d)), F64.mul(V.dr_y(d), V.dr_y(d))), F64.mul(V.dr_z(d), V.dr_z(d))))

def dsc(+k: F64, +d: V.Dir) -> V.Dir:
  V.Dr{F64.mul(k, V.dr_x(d)), F64.mul(k, V.dr_y(d)), F64.mul(k, V.dr_z(d))}

def padd(+p: V.Point, +d: V.Dir) -> V.Point:
  V.Pt{F64.add(V.pt_x(p), V.dr_x(d)), F64.add(V.pt_y(p), V.dr_y(d)), F64.add(V.pt_z(p), V.dr_z(d))}

def hd0(xs: List<&2, F64>, +d: F64) -> F64:
  match xs:
    case []: d
    case +x <> t: x

def ekey(+nv: Nat, +a: Nat, +b: Nat) -> Nat:
  Nat.add(Nat.mul(nv, Nat.min(a, b)), Nat.max(a, b))

def cut_lx(+l: LX, +nv: Nat, +a: Nat, +b: Nat, +p: V.Point, +u: V.Dir, +len: F64, +red: Bool) -> CT:
  +ok = Bool.and(lx_ok(l), Bool.not(Nat.is_eq(List.length(&2, F64, lx_ts(l)), 0n)))
  +t = Bool.pick(F64, ok, hd0(lx_ts(l), F64.mul(0.5f64, len)), F64.mul(0.5f64, len))
  CT{ekey(nv, a, b), a, b, padd(p, dsc(t, u)), F64.div(t, len), len, red, ok}

def cut_of(+fs: List<&2, SO.Fd>, +gd: GD, +nv: Nat, e: EG) -> CT:
  EG{+a, +b, +red} = e
  +p = vpos(gd, a)
  +d = psub(vpos(gd, b), p)
  +len = dlen(d)
  +u = dsc(F64.div(1.0f64, len), d)
  cut_lx(seg_xs(fs, p, u, len), nv, a, b, p, u, len, red)

type CX is Data:
  CX{ fs: List<&2, SO.Fd>, gd: GD, nv: Nat }

def cut_cx(c: CX, e: EG) -> CT:
  CX{+fs, +gd, +nv} = c
  cut_of(fs, gd, nv, e)

def cuts_of(+es: List<&2, EG>, +fs: List<&2, SO.Fd>, +gd: GD, +nv: Nat) -> List<&2, CT>:
  B.pmap_g(~EG, ~CX, ~CT, ~cut_cx, 4, CX{fs, gd, nv}, es)

type SC is Data:
  SC{ v: Nat, d: F64, p: V.Point }

def alpha(+red: Bool) -> F64:
  Bool.pick(F64, red, 0.41189f64, 0.24999f64)

def cands(cs: List<&2, CT>, +acc: List<&2, SC>) -> List<&2, SC>:
  match cs:
    case []: acc
    case +c <> t:
      CT{k, +a, +b, +p, +f, +len, +red, ok} = c
      +al = alpha(red)
      +s1 = Bool.pick(List<&2, SC>, F64.is_lt(f, al), SC{a, F64.mul(f, len), p} <> acc, acc)
      cands(t, Bool.pick(List<&2, SC>, F64.is_lt(F64.sub(1.0f64, f), al), SC{b, F64.mul(F64.sub(1.0f64, f), len), p} <> s1, s1))

def sc_cmp2(+a: SC, +b: SC) -> B.Sgn:
  SC{+av, +ad, ap} = a
  SC{+bv, +bd, bp} = b
  Bool.pick(B.Sgn, Nat.is_lt(av, bv), B.Sn{}, Bool.pick(B.Sgn, Nat.is_lt(bv, av), B.Sp{}, fcmp2(ad, bd)))

def sc_cmp(a: SC, b: SC) -> B.Sgn:
  sc_cmp2(a, b)

def so_sc(s: B.So<&2, SC>) -> List<&2, SC>:
  B.So{ok, xs} = s
  xs

def sc_v(+s: SC) -> Nat:
  SC{v, d, p} = s
  v

def firsts(xs: List<&2, SC>, +prev: Nat, +first: Bool) -> List<&2, SC>:
  match xs:
    case []: []
    case +x <> t:
      +v = sc_v(x)
      +rest = firsts(t, v, False{})
      Bool.pick(List<&2, SC>, Bool.or(first, Bool.not(Nat.is_eq(v, prev))), x <> rest, rest)

def snaps(+cs: List<&2, CT>) -> List<&2, SC>:
  firsts(so_sc(B.msort(~SC, ~sc_cmp, cands(cs, []))), 0n, True{})

def lab_l(xs: List<&2, Bool>) -> List<&2, U32>:
  match xs:
    case []: []
    case +x <> t: Bool.pick(U32, x, 1, 0) <> lab_l(t)

def pos_l(n: Nat, +gd: GD, +acc: List<&2, V.Point>) -> List<&2, V.Point>:
  match n:
    case 0n: acc
    case 1n+(+m): pos_l(m, gd, vpos(gd, m) <> acc)

def sc_p(+s: SC) -> V.Point:
  SC{v, d, p} = s
  p

def snap_lab(ss: List<&2, SC>, +t: B.Tb<&2, U32>) -> B.Tb<&2, U32>:
  match ss:
    case []: t
    case +x <> r: snap_lab(r, B.tb_set(U32, t, U32.from_nat(sc_v(x)), 2))

def snap_pos(ss: List<&2, SC>, +t: B.Tb<&2, V.Point>) -> B.Tb<&2, V.Point>:
  match ss:
    case []: t
    case +x <> r: snap_pos(r, B.tb_set(V.Point, t, U32.from_nat(sc_v(x)), sc_p(x)))

def ct_a(+c: CT) -> Nat:
  CT{k, a, b, p, f, len, red, ok} = c
  a

def ct_b(+c: CT) -> Nat:
  CT{k, a, b, p, f, len, red, ok} = c
  b

def ct_p(+c: CT) -> V.Point:
  CT{k, a, b, p, f, len, red, ok} = c
  p

def ct_ok(+c: CT) -> Bool:
  CT{k, a, b, p, f, len, red, ok} = c
  ok

def cts_ok_zz(cs: List<&2, CT>, zz: Bool) -> Bool:
  match cs:
    case []: zz
    case +c <> t:
      match zz:
        case False{}: False{}
        case True{}: cts_ok_zz(t, ct_ok(c))

def cts_ok(cs: List<&2, CT>) -> Bool:
  cts_ok_zz(cs, True{})

def lab(+lt: B.Tb<&2, U32>, +v: Nat) -> U32:
  B.tb_get(U32, lt, U32.from_nat(v))

def live(cs: List<&2, CT>, +lt: B.Tb<&2, U32>) -> List<&2, CT>:
  match cs:
    case []: []
    case +c <> t:
      +rest = live(t, lt)
      Bool.pick(List<&2, CT>, Bool.or(U32.is_eq(lab(lt, ct_a(c)), 2), U32.is_eq(lab(lt, ct_b(c)), 2)), rest, c <> rest)

def slot(+gd: GD, +a: Nat, +b: Nat) -> Nat:
  +lo = Nat.min(a, b)
  +hi = Nat.max(a, b)
  +na = gd_na(gd)
  +g = gd_gr(gd)
  +nx = gr_nx(g)
  +ny = gr_ny(g)
  +isb = Nat.is_le(na, lo)
  +red = Bool.and(Nat.is_lt(lo, na), Nat.is_le(na, hi))
  +w = Nat.sub(hi, na)
  +mx = Nat.sub(nx, 1n)
  +my = Nat.sub(ny, 1n)
  +ci = Nat.sub(Nat.mod(lo, nx), Nat.mod(w, mx))
  +cj = Nat.sub(Nat.mod(Nat.div(lo, nx), ny), Nat.mod(Nat.div(w, mx), my))
  +ck = Nat.sub(Nat.div(lo, Nat.mul(nx, ny)), Nat.div(w, Nat.mul(mx, my)))
  +c = Nat.add(ci, Nat.add(Nat.mul(2n, cj), Nat.mul(4n, ck)))
  +d = Nat.sub(hi, lo)
  +ry = Bool.pick(Nat, isb, mx, nx)
  +ax = Bool.pick(Nat, Nat.is_eq(d, 1n), 0n, Bool.pick(Nat, Nat.is_eq(d, ry), 1n, 2n))
  Bool.pick(Nat, red, Nat.add(Nat.mul(11n, hi), Nat.add(3n, c)), Nat.add(Nat.mul(11n, lo), ax))

def cut_tb(cs: List<&2, CT>, +gd: GD, +id: Nat, +t: B.Tb<&2, U32>) -> B.Tb<&2, U32>:
  match cs:
    case []: t
    case +c <> r: cut_tb(r, gd, Nat.add(id, 1n), B.tb_set(U32, t, U32.from_nat(slot(gd, ct_a(c), ct_b(c))), U32.from_nat(id)))

def ct_ps(cs: List<&2, CT>) -> List<&2, V.Point>:
  match cs:
    case []: []
    case +c <> t: ct_p(c) <> ct_ps(t)

type T4 is Data:
  T4{ a: Nat, b: Nat, c: Nat, d: Nat }

type MS is Data:
  MS{ gd: GD, lt: B.Tb<&2, U32>, ct: B.Tb<&2, U32>, pt: B.Tb<&2, V.Point>, fs: List<&2, SO.Fd>, span: F64 }

def ms_gd(+m: MS) -> GD:
  MS{gd, lt, ct, pt, fs, span} = m
  gd

def ms_lt(+m: MS) -> B.Tb<&2, U32>:
  MS{gd, lt, ct, pt, fs, span} = m
  lt

def ms_pt(+m: MS) -> B.Tb<&2, V.Point>:
  MS{gd, lt, ct, pt, fs, span} = m
  pt

def cn(+m: MS, +a: Nat, +b: Nat) -> Nat:
  MS{+gd, lt, +ct, pt, fs, span} = m
  U32.to_nat(B.tb_get(U32, ct, U32.from_nat(slot(gd, a, b))))

type P3 is Data:
  P3{ i: List<&2, Nat>, z: List<&2, Nat>, o: List<&2, Nat> }

def p3_add(+p: P3, +l: U32, +v: Nat) -> P3:
  P3{+i, +z, +o} = p
  Bool.pick(P3, U32.is_eq(l, 1), P3{v <> i, z, o}, Bool.pick(P3, U32.is_eq(l, 2), P3{i, v <> z, o}, P3{i, z, v <> o}))

def l0(xs: List<&2, Nat>, +d: Nat) -> Nat:
  match xs:
    case []: d
    case +x <> t: x

def l1(xs: List<&2, Nat>, +d: Nat) -> Nat:
  match xs:
    case []: d
    case +x <> t: l0(t, d)

def mn4(+a: Nat, +b: Nat, +c: Nat, +d: Nat) -> Nat:
  Nat.min(Nat.min(a, b), Nat.min(c, d))

def pyr(+q0: Nat, +q1: Nat, +q2: Nat, +q3: Nat, +p: Nat, +acc: List<&2, T4>) -> List<&2, T4>:
  +mn = mn4(q0, q1, q2, q3)
  Bool.pick(List<&2, T4>, Bool.or(Nat.is_eq(mn, q0), Nat.is_eq(mn, q2)), T4{q0, q1, q2, p} <> T4{q0, q2, q3, p} <> acc,
    T4{q1, q2, q3, p} <> T4{q1, q3, q0, p} <> acc)

def pr_b(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +f: Nat, +acc: List<&2, T4>) -> List<&2, T4>:
  Bool.pick(List<&2, T4>, Nat.is_lt(Nat.min(b, f), Nat.min(c, e)), T4{a, b, c, f} <> T4{a, b, f, e} <> T4{a, e, f, d} <> acc,
    T4{a, b, c, e} <> T4{a, e, c, f} <> T4{a, e, f, d} <> acc)

def pr_a(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +f: Nat, +acc: List<&2, T4>) -> List<&2, T4>:
  Bool.pick(List<&2, T4>, Nat.is_lt(d, a), pr_b(d, e, f, a, b, c, acc), pr_b(a, b, c, d, e, f, acc))

def mn6n(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +f: Nat) -> Nat:
  Nat.min(Nat.min(Nat.min(a, b), Nat.min(c, d)), Nat.min(e, f))

def prism(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +f: Nat, +acc: List<&2, T4>) -> List<&2, T4>:
  +mn = mn6n(a, b, c, d, e, f)
  Bool.pick(List<&2, T4>, Bool.or(Nat.is_eq(mn, a), Nat.is_eq(mn, d)), pr_a(a, b, c, d, e, f, acc),
    Bool.pick(List<&2, T4>, Bool.or(Nat.is_eq(mn, b), Nat.is_eq(mn, e)), pr_a(b, c, a, e, f, d, acc), pr_a(c, a, b, f, d, e, acc)))

def ctr(+m: MS, +t: T4) -> V.Point:
  T4{+a, +b, +c, +d} = t
  +pt = ms_pt(m)
  +pa = B.tb_get(V.Point, pt, U32.from_nat(a))
  +pb = B.tb_get(V.Point, pt, U32.from_nat(b))
  +pc = B.tb_get(V.Point, pt, U32.from_nat(c))
  +pd = B.tb_get(V.Point, pt, U32.from_nat(d))
  V.Pt{F64.mul(0.25f64, F64.add(F64.add(V.pt_x(pa), V.pt_x(pb)), F64.add(V.pt_x(pc), V.pt_x(pd)))),
    F64.mul(0.25f64, F64.add(F64.add(V.pt_y(pa), V.pt_y(pb)), F64.add(V.pt_y(pc), V.pt_y(pd)))),
    F64.mul(0.25f64, F64.add(F64.add(V.pt_z(pa), V.pt_z(pb)), F64.add(V.pt_z(pc), V.pt_z(pd))))}

def odd_n(+n: Nat) -> Bool:
  Nat.is_eq(Nat.mod(n, 2n), 1n)

def inside_pt(+m: MS, +p: V.Point) -> Bool:
  MS{gd, lt, ct, pt, +fs, +span} = m
  odd_n(List.length(&2, F64, lx_ts(seg_xs(fs, p, xdir(), span))))

def all_z(c: Bool, +m: MS, +tt: T4, +acc: List<&2, T4>) -> List<&2, T4>:
  match c:
    case True{}: Bool.pick(List<&2, T4>, inside_pt(m, ctr(m, tt)), tt <> acc, acc)
    case False{}: acc

def st_none(zs: List<&2, Nat>, +m: MS, +tt: T4, +acc: List<&2, T4>) -> List<&2, T4>:
  all_z(Nat.is_eq(List.length(&2, Nat, zs), 4n), m, tt, acc)

def one_3(r2: List<&2, Nat>, +m1: Nat, +o1: Nat, +o2: Nat, +zs: List<&2, Nat>, +m: MS, +acc: List<&2, T4>) -> List<&2, T4>:
  match r2:
    case []: T4{m1, l0(zs, m1), cn(m, m1, o1), cn(m, m1, o2)} <> acc
    case +o3 <> r3: T4{m1, cn(m, m1, o1), cn(m, m1, o2), cn(m, m1, o3)} <> acc

def one_2(r: List<&2, Nat>, +m1: Nat, +o1: Nat, +zs: List<&2, Nat>, +m: MS, +acc: List<&2, T4>) -> List<&2, T4>:
  match r:
    case []: T4{m1, l0(zs, m1), l1(zs, m1), cn(m, m1, o1)} <> acc
    case +o2 <> r2: one_3(r2, m1, o1, o2, zs, m, acc)

def one_in(os: List<&2, Nat>, +m1: Nat, +zs: List<&2, Nat>, +m: MS, +tt: T4, +acc: List<&2, T4>) -> List<&2, T4>:
  match os:
    case []: tt <> acc
    case +o1 <> r: one_2(r, m1, o1, zs, m, acc)

def two_2(r: List<&2, Nat>, +m1: Nat, +m2: Nat, +o1: Nat, +zs: List<&2, Nat>, +m: MS, +acc: List<&2, T4>) -> List<&2, T4>:
  match r:
    case []: pyr(m1, m2, cn(m, m2, o1), cn(m, m1, o1), l0(zs, m1), acc)
    case +o2 <> r2: prism(m1, cn(m, m1, o1), cn(m, m1, o2), m2, cn(m, m2, o1), cn(m, m2, o2), acc)

def two_in(os: List<&2, Nat>, +m1: Nat, +m2: Nat, +zs: List<&2, Nat>, +m: MS, +tt: T4, +acc: List<&2, T4>) -> List<&2, T4>:
  match os:
    case []: tt <> acc
    case +o1 <> r: two_2(r, m1, m2, o1, zs, m, acc)

def three_in(os: List<&2, Nat>, +m1: Nat, +m2: Nat, +m3: Nat, +m: MS, +tt: T4, +acc: List<&2, T4>) -> List<&2, T4>:
  match os:
    case []: tt <> acc
    case +o <> r: prism(m1, m2, m3, cn(m, m1, o), cn(m, m2, o), cn(m, m3, o), acc)

def st_3(t3: List<&2, Nat>, +m1: Nat, +m2: Nat, +m3: Nat, +os: List<&2, Nat>, +m: MS, +tt: T4, +acc: List<&2, T4>) -> List<&2, T4>:
  match t3:
    case []: three_in(os, m1, m2, m3, m, tt, acc)
    case +m4 <> r: tt <> acc

def st_2(t2: List<&2, Nat>, +m1: Nat, +m2: Nat, +zs: List<&2, Nat>, +os: List<&2, Nat>, +m: MS, +tt: T4, +acc: List<&2, T4>) -> List<&2, T4>:
  match t2:
    case []: two_in(os, m1, m2, zs, m, tt, acc)
    case +m3 <> r: st_3(r, m1, m2, m3, os, m, tt, acc)

def st_1(t1: List<&2, Nat>, +m1: Nat, +zs: List<&2, Nat>, +os: List<&2, Nat>, +m: MS, +tt: T4, +acc: List<&2, T4>) -> List<&2, T4>:
  match t1:
    case []: one_in(os, m1, zs, m, tt, acc)
    case +m2 <> r: st_2(r, m1, m2, zs, os, m, tt, acc)

def st_i(ins: List<&2, Nat>, +zs: List<&2, Nat>, +os: List<&2, Nat>, +m: MS, +tt: T4, +acc: List<&2, T4>) -> List<&2, T4>:
  match ins:
    case []: st_none(zs, m, tt, acc)
    case +m1 <> r: st_1(r, m1, zs, os, m, tt, acc)

def st_go(c: Bool, +i: List<&2, Nat>, +z: List<&2, Nat>, +o: List<&2, Nat>, +m: MS, +tt: T4, +acc: List<&2, T4>) -> List<&2, T4>:
  match c:
    case True{}: acc
    case False{}: st_i(i, z, o, m, tt, acc)

def st_p3(+p: P3, +m: MS, +tt: T4, +acc: List<&2, T4>) -> List<&2, T4>:
  P3{+i, +z, +o} = p
  st_go(Nat.is_eq(List.length(&2, Nat, o), 4n), i, z, o, m, tt, acc)

def stencil(+m: MS, +tt: T4, +acc: List<&2, T4>) -> List<&2, T4>:
  T4{+a, +b, +c, +d} = tt
  +lt = ms_lt(m)
  st_p3(p3_add(p3_add(p3_add(p3_add(P3{[], [], []}, lab(lt, d), d), lab(lt, c), c), lab(lt, b), b), lab(lt, a), a), m, tt, acc)

def quad4(+m: MS, +a0: Nat, +a1: Nat, +b0: Nat, +b1: Nat, +b2: Nat, +b3: Nat, +acc: List<&2, T4>) -> List<&2, T4>:
  stencil(m, T4{a0, a1, b0, b1}, stencil(m, T4{a0, a1, b1, b2}, stencil(m, T4{a0, a1, b2, b3}, stencil(m, T4{a0, a1, b3, b0}, acc))))

def tets_if(c: Bool, +m: MS, +a0: Nat, +a1: Nat, +b0: Nat, +b1: Nat, +b2: Nat, +b3: Nat, +acc: List<&2, T4>) -> List<&2, T4>:
  match c:
    case True{}: quad4(m, a0, a1, b0, b1, b2, b3, acc)
    case False{}: acc

def in_rng(+i: Nat, +lo: Nat, +hi: Nat) -> Bool:
  Bool.and(Nat.is_le(lo, i), Nat.is_lt(i, hi))

def tets_at(+m: MS, +i: Nat, +j: Nat, +k: Nat, +acc: List<&2, T4>) -> List<&2, T4>:
  +gd = ms_gd(m)
  +g = gd_gr(gd)
  +nx = gr_nx(g)
  +ny = gr_ny(g)
  +nz = gr_nz(g)
  +a = ida(g, i, j, k)
  +i0 = Nat.sub(i, 1n)
  +j0 = Nat.sub(j, 1n)
  +k0 = Nat.sub(k, 1n)
  +ix = Bool.and(in_rng(i, 0n, Nat.sub(nx, 1n)), Bool.and(in_rng(j, 1n, Nat.sub(ny, 1n)), in_rng(k, 1n, Nat.sub(nz, 1n))))
  +iy = Bool.and(in_rng(i, 1n, Nat.sub(nx, 1n)), Bool.and(in_rng(j, 0n, Nat.sub(ny, 1n)), in_rng(k, 1n, Nat.sub(nz, 1n))))
  +iz = Bool.and(in_rng(i, 1n, Nat.sub(nx, 1n)), Bool.and(in_rng(j, 1n, Nat.sub(ny, 1n)), in_rng(k, 0n, Nat.sub(nz, 1n))))
  +x = tets_if(ix, m, a, ida(g, Nat.add(i, 1n), j, k), idb(gd, i, j0, k0), idb(gd, i, j, k0), idb(gd, i, j, k), idb(gd, i, j0, k), acc)
  +y = tets_if(iy, m, a, ida(g, i, Nat.add(j, 1n), k), idb(gd, i0, j, k0), idb(gd, i, j, k0), idb(gd, i, j, k), idb(gd, i0, j, k), x)
  tets_if(iz, m, a, ida(g, i, j, Nat.add(k, 1n)), idb(gd, i0, j0, k), idb(gd, i, j0, k), idb(gd, i, j, k), idb(gd, i0, j, k), y)

def tl_i(n: Nat, +m: MS, +j: Nat, +k: Nat, +acc: List<&2, T4>) -> List<&2, T4>:
  match n:
    case 0n: acc
    case 1n+(+i): tl_i(i, m, j, k, tets_at(m, i, j, k, acc))

def tl_j(n: Nat, +ni: Nat, +m: MS, +k: Nat, +acc: List<&2, T4>) -> List<&2, T4>:
  match n:
    case 0n: acc
    case 1n+(+j): tl_j(j, ni, m, k, tl_i(ni, m, j, k, acc))

def tk_go(+m: MS, +k: Nat) -> List<&2, T4>:
  +g = gd_gr(ms_gd(m))
  tl_j(gr_ny(g), gr_nx(g), m, k, [])

def tk_f(m: MS, k: Nat) -> List<&2, T4>:
  tk_go(m, k)

def t4_cat(xs: List<&2, List<&2, T4>>) -> List<&2, T4>:
  match xs:
    case []: []
    case +x <> t: List.append(&2, T4, x, t4_cat(t))

def ks(n: Nat, +acc: List<&2, Nat>) -> List<&2, Nat>:
  match n:
    case 0n: acc
    case 1n+(+m): ks(m, m <> acc)

def tets(+m: MS) -> List<&2, T4>:
  +g = gd_gr(ms_gd(m))
  t4_cat(B.pmap_g(~Nat, ~MS, ~List<&2, T4>, ~tk_f, 1, m, ks(gr_nz(g), [])))

def det3(+u: V.Dir, +v: V.Dir, +w: V.Dir) -> F64:
  F64.add(F64.add(F64.mul(V.dr_x(u), F64.sub(F64.mul(V.dr_y(v), V.dr_z(w)), F64.mul(V.dr_z(v), V.dr_y(w)))),
    F64.mul(V.dr_y(u), F64.sub(F64.mul(V.dr_z(v), V.dr_x(w)), F64.mul(V.dr_x(v), V.dr_z(w))))),
    F64.mul(V.dr_z(u), F64.sub(F64.mul(V.dr_x(v), V.dr_y(w)), F64.mul(V.dr_y(v), V.dr_x(w)))))

def tvol(+pt: B.Tb<&2, V.Point>, +t: T4) -> F64:
  T4{+a, +b, +c, +d} = t
  +pa = B.tb_get(V.Point, pt, U32.from_nat(a))
  F64.div(F64.abs(det3(psub(B.tb_get(V.Point, pt, U32.from_nat(b)), pa), psub(B.tb_get(V.Point, pt, U32.from_nat(c)), pa),
    psub(B.tb_get(V.Point, pt, U32.from_nat(d)), pa))), 6.0f64)

def vol_sum(ts: List<&2, T4>, +pt: B.Tb<&2, V.Point>, +acc: F64) -> F64:
  match ts:
    case []: acc
    case +t <> r: vol_sum(r, pt, F64.add(acc, tvol(pt, t)))

type MR is Data:
  MR{ ok: Bool, w: U64, nv: Nat, ncut: Nat, nsnap: Nat, ts: List<&2, T4>, pt: B.Tb<&2, V.Point> }

def mk_ms(+gd: GD, +lt: B.Tb<&2, U32>, +ct: B.Tb<&2, U32>, +pt: B.Tb<&2, V.Point>, +fs: List<&2, SO.Fd>, +span: F64) -> MS:
  MS{gd, lt, ct, pt, fs, span}

def mk_mr(+ok: Bool, +w: U64, +nv: Nat, +nc: Nat, +ns: Nat, +ts: List<&2, T4>, +pt: B.Tb<&2, V.Point>) -> MR:
  MR{ok, w, nv, nc, ns, ts, pt}

def cut_w(+fs: List<&2, SO.Fd>, +gd: GD, +c: CT) -> U64:
  +p = vpos(gd, ct_a(c))
  +d = psub(vpos(gd, ct_b(c)), p)
  +len = dlen(d)
  +l = seg_xs(fs, p, dsc(F64.div(1.0f64, len), d), len)
  Bool.pick(U64, lx_ok(l), 5u64, lx_w(l))

def first_bad(cs: List<&2, CT>, +acc: List<&2, CT>) -> List<&2, CT>:
  match cs:
    case []: acc
    case +c <> +t: first_bad(t, Bool.pick(List<&2, CT>, Bool.and(Nat.is_eq(List.length(&2, CT, acc), 0n), Bool.not(ct_ok(c))), [c], acc))

def w_of(cs: List<&2, CT>, +fs: List<&2, SO.Fd>, +gd: GD) -> U64:
  match cs:
    case []: 0u64
    case +c <> +t: cut_w(fs, gd, c)

def cts_w(+cs: List<&2, CT>, +fs: List<&2, SO.Fd>, +gd: GD) -> U64:
  w_of(first_bad(cs, []), fs, gd)

def origin() -> V.Point:
  V.Pt{0.0f64, 0.0f64, 0.0f64}

def cut_bad(ok: Bool, +cs: List<&2, CT>, +fs: List<&2, SO.Fd>, +gd: GD) -> U64:
  match ok:
    case True{}: 0u64
    case False{}: cts_w(cs, fs, gd)

def mesh_gd(+gd: GD, +sa: List<&2, Bool>, +sb: List<&2, Bool>, +fs: List<&2, SO.Fd>, +span: F64) -> MR:
  +nv = Nat.add(List.length(&2, Bool, sa), List.length(&2, Bool, sb))
  +cs = cuts_of(cross_edges(gd), fs, gd, nv)
  +ss = snaps(cs)
  +lt = snap_lab(ss, B.tb_of(U32, List.append(&2, U32, lab_l(sa), lab_l(sb)), 0))
  +lc = live(cs, lt)
  +p0 = B.tb_list(V.Point, snap_pos(ss, B.tb_of(V.Point, pos_l(nv, gd, []), origin())))
  +pt = B.tb_of(V.Point, List.append(&2, V.Point, B.take_u(V.Point, p0, U32.from_nat(nv), False{}), ct_ps(lc)), origin())
  +ct = cut_tb(lc, gd, nv, B.tb_of(U32, B.rep_n(U32, Nat.mul(11n, nv), 0), 0))
  +m = mk_ms(gd, lt, ct, pt, fs, span)
  +ok = cts_ok(cs)
  mk_mr(ok, cut_bad(ok, cs, fs, gd), nv, List.length(&2, CT, lc), List.length(&2, SC, ss), tets(m), pt)

type FK is Data:
  FK{ a: Nat, b: Nat, c: Nat }

def key3(+a: Nat, +b: Nat, +c: Nat) -> FK:
  +lo = Nat.min(a, Nat.min(b, c))
  +hi = Nat.max(a, Nat.max(b, c))
  FK{lo, Nat.sub(Nat.add(a, Nat.add(b, c)), Nat.add(lo, hi)), hi}

def fkeys(ts: List<&2, T4>, +acc: List<&2, FK>) -> List<&2, FK>:
  match ts:
    case []: acc
    case +t <> r:
      T4{+a, +b, +c, +d} = t
      fkeys(r, key3(a, b, c) <> key3(a, b, d) <> key3(a, c, d) <> key3(b, c, d) <> acc)

def ncmp2(+a: Nat, +b: Nat) -> B.Sgn:
  Bool.pick(B.Sgn, Nat.is_lt(a, b), B.Sn{}, Bool.pick(B.Sgn, Nat.is_lt(b, a), B.Sp{}, B.Sz{}))

def lex(+s: B.Sgn, +t: B.Sgn) -> B.Sgn:
  Bool.pick(B.Sgn, B.sgn_is(s, B.Sz{}), t, s)

def fk_cmp2(+x: FK, +y: FK) -> B.Sgn:
  FK{+a, +b, +c} = x
  FK{+d, +e, +f} = y
  lex(ncmp2(a, d), lex(ncmp2(b, e), ncmp2(c, f)))

def fk_cmp(x: FK, y: FK) -> B.Sgn:
  fk_cmp2(x, y)

def fk_eq(+x: FK, +y: FK) -> Bool:
  B.sgn_is(fk_cmp2(x, y), B.Sz{})

def so_fk(s: B.So<&2, FK>) -> List<&2, FK>:
  B.So{ok, xs} = s
  xs

type FC is Data:
  FC{ n1: Nat, n2: Nat, bad: Nat, bk: List<&2, FK> }

def fc_run(+f: FC, +k: FK, +c: Nat) -> FC:
  FC{+n1, +n2, +bad, +bk} = f
  Bool.pick(FC, Nat.is_eq(c, 1n), FC{Nat.add(n1, 1n), n2, bad, k <> bk},
    Bool.pick(FC, Nat.is_eq(c, 2n), FC{n1, Nat.add(n2, 1n), bad, bk}, FC{n1, n2, Nat.add(bad, 1n), bk}))

def runs(xs: List<&2, FK>, +k: FK, +c: Nat, +f: FC) -> FC:
  match xs:
    case []: Bool.pick(FC, Nat.is_eq(c, 0n), f, fc_run(f, k, c))
    case +x <> t:
      +same = fk_eq(x, k)
      runs(t, x, Bool.pick(Nat, same, Nat.add(c, 1n), 1n), Bool.pick(FC, Bool.or(same, Nat.is_eq(c, 0n)), f, fc_run(f, k, c)))

def faces(+ts: List<&2, T4>) -> FC:
  runs(so_fk(B.msort(~FK, ~fk_cmp, fkeys(ts, []))), FK{0n, 0n, 0n}, 0n, FC{0n, 0n, 0n, []})

def fc_bk(+f: FC) -> List<&2, FK>:
  FC{n1, n2, bad, bk} = f
  bk

def cross(+u: V.Dir, +v: V.Dir) -> V.Dir:
  V.Dr{F64.sub(F64.mul(V.dr_y(u), V.dr_z(v)), F64.mul(V.dr_z(u), V.dr_y(v))), F64.sub(F64.mul(V.dr_z(u), V.dr_x(v)), F64.mul(V.dr_x(u), V.dr_z(v))),
    F64.sub(F64.mul(V.dr_x(u), V.dr_y(v)), F64.mul(V.dr_y(u), V.dr_x(v)))}

def ddot(+u: V.Dir, +v: V.Dir) -> F64:
  F64.add(F64.add(F64.mul(V.dr_x(u), V.dr_x(v)), F64.mul(V.dr_y(u), V.dr_y(v))), F64.mul(V.dr_z(u), V.dr_z(v)))

def onrm(+o: V.Point, +p: V.Point, +q: V.Point, +r: V.Point) -> V.Dir:
  +n = cross(psub(q, p), psub(r, p))
  dsc(Bool.pick(F64, F64.is_lt(ddot(n, psub(p, o)), 0.0f64), F64.neg(1.0f64), 1.0f64), n)

def dih(+n: V.Dir, +m: V.Dir) -> F64:
  F64.neg(F64.div(ddot(n, m), F64.mul(dlen(n), dlen(m))))

type QD is Data:
  QD{ lo: F64, hi: F64, ndeg: Nat }

def mn6(+a: F64, +b: F64, +c: F64, +d: F64, +e: F64, +f: F64) -> F64:
  F64.min(F64.min(F64.min(a, b), F64.min(c, d)), F64.min(e, f))

def mx6(+a: F64, +b: F64, +c: F64, +d: F64, +e: F64, +f: F64) -> F64:
  F64.max(F64.max(F64.max(a, b), F64.max(c, d)), F64.max(e, f))

def qd_dih(+na: V.Dir, +nb: V.Dir, +nc: V.Dir, +nd: V.Dir) -> QD:
  +c1 = dih(na, nb)
  +c2 = dih(na, nc)
  +c3 = dih(na, nd)
  +c4 = dih(nb, nc)
  +c5 = dih(nb, nd)
  +c6 = dih(nc, nd)
  QD{mn6(c1, c2, c3, c4, c5, c6), mx6(c1, c2, c3, c4, c5, c6), 0n}

def tq(+pt: B.Tb<&2, V.Point>, +t: T4, +vmin: F64) -> QD:
  T4{+a, +b, +c, +d} = t
  +pa = B.tb_get(V.Point, pt, U32.from_nat(a))
  +pb = B.tb_get(V.Point, pt, U32.from_nat(b))
  +pc = B.tb_get(V.Point, pt, U32.from_nat(c))
  +pd = B.tb_get(V.Point, pt, U32.from_nat(d))
  +deg = F64.is_lt(F64.div(F64.abs(det3(psub(pb, pa), psub(pc, pa), psub(pd, pa))), 6.0f64), vmin)
  Bool.pick(QD, deg, QD{1.0f64, F64.neg(1.0f64), 1n}, qd_dih(onrm(pa, pb, pc, pd), onrm(pb, pa, pc, pd), onrm(pc, pa, pb, pd), onrm(pd, pa, pb, pc)))

def qd_join(+x: QD, +y: QD) -> QD:
  QD{+a, +b, +c} = x
  QD{+d, +e, +f} = y
  QD{F64.min(a, d), F64.max(b, e), Nat.add(c, f)}

def quality(ts: List<&2, T4>, +pt: B.Tb<&2, V.Point>, +vmin: F64, +q: QD) -> QD:
  match ts:
    case []: q
    case +t <> r: quality(r, pt, vmin, qd_join(q, tq(pt, t, vmin)))

def so_nat(s: B.So<&2, Nat>) -> List<&2, Nat>:
  B.So{ok, xs} = s
  xs

def ncmp(a: Nat, b: Nat) -> B.Sgn:
  ncmp2(a, b)

def tverts(ts: List<&2, T4>, +acc: List<&2, Nat>) -> List<&2, Nat>:
  match ts:
    case []: acc
    case +t <> r:
      T4{+a, +b, +c, +d} = t
      tverts(r, a <> b <> c <> d <> acc)

def uniq(xs: List<&2, Nat>, +prev: Nat, +first: Bool) -> List<&2, Nat>:
  match xs:
    case []: []
    case +x <> t:
      +rest = uniq(t, x, False{})
      Bool.pick(List<&2, Nat>, Bool.or(first, Bool.not(Nat.is_eq(x, prev))), x <> rest, rest)

def zeros(n: Nat, +tl: List<&2, U32>) -> List<&2, U32>:
  match n:
    case 0n: tl
    case 1n+(+m): 0 <> zeros(m, tl)

def dense(us: List<&2, Nat>, +i: Nat, +k: Nat) -> List<&2, U32>:
  match us:
    case []: []
    case +u <> t: zeros(Nat.sub(u, i), U32.from_nat(k) <> dense(t, Nat.add(u, 1n), Nat.add(k, 1n)))

def rmap(+mp: B.Tb<&2, U32>, +v: Nat) -> Nat:
  U32.to_nat(B.tb_get(U32, mp, U32.from_nat(v)))

def remap(ts: List<&2, T4>, +mp: B.Tb<&2, U32>) -> List<&2, T4>:
  match ts:
    case []: []
    case +t <> r:
      T4{+a, +b, +c, +d} = t
      T4{rmap(mp, a), rmap(mp, b), rmap(mp, c), rmap(mp, d)} <> remap(r, mp)

def upts(us: List<&2, Nat>, +pt: B.Tb<&2, V.Point>) -> List<&2, V.Point>:
  match us:
    case []: []
    case +u <> t: B.tb_get(V.Point, pt, U32.from_nat(u)) <> upts(t, pt)

def n_nil(xs: List<&2, Nat>) -> Bool:
  match xs:
    case []: True{}
    case x <> t: False{}

def n_hd(xs: List<&2, Nat>) -> Nat:
  match xs:
    case []: 0n
    case +x <> t: x

def n_tl(xs: List<&2, Nat>) -> List<&2, Nat>:
  match xs:
    case []: []
    case x <> +t: t

def p_hd(xs: List<&2, V.Point>) -> V.Point:
  match xs:
    case []: V.Pt{0.0f64, 0.0f64, 0.0f64}
    case +x <> t: x

def p_tl(xs: List<&2, V.Point>) -> List<&2, V.Point>:
  match xs:
    case []: []
    case x <> +t: t

def revert(ms: List<&2, V.Point>, +ls: List<&2, V.Point>, +bad: List<&2, Nat>, +i: Nat) -> List<&2, V.Point>:
  match ms:
    case []: []
    case +m <> +r:
      +hit = Bool.and(Bool.not(n_nil(bad)), Nat.is_eq(n_hd(bad), i))
      Bool.pick(V.Point, hit, p_hd(ls), m) <> revert(r, p_tl(ls), Bool.pick(List<&2, Nat>, hit, n_tl(bad), bad), Nat.add(i, 1n))

def sort_u(+xs: List<&2, Nat>) -> List<&2, Nat>:
  uniq(so_nat(B.msort(~Nat, ~ncmp, xs)), 0n, True{})

type CM is Data:
  CM{ ts: List<&2, T4>, ps: List<&2, V.Point>, n: Nat }

def compact(+ts: List<&2, T4>, +pt: B.Tb<&2, V.Point>, +nn: Nat) -> CM:
  +us = uniq(so_nat(B.msort(~Nat, ~ncmp, tverts(ts, []))), 0n, True{})
  +mp = B.tb_of(U32, List.append(&2, U32, dense(us, 0n, 0n), []), 0)
  CM{remap(ts, mp), upts(us, pt), List.length(&2, Nat, us)}

type ER is Data:
  ER{ lo: Nat, hi: Nat, t: Nat, s: Nat }

def er(+a: Nat, +b: Nat, +t: Nat, +s: Nat) -> ER:
  ER{Nat.min(a, b), Nat.max(a, b), t, s}

def t_ers(ts: List<&2, T4>, +i: Nat, +acc: List<&2, ER>) -> List<&2, ER>:
  match ts:
    case []: acc
    case +t <> r:
      T4{+a, +b, +c, +d} = t
      t_ers(r, Nat.add(i, 1n), er(a, b, i, 0n) <> er(b, c, i, 1n) <> er(a, c, i, 2n) <> er(a, d, i, 3n) <> er(b, d, i, 4n) <> er(c, d, i, 5n) <> acc)

def er_cmp2(+x: ER, +y: ER) -> B.Sgn:
  ER{+a, +b, +c, +d} = x
  ER{+e, +f, +g, +h} = y
  lex(ncmp2(a, e), lex(ncmp2(b, f), lex(ncmp2(c, g), ncmp2(d, h))))

def er_cmp(x: ER, y: ER) -> B.Sgn:
  er_cmp2(x, y)

def ts_cmp2(+x: ER, +y: ER) -> B.Sgn:
  ER{+a, +b, +c, +d} = x
  ER{+e, +f, +g, +h} = y
  lex(ncmp2(c, g), ncmp2(d, h))

def ts_cmp(x: ER, y: ER) -> B.Sgn:
  ts_cmp2(x, y)

def so_er(s: B.So<&2, ER>) -> List<&2, ER>:
  B.So{ok, xs} = s
  xs

type EK is Data:
  EK{ lo: Nat, hi: Nat, op: Nat }

type EA is Data:
  EA{ es: List<&2, EK>, rs: List<&2, ER> }

def ea_put(+a: EA, +x: ER, +nw: Bool, +id: Nat) -> EA:
  EA{+es, +rs} = a
  ER{+lo, +hi, +t, +s} = x
  EA{Bool.pick(List<&2, EK>, nw, EK{lo, hi, 0n} <> es, es), ER{id, 0n, t, s} <> rs}

def er_same(+x: ER, +lo: Nat, +hi: Nat) -> Bool:
  ER{+a, +b, t, s} = x
  Bool.and(Nat.is_eq(a, lo), Nat.is_eq(b, hi))

def er_lo(+x: ER) -> Nat:
  ER{a, b, t, s} = x
  a

def er_hi(+x: ER) -> Nat:
  ER{a, b, t, s} = x
  b

def assign(xs: List<&2, ER>, +lo: Nat, +hi: Nat, +id: Nat, +first: Bool, +acc: EA) -> EA:
  match xs:
    case []: acc
    case +x <> t:
      +nw = Bool.or(first, Bool.not(er_same(x, lo, hi)))
      +nid = Bool.pick(Nat, Bool.and(nw, Bool.not(first)), Nat.add(id, 1n), id)
      assign(t, er_lo(x), er_hi(x), nid, False{}, ea_put(acc, x, nw, nid))

type T10 is Data:
  T10{ a: Nat, b: Nat, c: Nat, d: Nat, e0: Nat, e1: Nat, e2: Nat, e3: Nat, e4: Nat, e5: Nat }

def er_id(+x: ER, +base: Nat) -> Nat:
  ER{a, b, t, s} = x
  Nat.add(a, base)

def er1(rs: List<&2, ER>, +base: Nat, +t: T4, +e0: Nat, +e1: Nat, +e2: Nat, +e3: Nat, +e4: Nat) -> T10:
  match rs:
    case []: T10{0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n}
    case +r <> tl:
      T4{+a, +b, +c, +d} = t
      T10{a, b, c, d, e0, e1, e2, e3, e4, er_id(r, base)}

def er2(rs: List<&2, ER>, +base: Nat, +t: T4, +e0: Nat, +e1: Nat, +e2: Nat, +e3: Nat) -> T10:
  match rs:
    case []: T10{0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n}
    case +r <> tl: er1(tl, base, t, e0, e1, e2, e3, er_id(r, base))

def er3(rs: List<&2, ER>, +base: Nat, +t: T4, +e0: Nat, +e1: Nat, +e2: Nat) -> T10:
  match rs:
    case []: T10{0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n}
    case +r <> tl: er2(tl, base, t, e0, e1, e2, er_id(r, base))

def er4(rs: List<&2, ER>, +base: Nat, +t: T4, +e0: Nat, +e1: Nat) -> T10:
  match rs:
    case []: T10{0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n}
    case +r <> tl: er3(tl, base, t, e0, e1, er_id(r, base))

def er5(rs: List<&2, ER>, +base: Nat, +t: T4, +e0: Nat) -> T10:
  match rs:
    case []: T10{0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n}
    case +r <> tl: er4(tl, base, t, e0, er_id(r, base))

def er6(rs: List<&2, ER>, +base: Nat, +t: T4) -> T10:
  match rs:
    case []: T10{0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n, 0n}
    case +r0 <> t0: er5(t0, base, t, er_id(r0, base))

def drop6(xs: List<&2, ER>) -> List<&2, ER>:
  B.drop_u(ER, xs, 6, False{})

def build10(ts: List<&2, T4>, +rs: List<&2, ER>, +base: Nat) -> List<&2, T10>:
  match ts:
    case []: []
    case +t <> r: er6(rs, base, t) <> build10(r, drop6(rs), base)

def bedges(ks: List<&2, FK>, +acc: List<&2, EK>) -> List<&2, EK>:
  match ks:
    case []: acc
    case +k <> t:
      FK{+a, +b, +c} = k
      bedges(t, EK{a, b, c} <> EK{a, c, b} <> EK{b, c, a} <> acc)


type MJ is Data:
  MJ{ lo: Nat, hi: Nat, op: Nat, bd: Bool }

type JR is Data:
  JR{ lo: Nat, hi: Nat, op: Nat, tg: Nat }

def jr_e(xs: List<&2, EK>, +acc: List<&2, JR>) -> List<&2, JR>:
  match xs:
    case []: acc
    case +x <> t:
      EK{+a, +b, c} = x
      jr_e(t, JR{a, b, 0n, 0n} <> acc)

def jr_b(xs: List<&2, EK>, +acc: List<&2, JR>) -> List<&2, JR>:
  match xs:
    case []: acc
    case +x <> t:
      EK{+a, +b, +c} = x
      jr_b(t, JR{a, b, c, 1n} <> acc)

def jr_cmp2(+x: JR, +y: JR) -> B.Sgn:
  JR{+a, +b, c, +d} = x
  JR{+e, +f, g, +h} = y
  lex(ncmp2(a, e), lex(ncmp2(b, f), ncmp2(d, h)))

def jr_cmp(x: JR, y: JR) -> B.Sgn:
  jr_cmp2(x, y)

def so_jr(s: B.So<&2, JR>) -> List<&2, JR>:
  B.So{ok, xs} = s
  xs

def jr_step(+x: JR, +p: MJ) -> MJ:
  JR{+lo, +hi, +op, +tg} = x
  MJ{+a, +b, +o, +bd} = p
  +same = Bool.and(Nat.is_eq(lo, a), Nat.is_eq(hi, b))
  Bool.pick(MJ, Nat.is_eq(tg, 0n), MJ{lo, hi, 0n, False{}}, Bool.pick(MJ, Bool.and(same, Bool.not(bd)), MJ{a, b, op, True{}}, MJ{a, b, o, bd}))

def jr_tg(+x: JR) -> Nat:
  JR{lo, hi, op, tg} = x
  tg

def jr_go(xs: List<&2, JR>, +p: MJ, +has: Bool) -> List<&2, MJ>:
  match xs:
    case []: Bool.pick(List<&2, MJ>, has, p <> [], [])
    case +x <> t:
      +isn = Nat.is_eq(jr_tg(x), 0n)
      +rest = jr_go(t, jr_step(x, p), Bool.or(has, isn))
      Bool.pick(List<&2, MJ>, Bool.and(isn, has), p <> rest, rest)

def mjoin(+es: List<&2, EK>, +bs: List<&2, EK>) -> List<&2, MJ>:
  jr_go(so_jr(B.msort(~JR, ~jr_cmp, jr_e(es, jr_b(bs, [])))), MJ{0n, 0n, 0n, False{}}, False{})

type MP is Data:
  MP{ p: V.Point, dev: F64, ok: Bool }

def nearest(ts: List<&2, F64>, +c: F64, +best: F64) -> F64:
  match ts:
    case []: best
    case +x <> t: nearest(t, c, Bool.pick(F64, F64.is_lt(F64.abs(F64.sub(x, c)), F64.abs(F64.sub(best, c))), x, best))

def mid_go(+fs: List<&2, SO.Fd>, +m: V.Point, +n: V.Dir, +len: F64) -> MP:
  +u = dsc(F64.div(1.0f64, dlen(n)), n)
  +s = padd(m, dsc(F64.neg(len), u))
  +l = seg_xs(fs, s, u, F64.mul(2.0f64, len))
  +ok = Bool.and(lx_ok(l), Bool.not(Nat.is_eq(List.length(&2, F64, lx_ts(l)), 0n)))
  +t = nearest(lx_ts(l), len, F64.mul(1.0e30f64, len))
  +q = padd(s, dsc(t, u))
  Bool.pick(MP, ok, MP{q, F64.abs(F64.sub(t, len)), True{}}, MP{m, 0.0f64, False{}})

def mid_bd(c: Bool, +fs: List<&2, SO.Fd>, +m: V.Point, +n: V.Dir, +len: F64) -> MP:
  match c:
    case True{}: mid_go(fs, m, n, len)
    case False{}: MP{m, 0.0f64, True{}}

type FS is Data:
  FS{ s: S.SF, bx: List<&2, I.I> }

def fs_of(fs: List<&2, SO.Fd>) -> List<&2, FS>:
  match fs:
    case []: []
    case +f <> +t: FS{S.sf_of(SO.fd_g(f)), SO.fd_bx(f)} <> fs_of(t)

def in_iv(+i: I.I, +x: F64, +tol: F64) -> Bool:
  Bool.and(F64.is_le(F64.sub(I.i_lo(i), tol), x), F64.is_le(x, F64.add(I.i_hi(i), tol)))

def on_fs(+x: FS, +p: V.Point, +tol: F64) -> Bool:
  FS{+s, +bx} = x
  +inb = Bool.and(in_iv(X.vn(bx, 0n), V.pt_x(p), tol), Bool.and(in_iv(X.vn(bx, 1n), V.pt_y(p), tol), in_iv(X.vn(bx, 2n), V.pt_z(p), tol)))
  Bool.and(S.sf_ok(s), Bool.and(inb, F64.is_le(F64.abs(S.sf_f(s, p)), F64.mul(tol, S.dlen(S.sf_grad(s, p))))))

def hits(xs: List<&2, FS>, +p: V.Point, +tol: F64, +i: Nat, +acc: List<&2, Nat>) -> List<&2, Nat>:
  match xs:
    case []: acc
    case +x <> +t: hits(t, p, tol, Nat.add(i, 1n), Bool.pick(List<&2, Nat>, on_fs(x, p, tol), i <> acc, acc))

def has_n_zz(xs: List<&2, Nat>, zz: Bool, +i: Nat) -> Bool:
  match xs:
    case []: zz
    case +x <> +t:
      match zz:
        case True{}: True{}
        case False{}: has_n_zz(t, Nat.is_eq(x, i), i)

def has_n(xs: List<&2, Nat>, +i: Nat) -> Bool:
  has_n_zz(xs, False{}, i)

def meets_zz(xs: List<&2, Nat>, zz: Bool, +ys: List<&2, Nat>) -> Bool:
  match xs:
    case []: zz
    case +x <> +t:
      match zz:
        case True{}: True{}
        case False{}: meets_zz(t, has_n(ys, x), ys)

def meets(xs: List<&2, Nat>, +ys: List<&2, Nat>) -> Bool:
  meets_zz(xs, False{}, ys)

def nw(f: Nat, +sa: S.SF, +sb: S.SF, +x: V.Point) -> V.Point:
  match f:
    case 0n: x
    case 1n+g:
      +fa = S.sf_f(sa, x)
      +fb = S.sf_f(sb, x)
      +ga = S.sf_grad(sa, x)
      +gb = S.sf_grad(sb, x)
      +a11 = S.dot(ga, ga)
      +a12 = S.dot(ga, gb)
      +a22 = S.dot(gb, gb)
      +det = F64.sub(F64.mul(a11, a22), F64.mul(a12, a12))
      +y1 = F64.div(F64.sub(F64.mul(a22, fa), F64.mul(a12, fb)), det)
      +y2 = F64.div(F64.sub(F64.mul(a11, fb), F64.mul(a12, fa)), det)
      nw(g, sa, sb, S.padd(S.padd(x, F64.neg(y1), ga), F64.neg(y2), gb))

def on_s(+s: S.SF, +q: V.Point, +tol: F64) -> Bool:
  F64.is_le(F64.abs(S.sf_f(s, q)), F64.mul(tol, S.dlen(S.sf_grad(s, q))))

def fs_s(+x: FS) -> S.SF:
  FS{+s, bx} = x
  s

def sharp(+sa: S.SF, +sb: S.SF, +m: V.Point, +len: F64) -> MP:
  +q = nw(12n, sa, sb, m)
  +ga = S.sf_grad(sa, q)
  +gb = S.sf_grad(sb, q)
  +tol = F64.mul(1.0e-10f64, len)
  +sn = F64.is_le(F64.mul(0.17f64, F64.mul(S.dlen(ga), S.dlen(gb))), S.dlen(S.cross(ga, gb)))
  +d = dlen(psub(q, m))
  MP{q, d, Bool.and(Bool.and(on_s(sa, q, tol), on_s(sb, q, tol)), Bool.and(sn, F64.is_le(d, F64.mul(0.5f64, len))))}

def mp_ok(+x: MP) -> Bool:
  MP{p, d, +ok} = x
  ok

def n_hd0(xs: List<&2, Nat>) -> Nat:
  match xs:
    case []: 0n
    case +x <> t: x

def n_nil0(xs: List<&2, Nat>) -> Bool:
  match xs:
    case []: True{}
    case x <> t: False{}

type PX is Data:
  PX{ fs: List<&2, SO.Fd>, pt: B.Tb<&2, V.Point>, xs: List<&2, FS>, st: B.Tb<&2, FS> }

def fs_dflt() -> FS:
  FS{S.sf_none(), []}

def px_of(+fs: List<&2, SO.Fd>, +pt: B.Tb<&2, V.Point>) -> PX:
  +xs = fs_of(fs)
  PX{fs, pt, xs, B.tb_of(FS, xs, fs_dflt())}

def n_at(xs: List<&2, Nat>, +k: Nat) -> Nat:
  match xs:
    case []: 0n
    case +x <> +t:
      match k:
        case 0n: x
        case 1n+j: n_at(t, j)

def common(xs: List<&2, Nat>, +ys: List<&2, Nat>) -> List<&2, Nat>:
  match xs:
    case []: []
    case +x <> +t:
      +rest = common(t, ys)
      Bool.pick(List<&2, Nat>, has_n(ys, x), x <> rest, rest)

def nw1(f: Nat, +s: S.SF, +x: V.Point) -> V.Point:
  match f:
    case 0n: x
    case 1n+g:
      +gr = S.sf_grad(s, x)
      nw1(g, s, S.padd(x, F64.neg(F64.div(S.sf_f(s, x), S.dot(gr, gr))), gr))

def onto1(+s: S.SF, +m: V.Point, +len: F64) -> MP:
  +q = nw1(8n, s, m)
  +d = dlen(psub(q, m))
  MP{q, d, Bool.and(Bool.and(S.sf_ok(s), on_s(s, q, F64.mul(1.0e-10f64, len))), F64.is_le(d, F64.mul(0.5f64, len)))}

def fs_at(+st: B.Tb<&2, FS>, +i: Nat) -> S.SF:
  fs_s(B.tb_get(FS, st, U32.from_nat(i)))

def mid_or_ray(ok: Bool, +cand: MP, +fs: List<&2, SO.Fd>, +m: V.Point, +n: V.Dir, +len: F64) -> MP:
  match ok:
    case True{}: cand
    case False{}: mid_go(fs, m, n, len)

def mid_sh1(one: Bool, +c: PX, +m: V.Point, +n: V.Dir, +len: F64, +f0: Nat) -> MP:
  match one:
    case True{}:
      PX{+fs, pt, xs, +st} = c
      +s1 = onto1(fs_at(st, f0), m, len)
      mid_or_ray(mp_ok(s1), s1, fs, m, n, len)
    case False{}:
      PX{+fs, pt, xs, st} = c
      mid_go(fs, m, n, len)

def mid_sh2_ok(ok: Bool, +sp: MP, +c: PX, +m: V.Point, +n: V.Dir, +len: F64, +nc: Nat, +f0: Nat) -> MP:
  match ok:
    case True{}: sp
    case False{}: mid_sh1(Nat.is_eq(nc, 1n), c, m, n, len, f0)

def mid_sh2(two: Bool, +c: PX, +m: V.Point, +n: V.Dir, +len: F64, +nc: Nat, +cm: List<&2, Nat>) -> MP:
  match two:
    case True{}:
      PX{fs, pt, xs, +st} = c
      +sp = sharp(fs_at(st, n_at(cm, 0n)), fs_at(st, n_at(cm, 1n)), m, len)
      mid_sh2_ok(mp_ok(sp), sp, c, m, n, len, nc, n_at(cm, 0n))
    case False{}: mid_sh1(Nat.is_eq(nc, 1n), c, m, n, len, n_at(cm, 0n))

def mid_sh(+c: PX, +pa: V.Point, +pb: V.Point, +n: V.Dir) -> MP:
  PX{fs, pt, +xs, st} = c
  +len = dlen(psub(pb, pa))
  +m = padd(pa, dsc(0.5f64, psub(pb, pa)))
  +tol = F64.mul(1.0e-6f64, len)
  +ia = hits(xs, pa, tol, 0n, [])
  +ib = hits(xs, pb, tol, 0n, [])
  +cm = common(ia, ib)
  +nc = List.length(&2, Nat, cm)
  mid_sh2(Nat.is_lt(1n, nc), c, m, n, len, nc, cm)

def mid_e(bd: Bool, +c: PX, +pa: V.Point, +pb: V.Point, +n: V.Dir) -> MP:
  match bd:
    case True{}: mid_sh(c, pa, pb, n)
    case False{}: MP{padd(pa, dsc(0.5f64, psub(pb, pa))), 0.0f64, True{}}

def px_pt(+c: PX) -> B.Tb<&2, V.Point>:
  PX{fs, +pt, xs, st} = c
  pt

def mid_j(+c: PX, +j: MJ) -> MP:
  MJ{+lo, +hi, +op, +bd} = j
  +pt = px_pt(c)
  +pa = B.tb_get(V.Point, pt, U32.from_nat(lo))
  +pb = B.tb_get(V.Point, pt, U32.from_nat(hi))
  mid_e(bd, c, pa, pb, cross(psub(pb, pa), psub(B.tb_get(V.Point, pt, U32.from_nat(op)), pa)))

def mid_f(c: PX, j: MJ) -> MP:
  mid_j(c, j)

type VT is Data:
  VT{ v: Nat, q: V.Point, d: F64 }

def vt_cmp2(+x: VT, +y: VT) -> B.Sgn:
  VT{+a, q, +da} = x
  VT{+b, r, +db} = y
  lex(ncmp2(a, b), fcmp2(da, db))

def vt_cmp(x: VT, y: VT) -> B.Sgn:
  vt_cmp2(x, y)

def so_vt(s: B.So<&2, VT>) -> List<&2, VT>:
  B.So{ok, xs} = s
  xs

type SN is Data:
  SN{ xs: List<&2, FS>, st: B.Tb<&2, FS>, pt: B.Tb<&2, V.Point> }

def corner_ok(+sa: S.SF, +sb: S.SF, +q: V.Point, +d: F64, +len: F64) -> Bool:
  +ga = S.sf_grad(sa, q)
  +gb = S.sf_grad(sb, q)
  +tol = F64.mul(1.0e-10f64, len)
  +sn = F64.is_le(F64.mul(0.17f64, F64.mul(S.dlen(ga), S.dlen(gb))), S.dlen(S.cross(ga, gb)))
  Bool.and(Bool.and(on_s(sa, q, tol), on_s(sb, q, tol)), Bool.and(sn, F64.is_le(d, F64.mul(0.85f64, len))))

def vote_e_go(cr: Bool, +st: B.Tb<&2, FS>, +i: Nat, +j: Nat, +pa: V.Point, +pb: V.Point, +len: F64, +fa: Nat, +fb: Nat, +acc: List<&2, VT>) -> List<&2, VT>:
  match cr:
    case False{}: acc
    case True{}:
      +sa = fs_s(B.tb_get(FS, st, U32.from_nat(fa)))
      +sb = fs_s(B.tb_get(FS, st, U32.from_nat(fb)))
      +qa = nw(12n, sa, sb, pa)
      +qb = nw(12n, sa, sb, pb)
      +da = dlen(psub(qa, pa))
      +db = dlen(psub(qb, pb))
      +aw = F64.is_le(da, db)
      +q = Bool.pick(V.Point, aw, qa, qb)
      +d = Bool.pick(F64, aw, da, db)
      +v = Bool.pick(VT, aw, VT{i, qa, da}, VT{j, qb, db})
      Bool.pick(List<&2, VT>, corner_ok(sa, sb, q, d, len), v <> acc, acc)

def vote_e(+c: SN, +i: Nat, +j: Nat, +acc: List<&2, VT>) -> List<&2, VT>:
  SN{+xs, +st, +pt} = c
  +pa = B.tb_get(V.Point, pt, U32.from_nat(i))
  +pb = B.tb_get(V.Point, pt, U32.from_nat(j))
  +len = dlen(psub(pb, pa))
  +tol = F64.mul(1.0e-6f64, len)
  +ia = hits(xs, pa, tol, 0n, [])
  +ib = hits(xs, pb, tol, 0n, [])
  +cr = Bool.and(Bool.and(Nat.is_eq(List.length(&2, Nat, ia), 1n), Nat.is_eq(List.length(&2, Nat, ib), 1n)), Bool.not(meets(ia, ib)))
  vote_e_go(cr, st, i, j, pa, pb, len, n_hd0(ia), n_hd0(ib), acc)

def votes(ks: List<&2, FK>, +c: SN, +acc: List<&2, VT>) -> List<&2, VT>:
  match ks:
    case []: acc
    case +k <> +t:
      FK{+a, +b, +d} = k
      votes(t, c, vote_e(c, a, b, vote_e(c, a, d, vote_e(c, b, d, acc))))

def nw3(f: Nat, +sa: S.SF, +sb: S.SF, +sc: S.SF, +x: V.Point) -> V.Point:
  match f:
    case 0n: x
    case 1n+g:
      +fa = S.sf_f(sa, x)
      +fb = S.sf_f(sb, x)
      +fc = S.sf_f(sc, x)
      +ga = S.sf_grad(sa, x)
      +gb = S.sf_grad(sb, x)
      +gc = S.sf_grad(sc, x)
      +c0 = S.cross(gb, gc)
      +c1 = S.cross(gc, ga)
      +c2 = S.cross(ga, gb)
      +det = S.dot(ga, c0)
      nw3(g, sa, sb, sc, S.padd(S.padd(S.padd(x, F64.neg(F64.div(fa, det)), c0), F64.neg(F64.div(fb, det)), c1), F64.neg(F64.div(fc, det)), c2))

def corner3_s3(ok: Bool, +sc: S.SF, +q: V.Point, +tol: F64) -> Bool:
  match ok:
    case False{}: False{}
    case True{}: on_s(sc, q, tol)

def corner3_s2(ok: Bool, +sb: S.SF, +sc: S.SF, +q: V.Point, +tol: F64) -> Bool:
  match ok:
    case False{}: False{}
    case True{}: corner3_s3(on_s(sb, q, tol), sc, q, tol)

def corner3_s(ok: Bool, +sa: S.SF, +sb: S.SF, +sc: S.SF, +q: V.Point, +tol: F64) -> Bool:
  match ok:
    case False{}: False{}
    case True{}: corner3_s2(on_s(sa, q, tol), sb, sc, q, tol)

def corner3_fs3(ok: Bool, +fa: FS, +fb: FS, +fc: FS, +q: V.Point, +btol: F64, +tol: F64) -> Bool:
  match ok:
    case False{}: False{}
    case True{}: corner3_s(on_fs(fc, q, btol), fs_s(fa), fs_s(fb), fs_s(fc), q, tol)

def corner3_fs2(ok: Bool, +fa: FS, +fb: FS, +fc: FS, +q: V.Point, +btol: F64, +tol: F64) -> Bool:
  match ok:
    case False{}: False{}
    case True{}: corner3_fs3(on_fs(fb, q, btol), fa, fb, fc, q, btol, tol)

def corner3_fs(ok: Bool, +fa: FS, +fb: FS, +fc: FS, +q: V.Point, +btol: F64, +tol: F64) -> Bool:
  match ok:
    case False{}: False{}
    case True{}: corner3_fs2(on_fs(fa, q, btol), fa, fb, fc, q, btol, tol)

def corner3_ok(+fa: FS, +fb: FS, +fc: FS, +q: V.Point, +d: F64, +len: F64) -> Bool:
  +ga = S.sf_grad(fs_s(fa), q)
  +gb = S.sf_grad(fs_s(fb), q)
  +gc = S.sf_grad(fs_s(fc), q)
  +tol = F64.mul(1.0e-10f64, len)
  +btol = F64.mul(1.0e-4f64, len)
  +vol = F64.abs(S.dot(ga, S.cross(gb, gc)))
  +gn = F64.mul(S.dlen(ga), F64.mul(S.dlen(gb), S.dlen(gc)))
  corner3_fs(Bool.and(F64.is_le(F64.mul(0.05f64, gn), vol), F64.is_le(d, F64.mul(0.95f64, len))), fa, fb, fc, q, btol, tol)

def uniq_add_one(has: Bool, +x: Nat, +acc: List<&2, Nat>) -> List<&2, Nat>:
  match has:
    case True{}: acc
    case False{}: x <> acc

def uniq_add(xs: List<&2, Nat>, +acc: List<&2, Nat>) -> List<&2, Nat>:
  match xs:
    case []: acc
    case +x <> +t: uniq_add(t, uniq_add_one(has_n(acc, x), x, acc))

def vote_c3_push(ok: Bool, +bv: Nat, +q: V.Point, +bd: F64, +acc: List<&2, VT>) -> List<&2, VT>:
  match ok:
    case True{}: VT{bv, q, bd} <> acc
    case False{}: acc

def vote_c3_go(has3: Bool, +st: B.Tb<&2, FS>, +u: List<&2, Nat>, +a: Nat, +b: Nat, +d: Nat, +pa: V.Point, +pb: V.Point, +pd: V.Point, +len: F64, +acc: List<&2, VT>) -> List<&2, VT>:
  match has3:
    case False{}: acc
    case True{}:
      +fa = B.tb_get(FS, st, U32.from_nat(n_at(u, 0n)))
      +fb = B.tb_get(FS, st, U32.from_nat(n_at(u, 1n)))
      +fc = B.tb_get(FS, st, U32.from_nat(n_at(u, 2n)))
      +cen = {V.Pt{F64.div(F64.add(F64.add(V.pt_x(pa), V.pt_x(pb)), V.pt_x(pd)), 3.0f64),
                   F64.div(F64.add(F64.add(V.pt_y(pa), V.pt_y(pb)), V.pt_y(pd)), 3.0f64),
                   F64.div(F64.add(F64.add(V.pt_z(pa), V.pt_z(pb)), V.pt_z(pd)), 3.0f64)} : V.Point}
      +q = nw3(12n, fs_s(fa), fs_s(fb), fs_s(fc), cen)
      +da = dlen(psub(q, pa))
      +db = dlen(psub(q, pb))
      +dd = dlen(psub(q, pd))
      +ab = F64.is_le(da, db)
      +v1 = Bool.pick(Nat, ab, a, b)
      +d1 = Bool.pick(F64, ab, da, db)
      +b1 = F64.is_le(d1, dd)
      +bv = Bool.pick(Nat, b1, v1, d)
      +bd = Bool.pick(F64, b1, d1, dd)
      vote_c3_push(corner3_ok(fa, fb, fc, q, bd, len), bv, q, bd, acc)

def vote_c3(+c: SN, +a: Nat, +b: Nat, +d: Nat, +acc: List<&2, VT>) -> List<&2, VT>:
  SN{+xs, +st, +pt} = c
  +pa = B.tb_get(V.Point, pt, U32.from_nat(a))
  +pb = B.tb_get(V.Point, pt, U32.from_nat(b))
  +pd = B.tb_get(V.Point, pt, U32.from_nat(d))
  +len = F64.max(dlen(psub(pb, pa)), F64.max(dlen(psub(pd, pa)), dlen(psub(pd, pb))))
  +tol = F64.mul(1.0e-6f64, len)
  +u = uniq_add(hits(xs, pa, tol, 0n, []), uniq_add(hits(xs, pb, tol, 0n, []), hits(xs, pd, tol, 0n, [])))
  vote_c3_go(Nat.is_le(3n, List.length(&2, Nat, u)), st, u, a, b, d, pa, pb, pd, len, acc)

def votes3(ks: List<&2, FK>, +c: SN, +acc: List<&2, VT>) -> List<&2, VT>:
  match ks:
    case []: acc
    case +k <> +t:
      FK{+a, +b, +d} = k
      votes3(t, c, vote_c3(c, a, b, d, acc))

def first_v(xs: List<&2, VT>, +prev: Nat, +any: Bool) -> List<&2, VT>:
  match xs:
    case []: []
    case +x <> +t:
      VT{+v, q, d} = x
      +rest = first_v(t, v, True{})
      Bool.pick(List<&2, VT>, Bool.and(any, Nat.is_eq(v, prev)), rest, x <> rest)

def vt_hd(xs: List<&2, VT>) -> VT:
  match xs:
    case []: VT{0n, origin(), 0.0f64}
    case +x <> t: x

def vt_tl(xs: List<&2, VT>) -> List<&2, VT>:
  match xs:
    case []: []
    case x <> +t: t

def vt_nil(xs: List<&2, VT>) -> Bool:
  match xs:
    case []: True{}
    case x <> t: False{}

def vt_v(+x: VT) -> Nat:
  VT{+v, q, d} = x
  v

def vt_q(+x: VT) -> V.Point:
  VT{v, +q, d} = x
  q

def place(ps: List<&2, V.Point>, +vs: List<&2, VT>, +i: Nat) -> List<&2, V.Point>:
  match ps:
    case []: []
    case +p <> +t:
      +hit = Bool.and(Bool.not(vt_nil(vs)), Nat.is_eq(vt_v(vt_hd(vs)), i))
      Bool.pick(V.Point, hit, vt_q(vt_hd(vs)), p) <> place(t, Bool.pick(List<&2, VT>, hit, vt_tl(vs), vs), Nat.add(i, 1n))

def sdet4(+pt: B.Tb<&2, V.Point>, +t: T4) -> F64:
  T4{+a, +b, +c, +d} = t
  +pa = B.tb_get(V.Point, pt, U32.from_nat(a))
  det3(psub(B.tb_get(V.Point, pt, U32.from_nat(b)), pa), psub(B.tb_get(V.Point, pt, U32.from_nat(c)), pa), psub(B.tb_get(V.Point, pt, U32.from_nat(d)), pa))

def t4_vs(+t: T4, +acc: List<&2, Nat>) -> List<&2, Nat>:
  T4{+a, +b, +c, +d} = t
  a <> b <> c <> d <> acc

def flipped(ts: List<&2, T4>, +p0: B.Tb<&2, V.Point>, +p1: B.Tb<&2, V.Point>, +acc: List<&2, Nat>) -> List<&2, Nat>:
  match ts:
    case []: acc
    case +t <> +r:
      +s0 = sdet4(p0, t)
      +s1 = sdet4(p1, t)
      +bad = Bool.not(Bool.and(F64.is_lt(0.0f64, F64.mul(s0, s1)), F64.is_lt(F64.mul(0.05f64, F64.abs(s0)), F64.abs(s1))))
      flipped(r, p0, p1, Bool.pick(List<&2, Nat>, bad, t4_vs(t, acc), acc))

def bs_lo(f: Nat, done: Bool, +t: B.Tb<&2, Nat>, +lo: Nat, +hi: Nat, +k: Nat) -> Nat:
  match f:
    case 0n: lo
    case 1n+g:
      match done:
        case True{}: lo
        case False{}:
          +mid = Nat.div(Nat.add(lo, hi), 2n)
          +less = Nat.is_lt(B.tb_get(Nat, t, U32.from_nat(mid)), k)
          +lo2 = Bool.pick(Nat, less, Nat.add(mid, 1n), lo)
          +hi2 = Bool.pick(Nat, less, hi, mid)
          bs_lo(g, Bool.not(Nat.is_lt(lo2, hi2)), t, lo2, hi2, k)

def mem_tb(+t: B.Tb<&2, Nat>, +n: Nat, +k: Nat) -> Bool:
  +i = bs_lo(64n, Nat.is_eq(n, 0n), t, 0n, n, k)
  Bool.and(Nat.is_lt(i, n), Nat.is_eq(B.tb_get(Nat, t, U32.from_nat(i)), k))

def drop_vs(vs: List<&2, VT>, +t: B.Tb<&2, Nat>, +n: Nat) -> List<&2, VT>:
  match vs:
    case []: []
    case +x <> +r:
      +rest = drop_vs(r, t, n)
      Bool.pick(List<&2, VT>, mem_tb(t, n, vt_v(x)), rest, x <> rest)

def snap_go(f: Nat, done: Bool, +ts: List<&2, T4>, +ps: List<&2, V.Point>, +p0: B.Tb<&2, V.Point>, +vs: List<&2, VT>) -> List<&2, VT>:
  match f:
    case 0n: []
    case 1n+g:
      match done:
        case True{}: vs
        case False{}:
          +bad = sort_u(flipped(ts, p0, B.tb_of(V.Point, place(ps, vs, 0n), origin()), []))
          +v2 = drop_vs(vs, B.tb_of(Nat, bad, 0n), List.length(&2, Nat, bad))
          snap_go(g, Nat.is_eq(List.length(&2, VT, v2), List.length(&2, VT, vs)), ts, ps, p0, v2)

def snap_step(+ts: List<&2, T4>, +pt: B.Tb<&2, V.Point>, +nn: Nat, +vs: List<&2, VT>) -> B.Tb<&2, V.Point>:
  +ps = B.take_u(V.Point, B.tb_list(V.Point, pt), U32.from_nat(nn), Nat.is_eq(nn, 0n))
  B.tb_of(V.Point, place(ps, snap_go(6n, False{}, ts, ps, pt, vs), 0n), origin())

def snap_pt(+fs: List<&2, SO.Fd>, +ts: List<&2, T4>, +pt: B.Tb<&2, V.Point>, +nn: Nat) -> B.Tb<&2, V.Point>:
  +xs = fs_of(fs)
  +st = B.tb_of(FS, xs, fs_dflt())
  +bk = fc_bk(faces(ts))
  +vs1 = first_v(so_vt(B.msort(~VT, ~vt_cmp, votes(bk, SN{xs, st, pt}, []))), 0n, False{})
  +pt1 = snap_step(ts, pt, nn, vs1)
  +vs2 = first_v(so_vt(B.msort(~VT, ~vt_cmp, votes3(bk, SN{xs, st, pt1}, []))), 0n, False{})
  +pt2 = snap_step(ts, pt1, nn, vs2)
  +vs3 = first_v(so_vt(B.msort(~VT, ~vt_cmp, votes(bk, SN{xs, st, pt2}, []))), 0n, False{})
  snap_step(ts, pt2, nn, vs3)

type TM is Data:
  TM{ ts: List<&2, T10>, ps: List<&2, V.Point>, nn: Nat, nb: Nat, nfail: Nat, dev: F64, nl: Nat }

def mp_p(+x: MP) -> V.Point:
  MP{p, d, ok} = x
  p

def mp_ps(xs: List<&2, MP>) -> List<&2, V.Point>:
  match xs:
    case []: []
    case +x <> t: mp_p(x) <> mp_ps(t)

type MD is Data:
  MD{ nf: Nat, dev: F64 }

def mp_stat(xs: List<&2, MP>, +a: MD) -> MD:
  match xs:
    case []: a
    case +x <> t:
      MP{p, +d, +ok} = x
      MD{+nf, +dv} = a
      mp_stat(t, MD{Bool.pick(Nat, ok, nf, Nat.add(nf, 1n)), F64.max(dv, d)})

def mj_bd(xs: List<&2, MJ>, +n: Nat) -> Nat:
  match xs:
    case []: n
    case +x <> t:
      MJ{lo, hi, op, +bd} = x
      mj_bd(t, Bool.pick(Nat, bd, Nat.add(n, 1n), n))

def mk_tm(+ts: List<&2, T10>, +ps: List<&2, V.Point>, +nn: Nat, +nb: Nat, +md: MD, +nl: Nat) -> TM:
  MD{+nf, +dv} = md
  TM{ts, ps, nn, nb, nf, dv, nl}

def ea_es(+a: EA) -> List<&2, EK>:
  EA{es, rs} = a
  es

def ea_rs(+a: EA) -> List<&2, ER>:
  EA{es, rs} = a
  rs

def cm_ts(+c: CM) -> List<&2, T4>:
  CM{ts, ps, n} = c
  ts

def cm_ps(+c: CM) -> List<&2, V.Point>:
  CM{ts, ps, n} = c
  ps

def cm_n(+c: CM) -> Nat:
  CM{ts, ps, n} = c
  n

type P10 is Data:
  P10{ a: V.Point, b: V.Point, c: V.Point, d: V.Point, e0: V.Point, e1: V.Point, e2: V.Point, e3: V.Point, e4: V.Point, e5: V.Point }

def pg(+pt: B.Tb<&2, V.Point>, +i: Nat) -> V.Point:
  B.tb_get(V.Point, pt, U32.from_nat(i))

def p10(+pt: B.Tb<&2, V.Point>, +t: T10) -> P10:
  T10{+a, +b, +c, +d, +e0, +e1, +e2, +e3, +e4, +e5} = t
  P10{pg(pt, a), pg(pt, b), pg(pt, c), pg(pt, d), pg(pt, e0), pg(pt, e1), pg(pt, e2), pg(pt, e3), pg(pt, e4), pg(pt, e5)}

def pv(+p: V.Point) -> V.Dir:
  V.Dr{V.pt_x(p), V.pt_y(p), V.pt_z(p)}

def dadd(+u: V.Dir, +v: V.Dir) -> V.Dir:
  V.Dr{F64.add(V.dr_x(u), V.dr_x(v)), F64.add(V.dr_y(u), V.dr_y(v)), F64.add(V.dr_z(u), V.dr_z(v))}

def cw(+l: F64, +dl: F64) -> F64:
  F64.mul(F64.sub(F64.mul(4.0f64, l), 1.0f64), dl)

def ew(+li: F64, +lj: F64, +di: F64, +dj: F64) -> F64:
  F64.mul(4.0f64, F64.add(F64.mul(lj, di), F64.mul(li, dj)))

def jcol(+p: P10, +l1: F64, +l2: F64, +l3: F64, +l4: F64, +d1: F64, +d2: F64, +d3: F64, +d4: F64) -> V.Dir:
  P10{+a, +b, +c, +d, +e0, +e1, +e2, +e3, +e4, +e5} = p
  +k = dadd(dadd(dsc(cw(l1, d1), pv(a)), dsc(cw(l2, d2), pv(b))), dadd(dsc(cw(l3, d3), pv(c)), dsc(cw(l4, d4), pv(d))))
  +e = dadd(dadd(dsc(ew(l1, l2, d1, d2), pv(e0)), dsc(ew(l2, l3, d2, d3), pv(e1))), dadd(dsc(ew(l1, l3, d1, d3), pv(e2)), dsc(ew(l1, l4, d1, d4), pv(e3))))
  dadd(k, dadd(e, dadd(dsc(ew(l2, l4, d2, d4), pv(e4)), dsc(ew(l3, l4, d3, d4), pv(e5)))))

def detj(+p: P10, +l2: F64, +l3: F64, +l4: F64) -> F64:
  +l1 = F64.sub(1.0f64, F64.add(l2, F64.add(l3, l4)))
  +m = F64.neg(1.0f64)
  det3(jcol(p, l1, l2, l3, l4, m, 1.0f64, 0.0f64, 0.0f64), jcol(p, l1, l2, l3, l4, m, 0.0f64, 1.0f64, 0.0f64), jcol(p, l1, l2, l3, l4, m, 0.0f64, 0.0f64, 1.0f64))

type JV is Data:
  JV{ v: F64, jmin: F64, jmax: F64 }

def jv_one(+j1: F64, +j2: F64, +j3: F64, +j4: F64, +j5: F64) -> JV:
  +g = Bool.pick(F64, F64.is_lt(j1, 0.0f64), F64.neg(1.0f64), 1.0f64)
  +s = F64.mul(g, F64.add(F64.mul(F64.neg(0.13333333333333333f64), j1), F64.mul(0.075f64, F64.add(F64.add(j2, j3), F64.add(j4, j5)))))
  +r = F64.div(F64.min(F64.min(j2, j3), F64.min(j4, j5)), j1)
  +r2 = F64.div(F64.max(F64.max(j2, j3), F64.max(j4, j5)), j1)
  JV{s, F64.min(r, r2), F64.max(r, r2)}

def sixth() -> F64:
  0.16666666666666666f64

def t10_jv(+pt: B.Tb<&2, V.Point>, +t: T10) -> JV:
  +p = p10(pt, t)
  +q = sixth()
  jv_one(detj(p, 0.25f64, 0.25f64, 0.25f64), detj(p, q, q, q), detj(p, 0.5f64, q, q), detj(p, q, 0.5f64, q), detj(p, q, q, 0.5f64))

def jv_join(+x: JV, +y: JV) -> JV:
  JV{+a, +b, +c} = x
  JV{+d, +e, +f} = y
  JV{F64.add(a, d), F64.min(b, e), F64.max(c, f)}

def t10_vols(ts: List<&2, T10>, +pt: B.Tb<&2, V.Point>, +acc: JV) -> JV:
  match ts:
    case []: acc
    case +t <> r: t10_vols(r, pt, jv_join(acc, t10_jv(pt, t)))

def lin_f(c: PX, j: MJ) -> V.Point:
  PX{fs, +pt, xs, st} = c
  MJ{+lo, +hi, op, bd} = j
  +pa = B.tb_get(V.Point, pt, U32.from_nat(lo))
  padd(pa, dsc(0.5f64, psub(B.tb_get(V.Point, pt, U32.from_nat(hi)), pa)))

def jv_lo(+j: JV) -> F64:
  JV{v, +lo, hi} = j
  lo

def e6(+t: T10, +n: Nat, +acc: List<&2, Nat>) -> List<&2, Nat>:
  T10{a, b, c, d, +e0, +e1, +e2, +e3, +e4, +e5} = t
  Nat.sub(e0, n) <> Nat.sub(e1, n) <> Nat.sub(e2, n) <> Nat.sub(e3, n) <> Nat.sub(e4, n) <> Nat.sub(e5, n) <> acc

def bad10(ts: List<&2, T10>, +pt: B.Tb<&2, V.Point>, +n: Nat, +acc: List<&2, Nat>) -> List<&2, Nat>:
  match ts:
    case []: acc
    case +t <> +r: bad10(r, pt, n, Bool.pick(List<&2, Nat>, F64.is_lt(0.0f64, jv_lo(t10_jv(pt, t))), acc, e6(t, n, acc)))

type MX is Data:
  MX{ ms: List<&2, V.Point>, nl: Nat }

def fix10(f: Nat, done: Bool, +ts: List<&2, T10>, +ps: List<&2, V.Point>, +ls: List<&2, V.Point>, +n: Nat, +x: MX) -> MX:
  match f:
    case 0n: x
    case 1n+g:
      match done:
        case True{}: x
        case False{}:
          MX{+ms, +nl} = x
          +bad = sort_u(bad10(ts, B.tb_of(V.Point, List.append(&2, V.Point, ps, ms), origin()), n, []))
          fix10(g, n_nil(bad), ts, ps, ls, n, MX{revert(ms, ls, bad, 0n), Nat.add(nl, List.length(&2, Nat, bad))})

def mk_fx(+ts: List<&2, T10>, +ps: List<&2, V.Point>, +nn: Nat, +nb: Nat, +md: MD, +x: MX) -> TM:
  MX{+ms, +nl} = x
  mk_tm(ts, List.append(&2, V.Point, ps, ms), nn, nb, md, nl)

def t10_go(+ts: List<&2, T4>, +ps: List<&2, V.Point>, +n: Nat, +fs: List<&2, SO.Fd>) -> TM:
  +pt = B.tb_of(V.Point, ps, origin())
  +ea = assign(so_er(B.msort(~ER, ~er_cmp, t_ers(ts, 0n, []))), 0n, 0n, 0n, True{}, EA{[], []})
  +es = List.reverse(&2, EK, ea_es(ea))
  +rs = so_er(B.msort(~ER, ~ts_cmp, ea_rs(ea)))
  +bs = bedges(fc_bk(faces(ts)), [])
  +mj = mjoin(es, bs)
  +px = px_of(fs, pt)
  +mps = B.pmap_g(~MJ, ~PX, ~MP, ~mid_f, 8, px, mj)
  +t10 = build10(ts, rs, n)
  +ls = B.pmap_g(~MJ, ~PX, ~V.Point, ~lin_f, 256, px, mj)
  mk_fx(t10, ps, Nat.add(n, List.length(&2, EK, es)), mj_bd(mj, 0n), mp_stat(mps, MD{0n, 0.0f64}), fix10(4n, False{}, t10, ps, ls, n, MX{mp_ps(mps), 0n}))

def t10_of(+ts: List<&2, T4>, +pt: B.Tb<&2, V.Point>, +nn: Nat, +fs: List<&2, SO.Fd>) -> TM:
  +cm = compact(ts, pt, nn)
  t10_go(cm_ts(cm), cm_ps(cm), cm_n(cm), fs)

def t10_ns(+t: T10) -> List<&2, U32>:
  T10{+a, +b, +c, +d, +e0, +e1, +e2, +e3, +e4, +e5} = t
  [U32.from_nat(a), U32.from_nat(b), U32.from_nat(c), U32.from_nat(d), U32.from_nat(e0), U32.from_nat(e1), U32.from_nat(e2), U32.from_nat(e3),
    U32.from_nat(e4), U32.from_nat(e5)]

def mdev(+p: V.Point, +q: V.Point, +m: V.Point) -> F64:
  dlen(psub(m, padd(p, dsc(0.5f64, psub(q, p)))))

def p10_l(+p: P10) -> List<&2, V.Point>:
  P10{+a, +b, +c, +d, +e0, +e1, +e2, +e3, +e4, +e5} = p
  [a, b, c, d, e0, e1, e2, e3, e4, e5]

def p10_c(+p: P10) -> List<&2, V.Point>:
  P10{+a, +b, +c, +d, e0, e1, e2, e3, e4, e5} = p
  [a, b, c, d]

def p10_dev(+p: P10) -> F64:
  P10{+a, +b, +c, +d, +e0, +e1, +e2, +e3, +e4, +e5} = p
  F64.max(F64.max(F64.max(mdev(a, b, e0), mdev(b, c, e1)), F64.max(mdev(a, c, e2), mdev(a, d, e3))), F64.max(mdev(b, d, e4), mdev(c, d, e5)))

def fe_go(curved: Bool, +t: T10, +p: P10) -> F.EL:
  match curved:
    case True{}: F.EC{t10_ns(t), p10_l(p)}
    case False{}: F.el_of(t10_ns(t), p10_c(p))

def fe_el(+pt: B.Tb<&2, V.Point>, +tol: F64, +t: T10) -> F.EL:
  +p = p10(pt, t)
  fe_go(F64.is_lt(tol, p10_dev(p)), t, p)

def fe_els(ts: List<&2, T10>, +pt: B.Tb<&2, V.Point>, +tol: F64) -> List<&2, F.EL>:
  match ts:
    case []: []
    case +t <> r: fe_el(pt, tol, t) <> fe_els(r, pt, tol)

def ec_one(e: F.EL) -> Nat:
  match e:
    case F.EL{ns, g, v}: 0n
    case F.EC{ns, ps}: 1n

def n_ec(es: List<&2, F.EL>, +n: Nat) -> Nat:
  match es:
    case []: n
    case +e <> t: n_ec(t, Nat.add(n, ec_one(e)))

type TR is Data:
  TR{ ok: Bool, tm: TM, w: U64 }

def tm_mr(+r: MR, +ok: Bool, +w: U64, +fs: List<&2, SO.Fd>) -> TR:
  MR{+ok2, +w2, +nv, +nc, +ns, +ts, +pt} = r
  TR{Bool.and(ok, ok2), t10_of(ts, pt, Nat.add(nv, nc), fs), Bool.pick(U64, ok, Bool.pick(U64, ok2, 0u64, U64.add(3u64, U64.mul(4u64, w2))), w)}

def snap_mr(+r: MR, +fs: List<&2, SO.Fd>) -> MR:
  MR{+ok, +w, +nv, +nc, +ns, +ts, +pt} = r
  MR{ok, w, nv, nc, ns, ts, snap_pt(fs, ts, pt, Nat.add(nv, nc))}

def tm_gr(+fs: List<&2, SO.Fd>, +gr: GR, +ga: GS, +gb: GS, +span: F64) -> TR:
  GS{+oa, +wa, +sa} = ga
  GS{+ob, +wb, +sb} = gb
  tm_mr(snap_mr(mesh_gd(gd_of(gr, sa, sb), sa, sb, fs, span), fs), Bool.and(oa, ob),
    Bool.pick(U64, oa, U64.add(2u64, U64.mul(4u64, wb)), U64.add(1u64, U64.mul(4u64, wa))), fs)

def iw(+i: I.I) -> F64:
  F64.sub(I.i_hi(i), I.i_lo(i))

def span_of(+bb: List<&2, I.I>) -> F64:
  F64.mul(4.0f64, F64.add(F64.add(iw(X.vn(bb, 0n)), iw(X.vn(bb, 1n))), iw(X.vn(bb, 2n))))

def tm_at(+fs: List<&2, SO.Fd>, +h: F64, +k: F64) -> TR:
  +bb = SO.bbox(fs, [])
  +gr = grid_k(bb, h, k)
  tm_gr(fs, gr, signs_a(fs, gr), signs_b(fs, gr), span_of(bb))

def tr_okv(+t: TR) -> Bool:
  TR{+ok, tm, w} = t
  ok

def tm_c3(ok: Bool, +t: TR, +fs: List<&2, SO.Fd>, +h: F64) -> TR:
  match ok:
    case True{}: t
    case False{}: tm_at(fs, h, 4.0f64)

def tm_s3(+t: TR, +fs: List<&2, SO.Fd>, +h: F64) -> TR:
  tm_c3(tr_okv(t), t, fs, h)

def tm_c2(ok: Bool, +t: TR, +fs: List<&2, SO.Fd>, +h: F64) -> TR:
  match ok:
    case True{}: t
    case False{}: tm_s3(tm_at(fs, h, 3.0f64), fs, h)

def tm_s2(+t: TR, +fs: List<&2, SO.Fd>, +h: F64) -> TR:
  tm_c2(tr_okv(t), t, fs, h)

def tm_c1(ok: Bool, +t: TR, +fs: List<&2, SO.Fd>, +h: F64) -> TR:
  match ok:
    case True{}: t
    case False{}: tm_s2(tm_at(fs, h, 2.0f64), fs, h)

def tm_s1(+t: TR, +fs: List<&2, SO.Fd>, +h: F64) -> TR:
  tm_c1(tr_okv(t), t, fs, h)

def tm_c0(ok: Bool, +t: TR, +fs: List<&2, SO.Fd>, +h: F64) -> TR:
  match ok:
    case True{}: t
    case False{}: tm_s1(tm_at(fs, h, 1.0f64), fs, h)

def tm_of(+fs: List<&2, SO.Fd>, +h: F64) -> TR:
  +t = tm_at(fs, h, 0.0f64)
  tm_c0(tr_okv(t), t, fs, h)
