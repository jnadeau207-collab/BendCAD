import Base
import ../c00/types.bend as T
import ../c01/types.bend as V
import ../c06/iv.bend as I
import ./ivx.bend as X

type Rb is Data:
  Rb{ x: List<&2, I.I>, y: List<&2, I.I>, z: List<&2, I.I>, w: List<&2, I.I>, b: F64Buf }

def iv_pack_go(xs: List<&2, I.I>, acc: F64Buf) -> F64Buf:
  match xs:
    case []: acc
    case +c <> t: iv_pack_go(t, F64Buf.push(F64Buf.push(acc, I.i_lo(c)), I.i_hi(c)))

def rb_mk(+x: List<&2, I.I>, +y: List<&2, I.I>, +z: List<&2, I.I>, +w: List<&2, I.I>) -> Rb:
  +n = U32.from_nat(List.length(&2, I.I, x))
  +b3 = iv_pack_go(w, iv_pack_go(z, iv_pack_go(y, iv_pack_go(x, F64Buf.with_cap(U32.mul(n, 8))))))
  Rb{x, y, z, w, b3}

type Cv is Data:
  Cv{ rb: Rb, a: F64, b: F64 }

type Bd is Data:
  Bd{ b: List<&2, I.I>, d: List<&2, I.I> }

def comb(+a: I.I, +b: I.I, +t: I.I) -> I.I:
  I.iadd(a, I.imul(t, I.isub(b, a)))

def imul_pt(+s: F64, +d: I.I) -> I.I:
  +p1 = F64.mul(s, I.i_lo(d))
  +p2 = F64.mul(s, I.i_hi(d))
  I.I{I.dn(F64.min(p1, p2)), I.up(F64.max(p1, p2))}

def comb_pt(+a: I.I, +b: I.I, +s: F64) -> I.I:
  +al = I.i_lo(a)
  +ah = I.i_hi(a)
  +dl = F64.next_down(F64.sub(I.i_lo(b), ah))
  +dh = F64.next_up(F64.sub(I.i_hi(b), al))
  +p1 = F64.mul(s, dl)
  +p2 = F64.mul(s, dh)
  I.I{F64.next_down(F64.add(al, F64.next_down(F64.min(p1, p2)))), F64.next_up(F64.add(ah, F64.next_up(F64.max(p1, p2))))}

def tl(cs: List<&2, I.I>) -> List<&2, I.I>:
  match cs:
    case []: []
    case c <> t: t

def zipc(xs: List<&2, I.I>, ys: List<&2, I.I>, +t: I.I) -> List<&2, I.I>:
  match xs:
    case []: []
    case x <> u:
      match ys:
        case []: []
        case y <> v: comb(x, y, t) <> zipc(u, v, t)

def lvl_go(rest: List<&2, I.I>, +prev: I.I, +t: I.I) -> List<&2, I.I>:
  match rest:
    case []: []
    case +c <> u: comb(prev, c, t) <> lvl_go(u, c, t)

def lvl(cs: List<&2, I.I>, +t: I.I) -> List<&2, I.I>:
  match cs:
    case []: []
    case +c0 <> u: lvl_go(u, c0, t)

def lvl_pt_go(rest: List<&2, I.I>, +prev: I.I, +s: F64) -> List<&2, I.I>:
  match rest:
    case []: []
    case +c <> u: comb_pt(prev, c, s) <> lvl_pt_go(u, c, s)

def lvl_pt(cs: List<&2, I.I>, +s: F64) -> List<&2, I.I>:
  match cs:
    case []: []
    case +c0 <> u: lvl_pt_go(u, c0, s)

def blossom(ts: List<&2, I.I>, cs: List<&2, I.I>) -> I.I:
  match ts:
    case []: X.vn(cs, 0n)
    case t <> u: blossom(u, lvl(cs, t))

def blossom_rep(k: Nat, +t: I.I, cs: List<&2, I.I>) -> I.I:
  match k:
    case 0n: X.vn(cs, 0n)
    case 1n+m: blossom_rep(m, t, lvl(cs, t))

def blossom_rep_pt(k: Nat, +s: F64, cs: List<&2, I.I>) -> I.I:
  match k:
    case 0n: X.vn(cs, 0n)
    case 1n+m: blossom_rep_pt(m, s, lvl_pt(cs, s))

def reps(n: Nat, +a: I.I, +rest: List<&2, I.I>) -> List<&2, I.I>:
  match n:
    case 0n: rest
    case 1n+m: a <> reps(m, a, rest)

def tri(k: Nat, +cs: List<&2, I.I>, +a: I.I, +acc: List<&2, List<&2, I.I>>) -> List<&2, List<&2, I.I>>:
  match k:
    case 0n: cs <> acc
    case 1n+j: tri(j, lvl(cs, a), a, cs <> acc)

def rlv(ls: List<&2, List<&2, I.I>>, +b: I.I, +i: Nat) -> List<&2, I.I>:
  match ls:
    case []: []
    case l <> t: blossom_rep(i, b, l) <> rlv(t, b, Nat.add(i, 1n))

def same_f(+x: F64, +y: F64) -> Bool:
  Bool.and(F64.is_eq(x, y), F64.is_eq(F64.div(1.0f64, x), F64.div(1.0f64, y)))

def same_pt(+a: I.I, +b: I.I) -> Bool:
  +x = I.i_lo(a)
  +y = I.i_lo(b)
  +u = I.i_hi(a)
  +v = I.i_hi(b)
  Bool.and(Bool.and(F64.is_eq(x, u), F64.is_eq(y, v)), same_f(x, y))

def restr_2(pt: Bool, +c0: I.I, +c1: I.I, +a: I.I, +b: I.I) -> List<&2, I.I>:
  match pt:
    case True{}:
      +r0 = comb(c0, c1, a)
      [r0, r0]
    case False{}: [comb(c0, c1, a), comb(c0, c1, b)]

def restr_3(pt: Bool, +c0: I.I, +c1: I.I, +c2: I.I, +a: I.I, +b: I.I) -> List<&2, I.I>:
  match pt:
    case True{}:
      +r0 = comb(comb(c0, c1, a), comb(c1, c2, a), a)
      [r0, r0, r0]
    case False{}:
      +a0 = comb(c0, c1, a)
      +a1 = comb(c1, c2, a)
      +b0 = comb(c0, c1, b)
      +b1 = comb(c1, c2, b)
      [comb(a0, a1, a), comb(a0, a1, b), comb(b0, b1, b)]

def restr_4(pt: Bool, +c0: I.I, +c1: I.I, +c2: I.I, +c3: I.I, +a: I.I, +b: I.I) -> List<&2, I.I>:
  match pt:
    case True{}:
      +a0 = comb(c0, c1, a)
      +a1 = comb(c1, c2, a)
      +a2 = comb(c2, c3, a)
      +r0 = comb(comb(a0, a1, a), comb(a1, a2, a), a)
      [r0, r0, r0, r0]
    case False{}:
      +a0 = comb(c0, c1, a)
      +a1 = comb(c1, c2, a)
      +a2 = comb(c2, c3, a)
      +a01 = comb(a0, a1, a)
      +a12 = comb(a1, a2, a)
      +b0 = comb(c0, c1, b)
      +b1 = comb(c1, c2, b)
      +b2 = comb(c2, c3, b)
      [comb(a01, a12, a), comb(a01, a12, b), comb(comb(a0, a1, b), comb(a1, a2, b), b), comb(comb(b0, b1, b), comb(b1, b2, b), b)]

def restr_5(pt: Bool, +c0: I.I, +c1: I.I, +c2: I.I, +c3: I.I, +c4: I.I, +a: I.I, +b: I.I) -> List<&2, I.I>:
  match pt:
    case True{}:
      +a0 = comb(c0, c1, a)
      +a1 = comb(c1, c2, a)
      +a2 = comb(c2, c3, a)
      +a3 = comb(c3, c4, a)
      +a01 = comb(a0, a1, a)
      +a12 = comb(a1, a2, a)
      +a23 = comb(a2, a3, a)
      +r0 = comb(comb(a01, a12, a), comb(a12, a23, a), a)
      [r0, r0, r0, r0, r0]
    case False{}:
      +a0 = comb(c0, c1, a)
      +a1 = comb(c1, c2, a)
      +a2 = comb(c2, c3, a)
      +a3 = comb(c3, c4, a)
      +a01 = comb(a0, a1, a)
      +a12 = comb(a1, a2, a)
      +a23 = comb(a2, a3, a)
      +a012 = comb(a01, a12, a)
      +a123 = comb(a12, a23, a)
      +c0b = comb(a0, a1, b)
      +c1b = comb(a1, a2, b)
      +c2b = comb(a2, a3, b)
      +b0 = comb(c0, c1, b)
      +b1 = comb(c1, c2, b)
      +b2 = comb(c2, c3, b)
      +b3 = comb(c3, c4, b)
      +b01 = comb(b0, b1, b)
      +b12 = comb(b1, b2, b)
      +b23 = comb(b2, b3, b)
      [comb(a012, a123, a), comb(a012, a123, b), comb(comb(a01, a12, b), comb(a12, a23, b), b),
       comb(comb(c0b, c1b, b), comb(c1b, c2b, b), b), comb(comb(b01, b12, b), comb(b12, b23, b), b)]

def restr_k(pt: Bool, +cs: List<&2, I.I>, +a: I.I, +b: I.I, +n: Nat) -> List<&2, I.I>:
  match pt:
    case True{}: reps(n, blossom_rep(Nat.sub(n, 1n), a, cs), [])
    case False{}: rlv(tri(Nat.sub(n, 1n), cs, a, []), b, 0n)

def restr(cs: List<&2, I.I>, +a: I.I, +b: I.I) -> List<&2, I.I>:
  match cs:
    case []: []
    case +c0 <> t1:
      match t1:
        case []: [c0]
        case +c1 <> t2:
          match t2:
            case []: restr_2(same_pt(a, b), c0, c1, a, b)
            case +c2 <> t3:
              match t3:
                case []: restr_3(same_pt(a, b), c0, c1, c2, a, b)
                case +c3 <> t4:
                  match t4:
                    case []: restr_4(same_pt(a, b), c0, c1, c2, c3, a, b)
                    case +c4 <> t5:
                      match t5:
                        case []: restr_5(same_pt(a, b), c0, c1, c2, c3, c4, a, b)
                        case +c5 <> +t6:
                          +all = {c0 <> c1 <> c2 <> c3 <> c4 <> c5 <> t6 : List<&2, I.I>}
                          +n = Nat.add(6n, List.length(&2, I.I, t6))
                          restr_k(same_pt(a, b), all, a, b, n)

def hull_go(cs: List<&2, I.I>, +acc: I.I) -> I.I:
  match cs:
    case []: acc
    case +c <> t: hull_go(t, I.ihull(acc, c))

def hull(cs: List<&2, I.I>) -> I.I:
  match cs:
    case []: I.I{F64.div(1.0f64, 0.0f64), F64.neg(F64.div(1.0f64, 0.0f64))}
    case +c <> t: hull_go(t, c)

def hodo_go(cs: List<&2, I.I>, +d: F64) -> List<&2, I.I>:
  match cs:
    case []: []
    case +c <> t:
      match t:
        case []: []
        case +c2 <> u: imul_pt(d, I.isub(c2, c)) <> hodo_go(t, d)

def hodo(cs: List<&2, I.I>) -> List<&2, I.I>:
  match cs:
    case []: []
    case +c0 <> t1:
      match t1:
        case []: []
        case +c1 <> t2:
          match t2:
            case []: [imul_pt(1.0f64, I.isub(c1, c0))]
            case +c2 <> t3:
              match t3:
                case []: [imul_pt(2.0f64, I.isub(c1, c0)), imul_pt(2.0f64, I.isub(c2, c1))]
                case +c3 <> t4:
                  match t4:
                    case []: [imul_pt(3.0f64, I.isub(c1, c0)), imul_pt(3.0f64, I.isub(c2, c1)), imul_pt(3.0f64, I.isub(c3, c2))]
                    case +c4 <> t5:
                      match t5:
                        case []:
                          [imul_pt(4.0f64, I.isub(c1, c0)), imul_pt(4.0f64, I.isub(c2, c1)),
                           imul_pt(4.0f64, I.isub(c3, c2)), imul_pt(4.0f64, I.isub(c4, c3))]
                        case +c5 <> +t6:
                          +all = {c0 <> c1 <> c2 <> c3 <> c4 <> c5 <> t6 : List<&2, I.I>}
                          +d = U64.to_f64(U64.from_nat(Nat.add(5n, List.length(&2, I.I, t6))))
                          hodo_go(all, d)

def qdiv(xs: List<&2, I.I>, ws: List<&2, I.I>) -> List<&2, I.I>:
  match xs:
    case []: []
    case x <> t:
      match ws:
        case []: []
        case w <> u: I.idiv(x, w) <> qdiv(t, u)

def qdiv_hull_go(xs: List<&2, I.I>, ws: List<&2, I.I>, +acc: I.I) -> I.I:
  match xs:
    case []: acc
    case x <> t:
      match ws:
        case []: acc
        case w <> u: qdiv_hull_go(t, u, I.ihull(acc, I.idiv(x, w)))

def qdiv_hull(xs: List<&2, I.I>, ws: List<&2, I.I>) -> I.I:
  match xs:
    case []: I.I{F64.div(1.0f64, 0.0f64), F64.neg(F64.div(1.0f64, 0.0f64))}
    case x <> t:
      match ws:
        case []: I.I{F64.div(1.0f64, 0.0f64), F64.neg(F64.div(1.0f64, 0.0f64))}
        case w <> u: qdiv_hull_go(t, u, I.idiv(x, w))

def allpos_zz(ws: List<&2, I.I>, zz: Bool) -> Bool:
  match ws:
    case []: zz
    case +w <> t:
      match zz:
        case False{}: False{}
        case True{}: allpos_zz(t, X.ipos(w))

def allpos(ws: List<&2, I.I>) -> Bool:
  allpos_zz(ws, True{})

def is_one(+w: I.I) -> Bool:
  Bool.and(F64.is_eq(I.i_lo(w), 1.0f64), F64.is_eq(I.i_hi(w), 1.0f64))

def allone_zz(ws: List<&2, I.I>, zz: Bool) -> Bool:
  match ws:
    case []: zz
    case +w <> t:
      match zz:
        case False{}: False{}
        case True{}: allone_zz(t, is_one(w))

def allone(ws: List<&2, I.I>) -> Bool:
  allone_zz(ws, True{})

# Fast register-only evaluation & restriction for F64 endpoints (degrees 0..4)

def eval_pt(cs: List<&2, I.I>, +s: F64) -> I.I:
  match cs:
    case []: I.ipt(F64.nan())
    case +c0 <> t1:
      match t1:
        case []: c0
        case +c1 <> t2:
          match t2:
            case []: comb_pt(c0, c1, s)
            case +c2 <> t3:
              match t3:
                case []: comb_pt(comb_pt(c0, c1, s), comb_pt(c1, c2, s), s)
                case +c3 <> t4:
                  match t4:
                    case []:
                      +a0 = comb_pt(c0, c1, s)
                      +a1 = comb_pt(c1, c2, s)
                      +a2 = comb_pt(c2, c3, s)
                      comb_pt(comb_pt(a0, a1, s), comb_pt(a1, a2, s), s)
                    case +c4 <> t5:
                      match t5:
                        case []:
                          +a0 = comb_pt(c0, c1, s)
                          +a1 = comb_pt(c1, c2, s)
                          +a2 = comb_pt(c2, c3, s)
                          +a3 = comb_pt(c3, c4, s)
                          +a01 = comb_pt(a0, a1, s)
                          +a12 = comb_pt(a1, a2, s)
                          +a23 = comb_pt(a2, a3, s)
                          comb_pt(comb_pt(a01, a12, s), comb_pt(a12, a23, s), s)
                        case +c5 <> +t6:
                          +all = {c0 <> c1 <> c2 <> c3 <> c4 <> c5 <> t6 : List<&2, I.I>}
                          blossom_rep_pt(Nat.add(5n, List.length(&2, I.I, t6)), s, all)

def rs_pt_2(+c0: I.I, +c1: I.I, +lo: F64, +hi: F64) -> List<&2, I.I>:
  [comb_pt(c0, c1, lo), comb_pt(c0, c1, hi)]

def rs_pt_3(+c0: I.I, +c1: I.I, +c2: I.I, +lo: F64, +hi: F64) -> List<&2, I.I>:
  +a0 = comb_pt(c0, c1, lo)
  +a1 = comb_pt(c1, c2, lo)
  +b0 = comb_pt(c0, c1, hi)
  +b1 = comb_pt(c1, c2, hi)
  [comb_pt(a0, a1, lo), comb_pt(a0, a1, hi), comb_pt(b0, b1, hi)]

def rs_pt_4(+c0: I.I, +c1: I.I, +c2: I.I, +c3: I.I, +lo: F64, +hi: F64) -> List<&2, I.I>:
  +a0 = comb_pt(c0, c1, lo)
  +a1 = comb_pt(c1, c2, lo)
  +a2 = comb_pt(c2, c3, lo)
  +a01 = comb_pt(a0, a1, lo)
  +a12 = comb_pt(a1, a2, lo)
  +b0 = comb_pt(c0, c1, hi)
  +b1 = comb_pt(c1, c2, hi)
  +b2 = comb_pt(c2, c3, hi)
  [comb_pt(a01, a12, lo), comb_pt(a01, a12, hi), comb_pt(comb_pt(a0, a1, hi), comb_pt(a1, a2, hi), hi),
   comb_pt(comb_pt(b0, b1, hi), comb_pt(b1, b2, hi), hi)]

def rs_pt_5(+c0: I.I, +c1: I.I, +c2: I.I, +c3: I.I, +c4: I.I, +lo: F64, +hi: F64) -> List<&2, I.I>:
  +a0 = comb_pt(c0, c1, lo)
  +a1 = comb_pt(c1, c2, lo)
  +a2 = comb_pt(c2, c3, lo)
  +a3 = comb_pt(c3, c4, lo)
  +a01 = comb_pt(a0, a1, lo)
  +a12 = comb_pt(a1, a2, lo)
  +a23 = comb_pt(a2, a3, lo)
  +a012 = comb_pt(a01, a12, lo)
  +a123 = comb_pt(a12, a23, lo)
  +c0b = comb_pt(a0, a1, hi)
  +c1b = comb_pt(a1, a2, hi)
  +c2b = comb_pt(a2, a3, hi)
  +b0 = comb_pt(c0, c1, hi)
  +b1 = comb_pt(c1, c2, hi)
  +b2 = comb_pt(c2, c3, hi)
  +b3 = comb_pt(c3, c4, hi)
  +b01 = comb_pt(b0, b1, hi)
  +b12 = comb_pt(b1, b2, hi)
  +b23 = comb_pt(b2, b3, hi)
  [comb_pt(a012, a123, lo), comb_pt(a012, a123, hi), comb_pt(comb_pt(a01, a12, hi), comb_pt(a12, a23, hi), hi),
   comb_pt(comb_pt(c0b, c1b, hi), comb_pt(c1b, c2b, hi), hi), comb_pt(comb_pt(b01, b12, hi), comb_pt(b12, b23, hi), hi)]

def rs_f(cs: List<&2, I.I>, +lo: F64, +hi: F64) -> List<&2, I.I>:
  match cs:
    case []: []
    case +c0 <> t1:
      match t1:
        case []: [c0]
        case +c1 <> t2:
          match t2:
            case []: rs_pt_2(c0, c1, lo, hi)
            case +c2 <> t3:
              match t3:
                case []: rs_pt_3(c0, c1, c2, lo, hi)
                case +c3 <> t4:
                  match t4:
                    case []: rs_pt_4(c0, c1, c2, c3, lo, hi)
                    case +c4 <> t5:
                      match t5:
                        case []: rs_pt_5(c0, c1, c2, c3, c4, lo, hi)
                        case +c5 <> t6:
                          restr(c0 <> c1 <> c2 <> c3 <> c4 <> c5 <> t6, I.ipt(lo), I.ipt(hi))

def rs_k_pt(pt: Bool, +cs: List<&2, I.I>, +lo: F64, +hi: F64) -> List<&2, I.I>:
  match pt:
    case True{}: reps(List.length(&2, I.I, cs), eval_pt(cs, lo), [])
    case False{}: rs_f(cs, lo, hi)

def rs_k(full: Bool, +cs: List<&2, I.I>, +lo: F64, +hi: F64) -> List<&2, I.I>:
  match full:
    case True{}: cs
    case False{}: rs_k_pt(same_f(lo, hi), cs, lo, hi)

def rs(+cs: List<&2, I.I>, +t: I.I) -> List<&2, I.I>:
  +lo = I.i_lo(t)
  +hi = I.i_hi(t)
  rs_k(Bool.and(F64.is_eq(lo, 0.0f64), F64.is_eq(hi, 1.0f64)), cs, lo, hi)

def box_k(pos: Bool, +xs: List<&2, I.I>, +ws: List<&2, I.I>) -> I.I:
  match pos:
    case True{}: qdiv_hull(xs, ws)
    case False{}: I.idiv(hull(xs), hull(ws))

def coord_box(+xs: List<&2, I.I>, +ws: List<&2, I.I>) -> I.I:
  box_k(allpos(ws), xs, ws)

# Register-only fused coord_box for degrees 1..4 (zero intermediate list allocations)

def qh2(+r0: I.I, +r1: I.I, +w0: I.I, +w1: I.I) -> I.I:
  I.ihull(I.idiv(r0, w0), I.idiv(r1, w1))

def qh3(+r0: I.I, +r1: I.I, +r2: I.I, +w0: I.I, +w1: I.I, +w2: I.I) -> I.I:
  I.ihull(I.ihull(I.idiv(r0, w0), I.idiv(r1, w1)), I.idiv(r2, w2))

def qh4(+r0: I.I, +r1: I.I, +r2: I.I, +r3: I.I, +w0: I.I, +w1: I.I, +w2: I.I, +w3: I.I) -> I.I:
  I.ihull(I.ihull(I.ihull(I.idiv(r0, w0), I.idiv(r1, w1)), I.idiv(r2, w2)), I.idiv(r3, w3))

def qh5(+r0: I.I, +r1: I.I, +r2: I.I, +r3: I.I, +r4: I.I, +w0: I.I, +w1: I.I, +w2: I.I, +w3: I.I, +w4: I.I) -> I.I:
  I.ihull(I.ihull(I.ihull(I.ihull(I.idiv(r0, w0), I.idiv(r1, w1)), I.idiv(r2, w2)), I.idiv(r3, w3)), I.idiv(r4, w4))

def cb2_v(pos: Bool, +r0: I.I, +r1: I.I, +w0: I.I, +w1: I.I, +hw: I.I) -> I.I:
  match pos:
    case True{}: qh2(r0, r1, w0, w1)
    case False{}: I.idiv(I.ihull(r0, r1), hw)

def cb3_v(pos: Bool, +r0: I.I, +r1: I.I, +r2: I.I, +w0: I.I, +w1: I.I, +w2: I.I, +hw: I.I) -> I.I:
  match pos:
    case True{}: qh3(r0, r1, r2, w0, w1, w2)
    case False{}: I.idiv(I.ihull(I.ihull(r0, r1), r2), hw)

def cb4_v(pos: Bool, +r0: I.I, +r1: I.I, +r2: I.I, +r3: I.I, +w0: I.I, +w1: I.I, +w2: I.I, +w3: I.I, +hw: I.I) -> I.I:
  match pos:
    case True{}: qh4(r0, r1, r2, r3, w0, w1, w2, w3)
    case False{}: I.idiv(I.ihull(I.ihull(I.ihull(r0, r1), r2), r3), hw)

def cb5_v(pos: Bool, +r0: I.I, +r1: I.I, +r2: I.I, +r3: I.I, +r4: I.I, +w0: I.I, +w1: I.I, +w2: I.I, +w3: I.I, +w4: I.I, +hw: I.I) -> I.I:
  match pos:
    case True{}: qh5(r0, r1, r2, r3, r4, w0, w1, w2, w3, w4)
    case False{}: I.idiv(I.ihull(I.ihull(I.ihull(I.ihull(r0, r1), r2), r3), r4), hw)

def cbox2(xs: List<&2, I.I>, +full: Bool, +lo: F64, +hi: F64, +pos: Bool, +w0: I.I, +w1: I.I, +hw: I.I) -> I.I:
  match xs:
    case +c0 <> +t1:
      match t1:
        case +c1 <> t2:
          match full:
            case True{}: cb2_v(pos, c0, c1, w0, w1, hw)
            case False{}: cb2_v(pos, comb_pt(c0, c1, lo), comb_pt(c0, c1, hi), w0, w1, hw)
        case []: box_k(pos, xs, [w0, w1])
    case []: box_k(pos, xs, [w0, w1])

def cbox3(xs: List<&2, I.I>, +full: Bool, +lo: F64, +hi: F64, +pos: Bool, +w0: I.I, +w1: I.I, +w2: I.I, +hw: I.I) -> I.I:
  match xs:
    case +c0 <> +t1:
      match t1:
        case +c1 <> +t2:
          match t2:
            case +c2 <> t3:
              match full:
                case True{}: cb3_v(pos, c0, c1, c2, w0, w1, w2, hw)
                case False{}:
                  +a0 = comb_pt(c0, c1, lo)
                  +a1 = comb_pt(c1, c2, lo)
                  +b0 = comb_pt(c0, c1, hi)
                  +b1 = comb_pt(c1, c2, hi)
                  cb3_v(pos, comb_pt(a0, a1, lo), comb_pt(a0, a1, hi), comb_pt(b0, b1, hi), w0, w1, w2, hw)
            case []: box_k(pos, xs, [w0, w1, w2])
        case []: box_k(pos, xs, [w0, w1, w2])
    case []: box_k(pos, xs, [w0, w1, w2])

def cbox4(xs: List<&2, I.I>, +full: Bool, +lo: F64, +hi: F64, +pos: Bool, +w0: I.I, +w1: I.I, +w2: I.I, +w3: I.I, +hw: I.I) -> I.I:
  match xs:
    case +c0 <> +t1:
      match t1:
        case +c1 <> +t2:
          match t2:
            case +c2 <> +t3:
              match t3:
                case +c3 <> t4:
                  match full:
                    case True{}: cb4_v(pos, c0, c1, c2, c3, w0, w1, w2, w3, hw)
                    case False{}:
                      +a0 = comb_pt(c0, c1, lo)
                      +a1 = comb_pt(c1, c2, lo)
                      +a2 = comb_pt(c2, c3, lo)
                      +a01 = comb_pt(a0, a1, lo)
                      +a12 = comb_pt(a1, a2, lo)
                      +b0 = comb_pt(c0, c1, hi)
                      +b1 = comb_pt(c1, c2, hi)
                      +b2 = comb_pt(c2, c3, hi)
                      cb4_v(pos, comb_pt(a01, a12, lo), comb_pt(a01, a12, hi),
                        comb_pt(comb_pt(a0, a1, hi), comb_pt(a1, a2, hi), hi),
                        comb_pt(comb_pt(b0, b1, hi), comb_pt(b1, b2, hi), hi), w0, w1, w2, w3, hw)
                case []: box_k(pos, xs, [w0, w1, w2, w3])
            case []: box_k(pos, xs, [w0, w1, w2, w3])
        case []: box_k(pos, xs, [w0, w1, w2, w3])
    case []: box_k(pos, xs, [w0, w1, w2, w3])

def cbox5(xs: List<&2, I.I>, +full: Bool, +lo: F64, +hi: F64, +pos: Bool, +w0: I.I, +w1: I.I, +w2: I.I, +w3: I.I, +w4: I.I, +hw: I.I) -> I.I:
  match xs:
    case +c0 <> +t1:
      match t1:
        case +c1 <> +t2:
          match t2:
            case +c2 <> +t3:
              match t3:
                case +c3 <> +t4:
                  match t4:
                    case +c4 <> t5:
                      match full:
                        case True{}: cb5_v(pos, c0, c1, c2, c3, c4, w0, w1, w2, w3, w4, hw)
                        case False{}:
                          +a0 = comb_pt(c0, c1, lo)
                          +a1 = comb_pt(c1, c2, lo)
                          +a2 = comb_pt(c2, c3, lo)
                          +a3 = comb_pt(c3, c4, lo)
                          +a01 = comb_pt(a0, a1, lo)
                          +a12 = comb_pt(a1, a2, lo)
                          +a23 = comb_pt(a2, a3, lo)
                          +a012 = comb_pt(a01, a12, lo)
                          +a123 = comb_pt(a12, a23, lo)
                          +c0b = comb_pt(a0, a1, hi)
                          +c1b = comb_pt(a1, a2, hi)
                          +c2b = comb_pt(a2, a3, hi)
                          +b0 = comb_pt(c0, c1, hi)
                          +b1 = comb_pt(c1, c2, hi)
                          +b2 = comb_pt(c2, c3, hi)
                          +b3 = comb_pt(c3, c4, hi)
                          +b01 = comb_pt(b0, b1, hi)
                          +b12 = comb_pt(b1, b2, hi)
                          +b23 = comb_pt(b2, b3, hi)
                          cb5_v(pos, comb_pt(a012, a123, lo), comb_pt(a012, a123, hi),
                            comb_pt(comb_pt(a01, a12, hi), comb_pt(a12, a23, hi), hi),
                            comb_pt(comb_pt(c0b, c1b, hi), comb_pt(c1b, c2b, hi), hi),
                            comb_pt(comb_pt(b01, b12, hi), comb_pt(b12, b23, hi), hi), w0, w1, w2, w3, w4, hw)
                    case []: box_k(pos, xs, [w0, w1, w2, w3, w4])
                case []: box_k(pos, xs, [w0, w1, w2, w3, w4])
            case []: box_k(pos, xs, [w0, w1, w2, w3, w4])
        case []: box_k(pos, xs, [w0, w1, w2, w3, w4])
    case []: box_k(pos, xs, [w0, w1, w2, w3, w4])

def rbox_w2(+w0: I.I, +w1: I.I, +x: List<&2, I.I>, +y: List<&2, I.I>, +z: List<&2, I.I>, +full: Bool, +lo: F64, +hi: F64) -> List<&2, I.I>:
  +pos = Bool.and(X.ipos(w0), X.ipos(w1))
  +hw = I.ihull(w0, w1)
  [cbox2(x, full, lo, hi, pos, w0, w1, hw), cbox2(y, full, lo, hi, pos, w0, w1, hw), cbox2(z, full, lo, hi, pos, w0, w1, hw)]

def rbox_w3(+w0: I.I, +w1: I.I, +w2: I.I, +x: List<&2, I.I>, +y: List<&2, I.I>, +z: List<&2, I.I>, +full: Bool, +lo: F64, +hi: F64) -> List<&2, I.I>:
  +pos = Bool.and(X.ipos(w0), Bool.and(X.ipos(w1), X.ipos(w2)))
  +hw = I.ihull(I.ihull(w0, w1), w2)
  [cbox3(x, full, lo, hi, pos, w0, w1, w2, hw), cbox3(y, full, lo, hi, pos, w0, w1, w2, hw), cbox3(z, full, lo, hi, pos, w0, w1, w2, hw)]

def rbox_w4(+w0: I.I, +w1: I.I, +w2: I.I, +w3: I.I, +x: List<&2, I.I>, +y: List<&2, I.I>, +z: List<&2, I.I>, +full: Bool, +lo: F64, +hi: F64) -> List<&2, I.I>:
  +pos = Bool.and(Bool.and(X.ipos(w0), X.ipos(w1)), Bool.and(X.ipos(w2), X.ipos(w3)))
  +hw = I.ihull(I.ihull(I.ihull(w0, w1), w2), w3)
  [cbox4(x, full, lo, hi, pos, w0, w1, w2, w3, hw), cbox4(y, full, lo, hi, pos, w0, w1, w2, w3, hw), cbox4(z, full, lo, hi, pos, w0, w1, w2, w3, hw)]

def rbox_w5(+w0: I.I, +w1: I.I, +w2: I.I, +w3: I.I, +w4: I.I, +x: List<&2, I.I>, +y: List<&2, I.I>, +z: List<&2, I.I>, +full: Bool, +lo: F64, +hi: F64) -> List<&2, I.I>:
  +pos = Bool.and(Bool.and(X.ipos(w0), X.ipos(w1)), Bool.and(X.ipos(w2), Bool.and(X.ipos(w3), X.ipos(w4))))
  +hw = I.ihull(I.ihull(I.ihull(I.ihull(w0, w1), w2), w3), w4)
  [cbox5(x, full, lo, hi, pos, w0, w1, w2, w3, w4, hw), cbox5(y, full, lo, hi, pos, w0, w1, w2, w3, w4, hw), cbox5(z, full, lo, hi, pos, w0, w1, w2, w3, w4, hw)]

def rb_box_seg(w: List<&2, I.I>, +x: List<&2, I.I>, +y: List<&2, I.I>, +z: List<&2, I.I>, +full: Bool, +lo: F64, +hi: F64) -> List<&2, I.I>:
  match w:
    case +w0 <> t1:
      match t1:
        case +w1 <> t2:
          match t2:
            case []:
              match full:
                case True{}: rbox_w2(w0, w1, x, y, z, True{}, lo, hi)
                case False{}: rbox_w2(comb_pt(w0, w1, lo), comb_pt(w0, w1, hi), x, y, z, False{}, lo, hi)
            case +w2 <> t3:
              match t3:
                case []:
                  match full:
                    case True{}: rbox_w3(w0, w1, w2, x, y, z, True{}, lo, hi)
                    case False{}:
                      +a0 = comb_pt(w0, w1, lo)
                      +a1 = comb_pt(w1, w2, lo)
                      +b0 = comb_pt(w0, w1, hi)
                      +b1 = comb_pt(w1, w2, hi)
                      rbox_w3(comb_pt(a0, a1, lo), comb_pt(a0, a1, hi), comb_pt(b0, b1, hi), x, y, z, False{}, lo, hi)
                case +w3 <> t4:
                  match t4:
                    case []:
                      match full:
                        case True{}: rbox_w4(w0, w1, w2, w3, x, y, z, True{}, lo, hi)
                        case False{}:
                          +a0 = comb_pt(w0, w1, lo)
                          +a1 = comb_pt(w1, w2, lo)
                          +a2 = comb_pt(w2, w3, lo)
                          +a01 = comb_pt(a0, a1, lo)
                          +a12 = comb_pt(a1, a2, lo)
                          +b0 = comb_pt(w0, w1, hi)
                          +b1 = comb_pt(w1, w2, hi)
                          +b2 = comb_pt(w2, w3, hi)
                          rbox_w4(comb_pt(a01, a12, lo), comb_pt(a01, a12, hi),
                            comb_pt(comb_pt(a0, a1, hi), comb_pt(a1, a2, hi), hi),
                            comb_pt(comb_pt(b0, b1, hi), comb_pt(b1, b2, hi), hi), x, y, z, False{}, lo, hi)
                    case +w4 <> t5:
                      match t5:
                        case []:
                          match full:
                            case True{}: rbox_w5(w0, w1, w2, w3, w4, x, y, z, True{}, lo, hi)
                            case False{}:
                              +a0 = comb_pt(w0, w1, lo)
                              +a1 = comb_pt(w1, w2, lo)
                              +a2 = comb_pt(w2, w3, lo)
                              +a3 = comb_pt(w3, w4, lo)
                              +a01 = comb_pt(a0, a1, lo)
                              +a12 = comb_pt(a1, a2, lo)
                              +a23 = comb_pt(a2, a3, lo)
                              +a012 = comb_pt(a01, a12, lo)
                              +a123 = comb_pt(a12, a23, lo)
                              +c0b = comb_pt(a0, a1, hi)
                              +c1b = comb_pt(a1, a2, hi)
                              +c2b = comb_pt(a2, a3, hi)
                              +b0 = comb_pt(w0, w1, hi)
                              +b1 = comb_pt(w1, w2, hi)
                              +b2 = comb_pt(w2, w3, hi)
                              +b3 = comb_pt(w3, w4, hi)
                              +b01 = comb_pt(b0, b1, hi)
                              +b12 = comb_pt(b1, b2, hi)
                              +b23 = comb_pt(b2, b3, hi)
                              rbox_w5(comb_pt(a012, a123, lo), comb_pt(a012, a123, hi),
                                comb_pt(comb_pt(a01, a12, hi), comb_pt(a12, a23, hi), hi),
                                comb_pt(comb_pt(c0b, c1b, hi), comb_pt(c1b, c2b, hi), hi),
                                comb_pt(comb_pt(b01, b12, hi), comb_pt(b12, b23, hi), hi), x, y, z, False{}, lo, hi)
                        case +w5 <> +t6:
                          +wa = {w0 <> w1 <> w2 <> w3 <> w4 <> w5 <> t6 : List<&2, I.I>}
                          +ws = rs_k(full, wa, lo, hi)
                          +pos = allpos(ws)
                          [box_k(pos, rs_k(full, x, lo, hi), ws), box_k(pos, rs_k(full, y, lo, hi), ws), box_k(pos, rs_k(full, z, lo, hi), ws)]
        case []:
          +ws = rs_k(full, [w0], lo, hi)
          +pos = allpos(ws)
          [box_k(pos, rs_k(full, x, lo, hi), ws), box_k(pos, rs_k(full, y, lo, hi), ws), box_k(pos, rs_k(full, z, lo, hi), ws)]
    case []:
      +ws = rs_k(full, [], lo, hi)
      +pos = allpos(ws)
      [box_k(pos, rs_k(full, x, lo, hi), ws), box_k(pos, rs_k(full, y, lo, hi), ws), box_k(pos, rs_k(full, z, lo, hi), ws)]

def rb_box_pt(pt: Bool, +x: List<&2, I.I>, +y: List<&2, I.I>, +z: List<&2, I.I>, +w: List<&2, I.I>, +full: Bool, +lo: F64, +hi: F64) -> List<&2, I.I>:
  match pt:
    case True{}:
      +pw = eval_pt(w, lo)
      [I.idiv(eval_pt(x, lo), pw), I.idiv(eval_pt(y, lo), pw), I.idiv(eval_pt(z, lo), pw)]
    case False{}: rb_box_seg(w, x, y, z, full, lo, hi)

def rb_box(r: Rb, +t: I.I) -> List<&2, I.I>:
  Rb{x, y, z, w, +b} = r
  +q = F64Buf.bern_rbox_iv(b, I.i_lo(t), I.i_hi(t))
  [I.I{F64Buf.get(q, 0), F64Buf.get(q, 1)}, I.I{F64Buf.get(q, 2), F64Buf.get(q, 3)}, I.I{F64Buf.get(q, 4), F64Buf.get(q, 5)}]

def qder(+n: I.I, +dn: I.I, +w: I.I, +dw: I.I) -> I.I:
  I.idiv(I.isub(I.imul(dn, w), I.imul(n, dw)), I.isq(w))

def hull_rs2(full: Bool, pt: Bool, +d0: I.I, +d1: I.I, +lo: F64, +hi: F64) -> I.I:
  match full:
    case True{}: I.ihull(d0, d1)
    case False{}:
      match pt:
        case True{}: comb_pt(d0, d1, lo)
        case False{}: I.ihull(comb_pt(d0, d1, lo), comb_pt(d0, d1, hi))

def hull_rs3(full: Bool, pt: Bool, +d0: I.I, +d1: I.I, +d2: I.I, +lo: F64, +hi: F64) -> I.I:
  match full:
    case True{}: I.ihull(I.ihull(d0, d1), d2)
    case False{}:
      match pt:
        case True{}: comb_pt(comb_pt(d0, d1, lo), comb_pt(d1, d2, lo), lo)
        case False{}:
          +a0 = comb_pt(d0, d1, lo)
          +a1 = comb_pt(d1, d2, lo)
          +b0 = comb_pt(d0, d1, hi)
          +b1 = comb_pt(d1, d2, hi)
          I.ihull(I.ihull(comb_pt(a0, a1, lo), comb_pt(a0, a1, hi)), comb_pt(b0, b1, hi))

def hull_rs4(full: Bool, pt: Bool, +d0: I.I, +d1: I.I, +d2: I.I, +d3: I.I, +lo: F64, +hi: F64) -> I.I:
  match full:
    case True{}: I.ihull(I.ihull(I.ihull(d0, d1), d2), d3)
    case False{}:
      match pt:
        case True{}:
          +a0 = comb_pt(d0, d1, lo)
          +a1 = comb_pt(d1, d2, lo)
          +a2 = comb_pt(d2, d3, lo)
          comb_pt(comb_pt(a0, a1, lo), comb_pt(a1, a2, lo), lo)
        case False{}:
          +a0 = comb_pt(d0, d1, lo)
          +a1 = comb_pt(d1, d2, lo)
          +a2 = comb_pt(d2, d3, lo)
          +a01 = comb_pt(a0, a1, lo)
          +a12 = comb_pt(a1, a2, lo)
          +b0 = comb_pt(d0, d1, hi)
          +b1 = comb_pt(d1, d2, hi)
          +b2 = comb_pt(d2, d3, hi)
          I.ihull(I.ihull(I.ihull(comb_pt(a01, a12, lo), comb_pt(a01, a12, hi)),
            comb_pt(comb_pt(a0, a1, hi), comb_pt(a1, a2, hi), hi)),
            comb_pt(comb_pt(b0, b1, hi), comb_pt(b1, b2, hi), hi))

def hd_f(xs: List<&2, I.I>, +full: Bool, +pt: Bool, +lo: F64, +hi: F64) -> I.I:
  match xs:
    case []: I.I{F64.div(1.0f64, 0.0f64), F64.neg(F64.div(1.0f64, 0.0f64))}
    case +c0 <> t1:
      match t1:
        case []: I.I{F64.div(1.0f64, 0.0f64), F64.neg(F64.div(1.0f64, 0.0f64))}
        case +c1 <> t2:
          match t2:
            case []: imul_pt(1.0f64, I.isub(c1, c0))
            case +c2 <> t3:
              match t3:
                case []: hull_rs2(full, pt, imul_pt(2.0f64, I.isub(c1, c0)), imul_pt(2.0f64, I.isub(c2, c1)), lo, hi)
                case +c3 <> t4:
                  match t4:
                    case []:
                      hull_rs3(full, pt, imul_pt(3.0f64, I.isub(c1, c0)), imul_pt(3.0f64, I.isub(c2, c1)),
                        imul_pt(3.0f64, I.isub(c3, c2)), lo, hi)
                    case +c4 <> t5:
                      match t5:
                        case []:
                          hull_rs4(full, pt, imul_pt(4.0f64, I.isub(c1, c0)), imul_pt(4.0f64, I.isub(c2, c1)),
                            imul_pt(4.0f64, I.isub(c3, c2)), imul_pt(4.0f64, I.isub(c4, c3)), lo, hi)
                        case +c5 <> t6:
                          hull(rs_k(full, hodo(c0 <> c1 <> c2 <> c3 <> c4 <> c5 <> t6), lo, hi))

def hd(+xs: List<&2, I.I>, +t: I.I) -> I.I:
  +lo = I.i_lo(t)
  +hi = I.i_hi(t)
  hd_f(xs, Bool.and(F64.is_eq(lo, 0.0f64), F64.is_eq(hi, 1.0f64)), same_f(lo, hi), lo, hi)

def hull_rs(xs: List<&2, I.I>, +full: Bool, +pt: Bool, +lo: F64, +hi: F64) -> I.I:
  match xs:
    case []: I.I{F64.div(1.0f64, 0.0f64), F64.neg(F64.div(1.0f64, 0.0f64))}
    case +c0 <> t1:
      match t1:
        case []: c0
        case +c1 <> t2:
          match t2:
            case []: hull_rs2(full, pt, c0, c1, lo, hi)
            case +c2 <> t3:
              match t3:
                case []: hull_rs3(full, pt, c0, c1, c2, lo, hi)
                case +c3 <> t4:
                  match t4:
                    case []: hull_rs4(full, pt, c0, c1, c2, c3, lo, hi)
                    case +c4 <> t5: hull(rs_k(full, c0 <> c1 <> c2 <> c3 <> c4 <> t5, lo, hi))

def der_k(poly: Bool, +x: List<&2, I.I>, +y: List<&2, I.I>, +z: List<&2, I.I>, +w: List<&2, I.I>, +full: Bool, +pt: Bool, +lo: F64, +hi: F64) -> List<&2, I.I>:
  match poly:
    case True{}: [hd_f(x, full, pt, lo, hi), hd_f(y, full, pt, lo, hi), hd_f(z, full, pt, lo, hi)]
    case False{}:
      +hw = hull_rs(w, full, pt, lo, hi)
      +dw = hd_f(w, full, pt, lo, hi)
      [qder(hull_rs(x, full, pt, lo, hi), hd_f(x, full, pt, lo, hi), hw, dw),
       qder(hull_rs(y, full, pt, lo, hi), hd_f(y, full, pt, lo, hi), hw, dw),
       qder(hull_rs(z, full, pt, lo, hi), hd_f(z, full, pt, lo, hi), hw, dw)]

type BD1 is Data:
  BD1{ bx: I.I, dv: I.I }

def bd1_bx(a: BD1) -> I.I:
  BD1{bx, dv} = a
  bx

def bd1_dv(a: BD1) -> I.I:
  BD1{bx, dv} = a
  dv

def bd_rat3_c_go(full: Bool, pt: Bool, +c0: I.I, +c1: I.I, +c2: I.I, +lo: F64, +hi: F64, +pos: Bool,
    +rw0: I.I, +rw1: I.I, +rw2: I.I, +hw: I.I, +dw: I.I, +dx: I.I) -> BD1:
  match full:
    case True{}:
      BD1{cb3_v(pos, c0, c1, c2, rw0, rw1, rw2, hw), qder(I.ihull(I.ihull(c0, c1), c2), dx, hw, dw)}
    case False{}:
      match pt:
        case True{}:
          +p = comb_pt(comb_pt(c0, c1, lo), comb_pt(c1, c2, lo), lo)
          BD1{I.idiv(p, rw0), qder(p, dx, hw, dw)}
        case False{}:
          +a0 = comb_pt(c0, c1, lo)
          +a1 = comb_pt(c1, c2, lo)
          +b0 = comb_pt(c0, c1, hi)
          +b1 = comb_pt(c1, c2, hi)
          +r0 = comb_pt(a0, a1, lo)
          +r1 = comb_pt(a0, a1, hi)
          +r2 = comb_pt(b0, b1, hi)
          BD1{cb3_v(pos, r0, r1, r2, rw0, rw1, rw2, hw), qder(I.ihull(I.ihull(r0, r1), r2), dx, hw, dw)}

def bd_rat3_c(xs: List<&2, I.I>, +full: Bool, +pt: Bool, +lo: F64, +hi: F64, +pos: Bool,
    +rw0: I.I, +rw1: I.I, +rw2: I.I, +hw: I.I, +dw: I.I) -> BD1:
  match xs:
    case +c0 <> t1:
      match t1:
        case +c1 <> t2:
          match t2:
            case +c2 <> t3:
              match t3:
                case []:
                  +dx = hull_rs2(full, pt, imul_pt(2.0f64, I.isub(c1, c0)), imul_pt(2.0f64, I.isub(c2, c1)), lo, hi)
                  bd_rat3_c_go(full, pt, c0, c1, c2, lo, hi, pos, rw0, rw1, rw2, hw, dw, dx)
                case +c3 <> +t4:
                  +all = {c0 <> c1 <> c2 <> c3 <> t4 : List<&2, I.I>}
                  +rx = rs_k(full, all, lo, hi)
                  BD1{box_k(pos, rx, [rw0, rw1, rw2]), qder(hull(rx), hd_f(all, full, pt, lo, hi), hw, dw)}
            case []:
              +rx = rs_k(full, [c0, c1], lo, hi)
              BD1{box_k(pos, rx, [rw0, rw1, rw2]), qder(hull(rx), hd_f([c0, c1], full, pt, lo, hi), hw, dw)}
        case []:
          +rx = rs_k(full, [c0], lo, hi)
          BD1{box_k(pos, rx, [rw0, rw1, rw2]), qder(hull(rx), hd_f([c0], full, pt, lo, hi), hw, dw)}
    case []: BD1{I.ipt(F64.nan()), I.ipt(F64.nan())}

def bd_rat3_go(+x: List<&2, I.I>, +y: List<&2, I.I>, +z: List<&2, I.I>, +full: Bool, +pt: Bool, +lo: F64, +hi: F64,
    +rw0: I.I, +rw1: I.I, +rw2: I.I, +dw: I.I) -> Bd:
  +pos = Bool.and(X.ipos(rw0), Bool.and(X.ipos(rw1), X.ipos(rw2)))
  +hw = I.ihull(I.ihull(rw0, rw1), rw2)
  +bx = bd_rat3_c(x, full, pt, lo, hi, pos, rw0, rw1, rw2, hw, dw)
  +by = bd_rat3_c(y, full, pt, lo, hi, pos, rw0, rw1, rw2, hw, dw)
  +bz = bd_rat3_c(z, full, pt, lo, hi, pos, rw0, rw1, rw2, hw, dw)
  Bd{[bd1_bx(bx), bd1_bx(by), bd1_bx(bz)], [bd1_dv(bx), bd1_dv(by), bd1_dv(bz)]}

def bd_rat3_w(full: Bool, pt: Bool, +w0: I.I, +w1: I.I, +w2: I.I, +x: List<&2, I.I>, +y: List<&2, I.I>, +z: List<&2, I.I>,
    +lo: F64, +hi: F64, +dw: I.I) -> Bd:
  match full:
    case True{}: bd_rat3_go(x, y, z, True{}, pt, lo, hi, w0, w1, w2, dw)
    case False{}:
      match pt:
        case True{}:
          +pw = comb_pt(comb_pt(w0, w1, lo), comb_pt(w1, w2, lo), lo)
          bd_rat3_go(x, y, z, False{}, True{}, lo, hi, pw, pw, pw, dw)
        case False{}:
          +a0 = comb_pt(w0, w1, lo)
          +a1 = comb_pt(w1, w2, lo)
          +b0 = comb_pt(w0, w1, hi)
          +b1 = comb_pt(w1, w2, hi)
          bd_rat3_go(x, y, z, False{}, False{}, lo, hi, comb_pt(a0, a1, lo), comb_pt(a0, a1, hi), comb_pt(b0, b1, hi), dw)

def bd_rat_gen(+x: List<&2, I.I>, +y: List<&2, I.I>, +z: List<&2, I.I>, +w: List<&2, I.I>, +full: Bool, +pt: Bool, +lo: F64, +hi: F64) -> Bd:
  +rx = rs_k(full, x, lo, hi)
  +ry = rs_k(full, y, lo, hi)
  +rz = rs_k(full, z, lo, hi)
  +rw = rs_k(full, w, lo, hi)
  +pos = allpos(rw)
  +hw = hull(rw)
  +dw = hd_f(w, full, pt, lo, hi)
  Bd{[box_k(pos, rx, rw), box_k(pos, ry, rw), box_k(pos, rz, rw)],
    [qder(hull(rx), hd_f(x, full, pt, lo, hi), hw, dw), qder(hull(ry), hd_f(y, full, pt, lo, hi), hw, dw), qder(hull(rz), hd_f(z, full, pt, lo, hi), hw, dw)]}

def bd_rat(w: List<&2, I.I>, +x: List<&2, I.I>, +y: List<&2, I.I>, +z: List<&2, I.I>, +full: Bool, +pt: Bool, +lo: F64, +hi: F64) -> Bd:
  match w:
    case +w0 <> t1:
      match t1:
        case +w1 <> t2:
          match t2:
            case +w2 <> t3:
              match t3:
                case []:
                  +dw = hull_rs2(full, pt, imul_pt(2.0f64, I.isub(w1, w0)), imul_pt(2.0f64, I.isub(w2, w1)), lo, hi)
                  bd_rat3_w(full, pt, w0, w1, w2, x, y, z, lo, hi, dw)
                case +w3 <> t4: bd_rat_gen(x, y, z, w0 <> w1 <> w2 <> w3 <> t4, full, pt, lo, hi)
            case []: bd_rat_gen(x, y, z, [w0, w1], full, pt, lo, hi)
        case []: bd_rat_gen(x, y, z, [w0], full, pt, lo, hi)
    case []: bd_rat_gen(x, y, z, [], full, pt, lo, hi)

def bd_k(poly: Bool, +x: List<&2, I.I>, +y: List<&2, I.I>, +z: List<&2, I.I>, +w: List<&2, I.I>, +full: Bool, +pt: Bool, +lo: F64, +hi: F64) -> Bd:
  match poly:
    case True{}:
      Bd{rb_box_pt(pt, x, y, z, w, full, lo, hi), [hd_f(x, full, pt, lo, hi), hd_f(y, full, pt, lo, hi), hd_f(z, full, pt, lo, hi)]}
    case False{}: bd_rat(w, x, y, z, full, pt, lo, hi)

def rb_der(r: Rb, +t: I.I) -> List<&2, I.I>:
  Rb{x, y, z, w, +b} = r
  +q = F64Buf.bern_rbd_iv(b, I.i_lo(t), I.i_hi(t))
  [I.I{F64Buf.get(q, 6), F64Buf.get(q, 7)}, I.I{F64Buf.get(q, 8), F64Buf.get(q, 9)}, I.I{F64Buf.get(q, 10), F64Buf.get(q, 11)}]

def rb_bd(r: Rb, +t: I.I) -> Bd:
  Rb{x, y, z, w, +b} = r
  +q = F64Buf.bern_rbd_iv(b, I.i_lo(t), I.i_hi(t))
  Bd{[I.I{F64Buf.get(q, 0), F64Buf.get(q, 1)}, I.I{F64Buf.get(q, 2), F64Buf.get(q, 3)}, I.I{F64Buf.get(q, 4), F64Buf.get(q, 5)}],
     [I.I{F64Buf.get(q, 6), F64Buf.get(q, 7)}, I.I{F64Buf.get(q, 8), F64Buf.get(q, 9)}, I.I{F64Buf.get(q, 10), F64Buf.get(q, 11)}]}

def cv_box(c: Cv, +t: I.I) -> List<&2, I.I>:
  Cv{rb, a, b} = c
  rb_box(rb, t)

def cv_der(c: Cv, +t: I.I) -> List<&2, I.I>:
  Cv{rb, a, b} = c
  rb_der(rb, t)

def cv_bd(c: Cv, +t: I.I) -> Bd:
  Cv{rb, a, b} = c
  rb_bd(rb, t)

def cv_par(c: Cv, +t: I.I) -> I.I:
  Cv{rb, +a, +b} = c
  X.iaffine(a, b, t)

def cv_rb(c: Cv) -> Rb:
  Cv{rb, a, b} = c
  rb

def pmul(+a: F64, +b: F64) -> I.I:
  I.imul(I.ipt(a), I.ipt(b))

def lin_c(+p: F64, +d: F64, +lo: F64, +hi: F64) -> List<&2, I.I>:
  [I.iadd(I.ipt(p), pmul(lo, d)), I.iadd(I.ipt(p), pmul(hi, d))]

def ones(n: Nat) -> List<&2, I.I>:
  match n:
    case 0n: []
    case 1n+m: I.ipt(1.0f64) <> ones(m)

def cv_line(p: V.Point, d: V.Dir, +lo: F64, +hi: F64) -> Cv:
  V.Pt{+px, +py, +pz} = p
  V.Dr{+dx, +dy, +dz} = d
  Cv{rb_mk(lin_c(px, dx, lo, hi), lin_c(py, dy, lo, hi), lin_c(pz, dz, lo, hi), ones(2n)), lo, hi}

def pts_x(ps: List<&2, V.Point>) -> List<&2, I.I>:
  match ps:
    case []: []
    case p <> t:
      V.Pt{x, y, z} = p
      I.ipt(x) <> pts_x(t)

def pts_y(ps: List<&2, V.Point>) -> List<&2, I.I>:
  match ps:
    case []: []
    case p <> t:
      V.Pt{x, y, z} = p
      I.ipt(y) <> pts_y(t)

def pts_z(ps: List<&2, V.Point>) -> List<&2, I.I>:
  match ps:
    case []: []
    case p <> t:
      V.Pt{x, y, z} = p
      I.ipt(z) <> pts_z(t)

def wmul(xs: List<&2, I.I>, ws: List<&2, I.I>) -> List<&2, I.I>:
  match xs:
    case []: []
    case x <> t:
      match ws:
        case []: []
        case w <> u: I.imul(x, w) <> wmul(t, u)

def rb_cut(r: Rb, +lo: F64, +hi: F64) -> Rb:
  Rb{x, y, z, w, b} = r
  +a = I.ipt(lo)
  +b2 = I.ipt(hi)
  rb_mk(restr(x, a, b2), restr(y, a, b2), restr(z, a, b2), restr(w, a, b2))

def rb_sel(whole: Bool, +r: Rb, +lo: F64, +hi: F64) -> Rb:
  match whole:
    case True{}: r
    case False{}: rb_cut(r, lo, hi)

def rb_restr(+r: Rb, +lo: F64, +hi: F64) -> Rb:
  rb_sel(Bool.and(F64.is_eq(lo, 0.0f64), F64.is_eq(hi, 1.0f64)), r, lo, hi)

def cv_bez(+ps: List<&2, V.Point>, +lo: F64, +hi: F64) -> Cv:
  Cv{rb_restr(rb_mk(pts_x(ps), pts_y(ps), pts_z(ps), ones(List.length(&2, V.Point, ps))), lo, hi), lo, hi}

def cv_rat(+ps: List<&2, V.Point>, +ws: List<&2, F64>, +lo: F64, +hi: F64) -> Cv:
  +wi = X.vpts(ws)
  Cv{rb_restr(rb_mk(wmul(pts_x(ps), wi), wmul(pts_y(ps), wi), wmul(pts_z(ps), wi), wi), lo, hi), lo, hi}

def pw_d() -> List<&2, F64>:
  [1.0f64, 0.0f64, 2.0f64, 0.0f64, 1.0f64]

def pw_n1() -> List<&2, F64>:
  [1.0f64, 0.0f64, F64.neg(6.0f64), 0.0f64, 1.0f64]

def pw_n2() -> List<&2, F64>:
  [0.0f64, 4.0f64, 0.0f64, F64.neg(4.0f64), 0.0f64]

def pw_comb(ds: List<&2, F64>, n1: List<&2, F64>, n2: List<&2, F64>, +c: F64, +ru: I.I, +rv: I.I) -> List<&2, I.I>:
  match ds:
    case []: []
    case d <> t:
      match n1:
        case []: []
        case a <> u:
          match n2:
            case []: []
            case b <> v: I.iadd(I.iadd(pmul(c, d), I.imul(I.ipt(a), ru)), I.imul(I.ipt(b), rv)) <> pw_comb(t, u, v, c, ru, rv)

def pw_eval(ps: List<&2, I.I>, +t: I.I) -> I.I:
  match ps:
    case []: I.ipt(0.0f64)
    case p <> u: I.iadd(p, I.imul(t, pw_eval(u, t)))

def pw_der(ps: List<&2, I.I>, +k: F64) -> List<&2, I.I>:
  match ps:
    case []: []
    case p <> u: I.imul(I.ipt(k), p) <> pw_der(u, F64.add(k, 1.0f64))

def pw_tl(ps: List<&2, I.I>) -> List<&2, I.I>:
  match ps:
    case []: []
    case p <> u: u

def tshift_go(n: Nat, +ps: List<&2, I.I>, +a: I.I, +h: I.I, +j: F64, +hp: I.I, +fact: F64) -> List<&2, I.I>:
  match n:
    case 0n: []
    case 1n+m:
      I.imul(I.idiv(pw_eval(ps, a), I.ipt(fact)), hp) <> tshift_go(m, pw_der(pw_tl(ps), 1.0f64), a, h, F64.add(j, 1.0f64), I.imul(hp, h), F64.mul(fact, F64.add(j, 1.0f64)))

def tshift(+ps: List<&2, I.I>, +a: F64, +b: F64) -> List<&2, I.I>:
  tshift_go(List.length(&2, I.I, ps), ps, I.ipt(a), I.isub(I.ipt(b), I.ipt(a)), 0.0f64, I.ipt(1.0f64), 1.0f64)

def binom_go_zz(n: Nat, done: Bool, +nn: F64, +k: F64, +i: F64, +acc: F64) -> F64:
  match n:
    case 0n: acc
    case 1n+m:
      match done:
        case True{}: acc
        case False{}:
          +ni = F64.add(i, 1.0f64)
          binom_go_zz(m, F64.is_lt(k, ni), nn, k, ni, F64.div(F64.mul(acc, F64.add(F64.sub(nn, k), i)), i))

def binom_go(n: Nat, +nn: F64, +k: F64, +i: F64, +acc: F64) -> F64:
  binom_go_zz(n, F64.is_lt(k, i), nn, k, i, acc)

def binom(+n: F64, +k: F64) -> F64:
  binom_go(64n, n, k, 1.0f64, 1.0f64)

def bz_coef_go_zz(qs: List<&2, I.I>, ok: Bool, +i: F64, +d: F64, +j: F64) -> I.I:
  match qs:
    case []: I.ipt(0.0f64)
    case q <> u:
      match ok:
        case False{}: I.ipt(0.0f64)
        case True{}:
          +nj = F64.add(j, 1.0f64)
          I.iadd(I.imul(X.ik(binom(i, j), binom(d, j)), q), bz_coef_go_zz(u, F64.is_le(nj, i), i, d, nj))

def bz_coef_go(qs: List<&2, I.I>, +i: F64, +d: F64, +j: F64) -> I.I:
  bz_coef_go_zz(qs, F64.is_le(j, i), i, d, j)

def p2b_go(n: Nat, +qs: List<&2, I.I>, +d: F64, +i: F64) -> List<&2, I.I>:
  match n:
    case 0n: []
    case 1n+m: bz_coef_go(qs, i, d, 0.0f64) <> p2b_go(m, qs, d, F64.add(i, 1.0f64))

def p2b(+qs: List<&2, I.I>) -> List<&2, I.I>:
  +n = List.length(&2, I.I, qs)
  p2b_go(n, qs, U64.to_f64(U64.from_nat(Nat.sub(n, 1n))), 0.0f64)

def circ_coord(+c: F64, +r: F64, +u: F64, +v: F64, +lo: F64, +hi: F64) -> List<&2, I.I>:
  p2b(tshift(pw_comb(pw_d(), pw_n1(), pw_n2(), c, pmul(r, u), pmul(r, v)), lo, hi))

def cv_circle(c: V.Point, u: V.Dir, v: V.Dir, +r: F64, +lo: F64, +hi: F64) -> Cv:
  V.Pt{+cx, +cy, +cz} = c
  V.Dr{+ux, +uy, +uz} = u
  V.Dr{+vx, +vy, +vz} = v
  Cv{rb_mk(circ_coord(cx, r, ux, vx, lo, hi), circ_coord(cy, r, uy, vy, lo, hi), circ_coord(cz, r, uz, vz, lo, hi),
    p2b(tshift(X.vpts(pw_d()), lo, hi))), lo, hi}

def box_go(d: Nat, fin: Bool, +b: List<&2, I.I>, +c: Cv, +lo: F64, +hi: F64) -> List<&2, I.I>:
  match d:
    case 0n: b
    case 1n+(+e):
      match fin:
        case True{}: b
        case False{}:
          +m = F64.mul(0.5f64, F64.add(lo, hi))
          +b1 = cv_box(c, I.I{lo, m})
          +b2 = cv_box(c, I.I{m, hi})
          X.vhull(box_go(e, X.vfin(b1), b1, c, lo, m), box_go(e, X.vfin(b2), b2, c, m, hi))

def cv_hbox(+c: Cv) -> List<&2, I.I>:
  +b = cv_box(c, I.I{0.0f64, 1.0f64})
  box_go(6n, X.vfin(b), b, c, 0.0f64, 1.0f64)
