import Base
import ../c00/types.bend as T

def fnth(xs: List<&2, F64>, +i: Nat) -> F64:
  match xs:
    case []: F64.nan()
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: fnth(t, j)

def rnth(rs: List<&2, List<&2, F64>>, +i: Nat) -> List<&2, F64>:
  match rs:
    case []: []
    case r <> t:
      match i:
        case 0n: r
        case 1n+j: rnth(t, j)

def rscale(r: List<&2, F64>, +s: F64) -> List<&2, F64>:
  match r:
    case []: []
    case x <> t: F64.mul(x, s) <> rscale(t, s)

def raxpy(r: List<&2, F64>, +s: F64, p: List<&2, F64>) -> List<&2, F64>:
  match r:
    case []: []
    case x <> t:
      match p:
        case []: []
        case y <> u: F64.sub(x, F64.mul(s, y)) <> raxpy(t, s, u)

def unit_row(n: Nat, +i: Nat, +j: Nat) -> List<&2, F64>:
  match n:
    case 0n: []
    case 1n+m: Bool.pick(F64, Nat.is_eq(i, j), 1.0f64, 0.0f64) <> unit_row(m, i, Nat.add(j, 1n))

def augment(rs: List<&2, List<&2, F64>>, +n: Nat, +i: Nat) -> List<&2, List<&2, F64>>:
  match rs:
    case []: []
    case r <> t: List.append(&2, F64, r, unit_row(n, i, 0n)) <> augment(t, n, Nat.add(i, 1n))

def piv_go(rs: List<&2, List<&2, F64>>, +k: Nat, +i: Nat, +best: Nat, +bv: F64) -> Nat:
  match rs:
    case []: best
    case r <> t:
      +a = F64.abs(fnth(r, k))
      +take = Bool.and(Nat.is_le(k, i), F64.is_lt(bv, a))
      piv_go(t, k, Nat.add(i, 1n), Bool.pick(Nat, take, i, best), Bool.pick(F64, take, a, bv))

def swap_go(rs: List<&2, List<&2, F64>>, +a: Nat, +b: Nat, +ra: List<&2, F64>, +rb: List<&2, F64>, +i: Nat) -> List<&2, List<&2, F64>>:
  match rs:
    case []: []
    case r <> t: Bool.pick(List<&2, F64>, Nat.is_eq(i, a), rb, Bool.pick(List<&2, F64>, Nat.is_eq(i, b), ra, r)) <> swap_go(t, a, b, ra, rb, Nat.add(i, 1n))

def swap(+rs: List<&2, List<&2, F64>>, +a: Nat, +b: Nat) -> List<&2, List<&2, F64>>:
  swap_go(rs, a, b, rnth(rs, a), rnth(rs, b), 0n)

def elim_go(rs: List<&2, List<&2, F64>>, +k: Nat, +pr: List<&2, F64>, +i: Nat) -> List<&2, List<&2, F64>>:
  match rs:
    case []: []
    case +r <> t: Bool.pick(List<&2, F64>, Nat.is_eq(i, k), pr, raxpy(r, fnth(r, k), pr)) <> elim_go(t, k, pr, Nat.add(i, 1n))

def gj_step(+rs: List<&2, List<&2, F64>>, +k: Nat) -> List<&2, List<&2, F64>>:
  +p = piv_go(rs, k, 0n, k, 0.0f64)
  +sw = swap(rs, k, p)
  +pv = fnth(rnth(sw, k), k)
  +pr = rscale(rnth(sw, k), F64.div(1.0f64, pv))
  elim_go(sw, k, pr, 0n)

def gj_go(n: Nat, +rs: List<&2, List<&2, F64>>, +k: Nat) -> List<&2, List<&2, F64>>:
  match n:
    case 0n: rs
    case 1n+m: gj_go(m, gj_step(rs, k), Nat.add(k, 1n))

def rdrop(n: Nat, r: List<&2, F64>) -> List<&2, F64>:
  match n:
    case 0n: r
    case 1n+m:
      match r:
        case []: []
        case x <> t: rdrop(m, t)

def right_half(rs: List<&2, List<&2, F64>>, +n: Nat) -> List<&2, List<&2, F64>>:
  match rs:
    case []: []
    case r <> t: rdrop(n, r) <> right_half(t, n)

def rfin_zz(r: List<&2, F64>, zz: Bool) -> Bool:
  match r:
    case []: zz
    case +x <> t:
      match zz:
        case False{}: False{}
        case True{}: rfin_zz(t, T.is_finite(x))

def rfin(r: List<&2, F64>) -> Bool:
  rfin_zz(r, True{})

def mfin_zz(rs: List<&2, List<&2, F64>>, zz: Bool) -> Bool:
  match rs:
    case []: zz
    case r <> t:
      match zz:
        case False{}: False{}
        case True{}: mfin_zz(t, rfin(r))

def mfin(rs: List<&2, List<&2, F64>>) -> Bool:
  mfin_zz(rs, True{})

def inv_gj(+rs: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  +n = List.length(&2, List<&2, F64>, rs)
  +r = right_half(gj_go(n, augment(rs, n, 0n), 0n), n)
  Bool.pick(List<&2, List<&2, F64>>, mfin(r), r, [])

def inv_or(ok: Bool, +r: List<&2, List<&2, F64>>, +rs: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  match ok:
    case True{}: r
    case False{}: inv_gj(rs)

def inv1(+a: F64) -> List<&2, List<&2, F64>>:
  +ia = F64.div(1.0f64, a)
  Bool.pick(List<&2, List<&2, F64>>, T.is_finite(ia), [[ia]], [])

def inv2(+a: F64, +b: F64, +c: F64, +d: F64, +rs: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  +det = F64.sub(F64.mul(a, d), F64.mul(b, c))
  +r = {[[F64.div(d, det), F64.div(F64.neg(b), det)], [F64.div(F64.neg(c), det), F64.div(a, det)]] : List<&2, List<&2, F64>>}
  inv_or(mfin(r), r, rs)

def inv3(+a: F64, +b: F64, +c: F64, +d: F64, +e: F64, +f: F64, +g: F64, +h: F64, +i: F64, +rs: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  +c00 = F64.sub(F64.mul(e, i), F64.mul(f, h))
  +c01 = F64.sub(F64.mul(f, g), F64.mul(d, i))
  +c02 = F64.sub(F64.mul(d, h), F64.mul(e, g))
  +c10 = F64.sub(F64.mul(c, h), F64.mul(b, i))
  +c11 = F64.sub(F64.mul(a, i), F64.mul(c, g))
  +c12 = F64.sub(F64.mul(b, g), F64.mul(a, h))
  +c20 = F64.sub(F64.mul(b, f), F64.mul(c, e))
  +c21 = F64.sub(F64.mul(c, d), F64.mul(a, f))
  +c22 = F64.sub(F64.mul(a, e), F64.mul(b, d))
  +det = F64.add(F64.mul(a, c00), F64.add(F64.mul(b, c01), F64.mul(c, c02)))
  +r = {[[F64.div(c00, det), F64.div(c10, det), F64.div(c20, det)],
         [F64.div(c01, det), F64.div(c11, det), F64.div(c21, det)],
         [F64.div(c02, det), F64.div(c12, det), F64.div(c22, det)]] : List<&2, List<&2, F64>>}
  inv_or(mfin(r), r, rs)

def inv_r3(+r0: List<&2, F64>, +r1: List<&2, F64>, +r2: List<&2, F64>, +rs: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  match r0:
    case +a <> +t0:
      match t0:
        case +b <> +t01:
          match t01:
            case +c <> t02:
              match r1:
                case +d <> +t1:
                  match t1:
                    case +e <> +t11:
                      match t11:
                        case +f <> t12:
                          match r2:
                            case +g <> +t2:
                              match t2:
                                case +h <> +t21:
                                  match t21:
                                    case +i <> t22: inv3(a, b, c, d, e, f, g, h, i, rs)
                                    case []: inv_gj(rs)
                                case []: inv_gj(rs)
                            case []: inv_gj(rs)
                        case []: inv_gj(rs)
                    case []: inv_gj(rs)
                case []: inv_gj(rs)
            case []: inv_gj(rs)
        case []: inv_gj(rs)
    case []: inv_gj(rs)

def inv_r2(+r0: List<&2, F64>, +r1: List<&2, F64>, +rs: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  match r0:
    case +a <> +t0:
      match t0:
        case +b <> t01:
          match r1:
            case +c <> +t1:
              match t1:
                case +d <> t11: inv2(a, b, c, d, rs)
                case []: inv_gj(rs)
            case []: inv_gj(rs)
        case []: inv_gj(rs)
    case []: inv_gj(rs)

def inv_r1(+r0: List<&2, F64>, +rs: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  match r0:
    case +a <> t0: inv1(a)
    case []: inv_gj(rs)

def inv(rs: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  match rs:
    case []: []
    case +r0 <> +t1:
      match t1:
        case []: inv_r1(r0, [r0])
        case +r1 <> +t2:
          match t2:
            case []: inv_r2(r0, r1, [r0, r1])
            case +r2 <> +t3:
              match t3:
                case []: inv_r3(r0, r1, r2, [r0, r1, r2])
                case +r3 <> t4: inv_gj(r0 <> r1 <> r2 <> r3 <> t4)
