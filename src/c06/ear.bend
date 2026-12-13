import Base
import ../base/par.bend as B
import ../base/ex.bend as E
import ../c05/exact.bend as XE

type QP is Data:
  QP{ id: Nat, x: F64, y: F64 }

type Tri is Data:
  Tri{ a: Nat, b: Nat, c: Nat }

type Gr is Data:
  Gr{ x0: F64, y0: F64, cs: F64, nx: Nat, ny: Nat, cells: B.Tb<&2, List<&2, Nat>> }

type CL is Data:
  CL{ c: Nat, l: Nat }

type Pg is Data:
  Pg{ pts: B.Tb<&2, QP>, nx: B.Tb<&2, Nat>, pv: B.Tb<&2, Nat>, dup: B.Tb<&2, Bool>, main: B.Tb<&2, Bool> }

type SE is Data:
  SE{ a: Nat, b: Nat }

type DC is Data:
  DC{ d: F64, i: Nat }

type HB is Data:
  HB{ b: Nat, n: Nat, mx: F64, im: Nat }

def qx(q: QP) -> F64:
  QP{id, x, y} = q
  x

def qy(q: QP) -> F64:
  QP{id, x, y} = q
  y

def u(+n: Nat) -> U32:
  U32.from_nat(n)

def sgp(s: B.Sgn) -> Bool:
  match s:
    case B.Sp{}: True{}
    case _: False{}

def sgn(s: B.Sgn) -> Bool:
  match s:
    case B.Sn{}: True{}
    case _: False{}

def ori(+a: QP, +b: QP, +c: QP) -> B.Sgn:
  XE.orient2s(qx(a), qy(a), qx(b), qy(b), qx(c), qy(c))

def same(+a: QP, +b: QP) -> Bool:
  Bool.and(F64.is_eq(qx(a), qx(b)), F64.is_eq(qy(a), qy(b)))

def pg_pts(p: Pg) -> B.Tb<&2, QP>:
  Pg{pts, nx, pv, dup, main} = p
  pts

def pg_nx(p: Pg) -> B.Tb<&2, Nat>:
  Pg{pts, nx, pv, dup, main} = p
  nx

def pg_pv(p: Pg) -> B.Tb<&2, Nat>:
  Pg{pts, nx, pv, dup, main} = p
  pv

def pg_dup(p: Pg) -> B.Tb<&2, Bool>:
  Pg{pts, nx, pv, dup, main} = p
  dup

def pg_main(p: Pg) -> B.Tb<&2, Bool>:
  Pg{pts, nx, pv, dup, main} = p
  main

def pt(+p: Pg, +i: Nat) -> QP:
  Pg{+pts, nx, pv, dup, main} = p
  B.tb_get(QP, pts, u(i))

def nxt(+p: Pg, +i: Nat) -> Nat:
  Pg{pts, +nx, pv, dup, main} = p
  B.tb_get(Nat, nx, u(i))

def cix(+v: F64, +v0: F64, +cs: F64, +n: Nat) -> Nat:
  +f = F64.min(F64.max(F64.div(F64.sub(v, v0), cs), 0.0f64), U64.to_f64(U64.from_nat(Nat.sub(n, 1n))))
  U64.to_nat(F64.to_u64(f))

def cell_of(+g: Gr, +x: F64, +y: F64) -> Nat:
  Gr{+x0, +y0, +cs, +nx, +ny, cells} = g
  Nat.add(Nat.mul(cix(y, y0, cs, ny), nx), cix(x, x0, cs, nx))

def cl_c(x: CL) -> Nat:
  CL{c, l} = x
  c

def cl_l(x: CL) -> Nat:
  CL{c, l} = x
  l

def cl_cmp_go(+a: CL, +b: CL) -> B.Sgn:
  B.sgn_pick(Nat.is_lt(cl_c(a), cl_c(b)), Nat.is_lt(cl_c(b), cl_c(a)))

def cl_cmp(a: CL, b: CL) -> B.Sgn:
  cl_cmp_go(a, b)

def so_cl(s: B.So<&2, CL>) -> List<&2, CL>:
  B.So{ok, xs} = s
  xs

def grp(f: Nat, +c: Nat, xs: List<&2, CL>, +acc: List<&2, Nat>) -> List<&2, List<&2, Nat>>:
  match f:
    case 0n: []
    case 1n+(+m):
      match xs:
        case []: acc <> grp(m, Nat.add(c, 1n), [], [])
        case +x <> +t:
          +here = Nat.is_eq(cl_c(x), c)
          List.append(&2, List<&2, Nat>, Bool.pick(List<&2, List<&2, Nat>>, here, [], [acc]),
            grp(m, Bool.pick(Nat, here, c, Nat.add(c, 1n)), Bool.pick(List<&2, CL>, here, t, x <> t),
              Bool.pick(List<&2, Nat>, here, cl_l(x) <> acc, [])))

def cls_pts(ps: List<&2, QP>, +g0: Gr, +i: Nat) -> List<&2, CL>:
  match ps:
    case []: []
    case +p <> t: CL{cell_of(g0, qx(p), qy(p)), i} <> cls_pts(t, g0, Nat.add(i, 1n))

def bb_go(ps: List<&2, QP>, +x0: F64, +x1: F64, +y0: F64, +y1: F64) -> List<&2, F64>:
  match ps:
    case []: [x0, x1, y0, y1]
    case +p <> t: bb_go(t, F64.min(x0, qx(p)), F64.max(x1, qx(p)), F64.min(y0, qy(p)), F64.max(y1, qy(p)))

def f4(xs: List<&2, F64>, +i: Nat) -> F64:
  match xs:
    case []: 0.0f64
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: f4(t, j)

def isqrt_n(+n: Nat) -> Nat:
  U64.to_nat(F64.to_u64(F64.sqrt(U64.to_f64(U64.from_nat(n)))))

def inf() -> F64:
  F64.div(1.0f64, 0.0f64)

def gr_frame(+ps: List<&2, QP>) -> Gr:
  +n = List.length(&2, QP, ps)
  +bb = bb_go(ps, inf(), F64.neg(inf()), inf(), F64.neg(inf()))
  +w = F64.max(F64.sub(f4(bb, 1n), f4(bb, 0n)), F64.sub(f4(bb, 3n), f4(bb, 2n)))
  +k = Nat.max(1n, isqrt_n(n))
  +cs = F64.max(F64.div(w, U64.to_f64(U64.from_nat(k))), 1.0e-300f64)
  +nx = Nat.add(U64.to_nat(F64.to_u64(F64.div(F64.sub(f4(bb, 1n), f4(bb, 0n)), cs))), 1n)
  +ny = Nat.add(U64.to_nat(F64.to_u64(F64.div(F64.sub(f4(bb, 3n), f4(bb, 2n)), cs))), 1n)
  Gr{f4(bb, 0n), f4(bb, 2n), cs, nx, ny, B.tb_of(List<&2, Nat>, [], [])}

def gr_fill(g0: Gr, +ps: List<&2, QP>) -> Gr:
  Gr{+x0, +y0, +cs, +nx, +ny, c0} = g0
  +nc = Nat.mul(nx, ny)
  +cl = so_cl(B.msort(~CL, ~cl_cmp, cls_pts(ps, Gr{x0, y0, cs, nx, ny, c0}, 0n)))
  Gr{x0, y0, cs, nx, ny, B.tb_of(List<&2, Nat>, grp(Nat.add(nc, List.length(&2, CL, cl)), 0n, cl, []), [])}

def g_cell(+g: Gr, +i: Nat) -> List<&2, Nat>:
  Gr{x0, y0, cs, nx, ny, +cells} = g
  B.tb_get(List<&2, Nat>, cells, u(i))

def g_cx(+g: Gr, +x: F64) -> Nat:
  Gr{+x0, y0, +cs, +nx, ny, cells} = g
  cix(x, x0, cs, nx)

def g_cy(+g: Gr, +y: F64) -> Nat:
  Gr{x0, +y0, +cs, nx, +ny, cells} = g
  cix(y, y0, cs, ny)

def g_nx(+g: Gr) -> Nat:
  Gr{x0, y0, cs, nx, ny, cells} = g
  nx

def row_cells(f: Nat, +g: Gr, +cx: Nat, +cy: Nat) -> List<&2, Nat>:
  match f:
    case 0n: []
    case 1n+m: List.append(&2, Nat, g_cell(g, Nat.add(Nat.mul(cy, g_nx(g)), cx)), row_cells(m, g, Nat.add(cx, 1n), cy))

def box_cells(f: Nat, +g: Gr, +cx0: Nat, +w: Nat, +cy: Nat) -> List<&2, Nat>:
  match f:
    case 0n: []
    case 1n+m: List.append(&2, Nat, row_cells(w, g, cx0, cy), box_cells(m, g, cx0, w, Nat.add(cy, 1n)))

def g_y0(+g: Gr) -> F64:
  Gr{x0, +y0, cs, nx, ny, cells} = g
  y0

def g_cw(+g: Gr) -> F64:
  Gr{x0, y0, +cs, nx, ny, cells} = g
  cs

def nsub2(+c: Nat) -> Nat:
  Bool.pick(Nat, Nat.is_lt(c, 2n), 0n, Nat.sub(c, 2n))

def bn_t(+y: F64, +my: F64, +dy: F64) -> F64:
  F64.min(F64.max(F64.div(F64.sub(y, my), dy), 0.0f64), 1.0f64)

def bn_cells(ok: Bool, +g: Gr, +lo: Nat, +hi: Nat, +cy: Nat) -> List<&2, Nat>:
  match ok:
    case False{}: []
    case True{}: row_cells(Nat.add(Nat.sub(hi, lo), 1n), g, lo, cy)

def bn_row(ok: Bool, +g: Gr, +m: QP, +q: QP, +ya: F64, +yb: F64, +cx0: Nat, +cx1: Nat, +cy: Nat) -> List<&2, Nat>:
  match ok:
    case False{}: []
    case True{}:
      +dx = F64.sub(qx(q), qx(m))
      +dy = F64.sub(qy(q), qy(m))
      +flat = F64.is_eq(dy, 0.0f64)
      +ta = Bool.pick(F64, flat, 0.0f64, bn_t(ya, qy(m), dy))
      +tb = Bool.pick(F64, flat, 1.0f64, bn_t(yb, qy(m), dy))
      +xa = F64.add(qx(m), F64.mul(ta, dx))
      +xb = F64.add(qx(m), F64.mul(tb, dx))
      +lo = Nat.max(cx0, nsub2(g_cx(g, F64.min(xa, xb))))
      +hi = Nat.min(cx1, Nat.add(g_cx(g, F64.max(xa, xb)), 2n))
      bn_cells(Nat.is_le(lo, hi), g, lo, hi, cy)

def bn_rows(f: Nat, +g: Gr, +m: QP, +q: QP, +cx0: Nat, +cx1: Nat, +cy: Nat) -> List<&2, Nat>:
  match f:
    case 0n: []
    case 1n+k:
      +cs = g_cw(g)
      +fy = U64.to_f64(U64.from_nat(cy))
      +ya = F64.max(F64.add(g_y0(g), F64.mul(F64.sub(fy, 2.0f64), cs)), F64.min(qy(m), qy(q)))
      +yb = F64.min(F64.add(g_y0(g), F64.mul(F64.add(fy, 3.0f64), cs)), F64.max(qy(m), qy(q)))
      List.append(&2, Nat, bn_row(F64.is_le(ya, yb), g, m, q, ya, yb, cx0, cx1, cy), bn_rows(k, g, m, q, cx0, cx1, Nat.add(cy, 1n)))

def band(+g: Gr, +m: QP, +q: QP, +x0: F64, +x1: F64, +y0: F64, +y1: F64) -> List<&2, Nat>:
  +cx0 = g_cx(g, x0)
  +cx1 = g_cx(g, x1)
  +cy0 = g_cy(g, y0)
  +cy1 = g_cy(g, y1)
  bn_rows(Nat.add(Nat.sub(cy1, cy0), 1n), g, m, q, cx0, cx1, cy0)

def near(+g: Gr, +x0: F64, +x1: F64, +y0: F64, +y1: F64) -> List<&2, Nat>:
  +cx0 = g_cx(g, x0)
  +cx1 = g_cx(g, x1)
  +cy0 = g_cy(g, y0)
  +cy1 = g_cy(g, y1)
  box_cells(Nat.add(Nat.sub(cy1, cy0), 1n), g, cx0, Nat.add(Nat.sub(cx1, cx0), 1n), cy0)

def in_tri(+a: QP, +b: QP, +c: QP, +q: QP) -> Bool:
  Bool.and(Bool.not(sgn(ori(a, b, q))), Bool.and(Bool.not(sgn(ori(b, c, q))), Bool.not(sgn(ori(c, a, q)))))

def ang_in(+v: QP, +w1: QP, +w2: QP, +n: QP) -> Bool:
  Bool.and(sgp(ori(v, w1, n)), sgp(ori(v, n, w2)))

type QI is Data:
  QI{ j: Nat, x: F64, y: F64 }

type Kg is Data:
  Kg{ x0: F64, y0: F64, cs: F64, nx: Nat, ny: Nat, n: Nat, off: ByteBuf, es: ByteBuf }

type KF is Data:
  KF{ off: ByteBuf, es: ByteBuf }

type KC is Data:
  KC{ c: Nat, q: QI }

def kc_c(+x: KC) -> Nat:
  KC{+c, q} = x
  c

def kc_cmp_go(+a: KC, +b: KC) -> B.Sgn:
  B.sgn_pick(Nat.is_lt(kc_c(a), kc_c(b)), Nat.is_lt(kc_c(b), kc_c(a)))

def kc_cmp(a: KC, b: KC) -> B.Sgn:
  kc_cmp_go(a, b)

def so_kc(s: B.So<&2, KC>) -> List<&2, KC>:
  B.So{ok, xs} = s
  xs

def qi_bb(qs: List<&2, QI>, +x0: F64, +x1: F64, +y0: F64, +y1: F64) -> List<&2, F64>:
  match qs:
    case []: [x0, x1, y0, y1]
    case +q <> t:
      QI{j, +x, +y} = q
      qi_bb(t, F64.min(x0, x), F64.max(x1, x), F64.min(y0, y), F64.max(y1, y))

def kg_kcs(qs: List<&2, QI>, +x0: F64, +y0: F64, +cs: F64, +nx: Nat, +ny: Nat) -> List<&2, KC>:
  match qs:
    case []: []
    case +q <> t:
      QI{+j, +x, +y} = q
      KC{Nat.add(Nat.mul(cix(y, y0, cs, ny), nx), cix(x, x0, cs, nx)), QI{j, x, y}} <> kg_kcs(t, x0, y0, cs, nx, ny)

def kf_lt(xs: List<&2, KC>, +c: Nat) -> Bool:
  match xs:
    case []: False{}
    case +x <> t: Nat.is_lt(kc_c(x), c)

def kf_go(f: Nat, lt: Bool, +xs: List<&2, KC>, +c: Nat, +k: U64, off: ByteBuf, es: ByteBuf) -> KF:
  match f:
    case 0n: KF{off, es}
    case 1n+m:
      match lt:
        case True{}:
          match xs:
            case []: KF{off, es}
            case x <> +t:
              KC{xc, q} = x
              QI{j, qx, qy} = q
              kf_go(m, kf_lt(t, c), t, c, U64.add(k, 1u64), off, ByteBuf.push_u64_le(ByteBuf.push_u64_le(ByteBuf.push_u64_le(es, U64.from_nat(j)), F64.bits(qx)), F64.bits(qy)))
        case False{}:
          +c2 = Nat.add(c, 1n)
          kf_go(m, kf_lt(xs, c2), xs, c2, k, ByteBuf.push_u64_le(off, k), es)

def kg_mk(+x0: F64, +y0: F64, +cs: F64, +nx: Nat, +ny: Nat, +n: Nat, k: KF) -> Kg:
  KF{off, es} = k
  Kg{x0, y0, cs, nx, ny, n, off, es}

def kg_of(+qs: List<&2, QI>) -> Kg:
  +n = List.length(&2, QI, qs)
  +bb = qi_bb(qs, inf(), F64.neg(inf()), inf(), F64.neg(inf()))
  +w = F64.max(F64.sub(f4(bb, 1n), f4(bb, 0n)), F64.sub(f4(bb, 3n), f4(bb, 2n)))
  +cs = F64.max(F64.div(w, U64.to_f64(U64.from_nat(Nat.max(1n, isqrt_n(n))))), 1.0e-300f64)
  +nx = Nat.add(U64.to_nat(F64.to_u64(F64.div(F64.sub(f4(bb, 1n), f4(bb, 0n)), cs))), 1n)
  +ny = Nat.add(U64.to_nat(F64.to_u64(F64.div(F64.sub(f4(bb, 3n), f4(bb, 2n)), cs))), 1n)
  +kc = so_kc(B.msort(~KC, ~kc_cmp, kg_kcs(qs, f4(bb, 0n), f4(bb, 2n), cs, nx, ny)))
  +nc1 = Nat.add(Nat.mul(nx, ny), 1n)
  +nk = List.length(&2, KC, kc)
  kg_mk(f4(bb, 0n), f4(bb, 2n), cs, nx, ny, n, kf_go(Nat.add(nc1, nk), kf_lt(kc, 0n), kc, 0n, 0u64, ByteBuf.with_cap(U32.mul(u(nc1), 8)), ByteBuf.with_cap(U32.mul(u(nk), 24))))

def kg_n(+g: Kg) -> Nat:
  Kg{x0, y0, cs, nx, ny, +n, off, es} = g
  n

def kg_cx(+g: Kg, +x: F64) -> Nat:
  Kg{+x0, y0, +cs, +nx, ny, n, off, es} = g
  cix(x, x0, cs, nx)

def kg_cy(+g: Kg, +y: F64) -> Nat:
  Kg{x0, +y0, +cs, nx, +ny, n, off, es} = g
  cix(y, y0, cs, ny)

def f_of(+b: U64) -> F64:
  F64{b}

def kg_due(+g: Kg, +r: Nat) -> Bool:
  Bool.and(Nat.is_le(16n, r), Nat.is_lt(Nat.mul(2n, r), kg_n(g)))

def dm_d(+x: B.Dm) -> Nat:
  B.Dm{+d, k} = x
  d

def dm_k(+x: B.Dm) -> U32:
  B.Dm{d, +k} = x
  k

type EV is Data:
  EV{ ia: U32, ib: U32, ic: U32, a: QP, b: QP, c: QP, x0: F64, x1: F64, y0: F64, y1: F64 }

type VN is Type:
  VN{ m: Array<U64>, a: U64, c: U64, x: U64 }

type AB is Type:
  AB{ m: Array<U64>, ok: Bool }

type BV is Type:
  BV{ m: Array<U64>, blk: Bool, cs: List<&2, U32> }

type MG is Type:
  MG{ m: Array<U64>, g: Kg }

type WL is Type:
  WL{ m: Array<U64>, xs: List<&2, U32> }

type AC is Type:
  AC{ m: Array<U64>, done: Bool, g: Kg, st: List<&2, U32>, r: Nat, acc: List<&2, Tri>, alive: U32, prog: Bool }

def apt(+ps: ByteBuf, +i: U32) -> QP:
  +o = U32.mul(i, 3)
  QP{U64.to_nat(ByteBuf.get_u64_le(ps, U32.add(o, 2))), f_of(ByteBuf.get_u64_le(ps, o)), f_of(ByteBuf.get_u64_le(ps, U32.add(o, 1)))}

def aid(+ps: ByteBuf, +i: U32) -> Nat:
  U64.to_nat(ByteBuf.get_u64_le(ps, U32.add(U32.mul(i, 3), 2)))

def atri(+ps: ByteBuf, +a: U32, +b: U32, +c: U32) -> Tri:
  Tri{aid(ps, a), aid(ps, b), aid(ps, c)}

def u_seq(n: Nat, +b: U32) -> List<&2, U32>:
  match n:
    case 0n: []
    case 1n+m: b <> u_seq(m, U32.add(b, 1))

def aqis(js: List<&2, U32>, +ps: ByteBuf) -> List<&2, QI>:
  match js:
    case []: []
    case +j <> t:
      +o = U32.mul(j, 3)
      QI{U32.to_nat(j), f_of(ByteBuf.get_u64_le(ps, o)), f_of(ByteBuf.get_u64_le(ps, U32.add(o, 1)))} <> aqis(t, ps)

def ps_go(xs: List<&2, QP>, b: ByteBuf) -> ByteBuf:
  match xs:
    case []: b
    case q <> t:
      QP{id, x, y} = q
      ps_go(t, ByteBuf.push_u64_le(ByteBuf.push_u64_le(ByteBuf.push_u64_le(b, F64.bits(x)), F64.bits(y)), U64.from_nat(id)))

def ps_of(+p: Pg, +k: U32) -> ByteBuf:
  ps_go(B.tb_list(QP, pg_pts(p)), ByteBuf.with_cap(U32.mul(k, 24)))

def nfill(xs: List<&2, Nat>, +i: U32, +o: U32, m: Array<U64>) -> Array<U64>:
  match xs:
    case []: m
    case +x <> t: nfill(t, U32.add(i, 1), o, Array.set(U64, m, U32.add(U32.mul(i, 4), o), U64.from_nat(x)))

def am_of(+p: Pg, +d: Nat) -> Array<U64>:
  nfill(B.tb_list(Nat, pg_pv(p)), 0, 1, nfill(B.tb_list(Nat, pg_nx(p)), 0, 0, Array.new(U64, d, 0u64)))

def vn_3(r: Array<U64> & U64, +a: U64, +c: U64) -> VN:
  (m, x) = r
  VN{m, a, c, x}

def vn_2(r: Array<U64> & U64, +a: U64, +b4: U32) -> VN:
  (m, c) = r
  vn_3(Array.get(U64, m, U32.add(b4, 2)), a, c)

def vn_1(r: Array<U64> & U64, +b4: U32) -> VN:
  (m, a) = r
  vn_2(Array.get(U64, m, b4), a, b4)

def vn_of(m: Array<U64>, +b: U32) -> VN:
  +b4 = U32.mul(b, 4)
  vn_1(Array.get(U64, m, U32.add(b4, 1)), b4)

def ulk(m: Array<U64>, +a: U32, +b: U32, +c: U32) -> Array<U64>:
  Array.set(U64, Array.set(U64, Array.set(U64, m, U32.mul(a, 4), U32.to_u64(c)), U32.add(U32.mul(c, 4), 1), U32.to_u64(a)), U32.add(U32.mul(b, 4), 2), 1u64)

def ke_in(+t: EV, +x: F64, +y: F64) -> Bool:
  EV{ia, ib, ic, a, b, c, +x0, +x1, +y0, +y1} = t
  Bool.and(Bool.and(F64.is_le(x0, x), F64.is_le(x, x1)), Bool.and(F64.is_le(y0, y), F64.is_le(y, y1)))

def kc_sk(sk: Bool, +a: QP, +b: QP, +c: QP, +q: QP) -> Bool:
  match sk:
    case True{}: False{}
    case False{}: Bool.or(Bool.or(same(q, a), Bool.or(same(q, b), same(q, c))), in_tri(a, b, c, q))

def kc_in(inb: Bool, +t: EV, +j: U32, +x: F64, +y: F64) -> Bool:
  match inb:
    case False{}: False{}
    case True{}:
      EV{+ia, +ib, +ic, +a, +b, +c, x0, x1, y0, y1} = t
      kc_sk(Bool.or(U32.is_eq(j, ia), Bool.or(U32.is_eq(j, ib), U32.is_eq(j, ic))), a, b, c, QP{U32.to_nat(j), x, y})

def ke_hit(+t: EV, +es: ByteBuf, +i: U32) -> Bool:
  +o = U32.mul(i, 3)
  +x = f_of(ByteBuf.get_u64_le(es, U32.add(o, 1)))
  +y = f_of(ByteBuf.get_u64_le(es, U32.add(o, 2)))
  kc_in(ke_in(t, x, y), t, U64.to_u32(ByteBuf.get_u64_le(es, o)), x, y)

def ke_add(h: Bool, +es: ByteBuf, +i: U32, acc: List<&2, U32>) -> List<&2, U32>:
  match h:
    case False{}: acc
    case True{}: U64.to_u32(ByteBuf.get_u64_le(es, U32.mul(i, 3))) <> acc

def ke_cs(f: Nat, +es: ByteBuf, +t: EV, +i: U32, acc: List<&2, U32>) -> List<&2, U32>:
  match f:
    case 0n: acc
    case 1n+n: ke_cs(n, es, t, U32.add(i, 1), ke_add(ke_hit(t, es, i), es, i, acc))

def ke_row(+g: Kg, +t: EV, +cx0: Nat, +cx1: Nat, +cy: Nat) -> List<&2, U32>:
  Kg{x0, y0, cs, +nx, ny, n, +off, +es} = g
  +r0 = Nat.mul(cy, nx)
  +s = ByteBuf.get_u64_le(off, u(Nat.add(r0, cx0)))
  +e = ByteBuf.get_u64_le(off, u(Nat.add(Nat.add(r0, cx1), 1n)))
  ke_cs(U64.to_nat(U64.sub(e, s)), es, t, U64.to_u32(s), [])

def bc_co(co: Bool, +q: QP, +a: QP, +b: QP, +c: QP, +ps: ByteBuf, +pj: U64, +nj: U64) -> Bool:
  match co:
    case False{}: True{}
    case True{}:
      +pn = apt(ps, U64.to_u32(pj))
      +nn = apt(ps, U64.to_u32(nj))
      Bool.or(Bool.and(same(q, a), Bool.or(ang_in(a, b, c, pn), ang_in(a, b, c, nn))),
        Bool.or(Bool.and(same(q, b), Bool.or(ang_in(b, c, a, pn), ang_in(b, c, a, nn))),
          Bool.and(same(q, c), Bool.or(ang_in(c, a, b, pn), ang_in(c, a, b, nn)))))

def bc_blk(v: VN, t: List<&2, U32>, +ps: ByteBuf, +a: QP, +b: QP, +c: QP, +j: U32) -> BV:
  VN{m, +pj, +nj, +rj} = v
  +q = apt(ps, j)
  BV{m, Bool.and(U64.is_zero(rj), bc_co(Bool.or(same(q, a), Bool.or(same(q, b), same(q, c))), q, a, b, c, ps, pj, nj)), t}

def bc_go(f: Nat, st: BV, +ps: ByteBuf, +a: QP, +b: QP, +c: QP) -> AB:
  match f:
    case 0n:
      BV{m, blk, cs} = st
      AB{m, Bool.not(blk)}
    case 1n+n:
      match st:
        case BV{m, blk, cs}:
          match blk:
            case True{}: AB{m, False{}}
            case False{}:
              match cs:
                case []: AB{m, True{}}
                case +j <> t: bc_go(n, bc_blk(vn_of(m, j), t, ps, a, b, c, j), ps, a, b, c)

def bc_run(+cs: List<&2, U32>, m: Array<U64>, +ps: ByteBuf, +t: EV) -> AB:
  EV{ia, ib, ic, +a, +b, +c, x0, x1, y0, y1} = t
  bc_go(Nat.add(List.length(&2, U32, cs), 1n), BV{m, False{}, cs}, ps, a, b, c)

def kb_go(f: Nat, st: AB, +g: Kg, +ps: ByteBuf, +t: EV, +cx0: Nat, +cx1: Nat, +cy: Nat) -> AB:
  match f:
    case 0n: st
    case 1n+n:
      match st:
        case AB{m, ok}:
          match ok:
            case False{}: AB{m, False{}}
            case True{}: kb_go(n, bc_run(ke_row(g, t, cx0, cx1, cy), m, ps, t), g, ps, t, cx0, cx1, Nat.add(cy, 1n))

def at_cv(cv: Bool, m: Array<U64>, +g: Kg, +ps: ByteBuf, +t: EV) -> AB:
  match cv:
    case False{}: AB{m, False{}}
    case True{}:
      EV{ia, ib, ic, a, b, c, +x0, +x1, +y0, +y1} = t
      +cy0 = kg_cy(g, y0)
      kb_go(Nat.add(Nat.sub(kg_cy(g, y1), cy0), 1n), AB{m, True{}}, g, ps, t, kg_cx(g, x0), kg_cx(g, x1), cy0)

def at_ev(m: Array<U64>, +g: Kg, +ps: ByteBuf, +ia: U32, +ib: U32, +ic: U32) -> AB:
  +a = apt(ps, ia)
  +b = apt(ps, ib)
  +c = apt(ps, ic)
  +x0 = F64.min(qx(a), F64.min(qx(b), qx(c)))
  +x1 = F64.max(qx(a), F64.max(qx(b), qx(c)))
  +y0 = F64.min(qy(a), F64.min(qy(b), qy(c)))
  +y1 = F64.max(qy(a), F64.max(qy(b), qy(c)))
  at_cv(sgp(ori(a, b, c)), m, g, ps, EV{ia, ib, ic, a, b, c, x0, x1, y0, y1})

def at_live(live: Bool, m: Array<U64>, +g: Kg, +ps: ByteBuf, +ia: U32, +ib: U32, +ic: U32) -> AB:
  match live:
    case False{}: AB{m, False{}}
    case True{}: at_ev(m, g, ps, ia, ib, ic)

def at_vn(v: VN, +g: Kg, +ps: ByteBuf, +ib: U32) -> AB:
  VN{m, +a, +c, +x} = v
  at_live(U64.is_zero(x), m, g, ps, U64.to_u32(a), ib, U64.to_u32(c))

def wk_go(f: Nat, r: Array<U64> & U64, acc: List<&2, U32>) -> WL:
  match f:
    case 0n:
      (m, i) = r
      WL{m, List.reverse(&2, U32, acc)}
    case 1n+n:
      (m, +i) = r
      +j = U64.to_u32(i)
      wk_go(n, Array.get(U64, m, U32.mul(j, 4)), j <> acc)

def walk_a(m: Array<U64>, +r: Nat, +i: U32) -> WL:
  wk_go(r, {(m, U32.to_u64(i)) : Array<U64> & U64}, [])

def mg_wl(w: WL, +ps: ByteBuf) -> MG:
  WL{m, +xs} = w
  MG{m, kg_of(aqis(xs, ps))}

def kg_re_a(re: Bool, m: Array<U64>, g: Kg, +ps: ByteBuf, +r: Nat, +i: U32) -> MG:
  match re:
    case False{}: MG{m, g}
    case True{}: mg_wl(walk_a(m, r, i), ps)

def ac_wk(w: WL, +done: Bool, g: Kg, +r: Nat, acc: List<&2, Tri>, +alive: U32) -> AC:
  WL{m, xs} = w
  AC{m, done, g, xs, r, acc, alive, False{}}

def ac_mg(x: MG, +last: Bool, st: List<&2, U32>, +r: Nat, acc: List<&2, Tri>, +alive: U32) -> AC:
  MG{m, g} = x
  AC{m, last, g, st, r, acc, alive, True{}}

def ac_cut(ear: Bool, m: Array<U64>, +g: Kg, +ps: ByteBuf, +a: U32, +b: U32, +c: U32, t: List<&2, U32>, +r: Nat, acc: List<&2, Tri>, +alive: U32, +prog: Bool, +last: Bool) -> AC:
  match ear:
    case False{}: AC{m, last, g, t, r, acc, alive, prog}
    case True{}:
      +r2 = Nat.sub(r, 1n)
      ac_mg(kg_re_a(kg_due(g, r2), ulk(m, a, b, c), g, ps, r2, a), last, a <> c <> t, r2, atri(ps, a, b, c) <> acc, a)

def ac_ear(e: AB, +g: Kg, +ps: ByteBuf, +a: U32, +b: U32, +c: U32, t: List<&2, U32>, +r: Nat, acc: List<&2, Tri>, +alive: U32, +prog: Bool, +last: Bool) -> AC:
  AB{m, ear} = e
  ac_cut(ear, m, g, ps, a, b, c, t, r, acc, alive, prog, last)

def ac_test(sk: Bool, +last: Bool, m: Array<U64>, +g: Kg, +ps: ByteBuf, +ia: U32, +ib: U32, +ic: U32) -> AB:
  match sk:
    case True{}: AB{m, last}
    case False{}: at_ev(m, g, ps, ia, ib, ic)

def ac_vn(v: VN, +g: Kg, +ps: ByteBuf, +b: U32, t: List<&2, U32>, +r: Nat, acc: List<&2, Tri>, +alive: U32, +prog: Bool) -> AC:
  VN{m, +pa, +pc, +x} = v
  +a = U64.to_u32(pa)
  +c = U64.to_u32(pc)
  +g0 = Bool.not(U64.is_zero(x))
  +last = Bool.and(Bool.not(g0), Nat.is_le(r, 3n))
  ac_ear(ac_test(Bool.or(g0, last), last, m, g, ps, a, b, c), g, ps, a, b, c, t, r, acc, alive, prog, last)

def ac_go(f: Nat, s: AC, +ps: ByteBuf) -> List<&2, Tri>:
  match f:
    case 0n:
      AC{m, done, g, st, r, acc, alive, prog} = s
      acc
    case 1n+n:
      match s:
        case AC{m, done, g, st, +r, acc, +alive, +prog}:
          match done:
            case True{}: acc
            case False{}:
              match st:
                case []: ac_go(n, ac_wk(walk_a(m, r, alive), Bool.not(prog), g, r, acc, alive), ps)
                case +b <> t: ac_go(n, ac_vn(vn_of(m, b), g, ps, b, t, r, acc, alive, prog), ps)

def ac_run(m: Array<U64>, +ps: ByteBuf, +r: Nat) -> List<&2, Tri>:
  ac_go(Nat.add(Nat.mul(8n, r), 64n), AC{m, False{}, kg_of(aqis(u_seq(r, 0), ps)), u_seq(r, 0), r, [], 0, True{}}, ps)

def tp_go(ok: Bool, +p: Pg, +r: Nat) -> List<&2, Tri>:
  match ok:
    case False{}: []
    case True{}:
      +dm = B.dims(u(r))
      ac_run(am_of(p, Nat.add(dm_d(dm), 2n)), ps_of(p, dm_k(dm)), r)

def ring_links(n: Nat, +b: Nat, +i: Nat, +len: Nat) -> List<&2, Nat>:
  match n:
    case 0n: []
    case 1n+m: Nat.add(b, Bool.pick(Nat, Nat.is_eq(Nat.add(i, 1n), len), 0n, Nat.add(i, 1n))) <> ring_links(m, b, Nat.add(i, 1n), len)

def ring_backs(n: Nat, +b: Nat, +i: Nat, +len: Nat) -> List<&2, Nat>:
  match n:
    case 0n: []
    case 1n+m: Nat.add(b, Bool.pick(Nat, Nat.is_eq(i, 0n), Nat.sub(len, 1n), Nat.sub(i, 1n))) <> ring_backs(m, b, Nat.add(i, 1n), len)

def rings_nx(rs: List<&2, List<&2, QP>>, +b: Nat) -> List<&2, Nat>:
  match rs:
    case []: []
    case +r <> t:
      +n = List.length(&2, QP, r)
      List.append(&2, Nat, ring_links(n, b, 0n, n), rings_nx(t, Nat.add(b, n)))

def rings_pv(rs: List<&2, List<&2, QP>>, +b: Nat) -> List<&2, Nat>:
  match rs:
    case []: []
    case +r <> t:
      +n = List.length(&2, QP, r)
      List.append(&2, Nat, ring_backs(n, b, 0n, n), rings_pv(t, Nat.add(b, n)))

def rep_b(n: Nat, +x: Bool) -> List<&2, Bool>:
  match n:
    case 0n: []
    case 1n+m: x <> rep_b(m, x)

def rep_n(n: Nat, +x: Nat) -> List<&2, Nat>:
  match n:
    case 0n: []
    case 1n+m: x <> rep_n(m, x)

def rep_q(n: Nat, +x: QP) -> List<&2, QP>:
  match n:
    case 0n: []
    case 1n+m: x <> rep_q(m, x)

def cat_q(rs: List<&2, List<&2, QP>>) -> List<&2, QP>:
  match rs:
    case []: []
    case r <> t: List.append(&2, QP, r, cat_q(t))

def maxx_i(xs: List<&2, QP>, +i: Nat, +bi: Nat, +bx: F64) -> Nat:
  match xs:
    case []: bi
    case +p <> t:
      +b = F64.is_lt(bx, qx(p))
      maxx_i(t, Nat.add(i, 1n), Bool.pick(Nat, b, i, bi), Bool.pick(F64, b, qx(p), bx))

def sep_b(ab: Bool, +m: QP, +q: QP, +a: QP, +b: QP) -> Bool:
  match ab:
    case True{}: True{}
    case False{}:
      +s3 = ori(a, b, m)
      +s4 = ori(a, b, q)
      Bool.or(Bool.and(sgp(s3), sgp(s4)), Bool.and(sgn(s3), sgn(s4)))

def sep(+m: QP, +q: QP, +a: QP, +b: QP) -> Bool:
  +s1 = ori(m, q, a)
  +s2 = ori(m, q, b)
  sep_b(Bool.or(Bool.and(sgp(s1), sgp(s2)), Bool.and(sgn(s1), sgn(s2))), m, q, a, b)

def seg_cl2(t: Bool, +m: QP, +q: QP, +a: QP, +b: QP) -> Bool:
  match t:
    case True{}: True{}
    case False{}: sep(m, q, a, b)

type FV is Data:
  FV{ ps: ByteBuf, sn: ByteBuf, md: ByteBuf, mn: U32, n: Nat, go: ByteBuf, gi: ByteBuf }

type GC is Data:
  GC{ off: ByteBuf, ix: ByteBuf }

type IB is Data:
  IB{ pv: Bool, x0: Nat, x1: Nat, y0: Nat, y1: Nat }

def ix_push(xs: List<&2, Nat>, b: ByteBuf) -> ByteBuf:
  match xs:
    case []: b
    case x <> t: ix_push(t, ByteBuf.push_u64_le(b, U64.from_nat(x)))

def gc_go(f: Nat, +g: Gr, +c: Nat, +k: U64, off: ByteBuf, ix: ByteBuf) -> GC:
  match f:
    case 0n: GC{ByteBuf.push_u64_le(off, k), ix}
    case 1n+m:
      +es = g_cell(g, c)
      gc_go(m, g, Nat.add(c, 1n), U64.add(k, U64.from_nat(List.length(&2, Nat, es))), ByteBuf.push_u64_le(off, k), ix_push(es, ix))

def sn_go(xs: List<&2, Nat>, b: ByteBuf) -> ByteBuf:
  match xs:
    case []: b
    case x <> t: sn_go(t, ByteBuf.push_u64_le(b, U64.from_nat(x)))

def md_bb(xs: List<&2, U64>, b: ByteBuf) -> ByteBuf:
  match xs:
    case []: b
    case x <> t: md_bb(t, ByteBuf.push_u64_le(b, x))

def md_ins_rev(xs: List<&2, U64>, acc: List<&2, U64>) -> List<&2, U64>:
  match xs:
    case []: acc
    case h <> t: md_ins_rev(t, h <> acc)

def md_ins_go(xs: List<&2, U64>, lt: Bool, +h: U64, +x: U64, acc: List<&2, U64>) -> List<&2, U64>:
  match xs:
    case []:
      match lt:
        case True{}: md_ins_rev(acc, x <> (h <> []))
        case False{}: md_ins_rev(h <> acc, [x])
    case +h2 <> t2:
      match lt:
        case True{}: md_ins_rev(acc, x <> (h <> (h2 <> t2)))
        case False{}: md_ins_go(t2, U64.is_lt(x, h2), h2, x, h <> acc)

def md_ins(xs: List<&2, U64>, +x: U64) -> List<&2, U64>:
  match xs:
    case []: [x]
    case +h <> t: md_ins_go(t, U64.is_lt(x, h), h, x, [])

def md_go(f: Nat, hit: Bool, z: Bool, +md: ByteBuf, +lo: U32, +hi: U32, +x: U64) -> Bool:
  match f:
    case 0n: hit
    case 1n+k:
      match hit:
        case True{}: True{}
        case False{}:
          match z:
            case False{}: False{}
            case True{}:
              +mid = U32.add(lo, U32.shr(U32.sub(hi, lo)))
              +v = ByteBuf.get_u64_le(md, mid)
              +lt = U64.is_lt(v, x)
              +nlo = Bool.pick(U32, lt, U32.add(mid, 1), lo)
              +nhi = Bool.pick(U32, lt, hi, mid)
              md_go(k, U64.is_eq(v, x), U32.is_lt(nlo, nhi), md, nlo, nhi, x)

def md_has(+md: ByteBuf, +mn: U32, +e: Nat) -> Bool:
  md_go(40n, False{}, U32.is_lt(0, mn), md, 0, mn, U64.from_nat(e))

def seg_fast(fast: Bool, +ps: ByteBuf, +sn: ByteBuf, +p: Pg, +m: QP, +q: QP, +ea: Nat) -> Bool:
  match fast:
    case True{}:
      +a = apt(ps, u(ea))
      +b = apt(ps, U64.to_u32(ByteBuf.get_u64_le(sn, u(ea))))
      seg_cl2(Bool.or(same(a, m), Bool.or(same(b, m), Bool.or(same(a, q), same(b, q)))), m, q, a, b)
    case False{}:
      +a = pt(p, ea)
      +b = pt(p, nxt(p, ea))
      seg_cl2(Bool.or(same(a, m), Bool.or(same(b, m), Bool.or(same(a, q), same(b, q)))), m, q, a, b)

def all_clear_zz(es: List<&2, Nat>, zz: Bool, +ps: ByteBuf, +sn: ByteBuf, +md: ByteBuf, +mn: U32, +n: Nat, +p: Pg, +m: QP, +q: QP) -> Bool:
  match es:
    case []: zz
    case +e <> t:
      match zz:
        case False{}: False{}
        case True{}: all_clear_zz(t, seg_fast(Bool.and(Nat.is_lt(e, n), Bool.not(md_has(md, mn, e))), ps, sn, p, m, q, e), ps, sn, md, mn, n, p, m, q)

def all_clear(es: List<&2, Nat>, +fv: FV, +p: Pg, +m: QP, +q: QP) -> Bool:
  FV{+ps, +sn, +md, +mn, +n, go, gi} = fv
  all_clear_zz(es, True{}, ps, sn, md, mn, n, p, m, q)

def gr_with(g: Gr, +c: B.Tb<&2, List<&2, Nat>>) -> Gr:
  Gr{x0, y0, cs, nx, ny, cells} = g
  Gr{x0, y0, cs, nx, ny, c}

def g_cs(+g: Gr) -> F64:
  Gr{x0, y0, cs, nx, ny, cells} = g
  cs

def vis_l(ok: Bool, +fv: FV, +p: Pg, +longs: List<&2, Nat>, +m: QP, +q: QP) -> Bool:
  match ok:
    case False{}: False{}
    case True{}: all_clear(longs, fv, p, m, q)

def vis_b(ok: Bool, +fv: FV, +p: Pg, +g: Gr, +bg: B.Tb<&2, List<&2, Nat>>, +longs: List<&2, Nat>, +m: QP, +q: QP, +x0: F64, +x1: F64, +y0: F64, +y1: F64) -> Bool:
  match ok:
    case False{}: False{}
    case True{}: vis_l(all_clear(band(gr_with(g, bg), m, q, x0, x1, y0, y1), fv, p, m, q), fv, p, longs, m, q)

def vc_es(f: Nat, zz: Bool, +ix: ByteBuf, +j: U32, +ps: ByteBuf, +sn: ByteBuf, +md: ByteBuf, +mn: U32, +n: Nat, +p: Pg, +m: QP, +q: QP) -> Bool:
  match f:
    case 0n: zz
    case 1n+k:
      match zz:
        case False{}: False{}
        case True{}:
          +e = U64.to_nat(ByteBuf.get_u64_le(ix, j))
          vc_es(k, seg_fast(Bool.and(Nat.is_lt(e, n), Bool.not(md_has(md, mn, e))), ps, sn, p, m, q, e), ix, U32.add(j, 1), ps, sn, md, mn, n, p, m, q)

def vc_cells(f: Nat, zz: Bool, +rt: Bool, +ps: ByteBuf, +sn: ByteBuf, +md: ByteBuf, +mn: U32, +n: Nat, +go: ByteBuf, +gi: ByteBuf, +p: Pg, +m: QP, +q: QP, +nx: Nat, +cy: Nat, +cx: Nat) -> Bool:
  match f:
    case 0n: zz
    case 1n+k:
      match zz:
        case False{}: False{}
        case True{}:
          +c = u(Nat.add(Nat.mul(cy, nx), cx))
          +j0 = ByteBuf.get_u64_le(go, c)
          +j1 = ByteBuf.get_u64_le(go, U32.add(c, 1))
          +r = vc_es(U64.to_nat(U64.sub(j1, j0)), True{}, gi, U64.to_u32(j0), ps, sn, md, mn, n, p, m, q)
          vc_cells(k, r, rt, ps, sn, md, mn, n, go, gi, p, m, q, nx, cy, Bool.pick(Nat, rt, Nat.add(cx, 1n), Nat.sub(cx, 1n)))

def vc_lo(ok: Bool, +rt: Bool, +g: Gr, +ps: ByteBuf, +sn: ByteBuf, +md: ByteBuf, +mn: U32, +n: Nat, +go: ByteBuf, +gi: ByteBuf, +p: Pg, +m: QP, +q: QP, +lo: Nat, +hi: Nat, +cy: Nat) -> Bool:
  match ok:
    case False{}: True{}
    case True{}: vc_cells(Nat.add(Nat.sub(hi, lo), 1n), True{}, rt, ps, sn, md, mn, n, go, gi, p, m, q, g_nx(g), cy, Bool.pick(Nat, rt, lo, hi))

def vc_row(ok: Bool, +rt: Bool, +g: Gr, +ps: ByteBuf, +sn: ByteBuf, +md: ByteBuf, +mn: U32, +n: Nat, +go: ByteBuf, +gi: ByteBuf, +p: Pg, +m: QP, +q: QP, +ya: F64, +yb: F64, +cx0: Nat, +cx1: Nat, +cy: Nat) -> Bool:
  match ok:
    case False{}: True{}
    case True{}:
      +dx = F64.sub(qx(q), qx(m))
      +dy = F64.sub(qy(q), qy(m))
      +flat = F64.is_eq(dy, 0.0f64)
      +ta = Bool.pick(F64, flat, 0.0f64, bn_t(ya, qy(m), dy))
      +tb = Bool.pick(F64, flat, 1.0f64, bn_t(yb, qy(m), dy))
      +xa = F64.add(qx(m), F64.mul(ta, dx))
      +xb = F64.add(qx(m), F64.mul(tb, dx))
      +lo = Nat.max(cx0, nsub2(g_cx(g, F64.min(xa, xb))))
      +hi = Nat.min(cx1, Nat.add(g_cx(g, F64.max(xa, xb)), 2n))
      vc_lo(Nat.is_le(lo, hi), rt, g, ps, sn, md, mn, n, go, gi, p, m, q, lo, hi, cy)

def vc_rows(f: Nat, zz: Bool, +up: Bool, +rt: Bool, +g: Gr, +ps: ByteBuf, +sn: ByteBuf, +md: ByteBuf, +mn: U32, +n: Nat, +go: ByteBuf, +gi: ByteBuf, +p: Pg, +m: QP, +q: QP, +cx0: Nat, +cx1: Nat, +cy: Nat) -> Bool:
  match f:
    case 0n: zz
    case 1n+k:
      match zz:
        case False{}: False{}
        case True{}:
          +cs = g_cw(g)
          +fy = U64.to_f64(U64.from_nat(cy))
          +ya = F64.max(F64.add(g_y0(g), F64.mul(F64.sub(fy, 2.0f64), cs)), F64.min(qy(m), qy(q)))
          +yb = F64.min(F64.add(g_y0(g), F64.mul(F64.add(fy, 3.0f64), cs)), F64.max(qy(m), qy(q)))
          +r = vc_row(F64.is_le(ya, yb), rt, g, ps, sn, md, mn, n, go, gi, p, m, q, ya, yb, cx0, cx1, cy)
          vc_rows(k, r, up, rt, g, ps, sn, md, mn, n, go, gi, p, m, q, cx0, cx1, Bool.pick(Nat, up, Nat.add(cy, 1n), Nat.sub(cy, 1n)))

def vc_band(+g: Gr, +fv: FV, +p: Pg, +m: QP, +q: QP, +x0: F64, +x1: F64, +y0: F64, +y1: F64) -> Bool:
  FV{+ps, +sn, +md, +mn, +n, +go, +gi} = fv
  +cx0 = g_cx(g, x0)
  +cx1 = g_cx(g, x1)
  +cy0 = g_cy(g, y0)
  +cy1 = g_cy(g, y1)
  +up = F64.is_le(qy(m), qy(q))
  +rt = F64.is_le(qx(m), qx(q))
  vc_rows(Nat.add(Nat.sub(cy1, cy0), 1n), True{}, up, rt, g, ps, sn, md, mn, n, go, gi, p, m, q, cx0, cx1, Bool.pick(Nat, up, cy0, cy1))

def visible(+fv: FV, +p: Pg, +g: Gr, +bg: B.Tb<&2, List<&2, Nat>>, +longs: List<&2, Nat>, +im: Nat, +iq: Nat) -> Bool:
  +m = pt(p, im)
  +q = pt(p, iq)
  +x0 = F64.min(qx(m), qx(q))
  +x1 = F64.max(qx(m), qx(q))
  +y0 = F64.min(qy(m), qy(q))
  +y1 = F64.max(qy(m), qy(q))
  +e = g_cs(g)
  vis_b(vc_band(g, fv, p, m, q, F64.sub(x0, e), F64.add(x1, e), F64.sub(y0, e), F64.add(y1, e)), fv, p, g, bg, longs, m, q, x0, x1, y0, y1)

def dc_cmp_go(+a: DC, +b: DC) -> B.Sgn:
  DC{+da, ia} = a
  DC{+db, ib} = b
  B.sgn_pick(F64.is_lt(da, db), F64.is_lt(db, da))

def dc_cmp(a: DC, b: DC) -> B.Sgn:
  dc_cmp_go(a, b)

def so_dc(s: B.So<&2, DC>) -> List<&2, DC>:
  B.So{ok, xs} = s
  xs

def d2(+a: QP, +b: QP) -> F64:
  +dx = F64.sub(qx(a), qx(b))
  +dy = F64.sub(qy(a), qy(b))
  F64.add(F64.mul(dx, dx), F64.mul(dy, dy))

def cands(js: List<&2, Nat>, +p: Pg, +m: QP) -> List<&2, DC>:
  match js:
    case []: []
    case +j <> t:
      Pg{+pts, nx, pv, +dup, +main} = p
      +ok = Bool.and(B.tb_get(Bool, main, u(j)), Bool.not(B.tb_get(Bool, dup, u(j))))
      +rest = cands(t, p, m)
      Bool.pick(List<&2, DC>, ok, DC{d2(B.tb_get(QP, pts, u(j)), m), j} <> rest, rest)

def dc_i(c: DC) -> Nat:
  DC{d, i} = c
  i

def ib_in(+b: IB, +cx: Nat, +cy: Nat) -> Bool:
  IB{+pv, +x0, +x1, +y0, +y1} = b
  Bool.and(pv, Bool.and(Bool.and(Nat.is_le(x0, cx), Nat.is_le(cx, x1)), Bool.and(Nat.is_le(y0, cy), Nat.is_le(cy, y1))))

def fv_try(sk: Bool, +fv: FV, +p: Pg, +g: Gr, +bg: B.Tb<&2, List<&2, Nat>>, +longs: List<&2, Nat>, +im: Nat, +j: Nat) -> Nat:
  match sk:
    case True{}: 0n
    case False{}: Bool.pick(Nat, visible(fv, p, g, bg, longs, im, j), Nat.add(j, 1n), 0n)

def first_vis(cs: List<&2, DC>, +fv: FV, +p: Pg, +g: Gr, +bg: B.Tb<&2, List<&2, Nat>>, +longs: List<&2, Nat>, +im: Nat, +ib: IB, +r: Nat) -> Nat:
  match cs:
    case []: r
    case +c <> t:
      match r:
        case 0n:
          +j = dc_i(c)
          +w = pt(p, j)
          first_vis(t, fv, p, g, bg, longs, im, ib, fv_try(ib_in(ib, g_cx(g, qx(w)), g_cy(g, qy(w))), fv, p, g, bg, longs, im, j))
        case 1n+j: Nat.add(j, 1n)

def bg_row(f: Nat, +g: Gr, +bg: B.Tb<&2, List<&2, Nat>>, +cx: Nat, +cy: Nat, +e: Nat) -> B.Tb<&2, List<&2, Nat>>:
  match f:
    case 0n: bg
    case 1n+m:
      +i = u(Nat.add(Nat.mul(cy, g_nx(g)), cx))
      bg_row(m, g, B.tb_set(List<&2, Nat>, bg, i, e <> B.tb_get(List<&2, Nat>, bg, i)), Nat.add(cx, 1n), cy, e)

def bg_box(f: Nat, +g: Gr, +bg: B.Tb<&2, List<&2, Nat>>, +cx0: Nat, +w: Nat, +cy: Nat, +e: Nat) -> B.Tb<&2, List<&2, Nat>>:
  match f:
    case 0n: bg
    case 1n+m: bg_box(m, g, bg_row(w, g, bg, cx0, cy, e), cx0, w, Nat.add(cy, 1n), e)

def bg_add(+g: Gr, +bg: B.Tb<&2, List<&2, Nat>>, +a: QP, +b: QP, +e: Nat) -> B.Tb<&2, List<&2, Nat>>:
  +cx0 = g_cx(g, F64.min(qx(a), qx(b)))
  +cx1 = g_cx(g, F64.max(qx(a), qx(b)))
  +cy0 = g_cy(g, F64.min(qy(a), qy(b)))
  +cy1 = g_cy(g, F64.max(qy(a), qy(b)))
  bg_box(Nat.add(Nat.sub(cy1, cy0), 1n), g, bg, cx0, Nat.add(Nat.sub(cx1, cx0), 1n), cy0, e)

def win_find(f: Nat, +fv: FV, +p: Pg, +g: Gr, +bg: B.Tb<&2, List<&2, Nat>>, +longs: List<&2, Nat>, +im: Nat, +k: F64, +ib: IB, +r: Nat) -> Nat:
  match f:
    case 0n: r
    case 1n+m:
      match r:
        case 0n:
          +q = pt(p, im)
          +x0 = F64.sub(qx(q), k)
          +x1 = F64.add(qx(q), k)
          +y0 = F64.sub(qy(q), k)
          +y1 = F64.add(qy(q), k)
          win_find(m, fv, p, g, bg, longs, im, F64.mul(k, 2.0f64), IB{True{}, g_cx(g, x0), g_cx(g, x1), g_cy(g, y0), g_cy(g, y1)},
            first_vis(so_dc(B.msort(~DC, ~dc_cmp, cands(near(g, x0, x1, y0, y1), p, q))),
              fv, p, g, bg, longs, im, ib, 0n))
        case 1n+j: Nat.add(j, 1n)

def splice(p: Pg, +ip: Nat, +im: Nat, +s: Nat) -> Pg:
  Pg{+pts, +nx, +pv, +dup, +main} = p
  +pn = B.tb_get(Nat, nx, u(ip))
  +mp = B.tb_get(Nat, pv, u(im))
  +m2 = s
  +p2 = Nat.add(s, 1n)
  +pts2 = B.tb_set(QP, B.tb_set(QP, pts, u(m2), B.tb_get(QP, pts, u(im))), u(p2), B.tb_get(QP, pts, u(ip)))
  +nx2 = B.tb_set(Nat, B.tb_set(Nat, B.tb_set(Nat, B.tb_set(Nat, nx, u(ip), im), u(mp), m2), u(m2), p2), u(p2), pn)
  +pv2 = B.tb_set(Nat, B.tb_set(Nat, B.tb_set(Nat, B.tb_set(Nat, pv, u(im), ip), u(m2), mp), u(p2), m2), u(pn), p2)
  +dup2 = B.tb_set(Bool, B.tb_set(Bool, B.tb_set(Bool, B.tb_set(Bool, dup, u(ip), True{}), u(im), True{}), u(m2), True{}), u(p2), True{})
  Pg{pts2, nx2, pv2, dup2, main}

def set_main(n: Nat, +i: Nat, +main: B.Tb<&2, Bool>) -> B.Tb<&2, Bool>:
  match n:
    case 0n: main
    case 1n+m: set_main(m, Nat.add(i, 1n), B.tb_set(Bool, main, u(i), True{}))

def pg_main_on(p: Pg, +b: Nat, +n: Nat) -> Pg:
  Pg{pts, nx, pv, dup, +main} = p
  Pg{pts, nx, pv, dup, set_main(n, b, main)}

def q_nth(xs: List<&2, QP>, +i: Nat) -> QP:
  match xs:
    case []: QP{0n, 0.0f64, 0.0f64}
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: q_nth(t, j)

def hbs(rs: List<&2, List<&2, QP>>, +b: Nat) -> List<&2, HB>:
  match rs:
    case []: []
    case +r <> t:
      +n = List.length(&2, QP, r)
      +i = maxx_i(r, 0n, 0n, F64.neg(inf()))
      HB{b, n, qx(q_nth(r, i)), Nat.add(b, i)} <> hbs(t, Nat.add(b, n))

def hb_cmp_go(+a: HB, +b: HB) -> B.Sgn:
  HB{ba, na, +ma, ia} = a
  HB{bb, nb, +mb, ib} = b
  B.sgn_pick(F64.is_lt(mb, ma), F64.is_lt(ma, mb))

def hb_cmp(a: HB, b: HB) -> B.Sgn:
  hb_cmp_go(a, b)

def so_hb(s: B.So<&2, HB>) -> List<&2, HB>:
  B.So{ok, xs} = s
  xs

type BrSt is Data:
  BrSt{ ok: Bool, p: Pg, bg: B.Tb<&2, List<&2, Nat>>, md: List<&2, U64> }

def bridge_apply(found: Bool, +ip1: Nat, +b: Nat, +n: Nat, +im: Nat, +p: Pg, +g: Gr, +bg: B.Tb<&2, List<&2, Nat>>, +md: List<&2, U64>, +s: Nat) -> BrSt:
  match found:
    case False{}: BrSt{False{}, p, bg, md}
    case True{}:
      +ip = Nat.sub(ip1, 1n)
      +pn = nxt(p, ip)
      +p2 = pg_main_on(splice(p, ip, im, s), b, n)
      +bg2 = bg_add(g, bg_add(g, bg_add(g, bg, pt(p, ip), pt(p, im), ip), pt(p, im), pt(p, ip), s), pt(p, ip), pt(p, pn), Nat.add(s, 1n))
      BrSt{True{}, p2, bg2, md_ins(md, U64.from_nat(ip))}

def bridge_one(h: HB, +fv: FV, +p: Pg, +g: Gr, +bg: B.Tb<&2, List<&2, Nat>>, +longs: List<&2, Nat>, +md: List<&2, U64>, +s: Nat) -> BrSt:
  HB{+b, +n, mx, +im} = h
  +ip1 = win_find(64n, fv, p, g, bg, longs, im, F64.mul(g_cs(g), 1.0f64), IB{False{}, 0n, 0n, 0n, 0n}, 0n)
  bridge_apply(Bool.not(Nat.is_eq(ip1, 0n)), ip1, b, n, im, p, g, bg, md, s)

def bridge_all_zz(hs: List<&2, HB>, st: BrSt, +ps: ByteBuf, +sn: ByteBuf, +go: ByteBuf, +gi: ByteBuf, +n: Nat, +g: Gr, +longs: List<&2, Nat>, +s: Nat, +ok: Bool) -> List<&2, Pg>:
  match hs:
    case []:
      match st:
        case BrSt{sok, p, bg, md}:
          match sok:
            case True{}: [p]
            case False{}: []
    case h <> t:
      match st:
        case BrSt{sok, +p, +bg, +md}:
          match sok:
            case False{}: []
            case True{}:
              +mn = List.length(&2, U64, md)
              +fv = {FV{ps, sn, md_bb(md, ByteBuf.with_cap(U32.mul(u(Nat.add(mn, 1n)), 8))), u(mn), n, go, gi} : FV}
              bridge_all_zz(t, bridge_one(h, fv, p, g, bg, longs, md, s), ps, sn, go, gi, n, g, longs, Nat.add(s, 2n), ok)

def bridge_all(hs: List<&2, HB>, +ps: ByteBuf, +sn: ByteBuf, +n: Nat, +p: Pg, +g: Gr, +bg: B.Tb<&2, List<&2, Nat>>, +longs: List<&2, Nat>, +s: Nat, +ok: Bool, gc: GC) -> List<&2, Pg>:
  GC{+go, +gi} = gc
  bridge_all_zz(hs, BrSt{True{}, p, bg, []}, ps, sn, go, gi, n, g, longs, s, ok)

def long_edges(f: Nat, +p: Pg, +g: Gr, +i: Nat) -> List<&2, Nat>:
  match f:
    case 0n: []
    case 1n+m:
      +a = pt(p, i)
      +b = pt(p, nxt(p, i))
      +lg = F64.is_lt(F64.mul(g_cs(g), g_cs(g)), d2(a, b))
      +rest = long_edges(m, p, g, Nat.add(i, 1n))
      Bool.pick(List<&2, Nat>, lg, i <> rest, rest)

def pg_hd(xs: List<&2, Pg>, +d: Pg) -> Pg:
  match xs:
    case []: d
    case x <> t: x

def mk_pg(+a: B.Tb<&2, QP>, +b: B.Tb<&2, Nat>, +c: B.Tb<&2, Nat>, +e: B.Tb<&2, Bool>, +f: B.Tb<&2, Bool>) -> Pg:
  Pg{a, b, c, e, f}

def rep_l(n: Nat) -> List<&2, List<&2, Nat>>:
  match n:
    case 0n: []
    case 1n+m: [] <> rep_l(m)

def g_ny(+g: Gr) -> Nat:
  Gr{x0, y0, cs, nx, ny, cells} = g
  ny

def gc_of(+g: Gr, +n: Nat) -> GC:
  +nc = Nat.mul(g_nx(g), g_ny(g))
  gc_go(nc, g, 0n, 0u64, ByteBuf.with_cap(U32.mul(u(Nat.add(nc, 1n)), 8)), ByteBuf.with_cap(U32.mul(u(n), 8)))

def tri_poly_h(+o: List<&2, QP>, +hs: List<&2, List<&2, QP>>) -> List<&2, Tri>:
  +rs = {o <> hs : List<&2, List<&2, QP>>}
  +all = cat_q(rs)
  +n = List.length(&2, QP, all)
  +nh = List.length(&2, List<&2, QP>, hs)
  +tot = Nat.add(n, Nat.mul(2n, nh))
  +pad = {QP{0n, 0.0f64, 0.0f64} : QP}
  +no = List.length(&2, QP, o)
  +rnx = rings_nx(rs, 0n)
  +p0 = mk_pg(B.tb_of(QP, List.append(&2, QP, all, rep_q(Nat.mul(2n, nh), pad)), pad),
    B.tb_of(Nat, List.append(&2, Nat, rnx, rep_n(Nat.mul(2n, nh), 0n)), 0n),
    B.tb_of(Nat, List.append(&2, Nat, rings_pv(rs, 0n), rep_n(Nat.mul(2n, nh), 0n)), 0n),
    B.tb_of(Bool, rep_b(tot, False{}), False{}),
    B.tb_of(Bool, List.append(&2, Bool, rep_b(no, True{}), rep_b(Nat.sub(tot, no), False{})), False{}))
  +g = gr_fill(gr_frame(all), all)
  +bs = bridge_all(so_hb(B.msort(~HB, ~hb_cmp, hbs(hs, no))), ps_go(all, ByteBuf.with_cap(U32.mul(u(n), 24))), sn_go(rnx, ByteBuf.with_cap(U32.mul(u(n), 8))), n, p0, g, B.tb_of(List<&2, Nat>, rep_l(Nat.mul(g_nx(g), g_ny(g))), []), long_edges(n, p0, g, 0n), n, True{}, gc_of(g, n))
  +ok = Bool.not(Nat.is_eq(List.length(&2, Pg, bs), 0n))
  +p = pg_hd(bs, p0)
  tp_go(ok, p, tot)

def tri_poly(+o: List<&2, QP>, +hs: List<&2, List<&2, QP>>) -> List<&2, Tri>:
  match hs:
    case []:
      +n = List.length(&2, QP, o)
      +dm = B.dims(u(n))
      m = nfill(ring_backs(n, 0n, 0n, n), 0, 1, nfill(ring_links(n, 0n, 0n, n), 0, 0, Array.new(U64, Nat.add(dm_d(dm), 2n), 0u64)))
      ac_run(m, ps_go(o, ByteBuf.with_cap(U32.mul(u(n), 24))), n)
    case +h <> +t: tri_poly_h(o, h <> t)


type Wq is Data:
  Wq{ a: F64, ka: F64, b: F64, c: F64 }

type KS is Data:
  KS{ k: F64, s: F64 }

type CQ is Data:
  CQ{ ts: List<&2, Tri>, ok: Bool }

def wq_key(+w: Wq, +a: QP, +b: QP, +c: QP) -> KS:
  Wq{+wa, +wk, +wb, +wc} = w
  +du = F64.sub(F64.max(qx(a), F64.max(qx(b), qx(c))), F64.min(qx(a), F64.min(qx(b), qx(c))))
  +dv = F64.sub(F64.max(qy(a), F64.max(qy(b), qy(c))), F64.min(qy(a), F64.min(qy(b), qy(c))))
  +ym = F64.max(F64.abs(qy(a)), F64.max(F64.abs(qy(b)), F64.abs(qy(c))))
  +l2 = F64.max(d2(a, b), F64.max(d2(b, c), d2(c, a)))
  +cr = F64.abs(F64.sub(F64.mul(F64.sub(qx(b), qx(a)), F64.sub(qy(c), qy(a))), F64.mul(F64.sub(qy(b), qy(a)), F64.sub(qx(c), qx(a)))))
  +k = F64.add(F64.add(F64.mul(F64.add(wa, F64.mul(wk, ym)), F64.mul(du, du)), F64.mul(wb, F64.mul(du, dv))), F64.mul(wc, F64.mul(dv, dv)))
  +sn = F64.mul(F64.mul(0.25f64, d2(a, b)), d2(b, c))
  +flat = Bool.and(F64.is_lt(0.0f64, wc), F64.is_lt(F64.mul(cr, cr), sn))
  Bool.pick(KS, F64.is_lt(F64.mul(1.0e-9f64, l2), cr), Bool.pick(KS, flat, KS{1.0e300f64, k}, KS{k, l2}), KS{1.0e300f64, 1.0e300f64})

type KQ is Type:
  KQ{ m: Array<U64>, k: U64, s: U64 }

type RT is Type:
  RT{ m: Array<U64>, i: U64, k: U64 }

type AQ is Type:
  AQ{ m: Array<U64>, last: Bool, has: Bool, vb: Bool, fresh: Bool, g: Kg, r: Nat, acc: List<&2, Tri>, alive: U32 }

def ix_k(+kk: U32, +i: U32) -> U32:
  U32.add(U32.mul(kk, 4), i)

def ix_s(+kk: U32, +i: U32) -> U32:
  U32.add(U32.mul(kk, 5), i)

def ix_w(+kk: U32, +v: U32) -> U32:
  U32.add(U32.mul(kk, 6), v)

def ek_a(e: Bool, +w: Wq, +a: QP, +b: QP, +c: QP) -> KS:
  match e:
    case False{}: KS{inf(), inf()}
    case True{}: wq_key(w, a, b, c)

def kq_of(m: Array<U64>, k: KS) -> KQ:
  KS{+kk, +ss} = k
  KQ{m, F64.bits(kk), F64.bits(ss)}

def ek_vn(v: VN, +ps: ByteBuf, +w: Wq, +b: U32) -> KQ:
  VN{m, +ia, +ic, +x} = v
  +a = apt(ps, U64.to_u32(ia))
  +pb = apt(ps, b)
  +c = apt(ps, U64.to_u32(ic))
  kq_of(m, ek_a(Bool.and(U64.is_zero(x), sgp(ori(a, pb, c))), w, a, pb, c))

def pq_lt6(+ka: F64, +sa: F64, +ia: U64, +kb: F64, +sb: F64, +ib: U64) -> Bool:
  Bool.or(F64.is_lt(ka, kb), Bool.and(F64.is_eq(ka, kb), Bool.or(F64.is_lt(sa, sb), Bool.and(F64.is_eq(sa, sb), U64.is_le(ia, ib)))))

def pu_6(r: Array<U64> & U64, +kk: U32, +v: U32, +wl: U64, +wr: U64, +kl: U64, +sl: U64, +kr: U64) -> Array<U64>:
  (m, sr) = r
  Array.set(U64, m, ix_w(kk, v), Bool.pick(U64, pq_lt6(f_of(kl), f_of(sl), wl, f_of(kr), f_of(sr), wr), wl, wr))

def pu_5(r: Array<U64> & U64, +kk: U32, +v: U32, +wl: U64, +wr: U64, +kl: U64, +sl: U64) -> Array<U64>:
  (m, kr) = r
  pu_6(Array.get(U64, m, ix_s(kk, U64.to_u32(wr))), kk, v, wl, wr, kl, sl, kr)

def pu_4(r: Array<U64> & U64, +kk: U32, +v: U32, +wl: U64, +wr: U64, +kl: U64) -> Array<U64>:
  (m, sl) = r
  pu_5(Array.get(U64, m, ix_k(kk, U64.to_u32(wr))), kk, v, wl, wr, kl, sl)

def pu_3(r: Array<U64> & U64, +kk: U32, +v: U32, +wl: U64, +wr: U64) -> Array<U64>:
  (m, kl) = r
  pu_4(Array.get(U64, m, ix_s(kk, U64.to_u32(wl))), kk, v, wl, wr, kl)

def pu_2(r: Array<U64> & U64, +kk: U32, +v: U32, +wl: U64) -> Array<U64>:
  (m, wr) = r
  pu_3(Array.get(U64, m, ix_k(kk, U64.to_u32(wl))), kk, v, wl, wr)

def pu_1(r: Array<U64> & U64, +kk: U32, +v: U32) -> Array<U64>:
  (m, wl) = r
  pu_2(Array.get(U64, m, ix_w(kk, U32.add(U32.mul(v, 2), 1))), kk, v, wl)

def pu_one(m: Array<U64>, +kk: U32, +v: U32) -> Array<U64>:
  pu_1(Array.get(U64, m, ix_w(kk, U32.mul(v, 2))), kk, v)

def pq_up(f: Nat, z: Bool, m: Array<U64>, +kk: U32, +v: U32) -> Array<U64>:
  match f:
    case 0n: m
    case 1n+n:
      match z:
        case True{}: m
        case False{}: pq_up(n, U32.is_eq(U32.shr(v), 0), pu_one(m, kk, v), kk, U32.shr(v))

def pq_put_a(m: Array<U64>, +kk: U32, +j: U32, +k: U64, +s: U64) -> Array<U64>:
  +v = U32.shr(U32.add(kk, j))
  pq_up(40n, U32.is_eq(v, 0), Array.set(U64, Array.set(U64, m, ix_k(kk, j), k), ix_s(kk, j), s), kk, v)

def kq_put(x: KQ, +kk: U32, +j: U32) -> Array<U64>:
  KQ{m, +k, +s} = x
  pq_put_a(m, kk, j, k, s)

def kq_leaf(x: KQ, +kk: U32, +j: U32) -> Array<U64>:
  KQ{m, +k, +s} = x
  Array.set(U64, Array.set(U64, m, ix_k(kk, j), k), ix_s(kk, j), s)

def pi_go(f: Nat, +i: U32, +kk: U32, +ib: U64, m: Array<U64>) -> Array<U64>:
  match f:
    case 0n: m
    case 1n+n: pi_go(n, U32.add(i, 1), kk, ib, Array.set(U64, Array.set(U64, Array.set(U64, m, ix_k(kk, i), ib), ix_s(kk, i), ib), ix_w(kk, U32.add(kk, i)), U32.to_u64(i)))

def ki_go(f: Nat, +b: U32, +kk: U32, +ps: ByteBuf, +w: Wq, m: Array<U64>) -> Array<U64>:
  match f:
    case 0n: m
    case 1n+n: ki_go(n, U32.add(b, 1), kk, ps, w, kq_leaf(ek_vn(vn_of(m, b), ps, w, b), kk, b))

def bu_go(f: Nat, +v: U32, +kk: U32, m: Array<U64>) -> Array<U64>:
  match f:
    case 0n: m
    case 1n+n: bu_go(n, U32.sub(v, 1), kk, pu_one(m, kk, v))

def kp_go(xs: List<&2, U32>, m: Array<U64>, +ps: ByteBuf, +w: Wq, +kk: U32) -> Array<U64>:
  match xs:
    case []: m
    case +j <> t: kp_go(t, kq_put(ek_vn(vn_of(m, j), ps, w, j), kk, j), ps, w, kk)

def rt_2(r: Array<U64> & U64, +i: U64) -> RT:
  (m, k) = r
  RT{m, i, k}

def rt_1(r: Array<U64> & U64, +kk: U32) -> RT:
  (m, +i) = r
  rt_2(Array.get(U64, m, ix_k(kk, U64.to_u32(i))), i)

def rt_of(m: Array<U64>, +kk: U32) -> RT:
  rt_1(Array.get(U64, m, ix_w(kk, 1)), kk)

def aq_ab(e: AB, g: Kg, +last: Bool, +has: Bool, +fresh: Bool, +r: Nat, acc: List<&2, Tri>, +alive: U32) -> AQ:
  AB{m, vb} = e
  AQ{m, last, has, vb, fresh, g, r, acc, alive}

def aq_vb(go: Bool, m: Array<U64>, +g: Kg, +ps: ByteBuf, +i: U32, +last: Bool, +has: Bool, +fresh: Bool, +r: Nat, acc: List<&2, Tri>, +alive: U32) -> AQ:
  match go:
    case False{}: AQ{m, last, has, False{}, fresh, g, r, acc, alive}
    case True{}: aq_ab(at_vn(vn_of(m, i), g, ps, i), g, last, has, fresh, r, acc, alive)

def aq_rt(x: RT, +g: Kg, +ps: ByteBuf, +last: Bool, +fresh: Bool, +r: Nat, acc: List<&2, Tri>, +alive: U32) -> AQ:
  RT{m, +i, +k} = x
  +has = F64.is_lt(f_of(k), inf())
  aq_vb(Bool.and(has, Bool.not(last)), m, g, ps, U64.to_u32(i), last, has, fresh, r, acc, alive)

def aq_c4(x: MG, +ps: ByteBuf, +kk: U32, +r2: Nat, acc: List<&2, Tri>, +a: U32) -> AQ:
  MG{m, g} = x
  aq_rt(rt_of(m, kk), g, ps, Nat.is_le(r2, 3n), False{}, r2, acc, a)

def aq_c3(x: KQ, +g: Kg, +ps: ByteBuf, +kk: U32, +a: U32, +b: U32, +c: U32, +ka: U64, +sa: U64, +r2: Nat, acc: List<&2, Tri>) -> AQ:
  KQ{m, +kc, +sc} = x
  +ib = F64.bits(inf())
  aq_c4(kg_re_a(kg_due(g, r2), pq_put_a(pq_put_a(pq_put_a(m, kk, b, ib, ib), kk, a, ka, sa), kk, c, kc, sc), g, ps, r2, a), ps, kk, r2, acc, a)

def aq_c2(x: KQ, +g: Kg, +ps: ByteBuf, +w: Wq, +kk: U32, +a: U32, +b: U32, +c: U32, +r2: Nat, acc: List<&2, Tri>) -> AQ:
  KQ{m, +ka, +sa} = x
  aq_c3(ek_vn(vn_of(m, c), ps, w, c), g, ps, kk, a, b, c, ka, sa, r2, acc)

def aq_c1(v: VN, +g: Kg, +ps: ByteBuf, +w: Wq, +kk: U32, +b: U32, +r: Nat, acc: List<&2, Tri>) -> AQ:
  VN{m, +ia, +ic, x} = v
  +a = U64.to_u32(ia)
  +c = U64.to_u32(ic)
  aq_c2(ek_vn(vn_of(ulk(m, a, b, c), a), ps, w, a), g, ps, w, kk, a, b, c, Nat.sub(r, 1n), atri(ps, a, b, c) <> acc)

def aq_cut(x: RT, +g: Kg, +ps: ByteBuf, +w: Wq, +kk: U32, +r: Nat, acc: List<&2, Tri>) -> AQ:
  RT{m, +i, k} = x
  aq_c1(vn_of(m, U64.to_u32(i)), g, ps, w, kk, U64.to_u32(i), r, acc)

def aq_skip(x: RT, +g: Kg, +ps: ByteBuf, +kk: U32, +fresh: Bool, +r: Nat, acc: List<&2, Tri>, +alive: U32) -> AQ:
  RT{m, +i, k} = x
  +ib = F64.bits(inf())
  aq_rt(rt_of(pq_put_a(m, kk, U64.to_u32(i), ib, ib), kk), g, ps, False{}, fresh, r, acc, alive)

def aq_fr(x: WL, +g: Kg, +ps: ByteBuf, +w: Wq, +kk: U32, +r: Nat, acc: List<&2, Tri>, +alive: U32) -> AQ:
  WL{m, xs} = x
  aq_rt(rt_of(kp_go(xs, m, ps, w, kk), kk), g, ps, False{}, True{}, r, acc, alive)

def aq_last(v: VN, +ps: ByteBuf, +b: U32, acc: List<&2, Tri>) -> CQ:
  VN{m, +a, +c, x} = v
  CQ{atri(ps, U64.to_u32(a), b, U64.to_u32(c)) <> acc, True{}}

def aq_go(f: Nat, s: AQ, +ps: ByteBuf, +w: Wq, +kk: U32) -> CQ:
  match f:
    case 0n:
      AQ{m, last, has, vb, fresh, g, r, acc, alive} = s
      CQ{acc, False{}}
    case 1n+n:
      match s:
        case AQ{m, last, has, vb, fresh, +g, +r, acc, +alive}:
          match last:
            case True{}: aq_last(vn_of(m, alive), ps, alive, acc)
            case False{}:
              match has:
                case True{}:
                  match vb:
                    case True{}: aq_go(n, aq_cut(rt_of(m, kk), g, ps, w, kk, r, acc), ps, w, kk)
                    case False{}: aq_go(n, aq_skip(rt_of(m, kk), g, ps, kk, fresh, r, acc, alive), ps, w, kk)
                case False{}:
                  match fresh:
                    case True{}: CQ{acc, False{}}
                    case False{}: aq_go(n, aq_fr(walk_a(m, r, alive), g, ps, w, kk, r, acc, alive), ps, w, kk)

def aq_run(m: Array<U64>, +ps: ByteBuf, +w: Wq, +kk: U32, +tot: Nat) -> CQ:
  +ib = F64.bits(inf())
  m2 = bu_go(U32.to_nat(U32.sub(kk, 1)), U32.sub(kk, 1), kk, ki_go(tot, 0, kk, ps, w, pi_go(U32.to_nat(kk), 0, kk, ib, m)))
  aq_go(Nat.add(Nat.mul(16n, tot), 64n), aq_rt(rt_of(m2, kk), kg_of(aqis(u_seq(tot, 0), ps)), ps, Nat.is_le(tot, 3n), False{}, tot, [], 0), ps, w, kk)

def tri_poly_q_go(ok: Bool, small: Bool, +p: Pg, +w: Wq, +tot: Nat) -> CQ:
  match ok:
    case False{}: CQ{[], False{}}
    case True{}:
      match small:
        case True{}: CQ{[], False{}}
        case False{}:
          +dm = B.dims(u(tot))
          +kk = dm_k(dm)
          aq_run(am_of(p, Nat.add(dm_d(dm), 3n)), ps_of(p, kk), w, kk, tot)

def tri_poly_q_0(small: Bool, +o: List<&2, QP>, +n: Nat, +w: Wq) -> CQ:
  match small:
    case True{}: CQ{[], False{}}
    case False{}:
      +dm = B.dims(u(n))
      +kk = dm_k(dm)
      m = nfill(ring_backs(n, 0n, 0n, n), 0, 1, nfill(ring_links(n, 0n, 0n, n), 0, 0, Array.new(U64, Nat.add(dm_d(dm), 3n), 0u64)))
      aq_run(m, ps_go(o, ByteBuf.with_cap(U32.mul(u(n), 24))), w, kk, n)

def tri_poly_q_h(+o: List<&2, QP>, +hs: List<&2, List<&2, QP>>, +w: Wq) -> CQ:
  +rs = {o <> hs : List<&2, List<&2, QP>>}
  +all = cat_q(rs)
  +n = List.length(&2, QP, all)
  +nh = List.length(&2, List<&2, QP>, hs)
  +tot = Nat.add(n, Nat.mul(2n, nh))
  +pad = {QP{0n, 0.0f64, 0.0f64} : QP}
  +no = List.length(&2, QP, o)
  +rnx = rings_nx(rs, 0n)
  +p0 = mk_pg(B.tb_of(QP, List.append(&2, QP, all, rep_q(Nat.mul(2n, nh), pad)), pad),
    B.tb_of(Nat, List.append(&2, Nat, rnx, rep_n(Nat.mul(2n, nh), 0n)), 0n),
    B.tb_of(Nat, List.append(&2, Nat, rings_pv(rs, 0n), rep_n(Nat.mul(2n, nh), 0n)), 0n),
    B.tb_of(Bool, rep_b(tot, False{}), False{}),
    B.tb_of(Bool, List.append(&2, Bool, rep_b(no, True{}), rep_b(Nat.sub(tot, no), False{})), False{}))
  +g = gr_fill(gr_frame(all), all)
  +bs = bridge_all(so_hb(B.msort(~HB, ~hb_cmp, hbs(hs, no))), ps_go(all, ByteBuf.with_cap(U32.mul(u(n), 24))), sn_go(rnx, ByteBuf.with_cap(U32.mul(u(n), 8))), n, p0, g, B.tb_of(List<&2, Nat>, rep_l(Nat.mul(g_nx(g), g_ny(g))), []), long_edges(n, p0, g, 0n), n, True{}, gc_of(g, n))
  +p = pg_hd(bs, p0)
  tri_poly_q_go(Bool.not(Nat.is_eq(List.length(&2, Pg, bs), 0n)), Nat.is_lt(tot, 3n), p, w, tot)

def tri_poly_q(+o: List<&2, QP>, +hs: List<&2, List<&2, QP>>, +w: Wq) -> CQ:
  match hs:
    case []:
      +n = List.length(&2, QP, o)
      tri_poly_q_0(Nat.is_lt(n, 3n), o, n, w)
    case +h <> +t: tri_poly_q_h(o, h <> t, w)
