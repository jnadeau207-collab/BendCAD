import Base
import ../c00/types.bend as T
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c04/types.bend as Ty
import ../base/par.bend as B
import ../base/ex.bend as E
import ../c06/iv.bend as I
import ./ivx.bend as X
import ./rb.bend as R
import ./im.bend as M
import ./poly.bend as P
import ./eng.bend as N
import ./xs.bend as S
import ./ss.bend as SS
import ./isect.bend as Y
import ./mem.bend as Mm
import ./sol.bend as SO
import ./hx.bend as HX
import ../k1/sf.bend as KS
import ../c16/skcert.bend as SC
import ../c03/bpi.bend as BI








type CP is Data:
  CP{ lo: F64, hi: F64, p: G.BezP }

type BQ is Data:
  BQ{ a: G.BezP, b: G.BezP }

type Eg is Data:
  Eg{ g: List<&2, G.GVal>, d: G.Dom, a: Nat, b: Nat, pa: List<&2, I.I>, pb: List<&2, I.I>, c: R.Cv, bx: List<&2, I.I>, u: U64, so: Nat }








type Fg is Data:
  Fg{ fd: SO.Fd, es: List<&2, Nat>, vs: List<&2, Nat>, so: Nat, dv: F64 }








type It is Data:
  It{ k: U64, i: Nat, bx: List<&2, I.I> }








type Pr is Data:
  Pr{ k: U64, a: Nat, b: Nat }








type Cx is Data:
  Cx{ te: B.Tb<&2, Eg>, tf: B.Tb<&2, Fg>, tef: B.Tb<&2, List<&2, Nat>>, tol: F64, ns: Nat,
    sfs: B.Tb<&2, List<&2, SO.Fd>>, sbx: B.Tb<&2, List<&2, I.I>> }








type Cr is Data:
  Cr{ sa: Bool, sb: Bool }








type Ef is Data:
  Ef{ e: Nat, f: Nat }








type Fs is Data:
  Fs{ xs: List<&2, SO.Fi> }








type CC is Data:
  CC{ ok: Bool, o: V.Point, n: V.Dir, r: F64 }








type NI is Data:
  NI{ d: Nat, lo: F64, hi: F64 }








type SP is Data:
  SP{ ok: Bool, o: V.Point, n: V.Dir }








type SD is Data:
  SD{ neg: Bool, pos: Bool }

def cv0() -> R.Cv:
  R.Cv{R.rb_mk([], [], [], []), 0.0f64, 1.0f64}

def hv_i(h: Ty.HVertex) -> Nat:
  Ty.HV{i, g} = h
  i

def he_i(h: Ty.HEdge) -> Nat:
  Ty.HE{i, g} = h
  i

def vp(+tv: B.Tb<&2, Ty.Vertex>, +i: Nat) -> List<&2, I.I>:
  M.p3(Ty.vx_p(B.tb_get(Ty.Vertex, tv, U32.from_nat(i))))

def eg_c(m: Maybe<&2, R.Cv>, +g: G.GVal, +d: G.Dom, +a: Nat, +b: Nat, +pa: List<&2, I.I>, +pb: List<&2, I.I>) -> Eg:
  match m:
    case None{}: Eg{[g], d, a, b, pa, pb, cv0(), [], 2u64, 0n}
    case Some{+c}: Eg{[g], d, a, b, pa, pb, c, R.cv_hbox(c), 0u64, 0n}

def gv_sh(g: G.GVal) -> Maybe<&2, G.SpiralHelix>:
  match g:
    case G.GV_sh{w}: Some{w}
    case _: None{}

def gv_pl(g: G.GVal) -> Maybe<&2, G.Plane3>:
  match g:
    case G.GV_pl{w}: Some{w}
    case _: None{}

type UvHx is Data:
  UH{ gw: List<&2, G.GVal>, z0: F64, z1: F64 }

def uv_hx(u: Mm.Uv) -> Maybe<&2, UvHx>:
  match u:
    case Mm.Uv_hx{gw, z0, z1}: Some{UH{gw, z0, z1}}
    case _: None{}

def eg_kc_m(m: Maybe<&2, G.SpiralHelix>, +g: G.GVal, +d: G.Dom, +a: Nat, +b: Nat, +pa: List<&2, I.I>, +pb: List<&2, I.I>) -> Eg:
  match m:
    case Some{+w}: Eg{[G.GV_sh{w}], d, a, b, pa, pb, cv0(), HX.sh_sub_bx(w, G.dom_lo(d), G.dom_hi(d)), 3u64, 0n}
    case None{}: eg_c(S.gv_cv(g, d), g, d, a, b, pa, pb)

def eg_kc(+g: G.GVal, +d: G.Dom, +a: Nat, +b: Nat, +pa: List<&2, I.I>, +pb: List<&2, I.I>) -> Eg:
  eg_kc_m(gv_sh(g), g, d, a, b, pa, pb)

def eg_k(k: Ty.EdgeKind, +a: Nat, +b: Nat, +tv: B.Tb<&2, Ty.Vertex>) -> Eg:
  match k:
    case Ty.EK_curve{+g, +d}: eg_kc(g, d, a, b, vp(tv, a), vp(tv, b))
    case Ty.EK_degenerate{}: Eg{[], G.Dom{0.0f64, 1.0f64}, a, b, [], [], cv0(), [], 1u64, 0n}

def eg_of(e: Ty.Edge, +tv: B.Tb<&2, Ty.Vertex>) -> Eg:
  Ty.Ed{g, v0, v1, k} = e
  eg_k(k, hv_i(v0), hv_i(v1), tv)

def eg_job(+tv: B.Tb<&2, Ty.Vertex>, e: Ty.Edge) -> Eg:
  eg_of(e, tv)

def eg_x(tv: B.Tb<&2, Ty.Vertex>, e: Ty.Edge) -> Eg:
  eg_job(tv, e)

def egs_go(+es: List<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>) -> List<&2, Eg>:
  B.pmap_g(~Ty.Edge, ~B.Tb<&2, Ty.Vertex>, ~Eg, ~eg_x, 4, tv, es)

def eg_u(e: Eg) -> U64:
  Eg{g, d, a, b, pa, pb, c, bx, u, so} = e
  u

def eg_bx(e: Eg) -> List<&2, I.I>:
  Eg{g, d, a, b, pa, pb, c, bx, u, so} = e
  bx

def ce_ev(ce: Ty.Coedge, +x: Ty.Ix, +acc: Fg) -> Fg:
  Ty.Ce{g, +eh, fwd, tr} = ce
  Fg{fd, es, vs, so, dv} = acc
  +e = Ty.tres_ed(Ty.ix_ed(x, eh))
  Fg{fd, he_i(eh) <> es, hv_i(Ty.ed_v0(e)) <> hv_i(Ty.ed_v1(e)) <> vs, so, dv}

def ces_ev(hs: List<&2, Ty.HCoedge>, +x: Ty.Ix, +acc: Fg) -> Fg:
  match hs:
    case []: acc
    case h <> t: ces_ev(t, x, ce_ev(Ty.tres_ce(Ty.ix_ce(x, h)), x, acc))

def lp_ev(l: Ty.Loop, +x: Ty.Ix, +acc: Fg) -> Fg:
  Ty.Lp{g, hs, k} = l
  ces_ev(hs, x, acc)

def lps_ev(hs: List<&2, Ty.HLoop>, +x: Ty.Ix, +acc: Fg) -> Fg:
  match hs:
    case []: acc
    case h <> t: lps_ev(t, x, lp_ev(Ty.tres_lp(Ty.ix_lp(x, h)), x, acc))

def fg_of(f: Ty.Face, +x: Ty.Ix, +fd: SO.Fd, +so: Nat) -> Fg:
  Ty.Fa{g, s, ls, same, slv, sla} = f
  lps_ev(ls, x, Fg{fd, [], [], so, slv})

def fhs_fg(hs: List<&2, Ty.HFace>, +x: Ty.Ix, +fds: List<&2, SO.Fd>, +so: Nat) -> List<&2, Fg>:
  match hs:
    case []: []
    case h <> t:
      match fds:
        case []: []
        case d <> r: fg_of(Ty.tres_fa(Ty.ix_fa(x, h)), x, d, so) <> fhs_fg(t, x, r, so)

def drop_fd(n: Nat, +xs: List<&2, SO.Fd>) -> List<&2, SO.Fd>:
  match n:
    case 0n: xs
    case 1n+m:
      match xs:
        case []: []
        case x <> t: drop_fd(m, t)

def nth_nat(xs: List<&2, Nat>, +i: Nat) -> Nat:
  match xs:
    case []: 0n
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: nth_nat(t, j)

def shs_fg(ss: List<&2, Ty.Shell>, +x: Ty.Ix, +fds: List<&2, SO.Fd>, +mp: List<&2, Nat>, +at: Nat) -> List<&2, Fg>:
  match ss:
    case []: []
    case s <> t:
      Ty.Sh{g, +hs, k} = s
      List.append(&2, Fg, fhs_fg(hs, x, fds, nth_nat(mp, at)),
        shs_fg(t, x, drop_fd(List.length(&2, Ty.HFace, hs), fds), mp, Nat.add(at, 1n)))

def fg_fd(f: Fg) -> SO.Fd:
  Fg{fd, es, vs, so, dv} = f
  fd

def fg_es(f: Fg) -> List<&2, Nat>:
  Fg{fd, es, vs, so, dv} = f
  es

def fg_vs(f: Fg) -> List<&2, Nat>:
  Fg{fd, es, vs, so, dv} = f
  vs

def eg_so(e: Eg) -> Nat:
  Eg{g, d, a, b, pa, pb, c, bx, u, so} = e
  so

def fg_so(f: Fg) -> Nat:
  Fg{fd, es, vs, so, dv} = f
  so

def fg_dv(f: Fg) -> F64:
  Fg{fd, es, vs, so, dv} = f
  dv

def it_lo(x: It) -> F64:
  It{k, i, bx} = x
  I.i_lo(X.vn(bx, 0n))

def it_hi(x: It) -> F64:
  It{k, i, bx} = x
  I.i_hi(X.vn(bx, 0n))

def it_cmp(a: It, b: It) -> B.Sgn:
  +la = it_lo(a)
  +lb = it_lo(b)
  B.sgn_pick(F64.is_lt(la, lb), F64.is_lt(lb, la))

def it_so(s: B.So<&2, It>) -> List<&2, It>:
  B.So{ok, xs} = s
  xs

def ed_its(es: List<&2, Eg>, +i: Nat) -> List<&2, It>:
  match es:
    case []: []
    case +e <> t:
      +rest = ed_its(t, Nat.add(i, 1n))
      Bool.pick(List<&2, It>, U64.is_eq(eg_u(e), 0u64), It{0u64, i, eg_bx(e)} <> rest, rest)

def fa_its(fs: List<&2, Fg>, +i: Nat) -> List<&2, It>:
  match fs:
    case []: []
    case +f <> t:
      +rest = fa_its(t, Nat.add(i, 1n))
      +d = fg_fd(f)
      Bool.pick(List<&2, It>, Bool.and(SO.fd_ok(d), Nat.is_eq(List.length(&2, I.I, SO.fd_bx(d)), 3n)), It{1u64, i, SO.fd_bx(d)} <> rest, rest)

def pr_of(+x: It, +y: It) -> List<&2, Pr>:
  It{+kx, +ix, bx} = x
  It{+ky, +iy, by} = y
  +k = U64.add(kx, ky)
  +a = Bool.pick(Nat, U64.is_lt(ky, kx), iy, ix)
  +b = Bool.pick(Nat, U64.is_lt(ky, kx), ix, iy)
  +a2 = Bool.pick(Nat, Bool.and(U64.is_eq(kx, ky), Nat.is_lt(iy, ix)), iy, a)
  +b2 = Bool.pick(Nat, Bool.and(U64.is_eq(kx, ky), Nat.is_lt(iy, ix)), ix, b)
  Bool.pick(List<&2, Pr>, X.vdisj(bx, by), [], [Pr{k, a2, b2}])

def stop_at(ys: List<&2, It>, +hi: F64) -> Bool:
  match ys:
    case []: True{}
    case y <> t: F64.is_lt(hi, it_lo(y))

def scan(ys: List<&2, It>, stop: Bool, +x: It, +hi: F64) -> List<&2, Pr>:
  match ys:
    case []: []
    case +y <> +t:
      match stop:
        case True{}: []
        case False{}: List.append(&2, Pr, pr_of(x, y), scan(t, stop_at(t, hi), x, hi))

def sweep(xs: List<&2, It>) -> List<&2, Pr>:
  match xs:
    case []: []
    case +x <> +t:
      +hi = it_hi(x)
      List.append(&2, Pr, scan(t, stop_at(t, hi), x, hi), sweep(t))

def wid(xs: List<&2, I.I>, +tol: F64) -> List<&2, I.I>:
  match xs:
    case []: []
    case x <> t: I.iwiden(x, tol) <> wid(t, tol)

def within(+p: List<&2, I.I>, +v: List<&2, I.I>, +tol: F64) -> Bool:
  X.vsub_of(p, wid(v, tol))

def near_any_zz(vs: List<&2, List<&2, I.I>>, zz: Bool, +p: List<&2, I.I>, +tol: F64) -> Bool:
  match vs:
    case []: zz
    case v <> t:
      match zz:
        case True{}: True{}
        case False{}: near_any_zz(t, within(p, v, tol), p, tol)

def near_any(vs: List<&2, List<&2, I.I>>, +p: List<&2, I.I>, +tol: F64) -> Bool:
  near_any_zz(vs, False{}, p, tol)

def has_zz(xs: List<&2, Nat>, zz: Bool, +i: Nat) -> Bool:
  match xs:
    case []: zz
    case x <> t:
      match zz:
        case True{}: True{}
        case False{}: has_zz(t, Nat.is_eq(x, i), i)

def has(xs: List<&2, Nat>, +i: Nat) -> Bool:
  has_zz(xs, False{}, i)

def sh_pt(+c: Bool, +p: List<&2, I.I>, +rest: List<&2, List<&2, I.I>>) -> List<&2, List<&2, I.I>>:
  Bool.pick(List<&2, List<&2, I.I>>, c, p <> rest, rest)

def fi1(+c: String, +a: Nat, +b: Nat) -> List<&2, SO.Fi>:
  [SO.Fi{c, a, b}]

def bx_pt(+q: List<&2, I.I>) -> V.Point:
  V.Pt{I.imid(X.vn(q, 0n)), I.imid(X.vn(q, 1n)), I.imid(X.vn(q, 2n))}

def ef_mode_go(+c0: U64, +c1: U64) -> U64:
  Bool.pick(U64, Bool.or(U64.is_eq(c0, 1u64), U64.is_eq(c1, 1u64)), 1u64,
    Bool.pick(U64, Bool.or(U64.is_eq(c0, 2u64), U64.is_eq(c1, 2u64)), 2u64, 0u64))

def ef_clamp(+t: F64, +lo: F64, +hi: F64) -> F64:
  F64.min(hi, F64.max(lo, t))

def ef_smp(+ofds: List<&2, SO.Fd>, +bb: List<&2, I.I>, +c: R.Cv, +t: F64, +lo: F64, +hi: F64) -> U64:
  SO.classify_in(ofds, bb, bx_pt(R.cv_box(c, I.ipt(F64.div(F64.sub(t, lo), F64.sub(hi, lo))))))

def ef_tan_one(+ofds: List<&2, SO.Fd>, +bb: List<&2, I.I>, +c: R.Cv, +m: F64, +d: F64, +lo: F64, +hi: F64,
    +st: U64) -> U64:
  Bool.pick(U64, U64.is_eq(st, 1u64), 1u64,
    ef_mode_go(ef_mode_go(ef_smp(ofds, bb, c, ef_clamp(F64.sub(m, d), lo, hi), lo, hi),
      ef_smp(ofds, bb, c, ef_clamp(F64.add(m, d), lo, hi), lo, hi)), st))

def ef_tan_go(ds: List<&2, F64>, +ofds: List<&2, SO.Fd>, +bb: List<&2, I.I>, +c: R.Cv, +m: F64, +lo: F64,
    +hi: F64, +st: U64) -> U64:
  match ds:
    case []: st
    case d <> t: ef_tan_go(t, ofds, bb, c, m, lo, hi, ef_tan_one(ofds, bb, c, m, d, lo, hi, st))

def ee_tan_code(+t: U64) -> String:
  Bool.pick(String, U64.is_eq(t, 1u64), "edge-crossing",
    Bool.pick(String, U64.is_eq(t, 2u64), "edge-crossing-uncertain", "contact-edge-edge"))

def ee_tan(+fda: List<&2, SO.Fd>, +bbA: List<&2, I.I>, +ca: R.Cv, +s: I.I, +loa: F64, +hia: F64,
    +fdb: List<&2, SO.Fd>, +bbB: List<&2, I.I>, +cb: R.Cv, +t: I.I, +lob: F64, +hib: F64) -> U64:
  +wa = F64.sub(hia, loa)
  +wb = F64.sub(hib, lob)
  +ok = Bool.and(Bool.and(F64.is_lt(loa, hia), F64.is_lt(lob, hib)),
    Bool.and(F64.is_lt(X.iwid(s), F64.div(wa, 1024.0f64)), F64.is_lt(X.iwid(t), F64.div(wb, 1024.0f64))))
  Bool.pick(U64, ok,
    ef_tan_go([F64.div(wb, 16.0f64), F64.div(wb, 64.0f64), F64.div(wb, 256.0f64), F64.div(wb, 1024.0f64)],
      fda, bbA, cb, I.imid(t), lob, hib,
      ef_tan_go([F64.div(wa, 16.0f64), F64.div(wa, 64.0f64), F64.div(wa, 256.0f64), F64.div(wa, 1024.0f64)],
        fdb, bbB, ca, I.imid(s), loa, hia, 0u64)),
    2u64)

def ee_un_go(near: Bool, +cross: Bool, +s: I.I, +t: I.I, +ca: R.Cv, +da: G.Dom, +cb: R.Cv, +db: G.Dom,
    +fda: List<&2, SO.Fd>, +bbA: List<&2, I.I>, +fdb: List<&2, SO.Fd>, +bbB: List<&2, I.I>, +a: Nat,
    +b: Nat) -> List<&2, SO.Fi>:
  match near:
    case True{}: []
    case False{}:
      match cross:
        case False{}: fi1("edge-crossing-uncertain", a, b)
        case True{}: fi1(ee_tan_code(ee_tan(fda, bbA, ca, s, S.dlo(da), S.dhi(da), fdb, bbB, cb, t,
          S.dlo(db), S.dhi(db))), a, b)

def ee_pt(+excl: Bool, +near_end: Bool, +cross: Bool, +a: Nat, +b: Nat) -> List<&2, SO.Fi>:
  Bool.pick(List<&2, SO.Fi>, excl, [],
    Bool.pick(List<&2, SO.Fi>, Bool.and(cross, near_end), fi1("contact-edge-edge", a, b),
      fi1("edge-crossing", a, b)))

def ee_hit(h: S.Hit, +sv: List<&2, List<&2, I.I>>, +sx: List<&2, List<&2, I.I>>, +tol: F64, +a: Nat,
    +b: Nat, +cross: Bool, +x: Eg, +y: Eg, +fda: List<&2, SO.Fd>, +bbA: List<&2, I.I>,
    +fdb: List<&2, SO.Fd>, +bbB: List<&2, I.I>) -> List<&2, SO.Fi>:
  match h:
    case S.H_pt{s, t, +p, c}: ee_pt(near_any(sv, p, tol), near_any(sx, p, tol), cross, a, b)
    case S.H_un{s, t, +p}:
      Eg{ga, da, aya, bya, pya, pyb, cya, byya, uya, soya} = x
      Eg{gyb, dyb, ayb, byb, pyb0, pyb1, cyb, byyb, uyb, soyb} = y
      ee_un_go(near_any(sv, p, tol), cross, s, t, cya, da, cyb, dyb, fda, bbA, fdb, bbB, a, b)
    case S.H_ov{s, t}: fi1(Bool.pick(String, cross, "contact-edge-edge", "edge-overlap"), a, b)
    case S.H_no{w}: fi1("edge-check-unsupported", a, b)

def first(xs: List<&2, SO.Fi>) -> List<&2, SO.Fi>:
  match xs:
    case []: []
    case x <> t: [x]

def ee_hits(hs: List<&2, S.Hit>, +sv: List<&2, List<&2, I.I>>, +sx: List<&2, List<&2, I.I>>, +tol: F64,
    +a: Nat, +b: Nat, +cross: Bool, +x: Eg, +y: Eg, +fda: List<&2, SO.Fd>, +bbA: List<&2, I.I>,
    +fdb: List<&2, SO.Fd>, +bbB: List<&2, I.I>) -> List<&2, SO.Fi>:
  match hs:
    case []: []
    case h <> t: List.append(&2, SO.Fi, ee_hit(h, sv, sx, tol, a, b, cross, x, y, fda, bbA, fdb, bbB),
      ee_hits(t, sv, sx, tol, a, b, cross, x, y, fda, bbA, fdb, bbB))

def eg_g(e: Eg) -> G.GVal:
  Eg{g, d, a, b, pa, pb, c, bx, u, so} = e
  SO.g1(g)

def eg_d(e: Eg) -> G.Dom:
  Eg{g, d, a, b, pa, pb, c, bx, u, so} = e
  d

def eg_a(e: Eg) -> Nat:
  Eg{g, d, a, b, pa, pb, c, bx, u, so} = e
  a

def eg_b(e: Eg) -> Nat:
  Eg{g, d, a, b, pa, pb, c, bx, u, so} = e
  b

def eg_pa(e: Eg) -> List<&2, I.I>:
  Eg{g, d, a, b, pa, pb, c, bx, u, so} = e
  pa

def eg_pb(e: Eg) -> List<&2, I.I>:
  Eg{g, d, a, b, pa, pb, c, bx, u, so} = e
  pb

def crs(+e00: Bool, +e01: Bool, +e10: Bool, +e11: Bool) -> List<&2, Cr>:
  +c00 = Bool.pick(List<&2, Cr>, e00, [Cr{False{}, False{}}], [])
  +c01 = Bool.pick(List<&2, Cr>, e01, [Cr{False{}, True{}}], [])
  +c10 = Bool.pick(List<&2, Cr>, e10, [Cr{True{}, False{}}], [])
  +c11 = Bool.pick(List<&2, Cr>, e11, [Cr{True{}, True{}}], [])
  List.append(&2, Cr, List.append(&2, Cr, c00, c01), List.append(&2, Cr, c10, c11))

def hp_go(xs: List<&2, I.I>, ys: List<&2, I.I>, zs: List<&2, I.I>, ws: List<&2, I.I>) -> List<&2, List<&2, I.I>>:
  match xs:
    case []: []
    case x <> xt:
      match ys:
        case []: []
        case y <> yt:
          match zs:
            case []: []
            case z <> zt:
              match ws:
                case []: []
                case w <> wt: [x, y, z, w] <> hp_go(xt, yt, zt, wt)

def hps(r: R.Rb) -> List<&2, List<&2, I.I>>:
  R.Rb{x, y, z, w, b} = r
  hp_go(x, y, z, w)

def rev_go(xs: List<&2, List<&2, I.I>>, +acc: List<&2, List<&2, I.I>>) -> List<&2, List<&2, I.I>>:
  match xs:
    case []: acc
    case x <> t: rev_go(t, x <> acc)

def ord(+e: Bool, +xs: List<&2, List<&2, I.I>>) -> List<&2, List<&2, I.I>>:
  Bool.pick(List<&2, List<&2, I.I>>, e, rev_go(xs, []), xs)

def same_iv_zz(xs: List<&2, I.I>, zz: Bool, ys: List<&2, I.I>) -> Bool:
  match xs:
    case []: zz
    case +x <> xt:
      match zz:
        case False{}: False{}
        case True{}:
          match ys:
            case []: True{}
            case +y <> yt: same_iv_zz(xt, Bool.and(F64.is_eq(I.i_lo(x), I.i_lo(y)), F64.is_eq(I.i_hi(x), I.i_hi(y))), yt)

def same_iv(xs: List<&2, I.I>, ys: List<&2, I.I>) -> Bool:
  same_iv_zz(xs, True{}, ys)

def pre_eq_zz(xs: List<&2, List<&2, I.I>>, zz: Bool, +acc: Nat, +p: List<&2, I.I>) -> Nat:
  match xs:
    case []: acc
    case +x <> t:
      match zz:
        case False{}: acc
        case True{}:
          +ok = same_iv(x, p)
          pre_eq_zz(t, ok, Bool.pick(Nat, ok, 1n+acc, acc), p)

def pre_eq(xs: List<&2, List<&2, I.I>>, +p: List<&2, I.I>) -> Nat:
  pre_eq_zz(xs, True{}, 0n, p)

def hd(xs: List<&2, List<&2, I.I>>) -> List<&2, I.I>:
  match xs:
    case []: []
    case x <> t: x

def drop_n(n: Nat, +xs: List<&2, List<&2, I.I>>) -> List<&2, List<&2, I.I>>:
  match n:
    case 0n: xs
    case 1n+m:
      match xs:
        case []: []
        case x <> t: drop_n(m, t)

def cart(+h: List<&2, I.I>) -> List<&2, I.I>:
  +w = X.vn(h, 3n)
  [I.idiv(X.vn(h, 0n), w), I.idiv(X.vn(h, 1n), w), I.idiv(X.vn(h, 2n), w)]

def wpos_zz(xs: List<&2, List<&2, I.I>>, zz: Bool) -> Bool:
  match xs:
    case []: zz
    case +x <> t:
      match zz:
        case False{}: False{}
        case True{}: wpos_zz(t, X.ipos(X.vn(x, 3n)))

def wpos(xs: List<&2, List<&2, I.I>>) -> Bool:
  wpos_zz(xs, True{})

def uvs(xs: List<&2, List<&2, I.I>>, +e: List<&2, I.I>) -> List<&2, List<&2, I.I>>:
  match xs:
    case []: []
    case +x <> t: SO.unit(X.vsub(cart(x), e)) <> uvs(t, e)

def net(+c: R.Cv, +e: Bool, +dl: F64) -> List<&2, List<&2, I.I>>:
  +full = ord(e, hps(R.cv_rb(c)))
  +k = pre_eq(full, hd(full))
  +qs = ord(e, hps(R.rb_restr(R.cv_rb(c), Bool.pick(F64, e, F64.sub(1.0f64, dl), 0.0f64), Bool.pick(F64, e, 1.0f64, dl))))
  Bool.pick(List<&2, List<&2, I.I>>, wpos(qs), uvs(drop_n(k, qs), cart(hd(qs))), [])

def vsum(xs: List<&2, List<&2, I.I>>, +acc: List<&2, I.I>) -> List<&2, I.I>:
  match xs:
    case []: acc
    case x <> t: vsum(t, X.vadd(acc, x))

def mn(xs: List<&2, List<&2, I.I>>, +n: List<&2, I.I>, +sg: F64, +acc: F64) -> F64:
  match xs:
    case []: acc
    case x <> t: mn(t, n, sg, F64.min(acc, I.i_lo(I.iscale(X.vdot(n, x), sg))))

def z3() -> List<&2, I.I>:
  [I.ipt(0.0f64), I.ipt(0.0f64), I.ipt(0.0f64)]

def margin(+ua: List<&2, List<&2, I.I>>, +ub: List<&2, List<&2, I.I>>) -> F64:
  +n = X.vsub(SO.snap(SO.unit(SO.snap(vsum(ua, z3())))), SO.snap(SO.unit(SO.snap(vsum(ub, z3())))))
  Bool.pick(F64, Bool.or(Nat.is_eq(List.length(&2, List<&2, I.I>, ua), 0n), Nat.is_eq(List.length(&2, List<&2, I.I>, ub), 0n)), 0.0f64,
    F64.min(mn(ua, n, 1.0f64, 1.0f64), mn(ub, n, F64.neg(1.0f64), 1.0f64)))

def cone_ok(+ca: R.Cv, +cb: R.Cv, c: Cr, +dl: F64, +tol: F64) -> Bool:
  Cr{+sa, +sb} = c
  +m = margin(net(ca, sa, dl), net(cb, sb, dl))
  +g = X.vsub(R.cv_box(ca, I.ipt(Bool.pick(F64, sa, 1.0f64, 0.0f64))), R.cv_box(cb, I.ipt(Bool.pick(F64, sb, 1.0f64, 0.0f64))))
  +gap = I.i_hi(I.isqrt(X.vdot(g, g)))
  Bool.and(F64.is_lt(0.0f64, m), F64.is_le(F64.div(gap, m), tol))

def all_ok_zz(cs: List<&2, Cr>, zz: Bool, +ca: R.Cv, +cb: R.Cv, +dl: F64, +tol: F64) -> Bool:
  match cs:
    case []: zz
    case c <> t:
      match zz:
        case False{}: False{}
        case True{}: all_ok_zz(t, cone_ok(ca, cb, c, dl, tol), ca, cb, dl, tol)

def all_ok(cs: List<&2, Cr>, +ca: R.Cv, +cb: R.Cv, +dl: F64, +tol: F64) -> Bool:
  all_ok_zz(cs, True{}, ca, cb, dl, tol)

def pick_dl_zz(ds: List<&2, F64>, done: Bool, +acc: F64, +cs: List<&2, Cr>, +ca: R.Cv, +cb: R.Cv, +tol: F64) -> F64:
  match ds:
    case []: acc
    case +d <> t:
      match done:
        case True{}: acc
        case False{}:
          +ok = all_ok(cs, ca, cb, d, tol)
          pick_dl_zz(t, ok, Bool.pick(F64, ok, d, acc), cs, ca, cb, tol)

def pick_dl(ds: List<&2, F64>, +cs: List<&2, Cr>, +ca: R.Cv, +cb: R.Cv, +tol: F64) -> F64:
  pick_dl_zz(ds, False{}, 6.103515625e-05f64, cs, ca, cb, tol)

def piece(+i: Nat, +dl: F64) -> I.I:
  Bool.pick(I.I, Nat.is_eq(i, 0n), I.I{0.0f64, dl}, Bool.pick(I.I, Nat.is_eq(i, 1n), I.I{dl, F64.sub(1.0f64, dl)}, I.I{F64.sub(1.0f64, dl), 1.0f64}))

def end_ix(+e: Bool) -> Nat:
  Bool.pick(Nat, e, 2n, 0n)

def cut_cone(hit: Bool, +ca: R.Cv, +cb: R.Cv, c: Cr, +dl: F64, +tol: F64) -> Bool:
  match hit:
    case False{}: False{}
    case True{}: cone_ok(ca, cb, c, dl, tol)

def cut_one(+c: Cr, +ca: R.Cv, +cb: R.Cv, +dl: F64, +tol: F64, +i: Nat, +j: Nat) -> Bool:
  Cr{+sa, +sb} = c
  cut_cone(Bool.and(Nat.is_eq(end_ix(sa), i), Nat.is_eq(end_ix(sb), j)), ca, cb, c, dl, tol)

def cut_zz(cs: List<&2, Cr>, zz: Bool, +ca: R.Cv, +cb: R.Cv, +dl: F64, +tol: F64, +i: Nat, +j: Nat) -> Bool:
  match cs:
    case []: zz
    case +c <> t:
      match zz:
        case True{}: True{}
        case False{}: cut_zz(t, cut_one(c, ca, cb, dl, tol, i, j), ca, cb, dl, tol, i, j)

def cut(cs: List<&2, Cr>, +ca: R.Cv, +cb: R.Cv, +dl: F64, +tol: F64, +i: Nat, +j: Nat) -> Bool:
  cut_zz(cs, False{}, ca, cb, dl, tol, i, j)

def cells(n: Nat, +cs: List<&2, Cr>, +ca: R.Cv, +cb: R.Cv, +dl: F64, +tol: F64) -> List<&2, List<&2, I.I>>:
  match n:
    case 0n: []
    case 1n+(+m):
      +i = Nat.div(m, 3n)
      +j = Nat.mod(m, 3n)
      +rest = cells(m, cs, ca, cb, dl, tol)
      Bool.pick(List<&2, List<&2, I.I>>, cut(cs, ca, cb, dl, tol, i, j), rest, [piece(i, dl), piece(j, dl)] <> rest)

def bb_cells(bs: List<&2, List<&2, I.I>>, +ga: G.GVal, +gb: G.GVal, +ca: R.Cv, +cb: R.Cv) -> List<&2, S.Hit>:
  match bs:
    case []: []
    case +b <> t: List.append(&2, S.Hit, S.cc_bb(ga, gb, ca, cb, 40n, b), bb_cells(t, ga, gb, ca, cb))

def cells_of(+cs: List<&2, Cr>, +ca: R.Cv, +cb: R.Cv, +tol: F64) -> List<&2, List<&2, I.I>>:
  Bool.pick(List<&2, List<&2, I.I>>, Nat.is_eq(List.length(&2, Cr, cs), 0n), [[I.I{0.0f64, 1.0f64}, I.I{0.0f64, 1.0f64}]],
    cells(9n, cs, ca, cb, pick_dl([0.125f64, 0.015625f64, 0.0009765625f64, 6.103515625e-05f64], cs, ca, cb, tol), tol))

def eg_c_of(e: Eg) -> R.Cv:
  Eg{g, d, a, b, pa, pb, c, bx, u, so} = e
  c

def iv_eq_zz(xs: List<&2, I.I>, zz: Bool, ys: List<&2, I.I>) -> Bool:
  match xs:
    case []:
      match zz:
        case False{}: False{}
        case True{}:
          match ys:
            case []: True{}
            case _: False{}
    case +x <> +xt:
      match zz:
        case False{}: False{}
        case True{}:
          match ys:
            case []: False{}
            case +y <> +yt: iv_eq_zz(xt, Bool.and(F64.is_eq(I.i_lo(x), I.i_lo(y)), F64.is_eq(I.i_hi(x), I.i_hi(y))), yt)

def iv_eq(xs: List<&2, I.I>, ys: List<&2, I.I>) -> Bool:
  iv_eq_zz(xs, True{}, ys)

def vq(+i: Nat, +j: Nat, +p: List<&2, I.I>, +q: List<&2, I.I>) -> Bool:
  Bool.or(Nat.is_eq(i, j), iv_eq(p, q))

def pt_eq(+a: V.Point, +b: V.Point) -> Bool:
  Bool.and(F64.is_eq(V.pt_x(a), V.pt_x(b)), Bool.and(F64.is_eq(V.pt_y(a), V.pt_y(b)), F64.is_eq(V.pt_z(a), V.pt_z(b))))

def rq_dir(+p: G.RQBez, +q: G.RQBez) -> U64:
  G.Rq{+a, +c, +b, +w0, +w1, +w2} = p
  G.Rq{+a2, +c2, +b2, +v0, +v1, +v2} = q
  +mid = Bool.and(pt_eq(c, c2), F64.is_eq(w1, v1))
  +fw = Bool.and(Bool.and(pt_eq(a, a2), pt_eq(b, b2)), Bool.and(F64.is_eq(w0, v0), F64.is_eq(w2, v2)))
  +bw = Bool.and(Bool.and(pt_eq(a, b2), pt_eq(b, a2)), Bool.and(F64.is_eq(w0, v2), F64.is_eq(w2, v0)))
  Bool.pick(U64, Bool.and(mid, fw), 1u64, Bool.pick(U64, Bool.and(mid, bw), 2u64, 0u64))

def dom_ov(+da: G.Dom, +db: G.Dom, +rev: Bool) -> Bool:
  +a0 = S.dlo(da)
  +a1 = S.dhi(da)
  +b0 = Bool.pick(F64, rev, F64.sub(1.0f64, S.dhi(db)), S.dlo(db))
  +b1 = Bool.pick(F64, rev, F64.sub(1.0f64, S.dlo(db)), S.dhi(db))
  F64.is_lt(F64.add(F64.max(a0, b0), 1.0e-12f64), F64.min(a1, b1))

def g_same_d(+d: U64, +da: G.Dom, +db: G.Dom) -> U64:
  match d:
    case 0u64: 0u64
    case 1u64: Bool.pick(U64, dom_ov(da, db, False{}), 1u64, 2u64)
    case _: Bool.pick(U64, dom_ov(da, db, True{}), 1u64, 2u64)

def g_same_rq(h: G.GVal, +p: G.RQBez, +da: G.Dom, +db: G.Dom) -> U64:
  match h:
    case G.GV_rq{q}: g_same_d(rq_dir(p, q), da, db)
    case _: 0u64

def g_same(g: G.GVal, +h: G.GVal, +da: G.Dom, +db: G.Dom) -> U64:
  match g:
    case G.GV_rq{p}: g_same_rq(h, p, da, db)
    case _: 0u64

def ee_sel(ex: Bool, +x: Eg, +y: Eg, +cs: List<&2, Cr>, +tol: F64) -> List<&2, S.Hit>:
  match ex:
    case True{}: S.inter_cc(eg_g(x), eg_d(x), eg_g(y), eg_d(y), 40n)
    case False{}:
      +ca = eg_c_of(x)
      +cb = eg_c_of(y)
      bb_cells(cells_of(cs, ca, cb, tol), eg_g(x), eg_g(y), ca, cb)

def ee_same(+same: U64, ex: Bool, +x: Eg, +y: Eg, +cs: List<&2, Cr>, +tol: F64) -> List<&2, S.Hit>:
  match same:
    case 1u64: [S.H_ov{I.I{0.0f64, 1.0f64}, X.iz()}]
    case 2u64: []
    case _: ee_sel(ex, x, y, cs, tol)

def bz_is_ln(+p0: V.Point, +p1: V.Point, +p2: V.Point, +p3: V.Point) -> Bool:
  +dx = F64.sub(V.pt_x(p3), V.pt_x(p0))
  +dy = F64.sub(V.pt_y(p3), V.pt_y(p0))
  +dz = F64.sub(V.pt_z(p3), V.pt_z(p0))
  +l2 = F64.add(F64.mul(dx, dx), F64.add(F64.mul(dy, dy), F64.mul(dz, dz)))
  +d1x = F64.sub(V.pt_x(p1), V.pt_x(p0))
  +d1y = F64.sub(V.pt_y(p1), V.pt_y(p0))
  +d1z = F64.sub(V.pt_z(p1), V.pt_z(p0))
  +d2x = F64.sub(V.pt_x(p2), V.pt_x(p0))
  +d2y = F64.sub(V.pt_y(p2), V.pt_y(p0))
  +d2z = F64.sub(V.pt_z(p2), V.pt_z(p0))
  +t1 = F64.add(F64.mul(d1x, dx), F64.add(F64.mul(d1y, dy), F64.mul(d1z, dz)))
  +t2 = F64.add(F64.mul(d2x, dx), F64.add(F64.mul(d2y, dy), F64.mul(d2z, dz)))
  +c1x = F64.sub(F64.mul(d1y, dz), F64.mul(d1z, dy))
  +c1y = F64.sub(F64.mul(d1z, dx), F64.mul(d1x, dz))
  +c1z = F64.sub(F64.mul(d1x, dy), F64.mul(d1y, dx))
  +c2x = F64.sub(F64.mul(d2y, dz), F64.mul(d2z, dy))
  +c2y = F64.sub(F64.mul(d2z, dx), F64.mul(d2x, dz))
  +c2z = F64.sub(F64.mul(d2x, dy), F64.mul(d2y, dx))
  +k1 = F64.add(F64.mul(c1x, c1x), F64.add(F64.mul(c1y, c1y), F64.mul(c1z, c1z)))
  +k2 = F64.add(F64.mul(c2x, c2x), F64.add(F64.mul(c2y, c2y), F64.mul(c2z, c2z)))
  +lim = F64.mul(1.0e-22f64, F64.mul(l2, l2))
  +ok1 = Bool.and(F64.is_le(0.0f64, t1), Bool.and(F64.is_le(t1, l2), F64.is_le(k1, lim)))
  +ok2 = Bool.and(F64.is_le(0.0f64, t2), Bool.and(F64.is_le(t2, l2), F64.is_le(k2, lim)))
  Bool.and(F64.is_lt(0.0f64, l2), Bool.and(ok1, ok2))

def is_ln(g: G.GVal) -> Bool:
  match g:
    case G.GV_ln{w}: True{}
    case G.GV_bz{w}:
      G.Bz{+p0, +p1, +p2, +p3} = w
      Bool.or(Bool.and(pt_eq(p0, p1), pt_eq(p2, p3)), bz_is_ln(p0, p1, p2, p3))
    case _: False{}

def away_neg(+v: List<&2, I.I>, +p: List<&2, I.I>, +q: List<&2, I.I>) -> Bool:
  F64.is_lt(I.i_hi(X.vdot(X.vsub(p, v), X.vsub(q, v))), 0.0f64)

def i_nz(+a: I.I) -> Bool:
  Bool.or(F64.is_lt(0.0f64, I.i_lo(a)), F64.is_lt(I.i_hi(a), 0.0f64))

def cr3(+u: List<&2, I.I>, +w: List<&2, I.I>) -> List<&2, I.I>:
  +u0 = X.vn(u, 0n)
  +u1 = X.vn(u, 1n)
  +u2 = X.vn(u, 2n)
  +w0 = X.vn(w, 0n)
  +w1 = X.vn(w, 1n)
  +w2 = X.vn(w, 2n)
  [I.isub(I.imul(u1, w2), I.imul(u2, w1)), I.isub(I.imul(u2, w0), I.imul(u0, w2)), I.isub(I.imul(u0, w1), I.imul(u1, w0))]

def any_nz_zz(xs: List<&2, I.I>, zz: Bool) -> Bool:
  match xs:
    case []: zz
    case +x <> t:
      match zz:
        case True{}: True{}
        case False{}: any_nz_zz(t, i_nz(x))

def any_nz(xs: List<&2, I.I>) -> Bool:
  any_nz_zz(xs, False{})

def skew(+v: List<&2, I.I>, +p: List<&2, I.I>, +q: List<&2, I.I>) -> Bool:
  any_nz(cr3(X.vsub(p, v), X.vsub(q, v)))

def ln_away(+v: List<&2, I.I>, +p: List<&2, I.I>, +q: List<&2, I.I>) -> Bool:
  Bool.or(away_neg(v, p, q), skew(v, p, q))

def i_mid(+a: I.I) -> I.I:
  I.ipt(F64.mul(0.5f64, F64.add(I.i_lo(a), I.i_hi(a))))

def mids(xs: List<&2, I.I>) -> List<&2, I.I>:
  match xs:
    case []: []
    case +x <> t: i_mid(x) <> mids(t)

def abs_sum(xs: List<&2, I.I>) -> F64:
  match xs:
    case []: 0.0f64
    case +x <> t: F64.add(F64.max(F64.abs(I.i_lo(x)), F64.abs(I.i_hi(x))), abs_sum(t))

def sep_ax(+m: List<&2, I.I>, +a: List<&2, I.I>, +b: List<&2, I.I>, +c: List<&2, I.I>, +d: List<&2, I.I>, +tol: F64) -> Bool:
  +top = F64.add(F64.max(0.0f64, I.i_hi(X.vdot(m, X.vsub(b, a)))), F64.mul(F64.mul(tol, 2.0f64), abs_sum(m)))
  Bool.and(F64.is_lt(top, I.i_lo(X.vdot(m, X.vsub(c, a)))), F64.is_lt(top, I.i_lo(X.vdot(m, X.vsub(d, a)))))

def sep_one(+a: List<&2, I.I>, +b: List<&2, I.I>, +c: List<&2, I.I>, +d: List<&2, I.I>, +tol: F64) -> Bool:
  +u = X.vsub(b, a)
  Bool.or(sep_ax(mids(cr3(cr3(u, X.vsub(c, a)), u)), a, b, c, d, tol), sep_ax(mids(cr3(cr3(u, X.vsub(d, a)), u)), a, b, c, d, tol))

def seg_sep(+a: List<&2, I.I>, +b: List<&2, I.I>, +c: List<&2, I.I>, +d: List<&2, I.I>, +tol: F64) -> Bool:
  Bool.or(sep_one(a, b, c, d, tol), sep_one(c, d, a, b, tol))

def ln_one(one: Bool, +e00: Bool, +e01: Bool, +e10: Bool, +e11: Bool, +x: Eg, +y: Eg) -> Bool:
  match one:
    case False{}: False{}
    case True{}:
      Bool.or(Bool.or(Bool.and(e00, ln_away(eg_pa(x), eg_pb(x), eg_pb(y))), Bool.and(e01, ln_away(eg_pa(x), eg_pb(x), eg_pa(y)))),
        Bool.or(Bool.and(e10, ln_away(eg_pb(x), eg_pa(x), eg_pb(y))), Bool.and(e11, ln_away(eg_pb(x), eg_pa(x), eg_pa(y)))))

def ln_none(none: Bool, +x: Eg, +y: Eg, +tol: F64) -> Bool:
  match none:
    case False{}: False{}
    case True{}: seg_sep(eg_pa(x), eg_pb(x), eg_pa(y), eg_pb(y), tol)

def ln_k(k: Bool, +n: U64, +e00: Bool, +e01: Bool, +e10: Bool, +e11: Bool, +x: Eg, +y: Eg, +tol: F64) -> Bool:
  match k:
    case False{}: False{}
    case True{}: Bool.or(ln_one(U64.is_eq(n, 1u64), e00, e01, e10, e11, x, y), ln_none(U64.is_eq(n, 0u64), x, y, tol))

def ln_apart(+la: Bool, +lb: Bool, +e00: Bool, +e01: Bool, +e10: Bool, +e11: Bool, +x: Eg, +y: Eg, +tol: F64) -> Bool:
  +n = U64.add(U64.add(Bool.pick(U64, e00, 1u64, 0u64), Bool.pick(U64, e01, 1u64, 0u64)),
    U64.add(Bool.pick(U64, e10, 1u64, 0u64), Bool.pick(U64, e11, 1u64, 0u64)))
  ln_k(Bool.and(la, lb), n, e00, e01, e10, e11, x, y, tol)

def ee_fin(apart: Bool, +x: Eg, +y: Eg, +ia: Nat, +ib: Nat, +tol: F64, +cross: Bool, +sfs: B.Tb<&2, List<&2, SO.Fd>>,
    +sbx: B.Tb<&2, List<&2, I.I>>, +e00: Bool, +e01: Bool, +e10: Bool, +e11: Bool) -> List<&2, SO.Fi>:
  match apart:
    case True{}: []
    case False{}:
      +sv = sh_pt(Bool.or(e00, e01), eg_pa(x), sh_pt(Bool.or(e10, e11), eg_pb(x), []))
      +sx = Bool.pick(List<&2, List<&2, I.I>>, cross, [eg_pa(x), eg_pb(x), eg_pa(y), eg_pb(y)], [])
      +fda = B.tb_get(List<&2, SO.Fd>, sfs, U32.from_nat(eg_so(x)))
      +fdb = B.tb_get(List<&2, SO.Fd>, sfs, U32.from_nat(eg_so(y)))
      first(ee_hits(ee_same(g_same(eg_g(x), eg_g(y), eg_d(x), eg_d(y)), S.cc_exact(eg_g(x), eg_g(y)), x, y, crs(e00, e01, e10, e11), tol), sv, sx, tol, ia, ib,
        cross, x, y, fda, B.tb_get(List<&2, I.I>, sbx, U32.from_nat(eg_so(x))), fdb, B.tb_get(List<&2, I.I>, sbx, U32.from_nat(eg_so(y)))))

def vsub3(+a: V.Point, +b: V.Point) -> V.Dir:
  V.Dr{F64.sub(V.pt_x(a), V.pt_x(b)), F64.sub(V.pt_y(a), V.pt_y(b)), F64.sub(V.pt_z(a), V.pt_z(b))}

def vdot3(+a: V.Dir, +b: V.Dir) -> F64:
  F64.add(F64.add(F64.mul(V.dr_x(a), V.dr_x(b)), F64.mul(V.dr_y(a), V.dr_y(b))), F64.mul(V.dr_z(a), V.dr_z(b)))

def vcross3(+a: V.Dir, +b: V.Dir) -> V.Dir:
  V.Dr{F64.sub(F64.mul(V.dr_y(a), V.dr_z(b)), F64.mul(V.dr_z(a), V.dr_y(b))), F64.sub(F64.mul(V.dr_z(a), V.dr_x(b)), F64.mul(V.dr_x(a), V.dr_z(b))),
    F64.sub(F64.mul(V.dr_x(a), V.dr_y(b)), F64.mul(V.dr_y(a), V.dr_x(b)))}

def vunit3(+a: V.Dir) -> V.Dir:
  +l = F64.sqrt(vdot3(a, a))
  V.Dr{F64.div(V.dr_x(a), l), F64.div(V.dr_y(a), l), F64.div(V.dr_z(a), l)}

def lnpt(+p: V.Point, +d: V.Dir, +t: F64) -> V.Point:
  V.Pt{F64.add(V.pt_x(p), F64.mul(t, V.dr_x(d))), F64.add(V.pt_y(p), F64.mul(t, V.dr_y(d))), F64.add(V.pt_z(p), F64.mul(t, V.dr_z(d)))}

def ax_par(+a: List<&2, I.I>, +n: V.Dir) -> Bool:
  +aa = SO.dr_of(a)
  F64.is_le(F64.sub(1.0f64, F64.div(F64.abs(vdot3(aa, n)), F64.sqrt(vdot3(aa, aa)))), 1.0e-12f64)

def vadd3(+a: V.Point, +d: V.Dir, +t: F64) -> V.Point:
  lnpt(a, d, t)

def vlen3(+a: V.Dir) -> F64:
  F64.sqrt(vdot3(a, a))

def vsc3(+a: V.Dir, +t: F64) -> V.Dir:
  V.Dr{F64.mul(t, V.dr_x(a)), F64.mul(t, V.dr_y(a)), F64.mul(t, V.dr_z(a))}

def vsum3(+a: V.Dir, +b: V.Dir) -> V.Dir:
  V.Dr{F64.add(V.dr_x(a), V.dr_x(b)), F64.add(V.dr_y(a), V.dr_y(b)), F64.add(V.dr_z(a), V.dr_z(b))}

def rq_at(+a: V.Point, +b: V.Point, +c: V.Point, +w0: F64, +w1: F64, +w2: F64, +t: F64) -> V.Point:
  +s = F64.sub(1.0f64, t)
  +k0 = F64.mul(w0, F64.mul(s, s))
  +k1 = F64.mul(2.0f64, F64.mul(w1, F64.mul(s, t)))
  +k2 = F64.mul(w2, F64.mul(t, t))
  +den = F64.add(F64.add(k0, k1), k2)
  V.Pt{F64.div(F64.add(F64.add(F64.mul(k0, V.pt_x(a)), F64.mul(k1, V.pt_x(b))), F64.mul(k2, V.pt_x(c))), den),
    F64.div(F64.add(F64.add(F64.mul(k0, V.pt_y(a)), F64.mul(k1, V.pt_y(b))), F64.mul(k2, V.pt_y(c))), den),
    F64.div(F64.add(F64.add(F64.mul(k0, V.pt_z(a)), F64.mul(k1, V.pt_z(b))), F64.mul(k2, V.pt_z(c))), den)}

def cc_none() -> CC:
  CC{False{}, V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Dr{0.0f64, 0.0f64, 1.0f64}, 0.0f64}

def circ3(+p: V.Point, +q: V.Point, +r: V.Point, +x: V.Point, +tol: F64) -> CC:
  +u = vsub3(q, p)
  +v = vsub3(r, p)
  +w = vcross3(u, v)
  +ww = vdot3(w, w)
  +k = vsum3(vsc3(vcross3(v, w), vdot3(u, u)), vsc3(vcross3(w, u), vdot3(v, v)))
  +o = vadd3(p, k, F64.div(1.0f64, F64.mul(2.0f64, ww)))
  +rad = vlen3(vsub3(p, o))
  +ok = Bool.and(F64.is_lt(0.0f64, ww), F64.is_le(F64.abs(F64.sub(vlen3(vsub3(x, o)), rad)), tol))
  CC{ok, o, vunit3(w), rad}

def eg_circ(g: G.GVal, +tol: F64) -> CC:
  match g:
    case G.GV_rq{w}:
      G.Rq{+a, +b, +c, +w0, +w1, +w2} = w
      circ3(a, rq_at(a, b, c, w0, w1, w2, 0.5f64), c, rq_at(a, b, c, w0, w1, w2, 0.25f64), tol)
    case G.GV_cc{w}:
      G.Cc{+o, +u, +v, +r} = w
      CC{Bool.and(F64.is_lt(0.0f64, r), F64.is_lt(0.0f64, vlen3(vcross3(u, v)))), o, vunit3(vcross3(u, v)), r}
    case _: cc_none()

def near_pt_zz(vs: List<&2, List<&2, I.I>>, zz: Bool, +p: V.Point, +r: F64) -> Bool:
  match vs:
    case []: zz
    case +v <> t:
      match zz:
        case True{}: True{}
        case False{}: near_pt_zz(t, F64.is_le(vlen3(vsub3(p, bx_pt(v))), r), p, r)

def near_pt(vs: List<&2, List<&2, I.I>>, +p: V.Point, +r: F64) -> Bool:
  near_pt_zz(vs, False{}, p, r)

def lc_out(out: Bool, +q: V.Point, +reach: F64, +sv: List<&2, List<&2, I.I>>) -> Bool:
  match out:
    case True{}: True{}
    case False{}: near_pt(sv, q, reach)

def lc_tan_chk(ist: Bool, +tmin: F64, +dl: F64, +q: V.Point, +reach: F64, +sv: List<&2, List<&2, I.I>>) -> Bool:
  match ist:
    case False{}: False{}
    case True{}: lc_out(Bool.or(F64.is_lt(tmin, F64.neg(reach)), F64.is_lt(F64.add(dl, reach), tmin)), q, reach, sv)

def lc_far(far: Bool, +dp: F64, +r: F64, +tmin: F64, +dl: F64, +q: V.Point, +sv: List<&2, List<&2, I.I>>, +tol: F64) -> Bool:
  match far:
    case True{}: True{}
    case False{}:
      +reach = F64.add(tol, F64.mul(2.0f64, F64.sqrt(F64.mul(tol, r))))
      lc_tan_chk(F64.is_le(F64.abs(F64.sub(dp, r)), tol), tmin, dl, q, reach, sv)

def lc_copl(copl: Bool, +pa: V.Point, +vu: V.Dir, +dl: F64, +o: V.Point, +r: F64, +sv: List<&2, List<&2, I.I>>, +tol: F64) -> Bool:
  match copl:
    case False{}: False{}
    case True{}:
      +tmin = F64.neg(vdot3(vsub3(pa, o), vu))
      +q = vadd3(pa, vu, tmin)
      +dp = vlen3(vsub3(q, o))
      lc_far(F64.is_lt(F64.add(r, tol), dp), dp, r, tmin, dl, q, sv, tol)

def lc_sep(sep: Bool, +da: F64, +db: F64, +pa: V.Point, +dv: V.Dir, +dl: F64, +o: V.Point, +r: F64, +sv: List<&2, List<&2, I.I>>, +tol: F64) -> Bool:
  match sep:
    case True{}: True{}
    case False{}:
      +copl = Bool.and(F64.is_lt(tol, dl), Bool.and(F64.is_le(F64.abs(da), tol), F64.is_le(F64.abs(db), tol)))
      lc_copl(copl, pa, vsc3(dv, F64.div(1.0f64, Bool.pick(F64, F64.is_lt(tol, dl), dl, 1.0f64))), dl, o, r, sv, tol)

def lc_go(ok: Bool, +x: Eg, +o: V.Point, +n: V.Dir, +r: F64, +sv: List<&2, List<&2, I.I>>, +tol: F64) -> Bool:
  match ok:
    case False{}: False{}
    case True{}:
      +pa = bx_pt(eg_pa(x))
      +pb = bx_pt(eg_pb(x))
      +dv = vsub3(pb, pa)
      +dl = vlen3(dv)
      +da = vdot3(vsub3(pa, o), n)
      +db = vdot3(vsub3(pb, o), n)
      +sep = Bool.or(Bool.and(F64.is_lt(tol, da), F64.is_lt(tol, db)), Bool.and(F64.is_lt(da, F64.neg(tol)), F64.is_lt(db, F64.neg(tol))))
      lc_sep(sep, da, db, pa, dv, dl, o, r, sv, tol)

def lc_cc(+cc: CC, +x: Eg, +sv: List<&2, List<&2, I.I>>, +tol: F64) -> Bool:
  CC{+ok, +o, +n, +r} = cc
  lc_go(ok, x, o, n, r, sv, tol)

def ln_circ_one(isl: Bool, +x: Eg, +y: Eg, +sv: List<&2, List<&2, I.I>>, +tol: F64) -> Bool:
  match isl:
    case False{}: False{}
    case True{}: lc_cc(eg_circ(eg_g(y), tol), x, sv, tol)

def bz_tan_side(+sv: V.Point, +u: V.Dir, +b_adj: V.Point, +b_mid: V.Point, +b_far: V.Point, +tol: F64) -> Bool:
  +wf = vsub3(b_far, sv)
  +m0 = vsum3(wf, vsc3(u, F64.neg(vdot3(wf, u))))
  +ml = vlen3(m0)
  +tf = F64.mul(100.0f64, tol)
  +m = vsc3(m0, F64.div(1.0f64, Bool.pick(F64, F64.is_lt(tf, ml), ml, 1.0f64)))
  +h1 = vdot3(vsub3(b_adj, sv), m)
  +h2 = vdot3(vsub3(b_mid, sv), m)
  Bool.and(F64.is_lt(tf, ml), Bool.and(F64.is_le(F64.neg(tol), h1), F64.is_lt(tf, h2)))

def bz_behind(+sv: V.Point, +po: V.Point, +b0: V.Point, +b1: V.Point, +b2: V.Point, +b3: V.Point, +tol: F64) -> Bool:
  +dv = vsub3(po, sv)
  +dl = vlen3(dv)
  +u = vsc3(dv, F64.div(1.0f64, Bool.pick(F64, F64.is_lt(tol, dl), dl, 1.0f64)))
  +s0 = vdot3(vsub3(b0, sv), u)
  +s1 = vdot3(vsub3(b1, sv), u)
  +s2 = vdot3(vsub3(b2, sv), u)
  +s3 = vdot3(vsub3(b3, sv), u)
  +nt = F64.neg(tol)
  +n0 = F64.is_le(vlen3(vsub3(b0, sv)), F64.mul(4.0f64, tol))
  +n3 = F64.is_le(vlen3(vsub3(b3, sv)), F64.mul(4.0f64, tol))
  +at0 = Bool.and(n0, Bool.or(Bool.and(F64.is_lt(s1, nt), Bool.and(F64.is_lt(s2, nt), F64.is_lt(s3, nt))), bz_tan_side(sv, u, b1, b2, b3, tol)))
  +at3 = Bool.and(n3, Bool.or(Bool.and(F64.is_lt(s0, nt), Bool.and(F64.is_lt(s1, nt), F64.is_lt(s2, nt))), bz_tan_side(sv, u, b2, b1, b0, tol)))
  Bool.and(F64.is_lt(tol, dl), Bool.or(at0, at3))

def ln_bz_g(gy: G.GVal, +x: Eg, +sa: Bool, +sb: Bool, +tol: F64) -> Bool:
  match gy:
    case G.GV_bz{w}:
      G.Bz{+b0, +b1, +b2, +b3} = w
      +pa = bx_pt(eg_pa(x))
      +pb = bx_pt(eg_pb(x))
      Bool.or(Bool.and(sa, bz_behind(pa, pb, b0, b1, b2, b3, tol)), Bool.and(sb, bz_behind(pb, pa, b0, b1, b2, b3, tol)))
    case _: False{}

def ln_bz_one(isl: Bool, +x: Eg, +y: Eg, +sa: Bool, +sb: Bool, +tol: F64) -> Bool:
  match isl:
    case False{}: False{}
    case True{}: ln_bz_g(eg_g(y), x, sa, sb, tol)

def kiss_dir(+p: V.Point, +o: V.Point, +n: V.Dir) -> V.Dir:
  vunit3(vcross3(n, vsub3(p, o)))

def cc_kiss_go(on: Bool, +p: V.Point, +oa: V.Point, +na: V.Dir, +ra: F64, +ob: V.Point, +nb: V.Dir, +rb: F64, +tol: F64) -> Bool:
  match on:
    case False{}: False{}
    case True{}:
      +big = F64.max(ra, rb)
      +tilt = vlen3(vcross3(na, nb))
      +m = Bool.pick(F64, F64.is_le(tilt, 1.0e-12f64), F64.div(vlen3(vsub3(oa, ob)), big), tilt)
      +off = vlen3(vcross3(kiss_dir(p, oa, na), kiss_dir(p, ob, nb)))
      Bool.and(F64.is_lt(1.0e-3f64, m), F64.is_le(F64.mul(2.0f64, F64.mul(big, off)), F64.mul(m, tol)))

def cc_kiss_b(b: CC, +oka: Bool, +p: V.Point, +oa: V.Point, +na: V.Dir, +ra: F64, +tol: F64) -> Bool:
  CC{+okb, +ob, +nb, +rb} = b
  cc_kiss_go(Bool.and(oka, okb), p, oa, na, ra, ob, nb, rb, tol)

def cc_kiss(a: CC, +b: CC, +p: V.Point, +tol: F64) -> Bool:
  CC{+oka, +oa, +na, +ra} = a
  cc_kiss_b(b, oka, p, oa, na, ra, tol)

def ee_kiss(hit: Bool, +ln: Bool, +x: Eg, +y: Eg, +sa: Bool, +tol: F64) -> Bool:
  match hit:
    case True{}: True{}
    case False{}:
      match ln:
        case True{}: False{}
        case False{}: cc_kiss(eg_circ(eg_g(x), tol), eg_circ(eg_g(y), tol), bx_pt(Bool.pick(List<&2, I.I>, sa, eg_pa(x), eg_pb(x))), tol)

def ee_bz2(hit: Bool, +ly: Bool, +x: Eg, +y: Eg, +sa: Bool, +sb: Bool, +tol: F64) -> Bool:
  match hit:
    case True{}: True{}
    case False{}: ln_bz_one(ly, y, x, sa, sb, tol)

def ee_bz(one: Bool, +lx: Bool, +ly: Bool, +x: Eg, +y: Eg, +e00: Bool, +e01: Bool, +e10: Bool, +e11: Bool, +tol: F64) -> Bool:
  match one:
    case False{}: False{}
    case True{}: ee_kiss(ee_bz2(ln_bz_one(lx, x, y, Bool.or(e00, e01), Bool.or(e10, e11), tol), ly, x, y, Bool.or(e00, e10), Bool.or(e01, e11), tol),
      Bool.or(lx, ly), x, y, Bool.or(e00, e01), tol)

def ee_lc2(hit: Bool, +lx: Bool, +ly: Bool, +x: Eg, +y: Eg, +e00: Bool, +e01: Bool, +e10: Bool, +e11: Bool, +tol: F64) -> Bool:
  match hit:
    case True{}: True{}
    case False{}:
      +one = U64.is_eq(U64.add(U64.add(Bool.pick(U64, e00, 1u64, 0u64), Bool.pick(U64, e01, 1u64, 0u64)),
        U64.add(Bool.pick(U64, e10, 1u64, 0u64), Bool.pick(U64, e11, 1u64, 0u64))), 1u64)
      ee_bz(one, lx, ly, x, y, e00, e01, e10, e11, tol)

def ee_lc1(hit: Bool, +lx: Bool, +ly: Bool, +x: Eg, +y: Eg, +sv: List<&2, List<&2, I.I>>, +e00: Bool, +e01: Bool, +e10: Bool, +e11: Bool, +tol: F64) -> Bool:
  match hit:
    case True{}: True{}
    case False{}: ee_lc2(ln_circ_one(ly, y, x, sv, tol), lx, ly, x, y, e00, e01, e10, e11, tol)

def ee_extra(done: Bool, +x: Eg, +y: Eg, +e00: Bool, +e01: Bool, +e10: Bool, +e11: Bool, +tol: F64) -> Bool:
  match done:
    case True{}: True{}
    case False{}:
      +lx = is_ln(eg_g(x))
      +ly = is_ln(eg_g(y))
      +sv = sh_pt(Bool.or(e00, e01), eg_pa(x), sh_pt(Bool.or(e10, e11), eg_pb(x), []))
      ee_lc1(ln_circ_one(lx, x, y, sv, tol), lx, ly, x, y, sv, e00, e01, e10, e11, tol)

def sh_clear_bx(+w: G.SpiralHelix, +lo: F64, +hi: F64, +bx: List<&2, I.I>) -> Bool:
  G.Sh{+o, +u, +v, +a, +r0, +kr, +z0, +kz} = w
  +ra = F64.add(r0, F64.mul(kr, lo))
  +rb = F64.add(r0, F64.mul(kr, hi))
  +za = F64.add(z0, F64.mul(kz, lo))
  +zb = F64.add(z0, F64.mul(kz, hi))
  +dv = X.vsub(bx, M.p3(o))
  +ui = X.vdot(dv, M.d3(u))
  +vi = X.vdot(dv, M.d3(v))
  +zi = X.vdot(dv, M.d3(a))
  +eps = {1.0e-7f64 : F64}
  +zout = Bool.or(F64.is_lt(I.i_hi(zi), F64.sub(F64.min(za, zb), eps)), F64.is_lt(F64.add(F64.max(za, zb), eps), I.i_lo(zi)))
  +r2 = I.iadd(I.isq(ui), I.isq(vi))
  +ri = I.isqrt(I.I{F64.max(0.0f64, I.i_lo(r2)), F64.max(0.0f64, I.i_hi(r2))})
  +rout = Bool.or(F64.is_lt(I.i_hi(ri), F64.sub(F64.min(ra, rb), eps)), F64.is_lt(F64.add(F64.max(ra, rb), eps), I.i_lo(ri)))
  Bool.or(zout, rout)

def sh_same_ax(+wa: G.SpiralHelix, +wb: G.SpiralHelix) -> Bool:
  G.Sh{+oa, ua, va, +aa, ra, kra, za, kza} = wa
  G.Sh{+ob, ub, vb, +ab, rb, krb, zb, kzb} = wb
  +c1 = KS.dlen(KS.cross(aa, ab))
  +c2 = KS.dlen(KS.cross(KS.psub(ob, oa), aa))
  Bool.and(F64.is_lt(c1, 1.0e-6f64), F64.is_lt(c2, 1.0e-6f64))

def sh_ee_chk(skip: Bool, +w: G.SpiralHelix, +d: G.Dom, +bx: List<&2, I.I>, +ia: Nat, +ib: Nat) -> List<&2, SO.Fi>:
  match skip:
    case True{}: []
    case False{}: Bool.pick(List<&2, SO.Fi>, sh_clear_bx(w, G.dom_lo(d), G.dom_hi(d), bx), [], fi1("edge-cross", ia, ib))

def sh_ee_m(ma: Maybe<&2, G.SpiralHelix>, mb: Maybe<&2, G.SpiralHelix>, +da: G.Dom, +db: G.Dom, +xa: Eg, +xb: Eg, +ia: Nat, +ib: Nat) -> List<&2, SO.Fi>:
  match ma:
    case Some{+wa}:
      match mb:
        case Some{+wb}:
          sh_ee_chk(Bool.or(sh_same_ax(wa, wb), X.vdisj(eg_bx(xa), eg_bx(xb))), wa, da, eg_bx(xb), ia, ib)
        case None{}:
          sh_ee_chk(X.vdisj(eg_bx(xa), eg_bx(xb)), wa, da, eg_bx(xb), ia, ib)
    case None{}:
      match mb:
        case Some{+wb}:
          sh_ee_chk(X.vdisj(eg_bx(xa), eg_bx(xb)), wb, db, eg_bx(xa), ia, ib)
        case None{}: []

def sh_ee_g(+ga: G.GVal, +gb: G.GVal, +da: G.Dom, +db: G.Dom, +xa: Eg, +xb: Eg, +ia: Nat, +ib: Nat) -> List<&2, SO.Fi>:
  sh_ee_m(gv_sh(ga), gv_sh(gb), da, db, xa, xb, ia, ib)

def ee_std(+x: Eg, +y: Eg, +ia: Nat, +ib: Nat, +tol: F64, +cross: Bool,
    +sfs: B.Tb<&2, List<&2, SO.Fd>>, +sbx: B.Tb<&2, List<&2, I.I>>) -> List<&2, SO.Fi>:
  +e00 = vq(eg_a(x), eg_a(y), eg_pa(x), eg_pa(y))
  +e01 = vq(eg_a(x), eg_b(y), eg_pa(x), eg_pb(y))
  +e10 = vq(eg_b(x), eg_a(y), eg_pb(x), eg_pa(y))
  +e11 = vq(eg_b(x), eg_b(y), eg_pb(x), eg_pb(y))
  +ap0 = ln_apart(is_ln(eg_g(x)), is_ln(eg_g(y)), e00, e01, e10, e11, x, y, tol)
  ee_fin(ee_extra(ap0, x, y, e00, e01, e10, e11, tol), x, y, ia, ib, tol, cross, sfs, sbx, e00, e01, e10, e11)

def ee_sh(has_sh: Bool, +x: Eg, +y: Eg, +ia: Nat, +ib: Nat, +tol: F64, +cross: Bool,
    +sfs: B.Tb<&2, List<&2, SO.Fd>>, +sbx: B.Tb<&2, List<&2, I.I>>) -> List<&2, SO.Fi>:
  match has_sh:
    case True{}: sh_ee_g(eg_g(x), eg_g(y), eg_d(x), eg_d(y), x, y, ia, ib)
    case False{}: ee_std(x, y, ia, ib, tol, cross, sfs, sbx)

def ee(+x: Eg, +y: Eg, +ia: Nat, +ib: Nat, +tol: F64, +cross: Bool,
    +sfs: B.Tb<&2, List<&2, SO.Fd>>, +sbx: B.Tb<&2, List<&2, I.I>>) -> List<&2, SO.Fi>:
  ee_sh(Bool.or(U64.is_eq(eg_u(x), 3u64), U64.is_eq(eg_u(y), 3u64)), x, y, ia, ib, tol, cross, sfs, sbx)

def m_code(+m: U64, +bad: String, +a: Nat, +b: Nat) -> List<&2, SO.Fi>:
  Bool.pick(List<&2, SO.Fi>, U64.is_eq(m, 0u64), [], fi1(Bool.pick(String, U64.is_eq(m, 1u64), bad, "edge-face-uncertain"), a, b))

def m_code_x(+m: U64, +bad: String, +a: Nat, +b: Nat) -> List<&2, SO.Fi>:
  Bool.pick(List<&2, SO.Fi>, U64.is_eq(m, 0u64), [], fi1(bad, a, b))

def ef_ov(+m: U64, +badx: String, +bad: String, +cross: Bool, +a: Nat, +b: Nat) -> List<&2, SO.Fi>:
  match cross:
    case True{}: m_code_x(m, badx, a, b)
    case False{}: m_code(m, bad, a, b)

def ef_pt(near: Bool, +fd: SO.Fd, +p: List<&2, I.I>, +bad1: String, +bad2: String, +a: Nat, +b: Nat) -> List<&2, SO.Fi>:
  match near:
    case True{}: []
    case False{}:
      +m = Mm.member(SO.fd_fc(fd), p, SO.fd_im(fd))
      Bool.pick(List<&2, SO.Fi>, U64.is_eq(m, 0u64), [],
        fi1(Bool.pick(String, U64.is_eq(m, 1u64), bad1, bad2), a, b))

def ov_pt(+c: R.Cv, +s: I.I, +lo: F64, +hi: F64) -> List<&2, I.I>:
  R.cv_box(c, I.ipt(I.imid(I.idiv(I.isub(I.ipt(I.imid(s)), I.ipt(lo)), I.isub(I.ipt(hi), I.ipt(lo))))))

def ef_end(+ofds: List<&2, SO.Fd>, +bb: List<&2, I.I>, +q: List<&2, I.I>) -> U64:
  SO.classify_in(ofds, bb, bx_pt(q))

def ef_mode(+ofds: List<&2, SO.Fd>, +pa0: List<&2, I.I>, +pa1: List<&2, I.I>, +cross: Bool) -> U64:
  match cross:
    case False{}: 0u64
    case True{}:
      +bb = SO.bbox(ofds, [])
      ef_mode_go(ef_end(ofds, bb, pa0), ef_end(ofds, bb, pa1))

def ef_bad2(+mode: U64) -> String:
  Bool.pick(String, U64.is_eq(mode, 1u64), "edge-face-penetration",
    Bool.pick(String, U64.is_eq(mode, 2u64), "edge-face-uncertain", "contact-edge-face"))

def ef_bad(+cross: Bool, +mode: U64, +base: String) -> String:
  match cross:
    case False{}: base
    case True{}: ef_bad2(mode)

def ef_tan(+ofds: List<&2, SO.Fd>, +bb: List<&2, I.I>, +c: R.Cv, +s: I.I, +lo: F64, +hi: F64) -> U64:
  +w = F64.sub(hi, lo)
  Bool.pick(U64, Bool.or(F64.is_le(hi, lo), F64.is_le(F64.div(w, 1024.0f64), X.iwid(s))), 2u64,
    ef_tan_go([F64.div(w, 16.0f64), F64.div(w, 64.0f64), F64.div(w, 256.0f64), F64.div(w, 1024.0f64)],
      ofds, bb, c, I.imid(s), lo, hi, 0u64))

def ef_tan_code(+t: U64) -> String:
  Bool.pick(String, U64.is_eq(t, 1u64), "edge-face-penetration",
    Bool.pick(String, U64.is_eq(t, 2u64), "edge-face-uncertain", "contact-edge-face"))

def ef_m1_in(+ofds: List<&2, SO.Fd>, +bb: List<&2, I.I>, +pa0: List<&2, I.I>, +pa1: List<&2, I.I>,
    +p: List<&2, I.I>, +tol: F64, +a: Nat, +b: Nat) -> List<&2, SO.Fi>:
  +c0 = ef_end(ofds, bb, pa0)
  +c1 = ef_end(ofds, bb, pa1)
  +kiss = Bool.or(
    Bool.and(Bool.and(U64.is_eq(c0, 1u64), U64.is_eq(c1, 3u64)), near_any([pa1], p, tol)),
    Bool.and(Bool.and(U64.is_eq(c0, 3u64), U64.is_eq(c1, 1u64)), near_any([pa0], p, tol)))
  Bool.pick(List<&2, SO.Fi>, kiss, fi1("contact-edge-face", a, b), fi1("edge-face-penetration", a, b))

def ef_m1(+cross: Bool, +mode: U64, +ofds: List<&2, SO.Fd>, +bb: List<&2, I.I>, +c: R.Cv, +s: I.I, +lo: F64,
    +hi: F64, +pa0: List<&2, I.I>, +pa1: List<&2, I.I>, +p: List<&2, I.I>, +tol: F64, +a: Nat,
    +b: Nat) -> List<&2, SO.Fi>:
  match cross:
    case False{}: fi1("edge-face-penetration", a, b)
    case True{}:
      match mode:
        case 1u64: ef_m1_in(ofds, bb, pa0, pa1, p, tol, a, b)
        case _: fi1(ef_tan_code(ef_tan(ofds, bb, c, s, lo, hi)), a, b)

def ef_thin_end(+s: I.I, +lo: F64, +hi: F64) -> Bool:
  Bool.and(F64.is_eq(I.i_lo(s), I.i_hi(s)),
    Bool.or(F64.is_eq(I.i_lo(s), lo), F64.is_eq(I.i_lo(s), hi)))

def hb_or(fin: Bool, +p: List<&2, I.I>, +c: R.Cv) -> List<&2, I.I>:
  match fin:
    case True{}: p
    case False{}: R.cv_hbox(c)

def ef_far_go(es: List<&2, Mm.Er>, ok: Bool, +p: List<&2, I.I>) -> Bool:
  match es:
    case []: ok
    case e <> t:
      match ok:
        case False{}: False{}
        case True{}: ef_far_go(t, X.vdisj(R.cv_box(Mm.er_c(e), I.I{0.0f64, 1.0f64}), p), p)

def ef_far(+fd: SO.Fd, +p: List<&2, I.I>) -> Bool:
  ef_far_go(Mm.fc_es(SO.fd_fc(fd)), True{}, p)

def ef_un2(+endhit: Bool, +far: Bool, +cross: Bool, +mode: U64, +a: Nat, +b: Nat) -> List<&2, SO.Fi>:
  Bool.pick(List<&2, SO.Fi>, Bool.and(endhit, far), [],
    fi1(Bool.pick(String, cross, ef_bad2(mode), "edge-face-uncertain"), a, b))

def ef_pt_x(near: Bool, +fd: SO.Fd, +p: List<&2, I.I>, +ofds: List<&2, SO.Fd>, +bb: List<&2, I.I>, +c: R.Cv,
    +s: I.I, +lo: F64, +hi: F64, +cross: Bool, +mode: U64, +pa0: List<&2, I.I>, +pa1: List<&2, I.I>,
    +tol: F64, +a: Nat, +b: Nat) -> List<&2, SO.Fi>:
  match near:
    case True{}: []
    case False{}:
      +m = Mm.member(SO.fd_fc(fd), p, SO.fd_im(fd))
      Bool.pick(List<&2, SO.Fi>, U64.is_eq(m, 0u64), [],
        Bool.pick(List<&2, SO.Fi>, U64.is_eq(m, 1u64), ef_m1(cross, mode, ofds, bb, c, s, lo, hi, pa0, pa1, p,
          tol, a, b),
          ef_un2(ef_thin_end(s, lo, hi), ef_far(fd, p), cross, mode, a, b)))

def ef_hit(h: S.Hit, +fd: SO.Fd, +c: R.Cv, +lo: F64, +hi: F64, +sv: List<&2, List<&2, I.I>>, +tol: F64, +a: Nat, +b: Nat, +cross: Bool, +mode: U64, +ofds: List<&2, SO.Fd>,
    +bb: List<&2, I.I>, +pa0: List<&2, I.I>, +pa1: List<&2, I.I>) -> List<&2, SO.Fi>:
  match h:
    case S.H_pt{s, t, +p, k}: ef_pt_x(near_any(sv, p, tol), fd, p, ofds, bb, c, s, lo, hi, cross, mode, pa0, pa1,
      tol, a, b)
    case S.H_un{s, t, +p}:
      +q = hb_or(X.vfin(p), p, c)
      ef_pt(near_any(sv, q, tol), fd, q, "edge-face-uncertain",
        Bool.pick(String, cross, ef_bad2(mode), "edge-face-uncertain"), a, b)
    case S.H_ov{+s, t}: ef_ov(Mm.member(SO.fd_fc(fd), ov_pt(c, s, lo, hi), SO.fd_im(fd)),
      ef_bad(cross, mode, "edge-face-overlap"), "edge-face-overlap", cross, a, b)
    case S.H_no{w}: fi1("edge-face-unsupported", a, b)

def ef_hits(hs: List<&2, S.Hit>, +fd: SO.Fd, +c: R.Cv, +lo: F64, +hi: F64, +sv: List<&2, List<&2, I.I>>, +tol: F64, +a: Nat, +b: Nat, +cross: Bool, +mode: U64, +ofds: List<&2, SO.Fd>,
    +bb: List<&2, I.I>, +pa0: List<&2, I.I>, +pa1: List<&2, I.I>) -> List<&2, SO.Fi>:
  match hs:
    case []: []
    case h <> t: List.append(&2, SO.Fi, ef_hit(h, fd, c, lo, hi, sv, tol, a, b, cross, mode, ofds, bb, pa0, pa1),
      ef_hits(t, fd, c, lo, hi, sv, tol, a, b, cross, mode, ofds, bb, pa0, pa1))

def mid_ov(+fd: SO.Fd, +c: R.Cv, +a: Nat, +b: Nat, +cross: Bool, +mode: U64) -> List<&2, SO.Fi>:
  ef_ov(Mm.member(SO.fd_fc(fd), R.cv_box(c, I.ipt(0.5f64)), SO.fd_im(fd)),
    ef_bad(cross, mode, "edge-face-overlap"), "edge-face-overlap", cross, a, b)

def any_co_zz(fs: List<&2, Nat>, zz: Bool, +tf: B.Tb<&2, Fg>, +g: G.GVal) -> Bool:
  match fs:
    case []: zz
    case h <> t:
      match zz:
        case True{}: True{}
        case False{}: any_co_zz(t, S.coincide(SO.fd_g(fg_fd(B.tb_get(Fg, tf, U32.from_nat(h)))), g), tf, g)

def any_co(fs: List<&2, Nat>, +tf: B.Tb<&2, Fg>, +g: G.GVal) -> Bool:
  any_co_zz(fs, False{}, tf, g)

def ef_hits_go(+hs: List<&2, S.Hit>, +fd: SO.Fd, +c: R.Cv, +lo: F64, +hi: F64,
    +sv: List<&2, List<&2, I.I>>, +tol: F64, +a: Nat, +b: Nat, +cross: Bool, +ofds: List<&2, SO.Fd>,
    +pa0: List<&2, I.I>, +pa1: List<&2, I.I>) -> List<&2, SO.Fi>:
  match hs:
    case []: []
    case _ <> _:
      first(ef_hits(hs, fd, c, lo, hi, sv, tol, a, b, cross, ef_mode(ofds, pa0, pa1, cross), ofds,
        SO.bbox(ofds, []), pa0, pa1))

def ef_cs(on: Bool, +x: Eg, +fd: SO.Fd, +vs: List<&2, Nat>, +ie: Nat, +jf: Nat, +tol: F64, +cross: Bool,
    +ofds: List<&2, SO.Fd>) -> List<&2, SO.Fi>:
  match on:
    case True{}: mid_ov(fd, eg_c_of(x), ie, jf, cross, ef_mode(ofds, eg_pa(x), eg_pb(x), cross))
    case False{}:
      Eg{g, +d, +a0, +a1, +pa0, +pa1, +c, bx, u, so} = x
      +sv = sh_pt(has(vs, a0), pa0, sh_pt(has(vs, a1), pa1, []))
      ef_hits_go(SO.hits_any(SO.g1(g), d, SO.fd_g(fd), SO.fd_im(fd)), fd, c, S.dlo(d), S.dhi(d), sv, tol, ie, jf,
        cross, ofds, pa0, pa1)

def side_k(+a: List<&2, I.I>, +b: List<&2, I.I>, +m: List<&2, I.I>, +k: Nat, +tol: F64) -> Bool:
  +w = X.vn(m, k)
  +thin = F64.is_le(F64.sub(I.i_hi(w), I.i_lo(w)), F64.mul(2.0f64, tol))
  +ab = Bool.and(F64.is_lt(I.i_lo(X.vn(a, k)), I.i_lo(w)), F64.is_lt(I.i_hi(w), I.i_hi(X.vn(b, k))))
  +ba = Bool.and(F64.is_lt(I.i_lo(X.vn(b, k)), I.i_lo(w)), F64.is_lt(I.i_hi(w), I.i_hi(X.vn(a, k))))
  Bool.and(thin, Bool.or(ab, ba))

def near_c(+x: I.I, +c: F64, +tol: F64) -> Bool:
  Bool.and(F64.is_le(F64.sub(c, tol), I.i_lo(x)), F64.is_le(I.i_hi(x), F64.add(c, tol)))

def trans(s: M.Im, +k: Nat, +c: F64, +tol: F64) -> Bool:
  match s:
    case M.M_pl{o, +n}: Bool.not(Nat.is_eq(SO.axis_k(n), k))
    case M.M_cy{+o, +a, r}:
      +ak = SO.axis_k(a)
      Bool.and(Nat.is_lt(ak, 3n), Bool.or(Nat.is_eq(ak, k), near_c(X.vn(o, k), c, tol)))
    case M.M_to{+o, +a, +bigr, +r}:
      +ak = SO.axis_k(a)
      Bool.and(Bool.and(Nat.is_lt(ak, 3n), Bool.not(Nat.is_eq(ak, k))), Bool.and(near_c(X.vn(o, k), c, tol), F64.is_lt(I.i_hi(r), I.i_lo(bigr))))
    case M.M_sp{+o, r}: near_c(X.vn(o, k), c, tol)
    case _: False{}

def pk(+p: V.Point, +k: Nat) -> F64:
  Bool.pick(F64, Nat.is_eq(k, 0n), V.pt_x(p), Bool.pick(F64, Nat.is_eq(k, 1n), V.pt_y(p), V.pt_z(p)))

def le_r(+a: F64, +b: F64) -> Bool:
  F64.is_le(a, F64.add(b, F64.mul(1.0e-12f64, F64.add(1.0f64, F64.abs(b)))))

def up_go_zz(xs: List<&2, F64>, zz: Bool, +p: F64, +up: Bool) -> Bool:
  match xs:
    case []: zz
    case +x <> t:
      match zz:
        case False{}: False{}
        case True{}: up_go_zz(t, Bool.pick(Bool, up, le_r(p, x), le_r(x, p)), x, up)

def up_go(xs: List<&2, F64>, +p: F64, +up: Bool) -> Bool:
  up_go_zz(xs, True{}, p, up)

def mono(xs: List<&2, F64>) -> Bool:
  match xs:
    case []: True{}
    case +x <> +t: Bool.or(up_go(t, x, True{}), up_go(t, x, False{}))

def mono_g(g: G.GVal, +k: Nat) -> Bool:
  match g:
    case G.GV_ln{w}: True{}
    case G.GV_bz{w}:
      G.Bz{+a, +b, +c, +d} = w
      mono([pk(a, k), pk(b, k), pk(c, k), pk(d, k)])
    case G.GV_rq{w}:
      G.Rq{+a, +b, +c, w0, w1, w2} = w
      mono([pk(a, k), pk(b, k), pk(c, k)])
    case _: False{}

def one_side(+f: List<&2, I.I>, +m: List<&2, I.I>, +k: Nat, +tol: F64) -> Bool:
  +w = X.vn(m, k)
  +x = X.vn(f, k)
  +thin = F64.is_le(F64.sub(I.i_hi(w), I.i_lo(w)), F64.mul(2.0f64, tol))
  +t2 = F64.mul(2.0f64, tol)
  Bool.and(thin, Bool.or(Bool.and(F64.is_lt(I.i_lo(x), I.i_lo(w)), F64.is_le(I.i_hi(x), F64.add(I.i_hi(w), t2))),
    Bool.and(F64.is_lt(I.i_hi(w), I.i_hi(x)), F64.is_le(F64.sub(I.i_lo(w), t2), I.i_lo(x)))))

def in_slab(+e: List<&2, I.I>, +m: List<&2, I.I>, +k: Nat) -> Bool:
  +x = X.vn(e, k)
  +w = X.vn(m, k)
  Bool.and(F64.is_eq(I.i_lo(x), I.i_lo(w)), F64.is_eq(I.i_hi(x), I.i_hi(w)))

def sep_ek(+e: Eg, +fd: SO.Fd, +m: List<&2, I.I>, +k: Nat, +tol: F64) -> Bool:
  +c = F64.mul(0.5f64, F64.add(I.i_lo(X.vn(m, k)), I.i_hi(X.vn(m, k))))
  +cross = Bool.and(side_k(eg_bx(e), SO.fd_bx(fd), m, k, tol), mono_g(eg_g(e), k))
  +flat = Bool.and(in_slab(eg_bx(e), m, k), one_side(SO.fd_bx(fd), m, k, tol))
  Bool.and(Bool.or(cross, flat), trans(SO.fd_im(fd), k, c, tol))

def sep_e(+e: Eg, +fd: SO.Fd, +tol: F64) -> Bool:
  +m = X.vmeet(eg_bx(e), SO.fd_bx(fd))
  Bool.and(Nat.is_eq(List.length(&2, I.I, m), 3n), Bool.or(sep_ek(e, fd, m, 0n, tol), Bool.or(sep_ek(e, fd, m, 1n, tol), sep_ek(e, fd, m, 2n, tol))))

def tan_at(+o: V.Point, +u: V.Dir, +r1: F64, +sg: F64, +reach: F64, +sv: List<&2, List<&2, I.I>>) -> Bool:
  near_pt(sv, vadd3(o, u, F64.mul(sg, r1)), reach)

def in_bx(+b: List<&2, I.I>, +p: V.Point, +tol: F64) -> Bool:
  +x = X.vn(b, 0n)
  +y = X.vn(b, 1n)
  +z = X.vn(b, 2n)
  Bool.and(Bool.and(Bool.and(F64.is_le(F64.sub(I.i_lo(x), tol), V.pt_x(p)), F64.is_le(V.pt_x(p), F64.add(I.i_hi(x), tol))),
    Bool.and(F64.is_le(F64.sub(I.i_lo(y), tol), V.pt_y(p)), F64.is_le(V.pt_y(p), F64.add(I.i_hi(y), tol)))),
    Bool.and(F64.is_le(F64.sub(I.i_lo(z), tol), V.pt_z(p)), F64.is_le(V.pt_z(p), F64.add(I.i_hi(z), tol))))

def out_pt(+bf: List<&2, I.I>, +be: List<&2, I.I>, +p: V.Point, +tol: F64) -> Bool:
  Bool.not(Bool.and(in_bx(bf, p, tol), in_bx(be, p, tol)))

def cross_out(+o: V.Point, +n: V.Dir, +u: V.Dir, +dd: F64, +r1: F64, +rad: F64, +bf: List<&2, I.I>, +be: List<&2, I.I>, +tol: F64) -> Bool:
  +a = F64.div(F64.add(F64.mul(dd, dd), F64.sub(F64.mul(r1, r1), F64.mul(rad, rad))), F64.mul(2.0f64, dd))
  +hg = F64.sqrt(F64.sub(F64.mul(r1, r1), F64.mul(a, a)))
  +m = vadd3(o, u, a)
  +v = vcross3(n, u)
  +big = F64.add(tol, F64.mul(4.0f64, F64.sqrt(F64.mul(tol, F64.add(r1, rad)))))
  Bool.and(out_pt(bf, be, vadd3(m, v, hg), big), out_pt(bf, be, vadd3(m, v, F64.neg(hg)), big))

def cc_pair(+o: V.Point, +n: V.Dir, +r1: F64, +q: V.Point, +rad: F64, +sv: List<&2, List<&2, I.I>>, +bf: List<&2, I.I>, +be: List<&2, I.I>, +tol: F64) -> Bool:
  +dv = vsub3(q, o)
  +dd = vlen3(dv)
  +sum = F64.add(r1, rad)
  +dif = F64.abs(F64.sub(r1, rad))
  +reach = F64.add(tol, F64.mul(2.0f64, F64.sqrt(F64.mul(tol, sum))))
  +conc = F64.is_le(dd, tol)
  +apart = Bool.or(F64.is_lt(F64.add(sum, tol), dd), F64.is_lt(dd, F64.sub(dif, tol)))
  +u = vsc3(dv, F64.div(1.0f64, Bool.pick(F64, conc, 1.0f64, dd)))
  +ext = Bool.and(F64.is_le(F64.abs(F64.sub(dd, sum)), tol), tan_at(o, u, r1, 1.0f64, reach, sv))
  +inn = Bool.and(F64.is_le(F64.abs(F64.sub(dd, dif)), tol),
    tan_at(o, u, r1, Bool.pick(F64, F64.is_lt(rad, r1), 1.0f64, F64.neg(1.0f64)), reach, sv))
  +mid = Bool.and(Bool.and(F64.is_lt(F64.add(dif, tol), dd), F64.is_lt(dd, F64.sub(sum, tol))), cross_out(o, n, u, dd, r1, rad, bf, be, tol))
  Bool.pick(Bool, conc, F64.is_lt(tol, dif), Bool.or(Bool.or(apart, mid), Bool.or(ext, inn)))

def to_rads(+h: F64, +bigr: F64, +r: F64, +tol: F64) -> List<&2, F64>:
  +ah = F64.abs(h)
  +s = F64.sqrt(F64.sub(F64.mul(r, r), F64.mul(h, h)))
  Bool.pick(List<&2, F64>, F64.is_le(F64.abs(F64.sub(ah, r)), tol), [bigr],
    Bool.pick(List<&2, F64>, F64.is_lt(ah, F64.sub(r, tol)), [F64.sub(bigr, s), F64.add(bigr, s)], [F64.neg(1.0f64)]))

def cc_if(go: Bool, +o: V.Point, +n: V.Dir, +r1: F64, +q: V.Point, +x: F64, +sv: List<&2, List<&2, I.I>>, +bf: List<&2, I.I>, +be: List<&2, I.I>, +tol: F64) -> Bool:
  match go:
    case False{}: False{}
    case True{}: cc_pair(o, n, r1, q, x, sv, bf, be, tol)

def all_pairs(rs: List<&2, F64>, ok: Bool, +o: V.Point, +n: V.Dir, +r1: F64, +q: V.Point, +sv: List<&2, List<&2, I.I>>, +bf: List<&2, I.I>, +be: List<&2, I.I>, +tol: F64) -> Bool:
  match rs:
    case []: ok
    case +x <> t:
      match ok:
        case False{}: False{}
        case True{}: all_pairs(t, cc_if(F64.is_le(0.0f64, x), o, n, r1, q, x, sv, bf, be, tol), o, n, r1, q, sv, bf, be, tol)

def iw(+x: I.I) -> F64:
  F64.sub(I.i_hi(x), I.i_lo(x))

def tor_sec(par: Bool, clear: Bool, +h: F64, +bigr: F64, +rr: F64, +o: V.Point, +n: V.Dir, +r1: F64, +q: V.Point,
    +sv: List<&2, List<&2, I.I>>, +bf: List<&2, I.I>, +be: List<&2, I.I>, +t2: F64) -> Bool:
  match par:
    case False{}: False{}
    case True{}:
      match clear:
        case True{}: True{}
        case False{}: all_pairs(to_rads(h, bigr, rr, t2), True{}, o, n, r1, q, sv, bf, be, t2)

def out_or_near(out: Bool, +sv: List<&2, List<&2, I.I>>, +q: V.Point, +reach: F64) -> Bool:
  match out:
    case True{}: True{}
    case False{}: near_pt(sv, q, reach)

def pl_circ_tan(ist: Bool, +q: V.Point, +reach: F64, +sv: List<&2, List<&2, I.I>>, +bf: List<&2, I.I>, +be: List<&2, I.I>) -> Bool:
  match ist:
    case False{}: False{}
    case True{}: out_or_near(out_pt(bf, be, q, reach), sv, q, reach)

def pl_circ_far(far: Bool, +d0: F64, +ad0: F64, +amp: F64, +u0: V.Dir, +ul: F64, +o: V.Point, +r1: F64,
    +sv: List<&2, List<&2, I.I>>, +bf: List<&2, I.I>, +be: List<&2, I.I>, +tol: F64) -> Bool:
  match far:
    case True{}: True{}
    case False{}:
      +uu = vsc3(u0, F64.div(1.0f64, ul))
      +sg = Bool.pick(F64, F64.is_lt(d0, 0.0f64), 1.0f64, F64.neg(1.0f64))
      +q = vadd3(o, uu, F64.mul(sg, r1))
      +reach = F64.add(tol, F64.mul(2.0f64, F64.sqrt(F64.div(F64.mul(tol, r1), ul))))
      +ist = Bool.and(F64.is_lt(tol, amp), F64.is_le(F64.abs(F64.sub(ad0, amp)), tol))
      pl_circ_tan(ist, q, reach, sv, bf, be)

def pl_circ_par(par: Bool, +d0: F64, +u0: V.Dir, +ul: F64, +o: V.Point, +r1: F64,
    +sv: List<&2, List<&2, I.I>>, +bf: List<&2, I.I>, +be: List<&2, I.I>, +tol: F64) -> Bool:
  match par:
    case True{}: F64.is_lt(tol, F64.abs(d0))
    case False{}:
      +amp = F64.mul(r1, ul)
      +ad0 = F64.abs(d0)
      pl_circ_far(F64.is_lt(F64.add(amp, tol), ad0), d0, ad0, amp, u0, ul, o, r1, sv, bf, be, tol)

def pl_circ_sec(+op: V.Point, +np: V.Dir, +o: V.Point, +n: V.Dir, +r1: F64, +sv: List<&2, List<&2, I.I>>, +bf: List<&2, I.I>, +be: List<&2, I.I>, +tol: F64) -> Bool:
  +u0 = vsum3(np, vsc3(n, F64.neg(vdot3(np, n))))
  +ul = vlen3(u0)
  +d0 = vdot3(vsub3(o, op), np)
  pl_circ_par(F64.is_le(ul, 1.0e-6f64), d0, u0, ul, o, r1, sv, bf, be, tol)

def sec_ok(s: M.Im, +o: V.Point, +n: V.Dir, +r1: F64, +sv: List<&2, List<&2, I.I>>, +bf: List<&2, I.I>, +be: List<&2, I.I>, +tol: F64) -> Bool:
  match s:
    case M.M_to{+c, +a, +bigr, +r}:
      +cp = SO.pt_of(c)
      +h = vdot3(n, vsub3(cp, o))
      +q = vadd3(cp, n, F64.neg(h))
      +t2 = F64.add(tol, F64.add(iw(bigr), iw(r)))
      +rr = I.imid(r)
      tor_sec(ax_par(a, n), F64.is_lt(F64.add(rr, t2), F64.abs(h)), h, I.imid(bigr), rr, o, n, r1, q, sv, bf, be, t2)
    case M.M_cy{+c, +a, +r}:
      +cp = SO.pt_of(c)
      +q = vadd3(cp, n, F64.neg(vdot3(n, vsub3(cp, o))))
      +t2 = F64.add(tol, iw(r))
      cc_if(ax_par(a, n), o, n, r1, q, I.imid(r), sv, bf, be, t2)
    case M.M_pl{+op, +np}:
      pl_circ_sec(SO.pt_of(op), vunit3(SO.dr_of(np)), o, n, r1, sv, bf, be, tol)
    case _: False{}

def circ_tan_go(+cc: CC, +fd: SO.Fd, +sv: List<&2, List<&2, I.I>>, +be: List<&2, I.I>, +tol: F64) -> Bool:
  CC{+ok, +o, +n, +r} = cc
  Bool.and(ok, sec_ok(SO.fd_im(fd), o, n, r, sv, SO.fd_bx(fd), be, tol))

def ln_tor_perp(+p: V.Point, +vu: V.Dir, +cp: V.Point, +au: V.Dir, +br: F64, +rr: F64, +t2: F64,
    +sv: List<&2, List<&2, I.I>>, +bf: List<&2, I.I>, +be: List<&2, I.I>) -> Bool:
  +w0 = vsub3(p, cp)
  +hl = vdot3(w0, au)
  +w = vsum3(w0, vsc3(au, F64.neg(hl)))
  +wv = vdot3(w, vu)
  +disc = F64.add(F64.sub(F64.mul(wv, wv), vdot3(w, w)), F64.mul(br, br))
  +sq = F64.sqrt(F64.max(0.0f64, disc))
  +s = F64.sqrt(F64.mul(2.0f64, F64.mul(rr, t2)))
  +reach = F64.add(t2, F64.div(F64.mul(2.0f64, F64.mul(s, br)), F64.max(sq, s)))
  +q1 = vadd3(p, vu, F64.sub(F64.neg(wv), sq))
  +q2 = vadd3(p, vu, F64.add(F64.neg(wv), sq))
  +apart = F64.is_lt(F64.add(rr, t2), F64.abs(hl))
  +tanp = F64.is_le(F64.abs(F64.sub(F64.abs(hl), rr)), t2)
  +miss = F64.is_lt(disc, F64.neg(F64.mul(F64.mul(2.0f64, br), F64.add(t2, s))))
  +ok1 = Bool.or(near_pt(sv, q1, reach), out_pt(bf, be, q1, reach))
  +ok2 = Bool.or(near_pt(sv, q2, reach), out_pt(bf, be, q2, reach))
  Bool.or(apart, Bool.and(tanp, Bool.or(miss, Bool.and(ok1, ok2))))

def ln_cyl_tan(ist: Bool, +q: V.Point, +reach: F64, +sv: List<&2, List<&2, I.I>>, +bf: List<&2, I.I>, +be: List<&2, I.I>) -> Bool:
  match ist:
    case False{}: False{}
    case True{}: out_or_near(out_pt(bf, be, q, reach), sv, q, reach)

def ln_cyl_far(far: Bool, +dp: F64, +p: V.Point, +vu: V.Dir, +wu: F64, +ul: F64, +rr: F64, +t2: F64,
    +sv: List<&2, List<&2, I.I>>, +bf: List<&2, I.I>, +be: List<&2, I.I>) -> Bool:
  match far:
    case True{}: True{}
    case False{}:
      +q = vadd3(p, vu, F64.div(F64.neg(wu), ul))
      +reach = F64.add(t2, F64.div(F64.mul(2.0f64, F64.sqrt(F64.mul(t2, rr))), ul))
      ln_cyl_tan(F64.is_le(F64.abs(F64.sub(dp, rr)), t2), q, reach, sv, bf, be)

def ln_cyl_nonpar(ok: Bool, +p: V.Point, +vu: V.Dir, +w: V.Dir, +u0: V.Dir, +ul: F64, +rr: F64, +t2: F64,
    +sv: List<&2, List<&2, I.I>>, +bf: List<&2, I.I>, +be: List<&2, I.I>) -> Bool:
  match ok:
    case False{}: False{}
    case True{}:
      +uu = vsc3(u0, F64.div(1.0f64, ul))
      +wu = vdot3(w, uu)
      +dp = vlen3(vsum3(w, vsc3(uu, F64.neg(wu))))
      ln_cyl_far(F64.is_lt(F64.add(rr, t2), dp), dp, p, vu, wu, ul, rr, t2, sv, bf, be)

def ln_cyl_par(par: Bool, +p: V.Point, +vu: V.Dir, +au: V.Dir, +w: V.Dir, +dd: F64, +rr: F64, +t2: F64,
    +sv: List<&2, List<&2, I.I>>, +bf: List<&2, I.I>, +be: List<&2, I.I>) -> Bool:
  match par:
    case True{}: Bool.or(F64.is_lt(F64.add(rr, t2), dd), F64.is_lt(dd, F64.sub(rr, t2)))
    case False{}:
      +u0 = vsum3(vu, vsc3(au, F64.neg(vdot3(vu, au))))
      +ul = vlen3(u0)
      ln_cyl_nonpar(F64.is_lt(1.0e-6f64, ul), p, vu, w, u0, ul, rr, t2, sv, bf, be)

def ln_sec(s: M.Im, +p: V.Point, +v: V.Dir, +sv: List<&2, List<&2, I.I>>, +bf: List<&2, I.I>, +be: List<&2, I.I>, +tol: F64) -> Bool:
  match s:
    case M.M_to{+c, +a, +bigr, +r}:
      +cp = SO.pt_of(c)
      +au = vunit3(SO.dr_of(a))
      +w = vsub3(p, cp)
      +dd = vlen3(vsum3(w, vsc3(au, F64.neg(vdot3(w, au)))))
      +t2 = F64.add(tol, F64.add(iw(bigr), iw(r)))
      +rr = I.imid(r)
      +br = I.imid(bigr)
      +reach = F64.add(t2, F64.mul(2.0f64, F64.sqrt(F64.mul(t2, rr))))
      +q = vadd3(p, au, F64.neg(vdot3(w, au)))
      +apart = Bool.or(F64.is_lt(F64.add(F64.add(br, rr), t2), dd), F64.is_lt(dd, F64.sub(F64.sub(br, rr), t2)))
      +touch = Bool.or(F64.is_le(F64.abs(F64.sub(dd, F64.add(br, rr))), t2), F64.is_le(F64.abs(F64.sub(dd, F64.sub(br, rr))), t2))
      +perp = F64.is_le(F64.abs(vdot3(vunit3(v), au)), 1.0e-12f64)
      Bool.or(Bool.and(ax_par(a, vunit3(v)), Bool.or(apart, Bool.and(touch, near_pt(sv, q, reach)))),
        Bool.and(perp, ln_tor_perp(p, vunit3(v), cp, au, br, rr, t2, sv, bf, be)))
    case M.M_cy{+c, +a, +r}:
      +vu = vunit3(v)
      +au = vunit3(SO.dr_of(a))
      +w0 = vsub3(p, SO.pt_of(c))
      +w = vsum3(w0, vsc3(au, F64.neg(vdot3(w0, au))))
      +dd = vlen3(w)
      +rr = I.imid(r)
      +t2 = F64.add(tol, iw(r))
      ln_cyl_par(ax_par(a, vu), p, vu, au, w, dd, rr, t2, sv, bf, be)
    case _: False{}

def emb_pd(+p: V.Point, +o: V.Point, +n: V.Dir) -> F64:
  vdot3(vsub3(p, o), n)

def emb_on4(+a: V.Point, +b: V.Point, +c: V.Point, +d: V.Point, +o: V.Point, +n: V.Dir, +tol: F64) -> Bool:
  Bool.and(F64.is_le(F64.abs(emb_pd(a, o, n)), tol),
    Bool.and(F64.is_le(F64.abs(emb_pd(b, o, n)), tol),
      Bool.and(F64.is_le(F64.abs(emb_pd(c, o, n)), tol), F64.is_le(F64.abs(emb_pd(d, o, n)), tol))))

def emb_ge4(+a: V.Point, +b: V.Point, +c: V.Point, +d: V.Point, +o: V.Point, +n: V.Dir, +lim: F64) -> Bool:
  Bool.and(F64.is_le(lim, emb_pd(a, o, n)),
    Bool.and(F64.is_le(lim, emb_pd(b, o, n)),
      Bool.and(F64.is_le(lim, emb_pd(c, o, n)), F64.is_le(lim, emb_pd(d, o, n)))))

def emb_le4(+a: V.Point, +b: V.Point, +c: V.Point, +d: V.Point, +o: V.Point, +n: V.Dir, +lim: F64) -> Bool:
  Bool.and(F64.is_le(emb_pd(a, o, n), lim),
    Bool.and(F64.is_le(emb_pd(b, o, n), lim),
      Bool.and(F64.is_le(emb_pd(c, o, n), lim), F64.is_le(emb_pd(d, o, n), lim))))

def emb_gt4(+a: V.Point, +b: V.Point, +c: V.Point, +d: V.Point, +o: V.Point, +n: V.Dir, +lim: F64) -> Bool:
  Bool.and(F64.is_lt(lim, emb_pd(a, o, n)),
    Bool.and(F64.is_lt(lim, emb_pd(b, o, n)),
      Bool.and(F64.is_lt(lim, emb_pd(c, o, n)), F64.is_lt(lim, emb_pd(d, o, n)))))

def emb_lt4(+a: V.Point, +b: V.Point, +c: V.Point, +d: V.Point, +o: V.Point, +n: V.Dir, +lim: F64) -> Bool:
  Bool.and(F64.is_lt(emb_pd(a, o, n), lim),
    Bool.and(F64.is_lt(emb_pd(b, o, n), lim),
      Bool.and(F64.is_lt(emb_pd(c, o, n), lim), F64.is_lt(emb_pd(d, o, n), lim))))

def emb_lin4(+a: V.Point, +b: V.Point, +c: V.Point, +d: V.Point, +tol: F64) -> Bool:
  +v = vsub3(d, a)
  +vl = vlen3(v)
  +t = F64.mul(tol, vl)
  Bool.and(F64.is_lt(tol, vl),
    Bool.and(F64.is_le(vlen3(vcross3(vsub3(b, a), v)), t),
      F64.is_le(vlen3(vcross3(vsub3(c, a), v)), t)))

def emb_bp_side_ok(+b0: V.Point, +b1: V.Point, +b2: V.Point, +b3: V.Point,
    +a0: V.Point, +a1: V.Point, +a2: V.Point, +a3: V.Point,
    +c0: V.Point, +c1: V.Point, +c2: V.Point, +c3: V.Point,
    +d0: V.Point, +d1: V.Point, +d2: V.Point, +d3: V.Point,
    +o: V.Point, +n: V.Dir, +tol: F64, +tfar: F64) -> Bool:
  +on = emb_on4(b0, b1, b2, b3, o, n, tol)
  +nt = F64.neg(tol)
  +nf = F64.neg(tfar)
  +pos = Bool.and(emb_ge4(a0, a1, a2, a3, o, n, nt), Bool.and(emb_gt4(c0, c1, c2, c3, o, n, tfar), emb_gt4(d0, d1, d2, d3, o, n, tfar)))
  +neg = Bool.and(emb_le4(a0, a1, a2, a3, o, n, tol), Bool.and(emb_lt4(c0, c1, c2, c3, o, n, nf), emb_lt4(d0, d1, d2, d3, o, n, nf)))
  Bool.and(on, Bool.or(pos, neg))

def emb_bp_miss(miss: Bool, +pa: V.Point, +vu: V.Dir, +t: F64, +sv: List<&2, List<&2, I.I>>, +tol: F64) -> Bool:
  match miss:
    case True{}: True{}
    case False{}: near_pt(sv, vadd3(pa, vu, t), F64.mul(4.0f64, tol))

def emb_bp_cross(ok: Bool, +pa: V.Point, +vu: V.Dir, +dl: F64, +b0: V.Point, +eb: V.Dir, +n: V.Dir, +crl: F64,
    +sv: List<&2, List<&2, I.I>>, +tol: F64) -> Bool:
  match ok:
    case False{}: False{}
    case True{}:
      +dp = vsub3(b0, pa)
      +t = F64.div(vdot3(vcross3(dp, eb), n), crl)
      +s = F64.div(vdot3(vcross3(dp, vu), n), crl)
      +miss = Bool.or(Bool.or(F64.is_lt(t, F64.neg(tol)), F64.is_lt(F64.add(dl, tol), t)),
        Bool.or(F64.is_lt(s, F64.neg(1.0e-7f64)), F64.is_lt(F64.add(1.0f64, 1.0e-7f64), s)))
      emb_bp_miss(miss, pa, vu, t, sv, tol)

def emb_bp_par(sep: Bool, +pa: V.Point, +vu: V.Dir,
    +b0: V.Point, +b1: V.Point, +b2: V.Point, +b3: V.Point,
    +a0: V.Point, +a1: V.Point, +a2: V.Point, +a3: V.Point,
    +c0: V.Point, +c1: V.Point, +c2: V.Point, +c3: V.Point,
    +d0: V.Point, +d1: V.Point, +d2: V.Point, +d3: V.Point,
    +crp: V.Dir, +crpl: F64, +tol: F64, +tfar: F64) -> Bool:
  match sep:
    case False{}: False{}
    case True{}:
      +n = vsc3(crp, F64.div(1.0f64, crpl))
      +inpl = F64.is_le(F64.abs(vdot3(vu, n)), 1.0e-12f64)
      Bool.and(inpl, emb_bp_side_ok(b0, b1, b2, b3, a0, a1, a2, a3, c0, c1, c2, c3, d0, d1, d2, d3, b0, n, tol, tfar))

def emb_bp_try_np(nonpar: Bool, +pa: V.Point, +vu: V.Dir, +dl: F64, +eb: V.Dir, +el: F64, +cr: V.Dir, +crl: F64,
    +b0: V.Point, +b1: V.Point, +b2: V.Point, +b3: V.Point,
    +a0: V.Point, +a1: V.Point, +a2: V.Point, +a3: V.Point,
    +c0: V.Point, +c1: V.Point, +c2: V.Point, +c3: V.Point,
    +d0: V.Point, +d1: V.Point, +d2: V.Point, +d3: V.Point,
    +sv: List<&2, List<&2, I.I>>, +tol: F64, +tfar: F64) -> Bool:
  match nonpar:
    case True{}:
      +n = vsc3(cr, F64.div(1.0f64, crl))
      +onl = F64.is_le(F64.abs(emb_pd(pa, b0, n)), tol)
      +ok = Bool.and(onl, emb_bp_side_ok(b0, b1, b2, b3, a0, a1, a2, a3, c0, c1, c2, c3, d0, d1, d2, d3, b0, n, tol, tfar))
      emb_bp_cross(ok, pa, vu, dl, b0, eb, n, crl, sv, tol)
    case False{}:
      +crp = vcross3(vsub3(pa, b0), eb)
      +crpl = vlen3(crp)
      emb_bp_par(F64.is_lt(F64.mul(tol, el), crpl), pa, vu, b0, b1, b2, b3, a0, a1, a2, a3, c0, c1, c2, c3, d0, d1, d2, d3, crp, crpl, tol, tfar)

def emb_bp_opp_b(bout: Bool, +pa: V.Point, +sv: List<&2, List<&2, I.I>>, +tol: F64) -> Bool:
  match bout:
    case False{}: False{}
    case True{}: near_pt(sv, pa, F64.mul(4.0f64, tol))

def emb_bp_opp_a(aout: Bool, +da: F64, +db: F64, +pa: V.Point, +pb: V.Point, +sv: List<&2, List<&2, I.I>>, +tol: F64) -> Bool:
  match aout:
    case True{}: near_pt(sv, pb, F64.mul(4.0f64, tol))
    case False{}: emb_bp_opp_b(Bool.and(F64.is_lt(db, F64.neg(tol)), F64.is_le(F64.abs(da), tol)), pa, sv, tol)

def emb_bp_opp_both(both: Bool, +da: F64, +db: F64, +pa: V.Point, +pb: V.Point, +sv: List<&2, List<&2, I.I>>, +tol: F64) -> Bool:
  match both:
    case True{}: True{}
    case False{}: emb_bp_opp_a(Bool.and(F64.is_lt(da, F64.neg(tol)), F64.is_le(F64.abs(db), tol)), da, db, pa, pb, sv, tol)

def emb_bp_opp(ok: Bool, +pa: V.Point, +pb: V.Point, +b0: V.Point, +n: V.Dir, +pos: Bool,
    +sv: List<&2, List<&2, I.I>>, +tol: F64) -> Bool:
  match ok:
    case False{}: False{}
    case True{}:
      +da = Bool.pick(F64, pos, emb_pd(pa, b0, n), F64.neg(emb_pd(pa, b0, n)))
      +db = Bool.pick(F64, pos, emb_pd(pb, b0, n), F64.neg(emb_pd(pb, b0, n)))
      +nt = F64.neg(tol)
      emb_bp_opp_both(Bool.and(F64.is_lt(da, nt), F64.is_lt(db, nt)), da, db, pa, pb, sv, tol)

def emb_bp_tan_go(okn: Bool, +nr: V.Dir, +nl: F64, +pa: V.Point, +pb: V.Point,
    +b0: V.Point, +b1: V.Point, +b2: V.Point, +b3: V.Point,
    +a0: V.Point, +a1: V.Point, +a2: V.Point, +a3: V.Point,
    +c0: V.Point, +c1: V.Point, +c2: V.Point, +c3: V.Point,
    +d0: V.Point, +d1: V.Point, +d2: V.Point, +d3: V.Point,
    +sv: List<&2, List<&2, I.I>>, +tol: F64, +tfar: F64) -> Bool:
  match okn:
    case False{}: False{}
    case True{}:
      +n = vsc3(nr, F64.div(1.0f64, nl))
      +on = emb_on4(b0, b1, b2, b3, b0, n, tol)
      +nt = F64.neg(tol)
      +nf = F64.neg(tfar)
      +pos = Bool.and(emb_ge4(a0, a1, a2, a3, b0, n, nt), Bool.and(emb_gt4(c0, c1, c2, c3, b0, n, tfar), emb_gt4(d0, d1, d2, d3, b0, n, tfar)))
      +neg = Bool.and(emb_le4(a0, a1, a2, a3, b0, n, tol), Bool.and(emb_lt4(c0, c1, c2, c3, b0, n, nf), emb_lt4(d0, d1, d2, d3, b0, n, nf)))
      emb_bp_opp(Bool.and(on, Bool.or(pos, neg)), pa, pb, b0, n, pos, sv, tol)

def emb_bp_tan_opp(+pa: V.Point, +pb: V.Point,
    +b0: V.Point, +b1: V.Point, +b2: V.Point, +b3: V.Point,
    +a0: V.Point, +a1: V.Point, +a2: V.Point, +a3: V.Point,
    +c0: V.Point, +c1: V.Point, +c2: V.Point, +c3: V.Point,
    +d0: V.Point, +d1: V.Point, +d2: V.Point, +d3: V.Point,
    +sv: List<&2, List<&2, I.I>>, +tol: F64, +tfar: F64) -> Bool:
  +eb = vsub3(b3, b0)
  +n1 = vcross3(eb, vsub3(a0, b0))
  +n2 = vcross3(eb, vsub3(a3, b0))
  +nr = Bool.pick(V.Dir, F64.is_lt(vlen3(n1), vlen3(n2)), n2, n1)
  +nl = vlen3(nr)
  emb_bp_tan_go(F64.is_lt(1.0e-12f64, nl), nr, nl, pa, pb, b0, b1, b2, b3, a0, a1, a2, a3, c0, c1, c2, c3, d0, d1, d2, d3, sv, tol, tfar)

def emb_bp_side2(hit: Bool, +pa: V.Point, +pb: V.Point,
    +b0: V.Point, +b1: V.Point, +b2: V.Point, +b3: V.Point,
    +a0: V.Point, +a1: V.Point, +a2: V.Point, +a3: V.Point,
    +c0: V.Point, +c1: V.Point, +c2: V.Point, +c3: V.Point,
    +d0: V.Point, +d1: V.Point, +d2: V.Point, +d3: V.Point,
    +sv: List<&2, List<&2, I.I>>, +tol: F64, +tfar: F64) -> Bool:
  match hit:
    case True{}: True{}
    case False{}: emb_bp_tan_opp(pa, pb, b0, b1, b2, b3, a0, a1, a2, a3, c0, c1, c2, c3, d0, d1, d2, d3, sv, tol, tfar)

def emb_bp_side1(lin: Bool, +pa: V.Point, +pb: V.Point, +vu: V.Dir, +dl: F64,
    +b0: V.Point, +b1: V.Point, +b2: V.Point, +b3: V.Point,
    +a0: V.Point, +a1: V.Point, +a2: V.Point, +a3: V.Point,
    +c0: V.Point, +c1: V.Point, +c2: V.Point, +c3: V.Point,
    +d0: V.Point, +d1: V.Point, +d2: V.Point, +d3: V.Point,
    +sv: List<&2, List<&2, I.I>>, +tol: F64, +tfar: F64) -> Bool:
  match lin:
    case False{}: False{}
    case True{}:
      +eb = vsub3(b3, b0)
      +el = vlen3(eb)
      +cr = vcross3(vu, eb)
      +crl = vlen3(cr)
      +h = emb_bp_try_np(F64.is_lt(F64.mul(1.0e-12f64, el), crl), pa, vu, dl, eb, el, cr, crl, b0, b1, b2, b3, a0, a1, a2, a3, c0, c1, c2, c3, d0, d1, d2, d3, sv, tol, tfar)
      emb_bp_side2(h, pa, pb, b0, b1, b2, b3, a0, a1, a2, a3, c0, c1, c2, c3, d0, d1, d2, d3, sv, tol, tfar)

def emb_bp_side(+pa: V.Point, +pb: V.Point, +vu: V.Dir, +dl: F64,
    +b0: V.Point, +b1: V.Point, +b2: V.Point, +b3: V.Point,
    +a0: V.Point, +a1: V.Point, +a2: V.Point, +a3: V.Point,
    +c0: V.Point, +c1: V.Point, +c2: V.Point, +c3: V.Point,
    +d0: V.Point, +d1: V.Point, +d2: V.Point, +d3: V.Point,
    +sv: List<&2, List<&2, I.I>>, +tol: F64, +tfar: F64) -> Bool:
  emb_bp_side1(emb_lin4(b0, b1, b2, b3, tol), pa, pb, vu, dl, b0, b1, b2, b3, a0, a1, a2, a3, c0, c1, c2, c3, d0, d1, d2, d3, sv, tol, tfar)

def emb_bp_or(done: Bool, +pa: V.Point, +pb: V.Point, +vu: V.Dir, +dl: F64,
    +b0: V.Point, +b1: V.Point, +b2: V.Point, +b3: V.Point,
    +a0: V.Point, +a1: V.Point, +a2: V.Point, +a3: V.Point,
    +c0: V.Point, +c1: V.Point, +c2: V.Point, +c3: V.Point,
    +d0: V.Point, +d1: V.Point, +d2: V.Point, +d3: V.Point,
    +sv: List<&2, List<&2, I.I>>, +tol: F64, +tfar: F64) -> Bool:
  match done:
    case True{}: True{}
    case False{}: emb_bp_side(pa, pb, vu, dl, b0, b1, b2, b3, a0, a1, a2, a3, c0, c1, c2, c3, d0, d1, d2, d3, sv, tol, tfar)

def emb_bp_ln_w(+w: G.BezP, +pa: V.Point, +pb: V.Point, +vu: V.Dir, +dl: F64, +sv: List<&2, List<&2, I.I>>, +tol: F64) -> Bool:
  G.Bp{+p00, +p01, +p02, +p03, +p10, +p11, +p12, +p13, +p20, +p21, +p22, +p23, +p30, +p31, +p32, +p33} = w
  +sc = F64.add(1.0f64, BI.bp_span(w))
  +tb = F64.max(tol, F64.mul(1.0e-9f64, sc))
  +tf = F64.mul(1.0e-6f64, sc)
  +h0 = emb_bp_side(pa, pb, vu, dl, p00, p10, p20, p30, p01, p11, p21, p31, p02, p12, p22, p32, p03, p13, p23, p33, sv, tb, tf)
  +h1 = emb_bp_or(h0, pa, pb, vu, dl, p03, p13, p23, p33, p02, p12, p22, p32, p01, p11, p21, p31, p00, p10, p20, p30, sv, tb, tf)
  +h2 = emb_bp_or(h1, pa, pb, vu, dl, p00, p01, p02, p03, p10, p11, p12, p13, p20, p21, p22, p23, p30, p31, p32, p33, sv, tb, tf)
  emb_bp_or(h2, pa, pb, vu, dl, p30, p31, p32, p33, p20, p21, p22, p23, p10, p11, p12, p13, p00, p01, p02, p03, sv, tb, tf)

def emb_bp_ln_ok(ok: Bool, +w: G.BezP, +pa: V.Point, +pb: V.Point, +dv: V.Dir, +dl: F64, +sv: List<&2, List<&2, I.I>>, +tol: F64) -> Bool:
  match ok:
    case False{}: False{}
    case True{}: emb_bp_ln_w(w, pa, pb, vsc3(dv, F64.div(1.0f64, dl)), dl, sv, tol)

def emb_bp_ln(+w: G.BezP, +pa: V.Point, +pb: V.Point, +sv: List<&2, List<&2, I.I>>, +tol: F64) -> Bool:
  +dv = vsub3(pb, pa)
  +dl = vlen3(dv)
  emb_bp_ln_ok(F64.is_lt(tol, dl), w, pa, pb, dv, dl, sv, tol)

def bz_pl_end(ok: Bool, +pt: V.Point, +sv: List<&2, List<&2, I.I>>, +tol: F64) -> Bool:
  match ok:
    case False{}: False{}
    case True{}: near_pt(sv, pt, F64.mul(4.0f64, tol))

def bz_pl_e3(hit: Bool, +d0: F64, +d1: F64, +d2: F64, +d3: F64, +b3: V.Point, +sv: List<&2, List<&2, I.I>>, +tol: F64, +tf: F64) -> Bool:
  match hit:
    case True{}: True{}
    case False{}:
      +nt = F64.neg(tol)
      +nf = F64.neg(tf)
      +e3p = Bool.and(F64.is_le(F64.abs(d3), tol), Bool.and(F64.is_le(nt, d2), Bool.and(F64.is_lt(tf, d1), F64.is_lt(tf, d0))))
      +e3n = Bool.and(F64.is_le(F64.abs(d3), tol), Bool.and(F64.is_le(d2, tol), Bool.and(F64.is_lt(d1, nf), F64.is_lt(d0, nf))))
      bz_pl_end(Bool.or(e3p, e3n), b3, sv, tol)

def bz_pl_all(all: Bool, +d0: F64, +d1: F64, +d2: F64, +d3: F64, +b0: V.Point, +b3: V.Point, +sv: List<&2, List<&2, I.I>>, +tol: F64, +tf: F64) -> Bool:
  match all:
    case True{}: True{}
    case False{}:
      +nt = F64.neg(tol)
      +nf = F64.neg(tf)
      +e0p = Bool.and(F64.is_le(F64.abs(d0), tol), Bool.and(F64.is_le(nt, d1), Bool.and(F64.is_lt(tf, d2), F64.is_lt(tf, d3))))
      +e0n = Bool.and(F64.is_le(F64.abs(d0), tol), Bool.and(F64.is_le(d1, tol), Bool.and(F64.is_lt(d2, nf), F64.is_lt(d3, nf))))
      bz_pl_e3(bz_pl_end(Bool.or(e0p, e0n), b0, sv, tol), d0, d1, d2, d3, b3, sv, tol, tf)

def bz_pl_go(okn: Bool, +nr: V.Dir, +nl: F64, +b0: V.Point, +b1: V.Point, +b2: V.Point, +b3: V.Point, +o: V.Point, +sv: List<&2, List<&2, I.I>>, +tol: F64) -> Bool:
  match okn:
    case False{}: False{}
    case True{}:
      +n = vsc3(nr, F64.div(1.0f64, nl))
      +d0 = emb_pd(b0, o, n)
      +d1 = emb_pd(b1, o, n)
      +d2 = emb_pd(b2, o, n)
      +d3 = emb_pd(b3, o, n)
      +nt = F64.neg(tol)
      +tf = F64.mul(100.0f64, tol)
      +allp = Bool.and(F64.is_lt(tol, d0), Bool.and(F64.is_lt(tol, d1), Bool.and(F64.is_lt(tol, d2), F64.is_lt(tol, d3))))
      +alln = Bool.and(F64.is_lt(d0, nt), Bool.and(F64.is_lt(d1, nt), Bool.and(F64.is_lt(d2, nt), F64.is_lt(d3, nt))))
      bz_pl_all(Bool.or(allp, alln), d0, d1, d2, d3, b0, b3, sv, tol, tf)

def bz_pl_sep(+b: G.Bez3, +pl: G.Plane3, +sv: List<&2, List<&2, I.I>>, +tol: F64) -> Bool:
  G.Bz{+b0, +b1, +b2, +b3} = b
  G.Pl{+o, +u, +v} = pl
  +nr = vcross3(u, v)
  +nl = vlen3(nr)
  bz_pl_go(F64.is_lt(1.0e-12f64, nl), nr, nl, b0, b1, b2, b3, o, sv, tol)

def bp_ef_ln(isl: Bool, +w: G.BezP, +pa: V.Point, +pb: V.Point, +sv: List<&2, List<&2, I.I>>, +tol: F64) -> Bool:
  match isl:
    case True{}: emb_bp_ln(w, pa, pb, sv, tol)
    case False{}: False{}

def bp_ef_bz(ge: G.GVal, +pl: G.Plane3, +sv: List<&2, List<&2, I.I>>, +tol: F64) -> Bool:
  match ge:
    case G.GV_bz{b}: bz_pl_sep(b, pl, sv, tol)
    case _: False{}

def bp_ef_sep(gf: G.GVal, +ge: G.GVal, +pa: V.Point, +pb: V.Point, +sv: List<&2, List<&2, I.I>>, +tol: F64) -> Bool:
  match gf:
    case G.GV_bp{w}: bp_ef_ln(is_ln(ge), w, pa, pb, sv, tol)
    case G.GV_pl{pl}: bp_ef_bz(ge, pl, sv, tol)
    case _: False{}

def ln_bz_sec(isl: Bool, +p: V.Point, +v: V.Dir, +fd: SO.Fd, +sv: List<&2, List<&2, I.I>>, +be: List<&2, I.I>, +tol: F64) -> Bool:
  match isl:
    case False{}: False{}
    case True{}: ln_sec(SO.fd_im(fd), p, v, sv, SO.fd_bx(fd), be, tol)

def edge_tan_go(g: G.GVal, +fd: SO.Fd, +sv: List<&2, List<&2, I.I>>, +be: List<&2, I.I>, +tol: F64) -> Bool:
  match g:
    case G.GV_ln{w}:
      G.Ln{+p, +v} = w
      ln_sec(SO.fd_im(fd), p, v, sv, SO.fd_bx(fd), be, tol)
    case G.GV_bz{w}:
      G.Bz{+p0, +p1, +p2, +p3} = w
      ln_bz_sec(bz_is_ln(p0, p1, p2, p3), p0, vsub3(p3, p0), fd, sv, be, tol)
    case _: circ_tan_go(eg_circ(g, tol), fd, sv, be, tol)

def circ_tan_fb(hit: Bool, +x: Eg, +fd: SO.Fd, +sv: List<&2, List<&2, I.I>>, +tol: F64) -> Bool:
  match hit:
    case True{}: True{}
    case False{}: bp_ef_sep(SO.fd_g(fd), eg_g(x), bx_pt(eg_pa(x)), bx_pt(eg_pb(x)), sv, tol)

def in_pl(+p: V.Point, +q: V.Point, +n: V.Dir, +tol: F64) -> Bool:
  F64.is_le(F64.abs(emb_pd(p, q, n)), tol)

def flat_edge(g: G.GVal, +q: V.Point, +n: V.Dir, +tol: F64) -> Bool:
  match g:
    case G.GV_ln{w}:
      G.Ln{+p, +v} = w
      Bool.and(in_pl(p, q, n, tol), in_pl(vadd3(p, v, 1.0f64), q, n, tol))
    case G.GV_bz{w}:
      G.Bz{+a, +b, +c, +d} = w
      emb_on4(a, b, c, d, q, n, tol)
    case G.GV_rq{w}:
      G.Rq{+a, +b, +c, w0, w1, w2} = w
      Bool.and(in_pl(a, q, n, tol), Bool.and(in_pl(b, q, n, tol), in_pl(c, q, n, tol)))
    case G.GV_cc{w}:
      G.Cc{+o, +u, +v, +r} = w
      Bool.and(in_pl(o, q, n, tol), Bool.and(in_pl(vadd3(o, u, r), q, n, tol), in_pl(vadd3(o, v, r), q, n, tol)))
    case _: False{}

def hit_kept(h: S.Hit, +sv: List<&2, List<&2, I.I>>, +bf: List<&2, I.I>, +be: List<&2, I.I>, +r: F64) -> Bool:
  match h:
    case S.H_pt{s, u, +p, k}: out_or_near(out_pt(bf, be, bx_pt(p), r), sv, bx_pt(p), r)
    case _: False{}

def hits_kept(hs: List<&2, S.Hit>, ok: Bool, +sv: List<&2, List<&2, I.I>>, +bf: List<&2, I.I>, +be: List<&2, I.I>, +r: F64) -> Bool:
  match hs:
    case []: ok
    case +h <> +t: hits_kept(t, Bool.and(ok, hit_kept(h, sv, bf, be, r)), sv, bf, be, r)

def ruling(+f: KS.SF, +q: V.Point) -> V.Dir:
  Bool.pick(V.Dir, U64.is_eq(KS.sf_kind(f), KS.k_cone()), vunit3(vsub3(q, KS.sf_o(f))), KS.sf_a(f))

def ruled_at(flat: Bool, +x: Eg, +fd: SO.Fd, +f: KS.SF, +q: V.Point, +n: V.Dir, +sv: List<&2, List<&2, I.I>>, +tol: F64) -> Bool:
  match flat:
    case False{}: False{}
    case True{}:
      +l = ruling(f, q)
      hits_kept(SO.hits_any(eg_g(x), eg_d(x), G.GV_pl{G.Pl{q, l, n}}, M.im_plane(q, l, n)), True{}, sv, SO.fd_bx(fd), eg_bx(x), F64.mul(16.0f64, tol))

def ruled_vs(vs: List<&2, List<&2, I.I>>, hit: Bool, +x: Eg, +fd: SO.Fd, +f: KS.SF, +sv: List<&2, List<&2, I.I>>, +tol: F64) -> Bool:
  match vs:
    case []: hit
    case +v <> +t:
      match hit:
        case True{}: True{}
        case False{}:
          +q = bx_pt(v)
          +n = KS.sf_normal(f, q)
          ruled_vs(t, ruled_at(flat_edge(eg_g(x), q, n, tol), x, fd, f, q, n, sv, tol), x, fd, f, sv, tol)

def ruled_go(on: Bool, +x: Eg, +fd: SO.Fd, +sv: List<&2, List<&2, I.I>>, +tol: F64) -> Bool:
  match on:
    case False{}: False{}
    case True{}: ruled_vs(sv, False{}, x, fd, KS.sf_of(SO.fd_g(fd)), sv, tol)

def ruled_s(s: G.GVal) -> Bool:
  match s:
    case G.GV_cy{w}: True{}
    case G.GV_co{w}: True{}
    case _: False{}

def ruled_tan(hit: Bool, +x: Eg, +fd: SO.Fd, +sv: List<&2, List<&2, I.I>>, +tol: F64) -> Bool:
  match hit:
    case True{}: True{}
    case False{}: ruled_go(ruled_s(SO.fd_g(fd)), x, fd, sv, tol)

def circ_tan(+x: Eg, +fd: SO.Fd, +vs: List<&2, Nat>, +tol: F64) -> Bool:
  +sv = sh_pt(has(vs, eg_a(x)), eg_pa(x), sh_pt(has(vs, eg_b(x)), eg_pb(x), []))
  ruled_tan(circ_tan_fb(edge_tan_go(eg_g(x), fd, sv, eg_bx(x), tol), x, fd, sv, tol), x, fd, sv, tol)

def ef_sp(t: Bool, +x: Eg, +fd: SO.Fd, +f: Fg, +fe: List<&2, Nat>, +tf: B.Tb<&2, Fg>, +ie: Nat, +jf: Nat, +tol: F64,
    +cross: Bool, +ofds: List<&2, SO.Fd>) -> List<&2, SO.Fi>:
  match t:
    case True{}: []
    case False{}: ef_cs(any_co(fe, tf, SO.fd_g(fd)), x, fd, fg_vs(f), ie, jf, tol, cross, ofds)

def h2_ax(+v: List<&2, I.I>, +a: List<&2, I.I>) -> I.I:
  I.idiv(I.isq(X.vdot(v, a)), X.vdot(a, a))

def rho_ax(+v: List<&2, I.I>, +a: List<&2, I.I>) -> I.I:
  I.isqrt(I.isub(X.vdot(v, v), h2_ax(v, a)))

def imin(+a: I.I, +b: I.I) -> I.I:
  I.I{F64.min(I.i_lo(a), I.i_lo(b)), F64.min(I.i_hi(a), I.i_hi(b))}

def sd2(b: M.Im, +c: List<&2, I.I>) -> I.I:
  match b:
    case M.M_pl{+o, +n}: I.idiv(I.isq(X.vdot(X.vsub(c, o), n)), X.vdot(n, n))
    case M.M_cy{+o, +a, +r}: I.isq(I.isub(rho_ax(X.vsub(c, o), a), r))
    case M.M_co{+o, +a, +k}:
      +v = X.vsub(c, o)
      +h = I.idiv(X.vdot(v, a), I.isqrt(X.vdot(a, a)))
      +p = rho_ax(v, a)
      I.idiv(imin(I.isq(I.isub(p, I.imul(k, h))), I.isq(I.iadd(p, I.imul(k, h)))), I.iadd(I.ipt(1.0f64), I.isq(k)))
    case M.M_to{+o, +a, +bigr, +r}:
      +v = X.vsub(c, o)
      I.isq(I.isub(I.isqrt(I.iadd(I.isq(I.isub(rho_ax(v, a), bigr)), h2_ax(v, a))), r))
    case M.M_sp{+o, +r}: I.isq(I.isub(I.isqrt(X.vdot(X.vsub(c, o), X.vsub(c, o))), r))
    case M.M_no{}: I.I{0.0f64, F64.div(1.0f64, 0.0f64)}

def bx_i(+lo: F64, +hi: F64) -> I.I:
  +e = F64.mul(1.0e-12f64, F64.add(1.0f64, F64.max(F64.abs(lo), F64.abs(hi))))
  I.I{F64.sub(lo, e), F64.add(hi, e)}

def mn4(+a: F64, +b: F64, +c: F64, +d: F64) -> F64:
  F64.min(F64.min(F64.min(a, b), c), d)

def mx4(+a: F64, +b: F64, +c: F64, +d: F64) -> F64:
  F64.max(F64.max(F64.max(a, b), c), d)

def bp_box(+p: G.BezP) -> List<&2, I.I>:
  G.Bp{+p00, +p01, +p02, +p03, +p10, +p11, +p12, +p13, +p20, +p21, +p22, +p23, +p30, +p31, +p32, +p33} = p
  +x0 = mn4(mn4(V.pt_x(p00), V.pt_x(p01), V.pt_x(p02), V.pt_x(p03)), mn4(V.pt_x(p10), V.pt_x(p11), V.pt_x(p12), V.pt_x(p13)), mn4(V.pt_x(p20), V.pt_x(p21), V.pt_x(p22), V.pt_x(p23)), mn4(V.pt_x(p30), V.pt_x(p31), V.pt_x(p32), V.pt_x(p33)))
  +x1 = mx4(mx4(V.pt_x(p00), V.pt_x(p01), V.pt_x(p02), V.pt_x(p03)), mx4(V.pt_x(p10), V.pt_x(p11), V.pt_x(p12), V.pt_x(p13)), mx4(V.pt_x(p20), V.pt_x(p21), V.pt_x(p22), V.pt_x(p23)), mx4(V.pt_x(p30), V.pt_x(p31), V.pt_x(p32), V.pt_x(p33)))
  +y0 = mn4(mn4(V.pt_y(p00), V.pt_y(p01), V.pt_y(p02), V.pt_y(p03)), mn4(V.pt_y(p10), V.pt_y(p11), V.pt_y(p12), V.pt_y(p13)), mn4(V.pt_y(p20), V.pt_y(p21), V.pt_y(p22), V.pt_y(p23)), mn4(V.pt_y(p30), V.pt_y(p31), V.pt_y(p32), V.pt_y(p33)))
  +y1 = mx4(mx4(V.pt_y(p00), V.pt_y(p01), V.pt_y(p02), V.pt_y(p03)), mx4(V.pt_y(p10), V.pt_y(p11), V.pt_y(p12), V.pt_y(p13)), mx4(V.pt_y(p20), V.pt_y(p21), V.pt_y(p22), V.pt_y(p23)), mx4(V.pt_y(p30), V.pt_y(p31), V.pt_y(p32), V.pt_y(p33)))
  +z0 = mn4(mn4(V.pt_z(p00), V.pt_z(p01), V.pt_z(p02), V.pt_z(p03)), mn4(V.pt_z(p10), V.pt_z(p11), V.pt_z(p12), V.pt_z(p13)), mn4(V.pt_z(p20), V.pt_z(p21), V.pt_z(p22), V.pt_z(p23)), mn4(V.pt_z(p30), V.pt_z(p31), V.pt_z(p32), V.pt_z(p33)))
  +z1 = mx4(mx4(V.pt_z(p00), V.pt_z(p01), V.pt_z(p02), V.pt_z(p03)), mx4(V.pt_z(p10), V.pt_z(p11), V.pt_z(p12), V.pt_z(p13)), mx4(V.pt_z(p20), V.pt_z(p21), V.pt_z(p22), V.pt_z(p23)), mx4(V.pt_z(p30), V.pt_z(p31), V.pt_z(p32), V.pt_z(p33)))
  [bx_i(x0, x1), bx_i(y0, y1), bx_i(z0, z1)]

def bp_clear_sd(disj: Bool, +im: M.Im, +b: List<&2, I.I>, +t2: F64) -> Bool:
  match disj:
    case True{}: True{}
    case False{}: F64.is_lt(t2, I.i_lo(sd2(im, b)))

def bp_clear(+p: G.BezP, +im: M.Im, +bx: List<&2, I.I>, +t2: F64) -> Bool:
  +b = bp_box(p)
  bp_clear_sd(X.vdisj(b, bx), im, b, t2)

def bp_far_nx(clr: Bool, +p: G.BezP, t: List<&2, G.BezP>) -> List<&2, G.BezP>:
  match clr:
    case True{}: t
    case False{}: List.append(&2, G.BezP, SC.quads(p), t)

def bp_far_go(n: Nat, +ps: List<&2, G.BezP>, +im: M.Im, +bx: List<&2, I.I>, +t2: F64) -> Bool:
  match n:
    case 0n: False{}
    case 1n+(+m):
      match ps:
        case []: True{}
        case +p <> t:
          bp_far_go(m, bp_far_nx(bp_clear(p, im, bx, t2), p, t), im, bx, t2)

def e_far_bp(g: G.GVal, +bx: List<&2, I.I>, +t2: F64) -> Bool:
  match g:
    case G.GV_bp{+w}: bp_far_go(400n, [w], M.M_no{}, bx, t2)
    case _: False{}

def eg_cv(e: Eg) -> R.Cv:
  Eg{g, d, a, b, pa, pb, +c, bx, u, so} = e
  c

def eg_uu(e: Eg) -> U64:
  Eg{g, d, a, b, pa, pb, c, bx, +u, so} = e
  u

def cp_l(qs: List<&2, G.BezP>, +lo: F64, +hi: F64) -> List<&2, CP>:
  match qs:
    case []: []
    case +q <> t: CP{lo, hi, q} <> cp_l(t, lo, hi)

def cp_bw(xs: List<&2, I.I>) -> F64:
  match xs:
    case []: 0.0f64
    case +x <> t: F64.add(F64.sub(I.i_hi(x), I.i_lo(x)), cp_bw(t))

def cpf_kids(cut: Bool, +lo: F64, +hi: F64, +p: G.BezP, t: List<&2, CP>) -> List<&2, CP>:
  match cut:
    case True{}:
      +mid = F64.mul(0.5f64, F64.add(lo, hi))
      CP{lo, mid, p} <> (CP{mid, hi, p} <> t)
    case False{}: List.append(&2, CP, cp_l(SC.quads(p), lo, hi), t)

def cpf_nx(ok: Bool, +bc: List<&2, I.I>, +bp: List<&2, I.I>, +lo: F64, +hi: F64, +p: G.BezP, t: List<&2, CP>) -> List<&2, CP>:
  match ok:
    case True{}: t
    case False{}: cpf_kids(F64.is_le(cp_bw(bp), cp_bw(bc)), lo, hi, p, t)

def cpf_go(n: Nat, +c: R.Cv, +qs: List<&2, CP>, +tol: F64) -> Bool:
  match n:
    case 0n: False{}
    case 1n+(+m):
      match qs:
        case []: True{}
        case +q <> t:
          CP{+lo, +hi, +p} = q
          +bc = R.cv_box(c, I.I{lo, hi})
          +bp = wid(bp_box(p), tol)
          cpf_go(m, c, cpf_nx(Bool.and(X.vfin(bc), X.vdisj(bc, bp)), bc, bp, lo, hi, p, t), tol)

def e_cp_go(ok: Bool, +e: Eg, +w: G.BezP, +t2: F64) -> Bool:
  match ok:
    case False{}: False{}
    case True{}: cpf_go(3000n, eg_cv(e), [CP{0.0f64, 1.0f64, w}], F64.sqrt(t2))

def e_cp(g: G.GVal, +e: Eg, +t2: F64) -> Bool:
  match g:
    case G.GV_bp{+w}: e_cp_go(U64.is_eq(eg_uu(e), 0u64), e, w, t2)
    case _: False{}

def e_far3(done: Bool, +e: Eg, +fd: SO.Fd, +t2: F64) -> Bool:
  match done:
    case True{}: True{}
    case False{}: e_cp(SO.fd_g(fd), e, t2)

def e_far2(done: Bool, +e: Eg, +fd: SO.Fd, +t2: F64) -> Bool:
  match done:
    case True{}: True{}
    case False{}: e_far3(e_far_bp(SO.fd_g(fd), eg_bx(e), t2), e, fd, t2)

def e_far1(ok: Bool, +e: Eg, +fd: SO.Fd, +t2: F64) -> Bool:
  match ok:
    case False{}: False{}
    case True{}: e_far2(F64.is_lt(t2, I.i_lo(sd2(SO.fd_im(fd), eg_bx(e)))), e, fd, t2)

def e_far(done: Bool, +e: Eg, +fd: SO.Fd, +tol: F64) -> Bool:
  match done:
    case True{}: True{}
    case False{}: e_far1(Nat.is_eq(List.length(&2, I.I, eg_bx(e)), 3n), e, fd, F64.mul(tol, tol))

def hx_same_sh(+wa: G.Helicoid, +wb: G.SpiralHelix) -> Bool:
  G.Hx{+oa, ua, va, +aa, ca, ra, za, dra, dza} = wa
  G.Sh{+ob, ub, vb, +ab, rb, krb, zb, kzb} = wb
  Bool.and(F64.is_lt(KS.dlen(KS.cross(aa, ab)), 1.0e-6f64), F64.is_lt(KS.dlen(KS.cross(KS.psub(ob, oa), aa)), 1.0e-6f64))

def ef_hx_same(same: Bool, +w: G.Helicoid, +z0: F64, +z1: F64, +bx: List<&2, I.I>, +ie: Nat, +jf: Nat) -> List<&2, SO.Fi>:
  match same:
    case True{}: []
    case False{}: Bool.pick(List<&2, SO.Fi>, HX.hx_shell_clear_bx(w, z0, z1, bx), [], fi1("edge-pierces-face", ie, jf))

def ef_hx_eg_m(m: Maybe<&2, G.SpiralHelix>, +w: G.Helicoid, +z0: F64, +z1: F64, +bx: List<&2, I.I>, +ie: Nat, +jf: Nat) -> List<&2, SO.Fi>:
  match m:
    case Some{ws}: ef_hx_same(hx_same_sh(w, ws), w, z0, z1, bx, ie, jf)
    case None{}: ef_hx_same(False{}, w, z0, z1, bx, ie, jf)

def ef_hx_eg(+g: G.GVal, +w: G.Helicoid, +z0: F64, +z1: F64, +bx: List<&2, I.I>, +ie: Nat, +jf: Nat) -> List<&2, SO.Fi>:
  ef_hx_eg_m(gv_sh(g), w, z0, z1, bx, ie, jf)

def sh_on_pl_m(m: Maybe<&2, G.Plane3>, +ws: G.SpiralHelix, +lo: F64, +hi: F64) -> Bool:
  match m:
    case Some{pl}:
      G.Pl{+op, +up, +vp} = pl
      G.Sh{+os, us, vs, +as, r0, kr, +zs, +kz} = ws
      +n = KS.dunit(KS.cross(up, vp))
      +par = F64.is_lt(KS.dlen(KS.cross(n, as)), 1.0e-6f64)
      +p0 = HX.sh_pt(ws, lo)
      +p1 = HX.sh_pt(ws, hi)
      +on0 = F64.is_le(F64.abs(KS.dot(KS.psub(p0, op), n)), 1.0e-6f64)
      +on1 = F64.is_le(F64.abs(KS.dot(KS.psub(p1, op), n)), 1.0e-6f64)
      Bool.and(par, Bool.or(on0, on1))
    case None{}: False{}

def sh_on_pl(+g: G.GVal, +ws: G.SpiralHelix, +lo: F64, +hi: F64) -> Bool:
  sh_on_pl_m(gv_pl(g), ws, lo, hi)

def ef_sh_chk(onpl: Bool, +ws: G.SpiralHelix, +lo: F64, +hi: F64, +bx: List<&2, I.I>, +ie: Nat, +jf: Nat) -> List<&2, SO.Fi>:
  match onpl:
    case True{}: []
    case False{}: Bool.pick(List<&2, SO.Fi>, sh_clear_bx(ws, lo, hi, bx), [], fi1("edge-pierces-face", ie, jf))

def ef_sh_f_m(m: Maybe<&2, G.SpiralHelix>, +d: G.Dom, +fd: SO.Fd, +ie: Nat, +jf: Nat) -> List<&2, SO.Fi>:
  match m:
    case Some{+ws}: ef_sh_chk(sh_on_pl(SO.fd_g(fd), ws, G.dom_lo(d), G.dom_hi(d)), ws, G.dom_lo(d), G.dom_hi(d), SO.fd_bx(fd), ie, jf)
    case None{}: []

def ef_sh_f(+g: G.GVal, +d: G.Dom, +fd: SO.Fd, +ie: Nat, +jf: Nat) -> List<&2, SO.Fi>:
  ef_sh_f_m(gv_sh(g), d, fd, ie, jf)

def ef_nonhx(is_sh: Bool, +x: Eg, +f: Fg, +fe: List<&2, Nat>, +tf: B.Tb<&2, Fg>, +ie: Nat, +jf: Nat, +tol: F64,
    +cross: Bool, +ofds: List<&2, SO.Fd>) -> List<&2, SO.Fi>:
  match is_sh:
    case True{}: ef_sh_f(eg_g(x), eg_d(x), fg_fd(f), ie, jf)
    case False{}:
      +fd = fg_fd(f)
      ef_sp(e_far(Bool.or(sep_e(x, fd, tol), circ_tan(x, fd, fg_vs(f), tol)), x, fd, tol), x, fd, f, fe, tf, ie, jf, tol, cross, ofds)

def ef_uv_m(m: Maybe<&2, UvHx>, +x: Eg, +f: Fg, +fe: List<&2, Nat>, +tf: B.Tb<&2, Fg>, +ie: Nat, +jf: Nat, +tol: F64,
    +cross: Bool, +ofds: List<&2, SO.Fd>) -> List<&2, SO.Fi>:
  match m:
    case Some{UH{+gw, +z0, +z1}}: ef_hx_eg(eg_g(x), HX.hx_unbox(gw), z0, z1, eg_bx(x), ie, jf)
    case None{}: ef_nonhx(U64.is_eq(eg_u(x), 3u64), x, f, fe, tf, ie, jf, tol, cross, ofds)

def ef_uv(+u: Mm.Uv, +x: Eg, +f: Fg, +fe: List<&2, Nat>, +tf: B.Tb<&2, Fg>, +ie: Nat, +jf: Nat, +tol: F64,
    +cross: Bool, +ofds: List<&2, SO.Fd>) -> List<&2, SO.Fi>:
  ef_uv_m(uv_hx(u), x, f, fe, tf, ie, jf, tol, cross, ofds)

def ef_go(own: Bool, +x: Eg, +f: Fg, +fe: List<&2, Nat>, +tf: B.Tb<&2, Fg>, +ie: Nat, +jf: Nat, +tol: F64,
    +cross: Bool, +ofds: List<&2, SO.Fd>) -> List<&2, SO.Fi>:
  match own:
    case True{}: []
    case False{}: ef_uv(Mm.fc_uv(SO.fd_fc(fg_fd(f))), x, f, fe, tf, ie, jf, tol, cross, ofds)

def ef(+x: Eg, +f: Fg, +fe: List<&2, Nat>, +tf: B.Tb<&2, Fg>, +ie: Nat, +jf: Nat, +tol: F64, +cross: Bool,
    +ofds: List<&2, SO.Fd>) -> List<&2, SO.Fi>:
  ef_go(has(fg_es(f), ie), x, f, fe, tf, ie, jf, tol, cross, ofds)

def pl_n(g: G.GVal) -> List<&2, E.Ex>:
  match g:
    case G.GV_pl{w}:
      G.Pl{o, u, v} = w
      S.ecr(S.edir(u), S.edir(v))
    case _: []

def ax_of(g: G.GVal) -> List<&2, E.Ex>:
  match g:
    case G.GV_cy{w}:
      G.Cy{o, a, r} = w
      S.edir(a)
    case _: []

def is_pl(g: G.GVal) -> Bool:
  match g:
    case G.GV_pl{w}: True{}
    case _: False{}

def is_cy(g: G.GVal) -> Bool:
  match g:
    case G.GV_cy{w}: True{}
    case _: False{}

def ruled_pair(+a: G.GVal, +b: G.GVal) -> Bool:
  +pa = is_pl(a)
  +pb = is_pl(b)
  +ca = is_cy(a)
  +cb = is_cy(b)
  +pp = Bool.and(pa, pb)
  +pc = Bool.and(Bool.and(pa, cb), S.ez(S.edot(pl_n(a), ax_of(b))))
  +cp = Bool.and(Bool.and(ca, pb), S.ez(S.edot(pl_n(b), ax_of(a))))
  +cc = Bool.and(Bool.and(ca, cb), P.pzero_all(S.ecr(ax_of(a), ax_of(b))))
  Bool.or(Bool.or(pp, pc), Bool.or(cp, cc))

def rev_ax(g: G.GVal) -> List<&2, E.Ex>:
  match g:
    case G.GV_cy{w}:
      G.Cy{o, a, r} = w
      S.edir(a)
    case G.GV_co{w}:
      G.Co{o, a, k} = w
      S.edir(a)
    case G.GV_to{w}:
      G.To{o, a, bigr, r} = w
      S.edir(a)
    case _: []

def is_sp(g: G.GVal) -> Bool:
  match g:
    case G.GV_sp{w}: True{}
    case _: False{}

def circ_one(+p: G.GVal, +q: G.GVal) -> Bool:
  +ax = rev_ax(q)
  Bool.and(is_pl(p), Bool.or(is_sp(q), Bool.and(Nat.is_eq(List.length(&2, E.Ex, ax), 3n), P.pzero_all(S.ecr(pl_n(p), ax)))))

def rv_o(g: G.GVal) -> V.Point:
  match g:
    case G.GV_cy{w}:
      G.Cy{+o, a, r} = w
      o
    case G.GV_co{w}:
      G.Co{+o, a, k} = w
      o
    case G.GV_to{w}:
      G.To{+o, a, bigr, r} = w
      o
    case _: V.Pt{0.0f64, 0.0f64, 0.0f64}

def rv_a(g: G.GVal) -> V.Dir:
  match g:
    case G.GV_cy{w}:
      G.Cy{o, +a, r} = w
      a
    case G.GV_co{w}:
      G.Co{o, +a, k} = w
      a
    case G.GV_to{w}:
      G.To{o, +a, bigr, r} = w
      a
    case _: V.Dr{0.0f64, 0.0f64, 1.0f64}

def is_cc(g: G.GVal) -> Bool:
  match g:
    case G.GV_cy{w}: True{}
    case G.GV_co{w}: True{}
    case _: False{}

def is_cct(g: G.GVal) -> Bool:
  match g:
    case G.GV_cy{w}: True{}
    case G.GV_co{w}: True{}
    case G.GV_to{w}: True{}
    case _: False{}

def tor_cc(+a: G.GVal, +b: G.GVal) -> Bool:
  Bool.and(Bool.and(is_cct(a), is_cct(b)), Bool.and(Bool.or(is_cc(a), is_cc(b)), Bool.not(Bool.and(is_cc(a), is_cc(b)))))

def dnorm(+d: V.Dir) -> F64:
  V.Dr{+x, +y, +z} = d
  F64.sqrt(F64.add(F64.mul(x, x), F64.add(F64.mul(y, y), F64.mul(z, z))))

def dcross_n(+a: V.Dir, +b: V.Dir) -> F64:
  V.Dr{+ax, +ay, +az} = a
  V.Dr{+bx, +by, +bz} = b
  dnorm(V.Dr{F64.sub(F64.mul(ay, bz), F64.mul(az, by)), F64.sub(F64.mul(az, bx), F64.mul(ax, bz)), F64.sub(F64.mul(ax, by), F64.mul(ay, bx))})

def pdiff(+p: V.Point, +q: V.Point) -> V.Dir:
  V.Pt{+px, +py, +pz} = p
  V.Pt{+qx, +qy, +qz} = q
  V.Dr{F64.sub(px, qx), F64.sub(py, qy), F64.sub(pz, qz)}

def near_coax(+a: G.GVal, +b: G.GVal) -> Bool:
  +da = rv_a(a)
  +db = rv_a(b)
  +na = dnorm(da)
  +nb = dnorm(db)
  +w = pdiff(rv_o(b), rv_o(a))
  +nw = dnorm(w)
  +par = F64.is_le(dcross_n(da, db), F64.mul(1.0e-12f64, F64.mul(na, nb)))
  +on = F64.is_le(dcross_n(w, da), F64.mul(1.0e-10f64, F64.mul(na, F64.add(1.0f64, nw))))
  Bool.and(par, on)

def coax_pair(+a: G.GVal, +b: G.GVal) -> Bool:
  Bool.or(Bool.and(Bool.and(is_cc(a), is_cc(b)), Bool.and(S.par_dirs(rv_a(a), rv_a(b)), S.on_axis(rv_o(a), rv_a(a), rv_o(b)))),
    Bool.and(tor_cc(a, b), near_coax(a, b)))

def ff_code(+a: G.GVal, +b: G.GVal) -> U64:
  Bool.pick(U64, S.coincide(a, b), 1u64, Bool.pick(U64, ruled_pair(a, b), 0u64,
    Bool.pick(U64, circ_one(a, b), 3u64, Bool.pick(U64, circ_one(b, a), 4u64, Bool.pick(U64, coax_pair(a, b), 5u64, 2u64)))))

def ov_mem(out: Bool, +q: List<&2, I.I>, +g: SO.Fd) -> U64:
  match out:
    case True{}: 0u64
    case False{}: Mm.member(SO.fd_fc(g), q, SO.fd_im(g))

def ov_one(m: Maybe<&2, List<&2, I.I>>, +g: SO.Fd) -> U64:
  match m:
    case None{}: 2u64
    case Some{+q}: ov_mem(X.vdisj(q, SO.fd_bx(g)), q, g)

def ov_code(+m: U64) -> U64:
  Bool.pick(U64, U64.is_eq(m, 0u64), 0u64, Bool.pick(U64, U64.is_eq(m, 1u64), 1u64, 2u64))

def ov_max(top: Bool, +x: U64, +fa: SO.Fd, +fb: SO.Fd) -> U64:
  match top:
    case True{}: x
    case False{}: U64.max(x, ov_code(ov_one(SO.interior(fb), fa)))

def ov_w(+fa: SO.Fd, +fb: SO.Fd) -> U64:
  +x = ov_code(ov_one(SO.interior(fa), fb))
  ov_max(U64.is_eq(x, 2u64), x, fa, fb)

def ff_ov(+fa: SO.Fd, +fb: SO.Fd, +ia: Nat, +ib: Nat) -> List<&2, SO.Fi>:
  +w = ov_w(fa, fb)
  Bool.pick(List<&2, SO.Fi>, U64.is_eq(w, 0u64), [], fi1(Bool.pick(String, U64.is_eq(w, 1u64), "face-overlap", "face-overlap-uncertain"), ia, ib))

def ff_ov_x(+fa: SO.Fd, +fb: SO.Fd, +ia: Nat, +ib: Nat, +cross: Bool) -> List<&2, SO.Fi>:
  match cross:
    case False{}: ff_ov(fa, fb, ia, ib)
    case True{}:
      +w = ov_w(fa, fb)
      Bool.pick(List<&2, SO.Fi>, U64.is_eq(w, 0u64), [], fi1("contact-face-face", ia, ib))

def all_cvs(es: List<&2, Nat>, +te: B.Tb<&2, Eg>) -> List<&2, Eg>:
  match es:
    case []: []
    case e <> t: B.tb_get(Eg, te, U32.from_nat(e)) <> all_cvs(t, te)

def rad(+p: List<&2, I.I>, +tol: F64) -> F64:
  F64.add(F64.mul(4.0f64, X.vwid(p)), F64.mul(tol, 1024.0f64))

def nr_code(+b: List<&2, I.I>, +tb: List<&2, I.I>) -> U64:
  +fin = X.vfin(b)
  Bool.pick(U64, Bool.and(fin, X.vdisj(b, tb)), 0u64, Bool.pick(U64, Bool.and(fin, X.vsub_of(b, tb)), 1u64, 2u64))

def nb_kids(k: U64, +d: Nat, +lo: F64, +hi: F64, +nxt: List<&2, NI>) -> List<&2, NI>:
  match k:
    case 2u64:
      match d:
        case 0n: nxt
        case 1n+(+e):
          +m = F64.mul(0.5f64, F64.add(lo, hi))
          NI{e, m, hi} <> NI{e, lo, m} <> nxt
    case _: nxt

type NBS is Data:
  NBS{ hit: Bool, nxt: List<&2, NI> }

def nbs_hit(+x: NBS) -> Bool:
  NBS{+hit, nxt} = x
  hit

def nbs_nxt(+x: NBS) -> List<&2, NI>:
  NBS{hit, +nxt} = x
  nxt

def nb_step(+k: U64, +d: Nat, +lo: F64, +hi: F64, +nxt: List<&2, NI>) -> NBS:
  NBS{U64.is_eq(k, 1u64), nb_kids(k, d, lo, hi, nxt)}

def near_bfs(fuel: Nat, hit: Bool, cur: List<&2, NI>, +nxt: List<&2, NI>, +c: R.Cv, +tb: List<&2, I.I>) -> Bool:
  match fuel hit:
    case _ True{}: True{}
    case 0n False{}: False{}
    case 1n+f False{}:
      match cur:
        case []:
          match nxt:
            case []: False{}
            case +h <> +t: near_bfs(f, False{}, List.reverse(&2, NI, h <> t), [], c, tb)
        case NI{+d, +lo, +hi} <> +r:
          +x = nb_step(nr_code(R.cv_box(c, I.I{lo, hi}), tb), d, lo, hi, nxt)
          near_bfs(f, nbs_hit(x), r, nbs_nxt(x), c, tb)

def near_one(far: Bool, +c: R.Cv, +tb: List<&2, I.I>) -> Bool:
  match far:
    case True{}: False{}
    case False{}: near_bfs(4096n, False{}, [NI{30n, 0.0f64, 1.0f64}], [], c, tb)

def near_cv(cs: List<&2, Eg>, hit: Bool, +p: List<&2, I.I>, +tol: F64) -> Bool:
  match cs:
    case []: hit
    case +e <> t:
      match hit:
        case True{}: True{}
        case False{}:
          +tb = wid(p, rad(p, tol))
          +bx = eg_bx(e)
          near_cv(t, near_one(Bool.or(Bool.not(Nat.is_eq(List.length(&2, I.I, bx), 3n)), X.vdisj(bx, tb)), eg_c_of(e), tb), p, tol)

def hull_go(es: List<&2, Eg>, +acc: List<&2, I.I>) -> List<&2, I.I>:
  match es:
    case []: acc
    case +e <> t: hull_go(t, X.vhull(acc, eg_bx(e)))

def edge_hull(es: List<&2, Eg>) -> List<&2, I.I>:
  match es:
    case []: []
    case +e <> t: hull_go(t, eg_bx(e))

def flat_im(s: M.Im) -> Bool:
  match s:
    case M.M_pl{o, n}: True{}
    case M.M_cy{o, a, r}: True{}
    case _: False{}

def off_go(flat: Bool, es: List<&2, Eg>, +p: List<&2, I.I>) -> Bool:
  match flat:
    case False{}: False{}
    case True{}: X.vdisj(p, edge_hull(es))

def off_face(+f: SO.Fd, es: List<&2, Eg>, +p: List<&2, I.I>) -> Bool:
  off_go(flat_im(SO.fd_im(f)), es, p)

def m1pre_off(+off: Bool) -> U64:
  match off:
    case True{}: 0u64
    case False{}: 4u64

def m1pre(+nr: Bool, +off: Bool) -> U64:
  match nr:
    case True{}: 3u64
    case False{}: m1pre_off(off)

def m1fin(+pre: U64, +f: SO.Fd, +p: List<&2, I.I>) -> U64:
  match pre:
    case 4u64: Mm.member(SO.fd_fc(f), p, SO.fd_im(f))
    case _: pre

def m2_ma(+ma: U64, +preb: U64, +fb: SO.Fd, +p: List<&2, I.I>) -> U64:
  match ma:
    case 0u64: 0u64
    case _: U64.add(U64.mul(ma, 4u64), m1fin(preb, fb, p))

def m2_fin_b(+preb: U64, +prea: U64, +fa: SO.Fd, +fb: SO.Fd, +p: List<&2, I.I>) -> U64:
  match preb:
    case 0u64: 0u64
    case _: m2_ma(m1fin(prea, fa, p), preb, fb, p)

def m2_fin(+prea: U64, +preb: U64, +fa: SO.Fd, +fb: SO.Fd, +p: List<&2, I.I>) -> U64:
  match prea:
    case 0u64: 0u64
    case _: m2_fin_b(preb, prea, fa, fb, p)

def m2_in(out: Bool, +fa: SO.Fd, +fb: SO.Fd, +csa: List<&2, Eg>, +csb: List<&2, Eg>, +p: List<&2, I.I>, +tol: F64) -> U64:
  match out:
    case True{}: 0u64
    case False{}:
      m2_fin(m1pre(near_cv(csa, False{}, p, tol), off_face(fa, csa, p)),
        m1pre(near_cv(csb, False{}, p, tol), off_face(fb, csb, p)), fa, fb, p)

def m2(+fa: SO.Fd, +fb: SO.Fd, +csa: List<&2, Eg>, +csb: List<&2, Eg>, +p: List<&2, I.I>, +tol: F64) -> U64:
  m2_in(Bool.or(X.vdisj(p, wid(SO.fd_bx(fa), tol)), X.vdisj(p, wid(SO.fd_bx(fb), tol))), fa, fb, csa, csb, p, tol)

def bd_or_in(+m: U64) -> Bool:
  Bool.or(U64.is_eq(m, 1u64), U64.is_eq(m, 3u64))

def smp_rank(+m: U64) -> U64:
  +ma = U64.div(m, 4u64)
  +mb = U64.mod(m, 4u64)
  Bool.pick(U64, Bool.and(U64.is_eq(ma, 1u64), U64.is_eq(mb, 1u64)), 11u64,
    Bool.pick(U64, Bool.or(U64.is_eq(ma, 0u64), U64.is_eq(mb, 0u64)), 10u64,
      Bool.pick(U64, Bool.and(bd_or_in(ma), bd_or_in(mb)), 0u64, 2u64)))

def st_worse(+a: U64, +b: U64) -> U64:
  Bool.pick(U64, Bool.or(U64.is_eq(a, 11u64), U64.is_eq(b, 11u64)), 11u64,
    Bool.pick(U64, Bool.or(U64.is_eq(a, 2u64), U64.is_eq(b, 2u64)), 2u64,
      Bool.pick(U64, Bool.or(U64.is_eq(a, 10u64), U64.is_eq(b, 10u64)), 10u64, 0u64)))

def smp_st(+m: U64, +st: U64) -> U64:
  st_worse(smp_rank(m), st)

def smp_fin(+st: U64) -> U64:
  Bool.pick(U64, U64.is_eq(st, 10u64), 0u64, Bool.pick(U64, U64.is_eq(st, 11u64), 1u64, st))

def smp_go(ps: List<&2, List<&2, I.I>>, done: Bool, +st: U64, +fa: SO.Fd, +fb: SO.Fd, +csa: List<&2, Eg>, +csb: List<&2, Eg>, +tol: F64) -> U64:
  match ps:
    case []: smp_fin(st)
    case +p <> t:
      match done:
        case True{}: smp_fin(st)
        case False{}:
          +s2 = smp_st(m2(fa, fb, csa, csb, p, tol), st)
          smp_go(t, U64.is_eq(s2, 11u64), s2, fa, fb, csa, csb, tol)

def es_share_zz(xs: List<&2, Nat>, zz: Bool, +ys: List<&2, Nat>) -> Bool:
  match xs:
    case []: zz
    case h <> t:
      match zz:
        case True{}: True{}
        case False{}: es_share_zz(t, has(ys, h), ys)

def es_share(xs: List<&2, Nat>, +ys: List<&2, Nat>) -> Bool:
  es_share_zz(xs, False{}, ys)

def br_fi(b: SS.Br, +fa: SO.Fd, +fb: SO.Fd, +csa: List<&2, Eg>, +csb: List<&2, Eg>, +tol: F64, +ia: Nat, +ib: Nat,
    +adj: Bool) -> List<&2, SO.Fi>:
  SS.Br{closed, pts, ends} = b
  match closed:
    case False{}: []
    case True{}:
      +r = smp_go(pts, False{}, 0u64, fa, fb, csa, csb, tol)
      Bool.pick(List<&2, SO.Fi>, U64.is_eq(r, 0u64), [],
        Bool.pick(List<&2, SO.Fi>, U64.is_eq(r, 1u64), fi1("face-penetration", ia, ib),
          Bool.pick(List<&2, SO.Fi>, adj, [], fi1("face-face-uncertain", ia, ib))))

def brs_fi(bs: List<&2, SS.Br>, +fa: SO.Fd, +fb: SO.Fd, +csa: List<&2, Eg>, +csb: List<&2, Eg>, +tol: F64, +ia: Nat,
    +ib: Nat, +adj: Bool) -> List<&2, SO.Fi>:
  match bs:
    case []: []
    case b <> t: List.append(&2, SO.Fi, br_fi(b, fa, fb, csa, csb, tol, ia, ib, adj),
      brs_fi(t, fa, fb, csa, csb, tol, ia, ib, adj))

def un_widen(+u: List<&2, I.I>, +tol: F64) -> List<&2, I.I>:
  match u:
    case []: []
    case +x <> t: I.iwiden(x, tol) <> un_widen(t, tol)

def un_seg_go(ts: List<&2, F64>, hit: Bool, +a: F64, +u: List<&2, I.I>, +c: R.Cv) -> Bool:
  match ts:
    case []: hit
    case +b <> rest2:
      match hit:
        case True{}: True{}
        case False{}: un_seg_go(rest2, Bool.not(X.vdisj(u, R.cv_box(c, I.I{a, b}))), b, u, c)

def un_seg(ts: List<&2, F64>, +u: List<&2, I.I>, +c: R.Cv) -> Bool:
  match ts:
    case []: False{}
    case +a <> rest: un_seg_go(rest, False{}, a, u, c)

def un_near_zz(cs: List<&2, R.Cv>, zz: Bool, +u: List<&2, I.I>, +tol: F64) -> Bool:
  match cs:
    case []: zz
    case +c <> t:
      match zz:
        case True{}: True{}
        case False{}:
          un_near_zz(t, un_seg([0.0f64, 0.125f64, 0.25f64, 0.375f64, 0.5f64, 0.625f64, 0.75f64, 0.875f64, 1.0f64],
            un_widen(u, tol), c), u, tol)

def un_near(+u: List<&2, I.I>, cs: List<&2, R.Cv>, +tol: F64) -> Bool:
  un_near_zz(cs, False{}, u, tol)

def sh_cvs(xs: List<&2, Nat>, +ys: List<&2, Nat>, +te: B.Tb<&2, Eg>) -> List<&2, R.Cv>:
  match xs:
    case []: []
    case +h <> t:
      List.append(&2, R.Cv, Bool.pick(List<&2, R.Cv>, has(ys, h),
        [eg_c_of(B.tb_get(Eg, te, U32.from_nat(h)))], []), sh_cvs(t, ys, te))

def un_off(+u: List<&2, I.I>, +f: SO.Fd) -> Bool:
  Bool.or(X.vdisj(u, SO.fd_bx(f)), U64.is_eq(Mm.member(SO.fd_fc(f), u, SO.fd_im(f)), 0u64))

def un_one_a(+u: List<&2, I.I>, +cvs: List<&2, R.Cv>, +tol: F64, +ia: Nat, +ib: Nat, +adj: Bool, +fa: SO.Fd,
    +fb: SO.Fd) -> List<&2, SO.Fi>:
  +near = Bool.and(adj, un_near(u, cvs, tol))
  Bool.pick(List<&2, SO.Fi>, Bool.or(near, Bool.or(un_off(u, fa), un_off(u, fb))), [], fi1("face-face-uncertain", ia, ib))

def un_fi_a(us: List<&2, List<&2, I.I>>, +cvs: List<&2, R.Cv>, +tol: F64, +ia: Nat, +ib: Nat,
    +adj: Bool, +fa: SO.Fd, +fb: SO.Fd) -> List<&2, SO.Fi>:
  match us:
    case []: []
    case u <> t: List.append(&2, SO.Fi, un_one_a(u, cvs, tol, ia, ib, adj, fa, fb), un_fi_a(t, cvs, tol, ia, ib, adj, fa, fb))

def uv3(g: G.GVal, +b: List<&2, I.I>) -> List<&2, I.I>:
  match g:
    case G.GV_bp{+w}: BI.ibp_box(w, X.vn(b, 0n), X.vn(b, 1n))
    case _: b

def bxs3(+g: G.GVal, bs: List<&2, List<&2, I.I>>) -> List<&2, List<&2, I.I>>:
  match bs:
    case []: []
    case +h <> t: uv3(g, h) <> bxs3(g, t)

def brs3(+g: G.GVal, bs: List<&2, SS.Br>) -> List<&2, SS.Br>:
  match bs:
    case []: []
    case +h <> t:
      SS.Br{+cl, +ps, +es} = h
      SS.Br{cl, bxs3(g, ps), es} <> brs3(g, t)

def ss_fk(skip: Bool, +ok: Bool, +brs: List<&2, SS.Br>, +un: List<&2, List<&2, I.I>>, +fa: SO.Fd, +fb: SO.Fd,
    +csa: List<&2, Eg>, +csb: List<&2, Eg>, +tol: F64, +ia: Nat, +ib: Nat, +adj: Bool, +shc: List<&2, R.Cv>) -> List<&2, SO.Fi>:
  match skip:
    case True{}: []
    case False{}:
      Bool.pick(List<&2, SO.Fi>, ok,
        first(List.append(&2, SO.Fi, brs_fi(brs, fa, fb, csa, csb, tol, ia, ib, adj), un_fi_a(un, shc, tol, ia, ib, adj, fa, fb))),
        fi1("face-face-uncertain", ia, ib))

def ss_fi(r: Y.Sr, +fa: SO.Fd, +fb: SO.Fd, +csa: List<&2, Eg>, +csb: List<&2, Eg>, +tol: F64, +ia: Nat, +ib: Nat,
    +adj: Bool, +shc: List<&2, R.Cv>) -> List<&2, SO.Fi>:
  Y.Sr{ss, +k, co} = r
  SS.Ss{+ok, +brs, +un} = ss
  +g = Bool.pick(G.GVal, U64.is_eq(k, 2u64), SO.fd_g(fb), SO.fd_g(fa))
  ss_fk(Bool.and(adj, Bool.not(U64.is_eq(k, 0u64))), ok, brs3(g, brs), bxs3(g, un), fa, fb, csa, csb, tol, ia, ib, adj, shc)

def ff_iv_overlap(+a: I.I, +b: I.I) -> Bool:
  Bool.not(Bool.or(F64.is_lt(I.i_hi(a), I.i_lo(b)), F64.is_lt(I.i_hi(b), I.i_lo(a))))

def ff_sph_mem(+t: List<&2, I.I>, +fa: SO.Fd, +fb: SO.Fd, +ia: Nat, +ib: Nat) -> Maybe<&2, List<&2, SO.Fi>>:
  +m1 = Mm.member(SO.fd_fc(fa), t, SO.fd_im(fa))
  +m2 = Mm.member(SO.fd_fc(fb), t, SO.fd_im(fb))
  Bool.pick(Maybe<&2, List<&2, SO.Fi>>, Bool.or(U64.is_eq(m1, 0u64), U64.is_eq(m2, 0u64)),
    Some{[]}, Some{fi1("contact-face-face", ia, ib)})

def ff_sph_tan(+c1: List<&2, I.I>, +r1: I.I, +c2: List<&2, I.I>, +r2: I.I, +fa: SO.Fd, +fb: SO.Fd, +ia: Nat,
    +ib: Nat) -> Maybe<&2, List<&2, SO.Fi>>:
  +u = X.vsub(c2, c1)
  +n = I.isqrt(X.vdot(u, u))
  Bool.pick(Maybe<&2, List<&2, SO.Fi>>, F64.is_le(I.i_lo(n), 0.0f64), None{},
    ff_sph_mem(X.vadd(c1, Mm.vs(I.idiv(r1, n), u)), fa, fb, ia, ib))

def ff_sph_ss(+c1: List<&2, I.I>, +r1: I.I, +c2: List<&2, I.I>, +r2: I.I, +fa: SO.Fd, +fb: SO.Fd, +ia: Nat,
    +ib: Nat) -> Maybe<&2, List<&2, SO.Fi>>:
  +d2 = X.vdot(X.vsub(c2, c1), X.vsub(c2, c1))
  +rss = I.isq(I.iadd(r1, r2))
  +rdd = I.isq(I.isub(r1, r2))
  Bool.pick(Maybe<&2, List<&2, SO.Fi>>, Bool.or(ff_iv_overlap(d2, rss), ff_iv_overlap(d2, rdd)),
    ff_sph_tan(c1, r1, c2, r2, fa, fb, ia, ib),
    Bool.pick(Maybe<&2, List<&2, SO.Fi>>, Bool.or(F64.is_lt(I.i_hi(d2), I.i_lo(rdd)),
      F64.is_lt(I.i_hi(rss), I.i_lo(d2))), Some{[]}, None{}))

def im_sp(a: M.Im) -> Bool:
  match a:
    case M.M_sp{c, r}: True{}
    case _: False{}

def sp_c(a: M.Im) -> List<&2, I.I>:
  match a:
    case M.M_sp{+c, r}: c
    case _: []

def sp_r(a: M.Im) -> I.I:
  match a:
    case M.M_sp{c, +r}: r
    case _: I.ipt(0.0f64)

def far_one(sa: Bool, +fa: SO.Fd, +fb: SO.Fd) -> Bool:
  match sa:
    case True{}: F64.is_lt(I.i_hi(I.isq(sp_r(SO.fd_im(fa)))), I.i_lo(sd2(SO.fd_im(fb), sp_c(SO.fd_im(fa)))))
    case False{}: False{}

def sph_far(+cross: Bool, +fa: SO.Fd, +fb: SO.Fd) -> Bool:
  Bool.and(cross, Bool.or(far_one(im_sp(SO.fd_im(fa)), fa, fb), far_one(im_sp(SO.fd_im(fb)), fb, fa)))

def ff_sph_go(a: M.Im, b: M.Im, +fa: SO.Fd, +fb: SO.Fd, +ia: Nat, +ib: Nat) -> Maybe<&2, List<&2, SO.Fi>>:
  match a:
    case M.M_sp{+c1, +r1}:
      match b:
        case M.M_sp{+c2, +r2}: ff_sph_ss(c1, r1, c2, r2, fa, fb, ia, ib)
        case _: None{}
    case _: None{}

def ff_sph(+cross: Bool, +fa: SO.Fd, +fb: SO.Fd, +ia: Nat, +ib: Nat) -> Maybe<&2, List<&2, SO.Fi>>:
  match cross:
    case False{}: None{}
    case True{}: ff_sph_go(SO.fd_im(fa), SO.fd_im(fb), fa, fb, ia, ib)

def pad_ss(+b: List<&2, I.I>) -> List<&2, I.I>:
  wid(b, F64.mul(F64.add(X.vwid(b), 1.0f64), 0.0625f64))

def pad(+b: List<&2, I.I>) -> List<&2, I.I>:
  wid(b, F64.mul(F64.add(X.vwid(b), 1.0f64), 0.0009765625f64))

def sep_k(+fa: SO.Fd, +fb: SO.Fd, +m: List<&2, I.I>, +k: Nat, +tol: F64) -> Bool:
  +c = F64.mul(0.5f64, F64.add(I.i_lo(X.vn(m, k)), I.i_hi(X.vn(m, k))))
  Bool.and(side_k(SO.fd_bx(fa), SO.fd_bx(fb), m, k, tol), Bool.and(trans(SO.fd_im(fa), k, c, tol), trans(SO.fd_im(fb), k, c, tol)))

def sep(+fa: SO.Fd, +fb: SO.Fd, +m: List<&2, I.I>, +tol: F64) -> Bool:
  Bool.or(sep_k(fa, fb, m, 0n, tol), Bool.or(sep_k(fa, fb, m, 1n, tol), sep_k(fa, fb, m, 2n, tol)))

def is_none(m: Maybe<&2, List<&2, SO.Fi>>) -> Bool:
  match m:
    case None{}: True{}
    case Some{v}: False{}

def ff_tr_go(skip: Bool, +fa: SO.Fd, +fb: SO.Fd, +x: Fg, +y: Fg, +te: B.Tb<&2, Eg>,
    +tol: F64, +ia: Nat, +ib: Nat, +adj: Bool) -> List<&2, SO.Fi>:
  match skip:
    case True{}: []
    case False{}:
      +r = Y.inter_ss(SO.fd_g(fa), SO.fd_g(fb), pad_ss(X.vmeet(SO.fd_bx(fa), SO.fd_bx(fb))))
      +csa = all_cvs(fg_es(x), te)
      +csb = all_cvs(fg_es(y), te)
      ss_fi(r, fa, fb, csa, csb, F64.max(tol, F64.add(fg_dv(x), fg_dv(y))), ia, ib, adj, sh_cvs(fg_es(x), fg_es(y), te))

def ff_tr(m: Maybe<&2, List<&2, SO.Fi>>, +fa: SO.Fd, +fb: SO.Fd, +x: Fg, +y: Fg, +te: B.Tb<&2, Eg>,
    +tol: F64, +ia: Nat, +ib: Nat) -> List<&2, SO.Fi>:
  match m:
    case Some{+v}: v
    case None{}:
      +adj = es_share(fg_es(x), fg_es(y))
      +k = Y.ss_kind(Y.flat_pl(SO.fd_g(fa)), Y.flat_pl(SO.fd_g(fb)))
      ff_tr_go(Bool.and(adj, Bool.not(U64.is_eq(k, 0u64))), fa, fb, x, y, te, tol, ia, ib, adj)

def ff_go_sep(t: Bool, m: Maybe<&2, List<&2, SO.Fi>>, +fa: SO.Fd, +fb: SO.Fd, +x: Fg, +y: Fg, +te: B.Tb<&2, Eg>,
    +tol: F64, +ia: Nat, +ib: Nat) -> List<&2, SO.Fi>:
  match t:
    case True{}: []
    case False{}: ff_tr(m, fa, fb, x, y, te, tol, ia, ib)

def ctrl_pts(g: G.GVal, +d: G.Dom) -> List<&2, V.Point>:
  match g:
    case G.GV_ln{w}:
      G.Ln{+p, +v} = w
      [lnpt(p, v, S.dlo(d)), lnpt(p, v, S.dhi(d))]
    case G.GV_bz{w}:
      G.Bz{+a, +b, +c, +e} = w
      [a, b, c, e]
    case G.GV_rq{w}:
      G.Rq{+a, +b, +c, w0, w1, w2} = w
      [a, b, c]
    case _: []

def eg_ctrl(+e: Eg) -> List<&2, V.Point>:
  ctrl_pts(eg_g(e), eg_d(e))

def sp_of(g: G.GVal) -> SP:
  match g:
    case G.GV_rq{w}:
      G.Rq{+a, +b, +c, w0, w1, w2} = w
      SP{True{}, a, vunit3(vcross3(vsub3(b, a), vsub3(c, a)))}
    case _: SP{False{}, V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Dr{0.0f64, 0.0f64, 1.0f64}}

def pts_side(ps: List<&2, V.Point>, +o: V.Point, +n: V.Dir, +tol: F64, +acc: SD) -> SD:
  match ps:
    case []: acc
    case +p <> +t:
      SD{+ng, +ps2} = acc
      +sd = vdot3(n, vsub3(p, o))
      pts_side(t, o, n, tol, SD{Bool.or(ng, F64.is_lt(sd, F64.neg(tol))), Bool.or(ps2, F64.is_lt(tol, sd))})

def es_side(es: List<&2, Nat>, +te: B.Tb<&2, Eg>, +o: V.Point, +n: V.Dir, +tol: F64, +acc: SD) -> SD:
  match es:
    case []: acc
    case +h <> +t: es_side(t, te, o, n, tol, pts_side(eg_ctrl(B.tb_get(Eg, te, U32.from_nat(h))), o, n, tol, acc))

def ax_in(+c: List<&2, I.I>, +a: List<&2, I.I>, +o: V.Point, +n: V.Dir, +tol: F64) -> Bool:
  +ad = vdot3(SO.dr_of(a), n)
  Bool.and(F64.is_le(F64.abs(ad), 1.0e-12f64), F64.is_le(F64.abs(vdot3(n, vsub3(SO.pt_of(c), o))), tol))

def surf_sep(s: M.Im, +o: V.Point, +n: V.Dir, +tol: F64) -> Bool:
  match s:
    case M.M_pl{p, q}: True{}
    case M.M_cy{+c, +a, r}: Bool.or(ax_par(a, n), ax_in(c, a, o, n, tol))
    case M.M_to{+c, +a, +bigr, +r}: Bool.and(ax_in(c, a, o, n, tol), F64.is_lt(I.i_hi(r), I.i_lo(bigr)))
    case M.M_co{+c, +a, k}: ax_in(c, a, o, n, tol)
    case _: False{}

def opp(+a: SD, +b: SD) -> Bool:
  SD{+an, +ap} = a
  SD{+bn, +bp} = b
  Bool.or(Bool.and(Bool.and(ap, Bool.not(an)), Bool.and(bn, Bool.not(bp))), Bool.and(Bool.and(an, Bool.not(ap)), Bool.and(bp, Bool.not(bn))))

def sd0() -> SD:
  SD{False{}, False{}}

def sep_pl_g2(c: Bool, +o: V.Point, +n: V.Dir, +x: Fg, +y: Fg, +te: B.Tb<&2, Eg>, +tol: F64) -> Bool:
  match c:
    case False{}: False{}
    case True{}: opp(es_side(fg_es(x), te, o, n, tol, sd0()), es_side(fg_es(y), te, o, n, tol, sd0()))

def sep_pl_go(+sp: SP, +fa: SO.Fd, +fb: SO.Fd, +x: Fg, +y: Fg, +te: B.Tb<&2, Eg>, +tol: F64) -> Bool:
  SP{+ok, +o, +n} = sp
  sep_pl_g2(Bool.and(ok, Bool.and(surf_sep(SO.fd_im(fa), o, n, tol), surf_sep(SO.fd_im(fb), o, n, tol))), o, n, x, y, te, tol)

def sep_pl_any(es: List<&2, Nat>, done: Bool, +fa: SO.Fd, +fb: SO.Fd, +x: Fg, +y: Fg, +te: B.Tb<&2, Eg>, +tol: F64) -> Bool:
  match es:
    case []: done
    case +h <> +t:
      match done:
        case True{}: True{}
        case False{}: sep_pl_any(t, sep_pl_go(sp_of(eg_g(B.tb_get(Eg, te, U32.from_nat(h)))), fa, fb, x, y, te, tol), fa, fb, x, y, te, tol)

def sep_plane(+fa: SO.Fd, +fb: SO.Fd, +x: Fg, +y: Fg, +te: B.Tb<&2, Eg>, +tol: F64) -> Bool:
  sep_pl_any(List.append(&2, Nat, fg_es(x), fg_es(y)), False{}, fa, fb, x, y, te, tol)

def sep_or(s: Bool, +fa: SO.Fd, +fb: SO.Fd, +x: Fg, +y: Fg, +te: B.Tb<&2, Eg>, +tol: F64) -> Bool:
  match s:
    case True{}: True{}
    case False{}: sep_plane(fa, fb, x, y, te, tol)

def bp_far(g: G.GVal, +ob: SO.Fd, +t2: F64) -> Bool:
  match g:
    case G.GV_bp{+w}: bp_far_go(400n, [w], SO.fd_im(ob), SO.fd_bx(ob), t2)
    case _: False{}

def iz(+x: I.I) -> Bool:
  Bool.and(F64.is_eq(I.i_lo(x), 0.0f64), F64.is_eq(I.i_hi(x), 0.0f64))

def vz3(+v: List<&2, I.I>) -> Bool:
  Bool.and(iz(X.vn(v, 0n)), Bool.and(iz(X.vn(v, 1n)), iz(X.vn(v, 2n))))

def on_ax(+o: List<&2, I.I>, +a: List<&2, I.I>, +p: List<&2, I.I>) -> Bool:
  vz3(M.cross(X.vsub(p, o), a))

def par_ax(+a: List<&2, I.I>, +b: List<&2, I.I>) -> Bool:
  vz3(M.cross(a, b))

def axh(+o: List<&2, I.I>, +a: List<&2, I.I>, +p: List<&2, I.I>) -> I.I:
  I.idiv(X.vdot(X.vsub(p, o), a), I.isqrt(X.vdot(a, a)))

def md2(b: M.Im, +o: List<&2, I.I>, +a: List<&2, I.I>, +rho: I.I, +h: I.I) -> I.I:
  match b:
    case M.M_cy{+o2, +a2, +r2}:
      Bool.pick(I.I, Bool.and(par_ax(a, a2), on_ax(o, a, o2)), I.isq(I.isub(rho, r2)), I.I{0.0f64, F64.div(1.0f64, 0.0f64)})
    case M.M_to{+o2, +a2, +bigr, +r2}:
      +h2 = I.isub(h, axh(o, a, o2))
      Bool.pick(I.I, Bool.and(par_ax(a, a2), on_ax(o, a, o2)), I.isq(I.isub(I.isqrt(I.iadd(I.isq(I.isub(rho, bigr)), I.isq(h2))), r2)),
        I.I{0.0f64, F64.div(1.0f64, 0.0f64)})
    case M.M_sp{+c2, +r2}:
      +h2 = I.isub(h, axh(o, a, c2))
      Bool.pick(I.I, on_ax(o, a, c2), I.isq(I.isub(I.isqrt(I.iadd(I.isq(rho), I.isq(h2))), r2)), I.I{0.0f64, F64.div(1.0f64, 0.0f64)})
    case M.M_pl{+o2, +n2}:
      Bool.pick(I.I, par_ax(a, n2), I.isq(I.isub(h, axh(o, a, o2))), I.I{0.0f64, F64.div(1.0f64, 0.0f64)})
    case _: I.I{0.0f64, F64.div(1.0f64, 0.0f64)}

def cy_far(a: M.Im, +b: M.Im, +m: List<&2, I.I>, +t2: F64) -> Bool:
  match a:
    case M.M_cy{+o, +ax, +r}: F64.is_lt(t2, I.i_lo(md2(b, o, ax, r, axh(o, ax, m))))
    case _: False{}

def coax_far(+fa: SO.Fd, +fb: SO.Fd, +m: List<&2, I.I>, +t2: F64) -> Bool:
  Bool.or(cy_far(SO.fd_im(fa), SO.fd_im(fb), m, t2), cy_far(SO.fd_im(fb), SO.fd_im(fa), m, t2))

def bw(xs: List<&2, I.I>) -> F64:
  match xs:
    case []: 0.0f64
    case +x <> t: F64.add(F64.sub(I.i_hi(x), I.i_lo(x)), bw(t))

def bq_l(qs: List<&2, G.BezP>, +o: G.BezP, +left: Bool) -> List<&2, BQ>:
  match qs:
    case []: []
    case +q <> t: Bool.pick(BQ, left, BQ{q, o}, BQ{o, q}) <> bq_l(t, o, left)

def bq_kids(la: Bool, +a: G.BezP, +b: G.BezP, t: List<&2, BQ>) -> List<&2, BQ>:
  match la:
    case True{}: List.append(&2, BQ, bq_l(SC.quads(a), b, True{}), t)
    case False{}: List.append(&2, BQ, bq_l(SC.quads(b), a, False{}), t)

def bq_nx(disj: Bool, +ba: List<&2, I.I>, +bb: List<&2, I.I>, +a: G.BezP, +b: G.BezP, t: List<&2, BQ>) -> List<&2, BQ>:
  match disj:
    case True{}: t
    case False{}: bq_kids(F64.is_le(bw(bb), bw(ba)), a, b, t)

def bq_go(n: Nat, +qs: List<&2, BQ>, +tol: F64) -> Bool:
  match n:
    case 0n: False{}
    case 1n+(+m):
      match qs:
        case []: True{}
        case +q <> t:
          BQ{+a, +b} = q
          +ba = bp_box(a)
          +bb = wid(bp_box(b), tol)
          bq_go(m, bq_nx(X.vdisj(ba, bb), ba, bb, a, b, t), tol)

def bq_g2(+w: G.BezP, g: G.GVal, +t2: F64) -> Bool:
  match g:
    case G.GV_bp{+v}: bq_go(3000n, [BQ{w, v}], F64.sqrt(t2))
    case _: False{}

def bq_far(g: G.GVal, +h: G.GVal, +t2: F64) -> Bool:
  match g:
    case G.GV_bp{+w}: bq_g2(w, h, t2)
    case _: False{}

def im_far3(done: Bool, +fa: SO.Fd, +fb: SO.Fd, +t2: F64) -> Bool:
  match done:
    case True{}: True{}
    case False{}: bq_far(SO.fd_g(fa), SO.fd_g(fb), t2)

def im_far2(done: Bool, +fa: SO.Fd, +fb: SO.Fd, +t2: F64) -> Bool:
  match done:
    case True{}: True{}
    case False{}: im_far3(bp_far(SO.fd_g(fb), fa, t2), fa, fb, t2)

def im_far1(done: Bool, +fa: SO.Fd, +fb: SO.Fd, +t2: F64) -> Bool:
  match done:
    case True{}: True{}
    case False{}: im_far2(bp_far(SO.fd_g(fa), fb, t2), fa, fb, t2)

def im_far0(done: Bool, +fa: SO.Fd, +fb: SO.Fd, +m: List<&2, I.I>, +t2: F64) -> Bool:
  match done:
    case True{}: True{}
    case False{}: im_far1(coax_far(fa, fb, m, t2), fa, fb, t2)

def im_far_b(done: Bool, +fa: SO.Fd, +fb: SO.Fd, +m: List<&2, I.I>, +t2: F64) -> Bool:
  match done:
    case True{}: True{}
    case False{}: im_far0(F64.is_lt(t2, I.i_lo(sd2(SO.fd_im(fb), m))), fa, fb, m, t2)

def im_far(+fa: SO.Fd, +fb: SO.Fd, +m: List<&2, I.I>, +tol: F64) -> Bool:
  +t2 = F64.mul(tol, tol)
  im_far_b(F64.is_lt(t2, I.i_lo(sd2(SO.fd_im(fa), m))), fa, fb, m, t2)

def sep_im(done: Bool, +fa: SO.Fd, +fb: SO.Fd, +tol: F64) -> Bool:
  match done:
    case True{}: True{}
    case False{}: im_far(fa, fb, X.vmeet(SO.fd_bx(fa), SO.fd_bx(fb)), tol)

def sep_if(n: Bool, +fa: SO.Fd, +fb: SO.Fd, +x: Fg, +y: Fg, +te: B.Tb<&2, Eg>, +tol: F64) -> Bool:
  match n:
    case False{}: False{}
    case True{}: sep_or(sep_im(sep(fa, fb, X.vmeet(SO.fd_bx(fa), SO.fd_bx(fb)), tol), fa, fb, tol), fa, fb, x, y, te, tol)

def kis_k(a: M.Im) -> U64:
  match a:
    case M.M_pl{o, n}: 1u64
    case M.M_cy{c, x, r}: 2u64
    case M.M_sp{c, r}: 3u64
    case _: 0u64

def kis_n(a: M.Im, +p: V.Point) -> V.Dir:
  match a:
    case M.M_pl{o, +n}: vunit3(SO.dr_of(n))
    case M.M_sp{+c, r}: vunit3(vsub3(p, SO.pt_of(c)))
    case M.M_cy{+c, +x, r}:
      +d = SO.dr_of(x)
      +v = vsub3(p, SO.pt_of(c))
      vunit3(vcross3(d, vcross3(v, d)))
    case _: V.Dr{0.0f64, 0.0f64, 0.0f64}

def kis_ax(a: M.Im) -> V.Dir:
  match a:
    case M.M_cy{c, +x, r}: vunit3(SO.dr_of(x))
    case _: V.Dr{0.0f64, 0.0f64, 0.0f64}

def dir_len(+v: V.Dir) -> F64:
  F64.sqrt(vdot3(v, v))

def kis_one(+a: M.Im, +b: M.Im) -> Bool:
  +i = kis_k(a)
  +j = kis_k(b)
  Bool.and(Bool.and(U64.is_lt(0u64, i), U64.is_lt(0u64, j)), Bool.or(Bool.or(U64.is_eq(i, 3u64), U64.is_eq(j, 3u64)),
    Bool.and(Bool.and(U64.is_eq(i, 2u64), U64.is_eq(j, 2u64)), F64.is_lt(1.0e-4f64, dir_len(vcross3(kis_ax(a), kis_ax(b)))))))

def kis_at(+a: M.Im, +b: M.Im, +p: V.Point) -> Bool:
  +u = kis_n(a, p)
  +w = kis_n(b, p)
  +flat = Bool.or(U64.is_eq(kis_k(a), 1u64), U64.is_eq(kis_k(b), 1u64))
  Bool.and(F64.is_le(dir_len(vcross3(u, w)), 1.0e-12f64), Bool.or(flat, F64.is_lt(vdot3(u, w), 0.0f64)))

def nat_in(xs: List<&2, Nat>, hit: Bool, +i: Nat) -> Bool:
  match xs:
    case []: hit
    case +x <> +t:
      match hit:
        case True{}: True{}
        case False{}: nat_in(t, Nat.is_eq(x, i), i)

def kis_end(+a: M.Im, +b: M.Im, +vs: List<&2, Nat>, +i: Nat, +p: List<&2, I.I>) -> Bool:
  Bool.and(nat_in(vs, False{}, i), kis_at(a, b, SO.pt_of(p)))

def kis_ed(+a: M.Im, +b: M.Im, +vs: List<&2, Nat>, +e: Eg) -> Bool:
  Bool.or(kis_end(a, b, vs, eg_a(e), eg_pa(e)), kis_end(a, b, vs, eg_b(e), eg_pb(e)))

def kis_es(es: List<&2, Nat>, hit: Bool, +a: M.Im, +b: M.Im, +vs: List<&2, Nat>, +te: B.Tb<&2, Eg>) -> Bool:
  match es:
    case []: hit
    case +h <> +t:
      match hit:
        case True{}: True{}
        case False{}: kis_es(t, kis_ed(a, b, vs, B.tb_get(Eg, te, U32.from_nat(h))), a, b, vs, te)

def kis_go(on: Bool, +fa: SO.Fd, +fb: SO.Fd, +x: Fg, +y: Fg, +te: B.Tb<&2, Eg>) -> Bool:
  match on:
    case False{}: False{}
    case True{}: kis_es(fg_es(x), False{}, SO.fd_im(fa), SO.fd_im(fb), fg_vs(y), te)

def kis_sep(k: Bool, +n: Bool, +fa: SO.Fd, +fb: SO.Fd, +x: Fg, +y: Fg, +te: B.Tb<&2, Eg>, +tol: F64) -> Bool:
  match k:
    case True{}: True{}
    case False{}: sep_if(n, fa, fb, x, y, te, tol)

def pos_w(+a: F64, +b: F64, +c: F64) -> Bool:
  Bool.and(F64.is_lt(0.0f64, a), Bool.and(F64.is_lt(0.0f64, b), F64.is_lt(0.0f64, c)))

def dom_unit(+d: G.Dom) -> Bool:
  Bool.and(F64.is_le(0.0f64, S.dlo(d)), F64.is_le(S.dhi(d), 1.0f64))

def is_nil(xs: List<&2, Nat>) -> Bool:
  match xs:
    case []: True{}
    case x <> t: False{}

def dsum(+a: V.Dir, +b: V.Dir) -> V.Dir:
  V.Dr{+ax, +ay, +az} = a
  V.Dr{+bx, +by, +bz} = b
  V.Dr{F64.add(ax, bx), F64.add(ay, by), F64.add(az, bz)}

def dneg(+a: V.Dir) -> V.Dir:
  V.Dr{+ax, +ay, +az} = a
  V.Dr{F64.neg(ax), F64.neg(ay), F64.neg(az)}

def hull_ok(g: G.GVal, +d: G.Dom) -> Bool:
  match g:
    case G.GV_ln{w}: True{}
    case G.GV_bz{w}: dom_unit(d)
    case G.GV_rq{w}:
      G.Rq{a, b, c, +w0, +w1, +w2} = w
      Bool.and(dom_unit(d), pos_w(w0, w1, w2))
    case _: False{}

type RS is Data:
  RS{ ok: Bool, sm: V.Dir, big: F64 }

def rad_of(+o: V.Point, +u: V.Dir, +p: V.Point) -> V.Dir:
  +v = vsub3(p, o)
  vcross3(u, vcross3(v, u))

def rs_pts(ps: List<&2, V.Point>, +o: V.Point, +u: V.Dir, +acc: RS) -> RS:
  match ps:
    case []: acc
    case +p <> +t:
      RS{+ok, +sm, +big} = acc
      +r = rad_of(o, u, p)
      rs_pts(t, o, u, RS{ok, dsum(sm, r), F64.max(big, dir_len(r))})

def rs_and(r: RS, +b: Bool) -> RS:
  RS{ok, sm, big} = r
  RS{Bool.and(ok, b), sm, big}

def rs_es(es: List<&2, Nat>, +te: B.Tb<&2, Eg>, +o: V.Point, +u: V.Dir, +acc: RS) -> RS:
  match es:
    case []: acc
    case +h <> +t:
      +e = B.tb_get(Eg, te, U32.from_nat(h))
      rs_es(t, te, o, u, rs_and(rs_pts(eg_ctrl(e), o, u, acc), hull_ok(eg_g(e), eg_d(e))))

type HP is Data:
  HP{ bk: Bool, lf: Bool, rt: Bool }

def hp_pts(ps: List<&2, V.Point>, +o: V.Point, +u: V.Dir, +d: V.Dir, +m: F64, +acc: HP) -> Bool:
  match ps:
    case []:
      HP{+bk, +lf, +rt} = acc
      Bool.or(bk, Bool.or(lf, rt))
    case +p <> +t:
      HP{+bk, +lf, +rt} = acc
      +r = rad_of(o, u, p)
      +c = vdot3(r, d)
      +s = vdot3(r, vcross3(u, d))
      hp_pts(t, o, u, d, m, HP{Bool.and(bk, F64.is_lt(c, F64.neg(m))), Bool.and(lf, F64.is_lt(m, s)), Bool.and(rt, F64.is_lt(s, F64.neg(m)))})

def hp_es(es: List<&2, Nat>, ok: Bool, +te: B.Tb<&2, Eg>, +o: V.Point, +u: V.Dir, +d: V.Dir, +m: F64) -> Bool:
  match es:
    case []: ok
    case +h <> +t:
      match ok:
        case False{}: False{}
        case True{}: hp_es(t, hp_pts(eg_ctrl(B.tb_get(Eg, te, U32.from_nat(h))), o, u, d, m, HP{True{}, True{}, True{}}), te, o, u, d, m)

def free_go(+r: RS, +es: List<&2, Nat>, +te: B.Tb<&2, Eg>, +o: V.Point, +u: V.Dir) -> Bool:
  RS{+ok, +sm, +big} = r
  +m = F64.mul(1.0e-9f64, F64.add(1.0f64, big))
  hp_es(es, Bool.and(ok, F64.is_lt(m, dir_len(sm))), te, o, u, dneg(vunit3(sm)), m)

def free_rul(+g: G.GVal, +f: Fg, +te: B.Tb<&2, Eg>) -> Bool:
  +o = rv_o(g)
  +u = vunit3(rv_a(g))
  free_go(rs_es(fg_es(f), te, o, u, RS{True{}, V.Dr{0.0f64, 0.0f64, 0.0f64}, 0.0f64}), fg_es(f), te, o, u)

def nat_eqs(xs: List<&2, Nat>, +a: Nat, +b: Nat) -> Bool:
  match xs:
    case []: True{}
    case +x <> +t: Bool.and(Bool.or(Nat.is_eq(x, a), Nat.is_eq(x, b)), nat_eqs(t, a, b))

def nat_meet(xs: List<&2, Nat>, +ys: List<&2, Nat>) -> List<&2, Nat>:
  match xs:
    case []: []
    case +x <> +t:
      +r = nat_meet(t, ys)
      Bool.pick(List<&2, Nat>, nat_in(ys, False{}, x), x <> r, r)

def one_vs(vs: List<&2, Nat>) -> Bool:
  match vs:
    case []: True{}
    case +v <> +t: nat_eqs(t, v, v)

def one_run(es: List<&2, Nat>, +vs: List<&2, Nat>, +te: B.Tb<&2, Eg>) -> Bool:
  match es:
    case []: one_vs(vs)
    case +h <> t:
      +e = B.tb_get(Eg, te, U32.from_nat(h))
      Bool.and(is_nil(t), nat_eqs(vs, eg_a(e), eg_b(e)))

def rule_go(on: Bool, +g: G.GVal, +f: Fg, +x: Fg, +y: Fg, +te: B.Tb<&2, Eg>) -> Bool:
  match on:
    case False{}: False{}
    case True{}: Bool.and(one_run(nat_meet(fg_es(x), fg_es(y)), nat_meet(fg_vs(x), fg_vs(y)), te), free_rul(g, f, te))

def rule_free(+x: Fg, +y: Fg, +te: B.Tb<&2, Eg>) -> Bool:
  +a = SO.fd_g(fg_fd(x))
  +b = SO.fd_g(fg_fd(y))
  Bool.or(rule_go(Bool.and(is_pl(a), is_cc(b)), b, y, x, y, te), rule_go(Bool.and(is_pl(b), is_cc(a)), a, x, x, y, te))

type Sp is Data:
  Sp{ lo: F64, hi: F64 }

type Ru is Data:
  Ru{ ok: Bool, sp: List<&2, Sp> }

def sp_lo(s: Sp) -> F64:
  Sp{lo, hi} = s
  lo

def sp_in(ss: List<&2, Sp>, +s: Sp) -> List<&2, Sp>:
  match ss:
    case []: [s]
    case +h <> +t: Bool.pick(List<&2, Sp>, F64.is_le(sp_lo(s), sp_lo(h)), s <> (h <> t), h <> sp_in(t, s))

def off_line(+p: V.Point, +o: V.Point, +u: V.Dir) -> F64:
  KS.dlen(KS.cross(KS.psub(p, o), u))

def run_ps(ps: List<&2, V.Point>, +o: V.Point, +u: V.Dir, +tol: F64, acc: Ru) -> Ru:
  match ps:
    case []: Ru{False{}, []}
    case +p <> qs:
      match qs:
        case []: Ru{False{}, []}
        case +q <> r:
          Ru{ok, sp} = acc
          +a = KS.dot(KS.psub(p, o), u)
          +b = KS.dot(KS.psub(q, o), u)
          Ru{Bool.and(ok, F64.is_le(F64.max(off_line(p, o, u), off_line(q, o, u)), tol)), sp_in(sp, Sp{F64.min(a, b), F64.max(a, b)})}

def ln_is(g: G.GVal, +ps: List<&2, V.Point>) -> List<&2, V.Point>:
  match g:
    case G.GV_ln{w}: ps
    case _: []

def ln_ps(+e: Eg) -> List<&2, V.Point>:
  ln_is(eg_g(e), eg_ctrl(e))

def run_es(es: List<&2, Nat>, +te: B.Tb<&2, Eg>, +o: V.Point, +u: V.Dir, +tol: F64, +acc: Ru) -> Ru:
  match es:
    case []: acc
    case +h <> +t: run_es(t, te, o, u, tol, run_ps(ln_ps(B.tb_get(Eg, te, U32.from_nat(h))), o, u, tol, acc))

def mid_iv(+p: V.Point) -> List<&2, I.I>:
  [I.ipt(V.pt_x(p)), I.ipt(V.pt_y(p)), I.ipt(V.pt_z(p))]

def gaps(ss: List<&2, Sp>, +z: F64, +o: V.Point, +u: V.Dir) -> List<&2, List<&2, I.I>>:
  match ss:
    case []: []
    case Sp{+lo, +hi} <> +t: mid_iv(lnpt(o, u, F64.mul(0.5f64, F64.add(z, lo)))) <> gaps(t, hi, o, u)

def gaps_of(ss: List<&2, Sp>, +o: V.Point, +u: V.Dir) -> List<&2, List<&2, I.I>>:
  match ss:
    case []: []
    case Sp{lo, +hi} <> +t: gaps(t, hi, o, u)

def clear_at(ps: List<&2, List<&2, I.I>>, ok: Bool, +fa: SO.Fd, +fb: SO.Fd, +csa: List<&2, Eg>, +csb: List<&2, Eg>, +tol: F64) -> Bool:
  match ps:
    case []: ok
    case +p <> +t:
      match ok:
        case False{}: False{}
        case True{}: clear_at(t, U64.is_eq(smp_go([p], False{}, 0u64, fa, fb, csa, csb, tol), 0u64), fa, fb, csa, csb, tol)

def ends_in(es: List<&2, Nat>, +te: B.Tb<&2, Eg>) -> List<&2, Nat>:
  match es:
    case []: []
    case +h <> +t:
      +e = B.tb_get(Eg, te, U32.from_nat(h))
      eg_a(e) <> (eg_b(e) <> ends_in(t, te))

def all_nat_in(xs: List<&2, Nat>, +ys: List<&2, Nat>) -> Bool:
  match xs:
    case []: True{}
    case +x <> +t: Bool.and(nat_in(ys, False{}, x), all_nat_in(t, ys))

def split_run(r: Ru, +known: Bool, +o: V.Point, +u: V.Dir, +x: Fg, +y: Fg, +te: B.Tb<&2, Eg>, +tol: F64) -> Bool:
  Ru{+ok, +sp} = r
  clear_at(gaps_of(sp, o, u), Bool.and(known, ok), fg_fd(x), fg_fd(y), all_cvs(fg_es(x), te), all_cvs(fg_es(y), te), tol)

def split_ps(ps: List<&2, V.Point>, +es: List<&2, Nat>, +x: Fg, +y: Fg, +te: B.Tb<&2, Eg>, +tol: F64) -> Bool:
  match ps:
    case []: False{}
    case +p <> qs:
      match qs:
        case []: False{}
        case +q <> r:
          +u = KS.dunit(KS.psub(q, p))
          split_run(run_es(es, te, p, u, tol, Ru{True{}, []}), all_nat_in(nat_meet(fg_vs(x), fg_vs(y)), ends_in(es, te)), p, u, x, y, te, tol)

def split_es(es: List<&2, Nat>, +x: Fg, +y: Fg, +te: B.Tb<&2, Eg>, +tol: F64) -> Bool:
  match es:
    case []: False{}
    case +h <> +t: Bool.and(Bool.not(is_nil(t)), split_ps(ln_ps(B.tb_get(Eg, te, U32.from_nat(h))), h <> t, x, y, te, tol))

def split_go(on: Bool, +x: Fg, +y: Fg, +te: B.Tb<&2, Eg>, +tol: F64) -> Bool:
  match on:
    case False{}: False{}
    case True{}: split_es(nat_meet(fg_es(x), fg_es(y)), x, y, te, tol)

def rule_split(+x: Fg, +y: Fg, +te: B.Tb<&2, Eg>, +tol: F64) -> Bool:
  +a = SO.fd_g(fg_fd(x))
  +b = SO.fd_g(fg_fd(y))
  split_go(Bool.or(Bool.and(is_pl(a), is_cc(b)), Bool.and(is_pl(b), is_cc(a))), x, y, te, tol)

def ff_or_tr(+m: Maybe<&2, List<&2, SO.Fi>>, +fa: SO.Fd, +fb: SO.Fd, +x: Fg, +y: Fg, +te: B.Tb<&2, Eg>,
    +tol: F64, +ia: Nat, +ib: Nat) -> List<&2, SO.Fi>:
  ff_go_sep(kis_sep(Bool.or(Bool.or(rule_free(x, y, te), rule_split(x, y, te, tol)), kis_go(kis_one(SO.fd_im(fa), SO.fd_im(fb)), fa, fb, x, y, te)), is_none(m), fa, fb, x, y, te, tol), m, fa, fb, x, y, te, tol, ia, ib)

def frame(+n: List<&2, I.I>) -> List<&2, List<&2, I.I>>:
  +m = SO.snap(n)
  +x = X.imag(X.vn(m, 0n))
  +y = X.imag(X.vn(m, 1n))
  +z = X.imag(X.vn(m, 2n))
  +e = Bool.pick(List<&2, I.I>, Bool.and(F64.is_le(x, y), F64.is_le(x, z)), [I.ipt(1.0f64), I.ipt(0.0f64), I.ipt(0.0f64)],
    Bool.pick(List<&2, I.I>, F64.is_le(y, z), [I.ipt(0.0f64), I.ipt(1.0f64), I.ipt(0.0f64)], [I.ipt(0.0f64), I.ipt(0.0f64), I.ipt(1.0f64)]))
  +u = SO.unit(M.cross(n, e))
  [u, SO.unit(M.cross(SO.unit(n), u))]

def trig() -> List<&2, List<&2, F64>>:
  [[1.0f64, 0.0f64], [0.7071067811865476f64, 0.7071067811865476f64], [0.0f64, 1.0f64], [F64.neg(0.7071067811865476f64), 0.7071067811865476f64],
    [F64.neg(1.0f64), 0.0f64], [F64.neg(0.7071067811865476f64), F64.neg(0.7071067811865476f64)], [0.0f64, F64.neg(1.0f64)], [0.7071067811865476f64, F64.neg(0.7071067811865476f64)]]

def cpts(ts: List<&2, List<&2, F64>>, +c: List<&2, I.I>, +r: I.I, +u: List<&2, I.I>, +v: List<&2, I.I>) -> List<&2, List<&2, I.I>>:
  match ts:
    case []: []
    case +t <> rest:
      +cs = I.iwiden(I.ipt(X.fn_(t, 0n)), 2.220446049250313e-16f64)
      +sn = I.iwiden(I.ipt(X.fn_(t, 1n)), 2.220446049250313e-16f64)
      X.vadd(c, Mm.vs(r, X.vadd(Mm.vs(cs, u), Mm.vs(sn, v)))) <> cpts(rest, c, r, u, v)

def circ_pts_t(+ts: List<&2, List<&2, F64>>, +c: List<&2, I.I>, +r: I.I, +n: List<&2, I.I>) -> List<&2, List<&2, I.I>>:
  +f = frame(n)
  cpts(ts, c, r, hd(f), hd(drop_n(1n, f)))

def circ_pts(+c: List<&2, I.I>, +r: I.I, +n: List<&2, I.I>) -> List<&2, List<&2, I.I>>:
  circ_pts_t(trig(), c, r, n)

def trig_r(ts: List<&2, List<&2, F64>>, +cd: F64, +sd: F64) -> List<&2, List<&2, F64>>:
  match ts:
    case []: []
    case +t <> rest:
      +c = X.fn_(t, 0n)
      +sn = X.fn_(t, 1n)
      [F64.sub(F64.mul(c, cd), F64.mul(sn, sd)), F64.add(F64.mul(sn, cd), F64.mul(c, sd))] <> trig_r(rest, cd, sd)

def axial(+o: List<&2, I.I>, +a: List<&2, I.I>, +op: List<&2, I.I>) -> List<&2, I.I>:
  +u = SO.unit(a)
  X.vadd(o, Mm.vs(X.vdot(u, X.vsub(op, o)), u))

def hgt(+o: List<&2, I.I>, +a: List<&2, I.I>, +op: List<&2, I.I>) -> I.I:
  X.vdot(SO.unit(a), X.vsub(op, o))

def root0(+w: I.I) -> I.I:
  I.isqrt(X.iof(F64.max(I.i_lo(w), 0.0f64), F64.max(I.i_hi(w), 0.0f64)))

def circs_t(+ts: List<&2, List<&2, F64>>, +op: List<&2, I.I>, +n: List<&2, I.I>, s: M.Im) -> List<&2, List<&2, I.I>>:
  match s:
    case M.M_cy{+o, +a, r}: circ_pts_t(ts, axial(o, a, op), r, n)
    case M.M_co{+o, +a, +k}:
      +h = hgt(o, a, op)
      Bool.pick(List<&2, List<&2, I.I>>, X.ineg_c(h), [], circ_pts_t(ts, axial(o, a, op), I.imul(k, h), n))
    case M.M_sp{+c, +r}:
      +nu = SO.unit(n)
      +d = X.vdot(nu, X.vsub(c, op))
      +w = I.isub(I.isq(r), I.isq(d))
      Bool.pick(List<&2, List<&2, I.I>>, X.ineg_c(w), [], circ_pts_t(ts, X.vsub(c, Mm.vs(d, nu)), root0(w), n))
    case M.M_to{+o, +a, +bigr, +r}:
      +h = hgt(o, a, op)
      +w = I.isub(I.isq(r), I.isq(h))
      +c = axial(o, a, op)
      +q = root0(w)
      Bool.pick(List<&2, List<&2, I.I>>, X.ineg_c(w), [], List.append(&2, List<&2, I.I>, circ_pts_t(ts, c, I.iadd(bigr, q), n), circ_pts_t(ts, c, I.isub(bigr, q), n)))
    case _: []

def circs(+op: List<&2, I.I>, +n: List<&2, I.I>, +s: M.Im) -> List<&2, List<&2, I.I>>:
  circs_t(trig(), op, n, s)

def pl_on(s: M.Im) -> List<&2, I.I>:
  match s:
    case M.M_pl{o, n}: o
    case _: []

def pl_nv(s: M.Im) -> List<&2, I.I>:
  match s:
    case M.M_pl{o, n}: n
    case _: []

def cp_go(ps: List<&2, List<&2, I.I>>, +fa: SO.Fd, +fb: SO.Fd, +csa: List<&2, Eg>, +csb: List<&2, Eg>, +tol: F64,
    +shc: List<&2, R.Cv>, +st: U64) -> U64:
  match ps:
    case []: st
    case +p <> t:
      +r = smp_go([p], False{}, 0u64, fa, fb, csa, csb, tol)
      +ok = Bool.or(U64.is_eq(r, 0u64), Bool.and(U64.is_eq(r, 2u64), un_near(p, shc, tol)))
      cp_go(t, fa, fb, csa, csb, tol, shc, Bool.pick(U64, Bool.or(U64.is_eq(r, 1u64), U64.is_eq(st, 1u64)), 1u64, Bool.pick(U64, ok, st, 2u64)))

def cp_ok(+r: U64, +p: List<&2, I.I>, +shc: List<&2, R.Cv>, +tol: F64) -> Bool:
  Bool.or(U64.is_eq(r, 0u64), Bool.and(U64.is_eq(r, 2u64), un_near(p, shc, tol)))

def cp_side(+p: List<&2, I.I>, +fa: SO.Fd, +fb: SO.Fd, +csa: List<&2, Eg>, +csb: List<&2, Eg>, +tol: F64, +shc: List<&2, R.Cv>) -> U64:
  +r = smp_go([p], False{}, 0u64, fa, fb, csa, csb, tol)
  Bool.pick(U64, U64.is_eq(r, 1u64), 1u64, Bool.pick(U64, cp_ok(r, p, shc, tol), 0u64, 2u64))

def cp_two(un: Bool, +r: U64, +pp: List<&2, I.I>, +pm: List<&2, I.I>, +fa: SO.Fd, +fb: SO.Fd, +csa: List<&2, Eg>, +csb: List<&2, Eg>, +tol: F64,
    +shc: List<&2, R.Cv>) -> U64:
  match un:
    case False{}: r
    case True{}:
      +a = cp_side(pp, fa, fb, csa, csb, tol, shc)
      +b = cp_side(pm, fa, fb, csa, csb, tol, shc)
      Bool.pick(U64, Bool.or(U64.is_eq(a, 1u64), U64.is_eq(b, 1u64)), 1u64, Bool.pick(U64, Bool.and(U64.is_eq(a, 0u64), U64.is_eq(b, 0u64)), 0u64, 2u64))

def cp3_go(ps: List<&2, List<&2, I.I>>, qs: List<&2, List<&2, I.I>>, ms: List<&2, List<&2, I.I>>, +fa: SO.Fd, +fb: SO.Fd, +csa: List<&2, Eg>,
    +csb: List<&2, Eg>, +tol: F64, +shc: List<&2, R.Cv>, +st: U64) -> U64:
  match ps:
    case []: st
    case +p <> t:
      match qs:
        case []: st
        case +q <> qt:
          match ms:
            case []: st
            case +m <> mt:
              +r0 = cp_side(p, fa, fb, csa, csb, tol, shc)
              +r = cp_two(U64.is_eq(r0, 2u64), r0, q, m, fa, fb, csa, csb, tol, shc)
              cp3_go(t, qt, mt, fa, fb, csa, csb, tol, shc, Bool.pick(U64, Bool.or(U64.is_eq(r, 1u64), U64.is_eq(st, 1u64)), 1u64, Bool.pick(U64, U64.is_eq(r, 0u64), st, 2u64)))

def circ_fi(+pl: SO.Fd, +ot: SO.Fd, +fa: SO.Fd, +fb: SO.Fd, +csa: List<&2, Eg>, +csb: List<&2, Eg>, +tol: F64, +ia: Nat, +ib: Nat,
    +shc: List<&2, R.Cv>) -> List<&2, SO.Fi>:
  +pi = SO.fd_im(pl)
  +ps = circs(pl_on(pi), pl_nv(pi), SO.fd_im(ot))
  +qs = circs_t(trig_r(trig(), 0.9999995000000417f64, 0.0009999998333333417f64), pl_on(pi), pl_nv(pi), SO.fd_im(ot))
  +ms = circs_t(trig_r(trig(), 0.9999995000000417f64, F64.neg(0.0009999998333333417f64)), pl_on(pi), pl_nv(pi), SO.fd_im(ot))
  +r = cp3_go(ps, qs, ms, fa, fb, csa, csb, tol, shc, 0u64)
  Bool.pick(List<&2, SO.Fi>, U64.is_eq(r, 0u64), [], fi1(Bool.pick(String, U64.is_eq(r, 1u64), "face-penetration", "face-face-uncertain"), ia, ib))

type RL is Data:
  RL{ al: I.I, be: I.I }

type XC is Data:
  XC{ ps: List<&2, List<&2, I.I>>, bad: Bool }

def i_pos(+x: I.I) -> Bool:
  F64.is_lt(0.0f64, I.i_lo(x))

def i_neg(+x: I.I) -> Bool:
  F64.is_lt(I.i_hi(x), 0.0f64)

def cone_rl(+k: I.I, +d: I.I) -> List<&2, RL>:
  [RL{I.ineg(I.imul(k, d)), k}, RL{I.imul(k, d), I.ineg(k)}]

def prof_co(ok: Bool, +sg: I.I, +k: I.I, +d: I.I) -> Maybe<&2, List<&2, RL>>:
  match ok:
    case False{}: None{}
    case True{}: Some{cone_rl(Bool.pick(I.I, i_pos(sg), k, I.ineg(k)), d)}

def prof(s: M.Im, +o0: List<&2, I.I>, +u: List<&2, I.I>) -> Maybe<&2, List<&2, RL>>:
  match s:
    case M.M_cy{o, a, +r}: Some{[RL{r, I.ipt(0.0f64)}]}
    case M.M_co{+o, +a, +k}:
      +sg = X.vdot(u, SO.unit(a))
      prof_co(Bool.or(i_pos(sg), i_neg(sg)), sg, k, X.vdot(u, X.vsub(o, o0)))
    case _: None{}

def rl_c(gone: Bool, +sure: Bool, +rho: I.I, +c: List<&2, I.I>, +u: List<&2, I.I>, +acc: XC) -> XC:
  match gone:
    case True{}: acc
    case False{}:
      XC{+ps, +bad} = acc
      XC{List.append(&2, List<&2, I.I>, circ_pts(c, rho, u), ps), Bool.or(bad, Bool.not(sure))}

def rl_go(nz: Bool, +par: Bool, +a1: I.I, +b1: I.I, +db: I.I, +da: I.I, +o0: List<&2, I.I>, +u: List<&2, I.I>,
    +acc: XC) -> XC:
  match nz:
    case False{}:
      XC{+ps, +bad} = acc
      XC{ps, Bool.or(bad, Bool.not(par))}
    case True{}:
      +t = I.idiv(da, db)
      +rho = I.iadd(a1, I.imul(b1, t))
      rl_c(i_neg(rho), i_pos(rho), rho, X.vadd(o0, Mm.vs(t, u)), u, acc)

def rl_pt(+p: RL, +q: RL, +o0: List<&2, I.I>, +u: List<&2, I.I>, +acc: XC) -> XC:
  RL{+a1, +b1} = p
  RL{+a2, +b2} = q
  +db = I.isub(b1, b2)
  +da = I.isub(a2, a1)
  rl_go(Bool.or(i_pos(db), i_neg(db)), Bool.or(i_pos(da), i_neg(da)), a1, b1, db, da, o0, u, acc)

def rl_in(qs: List<&2, RL>, +p: RL, +o0: List<&2, I.I>, +u: List<&2, I.I>, +acc: XC) -> XC:
  match qs:
    case []: acc
    case +q <> +t: rl_in(t, p, o0, u, rl_pt(p, q, o0, u, acc))

def rl_out(ps: List<&2, RL>, +qs: List<&2, RL>, +o0: List<&2, I.I>, +u: List<&2, I.I>, +acc: XC) -> XC:
  match ps:
    case []: acc
    case +p <> +t: rl_out(t, qs, o0, u, rl_in(qs, p, o0, u, acc))

def coax_xc(m1: Maybe<&2, List<&2, RL>>, +m2: Maybe<&2, List<&2, RL>>, +o0: List<&2, I.I>, +u: List<&2, I.I>) -> XC:
  match m1:
    case None{}: XC{[], True{}}
    case Some{+l1}:
      match m2:
        case None{}: XC{[], True{}}
        case Some{+l2}: rl_out(l1, l2, o0, u, XC{[], False{}})

def im_o(s: M.Im) -> List<&2, I.I>:
  match s:
    case M.M_cy{+o, a, r}: o
    case M.M_co{+o, a, k}: o
    case M.M_to{+o, a, bigr, r}: o
    case _: []

def im_a(s: M.Im) -> List<&2, I.I>:
  match s:
    case M.M_cy{o, +a, r}: a
    case M.M_co{o, +a, k}: a
    case M.M_to{o, +a, bigr, r}: a
    case _: []

def tl_add(+t: I.I, +l: RL, +o0: List<&2, I.I>, +u: List<&2, I.I>, +acc: XC) -> XC:
  RL{+al, +be} = l
  +rho = I.iadd(al, I.imul(be, t))
  rl_c(i_neg(rho), i_pos(rho), rho, X.vadd(o0, Mm.vs(t, u)), u, acc)

def tl_bad(+acc: XC) -> XC:
  XC{+ps, +bad} = acc
  XC{ps, True{}}

def tl_pick(+k: U64, +tp: I.I, +tm: I.I, +t0: I.I, +l: RL, +o0: List<&2, I.I>, +u: List<&2, I.I>, +acc: XC) -> XC:
  match k:
    case 0u64: acc
    case 1u64: tl_add(tp, l, o0, u, tl_add(tm, l, o0, u, acc))
    case 2u64: tl_add(t0, l, o0, u, acc)
    case _: tl_bad(acc)

def tl_one(+l: RL, +bigr: I.I, +tc: I.I, +r: I.I, +o0: List<&2, I.I>, +u: List<&2, I.I>, +acc: XC) -> XC:
  RL{+al, +be} = l
  +m = I.isub(al, bigr)
  +qa = I.iadd(I.imul(be, be), I.ipt(1.0f64))
  +qb = I.imul(I.ipt(2.0f64), I.isub(I.imul(be, m), tc))
  +qc = I.isub(I.iadd(I.imul(m, m), I.imul(tc, tc)), I.imul(r, r))
  +ac4 = I.imul(I.ipt(4.0f64), I.imul(qa, qc))
  +d = I.isub(I.imul(qb, qb), ac4)
  +s = I.isqrt(I.I{F64.max(0.0f64, I.i_lo(d)), F64.max(0.0f64, I.i_hi(d))})
  +a2 = I.imul(I.ipt(2.0f64), qa)
  +tp = I.idiv(I.iadd(I.ineg(qb), s), a2)
  +tm = I.idiv(I.isub(I.ineg(qb), s), a2)
  +t0 = I.idiv(I.ineg(qb), a2)
  +sc = F64.add(F64.add(I.i_hi(I.imul(qb, qb)), F64.abs(I.i_hi(ac4))), F64.abs(I.i_lo(ac4)))
  +tang = F64.is_le(F64.sub(I.i_hi(d), I.i_lo(d)), F64.mul(1.0e-9f64, sc))
  tl_pick(Bool.pick(U64, i_neg(d), 0u64, Bool.pick(U64, i_pos(d), 1u64, Bool.pick(U64, tang, 2u64, 3u64))), tp, tm, t0, l, o0, u, acc)

def tl_ls(ls: List<&2, RL>, +bigr: I.I, +tc: I.I, +r: I.I, +o0: List<&2, I.I>, +u: List<&2, I.I>, +acc: XC) -> XC:
  match ls:
    case []: acc
    case +l <> +t: tl_ls(t, bigr, tc, r, o0, u, tl_one(l, bigr, tc, r, o0, u, acc))

def tl_xc(m: Maybe<&2, List<&2, RL>>, +tc: I.I, +bigr: I.I, +r: I.I, +o0: List<&2, I.I>, +u: List<&2, I.I>) -> XC:
  match m:
    case None{}: XC{[], True{}}
    case Some{+ls}: tl_ls(ls, bigr, tc, r, o0, u, XC{[], False{}})

def tor_xc2(sa: M.Im, +sb: M.Im, +o0: List<&2, I.I>, +u: List<&2, I.I>) -> XC:
  match sa:
    case M.M_to{+o, a, +bigr, +r}: tl_xc(prof(sb, o0, u), X.vdot(u, X.vsub(o, o0)), bigr, r, o0, u)
    case _: XC{[], True{}}

def tor_xc(sa: M.Im, +sb: M.Im, +o0: List<&2, I.I>, +u: List<&2, I.I>) -> XC:
  match sa:
    case M.M_to{+o, a, +bigr, +r}: tl_xc(prof(sb, o0, u), X.vdot(u, X.vsub(o, o0)), bigr, r, o0, u)
    case _: tor_xc2(sb, sa, o0, u)

def coax_x2(+x: XC, +sa: M.Im, +sb: M.Im, +o0: List<&2, I.I>, +u: List<&2, I.I>) -> XC:
  XC{+ps, +bad} = x
  Bool.pick(XC, bad, tor_xc(sa, sb, o0, u), XC{ps, bad})

def coax_fin(+x: XC, +fa: SO.Fd, +fb: SO.Fd, +csa: List<&2, Eg>, +csb: List<&2, Eg>, +tol: F64, +ia: Nat, +ib: Nat,
    +shc: List<&2, R.Cv>) -> Maybe<&2, List<&2, SO.Fi>>:
  XC{+ps, +bad} = x
  +r = cp_go(ps, fa, fb, csa, csb, tol, shc, 0u64)
  Bool.pick(Maybe<&2, List<&2, SO.Fi>>, bad, None{},
    Some{Bool.pick(List<&2, SO.Fi>, U64.is_eq(r, 0u64), [], fi1(Bool.pick(String, U64.is_eq(r, 1u64), "face-penetration", "face-face-uncertain"), ia, ib))})

def coax_m(+fa: SO.Fd, +fb: SO.Fd, +csa: List<&2, Eg>, +csb: List<&2, Eg>, +tol: F64, +ia: Nat, +ib: Nat,
    +shc: List<&2, R.Cv>) -> Maybe<&2, List<&2, SO.Fi>>:
  +o0 = im_o(SO.fd_im(fa))
  +u = SO.unit(im_a(SO.fd_im(fa)))
  coax_fin(coax_x2(coax_xc(prof(SO.fd_im(fa), o0, u), prof(SO.fd_im(fb), o0, u), o0, u), SO.fd_im(fa), SO.fd_im(fb), o0, u), fa, fb, csa, csb, tol, ia, ib, shc)

def coax_or(m: Maybe<&2, List<&2, SO.Fi>>, +fa: SO.Fd, +fb: SO.Fd, +x: Fg, +y: Fg, +te: B.Tb<&2, Eg>, +tol: F64,
    +ia: Nat, +ib: Nat, +cross: Bool) -> List<&2, SO.Fi>:
  match m:
    case Some{+v}: v
    case None{}: ff_or_tr(ff_sph(cross, fa, fb, ia, ib), fa, fb, x, y, te, tol, ia, ib)

def ff_go3(k: U64, +x: Fg, +y: Fg, +te: B.Tb<&2, Eg>, +ia: Nat, +ib: Nat, +tol: F64, +cross: Bool) -> List<&2, SO.Fi>:
  match k:
    case 0u64: []
    case 5u64:
      +fa = fg_fd(x)
      +fb = fg_fd(y)
      coax_or(coax_m(fa, fb, all_cvs(fg_es(x), te), all_cvs(fg_es(y), te), tol, ia, ib, sh_cvs(fg_es(x), fg_es(y), te)), fa, fb, x, y, te, tol, ia, ib, cross)
    case 1u64: ff_ov_x(fg_fd(x), fg_fd(y), ia, ib, cross)
    case 3u64:
      +fa = fg_fd(x)
      +fb = fg_fd(y)
      circ_fi(fa, fb, fa, fb, all_cvs(fg_es(x), te), all_cvs(fg_es(y), te), tol, ia, ib, sh_cvs(fg_es(x), fg_es(y), te))
    case 4u64:
      +fa = fg_fd(x)
      +fb = fg_fd(y)
      circ_fi(fb, fa, fb, fa, all_cvs(fg_es(y), te), all_cvs(fg_es(x), te), tol, ia, ib, sh_cvs(fg_es(x), fg_es(y), te))
    case _:
      +fa = fg_fd(x)
      +fb = fg_fd(y)
      ff_or_tr(ff_sph(cross, fa, fb, ia, ib), fa, fb, x, y, te, tol, ia, ib)

def ff_go2(far: Bool, +k: U64, +x: Fg, +y: Fg, +te: B.Tb<&2, Eg>, +ia: Nat, +ib: Nat, +tol: F64, +cross: Bool) -> List<&2, SO.Fi>:
  match far:
    case True{}: []
    case False{}: ff_go3(k, x, y, te, ia, ib, tol, cross)

def ff_go(k: U64, +x: Fg, +y: Fg, +te: B.Tb<&2, Eg>, +ia: Nat, +ib: Nat, +tol: F64, +cross: Bool) -> List<&2, SO.Fi>:
  ff_go2(sph_far(cross, fg_fd(x), fg_fd(y)), k, x, y, te, ia, ib, tol, cross)

def hx_same_hx(+wa: G.Helicoid, +wb: G.Helicoid) -> Bool:
  G.Hx{+oa, ua, va, +aa, +ca, ra, za, dra, dza} = wa
  G.Hx{+ob, ub, vb, +ab, +cb, rb, zb, drb, dzb} = wb
  Bool.and(F64.is_lt(KS.dlen(KS.cross(aa, ab)), 1.0e-6f64),
    Bool.and(F64.is_lt(KS.dlen(KS.cross(KS.psub(ob, oa), aa)), 1.0e-6f64), F64.is_lt(F64.abs(F64.sub(F64.abs(ca), F64.abs(cb))), 1.0e-9f64)))

def hx_pl_end_m(m: Maybe<&2, G.Plane3>, +w: G.Helicoid, +z0: F64, +z1: F64) -> Bool:
  match m:
    case Some{pl}:
      G.Pl{+op, +up, +vp} = pl
      G.Hx{+o, u, v, +a, c, r0, hz0, dr, dz} = w
      +n = KS.dunit(KS.cross(up, vp))
      +par = F64.is_lt(KS.dlen(KS.cross(n, a)), 1.0e-6f64)
      +zp = KS.dot(KS.psub(op, o), a)
      Bool.and(par, Bool.or(F64.is_le(F64.abs(F64.sub(zp, z0)), 1.0e-6f64), F64.is_le(F64.abs(F64.sub(zp, z1)), 1.0e-6f64)))
    case None{}: False{}

def hx_pl_end(+g: G.GVal, +w: G.Helicoid, +z0: F64, +z1: F64) -> Bool:
  hx_pl_end_m(gv_pl(g), w, z0, z1)

def ff_hx_clr(skip: Bool, +wa: G.Helicoid, +z0: F64, +z1: F64, +bx: List<&2, I.I>, +ia: Nat, +ib: Nat) -> List<&2, SO.Fi>:
  match skip:
    case True{}: []
    case False{}: Bool.pick(List<&2, SO.Fi>, HX.hx_shell_clear_bx(wa, z0, z1, bx), [], fi1("face-penetration", ia, ib))

def ff_hx_other_m(mb: Maybe<&2, UvHx>, +wa: G.Helicoid, +z0: F64, +z1: F64, +fb: SO.Fd, +ia: Nat, +ib: Nat) -> List<&2, SO.Fi>:
  match mb:
    case Some{UH{+gwb, zb0, zb1}}: ff_hx_clr(hx_same_hx(wa, HX.hx_unbox(gwb)), wa, z0, z1, SO.fd_bx(fb), ia, ib)
    case None{}: ff_hx_clr(hx_pl_end(SO.fd_g(fb), wa, z0, z1), wa, z0, z1, SO.fd_bx(fb), ia, ib)

def ff_uv_m(ma: Maybe<&2, UvHx>, mb: Maybe<&2, UvHx>, +x: Fg, +y: Fg, +te: B.Tb<&2, Eg>, +ia: Nat, +ib: Nat, +tol: F64, +cross: Bool) -> List<&2, SO.Fi>:
  match ma:
    case Some{UH{+gwa, +z0, +z1}}: ff_hx_other_m(mb, HX.hx_unbox(gwa), z0, z1, fg_fd(y), ia, ib)
    case None{}:
      match mb:
        case Some{UH{+gwb, +zb0, +zb1}}: ff_hx_other_m(None{}, HX.hx_unbox(gwb), zb0, zb1, fg_fd(x), ia, ib)
        case None{}: ff_go(ff_code(Y.flat_pl(SO.fd_g(fg_fd(x))), Y.flat_pl(SO.fd_g(fg_fd(y)))), x, y, te, ia, ib, tol, cross)

def ff(+x: Fg, +y: Fg, +te: B.Tb<&2, Eg>, +ia: Nat, +ib: Nat, +tol: F64, +cross: Bool) -> List<&2, SO.Fi>:
  ff_uv_m(uv_hx(Mm.fc_uv(SO.fd_fc(fg_fd(x)))), uv_hx(Mm.fc_uv(SO.fd_fc(fg_fd(y)))), x, y, te, ia, ib, tol, cross)

def chk_ee(+a: Nat, +b: Nat, +te: B.Tb<&2, Eg>, +tol: F64, +sfs: B.Tb<&2, List<&2, SO.Fd>>, +sbx: B.Tb<&2, List<&2, I.I>>) -> Fs:
  +x = B.tb_get(Eg, te, U32.from_nat(a))
  +y = B.tb_get(Eg, te, U32.from_nat(b))
  Fs{ee(x, y, a, b, tol, Bool.not(Nat.is_eq(eg_so(x), eg_so(y))), sfs, sbx)}

def chk_ef(+a: Nat, +b: Nat, +te: B.Tb<&2, Eg>, +tf: B.Tb<&2, Fg>, +tef: B.Tb<&2, List<&2, Nat>>, +tol: F64,
    +sfs: B.Tb<&2, List<&2, SO.Fd>>) -> Fs:
  +x = B.tb_get(Eg, te, U32.from_nat(a))
  +f = B.tb_get(Fg, tf, U32.from_nat(b))
  Fs{ef(x, f, B.tb_get(List<&2, Nat>, tef, U32.from_nat(a)), tf, a, b, tol,
    Bool.not(Nat.is_eq(eg_so(x), fg_so(f))), B.tb_get(List<&2, SO.Fd>, sfs, U32.from_nat(fg_so(f))))}

def chk_ff(+a: Nat, +b: Nat, +tf: B.Tb<&2, Fg>, +te: B.Tb<&2, Eg>, +tol: F64) -> Fs:
  +x = B.tb_get(Fg, tf, U32.from_nat(a))
  +y = B.tb_get(Fg, tf, U32.from_nat(b))
  Fs{ff(x, y, te, a, b, tol, Bool.not(Nat.is_eq(fg_so(x), fg_so(y))))}

def chk_k(k: U64, +a: Nat, +b: Nat, +te: B.Tb<&2, Eg>, +tf: B.Tb<&2, Fg>, +tef: B.Tb<&2, List<&2, Nat>>, +tol: F64,
    +sfs: B.Tb<&2, List<&2, SO.Fd>>, +sbx: B.Tb<&2, List<&2, I.I>>) -> Fs:
  match k:
    case 0u64: chk_ee(a, b, te, tol, sfs, sbx)
    case 1u64: chk_ef(a, b, te, tf, tef, tol, sfs)
    case _: chk_ff(a, b, tf, te, tol)

def chk(c: Cx, p: Pr) -> Fs:
  Cx{te, tf, tef, tol, ns, sfs, sbx} = c
  Pr{k, a, b} = p
  chk_k(k, a, b, te, tf, tef, tol, sfs, sbx)

def fs_cat(xs: List<&2, Fs>) -> List<&2, SO.Fi>:
  match xs:
    case []: []
    case x <> t:
      Fs{f} = x
      List.append(&2, SO.Fi, f, fs_cat(t))

def un_es(es: List<&2, Eg>, +i: Nat) -> List<&2, SO.Fi>:
  match es:
    case []: []
    case +e <> t:
      +rest = un_es(t, Nat.add(i, 1n))
      Bool.pick(List<&2, SO.Fi>, U64.is_eq(eg_u(e), 2u64), SO.Fi{"edge-check-unsupported", i, i} <> rest, rest)

def un_fs(fs: List<&2, Fg>, +i: Nat) -> List<&2, SO.Fi>:
  match fs:
    case []: []
    case +f <> t:
      +rest = un_fs(t, Nat.add(i, 1n))
      +d = fg_fd(f)
      Bool.pick(List<&2, SO.Fi>, Bool.and(SO.fd_ok(d), Nat.is_eq(List.length(&2, I.I, SO.fd_bx(d)), 3n)), rest, SO.Fi{"face-check-unsupported", i, i} <> rest)

def tol_of(+bb: List<&2, I.I>) -> F64:
  F64.mul(F64.add(X.vwid(bb), 1.0f64), 9.313225746154785e-10f64)

def eg_dflt(+ns: Nat) -> Eg:
  Eg{[], G.Dom{0.0f64, 1.0f64}, 0n, 0n, [], [], cv0(), [], 1u64, ns}

def fd_dflt() -> SO.Fd:
  SO.fd_dflt()

def fg_dflt(+ns: Nat) -> Fg:
  Fg{fd_dflt(), [], [], ns, 0.0f64}

def es_ef(es: List<&2, Nat>, +f: Nat, +acc: List<&2, Ef>) -> List<&2, Ef>:
  match es:
    case []: acc
    case e <> t: es_ef(t, f, Ef{e, f} <> acc)

def fg_efs(fs: List<&2, Fg>, +i: Nat, +acc: List<&2, Ef>) -> List<&2, Ef>:
  match fs:
    case []: acc
    case +f <> t: fg_efs(t, Nat.add(i, 1n), es_ef(fg_es(f), i, acc))

def ef_add(xs: List<&2, Ef>, +tb: B.Tb<&2, List<&2, Nat>>) -> B.Tb<&2, List<&2, Nat>>:
  match xs:
    case []: tb
    case x <> t:
      Ef{+e, f} = x
      +k = U32.from_nat(e)
      ef_add(t, B.tb_set(List<&2, Nat>, tb, k, f <> B.tb_get(List<&2, Nat>, tb, k)))

def tef_of(+n: Nat, +fgs: List<&2, Fg>) -> B.Tb<&2, List<&2, Nat>>:
  ef_add(fg_efs(fgs, 0n, []), B.tb_of(List<&2, Nat>, B.rep_n(List<&2, Nat>, n, []), []))

def eg_tag(e: Eg, +so: Nat) -> Eg:
  Eg{g, d, a, b, pa, pb, c, bx, u, s} = e
  Eg{g, d, a, b, pa, pb, c, bx, u, so}

def eg_so_of(fs: List<&2, Nat>, +tf: B.Tb<&2, Fg>, +nso: Nat) -> Nat:
  match fs:
    case []: nso
    case f <> t: fg_so(B.tb_get(Fg, tf, U32.from_nat(f)))

def egs_tag(es: List<&2, Eg>, +tef: B.Tb<&2, List<&2, Nat>>, +tf: B.Tb<&2, Fg>, +nso: Nat, +at: Nat) -> List<&2, Eg>:
  match es:
    case []: []
    case e <> t:
      eg_tag(e, eg_so_of(B.tb_get(List<&2, Nat>, tef, U32.from_nat(at)), tf, nso)) <>
        egs_tag(t, tef, tf, nso, Nat.add(at, 1n))

def fds_of_so(fs: List<&2, Fg>, +so: Nat) -> List<&2, SO.Fd>:
  match fs:
    case []: []
    case +f <> t:
      +rest = fds_of_so(t, so)
      Bool.pick(List<&2, SO.Fd>, Nat.is_eq(fg_so(f), so), fg_fd(f) <> rest, rest)

def sfs_go(+fgs: List<&2, Fg>, rem: Nat, +at: Nat) -> List<&2, List<&2, SO.Fd>>:
  match rem:
    case 0n: []
    case 1n+m: fds_of_so(fgs, at) <> sfs_go(fgs, m, Nat.add(at, 1n))

def sbx_go(ls: List<&2, List<&2, SO.Fd>>) -> List<&2, List<&2, I.I>>:
  match ls:
    case []: []
    case +h <> t: SO.bbox(h, []) <> sbx_go(t)

def mk_cx(+egs: List<&2, Eg>, +fgs: List<&2, Fg>, +tol: F64, +nso: Nat) -> Cx:
  +tf = B.tb_of(Fg, fgs, fg_dflt(nso))
  +tef = tef_of(List.length(&2, Eg, egs), fgs)
  +sl = sfs_go(fgs, Nat.add(nso, 1n), 0n)
  Cx{B.tb_of(Eg, egs_tag(egs, tef, tf, nso, 0n), eg_dflt(nso)), tf, tef, tol, nso, B.tb_of(List<&2, SO.Fd>, sl, []),
    B.tb_of(List<&2, I.I>, sbx_go(sl), [])}

def its_of(+egs: List<&2, Eg>, +fgs: List<&2, Fg>) -> List<&2, It>:
  it_so(B.msort(~It, ~it_cmp, List.append(&2, It, ed_its(egs, 0n), fa_its(fgs, 0n))))

def run_prs(+cx: Cx, +prs: List<&2, Pr>) -> List<&2, SO.Fi>:
  fs_cat(B.pmap_g(~Pr, ~Cx, ~Fs, ~chk, 2, cx, prs))

def tg_at(+tg: B.Tb<&2, U64>, +i: Nat) -> U64:
  B.tb_get(U64, tg, U32.from_nat(i))

def oz_at(+oz: B.Tb<&2, Bool>, +i: Nat) -> Bool:
  B.tb_get(Bool, oz, U32.from_nat(i))

def pair_skip(+ta: U64, +sa: U64, +oa: Bool, +tb: U64, +sb: U64, +ob: Bool) -> Bool:
  +same_exact = Bool.not(U64.is_eq(U64.and(ta, tb), 0u64))
  +a_out = Bool.and(oa, Bool.not(U64.is_eq(U64.and(ta, sb), 0u64)))
  +b_out = Bool.and(ob, Bool.not(U64.is_eq(U64.and(tb, sa), 0u64)))
  Bool.or(same_exact, Bool.or(a_out, b_out))

def pr_keep_z(k: U64, +a: Nat, +b: Nat, +tg: B.Tb<&2, U64>, +te: B.Tb<&2, U64>, +em: B.Tb<&2, U64>,
    +st: B.Tb<&2, U64>, +oze: B.Tb<&2, Bool>, +ozf: B.Tb<&2, Bool>) -> Bool:
  match k:
    case 0u64: Bool.not(pair_skip(tg_at(te, a), tg_at(te, a), False{}, tg_at(te, b), tg_at(te, b), False{}))
    case 2u64: Bool.not(pair_skip(tg_at(tg, a), tg_at(st, a), oz_at(ozf, a), tg_at(tg, b), tg_at(st, b), oz_at(ozf, b)))
    case _:
      +ea = U64.or(tg_at(te, a), tg_at(em, a))
      Bool.not(pair_skip(ea, ea, oz_at(oze, a), tg_at(tg, b), tg_at(st, b), oz_at(ozf, b)))

def keep_new_z(ps: List<&2, Pr>, +tg: B.Tb<&2, U64>, +te: B.Tb<&2, U64>, +em: B.Tb<&2, U64>,
    +st: B.Tb<&2, U64>, +oze: B.Tb<&2, Bool>, +ozf: B.Tb<&2, Bool>) -> List<&2, Pr>:
  match ps:
    case []: []
    case +p <> +t:
      Pr{+k, +a, +b} = p
      +rest = keep_new_z(t, tg, te, em, st, oze, ozf)
      Bool.pick(List<&2, Pr>, pr_keep_z(k, a, b, tg, te, em, st, oze, ozf), p <> rest, rest)

def pr_keep(k: U64, +a: Nat, +b: Nat, +tg: B.Tb<&2, U64>, +te: B.Tb<&2, U64>, +em: B.Tb<&2, U64>) -> Bool:
  match k:
    case 0u64: U64.is_eq(U64.and(tg_at(te, a), tg_at(te, b)), 0u64)
    case 2u64: U64.is_eq(U64.and(tg_at(tg, a), tg_at(tg, b)), 0u64)
    case _: U64.is_eq(U64.and(tg_at(em, a), tg_at(tg, b)), 0u64)

def keep_new(ps: List<&2, Pr>, +tg: B.Tb<&2, U64>, +te: B.Tb<&2, U64>, +em: B.Tb<&2, U64>) -> List<&2, Pr>:
  match ps:
    case []: []
    case +p <> +t:
      Pr{+k, +a, +b} = p
      +rest = keep_new(t, tg, te, em)
      Bool.pick(List<&2, Pr>, pr_keep(k, a, b, tg, te, em), p <> rest, rest)

def em_es(es: List<&2, Nat>, +t: U64, +m: B.Tb<&2, U64>) -> B.Tb<&2, U64>:
  match es:
    case []: m
    case +e <> r: em_es(r, t, B.tb_set(U64, m, U32.from_nat(e), U64.or(tg_at(m, e), t)))

def em_fs(fs: List<&2, Fg>, +tg: B.Tb<&2, U64>, +i: Nat, +m: B.Tb<&2, U64>) -> B.Tb<&2, U64>:
  match fs:
    case []: m
    case +f <> r: em_fs(r, tg, Nat.add(i, 1n), em_es(fg_es(f), tg_at(tg, i), m))

def zl_eg(es: List<&2, Eg>) -> List<&2, U64>:
  match es:
    case []: []
    case e <> r: 0u64 <> zl_eg(r)

def em_of(+egs: List<&2, Eg>, +fgs: List<&2, Fg>, +tg: B.Tb<&2, U64>) -> B.Tb<&2, U64>:
  em_fs(fgs, tg, 0n, B.tb_of(U64, zl_eg(egs), 0u64))

def oz_bx_disj(ok: Bool, +bx: List<&2, I.I>, +zb: List<&2, I.I>) -> Bool:
  match ok:
    case False{}: False{}
    case True{}: X.vdisj(bx, zb)

def oze_go(es: List<&2, Eg>, +zb: List<&2, I.I>) -> List<&2, Bool>:
  match es:
    case []: []
    case +e <> r:
      +bx = eg_bx(e)
      oz_bx_disj(Nat.is_eq(List.length(&2, I.I, bx), 3n), bx, zb) <> oze_go(r, zb)

def ozf_go(fs: List<&2, Fg>, +zb: List<&2, I.I>) -> List<&2, Bool>:
  match fs:
    case []: []
    case +f <> r:
      +bx = SO.fd_bx(fg_fd(f))
      oz_bx_disj(Nat.is_eq(List.length(&2, I.I, bx), 3n), bx, zb) <> ozf_go(r, zb)

def oze_of(on: Bool, +egs: List<&2, Eg>, +zb: List<&2, I.I>) -> B.Tb<&2, Bool>:
  match on:
    case False{}: B.tb_of(Bool, [], False{})
    case True{}: B.tb_of(Bool, oze_go(egs, zb), False{})

def ozf_of(on: Bool, +fgs: List<&2, Fg>, +zb: List<&2, I.I>) -> B.Tb<&2, Bool>:
  match on:
    case False{}: B.tb_of(Bool, [], False{})
    case True{}: B.tb_of(Bool, ozf_go(fgs, zb), False{})

def emb_go_z(+egs: List<&2, Eg>, +fgs: List<&2, Fg>, +tol: F64, +nso: Nat, +tg: List<&2, U64>, +et: List<&2, U64>,
    +st: List<&2, U64>, +zb: List<&2, I.I>) -> List<&2, SO.Fi>:
  +tgb = B.tb_of(U64, tg, 0u64)
  +has_z = Nat.is_eq(List.length(&2, I.I, zb), 3n)
  List.append(&2, SO.Fi, List.append(&2, SO.Fi, un_es(egs, 0n), un_fs(fgs, 0n)),
    run_prs(mk_cx(egs, fgs, tol, nso), keep_new_z(sweep(its_of(egs, fgs)), tgb, B.tb_of(U64, et, 0u64),
      em_of(egs, fgs, tgb), B.tb_of(U64, st, 0u64), oze_of(has_z, egs, zb), ozf_of(has_z, fgs, zb))))

def pr_so(k: U64, +a: Nat, +b: Nat, +te: B.Tb<&2, Eg>, +tf: B.Tb<&2, Fg>) -> Bool:
  match k:
    case 0u64: Bool.not(Nat.is_eq(eg_so(B.tb_get(Eg, te, U32.from_nat(a))), eg_so(B.tb_get(Eg, te, U32.from_nat(b)))))
    case 1u64: Bool.not(Nat.is_eq(eg_so(B.tb_get(Eg, te, U32.from_nat(a))), fg_so(B.tb_get(Fg, tf, U32.from_nat(b)))))
    case _: Bool.not(Nat.is_eq(fg_so(B.tb_get(Fg, tf, U32.from_nat(a))), fg_so(B.tb_get(Fg, tf, U32.from_nat(b)))))

def keep_cross(ps: List<&2, Pr>, +te: B.Tb<&2, Eg>, +tf: B.Tb<&2, Fg>) -> List<&2, Pr>:
  match ps:
    case []: []
    case +p <> +t:
      Pr{+k, +a, +b} = p
      +rest = keep_cross(t, te, tf)
      Bool.pick(List<&2, Pr>, pr_so(k, a, b, te, tf), p <> rest, rest)

def cross_go(+cx: Cx, +its: List<&2, It>) -> List<&2, SO.Fi>:
  Cx{+te, +tf, tef, tol, ns, sfs, sbx} = cx
  run_prs(cx, keep_cross(sweep(its), te, tf))

def emb_cross(+b: Ty.Brep, +fds: List<&2, SO.Fd>) -> List<&2, SO.Fi>:
  +x = Ty.ix_of(b)
  +egs = egs_go(Ty.brep_es(b), Ty.ix_tv(x))
  +fgs = shs_fg(Ty.brep_shs(b), x, fds, Ty.shmap_of(b), 0n)
  cross_go(mk_cx(egs, fgs, tol_of(SO.bbox(fds, [])), List.length(&2, Ty.Solid, Ty.brep_sos(b))), its_of(egs, fgs))

def emb_fi_z(+b: Ty.Brep, +fds: List<&2, SO.Fd>, +tg: List<&2, U64>, +et: List<&2, U64>, +st: List<&2, U64>, +zb: List<&2, I.I>) -> List<&2, SO.Fi>:
  +x = Ty.ix_of(b)
  emb_go_z(egs_go(Ty.brep_es(b), Ty.ix_tv(x)), shs_fg(Ty.brep_shs(b), x, fds, Ty.shmap_of(b), 0n),
    tol_of(SO.bbox(fds, [])), List.length(&2, Ty.Solid, Ty.brep_sos(b)), tg, et, st, zb)

def emb_fi_t(+b: Ty.Brep, +fds: List<&2, SO.Fd>, +tg: List<&2, U64>, +et: List<&2, U64>) -> List<&2, SO.Fi>:
  emb_fi_z(b, fds, tg, et, [], [])

def emb_fi(+b: Ty.Brep, +fds: List<&2, SO.Fd>) -> List<&2, SO.Fi>:
  emb_fi_t(b, fds, [], [])
