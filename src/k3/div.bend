import Base
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c04/types.bend as Ty
import ../c06/iv.bend as I
import ../k1/sf.bend as S
import ../k1/ef.bend as EF
import ../k1/fb.bend as FB
import ../k1/ls.bend as L
import ../k1/vi.bend as VI
import ../base/par.bend as B
import ../c07/hx.bend as HX

type MV is Data:
  MV{ v: F64, x: F64, y: F64, z: F64, xx: F64, yy: F64, zz: F64, xy: F64, yz: F64, zx: F64 }

type MP is Data:
  MP{ m: MV, e: MV }

def mv0() -> MV:
  MV{0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64}

def mv_axpy(+k: F64, +a: MV, +b: MV) -> MV:
  MV{+av, +ax, +ay, +az, +axx, +ayy, +azz, +axy, +ayz, +azx} = a
  MV{+bv, +bx, +by, +bz, +bxx, +byy, +bzz, +bxy, +byz, +bzx} = b
  MV{F64.add(bv, F64.mul(k, av)), F64.add(bx, F64.mul(k, ax)), F64.add(by, F64.mul(k, ay)), F64.add(bz, F64.mul(k, az)),
    F64.add(bxx, F64.mul(k, axx)), F64.add(byy, F64.mul(k, ayy)), F64.add(bzz, F64.mul(k, azz)),
    F64.add(bxy, F64.mul(k, axy)), F64.add(byz, F64.mul(k, ayz)), F64.add(bzx, F64.mul(k, azx))}

def mv_dev(+a: MV, +b: MV) -> MV:
  MV{+av, +ax, +ay, +az, +axx, +ayy, +azz, +axy, +ayz, +azx} = a
  MV{+bv, +bx, +by, +bz, +bxx, +byy, +bzz, +bxy, +byz, +bzx} = b
  MV{F64.abs(F64.sub(av, bv)), F64.abs(F64.sub(ax, bx)), F64.abs(F64.sub(ay, by)), F64.abs(F64.sub(az, bz)),
    F64.abs(F64.sub(axx, bxx)), F64.abs(F64.sub(ayy, byy)), F64.abs(F64.sub(azz, bzz)),
    F64.abs(F64.sub(axy, bxy)), F64.abs(F64.sub(ayz, byz)), F64.abs(F64.sub(azx, bzx))}

def mp_add(+a: MP, +b: MP) -> MP:
  MP{+am, +ae} = a
  MP{+bm, +be} = b
  MP{mv_axpy(1.0f64, am, bm), mv_axpy(1.0f64, ae, be)}

def mp0() -> MP:
  MP{mv0(), mv0()}

def mp_m(+a: MP) -> MV:
  MP{+m, +e} = a
  m

def mp_e(+a: MP) -> MV:
  MP{+m, +e} = a
  e

def mp_fma(+acc: MP, +f: F64, +k: MP) -> MP:
  MP{+am, +ae} = acc
  MP{+km, +ke} = k
  MP{mv_axpy(f, km, am), mv_axpy(F64.abs(f), ke, ae)}

def mp_gl(+a8: MP, +a4: MP) -> MP:
  MP{+m8, +e8} = a8
  MP{+m4, +e4} = a4
  MP{m8, mv_axpy(1.0f64, e8, mv_dev(m8, m4))}

def mp_scale(+sg: F64, +a: MP) -> MP:
  MP{+m, +e} = a
  MP{mv_axpy(sg, m, mv0()), e}

def sf1(ss: List<&2, S.SF>) -> S.SF:
  match ss:
    case []: S.sf_of(G.GV_f{0.0f64})
    case +h <> +t: h

def rho_hat(+s: S.SF, +u: F64) -> V.Dir:
  S.dadd(S.dscale(S.fcos(u), S.sf_e1(s)), S.fsin(u), S.sf_e2(s))

def puv(+s: S.SF, +u: F64, +v: F64) -> V.Dir:
  +kd = S.sf_kind(s)
  +rh = rho_hat(s, u)
  +a = S.sf_a(s)
  +k = S.sf_r(s)
  +ph = F64.add(v, S.sf_t0(s))
  +rr = F64.add(k, F64.mul(S.sf_r2(s), S.fcos(ph)))
  Bool.pick(V.Dir, U64.is_eq(kd, S.k_plane()), S.cross(S.sf_e1(s), S.sf_e2(s)),
    Bool.pick(V.Dir, U64.is_eq(kd, S.k_cyl()), S.dscale(k, rh),
      Bool.pick(V.Dir, U64.is_eq(kd, S.k_cone()), S.dscale(F64.mul(k, v), S.dadd(rh, F64.neg(k), a)),
        Bool.pick(V.Dir, S.is_sph(s), S.psub(S.sf_at(s, u, v), S.sf_o(s)),
          S.dscale(F64.mul(rr, S.sf_r2(s)), S.dadd(S.dscale(S.fcos(ph), rh), S.fsin(ph), a))))))

def mv_pw(+p: V.Dir, +w: F64) -> MV:
  +x = S.dx(p)
  +y = S.dy(p)
  +z = S.dz(p)
  +wx = F64.mul(w, x)
  +wy = F64.mul(w, y)
  +wz = F64.mul(w, z)
  MV{w, wx, wy, wz, F64.mul(wx, x), F64.mul(wy, y), F64.mul(wz, z), F64.mul(wx, y), F64.mul(wy, z), F64.mul(wz, x)}

def mv_at(+s: S.SF, +c: V.Point, +u: F64, +v: F64) -> MV:
  +p = S.psub(S.sf_at(s, u, v), c)
  mv_pw(p, S.dot(p, puv(s, u, v)))

def inner_v(+sph: Bool, +r: F64, +f: F64) -> F64:
  Bool.pick(F64, sph, F64.mul(r, S.fsin(f)), f)

def inner_j(+sph: Bool, +r: F64, +f: F64) -> F64:
  Bool.pick(F64, sph, F64.mul(r, S.fcos(f)), 1.0f64)

def inner_q(qs: List<&2, VI.GQ>, +ss: List<&2, S.SF>, +c: V.Point, +u: F64, +sph: Bool, +m: F64, +hw: F64, +acc: MV) -> MV:
  match qs:
    case []: acc
    case +q <> +t:
      VI.GQ{+x, +w} = q
      +f = F64.add(m, F64.mul(hw, x))
      +r = S.sf_r(sf1(ss))
      inner_q(t, ss, c, u, sph, m, hw, mv_axpy(F64.mul(F64.mul(w, hw), inner_j(sph, r, f)), mv_at(sf1(ss), c, u, inner_v(sph, r, f)), acc))

def asin_r(+r: F64, +v: F64) -> F64:
  +q = F64.max(F64.neg(1.0f64), F64.min(1.0f64, F64.div(v, r)))
  S.fatan2(q, F64.sqrt(F64.max(0.0f64, F64.sub(1.0f64, F64.mul(q, q)))))

def inner_k(+ss: List<&2, S.SF>, +c: V.Point, +u: F64, +v: F64) -> MP:
  +sph = S.is_sph(sf1(ss))
  +top = Bool.pick(F64, sph, asin_r(S.sf_r(sf1(ss)), v), v)
  +m = F64.mul(0.5f64, top)
  +a8 = inner_q(VI.gl8(), ss, c, u, sph, m, m, mv0())
  +a4 = inner_q(VI.gl4(), ss, c, u, sph, m, m, mv0())
  MP{a8, mv_dev(a8, a4)}

def d_u(+s: S.SF, +x: V.Point, +d: V.Dir) -> F64:
  +q = S.psub(x, S.sf_o(s))
  +e1 = S.sf_e1(s)
  +e2 = S.sf_e2(s)
  +px = S.dot(q, e1)
  +py = S.dot(q, e2)
  Bool.pick(F64, U64.is_eq(S.sf_kind(s), S.k_plane()), S.dot(d, e1),
    F64.div(F64.sub(F64.mul(px, S.dot(d, e2)), F64.mul(py, S.dot(d, e1))), F64.add(F64.mul(px, px), F64.mul(py, py))))

def edge_pt(+ss: List<&2, S.SF>, +ks: List<&2, Ty.EdgeKind>, +tt: F64) -> List<&2, F64>:
  +g = EF.ek_curve(VI.ek1(ks))
  +p = EF.ev(g, tt)
  +uv = FB.uv_raw(sf1(ss), p)
  [V.v2_x(uv), V.v2_y(uv), d_u(sf1(ss), p, VI.cv_der(g, tt))]

def edge_q(qs: List<&2, VI.GQ>, +ss: List<&2, S.SF>, +c: V.Point, +ks: List<&2, Ty.EdgeKind>, +m: F64, +hw: F64, +acc: MP) -> MP:
  match qs:
    case []: acc
    case +q <> +t:
      VI.GQ{+x, +w} = q
      +e = edge_pt(ss, ks, F64.add(m, F64.mul(hw, x)))
      +f = F64.neg(F64.mul(F64.mul(w, hw), L.nth_f64(e, 2n)))
      edge_q(t, ss, c, ks, m, hw, mp_fma(acc, f, inner_k(ss, c, L.nth_f64(e, 0n), L.nth_f64(e, 1n))))

def edge_one(+ss: List<&2, S.SF>, +c: V.Point, +ks: List<&2, Ty.EdgeKind>, +m: F64, +hw: F64) -> MP:
  mp_gl(edge_q(VI.gl8(), ss, c, ks, m, hw, mp0()), edge_q(VI.gl4(), ss, c, ks, m, hw, mp0()))

def edge_sub(n: Nat, +ss: List<&2, S.SF>, +c: V.Point, +ks: List<&2, Ty.EdgeKind>, +lo: F64, +dt: F64, +j: F64, +acc: MP) -> MP:
  match n:
    case 0n: acc
    case 1n+r:
      +m = F64.add(lo, F64.mul(F64.add(j, 0.5f64), dt))
      edge_sub(r, ss, c, ks, lo, dt, F64.add(j, 1.0f64), mp_add(acc, edge_one(ss, c, ks, m, F64.mul(0.5f64, dt))))

def edge_mp(+ss: List<&2, S.SF>, +c: V.Point, +ks: List<&2, Ty.EdgeKind>, +fw: Bool) -> MP:
  +lo = EF.ek_lo(VI.ek1(ks))
  +n = Bool.pick(Nat, FB.is_line(VI.ek1(ks)), 1n, 8n)
  +dt = F64.div(F64.sub(EF.ek_hi(VI.ek1(ks)), lo), L.f64_of(n))
  mp_scale(Bool.pick(F64, fw, 1.0f64, F64.neg(1.0f64)), edge_sub(n, ss, c, ks, lo, dt, 0.0f64, mp0()))

def edge_or(+deg: Bool, +ss: List<&2, S.SF>, +c: V.Point, +ks: List<&2, Ty.EdgeKind>, +fw: Bool) -> MP:
  match deg:
    case True{}: mp0()
    case False{}: edge_mp(ss, c, ks, fw)

def ce_kind(+b: FB.KB, +h: FB.CE) -> List<&2, Ty.EdgeKind>:
  [Ty.ed_kind(FB.edge_at(b, FB.ce_e(h)))]

def ces_mp(cs: List<&2, FB.CE>, +b: FB.KB, +ss: List<&2, S.SF>, +c: V.Point, +acc: MP) -> MP:
  match cs:
    case []: acc
    case +h <> +t:
      +ks = ce_kind(b, h)
      ces_mp(t, b, ss, c, mp_add(acc, edge_or(U64.is_eq(VI.ks_tag(ks), 0u64), ss, c, ks, FB.ce_fw(h))))

def lps_mp(ls: List<&2, List<&2, FB.CE>>, +b: FB.KB, +ss: List<&2, S.SF>, +c: V.Point, +acc: MP) -> MP:
  match ls:
    case []: acc
    case +h <> +t: lps_mp(t, b, ss, c, ces_mp(h, b, ss, c, acc))

def pole_q(qs: List<&2, VI.GQ>, +ss: List<&2, S.SF>, +c: V.Point, +v: F64, +m: F64, +hw: F64, +acc: MP) -> MP:
  match qs:
    case []: acc
    case +q <> +t:
      VI.GQ{+x, +w} = q
      pole_q(t, ss, c, v, m, hw, mp_fma(acc, F64.mul(w, hw), inner_k(ss, c, F64.add(m, F64.mul(hw, x)), v)))

def pole_one(+ss: List<&2, S.SF>, +c: V.Point, +v: F64, +m: F64, +hw: F64) -> MP:
  mp_gl(pole_q(VI.gl8(), ss, c, v, m, hw, mp0()), pole_q(VI.gl4(), ss, c, v, m, hw, mp0()))

def pole_sub(n: Nat, +ss: List<&2, S.SF>, +c: V.Point, +v: F64, +dt: F64, +j: F64, +acc: MP) -> MP:
  match n:
    case 0n: acc
    case 1n+r:
      +m = F64.mul(F64.add(j, 0.5f64), dt)
      pole_sub(r, ss, c, v, dt, F64.add(j, 1.0f64), mp_add(acc, pole_one(ss, c, v, m, F64.mul(0.5f64, dt))))

def pole_mp(+on: Bool, +sg: F64, +ss: List<&2, S.SF>, +c: V.Point, +v: F64) -> MP:
  match on:
    case False{}: mp0()
    case True{}: mp_scale(sg, pole_sub(8n, ss, c, v, F64.div(S.two_pi(), 8.0f64), 0.0f64, mp0()))

def bm_pt(+w: List<&2, G.GVal>, +c: V.Point, +u: F64, +v: F64) -> MV:
  +p = S.psub(S.bp_at(S.gbp(w), u, v), c)
  mv_pw(p, S.dot(p, S.cross(S.bp_su(S.gbp(w), u, v), S.bp_sv(S.gbp(w), u, v))))

def bm_in(qs: List<&2, VI.GQ>, +w: List<&2, G.GVal>, +c: V.Point, +h: F64, +v: F64, +acc: MV) -> MV:
  match qs:
    case []: acc
    case +q <> +t:
      VI.GQ{+x, +wt} = q
      bm_in(t, w, c, h, v, mv_axpy(F64.mul(h, wt), bm_pt(w, c, F64.mul(h, F64.add(1.0f64, x)), v), acc))

def bm_at(+w: List<&2, G.GVal>, +c: V.Point, +q: V.Vec2) -> MV:
  bm_in(VI.gl8(), w, c, F64.mul(0.5f64, V.v2_x(q)), V.v2_y(q), mv0())

def mv_tr(+hv: F64, +a: MV, +b: MV, +acc: MV) -> MV:
  mv_axpy(hv, a, mv_axpy(hv, b, acc))

def bmw_go(n: Nat, +w: List<&2, G.GVal>, +c: V.Point, +g: G.GVal, +t0: F64, +dt: F64, +k: F64, +q: V.Vec2, +gq: MV, +acc: MV) -> MV:
  match n:
    case 0n: acc
    case 1n+m:
      +q1 = S.bp_newton(6n, S.gbp(w), EF.ev(g, F64.add(t0, F64.mul(k, dt))), q)
      +g1 = bm_at(w, c, q1)
      +hv = F64.mul(0.5f64, F64.sub(V.v2_y(q1), V.v2_y(q)))
      bmw_go(m, w, c, g, t0, dt, F64.add(k, 1.0f64), q1, g1, mv_tr(hv, g1, gq, acc))

def bmw_k(+n: Nat, +w: List<&2, G.GVal>, +c: V.Point, +k: Ty.EdgeKind, +fw: Bool) -> MV:
  +g = EF.ek_curve(k)
  +lo = EF.ek_lo(k)
  +hi = EF.ek_hi(k)
  +t0 = Bool.pick(F64, fw, lo, hi)
  +dt = F64.div(Bool.pick(F64, fw, F64.sub(hi, lo), F64.sub(lo, hi)), L.f64_of(n))
  +q0 = S.bp_uv(S.gbp(w), EF.ev(g, t0))
  bmw_go(n, w, c, g, t0, dt, 1.0f64, q0, bm_at(w, c, q0), mv0())

def bmw_ce(cur: Bool, +n: Nat, +w: List<&2, G.GVal>, +c: V.Point, +k: Ty.EdgeKind, +fw: Bool) -> MV:
  match cur:
    case True{}: bmw_k(n, w, c, k, fw)
    case False{}: mv0()

def bm_ces(cs: List<&2, FB.CE>, +n: Nat, +b: FB.KB, +w: List<&2, G.GVal>, +c: V.Point, +acc: MV) -> MV:
  match cs:
    case []: acc
    case +h <> +t:
      +k = Ty.ed_kind(FB.edge_at(b, FB.ce_e(h)))
      bm_ces(t, n, b, w, c, mv_axpy(1.0f64, bmw_ce(EF.ek_is_curve(k), n, w, c, k, FB.ce_fw(h)), acc))

def bm_lps(ls: List<&2, List<&2, FB.CE>>, +n: Nat, +b: FB.KB, +w: List<&2, G.GVal>, +c: V.Point, +acc: MV) -> MV:
  match ls:
    case []: acc
    case +h <> +t: bm_lps(t, n, b, w, c, bm_ces(h, n, b, w, c, acc))

def mv_rich(+f: MV, +h: MV) -> MV:
  mv_axpy(F64.div(1.0f64, 3.0f64), mv_axpy(F64.neg(1.0f64), h, f), f)

def mv_abs(+a: MV) -> MV:
  mv_dev(a, mv0())

def bm_face(+w: List<&2, G.GVal>, +b: FB.KB, +fi: Nat, +c: V.Point) -> MP:
  +ls = FB.face_ce(b, fi)
  +f = bm_lps(ls, 96n, b, w, c, mv0())
  +h = bm_lps(ls, 48n, b, w, c, mv0())
  +r = bm_lps(ls, 24n, b, w, c, mv0())
  +rf = mv_rich(f, h)
  MP{rf, mv_axpy(1.0e-12f64, mv_abs(f), mv_dev(rf, mv_rich(h, r)))}

def mp_inf() -> MP:
  +i = F64.div(1.0f64, 0.0f64)
  MP{mv0(), MV{i, i, i, i, i, i, i, i, i, i}}

def face_mp_a(+b: FB.KB, +fi: Nat, +c: V.Point) -> MP:
  +s = FB.face_sf(b, fi)
  +sg = Bool.pick(F64, FB.face_same(b, fi), 1.0f64, F64.neg(1.0f64))
  +r = S.sf_r(s)
  +sph = S.is_sph(s)
  +np = Bool.and(sph, FB.pt_in_face(b, fi, S.padd(S.sf_o(s), r, S.sf_a(s))))
  +sp = Bool.and(sph, FB.pt_in_face(b, fi, S.padd(S.sf_o(s), F64.neg(r), S.sf_a(s))))
  +lp = lps_mp(FB.face_ce(b, fi), b, [s], c, mp0())
  mp_add(mp_add(lp, pole_mp(np, sg, [s], c, r)), pole_mp(sp, F64.neg(sg), [s], c, F64.neg(r)))

def hx_mv_at(+w: G.Helicoid, +c: V.Point, +sg: F64, +t: F64, +s: F64) -> MV:
  +p = S.psub(HX.hx_pt(w, t, s), c)
  mv_pw(p, F64.mul(sg, S.dot(p, HX.hx_nrm_raw(w, t, s))))

def hx_mt_q(qs: List<&2, VI.GQ>, +w: G.Helicoid, +c: V.Point, +sg: F64, +s: F64, +m: F64, +hw: F64, +acc: MV) -> MV:
  match qs:
    case []: acc
    case +q <> +t:
      VI.GQ{+x, +wt} = q
      hx_mt_q(t, w, c, sg, s, m, hw, mv_axpy(F64.mul(wt, hw), hx_mv_at(w, c, sg, F64.add(m, F64.mul(hw, x)), s), acc))

def hx_mt_sub(n: Nat, +w: G.Helicoid, +c: V.Point, +sg: F64, +s: F64, +lo: F64, +dt: F64, +k: F64, +acc: MP) -> MP:
  match n:
    case 0n: acc
    case 1n+m:
      +mid = F64.add(lo, F64.mul(F64.add(k, 0.5f64), dt))
      +hw = F64.mul(0.5f64, dt)
      +qw = F64.mul(0.5f64, hw)
      +f8 = hx_mt_q(VI.gl8(), w, c, sg, s, mid, hw, mv0())
      +h8 = mv_axpy(1.0f64, hx_mt_q(VI.gl8(), w, c, sg, s, F64.sub(mid, qw), qw, mv0()),
        hx_mt_q(VI.gl8(), w, c, sg, s, F64.add(mid, qw), qw, mv0()))
      hx_mt_sub(m, w, c, sg, s, lo, dt, F64.add(k, 1.0f64), mp_add(acc, MP{h8, mv_dev(h8, f8)}))

def hx_ms_at(+w: G.Helicoid, +c: V.Point, +sg: F64, +z0: F64, +z1: F64, +s: F64) -> MP:
  G.Hx{o, u, v, a, +ch, r0, +hz0, dr, +dz} = w
  +ta = F64.div(F64.sub(F64.sub(z0, hz0), F64.mul(dz, s)), ch)
  +tb = F64.div(F64.sub(F64.sub(z1, hz0), F64.mul(dz, s)), ch)
  +tlo = F64.min(ta, tb)
  +thi = F64.max(ta, tb)
  +n = VI.hx_nt(F64.sub(thi, tlo))
  hx_mt_sub(n, w, c, sg, s, tlo, F64.div(F64.sub(thi, tlo), L.f64_of(n)), 0.0f64, mp0())

def hx_ms_q(qs: List<&2, VI.GQ>, +w: G.Helicoid, +c: V.Point, +sg: F64, +z0: F64, +z1: F64, +acc: MP) -> MP:
  match qs:
    case []: acc
    case +q <> +t:
      VI.GQ{+x, +wt} = q
      +s = F64.mul(0.5f64, F64.add(1.0f64, x))
      hx_ms_q(t, w, c, sg, z0, z1, mp_fma(acc, F64.mul(0.5f64, wt), hx_ms_at(w, c, sg, z0, z1, s)))

def hx_mp_ok(ok: Bool, +w: G.Helicoid, +c: V.Point, +sg: F64, +z0: F64, +z1: F64) -> MP:
  match ok:
    case False{}: mp0()
    case True{}: hx_ms_q(VI.gl4(), w, c, sg, z0, z1, mp0())

def hx_mp(+w: G.Helicoid, +b: FB.KB, +fi: Nat, +c: V.Point) -> MP:
  G.Hx{o, u, v, a, +ch, r0, hz0, dr, dz} = w
  +zs = HX.hx_zspan(w, FB.kb_f(b, fi), FB.kb_x(b))
  +z0 = V.v2_x(zs)
  +z1 = V.v2_y(zs)
  +sg = Bool.pick(F64, FB.face_same(b, fi), 1.0f64, F64.neg(1.0f64))
  hx_mp_ok(Bool.and(F64.is_lt(0.0f64, F64.abs(ch)), F64.is_lt(z0, z1)), w, c, sg, z0, z1)

def face_mp_s(+s: S.SF, +b: FB.KB, +fi: Nat, +c: V.Point) -> MP:
  match s:
    case S.SF_bp{gw}: bm_face(gw, b, fi, c)
    case S.SF_hx{gw}: hx_mp(S.ghx(gw), b, fi, c)
    case S.SF_none{}: mp_inf()
    case _: face_mp_a(b, fi, c)

def face_mp(+b: FB.KB, +fi: Nat, +c: V.Point) -> MP:
  face_mp_s(FB.face_sf(b, fi), b, fi, c)

type MQ is Data:
  MQ{ b: FB.KB, c: V.Point }

def mp_job(q: MQ, fi: Nat) -> MP:
  MQ{+b, +c} = q
  +i = fi
  face_mp(b, i, c)

def mps_fold(xs: List<&2, MP>, +acc: MP) -> MP:
  match xs:
    case []: acc
    case +m <> t: mps_fold(t, mp_add(acc, m))

def faces_mp(+fs: List<&2, Nat>, +b: FB.KB, +c: V.Point, +acc: MP) -> MP:
  mps_fold(B.pmap_g(~Nat, ~MQ, ~MP, ~mp_job, 1, MQ{b, c}, fs), acc)

type MR is Data:
  MR{ c: V.Point, m: MV, e: MV, slv: F64, rad: F64, ar: F64, sla: F64 }

def bb_all(fs: List<&2, Nat>, +b: FB.KB, +acc: FB.BB) -> FB.BB:
  match fs:
    case []: acc
    case +h <> +t: bb_all(t, b, FB.bb_join(acc, FB.face_bb(b, h)))

def bb_far(+x: FB.BB, +c: V.Point) -> F64:
  FB.BB{+x0, +x1, +y0, +y1, +z0, +z1} = x
  +dx = F64.max(F64.abs(F64.sub(x0, V.pt_x(c))), F64.abs(F64.sub(x1, V.pt_x(c))))
  +dy = F64.max(F64.abs(F64.sub(y0, V.pt_y(c))), F64.abs(F64.sub(y1, V.pt_y(c))))
  +dz = F64.max(F64.abs(F64.sub(z0, V.pt_z(c))), F64.abs(F64.sub(z1, V.pt_z(c))))
  F64.sqrt(F64.add(F64.add(F64.mul(dx, dx), F64.mul(dy, dy)), F64.mul(dz, dz)))

def brep_mom(+r0: Ty.Brep) -> MR:
  +b = FB.kb_of(r0)
  +c = VI.center_of(b)
  +fs = L.nat_range(FB.nfaces(b))
  +r = faces_mp(fs, b, c, mp0())
  +va = VI.faces_va(fs, b, c, VI.va0())
  MR{c, mp_m(r), mp_e(r), VI.va_slv(va), bb_far(bb_all(fs, b, FB.bb_empty()), c), VI.va_ar(va), VI.va_sla(va)}

def ivw(+x: F64, +e: F64) -> I.I:
  I.iwiden(I.ipt(x), F64.add(F64.add(e, F64.mul(F64.abs(x), 1.0e-12f64)), 1.0e-12f64))

def mv_iv(+t: MV, +e: MV, +slv: F64, +rad: F64) -> List<&2, I.I>:
  MV{+tv, +tx, +ty, +tz, +txx, +tyy, +tzz, +txy, +tyz, +tzx} = t
  MV{+ev, +ex, +ey, +ez, +exx, +eyy, +ezz, +exy, +eyz, +ezx} = e
  +s1 = F64.mul(slv, rad)
  +s2 = F64.mul(s1, rad)
  [ivw(F64.div(tv, 3.0f64), F64.add(F64.div(ev, 3.0f64), slv)),
    ivw(F64.div(tx, 4.0f64), F64.add(F64.div(ex, 4.0f64), s1)), ivw(F64.div(ty, 4.0f64), F64.add(F64.div(ey, 4.0f64), s1)),
    ivw(F64.div(tz, 4.0f64), F64.add(F64.div(ez, 4.0f64), s1)),
    ivw(F64.div(txx, 5.0f64), F64.add(F64.div(exx, 5.0f64), s2)), ivw(F64.div(tyy, 5.0f64), F64.add(F64.div(eyy, 5.0f64), s2)),
    ivw(F64.div(tzz, 5.0f64), F64.add(F64.div(ezz, 5.0f64), s2)), ivw(F64.div(txy, 5.0f64), F64.add(F64.div(exy, 5.0f64), s2)),
    ivw(F64.div(tyz, 5.0f64), F64.add(F64.div(eyz, 5.0f64), s2)), ivw(F64.div(tzx, 5.0f64), F64.add(F64.div(ezx, 5.0f64), s2))]
