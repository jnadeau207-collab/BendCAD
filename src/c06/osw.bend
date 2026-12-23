import Base
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c04/types.bend as Ty
import ../k1/sf.bend as KS
import ./prof.bend as F
import ./build.bend as BD
import ./revolve.bend as RV
import ./iv.bend as I
import ./psw.bend as PW

type Ch is Data:
  Ch{ a: V.Vec2, b: V.Vec2, cx: F64, cy: F64, r: F64, l0: F64, l1: F64 }

type Lo is Data:
  Lo{ vs: List<&2, Ty.Vertex>, es: List<&2, Ty.Edge>, fs: List<&2, BD.FS>, c0: List<&2, List<&2, BD.Use>>, c1: List<&2, List<&2, BD.Use>>, nv: Nat, ne: Nat }

def v2(+x: F64, +y: F64) -> V.Vec2:
  V.V2{x, y}

def back(+p: PW.RP) -> PW.RP:
  PW.RP{False{}, 0.0f64, 0.0f64, 0.0f64, True{}, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 1.0f64, F64.neg(PW.rp_n0y(p)), PW.rp_n0x(p)}

def pr0() -> PW.PR:
  PW.PR{0u64, [], 0.0f64, I.ipt(0.0f64), I.ipt(0.0f64)}

def path_go(ps: List<&2, PW.RP>) -> PW.PR:
  match ps:
    case []: PW.pr_bad(26u64)
    case +h <> +t: PW.pr_go(h <> t, back(h), pr0())

def end_go(p: PW.RP, +nx: F64, +ny: F64) -> PW.SN:
  PW.RP{turn, cx, cy, r, ccw, ax, ay, px, py, w, +bx, +by} = p
  PW.SN{False{}, bx, by, 0.0f64, nx, ny, 1.0f64, 0.0f64, 0.0f64, 1.0f64, bx, by}

def end_sn(+p: PW.RP) -> PW.SN:
  end_go(p, PW.rp_n1x(p), PW.rp_n1y(p))

def stations(+pr: PW.PR, +ps: List<&2, PW.RP>) -> List<&2, PW.SN>:
  List.append(&2, PW.SN, PW.pr_sns(pr), [end_sn(PW.last_rp(ps, PW.rp0()))])

def rad_at(+p: PW.RP, +u: F64) -> F64:
  F64.add(PW.rp_r(p), F64.mul(PW.tsg(PW.rp_ccw(p)), u))

def turn_go(p: PW.RP, +rr: F64, +an: F64, +l: F64) -> List<&2, Ch>:
  PW.RP{turn, +cx, +cy, +r, ccw, +ax, +ay, px, py, w, +bx, +by} = p
  +k = F64.div(rr, r)
  [Ch{v2(F64.add(cx, F64.mul(k, F64.sub(ax, cx))), F64.add(cy, F64.mul(k, F64.sub(ay, cy)))),
    v2(F64.add(cx, F64.mul(k, F64.sub(bx, cx))), F64.add(cy, F64.mul(k, F64.sub(by, cy)))), cx, cy, rr, l, F64.add(l, F64.mul(rr, an))}]

def turn_chs(+p: PW.RP, +u: F64, +l: F64) -> List<&2, Ch>:
  turn_go(p, rad_at(p, u), I.imid(PW.ang(p)), l)

def line_go(p: PW.RP, +nx: F64, +ny: F64, +l: F64, +e: F64) -> List<&2, Ch>:
  PW.RP{turn, cx, cy, r, ccw, +ax, +ay, px, py, w, +bx, +by} = p
  [Ch{v2(F64.add(ax, nx), F64.add(ay, ny)), v2(F64.add(bx, nx), F64.add(by, ny)), 0.0f64, 0.0f64, 0.0f64, l, e}]

def line_chs(+p: PW.RP, +u: F64, +l: F64) -> List<&2, Ch>:
  line_go(p, F64.mul(u, PW.rp_n0x(p)), F64.mul(u, PW.rp_n0y(p)), l, F64.add(l, PW.run_len(p)))

def rp_chs(tn: Bool, +p: PW.RP, +u: F64, +l: F64) -> List<&2, Ch>:
  match tn:
    case True{}: turn_chs(p, u, l)
    case False{}: line_chs(p, u, l)

def ch_end(cs: List<&2, Ch>, +l: F64) -> F64:
  match cs:
    case []: l
    case Ch{a, b, cx, cy, r, l0, +l1} <> t: ch_end(t, l1)

def chs_push(+cs: List<&2, Ch>, +acc: List<&2, Ch>) -> List<&2, Ch>:
  List.append(&2, Ch, acc, cs)

def chs_go(ps: List<&2, PW.RP>, +u: F64, +acc: List<&2, Ch>) -> List<&2, Ch>:
  match ps:
    case []: acc
    case +p <> t: chs_go(t, u, chs_push(rp_chs(PW.rp_turn(p), p, u, ch_end(acc, 0.0f64)), acc))

def rmin(ps: List<&2, PW.RP>, +u: F64, +m: F64) -> F64:
  match ps:
    case []: m
    case +p <> t: rmin(t, u, Bool.pick(F64, PW.rp_turn(p), F64.min(m, rad_at(p, u)), m))

def len2(+x: F64, +y: F64) -> F64:
  PW.hyp(x, y)

def clamp1(+t: F64) -> F64:
  F64.max(0.0f64, F64.min(1.0f64, t))

def pt_seg(+p: V.Vec2, +a: V.Vec2, +b: V.Vec2) -> F64:
  +ex = F64.sub(V.v2_x(b), V.v2_x(a))
  +ey = F64.sub(V.v2_y(b), V.v2_y(a))
  +wx = F64.sub(V.v2_x(p), V.v2_x(a))
  +wy = F64.sub(V.v2_y(p), V.v2_y(a))
  +t = clamp1(F64.div(F64.add(F64.mul(wx, ex), F64.mul(wy, ey)), F64.add(F64.mul(ex, ex), F64.mul(ey, ey))))
  len2(F64.sub(wx, F64.mul(t, ex)), F64.sub(wy, F64.mul(t, ey)))

def side(+a: V.Vec2, +b: V.Vec2, +p: V.Vec2) -> F64:
  F64.sub(F64.mul(F64.sub(V.v2_x(b), V.v2_x(a)), F64.sub(V.v2_y(p), V.v2_y(a))),
    F64.mul(F64.sub(V.v2_y(b), V.v2_y(a)), F64.sub(V.v2_x(p), V.v2_x(a))))

def straddle(+a: V.Vec2, +b: V.Vec2, +p: V.Vec2, +q: V.Vec2) -> Bool:
  F64.is_le(F64.mul(side(a, b, p), side(a, b, q)), 0.0f64)

def seg_gap(+a: V.Vec2, +b: V.Vec2, +p: V.Vec2, +q: V.Vec2) -> F64:
  Bool.pick(F64, Bool.and(straddle(a, b, p, q), straddle(p, q, a, b)), 0.0f64,
    F64.min(F64.min(pt_seg(a, p, q), pt_seg(b, p, q)), F64.min(pt_seg(p, a, b), pt_seg(q, a, b))))

def ch_len(c: Ch) -> F64:
  Ch{a, b, cx, cy, r, l0, l1} = c
  F64.sub(l1, l0)

def mid2(+a: V.Vec2, +b: V.Vec2) -> V.Vec2:
  v2(F64.mul(0.5f64, F64.add(V.v2_x(a), V.v2_x(b))), F64.mul(0.5f64, F64.add(V.v2_y(a), V.v2_y(b))))

def ch_sag(c: Ch) -> F64:
  Ch{+a, +b, +cx, +cy, +r, l0, l1} = c
  +m = mid2(a, b)
  Bool.pick(F64, F64.is_eq(r, 0.0f64), 0.0f64, F64.sub(r, len2(F64.sub(V.v2_x(m), cx), F64.sub(V.v2_y(m), cy))))

def out_to(+m: V.Vec2, +cx: F64, +cy: F64, +r: F64) -> V.Vec2:
  +dx = F64.sub(V.v2_x(m), cx)
  +dy = F64.sub(V.v2_y(m), cy)
  +k = F64.div(r, len2(dx, dy))
  v2(F64.add(cx, F64.mul(k, dx)), F64.add(cy, F64.mul(k, dy)))

def ch_mid(+m: V.Vec2, +cx: F64, +cy: F64, +r: F64) -> V.Vec2:
  Bool.pick(V.Vec2, F64.is_eq(r, 0.0f64), m, out_to(m, cx, cy, r))

def ch_half(c: Ch, +lo: Bool) -> Ch:
  Ch{+a, +b, +cx, +cy, +r, +l0, +l1} = c
  +m = ch_mid(mid2(a, b), cx, cy, r)
  +l = F64.mul(0.5f64, F64.add(l0, l1))
  Bool.pick(Ch, lo, Ch{a, m, cx, cy, r, l0, l}, Ch{m, b, cx, cy, r, l, l1})

def apart_go(x: Ch, y: Ch, +w: F64) -> Bool:
  Ch{+a, +b, cx, cy, r, l0, l1} = x
  Ch{+p, +q, dx, dy, s, m0, m1} = y
  F64.is_lt(w, seg_gap(a, b, p, q))

def apart(+x: Ch, +y: Ch, +w: F64) -> Bool:
  apart_go(x, y, F64.add(F64.mul(w, 1.000001f64), F64.add(ch_sag(x), ch_sag(y))))

def far(x: Ch, y: Ch, +near: F64, +tot: F64) -> Bool:
  Ch{a, b, cx, cy, r, +l0, +l1} = x
  Ch{p, q, dx, dy, s, +m0, +m1} = y
  Bool.and(F64.is_le(near, F64.sub(m1, l0)), Bool.or(F64.is_eq(tot, 0.0f64), F64.is_le(near, F64.sub(tot, F64.sub(m0, l1)))))

def cut_side(+lx: F64, +ly: F64, +h: F64) -> U64:
  Bool.pick(U64, F64.is_le(F64.max(lx, ly), h), 2u64, Bool.pick(U64, F64.is_le(ly, lx), 3u64, 4u64))

def gap_kind(+x: Ch, +y: Ch, +near: F64, +tot: F64, +w: F64) -> U64:
  Bool.pick(U64, Bool.or(Bool.not(far(x, y, near, tot)), apart(x, y, w)), 1u64, cut_side(ch_len(x), ch_len(y), F64.mul(near, 0.00390625f64)))

def gap_ok(fuel: Nat, mode: U64, +x: Ch, +y: Ch, +near: F64, +tot: F64, +w: F64) -> Bool:
  match fuel:
    case 0n: False{}
    case 1n+(+f):
      match mode:
        case 0u64: gap_ok(f, gap_kind(x, y, near, tot, w), x, y, near, tot, w)
        case 1u64: True{}
        case 2u64: False{}
        case 3u64: Bool.and(gap_ok(f, 0u64, ch_half(x, True{}), y, near, tot, w), gap_ok(f, 0u64, ch_half(x, False{}), y, near, tot, w))
        case _: Bool.and(gap_ok(f, 0u64, x, ch_half(y, True{}), near, tot, w), gap_ok(f, 0u64, x, ch_half(y, False{}), near, tot, w))

def one_free(ys: List<&2, Ch>, ok: Bool, +x: Ch, +near: F64, +tot: F64, +w: F64) -> Bool:
  match ys:
    case []: ok
    case +y <> t:
      match ok:
        case False{}: False{}
        case True{}: one_free(t, gap_ok(120n, 0u64, x, y, near, tot, w), x, near, tot, w)

def all_free(cs: List<&2, Ch>, ok: Bool, +near: F64, +tot: F64, +w: F64) -> Bool:
  match cs:
    case []: ok
    case +c <> +t:
      match ok:
        case False{}: False{}
        case True{}: all_free(t, one_free(t, True{}, c, near, tot, w), near, tot, w)

def free_go(+cs: List<&2, Ch>, +closed: Bool, +r: F64, +w: F64) -> Bool:
  all_free(cs, True{}, F64.mul(3.141592f64, r), Bool.pick(F64, closed, ch_end(cs, 0.0f64), 0.0f64), w)

def is_free(+ps: List<&2, PW.RP>, +closed: Bool, +lo: F64, +hi: F64) -> Bool:
  +u = F64.mul(0.5f64, F64.add(lo, hi))
  free_go(chs_go(ps, u, []), closed, rmin(ps, u, 1.0e300f64), F64.sub(hi, lo))

def moved(+e: Nat, +cut: Nat, +n: Nat, +off: Nat) -> Nat:
  Nat.add(off, Bool.pick(Nat, Nat.is_lt(e, cut), e, Nat.sub(e, n)))

def us_moved(us: List<&2, BD.Use>, +cut: Nat, +n: Nat, +off: Nat) -> List<&2, BD.Use>:
  match us:
    case []: []
    case BD.Us{+e, fwd, ta, tb} <> t: BD.Us{moved(e, cut, n, off), fwd, ta, tb} <> us_moved(t, cut, n, off)

def lps_moved(ls: List<&2, List<&2, BD.Use>>, +cut: Nat, +n: Nat, +off: Nat) -> List<&2, List<&2, BD.Use>>:
  match ls:
    case []: []
    case l <> t: us_moved(l, cut, n, off) <> lps_moved(t, cut, n, off)

def fs_moved(fs: List<&2, BD.FS>, +cut: Nat, +n: Nat, +off: Nat, +j: Nat) -> List<&2, BD.FS>:
  match fs:
    case []: []
    case BD.FS{sh, g, same, lps, BD.Fn{nd, i, k, a, b}} <> t:
      BD.FS{sh, g, same, lps_moved(lps, cut, n, off), BD.Fn{nd, i, k, a, j}} <> fs_moved(t, cut, n, off, j)

def cap_g(+s: PW.SN) -> G.GVal:
  G.GV_pl{G.Pl{V.Pt{PW.sn_ax(s), PW.sn_ay(s), 0.0f64}, V.Dr{F64.mul(PW.sn_sg(s), PW.sn_nx(s)), F64.mul(PW.sn_sg(s), PW.sn_ny(s)), 0.0f64}, V.Dr{0.0f64, 0.0f64, 1.0f64}}}

def cap_us(as: List<&2, V.Point>, bs: List<&2, V.Point>, +e: Nat, +fwd: Bool, +g: G.GVal) -> List<&2, BD.Use>:
  match as bs:
    case +a <> at +b <> bt: PW.us(e, fwd, True{}, g, a, b) <> cap_us(at, bt, Nat.add(e, 1n), fwd, g)
    case _ _: []

def row0(rs: List<&2, List<&2, V.Point>>) -> List<&2, V.Point>:
  match rs:
    case []: []
    case r <> t: r

def row_end(rs: List<&2, List<&2, V.Point>>, +d: List<&2, V.Point>) -> List<&2, V.Point>:
  match rs:
    case []: d
    case r <> t: row_end(t, r)

def tail_rw(rs: List<&2, List<&2, V.Point>>) -> List<&2, List<&2, V.Point>>:
  match rs:
    case []: []
    case r <> t: t

def last_sn(ss: List<&2, PW.SN>, +d: PW.SN) -> PW.SN:
  match ss:
    case []: d
    case s <> t: last_sn(t, s)

def first_sn(ss: List<&2, PW.SN>, +d: PW.SN) -> PW.SN:
  match ss:
    case []: d
    case s <> t: s

def sn0() -> PW.SN:
  PW.sn_of(PW.rp0())

def lo_c0(+r: List<&2, V.Point>, +e: Nat, +g: G.GVal) -> List<&2, BD.Use>:
  cap_us(r, PW.rot_pt(r), e, True{}, g)

def lo_c1(+r: List<&2, V.Point>, +e: Nat, +g: G.GVal) -> List<&2, BD.Use>:
  List.reverse(&2, BD.Use, cap_us(r, PW.rot_pt(r), e, False{}, g))

def lo_faces(+ss: List<&2, PW.SN>, +rs: List<&2, List<&2, V.Point>>, +ps: List<&2, PW.PP>, +n: Nat, +m: Nat, +ne: Nat, +j: Nat, +nd: U64) -> List<&2, BD.FS>:
  +k = Nat.add(m, 1n)
  fs_moved(PW.f_all(ss, rs, tail_rw(rs), ps, 0n, n, n, True{}, k, nd), Nat.mul(k, n), n, ne, j)

def lo_edges(+ss: List<&2, PW.SN>, +rs: List<&2, List<&2, V.Point>>, +ps: List<&2, PW.PP>, +vs: List<&2, V.Vec2>, +n: Nat, +m: Nat, +nv: Nat) -> List<&2, Ty.Edge>:
  List.append(&2, Ty.Edge, PW.a_all(ss, rs, tail_rw(rs), vs, nv, n, Nat.add(nv, Nat.mul(Nat.add(m, 1n), n))), PW.p_all(ss, ps, nv, n, True{}))

def lo_one(+ss: List<&2, PW.SN>, +rs: List<&2, List<&2, V.Point>>, +ps: List<&2, PW.PP>, +vs: List<&2, V.Vec2>, +m: Nat, +nv: Nat, +ne: Nat, +j: Nat, +nd: U64) -> Lo:
  +n = List.length(&2, V.Vec2, vs)
  +mn = Nat.mul(m, n)
  Lo{PW.vxs(rs), lo_edges(ss, rs, ps, vs, n, m, nv), lo_faces(ss, rs, ps, n, m, ne, j, nd),
    [lo_c0(row0(rs), Nat.add(ne, mn), cap_g(first_sn(ss, sn0())))], [lo_c1(row_end(rs, []), Nat.add(ne, Nat.add(mn, mn)), cap_g(last_sn(ss, sn0())))],
    Nat.add(mn, n), Nat.add(Nat.add(mn, mn), n)}

def lo_cat(a: Lo, b: Lo) -> Lo:
  Lo{va, ea, fa, c0, c1, +na, +ma} = a
  Lo{vb, eb, fb, d0, d1, nb, mb} = b
  Lo{List.append(&2, Ty.Vertex, va, vb), List.append(&2, Ty.Edge, ea, eb), List.append(&2, BD.FS, fa, fb),
    List.append(&2, List<&2, BD.Use>, c0, d0), List.append(&2, List<&2, BD.Use>, c1, d1), Nat.add(na, nb), Nat.add(ma, mb)}

def lo_join(a: Lo, b: Lo) -> Lo:
  Lo{va, ea, fa, c0, c1, na, ma} = a
  Lo{vb, eb, fb, d0, d1, +nb, +mb} = b
  Lo{List.append(&2, Ty.Vertex, va, vb), List.append(&2, Ty.Edge, ea, eb), List.append(&2, BD.FS, fa, fb), [], [], nb, mb}

def lo_add(+a: Lo, +ss: List<&2, PW.SN>, +ps: List<&2, PW.PP>, +m: Nat, +j: Nat, +nd: U64) -> Lo:
  Lo{va, ea, fa, c0, c1, +nv, +ne} = a
  lo_cat(a, lo_one(ss, PW.rows(ss, PW.starts(ps)), ps, PW.starts(ps), m, nv, ne, j, nd))

type Lj is Data:
  Lj{ l: F.Lp, j: Nat }

def lo_all(ls: List<&2, Lj>, +a: Lo, +ss: List<&2, PW.SN>, +m: Nat, +nd: U64) -> Lo:
  match ls:
    case []: a
    case Lj{l, +j} <> t: lo_all(t, lo_add(a, ss, PW.pps_of(RV.lp_sgs(l)), m, j, nd), ss, m, nd)

def fs_sol(fs: List<&2, BD.FS>, +g: Nat) -> List<&2, BD.FS>:
  match fs:
    case []: []
    case BD.FS{sh, gv, same, lps, BD.Fn{nd, k, role, a, j}} <> t: BD.FS{g, gv, same, lps, BD.Fn{nd, g, role, a, j}} <> fs_sol(t, g)

def capped(l: Lo, +ss: List<&2, PW.SN>, +g: Nat, +nd: U64) -> Lo:
  Lo{vs, es, fs, c0, c1, nv, ne} = l
  Lo{vs, es, fs_sol(List.append(&2, BD.FS, fs,
    [BD.FS{0n, cap_g(first_sn(ss, sn0())), True{}, c0, BD.Fn{nd, 0n, 1u64, 0n, 0n}},
      BD.FS{0n, cap_g(last_sn(ss, sn0())), False{}, c1, BD.Fn{nd, 0n, 0u64, 0n, 0n}}]), g), [], [], nv, ne}

def lo_n(l: Lo) -> Lo:
  Lo{vs, es, fs, c0, c1, nv, ne} = l
  Lo{[], [], [], [], [], nv, ne}

def solids(gs: List<&2, List<&2, Lj>>, +a: Lo, +ss: List<&2, PW.SN>, +m: Nat, +g: Nat, +nd: U64) -> Lo:
  match gs:
    case []: a
    case ls <> t: solids(t, lo_join(a, capped(lo_all(ls, lo_n(a), ss, m, nd), ss, g, nd)), ss, m, Nat.add(g, 1n), nd)

def fin_ok(ok: Bool, +vs: List<&2, Ty.Vertex>, +es: List<&2, Ty.Edge>, +fs: List<&2, BD.FS>) -> RV.RR:
  match ok:
    case True{}: RV.RR{0u64, 0n, RV.sec_bt(vs, es, fs)}
    case False{}: RV.sec_bad(25u64)

def fin(l: Lo) -> RV.RR:
  Lo{vs, es, +fs, c0, c1, nv, ne} = l
  fin_ok(PW.fs_ok(fs), vs, es, fs)

def lo_sweep(+gs: List<&2, List<&2, Lj>>, +ss: List<&2, PW.SN>, +nd: U64) -> Lo:
  solids(gs, Lo{[], [], [], [], [], 0n, 0n}, ss, Nat.sub(List.length(&2, PW.SN, ss), 1n), 0n, nd)

def numbered(ls: List<&2, F.Lp>, +j: Nat) -> List<&2, Lj>:
  match ls:
    case []: []
    case l <> t: Lj{l, j} <> numbered(t, Nat.add(j, 1n))

def build(+ss: List<&2, PW.SN>, +ls: List<&2, F.Lp>, +nd: U64) -> RV.RR:
  fin(lo_sweep([numbered(ls, 0n)], ss, nd))

def outer_pps(ls: List<&2, F.Lp>) -> List<&2, PW.PP>:
  match ls:
    case []: []
    case l <> t: PW.pps_of(RV.lp_sgs(l))

def gate(+code: U64, +clear: Bool, +free: Bool) -> U64:
  Bool.pick(U64, U64.is_eq(code, 0u64), Bool.pick(U64, clear, Bool.pick(U64, free, 0u64, 32u64), 25u64), code)

def go(code: U64, +ss: List<&2, PW.SN>, +ls: List<&2, F.Lp>, +nd: U64) -> RV.RR:
  match code:
    case 0u64: build(ss, ls, nd)
    case +c: RV.sec_bad(c)

def sweep_at(+ps: List<&2, PW.RP>, +pr: PW.PR, +ls: List<&2, F.Lp>, +lo: F64, +hi: F64, +nd: U64) -> RV.RR:
  go(gate(PW.pr_code(pr), PW.clear_ok(PW.pr_sns(pr), lo, hi), is_free(ps, False{}, lo, hi)), stations(pr, ps), ls, nd)

def sweep(+sgs: List<&2, F.Sg>, +ls: List<&2, F.Lp>, +nd: U64) -> RV.RR:
  sweep_at(PW.rps_of(sgs), path_go(PW.rps_of(sgs)), ls, PW.umin(outer_pps(ls), 1.0e300f64), PW.umax(outer_pps(ls), F64.neg(1.0e300f64)), nd)

def on_axis(+p: V.Point) -> Bool:
  Bool.and(F64.is_eq(V.pt_x(p), 0.0f64), F64.is_eq(V.pt_y(p), 0.0f64))

type Ax is Data:
  Ax{ z: F64, i: Nat }

type Wv is Data:
  Wv{ ids: List<&2, Nat>, seen: List<&2, Ax>, vs: List<&2, Ty.Vertex>, n: Nat }

def or_nat(a: Maybe<&2, Nat>, b: Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match a:
    case Some{i}: Some{i}
    case None{}: b

def ax_find(xs: List<&2, Ax>, +z: F64) -> Maybe<&2, Nat>:
  match xs:
    case []: None{}
    case Ax{+y, +i} <> t: or_nat(Bool.pick(Maybe<&2, Nat>, F64.is_eq(y, z), Some{i}, None{}), ax_find(t, z))

def wv_new(w: Wv, +v: Ty.Vertex, +seen: List<&2, Ax>) -> Wv:
  Wv{ids, s0, vs, +n} = w
  Wv{n <> ids, seen, v <> vs, Nat.add(n, 1n)}

def wv_old(w: Wv, +i: Nat) -> Wv:
  Wv{ids, seen, vs, n} = w
  Wv{i <> ids, seen, vs, n}

def wv_axis(w: Wv, +v: Ty.Vertex, +z: F64) -> Wv:
  Wv{ids, seen, vs, +n} = w
  wv_new(Wv{ids, [], vs, n}, v, Ax{z, n} <> seen)

def wv_ax(m: Maybe<&2, Nat>, +w: Wv, +v: Ty.Vertex, +z: F64) -> Wv:
  match m:
    case Some{+i}: wv_old(w, i)
    case None{}: wv_axis(w, v, z)

def wv_seen(w: Wv) -> List<&2, Ax>:
  Wv{ids, seen, vs, n} = w
  seen

def wv_at(ax: Bool, +w: Wv, +v: Ty.Vertex, +p: V.Point) -> Wv:
  match ax:
    case True{}: wv_ax(ax_find(wv_seen(w), V.pt_z(p)), w, v, V.pt_z(p))
    case False{}: wv_new(w, v, wv_seen(w))

def wv_go(vs: List<&2, Ty.Vertex>, +w: Wv) -> Wv:
  match vs:
    case []: w
    case Ty.Vx{g, +p} <> t: wv_go(t, wv_at(on_axis(p), w, Ty.Vx{g, p}, p))

type Pr is Data:
  Pr{ a: Nat, b: Nat, e: Nat }

type We is Data:
  We{ ids: List<&2, Maybe<&2, Nat>>, seen: List<&2, Pr>, es: List<&2, Ty.Edge>, n: Nat }

def pr_find(xs: List<&2, Pr>, +a: Nat, +b: Nat) -> Maybe<&2, Nat>:
  match xs:
    case []: None{}
    case Pr{+c, +d, +e} <> t: or_nat(Bool.pick(Maybe<&2, Nat>, Bool.and(Nat.is_eq(a, c), Nat.is_eq(b, d)), Some{e}, None{}), pr_find(t, a, b))

def we_new(w: We, +k: Ty.EdgeKind, +a: Nat, +b: Nat, +ax: Bool) -> We:
  We{ids, +seen, es, +n} = w
  We{Some{n} <> ids, Bool.pick(List<&2, Pr>, ax, Pr{a, b, n} <> seen, seen), Ty.Ed{0u64, BD.hv(a), BD.hv(b), k} <> es, Nat.add(n, 1n)}

def we_dup(m: Maybe<&2, Nat>, +w: We, +k: Ty.EdgeKind, +a: Nat, +b: Nat, +ax: Bool) -> We:
  match m:
    case None{}: we_new(w, k, a, b, ax)
    case Some{+e}:
      We{ids, seen, es, n} = w
      We{Some{e} <> ids, seen, es, n}

def we_seen(w: We) -> List<&2, Pr>:
  We{ids, seen, es, n} = w
  seen

def we_at(same: Bool, +w: We, +k: Ty.EdgeKind, +a: Nat, +b: Nat, +ax: Bool) -> We:
  match same:
    case False{}: we_dup(pr_find(we_seen(w), a, b), w, k, a, b, ax)
    case True{}:
      We{ids, seen, es, n} = w
      We{None{} <> ids, seen, es, n}

def nat_at(xs: List<&2, Nat>, +i: Nat) -> Nat:
  match xs:
    case []: 0n
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: nat_at(t, j)

def is_ax(xs: List<&2, Ax>, +i: Nat) -> Bool:
  match xs:
    case []: False{}
    case Ax{z, j} <> t: Bool.or(Nat.is_eq(i, j), is_ax(t, i))

def we_ed(e: Ty.Edge, +w: We, +vm: List<&2, Nat>, +axs: List<&2, Ax>) -> We:
  Ty.Ed{g, Ty.HV{+i, gi}, Ty.HV{+j, gj}, +k} = e
  +a = nat_at(vm, i)
  +b = nat_at(vm, j)
  we_at(Nat.is_eq(a, b), w, k, a, b, Bool.and(is_ax(axs, a), is_ax(axs, b)))

def we_go(es: List<&2, Ty.Edge>, +w: We, +vm: List<&2, Nat>, +axs: List<&2, Ax>) -> We:
  match es:
    case []: w
    case +e <> t: we_go(t, we_ed(e, w, vm, axs), vm, axs)

def ed_at(xs: List<&2, Maybe<&2, Nat>>, +i: Nat) -> Maybe<&2, Nat>:
  match xs:
    case []: None{}
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: ed_at(t, j)

def us_put(m: Maybe<&2, Nat>, +fwd: Bool, +ta: V.Vec2, +tb: V.Vec2, +rest: List<&2, BD.Use>) -> List<&2, BD.Use>:
  match m:
    case None{}: rest
    case Some{+e}: BD.Us{e, fwd, ta, tb} <> rest

def us_weld(us: List<&2, BD.Use>, +em: List<&2, Maybe<&2, Nat>>) -> List<&2, BD.Use>:
  match us:
    case []: []
    case BD.Us{+e, +fwd, +ta, +tb} <> t: us_put(ed_at(em, e), fwd, ta, tb, us_weld(t, em))

def lps_weld(ls: List<&2, List<&2, BD.Use>>, +em: List<&2, Maybe<&2, Nat>>) -> List<&2, List<&2, BD.Use>>:
  match ls:
    case []: []
    case l <> t: us_weld(l, em) <> lps_weld(t, em)

def real_face(ls: List<&2, List<&2, BD.Use>>) -> Bool:
  match ls:
    case []: False{}
    case l <> t: Nat.is_lt(2n, List.length(&2, BD.Use, l))

def fs_weld(fs: List<&2, BD.FS>, +em: List<&2, Maybe<&2, Nat>>) -> List<&2, BD.FS>:
  match fs:
    case []: []
    case BD.FS{+sh, +g, +same, lps, +fn} <> t:
      +ls = lps_weld(lps, em)
      +rest = fs_weld(t, em)
      Bool.pick(List<&2, BD.FS>, real_face(ls), BD.FS{sh, g, same, ls, fn} <> rest, rest)

def weld_es(w: We, +vs: List<&2, Ty.Vertex>, +fs: List<&2, BD.FS>) -> Lo:
  We{ids, seen, es, n} = w
  Lo{vs, List.reverse(&2, Ty.Edge, es), fs_weld(fs, List.reverse(&2, Maybe<&2, Nat>, ids)), [], [], 0n, 0n}

def weld_vs(w: Wv, +es: List<&2, Ty.Edge>, +fs: List<&2, BD.FS>) -> Lo:
  Wv{ids, seen, vs, n} = w
  weld_es(we_go(es, We{[], [], [], 0n}, List.reverse(&2, Nat, ids), seen), List.reverse(&2, Ty.Vertex, vs), fs)

def weld(l: Lo) -> Lo:
  Lo{vs, es, fs, c0, c1, nv, ne} = l
  weld_vs(wv_go(vs, Wv{[], [], [], 0n}), es, fs)

def arc_sn(+a: V.Vec2, +b: V.Vec2) -> PW.SN:
  +d = F64.add(F64.mul(V.v2_x(a), V.v2_x(b)), F64.mul(V.v2_y(a), V.v2_y(b)))
  +k = F64.add(1.0f64, d)
  PW.SN{True{}, 0.0f64, 0.0f64, 0.0f64, V.v2_x(a), V.v2_y(a), 1.0f64, F64.div(F64.add(V.v2_x(a), V.v2_x(b)), k), F64.div(F64.add(V.v2_y(a), V.v2_y(b)), k),
    F64.sqrt(F64.mul(0.5f64, k)), 0.0f64, 0.0f64}

def quad_at(+m: Nat) -> V.Vec2:
  v2(RV.sec_cos(m), RV.sec_sin(m))

def turn_at(+deg: F64) -> V.Vec2:
  +t = F64.mul(deg, 0.017453292519943295f64)
  v2(KS.fcos(t), KS.fsin(t))

def quad_no(+deg: F64) -> Nat:
  Bool.pick(Nat, F64.is_eq(deg, 0.0f64), 0n, Bool.pick(Nat, F64.is_eq(deg, 90.0f64), 1n, Bool.pick(Nat, F64.is_eq(deg, 180.0f64), 2n,
    Bool.pick(Nat, F64.is_eq(deg, 270.0f64), 3n, Bool.pick(Nat, F64.is_eq(deg, 360.0f64), 0n, 5n)))))

def dir_at(+deg: F64) -> V.Vec2:
  +q = quad_no(deg)
  Bool.pick(V.Vec2, Nat.is_lt(q, 5n), quad_at(q), turn_at(deg))

def turn_steps(left: Nat, +a: F64, +step: F64, +deg: F64) -> List<&2, PW.SN>:
  match left:
    case 0n: [arc_sn(dir_at(deg), dir_at(deg))]
    case 1n+k:
      +b = Bool.pick(F64, F64.is_lt(F64.add(a, F64.mul(1.5f64, step)), deg), F64.add(a, step), deg)
      arc_sn(dir_at(a), dir_at(b)) <> turn_steps(k, b, step, deg)

def turn_sns(+deg: F64) -> List<&2, PW.SN>:
  +n = Bool.pick(Nat, F64.is_le(deg, 120.0f64), 1n, Bool.pick(Nat, F64.is_le(deg, 240.0f64), 2n, Bool.pick(Nat, F64.is_lt(deg, 360.0f64), 3n, 4n)))
  turn_steps(n, 0.0f64, F64.div(deg, U64.to_f64(U64.from_nat(n))), deg)

def within(ls: List<&2, F.Lp>, ps: List<&2, Nat>, hs: List<&2, Bool>, +o: Nat, +i: Nat) -> List<&2, Lj>:
  match ls ps hs:
    case l <> lt p <> pt h <> ht:
      +rest = within(lt, pt, ht, o, Nat.add(i, 1n))
      Bool.pick(List<&2, Lj>, Bool.and(h, Nat.is_eq(p, Nat.add(o, 1n))), Lj{l, i} <> rest, rest)
    case _ _ _: []

def outlines(ls: List<&2, F.Lp>, hs: List<&2, Bool>, +all: List<&2, F.Lp>, +ps: List<&2, Nat>, +as: List<&2, Bool>, +i: Nat) -> List<&2, List<&2, Lj>>:
  match ls hs:
    case l <> lt h <> ht:
      +rest = outlines(lt, ht, all, ps, as, Nat.add(i, 1n))
      Bool.pick(List<&2, List<&2, Lj>>, h, rest, (Lj{l, i} <> within(all, ps, as, i, 0n)) <> rest)
    case _ _: []

def turn(+ls: List<&2, F.Lp>, +ps: List<&2, Nat>, +hs: List<&2, Bool>, +deg: F64, +nd: U64) -> RV.RR:
  fin(weld(lo_sweep(outlines(ls, hs, ls, ps, hs, 0n), turn_sns(deg), nd)))
