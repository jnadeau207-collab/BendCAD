import Base
import ../c00/types.bend as T
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../base/num.bend as N
import ../k1/sf.bend as KS
import ./blob.bend as BL
import ./stepr.bend as SR
import ./curve.bend as CV

type Un is Data:
  Un{ ok: Bool, len: F64, ang: F64 }

type Bl is Data:
  Bl{ fa: U64, nb: U64, es: List<&2, SR.SE> }

def num_in(fuel: Nat, xs: List<&2, SR.SA>, +acc: List<&2, F64>) -> List<&2, F64>:
  match fuel:
    case 0n: acc
    case 1n+(+m):
      match xs:
        case []: acc
        case +h <> +t:
          match h:
            case SR.SA_ls{+ys}: num_in(m, t, num_in(m, ys, acc))
            case SR.SA_num{+s}: num_in(m, t, List.append(&2, F64, acc, [SR.sr_n_v(SR.sr_num_of(SR.SA_num{s}))]))
            case _: num_in(m, t, acc)

def refs_in(fuel: Nat, xs: List<&2, SR.SA>, +acc: List<&2, U64>) -> List<&2, U64>:
  match fuel:
    case 0n: acc
    case 1n+(+m):
      match xs:
        case []: acc
        case +h <> +t:
          match h:
            case SR.SA_ls{+ys}: refs_in(m, t, refs_in(m, ys, acc))
            case SR.SA_ref{+i}: refs_in(m, t, List.append(&2, U64, acc, [i]))
            case _: refs_in(m, t, acc)

def part(ps: List<&2, SR.SPt>, +nm: String) -> List<&2, SR.SA>:
  match ps:
    case []: []
    case +h <> +t: Bool.pick(List<&2, SR.SA>, String.eq(SR.sr_spt_nm(h), nm), SR.sr_spt_xs(h), part(t, nm))

def parts(+e: SR.SE) -> List<&2, SR.SPt>:
  SR.SE{id, +ps} = e
  ps

def eid(+e: SR.SE) -> U64:
  SR.SE{+id, ps} = e
  id

def at(+st: SR.ST, +id: U64) -> List<&2, SR.SPt>:
  +f = SR.sr_find(st, id)
  Bool.pick(List<&2, SR.SPt>, SR.sr_f_ok(f), parts(SR.sr_ent_at(st, SR.sr_f_pos(f))), [])

def fst_f(xs: List<&2, F64>) -> F64:
  match xs:
    case []: 0.0f64
    case +h <> t: h

def fst_u(xs: List<&2, U64>) -> U64:
  match xs:
    case []: 0u64
    case +h <> t: h

def prefix(+e: List<&2, String>) -> F64:
  Bool.pick(F64, SR.sr_has_en(e, "MILLI"), 1.0f64, Bool.pick(F64, SR.sr_has_en(e, "CENTI"), 10.0f64,
    Bool.pick(F64, SR.sr_has_en(e, "DECI"), 100.0f64, Bool.pick(F64, SR.sr_has_en(e, "MICRO"), 0.001f64,
      Bool.pick(F64, SR.sr_has_en(e, "KILO"), 1000000.0f64, Bool.pick(F64, SR.sr_has_en(e, "NANO"), 0.000001f64, 1000.0f64))))))

def si_f(+ps: List<&2, SR.SPt>) -> F64:
  +e = SR.sr_si_en(SR.sr_si_xs(ps))
  Bool.pick(F64, SR.sr_has_en(e, "METRE"), prefix(e), Bool.pick(F64, SR.sr_has_en(e, "RADIAN"), 1.0f64, 0.0f64))

def meas_all(ps: List<&2, SR.SPt>) -> List<&2, SR.SA>:
  match ps:
    case []: []
    case +h <> +t: List.append(&2, SR.SA, SR.sr_spt_xs(h), meas_all(t))

def unit_f(fuel: Nat, +st: SR.ST, +id: U64) -> F64:
  match fuel:
    case 0n: 0.0f64
    case 1n+(+m):
      +ps = at(st, id)
      +ms = meas_all(at(st, fst_u(refs_in(40n, part(ps, "CONVERSION_BASED_UNIT"), []))))
      Bool.pick(F64, SR.sr_has_nm(ps, "CONVERSION_BASED_UNIT"), F64.mul(fst_f(num_in(40n, ms, [])), unit_f(m, st, fst_u(refs_in(40n, ms, [])))), si_f(ps))

def join(+a: F64, +b: F64) -> F64:
  Bool.pick(F64, F64.is_eq(a, 0.0f64), b, Bool.pick(F64, F64.is_eq(a, b), a, F64.neg(1.0f64)))

def un_add(+st: SR.ST, +u: Un, +id: U64) -> Un:
  Un{+ok, +l, +a} = u
  +ps = at(st, id)
  +f = unit_f(3n, st, id)
  +on = SR.sr_has_nm(ps, "LENGTH_UNIT")
  +an = SR.sr_has_nm(ps, "PLANE_ANGLE_UNIT")
  +nl = Bool.pick(F64, on, join(l, f), l)
  +na = Bool.pick(F64, an, join(a, f), a)
  Un{Bool.and(ok, Bool.and(Bool.or(Bool.not(Bool.or(on, an)), F64.is_lt(0.0f64, f)), Bool.and(F64.is_le(0.0f64, nl), F64.is_le(0.0f64, na)))), nl, na}

def un_ids(ids: List<&2, U64>, +st: SR.ST, +u: Un) -> Un:
  match ids:
    case []: u
    case +h <> +t: un_ids(t, st, un_add(st, u, h))

def un_go(es: List<&2, SR.SE>, +st: SR.ST, +u: Un) -> Un:
  match es:
    case []: u
    case +h <> +t:
      +xs = part(parts(h), "GLOBAL_UNIT_ASSIGNED_CONTEXT")
      un_go(t, st, un_ids(refs_in(80n, xs, []), st, u))

def one(+v: F64) -> F64:
  Bool.pick(F64, F64.is_eq(v, 0.0f64), 1.0f64, v)

def grow_a(a: SR.SA, +k: F64) -> SR.SA:
  match a:
    case SR.SA_num{+s}: SR.SA_num{N.f_show(F64.mul(k, SR.sr_n_v(SR.sr_num_of(SR.SA_num{s}))))}
    case _: a

def grow_xs(xs: List<&2, SR.SA>, +k: F64) -> List<&2, SR.SA>:
  match xs:
    case []: []
    case +h <> +t: grow_a(h, k) <> grow_xs(t, k)

def grow_pt(xs: List<&2, SR.SA>, +k: F64) -> List<&2, SR.SA>:
  match xs:
    case []: []
    case +h <> +t:
      match h:
        case SR.SA_ls{+ys}: SR.SA_ls{grow_xs(ys, k)} <> grow_pt(t, k)
        case _: h <> grow_pt(t, k)

def grow_co(xs: List<&2, SR.SA>, +k: F64, +q: F64) -> List<&2, SR.SA>:
  match xs:
    case +a <> +b <> +r <> +w <> +t: a <> b <> grow_a(r, k) <> grow_a(w, q) <> t
    case _: xs

def grow_e(kind: U64, +nm: String, +xs: List<&2, SR.SA>, +k: F64, +q: F64) -> List<&2, SR.SPt>:
  match kind:
    case 1u64: [SR.SPt{nm, grow_pt(xs, k)}]
    case 5u64: [SR.SPt{nm, grow_xs(xs, k)}]
    case 11u64: [SR.SPt{nm, grow_xs(xs, k)}]
    case 12u64: [SR.SPt{nm, grow_xs(xs, k)}]
    case 13u64: [SR.SPt{nm, grow_xs(xs, k)}]
    case 27u64: [SR.SPt{nm, grow_co(xs, k, q)}]
    case _: [SR.SPt{nm, xs}]

def grow_ps(ps: List<&2, SR.SPt>, +kind: U64, +k: F64, +q: F64) -> List<&2, SR.SPt>:
  match ps:
    case []: []
    case SR.SPt{+nm, +xs} <> +t:
      match t:
        case []: grow_e(kind, nm, xs, k, q)
        case _ <> _: SR.SPt{nm, xs} <> t

def grow(es: List<&2, SR.SE>, +k: F64, +q: F64) -> List<&2, SR.SE>:
  match es:
    case []: []
    case +h <> +t:
      +ps = parts(h)
      List.append(&2, SR.SE, Bool.pick(List<&2, SR.SE>, SR.sr_has_nm(ps, "LENGTH_UNIT"), [], [SR.SE{eid(h), grow_ps(ps, SR.sr_kind_of(h), k, q)}]), grow(t, k, q))

def ref_s(+k: U64) -> String:
  "#" ++ U64.show(k)

def line(+k: U64, +s: String) -> String:
  ref_s(k) ++ "=" ++ s ++ ";"

def tri(+x: F64, +y: F64, +z: F64) -> String:
  "(" ++ N.f_show(x) ++ "," ++ N.f_show(y) ++ "," ++ N.f_show(z) ++ ")"

def vert(+k: U64, +p: V.Point) -> List<&2, String>:
  [line(k, "CARTESIAN_POINT(''," ++ tri(V.pt_x(p), V.pt_y(p), V.pt_z(p)) ++ ")"), line(U64.add(k, 1u64), "VERTEX_POINT(''," ++ ref_s(k) ++ ")")]

def dirn(+k: U64, +d: V.Dir) -> String:
  line(k, "DIRECTION(''," ++ tri(V.dr_x(d), V.dr_y(d), V.dr_z(d)) ++ ")")

def circ(+k: U64, +o: U64, +n: U64, +u: U64, +r: F64) -> List<&2, String>:
  [line(k, "AXIS2_PLACEMENT_3D(''," ++ ref_s(o) ++ "," ++ ref_s(n) ++ "," ++ ref_s(u) ++ ")"),
    line(U64.add(k, 1u64), "CIRCLE(''," ++ ref_s(k) ++ "," ++ N.f_show(r) ++ ")")]

def edge(+k: U64, +a: U64, +b: U64, +c: U64, +s: String) -> List<&2, String>:
  [line(k, "EDGE_CURVE(''," ++ ref_s(a) ++ "," ++ ref_s(b) ++ "," ++ ref_s(c) ++ ",." ++ s ++ ".)"),
    line(U64.add(k, 1u64), "ORIENTED_EDGE('',*,*," ++ ref_s(k) ++ ",.T.)"), line(U64.add(k, 2u64), "ORIENTED_EDGE('',*,*," ++ ref_s(k) ++ ",.F.)")]

def ring(+k: U64, +a: U64, +b: U64, +c: U64, +d: U64) -> List<&2, String>:
  [line(k, "EDGE_LOOP('',(" ++ ref_s(a) ++ "," ++ ref_s(b) ++ "," ++ ref_s(c) ++ "," ++ ref_s(d) ++ "))"),
    line(U64.add(k, 1u64), "FACE_OUTER_BOUND(''," ++ ref_s(k) ++ ",.T.)")]

def cat(xs: List<&2, List<&2, String>>) -> List<&2, String>:
  match xs:
    case []: []
    case +h <> +t: List.append(&2, String, h, cat(t))

def ball(+b: U64, +fa: U64, +sf: U64, +s: String, +c: V.Point, +r: F64) -> List<&2, String>:
  +w = {V.Dr{0.0f64, 0.0f64, 1.0f64} : V.Dir}
  +u = {V.Dr{1.0f64, 0.0f64, 0.0f64} : V.Dir}
  cat([vert(U64.add(b, 1u64), KS.padd(c, F64.neg(r), w)), vert(U64.add(b, 3u64), KS.padd(c, r, u)), vert(U64.add(b, 5u64), KS.padd(c, F64.neg(r), u)),
    vert(U64.add(b, 7u64), KS.padd(c, r, w)),
    [line(U64.add(b, 9u64), "CARTESIAN_POINT(''," ++ tri(V.pt_x(c), V.pt_y(c), V.pt_z(c)) ++ ")"), dirn(U64.add(b, 10u64), KS.cross(u, w)), dirn(U64.add(b, 11u64), u),
      dirn(U64.add(b, 12u64), KS.dscale(F64.neg(1.0f64), u))],
    circ(U64.add(b, 13u64), U64.add(b, 9u64), U64.add(b, 10u64), U64.add(b, 11u64), r), circ(U64.add(b, 15u64), U64.add(b, 9u64), U64.add(b, 10u64), U64.add(b, 12u64), r),
    edge(U64.add(b, 17u64), U64.add(b, 2u64), U64.add(b, 4u64), U64.add(b, 14u64), "T"), edge(U64.add(b, 20u64), U64.add(b, 2u64), U64.add(b, 6u64), U64.add(b, 16u64), "F"),
    edge(U64.add(b, 23u64), U64.add(b, 4u64), U64.add(b, 8u64), U64.add(b, 14u64), "T"), edge(U64.add(b, 26u64), U64.add(b, 6u64), U64.add(b, 8u64), U64.add(b, 16u64), "F"),
    ring(U64.add(b, 29u64), U64.add(b, 25u64), U64.add(b, 19u64), U64.add(b, 21u64), U64.add(b, 27u64)),
    ring(U64.add(b, 31u64), U64.add(b, 28u64), U64.add(b, 22u64), U64.add(b, 18u64), U64.add(b, 24u64)),
    [line(U64.add(b, 33u64), "ADVANCED_FACE('',(" ++ ref_s(U64.add(b, Bool.pick(U64, String.eq(s, "T"), 32u64, 30u64))) ++ ")," ++ ref_s(sf) ++ ",." ++ s ++ ".)"),
      line(fa, "ADVANCED_FACE('',(" ++ ref_s(U64.add(b, Bool.pick(U64, String.eq(s, "T"), 30u64, 32u64))) ++ ")," ++ ref_s(sf) ++ ",." ++ s ++ ".)")]])

def bl_mk(g: G.GVal, +b: U64, +fa: U64, +sf: U64, +s: String) -> List<&2, Bl>:
  match g:
    case G.GV_sp{G.Sp{+c, +r}}:
      +e = SR.sr_ents(ball(b, fa, sf, s, c, r))
      Bool.pick(List<&2, Bl>, SR.sr_en_ok(e), [Bl{fa, U64.add(b, 33u64), SR.sr_en_xs(e)}], [])
    case _: []

def bl_on(on: Bool, +st: SR.ST, +b: U64, +fa: U64, +sf: U64, +s: String) -> List<&2, Bl>:
  match on:
    case False{}: []
    case True{}: bl_mk(SR.sr_s_g(SR.sr_surf_of(st, sf)), b, fa, sf, s)

def pole(bs: List<&2, U64>, +st: SR.ST) -> Bool:
  match bs:
    case +h <> +t:
      match t:
        case []: SR.sr_has_nm(at(st, fst_u(refs_in(40n, meas_all(at(st, h)), []))), "VERTEX_LOOP")
        case _ <> _: False{}
    case []: False{}

def en_s(a: SR.SA) -> String:
  match a:
    case SR.SA_en{+s}: s
    case _: "T"

def bl_xs(xs: List<&2, SR.SA>, +st: SR.ST, +b: U64, +fa: U64) -> List<&2, Bl>:
  match xs:
    case nm <> +bs <> +sf <> +s <> t:
      +k = SR.sr_ref_of(sf)
      bl_on(Bool.and(pole(refs_in(80n, [bs], []), st), SR.sr_has_nm(at(st, k), "SPHERICAL_SURFACE")), st, b, fa, k, en_s(s))
    case _: []

def bls(es: List<&2, SR.SE>, +st: SR.ST, +b: U64) -> List<&2, Bl>:
  match es:
    case []: []
    case +h <> +t:
      +r = bl_xs(part(parts(h), "ADVANCED_FACE"), st, b, eid(h))
      List.append(&2, Bl, r, bls(t, st, U64.add(b, U64.mul(40u64, U64.from_nat(List.length(&2, Bl, r))))))

def more(bs: List<&2, Bl>, +id: U64) -> List<&2, SR.SA>:
  match bs:
    case []: []
    case Bl{+fa, +nb, es} <> +t: Bool.pick(List<&2, SR.SA>, U64.is_eq(fa, id), [SR.SA_ref{nb}], more(t, id))

def sew(xs: List<&2, SR.SA>, +bs: List<&2, Bl>) -> List<&2, SR.SA>:
  match xs:
    case []: []
    case +h <> +t: h <> List.append(&2, SR.SA, more(bs, SR.sr_ref_of(h)), sew(t, bs))

def sew_ls(xs: List<&2, SR.SA>, +bs: List<&2, Bl>) -> List<&2, SR.SA>:
  match xs:
    case []: []
    case +h <> +t:
      match h:
        case SR.SA_ls{+ys}: SR.SA_ls{sew(ys, bs)} <> sew_ls(t, bs)
        case _: h <> sew_ls(t, bs)

def shell(+e: SR.SE, +bs: List<&2, Bl>) -> SR.SE:
  +ps = parts(e)
  Bool.pick(SR.SE, SR.sr_has_nm(ps, "CLOSED_SHELL"), SR.SE{eid(e), [SR.SPt{"CLOSED_SHELL", sew_ls(part(ps, "CLOSED_SHELL"), bs)}]}, e)

def knit(es: List<&2, SR.SE>, +bs: List<&2, Bl>) -> List<&2, SR.SE>:
  match es:
    case []: []
    case +h <> +t: List.append(&2, SR.SE, Bool.pick(List<&2, SR.SE>, Nat.is_eq(List.length(&2, SR.SA, more(bs, eid(h))), 0n), [shell(h, bs)], []), knit(t, bs))

def fresh(bs: List<&2, Bl>) -> List<&2, SR.SE>:
  match bs:
    case []: []
    case Bl{fa, nb, +es} <> +t: List.append(&2, SR.SE, es, fresh(t))

def top_id(es: List<&2, SR.SE>, +m: U64) -> U64:
  match es:
    case []: m
    case +h <> +t:
      +i = eid(h)
      top_id(t, Bool.pick(U64, U64.is_lt(m, i), i, m))

def balls(bs: List<&2, Bl>, +es: List<&2, SR.SE>) -> List<&2, SR.SE>:
  match bs:
    case []: es
    case +h <> +t: List.append(&2, SR.SE, knit(es, h <> t), fresh(h <> t))

def sized(+u: Un, +es: List<&2, SR.SE>) -> List<&2, SR.SE>:
  Un{ok, +l, +a} = u
  Bool.pick(List<&2, SR.SE>, Bool.and(F64.is_eq(one(l), 1.0f64), F64.is_eq(one(a), 1.0f64)), es, grow(es, one(l), one(a)))

def un_ok(+u: Un) -> Bool:
  Un{+ok, l, a} = u
  ok

def ready(ok: Bool, +u: Un, +es: List<&2, SR.SE>) -> BL.PR:
  match ok:
    case False{}: BL.pr_fail("step-units-not-supported")
    case True{}:
      +xs = CV.curves(sized(u, es))
      SR.sr_parse_en(True{}, balls(bls(xs, SR.sr_table(xs), top_id(xs, 0u64)), xs))

def tidy(w: Bool, +es: List<&2, SR.SE>) -> BL.PR:
  match w:
    case False{}: BL.pr_fail("step-sort-failed")
    case True{}:
      +u = un_go(es, SR.sr_table(es), Un{True{}, 0.0f64, 0.0f64})
      ready(un_ok(u), u, es)

def parsed(w: Bool, +es: List<&2, SR.SE>) -> BL.PR:
  match w:
    case False{}: BL.pr_fail("step-entity-parse-failed")
    case True{}:
      +r = SR.sr_sorted(es)
      tidy(SR.sr_en_ok(r), SR.sr_en_xs(r))

def capped(w: Bool, +js: List<&2, String>) -> BL.PR:
  match w:
    case False{}: BL.pr_fail("step-too-many-entities")
    case True{}:
      +r = SR.sr_ents(js)
      parsed(SR.sr_en_ok(r), SR.sr_en_xs(r))

def file(+payload: String) -> BL.PR:
  +js = SR.sr_join(SR.sr_lines(SR.sr_data(payload)))
  capped(Nat.is_le(List.length(&2, String, js), SR.sr_cap()), js)
