import Base
import ../c01/types.bend as V
import ../k1/sf.bend as KS
import ../c16/skin.bend as SK
import ./prof.bend as F

type Ru is Data:
  Ru{ ln: Bool, a: V.Vec2, b: V.Vec2, c: V.Vec2, r: F64, t: F64, d: F64 }

type Ls is Data:
  Ls{ ok: Bool, cs: List<&2, SK.Sc> }

type Wr is Data:
  Wr{ rs: List<&2, Ru>, f: SK.Fr }

type Bst is Data:
  Bst{ rs: List<&2, Ru>, m: F64 }

def v2(+x: F64, +y: F64) -> V.Vec2:
  V.V2{x, y}

def pc_a(p: F.Pc) -> V.Vec2:
  match p:
    case F.P_ln{ax, ay, bx, by}: v2(ax, ay)
    case F.P_ar{ax, ay, px, py, w, bx, by}: v2(ax, ay)

def pc_b(p: F.Pc) -> V.Vec2:
  match p:
    case F.P_ln{ax, ay, bx, by}: v2(bx, by)
    case F.P_ar{ax, ay, px, py, w, bx, by}: v2(bx, by)

def pcs_a(ps: List<&2, F.Pc>) -> V.Vec2:
  match ps:
    case []: v2(0.0f64, 0.0f64)
    case p <> t: pc_a(p)

def pcs_b(ps: List<&2, F.Pc>, +z: V.Vec2) -> V.Vec2:
  match ps:
    case []: z
    case p <> t: pcs_b(t, pc_b(p))

def ang(+c: V.Vec2, +p: V.Vec2) -> F64:
  KS.fatan2(F64.sub(V.v2_y(p), V.v2_y(c)), F64.sub(V.v2_x(p), V.v2_x(c)))

def pos_turn(+d: F64) -> F64:
  Bool.pick(F64, F64.is_lt(1.0e-9f64, d), d, F64.add(d, KS.two_pi()))

def turn(ccw: Bool, +t0: F64, +t1: F64) -> F64:
  match ccw:
    case True{}: pos_turn(F64.sub(t1, t0))
    case False{}: F64.neg(pos_turn(F64.sub(t0, t1)))

def arc_ru(+c: V.Vec2, +r: F64, +ccw: Bool, +a: V.Vec2, +b: V.Vec2) -> Ru:
  Ru{False{}, a, b, c, r, ang(c, a), turn(ccw, ang(c, a), ang(c, b))}

def sg_ru(s: F.Sg) -> Ru:
  match s:
    case F.G_ln{+p}: Ru{True{}, pc_a(p), pc_b(p), v2(0.0f64, 0.0f64), 0.0f64, 0.0f64, 0.0f64}
    case F.G_ar{cx, cy, r, ccw, +ps}: arc_ru(v2(cx, cy), r, ccw, pcs_a(ps), pcs_b(ps, v2(0.0f64, 0.0f64)))

def sgs_ru(ss: List<&2, F.Sg>) -> List<&2, Ru>:
  match ss:
    case []: []
    case s <> t: sg_ru(s) <> sgs_ru(t)

def on_circ(+c: V.Vec2, +r: F64, +t: F64) -> V.Vec2:
  v2(F64.add(V.v2_x(c), F64.mul(r, KS.fcos(t))), F64.add(V.v2_y(c), F64.mul(r, KS.fsin(t))))

def quarters(+c: V.Vec2, +r: F64) -> List<&2, Ru>:
  +x = V.v2_x(c)
  +y = V.v2_y(c)
  +e = v2(F64.add(x, r), y)
  +n = v2(x, F64.add(y, r))
  +w = v2(F64.sub(x, r), y)
  +s = v2(x, F64.sub(y, r))
  [arc_ru(c, r, True{}, e, n), arc_ru(c, r, True{}, n, w), arc_ru(c, r, True{}, w, s), arc_ru(c, r, True{}, s, e)]

def ru_rev(u: Ru) -> Ru:
  Ru{ln, a, b, c, r, +t, +d} = u
  Ru{ln, b, a, c, r, F64.add(t, d), F64.neg(d)}

def rus_rev(us: List<&2, Ru>, +acc: List<&2, Ru>) -> List<&2, Ru>:
  match us:
    case []: acc
    case u <> t: rus_rev(t, ru_rev(u) <> acc)

def ru_a(u: Ru) -> V.Vec2:
  Ru{ln, a, b, c, r, t, d} = u
  a

def ru_ln(u: Ru) -> Bool:
  Ru{ln, a, b, c, r, t, d} = u
  ln

def ru_in(ln: Bool, +a: V.Vec2, +b: V.Vec2, +c: V.Vec2, +r: F64, +t: F64, +d: F64, +s: F64) -> V.Vec2:
  match ln:
    case True{}:
      v2(F64.add(V.v2_x(a), F64.mul(s, F64.sub(V.v2_x(b), V.v2_x(a)))), F64.add(V.v2_y(a), F64.mul(s, F64.sub(V.v2_y(b), V.v2_y(a)))))
    case False{}: on_circ(c, r, F64.add(t, F64.mul(s, d)))

def ru_go(n: Nat, +u: Ru, +i: Nat, +k: F64) -> List<&2, V.Vec2>:
  match n:
    case 0n: []
    case 1n+m:
      Ru{ln, +a, +b, +c, +r, +t, +d} = u
      ru_in(ln, a, b, c, r, t, d, F64.div(SK.nf(i), k)) <> ru_go(m, u, Nat.add(i, 1n), k)

def ru_pts(+n: Nat, +u: Ru) -> List<&2, V.Vec2>:
  Ru{ln, +a, +b, c, r, t, d} = u
  a <> List.append(&2, V.Vec2, ru_go(Nat.sub(n, 2n), u, 1n, SK.nf(Nat.sub(n, 1n))), [b])

def cross2(+p: V.Vec2, +q: V.Vec2) -> F64:
  F64.sub(F64.mul(V.v2_x(p), V.v2_y(q)), F64.mul(V.v2_y(p), V.v2_x(q)))

def poly_area(ps: List<&2, V.Vec2>, +p: V.Vec2, +acc: F64) -> F64:
  match ps:
    case []: acc
    case +q <> t: poly_area(t, q, F64.add(acc, cross2(p, q)))

def rus_area(us: List<&2, Ru>, +acc: F64) -> F64:
  match us:
    case []: acc
    case +u <> t: rus_area(t, F64.add(acc, poly_area(ru_pts(5n, u), ru_a(u), 0.0f64)))

def sum_p(us: List<&2, Ru>, +f: SK.Fr, +acc: V.Dir) -> V.Dir:
  match us:
    case []: acc
    case +u <> t: sum_p(t, f, KS.dadd(acc, 1.0f64, KS.psub(SK.place(f, ru_a(u)), SK.pt(0.0f64, 0.0f64, 0.0f64))))

def nru(+us: List<&2, Ru>) -> Nat:
  List.length(&2, Ru, us)

def centre(+us: List<&2, Ru>, +f: SK.Fr) -> V.Point:
  KS.padd(SK.pt(0.0f64, 0.0f64, 0.0f64), F64.div(1.0f64, SK.nf(nru(us))), sum_p(us, f, V.Dr{0.0f64, 0.0f64, 0.0f64}))

def agree(+wa: List<&2, Ru>, +fa: SK.Fr, +wb: List<&2, Ru>, +fb: SK.Fr) -> Bool:
  F64.is_le(0.0f64, F64.mul(F64.mul(rus_area(wa, 0.0f64), rus_area(wb, 0.0f64)), KS.dot(SK.fr_n(fa), SK.fr_n(fb))))

def aim(+f: SK.Fr, +d: V.Dir) -> F64:
  KS.fatan2(KS.dot(d, SK.fr_v(f)), KS.dot(d, SK.fr_u(f)))

def aims(us: List<&2, Ru>, +fa: SK.Fr, +o: V.Point, +fb: SK.Fr) -> List<&2, F64>:
  match us:
    case []: []
    case +u <> t: aim(fb, KS.psub(SK.place(fa, ru_a(u)), o)) <> aims(t, fa, o, fb)

def split_go(ts: List<&2, F64>, +c: V.Vec2, +r: F64, +ccw: Bool, +first: F64, +t0: F64) -> List<&2, Ru>:
  match ts:
    case []: [arc_ru(c, r, ccw, on_circ(c, r, t0), on_circ(c, r, first))]
    case +t1 <> t: arc_ru(c, r, ccw, on_circ(c, r, t0), on_circ(c, r, t1)) <> split_go(t, c, r, ccw, first, t1)

def split_at(ts: List<&2, F64>, +c: V.Vec2, +r: F64, +ccw: Bool) -> List<&2, Ru>:
  match ts:
    case []: []
    case +h <> t: split_go(t, c, r, ccw, h, h)

def split_circ(+wa: List<&2, Ru>, +fa: SK.Fr, +c: V.Vec2, +r: F64, +fb: SK.Fr) -> List<&2, Ru>:
  split_at(aims(wa, fa, centre(wa, fa), fb), c, r, F64.is_le(0.0f64, F64.mul(rus_area(wa, 0.0f64), KS.dot(SK.fr_n(fa), SK.fr_n(fb)))))

def gap2(+a: V.Dir, +b: V.Dir) -> F64:
  +d = KS.dadd(a, F64.neg(1.0f64), b)
  KS.dot(d, d)

def miss(xs: List<&2, Ru>, ys: List<&2, Ru>, +fa: SK.Fr, +oa: V.Point, +fb: SK.Fr, +ob: V.Point, +acc: F64) -> F64:
  match xs ys:
    case +x <> xt +y <> yt:
      miss(xt, yt, fa, oa, fb, ob, F64.add(acc, gap2(KS.psub(SK.place(fa, ru_a(x)), oa), KS.psub(SK.place(fb, ru_a(y)), ob))))
    case _ _: acc

def step(us: List<&2, Ru>) -> List<&2, Ru>:
  match us:
    case []: []
    case u <> t: List.append(&2, Ru, t, [u])

def better(+b: Bst, +us: List<&2, Ru>, +m: F64) -> Bst:
  Bst{+rs, +was} = b
  Bool.pick(Bst, F64.is_lt(m, F64.mul(was, 0.999999999f64)), Bst{us, m}, Bst{rs, was})

def match_go(n: Nat, +wa: List<&2, Ru>, +fa: SK.Fr, +oa: V.Point, +wb: List<&2, Ru>, +fb: SK.Fr, +ob: V.Point, +best: Bst) -> List<&2, Ru>:
  match n:
    case 0n:
      Bst{rs, m} = best
      rs
    case 1n+k: match_go(k, wa, fa, oa, step(wb), fb, ob, better(best, wb, miss(wa, wb, fa, oa, fb, ob, 0.0f64)))

def facing(ok: Bool, +wb: List<&2, Ru>) -> List<&2, Ru>:
  match ok:
    case True{}: wb
    case False{}: rus_rev(wb, [])

def match_to(+wa: List<&2, Ru>, +fa: SK.Fr, +wb: List<&2, Ru>, +fb: SK.Fr) -> List<&2, Ru>:
  match_go(nru(wb), wa, fa, centre(wa, fa), wb, fb, centre(wb, fb), Bst{wb, 1.0e300f64})

def count(+x: Ru, +y: Ru) -> Nat:
  Bool.pick(Nat, Bool.and(ru_ln(x), ru_ln(y)), 2n, 13n)

def pts_go(xs: List<&2, Ru>, ys: List<&2, Ru>) -> List<&2, List<&2, V.Vec2>>:
  match xs ys:
    case +x <> xt +y <> yt: ru_pts(count(x, y), x) <> pts_go(xt, yt)
    case _ _: []

def pair(+wa: List<&2, Ru>, +fa: SK.Fr, +wb: List<&2, Ru>, +fb: SK.Fr) -> Ls:
  Ls{Nat.is_eq(nru(wa), nru(wb)), [SK.Sc{pts_go(wa, wb), fa}, SK.Sc{pts_go(wb, wa), fb}]}

def both(+wa: List<&2, Ru>, +fa: SK.Fr, +wb: List<&2, Ru>, +fb: SK.Fr) -> Ls:
  pair(wa, fa, match_to(wa, fa, facing(agree(wa, fa, wb, fb), wb), fb), fb)

def to_circ(+wa: List<&2, Ru>, +fa: SK.Fr, lb: F.Lp, +fb: SK.Fr) -> Ls:
  match lb:
    case F.K_path{sgs}: both(wa, fa, sgs_ru(sgs), fb)
    case F.K_circ{+cx, +cy, +r}: pair(wa, fa, split_circ(wa, fa, v2(cx, cy), r, fb), fb)

def from_circ(+c: V.Vec2, +r: F64, +fa: SK.Fr, lb: F.Lp, +fb: SK.Fr) -> Ls:
  match lb:
    case F.K_path{+sgs}: pair(split_circ(sgs_ru(sgs), fb, c, r, fa), fa, sgs_ru(sgs), fb)
    case F.K_circ{+cx, +cy, +s}: pair(quarters(c, r), fa, split_circ(quarters(c, r), fa, v2(cx, cy), s, fb), fb)

def sections(la: F.Lp, +fa: SK.Fr, +lb: F.Lp, +fb: SK.Fr) -> Ls:
  match la:
    case F.K_path{sgs}: to_circ(sgs_ru(sgs), fa, lb, fb)
    case F.K_circ{+cx, +cy, +r}: from_circ(v2(cx, cy), r, fa, lb, fb)
