import Base
import ../c00/types.bend as T
import ../c06/iv.bend as I
import ./ivx.bend as X
import ./lin.bend as L
import ./rb.bend as R
import ./im.bend as M
import ./bp.bend as Q
import ../base/ex.bend as E
import ./exc.bend as C
import ../base/par.bend as B

type Pb is Data:
  P_ci{ c: R.Cv, s: M.Im }
  P_h{ h: List<&2, I.I>, e: List<&2, E.Ex>, a: F64, b: F64 }
  P_cc{ a: R.Cv, b: R.Cv, i: Nat, j: Nat }
  P_c3{ a: R.Cv, b: R.Cv }
  P_ii{ s1: M.Im, s2: M.Im }
  P_fix{ p: Pb, j: Nat, c: F64 }
  P_cb{ c: R.Cv, q: Q.Bq }
  P_bi{ q: Q.Bq, s: M.Im }
  P_bb{ a: Q.Bq, b: Q.Bq }

type Res is Data:
  R_pt{ x: List<&2, I.I> }
  R_pc{ x: List<&2, I.I>, k: Nat }
  R_un{ x: List<&2, I.I> }

type Ac is Data:
  Ac{ k: List<&2, I.I>, b: List<&2, I.I> }

type Fp is Data:
  Fp{ x: List<&2, I.I>, j: Nat, c: F64 }

type Ff is Data:
  Ff{ pts: List<&2, Fp>, un: Bool }

def pb_n(p: Pb) -> Nat:
  match p:
    case P_ci{c, s}: 1n
    case P_h{h, e, a, b}: 1n
    case P_cc{a, b, i, j}: 2n
    case P_c3{a, b}: 2n
    case P_ii{s1, s2}: 3n
    case P_fix{q, j, c}: Nat.sub(pb_n(q), 1n)
    case P_cb{c, q}: 3n
    case P_bi{q, s}: 2n
    case P_bb{a, b}: 4n

def pb_m(p: Pb) -> Nat:
  match p:
    case P_ci{c, s}: 1n
    case P_h{h, e, a, b}: 1n
    case P_cc{a, b, i, j}: 2n
    case P_c3{a, b}: 3n
    case P_ii{s1, s2}: 2n
    case P_fix{q, j, c}: pb_m(q)
    case P_cb{c, q}: 3n
    case P_bi{q, s}: 1n
    case P_bb{a, b}: 3n

def horner(es: List<&2, E.Ex>, +t: F64) -> C.He:
  match es:
    case []: C.He{E.ex_zero(), 0.0f64}
    case c <> u: C.he_step(c, horner(u, t), t)

def he_iv(h: C.He) -> I.I:
  C.He{e, err} = h
  I.iwiden(I.of_ex(e), err)

def tau(+a: F64, +b: F64, +t: I.I) -> I.I:
  I.idiv(I.isub(t, I.ipt(a)), I.isub(I.ipt(b), I.ipt(a)))

def h_go(pt: Bool, h: List<&2, I.I>, e: List<&2, E.Ex>, +a: F64, +b: F64, +lo: F64, +hi: F64) -> I.I:
  match pt:
    case True{}: he_iv(horner(e, lo))
    case False{}: R.hull(R.restr(h, tau(a, b, I.ipt(lo)), tau(a, b, I.ipt(hi))))

def h_val(h: List<&2, I.I>, e: List<&2, E.Ex>, +a: F64, +b: F64, +t: I.I) -> I.I:
  +lo = I.i_lo(t)
  +hi = I.i_hi(t)
  h_go(F64.is_eq(lo, hi), h, e, a, b, lo, hi)

def rows3(+a: List<&2, I.I>, +b: List<&2, I.I>, +c: List<&2, I.I>) -> List<&2, List<&2, I.I>>:
  [[X.vn(a, 0n), X.vn(b, 0n), X.vn(c, 0n)], [X.vn(a, 1n), X.vn(b, 1n), X.vn(c, 1n)], [X.vn(a, 2n), X.vn(b, 2n), X.vn(c, 2n)]]

def rows4(+a: List<&2, I.I>, +b: List<&2, I.I>, +c: List<&2, I.I>, +d: List<&2, I.I>) -> List<&2, List<&2, I.I>>:
  [[X.vn(a, 0n), X.vn(b, 0n), X.vn(c, 0n), X.vn(d, 0n)], [X.vn(a, 1n), X.vn(b, 1n), X.vn(c, 1n), X.vn(d, 1n)],
    [X.vn(a, 2n), X.vn(b, 2n), X.vn(c, 2n), X.vn(d, 2n)]]

def neg3(xs: List<&2, I.I>) -> List<&2, I.I>:
  match xs:
    case []: []
    case x <> t: I.ineg(x) <> neg3(t)

def pb_f(p: Pb, +x: List<&2, I.I>) -> List<&2, I.I>:
  match p:
    case P_ci{c, s}: [M.im_val(s, R.cv_box(c, X.vn(x, 0n)))]
    case P_h{h, +e, +a, +b}: [h_val(h, e, a, b, X.vn(x, 0n))]
    case P_cc{a, b, +i, +j}:
      +d = X.vsub(R.cv_box(a, X.vn(x, 0n)), R.cv_box(b, X.vn(x, 1n)))
      [X.vn(d, i), X.vn(d, j)]
    case P_c3{a, b}: X.vsub(R.cv_box(a, X.vn(x, 0n)), R.cv_box(b, X.vn(x, 1n)))
    case P_ii{s1, s2}: [M.im_val(s1, x), M.im_val(s2, x)]
    case P_fix{q, +j, +c}: pb_f(q, X.vins(j, x, I.ipt(c)))
    case P_cb{c, q}: X.vsub(R.cv_box(c, X.vn(x, 0n)), Q.bq_box(q, X.vn(x, 1n), X.vn(x, 2n)))
    case P_bi{q, s}: [M.im_val(s, Q.bq_box(q, X.vn(x, 0n), X.vn(x, 1n)))]
    case P_bb{a, b}: X.vsub(Q.bq_box(a, X.vn(x, 0n), X.vn(x, 1n)), Q.bq_box(b, X.vn(x, 2n), X.vn(x, 3n)))

def pair_rows(xs: List<&2, I.I>, ys: List<&2, I.I>) -> List<&2, List<&2, I.I>>:
  match xs:
    case []: []
    case x <> t:
      match ys:
        case []: []
        case y <> u: [x, I.ineg(y)] <> pair_rows(t, u)

def L_row(rs: List<&2, List<&2, I.I>>, +i: Nat) -> List<&2, I.I>:
  match rs:
    case []: []
    case r <> t:
      match i:
        case 0n: r
        case 1n+j: L_row(t, j)

def ci_j(s: M.Im, bd: R.Bd) -> List<&2, List<&2, I.I>>:
  match bd:
    case R.Bd{b, d}: [[X.vdot(M.im_grad(s, b), d)]]

def pb_j(p: Pb, +x: List<&2, I.I>) -> List<&2, List<&2, I.I>>:
  match p:
    case P_ci{c, s}: ci_j(s, R.cv_bd(c, X.vn(x, 0n)))
    case P_h{+h, e, +a, +b}: [[I.idiv(R.hull(R.restr(R.hodo(h), tau(a, b, I.ipt(I.i_lo(X.vn(x, 0n)))), tau(a, b, I.ipt(I.i_hi(X.vn(x, 0n)))))), I.isub(I.ipt(b), I.ipt(a)))]]
    case P_cc{a, b, +i, +j}:
      +rows = pair_rows(R.cv_der(a, X.vn(x, 0n)), R.cv_der(b, X.vn(x, 1n)))
      [L_row(rows, i), L_row(rows, j)]
    case P_c3{a, b}: pair_rows(R.cv_der(a, X.vn(x, 0n)), R.cv_der(b, X.vn(x, 1n)))
    case P_ii{s1, s2}: [M.im_grad(s1, x), M.im_grad(s2, x)]
    case P_fix{q, +j, +c}: X.mdrop_col(pb_j(q, X.vins(j, x, I.ipt(c))), j)
    case P_cb{c, +q}:
      +u = X.vn(x, 1n)
      +v = X.vn(x, 2n)
      rows3(R.cv_der(c, X.vn(x, 0n)), neg3(Q.bq_du(q, u, v)), neg3(Q.bq_dv(q, u, v)))
    case P_bi{+q, s}:
      +u = X.vn(x, 0n)
      +v = X.vn(x, 1n)
      +g = M.im_grad(s, Q.bq_box(q, u, v))
      [[X.vdot(g, Q.bq_du(q, u, v)), X.vdot(g, Q.bq_dv(q, u, v))]]
    case P_bb{+a, +b}:
      +u1 = X.vn(x, 0n)
      +v1 = X.vn(x, 1n)
      +u2 = X.vn(x, 2n)
      +v2 = X.vn(x, 3n)
      rows4(Q.bq_du(a, u1, v1), Q.bq_dv(a, u1, v1), neg3(Q.bq_du(b, u2, v2)), neg3(Q.bq_dv(b, u2, v2)))

def mvform_y(+fy: List<&2, I.I>, +x: List<&2, I.I>, +y: List<&2, I.I>, +jx: List<&2, List<&2, I.I>>) -> List<&2, I.I>:
  X.vadd(fy, X.mv(jx, X.vsub(x, y)))

def kraw_y(+fy: List<&2, I.I>, +x: List<&2, I.I>, +y: List<&2, I.I>, +jx: List<&2, List<&2, I.I>>, +n: Nat) -> List<&2, I.I>:
  +ym = L.inv(X.mmid(jx))
  +mk = X.id_minus(X.fmm(ym, X.cols(n, jx, 0n)), 0n)
  Bool.pick(List<&2, I.I>, Nat.is_eq(List.length(&2, List<&2, F64>, ym), 0n), x,
    X.vadd(X.vsub(y, X.fmv(ym, fy)), X.mv(mk, X.vsub(x, y))))

def kraw(+p: Pb, +x: List<&2, I.I>, +jx: List<&2, List<&2, I.I>>, +n: Nat) -> List<&2, I.I>:
  +y = X.vpts(X.vmid(x))
  kraw_y(pb_f(p, y), x, y, jx, n)

def pkraw(+p: Pb, +x: List<&2, I.I>, +jx: List<&2, List<&2, I.I>>, +k: Nat, +m: Nat) -> List<&2, I.I>:
  +z = X.vdrop(x, k)
  +yz = X.vpts(X.vmid(z))
  +yf = X.vins(k, yz, X.vn(x, k))
  +jz = X.mdrop_col(jx, k)
  +ym = L.inv(X.mmid(jz))
  +mk = X.id_minus(X.fmm(ym, X.cols(m, jz, 0n)), 0n)
  Bool.pick(List<&2, I.I>, Nat.is_eq(List.length(&2, List<&2, F64>, ym), 0n), z,
    X.vadd(X.vsub(yz, X.fmv(ym, pb_f(p, yf))), X.mv(mk, X.vsub(z, yz))))

def code_sq(+fy: List<&2, I.I>, +x: List<&2, I.I>, +y: List<&2, I.I>, +jx: List<&2, List<&2, I.I>>, +n: Nat) -> U64:
  +kx = kraw_y(fy, x, y, jx, n)
  Bool.pick(U64, X.vdisj(kx, x), 0u64, Bool.pick(U64, X.vin(kx, x), 1u64, 9u64))

def rowmag(r: List<&2, I.I>) -> F64:
  match r:
    case []: 0.0f64
    case +x <> t: F64.max(X.imag(x), rowmag(t))

def noisy_zz(fs: List<&2, I.I>, zz: Bool, +tol: F64) -> Bool:
  match fs:
    case []: zz
    case +f <> t:
      match zz:
        case False{}: False{}
        case True{}: noisy_zz(t, F64.is_le(X.imag(f), tol), tol)

def noisy(fs: List<&2, I.I>, +tol: F64) -> Bool:
  noisy_zz(fs, True{}, tol)

def pb_cls(+n: Nat, +m: Nat) -> U64:
  Bool.pick(U64, Nat.is_eq(m, n), 0u64, Bool.pick(U64, Nat.is_eq(Nat.add(m, 1n), n), 1u64, 2u64))

def fdot_go(xs: List<&2, F64>, ys: List<&2, F64>) -> F64:
  match xs:
    case []: 0.0f64
    case +a <> t:
      match ys:
        case []: 0.0f64
        case +b <> u: F64.add(F64.mul(a, b), fdot_go(t, u))

def vsc_i(+s: I.I, xs: List<&2, I.I>) -> List<&2, I.I>:
  match xs:
    case []: []
    case +x <> t: I.imul(s, x) <> vsc_i(s, t)

def mv2_chk(ok: Bool, +al: F64, +fa: I.I, +fb: I.I, +ga: List<&2, I.I>, +gb: List<&2, I.I>, +dx: List<&2, I.I>) -> Bool:
  match ok:
    case False{}: False{}
    case True{}:
      +a = I.ipt(al)
      +h = I.iadd(I.isub(fb, I.imul(a, fa)), X.vdot(X.vsub(gb, vsc_i(a, ga)), dx))
      Bool.or(X.ipos(h), X.ineg_c(h))

def mv2_pair(+f1: I.I, +f2: I.I, +g1: List<&2, I.I>, +g2: List<&2, I.I>, +dx: List<&2, I.I>) -> Bool:
  +m1 = X.vmid(g1)
  +m2 = X.vmid(g2)
  +n1 = fdot_go(m1, m1)
  +n2 = fdot_go(m2, m2)
  +d12 = fdot_go(m1, m2)
  +use1 = F64.is_le(n2, n1)
  +den = Bool.pick(F64, use1, n1, n2)
  +al = F64.div(d12, den)
  +ok = Bool.and(F64.is_lt(0.0f64, den), T.is_finite(al))
  mv2_chk(ok, al, Bool.pick(I.I, use1, f1, f2), Bool.pick(I.I, use1, f2, f1),
    Bool.pick(List<&2, I.I>, use1, g1, g2), Bool.pick(List<&2, I.I>, use1, g2, g1), dx)

def mv2_j(jx: List<&2, List<&2, I.I>>, +f1: I.I, +f2: I.I, +dx: List<&2, I.I>) -> Bool:
  match jx:
    case []: False{}
    case +g1 <> jt:
      match jt:
        case []: False{}
        case +g2 <> jt2:
          match jt2:
            case []: mv2_pair(f1, f2, g1, g2, dx)
            case _: False{}

def mv2_ex(fy: List<&2, I.I>, +jx: List<&2, List<&2, I.I>>, +x: List<&2, I.I>, +y: List<&2, I.I>) -> Bool:
  match fy:
    case []: False{}
    case +f1 <> ft:
      match ft:
        case []: False{}
        case +f2 <> ft2:
          match ft2:
            case []: mv2_j(jx, f1, f2, X.vsub(x, y))
            case _: False{}

def code_qa2(ex: Bool, +p: Pb, +x: List<&2, I.I>, +jx: List<&2, List<&2, I.I>>, +y: List<&2, I.I>, +fy: List<&2, I.I>) -> U64:
  match ex:
    case True{}: 0u64
    case False{}: code_sq(fy, x, y, jx, pb_n(p))

def code_qa(ex: Bool, +p: Pb, +x: List<&2, I.I>, +jx: List<&2, List<&2, I.I>>, +y: List<&2, I.I>, +fy: List<&2, I.I>) -> U64:
  match ex:
    case True{}: 0u64
    case False{}: code_qa2(mv2_ex(fy, jx, x, y), p, x, jx, y, fy)

def code_qj(ex: Bool, +p: Pb, +x: List<&2, I.I>) -> U64:
  match ex:
    case True{}: 0u64
    case False{}:
      +jx = pb_j(p, x)
      +y = X.vpts(X.vmid(x))
      +fy = pb_f(p, y)
      code_qa(X.vany0_not(mvform_y(fy, x, y, jx)), p, x, jx, y, fy)

def code_q(+p: Pb, +x: List<&2, I.I>) -> U64:
  code_qj(X.vany0_not(pb_f(p, x)), p, x)

def code_qw(+p: Pb, +x: List<&2, I.I>, +w: U64) -> U64:
  +c = code_q(p, x)
  Bool.pick(U64, Bool.and(U64.is_eq(c, 9u64), U64.is_lt(w, 2u64)), 8u64, c)

def widest_go(xs: List<&2, I.I>, +i: Nat, +best: Nat, +bw: F64) -> Nat:
  match xs:
    case []: best
    case x <> t:
      +w = X.iwid(x)
      +take = F64.is_lt(bw, w)
      widest_go(t, Nat.add(i, 1n), Bool.pick(Nat, take, i, best), Bool.pick(F64, take, w, bw))

def widest(+xs: List<&2, I.I>) -> Nat:
  widest_go(xs, 0n, 0n, F64.neg(1.0f64))

def cut(+a: I.I, +i: Nat) -> F64:
  F64.add(I.i_lo(a), F64.mul(X.iwid(a), F64.add(0.515625f64, F64.mul(0.0078125f64, U64.to_f64(U64.from_nat(i))))))

def half_lo(+x: List<&2, I.I>, +i: Nat) -> List<&2, I.I>:
  +a = X.vn(x, i)
  X.vset(x, i, I.I{I.i_lo(a), cut(a, i)})

def half_hi(+x: List<&2, I.I>, +i: Nat) -> List<&2, I.I>:
  +a = X.vn(x, i)
  X.vset(x, i, I.I{cut(a, i), I.i_hi(a)})

def f_same(+a: F64, +b: F64) -> Bool:
  Bool.and(F64.is_eq(a, b), F64.is_eq(F64.div(1.0f64, a), F64.div(1.0f64, b)))

def v_same_zz(xs: List<&2, I.I>, zz: Bool, ys: List<&2, I.I>) -> Bool:
  match xs:
    case []: zz
    case +x <> t:
      match zz:
        case False{}: False{}
        case True{}:
          match ys:
            case []: False{}
            case +y <> u: v_same_zz(t, Bool.and(f_same(I.i_lo(x), I.i_lo(y)), f_same(I.i_hi(x), I.i_hi(y))), u)

def v_same(xs: List<&2, I.I>, ys: List<&2, I.I>) -> Bool:
  v_same_zz(xs, True{}, ys)

def refine_s(n: Nat, stop: Bool, +p: Pb, +x: List<&2, I.I>) -> List<&2, I.I>:
  match n:
    case 0n: x
    case 1n+m:
      match stop:
        case True{}: x
        case False{}:
          +y = X.vmeet(kraw(p, x, pb_j(p, x), pb_n(p)), x)
          refine_s(m, v_same(x, y), p, y)

def refine(n: Nat, +p: Pb, +x: List<&2, I.I>) -> List<&2, I.I>:
  refine_s(n, False{}, p, x)

def pt_box(+p: Pb, +x: List<&2, I.I>) -> List<&2, I.I>:
  refine(12n, p, x)

def bbq(d: Nat, +w: U64, +c: U64, +p: Pb, +x: List<&2, I.I>) -> List<&2, Res>:
  match d:
    case 0n: Bool.pick(List<&2, Res>, U64.is_eq(c, 0u64), [], [R_un{x}])
    case 1n+(+e):
      match c:
        case 0u64: []
        case 1u64: [R_pt{pt_box(p, x)}]
        case 9u64:
          +i = widest(x)
          +lo = half_lo(x, i)
          +hi = half_hi(x, i)
          +h = U64.shr(U64.add(w, 1u64))
          List.append(&2, Res, bbq(e, h, code_qw(p, lo, h), p, lo), bbq(e, h, code_qw(p, hi, h), p, hi))
        case _: [R_un{x}]

def mk_fix(+p: Pb, +j: Nat, +c: F64) -> Pb:
  P_fix{p, j, c}

def is_dup_hit(hit: Bool, +k: List<&2, I.I>, +ab: List<&2, I.I>) -> Bool:
  match hit:
    case True{}: True{}
    case False{}: X.vsub_of(k, ab)

def is_dup_zz(accs: List<&2, Ac>, zz: Bool, +k: List<&2, I.I>, +b: List<&2, I.I>) -> Bool:
  match accs:
    case []: zz
    case Ac{ak, ab} <> t:
      match zz:
        case True{}: True{}
        case False{}: is_dup_zz(t, is_dup_hit(X.vsub_of(ak, b), k, ab), k, b)

def is_dup(accs: List<&2, Ac>, +k: List<&2, I.I>, +b: List<&2, I.I>) -> Bool:
  is_dup_zz(accs, False{}, k, b)

def accs_of(rs: List<&2, Res>) -> List<&2, Ac>:
  match rs:
    case []: []
    case r <> +t:
      match r:
        case R_pt{+x}: Ac{x, x} <> accs_of(t)
        case _: accs_of(t)

def resc_e(rs: List<&2, Res>, +p: Pb, +accs: List<&2, Ac>, +dom: List<&2, I.I>, +strict: Bool) -> List<&2, Res>:
  match rs:
    case []: []
    case +r <> +t:
      match r:
        case R_un{+u}:
          +b = X.vinfl(u, 1.0f64)
          +ok = X.vin(kraw(p, b, pb_j(p, b), pb_n(p)), b)
          +k = refine(12n, p, b)
          +drop = Bool.and(ok, Bool.or(X.vdisj(k, dom), is_dup(accs, k, b)))
          +acc = Bool.and(ok, Bool.or(Bool.not(strict), X.vsub_of(k, dom)))
          +keep = Bool.and(acc, Bool.not(drop))
          +rest = resc_e(t, p, Bool.pick(List<&2, Ac>, keep, Ac{k, b} <> accs, accs), dom, strict)
          Bool.pick(List<&2, Res>, drop, rest, Bool.pick(List<&2, Res>, acc, R_pt{k} <> rest, R_un{u} <> rest))
        case _: r <> resc_e(t, p, accs, dom, strict)

def res_un(r: Res) -> Nat:
  match r:
    case R_un{u}: 1n
    case _: 0n

def un_count(rs: List<&2, Res>, +n: Nat) -> Nat:
  match rs:
    case []: n
    case +r <> +t: un_count(t, Nat.add(res_un(r), n))

def most(+p: Pb) -> Nat:
  Bool.pick(Nat, Nat.is_eq(pb_n(p), 1n), 128n, 4096n)

def resc_if(few: Bool, +rs: List<&2, Res>, +p: Pb, +dom: List<&2, I.I>, +strict: Bool) -> List<&2, Res>:
  match few:
    case False{}: rs
    case True{}: resc_e(rs, p, accs_of(rs), dom, strict)

def resc(+rs: List<&2, Res>, +p: Pb, +dom: List<&2, I.I>, +strict: Bool) -> List<&2, Res>:
  resc_if(Nat.is_lt(un_count(rs, 0n), most(p)), rs, p, dom, strict)

def face_res(+p: Pb, +x: List<&2, I.I>, +j: Nat, +c: F64) -> List<&2, Res>:
  +q = mk_fix(p, j, c)
  +z = X.vdrop(x, j)
  +rs = bbq(40n, 1024u64, code_qw(q, z, 1024u64), q, z)
  resc(rs, q, z, True{})

def ff_add(acc: Ff, +f: Fp) -> Ff:
  Ff{ps, un} = acc
  Ff{f <> ps, un}

def ff_mark(acc: Ff) -> Ff:
  Ff{ps, un} = acc
  Ff{ps, True{}}

def fp_step(r: Res, +j: Nat, +c: F64, +acc: Ff) -> Ff:
  match r:
    case R_pt{z}: ff_add(acc, Fp{X.vins(j, z, I.ipt(c)), j, c})
    case R_un{z}: ff_mark(acc)
    case _: acc

def to_fp(rs: List<&2, Res>, +j: Nat, +c: F64, +acc: Ff) -> Ff:
  match rs:
    case []: acc
    case r <> t: to_fp(t, j, c, fp_step(r, j, c, acc))

def faces_go(n: Nat, +p: Pb, +x: List<&2, I.I>, +j: Nat, +acc: Ff) -> Ff:
  match n:
    case 0n: acc
    case 1n+r:
      +xj = X.vn(x, j)
      +lo = I.i_lo(xj)
      +hi = I.i_hi(xj)
      faces_go(r, p, x, Nat.add(j, 1n), to_fp(face_res(p, x, j, hi), j, hi, to_fp(face_res(p, x, j, lo), j, lo, acc)))

def fp_x(f: Fp) -> List<&2, I.I>:
  Fp{x, j, c} = f
  x

def fp_seen_zz(fs: List<&2, Fp>, zz: Bool, +x: List<&2, I.I>) -> Bool:
  match fs:
    case []: zz
    case f <> t:
      match zz:
        case True{}: True{}
        case False{}: fp_seen_zz(t, Bool.not(X.vdisj(fp_x(f), x)), x)

def fp_seen(fs: List<&2, Fp>, +x: List<&2, I.I>) -> Bool:
  fp_seen_zz(fs, False{}, x)

def fp_dedupe(fs: List<&2, Fp>, +seen: List<&2, Fp>) -> List<&2, Fp>:
  match fs:
    case []: []
    case +f <> +t:
      +d = fp_seen(seen, fp_x(f))
      +rest = fp_dedupe(t, Bool.pick(List<&2, Fp>, d, seen, f <> seen))
      Bool.pick(List<&2, Fp>, d, rest, f <> rest)

def ff_dd(f: Ff) -> Ff:
  Ff{ps, un} = f
  Ff{fp_dedupe(ps, []), un}

def face_all(+p: Pb, +x: List<&2, I.I>) -> Ff:
  ff_dd(faces_go(pb_n(p), p, x, 0n, Ff{[], False{}}))

def ff_un(f: Ff) -> Bool:
  Ff{ps, un} = f
  un

def ff_n(f: Ff) -> Nat:
  Ff{ps, un} = f
  List.length(&2, Fp, ps)

def ff_pts(f: Ff) -> List<&2, Fp>:
  Ff{ps, un} = f
  ps

def mnorm_row(r: List<&2, I.I>) -> F64:
  match r:
    case []: 0.0f64
    case +x <> t: I.up(F64.add(X.imag(x), mnorm_row(t)))

def mnorm(ms: List<&2, List<&2, I.I>>) -> F64:
  match ms:
    case []: 0.0f64
    case r <> t: F64.max(mnorm_row(r), mnorm(t))

def reg_k(+jx: List<&2, List<&2, I.I>>, +k: Nat, +m: Nat) -> Bool:
  +jz = X.mdrop_col(jx, k)
  +ym = L.inv(X.mmid(jz))
  Bool.and(Bool.not(Nat.is_eq(List.length(&2, List<&2, F64>, ym), 0n)), F64.is_lt(mnorm(X.id_minus(X.fmm(ym, X.cols(m, jz, 0n)), 0n)), 1.0f64))

def reg_pick(hit: Bool, +k: Nat, +acc: U64) -> U64:
  match hit:
    case True{}: U64.from_nat(k)
    case False{}: acc

def reg_find_zz(n: Nat, done: Bool, +acc: U64, +jx: List<&2, List<&2, I.I>>, +k: Nat, +m: Nat) -> U64:
  match n:
    case 0n: acc
    case 1n+r:
      match done:
        case True{}: acc
        case False{}:
          +hit = reg_k(jx, k, m)
          reg_find_zz(r, hit, reg_pick(hit, k, acc), jx, Nat.add(k, 1n), m)

def reg_find(n: Nat, +jx: List<&2, List<&2, I.I>>, +k: Nat, +m: Nat) -> U64:
  reg_find_zz(n, False{}, 99u64, jx, k, m)

def code_cv2(irr: Bool, +k: U64, +p: Pb, +x: List<&2, I.I>) -> U64:
  match irr:
    case True{}: 9u64
    case False{}:
      +fr = face_all(p, x)
      +np = ff_n(fr)
      Bool.pick(U64, ff_un(fr), 9u64, Bool.pick(U64, Nat.is_eq(np, 0n), 0u64, Bool.pick(U64, Nat.is_eq(np, 2n), U64.add(2u64, k), 9u64)))

def code_cv(+p: Pb, +x: List<&2, I.I>, +jx: List<&2, List<&2, I.I>>) -> U64:
  +k = reg_find(pb_n(p), jx, 0n, pb_m(p))
  code_cv2(U64.is_eq(k, 99u64), k, p, x)

def code_c(k: U64, +p: Pb, +x: List<&2, I.I>, +jx: List<&2, List<&2, I.I>>, +y: List<&2, I.I>, +fy: List<&2, I.I>) -> U64:
  match k:
    case 0u64: code_sq(fy, x, y, jx, pb_n(p))
    case 1u64: code_cv(p, x, jx)
    case _: 9u64

def code_b(nz: Bool, +p: Pb, +x: List<&2, I.I>, +jx: List<&2, List<&2, I.I>>, +y: List<&2, I.I>, +fy: List<&2, I.I>) -> U64:
  match nz:
    case True{}: 8u64
    case False{}: code_c(pb_cls(pb_n(p), pb_m(p)), p, x, jx, y, fy)

def code_a2(ex: Bool, +p: Pb, +x: List<&2, I.I>, +jx: List<&2, List<&2, I.I>>, +fx: List<&2, I.I>, +tol: F64, +small: Bool,
    +y: List<&2, I.I>, +fy: List<&2, I.I>) -> U64:
  match ex:
    case True{}: 0u64
    case False{}: code_b(Bool.and(small, noisy(fx, tol)), p, x, jx, y, fy)

def code_a(ex: Bool, +p: Pb, +x: List<&2, I.I>, +jx: List<&2, List<&2, I.I>>, +fx: List<&2, I.I>, +tol: F64, +small: Bool,
    +y: List<&2, I.I>, +fy: List<&2, I.I>) -> U64:
  match ex:
    case True{}: 0u64
    case False{}: code_a2(mv2_ex(fy, jx, x, y), p, x, jx, fx, tol, small, y, fy)

def code_j(ex: Bool, +p: Pb, +x: List<&2, I.I>, +fx: List<&2, I.I>, +tol: F64, +small: Bool) -> U64:
  match ex:
    case True{}: 0u64
    case False{}:
      +jx = pb_j(p, x)
      +y = X.vpts(X.vmid(x))
      +fy = pb_f(p, y)
      code_a(X.vany0_not(mvform_y(fy, x, y, jx)), p, x, jx, fx, tol, small, y, fy)

def code_of(+p: Pb, +x: List<&2, I.I>, +tol: F64, +small: Bool) -> U64:
  +fx = pb_f(p, x)
  code_j(X.vany0_not(fx), p, x, fx, tol, small)

def code_w(+p: Pb, +x: List<&2, I.I>, +w: U64, +tol: F64) -> U64:
  +c = code_of(p, x, tol, U64.is_lt(w, 16u64))
  Bool.pick(U64, Bool.and(U64.is_eq(c, 9u64), U64.is_lt(w, 2u64)), 8u64, c)

type Go is Data:
  Go_r{ r: Res }
  Go_n{ d: Nat, w: U64, x: List<&2, I.I> }

type Gc is Data:
  Gc{ p: Pb, tol: F64 }

def leaf(c: U64, +p: Pb, +x: List<&2, I.I>) -> List<&2, Go>:
  match c:
    case 0u64: []
    case 1u64: [Go_r{R_pt{pt_box(p, x)}}]
    case 8u64: [Go_r{R_un{x}}]
    case 9u64: [Go_r{R_un{x}}]
    case +k: [Go_r{R_pc{x, U64.to_nat(U64.sub(k, 2u64))}}]

def bb(d: Nat, q: Nat, +w: U64, +c: U64, +g: Gc, +x: List<&2, I.I>) -> List<&2, Go>:
  match d:
    case 0n: Bool.pick(List<&2, Go>, U64.is_eq(c, 0u64), [], [Go_r{R_un{x}}])
    case 1n+(+e):
      match q:
        case 0n:
          Gc{+p, tol} = g
          Bool.pick(List<&2, Go>, U64.is_eq(c, 9u64), [Go_n{Nat.add(e, 1n), w, x}], leaf(c, p, x))
        case 1n+(+r):
          match c:
            case 9u64:
              Gc{+p, +tol} = g
              +i = widest(x)
              +lo = half_lo(x, i)
              +hi = half_hi(x, i)
              +h = U64.shr(U64.add(w, 1u64))
              a b = bb(e, r, h, code_w(p, lo, h, tol), g, lo) bb(e, r, h, code_w(p, hi, h, tol), g, hi)
              List.append(&2, Go, a, b)
            case +k:
              Gc{+p, tol} = g
              leaf(k, p, x)

def go_at(t: Go, +g: Gc) -> List<&2, Go>:
  match t:
    case Go_r{+r}: [Go_r{r}]
    case Go_n{+d, +w, +x}: bb(d, 6n, w, 9u64, g, x)

def go_on(g: Gc, t: Go) -> List<&2, Go>:
  go_at(t, g)

def go_left(gs: List<&2, Go>, +n: Nat) -> Nat:
  match gs:
    case []: n
    case h <> t:
      match h:
        case Go_r{r}: go_left(t, n)
        case Go_n{d, w, x}: go_left(t, Nat.add(n, 1n))

def go_res(gs: List<&2, Go>) -> List<&2, Res>:
  match gs:
    case []: []
    case h <> t:
      match h:
        case Go_r{r}: r <> go_res(t)
        case Go_n{d, w, x}: R_un{x} <> go_res(t)

def go_cat(gs: List<&2, List<&2, Go>>) -> List<&2, Go>:
  match gs:
    case []: []
    case h <> t: List.append(&2, Go, h, go_cat(t))

def rounds(n: Nat, more: Bool, +most: Nat, +g: Gc, +gs: List<&2, Go>) -> List<&2, Res>:
  match n:
    case 0n: go_res(gs)
    case 1n+(+m):
      match more:
        case False{}: go_res(gs)
        case True{}:
          +hs = go_cat(B.pmap_g(~Go, ~Gc, ~List<&2, Go>, ~go_on, 8, g, gs))
          +k = go_left(hs, 0n)
          rounds(m, Bool.and(Nat.is_lt(0n, k), Nat.is_le(k, most)), most, g, hs)

def search(+d: Nat, +w: U64, +c: U64, +tol: F64, +p: Pb, +x: List<&2, I.I>) -> List<&2, Res>:
  +g = {Gc{p, tol} : Gc}
  +gs = bb(d, 10n, w, c, g, x)
  +k = go_left(gs, 0n)
  rounds(40n, Bool.and(Nat.is_lt(0n, k), Nat.is_le(k, most(p))), most(p), g, gs)

def budget(+n: Nat) -> U64:
  Bool.pick(U64, Nat.is_eq(n, 1n), 4194304u64, Bool.pick(U64, Nat.is_eq(n, 2n), 67108864u64, Bool.pick(U64, Nat.is_eq(n, 3n), 1073741824u64, 17179869184u64)))

def tol_of(+fx: List<&2, I.I>) -> F64:
  +m = rowmag(fx)
  Bool.pick(F64, T.is_finite(m), F64.mul(9.094947017729282e-13f64, m), 0.0f64)

def code_top(+p: Pb, +x: List<&2, I.I>, +w: U64, +tol: F64, +fx: List<&2, I.I>) -> U64:
  +c = code_j(X.vany0_not(fx), p, x, fx, tol, U64.is_lt(w, 16u64))
  Bool.pick(U64, Bool.and(U64.is_eq(c, 9u64), U64.is_lt(w, 2u64)), 8u64, c)

def solve_f(+d: Nat, +w: U64, +p: Pb, +x: List<&2, I.I>, +fx: List<&2, I.I>, +tol: F64) -> List<&2, Res>:
  search(d, w, code_top(p, x, w, tol, fx), tol, p, x)

def solve_w(+d: Nat, +w: U64, +p: Pb, +x: List<&2, I.I>, +fx: List<&2, I.I>) -> List<&2, Res>:
  solve_f(d, w, p, x, fx, tol_of(fx))

def solve(+d: Nat, +p: Pb, +x: List<&2, I.I>) -> List<&2, Res>:
  solve_w(d, budget(pb_n(p)), p, x, pb_f(p, x))

def solve_e(+d: Nat, +p: Pb, +x: List<&2, I.I>) -> List<&2, Res>:
  +rs = solve(d, p, x)
  resc(rs, p, x, False{})

def solve_ew(+d: Nat, +w: U64, +p: Pb, +x: List<&2, I.I>) -> List<&2, Res>:
  +rs = solve_w(d, w, p, x, pb_f(p, x))
  resc(rs, p, x, False{})

def un_n(rs: List<&2, Res>) -> Nat:
  match rs:
    case []: 0n
    case r <> +t:
      match r:
        case R_un{x}: Nat.add(1n, un_n(t))
        case _: un_n(t)

def deep_all(rs: List<&2, Res>, +w: U64, +p: Pb) -> List<&2, Res>:
  match rs:
    case []: []
    case +r <> +t:
      match r:
        case R_un{+x}: List.append(&2, Res, solve_ew(24n, w, p, x), deep_all(t, w, p))
        case _: r <> deep_all(t, w, p)

def deep_if(few: Bool, +rs: List<&2, Res>, +w: U64, +p: Pb) -> List<&2, Res>:
  match few:
    case True{}: deep_all(rs, w, p)
    case False{}: rs

def solve_ed(+d: Nat, +w: U64, +p: Pb, +x: List<&2, I.I>) -> List<&2, Res>:
  +rs = solve_ew(d, w, p, x)
  +n = un_n(rs)
  deep_if(Bool.and(Nat.is_lt(0n, n), Nat.is_le(n, 8n)), rs, 4096u64, p)
