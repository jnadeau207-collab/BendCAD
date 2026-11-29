import Base
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c04/types.bend as Ty
import ../c06/model.bend as M
import ../c06/sx.bend as S
import ../k1/sf.bend as KS
import ./std.bend as SD
import ./kstd.bend as KD

type Tz is Data:
  Tz{ ok: Bool, o: V.Point, a: V.Dir, rr: F64, r: F64 }

type Ho is Data:
  Ho{ rho: F64, r: F64, ang: F64, lo: F64, hi: F64 }

def big() -> F64:
  1.0e300f64

def inch(+x: F64) -> F64:
  F64.mul(x, 25.4f64)

def r4(+x: F64) -> F64:
  F64.div(KS.f_round(F64.mul(x, 10000.0f64)), 10000.0f64)

def n4(+x: F64) -> String:
  S.f_show(r4(x))

def pc(+x: F64) -> String:
  S.f_show(F64.div(KS.f_round(F64.mul(x, 1000.0f64)), 10.0f64)) ++ "%"

def near6(+a: F64, +b: F64) -> Bool:
  F64.is_le(F64.abs(F64.sub(a, b)), F64.mul(1.0e-6f64, F64.add(1.0f64, F64.abs(b))))

def in_tol(+v: F64, +nom: F64, +t: F64) -> Bool:
  F64.is_le(F64.abs(F64.sub(v, nom)), F64.add(t, F64.mul(1.0e-9f64, F64.add(1.0f64, F64.abs(nom)))))

def rng_s(+nom: F64, +t: F64) -> String:
  "[" ++ n4(F64.sub(nom, t)) ++ ", " ++ n4(F64.add(nom, t)) ++ "]"

def unit(+d: V.Dir) -> V.Dir:
  KD.dsc(d, F64.div(1.0f64, KD.dlen(d)))

def to_of(s: G.GVal, +pl: M.Pl, +acc: Tz) -> Tz:
  match s:
    case G.GV_to{w}:
      G.To{+o, +a, +rr, +r} = w
      Tz{True{}, M.pl_pt(o, pl), unit(M.pl_dir(a, pl)), rr, r}
    case _: acc

def tz_go(fas: List<&2, Ty.Face>, +pl: M.Pl, +acc: Tz) -> Tz:
  match fas:
    case []: acc
    case +fa <> +u:
      Ty.Fa{g, +sf, ls, same, slv, sla} = fa
      tz_go(u, pl, to_of(sf, pl, acc))

def tz_of(+b: M.Body) -> Tz:
  tz_go(Ty.brep_fas(M.bd_brep(b)), M.bd_pl(b), Tz{False{}, V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Dr{0.0f64, 0.0f64, 1.0f64}, 0.0f64, 0.0f64})

def tm_of(s: G.GVal, +pl: M.Pl, +a: KD.Ax, +acc: List<&2, F64>) -> List<&2, F64>:
  match s:
    case G.GV_to{w}:
      G.To{+o, +d, +rr, +r} = w
      Bool.pick(List<&2, F64>, KD.coax(M.pl_dir(d, pl), M.pl_pt(o, pl), a), r <> acc, acc)
    case _: acc

def tms_go(fas: List<&2, Ty.Face>, +pl: M.Pl, +a: KD.Ax, +acc: List<&2, F64>) -> List<&2, F64>:
  match fas:
    case []: acc
    case +fa <> +u:
      Ty.Fa{g, +sf, ls, same, slv, sla} = fa
      tms_go(u, pl, a, tm_of(sf, pl, a, acc))

def cnt_near(xs: List<&2, F64>, +v: F64, +acc: Nat) -> Nat:
  match xs:
    case []: acc
    case +h <> +t: cnt_near(t, v, Bool.pick(Nat, near6(h, v), Nat.add(acc, 1n), acc))

def ro_go(cs: List<&2, KD.Cf>, +rr: F64, +acc: F64) -> F64:
  match cs:
    case []: acc
    case +h <> +t:
      KD.Cf{+c, +r, o, nm, lo, hi} = h
      ro_go(t, rr, Bool.pick(F64, Bool.and(Bool.not(c), Bool.and(F64.is_le(rr, r), F64.is_lt(r, acc))), r, acc))

def ri_go(cs: List<&2, KD.Cf>, +rr: F64, +acc: F64) -> F64:
  match cs:
    case []: acc
    case +h <> +t:
      KD.Cf{+c, +r, o, nm, lo, hi} = h
      ri_go(t, rr, Bool.pick(F64, Bool.and(Bool.not(c), Bool.and(F64.is_le(r, rr), F64.is_lt(acc, r))), r, acc))

def rmax_go(cs: List<&2, KD.Cf>, +acc: F64) -> F64:
  match cs:
    case []: acc
    case +h <> +t:
      KD.Cf{+c, +r, o, nm, lo, hi} = h
      rmax_go(t, Bool.pick(F64, Bool.and(Bool.not(c), F64.is_lt(acc, r)), r, acc))

def near_go(ps: List<&2, KD.Pf>, +p: V.Point, +n: V.Dir, +v: F64, +best: F64) -> F64:
  match ps:
    case []: best
    case +h <> +t:
      KD.Pf{+o, +m, ls} = h
      +s = F64.neg(KD.ddot(KD.dsub(o, p), n))
      +take = Bool.and(KD.par(m, n), F64.is_lt(F64.abs(F64.sub(s, v)), F64.abs(F64.sub(best, v))))
      near_go(t, p, n, v, Bool.pick(F64, take, s, best))

def fv(+r: List<&2, F64>, +i: Nat) -> F64:
  SD.fv_go(r, i)

def series(+dash: F64) -> F64:
  F64.mul(100.0f64, KS.f_round(F64.sub(F64.div(dash, 100.0f64), 0.49f64)))

def cf_ok(+m: Maybe<&2, KD.Cf>) -> Bool:
  KD.cf_some(m)

def seal_go(+tz: Tz, +fb: M.Body, +na: String, +nb: String, +dash: F64, +internal: Bool) -> String:
  Tz{+tok, +o, +n, +rr, +rt} = tz
  +a = {KD.Ax{o, n} : KD.Ax}
  +rec = SD.row("as568_face", dash)
  +gl = SD.row("face_gland", series(dash))
  +cs = inch(fv(rec, 1n))
  +cst = inch(fv(rec, 2n))
  +id = inch(fv(rec, 3n))
  +idt = inch(fv(rec, 4n))
  +dv = inch(fv(rec, 5n))
  +dvt = inch(fv(rec, 6n))
  +ep = inch(fv(rec, 7n))
  +ept = inch(fv(rec, 8n))
  +w = inch(fv(gl, 3n))
  +wt = inch(fv(gl, 4n))
  +h = inch(fv(gl, 5n))
  +ht = inch(fv(gl, 6n))
  +r1 = inch(fv(gl, 7n))
  +r2 = inch(fv(gl, 8n))
  +cs_m = F64.mul(2.0f64, rt)
  +id_m = F64.mul(2.0f64, F64.sub(rr, rt))
  +cfl = KD.cfs(fb, a)
  +ro = ro_go(cfl, rr, big())
  +ri = ri_go(cfl, rr, F64.neg(big()))
  +ow = KD.cf_find(cfl, False{}, ro)
  +ps = KD.pfs_go(Ty.brep_fas(M.bd_brep(fb)), M.bd_pl(fb), [])
  +lo = KD.cf_lo(KD.cf_get(ow))
  +hi = KD.cf_hi(KD.cf_get(ow))
  +z1 = near_go(ps, o, n, lo, big())
  +z2 = near_go(ps, o, n, hi, big())
  +ends = Bool.and(F64.is_le(F64.abs(F64.sub(z1, lo)), F64.add(F64.add(r1, r2), 1.0e-6f64)), F64.is_le(F64.abs(F64.sub(z2, hi)), F64.add(F64.add(r1, r2), 1.0e-6f64)))
  +wm = F64.sub(ro, ri)
  +hm = F64.abs(F64.sub(z2, z1))
  +gd = Bool.pick(F64, internal, F64.mul(2.0f64, ro), F64.mul(2.0f64, ri))
  +gn = Bool.pick(F64, internal, ep, dv)
  +gt = Bool.pick(F64, internal, ept, dvt)
  +tms = tms_go(Ty.brep_fas(M.bd_brep(fb)), M.bd_pl(fb), a, [])
  +n1 = cnt_near(tms, r1, 0n)
  +n2 = cnt_near(tms, r2, 0n)
  +rec_ok = Bool.and(SD.row_ok(rec), SD.row_ok(gl))
  +ring_ok = Bool.and(tok, Bool.and(near6(cs_m, cs), near6(id_m, id)))
  +g_ok = Bool.and(Bool.and(cf_ok(ow), ends), Bool.and(Bool.and(in_tol(wm, w, wt), in_tol(hm, h, ht)), in_tol(gd, gn, gt)))
  +rad_ok = Bool.and(Nat.is_lt(0n, n1), Nat.is_lt(0n, n2))
  +k = F64.sub(1.0f64, F64.div(KS.pi(), 4.0f64))
  +corner = F64.mul(F64.mul(2.0f64, k), F64.mul(r1, r1))
  +area = F64.mul(F64.div(KS.pi(), 4.0f64), F64.mul(cs, cs))
  +amax = F64.mul(F64.div(KS.pi(), 4.0f64), F64.mul(F64.add(cs, cst), F64.add(cs, cst)))
  +amin = F64.mul(F64.div(KS.pi(), 4.0f64), F64.mul(F64.sub(cs, cst), F64.sub(cs, cst)))
  +fill = F64.div(area, F64.sub(F64.mul(wm, hm), corner))
  +fmax = F64.div(amax, F64.sub(F64.mul(F64.sub(wm, wt), F64.sub(hm, ht)), corner))
  +fmin = F64.div(amin, F64.sub(F64.mul(F64.add(wm, wt), F64.add(hm, ht)), corner))
  +sq = F64.div(F64.sub(cs, hm), cs)
  +sqmin = F64.div(F64.sub(F64.sub(cs, cst), F64.add(hm, ht)), F64.sub(cs, cst))
  +sqmax = F64.div(F64.sub(F64.add(cs, cst), F64.sub(hm, ht)), F64.add(cs, cst))
  +seat = Bool.pick(F64, internal, F64.sub(F64.mul(2.0f64, ro), F64.add(id_m, F64.mul(2.0f64, cs_m))), F64.sub(id_m, F64.mul(2.0f64, ri)))
  +ok = Bool.and(Bool.and(rec_ok, ring_ok), g_ok)
  Bool.pick(String, Bool.not(rec_ok), "error invalid-input | seal | why: no AS568 face-seal record for dash " ++ S.f_show(dash) ++ " | fix: seal FLANGE ORING DASH internal|vacuum with an AS568 200-series dash number held: 201 to 284",
    Bool.pick(String, Bool.not(tok), "error invalid-input | seal | why: node " ++ nb ++ " has no torus face | fix: give the O-ring node (a torus)",
      "seal " ++ na ++ " " ++ nb ++ " AS568-" ++ S.f_show(dash) ++ Bool.pick(String, internal, " internal-pressure", " internal-vacuum") ++
        ": o-ring cs=" ++ n4(cs_m) ++ " want " ++ rng_s(cs, cst) ++ " id=" ++ n4(id_m) ++ " want " ++ rng_s(id, idt) ++ Bool.pick(String, ring_ok, " (catalog nominal)", " (not the catalog nominal)") ++
        "; gland width=" ++ n4(wm) ++ " want " ++ rng_s(w, wt) ++ " depth=" ++ n4(hm) ++ " want " ++ rng_s(h, ht) ++ Bool.pick(String, internal, " od=", " id=") ++ n4(gd) ++ " want " ++ rng_s(gn, gt) ++
        Bool.pick(String, ends, "", " groove-ends=not-found") ++
        " corner R1=" ++ n4(r1) ++ " R2=" ++ n4(r2) ++ Bool.pick(String, rad_ok, " modelled", " not modelled (drawing callouts: R1 at the groove bottom, R2 edge break)") ++
        "; squeeze=" ++ pc(sq) ++ " [" ++ pc(sqmin) ++ ", " ++ pc(sqmax) ++ "] gland-fill=" ++ pc(fill) ++ " [" ++ pc(fmin) ++ ", " ++ pc(fmax) ++ "]" ++
        Bool.pick(String, internal, " gland-od-minus-ring-od=", " ring-id-minus-gland-id=") ++ n4(seat) ++
        " method=measured gland against the maker's face-seal default recommendation (Marco; the page publishes no squeeze or fill limits, so squeeze and fill are reported, not judged) " ++
        Bool.pick(String, ok, "status=pass", "status=fail")))

def seal_s(+fr: M.NR, +orr: M.NR, +na: String, +nb: String, +dash: F64, +mode: String) -> String:
  seal_go(tz_of(M.nr_body(orr)), M.nr_body(fr), na, nb, dash, Bool.not(String.eq(mode, "vacuum")))

def ho_of(s: G.GVal, +pl: M.Pl, +p: V.Point, +n: V.Dir, +e1: V.Dir, +e2: V.Dir, +ls: List<&2, Ty.HLoop>, +b: M.Body, +acc: List<&2, Ho>) -> List<&2, Ho>:
  match s:
    case G.GV_cy{w}:
      G.Cy{+o, +d, +r} = w
      +ow = M.pl_pt(o, pl)
      +v = KD.dsub(ow, p)
      +x = KD.ddot(v, e1)
      +y = KD.ddot(v, e2)
      +rho = F64.sqrt(F64.add(F64.mul(x, x), F64.mul(y, y)))
      +br = M.bd_brep(b)
      +ex = M.lps_ext(ls, M.tl_of(br), M.tc_of(br), M.te_of(br), M.tv_of(br), pl, p, n, M.ext0())
      Bool.pick(List<&2, Ho>, Bool.and(KD.par(M.pl_dir(d, pl), n), F64.is_lt(1.0e-6f64, rho)), Ho{rho, r, KS.fatan2(y, x), V.v2_x(ex), V.v2_y(ex)} <> acc, acc)
    case _: acc

def hos_go(fas: List<&2, Ty.Face>, +pl: M.Pl, +p: V.Point, +n: V.Dir, +e1: V.Dir, +e2: V.Dir, +b: M.Body, +acc: List<&2, Ho>) -> List<&2, Ho>:
  match fas:
    case []: acc
    case +fa <> +u:
      Ty.Fa{g, +sf, +ls, same, slv, sla} = fa
      hos_go(u, pl, p, n, e1, e2, b, ho_of(sf, pl, p, n, e1, e2, ls, b, acc))

def ho_ang(+h: Ho) -> F64:
  Ho{rho, r, +ang, lo, hi} = h
  ang

def ang_in_zz(xs: List<&2, F64>, zz: Bool, +a: F64) -> Bool:
  match xs:
    case []: zz
    case +h <> +t:
      match zz:
        case True{}: True{}
        case False{}: ang_in_zz(t, F64.is_le(F64.abs(KS.wrap_to(F64.sub(h, a), F64.neg(KS.pi()))), 1.0e-6f64), a)

def uniq_go(hs: List<&2, Ho>, +acc: List<&2, F64>) -> List<&2, F64>:
  match hs:
    case []: acc
    case +h <> +t:
      +a = ho_ang(h)
      uniq_go(t, Bool.pick(List<&2, F64>, ang_in_zz(acc, False{}, a), acc, a <> acc))

def ho_eq(+h: Ho, +rho: F64, +r: F64, +len: F64) -> Bool:
  Ho{+hr, +hrr, ang, +lo, +hi} = h
  Bool.and(Bool.and(near6(hr, rho), near6(hrr, r)), near6(F64.sub(hi, lo), len))

def ho_same_zz(hs: List<&2, Ho>, zz: Bool, +rho: F64, +r: F64, +len: F64) -> Bool:
  match hs:
    case []: zz
    case +h <> +t:
      match zz:
        case False{}: False{}
        case True{}: ho_same_zz(t, ho_eq(h, rho, r, len), rho, r, len)

def ho_first(hs: List<&2, Ho>) -> Ho:
  match hs:
    case []: Ho{F64.nan(), F64.nan(), 0.0f64, 0.0f64, 0.0f64}
    case +h <> +t: h

def ho_rho(+h: Ho) -> F64:
  Ho{+rho, r, ang, lo, hi} = h
  rho

def ho_r(+h: Ho) -> F64:
  Ho{rho, +r, ang, lo, hi} = h
  r

def ho_lo(+h: Ho) -> F64:
  Ho{rho, r, ang, +lo, hi} = h
  lo

def ho_hi(+h: Ho) -> F64:
  Ho{rho, r, ang, lo, +hi} = h
  hi

def rmin_go(cs: List<&2, KD.Cf>, +acc: F64) -> F64:
  match cs:
    case []: acc
    case +h <> +t:
      KD.Cf{+c, +r, o, nm, lo, hi} = h
      rmin_go(t, Bool.pick(F64, Bool.and(Bool.not(c), F64.is_lt(r, acc)), r, acc))

def chk(+ok: Bool, +nm: String, +got: F64, +want: F64) -> String:
  " " ++ nm ++ "=" ++ n4(got) ++ Bool.pick(String, ok, "", " want " ++ n4(want))

def fl_go(+fb: M.Body, +na: String, +dn: F64) -> String:
  +pl = M.bd_pl(fb)
  +p = M.pl_pt(V.Pt{0.0f64, 0.0f64, 0.0f64}, pl)
  +n = unit(M.pl_dir(V.Dr{0.0f64, 0.0f64, 1.0f64}, pl))
  +e1 = unit(KD.e1_of(n))
  +e2 = unit(KS.cross(n, e1))
  +a = {KD.Ax{p, n} : KD.Ax}
  +rec = SD.row("en1092_01_pn16", dn)
  +cfl = KD.cfs(fb, a)
  +rmax = rmax_go(cfl, 0.0f64)
  +rmin = rmin_go(cfl, big())
  +oc = KD.cf_get(KD.cf_find(cfl, False{}, rmax))
  +thk = F64.abs(F64.sub(KD.cf_hi(oc), KD.cf_lo(oc)))
  +hs = hos_go(Ty.brep_fas(M.bd_brep(fb)), pl, p, n, e1, e2, fb, [])
  +h0 = ho_first(hs)
  +rho0 = ho_rho(h0)
  +rh0 = ho_r(h0)
  +lo0 = ho_lo(h0)
  +hi0 = ho_hi(h0)
  +nh = List.length(&2, F64, uniq_go(hs, []))
  +same = ho_same_zz(hs, True{}, rho0, rh0, F64.sub(hi0, lo0))
  +d_ok = near6(F64.mul(2.0f64, rmax), fv(rec, 4n))
  +b_ok = near6(F64.mul(2.0f64, rmin), fv(rec, 2n))
  +t_ok = near6(thk, fv(rec, 5n))
  +k_ok = near6(F64.mul(2.0f64, rho0), fv(rec, 3n))
  +h_ok = near6(F64.mul(2.0f64, rh0), fv(rec, 6n))
  +n_ok = near6(U64.to_f64(U64.from_nat(nh)), fv(rec, 8n))
  +thru = near6(F64.sub(hi0, lo0), thk)
  +ok = Bool.and(Bool.and(Bool.and(d_ok, b_ok), Bool.and(t_ok, k_ok)), Bool.and(Bool.and(h_ok, n_ok), Bool.and(same, thru)))
  Bool.pick(String, Bool.not(SD.row_ok(rec)), "error invalid-input | flange | why: no EN 1092-1 type 01 PN 16 record for DN " ++ S.f_show(dn) ++ " | fix: flange NODE DN with DN 10 to 1000",
    "flange " ++ na ++ " EN 1092-1 type 01 PN 16 DN " ++ S.f_show(dn) ++ " for pipe " ++ n4(fv(rec, 1n)) ++ ":" ++
      chk(d_ok, "D", F64.mul(2.0f64, rmax), fv(rec, 4n)) ++ chk(b_ok, "bore", F64.mul(2.0f64, rmin), fv(rec, 2n)) ++ chk(t_ok, "thickness", thk, fv(rec, 5n)) ++
      chk(k_ok, "K", F64.mul(2.0f64, rho0), fv(rec, 3n)) ++ chk(h_ok, "bolt-hole", F64.mul(2.0f64, rh0), fv(rec, 6n)) ++ " holes=" ++ Nat.show(nh) ++
      Bool.pick(String, n_ok, "", " want " ++ S.f_show(fv(rec, 8n))) ++ " for M" ++ S.f_show(fv(rec, 7n)) ++ Bool.pick(String, Bool.and(same, thru), " (all equal, through)", " (holes differ or are not through)") ++
      " checked at nominal; the EN 1092-1 tolerances are not held " ++ Bool.pick(String, ok, "status=pass", "status=fail"))

def flange_s(+fr: M.NR, +na: String, +dn: F64) -> String:
  fl_go(M.nr_body(fr), na, dn)
