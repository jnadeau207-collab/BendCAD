import Base
import ../c01/types.bend as V
import ../c04/types.bend as Ty
import ../base/par.bend as B
import ./model.bend as M
import ./tess.bend as TS
import ./draw.bend as DW
import ./make.bend as MK
import ../c10/mesh.bend as M10
import ../k1/sf.bend as KS
import ../k2/kstd.bend as KSD
import ../k2/thr.bend as KT

type Cy is Data:
  Cy{ o: V.Point, a: V.Dir, r: F64, k: Nat, z0: F64, z1: F64, bl: Bool, p: F64, vs: List<&2, Nat> }

type Nt is Data:
  Nt{ o: V.Point, a: V.Dir, s: String }

type Gp is Data:
  Gp{ o: V.Point, a: V.Dir, cc: Bool, r: F64, s: String }

def z0p() -> V.Point:
  V.Pt{0.0f64, 0.0f64, 0.0f64}

def up_s(+a: V.Dir) -> F64:
  Bool.pick(F64, F64.is_lt(1.0e-9f64, F64.abs(V.dr_z(a))), V.dr_z(a), Bool.pick(F64, F64.is_lt(1.0e-9f64, F64.abs(V.dr_y(a))), V.dr_y(a), V.dr_x(a)))

def up(+a: V.Dir) -> V.Dir:
  Bool.pick(V.Dir, F64.is_lt(up_s(a), 0.0f64), KS.dscale(F64.neg(1.0f64), a), a)

def foot(+o: V.Point, +a: V.Dir) -> V.Point:
  KS.padd(o, F64.neg(KS.dot(KS.psub(o, z0p()), a)), a)

def cy_cc(+k: Nat) -> Bool:
  Nat.is_eq(Nat.mod(k, 2n), 0n)

def line_eq(+o: V.Point, +a: V.Dir, +p: V.Point, +b: V.Dir) -> Bool:
  Bool.and(F64.is_lt(KS.dlen(KS.cross(a, b)), 1.0e-6f64), F64.is_lt(KS.dlen(KS.psub(o, p)), 1.0e-4f64))

def within_zz(vs: List<&2, Nat>, zz: Bool, +wt: B.Tb<&2, V.Point>, +o: V.Point, +a: V.Dir, +r: F64) -> Bool:
  match vs:
    case []: zz
    case +i <> t:
      match zz:
        case False{}: False{}
        case True{}: within_zz(t, F64.is_lt(KS.dlen(KS.cross(KS.psub(DW.pt2(wt, i), o), a)), F64.add(r, 1.0e-6f64)), wt, o, a, r)

def same_cy(+f: MK.Fi, +g: MK.Fi) -> Bool:
  Bool.and(Nat.is_eq(MK.fi_k(g), 2n), F64.is_lt(F64.abs(F64.sub(MK.fi_r(f), MK.fi_r(g))), 1.0e-6f64))

type Fc is Data:
  Fc{ ft: B.Tb<&2, MK.Fi>, fv: B.Tb<&2, List<&2, Nat>>, fj: B.Tb<&2, List<&2, Nat>>, wt: B.Tb<&2, V.Point> }

def floor_q(+c: Fc, +f: MK.Fi, +g: Nat) -> Bool:
  Fc{+ft, +fv, fj, +wt} = c
  Bool.and(Bool.not(same_cy(f, B.tb_get(MK.Fi, ft, U32.from_nat(g)))), within_zz(B.tb_get(List<&2, Nat>, fv, U32.from_nat(g)), True{}, wt, MK.fi_o(f), MK.fi_n(f), MK.fi_r(f)))

def floor_zz(gs: List<&2, Nat>, zz: Bool, +c: Fc, +f: MK.Fi) -> Bool:
  match gs:
    case []: zz
    case +g <> t:
      match zz:
        case True{}: True{}
        case False{}: floor_zz(t, floor_q(c, f, g), c, f)

def cy_mk(+o: V.Point, +a: V.Dir, +r: F64, +k: Nat, +rg: V.Vec2, +bl: Bool, +p: F64, +vs: List<&2, Nat>) -> Cy:
  Cy{foot(o, a), a, r, k, V.v2_x(rg), V.v2_y(rg), bl, p, vs}

def cy_f2(+c: Fc, +f: MK.Fi, +i: Nat, +a: V.Dir) -> Cy:
  Fc{ft, +fv, +fj, +wt} = c
  +vs = B.tb_get(List<&2, Nat>, fv, U32.from_nat(i))
  cy_mk(MK.fi_o(f), a, MK.fi_r(f), Bool.pick(Nat, MK.fi_cc(f), 0n, 1n), MK.ts_go(vs, wt, z0p(), a, MK.rg0()),
    floor_zz(B.tb_get(List<&2, Nat>, fj, U32.from_nat(i)), False{}, c, f), 0.0f64, vs)

def cy_f(on: Bool, +c: Fc, +f: MK.Fi, +i: Nat, +acc: List<&2, Cy>) -> List<&2, Cy>:
  match on:
    case False{}: acc
    case True{}: cy_f2(c, f, i, up(MK.fi_n(f))) <> acc

def cys_go(fs: List<&2, MK.Fi>, +i: Nat, +c: Fc, +acc: List<&2, Cy>) -> List<&2, Cy>:
  match fs:
    case []: acc
    case +f <> t: cys_go(t, Nat.add(i, 1n), c, cy_f(Nat.is_eq(MK.fi_k(f), 2n), c, f, i, acc))

def zs_at(+o: V.Point, +a: V.Dir, +u: V.Dir, +z0: F64, +z1: F64) -> V.Vec2:
  +s0 = KS.dot(KS.psub(KS.padd(o, z0, a), z0p()), u)
  +s1 = KS.dot(KS.psub(KS.padd(o, z1, a), z0p()), u)
  V.V2{F64.min(s0, s1), F64.max(s0, s1)}

def th_cy(+h: DW.Hr) -> Cy:
  DW.Hr{+o, +a, +c, r0, +r1, +z0, +z1, +e} = h
  +n = KS.dunit(a)
  +u = up(n)
  cy_mk(o, u, r1, Bool.pick(Nat, Nat.is_eq(e, 1n), 2n, 3n), zs_at(o, n, u, z0, z1), False{}, F64.mul(KS.two_pi(), F64.abs(c)), [])

def ths_go(hs: List<&2, DW.Hr>, +acc: List<&2, Cy>) -> List<&2, Cy>:
  match hs:
    case []: acc
    case +h <> t: ths_go(t, th_cy(h) <> acc)

def join_q(+x: Cy, +y: Cy) -> Bool:
  Cy{+o, +a, +r, +k, +z0, +z1, bl, p, vs} = x
  Cy{+oy, +ay, +ry, +ky, +y0, +y1, by, py, vy} = y
  Bool.and(Bool.and(Nat.is_eq(k, ky), F64.is_lt(F64.abs(F64.sub(r, ry)), 1.0e-6f64)),
    Bool.and(line_eq(o, a, oy, ay), Bool.and(F64.is_le(z0, F64.add(y1, 1.0e-6f64)), F64.is_le(y0, F64.add(z1, 1.0e-6f64)))))

def join(+x: Cy, +y: Cy) -> Cy:
  Cy{+o, +a, +r, +k, +z0, +z1, +bl, +p, +vs} = x
  Cy{oy, ay, ry, ky, +y0, +y1, +by, py, +vy} = y
  Cy{o, a, r, k, F64.min(z0, y0), F64.max(z1, y1), Bool.or(bl, by), p, List.append(&2, Nat, vs, vy)}

type Pq is Data:
  Pq{ c: Cy, xs: List<&2, Cy> }

def pq_c(+p: Pq) -> Cy:
  Pq{+c, xs} = p
  c

def pq_xs(+p: Pq) -> List<&2, Cy>:
  Pq{c, +xs} = p
  xs

def put_h(+on: Bool, +h: Cy, +p: Pq) -> Pq:
  Pq{Bool.pick(Cy, on, join(h, pq_c(p)), pq_c(p)), Bool.pick(List<&2, Cy>, on, pq_xs(p), h <> pq_xs(p))}

def put_go(xs: List<&2, Cy>, +p: Pq) -> Pq:
  match xs:
    case []: p
    case +h <> t: put_go(t, put_h(join_q(h, pq_c(p)), h, p))

def put_f(+p: Pq) -> List<&2, Cy>:
  pq_c(p) <> pq_xs(p)

def put(+xs: List<&2, Cy>, +c: Cy) -> List<&2, Cy>:
  put_f(put_go(xs, Pq{c, []}))

def merge(xs: List<&2, Cy>, +acc: List<&2, Cy>) -> List<&2, Cy>:
  match xs:
    case []: acc
    case +h <> t: merge(t, put(acc, h))

def gap2(+h: F64, +r: V.Vec2) -> Bool:
  F64.is_lt(F64.max(V.v2_x(r), F64.sub(F64.add(h, KS.two_pi()), V.v2_y(r))), 2.2f64)

def round_of(xs: List<&2, F64>) -> Bool:
  match xs:
    case []: False{}
    case +h <> t: gap2(h, MK.gap_go(t, h, 0.0f64))

def round_q(+c: Cy, +wt: B.Tb<&2, V.Point>) -> Bool:
  Cy{+o, +a, r, +k, z0, z1, bl, p, +vs} = c
  Bool.or(Nat.is_lt(1n, k), round_of(MK.so_f(B.msort(~F64, ~MK.f_lt, MK.ang_go(vs, wt, o, KS.perp_of(a), KS.cross(a, KS.perp_of(a)), [])))))

def rounds(xs: List<&2, Cy>, +wt: B.Tb<&2, V.Point>, +acc: List<&2, Cy>) -> List<&2, Cy>:
  match xs:
    case []: acc
    case +h <> t: rounds(t, wt, Bool.pick(List<&2, Cy>, round_q(h, wt), h <> acc, acc))

def cy_lt(+a: Cy, +b: Cy) -> Bool:
  Cy{o, u, +r, k, +z0, z1, bl, p, vs} = a
  Cy{oy, uy, +ry, ky, +y0, y1, by, py, vy} = b
  Bool.or(F64.is_lt(F64.add(r, 1.0e-6f64), ry), Bool.and(F64.is_le(F64.sub(r, 1.0e-6f64), ry), F64.is_lt(z0, y0)))

def cy_cmp2(+a: Cy, +b: Cy) -> B.Sgn:
  B.sgn_pick(cy_lt(a, b), cy_lt(b, a))

def cy_cmp(a: Cy, b: Cy) -> B.Sgn:
  cy_cmp2(a, b)

def so_cy(s: B.So<&2, Cy>) -> List<&2, Cy>:
  B.So{ok, xs} = s
  xs

def seg(+c: Cy) -> String:
  Cy{o, a, +r, +k, +z0, +z1, +bl, +p, vs} = c
  +d = "%%c" ++ DW.f3(F64.mul(2.0f64, r))
  +l = DW.f3(F64.sub(z1, z0))
  Bool.pick(String, Nat.is_eq(k, 0n), d ++ Bool.pick(String, bl, " DEEP " ++ l, " THRU " ++ l),
    Bool.pick(String, Nat.is_eq(k, 1n), d ++ " x " ++ l ++ " LONG", "THREAD " ++ d ++ " x " ++ DW.f3(p) ++ " PITCH, " ++ l ++ " LONG"))

def bsame(+a: Bool, +b: Bool) -> Bool:
  Bool.pick(Bool, a, b, Bool.not(b))

def gp_new(+c: Cy) -> Gp:
  Cy{+o, +a, +r, +k, z0, z1, bl, p, vs} = c
  Gp{o, a, cy_cc(k), r, seg(c)}

def gp_hit(+g: Gp, +c: Cy) -> Bool:
  Gp{+go, +ga, +gc, gr, gs} = g
  Cy{+o, +a, r, +k, z0, z1, bl, p, vs} = c
  Bool.and(bsame(gc, cy_cc(k)), line_eq(go, ga, o, a))

def gp_add(+g: Gp, +c: Cy) -> Gp:
  Gp{+go, +ga, +gc, +gr, +gs} = g
  Cy{o, a, +r, k, z0, z1, bl, p, vs} = c
  Gp{go, ga, gc, F64.max(gr, r), gs ++ ",  " ++ seg(c)}

def gp_put_zz(xs: List<&2, Gp>, done: Bool, +c: Cy) -> List<&2, Gp>:
  match xs:
    case []:
      match done:
        case True{}: []
        case False{}: [gp_new(c)]
    case +h <> t:
      match done:
        case True{}: h <> t
        case False{}:
          +hit = gp_hit(h, c)
          Bool.pick(Gp, hit, gp_add(h, c), h) <> gp_put_zz(t, hit, c)

def gp_put(+xs: List<&2, Gp>, +c: Cy) -> List<&2, Gp>:
  gp_put_zz(xs, False{}, c)

def gps(xs: List<&2, Cy>, +acc: List<&2, Gp>) -> List<&2, Gp>:
  match xs:
    case []: acc
    case +h <> t: gps(t, gp_put(acc, h))

def nt_hit(+n: Nt, +o: V.Point, +a: V.Dir) -> Bool:
  Nt{+p, +b, s} = n
  line_eq(o, a, p, b)

def nt_s(+n: Nt) -> String:
  Nt{o, a, +s} = n
  s

def nt_find_zz(ns: List<&2, Nt>, done: Bool, +acc: String, +o: V.Point, +a: V.Dir) -> String:
  match ns:
    case []: acc
    case +n <> t:
      match done:
        case True{}: acc
        case False{}:
          +hit = nt_hit(n, o, a)
          nt_find_zz(t, hit, Bool.pick(String, hit, nt_s(n), acc), o, a)

def gp_s(+g: Gp, +ns: List<&2, Nt>) -> String:
  Gp{+o, +a, +cc, r, +s} = g
  +n = Bool.pick(String, cc, nt_find_zz(ns, False{}, "", o, a), "")
  Bool.pick(String, String.is_empty(n), s, n ++ ",  " ++ s)

type Sn is Data:
  Sn{ s: String, n: Nat }

type Tk is Data:
  Tk{ i: Nat, n: Nat }

def sn_n(+x: Sn) -> Nat:
  Sn{s, +n} = x
  n

def sn_s(+x: Sn) -> String:
  Sn{+s, n} = x
  s

def tk(xs: List<&2, Sn>, +i: Nat, +s: String, +acc: Tk) -> Tk:
  match xs:
    case []: acc
    case +h <> t: tk(t, Nat.add(i, 1n), s, Bool.pick(Tk, String.eq(sn_s(h), s), Tk{i, Nat.add(sn_n(h), 1n)}, acc))

def sn_bump(xs: List<&2, Sn>, +s: String, +n: Nat) -> List<&2, Sn>:
  match xs:
    case []: Bool.pick(List<&2, Sn>, Nat.is_eq(n, 1n), [Sn{s, 1n}], [])
    case +h <> t: Bool.pick(Sn, String.eq(sn_s(h), s), Sn{s, n}, h) <> sn_bump(t, s, n)

def nth_s(xs: List<&2, String>, +i: Nat) -> String:
  match xs:
    case []: "Z"
    case +h <> t:
      match i:
        case 0n: h
        case 1n+(+k): nth_s(t, k)

def lt(+i: Nat) -> String:
  +c = nth_s(["A", "B", "C", "D", "E", "F", "G", "H", "J", "K", "L", "M", "N", "P", "R", "S", "T", "U", "V", "W", "X", "Y"], Nat.mod(i, 22n))
  Bool.pick(String, Nat.is_lt(i, 22n), c, c ++ Nat.show(Nat.div(i, 22n)) ++ "-")

def tk_n(+k: Tk) -> Nat:
  Tk{i, +n} = k
  n

def tk_s(+k: Tk) -> String:
  Tk{+i, +n} = k
  lt(i) ++ Nat.show(n)

def gl_new(+g: Gp, +q: String, +k: Tk) -> DW.Gl:
  Gp{+o, +a, +cc, +r, s} = g
  DW.Gl{tk_s(k), q, o, a, r, cc}

def tags(gs: List<&2, Gp>, +ns: List<&2, Nt>, +seen: List<&2, Sn>) -> List<&2, DW.Gl>:
  match gs:
    case []: []
    case +g <> t:
      +q = gp_s(g, ns)
      +k = tk(seen, 0n, q, Tk{List.length(&2, Sn, seen), 1n})
      gl_new(g, q, k) <> tags(t, ns, sn_bump(seen, q, tk_n(k)))

def nt_nm(+k: U64, +sz: String, +cls: String) -> String:
  Bool.pick(String, Bool.or(U64.is_eq(k, 4u64), U64.is_eq(k, 5u64)), KT.ds_name(KT.desig(sz)) ++ " " ++ M.hs_cls(cls) ++ " THREAD",
    Bool.pick(String, U64.is_eq(k, 1u64), sz ++ " CLEARANCE", Bool.pick(String, U64.is_eq(k, 2u64), sz ++ " COUNTERBORE",
      Bool.pick(String, U64.is_eq(k, 3u64), sz ++ " COUNTERSINK", Bool.pick(String, U64.is_eq(k, 7u64), sz ++ " INSERT", "")))))

def nt_at(+k: U64, +h: M.Hs, +p: V.Point, +a: V.Dir) -> Nt:
  M.Hs{hk, +sz, +cls, x, y, r} = h
  Nt{foot(p, a), a, nt_nm(k, sz, cls)}

def nt_new(+e: KSD.Ent) -> Nt:
  KSD.Ent{nd, i, +k, +h, +ax, rb, std, g} = e
  nt_at(k, h, KSD.ax_p(ax), up(KS.dunit(KSD.ax_n(ax))))

def nts(es: List<&2, KSD.Ent>) -> List<&2, Nt>:
  match es:
    case []: []
    case +e <> t:
      nt_new(e) <> nts(t)

def hl4(+cs: List<&2, Cy>, +ns: List<&2, Nt>, +wt: B.Tb<&2, V.Point>) -> List<&2, DW.Gl>:
  tags(gps(so_cy(B.msort(~Cy, ~cy_cmp, rounds(merge(cs, []), wt, []))), []), ns, [])

def hl3(+c: Fc, +fs: List<&2, MK.Fi>, +hs: List<&2, DW.Hr>, +ns: List<&2, Nt>, +wt: B.Tb<&2, V.Point>) -> List<&2, DW.Gl>:
  hl4(cys_go(fs, 0n, c, ths_go(hs, [])), ns, wt)

def hl2(+b: M.Body, +fs: List<&2, MK.Fi>, +fv: B.Tb<&2, List<&2, Nat>>, +hs: List<&2, DW.Hr>, +ns: List<&2, Nt>, +wt: B.Tb<&2, V.Point>, +nf: Nat) -> List<&2, DW.Gl>:
  hl3(Fc{B.tb_of(MK.Fi, fs, MK.fi0()), fv, DW.fj_of(MK.pr_keys(MK.prs_of(M.bd_brep(b)), []), nf), wt}, fs, hs, ns, wt)

def hl1(+b: M.Body, +m: TS.Mp, +ns: List<&2, Nt>, +wt: B.Tb<&2, V.Point>, +fv: B.Tb<&2, List<&2, Nat>>, +nf: Nat) -> List<&2, DW.Gl>:
  +pl = M.bd_pl(b)
  +fa = Ty.brep_fas(M.bd_brep(b))
  +hs = DW.hr_groups(DW.so_hr(B.msort(~DW.Hr, ~DW.hr_cmp, DW.hr_walk(fa, TS.mp_ns(m), 0n, DW.Hz{B.tb_of(TS.Tri, TS.mp_ts(m), TS.Tri{0n, 0n, 0n}), wt, pl}, []))))
  hl2(b, MK.fis_go(fa, 0n, fv, wt, pl, hs), fv, hs, ns, wt, nf)

def hl_of(ok: Bool, +b: M.Body, +m: TS.Mp, +ns: List<&2, Nt>) -> List<&2, DW.Gl>:
  match ok:
    case False{}: []
    case True{}:
      +nf = List.length(&2, Ty.Face, Ty.brep_fas(M.bd_brep(b)))
      hl1(b, m, ns, B.tb_of(V.Point, DW.wpts(TS.mp_ps(m), M.bd_pl(b)), z0p()), MK.fv_tab(TS.mp_ts(m), DW.fid_go(TS.mp_ns(m), 0n, []), nf), nf)

def draw_m(+b: M.Body, +m: TS.Mp, +q: M10.Q, +nd: U64, +ns: List<&2, Nt>) -> DW.Dw:
  DW.draw_b2(b, m, q, nd, hl_of(TS.mp_ok(m), b, m, ns))

def draw(+b: M.Body, +nd: U64, +es: List<&2, KSD.Ent>) -> DW.Dw:
  +q = M10.q_mk(0.05f64, 0.05f64, 10000000n, 0u64)
  draw_m(b, TS.mesh_of(b, q), q, nd, nts(es))
