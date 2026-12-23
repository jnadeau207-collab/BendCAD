import Base
import ../c00/types.bend as T
import ../c06/iv.bend as I
import ../c06/model.bend as M
import ../c06/sx.bend as S
import ./std.bend as SD

def mt_node(+m: M.Grade) -> U64:
  M.Gr{+n, g, rho, cte, e, nu} = m
  n

def mat_find_zz(ms: List<&2, M.Grade>, done: Bool, +acc: Maybe<&2, M.Grade>, +n: U64) -> Maybe<&2, M.Grade>:
  match ms:
    case []: acc
    case +h <> +t:
      match done:
        case True{}: acc
        case False{}:
          +hit = U64.is_eq(mt_node(h), n)
          mat_find_zz(t, hit, Bool.pick(Maybe<&2, M.Grade>, hit, Some{h}, acc), n)

def mat_find(ms: List<&2, M.Grade>, +n: U64) -> Maybe<&2, M.Grade>:
  mat_find_zz(ms, False{}, None{}, n)

def f64_eq_opt(+a: F64, +b: F64) -> Bool:
  Bool.or(F64.is_eq(a, b), Bool.and(Bool.not(F64.is_eq(a, a)), Bool.not(F64.is_eq(b, b))))

def grade_same(+a: M.Grade, +b: M.Grade) -> Bool:
  M.Gr{na, +ga, +ra, +ca, +ea, +ua} = a
  M.Gr{nb, +gb, +rb, +cb, +eb, +ub} = b
  Bool.and(String.eq(ga, gb), Bool.and(F64.is_eq(ra, rb), Bool.and(F64.is_eq(ca, cb), Bool.and(f64_eq_opt(ea, eb), f64_eq_opt(ua, ub)))))

def op_mat_mode(o: M.Op) -> U64:
  match o:
    case M.O_pad{base, f, rs, h}: 1u64
    case M.O_pocket{base, f, rs, d, thru}: 1u64
    case M.O_holes{base, f, hs, d, thru}: 1u64
    case M.O_sholes{base, f, hs, d, thru}: 1u64
    case M.O_groove{base, f, std, z}: 1u64
    case M.O_keyway{base, f, side, l, z, thru}: 1u64
    case M.O_xthread{base, f, sz, cls}: 1u64
    case M.O_move{base, tx, ty, tz, q}: 1u64
    case M.O_rot{base, ax, deg}: 1u64
    case M.O_mirror{base, ax, f}: 1u64
    case M.O_difference{a, b}: 1u64
    case M.O_union{a, b}: 2u64
    case M.O_intersection{a, b}: 2u64
    case M.O_chamfer{base, d}: 1u64
    case M.O_echamf{base, f, cx, cy, r, c, fl}: 1u64
    case M.O_lchamf{base, nd, n1, n2, c}: 1u64
    case M.O_fillet{base, r}: 1u64
    case M.O_fillet_e{base, n, r0, r1}: 1u64
    case M.O_lfillet{base, nd, n1, n2, r0, r1}: 1u64
    case M.O_rim{base, nd, n1, n2, r, fl}: 1u64
    case M.O_draft{base, inset}: 1u64
    case M.O_draft_f{base, ref, deg, fs}: 1u64
    case M.O_offset{base, d}: 1u64
    case M.O_shell{base, t, open}: 1u64
    case M.O_shell_f{base, t, fs}: 1u64
    case M.O_supp{base, txt}: 1u64
    case M.O_thicken{base, t}: 1u64
    case M.O_thicken_open{base, t}: 1u64
    case M.O_pat_lin{base, nx, dx, ny, dy, nz, dz}: 1u64
    case M.O_pat_circ{base, n, r}: 1u64
    case M.O_ph_lin{base, f, nx, ny, dx, dy, x0, y0, r, d, thru}: 1u64
    case M.O_ph_circ{base, f, n, rad, cx, cy, r, d, thru}: 1u64
    case M.O_bend{base, n, r, deg}: 1u64
    case M.O_hem{base, n, l}: 1u64
    case _: 0u64

type MatAcc is Data:
  MA_none{}
  MA_one{ g: M.Grade }
  MA_mix{}

def ma_add(acc: MatAcc, +g: M.Grade) -> MatAcc:
  match acc:
    case MA_none{}: MA_one{g}
    case MA_one{+g0}: Bool.pick(MatAcc, grade_same(g0, g), MA_one{g0}, MA_mix{})
    case MA_mix{}: MA_mix{}

def ma_step_acc(m: Maybe<&2, M.Grade>, +acc: MatAcc) -> MatAcc:
  match m:
    case Some{+g}: ma_add(acc, g)
    case None{}: acc

def ma_push_mode(md: U64, +o: M.Op, +t: List<&2, U64>) -> List<&2, U64>:
  match md:
    case 0u64: t
    case 1u64: M.op_base(o) <> t
    case _: M.op_base(o) <> M.op_base2(o) <> t

def ma_step_todo(m: Maybe<&2, M.Grade>, +o: M.Op, +t: List<&2, U64>) -> List<&2, U64>:
  match m:
    case Some{g}: t
    case None{}: ma_push_mode(op_mat_mode(o), o, t)

def ma_is_mix(acc: MatAcc) -> Bool:
  match acc:
    case MA_mix{}: True{}
    case _: False{}

def u_seen_zz(xs: List<&2, U64>, zz: Bool, +n: U64) -> Bool:
  match xs:
    case []: zz
    case +h <> +t:
      match zz:
        case True{}: True{}
        case False{}: u_seen_zz(t, U64.is_eq(h, n), n)

def u_seen(xs: List<&2, U64>, +n: U64) -> Bool:
  u_seen_zz(xs, False{}, n)

def ma_wl(fuel: Nat, done: Bool, todo: List<&2, U64>, +seen: List<&2, U64>, +ms: List<&2, M.Grade>, +ns: List<&2, M.Node>, +acc: MatAcc) -> MatAcc:
  match fuel:
    case 0n: acc
    case 1n+k:
      match done:
        case True{}: acc
        case False{}:
          match todo:
            case []: acc
            case +h <> +t:
              +has = u_seen(seen, h)
              +ex = mat_find(ms, h)
              +o = M.nd_op(ns, h)
              +nacc = Bool.pick(MatAcc, has, acc, ma_step_acc(ex, acc))
              +ntodo = Bool.pick(List<&2, U64>, has, t, ma_step_todo(ex, o, t))
              +nseen = Bool.pick(List<&2, U64>, has, seen, h <> seen)
              ma_wl(k, ma_is_mix(nacc), ntodo, nseen, ms, ns, nacc)

def ma_res(acc: MatAcc) -> Maybe<&2, M.Grade>:
  match acc:
    case MA_one{g}: Some{g}
    case _: None{}

def mat_of_go(m: Maybe<&2, M.Grade>, +ms: List<&2, M.Grade>, +ns: List<&2, M.Node>, +n: U64) -> Maybe<&2, M.Grade>:
  match m:
    case Some{g}: Some{g}
    case None{}: ma_res(ma_wl(Nat.add(Nat.mul(2n, List.length(&2, M.Node, ns)), 2n), False{}, [n], [], ms, ns, MA_none{}))

def mat_of(+ms: List<&2, M.Grade>, +ns: List<&2, M.Node>, +n: U64) -> Maybe<&2, M.Grade>:
  mat_of_go(mat_find(ms, n), ms, ns, n)

def mat_set_hit(hit: Bool, +pre: List<&2, M.Grade>, +m: M.Grade, +t: List<&2, M.Grade>) -> List<&2, M.Grade>:
  match hit:
    case True{}: List.append(&2, M.Grade, List.reverse(&2, M.Grade, pre), m <> t)
    case False{}: []

def mat_set_zz(ms: List<&2, M.Grade>, done: Bool, +res: List<&2, M.Grade>, +pre: List<&2, M.Grade>, +m: M.Grade) -> List<&2, M.Grade>:
  match ms:
    case []:
      match done:
        case True{}: res
        case False{}: List.reverse(&2, M.Grade, m <> pre)
    case +h <> +t:
      match done:
        case True{}: res
        case False{}:
          +hit = U64.is_eq(mt_node(h), mt_node(m))
          mat_set_zz(t, hit, mat_set_hit(hit, pre, m, t), h <> pre, m)

def mat_set(ms: List<&2, M.Grade>, +m: M.Grade) -> List<&2, M.Grade>:
  mat_set_zz(ms, False{}, [], [], m)

def mat_del(ms: List<&2, M.Grade>, +n: U64) -> List<&2, M.Grade>:
  match ms:
    case []: []
    case +h <> +t:
      +rest = mat_del(t, n)
      Bool.pick(List<&2, M.Grade>, U64.is_eq(mt_node(h), n), rest, h <> rest)

def ce_is_nd(c: M.CE, +n: U64) -> Bool:
  M.CE{+id, +k, +r} = c
  U64.is_eq(id, n)

def nd_known_zz(cs: List<&2, M.CE>, zz: Bool, +n: U64) -> Bool:
  match cs:
    case []: zz
    case +c <> +t:
      match zz:
        case True{}: True{}
        case False{}: nd_known_zz(t, ce_is_nd(c, n), n)

def nd_known(+cs: List<&2, M.CE>, +n: U64) -> Bool:
  nd_known_zz(cs, False{}, n)

def err_line(+what: String, +why: String, +fix: String) -> String:
  "error invalid-input | " ++ what ++ " | why: " ++ why ++ " | fix: " ++ fix ++ "\n"

def mat_err1(+m: M.Grade, +cs: List<&2, M.CE>) -> String:
  M.Gr{+n, +g, +rho, +cte, +e, +nu} = m
  +el = Bool.or(Bool.and(Bool.not(F64.is_eq(e, e)), Bool.not(F64.is_eq(nu, nu))),
    Bool.and(Bool.and(T.is_finite(e), F64.is_lt(0.0f64, e)), Bool.and(F64.is_le(0.0f64, nu), F64.is_lt(nu, 0.5f64))))
  +num = Bool.and(el, Bool.and(Bool.and(T.is_finite(rho), F64.is_lt(0.0f64, rho)), Bool.and(T.is_finite(cte), F64.is_le(0.0f64, cte))))
  Bool.pick(String, Bool.not(nd_known(cs, n)),
    err_line("material", "unknown-node " ++ U64.show(n), "bind materials to evaluated design nodes"),
    Bool.pick(String, num, "",
      err_line("material", "bad-material: " ++ g ++ " needs a finite density > 0 kg/m3, a finite expansion >= 0 1/K and, if given, a modulus E > 0 MPa with 0 <= nu < 0.5",
        "write (material NODE GRADE) with a held grade (" ++ SD.mat_grades() ++ ") or (material NODE GRADE DENSITY CTE [E NU])")))

def mats_err(ms: List<&2, M.Grade>, +cs: List<&2, M.CE>) -> String:
  match ms:
    case []: ""
    case +h <> +t: mat_err1(h, cs) ++ mats_err(t, cs)

def mass_iv(+v: I.I, +rho: F64) -> I.I:
  I.imul(v, I.imul(I.ipt(rho), I.ipt(1.0e-9f64)))

def mass_line(m: Maybe<&2, M.Grade>, +v: I.I) -> String:
  match m:
    case None{}: ""
    case Some{+x}:
      M.Gr{+n, +g, +rho, +cte, +e, +nu} = x
      +k = mass_iv(v, rho)
      +src = Bool.pick(String, S.mt_same(g, rho, cte, e, nu), " source=\"" ++ SD.mat_cite(g) ++ "\"", "")
      "material " ++ g ++ " density=" ++ S.f_show(rho) ++ " cte=" ++ S.f_show(cte) ++ " mass=[" ++ S.f_show(I.i_lo(k)) ++
        ", " ++ S.f_show(I.i_hi(k)) ++ "] kg status=certified" ++ src ++ "\n"
