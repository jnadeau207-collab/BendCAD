import Base
import ../c04/types.bend as Ty
import ../c01/types.bend as V
import ../c06/iv.bend as I
import ../c06/model.bend as M
import ../c07/sol.bend as SO
import ../c07/im.bend as Im
import ../c07/mem.bend as Mm
import ../c07/rb.bend as R
import ../c07/ivx.bend as X
import ../c08/bool.bend as BO
import ./qaccel.bend as QA
import ../c07/xs.bend as Q
import ../c03/types.bend as G
import ../k1/sf.bend as KS
import ../c07/bp.bend as BP
import ../c07/hx.bend as HX
import ../base/par.bend as B

type Bd is Data:
  Bd{ p: I.I, h: I.I }

def iabs(+a: I.I) -> I.I:
  I.I{+lo, +hi} = a
  Bool.pick(I.I, F64.is_le(0.0f64, lo), a,
    Bool.pick(I.I, F64.is_le(hi, 0.0f64), I.ineg(a), I.I{0.0f64, F64.max(F64.neg(lo), hi)}))

def pos(+a: I.I) -> I.I:
  I.I{+lo, +hi} = a
  I.I{F64.max(lo, 0.0f64), F64.max(hi, 0.0f64)}

def ax_h(+o: List<&2, I.I>, +a: List<&2, I.I>, +p: List<&2, I.I>) -> I.I:
  I.idiv(X.vdot(a, X.vsub(p, o)), I.isqrt(X.vdot(a, a)))

def nsq(+v: List<&2, I.I>) -> I.I:
  I.iadd(I.iadd(I.isq(X.vn(v, 0n)), I.isq(X.vn(v, 1n))), I.isq(X.vn(v, 2n)))

def ax_rho(+o: List<&2, I.I>, +a: List<&2, I.I>, +p: List<&2, I.I>) -> I.I:
  I.idiv(I.isqrt(nsq(Im.cross(a, X.vsub(p, o)))), I.isqrt(nsq(a)))

def sdist(s: Im.Im, +p: List<&2, I.I>) -> F64:
  match s:
    case Im.M_pl{o, +n}: I.i_lo(iabs(I.idiv(X.vdot(n, X.vsub(p, o)), I.isqrt(X.vdot(n, n)))))
    case Im.M_sp{o, r}: I.i_lo(iabs(I.isub(I.isqrt(nsq(X.vsub(p, o))), r)))
    case Im.M_cy{+o, +a, r}: I.i_lo(iabs(I.isub(ax_rho(o, a, p), r)))
    case Im.M_co{+o, +a, +k}:
      I.i_lo(iabs(I.idiv(I.isub(ax_rho(o, a, p), I.imul(iabs(k), iabs(ax_h(o, a, p)))), I.isqrt(I.iadd(I.ipt(1.0f64), I.isq(k))))))
    case Im.M_to{+o, +a, bigr, r}:
      I.i_lo(iabs(I.isub(I.isqrt(I.iadd(I.isq(I.isub(ax_rho(o, a, p), bigr)), I.isq(ax_h(o, a, p)))), r)))
    case Im.M_no{}: 0.0f64

def gap1(+a: I.I, +b: I.I) -> F64:
  F64.max(0.0f64, F64.max(F64.sub(I.i_lo(a), I.i_hi(b)), F64.sub(I.i_lo(b), I.i_hi(a))))

def box_gap(+a: List<&2, I.I>, +b: List<&2, I.I>) -> F64:
  +gx = gap1(X.vn(a, 0n), X.vn(b, 0n))
  +gy = gap1(X.vn(a, 1n), X.vn(b, 1n))
  +gz = gap1(X.vn(a, 2n), X.vn(b, 2n))
  I.i_lo(I.isqrt(I.iadd(I.iadd(I.isq(I.ipt(gx)), I.isq(I.ipt(gy))), I.isq(I.ipt(gz)))))

def rr_all() -> I.I:
  I.I{0.0f64, V.dbl_max()}

def vlen_hi(+v: List<&2, I.I>) -> F64:
  I.i_hi(I.isqrt(pos(X.vdot(v, v))))

def vlen_lo(+v: List<&2, I.I>) -> F64:
  I.i_lo(I.isqrt(pos(X.vdot(v, v))))

def slack(+so: List<&2, I.I>, +sa: List<&2, I.I>, +o: List<&2, I.I>, +a: List<&2, I.I>, +bx: List<&2, I.I>) -> F64:
  +sn = F64.div(vlen_hi(Im.cross(a, sa)), F64.mul(vlen_lo(a), vlen_lo(sa)))
  +e = F64.div(vlen_hi(Im.cross(X.vsub(so, o), a)), vlen_lo(a))
  F64.add(e, F64.mul(sn, F64.add(vlen_hi(X.vsub(bx, o)), vlen_hi(X.vsub(so, o)))))

def widen(+x: I.I, +e: F64) -> I.I:
  I.I{F64.sub(I.i_lo(x), e), F64.add(I.i_hi(x), e)}

def band(+p: I.I, +q: I.I, +h: I.I) -> List<&2, Bd>:
  +lo = F64.max(I.i_lo(p), I.i_lo(q))
  +hi = F64.min(I.i_hi(p), I.i_hi(q))
  Bool.pick(List<&2, Bd>, F64.is_le(lo, hi), [Bd{I.I{lo, hi}, h}], [])

def tor_bands(+hh: I.I, +bigr: I.I, +r: I.I, +e: F64, +p: I.I, +h: I.I) -> List<&2, Bd>:
  +q = I.isqrt(pos(I.isub(I.isq(r), I.isq(hh))))
  List.append(&2, Bd, band(widen(I.isub(bigr, q), e), p, h), band(widen(I.iadd(bigr, q), e), p, h))
def bands_go(s: Im.Im, +o: List<&2, I.I>, +a: List<&2, I.I>, +bx: List<&2, I.I>, +h: I.I, +p: I.I) -> List<&2, Bd>:
  match s:
    case Im.M_cy{+so, +sa, +r}: band(widen(r, slack(so, sa, o, a, bx)), p, h)
    case Im.M_pl{+op, +n}:
      +sn = F64.div(vlen_hi(Im.cross(a, n)), F64.mul(vlen_lo(a), vlen_lo(n)))
      [Bd{p, I.I{F64.max(I.i_lo(h), I.i_lo(widen(ax_h(o, a, op), F64.mul(sn, vlen_hi(X.vsub(bx, op)))))), F64.min(I.i_hi(h), I.i_hi(widen(ax_h(o, a, op), F64.mul(sn, vlen_hi(X.vsub(bx, op))))))}}]
    case Im.M_co{+so, +sa, +k}:
      +hh = widen(I.isub(h, ax_h(o, a, so)), slack(so, sa, o, a, bx))
      band(widen(I.imul(iabs(k), iabs(hh)), F64.mul(F64.add(1.0f64, I.i_hi(iabs(k))), slack(so, sa, o, a, bx))), p, h)
    case Im.M_to{+so, +sa, +bigr, +r}:
      +e = slack(so, sa, o, a, bx)
      tor_bands(widen(I.isub(h, ax_h(o, a, so)), e), bigr, r, F64.mul(2.0f64, e), p, h)
    case Im.M_sp{+so, +r}:
      +hh = widen(I.isub(h, ax_h(o, a, so)), slack(so, a, o, a, bx))
      band(widen(I.isqrt(pos(I.isub(I.isq(r), I.isq(hh)))), F64.mul(2.0f64, slack(so, a, o, a, bx))), p, h)
    case Im.M_no{}: [Bd{p, h}]

def bands(s: Im.Im, +o: List<&2, I.I>, +a: List<&2, I.I>, +bx: List<&2, I.I>) -> List<&2, Bd>:
  bands_go(s, o, a, bx, ax_h(o, a, bx), ax_rho(o, a, bx))

def bd_d(+x: Bd, +y: Bd) -> F64:
  Bd{+px, +hx} = x
  Bd{+py, +hy} = y
  I.i_lo(I.isqrt(I.iadd(I.isq(I.ipt(gap1(px, py))), I.isq(I.ipt(gap1(hx, hy))))))

def bd_one(+x: Bd, ys: List<&2, Bd>, +acc: F64) -> F64:
  match ys:
    case []: acc
    case +y <> +t: bd_one(x, t, F64.min(acc, bd_d(x, y)))

def bd_min(xs: List<&2, Bd>, +ys: List<&2, Bd>, +acc: F64) -> F64:
  match xs:
    case []: acc
    case +x <> +t: bd_min(t, ys, bd_one(x, ys, acc))

def mer_ax(+o: List<&2, I.I>, +a: List<&2, I.I>, sa: Im.Im, sb: Im.Im, +ca: List<&2, I.I>, +cb: List<&2, I.I>) -> F64:
  F64.max(0.0f64, bd_min(bands(sa, o, a, ca), bands(sb, o, a, cb), V.dbl_max()))

def mer_b(sa: Im.Im, sb: Im.Im, +ca: List<&2, I.I>, +cb: List<&2, I.I>) -> F64:
  match sb:
    case Im.M_cy{+o, +a, r}: mer_ax(o, a, sa, sb, ca, cb)
    case Im.M_co{+o, +a, k}: mer_ax(o, a, sa, sb, ca, cb)
    case Im.M_to{+o, +a, bigr, r}: mer_ax(o, a, sa, sb, ca, cb)
    case _: 0.0f64

def mer_a(sa: Im.Im, sb: Im.Im, +ca: List<&2, I.I>, +cb: List<&2, I.I>) -> F64:
  match sa:
    case Im.M_cy{+o, +a, r}: mer_ax(o, a, sa, sb, ca, cb)
    case Im.M_co{+o, +a, k}: mer_ax(o, a, sa, sb, ca, cb)
    case Im.M_to{+o, +a, bigr, r}: mer_ax(o, a, sa, sb, ca, cb)
    case _: 0.0f64

def mer(+sa: Im.Im, +sb: Im.Im, +ca: List<&2, I.I>, +cb: List<&2, I.I>) -> F64:
  F64.max(mer_a(sa, sb, ca, cb), mer_b(sa, sb, ca, cb))

def isect(+x: I.I, +y: I.I) -> I.I:
  +lo = F64.max(I.i_lo(x), I.i_lo(y))
  +hi = F64.min(I.i_hi(x), I.i_hi(y))
  Bool.pick(I.I, F64.is_le(lo, hi), I.I{lo, hi}, x)

def tilt(+n: List<&2, I.I>, +a: List<&2, I.I>, +bx: List<&2, I.I>, +op: List<&2, I.I>) -> F64:
  +sn = F64.div(vlen_hi(Im.cross(a, n)), F64.mul(vlen_lo(a), vlen_lo(n)))
  F64.mul(sn, vlen_hi(X.vsub(bx, op)))

def mrect_go(s: Im.Im, +o: List<&2, I.I>, +a: List<&2, I.I>, +bx: List<&2, I.I>, +rr: I.I, +p: I.I, +h: I.I) -> Bd:
  match s:
    case Im.M_cy{+so, +sa, +r}: Bd{isect(isect(p, rr), widen(r, slack(so, sa, o, a, bx))), h}
    case Im.M_pl{+op, +n}: Bd{isect(p, rr), isect(h, widen(ax_h(o, a, op), tilt(n, a, bx, op)))}
    case _: Bd{isect(p, rr), h}

def mrect(s: Im.Im, +o: List<&2, I.I>, +a: List<&2, I.I>, +bx: List<&2, I.I>, +rr: I.I) -> Bd:
  mrect_go(s, o, a, bx, rr, ax_rho(o, a, bx), ax_h(o, a, bx))

type Mc is Data:
  Mc{ ok: Bool, rc: I.I, hc: I.I, r: I.I, e: F64 }

def mc_no() -> Mc:
  Mc{False{}, I.ipt(0.0f64), I.ipt(0.0f64), I.ipt(0.0f64), 0.0f64}

def mcirc(s: Im.Im, +o: List<&2, I.I>, +a: List<&2, I.I>, +bx: List<&2, I.I>) -> Mc:
  match s:
    case Im.M_to{+so, +sa, +bigr, +r}: Mc{True{}, bigr, ax_h(o, a, so), r, F64.mul(2.0f64, slack(so, sa, o, a, bx))}
    case Im.M_sp{+so, +r}: Mc{True{}, I.ipt(0.0f64), ax_h(o, a, so), r, I.i_hi(ax_rho(o, a, so))}
    case _: mc_no()

def far1(+x: I.I, +y: I.I) -> F64:
  F64.max(F64.abs(F64.sub(I.i_hi(x), I.i_lo(y))), F64.abs(F64.sub(I.i_hi(y), I.i_lo(x))))

def dlo2(+x0: I.I, +y0: I.I, +x1: I.I, +y1: I.I) -> F64:
  I.i_lo(I.isqrt(I.iadd(I.isq(I.ipt(gap1(x0, x1))), I.isq(I.ipt(gap1(y0, y1))))))

def dhi2(+x0: I.I, +y0: I.I, +x1: I.I, +y1: I.I) -> F64:
  I.i_hi(I.isqrt(I.iadd(I.isq(I.ipt(far1(x0, x1))), I.isq(I.ipt(far1(y0, y1))))))

def circ_rect(+c: Mc, +q: Bd) -> F64:
  Mc{+ok, +rc, +hc, +r, +e} = c
  Bd{+p, +h} = q
  Bool.pick(F64, ok, F64.max(0.0f64, F64.sub(F64.max(F64.sub(dlo2(rc, hc, p, h), I.i_hi(r)), F64.sub(I.i_lo(r), dhi2(rc, hc, p, h))), e)), 0.0f64)

def circ_circ(+c: Mc, +d: Mc) -> F64:
  Mc{+ok1, +rc1, +hc1, +r1, +e1} = c
  Mc{+ok2, +rc2, +hc2, +r2, +e2} = d
  +lo = dlo2(rc1, hc1, rc2, hc2)
  +hi = dhi2(rc1, hc1, rc2, hc2)
  +sep = F64.sub(lo, F64.add(I.i_hi(r1), I.i_hi(r2)))
  +nest = F64.sub(I.i_lo(iabs(I.isub(r1, r2))), hi)
  Bool.pick(F64, Bool.and(ok1, ok2), F64.max(0.0f64, F64.sub(F64.max(sep, nest), F64.add(e1, e2))), 0.0f64)

type Ml is Data:
  Ml{ ok: Bool, k: I.I, ho: I.I, e: F64 }

def mline(s: Im.Im, +o: List<&2, I.I>, +a: List<&2, I.I>, +bx: List<&2, I.I>) -> Ml:
  match s:
    case Im.M_co{+so, +sa, +k}: Ml{True{}, k, ax_h(o, a, so), F64.mul(2.0f64, slack(so, sa, o, a, bx))}
    case _: Ml{False{}, I.ipt(0.0f64), I.ipt(0.0f64), 0.0f64}

def line_rect(+c: Ml, +q: Bd) -> F64:
  Ml{+ok, +k, +ho, +e} = c
  Bd{+p, +h} = q
  +dh = I.isub(h, ho)
  +g = F64.min(gap1(I.isub(p, I.imul(k, dh)), I.ipt(0.0f64)), gap1(I.iadd(p, I.imul(k, dh)), I.ipt(0.0f64)))
  Bool.pick(F64, ok, F64.max(0.0f64, F64.sub(I.i_lo(I.idiv(I.ipt(g), I.isqrt(I.iadd(I.ipt(1.0f64), I.isq(k))))), e)), 0.0f64)

def m2(+sa: Im.Im, +sb: Im.Im, +o: List<&2, I.I>, +a: List<&2, I.I>, +ca: List<&2, I.I>, +cb: List<&2, I.I>, +ra: I.I, +rb: I.I) -> F64:
  +qa = mrect(sa, o, a, ca, ra)
  +qb = mrect(sb, o, a, cb, rb)
  +ka = mcirc(sa, o, a, ca)
  +kb = mcirc(sb, o, a, cb)
  F64.max(F64.max(F64.max(bd_d(qa, qb), circ_circ(ka, kb)), F64.max(circ_rect(ka, qb), circ_rect(kb, qa))),
    F64.max(line_rect(mline(sa, o, a, ca), qb), line_rect(mline(sb, o, a, cb), qa)))

def m2_of(s: Im.Im, +sa: Im.Im, +sb: Im.Im, +ca: List<&2, I.I>, +cb: List<&2, I.I>, +ra: I.I, +rb: I.I) -> F64:
  match s:
    case Im.M_cy{+o, +a, r}: m2(sa, sb, o, a, ca, cb, ra, rb)
    case Im.M_co{+o, +a, k}: m2(sa, sb, o, a, ca, cb, ra, rb)
    case Im.M_to{+o, +a, bigr, r}: m2(sa, sb, o, a, ca, cb, ra, rb)
    case _: 0.0f64

def mer2(+sa: Im.Im, +sb: Im.Im, +ca: List<&2, I.I>, +cb: List<&2, I.I>, +ra: I.I, +rb: I.I) -> F64:
  F64.max(m2_of(sa, sa, sb, ca, cb, ra, rb), m2_of(sb, sa, sb, ca, cb, ra, rb))

def diag(+a: List<&2, I.I>) -> F64:
  +dx = F64.sub(I.i_hi(X.vn(a, 0n)), I.i_lo(X.vn(a, 0n)))
  +dy = F64.sub(I.i_hi(X.vn(a, 1n)), I.i_lo(X.vn(a, 1n)))
  +dz = F64.sub(I.i_hi(X.vn(a, 2n)), I.i_lo(X.vn(a, 2n)))
  F64.sqrt(F64.add(F64.add(F64.mul(dx, dx), F64.mul(dy, dy)), F64.mul(dz, dz)))

def wid(+a: List<&2, I.I>) -> F64:
  F64.max(F64.sub(I.i_hi(X.vn(a, 0n)), I.i_lo(X.vn(a, 0n))),
    F64.max(F64.sub(I.i_hi(X.vn(a, 1n)), I.i_lo(X.vn(a, 1n))), F64.sub(I.i_hi(X.vn(a, 2n)), I.i_lo(X.vn(a, 2n)))))

def axis_of(+a: List<&2, I.I>) -> Nat:
  +wx = F64.sub(I.i_hi(X.vn(a, 0n)), I.i_lo(X.vn(a, 0n)))
  +wy = F64.sub(I.i_hi(X.vn(a, 1n)), I.i_lo(X.vn(a, 1n)))
  +wz = F64.sub(I.i_hi(X.vn(a, 2n)), I.i_lo(X.vn(a, 2n)))
  Bool.pick(Nat, Bool.and(F64.is_le(wy, wx), F64.is_le(wz, wx)), 0n, Bool.pick(Nat, F64.is_le(wz, wy), 1n, 2n))

def half(+x: I.I, +up: Bool) -> I.I:
  I.I{+lo, +hi} = x
  +m = F64.mul(0.5f64, F64.add(lo, hi))
  Bool.pick(I.I, up, I.I{m, hi}, I.I{lo, m})

def cut(+a: List<&2, I.I>, +k: Nat, +up: Bool) -> List<&2, I.I>:
  [Bool.pick(I.I, Nat.is_eq(k, 0n), half(X.vn(a, 0n), up), X.vn(a, 0n)),
    Bool.pick(I.I, Nat.is_eq(k, 1n), half(X.vn(a, 1n), up), X.vn(a, 1n)),
    Bool.pick(I.I, Nat.is_eq(k, 2n), half(X.vn(a, 2n), up), X.vn(a, 2n))]

def nrm_hi(+v: List<&2, I.I>) -> F64:
  I.i_hi(I.isqrt(pos(X.vdot(v, v))))

type Ph is Data:
  Ph_e{}
  Ph_n{ k: F64, q: F64, w: F64, x: Cb, cs: List<&2, Ph> }

def quant(+k: F64, +eps: F64) -> F64:
  F64.mul(U64.to_f64(F64.to_u64(F64.div(F64.max(k, 0.0f64), eps))), eps)

def first(+ka: F64, +wa: F64, +kb: F64, +wb: F64) -> Bool:
  Bool.or(F64.is_lt(ka, kb), Bool.and(F64.is_eq(ka, kb), F64.is_le(wb, wa)))

def meld_n(le: Bool, +ka: F64, +qa: F64, +wa: F64, +xa: Cb, +ca: List<&2, Ph>, +kb: F64, +qb: F64, +wb: F64, +xb: Cb, +cb: List<&2, Ph>) -> Ph:
  match le:
    case True{}: Ph_n{ka, qa, wa, xa, Ph_n{kb, qb, wb, xb, cb} <> ca}
    case False{}: Ph_n{kb, qb, wb, xb, Ph_n{ka, qa, wa, xa, ca} <> cb}

def meld(a: Ph, +b: Ph) -> Ph:
  match a:
    case Ph_e{}: b
    case Ph_n{+ka, +qa, +wa, +xa, +ca}:
      match b:
        case Ph_e{}: Ph_n{ka, qa, wa, xa, ca}
        case Ph_n{+kb, +qb, +wb, +xb, +cb}: meld_n(first(qa, wa, qb, wb), ka, qa, wa, xa, ca, kb, qb, wb, xb, cb)

def pass1(hs: List<&2, Ph>, +pend: Ph, has: Bool, +acc: List<&2, Ph>) -> List<&2, Ph>:
  match hs:
    case []:
      match has:
        case True{}: pend <> acc
        case False{}: acc
    case +h <> +t:
      match has:
        case True{}: pass1(t, Ph_e{}, False{}, meld(pend, h) <> acc)
        case False{}: pass1(t, h, True{}, acc)

def fold(xs: List<&2, Ph>, +h: Ph) -> Ph:
  match xs:
    case []: h
    case +x <> +t: fold(t, meld(x, h))

def pairs(+hs: List<&2, Ph>) -> Ph:
  fold(pass1(hs, Ph_e{}, False{}, []), Ph_e{})

def ph_all(hs: List<&2, Ph>, +acc: F64) -> F64:
  match hs:
    case []: acc
    case +h <> +t:
      match h:
        case Ph_e{}: ph_all(t, acc)
        case Ph_n{+k, q, w, x, +cs}: ph_all(t, ph_all(cs, F64.min(acc, k)))

def ph_min(+h: Ph, +hi: F64) -> F64:
  ph_all([h], hi)

def mid1(+a: I.I) -> I.I:
  I.ipt(F64.mul(0.5f64, F64.add(I.i_lo(a), I.i_hi(a))))

def mid(+a: List<&2, I.I>) -> List<&2, I.I>:
  [mid1(X.vn(a, 0n)), mid1(X.vn(a, 1n)), mid1(X.vn(a, 2n))]

def on_pt(fin: Bool, +f: SO.Fd, +q: List<&2, I.I>) -> Bool:
  match fin:
    case False{}: False{}
    case True{}: U64.is_eq(Mm.member(SO.fd_fc(f), q, SO.fd_im(f)), 1u64)

def ladd(xs: List<&2, I.I>, ys: List<&2, I.I>) -> List<&2, I.I>:
  match xs:
    case []: ys
    case +x <> +xt:
      match ys:
        case []: x <> xt
        case +y <> +yt: I.iadd(x, y) <> ladd(xt, yt)

def lsc(+s: I.I, xs: List<&2, I.I>) -> List<&2, I.I>:
  match xs:
    case []: []
    case +x <> +t: I.imul(s, x) <> lsc(s, t)

def conv(xs: List<&2, I.I>, +ys: List<&2, I.I>) -> List<&2, I.I>:
  match xs:
    case []: []
    case +x <> +t: ladd(lsc(x, ys), I.ipt(0.0f64) <> conv(t, ys))

def brow(n: Nat, +nn: F64, +k: F64, +c: F64) -> List<&2, F64>:
  match n:
    case 0n: []
    case 1n+(+m): c <> brow(m, nn, F64.add(k, 1.0f64), F64.div(F64.mul(c, F64.sub(nn, k)), F64.add(k, 1.0f64)))

def row(+len: Nat) -> List<&2, F64>:
  brow(len, U64.to_f64(U64.from_nat(Nat.sub(len, 1n))), 0.0f64, 1.0f64)

def bup(xs: List<&2, I.I>, cs: List<&2, F64>) -> List<&2, I.I>:
  match xs:
    case []: []
    case +x <> +t:
      match cs:
        case []: []
        case +c <> +u: I.imul(x, I.ipt(c)) <> bup(t, u)

def bdn(xs: List<&2, I.I>, cs: List<&2, F64>) -> List<&2, I.I>:
  match xs:
    case []: []
    case +x <> +t:
      match cs:
        case []: []
        case +c <> +u: I.idiv(x, I.ipt(c)) <> bdn(t, u)

def bprod(+xs: List<&2, I.I>, +ys: List<&2, I.I>) -> List<&2, I.I>:
  +m = List.length(&2, I.I, xs)
  +n = List.length(&2, I.I, ys)
  bdn(conv(bup(xs, row(m)), bup(ys, row(n))), row(Nat.sub(Nat.add(m, n), 1n)))

def lmag(xs: List<&2, I.I>, +acc: F64) -> F64:
  match xs:
    case []: acc
    case +x <> +t: lmag(t, F64.max(acc, I.i_hi(iabs(x))))

def lwmin(xs: List<&2, I.I>, +acc: F64) -> F64:
  match xs:
    case []: acc
    case +x <> +t: lwmin(t, F64.min(acc, I.i_lo(x)))

def alg_go(+hx: List<&2, I.I>, +hy: List<&2, I.I>, +hz: List<&2, I.I>, +w: List<&2, I.I>, +a: List<&2, I.I>, +r2: I.I) -> I.I:
  +aa = X.vdot(a, a)
  +s = ladd(ladd(bprod(hx, hx), bprod(hy, hy)), bprod(hz, hz))
  +l = ladd(ladd(lsc(X.vn(a, 0n), hx), lsc(X.vn(a, 1n), hy)), lsc(X.vn(a, 2n), hz))
  +f = ladd(ladd(lsc(aa, s), lsc(I.ipt(F64.neg(1.0f64)), bprod(l, l))), lsc(I.ineg(I.imul(r2, aa)), bprod(w, w)))
  +wm = lwmin(w, V.dbl_max())
  +d = I.i_hi(I.idiv(I.ipt(lmag(f, 0.0f64)), I.imul(aa, I.isq(I.ipt(wm)))))
  Bool.pick(I.I, F64.is_lt(0.0f64, wm), I.I{F64.max(0.0f64, I.i_lo(I.isub(r2, I.ipt(d)))), I.i_hi(I.iadd(r2, I.ipt(d)))}, I.I{0.0f64, V.dbl_max()})

def alg_pc(+o: List<&2, I.I>, +a: List<&2, I.I>, +rb: R.Rb, +rm: F64, +t: I.I) -> I.I:
  R.Rb{+x, +y, +z, +w, b} = rb
  +ws = R.rs(w, t)
  +q = alg_go(ladd(R.rs(x, t), lsc(I.ineg(X.vn(o, 0n)), ws)), ladd(R.rs(y, t), lsc(I.ineg(X.vn(o, 1n)), ws)), ladd(R.rs(z, t), lsc(I.ineg(X.vn(o, 2n)), ws)), ws, a, I.isq(I.ipt(rm)))
  I.I{I.i_lo(I.isqrt(I.I{I.i_lo(q), I.i_lo(q)})), I.i_hi(I.isqrt(I.I{I.i_hi(q), I.i_hi(q)}))}

def ihull(+p: I.I, +q: I.I) -> I.I:
  I.I{F64.min(I.i_lo(p), I.i_lo(q)), F64.max(I.i_hi(p), I.i_hi(q))}

def alg_rb(+o: List<&2, I.I>, +a: List<&2, I.I>, +rb: R.Rb, +rm: F64) -> I.I:
  ihull(ihull(alg_pc(o, a, rb, rm, I.I{0.0f64, 0.25f64}), alg_pc(o, a, rb, rm, I.I{0.25f64, 0.5f64})),
    ihull(alg_pc(o, a, rb, rm, I.I{0.5f64, 0.75f64}), alg_pc(o, a, rb, rm, I.I{0.75f64, 1.0f64})))

def alg_rho(+o: List<&2, I.I>, +a: List<&2, I.I>, +c: R.Cv) -> I.I:
  alg_rb(o, a, R.cv_rb(c), I.imid(ax_rho(o, a, R.cv_box(c, I.ipt(0.5f64)))))
type Pc is Data:
  Pc{ t: I.I, d: Nat }

def rmv(+o: List<&2, I.I>, +a: List<&2, I.I>, +c: R.Cv, +t: I.I) -> I.I:
  +rm = ax_rho(o, a, R.cv_box(c, mid1(t)))
  +bx = R.cv_box(c, t)
  +rb = ax_rho(o, a, bx)
  +m = X.vsub(bx, o)
  +d = R.cv_der(c, t)
  +n = I.isub(X.vdot(m, d), I.idiv(I.imul(X.vdot(a, m), X.vdot(a, d)), X.vdot(a, a)))
  +rl = I.i_lo(rb)
  +e = Bool.pick(F64, F64.is_lt(0.0f64, rl), F64.mul(F64.div(I.i_hi(iabs(n)), rl), F64.mul(0.5f64, F64.sub(I.i_hi(t), I.i_lo(t)))), V.dbl_max())
  I.I{F64.max(F64.sub(I.i_lo(rm), e), rl), F64.min(F64.add(I.i_hi(rm), e), I.i_hi(rb))}

def flip(mx: Bool, +v: I.I) -> I.I:
  match mx:
    case True{}: I.I{F64.neg(I.i_hi(v)), F64.neg(I.i_lo(v))}
    case False{}: v

type Es is Data:
  Es{ st: List<&2, Pc>, lb: F64 }

def ebb_step(leaf: Bool, +t: I.I, +d: Nat, +rest: List<&2, Pc>, +lb: F64, +vl: F64) -> Es:
  match leaf:
    case True{}: Es{rest, F64.min(lb, vl)}
    case False{}:
      +h = mid1(t)
      Es{Pc{I.I{I.i_lo(t), I.i_hi(h)}, Nat.sub(d, 1n)} <> Pc{I.I{I.i_lo(h), I.i_hi(t)}, Nat.sub(d, 1n)} <> rest, lb}

def pc_rest(ps: List<&2, Pc>, +mx: Bool, +o: List<&2, I.I>, +a: List<&2, I.I>, +c: R.Cv, +acc: F64) -> F64:
  match ps:
    case []: acc
    case Pc{+t, d} <> +rest: pc_rest(rest, mx, o, a, c, F64.min(acc, I.i_lo(flip(mx, rmv(o, a, c, t)))))

def ebb_end(e: Es, +mx: Bool, +o: List<&2, I.I>, +a: List<&2, I.I>, +c: R.Cv) -> F64:
  match e:
    case Es{st, +lb}: pc_rest(st, mx, o, a, c, lb)

def ebb(fuel: Nat, e: Es, +mx: Bool, +o: List<&2, I.I>, +a: List<&2, I.I>, +c: R.Cv, +ub: F64, +tol: F64) -> F64:
  match fuel:
    case 0n: ebb_end(e, mx, o, a, c)
    case 1n+(+f):
      match e:
        case Es{st, +lb}:
          match st:
            case []: lb
            case Pc{+t, +d} <> +rest:
              +v = flip(mx, rmv(o, a, c, t))
              +ub2 = F64.min(ub, I.i_hi(flip(mx, ax_rho(o, a, R.cv_box(c, mid1(t))))))
              ebb(f, ebb_step(Bool.or(F64.is_le(F64.sub(ub2, tol), I.i_lo(v)), Nat.is_eq(d, 0n)), t, d, rest, lb, I.i_lo(v)), mx, o, a, c, ub2, tol)

def e_ext(tight: Bool, +q: I.I, +mx: Bool, +o: List<&2, I.I>, +a: List<&2, I.I>, +c: R.Cv, +tol: F64) -> F64:
  match tight:
    case True{}: I.i_lo(flip(mx, q))
    case False{}: ebb(256n, Es{[Pc{I.I{0.0f64, 1.0f64}, 24n}], V.dbl_max()}, mx, o, a, c, V.dbl_max(), tol)

def e_one(+mx: Bool, +o: List<&2, I.I>, +a: List<&2, I.I>, +c: R.Cv, +tol: F64) -> F64:
  +q = alg_rho(o, a, c)
  e_ext(F64.is_le(F64.sub(I.i_hi(q), I.i_lo(q)), tol), q, mx, o, a, c, tol)

def es_ext(es: List<&2, Mm.Er>, +mx: Bool, +o: List<&2, I.I>, +a: List<&2, I.I>, +tol: F64, +acc: F64) -> F64:
  match es:
    case []: acc
    case +e <> +t: es_ext(t, mx, o, a, tol, F64.min(acc, e_one(mx, o, a, Mm.er_c(e), tol)))

def pl_rmin(ins: Bool, +es: List<&2, Mm.Er>, +o: List<&2, I.I>, +a: List<&2, I.I>, +tol: F64) -> F64:
  match ins:
    case True{}: 0.0f64
    case False{}: F64.max(0.0f64, es_ext(es, False{}, o, a, tol, V.dbl_max()))

def es_rho(es: List<&2, Mm.Er>, +o: List<&2, I.I>, +a: List<&2, I.I>, +acc: I.I) -> I.I:
  match es:
    case []: acc
    case +e <> +t: es_rho(t, o, a, ihull(acc, alg_rho(o, a, Mm.er_c(e))))

def rr_go(par: Bool, +o: List<&2, I.I>, +a: List<&2, I.I>, +fp: SO.Fd, +op: List<&2, I.I>) -> I.I:
  match par:
    case False{}: rr_all()
    case True{}:
      +p0 = X.vadd(o, Mm.vs(I.idiv(X.vdot(a, X.vsub(op, o)), X.vdot(a, a)), a))
      +es = Mm.fc_es(SO.fd_fc(fp))
      +tol = F64.mul(1.0e-9f64, F64.add(1.0f64, diag(SO.fd_bx(fp))))
      +lo = pl_rmin(Bool.not(U64.is_eq(Mm.member(SO.fd_fc(fp), p0, SO.fd_im(fp)), 0u64)), es, o, a, tol)
      +hi = F64.neg(es_ext(es, True{}, o, a, tol, V.dbl_max()))
      I.I{lo, F64.max(lo, hi)}

def par_ax(+u: List<&2, I.I>, +a: List<&2, I.I>) -> Bool:
  F64.is_le(vlen_hi(Im.cross(a, u)), F64.mul(1.0e-12f64, F64.mul(vlen_lo(a), vlen_lo(u))))

def perp_ax(+u: List<&2, I.I>, +a: List<&2, I.I>) -> Bool:
  F64.is_le(I.i_hi(iabs(X.vdot(a, u))), F64.mul(1.0e-12f64, F64.mul(vlen_lo(a), vlen_lo(u))))

def mr_ext(ok: Bool, +o: List<&2, I.I>, +a: List<&2, I.I>, +f: SO.Fd) -> I.I:
  match ok:
    case False{}: rr_all()
    case True{}: es_rho(Mm.fc_es(SO.fd_fc(f)), o, a, I.I{V.dbl_max(), F64.neg(V.dbl_max())})

def mr_pl(par: Bool, +perp: Bool, +o: List<&2, I.I>, +a: List<&2, I.I>, +f: SO.Fd, +op: List<&2, I.I>) -> I.I:
  match par:
    case True{}: rr_go(True{}, o, a, f, op)
    case False{}: mr_ext(perp, o, a, f)

def f_ne(+f: SO.Fd) -> Bool:
  Nat.is_lt(0n, List.length(&2, Mm.Er, Mm.fc_es(SO.fd_fc(f))))

def mr_rho(s: Im.Im, +o: List<&2, I.I>, +a: List<&2, I.I>, +f: SO.Fd) -> I.I:
  match s:
    case Im.M_pl{+op, +n}: mr_pl(Bool.and(f_ne(f), par_ax(n, a)), Bool.and(f_ne(f), perp_ax(n, a)), o, a, f, op)
    case Im.M_cy{so, +sa, r}: mr_ext(Bool.and(par_ax(sa, a), f_ne(f)), o, a, f)
    case _: rr_all()

def rr_ax(so: Im.Im, +f: SO.Fd) -> I.I:
  match so:
    case Im.M_cy{+o, +a, r}: mr_rho(SO.fd_im(f), o, a, f)
    case Im.M_co{+o, +a, k}: mr_rho(SO.fd_im(f), o, a, f)
    case Im.M_to{+o, +a, bigr, r}: mr_rho(SO.fd_im(f), o, a, f)
    case _: rr_all()

type Sk is Data:
  Sk_pl{ o: V.Point, n: V.Dir }
  Sk_cy{ c: V.Point, a: V.Dir, r: F64 }
  Sk_sp{ c: V.Point, r: F64 }
  Sk_to{ c: V.Point, a: V.Dir, bigr: F64, r: F64 }
  Sk_no{}

type En is Data:
  En_f{ f: SO.Fd }
  En_e{ c: R.Cv, s: Im.Im, k: List<&2, Sk> }
  En_v{}
  En_p{ f: SO.Fd, q: BP.Bq, v: I.I }
  En_hx{ gw: List<&2, G.GVal>, z0: F64, z1: F64, s: I.I }
  En_sh{ gw: List<&2, G.GVal> }

type Cl is Data:
  Cl{ e: En, bx: List<&2, I.I>, t: I.I, st: U64, es: List<&2, Mm.Er> }

type Cb is Data:
  Cb{ a: Cl, b: Cl, ra: I.I, rb: I.I }

type El is Data:
  El{ cs: List<&2, Cl>, ok: Bool, bb: List<&2, I.I> }

type Wp is Data:
  Wp{ ok: Bool, p: List<&2, I.I>, s: F64 }

type Ei is Data:
  Ei{ n: Nat, t: I.I }

def cl_e(c: Cl) -> En:
  Cl{e, bx, t, st, es} = c
  e

def cl_bx(c: Cl) -> List<&2, I.I>:
  Cl{e, bx, t, st, es} = c
  bx

def cl_t(c: Cl) -> I.I:
  Cl{e, bx, t, st, es} = c
  t

def cl_st(c: Cl) -> U64:
  Cl{e, bx, t, st, es} = c
  st

def en_im(e: En) -> Im.Im:
  match e:
    case En_f{f}: SO.fd_im(f)
    case En_e{c, s, ek}: s
    case En_v{}: Im.M_no{}
    case En_p{f, q, v}: Im.M_no{}
    case En_hx{w, z0, z1, s}: Im.M_no{}
    case En_sh{w}: Im.M_no{}

def unit_t() -> I.I:
  I.I{0.0f64, 1.0f64}

def i_any() -> I.I:
  I.I{F64.neg(V.dbl_max()), V.dbl_max()}

def rp(+a: List<&2, I.I>, +m: List<&2, I.I>) -> List<&2, I.I>:
  Im.cross(Im.cross(a, m), a)

def tor_k(far: Bool, +a: List<&2, I.I>, +m: List<&2, I.I>, +c: List<&2, I.I>, +rho: I.I, +bigr: I.I, +g: List<&2, I.I>) -> List<&2, I.I>:
  match far:
    case False{}: g
    case True{}: X.vadd(Mm.vs(I.isub(I.ipt(1.0f64), I.idiv(bigr, rho)), c), Mm.vs(X.vdot(a, m), a))

def tor_n(+o: List<&2, I.I>, +a: List<&2, I.I>, +p: List<&2, I.I>, +bigr: I.I, +r: I.I) -> List<&2, I.I>:
  +m = X.vsub(p, o)
  +c = rp(a, m)
  +rho = I.idiv(I.isqrt(nsq(c)), nsq(a))
  tor_k(F64.is_lt(0.0f64, I.i_lo(rho)), a, m, c, rho, bigr, Im.im_grad(Im.M_to{o, a, bigr, r}, p))

def tgrad(s: Im.Im, +p: List<&2, I.I>) -> List<&2, I.I>:
  match s:
    case Im.M_pl{o, +n}: n
    case Im.M_sp{+o, r}: X.vsub(p, o)
    case Im.M_cy{+o, +a, r}: rp(a, X.vsub(p, o))
    case Im.M_co{+o, +a, +k}: X.vsub(rp(a, X.vsub(p, o)), Mm.vs(I.imul(I.isq(k), X.vdot(a, X.vsub(p, o))), a))
    case Im.M_to{+o, +a, +bigr, +r}: tor_n(o, a, p, bigr, r)
    case Im.M_no{}: [Im.i_all(), Im.i_all(), Im.i_all()]

def inw(+f: SO.Fd, +p: List<&2, I.I>) -> List<&2, I.I>:
  Mm.neg_if(Bool.not(Mm.fc_same(SO.fd_fc(f))), tgrad(SO.fd_im(f), p))

def rad(+o: List<&2, I.I>, +a: List<&2, I.I>, +p: List<&2, I.I>) -> List<&2, I.I>:
  +m = X.vsub(p, o)
  X.vsub(m, Mm.vs(I.idiv(X.vdot(a, m), X.vdot(a, a)), a))

def sd_iv(s: Im.Im, +p: List<&2, I.I>) -> I.I:
  match s:
    case Im.M_pl{+o, +n}: I.idiv(X.vdot(n, X.vsub(p, o)), I.isqrt(X.vdot(n, n)))
    case Im.M_sp{+o, +r}: I.isub(I.isqrt(nsq(X.vsub(p, o))), r)
    case Im.M_cy{+o, +a, +r}: I.isub(ax_rho(o, a, p), r)
    case Im.M_co{+o, +a, +k}: I.idiv(I.isub(ax_rho(o, a, p), I.imul(iabs(k), iabs(ax_h(o, a, p)))), I.isqrt(I.iadd(I.ipt(1.0f64), I.isq(k))))
    case Im.M_to{+o, +a, +bigr, +r}: I.isub(I.isqrt(I.iadd(I.isq(I.isub(ax_rho(o, a, p), bigr)), I.isq(ax_h(o, a, p)))), r)
    case Im.M_no{}: Im.i_all()

def sd_grad(s: Im.Im, +p: List<&2, I.I>) -> List<&2, I.I>:
  match s:
    case Im.M_pl{o, +n}: SO.unit(n)
    case Im.M_sp{o, r}: SO.unit(X.vsub(p, o))
    case Im.M_cy{+o, +a, r}: SO.unit(rad(o, a, p))
    case Im.M_co{+o, +a, +k}: SO.unit(X.vsub(SO.unit(rad(o, a, p)), Mm.vs(iabs(k), SO.unit(a))))
    case Im.M_to{+o, +a, +bigr, r}:
      SO.unit(X.vadd(Mm.vs(I.isub(ax_rho(o, a, p), bigr), SO.unit(rad(o, a, p))), Mm.vs(ax_h(o, a, p), SO.unit(a))))
    case Im.M_no{}: [Im.i_all(), Im.i_all(), Im.i_all()]

def mv_w(+g: I.I, +d: F64) -> I.I:
  Bool.pick(I.I, F64.is_lt(d, V.dbl_max()), I.iwiden(g, d), i_any())

def mv_f(ok: Bool, +sa: Im.Im, +sb: Im.Im, +bx: List<&2, I.I>, +c: List<&2, I.I>) -> I.I:
  match ok:
    case False{}: i_any()
    case True{}:
      +g0 = Im.im_grad(sa, c)
      +dd = diag(bx)
      +eta = F64.div(F64.add(X.imag(Im.im_val(sa, c)), F64.mul(vlen_hi(X.vsub(Im.im_grad(sa, bx), g0)), dd)), vlen_lo(g0))
      mv_w(sd_iv(sb, c), F64.add(F64.mul(vlen_hi(Im.cross(sd_grad(sb, bx), SO.unit(g0))), dd), F64.mul(1.0000001f64, eta)))

def near_f(+f: SO.Fd, +bx: List<&2, I.I>, +sb: Im.Im) -> I.I:
  +c = SO.snap(SO.proj(SO.fd_im(f), mid(bx)))
  isect(sd_iv(sb, bx), mv_f(Bool.and(X.vfin(c), X.vsub_of(c, bx)), SO.fd_im(f), sb, bx, c))

def near_e(+c: R.Cv, +bx: List<&2, I.I>, +t: I.I, +sb: Im.Im) -> I.I:
  +hw = F64.mul(0.5f64, F64.sub(I.i_hi(t), I.i_lo(t)))
  isect(sd_iv(sb, bx), I.iadd(sd_iv(sb, R.cv_box(c, I.ipt(I.imid(t)))), I.imul(X.vdot(sd_grad(sb, bx), R.cv_der(c, t)), I.I{F64.neg(hw), hw})))

def near_iv(e: En, +bx: List<&2, I.I>, +t: I.I, +sb: Im.Im) -> I.I:
  match e:
    case En_f{+f}: iabs(near_f(f, bx, sb))
    case En_e{+c, s, ek}: iabs(near_e(c, bx, t, sb))
    case En_v{}: iabs(sd_iv(sb, bx))
    case En_p{f, q, v}: iabs(sd_iv(sb, bx))
    case En_hx{w, z0, z1, s}: iabs(sd_iv(sb, bx))
    case En_sh{w}: iabs(sd_iv(sb, bx))

def near_s(+sb: Im.Im, +e: En, +bx: List<&2, I.I>, +t: I.I) -> I.I:
  match sb:
    case Im.M_no{}: I.I{0.0f64, V.dbl_max()}
    case _: near_iv(e, bx, t, sb)

def bd_p(q: Bd) -> I.I:
  Bd{p, h} = q
  p

def del_iv(sa: Im.Im, +c: List<&2, I.I>, +bx: List<&2, I.I>) -> I.I:
  match sa:
    case Im.M_sp{+ca, +ra}:
      +dc = I.isqrt(pos(X.vdot(X.vsub(ca, c), X.vsub(ca, c))))
      isect(I.isqrt(nsq(X.vsub(bx, c))), I.I{I.i_lo(iabs(I.isub(dc, ra))), I.i_hi(I.iadd(dc, ra))})
    case _: I.isqrt(nsq(X.vsub(bx, c)))

def tor_d(+k: Mc, +q: Bd, +bigr: I.I) -> I.I:
  Mc{+ok, +rc, +hc, +r, +e} = k
  Bd{+p, +h} = q
  +z = I.ipt(0.0f64)
  +box = {I.I{dlo2(p, h, bigr, z), dhi2(p, h, bigr, z)} : I.I}
  +dc = {I.I{dlo2(rc, hc, bigr, z), dhi2(rc, hc, bigr, z)} : I.I}
  Bool.pick(I.I, ok, isect(box, I.I{F64.max(0.0f64, F64.sub(I.i_lo(iabs(I.isub(dc, r))), e)), F64.add(I.i_hi(I.iadd(dc, r)), e)}), box)

def tor_far(+sa: Im.Im, +o: List<&2, I.I>, +a: List<&2, I.I>, +bigr: I.I, +r: I.I, +bx: List<&2, I.I>, +ra: I.I) -> F64:
  +q = mrect(sa, o, a, bx, ra)
  +z = I.ipt(0.0f64)
  +dm = {I.I{dlo2(bd_p(q), ax_h(o, a, bx), I.ineg(bigr), z), dhi2(bd_p(q), ax_h(o, a, bx), I.ineg(bigr), z)} : I.I}
  F64.min(F64.add(I.i_lo(tor_d(mcirc(sa, o, a, bx), q, bigr)), I.i_lo(r)), I.i_lo(iabs(I.isub(dm, r))))

def far_lo(sb: Im.Im, +sa: Im.Im, +bx: List<&2, I.I>, +ra: I.I) -> F64:
  match sb:
    case Im.M_pl{o, n}: V.dbl_max()
    case Im.M_sp{+c, +r}: F64.add(I.i_lo(del_iv(sa, c, bx)), I.i_lo(r))
    case Im.M_cy{+o, +a, +r}: F64.add(I.i_lo(bd_p(mrect(sa, o, a, bx, ra))), I.i_lo(r))
    case Im.M_co{o, a, k}: 0.0f64
    case Im.M_to{+o, +a, +bigr, +r}: tor_far(sa, o, a, bigr, r, bx, ra)
    case Im.M_no{}: 0.0f64

def foot_m(nc: Bool, +tn: I.I, +sb: Im.Im, +sa: Im.Im, +bx: List<&2, I.I>, +ra: I.I) -> F64:
  match nc:
    case True{}: I.i_lo(tn)
    case False{}: far_lo(sb, sa, bx, ra)

def side_tn(+tn: I.I, +a: Cl, +sb: Im.Im, +gap: F64, +ra: I.I) -> F64:
  foot_m(F64.is_le(gap, I.i_hi(tn)), tn, sb, en_im(cl_e(a)), cl_bx(a), ra)

def side_lb(+a: Cl, +sb: Im.Im, +gap: F64, +ra: I.I) -> F64:
  side_tn(near_s(sb, cl_e(a), cl_bx(a), cl_t(a)), a, sb, gap, ra)



def off_r(+off: I.I, +g: F64) -> F64:
  Bool.pick(F64, F64.is_lt(I.i_hi(off), g), V.dbl_max(), F64.max(g, I.i_lo(off)))

def pl_off(+n: List<&2, I.I>, +o: List<&2, I.I>, +q: List<&2, I.I>) -> I.I:
  iabs(I.idiv(X.vdot(n, X.vsub(q, o)), I.isqrt(nsq(n))))

def ll_off(+oa: List<&2, I.I>, +aa: List<&2, I.I>, +ob: List<&2, I.I>, +ab: List<&2, I.I>) -> I.I:
  +c = Im.cross(aa, ab)
  Bool.pick(I.I, par_ax(ab, aa), I.idiv(I.isqrt(nsq(Im.cross(X.vsub(ob, oa), aa))), I.isqrt(nsq(aa))), pl_off(c, oa, ob))

def is_ln(+r: I.I) -> Bool:
  F64.is_le(I.i_hi(r), 0.0f64)

def pc_lb(+n: List<&2, I.I>, +o: List<&2, I.I>, +lo: List<&2, I.I>, +la: List<&2, I.I>, +r: I.I, +g: F64) -> F64:
  Bool.pick(F64, is_ln(r), off_r(Bool.pick(I.I, perp_ax(la, n), pl_off(n, o, lo), I.ipt(0.0f64)), g), 0.0f64)

def pl_pl(sa: Im.Im, +sb: Im.Im, +g: F64) -> F64:
  match sa:
    case Im.M_pl{+oa, +na}:
      match sb:
        case Im.M_pl{+ob, +nb}: off_r(Bool.pick(I.I, par_ax(nb, na), pl_off(na, oa, ob), I.ipt(0.0f64)), g)
        case Im.M_cy{+ob, +ab, +rb}: pc_lb(na, oa, ob, ab, rb, g)
        case _: 0.0f64
    case Im.M_cy{+oa, +aa, +ra}:
      match sb:
        case Im.M_pl{+ob, +nb}: pc_lb(nb, ob, oa, aa, ra, g)
        case Im.M_cy{+ob, +ab, +rb}: Bool.pick(F64, Bool.and(is_ln(ra), is_ln(rb)), off_r(ll_off(oa, aa, ob, ab), g), 0.0f64)
        case _: 0.0f64
    case _: 0.0f64

def hf_es(es: List<&2, Mm.Er>, +o: List<&2, I.I>, +a: List<&2, I.I>, +acc: I.I) -> I.I:
  match es:
    case []: acc
    case +e <> +t: hf_es(t, o, a, ihull(acc, ax_h(o, a, R.cv_box(Mm.er_c(e), unit_t()))))

def fin_iv(+x: I.I) -> Bool:
  Bool.and(F64.is_lt(F64.neg(V.dbl_max()), I.i_lo(x)), Bool.and(F64.is_lt(I.i_hi(x), V.dbl_max()), F64.is_le(I.i_lo(x), I.i_hi(x))))

def h_face(+f: SO.Fd, +o: List<&2, I.I>, +a: List<&2, I.I>, +apex: Bool) -> I.I:
  +es = Mm.fc_es(SO.fd_fc(f))
  +e0 = hf_es(es, o, a, I.I{V.dbl_max(), F64.neg(V.dbl_max())})
  +e1 = Bool.pick(I.I, Bool.and(apex, Bool.not(X.vdisj(o, SO.fd_bx(f)))), ihull(e0, ax_h(o, a, o)), e0)
  +fb = ax_h(o, a, SO.fd_bx(f))
  Bool.pick(I.I, Bool.and(f_ne(f), fin_iv(e1)), isect(e1, fb), fb)

def seg_q(+hf: I.I, +rf: I.I, +x: Cl, +o: List<&2, I.I>, +a: List<&2, I.I>, +ro: I.I) -> F64:
  +d = bd_d(mrect(en_im(cl_e(x)), o, a, cl_bx(x), ro), Bd{rf, hf})
  Bool.pick(F64, Bool.and(F64.is_eq(d, d), F64.is_le(0.0f64, d)), d, 0.0f64)

def seg_im(s: Im.Im, +f: SO.Fd, +bx: List<&2, I.I>, +x: Cl, +ro: I.I) -> F64:
  match s:
    case Im.M_co{+o, +a, +k}:
      +hf = isect(h_face(f, o, a, True{}), ax_h(o, a, bx))
      seg_q(hf, I.imul(iabs(k), iabs(I.isub(hf, ax_h(o, a, o)))), x, o, a, ro)
    case Im.M_cy{+o, +a, +r}:
      +hf = isect(h_face(f, o, a, False{}), ax_h(o, a, bx))
      seg_q(hf, r, x, o, a, ro)
    case _: 0.0f64

def seg_en(e: En, +bx: List<&2, I.I>, +x: Cl, +ro: I.I) -> F64:
  match e:
    case En_f{+f}: seg_im(SO.fd_im(f), f, bx, x, ro)
    case _: 0.0f64

def seg_lb(+c: Cl, +x: Cl, +ro: I.I) -> F64:
  seg_en(cl_e(c), cl_bx(c), x, ro)

def pair_g(+a: Cl, +b: Cl, +ra: I.I, +rb: I.I, +sa: Im.Im, +sb: Im.Im, +g: F64) -> F64:
  F64.max(F64.max(F64.max(F64.max(g, pl_pl(sa, sb, g)), F64.max(mer(sa, sb, cl_bx(a), cl_bx(b)), mer2(sa, sb, cl_bx(a), cl_bx(b), ra, rb))), F64.max(side_lb(a, sb, g, ra), side_lb(b, sa, g, rb))),
    F64.max(seg_lb(b, a, ra), seg_lb(a, b, rb)))

def pair_lb(+c: Cb) -> F64:
  Cb{+a, +b, +ra, +rb} = c
  pair_g(a, b, ra, rb, en_im(cl_e(a)), en_im(cl_e(b)), box_gap(cl_bx(a), cl_bx(b)))

def crit_p(+q: BP.Bq, +u: I.I, +v: I.I, +d: List<&2, I.I>) -> Bool:
  Bool.and(X.has0(X.vdot(d, BP.bq_du(q, u, v))), X.has0(X.vdot(d, BP.bq_dv(q, u, v))))

def crit(e: En, +bx: List<&2, I.I>, +t: I.I, +d: List<&2, I.I>) -> Bool:
  match e:
    case En_f{f}: Bool.not(X.vany0_not(Im.cross(d, tgrad(SO.fd_im(f), bx))))
    case En_e{c, s, ek}: X.has0(X.vdot(d, R.cv_der(c, t)))
    case En_v{}: True{}
    case En_p{f, +q, +v}: crit_p(q, t, v, d)
    case En_hx{w, z0, z1, s}: True{}
    case En_sh{w}: True{}

def crit_pair(+x: Cb) -> Bool:
  Cb{+a, +b, ra, rb} = x
  +d = X.vsub(cl_bx(b), cl_bx(a))
  Bool.and(crit(cl_e(a), cl_bx(a), cl_t(a), d), crit(cl_e(b), cl_bx(b), cl_t(b), d))

def fac(e: En, +bx: List<&2, I.I>, +d: List<&2, I.I>) -> Bool:
  match e:
    case En_f{+f}: Bool.not(F64.is_le(I.i_hi(X.vdot(inw(f, bx), d)), 0.0f64))
    case En_e{c, s, ek}: True{}
    case En_v{}: True{}
    case En_p{f, q, v}: True{}
    case En_hx{w, z0, z1, s}: True{}
    case En_sh{w}: True{}

def dir_ff(+fa: SO.Fd, +xa: List<&2, I.I>, +fb: SO.Fd, +xb: List<&2, I.I>) -> Bool:
  +na = inw(fa, xa)
  +nb = inw(fb, xb)
  Bool.and(Bool.not(X.vany0_not(Im.cross(na, nb))), Bool.not(F64.is_le(0.0f64, I.i_lo(X.vdot(na, nb)))))

def dir_ef(+c: R.Cv, +t: I.I, +f: SO.Fd, +xf: List<&2, I.I>) -> Bool:
  X.has0(X.vdot(R.cv_der(c, t), tgrad(SO.fd_im(f), xf)))

def dir_b(eb: En, +xb: List<&2, I.I>, +tb: I.I, +fa: SO.Fd, +xa: List<&2, I.I>) -> Bool:
  match eb:
    case En_f{+fb}: dir_ff(fa, xa, fb, xb)
    case En_e{+c, s, ek}: dir_ef(c, tb, fa, xa)
    case En_v{}: True{}
    case En_p{f, q, v}: True{}
    case En_hx{w, z0, z1, s}: True{}
    case En_sh{w}: True{}

def dir_e(eb: En, +xb: List<&2, I.I>, +c: R.Cv, +ta: I.I) -> Bool:
  match eb:
    case En_f{+fb}: dir_ef(c, ta, fb, xb)
    case En_e{c2, s, ek}: True{}
    case En_v{}: True{}
    case En_p{f, q, v}: True{}
    case En_hx{w, z0, z1, s}: True{}
    case En_sh{w}: True{}

def dir_ok(ea: En, +eb: En, +xa: List<&2, I.I>, +ta: I.I, +xb: List<&2, I.I>, +tb: I.I) -> Bool:
  match ea:
    case En_f{+fa}: dir_b(eb, xb, tb, fa, xa)
    case En_e{+c, s, ek}: dir_e(eb, xb, c, ta)
    case En_v{}: True{}
    case En_p{f, q, v}: True{}
    case En_hx{w, z0, z1, s}: True{}
    case En_sh{w}: True{}

def wall_ok(+x: Cb) -> Bool:
  Cb{+a, +b, ra, rb} = x
  Bool.and(Bool.and(fac(cl_e(a), cl_bx(a), X.vsub(cl_bx(b), cl_bx(a))), fac(cl_e(b), cl_bx(b), X.vsub(cl_bx(a), cl_bx(b)))),
    dir_ok(cl_e(a), cl_e(b), cl_bx(a), cl_t(a), cl_bx(b), cl_t(b)))

def lb_c(ok: Bool, +x: Cb) -> F64:
  match ok:
    case True{}: pair_lb(x)
    case False{}: V.dbl_max()

def same_iv(+a: I.I, +b: I.I) -> Bool:
  Bool.and(F64.is_eq(I.i_lo(a), I.i_lo(b)), F64.is_eq(I.i_hi(a), I.i_hi(b)))

def same_v_zz(xs: List<&2, I.I>, zz: Bool, ys: List<&2, I.I>) -> Bool:
  match xs:
    case []:
      match zz:
        case False{}: False{}
        case True{}:
          match ys:
            case []: True{}
            case y <> u: False{}
    case +x <> +t:
      match zz:
        case False{}: False{}
        case True{}:
          match ys:
            case []: False{}
            case +y <> +u: same_v_zz(t, same_iv(x, y), u)

def same_v(xs: List<&2, I.I>, ys: List<&2, I.I>) -> Bool:
  same_v_zz(xs, True{}, ys)

def self_r(sa: Im.Im, +sb: Im.Im) -> F64:
  match sa:
    case Im.M_sp{+c, +r}:
      match sb:
        case Im.M_sp{+c2, +r2}: Bool.pick(F64, Bool.and(same_v(c, c2), same_iv(r, r2)), I.i_lo(r), 0.0f64)
        case _: 0.0f64
    case Im.M_cy{+o, +a, +r}:
      match sb:
        case Im.M_cy{+o2, +a2, +r2}: Bool.pick(F64, Bool.and(Bool.and(same_v(o, o2), same_v(a, a2)), same_iv(r, r2)), I.i_lo(r), 0.0f64)
        case _: 0.0f64
    case Im.M_to{+o, +a, +bigr, +r}:
      match sb:
        case Im.M_to{+o2, +a2, +bigr2, +r2}:
          Bool.pick(F64, Bool.and(Bool.and(same_v(o, o2), same_v(a, a2)), Bool.and(same_iv(bigr, bigr2), same_iv(r, r2))),
            F64.min(I.i_lo(r), I.i_lo(I.isub(bigr, r))), 0.0f64)
        case _: 0.0f64
    case _: 0.0f64

def self_lb(+x: Cb) -> F64:
  Cb{+a, +b, ra, rb} = x
  F64.mul(2.0f64, self_r(en_im(cl_e(a)), en_im(cl_e(b))))

def co_s(+k: I.I) -> I.I:
  I.idiv(iabs(k), I.isqrt(I.iadd(I.ipt(1.0f64), I.isq(k))))

def co_pl(+a: List<&2, I.I>, +k: I.I, +n: List<&2, I.I>) -> F64:
  +c = iabs(I.idiv(X.vdot(a, n), I.isqrt(I.imul(nsq(a), nsq(n)))))
  Bool.pick(F64, X.idisj(X.iinfl(c, 1.0e-9f64), co_s(k)), V.dbl_max(), 0.0f64)

def co_same(+o: List<&2, I.I>, +a: List<&2, I.I>, +k: I.I, sb: Im.Im) -> F64:
  match sb:
    case Im.M_co{+o2, +a2, +k2}: Bool.pick(F64, Bool.and(Bool.and(same_v(o, o2), same_v(a, a2)), same_iv(k, k2)), V.dbl_max(), 0.0f64)
    case Im.M_pl{o2, +n}: co_pl(a, k, n)
    case _: 0.0f64

def nset(sa: Im.Im, +sb: Im.Im) -> F64:
  match sa:
    case Im.M_co{+o, +a, +k}: co_same(o, a, k, sb)
    case Im.M_pl{o, +n}:
      match sb:
        case Im.M_co{o2, +a2, +k2}: co_pl(a2, k2, n)
        case _: 0.0f64
    case _: 0.0f64

def nset_lb(+x: Cb) -> F64:
  Cb{+a, +b, ra, rb} = x
  nset(en_im(cl_e(a)), en_im(cl_e(b)))

def lb_w(ok: Bool, +x: Cb) -> F64:
  match ok:
    case True{}: F64.max(F64.max(lb_c(crit_pair(x), x), self_lb(x)), nset_lb(x))
    case False{}: V.dbl_max()

def lbk(w: Bool, +x: Cb) -> F64:
  match w:
    case True{}: lb_w(wall_ok(x), x)
    case False{}: lb_c(crit_pair(x), x)

def ed_scan(fuel: Nat, dis: Bool, n: Nat, +t: I.I, rest: List<&2, Ei>, +c: R.Cv, +bx: List<&2, I.I>) -> Bool:
  match fuel:
    case 0n: True{}
    case 1n+(+f):
      match dis:
        case True{}:
          match rest:
            case []: False{}
            case Ei{+n2, +t2} <> +r2: ed_scan(f, X.vdisj(R.cv_box(c, t2), bx), n2, t2, r2, c, bx)
        case False{}:
          match n:
            case 0n: True{}
            case 1n+(+m):
              +lo = half(t, False{})
              ed_scan(f, X.vdisj(R.cv_box(c, lo), bx), m, lo, Ei{m, half(t, True{})} <> rest, c, bx)

def es_sub(es: List<&2, Mm.Er>, +bx: List<&2, I.I>) -> List<&2, Mm.Er>:
  match es:
    case []: []
    case +e <> +t:
      +r = es_sub(t, bx)
      Bool.pick(List<&2, Mm.Er>, ed_scan(64n, X.vdisj(R.cv_box(Mm.er_c(e), unit_t()), bx), 10n, unit_t(), [], Mm.er_c(e), bx), e <> r, r)

def rcurv(s: Im.Im, +bx: List<&2, I.I>) -> F64:
  match s:
    case Im.M_pl{o, n}: V.dbl_max()
    case Im.M_sp{o, r}: I.i_lo(r)
    case Im.M_cy{o, a, r}: I.i_lo(r)
    case Im.M_co{+o, +a, k}: I.i_lo(ax_rho(o, a, bx))
    case Im.M_to{o, a, +bigr, +r}: F64.min(I.i_lo(r), I.i_lo(I.isub(bigr, r)))
    case Im.M_no{}: 0.0f64

def st_mem(hit: Bool, +f: SO.Fd, +p: List<&2, I.I>) -> U64:
  match hit:
    case True{}: 2u64
    case False{}: Mm.member(SO.fd_fc(f), p, SO.fd_im(f))

def st_pt(fin: Bool, +f: SO.Fd, +p: List<&2, I.I>, +n: Nat) -> U64:
  match fin:
    case False{}: 2u64
    case True{}: st_mem(Nat.is_lt(0n, n), f, p)

def st_small(big: Bool, +f: SO.Fd, +bx: List<&2, I.I>, +n: Nat) -> U64:
  match big:
    case True{}: 2u64
    case False{}:
      +p = SO.snap(SO.proj(SO.fd_im(f), mid(bx)))
      st_pt(X.vfin(p), f, p, n)

def cl_rf(far: Bool, +f: SO.Fd, +bx: List<&2, I.I>, +t: I.I, +st: U64, +es: List<&2, Mm.Er>) -> Cl:
  match far:
    case True{}: Cl{En_f{f}, bx, t, 0u64, []}
    case False{}:
      match st:
        case 3u64:
          +es2 = es_sub(es, SO.wide(mid(bx), F64.mul(0.5f64, diag(bx))))
          Cl{En_f{f}, bx, t, st_small(F64.is_lt(F64.mul(0.5f64, rcurv(SO.fd_im(f), bx)), diag(bx)), f, bx, List.length(&2, Mm.Er, es2)), es2}
        case _: Cl{En_f{f}, bx, t, st, es}

def cl_rs(e: En, +bx: List<&2, I.I>, +t: I.I, +st: U64, +es: List<&2, Mm.Er>) -> Cl:
  match e:
    case En_f{+f}: cl_rf(F64.is_lt(0.0f64, sdist(SO.fd_im(f), bx)), f, bx, t, st, es)
    case En_e{+c, +s, +ek}: Cl{En_e{c, s, ek}, bx, t, st, es}
    case En_v{}: Cl{En_v{}, bx, t, st, es}
    case En_p{+f, +q, +v}: Cl{En_p{f, q, v}, bx, t, st, es}
    case En_hx{+w, +z0, +z1, +s}: Cl{En_hx{w, z0, z1, s}, bx, t, st, es}
    case En_sh{+w}: Cl{En_sh{w}, bx, t, st, es}

def cl_res(+c: Cl) -> Cl:
  Cl{+e, +bx, +t, +st, +es} = c
  cl_rs(e, bx, t, st, es)

def bx_cap(+a: List<&2, I.I>, +b: List<&2, I.I>) -> List<&2, I.I>:
  [isect(X.vn(a, 0n), X.vn(b, 0n)), isect(X.vn(a, 1n), X.vn(b, 1n)), isect(X.vn(a, 2n), X.vn(b, 2n))]

def iw(+x: I.I) -> F64:
  F64.sub(I.i_hi(x), I.i_lo(x))

def p_st(near: Bool, +f: SO.Fd, +c: List<&2, I.I>) -> U64:
  match near:
    case True{}: 1u64
    case False{}: Mm.member(SO.fd_fc(f), c, SO.fd_im(f))

def p_cl(+f: SO.Fd, +q: BP.Bq, +u: I.I, +v: I.I) -> Cl:
  +bx = bx_cap(BP.bq_box(q, u, v), SO.fd_bx(f))
  +es = es_sub(Mm.fc_es(SO.fd_fc(f)), SO.wide(mid(bx), F64.mul(0.5f64, diag(bx))))
  +c = BP.bq_box(q, I.ipt(I.imid(u)), I.ipt(I.imid(v)))
  Cl{En_p{f, q, v}, bx, u, p_st(Nat.is_lt(0n, List.length(&2, Mm.Er, es)), f, c), []}

def p_cut(+f: SO.Fd, +q: BP.Bq, +u: I.I, +v: I.I, +up: Bool) -> Cl:
  +eu = F64.mul(iw(u), vlen_hi(BP.bq_du(q, u, v)))
  +ev = F64.mul(iw(v), vlen_hi(BP.bq_dv(q, u, v)))
  Bool.pick(Cl, F64.is_le(ev, eu), p_cl(f, q, half(u, up), v), p_cl(f, q, u, half(v, up)))

def hx_cl_w(+w: G.Helicoid, +gw: List<&2, G.GVal>, +z0: F64, +z1: F64, +ti: I.I, +si: I.I) -> Cl:
  G.Hx{o, u, v, a, +c, r0, +hz0, dr, +dz} = w
  +zi = I.iadd(I.iadd(I.ipt(hz0), I.imul(I.ipt(dz), si)), I.imul(I.ipt(c), ti))
  +out = Bool.or(F64.is_lt(I.i_hi(zi), z0), F64.is_lt(z1, I.i_lo(zi)))
  +bx = HX.hx_sub_bx(w, z0, z1, I.i_lo(ti), I.i_hi(ti), I.i_lo(si), I.i_hi(si))
  Cl{En_hx{gw, z0, z1, si}, bx, ti, Bool.pick(U64, out, 0u64, 1u64), []}

def hx_cl(+gw: List<&2, G.GVal>, +z0: F64, +z1: F64, +ti: I.I, +si: I.I) -> Cl:
  hx_cl_w(HX.hx_unbox(gw), gw, z0, z1, ti, si)

def hx_cut_w(+w: G.Helicoid, +gw: List<&2, G.GVal>, +z0: F64, +z1: F64, +ti: I.I, +si: I.I, +up: Bool) -> Cl:
  G.Hx{o, u, v, a, +c, +r0, hz0, +dr, +dz} = w
  +rmax = F64.max(F64.abs(r0), F64.abs(F64.add(r0, dr)))
  +et = F64.mul(iw(ti), F64.sqrt(F64.add(F64.mul(rmax, rmax), F64.mul(c, c))))
  +es = F64.mul(iw(si), F64.sqrt(F64.add(F64.mul(dr, dr), F64.mul(dz, dz))))
  Bool.pick(Cl, F64.is_le(es, et), hx_cl(gw, z0, z1, half(ti, up), si), hx_cl(gw, z0, z1, ti, half(si, up)))

def hx_cut(+gw: List<&2, G.GVal>, +z0: F64, +z1: F64, +ti: I.I, +si: I.I, +up: Bool) -> Cl:
  hx_cut_w(HX.hx_unbox(gw), gw, z0, z1, ti, si, up)

def sh_cl(+gw: List<&2, G.GVal>, +ti: I.I) -> Cl:
  Cl{En_sh{gw}, HX.sh_sub_bx(HX.sh_unbox(gw), I.i_lo(ti), I.i_hi(ti)), ti, 1u64, []}

def cl_cut(e: En, +bx: List<&2, I.I>, +t: I.I, +st: U64, +es: List<&2, Mm.Er>, +up: Bool) -> Cl:
  match e:
    case En_f{+f}: Cl{En_f{f}, cut(bx, axis_of(bx), up), t, Bool.pick(U64, U64.is_eq(st, 1u64), 1u64, 3u64), es}
    case En_e{+c, +s, +ek}: Cl{En_e{c, s, ek}, R.cv_box(c, half(t, up)), half(t, up), 1u64, []}
    case En_v{}: Cl{En_v{}, bx, t, 1u64, []}
    case En_p{+f, +q, +v}: p_cut(f, q, t, v, up)
    case En_hx{+gw, +z0, +z1, +s}: hx_cut(gw, z0, z1, t, s, up)
    case En_sh{+gw}: sh_cl(gw, half(t, up))

def cl_half(+c: Cl, +up: Bool) -> Cl:
  Cl{+e, +bx, +t, +st, +es} = c
  cl_cut(e, bx, t, st, es, up)

def cb_w(+c: Cb) -> F64:
  Cb{+a, +b, ra, rb} = c
  F64.max(wid(cl_bx(a)), wid(cl_bx(b)))

def kids_of(leaf: Bool, sa: Bool, +a: Cl, +b: Cl, +ra: I.I, +rb: I.I) -> List<&2, Cb>:
  match leaf:
    case True{}: []
    case False{}:
      match sa:
        case True{}: [Cb{cl_half(a, False{}), b, ra, rb}, Cb{cl_half(a, True{}), b, ra, rb}]
        case False{}: [Cb{a, cl_half(b, False{}), ra, rb}, Cb{a, cl_half(b, True{}), ra, rb}]

def kids(+x: Cb) -> List<&2, Cb>:
  Cb{+a, +b, +ra, +rb} = x
  +wa = wid(cl_bx(a))
  +wb = wid(cl_bx(b))
  kids_of(F64.is_le(F64.max(wa, wb), 0.0f64), F64.is_le(wb, wa), a, b, ra, rb)

def push_k(keep: Bool, +k: F64, +x: Cb, +h: Ph, +eps: F64) -> Ph:
  match keep:
    case True{}: meld(Ph_n{k, quant(k, eps), cb_w(x), x, []}, h)
    case False{}: h

def push_m(lt: Bool, +k: F64, +x: Cb, +h: Ph, +eps: F64) -> Ph:
  match lt:
    case False{}: h
    case True{}:
      Cb{+a, +b, +ra, +rb} = x
      +a2 = cl_res(a)
      +b2 = cl_res(b)
      push_k(Bool.not(Bool.or(U64.is_eq(cl_st(a2), 0u64), U64.is_eq(cl_st(b2), 0u64))), k, Cb{a2, b2, ra, rb}, h, eps)

def push_all(xs: List<&2, Cb>, +h: Ph, +w: Bool, +k0: F64, +hi: F64, +eps: F64) -> Ph:
  match xs:
    case []: h
    case +x <> +t:
      +k = F64.max(k0, lbk(w, x))
      push_all(t, push_m(F64.is_lt(k, hi), k, x, h, eps), w, k0, hi, eps)

def stop_of(h: Ph, +hi: F64, +eps: F64) -> Bool:
  match h:
    case Ph_e{}: True{}
    case Ph_n{k, +q, w, x, cs}: F64.is_le(F64.sub(hi, F64.mul(2.0f64, eps)), q)

def wp_f(+f: SO.Fd, +c: List<&2, I.I>) -> Wp:
  +p = SO.snap(SO.proj(SO.fd_im(f), c))
  Wp{X.vfin(p), p, SO.dist(SO.fd_im(f), p)}

def wp_e(+q: List<&2, I.I>) -> Wp:
  Wp{True{}, SO.snap(q), X.vwid(q)}

def wp_of(e: En, +bx: List<&2, I.I>, +t: I.I, +c: List<&2, I.I>) -> Wp:
  match e:
    case En_f{+f}: wp_f(f, c)
    case En_e{cv, s, ek}: wp_e(R.cv_box(cv, I.ipt(I.imid(t))))
    case En_v{}: Wp{True{}, bx, 0.0f64}
    case En_p{f, q, v}: Wp{False{}, bx, 0.0f64}
    case En_hx{+gw, +z0, +z1, s}: Wp{True{}, Im.p3(HX.hx_closest(HX.hx_unbox(gw), z0, z1, SO.pt_of(c))), 0.0f64}
    case En_sh{+gw}: Wp{True{}, Im.p3(HX.sh_pt(HX.sh_unbox(gw), I.imid(t))), 0.0f64}

def wp_c(+a: Cl, +c: List<&2, I.I>) -> Wp:
  wp_of(cl_e(a), cl_bx(a), cl_t(a), c)

def wp_p(w: Wp) -> List<&2, I.I>:
  Wp{ok, p, s} = w
  p

def on_e(e: En, +p: List<&2, I.I>) -> Bool:
  match e:
    case En_f{+f}: on_pt(True{}, f, p)
    case En_e{c, s, ek}: True{}
    case En_v{}: True{}
    case En_p{f, q, v}: False{}
    case En_hx{+gw, +z0, +z1, s}: HX.hx_on(HX.hx_unbox(gw), z0, z1, SO.pt_of(p), 1.0e-7f64)
    case En_sh{gw}: True{}

def mem_gate(go: Bool, +a: Cl, +b: Cl, +p: List<&2, I.I>, +q: List<&2, I.I>, +d: F64) -> F64:
  match go:
    case False{}: V.dbl_max()
    case True{}: Bool.pick(F64, Bool.and(on_e(cl_e(a), p), on_e(cl_e(b), q)), d, V.dbl_max())

def on_tol(+sa: F64, +sb: F64, +d: F64) -> Bool:
  +e = F64.mul(1.0e-9f64, F64.add(1.0f64, d))
  Bool.and(F64.is_le(sa, e), F64.is_le(sb, e))

def wit_d(+a: Cl, +b: Cl, +pa: Wp, +pb: Wp, +hw: F64) -> F64:
  Wp{+oka, +p, +sa} = pa
  Wp{+okb, +q, +sb} = pb
  +d = F64.add(nrm_hi(X.vsub(q, p)), F64.add(sa, sb))
  mem_gate(Bool.and(Bool.and(Bool.and(oka, okb), on_tol(sa, sb, d)), F64.is_lt(d, hw)), a, b, p, q, d)

def wit1(+a: Cl, +b: Cl, +hw: F64) -> F64:
  +pa = wp_c(a, mid(cl_bx(a)))
  wit_d(a, b, pa, wp_c(b, wp_p(pa)), hw)

def sig(e: En, +p: List<&2, I.I>, +t: I.I, +d: List<&2, I.I>) -> F64:
  match e:
    case En_f{+f}:
      Bool.pick(F64, F64.is_lt(0.0f64, I.i_lo(X.vdot(inw(f, p), d))), F64.div(vlen_hi(Im.cross(d, inw(f, p))), F64.mul(vlen_lo(d), vlen_lo(inw(f, p)))), 2.0f64)
    case En_e{+c, s, ek}: F64.div(X.imag(X.vdot(d, R.cv_der(c, I.ipt(I.imid(t))))), F64.mul(vlen_lo(d), vlen_lo(R.cv_der(c, I.ipt(I.imid(t))))))
    case En_v{}: 0.0f64
    case En_p{f, q, v}: 2.0f64
    case En_hx{w, z0, z1, s}: 2.0f64
    case En_sh{w}: 2.0f64

def wv_s(+sa: F64, +sb: F64, +a: Cl, +b: Cl, +p: List<&2, I.I>, +q: List<&2, I.I>, +ea: F64, +eb: F64, +n: F64, +okd: Bool, +hw: F64) -> F64:
  +l = F64.add(F64.mul(n, F64.add(1.0f64, F64.add(F64.add(F64.mul(sa, sa), F64.mul(sb, sb)), 4.5e-16f64))), F64.add(ea, eb))
  mem_gate(Bool.and(Bool.and(okd, on_tol(ea, eb, l)), Bool.and(F64.is_lt(l, hw), Bool.and(F64.is_le(sa, 1.0e-4f64), F64.is_le(sb, 1.0e-4f64)))), a, b, p, q, l)

def wv(+a: Cl, +b: Cl, +pa: Wp, +pb: Wp, +hw: F64) -> F64:
  Wp{+oka, +p, +ea} = pa
  Wp{+okb, +q, +eb} = pb
  +d = X.vsub(q, p)
  wv_s(sig(cl_e(a), p, cl_t(a), d), sig(cl_e(b), q, cl_t(b), X.vsub(p, q)), a, b, p, q, ea, eb, nrm_hi(d),
    Bool.and(Bool.and(oka, okb), F64.is_lt(0.0f64, vlen_lo(d))), hw)

def qroot(+a: F64, +b: F64, +c: F64, +far: Bool) -> F64:
  +dd = F64.sub(F64.mul(b, b), F64.mul(a, c))
  +s = F64.sqrt(F64.max(dd, 0.0f64))
  Bool.pick(F64, Bool.or(F64.is_lt(dd, 0.0f64), F64.is_le(F64.abs(a), 1.0e-300f64)), F64.neg(1.0f64),
    F64.div(F64.sub(Bool.pick(F64, far, s, F64.neg(s)), b), a))

def ray_s(+m: List<&2, I.I>, +n: List<&2, I.I>, +r: I.I, +far: Bool) -> F64:
  qroot(1.0f64, I.imid(X.vdot(n, m)), F64.sub(I.imid(X.vdot(m, m)), I.imid(I.isq(r))), far)

def ray_t(s: Im.Im, +p: List<&2, I.I>, +n: List<&2, I.I>, +far: Bool) -> F64:
  match s:
    case Im.M_pl{+o, +nb}: F64.div(I.imid(X.vdot(nb, X.vsub(o, p))), I.imid(X.vdot(nb, n)))
    case Im.M_sp{+c, +r}: ray_s(X.vsub(p, c), n, r, far)
    case Im.M_cy{+o, +a, +r}:
      +m = rad(o, a, p)
      +u = X.vsub(n, Mm.vs(I.idiv(X.vdot(a, n), X.vdot(a, a)), a))
      qroot(I.imid(X.vdot(u, u)), I.imid(X.vdot(u, m)), F64.sub(I.imid(X.vdot(m, m)), I.imid(I.isq(r))), far)
    case Im.M_to{+o, +a, +bigr, +r}: ray_s(X.vsub(p, X.vadd(o, Mm.vs(bigr, SO.unit(rad(o, a, p))))), n, r, far)
    case _: F64.neg(1.0f64)

def en_n(e: En, +p: List<&2, I.I>) -> List<&2, I.I>:
  match e:
    case En_f{+f}: SO.unit(inw(f, p))
    case En_e{c, s, ek}: [Im.i_all(), Im.i_all(), Im.i_all()]
    case En_v{}: [Im.i_all(), Im.i_all(), Im.i_all()]
    case En_p{f, q, v}: [Im.i_all(), Im.i_all(), Im.i_all()]
    case En_hx{w, z0, z1, s}: [Im.i_all(), Im.i_all(), Im.i_all()]
    case En_sh{w}: [Im.i_all(), Im.i_all(), Im.i_all()]

def wq_t_go(pos: Bool, +b: Cl, +p: List<&2, I.I>, +n: List<&2, I.I>, +t: F64) -> Wp:
  match pos:
    case True{}: wp_c(b, X.vadd(p, Mm.vs(I.ipt(t), n)))
    case False{}: Wp{False{}, p, 0.0f64}

def wq_t(+b: Cl, +p: List<&2, I.I>, +n: List<&2, I.I>, +t: F64) -> Wp:
  wq_t_go(F64.is_lt(0.0f64, t), b, p, n, t)

def wray(+a: Cl, +b: Cl, +pa: Wp, +far: Bool, +hw: F64) -> F64:
  +p = wp_p(pa)
  +n = en_n(cl_e(a), p)
  wv(a, b, pa, wq_t(b, p, n, ray_t(en_im(cl_e(b)), p, n, far)), hw)

type Pp is Data:
  Pp{ p: List<&2, I.I>, t: F64 }

def pp_p(+x: Pp) -> List<&2, I.I>:
  Pp{+p, t} = x
  p

def pull_e(+c: R.Cv, +x: Pp, +q: List<&2, I.I>) -> Pp:
  Pp{+p, +t} = x
  +d = R.cv_der(c, I.ipt(t))
  +t2 = F64.max(0.0f64, F64.min(1.0f64, F64.add(t, F64.div(I.imid(X.vdot(X.vsub(q, p), d)), I.imid(X.vdot(d, d))))))
  Pp{R.cv_box(c, I.ipt(t2)), t2}

def pull(e: En, +bx: List<&2, I.I>, +x: Pp, +q: List<&2, I.I>) -> Pp:
  match e:
    case En_f{+f}: Pp{SO.snap(SO.proj(SO.fd_im(f), q)), 0.0f64}
    case En_e{+c, s, ek}: pull_e(c, x, q)
    case En_v{}: Pp{bx, 0.0f64}
    case En_p{f, w, v}: x
    case En_hx{+gw, +z0, +z1, s}: Pp{Im.p3(HX.hx_closest(HX.hx_unbox(gw), z0, z1, SO.pt_of(q))), 0.0f64}
    case En_sh{gw}: x

def pp_wp(e: En, +x: Pp) -> Wp:
  match e:
    case En_f{+f}: Wp{X.vfin(pp_p(x)), pp_p(x), SO.dist(SO.fd_im(f), pp_p(x))}
    case En_e{c, s, ek}: Wp{X.vfin(pp_p(x)), pp_p(x), X.vwid(pp_p(x))}
    case En_v{}: Wp{X.vfin(pp_p(x)), pp_p(x), X.vwid(pp_p(x))}
    case En_p{f, q, v}: Wp{False{}, pp_p(x), 0.0f64}
    case En_hx{w, z0, z1, s}: Wp{X.vfin(pp_p(x)), pp_p(x), 0.0f64}
    case En_sh{w}: Wp{X.vfin(pp_p(x)), pp_p(x), 0.0f64}

type Pq is Data:
  Pq{ a: Pp, b: Pp }

def pp_go(n: Nat, +a: Cl, +b: Cl, +xa: Pp, +xb: Pp) -> Pq:
  match n:
    case 0n: Pq{xa, xb}
    case 1n+(+m):
      +ya = pull(cl_e(a), cl_bx(a), xa, pp_p(xb))
      pp_go(m, a, b, ya, pull(cl_e(b), cl_bx(b), xb, pp_p(ya)))

def pp_init(e: En, +bx: List<&2, I.I>, +t: I.I) -> Pp:
  match e:
    case En_f{+f}: Pp{SO.snap(SO.proj(SO.fd_im(f), mid(bx))), 0.0f64}
    case En_e{+c, s, ek}: Pp{R.cv_box(c, I.ipt(I.imid(t))), I.imid(t)}
    case En_v{}: Pp{bx, 0.0f64}
    case En_p{f, q, v}: Pp{bx, 0.0f64}
    case En_hx{+gw, +z0, +z1, s}: Pp{Im.p3(HX.hx_closest(HX.hx_unbox(gw), z0, z1, SO.pt_of(mid(bx)))), 0.0f64}
    case En_sh{+gw}: Pp{Im.p3(HX.sh_pt(HX.sh_unbox(gw), I.imid(t))), I.imid(t)}

def pong_d(w: Bool, +a: Cl, +b: Cl, +xa: Pp, +xb: Pp, +hw: F64) -> F64:
  match w:
    case True{}: wv(a, b, pp_wp(cl_e(a), xa), pp_wp(cl_e(b), xb), hw)
    case False{}: wit_d(a, b, pp_wp(cl_e(a), xa), pp_wp(cl_e(b), xb), hw)

def pong_q(w: Bool, +a: Cl, +b: Cl, +q: Pq, +hw: F64) -> F64:
  Pq{+ya, +yb} = q
  pong_d(w, a, b, ya, yb, hw)

def pong(w: Bool, +a: Cl, +b: Cl, +hw: F64) -> F64:
  +xa = pp_init(cl_e(a), cl_bx(a), cl_t(a))
  pong_q(w, a, b, pp_go(12n, a, b, xa, pull(cl_e(b), cl_bx(b), pp_init(cl_e(b), cl_bx(b), cl_t(b)), pp_p(xa))), hw)

def wit_w(+a: Cl, +b: Cl, +hw: F64) -> F64:
  +pa = wp_c(a, mid(cl_bx(a)))
  +pb = wp_c(b, mid(cl_bx(b)))
  +h1 = F64.min(hw, wv(a, b, pa, pb, hw))
  +h2 = F64.min(h1, wray(a, b, pa, False{}, h1))
  +h3 = F64.min(h2, wray(a, b, pa, True{}, h2))
  +h4 = F64.min(h3, wray(b, a, pb, False{}, h3))
  +h5 = F64.min(h4, wray(b, a, pb, True{}, h4))
  F64.min(h5, pong(True{}, a, b, h5))

def wit_ab(w: Bool, +a: Cl, +b: Cl, +hw: F64) -> F64:
  match w:
    case True{}: wit_w(a, b, hw)
    case False{}:
      +h1 = F64.min(hw, wit1(a, b, hw))
      +h2 = F64.min(h1, wit1(b, a, h1))
      F64.min(h2, pong(False{}, a, b, h2))

def wit(+w: Bool, +x: Cb, +hw: F64) -> F64:
  Cb{+a, +b, ra, rb} = x
  wit_ab(w, a, b, hw)

def wit_if(go: Bool, +w: Bool, +x: Cb, +hw: F64) -> F64:
  match go:
    case True{}: wit(w, x, hw)
    case False{}: V.dbl_max()

def step(leaf: Bool, +k: F64, +x: Cb, +cs: List<&2, Ph>, +w: Bool, +hw: F64, +eps: F64) -> Ph:
  match leaf:
    case True{}: pairs(cs)
    case False{}: push_all(kids(x), pairs(cs), w, k, hw, eps)

def lf_of(leaf: Bool, +lf: F64, +k: F64, +hw: F64, +eps: F64) -> F64:
  match leaf:
    case False{}: lf
    case True{}: Bool.pick(F64, F64.is_lt(k, F64.sub(hw, F64.mul(2.0f64, eps))), F64.min(lf, k), lf)

def eps_of(+hi: F64, +tol: F64) -> F64:
  F64.max(F64.mul(1.0e-6f64, F64.add(1.0f64, hi)), tol)

def search(fuel: Nat, stop: Bool, h: Ph, +w: Bool, +hi: F64, +tol: F64, +lf: F64) -> I.I:
  match fuel:
    case 0n: I.I{F64.min(lf, ph_min(h, hi)), hi}
    case 1n+(+f):
      match stop:
        case True{}: I.I{F64.min(lf, ph_min(h, hi)), hi}
        case False{}:
          match h:
            case Ph_e{}: I.I{F64.min(lf, hi), hi}
            case Ph_n{+k, q, +bw, +x, +cs}:
              +leaf = F64.is_le(bw, eps_of(hi, tol))
              +hw = F64.min(hi, wit_if(Bool.or(leaf, Nat.is_eq(Nat.mod(f, 8n), 0n)), w, x, hi))
              +eps = eps_of(hw, tol)
              +h2 = step(leaf, k, x, cs, w, hw, eps)
              search(f, stop_of(h2, hw, eps), h2, w, hw, tol, lf_of(leaf, lf, k, hw, eps))

def wit_ph(hs: List<&2, Ph>, +w: Bool, +acc: F64) -> F64:
  match hs:
    case []: acc
    case +h <> +t:
      match h:
        case Ph_e{}: wit_ph(t, w, acc)
        case Ph_n{k, q, bw, +x, +cs}: wit_ph(t, w, wit_ph(cs, w, F64.min(acc, wit(w, x, acc))))

def best_go(+h: Ph, +w: Bool, +hi: F64, +tol: F64) -> I.I:
  search(99841n, stop_of(h, hi, eps_of(hi, tol)), h, w, hi, tol, V.dbl_max())

def best_lo(+h: Ph, +w: Bool, +hi: F64, +tol: F64) -> I.I:
  best_go(h, w, F64.min(hi, wit_ph([h], w, hi)), tol)

def rr_f(e: En, +so: Im.Im) -> I.I:
  match e:
    case En_f{+f}: rr_ax(so, f)
    case En_e{c, s, ek}: rr_all()
    case En_v{}: rr_all()
    case En_p{f, q, v}: rr_all()
    case En_hx{w, z0, z1, s}: rr_all()
    case En_sh{w}: rr_all()

def gd(+a: V.Dir, +b: V.Dir) -> F64:
  F64.add(F64.add(F64.mul(V.dr_x(a), V.dr_x(b)), F64.mul(V.dr_y(a), V.dr_y(b))), F64.mul(V.dr_z(a), V.dr_z(b)))

def gx(+a: V.Dir, +b: V.Dir) -> V.Dir:
  V.Dr{F64.sub(F64.mul(V.dr_y(a), V.dr_z(b)), F64.mul(V.dr_z(a), V.dr_y(b))), F64.sub(F64.mul(V.dr_z(a), V.dr_x(b)), F64.mul(V.dr_x(a), V.dr_z(b))),
    F64.sub(F64.mul(V.dr_x(a), V.dr_y(b)), F64.mul(V.dr_y(a), V.dr_x(b)))}

def gl(+a: V.Dir) -> F64:
  F64.sqrt(gd(a, a))

def gu(+a: V.Dir) -> V.Dir:
  +l = gl(a)
  V.Dr{F64.div(V.dr_x(a), l), F64.div(V.dr_y(a), l), F64.div(V.dr_z(a), l)}

def gs(+a: V.Point, +b: V.Point) -> V.Dir:
  V.Dr{F64.sub(V.pt_x(a), V.pt_x(b)), F64.sub(V.pt_y(a), V.pt_y(b)), F64.sub(V.pt_z(a), V.pt_z(b))}

def gpa(+p: V.Point, +k: F64, +d: V.Dir) -> V.Point:
  V.Pt{F64.add(V.pt_x(p), F64.mul(k, V.dr_x(d))), F64.add(V.pt_y(p), F64.mul(k, V.dr_y(d))), F64.add(V.pt_z(p), F64.mul(k, V.dr_z(d)))}

def gda(+a: V.Dir, +k: F64, +b: V.Dir) -> V.Dir:
  V.Dr{F64.add(V.dr_x(a), F64.mul(k, V.dr_x(b))), F64.add(V.dr_y(a), F64.mul(k, V.dr_y(b))), F64.add(V.dr_z(a), F64.mul(k, V.dr_z(b)))}

def bxc(+bx: List<&2, I.I>) -> V.Point:
  V.Pt{I.imid(X.vn(bx, 0n)), I.imid(X.vn(bx, 1n)), I.imid(X.vn(bx, 2n))}

def bxh(+bx: List<&2, I.I>) -> V.Dir:
  V.Dr{F64.mul(0.5f64, F64.sub(I.i_hi(X.vn(bx, 0n)), I.i_lo(X.vn(bx, 0n)))), F64.mul(0.5f64, F64.sub(I.i_hi(X.vn(bx, 1n)), I.i_lo(X.vn(bx, 1n)))),
    F64.mul(0.5f64, F64.sub(I.i_hi(X.vn(bx, 2n)), I.i_lo(X.vn(bx, 2n))))}

def gdab(+n: V.Dir, +h: V.Dir) -> F64:
  F64.add(F64.add(F64.mul(F64.abs(V.dr_x(n)), V.dr_x(h)), F64.mul(F64.abs(V.dr_y(n)), V.dr_y(h))), F64.mul(F64.abs(V.dr_z(n)), V.dr_z(h)))

def sk_bp(+f: KS.SF) -> Sk:
  Bool.pick(Sk, U64.is_eq(KS.sf_kind(f), KS.k_plane()), Sk_pl{KS.sf_o(f), gu(KS.sf_a(f))}, Sk_no{})

def sk_of(g: G.GVal) -> Sk:
  match g:
    case G.GV_pl{w}:
      G.Pl{+o, +u, +v} = w
      Sk_pl{o, gu(gx(u, v))}
    case G.GV_cy{w}:
      G.Cy{+o, +a, +r} = w
      Sk_cy{o, gu(a), F64.abs(r)}
    case G.GV_sp{w}:
      G.Sp{+c, +r} = w
      Sk_sp{c, F64.abs(r)}
    case G.GV_to{w}:
      G.To{+o, +a, +bigr, +r} = w
      Sk_to{o, gu(a), F64.abs(bigr), F64.abs(r)}
    case G.GV_bp{w}: sk_bp(KS.sf_of(G.GV_bp{w}))
    case _: Sk_no{}

def sk_gs(gs: List<&2, G.GVal>) -> Sk:
  match gs:
    case []: Sk_no{}
    case g <> t:
      match t:
        case []: sk_of(g)
        case x <> y: Sk_no{}

def fd_sk(+f: SO.Fd) -> Sk:
  SO.Fd{fc, +g, bx, ok, sh, fi} = f
  sk_gs(g)

def pl_bx(+o: V.Point, +n: V.Dir, +bx: List<&2, I.I>) -> F64:
  F64.sub(F64.abs(gd(gs(bxc(bx), o), n)), gdab(n, bxh(bx)))

def pl_tilt(+o1: V.Point, +n1: V.Dir, +o2: V.Point, +n2: V.Dir, +bx2: List<&2, I.I>) -> F64:
  +c = bxc(bx2)
  +p0 = gpa(c, F64.neg(gd(gs(c, o2), n2)), n2)
  F64.sub(F64.abs(gd(gs(p0, o1), n1)), F64.mul(gl(bxh(bx2)), gl(gx(n1, n2))))

def lb_pp(+o1: V.Point, +n1: V.Dir, +o2: V.Point, +n2: V.Dir, +b1: List<&2, I.I>, +b2: List<&2, I.I>) -> F64:
  F64.max(F64.max(pl_bx(o1, n1, b2), pl_bx(o2, n2, b1)), F64.max(pl_tilt(o1, n1, o2, n2, b2), pl_tilt(o2, n2, o1, n1, b1)))

def t_lo(+c: V.Point, +a: V.Dir, +bx: List<&2, I.I>) -> F64:
  F64.sub(gd(gs(bxc(bx), c), a), gdab(a, bxh(bx)))

def t_hi(+c: V.Point, +a: V.Dir, +bx: List<&2, I.I>) -> F64:
  F64.add(gd(gs(bxc(bx), c), a), gdab(a, bxh(bx)))

def lb_pc(+o: V.Point, +n: V.Dir, +c: V.Point, +a: V.Dir, +r: F64, +bx: List<&2, I.I>) -> F64:
  +f0 = gd(gs(gpa(c, t_lo(c, a, bx), a), o), n)
  +f1 = gd(gs(gpa(c, t_hi(c, a, bx), a), o), n)
  F64.sub(Bool.pick(F64, F64.is_le(F64.mul(f0, f1), 0.0f64), 0.0f64, F64.min(F64.abs(f0), F64.abs(f1))), r)

def sl_at(+w: V.Dir, +m: V.Dir, +t: F64) -> F64:
  gl(gda(w, t, m))

def sl_min(+c1: V.Point, +a1: V.Dir, +bx1: List<&2, I.I>, +c2: V.Point, +a2: V.Dir) -> F64:
  +w = gx(gs(c1, c2), a2)
  +m = gx(a1, a2)
  +mm = gd(m, m)
  +t = F64.min(t_hi(c1, a1, bx1), F64.max(t_lo(c1, a1, bx1), F64.neg(F64.div(gd(w, m), mm))))
  Bool.pick(F64, F64.is_lt(0.0f64, mm), sl_at(w, m, t), gl(w))

def sl_max(+c1: V.Point, +a1: V.Dir, +bx1: List<&2, I.I>, +c2: V.Point, +a2: V.Dir) -> F64:
  +w = gx(gs(c1, c2), a2)
  +m = gx(a1, a2)
  F64.max(sl_at(w, m, t_lo(c1, a1, bx1)), sl_at(w, m, t_hi(c1, a1, bx1)))

def lb_cc(+c1: V.Point, +a1: V.Dir, +r1: F64, +b1: List<&2, I.I>, +c2: V.Point, +a2: V.Dir, +r2: F64, +b2: List<&2, I.I>) -> F64:
  F64.max(F64.sub(F64.max(sl_min(c1, a1, b1, c2, a2), sl_min(c2, a2, b2, c1, a1)), F64.add(r1, r2)),
    F64.max(F64.sub(F64.sub(r2, r1), sl_max(c1, a1, b1, c2, a2)), F64.sub(F64.sub(r1, r2), sl_max(c2, a2, b2, c1, a1))))

def lb_cs(+c: V.Point, +a: V.Dir, +r: F64, +q: V.Point, +rs: F64) -> F64:
  +dl = gl(gx(gs(q, c), a))
  F64.max(F64.sub(dl, F64.add(r, rs)), F64.sub(F64.sub(r, rs), dl))

def lb_ss(+c1: V.Point, +r1: F64, +c2: V.Point, +r2: F64) -> F64:
  +d = gl(gs(c1, c2))
  F64.max(F64.sub(d, F64.add(r1, r2)), F64.sub(F64.abs(F64.sub(r1, r2)), d))

def to_dc(+c: V.Point, +a: V.Dir, +bigr: F64, +q: V.Point) -> F64:
  +w = gs(q, c)
  +h = gd(w, a)
  +u = F64.sub(gl(gx(w, a)), bigr)
  F64.sqrt(F64.add(F64.mul(u, u), F64.mul(h, h)))

def to_df(+c: V.Point, +a: V.Dir, +bigr: F64, +q: V.Point) -> F64:
  +w = gs(q, c)
  +h = gd(w, a)
  +u = F64.add(gl(gx(w, a)), bigr)
  F64.sqrt(F64.add(F64.mul(u, u), F64.mul(h, h)))

def lb_ts(+c: V.Point, +a: V.Dir, +bigr: F64, +r: F64, +q: V.Point, +rs: F64) -> F64:
  F64.max(F64.sub(F64.abs(F64.sub(to_dc(c, a, bigr, q), r)), rs), F64.sub(rs, F64.add(to_df(c, a, bigr, q), r)))

def lb_tc(+c: V.Point, +ax: V.Dir, +bigr: F64, +r: F64, +c2: V.Point, +a2: V.Dir, +r2: F64) -> F64:
  +e = gl(gx(gs(c, c2), a2))
  Bool.pick(F64, F64.is_eq(gl(gx(ax, a2)), 0.0f64), F64.sub(F64.sub(F64.abs(F64.sub(bigr, r2)), r), e), 0.0f64)

def lb_pl(a: Sk, +o: V.Point, +n: V.Dir, +ba: List<&2, I.I>, +bo: List<&2, I.I>) -> F64:
  match a:
    case Sk_pl{+o2, +n2}: lb_pp(o, n, o2, n2, bo, ba)
    case Sk_cy{+c, +ax, +r}: lb_pc(o, n, c, ax, r, ba)
    case Sk_sp{+c, +r}: F64.sub(F64.abs(gd(gs(c, o), n)), r)
    case Sk_to{c, ax, bigr, r}: 0.0f64
    case Sk_no{}: 0.0f64

def lb_cy(a: Sk, +c: V.Point, +ax: V.Dir, +r: F64, +ba: List<&2, I.I>, +bo: List<&2, I.I>) -> F64:
  match a:
    case Sk_pl{+o, +n}: lb_pc(o, n, c, ax, r, bo)
    case Sk_cy{+c2, +a2, +r2}: lb_cc(c, ax, r, bo, c2, a2, r2, ba)
    case Sk_sp{+q, +rs}: lb_cs(c, ax, r, q, rs)
    case Sk_to{+c2, +a2, +bigr, +r2}: lb_tc(c2, a2, bigr, r2, c, ax, r)
    case Sk_no{}: 0.0f64

def lb_sp(a: Sk, +c: V.Point, +r: F64) -> F64:
  match a:
    case Sk_pl{+o, +n}: F64.sub(F64.abs(gd(gs(c, o), n)), r)
    case Sk_cy{+c2, +a2, +r2}: lb_cs(c2, a2, r2, c, r)
    case Sk_sp{+c2, +r2}: lb_ss(c, r, c2, r2)
    case Sk_to{+c2, +a2, +bigr, +r2}: lb_ts(c2, a2, bigr, r2, c, r)
    case Sk_no{}: 0.0f64

def lb_to(a: Sk, +c: V.Point, +ax: V.Dir, +bigr: F64, +r: F64) -> F64:
  match a:
    case Sk_sp{+q, +rs}: lb_ts(c, ax, bigr, r, q, rs)
    case Sk_cy{+c2, +a2, +r2}: lb_tc(c, ax, bigr, r, c2, a2, r2)
    case _: 0.0f64

def sk_lb(a: Sk, b: Sk, +ba: List<&2, I.I>, +bb: List<&2, I.I>) -> F64:
  match a:
    case Sk_pl{+o, +n}: lb_pl(b, o, n, bb, ba)
    case Sk_cy{+c, +ax, +r}: lb_cy(b, c, ax, r, bb, ba)
    case Sk_sp{+c, +r}: lb_sp(b, c, r)
    case Sk_to{+c, +ax, +bigr, +r}: lb_to(b, c, ax, bigr, r)
    case Sk_no{}: 0.0f64

def lb_safe(+x: F64, +ba: List<&2, I.I>, +bb: List<&2, I.I>) -> F64:
  +s = F64.add(F64.add(gl(gs(bxc(ba), V.Pt{0.0f64, 0.0f64, 0.0f64})), gl(gs(bxc(bb), V.Pt{0.0f64, 0.0f64, 0.0f64}))), F64.add(diag(ba), diag(bb)))
  Bool.pick(F64, F64.is_eq(x, x), F64.max(0.0f64, F64.sub(x, F64.mul(1.0e-11f64, F64.add(1.0f64, s)))), 0.0f64)

def sk_one(+a: Sk, ys: List<&2, Sk>, +ba: List<&2, I.I>, +bb: List<&2, I.I>, +acc: F64) -> F64:
  match ys:
    case []: acc
    case +b <> t: sk_one(a, t, ba, bb, F64.max(acc, sk_lb(a, b, ba, bb)))

def sks_lb(xs: List<&2, Sk>, +ys: List<&2, Sk>, +ba: List<&2, I.I>, +bb: List<&2, I.I>, +acc: F64) -> F64:
  match xs:
    case []: acc
    case +a <> t: sks_lb(t, ys, ba, bb, sk_one(a, ys, ba, bb, acc))

def pt_sks(+bx: List<&2, I.I>) -> List<&2, Sk>:
  Bool.pick(List<&2, Sk>, F64.is_eq(gl(bxh(bx)), 0.0f64), [Sk_sp{bxc(bx), 0.0f64}], [])

def en_sks(e: En, +bx: List<&2, I.I>) -> List<&2, Sk>:
  match e:
    case En_f{+f}: [fd_sk(f)]
    case En_e{c, s, +ek}: ek
    case En_v{}: pt_sks(bx)
    case _: []

def slb_e(ea: En, eb: En, +ba: List<&2, I.I>, +bb: List<&2, I.I>) -> F64:
  lb_safe(sks_lb(en_sks(ea, ba), en_sks(eb, bb), ba, bb, 0.0f64), ba, bb)

def slb(+a: Cl, +b: Cl) -> F64:
  slb_e(cl_e(a), cl_e(b), cl_bx(a), cl_bx(b))

def slb_x(+x: Cb) -> F64:
  Cb{+a, +b, ra, rb} = x
  slb(a, b)

def kx(w: Bool, +x: Cb) -> F64:
  F64.max(lbk(w, x), slb_x(x))

def root_k(lt: Bool, +w: Bool, +k0: F64, +a: Cl, +b: Cl, +h: Ph, +hi: F64, +eps: F64) -> Ph:
  match lt:
    case False{}: h
    case True{}:
      +x = {Cb{a, b, rr_f(cl_e(a), en_im(cl_e(b))), rr_f(cl_e(b), en_im(cl_e(a)))} : Cb}
      +k = F64.max(k0, kx(w, x))
      push_m(F64.is_lt(k, hi), k, x, h, eps)

def root_1(near: Bool, +w: Bool, +a: Cl, +b: Cl, +h: Ph, +hi: F64, +eps: F64) -> Ph:
  match near:
    case False{}: h
    case True{}:
      +k = lbk(w, Cb{a, b, rr_all(), rr_all()})
      root_k(F64.is_lt(k, hi), w, k, a, b, h, hi, eps)

def root_b(bs: List<&2, Cl>, +a: Cl, +h: Ph, +hi: F64, +eps: F64) -> Ph:
  match bs:
    case []: h
    case +b <> +t: root_b(t, a, root_1(F64.is_lt(box_gap(cl_bx(a), cl_bx(b)), hi), False{}, a, b, h, hi, eps), hi, eps)

def root_a(xs: List<&2, Cl>, +bs: List<&2, Cl>, +h: Ph, +hi: F64, +eps: F64) -> Ph:
  match xs:
    case []: h
    case +a <> +t: root_a(t, bs, root_b(bs, a, h, hi, eps), hi, eps)

def pd(+a: V.Point, +b: V.Point) -> F64:
  +x = F64.sub(V.pt_x(a), V.pt_x(b))
  +y = F64.sub(V.pt_y(a), V.pt_y(b))
  +z = F64.sub(V.pt_z(a), V.pt_z(b))
  F64.sqrt(F64.add(F64.mul(x, x), F64.add(F64.mul(y, y), F64.mul(z, z))))

def pl(+a: V.Point, +b: V.Point, +k: F64) -> V.Point:
  V.Pt{F64.add(V.pt_x(a), F64.mul(k, F64.sub(V.pt_x(b), V.pt_x(a)))), F64.add(V.pt_y(a), F64.mul(k, F64.sub(V.pt_y(b), V.pt_y(a)))),
    F64.add(V.pt_z(a), F64.mul(k, F64.sub(V.pt_z(b), V.pt_z(a))))}

def rq_c(ok: Bool, +p0: V.Point, +p1: V.Point, +p2: V.Point, +c: V.Point, +w: F64) -> Im.Im:
  match ok:
    case False{}: Im.M_no{}
    case True{}:
      +r = pd(p0, c)
      +e = F64.mul(1.0e-9f64, F64.add(1.0f64, r))
      +n = Im.cross(X.vsub(Im.p3(p0), Im.p3(p1)), X.vsub(Im.p3(p2), Im.p3(p1)))
      Bool.pick(Im.Im, Bool.and(F64.is_le(F64.abs(F64.sub(pd(p2, c), r)), e), F64.is_le(F64.abs(F64.sub(F64.mul(w, pd(p1, c)), r)), e)),
        Im.M_to{Im.p3(c), n, I.I{F64.sub(r, e), F64.add(r, e)}, I.ipt(0.0f64)}, Im.M_no{})

def rq_im(+p0: V.Point, +p1: V.Point, +p2: V.Point, +w0: F64, +w1: F64, +w2: F64) -> Im.Im:
  +w = F64.div(w1, F64.sqrt(F64.mul(w0, w2)))
  +m = pl(p0, p2, 0.5f64)
  +k = F64.div(F64.mul(w, w), F64.sub(1.0f64, F64.mul(w, w)))
  rq_c(Bool.and(F64.is_eq(w0, w2), Bool.and(F64.is_lt(0.0f64, w), F64.is_lt(w, 1.0f64))), p0, p1, p2, pl(m, p1, F64.neg(k)), w)

def ed_im(g: G.GVal) -> Im.Im:
  match g:
    case G.GV_rq{q}:
      G.Rq{+p0, +p1, +p2, +w0, +w1, +w2} = q
      rq_im(p0, p1, p2, w0, w1, w2)
    case G.GV_ln{l}:
      G.Ln{p, d} = l
      Im.M_cy{Im.p3(p), Im.d3(d), I.ipt(0.0f64)}
    case G.GV_cc{c}:
      G.Cc{o, u, v, +r} = c
      Im.M_to{Im.p3(o), Im.cross(Im.d3(u), Im.d3(v)), I.ipt(r), I.ipt(0.0f64)}
    case _: Im.M_no{}

def cull(cs: List<&2, Cl>, +bb: List<&2, I.I>, +hi: F64) -> List<&2, Cl>:
  match cs:
    case []: []
    case +c <> +t:
      +r = cull(t, bb, hi)
      Bool.pick(List<&2, Cl>, F64.is_lt(box_gap(cl_bx(c), bb), hi), c <> r, r)

def en_fs(fs: List<&2, SO.Fd>) -> List<&2, Cl>:
  match fs:
    case []: []
    case +f <> +t: Cl{En_f{f}, SO.fd_bx(f), unit_t(), 3u64, Mm.fc_es(SO.fd_fc(f))} <> en_fs(t)

def en_one(+f: SO.Fd) -> Cl:
  Cl{En_f{f}, SO.fd_bx(f), unit_t(), 3u64, Mm.fc_es(SO.fd_fc(f))}

def is_no(s: Im.Im) -> Bool:
  match s:
    case Im.M_no{}: True{}
    case _: False{}

def en_bp(no: Bool, +w: G.BezP, +f: SO.Fd) -> Cl:
  match no:
    case True{}: p_cl(f, BP.bq_of(w), unit_t(), unit_t())
    case False{}: en_one(f)

def en_hx_uv(u: Mm.Uv, +f: SO.Fd) -> Cl:
  match u:
    case Mm.Uv_hx{+gw, +z0, +z1}:
      +ts = HX.hx_t_span(HX.hx_unbox(gw), z0, z1)
      hx_cl(gw, z0, z1, I.I{V.v2_x(ts), V.v2_y(ts)}, unit_t())
    case _: en_one(f)

def en_g(g: G.GVal, +f: SO.Fd) -> Cl:
  match g:
    case G.GV_bp{+w}: en_bp(is_no(SO.fd_im(f)), w, f)
    case G.GV_hx{w}: en_hx_uv(Mm.fc_uv(SO.fd_fc(f)), f)
    case _: en_one(f)

def en_fsp(fs: List<&2, SO.Fd>) -> List<&2, Cl>:
  match fs:
    case []: []
    case +f <> +t: en_g(SO.fd_g(f), f) <> en_fsp(t)

def en_vs(vs: List<&2, Ty.Vertex>, +acc: List<&2, Cl>) -> List<&2, Cl>:
  match vs:
    case []: acc
    case v <> t: en_vs(t, Cl{En_v{}, Im.p3(Ty.vx_p(v)), unit_t(), 1u64, []} <> acc)

def el_cv(m: Maybe<&2, R.Cv>, +s: Im.Im, +ks: List<&2, Sk>, +cs: List<&2, Cl>, +ok: Bool, +bb: List<&2, I.I>) -> El:
  match m:
    case None{}: El{cs, False{}, bb}
    case Some{+c}: El{Cl{En_e{c, s, ks}, R.cv_box(c, unit_t()), unit_t(), 1u64, []} <> cs, ok, bb}

def ed_sk(g: G.GVal) -> Sk:
  match g:
    case G.GV_cc{c}:
      G.Cc{+o, +u, +v, +r} = c
      Sk_to{o, gu(gx(u, v)), F64.abs(r), 0.0f64}
    case G.GV_ln{l}:
      G.Ln{+p, +d} = l
      Sk_cy{p, gu(d), 0.0f64}
    case _: Sk_no{}

def el_kc(+g: G.GVal, +d: G.Dom, +ks: List<&2, Sk>, +cs: List<&2, Cl>, +ok: Bool, +bb: List<&2, I.I>) -> El:
  match g:
    case G.GV_sh{+w}: El{sh_cl([G.GV_sh{w}], I.I{G.dom_lo(d), G.dom_hi(d)}) <> cs, ok, bb}
    case _: el_cv(Q.gv_cv(g, d), ed_im(g), ed_sk(g) <> ks, cs, ok, bb)

def el_k(k: Ty.EdgeKind, +ks: List<&2, Sk>, +cs: List<&2, Cl>, +ok: Bool, +bb: List<&2, I.I>) -> El:
  match k:
    case Ty.EK_degenerate{}: El{cs, ok, bb}
    case Ty.EK_curve{+g, +d}: el_kc(g, d, ks, cs, ok, bb)

type Ek is Data:
  Ek{ i: Nat, k: Sk }

def ek_i(e: Ek) -> Nat:
  Ek{+i, k} = e
  i

def ek_cmp(a: Ek, b: Ek) -> B.Sgn:
  +x = ek_i(a)
  +y = ek_i(b)
  B.sgn_pick(Nat.is_lt(x, y), Nat.is_lt(y, x))

def sk_has(k: Sk) -> Bool:
  match k:
    case Sk_no{}: False{}
    case _: True{}

def ce_ei(c: Ty.Coedge) -> Nat:
  Ty.Ce{gen, e, fwd, trim} = c
  Ty.HE{+i, g} = e
  i

def ek_ces(hs: List<&2, Ty.HCoedge>, +tc: B.Tb<&2, Ty.Coedge>, +k: Sk, +acc: List<&2, Ek>) -> List<&2, Ek>:
  match hs:
    case []: acc
    case h <> t:
      Ty.HC{+ci, cg} = h
      ek_ces(t, tc, k, Ek{ce_ei(B.tb_get(Ty.Coedge, tc, U32.from_nat(ci))), k} <> acc)

def lp_ces(l: Ty.Loop) -> List<&2, Ty.HCoedge>:
  Ty.Lp{gen, +ces, kind} = l
  ces

def ek_lps(hs: List<&2, Ty.HLoop>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +k: Sk, +acc: List<&2, Ek>) -> List<&2, Ek>:
  match hs:
    case []: acc
    case h <> t:
      Ty.HL{+li, lg} = h
      ek_lps(t, tl, tc, k, ek_ces(lp_ces(B.tb_get(Ty.Loop, tl, U32.from_nat(li))), tc, k, acc))

def ek_fa(+g: G.GVal, +ls: List<&2, Ty.HLoop>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +acc: List<&2, Ek>) -> List<&2, Ek>:
  +k = sk_of(g)
  Bool.pick(List<&2, Ek>, sk_has(k), ek_lps(ls, tl, tc, k, acc), acc)

def ek_fas(fs: List<&2, Ty.Face>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +acc: List<&2, Ek>) -> List<&2, Ek>:
  match fs:
    case []: acc
    case f <> t:
      Ty.Fa{gen, +g, +ls, same, slv, sla} = f
      ek_fas(t, tl, tc, ek_fa(g, ls, tl, tc, acc))

def ek_hit(xs: List<&2, Ek>, +i: Nat) -> Bool:
  match xs:
    case []: False{}
    case +h <> t: Nat.is_eq(ek_i(h), i)

def el_ed(e: Ty.Edge, +ks: List<&2, Sk>, +acc: El) -> El:
  Ty.Ed{g, h0, h1, +k} = e
  El{+cs, +ok, +bb} = acc
  el_k(k, ks, cs, ok, bb)

def el_go(fuel: Nat, hit: Bool, es: List<&2, Ty.Edge>, +xs: List<&2, Ek>, +i: Nat, +cur: List<&2, Sk>, +acc: El) -> El:
  match fuel:
    case 0n: acc
    case 1n+(+f):
      match hit:
        case True{}:
          match xs:
            case []: acc
            case +h <> +t:
              Ek{j, +k} = h
              el_go(f, ek_hit(t, i), es, t, i, k <> cur, acc)
        case False{}:
          match es:
            case []: acc
            case +e <> et:
              el_go(f, ek_hit(xs, Nat.add(i, 1n)), et, xs, Nat.add(i, 1n), [], el_ed(e, cur, acc))

def ek_srt(s: B.So<&2, Ek>) -> List<&2, Ek>:
  B.So{ok, xs} = s
  xs

def el_es(+wb: Ty.Brep, +acc: El) -> El:
  +es = Ty.brep_es(wb)
  +xs = ek_srt(B.msort(~Ek, ~ek_cmp, ek_fas(Ty.brep_fas(wb), B.tb_of(Ty.Loop, Ty.brep_lps(wb), Ty.Lp{0u64, [], Ty.LK_outer{}}),
    B.tb_of(Ty.Coedge, Ty.brep_ces(wb), Ty.Ce{0u64, Ty.HE{0n, 0u64}, True{}, G.GV_f{0.0f64}}), [])))
  el_go(Nat.add(Nat.add(List.length(&2, Ty.Edge, es), List.length(&2, Ek, xs)), 1n), ek_hit(xs, 0n), es, xs, 0n, [], acc)

def el_cs(x: El) -> List<&2, Cl>:
  El{cs, ok, bb} = x
  cs

def el_ok(x: El) -> Bool:
  El{cs, ok, bb} = x
  ok

def el_bb(x: El) -> List<&2, I.I>:
  El{cs, ok, bb} = x
  bb

def ents_w(+wb: Ty.Brep, +fs: List<&2, SO.Fd>) -> El:
  el_es(wb, El{en_vs(Ty.brep_vs(wb), en_fsp(fs)), QA.fd_allok(fs), SO.bbox(fs, [])})

def ents_b(+wb: Ty.Brep) -> El:
  ents_w(wb, SO.fds_of(wb))

def ents(+b: M.Body) -> El:
  +pl = M.bd_pl(b)
  ents_b(BO.xf_brep(M.pl_m(pl), M.pl_tx(pl), M.pl_ty(pl), M.pl_tz(pl), M.bd_brep(b)))

def cert_go(ok: Bool, +ea: El, +eb: El, +lo0: F64, +hi: F64, +tol: F64) -> I.I:
  match ok:
    case False{}: I.I{lo0, hi}
    case True{}:
      +r = best_lo(root_a(cull(el_cs(ea), el_bb(eb), hi), cull(el_cs(eb), el_bb(ea), hi), Ph_e{}, hi, eps_of(hi, tol)), False{}, hi, tol)
      I.I{F64.max(lo0, I.i_lo(r)), I.i_hi(r)}

def cert_ee(+ea: El, +eb: El, +lo0: F64, +hi: F64, +tol: F64) -> I.I:
  cert_go(Bool.and(el_ok(ea), el_ok(eb)), ea, eb, lo0, hi, tol)

def cert_lo_t(+a: M.Body, +b: M.Body, +lo0: F64, +hi: F64, +tol: F64) -> I.I:
  cert_ee(ents(a), ents(b), lo0, hi, tol)

def wroot_b(bs: List<&2, Cl>, +a: Cl, +h: Ph, +hi: F64, +eps: F64) -> Ph:
  match bs:
    case []: h
    case +b <> +t: wroot_b(t, a, root_1(True{}, True{}, a, b, h, hi, eps), hi, eps)

def wroot_a(xs: List<&2, Cl>, +h: Ph, +hi: F64, +eps: F64) -> Ph:
  match xs:
    case []: h
    case +a <> +t: wroot_a(t, wroot_b(a <> t, a, h, hi, eps), hi, eps)

def wall_iv(+fs: List<&2, SO.Fd>, +cap: F64) -> I.I:
  best_lo(wroot_a(en_fs(fs), Ph_e{}, cap, eps_of(cap, 0.0f64)), True{}, cap, 0.0f64)

type Fp is Data:
  Fp{ i: Nat, j: Nat }

def cos30() -> F64:
  0.8660254037844386f64

def anti30_dir(+n: List<&2, I.I>, +d: List<&2, I.I>) -> Bool:
  +l = F64.mul(cos30(), F64.mul(vlen_lo(n), vlen_lo(d)))
  Bool.not(F64.is_lt(I.i_hi(X.vdot(n, d)), l))

def anti30_opp(+na: List<&2, I.I>, +nb: List<&2, I.I>) -> Bool:
  F64.is_le(I.i_lo(X.vdot(na, nb)), F64.neg(F64.mul(0.5f64, F64.mul(vlen_lo(na), vlen_lo(nb)))))

def anti30_box_b(ok: Bool, +nb: List<&2, I.I>, +xa: List<&2, I.I>, +xb: List<&2, I.I>) -> Bool:
  match ok:
    case False{}: False{}
    case True{}: anti30_dir(nb, X.vsub(xa, xb))

def anti30_box_a(ok: Bool, +na: List<&2, I.I>, +nb: List<&2, I.I>, +xa: List<&2, I.I>, +xb: List<&2, I.I>) -> Bool:
  match ok:
    case False{}: False{}
    case True{}: anti30_box_b(anti30_dir(na, X.vsub(xb, xa)), nb, xa, xb)

def anti30_box(+fa: SO.Fd, +xa: List<&2, I.I>, +fb: SO.Fd, +xb: List<&2, I.I>) -> Bool:
  +na = inw(fa, xa)
  +nb = inw(fb, xb)
  anti30_box_a(anti30_opp(na, nb), na, nb, xa, xb)

def anti30_pt(+fa: SO.Fd, +p: List<&2, I.I>, +fb: SO.Fd, +q: List<&2, I.I>) -> Bool:
  +na = inw(fa, p)
  +nb = inw(fb, q)
  +d = X.vsub(q, p)
  +dn = vlen_hi(d)
  +c1 = F64.is_le(F64.mul(cos30(), F64.mul(vlen_hi(na), dn)), I.i_lo(X.vdot(na, d)))
  +c2 = F64.is_le(F64.mul(cos30(), F64.mul(vlen_hi(nb), dn)), I.i_lo(X.vdot(nb, X.vsub(p, q))))
  Bool.and(F64.is_lt(0.0f64, vlen_lo(d)), Bool.and(c1, c2))

def nad_fd_ok(ea: En, eb: En, +xa: List<&2, I.I>, +xb: List<&2, I.I>) -> Bool:
  match ea:
    case En_f{+fa}:
      match eb:
        case En_f{+fb}: anti30_box(fa, xa, fb, xb)
        case _: False{}
    case _: False{}

def nad_ok(+x: Cb) -> Bool:
  Cb{+a, +b, ra, rb} = x
  nad_fd_ok(cl_e(a), cl_e(b), cl_bx(a), cl_bx(b))

def nad_lb_go(ok: Bool, +x: Cb) -> F64:
  match ok:
    case True{}: F64.max(pair_lb(x), slb_x(x))
    case False{}: V.dbl_max()

def nad_lb(+x: Cb) -> F64:
  nad_lb_go(nad_ok(x), x)

def nad_chk_ok(ok: Bool, +fa: SO.Fd, +fb: SO.Fd, +p: List<&2, I.I>, +q: List<&2, I.I>, +d: F64, +hw: F64) -> F64:
  match ok:
    case False{}: hw
    case True{}: Bool.pick(F64, anti30_pt(fa, p, fb, q), d, hw)

def nad_chk(+fa: SO.Fd, +fb: SO.Fd, +p: List<&2, I.I>, +q: List<&2, I.I>, +ea: F64, +eb: F64, +hw: F64) -> F64:
  +d = F64.add(nrm_hi(X.vsub(q, p)), F64.add(ea, eb))
  nad_chk_ok(Bool.and(F64.is_lt(d, hw), on_tol(ea, eb, d)), fa, fb, p, q, d, hw)

def fd1(xs: List<&2, SO.Fd>) -> SO.Fd:
  match xs:
    case []: SO.fd_dflt()
    case +h <> t: h

def nad_wp_mem2(ok: Bool, +fb: SO.Fd, +q: List<&2, I.I>, +d: F64, +hw: F64) -> F64:
  match ok:
    case False{}: hw
    case True{}: Bool.pick(F64, on_pt(True{}, fb, q), d, hw)

def nad_wp_mem(go: Bool, +fa: SO.Fd, +fb: SO.Fd, +p: List<&2, I.I>, +q: List<&2, I.I>, +d: F64, +hw: F64) -> F64:
  match go:
    case False{}: hw
    case True{}: nad_wp_mem2(on_pt(True{}, fa, p), fb, q, d, hw)

def nad_wp_one(go: Bool, +f: SO.Fd, +p: List<&2, I.I>, +d: F64, +hw: F64) -> F64:
  match go:
    case False{}: hw
    case True{}: Bool.pick(F64, on_pt(True{}, f, p), d, hw)

def nad_wp_f(+f: SO.Fd, +p: List<&2, I.I>) -> Wp:
  Wp{X.vfin(p), p, SO.dist(SO.fd_im(f), p)}

def nad_chk_ff2(ok: Bool, +fa: SO.Fd, +fb: SO.Fd, +p: List<&2, I.I>, +q: List<&2, I.I>, +d: F64, +hw: F64) -> F64:
  match ok:
    case False{}: hw
    case True{}: nad_wp_mem(anti30_pt(fa, p, fb, q), fa, fb, p, q, d, hw)

def nad_chk_ff(+fa: SO.Fd, +fb: SO.Fd, +pa: Wp, +pb: Wp, +hw: F64) -> F64:
  Wp{+oka, +p, +ea} = pa
  Wp{+okb, +q, +eb} = pb
  +d = F64.add(nrm_hi(X.vsub(q, p)), F64.add(ea, eb))
  nad_chk_ff2(Bool.and(Bool.and(oka, okb), Bool.and(F64.is_lt(d, hw), on_tol(ea, eb, d))), fa, fb, p, q, d, hw)

def nad_chk_ef2(ok: Bool, +fa: SO.Fd, +fb: SO.Fd, +p: List<&2, I.I>, +q: List<&2, I.I>, +d: F64, +hw: F64) -> F64:
  match ok:
    case False{}: hw
    case True{}: nad_wp_one(anti30_pt(fa, p, fb, q), fb, q, d, hw)

def nad_chk_ef(+fa: SO.Fd, +fb: SO.Fd, +p: List<&2, I.I>, +q: List<&2, I.I>, +hw: F64) -> F64:
  +ea = X.vwid(p)
  +eb = SO.dist(SO.fd_im(fb), q)
  +d = F64.add(nrm_hi(X.vsub(q, p)), F64.add(ea, eb))
  +fp = X.vfin(p)
  +fq = X.vfin(q)
  nad_chk_ef2(Bool.and(Bool.and(fp, fq), Bool.and(F64.is_lt(d, hw), on_tol(ea, eb, d))), fa, fb, p, q, d, hw)

def nad_chk_ee(+fa: SO.Fd, +fb: SO.Fd, +p: List<&2, I.I>, +q: List<&2, I.I>, +hw: F64) -> F64:
  +ea = X.vwid(p)
  +eb = X.vwid(q)
  +d = F64.add(nrm_hi(X.vsub(q, p)), F64.add(ea, eb))
  +fp = X.vfin(p)
  +fq = X.vfin(q)
  nad_chk_ok(Bool.and(Bool.and(fp, fq), Bool.and(F64.is_lt(d, hw), on_tol(ea, eb, d))), fa, fb, p, q, d, hw)

def nad_er_cl(+e: Mm.Er) -> Cl:
  +c = Mm.er_c(e)
  Cl{En_e{c, Im.M_no{}, []}, R.cv_box(c, unit_t()), unit_t(), 1u64, []}

def nad_pq_ff(+fas: List<&2, SO.Fd>, +fbs: List<&2, SO.Fd>, +q: Pq, +hw: F64) -> F64:
  Pq{+ya, +yb} = q
  +fa = fd1(fas)
  +fb = fd1(fbs)
  nad_chk_ff(fa, fb, nad_wp_f(fa, pp_p(ya)), nad_wp_f(fb, pp_p(yb)), hw)

def nad_pq_ef(+fas: List<&2, SO.Fd>, +fbs: List<&2, SO.Fd>, +q: Pq, +hw: F64) -> F64:
  Pq{+ya, +yb} = q
  nad_chk_ef(fd1(fas), fd1(fbs), pp_p(ya), pp_p(yb), hw)

def nad_pq_ee(+fas: List<&2, SO.Fd>, +fbs: List<&2, SO.Fd>, +q: Pq, +hw: F64) -> F64:
  Pq{+ya, +yb} = q
  nad_chk_ee(fd1(fas), fd1(fbs), pp_p(ya), pp_p(yb), hw)

def nad_pp_run(+ca: Cl, +cb: Cl) -> Pq:
  +xa = pp_init(cl_e(ca), cl_bx(ca), cl_t(ca))
  +xb = pull(cl_e(cb), cl_bx(cb), pp_init(cl_e(cb), cl_bx(cb), cl_t(cb)), pp_p(xa))
  pp_go(12n, ca, cb, xa, xb)

def nad_pts_one(+fas: List<&2, SO.Fd>, +fbs: List<&2, SO.Fd>, +p: List<&2, I.I>, qs: List<&2, List<&2, I.I>>, +hw: F64) -> F64:
  match qs:
    case []: hw
    case +q <> +t: nad_pts_one(fas, fbs, p, t, nad_chk(fd1(fas), fd1(fbs), p, q, X.vwid(p), X.vwid(q), hw))

def nad_pts_all(+fas: List<&2, SO.Fd>, +fbs: List<&2, SO.Fd>, ps: List<&2, List<&2, I.I>>, +qs: List<&2, List<&2, I.I>>, +hw: F64) -> F64:
  match ps:
    case []: hw
    case +p <> +t: nad_pts_all(fas, fbs, t, qs, nad_pts_one(fas, fbs, p, qs, hw))

def er_pts(es: List<&2, Mm.Er>, +acc: List<&2, List<&2, I.I>>) -> List<&2, List<&2, I.I>>:
  match es:
    case []: acc
    case +e <> +t:
      +c = Mm.er_c(e)
      er_pts(t, R.cv_box(c, I.ipt(0.0f64)) <> R.cv_box(c, I.ipt(0.5f64)) <> R.cv_box(c, I.ipt(1.0f64)) <> acc)

def nad_ec_one(+fas: List<&2, SO.Fd>, +fbs: List<&2, SO.Fd>, +ca: Cl, ebs: List<&2, Mm.Er>, +hw: F64) -> F64:
  match ebs:
    case []: hw
    case +eb <> +t: nad_ec_one(fas, fbs, ca, t, nad_pq_ee(fas, fbs, nad_pp_run(ca, nad_er_cl(eb)), hw))

def nad_ec_all(+fas: List<&2, SO.Fd>, +fbs: List<&2, SO.Fd>, eas: List<&2, Mm.Er>, +ebs: List<&2, Mm.Er>, +hw: F64) -> F64:
  match eas:
    case []: hw
    case +ea <> +t:
      +ca = nad_er_cl(ea)
      +h1 = nad_pq_ef(fas, fbs, nad_pp_run(ca, en_one(fd1(fbs))), hw)
      nad_ec_all(fas, fbs, t, ebs, nad_ec_one(fas, fbs, ca, ebs, h1))

def nad_ef_all(+fas: List<&2, SO.Fd>, +fbs: List<&2, SO.Fd>, ebs: List<&2, Mm.Er>, +hw: F64) -> F64:
  match ebs:
    case []: hw
    case +eb <> +t: nad_ef_all(fas, fbs, t, nad_pq_ef(fbs, fas, nad_pp_run(nad_er_cl(eb), en_one(fd1(fas))), hw))

def nad_seed(+fas: List<&2, SO.Fd>, +fbs: List<&2, SO.Fd>, +hw: F64) -> F64:
  +eas = Mm.fc_es(SO.fd_fc(fd1(fas)))
  +ebs = Mm.fc_es(SO.fd_fc(fd1(fbs)))
  +h1 = nad_pts_all(fas, fbs, er_pts(eas, []), er_pts(ebs, []), hw)
  +h2 = nad_ec_all(fas, fbs, eas, ebs, h1)
  +h3 = nad_ef_all(fas, fbs, ebs, h2)
  nad_pq_ff(fas, fbs, nad_pp_run(en_one(fd1(fas)), en_one(fd1(fbs))), h3)

def nad_wit_ab(+fas: List<&2, SO.Fd>, +fbs: List<&2, SO.Fd>, +a: Cl, +b: Cl, +hw: F64) -> F64:
  +pa = wp_c(a, mid(cl_bx(a)))
  +pb = wp_c(b, mid(cl_bx(b)))
  +h1 = nad_chk_ff(fd1(fas), fd1(fbs), pa, pb, hw)
  nad_pq_ff(fas, fbs, nad_pp_run(a, b), h1)

def nad_wit_eb(eb: En, +fas: List<&2, SO.Fd>, +a: Cl, +b: Cl, +hw: F64) -> F64:
  match eb:
    case En_f{+fb}: nad_wit_ab(fas, [fb], a, b, hw)
    case _: hw

def nad_wit_go(ea: En, +eb: En, +a: Cl, +b: Cl, +hw: F64) -> F64:
  match ea:
    case En_f{+fa}: nad_wit_eb(eb, [fa], a, b, hw)
    case _: hw

def nad_wit(+x: Cb, +hw: F64) -> F64:
  Cb{+a, +b, ra, rb} = x
  nad_wit_go(cl_e(a), cl_e(b), a, b, hw)

def nad_wit_if(go: Bool, +x: Cb, +hw: F64) -> F64:
  match go:
    case True{}: nad_wit(x, hw)
    case False{}: hw

def nad_push_all(xs: List<&2, Cb>, +h: Ph, +k0: F64, +hi: F64, +eps: F64) -> Ph:
  match xs:
    case []: h
    case +x <> +t:
      +k = F64.max(k0, nad_lb(x))
      nad_push_all(t, push_m(F64.is_lt(k, hi), k, x, h, eps), k0, hi, eps)

def nad_step(leaf: Bool, +k: F64, +x: Cb, +cs: List<&2, Ph>, +hw: F64, +eps: F64) -> Ph:
  match leaf:
    case True{}: pairs(cs)
    case False{}: nad_push_all(kids(x), pairs(cs), k, hw, eps)

def nad_search(fuel: Nat, stop: Bool, h: Ph, +hi: F64, +lf: F64) -> I.I:
  match fuel:
    case 0n: I.I{F64.min(lf, ph_min(h, hi)), hi}
    case 1n+(+f):
      match stop:
        case True{}: I.I{F64.min(lf, ph_min(h, hi)), hi}
        case False{}:
          match h:
            case Ph_e{}: I.I{F64.min(lf, hi), hi}
            case Ph_n{+k, q, +bw, +x, +cs}:
              +leaf = F64.is_le(bw, eps_of(hi, 0.0f64))
              +hw = F64.min(hi, nad_wit_if(Bool.or(leaf, Nat.is_eq(Nat.mod(f, 8n), 0n)), x, hi))
              +eps = eps_of(hw, 0.0f64)
              +h2 = nad_step(leaf, k, x, cs, hw, eps)
              nad_search(f, stop_of(h2, hw, eps), h2, hw, lf_of(leaf, lf, k, hw, eps))

def nad_pair_run(lt: Bool, +k: F64, +x: Cb, +fas: List<&2, SO.Fd>, +fbs: List<&2, SO.Fd>, +r: I.I) -> I.I:
  match lt:
    case False{}: r
    case True{}:
      +hi0 = I.i_hi(r)
      +hi1 = nad_seed(fas, fbs, hi0)
      +eps = eps_of(hi1, 0.0f64)
      +h = push_m(F64.is_lt(k, hi1), k, x, Ph_e{}, eps)
      +res = nad_search(40000n, stop_of(h, hi1, eps), h, hi1, V.dbl_max())
      I.I{F64.min(I.i_lo(r), I.i_lo(res)), F64.min(hi0, I.i_hi(res))}

def pl_nonpar(+a: List<&2, I.I>, +b: List<&2, I.I>) -> Bool:
  +dn = F64.mul(vlen_lo(a), vlen_lo(b))
  F64.is_lt(F64.mul(1.0e-6f64, dn), vlen_hi(Im.cross(a, b)))

def pl_oblique_ax(+n: List<&2, I.I>, +a: List<&2, I.I>) -> Bool:
  +dn = F64.mul(vlen_lo(n), vlen_lo(a))
  F64.is_lt(F64.mul(1.0e-6f64, dn), I.i_hi(iabs(X.vdot(n, a))))

def taper_pl(ib: Im.Im, +na: List<&2, I.I>) -> Bool:
  match ib:
    case Im.M_pl{ob, +nb}: pl_nonpar(na, nb)
    case Im.M_co{ob, ab, kb}: True{}
    case Im.M_cy{ob, +ab, rb}: pl_oblique_ax(na, ab)
    case _: False{}

def taper_cy(ib: Im.Im, +aa: List<&2, I.I>) -> Bool:
  match ib:
    case Im.M_pl{ob, +nb}: pl_oblique_ax(nb, aa)
    case Im.M_co{ob, ab, kb}: True{}
    case Im.M_cy{ob, +ab, rb}: pl_nonpar(aa, ab)
    case _: False{}

def taper_co(ib: Im.Im) -> Bool:
  match ib:
    case Im.M_pl{ob, nb}: True{}
    case Im.M_cy{ob, ab, rb}: True{}
    case Im.M_co{ob, ab, kb}: True{}
    case _: False{}

def taper_im(ia: Im.Im, +ib: Im.Im) -> Bool:
  match ia:
    case Im.M_pl{oa, +na}: taper_pl(ib, na)
    case Im.M_cy{oa, +aa, ra}: taper_cy(ib, aa)
    case Im.M_co{oa, aa, ka}: taper_co(ib)
    case _: False{}

def nad_pair_go(near: Bool, +fas: List<&2, SO.Fd>, +fbs: List<&2, SO.Fd>, +r: I.I) -> I.I:
  match near:
    case False{}: r
    case True{}:
      +a = en_one(fd1(fas))
      +b = en_one(fd1(fbs))
      +x = {Cb{a, b, rr_f(cl_e(a), en_im(cl_e(b))), rr_f(cl_e(b), en_im(cl_e(a)))} : Cb}
      +k = nad_lb(x)
      nad_pair_run(F64.is_lt(k, I.i_hi(r)), k, x, fas, fbs, r)

def nad_pair_tap(tap: Bool, +fa: SO.Fd, +fb: SO.Fd, +r: I.I) -> I.I:
  match tap:
    case False{}: r
    case True{}: nad_pair_go(F64.is_lt(box_gap(SO.fd_bx(fa), SO.fd_bx(fb)), I.i_hi(r)), [fa], [fb], r)

def nad_all(ps: List<&2, Fp>, +ft: B.Tb<&2, SO.Fd>, +r: I.I) -> I.I:
  match ps:
    case []: r
    case Fp{+i, +j} <> +t:
      +fa = B.tb_get(SO.Fd, ft, U32.from_nat(i))
      +fb = B.tb_get(SO.Fd, ft, U32.from_nat(j))
      nad_all(t, ft, nad_pair_tap(taper_im(SO.fd_im(fa), SO.fd_im(fb)), fa, fb, r))

def fd_max_fi(fs: List<&2, SO.Fd>, +mx: Nat) -> Nat:
  match fs:
    case []: mx
    case +f <> t: fd_max_fi(t, Nat.max(mx, SO.fd_fi(f)))

def fd_put_all(fs: List<&2, SO.Fd>, +tb: B.Tb<&2, SO.Fd>) -> B.Tb<&2, SO.Fd>:
  match fs:
    case []: tb
    case +f <> t: fd_put_all(t, B.tb_set(SO.Fd, tb, U32.from_nat(SO.fd_fi(f)), f))

def wall_nad_go(fs: List<&2, SO.Fd>, +ps: List<&2, Fp>, +r0: I.I) -> I.I:
  match fs:
    case []: r0
    case +f0 <> r:
      +all = {f0 <> r : List<&2, SO.Fd>}
      +n = Nat.add(fd_max_fi(all, 0n), 1n)
      nad_all(ps, fd_put_all(all, B.tb_of(SO.Fd, B.rep_n(SO.Fd, n, f0), f0)), r0)

def wall_iv_nad(+fs: List<&2, SO.Fd>, +ps: List<&2, Fp>, +cap: F64) -> I.I:
  wall_nad_go(fs, ps, wall_iv(fs, cap))

