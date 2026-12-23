import Base
import ../c00/types.bend as T
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c04/types.bend as Ty
import ../c06/iv.bend as I
import ./ivx.bend as X
import ./rb.bend as R
import ./im.bend as M
import ./xs.bend as S
import ./mem.bend as Mm
import ./isect.bend as Y
import ./hx.bend as HX
import ../base/par.bend as B








type Fd is Data:
  Fd{ fc: Mm.Fc, g: List<&2, G.GVal>, bx: List<&2, I.I>, ok: Bool, sh: Nat, fi: Nat }








type Ea is Data:
  Ea{ es: List<&2, Mm.Er>, ok: Bool }








type Rc is Data:
  Rc{ n: Nat, st: U64 }








type Ip is Data:
  Ip{ i: Nat, q: List<&2, I.I>, n: List<&2, I.I> }








type Fi is Data:
  Fi{ code: String, a: Nat, b: Nat }








type FJ is Data:
  FJ{ h: Ty.HFace, sh: Nat }








type KA is Data:
  KA{ ok: Bool, ks: List<&2, U64> }








type KF is Data:
  KF{ h: U64, k: List<&2, U64>, f: Fd }








type RC is Data:
  RC{ x: Ty.Ix, t: B.Tr<&2, KF> }








type RC2 is Data:
  RC2{ x: Ty.Ix, t: B.Tr<&2, KF>, rt: B.Tr<&2, KF> }

def ea_es(a: Ea) -> List<&2, Mm.Er>:
  Ea{es, ok} = a
  es

def ea_ok(a: Ea) -> Bool:
  Ea{es, ok} = a
  ok

def ea_add(m: Maybe<&2, List<&2, Mm.Er>>, +acc: Ea) -> Ea:
  match m:
    case None{}: Ea{ea_es(acc), False{}}
    case Some{xs}: Ea{List.append(&2, Mm.Er, xs, ea_es(acc)), ea_ok(acc)}

def cv_ers(m: Maybe<&2, R.Cv>, +fwd: Bool) -> Maybe<&2, List<&2, Mm.Er>>:
  match m:
    case None{}: None{}
    case Some{c}: Some{[Mm.Er{c, fwd}]}

def sh_ers_go(cs: List<&2, R.Cv>, +fwd: Bool) -> List<&2, Mm.Er>:
  match cs:
    case []: []
    case +c <> +t: Mm.Er{c, fwd} <> sh_ers_go(t, fwd)

def sh_ers_flat(flat: Bool, +w: G.SpiralHelix, +lo: F64, +hi: F64, +fwd: Bool) -> Maybe<&2, List<&2, Mm.Er>>:
  match flat:
    case True{}: Some{sh_ers_go(HX.sh_to_cvs(w, lo, hi), fwd)}
    case False{}: None{}

def sh_ers(+w: G.SpiralHelix, +lo: F64, +hi: F64, +fwd: Bool) -> Maybe<&2, List<&2, Mm.Er>>:
  G.Sh{o, u, v, a, r0, kr, z0, +kz} = w
  sh_ers_flat(F64.is_eq(kz, 0.0f64), w, lo, hi, fwd)

def ek_c_ers(c: G.GVal, +d: G.Dom, +fwd: Bool) -> Maybe<&2, List<&2, Mm.Er>>:
  match c:
    case G.GV_sh{w}: sh_ers(w, G.dom_lo(d), G.dom_hi(d), fwd)
    case _: cv_ers(S.gv_cv(c, d), fwd)

def ek_ers(k: Ty.EdgeKind, +fwd: Bool) -> Maybe<&2, List<&2, Mm.Er>>:
  match k:
    case Ty.EK_curve{c, d}: ek_c_ers(c, d, fwd)
    case Ty.EK_degenerate{}: Some{[]}

def ed_add(e: Ty.Edge, +fwd: Bool, +acc: Ea) -> Ea:
  Ty.Ed{g, v0, v1, k} = e
  ea_add(ek_ers(k, fwd), acc)

def ce_add(ce: Ty.Coedge, +x: Ty.Ix, +acc: Ea) -> Ea:
  Ty.Ce{g, eh, fwd, tr} = ce
  ed_add(Ty.tres_ed(Ty.ix_ed(x, eh)), fwd, acc)

def ces_go(hs: List<&2, Ty.HCoedge>, +x: Ty.Ix, +acc: Ea) -> Ea:
  match hs:
    case []: acc
    case h <> t: ces_go(t, x, ce_add(Ty.tres_ce(Ty.ix_ce(x, h)), x, acc))

def lp_add(l: Ty.Loop, +x: Ty.Ix, +acc: Ea) -> Ea:
  Ty.Lp{g, hs, k} = l
  ces_go(hs, x, acc)

def lps_go(hs: List<&2, Ty.HLoop>, +x: Ty.Ix, +acc: Ea) -> Ea:
  match hs:
    case []: acc
    case h <> t: lps_go(t, x, lp_add(Ty.tres_lp(Ty.ix_lp(x, h)), x, acc))

def pm(+r: I.I) -> I.I:
  I.ihull(I.ineg(r), r)

def ball(+c: List<&2, I.I>, +r: I.I) -> List<&2, I.I>:
  +w = pm(r)
  X.vadd(c, [w, w, w])

def eb_go(es: List<&2, Mm.Er>, +acc: List<&2, I.I>) -> List<&2, I.I>:
  match es:
    case []: acc
    case e <> t:
      +b = R.cv_hbox(Mm.er_c(e))
      eb_go(t, Bool.pick(List<&2, I.I>, Nat.is_eq(List.length(&2, I.I, acc), 0n), b, X.vhull(acc, b)))

def axial_box(+o: List<&2, I.I>, +a: List<&2, I.I>, +bx: List<&2, I.I>, +r: I.I, +h: I.I) -> List<&2, I.I>:
  ball(X.vadd(o, Mm.vs(I.idiv(h, X.vdot(a, a)), a)), r)

def surf_box(s: M.Im, +bx: List<&2, I.I>) -> List<&2, I.I>:
  match s:
    case M.M_pl{o, n}: bx
    case M.M_sp{c, r}: ball(c, r)
    case M.M_cy{+o, +a, r}: axial_box(o, a, bx, r, X.vdot(a, X.vsub(bx, o)))
    case M.M_co{+o, +a, k}:
      +h = I.ihull(X.vdot(a, X.vsub(bx, o)), I.ipt(0.0f64))
      +rho = I.imul(k, I.idiv(I.ipt(X.imag(h)), I.isqrt(X.vdot(a, a))))
      axial_box(o, a, bx, rho, h)
    case M.M_to{o, a, bigr, r}: ball(o, I.iadd(bigr, r))
    case M.M_no{}: bx

def iz(+x: I.I) -> Bool:
  Bool.and(F64.is_eq(I.i_lo(x), 0.0f64), F64.is_eq(I.i_hi(x), 0.0f64))

def axis_k(+a: List<&2, I.I>) -> Nat:
  +z0 = iz(X.vn(a, 0n))
  +z1 = iz(X.vn(a, 1n))
  +z2 = iz(X.vn(a, 2n))
  Bool.pick(Nat, Bool.and(z1, z2), 0n, Bool.pick(Nat, Bool.and(z0, z2), 1n, Bool.pick(Nat, Bool.and(z0, z1), 2n, 3n)))

def ek(+k: Nat, +v: I.I) -> List<&2, I.I>:
  [Bool.pick(I.I, Nat.is_eq(k, 0n), v, I.ipt(0.0f64)), Bool.pick(I.I, Nat.is_eq(k, 1n), v, I.ipt(0.0f64)),
    Bool.pick(I.I, Nat.is_eq(k, 2n), v, I.ipt(0.0f64))]

def crit_k(+o: List<&2, I.I>, +i: Nat, +p: I.I, +q: I.I) -> List<&2, List<&2, I.I>>:
  [X.vadd(o, ek(i, p)), X.vsub(o, ek(i, p)), X.vadd(o, ek(i, q)), X.vsub(o, ek(i, q))]

def crit(+o: List<&2, I.I>, +k: Nat, +bigr: I.I, +r: I.I) -> List<&2, List<&2, I.I>>:
  +p = I.iadd(bigr, r)
  +q = I.isub(bigr, r)
  List.append(&2, List<&2, I.I>, crit_k(o, Nat.mod(Nat.add(k, 1n), 3n), p, q), crit_k(o, Nat.mod(Nat.add(k, 2n), 3n), p, q))

def bx_same_zz(xs: List<&2, I.I>, zz: Bool, ys: List<&2, I.I>) -> Bool:
  match xs:
    case []:
      match zz:
        case False{}: False{}
        case True{}:
          match ys:
            case []: True{}
            case +y <> u: False{}
    case +x <> t:
      match zz:
        case False{}: False{}
        case True{}:
          match ys:
            case []: False{}
            case +y <> u:
              bx_same_zz(t, Bool.and(U64.is_eq(F64.bits(I.i_lo(x)), F64.bits(I.i_lo(y))), U64.is_eq(F64.bits(I.i_hi(x)), F64.bits(I.i_hi(y)))), u)

def bx_same(xs: List<&2, I.I>, ys: List<&2, I.I>) -> Bool:
  bx_same_zz(xs, True{}, ys)

def cr_mem(m: U64, +p: List<&2, I.I>, +fc: Mm.Fc, +nf: M.Im, +ex: Bool) -> U64:
  match m:
    case 2u64: Bool.pick(U64, ex, Mm.member_lim(fc, p, nf, 24n), 2u64)
    case _: m

def cr_add(same: Bool, +p: List<&2, I.I>, +u: Mm.Uv, +fc: Mm.Fc, +nf: M.Im, +ex: Bool, +acc: List<&2, I.I>, +h: List<&2, I.I>) -> List<&2, I.I>:
  match same:
    case True{}: acc
    case False{}: Bool.pick(List<&2, I.I>, U64.is_eq(cr_mem(Mm.uv_member(u, p), p, fc, nf, ex), 0u64), acc, h)

def cr_box(ps: List<&2, List<&2, I.I>>, +u: Mm.Uv, +fc: Mm.Fc, +nf: M.Im, +ex: Bool, +acc: List<&2, I.I>) -> List<&2, I.I>:
  match ps:
    case []: acc
    case +p <> t:
      +h = X.vhull(acc, p)
      cr_box(t, u, fc, nf, ex, cr_add(bx_same(h, acc), p, u, fc, nf, ex, acc, h))

def ax_slab(+b: List<&2, I.I>, +o: List<&2, I.I>, +k: Nat, +r: I.I) -> List<&2, I.I>:
  +w = I.ihull(I.isub(X.vn(o, k), r), I.iadd(X.vn(o, k), r))
  [Bool.pick(I.I, Nat.is_eq(k, 0n), I.ihull(X.vn(b, 0n), w), X.vn(b, 0n)), Bool.pick(I.I, Nat.is_eq(k, 1n), I.ihull(X.vn(b, 1n), w), X.vn(b, 1n)),
    Bool.pick(I.I, Nat.is_eq(k, 2n), I.ihull(X.vn(b, 2n), w), X.vn(b, 2n))]

def bx_m(xs: List<&2, I.I>, +m: F64) -> F64:
  match xs:
    case []: m
    case +x <> t: bx_m(t, F64.max(m, F64.max(F64.abs(I.i_lo(x)), F64.abs(I.i_hi(x)))))

def bx_pad_go(xs: List<&2, I.I>, +w: F64) -> List<&2, I.I>:
  match xs:
    case []: []
    case +x <> t: I.iwiden(x, w) <> bx_pad_go(t, w)

def bx_pad(+b: List<&2, I.I>) -> List<&2, I.I>:
  bx_pad_go(b, F64.mul(F64.add(1.0f64, bx_m(b, 0.0f64)), 9.094947017729282e-13f64))

def cy_box(+b: List<&2, I.I>, +o: List<&2, I.I>, +k: Nat, +r: I.I) -> List<&2, I.I>:
  bx_pad(b)

def ax_hz(hs: List<&2, I.I>, +b: List<&2, I.I>, +o: List<&2, I.I>, +a: List<&2, I.I>, +k: Nat, +r: I.I) -> List<&2, I.I>:
  match hs:
    case []: ax_slab(b, o, k, r)
    case +hz <> t:
      +sg = F64.is_lt(0.0f64, I.imid(X.vn(a, k)))
      +w = I.iadd(X.vn(o, k), Bool.pick(I.I, sg, hz, I.ineg(hz)))
      [Bool.pick(I.I, Nat.is_eq(k, 0n), I.ihull(X.vn(b, 0n), w), X.vn(b, 0n)), Bool.pick(I.I, Nat.is_eq(k, 1n), I.ihull(X.vn(b, 1n), w), X.vn(b, 1n)),
        Bool.pick(I.I, Nat.is_eq(k, 2n), I.ihull(X.vn(b, 2n), w), X.vn(b, 2n))]

def to_box_u(+u: Mm.Uv, +o: List<&2, I.I>, +a: List<&2, I.I>, +k: Nat, +bigr: I.I, +r: I.I, +eb: List<&2, I.I>, +fc: Mm.Fc, +ex: Bool) -> List<&2, I.I>:
  bx_pad(cr_box(crit(o, k, bigr, r), u, fc, M.M_to{o, a, bigr, r}, ex, ax_hz(Mm.tor_h(u), eb, o, a, k, r)))

def to_box_go(ax: Bool, +o: List<&2, I.I>, +a: List<&2, I.I>, +k: Nat, +bigr: I.I, +r: I.I, +eb: List<&2, I.I>, +fc: Mm.Fc, +g: G.GVal) -> List<&2, I.I>:
  match ax:
    case False{}: ball(o, I.iadd(bigr, r))
    case True{}: to_box_u(Mm.uv_tor_of(g, Mm.fc_es(fc), 0.0f64), o, a, k, bigr, r, eb, fc, True{})

def cy_go(ax: Bool, +bx: List<&2, I.I>, +o: List<&2, I.I>, +a: List<&2, I.I>, +k: Nat, +r: I.I) -> List<&2, I.I>:
  match ax:
    case True{}: cy_box(bx, o, k, r)
    case False{}: surf_box(M.M_cy{o, a, r}, bx)

def co_go(ok: Bool, +bx: List<&2, I.I>, +s: M.Im) -> List<&2, I.I>:
  match ok:
    case True{}: bx_pad(bx)
    case False{}: surf_box(s, bx)

def fbox(s: M.Im, +bx: List<&2, I.I>, +fc: Mm.Fc, +g: G.GVal) -> List<&2, I.I>:
  match s:
    case M.M_to{+o, +a, +bigr, +r}:
      +k = axis_k(a)
      to_box_go(Bool.and(Nat.is_lt(k, 3n), Bool.not(Nat.is_eq(List.length(&2, I.I, bx), 0n))), o, a, k, bigr, r, bx, fc, g)
    case M.M_cy{+o, +a, +r}:
      +k = axis_k(a)
      cy_go(Bool.and(Nat.is_lt(k, 3n), Bool.not(Nat.is_eq(List.length(&2, I.I, bx), 0n))), bx, o, a, k, r)
    case M.M_co{+o, +a, +kk}: co_go(Bool.not(Nat.is_eq(List.length(&2, I.I, bx), 0n)), bx, M.M_co{o, a, kk})
    case _: surf_box(s, bx)

def cn_bx(ps: List<&2, V.Point>, +acc: List<&2, I.I>) -> List<&2, I.I>:
  match ps:
    case []: acc
    case +h <> +t: cn_bx(t, Bool.pick(List<&2, I.I>, Nat.is_eq(List.length(&2, I.I, acc), 0n), M.p3(h), X.vhull(acc, M.p3(h))))

def bp_bx(+g: G.GVal, +eb: List<&2, I.I>) -> List<&2, I.I>:
  match g:
    case G.GV_bp{w}:
      G.Bp{+p00, +p01, +p02, +p03, +p10, +p11, +p12, +p13, +p20, +p21, +p22, +p23, +p30, +p31, +p32, +p33} = w
      bx_pad(cn_bx([p00, p01, p02, p03, p10, p11, p12, p13, p20, p21, p22, p23, p30, p31, p32, p33], eb))
    case _: eb

def is_bpg(+g: G.GVal) -> Bool:
  match g:
    case G.GV_bp{w}: True{}
    case _: False{}

def fd_none(bp: Bool, +s: G.GVal, +same: Bool, +ea: Ea, +sh: Nat, +fi: Nat, +slv: F64) -> Fd:
  match bp:
    case True{}:
      +es = ea_es(ea)
      Fd{Mm.Fc{M.M_no{}, same, es, Mm.uv_bp_of(s, es, slv)}, [s], bp_bx(s, eb_go(es, [])), ea_ok(ea), sh, fi}
    case False{}: Fd{Mm.Fc{M.M_pl{[], []}, same, ea_es(ea), Mm.Uv_no{}}, [s], eb_go(ea_es(ea), []), False{}, sh, fi}

def fd_mk(m: Maybe<&2, M.Im>, +s: G.GVal, +same: Bool, +ea: Ea, +sh: Nat, +fi: Nat, +slv: F64) -> Fd:
  match m:
    case None{}: fd_none(is_bpg(s), s, same, ea, sh, fi, slv)
    case Some{+im}:
      +es = ea_es(ea)
      +fc = {Mm.Fc{im, same, es, Mm.uv_of(F64.is_lt(0.0f64, slv), s, es, slv)} : Mm.Fc}
      Fd{fc, [s], fbox(im, eb_go(es, []), fc, s), ea_ok(ea), sh, fi}

def fd_hx(+w: G.Helicoid, +f: Ty.Face, +x: Ty.Ix, +same: Bool, +sh: Nat, +fi: Nat) -> Fd:
  +zs = HX.hx_zspan(w, f, x)
  +z0 = V.v2_x(zs)
  +z1 = V.v2_y(zs)
  Fd{Mm.Fc{M.M_no{}, same, [], Mm.Uv_hx{[G.GV_hx{w}], z0, z1}}, [G.GV_hx{w}], HX.hx_bx(w, z0, z1), True{}, sh, fi}

def fd_of_s(+s: G.GVal, +f: Ty.Face, +x: Ty.Ix, +ls: List<&2, Ty.HLoop>, +same: Bool, +sh: Nat, +fi: Nat, +slv: F64) -> Fd:
  match s:
    case G.GV_hx{w}: fd_hx(w, f, x, same, sh, fi)
    case _: fd_mk(S.gv_im(s), s, same, lps_go(ls, x, Ea{[], True{}}), sh, fi, slv)

def fd_of(f: Ty.Face, +x: Ty.Ix, +sh: Nat, +fi: Nat) -> Fd:
  Ty.Fa{g, +s, +ls, +same, +slv, sla} = f
  fd_of_s(s, f, x, ls, same, sh, fi, slv)

def fj_hs(hs: List<&2, Ty.HFace>, +sh: Nat) -> List<&2, FJ>:
  match hs:
    case []: []
    case +h <> t: FJ{h, sh} <> fj_hs(t, sh)

def fj_shs(ss: List<&2, Ty.Shell>, +i: Nat) -> List<&2, FJ>:
  match ss:
    case []: []
    case s <> t:
      Ty.Sh{g, hs, k} = s
      List.append(&2, FJ, fj_hs(hs, i), fj_shs(t, Nat.add(i, 1n)))

def fd_x(+x: Ty.Ix, +h: Ty.HFace, +sh: Nat) -> Fd:
  Ty.HF{+fi, +g} = h
  fd_of(Ty.tres_fa(Ty.ix_fa(x, h)), x, sh, fi)

def fd_job(x: Ty.Ix, j: FJ) -> Fd:
  FJ{+h, +sh} = j
  fd_x(x, h, sh)

def fj_f(+x: Ty.Ix, j: FJ) -> Ty.Face:
  FJ{h, sh} = j
  Ty.tres_fa(Ty.ix_fa(x, h))

def at_im(m: Maybe<&2, M.Im>, +s: G.GVal, +same: Bool, +es: List<&2, Mm.Er>, +slv: F64, +p: V.Point) -> U64:
  match m:
    case None{}: 2u64
    case Some{+im}: Mm.member({Mm.Fc{im, same, es, Mm.uv_of(F64.is_lt(0.0f64, slv), s, es, slv)} : Mm.Fc}, M.p3(p), im)

def at_face(f: Ty.Face, +x: Ty.Ix, +p: V.Point) -> U64:
  Ty.Fa{g, +s, +ls, +same, +slv, sla} = f
  at_im(S.gv_im(s), s, same, ea_es(lps_go(ls, x, Ea{[], True{}})), slv, p)

def fds_js(+x: Ty.Ix, +js: List<&2, FJ>) -> List<&2, Fd>:
  B.pmap_g(~FJ, ~Ty.Ix, ~Fd, ~fd_job, 1, x, js)

def fds_of(+b: Ty.Brep) -> List<&2, Fd>:
  B.pmap_g(~FJ, ~Ty.Ix, ~Fd, ~fd_job, 1, Ty.ix_of(b), fj_shs(Ty.brep_shs(b), 0n))

def fd_bx(f: Fd) -> List<&2, I.I>:
  Fd{fc, g, bx, ok, sh, fi} = f
  bx

def fd_sh(f: Fd) -> Nat:
  Fd{fc, g, bx, ok, sh, fi} = f
  sh

def fd_fc(f: Fd) -> Mm.Fc:
  Fd{fc, g, bx, ok, sh, fi} = f
  fc

def fd_im(f: Fd) -> M.Im:
  Mm.fc_s(fd_fc(f))

def g1(xs: List<&2, G.GVal>) -> G.GVal:
  match xs:
    case []: Ty.surf_zero()
    case x <> t: x

def fd_g(f: Fd) -> G.GVal:
  Fd{fc, g, bx, ok, sh, fi} = f
  g1(g)

def fd_ok(f: Fd) -> Bool:
  Fd{fc, g, bx, ok, sh, fi} = f
  ok

def fd_fi(f: Fd) -> Nat:
  Fd{fc, g, bx, ok, sh, fi} = f
  fi

def bbox(fs: List<&2, Fd>, +acc: List<&2, I.I>) -> List<&2, I.I>:
  match fs:
    case []: acc
    case f <> t:
      +b = fd_bx(f)
      bbox(t, Bool.pick(List<&2, I.I>, Nat.is_eq(List.length(&2, I.I, acc), 0n), b, X.vhull(acc, b)))

def rc_st(r: Rc) -> U64:
  Rc{n, st} = r
  st

def rc_n(r: Rc) -> Nat:
  Rc{n, st} = r
  n

def rc_put(r: Rc, +inc: Bool, +s: U64) -> Rc:
  Rc{+n, st} = r
  Rc{Bool.pick(Nat, inc, Nat.add(n, 1n), n), U64.max(st, s)}

def pt_hit(+lo: F64, +hi: F64, +m: U64, +self: Bool, +e0: F64, +acc: Rc) -> Rc:
  +origin = Bool.and(self, F64.is_le(hi, e0))
  +near = F64.is_le(lo, e0)
  +skip = Bool.or(origin, U64.is_eq(m, 0u64))
  Bool.pick(Rc, skip, acc,
    Bool.pick(Rc, U64.is_eq(m, 1u64), Bool.pick(Rc, near, rc_put(acc, False{}, 1u64), rc_put(acc, True{}, 0u64)), rc_put(acc, False{}, 2u64)))

def un_hit(+hi: F64, +m: U64, +self: Bool, +e0: F64, +acc: Rc) -> Rc:
  Bool.pick(Rc, Bool.or(Bool.and(self, F64.is_le(hi, e0)), U64.is_eq(m, 0u64)), acc, rc_put(acc, False{}, 2u64))

def hit_one(h: S.Hit, +fc: Mm.Fc, +im: M.Im, +self: Bool, +e0: F64, +acc: Rc) -> Rc:
  match h:
    case S.H_pt{+s, t, +pb, c}: pt_hit(I.i_lo(s), I.i_hi(s), Mm.member(fc, pb, im), self, e0, acc)
    case S.H_un{+s, t, +pb}: un_hit(I.i_hi(s), Mm.member(fc, pb, im), self, e0, acc)
    case _: rc_put(acc, False{}, 2u64)

def hits_go(hs: List<&2, S.Hit>, +fc: Mm.Fc, +im: M.Im, +self: Bool, +e0: F64, +acc: Rc) -> Rc:
  match hs:
    case []: acc
    case h <> t: hits_go(t, fc, im, self, e0, hit_one(h, fc, im, self, e0, acc))

def seg_box(+p: V.Point, +d: V.Dir, +tmax: F64) -> List<&2, I.I>:
  +a = M.p3(p)
  X.vhull(a, X.vadd(a, Mm.vs(I.ipt(tmax), M.d3(d))))

def rm_ax(+lo: F64, +hi: F64, +p: F64, +d: F64, +pad: F64, +t: I.I) -> I.I:
  +a = F64.sub(F64.sub(lo, pad), p)
  +c = F64.sub(F64.add(hi, pad), p)
  +flat = F64.is_lt(F64.abs(d), 1.0e-300f64)
  +u = F64.div(a, d)
  +v = F64.div(c, d)
  Bool.pick(I.I, flat, Bool.pick(I.I, Bool.and(F64.is_le(a, 0.0f64), F64.is_le(0.0f64, c)), t, I.I{1.0f64, 0.0f64}),
    I.I{F64.max(I.i_lo(t), F64.min(u, v)), F64.min(I.i_hi(t), F64.max(u, v))})

def rm_box(+x0: F64, +x1: F64, +y0: F64, +y1: F64, +z0: F64, +z1: F64, +p: V.Point, +d: V.Dir, +tmax: F64) -> Bool:
  V.Pt{+px, +py, +pz} = p
  V.Dr{+dx, +dy, +dz} = d
  +m = F64.max(F64.max(F64.max(F64.abs(px), F64.abs(py)), F64.abs(pz)), tmax)
  +pad = F64.mul(1.0e-9f64, F64.add(1.0f64, m))
  +t = rm_ax(z0, z1, pz, dz, pad, rm_ax(y0, y1, py, dy, pad, rm_ax(x0, x1, px, dx, pad, I.I{F64.neg(pad), F64.add(tmax, pad)})))
  F64.is_lt(I.i_hi(t), I.i_lo(t))

def ray_miss(+bx: List<&2, I.I>, +p: V.Point, +d: V.Dir, +tmax: F64) -> Bool:
  +x = X.vn(bx, 0n)
  +y = X.vn(bx, 1n)
  +z = X.vn(bx, 2n)
  Bool.and(Nat.is_eq(List.length(&2, I.I, bx), 3n),
    rm_box(I.i_lo(x), I.i_hi(x), I.i_lo(y), I.i_hi(y), I.i_lo(z), I.i_hi(z), p, d, tmax))

def face_code_hit(miss: Bool, +ok: Bool) -> U64:
  match miss:
    case True{}: 0u64
    case False{}: Bool.pick(U64, ok, 1u64, 2u64)

def face_code_go(disj: Bool, +bx: List<&2, I.I>, +ok: Bool, +p: V.Point, +d: V.Dir, +tmax: F64) -> U64:
  match disj:
    case True{}: 0u64
    case False{}: face_code_hit(ray_miss(bx, p, d, tmax), ok)

def face_code(+f: Fd, +sb: List<&2, I.I>, +p: V.Point, +d: V.Dir, +tmax: F64) -> U64:
  +bx = fd_bx(f)
  face_code_go(X.vdisj(bx, sb), bx, fd_ok(f), p, d, tmax)

def hx_hit(h: Y.Hx) -> S.Hit:
  match h:
    case Y.Hx_c{w}: w
    case Y.Hx_uv{+sp, u, v, +b, k}: S.H_pt{sp, X.iz(), b, k}
    case Y.Hx_un3{+sp, u, v}: S.H_un{sp, X.iz(), [M.i_all(), M.i_all(), M.i_all()]}

def hx_hits(hs: List<&2, Y.Hx>) -> List<&2, S.Hit>:
  match hs:
    case []: []
    case h <> t: hx_hit(h) <> hx_hits(t)

def hits_any(+g: G.GVal, +d: G.Dom, +s: G.GVal, im: M.Im) -> List<&2, S.Hit>:
  match im:
    case M.M_no{}: hx_hits(Y.inter_cs_w(g, d, s, 40n))
    case _: S.inter_cs(g, d, s, 40n)

def ray_hx_add(+r: HX.HxRc, +acc: Rc) -> Rc:
  Rc{+n, +st} = acc
  Rc{Nat.add(n, HX.hxrc_n(r)), U64.max(st, HX.hxrc_st(r))}

def ray_face_uv(u: Mm.Uv, +f: Fd, +fc: Mm.Fc, +p: V.Point, +d: V.Dir, +tmax: F64, +self: Bool, +e0: F64, +acc: Rc) -> Rc:
  match u:
    case Mm.Uv_hx{+gw, +z0, +z1}: ray_hx_add(HX.hx_ray(HX.hx_unbox(gw), z0, z1, p, d, tmax, self, e0), acc)
    case _: hits_go(hits_any(G.GV_ln{G.Ln{p, d}}, G.Dom{0.0f64, tmax}, fd_g(f), Mm.fc_s(fc)), fc, Mm.fc_s(fc), self, e0, acc)

def ray_face(k: U64, +f: Fd, +p: V.Point, +d: V.Dir, +tmax: F64, +self: Bool, +e0: F64, +acc: Rc) -> Rc:
  match k:
    case 0u64: acc
    case 1u64:
      +fc = fd_fc(f)
      ray_face_uv(Mm.fc_uv(fc), f, fc, p, d, tmax, self, e0, acc)
    case _: rc_put(acc, False{}, 2u64)

def ray(fs: List<&2, Fd>, stop: Bool, +p: V.Point, +d: V.Dir, +tmax: F64, +sb: List<&2, I.I>, +skip: Nat, +i: Nat, +e0: F64, +acc: Rc) -> Rc:
  match fs:
    case []: acc
    case +f <> t:
      match stop:
        case True{}: acc
        case False{}:
          +r = ray_face(face_code(f, sb, p, d, tmax), f, p, d, tmax, Nat.is_eq(i, skip), e0, acc)
          ray(t, U64.is_eq(rc_st(r), 2u64), p, d, tmax, sb, skip, Nat.add(i, 1n), e0, r)

def dr(+x: F64, +y: F64, +z: F64) -> V.Dir:
  V.Dr{x, y, z}

def dirs() -> List<&2, V.Dir>:
  [dr(0.5773502691896258f64, 0.6123724356957945f64, 0.5400617248673217f64),
    dr(F64.neg(0.7071067811865476f64), 0.31622776601683794f64, 0.6324555320336759f64),
    dr(0.2182178902359924f64, F64.neg(0.8728715609439696f64), 0.4364357804719848f64),
    dr(F64.neg(0.3354101966249685f64), F64.neg(0.4472135954999579f64), F64.neg(0.8291561975888499f64)),
    dr(0.8017837257372732f64, 0.2672612419124244f64, F64.neg(0.5345224838248488f64)),
    dr(F64.neg(0.1230914909793327f64), 0.9847319278346618f64, F64.neg(0.1230914909793327f64)),
    dr(0.4264014327112209f64, F64.neg(0.4264014327112209f64), F64.neg(0.7977240352174656f64))]

def pt_of(+q: List<&2, I.I>) -> V.Point:
  V.Pt{I.imid(X.vn(q, 0n)), I.imid(X.vn(q, 1n)), I.imid(X.vn(q, 2n))}

def dr_of(+q: List<&2, I.I>) -> V.Dir:
  V.Dr{I.imid(X.vn(q, 0n)), I.imid(X.vn(q, 1n)), I.imid(X.vn(q, 2n))}

def reach(+bb: List<&2, I.I>, +p: V.Point, +d: V.Dir) -> F64:
  +w = X.vsub(bb, M.p3(p))
  +far = I.isqrt(X.vdot(w, w))
  +dd = I.isqrt(X.vdot(M.d3(d), M.d3(d)))
  F64.add(I.i_hi(I.idiv(I.ipt(I.i_hi(far)), dd)), 1.0f64)

def shoot(+fs: List<&2, Fd>, +bb: List<&2, I.I>, +p: V.Point, +d: V.Dir, +skip: Nat, +ef: F64) -> Rc:
  +tmax = reach(bb, p, d)
  ray(fs, False{}, p, d, tmax, seg_box(p, d, tmax), skip, 0n, F64.mul(tmax, ef), Rc{0n, 0u64})

def odd(+n: Nat) -> Bool:
  Nat.is_eq(Nat.mod(n, 2n), 1n)

def none_skip() -> Nat:
  1000000000n

def cl_fin(st: U64, +n: Nat) -> U64:
  match st:
    case 0u64: Bool.pick(U64, odd(n), 1u64, 0u64)
    case 1u64: 3u64
    case _: 2u64

def cl_go(ds: List<&2, V.Dir>, +st: U64, +n: Nat, +fs: List<&2, Fd>, +bb: List<&2, I.I>, +p: V.Point) -> U64:
  match ds:
    case []: cl_fin(st, n)
    case d <> t:
      match st:
        case 0u64: cl_fin(st, n)
        case 1u64: cl_fin(st, n)
        case _:
          +r = shoot(fs, bb, p, d, none_skip(), 9.094947017729282e-13f64)
          cl_go(t, rc_st(r), rc_n(r), fs, bb, p)

def dist(+s: M.Im, +p: List<&2, I.I>) -> F64:
  +v = M.im_val(s, p)
  +g = M.im_grad(s, p)
  I.i_hi(I.idiv(I.ipt(X.imag(v)), I.isqrt(X.vdot(g, g))))

def wide(xs: List<&2, I.I>, +e: F64) -> List<&2, I.I>:
  match xs:
    case []: []
    case x <> t: I.iwiden(x, e) <> wide(t, e)

def near_uv(u: Mm.Uv, +f: Fd, +p: List<&2, I.I>, +eps: F64) -> Bool:
  match u:
    case Mm.Uv_hx{+gw, +z0, +z1}: HX.hx_on(HX.hx_unbox(gw), z0, z1, pt_of(p), eps)
    case _: F64.is_le(dist(fd_im(f), p), eps)

def near_ok(ok: Bool, +f: Fd, +p: List<&2, I.I>, +eps: F64) -> Bool:
  match ok:
    case False{}: False{}
    case True{}: near_uv(Mm.fc_uv(fd_fc(f)), f, p, eps)

def near_in(far: Bool, +f: Fd, +p: List<&2, I.I>, +eps: F64) -> Bool:
  match far:
    case True{}: False{}
    case False{}: near_ok(fd_ok(f), f, p, eps)

def near_wide(+f: Fd, +p: List<&2, I.I>, +pw: List<&2, I.I>, +eps: F64) -> Bool:
  near_in(X.vdisj(fd_bx(f), pw), f, p, eps)

def near_face(+f: Fd, +p: List<&2, I.I>, +eps: F64) -> Bool:
  near_wide(f, p, wide(p, eps), eps)

def on_one(near: Bool, +f: Fd, +p: List<&2, I.I>) -> Bool:
  match near:
    case False{}: False{}
    case True{}: Bool.not(U64.is_eq(Mm.member(fd_fc(f), p, fd_im(f)), 0u64))

def on_bd_w_zz(fs: List<&2, Fd>, zz: Bool, +p: List<&2, I.I>, +pw: List<&2, I.I>, +eps: F64) -> Bool:
  match fs:
    case []: zz
    case +f <> t:
      match zz:
        case True{}: True{}
        case False{}: on_bd_w_zz(t, on_one(near_wide(f, p, pw, eps), f, p), p, pw, eps)

def on_bd_w(fs: List<&2, Fd>, +p: List<&2, I.I>, +pw: List<&2, I.I>, +eps: F64) -> Bool:
  on_bd_w_zz(fs, False{}, p, pw, eps)

def on_bd(+fs: List<&2, Fd>, +p: List<&2, I.I>, +eps: F64) -> Bool:
  on_bd_w(fs, p, wide(p, eps), eps)

def eps_of(+bb: List<&2, I.I>) -> F64:
  F64.mul(F64.add(X.vwid(bb), 1.0f64), 9.094947017729282e-13f64)

def cl_pick(on: Bool, +fs: List<&2, Fd>, +bb: List<&2, I.I>, +p: V.Point) -> U64:
  match on:
    case True{}: 3u64
    case False{}: cl_go(dirs(), 2u64, 0n, fs, bb, p)

def cl_box(far: Bool, +fs: List<&2, Fd>, +bb: List<&2, I.I>, +p: V.Point) -> U64:
  match far:
    case True{}: 0u64
    case False{}: cl_pick(on_bd(fs, M.p3(p), eps_of(bb)), fs, bb, p)

def classify_in(+fs: List<&2, Fd>, +bb: List<&2, I.I>, +p: V.Point) -> U64:
  cl_box(X.vdisj(bb, wide(M.p3(p), eps_of(bb))), fs, bb, p)

def classify(+fs: List<&2, Fd>, +p: V.Point) -> U64:
  classify_in(fs, bbox(fs, []), p)

def unit(+v: List<&2, I.I>) -> List<&2, I.I>:
  Mm.vs(I.idiv(I.ipt(1.0f64), I.isqrt(X.vdot(v, v))), v)

def proj(s: M.Im, +p: List<&2, I.I>) -> List<&2, I.I>:
  match s:
    case M.M_pl{+o, +n}: X.vsub(p, Mm.vs(I.idiv(X.vdot(X.vsub(p, o), n), X.vdot(n, n)), n))
    case M.M_sp{+c, r}: X.vadd(c, Mm.vs(r, unit(X.vsub(p, c))))
    case M.M_cy{+o, +a, r}:
      +m = X.vsub(p, o)
      +f = Mm.vs(I.idiv(X.vdot(a, m), X.vdot(a, a)), a)
      X.vadd(X.vadd(o, f), Mm.vs(r, unit(X.vsub(m, f))))
    case M.M_co{+o, +a, +k}:
      +m = X.vsub(p, o)
      +h = X.vdot(a, m)
      +ah = Mm.vs(Bool.pick(I.I, X.ineg_c(h), I.ipt(F64.neg(1.0f64)), I.ipt(1.0f64)), unit(a))
      +e = unit(X.vsub(m, Mm.vs(I.idiv(h, X.vdot(a, a)), a)))
      +g = unit(X.vadd(ah, Mm.vs(k, e)))
      X.vadd(o, Mm.vs(X.vdot(m, g), g))
    case M.M_to{+o, +a, +bigr, r}:
      +m = X.vsub(p, o)
      +c = X.vadd(o, Mm.vs(bigr, unit(X.vsub(m, Mm.vs(I.idiv(X.vdot(a, m), X.vdot(a, a)), a)))))
      X.vadd(c, Mm.vs(r, unit(X.vsub(p, c))))
    case M.M_no{}: [M.i_all(), M.i_all(), M.i_all()]

def snap(+q: List<&2, I.I>) -> List<&2, I.I>:
  M.p3(pt_of(q))

def cand(+k: F64, +r: List<&2, I.I>, +w: List<&2, I.I>, +fc: Mm.Fc, +im: M.Im) -> Maybe<&2, List<&2, I.I>>:
  +q = snap(proj(im, snap(X.vadd(r, Mm.vs(I.ipt(k), w)))))
  Bool.pick(Maybe<&2, List<&2, I.I>>, Bool.and(X.vfin(q), U64.is_eq(Mm.member_lim(fc, q, im, 12n), 1u64)), Some{q}, None{})

def ip_try(ks: List<&2, F64>, +m: Maybe<&2, List<&2, I.I>>, +r: List<&2, I.I>, +w: List<&2, I.I>, +fc: Mm.Fc, +im: M.Im) -> Maybe<&2, List<&2, I.I>>:
  match ks:
    case []: m
    case k <> t:
      match m:
        case Some{q}: Some{q}
        case None{}: ip_try(t, cand(k, r, w, fc, im), r, w, fc, im)

def scales(+l: F64) -> List<&2, F64>:
  [F64.mul(l, 0.0625f64), F64.mul(l, 0.00390625f64), F64.mul(l, 0.000244140625f64), F64.mul(l, 1.52587890625e-05f64)]

def ip_edge(+e: Mm.Er, +fc: Mm.Fc, +im: M.Im) -> Maybe<&2, List<&2, I.I>>:
  +c = Mm.er_c(e)
  +r = snap(R.cv_box(c, I.ipt(0.5f64)))
  +tl = Mm.neg_if(Mm.er_fwd(e), R.cv_der(c, I.ipt(0.5f64)))
  +nf = Mm.neg_if(Mm.fc_same(fc), M.im_grad(im, r))
  +w = unit(M.cross(nf, tl))
  +l = X.vwid(R.cv_hbox(c))
  Bool.pick(Maybe<&2, List<&2, I.I>>, X.vfin(w), ip_try(scales(l), None{}, r, w, fc, im), None{})

def ip_es(es: List<&2, Mm.Er>, +m: Maybe<&2, List<&2, I.I>>, +fc: Mm.Fc, +im: M.Im) -> Maybe<&2, List<&2, I.I>>:
  match es:
    case []: m
    case e <> t:
      match m:
        case Some{q}: Some{q}
        case None{}: ip_es(t, ip_edge(e, fc, im), fc, im)

def ip_uv(u: Mm.Uv, +fc: Mm.Fc, +im: M.Im) -> Maybe<&2, List<&2, I.I>>:
  match u:
    case Mm.Uv_hx{+gw, +z0, +z1}:
      +w = HX.hx_unbox(gw)
      +ts = HX.hx_t_span(w, z0, z1)
      +tm = F64.mul(0.5f64, F64.add(V.v2_x(ts), V.v2_y(ts)))
      Some{M.p3(HX.hx_pt(w, tm, 0.5f64))}
    case _: ip_es(Mm.fc_es(fc), None{}, fc, im)

def ip_ok(ok: Bool, +fc: Mm.Fc, +im: M.Im) -> Maybe<&2, List<&2, I.I>>:
  match ok:
    case True{}: ip_uv(Mm.fc_uv(fc), fc, im)
    case False{}: None{}

def interior(+f: Fd) -> Maybe<&2, List<&2, I.I>>:
  +fc = fd_fc(f)
  ip_ok(fd_ok(f), fc, fd_im(f))

def ip_nrm(u: Mm.Uv, +f: Fd, +q: List<&2, I.I>) -> List<&2, I.I>:
  match u:
    case Mm.Uv_hx{+gw, +z0, +z1}:
      +w = HX.hx_unbox(gw)
      +ts = HX.hx_t_span(w, z0, z1)
      +tm = F64.mul(0.5f64, F64.add(V.v2_x(ts), V.v2_y(ts)))
      M.d3(HX.hx_nrm_raw(w, tm, 0.5f64))
    case _: M.im_grad(fd_im(f), q)

def ip_mk(m: Maybe<&2, List<&2, I.I>>, +i: Nat, +f: Fd) -> Maybe<&2, Ip>:
  match m:
    case None{}: None{}
    case Some{+q}: Some{Ip{i, q, Mm.neg_if(Mm.fc_same(fd_fc(f)), ip_nrm(Mm.fc_uv(fd_fc(f)), f, q))}}

def ip_sel(ok: Bool, +f: Fd, +i: Nat) -> Maybe<&2, Ip>:
  match ok:
    case True{}: ip_mk(interior(f), i, f)
    case False{}: None{}

def ip_find(fs: List<&2, Fd>, +m: Maybe<&2, Ip>, +s: Nat, +i: Nat) -> Maybe<&2, Ip>:
  match fs:
    case []: m
    case +f <> t:
      match m:
        case Some{x}: Some{x}
        case None{}: ip_find(t, ip_sel(Nat.is_eq(fd_sh(f), s), f, i), s, Nat.add(i, 1n))

def off_dir(+n: List<&2, I.I>, +g: V.Dir) -> List<&2, I.I>:
  X.vadd(unit(n), Mm.vs(I.ipt(0.25f64), M.d3(g)))

def or_shot(ok: Bool, +fs: List<&2, Fd>, +bb: List<&2, I.I>, +p: V.Point, +d: V.Dir, +i: Nat) -> Rc:
  match ok:
    case True{}: shoot(fs, bb, p, d, i, 9.313225746154785e-10f64)
    case False{}: Rc{0n, 2u64}

def or_fin(st: U64, +n: Nat) -> U64:
  match st:
    case 0u64: Bool.pick(U64, odd(n), 0u64, 1u64)
    case _: 2u64

def or_go(ds: List<&2, V.Dir>, +st: U64, +n: Nat, +fs: List<&2, Fd>, +bb: List<&2, I.I>, +ip: Ip) -> U64:
  match ds:
    case []: or_fin(st, n)
    case g <> t:
      match st:
        case 0u64: or_fin(st, n)
        case _:
          Ip{+i, +q, +nv} = ip
          +d = dr_of(off_dir(nv, g))
          +ok = X.ipos(X.vdot(M.d3(d), nv))
          +r = or_shot(ok, fs, bb, pt_of(q), d, i)
          or_go(t, rc_st(r), rc_n(r), fs, bb, Ip{i, q, nv})

def orient_of(m: Maybe<&2, Ip>, +fs: List<&2, Fd>, +bb: List<&2, I.I>) -> U64:
  match m:
    case None{}: 2u64
    case Some{ip}: or_go(dirs(), 2u64, 0n, fs, bb, ip)

def or_try(cs: List<&2, Fd>, +st: U64, +fs: List<&2, Fd>, +bb: List<&2, I.I>, +s: Nat, +i: Nat) -> U64:
  match cs:
    case []: st
    case +f <> t:
      match st:
        case 2u64: or_try(t, orient_of(ip_sel(Nat.is_eq(fd_sh(f), s), f, i), fs, bb), fs, bb, s, Nat.add(i, 1n))
        case _: st

def orient(+fs: List<&2, Fd>, +bb: List<&2, I.I>, +s: Nat) -> U64:
  or_try(fs, 2u64, fs, bb, s, 0n)

def or_one(+fs: List<&2, Fd>, +bb: List<&2, I.I>, +s: Nat) -> List<&2, Fi>:
  +r = orient(fs, bb, s)
  Bool.pick(List<&2, Fi>, U64.is_eq(r, 1u64), [], [Fi{Bool.pick(String, U64.is_eq(r, 0u64), "inverted-shell", "orientation-uncertain"), s, 0n}])

def or_shs(hs: List<&2, Nat>, +fs: List<&2, Fd>, +bb: List<&2, I.I>) -> List<&2, Fi>:
  match hs:
    case []: []
    case h <> t: List.append(&2, Fi, or_one(fs, bb, h), or_shs(t, fs, bb))

def nat_in_zz(xs: List<&2, Nat>, zz: Bool, +i: Nat) -> Bool:
  match xs:
    case []: zz
    case x <> t:
      match zz:
        case True{}: True{}
        case False{}: nat_in_zz(t, Nat.is_eq(x, i), i)

def nat_in(xs: List<&2, Nat>, +i: Nat) -> Bool:
  nat_in_zz(xs, False{}, i)

def in_shs(fs: List<&2, Fd>, +hs: List<&2, Nat>) -> List<&2, Fd>:
  match fs:
    case []: []
    case +f <> t:
      +rest = in_shs(t, hs)
      Bool.pick(List<&2, Fd>, nat_in(hs, fd_sh(f)), f <> rest, rest)

def hs_idx(h: Ty.HShell) -> Nat:
  Ty.HS{i, g} = h
  i

def hs_ids(hs: List<&2, Ty.HShell>) -> List<&2, Nat>:
  match hs:
    case []: []
    case h <> t: hs_idx(h) <> hs_ids(t)

def so_ids(o: Ty.HShell, cs: List<&2, Ty.HShell>) -> List<&2, Nat>:
  hs_idx(o) <> hs_ids(cs)

def so_or(s: Ty.Solid, +fs: List<&2, Fd>) -> List<&2, Fi>:
  Ty.So{g, o, cs} = s
  +ids = so_ids(o, cs)
  +sub = in_shs(fs, ids)
  or_shs(ids, sub, bbox(sub, []))

def sos_or(ss: List<&2, Ty.Solid>, +fs: List<&2, Fd>) -> List<&2, Fi>:
  match ss:
    case []: []
    case s <> t: List.append(&2, Fi, so_or(s, fs), sos_or(t, fs))

def of_sh(fs: List<&2, Fd>, +s: Nat) -> List<&2, Fd>:
  match fs:
    case []: []
    case +f <> t:
      +rest = of_sh(t, s)
      Bool.pick(List<&2, Fd>, Nat.is_eq(fd_sh(f), s), f <> rest, rest)

def ip_q(m: Maybe<&2, Ip>) -> Maybe<&2, List<&2, I.I>>:
  match m:
    case None{}: None{}
    case Some{x}:
      Ip{i, q, n} = x
      Some{q}

def nest_one(m: Maybe<&2, List<&2, I.I>>, +fs: List<&2, Fd>, +bb: List<&2, I.I>, +s: Nat, +want: U64) -> U64:
  match m:
    case None{}: 2u64
    case Some{q}:
      +r = classify_in(fs, bb, pt_of(q))
      Bool.pick(U64, U64.is_eq(r, want), 1u64, Bool.pick(U64, Bool.or(U64.is_eq(r, 0u64), U64.is_eq(r, 1u64)), 0u64, 2u64))

def nest_fi(+r: U64, +bad: String, +a: Nat, +b: Nat) -> List<&2, Fi>:
  Bool.pick(List<&2, Fi>, U64.is_eq(r, 1u64), [], [Fi{Bool.pick(String, U64.is_eq(r, 0u64), bad, "nesting-uncertain"), a, b}])

def cav_if(same: Bool, +fs: List<&2, Fd>, +c: Nat, +d: Nat, +rest: List<&2, Fi>) -> List<&2, Fi>:
  match same:
    case True{}: rest
    case False{}:
      +sub = of_sh(fs, d)
      +q = ip_q(ip_find(fs, None{}, c, 0n))
      List.append(&2, Fi, nest_fi(nest_one(q, sub, bbox(sub, []), d, 0u64), "cavities-nested", c, d), rest)

def cav_vs(cs: List<&2, Ty.HShell>, +fs: List<&2, Fd>, +c: Nat) -> List<&2, Fi>:
  match cs:
    case []: []
    case h <> t:
      +d = hs_idx(h)
      cav_if(Nat.is_eq(d, c), fs, c, d, cav_vs(t, fs, c))

def cav_go(cs: List<&2, Ty.HShell>, +all: List<&2, Ty.HShell>, +fs: List<&2, Fd>, +o: Nat) -> List<&2, Fi>:
  match cs:
    case []: []
    case h <> t:
      +c = hs_idx(h)
      +out = of_sh(fs, o)
      +q = ip_q(ip_find(fs, None{}, c, 0n))
      List.append(&2, Fi, nest_fi(nest_one(q, out, bbox(out, []), o, 1u64), "cavity-outside", c, o),
        List.append(&2, Fi, cav_vs(all, fs, c), cav_go(t, all, fs, o)))

def so_nest(s: Ty.Solid, +fs: List<&2, Fd>) -> List<&2, Fi>:
  Ty.So{g, o, +cs} = s
  cav_go(cs, cs, fs, hs_idx(o))

def sos_nest(ss: List<&2, Ty.Solid>, +fs: List<&2, Fd>) -> List<&2, Fi>:
  match ss:
    case []: []
    case s <> t: List.append(&2, Fi, so_nest(s, fs), sos_nest(t, fs))

def so_or_k(k: Bool, s: Ty.Solid, +fs: List<&2, Fd>) -> List<&2, Fi>:
  match k:
    case True{}: []
    case False{}: so_or(s, fs)

def so_nest_k(k: Bool, s: Ty.Solid, +fs: List<&2, Fd>) -> List<&2, Fi>:
  match k:
    case True{}: []
    case False{}: so_nest(s, fs)

def sos_or_s(ss: List<&2, Ty.Solid>, +fs: List<&2, Fd>, sk: List<&2, Bool>) -> List<&2, Fi>:
  match ss:
    case []: []
    case s <> t:
      match sk:
        case []: List.append(&2, Fi, so_or(s, fs), sos_or(t, fs))
        case k <> kt: List.append(&2, Fi, so_or_k(k, s, fs), sos_or_s(t, fs, kt))

def sos_nest_s(ss: List<&2, Ty.Solid>, +fs: List<&2, Fd>, sk: List<&2, Bool>) -> List<&2, Fi>:
  match ss:
    case []: []
    case s <> t:
      match sk:
        case []: List.append(&2, Fi, so_nest(s, fs), sos_nest(t, fs))
        case k <> kt: List.append(&2, Fi, so_nest_k(k, s, fs), sos_nest_s(t, fs, kt))

def solid_fi_s(+b: Ty.Brep, +fs: List<&2, Fd>, +sk: List<&2, Bool>) -> List<&2, Fi>:
  +ss = Ty.brep_sos(b)
  List.append(&2, Fi, sos_or_s(ss, fs, sk), sos_nest_s(ss, fs, sk))

def solid_fi(+b: Ty.Brep, +fs: List<&2, Fd>) -> List<&2, Fi>:
  solid_fi_s(b, fs, [])

def reps3(n: Nat) -> List<&2, U64>:
  match n:
    case 0n: []
    case 1n+m: 3u64 <> reps3(m)

def sh_put(+m: B.Tb<&2, U64>, +i: U32, x: U64) -> B.Tb<&2, U64>:
  B.tb_set(U64, m, i, U64.and(B.tb_get(U64, m, i), x))

def sh_mask(fs: List<&2, Fd>, ts: List<&2, U64>, +m: B.Tb<&2, U64>) -> B.Tb<&2, U64>:
  match fs:
    case []: m
    case f <> ft:
      match ts:
        case []: sh_mask(ft, [], B.tb_set(U64, m, U32.from_nat(fd_sh(f)), 0u64))
        case x <> xt: sh_mask(ft, xt, sh_put(m, U32.from_nat(fd_sh(f)), x))

def ids_mask(hs: List<&2, Nat>, +m: B.Tb<&2, U64>, +acc: U64) -> U64:
  match hs:
    case []: acc
    case h <> t: ids_mask(t, m, U64.and(acc, B.tb_get(U64, m, U32.from_nat(h))))

def sk_go(ss: List<&2, Ty.Solid>, +m: B.Tb<&2, U64>, +na: Nat, +i: Nat) -> List<&2, Bool>:
  match ss:
    case []: []
    case s <> t:
      Ty.So{g, o, cs} = s
      Bool.not(U64.is_eq(U64.and(ids_mask(so_ids(o, cs), m, 3u64), Bool.pick(U64, Nat.is_lt(i, na), 1u64, 2u64)), 0u64)) <> sk_go(t, m, na, Nat.add(i, 1n))

def sk_any_one(cs: List<&2, Ty.HShell>, o: Ty.HShell, +m: B.Tb<&2, U64>) -> Bool:
  match cs:
    case []: Bool.not(U64.is_eq(ids_mask(so_ids(o, []), m, 3u64), 0u64))
    case _ <> _: False{}

def sk_any_go(ss: List<&2, Ty.Solid>, +m: B.Tb<&2, U64>) -> List<&2, Bool>:
  match ss:
    case []: []
    case s <> t:
      Ty.So{g, o, cs} = s
      sk_any_one(cs, o, m) <> sk_any_go(t, m)

def sk_of_any(+b: Ty.Brep, +fs: List<&2, Fd>, +ts: List<&2, U64>) -> List<&2, Bool>:
  sk_any_go(Ty.brep_sos(b), sh_mask(fs, ts, B.tb_of(U64, reps3(List.length(&2, Ty.Shell, Ty.brep_shs(b))), 0u64)))

def sk_of(+b: Ty.Brep, +fs: List<&2, Fd>, +ts: List<&2, U64>, +na: Nat) -> List<&2, Bool>:
  sk_go(Ty.brep_sos(b), sh_mask(fs, ts, B.tb_of(U64, reps3(List.length(&2, Ty.Shell, Ty.brep_shs(b))), 0u64)), na, 0n)

def fd_dflt() -> Fd:
  Fd{Mm.Fc{M.M_pl{[], []}, True{}, [], Mm.Uv_no{}}, [], [], False{}, 0n, 0n}

def kf(+x: F64, +acc: List<&2, U64>) -> List<&2, U64>:
  F64.bits(x) <> acc

def kpt(+p: V.Point, +acc: List<&2, U64>) -> List<&2, U64>:
  V.Pt{+x, +y, +z} = p
  kf(x, kf(y, kf(z, acc)))

def kdr(+d: V.Dir, +acc: List<&2, U64>) -> List<&2, U64>:
  V.Dr{+x, +y, +z} = d
  kf(x, kf(y, kf(z, acc)))

def kfl(xs: List<&2, F64>, +acc: List<&2, U64>) -> List<&2, U64>:
  match xs:
    case []: 15u64 <> acc
    case +x <> t: kf(x, kfl(t, acc))

def kpl(xs: List<&2, V.Point>, +acc: List<&2, U64>) -> List<&2, U64>:
  match xs:
    case []: 15u64 <> acc
    case +p <> t: kpt(p, kpl(t, acc))

def kgv(+g: G.GVal, +ok: Bool, +acc: List<&2, U64>) -> KA:
  match g:
    case G.GV_bp{+v}:
      G.Bp{+p00, +p01, +p02, +p03, +p10, +p11, +p12, +p13, +p20, +p21, +p22, +p23, +p30, +p31, +p32, +p33} = v
      KA{ok, 6u64 <> kpl([p00, p01, p02, p03, p10, p11, p12, p13, p20, p21, p22, p23, p30, p31, p32, p33], acc)}
    case G.GV_nb{+v}:
      G.Nb{+ks, +ps, +ws} = v
      KA{ok, 14u64 <> kfl(ks, kpl(ps, kfl(ws, acc)))}
    case G.GV_ln{+v}:
      G.Ln{+p, +d} = v
      KA{ok, 1u64 <> kpt(p, kdr(d, acc))}
    case G.GV_pl{+v}:
      G.Pl{+o, +u, +w} = v
      KA{ok, 2u64 <> kpt(o, kdr(u, kdr(w, acc)))}
    case G.GV_cc{+v}:
      G.Cc{+c, +u, +w, +r} = v
      KA{ok, 3u64 <> kpt(c, kdr(u, kdr(w, kf(r, acc))))}
    case G.GV_bz{+v}:
      G.Bz{+p0, +p1, +p2, +p3} = v
      KA{ok, 4u64 <> kpt(p0, kpt(p1, kpt(p2, kpt(p3, acc))))}
    case G.GV_rq{+v}:
      G.Rq{+p0, +p1, +p2, +w0, +w1, +w2} = v
      KA{ok, 5u64 <> kpt(p0, kpt(p1, kpt(p2, kf(w0, kf(w1, kf(w2, acc))))))}
    case G.GV_sp{+v}:
      G.Sp{+c, +r} = v
      KA{ok, 7u64 <> kpt(c, kf(r, acc))}
    case G.GV_cy{+v}:
      G.Cy{+o, +d, +r} = v
      KA{ok, 8u64 <> kpt(o, kdr(d, kf(r, acc)))}
    case G.GV_co{+v}:
      G.Co{+o, +d, +k} = v
      KA{ok, 9u64 <> kpt(o, kdr(d, kf(k, acc)))}
    case G.GV_to{+v}:
      G.To{+o, +d, +rr, +r} = v
      KA{ok, 10u64 <> kpt(o, kdr(d, kf(rr, kf(r, acc))))}
    case G.GV_hx{+v}:
      G.Hx{+o, +u, +w, +a, +c, +r0, +z0, +dr, +dz} = v
      KA{ok, 16u64 <> kpt(o, kdr(u, kdr(w, kdr(a, kf(c, kf(r0, kf(z0, kf(dr, kf(dz, acc)))))))))}
    case G.GV_sh{+v}:
      G.Sh{+o, +u, +w, +a, +r0, +kr, +z0, +kz} = v
      KA{ok, 17u64 <> kpt(o, kdr(u, kdr(w, kdr(a, kf(r0, kf(kr, kf(z0, kf(kz, acc))))))))}
    case _: KA{False{}, acc}

def kbool(+b: Bool, +acc: List<&2, U64>) -> List<&2, U64>:
  Bool.pick(U64, b, 1u64, 0u64) <> acc

def kek(k: Ty.EdgeKind, +fwd: Bool, +a: KA) -> KA:
  match k:
    case Ty.EK_curve{+c, +d}:
      G.Dom{+lo, +hi} = d
      KA{+ok, +acc} = a
      kgv(c, ok, 11u64 <> kbool(fwd, kf(lo, kf(hi, acc))))
    case Ty.EK_degenerate{}:
      KA{+ok, +acc} = a
      KA{ok, 12u64 <> kbool(fwd, acc)}

def ked(e: Ty.Edge, +fwd: Bool, +a: KA) -> KA:
  Ty.Ed{g, v0, v1, k} = e
  kek(k, fwd, a)

def kce(ce: Ty.Coedge, +x: Ty.Ix, +a: KA) -> KA:
  Ty.Ce{g, eh, +fwd, tr} = ce
  ked(Ty.tres_ed(Ty.ix_ed(x, eh)), fwd, a)

def kces(hs: List<&2, Ty.HCoedge>, +x: Ty.Ix, +a: KA) -> KA:
  match hs:
    case []: a
    case h <> t: kces(t, x, kce(Ty.tres_ce(Ty.ix_ce(x, h)), x, a))

def ksep(+a: KA) -> KA:
  KA{+ok, +acc} = a
  KA{ok, 13u64 <> acc}

def klp(l: Ty.Loop, +x: Ty.Ix, +a: KA) -> KA:
  Ty.Lp{g, cs, k} = l
  ksep(kces(cs, x, a))

def klps(hs: List<&2, Ty.HLoop>, +x: Ty.Ix, +a: KA) -> KA:
  match hs:
    case []: a
    case h <> t: klps(t, x, klp(Ty.tres_lp(Ty.ix_lp(x, h)), x, a))

def fkey(f: Ty.Face, +x: Ty.Ix) -> KA:
  Ty.Fa{g, +s, ls, +same, +slv, sla} = f
  klps(ls, x, kgv(s, True{}, kbool(same, kf(slv, []))))

def fk_job(+x: Ty.Ix, j: FJ) -> KA:
  FJ{+h, +sh} = j
  fkey(Ty.tres_fa(Ty.ix_fa(x, h)), x)

def fk_x(x: Ty.Ix, j: FJ) -> KA:
  fk_job(x, j)

def fkeys(+b: Ty.Brep) -> List<&2, KA>:
  B.pmap_g(~FJ, ~Ty.Ix, ~KA, ~fk_x, 1, Ty.ix_of(b), fj_shs(Ty.brep_shs(b), 0n))

def klt_zz(a: List<&2, U64>, zz: B.Sgn, b: List<&2, U64>) -> Bool:
  match a:
    case []:
      match zz:
        case B.Sn{}: True{}
        case B.Sp{}: False{}
        case B.Su{}: False{}
        case B.Sz{}:
          match b:
            case []: False{}
            case +y <> yt: True{}
    case +x <> xt:
      match zz:
        case B.Sn{}: True{}
        case B.Sp{}: False{}
        case B.Su{}: False{}
        case B.Sz{}:
          match b:
            case []: False{}
            case +y <> yt: klt_zz(xt, B.sgn_pick(U64.is_lt(x, y), U64.is_lt(y, x)), yt)

def klt(a: List<&2, U64>, b: List<&2, U64>) -> Bool:
  klt_zz(a, B.Sz{}, b)

def keq_zz(a: List<&2, U64>, zz: Bool, b: List<&2, U64>) -> Bool:
  match a:
    case []:
      match zz:
        case False{}: False{}
        case True{}:
          match b:
            case []: True{}
            case +y <> yt: False{}
    case +x <> xt:
      match zz:
        case False{}: False{}
        case True{}:
          match b:
            case []: False{}
            case +y <> yt: keq_zz(xt, U64.is_eq(x, y), yt)

def keq(a: List<&2, U64>, b: List<&2, U64>) -> Bool:
  keq_zz(a, True{}, b)

def khash(xs: List<&2, U64>, +h: U64) -> U64:
  match xs:
    case []: h
    case +x <> t: khash(t, U64.mul(U64.add(U64.mul(h, 11400714819323198485u64), x), 13787848793156543929u64))

def kf_h(+e: KF) -> U64:
  KF{+h, k, f} = e
  h

def kf_k(+e: KF) -> List<&2, U64>:
  KF{h, +k, f} = e
  k

def kf_f(+e: KF) -> Fd:
  KF{h, k, +f} = e
  f

def kf_cmp_go(tie: Bool, +a: KF, +b: KF) -> B.Sgn:
  match tie:
    case True{}: B.sgn_pick(klt(kf_k(a), kf_k(b)), klt(kf_k(b), kf_k(a)))
    case False{}: B.sgn_pick(U64.is_lt(kf_h(a), kf_h(b)), U64.is_lt(kf_h(b), kf_h(a)))

def kf_cmp_p(+a: KF, +b: KF) -> B.Sgn:
  kf_cmp_go(U64.is_eq(kf_h(a), kf_h(b)), a, b)

def kf_cmp(a: KF, b: KF) -> B.Sgn:
  kf_cmp_p(a, b)

def kf_so(s: B.So<&2, KF>) -> List<&2, KF>:
  B.So{ok, xs} = s
  xs

def kf_pad() -> KF:
  KF{18446744073709551615u64, [18446744073709551615u64], fd_dflt()}

def kf_one(+a: KA, +f: Fd, +rest: List<&2, KF>) -> List<&2, KF>:
  KA{+ok, +xs} = a
  Bool.pick(List<&2, KF>, ok, KF{khash(xs, 0u64), xs, f} <> rest, rest)

def kf_zip(ks: List<&2, KA>, fs: List<&2, Fd>) -> List<&2, KF>:
  match ks:
    case []: []
    case +k <> kt:
      match fs:
        case []: []
        case +f <> ft: kf_one(k, f, kf_zip(kt, ft))

def kfs_of(+b: Ty.Brep, +fs: List<&2, Fd>) -> List<&2, KF>:
  kf_zip(fkeys(b), fs)

def kmin(t: B.Tr<&2, KF>) -> KF:
  match t:
    case B.TL{+v}: v
    case B.TN{+l, r}: kmin(l)

def kbefore_go(tie: Bool, +h: U64, +k: List<&2, U64>, +e: KF) -> Bool:
  match tie:
    case True{}: klt(k, kf_k(e))
    case False{}: U64.is_lt(h, kf_h(e))

def kbefore(+h: U64, +k: List<&2, U64>, +e: KF) -> Bool:
  kbefore_go(U64.is_eq(h, kf_h(e)), h, k, e)

def kz(t: B.Tr<&2, KF>, +h: U64, +k: List<&2, U64>) -> Bool:
  match t:
    case B.TL{v}: False{}
    case B.TN{l, +r}: kbefore(h, k, kmin(r))

def kfind(t: B.Tr<&2, KF>, +h: U64, +k: List<&2, U64>, z: Bool) -> KF:
  match t z:
    case B.TL{+v} _: v
    case B.TN{+l, r} True{}: kfind(l, h, k, kz(l, h, k))
    case B.TN{l, +r} False{}: kfind(r, h, k, kz(r, h, k))

def klook_h(+t: B.Tr<&2, KF>, +h: U64, +k: List<&2, U64>) -> KF:
  kfind(t, h, k, kz(t, h, k))

def klook(+t: B.Tr<&2, KF>, +k: List<&2, U64>) -> KF:
  klook_h(t, khash(k, 0u64), k)

def pool_kf(+xs: List<&2, KF>) -> B.Tb<&2, KF>:
  B.tb_of(KF, kf_so(B.msort(~KF, ~kf_cmp, kf_pad() <> xs)), kf_pad())

def fd_at(+f: Fd, +sh: Nat, +fi: Nat) -> Fd:
  Fd{+fc, +g, +bx, +ok, s0, i0} = f
  Fd{fc, g, bx, ok, sh, fi}

def ka_ok(+a: KA) -> Bool:
  KA{+ok, ks} = a
  ok

def ka_ks(+a: KA) -> List<&2, U64>:
  KA{ok, +ks} = a
  ks

def ka_is(+a: KA, +sk: List<&2, U64>) -> Bool:
  KA{+ok, +ks} = a
  Bool.and(ok, keq(ks, sk))

def tr_bnd(t: B.Tr<&2, KF>, +sk: List<&2, U64>, +acc: List<&2, I.I>) -> List<&2, I.I>:
  match t:
    case B.TL{+v}:
      +f = kf_f(v)
      +hit = ka_is(kgv(fd_g(f), True{}, []), sk)
      Bool.pick(List<&2, I.I>, hit, Bool.pick(List<&2, I.I>, Nat.is_eq(List.length(&2, I.I, acc), 0n), fd_bx(f), X.vhull(acc, fd_bx(f))), acc)
    case B.TN{+l, +r}: tr_bnd(r, sk, tr_bnd(l, sk, acc))

def is_to(+g: G.GVal) -> Bool:
  match g:
    case G.GV_to{w}: True{}
    case _: False{}

def fd_imo(m: Maybe<&2, M.Im>) -> M.Im:
  match m:
    case Some{+im}: im
    case None{}: M.M_no{}

def fast_to(ax: Bool, +o: List<&2, I.I>, +a: List<&2, I.I>, +k: Nat, +bigr: I.I, +r: I.I, +eb: List<&2, I.I>, +fc: Mm.Fc, +g: G.GVal) -> List<&2, I.I>:
  match ax:
    case False{}: ball(o, I.iadd(bigr, r))
    case True{}: to_box_u(Mm.uv_tor_of(g, Mm.fc_es(fc), 0.0f64), o, a, k, bigr, r, eb, fc, False{})

def fast_box(s: M.Im, +bx: List<&2, I.I>, +fc: Mm.Fc, +g: G.GVal) -> List<&2, I.I>:
  match s:
    case M.M_to{+o, +a, +bigr, +r}:
      +k = axis_k(a)
      fast_to(Bool.and(Nat.is_lt(k, 3n), Bool.not(Nat.is_eq(List.length(&2, I.I, bx), 0n))), o, a, k, bigr, r, bx, fc, g)
    case _: fbox(s, bx, fc, g)

def fd_bnd(use: Bool, +f: Ty.Face, +x: Ty.Ix, +h: Ty.HFace, +sh: Nat, +bx: List<&2, I.I>) -> Fd:
  match use:
    case False{}: fd_x(x, h, sh)
    case True{}:
      Ty.Fa{g2, +s, ls, +same, +slv, sla} = f
      Ty.HF{+fi, +g} = h
      +ea = lps_go(ls, x, Ea{[], True{}})
      +es = ea_es(ea)
      +im = fd_imo(S.gv_im(s))
      +fc = {Mm.Fc{im, same, es, Mm.uv_of(F64.is_lt(0.0f64, slv), s, es, slv)} : Mm.Fc}
      Fd{fc, [s], X.vmeet(bx, fast_box(im, eb_go(es, []), fc, s)), ea_ok(ea), sh, fi}

def fd_xt(+x: Ty.Ix, +h: Ty.HFace, +sh: Nat, +t: B.Tr<&2, KF>) -> Fd:
  +f = Ty.tres_fa(Ty.ix_fa(x, h))
  +s = Ty.fa_surf(f)
  +ka = kgv(s, True{}, [])
  +bx = tr_bnd(t, ka_ks(ka), [])
  fd_bnd(Bool.and(Bool.and(ka_ok(ka), is_to(s)), Nat.is_eq(List.length(&2, I.I, bx), 3n)), f, x, h, sh, bx)

def fd_pick(hit: Bool, +e: KF, +x: Ty.Ix, +h: Ty.HFace, +sh: Nat, +fi: Nat, +t: B.Tr<&2, KF>) -> Fd:
  match hit:
    case True{}: fd_at(kf_f(e), sh, fi)
    case False{}: fd_xt(x, h, sh, t)

def fd_re(+k: KA, +t: B.Tr<&2, KF>, +x: Ty.Ix, +h: Ty.HFace, +sh: Nat) -> Fd:
  KA{+ok, +ks} = k
  Ty.HF{+fi, +g} = h
  +e = klook(t, ks)
  fd_pick(Bool.and(ok, keq(kf_k(e), ks)), e, x, h, sh, fi, t)

def re_job(c: RC, j: FJ) -> Fd:
  RC{+x, +t} = c
  FJ{+h, +sh} = j
  fd_re(fkey(Ty.tres_fa(Ty.ix_fa(x, h)), x), t, x, h, sh)

def tb_tr(+p: B.Tb<&2, KF>) -> B.Tr<&2, KF>:
  B.Tb{+n, +t} = p
  t

def kin(+k: KA, +t: B.Tr<&2, KF>) -> Bool:
  KA{+ok, +ks} = k
  +e = klook(t, ks)
  Bool.and(ok, keq(kf_k(e), ks))

def ktag(+k: KA, +ta: B.Tr<&2, KF>, +tb: B.Tr<&2, KF>) -> U64:
  U64.or(Bool.pick(U64, kin(k, ta), 1u64, 0u64), Bool.pick(U64, kin(k, tb), 2u64, 0u64))

def ktags(ks: List<&2, KA>, +ta: B.Tr<&2, KF>, +tb: B.Tr<&2, KF>) -> List<&2, U64>:
  match ks:
    case []: []
    case +k <> t: ktag(k, ta, tb) <> ktags(t, ta, tb)

def rk_ces(hs: List<&2, Ty.HCoedge>, +x: Ty.Ix) -> List<&2, KA>:
  match hs:
    case []: []
    case h <> t: kce(Ty.tres_ce(Ty.ix_ce(x, h)), x, KA{True{}, []}) <> rk_ces(t, x)

def ka_all(xs: List<&2, KA>, +ok: Bool) -> Bool:
  match xs:
    case []: ok
    case +h <> t:
      KA{+o, ks} = h
      ka_all(t, Bool.and(ok, o))

def ka_flat(xs: List<&2, KA>) -> List<&2, U64>:
  match xs:
    case []: []
    case +h <> t:
      KA{o, +ks} = h
      List.append(&2, U64, ks, ka_flat(t))

def ka_take(n: Nat, +xs: List<&2, KA>) -> List<&2, KA>:
  match n:
    case 0n: []
    case 1n+m:
      match xs:
        case []: []
        case +h <> +t: h <> ka_take(m, t)

def ka_drop(n: Nat, +xs: List<&2, KA>) -> List<&2, KA>:
  match n:
    case 0n: xs
    case 1n+m:
      match xs:
        case []: []
        case +h <> +t: ka_drop(m, t)

def ka_min_el(xs: List<&2, KA>, +best: List<&2, U64>) -> List<&2, U64>:
  match xs:
    case []: best
    case +h <> t:
      +ks = ka_ks(h)
      ka_min_el(t, Bool.pick(List<&2, U64>, klt(ks, best), ks, best))

def rk_min_pick(has: Bool, +c: List<&2, U64>, +best: List<&2, U64>) -> List<&2, U64>:
  match has:
    case False{}: c
    case True{}: Bool.pick(List<&2, U64>, klt(c, best), c, best)

def rk_min_try(hit: Bool, +xs: List<&2, KA>, +i: Nat, +best: List<&2, U64>, +has: Bool) -> List<&2, U64>:
  match hit:
    case False{}: best
    case True{}:
      +c = ka_flat(List.append(&2, KA, ka_drop(i, xs), ka_take(i, xs)))
      rk_min_pick(has, c, best)

def rk_min_go(cur: List<&2, KA>, +xs: List<&2, KA>, +m0: List<&2, U64>, +i: Nat, +best: List<&2, U64>, +has: Bool) -> List<&2, U64>:
  match cur:
    case []: best
    case +h <> t:
      +hit = keq(ka_ks(h), m0)
      rk_min_go(t, xs, m0, Nat.add(i, 1n), rk_min_try(hit, xs, i, best, has), Bool.or(has, hit))

def rk_min(n: Nat, +xs: List<&2, KA>, +i: Nat, +best: List<&2, U64>) -> List<&2, U64>:
  match xs:
    case []: best
    case +h <> t: rk_min_go(xs, xs, ka_min_el(t, ka_ks(h)), 0n, best, False{})

def rk_lp(l: Ty.Loop, +x: Ty.Ix) -> KA:
  Ty.Lp{g, cs, k} = l
  +xs = rk_ces(cs, x)
  KA{ka_all(xs, True{}), 13u64 <> rk_min(0n, xs, 0n, [])}

def rk_lps(hs: List<&2, Ty.HLoop>, +x: Ty.Ix) -> List<&2, KA>:
  match hs:
    case []: []
    case h <> t: rk_lp(Ty.tres_lp(Ty.ix_lp(x, h)), x) <> rk_lps(t, x)

def kas_kf(xs: List<&2, KA>) -> List<&2, KF>:
  match xs:
    case []: []
    case +h <> t: kf_one(h, fd_dflt(), kas_kf(t))

def kf_flat(xs: List<&2, KF>) -> List<&2, U64>:
  match xs:
    case []: []
    case +h <> t: List.append(&2, U64, kf_k(h), kf_flat(t))

def kas_kf_all(xs: List<&2, KA>) -> List<&2, KF>:
  match xs:
    case []: []
    case +h <> t:
      KA{o, +ks} = h
      KF{khash(ks, 0u64), ks, fd_dflt()} <> kas_kf_all(t)

def rk_fin(+lk: List<&2, KA>, +sk: KA) -> KA:
  KA{+sok, +sks} = sk
  KA{Bool.and(sok, ka_all(lk, True{})), List.append(&2, U64, kf_flat(kf_so(B.msort(~KF, ~kf_cmp, kas_kf_all(lk)))), sks)}

def rkey(f: Ty.Face, +x: Ty.Ix) -> KA:
  Ty.Fa{g, +s, ls, +same, +slv, sla} = f
  rk_fin(rk_lps(ls, x), kgv(s, True{}, kbool(same, kf(slv, []))))

def rk_job(+x: Ty.Ix, j: FJ) -> KA:
  FJ{+h, +sh} = j
  rkey(Ty.tres_fa(Ty.ix_fa(x, h)), x)

def rk_x(x: Ty.Ix, j: FJ) -> KA:
  rk_job(x, j)

def rkeys(+b: Ty.Brep) -> List<&2, KA>:
  B.pmap_g(~FJ, ~Ty.Ix, ~KA, ~rk_x, 1, Ty.ix_of(b), fj_shs(Ty.brep_shs(b), 0n))

def rv_mk(+v: Bool, +k: KA) -> KA:
  KA{+ok, +ks} = k
  KA{Bool.and(v, ok), ks}

def rv_go(+f: Ty.Face, +x: Ty.Ix, +t: B.Tr<&2, KF>) -> KA:
  rv_mk(kin(fkey(f, x), t), rkey(f, x))

def rv_job(c: RC, j: FJ) -> KA:
  RC{+x, +t} = c
  FJ{+h, +sh} = j
  rv_go(Ty.tres_fa(Ty.ix_fa(x, h)), x, t)

def vpool(+b: Ty.Brep, +p: B.Tb<&2, KF>) -> B.Tb<&2, KF>:
  pool_kf(kas_kf(B.pmap_g(~FJ, ~RC, ~KA, ~rv_job, 1, RC{Ty.ix_of(b), tb_tr(p)}, fj_shs(Ty.brep_shs(b), 0n))))

def rtags_of(+b: Ty.Brep, +pa: B.Tb<&2, KF>, +pb: B.Tb<&2, KF>) -> List<&2, U64>:
  ktags(rkeys(b), tb_tr(pa), tb_tr(pb))

def ekeys(es: List<&2, Ty.Edge>) -> List<&2, KA>:
  match es:
    case []: []
    case e <> t: ked(e, True{}, KA{True{}, []}) <> ekeys(t)

def kin_all(ks: List<&2, KA>, +t: B.Tr<&2, KF>, +ok: Bool) -> Bool:
  match ks:
    case []: ok
    case +k <> r: kin_all(r, t, Bool.and(ok, kin(k, t)))

def epool_go(all: Bool, +b: Ty.Brep) -> B.Tb<&2, KF>:
  match all:
    case False{}: pool_kf([])
    case True{}: pool_kf(kas_kf(ekeys(Ty.brep_es(b))))

def epool(+b: Ty.Brep, +p: B.Tb<&2, KF>) -> B.Tb<&2, KF>:
  +ks = fkeys(b)
  epool_go(Bool.and(Bool.not(Nat.is_eq(List.length(&2, KA, ks), 0n)), kin_all(ks, tb_tr(p), True{})), b)

def etags_of(+b: Ty.Brep, +pa: B.Tb<&2, KF>, +pb: B.Tb<&2, KF>) -> List<&2, U64>:
  ktags(ekeys(Ty.brep_es(b)), tb_tr(pa), tb_tr(pb))

def fds_re(+b: Ty.Brep, +pool: B.Tb<&2, KF>) -> List<&2, Fd>:
  B.pmap_g(~FJ, ~RC, ~Fd, ~re_job, 1, RC{Ty.ix_of(b), tb_tr(pool)}, fj_shs(Ty.brep_shs(b), 0n))

def rkfs_of(+b: Ty.Brep, +fs: List<&2, Fd>) -> List<&2, KF>:
  kf_zip(rkeys(b), fs)

def uv_no(u: Mm.Uv) -> Bool:
  match u:
    case Mm.Uv_no{}: True{}
    case _: False{}

def fd_rot_go(rok: Bool, +es: List<&2, Mm.Er>, +ok: Bool, +a: Fd, +x: Ty.Ix, +h: Ty.HFace, +sh: Nat, +fi: Nat) -> Fd:
  match rok:
    case True{}:
      Fd{+fc, +g, +bx, aok, s0, i0} = a
      Mm.Fc{+im, +same, esa, +uv} = fc
      Fd{Mm.Fc{im, same, es, uv}, g, bx, ok, sh, fi}
    case False{}: fd_x(x, h, sh)

def fd_rot(+a: Fd, +ea: Ea, +x: Ty.Ix, +h: Ty.HFace, +sh: Nat, +fi: Nat) -> Fd:
  Fd{+fc, g, bx, +aok, s0, i0} = a
  Mm.Fc{im, same, +esa, +uv} = fc
  +es = ea_es(ea)
  +rok = Bool.and(aok, Bool.and(uv_no(uv), bx_same(eb_go(es, []), eb_go(esa, []))))
  fd_rot_go(rok, es, ea_ok(ea), a, x, h, sh, fi)

def fd_rhit(hit: Bool, +e: KF, +x: Ty.Ix, +h: Ty.HFace, +sh: Nat, +fi: Nat, +t: B.Tr<&2, KF>) -> Fd:
  match hit:
    case True{}: fd_rot(kf_f(e), lps_go(Ty.fa_loops(Ty.tres_fa(Ty.ix_fa(x, h))), x, Ea{[], True{}}), x, h, sh, fi)
    case False{}: fd_xt(x, h, sh, t)

def fd_rk(+rk: KA, +rt: B.Tr<&2, KF>, +x: Ty.Ix, +h: Ty.HFace, +sh: Nat, +fi: Nat, +t: B.Tr<&2, KF>) -> Fd:
  KA{+ok, +ks} = rk
  +e = klook(rt, ks)
  fd_rhit(Bool.and(ok, keq(kf_k(e), ks)), e, x, h, sh, fi, t)

def fd_rr(+rt: B.Tr<&2, KF>, +x: Ty.Ix, +h: Ty.HFace, +sh: Nat, +fi: Nat, +t: B.Tr<&2, KF>) -> Fd:
  fd_rk(rkey(Ty.tres_fa(Ty.ix_fa(x, h)), x), rt, x, h, sh, fi, t)

def fd_pick2(hit: Bool, +e: KF, +rt: B.Tr<&2, KF>, +x: Ty.Ix, +h: Ty.HFace, +sh: Nat, +fi: Nat, +t: B.Tr<&2, KF>) -> Fd:
  match hit:
    case True{}: fd_at(kf_f(e), sh, fi)
    case False{}: fd_rr(rt, x, h, sh, fi, t)

def fd_re2(+k: KA, +t: B.Tr<&2, KF>, +rt: B.Tr<&2, KF>, +x: Ty.Ix, +h: Ty.HFace, +sh: Nat) -> Fd:
  KA{+ok, +ks} = k
  Ty.HF{+fi, +g} = h
  +e = klook(t, ks)
  fd_pick2(Bool.and(ok, keq(kf_k(e), ks)), e, rt, x, h, sh, fi, t)

def re_job2(c: RC2, j: FJ) -> Fd:
  RC2{+x, +t, +rt} = c
  FJ{+h, +sh} = j
  fd_re2(fkey(Ty.tres_fa(Ty.ix_fa(x, h)), x), t, rt, x, h, sh)

def fds_rr(+b: Ty.Brep, +pool: B.Tb<&2, KF>, +rpool: B.Tb<&2, KF>) -> List<&2, Fd>:
  B.pmap_g(~FJ, ~RC2, ~Fd, ~re_job2, 1, RC2{Ty.ix_of(b), tb_tr(pool), tb_tr(rpool)}, fj_shs(Ty.brep_shs(b), 0n))

def pt_eq3(+a: V.Point, +b: V.Point) -> Bool:
  Bool.and(F64.is_eq(V.pt_x(a), V.pt_x(b)), Bool.and(F64.is_eq(V.pt_y(a), V.pt_y(b)), F64.is_eq(V.pt_z(a), V.pt_z(b))))

def pts_eq_zz(xs: List<&2, V.Point>, zz: Bool, ys: List<&2, V.Point>) -> Bool:
  match xs:
    case []: zz
    case +x <> xt:
      match zz:
        case False{}: False{}
        case True{}:
          match ys:
            case []: False{}
            case +y <> yt: pts_eq_zz(xt, pt_eq3(x, y), yt)

def pts_eq(xs: List<&2, V.Point>, ys: List<&2, V.Point>) -> Bool:
  pts_eq_zz(xs, True{}, ys)

def bp_pts(+g: G.GVal) -> List<&2, V.Point>:
  match g:
    case G.GV_bp{w}:
      G.Bp{+p00, +p01, +p02, +p03, +p10, +p11, +p12, +p13, +p20, +p21, +p22, +p23, +p30, +p31, +p32, +p33} = w
      [p00, p01, p02, p03, p10, p11, p12, p13, p20, p21, p22, p23, p30, p31, p32, p33]
    case _: []

def bp_in_zz(fs: List<&2, Ty.Face>, zz: Bool, +ps: List<&2, V.Point>) -> Bool:
  match fs:
    case []: zz
    case +f <> t:
      match zz:
        case True{}: True{}
        case False{}: bp_in_zz(t, pts_eq(ps, bp_pts(Ty.fa_surf(f))), ps)

def bp_in(fs: List<&2, Ty.Face>, +ps: List<&2, V.Point>) -> Bool:
  bp_in_zz(fs, False{}, ps)

def curved_bp(+g: G.GVal) -> Bool:
  Bool.and(is_bpg(g), Bool.not(Maybe.is_some(&2, M.Im, S.gv_im(g))))

def ltag_go(cur: Bool, +g: G.GVal, +fa: List<&2, Ty.Face>, +fb: List<&2, Ty.Face>) -> U64:
  match cur:
    case False{}: 0u64
    case True{}:
      +ia = bp_in(fa, bp_pts(g))
      +ib = bp_in(fb, bp_pts(g))
      Bool.pick(U64, Bool.and(ia, Bool.not(ib)), 1u64, Bool.pick(U64, Bool.and(ib, Bool.not(ia)), 2u64, 0u64))

def ltags_go(js: List<&2, FJ>, +x: Ty.Ix, +fa: List<&2, Ty.Face>, +fb: List<&2, Ty.Face>) -> List<&2, U64>:
  match js:
    case []: []
    case j <> t:
      FJ{+h, sh} = j
      +g = Ty.fa_surf(Ty.tres_fa(Ty.ix_fa(x, h)))
      ltag_go(curved_bp(g), g, fa, fb) <> ltags_go(t, x, fa, fb)

def ltags(+b: Ty.Brep, +ba: Ty.Brep, +bb: Ty.Brep) -> List<&2, U64>:
  ltags_go(fj_shs(Ty.brep_shs(b), 0n), Ty.ix_of(b), Ty.brep_fas(ba), Ty.brep_fas(bb))

def tags_or(xs: List<&2, U64>, ys: List<&2, U64>) -> List<&2, U64>:
  match xs:
    case []: []
    case +x <> xt:
      match ys:
        case []: x <> xt
        case +y <> yt: U64.or(x, y) <> tags_or(xt, yt)


def kfind_fi_res(hit: Bool, +e: KF) -> Maybe<&2, Nat>:
  match hit:
    case True{}: Some{fd_fi(kf_f(e))}
    case False{}: None{}

def kfind_fi_go(ok: Bool, +ks: List<&2, U64>, +t: B.Tr<&2, KF>) -> Maybe<&2, Nat>:
  match ok:
    case False{}: None{}
    case True{}:
      +e = klook(t, ks)
      kfind_fi_res(keq(kf_k(e), ks), e)

def kfind_fi(+k: KA, +t: B.Tr<&2, KF>) -> Maybe<&2, Nat>:
  KA{+ok, +ks} = k
  kfind_fi_go(ok, ks, t)


def cv_bx_m(m: Maybe<&2, R.Cv>) -> Maybe<&2, List<&2, I.I>>:
  match m:
    case None{}: None{}
    case Some{+cv}: Some{R.cv_hbox(cv)}

def ed_bx_m(e: Ty.Edge, +x: Ty.Ix) -> Maybe<&2, List<&2, I.I>>:
  Ty.Ed{g, v0, v1, k} = e
  match k:
    case Ty.EK_curve{c, d}: cv_bx_m(S.gv_cv(c, d))
    case Ty.EK_degenerate{}:
      +p = Ty.vx_p(Ty.tres_vx(Ty.ix_vx(x, v0)))
      Some{[I.ipt(V.pt_x(p)), I.ipt(V.pt_y(p)), I.ipt(V.pt_z(p))]}

type ZCE is Data:
  ZCE{ ok: Bool, ks: List<&2, KA> }

def zce_keep(inside: Bool, +ok: Bool, +ks: List<&2, KA>, +ce: Ty.Coedge, +x: Ty.Ix) -> ZCE:
  match inside:
    case True{}: ZCE{ok, ks}
    case False{}: ZCE{ok, kce(ce, x, KA{True{}, []}) <> ks}

def zce_add_m(m: Maybe<&2, List<&2, I.I>>, +ce: Ty.Coedge, +x: Ty.Ix, +zb: List<&2, I.I>, +acc: ZCE) -> ZCE:
  match m:
    case None{}:
      ZCE{ok, +ks} = acc
      ZCE{False{}, ks}
    case Some{+eb}:
      ZCE{+ok, +ks} = acc
      zce_keep(X.vsub_of(eb, zb), ok, ks, ce, x)

def zce_one(+ce: Ty.Coedge, +x: Ty.Ix, +zb: List<&2, I.I>, +acc: ZCE) -> ZCE:
  Ty.Ce{g, eh, fwd, tr} = ce
  zce_add_m(ed_bx_m(Ty.tres_ed(Ty.ix_ed(x, eh)), x), ce, x, zb, acc)

def zces_go(hs: List<&2, Ty.HCoedge>, +x: Ty.Ix, +zb: List<&2, I.I>, +acc: ZCE) -> ZCE:
  match hs:
    case []: acc
    case h <> t: zces_go(t, x, zb, zce_one(Ty.tres_ce(Ty.ix_ce(x, h)), x, zb, acc))

def zlps_go(hs: List<&2, Ty.HLoop>, +x: Ty.Ix, +zb: List<&2, I.I>, +acc: ZCE) -> ZCE:
  match hs:
    case []: acc
    case h <> t:
      zlps_go(t, x, zb, zces_go(Ty.lp_ces(Ty.tres_lp(Ty.ix_lp(x, h))), x, zb, acc))

def zkey_build(ok: Bool, +ks: List<&2, KA>, +sks: List<&2, U64>) -> KA:
  match ok:
    case False{}: KA{False{}, []}
    case True{}: KA{True{}, List.append(&2, U64, kf_flat(kf_so(B.msort(~KF, ~kf_cmp, kas_kf_all(ks)))), sks)}

def zkey_chk(ok0: Bool, ks: List<&2, KA>, +sks: List<&2, U64>) -> KA:
  match ok0:
    case False{}: KA{False{}, []}
    case True{}:
      match ks:
        case []: KA{False{}, []}
        case +h <> +t: zkey_build(ka_all(h <> t, True{}), h <> t, sks)

def zkey_fin(+z: ZCE, +sk: KA) -> KA:
  ZCE{+zok, +ks} = z
  KA{+sok, +sks} = sk
  zkey_chk(Bool.and(sok, zok), ks, sks)

def zkey(f: Ty.Face, +x: Ty.Ix, +zb: List<&2, I.I>) -> KA:
  Ty.Fa{g, +s, ls, +same, +slv, sla} = f
  zkey_fin(zlps_go(ls, x, zb, ZCE{True{}, []}), kgv(s, True{}, kbool(same, kf(slv, []))))

def zpool_put(ok: Bool, +fa: Ty.Face, +fd: Fd, +x: Ty.Ix, +zb: List<&2, I.I>, +acc: List<&2, KF>) -> List<&2, KF>:
  match ok:
    case False{}: acc
    case True{}: kf_one(zkey(fa, x, zb), fd, acc)

def zpool_add(over: Bool, +fd: Fd, +x: Ty.Ix, +zb: List<&2, I.I>, +fk: B.Tr<&2, KF>, +acc: List<&2, KF>) -> List<&2, KF>:
  match over:
    case False{}: acc
    case True{}:
      +fa = Ty.ix_fa_raw(x, fd_fi(fd))
      zpool_put(kin(fkey(fa, x), fk), fa, fd, x, zb, acc)

def zpool_bx_over(ok: Bool, +bx: List<&2, I.I>, +zb: List<&2, I.I>) -> Bool:
  match ok:
    case False{}: False{}
    case True{}: Bool.not(X.vdisj(bx, zb))

def zpool_go(fs: List<&2, Fd>, +x: Ty.Ix, +zb: List<&2, I.I>, +fk: B.Tr<&2, KF>, +acc: List<&2, KF>) -> List<&2, KF>:
  match fs:
    case []: acc
    case +fd <> t:
      +bx = fd_bx(fd)
      +over = zpool_bx_over(Bool.and(fd_ok(fd), Nat.is_eq(List.length(&2, I.I, bx), 3n)), bx, zb)
      zpool_go(t, x, zb, fk, zpool_add(over, fd, x, zb, fk, acc))

def zpool_of(+b: Ty.Brep, +fds: List<&2, Fd>, +zb: List<&2, I.I>, +fk: B.Tb<&2, KF>) -> B.Tr<&2, KF>:
  tb_tr(pool_kf(zpool_go(fds, Ty.ix_of(b), zb, tb_tr(fk), [])))

def zhit_sub(hit: Bool, +e: KF, +bx: List<&2, I.I>) -> Bool:
  match hit:
    case False{}: False{}
    case True{}: X.vsub_of(bx, fd_bx(kf_f(e)))

def zmatch_go(ok: Bool, +ks: List<&2, U64>, +bx: List<&2, I.I>, +t: B.Tr<&2, KF>) -> Bool:
  match ok:
    case False{}: False{}
    case True{}:
      +e = klook(t, ks)
      zhit_sub(keq(kf_k(e), ks), e, bx)

def zmatch(+k: KA, +bx: List<&2, I.I>, +t: B.Tr<&2, KF>) -> Bool:
  KA{+ok, +ks} = k
  zmatch_go(ok, ks, bx, t)

def ztag_ok(ok: Bool, +fd: Fd, +bx: List<&2, I.I>, +xc: Ty.Ix, +zb: List<&2, I.I>, +za: B.Tr<&2, KF>, +zb_tr: B.Tr<&2, KF>) -> U64:
  match ok:
    case False{}: 0u64
    case True{}:
      +zk = zkey(Ty.ix_fa_raw(xc, fd_fi(fd)), xc, zb)
      U64.or(Bool.pick(U64, zmatch(zk, bx, za), 1u64, 0u64), Bool.pick(U64, zmatch(zk, bx, zb_tr), 2u64, 0u64))

def ztag_one(unch: Bool, +t0: U64, +fd: Fd, +xc: Ty.Ix, +zb: List<&2, I.I>, +za: B.Tr<&2, KF>, +zb_tr: B.Tr<&2, KF>) -> U64:
  match unch:
    case True{}: t0
    case False{}:
      +bx = fd_bx(fd)
      ztag_ok(Bool.and(fd_ok(fd), Nat.is_eq(List.length(&2, I.I, bx), 3n)), fd, bx, xc, zb, za, zb_tr)

def ztags_go(fds: List<&2, Fd>, tgs: List<&2, U64>, +xc: Ty.Ix, +zb: List<&2, I.I>, +za: B.Tr<&2, KF>, +zb_tr: B.Tr<&2, KF>) -> List<&2, U64>:
  match fds:
    case []: []
    case +fd <> ft:
      match tgs:
        case []: ztag_one(False{}, 0u64, fd, xc, zb, za, zb_tr) <> ztags_go(ft, [], xc, zb, za, zb_tr)
        case +t0 <> tt: ztag_one(Bool.not(U64.is_eq(t0, 0u64)), t0, fd, xc, zb, za, zb_tr) <> ztags_go(ft, tt, xc, zb, za, zb_tr)

def ztags_run(ok: Bool, +bc: Ty.Brep, +fdc: List<&2, Fd>, +ba: Ty.Brep, +fda: List<&2, Fd>, +fka: B.Tb<&2, KF>,
    +bb: Ty.Brep, +fdb: List<&2, Fd>, +fkb: B.Tb<&2, KF>, +tg: List<&2, U64>, +zb: List<&2, I.I>) -> List<&2, U64>:
  match ok:
    case False{}: tg
    case True{}:
      za zb_tr = zpool_of(ba, fda, zb, fka) zpool_of(bb, fdb, zb, fkb)
      ztags_go(fdc, tg, Ty.ix_of(bc), zb, za, zb_tr)

def ztags_of(+bc: Ty.Brep, +fdc: List<&2, Fd>, +ba: Ty.Brep, +fda: List<&2, Fd>, +fka: B.Tb<&2, KF>,
    +bb: Ty.Brep, +fdb: List<&2, Fd>, +fkb: B.Tb<&2, KF>, +tg: List<&2, U64>, +zb: List<&2, I.I>) -> List<&2, U64>:
  ztags_run(Nat.is_eq(List.length(&2, I.I, zb), 3n), bc, fdc, ba, fda, fka, bb, fdb, fkb, tg, zb)
