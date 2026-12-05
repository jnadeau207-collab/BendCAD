import Base
import ../c06/xp.bend as X
import ../c06/prof.bend as F
import ../c06/iv.bend as I
import ./sheet.bend as SH

type GB is Data:
  GB{ up: Bool, r: X.Xp, l: X.Xp }

type LG is Data:
  LG{ p: SH.P2, e: SH.P2, q: SH.P2, f: SH.P2 }

type BD is Data:
  BD{ c: SH.P2, rb: X.Xp, rt: X.Xp, up: Bool }

type CH is Data:
  CH{ lg: List<&2, LG>, bd: List<&2, BD> }

def gb_up(+b: GB) -> Bool:
  GB{+up, r, l} = b
  up

def gb_r(+b: GB) -> X.Xp:
  GB{up, +r, l} = b
  r

def gb_l(+b: GB) -> X.Xp:
  GB{up, r, +l} = b
  l

def lft(+k: U64) -> U64:
  U64.mod(U64.add(k, 1u64), 4u64)

def rgt(+k: U64) -> U64:
  U64.mod(U64.add(k, 3u64), 4u64)

def mv(+p: SH.P2, +k: U64, +s: X.Xp) -> SH.P2:
  SH.P2{+x, +y} = p
  match k:
    case 0u64: SH.P2{SH.xa(x, s), y}
    case 1u64: SH.P2{x, SH.xa(y, s)}
    case 2u64: SH.P2{SH.xs(x, s), y}
    case _: SH.P2{x, SH.xs(y, s)}

def leg_of(+p: SH.P2, +k: U64, +l: X.Xp, +t: X.Xp) -> LG:
  +e = mv(p, k, l)
  LG{p, e, mv(p, lft(k), t), mv(e, lft(k), t)}

def walk(bs: List<&2, GB>, +p: SH.P2, +k: U64, +l: X.Xp, +t: X.Xp, +lg: List<&2, LG>, +bd: List<&2, BD>) -> CH:
  match bs:
    case []: CH{leg_of(p, k, l, t) <> lg, bd}
    case +b <> +r:
      +e = mv(p, k, l)
      +li = leg_of(p, k, l, t)
      +up = gb_up(b)
      +rr = gb_r(b)
      +ro = SH.xa(rr, t)
      +rad = Bool.pick(X.Xp, up, ro, rr)
      +c = Bool.pick(SH.P2, up, mv(e, lft(k), ro), mv(e, rgt(k), rr))
      walk(r, mv(c, k, rad), Bool.pick(U64, up, lft(k), rgt(k)), gb_l(b), t, li <> lg, BD{c, rad, Bool.pick(X.Xp, up, rr, ro), up} <> bd)

def rev_lg(xs: List<&2, LG>, +acc: List<&2, LG>) -> List<&2, LG>:
  match xs:
    case []: acc
    case +x <> +r: rev_lg(r, x <> acc)

def rev_bd(xs: List<&2, BD>, +acc: List<&2, BD>) -> List<&2, BD>:
  match xs:
    case []: acc
    case +x <> +r: rev_bd(r, x <> acc)

def ch_of(+t: X.Xp, +l0: X.Xp, +bs: List<&2, GB>) -> CH:
  walk(bs, SH.P2{SH.x0(), SH.x0()}, 0u64, l0, t, [], [])

def ch_lg(+c: CH) -> List<&2, LG>:
  CH{+lg, bd} = c
  lg

def ch_bd(+c: CH) -> List<&2, BD>:
  CH{lg, +bd} = c
  bd

def bd_cx(+b: BD) -> X.Xp:
  BD{+c, rb, rt, up} = b
  SH.P2{+x, y} = c
  x

def bd_cy(+b: BD) -> X.Xp:
  BD{+c, rb, rt, up} = b
  SH.P2{x, +y} = c
  y

def bd_rb(+b: BD) -> X.Xp:
  BD{c, +rb, rt, up} = b
  rb

def bd_rt(+b: BD) -> X.Xp:
  BD{c, rb, +rt, up} = b
  rt

def bd_up(+b: BD) -> Bool:
  BD{c, rb, rt, +up} = b
  up

def bot_pts(lg: List<&2, LG>) -> List<&2, SH.P2>:
  match lg:
    case []: []
    case +x <> +r:
      LG{+p, +e, q, f} = x
      p <> e <> bot_pts(r)

def top_pts(lg: List<&2, LG>) -> List<&2, SH.P2>:
  match lg:
    case []: []
    case +x <> +r:
      LG{p, e, +q, +f} = x
      f <> q <> top_pts(r)

def two(+i: Nat) -> Nat:
  Nat.mul(2n, i)

def bot_segs(lg: List<&2, LG>, bd: List<&2, BD>, +i: Nat) -> List<&2, SH.Sg>:
  match lg:
    case []: []
    case +x <> +r:
      match bd:
        case []: [SH.sln(two(i), Nat.add(two(i), 1n))]
        case +b <> +bt: SH.sln(two(i), Nat.add(two(i), 1n)) <> SH.sar(Nat.add(two(i), 1n), bd_cx(b), bd_cy(b), bd_rb(b), Nat.add(two(i), 2n), bd_up(b)) <> bot_segs(r, bt, Nat.add(i, 1n))

def top_segs(lg: List<&2, LG>, bd: List<&2, BD>, +a: Nat) -> List<&2, SH.Sg>:
  match lg:
    case []: []
    case +x <> +r:
      match bd:
        case []: [SH.sln(a, Nat.add(a, 1n))]
        case +b <> +bt: SH.sln(a, Nat.add(a, 1n)) <> SH.sar(Nat.add(a, 1n), bd_cx(b), bd_cy(b), bd_rt(b), Nat.add(a, 2n), Bool.not(bd_up(b))) <> top_segs(r, bt, Nat.add(a, 2n))

def nbends(bs: List<&2, GB>) -> Nat:
  List.length(&2, GB, bs)

def prof(+t: X.Xp, +l0: X.Xp, +bs: List<&2, GB>) -> SH.PR:
  +c = ch_of(t, l0, bs)
  +rl = ch_lg(c)
  +rb = ch_bd(c)
  +fl = rev_lg(rl, [])
  +fb = rev_bd(rb, [])
  +n = nbends(bs)
  +m = Nat.add(two(n), 1n)
  SH.PR{List.append(&2, SH.P2, bot_pts(fl), top_pts(rl)),
    List.append(&2, SH.Sg, bot_segs(fl, fb, 0n), SH.sln(m, Nat.add(m, 1n)) <> List.append(&2, SH.Sg, top_segs(rl, rb, Nat.add(m, 1n)), [SH.sln(Nat.add(two(m), 1n), 0n)]))}

def legs_ev(bs: List<&2, GB>, +e: X.Env) -> List<&2, F64>:
  match bs:
    case []: []
    case +b <> +r: X.xp_ev(gb_l(b), e) <> legs_ev(r, e)

def rads_ev(bs: List<&2, GB>, +e: X.Env) -> List<&2, F64>:
  match bs:
    case []: []
    case +b <> +r: X.xp_ev(gb_r(b), e) <> rads_ev(r, e)

def fsum(xs: List<&2, F64>, +acc: F64) -> F64:
  match xs:
    case []: acc
    case +x <> +r: fsum(r, F64.add(acc, x))

def all_pos_zz(xs: List<&2, F64>, zz: Bool) -> Bool:
  match xs:
    case []: zz
    case +x <> +r:
      match zz:
        case False{}: False{}
        case True{}: all_pos_zz(r, Bool.and(F64.is_eq(x, x), Bool.and(F64.is_lt(0.0f64, x), F64.is_lt(x, 1.0e300f64))))

def all_pos(xs: List<&2, F64>) -> Bool:
  all_pos_zz(xs, True{})

def all_rt_zz(xs: List<&2, F64>, zz: Bool, +t: F64) -> Bool:
  match xs:
    case []: zz
    case +x <> +r:
      match zz:
        case False{}: False{}
        case True{}: all_rt_zz(r, F64.is_le(F64.mul(SH.rt_min(), t), x), t)

def all_rt(xs: List<&2, F64>, +t: F64) -> Bool:
  all_rt_zz(xs, True{}, t)

def bend_area(rs: List<&2, F64>, +t: F64, +acc: F64) -> F64:
  match rs:
    case []: acc
    case +r <> +tl: bend_area(tl, t, F64.add(acc, F64.mul(F64.mul(0.25f64, SH.pi()), F64.mul(t, F64.add(F64.mul(2.0f64, r), t)))))

def vol(+t: X.Xp, +w: X.Xp, +l0: X.Xp, +bs: List<&2, GB>, +e: X.Env) -> F64:
  +tt = X.xp_ev(t, e)
  +ls = {X.xp_ev(l0, e) <> legs_ev(bs, e) : List<&2, F64>}
  F64.mul(X.xp_ev(w, e), F64.add(F64.mul(tt, fsum(ls, 0.0f64)), bend_area(rads_ev(bs, e), tt, 0.0f64)))

def gate(+t: X.Xp, +w: X.Xp, +l0: X.Xp, +bs: List<&2, GB>, +e: X.Env) -> SH.GR:
  +tt = X.xp_ev(t, e)
  +sz = {X.xp_ev(t, e) <> X.xp_ev(w, e) <> X.xp_ev(l0, e) <> List.append(&2, F64, legs_ev(bs, e), rads_ev(bs, e)) : List<&2, F64>}
  Bool.pick(SH.GR, Bool.not(all_pos(sz)), SH.GR_no{"sheet-needs-positive-sizes", "give finite positive values for the thickness, width, every leg and every radius"},
    Bool.pick(SH.GR, Nat.is_lt(32n, nbends(bs)), SH.GR_no{"sheet-too-many-bends", "split the part: a sheet holds at most 32 bends"},
      Bool.pick(SH.GR, Bool.not(all_rt(rads_ev(bs, e), tt)), SH.GR_no{"bend-radius-too-tight", "keep every inner radius at least the thickness (certified R/T bound 1.0)"},
        SH.GR_ok{})))

type GRW is Data:
  GRW{ i: Nat, up: Bool, r: F64, lo: F64, hi: F64 }

def rows_go(bs: List<&2, GB>, +e: X.Env, +t: F64, +klo: F64, +khi: F64, +i: Nat) -> List<&2, GRW>:
  match bs:
    case []: []
    case +b <> +r:
      +rr = X.xp_ev(gb_r(b), e)
      +a = SH.allow_i(90u64, rr, t, klo, khi)
      GRW{i, gb_up(b), rr, I.i_lo(a), I.i_hi(a)} <> rows_go(r, e, t, klo, khi, Nat.add(i, 1n))

def row_s(+g: GRW) -> String:
  GRW{+i, +up, +r, +lo, +hi} = g
  "bend " ++ Nat.show(i) ++ " " ++ Bool.pick(String, up, "up", "down") ++ " deg 90 r " ++ F64.show(r) ++ " allowance [" ++ F64.show(lo) ++ ", " ++ F64.show(hi) ++ "] certified\n"

def rows_s(gs: List<&2, GRW>) -> String:
  match gs:
    case []: ""
    case +g <> +r: row_s(g) ++ rows_s(r)

def rows_iv(gs: List<&2, GRW>, +acc: I.I) -> I.I:
  match gs:
    case []: acc
    case +g <> +r:
      GRW{i, up, rr, +lo, +hi} = g
      rows_iv(r, I.iadd(acc, I.I{lo, hi}))

def legs_iv(xs: List<&2, F64>, +acc: I.I) -> I.I:
  match xs:
    case []: acc
    case +x <> +r: legs_iv(r, I.iadd(acc, I.ipt(x)))

def fl_s(xs: List<&2, F64>, +sep: String) -> String:
  match xs:
    case []: ""
    case +x <> +r: sep ++ F64.show(x) ++ fl_s(r, ", ")

def flat_rep(+id: U64, +sid: U64, +t: X.Xp, +w: X.Xp, +l0: X.Xp, +bs: List<&2, GB>, +e: X.Env, +klo: F64, +khi: F64) -> String:
  +tt = X.xp_ev(t, e)
  +ls = {X.xp_ev(l0, e) <> legs_ev(bs, e) : List<&2, F64>}
  +rs = rows_go(bs, e, tt, klo, khi, 0n)
  +dv = rows_iv(rs, legs_iv(ls, I.ipt(0.0f64)))
  +dlo = I.i_lo(dv)
  +dhi = I.i_hi(dv)
  "flat node " ++ U64.show(id) ++ " sheet " ++ U64.show(sid) ++ " bends " ++ Nat.show(nbends(bs)) ++ " thickness " ++ F64.show(tt) ++ "\n" ++
    rows_s(rs) ++ "legs [" ++ fl_s(ls, "") ++ "]\ndeveloped [" ++ F64.show(dlo) ++ ", " ++ F64.show(dhi) ++ "] certified\nblank " ++
    F64.show(F64.mul(0.5f64, F64.add(dlo, dhi))) ++ " " ++ F64.show(X.xp_ev(w, e)) ++ "\n"
