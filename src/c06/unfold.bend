import Base
import ../c01/types.bend as V
import ../c04/types.bend as Ty
import ../base/par.bend as B
import ./model.bend as M
import ./build.bend as BD
import ./tess.bend as TS
import ./draw.bend as DW
import ./iv.bend as I
import ./xp.bend as X
import ../c10/mesh.bend as M10
import ../k1/sf.bend as KS
import ../c16/gsheet.bend as GSH

type SG is Data:
  SL{ px: F64, py: F64, dx: F64, dy: F64, ln: F64, u0: F64 }
  SA{ cx: F64, cy: F64, sx: F64, sy: F64, ccw: Bool, rho: F64, u0: F64, a: F64 }

type BR is Data:
  BR{ u: F64, up: Bool, r: F64 }

type BF is Data:
  BF{ up: Bool, r: F64 }

type CHF is Data:
  CHF{ sg: List<&2, SG>, br: List<&2, BR>, dev: F64 }

type MP is Data:
  MP{ d: F64, u: F64, nx: F64, ny: F64 }

def hpi() -> F64:
  1.5707963267948966f64

def dirx(+k: U64) -> F64:
  Bool.pick(F64, U64.is_eq(k, 0u64), 1.0f64, Bool.pick(F64, U64.is_eq(k, 2u64), F64.neg(1.0f64), 0.0f64))

def diry(+k: U64) -> F64:
  Bool.pick(F64, U64.is_eq(k, 1u64), 1.0f64, Bool.pick(F64, U64.is_eq(k, 3u64), F64.neg(1.0f64), 0.0f64))

def lk(+k: U64) -> U64:
  U64.mod(U64.add(k, 1u64), 4u64)

def chf_go(ls: List<&2, F64>, bs: List<&2, BF>, +px: F64, +py: F64, +k: U64, +u: F64, +t: F64, +kf: F64, +sg: List<&2, SG>, +br: List<&2, BR>) -> CHF:
  match ls:
    case []: CHF{sg, br, u}
    case +l <> +lt:
      match bs:
        case []: CHF{SL{px, py, dirx(k), diry(k), l, u} <> sg, br, F64.add(u, l)}
        case +b <> +bt:
          BF{+up, +r} = b
          +ex = F64.add(px, F64.mul(l, dirx(k)))
          +ey = F64.add(py, F64.mul(l, diry(k)))
          +rho = Bool.pick(F64, up, F64.add(r, t), r)
          +sgn = Bool.pick(F64, up, 1.0f64, F64.neg(1.0f64))
          +cx = F64.add(ex, F64.mul(F64.mul(sgn, rho), dirx(lk(k))))
          +cy = F64.add(ey, F64.mul(F64.mul(sgn, rho), diry(lk(k))))
          +a = F64.mul(hpi(), F64.add(r, F64.mul(kf, t)))
          +u1 = F64.add(u, l)
          chf_go(lt, bt, F64.add(cx, F64.mul(rho, dirx(k))), F64.add(cy, F64.mul(rho, diry(k))), Bool.pick(U64, up, lk(k), U64.mod(U64.add(k, 3u64), 4u64)),
            F64.add(u1, a), t, kf, SA{cx, cy, F64.neg(F64.mul(sgn, dirx(lk(k)))), F64.neg(F64.mul(sgn, diry(lk(k)))), up, rho, u1, a} <> SL{px, py, dirx(k), diry(k), l, u} <> sg,
            BR{F64.add(u1, F64.mul(0.5f64, a)), up, r} <> br)

def chf_of(+ls: List<&2, F64>, +bs: List<&2, BF>, +t: F64, +kf: F64) -> CHF:
  chf_go(ls, bs, 0.0f64, 0.0f64, 0u64, 0.0f64, t, kf, [], [])

def chf_sg(+c: CHF) -> List<&2, SG>:
  CHF{+sg, br, dev} = c
  sg

def chf_br(+c: CHF) -> List<&2, BR>:
  CHF{sg, +br, dev} = c
  br

def chf_dev(+c: CHF) -> F64:
  CHF{sg, br, +dev} = c
  dev

def mp_d(+m: MP) -> F64:
  MP{+d, u, nx, ny} = m
  d

def mp_u(+m: MP) -> F64:
  MP{d, +u, nx, ny} = m
  u

def mp_nx(+m: MP) -> F64:
  MP{d, u, +nx, ny} = m
  nx

def mp_ny(+m: MP) -> F64:
  MP{d, u, nx, +ny} = m
  ny

def inr(+s: F64, +lo: F64, +hi: F64) -> Bool:
  Bool.and(F64.is_le(lo, s), F64.is_le(s, hi))

def sg_map(+g: SG, +x: F64, +y: F64) -> MP:
  match g:
    case SL{+px, +py, +dx, +dy, +ln, +u0}:
      +tx = F64.sub(x, px)
      +ty = F64.sub(y, py)
      +s = F64.add(F64.mul(tx, dx), F64.mul(ty, dy))
      +n = F64.sub(F64.mul(ty, dx), F64.mul(tx, dy))
      MP{Bool.pick(F64, inr(s, F64.neg(1.0e-4f64), F64.add(ln, 1.0e-4f64)), F64.abs(n), 1.0e300f64), F64.add(u0, s), F64.neg(dy), dx}
    case SA{+cx, +cy, +sx, +sy, +ccw, +rho, +u0, +a}:
      +qx = F64.sub(x, cx)
      +qy = F64.sub(y, cy)
      +r = F64.sqrt(F64.add(F64.mul(qx, qx), F64.mul(qy, qy)))
      +ph = KS.fatan2(F64.sub(F64.mul(sx, qy), F64.mul(sy, qx)), F64.add(F64.mul(sx, qx), F64.mul(sy, qy)))
      +tau = Bool.pick(F64, ccw, ph, F64.neg(ph))
      MP{Bool.pick(F64, inr(tau, F64.neg(1.0e-6f64), F64.add(hpi(), 1.0e-6f64)), F64.abs(F64.sub(r, rho)), 1.0e300f64),
        F64.add(u0, F64.mul(F64.div(tau, hpi()), a)), F64.div(qx, F64.max(r, 1.0e-300f64)), F64.div(qy, F64.max(r, 1.0e-300f64))}

def map_go(gs: List<&2, SG>, +x: F64, +y: F64, +best: MP) -> MP:
  match gs:
    case []: best
    case +g <> +t:
      +m = sg_map(g, x, y)
      map_go(t, x, y, Bool.pick(MP, F64.is_lt(mp_d(m), mp_d(best)), m, best))

def map_pt(+gs: List<&2, SG>, +p: V.Point) -> MP:
  V.Pt{+x, +y, z} = p
  map_go(gs, x, y, MP{1.0e300f64, 0.0f64, 0.0f64, 0.0f64})

def pz(+p: V.Point) -> F64:
  V.Pt{x, y, +z} = p
  z

def tri_bits(+gs: List<&2, SG>, +a: V.Point, +b: V.Point, +c: V.Point, +t: F64, +tol: F64) -> U64:
  +ma = map_pt(gs, a)
  +mb = map_pt(gs, b)
  +mc = map_pt(gs, c)
  +da = mp_d(ma)
  +db = mp_d(mb)
  +dc = mp_d(mc)
  +isa = F64.is_le(F64.max(da, F64.max(db, dc)), tol)
  +isb = Bool.and(F64.is_le(F64.abs(F64.sub(da, t)), tol), Bool.and(F64.is_le(F64.abs(F64.sub(db, t)), tol), F64.is_le(F64.abs(F64.sub(dc, t)), tol)))
  +nv = KS.cross(KS.psub(b, a), KS.psub(c, a))
  +nl = F64.sqrt(KS.dot(nv, nv))
  +gx = F64.div(F64.add(F64.add(V.pt_x(a), V.pt_x(b)), V.pt_x(c)), 3.0f64)
  +gy = F64.div(F64.add(F64.add(V.pt_y(a), V.pt_y(b)), V.pt_y(c)), 3.0f64)
  +mg = map_go(gs, gx, gy, MP{1.0e300f64, 0.0f64, 0.0f64, 0.0f64})
  +dn = F64.abs(F64.add(F64.mul(KS.dx(nv), mp_nx(mg)), F64.mul(KS.dy(nv), mp_ny(mg))))
  +isw = F64.is_le(dn, F64.mul(1.0e-3f64, nl))
  U64.or(Bool.pick(U64, isa, 1u64, 0u64), U64.or(Bool.pick(U64, isb, 2u64, 0u64), Bool.pick(U64, isw, 4u64, 0u64)))

def tri_keys(ts: List<&2, TS.Tri>, ns: List<&2, Nat>, +pt: B.Tb<&2, V.Point>, +gs: List<&2, SG>, +t: F64, +tol: F64, +acc: List<&2, U64>) -> List<&2, U64>:
  match ts:
    case []: acc
    case +x <> +r:
      match ns:
        case []: acc
        case +f <> +nr:
          +bits = tri_bits(gs, B.tb_get(V.Point, pt, U32.from_nat(TS.ta(x))), B.tb_get(V.Point, pt, U32.from_nat(TS.tb(x))), B.tb_get(V.Point, pt, U32.from_nat(TS.tc(x))), t, tol)
          tri_keys(r, nr, pt, gs, t, tol, U64.or(U64.shln(U64.from_nat(f), 8n), bits) <> acc)

def u_lt2(+a: U64, +b: U64) -> B.Sgn:
  B.sgn_pick(U64.is_lt(a, b), U64.is_lt(b, a))

def u_lt(a: U64, b: U64) -> B.Sgn:
  u_lt2(a, b)

def so_u(s: B.So<&2, U64>) -> List<&2, U64>:
  B.So{ok, xs} = s
  xs

def grp_and(xs: List<&2, U64>, +cf: U64, +cb: U64, +acc: List<&2, U64>) -> List<&2, U64>:
  match xs:
    case []: cb <> acc
    case +x <> +r:
      +f = U64.shrn(x, 8n)
      +b = U64.and(x, 255u64)
      +same = U64.is_eq(f, cf)
      grp_and(r, f, Bool.pick(U64, same, U64.and(cb, b), b), Bool.pick(List<&2, U64>, same, acc, cb <> acc))

def grp_sum(xs: List<&2, U64>, +cf: U64, +cb: U64, +acc: List<&2, U64>) -> List<&2, U64>:
  match xs:
    case []: cb <> acc
    case +x <> +r:
      +f = U64.shrn(x, 8n)
      +b = U64.and(x, 255u64)
      +same = U64.is_eq(f, cf)
      grp_sum(r, f, Bool.pick(U64, same, U64.add(cb, b), b), Bool.pick(List<&2, U64>, same, acc, cb <> acc))

def rev_u(xs: List<&2, U64>, +acc: List<&2, U64>) -> List<&2, U64>:
  match xs:
    case []: acc
    case +x <> +r: rev_u(r, x <> acc)

def groups(xs: List<&2, U64>, +sum: Bool) -> List<&2, U64>:
  match xs:
    case []: []
    case +x <> +r: rev_u(Bool.pick(List<&2, U64>, sum, grp_sum(r, U64.shrn(x, 8n), U64.and(x, 255u64), []), grp_and(r, U64.shrn(x, 8n), U64.and(x, 255u64), [])), [])

def ce_keys(cs: List<&2, Ty.HCoedge>, +ct: B.Tb<&2, Ty.Coedge>, +a: U64, +acc: List<&2, U64>) -> List<&2, U64>:
  match cs:
    case []: acc
    case +h <> +t: ce_keys(t, ct, a, U64.or(U64.shln(U64.from_nat(Ty.he_idx(Ty.ce_edge(B.tb_get(Ty.Coedge, ct, U32.from_nat(Ty.hc_idx(h)))))), 8n), a) <> acc)

def lp_keys(ls: List<&2, Ty.HLoop>, +lt: B.Tb<&2, Ty.Loop>, +ct: B.Tb<&2, Ty.Coedge>, +a: U64, +acc: List<&2, U64>) -> List<&2, U64>:
  match ls:
    case []: acc
    case +h <> +t: lp_keys(t, lt, ct, a, ce_keys(Ty.lp_ces(B.tb_get(Ty.Loop, lt, U32.from_nat(Ty.hlp_idx(h)))), ct, a, acc))

def fa_keys(fs: List<&2, Ty.Face>, +lt: B.Tb<&2, Ty.Loop>, +ct: B.Tb<&2, Ty.Coedge>, +cl: B.Tb<&2, U64>, +f: Nat, +acc: List<&2, U64>) -> List<&2, U64>:
  match fs:
    case []: acc
    case +x <> +t: fa_keys(t, lt, ct, cl, Nat.add(f, 1n), lp_keys(Ty.fa_loops(x), lt, ct, U64.and(B.tb_get(U64, cl, U32.from_nat(f)), 1u64), acc))

def mpt(+gs: List<&2, SG>, +p: V.Point) -> V.Vec2:
  V.V2{mp_u(map_pt(gs, p)), pz(p)}

def v2x(+v: V.Vec2) -> F64:
  V.V2{+x, y} = v
  x

def v2y(+v: V.Vec2) -> F64:
  V.V2{x, +y} = v
  y

type PL is Data:
  PL{ s: String, n: Nat }

def pl_s(+p: PL) -> String:
  PL{+s, n} = p
  s

def pl_n(+p: PL) -> Nat:
  PL{s, +n} = p
  n

def poly_dx(ps: List<&2, V.Point>, +gs: List<&2, SG>, +prev: V.Vec2, +acc: PL) -> PL:
  match ps:
    case []: acc
    case +p <> +r:
      PL{+s, +n} = acc
      +q = mpt(gs, p)
      poly_dx(r, gs, q, PL{s ++ DW.dx_line("CUT", v2x(prev), v2y(prev), v2x(q), v2y(q)), Nat.add(n, 1n)})

def ed_dx(+e: Ty.Edge, +sm: List<&2, V.Point>, +tv: B.Tb<&2, V.Point>, +gs: List<&2, SG>, +acc: PL) -> PL:
  Ty.Ed{g, +v0, +v1, +k} = e
  Bool.pick(PL, DW.ek_deg(k), acc,
    poly_dx(List.append(&2, V.Point, sm, [B.tb_get(V.Point, tv, U32.from_nat(Ty.hv_idx(v1)))]), gs, mpt(gs, B.tb_get(V.Point, tv, U32.from_nat(Ty.hv_idx(v0)))), acc))

def eds_dx(es: List<&2, Ty.Edge>, ss: List<&2, List<&2, V.Point>>, cn: List<&2, U64>, +tv: B.Tb<&2, V.Point>, +gs: List<&2, SG>, +acc: PL) -> PL:
  match es:
    case []: acc
    case +e <> +et:
      match ss:
        case []: acc
        case +sm <> +st:
          match cn:
            case []: acc
            case +c <> +ct: eds_dx(et, st, ct, tv, gs, Bool.pick(PL, U64.is_eq(c, 1u64), ed_dx(e, sm, tv, gs, acc), acc))

def tri_area(+gs: List<&2, SG>, +a: V.Point, +b: V.Point, +c: V.Point) -> F64:
  +pa = mpt(gs, a)
  +pb = mpt(gs, b)
  +pc = mpt(gs, c)
  F64.mul(0.5f64, F64.abs(F64.sub(F64.mul(F64.sub(v2x(pb), v2x(pa)), F64.sub(v2y(pc), v2y(pa))), F64.mul(F64.sub(v2x(pc), v2x(pa)), F64.sub(v2y(pb), v2y(pa))))))

def area_go(ts: List<&2, TS.Tri>, ns: List<&2, Nat>, +pt: B.Tb<&2, V.Point>, +cl: B.Tb<&2, U64>, +gs: List<&2, SG>, +acc: F64) -> F64:
  match ts:
    case []: acc
    case +x <> +r:
      match ns:
        case []: acc
        case +f <> +nr:
          +on = U64.is_eq(U64.and(B.tb_get(U64, cl, U32.from_nat(f)), 1u64), 1u64)
          area_go(r, nr, pt, cl, gs, Bool.pick(F64, on, F64.add(acc, tri_area(gs, B.tb_get(V.Point, pt, U32.from_nat(TS.ta(x))), B.tb_get(V.Point, pt, U32.from_nat(TS.tb(x))), B.tb_get(V.Point, pt, U32.from_nat(TS.tc(x))))), acc))

def odd_names(cs: List<&2, U64>, fs: List<&2, BD.Fn>, +acc: String) -> String:
  match cs:
    case []: acc
    case +c <> +ct:
      match fs:
        case []: acc
        case +f <> +ft: odd_names(ct, ft, Bool.pick(String, U64.is_eq(c, 0u64), acc ++ " " ++ BD.fn_name(f), acc))

def br_dx(bs: List<&2, BR>, +w: F64, +acc: String) -> String:
  match bs:
    case []: acc
    case +b <> +r:
      BR{+u, +up, +rr} = b
      br_dx(r, w, acc ++ DW.dx_line("BEND", u, 0.0f64, u, w) ++
        DW.dx_text(F64.add(u, 1.0f64), F64.mul(0.5f64, w), 2.5f64, Bool.pick(String, up, "UP", "DOWN") ++ " 90 R" ++ F64.show(rr)))

def fl_head() -> String:
  "0\nSECTION\n2\nHEADER\n9\n$ACADVER\n1\nAC1009\n0\nENDSEC\n0\nSECTION\n2\nTABLES\n0\nTABLE\n2\nLTYPE\n70\n1\n" ++
  "0\nLTYPE\n2\nCONTINUOUS\n70\n0\n3\nSolid line\n72\n65\n73\n0\n40\n0.0\n0\nENDTAB\n" ++
  "0\nTABLE\n2\nLAYER\n70\n3\n0\nLAYER\n2\nCUT\n70\n0\n62\n7\n6\nCONTINUOUS\n0\nLAYER\n2\nBEND\n70\n0\n62\n1\n6\nCONTINUOUS\n" ++
  "0\nLAYER\n2\nTEXT\n70\n0\n62\n7\n6\nCONTINUOUS\n0\nENDTAB\n0\nENDSEC\n0\nSECTION\n2\nENTITIES\n"

type UF is Data:
  UF{ ok: Bool, dxf: String, rep: String }

def uf_ok(+u: UF) -> Bool:
  UF{+ok, dxf, rep} = u
  ok

def uf_dxf(+u: UF) -> String:
  UF{ok, +dxf, rep} = u
  dxf

def uf_rep(+u: UF) -> String:
  UF{ok, dxf, +rep} = u
  rep

def unfold_m(+b: M.Body, +m: TS.Mp, +ls: List<&2, F64>, +bs: List<&2, BF>, +t: F64, +w: F64, +k: F64, +nd: U64, +sid: U64) -> UF:
  +br = M.bd_brep(b)
  +ch = chf_of(ls, bs, t, k)
  +gs = chf_sg(ch)
  +g5 = chf_sg(chf_of(ls, bs, t, 0.5f64))
  +pt = B.tb_of(V.Point, TS.mp_ps(m), V.Pt{0.0f64, 0.0f64, 0.0f64})
  +tol = F64.mul(1.0e-6f64, F64.add(1.0f64, chf_dev(ch)))
  +cls = groups(so_u(B.msort(~U64, ~u_lt, tri_keys(TS.mp_ts(m), DW.fid_go(TS.mp_ns(m), 0n, []), pt, gs, t, tol, []))), False{})
  +nf = List.length(&2, Ty.Face, Ty.brep_fas(br))
  +ne = List.length(&2, Ty.Edge, Ty.brep_es(br))
  +cl = B.tb_of(U64, cls, 0u64)
  +cn = groups(so_u(B.msort(~U64, ~u_lt, fa_keys(Ty.brep_fas(br), B.tb_of(Ty.Loop, Ty.brep_lps(br), Ty.lp_dflt()), B.tb_of(Ty.Coedge, Ty.brep_ces(br), Ty.ce_dflt()), cl, 0n, []))), True{})
  +ok = Bool.and(Nat.is_eq(List.length(&2, U64, cls), nf), Nat.is_eq(List.length(&2, U64, cn), ne))
  +tv = B.tb_of(V.Point, TS.vx_pts(Ty.brep_vs(br)), V.Pt{0.0f64, 0.0f64, 0.0f64})
  +pl = eds_dx(TS.mp_es(m), TS.mp_ss(m), cn, tv, gs, PL{"", 0n})
  +ar = area_go(TS.mp_ts(m), DW.fid_go(TS.mp_ns(m), 0n, []), pt, cl, g5, 0.0f64)
  +vi = M.ms_vol(M.body_ms(b))
  +vm = F64.mul(0.5f64, F64.add(I.i_lo(vi), I.i_hi(vi)))
  +dev = chf_dev(ch)
  +title = DW.dx_text(0.0f64, F64.neg(8.0f64), 3.5f64, "BendCAD flat pattern  node " ++ U64.show(nd) ++ " sheet " ++ U64.show(sid) ++ "  units mm") ++
    DW.dx_text(0.0f64, F64.neg(13.0f64), 2.5f64, "K=" ++ F64.show(k) ++ " T=" ++ F64.show(t) ++ " blank " ++ F64.show(dev) ++ " x " ++ F64.show(w) ++
      "  outline seen from side A (the right-hand surface of the chain), u along the chain at the neutral radius R + K T, v = z")
  UF{ok, fl_head() ++ pl_s(pl) ++ br_dx(chf_br(ch), w, "") ++ title ++ DW.dx_tail(),
    "unfold k=" ++ F64.show(k) ++ " blank=" ++ F64.show(dev) ++ "x" ++ F64.show(w) ++ " outline-segments=" ++ Nat.show(pl_n(pl)) ++
      " area(K=0.5)=" ++ F64.show(ar) ++ " area*T=" ++ F64.show(F64.mul(ar, t)) ++ " volume=[" ++ F64.show(I.i_lo(vi)) ++ ", " ++ F64.show(I.i_hi(vi)) ++ "] rel=" ++
      F64.show(F64.div(F64.abs(F64.sub(F64.mul(ar, t), vm)), vm)) ++ " mesh-chord=0.05 not-through:" ++ odd_names(cls, M.bd_fns(b), "") ++ "\n"}

def unfold(+b: M.Body, +ls: List<&2, F64>, +bs: List<&2, BF>, +t: F64, +w: F64, +k: F64, +nd: U64, +sid: U64) -> UF:
  unfold_m(b, TS.mesh_of(b, M10.q_mk(0.05f64, 0.05f64, 10000000n, 0u64)), ls, bs, t, w, k, nd, sid)

def bfs_of(bs: List<&2, GSH.GB>, +e: X.Env) -> List<&2, BF>:
  match bs:
    case []: []
    case +b <> +r: BF{GSH.gb_up(b), X.xp_ev(GSH.gb_r(b), e)} <> bfs_of(r, e)
