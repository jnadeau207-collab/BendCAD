import Base
import ../base/par.bend as B
import ../c01/types.bend as V
import ../k1/sf.bend as S
import ../k1/ls.bend as L

type EL is Data:
  EL{ ns: List<&2, U32>, g: List<&2, V.Dir>, v: F64 }
  EC{ ns: List<&2, U32>, ps: List<&2, V.Point> }

type FM is Data:
  FM{ nn: U32, rows: List<&2, List<&2, BE>>, rho: F64, sg: F64 }

def gq() -> List<&2, List<&2, F64>>:
  +a = {0.5854101966249685f64 : F64}
  +b = {0.1381966011250105f64 : F64}
  [[a, b, b, b], [b, a, b, b], [b, b, a, b], [b, b, b, a]]

def edges() -> List<&2, List<&2, Nat>>:
  [[0n, 1n], [1n, 2n], [2n, 0n], [0n, 3n], [1n, 3n], [2n, 3n]]

def nth_d(xs: List<&2, V.Dir>, +i: Nat) -> V.Dir:
  match xs:
    case []: S.dr(0.0f64, 0.0f64, 0.0f64)
    case +h <> +t:
      match i:
        case 0n: h
        case 1n+j: nth_d(t, j)

def scale(+k: F64, xs: List<&2, F64>) -> List<&2, F64>:
  match xs:
    case []: []
    case +h <> +t: F64.mul(k, h) <> scale(k, t)

def gs_corner(+l: List<&2, F64>, gl: List<&2, V.Dir>, +i: Nat) -> List<&2, V.Dir>:
  match gl:
    case []: []
    case +h <> +t: S.dscale(F64.sub(F64.mul(4.0f64, L.nth_f64(l, i)), 1.0f64), h) <> gs_corner(l, t, Nat.add(i, 1n))

def gs_edge(+l: List<&2, F64>, +gl: List<&2, V.Dir>, es: List<&2, List<&2, Nat>>) -> List<&2, V.Dir>:
  match es:
    case []: []
    case +e <> +t:
      +a = L.nth_n(e, 0n)
      +b = L.nth_n(e, 1n)
      +ga = nth_d(gl, a)
      +gb = nth_d(gl, b)
      S.dscale(4.0f64, S.dadd(S.dscale(L.nth_f64(l, a), gb), L.nth_f64(l, b), ga)) <> gs_edge(l, gl, t)

def grads(+l: List<&2, F64>, +gl: List<&2, V.Dir>) -> List<&2, V.Dir>:
  List.append(&2, V.Dir, gs_corner(l, gl, 0n), gs_edge(l, gl, edges()))

def mref() -> List<&2, List<&2, F64>>:
  [[6.0f64, 1.0f64, 1.0f64, 1.0f64, F64.neg(4.0f64), F64.neg(6.0f64), F64.neg(4.0f64), F64.neg(4.0f64), F64.neg(6.0f64), F64.neg(6.0f64)],
   [1.0f64, 6.0f64, 1.0f64, 1.0f64, F64.neg(4.0f64), F64.neg(4.0f64), F64.neg(6.0f64), F64.neg(6.0f64), F64.neg(4.0f64), F64.neg(6.0f64)],
   [1.0f64, 1.0f64, 6.0f64, 1.0f64, F64.neg(6.0f64), F64.neg(4.0f64), F64.neg(4.0f64), F64.neg(6.0f64), F64.neg(6.0f64), F64.neg(4.0f64)],
   [1.0f64, 1.0f64, 1.0f64, 6.0f64, F64.neg(6.0f64), F64.neg(6.0f64), F64.neg(6.0f64), F64.neg(4.0f64), F64.neg(4.0f64), F64.neg(4.0f64)],
   [F64.neg(4.0f64), F64.neg(4.0f64), F64.neg(6.0f64), F64.neg(6.0f64), 32.0f64, 16.0f64, 16.0f64, 16.0f64, 16.0f64, 8.0f64],
   [F64.neg(6.0f64), F64.neg(4.0f64), F64.neg(4.0f64), F64.neg(6.0f64), 16.0f64, 32.0f64, 16.0f64, 8.0f64, 16.0f64, 16.0f64],
   [F64.neg(4.0f64), F64.neg(6.0f64), F64.neg(4.0f64), F64.neg(6.0f64), 16.0f64, 16.0f64, 32.0f64, 16.0f64, 8.0f64, 16.0f64],
   [F64.neg(4.0f64), F64.neg(6.0f64), F64.neg(6.0f64), F64.neg(4.0f64), 16.0f64, 8.0f64, 16.0f64, 32.0f64, 16.0f64, 16.0f64],
   [F64.neg(6.0f64), F64.neg(4.0f64), F64.neg(6.0f64), F64.neg(4.0f64), 16.0f64, 16.0f64, 8.0f64, 16.0f64, 32.0f64, 16.0f64],
   [F64.neg(6.0f64), F64.neg(6.0f64), F64.neg(4.0f64), F64.neg(4.0f64), 8.0f64, 16.0f64, 16.0f64, 16.0f64, 16.0f64, 32.0f64]]

def flat(ds: List<&2, V.Dir>) -> List<&2, F64>:
  match ds:
    case []: []
    case +d <> +t: S.dx(d) <> S.dy(d) <> S.dz(d) <> flat(t)

def wq() -> List<&2, List<&2, F64>>:
  +a = {0.3108859192633006f64 : F64}
  +b = {0.0673422422100982f64 : F64}
  +c = {0.0927352503108912f64 : F64}
  +d = {0.7217942490673264f64 : F64}
  +e = {0.4544962958743504f64 : F64}
  +f = {0.0455037041256496f64 : F64}
  +w1 = {0.1126879257180159f64 : F64}
  +w2 = {0.0734930431163619f64 : F64}
  +w3 = {0.0425460207770815f64 : F64}
  [[b, a, a, a, w1], [a, b, a, a, w1], [a, a, b, a, w1], [a, a, a, b, w1],
   [d, c, c, c, w2], [c, d, c, c, w2], [c, c, d, c, w2], [c, c, c, d, w2],
   [e, e, f, f, w3], [e, f, e, f, w3], [e, f, f, e, w3], [f, e, e, f, w3], [f, e, f, e, w3], [f, f, e, e, w3]]

def ref_gl() -> List<&2, V.Dir>:
  [S.dr(F64.neg(1.0f64), F64.neg(1.0f64), F64.neg(1.0f64)), S.dr(1.0f64, 0.0f64, 0.0f64), S.dr(0.0f64, 1.0f64, 0.0f64), S.dr(0.0f64, 0.0f64, 1.0f64)]

def pdir(+p: V.Point) -> V.Dir:
  S.dr(V.pt_x(p), V.pt_y(p), V.pt_z(p))

type J3 is Data:
  J3{ a: V.Dir, b: V.Dir, c: V.Dir }

def jac(ps: List<&2, V.Point>, rg: List<&2, V.Dir>, +j: J3) -> J3:
  match ps:
    case []: j
    case +p <> +pt:
      match rg:
        case []: j
        case +g <> +gt:
          J3{+a, +b, +c} = j
          +x = pdir(p)
          jac(pt, gt, J3{S.dadd(a, S.dx(g), x), S.dadd(b, S.dy(g), x), S.dadd(c, S.dz(g), x)})

def phys(rg: List<&2, V.Dir>, +bc: V.Dir, +ca: V.Dir, +ab: V.Dir, +id: F64) -> List<&2, V.Dir>:
  match rg:
    case []: []
    case +g <> +t: S.dscale(id, S.dadd(S.dadd(S.dscale(S.dx(g), bc), S.dy(g), ca), S.dz(g), ab)) <> phys(t, bc, ca, ab, id)

type QG is Data:
  QG{ gs: List<&2, V.Dir>, w: F64 }

def qg_go(+rg: List<&2, V.Dir>, +j: J3, +w: F64) -> QG:
  J3{+a, +b, +c} = j
  +bc = S.cross(b, c)
  +det = S.dot(a, bc)
  QG{phys(rg, bc, S.cross(c, a), S.cross(a, b), F64.div(1.0f64, det)), F64.mul(w, F64.div(F64.abs(det), 6.0f64))}

def qg_of(+ps: List<&2, V.Point>, +q: List<&2, F64>) -> QG:
  +rg = grads(q, ref_gl())
  +z = S.dr(0.0f64, 0.0f64, 0.0f64)
  qg_go(rg, jac(ps, rg, J3{z, z, z}), L.nth_f64(q, 4n))

def nvals(+l: List<&2, F64>) -> List<&2, F64>:
  +l1 = L.nth_f64(l, 0n)
  +l2 = L.nth_f64(l, 1n)
  +l3 = L.nth_f64(l, 2n)
  +l4 = L.nth_f64(l, 3n)
  [F64.mul(l1, F64.sub(F64.mul(2.0f64, l1), 1.0f64)), F64.mul(l2, F64.sub(F64.mul(2.0f64, l2), 1.0f64)),
   F64.mul(l3, F64.sub(F64.mul(2.0f64, l3), 1.0f64)), F64.mul(l4, F64.sub(F64.mul(2.0f64, l4), 1.0f64)),
   F64.mul(4.0f64, F64.mul(l1, l2)), F64.mul(4.0f64, F64.mul(l2, l3)), F64.mul(4.0f64, F64.mul(l3, l1)),
   F64.mul(4.0f64, F64.mul(l1, l4)), F64.mul(4.0f64, F64.mul(l2, l4)), F64.mul(4.0f64, F64.mul(l3, l4))]

type M9 is Data:
  M9{ a: F64, b: F64, c: F64, d: F64, e: F64, f: F64, g: F64, h: F64, i: F64 }

type BE is Data:
  BE{ r: U32, c: U32, k: M9, m: F64 }

def m9z() -> M9:
  M9{0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64}

def m9_add(+x: M9, +y: M9) -> M9:
  M9{+a, +b, +c, +d, +e, +f, +g, +h, +i} = x
  M9{+a2, +b2, +c2, +d2, +e2, +f2, +g2, +h2, +i2} = y
  M9{F64.add(a, a2), F64.add(b, b2), F64.add(c, c2), F64.add(d, d2), F64.add(e, e2), F64.add(f, f2), F64.add(g, g2), F64.add(h, h2), F64.add(i, i2)}

def kab(+ga: V.Dir, +gb: V.Dir, +w: F64, +lam: F64, +mu: F64) -> M9:
  +ax = S.dx(ga)
  +ay = S.dy(ga)
  +az = S.dz(ga)
  +bx = S.dx(gb)
  +by = S.dy(gb)
  +bz = S.dz(gb)
  +d = F64.mul(mu, F64.add(F64.add(F64.mul(ax, bx), F64.mul(ay, by)), F64.mul(az, bz)))
  M9{F64.mul(w, F64.add(F64.add(F64.mul(lam, F64.mul(ax, bx)), F64.mul(mu, F64.mul(ax, bx))), d)),
    F64.mul(w, F64.add(F64.mul(lam, F64.mul(ax, by)), F64.mul(mu, F64.mul(ay, bx)))),
    F64.mul(w, F64.add(F64.mul(lam, F64.mul(ax, bz)), F64.mul(mu, F64.mul(az, bx)))),
    F64.mul(w, F64.add(F64.mul(lam, F64.mul(ay, bx)), F64.mul(mu, F64.mul(ax, by)))),
    F64.mul(w, F64.add(F64.add(F64.mul(lam, F64.mul(ay, by)), F64.mul(mu, F64.mul(ay, by))), d)),
    F64.mul(w, F64.add(F64.mul(lam, F64.mul(ay, bz)), F64.mul(mu, F64.mul(az, by)))),
    F64.mul(w, F64.add(F64.mul(lam, F64.mul(az, bx)), F64.mul(mu, F64.mul(ax, bz)))),
    F64.mul(w, F64.add(F64.mul(lam, F64.mul(az, by)), F64.mul(mu, F64.mul(ay, bz)))),
    F64.mul(w, F64.add(F64.add(F64.mul(lam, F64.mul(az, bz)), F64.mul(mu, F64.mul(az, bz))), d))}

def k_row(+ga: V.Dir, gs: List<&2, V.Dir>, +w: F64, +lam: F64, +mu: F64, ks: List<&2, M9>) -> List<&2, M9>:
  match gs:
    case []: []
    case +g <> +gt:
      match ks:
        case []: []
        case +k <> +kt: m9_add(k, kab(ga, g, w, lam, mu)) <> k_row(ga, gt, w, lam, mu, kt)

def k_rows(ga: List<&2, V.Dir>, +gs: List<&2, V.Dir>, +w: F64, +lam: F64, +mu: F64, +ks: List<&2, M9>) -> List<&2, M9>:
  match ga:
    case []: []
    case +g <> +gt: List.append(&2, M9, k_row(g, gs, w, lam, mu, B.take_u(M9, ks, 10, False{})), k_rows(gt, gs, w, lam, mu, B.drop_u(M9, ks, 10, False{})))

def m_row(+na: F64, ns: List<&2, F64>, +w: F64, ms: List<&2, F64>) -> List<&2, F64>:
  match ns:
    case []: []
    case +n <> +nt:
      match ms:
        case []: []
        case +m <> +mt: F64.add(m, F64.mul(w, F64.mul(na, n))) <> m_row(na, nt, w, mt)

def m_rows2(na: List<&2, F64>, +ns: List<&2, F64>, +w: F64, +ms: List<&2, F64>) -> List<&2, F64>:
  match na:
    case []: []
    case +a <> +at: List.append(&2, F64, m_row(a, ns, w, B.take_u(F64, ms, 10, False{})), m_rows2(at, ns, w, B.drop_u(F64, ms, 10, False{})))

def m9s(n: Nat) -> List<&2, M9>:
  match n:
    case 0n: []
    case 1n+m: m9z() <> m9s(m)

def f0s(n: Nat) -> List<&2, F64>:
  match n:
    case 0n: []
    case 1n+m: 0.0f64 <> f0s(m)

type EB is Data:
  EB{ k: List<&2, M9>, m: List<&2, F64> }

def aff_k(qs: List<&2, List<&2, F64>>, +gl: List<&2, V.Dir>, +w: F64, +lam: F64, +mu: F64, +ks: List<&2, M9>) -> List<&2, M9>:
  match qs:
    case []: ks
    case +q <> +t:
      +gs = grads(q, gl)
      aff_k(t, gl, w, lam, mu, k_rows(gs, gs, w, lam, mu, ks))

def flat_rows(rs: List<&2, List<&2, F64>>, +k: F64) -> List<&2, F64>:
  match rs:
    case []: []
    case +r <> +t: List.append(&2, F64, scale(k, r), flat_rows(t, k))

def eb_q(+g: QG, +nv: List<&2, F64>, +lam: F64, +mu: F64, +acc: EB) -> EB:
  QG{+gs, +w} = g
  EB{+ks, +ms} = acc
  EB{k_rows(gs, gs, w, lam, mu, ks), m_rows2(nv, nv, w, ms)}

def cur_eb(qs: List<&2, List<&2, F64>>, +ps: List<&2, V.Point>, +lam: F64, +mu: F64, +acc: EB) -> EB:
  match qs:
    case []: acc
    case +q <> +t: cur_eb(t, ps, lam, mu, eb_q(qg_of(ps, q), nvals(q), lam, mu, acc))

def el_ns(e: EL) -> List<&2, U32>:
  match e:
    case EL{+ns, +gl, +v}: ns
    case EC{+ns, +ps}: ns

def el_eb(e: EL, +lam: F64, +mu: F64) -> EB:
  match e:
    case EL{+ns, +gl, +v}: EB{aff_k(gq(), gl, F64.mul(0.25f64, v), lam, mu, m9s(100n)), flat_rows(mref(), F64.div(v, 420.0f64))}
    case EC{+ns, +ps}: cur_eb(wq(), ps, lam, mu, EB{m9s(100n), f0s(100n)})

def be_col(+r: U32, cs: List<&2, U32>, ks: List<&2, M9>, ms: List<&2, F64>, +acc: List<&2, BE>) -> List<&2, BE>:
  match cs:
    case []: acc
    case +c <> +ct:
      match ks:
        case []: acc
        case +k <> +kt:
          match ms:
            case []: acc
            case +m <> +mt: be_col(r, ct, kt, mt, BE{r, c, k, m} <> acc)

def be_rows(rs: List<&2, U32>, +cs: List<&2, U32>, +ks: List<&2, M9>, +ms: List<&2, F64>, +acc: List<&2, BE>) -> List<&2, BE>:
  match rs:
    case []: acc
    case +r <> +rt: be_rows(rt, cs, B.drop_u(M9, ks, 10, False{}), B.drop_u(F64, ms, 10, False{}), be_col(r, cs, B.take_u(M9, ks, 10, False{}), B.take_u(F64, ms, 10, False{}), acc))

type LM is Data:
  LM{ lam: F64, mu: F64 }

def eb_bes(+b: EB, +ns: List<&2, U32>) -> List<&2, BE>:
  EB{+ks, +ms} = b
  be_rows(ns, ns, ks, ms, [])

def el_bes_go(+c: LM, +e: EL) -> List<&2, BE>:
  LM{+lam, +mu} = c
  eb_bes(el_eb(e, lam, mu), el_ns(e))

def el_bes(c: LM, e: EL) -> List<&2, BE>:
  el_bes_go(c, e)

def be_cmp2(+x: BE, +y: BE) -> B.Sgn:
  BE{+r, +c, k, m} = x
  BE{+r2, +c2, k2, m2} = y
  B.sgn_pick(Bool.or(U32.is_lt(r, r2), Bool.and(U32.is_eq(r, r2), U32.is_lt(c, c2))), Bool.or(U32.is_lt(r2, r), Bool.and(U32.is_eq(r, r2), U32.is_lt(c2, c))))

def be_cmp(x: BE, y: BE) -> B.Sgn:
  be_cmp2(x, y)

def so_be(s: B.So<&2, BE>) -> List<&2, BE>:
  B.So{+ok, +xs} = s
  xs

def be_same(+x: BE, +y: BE) -> Bool:
  BE{+r, +c, k, m} = x
  BE{+r2, +c2, k2, m2} = y
  Bool.and(U32.is_eq(r, r2), U32.is_eq(c, c2))

def be_add(+x: BE, +y: BE) -> BE:
  BE{+r, +c, +k, +m} = x
  BE{r2, c2, +k2, +m2} = y
  BE{r, c, m9_add(k, k2), F64.add(m, m2)}

def be_r(+x: BE) -> U32:
  BE{+r, c, k, m} = x
  r

type MG is Data:
  MG{ cur: BE, out: List<&2, BE>, rows: List<&2, List<&2, BE>> }

def mg_new(nrow: Bool, +x: BE, +cur: BE, +out: List<&2, BE>, +rows: List<&2, List<&2, BE>>) -> MG:
  match nrow:
    case True{}: MG{x, cur <> out, rows}
    case False{}: MG{x, [], List.reverse(&2, BE, cur <> out) <> rows}

def mg_pick(same: Bool, +nrow: Bool, +x: BE, +cur: BE, +out: List<&2, BE>, +rows: List<&2, List<&2, BE>>) -> MG:
  match same:
    case True{}: MG{be_add(cur, x), out, rows}
    case False{}: mg_new(nrow, x, cur, out, rows)

def mg_step(+x: BE, +g: MG) -> MG:
  MG{+cur, +out, +rows} = g
  mg_pick(be_same(x, cur), U32.is_eq(be_r(x), be_r(cur)), x, cur, out, rows)

def mg_fin(+g: MG) -> List<&2, List<&2, BE>>:
  MG{+cur, +out, +rows} = g
  List.reverse(&2, List<&2, BE>, List.reverse(&2, BE, cur <> out) <> rows)

def merge_be(xs: List<&2, BE>, +g: MG) -> List<&2, List<&2, BE>>:
  match xs:
    case []: mg_fin(g)
    case +x <> +t: merge_be(t, mg_step(x, g))

def cat_be(xs: List<&2, List<&2, BE>>) -> List<&2, BE>:
  match xs:
    case []: []
    case +h <> +t: List.append(&2, BE, h, cat_be(t))

def hd_be(xs: List<&2, BE>) -> BE:
  match xs:
    case []: BE{0, 0, m9z(), 0.0f64}
    case +x <> +t: x

def tl_be(xs: List<&2, BE>) -> List<&2, BE>:
  match xs:
    case []: []
    case +x <> +t: t

def assemble(+es: List<&2, EL>, +lam: F64, +mu: F64) -> List<&2, List<&2, BE>>:
  +all = so_be(B.msort(~BE, ~be_cmp, cat_be(B.pmap_g(~EL, ~LM, ~List<&2, BE>, ~el_bes, 16, LM{lam, mu}, es))))
  merge_be(tl_be(all), MG{hd_be(all), [], []})

def dm_d(+d: B.Dm) -> Nat:
  B.Dm{dp, k} = d
  dp

def arr_dep(+n: U32) -> Nat:
  dm_d(B.dims(n))

type D2<A: Data> is Data:
  D2{ a: A, b: A }

def d2_map(~A: Data, ~C: Data, ~B: Data, ~f: C -> A -> B, +c: C, +x: D2<A>) -> D2<B>:
  D2{+a, +b} = x
  a2 b2 = f(c, a) f(c, b)
  D2{a2, b2}

def d4_map(~A: Data, ~C: Data, ~B: Data, ~f: C -> A -> B, +c: C, +x: D2<D2<A>>) -> D2<D2<B>>:
  D2{+a, +b} = x
  a2 b2 = d2_map(~A, ~C, ~B, ~f, c, a) d2_map(~A, ~C, ~B, ~f, c, b)
  D2{a2, b2}

def d8_map(~A: Data, ~C: Data, ~B: Data, ~f: C -> A -> B, +c: C, +x: D2<D2<D2<A>>>) -> D2<D2<D2<B>>>:
  D2{+a, +b} = x
  a2 b2 = d4_map(~A, ~C, ~B, ~f, c, a) d4_map(~A, ~C, ~B, ~f, c, b)
  D2{a2, b2}

def d16_map(~A: Data, ~C: Data, ~B: Data, ~f: C -> A -> B, +c: C, +x: D2<D2<D2<D2<A>>>>) -> D2<D2<D2<D2<B>>>>:
  D2{+a, +b} = x
  a2 b2 = d8_map(~A, ~C, ~B, ~f, c, a) d8_map(~A, ~C, ~B, ~f, c, b)
  D2{a2, b2}

type B4 is Data:
  B4{ a: List<&2, BE>, b: List<&2, BE>, c: List<&2, BE>, d: List<&2, BE> }

type B16 is Data:
  B16{ q0: B4, q1: B4, q2: B4, q3: B4 }

def b4z() -> B4:
  B4{[], [], [], []}

def b16z() -> B16:
  B16{b4z(), b4z(), b4z(), b4z()}

def b4_put_lo(lt: Bool, +be: BE, +q: B4) -> B4:
  match lt:
    case True{}:
      B4{+a, +b, +c, +d} = q
      B4{be <> a, b, c, d}
    case False{}:
      B4{+a, +b, +c, +d} = q
      B4{a, be <> b, c, d}

def b4_put_hi(lt: Bool, +be: BE, +q: B4) -> B4:
  match lt:
    case True{}:
      B4{+a, +b, +c, +d} = q
      B4{a, b, be <> c, d}
    case False{}:
      B4{+a, +b, +c, +d} = q
      B4{a, b, c, be <> d}

def b4_put(lt2: Bool, +r: U32, +t1: U32, +t3: U32, +be: BE, +q: B4) -> B4:
  match lt2:
    case True{}: b4_put_lo(U32.is_lt(r, t1), be, q)
    case False{}: b4_put_hi(U32.is_lt(r, t3), be, q)

def b16_put_lo(lt4: Bool, +r: U32, +s: U32, +be: BE, +b: B16) -> B16:
  match lt4:
    case True{}:
      B16{+q0, +q1, +q2, +q3} = b
      +s2 = U32.mul(s, 2)
      B16{b4_put(U32.is_lt(r, s2), r, s, U32.add(s2, s), be, q0), q1, q2, q3}
    case False{}:
      B16{+q0, +q1, +q2, +q3} = b
      +s4 = U32.mul(s, 4)
      +s6 = U32.mul(s, 6)
      B16{q0, b4_put(U32.is_lt(r, s6), r, U32.add(s4, s), U32.add(s6, s), be, q1), q2, q3}

def b16_put_hi(lt12: Bool, +r: U32, +s: U32, +be: BE, +b: B16) -> B16:
  match lt12:
    case True{}:
      B16{+q0, +q1, +q2, +q3} = b
      +s8 = U32.mul(s, 8)
      +s10 = U32.mul(s, 10)
      B16{q0, q1, b4_put(U32.is_lt(r, s10), r, U32.add(s8, s), U32.add(s10, s), be, q2), q3}
    case False{}:
      B16{+q0, +q1, +q2, +q3} = b
      +s12 = U32.mul(s, 12)
      +s14 = U32.mul(s, 14)
      B16{q0, q1, q2, b4_put(U32.is_lt(r, s14), r, U32.add(s12, s), U32.add(s14, s), be, q3)}

def b16_put(lt8: Bool, +r: U32, +s: U32, +be: BE, +b: B16) -> B16:
  match lt8:
    case True{}: b16_put_lo(U32.is_lt(r, U32.mul(s, 4)), r, s, be, b)
    case False{}: b16_put_hi(U32.is_lt(r, U32.mul(s, 12)), r, s, be, b)

def b16_add_bes(xs: List<&2, BE>, +s: U32, +acc: B16) -> B16:
  match xs:
    case []: acc
    case +be <> +t:
      +r = be_r(be)
      b16_add_bes(t, s, b16_put(U32.is_lt(r, U32.mul(s, 8)), r, s, be, acc))

def b4_get(+q: B4, +j: U32) -> List<&2, BE>:
  B4{+a, +b, +c, +d} = q
  Bool.pick(List<&2, BE>, U32.is_eq(j, 0), a, Bool.pick(List<&2, BE>, U32.is_eq(j, 1), b, Bool.pick(List<&2, BE>, U32.is_eq(j, 2), c, d)))

def b16_get(+x: B16, +idx: U32) -> List<&2, BE>:
  B16{+q0, +q1, +q2, +q3} = x
  +hi = U32.div(idx, 4)
  +lo = U32.mod(idx, 4)
  +q = Bool.pick(B4, U32.is_eq(hi, 0), q0, Bool.pick(B4, U32.is_eq(hi, 1), q1, Bool.pick(B4, U32.is_eq(hi, 2), q2, q3)))
  b4_get(q, lo)

def b16_to_ls(+x: B16) -> List<&2, List<&2, BE>>:
  B16{+q0, +q1, +q2, +q3} = x
  B4{+a0, +b0, +c0, +d0} = q0
  B4{+a1, +b1, +c1, +d1} = q1
  B4{+a2, +b2, +c2, +d2} = q2
  B4{+a3, +b3, +c3, +d3} = q3
  [a0, b0, c0, d0, a1, b1, c1, d1, a2, b2, c2, d2, a3, b3, c3, d3]

def ls_be_nth(xs: List<&2, List<&2, BE>>, +i: Nat) -> List<&2, BE>:
  match xs:
    case []: []
    case +h <> +t:
      match i:
        case 0n: h
        case 1n+j: ls_be_nth(t, j)

type AC is Data:
  AC{ lam: F64, mu: F64, s: U32 }

def asm_el_go(es: List<&2, EL>, +lam: F64, +mu: F64, +s: U32, +acc: B16) -> B16:
  match es:
    case []: acc
    case +e <> +t: asm_el_go(t, lam, mu, s, b16_add_bes(el_bes_go(LM{lam, mu}, e), s, acc))

def asm_el_chunk(c: AC, es: List<&2, EL>) -> List<&2, List<&2, BE>>:
  AC{+lam, +mu, +s} = c
  b16_to_ls(asm_el_go(es, lam, mu, s, b16z()))

def el_sp2(+xs: List<&2, EL>, +n: U32) -> D2<List<&2, EL>>:
  +h = U32.shr(n)
  +z = U32.is_eq(h, 0)
  D2{B.take_u(EL, xs, h, z), B.drop_u(EL, xs, h, z)}

def el_sp4(+xs: List<&2, EL>, +n: U32) -> D2<D2<List<&2, EL>>>:
  +h = U32.shr(n)
  +z = U32.is_eq(h, 0)
  D2{el_sp2(B.take_u(EL, xs, h, z), h), el_sp2(B.drop_u(EL, xs, h, z), U32.sub(n, h))}

def el_sp8(+xs: List<&2, EL>, +n: U32) -> D2<D2<D2<List<&2, EL>>>>:
  +h = U32.shr(n)
  +z = U32.is_eq(h, 0)
  D2{el_sp4(B.take_u(EL, xs, h, z), h), el_sp4(B.drop_u(EL, xs, h, z), U32.sub(n, h))}

def el_sp16(+xs: List<&2, EL>, +n: U32) -> D2<D2<D2<D2<List<&2, EL>>>>>:
  +h = U32.shr(n)
  +z = U32.is_eq(h, 0)
  D2{el_sp8(B.take_u(EL, xs, h, z), h), el_sp8(B.drop_u(EL, xs, h, z), U32.sub(n, h))}

def d2_b16_col(+x: D2<List<&2, List<&2, BE>>>, +bn: Nat, +acc: List<&2, List<&2, BE>>) -> List<&2, List<&2, BE>>:
  D2{+l, +r} = x
  ls_be_nth(r, bn) <> ls_be_nth(l, bn) <> acc

def d4_b16_col(+x: D2<D2<List<&2, List<&2, BE>>>>, +bn: Nat, +acc: List<&2, List<&2, BE>>) -> List<&2, List<&2, BE>>:
  D2{+l, +r} = x
  d2_b16_col(r, bn, d2_b16_col(l, bn, acc))

def d8_b16_col(+x: D2<D2<D2<List<&2, List<&2, BE>>>>>, +bn: Nat, +acc: List<&2, List<&2, BE>>) -> List<&2, List<&2, BE>>:
  D2{+l, +r} = x
  d4_b16_col(r, bn, d4_b16_col(l, bn, acc))

def d16_b16_col(+x: D2<D2<D2<D2<List<&2, List<&2, BE>>>>>>, +bn: Nat, +acc: List<&2, List<&2, BE>>) -> List<&2, List<&2, BE>>:
  D2{+l, +r} = x
  d8_b16_col(r, bn, d8_b16_col(l, bn, acc))

type RB is Data:
  RB{ lo: U32, len: U32, ls: List<&2, List<&2, BE>> }

def rb_mk(+b: U32, +s: U32, +nn: U32, +xs: D2<D2<D2<D2<List<&2, List<&2, BE>>>>>>, +tail: List<&2, List<&2, BE>>) -> RB:
  +lo = U32.mul(b, s)
  +hi0 = U32.add(lo, s)
  +hi = Bool.pick(U32, U32.is_lt(hi0, nn), hi0, nn)
  +len = Bool.pick(U32, U32.is_lt(lo, hi), U32.sub(hi, lo), 0)
  RB{lo, len, d16_b16_col(xs, U32.to_nat(b), tail)}

def rb_t2(+b0: U32, +s: U32, +nn: U32, +xs: D2<D2<D2<D2<List<&2, List<&2, BE>>>>>>) -> D2<RB>:
  +e = {[] : List<&2, List<&2, BE>>}
  D2{rb_mk(b0, s, nn, xs, e), rb_mk(U32.add(b0, 1), s, nn, xs, e)}

def rb_t4(+b0: U32, +s: U32, +nn: U32, +xs: D2<D2<D2<D2<List<&2, List<&2, BE>>>>>>) -> D2<D2<RB>>:
  D2{rb_t2(b0, s, nn, xs), rb_t2(U32.add(b0, 2), s, nn, xs)}

def rb_t8(+b0: U32, +s: U32, +nn: U32, +xs: D2<D2<D2<D2<List<&2, List<&2, BE>>>>>>) -> D2<D2<D2<RB>>>:
  D2{rb_t4(b0, s, nn, xs), rb_t4(U32.add(b0, 4), s, nn, xs)}

def rb_tree(+s: U32, +nn: U32, +xs: D2<D2<D2<D2<List<&2, List<&2, BE>>>>>>) -> D2<D2<D2<D2<RB>>>>:
  D2{rb_t8(0, s, nn, xs), rb_t8(8, s, nn, xs)}

def be_col_cmp2(+x: BE, +y: BE) -> B.Sgn:
  BE{r, +c, k, m} = x
  BE{r2, +c2, k2, m2} = y
  B.sgn_pick(U32.is_lt(c, c2), U32.is_lt(c2, c))

def be_col_cmp(x: BE, y: BE) -> B.Sgn:
  be_col_cmp2(x, y)

type MR is Data:
  MR{ cur: BE, out: List<&2, BE> }

def mr_step(same: Bool, +x: BE, +cur: BE, +out: List<&2, BE>) -> MR:
  match same:
    case True{}: MR{be_add(cur, x), out}
    case False{}: MR{x, cur <> out}

def merge_row_go(xs: List<&2, BE>, +g: MR) -> List<&2, BE>:
  match xs:
    case []:
      MR{+cur, +out} = g
      List.reverse(&2, BE, cur <> out)
    case +x <> +t:
      MR{+cur, +out} = g
      merge_row_go(t, mr_step(be_same(x, cur), x, cur, out))

def sort_merge_row(+raw: List<&2, BE>) -> List<&2, BE>:
  +nu = B.ulen(BE, raw)
  +s = so_be(B.ms_seq(~BE, ~be_col_cmp, 40n, U32.is_lt(nu, 2), nu, raw))
  merge_row_go(tl_be(s), MR{hd_be(s), []})

def rb_put_one(g: Array<List<&2, BE>> & List<&2, BE>, +idx: U32, +be: BE) -> Array<List<&2, BE>>:
  (arr, cur) = g
  Array.set(List<&2, BE>, arr, idx, be <> cur)

def rb_put_list(xs: List<&2, BE>, +lo: U32, arr: Array<List<&2, BE>>) -> Array<List<&2, BE>>:
  match xs:
    case []: arr
    case +be <> +t:
      +idx = U32.sub(be_r(be), lo)
      rb_put_list(t, lo, rb_put_one(Array.get(List<&2, BE>, arr, idx), idx, be))

def rb_put_lists(ls: List<&2, List<&2, BE>>, +lo: U32, arr: Array<List<&2, BE>>) -> Array<List<&2, BE>>:
  match ls:
    case []: arr
    case +xs <> +t: rb_put_lists(t, lo, rb_put_list(xs, lo, arr))

def rb_emit_one(g: Array<List<&2, BE>> & List<&2, BE>, +acc: List<&2, List<&2, BE>>) -> Array<List<&2, BE>> & List<&2, List<&2, BE>>:
  (arr, raw) = g
  match raw:
    case []: (arr, acc)
    case +h <> +t: (arr, sort_merge_row(h <> t) <> acc)

def rb_emit_go(rem: Nat, +j: U32, st: Array<List<&2, BE>> & List<&2, List<&2, BE>>) -> Array<List<&2, BE>> & List<&2, List<&2, BE>>:
  match rem:
    case 0n: st
    case 1n+k:
      (arr, +acc) = st
      +p = U32.sub(j, 1)
      rb_emit_go(k, p, rb_emit_one(Array.get(List<&2, BE>, arr, p), acc))

def rb_emit_fin(g: Array<List<&2, BE>> & List<&2, List<&2, BE>>) -> List<&2, List<&2, BE>>:
  (arr, rows) = g
  rows

def rb_solve_nz(zero: Bool, +lo: U32, +len: U32, +ls: List<&2, List<&2, BE>>) -> List<&2, List<&2, BE>>:
  match zero:
    case True{}: []
    case False{}:
      arr0 = Array.new(List<&2, BE>, arr_dep(len), [])
      arr1 = rb_put_lists(ls, lo, arr0)
      rb_emit_fin(rb_emit_go(U32.to_nat(len), len, (arr1, [])))

def rb_solve(u: U32, b: RB) -> List<&2, List<&2, BE>>:
  RB{+lo, +len, +ls} = b
  rb_solve_nz(U32.is_eq(len, 0), lo, len, ls)

def d2_cat_r(+x: D2<List<&2, List<&2, BE>>>, +acc: List<&2, List<&2, BE>>) -> List<&2, List<&2, BE>>:
  D2{+a, +b} = x
  List.append(&2, List<&2, BE>, a, List.append(&2, List<&2, BE>, b, acc))

def d4_cat_r(+x: D2<D2<List<&2, List<&2, BE>>>>, +acc: List<&2, List<&2, BE>>) -> List<&2, List<&2, BE>>:
  D2{+a, +b} = x
  d2_cat_r(a, d2_cat_r(b, acc))

def d8_cat_r(+x: D2<D2<D2<List<&2, List<&2, BE>>>>>, +acc: List<&2, List<&2, BE>>) -> List<&2, List<&2, BE>>:
  D2{+a, +b} = x
  d4_cat_r(a, d4_cat_r(b, acc))

def d16_cat_r(+x: D2<D2<D2<D2<List<&2, List<&2, BE>>>>>>, +acc: List<&2, List<&2, BE>>) -> List<&2, List<&2, BE>>:
  D2{+a, +b} = x
  d8_cat_r(a, d8_cat_r(b, acc))

def assemble_n_go(small: Bool, +nn: U32, +es: List<&2, EL>, +n_el: U32, +lam: F64, +mu: F64) -> List<&2, List<&2, BE>>:
  match small:
    case True{}: assemble(es, lam, mu)
    case False{}:
      +s = U32.div(U32.add(nn, 15), 16)
      +b16s = d16_map(~List<&2, EL>, ~AC, ~List<&2, List<&2, BE>>, ~asm_el_chunk, AC{lam, mu, s}, el_sp16(es, n_el))
      d16_cat_r(d16_map(~RB, ~U32, ~List<&2, List<&2, BE>>, ~rb_solve, 0, rb_tree(s, nn, b16s)), [])

def assemble_n(+nn: U32, +es: List<&2, EL>, +lam: F64, +mu: F64) -> List<&2, List<&2, BE>>:
  +n_el = B.ulen(EL, es)
  assemble_n_go(Bool.or(U32.is_lt(nn, 16), U32.is_lt(n_el, 32)), nn, es, n_el, lam, mu)

type SX is Data:
  SX{ x: B.Tb<&2, V.Dir>, ks: F64, ms: F64 }

def m9_mv(+k: M9, +u: V.Dir) -> V.Dir:
  M9{+a, +b, +c, +d, +e, +f, +g, +h, +i} = k
  +x = S.dx(u)
  +y = S.dy(u)
  +z = S.dz(u)
  S.dr(F64.add(F64.add(F64.mul(a, x), F64.mul(b, y)), F64.mul(c, z)), F64.add(F64.add(F64.mul(d, x), F64.mul(e, y)), F64.mul(f, z)),
    F64.add(F64.add(F64.mul(g, x), F64.mul(h, y)), F64.mul(i, z)))

def row_mv(row: List<&2, BE>, +x: B.Tb<&2, V.Dir>, +ks: F64, +ms: F64, +acc: V.Dir) -> V.Dir:
  match row:
    case []: acc
    case +be <> +t:
      BE{r, +c, +k, +m} = be
      +u = B.tb_get(V.Dir, x, c)
      row_mv(t, x, ks, ms, S.dadd(S.dadd(acc, ks, m9_mv(k, u)), F64.mul(ms, m), u))

def row_f(s: SX, row: List<&2, BE>) -> V.Dir:
  SX{+x, +ks, +ms} = s
  row_mv(row, x, ks, ms, S.dr(0.0f64, 0.0f64, 0.0f64))

def trip(xs: List<&2, F64>) -> List<&2, V.Dir>:
  match xs:
    case []: []
    case +a <> +t1:
      match t1:
        case []: []
        case +b <> +t2:
          match t2:
            case []: []
            case +c <> +t3: S.dr(a, b, c) <> trip(t3)

def spmv(+rows: List<&2, List<&2, BE>>, +ks: F64, +ms: F64, +xs: List<&2, F64>) -> List<&2, F64>:
  flat(B.pmap_g(~List<&2, BE>, ~SX, ~V.Dir, ~row_f, 64, SX{B.tb_of(V.Dir, trip(xs), S.dr(0.0f64, 0.0f64, 0.0f64)), ks, ms}, rows))

def be_is_diag(be: BE) -> Bool:
  BE{+rr, +c, k, m} = be
  U32.is_eq(c, rr)

def be_diag_val(be: BE, +ks: F64, +ms: F64) -> V.Dir:
  BE{rr, c, +k, +m} = be
  M9{+a, b, c2, d, +e, f, g, h, +i} = k
  S.dr(F64.add(F64.mul(ks, a), F64.mul(ms, m)), F64.add(F64.mul(ks, e), F64.mul(ms, m)), F64.add(F64.mul(ks, i), F64.mul(ms, m)))

def row_dg_zz(row: List<&2, BE>, done: Bool, +acc: V.Dir, +ks: F64, +ms: F64) -> V.Dir:
  match row:
    case []: acc
    case +be <> +t:
      match done:
        case True{}: acc
        case False{}:
          +hit = be_is_diag(be)
          row_dg_zz(t, hit, Bool.pick(V.Dir, hit, be_diag_val(be, ks, ms), acc), ks, ms)

def row_dg(row: List<&2, BE>, +ks: F64, +ms: F64) -> V.Dir:
  row_dg_zz(row, False{}, S.dr(0.0f64, 0.0f64, 0.0f64), ks, ms)

def diag_rows(rs: List<&2, List<&2, BE>>, +ks: F64, +ms: F64) -> List<&2, V.Dir>:
  match rs:
    case []: []
    case +r <> +t: row_dg(r, ks, ms) <> diag_rows(t, ks, ms)

type BV is Data:
  BV{ x: B.Tb<&2, List<&2, V.Dir>>, ks: F64, ms: F64 }

def mv9(+a: F64, +b: F64, +c: F64, +d: F64, +e: F64, +f: F64, +g: F64, +h: F64, +i: F64, +km: F64, us: List<&2, V.Dir>,
    acc: List<&2, V.Dir>) -> List<&2, V.Dir>:
  match us:
    case []: []
    case +u <> +ut:
      match acc:
        case []: []
        case +w <> +at:
          +x = S.dx(u)
          +y = S.dy(u)
          +z = S.dz(u)
          S.dr(F64.add(S.dx(w), F64.add(F64.add(F64.mul(F64.add(a, km), x), F64.mul(b, y)), F64.mul(c, z))),
            F64.add(S.dy(w), F64.add(F64.add(F64.mul(d, x), F64.mul(F64.add(e, km), y)), F64.mul(f, z))),
            F64.add(S.dz(w), F64.add(F64.add(F64.mul(g, x), F64.mul(h, y)), F64.mul(F64.add(i, km), z)))) <> mv9(a, b, c, d, e, f, g, h, i, km, ut, at)

def mvm(+km: F64, us: List<&2, V.Dir>, acc: List<&2, V.Dir>) -> List<&2, V.Dir>:
  match us:
    case []: []
    case +u <> +ut:
      match acc:
        case []: []
        case +w <> +at: S.dr(F64.add(S.dx(w), F64.mul(km, S.dx(u))), F64.add(S.dy(w), F64.mul(km, S.dy(u))), F64.add(S.dz(w), F64.mul(km, S.dz(u)))) <> mvm(km, ut, at)

def nb_mv(stiff: Bool, +k: M9, +ks: F64, +km: F64, +us: List<&2, V.Dir>, +acc: List<&2, V.Dir>) -> List<&2, V.Dir>:
  match stiff:
    case False{}: mvm(km, us, acc)
    case True{}:
      M9{+a, +b, +c, +d, +e, +f, +g, +h, +i} = k
      mv9(F64.mul(ks, a), F64.mul(ks, b), F64.mul(ks, c), F64.mul(ks, d), F64.mul(ks, e), F64.mul(ks, f), F64.mul(ks, g), F64.mul(ks, h),
        F64.mul(ks, i), km, us, acc)

def m9_sc(+s: F64, +x: M9) -> M9:
  M9{+a, +b, +c, +d, +e, +f, +g, +h, +i} = x
  M9{F64.mul(s, a), F64.mul(s, b), F64.mul(s, c), F64.mul(s, d), F64.mul(s, e), F64.mul(s, f), F64.mul(s, g), F64.mul(s, h), F64.mul(s, i)}

def brow_mv(row: List<&2, BE>, +x: B.Tb<&2, List<&2, V.Dir>>, +ks: F64, +ms: F64, +acc: List<&2, V.Dir>) -> List<&2, V.Dir>:
  match row:
    case []: acc
    case +be <> +t:
      BE{r, +c, +k, +m} = be
      brow_mv(t, x, ks, ms, nb_mv(Bool.not(F64.is_eq(ks, 0.0f64)), k, ks, F64.mul(ms, m), B.tb_get(List<&2, V.Dir>, x, c), acc))

def zcols(n: Nat) -> List<&2, V.Dir>:
  match n:
    case 0n: []
    case 1n+(+m): S.dr(0.0f64, 0.0f64, 0.0f64) <> zcols(m)

def brow_f(s: BV, row: List<&2, BE>) -> List<&2, V.Dir>:
  BV{+x, +ks, +ms} = s
  brow_mv(row, x, ks, ms, zcols(List.length(&2, V.Dir, B.tb_get(List<&2, V.Dir>, x, 0))))

def bspmv(+rows: List<&2, List<&2, BE>>, +ks: F64, +ms: F64, +xs: List<&2, List<&2, V.Dir>>) -> List<&2, List<&2, V.Dir>>:
  B.pmap_g(~List<&2, BE>, ~BV, ~List<&2, V.Dir>, ~brow_f, 64, BV{B.tb_of(List<&2, V.Dir>, xs, []), ks, ms}, rows)

def gu9(gs: List<&2, V.Dir>, us: List<&2, V.Dir>, +h: M9) -> M9:
  match gs:
    case []: h
    case +g <> +gt:
      match us:
        case []: h
        case +u <> +ut:
          gu9(gt, ut, m9_add(h, M9{F64.mul(S.dx(g), S.dx(u)), F64.mul(S.dx(g), S.dy(u)), F64.mul(S.dx(g), S.dz(u)), F64.mul(S.dy(g), S.dx(u)),
            F64.mul(S.dy(g), S.dy(u)), F64.mul(S.dy(g), S.dz(u)), F64.mul(S.dz(g), S.dx(u)), F64.mul(S.dz(g), S.dy(u)), F64.mul(S.dz(g), S.dz(u))}))

def sig9(+h: M9, +lam: F64, +mu: F64) -> M9:
  M9{+a, +b, +c, +d, +e, +f, +g, +hh, +i} = h
  +tr = F64.mul(lam, F64.add(F64.add(a, e), i))
  +sxy = F64.mul(mu, F64.add(b, d))
  +sxz = F64.mul(mu, F64.add(c, g))
  +syz = F64.mul(mu, F64.add(f, hh))
  M9{F64.add(tr, F64.mul(F64.mul(2.0f64, mu), a)), sxy, sxz, sxy, F64.add(tr, F64.mul(F64.mul(2.0f64, mu), e)), syz, sxz, syz,
    F64.add(tr, F64.mul(F64.mul(2.0f64, mu), i))}

def gsg(+ga: V.Dir, +s: M9, +gb: V.Dir) -> F64:
  S.dot(ga, m9_mv(s, gb))

def kg_row(+ga: V.Dir, gs: List<&2, V.Dir>, +s: M9, +w: F64, acc: List<&2, F64>) -> List<&2, F64>:
  match gs:
    case []: []
    case +g <> +gt:
      match acc:
        case []: []
        case +x <> +at: F64.add(x, F64.mul(w, gsg(ga, s, g))) <> kg_row(ga, gt, s, w, at)

def kg_rows(ga: List<&2, V.Dir>, +gs: List<&2, V.Dir>, +s: M9, +w: F64, +acc: List<&2, F64>) -> List<&2, F64>:
  match ga:
    case []: []
    case +g <> +gt: List.append(&2, F64, kg_row(g, gs, s, w, B.take_u(F64, acc, 10, False{})), kg_rows(gt, gs, s, w, B.drop_u(F64, acc, 10, False{})))

type PS is Data:
  PS{ u: B.Tb<&2, F64>, lam: F64, mu: F64, w2: F64, d: V.Dir }

def nodal(+u: B.Tb<&2, F64>, ns: List<&2, U32>) -> List<&2, V.Dir>:
  match ns:
    case []: []
    case +n <> +t:
      +k = U32.mul(n, 3)
      S.dr(B.tb_get(F64, u, k), B.tb_get(F64, u, U32.add(k, 1)), B.tb_get(F64, u, U32.add(k, 2))) <> nodal(u, t)

def kg_aff(qs: List<&2, List<&2, F64>>, +gl: List<&2, V.Dir>, +v: F64, +us: List<&2, V.Dir>, +lam: F64, +mu: F64, +acc: List<&2, F64>) -> List<&2, F64>:
  match qs:
    case []: acc
    case +q <> +t:
      +gs = grads(q, gl)
      kg_aff(t, gl, v, us, lam, mu, kg_rows(gs, gs, sig9(gu9(gs, us, m9z()), lam, mu), F64.mul(v, L.nth_f64(q, 4n)), acc))

def kg_cq(+g: QG, +us: List<&2, V.Dir>, +lam: F64, +mu: F64, +acc: List<&2, F64>) -> List<&2, F64>:
  QG{+gs, +w} = g
  kg_rows(gs, gs, sig9(gu9(gs, us, m9z()), lam, mu), w, acc)

def kg_cur(qs: List<&2, List<&2, F64>>, +ps: List<&2, V.Point>, +us: List<&2, V.Dir>, +lam: F64, +mu: F64, +acc: List<&2, F64>) -> List<&2, F64>:
  match qs:
    case []: acc
    case +q <> +t: kg_cur(t, ps, us, lam, mu, kg_cq(qg_of(ps, q), us, lam, mu, acc))

def ms_cq(+g: QG, +nv: List<&2, F64>, +acc: List<&2, F64>) -> List<&2, F64>:
  QG{gs, +w} = g
  m_rows2(nv, nv, w, acc)

def ms_cur(qs: List<&2, List<&2, F64>>, +ps: List<&2, V.Point>, +acc: List<&2, F64>) -> List<&2, F64>:
  match qs:
    case []: acc
    case +q <> +t: ms_cur(t, ps, ms_cq(qg_of(ps, q), nvals(q), acc))

def perp9(+d: V.Dir) -> M9:
  +x = S.dx(d)
  +y = S.dy(d)
  +z = S.dz(d)
  M9{F64.sub(1.0f64, F64.mul(x, x)), F64.neg(F64.mul(x, y)), F64.neg(F64.mul(x, z)), F64.neg(F64.mul(y, x)), F64.sub(1.0f64, F64.mul(y, y)),
    F64.neg(F64.mul(y, z)), F64.neg(F64.mul(z, x)), F64.neg(F64.mul(z, y)), F64.sub(1.0f64, F64.mul(z, z))}

def eye9(+s: F64) -> M9:
  M9{s, 0.0f64, 0.0f64, 0.0f64, s, 0.0f64, 0.0f64, 0.0f64, s}

def pre9(ss: List<&2, F64>, ms: List<&2, F64>, +p: M9, +w2: F64) -> List<&2, M9>:
  match ss:
    case []: []
    case +s <> +st:
      match ms:
        case []: []
        case +m <> +mt: m9_add(eye9(s), m9_sc(F64.neg(F64.mul(w2, m)), p)) <> pre9(st, mt, p, w2)

def pre_eb(e: EL, +u: B.Tb<&2, F64>, +lam: F64, +mu: F64, +rho: F64) -> EB:
  match e:
    case EL{+ns, +gl, +v}: EB{m9s(0n), List.append(&2, F64, kg_aff(wq(), gl, v, nodal(u, ns), lam, mu, f0s(100n)), scale(rho, flat_rows(mref(), F64.div(v, 420.0f64))))}
    case EC{+ns, +ps}: EB{m9s(0n), List.append(&2, F64, kg_cur(wq(), ps, nodal(u, ns), lam, mu, f0s(100n)), scale(rho, ms_cur(wq(), ps, f0s(100n))))}

type PR is Data:
  PR{ u: B.Tb<&2, F64>, lam: F64, mu: F64, rho: F64, w2: F64, d: V.Dir }

def pre_bes(+b: EB, +ns: List<&2, U32>, +d: V.Dir, +w2: F64) -> List<&2, BE>:
  EB{k0, +sm} = b
  be_rows(ns, ns, pre9(B.take_u(F64, sm, 100, False{}), B.drop_u(F64, sm, 100, False{}), perp9(d), w2), f0s(100n), [])

def pre_go(+c: PR, +e: EL) -> List<&2, BE>:
  PR{+u, +lam, +mu, +rho, +w2, +d} = c
  pre_bes(pre_eb(e, u, lam, mu, rho), el_ns(e), d, w2)

def pre_f(c: PR, e: EL) -> List<&2, BE>:
  pre_go(c, e)

def rows_be(rs: List<&2, List<&2, BE>>) -> List<&2, BE>:
  match rs:
    case []: []
    case +r <> +t: List.append(&2, BE, r, rows_be(t))

type PRC is Data:
  PRC{ pr: PR, s: U32 }

def pre_el_go(es: List<&2, EL>, +pr: PR, +s: U32, +acc: B16) -> B16:
  match es:
    case []: acc
    case +e <> +t: pre_el_go(t, pr, s, b16_add_bes(pre_go(pr, e), s, acc))

def pre_el_chunk(c: PRC, es: List<&2, EL>) -> List<&2, List<&2, BE>>:
  PRC{+pr, +s} = c
  b16_to_ls(pre_el_go(es, pr, s, b16z()))

def rows_b16_go(rs: List<&2, List<&2, BE>>, +s: U32, +acc: B16) -> B16:
  match rs:
    case []: acc
    case +r <> +t: rows_b16_go(t, s, b16_add_bes(r, s, acc))

def rb_mk_pre(+b: U32, +s: U32, +nn: U32, +xs: D2<D2<D2<D2<List<&2, List<&2, BE>>>>>>, +rb0: B16) -> RB:
  rb_mk(b, s, nn, xs, [b16_get(rb0, b)])

def rb_p2(+b0: U32, +s: U32, +nn: U32, +xs: D2<D2<D2<D2<List<&2, List<&2, BE>>>>>>, +rb0: B16) -> D2<RB>:
  D2{rb_mk_pre(b0, s, nn, xs, rb0), rb_mk_pre(U32.add(b0, 1), s, nn, xs, rb0)}

def rb_p4(+b0: U32, +s: U32, +nn: U32, +xs: D2<D2<D2<D2<List<&2, List<&2, BE>>>>>>, +rb0: B16) -> D2<D2<RB>>:
  D2{rb_p2(b0, s, nn, xs, rb0), rb_p2(U32.add(b0, 2), s, nn, xs, rb0)}

def rb_p8(+b0: U32, +s: U32, +nn: U32, +xs: D2<D2<D2<D2<List<&2, List<&2, BE>>>>>>, +rb0: B16) -> D2<D2<D2<RB>>>:
  D2{rb_p4(b0, s, nn, xs, rb0), rb_p4(U32.add(b0, 4), s, nn, xs, rb0)}

def rb_tree_pre(+s: U32, +nn: U32, +xs: D2<D2<D2<D2<List<&2, List<&2, BE>>>>>>, +rb0: B16) -> D2<D2<D2<D2<RB>>>>:
  D2{rb_p8(0, s, nn, xs, rb0), rb_p8(8, s, nn, xs, rb0)}

def pre_merge_run(+s: U32, +nn: U32, +rows: List<&2, List<&2, BE>>, +es: List<&2, EL>, +n_el: U32, +pr: PR) -> List<&2, List<&2, BE>>:
  d16_cat_r(d16_map(~RB, ~U32, ~List<&2, List<&2, BE>>, ~rb_solve, 0,
    rb_tree_pre(s, nn, d16_map(~List<&2, EL>, ~PRC, ~List<&2, List<&2, BE>>, ~pre_el_chunk, PRC{pr, s}, el_sp16(es, n_el)), rows_b16_go(rows, s, b16z()))), [])

def pre_merge_go(small: Bool, +nn: U32, +rows: List<&2, List<&2, BE>>, +es: List<&2, EL>, +n_el: U32, +pr: PR) -> List<&2, List<&2, BE>>:
  match small:
    case True{}:
      +extra = cat_be(B.pmap_g(~EL, ~PR, ~List<&2, BE>, ~pre_f, 16, pr, es))
      +all = so_be(B.msort(~BE, ~be_cmp, List.append(&2, BE, rows_be(rows), extra)))
      merge_be(tl_be(all), MG{hd_be(all), [], []})
    case False{}: pre_merge_run(U32.div(U32.add(nn, 15), 16), nn, rows, es, n_el, pr)

def pre_merge(+nn: U32, +rows: List<&2, List<&2, BE>>, +es: List<&2, EL>, +n_el: U32, +pr: PR) -> List<&2, List<&2, BE>>:
  pre_merge_go(Bool.or(U32.is_lt(nn, 16), U32.is_lt(n_el, 32)), nn, rows, es, n_el, pr)

def prestress(+fm: FM, +es: List<&2, EL>, +u: List<&2, F64>, +e: F64, +nu: F64, +w: F64, +d: V.Dir) -> FM:
  FM{+nn, +rows, +rho, +sg} = fm
  +lam = F64.div(F64.mul(e, nu), F64.mul(F64.add(1.0f64, nu), F64.sub(1.0f64, F64.mul(2.0f64, nu))))
  +mu = F64.div(e, F64.mul(2.0f64, F64.add(1.0f64, nu)))
  FM{nn, pre_merge(nn, rows, es, B.ulen(EL, es), PR{B.tb_of(F64, u, 0.0f64), lam, mu, rho, F64.mul(w, w), d}), rho, sg}

def apply_op_go(mass: Bool, +rows: List<&2, List<&2, BE>>, +rho: F64, +sg: F64, +xs: List<&2, F64>) -> List<&2, F64>:
  match mass:
    case True{}: spmv(rows, 0.0f64, rho, xs)
    case False{}: spmv(rows, 1.0f64, F64.mul(sg, rho), xs)

def apply_op(+fm: FM, +mass: Bool, +xs: List<&2, F64>) -> List<&2, F64>:
  FM{+nn, +rows, +rho, +sg} = fm
  apply_op_go(mass, rows, rho, sg, xs)
def k_diag(+fm: FM) -> List<&2, F64>:
  FM{+nn, +rows, +rho, +sg} = fm
  flat(diag_rows(rows, 1.0f64, F64.mul(sg, rho)))
def fm_of(+nn: U32, +es: List<&2, EL>, +e: F64, +nu: F64, +rho: F64) -> FM:
  +lam = F64.div(F64.mul(e, nu), F64.mul(F64.add(1.0f64, nu), F64.sub(1.0f64, F64.mul(2.0f64, nu))))
  +mu = F64.div(e, F64.mul(2.0f64, F64.add(1.0f64, nu)))
  FM{nn, assemble_n(nn, es, lam, mu), rho, 0.0f64}

def fm_sig(+fm: FM, +sg: F64) -> FM:
  FM{+nn, +rows, +rho, s0} = fm
  FM{nn, rows, rho, sg}

def el_of(+ns: List<&2, U32>, +p: List<&2, V.Point>) -> EL:
  +p0 = L.nth_p(p, 0n)
  +d1 = S.psub(L.nth_p(p, 1n), p0)
  +d2 = S.psub(L.nth_p(p, 2n), p0)
  +d3 = S.psub(L.nth_p(p, 3n), p0)
  +det = S.dot(d1, S.cross(d2, d3))
  +g2 = S.dscale(F64.div(1.0f64, det), S.cross(d2, d3))
  +g3 = S.dscale(F64.div(1.0f64, det), S.cross(d3, d1))
  +g4 = S.dscale(F64.div(1.0f64, det), S.cross(d1, d2))
  +g1 = S.dscale(F64.neg(1.0f64), S.dadd(S.dadd(g2, 1.0f64, g3), 1.0f64, g4))
  EL{ns, [g1, g2, g3, g4], F64.div(F64.abs(det), 6.0f64)}

def dot_l(xs: List<&2, F64>, ys: List<&2, F64>, +acc: F64) -> F64:
  match xs:
    case []: acc
    case +x <> +xt:
      match ys:
        case []: acc
        case +y <> +yt: dot_l(xt, yt, F64.add(acc, F64.mul(x, y)))

def axpy(+a: F64, xs: List<&2, F64>, ys: List<&2, F64>) -> List<&2, F64>:
  match xs:
    case []: ys
    case +x <> +xt:
      match ys:
        case []: []
        case +y <> +yt: F64.add(y, F64.mul(a, x)) <> axpy(a, xt, yt)

def hadam(xs: List<&2, F64>, ys: List<&2, F64>) -> List<&2, F64>:
  match xs:
    case []: []
    case +x <> +xt:
      match ys:
        case []: []
        case +y <> +yt: F64.mul(x, y) <> hadam(xt, yt)

def inv_d(+mask: List<&2, F64>, ds: List<&2, F64>) -> List<&2, F64>:
  match ds:
    case []: []
    case +d <> +t: F64.div(1.0f64, d) <> inv_d(mask, t)

def precond(+fm: FM, +mask: List<&2, F64>) -> List<&2, F64>:
  hadam(mask, inv_d(mask, k_diag(fm)))

def ncmp2(+a: Nat, +b: Nat) -> B.Sgn:
  B.sgn_pick(Nat.is_lt(a, b), Nat.is_lt(b, a))

def ncmp(a: Nat, b: Nat) -> B.Sgn:
  ncmp2(a, b)

def uniq(xs: List<&2, Nat>, +prev: Nat, +first: Bool) -> List<&2, Nat>:
  match xs:
    case []: []
    case +h <> +t:
      +r = uniq(t, h, False{})
      Bool.pick(List<&2, Nat>, Bool.and(Bool.not(first), Nat.is_eq(h, prev)), r, h <> r)

def bs(n: Nat, +tb: B.Tb<&2, Nat>, +k: Nat, +lo: Nat, +hi: Nat) -> Nat:
  match n:
    case 0n: lo
    case 1n+(+m):
      +mid = Nat.div(Nat.add(lo, hi), 2n)
      +v = B.tb_get(Nat, tb, U32.from_nat(mid))
      +eq = Nat.is_eq(v, k)
      +lt = Nat.is_lt(v, k)
      bs(m, tb, k, Bool.pick(Nat, eq, mid, Bool.pick(Nat, lt, Nat.add(mid, 1n), lo)), Bool.pick(Nat, eq, mid, Bool.pick(Nat, lt, hi, mid)))

type BX is Data:
  BX{ nx: Nat, ny: Nat, nz: Nat, hx: F64, hy: F64, hz: F64 }

def bx_mk(+nx: Nat, +ny: Nat, +nz: Nat, +hx: F64, +hy: F64, +hz: F64) -> BX:
  BX{nx, ny, nz, hx, hy, hz}

def vid(+b: BX, +i: Nat, +j: Nat, +k: Nat) -> Nat:
  BX{+nx, +ny, +nz, +hx, +hy, +hz} = b
  Nat.add(i, Nat.mul(Nat.add(nx, 1n), Nat.add(j, Nat.mul(Nat.add(ny, 1n), k))))

def vpos(+b: BX, +v: Nat) -> V.Point:
  BX{+nx, +ny, +nz, +hx, +hy, +hz} = b
  +i = Nat.mod(v, Nat.add(nx, 1n))
  +r = Nat.div(v, Nat.add(nx, 1n))
  +j = Nat.mod(r, Nat.add(ny, 1n))
  +k = Nat.div(r, Nat.add(ny, 1n))
  S.pt(F64.mul(hx, L.f64_of(i)), F64.mul(hy, L.f64_of(j)), F64.mul(hz, L.f64_of(k)))

def nv_of(+b: BX) -> Nat:
  BX{+nx, +ny, +nz, +hx, +hy, +hz} = b
  Nat.mul(Nat.add(nx, 1n), Nat.mul(Nat.add(ny, 1n), Nat.add(nz, 1n)))

def cell_tets(+b: BX, +i: Nat, +j: Nat, +k: Nat) -> List<&2, List<&2, Nat>>:
  +i1 = Nat.add(i, 1n)
  +j1 = Nat.add(j, 1n)
  +k1 = Nat.add(k, 1n)
  +c0 = vid(b, i, j, k)
  +c1 = vid(b, i1, j, k)
  +c2 = vid(b, i1, j1, k)
  +c3 = vid(b, i, j1, k)
  +c4 = vid(b, i, j, k1)
  +c5 = vid(b, i1, j, k1)
  +c6 = vid(b, i1, j1, k1)
  +c7 = vid(b, i, j1, k1)
  [[c0, c1, c2, c6], [c0, c2, c3, c6], [c0, c3, c7, c6], [c0, c7, c4, c6], [c0, c4, c5, c6], [c0, c5, c1, c6]]

def cells_i(+b: BX, ix: List<&2, Nat>, +j: Nat, +k: Nat) -> List<&2, List<&2, Nat>>:
  match ix:
    case []: []
    case +i <> +t: List.append(&2, List<&2, Nat>, cell_tets(b, i, j, k), cells_i(b, t, j, k))

def cells_j(+b: BX, js: List<&2, Nat>, +k: Nat, +ix: List<&2, Nat>) -> List<&2, List<&2, Nat>>:
  match js:
    case []: []
    case +j <> +t: List.append(&2, List<&2, Nat>, cells_i(b, ix, j, k), cells_j(b, t, k, ix))

def cells_k(+b: BX, ks: List<&2, Nat>, +js: List<&2, Nat>, +ix: List<&2, Nat>) -> List<&2, List<&2, Nat>>:
  match ks:
    case []: []
    case +k <> +t: List.append(&2, List<&2, Nat>, cells_j(b, js, k, ix), cells_k(b, t, js, ix))

def cells(+b: BX) -> List<&2, List<&2, Nat>>:
  BX{+nx, +ny, +nz, +hx, +hy, +hz} = b
  cells_k(b, L.nat_range(nz), L.nat_range(ny), L.nat_range(nx))

def ekey(+nv: Nat, +a: Nat, +c: Nat) -> Nat:
  Bool.pick(Nat, Nat.is_lt(a, c), Nat.add(Nat.mul(a, nv), c), Nat.add(Nat.mul(c, nv), a))

def tet_keys(+nv: Nat, +t: List<&2, Nat>, es: List<&2, List<&2, Nat>>) -> List<&2, Nat>:
  match es:
    case []: []
    case +e <> +r: ekey(nv, L.nth_n(t, L.nth_n(e, 0n)), L.nth_n(t, L.nth_n(e, 1n))) <> tet_keys(nv, t, r)

def all_keys(ts: List<&2, List<&2, Nat>>, +nv: Nat) -> List<&2, Nat>:
  match ts:
    case []: []
    case +t <> +r: List.append(&2, Nat, tet_keys(nv, t, edges()), all_keys(r, nv))

def nso(s: B.So<&2, Nat>) -> List<&2, Nat>:
  B.So{+ok, +xs} = s
  xs

def mids(+nv: Nat, +tb: B.Tb<&2, Nat>, +ne: Nat, +t: List<&2, Nat>, es: List<&2, List<&2, Nat>>) -> List<&2, U32>:
  match es:
    case []: []
    case +e <> +r:
      U32.from_nat(Nat.add(nv, bs(40n, tb, ekey(nv, L.nth_n(t, L.nth_n(e, 0n)), L.nth_n(t, L.nth_n(e, 1n))), 0n, ne))) <> mids(nv, tb, ne, t, r)

def u32s(xs: List<&2, Nat>) -> List<&2, U32>:
  match xs:
    case []: []
    case +h <> +t: U32.from_nat(h) <> u32s(t)

def vposs(+b: BX, vs: List<&2, Nat>) -> List<&2, V.Point>:
  match vs:
    case []: []
    case +v <> +t: vpos(b, v) <> vposs(b, t)

def els_of(ts: List<&2, List<&2, Nat>>, +b: BX, +nv: Nat, +tb: B.Tb<&2, Nat>, +ne: Nat) -> List<&2, EL>:
  match ts:
    case []: []
    case +t <> +r:
      el_of(List.append(&2, U32, u32s(t), mids(nv, tb, ne, t, edges())), vposs(b, t)) <> els_of(r, b, nv, tb, ne)

def mid_pos(ks: List<&2, Nat>, +b: BX, +nv: Nat) -> List<&2, V.Point>:
  match ks:
    case []: []
    case +k <> +t:
      +p = vpos(b, Nat.div(k, nv))
      +q = vpos(b, Nat.mod(k, nv))
      S.padd(p, 0.5f64, S.psub(q, p)) <> mid_pos(t, b, nv)

type MH is Data:
  MH{ nn: U32, es: List<&2, EL>, xs: List<&2, V.Point> }

def box_mesh(+lx: F64, +ly: F64, +lz: F64, +nx: Nat, +ny: Nat, +nz: Nat) -> MH:
  +b = bx_mk(nx, ny, nz, F64.div(lx, L.f64_of(nx)), F64.div(ly, L.f64_of(ny)), F64.div(lz, L.f64_of(nz)))
  +nv = nv_of(b)
  +ts = cells(b)
  +ks = uniq(nso(B.msort(~Nat, ~ncmp, all_keys(ts, nv))), 0n, True{})
  +ne = List.length(&2, Nat, ks)
  +vs = vposs(b, L.nat_range(nv))
  MH{U32.from_nat(Nat.add(nv, ne)), els_of(ts, b, nv, B.tb_of(Nat, ks, 0n), ne), List.append(&2, V.Point, vs, mid_pos(ks, b, nv))}

def mget(rs: List<&2, List<&2, F64>>, +i: Nat, +j: Nat) -> F64:
  match rs:
    case []: 0.0f64
    case +r <> +t:
      match i:
        case 0n: L.nth_f64(r, j)
        case 1n+m: mget(t, m, j)

def lin2(xs: List<&2, F64>, ys: List<&2, F64>, +a: F64, +b: F64) -> List<&2, F64>:
  match xs:
    case []: []
    case +x <> +xt:
      match ys:
        case []: []
        case +y <> +yt: F64.add(F64.mul(a, x), F64.mul(b, y)) <> lin2(xt, yt, a, b)

type JA is Data:
  JA{ a: List<&2, List<&2, F64>>, v: List<&2, List<&2, F64>> }

def off2(rs: List<&2, List<&2, F64>>, +i: Nat, +acc: F64) -> F64:
  match rs:
    case []: acc
    case +r <> +t: off2(t, Nat.add(i, 1n), F64.add(acc, F64.sub(dot_l(r, r, 0.0f64), F64.mul(L.nth_f64(r, i), L.nth_f64(r, i)))))

def all2(rs: List<&2, List<&2, F64>>, +acc: F64) -> F64:
  match rs:
    case []: acc
    case +r <> +t: all2(t, F64.add(acc, dot_l(r, r, 0.0f64)))

def ident_row(+n: Nat, +i: Nat, ks: List<&2, Nat>) -> List<&2, F64>:
  match ks:
    case []: []
    case +k <> +t: Bool.pick(F64, Nat.is_eq(k, i), 1.0f64, 0.0f64) <> ident_row(n, i, t)

def ident(+n: Nat, ix: List<&2, Nat>) -> List<&2, List<&2, F64>>:
  match ix:
    case []: []
    case +i <> +t: ident_row(n, i, L.nat_range(n)) <> ident(n, t)

type CS is Data:
  CS{ c: F64, s: F64 }

def cs_mk(+app: F64, +aqq: F64, +apq: F64) -> CS:
  +th = F64.div(F64.sub(aqq, app), F64.mul(2.0f64, apq))
  +t = F64.div(Bool.pick(F64, F64.is_lt(th, 0.0f64), F64.neg(1.0f64), 1.0f64), F64.add(F64.abs(th), F64.sqrt(F64.add(F64.mul(th, th), 1.0f64))))
  +c = F64.div(1.0f64, F64.sqrt(F64.add(F64.mul(t, t), 1.0f64)))
  Bool.pick(CS, F64.is_le(F64.abs(apq), 1.0e-300f64), CS{1.0f64, 0.0f64}, CS{c, F64.mul(t, c)})

def rj_cs(rs: List<&2, List<&2, F64>>, +k: Nat) -> List<&2, CS>:
  match rs:
    case []: []
    case +rp <> +t:
      match t:
        case []: []
        case +rq <> +t2:
          +q = Nat.add(k, 1n)
          cs_mk(L.nth_f64(rp, k), L.nth_f64(rq, q), L.nth_f64(rp, q)) <> rj_cs(t2, Nat.add(k, 2n))

def cs_c(+h: CS) -> F64:
  CS{+c, s} = h
  c

def cs_s(+h: CS) -> F64:
  CS{c, +s} = h
  s

def rot_row(cs: List<&2, CS>, r: List<&2, F64>) -> List<&2, F64>:
  match cs:
    case []: r
    case +h <> ct:
      match r:
        case []: []
        case +x <> +t:
          match t:
            case []: [x]
            case +y <> t2:
              +c = cs_c(h)
              +s = cs_s(h)
              F64.sub(F64.mul(c, x), F64.mul(s, y)) <> (F64.add(F64.mul(s, x), F64.mul(c, y)) <> rot_row(ct, t2))

def rot_rows(cs: List<&2, CS>, rs: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  match cs:
    case []: rs
    case +h <> ct:
      match rs:
        case []: []
        case +rp <> +t:
          match t:
            case []: [rp]
            case +rq <> t2:
              +c = cs_c(h)
              +s = cs_s(h)
              lin2(rp, rq, c, F64.neg(s)) <> (lin2(rp, rq, s, c) <> rot_rows(ct, t2))

def rot_f(cs: List<&2, CS>, r: List<&2, F64>) -> List<&2, F64>:
  rot_row(cs, r)

def gath_f(ps: List<&2, Nat>, +t: B.Tb<&2, F64>) -> List<&2, F64>:
  match ps:
    case []: []
    case +i <> +rest: B.tb_get(F64, t, U32.from_nat(i)) <> gath_f(rest, t)

def gath_row(ps: List<&2, Nat>, r: List<&2, F64>) -> List<&2, F64>:
  gath_f(ps, B.tb_of(F64, r, 0.0f64))

def gath_rows(ps: List<&2, Nat>, +t: B.Tb<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  match ps:
    case []: []
    case +i <> +rest: B.tb_get(List<&2, F64>, t, U32.from_nat(i)) <> gath_rows(rest, t)

def gath_n(ps: List<&2, Nat>, +t: B.Tb<&2, Nat>) -> List<&2, Nat>:
  match ps:
    case []: []
    case +i <> +rest: B.tb_get(Nat, t, U32.from_nat(i)) <> gath_n(rest, t)

def rr_at(+i: Nat, +h: Nat) -> Nat:
  Bool.pick(Nat, Nat.is_lt(Nat.add(i, 1n), h), Nat.mul(2n, Nat.add(i, 1n)), Nat.add(Nat.mul(2n, Nat.sub(Nat.sub(Nat.mul(2n, h), 2n), i)), 1n))

def rr_pos(+j: Nat, +h: Nat) -> Nat:
  +n = Nat.sub(Nat.mul(2n, h), 1n)
  +i = Nat.div(j, 2n)
  +odd = Nat.is_eq(Nat.mod(j, 2n), 1n)
  Bool.pick(Nat, Nat.is_eq(j, 0n), 0n,
    Bool.pick(Nat, odd, rr_at(Nat.mod(Nat.sub(Nat.mul(4n, h), Nat.add(4n, i)), n), h), rr_at(Nat.mod(Nat.add(i, Nat.sub(n, 2n)), n), h)))

def rr_perm(js: List<&2, Nat>, +h: Nat) -> List<&2, Nat>:
  match js:
    case []: []
    case +j <> +t: rr_pos(j, h) <> rr_perm(t, h)

type RJ is Data:
  RJ{ a: List<&2, List<&2, F64>>, v: List<&2, List<&2, F64>>, ix: List<&2, Nat> }

def rj_round(+ps: List<&2, Nat>, +r: RJ) -> RJ:
  RJ{+a, +v, +ix} = r
  +cs = rj_cs(a, 0n)
  +a2 = rot_rows(cs, B.pmap_g(~List<&2, F64>, ~List<&2, CS>, ~List<&2, F64>, ~rot_f, 1, cs, a))
  +v2 = B.pmap_g(~List<&2, F64>, ~List<&2, CS>, ~List<&2, F64>, ~rot_f, 1, cs, v)
  RJ{B.pmap_g(~List<&2, F64>, ~List<&2, Nat>, ~List<&2, F64>, ~gath_row, 1, ps, gath_rows(ps, B.tb_of(List<&2, F64>, a2, []))),
    B.pmap_g(~List<&2, F64>, ~List<&2, Nat>, ~List<&2, F64>, ~gath_row, 1, ps, v2), gath_n(ps, B.tb_of(Nat, ix, 0n))}

def rj_rounds(n: Nat, +ps: List<&2, Nat>, +r: RJ) -> RJ:
  match n:
    case 0n: r
    case 1n+(+m): rj_rounds(m, ps, rj_round(ps, r))

def rj_done(+r: RJ) -> Bool:
  RJ{+a, v, ix} = r
  F64.is_le(off2(a, 0n, 0.0f64), F64.mul(1.0e-30f64, all2(a, 0.0f64)))

def rj_sweeps(n: Nat, done: Bool, +m: Nat, +ps: List<&2, Nat>, +r: RJ) -> RJ:
  match n:
    case 0n: r
    case 1n+k:
      match done:
        case True{}: r
        case False{}:
          +r2 = rj_rounds(Nat.sub(m, 1n), ps, r)
          rj_sweeps(k, rj_done(r2), m, ps, r2)

def inv_go(ix: List<&2, Nat>, +j: Nat, +t: B.Tb<&2, Nat>) -> B.Tb<&2, Nat>:
  match ix:
    case []: t
    case +o <> +rest: inv_go(rest, Nat.add(j, 1n), B.tb_set(Nat, t, U32.from_nat(o), j))

def take_n(n: Nat, xs: List<&2, Nat>) -> List<&2, Nat>:
  match n:
    case 0n: []
    case 1n+(+m):
      match xs:
        case []: []
        case +x <> +t: x <> take_n(m, t)

def take_r(n: Nat, xs: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  match n:
    case 0n: []
    case 1n+(+m):
      match xs:
        case []: []
        case +x <> +t: x <> take_r(m, t)

def rj_out(+r: RJ, +n: Nat, +m: Nat) -> JA:
  RJ{+a, +v, +ix} = r
  +back = take_n(n, gath_n(L.nat_range(m), inv_go(ix, 0n, B.tb_of(Nat, L.nat_range(m), 0n))))
  +a2 = gath_rows(back, B.tb_of(List<&2, F64>, a, []))
  JA{B.pmap_g(~List<&2, F64>, ~List<&2, Nat>, ~List<&2, F64>, ~gath_row, 1, back, a2),
    take_r(n, B.pmap_g(~List<&2, F64>, ~List<&2, Nat>, ~List<&2, F64>, ~gath_row, 1, back, v))}

def pad_row(+r: List<&2, F64>, +pad: Bool) -> List<&2, F64>:
  Bool.pick(List<&2, F64>, pad, List.append(&2, F64, r, [0.0f64]), r)

def pad_f(pad: Bool, r: List<&2, F64>) -> List<&2, F64>:
  pad_row(r, pad)

def jacobi(+a: List<&2, List<&2, F64>>, +n: Nat) -> JA:
  +pad = Nat.is_eq(Nat.mod(n, 2n), 1n)
  +m = Bool.pick(Nat, pad, Nat.add(n, 1n), n)
  +zero = ident_row(m, m, L.nat_range(m))
  +ap = List.append(&2, List<&2, F64>, B.pmap_g(~List<&2, F64>, ~Bool, ~List<&2, F64>, ~pad_f, 1, pad, a), Bool.pick(List<&2, List<&2, F64>>, pad, [zero], []))
  +ps = rr_perm(L.nat_range(m), Nat.div(m, 2n))
  rj_out(rj_sweeps(30n, Nat.is_lt(m, 2n), m, ps, RJ{ap, ident(m, L.nat_range(m)), L.nat_range(m)}), n, m)

def colj(rs: List<&2, List<&2, F64>>, +j: Nat) -> List<&2, F64>:
  match rs:
    case []: []
    case +r <> +t: L.nth_f64(r, j) <> colj(t, j)

def hd_l(xs: List<&2, List<&2, F64>>) -> List<&2, F64>:
  match xs:
    case []: []
    case +h <> +t: h

def diag_of(+a: List<&2, List<&2, F64>>, js: List<&2, Nat>) -> List<&2, F64>:
  match js:
    case []: []
    case +j <> +t: mget(a, j, j) <> diag_of(a, t)

type SI is Data:
  SI{ x: List<&2, List<&2, F64>>, lam: List<&2, F64>, it: Nat, res: F64 }

def gram_row(+x: List<&2, F64>, ys: List<&2, List<&2, F64>>) -> List<&2, F64>:
  match ys:
    case []: []
    case +y <> +t: dot_l(x, y, 0.0f64) <> gram_row(x, t)

type IX is Data:
  IX{ v: F64, i: Nat }

def ix_cmp(a: IX, b: IX) -> B.Sgn:
  IX{+av, ai} = a
  IX{+bv, bi} = b
  Bool.pick(B.Sgn, F64.is_lt(av, bv), B.Sn{}, Bool.pick(B.Sgn, F64.is_lt(bv, av), B.Sp{}, B.Sz{}))

def ixs(vs: List<&2, F64>, +i: Nat) -> List<&2, IX>:
  match vs:
    case []: []
    case +v <> +t: IX{v, i} <> ixs(t, Nat.add(i, 1n))

def so_ix(s: B.So<&2, IX>) -> List<&2, IX>:
  B.So{ok, xs} = s
  xs

def ix_take(k: Nat, xs: List<&2, IX>) -> List<&2, IX>:
  match k:
    case 0n: []
    case 1n+j:
      match xs:
        case []: []
        case +h <> +t: h <> ix_take(j, t)

def ix_i(xs: List<&2, IX>) -> List<&2, Nat>:
  match xs:
    case []: []
    case +h <> +t:
      IX{v, +i} = h
      i <> ix_i(t)

def ix_v(xs: List<&2, IX>) -> List<&2, F64>:
  match xs:
    case []: []
    case +h <> +t:
      IX{+v, i} = h
      v <> ix_v(t)

def drop_l(n: Nat, xs: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  match n:
    case 0n: xs
    case 1n+j:
      match xs:
        case []: []
        case +h <> +t: drop_l(j, t)

def hds(cs: List<&2, List<&2, V.Dir>>) -> List<&2, V.Dir>:
  match cs:
    case []: []
    case +c <> +t:
      match c:
        case []: hds(t)
        case +h <> +r: h <> hds(t)

def tls(cs: List<&2, List<&2, V.Dir>>) -> List<&2, List<&2, V.Dir>>:
  match cs:
    case []: []
    case +c <> +t:
      match c:
        case []: [] <> tls(t)
        case +h <> +r: r <> tls(t)

def tcol(n: Nat, +cs: List<&2, List<&2, V.Dir>>) -> List<&2, List<&2, V.Dir>>:
  match n:
    case 0n: []
    case 1n+(+m): hds(cs) <> tcol(m, tls(cs))

def trip_f(c: F64, xs: List<&2, F64>) -> List<&2, V.Dir>:
  trip(xs)

def flat_f(c: F64, xs: List<&2, V.Dir>) -> List<&2, F64>:
  flat(xs)

def had_f(m: List<&2, F64>, xs: List<&2, F64>) -> List<&2, F64>:
  hadam(m, xs)

def cmask(+mask: List<&2, F64>, +qs: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  B.pmap_g(~List<&2, F64>, ~List<&2, F64>, ~List<&2, F64>, ~had_f, 1, mask, qs)

def blk_op(+fm: FM, +mask: List<&2, F64>, +mass: Bool, +qs: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  FM{+nn, +rows, +rho, +sg} = fm
  +k = List.length(&2, List<&2, F64>, qs)
  +nm = tcol(U32.to_nat(nn), B.pmap_g(~List<&2, F64>, ~F64, ~List<&2, V.Dir>, ~trip_f, 1, 0.0f64, cmask(mask, qs)))
  +ys = bspmv(rows, Bool.pick(F64, mass, 0.0f64, 1.0f64), Bool.pick(F64, mass, rho, F64.mul(sg, rho)), nm)
  cmask(mask, B.pmap_g(~List<&2, V.Dir>, ~F64, ~List<&2, F64>, ~flat_f, 1, 0.0f64, tcol(k, ys)))

def sdiv(+a: F64, +b: F64) -> F64:
  Bool.pick(F64, F64.is_eq(b, 0.0f64), 0.0f64, F64.div(a, b))

def zdiv(as: List<&2, F64>, bs: List<&2, F64>) -> List<&2, F64>:
  match as:
    case []: []
    case +a <> +at:
      match bs:
        case []: []
        case +b <> +bt: sdiv(a, b) <> zdiv(at, bt)

def negs(xs: List<&2, F64>) -> List<&2, F64>:
  match xs:
    case []: []
    case +x <> +t: F64.neg(x) <> negs(t)

type GP is Data:
  GP{ x: List<&2, F64>, ys: List<&2, List<&2, F64>> }

def gps(xs: List<&2, List<&2, F64>>, ys: List<&2, List<&2, F64>>) -> List<&2, GP>:
  match xs:
    case []: []
    case +x <> +xt:
      match ys:
        case []: []
        case +y <> +yt: GP{x, y <> yt} <> gps(xt, yt)

def gp_rows(ps: List<&2, GP>) -> List<&2, List<&2, F64>>:
  match ps:
    case []: []
    case +p <> +t:
      GP{+x, +ys} = p
      gram_row(x, ys) <> gp_rows(t)

def full_rows(xs: List<&2, List<&2, F64>>, +ys: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  match xs:
    case []: []
    case +x <> +t: gram_row(x, ys) <> full_rows(t, ys)

def hdf(cs: List<&2, List<&2, F64>>) -> List<&2, F64>:
  match cs:
    case []: []
    case +c <> +t:
      match c:
        case []: hdf(t)
        case +h <> +r: h <> hdf(t)

def tlf(cs: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  match cs:
    case []: []
    case +c <> +t:
      match c:
        case []: [] <> tlf(t)
        case +h <> +r: r <> tlf(t)

def cuts(f: Nat, +xs: List<&2, F64>, +k: U32) -> List<&2, List<&2, F64>>:
  match f:
    case 0n: []
    case 1n+g: B.take_u(F64, xs, k, U32.is_eq(k, 0)) <> cuts(g, B.drop_u(F64, xs, k, U32.is_eq(k, 0)), k)

type GQ is Data:
  GQ{ xs: List<&2, List<&2, F64>>, ys: List<&2, List<&2, F64>> }

def cut_all(vs: List<&2, List<&2, F64>>, +p: Nat, +k: U32) -> List<&2, List<&2, List<&2, F64>>>:
  match vs:
    case []: []
    case +v <> +t: cuts(p, v, k) <> cut_all(t, p, k)

def hd3(cs: List<&2, List<&2, List<&2, F64>>>) -> List<&2, List<&2, F64>>:
  match cs:
    case []: []
    case +c <> +t:
      match c:
        case []: hd3(t)
        case +h <> +r: h <> hd3(t)

def tl3(cs: List<&2, List<&2, List<&2, F64>>>) -> List<&2, List<&2, List<&2, F64>>>:
  match cs:
    case []: []
    case +c <> +t:
      match c:
        case []: [] <> tl3(t)
        case +h <> +r: r <> tl3(t)

def tr3(n: Nat, +cs: List<&2, List<&2, List<&2, F64>>>) -> List<&2, List<&2, List<&2, F64>>>:
  match n:
    case 0n: []
    case 1n+(+m): hd3(cs) <> tr3(m, tl3(cs))

def gq_zip(xs: List<&2, List<&2, List<&2, F64>>>, ys: List<&2, List<&2, List<&2, F64>>>) -> List<&2, GQ>:
  match xs:
    case []: []
    case +x <> +xt:
      match ys:
        case []: []
        case +y <> +yt: GQ{x, y} <> gq_zip(xt, yt)

def parts() -> Nat:
  32n

def gq_of(+xs: List<&2, List<&2, F64>>, +ys: List<&2, List<&2, F64>>) -> List<&2, GQ>:
  +k = U32.add(U32.div(B.ulen(F64, hd_l(xs)), U32.from_nat(parts())), 1)
  gq_zip(tr3(parts(), cut_all(xs, parts(), k)), tr3(parts(), cut_all(ys, parts(), k)))

def gq_s(c: F64, q: GQ) -> List<&2, List<&2, F64>>:
  GQ{+xs, +ys} = q
  gp_rows(gps(xs, ys))

def gq_f(c: F64, q: GQ) -> List<&2, List<&2, F64>>:
  GQ{+xs, +ys} = q
  full_rows(xs, ys)

def add_l(xs: List<&2, F64>, ys: List<&2, F64>) -> List<&2, F64>:
  match xs:
    case []: []
    case +x <> +t:
      match ys:
        case []: []
        case +y <> +u: F64.add(x, y) <> add_l(t, u)

def add_rows(xs: List<&2, List<&2, F64>>, ys: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  match xs:
    case []: []
    case +x <> +t:
      match ys:
        case []: []
        case +y <> +u: add_l(x, y) <> add_rows(t, u)

def sum_go(ps: List<&2, List<&2, List<&2, F64>>>, +acc: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  match ps:
    case []: acc
    case +p <> +t: sum_go(t, add_rows(acc, p))

def sum_parts(ps: List<&2, List<&2, List<&2, F64>>>) -> List<&2, List<&2, F64>>:
  match ps:
    case []: []
    case +p <> +t: sum_go(t, p)

def sym_go(us: List<&2, List<&2, F64>>, +prev: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  match us:
    case []: []
    case +u <> +r: List.append(&2, F64, hdf(prev), u) <> sym_go(r, tlf(List.append(&2, List<&2, F64>, prev, [u])))

def pgram(+xs: List<&2, List<&2, F64>>, +ys: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  sum_parts(B.pmap_g(~GQ, ~F64, ~List<&2, List<&2, F64>>, ~gq_f, 1, 0.0f64, gq_of(xs, ys)))

def psgram(+xs: List<&2, List<&2, F64>>, +ys: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  sym_go(sum_parts(B.pmap_g(~GQ, ~F64, ~List<&2, List<&2, F64>>, ~gq_s, 1, 0.0f64, gq_of(xs, ys))), [])

def tcolf(n: Nat, +cs: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  match n:
    case 0n: []
    case 1n+(+m): hdf(cs) <> tcolf(m, tlf(cs))

def rdot_f(cs: List<&2, List<&2, F64>>, row: List<&2, F64>) -> List<&2, F64>:
  gram_row(row, cs)

def rcomb(+qs: List<&2, List<&2, F64>>, +cs: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  +n = List.length(&2, F64, hd_l(qs))
  tcolf(List.length(&2, List<&2, F64>, cs), B.pmap_g(~List<&2, F64>, ~List<&2, List<&2, F64>>, ~List<&2, F64>, ~rdot_f, 256, cs, tcolf(n, qs)))

def ccols(+v: List<&2, List<&2, F64>>, js: List<&2, Nat>, ss: List<&2, F64>) -> List<&2, List<&2, F64>>:
  match js:
    case []: []
    case +j <> +t:
      match ss:
        case []: []
        case +s <> +st: scale(s, colj(v, j)) <> ccols(v, t, st)

def ones_l(n: Nat) -> List<&2, F64>:
  match n:
    case 0n: []
    case 1n+(+m): 1.0f64 <> ones_l(m)

def fmax(xs: List<&2, F64>, +acc: F64) -> F64:
  match xs:
    case []: acc
    case +x <> +t: fmax(t, F64.max(acc, x))

type SV is Data:
  SV{ x: List<&2, List<&2, F64>>, rz: F64 }

def cut_g(-A: Data, f: Nat, +xs: List<&2, A>, +k: U32) -> List<&2, List<&2, A>>:
  match f:
    case 0n: []
    case 1n+g: B.take_u(A, xs, k, U32.is_eq(k, 0)) <> cut_g(A, g, B.drop_u(A, xs, k, U32.is_eq(k, 0)), k)

def nd_dot(us: List<&2, V.Dir>, vs: List<&2, V.Dir>, acc: List<&2, F64>) -> List<&2, F64>:
  match us:
    case []: []
    case +u <> +ut:
      match vs:
        case []: []
        case +v <> +vt:
          match acc:
            case []: []
            case +a <> +at: F64.add(a, S.dot(u, v)) <> nd_dot(ut, vt, at)

def nd_axpy(as: List<&2, F64>, us: List<&2, V.Dir>, vs: List<&2, V.Dir>) -> List<&2, V.Dir>:
  match as:
    case []: []
    case +a <> +at:
      match us:
        case []: []
        case +u <> +ut:
          match vs:
            case []: []
            case +v <> +vt: S.dadd(v, a, u) <> nd_axpy(at, ut, vt)

def dmul(+m: V.Dir, +u: V.Dir) -> V.Dir:
  S.dr(F64.mul(S.dx(m), S.dx(u)), F64.mul(S.dy(m), S.dy(u)), F64.mul(S.dz(m), S.dz(u)))

def nd_had(+m: V.Dir, us: List<&2, V.Dir>) -> List<&2, V.Dir>:
  match us:
    case []: []
    case +u <> +ut: dmul(m, u) <> nd_had(m, ut)

def zeros_f(n: Nat) -> List<&2, F64>:
  match n:
    case 0n: []
    case 1n+(+m): 0.0f64 <> zeros_f(m)

type NQ is Data:
  NQ{ q: List<&2, List<&2, V.Dir>>, d: List<&2, F64> }

type NC is Data:
  NC{ rows: List<&2, List<&2, BE>>, m: List<&2, V.Dir>, pc: List<&2, V.Dir>, x: List<&2, List<&2, V.Dir>>, r: List<&2, List<&2, V.Dir>>,
    p: List<&2, List<&2, V.Dir>>, q: List<&2, List<&2, V.Dir>>, d: List<&2, F64> }

type QX is Data:
  QX{ x: B.Tb<&2, List<&2, V.Dir>>, ks: F64, ms: F64, k: Nat }

def qx_mv(+c: QX, +w: List<&2, BE>) -> List<&2, V.Dir>:
  QX{+x, +ks, +ms, +k} = c
  brow_mv(w, x, ks, ms, zcols(k))

def qx_k(+c: QX) -> Nat:
  QX{x, ks, ms, +k} = c
  k

def nq_go(rows: List<&2, List<&2, BE>>, ms: List<&2, V.Dir>, ps: List<&2, List<&2, V.Dir>>, +c: QX, +qs: List<&2, List<&2, V.Dir>>,
    +d: List<&2, F64>) -> NQ:
  match rows:
    case []: NQ{List.reverse(&2, List<&2, V.Dir>, qs), d}
    case +w <> +wt:
      match ms:
        case []: NQ{List.reverse(&2, List<&2, V.Dir>, qs), d}
        case +m <> +mt:
          match ps:
            case []: NQ{List.reverse(&2, List<&2, V.Dir>, qs), d}
            case +p <> +pt:
              +q = nd_had(m, qx_mv(c, w))
              nq_go(wt, mt, pt, c, q <> qs, nd_dot(p, q, d))

def nc_q(+a: NQ, +rows: List<&2, List<&2, BE>>, +m: List<&2, V.Dir>, +pc: List<&2, V.Dir>, +x: List<&2, List<&2, V.Dir>>,
    +r: List<&2, List<&2, V.Dir>>, +p: List<&2, List<&2, V.Dir>>) -> NC:
  NQ{+q, +d} = a
  NC{rows, m, pc, x, r, p, q, d}

def ch_q2(+c: QX, +n: NC) -> NC:
  NC{+rows, +m, +pc, +x, +r, +p, q, d} = n
  nc_q(nq_go(rows, m, p, c, [], zeros_f(qx_k(c))), rows, m, pc, x, r, p)

def ch_q(c: QX, n: NC) -> NC:
  ch_q2(c, n)

type NR is Data:
  NR{ x: List<&2, List<&2, V.Dir>>, r: List<&2, List<&2, V.Dir>>, z: List<&2, List<&2, V.Dir>>, d: List<&2, F64> }

def nr_go(pcs: List<&2, V.Dir>, xs: List<&2, List<&2, V.Dir>>, rs: List<&2, List<&2, V.Dir>>, ps: List<&2, List<&2, V.Dir>>,
    qs: List<&2, List<&2, V.Dir>>, +al: List<&2, F64>, +na: List<&2, F64>, +acc: NR) -> NR:
  match pcs:
    case []: acc
    case +pc <> +pct:
      match xs:
        case []: acc
        case +x <> +xt:
          match rs:
            case []: acc
            case +r <> +rt:
              match ps:
                case []: acc
                case +p <> +pt:
                  match qs:
                    case []: acc
                    case +q <> +qt:
                      NR{+ax, +ar, +az, +ad} = acc
                      +r2 = nd_axpy(na, q, r)
                      +z2 = nd_had(pc, r2)
                      nr_go(pct, xt, rt, pt, qt, al, na, NR{nd_axpy(al, p, x) <> ax, r2 <> ar, z2 <> az, nd_dot(r2, z2, ad)})

def nr_rev(+a: NR) -> NR:
  NR{+x, +r, +z, +d} = a
  NR{List.reverse(&2, List<&2, V.Dir>, x), List.reverse(&2, List<&2, V.Dir>, r), List.reverse(&2, List<&2, V.Dir>, z), d}

def nc_r(+a: NR, +rows: List<&2, List<&2, BE>>, +m: List<&2, V.Dir>, +pc: List<&2, V.Dir>, +p: List<&2, List<&2, V.Dir>>) -> NC:
  NR{+x, +r, +z, +d} = a
  NC{rows, m, pc, x, r, p, z, d}

def ch_r2(+al: List<&2, F64>, +n: NC) -> NC:
  NC{+rows, +m, +pc, +x, +r, +p, +q, d} = n
  nc_r(nr_rev(nr_go(pc, x, r, p, q, al, negs(al), NR{[], [], [], zeros_f(List.length(&2, F64, al))})), rows, m, pc, p)

def ch_r(al: List<&2, F64>, n: NC) -> NC:
  ch_r2(al, n)

def np_go(zs: List<&2, List<&2, V.Dir>>, ps: List<&2, List<&2, V.Dir>>, +be: List<&2, F64>) -> List<&2, List<&2, V.Dir>>:
  match zs:
    case []: []
    case +z <> +zt:
      match ps:
        case []: []
        case +p <> +pt: nd_axpy(be, p, z) <> np_go(zt, pt, be)

def ch_p2(+be: List<&2, F64>, +n: NC) -> NC:
  NC{+rows, +m, +pc, +x, +r, +p, +q, d} = n
  NC{rows, m, pc, x, r, np_go(q, p, be), [], []}

def ch_p(be: List<&2, F64>, n: NC) -> NC:
  ch_p2(be, n)

def sum_d(cs: List<&2, NC>, +acc: List<&2, F64>) -> List<&2, F64>:
  match cs:
    case []: acc
    case +c <> +t:
      NC{rows, m, pc, x, r, p, q, +d} = c
      sum_d(t, add_l(acc, d))

def cat_p(cs: List<&2, NC>) -> List<&2, List<&2, V.Dir>>:
  match cs:
    case []: []
    case +c <> +t:
      NC{rows, m, pc, x, r, +p, q, d} = c
      List.append(&2, List<&2, V.Dir>, p, cat_p(t))

def cat_x(cs: List<&2, NC>) -> List<&2, List<&2, V.Dir>>:
  match cs:
    case []: []
    case +c <> +t:
      NC{rows, m, pc, +x, r, p, q, d} = c
      List.append(&2, List<&2, V.Dir>, x, cat_x(t))

type NS is Data:
  NS{ cs: List<&2, NC>, rz: List<&2, F64> }

def npcg(f: Nat, done: Bool, +ks: F64, +ms: F64, +k: Nat, +tol: F64, +s: NS) -> NS:
  match f:
    case 0n: s
    case 1n+g:
      match done:
        case True{}: s
        case False{}:
          NS{+cs, +rz} = s
          +c1 = B.pmap_g(~NC, ~QX, ~NC, ~ch_q, 1, QX{B.tb_of(List<&2, V.Dir>, cat_p(cs), []), ks, ms, k}, cs)
          +al = zdiv(rz, sum_d(c1, zeros_f(k)))
          +c2 = B.pmap_g(~NC, ~List<&2, F64>, ~NC, ~ch_r, 1, al, c1)
          +rz2 = sum_d(c2, zeros_f(k))
          npcg(g, F64.is_le(fmax(rz2, 0.0f64), tol), ks, ms, k, tol, NS{B.pmap_g(~NC, ~List<&2, F64>, ~NC, ~ch_p, 1, zdiv(rz2, rz), c2), rz2})

def zr(rs: List<&2, List<&2, V.Dir>>) -> List<&2, List<&2, V.Dir>>:
  match rs:
    case []: []
    case +r <> +t: zcols(List.length(&2, V.Dir, r)) <> zr(t)

def nc_zip(rows: List<&2, List<&2, List<&2, BE>>>, ms: List<&2, List<&2, V.Dir>>, pcs: List<&2, List<&2, V.Dir>>, rs: List<&2, List<&2, List<&2, V.Dir>>>) -> List<&2, NC>:
  match rows:
    case []: []
    case +w <> +wt:
      match ms:
        case []: []
        case +m <> +mt:
          match pcs:
            case []: []
            case +pc <> +pct:
              match rs:
                case []: []
                case +r <> +rt: NC{w, m, pc, zr(r), r, [], [], []} <> nc_zip(wt, mt, pct, rt)

def nz_go(pcs: List<&2, V.Dir>, rs: List<&2, List<&2, V.Dir>>, +acc: NR) -> NR:
  match pcs:
    case []: acc
    case +pc <> +pct:
      match rs:
        case []: acc
        case +r <> +rt:
          NR{ax, +ar, +az, +ad} = acc
          +z = nd_had(pc, r)
          nz_go(pct, rt, NR{[], ar, z <> az, nd_dot(r, z, ad)})

def nc_z(+a: NR, +rows: List<&2, List<&2, BE>>, +m: List<&2, V.Dir>, +pc: List<&2, V.Dir>, +x: List<&2, List<&2, V.Dir>>, +r: List<&2, List<&2, V.Dir>>) -> NC:
  NR{ax, ar, +z, +d} = a
  NC{rows, m, pc, x, r, z, [], d}

def ch_z2(+k: Nat, +n: NC) -> NC:
  NC{+rows, +m, +pc, +x, +r, p, q, d} = n
  nc_z(nr_rev(nz_go(pc, r, NR{[], [], [], zeros_f(k)})), rows, m, pc, x, r)

def ch_z(k: Nat, n: NC) -> NC:
  ch_z2(k, n)

def ns_x(+s: NS, +k: Nat) -> SV:
  NS{+cs, +rz} = s
  SV{B.pmap_g(~List<&2, V.Dir>, ~F64, ~List<&2, F64>, ~flat_f, 1, 0.0f64, tcol(k, cat_x(cs))), fmax(rz, 0.0f64)}


type CRow is Data:
  CRow{ off: U32, len: U32 }

type CSpec is Data:
  CSpec{ base: U32, rows: List<&2, List<&2, BE>>, ms: List<&2, V.Dir>, pcs: List<&2, V.Dir> }

type CSR is Type:
  CSR{ base: U32, nrow: U32, ptr: Array<CRow>, ent: Array<BE>, m: Array<V.Dir>, pc: Array<V.Dir> }

type T2<A: Type> is Type:
  T2{ a: A, b: A }

def zdir() -> V.Dir:
  S.dr(0.0f64, 0.0f64, 0.0f64)

def be0() -> BE:
  BE{0, 0, m9z(), 0.0f64}


def t2_map(~A: Type, ~C: Data, ~B: Type, ~f: C -> A -> B, +c: C, x: T2<A>) -> T2<B>:
  T2{a, b} = x
  a2 b2 = f(c, a) f(c, b)
  T2{a2, b2}

def t4_map(~A: Type, ~C: Data, ~B: Type, ~f: C -> A -> B, +c: C, x: T2<T2<A>>) -> T2<T2<B>>:
  T2{a, b} = x
  a2 b2 = t2_map(~A, ~C, ~B, ~f, c, a) t2_map(~A, ~C, ~B, ~f, c, b)
  T2{a2, b2}

def t8_map(~A: Type, ~C: Data, ~B: Type, ~f: C -> A -> B, +c: C, x: T2<T2<T2<A>>>) -> T2<T2<T2<B>>>:
  T2{a, b} = x
  a2 b2 = t4_map(~A, ~C, ~B, ~f, c, a) t4_map(~A, ~C, ~B, ~f, c, b)
  T2{a2, b2}

def t16_map(~A: Type, ~C: Data, ~B: Type, ~f: C -> A -> B, +c: C, x: T2<T2<T2<T2<A>>>>) -> T2<T2<T2<T2<B>>>>:
  T2{a, b} = x
  a2 b2 = t8_map(~A, ~C, ~B, ~f, c, a) t8_map(~A, ~C, ~B, ~f, c, b)
  T2{a2, b2}

def t2_arr_join(~B: Type, ~E: Data, r1: B & Array<E>, r2: B & Array<E>) -> T2<B> & Array<E>:
  (a2, p1) = r1
  (b2, p2) = r2
  (T2{a2, b2}, p1)

def t2_arr_fork(~A: Type, ~C: Data, ~B: Type, ~E: Data, ~f: C -> A -> Array<E> -> (B & Array<E>), +c: C, a: A, b: A, ps: Array<E> & Array<E>) -> T2<B> & Array<E>:
  (p1, p2) = ps
  r1 r2 = f(c, a, p1) f(c, b, p2)
  t2_arr_join(~B, ~E, r1, r2)

def t2_arr(~A: Type, ~C: Data, ~B: Type, ~E: Data, ~f: C -> A -> Array<E> -> (B & Array<E>), +c: C, x: T2<A>, p: Array<E>) -> T2<B> & Array<E>:
  T2{a, b} = x
  t2_arr_fork(~A, ~C, ~B, ~E, ~f, c, a, b, Array.clone(E, p))

def t4_arr_fork(~A: Type, ~C: Data, ~B: Type, ~E: Data, ~f: C -> A -> Array<E> -> (B & Array<E>), +c: C, a: T2<A>, b: T2<A>, ps: Array<E> & Array<E>) -> T2<T2<B>> & Array<E>:
  (p1, p2) = ps
  r1 r2 = t2_arr(~A, ~C, ~B, ~E, ~f, c, a, p1) t2_arr(~A, ~C, ~B, ~E, ~f, c, b, p2)
  t2_arr_join(~T2<B>, ~E, r1, r2)

def t4_arr(~A: Type, ~C: Data, ~B: Type, ~E: Data, ~f: C -> A -> Array<E> -> (B & Array<E>), +c: C, x: T2<T2<A>>, p: Array<E>) -> T2<T2<B>> & Array<E>:
  T2{a, b} = x
  t4_arr_fork(~A, ~C, ~B, ~E, ~f, c, a, b, Array.clone(E, p))

def t8_arr_fork(~A: Type, ~C: Data, ~B: Type, ~E: Data, ~f: C -> A -> Array<E> -> (B & Array<E>), +c: C, a: T2<T2<A>>, b: T2<T2<A>>, ps: Array<E> & Array<E>) -> T2<T2<T2<B>>> & Array<E>:
  (p1, p2) = ps
  r1 r2 = t4_arr(~A, ~C, ~B, ~E, ~f, c, a, p1) t4_arr(~A, ~C, ~B, ~E, ~f, c, b, p2)
  t2_arr_join(~T2<T2<B>>, ~E, r1, r2)

def t8_arr(~A: Type, ~C: Data, ~B: Type, ~E: Data, ~f: C -> A -> Array<E> -> (B & Array<E>), +c: C, x: T2<T2<T2<A>>>, p: Array<E>) -> T2<T2<T2<B>>> & Array<E>:
  T2{a, b} = x
  t8_arr_fork(~A, ~C, ~B, ~E, ~f, c, a, b, Array.clone(E, p))

def t16_arr_fork(~A: Type, ~C: Data, ~B: Type, ~E: Data, ~f: C -> A -> Array<E> -> (B & Array<E>), +c: C, a: T2<T2<T2<A>>>, b: T2<T2<T2<A>>>, ps: Array<E> & Array<E>) -> T2<T2<T2<T2<B>>>> & Array<E>:
  (p1, p2) = ps
  r1 r2 = t8_arr(~A, ~C, ~B, ~E, ~f, c, a, p1) t8_arr(~A, ~C, ~B, ~E, ~f, c, b, p2)
  t2_arr_join(~T2<T2<T2<B>>>, ~E, r1, r2)

def t16_arr(~A: Type, ~C: Data, ~B: Type, ~E: Data, ~f: C -> A -> Array<E> -> (B & Array<E>), +c: C, x: T2<T2<T2<T2<A>>>>, p: Array<E>) -> T2<T2<T2<T2<B>>>> & Array<E>:
  T2{a, b} = x
  t16_arr_fork(~A, ~C, ~B, ~E, ~f, c, a, b, Array.clone(E, p))

def t2_seq_r(~B: Type, ~S: Type, a2: B, r: B & S) -> T2<B> & S:
  (b2, s2) = r
  (T2{a2, b2}, s2)

def t2_seq_l(~A: Type, ~C: Data, ~B: Type, ~S: Type, ~f: C -> A -> S -> (B & S), +c: C, lr: B & S, b: A) -> T2<B> & S:
  (a2, s1) = lr
  t2_seq_r(~B, ~S, a2, f(c, b, s1))

def t2_seq(~A: Type, ~C: Data, ~B: Type, ~S: Type, ~f: C -> A -> S -> (B & S), +c: C, x: T2<A>, s: S) -> T2<B> & S:
  T2{a, b} = x
  t2_seq_l(~A, ~C, ~B, ~S, ~f, c, f(c, a, s), b)

def t4_seq_l(~A: Type, ~C: Data, ~B: Type, ~S: Type, ~f: C -> A -> S -> (B & S), +c: C, lr: T2<B> & S, b: T2<A>) -> T2<T2<B>> & S:
  (a2, s1) = lr
  t2_seq_r(~T2<B>, ~S, a2, t2_seq(~A, ~C, ~B, ~S, ~f, c, b, s1))

def t4_seq(~A: Type, ~C: Data, ~B: Type, ~S: Type, ~f: C -> A -> S -> (B & S), +c: C, x: T2<T2<A>>, s: S) -> T2<T2<B>> & S:
  T2{a, b} = x
  t4_seq_l(~A, ~C, ~B, ~S, ~f, c, t2_seq(~A, ~C, ~B, ~S, ~f, c, a, s), b)

def t8_seq_l(~A: Type, ~C: Data, ~B: Type, ~S: Type, ~f: C -> A -> S -> (B & S), +c: C, lr: T2<T2<B>> & S, b: T2<T2<A>>) -> T2<T2<T2<B>>> & S:
  (a2, s1) = lr
  t2_seq_r(~T2<T2<B>>, ~S, a2, t4_seq(~A, ~C, ~B, ~S, ~f, c, b, s1))

def t8_seq(~A: Type, ~C: Data, ~B: Type, ~S: Type, ~f: C -> A -> S -> (B & S), +c: C, x: T2<T2<T2<A>>>, s: S) -> T2<T2<T2<B>>> & S:
  T2{a, b} = x
  t8_seq_l(~A, ~C, ~B, ~S, ~f, c, t4_seq(~A, ~C, ~B, ~S, ~f, c, a, s), b)

def t16_seq_l(~A: Type, ~C: Data, ~B: Type, ~S: Type, ~f: C -> A -> S -> (B & S), +c: C, lr: T2<T2<T2<B>>> & S, b: T2<T2<T2<A>>>) -> T2<T2<T2<T2<B>>>> & S:
  (a2, s1) = lr
  t2_seq_r(~T2<T2<T2<B>>>, ~S, a2, t8_seq(~A, ~C, ~B, ~S, ~f, c, b, s1))

def t16_seq(~A: Type, ~C: Data, ~B: Type, ~S: Type, ~f: C -> A -> S -> (B & S), +c: C, x: T2<T2<T2<T2<A>>>>, s: S) -> T2<T2<T2<T2<B>>>> & S:
  T2{a, b} = x
  t16_seq_l(~A, ~C, ~B, ~S, ~f, c, t8_seq(~A, ~C, ~B, ~S, ~f, c, a, s), b)

def t2_red_join(~B: Type, ~R: Data, ~g: R -> R -> R, r1: B & R, r2: B & R) -> T2<B> & R:
  (a2, +v1) = r1
  (b2, +v2) = r2
  (T2{a2, b2}, g(v1, v2))

def t2_red(~A: Type, ~C: Data, ~B: Type, ~R: Data, ~f: C -> A -> (B & R), ~g: R -> R -> R, +c: C, x: T2<A>) -> T2<B> & R:
  T2{a, b} = x
  r1 r2 = f(c, a) f(c, b)
  t2_red_join(~B, ~R, ~g, r1, r2)

def t4_red(~A: Type, ~C: Data, ~B: Type, ~R: Data, ~f: C -> A -> (B & R), ~g: R -> R -> R, +c: C, x: T2<T2<A>>) -> T2<T2<B>> & R:
  T2{a, b} = x
  r1 r2 = t2_red(~A, ~C, ~B, ~R, ~f, ~g, c, a) t2_red(~A, ~C, ~B, ~R, ~f, ~g, c, b)
  t2_red_join(~T2<B>, ~R, ~g, r1, r2)

def t8_red(~A: Type, ~C: Data, ~B: Type, ~R: Data, ~f: C -> A -> (B & R), ~g: R -> R -> R, +c: C, x: T2<T2<T2<A>>>) -> T2<T2<T2<B>>> & R:
  T2{a, b} = x
  r1 r2 = t4_red(~A, ~C, ~B, ~R, ~f, ~g, c, a) t4_red(~A, ~C, ~B, ~R, ~f, ~g, c, b)
  t2_red_join(~T2<T2<B>>, ~R, ~g, r1, r2)

def t16_red(~A: Type, ~C: Data, ~B: Type, ~R: Data, ~f: C -> A -> (B & R), ~g: R -> R -> R, +c: C, x: T2<T2<T2<T2<A>>>>) -> T2<T2<T2<T2<B>>>> & R:
  T2{a, b} = x
  r1 r2 = t8_red(~A, ~C, ~B, ~R, ~f, ~g, c, a) t8_red(~A, ~C, ~B, ~R, ~f, ~g, c, b)
  t2_red_join(~T2<T2<T2<B>>>, ~R, ~g, r1, r2)

def rows_nnz(rs: List<&2, List<&2, BE>>, +acc: U32) -> U32:
  match rs:
    case []: acc
    case +r <> +t: rows_nnz(t, U32.add(acc, B.ulen(BE, r)))

def dirs_to_arr_go(xs: List<&2, V.Dir>, +i: U32, a: Array<V.Dir>) -> Array<V.Dir>:
  match xs:
    case []: a
    case +h <> +t: dirs_to_arr_go(t, U32.add(i, 1), Array.set(V.Dir, a, i, h))

def dirs_to_arr(+xs: List<&2, V.Dir>, +n: U32) -> Array<V.Dir>:
  dirs_to_arr_go(xs, 0, Array.new(V.Dir, arr_dep(n), zdir()))

def f64s_to_arr_go(xs: List<&2, F64>, +i: U32, a: Array<F64>) -> Array<F64>:
  match xs:
    case []: a
    case +h <> +t: f64s_to_arr_go(t, U32.add(i, 1), Array.set(F64, a, i, h))

def f64s_to_arr(+xs: List<&2, F64>, +n: U32) -> Array<F64>:
  f64s_to_arr_go(xs, 0, Array.new(F64, arr_dep(n), 0.0f64))

def arr_f64_rev(rem: Nat, +i: U32, r: Array<F64> & F64, +acc: List<&2, F64>) -> Array<F64> & List<&2, F64>:
  match rem:
    case 0n:
      (a, +v) = r
      (a, v <> acc)
    case 1n+j:
      (a, +v) = r
      +p = U32.sub(i, 1)
      arr_f64_rev(j, p, Array.get(F64, a, p), v <> acc)

def arr_to_f64s(rem: Nat, a: Array<F64>) -> Array<F64> & List<&2, F64>:
  match rem:
    case 0n: (a, [])
    case 1n+(+j):
      +last = U32.from_nat(j)
      arr_f64_rev(j, last, Array.get(F64, a, last), [])

def csr_fill_row(es: List<&2, BE>, +off: U32, ent: Array<BE>) -> Array<BE> & U32:
  match es:
    case []: (ent, off)
    case +h <> +t: csr_fill_row(t, U32.add(off, 1), Array.set(BE, ent, off, h))

type CSRB is Type:
  CSRB{ ptr: Array<CRow>, ent: Array<BE>, off: U32 }

def csr_fill_step(res: Array<BE> & U32, +ri: U32, +off: U32, ptr: Array<CRow>) -> CSRB:
  (ent2, +end) = res
  CSRB{Array.set(CRow, ptr, ri, CRow{off, U32.sub(end, off)}), ent2, end}

def csr_fill_rows(rows: List<&2, List<&2, BE>>, +ri: U32, st: CSRB) -> CSRB:
  match rows:
    case []: st
    case +r <> +t:
      CSRB{ptr, ent, +off} = st
      csr_fill_rows(t, U32.add(ri, 1), csr_fill_step(csr_fill_row(r, off, ent), ri, off, ptr))

def csr_pack(+base: U32, +nrow: U32, st: CSRB, +ms: List<&2, V.Dir>, +pcs: List<&2, V.Dir>) -> CSR:
  CSRB{ptr, ent, off} = st
  CSR{base, nrow, ptr, ent, dirs_to_arr(ms, nrow), dirs_to_arr(pcs, nrow)}

def csr_of(+sp: CSpec) -> CSR:
  CSpec{+base, +rows, +ms, +pcs} = sp
  +nrow = B.ulen(List<&2, BE>, rows)
  +nnz = rows_nnz(rows, 0)
  csr_pack(base, nrow, csr_fill_rows(rows, 0, CSRB{Array.new(CRow, arr_dep(nrow), CRow{0, 0}), Array.new(BE, arr_dep(nnz), be0()), 0}), ms, pcs)

def cspecs_zip(rs: List<&2, List<&2, List<&2, BE>>>, ms: List<&2, List<&2, V.Dir>>, pcs: List<&2, List<&2, V.Dir>>, +base: U32) -> List<&2, CSpec>:
  match rs:
    case []: []
    case +r <> +rt:
      match ms:
        case []: []
        case +m <> +mt:
          match pcs:
            case []: []
            case +pc <> +pct:
              +nr = B.ulen(List<&2, BE>, r)
              CSpec{base, r, m, pc} <> cspecs_zip(rt, mt, pct, U32.add(base, nr))

def nth_cspec(xs: List<&2, CSpec>, +i: Nat) -> CSpec:
  match xs:
    case []: CSpec{0, [], [], []}
    case +h <> +t:
      match i:
        case 0n: h
        case 1n+j: nth_cspec(t, j)

def csr_t2(+sps: List<&2, CSpec>, +i: Nat) -> T2<CSR>:
  a b = csr_of(nth_cspec(sps, i)) csr_of(nth_cspec(sps, Nat.add(i, 1n)))
  T2{a, b}

def csr_t4(+sps: List<&2, CSpec>, +i: Nat) -> T2<T2<CSR>>:
  a b = csr_t2(sps, i) csr_t2(sps, Nat.add(i, 2n))
  T2{a, b}

def csr_t8(+sps: List<&2, CSpec>, +i: Nat) -> T2<T2<T2<CSR>>>:
  a b = csr_t4(sps, i) csr_t4(sps, Nat.add(i, 4n))
  T2{a, b}

def csr_t16(+sps: List<&2, CSpec>) -> T2<T2<T2<T2<CSR>>>>:
  a b = csr_t8(sps, 0n) csr_t8(sps, 8n)
  T2{a, b}

def csr_tree_of(+nn: U32, +rows: List<&2, List<&2, BE>>, +mask: List<&2, F64>, +pc: List<&2, F64>) -> T2<T2<T2<T2<CSR>>>>:
  +w = U32.add(U32.div(nn, 16), 1)
  +sps = cspecs_zip(cut_g(List<&2, BE>, 16n, rows, w), cut_g(V.Dir, 16n, trip(mask), w), cut_g(V.Dir, 16n, trip(pc), w), 0)
  csr_t16(sps)

def m9_pre(+stiff: Bool, +k: M9, +ks: F64) -> M9:
  match stiff:
    case False{}: m9z()
    case True{}: m9_sc(ks, k)

def m9_mac_p(+stiff: Bool, +sk: M9, +km: F64, +u: V.Dir, +w: V.Dir) -> V.Dir:
  match stiff:
    case False{}:
      S.dr(F64.add(S.dx(w), F64.mul(km, S.dx(u))),
           F64.add(S.dy(w), F64.mul(km, S.dy(u))),
           F64.add(S.dz(w), F64.mul(km, S.dz(u))))
    case True{}:
      M9{+a, +b, +c, +d, +e, +f, +g, +h, +i} = sk
      +x = S.dx(u)
      +y = S.dy(u)
      +z = S.dz(u)
      S.dr(F64.add(S.dx(w), F64.add(F64.add(F64.mul(F64.add(a, km), x), F64.mul(b, y)), F64.mul(c, z))),
           F64.add(S.dy(w), F64.add(F64.add(F64.mul(d, x), F64.mul(F64.add(e, km), y)), F64.mul(f, z))),
           F64.add(S.dz(w), F64.add(F64.add(F64.mul(g, x), F64.mul(h, y)), F64.mul(F64.add(i, km), z))))


type AC1 is Type:
  AC1{ csr: CSR, x: Array<V.Dir>, r: Array<V.Dir>, p: Array<V.Dir>, q: Array<V.Dir>, d: F64 }

type Q1C is Data:
  Q1C{ stiff: Bool, ks: F64, ms: F64 }

type R1C is Data:
  R1C{ al: F64, na: F64 }

type S1R is Type:
  S1R{ ent: Array<BE>, x: Array<V.Dir>, acc: V.Dir }

def spmv1_use(ux: Array<V.Dir> & V.Dir, ent: Array<BE>, +stiff: Bool, +sk: M9, +km: F64, +acc: V.Dir) -> S1R:
  (x2, u) = ux
  S1R{ent, x2, m9_mac_p(stiff, sk, km, u, acc)}

def spmv1_ent(re: Array<BE> & BE, x: Array<V.Dir>, +stiff: Bool, +ks: F64, +ms: F64, +acc: V.Dir) -> S1R:
  (ent2, e) = re
  BE{rr, +c, +k, +m} = e
  spmv1_use(Array.get(V.Dir, x, c), ent2, stiff, m9_pre(stiff, k, ks), F64.mul(ms, m), acc)

def spmv1_row(rem: Nat, +idx: U32, st: S1R, +stiff: Bool, +ks: F64, +ms: F64) -> S1R:
  match rem:
    case 0n: st
    case 1n+j:
      S1R{ent, x, +acc} = st
      spmv1_row(j, U32.add(idx, 1), spmv1_ent(Array.get(BE, ent, idx), x, stiff, ks, ms, acc), stiff, ks, ms)

type Q1S is Type:
  Q1S{ ptr: Array<CRow>, ent: Array<BE>, m: Array<V.Dir>, p: Array<V.Dir>, q: Array<V.Dir>, pa: Array<V.Dir>, d: F64 }

def q1_step_p(pv: Array<V.Dir> & V.Dir, ptr: Array<CRow>, ent: Array<BE>, m: Array<V.Dir>, q: Array<V.Dir>, pa: Array<V.Dir>, +ri: U32, +qv: V.Dir, +d: F64) -> Q1S:
  (p2, +pu) = pv
  Q1S{ptr, ent, m, p2, Array.set(V.Dir, q, ri, qv), pa, F64.add(d, S.dot(pu, qv))}

def q1_step_m(mv: Array<V.Dir> & V.Dir, ptr: Array<CRow>, ent: Array<BE>, p: Array<V.Dir>, q: Array<V.Dir>, pa: Array<V.Dir>, +ri: U32, +acc: V.Dir, +d: F64) -> Q1S:
  (m2, +mu) = mv
  q1_step_p(Array.get(V.Dir, p, ri), ptr, ent, m2, q, pa, ri, dmul(mu, acc), d)

def q1_step_sp(sr: S1R, ptr: Array<CRow>, m: Array<V.Dir>, p: Array<V.Dir>, q: Array<V.Dir>, +ri: U32, +d: F64) -> Q1S:
  S1R{ent2, pa2, +acc} = sr
  q1_step_m(Array.get(V.Dir, m, ri), ptr, ent2, p, q, pa2, ri, acc, d)

def q1_step_cr(rc: Array<CRow> & CRow, ent: Array<BE>, m: Array<V.Dir>, p: Array<V.Dir>, q: Array<V.Dir>, pa: Array<V.Dir>, +ri: U32, +stiff: Bool, +ks: F64, +ms: F64, +d: F64) -> Q1S:
  (ptr2, cr) = rc
  CRow{+off, +len} = cr
  q1_step_sp(spmv1_row(U32.to_nat(len), off, S1R{ent, pa, zdir()}, stiff, ks, ms), ptr2, m, p, q, ri, d)

def q1_rows(rem: Nat, +ri: U32, st: Q1S, +stiff: Bool, +ks: F64, +ms: F64) -> Q1S:
  match rem:
    case 0n: st
    case 1n+j:
      Q1S{ptr, ent, m, p, q, pa, +d} = st
      q1_rows(j, U32.add(ri, 1), q1_step_cr(Array.get(CRow, ptr, ri), ent, m, p, q, pa, ri, stiff, ks, ms, d), stiff, ks, ms)

def ch_q1_fin(st: Q1S, +base: U32, +nrow: U32, pc: Array<V.Dir>, x: Array<V.Dir>, r: Array<V.Dir>) -> AC1 & Array<V.Dir>:
  Q1S{ptr, ent, m, p, q, pa, +d} = st
  (AC1{CSR{base, nrow, ptr, ent, m, pc}, x, r, p, q, d}, pa)

def ch_q1_f(qc: Q1C, c: AC1, pa: Array<V.Dir>) -> AC1 & Array<V.Dir>:
  Q1C{+stiff, +ks, +ms} = qc
  AC1{csr, x, r, p, q, d0} = c
  CSR{+base, +nrow, ptr, ent, m, pc} = csr
  ch_q1_fin(q1_rows(U32.to_nat(nrow), 0, Q1S{ptr, ent, m, p, q, pa, 0.0f64}, stiff, ks, ms), base, nrow, pc, x, r)

def ch_d1_f(u: U32, c: AC1) -> AC1 & F64:
  AC1{csr, x, r, p, q, +d} = c
  (AC1{csr, x, r, p, q, d}, d)

def f64_add2(a: F64, b: F64) -> F64:
  F64.add(a, b)

type R1S is Type:
  R1S{ pc: Array<V.Dir>, x: Array<V.Dir>, r: Array<V.Dir>, p: Array<V.Dir>, q: Array<V.Dir>, d: F64 }

def r1_step_pc(pcg: Array<V.Dir> & V.Dir, x: Array<V.Dir>, r: Array<V.Dir>, p: Array<V.Dir>, q: Array<V.Dir>, +ri: U32, +al: F64, +na: F64, +xv: V.Dir, +rv: V.Dir, +pv: V.Dir, +qv: V.Dir, +d: F64) -> R1S:
  (pc2, +pcv) = pcg
  +r2 = S.dadd(rv, na, qv)
  +z2 = dmul(pcv, r2)
  R1S{pc2, Array.set(V.Dir, x, ri, S.dadd(xv, al, pv)), Array.set(V.Dir, r, ri, r2), p, Array.set(V.Dir, q, ri, z2), F64.add(d, S.dot(r2, z2))}

def r1_step_q(qg: Array<V.Dir> & V.Dir, pc: Array<V.Dir>, x: Array<V.Dir>, r: Array<V.Dir>, p: Array<V.Dir>, +ri: U32, +al: F64, +na: F64, +xv: V.Dir, +rv: V.Dir, +pv: V.Dir, +d: F64) -> R1S:
  (q2, +qv) = qg
  r1_step_pc(Array.get(V.Dir, pc, ri), x, r, p, q2, ri, al, na, xv, rv, pv, qv, d)

def r1_step_p(pg: Array<V.Dir> & V.Dir, pc: Array<V.Dir>, x: Array<V.Dir>, r: Array<V.Dir>, q: Array<V.Dir>, +ri: U32, +al: F64, +na: F64, +xv: V.Dir, +rv: V.Dir, +d: F64) -> R1S:
  (p2, +pv) = pg
  r1_step_q(Array.get(V.Dir, q, ri), pc, x, r, p2, ri, al, na, xv, rv, pv, d)

def r1_step_r(rg: Array<V.Dir> & V.Dir, pc: Array<V.Dir>, x: Array<V.Dir>, p: Array<V.Dir>, q: Array<V.Dir>, +ri: U32, +al: F64, +na: F64, +xv: V.Dir, +d: F64) -> R1S:
  (r2, +rv) = rg
  r1_step_p(Array.get(V.Dir, p, ri), pc, x, r2, q, ri, al, na, xv, rv, d)

def r1_step_x(xg: Array<V.Dir> & V.Dir, pc: Array<V.Dir>, r: Array<V.Dir>, p: Array<V.Dir>, q: Array<V.Dir>, +ri: U32, +al: F64, +na: F64, +d: F64) -> R1S:
  (x2, +xv) = xg
  r1_step_r(Array.get(V.Dir, r, ri), pc, x2, p, q, ri, al, na, xv, d)

def r1_rows(rem: Nat, +ri: U32, st: R1S, +al: F64, +na: F64) -> R1S:
  match rem:
    case 0n: st
    case 1n+j:
      R1S{pc, x, r, p, q, +d} = st
      r1_rows(j, U32.add(ri, 1), r1_step_x(Array.get(V.Dir, x, ri), pc, r, p, q, ri, al, na, d), al, na)

def ch_r1_fin(st: R1S, +base: U32, +nrow: U32, ptr: Array<CRow>, ent: Array<BE>, m: Array<V.Dir>) -> AC1:
  R1S{pc, x, r, p, q, +d} = st
  AC1{CSR{base, nrow, ptr, ent, m, pc}, x, r, p, q, d}

def ch_r1_f(rc: R1C, c: AC1) -> AC1:
  R1C{+al, +na} = rc
  AC1{csr, x, r, p, q, d0} = c
  CSR{+base, +nrow, ptr, ent, m, pc} = csr
  ch_r1_fin(r1_rows(U32.to_nat(nrow), 0, R1S{pc, x, r, p, q, 0.0f64}, al, na), base, nrow, ptr, ent, m)

def p1_step_q(qg: Array<V.Dir> & V.Dir, p: Array<V.Dir>, +ri: U32, +be: F64, +pv: V.Dir) -> Array<V.Dir> & Array<V.Dir>:
  (q2, +qv) = qg
  (Array.set(V.Dir, p, ri, S.dadd(qv, be, pv)), q2)

def p1_step_p(pg: Array<V.Dir> & V.Dir, q: Array<V.Dir>, +ri: U32, +be: F64) -> Array<V.Dir> & Array<V.Dir>:
  (p2, +pv) = pg
  p1_step_q(Array.get(V.Dir, q, ri), p2, ri, be, pv)

def p1_rows(rem: Nat, +ri: U32, pq: Array<V.Dir> & Array<V.Dir>, +be: F64) -> Array<V.Dir> & Array<V.Dir>:
  match rem:
    case 0n: pq
    case 1n+j:
      (p, q) = pq
      p1_rows(j, U32.add(ri, 1), p1_step_p(Array.get(V.Dir, p, ri), q, ri, be), be)

def ch_p1_fin(pq: Array<V.Dir> & Array<V.Dir>, csr: CSR, x: Array<V.Dir>, r: Array<V.Dir>, +d: F64) -> AC1:
  (p2, q2) = pq
  AC1{csr, x, r, p2, q2, d}

def ch_p1_f(be: F64, c: AC1) -> AC1:
  AC1{csr, x, r, p, q, +d} = c
  CSR{+base, +nrow, ptr, ent, m, pc} = csr
  ch_p1_fin(p1_rows(U32.to_nat(nrow), 0, (p, q), be), CSR{base, nrow, ptr, ent, m, pc}, x, r, d)

def copy_arr_step(g: Array<V.Dir> & V.Dir, dst: Array<V.Dir>, +di: U32) -> Array<V.Dir> & Array<V.Dir>:
  (src2, +v) = g
  (src2, Array.set(V.Dir, dst, di, v))

def copy_arr_go(rem: Nat, +si: U32, +di: U32, sd: Array<V.Dir> & Array<V.Dir>) -> Array<V.Dir> & Array<V.Dir>:
  match rem:
    case 0n: sd
    case 1n+j:
      (src, dst) = sd
      copy_arr_go(j, U32.add(si, 1), U32.add(di, 1), copy_arr_step(Array.get(V.Dir, src, si), dst, di))

def ch_gather1_fin(sd: Array<V.Dir> & Array<V.Dir>, csr: CSR, x: Array<V.Dir>, r: Array<V.Dir>, q: Array<V.Dir>, +d: F64) -> AC1 & Array<V.Dir>:
  (p2, pa2) = sd
  (AC1{csr, x, r, p2, q, d}, pa2)

def ch_gather1_f(u: U32, c: AC1, pa: Array<V.Dir>) -> AC1 & Array<V.Dir>:
  AC1{csr, x, r, p, q, +d} = c
  CSR{+base, +nrow, ptr, ent, m, pc} = csr
  ch_gather1_fin(copy_arr_go(U32.to_nat(nrow), 0, base, (p, pa)), CSR{base, nrow, ptr, ent, m, pc}, x, r, q, d)

type I1S is Type:
  I1S{ pc: Array<V.Dir>, r: Array<V.Dir>, p: Array<V.Dir>, ra: Array<V.Dir>, d: F64 }

def init1_step_pc(pcg: Array<V.Dir> & V.Dir, r: Array<V.Dir>, p: Array<V.Dir>, ra: Array<V.Dir>, +ri: U32, +rv: V.Dir, +d: F64) -> I1S:
  (pc2, +pcv) = pcg
  +zv = dmul(pcv, rv)
  I1S{pc2, Array.set(V.Dir, r, ri, rv), Array.set(V.Dir, p, ri, zv), ra, F64.add(d, S.dot(rv, zv))}

def init1_step_ra(rag: Array<V.Dir> & V.Dir, pc: Array<V.Dir>, r: Array<V.Dir>, p: Array<V.Dir>, +ri: U32, +d: F64) -> I1S:
  (ra2, +rv) = rag
  init1_step_pc(Array.get(V.Dir, pc, ri), r, p, ra2, ri, rv, d)

def init1_rows(rem: Nat, +ri: U32, +gi: U32, st: I1S) -> I1S:
  match rem:
    case 0n: st
    case 1n+j:
      I1S{pc, r, p, ra, +d} = st
      init1_rows(j, U32.add(ri, 1), U32.add(gi, 1), init1_step_ra(Array.get(V.Dir, ra, gi), pc, r, p, ri, d))

def ch_init1_fin(st: I1S, +base: U32, +nrow: U32, ptr: Array<CRow>, ent: Array<BE>, m: Array<V.Dir>) -> AC1 & Array<V.Dir>:
  I1S{pc, r, p, ra, +d} = st
  +dep = arr_dep(nrow)
  (AC1{CSR{base, nrow, ptr, ent, m, pc}, Array.new(V.Dir, dep, zdir()), r, p, Array.new(V.Dir, dep, zdir()), d}, ra)

def ch_init1_f(u: U32, csr: CSR, ra: Array<V.Dir>) -> AC1 & Array<V.Dir>:
  CSR{+base, +nrow, ptr, ent, m, pc} = csr
  +dep = arr_dep(nrow)
  ch_init1_fin(init1_rows(U32.to_nat(nrow), 0, base, I1S{pc, Array.new(V.Dir, dep, zdir()), Array.new(V.Dir, dep, zdir()), ra, 0.0f64}), base, nrow, ptr, ent, m)

type P1S is Type:
  P1S{ done: Bool, t: T2<T2<T2<T2<AC1>>>>, pa: Array<V.Dir>, rz: F64 }

def apcg1_pack(g: T2<T2<T2<T2<AC1>>>> & Array<V.Dir>, +rz2: F64) -> P1S:
  (t3, pa2) = g
  P1S{False{}, t3, pa2, rz2}

def apcg1_done(done2: Bool, t2: T2<T2<T2<T2<AC1>>>>, pa: Array<V.Dir>, +rz: F64, +rz2: F64) -> P1S:
  match done2:
    case True{}: P1S{True{}, t2, pa, rz2}
    case False{}: apcg1_pack(t16_seq(~AC1, ~U32, ~AC1, ~Array<V.Dir>, ~ch_gather1_f, 0, t16_map(~AC1, ~F64, ~AC1, ~ch_p1_f, sdiv(rz2, rz), t2), pa), rz2)

def apcg1_s2(r2: T2<T2<T2<T2<AC1>>>> & F64, pa: Array<V.Dir>, +rz: F64, +tol: F64) -> P1S:
  (t2, +rz2) = r2
  apcg1_done(F64.is_le(rz2, tol), t2, pa, rz, rz2)

def apcg1_s1(rq: T2<T2<T2<T2<AC1>>>> & F64, pa: Array<V.Dir>, +rz: F64, +tol: F64) -> P1S:
  (t1, +pq) = rq
  +al = sdiv(rz, pq)
  apcg1_s2(t16_red(~AC1, ~U32, ~AC1, ~F64, ~ch_d1_f, ~f64_add2, 0, t16_map(~AC1, ~R1C, ~AC1, ~ch_r1_f, R1C{al, F64.neg(al)}, t1)), pa, rz, tol)

def apcg1_s0(r: T2<T2<T2<T2<AC1>>>> & Array<V.Dir>, +rz: F64, +tol: F64) -> P1S:
  (t1, pa1) = r
  apcg1_s1(t16_red(~AC1, ~U32, ~AC1, ~F64, ~ch_d1_f, ~f64_add2, 0, t1), pa1, rz, tol)

def arr_x_rev(rem: Nat, +i: U32, r: Array<V.Dir> & V.Dir, +acc: List<&2, F64>) -> List<&2, F64>:
  match rem:
    case 0n:
      (a, +v) = r
      S.dx(v) <> S.dy(v) <> S.dz(v) <> acc
    case 1n+j:
      (a, +v) = r
      +p = U32.sub(i, 1)
      arr_x_rev(j, p, Array.get(V.Dir, a, p), S.dx(v) <> S.dy(v) <> S.dz(v) <> acc)

def ch_extract_x1_go(nr: Nat, x: Array<V.Dir>, +acc: List<&2, F64>) -> List<&2, F64>:
  match nr:
    case 0n: acc
    case 1n+(+j):
      +last = U32.from_nat(j)
      arr_x_rev(j, last, Array.get(V.Dir, x, last), acc)

def ch_extract_x1(c: AC1, +acc: List<&2, F64>) -> List<&2, F64>:
  AC1{csr, x, r, p, q, d} = c
  CSR{base, +nrow, ptr, ent, m, pc} = csr
  ch_extract_x1_go(U32.to_nat(nrow), x, acc)

def t2_ext_x1(t: T2<AC1>, +acc: List<&2, F64>) -> List<&2, F64>:
  T2{a, b} = t
  ch_extract_x1(a, ch_extract_x1(b, acc))

def t4_ext_x1(t: T2<T2<AC1>>, +acc: List<&2, F64>) -> List<&2, F64>:
  T2{a, b} = t
  t2_ext_x1(a, t2_ext_x1(b, acc))

def t8_ext_x1(t: T2<T2<T2<AC1>>>, +acc: List<&2, F64>) -> List<&2, F64>:
  T2{a, b} = t
  t4_ext_x1(a, t4_ext_x1(b, acc))

def t16_ext_x1(t: T2<T2<T2<T2<AC1>>>>) -> List<&2, F64>:
  T2{a, b} = t
  t8_ext_x1(a, t8_ext_x1(b, []))

def apcg1_run(f: Nat, st: P1S, +qc: Q1C, +tol: F64) -> P1S:
  match f:
    case 0n: st
    case 1n+g:
      P1S{done, t, pa, +rz} = st
      match done:
        case True{}: P1S{True{}, t, pa, rz}
        case False{}: apcg1_run(g, apcg1_s0(t16_arr(~AC1, ~Q1C, ~AC1, ~V.Dir, ~ch_q1_f, qc, t, pa), rz, tol), qc, tol)

def asolve1_fin(st: P1S) -> SV:
  P1S{done, t, pa, +rz} = st
  SV{[t16_ext_x1(t)], F64.max(rz, 0.0f64)}

def asolve1_go(g: T2<T2<T2<T2<AC1>>>> & Array<V.Dir>, +n: Nat, +ks: F64, +ms: F64, +rz0: F64, +rtol: F64) -> SV:
  (t, pa) = g
  asolve1_fin(apcg1_run(n, P1S{False{}, t, pa, rz0}, Q1C{Bool.not(F64.is_eq(ks, 0.0f64)), ks, ms}, F64.mul(F64.mul(rtol, rtol), F64.max(rz0, 0.0f64))))

def asolve1_s(s: T2<T2<T2<T2<AC1>>>> & F64, +nn: U32, +n: Nat, +ks: F64, +ms: F64, +rtol: F64) -> SV:
  (t0, +rz0) = s
  asolve1_go(t16_seq(~AC1, ~U32, ~AC1, ~Array<V.Dir>, ~ch_gather1_f, 0, t0, Array.new(V.Dir, arr_dep(nn), zdir())), n, ks, ms, rz0, rtol)

def asolve1_init(ir: T2<T2<T2<T2<AC1>>>> & Array<V.Dir>, +nn: U32, +n: Nat, +ks: F64, +ms: F64, +rtol: F64) -> SV:
  (t0, ra) = ir
  asolve1_s(t16_red(~AC1, ~U32, ~AC1, ~F64, ~ch_d1_f, ~f64_add2, 0, t0), nn, n, ks, ms, rtol)

def asolve1_arr(+fm: FM, +mask: List<&2, F64>, +pc: List<&2, F64>, +rhs: List<&2, F64>, +n: Nat, +rtol: F64) -> SV:
  FM{+nn, +rows, +rho, +sg} = fm
  asolve1_init(t16_arr(~CSR, ~U32, ~AC1, ~V.Dir, ~ch_init1_f, 0, csr_tree_of(nn, rows, mask, pc), dirs_to_arr(trip(rhs), nn)), nn, n, 1.0f64, F64.mul(sg, rho), rtol)


def spmvk_col_w(wg: Array<V.Dir> & V.Dir, x: Array<V.Dir>, +qi: U32, +stiff: Bool, +sk: M9, +km: F64, +u: V.Dir) -> Array<V.Dir> & Array<V.Dir>:
  (q2, +w) = wg
  (x, Array.set(V.Dir, q2, qi, m9_mac_p(stiff, sk, km, u, w)))

def spmvk_col_u(ug: Array<V.Dir> & V.Dir, q: Array<V.Dir>, +qi: U32, +stiff: Bool, +sk: M9, +km: F64) -> Array<V.Dir> & Array<V.Dir>:
  (x2, +u) = ug
  spmvk_col_w(Array.get(V.Dir, q, qi), x2, qi, stiff, sk, km, u)

def spmvk_cols(rem: Nat, +pi: U32, +qi: U32, xq: Array<V.Dir> & Array<V.Dir>, +stiff: Bool, +sk: M9, +km: F64) -> Array<V.Dir> & Array<V.Dir>:
  match rem:
    case 0n: xq
    case 1n+j:
      (x, q) = xq
      spmvk_cols(j, U32.add(pi, 1), U32.add(qi, 1), spmvk_col_u(Array.get(V.Dir, x, pi), q, qi, stiff, sk, km), stiff, sk, km)

type SKR is Type:
  SKR{ ent: Array<BE>, x: Array<V.Dir>, q: Array<V.Dir> }

def spmvk_ent_fin(xq: Array<V.Dir> & Array<V.Dir>, ent: Array<BE>) -> SKR:
  (x2, q2) = xq
  SKR{ent, x2, q2}

def spmvk_ent(re: Array<BE> & BE, x: Array<V.Dir>, q: Array<V.Dir>, +qoff: U32, +k: Nat, +ku: U32, +stiff: Bool, +ks: F64, +ms: F64) -> SKR:
  (ent2, e) = re
  BE{rr, +c, +k9, +m} = e
  spmvk_ent_fin(spmvk_cols(k, U32.mul(c, ku), qoff, (x, q), stiff, m9_pre(stiff, k9, ks), F64.mul(ms, m)), ent2)

def spmvk_row(rem: Nat, +idx: U32, st: SKR, +qoff: U32, +k: Nat, +ku: U32, +stiff: Bool, +ks: F64, +ms: F64) -> SKR:
  match rem:
    case 0n: st
    case 1n+j:
      SKR{ent, x, q} = st
      spmvk_row(j, U32.add(idx, 1), spmvk_ent(Array.get(BE, ent, idx), x, q, qoff, k, ku, stiff, ks, ms), qoff, k, ku, stiff, ks, ms)

def zero_dirs(rem: Nat, +i: U32, a: Array<V.Dir>) -> Array<V.Dir>:
  match rem:
    case 0n: a
    case 1n+j: zero_dirs(j, U32.add(i, 1), Array.set(V.Dir, a, i, zdir()))

def zero_f64s(rem: Nat, +i: U32, a: Array<F64>) -> Array<F64>:
  match rem:
    case 0n: a
    case 1n+j: zero_f64s(j, U32.add(i, 1), Array.set(F64, a, i, 0.0f64))

def mask_row_rev(rem: Nat, +i: U32, g: Array<V.Dir> & V.Dir, +mv: V.Dir, +acc: List<&2, V.Dir>) -> Array<V.Dir> & List<&2, V.Dir>:
  match rem:
    case 0n:
      (q, +v) = g
      (q, dmul(mv, v) <> acc)
    case 1n+j:
      (q, +v) = g
      +p = U32.sub(i, 1)
      mask_row_rev(j, p, Array.get(V.Dir, q, p), mv, dmul(mv, v) <> acc)

def mask_row_out(k: Nat, q: Array<V.Dir>, +mv: V.Dir) -> Array<V.Dir> & List<&2, V.Dir>:
  match k:
    case 0n: (q, [])
    case 1n+(+j):
      +last = U32.from_nat(j)
      mask_row_rev(j, last, Array.get(V.Dir, q, last), mv, [])

type OKC is Data:
  OKC{ k: Nat, ku: U32, stiff: Bool, ks: F64, ms: F64 }

type OKS is Type:
  OKS{ ptr: Array<CRow>, ent: Array<BE>, m: Array<V.Dir>, x: Array<V.Dir>, q: Array<V.Dir>, out: List<&2, List<&2, V.Dir>> }

def opk_step_out(ql: Array<V.Dir> & List<&2, V.Dir>, ptr: Array<CRow>, ent: Array<BE>, m: Array<V.Dir>, x: Array<V.Dir>, +out: List<&2, List<&2, V.Dir>>) -> OKS:
  (q2, +row) = ql
  OKS{ptr, ent, m, x, q2, row <> out}

def opk_step_m(mg: Array<V.Dir> & V.Dir, ptr: Array<CRow>, ent: Array<BE>, x: Array<V.Dir>, q: Array<V.Dir>, +k: Nat, +out: List<&2, List<&2, V.Dir>>) -> OKS:
  (m2, +mv) = mg
  opk_step_out(mask_row_out(k, q, mv), ptr, ent, m2, x, out)

def opk_step_sp(sr: SKR, ptr: Array<CRow>, m: Array<V.Dir>, +ri: U32, +k: Nat, +out: List<&2, List<&2, V.Dir>>) -> OKS:
  SKR{ent2, x2, q2} = sr
  opk_step_m(Array.get(V.Dir, m, ri), ptr, ent2, x2, q2, k, out)

def opk_step_cr(rc: Array<CRow> & CRow, ent: Array<BE>, m: Array<V.Dir>, x: Array<V.Dir>, q: Array<V.Dir>, +ri: U32, +k: Nat, +ku: U32, +stiff: Bool, +ks: F64, +ms: F64, +out: List<&2, List<&2, V.Dir>>) -> OKS:
  (ptr2, cr) = rc
  CRow{+off, +len} = cr
  opk_step_sp(spmvk_row(U32.to_nat(len), off, SKR{ent, x, zero_dirs(k, 0, q)}, 0, k, ku, stiff, ks, ms), ptr2, m, ri, k, out)

def opk_rows(rem: Nat, +ri: U32, st: OKS, +k: Nat, +ku: U32, +stiff: Bool, +ks: F64, +ms: F64) -> OKS:
  match rem:
    case 0n: st
    case 1n+j:
      OKS{ptr, ent, m, x, q, +out} = st
      opk_rows(j, U32.add(ri, 1), opk_step_cr(Array.get(CRow, ptr, ri), ent, m, x, q, ri, k, ku, stiff, ks, ms, out), k, ku, stiff, ks, ms)

type CSRO is Type:
  CSRO{ csr: CSR, out: List<&2, List<&2, V.Dir>> }

def ch_opk_fin(st: OKS, +base: U32, +nrow: U32, pc: Array<V.Dir>) -> CSRO & Array<V.Dir>:
  OKS{ptr, ent, m, x, q, +out} = st
  (CSRO{CSR{base, nrow, ptr, ent, m, pc}, List.reverse(&2, List<&2, V.Dir>, out)}, x)

def ch_opk_f(c: OKC, csr: CSR, x: Array<V.Dir>) -> CSRO & Array<V.Dir>:
  OKC{+k, +ku, +stiff, +ks, +ms} = c
  CSR{+base, +nrow, ptr, ent, m, pc} = csr
  ch_opk_fin(opk_rows(U32.to_nat(nrow), 0, OKS{ptr, ent, m, x, Array.new(V.Dir, arr_dep(ku), zdir()), []}, k, ku, stiff, ks, ms), base, nrow, pc)

def csro_un_f(u: U32, co: CSRO) -> CSR & List<&2, List<&2, List<&2, V.Dir>>>:
  CSRO{csr, +out} = co
  (csr, [out])

def chs_cat(a: List<&2, List<&2, List<&2, V.Dir>>>, b: List<&2, List<&2, List<&2, V.Dir>>>) -> List<&2, List<&2, List<&2, V.Dir>>>:
  List.append(&2, List<&2, List<&2, V.Dir>>, a, b)

def scatter_row(vs: List<&2, V.Dir>, +off: U32, +mv: V.Dir, x: Array<V.Dir>) -> Array<V.Dir>:
  match vs:
    case []: x
    case +v <> +t: scatter_row(t, U32.add(off, 1), mv, Array.set(V.Dir, x, off, dmul(mv, v)))

def scatter_rows_m(mg: Array<V.Dir> & V.Dir, +row: List<&2, V.Dir>, +off: U32, x: Array<V.Dir>) -> Array<V.Dir> & Array<V.Dir>:
  (m2, +mv) = mg
  (m2, scatter_row(row, off, mv, x))

def scatter_rows(rows: List<&2, List<&2, V.Dir>>, +ri: U32, +gi: U32, +ku: U32, mx: Array<V.Dir> & Array<V.Dir>) -> Array<V.Dir> & Array<V.Dir>:
  match rows:
    case []: mx
    case +r <> +t:
      (m, x) = mx
      scatter_rows(t, U32.add(ri, 1), U32.add(gi, ku), ku, scatter_rows_m(Array.get(V.Dir, m, ri), r, gi, x))

type ScS is Type:
  ScS{ rem: List<&2, List<&2, List<&2, V.Dir>>>, x: Array<V.Dir> }

def ch_sc_fin(mx: Array<V.Dir> & Array<V.Dir>, +base: U32, +nrow: U32, ptr: Array<CRow>, ent: Array<BE>, pc: Array<V.Dir>, +tail: List<&2, List<&2, List<&2, V.Dir>>>) -> CSR & ScS:
  (m2, x2) = mx
  (CSR{base, nrow, ptr, ent, m2, pc}, ScS{tail, x2})

def ch_sc_run(+ku: U32, csr: CSR, st: ScS) -> CSR & ScS:
  CSR{+base, +nrow, ptr, ent, m, pc} = csr
  ScS{rem, x} = st
  match rem:
    case []: (CSR{base, nrow, ptr, ent, m, pc}, ScS{[], x})
    case +chunk <> +tail: ch_sc_fin(scatter_rows(chunk, 0, U32.mul(base, ku), ku, (m, x)), base, nrow, ptr, ent, pc, tail)

def ch_sc_f(ku: U32, csr: CSR, st: ScS) -> CSR & ScS:
  ch_sc_run(ku, csr, st)

def ac_op_fin(res: T2<T2<T2<T2<CSRO>>>> & Array<V.Dir>) -> T2<T2<T2<T2<CSR>>>> & List<&2, List<&2, List<&2, V.Dir>>>:
  (t, x) = res
  t16_red(~CSRO, ~U32, ~CSR, ~List<&2, List<&2, List<&2, V.Dir>>>, ~csro_un_f, ~chs_cat, 0, t)

def ac_op_go(sr: T2<T2<T2<T2<CSR>>>> & ScS, +k: Nat, +ku: U32, +ks: F64, +ms: F64) -> T2<T2<T2<T2<CSR>>>> & List<&2, List<&2, List<&2, V.Dir>>>:
  (csr2, sc) = sr
  ScS{rem, x_all} = sc
  ac_op_fin(t16_arr(~CSR, ~OKC, ~CSRO, ~V.Dir, ~ch_opk_f, OKC{k, ku, Bool.not(F64.is_eq(ks, 0.0f64)), ks, ms}, csr2, x_all))

def row_w(xs: List<&2, List<&2, V.Dir>>) -> Nat:
  match xs:
    case []: 0n
    case +r <> t: List.length(&2, V.Dir, r)

def cb_w(cs: List<&2, List<&2, List<&2, V.Dir>>>) -> Nat:
  match cs:
    case []: 0n
    case +c <> +t: Nat.max(row_w(c), cb_w(t))

def ac_op(csr: T2<T2<T2<T2<CSR>>>>, +nn: U32, +ks: F64, +ms: F64, +xs: List<&2, List<&2, List<&2, V.Dir>>>) -> T2<T2<T2<T2<CSR>>>> & List<&2, List<&2, List<&2, V.Dir>>>:
  +k = cb_w(xs)
  +ku = U32.from_nat(k)
  ac_op_go(t16_seq(~CSR, ~U32, ~CSR, ~ScS, ~ch_sc_f, ku, csr, ScS{xs, Array.new(V.Dir, arr_dep(U32.mul(nn, ku)), zdir())}), k, ku, ks, ms)


type ACK is Type:
  ACK{ csr: CSR, x: Array<V.Dir>, r: Array<V.Dir>, p: Array<V.Dir>, q: Array<V.Dir>, d: Array<F64> }

type QKM is Type:
  QKM{ p: Array<V.Dir>, q: Array<V.Dir>, d: Array<F64> }

def qk_md_d(dg: Array<F64> & F64, p: Array<V.Dir>, q: Array<V.Dir>, +j: U32, +dotv: F64) -> QKM:
  (d2, +dv) = dg
  QKM{p, q, Array.set(F64, d2, j, F64.add(dv, dotv))}

def qk_md_p(pg: Array<V.Dir> & V.Dir, q: Array<V.Dir>, d: Array<F64>, +j: U32, +qv: V.Dir) -> QKM:
  (p2, +pv) = pg
  qk_md_d(Array.get(F64, d, j), p2, q, j, S.dot(pv, qv))

def qk_md_q(qg: Array<V.Dir> & V.Dir, p: Array<V.Dir>, d: Array<F64>, +idx: U32, +j: U32, +mv: V.Dir) -> QKM:
  (q2, +qv0) = qg
  +qv = dmul(mv, qv0)
  qk_md_p(Array.get(V.Dir, p, idx), Array.set(V.Dir, q2, idx, qv), d, j, qv)

def qk_mask_dot(rem: Nat, +idx: U32, +j: U32, st: QKM, +mv: V.Dir) -> QKM:
  match rem:
    case 0n: st
    case 1n+r2:
      QKM{p, q, d} = st
      qk_mask_dot(r2, U32.add(idx, 1), U32.add(j, 1), qk_md_q(Array.get(V.Dir, q, idx), p, d, idx, j, mv), mv)

type QKS is Type:
  QKS{ ptr: Array<CRow>, ent: Array<BE>, m: Array<V.Dir>, p: Array<V.Dir>, q: Array<V.Dir>, pa: Array<V.Dir>, d: Array<F64> }

def qk_step_fin(qm: QKM, ptr: Array<CRow>, ent: Array<BE>, m: Array<V.Dir>, pa: Array<V.Dir>) -> QKS:
  QKM{p2, q2, d2} = qm
  QKS{ptr, ent, m, p2, q2, pa, d2}

def qk_step_m(mg: Array<V.Dir> & V.Dir, ptr: Array<CRow>, ent: Array<BE>, p: Array<V.Dir>, q: Array<V.Dir>, pa: Array<V.Dir>, d: Array<F64>, +qoff: U32, +k: Nat) -> QKS:
  (m2, +mv) = mg
  qk_step_fin(qk_mask_dot(k, qoff, 0, QKM{p, q, d}, mv), ptr, ent, m2, pa)

def qk_step_sp(sr: SKR, ptr: Array<CRow>, m: Array<V.Dir>, p: Array<V.Dir>, d: Array<F64>, +ri: U32, +qoff: U32, +k: Nat) -> QKS:
  SKR{ent2, pa2, q2} = sr
  qk_step_m(Array.get(V.Dir, m, ri), ptr, ent2, p, q2, pa2, d, qoff, k)

def qk_step_cr(rc: Array<CRow> & CRow, ent: Array<BE>, m: Array<V.Dir>, p: Array<V.Dir>, q: Array<V.Dir>, pa: Array<V.Dir>, d: Array<F64>, +ri: U32, +qoff: U32, +k: Nat, +ku: U32, +stiff: Bool, +ks: F64, +ms: F64) -> QKS:
  (ptr2, cr) = rc
  CRow{+off, +len} = cr
  qk_step_sp(spmvk_row(U32.to_nat(len), off, SKR{ent, pa, zero_dirs(k, qoff, q)}, qoff, k, ku, stiff, ks, ms), ptr2, m, p, d, ri, qoff, k)

def qk_rows(rem: Nat, +ri: U32, +qoff: U32, st: QKS, +k: Nat, +ku: U32, +stiff: Bool, +ks: F64, +ms: F64) -> QKS:
  match rem:
    case 0n: st
    case 1n+j:
      QKS{ptr, ent, m, p, q, pa, d} = st
      qk_rows(j, U32.add(ri, 1), U32.add(qoff, ku), qk_step_cr(Array.get(CRow, ptr, ri), ent, m, p, q, pa, d, ri, qoff, k, ku, stiff, ks, ms), k, ku, stiff, ks, ms)

def ch_qk_fin(st: QKS, +base: U32, +nrow: U32, pc: Array<V.Dir>, x: Array<V.Dir>, r: Array<V.Dir>) -> ACK & Array<V.Dir>:
  QKS{ptr, ent, m, p, q, pa, d} = st
  (ACK{CSR{base, nrow, ptr, ent, m, pc}, x, r, p, q, d}, pa)

def ch_qk_f(c: OKC, ac: ACK, pa: Array<V.Dir>) -> ACK & Array<V.Dir>:
  OKC{+k, +ku, +stiff, +ks, +ms} = c
  ACK{csr, x, r, p, q, d} = ac
  CSR{+base, +nrow, ptr, ent, m, pc} = csr
  ch_qk_fin(qk_rows(U32.to_nat(nrow), 0, 0, QKS{ptr, ent, m, p, q, pa, zero_f64s(k, 0, d)}, k, ku, stiff, ks, ms), base, nrow, pc, x, r)

def ch_sumk_fin(dl: Array<F64> & List<&2, F64>, csr: CSR, x: Array<V.Dir>, r: Array<V.Dir>, p: Array<V.Dir>, q: Array<V.Dir>) -> ACK & List<&2, F64>:
  (d2, +ls) = dl
  (ACK{csr, x, r, p, q, d2}, ls)

def ch_sumk_f(k: Nat, ac: ACK) -> ACK & List<&2, F64>:
  ACK{csr, x, r, p, q, d} = ac
  ch_sumk_fin(arr_to_f64s(k, d), csr, x, r, p, q)

type RKC is Type:
  RKC{ x: Array<V.Dir>, r: Array<V.Dir>, p: Array<V.Dir>, q: Array<V.Dir>, d: Array<F64>, al: Array<F64> }

def rk_col_d(dg: Array<F64> & F64, x: Array<V.Dir>, r: Array<V.Dir>, p: Array<V.Dir>, q: Array<V.Dir>, al: Array<F64>, +j: U32, +dotv: F64) -> RKC:
  (d2, +dv) = dg
  RKC{x, r, p, q, Array.set(F64, d2, j, F64.add(dv, dotv)), al}

def rk_col_al(alg: Array<F64> & F64, x: Array<V.Dir>, r: Array<V.Dir>, p: Array<V.Dir>, q: Array<V.Dir>, d: Array<F64>, +idx: U32, +j: U32, +pcv: V.Dir, +xv: V.Dir, +rv: V.Dir, +pv: V.Dir, +qv: V.Dir) -> RKC:
  (al2, +alv) = alg
  +r2 = S.dadd(rv, F64.neg(alv), qv)
  +z2 = dmul(pcv, r2)
  rk_col_d(Array.get(F64, d, j), Array.set(V.Dir, x, idx, S.dadd(xv, alv, pv)), Array.set(V.Dir, r, idx, r2), p, Array.set(V.Dir, q, idx, z2), al2, j, S.dot(r2, z2))

def rk_col_q(qg: Array<V.Dir> & V.Dir, x: Array<V.Dir>, r: Array<V.Dir>, p: Array<V.Dir>, d: Array<F64>, al: Array<F64>, +idx: U32, +j: U32, +pcv: V.Dir, +xv: V.Dir, +rv: V.Dir, +pv: V.Dir) -> RKC:
  (q2, +qv) = qg
  rk_col_al(Array.get(F64, al, j), x, r, p, q2, d, idx, j, pcv, xv, rv, pv, qv)

def rk_col_p(pg: Array<V.Dir> & V.Dir, x: Array<V.Dir>, r: Array<V.Dir>, q: Array<V.Dir>, d: Array<F64>, al: Array<F64>, +idx: U32, +j: U32, +pcv: V.Dir, +xv: V.Dir, +rv: V.Dir) -> RKC:
  (p2, +pv) = pg
  rk_col_q(Array.get(V.Dir, q, idx), x, r, p2, d, al, idx, j, pcv, xv, rv, pv)

def rk_col_r(rg: Array<V.Dir> & V.Dir, x: Array<V.Dir>, p: Array<V.Dir>, q: Array<V.Dir>, d: Array<F64>, al: Array<F64>, +idx: U32, +j: U32, +pcv: V.Dir, +xv: V.Dir) -> RKC:
  (r2, +rv) = rg
  rk_col_p(Array.get(V.Dir, p, idx), x, r2, q, d, al, idx, j, pcv, xv, rv)

def rk_col_x(xg: Array<V.Dir> & V.Dir, r: Array<V.Dir>, p: Array<V.Dir>, q: Array<V.Dir>, d: Array<F64>, al: Array<F64>, +idx: U32, +j: U32, +pcv: V.Dir) -> RKC:
  (x2, +xv) = xg
  rk_col_r(Array.get(V.Dir, r, idx), x2, p, q, d, al, idx, j, pcv, xv)

def rk_cols(rem: Nat, +idx: U32, +j: U32, st: RKC, +pcv: V.Dir) -> RKC:
  match rem:
    case 0n: st
    case 1n+r2:
      RKC{x, r, p, q, d, al} = st
      rk_cols(r2, U32.add(idx, 1), U32.add(j, 1), rk_col_x(Array.get(V.Dir, x, idx), r, p, q, d, al, idx, j, pcv), pcv)

type RKS is Type:
  RKS{ pc: Array<V.Dir>, x: Array<V.Dir>, r: Array<V.Dir>, p: Array<V.Dir>, q: Array<V.Dir>, d: Array<F64>, al: Array<F64> }

def rk_row_fin(rc: RKC, pc: Array<V.Dir>) -> RKS:
  RKC{x, r, p, q, d, al} = rc
  RKS{pc, x, r, p, q, d, al}

def rk_row_pc(pcg: Array<V.Dir> & V.Dir, x: Array<V.Dir>, r: Array<V.Dir>, p: Array<V.Dir>, q: Array<V.Dir>, d: Array<F64>, al: Array<F64>, +off: U32, +k: Nat) -> RKS:
  (pc2, +pcv) = pcg
  rk_row_fin(rk_cols(k, off, 0, RKC{x, r, p, q, d, al}, pcv), pc2)

def rk_rows(rem: Nat, +ri: U32, +off: U32, st: RKS, +k: Nat, +ku: U32) -> RKS:
  match rem:
    case 0n: st
    case 1n+j:
      RKS{pc, x, r, p, q, d, al} = st
      rk_rows(j, U32.add(ri, 1), U32.add(off, ku), rk_row_pc(Array.get(V.Dir, pc, ri), x, r, p, q, d, al, off, k), k, ku)

def ch_rk_fin(st: RKS, +base: U32, +nrow: U32, ptr: Array<CRow>, ent: Array<BE>, m: Array<V.Dir>) -> ACK:
  RKS{pc, x, r, p, q, d, al} = st
  ACK{CSR{base, nrow, ptr, ent, m, pc}, x, r, p, q, d}

type VKC is Data:
  VKC{ vs: List<&2, F64>, k: Nat, ku: U32 }

def ch_rk_f(c: VKC, ac: ACK) -> ACK:
  VKC{+al, +k, +ku} = c
  ACK{csr, x, r, p, q, d} = ac
  CSR{+base, +nrow, ptr, ent, m, pc} = csr
  ch_rk_fin(rk_rows(U32.to_nat(nrow), 0, 0, RKS{pc, x, r, p, q, zero_f64s(k, 0, d), f64s_to_arr(al, ku)}, k, ku), base, nrow, ptr, ent, m)

type PKC is Type:
  PKC{ p: Array<V.Dir>, q: Array<V.Dir>, be: Array<F64> }

def pk_col_be(beg: Array<F64> & F64, p: Array<V.Dir>, q: Array<V.Dir>, +idx: U32, +pv: V.Dir, +qv: V.Dir) -> PKC:
  (be2, +bev) = beg
  PKC{Array.set(V.Dir, p, idx, S.dadd(qv, bev, pv)), q, be2}

def pk_col_q(qg: Array<V.Dir> & V.Dir, p: Array<V.Dir>, be: Array<F64>, +idx: U32, +j: U32, +pv: V.Dir) -> PKC:
  (q2, +qv) = qg
  pk_col_be(Array.get(F64, be, j), p, q2, idx, pv, qv)

def pk_col_p(pg: Array<V.Dir> & V.Dir, q: Array<V.Dir>, be: Array<F64>, +idx: U32, +j: U32) -> PKC:
  (p2, +pv) = pg
  pk_col_q(Array.get(V.Dir, q, idx), p2, be, idx, j, pv)

def pk_cols(rem: Nat, +idx: U32, +j: U32, st: PKC) -> PKC:
  match rem:
    case 0n: st
    case 1n+r2:
      PKC{p, q, be} = st
      pk_cols(r2, U32.add(idx, 1), U32.add(j, 1), pk_col_p(Array.get(V.Dir, p, idx), q, be, idx, j))

def pk_rows(rem: Nat, +off: U32, st: PKC, +k: Nat, +ku: U32) -> PKC:
  match rem:
    case 0n: st
    case 1n+j: pk_rows(j, U32.add(off, ku), pk_cols(k, off, 0, st), k, ku)

def ch_pk_fin(st: PKC, csr: CSR, x: Array<V.Dir>, r: Array<V.Dir>, d: Array<F64>) -> ACK:
  PKC{p2, q2, be} = st
  ACK{csr, x, r, p2, q2, d}

def ch_pk_f(c: VKC, ac: ACK) -> ACK:
  VKC{+be, +k, +ku} = c
  ACK{csr, x, r, p, q, d} = ac
  CSR{+base, +nrow, ptr, ent, m, pc} = csr
  ch_pk_fin(pk_rows(U32.to_nat(nrow), 0, PKC{p, q, f64s_to_arr(be, ku)}, k, ku), CSR{base, nrow, ptr, ent, m, pc}, x, r, d)

def ch_gatherk_fin(sd: Array<V.Dir> & Array<V.Dir>, csr: CSR, x: Array<V.Dir>, r: Array<V.Dir>, q: Array<V.Dir>, d: Array<F64>) -> ACK & Array<V.Dir>:
  (p2, pa2) = sd
  (ACK{csr, x, r, p2, q, d}, pa2)

def ch_gatherk_run(+ku: U32, ac: ACK, pa: Array<V.Dir>) -> ACK & Array<V.Dir>:
  ACK{csr, x, r, p, q, d} = ac
  CSR{+base, +nrow, ptr, ent, m, pc} = csr
  ch_gatherk_fin(copy_arr_go(U32.to_nat(U32.mul(nrow, ku)), 0, U32.mul(base, ku), (p, pa)), CSR{base, nrow, ptr, ent, m, pc}, x, r, q, d)

def ch_gatherk_f(ku: U32, ac: ACK, pa: Array<V.Dir>) -> ACK & Array<V.Dir>:
  ch_gatherk_run(ku, ac, pa)

type IKS is Type:
  IKS{ pc: Array<V.Dir>, r: Array<V.Dir>, p: Array<V.Dir>, d: Array<F64> }

def ik_col_d(dg: Array<F64> & F64, pc: Array<V.Dir>, r: Array<V.Dir>, p: Array<V.Dir>, +j: U32, +dotv: F64) -> IKS:
  (d2, +dv) = dg
  IKS{pc, r, p, Array.set(F64, d2, j, F64.add(dv, dotv))}

def ik_cols(vs: List<&2, V.Dir>, +idx: U32, +j: U32, st: IKS, +pcv: V.Dir) -> IKS:
  match vs:
    case []: st
    case +rv <> +t:
      IKS{pc, r, p, d} = st
      +zv = dmul(pcv, rv)
      ik_cols(t, U32.add(idx, 1), U32.add(j, 1), ik_col_d(Array.get(F64, d, j), pc, Array.set(V.Dir, r, idx, rv), Array.set(V.Dir, p, idx, zv), j, S.dot(rv, zv)), pcv)

def ik_row_pc(pcg: Array<V.Dir> & V.Dir, +row: List<&2, V.Dir>, r: Array<V.Dir>, p: Array<V.Dir>, d: Array<F64>, +off: U32) -> IKS:
  (pc2, +pcv) = pcg
  ik_cols(row, off, 0, IKS{pc2, r, p, d}, pcv)

def ik_rows(rows: List<&2, List<&2, V.Dir>>, +ri: U32, +off: U32, +ku: U32, st: IKS) -> IKS:
  match rows:
    case []: st
    case +row <> +t:
      IKS{pc, r, p, d} = st
      ik_rows(t, U32.add(ri, 1), U32.add(off, ku), ku, ik_row_pc(Array.get(V.Dir, pc, ri), row, r, p, d, off))

def ch_initk_fin(st: IKS, +base: U32, +nrow: U32, ptr: Array<CRow>, ent: Array<BE>, m: Array<V.Dir>, +ku: U32, +tail: List<&2, List<&2, List<&2, V.Dir>>>) -> ACK & List<&2, List<&2, List<&2, V.Dir>>>:
  IKS{pc, r, p, d} = st
  +dep = arr_dep(U32.mul(nrow, ku))
  (ACK{CSR{base, nrow, ptr, ent, m, pc}, Array.new(V.Dir, dep, zdir()), r, p, Array.new(V.Dir, dep, zdir()), d}, tail)

def ch_initk_go(rem: List<&2, List<&2, List<&2, V.Dir>>>, +base: U32, +nrow: U32, ptr: Array<CRow>, ent: Array<BE>, m: Array<V.Dir>, pc: Array<V.Dir>, +ku: U32) -> ACK & List<&2, List<&2, List<&2, V.Dir>>>:
  match rem:
    case []:
      +dep = arr_dep(U32.mul(nrow, ku))
      (ACK{CSR{base, nrow, ptr, ent, m, pc}, Array.new(V.Dir, dep, zdir()), Array.new(V.Dir, dep, zdir()), Array.new(V.Dir, dep, zdir()), Array.new(V.Dir, dep, zdir()), Array.new(F64, arr_dep(ku), 0.0f64)}, [])
    case +chunk <> +tail:
      +dep = arr_dep(U32.mul(nrow, ku))
      ch_initk_fin(ik_rows(chunk, 0, 0, ku, IKS{pc, Array.new(V.Dir, dep, zdir()), Array.new(V.Dir, dep, zdir()), Array.new(F64, arr_dep(ku), 0.0f64)}), base, nrow, ptr, ent, m, ku, tail)

def ch_initk_f(ku: U32, csr: CSR, rem: List<&2, List<&2, List<&2, V.Dir>>>) -> ACK & List<&2, List<&2, List<&2, V.Dir>>>:
  CSR{+base, +nrow, ptr, ent, m, pc} = csr
  ch_initk_go(rem, base, nrow, ptr, ent, m, pc, ku)

type PKS is Type:
  PKS{ done: Bool, t: T2<T2<T2<T2<ACK>>>>, pa: Array<V.Dir>, rz: List<&2, F64> }

def apcgk_pack(g: T2<T2<T2<T2<ACK>>>> & Array<V.Dir>, +rz2: List<&2, F64>) -> PKS:
  (t3, pa2) = g
  PKS{False{}, t3, pa2, rz2}

def apcgk_done(done2: Bool, t2: T2<T2<T2<T2<ACK>>>>, pa: Array<V.Dir>, +k: Nat, +ku: U32, +rz: List<&2, F64>, +rz2: List<&2, F64>) -> PKS:
  match done2:
    case True{}: PKS{True{}, t2, pa, rz2}
    case False{}: apcgk_pack(t16_seq(~ACK, ~U32, ~ACK, ~Array<V.Dir>, ~ch_gatherk_f, ku, t16_map(~ACK, ~VKC, ~ACK, ~ch_pk_f, VKC{zdiv(rz2, rz), k, ku}, t2), pa), rz2)

def apcgk_s2(r2: T2<T2<T2<T2<ACK>>>> & List<&2, F64>, pa: Array<V.Dir>, +k: Nat, +ku: U32, +rz: List<&2, F64>, +tol: F64) -> PKS:
  (t2, +rz2) = r2
  apcgk_done(F64.is_le(fmax(rz2, 0.0f64), tol), t2, pa, k, ku, rz, rz2)

def apcgk_s1(rq: T2<T2<T2<T2<ACK>>>> & List<&2, F64>, pa: Array<V.Dir>, +k: Nat, +ku: U32, +rz: List<&2, F64>, +tol: F64) -> PKS:
  (t1, +pq) = rq
  apcgk_s2(t16_red(~ACK, ~Nat, ~ACK, ~List<&2, F64>, ~ch_sumk_f, ~add_l, k, t16_map(~ACK, ~VKC, ~ACK, ~ch_rk_f, VKC{zdiv(rz, pq), k, ku}, t1)), pa, k, ku, rz, tol)

def apcgk_s0(r: T2<T2<T2<T2<ACK>>>> & Array<V.Dir>, +k: Nat, +ku: U32, +rz: List<&2, F64>, +tol: F64) -> PKS:
  (t1, pa1) = r
  apcgk_s1(t16_red(~ACK, ~Nat, ~ACK, ~List<&2, F64>, ~ch_sumk_f, ~add_l, k, t1), pa1, k, ku, rz, tol)

def apcgk_run(f: Nat, st: PKS, +oc: OKC, +tol: F64) -> PKS:
  match f:
    case 0n: st
    case 1n+g:
      PKS{done, t, pa, +rz} = st
      match done:
        case True{}: PKS{True{}, t, pa, rz}
        case False{}:
          OKC{+k, +ku, +stiff, +ks, +ms} = oc
          apcgk_run(g, apcgk_s0(t16_arr(~ACK, ~OKC, ~ACK, ~V.Dir, ~ch_qk_f, OKC{k, ku, stiff, ks, ms}, t, pa), k, ku, rz, tol), OKC{k, ku, stiff, ks, ms}, tol)

def arr_row_rev(rem: Nat, +i: U32, g: Array<V.Dir> & V.Dir, +acc: List<&2, V.Dir>) -> Array<V.Dir> & List<&2, V.Dir>:
  match rem:
    case 0n:
      (a, +v) = g
      (a, v <> acc)
    case 1n+j:
      (a, +v) = g
      +p = U32.sub(i, 1)
      arr_row_rev(j, p, Array.get(V.Dir, a, p), v <> acc)

def arr_row_slice(k: Nat, +off: U32, a: Array<V.Dir>) -> Array<V.Dir> & List<&2, V.Dir>:
  match k:
    case 0n: (a, [])
    case 1n+(+j):
      +last = U32.add(off, U32.from_nat(j))
      arr_row_rev(j, last, Array.get(V.Dir, a, last), [])

def xk_rows_push(ar: Array<V.Dir> & List<&2, V.Dir>, +acc: List<&2, List<&2, V.Dir>>) -> Array<V.Dir> & List<&2, List<&2, V.Dir>>:
  (a2, +row) = ar
  (a2, row <> acc)

def xk_rows_go(rem: Nat, +off: U32, +k: Nat, +ku: U32, st: Array<V.Dir> & List<&2, List<&2, V.Dir>>) -> Array<V.Dir> & List<&2, List<&2, V.Dir>>:
  match rem:
    case 0n: st
    case 1n+j:
      (a, +acc) = st
      xk_rows_go(j, U32.add(off, ku), k, ku, xk_rows_push(arr_row_slice(k, off, a), acc))

def ch_extract_xk_fin(st: Array<V.Dir> & List<&2, List<&2, V.Dir>>, csr: CSR) -> CSR & List<&2, List<&2, List<&2, V.Dir>>>:
  (a2, +rev) = st
  (csr, [List.reverse(&2, List<&2, V.Dir>, rev)])

type XKC is Data:
  XKC{ k: Nat, ku: U32 }

def ch_extract_xk_f(c: XKC, ac: ACK) -> CSR & List<&2, List<&2, List<&2, V.Dir>>>:
  XKC{+k, +ku} = c
  ACK{csr, x, r, p, q, d} = ac
  CSR{+base, +nrow, ptr, ent, m, pc} = csr
  ch_extract_xk_fin(xk_rows_go(U32.to_nat(nrow), 0, k, ku, (x, [])), CSR{base, nrow, ptr, ent, m, pc})

type XR is Data:
  XR{ xs: List<&2, List<&2, List<&2, V.Dir>>>, rz: F64 }

def ac_solve_fin2(r: T2<T2<T2<T2<CSR>>>> & List<&2, List<&2, List<&2, V.Dir>>>, +rz: List<&2, F64>) -> T2<T2<T2<T2<CSR>>>> & XR:
  (csr2, +xs) = r
  (csr2, XR{xs, fmax(rz, 0.0f64)})

def ac_solve_fin(st: PKS, +k: Nat, +ku: U32) -> T2<T2<T2<T2<CSR>>>> & XR:
  PKS{done, t, pa, +rz} = st
  ac_solve_fin2(t16_red(~ACK, ~XKC, ~CSR, ~List<&2, List<&2, List<&2, V.Dir>>>, ~ch_extract_xk_f, ~chs_cat, XKC{k, ku}, t), rz)

def ac_solve_go(g: T2<T2<T2<T2<ACK>>>> & Array<V.Dir>, +n: Nat, +k: Nat, +ku: U32, +ks: F64, +ms: F64, +rz0: List<&2, F64>, +rtol: F64) -> T2<T2<T2<T2<CSR>>>> & XR:
  (t, pa) = g
  ac_solve_fin(apcgk_run(n, PKS{False{}, t, pa, rz0}, OKC{k, ku, Bool.not(F64.is_eq(ks, 0.0f64)), ks, ms}, F64.mul(F64.mul(rtol, rtol), fmax(rz0, 0.0f64))), k, ku)

def ac_solve_s(s: T2<T2<T2<T2<ACK>>>> & List<&2, F64>, +nn: U32, +n: Nat, +k: Nat, +ku: U32, +ks: F64, +ms: F64, +rtol: F64) -> T2<T2<T2<T2<CSR>>>> & XR:
  (t0, +rz0) = s
  ac_solve_go(t16_seq(~ACK, ~U32, ~ACK, ~Array<V.Dir>, ~ch_gatherk_f, ku, t0, Array.new(V.Dir, arr_dep(U32.mul(nn, ku)), zdir())), n, k, ku, ks, ms, rz0, rtol)

def ac_solve_init(ir: T2<T2<T2<T2<ACK>>>> & List<&2, List<&2, List<&2, V.Dir>>>, +nn: U32, +n: Nat, +k: Nat, +ku: U32, +ks: F64, +ms: F64, +rtol: F64) -> T2<T2<T2<T2<CSR>>>> & XR:
  (t0, rem) = ir
  ac_solve_s(t16_red(~ACK, ~Nat, ~ACK, ~List<&2, F64>, ~ch_sumk_f, ~add_l, k, t0), nn, n, k, ku, ks, ms, rtol)

def ac_solve(csr: T2<T2<T2<T2<CSR>>>>, +nn: U32, +ks: F64, +ms: F64, +rs: List<&2, List<&2, List<&2, V.Dir>>>, +n: Nat, +rtol: F64) -> T2<T2<T2<T2<CSR>>>> & XR:
  +k = cb_w(rs)
  +ku = U32.from_nat(k)
  ac_solve_init(t16_seq(~CSR, ~U32, ~ACK, ~List<&2, List<&2, List<&2, V.Dir>>>, ~ch_initk_f, ku, csr, rs), nn, n, k, ku, ks, ms, rtol)


def col_scatter_go(fs: List<&2, F64>, +idx: U32, +ku: U32, a: Array<V.Dir>) -> Array<V.Dir>:
  match fs:
    case []: a
    case +x <> +t1:
      match t1:
        case []: a
        case +y <> +t2:
          match t2:
            case []: a
            case +z <> +t3: col_scatter_go(t3, U32.add(idx, ku), ku, Array.set(V.Dir, a, idx, S.dr(x, y, z)))

def cols_scatter_go(cols: List<&2, List<&2, F64>>, +j: U32, +ku: U32, a: Array<V.Dir>) -> Array<V.Dir>:
  match cols:
    case []: a
    case +c <> +t: cols_scatter_go(t, U32.add(j, 1), ku, col_scatter_go(c, j, ku, a))

type SlS is Type:
  SlS{ a: Array<V.Dir>, acc: List<&2, List<&2, List<&2, V.Dir>>> }

def slice_chunks_push(ar: Array<V.Dir> & List<&2, List<&2, V.Dir>>, +acc: List<&2, List<&2, List<&2, V.Dir>>>) -> SlS:
  (a2, +rev) = ar
  SlS{a2, List.reverse(&2, List<&2, V.Dir>, rev) <> acc}

def slice_chunks_go(rem: Nat, +base: U32, +nn: U32, +w: U32, +k: Nat, +ku: U32, st: SlS) -> SlS:
  match rem:
    case 0n: st
    case 1n+j:
      SlS{a, +acc} = st
      +left = Bool.pick(U32, U32.is_lt(base, nn), U32.sub(nn, base), 0)
      +nr = Bool.pick(U32, U32.is_lt(w, left), w, left)
      slice_chunks_go(j, U32.add(base, nr), nn, w, k, ku, slice_chunks_push(xk_rows_go(U32.to_nat(nr), U32.mul(base, ku), k, ku, (a, [])), acc))

def slice_chunks_fin(st: SlS) -> List<&2, List<&2, List<&2, V.Dir>>>:
  SlS{a, +acc} = st
  List.reverse(&2, List<&2, List<&2, V.Dir>>, acc)

def ac_in(+nn: U32, +cols: List<&2, List<&2, F64>>) -> List<&2, List<&2, List<&2, V.Dir>>>:
  +k = List.length(&2, List<&2, F64>, cols)
  +ku = U32.from_nat(k)
  +w = U32.add(U32.div(nn, 16), 1)
  slice_chunks_fin(slice_chunks_go(16n, 0, nn, w, k, ku, SlS{cols_scatter_go(cols, 0, ku, Array.new(V.Dir, arr_dep(U32.mul(nn, ku)), zdir())), []}))

def sc_raw_row(vs: List<&2, V.Dir>, +off: U32, a: Array<V.Dir>) -> Array<V.Dir>:
  match vs:
    case []: a
    case +v <> +t: sc_raw_row(t, U32.add(off, 1), Array.set(V.Dir, a, off, v))

def sc_raw_rows(rs: List<&2, List<&2, V.Dir>>, +off: U32, +ku: U32, a: Array<V.Dir>) -> Array<V.Dir> & U32:
  match rs:
    case []: (a, off)
    case +r <> +t: sc_raw_rows(t, U32.add(off, ku), ku, sc_raw_row(r, off, a))

def sc_raw_chs(chs: List<&2, List<&2, List<&2, V.Dir>>>, +ku: U32, ao: Array<V.Dir> & U32) -> Array<V.Dir>:
  match chs:
    case []:
      (a, off) = ao
      a
    case +c <> +t:
      (a, +off) = ao
      sc_raw_chs(t, ku, sc_raw_rows(c, off, ku, a))

def gather_col_rev(rem: Nat, +idx: U32, +ku: U32, g: Array<V.Dir> & V.Dir, +acc: List<&2, F64>) -> Array<V.Dir> & List<&2, F64>:
  match rem:
    case 0n:
      (a, +v) = g
      (a, S.dx(v) <> S.dy(v) <> S.dz(v) <> acc)
    case 1n+j:
      (a, +v) = g
      +p = U32.sub(idx, ku)
      gather_col_rev(j, p, ku, Array.get(V.Dir, a, p), S.dx(v) <> S.dy(v) <> S.dz(v) <> acc)

def gather_col_n(nr: Nat, +col: U32, +ku: U32, a: Array<V.Dir>) -> Array<V.Dir> & List<&2, F64>:
  match nr:
    case 0n: (a, [])
    case 1n+(+j):
      +last = U32.add(U32.mul(U32.from_nat(j), ku), col)
      gather_col_rev(j, last, ku, Array.get(V.Dir, a, last), [])

type GaS is Type:
  GaS{ a: Array<V.Dir>, acc: List<&2, List<&2, F64>> }

def gather_cols_push(ac: Array<V.Dir> & List<&2, F64>, +acc: List<&2, List<&2, F64>>) -> GaS:
  (a2, +col) = ac
  GaS{a2, col <> acc}

def gather_cols_go(rem: Nat, +j: U32, +nn: U32, +ku: U32, st: GaS) -> GaS:
  match rem:
    case 0n: st
    case 1n+r2:
      GaS{a, +acc} = st
      gather_cols_go(r2, U32.add(j, 1), nn, ku, gather_cols_push(gather_col_n(U32.to_nat(nn), j, ku, a), acc))

def gather_cols_fin(st: GaS) -> List<&2, List<&2, F64>>:
  GaS{a, +acc} = st
  List.reverse(&2, List<&2, F64>, acc)

def ac_out(+nn: U32, +chs: List<&2, List<&2, List<&2, V.Dir>>>, +k: Nat) -> List<&2, List<&2, F64>>:
  +ku = U32.from_nat(k)
  gather_cols_fin(gather_cols_go(k, 0, nn, ku, GaS{sc_raw_chs(chs, ku, (Array.new(V.Dir, arr_dep(U32.mul(nn, ku)), zdir()), 0)), []}))

def asolvek_fin(res: T2<T2<T2<T2<CSR>>>> & XR, +nn: U32, +k: Nat) -> SV:
  (csr, xr) = res
  XR{+xs, +rz} = xr
  SV{ac_out(nn, xs, k), rz}

def asolvek_arr(+fm: FM, +mask: List<&2, F64>, +pc: List<&2, F64>, +rs: List<&2, List<&2, F64>>, +n: Nat, +rtol: F64) -> SV:
  FM{+nn, +rows, +rho, +sg} = fm
  +k = List.length(&2, List<&2, F64>, rs)
  asolvek_fin(ac_solve(csr_tree_of(nn, rows, mask, pc), nn, 1.0f64, F64.mul(sg, rho), ac_in(nn, rs), n, rtol), nn, k)

def nsolve_sel_arr(one: Bool, +fm: FM, +mask: List<&2, F64>, +pc: List<&2, F64>, +rs: List<&2, List<&2, F64>>, +n: Nat, +rtol: F64) -> SV:
  match one:
    case True{}: asolve1_arr(fm, mask, pc, hd_l(rs), n, rtol)
    case False{}: asolvek_arr(fm, mask, pc, rs, n, rtol)

def nsolve_arr(+fm: FM, +mask: List<&2, F64>, +pc: List<&2, F64>, +rs: List<&2, List<&2, F64>>, +n: Nat, +rtol: F64) -> SV:
  match rs:
    case []: SV{[], 0.0f64}
    case +r0 <> +rt: nsolve_sel_arr(Nat.is_eq(List.length(&2, List<&2, F64>, rt), 0n), fm, mask, pc, r0 <> rt, n, rtol)

def sv_x(+s: SV) -> List<&2, List<&2, F64>>:
  SV{+x, rz} = s
  x

def bsolve_tol_arr(+fm: FM, +mask: List<&2, F64>, +rs: List<&2, List<&2, F64>>, +n: Nat, +rtol: F64) -> SV:
  nsolve_arr(fm, mask, precond(fm, mask), rs, n, rtol)

def keep_js(xs: List<&2, F64>, +i: Nat, +tol: F64) -> List<&2, Nat>:
  match xs:
    case []: []
    case +x <> +t:
      +rest = keep_js(t, Nat.add(i, 1n), tol)
      Bool.pick(List<&2, Nat>, F64.is_lt(tol, x), i <> rest, rest)

def inv_sq(js: List<&2, Nat>, +d: List<&2, F64>) -> List<&2, F64>:
  match js:
    case []: []
    case +j <> +t: F64.div(1.0f64, F64.sqrt(L.nth_f64(d, j))) <> inv_sq(t, d)

def cols_of(+c: List<&2, List<&2, F64>>, js: List<&2, Nat>) -> List<&2, List<&2, F64>>:
  match js:
    case []: []
    case +j <> +t: colj(c, j) <> cols_of(c, t)

def mones(n: Nat) -> List<&2, F64>:
  match n:
    case 0n: []
    case 1n+(+m): F64.neg(1.0f64) <> mones(m)

def take_l(n: Nat, xs: List<&2, F64>) -> List<&2, F64>:
  match n:
    case 0n: []
    case 1n+(+m):
      match xs:
        case []: []
        case +x <> +t: x <> take_l(m, t)

def rel_res(rs: List<&2, F64>, ms: List<&2, F64>, +lmax: F64, +acc: F64) -> F64:
  match rs:
    case []: acc
    case +r <> +rt:
      match ms:
        case []: acc
        case +m <> +mt: rel_res(rt, mt, lmax, F64.max(acc, F64.div(F64.sqrt(r), F64.max(F64.mul(lmax, F64.sqrt(m)), 1.0e-300f64))))

type CX is Data:
  CX{ rows: List<&2, List<&2, List<&2, BE>>>, ms: List<&2, List<&2, V.Dir>>, pcs: List<&2, List<&2, V.Dir>>, w: U32, rho: F64, sg: F64 }

def fm_nn(+fm: FM) -> U32:
  FM{+nn, rows, rho, sg} = fm
  nn

def cx_of(+fm: FM, +mask: List<&2, F64>, +pc: List<&2, F64>) -> CX:
  FM{+nn, +rows, +rho, +sg} = fm
  +w = U32.add(U32.div(nn, U32.from_nat(parts())), 1)
  CX{cut_g(List<&2, BE>, parts(), rows, w), cut_g(V.Dir, parts(), trip(mask), w), cut_g(V.Dir, parts(), trip(pc), w), w, rho, sg}

def cx_w(+c: CX) -> U32:
  CX{rows, ms, pcs, +w, rho, sg} = c
  w

def cx_ms(+c: CX) -> List<&2, List<&2, V.Dir>>:
  CX{rows, +ms, pcs, w, rho, sg} = c
  ms

def cb_in(+c: CX, +nn: Nat, +cols: List<&2, List<&2, F64>>) -> List<&2, List<&2, List<&2, V.Dir>>>:
  cut_g(List<&2, V.Dir>, parts(), tcol(nn, B.pmap_g(~List<&2, F64>, ~F64, ~List<&2, V.Dir>, ~trip_f, 1, 0.0f64, cols)), cx_w(c))

def cat3(cs: List<&2, List<&2, List<&2, V.Dir>>>) -> List<&2, List<&2, V.Dir>>:
  match cs:
    case []: []
    case +c <> +t: List.append(&2, List<&2, V.Dir>, c, cat3(t))

def cb_out(+x: List<&2, List<&2, List<&2, V.Dir>>>, +m: Nat) -> List<&2, List<&2, F64>>:
  B.pmap_g(~List<&2, V.Dir>, ~F64, ~List<&2, F64>, ~flat_f, 1, 0.0f64, tcol(m, cat3(x)))

type P2 is Data:
  P2{ a: List<&2, List<&2, V.Dir>>, b: List<&2, List<&2, V.Dir>> }

def p2z(xs: List<&2, List<&2, List<&2, V.Dir>>>, ys: List<&2, List<&2, List<&2, V.Dir>>>) -> List<&2, P2>:
  match xs:
    case []: []
    case +x <> +xt:
      match ys:
        case []: []
        case +y <> +yt: P2{x, y} <> p2z(xt, yt)

type MK is Data:
  MK{ m: List<&2, V.Dir>, x: List<&2, List<&2, V.Dir>> }

def mkz(ms: List<&2, List<&2, V.Dir>>, xs: List<&2, List<&2, List<&2, V.Dir>>>) -> List<&2, MK>:
  match ms:
    case []: []
    case +m <> +mt:
      match xs:
        case []: []
        case +x <> +xt: MK{m, x} <> mkz(mt, xt)

def had_rows(ms: List<&2, V.Dir>, xs: List<&2, List<&2, V.Dir>>) -> List<&2, List<&2, V.Dir>>:
  match ms:
    case []: []
    case +m <> +mt:
      match xs:
        case []: []
        case +x <> +xt: nd_had(m, x) <> had_rows(mt, xt)

def mk_f(c: F64, k: MK) -> List<&2, List<&2, V.Dir>>:
  MK{+m, +x} = k
  had_rows(m, x)

def cb_mask(+c: CX, +x: List<&2, List<&2, List<&2, V.Dir>>>) -> List<&2, List<&2, List<&2, V.Dir>>>:
  B.pmap_g(~MK, ~F64, ~List<&2, List<&2, V.Dir>>, ~mk_f, 1, 0.0f64, mkz(cx_ms(c), x))

type OR is Data:
  OR{ rows: List<&2, List<&2, BE>>, m: List<&2, V.Dir> }

def orz(rs: List<&2, List<&2, List<&2, BE>>>, ms: List<&2, List<&2, V.Dir>>) -> List<&2, OR>:
  match rs:
    case []: []
    case +r <> +rt:
      match ms:
        case []: []
        case +m <> +mt: OR{r, m} <> orz(rt, mt)

def op_rows(rows: List<&2, List<&2, BE>>, ms: List<&2, V.Dir>, +c: QX) -> List<&2, List<&2, V.Dir>>:
  match rows:
    case []: []
    case +w <> +wt:
      match ms:
        case []: []
        case +m <> +mt: nd_had(m, qx_mv(c, w)) <> op_rows(wt, mt, c)

def op_f(c: QX, o: OR) -> List<&2, List<&2, V.Dir>>:
  OR{+rows, +m} = o
  op_rows(rows, m, c)

def cx_or(+c: CX) -> List<&2, OR>:
  CX{+rows, +ms, pcs, w, rho, sg} = c
  orz(rows, ms)

def ks_of(+mass: Bool) -> F64:
  Bool.pick(F64, mass, 0.0f64, 1.0f64)

def cx_mm(+c: CX, +mass: Bool) -> F64:
  CX{rows, ms, pcs, w, +rho, +sg} = c
  Bool.pick(F64, mass, rho, F64.mul(sg, rho))

def cb_op(+c: CX, +mass: Bool, +x: List<&2, List<&2, List<&2, V.Dir>>>) -> List<&2, List<&2, List<&2, V.Dir>>>:
  +tb = B.tb_of(List<&2, V.Dir>, cat3(cb_mask(c, x)), [])
  B.pmap_g(~OR, ~QX, ~List<&2, List<&2, V.Dir>>, ~op_f, 1, QX{tb, ks_of(mass), cx_mm(c, mass), cb_w(x)}, cx_or(c))

def dir_dots(+x: V.Dir, ys: List<&2, V.Dir>) -> List<&2, F64>:
  match ys:
    case []: []
    case +y <> +t: S.dot(x, y) <> dir_dots(x, t)

def gn_full(xs: List<&2, V.Dir>, +ys: List<&2, V.Dir>, acc: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  match xs:
    case []: []
    case +x <> +xt:
      match acc:
        case []: []
        case +a <> +at: add_l(a, dir_dots(x, ys)) <> gn_full(xt, ys, at)

def gn_up(xs: List<&2, V.Dir>, ys: List<&2, V.Dir>, acc: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  match xs:
    case []: []
    case +x <> +xt:
      match ys:
        case []: []
        case +y <> +yt:
          match acc:
            case []: []
            case +a <> +at: add_l(a, dir_dots(x, y <> yt)) <> gn_up(xt, yt, at)

def zrows_up(n: Nat) -> List<&2, List<&2, F64>>:
  match n:
    case 0n: []
    case 1n+(+m): zeros_f(n) <> zrows_up(m)

def zrows(n: Nat, +k: Nat) -> List<&2, List<&2, F64>>:
  match n:
    case 0n: []
    case 1n+(+m): zeros_f(k) <> zrows(m, k)

def gr_up(xs: List<&2, List<&2, V.Dir>>, ys: List<&2, List<&2, V.Dir>>, +acc: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  match xs:
    case []: acc
    case +x <> +xt:
      match ys:
        case []: acc
        case +y <> +yt: gr_up(xt, yt, gn_up(x, y, acc))

def gr_full(xs: List<&2, List<&2, V.Dir>>, ys: List<&2, List<&2, V.Dir>>, +acc: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  match xs:
    case []: acc
    case +x <> +xt:
      match ys:
        case []: acc
        case +y <> +yt: gr_full(xt, yt, gn_full(x, y, acc))

def gr_sel(sym: Bool, +a: List<&2, List<&2, V.Dir>>, +b: List<&2, List<&2, V.Dir>>, +m: Nat, +k: Nat) -> List<&2, List<&2, F64>>:
  match sym:
    case True{}: gr_up(a, b, zrows_up(m))
    case False{}: gr_full(a, b, zrows(m, k))

type GC is Data:
  GC{ sym: Bool, m: Nat, k: Nat }

def gr_f(c: GC, p: P2) -> List<&2, List<&2, F64>>:
  GC{+sym, +m, +k} = c
  P2{+a, +b} = p
  gr_sel(sym, a, b, m, k)

def cb_gram_sym(sym: Bool, +g: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  match sym:
    case True{}: sym_go(g, [])
    case False{}: g

def cb_gram(+sym: Bool, +x: List<&2, List<&2, List<&2, V.Dir>>>, +y: List<&2, List<&2, List<&2, V.Dir>>>) -> List<&2, List<&2, F64>>:
  +g = sum_parts(B.pmap_g(~P2, ~GC, ~List<&2, List<&2, F64>>, ~gr_f, 1, GC{sym, cb_w(x), cb_w(y)}, p2z(x, y)))
  cb_gram_sym(sym, g)

def lin_dir(xs: List<&2, V.Dir>, cs: List<&2, F64>, +acc: V.Dir) -> V.Dir:
  match xs:
    case []: acc
    case +x <> +xt:
      match cs:
        case []: acc
        case +c <> +ct: lin_dir(xt, ct, S.dadd(acc, c, x))

def comb_node(+xs: List<&2, V.Dir>, cs: List<&2, List<&2, F64>>) -> List<&2, V.Dir>:
  match cs:
    case []: []
    case +c <> +t: lin_dir(xs, c, S.dr(0.0f64, 0.0f64, 0.0f64)) <> comb_node(xs, t)

def comb_rows(xs: List<&2, List<&2, V.Dir>>, +cs: List<&2, List<&2, F64>>) -> List<&2, List<&2, V.Dir>>:
  match xs:
    case []: []
    case +x <> +t: comb_node(x, cs) <> comb_rows(t, cs)

def comb_f(cs: List<&2, List<&2, F64>>, x: List<&2, List<&2, V.Dir>>) -> List<&2, List<&2, V.Dir>>:
  comb_rows(x, cs)

def cb_comb(+x: List<&2, List<&2, List<&2, V.Dir>>>, +cs: List<&2, List<&2, F64>>) -> List<&2, List<&2, List<&2, V.Dir>>>:
  B.pmap_g(~List<&2, List<&2, V.Dir>>, ~List<&2, List<&2, F64>>, ~List<&2, List<&2, V.Dir>>, ~comb_f, 1, cs, x)

def ax_rows(+a: List<&2, F64>, xs: List<&2, List<&2, V.Dir>>, ys: List<&2, List<&2, V.Dir>>) -> List<&2, List<&2, V.Dir>>:
  match xs:
    case []: []
    case +x <> +xt:
      match ys:
        case []: []
        case +y <> +yt: nd_axpy(a, x, y) <> ax_rows(a, xt, yt)

def axr_f(a: List<&2, F64>, p: P2) -> List<&2, List<&2, V.Dir>>:
  P2{+x, +y} = p
  ax_rows(a, x, y)

def cb_axpy(+a: List<&2, F64>, +x: List<&2, List<&2, List<&2, V.Dir>>>, +y: List<&2, List<&2, List<&2, V.Dir>>>) -> List<&2, List<&2, List<&2, V.Dir>>>:
  B.pmap_g(~P2, ~List<&2, F64>, ~List<&2, List<&2, V.Dir>>, ~axr_f, 1, a, p2z(x, y))

def dt_rows(xs: List<&2, List<&2, V.Dir>>, ys: List<&2, List<&2, V.Dir>>, +acc: List<&2, F64>) -> List<&2, F64>:
  match xs:
    case []: acc
    case +x <> +xt:
      match ys:
        case []: acc
        case +y <> +yt: dt_rows(xt, yt, nd_dot(x, y, acc))

def dtr_f(k: Nat, p: P2) -> List<&2, F64>:
  P2{+x, +y} = p
  dt_rows(x, y, zeros_f(k))

def sum_l(xs: List<&2, List<&2, F64>>, +acc: List<&2, F64>) -> List<&2, F64>:
  match xs:
    case []: acc
    case +x <> +t: sum_l(t, add_l(acc, x))

def cb_dots(+x: List<&2, List<&2, List<&2, V.Dir>>>, +y: List<&2, List<&2, List<&2, V.Dir>>>) -> List<&2, F64>:
  +k = cb_w(x)
  sum_l(B.pmap_g(~P2, ~Nat, ~List<&2, F64>, ~dtr_f, 1, k, p2z(x, y)), zeros_f(k))

def cat_rows(xs: List<&2, List<&2, V.Dir>>, ys: List<&2, List<&2, V.Dir>>) -> List<&2, List<&2, V.Dir>>:
  match xs:
    case []: []
    case +x <> +xt:
      match ys:
        case []: []
        case +y <> +yt: List.append(&2, V.Dir, x, y) <> cat_rows(xt, yt)

def catr_f(c: F64, p: P2) -> List<&2, List<&2, V.Dir>>:
  P2{+x, +y} = p
  cat_rows(x, y)

def cb_cat(+x: List<&2, List<&2, List<&2, V.Dir>>>, +y: List<&2, List<&2, List<&2, V.Dir>>>) -> List<&2, List<&2, List<&2, V.Dir>>>:
  B.pmap_g(~P2, ~F64, ~List<&2, List<&2, V.Dir>>, ~catr_f, 1, 0.0f64, p2z(x, y))

def drop_d(n: Nat, xs: List<&2, V.Dir>) -> List<&2, V.Dir>:
  match n:
    case 0n: xs
    case 1n+j:
      match xs:
        case []: []
        case +h <> +t: drop_d(j, t)

def dr_rows(+n: Nat, xs: List<&2, List<&2, V.Dir>>) -> List<&2, List<&2, V.Dir>>:
  match xs:
    case []: []
    case +x <> +t: drop_d(n, x) <> dr_rows(n, t)

def drr_f(n: Nat, x: List<&2, List<&2, V.Dir>>) -> List<&2, List<&2, V.Dir>>:
  dr_rows(n, x)

def cb_drop(+n: Nat, +x: List<&2, List<&2, List<&2, V.Dir>>>) -> List<&2, List<&2, List<&2, V.Dir>>>:
  B.pmap_g(~List<&2, List<&2, V.Dir>>, ~Nat, ~List<&2, List<&2, V.Dir>>, ~drr_f, 1, n, x)

def cx_ncs(+c: CX, +rs: List<&2, List<&2, List<&2, V.Dir>>>) -> List<&2, NC>:
  CX{+rows, +ms, +pcs, w, rho, sg} = c
  nc_zip(rows, ms, pcs, rs)

def xs_of(cs: List<&2, NC>) -> List<&2, List<&2, List<&2, V.Dir>>>:
  match cs:
    case []: []
    case +c <> +t:
      NC{rows, m, pc, +x, r, p, q, d} = c
      x <> xs_of(t)

def ns_cx(+s: NS) -> List<&2, List<&2, List<&2, V.Dir>>>:
  NS{+cs, rz} = s
  xs_of(cs)

def cb_solve(+c: CX, +rs: List<&2, List<&2, List<&2, V.Dir>>>, +n: Nat) -> List<&2, List<&2, List<&2, V.Dir>>>:
  +k = cb_w(rs)
  +c0 = B.pmap_g(~NC, ~Nat, ~NC, ~ch_z, 1, k, cx_ncs(c, rs))
  ns_cx(npcg(n, False{}, 1.0f64, cx_mm(c, False{}), k, 0.0f64, NS{c0, sum_d(c0, zeros_f(k))}))

type QB is Data:
  QB{ q: List<&2, List<&2, List<&2, V.Dir>>>, mq: List<&2, List<&2, List<&2, V.Dir>>> }

def qb_q(+q: QB) -> List<&2, List<&2, List<&2, V.Dir>>>:
  QB{+x, mq} = q
  x

def nmon_ja(j: JA, +qs: List<&2, List<&2, List<&2, V.Dir>>>, +mq: List<&2, List<&2, List<&2, V.Dir>>>, +m: Nat) -> QB:
  JA{+a, +v} = j
  +d = diag_of(a, L.nat_range(m))
  +js = keep_js(d, 0n, F64.mul(1.0e-13f64, fmax(d, 0.0f64)))
  +cs = ccols(v, js, inv_sq(js, d))
  QB{cb_comb(qs, cs), cb_comb(mq, cs)}

def nmon(+c: CX, +qs: List<&2, List<&2, List<&2, V.Dir>>>) -> QB:
  +mq = cb_op(c, True{}, qs)
  +m = cb_w(qs)
  nmon_ja(jacobi(cb_gram(True{}, qs, mq), m), qs, mq, m)

def nmon2(+c: CX, +qs: List<&2, List<&2, List<&2, V.Dir>>>) -> QB:
  nmon(c, qb_q(nmon(c, qs)))

def nproj(+xs: List<&2, List<&2, List<&2, V.Dir>>>, +mxs: List<&2, List<&2, List<&2, V.Dir>>>, +ys: List<&2, List<&2, List<&2, V.Dir>>>) -> List<&2, List<&2, List<&2, V.Dir>>>:
  +m = cb_w(ys)
  cb_axpy(mones(m), cb_comb(xs, cols_of(cb_gram(False{}, mxs, ys), L.nat_range(m))), ys)

def next(+c: CX, +xs: List<&2, List<&2, List<&2, V.Dir>>>, +ys: List<&2, List<&2, List<&2, V.Dir>>>) -> List<&2, List<&2, List<&2, V.Dir>>>:
  +mxs = cb_op(c, True{}, xs)
  cb_cat(xs, qb_q(nmon2(c, nproj(xs, mxs, nproj(xs, mxs, ys)))))

type NB is Data:
  NB{ x: List<&2, List<&2, List<&2, V.Dir>>>, kx: List<&2, List<&2, List<&2, V.Dir>>>, lam: List<&2, F64>, p: List<&2, List<&2, List<&2, V.Dir>>> }

def nlob_ja(j: JA, +qs: List<&2, List<&2, List<&2, V.Dir>>>, +kq: List<&2, List<&2, List<&2, V.Dir>>>, +m: Nat, +k: Nat, +nx: Nat) -> NB:
  JA{+a, +v} = j
  +sel = ix_take(k, so_ix(B.msort(~IX, ~ix_cmp, ixs(diag_of(a, L.nat_range(m)), 0n))))
  +js = ix_i(sel)
  +one = ones_l(k)
  +cs = ccols(v, js, one)
  NB{cb_comb(qs, cs), cb_comb(kq, cs), ix_v(sel), cb_comb(cb_drop(nx, qs), ccols(drop_l(nx, v), js, one))}

def nlob_rr(+c: CX, +qs: List<&2, List<&2, List<&2, V.Dir>>>, +k: Nat, +nx: Nat) -> NB:
  +kq = cb_op(c, False{}, qs)
  +m = cb_w(qs)
  nlob_ja(jacobi(cb_gram(True{}, qs, kq), m), qs, kq, m, k, nx)

def nb_res(+s: NB, +c: CX, +kw: Nat) -> F64:
  NB{+xs, +kxs, +lam, ps} = s
  +mxs = cb_op(c, True{}, xs)
  +rs = cb_axpy(negs(lam), mxs, kxs)
  rel_res(take_l(kw, cb_dots(rs, rs)), take_l(kw, cb_dots(mxs, mxs)), fmax(take_l(kw, lam), 0.0f64), 0.0f64)

type NL is Data:
  NL{ s: NB, it: Nat, res: F64 }

def nb_cat_go(empty: Bool, +ws: List<&2, List<&2, List<&2, V.Dir>>>, +ps: List<&2, List<&2, List<&2, V.Dir>>>) -> List<&2, List<&2, List<&2, V.Dir>>>:
  match empty:
    case True{}: ws
    case False{}: cb_cat(ws, ps)

def nb_cat(+ws: List<&2, List<&2, List<&2, V.Dir>>>, +ps: List<&2, List<&2, List<&2, V.Dir>>>) -> List<&2, List<&2, List<&2, V.Dir>>>:
  nb_cat_go(Nat.is_eq(cb_w(ps), 0n), ws, ps)

type DF is Data:
  DF{ on: Bool, q: QB }

def dfl_go(on: Bool, +q: QB, +y: List<&2, List<&2, List<&2, V.Dir>>>) -> List<&2, List<&2, List<&2, V.Dir>>>:
  match on:
    case True{}:
      QB{+r, +mr} = q
      nproj(r, mr, y)
    case False{}: y

def dfl(+d: DF, +y: List<&2, List<&2, List<&2, V.Dir>>>) -> List<&2, List<&2, List<&2, V.Dir>>>:
  DF{+on, +q} = d
  dfl_go(on, q, y)

def df_of(on: Bool, +c: CX, +nn: Nat, +rb: List<&2, List<&2, F64>>) -> DF:
  match on:
    case True{}: DF{True{}, nmon(c, cb_in(c, nn, rb))}
    case False{}: DF{False{}, QB{[], []}}

def nlob_it(n: Nat, done: Bool, +c: CX, +d: DF, +k: Nat, +kw: Nat, +tol: F64, +it: Nat, +s: NB, +rr: F64) -> NL:
  match n:
    case 0n: NL{s, it, rr}
    case 1n+j:
      match done:
        case True{}: NL{s, it, rr}
        case False{}:
          NB{+xs, +kxs, +lam, +ps} = s
          +ws = dfl(d, cb_solve(c, cb_axpy(negs(lam), cb_op(c, True{}, xs), kxs), 30n))
          +s2 = nlob_rr(c, next(c, xs, nb_cat(ws, ps)), k, k)
          +r2 = nb_res(s2, c, kw)
          nlob_it(j, F64.is_lt(r2, tol), c, d, k, kw, tol, Nat.add(it, 1n), s2, r2)

def nb_np(+s: NB) -> NB:
  NB{+xs, +kxs, +lam, ps} = s
  NB{xs, kxs, lam, []}

def nl_si(+t: NL, +k: Nat) -> SI:
  NL{+s, +it, +rr} = t
  NB{+xs, kxs, +lam, ps} = s
  SI{cb_out(xs, k), lam, it, rr}


def ac_nmon_go(op: T2<T2<T2<T2<CSR>>>> & List<&2, List<&2, List<&2, V.Dir>>>, +qs: List<&2, List<&2, List<&2, V.Dir>>>) -> T2<T2<T2<T2<CSR>>>> & QB:
  (csr2, +mq) = op
  +m = cb_w(qs)
  (csr2, nmon_ja(jacobi(cb_gram(True{}, qs, mq), m), qs, mq, m))

def ac_nmon(csr: T2<T2<T2<T2<CSR>>>>, +nn: U32, +rho: F64, +qs: List<&2, List<&2, List<&2, V.Dir>>>) -> T2<T2<T2<T2<CSR>>>> & QB:
  ac_nmon_go(ac_op(csr, nn, 0.0f64, rho, qs), qs)

def ac_nmon2_step(r: T2<T2<T2<T2<CSR>>>> & QB, +nn: U32, +rho: F64) -> T2<T2<T2<T2<CSR>>>> & QB:
  (csr2, +q1) = r
  ac_nmon(csr2, nn, rho, qb_q(q1))

def ac_nmon2(csr: T2<T2<T2<T2<CSR>>>>, +nn: U32, +rho: F64, +qs: List<&2, List<&2, List<&2, V.Dir>>>) -> T2<T2<T2<T2<CSR>>>> & QB:
  ac_nmon2_step(ac_nmon(csr, nn, rho, qs), nn, rho)

def ac_next_fin(r: T2<T2<T2<T2<CSR>>>> & QB, +xs: List<&2, List<&2, List<&2, V.Dir>>>) -> T2<T2<T2<T2<CSR>>>> & List<&2, List<&2, List<&2, V.Dir>>>:
  (csr3, +qb) = r
  (csr3, cb_cat(xs, qb_q(qb)))

def ac_next_go(op: T2<T2<T2<T2<CSR>>>> & List<&2, List<&2, List<&2, V.Dir>>>, +nn: U32, +rho: F64, +xs: List<&2, List<&2, List<&2, V.Dir>>>, +ys: List<&2, List<&2, List<&2, V.Dir>>>) -> T2<T2<T2<T2<CSR>>>> & List<&2, List<&2, List<&2, V.Dir>>>:
  (csr2, +mxs) = op
  ac_next_fin(ac_nmon2(csr2, nn, rho, nproj(xs, mxs, nproj(xs, mxs, ys))), xs)

def ac_next(csr: T2<T2<T2<T2<CSR>>>>, +nn: U32, +rho: F64, +xs: List<&2, List<&2, List<&2, V.Dir>>>, +ys: List<&2, List<&2, List<&2, V.Dir>>>) -> T2<T2<T2<T2<CSR>>>> & List<&2, List<&2, List<&2, V.Dir>>>:
  ac_next_go(ac_op(csr, nn, 0.0f64, rho, xs), nn, rho, xs, ys)

def ac_nlob_rr_go(op: T2<T2<T2<T2<CSR>>>> & List<&2, List<&2, List<&2, V.Dir>>>, +qs: List<&2, List<&2, List<&2, V.Dir>>>, +k: Nat, +nx: Nat) -> T2<T2<T2<T2<CSR>>>> & NB:
  (csr2, +kq) = op
  +m = cb_w(qs)
  (csr2, nlob_ja(jacobi(cb_gram(True{}, qs, kq), m), qs, kq, m, k, nx))

def ac_nlob_rr(csr: T2<T2<T2<T2<CSR>>>>, +nn: U32, +km: F64, +qs: List<&2, List<&2, List<&2, V.Dir>>>, +k: Nat, +nx: Nat) -> T2<T2<T2<T2<CSR>>>> & NB:
  ac_nlob_rr_go(ac_op(csr, nn, 1.0f64, km, qs), qs, k, nx)

def ac_nb_res_go(op: T2<T2<T2<T2<CSR>>>> & List<&2, List<&2, List<&2, V.Dir>>>, +kxs: List<&2, List<&2, List<&2, V.Dir>>>, +lam: List<&2, F64>, +kw: Nat) -> T2<T2<T2<T2<CSR>>>> & F64:
  (csr2, +mxs) = op
  +rs = cb_axpy(negs(lam), mxs, kxs)
  (csr2, rel_res(take_l(kw, cb_dots(rs, rs)), take_l(kw, cb_dots(mxs, mxs)), fmax(take_l(kw, lam), 0.0f64), 0.0f64))

def ac_nb_res(csr: T2<T2<T2<T2<CSR>>>>, +nn: U32, +rho: F64, +s: NB, +kw: Nat) -> T2<T2<T2<T2<CSR>>>> & F64:
  NB{+xs, +kxs, +lam, ps} = s
  ac_nb_res_go(ac_op(csr, nn, 0.0f64, rho, xs), kxs, lam, kw)

def ac_df_step(r: T2<T2<T2<T2<CSR>>>> & QB) -> T2<T2<T2<T2<CSR>>>> & DF:
  (csr2, +qb) = r
  (csr2, DF{True{}, qb})

def ac_df_of(on: Bool, csr: T2<T2<T2<T2<CSR>>>>, +nn: U32, +rho: F64, +rb: List<&2, List<&2, F64>>) -> T2<T2<T2<T2<CSR>>>> & DF:
  match on:
    case True{}: ac_df_step(ac_nmon(csr, nn, rho, ac_in(nn, rb)))
    case False{}: (csr, DF{False{}, QB{[], []}})

type ALS is Type:
  ALS{ done: Bool, csr: T2<T2<T2<T2<CSR>>>>, it: Nat, s: NB, rr: F64 }

def ac_nlob_s4(res: T2<T2<T2<T2<CSR>>>> & F64, +tol: F64, +it: Nat, +s2: NB) -> ALS:
  (csr5, +r2) = res
  ALS{F64.is_lt(r2, tol), csr5, Nat.add(it, 1n), s2, r2}

def ac_nlob_s3(r: T2<T2<T2<T2<CSR>>>> & NB, +nn: U32, +rho: F64, +kw: Nat, +tol: F64, +it: Nat) -> ALS:
  (csr4, +s2) = r
  ac_nlob_s4(ac_nb_res(csr4, nn, rho, s2, kw), tol, it, s2)

def ac_nlob_s2(r: T2<T2<T2<T2<CSR>>>> & List<&2, List<&2, List<&2, V.Dir>>>, +nn: U32, +rho: F64, +km: F64, +k: Nat, +kw: Nat, +tol: F64, +it: Nat) -> ALS:
  (csr3, +qs) = r
  ac_nlob_s3(ac_nlob_rr(csr3, nn, km, qs, k, k), nn, rho, kw, tol, it)

def ac_nlob_s1(r: T2<T2<T2<T2<CSR>>>> & XR, +nn: U32, +rho: F64, +km: F64, +d: DF, +k: Nat, +kw: Nat, +tol: F64, +it: Nat, +xs: List<&2, List<&2, List<&2, V.Dir>>>, +ps: List<&2, List<&2, List<&2, V.Dir>>>) -> ALS:
  (csr2, xr) = r
  XR{+ws0, rz} = xr
  +ws = dfl(d, ws0)
  ac_nlob_s2(ac_next(csr2, nn, rho, xs, nb_cat(ws, ps)), nn, rho, km, k, kw, tol, it)

def ac_nlob_s0(op: T2<T2<T2<T2<CSR>>>> & List<&2, List<&2, List<&2, V.Dir>>>, +nn: U32, +rho: F64, +km: F64, +d: DF, +k: Nat, +kw: Nat, +tol: F64, +it: Nat, +xs: List<&2, List<&2, List<&2, V.Dir>>>, +kxs: List<&2, List<&2, List<&2, V.Dir>>>, +lam: List<&2, F64>, +ps: List<&2, List<&2, List<&2, V.Dir>>>) -> ALS:
  (csr1, +mxs) = op
  ac_nlob_s1(ac_solve(csr1, nn, 1.0f64, km, cb_axpy(negs(lam), mxs, kxs), 30n, 0.0f64), nn, rho, km, d, k, kw, tol, it, xs, ps)

def ac_nlob_step(csr: T2<T2<T2<T2<CSR>>>>, +nn: U32, +rho: F64, +km: F64, +d: DF, +k: Nat, +kw: Nat, +tol: F64, +it: Nat, +s: NB) -> ALS:
  NB{+xs, +kxs, +lam, +ps} = s
  ac_nlob_s0(ac_op(csr, nn, 0.0f64, rho, xs), nn, rho, km, d, k, kw, tol, it, xs, kxs, lam, ps)

def ac_nlob_it(n: Nat, st: ALS, +nn: U32, +rho: F64, +km: F64, +d: DF, +k: Nat, +kw: Nat, +tol: F64) -> NL:
  match n:
    case 0n:
      ALS{done, csr, +it, +s, +rr} = st
      NL{s, it, rr}
    case 1n+j:
      ALS{done, csr, +it, +s, +rr} = st
      match done:
        case True{}: NL{s, it, rr}
        case False{}: ac_nlob_it(j, ac_nlob_step(csr, nn, rho, km, d, k, kw, tol, it, s), nn, rho, km, d, k, kw, tol)

def ac_nl_si(+t: NL, +nn: U32, +k: Nat) -> SI:
  NL{+s, +it, +rr} = t
  NB{+xs, kxs, +lam, ps} = s
  SI{ac_out(nn, xs, k), lam, it, rr}

def alob_start3(res: T2<T2<T2<T2<CSR>>>> & F64, +n: Nat, +nn: U32, +rho: F64, +km: F64, +d: DF, +k: Nat, +kw: Nat, +tol: F64, +s0: NB) -> SI:
  (csr4, +r0) = res
  ac_nl_si(ac_nlob_it(n, ALS{F64.is_lt(r0, tol), csr4, 0n, nb_np(s0), r0}, nn, rho, km, d, k, kw, tol), nn, k)

def alob_start2(r: T2<T2<T2<T2<CSR>>>> & NB, +n: Nat, +nn: U32, +rho: F64, +km: F64, +d: DF, +k: Nat, +kw: Nat, +tol: F64) -> SI:
  (csr3, +s0) = r
  alob_start3(ac_nb_res(csr3, nn, rho, s0, kw), n, nn, rho, km, d, k, kw, tol, s0)

def alob_start1(r: T2<T2<T2<T2<CSR>>>> & QB, +n: Nat, +nn: U32, +rho: F64, +km: F64, +d: DF, +k: Nat, +kw: Nat, +tol: F64) -> SI:
  (csr2, +qb) = r
  alob_start2(ac_nlob_rr(csr2, nn, km, qb_q(qb), k, k), n, nn, rho, km, d, k, kw, tol)

def alob_start0(r: T2<T2<T2<T2<CSR>>>> & DF, +n: Nat, +nn: U32, +rho: F64, +km: F64, +k: Nat, +kw: Nat, +tol: F64, +x0: List<&2, List<&2, F64>>) -> SI:
  (csr1, +d) = r
  alob_start1(ac_nmon2(csr1, nn, rho, dfl(d, ac_in(nn, x0))), n, nn, rho, km, d, k, kw, tol)

def lobpcg_arr(n: Nat, +fm: FM, +mask: List<&2, F64>, +k: Nat, +kw: Nat, +tol: F64, +x0: List<&2, List<&2, F64>>, +rb: List<&2, List<&2, F64>>) -> SI:
  FM{+nn, +rows, +rho, +sg} = fm
  alob_start0(ac_df_of(Bool.not(Nat.is_eq(List.length(&2, List<&2, F64>, rb), 0n)), csr_tree_of(nn, rows, mask, precond(fm, mask)), nn, rho, rb), n, nn, rho, F64.mul(sg, rho), k, kw, tol, x0)



def d2_red_join(~B: Data, ~R: Data, ~g: R -> R -> R, r1: B & R, r2: B & R) -> D2<B> & R:
  (+a2, +v1) = r1
  (+b2, +v2) = r2
  (D2{a2, b2}, g(v1, v2))

def d2_red(~A: Data, ~C: Data, ~B: Data, ~R: Data, ~f: C -> A -> (B & R), ~g: R -> R -> R, +c: C, +x: D2<A>) -> D2<B> & R:
  D2{+a, +b} = x
  r1 r2 = f(c, a) f(c, b)
  d2_red_join(~B, ~R, ~g, r1, r2)

def d4_red(~A: Data, ~C: Data, ~B: Data, ~R: Data, ~f: C -> A -> (B & R), ~g: R -> R -> R, +c: C, +x: D2<D2<A>>) -> D2<D2<B>> & R:
  D2{+a, +b} = x
  r1 r2 = d2_red(~A, ~C, ~B, ~R, ~f, ~g, c, a) d2_red(~A, ~C, ~B, ~R, ~f, ~g, c, b)
  d2_red_join(~D2<B>, ~R, ~g, r1, r2)

def d8_red(~A: Data, ~C: Data, ~B: Data, ~R: Data, ~f: C -> A -> (B & R), ~g: R -> R -> R, +c: C, +x: D2<D2<D2<A>>>) -> D2<D2<D2<B>>> & R:
  D2{+a, +b} = x
  r1 r2 = d4_red(~A, ~C, ~B, ~R, ~f, ~g, c, a) d4_red(~A, ~C, ~B, ~R, ~f, ~g, c, b)
  d2_red_join(~D2<D2<B>>, ~R, ~g, r1, r2)

def d16_red(~A: Data, ~C: Data, ~B: Data, ~R: Data, ~f: C -> A -> (B & R), ~g: R -> R -> R, +c: C, +x: D2<D2<D2<D2<A>>>>) -> D2<D2<D2<D2<B>>>> & R:
  D2{+a, +b} = x
  r1 r2 = d8_red(~A, ~C, ~B, ~R, ~f, ~g, c, a) d8_red(~A, ~C, ~B, ~R, ~f, ~g, c, b)
  d2_red_join(~D2<D2<D2<B>>>, ~R, ~g, r1, r2)

def d2_seq_r(~B: Data, ~S: Data, +a2: B, r: B & S) -> D2<B> & S:
  (+b2, +s2) = r
  (D2{a2, b2}, s2)

def d2_seq_l(~A: Data, ~C: Data, ~B: Data, ~S: Data, ~f: C -> A -> S -> (B & S), +c: C, lr: B & S, +b: A) -> D2<B> & S:
  (+a2, +s1) = lr
  d2_seq_r(~B, ~S, a2, f(c, b, s1))

def d2_seq(~A: Data, ~C: Data, ~B: Data, ~S: Data, ~f: C -> A -> S -> (B & S), +c: C, +x: D2<A>, +s: S) -> D2<B> & S:
  D2{+a, +b} = x
  d2_seq_l(~A, ~C, ~B, ~S, ~f, c, f(c, a, s), b)

def d4_seq_l(~A: Data, ~C: Data, ~B: Data, ~S: Data, ~f: C -> A -> S -> (B & S), +c: C, lr: D2<B> & S, +b: D2<A>) -> D2<D2<B>> & S:
  (+a2, +s1) = lr
  d2_seq_r(~D2<B>, ~S, a2, d2_seq(~A, ~C, ~B, ~S, ~f, c, b, s1))

def d4_seq(~A: Data, ~C: Data, ~B: Data, ~S: Data, ~f: C -> A -> S -> (B & S), +c: C, +x: D2<D2<A>>, +s: S) -> D2<D2<B>> & S:
  D2{+a, +b} = x
  d4_seq_l(~A, ~C, ~B, ~S, ~f, c, d2_seq(~A, ~C, ~B, ~S, ~f, c, a, s), b)

def d8_seq_l(~A: Data, ~C: Data, ~B: Data, ~S: Data, ~f: C -> A -> S -> (B & S), +c: C, lr: D2<D2<B>> & S, +b: D2<D2<A>>) -> D2<D2<D2<B>>> & S:
  (+a2, +s1) = lr
  d2_seq_r(~D2<D2<B>>, ~S, a2, d4_seq(~A, ~C, ~B, ~S, ~f, c, b, s1))

def d8_seq(~A: Data, ~C: Data, ~B: Data, ~S: Data, ~f: C -> A -> S -> (B & S), +c: C, +x: D2<D2<D2<A>>>, +s: S) -> D2<D2<D2<B>>> & S:
  D2{+a, +b} = x
  d8_seq_l(~A, ~C, ~B, ~S, ~f, c, d4_seq(~A, ~C, ~B, ~S, ~f, c, a, s), b)

def d16_seq_l(~A: Data, ~C: Data, ~B: Data, ~S: Data, ~f: C -> A -> S -> (B & S), +c: C, lr: D2<D2<D2<B>>> & S, +b: D2<D2<D2<A>>>) -> D2<D2<D2<D2<B>>>> & S:
  (+a2, +s1) = lr
  d2_seq_r(~D2<D2<D2<B>>>, ~S, a2, d8_seq(~A, ~C, ~B, ~S, ~f, c, b, s1))

def d16_seq(~A: Data, ~C: Data, ~B: Data, ~S: Data, ~f: C -> A -> S -> (B & S), +c: C, +x: D2<D2<D2<D2<A>>>>, +s: S) -> D2<D2<D2<D2<B>>>> & S:
  D2{+a, +b} = x
  d16_seq_l(~A, ~C, ~B, ~S, ~f, c, d8_seq(~A, ~C, ~B, ~S, ~f, c, a, s), b)

type FCSR is Data:
  FCSR{ base: U32, nrow: U32, ptr: ByteBuf, col: ByteBuf, val: F64Buf, m: F64Buf, pc: F64Buf }

type FCSRB is Data:
  FCSRB{ ptr: ByteBuf, col: ByteBuf, val: F64Buf, off: U32 }

def fcsr_fill_row(es: List<&2, BE>, ptr: ByteBuf, col: ByteBuf, val: F64Buf, +off: U32) -> FCSRB:
  match es:
    case []: FCSRB{ByteBuf.push_u32_le(ptr, off), col, val, off}
    case +h <> +t:
      BE{rr, +c, +k, +m} = h
      M9{+a, +b, +c2, +d, +e, +f, +g, +hh, +i} = k
      +v1 = F64Buf.push(F64Buf.push(F64Buf.push(F64Buf.push(F64Buf.push(val, a), b), c2), d), e)
      +v2 = F64Buf.push(F64Buf.push(F64Buf.push(F64Buf.push(F64Buf.push(v1, f), g), hh), i), m)
      fcsr_fill_row(t, ptr, ByteBuf.push_u32_le(col, c), v2, U32.add(off, 1))

def fcsr_fill_rows(rows: List<&2, List<&2, BE>>, st: FCSRB) -> FCSRB:
  match rows:
    case []: st
    case +r <> +t:
      FCSRB{ptr, col, val, +off} = st
      fcsr_fill_rows(t, fcsr_fill_row(r, ptr, col, val, off))

def dirs_to_fb_go(ds: List<&2, V.Dir>, acc: F64Buf) -> F64Buf:
  match ds:
    case []: acc
    case +d <> +t:
      dirs_to_fb_go(t, F64Buf.push(F64Buf.push(F64Buf.push(acc, S.dx(d)), S.dy(d)), S.dz(d)))

def dirs_to_fb(+ds: List<&2, V.Dir>, +n: U32) -> F64Buf:
  dirs_to_fb_go(ds, F64Buf.with_cap(U32.mul(n, 3)))

def f64s_to_fb_go(xs: List<&2, F64>, acc: F64Buf) -> F64Buf:
  match xs:
    case []: acc
    case +x <> +t: f64s_to_fb_go(t, F64Buf.push(acc, x))

def f64s_to_fb(+xs: List<&2, F64>) -> F64Buf:
  f64s_to_fb_go(xs, F64Buf.with_cap(U32.from_nat(List.length(&2, F64, xs))))

def fb_to_f64s_rev(rem: Nat, +i: U32, +b: F64Buf, +acc: List<&2, F64>) -> List<&2, F64>:
  match rem:
    case 0n: acc
    case 1n+j:
      +p = U32.sub(i, 1)
      fb_to_f64s_rev(j, p, b, F64Buf.get(b, p) <> acc)

def fb_to_f64s(+b: F64Buf, +acc: List<&2, F64>) -> List<&2, F64>:
  +n = F64Buf.len(b)
  fb_to_f64s_rev(U32.to_nat(n), n, b, acc)

def fcsr_pack(+base: U32, +nrow: U32, st: FCSRB, +ms: List<&2, V.Dir>, +pcs: List<&2, V.Dir>) -> FCSR:
  FCSRB{ptr, col, val, off} = st
  FCSR{base, nrow, ptr, col, val, dirs_to_fb(ms, nrow), dirs_to_fb(pcs, nrow)}

def fcsr_of(+sp: CSpec) -> FCSR:
  CSpec{+base, +rows, +ms, +pcs} = sp
  +nrow = B.ulen(List<&2, BE>, rows)
  +nnz = rows_nnz(rows, 0)
  +p0 = ByteBuf.push_u32_le(ByteBuf.with_cap(U32.mul(U32.add(nrow, 1), 4)), 0)
  fcsr_pack(base, nrow, fcsr_fill_rows(rows, FCSRB{p0, ByteBuf.with_cap(U32.mul(nnz, 4)), F64Buf.with_cap(U32.mul(nnz, 10)), 0}), ms, pcs)

def fcsr_t2(+sps: List<&2, CSpec>, +i: Nat) -> D2<FCSR>:
  a b = fcsr_of(nth_cspec(sps, i)) fcsr_of(nth_cspec(sps, Nat.add(i, 1n)))
  D2{a, b}

def fcsr_t4(+sps: List<&2, CSpec>, +i: Nat) -> D2<D2<FCSR>>:
  a b = fcsr_t2(sps, i) fcsr_t2(sps, Nat.add(i, 2n))
  D2{a, b}

def fcsr_t8(+sps: List<&2, CSpec>, +i: Nat) -> D2<D2<D2<FCSR>>>:
  a b = fcsr_t4(sps, i) fcsr_t4(sps, Nat.add(i, 4n))
  D2{a, b}

def fcsr_t16(+sps: List<&2, CSpec>) -> D2<D2<D2<D2<FCSR>>>>:
  a b = fcsr_t8(sps, 0n) fcsr_t8(sps, 8n)
  D2{a, b}




def d2_zmap(~A: Data, ~B: Data, ~C: Data, ~R: Data, ~f: C -> A -> B -> R, +c: C, x: D2<A>, y: D2<B>) -> D2<R>:
  D2{xa, xb} = x
  D2{ya, yb} = y
  ra rb = f(c, xa, ya) f(c, xb, yb)
  D2{ra, rb}

def d4_zmap(~A: Data, ~B: Data, ~C: Data, ~R: Data, ~f: C -> A -> B -> R, +c: C, x: D2<D2<A>>, y: D2<D2<B>>) -> D2<D2<R>>:
  D2{xa, xb} = x
  D2{ya, yb} = y
  ra rb = d2_zmap(~A, ~B, ~C, ~R, ~f, c, xa, ya) d2_zmap(~A, ~B, ~C, ~R, ~f, c, xb, yb)
  D2{ra, rb}

def d8_zmap(~A: Data, ~B: Data, ~C: Data, ~R: Data, ~f: C -> A -> B -> R, +c: C, x: D2<D2<D2<A>>>, y: D2<D2<D2<B>>>) -> D2<D2<D2<R>>>:
  D2{xa, xb} = x
  D2{ya, yb} = y
  ra rb = d4_zmap(~A, ~B, ~C, ~R, ~f, c, xa, ya) d4_zmap(~A, ~B, ~C, ~R, ~f, c, xb, yb)
  D2{ra, rb}

def d16_zmap(~A: Data, ~B: Data, ~C: Data, ~R: Data, ~f: C -> A -> B -> R, +c: C, x: D2<D2<D2<D2<A>>>>, y: D2<D2<D2<D2<B>>>>) -> D2<D2<D2<D2<R>>>>:
  D2{xa, xb} = x
  D2{ya, yb} = y
  ra rb = d8_zmap(~A, ~B, ~C, ~R, ~f, c, xa, ya) d8_zmap(~A, ~B, ~C, ~R, ~f, c, xb, yb)
  D2{ra, rb}

def d2_zred(~A: Data, ~B: Data, ~C: Data, ~R: Data, ~f: C -> A -> B -> R, ~g: R -> R -> R, +c: C, x: D2<A>, y: D2<B>) -> R:
  D2{xa, xb} = x
  D2{ya, yb} = y
  ra rb = f(c, xa, ya) f(c, xb, yb)
  g(ra, rb)

def d4_zred(~A: Data, ~B: Data, ~C: Data, ~R: Data, ~f: C -> A -> B -> R, ~g: R -> R -> R, +c: C, x: D2<D2<A>>, y: D2<D2<B>>) -> R:
  D2{xa, xb} = x
  D2{ya, yb} = y
  ra rb = d2_zred(~A, ~B, ~C, ~R, ~f, ~g, c, xa, ya) d2_zred(~A, ~B, ~C, ~R, ~f, ~g, c, xb, yb)
  g(ra, rb)

def d8_zred(~A: Data, ~B: Data, ~C: Data, ~R: Data, ~f: C -> A -> B -> R, ~g: R -> R -> R, +c: C, x: D2<D2<D2<A>>>, y: D2<D2<D2<B>>>) -> R:
  D2{xa, xb} = x
  D2{ya, yb} = y
  ra rb = d4_zred(~A, ~B, ~C, ~R, ~f, ~g, c, xa, ya) d4_zred(~A, ~B, ~C, ~R, ~f, ~g, c, xb, yb)
  g(ra, rb)

def d16_zred(~A: Data, ~B: Data, ~C: Data, ~R: Data, ~f: C -> A -> B -> R, ~g: R -> R -> R, +c: C, x: D2<D2<D2<D2<A>>>>, y: D2<D2<D2<D2<B>>>>) -> R:
  D2{xa, xb} = x
  D2{ya, yb} = y
  ra rb = d8_zred(~A, ~B, ~C, ~R, ~f, ~g, c, xa, ya) d8_zred(~A, ~B, ~C, ~R, ~f, ~g, c, xb, yb)
  g(ra, rb)

def d2_zseq(~A: Data, ~B: Data, ~C: Data, ~S: Data, ~f: C -> A -> B -> S -> S, +c: C, x: D2<A>, y: D2<B>, s: S) -> S:
  D2{xa, xb} = x
  D2{ya, yb} = y
  f(c, xb, yb, f(c, xa, ya, s))

def d4_zseq(~A: Data, ~B: Data, ~C: Data, ~S: Data, ~f: C -> A -> B -> S -> S, +c: C, x: D2<D2<A>>, y: D2<D2<B>>, s: S) -> S:
  D2{xa, xb} = x
  D2{ya, yb} = y
  d2_zseq(~A, ~B, ~C, ~S, ~f, c, xb, yb, d2_zseq(~A, ~B, ~C, ~S, ~f, c, xa, ya, s))

def d8_zseq(~A: Data, ~B: Data, ~C: Data, ~S: Data, ~f: C -> A -> B -> S -> S, +c: C, x: D2<D2<D2<A>>>, y: D2<D2<D2<B>>>, s: S) -> S:
  D2{xa, xb} = x
  D2{ya, yb} = y
  d4_zseq(~A, ~B, ~C, ~S, ~f, c, xb, yb, d4_zseq(~A, ~B, ~C, ~S, ~f, c, xa, ya, s))

def d16_zseq(~A: Data, ~B: Data, ~C: Data, ~S: Data, ~f: C -> A -> B -> S -> S, +c: C, x: D2<D2<D2<D2<A>>>>, y: D2<D2<D2<D2<B>>>>, s: S) -> S:
  D2{xa, xb} = x
  D2{ya, yb} = y
  d8_zseq(~A, ~B, ~C, ~S, ~f, c, xb, yb, d8_zseq(~A, ~B, ~C, ~S, ~f, c, xa, ya, s))

def fb_add2(a: F64Buf, b: F64Buf) -> F64Buf:
  F64Buf.axpy(a, 1.0f64, b)

type FT<A: Data> is Data:
  F1{ a: A }
  F4{ t: D2<D2<A>> }
  F16{ t: D2<D2<D2<D2<A>>>> }

def ft_map(~A: Data, ~C: Data, ~B: Data, ~f: C -> A -> B, +c: C, +x: FT<A>) -> FT<B>:
  match x:
    case F1{+a}: F1{f(c, a)}
    case F4{+t}: F4{d4_map(~A, ~C, ~B, ~f, c, t)}
    case F16{+t}: F16{d16_map(~A, ~C, ~B, ~f, c, t)}

def f1_red_w(~B: Data, ~R: Data, r: B & R) -> FT<B> & R:
  (+b, +v) = r
  (F1{b}, v)

def f4_red_w(~B: Data, ~R: Data, r: D2<D2<B>> & R) -> FT<B> & R:
  (+b, +v) = r
  (F4{b}, v)

def f16_red_w(~B: Data, ~R: Data, r: D2<D2<D2<D2<B>>>> & R) -> FT<B> & R:
  (+b, +v) = r
  (F16{b}, v)

def ft_red(~A: Data, ~C: Data, ~B: Data, ~R: Data, ~f: C -> A -> (B & R), ~g: R -> R -> R, +c: C, +x: FT<A>) -> FT<B> & R:
  match x:
    case F1{+a}: f1_red_w(~B, ~R, f(c, a))
    case F4{+t}: f4_red_w(~B, ~R, d4_red(~A, ~C, ~B, ~R, ~f, ~g, c, t))
    case F16{+t}: f16_red_w(~B, ~R, d16_red(~A, ~C, ~B, ~R, ~f, ~g, c, t))

def ft_seq(~A: Data, ~C: Data, ~B: Data, ~S: Data, ~f: C -> A -> S -> (B & S), +c: C, +x: FT<A>, +s: S) -> FT<B> & S:
  match x:
    case F1{+a}: f1_red_w(~B, ~S, f(c, a, s))
    case F4{+t}: f4_red_w(~B, ~S, d4_seq(~A, ~C, ~B, ~S, ~f, c, t, s))
    case F16{+t}: f16_red_w(~B, ~S, d16_seq(~A, ~C, ~B, ~S, ~f, c, t, s))

def d4_hd(~A: Data, +t: D2<D2<A>>) -> A:
  D2{+a, b} = t
  D2{+x, y} = a
  x

def d16_hd4(~A: Data, +t: D2<D2<D2<D2<A>>>>) -> D2<D2<A>>:
  D2{+a, b} = t
  D2{+x, y} = a
  x

def d16_hd(~A: Data, +t: D2<D2<D2<D2<A>>>>) -> A:
  d4_hd(~A, d16_hd4(~A, t))

def ft_zmap(~A: Data, ~B: Data, ~C: Data, ~R: Data, ~f: C -> A -> B -> R, +c: C, +x: FT<A>, +y: FT<B>) -> FT<R>:
  match x y:
    case F1{+xa} F1{+ya}: F1{f(c, xa, ya)}
    case F4{+xt} F4{+yt}: F4{d4_zmap(~A, ~B, ~C, ~R, ~f, c, xt, yt)}
    case F16{+xt} F16{+yt}: F16{d16_zmap(~A, ~B, ~C, ~R, ~f, c, xt, yt)}
    case F1{+xa} F4{+yt}: F1{f(c, xa, d4_hd(~B, yt))}
    case F1{+xa} F16{+yt}: F1{f(c, xa, d16_hd(~B, yt))}
    case F4{+xt} F1{+ya}: F1{f(c, d4_hd(~A, xt), ya)}
    case F4{+xt} F16{+yt}: F4{d4_zmap(~A, ~B, ~C, ~R, ~f, c, xt, d16_hd4(~B, yt))}
    case F16{+xt} F1{+ya}: F1{f(c, d16_hd(~A, xt), ya)}
    case F16{+xt} F4{+yt}: F4{d4_zmap(~A, ~B, ~C, ~R, ~f, c, d16_hd4(~A, xt), yt)}

def ft_zred(~A: Data, ~B: Data, ~C: Data, ~R: Data, ~f: C -> A -> B -> R, ~g: R -> R -> R, +c: C, +x: FT<A>, +y: FT<B>) -> R:
  match x y:
    case F1{+xa} F1{+ya}: f(c, xa, ya)
    case F4{+xt} F4{+yt}: d4_zred(~A, ~B, ~C, ~R, ~f, ~g, c, xt, yt)
    case F16{+xt} F16{+yt}: d16_zred(~A, ~B, ~C, ~R, ~f, ~g, c, xt, yt)
    case F1{+xa} F4{+yt}: f(c, xa, d4_hd(~B, yt))
    case F1{+xa} F16{+yt}: f(c, xa, d16_hd(~B, yt))
    case F4{+xt} F1{+ya}: f(c, d4_hd(~A, xt), ya)
    case F4{+xt} F16{+yt}: d4_zred(~A, ~B, ~C, ~R, ~f, ~g, c, xt, d16_hd4(~B, yt))
    case F16{+xt} F1{+ya}: f(c, d16_hd(~A, xt), ya)
    case F16{+xt} F4{+yt}: d4_zred(~A, ~B, ~C, ~R, ~f, ~g, c, d16_hd4(~A, xt), yt)

def ft_zseq(~A: Data, ~B: Data, ~C: Data, ~S: Data, ~f: C -> A -> B -> S -> S, +c: C, +x: FT<A>, +y: FT<B>, +s: S) -> S:
  match x y:
    case F1{+xa} F1{+ya}: f(c, xa, ya, s)
    case F4{+xt} F4{+yt}: d4_zseq(~A, ~B, ~C, ~S, ~f, c, xt, yt, s)
    case F16{+xt} F16{+yt}: d16_zseq(~A, ~B, ~C, ~S, ~f, c, xt, yt, s)
    case _ _: s

def fcsr_tree_m(med: Bool, +nn: U32, +rows: List<&2, List<&2, BE>>, +mask: List<&2, F64>, +pc: List<&2, F64>) -> FT<FCSR>:
  match med:
    case True{}:
      +w = U32.add(U32.div(nn, 4), 1)
      +sps = cspecs_zip(cut_g(List<&2, BE>, 4n, rows, w), cut_g(V.Dir, 4n, trip(mask), w), cut_g(V.Dir, 4n, trip(pc), w), 0)
      F4{fcsr_t4(sps, 0n)}
    case False{}:
      +w = U32.add(U32.div(nn, 16), 1)
      +sps = cspecs_zip(cut_g(List<&2, BE>, 16n, rows, w), cut_g(V.Dir, 16n, trip(mask), w), cut_g(V.Dir, 16n, trip(pc), w), 0)
      F16{fcsr_t16(sps)}

def fcsr_tree_s(small: Bool, +nn: U32, +rows: List<&2, List<&2, BE>>, +mask: List<&2, F64>, +pc: List<&2, F64>) -> FT<FCSR>:
  match small:
    case True{}: F1{fcsr_of(CSpec{0, rows, trip(mask), trip(pc)})}
    case False{}: fcsr_tree_m(U32.is_lt(nn, 8192), nn, rows, mask, pc)

def fcsr_tree_of(+nn: U32, +rows: List<&2, List<&2, BE>>, +mask: List<&2, F64>, +pc: List<&2, F64>) -> FT<FCSR>:
  F1{fcsr_of(CSpec{0, rows, trip(mask), trip(pc)})}


type FC1 is Data:
  FC1{ csr: FCSR, x: F64Buf, r: F64Buf, p: F64Buf, q: F64Buf }

type Q1F is Data:
  Q1F{ pa: F64Buf, ks: F64, ms: F64 }

def fc1_init_f(rhs: F64Buf, csr: FCSR) -> FC1 & F64:
  FCSR{+base, +nrow, +ptr, +col, +val, +m, +pc} = csr
  +n3 = U32.mul(nrow, 3)
  +r0 = F64Buf.slice(rhs, U32.mul(base, 3), n3)
  +p0 = F64Buf.hadam(F64Buf.clone(r0), pc)
  +d0 = F64Buf.dot(r0, p0)
  (FC1{FCSR{base, nrow, ptr, col, val, m, pc}, F64Buf.new(n3, 0.0f64), r0, p0, F64Buf.new(n3, 0.0f64)}, d0)

def fc1_q_f(qc: Q1F, c: FC1) -> FC1 & F64:
  Q1F{+pa, +ks, +ms} = qc
  FC1{+csr, x, r, +p, q} = c
  FCSR{+base, +nrow, +ptr, +col, +val, +m, +pc} = csr
  +q2 = F64Buf.bsr3_spmv(q, ptr, col, val, pa, m, ks, ms, 1)
  +pq = F64Buf.dot(p, q2)
  (FC1{csr, x, r, p, q2}, pq)

def fc1_r_f(rc: R1C, c: FC1) -> FC1 & F64:
  R1C{+al, +na} = rc
  FC1{+csr, x, r, +p, +q} = c
  FCSR{base, nrow, ptr, col, val, m, +pc} = csr
  +x2 = F64Buf.axpy(x, al, p)
  +r2 = F64Buf.axpy(r, na, q)
  +z2 = F64Buf.hadam(F64Buf.copy_at(q, 0, r2), pc)
  +rz = F64Buf.dot(r2, z2)
  (FC1{csr, x2, r2, p, z2}, rz)

def fc1_p_f(be: F64, c: FC1) -> FC1:
  FC1{+csr, x, r, p, +q} = c
  FC1{csr, x, r, F64Buf.xpay(p, be, q), q}

def fc1_g_f(u: U32, c: FC1, pa: F64Buf) -> FC1 & F64Buf:
  FC1{+csr, x, r, +p, q} = c
  FCSR{+base, nrow, ptr, col, val, m, pc} = csr
  (FC1{csr, x, r, p, q}, F64Buf.copy_at(pa, U32.mul(base, 3), p))

type FP1S is Data:
  FP1S{ done: Bool, t: FT<FC1>, pa: F64Buf, rz: F64 }

def fpcg1_pack(g: FT<FC1> & F64Buf, +rz2: F64) -> FP1S:
  (t3, pa2) = g
  FP1S{False{}, t3, pa2, rz2}

def fpcg1_done(done2: Bool, t2: FT<FC1>, pa: F64Buf, +rz: F64, +rz2: F64) -> FP1S:
  match done2:
    case True{}: FP1S{True{}, t2, pa, rz2}
    case False{}: fpcg1_pack(ft_seq(~FC1, ~U32, ~FC1, ~F64Buf, ~fc1_g_f, 0, ft_map(~FC1, ~F64, ~FC1, ~fc1_p_f, sdiv(rz2, rz), t2), pa), rz2)

def fpcg1_s2(r2: FT<FC1> & F64, pa: F64Buf, +rz: F64, +tol: F64) -> FP1S:
  (t2, +rz2) = r2
  fpcg1_done(F64.is_le(rz2, tol), t2, pa, rz, rz2)

def fpcg1_s1(rq: FT<FC1> & F64, pa: F64Buf, +rz: F64, +tol: F64) -> FP1S:
  (t1, +pq) = rq
  +al = sdiv(rz, pq)
  fpcg1_s2(ft_red(~FC1, ~R1C, ~FC1, ~F64, ~fc1_r_f, ~f64_add2, R1C{al, F64.neg(al)}, t1), pa, rz, tol)

def fpcg1_run(f: Nat, st: FP1S, +ks: F64, +ms: F64, +tol: F64) -> FP1S:
  match f:
    case 0n: st
    case 1n+g:
      FP1S{done, t, +pa, +rz} = st
      match done:
        case True{}: FP1S{True{}, t, pa, rz}
        case False{}: fpcg1_run(g, fpcg1_s1(ft_red(~FC1, ~Q1F, ~FC1, ~F64, ~fc1_q_f, ~f64_add2, Q1F{pa, ks, ms}, t), pa, rz, tol), ks, ms, tol)

def fc1_ext_x(c: FC1, +acc: List<&2, F64>) -> List<&2, F64>:
  FC1{csr, +x, r, p, q} = c
  fb_to_f64s(x, acc)

def t2_ext_fx1(t: D2<FC1>, +acc: List<&2, F64>) -> List<&2, F64>:
  D2{a, b} = t
  fc1_ext_x(a, fc1_ext_x(b, acc))

def t4_ext_fx1(t: D2<D2<FC1>>, +acc: List<&2, F64>) -> List<&2, F64>:
  D2{a, b} = t
  t2_ext_fx1(a, t2_ext_fx1(b, acc))

def t8_ext_fx1(t: D2<D2<D2<FC1>>>, +acc: List<&2, F64>) -> List<&2, F64>:
  D2{a, b} = t
  t4_ext_fx1(a, t4_ext_fx1(b, acc))

def t16_ext_fx1(t: FT<FC1>) -> List<&2, F64>:
  match t:
    case F1{a}: fc1_ext_x(a, [])
    case F4{x}: t4_ext_fx1(x, [])
    case F16{x}:
      D2{a, b} = x
      t8_ext_fx1(a, t8_ext_fx1(b, []))

def fsolve1_fin(st: FP1S) -> SV:
  FP1S{done, t, pa, +rz} = st
  SV{[t16_ext_fx1(t)], F64.max(rz, 0.0f64)}

def fsolve1_go(g: FT<FC1> & F64Buf, +n: Nat, +ks: F64, +ms: F64, +rz0: F64, +rtol: F64) -> SV:
  (t, pa) = g
  fsolve1_fin(fpcg1_run(n, FP1S{False{}, t, pa, rz0}, ks, ms, F64.mul(F64.mul(rtol, rtol), F64.max(rz0, 0.0f64))))

type FP1F is Data:
  FP1F{ done: Bool, c: FC1, rz: F64 }

def fpcg1_f1_fin(done: Bool, +csr: FCSR, x2: F64Buf, r2: F64Buf, p: F64Buf, +z2: F64Buf, +rz: F64, +rz2: F64) -> FP1F:
  match done:
    case True{}: FP1F{True{}, FC1{csr, x2, r2, p, z2}, rz2}
    case False{}: FP1F{False{}, FC1{csr, x2, r2, F64Buf.xpay(p, sdiv(rz2, rz), z2), z2}, rz2}

def fpcg1_f1_s3(+csr: FCSR, x2: F64Buf, +r2: F64Buf, p: F64Buf, +z2: F64Buf, +rz: F64, +tol: F64) -> FP1F:
  +rz2 = F64Buf.dot(r2, z2)
  fpcg1_f1_fin(F64.is_le(rz2, tol), csr, x2, r2, p, z2, rz, rz2)

def fpcg1_f1_s2(+csr: FCSR, x: F64Buf, r: F64Buf, +p: F64Buf, +q: F64Buf, +rz: F64, +tol: F64, +al: F64) -> FP1F:
  FCSR{base, nrow, ptr, col, val, m, +pc} = csr
  +x2 = F64Buf.axpy(x, al, p)
  +r2 = F64Buf.axpy(r, F64.neg(al), q)
  +z2 = F64Buf.hadam(F64Buf.copy_at(q, 0, r2), pc)
  fpcg1_f1_s3(csr, x2, r2, p, z2, rz, tol)

def fpcg1_f1_s1(+csr: FCSR, x: F64Buf, r: F64Buf, +p: F64Buf, +q: F64Buf, +rz: F64, +tol: F64) -> FP1F:
  +pq = F64Buf.dot(p, q)
  fpcg1_f1_s2(csr, x, r, p, q, rz, tol, sdiv(rz, pq))

def fpcg1_f1_step(c: FC1, +ks: F64, +ms: F64, +rz: F64, +tol: F64) -> FP1F:
  FC1{+csr, x, r, +p, q} = c
  FCSR{base, nrow, +ptr, +col, +val, +m, pc} = csr
  +q2 = F64Buf.bsr3_spmv(q, ptr, col, val, p, m, ks, ms, 1)
  fpcg1_f1_s1(csr, x, r, p, q2, rz, tol)

def fpcg1_f1_run(f: Nat, st: FP1F, +ks: F64, +ms: F64, +tol: F64) -> FP1F:
  match f:
    case 0n: st
    case 1n+g:
      FP1F{done, c, +rz} = st
      match done:
        case True{}: FP1F{True{}, c, rz}
        case False{}: fpcg1_f1_run(g, fpcg1_f1_step(c, ks, ms, rz, tol), ks, ms, tol)

def fpcg1_f1_out(st: FP1F) -> SV:
  FP1F{done, c, +rz} = st
  FC1{csr, +x, r, p, q} = c
  SV{[fb_to_f64s(x, [])], F64.max(rz, 0.0f64)}

def fsolve1_s(ir: FT<FC1> & F64, +nn: U32, +n: Nat, +ks: F64, +ms: F64, +rtol: F64) -> SV:
  (t0, +rz0) = ir
  match t0:
    case F1{c}: fpcg1_f1_out(fpcg1_f1_run(n, FP1F{False{}, c, rz0}, ks, ms, F64.mul(F64.mul(rtol, rtol), F64.max(rz0, 0.0f64))))
    case F4{x}: fsolve1_go(ft_seq(~FC1, ~U32, ~FC1, ~F64Buf, ~fc1_g_f, 0, F4{x}, F64Buf.new(U32.mul(nn, 3), 0.0f64)), n, ks, ms, rz0, rtol)
    case F16{x}: fsolve1_go(ft_seq(~FC1, ~U32, ~FC1, ~F64Buf, ~fc1_g_f, 0, F16{x}, F64Buf.new(U32.mul(nn, 3), 0.0f64)), n, ks, ms, rz0, rtol)

def asolve1(+fm: FM, +mask: List<&2, F64>, +pc: List<&2, F64>, +rhs: List<&2, F64>, +n: Nat, +rtol: F64) -> SV:
  FM{+nn, +rows, +rho, +sg} = fm
  fsolve1_s(ft_red(~FCSR, ~F64Buf, ~FC1, ~F64, ~fc1_init_f, ~f64_add2, f64s_to_fb(rhs), fcsr_tree_of(nn, rows, mask, pc)), nn, n, 1.0f64, F64.mul(sg, rho), rtol)


type FCV is Data:
  FCV{ k: U32, ch: FT<F64Buf> }

def fcv_k(+v: FCV) -> U32:
  FCV{+k, ch} = v
  k

def fcv_ch(+v: FCV) -> FT<F64Buf>:
  FCV{k, +ch} = v
  ch

def col_sc_fb(fs: List<&2, F64>, +idx: U32, +st: U32, b: F64Buf) -> F64Buf:
  match fs:
    case []: b
    case +x <> +t1:
      match t1:
        case []: b
        case +y <> +t2:
          match t2:
            case []: b
            case +z <> +t3:
              +b1 = F64Buf.set(F64Buf.set(F64Buf.set(b, idx, x), U32.add(idx, 1), y), U32.add(idx, 2), z)
              col_sc_fb(t3, U32.add(idx, st), st, b1)

def cols_sc_fb(cols: List<&2, List<&2, F64>>, +j: U32, +st: U32, b: F64Buf) -> F64Buf:
  match cols:
    case []: b
    case +c <> +t: cols_sc_fb(t, U32.add(j, 1), st, col_sc_fb(c, U32.mul(j, 3), st, b))

type SlC is Data:
  SlC{ all: F64Buf, k: U32 }

def fcv_sl_f(c: SlC, csr: FCSR) -> F64Buf:
  SlC{+all, +k} = c
  FCSR{+base, +nrow, ptr, col, val, m, pc} = csr
  +st = U32.mul(k, 3)
  F64Buf.slice(all, U32.mul(base, st), U32.mul(nrow, st))

def fcv_in(+csr: FT<FCSR>, +nn: U32, +cols: List<&2, List<&2, F64>>) -> FCV:
  +ku = U32.from_nat(List.length(&2, List<&2, F64>, cols))
  +st = U32.mul(ku, 3)
  +all = cols_sc_fb(cols, 0, st, F64Buf.new(U32.mul(nn, st), 0.0f64))
  FCV{ku, ft_map(~FCSR, ~SlC, ~F64Buf, ~fcv_sl_f, SlC{all, ku}, csr)}

def fcv_g_f(k: U32, csr: FCSR, x: F64Buf, acc: F64Buf) -> F64Buf:
  FCSR{+base, nrow, ptr, col, val, m, pc} = csr
  F64Buf.copy_at(acc, U32.mul(base, U32.mul(k, 3)), x)

def fcv_ga_col_rev(rem: Nat, +idx: U32, +st: U32, +b: F64Buf, +acc: List<&2, F64>) -> List<&2, F64>:
  match rem:
    case 0n: F64Buf.get(b, idx) <> F64Buf.get(b, U32.add(idx, 1)) <> F64Buf.get(b, U32.add(idx, 2)) <> acc
    case 1n+j:
      +p = U32.sub(idx, st)
      fcv_ga_col_rev(j, p, st, b, F64Buf.get(b, idx) <> F64Buf.get(b, U32.add(idx, 1)) <> F64Buf.get(b, U32.add(idx, 2)) <> acc)

def fcv_ga_col(nr: Nat, +col: U32, +st: U32, +b: F64Buf) -> List<&2, F64>:
  match nr:
    case 0n: []
    case 1n+(+j):
      +last = U32.add(U32.mul(U32.from_nat(j), st), U32.mul(col, 3))
      fcv_ga_col_rev(j, last, st, b, [])

def fcv_ga_cols(rem: Nat, +j: U32, +nn: U32, +st: U32, +b: F64Buf) -> List<&2, List<&2, F64>>:
  match rem:
    case 0n: []
    case 1n+r: fcv_ga_col(U32.to_nat(nn), j, st, b) <> fcv_ga_cols(r, U32.add(j, 1), nn, st, b)

def fcv_out(+csr: FT<FCSR>, +nn: U32, +v: FCV) -> List<&2, List<&2, F64>>:
  FCV{+k, +ch} = v
  +st = U32.mul(k, 3)
  +all = ft_zseq(~FCSR, ~F64Buf, ~U32, ~F64Buf, ~fcv_g_f, k, csr, ch, F64Buf.new(U32.mul(nn, st), 0.0f64))
  fcv_ga_cols(U32.to_nat(k), 0, nn, st, all)

def fcv_mask_g_go(+k: U32, csr: FCSR, x: F64Buf, acc: F64Buf) -> F64Buf:
  FCSR{+base, nrow, ptr, col, val, +m, pc} = csr
  F64Buf.copy_at(acc, U32.mul(base, U32.mul(k, 3)), F64Buf.mask_k(F64Buf.clone(x), m, k))

def fcv_mask_g_f(k: U32, csr: FCSR, x: F64Buf, acc: F64Buf) -> F64Buf:
  fcv_mask_g_go(k, csr, x, acc)

type FOpC is Data:
  FOpC{ x: F64Buf, ks: F64, ms: F64, k: U32 }

def fop_ch_f(c: FOpC, csr: FCSR) -> F64Buf:
  FOpC{+x, +ks, +ms, +k} = c
  FCSR{base, nrow, +ptr, +col, +val, +m, pc} = csr
  F64Buf.bsr3_spmv(F64Buf.empty(), ptr, col, val, x, m, ks, ms, k)

def fc_op(+csr: FT<FCSR>, +nn: U32, +ks: F64, +ms: F64, +v: FCV) -> FCV:
  FCV{+k, +ch} = v
  +xa = ft_zseq(~FCSR, ~F64Buf, ~U32, ~F64Buf, ~fcv_mask_g_f, k, csr, ch, F64Buf.new(U32.mul(nn, U32.mul(k, 3)), 0.0f64))
  FCV{k, ft_map(~FCSR, ~FOpC, ~F64Buf, ~fop_ch_f, FOpC{xa, ks, ms, k}, csr)}

type FGrC is Data:
  FGrC{ ka: U32, kb: U32 }

def fgr_ch_f(c: FGrC, a: F64Buf, b: F64Buf) -> F64Buf:
  FGrC{+ka, +kb} = c
  F64Buf.gram_k(a, b, ka, kb)

def fb_mat_row(rem: Nat, +g: F64Buf, +sym: Bool, +i: U32, +j: U32, +kb: U32) -> List<&2, F64>:
  match rem:
    case 0n: []
    case 1n+r:
      +idx = Bool.pick(U32, Bool.and(sym, U32.is_lt(j, i)), U32.add(U32.mul(j, kb), i), U32.add(U32.mul(i, kb), j))
      F64Buf.get(g, idx) <> fb_mat_row(r, g, sym, i, U32.add(j, 1), kb)

def fb_mat_rows(rem: Nat, +g: F64Buf, +sym: Bool, +i: U32, +kb: U32) -> List<&2, List<&2, F64>>:
  match rem:
    case 0n: []
    case 1n+r: fb_mat_row(U32.to_nat(kb), g, sym, i, 0, kb) <> fb_mat_rows(r, g, sym, U32.add(i, 1), kb)

def fc_gram(+sym: Bool, +a: FCV, +b: FCV) -> List<&2, List<&2, F64>>:
  FCV{+ka, +ca} = a
  FCV{+kb, +cb} = b
  +g = ft_zred(~F64Buf, ~F64Buf, ~FGrC, ~F64Buf, ~fgr_ch_f, ~fb_add2, FGrC{ka, kb}, ca, cb)
  fb_mat_rows(U32.to_nat(ka), g, sym, 0, kb)

def pack_mat_go(rs: List<&2, List<&2, F64>>, acc: F64Buf) -> F64Buf:
  match rs:
    case []: acc
    case +r <> +t: pack_mat_go(t, f64s_to_fb_go(r, acc))

type FCmbC is Data:
  FCmbC{ cs: F64Buf, kx: U32, km: U32 }

def fcmb_ch_f(c: FCmbC, x: F64Buf) -> F64Buf:
  FCmbC{+cs, +kx, +km} = c
  F64Buf.comb_k(x, cs, kx, km)

def fc_comb(+x: FCV, +cs: List<&2, List<&2, F64>>) -> FCV:
  FCV{+kx, +ch} = x
  +km = U32.from_nat(List.length(&2, List<&2, F64>, cs))
  +cfb = pack_mat_go(cs, F64Buf.with_cap(U32.mul(km, kx)))
  FCV{km, ft_map(~F64Buf, ~FCmbC, ~F64Buf, ~fcmb_ch_f, FCmbC{cfb, kx, km}, ch)}

type FAxC is Data:
  FAxC{ al: F64Buf, k: U32 }

def fax_ch_f(c: FAxC, x: F64Buf, y: F64Buf) -> F64Buf:
  FAxC{+al, +k} = c
  F64Buf.axpy_k(F64Buf.clone(y), al, x, k)

def fc_axpy(+al: List<&2, F64>, +x: FCV, +y: FCV) -> FCV:
  FCV{+k, +cx} = x
  FCV{ky, +cy} = y
  FCV{k, ft_zmap(~F64Buf, ~F64Buf, ~FAxC, ~F64Buf, ~fax_ch_f, FAxC{f64s_to_fb(al), k}, cx, cy)}

def fdt_ch_f(k: U32, a: F64Buf, b: F64Buf) -> F64Buf:
  F64Buf.dots_k(a, b, k)

def fc_dots(+a: FCV, +b: FCV) -> List<&2, F64>:
  FCV{+k, +ca} = a
  FCV{kb, +cb} = b
  fb_to_f64s(ft_zred(~F64Buf, ~F64Buf, ~U32, ~F64Buf, ~fdt_ch_f, ~fb_add2, k, ca, cb), [])

def fcat_copy(rem: Nat, +src: F64Buf, +si: U32, dst: F64Buf) -> F64Buf:
  match rem:
    case 0n: dst
    case 1n+r: fcat_copy(r, src, U32.add(si, 1), F64Buf.push(dst, F64Buf.get(src, si)))

def fcat_rows(rem: Nat, +a: F64Buf, +b: F64Buf, +sa: U32, +sb: U32, +ri: U32, out: F64Buf) -> F64Buf:
  match rem:
    case 0n: out
    case 1n+r:
      +o1 = fcat_copy(U32.to_nat(sa), a, U32.mul(ri, sa), out)
      +o2 = fcat_copy(U32.to_nat(sb), b, U32.mul(ri, sb), o1)
      fcat_rows(r, a, b, sa, sb, U32.add(ri, 1), o2)

def fcat_ch_go(+ka: U32, +kb: U32, +a: F64Buf, +b: F64Buf) -> F64Buf:
  +sa = U32.mul(ka, 3)
  +sb = U32.mul(kb, 3)
  +nn = Bool.pick(U32, U32.is_zero(sa), 0, U32.div(F64Buf.len(a), sa))
  fcat_rows(U32.to_nat(nn), a, b, sa, sb, 0, F64Buf.with_cap(U32.mul(nn, U32.add(sa, sb))))

def fcat_ch_f(c: FGrC, a: F64Buf, b: F64Buf) -> F64Buf:
  FGrC{+ka, +kb} = c
  fcat_ch_go(ka, kb, a, b)

def fc_cat_go(empty: Bool, +a: FCV, +b: FCV) -> FCV:
  match empty:
    case True{}: a
    case False{}:
      FCV{+ka, +ca} = a
      FCV{+kb, +cb} = b
      FCV{U32.add(ka, kb), ft_zmap(~F64Buf, ~F64Buf, ~FGrC, ~F64Buf, ~fcat_ch_f, FGrC{ka, kb}, ca, cb)}

def fc_cat(+a: FCV, +b: FCV) -> FCV:
  fc_cat_go(U32.is_zero(fcv_k(b)), a, b)

def drop_mat_row(rem: Nat, +j: U32, +tgt: U32) -> List<&2, F64>:
  match rem:
    case 0n: []
    case 1n+r: Bool.pick(F64, U32.is_eq(j, tgt), 1.0f64, 0.0f64) <> drop_mat_row(r, U32.add(j, 1), tgt)

def drop_mat_rows(rem: Nat, +k: U32, +tgt: U32) -> List<&2, List<&2, F64>>:
  match rem:
    case 0n: []
    case 1n+r: drop_mat_row(U32.to_nat(k), 0, tgt) <> drop_mat_rows(r, k, U32.add(tgt, 1))

def fc_drop_go(empty: Bool, +nx: U32, +k: U32, +x: FCV) -> FCV:
  match empty:
    case True{}: FCV{0, fcv_ch(x)}
    case False{}: fc_comb(x, drop_mat_rows(U32.to_nat(U32.sub(k, nx)), k, nx))

def fc_drop(+nx: Nat, +x: FCV) -> FCV:
  +k = fcv_k(x)
  +nxu = U32.from_nat(nx)
  fc_drop_go(U32.is_le(k, nxu), nxu, k, x)


type FCK is Data:
  FCK{ csr: FCSR, x: F64Buf, r: F64Buf, p: F64Buf, q: F64Buf }

type QKF is Data:
  QKF{ pa: F64Buf, ks: F64, ms: F64, k: U32 }

type RKF is Data:
  RKF{ al: F64Buf, nal: F64Buf, k: U32 }

type PKF is Data:
  PKF{ be: F64Buf, k: U32 }

def fck_init_go(+k: U32, csr: FCSR, +rc: F64Buf) -> FCK:
  FCSR{+base, +nrow, +ptr, +col, +val, +m, +pc} = csr
  +len = U32.mul(nrow, U32.mul(k, 3))
  +p0 = F64Buf.mask_k(F64Buf.clone(rc), pc, k)
  FCK{FCSR{base, nrow, ptr, col, val, m, pc}, F64Buf.new(len, 0.0f64), rc, p0, F64Buf.new(len, 0.0f64)}

def fck_init_f(k: U32, csr: FCSR, rc: F64Buf) -> FCK:
  fck_init_go(k, csr, rc)

def fck_d0_f(k: U32, c: FCK) -> FCK & F64Buf:
  FCK{+csr, x, +r, +p, q} = c
  (FCK{csr, x, r, p, q}, F64Buf.dots_k(r, p, k))

def fck_q_f(qc: QKF, c: FCK) -> FCK & F64Buf:
  QKF{+pa, +ks, +ms, +k} = qc
  FCK{+csr, x, r, +p, q} = c
  FCSR{+base, +nrow, +ptr, +col, +val, +m, +pc} = csr
  +q2 = F64Buf.bsr3_spmv(q, ptr, col, val, pa, m, ks, ms, k)
  +pq = F64Buf.dots_k(p, q2, k)
  (FCK{csr, x, r, p, q2}, pq)

def fck_r_f(rc: RKF, c: FCK) -> FCK & F64Buf:
  RKF{+al, +nal, +k} = rc
  FCK{+csr, x, r, +p, +q} = c
  FCSR{base, nrow, ptr, col, val, m, +pc} = csr
  +x2 = F64Buf.axpy_k(x, al, p, k)
  +r2 = F64Buf.axpy_k(r, nal, q, k)
  +z2 = F64Buf.mask_k(F64Buf.copy_at(q, 0, r2), pc, k)
  +rz = F64Buf.dots_k(r2, z2, k)
  (FCK{csr, x2, r2, p, z2}, rz)

def fck_p_f(pc2: PKF, c: FCK) -> FCK:
  PKF{+be, +k} = pc2
  FCK{+csr, x, r, p, +q} = c
  FCK{csr, x, r, F64Buf.xpay_k(p, be, q, k), q}

def fck_g_f(k: U32, c: FCK, pa: F64Buf) -> FCK & F64Buf:
  FCK{+csr, x, r, +p, q} = c
  FCSR{+base, nrow, ptr, col, val, m, pc} = csr
  (FCK{csr, x, r, p, q}, F64Buf.copy_at(pa, U32.mul(base, U32.mul(k, 3)), p))

def fck_ext_f(u: U32, c: FCK) -> F64Buf:
  FCK{csr, +x, r, p, q} = c
  x

type FPKS is Data:
  FPKS{ done: Bool, t: FT<FCK>, pa: F64Buf, rz: List<&2, F64> }

def fpcgk_pack(g: FT<FCK> & F64Buf, +rz2: List<&2, F64>) -> FPKS:
  (t3, pa2) = g
  FPKS{False{}, t3, pa2, rz2}

def fpcgk_done(done2: Bool, t2: FT<FCK>, pa: F64Buf, +k: U32, +rz: List<&2, F64>, +rz2: List<&2, F64>) -> FPKS:
  match done2:
    case True{}: FPKS{True{}, t2, pa, rz2}
    case False{}: fpcgk_pack(ft_seq(~FCK, ~U32, ~FCK, ~F64Buf, ~fck_g_f, k, ft_map(~FCK, ~PKF, ~FCK, ~fck_p_f, PKF{f64s_to_fb(zdiv(rz2, rz)), k}, t2), pa), rz2)

def fpcgk_s2(r2: FT<FCK> & F64Buf, pa: F64Buf, +k: U32, +rz: List<&2, F64>, +tol: F64) -> FPKS:
  (t2, +rz2b) = r2
  +rz2 = fb_to_f64s(rz2b, [])
  fpcgk_done(F64.is_le(fmax(rz2, 0.0f64), tol), t2, pa, k, rz, rz2)

def fpcgk_s1(rq: FT<FCK> & F64Buf, pa: F64Buf, +k: U32, +rz: List<&2, F64>, +tol: F64) -> FPKS:
  (t1, +pqb) = rq
  +al = zdiv(rz, fb_to_f64s(pqb, []))
  fpcgk_s2(ft_red(~FCK, ~RKF, ~FCK, ~F64Buf, ~fck_r_f, ~fb_add2, RKF{f64s_to_fb(al), f64s_to_fb(negs(al)), k}, t1), pa, k, rz, tol)

def fpcgk_run(f: Nat, st: FPKS, +k: U32, +ks: F64, +ms: F64, +tol: F64) -> FPKS:
  match f:
    case 0n: st
    case 1n+g:
      FPKS{done, t, +pa, +rz} = st
      match done:
        case True{}: FPKS{True{}, t, pa, rz}
        case False{}: fpcgk_run(g, fpcgk_s1(ft_red(~FCK, ~QKF, ~FCK, ~F64Buf, ~fck_q_f, ~fb_add2, QKF{pa, ks, ms, k}, t), pa, k, rz, tol), k, ks, ms, tol)

type FXR is Data:
  FXR{ x: FCV, rz: F64 }

def fc_solve_fin(st: FPKS, +k: U32) -> FXR:
  FPKS{done, t, pa, +rz} = st
  FXR{FCV{k, ft_map(~FCK, ~U32, ~F64Buf, ~fck_ext_f, 0, t)}, fmax(rz, 0.0f64)}

def fc_solve_go(g: FT<FCK> & F64Buf, +n: Nat, +k: U32, +ks: F64, +ms: F64, +rz0: List<&2, F64>, +rtol: F64) -> FXR:
  (t, pa) = g
  fc_solve_fin(fpcgk_run(n, FPKS{False{}, t, pa, rz0}, k, ks, ms, F64.mul(F64.mul(rtol, rtol), fmax(rz0, 0.0f64))), k)

def fc_solve_s(s: FT<FCK> & F64Buf, +nn: U32, +n: Nat, +k: U32, +ks: F64, +ms: F64, +rtol: F64) -> FXR:
  (t0, +rz0b) = s
  fc_solve_go(ft_seq(~FCK, ~U32, ~FCK, ~F64Buf, ~fck_g_f, k, t0, F64Buf.new(U32.mul(nn, U32.mul(k, 3)), 0.0f64)), n, k, ks, ms, fb_to_f64s(rz0b, []), rtol)

def fc_solve(+csr: FT<FCSR>, +nn: U32, +ks: F64, +ms: F64, +rs: FCV, +n: Nat, +rtol: F64) -> FXR:
  FCV{+k, +rch} = rs
  +t0 = ft_zmap(~FCSR, ~F64Buf, ~U32, ~FCK, ~fck_init_f, k, csr, rch)
  fc_solve_s(ft_red(~FCK, ~U32, ~FCK, ~F64Buf, ~fck_d0_f, ~fb_add2, k, t0), nn, n, k, ks, ms, rtol)

def fsolvek_fin(r: FXR, +csr: FT<FCSR>, +nn: U32) -> SV:
  FXR{+x, +rz} = r
  SV{fcv_out(csr, nn, x), rz}

def asolvek(+fm: FM, +mask: List<&2, F64>, +pc: List<&2, F64>, +rs: List<&2, List<&2, F64>>, +n: Nat, +rtol: F64) -> SV:
  FM{+nn, +rows, +rho, +sg} = fm
  +csr = fcsr_tree_of(nn, rows, mask, pc)
  fsolvek_fin(fc_solve(csr, nn, 1.0f64, F64.mul(sg, rho), fcv_in(csr, nn, rs), n, rtol), csr, nn)

def nsolve_sel(one: Bool, +fm: FM, +mask: List<&2, F64>, +pc: List<&2, F64>, +rs: List<&2, List<&2, F64>>, +n: Nat, +rtol: F64) -> SV:
  match one:
    case True{}: asolve1(fm, mask, pc, hd_l(rs), n, rtol)
    case False{}: asolvek(fm, mask, pc, rs, n, rtol)

def nsolve(+fm: FM, +mask: List<&2, F64>, +pc: List<&2, F64>, +rs: List<&2, List<&2, F64>>, +n: Nat, +rtol: F64) -> SV:
  match rs:
    case []: SV{[], 0.0f64}
    case +r0 <> +rt: nsolve_sel(Nat.is_eq(List.length(&2, List<&2, F64>, rt), 0n), fm, mask, pc, r0 <> rt, n, rtol)

def bsolve_tol(+fm: FM, +mask: List<&2, F64>, +rs: List<&2, List<&2, F64>>, +n: Nat, +rtol: F64) -> SV:
  nsolve(fm, mask, precond(fm, mask), rs, n, rtol)


type FQB is Data:
  FQB{ q: FCV, mq: FCV }

def fqb_q(+q: FQB) -> FCV:
  FQB{+x, mq} = q
  x

def fnmon_ja4(+cs: List<&2, List<&2, F64>>, +qs: FCV, +mq: FCV) -> FQB:
  FQB{fc_comb(qs, cs), fc_comb(mq, cs)}

def fnmon_ja3(+js: List<&2, Nat>, +d: List<&2, F64>, +v: List<&2, List<&2, F64>>, +qs: FCV, +mq: FCV) -> FQB:
  fnmon_ja4(ccols(v, js, inv_sq(js, d)), qs, mq)

def fnmon_ja2(+d: List<&2, F64>, +v: List<&2, List<&2, F64>>, +qs: FCV, +mq: FCV) -> FQB:
  fnmon_ja3(keep_js(d, 0n, F64.mul(1.0e-13f64, fmax(d, 0.0f64))), d, v, qs, mq)

def fnmon_ja(j: JA, +qs: FCV, +mq: FCV, +m: Nat) -> FQB:
  JA{+a, +v} = j
  fnmon_ja2(diag_of(a, L.nat_range(m)), v, qs, mq)

def fnmon_go(+mq: FCV, +m: Nat, +qs: FCV) -> FQB:
  fnmon_ja(jacobi(fc_gram(True{}, qs, mq), m), qs, mq, m)

def fnmon(+csr: FT<FCSR>, +nn: U32, +rho: F64, +qs: FCV) -> FQB:
  fnmon_go(fc_op(csr, nn, 0.0f64, rho, qs), U32.to_nat(fcv_k(qs)), qs)

def fnmon2(+csr: FT<FCSR>, +nn: U32, +rho: F64, +qs: FCV) -> FQB:
  fnmon(csr, nn, rho, fqb_q(fnmon(csr, nn, rho, qs)))

def fnproj_go(+m: Nat, +xs: FCV, +mxs: FCV, +ys: FCV) -> FCV:
  fc_axpy(mones(m), fc_comb(xs, cols_of(fc_gram(False{}, mxs, ys), L.nat_range(m))), ys)

def fnproj(+xs: FCV, +mxs: FCV, +ys: FCV) -> FCV:
  fnproj_go(U32.to_nat(fcv_k(ys)), xs, mxs, ys)

def fnext_go(+mxs: FCV, +csr: FT<FCSR>, +nn: U32, +rho: F64, +xs: FCV, +ys: FCV) -> FCV:
  fc_cat(xs, fqb_q(fnmon2(csr, nn, rho, fnproj(xs, mxs, fnproj(xs, mxs, ys)))))

def fnext(+csr: FT<FCSR>, +nn: U32, +rho: F64, +xs: FCV, +ys: FCV) -> FCV:
  fnext_go(fc_op(csr, nn, 0.0f64, rho, xs), csr, nn, rho, xs, ys)

type FNB is Data:
  FNB{ x: FCV, kx: FCV, lam: List<&2, F64>, p: FCV }

def fnlob_ja3(+cs: List<&2, List<&2, F64>>, +sel: List<&2, IX>, +js: List<&2, Nat>, +one: List<&2, F64>, +v: List<&2, List<&2, F64>>, +qs: FCV, +kq: FCV, +nx: Nat) -> FNB:
  FNB{fc_comb(qs, cs), fc_comb(kq, cs), ix_v(sel), fc_comb(fc_drop(nx, qs), ccols(drop_l(nx, v), js, one))}

def fnlob_ja2b(+js: List<&2, Nat>, +sel: List<&2, IX>, +one: List<&2, F64>, +v: List<&2, List<&2, F64>>, +qs: FCV, +kq: FCV, +nx: Nat) -> FNB:
  fnlob_ja3(ccols(v, js, one), sel, js, one, v, qs, kq, nx)

def fnlob_ja2(+sel: List<&2, IX>, +one: List<&2, F64>, +v: List<&2, List<&2, F64>>, +qs: FCV, +kq: FCV, +nx: Nat) -> FNB:
  fnlob_ja2b(ix_i(sel), sel, one, v, qs, kq, nx)

def fnlob_ja(j: JA, +qs: FCV, +kq: FCV, +m: Nat, +k: Nat, +nx: Nat) -> FNB:
  JA{+a, +v} = j
  fnlob_ja2(ix_take(k, so_ix(B.msort(~IX, ~ix_cmp, ixs(diag_of(a, L.nat_range(m)), 0n)))), ones_l(k), v, qs, kq, nx)

def fnlob_rr_go(+kq: FCV, +m: Nat, +qs: FCV, +k: Nat, +nx: Nat) -> FNB:
  fnlob_ja(jacobi(fc_gram(True{}, qs, kq), m), qs, kq, m, k, nx)

def fnlob_rr(+csr: FT<FCSR>, +nn: U32, +km: F64, +qs: FCV, +k: Nat, +nx: Nat) -> FNB:
  fnlob_rr_go(fc_op(csr, nn, 1.0f64, km, qs), U32.to_nat(fcv_k(qs)), qs, k, nx)

def fnb_res_go2(+rs: FCV, +mxs: FCV, +lam: List<&2, F64>, +kw: Nat) -> F64:
  rel_res(take_l(kw, fc_dots(rs, rs)), take_l(kw, fc_dots(mxs, mxs)), fmax(take_l(kw, lam), 0.0f64), 0.0f64)

def fnb_res_go(+mxs: FCV, +kxs: FCV, +lam: List<&2, F64>, +kw: Nat) -> F64:
  fnb_res_go2(fc_axpy(negs(lam), mxs, kxs), mxs, lam, kw)

def fnb_res(+s: FNB, +csr: FT<FCSR>, +nn: U32, +rho: F64, +kw: Nat) -> F64:
  FNB{+xs, +kxs, +lam, ps} = s
  fnb_res_go(fc_op(csr, nn, 0.0f64, rho, xs), kxs, lam, kw)

type FDF is Data:
  FDF{ on: Bool, q: FQB }

def fdfl_go(on: Bool, +q: FQB, +y: FCV) -> FCV:
  match on:
    case True{}:
      FQB{+r, +mr} = q
      fnproj(r, mr, y)
    case False{}: y

def fdfl(+d: FDF, +y: FCV) -> FCV:
  FDF{+on, +q} = d
  fdfl_go(on, q, y)

def fdf_of(on: Bool, +csr: FT<FCSR>, +nn: U32, +rho: F64, +rb: List<&2, List<&2, F64>>, +emp: FCV) -> FDF:
  match on:
    case True{}: FDF{True{}, fnmon(csr, nn, rho, fcv_in(csr, nn, rb))}
    case False{}: FDF{False{}, FQB{emp, emp}}

def fnb_np(+s: FNB, +emp: FCV) -> FNB:
  FNB{+xs, +kxs, +lam, ps} = s
  FNB{xs, kxs, lam, emp}

def fxr_x(+r: FXR) -> FCV:
  FXR{+x, rz} = r
  x

type FNL is Data:
  FNL{ s: FNB, it: Nat, res: F64 }

type FLS is Data:
  FLS{ done: Bool, it: Nat, s: FNB, res: F64 }

def flob_s3(+r2: F64, +s2: FNB, +tol: F64, +it: Nat) -> FLS:
  FLS{F64.is_lt(r2, tol), Nat.add(it, 1n), s2, r2}

def flob_s2(+s2: FNB, +csr: FT<FCSR>, +nn: U32, +rho: F64, +kw: Nat, +tol: F64, +it: Nat) -> FLS:
  flob_s3(fnb_res(s2, csr, nn, rho, kw), s2, tol, it)

def flob_s1(+ws: FCV, +csr: FT<FCSR>, +nn: U32, +rho: F64, +km: F64, +k: Nat, +kw: Nat, +tol: F64, +it: Nat, +xs: FCV, +ps: FCV) -> FLS:
  flob_s2(fnlob_rr(csr, nn, km, fnext(csr, nn, rho, xs, fc_cat(ws, ps)), k, k), csr, nn, rho, kw, tol, it)

def flob_s0(+mxs: FCV, +csr: FT<FCSR>, +nn: U32, +rho: F64, +km: F64, +d: FDF, +k: Nat, +kw: Nat, +tol: F64, +it: Nat, +xs: FCV, +kxs: FCV, +lam: List<&2, F64>, +ps: FCV) -> FLS:
  flob_s1(fdfl(d, fxr_x(fc_solve(csr, nn, 1.0f64, km, fc_axpy(negs(lam), mxs, kxs), 30n, 0.0f64))), csr, nn, rho, km, k, kw, tol, it, xs, ps)

def flob_step(+csr: FT<FCSR>, +nn: U32, +rho: F64, +km: F64, +d: FDF, +k: Nat, +kw: Nat, +tol: F64, +it: Nat, +s: FNB) -> FLS:
  FNB{+xs, +kxs, +lam, +ps} = s
  flob_s0(fc_op(csr, nn, 0.0f64, rho, xs), csr, nn, rho, km, d, k, kw, tol, it, xs, kxs, lam, ps)

def flob_it(n: Nat, st: FLS, +csr: FT<FCSR>, +nn: U32, +rho: F64, +km: F64, +d: FDF, +k: Nat, +kw: Nat, +tol: F64) -> FNL:
  match n:
    case 0n:
      FLS{done, +it, +s, +rr} = st
      FNL{s, it, rr}
    case 1n+j:
      FLS{done, +it, +s, +rr} = st
      match done:
        case True{}: FNL{s, it, rr}
        case False{}: flob_it(j, flob_step(csr, nn, rho, km, d, k, kw, tol, it, s), csr, nn, rho, km, d, k, kw, tol)

def fnl_si(+t: FNL, +csr: FT<FCSR>, +nn: U32) -> SI:
  FNL{+s, +it, +rr} = t
  FNB{+xs, kxs, +lam, ps} = s
  SI{fcv_out(csr, nn, xs), lam, it, rr}

def flob_st4(+r0: F64, +s0: FNB, +emp: FCV, +d: FDF, +csr: FT<FCSR>, n: Nat, +nn: U32, +rho: F64, +km: F64, +k: Nat, +kw: Nat, +tol: F64) -> SI:
  fnl_si(flob_it(n, FLS{F64.is_lt(r0, tol), 0n, fnb_np(s0, emp), r0}, csr, nn, rho, km, d, k, kw, tol), csr, nn)

def flob_st3(+s0: FNB, +emp: FCV, +d: FDF, +csr: FT<FCSR>, n: Nat, +nn: U32, +rho: F64, +km: F64, +k: Nat, +kw: Nat, +tol: F64) -> SI:
  flob_st4(fnb_res(s0, csr, nn, rho, kw), s0, emp, d, csr, n, nn, rho, km, k, kw, tol)

def flob_st2(+d: FDF, +x0v: FCV, +emp: FCV, +csr: FT<FCSR>, n: Nat, +nn: U32, +rho: F64, +km: F64, +k: Nat, +kw: Nat, +tol: F64) -> SI:
  flob_st3(fnlob_rr(csr, nn, km, fqb_q(fnmon2(csr, nn, rho, fdfl(d, x0v))), k, k), emp, d, csr, n, nn, rho, km, k, kw, tol)

def flob_st1(+x0v: FCV, +emp: FCV, +csr: FT<FCSR>, n: Nat, +nn: U32, +rho: F64, +km: F64, +k: Nat, +kw: Nat, +tol: F64, +rb: List<&2, List<&2, F64>>) -> SI:
  flob_st2(fdf_of(Bool.not(Nat.is_eq(List.length(&2, List<&2, F64>, rb), 0n)), csr, nn, rho, rb, emp), x0v, emp, csr, n, nn, rho, km, k, kw, tol)

def flob_st0b(+x0v: FCV, +csr: FT<FCSR>, n: Nat, +nn: U32, +rho: F64, +km: F64, +k: Nat, +kw: Nat, +tol: F64, +rb: List<&2, List<&2, F64>>) -> SI:
  flob_st1(x0v, FCV{0, fcv_ch(x0v)}, csr, n, nn, rho, km, k, kw, tol, rb)

def flob_st0(+csr: FT<FCSR>, n: Nat, +nn: U32, +rho: F64, +km: F64, +k: Nat, +kw: Nat, +tol: F64, +x0: List<&2, List<&2, F64>>, +rb: List<&2, List<&2, F64>>) -> SI:
  flob_st0b(fcv_in(csr, nn, x0), csr, n, nn, rho, km, k, kw, tol, rb)

def lobpcg(n: Nat, +fm: FM, +mask: List<&2, F64>, +k: Nat, +kw: Nat, +tol: F64, +x0: List<&2, List<&2, F64>>, +rb: List<&2, List<&2, F64>>) -> SI:
  FM{+nn, +rows, +rho, +sg} = fm
  flob_st0(fcsr_tree_of(nn, rows, mask, precond(fm, mask)), n, nn, rho, F64.mul(sg, rho), k, kw, tol, x0, rb)
