import Base
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c04/types.bend as Ty
import ./sf.bend as S
import ./ef.bend as EF
import ./fb.bend as FB
import ./px.bend as PX
import ./ls.bend as L
import ../base/par.bend as B

type ER is Data:
  ER{ key: Nat, va: Nat, vb: Nat, k: Ty.EdgeKind, fwd: Bool }

type PC is Data:
  PC{ va: Nat, vb: Nat, poly: List<&2, V.Vec2>, bnd: Bool, ers: List<&2, ER>, dv: F64 }

type HE is Data:
  HE{ i: Nat, fw: Bool }

type NX is Data:
  NX{ h: HE, w: F64, found: Bool }

type WK is Data:
  WK{ cyc: List<&2, HE>, us: B.Tb<&2, Bool>, ok: Bool }

type PT is Data:
  PT{ t: B.Tb<&2, PC>, n: Nat, out: B.Tb<&2, List<&2, HE>>, nv: Nat, box: List<&2, PT> }

type VH is Data:
  VH{ v: Nat, k: Nat, h: HE }

type VG is Data:
  VG{ v: Nat, hs: List<&2, HE> }

type CY is Data:
  CY{ hes: List<&2, HE>, poly: List<&2, V.Vec2>, wind: F64, area: F64 }

type CS is Data:
  CS{ cys: List<&2, CY>, ok: Bool }

type RG is Data:
  RG{ cys: List<&2, CY>, band: Bool }

type NB is Data:
  NB{ c: CY, d: F64, found: Bool }

type BI is Data:
  BI{ i: Nat, sz: F64, found: Bool }

type RS is Data:
  RS{ rgs: List<&2, RG>, ok: Bool }

type SP is Data:
  SP{ q: V.Vec2, ok: Bool }

def er_key(+e: ER) -> Nat:
  ER{key, va, vb, k, fwd} = e
  key

def er_va(+e: ER) -> Nat:
  ER{key, va, vb, k, fwd} = e
  va

def er_vb(+e: ER) -> Nat:
  ER{key, va, vb, k, fwd} = e
  vb

def er_k(+e: ER) -> Ty.EdgeKind:
  ER{key, va, vb, k, fwd} = e
  k

def er_fwd(+e: ER) -> Bool:
  ER{key, va, vb, k, fwd} = e
  fwd

def pc_va(+p: PC) -> Nat:
  PC{va, vb, poly, bnd, ers, dv} = p
  va

def pc_vb(+p: PC) -> Nat:
  PC{va, vb, poly, bnd, ers, dv} = p
  vb

def pc_poly(+p: PC) -> List<&2, V.Vec2>:
  PC{va, vb, poly, bnd, ers, dv} = p
  poly

def pc_bnd(+p: PC) -> Bool:
  PC{va, vb, poly, bnd, ers, dv} = p
  bnd

def pc_ers(+p: PC) -> List<&2, ER>:
  PC{va, vb, poly, bnd, ers, dv} = p
  ers

def nth_pc(xs: List<&2, PC>, +i: Nat) -> PC:
  match xs:
    case []: PC{0n, 0n, [], False{}, [], 0.0f64}
    case +h <> +t:
      match i:
        case 0n: h
        case 1n+j: nth_pc(t, j)

def pc0() -> PC:
  PC{0n, 0n, [], False{}, [], 0.0f64}

def pt_pc(+p: PT, +i: Nat) -> PC:
  PT{+t, +n, out, nv, box} = p
  Bool.pick(PC, Nat.is_lt(i, n), B.tb_get(PC, t, U32.from_nat(i)), pc0())

def pt_out(+p: PT, +v: Nat) -> List<&2, HE>:
  PT{t, n, +out, +nv, box} = p
  Bool.pick(List<&2, HE>, Nat.is_lt(v, nv), B.tb_get(List<&2, HE>, out, U32.from_nat(v)), [])

def vhs_go(pcs: List<&2, PC>, +i: Nat) -> List<&2, VH>:
  match pcs:
    case []: []
    case +p <> +t:
      +k = Nat.mul(2n, i)
      VH{pc_va(p), k, HE{i, True{}}} <> (VH{pc_vb(p), Nat.add(k, 1n), HE{i, False{}}} <> vhs_go(t, Nat.add(i, 1n)))

def vh_cmp2(+x: VH, +y: VH) -> B.Sgn:
  VH{+a, +i, g} = x
  VH{+b, +j, h} = y
  B.sgn_pick(Bool.or(Nat.is_lt(a, b), Bool.and(Nat.is_eq(a, b), Nat.is_lt(i, j))),
    Bool.or(Nat.is_lt(b, a), Bool.and(Nat.is_eq(a, b), Nat.is_lt(j, i))))

def vh_cmp(x: VH, y: VH) -> B.Sgn:
  vh_cmp2(x, y)

def so_vh(s: B.So<&2, VH>) -> List<&2, VH>:
  B.So{ok, +xs} = s
  xs

def vg_v(+g: VG) -> Nat:
  VG{+v, hs} = g
  v

def vg_hs(+g: VG) -> List<&2, HE>:
  VG{v, +hs} = g
  hs

def grp(xs: List<&2, VH>, +gv: Nat, +cur: List<&2, HE>, +acc: List<&2, VG>) -> List<&2, VG>:
  match xs:
    case []: List.reverse(&2, VG, VG{gv, List.reverse(&2, HE, cur)} <> acc)
    case +x <> +t:
      VH{+w, k, +h} = x
      +same = Nat.is_eq(w, gv)
      grp(t, w, h <> Bool.pick(List<&2, HE>, same, cur, []), Bool.pick(List<&2, VG>, same, acc, VG{gv, List.reverse(&2, HE, cur)} <> acc))

def fill(n: Nat, gs: List<&2, VG>, +v: Nat) -> List<&2, List<&2, HE>>:
  match n:
    case 0n: []
    case 1n+m:
      match gs:
        case []: [] <> fill(m, [], Nat.add(v, 1n))
        case +g <> +t:
          +hit = Nat.is_eq(vg_v(g), v)
          Bool.pick(List<&2, HE>, hit, vg_hs(g), []) <> fill(m, Bool.pick(List<&2, VG>, hit, t, g <> t), Nat.add(v, 1n))

def vh_max(xs: List<&2, VH>, +acc: Nat) -> Nat:
  match xs:
    case []: acc
    case +x <> +t:
      VH{+w, k, h} = x
      vh_max(t, Nat.max(acc, Nat.add(w, 1n)))

def pt_of(+pcs: List<&2, PC>) -> PT:
  +vs = so_vh(B.msort(~VH, ~vh_cmp, vhs_go(pcs, 0n)))
  +nv = vh_max(vs, 0n)
  PT{B.tb_of(PC, pcs, pc0()), List.length(&2, PC, pcs), B.tb_of(List<&2, HE>, fill(nv, grp(vs, 0n, [], []), 0n), []), nv, []}

def he_i(+h: HE) -> Nat:
  HE{i, fw} = h
  i

def he_fw(+h: HE) -> Bool:
  HE{i, fw} = h
  fw

def he_eq(+a: HE, +b: HE) -> Bool:
  Bool.and(Nat.is_eq(he_i(a), he_i(b)), Bool.not(Bool.xor(he_fw(a), he_fw(b))))

def he_from(+pt: PT, +h: HE) -> Nat:
  +p = pt_pc(pt, he_i(h))
  Bool.pick(Nat, he_fw(h), pc_va(p), pc_vb(p))

def he_to(+pt: PT, +h: HE) -> Nat:
  +p = pt_pc(pt, he_i(h))
  Bool.pick(Nat, he_fw(h), pc_vb(p), pc_va(p))

def he_ok(+pt: PT, +h: HE) -> Bool:
  Bool.or(he_fw(h), Bool.not(pc_bnd(pt_pc(pt, he_i(h)))))

def v2sub(+s: S.SF, +a: V.Vec2, +b: V.Vec2) -> V.Vec2:
  +dx = Bool.pick(F64, S.sf_periodic(s), S.ang_diff(V.v2_x(b), V.v2_x(a)), F64.sub(V.v2_x(a), V.v2_x(b)))
  V.V2{dx, F64.sub(V.v2_y(a), V.v2_y(b))}

def rev_v2(xs: List<&2, V.Vec2>) -> List<&2, V.Vec2>:
  List.reverse(&2, V.Vec2, xs)

def he_poly(+pt: PT, +h: HE) -> List<&2, V.Vec2>:
  +ps = pc_poly(pt_pc(pt, he_i(h)))
  Bool.pick(List<&2, V.Vec2>, he_fw(h), ps, rev_v2(ps))

def dir_out(+s: S.SF, +pt: PT, +h: HE) -> V.Vec2:
  +ps = he_poly(pt, h)
  v2sub(s, L.nth_v2(ps, 1n), L.nth_v2(ps, 0n))

def ang(+v: V.Vec2) -> F64:
  S.fatan2(V.v2_y(v), V.v2_x(v))

def cw_from(+t: F64, +a: F64) -> F64:
  +d = F64.sub(t, a)
  +w = F64.sub(d, F64.mul(S.two_pi(), S.f_round(F64.div(F64.sub(d, S.pi()), S.two_pi()))))
  Bool.pick(F64, F64.is_le(w, 0.0f64), F64.add(w, S.two_pi()), w)

def hes_go(xs: List<&2, Nat>) -> List<&2, HE>:
  match xs:
    case []: []
    case +h <> +t: HE{h, True{}} <> (HE{h, False{}} <> hes_go(t))

def all_hes(+n: Nat) -> List<&2, HE>:
  hes_go(L.nat_range(n))

def nx_h(+n: NX) -> HE:
  NX{h, w, found} = n
  h

def nx_found(+n: NX) -> Bool:
  NX{h, w, found} = n
  found

def nx_w(+n: NX) -> F64:
  NX{h, w, found} = n
  w

def pick_go(hs: List<&2, HE>, +s: S.SF, +pt: PT, +twin: HE, +t: F64, +best: NX) -> NX:
  match hs:
    case []: best
    case +h <> +r:
      +w = cw_from(t, ang(dir_out(s, pt, h)))
      +better = Bool.and(Bool.not(he_eq(h, twin)), Bool.or(Bool.not(nx_found(best)), F64.is_lt(w, nx_w(best))))
      pick_go(r, s, pt, twin, t, Bool.pick(NX, better, NX{h, w, True{}}, best))

def next_he(+s: S.SF, +pt: PT, +h: HE) -> NX:
  +twin = {HE{he_i(h), Bool.not(he_fw(h))} : HE}
  pick_go(pt_out(pt, he_to(pt, h)), s, pt, twin, ang(dir_out(s, pt, twin)), NX{h, 0.0f64, False{}})

def he_idx(+h: HE) -> Nat:
  Nat.add(Nat.mul(2n, he_i(h)), Bool.pick(Nat, he_fw(h), 0n, 1n))

def set_used(us: B.Tb<&2, Bool>, +i: Nat) -> B.Tb<&2, Bool>:
  B.tb_set(Bool, us, U32.from_nat(i), True{})

def wk_cyc(+w: WK) -> List<&2, HE>:
  WK{cyc, us, ok} = w
  cyc

def wk_us(+w: WK) -> B.Tb<&2, Bool>:
  WK{cyc, us, ok} = w
  us

def wk_ok(+w: WK) -> Bool:
  WK{cyc, us, ok} = w
  ok

def walk(n: Nat, +mode: U64, +s: S.SF, +pt: PT, +start: HE, +cur: HE, +acc: List<&2, HE>,
    +us: B.Tb<&2, Bool>) -> WK:
  match n:
    case 0n: WK{List.reverse(&2, HE, acc), us, False{}}
    case 1n+(+m):
      match mode:
        case 0u64:
          +nx = next_he(s, pt, cur)
          +h = nx_h(nx)
          +good = Bool.and(nx_found(nx), he_ok(pt, h))
          +code = Bool.pick(U64, Bool.not(good), 1u64, Bool.pick(U64, he_eq(h, start), 2u64, 3u64))
          walk(m, code, s, pt, start, h, acc, us)
        case 1u64: WK{List.reverse(&2, HE, acc), us, False{}}
        case 2u64: WK{List.reverse(&2, HE, acc), us, True{}}
        case _: walk(m, 0u64, s, pt, start, cur, cur <> acc, set_used(us, he_idx(cur)))

def cy_hes(+c: CY) -> List<&2, HE>:
  CY{hes, poly, wind, area} = c
  hes

def cy_poly(+c: CY) -> List<&2, V.Vec2>:
  CY{hes, poly, wind, area} = c
  poly

def cy_wind(+c: CY) -> F64:
  CY{hes, poly, wind, area} = c
  wind

def cy_area(+c: CY) -> F64:
  CY{hes, poly, wind, area} = c
  area

def shift_x(xs: List<&2, V.Vec2>, +dx: F64) -> List<&2, V.Vec2>:
  match xs:
    case []: []
    case +h <> +t: V.V2{F64.add(V.v2_x(h), dx), V.v2_y(h)} <> shift_x(t, dx)

def cat_rev(cs: List<&2, List<&2, V.Vec2>>, +acc: List<&2, V.Vec2>) -> List<&2, V.Vec2>:
  match cs:
    case []: acc
    case +h <> +t: cat_rev(t, List.append(&2, V.Vec2, h, acc))

def cpoly_go(hs: List<&2, HE>, +s: S.SF, +pt: PT, +chs: List<&2, List<&2, V.Vec2>>, +have: Bool,
    +last: V.Vec2) -> List<&2, V.Vec2>:
  match hs:
    case []: cat_rev(chs, [])
    case +h <> +t:
      +p = he_poly(pt, h)
      +p0 = L.nth_v2(p, 0n)
      +dx = Bool.pick(F64, Bool.and(have, S.sf_periodic(s)),
        F64.sub(F64.add(V.v2_x(last), S.ang_diff(V.v2_x(last), V.v2_x(p0))), V.v2_x(p0)), 0.0f64)
      +q = shift_x(p, dx)
      +nq = Bool.pick(List<&2, V.Vec2>, have, FB.drop1(q), q)
      cpoly_go(t, s, pt, nq <> chs, True{}, L.last_v2(q, last))

def area_go(ps: List<&2, V.Vec2>, +prev: V.Vec2, +acc: F64) -> F64:
  match ps:
    case []: acc
    case +h <> +t:
      area_go(t, h, F64.add(acc, F64.sub(F64.mul(V.v2_x(prev), V.v2_y(h)), F64.mul(V.v2_x(h), V.v2_y(prev)))))

def poly_area(+ps: List<&2, V.Vec2>) -> F64:
  match ps:
    case []: 0.0f64
    case +h <> +t: F64.mul(0.5f64, area_go(t, h, 0.0f64))

def mk_cy(+s: S.SF, +pt: PT, +hes: List<&2, HE>) -> CY:
  +p = cpoly_go(hes, s, pt, [], False{}, V.V2{0.0f64, 0.0f64})
  +x0 = V.v2_x(L.nth_v2(p, 0n))
  +x1 = V.v2_x(L.last_v2(p, V.V2{0.0f64, 0.0f64}))
  +w = Bool.pick(F64, S.sf_periodic(s), S.f_round(F64.div(F64.sub(x1, x0), S.two_pi())), 0.0f64)
  CY{hes, p, w, poly_area(p)}

def cs_cys(+c: CS) -> List<&2, CY>:
  CS{cys, ok} = c
  cys

def cs_ok(+c: CS) -> Bool:
  CS{cys, ok} = c
  ok

def cycles_go(hs: List<&2, HE>, +s: S.SF, +pt: PT, +fuel: Nat, +us: B.Tb<&2, Bool>, +acc: List<&2, CY>,
    +ok: Bool) -> CS:
  match hs:
    case []: CS{List.reverse(&2, CY, acc), ok}
    case +h <> +t:
      +skip = Bool.or(B.tb_get(Bool, us, U32.from_nat(he_idx(h))), Bool.not(he_ok(pt, h)))
      +w = walk(Bool.pick(Nat, skip, 0n, fuel), 0u64, s, pt, h, h, [h], set_used(us, he_idx(h)))
      cycles_go(t, s, pt, fuel, Bool.pick(B.Tb<&2, Bool>, skip, us, wk_us(w)),
        Bool.pick(List<&2, CY>, skip, acc, mk_cy(s, pt, wk_cyc(w)) <> acc),
        Bool.pick(Bool, skip, ok, Bool.and(ok, wk_ok(w))))

def fl_go(xs: List<&2, Nat>) -> List<&2, Bool>:
  match xs:
    case []: []
    case +h <> +t: False{} <> fl_go(t)

def false_list(+n: Nat) -> List<&2, Bool>:
  fl_go(L.nat_range(n))

def face_cycles(+s: S.SF, +pcs: List<&2, PC>) -> CS:
  +n = List.length(&2, PC, pcs)
  cycles_go(all_hes(n), s, pt_of(pcs), Nat.add(Nat.mul(4n, n), 8n), B.tb_of(Bool, false_list(Nat.mul(2n, n)), True{}), [], True{})

def seg_y_short(+a: V.Vec2, +b: V.Vec2, +qx: F64, +up: Bool, +qy: F64) -> List<&2, F64>:
  +da = S.ang_diff(qx, V.v2_x(a))
  +db = S.ang_diff(qx, V.v2_x(b))
  +short = F64.is_lt(F64.abs(F64.sub(db, da)), S.pi())
  +str = Bool.or(Bool.and(F64.is_le(da, 0.0f64), F64.is_lt(0.0f64, db)),
    Bool.and(F64.is_le(db, 0.0f64), F64.is_lt(0.0f64, da)))
  +t = F64.div(F64.neg(da), F64.sub(db, da))
  +y = F64.add(V.v2_y(a), F64.mul(t, F64.sub(V.v2_y(b), V.v2_y(a))))
  +side = Bool.pick(Bool, up, F64.is_lt(qy, y), F64.is_lt(y, qy))
  Bool.pick(List<&2, F64>, Bool.and(Bool.and(short, str), side), [y], [])

def seg_y_wide(+a: V.Vec2, +b: V.Vec2, +qx: F64, +up: Bool, +qy: F64) -> List<&2, F64>:
  +ax = V.v2_x(a)
  +bx = V.v2_x(b)
  +lo = F64.min(ax, bx)
  +hi = F64.max(ax, bx)
  +x = FB.per_q(lo, qx)
  +str = Bool.and(F64.is_le(lo, x), F64.is_lt(x, hi))
  +t = F64.div(F64.sub(x, ax), F64.sub(bx, ax))
  +y = F64.add(V.v2_y(a), F64.mul(t, F64.sub(V.v2_y(b), V.v2_y(a))))
  +side = Bool.pick(Bool, up, F64.is_lt(qy, y), F64.is_lt(y, qy))
  Bool.pick(List<&2, F64>, Bool.and(str, side), [y], [])

def seg_y_per_m(is_short: Bool, +is_last: Bool, +first: V.Vec2, +a: V.Vec2, +b: V.Vec2, +qx: F64, +up: Bool, +qy: F64) -> List<&2, F64>:
  match is_short:
    case True{}: seg_y_short(a, FB.close_short(is_last, first, b), qx, up, qy)
    case False{}: seg_y_wide(a, FB.close_wide(is_last, first, b), qx, up, qy)

def seg_y_per(+is_last: Bool, +first: V.Vec2, +a: V.Vec2, +b: V.Vec2, +qx: F64, +up: Bool, +qy: F64) -> List<&2, F64>:
  seg_y_per_m(F64.is_lt(F64.abs(F64.sub(V.v2_x(b), V.v2_x(a))), S.pi()), is_last, first, a, b, qx, up, qy)

def seg_y_pl(+a: V.Vec2, +b: V.Vec2, +qx: F64, +up: Bool, +qy: F64) -> List<&2, F64>:
  +ax = V.v2_x(a)
  +bx = V.v2_x(b)
  +str = Bool.or(Bool.and(F64.is_le(ax, qx), F64.is_lt(qx, bx)), Bool.and(F64.is_le(bx, qx), F64.is_lt(qx, ax)))
  +t = F64.div(F64.sub(qx, ax), F64.sub(bx, ax))
  +y = F64.add(V.v2_y(a), F64.mul(t, F64.sub(V.v2_y(b), V.v2_y(a))))
  +side = Bool.pick(Bool, up, F64.is_lt(qy, y), F64.is_lt(y, qy))
  Bool.pick(List<&2, F64>, Bool.and(str, side), [y], [])

def seg_y_k(per: Bool, +is_last: Bool, +first: V.Vec2, +a: V.Vec2, +b: V.Vec2, +qx: F64, +up: Bool, +qy: F64) -> List<&2, F64>:
  match per:
    case True{}: seg_y_per(is_last, first, a, b, qx, up, qy)
    case False{}: seg_y_pl(a, b, qx, up, qy)

def seg_y(+s: S.SF, +a: V.Vec2, +b: V.Vec2, +qx: F64, +up: Bool, +qy: F64) -> List<&2, F64>:
  seg_y_k(S.sf_periodic(s), False{}, a, a, b, qx, up, qy)

def ys_go(ps: List<&2, V.Vec2>, +s: S.SF, +first: V.Vec2, +prev: V.Vec2, +qx: F64, +up: Bool, +qy: F64) -> List<&2, F64>:
  match ps:
    case []: []
    case +h <> +t:
      match t:
        case []: seg_y_k(S.sf_periodic(s), True{}, first, prev, h, qx, up, qy)
        case +h2 <> +t2: List.append(&2, F64, seg_y(s, prev, h, qx, up, qy), ys_go(h2 <> t2, s, first, h, qx, up, qy))

def poly_ys(+s: S.SF, +ps: List<&2, V.Vec2>, +qx: F64, +up: Bool, +qy: F64) -> List<&2, F64>:
  match ps:
    case []: []
    case +h <> +t: ys_go(t, s, h, h, qx, up, qy)

def cy_contains(+s: S.SF, +c: CY, +q: V.Vec2) -> Bool:
  Nat.is_eq(Nat.mod(List.length(&2, F64, poly_ys(s, cy_poly(c), V.v2_x(q), True{}, V.v2_y(q))), 2n), 1n)

def min_abs(ys: List<&2, F64>, +qy: F64, +acc: F64) -> F64:
  match ys:
    case []: acc
    case +h <> +t: min_abs(t, qy, F64.min(acc, F64.abs(F64.sub(h, qy))))

def cy_dist(+s: S.SF, +c: CY, +q: V.Vec2, +up: Bool) -> F64:
  min_abs(poly_ys(s, cy_poly(c), V.v2_x(q), up, V.v2_y(q)), V.v2_y(q), F64.div(1.0f64, 0.0f64))

def rg_cys(+r: RG) -> List<&2, CY>:
  RG{cys, band} = r
  cys

def rg_band(+r: RG) -> Bool:
  RG{cys, band} = r
  band

def is_outer(+c: CY) -> Bool:
  Bool.and(F64.is_eq(cy_wind(c), 0.0f64), F64.is_lt(0.0f64, cy_area(c)))

def is_hole(+c: CY) -> Bool:
  Bool.and(F64.is_eq(cy_wind(c), 0.0f64), F64.is_le(cy_area(c), 0.0f64))

def is_up(+c: CY) -> Bool:
  F64.is_eq(cy_wind(c), 1.0f64)

def is_dn(+c: CY) -> Bool:
  F64.is_eq(cy_wind(c), F64.neg(1.0f64))

def filt(cs: List<&2, CY>, +k: U64) -> List<&2, CY>:
  match cs:
    case []: []
    case +h <> +t:
      +m = Bool.pick(Bool, U64.is_eq(k, 0u64), is_outer(h),
        Bool.pick(Bool, U64.is_eq(k, 1u64), is_hole(h), Bool.pick(Bool, U64.is_eq(k, 2u64), is_up(h), is_dn(h))))
      +rest = filt(t, k)
      Bool.pick(List<&2, CY>, m, h <> rest, rest)

def nb_c(+n: NB) -> CY:
  NB{c, d, found} = n
  c

def nb_found(+n: NB) -> Bool:
  NB{c, d, found} = n
  found

def nb_d(+n: NB) -> F64:
  NB{c, d, found} = n
  d

def nearest(cs: List<&2, CY>, +s: S.SF, +q: V.Vec2, +up: Bool, +best: NB) -> NB:
  match cs:
    case []: best
    case +h <> +t:
      +d = cy_dist(s, h, q, up)
      +pref = Bool.pick(Bool, up, is_dn(h), is_up(h))
      +bpref = Bool.pick(Bool, up, is_dn(nb_c(best)), is_up(nb_c(best)))
      +near = F64.is_le(F64.abs(F64.sub(d, nb_d(best))), F64.mul(1.0e-9f64, F64.add(1.0f64, F64.abs(d))))
      +win = Bool.pick(Bool, near, Bool.and(pref, Bool.not(bpref)), F64.is_lt(d, nb_d(best)))
      +better = Bool.and(F64.is_lt(d, F64.div(1.0f64, 0.0f64)), Bool.or(Bool.not(nb_found(best)), win))
      nearest(t, s, q, up, Bool.pick(NB, better, NB{h, d, True{}}, best))

def cy0() -> CY:
  CY{[], [], 0.0f64, 0.0f64}

def first_pt(+c: CY) -> V.Vec2:
  L.nth_v2(cy_poly(c), 0n)

def wraps(+cs: List<&2, CY>) -> List<&2, CY>:
  List.append(&2, CY, filt(cs, 2u64), filt(cs, 3u64))

def L_he0(xs: List<&2, HE>) -> HE:
  match xs:
    case []: HE{0n, True{}}
    case +h <> +t: h

def cy_same(+a: CY, +b: CY) -> Bool:
  Bool.and(Nat.is_eq(List.length(&2, HE, cy_hes(a)), List.length(&2, HE, cy_hes(b))),
    he_eq(L_he0(cy_hes(a)), L_he0(cy_hes(b))))

def wrap_but(cs: List<&2, CY>, +x: CY) -> List<&2, CY>:
  match cs:
    case []: []
    case +h <> +t:
      +rest = wrap_but(t, x)
      Bool.pick(List<&2, CY>, cy_same(h, x), rest, h <> rest)

def cand(+a: V.Vec2, +b: V.Vec2, +eps: F64) -> V.Vec2:
  +dx = F64.sub(V.v2_x(b), V.v2_x(a))
  +dy = F64.sub(V.v2_y(b), V.v2_y(a))
  +l = F64.sqrt(F64.add(F64.mul(dx, dx), F64.mul(dy, dy)))
  +mx = F64.mul(0.5f64, F64.add(V.v2_x(a), V.v2_x(b)))
  +my = F64.mul(0.5f64, F64.add(V.v2_y(a), V.v2_y(b)))
  V.V2{F64.sub(mx, F64.mul(eps, dy)), F64.add(my, F64.mul(eps, dx))}

def left_pt(+c: CY) -> V.Vec2:
  +p = cy_poly(c)
  cand(L.nth_v2(p, 0n), L.nth_v2(p, 1n), 0.0001f64)

def bands(ups: List<&2, CY>, +s: S.SF, +all: List<&2, CY>) -> List<&2, RG>:
  match ups:
    case []: []
    case +h <> +t:
      +nb = nearest(wrap_but(all, h), s, left_pt(h), True{}, NB{cy0(), 0.0f64, False{}})
      +ok = Bool.and(nb_found(nb), is_dn(nb_c(nb)))
      +rest = bands(t, s, all)
      Bool.pick(List<&2, RG>, ok, RG{[h, nb_c(nb)], True{}} <> rest, RG{[h], True{}} <> rest)

def outer_rgs(os: List<&2, CY>) -> List<&2, RG>:
  match os:
    case []: []
    case +h <> +t: RG{[h], False{}} <> outer_rgs(t)

def L_cy0(xs: List<&2, CY>) -> CY:
  match xs:
    case []: cy0()
    case +h <> +t: h

def rg_holds(+s: S.SF, +r: RG, +q: V.Vec2, +wr: List<&2, CY>) -> Bool:
  +c0 = L_cy0(rg_cys(r))
  Bool.pick(Bool, rg_band(r),
    cy_same(nb_c(nearest(wr, s, q, is_dn(c0), NB{cy0(), 0.0f64, False{}})), c0),
    cy_contains(s, c0, q))

def rg_size(+r: RG) -> F64:
  Bool.pick(F64, rg_band(r), F64.div(1.0f64, 0.0f64), cy_area(L_cy0(rg_cys(r))))

def bi_i(+b: BI) -> Nat:
  BI{i, sz, found} = b
  i

def bi_found(+b: BI) -> Bool:
  BI{i, sz, found} = b
  found

def bi_sz(+b: BI) -> F64:
  BI{i, sz, found} = b
  sz

def best_rg(rs: List<&2, RG>, +s: S.SF, +q: V.Vec2, +wr: List<&2, CY>, +i: Nat, +best: BI) -> BI:
  match rs:
    case []: best
    case +h <> +t:
      +ok = rg_holds(s, h, q, wr)
      +sz = rg_size(h)
      +better = Bool.and(ok, Bool.or(Bool.not(bi_found(best)), F64.is_lt(sz, bi_sz(best))))
      best_rg(t, s, q, wr, Nat.add(i, 1n), Bool.pick(BI, better, BI{i, sz, True{}}, best))

def add_hole(rs: List<&2, RG>, +i: Nat, +c: CY) -> List<&2, RG>:
  match rs:
    case []: []
    case +h <> +t:
      match i:
        case 0n: RG{List.append(&2, CY, rg_cys(h), [c]), rg_band(h)} <> t
        case 1n+j: h <> add_hole(t, j, c)

def rs_rgs(+r: RS) -> List<&2, RG>:
  RS{rgs, ok} = r
  rgs

def rs_ok(+r: RS) -> Bool:
  RS{rgs, ok} = r
  ok

def holes_go(hs: List<&2, CY>, +s: S.SF, +wr: List<&2, CY>, +r: RS) -> RS:
  match hs:
    case []: r
    case +h <> +t:
      +b = best_rg(rs_rgs(r), s, left_pt(h), wr, 0n, BI{0n, 0.0f64, False{}})
      holes_go(t, s, wr, Bool.pick(RS, bi_found(b), RS{add_hole(rs_rgs(r), bi_i(b), h), rs_ok(r)},
        RS{rs_rgs(r), False{}}))

def pole_ok(+s: S.SF, +c: CY) -> Bool:
  Bool.or(S.is_sph(s), Bool.and(is_dn(c), U64.is_eq(S.sf_kind(s), S.k_cone())))

def band_ok(+s: S.SF, +r: RG) -> Bool:
  +n = Nat.add(List.length(&2, CY, filt(rg_cys(r), 2u64)), List.length(&2, CY, filt(rg_cys(r), 3u64)))
  Bool.or(Nat.is_eq(n, 2n), Bool.and(Nat.is_eq(n, 1n), pole_ok(s, L_cy0(rg_cys(r)))))

def bands_ok_zz(rs: List<&2, RG>, zz: Bool, +s: S.SF) -> Bool:
  match rs:
    case []: zz
    case +h <> +t:
      match zz:
        case False{}: False{}
        case True{}: bands_ok_zz(t, band_ok(s, h), s)

def bands_ok(rs: List<&2, RG>, +s: S.SF) -> Bool:
  bands_ok_zz(rs, True{}, s)

def any_same_zz(cs: List<&2, CY>, zz: Bool, +c: CY) -> Bool:
  match cs:
    case []: zz
    case +h <> +t:
      match zz:
        case True{}: True{}
        case False{}: any_same_zz(t, cy_same(h, c), c)

def any_same(cs: List<&2, CY>, +c: CY) -> Bool:
  any_same_zz(cs, False{}, c)

def in_bands_zz(rs: List<&2, RG>, zz: Bool, +c: CY) -> Bool:
  match rs:
    case []: zz
    case +h <> +t:
      match zz:
        case True{}: True{}
        case False{}: in_bands_zz(t, any_same(rg_cys(h), c), c)

def in_bands(rs: List<&2, RG>, +c: CY) -> Bool:
  in_bands_zz(rs, False{}, c)

def south(ds: List<&2, CY>, +bs: List<&2, RG>) -> List<&2, RG>:
  match ds:
    case []: []
    case +h <> +t:
      +rest = south(t, bs)
      Bool.pick(List<&2, RG>, in_bands(bs, h), rest, RG{[h], True{}} <> rest)

def odd_wind_zz(cs: List<&2, CY>, zz: Bool) -> Bool:
  match cs:
    case []: zz
    case +h <> +t:
      match zz:
        case True{}: True{}
        case False{}: odd_wind_zz(t, F64.is_lt(1.0f64, F64.abs(cy_wind(h))))

def odd_wind(cs: List<&2, CY>) -> Bool:
  odd_wind_zz(cs, False{})

def regions(+s: S.SF, +cs: List<&2, CY>) -> RS:
  +wr = wraps(cs)
  +bn = bands(filt(cs, 2u64), s, wr)
  +bs = List.append(&2, RG, bn, south(filt(cs, 3u64), bn))
  +base = List.append(&2, RG, outer_rgs(filt(cs, 0u64)), bs)
  +r = holes_go(filt(cs, 1u64), s, wr, RS{base, True{}})
  RS{rs_rgs(r), Bool.and(Bool.and(rs_ok(r), bands_ok(bs, s)), Bool.not(odd_wind(cs)))}

def L_tail_cy(xs: List<&2, CY>) -> List<&2, CY>:
  xs

def drop1c(xs: List<&2, CY>) -> List<&2, CY>:
  match xs:
    case []: []
    case +h <> +t: t

def hole_part(+r: RG) -> List<&2, CY>:
  Bool.pick(List<&2, CY>, rg_band(r), filt(rg_cys(r), 1u64), drop1c(rg_cys(r)))

def any_contains_zz(cs: List<&2, CY>, zz: Bool, +s: S.SF, +q: V.Vec2) -> Bool:
  match cs:
    case []: zz
    case +h <> +t:
      match zz:
        case True{}: True{}
        case False{}: any_contains_zz(t, cy_contains(s, h, q), s, q)

def any_contains(cs: List<&2, CY>, +s: S.SF, +q: V.Vec2) -> Bool:
  any_contains_zz(cs, False{}, s, q)

def rg_inside(+s: S.SF, +r: RG, +q: V.Vec2) -> Bool:
  +cs = rg_cys(r)
  +c0 = L_cy0(cs)
  +inb = Bool.pick(Bool, rg_band(r),
    Bool.and(cy_same(nb_c(nearest(L_tail_cy(cs), s, q, is_dn(c0), NB{cy0(), 0.0f64, False{}})), c0),
      F64.is_lt(cy_dist(s, c0, q, is_dn(c0)), F64.div(1.0f64, 0.0f64))),
    cy_contains(s, c0, q))
  Bool.and(inb, Bool.not(any_contains(hole_part(r), s, q)))

def sp_q(+r: SP) -> V.Vec2:
  SP{q, ok} = r
  q

def sp_ok(+r: SP) -> Bool:
  SP{q, ok} = r
  ok

def eps_list() -> List<&2, F64>:
  [0.5f64, 0.25f64, 0.1f64, 0.03f64, 0.01f64, 0.001f64, 0.0001f64]

def seg2d(+a: V.Vec2, +b: V.Vec2, +q: V.Vec2) -> F64:
  +dx = F64.sub(V.v2_x(b), V.v2_x(a))
  +dy = F64.sub(V.v2_y(b), V.v2_y(a))
  +l2 = F64.add(F64.mul(dx, dx), F64.mul(dy, dy))
  +qx = F64.sub(V.v2_x(q), V.v2_x(a))
  +qy = F64.sub(V.v2_y(q), V.v2_y(a))
  +t = F64.max(0.0f64, F64.min(1.0f64, F64.div(F64.add(F64.mul(qx, dx), F64.mul(qy, dy)), F64.max(l2, 1.0e-300f64))))
  +ex = F64.sub(qx, F64.mul(t, dx))
  +ey = F64.sub(qy, F64.mul(t, dy))
  F64.sqrt(F64.add(F64.mul(ex, ex), F64.mul(ey, ey)))

def poly_d(ps: List<&2, V.Vec2>, +prev: V.Vec2, +q: V.Vec2, +best: F64) -> F64:
  match ps:
    case []: best
    case +h <> +t: poly_d(t, h, q, F64.min(best, seg2d(prev, h, q)))

def poly_dq(+ps: List<&2, V.Vec2>, +q: V.Vec2) -> F64:
  poly_d(ps, L.nth_v2(ps, 0n), q, F64.div(1.0f64, 0.0f64))

def cys_d(cs: List<&2, CY>, +s: S.SF, +q: V.Vec2, +best: F64) -> F64:
  match cs:
    case []: best
    case +h <> +t:
      +p = cy_poly(h)
      +d0 = poly_dq(p, q)
      +sh = Bool.pick(F64, S.sf_periodic(s), S.two_pi(), 0.0f64)
      +d1 = poly_dq(p, V.V2{F64.add(V.v2_x(q), sh), V.v2_y(q)})
      +d2 = poly_dq(p, V.V2{F64.sub(V.v2_x(q), sh), V.v2_y(q)})
      cys_d(t, s, q, F64.min(best, F64.min(d0, F64.min(d1, d2))))

def try_eps(es: List<&2, F64>, done: Bool, +s: S.SF, +r: RG, +a: V.Vec2, +b: V.Vec2, +acc: SP) -> SP:
  match es:
    case []: acc
    case +h <> +t:
      match done:
        case True{}: acc
        case False{}:
          +q = cand(a, b, h)
          +off = F64.mul(h, F64.sqrt(F64.add(F64.mul(F64.sub(V.v2_x(b), V.v2_x(a)), F64.sub(V.v2_x(b), V.v2_x(a))),
            F64.mul(F64.sub(V.v2_y(b), V.v2_y(a)), F64.sub(V.v2_y(b), V.v2_y(a))))))
          +clear = F64.is_lt(F64.mul(0.25f64, off), cys_d(rg_cys(r), s, q, F64.div(1.0f64, 0.0f64)))
          +ok = Bool.and(clear, rg_inside(s, r, q))
          try_eps(t, ok, s, r, a, b, Bool.pick(SP, ok, SP{q, True{}}, acc))

def seg_len(+a: V.Vec2, +b: V.Vec2) -> F64:
  +dx = F64.sub(V.v2_x(b), V.v2_x(a))
  +dy = F64.sub(V.v2_y(b), V.v2_y(a))
  F64.sqrt(F64.add(F64.mul(dx, dx), F64.mul(dy, dy)))

def seg_try(short: Bool, +s: S.SF, +r: RG, +a: V.Vec2, +b: V.Vec2) -> SP:
  match short:
    case True{}: SP{a, False{}}
    case False{}: try_eps(eps_list(), False{}, s, r, a, b, SP{a, False{}})

def try_segs(ps: List<&2, V.Vec2>, done: Bool, +s: S.SF, +r: RG, +prev: V.Vec2, +minl: F64, +acc: SP) -> SP:
  match ps:
    case []: acc
    case +h <> +t:
      match done:
        case True{}: acc
        case False{}:
          +x = seg_try(F64.is_lt(seg_len(prev, h), minl), s, r, prev, h)
          try_segs(t, sp_ok(x), s, r, h, minl, x)

def ext_go(ps: List<&2, V.Vec2>, +x0: F64, +x1: F64, +y0: F64, +y1: F64) -> F64:
  match ps:
    case []: seg_len(V.V2{x0, y0}, V.V2{x1, y1})
    case +q <> +t: ext_go(t, F64.min(x0, V.v2_x(q)), F64.max(x1, V.v2_x(q)), F64.min(y0, V.v2_y(q)), F64.max(y1, V.v2_y(q)))

def sample_long(ok: Bool, +x: SP, +h: V.Vec2, +t: List<&2, V.Vec2>, +s: S.SF, +r: RG) -> SP:
  match ok:
    case True{}: x
    case False{}: try_segs(t, False{}, s, r, h, 0.0f64, SP{h, False{}})

def deep_pt(+a: V.Vec2, +b: V.Vec2, +d: F64) -> V.Vec2:
  cand(a, b, F64.div(d, F64.max(seg_len(a, b), 1.0e-300f64)))

def deep_in(clear: Bool, +s: S.SF, +r: RG, +q: V.Vec2) -> Bool:
  match clear:
    case False{}: False{}
    case True{}: rg_inside(s, r, q)

def seg_far(+a: V.Vec2, +b: V.Vec2, +q: V.Vec2, +f2: F64) -> Bool:
  +dx = F64.sub(V.v2_x(b), V.v2_x(a))
  +dy = F64.sub(V.v2_y(b), V.v2_y(a))
  +qx = F64.sub(V.v2_x(q), V.v2_x(a))
  +qy = F64.sub(V.v2_y(q), V.v2_y(a))
  +t = F64.max(0.0f64, F64.min(1.0f64, F64.div(F64.add(F64.mul(qx, dx), F64.mul(qy, dy)), F64.max(F64.add(F64.mul(dx, dx), F64.mul(dy, dy)), 1.0e-300f64))))
  +ex = F64.sub(qx, F64.mul(t, dx))
  +ey = F64.sub(qy, F64.mul(t, dy))
  F64.is_lt(f2, F64.add(F64.mul(ex, ex), F64.mul(ey, ey)))

def poly_far(ps: List<&2, V.Vec2>, far: Bool, +prev: V.Vec2, +q: V.Vec2, +f2: F64) -> Bool:
  match ps:
    case []: far
    case +h <> +t:
      match far:
        case False{}: False{}
        case True{}: poly_far(t, seg_far(prev, h, q, f2), h, q, f2)

def poly_farq(+ps: List<&2, V.Vec2>, ok: Bool, +q: V.Vec2, +f2: F64) -> Bool:
  match ok:
    case False{}: False{}
    case True{}: poly_far(ps, True{}, L.nth_v2(ps, 0n), q, f2)

def cy_far(per: Bool, +p: List<&2, V.Vec2>, +q: V.Vec2, +f2: F64) -> Bool:
  match per:
    case False{}: poly_farq(p, True{}, q, f2)
    case True{}: poly_farq(p, poly_farq(p, poly_farq(p, True{}, q, f2), V.V2{F64.add(V.v2_x(q), S.two_pi()), V.v2_y(q)}, f2),
      V.V2{F64.sub(V.v2_x(q), S.two_pi()), V.v2_y(q)}, f2)

def cys_far(cs: List<&2, CY>, far: Bool, +per: Bool, +q: V.Vec2, +f2: F64) -> Bool:
  match cs:
    case []: far
    case +h <> +t:
      match far:
        case False{}: False{}
        case True{}: cys_far(t, cy_far(per, cy_poly(h), q, f2), per, q, f2)

def deep_ok(+s: S.SF, +r: RG, +q: V.Vec2, +fl: F64) -> Bool:
  deep_in(cys_far(rg_cys(r), True{}, S.sf_periodic(s), q, F64.mul(fl, fl)), s, r, q)

def deep_try(short: Bool, +s: S.SF, +r: RG, +a: V.Vec2, +b: V.Vec2, +fl: F64) -> SP:
  match short:
    case True{}: SP{a, False{}}
    case False{}:
      +q = deep_pt(a, b, F64.mul(1.5f64, fl))
      SP{q, deep_ok(s, r, q, fl)}

def deep_segs(ps: List<&2, V.Vec2>, done: Bool, +s: S.SF, +r: RG, +prev: V.Vec2, +minl: F64, +fl: F64, +ev: Nat, +k: Nat, +acc: SP) -> SP:
  match ps:
    case []: acc
    case +h <> +t:
      match done:
        case True{}: acc
        case False{}:
          +due = Nat.is_eq(k, 0n)
          +x = deep_try(Bool.or(Bool.not(due), F64.is_lt(seg_len(prev, h), minl)), s, r, prev, h, fl)
          deep_segs(t, sp_ok(x), s, r, h, minl, fl, ev, Bool.pick(Nat, due, ev, Nat.sub(k, 1n)), x)

def deep_go(fs: List<&2, F64>, done: Bool, +s: S.SF, +r: RG, +h: V.Vec2, +t: List<&2, V.Vec2>, +ext: F64, +acc: SP) -> SP:
  match fs:
    case []: acc
    case +f <> +u:
      match done:
        case True{}: acc
        case False{}:
          +x = deep_segs(t, False{}, s, r, h, F64.mul(1.0e-6f64, ext), F64.mul(f, ext), Nat.div(List.length(&2, V.Vec2, t), 16n), 0n, SP{h, False{}})
          deep_go(u, sp_ok(x), s, r, h, t, ext, x)

def sample_thin(ok: Bool, +y: SP, +h: V.Vec2, +t: List<&2, V.Vec2>, +ext: F64, +s: S.SF, +r: RG) -> SP:
  match ok:
    case True{}: y
    case False{}:
      +x = try_segs(t, False{}, s, r, h, F64.mul(1.0e-6f64, ext), SP{h, False{}})
      sample_long(sp_ok(x), x, h, t, s, r)

def sample_go(+p: List<&2, V.Vec2>, +s: S.SF, +r: RG) -> SP:
  match p:
    case []: SP{V.V2{0.0f64, 0.0f64}, False{}}
    case +h <> +t:
      +ext = ext_go(t, V.v2_x(h), V.v2_x(h), V.v2_y(h), V.v2_y(h))
      +y = deep_go([0.05f64, 0.0125f64, 0.003f64], False{}, s, r, h, t, ext, SP{h, False{}})
      sample_thin(sp_ok(y), y, h, t, ext, s, r)

def sample_pt(+s: S.SF, +r: RG) -> SP:
  sample_go(cy_poly(L_cy0(rg_cys(r))), s, r)

def L_rng(+n: Nat) -> List<&2, Nat>:
  L.nat_range(n)

def pc_dv(+p: PC) -> F64:
  PC{va, vb, poly, bnd, ers, dv} = p
  dv
