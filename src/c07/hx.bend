import Base
import ../c00/types.bend as T
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c04/types.bend as Ty
import ../c06/iv.bend as I
import ./ivx.bend as X
import ./rb.bend as R
import ./im.bend as M
import ./ss.bend as SS
import ../k1/sf.bend as KS

type HxRc is Data:
  HxRc{ n: Nat, st: U64 }

type Iv2 is Data:
  Iv2{ ok: Bool, lo: F64, hi: F64 }

type IvPair is Data:
  IvPair{ a: Iv2, b: Iv2 }

def hxrc_n(+r: HxRc) -> Nat:
  HxRc{+n, st} = r
  n

def hxrc_st(+r: HxRc) -> U64:
  HxRc{n, +st} = r
  st

def hxrc_add(+a: HxRc, +b: HxRc) -> HxRc:
  HxRc{+na, +sa} = a
  HxRc{+nb, +sb} = b
  HxRc{Nat.add(na, nb), U64.max(sa, sb)}

def hx_unbox(gs: List<&2, G.GVal>) -> G.Helicoid:
  KS.ghx(gs)

def sh_unbox1(+g: G.GVal) -> G.SpiralHelix:
  match g:
    case G.GV_sh{w}: w
    case _: G.Sh{V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Dr{1.0f64, 0.0f64, 0.0f64}, V.Dr{0.0f64, 1.0f64, 0.0f64}, V.Dr{0.0f64, 0.0f64, 1.0f64}, 1.0f64, 0.0f64, 0.0f64, 1.0f64}

def sh_unbox(gs: List<&2, G.GVal>) -> G.SpiralHelix:
  match gs:
    case []: sh_unbox1(G.GV_f{0.0f64})
    case +h <> t: sh_unbox1(h)

def hx_pt(+w: G.Helicoid, +t: F64, +s: F64) -> V.Point:
  G.Hx{+o, +u, +v, +a, +c, +r0, +z0, +dr, +dz} = w
  +r = F64.add(r0, F64.mul(dr, s))
  +z = F64.add(F64.add(z0, F64.mul(dz, s)), F64.mul(c, t))
  KS.padd(KS.padd(KS.padd(o, F64.mul(r, KS.fcos(t)), u), F64.mul(r, KS.fsin(t)), v), z, a)

def hx_nrm_raw(+w: G.Helicoid, +t: F64, +s: F64) -> V.Dir:
  G.Hx{o, +u, +v, +a, +c, +r0, z0, +dr, +dz} = w
  +r = F64.add(r0, F64.mul(dr, s))
  +ct = KS.fcos(t)
  +st = KS.fsin(t)
  +er = KS.dadd(KS.dscale(ct, u), st, v)
  +et = KS.dadd(KS.dscale(F64.neg(st), u), ct, v)
  KS.dadd(KS.dadd(KS.dscale(F64.mul(r, dz), er), F64.mul(c, dr), et), F64.neg(F64.mul(r, dr)), a)

def hx_nrm(+w: G.Helicoid, +t: F64, +s: F64) -> V.Dir:
  KS.dunit(hx_nrm_raw(w, t, s))

def sh_pt(+w: G.SpiralHelix, +t: F64) -> V.Point:
  G.Sh{+o, +u, +v, +a, +r0, +kr, +z0, +kz} = w
  +r = F64.add(r0, F64.mul(kr, t))
  KS.padd(KS.padd(KS.padd(o, F64.mul(r, KS.fcos(t)), u), F64.mul(r, KS.fsin(t)), v), F64.add(z0, F64.mul(kz, t)), a)

def sh_der(+w: G.SpiralHelix, +t: F64) -> V.Dir:
  G.Sh{o, +u, +v, +a, +r0, +kr, z0, +kz} = w
  +r = F64.add(r0, F64.mul(kr, t))
  +ct = KS.fcos(t)
  +st = KS.fsin(t)
  KS.dadd(KS.dadd(KS.dscale(F64.sub(F64.mul(kr, ct), F64.mul(r, st)), u),
    F64.add(F64.mul(kr, st), F64.mul(r, ct)), v), kz, a)

def hx_rlo(+w: G.Helicoid) -> F64:
  G.Hx{o, u, v, a, c, +r0, z0, +dr, dz} = w
  F64.min(r0, F64.add(r0, dr))

def hx_rhi(+w: G.Helicoid) -> F64:
  G.Hx{o, u, v, a, c, +r0, z0, +dr, dz} = w
  F64.max(r0, F64.add(r0, dr))

def z_join(+acc: V.Vec2, +z: F64) -> V.Vec2:
  V.V2{F64.min(V.v2_x(acc), z), F64.max(V.v2_y(acc), z)}

def z_pt(+o: V.Point, +a: V.Dir, +p: V.Point) -> F64:
  KS.dot(KS.psub(p, o), a)

def z_ce(+ce: Ty.Coedge, +x: Ty.Ix, +o: V.Point, +a: V.Dir, +acc: V.Vec2) -> V.Vec2:
  +ed = Ty.tres_ed(Ty.ix_ed(x, Ty.ce_edge(ce)))
  +p0 = Ty.vx_p(Ty.tres_vx(Ty.ix_vx(x, Ty.ed_v0(ed))))
  +p1 = Ty.vx_p(Ty.tres_vx(Ty.ix_vx(x, Ty.ed_v1(ed))))
  z_join(z_join(acc, z_pt(o, a, p0)), z_pt(o, a, p1))

def z_ces(hs: List<&2, Ty.HCoedge>, +x: Ty.Ix, +o: V.Point, +a: V.Dir, +acc: V.Vec2) -> V.Vec2:
  match hs:
    case []: acc
    case +h <> +t: z_ces(t, x, o, a, z_ce(Ty.tres_ce(Ty.ix_ce(x, h)), x, o, a, acc))

def z_lps(ls: List<&2, Ty.HLoop>, +x: Ty.Ix, +o: V.Point, +a: V.Dir, +acc: V.Vec2) -> V.Vec2:
  match ls:
    case []: acc
    case +h <> +t: z_lps(t, x, o, a, z_ces(Ty.lp_ces(Ty.tres_lp(Ty.ix_lp(x, h))), x, o, a, acc))

def hx_zspan(+w: G.Helicoid, +fa: Ty.Face, +x: Ty.Ix) -> V.Vec2:
  G.Hx{+o, u, v, +a, c, r0, z0, dr, dz} = w
  +r = z_lps(Ty.fa_loops(fa), x, o, a, V.V2{1.0e300f64, F64.neg(1.0e300f64)})
  Bool.pick(V.Vec2, F64.is_le(V.v2_x(r), V.v2_y(r)), r, V.V2{0.0f64, 0.0f64})

def hx_t_span(+w: G.Helicoid, +z0: F64, +z1: F64) -> V.Vec2:
  G.Hx{o, u, v, a, +c, r0, +hz0, dr, +dz} = w
  +t0 = F64.div(F64.sub(z0, hz0), c)
  +t1 = F64.div(F64.sub(z0, F64.add(hz0, dz)), c)
  +t2 = F64.div(F64.sub(z1, hz0), c)
  +t3 = F64.div(F64.sub(z1, F64.add(hz0, dz)), c)
  V.V2{F64.min(F64.min(t0, t1), F64.min(t2, t3)), F64.max(F64.max(t0, t1), F64.max(t2, t3))}

def hx_ax_iv(+oc: F64, +uc: F64, +vc: F64, +ac: F64, +rmax: F64, +z0: F64, +z1: F64) -> I.I:
  +rz = I.imul(I.I{z0, z1}, I.ipt(ac))
  +rr = F64.mul(rmax, F64.sqrt(F64.add(F64.mul(uc, uc), F64.mul(vc, vc))))
  +b = I.iadd(I.iadd(I.ipt(oc), rz), I.I{F64.neg(rr), rr})
  +pad = F64.mul(1.0e-11f64, F64.add(1.0f64, F64.max(F64.abs(I.i_lo(b)), F64.abs(I.i_hi(b)))))
  I.iwiden(b, pad)

def hx_bx(+w: G.Helicoid, +z0: F64, +z1: F64) -> List<&2, I.I>:
  G.Hx{+o, +u, +v, +a, c, +r0, hz0, +dr, dz} = w
  +rmax = F64.max(F64.abs(r0), F64.abs(F64.add(r0, dr)))
  [hx_ax_iv(KS.px(o), KS.dx(u), KS.dx(v), KS.dx(a), rmax, z0, z1),
    hx_ax_iv(KS.py(o), KS.dy(u), KS.dy(v), KS.dy(a), rmax, z0, z1),
    hx_ax_iv(KS.pz(o), KS.dz(u), KS.dz(v), KS.dz(a), rmax, z0, z1)]

def isin_iv(+a: F64, +b: F64) -> I.I:
  +w = F64.sub(b, a)
  +tp = KS.two_pi()
  +hp = KS.half_pi()
  +k0 = KS.f_round(F64.div(F64.sub(a, hp), tp))
  +top = F64.add(hp, F64.mul(tp, k0))
  +top2 = F64.add(top, tp)
  +bot = F64.sub(top, KS.pi())
  +bot2 = F64.add(bot, tp)
  +hmax = Bool.or(Bool.and(F64.is_le(a, top), F64.is_le(top, b)), Bool.and(F64.is_le(a, top2), F64.is_le(top2, b)))
  +hmin = Bool.or(Bool.and(F64.is_le(a, bot), F64.is_le(bot, b)), Bool.and(F64.is_le(a, bot2), F64.is_le(bot2, b)))
  +sa = KS.fsin(a)
  +sb = KS.fsin(b)
  +lo = Bool.pick(F64, Bool.or(F64.is_le(tp, w), hmin), F64.neg(1.0f64), F64.min(sa, sb))
  +hi = Bool.pick(F64, Bool.or(F64.is_le(tp, w), hmax), 1.0f64, F64.max(sa, sb))
  I.I{F64.max(F64.neg(1.0f64), F64.sub(lo, 1.0e-13f64)), F64.min(1.0f64, F64.add(hi, 1.0e-13f64))}

def icos_iv(+a: F64, +b: F64) -> I.I:
  +hp = KS.half_pi()
  isin_iv(F64.add(a, hp), F64.add(b, hp))

def iv_clip(+x: I.I, +lo: F64, +hi: F64) -> I.I:
  +a = F64.max(I.i_lo(x), lo)
  +b = F64.min(I.i_hi(x), hi)
  Bool.pick(I.I, F64.is_le(a, b), I.I{a, b}, x)

def iv_mk(+a: F64, +b: F64) -> I.I:
  I.I{a, b}

def hx_sub_bx(+w: G.Helicoid, +z0: F64, +z1: F64, +t0: F64, +t1: F64, +s0: F64, +s1: F64) -> List<&2, I.I>:
  G.Hx{+o, +u, +v, +a, +c, +r0, +hz0, +dr, +dz} = w
  +si = iv_mk(s0, s1)
  +ti = iv_mk(t0, t1)
  +ri = I.iadd(I.ipt(r0), I.imul(I.ipt(dr), si))
  +zi = iv_clip(I.iadd(I.iadd(I.ipt(hz0), I.imul(I.ipt(dz), si)), I.imul(I.ipt(c), ti)), z0, z1)
  +ci = icos_iv(t0, t1)
  +sni = isin_iv(t0, t1)
  +rc = I.imul(ri, ci)
  +rs = I.imul(ri, sni)
  +ox = I.iadd(I.ipt(KS.px(o)), I.iadd(I.iadd(I.imul(rc, I.ipt(KS.dx(u))), I.imul(rs, I.ipt(KS.dx(v)))), I.imul(zi, I.ipt(KS.dx(a)))))
  +oy = I.iadd(I.ipt(KS.py(o)), I.iadd(I.iadd(I.imul(rc, I.ipt(KS.dy(u))), I.imul(rs, I.ipt(KS.dy(v)))), I.imul(zi, I.ipt(KS.dy(a)))))
  +oz = I.iadd(I.ipt(KS.pz(o)), I.iadd(I.iadd(I.imul(rc, I.ipt(KS.dz(u))), I.imul(rs, I.ipt(KS.dz(v)))), I.imul(zi, I.ipt(KS.dz(a)))))
  [ox, oy, oz]

def sh_sub_bx(+w: G.SpiralHelix, +t0: F64, +t1: F64) -> List<&2, I.I>:
  G.Sh{+o, +u, +v, +a, +r0, +kr, +z0, +kz} = w
  +ti = iv_mk(t0, t1)
  +ri = I.iadd(I.ipt(r0), I.imul(I.ipt(kr), ti))
  +zi = I.iadd(I.ipt(z0), I.imul(I.ipt(kz), ti))
  +rc = I.imul(ri, icos_iv(t0, t1))
  +rs = I.imul(ri, isin_iv(t0, t1))
  +ox = I.iadd(I.ipt(KS.px(o)), I.iadd(I.iadd(I.imul(rc, I.ipt(KS.dx(u))), I.imul(rs, I.ipt(KS.dx(v)))), I.imul(zi, I.ipt(KS.dx(a)))))
  +oy = I.iadd(I.ipt(KS.py(o)), I.iadd(I.iadd(I.imul(rc, I.ipt(KS.dy(u))), I.imul(rs, I.ipt(KS.dy(v)))), I.imul(zi, I.ipt(KS.dy(a)))))
  +oz = I.iadd(I.ipt(KS.pz(o)), I.iadd(I.iadd(I.imul(rc, I.ipt(KS.dz(u))), I.imul(rs, I.ipt(KS.dz(v)))), I.imul(zi, I.ipt(KS.dz(a)))))
  [ox, oy, oz]

def sh_cv1(+w: G.SpiralHelix, +ta: F64, +tb: F64) -> R.Cv:
  +dt = F64.sub(tb, ta)
  +h = F64.div(dt, 3.0f64)
  +p0 = sh_pt(w, ta)
  +p3 = sh_pt(w, tb)
  +p1 = KS.padd(p0, h, sh_der(w, ta))
  +p2 = KS.padd(p3, F64.neg(h), sh_der(w, tb))
  +ones = {[I.ipt(1.0f64), I.ipt(1.0f64), I.ipt(1.0f64), I.ipt(1.0f64)] : List<&2, I.I>}
  +rb = R.rb_mk([I.ipt(KS.px(p0)), I.ipt(KS.px(p1)), I.ipt(KS.px(p2)), I.ipt(KS.px(p3))],
    [I.ipt(KS.py(p0)), I.ipt(KS.py(p1)), I.ipt(KS.py(p2)), I.ipt(KS.py(p3))],
    [I.ipt(KS.pz(p0)), I.ipt(KS.pz(p1)), I.ipt(KS.pz(p2)), I.ipt(KS.pz(p3))], ones)
  R.Cv{rb, ta, tb}

def sh_cvs_go(n: Nat, +k: F64, +w: G.SpiralHelix, +lo: F64, +dt: F64) -> List<&2, R.Cv>:
  match n:
    case 0n: []
    case 1n+m:
      +ta = F64.add(lo, F64.mul(k, dt))
      +tb = F64.add(lo, F64.mul(F64.add(k, 1.0f64), dt))
      sh_cv1(w, ta, tb) <> sh_cvs_go(m, F64.add(k, 1.0f64), w, lo, dt)

def sh_to_cvs(+w: G.SpiralHelix, +lo: F64, +hi: F64) -> List<&2, R.Cv>:
  +span = F64.abs(F64.sub(hi, lo))
  +raw = U64.to_nat(F64.to_u64(F64.add(F64.div(span, 0.25f64), 1.0f64)))
  +n = Nat.max(4n, Nat.min(32n, raw))
  +nf = U64.to_f64(U64.from_nat(n))
  sh_cvs_go(n, 0.0f64, w, lo, F64.div(F64.sub(hi, lo), nf))

def hx_wrap_phi(+qz: F64, +hz0: F64, +c: F64, +th: F64, +dz: F64) -> F64:
  +p = F64.mul(KS.two_pi(), c)
  +raw = F64.sub(F64.sub(qz, hz0), F64.mul(c, th))
  +mid = F64.mul(0.5f64, dz)
  +k = KS.f_round(F64.div(F64.sub(raw, mid), p))
  F64.sub(raw, F64.mul(p, k))

def hx_on(+w: G.Helicoid, +z0: F64, +z1: F64, +q: V.Point, +eps: F64) -> Bool:
  G.Hx{+o, +u, +v, +a, +c, +r0, +hz0, +dr, +dz} = w
  +d = KS.psub(q, o)
  +qu = KS.dot(d, u)
  +qv = KS.dot(d, v)
  +qz = KS.dot(d, a)
  +r = F64.sqrt(F64.add(F64.mul(qu, qu), F64.mul(qv, qv)))
  +th = KS.fatan2(qv, qu)
  +phi = hx_wrap_phi(qz, hz0, c, th, dz)
  +l2 = F64.add(F64.mul(dr, dr), F64.mul(dz, dz))
  +s = F64.div(F64.add(F64.mul(F64.sub(r, r0), dr), F64.mul(phi, dz)), l2)
  +sc = F64.max(0.0f64, F64.min(1.0f64, s))
  +er = F64.sub(r, F64.add(r0, F64.mul(dr, sc)))
  +ep = F64.sub(phi, F64.mul(dz, sc))
  +dmer = F64.sqrt(F64.add(F64.mul(er, er), F64.mul(ep, ep)))
  +zok = Bool.and(F64.is_le(F64.sub(z0, eps), qz), F64.is_le(qz, F64.add(z1, eps)))
  Bool.and(zok, Bool.and(F64.is_lt(0.0f64, l2), F64.is_le(dmer, eps)))

def hx_dist_lb(+w: G.Helicoid, +z0: F64, +z1: F64, +q: V.Point) -> F64:
  G.Hx{+o, +u, +v, +a, c, +r0, hz0, +dr, dz} = w
  +d = KS.psub(q, o)
  +qu = KS.dot(d, u)
  +qv = KS.dot(d, v)
  +qz = KS.dot(d, a)
  +r = F64.sqrt(F64.add(F64.mul(qu, qu), F64.mul(qv, qv)))
  +rlo = F64.min(r0, F64.add(r0, dr))
  +rhi = F64.max(r0, F64.add(r0, dr))
  +dz0 = F64.max(0.0f64, F64.max(F64.sub(z0, qz), F64.sub(qz, z1)))
  +dr0 = F64.max(0.0f64, F64.max(F64.sub(rlo, r), F64.sub(r, rhi)))
  F64.sqrt(F64.add(F64.mul(dz0, dz0), F64.mul(dr0, dr0)))

def hx_cand_k(+w: G.Helicoid, +z0: F64, +z1: F64, +r: F64, +th: F64, +qz: F64, +k: F64) -> V.Point:
  G.Hx{o, u, v, a, +c, +r0, +hz0, +dr, +dz} = w
  +tk = F64.add(th, F64.mul(KS.two_pi(), k))
  +phi = F64.sub(F64.sub(qz, hz0), F64.mul(c, tk))
  +l2 = F64.add(F64.mul(dr, dr), F64.mul(dz, dz))
  +s0 = F64.max(0.0f64, F64.min(1.0f64, F64.div(F64.add(F64.mul(F64.sub(r, r0), dr), F64.mul(phi, dz)), l2)))
  +zc = F64.add(F64.add(hz0, F64.mul(dz, s0)), F64.mul(c, tk))
  +zcl = F64.max(z0, F64.min(z1, zc))
  +tf = F64.div(F64.sub(zcl, F64.add(hz0, F64.mul(dz, s0))), c)
  hx_pt(w, tf, s0)

def p_best(+q: V.Point, +a: V.Point, +b: V.Point) -> V.Point:
  Bool.pick(V.Point, F64.is_lt(KS.dist(q, b), KS.dist(q, a)), b, a)

def hx_closest(+w: G.Helicoid, +z0: F64, +z1: F64, +q: V.Point) -> V.Point:
  G.Hx{+o, +u, +v, +a, +c, r0, +hz0, dr, +dz} = w
  +d = KS.psub(q, o)
  +qu = KS.dot(d, u)
  +qv = KS.dot(d, v)
  +qz = KS.dot(d, a)
  +r = F64.sqrt(F64.add(F64.mul(qu, qu), F64.mul(qv, qv)))
  +th = KS.fatan2(qv, qu)
  +p = F64.mul(KS.two_pi(), c)
  +raw = F64.sub(F64.sub(qz, hz0), F64.mul(c, th))
  +k0 = KS.f_round(F64.div(F64.sub(raw, F64.mul(0.5f64, dz)), p))
  +p0 = hx_cand_k(w, z0, z1, r, th, qz, k0)
  +p1 = hx_cand_k(w, z0, z1, r, th, qz, F64.sub(k0, 1.0f64))
  +p2 = hx_cand_k(w, z0, z1, r, th, qz, F64.add(k0, 1.0f64))
  p_best(q, p_best(q, p0, p1), p2)

def hx_cell_phase(+ui: I.I, +vi: I.I, +zi: I.I, +ri: I.I, +w: G.Helicoid) -> Bool:
  G.Hx{o, u, v, a, +c, +r0, +hz0, +dr, +dz} = w
  +has0 = Bool.and(Bool.and(F64.is_le(I.i_lo(ui), 0.0f64), F64.is_le(0.0f64, I.i_hi(ui))),
    Bool.and(F64.is_le(I.i_lo(vi), 0.0f64), F64.is_le(0.0f64, I.i_hi(vi))))
  +a0 = KS.fatan2(I.i_lo(vi), I.i_lo(ui))
  +a1 = KS.fatan2(I.i_lo(vi), I.i_hi(ui))
  +a2 = KS.fatan2(I.i_hi(vi), I.i_lo(ui))
  +a3 = KS.fatan2(I.i_hi(vi), I.i_hi(ui))
  +d1 = KS.ang_diff(a0, a1)
  +d2 = KS.ang_diff(a0, a2)
  +d3 = KS.ang_diff(a0, a3)
  +tlo = F64.add(a0, F64.min(0.0f64, F64.min(d1, F64.min(d2, d3))))
  +thi = F64.add(a0, F64.max(0.0f64, F64.max(d1, F64.max(d2, d3))))
  +th = I.iwiden(I.I{tlo, thi}, 1.0e-12f64)
  +sr = Bool.pick(I.I, F64.is_eq(dr, 0.0f64), I.I{0.0f64, 1.0f64},
    iv_clip(I.idiv(I.isub(ri, I.ipt(r0)), I.ipt(dr)), 0.0f64, 1.0f64))
  +phi = I.isub(I.isub(I.isub(zi, I.ipt(hz0)), I.imul(I.ipt(c), th)), I.imul(I.ipt(dz), sr))
  +p = F64.mul(KS.two_pi(), c)
  +ki = I.idiv(phi, I.ipt(p))
  +klo = I.i_lo(ki)
  +khi = I.i_hi(ki)
  +r0k = KS.f_round(klo)
  +hitk = Bool.or(Bool.and(F64.is_le(klo, r0k), F64.is_le(r0k, khi)),
    Bool.or(Bool.and(F64.is_le(klo, F64.add(r0k, 1.0f64)), F64.is_le(F64.add(r0k, 1.0f64), khi)),
      F64.is_le(1.0f64, F64.sub(khi, klo))))
  Bool.or(has0, hitk)

def hx_cell_hit(+w: G.Helicoid, +z0: F64, +z1: F64, +cell: List<&2, I.I>) -> Bool:
  G.Hx{+o, +u, +v, +a, c, +r0, hz0, +dr, dz} = w
  +dv = X.vsub(cell, M.p3(o))
  +ui = X.vdot(dv, M.d3(u))
  +vi = X.vdot(dv, M.d3(v))
  +zi = X.vdot(dv, M.d3(a))
  +zok = Bool.and(F64.is_le(I.i_lo(zi), z1), F64.is_le(z0, I.i_hi(zi)))
  +r2 = I.iadd(I.isq(ui), I.isq(vi))
  +ri = I.isqrt(I.I{F64.max(0.0f64, I.i_lo(r2)), F64.max(0.0f64, I.i_hi(r2))})
  +rlo = F64.min(r0, F64.add(r0, dr))
  +rhi = F64.max(r0, F64.add(r0, dr))
  +rok = Bool.and(F64.is_le(I.i_lo(ri), rhi), F64.is_le(rlo, I.i_hi(ri)))
  Bool.and(Bool.and(zok, rok), hx_cell_phase(ui, vi, zi, ri, w))

def hx_shell_clear_bx(+w: G.Helicoid, +z0: F64, +z1: F64, +bx: List<&2, I.I>) -> Bool:
  G.Hx{+o, +u, +v, +a, c, +r0, hz0, +dr, dz} = w
  +dv = X.vsub(bx, M.p3(o))
  +ui = X.vdot(dv, M.d3(u))
  +vi = X.vdot(dv, M.d3(v))
  +zi = X.vdot(dv, M.d3(a))
  +eps = {1.0e-7f64 : F64}
  +zout = Bool.or(F64.is_lt(I.i_hi(zi), F64.sub(z0, eps)), F64.is_lt(F64.add(z1, eps), I.i_lo(zi)))
  +r2 = I.iadd(I.isq(ui), I.isq(vi))
  +ri = I.isqrt(I.I{F64.max(0.0f64, I.i_lo(r2)), F64.max(0.0f64, I.i_hi(r2))})
  +rlo = F64.min(r0, F64.add(r0, dr))
  +rhi = F64.max(r0, F64.add(r0, dr))
  +rout = Bool.or(F64.is_lt(I.i_hi(ri), F64.sub(rlo, eps)), F64.is_lt(F64.add(rhi, eps), I.i_lo(ri)))
  Bool.or(zout, rout)

def iv2_empty() -> Iv2:
  Iv2{False{}, 1.0f64, 0.0f64}

def iv2_ok(+x: Iv2) -> Bool:
  Iv2{+ok, lo, hi} = x
  ok

def iv2_lo(+x: Iv2) -> F64:
  Iv2{ok, +lo, hi} = x
  lo

def iv2_hi(+x: Iv2) -> F64:
  Iv2{ok, lo, +hi} = x
  hi

def iv2_clip(+x: Iv2, +a: F64, +b: F64) -> Iv2:
  Iv2{+ok, +lo, +hi} = x
  +nlo = F64.max(lo, a)
  +nhi = F64.min(hi, b)
  Bool.pick(Iv2, Bool.and(ok, F64.is_le(nlo, nhi)), Iv2{True{}, nlo, nhi}, iv2_empty())

def slab_iv(+pz: F64, +dz: F64, +z0: F64, +z1: F64, +tmax: F64) -> Iv2:
  +pad = {1.0e-9f64 : F64}
  +a0 = F64.sub(z0, pad)
  +a1 = F64.add(z1, pad)
  +flat = F64.is_lt(F64.abs(dz), 1.0e-300f64)
  +t0 = F64.div(F64.sub(a0, pz), dz)
  +t1 = F64.div(F64.sub(a1, pz), dz)
  +lo = F64.max(0.0f64, F64.min(t0, t1))
  +hi = F64.min(tmax, F64.max(t0, t1))
  Bool.pick(Iv2, flat,
    Bool.pick(Iv2, Bool.and(F64.is_le(a0, pz), F64.is_le(pz, a1)), Iv2{True{}, 0.0f64, tmax}, iv2_empty()),
    Bool.pick(Iv2, F64.is_le(lo, hi), Iv2{True{}, lo, hi}, iv2_empty()))

def cyl_iv(+px: F64, +py: F64, +dx: F64, +dy: F64, +r: F64, +dom: Iv2) -> Iv2:
  +aa = F64.add(F64.mul(dx, dx), F64.mul(dy, dy))
  +bb = F64.add(F64.mul(px, dx), F64.mul(py, dy))
  +cc = F64.sub(F64.add(F64.mul(px, px), F64.mul(py, py)), F64.mul(r, r))
  +disc = F64.sub(F64.mul(bb, bb), F64.mul(aa, cc))
  +sq = F64.sqrt(F64.max(0.0f64, disc))
  +t0 = F64.div(F64.sub(F64.neg(bb), sq), aa)
  +t1 = F64.div(F64.add(F64.neg(bb), sq), aa)
  Bool.pick(Iv2, F64.is_lt(aa, 1.0e-300f64),
    Bool.pick(Iv2, F64.is_le(cc, 0.0f64), dom, iv2_empty()),
    Bool.pick(Iv2, F64.is_lt(disc, 0.0f64), iv2_empty(), iv2_clip(dom, t0, t1)))

def ann_ivs(+px: F64, +py: F64, +dx: F64, +dy: F64, +rlo: F64, +rhi: F64, +dom: Iv2) -> IvPair:
  +pad = {1.0e-9f64 : F64}
  +out = cyl_iv(px, py, dx, dy, F64.add(rhi, pad), dom)
  +r2 = F64.max(0.0f64, F64.sub(rlo, pad))
  +inn = cyl_iv(px, py, dx, dy, r2, out)
  Bool.pick(IvPair, Bool.not(iv2_ok(out)), IvPair{iv2_empty(), iv2_empty()},
    Bool.pick(IvPair, Bool.not(iv2_ok(inn)), IvPair{out, iv2_empty()},
      IvPair{iv2_clip(out, iv2_lo(out), iv2_lo(inn)), iv2_clip(out, iv2_hi(inn), iv2_hi(out))}))

def ray_cyl_root(+lam: F64, +tmax: F64, +px: F64, +py: F64, +pz: F64, +dx: F64, +dy: F64, +dz: F64,
    +z0: F64, +z1: F64, +hz0: F64, +c: F64, +hdz: F64, +self: Bool, +e0: F64) -> HxRc:
  +ok_rng = Bool.and(F64.is_le(0.0f64, lam), F64.is_le(lam, tmax))
  +skip_self = Bool.and(self, F64.is_le(lam, e0))
  +qx = F64.add(px, F64.mul(lam, dx))
  +qy = F64.add(py, F64.mul(lam, dy))
  +qz = F64.add(pz, F64.mul(lam, dz))
  +eps = {1.0e-9f64 : F64}
  +zin = Bool.and(F64.is_le(F64.sub(z0, eps), qz), F64.is_le(qz, F64.add(z1, eps)))
  +zgr = Bool.or(F64.is_le(F64.abs(F64.sub(qz, z0)), eps), F64.is_le(F64.abs(F64.sub(qz, z1)), eps))
  +th = KS.fatan2(qy, qx)
  +phi = hx_wrap_phi(qz, hz0, c, th, hdz)
  +s = F64.div(phi, hdz)
  +seps = {1.0e-9f64 : F64}
  +sin_ = Bool.and(F64.is_le(F64.neg(seps), s), F64.is_le(s, F64.add(1.0f64, seps)))
  +sgr = Bool.or(F64.is_le(F64.abs(s), seps), F64.is_le(F64.abs(F64.sub(s, 1.0f64)), seps))
  Bool.pick(HxRc, Bool.or(Bool.not(ok_rng), skip_self), HxRc{0n, 0u64},
    Bool.pick(HxRc, Bool.and(zin, sin_),
      Bool.pick(HxRc, Bool.or(zgr, sgr), HxRc{0n, 2u64},
        Bool.pick(HxRc, F64.is_le(lam, e0), HxRc{0n, 1u64}, HxRc{1n, 0u64})),
      HxRc{0n, 0u64}))

def hx_ray_band(+px: F64, +py: F64, +pz: F64, +dx: F64, +dy: F64, +dz: F64, +r0: F64,
    +z0: F64, +z1: F64, +hz0: F64, +c: F64, +hdz: F64, +tmax: F64, +self: Bool, +e0: F64) -> HxRc:
  +aa = F64.add(F64.mul(dx, dx), F64.mul(dy, dy))
  +bb = F64.add(F64.mul(px, dx), F64.mul(py, dy))
  +cc = F64.sub(F64.add(F64.mul(px, px), F64.mul(py, py)), F64.mul(r0, r0))
  +disc = F64.sub(F64.mul(bb, bb), F64.mul(aa, cc))
  +tol = F64.mul(1.0e-10f64, F64.mul(aa, F64.max(1.0f64, F64.mul(r0, r0))))
  +sq = F64.sqrt(F64.max(0.0f64, disc))
  +t0 = F64.div(F64.sub(F64.neg(bb), sq), aa)
  +t1 = F64.div(F64.add(F64.neg(bb), sq), aa)
  Bool.pick(HxRc, F64.is_lt(aa, 1.0e-20f64),
    Bool.pick(HxRc, F64.is_le(F64.abs(cc), F64.mul(1.0e-8f64, F64.max(1.0f64, F64.mul(r0, r0)))), HxRc{0n, 2u64}, HxRc{0n, 0u64}),
    Bool.pick(HxRc, F64.is_lt(disc, F64.neg(tol)), HxRc{0n, 0u64},
      Bool.pick(HxRc, F64.is_le(disc, tol), HxRc{0n, 2u64},
        hxrc_add(ray_cyl_root(t0, tmax, px, py, pz, dx, dy, dz, z0, z1, hz0, c, hdz, self, e0),
          ray_cyl_root(t1, tmax, px, py, pz, dx, dy, dz, z0, z1, hz0, c, hdz, self, e0)))))

def fl_g(+lam: F64, +px: F64, +py: F64, +pz: F64, +dx: F64, +dy: F64, +dz: F64,
    +r0: F64, +hz0: F64, +c: F64, +slope: F64, +tref: F64) -> F64:
  +qx = F64.add(px, F64.mul(lam, dx))
  +qy = F64.add(py, F64.mul(lam, dy))
  +qz = F64.add(pz, F64.mul(lam, dz))
  +r = F64.sqrt(F64.add(F64.mul(qx, qx), F64.mul(qy, qy)))
  +th = F64.add(tref, KS.ang_diff(tref, KS.fatan2(qy, qx)))
  F64.sub(F64.sub(F64.sub(qz, hz0), F64.mul(slope, F64.sub(r, r0))), F64.mul(c, th))

def fl_gp(+lam: F64, +px: F64, +py: F64, +dx: F64, +dy: F64, +dz: F64, +c: F64, +slope: F64) -> F64:
  +qx = F64.add(px, F64.mul(lam, dx))
  +qy = F64.add(py, F64.mul(lam, dy))
  +r2 = F64.add(F64.mul(qx, qx), F64.mul(qy, qy))
  +r = F64.sqrt(r2)
  +rp = F64.div(F64.add(F64.mul(qx, dx), F64.mul(qy, dy)), r)
  +tp = F64.div(F64.sub(F64.mul(qx, dy), F64.mul(qy, dx)), r2)
  F64.sub(F64.sub(dz, F64.mul(slope, rp)), F64.mul(c, tp))

def fl_gp_iv(+la: F64, +lb: F64, +px: F64, +py: F64, +dx: F64, +dy: F64, +dz: F64, +c: F64, +slope: F64) -> I.I:
  +li = iv_mk(la, lb)
  +qx = I.iadd(I.ipt(px), I.imul(li, I.ipt(dx)))
  +qy = I.iadd(I.ipt(py), I.imul(li, I.ipt(dy)))
  +r2 = I.iadd(I.isq(qx), I.isq(qy))
  +r = I.isqrt(I.I{F64.max(1.0e-30f64, I.i_lo(r2)), F64.max(1.0e-30f64, I.i_hi(r2))})
  +rp = I.idiv(I.iadd(I.imul(qx, I.ipt(dx)), I.imul(qy, I.ipt(dy))), r)
  +hh = F64.sub(F64.mul(px, dy), F64.mul(py, dx))
  +tp = I.idiv(I.ipt(hh), I.I{F64.max(1.0e-30f64, I.i_lo(r2)), F64.max(1.0e-30f64, I.i_hi(r2))})
  I.isub(I.isub(I.ipt(dz), I.imul(I.ipt(slope), rp)), I.imul(I.ipt(c), tp))

def fl_g_iv(+la: F64, +lb: F64, +px: F64, +py: F64, +pz: F64, +dx: F64, +dy: F64, +dz: F64,
    +r0: F64, +hz0: F64, +c: F64, +slope: F64, +tref: F64) -> I.I:
  +m = F64.mul(0.5f64, F64.add(la, lb))
  +hw = F64.mul(0.5f64, F64.sub(lb, la))
  +gm = fl_g(m, px, py, pz, dx, dy, dz, r0, hz0, c, slope, tref)
  +gp = fl_gp_iv(la, lb, px, py, dx, dy, dz, c, slope)
  +b = I.iadd(I.ipt(gm), I.imul(gp, I.I{F64.neg(hw), hw}))
  I.iwiden(b, 1.0e-12f64)

def fl_refine(n: Nat, +la: F64, +lb: F64, +fa: F64, +px: F64, +py: F64, +pz: F64, +dx: F64, +dy: F64, +dz: F64,
    +r0: F64, +hz0: F64, +c: F64, +slope: F64, +tref: F64, +pk: F64) -> F64:
  match n:
    case 0n: F64.mul(0.5f64, F64.add(la, lb))
    case 1n+m:
      +mid = F64.mul(0.5f64, F64.add(la, lb))
      +fm = F64.sub(fl_g(mid, px, py, pz, dx, dy, dz, r0, hz0, c, slope, tref), pk)
      +same = F64.is_le(0.0f64, F64.mul(fa, fm))
      fl_refine(m, Bool.pick(F64, same, mid, la), Bool.pick(F64, same, lb, mid),
        Bool.pick(F64, same, fm, fa), px, py, pz, dx, dy, dz, r0, hz0, c, slope, tref, pk)

def fl_check_root(+lam: F64, +px: F64, +py: F64, +pz: F64, +dx: F64, +dy: F64, +dz: F64,
    +r0: F64, +hdr: F64, +z0: F64, +z1: F64, +self: Bool, +e0: F64) -> HxRc:
  +skip_self = Bool.and(self, F64.is_le(lam, e0))
  +qx = F64.add(px, F64.mul(lam, dx))
  +qy = F64.add(py, F64.mul(lam, dy))
  +qz = F64.add(pz, F64.mul(lam, dz))
  +r = F64.sqrt(F64.add(F64.mul(qx, qx), F64.mul(qy, qy)))
  +s = F64.div(F64.sub(r, r0), hdr)
  +eps = {1.0e-9f64 : F64}
  +zin = Bool.and(F64.is_le(F64.sub(z0, eps), qz), F64.is_le(qz, F64.add(z1, eps)))
  +zgr = Bool.or(F64.is_le(F64.abs(F64.sub(qz, z0)), eps), F64.is_le(F64.abs(F64.sub(qz, z1)), eps))
  +sin_ = Bool.and(F64.is_le(F64.neg(eps), s), F64.is_le(s, F64.add(1.0f64, eps)))
  +sgr = Bool.or(F64.is_le(F64.abs(s), eps), F64.is_le(F64.abs(F64.sub(s, 1.0f64)), eps))
  Bool.pick(HxRc, skip_self, HxRc{0n, 0u64},
    Bool.pick(HxRc, Bool.and(zin, sin_),
      Bool.pick(HxRc, Bool.or(zgr, sgr), HxRc{0n, 2u64},
        Bool.pick(HxRc, F64.is_le(lam, e0), HxRc{0n, 1u64}, HxRc{1n, 0u64})),
      HxRc{0n, 0u64}))

def fl_solve_mon(has_root: Bool, +la: F64, +lb: F64, +fa: F64, +px: F64, +py: F64, +pz: F64, +dx: F64, +dy: F64, +dz: F64,
    +r0: F64, +hdr: F64, +hz0: F64, +c: F64, +slope: F64, +tref: F64, +pk: F64, +z0: F64, +z1: F64, +self: Bool, +e0: F64) -> HxRc:
  match has_root:
    case False{}: HxRc{0n, 0u64}
    case True{}:
      +lam = fl_refine(44n, la, lb, fa, px, py, pz, dx, dy, dz, r0, hz0, c, slope, tref, pk)
      fl_check_root(lam, px, py, pz, dx, dy, dz, r0, hdr, z0, z1, self, e0)

def fl_solve_gr(gr: Bool, +la: F64, +lb: F64, +fa: F64, +fb: F64, +px: F64, +py: F64, +pz: F64, +dx: F64, +dy: F64, +dz: F64,
    +r0: F64, +hdr: F64, +hz0: F64, +c: F64, +slope: F64, +tref: F64, +pk: F64, +z0: F64, +z1: F64, +self: Bool, +e0: F64) -> HxRc:
  match gr:
    case True{}: HxRc{0n, 2u64}
    case False{}:
      fl_solve_mon(F64.is_lt(F64.mul(fa, fb), 0.0f64), la, lb, fa, px, py, pz, dx, dy, dz, r0, hdr, hz0, c, slope, tref, pk, z0, z1, self, e0)

type FlStep is Data:
  Fl_done{ r: HxRc }
  Fl_split{ a: Iv2, b: Iv2 }

def fl_step_mon(mon: Bool, +la: F64, +lb: F64, +px: F64, +py: F64, +pz: F64, +dx: F64, +dy: F64, +dz: F64,
    +r0: F64, +hdr: F64, +hz0: F64, +c: F64, +slope: F64, +tref: F64, +pk: F64, +z0: F64, +z1: F64, +self: Bool, +e0: F64) -> FlStep:
  match mon:
    case True{}:
      +fa = F64.sub(fl_g(la, px, py, pz, dx, dy, dz, r0, hz0, c, slope, tref), pk)
      +fb = F64.sub(fl_g(lb, px, py, pz, dx, dy, dz, r0, hz0, c, slope, tref), pk)
      +gr = Bool.or(F64.is_le(F64.abs(fa), 1.0e-12f64), F64.is_le(F64.abs(fb), 1.0e-12f64))
      Fl_done{fl_solve_gr(gr, la, lb, fa, fb, px, py, pz, dx, dy, dz, r0, hdr, hz0, c, slope, tref, pk, z0, z1, self, e0)}
    case False{}:
      +mid = F64.mul(0.5f64, F64.add(la, lb))
      +tiny = F64.is_le(F64.sub(lb, la), 1.0e-11f64)
      Bool.pick(FlStep, tiny, Fl_done{HxRc{0n, 2u64}}, Fl_split{Iv2{True{}, la, mid}, Iv2{True{}, mid, lb}})

def fl_step_has(has0: Bool, +la: F64, +lb: F64, +px: F64, +py: F64, +pz: F64, +dx: F64, +dy: F64, +dz: F64,
    +r0: F64, +hdr: F64, +hz0: F64, +c: F64, +slope: F64, +tref: F64, +pk: F64, +z0: F64, +z1: F64, +self: Bool, +e0: F64) -> FlStep:
  match has0:
    case False{}: Fl_done{HxRc{0n, 0u64}}
    case True{}:
      +gp = fl_gp_iv(la, lb, px, py, dx, dy, dz, c, slope)
      +mon = Bool.or(F64.is_lt(0.0f64, I.i_lo(gp)), F64.is_lt(I.i_hi(gp), 0.0f64))
      fl_step_mon(mon, la, lb, px, py, pz, dx, dy, dz, r0, hdr, hz0, c, slope, tref, pk, z0, z1, self, e0)

def fl_step(+w: Iv2, +px: F64, +py: F64, +pz: F64, +dx: F64, +dy: F64, +dz: F64,
    +r0: F64, +hdr: F64, +hz0: F64, +c: F64, +slope: F64, +tref: F64, +pk: F64, +z0: F64, +z1: F64, +self: Bool, +e0: F64) -> FlStep:
  Iv2{ok, +la, +lb} = w
  +gi = I.isub(fl_g_iv(la, lb, px, py, pz, dx, dy, dz, r0, hz0, c, slope, tref), I.ipt(pk))
  +has0 = Bool.and(F64.is_le(I.i_lo(gi), 0.0f64), F64.is_le(0.0f64, I.i_hi(gi)))
  fl_step_has(has0, la, lb, px, py, pz, dx, dy, dz, r0, hdr, hz0, c, slope, tref, pk, z0, z1, self, e0)

def fl_ws_next(st: FlStep, +rest: List<&2, Iv2>) -> List<&2, Iv2>:
  match st:
    case Fl_done{r}: rest
    case Fl_split{+a, +b}: a <> b <> rest

def fl_acc_next(st: FlStep, +acc: HxRc) -> HxRc:
  match st:
    case Fl_done{+r}: hxrc_add(acc, r)
    case Fl_split{a, b}: acc

def fl_solve_ws(fuel: Nat, stop: Bool, ws: List<&2, Iv2>, +px: F64, +py: F64, +pz: F64, +dx: F64, +dy: F64, +dz: F64,
    +r0: F64, +hdr: F64, +hz0: F64, +c: F64, +slope: F64, +tref: F64, +pk: F64, +z0: F64, +z1: F64, +self: Bool, +e0: F64, +acc: HxRc) -> HxRc:
  match fuel:
    case 0n: HxRc{0n, 2u64}
    case 1n+m:
      match stop:
        case True{}: acc
        case False{}:
          match ws:
            case []: acc
            case +h <> +t:
              +st = fl_step(h, px, py, pz, dx, dy, dz, r0, hdr, hz0, c, slope, tref, pk, z0, z1, self, e0)
              +acc2 = fl_acc_next(st, acc)
              fl_solve_ws(m, U64.is_eq(hxrc_st(acc2), 2u64), fl_ws_next(st, t), px, py, pz, dx, dy, dz, r0, hdr, hz0, c, slope, tref, pk, z0, z1, self, e0, acc2)

def fl_turns(n: Nat, stop: Bool, +k: F64, +p: F64, +la: F64, +lb: F64, +px: F64, +py: F64, +pz: F64, +dx: F64, +dy: F64, +dz: F64,
    +r0: F64, +hdr: F64, +hz0: F64, +c: F64, +slope: F64, +tref: F64, +z0: F64, +z1: F64, +self: Bool, +e0: F64, +acc: HxRc) -> HxRc:
  match n:
    case 0n: acc
    case 1n+m:
      match stop:
        case True{}: acc
        case False{}:
          +r = fl_solve_ws(256n, False{}, [Iv2{True{}, la, lb}], px, py, pz, dx, dy, dz, r0, hdr, hz0, c, slope, tref, F64.mul(p, k), z0, z1, self, e0, HxRc{0n, 0u64})
          +acc2 = hxrc_add(acc, r)
          fl_turns(m, U64.is_eq(hxrc_st(acc2), 2u64), F64.add(k, 1.0f64), p, la, lb, px, py, pz, dx, dy, dz, r0, hdr, hz0, c, slope, tref, z0, z1, self, e0, acc2)

def fl_iv_go(ok: Bool, +la: F64, +lb: F64, +px: F64, +py: F64, +pz: F64, +dx: F64, +dy: F64, +dz: F64,
    +r0: F64, +hdr: F64, +hz0: F64, +c: F64, +hdz: F64, +z0: F64, +z1: F64, +self: Bool, +e0: F64) -> HxRc:
  match ok:
    case False{}: HxRc{0n, 0u64}
    case True{}:
      +mid = F64.mul(0.5f64, F64.add(la, lb))
      +tref = KS.fatan2(F64.add(py, F64.mul(mid, dy)), F64.add(px, F64.mul(mid, dx)))
      +slope = F64.div(hdz, hdr)
      +p = F64.mul(KS.two_pi(), c)
      +gi = fl_g_iv(la, lb, px, py, pz, dx, dy, dz, r0, hz0, c, slope, tref)
      +kiv = I.idiv(gi, I.ipt(p))
      +k0 = F64.sub(KS.f_round(I.i_lo(kiv)), 1.0f64)
      +k1 = F64.add(KS.f_round(I.i_hi(kiv)), 1.0f64)
      +cnt = Nat.min(200n, U64.to_nat(F64.to_u64(F64.max(0.0f64, F64.add(F64.sub(k1, k0), 1.0f64)))))
      fl_turns(cnt, False{}, k0, p, la, lb, px, py, pz, dx, dy, dz, r0, hdr, hz0, c, slope, tref, z0, z1, self, e0, HxRc{0n, 0u64})

def fl_iv_2(stop: Bool, +r1: HxRc, +b: Iv2, +px: F64, +py: F64, +pz: F64, +dx: F64, +dy: F64, +dz: F64,
    +r0: F64, +hdr: F64, +hz0: F64, +c: F64, +hdz: F64, +z0: F64, +z1: F64, +self: Bool, +e0: F64) -> HxRc:
  match stop:
    case True{}: r1
    case False{}: hxrc_add(r1, fl_iv_go(iv2_ok(b), iv2_lo(b), iv2_hi(b), px, py, pz, dx, dy, dz, r0, hdr, hz0, c, hdz, z0, z1, self, e0))

def hx_ray_flank_p(pr: IvPair, +px: F64, +py: F64, +pz: F64, +dx: F64, +dy: F64, +dz: F64,
    +r0: F64, +hdr: F64, +hz0: F64, +c: F64, +hdz: F64, +z0: F64, +z1: F64, +self: Bool, +e0: F64) -> HxRc:
  IvPair{+ia, +ib} = pr
  +r1 = fl_iv_go(iv2_ok(ia), iv2_lo(ia), iv2_hi(ia), px, py, pz, dx, dy, dz, r0, hdr, hz0, c, hdz, z0, z1, self, e0)
  fl_iv_2(U64.is_eq(hxrc_st(r1), 2u64), r1, ib, px, py, pz, dx, dy, dz, r0, hdr, hz0, c, hdz, z0, z1, self, e0)

def hx_ray_flank(+px: F64, +py: F64, +pz: F64, +dx: F64, +dy: F64, +dz: F64,
    +r0: F64, +hdr: F64, +hz0: F64, +c: F64, +hdz: F64, +z0: F64, +z1: F64, +dom: Iv2, +self: Bool, +e0: F64) -> HxRc:
  +rlo = F64.min(r0, F64.add(r0, hdr))
  +rhi = F64.max(r0, F64.add(r0, hdr))
  hx_ray_flank_p(ann_ivs(px, py, dx, dy, rlo, rhi, dom), px, py, pz, dx, dy, dz, r0, hdr, hz0, c, hdz, z0, z1, self, e0)

def hx_ray_go(is_band: Bool, +px: F64, +py: F64, +pz: F64, +dx: F64, +dy: F64, +dz: F64,
    +w: G.Helicoid, +z0: F64, +z1: F64, +dom: Iv2, +tmax: F64, +self: Bool, +e0: F64) -> HxRc:
  match is_band:
    case True{}:
      G.Hx{o, u, v, a, +c, +r0, +hz0, hdr, +hdz} = w
      hx_ray_band(px, py, pz, dx, dy, dz, r0, z0, z1, hz0, c, hdz, tmax, self, e0)
    case False{}:
      G.Hx{o, u, v, a, +c, +r0, +hz0, +hdr, +hdz} = w
      hx_ray_flank(px, py, pz, dx, dy, dz, r0, hdr, hz0, c, hdz, z0, z1, dom, self, e0)

def hx_ray_slab(ok: Bool, +px: F64, +py: F64, +pz: F64, +dx: F64, +dy: F64, +dz: F64,
    +w: G.Helicoid, +z0: F64, +z1: F64, +dom: Iv2, +tmax: F64, +self: Bool, +e0: F64) -> HxRc:
  match ok:
    case False{}: HxRc{0n, 0u64}
    case True{}:
      G.Hx{o, u, v, a, c, r0, hz0, +hdr, hdz} = w
      hx_ray_go(F64.is_eq(hdr, 0.0f64), px, py, pz, dx, dy, dz, w, z0, z1, dom, tmax, self, e0)

def hx_ray(+w: G.Helicoid, +z0: F64, +z1: F64, +p: V.Point, +d: V.Dir, +tmax: F64, +self: Bool, +e0: F64) -> HxRc:
  G.Hx{+o, +u, +v, +a, c, r0, hz0, hdr, hdz} = w
  +rel = KS.psub(p, o)
  +px = KS.dot(rel, u)
  +py = KS.dot(rel, v)
  +pz = KS.dot(rel, a)
  +dx = KS.dot(d, u)
  +dy = KS.dot(d, v)
  +dz = KS.dot(d, a)
  +dom = slab_iv(pz, dz, z0, z1, tmax)
  hx_ray_slab(iv2_ok(dom), px, py, pz, dx, dy, dz, w, z0, z1, dom, tmax, self, e0)

def pt_box(+p: V.Point) -> List<&2, I.I>:
  +e = {1.0e-11f64 : F64}
  [I.iwiden(I.ipt(KS.px(p)), e), I.iwiden(I.ipt(KS.py(p)), e), I.iwiden(I.ipt(KS.pz(p)), e)]

def sect_trans_pts(n: Nat, +k: F64, +nf: F64, +w: G.Helicoid, +zc: F64) -> List<&2, List<&2, I.I>>:
  match n:
    case 0n: []
    case 1n+m:
      G.Hx{o, u, v, a, +c, r0, +hz0, dr, +dz} = w
      +s = F64.div(k, nf)
      +t = F64.div(F64.sub(F64.sub(zc, hz0), F64.mul(dz, s)), c)
      pt_box(hx_pt(w, t, s)) <> sect_trans_pts(m, F64.add(k, 1.0f64), nf, w, zc)

def sect_trans_go(ok: Bool, +w: G.Helicoid, +zc: F64) -> SS.Ss:
  match ok:
    case False{}: SS.Ss{True{}, [], []}
    case True{}: SS.Ss{True{}, [SS.Br{False{}, sect_trans_pts(17n, 0.0f64, 16.0f64, w, zc), []}], []}

def sect_trans(+w: G.Helicoid, +z0: F64, +z1: F64, +zc: F64) -> SS.Ss:
  +ok = Bool.and(F64.is_le(F64.sub(z0, 1.0e-9f64), zc), F64.is_le(zc, F64.add(z1, 1.0e-9f64)))
  sect_trans_go(ok, w, zc)

def acos_safe(+x: F64) -> F64:
  +q = F64.max(F64.neg(1.0f64), F64.min(1.0f64, x))
  KS.fatan2(F64.sqrt(F64.max(0.0f64, F64.sub(1.0f64, F64.mul(q, q)))), q)

def sect_ax_pts(n: Nat, +k: F64, +nf: F64, +w: G.Helicoid, +z0: F64, +z1: F64, +ang0: F64, +h: F64, +sgn: F64, +turn: F64) -> List<&2, List<&2, I.I>>:
  match n:
    case 0n: []
    case 1n+m:
      G.Hx{o, u, v, a, +c, +r0, +hz0, +dr, +dz} = w
      +s = F64.div(k, nf)
      +r = F64.add(r0, F64.mul(dr, s))
      +ok_r = Bool.and(F64.is_lt(0.0f64, r), F64.is_le(F64.abs(h), F64.add(r, 1.0e-12f64)))
      +t = F64.add(F64.add(ang0, F64.mul(sgn, acos_safe(F64.div(h, F64.max(r, 1.0e-30f64))))), F64.mul(KS.two_pi(), turn))
      +z = F64.add(F64.add(hz0, F64.mul(dz, s)), F64.mul(c, t))
      +ok_z = Bool.and(F64.is_le(F64.sub(z0, 1.0e-9f64), z), F64.is_le(z, F64.add(z1, 1.0e-9f64)))
      +rest = sect_ax_pts(m, F64.add(k, 1.0f64), nf, w, z0, z1, ang0, h, sgn, turn)
      Bool.pick(List<&2, List<&2, I.I>>, Bool.and(ok_r, ok_z), pt_box(hx_pt(w, t, s)) <> rest, rest)

def br_cons(+ps: List<&2, List<&2, I.I>>, +acc: List<&2, SS.Br>) -> List<&2, SS.Br>:
  Bool.pick(List<&2, SS.Br>, Nat.is_lt(1n, List.length(&2, List<&2, I.I>, ps)), SS.Br{False{}, ps, []} <> acc, acc)

def sect_ax_turns(n: Nat, +turn: F64, +w: G.Helicoid, +z0: F64, +z1: F64, +ang0: F64, +h: F64, +acc: List<&2, SS.Br>) -> List<&2, SS.Br>:
  match n:
    case 0n: List.reverse(&2, SS.Br, acc)
    case 1n+m:
      +p1 = sect_ax_pts(9n, 0.0f64, 8.0f64, w, z0, z1, ang0, h, 1.0f64, turn)
      +p2 = sect_ax_pts(9n, 0.0f64, 8.0f64, w, z0, z1, ang0, h, F64.neg(1.0f64), turn)
      sect_ax_turns(m, F64.add(turn, 1.0f64), w, z0, z1, ang0, h, br_cons(p2, br_cons(p1, acc)))

def sect_ax(+w: G.Helicoid, +z0: F64, +z1: F64, +nu: F64, +nv: F64, +d0: F64) -> SS.Ss:
  +nr = F64.sqrt(F64.add(F64.mul(nu, nu), F64.mul(nv, nv)))
  +ang0 = KS.fatan2(nv, nu)
  +h = F64.div(F64.neg(d0), nr)
  +ts = hx_t_span(w, z0, z1)
  +tp = KS.two_pi()
  +k0 = F64.sub(KS.f_round(F64.div(F64.sub(V.v2_x(ts), ang0), tp)), 1.0f64)
  +k1 = F64.add(KS.f_round(F64.div(F64.sub(V.v2_y(ts), ang0), tp)), 1.0f64)
  +cnt = Nat.min(200n, U64.to_nat(F64.to_u64(F64.max(0.0f64, F64.add(F64.sub(k1, k0), 1.0f64)))))
  SS.Ss{True{}, sect_ax_turns(cnt, k0, w, z0, z1, ang0, h, []), []}

def obl_s(+w: G.Helicoid, +t: F64, +nu: F64, +nv: F64, +na: F64, +d0: F64) -> V.Vec2:
  G.Hx{o, u, v, a, +c, +r0, +hz0, +dr, +dz} = w
  +at = F64.add(F64.mul(nu, KS.fcos(t)), F64.mul(nv, KS.fsin(t)))
  +bt = F64.add(F64.add(d0, F64.mul(r0, at)), F64.mul(na, F64.add(hz0, F64.mul(c, t))))
  +ct = F64.add(F64.mul(dr, at), F64.mul(na, dz))
  +ok = F64.is_lt(1.0e-12f64, F64.abs(ct))
  +s = Bool.pick(F64, ok, F64.div(F64.neg(bt), ct), F64.neg(1.0f64))
  V.V2{Bool.pick(F64, ok, 1.0f64, 0.0f64), s}

def obl_valid(+w: G.Helicoid, +z0: F64, +z1: F64, +t: F64, +nu: F64, +nv: F64, +na: F64, +d0: F64) -> Bool:
  G.Hx{o, u, v, a, +c, r0, +hz0, dr, +dz} = w
  +sv = obl_s(w, t, nu, nv, na, d0)
  +s = V.v2_y(sv)
  +z = F64.add(F64.add(hz0, F64.mul(dz, s)), F64.mul(c, t))
  Bool.and(F64.is_lt(0.5f64, V.v2_x(sv)),
    Bool.and(Bool.and(F64.is_le(F64.neg(1.0e-9f64), s), F64.is_le(s, F64.add(1.0f64, 1.0e-9f64))),
      Bool.and(F64.is_le(F64.sub(z0, 1.0e-9f64), z), F64.is_le(z, F64.add(z1, 1.0e-9f64)))))

def obl_pt(+w: G.Helicoid, +t: F64, +nu: F64, +nv: F64, +na: F64, +d0: F64) -> List<&2, I.I>:
  +s = F64.max(0.0f64, F64.min(1.0f64, V.v2_y(obl_s(w, t, nu, nv, na, d0))))
  pt_box(hx_pt(w, t, s))

def obl_flush(+cur: List<&2, List<&2, I.I>>, +brs: List<&2, SS.Br>) -> List<&2, SS.Br>:
  br_cons(List.reverse(&2, List<&2, I.I>, cur), brs)

type ObAcc is Data:
  ObAcc{ cur: List<&2, List<&2, I.I>>, brs: List<&2, SS.Br> }

def obl_acc_cur(+a: ObAcc) -> List<&2, List<&2, I.I>>:
  ObAcc{+cur, brs} = a
  cur

def obl_acc_brs(+a: ObAcc) -> List<&2, SS.Br>:
  ObAcc{cur, +brs} = a
  brs

def obl_upd(ok: Bool, +t: F64, +w: G.Helicoid, +nu: F64, +nv: F64, +na: F64, +d0: F64,
    +cur: List<&2, List<&2, I.I>>, +brs: List<&2, SS.Br>) -> ObAcc:
  match ok:
    case True{}: ObAcc{obl_pt(w, t, nu, nv, na, d0) <> cur, brs}
    case False{}: ObAcc{[], obl_flush(cur, brs)}

def obl_sweep(n: Nat, +k: F64, +t0: F64, +dt: F64, +w: G.Helicoid, +z0: F64, +z1: F64,
    +nu: F64, +nv: F64, +na: F64, +d0: F64, +cur: List<&2, List<&2, I.I>>, +brs: List<&2, SS.Br>) -> List<&2, SS.Br>:
  match n:
    case 0n: List.reverse(&2, SS.Br, obl_flush(cur, brs))
    case 1n+m:
      +t = F64.add(t0, F64.mul(k, dt))
      +u = obl_upd(obl_valid(w, z0, z1, t, nu, nv, na, d0), t, w, nu, nv, na, d0, cur, brs)
      obl_sweep(m, F64.add(k, 1.0f64), t0, dt, w, z0, z1, nu, nv, na, d0, obl_acc_cur(u), obl_acc_brs(u))

def sect_obl(+w: G.Helicoid, +z0: F64, +z1: F64, +nu: F64, +nv: F64, +na: F64, +d0: F64) -> SS.Ss:
  +ts = hx_t_span(w, z0, z1)
  +t0 = V.v2_x(ts)
  +t1 = V.v2_y(ts)
  +span = F64.sub(t1, t0)
  +n = Nat.max(32n, Nat.min(4096n, U64.to_nat(F64.to_u64(F64.add(F64.div(span, 0.1f64), 1.0f64)))))
  +nf = U64.to_f64(U64.from_nat(n))
  SS.Ss{True{}, obl_sweep(Nat.add(n, 1n), 0.0f64, t0, F64.div(span, nf), w, z0, z1, nu, nv, na, d0, [], []), []}

def hx_sect_trans(ok: Bool, +w: G.Helicoid, +z0: F64, +z1: F64, +na: F64, +d0: F64) -> SS.Ss:
  match ok:
    case False{}: SS.Ss{True{}, [], []}
    case True{}: sect_trans(w, z0, z1, F64.div(F64.neg(d0), na))

def hx_sect_non_t(is_ax: Bool, +w: G.Helicoid, +z0: F64, +z1: F64, +nu: F64, +nv: F64, +na: F64, +d0: F64) -> SS.Ss:
  match is_ax:
    case True{}: sect_ax(w, z0, z1, nu, nv, d0)
    case False{}: sect_obl(w, z0, z1, nu, nv, na, d0)

def hx_sect_go(is_tr: Bool, +w: G.Helicoid, +z0: F64, +z1: F64, +nu: F64, +nv: F64, +na: F64, +d0: F64) -> SS.Ss:
  match is_tr:
    case True{}: hx_sect_trans(F64.is_lt(1.0e-12f64, F64.abs(na)), w, z0, z1, na, d0)
    case False{}: hx_sect_non_t(F64.is_le(F64.abs(na), 1.0e-12f64), w, z0, z1, nu, nv, na, d0)

def hx_sect_plane(+w: G.Helicoid, +z0: F64, +z1: F64, +pl: G.Plane3) -> SS.Ss:
  G.Hx{+o, +u, +v, +a, c, r0, hz0, dr, dz} = w
  G.Pl{+po, +pu, +pv} = pl
  +n = KS.dunit(KS.cross(pu, pv))
  +nu = KS.dot(n, u)
  +nv = KS.dot(n, v)
  +na = KS.dot(n, a)
  +d0 = KS.dot(n, KS.psub(o, po))
  +nr = F64.sqrt(F64.add(F64.mul(nu, nu), F64.mul(nv, nv)))
  hx_sect_go(F64.is_le(nr, 1.0e-12f64), w, z0, z1, nu, nv, na, d0)
