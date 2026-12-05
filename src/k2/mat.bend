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
