import Base
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c04/types.bend as Ty
import ../c04/ops.bend as B4
import ../base/par.bend as B
import ../c06/model.bend as M
import ../c06/build.bend as BD
import ../c06/xp.bend as X
import ../c06/sx.bend as S
import ../k1/sf.bend as KS
import ./std.bend as SD
import ./thr.bend as KT
import ../c06/iv.bend as I
import ../c06/gear.bend as GR
import ./fit.bend as KF

type Ax is Data:
  Ax{ p: V.Point, n: V.Dir }

type Ent is Data:
  Ent{ nd: U64, i: Nat, k: U64, h: M.Hs, ax: Ax, rb: F64, std: String, g: List<&2, F64> }

type Cf is Data:
  Cf{ cone: Bool, r: F64, o: V.Point, nm: String, lo: F64, hi: F64 }

type Pf is Data:
  Pf{ o: V.Point, n: V.Dir, ls: List<&2, Ty.HLoop> }

type Vr is Data:
  Vr{ ok: Bool, s: String }

def dsub(+a: V.Point, +b: V.Point) -> V.Dir:
  V.Dr{F64.sub(V.pt_x(a), V.pt_x(b)), F64.sub(V.pt_y(a), V.pt_y(b)), F64.sub(V.pt_z(a), V.pt_z(b))}

def ddot(+a: V.Dir, +b: V.Dir) -> F64:
  F64.add(F64.add(F64.mul(V.dr_x(a), V.dr_x(b)), F64.mul(V.dr_y(a), V.dr_y(b))), F64.mul(V.dr_z(a), V.dr_z(b)))

def dlen(+a: V.Dir) -> F64:
  F64.sqrt(ddot(a, a))

def dmn(+a: V.Dir, +b: V.Dir) -> V.Dir:
  V.Dr{F64.sub(V.dr_x(a), V.dr_x(b)), F64.sub(V.dr_y(a), V.dr_y(b)), F64.sub(V.dr_z(a), V.dr_z(b))}

def dsc(+a: V.Dir, +k: F64) -> V.Dir:
  V.Dr{F64.mul(V.dr_x(a), k), F64.mul(V.dr_y(a), k), F64.mul(V.dr_z(a), k)}

def tol(+x: F64) -> F64:
  F64.mul(1.0e-9f64, F64.add(1.0f64, F64.abs(x)))

def near(+a: F64, +b: F64) -> Bool:
  F64.is_le(F64.abs(F64.sub(a, b)), tol(b))

def r6(+x: F64) -> F64:
  F64.div(KS.f_round(F64.mul(x, 1.0e6f64)), 1.0e6f64)

def ax_p(+a: Ax) -> V.Point:
  Ax{+p, n} = a
  p

def ax_n(+a: Ax) -> V.Dir:
  Ax{p, +n} = a
  n

def depth(+a: Ax, +q: V.Point) -> F64:
  ddot(dsub(ax_p(a), q), ax_n(a))

def par(+d: V.Dir, +n: V.Dir) -> Bool:
  F64.is_le(dlen(M.dcross(d, n)), F64.mul(1.0e-9f64, F64.mul(dlen(d), dlen(n))))

def coax(+d: V.Dir, +o: V.Point, +a: Ax) -> Bool:
  +p = ax_p(a)
  +sc = tol(dlen(dsub(p, V.Pt{0.0f64, 0.0f64, 0.0f64})))
  Bool.and(par(d, ax_n(a)), F64.is_le(dlen(M.dcross(dsub(p, o), d)), F64.mul(sc, dlen(d))))

def hs0() -> M.Hs:
  M.Hs{0u64, "", "", X.X_k{0.0f64}, X.X_k{0.0f64}, X.X_k{0.0f64}}

def ent_ax_pl(+pb: M.Body, +x: F64, +y: F64) -> Ax:
  +pl = M.bd_pl(pb)
  Ax{M.pl_pt(V.Pt{x, y, 0.0f64}, pl), M.pl_dir(V.Dr{0.0f64, 0.0f64, 1.0f64}, pl)}

def ent_ax_fa(+bb: M.Body, +f: M.Sel, +base: U64, +x: F64, +y: F64) -> Ax:
  +nm = M.sel_name(bb, f, base)
  +fr = M.frame_of(M.fa_nth(Ty.brep_fas(M.bd_brep(bb)), M.name_idx(M.bd_fns(bb), nm, 0n)))
  +q = M.hs_loc_of(String.is_empty(M.sel_nm(f)), fr, x, y)
  +pl = M.bd_pl(bb)
  Ax{M.pl_pt(M.fr_o(M.fr_at(fr, V.v2_x(q), V.v2_y(q))), pl), M.pl_dir(M.fr_n(fr), pl)}

def ent_ax_go(isp: Bool, +bb: M.Body, +pb: M.Body, +f: M.Sel, +base: U64, +x: F64, +y: F64) -> Ax:
  match isp:
    case True{}: ent_ax_pl(pb, x, y)
    case False{}: ent_ax_fa(bb, f, base, x, y)

def ent_ax(+bb: M.Body, +pb: M.Body, +f: M.Sel, +base: U64, +x: F64, +y: F64) -> Ax:
  ent_ax_go(M.sel_is_plane(f), bb, pb, f, base, x, y)

def ents_hs(hs: List<&2, M.Hs>, +nd: U64, +i: Nat, +bb: M.Body, +pb: M.Body, +f: M.Sel, +base: U64, +e: X.Env, +acc: List<&2, Ent>) -> List<&2, Ent>:
  match hs:
    case []: acc
    case +h <> +t:
      M.Hs{+k, sz, cls, +x, +y, r} = h
      +rest = ents_hs(t, nd, Nat.add(i, 1n), bb, pb, f, base, e, acc)
      Bool.pick(List<&2, Ent>, U64.is_eq(k, 0u64), rest, Ent{nd, i, k, h, ent_ax(bb, pb, f, base, X.xp_ev(x, e), X.xp_ev(y, e)), M.hs_bore(h, e), "", []} <> rest)

def cyl_at(+bb: M.Body, +f: M.Sel) -> M.Cyf:
  M.cyf_of(M.fa_nth(Ty.brep_fas(M.bd_brep(bb)), M.name_idx(M.bd_fns(bb), M.sel_nm(f), 0n)))

def ent_gv(+bb: M.Body, +f: M.Sel, +std: String, +z: F64, +nd: U64) -> Ent:
  +c = cyl_at(bb, f)
  +a = M.ax_canon(M.cyf_a(c))
  +r = M.cyf_r(c)
  +row = SD.row(M.gv_tab(std), M.d_nom(F64.mul(2.0f64, r)))
  +pl = M.bd_pl(bb)
  Ent{nd, 0n, 10u64, hs0(), Ax{M.pl_pt(M.ax_at(M.cyf_o(c), a, z), pl), M.pl_dir(a, pl)}, r, std,
    [z, F64.mul(2.0f64, r), SD.fv_go(row, 2n), SD.fv_go(row, 3n), SD.fv_go(row, 4n), SD.fv_go(row, 0n)]}

def ent_xt(+bb: M.Body, +f: M.Sel, +sz: String, +cls: String, +nd: U64) -> Ent:
  +c = cyl_at(bb, f)
  +pl = M.bd_pl(bb)
  Ent{nd, 0n, 12u64, M.Hs{12u64, sz, cls, X.X_k{0.0f64}, X.X_k{0.0f64}, X.X_k{0.0f64}}, Ax{M.pl_pt(M.cyf_o(c), pl), M.pl_dir(M.cyf_a(c), pl)}, M.cyf_r(c), "", []}

def z_ax() -> Ax:
  Ax{V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Dr{0.0f64, 0.0f64, 1.0f64}}

def ent_sc(+n: U64, +sz: String, +l: F64, +acc: List<&2, Ent>) -> List<&2, Ent>:
  +a = z_ax()
  Ent{n, 0n, 13u64, M.Hs{13u64, sz, "6g", X.X_k{0.0f64}, X.X_k{0.0f64}, X.X_k{0.0f64}}, a, l, "ISO 4762", []} <>
    Ent{n, 0n, 12u64, M.Hs{12u64, sz, "6g", X.X_k{0.0f64}, X.X_k{0.0f64}, X.X_k{0.0f64}}, a, M.sc_rc(SD.fv(SD.fa(sz), 0n), SD.fv(SD.fa(sz), 1n)), "", []} <> acc

def ent_bg(+n: U64, +g: String, +p: String, +acc: List<&2, Ent>) -> List<&2, Ent>:
  Ent{n, 0n, 14u64, M.Hs{14u64, g, p, X.X_k{0.0f64}, X.X_k{0.0f64}, X.X_k{0.0f64}}, z_ax(), 0.0f64, "bearing", []} <> acc

def ent_gr(+n: U64, +m: F64, +z: F64, +ds: F64, +bore: F64, +acc: List<&2, Ent>) -> List<&2, Ent>:
  Ent{n, 0n, 15u64, M.Hs{15u64, "", "", X.X_k{0.0f64}, X.X_k{0.0f64}, X.X_k{0.0f64}}, z_ax(), 0.0f64, "gear", [m, z, ds, bore]} <> acc

def ent_kw(+bb: M.Body, +f: M.Sel, +side: U64, +l: F64, +z: F64, +thru: Bool, +nd: U64) -> Ent:
  +br = M.bd_brep(bb)
  +fa = M.fa_nth(Ty.brep_fas(br), M.name_idx(M.bd_fns(bb), M.sel_nm(f), 0n))
  +c = M.cyf_of(fa)
  +a = M.ax_canon(M.cyf_a(c))
  +r = M.cyf_r(c)
  +sh = M.cyf_sh(c)
  +row = SD.row("key", M.d_nom(F64.mul(2.0f64, r)))
  +sp = M.kw_span(bb, fa, a, thru)
  +z0 = Bool.pick(F64, thru, V.v2_x(sp), z)
  +pl = M.bd_pl(bb)
  +sd = M.pl_dir(M.side_dir(side), pl)
  Ent{nd, 0n, 11u64, hs0(), Ax{M.pl_pt(M.ax_at(M.cyf_o(c), a, z0), pl), M.pl_dir(a, pl)}, r, Bool.pick(String, sh, "shaft", "hub"),
    [SD.fv_go(row, 2n), SD.fv_go(row, Bool.pick(Nat, sh, 4n, 5n)), Bool.pick(F64, thru, F64.sub(V.v2_y(sp), V.v2_x(sp)), l),
      V.dr_x(sd), V.dr_y(sd), V.dr_z(sd), F64.mul(2.0f64, r)]}

type St is Data:
  St{ go: Bool, n: U64, acc: List<&2, Ent> }

def st_go(+s: St) -> Bool:
  St{+g, n, acc} = s
  g

def st_n(+s: St) -> U64:
  St{g, +n, acc} = s
  n

def st_acc(+s: St) -> List<&2, Ent>:
  St{g, n, +acc} = s
  acc

def step_d(+o: M.Op, +acc: List<&2, Ent>) -> St:
  St{M.op_has_base(o), M.op_base(o), acc}

def bbody(+cs: List<&2, M.CE>, +base: U64) -> M.Body:
  M.nr_body(M.ce_r(M.ce_find(cs, base)))

def step(o: M.Op, +n: U64, +cs: List<&2, M.CE>, +e: X.Env, +acc: List<&2, Ent>) -> St:
  match o:
    case M.O_sholes{+base, +f, +hs, d, thru}: St{True{}, base, ents_hs(hs, n, 0n, bbody(cs, base), bbody(cs, M.sel_nd(f)), f, base, e, acc)}
    case M.O_groove{+base, +f, +std, +z}: St{True{}, base, ent_gv(bbody(cs, base), f, std, X.xp_ev(z, e), n) <> acc}
    case M.O_keyway{+base, +f, +side, +l, +z, +thru}:
      St{True{}, base, ent_kw(bbody(cs, base), f, side, X.xp_ev(l, e), X.xp_ev(z, e), thru, n) <> acc}
    case M.O_xthread{+base, +f, +sz, +cls}: St{True{}, base, ent_xt(bbody(cs, base), f, sz, cls, n) <> acc}
    case M.O_screw{std, +sz, +l, thr}: St{False{}, 0u64, ent_sc(n, sz, X.xp_ev(l, e), acc)}
    case M.O_bearing{+g, +part}: St{False{}, 0u64, ent_bg(n, g, part, acc)}
    case M.O_gear{+gm, +gz, gb, +gds, +gbo}: St{False{}, 0u64, ent_gr(n, X.xp_ev(gm, e), U64.to_f64(gz), X.xp_ev(gds, e), X.xp_ev(gbo, e), acc)}
    case M.O_move{+base, tx, ty, tz, q}: St{True{}, base, acc}
    case M.O_rot{+base, ax, deg}: St{True{}, base, acc}
    case _: step_d(o, acc)

def dl_of(o: M.Op, +e: X.Env) -> M.Pl:
  match o:
    case M.O_move{base, +tx, +ty, +tz, +q}: M.pl_move(M.pl_id(), q, X.xp_ev(tx, e), X.xp_ev(ty, e), X.xp_ev(tz, e))
    case M.O_rot{base, +ax, +deg}: M.pl_rot(M.pl_id(), ax, I.sin_cos_deg(X.xp_ev(deg, e)))
    case _: M.pl_id()

def is_pl(o: M.Op) -> Bool:
  match o:
    case M.O_move{base, tx, ty, tz, q}: True{}
    case M.O_rot{base, ax, deg}: True{}
    case _: False{}

def pl_cat(a: M.Pl, b: M.Pl) -> M.Pl:
  M.Pl{+m, +tx, +ty, +tz, +mi, +ti} = a
  M.Pl{+bm, +bx, +by, +bz, +bmi, +bti} = b
  +t = M.m3_ap(m, bx, by, bz)
  +tr = M.im_ap(mi, bti)
  M.Pl{M.m3_mul(m, bm), F64.add(M.f_nth(t, 0n), tx), F64.add(M.f_nth(t, 1n), ty), F64.add(M.f_nth(t, 2n), tz), M.im_mul(mi, bmi),
    [M.padd(M.i_nth(tr, 0n), M.i_nth(ti, 0n)), M.padd(M.i_nth(tr, 1n), M.i_nth(ti, 1n)), M.padd(M.i_nth(tr, 2n), M.i_nth(ti, 2n))]}

def kw_tf(+g: List<&2, F64>, +d: M.Pl) -> List<&2, F64>:
  +s = M.pl_dir(V.Dr{SD.fv_go(g, 3n), SD.fv_go(g, 4n), SD.fv_go(g, 5n)}, d)
  [SD.fv_go(g, 0n), SD.fv_go(g, 1n), SD.fv_go(g, 2n), V.dr_x(s), V.dr_y(s), V.dr_z(s), SD.fv_go(g, 6n)]

def ent_tf(x: Ent, +d: M.Pl) -> Ent:
  Ent{+nd, +i, +k, +h, +ax, +rb, +std, +g} = x
  Ent{nd, i, k, h, Ax{M.pl_pt(ax_p(ax), d), M.pl_dir(ax_n(ax), d)}, rb, std, Bool.pick(List<&2, F64>, U64.is_eq(k, 11u64), kw_tf(g, d), g)}

def ents_tf(xs: List<&2, Ent>, +d: M.Pl) -> List<&2, Ent>:
  match xs:
    case []: []
    case +x <> t: ent_tf(x, d) <> ents_tf(t, d)

def walk(fuel: Nat, go: Bool, +ns: List<&2, M.Node>, +n: U64, +acc: List<&2, Ent>, +mv: Bool, +d: M.Pl, +cs: List<&2, M.CE>, +e: X.Env) -> List<&2, Ent>:
  match fuel:
    case 0n: acc
    case 1n+k:
      match go:
        case False{}: acc
        case True{}:
          +o = M.nd_op(ns, n)
          +r = step(o, n, cs, e, [])
          +nw = st_acc(r)
          walk(k, st_go(r), ns, st_n(r), List.append(&2, Ent, Bool.pick(List<&2, Ent>, mv, ents_tf(nw, d), nw), acc),
            Bool.or(mv, is_pl(o)), pl_cat(d, dl_of(o, e)), cs, e)

def cf_of(s: G.GVal, +nm: String, +ls: List<&2, Ty.HLoop>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>,
    +pl: M.Pl, +a: Ax, +acc: List<&2, Cf>) -> List<&2, Cf>:
  match s:
    case G.GV_cy{w}:
      G.Cy{+o, +d, +r} = w
      +ow = M.pl_pt(o, pl)
      +x = M.lps_ext(ls, tl, tc, te, tv, pl, ax_p(a), M.dneg(ax_n(a)), M.ext0())
      Bool.pick(List<&2, Cf>, coax(M.pl_dir(d, pl), ow, a), Cf{False{}, r, ow, nm, V.v2_x(x), V.v2_y(x)} <> acc, acc)
    case G.GV_co{w}:
      G.Co{+o, +d, +k} = w
      +ow = M.pl_pt(o, pl)
      +x = M.lps_ext(ls, tl, tc, te, tv, pl, ax_p(a), M.dneg(ax_n(a)), M.ext0())
      Bool.pick(List<&2, Cf>, coax(M.pl_dir(d, pl), ow, a), Cf{True{}, F64.abs(k), ow, nm, V.v2_x(x), V.v2_y(x)} <> acc, acc)
    case _: acc

def cfs_go(fs: List<&2, BD.Fn>, fas: List<&2, Ty.Face>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>,
    +pl: M.Pl, +a: Ax, +acc: List<&2, Cf>) -> List<&2, Cf>:
  match fs:
    case []: acc
    case f <> t:
      match fas:
        case []: acc
        case +fa <> u:
          Ty.Fa{g, +sf, +ls, same, slv, sla} = fa
          cfs_go(t, u, tl, tc, te, tv, pl, a, cf_of(sf, BD.fn_name(f), ls, tl, tc, te, tv, pl, a, acc))

type Hf is Data:
  Hf{ r0: F64, dr: F64, dz: F64, p: F64, rh: Bool, nm: String, lo: F64, hi: F64 }

def hf_rh(+u: V.Dir, +v: V.Dir, +ha: V.Dir, +c: F64, +pl: M.Pl) -> Bool:
  F64.is_lt(0.0f64, F64.mul(c, ddot(M.dcross(M.pl_dir(u, pl), M.pl_dir(v, pl)), M.pl_dir(ha, pl))))

def hf_mk(+w: G.Helicoid, +nm: String, +x: V.Vec2, +pl: M.Pl, +a: Ax, +acc: List<&2, Hf>) -> List<&2, Hf>:
  G.Hx{+o, +u, +v, +ha, +c, +r0, z0, +dr, +dz} = w
  Bool.pick(List<&2, Hf>, coax(M.pl_dir(ha, pl), M.pl_pt(o, pl), a),
    Hf{r0, dr, dz, F64.mul(6.283185307179586f64, c), hf_rh(u, v, ha, c, pl), nm, V.v2_x(x), V.v2_y(x)} <> acc, acc)

def hf_of(s: G.GVal, +nm: String, +ls: List<&2, Ty.HLoop>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>,
    +pl: M.Pl, +a: Ax, +acc: List<&2, Hf>) -> List<&2, Hf>:
  match s:
    case G.GV_hx{w}: hf_mk(w, nm, M.lps_ext(ls, tl, tc, te, tv, pl, ax_p(a), M.dneg(ax_n(a)), M.ext0()), pl, a, acc)
    case _: acc

def hfs_go(fs: List<&2, BD.Fn>, fas: List<&2, Ty.Face>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>,
    +pl: M.Pl, +a: Ax, +acc: List<&2, Hf>) -> List<&2, Hf>:
  match fs:
    case []: acc
    case f <> t:
      match fas:
        case []: acc
        case +fa <> u:
          Ty.Fa{g, +sf, +ls, same, slv, sla} = fa
          hfs_go(t, u, tl, tc, te, tv, pl, a, hf_of(sf, BD.fn_name(f), ls, tl, tc, te, tv, pl, a, acc))

def hfs(+b: M.Body, +a: Ax) -> List<&2, Hf>:
  +br = M.bd_brep(b)
  hfs_go(M.bd_fns(b), Ty.brep_fas(br), M.tl_of(br), M.tc_of(br), M.te_of(br), M.tv_of(br), M.bd_pl(b), a, [])

def hf_band_hit(h: Hf, +r: F64) -> Bool:
  Hf{+r0, +dr, dz, p, rh, nm, lo, hi} = h
  Bool.and(F64.is_eq(dr, 0.0f64), near(r0, r))

def hf_band_zz(xs: List<&2, Hf>, done: Bool, +acc: Maybe<&2, Hf>, +r: F64) -> Maybe<&2, Hf>:
  match xs:
    case []: acc
    case +h <> +t:
      match done:
        case True{}: acc
        case False{}:
          +hit = hf_band_hit(h, r)
          hf_band_zz(t, hit, Bool.pick(Maybe<&2, Hf>, hit, Some{h}, acc), r)

def hf_band(xs: List<&2, Hf>, +r: F64) -> Maybe<&2, Hf>:
  hf_band_zz(xs, False{}, None{}, r)

def hf_some(m: Maybe<&2, Hf>) -> Bool:
  match m:
    case None{}: False{}
    case Some{c}: True{}

def hf_get(m: Maybe<&2, Hf>) -> Hf:
  match m:
    case None{}: Hf{F64.nan(), F64.nan(), F64.nan(), F64.nan(), False{}, "", F64.nan(), F64.nan()}
    case Some{c}: c

def hf_r(+h: Hf) -> F64:
  Hf{+r0, dr, dz, p, rh, nm, lo, hi} = h
  r0

def hf_nm(+h: Hf) -> String:
  Hf{r0, dr, dz, p, rh, +nm, lo, hi} = h
  nm

def hf_lo(+h: Hf) -> F64:
  Hf{r0, dr, dz, p, rh, nm, +lo, hi} = h
  lo

def hf_hi(+h: Hf) -> F64:
  Hf{r0, dr, dz, p, rh, nm, lo, +hi} = h
  hi

def hf_is(+mode: U64, +h: Hf, +pp: F64) -> Bool:
  Hf{r0, +dr, +dz, +p, +rh, nm, lo, hi} = h
  Bool.pick(Bool, U64.is_eq(mode, 0u64), True{}, Bool.pick(Bool, U64.is_eq(mode, 1u64), Bool.and(near(p, pp), rh),
    Bool.and(Bool.not(F64.is_eq(dr, 0.0f64)), near(M.hx_deg(dr, dz), 30.0f64))))

def hf_n(xs: List<&2, Hf>, +pp: F64, +mode: U64) -> Nat:
  match xs:
    case []: 0n
    case +h <> +t: Nat.add(Bool.pick(Nat, hf_is(mode, h, pp), 1n, 0n), hf_n(t, pp, mode))

def cfs(+b: M.Body, +a: Ax) -> List<&2, Cf>:
  +br = M.bd_brep(b)
  cfs_go(M.bd_fns(b), Ty.brep_fas(br), M.tl_of(br), M.tc_of(br), M.te_of(br), M.tv_of(br), M.bd_pl(b), a, [])

def cf_find_hit(h: Cf, +cone: Bool, +r: F64) -> Bool:
  Cf{+c, +rr, o, nm, lo, hi} = h
  Bool.and(Bool.not(Bool.xor(c, cone)), near(rr, r))

def cf_find_zz(xs: List<&2, Cf>, done: Bool, +acc: Maybe<&2, Cf>, +cone: Bool, +r: F64) -> Maybe<&2, Cf>:
  match xs:
    case []: acc
    case +h <> +t:
      match done:
        case True{}: acc
        case False{}:
          +hit = cf_find_hit(h, cone, r)
          cf_find_zz(t, hit, Bool.pick(Maybe<&2, Cf>, hit, Some{h}, acc), cone, r)

def cf_find(xs: List<&2, Cf>, +cone: Bool, +r: F64) -> Maybe<&2, Cf>:
  cf_find_zz(xs, False{}, None{}, cone, r)

def cf_span(xs: List<&2, Cf>, +r: F64, +acc: V.Vec2) -> V.Vec2:
  match xs:
    case []: acc
    case +h <> +t:
      Cf{+c, +rr, o, nm, +lo, +hi} = h
      cf_span(t, r, Bool.pick(V.Vec2, Bool.and(Bool.not(c), near(rr, r)), M.v2_add(M.v2_add(acc, lo), hi), acc))

def cf_some(m: Maybe<&2, Cf>) -> Bool:
  match m:
    case None{}: False{}
    case Some{c}: True{}

def cf_get(m: Maybe<&2, Cf>) -> Cf:
  match m:
    case None{}: Cf{False{}, F64.nan(), V.Pt{0.0f64, 0.0f64, 0.0f64}, "", F64.nan(), F64.nan()}
    case Some{c}: c

def cf_nm(+c: Cf) -> String:
  Cf{cone, r, o, +nm, lo, hi} = c
  nm

def cf_lo(+c: Cf) -> F64:
  Cf{cone, r, o, nm, +lo, hi} = c
  lo

def cf_hi(+c: Cf) -> F64:
  Cf{cone, r, o, nm, lo, +hi} = c
  hi

def cf_o(+c: Cf) -> V.Point:
  Cf{cone, r, +o, nm, lo, hi} = c
  o

def pf_of(s: G.GVal, +ls: List<&2, Ty.HLoop>, +pl: M.Pl, +acc: List<&2, Pf>) -> List<&2, Pf>:
  match s:
    case G.GV_pl{w}:
      G.Pl{+o, +u, +v} = w
      Pf{M.pl_pt(o, pl), M.pl_dir(M.dcross(u, v), pl), ls} <> acc
    case _: acc

def pfs_go(fas: List<&2, Ty.Face>, +pl: M.Pl, +acc: List<&2, Pf>) -> List<&2, Pf>:
  match fas:
    case []: acc
    case +fa <> u:
      Ty.Fa{g, +sf, +ls, same, slv, sla} = fa
      pfs_go(u, pl, pf_of(sf, ls, pl, acc))

def pf_find_hit(h: Pf, +p: V.Point, +d: V.Dir, +off: F64) -> Bool:
  Pf{+o, +n, ls} = h
  Bool.and(par(n, d), near(ddot(dsub(o, p), d), off))

def pf_find_zz(xs: List<&2, Pf>, done: Bool, +acc: Maybe<&2, Pf>, +p: V.Point, +d: V.Dir, +off: F64) -> Maybe<&2, Pf>:
  match xs:
    case []: acc
    case +h <> +t:
      match done:
        case True{}: acc
        case False{}:
          +hit = pf_find_hit(h, p, d, off)
          pf_find_zz(t, hit, Bool.pick(Maybe<&2, Pf>, hit, Some{h}, acc), p, d, off)

def pf_find(xs: List<&2, Pf>, +p: V.Point, +d: V.Dir, +off: F64) -> Maybe<&2, Pf>:
  pf_find_zz(xs, False{}, None{}, p, d, off)

def pf_some(m: Maybe<&2, Pf>) -> Bool:
  match m:
    case None{}: False{}
    case Some{c}: True{}

def pf_ls(m: Maybe<&2, Pf>) -> List<&2, Ty.HLoop>:
  match m:
    case None{}: []
    case Some{c}:
      Pf{o, n, +ls} = c
      ls

def pang(+x: F64, +y: F64) -> F64:
  +s = F64.add(F64.abs(x), F64.abs(y))
  Bool.pick(F64, F64.is_le(0.0f64, y),
    Bool.pick(F64, F64.is_le(0.0f64, x), F64.div(y, s), F64.sub(1.0f64, F64.div(x, s))),
    Bool.pick(F64, F64.is_lt(x, 0.0f64), F64.sub(2.0f64, F64.div(y, s)), F64.add(3.0f64, F64.div(x, s))))

def m4(+x: F64) -> F64:
  Bool.pick(F64, F64.is_lt(x, 0.0f64), F64.add(x, 4.0f64), x)

def arc_len(+a0: F64, +am: F64, +a1: F64, +closed: Bool) -> F64:
  +l = m4(F64.sub(a1, a0))
  Bool.pick(F64, closed, 4.0f64, Bool.pick(F64, F64.is_le(m4(F64.sub(am, a0)), l), l, F64.sub(4.0f64, l)))

def e1_of(+n: V.Dir) -> V.Dir:
  Bool.pick(V.Dir, F64.is_lt(F64.abs(V.dr_x(n)), 0.9f64), M.dcross(n, V.Dr{1.0f64, 0.0f64, 0.0f64}), M.dcross(n, V.Dr{0.0f64, 1.0f64, 0.0f64}))

def on_circ(+a: Ax, +q: V.Point, +re: F64) -> Bool:
  +v = dsub(q, ax_p(a))
  +h = ddot(v, ax_n(a))
  +rho = dlen(dmn(v, dsc(ax_n(a), h)))
  Bool.and(F64.is_le(F64.abs(h), tol(re)), near(rho, re))

def q_ang(+a: Ax, +q: V.Point) -> F64:
  +v = dsub(q, ax_p(a))
  +e1 = e1_of(ax_n(a))
  pang(ddot(v, e1), ddot(v, M.dcross(ax_n(a), e1)))

def gpt(r: G.GRes) -> Maybe<&2, V.Point>:
  match r:
    case G.Gok{v}:
      match v:
        case G.GV_p{p}: Some{p}
        case _: None{}
    case G.Gerr{k}: None{}

def ed_mid(+k: Ty.EdgeKind) -> Maybe<&2, V.Point>:
  +d = Ty.ekind_dom(k)
  gpt(B4.curve_at(Ty.ekind_curve(k), F64.mul(0.5f64, F64.add(G.dom_lo(d), G.dom_hi(d))), 64n))

def mid_cov(m: Maybe<&2, V.Point>, +a: Ax, +p0: V.Point, +p1: V.Point, +closed: Bool, +pl: M.Pl, +re: F64) -> F64:
  match m:
    case None{}: 0.0f64
    case Some{+q}:
      +qm = M.pl_pt(q, pl)
      Bool.pick(F64, Bool.and(on_circ(a, p0, re), Bool.and(on_circ(a, p1, re), on_circ(a, qm, re))),
        arc_len(q_ang(a, p0), q_ang(a, qm), q_ang(a, p1), closed), 0.0f64)

def cov_go(es: List<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>, +pl: M.Pl, +a: Ax, +re: F64, +acc: F64) -> F64:
  match es:
    case []: acc
    case +ed <> +t:
      Ty.Ed{g, +v0, +v1, +k} = ed
      +p0 = M.vpt(tv, v0, pl)
      +p1 = M.vpt(tv, v1, pl)
      +c = Bool.pick(F64, Bool.and(on_circ(a, p0, re), on_circ(a, p1, re)),
        mid_cov(ed_mid(k), a, p0, p1, Nat.is_eq(Ty.hv_idx(v0), Ty.hv_idx(v1)), pl, re), 0.0f64)
      cov_go(t, tv, pl, a, re, F64.add(acc, c))

def opens(+b: M.Body, +a: Ax, +re: F64) -> Bool:
  +br = M.bd_brep(b)
  F64.is_le(F64.sub(4.0f64, 1.0e-9f64), cov_go(Ty.brep_es(br), M.tv_of(br), M.bd_pl(b), a, re, 0.0f64))

def iv_s(+x: F64) -> String:
  "[" ++ S.f_show(x) ++ ", " ++ S.f_show(x) ++ "]"

def n_s(+x: F64) -> String:
  S.f_show(r6(x))

def pt_s(+p: V.Point) -> String:
  "(" ++ S.f_show(F64.add(V.pt_x(p), 0.0f64)) ++ "," ++ S.f_show(F64.add(V.pt_y(p), 0.0f64)) ++ "," ++ S.f_show(F64.add(V.pt_z(p), 0.0f64)) ++ ")"

def dir_s(+d: V.Dir) -> String:
  "(" ++ S.f_show(F64.add(V.dr_x(d), 0.0f64)) ++ "," ++ S.f_show(F64.add(V.dr_y(d), 0.0f64)) ++ "," ++ S.f_show(F64.add(V.dr_z(d), 0.0f64)) ++ ")"

def found_s(+m: Maybe<&2, Cf>, +r: F64, +what: String) -> String:
  Bool.pick(String, cf_some(m), " " ++ what ++ "=" ++ iv_s(F64.mul(2.0f64, r)), " " ++ what ++ "=missing")

def bore_vr(+cs: List<&2, Cf>, +b: M.Body, +a: Ax, +rb: F64, +re: F64) -> Vr:
  +m = cf_find(cs, False{}, rb)
  +op = opens(b, a, re)
  Vr{Bool.and(cf_some(m), op), found_s(m, rb, "bore") ++ " want=" ++ S.f_show(F64.mul(2.0f64, rb)) ++ Bool.pick(String, op, " opens=full-circle", " opens=not-a-full-circle")}

def vr_ok(+v: Vr) -> Bool:
  Vr{+o, s} = v
  o

def vr_s(+v: Vr) -> String:
  Vr{o, +s} = v
  s

def vr_and(+a: Vr, +b: Vr) -> Vr:
  Vr{Bool.and(vr_ok(a), vr_ok(b)), vr_s(a) ++ vr_s(b)}

def bg_cyl(+cs: List<&2, Cf>, +r: F64, +nm: String) -> Vr:
  +m = cf_find(cs, False{}, r)
  Vr{cf_some(m), " " ++ nm ++ "=" ++ S.f_show(F64.mul(2.0f64, r)) ++
    Bool.pick(String, cf_some(m), " found length=" ++ n_s(F64.abs(F64.sub(cf_hi(cf_get(m)), cf_lo(cf_get(m))))), " missing")}

def bg_ring(+b: M.Body, +a: Ax, +r0: F64, +r1: F64, +n0: String, +n1: String) -> Vr:
  +cs = cfs(b, a)
  vr_and(bg_cyl(cs, r0, n0), bg_cyl(cs, r1, n1))

def bg_bvol(+g: String) -> F64:
  +r = M.bg_h(g, 4n)
  F64.mul(M.bg_v(g, 3n), F64.mul(F64.div(4.0f64, 3.0f64), F64.mul(3.141592653589793f64, F64.mul(r, F64.mul(r, r)))))

def bg_balls_vr(+m: M.Ms, +g: String) -> Vr:
  +vi = M.ms_vol(m)
  +v = bg_bvol(g)
  +ns = M.ms_ns(m)
  Vr{Bool.and(Nat.is_eq(ns, M.bg_n(g)), Bool.and(F64.is_le(I.i_lo(vi), F64.add(v, tol(v))), F64.is_le(F64.sub(v, tol(v)), I.i_hi(vi)))),
    " balls=" ++ Nat.show(ns) ++ " want=" ++ Nat.show(M.bg_n(g)) ++ " Dw=" ++ S.f_show(M.bg_v(g, 4n)) ++ " pitch-d=" ++ S.f_show(M.bg_v(g, 5n)) ++
    " volume=[" ++ S.f_show(I.i_lo(vi)) ++ ", " ++ S.f_show(I.i_hi(vi)) ++ "] want=" ++ S.f_show(v)}

def bg_note(+g: String, +p: String) -> String:
  Bool.pick(String, String.eq(p, "cage"), " (crown cage at design proportions of Dw; the catalog cage is not dimensioned by the maker)",
    Bool.pick(String, String.eq(p, "balls"), " (balls at the mean CN radial clearance " ++ S.f_show(F64.mul(1000.0f64, M.bg_cl(g))) ++ " um)",
      " (groove radius " ++ S.f_show(M.bg_rg(g)) ++ " = conformity " ++ S.f_show(M.bg_v(g, 8n)) ++ " x Dw, assumed; corner radius " ++ S.f_show(M.bg_v(g, 11n)) ++ ")"))

def gr_vr(+b: M.Body, +a: Ax, +g: GR.Gp, +nf: F64, +dev: F64, +bore: F64) -> Vr:
  +cs = cfs(b, a)
  +cyl = vr_and(bg_cyl(cs, GR.gp_ra(g), "tip-d"), vr_and(bg_cyl(cs, GR.gp_rf(g), "root-d"), bg_cyl(cs, bore, "bore-d")))
  Vr{Bool.and(vr_ok(cyl), F64.is_le(dev, 1.0e-3f64)),
    ": m=" ++ S.f_show(GR.gp_m(g)) ++ " z=" ++ S.f_show(GR.gp_z(g)) ++ " alpha=20 deg, ISO 53 basic rack profile A (ha=1 m, hf=1.25 m, rho_f=0.38 m; rho_f used " ++ n_s(GR.gp_rho(g)) ++
    ") d=" ++ n_s(F64.mul(GR.gp_m(g), GR.gp_z(g))) ++ " db=" ++ n_s(F64.mul(2.0f64, GR.gp_rb(g))) ++ " da=" ++ n_s(F64.mul(2.0f64, GR.gp_ra(g))) ++ " df=" ++ n_s(F64.mul(2.0f64, GR.gp_rf(g))) ++
    " s=" ++ n_s(F64.sub(F64.mul(1.5707963267948966f64, GR.gp_m(g)), GR.gp_ds(g))) ++ " (thickness reduction " ++ n_s(GR.gp_ds(g)) ++ ") pb=" ++ n_s(F64.mul(F64.mul(3.141592653589793f64, GR.gp_m(g)), F64.mul(GR.gp_rb(g), F64.div(2.0f64, F64.mul(GR.gp_m(g), GR.gp_z(g)))))) ++
    " | involute flanks as " ++ S.f_show(nf) ++ " circular arcs each, certified deviation from the true involute <= " ++ n_s(F64.mul(1000.0f64, dev)) ++ " um (limit 1 um) |" ++ vr_s(cyl) ++
    " | " ++ GR.root_s(g)}

def v_gear(+b: M.Body, +a: Ax, +gv: List<&2, F64>) -> Vr:
  +g = GR.gp_of(SD.fv_go(gv, 0n), SD.fv_go(gv, 1n), SD.fv_go(gv, 2n))
  +nd = GR.nf_dev(g)
  gr_vr(b, a, g, GR.nd_nf(nd), GR.nd_dev(nd), SD.fv_go(gv, 3n))

def v_bearing(+b: M.Body, +a: Ax, +g: String, +p: String) -> Vr:
  +v = Bool.pick(Vr, String.eq(p, "inner"), bg_ring(b, a, M.bg_h(g, 0n), M.bg_h(g, 6n), "bore-d", "land-d"),
    Bool.pick(Vr, String.eq(p, "outer"), bg_ring(b, a, M.bg_h(g, 1n), M.bg_h(g, 7n), "outside-d", "land-d"),
      Bool.pick(Vr, String.eq(p, "balls"), bg_balls_vr(M.body_ms(b), g),
        bg_ring(b, a, F64.add(M.bg_h(g, 6n), F64.mul(0.1f64, M.bg_v(g, 4n))), F64.sub(M.bg_h(g, 7n), F64.mul(0.1f64, M.bg_v(g, 4n))), "cage-inner-d", "cage-outer-d"))))
  Vr{vr_ok(v), ": d=" ++ S.f_show(M.bg_v(g, 0n)) ++ " D=" ++ S.f_show(M.bg_v(g, 1n)) ++ " B=" ++ S.f_show(M.bg_v(g, 2n)) ++ vr_s(v) ++ bg_note(g, p) ++
    " C=" ++ S.f_show(M.bg_v(g, 9n)) ++ " kN C0=" ++ S.f_show(M.bg_v(g, 10n)) ++ " kN | data: " ++ SD.brg_cite(g) ++ "; " ++ SD.cite("radial_clearance")}

def v_clear(+cs: List<&2, Cf>, +b: M.Body, +a: Ax, +rb: F64, +cls: String) -> Vr:
  vr_and(bore_vr(cs, b, a, rb, rb), Vr{True{}, " (ISO 273 " ++ M.hs_series(cls) ++ ")"})

def v_cbore(+cs: List<&2, Cf>, +b: M.Body, +a: Ax, +rb: F64, +sz: String) -> Vr:
  +f = SD.fa(sz)
  +cd = SD.fv(f, 8n)
  +ct = SD.fv(f, 9n)
  +dk = SD.fv(f, 6n)
  +kk = SD.fv(f, 7n)
  +m = cf_find(cs, False{}, F64.mul(0.5f64, cd))
  +dep = cf_hi(cf_get(m))
  +fit = Bool.and(F64.is_le(dk, cd), F64.is_le(kk, dep))
  vr_and(bore_vr(cs, b, a, rb, F64.mul(0.5f64, cd)),
    Vr{Bool.and(Bool.and(cf_some(m), near(dep, ct)), fit),
      found_s(m, F64.mul(0.5f64, cd), "counterbore") ++ " depth=" ++ n_s(dep) ++ " want=" ++ S.f_show(cd) ++ "x" ++ S.f_show(ct) ++
      " (DIN 974-1) head ISO 4762 dk=" ++ S.f_show(dk) ++ " k=" ++ S.f_show(kk) ++ " radial-clearance=" ++ n_s(F64.mul(0.5f64, F64.sub(cd, dk))) ++
      " below-face=" ++ n_s(F64.sub(dep, kk))})

def v_csk(+cs: List<&2, Cf>, +b: M.Body, +a: Ax, +rb: F64, +sz: String) -> Vr:
  +f = SD.fa(sz)
  +d2 = SD.fv(f, 12n)
  +dk = SD.fv(f, 10n)
  +m = cf_find(cs, True{}, 1.0f64)
  +df = F64.mul(2.0f64, F64.abs(depth(a, cf_o(cf_get(m)))))
  vr_and(bore_vr(cs, b, a, rb, F64.mul(0.5f64, d2)),
    Vr{Bool.and(Bool.and(cf_some(m), near(df, d2)), F64.is_le(dk, df)),
      Bool.pick(String, cf_some(m), " cone=90deg face-diameter=" ++ n_s(df), " cone=missing") ++ " want=" ++ S.f_show(d2) ++
      " (DIN 74 F) head ISO 10642 dk=" ++ S.f_show(dk) ++ " below-face=" ++ n_s(F64.mul(0.5f64, F64.sub(df, dk)))})

def win_of(+sz: String, +cls: String) -> V.Vec2:
  +ds = KT.desig(sz)
  KT.win(KT.cls_code(cls), ds, KT.pr_or(KT.pr_find(KT.pitches(), KT.ds_p(ds))))

def v_win(+sz: String, +cls: String, +rb: F64) -> Vr:
  +c = M.hs_cls(cls)
  +w = win_of(sz, c)
  +dm = F64.mul(2.0f64, rb)
  +inw = Bool.and(F64.is_le(F64.sub(V.v2_x(w), 1.0e-9f64), dm), F64.is_le(dm, F64.add(V.v2_y(w), 1.0e-9f64)))
  Vr{inw, " tap-drill=" ++ S.f_show(dm) ++ " (ISO 2306) minor-window=[" ++ S.f_show(KT.r3(V.v2_x(w))) ++ ", " ++ S.f_show(KT.r3(V.v2_y(w))) ++
    "] (ISO 965-1 " ++ c ++ ") thread " ++ KT.ds_name(KT.desig(sz)) ++ " " ++ c}

def v_tap(+cs: List<&2, Cf>, +b: M.Body, +a: Ax, +rb: F64, +sz: String, +cls: String) -> Vr:
  vr_and(bore_vr(cs, b, a, rb, rb), v_win(sz, cls, rb))

def hf_d(+m: Maybe<&2, Hf>) -> String:
  Bool.pick(String, hf_some(m), n_s(F64.mul(2.0f64, hf_r(hf_get(m)))), "missing")

def vr_mod(+hs: List<&2, Hf>, +pp: F64, +cr: Maybe<&2, Hf>, +ro: Maybe<&2, Hf>, +w: Vr) -> Vr:
  +n = hf_n(hs, pp, 0u64)
  +ok = Bool.and(Bool.and(hf_some(cr), hf_some(ro)), Bool.and(Nat.is_eq(n, 4n), Bool.and(Nat.is_eq(hf_n(hs, pp, 1u64), 4n), Nat.is_eq(hf_n(hs, pp, 2u64), 2n))))
  vr_and(Vr{ok, " modelled helicoids=" ++ Nat.show(n) ++ " crest-d=" ++ hf_d(cr) ++ " root-d=" ++ hf_d(ro) ++ " flanks-at-30deg=" ++ Nat.show(hf_n(hs, pp, 2u64)) ++
    " pitch-and-right-hand=" ++ Nat.show(hf_n(hs, pp, 1u64)) ++ " want pitch=" ++ S.f_show(pp) ++ " (ISO 68-1)"}, w)

def xcls(+c: String) -> String:
  Bool.pick(String, String.is_empty(c), "6g", c)

def v_winx(+sz: String, +cls: String, +rc: F64) -> Vr:
  +c = xcls(cls)
  +w = win_of(sz, c)
  +dm = F64.mul(2.0f64, rc)
  Vr{Bool.and(F64.is_le(F64.sub(V.v2_x(w), 1.0e-9f64), dm), F64.is_le(dm, F64.add(V.v2_y(w), 1.0e-9f64))),
    " crest-d=" ++ S.f_show(r6(dm)) ++ " major-window=[" ++ S.f_show(KT.r3(V.v2_x(w))) ++ ", " ++ S.f_show(KT.r3(V.v2_y(w))) ++ "] (ISO 965-1 " ++ c ++ ") thread " ++
      KT.ds_name(KT.desig(sz)) ++ " " ++ c}

def xroot(+sz: String) -> F64:
  +f = SD.fa(sz)
  F64.sub(F64.mul(0.5f64, SD.fv(f, 0n)), F64.mul(0.5f64, F64.mul(1.0825317547305483f64, SD.fv(f, 1n))))

def v_modx(+hs: List<&2, Hf>, +rc: F64, +sz: String, +cls: String) -> Vr:
  vr_mod(hs, SD.fv(SD.fa(sz), 1n), hf_band(hs, rc), hf_band(hs, xroot(sz)), v_winx(sz, cls, rc))

def v_mod(+hs: List<&2, Hf>, +rb: F64, +sz: String, +cls: String) -> Vr:
  +f = SD.fa(sz)
  vr_mod(hs, SD.fv(f, 1n), hf_band(hs, rb), hf_band(hs, F64.mul(0.5f64, SD.fv(f, 0n))), v_win(sz, cls, rb))

def v_ring(+b: M.Body, +a: Ax, +std: String, +g: List<&2, F64>) -> Vr:
  +z = SD.fv_go(g, 0n)
  +d1 = SD.fv_go(g, 1n)
  +d2 = SD.fv_go(g, 2n)
  +m = SD.fv_go(g, 3n)
  +nmin = SD.fv_go(g, 4n)
  +cs = cfs(b, Ax{ax_p(a), M.dneg(ax_n(a))})
  +f = cf_find(cs, False{}, F64.mul(0.5f64, d2))
  +lo = cf_lo(cf_get(f))
  +hi = cf_hi(cf_get(f))
  +sp = cf_span(cs, F64.mul(0.5f64, d1), M.ext0())
  +ok = Bool.and(cf_some(f), Bool.and(near(lo, 0.0f64), near(F64.sub(hi, lo), m)))
  Vr{ok, " d1=" ++ S.f_show(SD.fv_go(g, 5n)) ++ " face-d=" ++ n_s(d1) ++ " z=[" ++ S.f_show(z) ++ ", " ++ n_s(F64.add(z, m)) ++ "]:" ++ found_s(f, F64.mul(0.5f64, d2), "groove-diameter") ++
    " width=" ++ n_s(F64.sub(hi, lo)) ++ " want=" ++ S.f_show(d2) ++ "x" ++ S.f_show(m) ++ " margins=" ++ n_s(F64.sub(lo, V.v2_x(sp))) ++ "," ++
    n_s(F64.sub(V.v2_y(sp), hi)) ++ " n-min=" ++ S.f_show(nmin)}

def v_key(+b: M.Body, +a: Ax, +std: String, +g: List<&2, F64>) -> Vr:
  +bw = SD.fv_go(g, 0n)
  +t = SD.fv_go(g, 1n)
  +l = SD.fv_go(g, 2n)
  +sd = {V.Dr{SD.fv_go(g, 3n), SD.fv_go(g, 4n), SD.fv_go(g, 5n)} : V.Dir}
  +d1 = SD.fv_go(g, 6n)
  +sh = String.eq(std, "shaft")
  +p = ax_p(a)
  +w = M.dcross(sd, ax_n(a))
  +br = M.bd_brep(b)
  +ps = pfs_go(Ty.brep_fas(br), M.bd_pl(b), [])
  +want = Bool.pick(F64, sh, F64.sub(F64.mul(0.5f64, d1), t), F64.add(F64.mul(0.5f64, d1), t))
  +bot = pf_find(ps, p, sd, want)
  +w0 = pf_find(ps, p, w, F64.mul(0.5f64, bw))
  +w1 = pf_find(ps, p, w, F64.mul(F64.neg(0.5f64), bw))
  +x = M.lps_ext(pf_ls(bot), M.tl_of(br), M.tc_of(br), M.te_of(br), M.tv_of(br), M.bd_pl(b), p, ax_n(a), M.ext0())
  +len = F64.sub(V.v2_y(x), V.v2_x(x))
  +ok = Bool.and(Bool.and(pf_some(bot), Bool.and(pf_some(w0), pf_some(w1))), Bool.or(Bool.not(sh), Bool.and(near(V.v2_x(x), 0.0f64), near(len, l))))
  Vr{ok, " " ++ std ++ " d1=" ++ S.f_show(M.d_nom(d1)) ++ " face-d=" ++ n_s(d1) ++ " side=" ++ dir_s(sd) ++ ": b=" ++ S.f_show(bw) ++ Bool.pick(String, sh, " t1=", " t2=") ++ S.f_show(t) ++
    Bool.pick(String, pf_some(bot), " bottom-from-axis=" ++ n_s(want), " bottom=missing") ++
    Bool.pick(String, Bool.and(pf_some(w0), pf_some(w1)), " width=" ++ S.f_show(bw), " walls=missing") ++
    Bool.pick(String, sh, " length=" ++ n_s(len) ++ " want=" ++ S.f_show(bw) ++ "x" ++ S.f_show(t) ++ "x" ++ S.f_show(l), "")}

def sk_cnt(xs: List<&2, Pf>, +a: Ax, +h: F64, +acc: Nat) -> Nat:
  match xs:
    case []: acc
    case +x <> t:
      Pf{+o, +n, ls} = x
      sk_cnt(t, a, h, Bool.pick(Nat, Bool.and(near(ddot(n, ax_n(a)), 0.0f64), near(F64.abs(ddot(dsub(o, ax_p(a)), n)), h)), Nat.add(acc, 1n), acc))

def v_sc2(+hd: Maybe<&2, Cf>, +sh: Maybe<&2, Cf>, +pf: List<&2, Pf>, +a: Ax, +d: F64, +l: F64, +dk: F64, +kk: F64, +s: F64, +t: F64, +bb: F64) -> Vr:
  +hh = F64.abs(F64.sub(cf_hi(cf_get(hd)), cf_lo(cf_get(hd))))
  +ns = sk_cnt(pf, a, F64.mul(0.5f64, s), 0n)
  +fl = pf_find(pf, ax_p(a), ax_n(a), F64.sub(F64.add(l, kk), t))
  +part = F64.is_lt(F64.add(bb, 1.0e-9f64), l)
  +shlen = F64.abs(F64.sub(cf_hi(cf_get(sh)), cf_lo(cf_get(sh))))
  +shok = Bool.or(Bool.not(part), Bool.and(cf_some(sh), near(shlen, F64.sub(l, bb))))
  +tl = Bool.pick(F64, part, bb, l)
  Vr{Bool.and(Bool.and(Bool.and(cf_some(hd), near(hh, kk)), Nat.is_eq(ns, 6n)), Bool.and(pf_some(fl), shok)),
    ": dk=" ++ S.f_show(dk) ++ " k=" ++ S.f_show(kk) ++ " s=" ++ S.f_show(s) ++ " t=" ++ S.f_show(t) ++ " head=" ++ Bool.pick(String, cf_some(hd), "found height=" ++ n_s(hh), "missing") ++
    " socket-planes=" ++ Nat.show(ns) ++ " socket-floor=" ++ Bool.pick(String, pf_some(fl), "found", "missing") ++ " thread-length=" ++ S.f_show(tl) ++ " b=" ++ S.f_show(bb) ++
    Bool.pick(String, part, " shank-d=" ++ S.f_show(d) ++ " shank-length=" ++ n_s(shlen), "") ++
    " (ISO 4762, modelled at dk max and k max)"}

def pf_sf(+s: KS.SF, +ls: List<&2, Ty.HLoop>, +pl: M.Pl, +acc: List<&2, Pf>) -> List<&2, Pf>:
  Bool.pick(List<&2, Pf>, U64.is_eq(KS.sf_kind(s), KS.k_plane()), Pf{M.pl_pt(KS.sf_o(s), pl), M.pl_dir(KS.sf_a(s), pl), ls} <> acc, acc)

def pfa_go(fas: List<&2, Ty.Face>, +pl: M.Pl, +acc: List<&2, Pf>) -> List<&2, Pf>:
  match fas:
    case []: acc
    case +fa <> u:
      Ty.Fa{g, +sf, +ls, same, slv, sla} = fa
      pfa_go(u, pl, pf_sf(KS.sf_of(sf), ls, pl, acc))

def v_screw(+b: M.Body, +a: Ax, +sz: String, +l: F64) -> Vr:
  +f = SD.fa(sz)
  +cs = cfs(b, a)
  +d = SD.fv(f, 0n)
  v_sc2(cf_find(cs, False{}, F64.mul(0.5f64, SD.fv(f, 6n))), cf_find(cs, False{}, F64.mul(0.5f64, d)),
    pfa_go(Ty.brep_fas(M.bd_brep(b)), M.bd_pl(b), []), a, d, l,
    SD.fv(f, 6n), SD.fv(f, 7n), SD.fv(f, 14n), SD.fv(f, 15n), SD.fv(f, 16n))

def pf_hit(+h: Pf, +a: Ax, +f: F64) -> Bool:
  Pf{+o, +n, ls} = h
  Bool.and(near(ddot(n, ax_n(a)), 0.0f64), near(F64.abs(ddot(dsub(o, ax_p(a)), n)), f))

def pf_par_zz(xs: List<&2, Pf>, zz: Bool, +a: Ax, +f: F64) -> Bool:
  match xs:
    case []: zz
    case +h <> +t:
      match zz:
        case True{}: True{}
        case False{}: pf_par_zz(t, pf_hit(h, a, f), a, f)

def v_dbore(+cs: List<&2, Cf>, +b: M.Body, +a: Ax, +rb: F64, +sz: String) -> Vr:
  +d = M.db_d(sz)
  +h = M.db_h(sz)
  +f = F64.sub(rb, h)
  +sf = F64.sub(F64.mul(0.5f64, d), h)
  +lim = KF.shaft_lim("h", 8n, d)
  +lo = F64.min(V.v2_x(lim), V.v2_y(lim))
  +hi = F64.max(V.v2_x(lim), V.v2_y(lim))
  +m = cf_find(cs, False{}, rb)
  +fl = pf_par_zz(pfs_go(Ty.brep_fas(M.bd_brep(b)), M.bd_pl(b), []), False{}, a, f)
  +cd0 = F64.sub(F64.mul(2.0f64, rb), hi)
  +cd1 = F64.sub(F64.mul(2.0f64, rb), lo)
  +cf = F64.sub(f, sf)
  +ok = Bool.and(Bool.and(cf_some(m), fl), Bool.and(F64.is_le(0.0f64, cd0), Bool.and(F64.is_le(0.0f64, cf), F64.is_lt(f, rb))))
  Vr{ok, " shaft MISUMI E-SFHRT" ++ S.f_show(d) ++ " h8 d=[" ++ S.f_show(r6(lo)) ++ ", " ++ S.f_show(r6(hi)) ++ "] FC flat depth H=" ++ S.f_show(h) ++ " (shaft flat " ++ S.f_show(r6(sf)) ++
    " from the axis):" ++ found_s(m, rb, "bore") ++ Bool.pick(String, fl, " flat-from-axis=" ++ S.f_show(r6(f)), " flat=missing") ++ " diametral-clearance=[" ++ S.f_show(r6(cd0)) ++ ", " ++ S.f_show(r6(cd1)) ++
    "] flat-clearance=" ++ S.f_show(r6(cf)) ++ " (no tolerance on H in the catalog: flat checked at nominal)"}

def bos_go(cs: List<&2, Cf>, +r: F64, +acc: F64) -> F64:
  match cs:
    case []: acc
    case +h <> +t:
      Cf{+c, +rr, o, nm, lo, hi} = h
      bos_go(t, r, Bool.pick(F64, Bool.and(Bool.not(c), Bool.and(F64.is_lt(F64.add(r, 1.0e-6f64), rr), F64.is_lt(rr, acc))), rr, acc))

def v_insert(+cs: List<&2, Cf>, +b: M.Body, +a: Ax, +rb: F64, +sz: String) -> Vr:
  +row = M.in_row(sz)
  +od = SD.fv_go(row, 1n)
  +pil = SD.fv_go(row, 2n)
  +pt = SD.fv_go(row, 3n)
  +len = SD.fv_go(row, 4n)
  +m = cf_find(cs, False{}, rb)
  +dep = F64.abs(F64.sub(cf_hi(cf_get(m)), cf_lo(cf_get(m))))
  +bo = bos_go(cs, rb, 1.0e300f64)
  +d = F64.mul(2.0f64, rb)
  +ok = Bool.and(Bool.and(cf_some(m), F64.is_le(F64.sub(pil, 1.0e-9f64), d)), Bool.and(F64.is_le(d, F64.add(F64.add(pil, pt), 1.0e-9f64)), F64.is_le(F64.sub(len, 1.0e-9f64), dep)))
  Vr{ok, found_s(m, rb, "pilot") ++ " want [" ++ S.f_show(pil) ++ ", " ++ S.f_show(F64.add(pil, pt)) ++ "] depth=" ++ S.f_show(r6(dep)) ++ " want >= insert length " ++ S.f_show(len) ++
    " insert-od-max=" ++ S.f_show(od) ++ Bool.pick(String, F64.is_lt(bo, 1.0e299f64), " boss-wall-around-insert=" ++ S.f_show(r6(F64.sub(bo, F64.mul(0.5f64, od)))) ++ " (no wall minimum published: reported)", " boss=none")}

def v_kind(k: U64, +cs: List<&2, Cf>, +b: M.Body, +a: Ax, +rb: F64, +sz: String, +cls: String) -> Vr:
  match k:
    case 7u64: v_insert(cs, b, a, rb, sz)
    case 6u64: v_dbore(cs, b, a, rb, sz)
    case 1u64: v_clear(cs, b, a, rb, cls)
    case 2u64: v_cbore(cs, b, a, rb, sz)
    case 3u64: v_csk(cs, b, a, rb, sz)
    case 5u64: v_mod(hfs(b, a), rb, sz, cls)
    case _: v_tap(cs, b, a, rb, sz, cls)

def ent_tag(+k: U64, +cls: String) -> String:
  Bool.pick(String, U64.is_eq(k, 1u64), M.hs_series(cls), Bool.pick(String, U64.is_eq(k, 7u64), "heat-set", Bool.pick(String, U64.is_eq(k, 6u64), "MISUMI-FC", Bool.pick(String, U64.is_lt(3u64, k), M.hs_cls(cls), "medium"))))

def st_s(+v: Vr) -> String:
  vr_s(v) ++ Bool.pick(String, vr_ok(v), " status=pass\n", " status=fail\n")

def ent_hole(+nd: U64, +i: Nat, +k: U64, +h: M.Hs, +a: Ax, +rb: F64, +b: M.Body) -> Vr:
  M.Hs{kk, +sz, +cls, x, y, r} = h
  +v = v_kind(k, cfs(b, a), b, a, rb, sz, cls)
  Vr{vr_ok(v), "std hole " ++ U64.show(nd) ++ "#" ++ Nat.show(Nat.add(i, 1n)) ++ " " ++ M.hs_kind(k) ++ " " ++ sz ++ " " ++ ent_tag(k, cls) ++
    " at=" ++ pt_s(ax_p(a)) ++ " n=" ++ dir_s(ax_n(a)) ++ ":" ++ st_s(v)}

def ent_go(k: U64, +nd: U64, +i: Nat, +h: M.Hs, +a: Ax, +rb: F64, +std: String, +g: List<&2, F64>, +b: M.Body) -> Vr:
  match k:
    case 10u64:
      +v = v_ring(b, a, std, g)
      Vr{vr_ok(v), "std ring-groove " ++ U64.show(nd) ++ " " ++ M.gv_name(std) ++ vr_s(v) ++ " (" ++ M.gv_name(std) ++ ")" ++ Bool.pick(String, vr_ok(v), " status=pass\n", " status=fail\n")}
    case 12u64:
      M.Hs{kk, +sz, +cls, x, y, r} = h
      +v = v_modx(hfs(b, a), rb, sz, cls)
      Vr{vr_ok(v), "std external-thread " ++ U64.show(nd) ++ " " ++ sz ++ " " ++ xcls(cls) ++ " at=" ++ pt_s(ax_p(a)) ++ " n=" ++ dir_s(ax_n(a)) ++ ":" ++ st_s(v)}
    case 13u64:
      M.Hs{kk, +sz, cls, x, y, r} = h
      +v = v_screw(b, a, sz, rb)
      Vr{vr_ok(v), "std screw " ++ U64.show(nd) ++ " ISO 4762 " ++ sz ++ "x" ++ S.f_show(rb) ++ " at=" ++ pt_s(ax_p(a)) ++ " n=" ++ dir_s(ax_n(a)) ++ st_s(v)}
    case 15u64:
      +v = v_gear(b, a, g)
      Vr{vr_ok(v), "std gear " ++ U64.show(nd) ++ st_s(v)}
    case 14u64:
      M.Hs{kk, +sz, +cls, x, y, r} = h
      +v = v_bearing(b, a, sz, cls)
      Vr{vr_ok(v), "std bearing " ++ U64.show(nd) ++ " " ++ sz ++ " " ++ cls ++ st_s(v)}
    case 11u64:
      +v = v_key(b, a, std, g)
      Vr{vr_ok(v), "std keyway " ++ U64.show(nd) ++ " DIN 6885-1" ++ st_s(v)}
    case _: ent_hole(nd, i, k, h, a, rb, b)

def ent_vr(+en: Ent, +b: M.Body) -> Vr:
  Ent{+nd, +i, +k, +h, +a, +rb, +std, +g} = en
  ent_go(k, nd, i, h, a, rb, std, g, b)

type Tl is Data:
  Tl{ s: String, n: Nat, p: Nat }

def tl_go(es: List<&2, Ent>, +b: M.Body, +acc: Tl) -> Tl:
  match es:
    case []: acc
    case +e <> +t:
      Tl{+s, +n, +p} = acc
      +v = ent_vr(e, b)
      tl_go(t, b, Tl{s ++ vr_s(v), Nat.add(n, 1n), Bool.pick(Nat, vr_ok(v), Nat.add(p, 1n), p)})

def cites() -> String:
  "std data clear: " ++ SD.cite("clear") ++ "\nstd data tap: " ++ SD.cite("tap") ++ "\nstd data shcs: " ++ SD.cite("shcs") ++
    "\nstd data cbore: " ++ SD.cite("cbore") ++ "\nstd data cskh: " ++ SD.cite("cskh") ++ "\nstd data csk: " ++ SD.cite("csk") ++ "\nstd data hex: " ++ SD.cite("hex") ++
    "\nstd data ring_shaft: " ++ SD.cite("ring_shaft") ++ "\nstd data ring_bore: " ++ SD.cite("ring_bore") ++ "\nstd data key: " ++ SD.cite("key") ++ "\nstd data shaft_flat: " ++ SD.cite("shaft_flat") ++ "\nstd data heatset_insert: " ++ SD.cite("heatset_insert") ++ "\n"

def tl_out(+t: Tl, +nd: U64) -> String:
  Tl{+s, +n, +p} = t
  s ++ "std node " ++ U64.show(nd) ++ ": " ++ Nat.show(n) ++ " features, " ++ Nat.show(p) ++ " pass, " ++ Nat.show(Nat.sub(n, p)) ++
    " fail, 0 not-analyzed\n" ++ cites()

def ents_of(+p: M.Part, +n: U64, +cs: List<&2, M.CE>) -> List<&2, Ent>:
  M.Pt{+ps, +ns, ms, ts, pts, asms} = p
  walk(Nat.add(List.length(&2, M.Node, ns), 1n), True{}, ns, n, [], False{}, M.pl_id(), cs, X.env_of(M.pvs_of(ps)))

def node_std(+p: M.Part, +n: U64, +old: List<&2, M.CE>) -> String:
  +cs = M.ev_for(p, [n], old)
  +r = M.ce_r(M.ce_find(cs, n))
  Bool.pick(String, M.nr_ok(r), tl_out(tl_go(ents_of(p, n, cs), M.nr_body(r), Tl{"", 0n, 0n}), n), "error: node failed; nothing checked" ++ M.nr_err_why(r) ++ "\n")

def col_s(+a: SD.Fa, +i: Nat, +nm: String) -> String:
  +v = SD.fv(a, i)
  Bool.pick(String, F64.is_eq(v, v), " " ++ nm ++ "=" ++ S.f_show(v), "")

def rec_s(+m: String) -> String:
  +a = SD.fa(m)
  Bool.pick(String, SD.fa_ok(m),
    "std " ++ m ++ col_s(a, 1n, "pitch") ++ col_s(a, 2n, "clearance-fine") ++ col_s(a, 3n, "clearance-medium") ++ col_s(a, 4n, "clearance-coarse") ++
      col_s(a, 5n, "tap-drill") ++ col_s(a, 6n, "iso4762-dk") ++ col_s(a, 7n, "iso4762-k") ++ col_s(a, 8n, "counterbore-d") ++
      col_s(a, 9n, "counterbore-t") ++ col_s(a, 10n, "iso10642-dk") ++ col_s(a, 11n, "iso10642-k") ++ col_s(a, 12n, "countersink-d") ++
      col_s(a, 13n, "hex-af") ++ "\n" ++ cites(),
    "error invalid-input | std | why: std-size-unknown: " ++ m ++ " | fix: sizes with records: " ++ SD.sizes() ++ "\n")

def std_out(+p: M.Part, +arg: String, +old: List<&2, M.CE>) -> String:
  Bool.pick(String, String.is_empty(arg), "std sizes " ++ SD.sizes() ++ "\nstd ring-groove DIN 471 shaft d1: " ++ SD.row_keys("ring_shaft") ++
      "\nstd ring-groove DIN 472 bore d1: " ++ SD.row_keys("ring_bore") ++ "\nstd keyway DIN 6885-1 shaft d1 over-to: " ++ SD.row_keys("key") ++ "\n" ++ cites(),
    Bool.pick(String, String.starts_with(arg, "M"), rec_s(arg), node_std(p, S.u64_of(S.Sx_a{arg}), old)))

def tap_sem(+nd: U64, +i: Nat, +sz: String, +cls: String, +a: Ax, +rb: F64, +b: M.Body) -> String:
  +m = cf_find(cfs(b, a), False{}, rb)
  +nm = cf_nm(cf_get(m))
  +sp = KT.tg_span(KT.tg_named(b, nm))
  Bool.pick(String, cf_some(m),
    KT.th_line(M.Th{nd, "h" ++ U64.show(nd) ++ "-" ++ Nat.show(Nat.add(i, 1n)), nm, sz, M.hs_cls(cls), V.v2_x(sp), V.v2_y(sp)}, b), "")

def tap_ml(+nd: U64, +i: Nat, +sz: String, +c: String, +rb: F64, +h: Hf, +ok: Bool) -> String:
  +w = win_of(sz, c)
  +lo = hf_lo(h)
  +hi = hf_hi(h)
  "thread h" ++ U64.show(nd) ++ "-" ++ Nat.show(Nat.add(i, 1n)) ++ " " ++ KT.ds_name(KT.desig(sz)) ++ " " ++ c ++ " z=[" ++ n_s(lo) ++ ", " ++ n_s(hi) ++
    "] length=" ++ n_s(F64.sub(hi, lo)) ++ " internal minor=[" ++ S.f_show(KT.r3(V.v2_x(w))) ++ ", " ++ S.f_show(KT.r3(V.v2_y(w))) ++ "] model=" ++
    S.f_show(F64.mul(2.0f64, rb)) ++ " modelled face=" ++ hf_nm(h) ++ Bool.pick(String, ok, " status=certified\n", " status=fail\n")

def tap_mod(+nd: U64, +i: Nat, +sz: String, +cls: String, +rb: F64, +a: Ax, +b: M.Body) -> String:
  +hs = hfs(b, a)
  +cr = hf_band(hs, rb)
  tap_ml(nd, i, sz, M.hs_cls(cls), rb, hf_get(cr), Bool.and(hf_some(cr), vr_ok(v_mod(hs, rb, sz, cls))))

def tap_mlx(+nd: U64, +sz: String, +c: String, +rc: F64, +h: Hf, +ok: Bool) -> String:
  +w = win_of(sz, c)
  +lo = hf_lo(h)
  +hi = hf_hi(h)
  "thread x" ++ U64.show(nd) ++ " " ++ KT.ds_name(KT.desig(sz)) ++ " " ++ c ++ " z=[" ++ n_s(F64.min(lo, hi)) ++ ", " ++ n_s(F64.max(lo, hi)) ++
    "] length=" ++ n_s(F64.abs(F64.sub(hi, lo))) ++ " external major=[" ++ S.f_show(KT.r3(V.v2_x(w))) ++ ", " ++ S.f_show(KT.r3(V.v2_y(w))) ++ "] model=" ++
    S.f_show(r6(F64.mul(2.0f64, rc))) ++ " modelled face=" ++ hf_nm(h) ++ Bool.pick(String, ok, " status=certified\n", " status=fail\n")

def tap_x(+nd: U64, +sz: String, +cls: String, +rc: F64, +a: Ax, +b: M.Body) -> String:
  +hs = hfs(b, a)
  +cr = hf_band(hs, rc)
  tap_mlx(nd, sz, xcls(cls), rc, hf_get(cr), Bool.and(hf_some(cr), vr_ok(v_modx(hs, rc, sz, cls))))

def tap_k(k: U64, +nd: U64, +i: Nat, +sz: String, +cls: String, +a: Ax, +rb: F64, +b: M.Body) -> String:
  match k:
    case 4u64: tap_sem(nd, i, sz, cls, a, rb, b)
    case 5u64: tap_mod(nd, i, sz, cls, rb, a, b)
    case 12u64: tap_x(nd, sz, cls, rb, a, b)
    case _: ""

def tap_line(+en: Ent, +b: M.Body) -> String:
  Ent{+nd, +i, +k, +h, +a, +rb, std, g} = en
  M.Hs{kk, +sz, +cls, x, y, r} = h
  tap_k(k, nd, i, sz, cls, a, rb, b)

def taps_go(es: List<&2, Ent>, +b: M.Body) -> String:
  match es:
    case []: ""
    case +e <> +t: tap_line(e, b) ++ taps_go(t, b)

def taps_s(+p: M.Part, +n: U64, +old: List<&2, M.CE>) -> String:
  +cs = M.ev_for(p, [n], old)
  +r = M.ce_r(M.ce_find(cs, n))
  Bool.pick(String, M.nr_ok(r), taps_go(ents_of(p, n, cs), M.nr_body(r)), "")
