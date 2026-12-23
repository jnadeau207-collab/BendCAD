import Base
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c04/types.bend as Ty
import ../c04/ops.bend as B4
import ../base/par.bend as B
import ../c08/bool.bend as B8
import ../k1/sf.bend as KS
import ../k1/gb.bend as GB
import ../k1/px.bend as PX
import ../k1/ef.bend as EF
import ../c09/local.bend as LB

type Lk is Data:
  Lk{ e: Nat, fwd: Bool }

type Fx is Data:
  Fx{ s: G.GVal, same: Bool, sh: Nat, ls: List<&2, List<&2, Lk>> }

type Bod is Data:
  Bod{ vs: List<&2, V.Point>, es: List<&2, Ty.Edge>, fs: List<&2, Fx>, gone: List<&2, Nat> }

def ve(+i: Nat) -> Ty.HVertex:
  Ty.HV{i, 0u64}

def lk_e(l: Lk) -> Nat:
  Lk{+e, fwd} = l
  e

def lk_f(l: Lk) -> Bool:
  Lk{e, +fwd} = l
  fwd

def flip(l: Lk) -> Lk:
  Lk{e, fwd} = l
  Lk{e, Bool.not(fwd)}

def bod_vs(b: Bod) -> List<&2, V.Point>:
  Bod{+vs, es, fs, gone} = b
  vs

def bod_es(b: Bod) -> List<&2, Ty.Edge>:
  Bod{vs, +es, fs, gone} = b
  es

def bod_fs(b: Bod) -> List<&2, Fx>:
  Bod{vs, es, +fs, gone} = b
  fs

def bod_gone(b: Bod) -> List<&2, Nat>:
  Bod{vs, es, fs, +gone} = b
  gone

def e0() -> Ty.Edge:
  Ty.Ed{0u64, ve(0n), ve(0n), Ty.EK_degenerate{}}

def tb_e(+b: Bod) -> B.Tb<&2, Ty.Edge>:
  B.tb_of(Ty.Edge, bod_es(b), e0())

def tb_v(+b: Bod) -> B.Tb<&2, V.Point>:
  B.tb_of(V.Point, bod_vs(b), V.Pt{0.0f64, 0.0f64, 0.0f64})

def ev0(+e: Ty.Edge) -> Nat:
  Ty.hv_idx(Ty.ed_v0(e))

def ev1(+e: Ty.Edge) -> Nat:
  Ty.hv_idx(Ty.ed_v1(e))

def ring_c(c: G.GVal) -> Bool:
  match c:
    case G.GV_cc{w}: True{}
    case _: False{}

def ring_k(k: Ty.EdgeKind) -> Bool:
  match k:
    case Ty.EK_curve{+c, d}: ring_c(c)
    case _: False{}

def closed(+e: Ty.Edge) -> Bool:
  Bool.and(Nat.is_eq(ev0(e), ev1(e)), ring_k(Ty.ed_kind(e)))

def edge_of(+t: B.Tb<&2, Ty.Edge>, +l: Lk) -> Ty.Edge:
  B.tb_get(Ty.Edge, t, U32.from_nat(lk_e(l)))

def lk0() -> Lk:
  Lk{0n, True{}}

def fx_s(f: Fx) -> G.GVal:
  Fx{+s, same, sh, ls} = f
  s

def fx_ls(f: Fx) -> List<&2, List<&2, Lk>>:
  Fx{s, same, sh, +ls} = f
  ls

def fx_sh(f: Fx) -> Nat:
  Fx{s, same, +sh, ls} = f
  sh

def fx_with(f: Fx, +ls: List<&2, List<&2, Lk>>) -> Fx:
  Fx{+s, +same, +sh, ls0} = f
  Fx{s, same, sh, ls}

def fx0() -> Fx:
  Fx{Ty.surf_zero(), True{}, 0n, []}

def tail(+t: B.Tb<&2, Ty.Edge>, +l: Lk) -> Nat:
  +e = edge_of(t, l)
  Bool.pick(Nat, lk_f(l), ev0(e), ev1(e))

def head(+t: B.Tb<&2, Ty.Edge>, +l: Lk) -> Nat:
  +e = edge_of(t, l)
  Bool.pick(Nat, lk_f(l), ev1(e), ev0(e))

def pt_at(+t: B.Tb<&2, V.Point>, +i: Nat) -> V.Point:
  B.tb_get(V.Point, t, U32.from_nat(i))

def times(ls: List<&2, Lk>, +e: Nat, +n: Nat) -> Nat:
  match ls:
    case []: n
    case +h <> +t: times(t, e, Nat.add(n, Bool.pick(Nat, Nat.is_eq(lk_e(h), e), 1n, 0n)))

def twins(ls: List<&2, Lk>, +all: List<&2, Lk>) -> List<&2, Lk>:
  match ls:
    case []: []
    case +h <> +t: List.append(&2, Lk, Bool.pick(List<&2, Lk>, Nat.is_eq(times(all, lk_e(h), 0n), 2n), [h], []), twins(t, all))

type Pt3 is Data:
  Pt3{ a: List<&2, Lk>, x: List<&2, Lk>, y: List<&2, Lk> }

def put3(p: Pt3, +on: Nat, +h: Lk) -> Pt3:
  Pt3{+a, +x, +y} = p
  Pt3{Bool.pick(List<&2, Lk>, Nat.is_eq(on, 0n), h <> a, a), Bool.pick(List<&2, Lk>, Nat.is_eq(on, 1n), h <> x, x), Bool.pick(List<&2, Lk>, Nat.is_eq(on, 2n), h <> y, y)}

def part3(ls: List<&2, Lk>, +e: Nat, +on: Nat, +p: Pt3) -> Pt3:
  match ls:
    case []: p
    case +h <> +t:
      +hit = Nat.is_eq(lk_e(h), e)
      part3(t, e, Bool.pick(Nat, hit, Nat.add(on, 1n), on), Bool.pick(Pt3, hit, p, put3(p, on, h)))

def px(p: Pt3) -> List<&2, Lk>:
  Pt3{a, +x, y} = p
  List.reverse(&2, Lk, x)

def py(p: Pt3) -> List<&2, Lk>:
  Pt3{+a, x, +y} = p
  List.append(&2, Lk, List.reverse(&2, Lk, y), List.reverse(&2, Lk, a))

type Mp is Data:
  Mp{ o: V.Point, a: V.Dir, c: F64, s: F64, k: F64, h: F64 }

def spin_d(+a: V.Dir, +c: F64, +s: F64, +d: V.Dir) -> V.Dir:
  +h = KS.dot(d, a)
  +w = KS.psub(KS.padd(V.Pt{V.dr_x(d), V.dr_y(d), V.dr_z(d)}, F64.neg(h), a), V.Pt{0.0f64, 0.0f64, 0.0f64})
  KS.dadd(KS.dscale(h, a), 1.0f64, KS.dadd(KS.dscale(c, w), s, KS.cross(a, w)))

def mp_pt(m: Mp, +p: V.Point) -> V.Point:
  Mp{+o, +a, +c, +s, +k, +h} = m
  +z = KS.dot(KS.psub(p, o), a)
  +f = KS.padd(o, z, a)
  KS.padd(KS.padd(f, h, a), k, spin_d(a, c, s, KS.psub(p, f)))

def mp_dir(m: Mp, +d: V.Dir) -> V.Dir:
  Mp{o, +a, +c, +s, k, h} = m
  spin_d(a, c, s, d)

def mp_k(m: Mp) -> F64:
  Mp{o, a, c, s, +k, h} = m
  k

def mp_c(c: G.GVal, +m: Mp, +p: V.Point, +q: V.Point) -> G.GVal:
  match c:
    case G.GV_cc{w}:
      G.Cc{+o, +u, +v, +r} = w
      G.GV_cc{G.Cc{mp_pt(m, o), mp_dir(m, u), mp_dir(m, v), F64.mul(r, mp_k(m))}}
    case G.GV_rq{w}:
      G.Rq{p0, +p1, p2, +w0, +w1, +w2} = w
      G.GV_rq{G.Rq{p, mp_pt(m, p1), q, w0, w1, w2}}
    case G.GV_bz{w}:
      G.Bz{p0, +p1, +p2, p3} = w
      G.GV_bz{G.Bz{p, mp_pt(m, p1), mp_pt(m, p2), q}}
    case _: G.GV_ln{G.Ln{p, KS.psub(q, p)}}

def mp_kd(k: Ty.EdgeKind, +m: Mp, +p: V.Point, +q: V.Point) -> Ty.EdgeKind:
  match k:
    case Ty.EK_curve{+c, +d}: Ty.EK_curve{mp_c(c, m, p, q), d}
    case Ty.EK_degenerate{}: Ty.EK_degenerate{}

def dom_k(k: Ty.EdgeKind) -> G.Dom:
  match k:
    case Ty.EK_curve{c, +d}: d
    case Ty.EK_degenerate{}: G.Dom{0.0f64, 1.0f64}

def lo(+k: Ty.EdgeKind) -> F64:
  G.dom_lo(dom_k(k))

def hi(+k: Ty.EdgeKind) -> F64:
  G.dom_hi(dom_k(k))

def at_f(+k: Ty.EdgeKind, +f: F64) -> V.Point:
  EF.ev(EF.ek_curve(k), F64.add(lo(k), F64.mul(f, F64.sub(hi(k), lo(k)))))

def reach(+p: V.Point) -> F64:
  F64.add(1.0f64, F64.max(F64.abs(V.pt_x(p)), F64.max(F64.abs(V.pt_y(p)), F64.abs(V.pt_z(p)))))

def near(+a: V.Point, +b: V.Point) -> Bool:
  F64.is_le(KS.dist(a, b), F64.mul(1.0e-6f64, reach(a)))

type Hit is Data:
  Hit{ f: F64, d: F64 }

def hit_f(h: Hit) -> F64:
  Hit{+f, d} = h
  f

def hit_d(h: Hit) -> F64:
  Hit{f, +d} = h
  d

def better(+a: Hit, +b: Hit) -> Hit:
  Bool.pick(Hit, F64.is_lt(hit_d(b), hit_d(a)), b, a)

def scan(n: Nat, +k: Ty.EdgeKind, +p: V.Point, +w: Hit) -> Hit:
  match n:
    case 0n: w
    case 1n+(+m):
      +f = F64.div(U64.to_f64(U64.from_nat(m)), 64.0f64)
      scan(m, k, p, better(w, Hit{f, KS.dist(at_f(k, f), p)}))

def close_in(n: Nat, +k: Ty.EdgeKind, +p: V.Point, +w: Hit, +h: F64) -> Hit:
  match n:
    case 0n: w
    case 1n+(+m):
      +a = F64.max(0.0f64, F64.sub(hit_f(w), h))
      +b = F64.min(1.0f64, F64.add(hit_f(w), h))
      close_in(m, k, p, better(better(w, Hit{a, KS.dist(at_f(k, a), p)}), Hit{b, KS.dist(at_f(k, b), p)}), F64.mul(0.6f64, h))

def find_on(+k: Ty.EdgeKind, +p: V.Point) -> Hit:
  close_in(70n, k, p, scan(65n, k, p, Hit{0.0f64, 1.0e300f64}), F64.div(1.0f64, 64.0f64))

def tan_q(+x: F64) -> F64:
  F64.div(KS.fsin(x), KS.fcos(x))

def arc_mid(+c0: V.Point, +m: V.Dir, +u: V.Dir, +r: F64, +h: F64) -> Ty.EdgeKind:
  +w = KS.dunit(KS.dadd(KS.dscale(KS.fcos(h), u), KS.fsin(h), KS.cross(m, u)))
  +t = tan_q(F64.mul(0.25f64, h))
  Ty.EK_curve{G.GV_cc{G.Cc{c0, w, KS.cross(m, w), r}}, G.Dom{F64.neg(t), t}}

def arc_wide(+c0: V.Point, +n: V.Dir, +pa: V.Point, +span: F64) -> Ty.EdgeKind:
  arc_mid(c0, Bool.pick(V.Dir, F64.is_lt(span, 0.0f64), KS.dscale(F64.neg(1.0f64), n), n), KS.dunit(KS.psub(pa, c0)), KS.dist(pa, c0), F64.mul(0.5f64, F64.abs(span)))

def one_k(ks: List<&2, Ty.EdgeKind>, +k: Ty.EdgeKind) -> Ty.EdgeKind:
  match ks:
    case []: k
    case +h <> t: h

def arc_k(+c0: V.Point, +n: V.Dir, +pa: V.Point, +pb: V.Point, +pm: V.Point) -> Ty.EdgeKind:
  +u = KS.dunit(KS.psub(pa, c0))
  +v = KS.cross(n, u)
  +am = KS.fatan2(KS.dot(KS.psub(pm, c0), v), KS.dot(KS.psub(pm, c0), u))
  +ab = KS.fatan2(KS.dot(KS.psub(pb, c0), v), KS.dot(KS.psub(pb, c0), u))
  +span = F64.add(KS.ang_diff(0.0f64, am), KS.ang_diff(am, ab))
  one_k(GB.arc_rebuild(c0, n, pa, pb, pm), arc_wide(c0, n, pa, span))

def bend_c(c: G.GVal, +a: F64, +b: F64, +k: Ty.EdgeKind, +pa: V.Point, +pb: V.Point, +pm: V.Point) -> Ty.EdgeKind:
  match c:
    case G.GV_cc{w}:
      G.Cc{+c0, +u, +v, r} = w
      arc_k(c0, KS.dunit(KS.cross(u, v)), pa, pb, pm)
    case G.GV_rq{w}:
      G.Rq{+p0, +p1, +p2, w0, +w1, w2} = w
      +m = KS.padd(p0, 0.5f64, KS.psub(p2, p0))
      +q = F64.div(F64.mul(w1, w1), F64.sub(1.0f64, F64.mul(w1, w1)))
      +c0 = KS.padd(m, q, KS.psub(m, p1))
      arc_k(c0, KS.dunit(KS.cross(KS.psub(p0, c0), KS.psub(p1, c0))), pa, pb, pm)
    case G.GV_bz{+w}: GB.bz_rebuild(w, a, b, pa, pb)
    case G.GV_ln{w}: PX.ln_kind(pa, pb)
    case _: k

def piece(+k: Ty.EdgeKind, +a: F64, +b: F64, +pa: V.Point, +pb: V.Point) -> Ty.EdgeKind:
  +w = F64.sub(hi(k), lo(k))
  bend_c(EF.ek_curve(k), F64.add(lo(k), F64.mul(a, w)), F64.add(lo(k), F64.mul(b, w)), k, pa, pb, at_f(k, F64.mul(0.5f64, F64.add(a, b))))

def ring_u(+c0: V.Point, +n: V.Dir, +z: V.Dir, +r: F64) -> Ty.EdgeKind:
  Ty.EK_curve{G.GV_cc{G.Cc{c0, z, KS.cross(n, z), r}}, G.Dom{F64.neg(1.0f64), 1.0f64}}

def ring_n(+c0: V.Point, +n: V.Dir, +r: F64, +p: V.Point) -> Ty.EdgeKind:
  +x = KS.psub(c0, p)
  ring_u(c0, n, KS.dunit(KS.dadd(x, F64.neg(KS.dot(x, n)), n)), r)

def ring_at(c: G.GVal, +k: Ty.EdgeKind, +p: V.Point) -> Ty.EdgeKind:
  match c:
    case G.GV_cc{w}:
      G.Cc{+c0, +u, +v, +r} = w
      ring_n(c0, KS.dunit(KS.cross(u, v)), r, p)
    case _: k

def ln_c(c: G.GVal) -> Bool:
  match c:
    case G.GV_ln{w}: True{}
    case G.GV_cc{w}: True{}
    case G.GV_rq{w}: True{}
    case G.GV_bz{w}: True{}
    case _: False{}

def able(k: Ty.EdgeKind) -> Bool:
  match k:
    case Ty.EK_curve{+c, d}: ln_c(c)
    case Ty.EK_degenerate{}: False{}

def reshape(+e: Ty.Edge, +pa: V.Point, +pb: V.Point) -> Ty.EdgeKind:
  +k = Ty.ed_kind(e)
  Bool.pick(Ty.EdgeKind, closed(e), ring_at(EF.ek_curve(k), k, pa), piece(k, 0.0f64, 1.0f64, pa, pb))

def fits(+k: Ty.EdgeKind, +pa: V.Point, +pb: V.Point) -> Bool:
  Bool.or(Bool.not(able(k)), B4.edge_ends_on_curve(k, pa, pb, 1000n))

def split_ls(ls: List<&2, Lk>, +e: Nat, +n: Nat) -> List<&2, Lk>:
  match ls:
    case []: []
    case +h <> +t:
      +r = split_ls(t, e, n)
      Bool.pick(List<&2, Lk>, Bool.not(Nat.is_eq(lk_e(h), e)), h <> r, Bool.pick(List<&2, Lk>, lk_f(h), h <> Lk{n, True{}} <> r, Lk{n, False{}} <> h <> r))

def split_ll(ls: List<&2, List<&2, Lk>>, +e: Nat, +n: Nat) -> List<&2, List<&2, Lk>>:
  match ls:
    case []: []
    case +h <> +t: split_ls(h, e, n) <> split_ll(t, e, n)

def split_fs(fs: List<&2, Fx>, +e: Nat, +n: Nat) -> List<&2, Fx>:
  match fs:
    case []: []
    case +h <> +t: fx_with(h, split_ll(fx_ls(h), e, n)) <> split_fs(t, e, n)

def set_e(es: List<&2, Ty.Edge>, i: Nat, +e: Ty.Edge) -> List<&2, Ty.Edge>:
  match es:
    case []: []
    case +h <> +t:
      match i:
        case 0n: e <> t
        case 1n+(+j): h <> set_e(t, j, e)

def set_f(fs: List<&2, Fx>, i: Nat, +f: Fx) -> List<&2, Fx>:
  match fs:
    case []: []
    case +h <> +t:
      match i:
        case 0n: f <> t
        case 1n+(+j): h <> set_f(t, j, f)

def nvs(+b: Bod) -> Nat:
  List.length(&2, V.Point, bod_vs(b))

def nes(+b: Bod) -> Nat:
  List.length(&2, Ty.Edge, bod_es(b))

def cut_a(+e: Ty.Edge, +tv: B.Tb<&2, V.Point>, +f: F64, +p: V.Point, +n: Nat) -> Ty.Edge:
  Ty.Ed{0u64, Ty.ed_v0(e), ve(n), piece(Ty.ed_kind(e), 0.0f64, f, pt_at(tv, ev0(e)), p)}

def cut_b(+e: Ty.Edge, +tv: B.Tb<&2, V.Point>, +f: F64, +p: V.Point, +n: Nat) -> Ty.Edge:
  Ty.Ed{0u64, ve(n), Ty.ed_v1(e), piece(Ty.ed_kind(e), f, 1.0f64, p, pt_at(tv, ev1(e)))}

def split_with(b: Bod, +i: Nat, +p: V.Point, +a: Ty.Edge, +c: Ty.Edge) -> Bod:
  Bod{+vs, +es, +fs, +gone} = b
  Bod{List.append(&2, V.Point, vs, [p]), List.append(&2, Ty.Edge, set_e(es, i, a), [c]), split_fs(fs, i, List.length(&2, Ty.Edge, es)), gone}

def split_g(+b: Bod, +i: Nat, +f: F64, +p: V.Point, +e: Ty.Edge, +tv: B.Tb<&2, V.Point>, +n: Nat) -> Bod:
  split_with(b, i, p, cut_a(e, tv, f, p, n), cut_b(e, tv, f, p, n))

def split_e(+b: Bod, +i: Nat, +f: F64, +p: V.Point) -> Bod:
  split_g(b, i, f, p, edge_of(tb_e(b), Lk{i, True{}}), tb_v(b), nvs(b))

type Pin is Data:
  Pin{ ok: Bool, v: Nat, b: Bod }

def pin_ok(p: Pin) -> Bool:
  Pin{+ok, v, b} = p
  ok

def pin_v(p: Pin) -> Nat:
  Pin{ok, +v, b} = p
  v

def pin_b(p: Pin) -> Bod:
  Pin{ok, v, +b} = p
  b

def pin_on(on: Bool, +b: Bod, +i: Nat, +h: Hit, +p: V.Point) -> Pin:
  match on:
    case False{}: Pin{False{}, 0n, b}
    case True{}: Pin{True{}, nvs(b), split_e(b, i, hit_f(h), p)}

def seen_v(ls: List<&2, Lk>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, V.Point>, +p: V.Point) -> List<&2, Nat>:
  match ls:
    case []: []
    case +l <> +t:
      +i = tail(te, l)
      List.append(&2, Nat, Bool.pick(List<&2, Nat>, near(pt_at(tv, i), p), [i], []), seen_v(t, te, tv, p))

type Best is Data:
  Best{ i: Nat, h: Hit }

def best_h(b: Best) -> Hit:
  Best{i, +h} = b
  h

def best_i(b: Best) -> Nat:
  Best{+i, h} = b
  i

def best_on(ls: List<&2, Lk>, +te: B.Tb<&2, Ty.Edge>, +p: V.Point, +w: Best) -> Best:
  match ls:
    case []: w
    case +l <> +t:
      +h = find_on(Ty.ed_kind(edge_of(te, l)), p)
      best_on(t, te, p, Bool.pick(Best, F64.is_lt(hit_d(h), hit_d(best_h(w))), Best{lk_e(l), h}, w))

def pin_cut(+b: Bod, +w: Best, +p: V.Point) -> Pin:
  pin_on(F64.is_le(hit_d(best_h(w)), F64.mul(1.0e-6f64, reach(p))), b, best_i(w), best_h(w), p)

def pin_v0(vs: List<&2, Nat>, +ls: List<&2, Lk>, +b: Bod, +p: V.Point) -> Pin:
  match vs:
    case +v <> t: Pin{True{}, v, b}
    case []: pin_cut(b, best_on(ls, tb_e(b), p, Best{0n, Hit{0.0f64, 1.0e300f64}}), p)

def pin_at(+ls: List<&2, Lk>, +b: Bod, +p: V.Point) -> Pin:
  pin_v0(seen_v(ls, tb_e(b), tb_v(b), p), ls, b, p)

def nth_f(fs: List<&2, Fx>, i: Nat) -> Fx:
  match fs:
    case []: fx0()
    case +h <> +t:
      match i:
        case 0n: h
        case 1n+(+j): nth_f(t, j)

def nth_l(ls: List<&2, List<&2, Lk>>, i: Nat) -> List<&2, Lk>:
  match ls:
    case []: []
    case +h <> +t:
      match i:
        case 0n: h
        case 1n+(+j): nth_l(t, j)

def but_l(ls: List<&2, List<&2, Lk>>, i: Nat) -> List<&2, List<&2, Lk>>:
  match ls:
    case []: []
    case +h <> +t:
      match i:
        case 0n: t
        case 1n+(+j): h <> but_l(t, j)

def off_e(ls: List<&2, Lk>, +e: Nat) -> List<&2, Lk>:
  match ls:
    case []: []
    case +h <> +t: List.append(&2, Lk, Bool.pick(List<&2, Lk>, Nat.is_eq(lk_e(h), e), [], [h]), off_e(t, e))

def loop_of(+b: Bod, +fi: Nat, +li: Nat) -> List<&2, Lk>:
  nth_l(fx_ls(nth_f(bod_fs(b), fi)), li)

type Se is Data:
  Se{ l: Lk, p: Nat, q: Nat }

def se_l(s: Se) -> Lk:
  Se{+l, p, q} = s
  l

def se_p(s: Se) -> Nat:
  Se{l, +p, q} = s
  p

def se_q(s: Se) -> Nat:
  Se{l, p, +q} = s
  q

type Wk is Data:
  Wk{ ok: Bool, b: Bod, ss: List<&2, Se> }

def wk_ok(w: Wk) -> Bool:
  Wk{+ok, b, ss} = w
  ok

def wk_b(w: Wk) -> Bod:
  Wk{ok, +b, ss} = w
  b

def wk_ss(w: Wk) -> List<&2, Se>:
  Wk{ok, b, +ss} = w
  ss

def still(on: Bool, +v: Nat, +b: Bod, +ls: List<&2, Lk>, +p: V.Point) -> Pin:
  match on:
    case True{}: Pin{True{}, v, b}
    case False{}: pin_at(ls, b, p)

def move_pin(+b: Bod, +fi: Nat, +li: Nat, +e: Nat, +v: Nat, +m: Mp) -> Pin:
  +p = pt_at(tb_v(b), v)
  +q = mp_pt(m, p)
  still(F64.is_le(KS.dist(p, q), F64.mul(1.0e-9f64, reach(p))), v, b, off_e(loop_of(b, fi, li), e), q)

def with_e(b: Bod, +e: Ty.Edge) -> Bod:
  Bod{+vs, +es, +fs, +gone} = b
  Bod{vs, List.append(&2, Ty.Edge, es, [e]), fs, gone}

def ring_or(+e: Ty.Edge, +k: Ty.EdgeKind, +p: V.Point) -> Ty.EdgeKind:
  Bool.pick(Ty.EdgeKind, closed(e), ring_at(EF.ek_curve(k), k, p), k)

def twin_g(+e: Ty.Edge, +m: Mp, +v0: Nat, +v1: Nat, +p: V.Point, +q: V.Point) -> Ty.Edge:
  Ty.Ed{0u64, ve(v0), ve(v1), ring_or(e, mp_kd(Ty.ed_kind(e), m, p, q), p)}

def twin_e(+b: Bod, +l: Lk, +m: Mp, +v0: Nat, +v1: Nat) -> Ty.Edge:
  twin_g(edge_of(tb_e(b), l), m, v0, v1, pt_at(tb_v(b), v0), pt_at(tb_v(b), v1))

def se_of(+f: Bool, +e: Nat, +v0: Nat, +v1: Nat) -> Se:
  Se{Lk{e, f}, Bool.pick(Nat, f, v0, v1), Bool.pick(Nat, f, v1, v0)}

def seam_3(+b: Bod, +ok: Bool, +ss: List<&2, Se>, +l: Lk, +m: Mp, +v0: Nat, +v1: Nat) -> Wk:
  Wk{ok, with_e(b, twin_e(b, l, m, v0, v1)), List.append(&2, Se, ss, [se_of(lk_f(l), nes(b), v0, v1)])}

def seam_2(p: Pin, +ss: List<&2, Se>, +l: Lk, +m: Mp, +v0: Nat) -> Wk:
  Pin{+ok, +v1, +b} = p
  seam_3(b, ok, ss, l, m, v0, v1)

def seam_1(ok: Bool, +p: Pin, +w: Wk, +fi: Nat, +li: Nat, +l: Lk, +m: Mp, +v1: Nat) -> Wk:
  match ok:
    case False{}: Wk{False{}, wk_b(w), wk_ss(w)}
    case True{}: seam_2(move_pin(pin_b(p), fi, li, lk_e(l), v1, m), wk_ss(w), l, m, pin_v(p))

def seam_e(+w: Wk, +fi: Nat, +li: Nat, +l: Lk, +m: Mp, +e: Ty.Edge) -> Wk:
  +p = move_pin(wk_b(w), fi, li, lk_e(l), ev0(e), m)
  seam_1(Bool.and(wk_ok(w), pin_ok(p)), p, w, fi, li, l, m, ev1(e))

def seams(ms: List<&2, Mp>, +w: Wk, +fi: Nat, +li: Nat, +l: Lk) -> Wk:
  match ms:
    case []: w
    case +m <> +t: seams(t, seam_e(w, fi, li, l, m, edge_of(tb_e(wk_b(w)), l)), fi, li, l)

def by_p(ss: List<&2, Se>, +v: Nat) -> List<&2, Se>:
  match ss:
    case []: []
    case +h <> +t: List.append(&2, Se, Bool.pick(List<&2, Se>, Nat.is_eq(se_p(h), v), [h], []), by_p(t, v))

def by_q(ss: List<&2, Se>, +v: Nat) -> List<&2, Se>:
  match ss:
    case []: []
    case +h <> +t: List.append(&2, Se, Bool.pick(List<&2, Se>, Nat.is_eq(se_q(h), v), [h], []), by_q(t, v))

def one_s(ss: List<&2, Se>) -> Se:
  match ss:
    case []: Se{lk0(), 0n, 0n}
    case +h <> t: h

def two_s(ss: List<&2, Se>) -> Se:
  match ss:
    case []: Se{lk0(), 0n, 0n}
    case h <> +t: one_s(t)

def on_q(ss: List<&2, Se>, +v: Nat, +n: Nat) -> Bool:
  match ss:
    case []: Nat.is_lt(0n, n)
    case +h <> +t: on_q(t, v, Nat.add(n, Bool.pick(Nat, Nat.is_eq(se_q(h), v), 1n, 0n)))

def on_p(ss: List<&2, Se>, +v: Nat, +n: Nat) -> Bool:
  match ss:
    case []: Nat.is_lt(0n, n)
    case +h <> +t: on_p(t, v, Nat.add(n, Bool.pick(Nat, Nat.is_eq(se_p(h), v), 1n, 0n)))

def push_l(acc: List<&2, List<&2, Lk>>, +l: List<&2, Lk>) -> List<&2, List<&2, Lk>>:
  match l:
    case []: acc
    case +h <> +t: List.reverse(&2, Lk, h <> t) <> acc

def cuts(ls: List<&2, Lk>, +te: B.Tb<&2, Ty.Edge>, +ss: List<&2, Se>, +qs: Bool, +cur: List<&2, Lk>, +acc: List<&2, List<&2, Lk>>) -> List<&2, List<&2, Lk>>:
  match ls:
    case []: List.reverse(&2, List<&2, Lk>, push_l(acc, cur))
    case +h <> +t:
      +v = head(te, h)
      +hit = Bool.pick(Bool, qs, on_q(ss, v, 0n), on_p(ss, v, 0n))
      cuts(t, te, ss, qs, Bool.pick(List<&2, Lk>, hit, [], h <> cur), Bool.pick(List<&2, List<&2, Lk>>, hit, push_l(acc, h <> cur), acc))

def first_v(ls: List<&2, Lk>, +te: B.Tb<&2, Ty.Edge>) -> Nat:
  match ls:
    case []: 0n
    case +h <> t: tail(te, h)

def last_v(ls: List<&2, Lk>, +te: B.Tb<&2, Ty.Edge>, +v: Nat) -> Nat:
  match ls:
    case []: v
    case +h <> +t: last_v(t, te, head(te, h))

def y_for(ys: List<&2, List<&2, Lk>>, +te: B.Tb<&2, Ty.Edge>, +a: Nat, +b: Nat) -> List<&2, Lk>:
  match ys:
    case []: []
    case +h <> +t: Bool.pick(List<&2, Lk>, Bool.and(Nat.is_eq(first_v(h, te), a), Nat.is_eq(last_v(h, te, 0n), b)), h, y_for(t, te, a, b))

def strip(+s: Se, +x: List<&2, Lk>, +n: Se, +y: List<&2, Lk>) -> List<&2, Lk>:
  se_l(s) <> List.append(&2, Lk, x, flip(se_l(n)) <> y)

def strips_x(xs: List<&2, List<&2, Lk>>, +ys: List<&2, List<&2, Lk>>, +te: B.Tb<&2, Ty.Edge>, +ss: List<&2, Se>) -> List<&2, List<&2, Lk>>:
  match xs:
    case []: []
    case +x <> +t:
      +s = one_s(by_q(ss, first_v(x, te)))
      +n = one_s(by_q(ss, last_v(x, te, 0n)))
      strip(s, x, n, y_for(ys, te, se_p(n), se_p(s))) <> strips_x(t, ys, te, ss)

def strips_y(ys: List<&2, List<&2, Lk>>, +te: B.Tb<&2, Ty.Edge>, +ss: List<&2, Se>) -> List<&2, List<&2, Lk>>:
  match ys:
    case []: []
    case +y <> +t: strip(one_s(by_p(ss, last_v(y, te, 0n))), [], one_s(by_p(ss, first_v(y, te))), y) <> strips_y(t, te, ss)

def strips_n(ys: List<&2, List<&2, Lk>>, +te: B.Tb<&2, Ty.Edge>, +ss: List<&2, Se>) -> List<&2, List<&2, Lk>>:
  match ys:
    case +h <> +t: strips_y(h <> t, te, ss)
    case []: [strip(one_s(ss), [], two_s(ss), []), strip(two_s(ss), [], one_s(ss), [])]

def strips(xs: List<&2, List<&2, Lk>>, +ys: List<&2, List<&2, Lk>>, +te: B.Tb<&2, Ty.Edge>, +ss: List<&2, Se>) -> List<&2, List<&2, Lk>>:
  match xs:
    case +h <> +t: strips_x(h <> t, ys, te, ss)
    case []: strips_n(ys, te, ss)

def turn(+o: V.Point, +a: V.Dir, +r: V.Point, +p: V.Point) -> F64:
  +d = KS.psub(p, o)
  +e = KS.psub(r, o)
  +g = KS.fatan2(KS.dot(KS.cross(e, d), a), F64.sub(KS.dot(e, d), F64.mul(KS.dot(e, a), KS.dot(d, a))))
  Bool.pick(F64, F64.is_lt(g, 0.0f64), F64.add(g, 6.283185307179586f64), g)

def spots(n: Nat, +k: Ty.EdgeKind, +o: V.Point, +a: V.Dir, +r: V.Point) -> List<&2, F64>:
  match n:
    case 0n: []
    case 1n+(+m): turn(o, a, r, at_f(k, F64.div(U64.to_f64(U64.from_nat(m)), 16.0f64))) <> spots(m, k, o, a, r)

def spots_l(ls: List<&2, Lk>, +te: B.Tb<&2, Ty.Edge>, +o: V.Point, +a: V.Dir, +r: V.Point) -> List<&2, F64>:
  match ls:
    case []: []
    case +h <> +t: List.append(&2, F64, spots(17n, Ty.ed_kind(edge_of(te, h)), o, a, r), spots_l(t, te, o, a, r))

def spots_ll(ls: List<&2, List<&2, Lk>>, +te: B.Tb<&2, Ty.Edge>, +o: V.Point, +a: V.Dir, +r: V.Point) -> List<&2, F64>:
  match ls:
    case []: []
    case +h <> +t: List.append(&2, F64, spots_l(h, te, o, a, r), spots_ll(t, te, o, a, r))

def gap(xs: List<&2, F64>, +x: F64, +g: F64) -> F64:
  match xs:
    case []: g
    case +h <> +t: gap(t, x, F64.min(g, F64.abs(F64.sub(h, x))))

def pick_t(cs: List<&2, F64>, +xs: List<&2, F64>, +w: F64, +g: F64) -> F64:
  match cs:
    case []: w
    case +h <> +t:
      +d = gap(xs, h, 0.3f64)
      pick_t(t, xs, Bool.pick(F64, F64.is_lt(g, d), h, w), F64.max(g, d))

def cut_t(+xs: List<&2, F64>) -> F64:
  pick_t([3.141592653589793f64, 2.8f64, 3.5f64, 2.5f64, 3.8f64, 2.2f64, 4.1f64, 1.9f64, 4.4f64, 1.6f64, 4.7f64, 1.3f64, 5.0f64], xs, 3.141592653589793f64, 0.0f64)

def axis_m(+o: V.Point, +a: V.Dir, +t: F64) -> Mp:
  +half = F64.is_eq(t, 3.141592653589793f64)
  Mp{o, a, Bool.pick(F64, half, F64.neg(1.0f64), KS.fcos(t)), Bool.pick(F64, half, 0.0f64, KS.fsin(t)), 1.0f64, 0.0f64}

def tube_m(n: Nat, +o: V.Point, +a: V.Dir, +big: F64, +r: F64, +p: V.Point) -> List<&2, Mp>:
  match n:
    case 0n: []
    case 1n+(+m):
      +d = KS.psub(p, o)
      +h = KS.dot(d, a)
      +w = KS.dist(p, KS.padd(o, h, a))
      +g = F64.add(KS.fatan2(h, F64.sub(w, big)), F64.mul(1.5707963267948966f64, U64.to_f64(U64.from_nat(1n+m))))
      Mp{o, a, 1.0f64, 0.0f64, F64.div(F64.add(big, F64.mul(r, KS.fcos(g))), w), F64.sub(F64.mul(r, KS.fsin(g)), h)} <> tube_m(m, o, a, big, r, p)

type Fd is Data:
  Fd{ hit: Bool, b: Bod }

def with_fs(b: Bod, +fs: List<&2, Fx>) -> Bod:
  Bod{+vs, +es, fs0, +gone} = b
  Bod{vs, es, fs, gone}

def put_fs(fs: List<&2, Fx>, +b: Bod, +fi: Nat) -> Bod:
  match fs:
    case []: b
    case +h <> +t: with_fs(b, List.append(&2, Fx, set_f(bod_fs(b), fi, h), t))

def mid_t(xs: List<&2, F64>) -> F64:
  match xs:
    case []: 0.0f64
    case +a <> +t:
      match t:
        case []: a
        case b <> +u: mid_t(u)

def mine(hs: List<&2, List<&2, Lk>>, +te: B.Tb<&2, Ty.Edge>, +o: V.Point, +a: V.Dir, +r: V.Point, +t: F64, +low: Bool) -> List<&2, List<&2, Lk>>:
  match hs:
    case []: []
    case +h <> +u:
      +sm = F64.is_lt(mid_t(spots_l(h, te, o, a, r)), t)
      List.append(&2, List<&2, Lk>, Bool.pick(List<&2, List<&2, Lk>>, Bool.pick(Bool, low, sm, Bool.not(sm)), [h], []), mine(u, te, o, a, r, t, low))

def is_s(ss: List<&2, Se>, +e: Nat, +n: Nat) -> Bool:
  match ss:
    case []: Nat.is_lt(0n, n)
    case +h <> +t: is_s(t, e, Nat.add(n, Bool.pick(Nat, Nat.is_eq(lk_e(se_l(h)), e), 1n, 0n)))

def free_l(ls: List<&2, Lk>, +ss: List<&2, Se>) -> List<&2, Lk>:
  match ls:
    case []: []
    case +h <> +t: List.append(&2, Lk, Bool.pick(List<&2, Lk>, is_s(ss, lk_e(h), 0n), [], [h]), free_l(t, ss))

def side_of(+l: List<&2, Lk>, +te: B.Tb<&2, Ty.Edge>, +ss: List<&2, Se>, +o: V.Point, +a: V.Dir, +r: V.Point, +t: F64) -> Bool:
  F64.is_lt(mid_t(spots_l(free_l(l, ss), te, o, a, r)), t)

def give(fs: List<&2, List<&2, Lk>>, +f: Fx, +hs: List<&2, List<&2, Lk>>, +te: B.Tb<&2, Ty.Edge>, +ss: List<&2, Se>, +o: V.Point, +a: V.Dir, +r: V.Point, +t: F64) -> List<&2, Fx>:
  match fs:
    case []: []
    case +h <> +u: fx_with(f, h <> mine(hs, te, o, a, r, t, side_of(h, te, ss, o, a, r, t))) <> give(u, f, hs, te, ss, o, a, r, t)

type Cn is Data:
  Cn{ o: V.Point, a: V.Dir, r: V.Point, t: F64, n: Nat }

def fold_w(+ls: List<&2, List<&2, Lk>>, +f: Fx, +b: Bod, +fi: Nat, +li: Nat, +te: B.Tb<&2, Ty.Edge>, +ss: List<&2, Se>, c: Cn) -> Fd:
  Cn{+o, +a, +r, +t, +n} = c
  Fd{Nat.is_eq(List.length(&2, List<&2, Lk>, ls), n), put_fs(give(ls, f, but_l(fx_ls(f), li), te, ss, o, a, r, t), b, fi)}

def fold_p(+p: Pt3, +te: B.Tb<&2, Ty.Edge>, +ss: List<&2, Se>) -> List<&2, List<&2, Lk>>:
  strips(cuts(px(p), te, ss, True{}, [], []), cuts(py(p), te, ss, False{}, [], []), te, ss)

def fold_v(+f: Fx, +te: B.Tb<&2, Ty.Edge>, +b: Bod, +ss: List<&2, Se>, +fi: Nat, +li: Nat, +e: Nat, +c: Cn) -> Fd:
  fold_w(fold_p(part3(nth_l(fx_ls(f), li), e, 0n, Pt3{[], [], []}), te, ss), f, b, fi, li, te, ss, c)

def folded(ok: Bool, +w: Wk, +b0: Bod, +fi: Nat, +li: Nat, +e: Nat, +c: Cn) -> Fd:
  match ok:
    case False{}: Fd{False{}, b0}
    case True{}: fold_v(nth_f(bod_fs(wk_b(w)), fi), tb_e(wk_b(w)), wk_b(w), wk_ss(w), fi, li, e, c)

def seam_0(+l: Lk, +e: Ty.Edge) -> Se:
  se_of(lk_f(l), lk_e(l), ev0(e), ev1(e))

def run_fold(ms: List<&2, Mp>, +b: Bod, +fi: Nat, +li: Nat, +l: Lk, +c: Cn) -> Fd:
  +w = seams(ms, Wk{True{}, b, [seam_0(l, edge_of(tb_e(b), l))]}, fi, li, l)
  folded(wk_ok(w), w, b, fi, li, lk_e(l), c)

def by_ax(+t: F64, +b: Bod, +fi: Nat, +li: Nat, +l: Lk, +o: V.Point, +a: V.Dir, +r: V.Point) -> Fd:
  run_fold([axis_m(o, a, t)], b, fi, li, l, Cn{o, a, r, t, 2n})

def by_way(tube: Bool, +b: Bod, +fi: Nat, +li: Nat, +l: Lk, +o: V.Point, +a: V.Dir, +big: F64, +tr: F64, +r: V.Point, +hs: List<&2, List<&2, Lk>>) -> Fd:
  match tube:
    case True{}: run_fold(tube_m(3n, o, a, big, tr, r), b, fi, li, l, Cn{o, a, r, 0.0f64, 4n})
    case False{}: by_ax(cut_t(spots_ll(hs, tb_e(b), o, a, r)), b, fi, li, l, o, a, r)

def swept(+g: F64) -> Bool:
  Bool.and(F64.is_lt(1.0e-6f64, g), F64.is_lt(g, 6.283184f64))

def fold_u(+b: Bod, +fi: Nat, +li: Nat, +l: Lk, +o: V.Point, +a: V.Dir, +f: KS.SF, +k: Ty.EdgeKind, +hs: List<&2, List<&2, Lk>>) -> Fd:
  by_way(swept(turn(o, a, at_f(k, 0.25f64), at_f(k, 0.75f64))), b, fi, li, l, o, a, KS.sf_r(f), KS.sf_r2(f), at_f(k, 0.25f64), hs)

def fold_t(+b: Bod, +fi: Nat, +li: Nat, +l: Lk, +f: KS.SF, +hs: List<&2, List<&2, Lk>>) -> Fd:
  fold_u(b, fi, li, l, KS.sf_o(f), KS.dunit(KS.sf_a(f)), f, Ty.ed_kind(edge_of(tb_e(b), l)), hs)

def fold_s(+b: Bod, +fi: Nat, +li: Nat, +l: Lk) -> Fd:
  fold_t(b, fi, li, l, KS.sf_of(fx_s(nth_f(bod_fs(b), fi))), but_l(fx_ls(nth_f(bod_fs(b), fi)), li))

def full(xs: List<&2, Lk>) -> List<&2, List<&2, Lk>>:
  match xs:
    case []: []
    case +h <> +t: [h <> t]

def drop_e(b: Bod, +e: Nat) -> Bod:
  Bod{+vs, +es, +fs, +gone} = b
  Bod{vs, es, fs, e <> gone}

def open_g(+x: Fx, +p: Pt3, +b: Bod, +fi: Nat, +li: Nat, +l: Lk) -> Fd:
  Fd{True{}, drop_e(put_fs([fx_with(x, List.append(&2, List<&2, Lk>, full(px(p)), List.append(&2, List<&2, Lk>, full(py(p)), but_l(fx_ls(x), li))))], b, fi), lk_e(l))}

def open_x(+x: Fx, +b: Bod, +fi: Nat, +li: Nat, +l: Lk) -> Fd:
  open_g(x, part3(nth_l(fx_ls(x), li), lk_e(l), 0n, Pt3{[], [], []}), b, fi, li, l)

def open_s(+b: Bod, +fi: Nat, +li: Nat, +l: Lk) -> Fd:
  open_x(nth_f(bod_fs(b), fi), b, fi, li, l)

def fold_k(cyl: Bool, +b: Bod, +fi: Nat, +li: Nat, +l: Lk) -> Fd:
  match cyl:
    case True{}: open_s(b, fi, li, l)
    case False{}: fold_s(b, fi, li, l)

def round_k(+k: U64) -> Bool:
  Bool.or(Bool.or(U64.is_eq(k, KS.k_cyl()), U64.is_eq(k, KS.k_cone())), Bool.or(U64.is_eq(k, KS.k_sph()), U64.is_eq(k, KS.k_tor())))

type Sm is Data:
  Sm{ li: Nat, l: Lk }

def seam_l(ls: List<&2, Lk>, +i: Nat) -> List<&2, Sm>:
  match ls:
    case []: []
    case +h <> t: [Sm{i, h}]

def seam_in(ls: List<&2, List<&2, Lk>>, +i: Nat) -> List<&2, Sm>:
  match ls:
    case []: []
    case +h <> +t: List.append(&2, Sm, seam_l(twins(h, h), i), seam_in(t, Nat.add(i, 1n)))

def fold_m(ss: List<&2, Sm>, +b: Bod, +fi: Nat) -> Fd:
  match ss:
    case []: Fd{False{}, b}
    case Sm{+li, +l} <> t: fold_k(U64.is_eq(KS.sf_kind(KS.sf_of(fx_s(nth_f(bod_fs(b), fi)))), KS.k_cyl()), b, fi, li, l)

def fold_at(on: Bool, +b: Bod, +fi: Nat, +f: Fx) -> Fd:
  match on:
    case False{}: Fd{False{}, b}
    case True{}: fold_m(seam_in(fx_ls(f), 0n), b, fi)

def fold_f(+b: Bod, +fi: Nat) -> Fd:
  +f = nth_f(bod_fs(b), fi)
  fold_at(round_k(KS.sf_kind(KS.sf_of(fx_s(f)))), b, fi, f)

def fd_hit(r: Fd) -> Bool:
  Fd{+hit, b} = r
  hit

def fd_b(r: Fd) -> Bod:
  Fd{hit, +b} = r
  b

def next_f(+hit: Bool, +fi: Nat) -> Nat:
  Bool.pick(Nat, hit, fi, Nat.add(fi, 1n))

def mend(fuel: Nat, go: Bool, +b: Bod, +fi: Nat) -> Bod:
  match fuel:
    case 0n: b
    case 1n+(+m):
      match go:
        case False{}: b
        case True{}:
          +r = fold_f(b, fi)
          +j = next_f(fd_hit(r), fi)
          mend(m, Nat.is_lt(j, List.length(&2, Fx, bod_fs(fd_b(r)))), fd_b(r), j)

def fit_e(ok: Bool, +e: Ty.Edge, +pa: V.Point, +pb: V.Point) -> Ty.Edge:
  match ok:
    case True{}: e
    case False{}: Ty.Ed{0u64, Ty.ed_v0(e), Ty.ed_v1(e), reshape(e, pa, pb)}

def fit_1(+e: Ty.Edge, +pa: V.Point, +pb: V.Point) -> Ty.Edge:
  fit_e(fits(Ty.ed_kind(e), pa, pb), e, pa, pb)

def fit_es(es: List<&2, Ty.Edge>, +tv: B.Tb<&2, V.Point>) -> List<&2, Ty.Edge>:
  match es:
    case []: []
    case +h <> +t: fit_1(h, pt_at(tv, ev0(h)), pt_at(tv, ev1(h))) <> fit_es(t, tv)

def loose(es: List<&2, Ty.Edge>, +tv: B.Tb<&2, V.Point>, +i: Nat) -> List<&2, Nat>:
  match es:
    case []: []
    case +h <> +t: List.append(&2, Nat, Bool.pick(List<&2, Nat>, fits(Ty.ed_kind(h), pt_at(tv, ev0(h)), pt_at(tv, ev1(h))), [], [i]), loose(t, tv, Nat.add(i, 1n)))

def halve(xs: List<&2, Nat>, +b: Bod) -> Bod:
  match xs:
    case []: b
    case +i <> +t: halve(t, split_e(b, i, 0.5f64, at_f(Ty.ed_kind(edge_of(tb_e(b), Lk{i, True{}})), 0.5f64)))

def with_es(b: Bod, +es: List<&2, Ty.Edge>) -> Bod:
  Bod{+vs, es0, +fs, +gone} = b
  Bod{vs, es, fs, gone}

def tight(fuel: Nat, xs: List<&2, Nat>, +b: Bod) -> Bod:
  match fuel:
    case 0n: b
    case 1n+(+m):
      match xs:
        case []: b
        case +h <> +t:
          +c = halve(h <> t, b)
          +d = with_es(c, fit_es(bod_es(c), tb_v(c)))
          tight(m, loose(bod_es(d), tb_v(d), 0n), d)

def snug(+b: Bod) -> Bod:
  +d = with_es(b, fit_es(bod_es(b), tb_v(b)))
  tight(4n, loose(bod_es(d), tb_v(d), 0n), d)

def under(xs: List<&2, Nat>, +i: Nat, +n: Nat) -> Nat:
  match xs:
    case []: n
    case +h <> +t: under(t, i, Nat.add(n, Bool.pick(Nat, Nat.is_lt(h, i), 1n, 0n)))

def has(xs: List<&2, Nat>, +i: Nat, +hit: Bool) -> Bool:
  match xs:
    case []: hit
    case +h <> +t: has(t, i, Bool.or(hit, Nat.is_eq(h, i)))

def used_v(es: List<&2, Ty.Edge>, +gone: List<&2, Nat>, +i: Nat, +v: Nat, +hit: Bool) -> Bool:
  match es:
    case []: hit
    case +h <> +t: used_v(t, gone, Nat.add(i, 1n), v, Bool.or(hit, Bool.and(Bool.or(Nat.is_eq(ev0(h), v), Nat.is_eq(ev1(h), v)), Bool.not(has(gone, i, False{})))))

def orphan(+v: Nat, +es: List<&2, Ty.Edge>, +gone: List<&2, Nat>, +acc: List<&2, Nat>) -> List<&2, Nat>:
  Bool.pick(List<&2, Nat>, Bool.or(has(acc, v, False{}), used_v(es, gone, 0n, v, False{})), acc, v <> acc)

def orphans(gs: List<&2, Nat>, +gone: List<&2, Nat>, +es: List<&2, Ty.Edge>, +te: B.Tb<&2, Ty.Edge>, +acc: List<&2, Nat>) -> List<&2, Nat>:
  match gs:
    case []: acc
    case +h <> +t:
      +e = edge_of(te, Lk{h, True{}})
      orphans(t, gone, es, te, orphan(ev1(e), es, gone, orphan(ev0(e), es, gone, acc)))

def out_v(vs: List<&2, V.Point>, +off: List<&2, Nat>, +i: Nat) -> List<&2, Ty.Vertex>:
  match vs:
    case []: []
    case +h <> +t: List.append(&2, Ty.Vertex, Bool.pick(List<&2, Ty.Vertex>, has(off, i, False{}), [], [Ty.Vx{0u64, h}]), out_v(t, off, Nat.add(i, 1n)))

def low(+off: List<&2, Nat>, +i: Nat) -> Nat:
  Nat.sub(i, under(off, i, 0n))

def out_e(es: List<&2, Ty.Edge>, +off: List<&2, Nat>, +gone: List<&2, Nat>, +i: Nat) -> List<&2, Ty.Edge>:
  match es:
    case []: []
    case +h <> +t: List.append(&2, Ty.Edge, Bool.pick(List<&2, Ty.Edge>, has(gone, i, False{}), [], [Ty.Ed{0u64, ve(low(off, ev0(h))), ve(low(off, ev1(h))), Ty.ed_kind(h)}]), out_e(t, off, gone, Nat.add(i, 1n)))

def out_ce(ls: List<&2, Lk>, +gone: List<&2, Nat>) -> List<&2, Ty.Coedge>:
  match ls:
    case []: []
    case +h <> +t: Ty.Ce{0u64, Ty.HE{low(gone, lk_e(h)), 0u64}, lk_f(h), G.GV_ts{G.Ts{V.V2{0.0f64, 0.0f64}, V.V2{0.0f64, 0.0f64}}}} <> out_ce(t, gone)

def out_ces(ls: List<&2, List<&2, Lk>>, +gone: List<&2, Nat>) -> List<&2, Ty.Coedge>:
  match ls:
    case []: []
    case +h <> +t: List.append(&2, Ty.Coedge, out_ce(h, gone), out_ces(t, gone))

def out_fce(fs: List<&2, Fx>, +gone: List<&2, Nat>) -> List<&2, Ty.Coedge>:
  match fs:
    case []: []
    case +h <> +t: List.append(&2, Ty.Coedge, out_ces(fx_ls(h), gone), out_fce(t, gone))

def hcs(ls: List<&2, Lk>, +i: Nat) -> List<&2, Ty.HCoedge>:
  match ls:
    case []: []
    case h <> +t: Ty.HC{i, 0u64} <> hcs(t, Nat.add(i, 1n))

def out_lp(ls: List<&2, List<&2, Lk>>, +i: Nat, +k: Ty.LoopKind) -> List<&2, Ty.Loop>:
  match ls:
    case []: []
    case +h <> +t: Ty.Lp{0u64, hcs(h, i), k} <> out_lp(t, Nat.add(i, List.length(&2, Lk, h)), Ty.LK_inner{})

def count(ls: List<&2, List<&2, Lk>>, +n: Nat) -> Nat:
  match ls:
    case []: n
    case +h <> +t: count(t, Nat.add(n, List.length(&2, Lk, h)))

def out_lps(fs: List<&2, Fx>, +i: Nat) -> List<&2, Ty.Loop>:
  match fs:
    case []: []
    case +h <> +t: List.append(&2, Ty.Loop, out_lp(fx_ls(h), i, Ty.LK_outer{}), out_lps(t, count(fx_ls(h), i)))

def hls(ls: List<&2, List<&2, Lk>>, +i: Nat) -> List<&2, Ty.HLoop>:
  match ls:
    case []: []
    case h <> +t: Ty.HL{i, 0u64} <> hls(t, Nat.add(i, 1n))

def fx_same(f: Fx) -> Bool:
  Fx{s, +same, sh, ls} = f
  same

def out_f(fs: List<&2, Fx>, +i: Nat) -> List<&2, Ty.Face>:
  match fs:
    case []: []
    case +h <> +t: Ty.Fa{0u64, fx_s(h), hls(fx_ls(h), i), fx_same(h), 0.0f64, 0.0f64} <> out_f(t, Nat.add(i, List.length(&2, List<&2, Lk>, fx_ls(h))))

def hfs(fs: List<&2, Fx>, +s: Nat, +i: Nat) -> List<&2, Ty.HFace>:
  match fs:
    case []: []
    case +h <> +t: List.append(&2, Ty.HFace, Bool.pick(List<&2, Ty.HFace>, Nat.is_eq(fx_sh(h), s), [Ty.HF{i, 0u64}], []), hfs(t, s, Nat.add(i, 1n)))

def out_s(ss: List<&2, Ty.Shell>, +fs: List<&2, Fx>, +i: Nat) -> List<&2, Ty.Shell>:
  match ss:
    case []: []
    case Ty.Sh{g, xs, +k} <> +t: Ty.Sh{0u64, hfs(fs, i, 0n), k} <> out_s(t, fs, Nat.add(i, 1n))

def built(+b: Bod, +br: Ty.Brep) -> Ty.Brep:
  +off = orphans(bod_gone(b), bod_gone(b), bod_es(b), tb_e(b), [])
  LB.seal(Ty.Br{out_v(bod_vs(b), off, 0n), out_e(bod_es(b), off, bod_gone(b), 0n), out_fce(bod_fs(b), bod_gone(b)), out_lps(bod_fs(b), 0n),
    out_f(bod_fs(b), 0n), out_s(Ty.brep_shs(br), bod_fs(b), 0n), Ty.brep_sos(br), Ty.brep_top(br), Ty.brep_stamp(br)})

def in_v(vs: List<&2, Ty.Vertex>) -> List<&2, V.Point>:
  match vs:
    case []: []
    case Ty.Vx{g, +p} <> +t: p <> in_v(t)

def ce_lk(+c: Ty.Coedge) -> Lk:
  Lk{Ty.he_idx(Ty.ce_edge(c)), Ty.ce_fwd(c)}

def in_l(cs: List<&2, Ty.HCoedge>, +tc: B.Tb<&2, Ty.Coedge>) -> List<&2, Lk>:
  match cs:
    case []: []
    case Ty.HC{+i, g} <> +t: ce_lk(B.tb_get(Ty.Coedge, tc, U32.from_nat(i))) <> in_l(t, tc)

def lp_cs(l: Ty.Loop) -> List<&2, Ty.HCoedge>:
  Ty.Lp{g, +cs, k} = l
  cs

def in_ls(ls: List<&2, Ty.HLoop>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>) -> List<&2, List<&2, Lk>>:
  match ls:
    case []: []
    case Ty.HL{+i, g} <> +t: in_l(lp_cs(B.tb_get(Ty.Loop, tl, U32.from_nat(i))), tc) <> in_ls(t, tl, tc)

def in_sh(fs: List<&2, Ty.HFace>, +i: Nat, +hit: Bool) -> Bool:
  match fs:
    case []: hit
    case Ty.HF{+j, g} <> +t: in_sh(t, i, Bool.or(hit, Nat.is_eq(i, j)))

def shell_of(ss: List<&2, Ty.Shell>, +i: Nat, +k: Nat, +w: Nat) -> Nat:
  match ss:
    case []: w
    case Ty.Sh{g, +xs, sk} <> +t: shell_of(t, i, Nat.add(k, 1n), Bool.pick(Nat, in_sh(xs, i, False{}), k, w))

def in_f(fs: List<&2, Ty.Face>, +i: Nat, +ss: List<&2, Ty.Shell>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>) -> List<&2, Fx>:
  match fs:
    case []: []
    case Ty.Fa{g, +s, +ls, +same, slv, sla} <> +t: Fx{s, same, shell_of(ss, i, 0n, 0n), in_ls(ls, tl, tc)} <> in_f(t, Nat.add(i, 1n), ss, tl, tc)

def bod_of(+b: Ty.Brep) -> Bod:
  +tl = B.tb_of(Ty.Loop, Ty.brep_lps(b), Ty.Lp{0u64, [], Ty.LK_outer{}})
  +tc = B.tb_of(Ty.Coedge, Ty.brep_ces(b), Ty.Ce{0u64, Ty.HE{0n, 0u64}, True{}, Ty.surf_zero()})
  Bod{in_v(Ty.brep_vs(b)), Ty.brep_es(b), in_f(Ty.brep_fas(b), 0n, Ty.brep_shs(b), tl, tc), []}

def is_rq(k: Ty.EdgeKind) -> Bool:
  match k:
    case Ty.EK_curve{G.GV_rq{w}, d}: True{}
    case _: False{}

def short_k(+e: Ty.Edge, +k: Ty.EdgeKind) -> Ty.Edge:
  Bool.pick(Ty.Edge, is_rq(k), Ty.Ed{0u64, Ty.ed_v0(e), Ty.ed_v1(e), k}, e)

def short_e(on: Bool, +e: Ty.Edge, +tv: B.Tb<&2, V.Point>) -> Ty.Edge:
  match on:
    case False{}: e
    case True{}: short_k(e, piece(Ty.ed_kind(e), 0.0f64, 1.0f64, pt_at(tv, ev0(e)), pt_at(tv, ev1(e))))

def arc_open(+e: Ty.Edge) -> Bool:
  Bool.and(ring_k(Ty.ed_kind(e)), Bool.not(Nat.is_eq(ev0(e), ev1(e))))

def short_es(es: List<&2, Ty.Edge>, +tv: B.Tb<&2, V.Point>) -> List<&2, Ty.Edge>:
  match es:
    case []: []
    case +h <> +t: short_e(arc_open(h), h, tv) <> short_es(t, tv)

def has_sph(fs: List<&2, Fx>, +hit: Bool) -> Bool:
  match fs:
    case []: hit
    case +h <> +t: has_sph(t, Bool.or(hit, U64.is_eq(KS.sf_kind(KS.sf_of(fx_s(h))), KS.k_sph())))

def any_arc(es: List<&2, Ty.Edge>, +hit: Bool) -> Bool:
  match es:
    case []: hit
    case +h <> +t: any_arc(t, Bool.or(hit, arc_open(h)))

def arcs(+b: Bod) -> Bod:
  Bool.pick(Bod, has_sph(bod_fs(b), False{}), with_es(b, short_es(bod_es(b), tb_v(b))), b)

def drop_g(+s: KS.SF, +p: V.Point, +g: V.Dir) -> V.Point:
  +f = KS.sf_f(s, p)
  +w = KS.dot(g, g)
  Bool.pick(V.Point, Bool.or(F64.is_eq(f, 0.0f64), F64.is_le(w, 1.0e-200f64)), p, KS.padd(p, F64.neg(F64.div(f, w)), g))

def drop_on(+s: KS.SF, +p: V.Point) -> V.Point:
  drop_g(s, p, KS.sf_grad(s, p))

def off_by(+s: KS.SF, +p: V.Point) -> F64:
  KS.dist(drop_on(s, p), p)

def is_bad(+s: KS.SF, +p: V.Point) -> Bool:
  +d = off_by(s, p)
  Bool.and(F64.is_lt(F64.mul(2.0e-10f64, reach(p)), d), F64.is_lt(d, F64.mul(1.0e-4f64, reach(p))))

def bad_l(ls: List<&2, Lk>, +s: KS.SF, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, V.Point>) -> List<&2, Nat>:
  match ls:
    case []: []
    case +h <> +t:
      +v = tail(te, h)
      List.append(&2, Nat, Bool.pick(List<&2, Nat>, is_bad(s, pt_at(tv, v)), [v], []), bad_l(t, s, te, tv))

def bad_ll(ls: List<&2, List<&2, Lk>>, +s: KS.SF, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, V.Point>) -> List<&2, Nat>:
  match ls:
    case []: []
    case +h <> +t: List.append(&2, Nat, bad_l(h, s, te, tv), bad_ll(t, s, te, tv))

def known(+k: U64) -> Bool:
  Bool.or(round_k(k), U64.is_eq(k, KS.k_plane()))

def bad_f(on: Bool, +f: Fx, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, V.Point>) -> List<&2, Nat>:
  match on:
    case False{}: []
    case True{}: bad_ll(fx_ls(f), KS.sf_of(fx_s(f)), te, tv)

def bad_fs(fs: List<&2, Fx>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, V.Point>) -> List<&2, Nat>:
  match fs:
    case []: []
    case +h <> +t: List.append(&2, Nat, bad_f(known(KS.sf_kind(KS.sf_of(fx_s(h)))), h, te, tv), bad_fs(t, te, tv))

def on_loop(ls: List<&2, Lk>, +v: Nat, +te: B.Tb<&2, Ty.Edge>, +hit: Bool) -> Bool:
  match ls:
    case []: hit
    case +h <> +t: on_loop(t, v, te, Bool.or(hit, Nat.is_eq(tail(te, h), v)))

def touches(ls: List<&2, List<&2, Lk>>, +v: Nat, +te: B.Tb<&2, Ty.Edge>, +hit: Bool) -> Bool:
  match ls:
    case []: hit
    case +h <> +t: touches(t, v, te, Bool.or(hit, on_loop(h, v, te, False{})))

def round_v(fs: List<&2, Fx>, +v: Nat, +te: B.Tb<&2, Ty.Edge>) -> List<&2, KS.SF>:
  match fs:
    case []: []
    case +h <> +t:
      +s = KS.sf_of(fx_s(h))
      List.append(&2, KS.SF, Bool.pick(List<&2, KS.SF>, Bool.and(known(KS.sf_kind(s)), touches(fx_ls(h), v, te, False{})), [s], []), round_v(t, v, te))

def drops(ss: List<&2, KS.SF>, +p: V.Point) -> V.Point:
  match ss:
    case []: p
    case +h <> +t: drops(t, drop_on(h, p))

def settle(n: Nat, +ss: List<&2, KS.SF>, +p: V.Point) -> V.Point:
  match n:
    case 0n: p
    case 1n+(+m): settle(m, ss, drops(ss, p))

def set_v(vs: List<&2, V.Point>, i: Nat, +p: V.Point) -> List<&2, V.Point>:
  match vs:
    case []: []
    case +h <> +t:
      match i:
        case 0n: p <> t
        case 1n+(+j): h <> set_v(t, j, p)

def polish_v(xs: List<&2, Nat>, +vs: List<&2, V.Point>, +fs: List<&2, Fx>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, V.Point>, +done: List<&2, Nat>) -> List<&2, V.Point>:
  match xs:
    case []: vs
    case +h <> +t:
      +old = has(done, h, False{})
      polish_v(t, Bool.pick(List<&2, V.Point>, old, vs, set_v(vs, h, settle(60n, round_v(fs, h, te), pt_at(tv, h)))), fs, te, tv, Bool.pick(List<&2, Nat>, old, done, h <> done))

def with_vs(b: Bod, +vs: List<&2, V.Point>) -> Bod:
  Bod{vs0, +es, +fs, +gone} = b
  Bod{vs, es, fs, gone}

def polish(+b: Bod, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, V.Point>) -> Bod:
  with_vs(b, polish_v(bad_fs(bod_fs(b), te, tv), bod_vs(b), bod_fs(b), te, tv, []))

def flat_c(c: G.GVal, +s: KS.SF, +d: G.Dom, +k: Ty.EdgeKind) -> Ty.EdgeKind:
  match c:
    case G.GV_bz{G.Bz{+p, +q, +r, +w}}: Ty.EK_curve{G.GV_bz{G.Bz{p, drop_on(s, q), drop_on(s, r), w}}, d}
    case _: k

def flat_e(+e: Ty.Edge, +s: KS.SF) -> Ty.Edge:
  +k = Ty.ed_kind(e)
  Ty.Ed{0u64, Ty.ed_v0(e), Ty.ed_v1(e), flat_c(EF.ek_curve(k), s, dom_k(k), k)}

def bz_c(c: G.GVal) -> Bool:
  match c:
    case G.GV_bz{w}: True{}
    case _: False{}

def flat_l(ls: List<&2, Lk>, +s: KS.SF, +es: List<&2, Ty.Edge>, +te: B.Tb<&2, Ty.Edge>) -> List<&2, Ty.Edge>:
  match ls:
    case []: es
    case +h <> +t:
      +e = edge_of(te, h)
      flat_l(t, s, Bool.pick(List<&2, Ty.Edge>, bz_c(EF.ek_curve(Ty.ed_kind(e))), set_e(es, lk_e(h), flat_e(e, s)), es), te)

def flat_ll(ls: List<&2, List<&2, Lk>>, +s: KS.SF, +es: List<&2, Ty.Edge>, +te: B.Tb<&2, Ty.Edge>) -> List<&2, Ty.Edge>:
  match ls:
    case []: es
    case +h <> +t: flat_ll(t, s, flat_l(h, s, es, te), te)

def flat_f(on: Bool, +f: Fx, +es: List<&2, Ty.Edge>) -> List<&2, Ty.Edge>:
  match on:
    case False{}: es
    case True{}: flat_ll(fx_ls(f), KS.sf_of(fx_s(f)), es, B.tb_of(Ty.Edge, es, e0()))

def has_bz(es: List<&2, Ty.Edge>, +hit: Bool) -> Bool:
  match es:
    case []: hit
    case +h <> +t: has_bz(t, Bool.or(hit, bz_c(EF.ek_curve(Ty.ed_kind(h)))))

def flat_fs(fs: List<&2, Fx>, +es: List<&2, Ty.Edge>) -> List<&2, Ty.Edge>:
  match fs:
    case []: es
    case +h <> +t: flat_fs(t, flat_f(U64.is_eq(KS.sf_kind(KS.sf_of(fx_s(h))), KS.k_plane()), h, es))

def flatten(+b: Bod) -> Bod:
  Bool.pick(Bod, has_bz(bod_es(b), False{}), with_es(b, flat_fs(bod_fs(b), bod_es(b))), b)

def polished(+b: Bod) -> Bod:
  polish(b, tb_e(b), tb_v(b))

def none_n(xs: List<&2, Nat>) -> Bool:
  match xs:
    case []: True{}
    case _ <> _: False{}

def none_s(xs: List<&2, Sm>) -> Bool:
  match xs:
    case []: True{}
    case _ <> _: False{}

def neat(fs: List<&2, Fx>, +ok: Bool) -> Bool:
  match fs:
    case []: ok
    case +h <> +t: neat(t, Bool.and(ok, Bool.or(Bool.not(round_k(KS.sf_kind(KS.sf_of(fx_s(h))))), none_s(seam_in(fx_ls(h), 0n)))))

def heal_go(ok: Bool, +b: Bod, +br: Ty.Brep) -> Ty.Brep:
  match ok:
    case True{}: B8.xf_sl(br)
    case False{}: built(arcs(flatten(snug(polished(mend(100000n, True{}, polished(b), 0n))))), br)

def heal(+br: Ty.Brep) -> Ty.Brep:
  +b = bod_of(br)
  heal_go(Bool.and(Bool.and(neat(bod_fs(b), True{}), Bool.not(Bool.and(has_sph(bod_fs(b), False{}), any_arc(bod_es(b), False{})))), Bool.and(none_n(loose(bod_es(b), tb_v(b), 0n)), none_n(bad_fs(bod_fs(b), tb_e(b), tb_v(b))))), b, br)
