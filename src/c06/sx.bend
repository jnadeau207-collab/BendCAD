import Base
import ./xp.bend as X
import ./prof.bend as F
import ./sketch.bend as SK2
import ./model.bend as M
import ../c16/gsheet.bend as GSH
import ../base/num.bend as N
import ../k2/std.bend as SD

type Sx is Data:
  Sx_a{ s: String }
  Sx_l{ xs: List<&2, Sx> }

type Tk is Data:
  T_o{}
  T_c{}
  T_a{ s: String }

type PS is Data:
  PS{ ok: Bool, xs: List<&2, Sx> }

type NI is Data:
  NI{ name: String, id: U64 }

def ch_kind(+c: U32) -> U64:
  Bool.pick(U64, U32.is_eq(c, 40), 1u64, Bool.pick(U64, U32.is_eq(c, 41), 2u64,
    Bool.pick(U64, Bool.or(U32.is_eq(c, 32), Bool.or(U32.is_eq(c, 9), Bool.or(U32.is_eq(c, 10), U32.is_eq(c, 13)))), 3u64, 0u64)))

def str_rev(s: String, +acc: String) -> String:
  match s:
    case SNil{}: acc
    case SCon{h, t}: str_rev(t, SCon{h, acc})

def flush(cur: String, +acc: List<&2, Tk>) -> List<&2, Tk>:
  match cur:
    case SNil{}: acc
    case SCon{h, t}: T_a{str_rev(SCon{h, t}, SNil{})} <> acc

def chr_code(c: Char) -> U32:
  N.chr_code(c)

type TS is Data:
  TS{ cur: String, acc: List<&2, Tk> }

def tok_at(k: U64, h: Char, +cur: String, +acc: List<&2, Tk>) -> TS:
  match k:
    case 0u64: TS{SCon{h, cur}, acc}
    case 1u64: TS{SNil{}, T_o{} <> flush(cur, acc)}
    case 2u64: TS{SNil{}, T_c{} <> flush(cur, acc)}
    case _: TS{SNil{}, flush(cur, acc)}

def tok_go(s: String, ts: TS) -> List<&2, Tk>:
  match s:
    case SNil{}:
      TS{+cur, +acc} = ts
      List.reverse(&2, Tk, flush(cur, acc))
    case SCon{+h, t}:
      TS{+cur, +acc} = ts
      tok_go(t, tok_at(ch_kind(chr_code(h)), h, cur, acc))

def tokens(+s: String) -> List<&2, Tk>:
  tok_go(s, TS{SNil{}, []})

def fr_add(st: List<&2, List<&2, Sx>>, +x: Sx) -> List<&2, List<&2, Sx>>:
  match st:
    case []: [[x]]
    case f <> t: (x <> f) <> t

def fr_pop(st: List<&2, List<&2, Sx>>) -> List<&2, List<&2, Sx>>:
  match st:
    case []: []
    case f <> t: fr_add(t, Sx_l{List.reverse(&2, Sx, f)})

def st_len(st: List<&2, List<&2, Sx>>) -> Nat:
  List.length(&2, List<&2, Sx>, st)

def st_top(st: List<&2, List<&2, Sx>>) -> List<&2, Sx>:
  match st:
    case []: []
    case f <> t: List.reverse(&2, Sx, f)

def parse_go(ts: List<&2, Tk>, +st: List<&2, List<&2, Sx>>, +ok: Bool) -> PS:
  match ts:
    case []: PS{Bool.and(ok, Nat.is_eq(st_len(st), 1n)), st_top(st)}
    case t <> +r:
      match t:
        case T_o{}: parse_go(r, [] <> st, ok)
        case T_c{}: parse_go(r, fr_pop(st), Bool.and(ok, Nat.is_le(2n, st_len(st))))
        case T_a{s}: parse_go(r, fr_add(st, Sx_a{s}), ok)

def parse(+s: String) -> PS:
  parse_go(tokens(s), [[]], True{})

def show_go(xs: List<&2, Sx>, +first: Bool) -> String:
  match xs:
    case []: ""
    case x <> +t:
      match x:
        case Sx_a{s}: Bool.pick(String, first, "", " ") ++ s ++ show_go(t, False{})
        case Sx_l{ys}: Bool.pick(String, first, "", " ") ++ "(" ++ show_go(ys, True{}) ++ ")" ++ show_go(t, False{})

def sx_show(+x: Sx) -> String:
  show_go([x], True{})

def at(+s: String) -> Sx:
  Sx_a{s}

def ls(+xs: List<&2, Sx>) -> Sx:
  Sx_l{xs}

def sx_s(x: Sx) -> String:
  match x:
    case Sx_a{s}: s
    case Sx_l{xs}: ""

def sx_xs(x: Sx) -> List<&2, Sx>:
  match x:
    case Sx_a{s}: []
    case Sx_l{xs}: xs

def sx_nth(xs: List<&2, Sx>, +i: Nat) -> Sx:
  match xs:
    case []: Sx_l{[]}
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: sx_nth(t, j)

def sx_drop(xs: List<&2, Sx>, +i: Nat) -> List<&2, Sx>:
  match xs:
    case []: []
    case x <> +t:
      match i:
        case 0n: x <> t
        case 1n+j: sx_drop(t, j)

def head_is(+x: Sx, +h: String) -> Bool:
  String.eq(sx_s(sx_nth(sx_xs(x), 0n)), h)

def f_show(+v: F64) -> String:
  N.f_show(v)

def dec(+s: String) -> Maybe<&2, F64>:
  N.dec(s)

def num(+s: String) -> Maybe<&2, F64>:
  N.num(s)

def is_some(m: Maybe<&2, F64>) -> Bool:
  N.is_some(m)

def some_v(m: Maybe<&2, F64>) -> F64:
  N.some_v(m)

def ni_id_of(n: NI) -> U64:
  NI{name, id} = n
  id

def ni_nm_of(n: NI) -> String:
  NI{name, id} = n
  name

def ni_find_zz(ns: List<&2, NI>, done: Bool, +acc: U64, +s: String) -> U64:
  match ns:
    case []: acc
    case +n <> t:
      match done:
        case True{}: acc
        case False{}:
          +hit = String.eq(ni_nm_of(n), s)
          ni_find_zz(t, hit, Bool.pick(U64, hit, ni_id_of(n), acc), s)

def ni_find(ns: List<&2, NI>, +s: String) -> U64:
  ni_find_zz(ns, False{}, 0u64, s)

def ni_name_zz(ns: List<&2, NI>, done: Bool, +acc: String, +id: U64) -> String:
  match ns:
    case []:
      match done:
        case True{}: acc
        case False{}: "p" ++ U64.show(id)
    case +n <> t:
      match done:
        case True{}: acc
        case False{}:
          +hit = U64.is_eq(ni_id_of(n), id)
          ni_name_zz(t, hit, Bool.pick(String, hit, ni_nm_of(n), acc), id)

def ni_name(ns: List<&2, NI>, +id: U64) -> String:
  ni_name_zz(ns, False{}, "", id)

def xp_atom(+s: String, +ns: List<&2, NI>) -> X.Xp:
  Bool.pick(X.Xp, is_some(num(s)), X.X_k{some_v(num(s))}, X.X_p{ni_find(ns, s)})

def xp_ops(+op: String, +n: Nat, +a: X.Xp, +b: X.Xp) -> X.Xp:
  Bool.pick(X.Xp, String.eq(op, "+"), X.X_add{a, b}, Bool.pick(X.Xp, String.eq(op, "-"),
    Bool.pick(X.Xp, Nat.is_eq(n, 2n), X.X_neg{a}, X.X_sub{a, b}),
    Bool.pick(X.Xp, String.eq(op, "*"), X.X_mul{a, b}, Bool.pick(X.Xp, String.eq(op, "/"), X.X_div{a, b},
      X.X_k{F64.nan()}))))

def xp_go(f: Nat, x: Sx, +ns: List<&2, NI>) -> X.Xp:
  match f:
    case 0n: X.X_k{F64.nan()}
    case 1n+(+g):
      match x:
        case Sx_a{s}: xp_atom(s, ns)
        case Sx_l{ys}:
          match ys:
            case []: X.X_k{F64.nan()}
            case h <> +t:
              xp_ops(sx_s(h), Nat.add(List.length(&2, Sx, t), 1n), xp_go(g, sx_nth(t, 0n), ns), xp_go(g, sx_nth(t, 1n), ns))

def to_xp(+x: Sx, +ns: List<&2, NI>) -> X.Xp:
  xp_go(40n, x, ns)

def xp_sx(x: X.Xp, +ns: List<&2, NI>) -> Sx:
  match x:
    case X.X_k{v}: at(f_show(v))
    case X.X_p{id}: at(ni_name(ns, id))
    case X.X_add{a, b}: ls([at("+"), xp_sx(a, ns), xp_sx(b, ns)])
    case X.X_sub{a, b}: ls([at("-"), xp_sx(a, ns), xp_sx(b, ns)])
    case X.X_mul{a, b}: ls([at("*"), xp_sx(a, ns), xp_sx(b, ns)])
    case X.X_div{a, b}: ls([at("/"), xp_sx(a, ns), xp_sx(b, ns)])
    case X.X_neg{a}: ls([at("-"), xp_sx(a, ns)])

def seg_of(+x: Sx, +ns: List<&2, NI>) -> F.Seg:
  +xs = sx_xs(x)
  Bool.pick(F.Seg, head_is(x, "line"), F.S_line{to_xp(sx_nth(xs, 1n), ns), to_xp(sx_nth(xs, 2n), ns)},
    F.S_arc{to_xp(sx_nth(xs, 1n), ns), to_xp(sx_nth(xs, 2n), ns), to_xp(sx_nth(xs, 3n), ns),
      to_xp(sx_nth(xs, 4n), ns), to_xp(sx_nth(xs, 5n), ns), Bool.not(String.eq(sx_s(sx_nth(xs, 6n)), "cw"))})

def segs_of(xs: List<&2, Sx>, +ns: List<&2, NI>) -> List<&2, F.Seg>:
  match xs:
    case []: []
    case x <> t: seg_of(x, ns) <> segs_of(t, ns)

def loop_of(+x: Sx, +ns: List<&2, NI>) -> F.Loop:
  +xs = sx_xs(x)
  Bool.pick(F.Loop, head_is(x, "circle"), F.L_circ{to_xp(sx_nth(xs, 1n), ns), to_xp(sx_nth(xs, 2n), ns), to_xp(sx_nth(xs, 3n), ns)},
    F.L_path{to_xp(sx_nth(xs, 1n), ns), to_xp(sx_nth(xs, 2n), ns), segs_of(sx_drop(xs, 3n), ns)})

def loops_of(xs: List<&2, Sx>, +ns: List<&2, NI>) -> List<&2, F.Loop>:
  match xs:
    case []: []
    case x <> t: loop_of(x, ns) <> loops_of(t, ns)

def rg_of(+x: Sx, +ns: List<&2, NI>) -> F.Region:
  +xs = sx_xs(x)
  F.Rg{loop_of(sx_nth(xs, 1n), ns), loops_of(sx_drop(xs, 2n), ns)}

def rgs_of(xs: List<&2, Sx>, +ns: List<&2, NI>) -> List<&2, F.Region>:
  match xs:
    case []: []
    case x <> t: rg_of(x, ns) <> rgs_of(t, ns)

def hl_of(+x: Sx, +ns: List<&2, NI>) -> M.Hl:
  +xs = sx_xs(x)
  M.Hl{to_xp(sx_nth(xs, 1n), ns), to_xp(sx_nth(xs, 2n), ns), to_xp(sx_nth(xs, 3n), ns)}

def hls_of(xs: List<&2, Sx>, +ns: List<&2, NI>) -> List<&2, M.Hl>:
  match xs:
    case []: []
    case x <> t: hl_of(x, ns) <> hls_of(t, ns)

def hs_k(+s: String) -> U64:
  Bool.pick(U64, String.eq(s, "hole"), 0u64, Bool.pick(U64, String.eq(s, "clearance"), 1u64, Bool.pick(U64, String.eq(s, "counterbore"), 2u64,
    Bool.pick(U64, String.eq(s, "countersink"), 3u64, Bool.pick(U64, String.eq(s, "tapped"), 4u64, Bool.pick(U64, String.eq(s, "dbore"), 6u64, Bool.pick(U64, String.eq(s, "insert"), 7u64, 9u64)))))))

def hs_mod(+xs: List<&2, Sx>) -> Bool:
  String.eq(sx_s(sx_nth(xs, Nat.sub(List.length(&2, Sx, xs), 1n))), "modelled")

def hs_of(+x: Sx, +ns: List<&2, NI>) -> M.Hs:
  +xs = sx_xs(x)
  +h = sx_s(sx_nth(xs, 0n))
  +m = Bool.and(String.eq(h, "tapped"), hs_mod(xs))
  +k = Bool.pick(U64, m, 5u64, hs_k(h))
  +five = Nat.is_eq(List.length(&2, Sx, xs), Bool.pick(Nat, m, 6n, 5n))
  +al = Bool.pick(X.Xp, Nat.is_eq(List.length(&2, Sx, xs), 5n), to_xp(sx_nth(xs, 4n), ns), X.X_k{0.0f64})
  Bool.pick(M.Hs, U64.is_eq(k, 0u64),
    M.Hs{0u64, "", "", to_xp(sx_nth(xs, 1n), ns), to_xp(sx_nth(xs, 2n), ns), to_xp(sx_nth(xs, 3n), ns)}, Bool.pick(M.Hs, U64.is_eq(k, 6u64),
    M.Hs{6u64, sx_s(sx_nth(xs, 1n)), "", to_xp(sx_nth(xs, 2n), ns), to_xp(sx_nth(xs, 3n), ns), al},
    M.Hs{k, Bool.pick(String, U64.is_eq(k, 9u64), h, sx_s(sx_nth(xs, 1n))), Bool.pick(String, five, sx_s(sx_nth(xs, 2n)), ""),
      to_xp(sx_nth(xs, Bool.pick(Nat, five, 3n, 2n)), ns), to_xp(sx_nth(xs, Bool.pick(Nat, five, 4n, 3n)), ns), X.X_k{0.0f64}}))

def hss_of(xs: List<&2, Sx>, +ns: List<&2, NI>) -> List<&2, M.Hs>:
  match xs:
    case []: []
    case x <> t: hs_of(x, ns) <> hss_of(t, ns)

def hs_plain_zz(xs: List<&2, Sx>, zz: Bool) -> Bool:
  match xs:
    case []: zz
    case +x <> t:
      match zz:
        case False{}: False{}
        case True{}: hs_plain_zz(t, head_is(x, "hole"))

def hs_plain(xs: List<&2, Sx>) -> Bool:
  hs_plain_zz(xs, True{})

def u64_m(m: Maybe<&2, U64>) -> U64:
  match m:
    case None{}: 0u64
    case Some{v}: v

def u64_of(+x: Sx) -> U64:
  u64_m(U64.read(sx_s(x)))

def sel_of_sk(iss: Bool, +xs: List<&2, Sx>) -> M.Sel:
  match iss:
    case True{}: M.Sel{u64_of(sx_nth(xs, 1n)), 0n, 3u64, ""}
    case False{}:
      +named = Nat.is_eq(List.length(&2, Sx, xs), 3n)
      M.Sel{u64_of(sx_nth(xs, 1n)), Bool.pick(Nat, named, 0n, U64.to_nat(u64_of(sx_nth(xs, 2n)))),
        Bool.pick(U64, String.eq(sx_s(sx_nth(xs, 3n)), "bottom"), 1u64, 0u64),
        Bool.pick(String, named, sx_s(sx_nth(xs, 2n)), "")}

def sel_of_pl(isp: Bool, +x: Sx, +xs: List<&2, Sx>) -> M.Sel:
  match isp:
    case True{}: M.Sel{u64_of(sx_nth(xs, 1n)), 0n, 2u64, ""}
    case False{}: sel_of_sk(head_is(x, "sketch"), xs)

def sel_of(+x: Sx) -> M.Sel:
  sel_of_pl(head_is(x, "plane"), x, sx_xs(x))

def is_thru(+x: Sx) -> Bool:
  String.eq(sx_s(x), "through")

def axis_of(+s: String) -> U64:
  Bool.pick(U64, String.eq(s, "x"), 0u64, Bool.pick(U64, String.eq(s, "y"), 1u64, Bool.pick(U64, String.eq(s, "z"), 2u64, 9u64)))

def axis_s(+a: U64) -> String:
  Bool.pick(String, U64.is_eq(a, 0u64), "x", Bool.pick(String, U64.is_eq(a, 1u64), "y", Bool.pick(String, U64.is_eq(a, 2u64), "z", "?")))

type SW is Data:
  SW{ ok: Bool, kind: U64, z: X.Xp, deg: U64, rs: List<&2, F.Region>, g: U64, gd: U64, tw: U64, gg: Bool, tt: Bool }

type LP is Data:
  LP{ ok: Bool, tw: U64, cont: U64, tt: Bool, cc: Bool }

def u64_some(m: Maybe<&2, U64>) -> Bool:
  match m:
    case None{}: False{}
    case Some{v}: True{}

def nat_ok(x: Sx) -> Bool:
  match x:
    case Sx_a{s}: u64_some(U64.read(s))
    case Sx_l{xs}: False{}

def sw_kind_s(+s: String) -> U64:
  Bool.pick(U64, String.eq(s, "line"), 1u64, Bool.pick(U64, String.eq(s, "arc"), 2u64, Bool.pick(U64, String.eq(s, "along"), 3u64,
    Bool.pick(U64, String.eq(s, "wall"), 4u64, 0u64))))

def sw_path(x: Sx, +ns: List<&2, NI>) -> SW:
  +ys = sx_xs(x)
  +k = sw_kind_s(sx_s(sx_nth(ys, 0n)))
  +a = sx_nth(ys, 1n)
  +two = Nat.is_eq(List.length(&2, Sx, ys), 2n)
  +along = Bool.and(Bool.or(U64.is_eq(k, 3u64), U64.is_eq(k, 4u64)), Bool.and(two, head_is(a, "path")))
  +ok = Bool.or(along, Bool.or(Bool.and(U64.is_eq(k, 1u64), two), Bool.and(Bool.and(U64.is_eq(k, 2u64), two), nat_ok(a))))
  SW{ok, k, to_xp(a, ns), u64_of(a), Bool.pick(List<&2, F.Region>, along, [F.Rg{loop_of(a, ns), []}], []), 0u64, 0u64, 0u64, False{}, False{}}

def g_inner(x: Sx) -> Sx:
  sx_nth(sx_xs(x), 1n)

def g_code(x: Sx) -> U64:
  +inn = g_inner(x)
  +h = sx_s(sx_nth(sx_xs(inn), 0n))
  Bool.pick(U64, String.eq(h, "line"), 1u64, Bool.pick(U64, Bool.and(String.eq(h, "arc"), nat_ok(sx_nth(sx_xs(inn), 1n))), 2u64, 3u64))

def g_deg(x: Sx) -> U64:
  +inn = g_inner(x)
  Bool.pick(U64, String.eq(sx_s(sx_nth(sx_xs(inn), 0n)), "arc"), u64_of(sx_nth(sx_xs(inn), 1n)), 0u64)

def sw_bad(st: SW) -> SW:
  SW{ok, kind, z, deg, rs, g, gd, tw, gg, tt} = st
  SW{False{}, kind, z, deg, rs, g, gd, tw, gg, tt}

def sw_reg(st: SW, +x: Sx, +ns: List<&2, NI>) -> SW:
  SW{+ok, kind, z, deg, rs, g, gd, tw, +gg, +tt} = st
  SW{Bool.and(ok, Bool.not(Bool.or(gg, tt))), kind, z, deg, List.append(&2, F.Region, rs, [rg_of(x, ns)]), g, gd, tw, gg, tt}

def sw_gui(st: SW, +x: Sx) -> SW:
  SW{+ok, kind, z, deg, rs, g, gd, tw, +gg, tt} = st
  SW{Bool.and(ok, Bool.not(gg)), kind, z, deg, rs, g_code(x), g_deg(x), tw, True{}, tt}

def sw_twi(st: SW, +x: Sx) -> SW:
  SW{+ok, kind, z, deg, rs, g, gd, tw, gg, tt} = st
  +ys = sx_xs(x)
  +n = sx_nth(ys, 1n)
  +good = Bool.and(Bool.not(tt), Bool.and(Nat.is_eq(List.length(&2, Sx, ys), 2n), nat_ok(n)))
  SW{Bool.and(ok, good), kind, z, deg, rs, g, gd, u64_of(n), gg, True{}}

def sw_tag(+x: Sx) -> U64:
  Bool.pick(U64, head_is(x, "region"), 1u64, Bool.pick(U64, head_is(x, "guide"), 2u64, Bool.pick(U64, head_is(x, "twist"), 3u64, 0u64)))

def sw_arm(k: U64, +st: SW, +x: Sx, +ns: List<&2, NI>) -> SW:
  match k:
    case 1u64: sw_reg(st, x, ns)
    case 2u64: sw_gui(st, x)
    case 3u64: sw_twi(st, x)
    case _: sw_bad(st)

def sw_add(st: SW, +x: Sx, +ns: List<&2, NI>) -> SW:
  sw_arm(sw_tag(x), st, x, ns)

def sw_walk(xs: List<&2, Sx>, +st: SW, +ns: List<&2, NI>) -> SW:
  match xs:
    case []: st
    case x <> t: sw_walk(t, sw_add(st, x, ns), ns)

def sw_has(rs: List<&2, F.Region>) -> Bool:
  match rs:
    case []: False{}
    case h <> t: True{}

def sw_line(st: SW) -> M.Op:
  SW{ok, k, z, deg, rs, g, gd, tw, gg, tt} = st
  M.O_sw_line{z, rs, g, gd, tw}

def sw_arc(st: SW) -> M.Op:
  SW{ok, k, z, deg, rs, g, gd, tw, gg, tt} = st
  M.O_sw_arc{deg, rs, g, gd, tw}

def sw_along(st: SW, +wall: Bool) -> M.Op:
  SW{ok, k, z, deg, rs, g, gd, tw, +gg, +tt} = st
  Bool.pick(M.Op, Bool.or(gg, tt), M.O_unk{"sweep"}, M.O_sw_path{rs, wall})

def sw_kind(kind: U64, +st: SW) -> M.Op:
  match kind:
    case 1u64: sw_line(st)
    case 2u64: sw_arc(st)
    case 3u64: sw_along(st, False{})
    case 4u64: sw_along(st, True{})
    case _: M.O_unk{"sweep"}

def sw_knd(st: SW) -> U64:
  SW{ok, kind, z, deg, rs, g, gd, tw, gg, tt} = st
  kind

def sw_ok(ok: Bool, +st: SW) -> M.Op:
  match ok:
    case False{}: M.O_unk{"sweep"}
    case True{}: sw_kind(sw_knd(st), st)

def sw_fin(st: SW) -> M.Op:
  SW{+ok, kind, z, deg, +rs, g, gd, tw, gg, tt} = st
  sw_ok(Bool.and(ok, sw_has(rs)), SW{ok, kind, z, deg, rs, g, gd, tw, gg, tt})

def sw_op_ln(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  sw_fin(sw_walk(sx_drop(xs, 2n), sw_path(sx_nth(xs, 1n), ns), ns))

def sw_sk_id(+xs: List<&2, Sx>, +i: Nat) -> U64:
  u64_of(sx_nth(sx_xs(sx_nth(xs, i)), 1n))

def sw_sk_to(both: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match both:
    case True{}: M.O_sw_sk{sw_sk_id(xs, 1n), sw_sk_id(xs, 2n), []}
    case False{}: M.O_sw_sk{sw_sk_id(xs, 1n), 0u64, rgs_of(sx_drop(xs, 2n), ns)}

def sw_op_go(sk: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match sk:
    case True{}: sw_sk_to(head_is(sx_nth(xs, 2n), "sketch"), xs, ns)
    case False{}: sw_op_ln(xs, ns)

def sw_op(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  sw_op_go(head_is(sx_nth(xs, 1n), "sketch"), xs, ns)

def lf_bad(st: LP) -> LP:
  LP{ok, tw, cont, tt, cc} = st
  LP{False{}, tw, cont, tt, cc}

def lf_tw(st: LP, +x: Sx) -> LP:
  LP{+ok, tw, cont, tt, cc} = st
  +ys = sx_xs(x)
  +n = sx_nth(ys, 1n)
  +good = Bool.and(Bool.not(tt), Bool.and(Nat.is_eq(List.length(&2, Sx, ys), 2n), nat_ok(n)))
  LP{Bool.and(ok, good), u64_of(n), cont, True{}, cc}

def lf_co_c(+s: String) -> U64:
  Bool.pick(U64, String.eq(s, "g0"), 0u64, Bool.pick(U64, String.eq(s, "g1"), 1u64, 9u64))

def lf_co(st: LP, +x: Sx) -> LP:
  LP{+ok, tw, cont, tt, cc} = st
  +ys = sx_xs(x)
  +c = lf_co_c(sx_s(sx_nth(ys, 1n)))
  +good = Bool.and(Bool.not(cc), Bool.and(Nat.is_eq(List.length(&2, Sx, ys), 2n), U64.is_lt(c, 2u64)))
  LP{Bool.and(ok, good), tw, c, tt, True{}}

def lf_tag(+x: Sx) -> U64:
  Bool.pick(U64, head_is(x, "twist"), 1u64, Bool.pick(U64, head_is(x, "continuity"), 2u64, 0u64))

def lf_arm(k: U64, +st: LP, +x: Sx) -> LP:
  match k:
    case 1u64: lf_tw(st, x)
    case 2u64: lf_co(st, x)
    case _: lf_bad(st)

def lf_walk(xs: List<&2, Sx>, +st: LP) -> LP:
  match xs:
    case []: st
    case +x <> t: lf_walk(t, lf_arm(lf_tag(x), st, x))

def lf_fin_b(ok: Bool, +tw: U64, +cont: U64, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case False{}: M.O_unk{"loft"}
    case True{}: M.O_loft{to_xp(sx_nth(xs, 1n), ns), rg_of(sx_nth(xs, 2n), ns), rg_of(sx_nth(xs, 3n), ns), tw, cont}

def lf_fin(st: LP, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  LP{ok, tw, cont, tt, cc} = st
  lf_fin_b(ok, tw, cont, xs, ns)

def lf_go(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case False{}: M.O_unk{"loft"}
    case True{}: lf_fin(lf_walk(sx_drop(xs, 4n), LP{True{}, 0u64, 0u64, False{}, False{}}), xs, ns)

def lf_sk(sk: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match sk:
    case True{}: M.O_loft_sk{u64_of(sx_nth(sx_xs(sx_nth(xs, 1n)), 1n)), u64_of(sx_nth(sx_xs(sx_nth(xs, 2n)), 1n))}
    case False{}:
    lf_go(Bool.and(Nat.is_le(4n, List.length(&2, Sx, xs)), Bool.and(head_is(sx_nth(xs, 2n), "region"), head_is(sx_nth(xs, 3n), "region"))), xs, ns)

def lf_op(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  lf_sk(Bool.and(Nat.is_eq(List.length(&2, Sx, xs), 3n), Bool.and(head_is(sx_nth(xs, 1n), "sketch"), head_is(sx_nth(xs, 2n), "sketch"))), xs, ns)

def len3(+xs: List<&2, Sx>) -> Bool:
  Bool.and(Nat.is_eq(List.length(&2, Sx, xs), 3n), nat_ok(sx_nth(xs, 1n)))

def ch_go(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case True{}: M.O_chamfer{u64_of(sx_nth(xs, 1n)), to_xp(sx_nth(xs, 2n), ns)}
    case False{}: M.O_unk{"chamfer"}

def ech_of(+xs: List<&2, Sx>, +ns: List<&2, NI>, +fl: Bool) -> M.Op:
  +cs = sx_xs(sx_nth(xs, 3n))
  M.O_echamf{u64_of(sx_nth(xs, 1n)), sel_of(sx_nth(xs, 2n)), to_xp(sx_nth(cs, 1n), ns), to_xp(sx_nth(cs, 2n), ns),
    to_xp(sx_nth(cs, 3n), ns), to_xp(sx_nth(xs, 4n), ns), fl}

def ech_go(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case True{}: ech_of(xs, ns, False{})
    case False{}: ch_go(len3(xs), xs, ns)

def lch_of(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  +es = sx_xs(sx_nth(xs, 2n))
  M.O_lchamf{u64_of(sx_nth(xs, 1n)), u64_of(sx_nth(es, 1n)), sx_s(sx_nth(es, 2n)), sx_s(sx_nth(es, 3n)), to_xp(sx_nth(xs, 3n), ns)}

def rim_of(+xs: List<&2, Sx>, +ns: List<&2, NI>, +fl: Bool) -> M.Op:
  +es = sx_xs(sx_nth(xs, 2n))
  M.O_rim{u64_of(sx_nth(xs, 1n)), u64_of(sx_nth(es, 1n)), sx_s(sx_nth(es, 2n)), sx_s(sx_nth(es, 3n)), to_xp(sx_nth(xs, 3n), ns), fl}

def rim_ok(+xs: List<&2, Sx>) -> Bool:
  +x = sx_nth(xs, 2n)
  Bool.and(Bool.and(Nat.is_eq(List.length(&2, Sx, xs), 4n), nat_ok(sx_nth(xs, 1n))),
    Bool.and(head_is(x, "rim"), Bool.and(Nat.is_eq(List.length(&2, Sx, sx_xs(x)), 4n), nat_ok(sx_nth(sx_xs(x), 1n)))))

def lch_go(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case True{}: lch_of(xs, ns)
    case False{}: ech_go(Bool.and(Nat.is_eq(List.length(&2, Sx, xs), 5n), Bool.and(head_is(sx_nth(xs, 2n), "face"), head_is(sx_nth(xs, 3n), "circle"))), xs, ns)

def ch_rim(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case True{}: rim_of(xs, ns, False{})
    case False{}: lch_go(Bool.and(Nat.is_eq(List.length(&2, Sx, xs), 4n), head_is(sx_nth(xs, 2n), "edge")), xs, ns)

def ch_op(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  ch_rim(rim_ok(xs), xs, ns)

def fnm_face3(ok: Bool, +ys: List<&2, Sx>) -> String:
  match ok:
    case True{}: sx_s(sx_nth(ys, 2n))
    case False{}: ""

def fnm_of(x: Sx) -> String:
  match x:
    case Sx_a{s}: s
    case Sx_l{+ys}:
      +hd = head_is(Sx_l{ys}, "face")
      +ln3 = Nat.is_eq(List.length(&2, Sx, ys), 3n)
      fnm_face3(Bool.and(hd, ln3), ys)

def fnms_of(xs: List<&2, Sx>) -> List<&2, String>:
  match xs:
    case []: []
    case +h <> t: fnm_of(h) <> fnms_of(t)

def fnms_ok_zz(xs: List<&2, String>, zz: Bool) -> Bool:
  match xs:
    case []: zz
    case +s <> t:
      match zz:
        case False{}: False{}
        case True{}: fnms_ok_zz(t, Bool.not(String.is_empty(s)))

def dr_f_ok(ok: Bool, +xs: List<&2, Sx>, +fs: List<&2, String>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case True{}: M.O_draft_f{u64_of(sx_nth(xs, 1n)), sel_of(sx_nth(xs, 2n)), to_xp(sx_nth(xs, 3n), ns), fs}
    case False{}: M.O_unk{"draft"}

def dr_f(ge5: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ge5:
    case False{}: M.O_unk{"draft"}
    case True{}:
      +r = sx_nth(xs, 2n)
      +h1 = head_is(r, "face")
      +h2 = head_is(r, "plane")
      +okb = nat_ok(sx_nth(xs, 1n))
      +fs = fnms_of(sx_drop(xs, 4n))
      +okf = fnms_ok_zz(fs, True{})
      dr_f_ok(Bool.and(okb, Bool.and(Bool.or(h1, h2), okf)), xs, fs, ns)

def dr_go(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case True{}: M.O_draft{u64_of(sx_nth(xs, 1n)), to_xp(sx_nth(xs, 2n), ns)}
    case False{}: dr_f(Nat.is_le(5n, List.length(&2, Sx, xs)), xs, ns)

def dr_op(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  dr_go(len3(xs), xs, ns)

def of_go(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case True{}: M.O_offset{u64_of(sx_nth(xs, 1n)), to_xp(sx_nth(xs, 2n), ns)}
    case False{}: M.O_unk{"offset"}

def of_op(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  of_go(len3(xs), xs, ns)

def tk_go(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case True{}: M.O_thicken{u64_of(sx_nth(xs, 1n)), to_xp(sx_nth(xs, 2n), ns)}
    case False{}: M.O_unk{"thicken"}

def tk_op(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  tk_go(len3(xs), xs, ns)

def sh3(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case True{}: M.O_shell{u64_of(sx_nth(xs, 1n)), to_xp(sx_nth(xs, 2n), ns), False{}}
    case False{}: M.O_unk{"shell"}

def shf_ok(ok: Bool, +xs: List<&2, Sx>, +fs: List<&2, String>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case True{}: M.O_shell_f{u64_of(sx_nth(xs, 1n)), to_xp(sx_nth(xs, 2n), ns), fs}
    case False{}: M.O_unk{"shell"}

def shf_go(ge4: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ge4:
    case False{}: M.O_unk{"shell"}
    case True{}:
      +okb = nat_ok(sx_nth(xs, 1n))
      +fs = fnms_of(sx_drop(xs, 3n))
      +okf = fnms_ok_zz(fs, True{})
      shf_ok(Bool.and(okb, okf), xs, fs, ns)

def sh4b(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case True{}: M.O_shell{u64_of(sx_nth(xs, 1n)), to_xp(sx_nth(xs, 2n), ns), True{}}
    case False{}: shf_go(True{}, xs, ns)

def sh4(a4: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match a4:
    case False{}: shf_go(Nat.is_le(4n, List.length(&2, Sx, xs)), xs, ns)
    case True{}:
      +okb = nat_ok(sx_nth(xs, 1n))
      +isop = String.eq(sx_s(sx_nth(xs, 3n)), "open")
      sh4b(Bool.and(okb, isop), xs, ns)

def sh_len(a3: Bool, +a4: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match a3:
    case True{}: sh3(nat_ok(sx_nth(xs, 1n)), xs, ns)
    case False{}: sh4(a4, xs, ns)

def sh_op(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  +n = List.length(&2, Sx, xs)
  sh_len(Nat.is_eq(n, 3n), Nat.is_eq(n, 4n), xs, ns)

def fil_edge_ok(+x: Sx) -> Bool:
  +ys = sx_xs(x)
  +h = head_is(x, "edge")
  +l2 = Nat.is_eq(List.length(&2, Sx, ys), 2n)
  +n1 = nat_ok(sx_nth(ys, 1n))
  Bool.and(h, Bool.and(l2, n1))

def fil_ledge_ok(+x: Sx) -> Bool:
  +ys = sx_xs(x)
  +h = head_is(x, "edge")
  +l4 = Nat.is_eq(List.length(&2, Sx, ys), 4n)
  +n1 = nat_ok(sx_nth(ys, 1n))
  Bool.and(h, Bool.and(l4, n1))

def lfil_of(+xs: List<&2, Sx>, +r1: X.Xp, +ns: List<&2, NI>) -> M.Op:
  +es = sx_xs(sx_nth(xs, 2n))
  M.O_lfillet{u64_of(sx_nth(xs, 1n)), u64_of(sx_nth(es, 1n)), sx_s(sx_nth(es, 2n)), sx_s(sx_nth(es, 3n)), to_xp(sx_nth(xs, 3n), ns), r1}

def fil3(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case True{}: M.O_fillet{u64_of(sx_nth(xs, 1n)), to_xp(sx_nth(xs, 2n), ns)}
    case False{}: M.O_unk{"fillet"}

def fil4b(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case True{}: lfil_of(xs, to_xp(sx_nth(xs, 3n), ns), ns)
    case False{}: M.O_unk{"fillet"}

def fil4(a4: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match a4:
    case False{}: M.O_unk{"fillet"}
    case True{}:
      +okb = nat_ok(sx_nth(xs, 1n))
      +oke = fil_ledge_ok(sx_nth(xs, 2n))
      fil4b(Bool.and(okb, oke), xs, ns)

def fil5c(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case True{}: M.O_fillet_e{u64_of(sx_nth(xs, 1n)), u64_of(sx_nth(sx_xs(sx_nth(xs, 2n)), 1n)), to_xp(sx_nth(xs, 3n), ns), to_xp(sx_nth(xs, 4n), ns)}
    case False{}: M.O_unk{"fillet"}

def fil5l(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case True{}: lfil_of(xs, to_xp(sx_nth(xs, 4n), ns), ns)
    case False{}: M.O_unk{"fillet"}

def fil5b(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case True{}: fil5c(nat_ok(sx_nth(xs, 1n)), xs, ns)
    case False{}:
      +okb = nat_ok(sx_nth(xs, 1n))
      +oke = fil_ledge_ok(sx_nth(xs, 2n))
      fil5l(Bool.and(okb, oke), xs, ns)

def fil5f(fc: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match fc:
    case True{}: ech_of(xs, ns, True{})
    case False{}: fil5b(fil_edge_ok(sx_nth(xs, 2n)), xs, ns)

def fil5(a5: Bool, +a4: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match a5:
    case False{}: fil4(a4, xs, ns)
    case True{}:
      +hf = head_is(sx_nth(xs, 2n), "face")
      +hc = head_is(sx_nth(xs, 3n), "circle")
      fil5f(Bool.and(hf, hc), xs, ns)

def fil_len(a3: Bool, +a4: Bool, +a5: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match a3:
    case True{}: fil3(nat_ok(sx_nth(xs, 1n)), xs, ns)
    case False{}: fil5(a5, a4, xs, ns)

def fil_plain(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  +n = List.length(&2, Sx, xs)
  fil_len(Nat.is_eq(n, 3n), Nat.is_eq(n, 4n), Nat.is_eq(n, 5n), xs, ns)

def fil_rim(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case True{}: rim_of(xs, ns, True{})
    case False{}: fil_plain(xs, ns)

def fil_op(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  fil_rim(rim_ok(xs), xs, ns)

def lin_ok(+ys: List<&2, Sx>) -> Bool:
  Bool.and(Nat.is_eq(List.length(&2, Sx, ys), 7n), Bool.and(nat_ok(sx_nth(ys, 1n)), Bool.and(nat_ok(sx_nth(ys, 3n)), nat_ok(sx_nth(ys, 5n)))))

def cir_ok(+ys: List<&2, Sx>) -> Bool:
  Bool.and(Nat.is_eq(List.length(&2, Sx, ys), 3n), nat_ok(sx_nth(ys, 1n)))

def pat_lin(ok: Bool, +base: U64, +x: Sx, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case False{}: M.O_unk{"pattern"}
    case True{}:
      +ys = sx_xs(x)
      M.O_pat_lin{base, u64_of(sx_nth(ys, 1n)), to_xp(sx_nth(ys, 2n), ns), u64_of(sx_nth(ys, 3n)), to_xp(sx_nth(ys, 4n), ns), u64_of(sx_nth(ys, 5n)), to_xp(sx_nth(ys, 6n), ns)}

def pat_cir(ok: Bool, +base: U64, +x: Sx, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case True{}: M.O_pat_circ{base, u64_of(sx_nth(sx_xs(x), 1n)), to_xp(sx_nth(sx_xs(x), 2n), ns)}
    case False{}: M.O_unk{"pattern"}

def pat_kind(+x: Sx) -> U64:
  Bool.pick(U64, head_is(x, "linear"), 1u64, Bool.pick(U64, head_is(x, "circular"), 2u64, 0u64))

def pat_spec(k: U64, +base: U64, +x: Sx, +ns: List<&2, NI>) -> M.Op:
  match k:
    case 1u64: pat_lin(lin_ok(sx_xs(x)), base, x, ns)
    case 2u64: pat_cir(cir_ok(sx_xs(x)), base, x, ns)
    case _: M.O_unk{"pattern"}

def pat_go(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case False{}: M.O_unk{"pattern"}
    case True{}: pat_spec(pat_kind(sx_nth(xs, 2n)), u64_of(sx_nth(xs, 1n)), sx_nth(xs, 2n), ns)

def pat_op(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  pat_go(Bool.and(Nat.is_eq(List.length(&2, Sx, xs), 3n), nat_ok(sx_nth(xs, 1n))), xs, ns)

def hole_ok(+x: Sx) -> Bool:
  Bool.and(head_is(x, "hole"), Nat.is_eq(List.length(&2, Sx, sx_xs(x)), 2n))

def ph_lin_ok(+ys: List<&2, Sx>) -> Bool:
  Bool.and(Nat.is_eq(List.length(&2, Sx, ys), 7n), Bool.and(nat_ok(sx_nth(ys, 1n)), nat_ok(sx_nth(ys, 2n))))

def ph_cir_ok(+ys: List<&2, Sx>) -> Bool:
  Bool.and(Nat.is_eq(List.length(&2, Sx, ys), 5n), nat_ok(sx_nth(ys, 1n)))

def ph_lin(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case False{}: M.O_unk{"pattern-holes"}
    case True{}:
      +ys = sx_xs(sx_nth(xs, 3n))
      +hole = sx_xs(sx_nth(xs, 4n))
      +dep = sx_nth(xs, 5n)
      M.O_ph_lin{u64_of(sx_nth(xs, 1n)), sel_of(sx_nth(xs, 2n)), u64_of(sx_nth(ys, 1n)), u64_of(sx_nth(ys, 2n)), to_xp(sx_nth(ys, 3n), ns), to_xp(sx_nth(ys, 4n), ns), to_xp(sx_nth(ys, 5n), ns), to_xp(sx_nth(ys, 6n), ns), to_xp(sx_nth(hole, 1n), ns), to_xp(dep, ns), is_thru(dep)}

def ph_cir(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case False{}: M.O_unk{"pattern-holes"}
    case True{}:
      +ys = sx_xs(sx_nth(xs, 3n))
      +hole = sx_xs(sx_nth(xs, 4n))
      +dep = sx_nth(xs, 5n)
      M.O_ph_circ{u64_of(sx_nth(xs, 1n)), sel_of(sx_nth(xs, 2n)), u64_of(sx_nth(ys, 1n)), to_xp(sx_nth(ys, 2n), ns), to_xp(sx_nth(ys, 3n), ns), to_xp(sx_nth(ys, 4n), ns), to_xp(sx_nth(hole, 1n), ns), to_xp(dep, ns), is_thru(dep)}

def ph_spec(k: U64, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match k:
    case 1u64: ph_lin(ph_lin_ok(sx_xs(sx_nth(xs, 3n))), xs, ns)
    case 2u64: ph_cir(ph_cir_ok(sx_xs(sx_nth(xs, 3n))), xs, ns)
    case _: M.O_unk{"pattern-holes"}

def ph_hole(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case False{}: M.O_unk{"pattern-holes"}
    case True{}: ph_spec(pat_kind(sx_nth(xs, 3n)), xs, ns)

def ph_base(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case False{}: M.O_unk{"pattern-holes"}
    case True{}: ph_hole(hole_ok(sx_nth(xs, 4n)), xs, ns)

def ph_go(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case False{}: M.O_unk{"pattern-holes"}
    case True{}: ph_base(nat_ok(sx_nth(xs, 1n)), xs, ns)

def ph_op(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  ph_go(Nat.is_eq(List.length(&2, Sx, xs), 6n), xs, ns)

def guide_xs(g: U64, +gd: U64) -> List<&2, Sx>:
  match g:
    case 0u64: []
    case 1u64: [ls([at("guide"), ls([at("line"), at("0")])])]
    case 2u64: [ls([at("guide"), ls([at("arc"), at(U64.show(gd))])])]
    case _: [ls([at("guide"), ls([at("other")])])]

def tw_xs(tw: U64) -> List<&2, Sx>:
  match tw:
    case 0u64: []
    case _: [ls([at("twist"), at(U64.show(tw))])]

def cont_xs(c: U64) -> List<&2, Sx>:
  match c:
    case 0u64: []
    case _: [ls([at("continuity"), at("g1")])]

def open_xs(o: Bool) -> List<&2, Sx>:
  match o:
    case True{}: [at("open")]
    case False{}: []

def sx_cat(a: List<&2, Sx>, +b: List<&2, Sx>) -> List<&2, Sx>:
  List.append(&2, Sx, a, b)

def flat_go(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case True{}: M.O_flat{to_xp(sx_nth(xs, 1n), ns), to_xp(sx_nth(xs, 2n), ns), to_xp(sx_nth(xs, 3n), ns)}
    case False{}: M.O_unk{"flat"}

def flat_op(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  flat_go(Nat.is_eq(List.length(&2, Sx, xs), 4n), xs, ns)

def bend5c(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case True{}: M.O_bend{u64_of(sx_nth(xs, 1n)), u64_of(sx_nth(sx_xs(sx_nth(xs, 2n)), 1n)), to_xp(sx_nth(xs, 3n), ns), u64_of(sx_nth(xs, 4n))}
    case False{}: M.O_unk{"bend"}

def bend5b(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case False{}: M.O_unk{"bend"}
    case True{}: bend5c(Bool.and(nat_ok(sx_nth(xs, 1n)), nat_ok(sx_nth(xs, 4n))), xs, ns)

def bend5(a5: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match a5:
    case False{}: M.O_unk{"bend"}
    case True{}: bend5b(fil_edge_ok(sx_nth(xs, 2n)), xs, ns)

def bend_op(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  bend5(Nat.is_eq(List.length(&2, Sx, xs), 5n), xs, ns)

def hem4c(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case True{}: M.O_hem{u64_of(sx_nth(xs, 1n)), u64_of(sx_nth(sx_xs(sx_nth(xs, 2n)), 1n)), to_xp(sx_nth(xs, 3n), ns)}
    case False{}: M.O_unk{"hem"}

def hem4b(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case False{}: M.O_unk{"hem"}
    case True{}: hem4c(nat_ok(sx_nth(xs, 1n)), xs, ns)

def hem4(a4: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match a4:
    case False{}: M.O_unk{"hem"}
    case True{}: hem4b(fil_edge_ok(sx_nth(xs, 2n)), xs, ns)

def hem_op(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  hem4(Nat.is_eq(List.length(&2, Sx, xs), 4n), xs, ns)

def gb_ok(+x: Sx) -> Bool:
  +xs = sx_xs(x)
  +h = sx_s(sx_nth(xs, 0n))
  Bool.and(Nat.is_eq(List.length(&2, Sx, xs), 3n), Bool.or(String.eq(h, "up"), String.eq(h, "down")))

def gbs_ok_zz(xs: List<&2, Sx>, zz: Bool) -> Bool:
  match xs:
    case []: zz
    case +x <> +t:
      match zz:
        case False{}: False{}
        case True{}: gbs_ok_zz(t, gb_ok(x))

def gbs_ok(xs: List<&2, Sx>) -> Bool:
  gbs_ok_zz(xs, True{})

def gb_of(+x: Sx, +ns: List<&2, NI>) -> GSH.GB:
  +xs = sx_xs(x)
  GSH.GB{String.eq(sx_s(sx_nth(xs, 0n)), "up"), to_xp(sx_nth(xs, 1n), ns), to_xp(sx_nth(xs, 2n), ns)}

def gbs_of(xs: List<&2, Sx>, +ns: List<&2, NI>) -> List<&2, GSH.GB>:
  match xs:
    case []: []
    case +x <> +t: gb_of(x, ns) <> gbs_of(t, ns)

def gsheet_go(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case True{}: M.O_sheet{to_xp(sx_nth(xs, 1n), ns), to_xp(sx_nth(xs, 2n), ns), to_xp(sx_nth(xs, 3n), ns), gbs_of(sx_drop(xs, 4n), ns)}
    case False{}: M.O_unk{"sheet"}

def gsheet_op(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  gsheet_go(Bool.and(Nat.is_le(4n, List.length(&2, Sx, xs)), gbs_ok(sx_drop(xs, 4n))), xs, ns)

def gbs_sx(bs: List<&2, GSH.GB>, +ns: List<&2, NI>) -> List<&2, Sx>:
  match bs:
    case []: []
    case +b <> +t: ls([at(Bool.pick(String, GSH.gb_up(b), "up", "down")), xp_sx(GSH.gb_r(b), ns), xp_sx(GSH.gb_l(b), ns)]) <> gbs_sx(t, ns)

def op_is_sheet(+h: String) -> Bool:
  Bool.or(String.eq(h, "flat"), Bool.or(String.eq(h, "bend"), Bool.or(String.eq(h, "hem"), String.eq(h, "sheet"))))

def op_of_sheet(+h: String, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  Bool.pick(M.Op, String.eq(h, "flat"), flat_op(xs, ns),
  Bool.pick(M.Op, String.eq(h, "bend"), bend_op(xs, ns),
  Bool.pick(M.Op, String.eq(h, "hem"), hem_op(xs, ns), Bool.pick(M.Op, String.eq(h, "sheet"), gsheet_op(xs, ns), M.O_unk{h}))))

def lop_fin_b(ok: Bool, +tw: U64, +cont: U64, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case False{}: M.O_unk{"loft-open"}
    case True{}: M.O_loft_open{to_xp(sx_nth(xs, 1n), ns), rg_of(sx_nth(xs, 2n), ns), rg_of(sx_nth(xs, 3n), ns), tw, cont}

def lop_fin(st: LP, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  LP{ok, tw, cont, tt, cc} = st
  lop_fin_b(ok, tw, cont, xs, ns)

def lop_go(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case False{}: M.O_unk{"loft-open"}
    case True{}: lop_fin(lf_walk(sx_drop(xs, 4n), LP{True{}, 0u64, 0u64, False{}, False{}}), xs, ns)

def lop_op(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  lop_go(Bool.and(Nat.is_le(4n, List.length(&2, Sx, xs)), Bool.and(head_is(sx_nth(xs, 2n), "region"), head_is(sx_nth(xs, 3n), "region"))), xs, ns)

def sw_open_fin(st: SW) -> M.Op:
  SW{+ok, kind, z, deg, +rs, g, gd, tw, gg, tt} = st
  Bool.pick(M.Op, Bool.and(Bool.and(ok, sw_has(rs)), U64.is_eq(kind, 2u64)), M.O_sw_open{deg, rs, g, gd, tw},
    M.O_unk{"sweep-open"})

def sw_open_op(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  sw_open_fin(sw_walk(sx_drop(xs, 2n), sw_path(sx_nth(xs, 1n), ns), ns))

def pt_ok(+x: Sx) -> Bool:
  +ys = sx_xs(x)
  Bool.and(head_is(x, "pt"), Nat.is_eq(List.length(&2, Sx, ys), 4n))

def all_pt_zz(xs: List<&2, Sx>, zz: Bool) -> Bool:
  match xs:
    case []: zz
    case +x <> t:
      match zz:
        case False{}: False{}
        case True{}: all_pt_zz(t, pt_ok(x))

def all_pt(xs: List<&2, Sx>) -> Bool:
  all_pt_zz(xs, True{})

def pt_xps(+x: Sx, +ns: List<&2, NI>) -> List<&2, X.Xp>:
  +ys = sx_xs(x)
  [to_xp(sx_nth(ys, 1n), ns), to_xp(sx_nth(ys, 2n), ns), to_xp(sx_nth(ys, 3n), ns)]

def pts_go(xs: List<&2, Sx>, +ns: List<&2, NI>) -> List<&2, X.Xp>:
  match xs:
    case []: []
    case +x <> t: List.append(&2, X.Xp, pt_xps(x, ns), pts_go(t, ns))

def patch_op(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  Bool.pick(M.Op, Bool.and(Nat.is_eq(List.length(&2, Sx, xs), 17n), all_pt(sx_drop(xs, 1n))),
    M.O_patch{pts_go(sx_drop(xs, 1n), ns)}, M.O_unk{"patch"})

def tko_go(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case True{}: M.O_thicken_open{u64_of(sx_nth(xs, 1n)), to_xp(sx_nth(xs, 2n), ns)}
    case False{}: M.O_unk{"thicken-open"}

def tko_op(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  tko_go(len3(xs), xs, ns)

def op_is_surf(+h: String) -> Bool:
  Bool.or(String.eq(h, "loft-open"), Bool.or(String.eq(h, "sweep-open"), Bool.or(String.eq(h, "patch"),
    String.eq(h, "thicken-open"))))

def op_of_surf(+h: String, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  Bool.pick(M.Op, String.eq(h, "loft-open"), lop_op(xs, ns),
  Bool.pick(M.Op, String.eq(h, "sweep-open"), sw_open_op(xs, ns),
  Bool.pick(M.Op, String.eq(h, "patch"), patch_op(xs, ns),
  Bool.pick(M.Op, String.eq(h, "thicken-open"), tko_op(xs, ns), M.O_unk{h}))))

def naca_nat(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case False{}: M.O_unk{"naca4"}
    case True{}:
      M.O_naca4{u64_of(sx_nth(xs, 1n)), u64_of(sx_nth(xs, 2n)), u64_of(sx_nth(xs, 3n)),
        to_xp(sx_nth(xs, 4n), ns), u64_of(sx_nth(xs, 5n))}

def naca_go(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case False{}: M.O_unk{"naca4"}
    case True{}:
      naca_nat(Bool.and(nat_ok(sx_nth(xs, 1n)),
        Bool.and(nat_ok(sx_nth(xs, 2n)), Bool.and(nat_ok(sx_nth(xs, 3n)), nat_ok(sx_nth(xs, 5n))))),
        xs, ns)

def naca_op(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  naca_go(Nat.is_eq(List.length(&2, Sx, xs), 6n), xs, ns)

def blade_us(xs: List<&2, Sx>, k: Nat) -> List<&2, U64>:
  match xs:
    case []: []
    case +h <> t:
      match k:
        case 0n: []
        case 1n+m: u64_of(h) <> blade_us(t, m)

def blade_nok_zz(xs: List<&2, Sx>, k: Nat, zz: Bool) -> Bool:
  match xs:
    case []:
      match k:
        case 0n: zz
        case 1n+m: False{}
    case +h <> t:
      match k:
        case 0n: zz
        case 1n+m:
          match zz:
            case False{}: False{}
            case True{}: blade_nok_zz(t, m, nat_ok(h))

def blade_nok(xs: List<&2, Sx>, k: Nat) -> Bool:
  blade_nok_zz(xs, k, True{})

def blade_nat(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>, +n: Nat) -> M.Op:
  match ok:
    case False{}: M.O_unk{"blade"}
    case True{}:
      M.O_blade{blade_us(sx_drop(xs, 1n), n), to_xp(sx_nth(xs, Nat.add(n, 1n)), ns),
        u64_of(sx_nth(xs, Nat.add(n, 2n))), u64_of(sx_nth(xs, Nat.add(n, 3n)))}

def blade_len(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>, +n: Nat) -> M.Op:
  match ok:
    case False{}: M.O_unk{"blade"}
    case True{}:
      blade_nat(Bool.and(blade_nok(sx_drop(xs, 1n), n),
        Bool.and(nat_ok(sx_nth(xs, Nat.add(n, 2n))), nat_ok(sx_nth(xs, Nat.add(n, 3n))))), xs, ns, n)

def blade_op(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  +l = List.length(&2, Sx, xs)
  blade_len(Bool.and(Nat.is_le(5n, l), Nat.is_le(l, 13n)), xs, ns, Nat.sub(l, 4n))

def sk_nums(xs: List<&2, Sx>, +ns: List<&2, NI>) -> List<&2, X.Xp>:
  match xs:
    case []: []
    case +x <> t: to_xp(x, ns) <> sk_nums(t, ns)

def sk_runs(xs: List<&2, Sx>, +ns: List<&2, NI>) -> List<&2, List<&2, X.Xp>>:
  match xs:
    case []: []
    case +x <> t:
      +rest = sk_runs(t, ns)
      Bool.pick(List<&2, List<&2, X.Xp>>, head_is(x, "run"), sk_nums(sx_drop(sx_xs(x), 1n), ns) <> rest, rest)

def sk_frame(xs: List<&2, Sx>, +ns: List<&2, NI>) -> List<&2, X.Xp>:
  match xs:
    case []: []
    case +x <> t:
      +rest = sk_frame(t, ns)
      Bool.pick(List<&2, X.Xp>, head_is(x, "frame"), sk_nums(sx_drop(sx_xs(x), 1n), ns), rest)

def sk_naca(xs: List<&2, Sx>) -> U64:
  match xs:
    case []: 0u64
    case +x <> t:
      +rest = sk_naca(t)
      Bool.pick(U64, head_is(x, "naca"), u64_of(sx_nth(sx_xs(x), 1n)), rest)

def sk_sec(+x: Sx, +ns: List<&2, NI>) -> M.SkS:
  +ys = sx_drop(sx_xs(x), 1n)
  M.SkS{sk_naca(ys), sk_runs(ys, ns), sk_frame(ys, ns)}

def sk_secs(xs: List<&2, Sx>, +ns: List<&2, NI>) -> List<&2, M.SkS>:
  match xs:
    case []: []
    case +x <> t: sk_sec(x, ns) <> sk_secs(t, ns)

def sk_all_sec_zz(xs: List<&2, Sx>, zz: Bool) -> Bool:
  match xs:
    case []: zz
    case +x <> t:
      match zz:
        case False{}: False{}
        case True{}: sk_all_sec_zz(t, head_is(x, "sec"))

def sk_all_sec(xs: List<&2, Sx>) -> Bool:
  sk_all_sec_zz(xs, True{})

def skin_op(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  +ys = sx_drop(xs, 1n)
  Bool.pick(M.Op, Bool.and(Nat.is_le(2n, List.length(&2, Sx, ys)), sk_all_sec(ys)), M.O_skin{sk_secs(ys, ns)}, M.O_unk{"skin"})

def sk_xs_sx(xs: List<&2, X.Xp>, +ns: List<&2, NI>) -> List<&2, Sx>:
  match xs:
    case []: []
    case x <> t: xp_sx(x, ns) <> sk_xs_sx(t, ns)

def sk_runs_sx(rs: List<&2, List<&2, X.Xp>>, +ns: List<&2, NI>) -> List<&2, Sx>:
  match rs:
    case []: []
    case r <> t: ls(at("run") <> sk_xs_sx(r, ns)) <> sk_runs_sx(t, ns)

def sk_src_sx(+src: U64, rs: List<&2, List<&2, X.Xp>>, +ns: List<&2, NI>) -> List<&2, Sx>:
  Bool.pick(List<&2, Sx>, U64.is_eq(src, 0u64), sk_runs_sx(rs, ns), [ls([at("naca"), at(U64.show(src))])])

def sk_sec_sx(s: M.SkS, +ns: List<&2, NI>) -> Sx:
  M.SkS{+src, rs, fr} = s
  ls(at("sec") <> List.append(&2, Sx, sk_src_sx(src, rs, ns), [ls(at("frame") <> sk_xs_sx(fr, ns))]))

def sk_secs_sx(ss: List<&2, M.SkS>, +ns: List<&2, NI>) -> List<&2, Sx>:
  match ss:
    case []: []
    case s <> t: sk_sec_sx(s, ns) <> sk_secs_sx(t, ns)

def op_is_blade(+h: String) -> Bool:
  Bool.or(String.eq(h, "naca4"), Bool.or(String.eq(h, "blade"), String.eq(h, "skin")))

def op_of_blade(+h: String, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  Bool.pick(M.Op, String.eq(h, "naca4"), naca_op(xs, ns),
  Bool.pick(M.Op, String.eq(h, "blade"), blade_op(xs, ns),
  Bool.pick(M.Op, String.eq(h, "skin"), skin_op(xs, ns), M.O_unk{h})))

def op_is_feat(+h: String) -> Bool:
  Bool.or(String.eq(h, "sweep"), Bool.or(String.eq(h, "loft"), Bool.or(String.eq(h, "chamfer"),
    Bool.or(String.eq(h, "fillet"), Bool.or(String.eq(h, "draft"), Bool.or(String.eq(h, "offset"),
      Bool.or(String.eq(h, "shell"), Bool.or(String.eq(h, "thicken"), Bool.or(String.eq(h, "pattern"),
        String.eq(h, "pattern-holes"))))))))))

def side_of(+s: String) -> U64:
  Bool.pick(U64, String.eq(s, "+x"), 0u64, Bool.pick(U64, String.eq(s, "-x"), 1u64, Bool.pick(U64, String.eq(s, "+y"), 2u64,
    Bool.pick(U64, String.eq(s, "-y"), 3u64, Bool.pick(U64, String.eq(s, "+z"), 4u64, Bool.pick(U64, String.eq(s, "-z"), 5u64, 9u64))))))

def side_s(+s: U64) -> String:
  Bool.pick(String, U64.is_eq(s, 0u64), "+x", Bool.pick(String, U64.is_eq(s, 1u64), "-x", Bool.pick(String, U64.is_eq(s, 2u64), "+y",
    Bool.pick(String, U64.is_eq(s, 3u64), "-y", Bool.pick(String, U64.is_eq(s, 4u64), "+z", Bool.pick(String, U64.is_eq(s, 5u64), "-z", "?"))))))

def groove_op(+xs: List<&2, Sx>, +e1: Sx, +e2: Sx, +e3: Sx, +ns: List<&2, NI>) -> M.Op:
  Bool.pick(M.Op, head_is(e3, "ring"), M.O_groove{u64_of(e1), sel_of(e2), sx_s(sx_nth(sx_xs(e3), 1n)), to_xp(sx_nth(xs, 4n), ns)},
    M.O_groove{u64_of(e1), sel_of(e2), sx_s(sx_nth(sx_xs(e3), 0n)), to_xp(sx_nth(xs, 4n), ns)})

def keyway_op(+xs: List<&2, Sx>, +e1: Sx, +e2: Sx, +e3: Sx, +ns: List<&2, NI>) -> M.Op:
  +th = is_thru(sx_nth(xs, 4n))
  M.O_keyway{u64_of(e1), sel_of(e2), side_of(sx_s(e3)), Bool.pick(X.Xp, th, X.X_k{0.0f64}, to_xp(sx_nth(xs, 4n), ns)),
    Bool.pick(X.Xp, th, X.X_k{0.0f64}, to_xp(sx_nth(xs, 5n), ns)), th}

def holes_op(+xs: List<&2, Sx>, +e1: Sx, +e2: Sx, +e3: Sx, +ns: List<&2, NI>) -> M.Op:
  +es = sx_drop(xs, 4n)
  Bool.pick(M.Op, hs_plain(es), M.O_holes{u64_of(e1), sel_of(e2), hls_of(es, ns), to_xp(e3, ns), is_thru(e3)},
    M.O_sholes{u64_of(e1), sel_of(e2), hss_of(es, ns), to_xp(e3, ns), is_thru(e3)})

def pl_bad() -> M.Op:
  M.O_plane{9u64, 0u64, M.Sel{0u64, 0n, 0u64, ""}, 0u64, []}

def pl_std_ax(+s: String) -> U64:
  Bool.pick(U64, String.eq(s, "xy"), 0u64,
    Bool.pick(U64, String.eq(s, "yz"), 1u64,
      Bool.pick(U64, String.eq(s, "xz"), 2u64,
        Bool.pick(U64, String.eq(s, "zx"), 3u64, 9u64))))

def pl_std_s(+a: U64) -> String:
  Bool.pick(String, U64.is_eq(a, 0u64), "xy",
    Bool.pick(String, U64.is_eq(a, 1u64), "yz",
      Bool.pick(String, U64.is_eq(a, 2u64), "xz",
        Bool.pick(String, U64.is_eq(a, 3u64), "zx", "?"))))

def mir_op_ax(ok: Bool, +a: U64, +b: U64) -> M.Op:
  match ok:
    case True{}: M.O_mirror{b, a, M.Sel{0u64, 0n, 0u64, ""}}
    case False{}: M.O_unk{"mirror"}

def mir_op_go(sel: Bool, +a: U64, +s: M.Sel, +b: U64) -> M.Op:
  match sel:
    case True{}: M.O_mirror{b, 9u64, s}
    case False{}: mir_op_ax(U64.is_lt(a, 4u64), a, b)

def mir_op(+x: Sx, +b: U64) -> M.Op:
  mir_op_go(Bool.or(head_is(x, "plane"), head_is(x, "face")), pl_std_ax(sx_s(x)), sel_of(x), b)

def pl_ref_nat(ok: Bool, +kind: U64, +id: U64, +ax: U64, +v: X.Xp) -> M.Op:
  match ok:
    case True{}: M.O_plane{kind, id, M.Sel{id, 0n, 2u64, ""}, ax, [v]}
    case False{}: pl_bad()

def pl_ref_pl(isp: Bool, +kind: U64, +a2: Sx, +ax: U64, +v: X.Xp) -> M.Op:
  match isp:
    case True{}:
      +sf = sel_of(a2)
      M.O_plane{kind, M.sel_nd(sf), sf, ax, [v]}
    case False{}: pl_ref_nat(nat_ok(a2), kind, u64_of(a2), ax, v)

def pl_ref_fa(isf: Bool, +kind: U64, +a2: Sx, +ax: U64, +v: X.Xp) -> M.Op:
  match isf:
    case True{}:
      +sf = sel_of(a2)
      M.O_plane{kind, M.sel_nd(sf), sf, ax, [v]}
    case False{}: pl_ref_pl(head_is(a2, "plane"), kind, a2, ax, v)

def pl_ref_op(+kind: U64, +a2: Sx, +ax: U64, +v: X.Xp) -> M.Op:
  pl_ref_fa(head_is(a2, "face"), kind, a2, ax, v)

def pl_off5(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case True{}: M.O_plane{4u64, u64_of(sx_nth(xs, 2n)), sel_of(sx_nth(xs, 3n)), 0u64, [to_xp(sx_nth(xs, 4n), ns)]}
    case False{}: pl_bad()

def pl_off5_n(is5: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match is5:
    case False{}: pl_bad()
    case True{}:
      +a2 = sx_nth(xs, 2n)
      +a3 = sx_nth(xs, 3n)
      pl_off5(Bool.and(nat_ok(a2), head_is(a3, "face")), xs, ns)

def pl_off_go(is4: Bool, +n: Nat, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match is4:
    case True{}: pl_ref_op(4u64, sx_nth(xs, 2n), 0u64, to_xp(sx_nth(xs, 3n), ns))
    case False{}: pl_off5_n(Nat.is_eq(n, 5n), xs, ns)

def pl_off_op(+n: Nat, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  pl_off_go(Nat.is_eq(n, 4n), n, xs, ns)

def pl_ang6(ok: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match ok:
    case True{}: M.O_plane{5u64, u64_of(sx_nth(xs, 2n)), sel_of(sx_nth(xs, 3n)), axis_of(sx_s(sx_nth(xs, 4n))), [to_xp(sx_nth(xs, 5n), ns)]}
    case False{}: pl_bad()

def pl_ang6_n(is6: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match is6:
    case False{}: pl_bad()
    case True{}:
      +a2 = sx_nth(xs, 2n)
      +a3 = sx_nth(xs, 3n)
      pl_ang6(Bool.and(nat_ok(a2), head_is(a3, "face")), xs, ns)

def pl_ang_go(is5: Bool, +n: Nat, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match is5:
    case True{}: pl_ref_op(5u64, sx_nth(xs, 2n), axis_of(sx_s(sx_nth(xs, 3n))), to_xp(sx_nth(xs, 4n), ns))
    case False{}: pl_ang6_n(Nat.is_eq(n, 6n), xs, ns)

def pl_ang_op(+n: Nat, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  pl_ang_go(Nat.is_eq(n, 5n), n, xs, ns)

def plane_code(+n: Nat, +s1: String, +sa: U64) -> U64:
  Bool.pick(U64, Bool.and(U64.is_lt(sa, 4u64), Nat.is_eq(n, 2n)), 1u64,
  Bool.pick(U64, Bool.and(U64.is_lt(sa, 4u64), Nat.is_eq(n, 3n)), 2u64,
  Bool.pick(U64, Bool.and(String.eq(s1, "3pt"), Nat.is_eq(n, 11n)), 3u64,
  Bool.pick(U64, String.eq(s1, "offset"), 4u64,
  Bool.pick(U64, String.eq(s1, "angle"), 5u64,
  Bool.pick(U64, Nat.is_eq(n, 7n), 6u64,
  Bool.pick(U64, Nat.is_eq(n, 10n), 7u64, 0u64)))))))

def plane_op_go(c: U64, +n: Nat, +sa: U64, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match c:
    case 1u64: M.O_plane{0u64, 0u64, M.Sel{0u64, 0n, 0u64, ""}, sa, [X.X_k{0.0f64}]}
    case 2u64: M.O_plane{0u64, 0u64, M.Sel{0u64, 0n, 0u64, ""}, sa, [to_xp(sx_nth(xs, 2n), ns)]}
    case 3u64: M.O_plane{3u64, 0u64, M.Sel{0u64, 0n, 0u64, ""}, 0u64, sk_nums(sx_drop(xs, 2n), ns)}
    case 4u64: pl_off_op(n, xs, ns)
    case 5u64: pl_ang_op(n, xs, ns)
    case 6u64: M.O_plane{1u64, 0u64, M.Sel{0u64, 0n, 0u64, ""}, 0u64, sk_nums(sx_drop(xs, 1n), ns)}
    case 7u64: M.O_plane{2u64, 0u64, M.Sel{0u64, 0n, 0u64, ""}, 0u64, sk_nums(sx_drop(xs, 1n), ns)}
    case _: pl_bad()

def plane_op(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  +n = List.length(&2, Sx, xs)
  +s1 = sx_s(sx_nth(xs, 1n))
  +sa = pl_std_ax(s1)
  plane_op_go(plane_code(n, s1, sa), n, sa, xs, ns)

def sk_is_atom(x: Sx) -> Bool:
  match x:
    case Sx_a{s}: True{}
    case Sx_l{xs}: False{}

def sk_str_has_zz(xs: List<&2, String>, zz: Bool, +s: String) -> Bool:
  match xs:
    case []: zz
    case +h <> t:
      match zz:
        case True{}: True{}
        case False{}: sk_str_has_zz(t, String.eq(h, s), s)

def sk_str_has(xs: List<&2, String>, +s: String) -> Bool:
  sk_str_has_zz(xs, False{}, s)

def sk_var_one(isv: Bool, +x: Sx, +acc: List<&2, String>) -> List<&2, String>:
  match isv:
    case False{}: acc
    case True{}: sx_s(sx_nth(sx_xs(x), 1n)) <> acc

def sk_var_names(xs: List<&2, Sx>, +acc: List<&2, String>) -> List<&2, String>:
  match xs:
    case []: acc
    case +x <> t: sk_var_names(t, sk_var_one(head_is(x, "var"), x, acc))

def sk_rad_num(isn: Bool, +s: String, +ns: List<&2, NI>) -> Bool:
  match isn:
    case True{}: False{}
    case False{}: U64.is_eq(ni_find(ns, s), 0u64)

def sk_rad_has(has: Bool, +s: String, +ns: List<&2, NI>) -> Bool:
  match has:
    case True{}: True{}
    case False{}: sk_rad_num(is_some(num(s)), s, ns)

def sk_rad_atom(isa: Bool, +x: Sx, +vns: List<&2, String>, +ns: List<&2, NI>) -> Bool:
  match isa:
    case False{}: False{}
    case True{}:
      +s = sx_s(x)
      sk_rad_has(sk_str_has(vns, s), s, ns)

def sk_rad_is_var(+x: Sx, +vns: List<&2, String>, +ns: List<&2, NI>) -> Bool:
  sk_rad_atom(sk_is_atom(x), x, vns, ns)

def sk_seg_arc(uv: Bool, +c: String, +r: Sx, +to: String, +ccw: Bool, +ns: List<&2, NI>) -> SK2.SkSeg:
  match uv:
    case True{}: SK2.SG_arc{c, sx_s(r), X.X_k{0.0f64}, True{}, to, ccw}
    case False{}: SK2.SG_arc{c, "", to_xp(r, ns), False{}, to, ccw}

def sk_seg_go(isl: Bool, +xs: List<&2, Sx>, +vns: List<&2, String>, +ns: List<&2, NI>) -> SK2.SkSeg:
  match isl:
    case True{}: SK2.SG_line{sx_s(sx_nth(xs, 1n))}
    case False{}:
      +r = sx_nth(xs, 2n)
      sk_seg_arc(sk_rad_is_var(r, vns, ns), sx_s(sx_nth(xs, 1n)), r, sx_s(sx_nth(xs, 3n)),
        Bool.not(String.eq(sx_s(sx_nth(xs, 4n)), "cw")), ns)

def sx_names(xs: List<&2, Sx>) -> List<&2, String>:
  match xs:
    case []: []
    case +x <> t: sx_s(x) <> sx_names(t)

def sk_seg_sp(sp: Bool, +x: Sx, +vns: List<&2, String>, +ns: List<&2, NI>) -> SK2.SkSeg:
  match sp:
    case True{}: SK2.SG_spl{sx_names(sx_drop(sx_xs(x), 1n))}
    case False{}: sk_seg_go(head_is(x, "line"), sx_xs(x), vns, ns)

def sk_seg_of(+x: Sx, +vns: List<&2, String>, +ns: List<&2, NI>) -> SK2.SkSeg:
  sk_seg_sp(head_is(x, "spline"), x, vns, ns)

def sk_segs_of(xs: List<&2, Sx>, +vns: List<&2, String>, +ns: List<&2, NI>) -> List<&2, SK2.SkSeg>:
  match xs:
    case []: []
    case x <> t: sk_seg_of(x, vns, ns) <> sk_segs_of(t, vns, ns)

def sk_circ_mk(uv: Bool, +c: String, +r: Sx, +ns: List<&2, NI>) -> SK2.SkLp:
  match uv:
    case True{}: SK2.SL_circ{c, sx_s(r), X.X_k{0.0f64}, True{}}
    case False{}: SK2.SL_circ{c, "", to_xp(r, ns), False{}}

def sk_lp_go(isc: Bool, +xs: List<&2, Sx>, +vns: List<&2, String>, +ns: List<&2, NI>) -> SK2.SkLp:
  match isc:
    case True{}:
      +r = sx_nth(xs, 2n)
      sk_circ_mk(sk_rad_is_var(r, vns, ns), sx_s(sx_nth(xs, 1n)), r, ns)
    case False{}: SK2.SL_path{sx_s(sx_nth(xs, 1n)), sk_segs_of(sx_drop(xs, 2n), vns, ns)}

def sk_tr_go(tr: Bool, +x: Sx, +xs: List<&2, Sx>, +vns: List<&2, String>, +ns: List<&2, NI>) -> SK2.SkLp:
  match tr:
    case True{}: SK2.SL_open{sx_s(sx_nth(xs, 1n)), sk_segs_of(sx_drop(xs, 2n), vns, ns)}
    case False{}: sk_lp_go(head_is(x, "circle"), xs, vns, ns)

def sk_el_go(el: Bool, +x: Sx, +xs: List<&2, Sx>, +vns: List<&2, String>, +ns: List<&2, NI>) -> SK2.SkLp:
  match el:
    case True{}: SK2.SL_ell{sx_s(sx_nth(xs, 1n)), sx_s(sx_nth(xs, 2n)), sx_s(sx_nth(xs, 3n))}
    case False{}: sk_tr_go(head_is(x, "trace"), x, xs, vns, ns)

def sk_lp_of(+x: Sx, +vns: List<&2, String>, +ns: List<&2, NI>) -> SK2.SkLp:
  sk_el_go(head_is(x, "ellipse"), x, sx_xs(x), vns, ns)

def sk_lps_of(xs: List<&2, Sx>, +vns: List<&2, String>, +ns: List<&2, NI>) -> List<&2, SK2.SkLp>:
  match xs:
    case []: []
    case x <> t: sk_lp_of(x, vns, ns) <> sk_lps_of(t, vns, ns)

def sk_rg_of(+x: Sx, +vns: List<&2, String>, +ns: List<&2, NI>) -> SK2.SkRg:
  +xs = sx_xs(x)
  SK2.SRg{sk_lp_of(sx_nth(xs, 1n), vns, ns), sk_lps_of(sx_drop(xs, 2n), vns, ns)}

def sk_cn_code(+h: String) -> U64:
  Bool.pick(U64, String.eq(h, "coincident"), 1u64,
  Bool.pick(U64, Bool.or(String.eq(h, "horizontal"), String.eq(h, "horiz")), 2u64,
  Bool.pick(U64, Bool.or(String.eq(h, "vertical"), String.eq(h, "vert")), 3u64,
  Bool.pick(U64, Bool.or(String.eq(h, "dist"), String.eq(h, "distance")), 4u64,
  Bool.pick(U64, String.eq(h, "hdist"), 5u64,
  Bool.pick(U64, String.eq(h, "vdist"), 6u64,
  Bool.pick(U64, String.eq(h, "radius"), 7u64,
  Bool.pick(U64, String.eq(h, "angle"), 8u64,
  Bool.pick(U64, Bool.or(String.eq(h, "parallel"), String.eq(h, "par")), 9u64,
  Bool.pick(U64, Bool.or(String.eq(h, "perp"), String.eq(h, "perpendicular")), 10u64,
  Bool.pick(U64, String.eq(h, "tangent"), 11u64,
  Bool.pick(U64, String.eq(h, "tangent-cc"), 12u64,
  Bool.pick(U64, String.eq(h, "on-circle"), 13u64,
  Bool.pick(U64, String.eq(h, "fix"), 14u64,
  Bool.pick(U64, String.eq(h, "fix-x"), 15u64,
  Bool.pick(U64, String.eq(h, "fix-y"), 16u64,
  Bool.pick(U64, String.eq(h, "fix-var"), 17u64,
  Bool.pick(U64, String.eq(h, "on-line"), 18u64,
  Bool.pick(U64, String.eq(h, "midpoint"), 19u64,
  Bool.pick(U64, String.eq(h, "equal"), 20u64,
  Bool.pick(U64, String.eq(h, "same"), 21u64,
  Bool.pick(U64, Bool.or(String.eq(h, "symmetric"), String.eq(h, "sym")), 22u64, 0u64))))))))))))))))))))))

def sk_cn_arity(+code: U64) -> Nat:
  match code:
    case 1u64: 3n
    case 2u64: 3n
    case 3u64: 3n
    case 4u64: 4n
    case 5u64: 4n
    case 6u64: 4n
    case 7u64: 3n
    case 8u64: 6n
    case 9u64: 5n
    case 10u64: 5n
    case 11u64: 5n
    case 12u64: 5n
    case 13u64: 4n
    case 14u64: 4n
    case 15u64: 3n
    case 16u64: 3n
    case 17u64: 3n
    case 18u64: 4n
    case 19u64: 4n
    case 20u64: 5n
    case 21u64: 3n
    case 22u64: 5n
    case _: 0n

def sk_cn_mk(code: U64, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> SK2.SkCn:
  match code:
    case 1u64: SK2.C_coinc{sx_s(sx_nth(xs, 1n)), sx_s(sx_nth(xs, 2n))}
    case 2u64: SK2.C_horiz{sx_s(sx_nth(xs, 1n)), sx_s(sx_nth(xs, 2n))}
    case 3u64: SK2.C_vert{sx_s(sx_nth(xs, 1n)), sx_s(sx_nth(xs, 2n))}
    case 4u64: SK2.C_dist{sx_s(sx_nth(xs, 1n)), sx_s(sx_nth(xs, 2n)), to_xp(sx_nth(xs, 3n), ns)}
    case 5u64: SK2.C_hdist{sx_s(sx_nth(xs, 1n)), sx_s(sx_nth(xs, 2n)), to_xp(sx_nth(xs, 3n), ns)}
    case 6u64: SK2.C_vdist{sx_s(sx_nth(xs, 1n)), sx_s(sx_nth(xs, 2n)), to_xp(sx_nth(xs, 3n), ns)}
    case 7u64: SK2.C_radius{sx_s(sx_nth(xs, 1n)), to_xp(sx_nth(xs, 2n), ns)}
    case 8u64: SK2.C_angle{sx_s(sx_nth(xs, 1n)), sx_s(sx_nth(xs, 2n)), sx_s(sx_nth(xs, 3n)), sx_s(sx_nth(xs, 4n)), to_xp(sx_nth(xs, 5n), ns)}
    case 9u64: SK2.C_par{sx_s(sx_nth(xs, 1n)), sx_s(sx_nth(xs, 2n)), sx_s(sx_nth(xs, 3n)), sx_s(sx_nth(xs, 4n))}
    case 10u64: SK2.C_perp{sx_s(sx_nth(xs, 1n)), sx_s(sx_nth(xs, 2n)), sx_s(sx_nth(xs, 3n)), sx_s(sx_nth(xs, 4n))}
    case 11u64: SK2.C_tan_lc{sx_s(sx_nth(xs, 1n)), sx_s(sx_nth(xs, 2n)), sx_s(sx_nth(xs, 3n)), sx_s(sx_nth(xs, 4n))}
    case 12u64: SK2.C_tan_cc{sx_s(sx_nth(xs, 1n)), sx_s(sx_nth(xs, 2n)), sx_s(sx_nth(xs, 3n)), sx_s(sx_nth(xs, 4n))}
    case 13u64: SK2.C_on_circ{sx_s(sx_nth(xs, 1n)), sx_s(sx_nth(xs, 2n)), sx_s(sx_nth(xs, 3n))}
    case 14u64: SK2.C_fix{sx_s(sx_nth(xs, 1n)), to_xp(sx_nth(xs, 2n), ns), to_xp(sx_nth(xs, 3n), ns)}
    case 15u64: SK2.C_fix_x{sx_s(sx_nth(xs, 1n)), to_xp(sx_nth(xs, 2n), ns)}
    case 16u64: SK2.C_fix_y{sx_s(sx_nth(xs, 1n)), to_xp(sx_nth(xs, 2n), ns)}
    case 17u64: SK2.C_fix_var{sx_s(sx_nth(xs, 1n)), to_xp(sx_nth(xs, 2n), ns)}
    case 18u64: SK2.C_on_line{sx_s(sx_nth(xs, 1n)), sx_s(sx_nth(xs, 2n)), sx_s(sx_nth(xs, 3n))}
    case 19u64: SK2.C_midpoint{sx_s(sx_nth(xs, 1n)), sx_s(sx_nth(xs, 2n)), sx_s(sx_nth(xs, 3n))}
    case 20u64: SK2.C_equal{sx_s(sx_nth(xs, 1n)), sx_s(sx_nth(xs, 2n)), sx_s(sx_nth(xs, 3n)), sx_s(sx_nth(xs, 4n))}
    case 21u64: SK2.C_same{sx_s(sx_nth(xs, 1n)), sx_s(sx_nth(xs, 2n))}
    case 22u64: SK2.C_sym{sx_s(sx_nth(xs, 1n)), sx_s(sx_nth(xs, 2n)), sx_s(sx_nth(xs, 3n)), sx_s(sx_nth(xs, 4n))}
    case _: SK2.C_bad{"sketch-unknown-constraint"}

def sk_cn_chk(ok: Bool, +code: U64, +h: String, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> SK2.SkCn:
  match ok:
    case True{}: sk_cn_mk(code, xs, ns)
    case False{}: SK2.C_bad{"sketch-bad-arity: " ++ h}

def sk_cn_of(+code: U64, +h: String, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> SK2.SkCn:
  sk_cn_chk(Nat.is_eq(List.length(&2, Sx, xs), sk_cn_arity(code)), code, h, xs, ns)

def sk_err_keep(+old: String, +nw: String) -> String:
  Bool.pick(String, String.is_empty(old), nw, old)

def sk_cl_tag(+h: String) -> U64:
  Bool.pick(U64, String.eq(h, "pt"), 1u64,
  Bool.pick(U64, String.eq(h, "var"), 2u64,
  Bool.pick(U64, String.eq(h, "region"), 3u64,
  Bool.pick(U64, Bool.or(String.eq(h, "trace"), Bool.or(String.eq(h, "path"), Bool.or(String.eq(h, "circle"), String.eq(h, "ellipse")))), 4u64,
  Bool.pick(U64, String.eq(h, "fully-constrained"), 5u64,
  Bool.pick(U64, U64.is_lt(0u64, sk_cn_code(h)), 6u64, 0u64))))))

def sk_step_pt(ok: Bool, +fx: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>,
    +pts: List<&2, SK2.SkPt>, +vars: List<&2, SK2.SkVar>, +cns: List<&2, SK2.SkCn>,
    +rgs: List<&2, SK2.SkRg>, +full: Bool, +err: String) -> SK2.Sk:
  match ok:
    case True{}:
      SK2.Sk{SK2.SkPt{sx_s(sx_nth(xs, 1n)), to_xp(sx_nth(xs, 2n), ns), to_xp(sx_nth(xs, 3n), ns), fx} <> pts,
        vars, cns, rgs, full, err}
    case False{}: SK2.Sk{pts, vars, cns, rgs, full, sk_err_keep(err, "sketch-bad-pt")}

def sk_step_var(ok: Bool, +fx: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>,
    +pts: List<&2, SK2.SkPt>, +vars: List<&2, SK2.SkVar>, +cns: List<&2, SK2.SkCn>,
    +rgs: List<&2, SK2.SkRg>, +full: Bool, +err: String) -> SK2.Sk:
  match ok:
    case True{}:
      SK2.Sk{pts, SK2.SkVar{sx_s(sx_nth(xs, 1n)), to_xp(sx_nth(xs, 2n), ns), fx} <> vars, cns, rgs, full, err}
    case False{}: SK2.Sk{pts, vars, cns, rgs, full, sk_err_keep(err, "sketch-bad-var")}

def sk_step_rg(ok: Bool, +x: Sx, +vns: List<&2, String>, +ns: List<&2, NI>,
    +pts: List<&2, SK2.SkPt>, +vars: List<&2, SK2.SkVar>, +cns: List<&2, SK2.SkCn>,
    +rgs: List<&2, SK2.SkRg>, +full: Bool, +err: String) -> SK2.Sk:
  match ok:
    case True{}: SK2.Sk{pts, vars, cns, sk_rg_of(x, vns, ns) <> rgs, full, err}
    case False{}: SK2.Sk{pts, vars, cns, rgs, full, sk_err_keep(err, "sketch-bad-region")}

def sk_step_lp(ok: Bool, +x: Sx, +vns: List<&2, String>, +ns: List<&2, NI>,
    +pts: List<&2, SK2.SkPt>, +vars: List<&2, SK2.SkVar>, +cns: List<&2, SK2.SkCn>,
    +rgs: List<&2, SK2.SkRg>, +full: Bool, +err: String) -> SK2.Sk:
  match ok:
    case True{}: SK2.Sk{pts, vars, cns, SK2.SRg{sk_lp_of(x, vns, ns), []} <> rgs, full, err}
    case False{}: SK2.Sk{pts, vars, cns, rgs, full, sk_err_keep(err, "sketch-bad-loop")}

def sk_fx_at(eq: Bool, +xs: List<&2, Sx>, +i: Nat) -> Bool:
  match eq:
    case False{}: False{}
    case True{}: String.eq(sx_s(sx_nth(xs, i)), "fixed")

def sk_step(tag: U64, +h: String, +x: Sx, +xs: List<&2, Sx>, +vns: List<&2, String>, +ns: List<&2, NI>,
    +pts: List<&2, SK2.SkPt>, +vars: List<&2, SK2.SkVar>, +cns: List<&2, SK2.SkCn>,
    +rgs: List<&2, SK2.SkRg>, +full: Bool, +err: String) -> SK2.Sk:
  match tag:
    case 1u64:
      +n = List.length(&2, Sx, xs)
      +fx = sk_fx_at(Nat.is_eq(n, 5n), xs, 4n)
      sk_step_pt(Bool.or(Nat.is_eq(n, 4n), fx), fx, xs, ns, pts, vars, cns, rgs, full, err)
    case 2u64:
      +n = List.length(&2, Sx, xs)
      +fx = sk_fx_at(Nat.is_eq(n, 4n), xs, 3n)
      sk_step_var(Bool.or(Nat.is_eq(n, 3n), fx), fx, xs, ns, pts, vars, cns, rgs, full, err)
    case 3u64: sk_step_rg(Nat.is_le(2n, List.length(&2, Sx, xs)), x, vns, ns, pts, vars, cns, rgs, full, err)
    case 4u64: sk_step_lp(Nat.is_le(3n, List.length(&2, Sx, xs)), x, vns, ns, pts, vars, cns, rgs, full, err)
    case 5u64: SK2.Sk{pts, vars, cns, rgs, True{}, err}
    case 6u64: SK2.Sk{pts, vars, sk_cn_of(sk_cn_code(h), h, xs, ns) <> cns, rgs, full, err}
    case _: SK2.Sk{pts, vars, cns, rgs, full, sk_err_keep(err, "sketch-unknown-clause: " ++ h)}

def sk_clauses(xs: List<&2, Sx>, +vns: List<&2, String>, +ns: List<&2, NI>, +acc: SK2.Sk) -> SK2.Sk:
  match xs:
    case []:
      SK2.Sk{pts, vars, cns, rgs, full, err} = acc
      SK2.Sk{List.reverse(&2, SK2.SkPt, pts), List.reverse(&2, SK2.SkVar, vars),
        List.reverse(&2, SK2.SkCn, cns), List.reverse(&2, SK2.SkRg, rgs), full, err}
    case +x <> t:
      SK2.Sk{pts, vars, cns, rgs, full, err} = acc
      +ys = sx_xs(x)
      +h = sx_s(sx_nth(ys, 0n))
      sk_clauses(t, vns, ns, sk_step(sk_cl_tag(h), h, x, ys, vns, ns, pts, vars, cns, rgs, full, err))

def sk_body_of(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> SK2.Sk:
  sk_clauses(xs, sk_var_names(xs, []), ns, SK2.sk_empty())

def sk_host_pl(isp: Bool, +x: Sx) -> Bool:
  match isp:
    case True{}: True{}
    case False{}: head_is(x, "face")

def sk_host_is(+x: Sx) -> Bool:
  sk_host_pl(head_is(x, "plane"), x)

def sketch_op_go(hh: Bool, +e1: Sx, +body: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  match hh:
    case True{}: M.O_sketch{True{}, sel_of(e1), sk_body_of(sx_drop(body, 1n), ns)}
    case False{}: M.O_sketch{False{}, M.Sel{0u64, 0n, 0u64, ""}, sk_body_of(body, ns)}

def sketch_op(+xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  +body = sx_drop(xs, 1n)
  +e1 = sx_nth(body, 0n)
  sketch_op_go(sk_host_is(e1), e1, body, ns)

def sk_of_sx_h(hh: Bool, +body: List<&2, Sx>, +ns: List<&2, NI>) -> SK2.Sk:
  match hh:
    case True{}: sk_body_of(sx_drop(body, 1n), ns)
    case False{}: sk_body_of(body, ns)

def sk_of_sx_go(iss: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> SK2.Sk:
  match iss:
    case False{}: SK2.Sk{[], [], [], [], False{}, "expected (sketch ...) expression"}
    case True{}:
      +body = sx_drop(xs, 1n)
      sk_of_sx_h(sk_host_is(sx_nth(body, 0n)), body, ns)

def sk_of_sx(+x: Sx, +ns: List<&2, NI>) -> SK2.Sk:
  sk_of_sx_go(head_is(x, "sketch"), sx_xs(x), ns)

def prism_op_go(on: Bool, +xs: List<&2, Sx>, +e1: Sx, +e2: Sx, +ns: List<&2, NI>) -> M.Op:
  match on:
    case True{}: M.O_prism_on{sel_of(e1), rgs_of(sx_drop(xs, 4n), ns), to_xp(e2, ns), to_xp(sx_nth(xs, 3n), ns)}
    case False{}: M.O_prism{rgs_of(sx_drop(xs, 3n), ns), to_xp(e1, ns), to_xp(e2, ns)}

def prism_op_f(isp: Bool, +xs: List<&2, Sx>, +e1: Sx, +e2: Sx, +ns: List<&2, NI>) -> M.Op:
  match isp:
    case True{}: prism_op_go(True{}, xs, e1, e2, ns)
    case False{}: prism_op_go(head_is(e1, "face"), xs, e1, e2, ns)

def prism_op_sk(iss: Bool, +xs: List<&2, Sx>, +e1: Sx, +e2: Sx, +ns: List<&2, NI>) -> M.Op:
  match iss:
    case True{}: M.O_prism_sk{u64_of(sx_nth(sx_xs(e1), 1n)), to_xp(e2, ns), to_xp(sx_nth(xs, 3n), ns)}
    case False{}: prism_op_f(head_is(e1, "plane"), xs, e1, e2, ns)

def prism_op(+xs: List<&2, Sx>, +e1: Sx, +e2: Sx, +ns: List<&2, NI>) -> M.Op:
  prism_op_sk(head_is(e1, "sketch"), xs, e1, e2, ns)

def rev_deg(has: Bool, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> X.Xp:
  match has:
    case True{}: to_xp(sx_nth(xs, 2n), ns)
    case False{}: M.xk(360.0f64)

def rev_op_go(iss: Bool, +xs: List<&2, Sx>, +e1: Sx, +ns: List<&2, NI>) -> M.Op:
  match iss:
    case True{}: M.O_rev_sk{u64_of(sx_nth(sx_xs(e1), 1n)), rev_deg(Nat.is_lt(2n, List.length(&2, Sx, xs)), xs, ns)}
    case False{}: M.O_revolve{rgs_of(sx_drop(xs, 1n), ns)}

def rev_op(+xs: List<&2, Sx>, +e1: Sx, +ns: List<&2, NI>) -> M.Op:
  rev_op_go(head_is(e1, "sketch"), xs, e1, ns)

def op_of_core(+h: String, +xs: List<&2, Sx>, +e1: Sx, +e2: Sx, +e3: Sx, +ns: List<&2, NI>) -> M.Op:
  Bool.pick(M.Op, String.eq(h, "prism"), prism_op(xs, e1, e2, ns),
  Bool.pick(M.Op, String.eq(h, "box"), M.O_box{to_xp(e1, ns), to_xp(e2, ns), to_xp(e3, ns)},
  Bool.pick(M.Op, String.eq(h, "cylinder"), M.O_cyl{to_xp(e1, ns), to_xp(e2, ns)},
  Bool.pick(M.Op, String.eq(h, "pad"), M.O_pad{u64_of(e1), sel_of(e2), rgs_of(sx_drop(xs, 4n), ns), to_xp(e3, ns)},
  Bool.pick(M.Op, String.eq(h, "pocket"), M.O_pocket{u64_of(e1), sel_of(e2), rgs_of(sx_drop(xs, 4n), ns), to_xp(e3, ns), is_thru(e3)},
  Bool.pick(M.Op, String.eq(h, "holes"), holes_op(xs, e1, e2, e3, ns),
  Bool.pick(M.Op, String.eq(h, "groove"), groove_op(xs, e1, e2, e3, ns),
  Bool.pick(M.Op, String.eq(h, "keyway"), keyway_op(xs, e1, e2, e3, ns),
  Bool.pick(M.Op, String.eq(h, "screw"), M.O_screw{sx_s(e1), sx_s(e2), to_xp(e3, ns), True{}},
  Bool.pick(M.Op, String.eq(h, "bearing"), M.O_bearing{sx_s(e1), sx_s(e2)},
  Bool.pick(M.Op, String.eq(h, "gear"), M.O_gear{to_xp(e1, ns), u64_of(e2), to_xp(e3, ns), to_xp(sx_nth(xs, 4n), ns), to_xp(sx_nth(xs, 5n), ns)},
  Bool.pick(M.Op, String.eq(h, "xthread"), M.O_xthread{u64_of(e1), sel_of(e2), sx_s(e3), Bool.pick(String, Nat.is_eq(List.length(&2, Sx, xs), 5n), sx_s(sx_nth(xs, 4n)), "")},
  Bool.pick(M.Op, String.eq(h, "revolve"), rev_op(xs, e1, ns),
  Bool.pick(M.Op, String.eq(h, "cone"), M.O_cone{to_xp(e1, ns), to_xp(e2, ns)},
  Bool.pick(M.Op, String.eq(h, "sphere"), M.O_sph{to_xp(e1, ns)},
  Bool.pick(M.Op, String.eq(h, "torus"), M.O_tor{to_xp(e1, ns), to_xp(e2, ns)},
  Bool.pick(M.Op, String.eq(h, "move"), M.O_move{u64_of(e1), to_xp(e2, ns), to_xp(e3, ns), to_xp(sx_nth(xs, 4n), ns), u64_of(sx_nth(xs, 5n))},
  Bool.pick(M.Op, String.eq(h, "rotate"), M.O_rot{u64_of(e1), axis_of(sx_s(e2)), to_xp(e3, ns)},
  Bool.pick(M.Op, String.eq(h, "mirror"), mir_op(e2, u64_of(e1)),
  Bool.pick(M.Op, String.eq(h, "union"), M.O_union{u64_of(e1), u64_of(e2)},
  Bool.pick(M.Op, String.eq(h, "difference"), M.O_difference{u64_of(e1), u64_of(e2)},
  Bool.pick(M.Op, String.eq(h, "intersection"), M.O_intersection{u64_of(e1), u64_of(e2)},
  Bool.pick(M.Op, String.eq(h, "import"), M.O_blob{u64_of(e1), sx_s(e2)},
  M.O_unk{h})))))))))))))))))))))))

def op_of_feat(+h: String, +xs: List<&2, Sx>, +ns: List<&2, NI>) -> M.Op:
  Bool.pick(M.Op, String.eq(h, "sweep"), sw_op(xs, ns),
  Bool.pick(M.Op, String.eq(h, "loft"), lf_op(xs, ns),
  Bool.pick(M.Op, String.eq(h, "chamfer"), ch_op(xs, ns),
  Bool.pick(M.Op, String.eq(h, "fillet"), fil_op(xs, ns),
  Bool.pick(M.Op, String.eq(h, "draft"), dr_op(xs, ns),
  Bool.pick(M.Op, String.eq(h, "offset"), of_op(xs, ns),
  Bool.pick(M.Op, String.eq(h, "shell"), sh_op(xs, ns),
  Bool.pick(M.Op, String.eq(h, "thicken"), tk_op(xs, ns),
  Bool.pick(M.Op, String.eq(h, "pattern"), pat_op(xs, ns),
  Bool.pick(M.Op, String.eq(h, "pattern-holes"), ph_op(xs, ns), M.O_unk{h}))))))))))

def supp_op(+xs: List<&2, Sx>) -> M.Op:
  Bool.pick(M.Op, Bool.and(nat_ok(sx_nth(xs, 1n)), Nat.is_eq(List.length(&2, Sx, xs), 4n)),
    M.O_supp{u64_of(sx_nth(xs, 1n)), sx_show(sx_nth(xs, 2n)) ++ " " ++ sx_show(sx_nth(xs, 3n))}, M.O_unk{"suppressed"})

def op_of_cat(+h: String) -> U64:
  Bool.pick(U64, op_is_sheet(h), 1u64,
    Bool.pick(U64, op_is_surf(h), 2u64,
      Bool.pick(U64, op_is_blade(h), 3u64,
        Bool.pick(U64, op_is_feat(h), 4u64,
          Bool.pick(U64, String.eq(h, "plane"), 5u64,
            Bool.pick(U64, String.eq(h, "sketch"), 6u64,
              Bool.pick(U64, String.eq(h, "suppressed"), 7u64, 0u64)))))))

def op_of_go(c: U64, +h: String, +xs: List<&2, Sx>, +e1: Sx, +e2: Sx, +e3: Sx, +ns: List<&2, NI>) -> M.Op:
  match c:
    case 1u64: op_of_sheet(h, xs, ns)
    case 2u64: op_of_surf(h, xs, ns)
    case 3u64: op_of_blade(h, xs, ns)
    case 4u64: op_of_feat(h, xs, ns)
    case 5u64: plane_op(xs, ns)
    case 6u64: sketch_op(xs, ns)
    case 7u64: supp_op(xs)
    case _: op_of_core(h, xs, e1, e2, e3, ns)

def op_of(+x: Sx, +ns: List<&2, NI>) -> M.Op:
  +xs = sx_xs(x)
  +h = sx_s(sx_nth(xs, 0n))
  +e1 = sx_nth(xs, 1n)
  +e2 = sx_nth(xs, 2n)
  +e3 = sx_nth(xs, 3n)
  op_of_go(op_of_cat(h), h, xs, e1, e2, e3, ns)

def cnt_of(+x: Sx) -> M.Cnt:
  Bool.pick(M.Cnt, String.eq(sx_s(x), "any"), M.C_any{}, M.C_eq{U64.to_nat(u64_of(x))})

def mat_of(+s: String) -> M.Mat:
  Bool.pick(M.Mat, String.eq(s, "create"), M.M_create{}, Bool.pick(M.Mat, String.eq(s, "add"), M.M_add{},
    Bool.pick(M.Mat, String.eq(s, "remove"), M.M_remove{}, Bool.pick(M.Mat, String.eq(s, "same"), M.M_same{}, M.M_unknown{}))))

def it_of(+x: Sx) -> M.It:
  +xs = sx_xs(x)
  M.It{mat_of(sx_s(sx_nth(xs, 1n))), cnt_of(sx_nth(xs, 2n)), cnt_of(sx_nth(xs, 3n)), cnt_of(sx_nth(xs, 4n)),
    cnt_of(sx_nth(xs, 5n))}

def seg_sx(s: F.Seg, +ns: List<&2, NI>) -> Sx:
  match s:
    case F.S_line{x, y}: ls([at("line"), xp_sx(x, ns), xp_sx(y, ns)])
    case F.S_arc{cx, cy, r, x, y, ccw}:
      ls([at("arc"), xp_sx(cx, ns), xp_sx(cy, ns), xp_sx(r, ns), xp_sx(x, ns), xp_sx(y, ns), at(Bool.pick(String, ccw, "ccw", "cw"))])

def segs_sx(ss: List<&2, F.Seg>, +ns: List<&2, NI>) -> List<&2, Sx>:
  match ss:
    case []: []
    case s <> t: seg_sx(s, ns) <> segs_sx(t, ns)

def loop_sx(l: F.Loop, +ns: List<&2, NI>) -> Sx:
  match l:
    case F.L_circ{cx, cy, r}: ls([at("circle"), xp_sx(cx, ns), xp_sx(cy, ns), xp_sx(r, ns)])
    case F.L_path{x, y, segs}: ls(at("path") <> xp_sx(x, ns) <> xp_sx(y, ns) <> segs_sx(segs, ns))
    case F.L_open{x, y, segs}: ls(at("trace") <> xp_sx(x, ns) <> xp_sx(y, ns) <> segs_sx(segs, ns))

def loops_sx(ls0: List<&2, F.Loop>, +ns: List<&2, NI>) -> List<&2, Sx>:
  match ls0:
    case []: []
    case l <> t: loop_sx(l, ns) <> loops_sx(t, ns)

def rgs_sx(rs: List<&2, F.Region>, +ns: List<&2, NI>) -> List<&2, Sx>:
  match rs:
    case []: []
    case r <> t:
      F.Rg{o, hs} = r
      ls(at("region") <> loop_sx(o, ns) <> loops_sx(hs, ns)) <> rgs_sx(t, ns)

def along_sx(rs: List<&2, F.Region>, +wall: Bool, +ns: List<&2, NI>) -> List<&2, Sx>:
  match rs:
    case []: []
    case r <> t:
      F.Rg{o, hs} = r
      ls([at(Bool.pick(String, wall, "wall", "along")), loop_sx(o, ns)]) <> rgs_sx(t, ns)

def hls_sx(hs: List<&2, M.Hl>, +ns: List<&2, NI>) -> List<&2, Sx>:
  match hs:
    case []: []
    case h <> t:
      M.Hl{x, y, r} = h
      ls([at("hole"), xp_sx(x, ns), xp_sx(y, ns), xp_sx(r, ns)]) <> hls_sx(t, ns)

def hs_word(+k: U64) -> String:
  Bool.pick(String, U64.is_eq(k, 1u64), "clearance", Bool.pick(String, U64.is_eq(k, 2u64), "counterbore",
    Bool.pick(String, U64.is_eq(k, 3u64), "countersink", Bool.pick(String, U64.is_eq(k, 7u64), "insert", "tapped"))))

def hs_tail(+k: U64, +x: Sx, +y: Sx) -> List<&2, Sx>:
  Bool.pick(List<&2, Sx>, U64.is_eq(k, 5u64), [x, y, at("modelled")], [x, y])

def hs_cls_sx(+cls: String, +rest: List<&2, Sx>) -> List<&2, Sx>:
  Bool.pick(List<&2, Sx>, String.is_empty(cls), rest, at(cls) <> rest)

def hs_sxk(+k: U64, +sz: String, +cls: String, +x: X.Xp, +y: X.Xp, +ns: List<&2, NI>) -> Sx:
  ls(at(hs_word(k)) <> at(sz) <> hs_cls_sx(cls, hs_tail(k, xp_sx(x, ns), xp_sx(y, ns))))

def hs_sx(k: U64, +sz: String, +cls: String, x: X.Xp, y: X.Xp, r: X.Xp, +ns: List<&2, NI>) -> Sx:
  match k:
    case 0u64: ls([at("hole"), xp_sx(x, ns), xp_sx(y, ns), xp_sx(r, ns)])
    case 6u64: ls([at("dbore"), at(sz), xp_sx(x, ns), xp_sx(y, ns), xp_sx(r, ns)])
    case _: hs_sxk(k, sz, cls, x, y, ns)

def hss_sx(hs: List<&2, M.Hs>, +ns: List<&2, NI>) -> List<&2, Sx>:
  match hs:
    case []: []
    case h <> t:
      M.Hs{k, +sz, +cls, x, y, r} = h
      hs_sx(k, sz, cls, x, y, r, ns) <> hss_sx(t, ns)

def sel_sx(s: M.Sel) -> Sx:
  M.Sel{+nd, +k, +side, +nm} = s
  Bool.pick(Sx, U64.is_eq(side, 2u64),
    ls([at("plane"), at(U64.show(nd))]),
    Bool.pick(Sx, U64.is_eq(side, 3u64),
      ls([at("sketch"), at(U64.show(nd))]),
      Bool.pick(Sx, String.is_empty(nm),
        ls([at("face"), at(U64.show(nd)), at(Nat.show(k)), at(Bool.pick(String, U64.is_eq(side, 1u64), "bottom", "top"))]),
        ls([at("face"), at(U64.show(nd)), at(nm)]))))

def mir_sx(+ax: U64, +f: M.Sel) -> Sx:
  Bool.pick(Sx, U64.is_eq(ax, 9u64), sel_sx(f), at(pl_std_s(ax)))

def amt_sx(+thru: Bool, x: X.Xp, +ns: List<&2, NI>) -> Sx:
  Bool.pick(Sx, thru, at("through"), xp_sx(x, ns))

def pt_sx(+a: X.Xp, +b: X.Xp, +c: X.Xp, +ns: List<&2, NI>) -> Sx:
  ls([at("pt"), xp_sx(a, ns), xp_sx(b, ns), xp_sx(c, ns)])

def xp_nth(xs: List<&2, X.Xp>, +i: Nat) -> X.Xp:
  match xs:
    case []: X.X_k{0.0f64}
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: xp_nth(t, j)

def ptg_go2(left: Nat, +xs: List<&2, X.Xp>, +o: Nat, +ns: List<&2, NI>) -> List<&2, Sx>:
  match left:
    case 0n: []
    case 1n+k:
      pt_sx(xp_nth(xs, o), xp_nth(xs, Nat.add(o, 1n)), xp_nth(xs, Nat.add(o, 2n)), ns) <>
        ptg_go2(k, xs, Nat.add(o, 3n), ns)

def ptg_go(+xs: List<&2, X.Xp>, +ns: List<&2, NI>) -> List<&2, Sx>:
  ptg_go2(Nat.div(List.length(&2, X.Xp, xs), 3n), xs, 0n, ns)

def us_sx(xs: List<&2, U64>) -> List<&2, Sx>:
  match xs:
    case []: []
    case +h <> t: at(U64.show(h)) <> us_sx(t)

def plane_sx_off(isp: Bool, +base: U64, +f: M.Sel, +d: Sx) -> Sx:
  match isp:
    case True{}: ls([at("plane"), at("offset"), at(U64.show(base)), d])
    case False{}: ls([at("plane"), at("offset"), at(U64.show(base)), sel_sx(f), d])

def plane_sx_ang(isp: Bool, +base: U64, +f: M.Sel, +ax: U64, +deg: Sx) -> Sx:
  match isp:
    case True{}: ls([at("plane"), at("angle"), at(U64.show(base)), at(axis_s(ax)), deg])
    case False{}: ls([at("plane"), at("angle"), at(U64.show(base)), sel_sx(f), at(axis_s(ax)), deg])

def plane_sx(kind: U64, +base: U64, +f: M.Sel, +ax: U64, +xs: List<&2, X.Xp>, +ns: List<&2, NI>) -> Sx:
  match kind:
    case 0u64: ls([at("plane"), at(pl_std_s(ax)), xp_sx(xp_nth(xs, 0n), ns)])
    case 1u64: ls(at("plane") <> sk_xs_sx(xs, ns))
    case 2u64: ls(at("plane") <> sk_xs_sx(xs, ns))
    case 3u64: ls(at("plane") <> at("3pt") <> sk_xs_sx(xs, ns))
    case 4u64: plane_sx_off(M.sel_is_plane(f), base, f, xp_sx(xp_nth(xs, 0n), ns))
    case 5u64: plane_sx_ang(M.sel_is_plane(f), base, f, ax, xp_sx(xp_nth(xs, 0n), ns))
    case _: ls([at("plane")])

def sk_pt_sx(p: SK2.SkPt, +ns: List<&2, NI>) -> Sx:
  SK2.SkPt{nm, x, y, fx} = p
  ls(sx_cat([at("pt"), at(nm), xp_sx(x, ns), xp_sx(y, ns)], Bool.pick(List<&2, Sx>, fx, [at("fixed")], [])))

def sk_pts_sx(ps: List<&2, SK2.SkPt>, +ns: List<&2, NI>) -> List<&2, Sx>:
  match ps:
    case []: []
    case p <> t: sk_pt_sx(p, ns) <> sk_pts_sx(t, ns)

def sk_var_sx(v: SK2.SkVar, +ns: List<&2, NI>) -> Sx:
  SK2.SkVar{nm, x, fx} = v
  ls(sx_cat([at("var"), at(nm), xp_sx(x, ns)], Bool.pick(List<&2, Sx>, fx, [at("fixed")], [])))

def sk_vars_sx(vs: List<&2, SK2.SkVar>, +ns: List<&2, NI>) -> List<&2, Sx>:
  match vs:
    case []: []
    case v <> t: sk_var_sx(v, ns) <> sk_vars_sx(t, ns)

def sk_cn_sx(c: SK2.SkCn, +ns: List<&2, NI>) -> Sx:
  match c:
    case SK2.C_coinc{p, q}: ls([at("coincident"), at(p), at(q)])
    case SK2.C_horiz{a, b}: ls([at("horizontal"), at(a), at(b)])
    case SK2.C_vert{a, b}: ls([at("vertical"), at(a), at(b)])
    case SK2.C_dist{p, q, d}: ls([at("dist"), at(p), at(q), xp_sx(d, ns)])
    case SK2.C_hdist{p, q, d}: ls([at("hdist"), at(p), at(q), xp_sx(d, ns)])
    case SK2.C_vdist{p, q, d}: ls([at("vdist"), at(p), at(q), xp_sx(d, ns)])
    case SK2.C_radius{r, v}: ls([at("radius"), at(r), xp_sx(v, ns)])
    case SK2.C_angle{a, b, cc, d, deg}: ls([at("angle"), at(a), at(b), at(cc), at(d), xp_sx(deg, ns)])
    case SK2.C_par{a, b, cc, d}: ls([at("parallel"), at(a), at(b), at(cc), at(d)])
    case SK2.C_perp{a, b, cc, d}: ls([at("perp"), at(a), at(b), at(cc), at(d)])
    case SK2.C_tan_lc{a, b, o, r}: ls([at("tangent"), at(a), at(b), at(o), at(r)])
    case SK2.C_tan_cc{o1, r1, o2, r2}: ls([at("tangent-cc"), at(o1), at(r1), at(o2), at(r2)])
    case SK2.C_on_circ{p, o, r}: ls([at("on-circle"), at(p), at(o), at(r)])
    case SK2.C_fix{p, x, y}: ls([at("fix"), at(p), xp_sx(x, ns), xp_sx(y, ns)])
    case SK2.C_fix_x{p, v}: ls([at("fix-x"), at(p), xp_sx(v, ns)])
    case SK2.C_fix_y{p, v}: ls([at("fix-y"), at(p), xp_sx(v, ns)])
    case SK2.C_fix_var{r, v}: ls([at("fix-var"), at(r), xp_sx(v, ns)])
    case SK2.C_on_line{p, a, b}: ls([at("on-line"), at(p), at(a), at(b)])
    case SK2.C_midpoint{m, a, b}: ls([at("midpoint"), at(m), at(a), at(b)])
    case SK2.C_equal{a, b, cc, d}: ls([at("equal"), at(a), at(b), at(cc), at(d)])
    case SK2.C_same{r1, r2}: ls([at("same"), at(r1), at(r2)])
    case SK2.C_sym{p, q, a, b}: ls([at("symmetric"), at(p), at(q), at(a), at(b)])
    case SK2.C_bad{w}: ls([at("bad"), at(w)])

def sk_cns_sx(cs: List<&2, SK2.SkCn>, +ns: List<&2, NI>) -> List<&2, Sx>:
  match cs:
    case []: []
    case c <> t: sk_cn_sx(c, ns) <> sk_cns_sx(t, ns)

def sk_rad_sx(uv: Bool, +r: String, +rx: X.Xp, +ns: List<&2, NI>) -> Sx:
  match uv:
    case True{}: at(r)
    case False{}: xp_sx(rx, ns)

def ats(ss: List<&2, String>) -> List<&2, Sx>:
  match ss:
    case []: []
    case +s <> t: at(s) <> ats(t)

def sk_seg_sx(s: SK2.SkSeg, +ns: List<&2, NI>) -> Sx:
  match s:
    case SK2.SG_line{to}: ls([at("line"), at(to)])
    case SK2.SG_spl{via}: ls(at("spline") <> ats(via))
    case SK2.SG_arc{c, r, rx, uv, to, ccw}:
      ls([at("arc"), at(c), sk_rad_sx(uv, r, rx, ns), at(to), at(Bool.pick(String, ccw, "ccw", "cw"))])

def sk_segs_sx(ss: List<&2, SK2.SkSeg>, +ns: List<&2, NI>) -> List<&2, Sx>:
  match ss:
    case []: []
    case s <> t: sk_seg_sx(s, ns) <> sk_segs_sx(t, ns)

def sk_lp_sx(l: SK2.SkLp, +ns: List<&2, NI>) -> Sx:
  match l:
    case SK2.SL_path{st, ss}: ls(at("path") <> at(st) <> sk_segs_sx(ss, ns))
    case SK2.SL_open{st, ss}: ls(at("trace") <> at(st) <> sk_segs_sx(ss, ns))
    case SK2.SL_circ{c, r, rx, uv}: ls([at("circle"), at(c), sk_rad_sx(uv, r, rx, ns)])
    case SK2.SL_ell{c, a, b}: ls([at("ellipse"), at(c), at(a), at(b)])

def sk_lps_sx(ls1: List<&2, SK2.SkLp>, +ns: List<&2, NI>) -> List<&2, Sx>:
  match ls1:
    case []: []
    case l <> t: sk_lp_sx(l, ns) <> sk_lps_sx(t, ns)

def sk_rg_sx(r: SK2.SkRg, +ns: List<&2, NI>) -> Sx:
  SK2.SRg{o, hs} = r
  ls(at("region") <> sk_lp_sx(o, ns) <> sk_lps_sx(hs, ns))

def sk_rgs_sx(rs: List<&2, SK2.SkRg>, +ns: List<&2, NI>) -> List<&2, Sx>:
  match rs:
    case []: []
    case r <> t: sk_rg_sx(r, ns) <> sk_rgs_sx(t, ns)

def sketch_sx(hh: Bool, +host: M.Sel, +sk: SK2.Sk, +ns: List<&2, NI>) -> Sx:
  SK2.Sk{pts, vars, cns, rgs, full, err} = sk
  +hd = Bool.pick(List<&2, Sx>, hh, [sel_sx(host)], [])
  +fc = Bool.pick(List<&2, Sx>, full, [ls([at("fully-constrained")])], [])
  ls(at("sketch") <> sx_cat(hd, sx_cat(sk_pts_sx(pts, ns), sx_cat(sk_vars_sx(vars, ns), sx_cat(sk_cns_sx(cns, ns), sx_cat(fc, sk_rgs_sx(rgs, ns)))))))

def face_sxs(+base: U64, fs: List<&2, String>) -> List<&2, Sx>:
  match fs:
    case []: []
    case +s <> t: ls([at("face"), at(U64.show(base)), at(s)]) <> face_sxs(base, t)

def sw_to_sx(to: U64, +rs: List<&2, Sx>) -> List<&2, Sx>:
  match to:
    case 0u64: rs
    case +d: [ls([at("sketch"), at(U64.show(d))])]

def rev_deg_sx(deg: X.Xp, +ns: List<&2, NI>) -> List<&2, Sx>:
  match deg:
    case X.X_k{+v}: Bool.pick(List<&2, Sx>, F64.is_eq(v, 360.0f64), [], [xp_sx(X.X_k{v}, ns)])
    case +d: [xp_sx(d, ns)]

def op_sx(o: M.Op, +ns: List<&2, NI>) -> Sx:
  match o:
    case M.O_prism{rs, z0, z1}: ls(at("prism") <> xp_sx(z0, ns) <> xp_sx(z1, ns) <> rgs_sx(rs, ns))
    case M.O_prism_on{f, rs, z0, z1}: ls(at("prism") <> sel_sx(f) <> xp_sx(z0, ns) <> xp_sx(z1, ns) <> rgs_sx(rs, ns))
    case M.O_plane{kind, base, f, ax, xs}: plane_sx(kind, base, f, ax, xs, ns)
    case M.O_sketch{hh, host, sk}: sketch_sx(hh, host, sk, ns)
    case M.O_prism_sk{sk, z0, z1}: ls([at("prism"), ls([at("sketch"), at(U64.show(sk))]), xp_sx(z0, ns), xp_sx(z1, ns)])
    case M.O_sw_sk{sk, to, rs}: ls(at("sweep") <> ls([at("sketch"), at(U64.show(sk))]) <> sw_to_sx(to, rgs_sx(rs, ns)))
    case M.O_loft_sk{sk, to}: ls([at("loft"), ls([at("sketch"), at(U64.show(sk))]), ls([at("sketch"), at(U64.show(to))])])
    case M.O_rev_sk{sk, deg}: ls(at("revolve") <> ls([at("sketch"), at(U64.show(sk))]) <> rev_deg_sx(deg, ns))
    case M.O_box{x, y, z}: ls([at("box"), xp_sx(x, ns), xp_sx(y, ns), xp_sx(z, ns)])
    case M.O_cyl{r, h}: ls([at("cylinder"), xp_sx(r, ns), xp_sx(h, ns)])
    case M.O_pad{base, f, rs, h}: ls(at("pad") <> at(U64.show(base)) <> sel_sx(f) <> xp_sx(h, ns) <> rgs_sx(rs, ns))
    case M.O_pocket{base, f, rs, d, +thru}:
      ls(at("pocket") <> at(U64.show(base)) <> sel_sx(f) <> amt_sx(thru, d, ns) <> rgs_sx(rs, ns))
    case M.O_holes{base, f, hs, d, +thru}:
      ls(at("holes") <> at(U64.show(base)) <> sel_sx(f) <> amt_sx(thru, d, ns) <> hls_sx(hs, ns))
    case M.O_sholes{base, f, hs, d, +thru}:
      ls(at("holes") <> at(U64.show(base)) <> sel_sx(f) <> amt_sx(thru, d, ns) <> hss_sx(hs, ns))
    case M.O_groove{base, f, +std, z}: ls([at("groove"), at(U64.show(base)), sel_sx(f), ls([at("ring"), at(std)]), xp_sx(z, ns)])
    case M.O_xthread{base, f, +sz, +cls}: ls(at("xthread") <> at(U64.show(base)) <> sel_sx(f) <> at(sz) <> hs_cls_sx(cls, []))
    case M.O_screw{+std, +sz, l, thr}: ls([at("screw"), at(std), at(sz), xp_sx(l, ns)])
    case M.O_bearing{+g, +part}: ls([at("bearing"), at(g), at(part)])
    case M.O_gear{m, +z, b, ds, bore}: ls([at("gear"), xp_sx(m, ns), at(U64.show(z)), xp_sx(b, ns), xp_sx(ds, ns), xp_sx(bore, ns)])
    case M.O_keyway{base, f, +side, l, z, +thru}:
      ls(at("keyway") <> at(U64.show(base)) <> sel_sx(f) <> at(side_s(side)) <> Bool.pick(List<&2, Sx>, thru, [at("through")], [xp_sx(l, ns), xp_sx(z, ns)]))
    case M.O_move{base, tx, ty, tz, q}:
      ls([at("move"), at(U64.show(base)), xp_sx(tx, ns), xp_sx(ty, ns), xp_sx(tz, ns), at(U64.show(q))])
    case M.O_rot{base, ax, deg}: ls([at("rotate"), at(U64.show(base)), at(axis_s(ax)), xp_sx(deg, ns)])
    case M.O_unk{name}: ls([at(name)])
    case M.O_revolve{rs}: ls(at("revolve") <> rgs_sx(rs, ns))
    case M.O_cone{r, h}: ls([at("cone"), xp_sx(r, ns), xp_sx(h, ns)])
    case M.O_sph{r}: ls([at("sphere"), xp_sx(r, ns)])
    case M.O_tor{bigr, r}: ls([at("torus"), xp_sx(bigr, ns), xp_sx(r, ns)])
    case M.O_union{a, b}: ls([at("union"), at(U64.show(a)), at(U64.show(b))])
    case M.O_difference{a, b}: ls([at("difference"), at(U64.show(a)), at(U64.show(b))])
    case M.O_intersection{a, b}: ls([at("intersection"), at(U64.show(a)), at(U64.show(b))])
    case M.O_sw_line{z, rs, g, gd, tw}:
      ls(at("sweep") <> ls([at("line"), xp_sx(z, ns)]) <> sx_cat(rgs_sx(rs, ns), sx_cat(guide_xs(g, gd), tw_xs(tw))))
    case M.O_sw_arc{deg, rs, g, gd, tw}:
      ls(at("sweep") <> ls([at("arc"), at(U64.show(deg))]) <> sx_cat(rgs_sx(rs, ns), sx_cat(guide_xs(g, gd), tw_xs(tw))))
    case M.O_sw_path{rs, +wall}: ls(at("sweep") <> along_sx(rs, wall, ns))
    case M.O_loft{z, bot, top, twist, cont}:
      ls(at("loft") <> xp_sx(z, ns) <> sx_cat(rgs_sx([bot], ns), sx_cat(rgs_sx([top], ns), sx_cat(tw_xs(twist), cont_xs(cont)))))
    case M.O_chamfer{base, d}: ls([at("chamfer"), at(U64.show(base)), xp_sx(d, ns)])
    case M.O_echamf{base, f, cx, cy, r, c, fl}: ls([at(Bool.pick(String, fl, "fillet", "chamfer")), at(U64.show(base)), sel_sx(f), ls([at("circle"), xp_sx(cx, ns), xp_sx(cy, ns), xp_sx(r, ns)]), xp_sx(c, ns)])
    case M.O_lchamf{base, nd, n1, n2, c}: ls([at("chamfer"), at(U64.show(base)), ls([at("edge"), at(U64.show(nd)), at(n1), at(n2)]), xp_sx(c, ns)])
    case M.O_fillet{base, r}: ls([at("fillet"), at(U64.show(base)), xp_sx(r, ns)])
    case M.O_fillet_e{base, n, r0, r1}:
      ls([at("fillet"), at(U64.show(base)), ls([at("edge"), at(U64.show(n))]), xp_sx(r0, ns), xp_sx(r1, ns)])
    case M.O_lfillet{base, nd, n1, n2, r0, r1}:
      ls([at("fillet"), at(U64.show(base)), ls([at("edge"), at(U64.show(nd)), at(n1), at(n2)]), xp_sx(r0, ns), xp_sx(r1, ns)])
    case M.O_rim{base, nd, n1, n2, r, fl}:
      ls([at(Bool.pick(String, fl, "fillet", "chamfer")), at(U64.show(base)), ls([at("rim"), at(U64.show(nd)), at(n1), at(n2)]), xp_sx(r, ns)])
    case M.O_draft{base, inset}: ls([at("draft"), at(U64.show(base)), xp_sx(inset, ns)])
    case M.O_draft_f{+base, ref, deg, fs}: ls(at("draft") <> at(U64.show(base)) <> sel_sx(ref) <> xp_sx(deg, ns) <> face_sxs(base, fs))
    case M.O_offset{base, d}: ls([at("offset"), at(U64.show(base)), xp_sx(d, ns)])
    case M.O_shell{base, t, open}: ls(at("shell") <> at(U64.show(base)) <> xp_sx(t, ns) <> open_xs(open))
    case M.O_shell_f{+base, t, fs}: ls(at("shell") <> at(U64.show(base)) <> xp_sx(t, ns) <> face_sxs(base, fs))
    case M.O_mirror{base, +ax, +f}: ls([at("mirror"), at(U64.show(base)), mir_sx(ax, f)])
    case M.O_supp{base, txt}: ls([at("suppressed"), at(U64.show(base)), at(txt)])
    case M.O_thicken{base, t}: ls([at("thicken"), at(U64.show(base)), xp_sx(t, ns)])
    case M.O_pat_lin{base, nx, dx, ny, dy, nz, dz}:
      ls([at("pattern"), at(U64.show(base)), ls([at("linear"), at(U64.show(nx)), xp_sx(dx, ns), at(U64.show(ny)), xp_sx(dy, ns), at(U64.show(nz)), xp_sx(dz, ns)])])
    case M.O_pat_circ{base, n, r}:
      ls([at("pattern"), at(U64.show(base)), ls([at("circular"), at(U64.show(n)), xp_sx(r, ns)])])
    case M.O_ph_lin{base, f, nx, ny, dx, dy, x0, y0, r, d, thru}:
      ls([at("pattern-holes"), at(U64.show(base)), sel_sx(f), ls([at("linear"), at(U64.show(nx)), at(U64.show(ny)), xp_sx(dx, ns), xp_sx(dy, ns), xp_sx(x0, ns), xp_sx(y0, ns)]), ls([at("hole"), xp_sx(r, ns)]), amt_sx(thru, d, ns)])
    case M.O_ph_circ{base, f, n, rad, cx, cy, r, d, thru}:
      ls([at("pattern-holes"), at(U64.show(base)), sel_sx(f), ls([at("circular"), at(U64.show(n)), xp_sx(rad, ns), xp_sx(cx, ns), xp_sx(cy, ns)]), ls([at("hole"), xp_sx(r, ns)]), amt_sx(thru, d, ns)])
    case M.O_flat{l, w, t}: ls([at("flat"), xp_sx(l, ns), xp_sx(w, ns), xp_sx(t, ns)])
    case M.O_bend{base, n, r, deg}:
      ls([at("bend"), at(U64.show(base)), ls([at("edge"), at(U64.show(n))]), xp_sx(r, ns), at(U64.show(deg))])
    case M.O_hem{base, n, l}:
      ls([at("hem"), at(U64.show(base)), ls([at("edge"), at(U64.show(n))]), xp_sx(l, ns)])
    case M.O_sheet{t, w, l0, bs}: ls(at("sheet") <> xp_sx(t, ns) <> xp_sx(w, ns) <> xp_sx(l0, ns) <> gbs_sx(bs, ns))
    case M.O_loft_open{z, bot, top, twist, cont}:
      ls(at("loft-open") <> xp_sx(z, ns) <> sx_cat(rgs_sx([bot], ns), sx_cat(rgs_sx([top], ns), sx_cat(tw_xs(twist), cont_xs(cont)))))
    case M.O_sw_open{deg, rs, g, gd, tw}:
      ls(at("sweep-open") <> ls([at("arc"), at(U64.show(deg))]) <> sx_cat(rgs_sx(rs, ns), sx_cat(guide_xs(g, gd), tw_xs(tw))))
    case M.O_patch{ps}: ls(at("patch") <> ptg_go(ps, ns))
    case M.O_thicken_open{base, t}: ls([at("thicken-open"), at(U64.show(base)), xp_sx(t, ns)])
    case M.O_naca4{m, p, t, c, n}:
      ls([at("naca4"), at(U64.show(m)), at(U64.show(p)), at(U64.show(t)), xp_sx(c, ns), at(U64.show(n))])
    case M.O_blade{secs, z, tw, tp}:
      ls(sx_cat([at("blade")], sx_cat(us_sx(secs), [xp_sx(z, ns), at(U64.show(tw)), at(U64.show(tp))])))
    case M.O_skin{secs}: ls(at("skin") <> sk_secs_sx(secs, ns))
    case M.O_blob{fmt, payload}: ls([at("import"), at(U64.show(fmt)), at(payload)])

def cnt_sx(c: M.Cnt) -> Sx:
  match c:
    case M.C_any{}: at("any")
    case M.C_eq{n}: at(Nat.show(n))

def it_sx(i: M.It) -> Sx:
  M.It{mat, fc, fm, sh, ho} = i
  ls([at("intent"), at(M.mat_show(mat)), cnt_sx(fc), cnt_sx(fm), cnt_sx(sh), cnt_sx(ho)])

def pm_sx(p: M.Param) -> Sx:
  M.Pm{id, name, dim, +cls} = p
  M.Dm{nom, lo, hi} = dim
  ls(List.append(&2, Sx, [at("param"), at(U64.show(id)), at(name), at(f_show(nom)), at(f_show(lo)), at(f_show(hi))], Bool.pick(List<&2, Sx>, String.is_empty(cls), [], [at(cls)])))

def nd_sx(n: M.Node, +ns: List<&2, NI>) -> Sx:
  M.Nd{id, op, it} = n
  ls([at("node"), at(U64.show(id)), op_sx(op, ns), it_sx(it)])

def nis_of(ps: List<&2, M.Param>) -> List<&2, NI>:
  match ps:
    case []: []
    case p <> t:
      M.Pm{id, name, dim, cls} = p
      NI{name, id} <> nis_of(t)

def pms_sx(ps: List<&2, M.Param>) -> List<&2, Sx>:
  match ps:
    case []: []
    case p <> t: pm_sx(p) <> pms_sx(t)

def nds_sx(xs: List<&2, M.Node>, +ns: List<&2, NI>) -> List<&2, Sx>:
  match xs:
    case []: []
    case n <> t: nd_sx(n, ns) <> nds_sx(t, ns)

def part_lines(xs: List<&2, Sx>) -> String:
  match xs:
    case []: ""
    case +x <> t: sx_show(x) ++ "\n" ++ part_lines(t)

def mt_same(+g: String, +rho: F64, +cte: F64, +e: F64, +nu: F64) -> Bool:
  +a = SD.mat(g)
  Bool.and(Bool.and(F64.is_eq(rho, SD.fv(a, 0n)), F64.is_eq(cte, SD.fv(a, 1n))), Bool.and(F64.is_eq(e, SD.fv(a, 2n)), F64.is_eq(nu, SD.fv(a, 3n))))

def mt_el(+e: F64, +nu: F64) -> List<&2, Sx>:
  Bool.pick(List<&2, Sx>, F64.is_eq(e, e), [at(f_show(e)), at(f_show(nu))], [])

def mt_sx(m: M.Grade) -> Sx:
  M.Gr{+n, +g, +rho, +cte, +e, +nu} = m
  Bool.pick(Sx, mt_same(g, rho, cte, e, nu), ls([at("material"), at(U64.show(n)), at(g)]),
    ls(List.append(&2, Sx, [at("material"), at(U64.show(n)), at(g), at(f_show(rho)), at(f_show(cte))], mt_el(e, nu))))

def mts_sx(xs: List<&2, M.Grade>) -> List<&2, Sx>:
  match xs:
    case []: []
    case m <> t: mt_sx(m) <> mts_sx(t)

def th_sx(t: M.Thr) -> Sx:
  M.Th{n, nm, f, d, c, z0, z1} = t
  ls([at("thread"), at(U64.show(n)), at(nm), at(f), at(d), at(c), at(f_show(z0)), at(f_show(z1))])

def ths_sx(xs: List<&2, M.Thr>) -> List<&2, Sx>:
  match xs:
    case []: []
    case h <> t: th_sx(h) <> ths_sx(t)

def pr_sx(r: M.PartRef) -> Sx:
  M.PR{nm, nd} = r
  ls([at("part"), at(nm), at(U64.show(nd))])

def prs_sx(xs: List<&2, M.PartRef>) -> List<&2, Sx>:
  match xs:
    case []: []
    case h <> t: pr_sx(h) <> prs_sx(t)

def ad_sx_ps(+nm: String, r: PS) -> Sx:
  PS{ok, +xs} = r
  ls(at("assembly") <> at(nm) <> sx_drop(sx_xs(sx_nth(xs, 0n)), 1n))

def ad_sx(a: M.AsmDef) -> Sx:
  M.AD{+nm, +body} = a
  ad_sx_ps(nm, parse(body))

def ads_sx(xs: List<&2, M.AsmDef>) -> List<&2, Sx>:
  match xs:
    case []: []
    case h <> t: ad_sx(h) <> ads_sx(t)

def tg_sx(t: M.Tag) -> Sx:
  M.Tg{n, k, v} = t
  ls([at("tag"), at(U64.show(n)), at(k), at(v)])

def tgs_sx(xs: List<&2, M.Tag>) -> List<&2, Sx>:
  match xs:
    case []: []
    case h <> t: tg_sx(h) <> tgs_sx(t)

def part_show(+p: M.Part) -> String:
  M.Pt{+ps, ns, +ms, +ts, +pts, +asms, +tgs} = p
  "(bendcad 1)\n" ++ part_lines(List.append(&2, Sx, pms_sx(ps), List.append(&2, Sx, nds_sx(ns, nis_of(ps)),
    List.append(&2, Sx, mts_sx(ms), List.append(&2, Sx, ths_sx(ts),
      List.append(&2, Sx, prs_sx(pts), List.append(&2, Sx, ads_sx(asms), tgs_sx(tgs))))))))

def pm_of(+x: Sx) -> M.Param:
  +xs = sx_xs(x)
  +nom = some_v(num(sx_s(sx_nth(xs, 3n))))
  +lo = num(sx_s(sx_nth(xs, 4n)))
  +hi = num(sx_s(sx_nth(xs, 5n)))
  M.Pm{u64_of(sx_nth(xs, 1n)), sx_s(sx_nth(xs, 2n)),
    M.Dm{nom, Bool.pick(F64, is_some(lo), some_v(lo), nom), Bool.pick(F64, is_some(hi), some_v(hi), nom)}, Bool.pick(String, Nat.is_lt(6n, List.length(&2, Sx, xs)), sx_s(sx_nth(xs, 6n)), "")}

def pms_of(xs: List<&2, Sx>) -> List<&2, M.Param>:
  match xs:
    case []: []
    case +x <> t:
      +r = pms_of(t)
      Bool.pick(List<&2, M.Param>, head_is(x, "param"), pm_of(x) <> r, r)

def nd_one(isn: Bool, +x: Sx, +ns: List<&2, NI>) -> List<&2, M.Node>:
  match isn:
    case False{}: []
    case True{}:
      +ys = sx_xs(x)
      [M.Nd{u64_of(sx_nth(ys, 1n)), op_of(sx_nth(ys, 2n), ns), it_of(sx_nth(ys, 3n))}]

def nds_of(xs: List<&2, Sx>, +ns: List<&2, NI>) -> List<&2, M.Node>:
  match xs:
    case []: []
    case +x <> t: List.append(&2, M.Node, nd_one(head_is(x, "node"), x, ns), nds_of(t, ns))

def fnum_or(+x: Sx) -> F64:
  +n = num(sx_s(x))
  Bool.pick(F64, is_some(n), some_v(n), F64.nan())

def mt_tab(+n: U64, +g: String) -> M.Grade:
  +a = SD.mat(g)
  M.Gr{n, g, SD.fv(a, 0n), SD.fv(a, 1n), SD.fv(a, 2n), SD.fv(a, 3n)}

def mt_lit(+n: U64, +g: String, +xs: List<&2, Sx>) -> M.Grade:
  M.Gr{n, g, fnum_or(sx_nth(xs, 3n)), fnum_or(sx_nth(xs, 4n)), fnum_or(sx_nth(xs, 5n)), fnum_or(sx_nth(xs, 6n))}

def mt_of(+x: Sx) -> M.Grade:
  +xs = sx_xs(x)
  +n = u64_of(sx_nth(xs, 1n))
  +g = sx_s(sx_nth(xs, 2n))
  Bool.pick(M.Grade, Nat.is_eq(List.length(&2, Sx, xs), 3n), mt_tab(n, g), mt_lit(n, g, xs))

def mts_of(xs: List<&2, Sx>) -> List<&2, M.Grade>:
  match xs:
    case []: []
    case +x <> t:
      +r = mts_of(t)
      Bool.pick(List<&2, M.Grade>, head_is(x, "material"), mt_of(x) <> r, r)

def th_of(+x: Sx) -> M.Thr:
  +xs = sx_xs(x)
  M.Th{u64_of(sx_nth(xs, 1n)), sx_s(sx_nth(xs, 2n)), sx_s(sx_nth(xs, 3n)), sx_s(sx_nth(xs, 4n)), sx_s(sx_nth(xs, 5n)),
    fnum_or(sx_nth(xs, 6n)), fnum_or(sx_nth(xs, 7n))}

def ths_of(xs: List<&2, Sx>) -> List<&2, M.Thr>:
  match xs:
    case []: []
    case +x <> t:
      +r = ths_of(t)
      Bool.pick(List<&2, M.Thr>, head_is(x, "thread"), th_of(x) <> r, r)

def pr_of(+x: Sx) -> M.PartRef:
  +xs = sx_xs(x)
  M.PR{sx_s(sx_nth(xs, 1n)), u64_of(sx_nth(xs, 2n))}

def pr_one(isp: Bool, +x: Sx) -> List<&2, M.PartRef>:
  match isp:
    case False{}: []
    case True{}: [pr_of(x)]

def prs_of(xs: List<&2, Sx>) -> List<&2, M.PartRef>:
  match xs:
    case []: []
    case +x <> t: List.append(&2, M.PartRef, pr_one(head_is(x, "part"), x), prs_of(t))

def ad_of(+x: Sx) -> M.AsmDef:
  +xs = sx_xs(x)
  M.AD{sx_s(sx_nth(xs, 1n)), sx_show(ls(at("assembly") <> sx_drop(xs, 2n)))}

def ad_one(isa: Bool, +x: Sx) -> List<&2, M.AsmDef>:
  match isa:
    case False{}: []
    case True{}: [ad_of(x)]

def ads_of(xs: List<&2, Sx>) -> List<&2, M.AsmDef>:
  match xs:
    case []: []
    case +x <> t: List.append(&2, M.AsmDef, ad_one(head_is(x, "assembly"), x), ads_of(t))

def tg_of(+x: Sx) -> M.Tag:
  +xs = sx_xs(x)
  M.Tg{u64_of(sx_nth(xs, 1n)), sx_s(sx_nth(xs, 2n)), sx_s(sx_nth(xs, 3n))}

def tgs_of(xs: List<&2, Sx>) -> List<&2, M.Tag>:
  match xs:
    case []: []
    case +x <> t:
      +r = tgs_of(t)
      Bool.pick(List<&2, M.Tag>, head_is(x, "tag"), tg_of(x) <> r, r)

def part_of(+xs: List<&2, Sx>) -> M.Part:
  +ps = pms_of(xs)
  M.Pt{ps, nds_of(xs, nis_of(ps)), mts_of(xs), ths_of(xs), prs_of(xs), ads_of(xs), tgs_of(xs)}

def arg_at(xs: List<&2, String>, +i: Nat) -> String:
  match xs:
    case []: ""
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: arg_at(t, j)

def ps_xs(r: PS) -> List<&2, Sx>:
  PS{ok, xs} = r
  xs

def args_l(xs: List<String>) -> List<&2, String>:
  match xs:
    case []: []
    case x <> t: x <> args_l(t)
