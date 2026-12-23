import Base
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c04/types.bend as Ty
import ../base/par.bend as B
import ../c06/build.bend as BD
import ../k1/sf.bend as KS
import ../k1/px.bend as PX
import ../c12/heal.bend as HL
import ./edge.bend as ED
import ./rim.bend as RM

type To is Data:
  To{ code: U64, s: G.GVal }

type Rw is Data:
  Rw{ was: KS.SF, now: KS.SF, ls: List<&2, List<&2, HL.Lk>> }

type Pr is Data:
  Pr{ was: KS.SF, now: KS.SF }

type Stp is Data:
  Stp{ x: V.Dir, qs: List<&2, V.Dir> }

type Eg is Data:
  Eg{ ok: Bool, e: Ty.Edge }

type Jo is Data:
  Jo{ a: Nat, b: Nat }

type Pull is Data:
  Pull{ o: V.Point, m: V.Dir, ang: F64 }

type Ft is Data:
  Ft{ code: U64, bt: BD.Bt }

def to_code(t: To) -> U64:
  To{+code, s} = t
  code

def to_s(t: To) -> G.GVal:
  To{code, +s} = t
  s

def pr_was(p: Pr) -> KS.SF:
  Pr{+was, now} = p
  was

def pr_now(p: Pr) -> KS.SF:
  Pr{was, +now} = p
  now

def eg_ok(e: Eg) -> Bool:
  Eg{+ok, e0} = e
  ok

def eg_e(e: Eg) -> Ty.Edge:
  Eg{ok, +e0} = e
  e0

def to_if(ok: Bool, +s: G.GVal) -> To:
  match ok:
    case True{}: To{0u64, s}
    case False{}: To{2u64, s}

def stay(ok: Bool, +s: G.GVal) -> To:
  match ok:
    case True{}: To{0u64, s}
    case False{}: To{1u64, s}

def flat_by(ok: Bool, +f: KS.SF, +g: G.GVal, +d: F64) -> To:
  match ok:
    case False{}: stay(F64.is_eq(d, 0.0f64), g)
    case True{}: To{0u64, G.GV_pl{G.Pl{KS.padd(KS.sf_o(f), d, KS.sf_a(f)), KS.sf_e1(f), KS.sf_e2(f)}}}

def slide(s: G.GVal, +g: G.GVal, +d: F64, +side: F64) -> To:
  match s:
    case G.GV_pl{w}:
      G.Pl{+o, +u, +v} = w
      To{0u64, G.GV_pl{G.Pl{KS.padd(o, d, KS.dunit(KS.cross(u, v))), u, v}}}
    case G.GV_cy{w}:
      G.Cy{+o, +a, +r} = w
      to_if(F64.is_lt(1.0e-9f64, F64.add(r, d)), G.GV_cy{G.Cy{o, a, F64.add(r, d)}})
    case G.GV_co{w}:
      G.Co{+o, +a, +k} = w
      To{0u64, G.GV_co{G.Co{KS.padd(o, F64.neg(F64.div(F64.mul(F64.mul(side, d), F64.sqrt(F64.add(1.0f64, F64.mul(k, k)))), k)), a), a, k}}}
    case G.GV_sp{w}:
      G.Sp{+c, +r} = w
      to_if(F64.is_lt(1.0e-9f64, F64.add(r, d)), G.GV_sp{G.Sp{c, F64.add(r, d)}})
    case G.GV_to{w}:
      G.To{+o, +a, +bigr, +r} = w
      +q = F64.add(r, d)
      To{Bool.pick(U64, F64.is_le(q, 1.0e-9f64), 2u64, Bool.pick(U64, Bool.or(F64.is_lt(q, bigr), F64.is_le(bigr, r)), 0u64, 1u64)), G.GV_to{G.To{o, a, bigr, q}}}
    case _: flat_by(U64.is_eq(KS.sf_kind(KS.sf_of(g)), KS.k_plane()), KS.sf_of(g), g, d)

def rise(ls: List<&2, HL.Lk>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, V.Point>, +o: V.Point, +a: V.Dir, +h: F64) -> F64:
  match ls:
    case []: h
    case +l <> +t: rise(t, te, tv, o, a, F64.add(h, KS.dot(KS.psub(HL.pt_at(tv, HL.tail(te, l)), o), a)))

def rises(ls: List<&2, List<&2, HL.Lk>>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, V.Point>, +o: V.Point, +a: V.Dir, +h: F64) -> F64:
  match ls:
    case []: h
    case +l <> +t: rises(t, te, tv, o, a, rise(l, te, tv, o, a, h))

def side_of(+f: HL.Fx, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, V.Point>) -> F64:
  +s = KS.sf_of(HL.fx_s(f))
  Bool.pick(F64, F64.is_lt(rises(HL.fx_ls(f), te, tv, KS.sf_o(s), KS.sf_a(s), 0.0f64), 0.0f64), F64.neg(1.0f64), 1.0f64)

def slides(fs: List<&2, HL.Fx>, ds: List<&2, F64>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, V.Point>) -> List<&2, To>:
  match fs:
    case []: []
    case +f <> +t:
      match ds:
        case []: []
        case +d <> +u: slide(HL.fx_s(f), HL.fx_s(f), F64.mul(RM.sg(HL.fx_same(f)), d), side_of(f, te, tv)) <> slides(t, u, te, tv)

def rows_of(fs: List<&2, HL.Fx>, ns: List<&2, To>) -> List<&2, Rw>:
  match fs:
    case []: []
    case +f <> +t:
      match ns:
        case []: []
        case +n <> +u: Rw{KS.sf_of(HL.fx_s(f)), KS.sf_of(to_s(n)), HL.fx_ls(f)} <> rows_of(t, u)

def at_v(rs: List<&2, Rw>, +v: Nat, +te: B.Tb<&2, Ty.Edge>) -> List<&2, Pr>:
  match rs:
    case []: []
    case Rw{+was, +now, +ls} <> +t: List.append(&2, Pr, Bool.pick(List<&2, Pr>, HL.touches(ls, v, te, False{}), [Pr{was, now}], []), at_v(t, v, te))

def strip(qs: List<&2, V.Dir>, +n: V.Dir) -> V.Dir:
  match qs:
    case []: n
    case +q <> +t: strip(t, KS.dadd(n, F64.neg(KS.dot(q, n)), q))

def row(s: Stp, +n: V.Dir, +c: F64) -> Stp:
  Stp{+x, +qs} = s
  +r = strip(qs, n)
  +l = KS.dlen(r)
  +q = KS.dscale(F64.div(1.0f64, F64.max(l, 1.0e-300f64)), r)
  Bool.pick(Stp, F64.is_lt(l, 1.0e-5f64), Stp{x, qs}, Stp{KS.dadd(x, F64.div(F64.sub(c, KS.dot(n, x)), l), q), q <> qs})

def row_at(s: Stp, +f: KS.SF, +p: V.Point) -> Stp:
  +g = KS.sf_grad(f, p)
  +w = F64.max(KS.dlen(g), 1.0e-300f64)
  row(s, KS.dscale(F64.div(1.0f64, w), g), F64.neg(F64.div(KS.sf_f(f, p), w)))

def step(ps: List<&2, Pr>, +p: V.Point, +s: Stp) -> Stp:
  match ps:
    case []: s
    case +h <> +t: step(t, p, row_at(s, pr_now(h), p))

def stp_x(s: Stp) -> V.Dir:
  Stp{+x, qs} = s
  x

def solve(n: Nat, +ps: List<&2, Pr>, +p: V.Point) -> V.Point:
  match n:
    case 0n: p
    case 1n+(+m): solve(m, ps, KS.padd(p, 1.0f64, stp_x(step(ps, p, Stp{V.Dr{0.0f64, 0.0f64, 0.0f64}, []}))))

def tips(ps: List<&2, Pr>, +p: V.Point) -> List<&2, V.Point>:
  match ps:
    case []: []
    case +h <> +t:
      +on = Bool.and(U64.is_eq(KS.sf_kind(pr_was(h)), KS.k_cone()), HL.near(KS.sf_o(pr_was(h)), p))
      List.append(&2, V.Point, Bool.pick(List<&2, V.Point>, on, [KS.sf_o(pr_now(h))], []), tips(t, p))

def tip_or(ts: List<&2, V.Point>, +ps: List<&2, Pr>, +p: V.Point) -> V.Point:
  match ts:
    case []: solve(24n, ps, p)
    case +h <> t: h

def spots(vs: List<&2, V.Point>, +i: Nat, +rs: List<&2, Rw>, +te: B.Tb<&2, Ty.Edge>) -> List<&2, V.Point>:
  match vs:
    case []: []
    case +p <> +t:
      +ps = at_v(rs, i, te)
      tip_or(tips(ps, p), ps, p) <> spots(t, Nat.add(i, 1n), rs, te)

def far(ps: List<&2, Pr>, +p: V.Point, +d: F64) -> F64:
  match ps:
    case []: d
    case +h <> +t: far(t, p, F64.max(d, KS.sf_dist(pr_now(h), p)))

def held(vs: List<&2, V.Point>, +i: Nat, +rs: List<&2, Rw>, +te: B.Tb<&2, Ty.Edge>, +ok: Bool) -> Bool:
  match vs:
    case []: ok
    case +p <> +t: held(t, Nat.add(i, 1n), rs, te, Bool.and(ok, F64.is_le(far(at_v(rs, i, te), p, 0.0f64), F64.mul(1.0e-10f64, HL.reach(p)))))

def ahead(+a: V.Dir, +b: V.Dir) -> Bool:
  F64.is_lt(0.0f64, KS.dot(a, b))

def edge_as(+e: Ty.Edge, +k: Ty.EdgeKind) -> Ty.Edge:
  Ty.Ed{0u64, Ty.ed_v0(e), Ty.ed_v1(e), k}

def arc_to(+e: Ty.Edge, +c0: V.Point, +n: V.Dir, +qa: V.Point, +pa: V.Point, +pb: V.Point) -> Eg:
  +k = Ty.ed_kind(e)
  +c1 = KS.padd(c0, KS.dot(KS.psub(pa, c0), n), n)
  +pm = KS.padd(c1, KS.dist(pa, c1), KS.dunit(KS.psub(HL.at_f(k, 0.5f64), c0)))
  Eg{ahead(KS.psub(qa, c0), KS.psub(pa, c1)), edge_as(e, Bool.pick(Ty.EdgeKind, HL.closed(e), HL.ring_n(c1, n, KS.dist(pa, c1), pa), HL.arc_k(c1, n, pa, pb, pm)))}

def line_to(+e: Ty.Edge, +qa: V.Point, +qb: V.Point, +pa: V.Point, +pb: V.Point) -> Eg:
  Eg{ahead(KS.psub(qb, qa), KS.psub(pb, pa)), edge_as(e, PX.ln_kind(pa, pb))}

def kept(+e: Ty.Edge, +qa: V.Point, +qb: V.Point, +pa: V.Point, +pb: V.Point) -> Eg:
  Eg{F64.is_le(F64.max(KS.dist(qa, pa), KS.dist(qb, pb)), F64.mul(1.0e-12f64, HL.reach(qa))), e}

def conic_to(round: Bool, +w: G.RQBez, +e: Ty.Edge, +qa: V.Point, +qb: V.Point, +pa: V.Point, +pb: V.Point) -> Eg:
  match round:
    case False{}: kept(e, qa, qb, pa, pb)
    case True{}:
      G.Rq{+p0, +p1, +p2, +w0, +w1, +w2} = w
      +m = KS.padd(p0, 0.5f64, KS.psub(p2, p0))
      +c = F64.div(F64.mul(w1, w1), F64.mul(w0, w2))
      +c0 = KS.padd(m, F64.div(c, F64.sub(1.0f64, c)), KS.psub(m, p1))
      arc_to(e, c0, KS.dunit(KS.cross(KS.psub(p0, c0), KS.psub(p1, c0))), qa, pa, pb)

def bez_to(straight: Bool, +e: Ty.Edge, +qa: V.Point, +qb: V.Point, +pa: V.Point, +pb: V.Point) -> Eg:
  match straight:
    case True{}: line_to(e, qa, qb, pa, pb)
    case False{}: kept(e, qa, qb, pa, pb)

def bend_to(c: G.GVal, +e: Ty.Edge, +qa: V.Point, +qb: V.Point, +pa: V.Point, +pb: V.Point) -> Eg:
  match c:
    case G.GV_cc{w}:
      G.Cc{+c0, +u, +v, r} = w
      arc_to(e, c0, KS.dunit(KS.cross(u, v)), qa, pa, pb)
    case G.GV_rq{+w}: conic_to(F64.is_lt(0.0f64, ED.rq_rad(w)), w, e, qa, qb, pa, pb)
    case G.GV_ln{w}: line_to(e, qa, qb, pa, pb)
    case G.GV_bz{+w}: bez_to(ED.bz_is_line(w), e, qa, qb, pa, pb)
    case _: kept(e, qa, qb, pa, pb)

def edge_to(k: Ty.EdgeKind, +e: Ty.Edge, +qa: V.Point, +qb: V.Point, +pa: V.Point, +pb: V.Point) -> Eg:
  match k:
    case Ty.EK_curve{+c, d}: bend_to(c, e, qa, qb, pa, pb)
    case Ty.EK_degenerate{}: Eg{True{}, e}

def edge_on(gone: Bool, +e: Ty.Edge, +tv: B.Tb<&2, V.Point>, +tw: B.Tb<&2, V.Point>) -> Eg:
  match gone:
    case True{}: Eg{True{}, e}
    case False{}:
      +a = HL.ev0(e)
      +b = HL.ev1(e)
      edge_to(Ty.ed_kind(e), e, HL.pt_at(tv, a), HL.pt_at(tv, b), HL.pt_at(tw, a), HL.pt_at(tw, b))

def edges_to(es: List<&2, Ty.Edge>, +i: Nat, +gone: List<&2, Nat>, +tv: B.Tb<&2, V.Point>, +tw: B.Tb<&2, V.Point>) -> List<&2, Eg>:
  match es:
    case []: []
    case +e <> +t: edge_on(HL.has(gone, i, False{}), e, tv, tw) <> edges_to(t, Nat.add(i, 1n), gone, tv, tw)

def all_eg(es: List<&2, Eg>, +ok: Bool) -> Bool:
  match es:
    case []: ok
    case +h <> +t: all_eg(t, Bool.and(ok, eg_ok(h)))

def eg_es(es: List<&2, Eg>) -> List<&2, Ty.Edge>:
  match es:
    case []: []
    case +h <> +t: eg_e(h) <> eg_es(t)

def codes(ts: List<&2, To>, +c: U64) -> U64:
  match ts:
    case []: c
    case +h <> +t: codes(t, Bool.pick(U64, U64.is_eq(c, 0u64), to_code(h), c))

def new_fs(fs: List<&2, HL.Fx>, ns: List<&2, To>) -> List<&2, HL.Fx>:
  match fs:
    case []: []
    case +f <> +t:
      match ns:
        case []: []
        case +n <> +u: HL.Fx{to_s(n), HL.fx_same(f), HL.fx_sh(f), HL.fx_ls(f)} <> new_fs(t, u)

def high(+t: B.Tb<&2, V.Point>, +v: Nat, +w: Nat, +a: V.Dir) -> F64:
  KS.dot(KS.psub(HL.pt_at(t, v), HL.pt_at(t, w)), a)

def level(ls: List<&2, HL.Lk>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, V.Point>, +tw: B.Tb<&2, V.Point>, +w: Nat, +a: V.Dir, +ok: Bool) -> Bool:
  match ls:
    case []: ok
    case +l <> +t:
      +v = HL.tail(te, l)
      +h = high(tv, v, w, a)
      level(t, te, tv, tw, w, a, Bool.and(ok, Bool.or(F64.is_lt(F64.abs(h), 1.0e-9f64), F64.is_lt(0.0f64, F64.mul(h, high(tw, v, w, a))))))

def levels(ls: List<&2, List<&2, HL.Lk>>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, V.Point>, +tw: B.Tb<&2, V.Point>, +w: Nat, +a: V.Dir, +ok: Bool) -> Bool:
  match ls:
    case []: ok
    case +l <> +t: levels(t, te, tv, tw, w, a, level(l, te, tv, tw, w, a, ok))

def first_v(ls: List<&2, List<&2, HL.Lk>>, +te: B.Tb<&2, Ty.Edge>) -> Nat:
  match ls:
    case []: 0n
    case +l <> t: HL.first_v(l, te)

def ruled(+k: U64) -> Bool:
  Bool.or(U64.is_eq(k, KS.k_cyl()), U64.is_eq(k, KS.k_cone()))

def upright(rs: List<&2, Rw>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, V.Point>, +tw: B.Tb<&2, V.Point>, +ok: Bool) -> Bool:
  match rs:
    case []: ok
    case Rw{+was, now, +ls} <> +t:
      upright(t, te, tv, tw, Bool.and(ok, Bool.or(Bool.not(ruled(KS.sf_kind(was))), levels(ls, te, tv, tw, first_v(ls, te), KS.sf_a(was), True{}))))

def closed_up(+b: HL.Bod, +br: Ty.Brep, +ns: List<&2, To>, +fns: List<&2, BD.Fn>, +rs: List<&2, Rw>, +ws: List<&2, V.Point>, +te: B.Tb<&2, Ty.Edge>) -> Ft:
  +tv = HL.tb_v(b)
  +tw = B.tb_of(V.Point, ws, V.Pt{0.0f64, 0.0f64, 0.0f64})
  +es = edges_to(HL.bod_es(b), 0n, HL.bod_gone(b), tv, tw)
  +ok = Bool.and(all_eg(es, True{}), upright(rs, te, tv, tw, True{}))
  Ft{Bool.pick(U64, held(ws, 0n, rs, te, True{}), Bool.pick(U64, ok, 0u64, 4u64), 3u64),
    BD.Bt{HL.built(HL.Bod{ws, eg_es(es), new_fs(HL.bod_fs(b), ns), HL.bod_gone(b)}, br), fns}}

def refit_on(code: U64, +b: HL.Bod, +br: Ty.Brep, +ns: List<&2, To>, +fns: List<&2, BD.Fn>) -> Ft:
  match code:
    case 0u64:
      +te = HL.tb_e(b)
      +rs = rows_of(HL.bod_fs(b), ns)
      closed_up(b, br, ns, fns, rs, spots(HL.bod_vs(b), 0n, rs, te), te)
    case +c: Ft{c, BD.Bt{br, fns}}

def refit(+b: HL.Bod, +br: Ty.Brep, +ns: List<&2, To>, +fns: List<&2, BD.Fn>) -> Ft:
  refit_on(codes(ns, 0u64), b, br, ns, fns)

def lks(ls: List<&2, List<&2, HL.Lk>>) -> List<&2, HL.Lk>:
  match ls:
    case []: []
    case +h <> +t: List.append(&2, HL.Lk, h, lks(t))

def owners(fs: List<&2, HL.Fx>, +e: Nat, +i: Nat) -> List<&2, Nat>:
  match fs:
    case []: []
    case +f <> +t: List.append(&2, Nat, Bool.pick(List<&2, Nat>, Nat.is_eq(HL.times(lks(HL.fx_ls(f)), e, 0n), 0n), [], [i]), owners(t, e, Nat.add(i, 1n)))

def out_at(+f: HL.Fx, +p: V.Point) -> V.Dir:
  KS.dscale(RM.sg(HL.fx_same(f)), KS.sf_normal(KS.sf_of(HL.fx_s(f)), p))

def flat_f(+f: HL.Fx) -> Bool:
  U64.is_eq(KS.sf_kind(KS.sf_of(HL.fx_s(f))), KS.k_plane())

def smooth(+f: HL.Fx, +g: HL.Fx, +p: V.Point) -> Bool:
  F64.is_lt(0.999999999999f64, KS.dot(out_at(f, p), out_at(g, p)))

def along(+e: Ty.Edge, +tv: B.Tb<&2, V.Point>, +m: V.Dir) -> Bool:
  F64.is_lt(0.5f64, F64.abs(KS.dot(KS.dunit(KS.psub(HL.pt_at(tv, HL.ev1(e)), HL.pt_at(tv, HL.ev0(e)))), m)))

def joint(os: List<&2, Nat>, +fs: List<&2, HL.Fx>, +e: Ty.Edge, +tv: B.Tb<&2, V.Point>, +m: V.Dir, +walls: Bool) -> List<&2, Jo>:
  match os:
    case []: []
    case +a <> +t:
      match t:
        case []: []
        case +b <> _:
          +f = HL.nth_f(fs, a)
          +g = HL.nth_f(fs, b)
          +on = Bool.and(smooth(f, g, HL.at_f(Ty.ed_kind(e), 0.5f64)), Bool.pick(Bool, walls, along(e, tv, m), Bool.and(flat_f(f), flat_f(g))))
          Bool.pick(List<&2, Jo>, on, [Jo{a, b}], [])

def joints(es: List<&2, Ty.Edge>, +i: Nat, +fs: List<&2, HL.Fx>, +tv: B.Tb<&2, V.Point>, +m: V.Dir, +walls: Bool) -> List<&2, Jo>:
  match es:
    case []: []
    case +e <> +t: List.append(&2, Jo, joint(owners(fs, i, 0n), fs, e, tv, m, walls), joints(t, Nat.add(i, 1n), fs, tv, m, walls))

def spread(js: List<&2, Jo>, +on: List<&2, Nat>) -> List<&2, Nat>:
  match js:
    case []: on
    case Jo{+a, +b} <> +t:
      +x = HL.has(on, a, False{})
      +y = HL.has(on, b, False{})
      spread(t, Bool.pick(List<&2, Nat>, Bool.and(x, Bool.not(y)), b <> on, Bool.pick(List<&2, Nat>, Bool.and(y, Bool.not(x)), a <> on, on)))

def reach_all(n: Nat, +js: List<&2, Jo>, +on: List<&2, Nat>) -> List<&2, Nat>:
  match n:
    case 0n: on
    case 1n+(+m): reach_all(m, js, spread(js, on))

def named(fs: List<&2, String>, +fns: List<&2, BD.Fn>) -> List<&2, Nat>:
  match fs:
    case []: []
    case +h <> +t: ED.fn_find(fns, h) <> named(t, fns)

def chain(+b: HL.Bod, +on: List<&2, Nat>, +m: V.Dir, +walls: Bool) -> List<&2, Nat>:
  +js = joints(HL.bod_es(b), 0n, HL.bod_fs(b), HL.tb_v(b), m, walls)
  reach_all(List.length(&2, Jo, js), js, on)

def gaps(fs: List<&2, HL.Fx>, +i: Nat, +on: List<&2, Nat>, +t: F64) -> List<&2, F64>:
  match fs:
    case []: []
    case _ <> +u: Bool.pick(F64, HL.has(on, i, False{}), t, F64.neg(t)) <> gaps(u, Nat.add(i, 1n), on, t)

type Vn is Data:
  Vn{ ok: Bool, lone: Bool, rails: List<&2, HL.Lk>, sides: List<&2, Nat>, pre: List<&2, HL.Lk> }

type Tw is Data:
  Tw{ old: Nat, new: Nat, flip: Bool }

type Kn is Data:
  Kn{ ok: Bool, b: HL.Bod, fns: List<&2, BD.Fn> }

def other_f(os: List<&2, Nat>, +i: Nat, +hit: Nat) -> Nat:
  match os:
    case []: hit
    case +h <> +t: other_f(t, i, Bool.pick(Nat, Nat.is_eq(h, i), hit, h))

def vn_put(v: Vn, +l: HL.Lk, +open: Bool, +van: Bool, +sm: Bool) -> Vn:
  Vn{+ok, +lone, +rails, +sides, +pre} = v
  +rail = Bool.and(sm, Bool.not(van))
  +one = Nat.is_eq(List.length(&2, Nat, sides), 0n)
  Bool.pick(Vn, rail, Vn{ok, False{}, l <> rails, sides, pre},
    Vn{Bool.and(ok, open), Bool.and(lone, van), Bool.pick(List<&2, HL.Lk>, one, [], rails), HL.lk_e(l) <> sides, Bool.pick(List<&2, HL.Lk>, one, rails, pre)})

def vn_ring(+v: Vn) -> List<&2, HL.Lk>:
  Vn{ok, lone, +rails, sides, +pre} = v
  List.append(&2, HL.Lk, pre, rails)

def vn_of(ls: List<&2, HL.Lk>, +v: Vn, +i: Nat, +fs: List<&2, HL.Fx>, +van: List<&2, Nat>, +te: B.Tb<&2, Ty.Edge>) -> Vn:
  match ls:
    case []: v
    case +l <> +t:
      +e = HL.edge_of(te, l)
      +o = other_f(owners(fs, HL.lk_e(l), 0n), i, i)
      vn_of(t, vn_put(v, l, Bool.not(HL.closed(e)), HL.has(van, o, False{}), smooth(HL.nth_f(fs, i), HL.nth_f(fs, o), HL.at_f(Ty.ed_kind(e), 0.5f64))), i, fs, van, te)

def vns(xs: List<&2, Nat>, +fs: List<&2, HL.Fx>, +van: List<&2, Nat>, +te: B.Tb<&2, Ty.Edge>) -> List<&2, Vn>:
  match xs:
    case []: []
    case +i <> +t: vn_of(lks(HL.fx_ls(HL.nth_f(fs, i))), Vn{True{}, True{}, [], [], []}, i, fs, van, te) <> vns(t, fs, van, te)

def vn_sides(vs: List<&2, Vn>) -> List<&2, Nat>:
  match vs:
    case []: []
    case Vn{ok, lone, rails, +sides, pre} <> +t: List.append(&2, Nat, sides, vn_sides(t))

def even(n: Nat) -> Bool:
  match n:
    case 0n: True{}
    case 1n: False{}
    case 2n+m: even(m)

def vn_two(rs: List<&2, HL.Lk>, +lone: Bool, +split: Bool) -> Bool:
  match rs:
    case []: lone
    case [a, b]: True{}
    case +h <> +t: Bool.and(split, Bool.not(even(List.length(&2, HL.Lk, t))))

def vn_all(vs: List<&2, Vn>, +ok: Bool) -> Bool:
  match vs:
    case []: ok
    case +v <> +t:
      Vn{+o, +lone, rails, +sides, pre} = v
      vn_all(t, Bool.and(ok, Bool.and(o, vn_two(vn_ring(v), lone, Bool.not(Nat.is_eq(List.length(&2, Nat, sides), 0n))))))

def upto(vs: List<&2, V.Point>, +i: Nat) -> List<&2, Nat>:
  match vs:
    case []: []
    case _ <> +t: i <> upto(t, Nat.add(i, 1n))

def nth_n(xs: List<&2, Nat>, i: Nat) -> Nat:
  match xs:
    case []: 0n
    case +h <> +t:
      match i:
        case 0n: h
        case 1n+(+j): nth_n(t, j)

def rename(xs: List<&2, Nat>, +a: Nat, +b: Nat) -> List<&2, Nat>:
  match xs:
    case []: []
    case +h <> +t: Bool.pick(Nat, Nat.is_eq(h, a), b, h) <> rename(t, a, b)

def joined(ss: List<&2, Nat>, +rep: List<&2, Nat>, +te: B.Tb<&2, Ty.Edge>) -> List<&2, Nat>:
  match ss:
    case []: rep
    case +s <> +t:
      +e = HL.edge_of(te, HL.Lk{s, True{}})
      joined(t, rename(rep, nth_n(rep, HL.ev0(e)), nth_n(rep, HL.ev1(e))), te)

def ring_n(+k: Ty.EdgeKind) -> V.Dir:
  +a = HL.at_f(k, 0.0f64)
  +c = KS.padd(a, 0.5f64, KS.psub(HL.at_f(k, 0.5f64), a))
  KS.cross(KS.psub(a, c), KS.psub(HL.at_f(k, 0.25f64), c))

def turned(ring: Bool, +a: Ty.Edge, +b: Ty.Edge, +rep: List<&2, Nat>) -> Bool:
  match ring:
    case True{}: F64.is_lt(KS.dot(ring_n(Ty.ed_kind(a)), ring_n(Ty.ed_kind(b))), 0.0f64)
    case False{}: Bool.not(Nat.is_eq(nth_n(rep, HL.ev0(a)), nth_n(rep, HL.ev0(b))))

type Mt is Data:
  Mt{ a: HL.Lk, b: HL.Lk }

def mates_go(n: Nat, xs: List<&2, HL.Lk>, ys: List<&2, HL.Lk>) -> List<&2, Mt>:
  match n:
    case 0n: []
    case 1n: []
    case 2n+m:
      match xs:
        case []: []
        case +x <> t:
          match ys:
            case []: []
            case +y <> u: Mt{x, y} <> mates_go(m, t, u)

def mates(+rs: List<&2, HL.Lk>) -> List<&2, Mt>:
  mates_go(List.length(&2, HL.Lk, rs), rs, List.reverse(&2, HL.Lk, rs))

def low_f(os: List<&2, Nat>, +van: List<&2, Nat>, +d: Nat) -> Nat:
  match os:
    case []: d
    case +h <> +t: Bool.pick(Nat, HL.has(van, h, False{}), low_f(t, van, d), h)

def ranked(ms: List<&2, Mt>, +fs: List<&2, HL.Fx>, +van: List<&2, Nat>) -> List<&2, Mt>:
  match ms:
    case []: []
    case Mt{+a, +b} <> +t:
      +swap = Nat.is_lt(low_f(owners(fs, HL.lk_e(b), 0n), van, 0n), low_f(owners(fs, HL.lk_e(a), 0n), van, 0n))
      Bool.pick(Mt, swap, Mt{b, a}, Mt{a, b}) <> ranked(t, fs, van)

def pairs(vs: List<&2, Vn>) -> List<&2, Mt>:
  match vs:
    case []: []
    case +v <> +t: List.append(&2, Mt, mates(vn_ring(v)), pairs(t))

def twins(ms: List<&2, Mt>, +rep: List<&2, Nat>, +te: B.Tb<&2, Ty.Edge>) -> List<&2, Tw>:
  match ms:
    case []: []
    case Mt{+a, +b} <> +t: Tw{HL.lk_e(b), HL.lk_e(a), turned(HL.closed(HL.edge_of(te, a)), HL.edge_of(te, a), HL.edge_of(te, b), rep)} <> twins(t, rep, te)

def merge(+rep: List<&2, Nat>, +a: Nat, +b: Nat) -> List<&2, Nat>:
  rename(rep, nth_n(rep, a), nth_n(rep, b))

def back(+l: HL.Lk) -> HL.Lk:
  HL.Lk{HL.lk_e(l), Bool.not(HL.lk_f(l))}

def ringed(ms: List<&2, Mt>, +rep: List<&2, Nat>, +te: B.Tb<&2, Ty.Edge>) -> List<&2, Nat>:
  match ms:
    case []: rep
    case Mt{+a, +b} <> +t: ringed(t, merge(merge(rep, HL.tail(te, b), HL.tail(te, back(a))), HL.tail(te, back(b)), HL.tail(te, a)), te)

def tw_olds(ts: List<&2, Tw>) -> List<&2, Nat>:
  match ts:
    case []: []
    case Tw{+old, new, fl} <> +t: old <> tw_olds(t)

def tw_at(ts: List<&2, Tw>, +l: HL.Lk) -> HL.Lk:
  match ts:
    case []: l
    case Tw{+old, +new, +fl} <> +t: Bool.pick(HL.Lk, Nat.is_eq(old, HL.lk_e(l)), HL.Lk{new, Bool.pick(Bool, fl, Bool.not(HL.lk_f(l)), HL.lk_f(l))}, tw_at(t, l))

def loop_to(ls: List<&2, HL.Lk>, +ts: List<&2, Tw>, +off: List<&2, Nat>) -> List<&2, HL.Lk>:
  match ls:
    case []: []
    case +l <> +t: List.append(&2, HL.Lk, Bool.pick(List<&2, HL.Lk>, HL.has(off, HL.lk_e(l), False{}), [], [tw_at(ts, l)]), loop_to(t, ts, off))

def loops_to(ls: List<&2, List<&2, HL.Lk>>, +ts: List<&2, Tw>, +off: List<&2, Nat>) -> List<&2, List<&2, HL.Lk>>:
  match ls:
    case []: []
    case +l <> +t: loop_to(l, ts, off) <> loops_to(t, ts, off)

def faces_to(fs: List<&2, HL.Fx>, +i: Nat, +van: List<&2, Nat>, +ts: List<&2, Tw>, +off: List<&2, Nat>) -> List<&2, HL.Fx>:
  match fs:
    case []: []
    case +f <> +t: List.append(&2, HL.Fx, Bool.pick(List<&2, HL.Fx>, HL.has(van, i, False{}), [], [HL.fx_with(f, loops_to(HL.fx_ls(f), ts, off))]), faces_to(t, Nat.add(i, 1n), van, ts, off))

def fns_but(fs: List<&2, BD.Fn>, +i: Nat, +van: List<&2, Nat>) -> List<&2, BD.Fn>:
  match fs:
    case []: []
    case +f <> +t: List.append(&2, BD.Fn, Bool.pick(List<&2, BD.Fn>, HL.has(van, i, False{}), [], [f]), fns_but(t, Nat.add(i, 1n), van))

def edges_re(es: List<&2, Ty.Edge>, +i: Nat, +gone: List<&2, Nat>, +rep: List<&2, Nat>) -> List<&2, Ty.Edge>:
  match es:
    case []: []
    case +e <> +t: Bool.pick(Ty.Edge, HL.has(gone, i, False{}), e, Ty.Ed{0u64, BD.hv(nth_n(rep, HL.ev0(e))), BD.hv(nth_n(rep, HL.ev1(e))), Ty.ed_kind(e)}) <> edges_re(t, Nat.add(i, 1n), gone, rep)

def knit_ts(+b: HL.Bod, +fns: List<&2, BD.Fn>, +van: List<&2, Nat>, +sides: List<&2, Nat>, +rep: List<&2, Nat>, +ts: List<&2, Tw>) -> Kn:
  +gone = List.append(&2, Nat, sides, tw_olds(ts))
  Kn{True{}, HL.Bod{HL.bod_vs(b), edges_re(HL.bod_es(b), 0n, gone, rep), faces_to(HL.bod_fs(b), 0n, van, ts, sides), gone}, fns_but(fns, 0n, van)}

def knit_vs(ok: Bool, +vs: List<&2, Vn>, +b: HL.Bod, +fns: List<&2, BD.Fn>, +van: List<&2, Nat>) -> Kn:
  match ok:
    case False{}: Kn{False{}, b, fns}
    case True{}:
      +te = HL.tb_e(b)
      +sides = vn_sides(vs)
      +ms = ranked(pairs(vs), HL.bod_fs(b), van)
      +rep = joined(sides, ringed(ms, upto(HL.bod_vs(b), 0n), te), te)
      knit_ts(b, fns, van, sides, rep, twins(ms, rep, te))

def knit(+b: HL.Bod, +fns: List<&2, BD.Fn>, +van: List<&2, Nat>) -> Kn:
  +vs = vns(van, HL.bod_fs(b), van, HL.tb_e(b))
  knit_vs(vn_all(vs, True{}), vs, b, fns, van)

def spent(ns: List<&2, To>, +i: Nat) -> List<&2, Nat>:
  match ns:
    case []: []
    case +n <> +t: List.append(&2, Nat, Bool.pick(List<&2, Nat>, U64.is_eq(to_code(n), 2u64), [i], []), spent(t, Nat.add(i, 1n)))

def tos_but(ns: List<&2, To>) -> List<&2, To>:
  match ns:
    case []: []
    case +n <> +t: List.append(&2, To, Bool.pick(List<&2, To>, U64.is_eq(to_code(n), 2u64), [], [n]), tos_but(t))

def ate(f: Ft) -> Ft:
  Ft{+c, +bt} = f
  Ft{Bool.pick(U64, U64.is_eq(c, 0u64), 0u64, 4u64), bt}

def refit_kn(k: Kn, +br: Ty.Brep, +ns: List<&2, To>) -> Ft:
  Kn{ok, +b, +fns} = k
  match ok:
    case False{}: Ft{2u64, BD.Bt{br, fns}}
    case True{}: ate(refit(b, br, tos_but(ns), fns))

def moved(van: List<&2, Nat>, +b: HL.Bod, +br: Ty.Brep, +ns: List<&2, To>, +fns: List<&2, BD.Fn>) -> Ft:
  match van:
    case []: refit(b, br, ns, fns)
    case +h <> +t: refit_kn(knit(b, fns, h <> t), br, ns)

def wall_fns(fs: List<&2, BD.Fn>, +i: Nat, +nd: U64) -> List<&2, BD.Fn>:
  match fs:
    case []: []
    case _ <> +t: BD.Fn{nd, 0n, 3u64, i, 0n} <> wall_fns(t, Nat.add(i, 1n), nd)

def hollow(+br: Ty.Brep, +fns: List<&2, BD.Fn>, +open: List<&2, String>, +t: F64, +nd: U64) -> Ft:
  +b = HL.bod_of(br)
  +on = chain(b, named(open, fns), V.Dr{0.0f64, 0.0f64, 1.0f64}, False{})
  +ns = slides(HL.bod_fs(b), gaps(HL.bod_fs(b), 0n, on, t), HL.tb_e(b), HL.tb_v(b))
  moved(spent(ns, 0n), b, br, ns, wall_fns(fns, 0n, nd))

def grown(+br: Ty.Brep, +fns: List<&2, BD.Fn>, +d: F64) -> Ft:
  +b = HL.bod_of(br)
  +ns = slides(HL.bod_fs(b), gaps(HL.bod_fs(b), 0n, [], F64.neg(d)), HL.tb_e(b), HL.tb_v(b))
  moved(spent(ns, 0n), b, br, ns, fns)

def lean_pl(ok: Bool, +g: G.GVal, +f: KS.SF, +same: Bool, +u: V.Dir, +p: Pull) -> To:
  match ok:
    case False{}: To{5u64, g}
    case True{}:
      Pull{+o, +m, +ang} = p
      +n = KS.dscale(RM.sg(same), KS.sf_a(f))
      +e = KS.dunit(KS.dadd(u, F64.neg(KS.dot(u, n)), n))
      +q = KS.padd(KS.sf_o(f), F64.neg(F64.div(KS.dot(KS.psub(KS.sf_o(f), o), m), KS.dot(e, m))), e)
      +nn = KS.dscale(RM.sg(same), KS.dadd(KS.dscale(KS.fcos(ang), n), KS.fsin(ang), e))
      +h = KS.dunit(KS.cross(n, u))
      To{0u64, G.GV_pl{G.Pl{q, h, KS.cross(nn, h)}}}

def lean_co(ok: Bool, +g: G.GVal, +c: V.Point, +u: V.Dir, +r: F64, +k: F64) -> To:
  match ok:
    case False{}: To{2u64, g}
    case True{}: To{0u64, G.GV_co{G.Co{KS.padd(c, F64.neg(F64.div(r, k)), u), KS.dscale(Bool.pick(F64, F64.is_lt(k, 0.0f64), F64.neg(1.0f64), 1.0f64), u), F64.abs(k)}}}

def lean_cy(ok: Bool, +g: G.GVal, +f: KS.SF, +same: Bool, +u: V.Dir, +p: Pull, +cone: Bool) -> To:
  match ok:
    case False{}: To{5u64, g}
    case True{}:
      Pull{+o, +m, +ang} = p
      +h = KS.dot(KS.psub(o, KS.sf_o(f)), KS.sf_a(f))
      +c = KS.padd(KS.sf_o(f), h, KS.sf_a(f))
      +r = Bool.pick(F64, cone, F64.abs(F64.mul(KS.sf_r(f), h)), KS.sf_r(f))
      +k0 = Bool.pick(F64, cone, F64.mul(KS.sf_r(f), F64.mul(Bool.pick(F64, F64.is_lt(h, 0.0f64), F64.neg(1.0f64), 1.0f64), KS.dot(KS.sf_a(f), u))), 0.0f64)
      +w = F64.sub(KS.fatan2(k0, 1.0f64), F64.mul(RM.sg(same), ang))
      +k = F64.div(KS.fsin(w), KS.fcos(w))
      lean_co(Bool.and(F64.is_lt(1.0e-9f64, r), F64.is_lt(1.0e-12f64, F64.abs(k))), g, c, u, r, k)

def lean_k(k: U64, +g: G.GVal, +f: KS.SF, +same: Bool, +u: V.Dir, +p: Pull) -> To:
  match k:
    case 1u64: lean_pl(F64.is_lt(F64.abs(KS.dot(KS.sf_a(f), u)), 0.999999f64), g, f, same, u, p)
    case 2u64: lean_cy(F64.is_lt(0.999999999999f64, F64.abs(KS.dot(KS.sf_a(f), u))), g, f, same, u, p, False{})
    case 3u64: lean_cy(F64.is_lt(0.999999999999f64, F64.abs(KS.dot(KS.sf_a(f), u))), g, f, same, u, p, True{})
    case _: To{5u64, g}

def kind3(+k: U64) -> U64:
  Bool.pick(U64, U64.is_eq(k, KS.k_plane()), 1u64, Bool.pick(U64, U64.is_eq(k, KS.k_cyl()), 2u64, Bool.pick(U64, U64.is_eq(k, KS.k_cone()), 3u64, 0u64)))

def pull_o(p: Pull) -> V.Point:
  Pull{+o, m, ang} = p
  o

def pull_m(p: Pull) -> V.Dir:
  Pull{o, +m, ang} = p
  m

def lean(+f: HL.Fx, +p: Pull, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, V.Point>) -> To:
  +s = KS.sf_of(HL.fx_s(f))
  +up = F64.is_lt(rises(HL.fx_ls(f), te, tv, pull_o(p), pull_m(p), 0.0f64), 0.0f64)
  lean_k(kind3(KS.sf_kind(s)), HL.fx_s(f), s, HL.fx_same(f), KS.dscale(Bool.pick(F64, up, F64.neg(1.0f64), 1.0f64), pull_m(p)), p)

def lean_if(on: Bool, +f: HL.Fx, +p: Pull, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, V.Point>) -> To:
  match on:
    case False{}: To{0u64, HL.fx_s(f)}
    case True{}: lean(f, p, te, tv)

def leans(fs: List<&2, HL.Fx>, +i: Nat, +on: List<&2, Nat>, +p: Pull, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, V.Point>) -> List<&2, To>:
  match fs:
    case []: []
    case +f <> +t: lean_if(HL.has(on, i, False{}), f, p, te, tv) <> leans(t, Nat.add(i, 1n), on, p, te, tv)

def walls_in(fs: List<&2, HL.Fx>, +i: Nat, +m: V.Dir) -> List<&2, Nat>:
  match fs:
    case []: []
    case +f <> +t:
      +s = KS.sf_of(HL.fx_s(f))
      +k = KS.sf_kind(s)
      +d = F64.abs(KS.dot(KS.sf_a(s), m))
      +on = Bool.or(Bool.and(U64.is_eq(k, KS.k_plane()), F64.is_lt(d, 1.0e-9f64)), Bool.and(U64.is_eq(k, KS.k_cyl()), F64.is_lt(0.999999999999f64, d)))
      List.append(&2, Nat, Bool.pick(List<&2, Nat>, on, [i], []), walls_in(t, Nat.add(i, 1n), m))

def tilted(+b: HL.Bod, +br: Ty.Brep, +fns: List<&2, BD.Fn>, +on: List<&2, Nat>, +p: Pull) -> Ft:
  refit(b, br, leans(HL.bod_fs(b), 0n, on, p, HL.tb_e(b), HL.tb_v(b)), fns)

def tapered(+br: Ty.Brep, +fns: List<&2, BD.Fn>, +p: Pull) -> Ft:
  +b = HL.bod_of(br)
  tilted(b, br, fns, walls_in(HL.bod_fs(b), 0n, pull_m(p)), p)

def leaned(+br: Ty.Brep, +fns: List<&2, BD.Fn>, +names: List<&2, String>, +p: Pull) -> Ft:
  +b = HL.bod_of(br)
  tilted(b, br, fns, chain(b, named(names, fns), pull_m(p), True{}), p)

def count(xs: List<&2, Nat>, +n: Nat) -> Nat:
  match xs:
    case []: n
    case _ <> +t: count(t, Nat.add(n, 1n))

def flats(on: List<&2, Nat>, +fs: List<&2, HL.Fx>, +ok: Bool) -> Bool:
  match on:
    case []: ok
    case +h <> +t: flats(t, fs, Bool.and(ok, flat_f(HL.nth_f(fs, h))))

def lone(+br: Ty.Brep, +fns: List<&2, BD.Fn>, +names: List<&2, String>, +m: V.Dir) -> Bool:
  +b = HL.bod_of(br)
  +on = named(names, fns)
  Bool.and(flats(on, HL.bod_fs(b), True{}), Nat.is_eq(count(chain(b, on, m, True{}), 0n), count(on, 0n)))

type Cn is Data:
  Cn{ s: G.GVal, w: F64 }

def cn_s(c: Cn) -> G.GVal:
  Cn{+s, w} = c
  s

def cn_from(+a: V.Point, +b: V.Point, +e: V.Point, +p: V.Point) -> Cn:
  +s = KS.dist(a, e)
  +d = KS.dist(e, p)
  +m = KS.dunit(KS.dadd(KS.dunit(KS.psub(a, e)), 1.0f64, KS.dunit(KS.psub(b, e))))
  +cs = KS.dot(KS.dunit(KS.psub(a, e)), m)
  +c = KS.padd(e, F64.div(s, cs), m)
  +k = F64.div(KS.dist(c, a), KS.dist(a, p))
  +t = F64.div(KS.dist(c, e), d)
  +x = F64.mul(d, F64.div(F64.sub(t, k), F64.add(1.0f64, F64.mul(t, k))))
  Cn{G.GV_co{G.Co{p, KS.dunit(KS.psub(c, p)), k}}, F64.sub(F64.div(F64.mul(s, cs), x), 1.0f64)}

def apex_of(+a0: V.Point, +e0: V.Point, +a1: V.Point, +e1: V.Point) -> V.Point:
  +s0 = KS.dist(a0, e0)
  +s1 = KS.dist(a1, e1)
  KS.padd(e0, F64.div(s0, F64.sub(s0, s1)), KS.psub(e1, e0))

def conic_k(k: Ty.EdgeKind, +e: Ty.Edge, +e0: V.Point, +e1: V.Point, +w: F64, +tv: B.Tb<&2, V.Point>) -> Ty.Edge:
  match k:
    case Ty.EK_curve{G.GV_bz{z}, d}:
      +a = HL.pt_at(tv, HL.ev0(e))
      +b = HL.pt_at(tv, HL.ev1(e))
      +m = Bool.pick(V.Point, F64.is_lt(KS.dist(a, e0), KS.dist(a, e1)), e0, e1)
      edge_as(e, Ty.EK_curve{G.GV_rq{G.Rq{a, m, b, 1.0f64, w, 1.0f64}}, G.Dom{0.0f64, 1.0f64}})
    case _: e

def conics(es: List<&2, Ty.Edge>, +e0: V.Point, +e1: V.Point, +w: F64, +tv: B.Tb<&2, V.Point>) -> List<&2, Ty.Edge>:
  match es:
    case []: []
    case +e <> +t: conic_k(Ty.ed_kind(e), e, e0, e1, w, tv) <> conics(t, e0, e1, w, tv)

def cone_f(g: G.GVal, +f: HL.Fx, +c: G.GVal, +same: Bool) -> HL.Fx:
  match g:
    case G.GV_bp{w}: HL.Fx{c, same, HL.fx_sh(f), HL.fx_ls(f)}
    case _: f

def cone_fs(fs: List<&2, HL.Fx>, +c: G.GVal, +same: Bool) -> List<&2, HL.Fx>:
  match fs:
    case []: []
    case +f <> +t: cone_f(HL.fx_s(f), f, c, same) <> cone_fs(t, c, same)

def coned_by(c: Cn, bt: BD.Bt, +e0: V.Point, +e1: V.Point, +same: Bool) -> BD.Bt:
  Cn{+g, +w} = c
  BD.Bt{+br, +fns} = bt
  +b = HL.bod_of(br)
  BD.Bt{HL.built(HL.Bod{HL.bod_vs(b), conics(HL.bod_es(b), e0, e1, w, HL.tb_v(b)), cone_fs(HL.bod_fs(b), g, same), HL.bod_gone(b)}, br), fns}

def bow_k(k: Ty.EdgeKind, +a: V.Point, +b: V.Point) -> List<&2, V.Point>:
  match k:
    case Ty.EK_curve{G.GV_bz{z}, d}: [a, b]
    case _: []

def bow(es: List<&2, Ty.Edge>, +tv: B.Tb<&2, V.Point>) -> List<&2, V.Point>:
  match es:
    case []: []
    case +e <> +t: List.append(&2, V.Point, bow_k(Ty.ed_kind(e), HL.pt_at(tv, HL.ev0(e)), HL.pt_at(tv, HL.ev1(e))), bow(t, tv))

def coned_at(ps: List<&2, V.Point>, +bt: BD.Bt, +e0: V.Point, +e1: V.Point, +same: Bool) -> BD.Bt:
  match ps:
    case [+a0, +b0, +a1, +b1]:
      +p = apex_of(a0, e0, a1, e1)
      +up = F64.is_lt(KS.dist(a0, e0), KS.dist(a1, e1))
      coned_by(cn_from(Bool.pick(V.Point, up, a1, a0), Bool.pick(V.Point, up, b1, b0), Bool.pick(V.Point, up, e1, e0), p), bt, e0, e1, same)
    case _: bt

def bt_br(b: BD.Bt) -> Ty.Brep:
  BD.Bt{+br, fns} = b
  br

def coned(+bt: BD.Bt, +e0: V.Point, +e1: V.Point, +same: Bool) -> BD.Bt:
  +b = HL.bod_of(bt_br(bt))
  coned_at(bow(HL.bod_es(b), HL.tb_v(b)), bt, e0, e1, same)
