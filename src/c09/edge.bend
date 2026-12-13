import Base
import ../c00/types.bend as T
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c03/ops.bend as GO
import ../c04/types.bend as Ty
import ../base/par.bend as B
import ../base/num.bend as NU
import ../c06/build.bend as BD
import ../c06/prof.bend as F
import ../c06/xp.bend as X
import ../c06/iv.bend as I
import ../k1/sf.bend as KSF
import ./feat.bend as F9

type EF2 is Data:
  EF2{ n: Nat, f0: Nat, f1: Nat }

type EP is Data:
  EP{ fa: String, fb: String, f0: Nat, f1: Nat, seam: Bool, open: Bool }

type EDir is Data:
  EDir{ ok: Bool, fwd: Bool }

type EInfo is Data:
  EInfo{
    code: U64,
    ei: Nat,
    kind: U64,
    f1: Nat,
    f2: Nat,
    p0: V.Point,
    p1: V.Point,
    dir: V.Dir,
    len: F64,
    n1: V.Dir,
    n2: V.Dir,
    sense: U64,
    c: V.Point,
    u: V.Dir,
    v: V.Dir,
    r: F64,
    pfi: Nat,
    hole: Bool
  }

type EFr is Data:
  EFr{ ok: Bool, o: V.Point, u: V.Dir, w: V.Dir, n: V.Dir }

type ToolSpec is Data:
  ToolSpec{ ok: Bool, is_union: Bool, fr: EFr, rg: F.Region, z0: F64, z1: F64 }

type Poly2 is Data:
  Poly2{ ok: Bool, xs: List<&2, F64>, ys: List<&2, F64> }

type ClipF is Data:
  ClipF{ pts: List<&2, V.Point>, cuts: List<&2, V.Point> }

type ClipP is Data:
  ClipP{ faces: List<&2, List<&2, V.Point>>, cuts: List<&2, V.Point> }

type VUniq is Data:
  VUniq{ vs: List<&2, V.Point>, idx: Nat }

type EEdge is Data:
  EEdge{ a: Nat, b: Nat }

type EBuild is Data:
  EBuild{ es: List<&2, EEdge>, idx: Nat, fwd: Bool }

type FBuild is Data:
  FBuild{ es: List<&2, EEdge>, uses: List<&2, BD.Use> }

type PBuild is Data:
  PBuild{ es: List<&2, EEdge>, fs: List<&2, BD.FS> }

type AngP is Data:
  AngP{ a: F64, p: V.Point }

type ShellBt is Data:
  ShellBt{ ok: Bool, bt: BD.Bt }

def pi() -> F64:
  F64{4614256656552045848u64}

def pt3(+x: F64, +y: F64, +z: F64) -> V.Point:
  V.Pt{x, y, z}

def dr3(+x: F64, +y: F64, +z: F64) -> V.Dir:
  V.Dr{x, y, z}

def xk(+v: F64) -> X.Xp:
  X.X_k{v}

def vsub(+a: V.Point, +b: V.Point) -> V.Dir:
  V.Dr{F64.sub(V.pt_x(a), V.pt_x(b)), F64.sub(V.pt_y(a), V.pt_y(b)), F64.sub(V.pt_z(a), V.pt_z(b))}

def dadd(+a: V.Dir, +b: V.Dir) -> V.Dir:
  V.Dr{F64.add(V.dr_x(a), V.dr_x(b)), F64.add(V.dr_y(a), V.dr_y(b)), F64.add(V.dr_z(a), V.dr_z(b))}

def dsub(+a: V.Dir, +b: V.Dir) -> V.Dir:
  V.Dr{F64.sub(V.dr_x(a), V.dr_x(b)), F64.sub(V.dr_y(a), V.dr_y(b)), F64.sub(V.dr_z(a), V.dr_z(b))}

def dsc(+k: F64, +d: V.Dir) -> V.Dir:
  V.Dr{F64.mul(k, V.dr_x(d)), F64.mul(k, V.dr_y(d)), F64.mul(k, V.dr_z(d))}

def dneg(+d: V.Dir) -> V.Dir:
  V.Dr{F64.neg(V.dr_x(d)), F64.neg(V.dr_y(d)), F64.neg(V.dr_z(d))}

def ddot(+a: V.Dir, +b: V.Dir) -> F64:
  F64.add(F64.add(F64.mul(V.dr_x(a), V.dr_x(b)), F64.mul(V.dr_y(a), V.dr_y(b))), F64.mul(V.dr_z(a), V.dr_z(b)))

def dcross(+a: V.Dir, +b: V.Dir) -> V.Dir:
  V.Dr{
    F64.sub(F64.mul(V.dr_y(a), V.dr_z(b)), F64.mul(V.dr_z(a), V.dr_y(b))),
    F64.sub(F64.mul(V.dr_z(a), V.dr_x(b)), F64.mul(V.dr_x(a), V.dr_z(b))),
    F64.sub(F64.mul(V.dr_x(a), V.dr_y(b)), F64.mul(V.dr_y(a), V.dr_x(b)))
  }

def dlen(+d: V.Dir) -> F64:
  F64.sqrt(ddot(d, d))

def dunit(+d: V.Dir) -> V.Dir:
  +l = dlen(d)
  Bool.pick(V.Dir, F64.is_lt(1.0e-15f64, l), dsc(F64.div(1.0f64, l), d), V.Dr{0.0f64, 0.0f64, 0.0f64})

def pmove(+p: V.Point, +k: F64, +d: V.Dir) -> V.Point:
  pt3(F64.add(V.pt_x(p), F64.mul(k, V.dr_x(d))),
      F64.add(V.pt_y(p), F64.mul(k, V.dr_y(d))),
      F64.add(V.pt_z(p), F64.mul(k, V.dr_z(d))))

def plerp(+a: V.Point, +b: V.Point, +t: F64) -> V.Point:
  +s = F64.sub(1.0f64, t)
  pt3(F64.add(F64.mul(s, V.pt_x(a)), F64.mul(t, V.pt_x(b))),
      F64.add(F64.mul(s, V.pt_y(a)), F64.mul(t, V.pt_y(b))),
      F64.add(F64.mul(s, V.pt_z(a)), F64.mul(t, V.pt_z(b))))

def pdot(+a: V.Point, +b: V.Point, +d: V.Dir) -> F64:
  ddot(vsub(b, a), d)

def pdist(+a: V.Point, +b: V.Point) -> F64:
  dlen(vsub(b, a))

def pmid(+a: V.Point, +b: V.Point) -> V.Point:
  plerp(a, b, 0.5f64)

def f_pos(+x: F64) -> Bool:
  Bool.and(T.is_finite(x), F64.is_lt(0.0f64, x))

def str_le_zz(a: String, done: Bool, b: String, +res: Bool) -> Bool:
  match a:
    case SNil{}: Bool.pick(Bool, done, res, True{})
    case SCon{+ca, ta}:
      match done:
        case True{}: res
        case False{}:
          match b:
            case SNil{}: False{}
            case SCon{+cb, tb}:
              +ua = Char.to_u32(ca)
              +ub = Char.to_u32(cb)
              str_le_zz(ta, Bool.not(U32.is_eq(ua, ub)), tb, U32.is_lt(ua, ub))

def str_le(+a: String, +b: String) -> Bool:
  str_le_zz(a, False{}, b, True{})

def ef2_add(x: EF2, +fi: Nat) -> EF2:
  EF2{n, f0, f1} = x
  match n:
    case 0n: EF2{1n, fi, fi}
    case 1n: EF2{2n, f0, fi}
    case _: EF2{n, f0, f1}

def ef2_rep(n: Nat, +acc: List<&2, EF2>) -> List<&2, EF2>:
  match n:
    case 0n: acc
    case 1n+m: ef2_rep(m, EF2{0n, 0n, 0n} <> acc)

def adj_set(inr: Bool, +tb: B.Tb<&2, EF2>, +ei: Nat, +fi: Nat) -> B.Tb<&2, EF2>:
  match inr:
    case False{}: tb
    case True{}:
      +u = U32.from_nat(ei)
      B.tb_set(EF2, tb, u, ef2_add(B.tb_get(EF2, tb, u), fi))

def adj_hcs(hs: List<&2, Ty.HCoedge>, +tc: B.Tb<&2, Ty.Coedge>, +ne: Nat, +fi: Nat, +tb: B.Tb<&2, EF2>) -> B.Tb<&2, EF2>:
  match hs:
    case []: tb
    case +h <> t:
      +ce = B.tb_get(Ty.Coedge, tc, U32.from_nat(Ty.hc_idx(h)))
      +ei = Ty.he_idx(Ty.ce_edge(ce))
      adj_hcs(t, tc, ne, fi, adj_set(Nat.is_lt(ei, ne), tb, ei, fi))

def adj_hls(ls: List<&2, Ty.HLoop>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +ne: Nat, +fi: Nat, +tb: B.Tb<&2, EF2>) -> B.Tb<&2, EF2>:
  match ls:
    case []: tb
    case +h <> t:
      +lp = B.tb_get(Ty.Loop, tl, U32.from_nat(Ty.hlp_idx(h)))
      adj_hls(t, tl, tc, ne, fi, adj_hcs(Ty.lp_ces(lp), tc, ne, fi, tb))

def adj_fas(fs: List<&2, Ty.Face>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +ne: Nat, +fi: Nat, +tb: B.Tb<&2, EF2>) -> B.Tb<&2, EF2>:
  match fs:
    case []: tb
    case +f <> t:
      adj_fas(t, tl, tc, ne, Nat.add(fi, 1n), adj_hls(Ty.fa_loops(f), tl, tc, ne, fi, tb))

def adj_of(+br: Ty.Brep) -> B.Tb<&2, EF2>:
  +ne = List.length(&2, Ty.Edge, Ty.brep_es(br))
  +tl = B.tb_of(Ty.Loop, Ty.brep_lps(br), Ty.Lp{0u64, [], Ty.LK_outer{}})
  +tc = B.tb_of(Ty.Coedge, Ty.brep_ces(br), Ty.Ce{0u64, Ty.HE{0n, 0u64}, True{}, G.GV_f{0.0f64}})
  +tb0 = B.tb_of(EF2, ef2_rep(ne, []), EF2{0n, 0n, 0n})
  adj_fas(Ty.brep_fas(br), tl, tc, ne, 0n, tb0)

def fns_names_list(fns: List<&2, BD.Fn>) -> List<&2, String>:
  match fns:
    case []: []
    case +f <> t: BD.fn_name(f) <> fns_names_list(t)

def fns_tb_of(+fns: List<&2, BD.Fn>) -> B.Tb<&2, String>:
  B.tb_of(String, fns_names_list(fns), "?")

def fn_get_ok(ok: Bool, +tb: B.Tb<&2, String>, +fi: Nat) -> String:
  match ok:
    case True{}: B.tb_get(String, tb, U32.from_nat(fi))
    case False{}: "?"

def fn_get(+tb: B.Tb<&2, String>, +nf: Nat, +fi: Nat) -> String:
  fn_get_ok(Nat.is_lt(fi, nf), tb, fi)

def ep_of_ef2(x: EF2, +ftb: B.Tb<&2, String>, +nf: Nat) -> EP:
  EF2{n, +f0, +f1} = x
  match n:
    case 0n: EP{"?", "?", 0n, 0n, False{}, True{}}
    case 1n:
      +s0 = fn_get(ftb, nf, f0)
      EP{s0, "?", f0, f0, False{}, True{}}
    case _:
      +s0 = fn_get(ftb, nf, f0)
      +s1 = fn_get(ftb, nf, f1)
      +sm = Nat.is_eq(f0, f1)
      +sw = str_le(s0, s1)
      EP{Bool.pick(String, sw, s0, s1), Bool.pick(String, sw, s1, s0),
         Bool.pick(Nat, sw, f0, f1), Bool.pick(Nat, sw, f1, f0), sm, False{}}

def ep_fa(e: EP) -> String:
  EP{fa, fb, f0, f1, sm, op} = e
  fa

def ep_fb(e: EP) -> String:
  EP{fa, fb, f0, f1, sm, op} = e
  fb

def ep_f0(e: EP) -> Nat:
  EP{fa, fb, f0, f1, sm, op} = e
  f0

def ep_f1(e: EP) -> Nat:
  EP{fa, fb, f0, f1, sm, op} = e
  f1

def ep_seam(e: EP) -> Bool:
  EP{fa, fb, f0, f1, sm, op} = e
  sm

def ep_open(e: EP) -> Bool:
  EP{fa, fb, f0, f1, sm, op} = e
  op

def edge_pair(+ei: Nat, +adj: B.Tb<&2, EF2>, +ftb: B.Tb<&2, String>, +nf: Nat) -> EP:
  ep_of_ef2(B.tb_get(EF2, adj, U32.from_nat(ei)), ftb, nf)

def edge_group_str(+ei: Nat, +adj: B.Tb<&2, EF2>, +ftb: B.Tb<&2, String>, +nf: Nat) -> String:
  +ep = edge_pair(ei, adj, ftb, nf)
  "g e" ++ Nat.show(ei) ++ " " ++ ep_fa(ep) ++ " " ++ ep_fb(ep) ++ "\n"

def edge_group_buf(acc: ByteBuf, +ei: Nat, +adj: B.Tb<&2, EF2>, +ftb: B.Tb<&2, String>, +nf: Nat) -> ByteBuf:
  +ep = edge_pair(ei, adj, ftb, nf)
  +b1 = ByteBuf.push_u64(ByteBuf.push_str(acc, "g e"), U64.from_nat(ei))
  +b2 = ByteBuf.push_str(ByteBuf.push_u8(b1, 32), ep_fa(ep))
  +b3 = ByteBuf.push_str(ByteBuf.push_u8(b2, 32), ep_fb(ep))
  ByteBuf.push_u8(b3, 10)

def fa_out_n_sf(s: G.GVal, +same: Bool) -> EFr:
  match s:
    case G.GV_pl{w}:
      G.Pl{+o, +u, +v} = w
      +n0 = dunit(dcross(u, v))
      +n = Bool.pick(V.Dir, same, n0, dneg(n0))
      +ok = F64.is_lt(0.5f64, dlen(n))
      EFr{ok, o, u, v, n}
    case G.GV_bp{w}:
      +sf = KSF.sf_of(G.GV_bp{w})
      +ispl = U64.is_eq(KSF.sf_kind(sf), KSF.k_plane())
      +n0 = dunit(KSF.sf_a(sf))
      +n = Bool.pick(V.Dir, same, n0, dneg(n0))
      +ok = Bool.and(ispl, F64.is_lt(0.5f64, dlen(n)))
      EFr{ok, KSF.sf_o(sf), KSF.sf_e1(sf), KSF.sf_e2(sf), n}
    case _: EFr{False{}, pt3(0.0f64, 0.0f64, 0.0f64), dr3(1.0f64, 0.0f64, 0.0f64), dr3(0.0f64, 1.0f64, 0.0f64), dr3(0.0f64, 0.0f64, 1.0f64)}

def fa_out_n(f: Ty.Face) -> EFr:
  Ty.Fa{g, s, ls, same, slv, sla} = f
  fa_out_n_sf(s, same)

def efr_ok(f: EFr) -> Bool:
  EFr{ok, o, u, w, n} = f
  ok

def efr_o(f: EFr) -> V.Point:
  EFr{ok, o, u, w, n} = f
  o

def efr_u(f: EFr) -> V.Dir:
  EFr{ok, o, u, w, n} = f
  u

def efr_w(f: EFr) -> V.Dir:
  EFr{ok, o, u, w, n} = f
  w

def efr_n(f: EFr) -> V.Dir:
  EFr{ok, o, u, w, n} = f
  n

def ts_ok(s: ToolSpec) -> Bool:
  ToolSpec{ok, u, fr, rg, z0, z1} = s
  ok

def ts_union(s: ToolSpec) -> Bool:
  ToolSpec{ok, u, fr, rg, z0, z1} = s
  u

def ts_fr(s: ToolSpec) -> EFr:
  ToolSpec{ok, u, fr, rg, z0, z1} = s
  fr

def ts_rg(s: ToolSpec) -> F.Region:
  ToolSpec{ok, u, fr, rg, z0, z1} = s
  rg

def ts_z0(s: ToolSpec) -> F64:
  ToolSpec{ok, u, fr, rg, z0, z1} = s
  z0

def ts_z1(s: ToolSpec) -> F64:
  ToolSpec{ok, u, fr, rg, z0, z1} = s
  z1

def edir_ok(d: EDir) -> Bool:
  EDir{ok, fwd} = d
  ok

def edir_fwd(d: EDir) -> Bool:
  EDir{ok, fwd} = d
  fwd

def ce_dir_hcs_zz(hs: List<&2, Ty.HCoedge>, done: Bool, +acc: Bool, +tc: B.Tb<&2, Ty.Coedge>, +ei: Nat) -> EDir:
  match hs:
    case []: EDir{done, acc}
    case +h <> t:
      match done:
        case True{}: EDir{True{}, acc}
        case False{}:
          +ce = B.tb_get(Ty.Coedge, tc, U32.from_nat(Ty.hc_idx(h)))
          +hit = Nat.is_eq(Ty.he_idx(Ty.ce_edge(ce)), ei)
          ce_dir_hcs_zz(t, hit, Bool.pick(Bool, hit, Ty.ce_fwd(ce), acc), tc, ei)

def ce_dir_hls_zz(ls: List<&2, Ty.HLoop>, done: Bool, +acc: Bool, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +ei: Nat) -> EDir:
  match ls:
    case []: EDir{done, acc}
    case +h <> t:
      match done:
        case True{}: EDir{True{}, acc}
        case False{}:
          +r = ce_dir_hcs_zz(Ty.lp_ces(B.tb_get(Ty.Loop, tl, U32.from_nat(Ty.hlp_idx(h)))), False{}, True{}, tc, ei)
          +ok = edir_ok(r)
          ce_dir_hls_zz(t, ok, Bool.pick(Bool, ok, edir_fwd(r), acc), tl, tc, ei)

def face_ce_dir(+fa: Ty.Face, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +ei: Nat) -> EDir:
  ce_dir_hls_zz(Ty.fa_loops(fa), False{}, True{}, tl, tc, ei)

def bz_is_line(+w: G.Bez3) -> Bool:
  G.Bz{+p0, +p1, +p2, +p3} = w
  +ld = vsub(p3, p0)
  +l2 = ddot(ld, ld)
  +d1 = vsub(p1, p0)
  +d2 = vsub(p2, p0)
  +u1 = F64.div(ddot(d1, ld), l2)
  +u2 = F64.div(ddot(d2, ld), l2)
  +lim = F64.mul(1.0e-11f64, l2)
  +col = Bool.and(F64.is_le(dlen(dcross(d1, ld)), lim), F64.is_le(dlen(dcross(d2, ld)), lim))
  +mon = Bool.and(F64.is_le(0.0f64, u1), Bool.and(F64.is_le(u1, u2), F64.is_le(u2, 1.0f64)))
  Bool.and(F64.is_lt(1.0e-24f64, l2), Bool.and(col, mon))

def ed_kind_code(k: Ty.EdgeKind) -> U64:
  match k:
    case Ty.EK_degenerate{}: 9u64
    case Ty.EK_curve{cv, d}:
      match cv:
        case G.GV_ln{w}: 0u64
        case G.GV_cc{w}: 1u64
        case G.GV_rq{w}: 2u64
        case G.GV_bz{+w}: Bool.pick(U64, bz_is_line(w), 0u64, 3u64)
        case _: 4u64

def ed_kind_name(+c: U64) -> String:
  match c:
    case 0u64: "line"
    case 1u64: "circle"
    case 2u64: "rquad"
    case 3u64: "bez3"
    case _: "curve"

def bz_len_go(n: Nat, +i: Nat, +w: G.Bez3, +prev: V.Point, +acc: F64) -> F64:
  match n:
    case 0n: acc
    case 1n+m:
      +t = F64.div(U64.to_f64(U64.from_nat(i)), 16.0f64)
      +q = G.gres_p(GO.bez3_eval(w, t))
      bz_len_go(m, Nat.add(i, 1n), w, q, F64.add(acc, pdist(prev, q)))

def ed_len_bz(lin: Bool, +w: G.Bez3, +p0: V.Point, +p1: V.Point) -> F64:
  match lin:
    case True{}: pdist(p0, p1)
    case False{}:
      +q0 = G.gres_p(GO.bez3_eval(w, 0.0f64))
      bz_len_go(16n, 1n, w, q0, 0.0f64)

def ed_len_cv(cv: G.GVal, dom: G.Dom, +p0: V.Point, +p1: V.Point) -> F64:
  match cv:
    case G.GV_ln{w}: pdist(p0, p1)
    case G.GV_cc{w}:
      G.Cc{c, u, v, +r} = w
      G.Dom{+lo, +hi} = dom
      F64.mul(r, F64.abs(F64.sub(hi, lo)))
    case G.GV_bz{+w}: ed_len_bz(bz_is_line(w), w, p0, p1)
    case _: pdist(p0, p1)

def ed_len(k: Ty.EdgeKind, +p0: V.Point, +p1: V.Point) -> F64:
  match k:
    case Ty.EK_degenerate{}: 0.0f64
    case Ty.EK_curve{cv, dom}: ed_len_cv(cv, dom, p0, p1)

def pl_pt_m(+p: V.Point, +m: V.Mat3, +tx: F64, +ty: F64, +tz: F64) -> V.Point:
  V.M3{+a, +b, +c, +d, +e, +f, +g, +h, +i} = m
  +x = V.pt_x(p)
  +y = V.pt_y(p)
  +z = V.pt_z(p)
  pt3(F64.add(F64.add(F64.add(F64.mul(a, x), F64.mul(b, y)), F64.mul(c, z)), tx),
      F64.add(F64.add(F64.add(F64.mul(d, x), F64.mul(e, y)), F64.mul(f, z)), ty),
      F64.add(F64.add(F64.add(F64.mul(g, x), F64.mul(h, y)), F64.mul(i, z)), tz))

def pt_str(+p: V.Point) -> String:
  "(" ++ NU.f_show(F64.add(V.pt_x(p), 0.0f64)) ++ "," ++ NU.f_show(F64.add(V.pt_y(p), 0.0f64)) ++ "," ++ NU.f_show(F64.add(V.pt_z(p), 0.0f64)) ++ ")"

def fa_cyl_same(f: Ty.Face) -> Bool:
  Ty.Fa{g, s, ls, same, slv, sla} = f
  same

def fa_is_cyl_cone(s: G.GVal) -> Bool:
  match s:
    case G.GV_cy{w}: True{}
    case G.GV_co{w}: True{}
    case _: False{}

def fa_surf_cyl_cone(f: Ty.Face) -> Bool:
  Ty.Fa{g, s, ls, same, slv, sla} = f
  fa_is_cyl_cone(s)

def fa_cyl_axis_dir(s: G.GVal) -> V.Dir:
  match s:
    case G.GV_cy{w}:
      G.Cy{o, a, r} = w
      dunit(a)
    case G.GV_co{w}:
      G.Co{o, a, k} = w
      dunit(a)
    case _: dr3(0.0f64, 0.0f64, 0.0f64)

def fa_axis(f: Ty.Face) -> V.Dir:
  Ty.Fa{g, s, ls, same, slv, sla} = f
  fa_cyl_axis_dir(s)

def fa_v_z_max(hs: List<&2, Ty.HCoedge>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>, +c: V.Point, +n: V.Dir, +acc: F64) -> F64:
  match hs:
    case []: acc
    case +h <> t:
      +ed = B.tb_get(Ty.Edge, te, U32.from_nat(Ty.he_idx(Ty.ce_edge(B.tb_get(Ty.Coedge, tc, U32.from_nat(Ty.hc_idx(h)))))))
      +p0 = Ty.vx_p(B.tb_get(Ty.Vertex, tv, U32.from_nat(Ty.hv_idx(Ty.ed_v0(ed)))))
      +p1 = Ty.vx_p(B.tb_get(Ty.Vertex, tv, U32.from_nat(Ty.hv_idx(Ty.ed_v1(ed)))))
      +d0 = pdot(c, p0, n)
      +d1 = pdot(c, p1, n)
      +m = Bool.pick(F64, F64.is_lt(F64.abs(d0), F64.abs(d1)), d1, d0)
      fa_v_z_max(t, tc, te, tv, c, n, Bool.pick(F64, F64.is_lt(F64.abs(acc), F64.abs(m)), m, acc))

def fa_hls_z_max(ls: List<&2, Ty.HLoop>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>, +c: V.Point, +n: V.Dir, +acc: F64) -> F64:
  match ls:
    case []: acc
    case +h <> t:
      +lp = B.tb_get(Ty.Loop, tl, U32.from_nat(Ty.hlp_idx(h)))
      fa_hls_z_max(t, tl, tc, te, tv, c, n, fa_v_z_max(Ty.lp_ces(lp), tc, te, tv, c, n, acc))

def fa_v_sum(hs: List<&2, Ty.HCoedge>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>, +ax: F64, +ay: F64, +az: F64, +cnt: Nat) -> V.Point:
  match hs:
    case []:
      +d = Bool.pick(F64, Nat.is_eq(cnt, 0n), 1.0f64, U64.to_f64(U64.from_nat(cnt)))
      pt3(F64.div(ax, d), F64.div(ay, d), F64.div(az, d))
    case +h <> t:
      +ed = B.tb_get(Ty.Edge, te, U32.from_nat(Ty.he_idx(Ty.ce_edge(B.tb_get(Ty.Coedge, tc, U32.from_nat(Ty.hc_idx(h)))))))
      +p0 = Ty.vx_p(B.tb_get(Ty.Vertex, tv, U32.from_nat(Ty.hv_idx(Ty.ed_v0(ed)))))
      +p1 = Ty.vx_p(B.tb_get(Ty.Vertex, tv, U32.from_nat(Ty.hv_idx(Ty.ed_v1(ed)))))
      fa_v_sum(t, tc, te, tv,
        F64.add(ax, F64.add(V.pt_x(p0), V.pt_x(p1))),
        F64.add(ay, F64.add(V.pt_y(p0), V.pt_y(p1))),
        F64.add(az, F64.add(V.pt_z(p0), V.pt_z(p1))),
        Nat.add(cnt, 2n))

def face_cent_lps(ls: List<&2, Ty.HLoop>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>, +fb: V.Point) -> V.Point:
  match ls:
    case []: fb
    case +h <> t:
      +lp = B.tb_get(Ty.Loop, tl, U32.from_nat(Ty.hlp_idx(h)))
      fa_v_sum(Ty.lp_ces(lp), tc, te, tv, 0.0f64, 0.0f64, 0.0f64, 0n)

def face_cent(+br: Ty.Brep, +fi: Nat) -> V.Point:
  +tf = B.tb_of(Ty.Face, Ty.brep_fas(br), Ty.Fa{0u64, G.GV_f{0.0f64}, [], True{}, 0.0f64, 0.0f64})
  +tl = B.tb_of(Ty.Loop, Ty.brep_lps(br), Ty.Lp{0u64, [], Ty.LK_outer{}})
  +tc = B.tb_of(Ty.Coedge, Ty.brep_ces(br), Ty.Ce{0u64, Ty.HE{0n, 0u64}, True{}, G.GV_f{0.0f64}})
  +te = B.tb_of(Ty.Edge, Ty.brep_es(br), Ty.Ed{0u64, Ty.HV{0n, 0u64}, Ty.HV{0n, 0u64}, Ty.EK_degenerate{}})
  +tv = B.tb_of(Ty.Vertex, Ty.brep_vs(br), Ty.Vx{0u64, pt3(0.0f64, 0.0f64, 0.0f64)})
  +fa = B.tb_get(Ty.Face, tf, U32.from_nat(fi))
  face_cent_lps(Ty.fa_loops(fa), tl, tc, te, tv, efr_o(fa_out_n(fa)))

def face_efr(+br: Ty.Brep, +fi: Nat) -> EFr:
  +tf = B.tb_of(Ty.Face, Ty.brep_fas(br), Ty.Fa{0u64, G.GV_f{0.0f64}, [], True{}, 0.0f64, 0.0f64})
  fa_out_n(B.tb_get(Ty.Face, tf, U32.from_nat(fi)))

def line_sense(+n1: V.Dir, +n2: V.Dir, +p0: V.Point, +p1: V.Point, +fwd1: Bool) -> U64:
  +e0 = dunit(vsub(p1, p0))
  +e1 = Bool.pick(V.Dir, fwd1, e0, dneg(e0))
  +t1 = dcross(n1, e1)
  +s = ddot(t1, n2)
  Bool.pick(U64, F64.is_lt(s, F64.neg(1.0e-7f64)), 1u64,
    Bool.pick(U64, F64.is_lt(1.0e-7f64, s), 2u64, 0u64))

def circ_sense_exact(+fa_pl: Ty.Face, +fa_cv: Ty.Face, +c: V.Point, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>) -> U64:
  +npl = efr_n(fa_out_n(fa_pl))
  +zext = fa_hls_z_max(Ty.fa_loops(fa_cv), tl, tc, te, tv, c, npl, 0.0f64)
  Bool.pick(U64, F64.is_lt(0.0f64, zext), 2u64, 1u64)

def ed_cc_c(k: Ty.EdgeKind) -> V.Point:
  match k:
    case Ty.EK_curve{G.GV_cc{G.Cc{c, u, v, r}}, d}: c
    case _: pt3(0.0f64, 0.0f64, 0.0f64)

def ed_cc_u(k: Ty.EdgeKind) -> V.Dir:
  match k:
    case Ty.EK_curve{G.GV_cc{G.Cc{c, u, v, r}}, d}: dunit(u)
    case _: dr3(1.0f64, 0.0f64, 0.0f64)

def ed_cc_v(k: Ty.EdgeKind) -> V.Dir:
  match k:
    case Ty.EK_curve{G.GV_cc{G.Cc{c, u, v, r}}, d}: dunit(v)
    case _: dr3(0.0f64, 1.0f64, 0.0f64)

def ed_cc_r(k: Ty.EdgeKind) -> F64:
  match k:
    case Ty.EK_curve{G.GV_cc{G.Cc{c, u, v, r}}, d}: r
    case _: 0.0f64

def sense_word(+s: U64) -> String:
  match s:
    case 1u64: "convex"
    case 2u64: "concave"
    case 3u64: "seam"
    case 4u64: "open"
    case _: "smooth"

def ed_sense_ln(ok: Bool, +n1: V.Dir, +n2: V.Dir, +p0: V.Point, +p1: V.Point, +fa0: Ty.Face, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +ei: Nat) -> U64:
  match ok:
    case True{}: line_sense(n1, n2, p0, p1, edir_fwd(face_ce_dir(fa0, tl, tc, ei)))
    case False{}: 0u64

def ed_sense_cc2(ok: Bool, +fa1: Ty.Face, +fa0: Ty.Face, +c: V.Point, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>) -> U64:
  match ok:
    case True{}: circ_sense_exact(fa1, fa0, c, tl, tc, te, tv)
    case False{}: 0u64

def ed_sense_cc1(ok: Bool, +ok2: Bool, +fa0: Ty.Face, +fa1: Ty.Face, +c: V.Point, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>) -> U64:
  match ok:
    case True{}: circ_sense_exact(fa0, fa1, c, tl, tc, te, tv)
    case False{}: ed_sense_cc2(ok2, fa1, fa0, c, tl, tc, te, tv)

def ed_sense_kc_go(kc: U64, +fa0: Ty.Face, +fa1: Ty.Face, +fr0: EFr, +fr1: EFr, +e: Ty.Edge, +p0: V.Point, +p1: V.Point, +ei: Nat,
    +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>) -> U64:
  match kc:
    case 0u64: ed_sense_ln(Bool.and(efr_ok(fr0), efr_ok(fr1)), efr_n(fr0), efr_n(fr1), p0, p1, fa0, tl, tc, ei)
    case 1u64:
      +c = ed_cc_c(Ty.ed_kind(e))
      +ok0 = Bool.and(efr_ok(fr0), fa_surf_cyl_cone(fa1))
      +ok1 = Bool.and(efr_ok(fr1), fa_surf_cyl_cone(fa0))
      ed_sense_cc1(ok0, ok1, fa0, fa1, c, tl, tc, te, tv)
    case _: 0u64

def ed_sense_kc(+kc: U64, +ep: EP, +e: Ty.Edge, +p0: V.Point, +p1: V.Point, +ei: Nat,
    +tf: B.Tb<&2, Ty.Face>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>) -> U64:
  +fa0 = B.tb_get(Ty.Face, tf, U32.from_nat(ep_f0(ep)))
  +fa1 = B.tb_get(Ty.Face, tf, U32.from_nat(ep_f1(ep)))
  +fr0 = fa_out_n(fa0)
  +fr1 = fa_out_n(fa1)
  ed_sense_kc_go(kc, fa0, fa1, fr0, fr1, e, p0, p1, ei, tl, tc, te, tv)

def ed_sense_sm(sm: Bool, +kc: U64, +ep: EP, +e: Ty.Edge, +p0: V.Point, +p1: V.Point, +ei: Nat,
    +tf: B.Tb<&2, Ty.Face>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>) -> U64:
  match sm:
    case True{}: 3u64
    case False{}: ed_sense_kc(kc, ep, e, p0, p1, ei, tf, tl, tc, te, tv)

def ed_sense_op(op: Bool, +kc: U64, +ep: EP, +e: Ty.Edge, +p0: V.Point, +p1: V.Point, +ei: Nat,
    +tf: B.Tb<&2, Ty.Face>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>) -> U64:
  match op:
    case True{}: 4u64
    case False{}: ed_sense_sm(ep_seam(ep), kc, ep, e, p0, p1, ei, tf, tl, tc, te, tv)

def ed_sense_go(+kc: U64, +ep: EP, +e: Ty.Edge, +p0: V.Point, +p1: V.Point, +ei: Nat,
    +tf: B.Tb<&2, Ty.Face>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>) -> U64:
  ed_sense_op(ep_open(ep), kc, ep, e, p0, p1, ei, tf, tl, tc, te, tv)

def ed_deg_ok(ok: Bool, +n0: V.Dir, +n1: V.Dir) -> String:
  match ok:
    case False{}: ""
    case True{}:
      +dt = F64.max(F64.neg(1.0f64), F64.min(1.0f64, F64.neg(ddot(n0, n1))))
      +ang = F64.div(F64.mul(KSF.fatan2(F64.sqrt(F64.max(0.0f64, F64.sub(1.0f64, F64.mul(dt, dt)))), dt), 180.0f64), pi())
      " deg=" ++ NU.f_show(ang)

def ed_deg_on(on: Bool, +ep: EP, +tf: B.Tb<&2, Ty.Face>) -> String:
  match on:
    case False{}: ""
    case True{}:
      +fr0 = fa_out_n(B.tb_get(Ty.Face, tf, U32.from_nat(ep_f0(ep))))
      +fr1 = fa_out_n(B.tb_get(Ty.Face, tf, U32.from_nat(ep_f1(ep))))
      ed_deg_ok(Bool.and(efr_ok(fr0), efr_ok(fr1)), efr_n(fr0), efr_n(fr1))

def ed_deg_str(+kc: U64, +ep: EP, +tf: B.Tb<&2, Ty.Face>) -> String:
  ed_deg_on(Bool.and(U64.is_eq(kc, 0u64), Bool.and(Bool.not(ep_open(ep)), Bool.not(ep_seam(ep)))), ep, tf)

def edges_rep_one(deg: Bool, +kc: U64, +e: Ty.Edge, +ei: Nat,
    +adj: B.Tb<&2, EF2>, +ftb: B.Tb<&2, String>, +nf: Nat,
    +tf: B.Tb<&2, Ty.Face>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>,
    +m: V.Mat3, +tx: F64, +ty: F64, +tz: F64, +nd: U64) -> String:
  match deg:
    case True{}: ""
    case False{}:
      +ep = edge_pair(ei, adj, ftb, nf)
      +p0 = Ty.vx_p(B.tb_get(Ty.Vertex, tv, U32.from_nat(Ty.hv_idx(Ty.ed_v0(e)))))
      +p1 = Ty.vx_p(B.tb_get(Ty.Vertex, tv, U32.from_nat(Ty.hv_idx(Ty.ed_v1(e)))))
      +len = ed_len(Ty.ed_kind(e), p0, p1)
      +sns = ed_sense_go(kc, ep, e, p0, p1, ei, tf, tl, tc, te, tv)
      +w0 = pl_pt_m(p0, m, tx, ty, tz)
      +w1 = pl_pt_m(p1, m, tx, ty, tz)
      "e" ++ Nat.show(ei) ++ " (edge " ++ U64.show(nd) ++ " " ++ ep_fa(ep) ++ " " ++ ep_fb(ep) ++ ") " ++
        ed_kind_name(kc) ++ " len=" ++ NU.f_show(len) ++ " " ++ sense_word(sns) ++ ed_deg_str(kc, ep, tf) ++
        " p0=" ++ pt_str(w0) ++ " p1=" ++ pt_str(w1) ++ "\n"

def edges_rep_go(es: List<&2, Ty.Edge>, +ei: Nat, +adj: B.Tb<&2, EF2>, +ftb: B.Tb<&2, String>, +nf: Nat,
    +tf: B.Tb<&2, Ty.Face>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>,
    +m: V.Mat3, +tx: F64, +ty: F64, +tz: F64, +nd: U64) -> String:
  match es:
    case []: ""
    case +e <> t:
      +kc = ed_kind_code(Ty.ed_kind(e))
      edges_rep_one(U64.is_eq(kc, 9u64), kc, e, ei, adj, ftb, nf, tf, tl, tc, te, tv, m, tx, ty, tz, nd) ++
        edges_rep_go(t, Nat.add(ei, 1n), adj, ftb, nf, tf, tl, tc, te, tv, m, tx, ty, tz, nd)

def edges_report(+br: Ty.Brep, +fns: List<&2, BD.Fn>, +m: V.Mat3, +tx: F64, +ty: F64, +tz: F64, +nd: U64) -> String:
  +adj = adj_of(br)
  +ftb = fns_tb_of(fns)
  +nf = List.length(&2, BD.Fn, fns)
  +tf = B.tb_of(Ty.Face, Ty.brep_fas(br), Ty.Fa{0u64, G.GV_f{0.0f64}, [], True{}, 0.0f64, 0.0f64})
  +tl = B.tb_of(Ty.Loop, Ty.brep_lps(br), Ty.Lp{0u64, [], Ty.LK_outer{}})
  +tc = B.tb_of(Ty.Coedge, Ty.brep_ces(br), Ty.Ce{0u64, Ty.HE{0n, 0u64}, True{}, G.GV_f{0.0f64}})
  +te = B.tb_of(Ty.Edge, Ty.brep_es(br), Ty.Ed{0u64, Ty.HV{0n, 0u64}, Ty.HV{0n, 0u64}, Ty.EK_degenerate{}})
  +tv = B.tb_of(Ty.Vertex, Ty.brep_vs(br), Ty.Vx{0u64, pt3(0.0f64, 0.0f64, 0.0f64)})
  edges_rep_go(Ty.brep_es(br), 0n, adj, ftb, nf, tf, tl, tc, te, tv, m, tx, ty, tz, nd)

def fn_find_zz(fns: List<&2, BD.Fn>, done: Bool, +i: Nat, +acc: Nat, +nm: String) -> Nat:
  match fns:
    case []: acc
    case +f <> t:
      match done:
        case True{}: acc
        case False{}:
          +hit = String.eq(BD.fn_name(f), nm)
          fn_find_zz(t, hit, Nat.add(i, 1n), Bool.pick(Nat, hit, i, acc), nm)

def fn_find(+fns: List<&2, BD.Fn>, +nm: String) -> Nat:
  fn_find_zz(fns, False{}, 0n, List.length(&2, BD.Fn, fns), nm)

def pair_match(+x: EF2, +f1: Nat, +f2: Nat) -> Bool:
  EF2{n, +a, +b} = x
  Bool.and(Nat.is_eq(n, 2n), Bool.or(Bool.and(Nat.is_eq(a, f1), Nat.is_eq(b, f2)), Bool.and(Nat.is_eq(a, f2), Nat.is_eq(b, f1))))

def shared_edge_zz(left: Nat, done: Bool, +ei: Nat, +adj: B.Tb<&2, EF2>, +f1: Nat, +f2: Nat) -> Nat:
  match left:
    case 0n: ei
    case 1n+m:
      match done:
        case True{}: ei
        case False{}:
          +hit = pair_match(B.tb_get(EF2, adj, U32.from_nat(ei)), f1, f2)
          shared_edge_zz(m, hit, Bool.pick(Nat, hit, ei, Nat.add(ei, 1n)), adj, f1, f2)

def einfo_err(+code: U64) -> EInfo:
  +z0 = pt3(0.0f64, 0.0f64, 0.0f64)
  +dz = dr3(0.0f64, 0.0f64, 1.0f64)
  EInfo{code, 0n, 9u64, 0n, 0n, z0, z0, dz, 0.0f64, dz, dz, 0u64, z0, dz, dz, 0.0f64, 0n, False{}}

def ei_code(x: EInfo) -> U64:
  EInfo{c, ei, k, f1, f2, p0, p1, d, l, n1, n2, s, cc, u, v, r, pfi, ho} = x
  c

def ei_kind(x: EInfo) -> U64:
  EInfo{c, ei, k, f1, f2, p0, p1, d, l, n1, n2, s, cc, u, v, r, pfi, ho} = x
  k

def ei_sense(x: EInfo) -> U64:
  EInfo{c, ei, k, f1, f2, p0, p1, d, l, n1, n2, s, cc, u, v, r, pfi, ho} = x
  s

def ei_p0(x: EInfo) -> V.Point:
  EInfo{c, ei, k, f1, f2, p0, p1, d, l, n1, n2, s, cc, u, v, r, pfi, ho} = x
  p0

def ei_p1(x: EInfo) -> V.Point:
  EInfo{c, ei, k, f1, f2, p0, p1, d, l, n1, n2, s, cc, u, v, r, pfi, ho} = x
  p1

def ei_dir(x: EInfo) -> V.Dir:
  EInfo{c, ei, k, f1, f2, p0, p1, d, l, n1, n2, s, cc, u, v, r, pfi, ho} = x
  d

def ei_len(x: EInfo) -> F64:
  EInfo{c, ei, k, f1, f2, p0, p1, d, l, n1, n2, s, cc, u, v, r, pfi, ho} = x
  l

def ei_n1(x: EInfo) -> V.Dir:
  EInfo{c, ei, k, f1, f2, p0, p1, d, l, n1, n2, s, cc, u, v, r, pfi, ho} = x
  n1

def ei_n2(x: EInfo) -> V.Dir:
  EInfo{c, ei, k, f1, f2, p0, p1, d, l, n1, n2, s, cc, u, v, r, pfi, ho} = x
  n2

def ei_c(x: EInfo) -> V.Point:
  EInfo{c, ei, k, f1, f2, p0, p1, d, l, n1, n2, s, cc, u, v, r, pfi, ho} = x
  cc

def ei_u(x: EInfo) -> V.Dir:
  EInfo{c, ei, k, f1, f2, p0, p1, d, l, n1, n2, s, cc, u, v, r, pfi, ho} = x
  u

def ei_v(x: EInfo) -> V.Dir:
  EInfo{c, ei, k, f1, f2, p0, p1, d, l, n1, n2, s, cc, u, v, r, pfi, ho} = x
  v

def ei_r(x: EInfo) -> F64:
  EInfo{c, ei, k, f1, f2, p0, p1, d, l, n1, n2, s, cc, u, v, r, pfi, ho} = x
  r

def ei_pfi(x: EInfo) -> Nat:
  EInfo{c, ei, k, f1, f2, p0, p1, d, l, n1, n2, s, cc, u, v, r, pfi, ho} = x
  pfi

def ei_hole(x: EInfo) -> Bool:
  EInfo{c, ei, k, f1, f2, p0, p1, d, l, n1, n2, s, cc, u, v, r, pfi, ho} = x
  ho

def einfo_circ(+ei: Nat, +f1: Nat, +f2: Nat, +pfi: Nat, +fa_pl: Ty.Face, +fa_cv: Ty.Face, +e: Ty.Edge,
    +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>) -> EInfo:
  +k = Ty.ed_kind(e)
  +c = ed_cc_c(k)
  +u0 = ed_cc_u(k)
  +r = ed_cc_r(k)
  +npl = efr_n(fa_out_n(fa_pl))
  +u = dunit(dsub(u0, dsc(ddot(u0, npl), npl)))
  +v = dcross(npl, u)
  +sns = circ_sense_exact(fa_pl, fa_cv, c, tl, tc, te, tv)
  +hole = Bool.not(fa_cyl_same(fa_cv))
  +ax = fa_axis(fa_cv)
  +ok = Bool.and(f_pos(r), F64.is_lt(0.5f64, dlen(u)))
  Bool.pick(EInfo, ok,
    EInfo{0u64, ei, 1u64, f1, f2, c, c, npl, F64.mul(2.0f64, F64.mul(pi(), r)), npl, ax, sns, c, u, v, r, pfi, hole},
    einfo_err(2u64))

def einfo_line(+ei: Nat, +f1: Nat, +f2: Nat, +fa1: Ty.Face, +fa2: Ty.Face, +e: Ty.Edge,
    +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +tv: B.Tb<&2, Ty.Vertex>) -> EInfo:
  +fr1 = fa_out_n(fa1)
  +fr2 = fa_out_n(fa2)
  +p0 = Ty.vx_p(B.tb_get(Ty.Vertex, tv, U32.from_nat(Ty.hv_idx(Ty.ed_v0(e)))))
  +p1 = Ty.vx_p(B.tb_get(Ty.Vertex, tv, U32.from_nat(Ty.hv_idx(Ty.ed_v1(e)))))
  +d = dunit(vsub(p1, p0))
  +len = pdist(p0, p1)
  +n1 = efr_n(fr1)
  +n2 = efr_n(fr2)
  +sns = line_sense(n1, n2, p0, p1, edir_fwd(face_ce_dir(fa1, tl, tc, ei)))
  +ok = Bool.and(efr_ok(fr1), Bool.and(efr_ok(fr2), Bool.and(f_pos(len), F64.is_lt(1.0e-6f64, dlen(dcross(n1, n2))))))
  Bool.pick(EInfo, ok,
    EInfo{0u64, ei, 0u64, f1, f2, p0, p1, d, len, n1, n2, sns, p0, n1, n2, 0.0f64, f1, False{}},
    einfo_err(2u64))

def einfo_cc2(ok: Bool, +ei: Nat, +f1: Nat, +f2: Nat, +fa1: Ty.Face, +fa2: Ty.Face, +e: Ty.Edge,
    +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>) -> EInfo:
  match ok:
    case True{}: einfo_circ(ei, f1, f2, f2, fa2, fa1, e, tl, tc, te, tv)
    case False{}: einfo_err(2u64)

def einfo_cc1(ok1: Bool, +ok2: Bool, +ei: Nat, +f1: Nat, +f2: Nat, +fa1: Ty.Face, +fa2: Ty.Face, +e: Ty.Edge,
    +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>) -> EInfo:
  match ok1:
    case True{}: einfo_circ(ei, f1, f2, f1, fa1, fa2, e, tl, tc, te, tv)
    case False{}: einfo_cc2(ok2, ei, f1, f2, fa1, fa2, e, tl, tc, te, tv)

def einfo_at(kc: U64, +ei: Nat, +f1: Nat, +f2: Nat, +fa1: Ty.Face, +fa2: Ty.Face, +e: Ty.Edge,
    +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>) -> EInfo:
  match kc:
    case 0u64: einfo_line(ei, f1, f2, fa1, fa2, e, tl, tc, tv)
    case 1u64:
      +ok1 = Bool.and(efr_ok(fa_out_n(fa1)), fa_surf_cyl_cone(fa2))
      +ok2 = Bool.and(efr_ok(fa_out_n(fa2)), fa_surf_cyl_cone(fa1))
      einfo_cc1(ok1, ok2, ei, f1, f2, fa1, fa2, e, tl, tc, te, tv)
    case _: einfo_err(2u64)

def edge_find_hit(hit: Bool, +br: Ty.Brep, +ei: Nat, +f1: Nat, +f2: Nat) -> EInfo:
  match hit:
    case False{}: einfo_err(2u64)
    case True{}:
      +tf = B.tb_of(Ty.Face, Ty.brep_fas(br), Ty.Fa{0u64, G.GV_f{0.0f64}, [], True{}, 0.0f64, 0.0f64})
      +tl = B.tb_of(Ty.Loop, Ty.brep_lps(br), Ty.Lp{0u64, [], Ty.LK_outer{}})
      +tc = B.tb_of(Ty.Coedge, Ty.brep_ces(br), Ty.Ce{0u64, Ty.HE{0n, 0u64}, True{}, G.GV_f{0.0f64}})
      +te = B.tb_of(Ty.Edge, Ty.brep_es(br), Ty.Ed{0u64, Ty.HV{0n, 0u64}, Ty.HV{0n, 0u64}, Ty.EK_degenerate{}})
      +tv = B.tb_of(Ty.Vertex, Ty.brep_vs(br), Ty.Vx{0u64, pt3(0.0f64, 0.0f64, 0.0f64)})
      +e = B.tb_get(Ty.Edge, te, U32.from_nat(ei))
      +fa1 = B.tb_get(Ty.Face, tf, U32.from_nat(f1))
      +fa2 = B.tb_get(Ty.Face, tf, U32.from_nat(f2))
      einfo_at(ed_kind_code(Ty.ed_kind(e)), ei, f1, f2, fa1, fa2, e, tl, tc, te, tv)

def str_pfx_zz(p: String, ok: Bool, s: String) -> Bool:
  match p:
    case SNil{}: ok
    case SCon{+a, pt}:
      match ok:
        case False{}: False{}
        case True{}:
          match s:
            case SNil{}: False{}
            case SCon{+b, st}: str_pfx_zz(pt, U32.is_eq(Char.to_u32(a), Char.to_u32(b)), st)

def str_pfx(+p: String, +s: String) -> Bool:
  str_pfx_zz(p, True{}, s)

def fn_is_piece_or(eq: Bool, +nm: String, +base: String) -> Bool:
  match eq:
    case True{}: True{}
    case False{}: str_pfx(base ++ ".p", nm)

def fn_is_piece(+nm: String, +base: String) -> Bool:
  fn_is_piece_or(String.eq(nm, base), nm, base)

def fn_has_piece_zz(fns: List<&2, BD.Fn>, hit: Bool, +base: String) -> Bool:
  match fns:
    case []: hit
    case +f <> t:
      match hit:
        case True{}: True{}
        case False{}: fn_has_piece_zz(t, fn_is_piece(BD.fn_name(f), base), base)

def fn_has_piece(+fns: List<&2, BD.Fn>, +base: String) -> Bool:
  fn_has_piece_zz(fns, False{}, base)

def piece_pair_and(a_ok: Bool, +sb: String, +nb: String) -> Bool:
  match a_ok:
    case False{}: False{}
    case True{}: fn_is_piece(sb, nb)

def piece_pair_dir2(hit2: Bool) -> U64:
  match hit2:
    case True{}: 2u64
    case False{}: 0u64

def piece_pair_dir(hit1: Bool, +sa: String, +sb: String, +n1: String, +n2: String) -> U64:
  match hit1:
    case True{}: 1u64
    case False{}: piece_pair_dir2(piece_pair_and(fn_is_piece(sa, n2), sb, n1))

def piece_pair_go(ok2: Bool, +sa: String, +sb: String, +n1: String, +n2: String) -> U64:
  match ok2:
    case False{}: 0u64
    case True{}: piece_pair_dir(piece_pair_and(fn_is_piece(sa, n1), sb, n2), sa, sb, n1, n2)

def piece_pair_match(+x: EF2, +ftb: B.Tb<&2, String>, +nf: Nat, +n1: String, +n2: String) -> U64:
  EF2{n, +a, +b} = x
  +ok2 = Bool.and(Nat.is_eq(n, 2n), Bool.not(Nat.is_eq(a, b)))
  piece_pair_go(ok2, fn_get(ftb, nf, a), fn_get(ftb, nf, b), n1, n2)

def split_edge_zz(left: Nat, done: Bool, +ei: Nat, +adj: B.Tb<&2, EF2>, +ftb: B.Tb<&2, String>, +nf: Nat, +n1: String, +n2: String) -> Nat:
  match left:
    case 0n: ei
    case 1n+m:
      match done:
        case True{}: ei
        case False{}:
          +code = piece_pair_match(B.tb_get(EF2, adj, U32.from_nat(ei)), ftb, nf, n1, n2)
          +hit = Bool.not(U64.is_eq(code, 0u64))
          split_edge_zz(m, hit, Bool.pick(Nat, hit, ei, Nat.add(ei, 1n)), adj, ftb, nf, n1, n2)

def edge_find_split_ef(x: EF2, +br: Ty.Brep, +ei: Nat, +ftb: B.Tb<&2, String>, +nf: Nat, +n1: String, +n2: String) -> EInfo:
  EF2{n, +a, +b} = x
  +d = piece_pair_match(EF2{n, a, b}, ftb, nf, n1, n2)
  +f1 = Bool.pick(Nat, U64.is_eq(d, 2u64), b, a)
  +f2 = Bool.pick(Nat, U64.is_eq(d, 2u64), a, b)
  edge_find_hit(True{}, br, ei, f1, f2)

def edge_find_split_hit(hit: Bool, +br: Ty.Brep, +ei: Nat, +adj: B.Tb<&2, EF2>, +ftb: B.Tb<&2, String>, +nf: Nat, +n1: String, +n2: String) -> EInfo:
  match hit:
    case False{}: einfo_err(2u64)
    case True{}: edge_find_split_ef(B.tb_get(EF2, adj, U32.from_nat(ei)), br, ei, ftb, nf, n1, n2)

def edge_find_split(ok: Bool, +br: Ty.Brep, +fns: List<&2, BD.Fn>, +n1: String, +n2: String) -> EInfo:
  match ok:
    case False{}: einfo_err(1u64)
    case True{}:
      +ne = List.length(&2, Ty.Edge, Ty.brep_es(br))
      +nf = List.length(&2, BD.Fn, fns)
      +adj = adj_of(br)
      +ftb = fns_tb_of(fns)
      +ei = split_edge_zz(ne, False{}, 0n, adj, ftb, nf, n1, n2)
      edge_find_split_hit(Nat.is_lt(ei, ne), br, ei, adj, ftb, nf, n1, n2)

def edge_find_has2(has1: Bool, +br: Ty.Brep, +fns: List<&2, BD.Fn>, +n1: String, +n2: String) -> EInfo:
  match has1:
    case False{}: einfo_err(1u64)
    case True{}: edge_find_split(fn_has_piece(fns, n2), br, fns, n1, n2)

def edge_find_neq(neq: Bool, +br: Ty.Brep, +fns: List<&2, BD.Fn>, +n1: String, +n2: String) -> EInfo:
  match neq:
    case False{}: einfo_err(1u64)
    case True{}: edge_find_has2(fn_has_piece(fns, n1), br, fns, n1, n2)

def edge_find_go(okf: Bool, +br: Ty.Brep, +fns: List<&2, BD.Fn>, +f1: Nat, +f2: Nat, +n1: String, +n2: String) -> EInfo:
  match okf:
    case False{}: edge_find_neq(Bool.not(String.eq(n1, n2)), br, fns, n1, n2)
    case True{}:
      +ne = List.length(&2, Ty.Edge, Ty.brep_es(br))
      +adj = adj_of(br)
      +ei = shared_edge_zz(ne, False{}, 0n, adj, f1, f2)
      edge_find_hit(Nat.is_lt(ei, ne), br, ei, f1, f2)

def edge_find(+br: Ty.Brep, +fns: List<&2, BD.Fn>, +n1: String, +n2: String) -> EInfo:
  +nf = List.length(&2, BD.Fn, fns)
  +f1 = fn_find(fns, n1)
  +f2 = fn_find(fns, n2)
  edge_find_go(Bool.and(Nat.is_lt(f1, nf), Bool.and(Nat.is_lt(f2, nf), Bool.not(Nat.is_eq(f1, f2)))), br, fns, f1, f2, n1, n2)

def cvx_push(keep: Bool, +ep: EP, +acc: List<&2, EP>) -> List<&2, EP>:
  match keep:
    case True{}: ep <> acc
    case False{}: acc

def cvx_one(ok: Bool, +kc: U64, +e: Ty.Edge, +ei: Nat,
    +adj: B.Tb<&2, EF2>, +ftb: B.Tb<&2, String>, +nf: Nat,
    +tf: B.Tb<&2, Ty.Face>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>,
    +acc: List<&2, EP>) -> List<&2, EP>:
  match ok:
    case False{}: acc
    case True{}:
      +ep = edge_pair(ei, adj, ftb, nf)
      +p0 = Ty.vx_p(B.tb_get(Ty.Vertex, tv, U32.from_nat(Ty.hv_idx(Ty.ed_v0(e)))))
      +p1 = Ty.vx_p(B.tb_get(Ty.Vertex, tv, U32.from_nat(Ty.hv_idx(Ty.ed_v1(e)))))
      +sns = ed_sense_go(kc, ep, e, p0, p1, ei, tf, tl, tc, te, tv)
      cvx_push(U64.is_eq(sns, 1u64), ep, acc)

def convex_pairs_go(es: List<&2, Ty.Edge>, +ei: Nat, +adj: B.Tb<&2, EF2>, +ftb: B.Tb<&2, String>, +nf: Nat,
    +tf: B.Tb<&2, Ty.Face>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>,
    +acc: List<&2, EP>) -> List<&2, EP>:
  match es:
    case []: List.reverse(&2, EP, acc)
    case +e <> t:
      +kc = ed_kind_code(Ty.ed_kind(e))
      +acc2 = cvx_one(Bool.or(U64.is_eq(kc, 0u64), U64.is_eq(kc, 1u64)), kc, e, ei, adj, ftb, nf, tf, tl, tc, te, tv, acc)
      convex_pairs_go(t, Nat.add(ei, 1n), adj, ftb, nf, tf, tl, tc, te, tv, acc2)

def convex_pairs(+br: Ty.Brep, +fns: List<&2, BD.Fn>) -> List<&2, EP>:
  +adj = adj_of(br)
  +ftb = fns_tb_of(fns)
  +nf = List.length(&2, BD.Fn, fns)
  +tf = B.tb_of(Ty.Face, Ty.brep_fas(br), Ty.Fa{0u64, G.GV_f{0.0f64}, [], True{}, 0.0f64, 0.0f64})
  +tl = B.tb_of(Ty.Loop, Ty.brep_lps(br), Ty.Lp{0u64, [], Ty.LK_outer{}})
  +tc = B.tb_of(Ty.Coedge, Ty.brep_ces(br), Ty.Ce{0u64, Ty.HE{0n, 0u64}, True{}, G.GV_f{0.0f64}})
  +te = B.tb_of(Ty.Edge, Ty.brep_es(br), Ty.Ed{0u64, Ty.HV{0n, 0u64}, Ty.HV{0n, 0u64}, Ty.EK_degenerate{}})
  +tv = B.tb_of(Ty.Vertex, Ty.brep_vs(br), Ty.Vx{0u64, pt3(0.0f64, 0.0f64, 0.0f64)})
  convex_pairs_go(Ty.brep_es(br), 0n, adj, ftb, nf, tf, tl, tc, te, tv, [])

def edge_bis_frame(+p0: V.Point, +p1: V.Point, +n1: V.Dir, +n2: V.Dir) -> EFr:
  +u = dunit(dadd(n1, n2))
  +d0 = dunit(vsub(p1, p0))
  +w0 = dcross(d0, u)
  +flip = F64.is_lt(ddot(w0, n1), 0.0f64)
  +d = Bool.pick(V.Dir, flip, dneg(d0), d0)
  +o = Bool.pick(V.Point, flip, p1, p0)
  +w = dunit(dcross(d, u))
  +ok = Bool.and(F64.is_lt(0.5f64, dlen(u)), Bool.and(F64.is_lt(0.5f64, dlen(w)), F64.is_lt(0.5f64, dlen(d))))
  EFr{ok, o, u, w, d}

def lchamf_rg(+ucut: F64, +ew: F64, +uout: F64) -> F.Region:
  F.Rg{F.L_path{xk(ucut), xk(F64.neg(ew)), [F.S_line{xk(uout), xk(0.0f64)}, F.S_line{xk(ucut), xk(ew)}]}, []}

def lchamf_spec(+ei: EInfo, +c: F64, +pad0: F64, +pad1: F64) -> ToolSpec:
  +fr = edge_bis_frame(ei_p0(ei), ei_p1(ei), ei_n1(ei), ei_n2(ei))
  +sin_a = ddot(efr_u(fr), ei_n1(ei))
  +cos_a = F64.sqrt(F64.max(0.0f64, F64.sub(1.0f64, F64.mul(sin_a, sin_a))))
  +ucut = F64.neg(F64.mul(c, cos_a))
  +wcut = F64.mul(c, sin_a)
  +ew = F64.add(wcut, F64.mul(0.5f64, c))
  +uout = F64.mul(1.5f64, c)
  +ok = Bool.and(efr_ok(fr), Bool.and(F64.is_lt(1.0e-6f64, sin_a), F64.is_lt(1.0e-6f64, cos_a)))
  ToolSpec{ok, False{}, fr, lchamf_rg(ucut, ew, uout), F64.neg(pad0), F64.add(ei_len(ei), pad1)}

def lfillet_cvx_rg(+qx: F64, +dy: F64, +p1x: F64, +p1y: F64, +pout: F64, +cx: F64, +r: F64) -> F.Region:
  F.Rg{F.L_path{xk(qx), xk(F64.neg(dy)), [
    F.S_line{xk(p1x), xk(F64.neg(p1y))},
    F.S_line{xk(pout), xk(0.0f64)},
    F.S_line{xk(p1x), xk(p1y)},
    F.S_line{xk(qx), xk(dy)},
    F.S_arc{xk(cx), xk(0.0f64), xk(r), xk(qx), xk(F64.neg(dy)), False{}}
  ]}, []}

def lfillet_cvx_spec(+ei: EInfo, +r: F64, +pad0: F64, +pad1: F64) -> ToolSpec:
  +fr = edge_bis_frame(ei_p0(ei), ei_p1(ei), ei_n1(ei), ei_n2(ei))
  +sin_a = ddot(efr_u(fr), ei_n1(ei))
  +cos_a = F64.sqrt(F64.max(0.0f64, F64.sub(1.0f64, F64.mul(sin_a, sin_a))))
  +h = F64.div(r, sin_a)
  +cx = F64.neg(h)
  +dx = F64.mul(r, sin_a)
  +dy = F64.sqrt(F64.max(0.0f64, F64.sub(F64.mul(r, r), F64.mul(dx, dx))))
  +qx = F64.add(cx, dx)
  +e = F64.mul(0.25f64, r)
  +p1x = F64.add(qx, F64.mul(e, sin_a))
  +p1y = F64.add(dy, F64.mul(e, cos_a))
  +pout = F64.max(F64.add(p1x, e), F64.mul(0.5f64, r))
  +ok = Bool.and(efr_ok(fr), Bool.and(F64.is_lt(1.0e-6f64, sin_a), F64.is_lt(1.0e-6f64, cos_a)))
  ToolSpec{ok, False{}, fr, lfillet_cvx_rg(qx, dy, p1x, p1y, pout, cx, r), F64.neg(pad0), F64.add(ei_len(ei), pad1)}

def lfillet_ccv_rg(+qx: F64, +dy: F64, +p1x: F64, +p1y: F64, +pin: F64, +h: F64, +r: F64) -> F.Region:
  F.Rg{F.L_path{xk(qx), xk(dy), [
    F.S_line{xk(p1x), xk(p1y)},
    F.S_line{xk(pin), xk(0.0f64)},
    F.S_line{xk(p1x), xk(F64.neg(p1y))},
    F.S_line{xk(qx), xk(F64.neg(dy))},
    F.S_arc{xk(h), xk(0.0f64), xk(r), xk(qx), xk(dy), False{}}
  ]}, []}

def lfillet_ccv_spec(+ei: EInfo, +r: F64, +e_in: F64, +pad0: F64, +pad1: F64) -> ToolSpec:
  +fr = edge_bis_frame(ei_p0(ei), ei_p1(ei), ei_n1(ei), ei_n2(ei))
  +sin_a = ddot(efr_u(fr), ei_n1(ei))
  +cos_a = F64.sqrt(F64.max(0.0f64, F64.sub(1.0f64, F64.mul(sin_a, sin_a))))
  +h = F64.div(r, sin_a)
  +dx = F64.mul(r, sin_a)
  +dy = F64.sqrt(F64.max(0.0f64, F64.sub(F64.mul(r, r), F64.mul(dx, dx))))
  +qx = F64.sub(h, dx)
  +n1x = sin_a
  +n1y = F64.neg(cos_a)
  +p1x = F64.sub(qx, F64.mul(e_in, n1x))
  +p1y = F64.sub(dy, F64.mul(e_in, n1y))
  +pin = F64.neg(F64.div(e_in, sin_a))
  +ok = Bool.and(efr_ok(fr), Bool.and(F64.is_lt(1.0e-6f64, sin_a), F64.is_lt(1.0e-6f64, cos_a)))
  ToolSpec{ok, True{}, fr, lfillet_ccv_rg(qx, dy, p1x, p1y, pin, h, r), F64.neg(pad0), F64.add(ei_len(ei), pad1)}

def cfillet_ccv_rg(hole: Bool, +r_boss: F64, +c: F64, +e_in: F64) -> F.Region:
  match hole:
    case False{}:
      +ri = F64.sub(r_boss, e_in)
      +ro = F64.add(r_boss, c)
      F.Rg{F.L_path{xk(ri), xk(F64.neg(e_in)), [
        F.S_line{xk(ro), xk(F64.neg(e_in))},
        F.S_line{xk(ro), xk(0.0f64)},
        F.S_arc{xk(ro), xk(c), xk(c), xk(r_boss), xk(c), False{}},
        F.S_line{xk(ri), xk(c)}
      ]}, []}
    case True{}:
      +ri = F64.sub(r_boss, c)
      +ro = F64.add(r_boss, e_in)
      F.Rg{F.L_path{xk(ri), xk(F64.neg(e_in)), [
        F.S_line{xk(ro), xk(F64.neg(e_in))},
        F.S_line{xk(ro), xk(c)},
        F.S_line{xk(r_boss), xk(c)},
        F.S_arc{xk(ri), xk(c), xk(c), xk(ri), xk(0.0f64), False{}}
      ]}, []}

def ruled_bp(+a0: V.Point, +a1: V.Point, +a2: V.Point, +a3: V.Point,
    +b0: V.Point, +b1: V.Point, +b2: V.Point, +b3: V.Point) -> G.BezP:
  +t1 = F64.div(1.0f64, 3.0f64)
  +t2 = F64.div(2.0f64, 3.0f64)
  G.Bp{
    a0, a1, a2, a3,
    plerp(a0, b0, t1), plerp(a1, b1, t1), plerp(a2, b2, t1), plerp(a3, b3, t1),
    plerp(a0, b0, t2), plerp(a1, b1, t2), plerp(a2, b2, t2), plerp(a3, b3, t2),
    b0, b1, b2, b3
  }

def kappa_of(+sin_a: F64, +cos_a: F64) -> F64:
  +half_phi = KSF.fatan2(cos_a, sin_a)
  +q = F64.mul(0.5f64, half_phi)
  +s = KSF.fsin(q)
  +c = KSF.fcos(q)
  F64.mul(F64.div(4.0f64, 3.0f64), F64.div(s, c))

def pl_from_3(+a: V.Point, +b: V.Point, +c: V.Point) -> G.GVal:
  +u = dunit(vsub(b, a))
  +w0 = vsub(c, a)
  +v = dunit(dsub(w0, dsc(ddot(w0, u), u)))
  G.GV_pl{G.Pl{a, u, v}}

def uv_on_pl(+p: V.Point, +a: V.Point, +u: V.Dir, +v: V.Dir) -> V.Vec2:
  +d = vsub(p, a)
  V.V2{ddot(d, u), ddot(d, v)}

def pl_u_of(s: G.GVal) -> V.Dir:
  match s:
    case G.GV_pl{G.Pl{o, u, v}}: u
    case _: dr3(1.0f64, 0.0f64, 0.0f64)

def pl_v_of(s: G.GVal) -> V.Dir:
  match s:
    case G.GV_pl{G.Pl{o, u, v}}: v
    case _: dr3(0.0f64, 1.0f64, 0.0f64)

def pl_o_of(s: G.GVal) -> V.Point:
  match s:
    case G.GV_pl{G.Pl{o, u, v}}: o
    case _: pt3(0.0f64, 0.0f64, 0.0f64)

def pl_use(+e: Nat, +fwd: Bool, +pa: V.Point, +pb: V.Point, +pl: G.GVal) -> BD.Use:
  +o = pl_o_of(pl)
  +u = pl_u_of(pl)
  +v = pl_v_of(pl)
  F9.use_of(e, fwd, uv_on_pl(pa, o, u, v), uv_on_pl(pb, o, u, v))

def ed_bz(+ia: Nat, +ib: Nat, +a: V.Point, +b: V.Point, +c: V.Point, +d: V.Point) -> Ty.Edge:
  Ty.Ed{0u64, BD.hv(ia), BD.hv(ib), Ty.EK_curve{G.GV_bz{G.Bz{a, b, c, d}}, G.Dom{0.0f64, 1.0f64}}}

def box_vf_rot(+n: U64, +x: F64, +y: F64, +u: F64, +v: F64, +z: F64) -> V.Point:
  match n:
    case 0u64: pt3(u, v, z)
    case 1u64: pt3(F64.sub(x, v), u, z)
    case 2u64: pt3(F64.sub(x, u), F64.sub(y, v), z)
    case _: pt3(v, F64.sub(y, u), z)

def box_vf_w(+n: U64, +x: F64, +y: F64) -> F64:
  match n:
    case 0u64: x
    case 1u64: y
    case 2u64: x
    case _: y

def box_vf_h(+n: U64, +x: F64, +y: F64) -> F64:
  match n:
    case 0u64: y
    case 1u64: x
    case 2u64: y
    case _: x

def mk_vs10(+p0: V.Point, +p1: V.Point, +p2: V.Point, +p3: V.Point, +p4: V.Point,
    +p5: V.Point, +p6: V.Point, +p7: V.Point, +p8: V.Point, +p9: V.Point) -> List<&2, Ty.Vertex>:
  [Ty.Vx{0u64, p0}, Ty.Vx{0u64, p1}, Ty.Vx{0u64, p2}, Ty.Vx{0u64, p3}, Ty.Vx{0u64, p4},
   Ty.Vx{0u64, p5}, Ty.Vx{0u64, p6}, Ty.Vx{0u64, p7}, Ty.Vx{0u64, p8}, Ty.Vx{0u64, p9}]

def mk_es15(+p0: V.Point, +p1: V.Point, +p2: V.Point, +p3: V.Point, +p4: V.Point,
    +p5: V.Point, +p6: V.Point, +p7: V.Point, +p8: V.Point, +p9: V.Point,
    +c0b: V.Point, +c0a: V.Point, +c1b: V.Point, +c1a: V.Point) -> List<&2, Ty.Edge>:
  [F9.ed_ln(0n, 1n, p0, p1), F9.ed_ln(1n, 2n, p1, p2), F9.ed_ln(2n, 3n, p2, p3), F9.ed_ln(3n, 4n, p3, p4),
   ed_bz(4n, 0n, p4, c0b, c0a, p0),
   F9.ed_ln(5n, 6n, p5, p6), F9.ed_ln(6n, 7n, p6, p7), F9.ed_ln(7n, 8n, p7, p8), F9.ed_ln(8n, 9n, p8, p9),
   ed_bz(9n, 5n, p9, c1b, c1a, p5),
   F9.ed_ln(0n, 5n, p0, p5), F9.ed_ln(1n, 6n, p1, p6), F9.ed_ln(2n, 7n, p2, p7), F9.ed_ln(3n, 8n, p3, p8), F9.ed_ln(4n, 9n, p4, p9)]

def gv_bp(+w: G.BezP) -> G.GVal:
  G.GV_bp{w}

def gv_pl(+o: V.Point, +u: V.Dir, +v: V.Dir) -> G.GVal:
  G.GV_pl{G.Pl{o, u, v}}

def mk_fs7(+p0: V.Point, +p1: V.Point, +p2: V.Point, +p3: V.Point, +p4: V.Point,
    +p5: V.Point, +p6: V.Point, +p7: V.Point, +p8: V.Point, +p9: V.Point,
    +c0b: V.Point, +c0a: V.Point, +c1b: V.Point, +c1a: V.Point, +nd: U64) -> List<&2, BD.FS>:
  +pl_bot = pl_from_3(p0, p4, p1)
  +pl_top = pl_from_3(p5, p6, p9)
  +pl_w0 = pl_from_3(p0, p1, p5)
  +pl_w1 = pl_from_3(p1, p2, p6)
  +pl_w2 = pl_from_3(p2, p3, p7)
  +pl_w3 = pl_from_3(p3, p4, p8)
  +bp_fil = gv_bp(ruled_bp(p4, c0b, c0a, p0, p9, c1b, c1a, p5))
  [F9.face1(pl_bot, [
      pl_use(4n, False{}, p4, p0, pl_bot), pl_use(3n, False{}, p3, p4, pl_bot),
      pl_use(2n, False{}, p2, p3, pl_bot), pl_use(1n, False{}, p1, p2, pl_bot),
      pl_use(0n, False{}, p0, p1, pl_bot)], nd, 0n),
   F9.face1(pl_top, [
      pl_use(5n, True{}, p5, p6, pl_top), pl_use(6n, True{}, p6, p7, pl_top),
      pl_use(7n, True{}, p7, p8, pl_top), pl_use(8n, True{}, p8, p9, pl_top),
      pl_use(9n, True{}, p9, p5, pl_top)], nd, 1n),
   F9.face1(pl_w0, [
      pl_use(0n, True{}, p0, p1, pl_w0), pl_use(11n, True{}, p1, p6, pl_w0),
      pl_use(5n, False{}, p5, p6, pl_w0), pl_use(10n, False{}, p0, p5, pl_w0)], nd, 2n),
   F9.face1(pl_w1, [
      pl_use(1n, True{}, p1, p2, pl_w1), pl_use(12n, True{}, p2, p7, pl_w1),
      pl_use(6n, False{}, p6, p7, pl_w1), pl_use(11n, False{}, p1, p6, pl_w1)], nd, 3n),
   F9.face1(pl_w2, [
      pl_use(2n, True{}, p2, p3, pl_w2), pl_use(13n, True{}, p3, p8, pl_w2),
      pl_use(7n, False{}, p7, p8, pl_w2), pl_use(12n, False{}, p2, p7, pl_w2)], nd, 4n),
   F9.face1(pl_w3, [
      pl_use(3n, True{}, p3, p4, pl_w3), pl_use(14n, True{}, p4, p9, pl_w3),
      pl_use(8n, False{}, p8, p9, pl_w3), pl_use(13n, False{}, p3, p8, pl_w3)], nd, 5n),
   F9.face1(bp_fil, [
      F9.use_of(4n, True{}, V.V2{0.0f64, 0.0f64}, V.V2{1.0f64, 0.0f64}),
      F9.use_of(10n, True{}, V.V2{1.0f64, 0.0f64}, V.V2{1.0f64, 1.0f64}),
      F9.use_of(9n, False{}, V.V2{0.0f64, 1.0f64}, V.V2{1.0f64, 1.0f64}),
      F9.use_of(14n, False{}, V.V2{0.0f64, 0.0f64}, V.V2{0.0f64, 1.0f64})], nd, 6n)]

def pack_fil10(+p0: V.Point, +p1: V.Point, +p2: V.Point, +p3: V.Point, +p4: V.Point,
    +p5: V.Point, +p6: V.Point, +p7: V.Point, +p8: V.Point, +p9: V.Point,
    +c0b: V.Point, +c0a: V.Point, +c1b: V.Point, +c1a: V.Point, +nd: U64) -> BD.Bt:
  F9.pack(mk_vs10(p0, p1, p2, p3, p4, p5, p6, p7, p8, p9),
    mk_es15(p0, p1, p2, p3, p4, p5, p6, p7, p8, p9, c0b, c0a, c1b, c1a),
    mk_fs7(p0, p1, p2, p3, p4, p5, p6, p7, p8, p9, c0b, c0a, c1b, c1a, nd))

def box_var_fillet_bt(+x: F64, +y: F64, +z: F64, +n: U64, +r0: F64, +r1: F64, +nd: U64) -> BD.Bt:
  +w = box_vf_w(n, x, y)
  +h = box_vf_h(n, x, y)
  +k0 = F64.mul(0.5522847498307933f64, r0)
  +k1 = F64.mul(0.5522847498307933f64, r1)
  pack_fil10(
    box_vf_rot(n, x, y, r0, 0.0f64, 0.0f64),
    box_vf_rot(n, x, y, w, 0.0f64, 0.0f64),
    box_vf_rot(n, x, y, w, h, 0.0f64),
    box_vf_rot(n, x, y, 0.0f64, h, 0.0f64),
    box_vf_rot(n, x, y, 0.0f64, r0, 0.0f64),
    box_vf_rot(n, x, y, r1, 0.0f64, z),
    box_vf_rot(n, x, y, w, 0.0f64, z),
    box_vf_rot(n, x, y, w, h, z),
    box_vf_rot(n, x, y, 0.0f64, h, z),
    box_vf_rot(n, x, y, 0.0f64, r1, z),
    box_vf_rot(n, x, y, 0.0f64, F64.sub(r0, k0), 0.0f64),
    box_vf_rot(n, x, y, F64.sub(r0, k0), 0.0f64, 0.0f64),
    box_vf_rot(n, x, y, 0.0f64, F64.sub(r1, k1), z),
    box_vf_rot(n, x, y, F64.sub(r1, k1), 0.0f64, z), nd)

def mk_vs8(+v0: V.Point, +v1: V.Point, +v2: V.Point, +v3: V.Point,
    +v4: V.Point, +v5: V.Point, +v6: V.Point, +v7: V.Point) -> List<&2, Ty.Vertex>:
  [Ty.Vx{0u64, v0}, Ty.Vx{0u64, v1}, Ty.Vx{0u64, v2}, Ty.Vx{0u64, v3},
   Ty.Vx{0u64, v4}, Ty.Vx{0u64, v5}, Ty.Vx{0u64, v6}, Ty.Vx{0u64, v7}]

def mk_es12(+v0: V.Point, +v1: V.Point, +v2: V.Point, +v3: V.Point,
    +v4: V.Point, +v5: V.Point, +v6: V.Point, +v7: V.Point,
    +ca0: V.Point, +cb0: V.Point, +ca1: V.Point, +cb1: V.Point) -> List<&2, Ty.Edge>:
  [F9.ed_ln(0n, 1n, v0, v1), F9.ed_ln(1n, 2n, v1, v2), F9.ed_ln(2n, 3n, v2, v3),
   ed_bz(3n, 0n, v3, ca0, cb0, v0),
   F9.ed_ln(4n, 5n, v4, v5), F9.ed_ln(5n, 6n, v5, v6), F9.ed_ln(6n, 7n, v6, v7),
   ed_bz(7n, 4n, v7, ca1, cb1, v4),
   F9.ed_ln(0n, 4n, v0, v4), F9.ed_ln(1n, 5n, v1, v5), F9.ed_ln(2n, 6n, v2, v6), F9.ed_ln(3n, 7n, v3, v7)]

def mk_fs6(+v0: V.Point, +v1: V.Point, +v2: V.Point, +v3: V.Point,
    +v4: V.Point, +v5: V.Point, +v6: V.Point, +v7: V.Point,
    +ca0: V.Point, +cb0: V.Point, +ca1: V.Point, +cb1: V.Point, +nd: U64) -> List<&2, BD.FS>:
  +pl_bot = pl_from_3(v0, v3, v1)
  +pl_top = pl_from_3(v4, v5, v7)
  +pl_w0 = pl_from_3(v0, v1, v4)
  +pl_w1 = pl_from_3(v1, v2, v5)
  +pl_w2 = pl_from_3(v2, v3, v6)
  +bp_fil = gv_bp(ruled_bp(v3, ca0, cb0, v0, v7, ca1, cb1, v4))
  [F9.face1(pl_bot, [
      pl_use(3n, False{}, v3, v0, pl_bot), pl_use(2n, False{}, v2, v3, pl_bot),
      pl_use(1n, False{}, v1, v2, pl_bot), pl_use(0n, False{}, v0, v1, pl_bot)], nd, 0n),
   F9.face1(pl_top, [
      pl_use(4n, True{}, v4, v5, pl_top), pl_use(5n, True{}, v5, v6, pl_top),
      pl_use(6n, True{}, v6, v7, pl_top), pl_use(7n, True{}, v7, v4, pl_top)], nd, 1n),
   F9.face1(pl_w0, [
      pl_use(0n, True{}, v0, v1, pl_w0), pl_use(9n, True{}, v1, v5, pl_w0),
      pl_use(4n, False{}, v4, v5, pl_w0), pl_use(8n, False{}, v0, v4, pl_w0)], nd, 2n),
   F9.face1(pl_w1, [
      pl_use(1n, True{}, v1, v2, pl_w1), pl_use(10n, True{}, v2, v6, pl_w1),
      pl_use(5n, False{}, v5, v6, pl_w1), pl_use(9n, False{}, v1, v5, pl_w1)], nd, 3n),
   F9.face1(pl_w2, [
      pl_use(2n, True{}, v2, v3, pl_w2), pl_use(11n, True{}, v3, v7, pl_w2),
      pl_use(6n, False{}, v6, v7, pl_w2), pl_use(10n, False{}, v2, v6, pl_w2)], nd, 4n),
   F9.face1(bp_fil, [
      F9.use_of(3n, True{}, V.V2{0.0f64, 0.0f64}, V.V2{1.0f64, 0.0f64}),
      F9.use_of(8n, True{}, V.V2{1.0f64, 0.0f64}, V.V2{1.0f64, 1.0f64}),
      F9.use_of(7n, False{}, V.V2{0.0f64, 1.0f64}, V.V2{1.0f64, 1.0f64}),
      F9.use_of(11n, False{}, V.V2{0.0f64, 0.0f64}, V.V2{0.0f64, 1.0f64})], nd, 5n)]

def var_fillet_cvx_bt(+sin_a: F64, +cos_a: F64, +r0: F64, +r1: F64, +z0: F64, +z1: F64, +nd: U64) -> BD.Bt:
  +kap = kappa_of(sin_a, cos_a)
  +cot = F64.div(cos_a, sin_a)
  +rmax = F64.max(r0, r1)
  +s0 = F64.mul(r0, cot)
  +s1 = F64.mul(r1, cot)
  +m0 = F64.mul(kap, r0)
  +m1 = F64.mul(kap, r1)
  +eout = F64.add(F64.mul(0.5f64, rmax), F64.div(F64.mul(rmax, F64.mul(cos_a, cos_a)), F64.mul(sin_a, sin_a)))
  +q1x0 = F64.neg(F64.mul(s0, cos_a))
  +q1y0 = F64.mul(s0, sin_a)
  +q1x1 = F64.neg(F64.mul(s1, cos_a))
  +q1y1 = F64.mul(s1, sin_a)
  +p1x0 = F64.add(q1x0, F64.mul(eout, sin_a))
  +p1y0 = F64.add(q1y0, F64.mul(eout, cos_a))
  +p1x1 = F64.add(q1x1, F64.mul(eout, sin_a))
  +p1y1 = F64.add(q1y1, F64.mul(eout, cos_a))
  +v0 = pt3(q1x0, F64.neg(q1y0), z0)
  +v1 = pt3(p1x0, F64.neg(p1y0), z0)
  +v2 = pt3(p1x0, p1y0, z0)
  +v3 = pt3(q1x0, q1y0, z0)
  +v4 = pt3(q1x1, F64.neg(q1y1), z1)
  +v5 = pt3(p1x1, F64.neg(p1y1), z1)
  +v6 = pt3(p1x1, p1y1, z1)
  +v7 = pt3(q1x1, q1y1, z1)
  +ca0 = pt3(F64.add(q1x0, F64.mul(m0, cos_a)), F64.sub(q1y0, F64.mul(m0, sin_a)), z0)
  +cb0 = pt3(F64.add(q1x0, F64.mul(m0, cos_a)), F64.neg(F64.sub(q1y0, F64.mul(m0, sin_a))), z0)
  +ca1 = pt3(F64.add(q1x1, F64.mul(m1, cos_a)), F64.sub(q1y1, F64.mul(m1, sin_a)), z1)
  +cb1 = pt3(F64.add(q1x1, F64.mul(m1, cos_a)), F64.neg(F64.sub(q1y1, F64.mul(m1, sin_a))), z1)
  F9.pack(mk_vs8(v0, v1, v2, v3, v4, v5, v6, v7),
    mk_es12(v0, v1, v2, v3, v4, v5, v6, v7, ca0, cb0, ca1, cb1),
    mk_fs6(v0, v1, v2, v3, v4, v5, v6, v7, ca0, cb0, ca1, cb1, nd))

def var_fillet_ccv_bt(+sin_a: F64, +cos_a: F64, +r0: F64, +r1: F64, +z0: F64, +z1: F64, +e_in: F64, +nd: U64) -> BD.Bt:
  +kap = kappa_of(sin_a, cos_a)
  +cot = F64.div(cos_a, sin_a)
  +s0 = F64.mul(r0, cot)
  +s1 = F64.mul(r1, cot)
  +m0 = F64.mul(kap, r0)
  +m1 = F64.mul(kap, r1)
  +q2x0 = F64.mul(s0, cos_a)
  +q2y0 = F64.mul(s0, sin_a)
  +q2x1 = F64.mul(s1, cos_a)
  +q2y1 = F64.mul(s1, sin_a)
  +p2x0 = F64.sub(q2x0, F64.mul(e_in, sin_a))
  +p2y0 = F64.add(q2y0, F64.mul(e_in, cos_a))
  +p2x1 = F64.sub(q2x1, F64.mul(e_in, sin_a))
  +p2y1 = F64.add(q2y1, F64.mul(e_in, cos_a))
  +pin = F64.neg(F64.div(e_in, sin_a))
  pack_fil10(
    pt3(q2x0, q2y0, z0), pt3(p2x0, p2y0, z0), pt3(pin, 0.0f64, z0), pt3(p2x0, F64.neg(p2y0), z0), pt3(q2x0, F64.neg(q2y0), z0),
    pt3(q2x1, q2y1, z1), pt3(p2x1, p2y1, z1), pt3(pin, 0.0f64, z1), pt3(p2x1, F64.neg(p2y1), z1), pt3(q2x1, F64.neg(q2y1), z1),
    pt3(F64.sub(q2x0, F64.mul(m0, cos_a)), F64.neg(F64.sub(q2y0, F64.mul(m0, sin_a))), z0),
    pt3(F64.sub(q2x0, F64.mul(m0, cos_a)), F64.sub(q2y0, F64.mul(m0, sin_a)), z0),
    pt3(F64.sub(q2x1, F64.mul(m1, cos_a)), F64.neg(F64.sub(q2y1, F64.mul(m1, sin_a))), z1),
    pt3(F64.sub(q2x1, F64.mul(m1, cos_a)), F64.sub(q2y1, F64.mul(m1, sin_a)), z1), nd)

def var_fillet_tool_bt(+sin_a: F64, +cos_a: F64, +r0: F64, +r1: F64, +z0: F64, +z1: F64, cvx: Bool, +e_in: F64, +nd: U64) -> BD.Bt:
  match cvx:
    case True{}: var_fillet_cvx_bt(sin_a, cos_a, r0, r1, z0, z1, nd)
    case False{}: var_fillet_ccv_bt(sin_a, cos_a, r0, r1, z0, z1, e_in, nd)

def lp_pts_go(sgs: List<&2, F.Sg>, +xs: List<&2, F64>, +ys: List<&2, F64>) -> Poly2:
  match sgs:
    case []: Poly2{True{}, List.reverse(&2, F64, xs), List.reverse(&2, F64, ys)}
    case s <> t:
      match s:
        case F.G_ln{F.P_ln{ax, ay, bx, by}}: lp_pts_go(t, ax <> xs, ay <> ys)
        case _: Poly2{False{}, [], []}

def lp_poly2(l: F.Lp) -> Poly2:
  match l:
    case F.K_path{sgs}: lp_pts_go(sgs, [], [])
    case _: Poly2{False{}, [], []}

def f_at(xs: List<&2, F64>, +i: Nat) -> F64:
  match xs:
    case []: 0.0f64
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: f_at(t, j)

def s_at(xs: List<&2, String>, +i: Nat) -> String:
  match xs:
    case []: ""
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: s_at(t, j)

def str_has_zz(xs: List<&2, String>, zz: Bool, +s: String) -> Bool:
  match xs:
    case []: zz
    case +h <> t:
      match zz:
        case True{}: True{}
        case False{}: str_has_zz(t, String.eq(h, s), s)

def str_has(xs: List<&2, String>, +s: String) -> Bool:
  str_has_zz(xs, False{}, s)

def mod_n(+i: Nat, +n: Nat) -> Nat:
  Nat.sub(i, Nat.mul(Nat.div(i, n), n))

def poly_area_go(left: Nat, +i: Nat, +n: Nat, +xs: List<&2, F64>, +ys: List<&2, F64>, +acc: F64) -> F64:
  match left:
    case 0n: F64.mul(0.5f64, acc)
    case 1n+m:
      +j = mod_n(Nat.add(i, 1n), n)
      +c = F64.sub(F64.mul(f_at(xs, i), f_at(ys, j)), F64.mul(f_at(xs, j), f_at(ys, i)))
      poly_area_go(m, Nat.add(i, 1n), n, xs, ys, F64.add(acc, c))

def poly_off_pt(okdet: Bool, +x1: F64, +y1: F64, +nx0: F64, +ny0: F64, +nx1: F64, +ny1: F64,
    +t0: F64, +t1: F64, +c0: F64, +c1: F64, +det: F64) -> V.Vec2:
  match okdet:
    case False{}:
      V.V2{F64.add(x1, F64.mul(0.5f64, F64.add(F64.mul(nx0, t0), F64.mul(nx1, t1)))),
           F64.add(y1, F64.mul(0.5f64, F64.add(F64.mul(ny0, t0), F64.mul(ny1, t1))))}
    case True{}:
      V.V2{F64.div(F64.sub(F64.mul(c0, ny1), F64.mul(ny0, c1)), det),
           F64.div(F64.sub(F64.mul(nx0, c1), F64.mul(c0, nx1)), det)}

def poly_off_go(left: Nat, +i: Nat, +n: Nat, +xs: List<&2, F64>, +ys: List<&2, F64>, +ts: List<&2, F64>, +sgn: F64,
    +ox: List<&2, F64>, +oy: List<&2, F64>) -> Poly2:
  match left:
    case 0n: Poly2{True{}, List.reverse(&2, F64, ox), List.reverse(&2, F64, oy)}
    case 1n+m:
      +ip = mod_n(Nat.sub(Nat.add(i, n), 1n), n)
      +inxt = mod_n(Nat.add(i, 1n), n)
      +x0 = f_at(xs, ip)
      +y0 = f_at(ys, ip)
      +x1 = f_at(xs, i)
      +y1 = f_at(ys, i)
      +x2 = f_at(xs, inxt)
      +y2 = f_at(ys, inxt)
      +dx0 = F64.sub(x1, x0)
      +dy0 = F64.sub(y1, y0)
      +l0 = F64.sqrt(F64.add(F64.mul(dx0, dx0), F64.mul(dy0, dy0)))
      +dx1 = F64.sub(x2, x1)
      +dy1 = F64.sub(y2, y1)
      +l1 = F64.sqrt(F64.add(F64.mul(dx1, dx1), F64.mul(dy1, dy1)))
      +nx0 = F64.mul(sgn, F64.div(F64.neg(dy0), l0))
      +ny0 = F64.mul(sgn, F64.div(dx0, l0))
      +nx1 = F64.mul(sgn, F64.div(F64.neg(dy1), l1))
      +ny1 = F64.mul(sgn, F64.div(dx1, l1))
      +t0 = f_at(ts, ip)
      +t1 = f_at(ts, i)
      +c0 = F64.add(F64.add(F64.mul(nx0, x1), F64.mul(ny0, y1)), t0)
      +c1 = F64.add(F64.add(F64.mul(nx1, x1), F64.mul(ny1, y1)), t1)
      +det = F64.sub(F64.mul(nx0, ny1), F64.mul(ny0, nx1))
      +q = poly_off_pt(F64.is_lt(1.0e-10f64, F64.abs(det)), x1, y1, nx0, ny0, nx1, ny1, t0, t1, c0, c1, det)
      poly_off_go(m, Nat.add(i, 1n), n, xs, ys, ts, sgn, V.v2_x(q) <> ox, V.v2_y(q) <> oy)

def f_rep(n: Nat, +v: F64) -> List<&2, F64>:
  match n:
    case 0n: []
    case 1n+m: v <> f_rep(m, v)

def poly_off_n(okn: Bool, +n: Nat, +xs: List<&2, F64>, +ys: List<&2, F64>, +ts: List<&2, F64>) -> Poly2:
  match okn:
    case False{}: Poly2{False{}, [], []}
    case True{}:
      +ar = poly_area_go(n, 0n, n, xs, ys, 0.0f64)
      +sgn = Bool.pick(F64, F64.is_lt(0.0f64, ar), 1.0f64, F64.neg(1.0f64))
      poly_off_go(n, 0n, n, xs, ys, ts, sgn, [], [])

def poly_offset(p: Poly2, +ts: List<&2, F64>) -> Poly2:
  Poly2{ok, +xs, +ys} = p
  match ok:
    case False{}: Poly2{False{}, [], []}
    case True{}:
      +n = List.length(&2, F64, xs)
      poly_off_n(Nat.is_le(3n, n), n, xs, ys, ts)

def poly_ccw_flip(neg: Bool, +xs: List<&2, F64>, +ys: List<&2, F64>) -> Poly2:
  match neg:
    case True{}: Poly2{True{}, List.reverse(&2, F64, xs), List.reverse(&2, F64, ys)}
    case False{}: Poly2{True{}, xs, ys}

def poly_ccw(p: Poly2) -> Poly2:
  Poly2{ok, +xs, +ys} = p
  match ok:
    case False{}: Poly2{False{}, [], []}
    case True{}:
      +n = List.length(&2, F64, xs)
      +ar = poly_area_go(n, 0n, n, xs, ys, 0.0f64)
      poly_ccw_flip(F64.is_lt(ar, 0.0f64), xs, ys)

def poly_segs(left: Nat, +i: Nat, +xs: List<&2, F64>, +ys: List<&2, F64>) -> List<&2, F.Seg>:
  match left:
    case 0n: []
    case 1n+m: F.S_line{xk(f_at(xs, i)), xk(f_at(ys, i))} <> poly_segs(m, Nat.add(i, 1n), xs, ys)

def poly_rg(+p: Poly2) -> F.Region:
  Poly2{ok, +xs, +ys} = p
  +n = List.length(&2, F64, xs)
  F.Rg{F.L_path{xk(f_at(xs, 0n)), xk(f_at(ys, 0n)), poly_segs(Nat.sub(n, 1n), 1n, xs, ys)}, []}

def poly_ok(p: Poly2) -> Bool:
  Poly2{ok, xs, ys} = p
  ok

def poly_xs(p: Poly2) -> List<&2, F64>:
  Poly2{ok, xs, ys} = p
  xs

def poly_ys(p: Poly2) -> List<&2, F64>:
  Poly2{ok, xs, ys} = p
  ys

def draft_poly_vs(left: Nat, +i: Nat, +xs: List<&2, F64>, +ys: List<&2, F64>, +z: F64) -> List<&2, Ty.Vertex>:
  match left:
    case 0n: []
    case 1n+m: Ty.Vx{0u64, pt3(f_at(xs, i), f_at(ys, i), z)} <> draft_poly_vs(m, Nat.add(i, 1n), xs, ys, z)

def draft_poly_es_ring(left: Nat, +i: Nat, +n: Nat, +off: Nat, +xs: List<&2, F64>, +ys: List<&2, F64>, +z: F64) -> List<&2, Ty.Edge>:
  match left:
    case 0n: []
    case 1n+m:
      +j = mod_n(Nat.add(i, 1n), n)
      F9.ed_ln(Nat.add(off, i), Nat.add(off, j), pt3(f_at(xs, i), f_at(ys, i), z), pt3(f_at(xs, j), f_at(ys, j), z)) <>
        draft_poly_es_ring(m, Nat.add(i, 1n), n, off, xs, ys, z)

def draft_poly_es_vert(left: Nat, +i: Nat, +n: Nat, +bx: List<&2, F64>, +by: List<&2, F64>, +tx: List<&2, F64>, +ty: List<&2, F64>, +z0: F64, +z1: F64) -> List<&2, Ty.Edge>:
  match left:
    case 0n: []
    case 1n+m:
      F9.ed_ln(i, Nat.add(n, i), pt3(f_at(bx, i), f_at(by, i), z0), pt3(f_at(tx, i), f_at(ty, i), z1)) <>
        draft_poly_es_vert(m, Nat.add(i, 1n), n, bx, by, tx, ty, z0, z1)

def draft_bot_uses(left: Nat, +n: Nat, +bx: List<&2, F64>, +by: List<&2, F64>, +z0: F64, +pl: G.GVal) -> List<&2, BD.Use>:
  match left:
    case 0n: []
    case 1n+(+i):
      +j = mod_n(Nat.add(i, 1n), n)
      pl_use(i, False{}, pt3(f_at(bx, i), f_at(by, i), z0), pt3(f_at(bx, j), f_at(by, j), z0), pl) <>
        draft_bot_uses(i, n, bx, by, z0, pl)

def draft_top_uses(left: Nat, +i: Nat, +n: Nat, +tx: List<&2, F64>, +ty: List<&2, F64>, +z1: F64, +pl: G.GVal) -> List<&2, BD.Use>:
  match left:
    case 0n: []
    case 1n+m:
      +j = mod_n(Nat.add(i, 1n), n)
      pl_use(Nat.add(n, i), True{}, pt3(f_at(tx, i), f_at(ty, i), z1), pt3(f_at(tx, j), f_at(ty, j), z1), pl) <>
        draft_top_uses(m, Nat.add(i, 1n), n, tx, ty, z1, pl)

def draft_walls(left: Nat, +i: Nat, +n: Nat, +bx: List<&2, F64>, +by: List<&2, F64>, +tx: List<&2, F64>, +ty: List<&2, F64>, +z0: F64, +z1: F64, +nd: U64) -> List<&2, BD.FS>:
  match left:
    case 0n: []
    case 1n+m:
      +j = mod_n(Nat.add(i, 1n), n)
      +p0 = pt3(f_at(bx, i), f_at(by, i), z0)
      +p1 = pt3(f_at(bx, j), f_at(by, j), z0)
      +p2 = pt3(f_at(tx, j), f_at(ty, j), z1)
      +p3 = pt3(f_at(tx, i), f_at(ty, i), z1)
      +bp = gv_bp(F9.bp_of(p0, p1, p2, p3))
      F9.face1(bp, [
        F9.use_of(i, True{}, V.V2{0.0f64, 0.0f64}, V.V2{1.0f64, 0.0f64}),
        F9.use_of(Nat.add(Nat.mul(2n, n), j), True{}, V.V2{1.0f64, 0.0f64}, V.V2{1.0f64, 1.0f64}),
        F9.use_of(Nat.add(n, i), False{}, V.V2{0.0f64, 1.0f64}, V.V2{1.0f64, 1.0f64}),
        F9.use_of(Nat.add(Nat.mul(2n, n), i), False{}, V.V2{0.0f64, 0.0f64}, V.V2{0.0f64, 1.0f64})
      ], nd, Nat.add(2n, i)) <> draft_walls(m, Nat.add(i, 1n), n, bx, by, tx, ty, z0, z1, nd)

def draft_poly_bt(+bot0: Poly2, +top0: Poly2, +z0: F64, +z1: F64, +nd: U64) -> BD.Bt:
  +bot = poly_ccw(bot0)
  +top = poly_ccw(top0)
  +bx = poly_xs(bot)
  +by = poly_ys(bot)
  +tx = poly_xs(top)
  +ty = poly_ys(top)
  +n = List.length(&2, F64, bx)
  +vs = List.append(&2, Ty.Vertex, draft_poly_vs(n, 0n, bx, by, z0), draft_poly_vs(n, 0n, tx, ty, z1))
  +es = List.append(&2, Ty.Edge, draft_poly_es_ring(n, 0n, n, 0n, bx, by, z0),
    List.append(&2, Ty.Edge, draft_poly_es_ring(n, 0n, n, n, tx, ty, z1),
      draft_poly_es_vert(n, 0n, n, bx, by, tx, ty, z0, z1)))
  +pl_bot = gv_pl(pt3(0.0f64, 0.0f64, z0), dr3(1.0f64, 0.0f64, 0.0f64), dr3(0.0f64, F64.neg(1.0f64), 0.0f64))
  +pl_top = gv_pl(pt3(0.0f64, 0.0f64, z1), dr3(1.0f64, 0.0f64, 0.0f64), dr3(0.0f64, 1.0f64, 0.0f64))
  +fbot = F9.face1(pl_bot, draft_bot_uses(n, n, bx, by, z0, pl_bot), nd, 0n)
  +ftop = F9.face1(pl_top, draft_top_uses(n, 0n, n, tx, ty, z1, pl_top), nd, 1n)
  F9.pack(vs, es, fbot <> ftop <> draft_walls(n, 0n, n, bx, by, tx, ty, z0, z1, nd))

def iv_first(xs: List<&2, I.I>) -> F64:
  match xs:
    case []: 0.0f64
    case h <> t: I.imid(h)

def iv_second(xs: List<&2, I.I>) -> F64:
  match xs:
    case []: 0.0f64
    case h <> t: iv_first(t)

def draft_wedge_rg(+xbot: F64, +eb: F64, +h: F64, +xtop: F64) -> F.Region:
  F.Rg{F.L_path{xk(xbot), xk(F64.neg(eb)), [F.S_line{xk(h), xk(F64.neg(eb))}, F.S_line{xk(h), xk(h)}, F.S_line{xk(xtop), xk(h)}]}, []}

def draft_wedge_spec(+o_f: V.Point, +n_f: V.Dir, +fp: V.Point, +o_r: V.Point, +n_r0: V.Dir, +deg: F64, +span: F64) -> ToolSpec:
  +flip = F64.is_lt(pdot(o_r, fp, n_r0), 0.0f64)
  +n_r = Bool.pick(V.Dir, flip, dneg(n_r0), n_r0)
  +dh0 = dcross(n_r, n_f)
  +l = dlen(dh0)
  +np0 = dsub(n_r, dsc(ddot(n_r, n_f), n_f))
  +np = dunit(np0)
  +zax = dcross(n_f, np)
  +rf_dot = ddot(n_r, n_f)
  +den = F64.sub(1.0f64, F64.mul(rf_dot, rf_dot))
  +z0pt = pt3(0.0f64, 0.0f64, 0.0f64)
  +df = ddot(n_f, vsub(o_f, z0pt))
  +dr = ddot(n_r, vsub(o_r, z0pt))
  +c1 = F64.div(F64.sub(df, F64.mul(rf_dot, dr)), den)
  +c2 = F64.div(F64.sub(dr, F64.mul(rf_dot, df)), den)
  +oh = pmove(pmove(z0pt, c1, n_f), c2, n_r)
  +sc = I.sin_cos_deg(deg)
  +cs = iv_first(sc)
  +sn = iv_second(sc)
  +tn = F64.div(sn, cs)
  +h = F64.mul(2.0f64, span)
  +eb = F64.mul(0.05f64, span)
  +xbot = F64.mul(eb, tn)
  +xtop = F64.neg(F64.mul(h, tn))
  +ok = Bool.and(F64.is_lt(1.0e-6f64, l), Bool.and(F64.is_lt(1.0e-6f64, cs), F64.is_lt(1.0e-6f64, sn)))
  +fr = {EFr{ok, oh, n_f, np, zax} : EFr}
  ToolSpec{ok, False{}, fr, draft_wedge_rg(xbot, eb, h, xtop), F64.neg(h), h}

def p_dot_n(+p: V.Point, +n: V.Dir) -> F64:
  F64.add(F64.add(F64.mul(V.pt_x(p), V.dr_x(n)), F64.mul(V.pt_y(p), V.dr_y(n))), F64.mul(V.pt_z(p), V.dr_z(n)))

def clip_edge_go(ina: Bool, inb: Bool, +b: V.Point, +q: V.Point, +db: F64, +eps: F64, +pts: List<&2, V.Point>, +cuts: List<&2, V.Point>) -> ClipF:
  match ina:
    case True{}:
      match inb:
        case True{}: ClipF{b <> pts, Bool.pick(List<&2, V.Point>, F64.is_le(F64.abs(db), eps), b <> cuts, cuts)}
        case False{}: ClipF{q <> pts, q <> cuts}
    case False{}:
      match inb:
        case True{}: ClipF{b <> q <> pts, q <> cuts}
        case False{}: ClipF{pts, cuts}

def clip_edge_step(+a: V.Point, +b: V.Point, +da: F64, +db: F64, +eps: F64, acc: ClipF) -> ClipF:
  ClipF{+pts, +cuts} = acc
  +t = F64.div(da, F64.sub(da, db))
  +q = plerp(a, b, t)
  clip_edge_go(F64.is_le(da, eps), F64.is_le(db, eps), b, q, db, eps, pts, cuts)

def clip_loop_go(ps: List<&2, V.Point>, +first: V.Point, +n: V.Dir, +d: F64, +eps: F64, +acc: ClipF) -> ClipF:
  match ps:
    case []: acc
    case +a <> t:
      match t:
        case []: clip_edge_step(a, first, F64.sub(p_dot_n(a, n), d), F64.sub(p_dot_n(first, n), d), eps, acc)
        case +b <> u: clip_loop_go(b <> u, first, n, d, eps, clip_edge_step(a, b, F64.sub(p_dot_n(a, n), d), F64.sub(p_dot_n(b, n), d), eps, acc))

def is_nil_pt(ps: List<&2, V.Point>) -> Bool:
  match ps:
    case []: True{}
    case _ <> _: False{}

def dedup_ring(ps: List<&2, V.Point>, +prev: V.Point, +first: V.Point, +eps: F64, +acc: List<&2, V.Point>) -> List<&2, V.Point>:
  match ps:
    case []: List.reverse(&2, V.Point, acc)
    case +p <> +t:
      +endp = is_nil_pt(t)
      +dup = Bool.or(F64.is_le(pdist(p, prev), eps), Bool.and(endp, F64.is_le(pdist(p, first), eps)))
      dedup_ring(t, Bool.pick(V.Point, dup, prev, p), first, eps, Bool.pick(List<&2, V.Point>, dup, acc, p <> acc))

def clean_ring(ps: List<&2, V.Point>, +eps: F64) -> List<&2, V.Point>:
  match ps:
    case []: []
    case +h <> t: dedup_ring(t, h, h, eps, [h])

def clip_face_fin(r: ClipF) -> ClipF:
  ClipF{raw, cuts} = r
  ClipF{clean_ring(List.reverse(&2, V.Point, raw), 1.0e-8f64), cuts}

def clip_face_pl(ps: List<&2, V.Point>, +n: V.Dir, +d: F64) -> ClipF:
  match ps:
    case []: ClipF{[], []}
    case +h <> t: clip_face_fin(clip_loop_go(h <> t, h, n, d, 1.0e-9f64, ClipF{[], []}))

def pt_in_list_zz(ps: List<&2, V.Point>, zz: Bool, +q: V.Point, +eps: F64) -> Bool:
  match ps:
    case []: zz
    case +h <> t:
      match zz:
        case True{}: True{}
        case False{}: pt_in_list_zz(t, F64.is_le(pdist(h, q), eps), q, eps)

def uniq_add(has: Bool, +h: V.Point, +acc: List<&2, V.Point>) -> List<&2, V.Point>:
  match has:
    case True{}: acc
    case False{}: h <> acc

def uniq_pts(ps: List<&2, V.Point>, +eps: F64, +acc: List<&2, V.Point>) -> List<&2, V.Point>:
  match ps:
    case []: List.reverse(&2, V.Point, acc)
    case +h <> t: uniq_pts(t, eps, uniq_add(pt_in_list_zz(acc, False{}, h, eps), h, acc))

def pts_sum(ps: List<&2, V.Point>, +ax: F64, +ay: F64, +az: F64) -> V.Point:
  match ps:
    case []: pt3(ax, ay, az)
    case +p <> +t: pts_sum(t, F64.add(ax, V.pt_x(p)), F64.add(ay, V.pt_y(p)), F64.add(az, V.pt_z(p)))

def pts_cent(+ps: List<&2, V.Point>) -> V.Point:
  +n = U64.to_f64(U64.from_nat(List.length(&2, V.Point, ps)))
  +s = pts_sum(ps, 0.0f64, 0.0f64, 0.0f64)
  pt3(F64.div(V.pt_x(s), n), F64.div(V.pt_y(s), n), F64.div(V.pt_z(s), n))

def orth_u(+n: V.Dir) -> V.Dir:
  +ax = Bool.pick(V.Dir, F64.is_lt(F64.abs(V.dr_x(n)), 0.9f64), dr3(1.0f64, 0.0f64, 0.0f64), dr3(0.0f64, 1.0f64, 0.0f64))
  dunit(dcross(n, ax))

def angp_a(x: AngP) -> F64:
  AngP{a, p} = x
  a

def ang_ins_end(done: Bool, +x: AngP, +acc: List<&2, AngP>) -> List<&2, AngP>:
  match done:
    case True{}: List.reverse(&2, AngP, acc)
    case False{}: List.reverse(&2, AngP, x <> acc)

def ang_ins_zz(xs: List<&2, AngP>, done: Bool, +xa: F64, +x: AngP, +acc: List<&2, AngP>) -> List<&2, AngP>:
  match xs:
    case []: ang_ins_end(done, x, acc)
    case +h <> t:
      match done:
        case True{}: List.append(&2, AngP, List.reverse(&2, AngP, acc), h <> t)
        case False{}:
          +le = F64.is_le(xa, angp_a(h))
          ang_ins_zz(t, le, xa, x, Bool.pick(List<&2, AngP>, le, h <> x <> acc, h <> acc))

def ang_ins(+x: AngP, xs: List<&2, AngP>) -> List<&2, AngP>:
  ang_ins_zz(xs, False{}, angp_a(x), x, [])

def ang_sort(ps: List<&2, V.Point>, +c: V.Point, +u: V.Dir, +v: V.Dir, +acc: List<&2, AngP>) -> List<&2, AngP>:
  match ps:
    case []: acc
    case +p <> +t:
      +ang = KSF.fatan2(pdot(c, p, v), pdot(c, p, u))
      ang_sort(t, c, u, v, ang_ins(AngP{ang, p}, acc))

def ang_un(xs: List<&2, AngP>) -> List<&2, V.Point>:
  match xs:
    case []: []
    case AngP{a, p} <> t: p <> ang_un(t)

def cap_poly_go(ok: Bool, +us: List<&2, V.Point>, +n: V.Dir) -> List<&2, V.Point>:
  match ok:
    case False{}: []
    case True{}:
      +c = pts_cent(us)
      +u = orth_u(n)
      +v = dcross(n, u)
      ang_un(ang_sort(us, c, u, v, []))

def cap_poly(+cuts: List<&2, V.Point>, +n: V.Dir) -> List<&2, V.Point>:
  +us = uniq_pts(cuts, 1.0e-7f64, [])
  cap_poly_go(Nat.is_le(3n, List.length(&2, V.Point, us)), us, n)

def clip_faces_acc(cf: ClipF, +kept: List<&2, List<&2, V.Point>>, +all_c: List<&2, V.Point>) -> ClipP:
  ClipF{+pts, cuts} = cf
  +npts = List.length(&2, V.Point, pts)
  +kept2 = Bool.pick(List<&2, List<&2, V.Point>>, Nat.is_le(3n, npts), pts <> kept, kept)
  ClipP{kept2, List.append(&2, V.Point, cuts, all_c)}

def clip_faces_go(fs: List<&2, List<&2, V.Point>>, +n: V.Dir, +d: F64, acc: ClipP) -> ClipP:
  match fs:
    case []: acc
    case f <> t:
      ClipP{kept, all_c} = acc
      clip_faces_go(t, n, d, clip_faces_acc(clip_face_pl(f, n, d), kept, all_c))

def clip_poly_fin(cp: ClipP, +n: V.Dir) -> List<&2, List<&2, V.Point>>:
  ClipP{+kept, cuts} = cp
  +cap = cap_poly(cuts, n)
  +nc = List.length(&2, V.Point, cap)
  Bool.pick(List<&2, List<&2, V.Point>>, Nat.is_le(3n, nc), cap <> kept, kept)

def clip_poly_plane(+fs: List<&2, List<&2, V.Point>>, +n: V.Dir, +d: F64) -> List<&2, List<&2, V.Point>>:
  clip_poly_fin(clip_faces_go(fs, n, d, ClipP{[], []}), n)

def box_poly(+x0: F64, +x1: F64, +y0: F64, +y1: F64, +z0: F64, +z1: F64) -> List<&2, List<&2, V.Point>>:
  +p0 = pt3(x0, y0, z0)
  +p1 = pt3(x1, y0, z0)
  +p2 = pt3(x1, y1, z0)
  +p3 = pt3(x0, y1, z0)
  +p4 = pt3(x0, y0, z1)
  +p5 = pt3(x1, y0, z1)
  +p6 = pt3(x1, y1, z1)
  +p7 = pt3(x0, y1, z1)
  [[p0, p3, p2, p1], [p4, p5, p6, p7], [p0, p1, p5, p4], [p1, p2, p6, p5], [p2, p3, p7, p6], [p3, p0, p4, p7]]

def clip_by_fa_one(ok: Bool, +fr: EFr, +fn: BD.Fn, +open_fs: List<&2, String>, +t: F64, +poly: List<&2, List<&2, V.Point>>) -> List<&2, List<&2, V.Point>>:
  match ok:
    case False{}: []
    case True{}:
      +n = efr_n(fr)
      +o = efr_o(fr)
      +is_op = str_has(open_fs, BD.fn_name(fn))
      +d = F64.add(p_dot_n(o, n), Bool.pick(F64, is_op, t, F64.neg(t)))
      clip_poly_plane(poly, n, d)

def clip_by_fas(fas: List<&2, Ty.Face>, fns: List<&2, BD.Fn>, +open_fs: List<&2, String>, +t: F64, +poly: List<&2, List<&2, V.Point>>) -> List<&2, List<&2, V.Point>>:
  match fas:
    case []: poly
    case +fa <> ft:
      match fns:
        case []: poly
        case +fn <> nt:
          +fr = fa_out_n(fa)
          clip_by_fas(ft, nt, open_fs, t, clip_by_fa_one(efr_ok(fr), fr, fn, open_fs, t, poly))

def v_find_zz(vs: List<&2, V.Point>, done: Bool, +i: Nat, +acc: Nat, +q: V.Point) -> Nat:
  match vs:
    case []: acc
    case +p <> +t:
      match done:
        case True{}: acc
        case False{}:
          +hit = F64.is_le(pdist(p, q), 1.0e-7f64)
          v_find_zz(t, hit, Nat.add(i, 1n), Bool.pick(Nat, hit, i, acc), q)

def v_intern_go(found: Bool, +vs: List<&2, V.Point>, +k: Nat, +n: Nat, +q: V.Point) -> VUniq:
  match found:
    case True{}: VUniq{vs, k}
    case False{}: VUniq{List.append(&2, V.Point, vs, [q]), n}

def v_intern(+vs: List<&2, V.Point>, +q: V.Point) -> VUniq:
  +n = List.length(&2, V.Point, vs)
  +k = v_find_zz(vs, False{}, 0n, n, q)
  v_intern_go(Nat.is_lt(k, n), vs, k, n, q)

def vuniq_vs(u: VUniq) -> List<&2, V.Point>:
  VUniq{vs, k} = u
  vs

def vs_of_ring(ps: List<&2, V.Point>, +vs: List<&2, V.Point>) -> List<&2, V.Point>:
  match ps:
    case []: vs
    case +p <> +t: vs_of_ring(t, vuniq_vs(v_intern(vs, p)))

def vs_of_poly(fs: List<&2, List<&2, V.Point>>, +vs: List<&2, V.Point>) -> List<&2, V.Point>:
  match fs:
    case []: vs
    case f <> t: vs_of_poly(t, vs_of_ring(f, vs))

def e_find_zz(es: List<&2, EEdge>, done: Bool, +i: Nat, +acc: EBuild, +a: Nat, +b: Nat) -> EBuild:
  match es:
    case []: acc
    case EEdge{+ea, +eb} <> t:
      match done:
        case True{}: acc
        case False{}:
          +f = Bool.and(Nat.is_eq(ea, a), Nat.is_eq(eb, b))
          +r = Bool.and(Nat.is_eq(ea, b), Nat.is_eq(eb, a))
          +hit = Bool.or(f, r)
          e_find_zz(t, hit, Nat.add(i, 1n), Bool.pick(EBuild, hit, EBuild{[], i, f}, acc), a, b)

def e_intern_hit(found: Bool, +es: List<&2, EEdge>, +idx: Nat, +fwd: Bool, +n: Nat, +a: Nat, +b: Nat) -> EBuild:
  match found:
    case True{}: EBuild{es, idx, fwd}
    case False{}: EBuild{List.append(&2, EEdge, es, [EEdge{a, b}]), n, True{}}

def e_intern_res(r: EBuild, +es: List<&2, EEdge>, +n: Nat, +a: Nat, +b: Nat) -> EBuild:
  EBuild{dmy, +idx, +fwd} = r
  e_intern_hit(Nat.is_lt(idx, n), es, idx, fwd, n, a, b)

def e_intern(+es: List<&2, EEdge>, +a: Nat, +b: Nat) -> EBuild:
  +n = List.length(&2, EEdge, es)
  e_intern_res(e_find_zz(es, False{}, 0n, EBuild{[], n, True{}}, a, b), es, n, a, b)

def pt_at_l(vs: List<&2, V.Point>, +i: Nat) -> V.Point:
  match vs:
    case []: pt3(0.0f64, 0.0f64, 0.0f64)
    case p <> t:
      match i:
        case 0n: p
        case 1n+j: pt_at_l(t, j)

def next_pt_of(t: List<&2, V.Point>, +first: V.Point) -> V.Point:
  match t:
    case []: first
    case +h <> u: h

def eb_es(x: EBuild) -> List<&2, EEdge>:
  EBuild{es, idx, fwd} = x
  es

def eb_idx(x: EBuild) -> Nat:
  EBuild{es, idx, fwd} = x
  idx

def eb_fwd(x: EBuild) -> Bool:
  EBuild{es, idx, fwd} = x
  fwd

def fb_es(x: FBuild) -> List<&2, EEdge>:
  FBuild{es, uses} = x
  es

def fb_uses(x: FBuild) -> List<&2, BD.Use>:
  FBuild{es, uses} = x
  uses

def ring_uses_go(ps: List<&2, V.Point>, +first: V.Point, +vs: List<&2, V.Point>, +nvs: Nat, +pl: G.GVal, +es: List<&2, EEdge>, +uses: List<&2, BD.Use>) -> FBuild:
  match ps:
    case []: FBuild{es, List.reverse(&2, BD.Use, uses)}
    case +a <> +t:
      +b = next_pt_of(t, first)
      +ia = v_find_zz(vs, False{}, 0n, nvs, a)
      +ib = v_find_zz(vs, False{}, 0n, nvs, b)
      +eb = e_intern(es, ia, ib)
      +fwd = eb_fwd(eb)
      +pa = pt_at_l(vs, Bool.pick(Nat, fwd, ia, ib))
      +pb = pt_at_l(vs, Bool.pick(Nat, fwd, ib, ia))
      ring_uses_go(t, first, vs, nvs, pl, eb_es(eb), pl_use(eb_idx(eb), fwd, pa, pb, pl) <> uses)

def poly_pl_3(ps: List<&2, V.Point>, +a: V.Point, +b: V.Point) -> G.GVal:
  match ps:
    case +c <> t: pl_from_3(a, b, c)
    case []: G.GV_pl{G.Pl{pt3(0.0f64, 0.0f64, 0.0f64), dr3(1.0f64, 0.0f64, 0.0f64), dr3(0.0f64, 1.0f64, 0.0f64)}}

def poly_pl_2(ps: List<&2, V.Point>, +a: V.Point) -> G.GVal:
  match ps:
    case +b <> t: poly_pl_3(t, a, b)
    case []: G.GV_pl{G.Pl{pt3(0.0f64, 0.0f64, 0.0f64), dr3(1.0f64, 0.0f64, 0.0f64), dr3(0.0f64, 1.0f64, 0.0f64)}}

def poly_pl_of(ps: List<&2, V.Point>) -> G.GVal:
  match ps:
    case +a <> t: poly_pl_2(t, a)
    case []: G.GV_pl{G.Pl{pt3(0.0f64, 0.0f64, 0.0f64), dr3(1.0f64, 0.0f64, 0.0f64), dr3(0.0f64, 1.0f64, 0.0f64)}}

def poly_fs_go(faces: List<&2, List<&2, V.Point>>, +fi: Nat, +vs: List<&2, V.Point>, +nvs: Nat, +nd: U64, +es: List<&2, EEdge>, +fs: List<&2, BD.FS>) -> PBuild:
  match faces:
    case []: PBuild{es, List.reverse(&2, BD.FS, fs)}
    case +f <> t:
      match f:
        case []: poly_fs_go(t, fi, vs, nvs, nd, es, fs)
        case +h <> +u:
          +pl = poly_pl_of(h <> u)
          +fb = ring_uses_go(h <> u, h, vs, nvs, pl, es, [])
          poly_fs_go(t, Nat.add(fi, 1n), vs, nvs, nd, fb_es(fb), F9.face1(pl, fb_uses(fb), nd, fi) <> fs)

def pts_to_vxs(ps: List<&2, V.Point>) -> List<&2, Ty.Vertex>:
  match ps:
    case []: []
    case p <> t: Ty.Vx{0u64, p} <> pts_to_vxs(t)

def eedges_to_eds(es: List<&2, EEdge>, +vs: List<&2, V.Point>) -> List<&2, Ty.Edge>:
  match es:
    case []: []
    case EEdge{+a, +b} <> t: F9.ed_ln(a, b, pt_at_l(vs, a), pt_at_l(vs, b)) <> eedges_to_eds(t, vs)

def sb_ok(s: ShellBt) -> Bool:
  ShellBt{ok, bt} = s
  ok

def sb_bt(s: ShellBt) -> BD.Bt:
  ShellBt{ok, bt} = s
  bt

def halfspace_pack(pb: PBuild, +vs: List<&2, V.Point>) -> ShellBt:
  PBuild{+es, +fs} = pb
  ShellBt{True{}, F9.pack(pts_to_vxs(vs), eedges_to_eds(es, vs), fs)}

def halfspace_fin(ok: Bool, +poly: List<&2, List<&2, V.Point>>, +nd: U64) -> ShellBt:
  match ok:
    case False{}: ShellBt{False{}, F9.pack([], [], [])}
    case True{}:
      +vs = vs_of_poly(poly, [])
      +nvs = List.length(&2, V.Point, vs)
      halfspace_pack(poly_fs_go(poly, 0n, vs, nvs, nd, [], []), vs)

def halfspace_shell_bt(+br: Ty.Brep, +fns: List<&2, BD.Fn>, +open_fs: List<&2, String>, +t: F64,
    +x0: F64, +x1: F64, +y0: F64, +y1: F64, +z0: F64, +z1: F64, +nd: U64) -> ShellBt:
  +pad = F64.add(F64.mul(2.0f64, t), 1.0f64)
  +p0 = box_poly(F64.sub(x0, pad), F64.add(x1, pad), F64.sub(y0, pad), F64.add(y1, pad), F64.sub(z0, pad), F64.add(z1, pad))
  +poly = clip_by_fas(Ty.brep_fas(br), fns, open_fs, t, p0)
  halfspace_fin(Nat.is_le(4n, List.length(&2, List<&2, V.Point>, poly)), poly, nd)

def all_faces_planar_zz(fas: List<&2, Ty.Face>, zz: Bool) -> Bool:
  match fas:
    case []: zz
    case +f <> t:
      match zz:
        case False{}: False{}
        case True{}: all_faces_planar_zz(t, efr_ok(fa_out_n(f)))

def all_faces_planar(fas: List<&2, Ty.Face>) -> Bool:
  all_faces_planar_zz(fas, True{})

def poly_convex_zz(left: Nat, zz: Bool, +i: Nat, +n: Nat, +xs: List<&2, F64>, +ys: List<&2, F64>, +sgn: F64) -> Bool:
  match left:
    case 0n: zz
    case 1n+m:
      match zz:
        case False{}: False{}
        case True{}:
          +i1 = mod_n(Nat.add(i, 1n), n)
          +i2 = mod_n(Nat.add(i, 2n), n)
          +ax = F64.sub(f_at(xs, i1), f_at(xs, i))
          +ay = F64.sub(f_at(ys, i1), f_at(ys, i))
          +bx = F64.sub(f_at(xs, i2), f_at(xs, i1))
          +by = F64.sub(f_at(ys, i2), f_at(ys, i1))
          +cr = F64.mul(sgn, F64.sub(F64.mul(ax, by), F64.mul(ay, bx)))
          poly_convex_zz(m, F64.is_lt(F64.neg(1.0e-9f64), cr), Nat.add(i, 1n), n, xs, ys, sgn)

def poly_convex_n(okn: Bool, +n: Nat, +xs: List<&2, F64>, +ys: List<&2, F64>) -> Bool:
  match okn:
    case False{}: False{}
    case True{}:
      +ar = poly_area_go(n, 0n, n, xs, ys, 0.0f64)
      +sgn = Bool.pick(F64, F64.is_lt(0.0f64, ar), 1.0f64, F64.neg(1.0f64))
      poly_convex_zz(n, True{}, 0n, n, xs, ys, sgn)

def poly_is_convex(p: Poly2) -> Bool:
  Poly2{ok, +xs, +ys} = p
  match ok:
    case False{}: False{}
    case True{}:
      +n = List.length(&2, F64, xs)
      poly_convex_n(Nat.is_le(3n, n), n, xs, ys)

def open_wall_match(+fa: Ty.Face, +fn: BD.Fn, +open_fs: List<&2, String>, +mx: F64, +my: F64, +ox: F64, +oy: F64) -> Bool:
  +in_op = str_has(open_fs, BD.fn_name(fn))
  +fr = fa_out_n(fa)
  +n = efr_n(fr)
  +o = efr_o(fr)
  +vert = F64.is_lt(F64.abs(V.dr_z(n)), 1.0e-5f64)
  +ndot = F64.add(F64.mul(V.dr_x(n), ox), F64.mul(V.dr_y(n), oy))
  +dist = F64.abs(F64.add(F64.mul(F64.sub(mx, V.pt_x(o)), V.dr_x(n)), F64.mul(F64.sub(my, V.pt_y(o)), V.dr_y(n))))
  Bool.and(in_op, Bool.and(efr_ok(fr), Bool.and(vert, Bool.and(F64.is_lt(0.999f64, ndot), F64.is_lt(dist, 1.0e-5f64)))))

def edge_is_open_zz(fas: List<&2, Ty.Face>, zz: Bool, fns: List<&2, BD.Fn>, +open_fs: List<&2, String>, +mx: F64, +my: F64, +ox: F64, +oy: F64) -> Bool:
  match fas:
    case []: zz
    case +fa <> ft:
      match zz:
        case True{}: True{}
        case False{}:
          match fns:
            case []: False{}
            case +fn <> nt: edge_is_open_zz(ft, open_wall_match(fa, fn, open_fs, mx, my, ox, oy), nt, open_fs, mx, my, ox, oy)

def poly_wall_ts_go(left: Nat, +i: Nat, +n: Nat, +xs: List<&2, F64>, +ys: List<&2, F64>, +sgn: F64,
    +fas: List<&2, Ty.Face>, +fns: List<&2, BD.Fn>, +open_fs: List<&2, String>, +t: F64) -> List<&2, F64>:
  match left:
    case 0n: []
    case 1n+m:
      +j = mod_n(Nat.add(i, 1n), n)
      +x0 = f_at(xs, i)
      +y0 = f_at(ys, i)
      +x1 = f_at(xs, j)
      +y1 = f_at(ys, j)
      +dx = F64.sub(x1, x0)
      +dy = F64.sub(y1, y0)
      +l = F64.sqrt(F64.add(F64.mul(dx, dx), F64.mul(dy, dy)))
      +ox = F64.mul(sgn, F64.div(dy, l))
      +oy = F64.mul(sgn, F64.div(F64.neg(dx), l))
      +mx = F64.mul(0.5f64, F64.add(x0, x1))
      +my = F64.mul(0.5f64, F64.add(y0, y1))
      +op = edge_is_open_zz(fas, False{}, fns, open_fs, mx, my, ox, oy)
      Bool.pick(F64, op, F64.neg(t), t) <> poly_wall_ts_go(m, Nat.add(i, 1n), n, xs, ys, sgn, fas, fns, open_fs, t)

def poly_wall_ts(p: Poly2, +br: Ty.Brep, +fns: List<&2, BD.Fn>, +open_fs: List<&2, String>, +t: F64) -> List<&2, F64>:
  Poly2{ok, +xs, +ys} = p
  match ok:
    case False{}: []
    case True{}:
      +n = List.length(&2, F64, xs)
      +ar = poly_area_go(n, 0n, n, xs, ys, 0.0f64)
      +sgn = Bool.pick(F64, F64.is_lt(0.0f64, ar), 1.0f64, F64.neg(1.0f64))
      poly_wall_ts_go(n, 0n, n, xs, ys, sgn, Ty.brep_fas(br), fns, open_fs, t)

def open_z_match(+fa: Ty.Face, +fn: BD.Fn, +open_fs: List<&2, String>, +want_top: Bool) -> Bool:
  +in_op = str_has(open_fs, BD.fn_name(fn))
  +fr = fa_out_n(fa)
  +nz = V.dr_z(efr_n(fr))
  +okz = Bool.pick(Bool, want_top, F64.is_lt(0.999f64, nz), F64.is_lt(nz, F64.neg(0.999f64)))
  Bool.and(in_op, Bool.and(efr_ok(fr), okz))

def has_open_z_zz(fas: List<&2, Ty.Face>, zz: Bool, fns: List<&2, BD.Fn>, +open_fs: List<&2, String>, +want_top: Bool) -> Bool:
  match fas:
    case []: zz
    case +fa <> ft:
      match zz:
        case True{}: True{}
        case False{}:
          match fns:
            case []: False{}
            case +fn <> nt: has_open_z_zz(ft, open_z_match(fa, fn, open_fs, want_top), nt, open_fs, want_top)

def has_open_z(+br: Ty.Brep, +fns: List<&2, BD.Fn>, +open_fs: List<&2, String>, +want_top: Bool) -> Bool:
  has_open_z_zz(Ty.brep_fas(br), False{}, fns, open_fs, want_top)

def top_face_nm_zz(fas: List<&2, Ty.Face>, done: Bool, fns: List<&2, BD.Fn>, +acc: String) -> String:
  match fas:
    case []: acc
    case +fa <> ft:
      match done:
        case True{}: acc
        case False{}:
          match fns:
            case []: acc
            case +fn <> nt:
              +fr = fa_out_n(fa)
              +hit = Bool.and(efr_ok(fr), F64.is_lt(0.999f64, V.dr_z(efr_n(fr))))
              +nm = BD.fn_name(fn)
              top_face_nm_zz(ft, hit, nt, Bool.pick(String, hit, nm, acc))

def top_face_nm(+br: Ty.Brep, +fns: List<&2, BD.Fn>) -> String:
  top_face_nm_zz(Ty.brep_fas(br), False{}, fns, "")

def missing_face_zz(open_fs: List<&2, String>, done: Bool, +acc: String, +fns: List<&2, BD.Fn>, +nf: Nat) -> String:
  match open_fs:
    case []: acc
    case +nm <> t:
      match done:
        case True{}: acc
        case False{}:
          +miss = Bool.not(Nat.is_lt(fn_find(fns, nm), nf))
          missing_face_zz(t, miss, Bool.pick(String, miss, nm, acc), fns, nf)

def missing_face(+open_fs: List<&2, String>, +fns: List<&2, BD.Fn>) -> String:
  missing_face_zz(open_fs, False{}, "", fns, List.length(&2, BD.Fn, fns))
