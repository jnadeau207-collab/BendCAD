import Base
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c04/types.bend as Ty
import ../base/par.bend as B
import ../c06/build.bend as BD
import ./edge.bend as ED
import ./rim.bend as RM
import ../k1/gb.bend as GB
import ../k1/sf.bend as KS
import ../c08/bool.bend as B8

type Rp is Data:
  Rp{ ei: Nat, hc: Nat, fwd: Bool, va: Nat, p: RM.Pi, v: V.Point, t: V.Point, l: V.Dir, d: V.Dir }

type Sz is Data:
  Sz{ n: Nat, nv: Nat, ne: Nat, nc: Nat, nl: Nat, nf: Nat }

type Tl is Data:
  Tl{ on: Bool, w: V.Vec2, rad: F64, o: V.Point, k: F64 }

type Ct is Data:
  Ct{ f: ED.EFr, z: F64, h: F64, tl: Tl, cvx: Bool, fl: Bool, sz: Sz, rp: B.Tb<&2, Rp>, at: B.Tb<&2, Nat>, vt: B.Tb<&2, V.Point> }

type Es is Data:
  Es{ ok: Bool, n: Nat, es: List<&2, Ty.Edge> }

type Lb is Data:
  Lb{ ok: Bool, bt: BD.Bt, ft: List<&2, U64>, et: List<&2, U64> }

def md(+k: Nat, +n: Nat) -> Nat:
  Bool.pick(Nat, Nat.is_eq(k, n), 0n, k)

def ps_v(p: Rp) -> V.Point:
  Rp{ei, hc, fwd, va, p1, +v, t, l, d} = p
  v

def ps_t(p: Rp) -> V.Point:
  Rp{ei, hc, fwd, va, p1, v, +t, l, d} = p
  t

def ps_va(p: Rp) -> Nat:
  Rp{ei, hc, fwd, +va, p1, v, t, l, d} = p
  va

def ps_hc(p: Rp) -> Nat:
  Rp{ei, +hc, fwd, va, p1, v, t, l, d} = p
  hc

def ps_ei(p: Rp) -> Nat:
  Rp{+ei, hc, fwd, va, p1, v, t, l, d} = p
  ei

def ps_fwd(p: Rp) -> Bool:
  Rp{ei, hc, +fwd, va, p1, v, t, l, d} = p
  fwd

def ps_p(p: Rp) -> RM.Pi:
  Rp{ei, hc, fwd, va, +q, v, t, l, d} = p
  q

def rp0() -> Rp:
  +o = {V.Pt{0.0f64, 0.0f64, 0.0f64} : V.Point}
  +d = {V.Dr{0.0f64, 0.0f64, 0.0f64} : V.Dir}
  Rp{0n, 0n, True{}, 0n, RM.pi0(), o, o, d, d}

def rp_mk(+e: Ty.Edge, +ei: Nat, +hc: Nat, +fwd: Bool, +p: RM.Pi, +f: ED.EFr, +z: F64, +tv: B.Tb<&2, Ty.Vertex>) -> Rp:
  +hv = Bool.pick(Ty.HVertex, fwd, Ty.ed_v0(e), Ty.ed_v1(e))
  +v = ED.vx_at(tv, hv)
  +d = RM.pi_da(p)
  +l = RM.lift(f, V.V2{F64.neg(V.v2_y(d)), V.v2_x(d)})
  Rp{ei, hc, fwd, Ty.hv_idx(hv), p, v, ED.pmove(v, z, l), l, RM.lift(f, d)}

def rps(hs: List<&2, Ty.HCoedge>, +x: RM.Cx, +f: ED.EFr, +fi: Nat, +z: F64) -> List<&2, Rp>:
  match hs:
    case []: []
    case +h <> +t:
      RM.Cx{tf, tl, +tc, +te, +tv, adj} = x
      +ce = B.tb_get(Ty.Coedge, tc, U32.from_nat(Ty.hc_idx(h)))
      +ei = Ty.he_idx(Ty.ce_edge(ce))
      rp_mk(B.tb_get(Ty.Edge, te, U32.from_nat(ei)), ei, Ty.hc_idx(h), Ty.ce_fwd(ce), RM.pi_of(x, h, f, fi), f, z, tv) <> rps(t, x, f, fi, z)

def ln_ek(+a: V.Point, +b: V.Point) -> Ty.EdgeKind:
  Ty.EK_curve{G.GV_ln{G.Ln{a, ED.vsub(b, a)}}, G.Dom{0.0f64, 1.0f64}}

def about(+c: V.Point, +k: F64, +p: V.Point) -> V.Point:
  ED.pmove(c, k, ED.vsub(p, c))

def inset(k: Ty.EdgeKind, +a: V.Point, +b: V.Point, +c: V.Point, +r: F64, +q: F64) -> Ty.EdgeKind:
  match k:
    case Ty.EK_curve{G.GV_cc{G.Cc{o, +u, +v, w}}, +d}: Ty.EK_curve{G.GV_cc{G.Cc{c, u, v, q}}, d}
    case Ty.EK_curve{G.GV_rq{G.Rq{+p0, +p1, +p2, +w0, +w1, +w2}}, +d}: Ty.EK_curve{G.GV_rq{G.Rq{a, about(c, F64.div(q, r), p1), b, w0, w1, w2}}, d}
    case _: ln_ek(a, b)

def lifted(k: Ty.EdgeKind, +a: V.Point, +b: V.Point, +h: F64, +n: V.Dir) -> Ty.EdgeKind:
  match k:
    case Ty.EK_curve{G.GV_cc{G.Cc{+o, +u, +v, +w}}, +d}: Ty.EK_curve{G.GV_cc{G.Cc{ED.pmove(o, h, n), u, v, w}}, d}
    case Ty.EK_curve{G.GV_rq{G.Rq{p0, +p1, p2, +w0, +w1, +w2}}, +d}: Ty.EK_curve{G.GV_rq{G.Rq{a, ED.pmove(p1, h, n), b, w0, w1, w2}}, d}
    case _: ln_ek(a, b)

def hub(+c: V.Vec2) -> V.Vec2:
  Bool.pick(V.Vec2, F64.is_le(RM.len2(c), 1.0e-10f64), V.V2{0.0f64, 0.0f64}, c)

def arc_c(+c: Ct, +p: RM.Pi) -> V.Point:
  Ct{+f, z, h, tl, cvx, fl, sz, rp, at, vt} = c
  RM.spot(f, hub(RM.pi_c(p)), 0.0f64)

def arc_q(+c: Ct, +p: RM.Pi) -> F64:
  Ct{f, +z, h, tl, cvx, fl, sz, rp, at, vt} = c
  Bool.pick(F64, RM.pi_ccw(p), F64.sub(RM.pi_r(p), z), F64.add(RM.pi_r(p), z))

def is_ln(+k: Ty.EdgeKind) -> Bool:
  U64.is_eq(ED.ed_kind_code(k), 0u64)

def vt_at(+c: Ct, +i: Nat) -> V.Point:
  Ct{f, z, h, tl, cvx, fl, sz, rp, at, +vt} = c
  B.tb_get(V.Point, vt, U32.from_nat(i))

def slid(tl: Tl, +h: F64, +n: V.Dir, +p: V.Point) -> V.Point:
  Tl{on, w, rad, +o, +k} = tl
  match on:
    case False{}: ED.pmove(p, h, n)
    case True{}: ED.pmove(about(o, k, p), h, n)

def unslid(tl: Tl, +h: F64, +n: V.Dir, +p: V.Point) -> V.Point:
  Tl{on, w, rad, +o, +k} = tl
  match on:
    case False{}: ED.pmove(p, F64.neg(h), n)
    case True{}: about(o, F64.div(1.0f64, k), ED.pmove(p, F64.neg(h), n))

def shrunk(tl: Tl, +k0: Ty.EdgeKind) -> Ty.EdgeKind:
  Tl{on, w, rad, +o, +k} = tl
  match on:
    case False{}: k0
    case True{}:
      match k0:
        case Ty.EK_curve{G.GV_cc{G.Cc{+c, +u, +v, +r}}, +d}: Ty.EK_curve{G.GV_cc{G.Cc{c, u, v, F64.mul(k, r)}}, d}
        case Ty.EK_curve{G.GV_rq{G.Rq{+p0, +p1, +p2, +w0, +w1, +w2}}, +d}: Ty.EK_curve{G.GV_rq{G.Rq{p0, about(o, k, p1), p2, w0, w1, w2}}, d}
        case +e: e

def tl_on(tl: Tl) -> Bool:
  Tl{+on, w, rad, o, k} = tl
  on

def tl_w(tl: Tl) -> V.Vec2:
  Tl{on, +w, rad, o, k} = tl
  w

def tl_rad(tl: Tl) -> F64:
  Tl{on, w, +rad, o, k} = tl
  rad

def way(+on: Bool, +o: V.Dir, +n: V.Dir, +a: V.Point, +b: V.Point, +na: V.Point, +nb: V.Point) -> V.Dir:
  Bool.pick(V.Dir, on, Bool.pick(V.Dir, F64.is_lt(ED.dlen(ED.vsub(na, a)), ED.dlen(ED.vsub(nb, b))), ED.dunit(ED.vsub(nb, b)), ED.dunit(ED.vsub(na, a))), n)

def post(+on: Bool, +k: Ty.EdgeKind, +a: V.Point, +b: V.Point, +na: V.Point, +nb: V.Point, +n0: V.Dir) -> Bool:
  +o = ED.vsub(b, a)
  +w = ED.vsub(nb, na)
  +n = way(on, o, n0, a, b, na, nb)
  Bool.and(is_ln(k), Bool.and(F64.is_le(ED.dlen(ED.dcross(o, n)), F64.mul(1.0e-9f64, ED.dlen(o))), F64.is_lt(F64.mul(1.0e-6f64, ED.dlen(o)), F64.div(ED.ddot(w, o), F64.max(ED.dlen(o), 1.0e-300f64)))))

def ed_new(on: U64, +e: Ty.Edge, +c: Ct) -> Es:
  match on:
    case 0u64: Es{True{}, 0n, [e]}
    case +w:
      Ty.Ed{+g, +a, +b, +k} = e
      Ct{+f, z, +h, +tl, cvx, fl, sz, rp, at, +vt} = c
      +na = vt_at(c, Ty.hv_idx(a))
      +nb = vt_at(c, Ty.hv_idx(b))
      +n = ED.efr_n(f)
      +ring = U64.is_eq(w, 2u64)
      +up = Bool.not(ring)
      +oa = Bool.pick(V.Point, ring, na, Bool.pick(V.Point, U64.is_eq(w, 3u64), unslid(tl, h, n, na), na))
      +ob = Bool.pick(V.Point, ring, nb, Bool.pick(V.Point, U64.is_eq(w, 4u64), unslid(tl, h, n, nb), nb))
      Es{Bool.or(ring, Bool.and(Bool.not(U64.is_eq(w, 5u64)), post(tl_on(tl), k, oa, ob, na, nb, n))), Bool.pick(Nat, up, 1n, 0n),
        [Ty.Ed{g, a, b, Bool.pick(Ty.EdgeKind, ring, lifted(shrunk(tl, k), na, nb, h, n), ln_ek(na, nb))}]}

def es_join(a: Es, b: Es) -> Es:
  Es{ok, n, es} = a
  Es{ok2, m, fs} = b
  Es{Bool.and(ok, ok2), Nat.add(n, m), List.append(&2, Ty.Edge, es, fs)}

def at_of(+c: Ct, +h: Ty.HVertex) -> Bool:
  Ct{f, z, h1, tl, cvx, fl, sz, rp, +at, vt} = c
  Nat.is_lt(0n, B.tb_get(Nat, at, U32.from_nat(Ty.hv_idx(h))))

def ed_code(+ring: Bool, +a: Bool, +b: Bool) -> U64:
  Bool.pick(U64, ring, 2u64, Bool.pick(U64, Bool.and(a, b), 5u64, Bool.pick(U64, a, 3u64, Bool.pick(U64, b, 4u64, 0u64))))

def es_go(es: List<&2, Ty.Edge>, +i: Nat, +c: Ct, +on: B.Tb<&2, Bool>) -> Es:
  match es:
    case []: Es{True{}, 0n, []}
    case +e <> +t:
      es_join(ed_new(ed_code(B.tb_get(Bool, on, U32.from_nat(i)), at_of(c, Ty.ed_v0(e)), at_of(c, Ty.ed_v1(e))), e, c), es_go(t, Nat.add(i, 1n), c, on))

def flags(n: Nat, +hit: List<&2, Nat>, +i: Nat, +val: Nat) -> List<&2, Nat>:
  match n:
    case 0n: []
    case 1n+(+m):
      match hit:
        case []: 0n <> flags(m, [], Nat.add(i, 1n), val)
        case +h <> +t:
          +on = Nat.is_eq(h, i)
          Bool.pick(Nat, on, 1n, 0n) <> flags(m, Bool.pick(List<&2, Nat>, on, t, h <> t), Nat.add(i, 1n), val)

def put(xs: List<&2, Nat>, +x: Nat) -> List<&2, Nat>:
  match xs:
    case []: [x]
    case +h <> +t: Bool.pick(List<&2, Nat>, Nat.is_eq(x, h), h <> t, Bool.pick(List<&2, Nat>, Nat.is_lt(x, h), x <> h <> t, h <> put(t, x)))

def sorted(xs: List<&2, Nat>, +acc: List<&2, Nat>) -> List<&2, Nat>:
  match xs:
    case []: acc
    case +h <> +t: sorted(t, put(acc, h))

def eis(rs: List<&2, Rp>) -> List<&2, Nat>:
  match rs:
    case []: []
    case +h <> +t: ps_ei(h) <> eis(t)

def vas(rs: List<&2, Rp>) -> List<&2, Nat>:
  match rs:
    case []: []
    case +h <> +t: ps_va(h) <> vas(t)

def hcs(rs: List<&2, Rp>) -> List<&2, Nat>:
  match rs:
    case []: []
    case +h <> +t: ps_hc(h) <> hcs(t)

def on_b(xs: List<&2, Nat>) -> List<&2, Bool>:
  match xs:
    case []: []
    case +h <> +t: Nat.is_lt(0n, h) <> on_b(t)

def vs_moved(vs: List<&2, Ty.Vertex>, fs: List<&2, Nat>, +tl: Tl, +h: F64, +n: V.Dir) -> List<&2, Ty.Vertex>:
  match vs:
    case []: []
    case Ty.Vx{+g, +p} <> +t:
      match fs:
        case []: Ty.Vx{g, p} <> t
        case +k <> +u: Ty.Vx{g, Bool.pick(V.Point, Nat.is_eq(k, 0n), p, slid(tl, h, n, p))} <> vs_moved(t, u, tl, h, n)

def vs_pts(vs: List<&2, Ty.Vertex>) -> List<&2, V.Point>:
  match vs:
    case []: []
    case Ty.Vx{g, +p} <> +t: p <> vs_pts(t)

def vs_top(rs: List<&2, Rp>) -> List<&2, Ty.Vertex>:
  match rs:
    case []: []
    case +h <> +t: Ty.Vx{0u64, ps_t(h)} <> vs_top(t)

def rp_at(+c: Ct, +k: Nat) -> Rp:
  Ct{f, z, h, tl, cvx, fl, +sz, +rp, at, vt} = c
  Sz{+n, nv, ne, nc, nl, nf} = sz
  B.tb_get(Rp, rp, U32.from_nat(md(k, n)))

def t_ek(+c: Ct, +r: Rp, +k: Ty.EdgeKind, +b: V.Point) -> Ty.EdgeKind:
  Rp{ei, hc, +fwd, va, +p, v, +t, l, d} = r
  inset(k, Bool.pick(V.Point, fwd, t, b), Bool.pick(V.Point, fwd, b, t), arc_c(c, p), RM.pi_r(p), arc_q(c, p))

def c_ek(fl: Bool, +wx: F64, +w: V.Point, +v: V.Point, +t: V.Point) -> Ty.EdgeKind:
  match fl:
    case True{}: Ty.EK_curve{G.GV_rq{G.Rq{w, v, t, 1.0f64, F64.sqrt(F64.mul(0.5f64, F64.sub(1.0f64, wx))), 1.0f64}}, G.Dom{0.0f64, 1.0f64}}
    case False{}: ln_ek(w, t)

def hv(+i: Nat) -> Ty.HVertex:
  Ty.HV{i, 0u64}

def es_top(rs: List<&2, Rp>, +k: Nat, +c: Ct, +te: B.Tb<&2, Ty.Edge>) -> List<&2, Ty.Edge>:
  match rs:
    case []: []
    case +r <> +u:
      Ct{f, z, h, +tl, cvx, +fl, +sz, rp, at, vt} = c
      Sz{+n, +nv, ne, nc, nl, nf} = sz
      +q = md(Nat.add(k, 1n), n)
      +a = Nat.add(nv, k)
      +b = Nat.add(nv, q)
      +fwd = ps_fwd(r)
      Ty.Ed{0u64, hv(Bool.pick(Nat, fwd, a, b)), hv(Bool.pick(Nat, fwd, b, a)), t_ek(c, r, Ty.ed_kind(B.tb_get(Ty.Edge, te, U32.from_nat(ps_ei(r)))), ps_t(rp_at(c, q)))}
        <> Ty.Ed{0u64, hv(ps_va(r)), hv(a), c_ek(fl, V.v2_x(tl_w(tl)), vt_at(c, ps_va(r)), ps_v(r), ps_t(r))} <> es_top(u, Nat.add(k, 1n), c, te)

def ce(+e: Nat, +fwd: Bool) -> Ty.Coedge:
  Ty.Ce{0u64, Ty.HE{e, 0u64}, fwd, G.GV_f{0.0f64}}

def ces_new(rs: List<&2, Rp>, +k: Nat, +ne: Nat, +n: Nat) -> List<&2, Ty.Coedge>:
  match rs:
    case []: []
    case +r <> +u:
      +e = Nat.add(ne, Nat.mul(2n, k))
      +q = Nat.add(ne, Nat.mul(2n, md(Nat.add(k, 1n), n)))
      ce(e, ps_fwd(r)) <> ce(e, Bool.not(ps_fwd(r))) <> ce(Nat.add(e, 1n), False{}) <> ce(Nat.add(q, 1n), True{}) <> ces_new(u, Nat.add(k, 1n), ne, n)

def hc(+i: Nat) -> Ty.HCoedge:
  Ty.HC{i, 0u64}

def lps_new(rs: List<&2, Rp>, +k: Nat, +nc: Nat) -> List<&2, Ty.Loop>:
  match rs:
    case []: []
    case +r <> +u:
      +b = Nat.add(nc, Nat.mul(4n, k))
      Ty.Lp{0u64, [hc(Nat.add(b, 1n)), hc(Nat.add(b, 2n)), hc(ps_hc(r)), hc(Nat.add(b, 3n))], Ty.LK_outer{}} <> lps_new(u, Nat.add(k, 1n), nc)

def tops(rs: List<&2, Rp>, +k: Nat, +nc: Nat) -> List<&2, Ty.HCoedge>:
  match rs:
    case []: []
    case r <> +u: hc(Nat.add(nc, Nat.mul(4n, k))) <> tops(u, Nat.add(k, 1n), nc)

def lps_swap(ls: List<&2, Ty.Loop>, +i: Nat, +at: Nat, +hs: List<&2, Ty.HCoedge>) -> List<&2, Ty.Loop>:
  match ls:
    case []: []
    case Ty.Lp{+g, +cs, +k} <> +t: Ty.Lp{g, Bool.pick(List<&2, Ty.HCoedge>, Nat.is_eq(i, at), hs, cs), k} <> lps_swap(t, Nat.add(i, 1n), at, hs)

def surf_ln(fl: Bool, +o: V.Point, +w: V.Point, +l: V.Dir, +d: V.Dir, +n: V.Dir, +z: F64) -> G.GVal:
  match fl:
    case True{}: G.GV_cy{G.Cy{o, d, z}}
    case False{}: G.GV_pl{G.Pl{w, d, ED.dunit(ED.dcross(ED.dadd(n, ED.dneg(l)), d))}}

def cone_ar(+o: V.Point, +n: V.Dir, +q: F64, +m: F64) -> G.GVal:
  G.GV_co{G.Co{ED.pmove(o, F64.neg(F64.div(q, m)), n), ED.dsc(RM.sg(F64.is_lt(0.0f64, m)), n), F64.abs(m)}}

def surf_ar(fl: Bool, +tl: Tl, +o: V.Point, +h: F64, +n: V.Dir, +q: F64, +s: F64, +ccw: Bool) -> G.GVal:
  match fl:
    case True{}: G.GV_to{G.To{ED.pmove(o, F64.mul(RM.sg(F64.is_lt(0.0f64, h)), tl_rad(tl)), n), n, q, tl_rad(tl)}}
    case False{}: cone_ar(o, n, q, F64.div(F64.mul(RM.sg(ccw), F64.mul(s, F64.sub(1.0f64, V.v2_x(tl_w(tl))))), h))

def surf_of(turn: Bool, +c: Ct, +r: Rp) -> G.GVal:
  match turn:
    case False{}:
      Ct{+f, +z, +h, tl, cvx, +fl, sz, rp, at, vt} = c
      Rp{ei, hc1, fwd, va, p, +v, t, +l, +d} = r
      surf_ln(fl, ED.pmove(ED.pmove(v, z, l), h, ED.efr_n(f)), ED.pmove(v, h, ED.efr_n(f)), l, d, ED.efr_n(f), z)
    case True{}:
      Ct{+f, +z, +h, +tl, cvx, +fl, sz, rp, at, vt} = c
      surf_ar(fl, tl, arc_c(c, ps_p(r)), h, ED.efr_n(f), arc_q(c, ps_p(r)), z, RM.pi_ccw(ps_p(r)))

def side(+c: Ct, +p: RM.Pi) -> Bool:
  Ct{f, z, h, tl, +cvx, +fl, sz, rp, at, vt} = c
  Bool.pick(Bool, fl, cvx, Bool.or(Bool.not(RM.pi_turn(p)), RM.pi_ccw(p)))

def fas_new(rs: List<&2, Rp>, +k: Nat, +nl: Nat, +c: Ct) -> List<&2, Ty.Face>:
  match rs:
    case []: []
    case +r <> +u: Ty.Fa{0u64, surf_of(RM.pi_turn(ps_p(r)), c, r), [Ty.HL{Nat.add(nl, k), 0u64}], side(c, ps_p(r)), 0.0f64, 0.0f64} <> fas_new(u, Nat.add(k, 1n), nl, c)

def fns_new(rs: List<&2, Rp>, +k: Nat, +nd: U64) -> List<&2, BD.Fn>:
  match rs:
    case []: []
    case r <> +u: BD.Fn{nd, 0n, 2u64, k, 0n} <> fns_new(u, Nat.add(k, 1n), nd)

def hfs(rs: List<&2, Rp>, +k: Nat) -> List<&2, Ty.HFace>:
  match rs:
    case []: []
    case r <> +u: Ty.HF{k, 0u64} <> hfs(u, Nat.add(k, 1n))

def has_f(hs: List<&2, Ty.HFace>, hit: Bool, +fi: Nat) -> Bool:
  match hs:
    case []: hit
    case +h <> +t:
      Ty.HF{+i, g} = h
      has_f(t, Bool.or(hit, Nat.is_eq(i, fi)), fi)

def shs_new(ss: List<&2, Ty.Shell>, +fi: Nat, +hs: List<&2, Ty.HFace>) -> List<&2, Ty.Shell>:
  match ss:
    case []: []
    case Ty.Sh{+g, +fs, +k} <> +t: Ty.Sh{g, Bool.pick(List<&2, Ty.HFace>, has_f(fs, False{}, fi), List.append(&2, Ty.HFace, fs, hs), fs), k} <> shs_new(t, fi, hs)

def es_ok(e: Es, +n: Nat) -> Bool:
  Es{ok, m, es} = e
  Bool.and(ok, Nat.is_le(m, n))

def es_l(e: Es) -> List<&2, Ty.Edge>:
  Es{ok, m, es} = e
  es

def upright(rs: List<&2, Rp>, ok: Bool, +q: V.Vec2, +c: V.Vec2, +on: Bool) -> Bool:
  match rs:
    case []: ok
    case +r <> +t:
      +p = ps_p(r)
      upright(t, Bool.and(ok, Bool.and(Bool.and(RM.pi_ok(p), Bool.or(Bool.not(on), Bool.and(RM.pi_turn(p), RM.near2(RM.pi_c(p), c, 1.0e-9f64)))), Bool.and(RM.near2(RM.pi_wa(p), q, 1.0e-9f64), RM.near2(RM.pi_wb(p), q, 1.0e-9f64)))), q, c, on)

def pt_at(+tv: B.Tb<&2, Ty.Vertex>, +h: Ty.HVertex) -> V.Point:
  ED.vx_at(tv, h)

def trim_ce(+c: Ty.Coedge, +g: G.GVal, +s: KS.SF, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>) -> Ty.Coedge:
  Ty.Ce{+u, +e, +fwd, t} = c
  +ed = B.tb_get(Ty.Edge, te, U32.from_nat(Ty.he_idx(e)))
  Ty.Ce{u, e, fwd, GB.trim_of(g, s, pt_at(tv, Ty.ed_v0(ed)), pt_at(tv, Ty.ed_v1(ed)))}

def trim_hs(hs: List<&2, Ty.HCoedge>, +tc: B.Tb<&2, Ty.Coedge>, +g: G.GVal, +s: KS.SF, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>) -> B.Tb<&2, Ty.Coedge>:
  match hs:
    case []: tc
    case +h <> +t:
      +i = U32.from_nat(Ty.hc_idx(h))
      trim_hs(t, B.tb_set(Ty.Coedge, tc, i, trim_ce(B.tb_get(Ty.Coedge, tc, i), g, s, te, tv)), g, s, te, tv)

def trim_ls(ls: List<&2, Ty.HLoop>, +tc: B.Tb<&2, Ty.Coedge>, +tl: B.Tb<&2, Ty.Loop>, +g: G.GVal, +s: KS.SF, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>) -> B.Tb<&2, Ty.Coedge>:
  match ls:
    case []: tc
    case +h <> +t: trim_ls(t, trim_hs(Ty.lp_ces(B.tb_get(Ty.Loop, tl, U32.from_nat(Ty.hlp_idx(h)))), tc, g, s, te, tv), tl, g, s, te, tv)

def trim_fs(fs: List<&2, Ty.Face>, +tc: B.Tb<&2, Ty.Coedge>, +tl: B.Tb<&2, Ty.Loop>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>) -> B.Tb<&2, Ty.Coedge>:
  match fs:
    case []: tc
    case +h <> +t:
      +g = Ty.fa_surf(h)
      trim_fs(t, trim_ls(Ty.fa_loops(h), tc, tl, g, KS.sf_of(g), te, tv), tl, te, tv)

def upto(n: Nat, xs: List<&2, Ty.Coedge>) -> List<&2, Ty.Coedge>:
  match n:
    case 0n: []
    case 1n+(+m):
      match xs:
        case []: []
        case +h <> +t: h <> upto(m, t)

def trimmed(x: RM.Cx, +b: Ty.Brep) -> Ty.Brep:
  RM.Cx{tf, +tl, +tc, +te, +tv, adj} = x
  Ty.Br{Ty.brep_vs(b), Ty.brep_es(b), upto(List.length(&2, Ty.Coedge, Ty.brep_ces(b)), B.tb_list(Ty.Coedge, trim_fs(Ty.brep_fas(b), tc, tl, te, tv))), Ty.brep_lps(b), Ty.brep_fas(b), Ty.brep_shs(b), Ty.brep_sos(b),
    Ty.brep_top(b), Ty.brep_stamp(b)}

def seal(+b: Ty.Brep) -> Ty.Brep:
  B8.xf_sl(B8.restamp(trimmed(RM.cx_of(b), b)))

def shift_at(+p: RM.Pi, +s: F64, +z: F64) -> V.Vec2:
  +q = RM.pi_at(p, s)
  +d = Bool.pick(V.Vec2, RM.pi_turn(p), RM.round_dir(q, RM.pi_c(p), RM.pi_ccw(p)), RM.pi_da(p))
  RM.add2(q, z, V.V2{F64.neg(V.v2_y(d)), V.v2_x(d)})

def run_len(+p: RM.Pi, +z: F64) -> F64:
  Bool.pick(F64, RM.pi_turn(p), F64.mul(F64.abs(RM.arc_turn(p)), F64.add(RM.pi_r(p), z)), RM.len2(RM.sub2(RM.pi_b(p), RM.pi_a(p))))

type Iv is Data:
  Iv{ s: F64, h: F64 }

def far_step(+t: List<&2, Iv>, +s: F64, +h: F64, +held: Bool) -> List<&2, Iv>:
  +k = F64.mul(0.5f64, h)
  Bool.pick(List<&2, Iv>, held, t, Iv{F64.sub(s, k), k} <> Iv{F64.add(s, k), k} <> t)

def far_off(fuel: Nat, bad: Bool, todo: List<&2, Iv>, +p: RM.Pi, +o: RM.Pi, +len: F64, +z: F64) -> Bool:
  match fuel:
    case 0n: False{}
    case 1n+(+m):
      match bad:
        case True{}: False{}
        case False{}:
          match todo:
            case []: True{}
            case Iv{+s, +h} <> +t:
              +d = RM.pi_far(o, shift_at(p, s, z))
              far_off(m, F64.is_le(d, z), far_step(t, s, h, F64.is_lt(z, F64.sub(F64.mul(0.999999f64, d), F64.mul(h, len)))), p, o, len, z)

def same_ring(+p: RM.Pi, +o: RM.Pi) -> Bool:
  Bool.and(Bool.and(RM.pi_turn(p), RM.pi_turn(o)), Bool.and(RM.near2(RM.pi_c(p), RM.pi_c(o), 1.0e-9f64), F64.is_le(F64.abs(F64.sub(RM.pi_r(p), RM.pi_r(o))), 1.0e-9f64)))

def bend_ok(+p: RM.Pi, +o: RM.Pi) -> Bool:
  Bool.or(same_ring(p, o), F64.is_lt(F64.add(F64.abs(RM.arc_turn(p)), F64.abs(RM.arc_turn(o))), 3.0f64))

def roomy(+p: RM.Pi, +z: F64) -> Bool:
  Bool.or(Bool.not(Bool.and(RM.pi_turn(p), RM.pi_ccw(p))), F64.is_lt(F64.mul(1.000001f64, z), RM.pi_r(p)))

def pair_ok(near: Bool, +p: RM.Pi, +o: RM.Pi, +z: F64) -> Bool:
  match near:
    case True{}: bend_ok(p, o)
    case False{}: far_off(20000n, False{}, [Iv{0.5f64, 0.5f64}], p, o, run_len(p, z), z)

def row_ok(rs: List<&2, Rp>, ok: Bool, +j: Nat, +i: Nat, +n: Nat, +p: RM.Pi, +z: F64) -> Bool:
  match rs:
    case []: ok
    case +o <> +t:
      match ok:
        case False{}: False{}
        case True{}:
          +next = Bool.or(Nat.is_eq(j, md(Nat.add(i, 1n), n)), Nat.is_eq(i, md(Nat.add(j, 1n), n)))
          row_ok(t, Bool.or(Nat.is_eq(i, j), pair_ok(next, p, ps_p(o), z)), Nat.add(j, 1n), i, n, p, z)

def rows_ok(rs: List<&2, Rp>, ok: Bool, +i: Nat, +all: List<&2, Rp>, +n: Nat, +z: F64) -> Bool:
  match rs:
    case []: ok
    case +p <> +t:
      match ok:
        case False{}: False{}
        case True{}: rows_ok(t, Bool.and(roomy(ps_p(p), z), row_ok(all, True{}, 0n, i, n, ps_p(p), z)), Nat.add(i, 1n), all, n, z)

def lone(+br: Ty.Brep, +ws: List<&2, Nat>, +x: RM.Cx, ok: Bool) -> Bool:
  match ws:
    case []: ok
    case +h <> +t: lone(br, t, x, Bool.and(ok, Nat.is_eq(List.length(&2, Ty.HLoop, Ty.fa_loops(RM.face_at(x, h))), 1n)))

def walls_of(rs: List<&2, Rp>, +x: RM.Cx, +fi: Nat) -> List<&2, Nat>:
  match rs:
    case []: []
    case +r <> +t:
      RM.Cx{tf, tl, tc, te, tv, +adj} = x
      RM.ef_other(B.tb_get(ED.EF2, adj, U32.from_nat(ps_ei(r))), fi) <> walls_of(t, x, fi)

def coned(rs: List<&2, Rp>, ok: Bool, +k: F64, +z: F64) -> Bool:
  match rs:
    case []: Bool.and(ok, F64.is_lt(1.0e-6f64, k))
    case +p <> +t: coned(t, Bool.and(ok, roomy(ps_p(p), z)), k, z)

def tl_k(tl: Tl) -> F64:
  Tl{on, w, rad, o, +k} = tl
  k

def room(on: Bool, +tl: Tl, +rs: List<&2, Rp>, +n: Nat, +z: F64) -> Bool:
  match on:
    case False{}: rows_ok(rs, True{}, 0n, rs, n, z)
    case True{}: coned(rs, True{}, tl_k(tl), z)

def tag_fs(fs: List<&2, Ty.HFace>, +tb: B.Tb<&2, Nat>, +nf: Nat) -> List<&2, U64>:
  match fs:
    case []: []
    case Ty.HF{+i, g} <> +t:
      Bool.pick(U64, Nat.is_lt(i, nf), Bool.pick(U64, Nat.is_eq(B.tb_get(Nat, tb, U32.from_nat(i)), 0n), 1u64, 3u64), 2u64) <> tag_fs(t, tb, nf)

def tag_shs(ss: List<&2, Ty.Shell>, +tb: B.Tb<&2, Nat>, +nf: Nat) -> List<&2, U64>:
  match ss:
    case []: []
    case Ty.Sh{g, +fs, k} <> +t: List.append(&2, U64, tag_fs(fs, tb, nf), tag_shs(t, tb, nf))

def tag_es(es: List<&2, Ty.Edge>, +i: Nat, +ne: Nat, +on: B.Tb<&2, Bool>, +at: B.Tb<&2, Nat>) -> List<&2, U64>:
  match es:
    case []: []
    case +e <> +t:
      +post = Bool.or(Nat.is_lt(0n, B.tb_get(Nat, at, U32.from_nat(Ty.hv_idx(Ty.ed_v0(e))))), Nat.is_lt(0n, B.tb_get(Nat, at, U32.from_nat(Ty.hv_idx(Ty.ed_v1(e))))))
      Bool.pick(U64, Bool.or(Nat.is_le(ne, i), B.tb_get(Bool, on, U32.from_nat(i))), 2u64, Bool.pick(U64, post, 3u64, 1u64)) <> tag_es(t, Nat.add(i, 1n), ne, on, at)

def sizes(+br: Ty.Brep, +n: Nat) -> Sz:
  Sz{n, List.length(&2, Ty.Vertex, Ty.brep_vs(br)), List.length(&2, Ty.Edge, Ty.brep_es(br)), List.length(&2, Ty.Coedge, Ty.brep_ces(br)),
    List.length(&2, Ty.Loop, Ty.brep_lps(br)), List.length(&2, Ty.Face, Ty.brep_fas(br))}

def tags_go(on: Bool, +fts: List<&2, U64>, +ets: List<&2, U64>, +ok: Bool, +bt: BD.Bt) -> Lb:
  match on:
    case True{}: Lb{ok, bt, fts, ets}
    case False{}: Lb{ok, bt, [], []}

def tagged(+ok: Bool, +bt: BD.Bt, +rs: List<&2, Rp>, +ws: List<&2, Nat>, +fi: Nat, +nf: Nat, +ne: Nat, +on: B.Tb<&2, Bool>, +at: B.Tb<&2, Nat>, +sure: Bool) -> Lb:
  BD.Bt{+br, fns} = bt
  tags_go(sure, tag_shs(Ty.brep_shs(br), B.tb_of(Nat, flags(nf, sorted(fi <> ws, []), 0n, 1n), 0n), nf), tag_es(Ty.brep_es(br), 0n, ne, on, at), ok, bt)

def fuse(+br: Ty.Brep, +fns: List<&2, BD.Fn>, +fi: Nat, +li: Nat, +rs: List<&2, Rp>, +c: Ct, +vs: List<&2, Ty.Vertex>, +on: B.Tb<&2, Bool>, +up: Bool, +nd: U64, +ws: List<&2, Nat>) -> Lb:
  Ct{f, +z, h, +tl, cvx, fl, +sz, rp, +at, vt} = c
  Sz{+n, nv, +ne, +nc, +nl, +nf} = sz
  +old = es_go(Ty.brep_es(br), 0n, c, on)
  +te = B.tb_of(Ty.Edge, Ty.brep_es(br), Ty.Ed{0u64, hv(0n), hv(0n), Ty.EK_degenerate{}})
  +bt = {BD.Bt{seal(Ty.Br{List.append(&2, Ty.Vertex, vs, vs_top(rs)), List.append(&2, Ty.Edge, es_l(old), es_top(rs, 0n, c, te)),
    List.append(&2, Ty.Coedge, Ty.brep_ces(br), ces_new(rs, 0n, ne, n)), List.append(&2, Ty.Loop, lps_swap(Ty.brep_lps(br), 0n, li, tops(rs, 0n, nc)), lps_new(rs, 0n, nc)),
    List.append(&2, Ty.Face, Ty.brep_fas(br), fas_new(rs, 0n, nl, c)), shs_new(Ty.brep_shs(br), fi, hfs(rs, nf)), Ty.brep_sos(br), Ty.brep_top(br), Ty.brep_stamp(br)}),
    List.append(&2, BD.Fn, fns, fns_new(rs, 0n, nd))} : BD.Bt}
  tagged(Bool.and(up, es_ok(old, n)), bt, rs, ws, fi, nf, ne, on, at, Bool.and(lone(br, ws, RM.cx_of(br), True{}), room(tl_on(tl), tl, rs, n, z)))

def rp1(rs: List<&2, Rp>) -> RM.Pi:
  match rs:
    case []: RM.pi0()
    case +h <> t: ps_p(h)

def tilt_of(+p: RM.Pi, +cvx: Bool) -> V.Vec2:
  +w = RM.pi_wa(p)
  Bool.pick(V.Vec2, F64.is_le(F64.abs(V.v2_x(w)), 1.0e-9f64), V.V2{0.0f64, F64.neg(RM.sg(cvx))}, w)

def tl_of(+p: RM.Pi, +f: ED.EFr, +w: V.Vec2, +z: F64, +s: F64) -> Tl:
  +e = RM.sg(RM.pi_ccw(p))
  Tl{Bool.not(F64.is_eq(V.v2_x(w), 0.0f64)), w, z, RM.spot(f, hub(RM.pi_c(p)), 0.0f64), F64.sub(1.0f64, F64.div(F64.mul(e, F64.mul(s, V.v2_x(w))), RM.pi_r(p)))}

def ring_bt(+br: Ty.Brep, +fns: List<&2, BD.Fn>, +fi: Nat, +li: Nat, +rs: List<&2, Rp>, +f: ED.EFr, +cvx: Bool, +fl: Bool, +z: F64, +w: V.Vec2, +tl: Tl, +nd: U64) -> Lb:
  +h = F64.mul(V.v2_y(w), z)
  +s = sizes(br, List.length(&2, Rp, rs))
  +nv = List.length(&2, Ty.Vertex, Ty.brep_vs(br))
  +ne = List.length(&2, Ty.Edge, Ty.brep_es(br))
  +fv = flags(nv, sorted(vas(rs), []), 0n, 1n)
  +vs = vs_moved(Ty.brep_vs(br), fv, tl, h, ED.efr_n(f))
  +c = {Ct{f, z, h, tl, cvx, fl, s, B.tb_of(Rp, rs, rp0()), B.tb_of(Nat, fv, 0n), B.tb_of(V.Point, vs_pts(vs), V.Pt{0.0f64, 0.0f64, 0.0f64})} : Ct}
  fuse(br, fns, fi, li, rs, c, vs, B.tb_of(Bool, on_b(flags(ne, sorted(eis(rs), []), 0n, 1n)), False{}), upright(rs, True{}, w, RM.pi_c(rp1(rs)), tl_on(tl)), nd, walls_of(rs, RM.cx_of(br), fi))

def ring_at(+br: Ty.Brep, +fns: List<&2, BD.Fn>, +fi: Nat, +li: Nat, +hs: List<&2, Ty.HCoedge>, +x: RM.Cx, +f: ED.EFr, +cvx: Bool, +fl: Bool, +z: F64, +w: V.Vec2, +nd: U64) -> Lb:
  +s = RM.cs_len(RM.cs_of(w, z, fl))
  +rs = rps(hs, x, f, fi, s)
  ring_bt(br, fns, fi, li, rs, f, cvx, fl, s, w, tl_of(rp1(rs), f, w, z, s), nd)

def first_w(hs: List<&2, Ty.HCoedge>, +x: RM.Cx, +f: ED.EFr, +fi: Nat, +cvx: Bool) -> V.Vec2:
  match hs:
    case []: V.V2{0.0f64, F64.neg(RM.sg(cvx))}
    case +h <> t: tilt_of(RM.pi_of(x, h, f, fi), cvx)

type Lh is Data:
  Lh{ hit: Bool, li: Nat, hs: List<&2, Ty.HCoedge> }

def uses(hs: List<&2, Ty.HCoedge>, hit: Bool, +x: RM.Cx, +ei: Nat) -> Bool:
  match hs:
    case []: hit
    case +h <> +t:
      RM.Cx{tf, tl, +tc, te, tv, adj} = x
      uses(t, Bool.or(hit, Nat.is_eq(ei, Ty.he_idx(Ty.ce_edge(B.tb_get(Ty.Coedge, tc, U32.from_nat(Ty.hc_idx(h))))))), x, ei)

def loop_hs(ls: List<&2, Ty.HLoop>, +x: RM.Cx, +ei: Nat) -> Lh:
  match ls:
    case []: Lh{False{}, 0n, []}
    case +h <> +t:
      +hs = RM.cx_hs(x, h)
      Bool.pick(Lh, uses(hs, False{}, x, ei), Lh{True{}, Ty.hlp_idx(h), hs}, loop_hs(t, x, ei))

def shut_go(l: Lh, +br: Ty.Brep, +fns: List<&2, BD.Fn>, +x: RM.Cx, +fi: Nat, +f: ED.EFr, +cvx: Bool, +fl: Bool, +z: F64, +nd: U64) -> Lb:
  Lh{hit, +li, +hs} = l
  match hit:
    case False{}: Lb{False{}, BD.Bt{br, fns}, [], []}
    case True{}: ring_at(br, fns, fi, li, hs, x, f, cvx, fl, z, first_w(hs, x, f, fi, cvx), nd)

def shut_bt(+br: Ty.Brep, +fns: List<&2, BD.Fn>, +fi: Nat, +ei: Nat, +f: ED.EFr, +cvx: Bool, +fl: Bool, +z: F64, +nd: U64) -> Lb:
  +x = RM.cx_of(br)
  shut_go(loop_hs(Ty.fa_loops(RM.face_at(x, fi)), x, ei), br, fns, x, fi, f, cvx, fl, z, nd)

def hit_bt(h: RM.Hit, +br: Ty.Brep, +fns: List<&2, BD.Fn>, +f: ED.EFr, +cvx: Bool, +fl: Bool, +z: F64, +nd: U64) -> Lb:
  RM.Hit{code, +ei, +f1, +f2} = h
  +p1 = ED.efr_ok(ED.fa_out_n(RM.face_at(RM.cx_of(br), f1)))
  shut_bt(br, fns, Bool.pick(Nat, p1, f1, f2), ei, f, cvx, fl, z, nd)

def rim_bt(+br: Ty.Brep, +fns: List<&2, BD.Fn>, +n1: String, +n2: String, +f: ED.EFr, +cvx: Bool, +fl: Bool, +z: F64, +nd: U64) -> Lb:
  hit_bt(RM.hit_of(br, fns, n1, n2), br, fns, f, cvx, fl, z, nd)
