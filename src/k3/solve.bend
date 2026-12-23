import Base
import ../c01/types.bend as V
import ../base/par.bend as B
import ../c07/sol.bend as SO
import ../k1/sf.bend as S
import ../k1/ls.bend as L
import mesh.bend as K
import fem.bend as F
import warm.bend as W

type CL is Data:
  CL{ on: Bool, p: V.Point, d: V.Dir, r: F64, pl: Bool, rg: List<&2, V.Point> }

def org() -> V.Point:
  V.Pt{0.0f64, 0.0f64, 0.0f64}

def perp(+c: CL, +x: V.Point) -> V.Dir:
  CL{on, +p, +d, r, pl, rg} = c
  +v = S.psub(x, p)
  S.dadd(v, F64.neg(S.dot(v, d)), d)

def e_cross(+p: V.Point, +q: V.Point, +r: F64, +a: F64) -> Bool:
  V.Pt{+r0, +a0, z0} = p
  V.Pt{+r1, +a1, z1} = q
  +lo = F64.is_lt(a, a0)
  +st = Bool.pick(Bool, lo, Bool.not(F64.is_lt(a, a1)), F64.is_lt(a, a1))
  Bool.and(st, F64.is_lt(r, F64.add(r0, F64.div(F64.mul(F64.sub(a, a0), F64.sub(r1, r0)), F64.sub(a1, a0)))))

def pin_go(ps: List<&2, V.Point>, +r: F64, +a: F64, +p0: V.Point, +pv: V.Point, +acc: Bool) -> Bool:
  match ps:
    case []: Bool.pick(Bool, e_cross(pv, p0, r, a), Bool.not(acc), acc)
    case +q <> t: pin_go(t, r, a, p0, q, Bool.pick(Bool, e_cross(pv, q, r, a), Bool.not(acc), acc))

def pin(ps: List<&2, V.Point>, +r: F64, +a: F64) -> Bool:
  match ps:
    case []: False{}
    case +p0 <> t: pin_go(t, r, a, p0, p0, False{})

def rg_on(rg: List<&2, V.Point>) -> Bool:
  match rg:
    case []: False{}
    case h <> t: True{}

def held(+c: CL, +x: V.Point) -> Bool:
  CL{+on, +p, +d, +r, +pl, +rg} = c
  +w = perp(c, x)
  +a = S.dot(S.psub(x, p), d)
  +ro = F64.sqrt(S.dot(w, w))
  Bool.and(on, Bool.pick(Bool, pl, F64.is_le(F64.abs(a), r), Bool.pick(Bool, rg_on(rg), pin(rg, ro, a), F64.is_le(ro, r))))

def cl_mask(ps: List<&2, V.Point>, +c: CL) -> List<&2, F64>:
  match ps:
    case []: []
    case +x <> +t:
      +m = Bool.pick(F64, held(c, x), 0.0f64, 1.0f64)
      m <> m <> m <> cl_mask(t, c)

def n_held(ps: List<&2, V.Point>, +c: CL, +n: Nat) -> Nat:
  match ps:
    case []: n
    case +x <> +t: n_held(t, c, Bool.pick(Nat, held(c, x), Nat.add(n, 1n), n))

def cl_on(+c: CL) -> Bool:
  CL{+on, p, d, r, pl, rg} = c
  on

def xperp(ps: List<&2, V.Point>, +c: CL) -> List<&2, F64>:
  match ps:
    case []: []
    case +x <> +t:
      +w = perp(c, x)
      S.dx(w) <> S.dy(w) <> S.dz(w) <> xperp(t, c)

def rvec(n: Nat, +i: F64, +j: F64) -> List<&2, F64>:
  match n:
    case 0n: []
    case 1n+(+m): S.fsin(F64.add(F64.mul(0.7f64, F64.mul(j, i)), F64.mul(0.3f64, i))) <> rvec(m, i, F64.add(j, 1.0f64))

def starts(k: Nat, +n: Nat, +i: F64, +mask: List<&2, F64>) -> List<&2, List<&2, F64>>:
  match k:
    case 0n: []
    case 1n+(+m): F.hadam(mask, rvec(n, i, 1.0f64)) <> starts(m, n, F64.add(i, 1.0f64), mask)

def ext2(ps: List<&2, V.Point>, +p0: V.Point, +acc: F64) -> F64:
  match ps:
    case []: acc
    case +x <> +t:
      +v = S.psub(x, p0)
      ext2(t, p0, F64.max(acc, S.dot(v, v)))

def hd_p(ps: List<&2, V.Point>) -> V.Point:
  match ps:
    case []: org()
    case +x <> +t: x

def hzs(xs: List<&2, F64>, +sg: F64) -> List<&2, F64>:
  match xs:
    case []: []
    case +x <> +t: F64.div(F64.sqrt(F64.max(0.0f64, F64.sub(x, sg))), S.two_pi()) <> hzs(t, sg)

def last_f(xs: List<&2, F64>, +d: F64) -> F64:
  match xs:
    case []: d
    case +x <> +t: last_f(t, x)

def n_below(xs: List<&2, F64>, +t: F64, +n: Nat) -> Nat:
  match xs:
    case []: n
    case +x <> +r: n_below(r, t, Bool.pick(Nat, F64.is_le(x, t), Nat.add(n, 1n), n))

def drop_f(n: Nat, xs: List<&2, F64>) -> List<&2, F64>:
  match n:
    case 0n: xs
    case 1n+(+m):
      match xs:
        case []: []
        case +x <> +t: drop_f(m, t)

def take_f(n: Nat, xs: List<&2, F64>) -> List<&2, F64>:
  match n:
    case 0n: []
    case 1n+(+m):
      match xs:
        case []: []
        case +x <> +t: x <> take_f(m, t)

type WS is Data:
  WS{ on: Bool, ps: List<&2, V.Point>, x: List<&2, List<&2, F64>>, h: F64 }

type LV is Data:
  LV{ ok: Bool, nn: Nat, ne: Nat, nc: Nat, held: Nat, rig: Nat, it: Nat, hz: List<&2, F64>, w: WS, res: F64, orph: Nat }

def ws_none() -> WS:
  WS{False{}, [], [], 1.0f64}

def lv_w(+l: LV) -> WS:
  LV{ok, nn, ne, nc, nh, rig, it, hz, +w, res, orph} = l
  w

def x0_of(on: Bool, +ws: WS, +ps: List<&2, V.Point>, +kk: Nat, +n3: Nat, +mask: List<&2, F64>) -> List<&2, List<&2, F64>>:
  match on:
    case True{}:
      WS{o, +pc, +xc, +hc} = ws
      F.cmask(mask, W.prolong(pc, xc, ps, hc))
    case False{}: starts(kk, n3, 1.0f64, mask)

def ws_on(+ws: WS) -> Bool:
  WS{+on, ps, x, h} = ws
  on

def lv_si(+si: F.SI, +sg: F64, +k: Nat, +free: Bool, +ok: Bool, +nn: Nat, +ne: Nat, +nc: Nat, +nh: Nat, +ps: List<&2, V.Point>, +hl: F64, +orph: Nat) -> LV:
  F.SI{+x, +lam, +it, +res} = si
  +h = hzs(lam, sg)
  +nb = Bool.pick(Nat, free, n_below(h, F64.mul(1.0e-4f64, last_f(h, 0.0f64)), 0n), 0n)
  LV{Bool.and(ok, Nat.is_eq(orph, 0n)), nn, ne, nc, nh, Bool.pick(Nat, free, Nat.add(6n, nb), 0n), it, take_f(k, drop_f(nb, h)), WS{True{}, ps, x, hl}, res, orph}

def guard(+k: Nat) -> Nat:
  Nat.add(k, Nat.max(3n, Nat.div(k, 4n)))

def cl_d(+c: CL) -> V.Dir:
  CL{on, p, +d, r, pl, rg} = c
  d

def sv_u(+sv: F.SV) -> List<&2, F64>:
  F.SV{+x, rz} = sv
  F.hd_l(x)

def pre_if(on: Bool, +fm: F.FM, +es: List<&2, F.EL>, +ps: List<&2, V.Point>, +mask: List<&2, F64>, +e: F64, +nu: F64, +c: CL, +w: F64) -> F.FM:
  match on:
    case True{}:
      +f = F.hadam(mask, F.scale(F64.mul(w, w), F.apply_op(fm, True{}, xperp(ps, c))))
      F.prestress(fm, es, sv_u(F.bsolve_tol(fm, mask, [f], 40000n, 1.0e-10f64)), e, nu, w, cl_d(c))
    case False{}: fm

def rb_node(+j: Nat, +d: V.Dir) -> List<&2, F64>:
  +x = S.dx(d)
  +y = S.dy(d)
  +z = S.dz(d)
  Bool.pick(List<&2, F64>, Nat.is_eq(j, 0n), [1.0f64, 0.0f64, 0.0f64], Bool.pick(List<&2, F64>, Nat.is_eq(j, 1n), [0.0f64, 1.0f64, 0.0f64],
    Bool.pick(List<&2, F64>, Nat.is_eq(j, 2n), [0.0f64, 0.0f64, 1.0f64], Bool.pick(List<&2, F64>, Nat.is_eq(j, 3n), [0.0f64, F64.neg(z), y],
      Bool.pick(List<&2, F64>, Nat.is_eq(j, 4n), [z, 0.0f64, F64.neg(x)], [F64.neg(y), x, 0.0f64])))))

def rb_col(ps: List<&2, V.Point>, +c0: V.Point, +j: Nat) -> List<&2, F64>:
  match ps:
    case []: []
    case +p <> +t: List.append(&2, F64, rb_node(j, S.psub(p, c0)), rb_col(t, c0, j))

def rigid(+ps: List<&2, V.Point>, +c0: V.Point) -> List<&2, List<&2, F64>>:
  [rb_col(ps, c0, 0n), rb_col(ps, c0, 1n), rb_col(ps, c0, 2n), rb_col(ps, c0, 3n), rb_col(ps, c0, 4n), rb_col(ps, c0, 5n)]

type UF is Data:
  UF{ p: B.Tb<&2, Nat>, r: Nat }

def uf_get(+p: B.Tb<&2, Nat>, +x: Nat) -> Nat:
  B.tb_get(Nat, p, U32.from_nat(x))

def uf_h(fuel: Nat, stop: Bool, +p: B.Tb<&2, Nat>, +x: Nat) -> UF:
  match fuel stop:
    case 0n _: UF{p, x}
    case 1n++j True{}: UF{p, x}
    case 1n++j False{}:
      +g = uf_get(p, uf_get(p, x))
      uf_h(j, Nat.is_eq(uf_get(p, g), g), B.tb_set(Nat, p, U32.from_nat(x), g), g)

def uf_find(+p: B.Tb<&2, Nat>, +n: Nat, +x: Nat) -> UF:
  uf_h(n, Nat.is_eq(uf_get(p, x), x), p, x)

def uf_link(+u: UF, +rb: Nat) -> B.Tb<&2, Nat>:
  UF{+p, +ra} = u
  Bool.pick(B.Tb<&2, Nat>, Nat.is_eq(ra, rb), p, B.tb_set(Nat, p, U32.from_nat(Nat.max(ra, rb)), Nat.min(ra, rb)))

def uf_u2(+u: UF, +a: Nat, +n: Nat) -> B.Tb<&2, Nat>:
  UF{+p, +rb} = u
  uf_link(uf_find(p, n, a), rb)

def uf_u(+p: B.Tb<&2, Nat>, +a: Nat, +b: Nat, +n: Nat) -> B.Tb<&2, Nat>:
  uf_u2(uf_find(p, n, b), a, n)

def uf_r(+u: UF) -> Nat:
  UF{p, +r} = u
  r

type TF is Data:
  TF{ a: Nat, b: Nat, c: Nat, t: Nat }

def tf_of(+x: Nat, +y: Nat, +z: Nat, +t: Nat) -> TF:
  +lo = Nat.min(Nat.min(x, y), z)
  +hi = Nat.max(Nat.max(x, y), z)
  TF{lo, Nat.sub(Nat.sub(Nat.add(Nat.add(x, y), z), lo), hi), hi, t}

def tf_cmp2(+x: TF, +y: TF) -> B.Sgn:
  TF{+a, +b, +c, t} = x
  TF{+d, +e, +f, u} = y
  K.lex(K.ncmp2(a, d), K.lex(K.ncmp2(b, e), K.ncmp2(c, f)))

def tf_cmp(x: TF, y: TF) -> B.Sgn:
  tf_cmp2(x, y)

def tf_t(+x: TF) -> Nat:
  TF{a, b, c, +t} = x
  t

def tf_eq(+x: TF, +y: TF) -> Bool:
  B.sgn_is(tf_cmp2(x, y), B.Sz{})

def tet_fs(+t: K.T10, +i: Nat, +acc: List<&2, TF>) -> List<&2, TF>:
  K.T10{+a, +b, +c, +d, e0, e1, e2, e3, e4, e5} = t
  tf_of(a, b, c, i) <> tf_of(a, b, d, i) <> tf_of(a, c, d, i) <> tf_of(b, c, d, i) <> acc

def tfs_go(ts: List<&2, K.T10>, +i: Nat, +acc: List<&2, TF>) -> List<&2, TF>:
  match ts:
    case []: acc
    case +t <> +r: tfs_go(r, Nat.add(i, 1n), tet_fs(t, i, acc))

def so_tf(s: B.So<&2, TF>) -> List<&2, TF>:
  B.So{ok, xs} = s
  xs

def adj_go(xs: List<&2, TF>, +pv: TF, +p: B.Tb<&2, Nat>, +n: Nat) -> B.Tb<&2, Nat>:
  match xs:
    case []: p
    case +x <> +r: adj_go(r, x, Bool.pick(B.Tb<&2, Nat>, tf_eq(x, pv), uf_u(p, tf_t(x), tf_t(pv), n), p), n)

def adj_uf(+xs: List<&2, TF>, +p: B.Tb<&2, Nat>, +n: Nat) -> B.Tb<&2, Nat>:
  match xs:
    case []: p
    case +x <> +r: adj_go(r, x, p, n)

def hb(+h: B.Tb<&2, Bool>, +i: Nat) -> Nat:
  Bool.pick(Nat, B.tb_get(Bool, h, U32.from_nat(i)), 1n, 0n)

def tet_hc(+t: K.T10, +h: B.Tb<&2, Bool>) -> Nat:
  K.T10{+a, +b, +c, +d, e0, e1, e2, e3, e4, e5} = t
  Nat.add(Nat.add(hb(h, a), hb(h, b)), Nat.add(hb(h, c), hb(h, d)))

def hn_go(ps: List<&2, V.Point>, +c: CL) -> List<&2, Bool>:
  match ps:
    case []: []
    case +x <> +t: held(c, x) <> hn_go(t, c)

def an_go(ts: List<&2, K.T10>, +i: Nat, +p: B.Tb<&2, Nat>, +ne: Nat, +h: B.Tb<&2, Bool>, +an: B.Tb<&2, Bool>) -> B.Tb<&2, Bool>:
  match ts:
    case []: an
    case +t <> +r:
      an_go(r, Nat.add(i, 1n), p, ne, h, Bool.pick(B.Tb<&2, Bool>, Nat.is_le(3n, tet_hc(t, h)), B.tb_set(Bool, an, U32.from_nat(uf_r(uf_find(p, ne, i))), True{}), an))

def nrange(n: Nat, +acc: List<&2, Nat>) -> List<&2, Nat>:
  match n:
    case 0n: acc
    case 1n++j: nrange(j, j <> acc)

type LQ is Data:
  LQ{ r: Nat, cs: List<&2, Nat> }

def lt_cmp2(+x: LQ, +y: LQ) -> B.Sgn:
  LQ{+a, cs} = x
  LQ{+b, ds} = y
  K.ncmp2(a, b)

def lt_cmp(x: LQ, y: LQ) -> B.Sgn:
  lt_cmp2(x, y)

def so_lt(s: B.So<&2, LQ>) -> List<&2, LQ>:
  B.So{ok, xs} = s
  xs

def tet_cs(+t: K.T10) -> List<&2, Nat>:
  K.T10{+a, +b, +c, +d, e0, e1, e2, e3, e4, e5} = t
  [a, b, c, d]

def loose_go(ts: List<&2, K.T10>, +i: Nat, +p: B.Tb<&2, Nat>, +ne: Nat, +an: B.Tb<&2, Bool>, +acc: List<&2, LQ>) -> List<&2, LQ>:
  match ts:
    case []: acc
    case +t <> +r:
      +rt = uf_r(uf_find(p, ne, i))
      loose_go(r, Nat.add(i, 1n), p, ne, an, Bool.pick(List<&2, LQ>, B.tb_get(Bool, an, U32.from_nat(rt)), acc, LQ{rt, tet_cs(t)} <> acc))

type GP is Data:
  GP{ cs: List<&2, Nat>, n: Nat }

def gp_go(xs: List<&2, LQ>, +r: Nat, +cs: List<&2, Nat>, +n: Nat, +acc: List<&2, GP>) -> List<&2, GP>:
  match xs:
    case []: GP{cs, n} <> acc
    case +x <> +t:
      LQ{+r2, +c2} = x
      +same = Nat.is_eq(r2, r)
      gp_go(t, Bool.pick(Nat, same, r, r2), Bool.pick(List<&2, Nat>, same, List.append(&2, Nat, c2, cs), c2), Bool.pick(Nat, same, Nat.add(n, 1n), 1n),
        Bool.pick(List<&2, GP>, same, acc, GP{cs, n} <> acc))

def groups(+xs: List<&2, LQ>) -> List<&2, GP>:
  match xs:
    case []: []
    case +x <> +t:
      LQ{+r, +cs} = x
      gp_go(t, r, cs, 1n, [])

def set_all(cs: List<&2, Nat>, +a: B.Tb<&2, Bool>) -> B.Tb<&2, Bool>:
  match cs:
    case []: a
    case +c <> +t: set_all(t, B.tb_set(Bool, a, U32.from_nat(c), True{}))

def na_go(ts: List<&2, K.T10>, +i: Nat, +p: B.Tb<&2, Nat>, +ne: Nat, +an: B.Tb<&2, Bool>, +a: B.Tb<&2, Bool>) -> B.Tb<&2, Bool>:
  match ts:
    case []: a
    case +t <> +r:
      na_go(r, Nat.add(i, 1n), p, ne, an, Bool.pick(B.Tb<&2, Bool>, B.tb_get(Bool, an, U32.from_nat(uf_r(uf_find(p, ne, i)))), set_all(tet_cs(t), a), a))

def a_pts(cs: List<&2, Nat>, +a: B.Tb<&2, Bool>, +pt: B.Tb<&2, V.Point>) -> List<&2, V.Point>:
  match cs:
    case []: []
    case +c <> +t:
      +rest = a_pts(t, a, pt)
      Bool.pick(List<&2, V.Point>, B.tb_get(Bool, a, U32.from_nat(c)), B.tb_get(V.Point, pt, U32.from_nat(c)) <> rest, rest)

def far_go(ps: List<&2, V.Point>, +p0: V.Point, +best: V.Point, +bd: F64) -> V.Point:
  match ps:
    case []: best
    case +q <> +t:
      +d = K.dlen(S.psub(q, p0))
      +gt = F64.is_lt(bd, d)
      far_go(t, p0, Bool.pick(V.Point, gt, q, best), Bool.pick(F64, gt, d, bd))

def off_go_zz(ps: List<&2, V.Point>, zz: Bool, +p0: V.Point, +u: V.Dir, +tol: F64) -> Bool:
  match ps:
    case []: zz
    case +q <> +t:
      match zz:
        case True{}: True{}
        case False{}: off_go_zz(t, F64.is_lt(tol, K.dlen(K.cross(u, S.psub(q, p0)))), p0, u, tol)

def off_go(ps: List<&2, V.Point>, +p0: V.Point, +u: V.Dir, +tol: F64) -> Bool:
  off_go_zz(ps, False{}, p0, u, tol)

def ncol(+ps: List<&2, V.Point>) -> Bool:
  match ps:
    case []: False{}
    case +p0 <> +t:
      +p1 = far_go(t, p0, p0, 0.0f64)
      +u = S.psub(p1, p0)
      +l = K.dlen(u)
      Bool.and(F64.is_lt(0.0f64, l), off_go(t, p0, u, F64.mul(1.0e-6f64, F64.mul(l, l))))

type RD is Data:
  RD{ gs: List<&2, GP>, a: B.Tb<&2, Bool> }

def rd_go(gs: List<&2, GP>, +pt: B.Tb<&2, V.Point>, +acc: RD) -> RD:
  match gs:
    case []: acc
    case +g <> +t:
      GP{+cs, +n} = g
      RD{+left, +a} = acc
      rd_go(t, pt, Bool.pick(RD, ncol(a_pts(cs, a, pt)), RD{left, set_all(cs, a)}, RD{GP{cs, n} <> left, a}))

def rd_n(k: Nat, +r: RD, +pt: B.Tb<&2, V.Point>) -> RD:
  match k:
    case 0n: r
    case 1n+m:
      RD{+gs, +a} = r
      rd_n(m, rd_go(gs, pt, RD{[], a}), pt)

def gp_sum(gs: List<&2, GP>, +acc: Nat) -> Nat:
  match gs:
    case []: acc
    case +g <> +t:
      GP{cs, +n} = g
      gp_sum(t, Nat.add(acc, n))

def rd_left(+r: RD) -> Nat:
  RD{+gs, a} = r
  gp_sum(gs, 0n)

def n_orph(+ts: List<&2, K.T10>, +ps: List<&2, V.Point>, +n: Nat, +c: CL) -> Nat:
  +ne = List.length(&2, K.T10, ts)
  +p = adj_uf(so_tf(B.msort(~TF, ~tf_cmp, tfs_go(ts, 0n, []))), B.tb_of(Nat, nrange(ne, []), 0n), ne)
  +h = B.tb_of(Bool, hn_go(ps, c), False{})
  +an = an_go(ts, 0n, p, ne, h, B.tb_of(Bool, B.rep_n(Bool, ne, False{}), False{}))
  +gs = groups(so_lt(B.msort(~LQ, ~lt_cmp, loose_go(ts, 0n, p, ne, an, []))))
  rd_left(rd_n(8n, RD{gs, na_go(ts, 0n, p, ne, an, h)}, B.tb_of(V.Point, ps, org())))

def orph_of(free: Bool, +ts: List<&2, K.T10>, +ps: List<&2, V.Point>, +n: Nat, +c: CL) -> Nat:
  match free:
    case True{}: 0n
    case False{}: n_orph(ts, ps, n, c)

def lv_go(+tm: K.TM, +ok: Bool, +e: F64, +nu: F64, +rho: F64, +c: CL, +k: Nat, +w: F64, +ws: WS, +hl: F64) -> LV:
  K.TM{+ts, +ps, +nn, +nb, +nf, +dv, nl} = tm
  +es = K.fe_els(ts, B.tb_of(V.Point, ps, org()), 1.0e-12f64)
  +free = Bool.not(cl_on(c))
  +sg = Bool.pick(F64, free, F64.div(F64.mul(0.1f64, F64.div(e, rho)), F64.max(ext2(ps, hd_p(ps), 0.0f64), 1.0e-300f64)), 0.0f64)
  +kw = k
  +kk = guard(kw)
  +mask = cl_mask(ps, c)
  +n3 = Nat.mul(nn, 3n)
  +fm = F.fm_sig(pre_if(F64.is_lt(0.0f64, w), F.fm_of(U32.from_nat(nn), es, e, nu, rho), es, ps, mask, e, nu, c, w), sg)
  +orph = orph_of(free, ts, ps, nn, c)
  lv_si(F.lobpcg(100n, fm, mask, kk, kw, 1.0e-6f64, x0_of(ws_on(ws), ws, ps, kk, n3, mask), Bool.pick(List<&2, List<&2, F64>>, free, rigid(ps, hd_p(ps)), [])), sg, k, free, ok, nn, List.length(&2, K.T10, ts), K.n_ec(es, 0n),
    n_held(ps, c, 0n), ps, hl, orph)

def lv_ok_go(+tm: K.TM, ok: Bool, +e: F64, +nu: F64, +rho: F64, +c: CL, +k: Nat, +w: F64, +ws: WS, +hl: F64) -> LV:
  match ok:
    case True{}: lv_go(tm, True{}, e, nu, rho, c, k, w, ws, hl)
    case False{}: LV{False{}, 0n, 0n, 0n, 0n, 0n, 0n, [], ws_none(), F64.nan(), 0n}

def lv_tr(+t: K.TR, +e: F64, +nu: F64, +rho: F64, +c: CL, +k: Nat, +w: F64, +ws: WS, +hl: F64) -> LV:
  K.TR{+ok, +tm, tw} = t
  lv_ok_go(tm, ok, e, nu, rho, c, k, w, ws, hl)

def lv_modes(+fs: List<&2, SO.Fd>, +h: F64, +e: F64, +nu: F64, +rho: F64, +c: CL, +k: Nat, +w: F64, +ws: WS) -> LV:
  lv_tr(K.tm_of(fs, h), e, nu, rho, c, k, w, ws, h)

type EB is Data:
  EB{ v: F64, est: F64, bd: F64, mono: Bool }

def est3(+a: F64, +b: F64, +c: F64) -> EB:
  +q = F64.div(F64.sub(a, b), F64.sub(b, c))
  +mono = Bool.and(F64.is_lt(1.05f64, q), F64.is_eq(q, q))
  +est = Bool.pick(F64, mono, F64.add(c, F64.div(F64.sub(c, b), F64.sub(q, 1.0f64))), c)
  +bd = Bool.pick(F64, mono, F64.max(F64.abs(F64.sub(c, b)), F64.abs(F64.sub(est, c))),
    F64.mul(2.0f64, F64.max(F64.abs(F64.sub(a, b)), F64.abs(F64.sub(b, c)))))
  EB{c, est, bd, mono}

def eb_s(+x: EB) -> String:
  EB{+v, +est, +bd, +mono} = x
  " est=" ++ F64.show(est) ++ " bound=" ++ F64.show(bd) ++ " status=" ++ Bool.pick(String, mono, "estimated", "estimated-nonmonotone")

def mode_lines(as: List<&2, F64>, bs: List<&2, F64>, cs: List<&2, F64>, +i: Nat) -> String:
  match as:
    case []: ""
    case +a <> +at:
      match bs:
        case []: ""
        case +b <> +bt:
          match cs:
            case []: ""
            case +c <> +ct:
              "mode " ++ Nat.show(i) ++ " hz=[" ++ F64.show(a) ++ ", " ++ F64.show(b) ++ ", " ++ F64.show(c) ++ "]" ++ eb_s(est3(a, b, c)) ++ "\n" ++
                mode_lines(at, bt, ct, Nat.add(i, 1n))

def lv_hz(+l: LV) -> List<&2, F64>:
  LV{ok, nn, ne, nc, nh, rig, it, +hz, w, res, orph} = l
  hz

def lv_ok(+l: LV) -> Bool:
  LV{+ok, nn, ne, nc, nh, rig, it, hz, w, res, orph} = l
  ok

def lv_orph(+l: LV) -> Nat:
  LV{ok, nn, ne, nc, nh, rig, it, hz, w, res, +orph} = l
  orph

def lv_s(+l: LV, +h: F64) -> String:
  LV{ok, +nn, +ne, +nc, +nh, +rig, +it, hz, w, +res, orph} = l
  "level h=" ++ F64.show(h) ++ " nodes=" ++ Nat.show(nn) ++ " tets=" ++ Nat.show(ne) ++ " curved=" ++ Nat.show(nc) ++ " held=" ++ Nat.show(nh) ++
    " rigid=" ++ Nat.show(rig) ++ " iters=" ++ Nat.show(it) ++ " residual=" ++ F64.show(res) ++ "\n"

def cbrt2() -> F64:
  1.2599210498948732f64

def tr_w(+t: K.TR) -> U64:
  K.TR{ok, tm, +w} = t
  w

def w_kind(+k: U64) -> String:
  Bool.pick(String, U64.is_eq(k, 1u64), "met it where membership in the face is uncertain",
    Bool.pick(String, U64.is_eq(k, 2u64), "overlaps it",
      Bool.pick(String, U64.is_eq(k, 3u64), "meets it at an uncertain point", "cannot be intersected with its surface kind")))

def w_face(+c: U64) -> String:
  Bool.pick(String, U64.is_eq(U64.mod(c, 8u64), 5u64), " found no crossing although its ends differ in sign",
    " to face position " ++ U64.show(U64.sub(U64.div(c, 8u64), 1u64)) ++ " (SO.fds_of order) " ++ w_kind(U64.mod(c, 8u64)))

def w_s(+w: U64) -> String:
  +wh = U64.mod(w, 4u64)
  Bool.pick(String, U64.is_eq(wh, 3u64), "an edge cut between lattice points", "a lattice-" ++ Bool.pick(String, U64.is_eq(wh, 1u64), "A", "B") ++ " ray") ++
    w_face(U64.div(w, 4u64))


def mesh_ref(+h: F64, +w: U64) -> String:
  "refused mesh-uncertified | modes | why: the level h=" ++ F64.show(h) ++ " mesh: " ++ w_s(w) ++ " | fix: change H slightly; if every H fails on the same face, that face's geometry is outside the certified mesher\n"

def isl_ref(+h: F64, +n: Nat) -> String:
  "refused mesh-island | modes | why: the level h=" ++ F64.show(h) ++ " mesh has " ++ Nat.show(n) ++
    " tetrahedra in pieces that share fewer than three non-collinear corners with the clamped body, so they move without strain and the lattice cut a feature thinner than h | fix: lower H\n"

def bad_lv(+a: LV, +b: LV, +c: LV, +h: F64) -> String:
  +h1 = F64.div(h, cbrt2())
  +h2 = F64.div(h1, cbrt2())
  +na = lv_orph(a)
  +nb = lv_orph(b)
  Bool.pick(String, Nat.is_lt(0n, na), isl_ref(h, na), Bool.pick(String, Nat.is_lt(0n, nb), isl_ref(h1, nb),
    Bool.pick(String, Nat.is_lt(0n, lv_orph(c)), isl_ref(h2, lv_orph(c)), mesh_ref(h2, 0u64))))

def modes3(+a: LV, +b: LV, +c: LV, +h: F64, +w: F64) -> String:
  +h1 = F64.div(h, cbrt2())
  +h2 = F64.div(h1, cbrt2())
  Bool.pick(String, Bool.and(lv_ok(a), Bool.and(lv_ok(b), lv_ok(c))),
    lv_s(a, h) ++ lv_s(b, h1) ++ lv_s(c, h2) ++ mode_lines(lv_hz(a), lv_hz(b), lv_hz(c), 1n) ++
      "method=T10 isosurface-stuffing mesh, block LOBPCG; bound from three levels h, h/2^(1/3), h/2^(2/3)" ++
        Bool.pick(String, F64.is_lt(0.0f64, w), "; prestressed at rpm=" ++ F64.show(F64.div(F64.mul(w, 60.0f64), 6.283185307179586f64)) ++
          " (stress stiffening from the linear centrifugal state and spin softening)", "") ++ "\n",
    bad_lv(a, b, c, h))

def tr_ok(+t: K.TR) -> Bool:
  K.TR{+ok, tm, w} = t
  ok

def bad_w(+oa: Bool, +ob: Bool, +ta: K.TR, +tb: K.TR, +tc: K.TR) -> U64:
  Bool.pick(U64, Bool.not(oa), tr_w(ta), Bool.pick(U64, Bool.not(ob), tr_w(tb), tr_w(tc)))

def bad_h(+oa: Bool, +ob: Bool, +h: F64) -> F64:
  Bool.pick(F64, Bool.not(oa), h, Bool.pick(F64, Bool.not(ob), F64.div(h, cbrt2()), F64.div(F64.div(h, cbrt2()), cbrt2())))

type VC is Data:
  VC{ u: B.Tb<&2, F64>, lam: F64, mu: F64 }

def ud(+u: B.Tb<&2, F64>, +n: U32) -> V.Dir:
  +k = U32.mul(n, 3)
  S.dr(B.tb_get(F64, u, k), B.tb_get(F64, u, U32.add(k, 1)), B.tb_get(F64, u, U32.add(k, 2)))

def uds(ns: List<&2, U32>, +u: B.Tb<&2, F64>) -> List<&2, V.Dir>:
  match ns:
    case []: []
    case +n <> +t: ud(u, n) <> uds(t, u)

def gu(gs: List<&2, V.Dir>, us: List<&2, V.Dir>, +h: F.M9) -> F.M9:
  match gs:
    case []: h
    case +g <> +gt:
      match us:
        case []: h
        case +u <> +ut:
          +gx = S.dx(g)
          +gy = S.dy(g)
          +gz = S.dz(g)
          +ux = S.dx(u)
          +uy = S.dy(u)
          +uz = S.dz(u)
          gu(gt, ut, F.m9_add(h, F.M9{F64.mul(gx, ux), F64.mul(gx, uy), F64.mul(gx, uz), F64.mul(gy, ux), F64.mul(gy, uy), F64.mul(gy, uz),
            F64.mul(gz, ux), F64.mul(gz, uy), F64.mul(gz, uz)}))

def sq(+x: F64) -> F64:
  F64.mul(x, x)

def vm_of(+h: F.M9, +lam: F64, +mu: F64) -> F64:
  F.M9{+a, +b, +c, +d, +e, +f, +g, +hh, +i} = h
  +tr = F64.mul(lam, F64.add(F64.add(a, e), i))
  +m2 = F64.mul(2.0f64, mu)
  +sx = F64.add(tr, F64.mul(m2, a))
  +sy = F64.add(tr, F64.mul(m2, e))
  +sz = F64.add(tr, F64.mul(m2, i))
  +txy = F64.mul(mu, F64.add(b, d))
  +txz = F64.mul(mu, F64.add(c, g))
  +tyz = F64.mul(mu, F64.add(f, hh))
  F64.sqrt(F64.add(F64.mul(0.5f64, F64.add(F64.add(sq(F64.sub(sx, sy)), sq(F64.sub(sy, sz))), sq(F64.sub(sz, sx)))),
    F64.mul(3.0f64, F64.add(F64.add(sq(txy), sq(txz)), sq(tyz)))))

def vm_aff(qs: List<&2, List<&2, F64>>, +gl: List<&2, V.Dir>, +us: List<&2, V.Dir>, +lam: F64, +mu: F64, +acc: F64) -> F64:
  match qs:
    case []: acc
    case +q <> +t: vm_aff(t, gl, us, lam, mu, F64.max(acc, vm_of(gu(F.grads(q, gl), us, F.m9z()), lam, mu)))

def vm_qg(+g: F.QG, +us: List<&2, V.Dir>, +lam: F64, +mu: F64) -> F64:
  F.QG{+gs, w} = g
  vm_of(gu(gs, us, F.m9z()), lam, mu)

def vm_cur(qs: List<&2, List<&2, F64>>, +ps: List<&2, V.Point>, +us: List<&2, V.Dir>, +lam: F64, +mu: F64, +acc: F64) -> F64:
  match qs:
    case []: acc
    case +q <> +t: vm_cur(t, ps, us, lam, mu, F64.max(acc, vm_qg(F.qg_of(ps, q), us, lam, mu)))

def el_vm_go(+c: VC, e: F.EL) -> F64:
  VC{+u, +lam, +mu} = c
  match e:
    case F.EL{+ns, +gl, +v}: vm_aff(F.gq(), gl, uds(ns, u), lam, mu, 0.0f64)
    case F.EC{+ns, +ps}: vm_cur(F.wq(), ps, uds(ns, u), lam, mu, 0.0f64)

def el_vm(c: VC, e: F.EL) -> F64:
  el_vm_go(c, e)

type BF is Data:
  BF{ a: Nat, b: Nat, c: Nat, n0: Nat, n1: Nat, n2: Nat, n3: Nat, n4: Nat, n5: Nat }

def bf_of(+x: Nat, +y: Nat, +z: Nat, +n0: Nat, +n1: Nat, +n2: Nat, +n3: Nat, +n4: Nat, +n5: Nat) -> BF:
  +lo = Nat.min(Nat.min(x, y), z)
  +hi = Nat.max(Nat.max(x, y), z)
  BF{lo, Nat.sub(Nat.sub(Nat.add(Nat.add(x, y), z), lo), hi), hi, n0, n1, n2, n3, n4, n5}

def bf_cmp2(+x: BF, +y: BF) -> B.Sgn:
  BF{+a, +b, +c, n0, n1, n2, n3, n4, n5} = x
  BF{+d, +e, +f, m0, m1, m2, m3, m4, m5} = y
  K.lex(K.ncmp2(a, d), K.lex(K.ncmp2(b, e), K.ncmp2(c, f)))

def bf_cmp(x: BF, y: BF) -> B.Sgn:
  bf_cmp2(x, y)

def bf_eq(+x: BF, +y: BF) -> Bool:
  B.sgn_is(bf_cmp2(x, y), B.Sz{})

def tet_bf(+t: K.T10, +acc: List<&2, BF>) -> List<&2, BF>:
  K.T10{+a, +b, +c, +d, +e0, +e1, +e2, +e3, +e4, +e5} = t
  bf_of(a, b, c, a, b, c, e0, e1, e2) <> bf_of(a, b, d, a, b, d, e0, e4, e3) <> bf_of(a, c, d, a, c, d, e2, e5, e3) <>
    bf_of(b, c, d, b, c, d, e1, e5, e4) <> acc

def tets_bf(ts: List<&2, K.T10>, +acc: List<&2, BF>) -> List<&2, BF>:
  match ts:
    case []: acc
    case +t <> +r: tets_bf(r, tet_bf(t, acc))

def so_bf(s: B.So<&2, BF>) -> List<&2, BF>:
  B.So{ok, xs} = s
  xs

def bf_keep(+cur: BF, +n: Nat, +acc: List<&2, BF>) -> List<&2, BF>:
  Bool.pick(List<&2, BF>, Nat.is_eq(n, 1n), cur <> acc, acc)

def bf_scan(xs: List<&2, BF>, +cur: BF, +n: Nat, +acc: List<&2, BF>) -> List<&2, BF>:
  match xs:
    case []: bf_keep(cur, n, acc)
    case +x <> +r:
      +eq = bf_eq(x, cur)
      bf_scan(r, Bool.pick(BF, eq, cur, x), Bool.pick(Nat, eq, Nat.add(n, 1n), 1n), Bool.pick(List<&2, BF>, eq, acc, bf_keep(cur, n, acc)))

def bf_first(xs: List<&2, BF>) -> List<&2, BF>:
  match xs:
    case []: []
    case +x <> +r: bf_scan(r, x, 1n, [])

def bfaces(+ts: List<&2, K.T10>) -> List<&2, BF>:
  bf_first(so_bf(B.msort(~BF, ~bf_cmp, tets_bf(ts, []))))

type F6 is Data:
  F6{ p0: V.Dir, p1: V.Dir, p2: V.Dir, p3: V.Dir, p4: V.Dir, p5: V.Dir, u0: V.Dir, u1: V.Dir, u2: V.Dir, u3: V.Dir, u4: V.Dir, u5: V.Dir }

def comb6(+a0: F64, +a1: F64, +a2: F64, +a3: F64, +a4: F64, +a5: F64, +v0: V.Dir, +v1: V.Dir, +v2: V.Dir, +v3: V.Dir, +v4: V.Dir, +v5: V.Dir) -> V.Dir:
  S.dadd(S.dadd(S.dadd(S.dadd(S.dadd(S.dscale(a0, v0), a1, v1), a2, v2), a3, v3), a4, v4), a5, v5)

def q6(+g: F6, +xi: F64, +et: F64) -> F64:
  F6{+p0, +p1, +p2, +p3, +p4, +p5, +u0, +u1, +u2, +u3, +u4, +u5} = g
  +l1 = F64.sub(F64.sub(1.0f64, xi), et)
  +n0 = F64.mul(l1, F64.sub(F64.mul(2.0f64, l1), 1.0f64))
  +n1 = F64.mul(xi, F64.sub(F64.mul(2.0f64, xi), 1.0f64))
  +n2 = F64.mul(et, F64.sub(F64.mul(2.0f64, et), 1.0f64))
  +n3 = F64.mul(4.0f64, F64.mul(l1, xi))
  +n4 = F64.mul(4.0f64, F64.mul(xi, et))
  +n5 = F64.mul(4.0f64, F64.mul(et, l1))
  +c0 = F64.sub(1.0f64, F64.mul(4.0f64, l1))
  +gx = comb6(c0, F64.sub(F64.mul(4.0f64, xi), 1.0f64), 0.0f64, F64.mul(4.0f64, F64.sub(l1, xi)), F64.mul(4.0f64, et), F64.neg(F64.mul(4.0f64, et)), p0, p1, p2, p3, p4, p5)
  +ge = comb6(c0, 0.0f64, F64.sub(F64.mul(4.0f64, et), 1.0f64), F64.neg(F64.mul(4.0f64, xi)), F64.mul(4.0f64, xi), F64.mul(4.0f64, F64.sub(l1, et)), p0, p1, p2, p3, p4, p5)
  F64.abs(S.dot(comb6(n0, n1, n2, n3, n4, n5, u0, u1, u2, u3, u4, u5), S.cross(gx, ge)))

def q7(+g: F6) -> F64:
  +s1 = F64.add(F64.add(q6(g, 0.470142064105115f64, 0.470142064105115f64), q6(g, 0.059715871789770f64, 0.470142064105115f64)), q6(g, 0.470142064105115f64, 0.059715871789770f64))
  +s2 = F64.add(F64.add(q6(g, 0.101286507323456f64, 0.101286507323456f64), q6(g, 0.797426985353087f64, 0.101286507323456f64)), q6(g, 0.101286507323456f64, 0.797426985353087f64))
  F64.mul(0.5f64, F64.add(F64.add(F64.mul(0.225f64, q6(g, 0.3333333333333333f64, 0.3333333333333333f64)), F64.mul(0.132394152788506f64, s1)), F64.mul(0.125939180544827f64, s2)))

def fpd(+pt: B.Tb<&2, V.Point>, +n: Nat) -> V.Dir:
  S.psub(B.tb_get(V.Point, pt, U32.from_nat(n)), org())

def fud(+u: B.Tb<&2, F64>, +n: Nat) -> V.Dir:
  ud(u, U32.from_nat(n))

def bf_int(+f: BF, +pt: B.Tb<&2, V.Point>, +u: B.Tb<&2, F64>) -> F64:
  BF{a, b, c, +n0, +n1, +n2, +n3, +n4, +n5} = f
  q7(F6{fpd(pt, n0), fpd(pt, n1), fpd(pt, n2), fpd(pt, n3), fpd(pt, n4), fpd(pt, n5),
    fud(u, n0), fud(u, n1), fud(u, n2), fud(u, n3), fud(u, n4), fud(u, n5)})

def bfs_sum(fs: List<&2, BF>, +pt: B.Tb<&2, V.Point>, +u: B.Tb<&2, F64>, +acc: F64) -> F64:
  match fs:
    case []: acc
    case +f <> +r: bfs_sum(r, pt, u, F64.add(acc, bf_int(f, pt, u)))

def el_ns(e: F.EL) -> List<&2, U32>:
  match e:
    case F.EL{+ns, g, v}: ns
    case F.EC{+ns, ps}: ns

def held_any_zz(ns: List<&2, U32>, zz: Bool, +hm: B.Tb<&2, F64>) -> Bool:
  match ns:
    case []: zz
    case +n <> +t:
      match zz:
        case True{}: True{}
        case False{}: held_any_zz(t, F64.is_eq(B.tb_get(F64, hm, U32.mul(n, 3)), 0.0f64), hm)

def held_any(ns: List<&2, U32>, +hm: B.Tb<&2, F64>) -> Bool:
  held_any_zz(ns, False{}, hm)

type VA is Data:
  VA{ a: F64, f: F64 }

def vm_scan(es: List<&2, F.EL>, +c: VC, +hm: B.Tb<&2, F64>, +a: F64, +f: F64) -> VA:
  match es:
    case []: VA{a, f}
    case +e <> +t:
      +v = el_vm(c, e)
      vm_scan(t, c, hm, F64.max(a, v), Bool.pick(F64, held_any(el_ns(e), hm), f, F64.max(f, v)))

def va_a(+v: VA) -> F64:
  VA{+a, f} = v
  a

def va_f(+v: VA) -> F64:
  VA{a, +f} = v
  f

type FV is Data:
  FV{ hz: F64, s: F64, sa: F64 }

def fv_one(+x: List<&2, F64>, +hz: F64, +es: List<&2, F.EL>, +fm: F.FM, +pt: B.Tb<&2, V.Point>, +bfs: List<&2, BF>, +hm: B.Tb<&2, F64>, +lam: F64, +mu: F64) -> FV:
  +u = B.tb_of(F64, x, 0.0f64)
  +bb = bfs_sum(bfs, pt, u, 0.0f64)
  +vv = vm_scan(es, VC{u, lam, mu}, hm, 0.0f64, 0.0f64)
  +va = va_a(vv)
  +vf = va_f(vv)
  +om = F64.mul(S.two_pi(), hz)
  +den = F64.mul(F.dot_l(x, F.apply_op(fm, True{}, x), 0.0f64), F64.mul(om, om))
  FV{hz, F64.div(F64.mul(bb, va), den), F64.div(F64.mul(bb, vf), den)}

def fvs(xs: List<&2, List<&2, F64>>, hs: List<&2, F64>, +es: List<&2, F.EL>, +fm: F.FM, +pt: B.Tb<&2, V.Point>, +bfs: List<&2, BF>, +hm: B.Tb<&2, F64>, +lam: F64, +mu: F64) -> List<&2, FV>:
  match xs:
    case []: []
    case +x <> +xt:
      match hs:
        case []: []
        case +h <> +ht: fv_one(x, h, es, fm, pt, bfs, hm, lam, mu) <> fvs(xt, ht, es, fm, pt, bfs, hm, lam, mu)

def drop_l(n: Nat, xs: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  match n:
    case 0n: xs
    case 1n+(+m):
      match xs:
        case []: []
        case x <> +t: drop_l(m, t)

type FL is Data:
  FL{ l: LV, fs: List<&2, FV> }

def fl_l(+f: FL) -> LV:
  FL{+l, fs} = f
  l

def fl_fs(+f: FL) -> List<&2, FV>:
  FL{l, +fs} = f
  fs

def si_x(+si: F.SI) -> List<&2, List<&2, F64>>:
  F.SI{+x, lam, it, res} = si
  x

def si_lam(+si: F.SI) -> List<&2, F64>:
  F.SI{x, +lam, it, res} = si
  lam

def lv_gof(+tm: K.TM, +e: F64, +nu: F64, +rho: F64, +c: CL, +k: Nat, +w: F64, +ws: WS, +hl: F64) -> FL:
  K.TM{+ts, +ps, +nn, +nb, +nf, +dv, nl} = tm
  +pt = B.tb_of(V.Point, ps, org())
  +es = K.fe_els(ts, pt, 1.0e-12f64)
  +free = Bool.not(cl_on(c))
  +sg = Bool.pick(F64, free, F64.div(F64.mul(0.1f64, F64.div(e, rho)), F64.max(ext2(ps, hd_p(ps), 0.0f64), 1.0e-300f64)), 0.0f64)
  +kk = guard(k)
  +mask = cl_mask(ps, c)
  +n3 = Nat.mul(nn, 3n)
  +fm = F.fm_sig(pre_if(F64.is_lt(0.0f64, w), F.fm_of(U32.from_nat(nn), es, e, nu, rho), es, ps, mask, e, nu, c, w), sg)
  +orph = orph_of(free, ts, ps, nn, c)
  +si = F.lobpcg(100n, fm, mask, kk, k, 1.0e-6f64, x0_of(ws_on(ws), ws, ps, kk, n3, mask), Bool.pick(List<&2, List<&2, F64>>, free, rigid(ps, hd_p(ps)), []))
  +h = hzs(si_lam(si), sg)
  +nbr = Bool.pick(Nat, free, n_below(h, F64.mul(1.0e-4f64, last_f(h, 0.0f64)), 0n), 0n)
  +l = lv_si(si, sg, k, free, True{}, nn, List.length(&2, K.T10, ts), K.n_ec(es, 0n), n_held(ps, c, 0n), ps, hl, orph)
  +lam = F64.div(F64.mul(e, nu), F64.mul(F64.add(1.0f64, nu), F64.sub(1.0f64, F64.mul(2.0f64, nu))))
  +mu = F64.div(e, F64.mul(2.0f64, F64.add(1.0f64, nu)))
  FL{l, fvs(drop_l(nbr, si_x(si)), lv_hz(l), es, fm, pt, bfaces(ts), B.tb_of(F64, mask, 0.0f64), lam, mu)}

def fl_ok_go(+tm: K.TM, ok: Bool, +e: F64, +nu: F64, +rho: F64, +c: CL, +k: Nat, +w: F64, +ws: WS, +hl: F64) -> FL:
  match ok:
    case True{}: lv_gof(tm, e, nu, rho, c, k, w, ws, hl)
    case False{}: FL{LV{False{}, 0n, 0n, 0n, 0n, 0n, 0n, [], ws_none(), F64.nan(), 0n}, []}

def fl_tr(+t: K.TR, +e: F64, +nu: F64, +rho: F64, +c: CL, +k: Nat, +w: F64, +ws: WS, +hl: F64) -> FL:
  K.TR{+ok, +tm, tw} = t
  fl_ok_go(tm, ok, e, nu, rho, c, k, w, ws, hl)

def fv_s(+f: FV) -> F64:
  FV{hz, +s, sa} = f
  s

def fv_sa(+f: FV) -> F64:
  FV{hz, s, +sa} = f
  sa

def tri_s(+a: F64, +b: F64, +c: F64) -> String:
  "[" ++ F64.show(a) ++ ", " ++ F64.show(b) ++ ", " ++ F64.show(c) ++ "]" ++ eb_s(est3(a, b, c))

def forced_lines(as: List<&2, FV>, bs: List<&2, FV>, cs: List<&2, FV>, +i: Nat) -> String:
  match as:
    case []: ""
    case +a <> +at:
      match bs:
        case []: ""
        case +b <> +bt:
          match cs:
            case []: ""
            case +c <> +ct:
              "forced mode " ++ Nat.show(i) ++ " stress_per_pressure=" ++ tri_s(fv_s(a), fv_s(b), fv_s(c)) ++
                " away_from_clamp=" ++ tri_s(fv_sa(a), fv_sa(b), fv_sa(c)) ++ "\n" ++ forced_lines(at, bt, ct, Nat.add(i, 1n))

def forced3(+a: FL, +b: FL, +c: FL, +h: F64, +w: F64) -> String:
  +la = fl_l(a)
  +lb = fl_l(b)
  +lc = fl_l(c)
  Bool.pick(String, Bool.and(lv_ok(la), Bool.and(lv_ok(lb), lv_ok(lc))),
    modes3(la, lb, lc, h, w) ++ forced_lines(fl_fs(a), fl_fs(b), fl_fs(c), 1n) ++
      "forced basis: resonant von Mises stress per unit pressure amplitude and unit amplification Q, s = B vm / (m w^2) in MPa per MPa: B is the integral of |phi . n| over the whole boundary (quadratic triangles, 7-point rule), which bounds |integral p phi . n| for any pressure field with |p| <= 1; vm is the peak von Mises of the mode shape over every tetrahedron (away_from_clamp: over those with no held node); m = phi' M phi; w the mode's circular frequency. The resonant stress is Q p_max s\n",
    bad_lv(la, lb, lc, h))

def forced_t(+ta: K.TR, +tb: K.TR, +tc: K.TR, +h: F64, +e: F64, +nu: F64, +rho: F64, +c: CL, +k: Nat, +w: F64, +oa: Bool, +ob: Bool, ok: Bool) -> String:
  match ok:
    case True{}:
      +a = fl_tr(ta, e, nu, rho, c, k, w, ws_none(), h)
      +b = fl_tr(tb, e, nu, rho, c, k, w, lv_w(fl_l(a)), F64.div(h, cbrt2()))
      forced3(a, b, fl_tr(tc, e, nu, rho, c, k, w, lv_w(fl_l(b)), F64.div(F64.div(h, cbrt2()), cbrt2())), h, w)
    case False{}: mesh_ref(bad_h(oa, ob, h), bad_w(oa, ob, ta, tb, tc))

def forced_s(+fs: List<&2, SO.Fd>, +h: F64, +e: F64, +nu: F64, +rho: F64, +c: CL, +k: Nat, +w: F64) -> String:
  +ta = K.tm_of(fs, h)
  +tb = K.tm_of(fs, F64.div(h, cbrt2()))
  +tc = K.tm_of(fs, F64.div(F64.div(h, cbrt2()), cbrt2()))
  +oa = tr_ok(ta)
  +ob = tr_ok(tb)
  forced_t(ta, tb, tc, h, e, nu, rho, c, k, w, oa, ob, Bool.and(oa, Bool.and(ob, tr_ok(tc))))

def fmax(xs: List<&2, F64>, +acc: F64) -> F64:
  match xs:
    case []: acc
    case +x <> +t: fmax(t, F64.max(acc, x))

type GR is Data:
  GR{ rmax: F64, tip: F64, gmax: F64 }

def grow(ps: List<&2, V.Point>, +i: U32, +u: B.Tb<&2, F64>, +c: CL, +g: GR) -> GR:
  match ps:
    case []: g
    case +x <> +t:
      GR{+rm, +tp, +gm} = g
      +w = perp(c, x)
      +r = F64.sqrt(S.dot(w, w))
      +gr = Bool.pick(F64, F64.is_lt(0.0f64, r), F64.div(S.dot(w, ud(u, i)), r), 0.0f64)
      +up = F64.is_lt(rm, r)
      grow(t, U32.add(i, 1), u, c, GR{Bool.pick(F64, up, r, rm), Bool.pick(F64, up, gr, tp), F64.max(gm, gr)})

type SP is Data:
  SP{ ok: Bool, nn: Nat, ne: Nat, nh: Nat, rz: F64, rmax: F64, tip: F64, gmax: F64, vm: F64, wk: F64 }

def hd_l(xs: List<&2, List<&2, F64>>) -> List<&2, F64>:
  match xs:
    case []: []
    case +h <> +t: h

def sp_gr(+g: GR, +ok: Bool, +nn: Nat, +ne: Nat, +nh: Nat, +rz: F64, +vm: F64, +wk: F64) -> SP:
  GR{+rm, +tp, +gm} = g
  SP{ok, nn, ne, nh, rz, rm, tp, gm, vm, wk}

def sp_sv(+sv: F.SV, +f: List<&2, F64>, +ps: List<&2, V.Point>, +es: List<&2, F.EL>, +lam: F64, +mu: F64, +c: CL, +ok: Bool, +nn: Nat, +ne: Nat) -> SP:
  F.SV{+x, +rz} = sv
  +u = B.tb_of(F64, hd_l(x), 0.0f64)
  sp_gr(grow(ps, 0, u, c, GR{0.0f64, 0.0f64, 0.0f64}), ok, nn, ne, n_held(ps, c, 0n), rz,
    fmax(B.pmap_g(~F.EL, ~VC, ~F64, ~el_vm, 64, VC{u, lam, mu}, es), 0.0f64), F.dot_l(f, hd_l(x), 0.0f64))

def lame(+e: F64, +nu: F64) -> F64:
  F64.div(F64.mul(e, nu), F64.mul(F64.add(1.0f64, nu), F64.sub(1.0f64, F64.mul(2.0f64, nu))))

def shear(+e: F64, +nu: F64) -> F64:
  F64.div(e, F64.mul(2.0f64, F64.add(1.0f64, nu)))

def rig_n(ps: List<&2, V.Point>, +p0: V.Point, +k: Nat) -> List<&2, F64>:
  match ps:
    case []: []
    case +x <> +t:
      +r = S.psub(x, p0)
      +v = Bool.pick(V.Dir, Nat.is_eq(k, 0n), S.dr(1.0f64, 0.0f64, 0.0f64), Bool.pick(V.Dir, Nat.is_eq(k, 1n), S.dr(0.0f64, 1.0f64, 0.0f64),
        Bool.pick(V.Dir, Nat.is_eq(k, 2n), S.dr(0.0f64, 0.0f64, 1.0f64), Bool.pick(V.Dir, Nat.is_eq(k, 3n), S.cross(S.dr(1.0f64, 0.0f64, 0.0f64), r),
          Bool.pick(V.Dir, Nat.is_eq(k, 4n), S.cross(S.dr(0.0f64, 1.0f64, 0.0f64), r), S.cross(S.dr(0.0f64, 0.0f64, 1.0f64), r))))))
      S.dx(v) <> S.dy(v) <> S.dz(v) <> rig_n(t, p0, k)

def rigs(+ps: List<&2, V.Point>, +p0: V.Point) -> List<&2, List<&2, F64>>:
  [rig_n(ps, p0, 0n), rig_n(ps, p0, 1n), rig_n(ps, p0, 2n), rig_n(ps, p0, 3n), rig_n(ps, p0, 4n), rig_n(ps, p0, 5n)]

def coef(+v: List<&2, List<&2, F64>>, +d: List<&2, F64>, +b: List<&2, F64>, js: List<&2, Nat>, +acc: List<&2, F64>) -> List<&2, F64>:
  match js:
    case []: acc
    case +j <> +t:
      +vj = F.colj(v, j)
      coef(v, d, b, t, F.axpy(F64.div(F.dot_l(vj, b, 0.0f64), L.nth_f64(d, j)), vj, acc))

def acc_ja(j: F.JA, +b: List<&2, F64>) -> List<&2, F64>:
  F.JA{+a, +v} = j
  coef(v, F.diag_of(a, L.nat_range(6n)), b, L.nat_range(6n), [0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64])

def relieved(+fm: F.FM, +ps: List<&2, V.Point>, +f: List<&2, F64>, +p0: V.Point) -> List<&2, F64>:
  +r = rigs(ps, p0)
  +one = F.ones_l(Nat.mul(3n, List.length(&2, V.Point, ps)))
  +mr = F.blk_op(fm, one, True{}, r)
  F.axpy(F64.neg(1.0f64), F.hd_l(F.rcomb(mr, [acc_ja(F.jacobi(F.pgram(r, mr), 6n), F.gram_row(f, r))])), f)

def cl_p(+c: CL) -> V.Point:
  CL{on, +p, d, r, pl, rg} = c
  p

def sp_free(on: Bool, +f: List<&2, F64>, +fm: F.FM, +ps: List<&2, V.Point>, +c: CL) -> List<&2, F64>:
  match on:
    case True{}: f
    case False{}: relieved(fm, ps, f, cl_p(c))

def sp_bal(ok: Bool, +f: List<&2, F64>, +fm: F.FM, +mask: List<&2, F64>, +ps: List<&2, V.Point>, +es: List<&2, F.EL>, +lam: F64, +mu: F64, +c: CL,
    +nn: Nat, +ne: Nat) -> SP:
  match ok:
    case True{}: sp_sv(F.bsolve_tol(fm, mask, [f], 40000n, 1.0e-10f64), f, ps, es, lam, mu, c, True{}, nn, ne)
    case False{}: SP{False{}, nn, ne, 0n, F64.nan(), 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64}

def sp_rel(+bal: Bool, +f: List<&2, F64>, +fm: F.FM, +mask: List<&2, F64>, +ps: List<&2, V.Point>, +es: List<&2, F.EL>, +lam: F64, +mu: F64,
    +c: CL, +nn: Nat, +ne: Nat) -> SP:
  sp_bal(Bool.or(cl_on(c), bal), f, fm, mask, ps, es, lam, mu, c, nn, ne)

def sp_ok2(+ok: Bool, +s: SP) -> SP:
  SP{+o2, +nn, +ne, +nh, +rz, +rm, +tp, +gm, +vm, +wk} = s
  SP{Bool.and(ok, o2), nn, ne, nh, rz, rm, tp, gm, vm, wk}

def sp_go(+tm: K.TM, +ok: Bool, +e: F64, +nu: F64, +rho: F64, +c: CL, +w: F64, +bal: Bool) -> SP:
  K.TM{+ts, +ps, +nn, +nb, +nf, +dv, nl} = tm
  +es = K.fe_els(ts, B.tb_of(V.Point, ps, org()), 1.0e-12f64)
  +mask = cl_mask(ps, c)
  +fm = F.fm_of(U32.from_nat(nn), es, e, nu, rho)
  +f = F.hadam(mask, F.scale(F64.mul(w, w), F.apply_op(fm, True{}, xperp(ps, c))))
  sp_ok2(ok, sp_rel(bal, sp_free(cl_on(c), f, fm, ps, c), fm, mask, ps, es, lame(e, nu), shear(e, nu), c, nn, List.length(&2, K.T10, ts)))

def sp_tr(+t: K.TR, +e: F64, +nu: F64, +rho: F64, +c: CL, +w: F64, +bal: Bool) -> SP:
  K.TR{+ok, +tm, tw} = t
  sp_go(tm, ok, e, nu, rho, c, w, bal)

def sp_lv(+fs: List<&2, SO.Fd>, +h: F64, +e: F64, +nu: F64, +rho: F64, +c: CL, +w: F64, +bal: Bool) -> SP:
  sp_tr(K.tm_of(fs, h), e, nu, rho, c, w, bal)

def sp_ok(+s: SP) -> Bool:
  SP{+ok, nn, ne, nh, rz, rm, tp, gm, vm, wk} = s
  ok

def sp_tip(+s: SP) -> F64:
  SP{ok, nn, ne, nh, rz, rm, +tp, gm, vm, wk} = s
  tp

def sp_gm(+s: SP) -> F64:
  SP{ok, nn, ne, nh, rz, rm, tp, +gm, vm, wk} = s
  gm

def sp_vm(+s: SP) -> F64:
  SP{ok, nn, ne, nh, rz, rm, tp, gm, +vm, wk} = s
  vm

def sp_wk(+s: SP) -> F64:
  SP{ok, nn, ne, nh, rz, rm, tp, gm, vm, +wk} = s
  wk

def sp_s(+s: SP, +h: F64) -> String:
  SP{ok, +nn, +ne, +nh, +rz, +rm, +tp, +gm, +vm, wk} = s
  "level h=" ++ F64.show(h) ++ " nodes=" ++ Nat.show(nn) ++ " tets=" ++ Nat.show(ne) ++ " held=" ++ Nat.show(nh) ++ " rmax=" ++ F64.show(rm) ++
    " tip=" ++ F64.show(tp) ++ " growth_max=" ++ F64.show(gm) ++ " vm_max=" ++ F64.show(vm) ++ " pcg_rz=" ++ F64.show(rz) ++ "\n"

def q_line(+name: String, +a: F64, +b: F64, +c: F64) -> String:
  name ++ " [" ++ F64.show(a) ++ ", " ++ F64.show(b) ++ ", " ++ F64.show(c) ++ "]" ++ eb_s(est3(a, b, c)) ++ "\n"

def spin3(+a: SP, +b: SP, +c: SP, +h: F64) -> String:
  +h1 = F64.div(h, cbrt2())
  +h2 = F64.div(h1, cbrt2())
  Bool.pick(String, Bool.and(sp_ok(a), Bool.and(sp_ok(b), sp_ok(c))),
    sp_s(a, h) ++ sp_s(b, h1) ++ sp_s(c, h2) ++ q_line("tip_growth_mm", sp_tip(a), sp_tip(b), sp_tip(c)) ++
      q_line("max_growth_mm", sp_gm(a), sp_gm(b), sp_gm(c)) ++ q_line("max_von_mises_mpa", sp_vm(a), sp_vm(b), sp_vm(c)) ++
      q_line("work_nmm", sp_wk(a), sp_wk(b), sp_wk(c)) ++
      "method=T10 isosurface-stuffing mesh, clamped nodes within R of the axis, consistent centrifugal load, PCG; bound from three levels\n",
    "refused spin-unsupported | spin | why: the mesh did not certify, or R = 0 on a part that is not balanced about the axis (certified centroid off it or products of inertia about it) | fix: give a clamp radius R > 0 about the axis, or change H slightly\n")

def spin_s(+fs: List<&2, SO.Fd>, +h: F64, +e: F64, +nu: F64, +rho: F64, +c: CL, +w: F64, +bal: Bool) -> String:
  +h1 = F64.div(h, cbrt2())
  +h2 = F64.div(h1, cbrt2())
  spin3(sp_lv(fs, h, e, nu, rho, c, w, bal), sp_lv(fs, h1, e, nu, rho, c, w, bal), sp_lv(fs, h2, e, nu, rho, c, w, bal), h)

type LD is Data:
  LD{ f: V.Dir, lo: V.Point, hi: V.Point, fld: Bool }

def in_box(+p: V.Point, +lo: V.Point, +hi: V.Point) -> Bool:
  V.Pt{+x, +y, +z} = p
  V.Pt{+x0, +y0, +z0} = lo
  V.Pt{+x1, +y1, +z1} = hi
  Bool.and(Bool.and(Bool.and(F64.is_le(x0, x), F64.is_le(x, x1)), Bool.and(F64.is_le(y0, y), F64.is_le(y, y1))), Bool.and(F64.is_le(z0, z), F64.is_le(z, z1)))

def bf_cen(+f: BF, +pt: B.Tb<&2, V.Point>) -> V.Point:
  BF{a, b, c, +n0, +n1, +n2, n3, n4, n5} = f
  +s = S.dadd(S.dadd(fpd(pt, n0), 1.0f64, fpd(pt, n1)), 1.0f64, fpd(pt, n2))
  V.Pt{F64.div(S.dx(s), 3.0f64), F64.div(S.dy(s), 3.0f64), F64.div(S.dz(s), 3.0f64)}

def bf_sel(fs: List<&2, BF>, +pt: B.Tb<&2, V.Point>, +lo: V.Point, +hi: V.Point, +acc: List<&2, BF>) -> List<&2, BF>:
  match fs:
    case []: acc
    case +f <> +r: bf_sel(r, pt, lo, hi, Bool.pick(List<&2, BF>, in_box(bf_cen(f, pt), lo, hi), f <> acc, acc))

def jw(+g: F6, +xi: F64, +et: F64) -> F64:
  F6{+p0, +p1, +p2, +p3, +p4, +p5, u0, u1, u2, u3, u4, u5} = g
  +l1 = F64.sub(F64.sub(1.0f64, xi), et)
  +c0 = F64.sub(1.0f64, F64.mul(4.0f64, l1))
  +gx = comb6(c0, F64.sub(F64.mul(4.0f64, xi), 1.0f64), 0.0f64, F64.mul(4.0f64, F64.sub(l1, xi)), F64.mul(4.0f64, et), F64.neg(F64.mul(4.0f64, et)), p0, p1, p2, p3, p4, p5)
  +ge = comb6(c0, 0.0f64, F64.sub(F64.mul(4.0f64, et), 1.0f64), F64.neg(F64.mul(4.0f64, xi)), F64.mul(4.0f64, xi), F64.mul(4.0f64, F64.sub(l1, et)), p0, p1, p2, p3, p4, p5)
  +cr = S.cross(gx, ge)
  F64.sqrt(S.dot(cr, cr))

type W6 is Data:
  W6{ a: F64, b: F64, c: F64, d: F64, e: F64, f: F64 }

def w6_at(+g: F6, +xi: F64, +et: F64, +wq: F64) -> W6:
  +j = F64.mul(wq, jw(g, xi, et))
  +l1 = F64.sub(F64.sub(1.0f64, xi), et)
  W6{F64.mul(j, F64.mul(l1, F64.sub(F64.mul(2.0f64, l1), 1.0f64))), F64.mul(j, F64.mul(xi, F64.sub(F64.mul(2.0f64, xi), 1.0f64))),
    F64.mul(j, F64.mul(et, F64.sub(F64.mul(2.0f64, et), 1.0f64))), F64.mul(j, F64.mul(4.0f64, F64.mul(l1, xi))),
    F64.mul(j, F64.mul(4.0f64, F64.mul(xi, et))), F64.mul(j, F64.mul(4.0f64, F64.mul(et, l1)))}

def w6_add(+p: W6, +q: W6) -> W6:
  W6{+a, +b, +c, +d, +e, +f} = p
  W6{+a2, +b2, +c2, +d2, +e2, +f2} = q
  W6{F64.add(a, a2), F64.add(b, b2), F64.add(c, c2), F64.add(d, d2), F64.add(e, e2), F64.add(f, f2)}

def w6_7(+g: F6) -> W6:
  +s1 = w6_add(w6_add(w6_at(g, 0.470142064105115f64, 0.470142064105115f64, 0.066197076394253f64), w6_at(g, 0.059715871789770f64, 0.470142064105115f64, 0.066197076394253f64)), w6_at(g, 0.470142064105115f64, 0.059715871789770f64, 0.066197076394253f64))
  +s2 = w6_add(w6_add(w6_at(g, 0.101286507323456f64, 0.101286507323456f64, 0.0629695902724135f64), w6_at(g, 0.797426985353087f64, 0.101286507323456f64, 0.0629695902724135f64)), w6_at(g, 0.101286507323456f64, 0.797426985353087f64, 0.0629695902724135f64))
  w6_add(w6_add(w6_at(g, 0.3333333333333333f64, 0.3333333333333333f64, 0.1125f64), s1), s2)

type NW is Data:
  NW{ n: Nat, w: F64 }

def nw_push(+w: W6, +n0: Nat, +n1: Nat, +n2: Nat, +n3: Nat, +n4: Nat, +n5: Nat, +acc: List<&2, NW>) -> List<&2, NW>:
  W6{+a, +b, +c, +d, +e, +f} = w
  NW{n0, a} <> NW{n1, b} <> NW{n2, c} <> NW{n3, d} <> NW{n4, e} <> NW{n5, f} <> acc

def bf_nw(+f: BF, +pt: B.Tb<&2, V.Point>, +acc: List<&2, NW>) -> List<&2, NW>:
  BF{a, b, c, +n0, +n1, +n2, +n3, +n4, +n5} = f
  +z = S.dr(0.0f64, 0.0f64, 0.0f64)
  nw_push(w6_7(F6{fpd(pt, n0), fpd(pt, n1), fpd(pt, n2), fpd(pt, n3), fpd(pt, n4), fpd(pt, n5), z, z, z, z, z, z}), n0, n1, n2, n3, n4, n5, acc)

def bfs_nw(fs: List<&2, BF>, +pt: B.Tb<&2, V.Point>, +acc: List<&2, NW>) -> List<&2, NW>:
  match fs:
    case []: acc
    case +f <> +r: bfs_nw(r, pt, bf_nw(f, pt, acc))

def nw_n(+x: NW) -> Nat:
  NW{+n, w} = x
  n

def nw_w(+x: NW) -> F64:
  NW{n, +w} = x
  w

def nw_cmp2(+a: NW, +b: NW) -> B.Sgn:
  K.ncmp2(nw_n(a), nw_n(b))

def nw_cmp(a: NW, b: NW) -> B.Sgn:
  nw_cmp2(a, b)

def so_nw(s: B.So<&2, NW>) -> List<&2, NW>:
  B.So{ok, xs} = s
  xs

def rev_nw(xs: List<&2, NW>, +acc: List<&2, NW>) -> List<&2, NW>:
  match xs:
    case []: acc
    case +x <> +r: rev_nw(r, x <> acc)

def nw_merge(xs: List<&2, NW>, +cur: NW, +acc: List<&2, NW>) -> List<&2, NW>:
  match xs:
    case []: rev_nw(cur <> acc, [])
    case +x <> +r:
      +same = Nat.is_eq(nw_n(x), nw_n(cur))
      nw_merge(r, Bool.pick(NW, same, NW{nw_n(cur), F64.add(nw_w(cur), nw_w(x))}, x), Bool.pick(List<&2, NW>, same, acc, cur <> acc))

def nw_first(xs: List<&2, NW>) -> List<&2, NW>:
  match xs:
    case []: []
    case +x <> +r: nw_merge(r, x, [])

def nw_sum(xs: List<&2, NW>, +acc: F64) -> F64:
  match xs:
    case []: acc
    case +x <> +r: nw_sum(r, F64.add(acc, nw_w(x)))

def nw_hd(xs: List<&2, NW>) -> NW:
  match xs:
    case []: NW{4294967295n, 0.0f64}
    case +x <> r: x

def nw_tl(xs: List<&2, NW>) -> List<&2, NW>:
  match xs:
    case []: []
    case x <> +r: r

def rev_fl(xs: List<&2, F64>, +acc: List<&2, F64>) -> List<&2, F64>:
  match xs:
    case []: acc
    case +x <> +r: rev_fl(r, x <> acc)

def dense(rem: Nat, +i: Nat, +xs: List<&2, NW>, +sx: F64, +sy: F64, +sz: F64, +acc: List<&2, F64>) -> List<&2, F64>:
  match rem:
    case 0n: rev_fl(acc, [])
    case 1n+(+k):
      +h = nw_hd(xs)
      +hit = Nat.is_eq(nw_n(h), i)
      +w = Bool.pick(F64, hit, nw_w(h), 0.0f64)
      dense(k, Nat.add(i, 1n), Bool.pick(List<&2, NW>, hit, nw_tl(xs), xs), sx, sy, sz, F64.mul(w, sz) <> F64.mul(w, sy) <> F64.mul(w, sx) <> acc)

def umax(xs: List<&2, F64>, +acc: F64) -> F64:
  match xs:
    case []: acc
    case +x <> +t1:
      match t1:
        case []: acc
        case +y <> +t2:
          match t2:
            case []: acc
            case +z <> +t3: umax(t3, F64.max(acc, F64.sqrt(F64.add(F64.add(F64.mul(x, x), F64.mul(y, y)), F64.mul(z, z)))))

type SG is Data:
  SG{ x: F64, y: F64, z: F64, xy: F64, xz: F64, yz: F64 }

def sg_z() -> SG:
  SG{0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64}

def sg_of(+h: F.M9, +lam: F64, +mu: F64) -> SG:
  F.M9{+a, +b, +c, +d, +e, +f, +g, +hh, +i} = h
  +tr = F64.mul(lam, F64.add(F64.add(a, e), i))
  +m2 = F64.mul(2.0f64, mu)
  SG{F64.add(tr, F64.mul(m2, a)), F64.add(tr, F64.mul(m2, e)), F64.add(tr, F64.mul(m2, i)), F64.mul(mu, F64.add(b, d)), F64.mul(mu, F64.add(c, g)), F64.mul(mu, F64.add(f, hh))}

def lin2(+p: F64, +a: F64, +q: F64, +b: F64) -> F64:
  F64.add(F64.mul(p, a), F64.mul(q, b))

def sg_lin(+p: F64, +s: SG, +q: F64, +t: SG) -> SG:
  SG{+a, +b, +c, +d, +e, +f} = s
  SG{+a2, +b2, +c2, +d2, +e2, +f2} = t
  SG{lin2(p, a, q, a2), lin2(p, b, q, b2), lin2(p, c, q, c2), lin2(p, d, q, d2), lin2(p, e, q, e2), lin2(p, f, q, f2)}

def sg_vm(+s: SG) -> F64:
  SG{+x, +y, +z, +xy, +xz, +yz} = s
  F64.sqrt(F64.add(F64.mul(0.5f64, F64.add(F64.add(sq(F64.sub(x, y)), sq(F64.sub(y, z))), sq(F64.sub(z, x)))),
    F64.mul(3.0f64, F64.add(F64.add(sq(xy), sq(xz)), sq(yz)))))

def sg_nth(xs: List<&2, SG>, +i: Nat) -> SG:
  match xs:
    case []: sg_z()
    case +h <> +t:
      match i:
        case 0n: h
        case 1n+j: sg_nth(t, j)

def fpush(+x: F64, +acc: String) -> String:
  SCon{' ', F64.show(x) ++ acc}

def fd_dir(+d: V.Dir, +acc: String) -> String:
  fpush(S.dx(d), fpush(S.dy(d), fpush(S.dz(d), acc)))

def fd_us(us: List<&2, B.Tb<&2, F64>>, +n: Nat, +acc: String) -> String:
  match us:
    case []: acc
    case +u <> +t: fd_dir(fud(u, n), fd_us(t, n, acc))

def bf_ids(+f: BF, +acc: List<&2, NW>) -> List<&2, NW>:
  BF{a, b, c, +n0, +n1, +n2, +n3, +n4, +n5} = f
  NW{n0, 1.0f64} <> NW{n1, 1.0f64} <> NW{n2, 1.0f64} <> NW{n3, 1.0f64} <> NW{n4, 1.0f64} <> NW{n5, 1.0f64} <> acc

def bfs_ids(fs: List<&2, BF>, +acc: List<&2, NW>) -> List<&2, NW>:
  match fs:
    case []: acc
    case +f <> +r: bfs_ids(r, bf_ids(f, acc))

def nw_uniq(+xs: List<&2, NW>) -> List<&2, NW>:
  nw_first(so_nw(B.msort(~NW, ~nw_cmp, xs)))

def fd_end(+hd: B.Tb<&2, F64>, +k: U32, +acc: String) -> String:
  Bool.pick(String, F64.is_eq(B.tb_get(F64, hd, k), 0.0f64), " clamp\n" ++ acc, SCon{'\n', acc})

def fd_nodes(ns: List<&2, NW>, +pt: B.Tb<&2, V.Point>, +us: List<&2, B.Tb<&2, F64>>, +on: Bool, +sm: B.Tb<&2, SG>, +cn: B.Tb<&2, F64>, +hd: B.Tb<&2, F64>, +acc: String) -> String:
  match ns:
    case []: acc
    case +x <> +r:
      +n = nw_n(x)
      +k = U32.from_nat(n)
      +end = Bool.pick(String, on, fpush(F64.div(sg_vm(B.tb_get(SG, sm, k)), B.tb_get(F64, cn, k)), fd_end(hd, k, acc)), SCon{'\n', acc})
      fd_nodes(r, pt, us, on, sm, cn, hd, "n " ++ Nat.show(n) ++ fd_dir(fpd(pt, n), fd_us(us, n, end)))

def npush(+n: Nat, +acc: String) -> String:
  SCon{' ', Nat.show(n) ++ acc}

def fd_tris(fs: List<&2, BF>, +acc: String) -> String:
  match fs:
    case []: acc
    case +f <> +r:
      BF{a, b, c, +n0, +n1, +n2, +n3, +n4, +n5} = f
      fd_tris(r, "t" ++ npush(n0, npush(n1, npush(n2, npush(n3, npush(n4, npush(n5, SCon{'\n', acc})))))))

def fd_s(+ts: List<&2, K.T10>, +ps: List<&2, V.Point>, +us: List<&2, B.Tb<&2, F64>>, +on: Bool, +sm: B.Tb<&2, SG>, +cn: B.Tb<&2, F64>, +hd: B.Tb<&2, F64>) -> String:
  +bs = bfaces(ts)
  +ns = nw_uniq(bfs_ids(bs, []))
  "field nodes=" ++ Nat.show(List.length(&2, NW, ns)) ++ " faces=" ++ Nat.show(List.length(&2, BF, bs)) ++ " shapes=" ++ Nat.show(List.length(&2, B.Tb<&2, F64>, us)) ++
    " stress=" ++ Bool.pick(String, on, "von-mises-mpa", "none") ++ "\n" ++
    fd_nodes(List.reverse(&2, NW, ns), B.tb_of(V.Point, ps, org()), us, on, sm, cn, hd, fd_tris(bs, ""))

type QV is Data:
  QV{ v: List<&2, SG>, w: F64 }

def qv_v(+q: QV) -> List<&2, SG>:
  QV{+v, w} = q
  v

def qv_w(+q: QV) -> F64:
  QV{v, +w} = q
  w

def qv_aff(qs: List<&2, List<&2, F64>>, +gl: List<&2, V.Dir>, +us: List<&2, V.Dir>, +lam: F64, +mu: F64) -> List<&2, SG>:
  match qs:
    case []: []
    case +q <> +t: sg_of(gu(F.grads(q, gl), us, F.m9z()), lam, mu) <> qv_aff(t, gl, us, lam, mu)

def qv_put(+g: F.QG, +us: List<&2, V.Dir>, +lam: F64, +mu: F64, +q: QV) -> QV:
  F.QG{+gs, +w} = g
  QV{sg_of(gu(gs, us, F.m9z()), lam, mu) <> qv_v(q), F64.add(w, qv_w(q))}

def qv_cur(qs: List<&2, List<&2, F64>>, +ps: List<&2, V.Point>, +us: List<&2, V.Dir>, +lam: F64, +mu: F64) -> QV:
  match qs:
    case []: QV{[], 0.0f64}
    case +q <> +t: qv_put(F.qg_of(ps, q), us, lam, mu, qv_cur(t, ps, us, lam, mu))

def gw() -> List<&2, List<&2, F64>>:
  +a = {0.5854101966249685f64 : F64}
  +b = {0.1381966011250105f64 : F64}
  +w = {0.25f64 : F64}
  [[a, b, b, b, w], [b, a, b, b, w], [b, b, a, b, w], [b, b, b, a, w]]

def qv_el(+c: VC, e: F.EL) -> QV:
  VC{+u, +lam, +mu} = c
  match e:
    case F.EL{+ns, +gl, +v}: QV{qv_aff(F.gq(), gl, uds(ns, u), lam, mu), v}
    case F.EC{+ns, +ps}: qv_cur(gw(), ps, uds(ns, u), lam, mu)

def mid(+a: SG, +b: SG) -> SG:
  sg_lin(0.5f64, a, 0.5f64, b)

def vn_mid(+a: SG, +b: SG, +c: SG, +d: SG) -> List<&2, SG>:
  [a, b, c, d, mid(a, b), mid(b, c), mid(a, c), mid(a, d), mid(b, d), mid(c, d)]

def vn_c(+q: SG, +s: SG) -> SG:
  sg_lin(2.23606797749979f64, q, F64.neg(0.3090169943749474f64), s)

def vn_ext(+a: SG, +b: SG, +c: SG, +d: SG) -> List<&2, SG>:
  +s = sg_lin(1.0f64, sg_lin(1.0f64, a, 1.0f64, b), 1.0f64, sg_lin(1.0f64, c, 1.0f64, d))
  vn_mid(vn_c(a, s), vn_c(b, s), vn_c(c, s), vn_c(d, s))

def vn_q(+q: QV) -> List<&2, SG>:
  +v = qv_v(q)
  vn_ext(sg_nth(v, 0n), sg_nth(v, 1n), sg_nth(v, 2n), sg_nth(v, 3n))

type SC is Data:
  SC{ s: B.Tb<&2, SG>, c: B.Tb<&2, F64> }

def sc_put(ns: List<&2, U32>, vs: List<&2, SG>, +w: F64, +a: SC) -> SC:
  match ns:
    case []: a
    case +n <> +nt:
      match vs:
        case []: a
        case +v <> +vt:
          SC{+s, +c} = a
          +x = B.tb_get(SG, s, n)
          +k = B.tb_get(F64, c, n)
          sc_put(nt, vt, w, SC{B.tb_set(SG, s, n, sg_lin(1.0f64, x, w, v)), B.tb_set(F64, c, n, F64.add(k, w))})

def sc_el(+ns: List<&2, U32>, +q: QV, +a: SC) -> SC:
  sc_put(ns, vn_q(q), F64.max(qv_w(q), 1.0e-300f64), a)

def sc_els(es: List<&2, F.EL>, +c: VC, +a: SC) -> SC:
  match es:
    case []: a
    case +e <> +t: sc_els(t, c, sc_el(el_ns(e), qv_el(c, e), a))

def els_by(es: List<&2, F.EL>, +hm: B.Tb<&2, F64>, +held: Bool) -> List<&2, F.EL>:
  match es:
    case []: []
    case +e <> +t:
      +r = els_by(t, hm, held)
      Bool.pick(List<&2, F.EL>, Bool.not(Bool.xor(held_any(el_ns(e), hm), held)), e <> r, r)

def sc_one(on: Bool, +n: U32, +v: SG, +w: F64, +a: SC) -> SC:
  match on:
    case False{}: a
    case True{}:
      SC{+s, +c} = a
      SC{B.tb_set(SG, s, n, sg_lin(1.0f64, B.tb_get(SG, s, n), w, v)), B.tb_set(F64, c, n, F64.add(B.tb_get(F64, c, n), w))}

def sc_fill(ns: List<&2, U32>, vs: List<&2, SG>, +w: F64, +had: B.Tb<&2, F64>, +a: SC) -> SC:
  match ns:
    case []: a
    case +n <> +nt:
      match vs:
        case []: a
        case +v <> +vt: sc_fill(nt, vt, w, had, sc_one(F64.is_eq(B.tb_get(F64, had, n), 0.0f64), n, v, w, a))

def sc_fel(+ns: List<&2, U32>, +q: QV, +had: B.Tb<&2, F64>, +a: SC) -> SC:
  sc_fill(ns, vn_q(q), F64.max(qv_w(q), 1.0e-300f64), had, a)

def sc_fills(es: List<&2, F.EL>, +c: VC, +had: B.Tb<&2, F64>, +a: SC) -> SC:
  match es:
    case []: a
    case +e <> +t: sc_fills(t, c, had, sc_fel(el_ns(e), qv_el(c, e), had, a))

def sc_c(+x: SC) -> B.Tb<&2, F64>:
  SC{s, +c} = x
  c

def sc_both(+es: List<&2, F.EL>, +c: VC, +a: SC) -> SC:
  sc_fills(es, c, sc_c(a), a)

def fd_sc(+x: SC, +ts: List<&2, K.T10>, +ps: List<&2, V.Point>, +u: B.Tb<&2, F64>, +hd: B.Tb<&2, F64>) -> String:
  SC{+s, +c} = x
  fd_s(ts, ps, [u], True{}, s, c, hd)

def fd_two(+a: SC, +hs: List<&2, F.EL>, +c: VC, +ts: List<&2, K.T10>, +ps: List<&2, V.Point>, +u: B.Tb<&2, F64>) -> String:
  fd_sc(sc_both(hs, c, a), ts, ps, u, sc_c(a))

def zeros_of(ps: List<&2, V.Point>) -> List<&2, F64>:
  match ps:
    case []: []
    case p <> +t: 0.0f64 <> zeros_of(t)

def sgs_of(ps: List<&2, V.Point>) -> List<&2, SG>:
  match ps:
    case []: []
    case p <> +t: sg_z() <> sgs_of(t)

def fd_load(on: Bool, +ts: List<&2, K.T10>, +ps: List<&2, V.Point>, +es: List<&2, F.EL>, +hm: B.Tb<&2, F64>, +u: B.Tb<&2, F64>, +lam: F64, +mu: F64) -> String:
  match on:
    case False{}: ""
    case True{}:
      fd_two(sc_els(els_by(es, hm, False{}), VC{u, lam, mu}, SC{B.tb_of(SG, sgs_of(ps), sg_z()), B.tb_of(F64, zeros_of(ps), 0.0f64)}), els_by(es, hm, True{}), VC{u, lam, mu}, ts, ps, u)

type LO is Data:
  LO{ ok: Bool, nn: Nat, ne: Nat, nh: Nat, ar: F64, vm: F64, va: F64, um: F64, wk: F64, fd: String }

def lo_sv(+sv: F.SV, +f: List<&2, F64>, +ps: List<&2, V.Point>, +es: List<&2, F.EL>, +lam: F64, +mu: F64, +mask: List<&2, F64>, +c: CL, +ok: Bool, +nn: Nat, +ne: Nat, +ar: F64, +ts: List<&2, K.T10>, +fld: Bool) -> LO:
  F.SV{+x, rz} = sv
  +ul = hd_l(x)
  +u = B.tb_of(F64, ul, 0.0f64)
  +vv = vm_scan(es, VC{u, lam, mu}, B.tb_of(F64, mask, 0.0f64), 0.0f64, 0.0f64)
  LO{Bool.and(ok, F64.is_lt(0.0f64, ar)), nn, ne, n_held(ps, c, 0n), ar, va_a(vv), va_f(vv), umax(ul, 0.0f64), F.dot_l(f, ul, 0.0f64),
    fd_load(fld, ts, ps, es, B.tb_of(F64, mask, 0.0f64), u, lam, mu)}

def lo_go(+tm: K.TM, +ok: Bool, +e: F64, +nu: F64, +rho: F64, +c: CL, +ld: LD) -> LO:
  K.TM{+ts, +ps, +nn, +nb, +nf, +dv, nl} = tm
  LD{+fv, +lo, +hi, +fld} = ld
  +pt = B.tb_of(V.Point, ps, org())
  +es = K.fe_els(ts, pt, 1.0e-12f64)
  +mask = cl_mask(ps, c)
  +fm = F.fm_of(U32.from_nat(nn), es, e, nu, rho)
  +nws = nw_first(so_nw(B.msort(~NW, ~nw_cmp, bfs_nw(bf_sel(bfaces(ts), pt, lo, hi, []), pt, []))))
  +ar = F64.max(nw_sum(nws, 0.0f64), 1.0e-300f64)
  +f = F.hadam(mask, dense(nn, 0n, nws, F64.div(S.dx(fv), ar), F64.div(S.dy(fv), ar), F64.div(S.dz(fv), ar), []))
  lo_sv(F.bsolve_tol(fm, mask, [f], 40000n, 1.0e-10f64), f, ps, es, lame(e, nu), shear(e, nu), mask, c, Bool.and(ok, cl_on(c)), nn, List.length(&2, K.T10, ts), nw_sum(nws, 0.0f64), ts, fld)

def lo_tr(+t: K.TR, +e: F64, +nu: F64, +rho: F64, +c: CL, +ld: LD) -> LO:
  K.TR{+ok, +tm, tw} = t
  lo_go(tm, ok, e, nu, rho, c, ld)

def lo_ok(+s: LO) -> Bool:
  LO{+ok, nn, ne, nh, ar, vm, va, um, wk, fd} = s
  ok

def lo_vm(+s: LO) -> F64:
  LO{ok, nn, ne, nh, ar, +vm, va, um, wk, fd} = s
  vm

def lo_va(+s: LO) -> F64:
  LO{ok, nn, ne, nh, ar, vm, +va, um, wk, fd} = s
  va

def lo_um(+s: LO) -> F64:
  LO{ok, nn, ne, nh, ar, vm, va, +um, wk, fd} = s
  um

def lo_wk(+s: LO) -> F64:
  LO{ok, nn, ne, nh, ar, vm, va, um, +wk, fd} = s
  wk

def lo_fd(+s: LO) -> String:
  LO{ok, nn, ne, nh, ar, vm, va, um, wk, +fd} = s
  fd

def lo_s(+s: LO, +h: F64) -> String:
  LO{ok, +nn, +ne, +nh, +ar, +vm, +va, +um, wk, fd} = s
  "level h=" ++ F64.show(h) ++ " nodes=" ++ Nat.show(nn) ++ " tets=" ++ Nat.show(ne) ++ " held=" ++ Nat.show(nh) ++ " load_area_mm2=" ++ F64.show(ar) ++
    " vm_max=" ++ F64.show(vm) ++ " vm_away_from_clamp=" ++ F64.show(va) ++ " u_max=" ++ F64.show(um) ++ "\n"

def load3(+a: LO, +b: LO, +c: LO, +h: F64) -> String:
  +h1 = F64.div(h, cbrt2())
  +h2 = F64.div(h1, cbrt2())
  Bool.pick(String, Bool.and(lo_ok(a), Bool.and(lo_ok(b), lo_ok(c))),
    lo_s(a, h) ++ lo_s(b, h1) ++ lo_s(c, h2) ++ q_line("max_von_mises_mpa", lo_vm(a), lo_vm(b), lo_vm(c)) ++
      q_line("max_von_mises_away_from_clamp_mpa", lo_va(a), lo_va(b), lo_va(c)) ++ q_line("max_displacement_mm", lo_um(a), lo_um(b), lo_um(c)) ++
      q_line("work_nmm", lo_wk(a), lo_wk(b), lo_wk(c)) ++
      "method=T10 isosurface-stuffing mesh, clamped nodes held, the force spread as a uniform traction F/A over the boundary triangles whose centroid lies in the box (quadratic triangles, 7-point rule), PCG; bound from three levels; away_from_clamp excludes tetrahedra with a held node\n" ++ lo_fd(c),
    "refused load-unsupported | load | why: the mesh did not certify, no boundary triangle has its centroid in the load box, or no node is held | fix: give a box that holds part of the surface and a clamp that holds nodes, or change H slightly\n")

def ld_fld(+x: LD) -> Bool:
  LD{f, lo, hi, +fld} = x
  fld

def ld_field(+x: LD, +on: Bool) -> LD:
  LD{+f, +lo, +hi, +fld} = x
  LD{f, lo, hi, Bool.and(fld, on)}

def load_s(+fs: List<&2, SO.Fd>, +h: F64, +e: F64, +nu: F64, +rho: F64, +c: CL, +ld: LD) -> String:
  +h1 = F64.div(h, cbrt2())
  +h2 = F64.div(h1, cbrt2())
  load3(lo_tr(K.tm_of(fs, h), e, nu, rho, c, ld_field(ld, False{})), lo_tr(K.tm_of(fs, h1), e, nu, rho, c, ld_field(ld, False{})), lo_tr(K.tm_of(fs, h2), e, nu, rho, c, ld), h)

def tbs_of(xs: List<&2, List<&2, F64>>) -> List<&2, B.Tb<&2, F64>>:
  match xs:
    case []: []
    case +x <> +t: B.tb_of(F64, x, 0.0f64) <> tbs_of(t)

def take_l(n: Nat, xs: List<&2, List<&2, F64>>) -> List<&2, List<&2, F64>>:
  match n:
    case 0n: []
    case 1n+(+m):
      match xs:
        case []: []
        case +x <> +t: x <> take_l(m, t)

def tr_ts(+t: K.TR) -> List<&2, K.T10>:
  K.TR{ok, +tm, w} = t
  K.TM{+ts, ps, nn, nb, nf, dv, nl} = tm
  ts

def fd_ws(+ts: List<&2, K.T10>, +ws: WS, +nb: Nat, +k: Nat) -> String:
  WS{on, +ps, +xs, h} = ws
  +z = B.tb_of(F64, [0.0f64], 0.0f64)
  fd_s(ts, ps, tbs_of(take_l(k, drop_l(nb, xs))), False{}, B.tb_of(SG, [sg_z()], sg_z()), z, z)

def lv_nb(+l: LV) -> Nat:
  LV{ok, nn, ne, nc, nh, +rig, it, hz, w, res, orph} = l
  Nat.sub(rig, 6n)

def fd_modes(on: Bool, +ts: List<&2, K.T10>, +l: LV, +k: Nat) -> String:
  match on:
    case False{}: ""
    case True{}: fd_ws(ts, lv_w(l), lv_nb(l), k)

def modes_t(+ta: K.TR, +tb: K.TR, +tc: K.TR, +h: F64, +e: F64, +nu: F64, +rho: F64, +c: CL, +k: Nat, +w: F64, +oa: Bool, +ob: Bool, ok: Bool, +fld: Bool) -> String:
  match ok:
    case True{}:
      +a = lv_tr(ta, e, nu, rho, c, k, w, ws_none(), h)
      +b = lv_tr(tb, e, nu, rho, c, k, w, lv_w(a), F64.div(h, cbrt2()))
      +d = lv_tr(tc, e, nu, rho, c, k, w, lv_w(b), F64.div(F64.div(h, cbrt2()), cbrt2()))
      modes3(a, b, d, h, w) ++ fd_modes(Bool.and(fld, Bool.and(lv_ok(a), Bool.and(lv_ok(b), lv_ok(d)))), tr_ts(tc), d, k)
    case False{}: mesh_ref(bad_h(oa, ob, h), bad_w(oa, ob, ta, tb, tc))

def modes_s(+fs: List<&2, SO.Fd>, +h: F64, +e: F64, +nu: F64, +rho: F64, +c: CL, +k: Nat, +w: F64, +fld: Bool) -> String:
  +ta = K.tm_of(fs, h)
  +tb = K.tm_of(fs, F64.div(h, cbrt2()))
  +tc = K.tm_of(fs, F64.div(F64.div(h, cbrt2()), cbrt2()))
  +oa = tr_ok(ta)
  +ob = tr_ok(tb)
  modes_t(ta, tb, tc, h, e, nu, rho, c, k, w, oa, ob, Bool.and(oa, Bool.and(ob, tr_ok(tc))), fld)
