import Base
import ../base/num.bend as N
import ../base/par.bend as B
import ../c01/types.bend as V
import ../k1/sf.bend as KS
import ./stepr.bend as SR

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

def ref_s(+k: U64) -> String:
  "#" ++ U64.show(k)

def line(+k: U64, +s: String) -> String:
  ref_s(k) ++ "=" ++ s ++ ";"

def tri(+x: F64, +y: F64, +z: F64) -> String:
  "(" ++ N.f_show(x) ++ "," ++ N.f_show(y) ++ "," ++ N.f_show(z) ++ ")"

def vert(+k: U64, +p: V.Point) -> List<&2, String>:
  [line(k, "CARTESIAN_POINT(''," ++ tri(V.pt_x(p), V.pt_y(p), V.pt_z(p)) ++ ")"), line(U64.add(k, 1u64), "VERTEX_POINT(''," ++ ref_s(k) ++ ")")]

def edge(+k: U64, +a: U64, +b: U64, +c: U64, +s: String) -> List<&2, String>:
  [line(k, "EDGE_CURVE(''," ++ ref_s(a) ++ "," ++ ref_s(b) ++ "," ++ ref_s(c) ++ ",." ++ s ++ ".)"),
    line(U64.add(k, 1u64), "ORIENTED_EDGE('',*,*," ++ ref_s(k) ++ ",.T.)"), line(U64.add(k, 2u64), "ORIENTED_EDGE('',*,*," ++ ref_s(k) ++ ",.F.)")]

def cat(xs: List<&2, List<&2, String>>) -> List<&2, String>:
  match xs:
    case []: []
    case +h <> +t: List.append(&2, String, h, cat(t))

def en_s(a: SR.SA) -> String:
  match a:
    case SR.SA_en{+s}: s
    case _: "T"

def top_id(es: List<&2, SR.SE>, +m: U64) -> U64:
  match es:
    case []: m
    case +h <> +t:
      +i = eid(h)
      top_id(t, Bool.pick(U64, U64.is_lt(m, i), i, m))

type H4 is Data:
  H4{ p: V.Point, w: F64 }

type Cv is Data:
  Cs{ deg: Nat, ks: B.Tb<&2, F64>, ps: B.Tb<&2, H4>, n: Nat }
  Ce{ c: V.Point, u: V.Dir, v: V.Dir }
  Cx{}

type Pd is Data:
  Pd{ p: V.Point, d: V.Dir }

type Iv is Data:
  Iv{ k: Nat, a: F64, b: F64 }

type Pc is Data:
  Pc{ a: V.Point, b: V.Point, c: V.Point, d: V.Point }

type Sp is Data:
  Sp{ id: U64, b: U64, n: Nat, v0: U64, v1: U64, ps: List<&2, Pc> }

def flt(+t: B.Tb<&2, F64>, +i: Nat) -> F64:
  B.tb_get(F64, t, U32.from_nat(i))

def h_p(h: H4) -> V.Point:
  H4{+p, w} = h
  p

def h_w(h: H4) -> F64:
  H4{p, +w} = h
  w

def mix(+a: H4, +b: H4, +t: F64) -> H4:
  H4{KS.padd(h_p(a), t, KS.psub(h_p(b), h_p(a))), F64.add(h_w(a), F64.mul(t, F64.sub(h_w(b), h_w(a))))}

def frac(+t: F64, +a: F64, +b: F64) -> F64:
  Bool.pick(F64, F64.is_eq(a, b), 0.0f64, F64.div(F64.sub(t, a), F64.sub(b, a)))

def tri_go(ds: List<&2, H4>, +prev: H4, +i: Nat, +r: Nat, +ks: B.Tb<&2, F64>, +base: Nat, +deg: Nat, +t: F64) -> List<&2, H4>:
  match ds:
    case []: []
    case +h <> +u: mix(prev, h, frac(t, flt(ks, Nat.add(i, base)), flt(ks, Nat.sub(Nat.add(Nat.add(i, 1n), Nat.add(base, deg)), r)))) <> tri_go(u, h, Nat.add(i, 1n), r, ks, base, deg, t)

def tri_row(ds: List<&2, H4>, +r: Nat, +ks: B.Tb<&2, F64>, +base: Nat, +deg: Nat, +t: F64) -> List<&2, H4>:
  match ds:
    case []: []
    case +h <> +u: tri_go(u, h, r, r, ks, base, deg, t)

def tri_dn(todo: Nat, +ds: List<&2, H4>, +r: Nat, +ks: B.Tb<&2, F64>, +base: Nat, +deg: Nat, +t: F64) -> List<&2, H4>:
  match todo:
    case 0n: ds
    case 1n+(+m): tri_dn(m, tri_row(ds, r, ks, base, deg, t), Nat.add(r, 1n), ks, base, deg, t)

def poles(n: Nat, +ps: B.Tb<&2, H4>, +i: Nat) -> List<&2, H4>:
  match n:
    case 0n: []
    case 1n+(+m): B.tb_get(H4, ps, U32.from_nat(i)) <> poles(m, ps, Nat.add(i, 1n))

def org() -> V.Point:
  V.Pt{0.0f64, 0.0f64, 0.0f64}

def flat(+c: H4, +dp: V.Dir, +dw: F64) -> Pd:
  +w = h_w(c)
  +p = KS.padd(org(), F64.div(1.0f64, w), KS.psub(h_p(c), org()))
  Pd{p, KS.dscale(F64.div(1.0f64, w), KS.dadd(dp, F64.neg(dw), KS.psub(p, org())))}

def last_2(+a: H4, +b: H4, +t: F64, +k0: F64, +k1: F64, +deg: Nat) -> Pd:
  +g = F64.div(U64.to_f64(U64.from_nat(deg)), F64.sub(k1, k0))
  flat(mix(a, b, frac(t, k0, k1)), KS.dscale(g, KS.psub(h_p(b), h_p(a))), F64.mul(g, F64.sub(h_w(b), h_w(a))))

def last_d(ds: List<&2, H4>, +t: F64, +k0: F64, +k1: F64, +deg: Nat) -> Pd:
  match ds:
    case +a <> +b <> r: last_2(a, b, t, k0, k1, deg)
    case _: Pd{org(), V.Dr{0.0f64, 0.0f64, 0.0f64}}

def cs_at(+deg: Nat, +ks: B.Tb<&2, F64>, +ps: B.Tb<&2, H4>, +k: Nat, +t: F64) -> Pd:
  +base = Nat.sub(k, deg)
  last_d(tri_dn(Nat.sub(deg, 1n), poles(Nat.add(deg, 1n), ps, base), 1n, ks, base, deg, t), t, flt(ks, k), flt(ks, Nat.add(k, 1n)), deg)

def ce_at(+c: V.Point, +u: V.Dir, +v: V.Dir, +t: F64) -> Pd:
  +x = KS.fcos(t)
  +y = KS.fsin(t)
  Pd{KS.padd(KS.padd(c, x, u), y, v), KS.dadd(KS.dscale(F64.neg(y), u), x, v)}

def cv_at(c: Cv, +k: Nat, +t: F64) -> Pd:
  match c:
    case Cs{+deg, +ks, +ps, n}: cs_at(deg, ks, ps, k, t)
    case Ce{+o, +u, +v}: ce_at(o, u, v, t)
    case Cx{}: Pd{org(), V.Dr{0.0f64, 0.0f64, 0.0f64}}

def pd_p(p: Pd) -> V.Point:
  Pd{+q, d} = p
  q

def pd_d(p: Pd) -> V.Dir:
  Pd{q, +d} = p
  d

def herm(+a: Pd, +b: Pd, +h: F64) -> Pc:
  +g = F64.div(h, 3.0f64)
  Pc{pd_p(a), KS.padd(pd_p(a), g, pd_d(a)), KS.padd(pd_p(b), F64.neg(g), pd_d(b)), pd_p(b)}

def mid_p(p: Pc) -> V.Point:
  Pc{+a, +b, +c, +d} = p
  KS.padd(KS.padd(KS.padd(a, 0.375f64, KS.psub(b, a)), 0.375f64, KS.psub(c, a)), 0.125f64, KS.psub(d, a))

def fit_ok(+p: Pc, +m: Pd, +tol: F64) -> Bool:
  F64.is_le(KS.dist(mid_p(p), pd_p(m)), tol)

def fit(fuel: Nat, ok: Bool, +c: Cv, +k: Nat, +a: F64, +b: F64, +pa: Pd, +pb: Pd, +tol: F64) -> List<&2, Pc>:
  match fuel:
    case 0n: [herm(pa, pb, F64.sub(b, a))]
    case 1n+(+m):
      match ok:
        case True{}: [herm(pa, pb, F64.sub(b, a))]
        case False{}:
          +t = F64.mul(0.5f64, F64.add(a, b))
          +pm = cv_at(c, k, t)
          +l = herm(pa, pm, F64.sub(t, a))
          +r = herm(pm, pb, F64.sub(b, t))
          List.append(&2, Pc, fit(m, fit_ok(l, cv_at(c, k, F64.mul(0.5f64, F64.add(a, t))), tol), c, k, a, t, pa, pm, tol),
            fit(m, fit_ok(r, cv_at(c, k, F64.mul(0.5f64, F64.add(t, b))), tol), c, k, t, b, pm, pb, tol))

def fit_iv(+c: Cv, +k: Nat, +a: F64, +b: F64, +tol: F64) -> List<&2, Pc>:
  +pa = cv_at(c, k, a)
  +pb = cv_at(c, k, b)
  fit(9n, fit_ok(herm(pa, pb, F64.sub(b, a)), cv_at(c, k, F64.mul(0.5f64, F64.add(a, b))), tol), c, k, a, b, pa, pb, tol)

def fit_all(iv: List<&2, Iv>, +c: Cv, +tol: F64) -> List<&2, Pc>:
  match iv:
    case []: []
    case Iv{+k, +a, +b} <> +t: List.append(&2, Pc, fit_iv(c, k, a, b, tol), fit_all(t, c, tol))

def spans(n: Nat, +k: Nat, +ks: B.Tb<&2, F64>) -> List<&2, Iv>:
  match n:
    case 0n: []
    case 1n+(+m):
      +a = flt(ks, k)
      +b = flt(ks, Nat.add(k, 1n))
      List.append(&2, Iv, Bool.pick(List<&2, Iv>, F64.is_lt(a, b), [Iv{k, a, b}], []), spans(m, Nat.add(k, 1n), ks))

def clip(iv: List<&2, Iv>, +lo: F64, +hi: F64) -> List<&2, Iv>:
  match iv:
    case []: []
    case Iv{+k, +a, +b} <> +t:
      +x = F64.max(a, lo)
      +y = F64.min(b, hi)
      List.append(&2, Iv, Bool.pick(List<&2, Iv>, F64.is_lt(F64.mul(1.0e-9f64, F64.sub(b, a)), F64.sub(y, x)), [Iv{k, x, y}], []), clip(t, lo, hi))

type Hit is Data:
  Hit{ k: Nat, t: F64, d: F64, h: F64 }

def hit_t(h: Hit) -> F64:
  Hit{k, +t, d, w} = h
  t

def hit_d(h: Hit) -> F64:
  Hit{k, t, +d, w} = h
  d

def better(+a: Hit, +b: Hit) -> Hit:
  Bool.pick(Hit, F64.is_lt(hit_d(b), hit_d(a)), b, a)

def scan_k(n: Nat, +c: Cv, +k: Nat, +a: F64, +b: F64, +p: V.Point, +w: Hit) -> Hit:
  match n:
    case 0n: w
    case 1n+(+m):
      +h = F64.div(F64.sub(b, a), 16.0f64)
      +t = F64.add(a, F64.mul(h, U64.to_f64(U64.from_nat(m))))
      scan_k(m, c, k, a, b, p, better(w, Hit{k, t, KS.dist(pd_p(cv_at(c, k, t)), p), h}))

def scan(iv: List<&2, Iv>, +c: Cv, +p: V.Point, +w: Hit) -> Hit:
  match iv:
    case []: w
    case Iv{+k, +a, +b} <> +t: scan(t, c, p, scan_k(17n, c, k, a, b, p, w))

def fst_k(iv: List<&2, Iv>) -> Nat:
  match iv:
    case []: 0n
    case Iv{+k, a, b} <> t: k

def near_k(iv: List<&2, Iv>, +t: F64, +w: Nat) -> Nat:
  match iv:
    case []: w
    case Iv{+k, +a, b} <> +r: near_k(r, t, Bool.pick(Nat, F64.is_le(a, t), k, w))

def hit_at(+iv: List<&2, Iv>, +c: Cv, +p: V.Point, +t: F64, +h: F64) -> Hit:
  +k = near_k(iv, t, fst_k(iv))
  Hit{k, t, KS.dist(pd_p(cv_at(c, k, t)), p), h}

def refine(n: Nat, +iv: List<&2, Iv>, +c: Cv, +p: V.Point, +lo: F64, +hi: F64, +w: Hit, +h: F64) -> Hit:
  match n:
    case 0n: w
    case 1n+(+m): refine(m, iv, c, p, lo, hi, better(better(w, hit_at(iv, c, p, F64.max(lo, F64.sub(hit_t(w), h)), h)), hit_at(iv, c, p, F64.min(hi, F64.add(hit_t(w), h)), h)), F64.mul(0.6f64, h))

def hit_h(h: Hit) -> F64:
  Hit{k, t, d, +w} = h
  w

def seek(+iv: List<&2, Iv>, +c: Cv, +p: V.Point, +lo: F64, +hi: F64) -> F64:
  +w = scan(iv, c, p, Hit{0n, lo, 1.0e300f64, 1.0f64})
  hit_t(refine(60n, iv, c, p, lo, hi, w, hit_h(w)))

def rev(ps: List<&2, Pc>, +acc: List<&2, Pc>) -> List<&2, Pc>:
  match ps:
    case []: acc
    case Pc{+a, +b, +c, +d} <> +t: rev(t, Pc{d, c, b, a} <> acc)

def near(+a: V.Point, +b: V.Point, +tol: F64) -> Bool:
  F64.is_le(KS.dist(a, b), tol)

def trimmed(+iv: List<&2, Iv>, +lo: F64, +hi: F64, +a: F64, +b: F64) -> List<&2, Iv>:
  Bool.pick(List<&2, Iv>, F64.is_lt(a, b), clip(iv, a, b), List.append(&2, Iv, clip(iv, a, hi), clip(iv, lo, b)))

def cs_run(+c: Cv, +iv: List<&2, Iv>, +lo: F64, +hi: F64, +p: V.Point, +q: V.Point, +tol: F64) -> List<&2, Pc>:
  +pl = pd_p(cv_at(c, near_k(iv, lo, fst_k(iv)), lo))
  +ph = pd_p(cv_at(c, near_k(iv, hi, fst_k(iv)), hi))
  +whole = Bool.and(near(pl, p, tol), near(ph, q, tol))
  fit_all(Bool.pick(List<&2, Iv>, whole, iv, trimmed(iv, lo, hi, seek(iv, c, p, lo, hi), seek(iv, c, q, lo, hi))), c, tol)

def arc_go(n: Nat, +a: F64, +h: F64, +c: Cv, +tol: F64) -> List<&2, Pc>:
  match n:
    case 0n: []
    case 1n+(+m): List.append(&2, Pc, fit_iv(c, 0n, a, F64.add(a, h), tol), arc_go(m, F64.add(a, h), h, c, tol))

def ang(+c: V.Point, +u: V.Dir, +v: V.Dir, +p: V.Point) -> F64:
  +d = KS.psub(p, c)
  KS.fatan2(F64.div(KS.dot(d, v), KS.dot(v, v)), F64.div(KS.dot(d, u), KS.dot(u, u)))

def wrap(+x: F64) -> F64:
  Bool.pick(F64, F64.is_le(x, 1.0e-9f64), F64.add(x, 6.283185307179586f64), x)

def ce_run(+c: V.Point, +u: V.Dir, +v: V.Dir, +p: V.Point, +q: V.Point, +tol: F64) -> List<&2, Pc>:
  +a = ang(c, u, v, p)
  +w = wrap(F64.sub(ang(c, u, v, q), a))
  arc_go(4n, a, F64.mul(0.25f64, w), Ce{c, u, v}, tol)

def cv_run(c: Cv, +p: V.Point, +q: V.Point, +tol: F64) -> List<&2, Pc>:
  match c:
    case Cs{+deg, +ks, +ps, +n}: cs_run(Cs{deg, ks, ps, n}, spans(Nat.sub(n, deg), deg, ks), flt(ks, deg), flt(ks, n), p, q, tol)
    case Ce{+o, +u, +v}: ce_run(o, u, v, p, q, tol)
    case Cx{}: []

def many(k: Nat, +x: F64) -> List<&2, F64>:
  match k:
    case 0n: []
    case 1n+(+m): x <> many(m, x)

def knots(ms: List<&2, F64>, xs: List<&2, F64>) -> List<&2, F64>:
  match ms:
    case []: []
    case +m <> +t:
      match xs:
        case []: []
        case +x <> +u: List.append(&2, F64, many(U64.to_nat(F64.to_u64(m)), x), knots(t, u))

def h4s(ids: List<&2, U64>, ws: List<&2, F64>, +st: SR.ST) -> List<&2, H4>:
  match ids:
    case []: []
    case +i <> +t:
      match ws:
        case []: H4{SR.sr_p_v(SR.sr_pt_ent(st, i)), 1.0f64} <> h4s(t, [], st)
        case +w <> +u: H4{KS.padd(org(), w, KS.psub(SR.sr_p_v(SR.sr_pt_ent(st, i)), org())), w} <> h4s(t, u, st)

def nth_a(xs: List<&2, SR.SA>, i: Nat) -> List<&2, SR.SA>:
  match xs:
    case []: []
    case +h <> +t:
      match i:
        case 0n: [h]
        case 1n+(+j): nth_a(t, j)

def nums(+xs: List<&2, SR.SA>, +i: Nat) -> List<&2, F64>:
  num_in(100000n, nth_a(xs, i), [])

def cs_ok(+deg: Nat, +ks: List<&2, F64>, +ps: List<&2, H4>) -> Bool:
  +n = List.length(&2, H4, ps)
  Bool.and(Bool.and(Nat.is_lt(0n, deg), Nat.is_lt(deg, n)), Nat.is_eq(List.length(&2, F64, ks), Nat.add(n, Nat.add(deg, 1n))))

def cs_mk(+deg: Nat, +ks: List<&2, F64>, +ps: List<&2, H4>) -> Cv:
  Bool.pick(Cv, cs_ok(deg, ks, ps), Cs{deg, B.tb_of(F64, ks, 0.0f64), B.tb_of(H4, ps, H4{org(), 1.0f64}), List.length(&2, H4, ps)}, Cx{})

def deg_of(+xs: List<&2, SR.SA>, +i: Nat) -> Nat:
  U64.to_nat(F64.to_u64(fst_f(nums(xs, i))))

def plain(+ds: Nat, +n: Nat, +rat: Bool) -> Bool:
  Bool.pick(Bool, rat, Bool.and(Nat.is_eq(ds, 2n), Nat.is_eq(n, 3n)), Bool.and(Nat.is_eq(ds, 3n), Nat.is_eq(n, 4n)))

def simple_cs(+xs: List<&2, SR.SA>, +st: SR.ST) -> Cv:
  +ids = refs_in(100000n, nth_a(xs, 2n), [])
  Bool.pick(Cv, plain(deg_of(xs, 1n), List.length(&2, U64, ids), False{}), Cx{}, cs_mk(deg_of(xs, 1n), knots(nums(xs, 6n), nums(xs, 7n)), h4s(ids, [], st)))

def full_cs(+bs: List<&2, SR.SA>, +kn: List<&2, SR.SA>, +rs: List<&2, SR.SA>, +rat: Bool, +st: SR.ST) -> Cv:
  +ids = refs_in(100000n, nth_a(bs, 1n), [])
  Bool.pick(Cv, plain(deg_of(bs, 0n), List.length(&2, U64, ids), rat), Cx{}, cs_mk(deg_of(bs, 0n), knots(nums(kn, 0n), nums(kn, 1n)), h4s(ids, nums(rs, 0n), st)))

def dir_xs(xs: List<&2, F64>) -> V.Dir:
  match xs:
    case +a <> +b <> +c <> t: V.Dr{a, b, c}
    case _: V.Dr{1.0f64, 0.0f64, 0.0f64}

def dir_of(+st: SR.ST, +id: U64) -> V.Dir:
  +xs = num_in(100n, part(at(st, id), "DIRECTION"), [])
  dir_xs(xs)

def nth_u(xs: List<&2, U64>, i: Nat) -> U64:
  match xs:
    case []: 0u64
    case +h <> +t:
      match i:
        case 0n: h
        case 1n+(+j): nth_u(t, j)

def ell_mk(+o: V.Point, +n: V.Dir, +x: V.Dir, +a: F64, +b: F64) -> Cv:
  +u = KS.dunit(KS.dadd(x, F64.neg(KS.dot(x, n)), n))
  Ce{o, KS.dscale(a, u), KS.dscale(b, KS.cross(n, u))}

def ell(+xs: List<&2, SR.SA>, +st: SR.ST) -> Cv:
  +rs = refs_in(100n, part(at(st, fst_u(refs_in(10n, xs, []))), "AXIS2_PLACEMENT_3D"), [])
  Bool.pick(Cv, Nat.is_eq(List.length(&2, U64, rs), 3n), ell_mk(SR.sr_p_v(SR.sr_pt_ent(st, nth_u(rs, 0n))), KS.dunit(dir_of(st, nth_u(rs, 1n))), dir_of(st, nth_u(rs, 2n)), fst_f(nums(xs, 2n)), fst_f(nums(xs, 3n))), Cx{})

def one_part(+ps: List<&2, SR.SPt>) -> Bool:
  Nat.is_eq(List.length(&2, SR.SPt, ps), 1n)

def wrap_of(+ps: List<&2, SR.SPt>) -> List<&2, SR.SA>:
  List.append(&2, SR.SA, part(ps, "SURFACE_CURVE"), List.append(&2, SR.SA, part(ps, "SEAM_CURVE"), part(ps, "INTERSECTION_CURVE")))

def is_nil(xs: List<&2, SR.SA>) -> Bool:
  match xs:
    case []: True{}
    case _ <> _: False{}

def base_id(fuel: Nat, +st: SR.ST, +id: U64) -> U64:
  match fuel:
    case 0n: id
    case 1n+(+m):
      +w = wrap_of(at(st, id))
      Bool.pick(U64, is_nil(w), id, base_id(m, st, fst_u(refs_in(10n, nth_a(w, 1n), []))))

def kind(+ps: List<&2, SR.SPt>) -> U64:
  Bool.pick(U64, SR.sr_has_nm(ps, "ELLIPSE"), 1u64, Bool.pick(U64, SR.sr_has_nm(ps, "B_SPLINE_CURVE_WITH_KNOTS"), Bool.pick(U64, one_part(ps), 2u64, 3u64), 0u64))

def cv_k(k: U64, +ps: List<&2, SR.SPt>, +st: SR.ST) -> Cv:
  match k:
    case 1u64: ell(part(ps, "ELLIPSE"), st)
    case 2u64: simple_cs(part(ps, "B_SPLINE_CURVE_WITH_KNOTS"), st)
    case 3u64: full_cs(part(ps, "B_SPLINE_CURVE"), part(ps, "B_SPLINE_CURVE_WITH_KNOTS"), part(ps, "RATIONAL_B_SPLINE_CURVE"), SR.sr_has_nm(ps, "RATIONAL_B_SPLINE_CURVE"), st)
    case _: Cx{}

def cv_of(+st: SR.ST, +id: U64) -> Cv:
  +ps = at(st, base_id(3n, st, id))
  cv_k(kind(ps), ps, st)

def vx_at(+st: SR.ST, +id: U64) -> V.Point:
  SR.sr_p_v(SR.sr_pt_ent(st, fst_u(refs_in(10n, part(at(st, id), "VERTEX_POINT"), []))))

def size_h(n: Nat, +ps: B.Tb<&2, H4>, +o: V.Point, +w: F64) -> F64:
  match n:
    case 0n: w
    case 1n+(+m): size_h(m, ps, o, F64.max(w, KS.dist(o, pd_p(flat(B.tb_get(H4, ps, U32.from_nat(m)), V.Dr{0.0f64, 0.0f64, 0.0f64}, 0.0f64)))))

def size_of(c: Cv) -> F64:
  match c:
    case Cs{deg, ks, +ps, +n}: size_h(n, ps, pd_p(flat(B.tb_get(H4, ps, 0), V.Dr{0.0f64, 0.0f64, 0.0f64}, 0.0f64)), 0.0f64)
    case Ce{o, +u, +v}: F64.max(KS.dlen(u), KS.dlen(v))
    case Cx{}: 1.0f64

def run_fw(fw: Bool, +c: Cv, +p: V.Point, +q: V.Point, +tol: F64) -> List<&2, Pc>:
  match fw:
    case True{}: cv_run(c, p, q, tol)
    case False{}: rev(cv_run(c, q, p, tol), [])

def run_of(+c: Cv, +p: V.Point, +q: V.Point, +fw: Bool) -> List<&2, Pc>:
  +tol = F64.mul(3.0e-7f64, size_of(c))
  run_fw(fw, c, p, q, tol)

def no_pc(ps: List<&2, Pc>) -> Bool:
  match ps:
    case []: True{}
    case _ <> _: False{}

def ends(ps: List<&2, Pc>, +p: V.Point, +q: V.Point, +first: Bool) -> List<&2, Pc>:
  match ps:
    case []: []
    case Pc{+a, +b, +c, +d} <> +t:
      +a2 = Bool.pick(V.Point, first, p, a)
      Pc{a2, b, c, Bool.pick(V.Point, no_pc(t), q, d)} <> ends(t, p, q, False{})

def sp_n(+id: U64, +b: U64, +v0: U64, +v1: U64, +ps: List<&2, Pc>) -> List<&2, Sp>:
  +n = List.length(&2, Pc, ps)
  Bool.pick(List<&2, Sp>, Nat.is_lt(0n, n), [Sp{id, b, n, v0, v1, ps}], [])

def sp_mk(+st: SR.ST, +id: U64, +b: U64, +v0: U64, +v1: U64, +cr: U64, +s: String) -> List<&2, Sp>:
  +p = vx_at(st, v0)
  +q = vx_at(st, v1)
  sp_n(id, b, v0, v1, ends(run_of(cv_of(st, cr), p, q, String.eq(s, "T")), p, q, True{}))

def sp_xs(xs: List<&2, SR.SA>, +st: SR.ST, +id: U64, +b: U64) -> List<&2, Sp>:
  match xs:
    case nm <> +v0 <> +v1 <> +cr <> +s <> t: sp_mk(st, id, b, SR.sr_ref_of(v0), SR.sr_ref_of(v1), SR.sr_ref_of(cr), en_s(s))
    case _: []

def width(xs: List<&2, Sp>) -> U64:
  match xs:
    case []: 0u64
    case Sp{id, b, +n, v0, v1, ps} <> t: U64.mul(12u64, U64.from_nat(n))

def sps(es: List<&2, SR.SE>, +st: SR.ST, +b: U64) -> List<&2, Sp>:
  match es:
    case []: []
    case +h <> +t:
      +r = sp_xs(part(parts(h), "EDGE_CURVE"), st, eid(h), b)
      List.append(&2, Sp, r, sps(t, st, U64.add(b, width(r))))

def slot(+b: U64, +i: Nat) -> U64:
  U64.add(b, U64.mul(12u64, U64.from_nat(i)))

def pt_l(+k: U64, +p: V.Point) -> String:
  line(k, "CARTESIAN_POINT(''," ++ tri(V.pt_x(p), V.pt_y(p), V.pt_z(p)) ++ ")")

def pc_s(p: Pc, +k: U64, +last: Bool, +va: U64, +vb: U64) -> List<&2, String>:
  Pc{+a, +b, +c, +d} = p
  +x = U64.add(k, 1u64)
  cat([[pt_l(x, a), pt_l(U64.add(k, 2u64), b), pt_l(U64.add(k, 3u64), c), pt_l(U64.add(k, 4u64), d),
    line(U64.add(k, 5u64), "B_SPLINE_CURVE_WITH_KNOTS('',3,(" ++ ref_s(x) ++ "," ++ ref_s(U64.add(k, 2u64)) ++ "," ++ ref_s(U64.add(k, 3u64)) ++ "," ++ ref_s(U64.add(k, 4u64)) ++ "),.UNSPECIFIED.,.F.,.F.,(4,4),(0.,1.),.UNSPECIFIED.)")],
    edge(U64.add(k, 6u64), va, vb, U64.add(k, 5u64), "T"),
    Bool.pick(List<&2, String>, last, [], [line(U64.add(k, 9u64), "VERTEX_POINT(''," ++ ref_s(U64.add(k, 4u64)) ++ ")")])])

def sp_s(ps: List<&2, Pc>, +b: U64, +i: Nat, +n: Nat, +va: U64, +v1: U64) -> List<&2, String>:
  match ps:
    case []: []
    case +h <> +t:
      +k = slot(b, i)
      +last = Nat.is_eq(Nat.add(i, 1n), n)
      +vb = Bool.pick(U64, last, v1, U64.add(k, 9u64))
      List.append(&2, String, pc_s(h, k, last, va, vb), sp_s(t, b, Nat.add(i, 1n), n, vb, v1))

def texts(xs: List<&2, Sp>) -> List<&2, String>:
  match xs:
    case []: []
    case Sp{id, +b, +n, +v0, +v1, +ps} <> +t: List.append(&2, String, sp_s(ps, b, 0n, n, v0, v1), texts(t))

def find_sp(xs: List<&2, Sp>, +id: U64) -> List<&2, Sp>:
  match xs:
    case []: []
    case Sp{+i, +b, +n, +v0, +v1, ps} <> +t: Bool.pick(List<&2, Sp>, U64.is_eq(i, id), [Sp{i, b, n, v0, v1, []}], find_sp(t, id))

def fwds(n: Nat, +b: U64, +i: Nat) -> List<&2, SR.SA>:
  match n:
    case 0n: []
    case 1n+(+m): SR.SA_ref{U64.add(slot(b, i), 7u64)} <> fwds(m, b, Nat.add(i, 1n))

def bwds(n: Nat, +b: U64) -> List<&2, SR.SA>:
  match n:
    case 0n: []
    case 1n+(+m): SR.SA_ref{U64.add(slot(b, m), 8u64)} <> bwds(m, b)

def chain(xs: List<&2, Sp>, +fw: Bool, +h: SR.SA) -> List<&2, SR.SA>:
  match xs:
    case []: [h]
    case Sp{id, +b, +n, v0, v1, ps} <> t: Bool.pick(List<&2, SR.SA>, fw, fwds(n, b, 0n), bwds(n, b))

def oe_e(xs: List<&2, SR.SA>) -> U64:
  match xs:
    case nm <> a <> b <> +e <> t: SR.sr_ref_of(e)
    case _: 0u64

def oe_s(xs: List<&2, SR.SA>) -> Bool:
  match xs:
    case nm <> a <> b <> e <> +s <> t: String.eq(en_s(s), "T")
    case _: True{}

def link(+h: SR.SA, +st: SR.ST, +sp: List<&2, Sp>) -> List<&2, SR.SA>:
  +xs = part(at(st, SR.sr_ref_of(h)), "ORIENTED_EDGE")
  chain(find_sp(sp, oe_e(xs)), oe_s(xs), h)

def links(xs: List<&2, SR.SA>, +st: SR.ST, +sp: List<&2, Sp>) -> List<&2, SR.SA>:
  match xs:
    case []: []
    case +h <> +t: List.append(&2, SR.SA, link(h, st, sp), links(t, st, sp))

def loop_a(xs: List<&2, SR.SA>, +st: SR.ST, +sp: List<&2, Sp>) -> List<&2, SR.SA>:
  match xs:
    case []: []
    case +h <> +t:
      match h:
        case SR.SA_ls{+ys}: SR.SA_ls{links(ys, st, sp)} <> loop_a(t, st, sp)
        case _: h <> loop_a(t, st, sp)

def dead(+ps: List<&2, SR.SPt>, +id: U64, +sp: List<&2, Sp>) -> Bool:
  Bool.or(Nat.is_lt(0n, List.length(&2, Sp, find_sp(sp, id))),
    Nat.is_lt(0n, List.length(&2, Sp, find_sp(sp, oe_e(part(ps, "ORIENTED_EDGE"))))))

def redo(+e: SR.SE, +ps: List<&2, SR.SPt>, +st: SR.ST, +sp: List<&2, Sp>) -> List<&2, SR.SE>:
  Bool.pick(List<&2, SR.SE>, dead(ps, eid(e), sp), [], [Bool.pick(SR.SE, SR.sr_has_nm(ps, "EDGE_LOOP"), SR.SE{eid(e), [SR.SPt{"EDGE_LOOP", loop_a(part(ps, "EDGE_LOOP"), st, sp)}]}, e)])

def redo_all(es: List<&2, SR.SE>, +st: SR.ST, +sp: List<&2, Sp>) -> List<&2, SR.SE>:
  match es:
    case []: []
    case +h <> +t: List.append(&2, SR.SE, redo(h, parts(h), st, sp), redo_all(t, st, sp))

def joined(r: SR.SR_EN, +es: List<&2, SR.SE>, +st: SR.ST, +sp: List<&2, Sp>) -> List<&2, SR.SE>:
  List.append(&2, SR.SE, redo_all(es, st, sp), SR.sr_en_xs(r))

def curves_go(sp: List<&2, Sp>, +es: List<&2, SR.SE>, +st: SR.ST) -> List<&2, SR.SE>:
  match sp:
    case []: es
    case +h <> +t: joined(SR.sr_ents(texts(h <> t)), es, st, h <> t)

def curves(+es: List<&2, SR.SE>) -> List<&2, SR.SE>:
  +st = SR.sr_table(es)
  curves_go(sps(es, st, U64.add(top_id(es, 0u64), 1u64)), es, st)
