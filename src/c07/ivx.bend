import Base
import ../c00/types.bend as T
import ../c06/iv.bend as I

def iz() -> I.I:
  I.ipt(0.0f64)

def has0(+a: I.I) -> Bool:
  Bool.not(Bool.or(F64.is_lt(0.0f64, I.i_lo(a)), F64.is_lt(I.i_hi(a), 0.0f64)))

def iwid(+a: I.I) -> F64:
  I.up(F64.sub(I.i_hi(a), I.i_lo(a)))

def imag(+a: I.I) -> F64:
  F64.max(F64.abs(I.i_lo(a)), F64.abs(I.i_hi(a)))

def iin(+a: I.I, +b: I.I) -> Bool:
  Bool.and(F64.is_lt(I.i_lo(b), I.i_lo(a)), F64.is_lt(I.i_hi(a), I.i_hi(b)))

def isub_of(+a: I.I, +b: I.I) -> Bool:
  Bool.and(F64.is_le(I.i_lo(b), I.i_lo(a)), F64.is_le(I.i_hi(a), I.i_hi(b)))

def idisj(+a: I.I, +b: I.I) -> Bool:
  Bool.or(F64.is_lt(I.i_hi(a), I.i_lo(b)), F64.is_lt(I.i_hi(b), I.i_lo(a)))

def imeet(+a: I.I, +b: I.I) -> I.I:
  I.I{F64.max(I.i_lo(a), I.i_lo(b)), F64.min(I.i_hi(a), I.i_hi(b))}

def iinfl(+a: I.I, +f: F64) -> I.I:
  +e = F64.add(F64.mul(f, iwid(a)), F64.mul(4.440892098500626e-16f64, imag(a)))
  I.iwiden(a, F64.add(e, 4.9406564584124654e-324f64))

def ifin(+a: I.I) -> Bool:
  Bool.and(T.is_finite(I.i_lo(a)), Bool.and(T.is_finite(I.i_hi(a)), F64.is_le(I.i_lo(a), I.i_hi(a))))

def ipos(+a: I.I) -> Bool:
  F64.is_lt(0.0f64, I.i_lo(a))

def ineg_c(+a: I.I) -> Bool:
  F64.is_lt(I.i_hi(a), 0.0f64)

def iof(+lo: F64, +hi: F64) -> I.I:
  I.I{lo, hi}

def ik(+n: F64, +d: F64) -> I.I:
  I.idiv(I.ipt(n), I.ipt(d))

def iaffine(+a: F64, +b: F64, +t: I.I) -> I.I:
  I.iadd(I.ipt(a), I.imul(I.isub(I.ipt(b), I.ipt(a)), t))

def vn(xs: List<&2, I.I>, +i: Nat) -> I.I:
  match xs:
    case []: I.ipt(F64.nan())
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: vn(t, j)

def fn_(xs: List<&2, F64>, +i: Nat) -> F64:
  match xs:
    case []: F64.nan()
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: fn_(t, j)

def vset(xs: List<&2, I.I>, +i: Nat, +v: I.I) -> List<&2, I.I>:
  match xs:
    case []: []
    case x <> t:
      match i:
        case 0n: v <> t
        case 1n+j: x <> vset(t, j, v)

def vdrop(xs: List<&2, I.I>, +i: Nat) -> List<&2, I.I>:
  match xs:
    case []: []
    case x <> t:
      match i:
        case 0n: t
        case 1n+j: x <> vdrop(t, j)

def vins(i: Nat, xs: List<&2, I.I>, +v: I.I) -> List<&2, I.I>:
  match i:
    case 0n: v <> xs
    case 1n+j:
      match xs:
        case []: [v]
        case x <> t: x <> vins(j, t, v)

def vadd_tail(xs: List<&2, I.I>, ys: List<&2, I.I>) -> List<&2, I.I>:
  match xs:
    case []: []
    case x <> t:
      match ys:
        case []: []
        case y <> u: I.iadd(x, y) <> vadd_tail(t, u)

def vadd1(+x0: I.I, ys: List<&2, I.I>) -> List<&2, I.I>:
  match ys:
    case []: []
    case +y0 <> u1: [I.iadd(x0, y0)]

def vadd2(+x0: I.I, +x1: I.I, ys: List<&2, I.I>) -> List<&2, I.I>:
  match ys:
    case []: []
    case +y0 <> u1:
      match u1:
        case []: [I.iadd(x0, y0)]
        case +y1 <> u2: [I.iadd(x0, y0), I.iadd(x1, y1)]

def vadd3(+x0: I.I, +x1: I.I, +x2: I.I, ys: List<&2, I.I>) -> List<&2, I.I>:
  match ys:
    case []: []
    case +y0 <> u1:
      match u1:
        case []: [I.iadd(x0, y0)]
        case +y1 <> u2:
          match u2:
            case []: [I.iadd(x0, y0), I.iadd(x1, y1)]
            case +y2 <> u3: [I.iadd(x0, y0), I.iadd(x1, y1), I.iadd(x2, y2)]

def vadd(xs: List<&2, I.I>, ys: List<&2, I.I>) -> List<&2, I.I>:
  match xs:
    case []: []
    case +x0 <> t1:
      match t1:
        case []: vadd1(x0, ys)
        case +x1 <> t2:
          match t2:
            case []: vadd2(x0, x1, ys)
            case +x2 <> t3:
              match t3:
                case []: vadd3(x0, x1, x2, ys)
                case +x3 <> t4: vadd_tail(x0 <> x1 <> x2 <> x3 <> t4, ys)

def vsub_tail(xs: List<&2, I.I>, ys: List<&2, I.I>) -> List<&2, I.I>:
  match xs:
    case []: []
    case x <> t:
      match ys:
        case []: []
        case y <> u: I.isub(x, y) <> vsub_tail(t, u)

def vsub1(+x0: I.I, ys: List<&2, I.I>) -> List<&2, I.I>:
  match ys:
    case []: []
    case +y0 <> u1: [I.isub(x0, y0)]

def vsub2(+x0: I.I, +x1: I.I, ys: List<&2, I.I>) -> List<&2, I.I>:
  match ys:
    case []: []
    case +y0 <> u1:
      match u1:
        case []: [I.isub(x0, y0)]
        case +y1 <> u2: [I.isub(x0, y0), I.isub(x1, y1)]

def vsub3(+x0: I.I, +x1: I.I, +x2: I.I, ys: List<&2, I.I>) -> List<&2, I.I>:
  match ys:
    case []: []
    case +y0 <> u1:
      match u1:
        case []: [I.isub(x0, y0)]
        case +y1 <> u2:
          match u2:
            case []: [I.isub(x0, y0), I.isub(x1, y1)]
            case +y2 <> u3: [I.isub(x0, y0), I.isub(x1, y1), I.isub(x2, y2)]

def vsub(xs: List<&2, I.I>, ys: List<&2, I.I>) -> List<&2, I.I>:
  match xs:
    case []: []
    case +x0 <> t1:
      match t1:
        case []: vsub1(x0, ys)
        case +x1 <> t2:
          match t2:
            case []: vsub2(x0, x1, ys)
            case +x2 <> t3:
              match t3:
                case []: vsub3(x0, x1, x2, ys)
                case +x3 <> t4: vsub_tail(x0 <> x1 <> x2 <> x3 <> t4, ys)

def vmid(xs: List<&2, I.I>) -> List<&2, F64>:
  match xs:
    case []: []
    case +x <> t: I.imid(x) <> vmid(t)

def vpts(xs: List<&2, F64>) -> List<&2, I.I>:
  match xs:
    case []: []
    case +x <> t: I.ipt(x) <> vpts(t)

def vin_zz(xs: List<&2, I.I>, zz: Bool, ys: List<&2, I.I>) -> Bool:
  match xs:
    case []: zz
    case x <> t:
      match zz:
        case False{}: False{}
        case True{}:
          match ys:
            case []: False{}
            case y <> u: vin_zz(t, iin(x, y), u)

def vin(xs: List<&2, I.I>, ys: List<&2, I.I>) -> Bool:
  vin_zz(xs, True{}, ys)

def vsub_of_zz(xs: List<&2, I.I>, zz: Bool, ys: List<&2, I.I>) -> Bool:
  match xs:
    case []: zz
    case x <> t:
      match zz:
        case False{}: False{}
        case True{}:
          match ys:
            case []: False{}
            case y <> u: vsub_of_zz(t, isub_of(x, y), u)

def vsub_of(xs: List<&2, I.I>, ys: List<&2, I.I>) -> Bool:
  vsub_of_zz(xs, True{}, ys)

def vdisj_zz(xs: List<&2, I.I>, zz: Bool, ys: List<&2, I.I>) -> Bool:
  match xs:
    case []: zz
    case x <> t:
      match zz:
        case True{}: True{}
        case False{}:
          match ys:
            case []: False{}
            case y <> u: vdisj_zz(t, idisj(x, y), u)

def vdisj(xs: List<&2, I.I>, ys: List<&2, I.I>) -> Bool:
  vdisj_zz(xs, False{}, ys)

def vmeet(xs: List<&2, I.I>, ys: List<&2, I.I>) -> List<&2, I.I>:
  match xs:
    case []: []
    case x <> t:
      match ys:
        case []: []
        case y <> u: imeet(x, y) <> vmeet(t, u)

def vhull(xs: List<&2, I.I>, ys: List<&2, I.I>) -> List<&2, I.I>:
  match xs:
    case []: []
    case x <> t:
      match ys:
        case []: []
        case y <> u: I.ihull(x, y) <> vhull(t, u)

def vany0_not_zz(xs: List<&2, I.I>, zz: Bool) -> Bool:
  match xs:
    case []: zz
    case +x <> t:
      match zz:
        case True{}: True{}
        case False{}: vany0_not_zz(t, Bool.not(has0(x)))

def vany0_not(xs: List<&2, I.I>) -> Bool:
  vany0_not_zz(xs, False{})

def vfin_zz(xs: List<&2, I.I>, zz: Bool) -> Bool:
  match xs:
    case []: zz
    case +x <> t:
      match zz:
        case False{}: False{}
        case True{}: vfin_zz(t, ifin(x))

def vfin(xs: List<&2, I.I>) -> Bool:
  vfin_zz(xs, True{})

def vwid(xs: List<&2, I.I>) -> F64:
  match xs:
    case []: 0.0f64
    case +x <> t: F64.max(iwid(x), vwid(t))

def vinfl(xs: List<&2, I.I>, +f: F64) -> List<&2, I.I>:
  match xs:
    case []: []
    case +x <> t: iinfl(x, f) <> vinfl(t, f)

def vdot_tail(xs: List<&2, I.I>, ys: List<&2, I.I>) -> I.I:
  match xs:
    case []: iz()
    case x <> t:
      match ys:
        case []: iz()
        case y <> u: I.iadd(I.imul(x, y), vdot_tail(t, u))

def vdot1(+x0: I.I, ys: List<&2, I.I>) -> I.I:
  match ys:
    case []: iz()
    case +y0 <> u1: I.iadd(I.imul(x0, y0), iz())

def vdot2(+x0: I.I, +x1: I.I, ys: List<&2, I.I>) -> I.I:
  match ys:
    case []: iz()
    case +y0 <> u1:
      match u1:
        case []: I.iadd(I.imul(x0, y0), iz())
        case +y1 <> u2: I.iadd(I.imul(x0, y0), I.iadd(I.imul(x1, y1), iz()))

def vdot3(+x0: I.I, +x1: I.I, +x2: I.I, ys: List<&2, I.I>) -> I.I:
  match ys:
    case []: iz()
    case +y0 <> u1:
      match u1:
        case []: I.iadd(I.imul(x0, y0), iz())
        case +y1 <> u2:
          match u2:
            case []: I.iadd(I.imul(x0, y0), I.iadd(I.imul(x1, y1), iz()))
            case +y2 <> u3: I.iadd(I.imul(x0, y0), I.iadd(I.imul(x1, y1), I.iadd(I.imul(x2, y2), iz())))

def vdot(xs: List<&2, I.I>, ys: List<&2, I.I>) -> I.I:
  match xs:
    case []: iz()
    case +x0 <> t1:
      match t1:
        case []: vdot1(x0, ys)
        case +x1 <> t2:
          match t2:
            case []: vdot2(x0, x1, ys)
            case +x2 <> t3:
              match t3:
                case []: vdot3(x0, x1, x2, ys)
                case +x3 <> t4: vdot_tail(x0 <> x1 <> x2 <> x3 <> t4, ys)

def fdot_pt(+s: F64, +d: I.I) -> I.I:
  +p1 = F64.mul(s, I.i_lo(d))
  +p2 = F64.mul(s, I.i_hi(d))
  I.I{I.dn(F64.min(p1, p2)), I.up(F64.max(p1, p2))}

def fdot_tail(xs: List<&2, F64>, ys: List<&2, I.I>) -> I.I:
  match xs:
    case []: iz()
    case x <> t:
      match ys:
        case []: iz()
        case y <> u: I.iadd(fdot_pt(x, y), fdot_tail(t, u))

def fdot1(+x0: F64, ys: List<&2, I.I>) -> I.I:
  match ys:
    case []: iz()
    case +y0 <> u1: I.iadd(fdot_pt(x0, y0), iz())

def fdot2(+x0: F64, +x1: F64, ys: List<&2, I.I>) -> I.I:
  match ys:
    case []: iz()
    case +y0 <> u1:
      match u1:
        case []: I.iadd(fdot_pt(x0, y0), iz())
        case +y1 <> u2: I.iadd(fdot_pt(x0, y0), I.iadd(fdot_pt(x1, y1), iz()))

def fdot3(+x0: F64, +x1: F64, +x2: F64, ys: List<&2, I.I>) -> I.I:
  match ys:
    case []: iz()
    case +y0 <> u1:
      match u1:
        case []: I.iadd(fdot_pt(x0, y0), iz())
        case +y1 <> u2:
          match u2:
            case []: I.iadd(fdot_pt(x0, y0), I.iadd(fdot_pt(x1, y1), iz()))
            case +y2 <> u3: I.iadd(fdot_pt(x0, y0), I.iadd(fdot_pt(x1, y1), I.iadd(fdot_pt(x2, y2), iz())))

def fdot(xs: List<&2, F64>, ys: List<&2, I.I>) -> I.I:
  match xs:
    case []: iz()
    case +x0 <> t1:
      match t1:
        case []: fdot1(x0, ys)
        case +x1 <> t2:
          match t2:
            case []: fdot2(x0, x1, ys)
            case +x2 <> t3:
              match t3:
                case []: fdot3(x0, x1, x2, ys)
                case +x3 <> t4: fdot_tail(x0 <> x1 <> x2 <> x3 <> t4, ys)

def mv(ms: List<&2, List<&2, I.I>>, +xs: List<&2, I.I>) -> List<&2, I.I>:
  match ms:
    case []: []
    case r <> t: vdot(r, xs) <> mv(t, xs)

def fmv(ms: List<&2, List<&2, F64>>, +xs: List<&2, I.I>) -> List<&2, I.I>:
  match ms:
    case []: []
    case r <> t: fdot(r, xs) <> fmv(t, xs)

def col(ms: List<&2, List<&2, I.I>>, +j: Nat) -> List<&2, I.I>:
  match ms:
    case []: []
    case r <> t: vn(r, j) <> col(t, j)

def cols(n: Nat, +ms: List<&2, List<&2, I.I>>, +j: Nat) -> List<&2, List<&2, I.I>>:
  match n:
    case 0n: []
    case 1n+m: col(ms, j) <> cols(m, ms, Nat.add(j, 1n))

def fm_row(+y: List<&2, F64>, +cs: List<&2, List<&2, I.I>>) -> List<&2, I.I>:
  match cs:
    case []: []
    case c <> t: fdot(y, c) <> fm_row(y, t)

def fmm(ys: List<&2, List<&2, F64>>, +cs: List<&2, List<&2, I.I>>) -> List<&2, List<&2, I.I>>:
  match ys:
    case []: []
    case y <> t: fm_row(y, cs) <> fmm(t, cs)

def id_minus_row(r: List<&2, I.I>, +i: Nat, +j: Nat) -> List<&2, I.I>:
  match r:
    case []: []
    case +x <> t: Bool.pick(I.I, Nat.is_eq(i, j), I.isub(I.ipt(1.0f64), x), I.ineg(x)) <> id_minus_row(t, i, Nat.add(j, 1n))

def id_minus(ms: List<&2, List<&2, I.I>>, +i: Nat) -> List<&2, List<&2, I.I>>:
  match ms:
    case []: []
    case r <> t: id_minus_row(r, i, 0n) <> id_minus(t, Nat.add(i, 1n))

def mdrop_col(ms: List<&2, List<&2, I.I>>, +k: Nat) -> List<&2, List<&2, I.I>>:
  match ms:
    case []: []
    case r <> t: vdrop(r, k) <> mdrop_col(t, k)

def mmid_row(r: List<&2, I.I>) -> List<&2, F64>:
  match r:
    case []: []
    case +x <> t: I.imid(x) <> mmid_row(t)

def mmid(ms: List<&2, List<&2, I.I>>) -> List<&2, List<&2, F64>>:
  match ms:
    case []: []
    case r <> t: mmid_row(r) <> mmid(t)
