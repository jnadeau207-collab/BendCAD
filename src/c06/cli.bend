import Base
import ../c00/types.bend as T
import ../c03/types.bend as G
import ../c01/types.bend as V
import ../base/par.bend as B
import ../c04/types.bend as Ty
import ./iv.bend as I
import ./xp.bend as X
import ./build.bend as BD
import ./model.bend as M
import ./sketch.bend as SK2
import ../c09/edge.bend as ED
import ./sx.bend as S
import ../c16/sheet.bend as SH
import ../c16/gsheet.bend as GSH
import ./unfold.bend as UFD
import ../c16/surf.bend as SU
import ../c16/blade.bend as BA
import ./tess.bend as TS
import ../c10/mesh.bend as M10
import ./zone.bend as Z
import ../c07/gsx.bend as GQ
import ../c08/bool.bend as BO
import ../c11/qdist.bend as QD
import ../c11/qmass.bend as QM
import ../c11/qsect.bend as QN
import ../c11/qinterf.bend as QI
import ../k2/kgap.bend as KG
import ../c12/blob.bend as BL
import ../c12/stepw.bend as SW
import ../c12/stepr.bend as SR
import ../c12/norm.bend as SN
import ../c12/heal.bend as HL
import ../c08/bool.bend as B8
import ../c12/mesh.bend as MO
import ../c14/asm.bend as AS
import ../c15/pmi.bend as PM
import ../k2/mat.bend as KM
import ../k3/mom.bend as K3M
import ../k3/beam.bend as K3B
import ../k3/solve.bend as K3S
import ../k3/mach.bend as K3X
import ../c07/sol.bend as SOL
import ../k2/thr.bend as KT
import ../k2/kstd.bend as KSD
import ../k2/kasm.bend as KA
import ../k2/fit.bend as KF
import ../k2/kstep.bend as KX
import ../c13/err.bend as E
import ../c13/req.bend as R
import ./vsrv.bend as VS
import ./draw.bend as DW
import ./make.bend as MK
import ./holes.bend as HO
import ../k2/fasten.bend as FZ
import ../k2/fan.bend as FN
import ../k2/seal.bend as SL
import ../k2/std.bend as SD


def iv_s(+v: I.I) -> String:
  "[" ++ S.f_show(I.i_lo(v)) ++ ", " ++ S.f_show(I.i_hi(v)) ++ "]"

def z_kind(+w: String) -> String:
  Bool.pick(String, Bool.or(Bool.or(String.eq(w, "topology-not-certified-over-zone"), String.eq(w, "feature-meets-zoned-geometry")),
    Bool.or(String.eq(w, "feature-moves-over-zone"), String.eq(w, "groove-not-certified-over-zone"))), "numerical-uncertainty", "invalid-input")

def z_fix(+w: String) -> String:
  Bool.pick(String, String.eq(w, "topology-not-certified-over-zone"), "narrow the zones or keep profile segments, holes and feature footprints apart over the whole envelope; arcs must meet their endpoints for every parameter value",
    Bool.pick(String, String.eq(w, "feature-meets-zoned-geometry"), "a hole or keyway reaches profile segments that move over the zone (a zoned diameter or length and the steps beside it); keep each cut's radial band and axial span clear of them, or zone a different dimension",
    Bool.pick(String, String.eq(w, "feature-moves-over-zone"), "a hole or keyway takes its position, size or depth from a zoned parameter; give the feature fixed values and zone the profile it is cut into",
    Bool.pick(String, String.eq(w, "groove-not-certified-over-zone"), "a groove certifies when it is notched straight into a revolve: keep it strictly inside its face or exactly at a fixed end of it over the whole zone, with the face diameter inside one groove-table row",
    Bool.pick(String, String.eq(w, "datum-plane-has-no-volume"), "run zone on a solid node instead of a datum plane",
    Bool.pick(String, String.eq(w, "sketch-has-no-volume"), "run zone on a solid node instead of a sketch",
    Bool.pick(String, String.eq(w, "node-failed-at-nominal"), "fix the node at its nominal parameters first (eval)",
    Bool.pick(String, String.eq(w, "dimension-not-certified-positive-over-zone"), "narrow the zones so every dimension stays positive (torus: R > r)",
      Bool.pick(String, String.eq(w, "zone-not-ordered"), "give every parameter lo <= nom <= hi", "name an existing node")))))))))

def z_fix_on(+w: String, +bo: Bool) -> String:
  match bo:
    case False{}: z_fix(w)
    case True{}: Bool.pick(String, String.eq(w, "topology-not-certified-over-zone"),
      "union, difference and intersection refuse before any zone split; narrowing zones or separating profile features does not certify them",
      z_fix(w))

def zone_s(r: Z.ZR, +id: U64, +bo: Bool) -> String:
  match r:
    case Z.Z_ok{v, a}: "zone node " ++ U64.show(id) ++ ": certified over the tolerance envelope | volume=" ++ iv_s(v) ++ " area=" ++ iv_s(a)
    case Z.Z_err{+w}: "error " ++ z_kind(w) ++ " | zone @ node " ++ U64.show(id) ++ " | why: " ++ w ++ " | fix: " ++ z_fix_on(w, bo)

def zone_line(+p: M.Part, +id: U64) -> String:
  zone_s(Z.zone(p, id), id, Z.z_bool(p, id))

def ms_s(m: M.Ms) -> String:
  M.Ms{vol, area, x0, x1, y0, y1, z0, z1, nv, ne, nf, ns, genus, lin} = m
  "volume=" ++ iv_s(vol) ++ " area=" ++ iv_s(area) ++ " bbox=[" ++ S.f_show(x0) ++ ", " ++ S.f_show(x1) ++ "]x[" ++
    S.f_show(y0) ++ ", " ++ S.f_show(y1) ++ "]x[" ++ S.f_show(z0) ++ ", " ++ S.f_show(z1) ++ "] vertices=" ++
    Nat.show(nv) ++ " edges=" ++ Nat.show(ne) ++ " faces=" ++ Nat.show(nf) ++ " solids=" ++ Nat.show(ns) ++
    " genus=" ++ Nat.show(genus) ++ " linear_uncertainty=" ++ S.f_show(lin)

def proof_s(+pr: String) -> String:
  Bool.pick(String, String.eq(pr, ""), "", " | proof: " ++ pr)

def nr_s(r: M.NR) -> String:
  match r:
    case M.NR_err{k, d}:
      M.Dg{w, l, y, f} = d
      E.line(k, w, l, y, f)
    case M.NR_ok{+b, fx}: "ok " ++ M.fx_show(fx) ++ " | " ++ ms_s(M.body_msx(b)) ++ proof_s(M.xb_pr(M.bd_xb(b)))

def hx_why(r: M.NR) -> Bool:
  match r:
    case M.NR_err{k, d}:
      M.Dg{w, l, +y, f} = d
      String.starts_with(y, "datum-plane-not-a-solid")
    case M.NR_ok{b, fx}: False{}

def q_say_go(hx: Bool, +r: M.NR, +s: String) -> String:
  match hx:
    case True{}: nr_s(r)
    case False{}: s

def q_say(+r: M.NR, +s: String) -> String:
  q_say_go(hx_why(r), r, s)

def qv_classify_s(+r: M.NR, +x0: F64, +x1: F64, +x2: F64) -> String:
  q_say(r, QI.classify_s(r, x0, x1, x2))

def qv_check_s(+r: M.NR) -> String:
  q_say(r, QI.check_s(r))

def qv_dist_s(+r: M.NR, +x0: F64, +x1: F64, +x2: F64) -> String:
  q_say(r, QD.dist_s(r, x0, x1, x2))

def qv_extrema_s(+r: M.NR) -> String:
  q_say(r, QD.extrema_s(r))

def qv_sect_s(+r: M.NR, +x0: F64, +x1: F64, +x2: F64, +x3: F64) -> String:
  q_say(r, QN.sect_s(r, x0, x1, x2, x3))

def qv_wall_s(+r: M.NR) -> String:
  q_say(r, QD.wall_s(r))

def ces_s(cs: List<&2, M.CE>) -> String:
  match cs:
    case []: ""
    case c <> t:
      M.CE{id, key, r} = c
      "node " ++ U64.show(id) ++ ": " ++ nr_s(r) ++ "\n" ++ ces_s(t)

def ces_ok_zz(cs: List<&2, M.CE>, zz: Bool) -> Bool:
  match cs:
    case []: zz
    case M.CE{id, key, r} <> t:
      match zz:
        case False{}: False{}
        case True{}: ces_ok_zz(t, M.nr_ok(r))

def ces_ok(cs: List<&2, M.CE>) -> Bool:
  ces_ok_zz(cs, True{})

def diag_ce(c: M.CE) -> String:
  match c:
    case M.CE{+id, key, +r}:
      match r:
        case M.NR_ok{b, fx}: E.json_ok(id)
        case M.NR_err{k, d}:
          M.Dg{w, l, y, f} = d
          E.json_err(id, k, w, l, y, f)

def diag_s(cs: List<&2, M.CE>) -> String:
  match cs:
    case []: ""
    case c <> t: diag_ce(c) ++ "\n" ++ diag_s(t)

def pm_name(p: M.Param) -> String:
  M.Pm{id, name, dim, cls} = p
  name

def pm_idv(p: M.Param) -> U64:
  M.Pm{id, name, dim, cls} = p
  id

def max_id(ps: List<&2, M.Param>, +m: U64) -> U64:
  match ps:
    case []: m
    case p <> t: max_id(t, U64.max(m, pm_idv(p)))

def rev_app_pm(rev: List<&2, M.Param>, +tail: List<&2, M.Param>) -> List<&2, M.Param>:
  match rev:
    case []: tail
    case h <> t: rev_app_pm(t, h <> tail)

def pm_set_zz(ps: List<&2, M.Param>, done: Bool, +rev: List<&2, M.Param>, +name: String, +d: M.Dim, +c: String) -> List<&2, M.Param>:
  match ps:
    case []: rev_app_pm(rev, [])
    case +p <> +t:
      match done:
        case True{}: rev_app_pm(rev, p <> t)
        case False{}:
          +hit = String.eq(pm_name(p), name)
          pm_set_zz(t, hit, Bool.pick(M.Param, hit, M.Pm{pm_idv(p), name, d, c}, p) <> rev, name, d, c)

def pm_set(ps: List<&2, M.Param>, +name: String, +d: M.Dim, +c: String) -> List<&2, M.Param>:
  pm_set_zz(ps, False{}, [], name, d, c)

def pm_has_zz(ps: List<&2, M.Param>, zz: Bool, +name: String) -> Bool:
  match ps:
    case []: zz
    case p <> t:
      match zz:
        case True{}: True{}
        case False{}: pm_has_zz(t, String.eq(pm_name(p), name), name)

def pm_has(ps: List<&2, M.Param>, +name: String) -> Bool:
  pm_has_zz(ps, False{}, name)

def nd_idv(n: M.Node) -> U64:
  M.Nd{id, op, it} = n
  id

def rev_app_nd(rev: List<&2, M.Node>, +tail: List<&2, M.Node>) -> List<&2, M.Node>:
  match rev:
    case []: tail
    case h <> t: rev_app_nd(t, h <> tail)

def nd_set_zz(ns: List<&2, M.Node>, done: Bool, +rev: List<&2, M.Node>, +n: M.Node) -> List<&2, M.Node>:
  match ns:
    case []: rev_app_nd(rev, Bool.pick(List<&2, M.Node>, done, [], [n]))
    case +x <> +t:
      match done:
        case True{}: rev_app_nd(rev, x <> t)
        case False{}:
          +hit = U64.is_eq(nd_idv(x), nd_idv(n))
          nd_set_zz(t, hit, Bool.pick(M.Node, hit, n, x) <> rev, n)

def nd_set(ns: List<&2, M.Node>, +n: M.Node) -> List<&2, M.Node>:
  nd_set_zz(ns, False{}, [], n)

def nd_del_zz(ns: List<&2, M.Node>, done: Bool, +rev: List<&2, M.Node>, +id: U64) -> List<&2, M.Node>:
  match ns:
    case []: rev_app_nd(rev, [])
    case +x <> +t:
      match done:
        case True{}: rev_app_nd(rev, x <> t)
        case False{}:
          +hit = U64.is_eq(nd_idv(x), id)
          nd_del_zz(t, hit, Bool.pick(List<&2, M.Node>, hit, rev, x <> rev), id)

def nd_del(ns: List<&2, M.Node>, +id: U64) -> List<&2, M.Node>:
  nd_del_zz(ns, False{}, [], id)

def dim_of(+xs: List<&2, S.Sx>) -> M.Dim:
  +nom = S.some_v(S.num(S.sx_s(S.sx_nth(xs, 2n))))
  +lo = S.num(S.sx_s(S.sx_nth(xs, 3n)))
  +hi = S.num(S.sx_s(S.sx_nth(xs, 4n)))
  M.Dm{nom, Bool.pick(F64, S.is_some(lo), S.some_v(lo), nom), Bool.pick(F64, S.is_some(hi), S.some_v(hi), nom)}

def cls_valid(+c: String) -> Bool:
  +l = KF.s_letters(c, "")
  Bool.and(Bool.and(Bool.or(KF.hole_ok(l), KF.shaft_ok(l)), KF.grade_ok(KF.nat_of(KF.s_digits(c)))), String.eq(c, l ++ KF.s_digits(c)))

def cls_in(+nom: F64) -> Bool:
  Bool.and(F64.is_lt(0.0f64, nom), F64.is_le(nom, 500.0f64))

def cls_dim(+c: String, +nom: F64) -> M.Dim:
  +l = KF.s_letters(c, "")
  +g = KF.nat_of(KF.s_digits(c))
  +v = Bool.pick(V.Vec2, KF.hole_ok(l), KF.hole_lim(l, g, nom), KF.shaft_lim(l, g, nom))
  M.Dm{nom, V.v2_x(v), V.v2_y(v)}

def edit_param(+p: M.Part, +xs: List<&2, S.Sx>) -> M.Part:
  M.Pt{+ps, +ns, +ms, +ts, +pts, +asms, +tgs} = p
  +name = S.sx_s(S.sx_nth(xs, 1n))
  +four = Nat.is_eq(List.length(&2, S.Sx, xs), 4n)
  +c = Bool.pick(String, four, S.sx_s(S.sx_nth(xs, 3n)), "")
  +d = Bool.pick(M.Dim, four, cls_dim(c, S.some_v(S.num(S.sx_s(S.sx_nth(xs, 2n))))), dim_of(xs))
  Bool.pick(M.Part, pm_has(ps, name), M.Pt{pm_set(ps, name, d, c), ns, ms, ts, pts, asms, tgs},
    M.Pt{List.append(&2, M.Param, ps, [M.Pm{(max_id(ps, 0u64) + 1u64 : U64), name, d, c}]), ns, ms, ts, pts, asms, tgs})

def edit_node(+p: M.Part, +x: S.Sx) -> M.Part:
  M.Pt{+ps, ns, +ms, +ts, +pts, +asms, +tgs} = p
  +xs = S.sx_xs(x)
  +ni = S.nis_of(ps)
  M.Pt{ps, nd_set(ns, M.Nd{S.u64_of(S.sx_nth(xs, 1n)), S.op_of(S.sx_nth(xs, 2n), ni), S.it_of(S.sx_nth(xs, 3n))}), ms, ts, pts, asms, tgs}

def edit_del(+p: M.Part, +xs: List<&2, S.Sx>) -> M.Part:
  M.Pt{ps, ns, +ms, +ts, +pts, +asms, +tgs} = p
  +id = S.u64_of(S.sx_nth(xs, 1n))
  M.Pt{ps, nd_del(ns, id), ms, ts, pts, asms, M.tg_drop(tgs, id)}

def edit_mat(+p: M.Part, +x: S.Sx) -> M.Part:
  M.Pt{+ps, +ns, +ms, +ts, +pts, +asms, +tgs} = p
  M.Pt{ps, ns, KM.mat_set(ms, S.mt_of(x)), ts, pts, asms, tgs}

def edit_thr(+p: M.Part, +x: S.Sx) -> M.Part:
  M.Pt{+ps, +ns, +ms, +ts, +pts, +asms, +tgs} = p
  M.Pt{ps, ns, ms, KT.th_set(ts, S.th_of(x)), pts, asms, tgs}

def edit_part(+p: M.Part, +x: S.Sx) -> M.Part:
  M.Pt{+ps, +ns, +ms, +ts, +pts, +asms, +tgs} = p
  M.Pt{ps, ns, ms, ts, M.pr_set(pts, S.pr_of(x)), asms, tgs}

def edit_del_part(+p: M.Part, +xs: List<&2, S.Sx>) -> M.Part:
  M.Pt{+ps, +ns, +ms, +ts, +pts, +asms, +tgs} = p
  M.Pt{ps, ns, ms, ts, M.pr_del(pts, S.sx_s(S.sx_nth(xs, 1n))), asms, tgs}

def edit_asm(+p: M.Part, +x: S.Sx) -> M.Part:
  M.Pt{+ps, +ns, +ms, +ts, +pts, +asms, +tgs} = p
  M.Pt{ps, ns, ms, ts, pts, M.ad_set(asms, S.ad_of(x)), tgs}

def edit_del_asm(+p: M.Part, +xs: List<&2, S.Sx>) -> M.Part:
  M.Pt{+ps, +ns, +ms, +ts, +pts, +asms, +tgs} = p
  M.Pt{ps, ns, ms, ts, pts, M.ad_del(asms, S.sx_s(S.sx_nth(xs, 1n))), tgs}

def edit_tag(+p: M.Part, +x: S.Sx) -> M.Part:
  M.Pt{+ps, +ns, +ms, +ts, +pts, +asms, +tgs} = p
  M.Pt{ps, ns, ms, ts, pts, asms, M.tg_set(tgs, S.tg_of(x))}

def edit_del_tag(+p: M.Part, +xs: List<&2, S.Sx>) -> M.Part:
  M.Pt{+ps, +ns, +ms, +ts, +pts, +asms, +tgs} = p
  M.Pt{ps, ns, ms, ts, pts, asms, M.tg_del(tgs, S.u64_of(S.sx_nth(xs, 1n)), S.sx_s(S.sx_nth(xs, 2n)))}

def pm_ren(ps: List<&2, M.Param>, +old: String, +new: String) -> List<&2, M.Param>:
  match ps:
    case []: []
    case M.Pm{id, +name, dim, cls} <> t: M.Pm{id, Bool.pick(String, String.eq(name, old), new, name), dim, cls} <> pm_ren(t, old, new)

def pm_del(ps: List<&2, M.Param>, +nm: String) -> List<&2, M.Param>:
  match ps:
    case []: []
    case M.Pm{+id, +name, +dim, +cls} <> t:
      +r = pm_del(t, nm)
      Bool.pick(List<&2, M.Param>, String.eq(name, nm), r, M.Pm{id, name, dim, cls} <> r)

def edit_ren_pm(+p: M.Part, +xs: List<&2, S.Sx>) -> M.Part:
  M.Pt{+ps, +ns, +ms, +ts, +pts, +asms, +tgs} = p
  M.Pt{pm_ren(ps, S.sx_s(S.sx_nth(xs, 1n)), S.sx_s(S.sx_nth(xs, 2n))), ns, ms, ts, pts, asms, tgs}

def edit_del_pm(+p: M.Part, +xs: List<&2, S.Sx>) -> M.Part:
  M.Pt{+ps, +ns, +ms, +ts, +pts, +asms, +tgs} = p
  M.Pt{pm_del(ps, S.sx_s(S.sx_nth(xs, 1n))), ns, ms, ts, pts, asms, tgs}

def edit_del_mat(+p: M.Part, +xs: List<&2, S.Sx>) -> M.Part:
  M.Pt{+ps, +ns, +ms, +ts, +pts, +asms, +tgs} = p
  M.Pt{ps, ns, KM.mat_del(ms, S.u64_of(S.sx_nth(xs, 1n))), ts, pts, asms, tgs}

def edit_one_14(h: Bool, +p: M.Part, +xs: List<&2, S.Sx>) -> M.Part:
  match h:
    case True{}: edit_del_mat(p, xs)
    case False{}: p

def edit_one_13(h: Bool, +p: M.Part, +x: S.Sx, +xs: List<&2, S.Sx>) -> M.Part:
  match h:
    case True{}: edit_del_pm(p, xs)
    case False{}: edit_one_14(S.head_is(x, "delete-material"), p, xs)

def edit_one_12(h: Bool, +p: M.Part, +x: S.Sx, +xs: List<&2, S.Sx>) -> M.Part:
  match h:
    case True{}: edit_ren_pm(p, xs)
    case False{}: edit_one_13(S.head_is(x, "delete-param"), p, x, xs)

def edit_one_11(h: Bool, +p: M.Part, +x: S.Sx, +xs: List<&2, S.Sx>) -> M.Part:
  match h:
    case True{}: edit_del_tag(p, xs)
    case False{}: edit_one_12(S.head_is(x, "rename-param"), p, x, xs)

def edit_one_10(h: Bool, +p: M.Part, +x: S.Sx, +xs: List<&2, S.Sx>) -> M.Part:
  match h:
    case True{}: edit_tag(p, x)
    case False{}: edit_one_11(S.head_is(x, "delete-tag"), p, x, xs)

def edit_one_9(is_da: Bool, +p: M.Part, +x: S.Sx, +xs: List<&2, S.Sx>) -> M.Part:
  match is_da:
    case True{}: edit_del_asm(p, xs)
    case False{}: edit_one_10(S.head_is(x, "tag"), p, x, xs)

def edit_one_8(is_as: Bool, +p: M.Part, +x: S.Sx, +xs: List<&2, S.Sx>) -> M.Part:
  match is_as:
    case True{}: edit_asm(p, x)
    case False{}: edit_one_9(S.head_is(x, "delete-assembly"), p, x, xs)

def edit_one_7(is_dp: Bool, +p: M.Part, +x: S.Sx, +xs: List<&2, S.Sx>) -> M.Part:
  match is_dp:
    case True{}: edit_del_part(p, xs)
    case False{}: edit_one_8(S.head_is(x, "assembly"), p, x, xs)

def edit_one_6(is_pt: Bool, +p: M.Part, +x: S.Sx, +xs: List<&2, S.Sx>) -> M.Part:
  match is_pt:
    case True{}: edit_part(p, x)
    case False{}: edit_one_7(S.head_is(x, "delete-part"), p, x, xs)

def edit_one_5(is_thr: Bool, +p: M.Part, +x: S.Sx, +xs: List<&2, S.Sx>) -> M.Part:
  match is_thr:
    case True{}: edit_thr(p, x)
    case False{}: edit_one_6(S.head_is(x, "part"), p, x, xs)

def edit_one_4(is_mat: Bool, +p: M.Part, +x: S.Sx, +xs: List<&2, S.Sx>) -> M.Part:
  match is_mat:
    case True{}: edit_mat(p, x)
    case False{}: edit_one_5(S.head_is(x, "thread"), p, x, xs)

def edit_one_3(is_del: Bool, +p: M.Part, +x: S.Sx, +xs: List<&2, S.Sx>) -> M.Part:
  match is_del:
    case True{}: edit_del(p, xs)
    case False{}: edit_one_4(S.head_is(x, "material"), p, x, xs)

def edit_one_2(is_nd: Bool, +p: M.Part, +x: S.Sx, +xs: List<&2, S.Sx>) -> M.Part:
  match is_nd:
    case True{}: edit_node(p, x)
    case False{}: edit_one_3(S.head_is(x, "delete"), p, x, xs)

def edit_one_1(is_pm: Bool, +p: M.Part, +x: S.Sx, +xs: List<&2, S.Sx>) -> M.Part:
  match is_pm:
    case True{}: edit_param(p, xs)
    case False{}: edit_one_2(S.head_is(x, "node"), p, x, xs)

def edit_one(+p: M.Part, +x: S.Sx) -> M.Part:
  edit_one_1(S.head_is(x, "param"), p, x, S.sx_xs(x))

def fin_of(m: Maybe<&2, F64>) -> F64:
  match m:
    case None{}: F64.nan()
    case Some{+v}: Bool.pick(F64, T.is_finite(v), v, F64.nan())

def pm_ok(+xs: List<&2, S.Sx>) -> Bool:
  +n = List.length(&2, S.Sx, xs)
  +nom = fin_of(S.num(S.sx_s(S.sx_nth(xs, 2n))))
  +bare = Bool.or(Nat.is_eq(n, 3n), Nat.is_eq(n, 4n))
  +lo = Bool.pick(F64, bare, nom, fin_of(S.num(S.sx_s(S.sx_nth(xs, 3n)))))
  +hi = Bool.pick(F64, bare, nom, fin_of(S.num(S.sx_s(S.sx_nth(xs, 4n)))))
  Bool.and(Bool.or(Bool.or(Nat.is_eq(n, 3n), Nat.is_eq(n, 5n)), Bool.and(Nat.is_eq(n, 4n), Bool.and(cls_valid(S.sx_s(S.sx_nth(xs, 3n))), cls_in(nom)))), Bool.and(F64.is_le(lo, nom), F64.is_le(nom, hi)))

def cls_why(+xs: List<&2, S.Sx>) -> String:
  +c = S.sx_s(S.sx_nth(xs, 3n))
  +nom = fin_of(S.num(S.sx_s(S.sx_nth(xs, 2n))))
  Bool.pick(String, Bool.not(cls_valid(c)), "param-class-unknown: " ++ c ++ " | fix: an ISO 286 class: hole D E F G H JS or shaft d e f g h js k m n p r s, grades 5 to 11 (H7, k5, js6)",
    Bool.pick(String, Bool.and(F64.is_eq(nom, nom), Bool.not(cls_in(nom))), "param-class-out-of-range: " ++ S.f_show(nom) ++ " | fix: the ISO 286 tables cover nominal sizes above 0 up to 500 mm; give the zone as LO HI", ""))

def mat_why(+x: S.Sx) -> String:
  +xs = S.sx_xs(x)
  +g = S.sx_s(S.sx_nth(xs, 2n))
  Bool.pick(String, Bool.and(Bool.and(S.head_is(x, "material"), Nat.is_eq(List.length(&2, S.Sx, xs), 3n)), Bool.not(SD.mat_ok(g))),
    "material-grade-unknown: " ++ g ++ " | fix: a held grade (" ++ SD.mat_grades() ++ "; docs/std.md) or (material NODE GRADE DENSITY CTE [E NU])", "")

def part_why_go(bad: Bool, +nm: String) -> String:
  match bad:
    case True{}: "part-name-numeric: " ++ nm ++ " | fix: use a non-numeric identifier in (part NAME NODE)"
    case False{}: ""

def part_why(+x: S.Sx) -> String:
  +xs = S.sx_xs(x)
  +h = S.head_is(x, "part")
  +len3 = Nat.is_eq(List.length(&2, S.Sx, xs), 3n)
  +a1 = S.sx_nth(xs, 1n)
  +isnum = S.nat_ok(a1)
  part_why_go(Bool.and(h, Bool.and(len3, isnum)), S.sx_s(a1))

def cls_go_p(emp: Bool, +m0: String, +x: S.Sx) -> String:
  match emp:
    case True{}: part_why(x)
    case False{}: m0

def cls_go(xs: List<&2, S.Sx>) -> String:
  match xs:
    case []: ""
    case +x <> t:
      +r = cls_go(t)
      +m0 = Bool.pick(String, Bool.and(Bool.and(S.head_is(x, "param"), Nat.is_eq(List.length(&2, S.Sx, S.sx_xs(x)), 4n)), Bool.not(S.is_some(S.num(S.sx_s(S.sx_nth(S.sx_xs(x), 3n)))))), cls_why(S.sx_xs(x)), mat_why(x))
      +m = cls_go_p(String.is_empty(m0), m0, x)
      Bool.pick(String, String.is_empty(m), r, m)

def thr_ok(+xs: List<&2, S.Sx>) -> Bool:
  +n1 = S.nat_ok(S.sx_nth(xs, 1n))
  Bool.and(Nat.is_eq(List.length(&2, S.Sx, xs), 8n), n1)

def mat_ok(+xs: List<&2, S.Sx>) -> Bool:
  +k = List.length(&2, S.Sx, xs)
  +m2 = SD.mat_ok(S.sx_s(S.sx_nth(xs, 2n)))
  +n1 = S.nat_ok(S.sx_nth(xs, 1n))
  +tab = Bool.and(Nat.is_eq(k, 3n), m2)
  Bool.and(Bool.or(tab, Bool.or(Nat.is_eq(k, 5n), Nat.is_eq(k, 7n))), n1)

def part_edit_ok(+xs: List<&2, S.Sx>) -> Bool:
  +a1 = S.sx_nth(xs, 1n)
  +a2 = S.sx_nth(xs, 2n)
  +nm = S.sx_s(a1)
  +n1 = S.nat_ok(a1)
  +n2 = S.nat_ok(a2)
  Bool.and(Nat.is_eq(List.length(&2, S.Sx, xs), 3n),
    Bool.and(Bool.not(String.is_empty(nm)), Bool.and(Bool.not(n1), n2)))

def del_nm_ok(+xs: List<&2, S.Sx>) -> Bool:
  +nm = S.sx_s(S.sx_nth(xs, 1n))
  Bool.and(Nat.is_eq(List.length(&2, S.Sx, xs), 2n), Bool.not(String.is_empty(nm)))

def asm_edit_ok(+xs: List<&2, S.Sx>) -> Bool:
  +nm = S.sx_s(S.sx_nth(xs, 1n))
  Bool.and(Nat.is_le(3n, List.length(&2, S.Sx, xs)), Bool.not(String.is_empty(nm)))

def tag_edit_ok(+xs: List<&2, S.Sx>, +n: Nat) -> Bool:
  Bool.and(Nat.is_eq(List.length(&2, S.Sx, xs), n), Bool.and(S.nat_ok(S.sx_nth(xs, 1n)),
    Bool.and(Bool.not(String.is_empty(S.sx_s(S.sx_nth(xs, 2n)))), Bool.not(String.is_empty(S.sx_s(S.sx_nth(xs, Nat.sub(n, 1n))))))))

def ren_edit_ok(+xs: List<&2, S.Sx>) -> Bool:
  +nm = S.sx_s(S.sx_nth(xs, 2n))
  Bool.and(Nat.is_eq(List.length(&2, S.Sx, xs), 3n), Bool.and(Bool.not(String.is_empty(nm)), Bool.not(S.is_some(S.num(nm)))))

def edit_ok_14(h: Bool, +xs: List<&2, S.Sx>) -> Bool:
  match h:
    case True{}: Bool.and(Nat.is_eq(List.length(&2, S.Sx, xs), 2n), S.nat_ok(S.sx_nth(xs, 1n)))
    case False{}: False{}

def edit_ok_13(h: Bool, +x: S.Sx, +xs: List<&2, S.Sx>) -> Bool:
  match h:
    case True{}: del_nm_ok(xs)
    case False{}: edit_ok_14(S.head_is(x, "delete-material"), xs)

def edit_ok_12(h: Bool, +x: S.Sx, +xs: List<&2, S.Sx>) -> Bool:
  match h:
    case True{}: ren_edit_ok(xs)
    case False{}: edit_ok_13(S.head_is(x, "delete-param"), x, xs)

def edit_ok_11(h: Bool, +x: S.Sx, +xs: List<&2, S.Sx>) -> Bool:
  match h:
    case True{}: tag_edit_ok(xs, 3n)
    case False{}: edit_ok_12(S.head_is(x, "rename-param"), x, xs)

def edit_ok_10(h: Bool, +x: S.Sx, +xs: List<&2, S.Sx>) -> Bool:
  match h:
    case True{}: tag_edit_ok(xs, 4n)
    case False{}: edit_ok_11(S.head_is(x, "delete-tag"), x, xs)

def edit_ok_9(h: Bool, +x: S.Sx, +xs: List<&2, S.Sx>) -> Bool:
  match h:
    case True{}: del_nm_ok(xs)
    case False{}: edit_ok_10(S.head_is(x, "tag"), x, xs)

def edit_ok_8(h: Bool, +x: S.Sx, +xs: List<&2, S.Sx>) -> Bool:
  match h:
    case True{}: asm_edit_ok(xs)
    case False{}: edit_ok_9(S.head_is(x, "delete-assembly"), x, xs)

def edit_ok_7(h: Bool, +x: S.Sx, +xs: List<&2, S.Sx>) -> Bool:
  match h:
    case True{}: del_nm_ok(xs)
    case False{}: edit_ok_8(S.head_is(x, "assembly"), x, xs)

def edit_ok_6(h: Bool, +x: S.Sx, +xs: List<&2, S.Sx>) -> Bool:
  match h:
    case True{}: part_edit_ok(xs)
    case False{}: edit_ok_7(S.head_is(x, "delete-part"), x, xs)

def edit_ok_5(h: Bool, +x: S.Sx, +xs: List<&2, S.Sx>) -> Bool:
  match h:
    case True{}: thr_ok(xs)
    case False{}: edit_ok_6(S.head_is(x, "part"), x, xs)

def edit_ok_4(h: Bool, +x: S.Sx, +xs: List<&2, S.Sx>) -> Bool:
  match h:
    case True{}: mat_ok(xs)
    case False{}: edit_ok_5(S.head_is(x, "thread"), x, xs)

def edit_ok_3(h: Bool, +x: S.Sx, +xs: List<&2, S.Sx>) -> Bool:
  match h:
    case True{}: True{}
    case False{}: edit_ok_4(S.head_is(x, "material"), x, xs)

def edit_ok_2(h: Bool, +x: S.Sx, +xs: List<&2, S.Sx>) -> Bool:
  match h:
    case True{}: True{}
    case False{}: edit_ok_3(S.head_is(x, "delete"), x, xs)

def edit_ok_1(h: Bool, +x: S.Sx, +xs: List<&2, S.Sx>) -> Bool:
  match h:
    case True{}: pm_ok(xs)
    case False{}: edit_ok_2(S.head_is(x, "node"), x, xs)

def edit_ok(+x: S.Sx) -> Bool:
  edit_ok_1(S.head_is(x, "param"), x, S.sx_xs(x))

def edits_ok_zz(xs: List<&2, S.Sx>, zz: Bool) -> Bool:
  match xs:
    case []: zz
    case x <> t:
      match zz:
        case False{}: False{}
        case True{}: edits_ok_zz(t, edit_ok(x))

def edits_ok(xs: List<&2, S.Sx>) -> Bool:
  edits_ok_zz(xs, True{})

def edits(xs: List<&2, S.Sx>, +p: M.Part) -> M.Part:
  match xs:
    case []: p
    case x <> t: edits(t, edit_one(p, x))

def str_cat(xs: List<&2, String>) -> String:
  match xs:
    case []: ""
    case x <> t: x ++ " " ++ str_cat(t)

def fn_s_b(+f: BD.Fn) -> String:
  BD.fn_base(f)

def fn_s(+f: BD.Fn) -> String:
  BD.fn_name(f)

def surf_s(s: G.GVal) -> String:
  match s:
    case G.GV_pl{w}: "plane"
    case G.GV_cy{w}: "cylinder"
    case G.GV_bp{w}: "planar-patch"
    case G.GV_sp{w}: "sphere"
    case G.GV_co{w}: "cone"
    case G.GV_to{w}: "torus"
    case G.GV_hx{w}: "helicoid"
    case _: "other"

def v3_s(+x: F64, +y: F64, +z: F64) -> String:
  "(" ++ F64.show(F64.add(x, 0.0f64)) ++ "," ++ F64.show(F64.add(y, 0.0f64)) ++ "," ++ F64.show(F64.add(z, 0.0f64)) ++ ")"

def wdir_s(+d: V.Dir, +pl: M.Pl) -> String:
  M.Pl{+m, tx, ty, tz, mi, ti} = pl
  +v = M.m3_ap(m, V.dr_x(d), V.dr_y(d), V.dr_z(d))
  v3_s(M.f_nth(v, 0n), M.f_nth(v, 1n), M.f_nth(v, 2n))

def wpt_s(+p: V.Point, +pl: M.Pl) -> String:
  +o = TS.pl_pt(p, pl)
  v3_s(V.pt_x(o), V.pt_y(o), V.pt_z(o))

def pv_s(+x: F64) -> String:
  "[" ++ S.f_show(x) ++ ", " ++ S.f_show(x) ++ "]"

def sense_s(+same: Bool) -> String:
  Bool.pick(String, same, " convex", " concave")

def hx_prof(+r0: F64, +dr: F64, +dz: F64) -> String:
  Bool.pick(String, F64.is_eq(dr, 0.0f64), " band r=" ++ pv_s(r0) ++ " width=" ++ pv_s(M.r6m(F64.abs(dz))),
    " flank half-angle=" ++ S.f_show(M.hx_deg(dr, dz)) ++ " r=[" ++ S.f_show(F64.min(r0, F64.add(r0, dr))) ++ ", " ++ S.f_show(F64.max(r0, F64.add(r0, dr))) ++ "]")

def geo_s(s: G.GVal, +same: Bool, +pl: M.Pl) -> String:
  match s:
    case G.GV_cy{w}:
      G.Cy{+o, +a, +r} = w
      " axis o=" ++ wpt_s(o, pl) ++ " d=" ++ wdir_s(a, pl) ++ " radius=" ++ pv_s(r) ++ " diameter=" ++ pv_s(F64.mul(2.0f64, r)) ++ sense_s(same)
    case G.GV_co{w}:
      G.Co{+o, +a, +k} = w
      " apex=" ++ wpt_s(o, pl) ++ " axis=" ++ wdir_s(a, pl) ++ " tan-half-angle=" ++ pv_s(F64.abs(k)) ++ sense_s(same)
    case G.GV_sp{w}:
      G.Sp{+c, +r} = w
      " center=" ++ wpt_s(c, pl) ++ " radius=" ++ pv_s(r) ++ " diameter=" ++ pv_s(F64.mul(2.0f64, r)) ++ sense_s(same)
    case G.GV_to{w}:
      G.To{+o, +a, +rr, +r} = w
      " center=" ++ wpt_s(o, pl) ++ " axis=" ++ wdir_s(a, pl) ++ " major-radius=" ++ pv_s(rr) ++ " minor-radius=" ++ pv_s(r) ++ sense_s(same)
    case G.GV_hx{w}:
      G.Hx{+o, +u, +v, +a, +c, +r0, z0, +dr, +dz} = w
      " axis o=" ++ wpt_s(o, pl) ++ " d=" ++ wdir_s(a, pl) ++ " pitch=" ++ pv_s(M.r6m(F64.mul(6.283185307179586f64, c))) ++ " hand=" ++ M.hx_hand(u, v, a, c, pl) ++
        hx_prof(r0, dr, dz)
    case _: ""

def face_geo(f: Ty.Face, +pl: M.Pl) -> String:
  Ty.Fa{g, s, ls, same, slv, sla} = f
  geo_s(s, same, pl)

def frame_s(+a: Ty.Face, +pl: M.Pl) -> String:
  +fr = M.frame_of(a)
  +o = TS.pl_pt(M.fr_o(fr), pl)
  Bool.pick(String, M.fa_planar(a),
    " frame o=" ++ v3_s(V.pt_x(o), V.pt_y(o), V.pt_z(o)) ++ " x=" ++ wdir_s(M.fr_u(fr), pl) ++ " y=" ++
      wdir_s(M.fr_w(fr), pl) ++ " n=" ++ wdir_s(M.fr_n(fr), pl), face_geo(a, pl))

def faces_s(fs: List<&2, BD.Fn>, fas: List<&2, Ty.Face>, +pl: M.Pl, +v: Bool) -> String:
  match fs:
    case []: ""
    case f <> t:
      match fas:
        case []: ""
        case +a <> u:
          Ty.Fa{g, s, ls, same, slv, sla} = a
          fn_s(f) ++ " " ++ surf_s(s) ++ " loops=" ++ Nat.show(List.length(&2, Ty.HLoop, ls)) ++ Bool.pick(String, v, frame_s(a, pl), "") ++ "\n" ++ faces_s(t, u, pl, v)

def delv_s(d: BO.Del) -> String:
  "deleted " ++ BO.del_show(d) ++ "\n"

def dels_v(ds: List<&2, BO.Del>) -> String:
  match ds:
    case []: ""
    case d <> t: delv_s(d) ++ dels_v(t)

def plane_face_s(+b: M.Body, +frames: Bool) -> String:
  "datum plane loops=0" ++ Bool.pick(String, frames, " frame " ++ String.drop(M.xb_pr(M.bd_xb(b)), 12n), "") ++ "\n"

def sketch_face_s(+b: M.Body, +frames: Bool) -> String:
  M.xb_pr(M.bd_xb(b)) ++ Bool.pick(String, frames, " frame " ++ String.drop(M.pl_proof(M.bd_pl(b)), 12n), "") ++ "\n"

def node_faces_sk(issk: Bool, +b: M.Body, +verbose: Bool, +frames: Bool) -> String:
  match issk:
    case True{}: sketch_face_s(b, frames)
    case False{}:
      +s = faces_s(M.bd_fns(b), Ty.brep_fas(M.bd_brep(b)), M.bd_pl(b), frames)
      Bool.pick(String, verbose, s ++ dels_v(M.xb_dl(M.bd_xb(b))), s)

def node_faces_ok(ispl: Bool, +b: M.Body, +verbose: Bool, +frames: Bool) -> String:
  match ispl:
    case True{}: plane_face_s(b, frames)
    case False{}: node_faces_sk(M.bd_is_sketch(b), b, verbose, frames)

def node_faces_vf(r: M.NR, +verbose: Bool, +frames: Bool) -> String:
  match r:
    case M.NR_err{k, d}: "node failed" ++ M.nr_why(k, d) ++ "\n"
    case M.NR_ok{+b, fx}: node_faces_ok(M.bd_is_plane(b), b, verbose, frames)

def node_faces_v(r: M.NR, +verbose: Bool) -> String:
  node_faces_vf(r, verbose, False{})

def node_faces(r: M.NR) -> String:
  node_faces_v(r, False{})

def node_raw(cs: List<&2, M.CE>, +id: U64) -> M.NR:
  M.ce_r(M.ce_find(cs, id))

def node_solid(cs: List<&2, M.CE>, +w: String, +id: U64) -> M.NR:
  M.pl_nr(node_raw(cs, id), w, id)

def node_res(cs: List<&2, M.CE>, +id: U64) -> M.NR:
  node_solid(cs, "query", id)

def mom_or(+op: Bool, +b: M.Body) -> String:
  match op:
    case True{}: ""
    case False{}: K3M.mom_s(b)

def mom_r(r: M.NR) -> String:
  match r:
    case M.NR_err{k, dg}: ""
    case M.NR_ok{+b, fx}: mom_or(M.bd_open(b), b)

def bp_r(r: M.NR) -> Bool:
  match r:
    case M.NR_err{k, dg}: False{}
    case M.NR_ok{+b, fx}: M.has_bp(b)

def mat_r(r: M.NR, +m: Maybe<&2, M.Grade>) -> String:
  match r:
    case M.NR_err{k, dg}: ""
    case M.NR_ok{+b, fx}: KM.mass_line(m, M.ms_vol(M.body_ms(b)))

def threads_out(+p: M.Part, +n: U64, +old: List<&2, M.CE>) -> String:
  M.Pt{+ps, +ns, +ms, +ts, pts, asms, tgs} = p
  +r = node_solid(M.ev_for(p, [n], old), "threads", n)
  Bool.pick(String, M.nr_ok(r), "threads node " ++ U64.show(n) ++ "
" ++ KT.ths_of_node(ts, n, M.nr_body(r)) ++ KSD.taps_s(p, n, old), "error: node failed; nothing listed" ++ M.nr_err_why(r))

def nr_hx(r: M.NR) -> Bool:
  match r:
    case M.NR_err{k, d}: False{}
    case M.NR_ok{+b, fx}: M.has_hx(b)

def chk_ok_s(+ok: Bool, +s: String) -> String:
  Bool.pick(String, ok, s ++ " | modelled thread: certified by construction over the body it was cut from (checked above): at build the threaded cylinder was proven one face between flat ends square to it in a single solid, no other face reaches the thread shell (for a hole the major diameter is cut on a copy and re-checked; for a shaft every other face is bounded outside the shell between the minor and crest diameters), and the ISO 68-1 profile is a simple quadrilateral inside that shell, so the four helicoid faces and the end-plane profiles bound the groove and touch nothing else",
    "error: the bore body under the modelled thread fails check: " ++ s)

def chk_sem(+s: String) -> String:
  chk_ok_s(String.starts_with(s, "ok"), s)

def chk_x(isx: Bool, +p: M.Part, +id: U64, +old: List<&2, M.CE>) -> String:
  match isx:
    case True{}: chk_sem(QI.check_s(node_raw(M.ev_for(p, [M.op_base(M.part_op(p, id))], old), M.op_base(M.part_op(p, id)))))
    case False{}: chk_sem(QI.check_s(node_raw(M.ev_for(M.part_semk(p, False{}), [id], old), id)))

def thr_chk(hx: Bool, +r: M.NR, +p: M.Part, +id: U64, +old: List<&2, M.CE>) -> String:
  match hx:
    case False{}: qv_check_s(r)
    case True{}: chk_x(M.part_isx(p, id), p, id, old)

def thr_wall(hx: Bool, +r: M.NR, +p: M.Part, +id: U64, +old: List<&2, M.CE>) -> String:
  match hx:
    case False{}: qv_wall_s(r)
    case True{}: QD.wall_s(node_raw(M.ev_for(M.part_semk(p, True{}), [id], old), id)) ++ "\n" ++ M.part_teeth(p, id)

def chk_q(+p: M.Part, +id: U64, +old: List<&2, M.CE>) -> String:
  +r = node_solid(M.ev_for(p, [id], old), "check", id)
  thr_chk(nr_hx(r), r, p, id, old)

def wall_q(+p: M.Part, +id: U64, +old: List<&2, M.CE>) -> String:
  +r = node_solid(M.ev_for(p, [id], old), "wall", id)
  thr_wall(nr_hx(r), r, p, id, old)

def mass_out(+p: M.Part, +n: U64, +arg: String, +old: List<&2, M.CE>) -> String:
  M.Pt{+ps, +ns, +ms, +ts, pts, asms, tgs} = p
  +cs = M.ev_for(p, [n], old)
  +mo = mom_r(node_res(cs, n))
  +lean = Bool.and(Bool.and(String.eq(arg, ""), bp_r(node_res(cs, n))), String.starts_with(mo, "moments volume="))
  q_say(node_res(cs, n), QM.mass_s(node_res(cs, n), Bool.pick(Nat, lean, 0n, QM.mass_depth(arg))) ++ "
" ++ mo ++ mat_r(node_res(cs, n), KM.mat_of(ms, ns, n)))

def pm_nom_zz(ps: List<&2, M.Param>, done: Bool, +acc: F64, +name: String) -> F64:
  match ps:
    case []: acc
    case M.Pm{id, n, M.Dm{nom, lo, hi}, cls} <> t:
      match done:
        case True{}: acc
        case False{}:
          +hit = String.eq(n, name)
          pm_nom_zz(t, hit, Bool.pick(F64, hit, nom, acc), name)

def pm_nom(ps: List<&2, M.Param>, +name: String) -> F64:
  pm_nom_zz(ps, False{}, F64.nan(), name)

def pm_bump(ps: List<&2, M.Param>, +name: String, +dv: F64) -> List<&2, M.Param>:
  match ps:
    case []: []
    case p <> t:
      M.Pm{+id, +n, +d, +c} = p
      M.Dm{+nom, +lo, +hi} = d
      Bool.pick(M.Param, String.eq(n, name), M.Pm{id, n, M.Dm{F64.add(nom, dv), lo, hi}, c}, M.Pm{id, n, d, c}) <> pm_bump(t, name, dv)

def ms_vec(m: M.Ms) -> List<&2, F64>:
  M.Ms{vol, area, x0, x1, y0, y1, z0, z1, nv, ne, nf, ns, genus, lin} = m
  [I.imid(vol), I.imid(area), x0, x1, y0, y1, z0, z1]

def fd(xs: List<&2, F64>, ys: List<&2, F64>, +h2: F64) -> List<&2, F64>:
  match xs:
    case []: []
    case x <> t:
      match ys:
        case []: []
        case y <> u: F64.div(F64.sub(x, y), h2) <> fd(t, u, h2)

def fns_eq_zz(a: List<&2, BD.Fn>, b: List<&2, BD.Fn>, zz: Bool) -> Bool:
  match a b:
    case Nil{} Nil{}: zz
    case Con{x, xt} Con{y, yt}:
      match zz:
        case False{}: False{}
        case True{}: fns_eq_zz(xt, yt, M.keq(M.fn_w(x), M.fn_w(y)))
    case _ _: False{}

def fns_eq(a: List<&2, BD.Fn>, b: List<&2, BD.Fn>) -> Bool:
  fns_eq_zz(a, b, True{})

def sens_lbl() -> List<&2, String>:
  ["d_volume", "d_area", "d_xmin", "d_xmax", "d_ymin", "d_ymax", "d_zmin", "d_zmax"]

def sens_lines(ls: List<&2, String>, vs: List<&2, F64>) -> String:
  match ls:
    case []: ""
    case l <> t:
      match vs:
        case []: ""
        case v <> u: l ++ "=" ++ S.f_show(v) ++ " " ++ sens_lines(t, u)

def sens_go_eq(same: Bool, +bb: M.Body, +bc: M.Body, +h: F64) -> String:
  match same:
    case True{}:
      "estimated central difference h=" ++ S.f_show(h) ++ " " ++
        sens_lines(sens_lbl(), fd(ms_vec(M.body_ms(bb)), ms_vec(M.body_ms(bc)), F64.mul(2.0f64, h)))
    case False{}: "no derivative: topology changes within the step (h=" ++ S.f_show(h) ++ ")"

def sens_go_ok(eq1: Bool, +ba: M.Body, +bb: M.Body, +bc: M.Body, +h: F64) -> String:
  match eq1:
    case False{}: "no derivative: topology changes within the step (h=" ++ S.f_show(h) ++ ")"
    case True{}: sens_go_eq(fns_eq(M.bd_fns(ba), M.bd_fns(bc)), bb, bc, h)

def sens_go(a: M.NR, b: M.NR, c: M.NR, +h: F64) -> String:
  match a:
    case M.NR_err{+k, +d}: "error: the node does not evaluate at the nominal design" ++ M.nr_why(k, d)
    case M.NR_ok{+ba, fa}:
      match b:
        case M.NR_err{k, d}: "no derivative: the design fails within the step (h=" ++ S.f_show(h) ++ ")"
        case M.NR_ok{+bb, fb}:
          match c:
            case M.NR_err{k, d}: "no derivative: the design fails within the step (h=" ++ S.f_show(h) ++ ")"
            case M.NR_ok{+bc, fc}:
              sens_go_ok(fns_eq(M.bd_fns(ba), M.bd_fns(bb)), ba, bb, bc, h)

def reuse_n(a: List<&2, M.CE>, b: List<&2, M.CE>) -> Nat:
  match a:
    case []: 0n
    case x <> t:
      match b:
        case []: 0n
        case y <> u: Nat.add(Bool.pick(Nat, M.keq(M.ce_key(x), M.ce_key(y)), 1n, 0n), reuse_n(t, u))

def sens_rep(+s: String, +c0: List<&2, M.CE>, +cp: List<&2, M.CE>) -> String:
  s ++ "| reused " ++ Nat.show(reuse_n(cp, c0)) ++ " of " ++ Nat.show(List.length(&2, M.CE, cp)) ++ " nodes per step"

def sens_run(fin: Bool, +p: M.Part, +ps: List<&2, M.Param>, +ns: List<&2, M.Node>, +ms: List<&2, M.Grade>,
    +ts: List<&2, M.Thr>, +pts: List<&2, M.PartRef>, +asms: List<&2, M.AsmDef>, +name: String, +id: U64, +nom: F64) -> String:
  match fin:
    case False{}: "error: unknown parameter " ++ name
    case True{}:
      +h = F64.mul(F64.max(F64.abs(nom), 1.0f64), 9.5367431640625e-07f64)
      +c0 = M.ev_for(p, [id], [])
      +cp = M.ev_for(M.Pt{pm_bump(ps, name, h), ns, ms, ts, pts, asms, []}, [id], c0)
      +cm = M.ev_for(M.Pt{pm_bump(ps, name, F64.neg(h)), ns, ms, ts, pts, asms, []}, [id], c0)
      sens_rep(sens_go(node_raw(c0, id), node_raw(cp, id), node_raw(cm, id), h), c0, cp)

def sens(+p: M.Part, +name: String, +id: U64) -> String:
  M.Pt{+ps, +ns, +ms, +ts, +pts, +asms, +tgs} = p
  +nom = pm_nom(ps, name)
  sens_run(T.is_finite(nom), p, ps, ns, ms, ts, pts, asms, name, id, nom)

def arg_drop(xs: List<&2, String>, +i: Nat) -> List<&2, String>:
  match xs:
    case []: []
    case x <> +t:
      match i:
        case 0n: x <> t
        case 1n+j: arg_drop(t, j)

def edits_parse(xs: List<&2, String>) -> S.PS:
  S.parse(str_cat(xs))

law read_go:
  for m: File & Result<&1, &1, (U32 & String), String>
  IO(String)

def read_go(m):
  (f, r) = m
  do IO<String>:
    data : String <- IO.pass(String, r)
    x : Unit <- File.close(f)
    return data

law size_go:
  for m: File & Result<&1, &1, (U32 & String), U32>
  IO(String)

def size_go(m):
  (f, r) = m
  do IO<String>:
    n : U32 <- IO.pass(U32, r)
    d : File & Result<&1, &1, (U32 & String), String> <- File.read(f, U32.add(n, 1))
    read_go(d)

law read_file:
  for path: String
  IO(String)

def read_file(path):
  do IO<String>:
    f : File <- IO.try(File, File.open(path, "r"))
    m : File & Result<&1, &1, (U32 & String), U32> <- File.size(f)
    size_go(m)

law write_go:
  for w: File & Result<&1, &1, (U32 & String), Unit>
  IO(Unit)

def write_go(w):
  (f, r) = w
  do IO<Unit>:
    u : Unit <- IO.pass(Unit, r)
    File.close(f)

law write_file:
  for path: String
  for data: String
  IO(Unit)

def write_file(path, data):
  do IO<Unit>:
    f : File <- IO.try(File, File.open(path, "w"))
    w : File & Result<&1, &1, (U32 & String), Unit> <- File.write(f, data)
    write_go(w)

def write_cs(xs: List<&2, String>, w: File & Result<&1, &1, (U32 & String), Unit>) -> IO(Unit):
  match xs:
    case []:
      (f, r) = w
      do IO<Unit>:
        u : Unit <- IO.pass(Unit, r)
        File.close(f)
    case +x <> t:
      (f, r) = w
      do IO<Unit>:
        u : Unit <- IO.pass(Unit, r)
        w2 : File & Result<&1, &1, (U32 & String), Unit> <- File.write(f, x)
        write_cs(t, w2)

law write_chunks:
  for path: String
  for xs: List<&2, String>
  IO(Unit)

def write_chunks(path, xs):
  do IO<Unit>:
    f : File <- IO.try(File, File.open(path, "w"))
    w : File & Result<&1, &1, (U32 & String), Unit> <- File.write(f, "")
    write_cs(xs, w)

law write_bytes:
  for path: String
  for data: List<&2, U32>
  IO(Unit)

def write_bytes(path, data):
  do IO<Unit>:
    f : File <- IO.try(File, File.open(path, "w"))
    w : File & Result<&1, &1, (U32 & String), Unit> <- File.write_bytes(f, data)
    write_go(w)

def write_bcs(xs: List<&2, List<&2, U32>>, w: File & Result<&1, &1, (U32 & String), Unit>) -> IO(Unit):
  match xs:
    case []:
      (f, r) = w
      do IO<Unit>:
        u : Unit <- IO.pass(Unit, r)
        File.close(f)
    case +x <> t:
      (f, r) = w
      do IO<Unit>:
        u : Unit <- IO.pass(Unit, r)
        w2 : File & Result<&1, &1, (U32 & String), Unit> <- File.write_bytes(f, x)
        write_bcs(t, w2)

law write_bytes_chunks:
  for path: String
  for xs: List<&2, List<&2, U32>>
  IO(Unit)

def write_bytes_chunks(path, xs):
  do IO<Unit>:
    f : File <- IO.try(File, File.open(path, "w"))
    w : File & Result<&1, &1, (U32 & String), Unit> <- File.write_bytes(f, [])
    write_bcs(xs, w)

def write_bufs(xs: List<&2, ByteBuf>, w: File & Result<&1, &1, (U32 & String), Unit>) -> IO(Unit):
  match xs:
    case []:
      (f, r) = w
      do IO<Unit>:
        u : Unit <- IO.pass(Unit, r)
        File.close(f)
    case x <> t:
      (f, r) = w
      do IO<Unit>:
        u : Unit <- IO.pass(Unit, r)
        w2 : File & Result<&1, &1, (U32 & String), Unit> <- File.write_buf(f, x)
        write_bufs(t, w2)

type GX is Data:
  GX{ n: U32, xs: List<&2, ByteBuf> }

type BP is Data:
  BP{ n: U32, cur: List<&2, ByteBuf>, out: List<&2, GX> }

def bp_cut(full: Bool, +n: U32, +cur: List<&2, ByteBuf>, +out: List<&2, GX>) -> BP:
  match full:
    case False{}: BP{n, cur, out}
    case True{}: BP{0, [], GX{n, List.reverse(&2, ByteBuf, cur)} <> out}

def bp_end(+n: U32, cur: List<&2, ByteBuf>, +out: List<&2, GX>) -> List<&2, GX>:
  match cur:
    case []: List.reverse(&2, GX, out)
    case h <> t: List.reverse(&2, GX, GX{n, List.reverse(&2, ByteBuf, h <> t)} <> out)

def bp_go(xs: List<&2, ByteBuf>, st: BP) -> List<&2, GX>:
  match xs:
    case []:
      BP{+n, cur, +out} = st
      bp_end(n, cur, out)
    case +x <> t:
      BP{+n, +cur, +out} = st
      +n2 = U32.add(n, ByteBuf.len(x))
      bp_go(t, bp_cut(U32.is_le(1048576, n2), n2, x <> cur, out))

def gx_cat(c: U32, g: GX) -> ByteBuf:
  match g:
    case GX{+n, xs}:
      match xs:
        case []: ByteBuf.empty()
        case x <> t:
          match t:
            case []: x
            case y <> u: TS.bb_cat(x <> (y <> u), ByteBuf.with_cap(n))

def write_bufs_f(xs: List<&2, ByteBuf>, f: File) -> IO(Unit):
  match xs:
    case []: File.close(f)
    case x <> t:
      do IO<Unit>:
        w : File & Result<&1, &1, (U32 & String), Unit> <- File.write_buf(f, x)
        write_bufs(t, w)

law write_buf_chunks:
  for path: String
  for xs: List<&2, ByteBuf>
  IO(Unit)

def write_buf_chunks(path, xs):
  do IO<Unit>:
    f : File <- IO.try(File, File.open(path, "w"))
    write_bufs_f(B.pmap_g(~GX, ~U32, ~ByteBuf, ~gx_cat, 1, 0, bp_go(xs, BP{0, [], []})), f)

def load(+src: String) -> M.Part:
  S.part_of(S.ps_xs(S.parse(src)))

def commit_go(ok: Bool, +path: String, +p: M.Part) -> IO(String):
  match ok:
    case True{}:
      do IO<String>:
        w : Unit <- write_file(path, S.part_show(p))
        IO.pure(String, "committed")
    case False{}: IO.pure(String, "rejected: the design was not changed")

def pr_err_one(has: Bool, +nm: String, +nd: U64) -> String:
  match has:
    case True{}: ""
    case False{}: "error invalid-input | part " ++ nm ++ " | why: unknown-node " ++ U64.show(nd) ++ " | fix: name an existing node ID\n"

def prs_err(pts: List<&2, M.PartRef>, +cs: List<&2, M.CE>) -> String:
  match pts:
    case []: ""
    case +h <> t: pr_err_one(M.ce_has(cs, M.pr_node(h)), M.pr_name(h), M.pr_node(h)) ++ prs_err(t, cs)

def ad_inst_err(has: Bool, +anm: String, +inm: String, +nd: U64) -> String:
  match has:
    case True{}: ""
    case False{}: "error invalid-input | assembly " ++ anm ++ " | why: unknown-node " ++ U64.show(nd) ++ " for instance " ++ inm ++ " | fix: reference an existing node or part\n"

def ad_insts_err(il: List<&2, AS.Inst>, +cs: List<&2, M.CE>, +anm: String) -> String:
  match il:
    case []: ""
    case +h <> t: ad_inst_err(M.ce_has(cs, AS.inst_node(h)), anm, AS.inst_name(h), AS.inst_node(h)) ++ ad_insts_err(t, cs, anm)

def ad_err_ar(r: AS.AR, +anm: String, +cs: List<&2, M.CE>) -> String:
  match r:
    case AS.AR_err{+why, +fix}: "error invalid-input | assembly " ++ anm ++ " | why: " ++ why ++ " | fix: " ++ fix ++ "\n"
    case AS.AR_ok{+a}: ad_insts_err(AS.asm_insts(a), cs, anm)

def ads_err(asms: List<&2, M.AsmDef>, +pts: List<&2, M.PartRef>, +cs: List<&2, M.CE>) -> String:
  match asms:
    case []: ""
    case +h <> t: ad_err_ar(AS.asm_parse_p(pts, M.ad_body(h)), M.ad_name(h), cs) ++ ads_err(t, pts, cs)

def tg_err_one(has: Bool, +t: M.Tag) -> String:
  match has:
    case True{}: ""
    case False{}: "error invalid-input | tag " ++ M.tg_key(t) ++ " | why: unknown-node " ++ U64.show(M.tg_node(t)) ++ " | fix: name an existing node ID\n"

def tgs_err(xs: List<&2, M.Tag>, +cs: List<&2, M.CE>) -> String:
  match xs:
    case []: ""
    case +h <> t: tg_err_one(M.ce_has(cs, M.tg_node(h)), h) ++ tgs_err(t, cs)

def pms_err(ps: List<&2, M.Param>) -> String:
  match ps:
    case []: ""
    case M.Pm{id, +name, dim, cls} <> +t:
      Bool.pick(String, pm_has(t, name), "error invalid-input | param " ++ name ++ " | why: param-name-duplicate | fix: use a name no other parameter has\n", "") ++ pms_err(t)

def part_errs(+p: M.Part, +cs: List<&2, M.CE>) -> String:
  M.Pt{+ps, +ns, +ms, +ts, +pts, +asms, +tgs} = p
  KM.mats_err(ms, cs) ++ KT.ths_err(ts, cs) ++ prs_err(pts, cs) ++ ads_err(asms, pts, cs) ++ tgs_err(tgs, cs) ++ pms_err(ps)

def commit_e(+path: String, +p: M.Part, +cs: List<&2, M.CE>, +errs: String) -> IO(String):
  +head = ces_s(cs) ++ errs
  do IO<String>:
    a : String <- commit_go(Bool.and(ces_ok(cs), String.eq(errs, "")), path, p)
    IO.pure(String, head ++ "\n" ++ a)

def commit(+path: String, +p: M.Part, +cs: List<&2, M.CE>) -> IO(String):
  commit_e(path, p, cs, part_errs(p, cs))

def apply_go(ok: Bool, +path: String, +p: M.Part, +m: String) -> IO(String):
  match ok:
    case False{}: IO.pure(String, Bool.pick(String, String.is_empty(m), "error invalid-input | apply | why: edits must be (param NAME NOM [LO HI | CLASS]) with finite numbers LO <= NOM <= HI and CLASS an ISO 286 tolerance class, (node ID OP INTENT), (delete ID), (material ...), (delete-material ID), (thread ...), (part NAME NODE), (delete-part NAME), (assembly NAME ...), (delete-assembly NAME), (tag NODE KEY VALUE), (delete-tag NODE KEY), (rename-param OLD NEW) or (delete-param NAME) | fix: correct the edit syntax",
      "error invalid-input | edit | why: " ++ m ++ "\nrejected: the design was not changed"))
    case True{}: commit(path, p, M.ev_part(p, []))

def cmd_code(+c: String) -> U64:
  Bool.pick(U64, String.eq(c, "show"), 1u64, Bool.pick(U64, String.eq(c, "eval"), 2u64,
  Bool.pick(U64, String.eq(c, "faces"), 3u64, Bool.pick(U64, String.eq(c, "measure"), 4u64,
  Bool.pick(U64, String.eq(c, "sens"), 5u64, Bool.pick(U64, String.eq(c, "apply"), 6u64, Bool.pick(U64, String.eq(c, "tess"), 7u64, Bool.pick(U64, String.eq(c, "zone"), 8u64,
  Bool.pick(U64, String.eq(c, "classify"), 9u64, Bool.pick(U64, String.eq(c, "check"), 10u64,
  Bool.pick(U64, String.eq(c, "dist"), 11u64, Bool.pick(U64, String.eq(c, "extrema"), 12u64,
  Bool.pick(U64, String.eq(c, "mass"), 13u64, Bool.pick(U64, String.eq(c, "section"), 14u64,
  Bool.pick(U64, String.eq(c, "interf"), 15u64, Bool.pick(U64, String.eq(c, "clearance"), 16u64,
  Bool.pick(U64, String.eq(c, "wall"), 17u64, Bool.pick(U64, String.eq(c, "step"), 18u64,
  Bool.pick(U64, String.eq(c, "archive"), 19u64, Bool.pick(U64, String.eq(c, "stl"), 20u64,
  Bool.pick(U64, String.eq(c, "3mf"), 21u64, Bool.pick(U64, String.eq(c, "asm"), 22u64,
  Bool.pick(U64, String.eq(c, "pmi"), 23u64,
  Bool.pick(U64, String.eq(c, "flat"), 24u64,
  Bool.pick(U64, String.eq(c, "surf"), 25u64,
  Bool.pick(U64, String.eq(c, "blade"), 26u64, Bool.pick(U64, String.eq(c, "diag"), 27u64,
  Bool.pick(U64, String.eq(c, "threads"), 28u64, Bool.pick(U64, String.eq(c, "balance"), 29u64, Bool.pick(U64, String.eq(c, "rotor"), 30u64,
  Bool.pick(U64, String.eq(c, "modes"), 31u64, Bool.pick(U64, String.eq(c, "spin"), 32u64, Bool.pick(U64, String.eq(c, "machine"), 33u64, Bool.pick(U64, String.eq(c, "batch"), 34u64, Bool.pick(U64, String.eq(c, "scene"), 35u64, Bool.pick(U64, String.eq(c, "std"), 36u64, Bool.pick(U64, String.eq(c, "drawing"), 37u64, Bool.pick(U64, String.eq(c, "make"), 38u64, Bool.pick(U64, String.eq(c, "fasten"), 39u64, Bool.pick(U64, String.eq(c, "iface"), 40u64, Bool.pick(U64, String.eq(c, "fan"), 41u64, Bool.pick(U64, String.eq(c, "seal"), 42u64, Bool.pick(U64, String.eq(c, "flange"), 43u64, Bool.pick(U64, String.eq(c, "forced"), 44u64, Bool.pick(U64, String.eq(c, "load"), 45u64, Bool.pick(U64, String.eq(c, "solve_sketch"), 46u64, Bool.pick(U64, String.eq(c, "edges"), 47u64, Bool.pick(U64, String.eq(c, "field"), 48u64, 0u64))))))))))))))))))))))))))))))))))))))))))))))))

def apply_parsed(r: S.PS, +path: String, +p: M.Part) -> IO(String):
  S.PS{+ok, +xs} = r
  apply_go(Bool.and(ok, edits_ok(xs)), path, edits(xs, p), cls_go(xs))

def f_or_nan(m: Maybe<&2, F64>) -> F64:
  match m:
    case None{}: F64.nan()
    case Some{v}: v

def tess_pn(m: Maybe<&2, U64>) -> U64:
  match m:
    case None{}: 99u64
    case Some{v}: v

def tess_p_go(+e: Bool, +arg: String) -> U64:
  match e:
    case True{}: 1u64
    case False{}: tess_pn(U64.read(arg))

def tess_p(+arg: String) -> U64:
  tess_p_go(String.eq(arg, ""), arg)

def tess_f(+arg: String, +dflt: F64) -> F64:
  Bool.pick(F64, String.eq(arg, ""), dflt, f_or_nan(S.dec(arg)))

def tess_mx(+arg: String, +dflt: Nat) -> Nat:
  Bool.pick(Nat, String.eq(arg, ""), dflt, U64.to_nat(S.u64_of(S.Sx_a{arg})))

def tess_prof(+arg: String, +dflt: U64) -> U64:
  Bool.pick(U64, String.eq(arg, ""), dflt, Bool.pick(U64, String.eq(arg, "display"), 0u64,
    Bool.pick(U64, String.eq(arg, "manufacturing"), 1u64, 9u64)))

def tess_q_err(+a2: String, +p: U64, +q: M10.Q) -> String:
  Bool.pick(String, Bool.not(U64.is_le(p, M10.q_preset_max())),
    "error invalid-input | tess | why: preset " ++ a2 ++ " needs 0..3" ++
      " | fix: tess NODE OUT [0|1|2|3] [CHORD] [ANGLE] [MAXTRIS] [display|manufacturing]",
  Bool.pick(String, Bool.not(T.tol_pos(M10.q_chord(q))),
    "error invalid-input | tess | why: chord needs a positive finite number" ++
      " | fix: give CHORD in millimetres, or omit it for the preset value",
  Bool.pick(String, Bool.not(T.tol_pos(M10.q_angle(q))),
    "error invalid-input | tess | why: angle needs a positive finite number" ++
      " | fix: give ANGLE in radians, or omit it for the preset value",
  Bool.pick(String, Nat.is_eq(M10.q_max(q), 0n),
    "error invalid-input | tess | why: max-tris needs a positive integer" ++
      " | fix: give MAXTRIS, or omit it for the preset value",
  Bool.pick(String, Bool.not(M10.q_prof_ok(q)),
    "error invalid-input | tess | why: profile needs display or manufacturing" ++
      " | fix: give display or manufacturing, or omit it for the preset value", "")))))

def prof_s(+p: U64) -> String:
  Bool.pick(String, U64.is_eq(p, 1u64), "manufacturing", "display")

def tess_write_ok(t: M10.Tres, +out: String, +q: M10.Q) -> IO(String):
  M10.Tres{ok, +why, obj, +nv, +nt, +est, +chord, +ang, +nsamp} = t
  +msg = "wrote " ++ out ++ " nverts " ++ Nat.show(nv) ++ " ntris " ++ Nat.show(nt) ++
    " est " ++ Nat.show(est) ++ " chord " ++ S.f_show(chord) ++
    " ang " ++ S.f_show(ang) ++ " nsamp " ++ Nat.show(nsamp) ++
    " profile " ++ prof_s(M10.q_prof(q)) ++ " (sampled, not certified)" ++
    Bool.pick(String, String.eq(why, ""), "", " " ++ why)
  do IO<String>:
    w : Unit <- write_chunks(out, obj)
    IO.pure(String, msg)

def tess_fix(open: Bool, +t: M10.Tres, +q: M10.Q) -> String:
  match open:
    case True{}: " | fix: export STEP for exchange; the listed faces (indices as in faces NODE) left open edges in the mesh, a tessellator defect to report with the design"
    case False{}: " | est " ++ Nat.show(M10.tres_est(t)) ++ " max " ++ Nat.show(M10.q_max(q)) ++ " | fix: coarsen quality (preset 0, larger chord/angle) or raise max-tris"

def tess_write_go(+ok: Bool, +t: M10.Tres, +out: String, +id: U64, +q: M10.Q) -> IO(String):
  match ok:
    case True{}: tess_write_ok(t, out, q)
    case False{}: IO.pure(String, "refused " ++ M10.tres_why(t) ++ " | tess @ node " ++ U64.show(id) ++
      tess_fix(String.starts_with(M10.tres_why(t), "tess-mesh-not-closed"), t, q))

def tess_write(+t: M10.Tres, +out: String, +id: U64, +q: M10.Q) -> IO(String):
  tess_write_go(M10.tres_ok_of(t), t, out, id, q)

def stl_tp_fs(ts: List<&2, TS.Tri>, +acc: List<&2, MO.MO_F>) -> List<&2, MO.MO_F>:
  match ts:
    case []: List.reverse(&2, MO.MO_F, acc)
    case +t <> r:
      TS.Tri{+a, +b, +c} = t
      stl_tp_fs(r, MO.MO_F{True{}, a, b, c} <> acc)

def tess_bmesh_fin(t: M10.Tres, +m: TS.TPM, +out: String, +q: M10.Q) -> IO(String):
  M10.Tres{ok, +why, obj, +nv, +nt, +est, +chord, +ang, +nsamp} = t
  +msg = "wrote " ++ out ++ " nverts " ++ Nat.show(nv) ++ " ntris " ++ Nat.show(nt) ++
    " est " ++ Nat.show(est) ++ " chord " ++ S.f_show(chord) ++
    " ang " ++ S.f_show(ang) ++ " nsamp " ++ Nat.show(nsamp) ++
    " profile " ++ prof_s(M10.q_prof(q)) ++ " format bmesh1 (sampled, not certified)" ++
    Bool.pick(String, String.eq(why, ""), "", " " ++ why)
  do IO<String>:
    w : Unit <- write_buf_chunks(out, MO.mo_bmesh_bufs(TS.tp_ps(m), stl_tp_fs(TS.tp_ts(m), [])))
    IO.pure(String, msg)

def tess_bmesh_go(+ok: Bool, +m: TS.TPM, +out: String, +id: U64, +q: M10.Q) -> IO(String):
  match ok:
    case True{}: tess_bmesh_fin(TS.tp_t(m), m, out, q)
    case False{}: tess_write_go(False{}, TS.tp_t(m), out, id, q)

def tess_write_buf_ok(t: M10.Tres, bufs: List<&2, ByteBuf>, +out: String, +q: M10.Q) -> IO(String):
  M10.Tres{ok, +why, obj, +nv, +nt, +est, +chord, +ang, +nsamp} = t
  +msg = "wrote " ++ out ++ " nverts " ++ Nat.show(nv) ++ " ntris " ++ Nat.show(nt) ++
    " est " ++ Nat.show(est) ++ " chord " ++ S.f_show(chord) ++
    " ang " ++ S.f_show(ang) ++ " nsamp " ++ Nat.show(nsamp) ++
    " profile " ++ prof_s(M10.q_prof(q)) ++ " (sampled, not certified)" ++
    Bool.pick(String, String.eq(why, ""), "", " " ++ why)
  do IO<String>:
    w : Unit <- write_buf_chunks(out, bufs)
    IO.pure(String, msg)

def tess_write_buf_go(+ok: Bool, +t: M10.Tres, bufs: List<&2, ByteBuf>, +out: String, +id: U64, +q: M10.Q) -> IO(String):
  match ok:
    case True{}: tess_write_buf_ok(t, bufs, out, q)
    case False{}: tess_write_go(False{}, t, out, id, q)

def tess_write_buf(r: TS.TresB, +out: String, +id: U64, +q: M10.Q) -> IO(String):
  TS.TresB{+t, bufs} = r
  tess_write_buf_go(M10.tres_ok_of(t), t, bufs, out, id, q)

def tess_pick(is_bm: Bool, +b: M.Body, +out: String, +id: U64, +q: M10.Q) -> IO(String):
  match is_bm:
    case True{}:
      +m = TS.body_mesh(b, q)
      tess_bmesh_go(M10.tres_ok_of(TS.tp_t(m)), m, out, id, q)
    case False{}: tess_write_buf(TS.body_q_buf(b, q), out, id, q)

def tess_out(r: M.NR, +out: String, +id: U64, +q: M10.Q) -> IO(String):
  match r:
    case M.NR_err{k, d}: IO.pure(String, "error: node failed; nothing tessellated" ++ M.nr_why(k, d))
    case M.NR_ok{+b, fx}: tess_pick(String.ends_with(out, ".bmesh"), b, out, id, q)

def tess_with(+bad: Bool, r: M.NR, +out: String, +id: U64, +a2: String, +p: U64, +q: M10.Q) -> IO(String):
  match bad:
    case True{}: IO.pure(String, tess_q_err(a2, p, q))
    case False{}: tess_out(r, out, id, q)

def tess_args(r: M.NR, +out: String, +id: U64, +a2: String, +a3: String, +a4: String, +a5: String, +a6: String) -> IO(String):
  +p = tess_p(a2)
  +base = M10.q_preset(p)
  +q = M10.q_mk(tess_f(a3, M10.q_chord(base)), tess_f(a4, M10.q_angle(base)), tess_mx(a5, M10.q_max(base)),
    tess_prof(a6, M10.q_prof(base)))
  tess_with(Bool.not(String.eq(tess_q_err(a2, p, q), "")), r, out, id, a2, p, q)

def f_arg(+xs: List<&2, String>, +i: Nat) -> F64:
  f_or_nan(S.dec(S.arg_at(xs, i)))

def bal_grade(m: Maybe<&2, M.Grade>, +b: M.Body, +p: List<&2, I.I>, +d: List<&2, I.I>, +rpm: F64, +g: F64) -> String:
  match m:
    case None{}: "error invalid-input | balance | why: node-has-no-material | fix: declare (material NODE GRADE DENSITY CTE)"
    case Some{+x}:
      M.Gr{+n, +gr, +rho, +cte, e, nu} = x
      K3M.bal_s(b, rho, p, d, rpm, g)

def bal_node(r: M.NR, +m: Maybe<&2, M.Grade>, +p: List<&2, I.I>, +d: List<&2, I.I>, +rpm: F64, +g: F64) -> String:
  match r:
    case M.NR_err{k, dg}: "error: node failed; nothing balanced" ++ M.nr_why(k, dg)
    case M.NR_ok{+b, fx}: Bool.pick(String, M.bd_open(b), "refused balance-needs-solid | balance | fix: thicken-open the shell to a solid first",
      bal_grade(m, b, p, d, rpm, g))

def bal_args(+ok: Bool, +p: M.Part, +n: U64, +pt: List<&2, I.I>, +dx: F64, +dy: F64, +dz: F64, +rpm: F64, +g: F64, +old: List<&2, M.CE>) -> String:
  M.Pt{+ps, +ns, +ms, +ts, pts, asms, tgs} = p
  +l = F64.sqrt(F64.add(F64.add(F64.mul(dx, dx), F64.mul(dy, dy)), F64.mul(dz, dz)))
  Bool.pick(String, Bool.and(ok, F64.is_lt(0.0f64, l)),
    bal_node(node_res(M.ev_for(p, [n], old), n), KM.mat_of(ms, ns, n), pt, [I.ipt(F64.div(dx, l)), I.ipt(F64.div(dy, l)), I.ipt(F64.div(dz, l))], rpm, g),
    "error invalid-input | balance | why: needs NODE PX PY PZ DX DY DZ RPM G with a non-zero axis, RPM > 0 and G > 0 | fix: correct the arguments")

def fin_all_zz(xs: List<&2, F64>, zz: Bool) -> Bool:
  match xs:
    case []: zz
    case +x <> t:
      match zz:
        case False{}: False{}
        case True{}: fin_all_zz(t, F64.is_eq(x, x))

def fin_all(xs: List<&2, F64>) -> Bool:
  fin_all_zz(xs, True{})

def bal_out(+p: M.Part, +xs: List<&2, String>, +old: List<&2, M.CE>) -> String:
  +rpm = f_arg(xs, 7n)
  +g = f_arg(xs, 8n)
  +fin = fin_all([f_arg(xs, 1n), f_arg(xs, 2n), f_arg(xs, 3n), f_arg(xs, 4n), f_arg(xs, 5n), f_arg(xs, 6n)])
  bal_args(Bool.and(fin, Bool.and(F64.is_lt(0.0f64, rpm), F64.is_lt(0.0f64, g))), p, S.u64_of(S.Sx_a{S.arg_at(xs, 0n)}),
    [I.ipt(f_arg(xs, 1n)), I.ipt(f_arg(xs, 2n)), I.ipt(f_arg(xs, 3n))], f_arg(xs, 4n), f_arg(xs, 5n), f_arg(xs, 6n), rpm, g, old)

def pt_iv(+p: V.Point) -> List<&2, I.I>:
  [I.ipt(V.pt_x(p)), I.ipt(V.pt_y(p)), I.ipt(V.pt_z(p))]

def dr_iv(+d: V.Dir) -> List<&2, I.I>:
  [I.ipt(V.dr_x(d)), I.ipt(V.dr_y(d)), I.ipt(V.dr_z(d))]

def mach_placed(+b: M.Body) -> Ty.Brep:
  +pl = M.bd_pl(b)
  BO.xf_brep(M.pl_m(pl), M.pl_tx(pl), M.pl_ty(pl), M.pl_tz(pl), M.bd_brep(b))

def fe_run(kind: U64, +b: M.Body, +h: F64, +e: F64, +nu: F64, +rt: F64, +c: K3S.CL, +k: Nat, +w: F64, +ld: K3S.LD) -> String:
  match kind:
    case 3u64: K3S.load_s(SOL.fds_of(mach_placed(b)), h, e, nu, rt, c, ld)
    case 1u64: K3S.modes_s(SOL.fds_of(mach_placed(b)), h, e, nu, rt, c, k, w, K3S.ld_fld(ld))
    case 2u64: K3S.forced_s(SOL.fds_of(mach_placed(b)), h, e, nu, rt, c, k, w)
    case _: K3S.spin_s(SOL.fds_of(mach_placed(b)), h, e, nu, rt, c, w, K3M.even(b, pt_iv(K3S.cl_p(c)), dr_iv(K3S.cl_d(c))))

def fe_el(ok: Bool, +kind: U64, +b: M.Body, +h: F64, +e: F64, +nu: F64, +rt: F64, +c: K3S.CL, +k: Nat, +w: F64, +ld: K3S.LD, +verb: String) -> String:
  match ok:
    case True{}: fe_run(kind, b, h, e, nu, rt, c, k, w, ld)
    case False{}: "error invalid-input | " ++ verb ++ " | why: material-lacks-elastic-constants | fix: declare (material NODE GRADE DENSITY CTE E NU) with E in MPa"

def fe_grade(m: Maybe<&2, M.Grade>, +b: M.Body, +kind: U64, +c: K3S.CL, +k: Nat, +h: F64, +w: F64, +ld: K3S.LD, +verb: String) -> String:
  match m:
    case None{}: "error invalid-input | " ++ verb ++ " | why: node-has-no-material | fix: declare (material NODE GRADE DENSITY CTE E NU)"
    case Some{+x}:
      M.Gr{n, gr, +rho, cte, +e, +nu} = x
      fe_el(F64.is_eq(e, e), kind, b, h, e, nu, F64.mul(rho, 1.0e-12f64), c, k, w, ld, verb)

def fe_open(op: Bool, +m: Maybe<&2, M.Grade>, +b: M.Body, +kind: U64, +c: K3S.CL, +k: Nat, +h: F64, +w: F64, +ld: K3S.LD, +verb: String) -> String:
  match op:
    case True{}: "refused " ++ verb ++ "-needs-solid | " ++ verb ++ " | fix: thicken-open the shell to a solid first"
    case False{}: fe_grade(m, b, kind, c, k, h, w, ld, verb)

def fe_node(r: M.NR, +m: Maybe<&2, M.Grade>, +kind: U64, +c: K3S.CL, +k: Nat, +h: F64, +w: F64, +ld: K3S.LD, +verb: String) -> String:
  match r:
    case M.NR_err{kd, dg}: "error: node failed; nothing analysed" ++ M.nr_why(kd, dg)
    case M.NR_ok{+b, fx}: fe_open(M.bd_open(b), m, b, kind, c, k, h, w, ld, verb)

def fe_args(ok: Bool, +p: M.Part, +n: U64, +kind: U64, +c: K3S.CL, +k: Nat, +h: F64, +w: F64, +ld: K3S.LD, +verb: String, +use: String, +old: List<&2, M.CE>) -> String:
  match ok:
    case True{}:
      M.Pt{ps, +ns, +ms, ts, pts, asms, tgs} = p
      fe_node(node_res(M.ev_for(p, [n], old), n), KM.mat_of(ms, ns, n), kind, c, k, h, w, ld, verb)
    case False{}: "error invalid-input | " ++ verb ++ " | why: needs " ++ use ++ " | fix: correct the arguments"

def cl_of(+on: Bool, +xs: List<&2, String>, +i: Nat, +pl: Bool, +rg: List<&2, V.Point>) -> K3S.CL:
  +dx = f_arg(xs, Nat.add(i, 3n))
  +dy = f_arg(xs, Nat.add(i, 4n))
  +dz = f_arg(xs, Nat.add(i, 5n))
  +l = F64.sqrt(F64.add(F64.add(F64.mul(dx, dx), F64.mul(dy, dy)), F64.mul(dz, dz)))
  K3S.CL{on, V.Pt{f_arg(xs, i), f_arg(xs, Nat.add(i, 1n)), f_arg(xs, Nat.add(i, 2n))}, V.Dr{F64.div(dx, l), F64.div(dy, l), F64.div(dz, l)},
    f_arg(xs, Nat.add(i, 6n)), pl, rg}

def nums_from(xs: List<&2, String>, +i: Nat) -> List<&2, F64>:
  match xs:
    case []: []
    case +x <> t:
      match i:
        case 0n: f_or_nan(S.dec(x)) <> nums_from(t, 0n)
        case 1n+j: nums_from(t, j)

def pts_of(xs: List<&2, F64>, +r: F64, odd: Bool) -> List<&2, V.Point>:
  match xs odd:
    case [] _: []
    case +x <> t True{}: V.Pt{r, x, 0.0f64} <> pts_of(t, 0.0f64, False{})
    case +x <> t False{}: pts_of(t, x, True{})

def rg_valid(+ns: List<&2, F64>, +xs: List<&2, String>) -> Bool:
  +m = List.length(&2, F64, ns)
  +dx = f_arg(xs, 8n)
  +dy = f_arg(xs, 9n)
  +dz = f_arg(xs, 10n)
  Bool.and(Bool.and(Nat.is_le(6n, m), Nat.is_eq(Nat.mod(m, 2n), 0n)),
    Bool.and(Bool.and(fin_all(ns), fin_all([f_arg(xs, 4n), f_arg(xs, 5n), f_arg(xs, 6n), f_arg(xs, 7n), dx, dy, dz])),
      Bool.and(F64.is_le(0.0f64, f_arg(xs, 4n)), F64.is_lt(0.0f64, F64.add(F64.add(F64.mul(dx, dx), F64.mul(dy, dy)), F64.mul(dz, dz))))))

def cl_valid(+xs: List<&2, String>, +i: Nat, +r0: Bool) -> Bool:
  +dx = f_arg(xs, Nat.add(i, 3n))
  +dy = f_arg(xs, Nat.add(i, 4n))
  +dz = f_arg(xs, Nat.add(i, 5n))
  Bool.and(fin_all([f_arg(xs, i), f_arg(xs, Nat.add(i, 1n)), f_arg(xs, Nat.add(i, 2n)), dx, dy, dz, f_arg(xs, Nat.add(i, 6n))]),
    Bool.and(F64.is_lt(0.0f64, F64.add(F64.add(F64.mul(dx, dx), F64.mul(dy, dy)), F64.mul(dz, dz))),
      Bool.or(F64.is_lt(0.0f64, f_arg(xs, Nat.add(i, 6n))), Bool.and(r0, F64.is_eq(f_arg(xs, Nat.add(i, 6n)), 0.0f64)))))

def ld0(+fld: Bool) -> K3S.LD:
  K3S.LD{V.Dr{0.0f64, 0.0f64, 0.0f64}, V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Pt{0.0f64, 0.0f64, 0.0f64}, fld}

def load_out(+p: M.Part, +xs: List<&2, String>, +old: List<&2, M.CE>, +fld: Bool) -> String:
  +na = List.length(&2, String, xs)
  +pl = String.eq(S.arg_at(xs, 11n), "plane")
  +re = String.eq(S.arg_at(xs, 11n), "region")
  +c0 = Bool.pick(Nat, Bool.or(pl, re), 12n, 11n)
  +ns = Bool.pick(List<&2, F64>, re, nums_from(xs, 18n), [])
  +h = f_arg(xs, 1n)
  +box = {[f_arg(xs, 2n), f_arg(xs, 3n), f_arg(xs, 4n), f_arg(xs, 5n), f_arg(xs, 6n), f_arg(xs, 7n), f_arg(xs, 8n), f_arg(xs, 9n), f_arg(xs, 10n)] : List<&2, F64>}
  +ok = Bool.and(Bool.and(F64.is_lt(0.0f64, h), fin_all(box)),
    Bool.pick(Bool, re, Bool.and(Bool.and(Nat.is_le(6n, List.length(&2, F64, ns)), Nat.is_eq(Nat.mod(List.length(&2, F64, ns), 2n), 0n)), Bool.and(fin_all(ns), cl_valid(xs, 12n, True{}))),
      Bool.and(Nat.is_eq(na, Bool.pick(Nat, pl, 19n, 18n)), cl_valid(xs, c0, False{}))))
  fe_args(ok, p, S.u64_of(S.Sx_a{S.arg_at(xs, 0n)}), 3u64, cl_of(True{}, xs, c0, pl, pts_of(ns, 0.0f64, False{})), 0n, h, 0.0f64,
    K3S.LD{V.Dr{f_arg(xs, 2n), f_arg(xs, 3n), f_arg(xs, 4n)}, V.Pt{f_arg(xs, 5n), f_arg(xs, 6n), f_arg(xs, 7n)}, V.Pt{f_arg(xs, 8n), f_arg(xs, 9n), f_arg(xs, 10n)}, fld},
    "load", "NODE H FX FY FZ X0 Y0 Z0 X1 Y1 Z1 then a clamp: PX PY PZ DX DY DZ R (nodes within R of the axis), plane PX PY PZ NX NY NZ R (nodes within R of the plane) or region PX PY PZ DX DY DZ R0 A0 R1 A1 R2 A2 ... (nodes inside the polygon of radius from the axis and position along it); the force (FX, FY, FZ) in N is spread as a uniform traction over the boundary triangles whose centroid lies in the box, H > 0", old)

def modes_out(+p: M.Part, +xs: List<&2, String>, +old: List<&2, M.CE>, +verb: String, +fld: Bool) -> String:
  +na = List.length(&2, String, xs)
  +pl = String.eq(S.arg_at(xs, 3n), "plane")
  +re = String.eq(S.arg_at(xs, 3n), "region")
  +on = Nat.is_le(10n, na)
  +k = U64.to_nat(S.u64_of(S.Sx_a{S.arg_at(xs, 1n)}))
  +h = f_arg(xs, 2n)
  +c0 = Bool.pick(Nat, re, 5n, Bool.pick(Nat, pl, 4n, 3n))
  +ns = Bool.pick(List<&2, F64>, re, nums_from(xs, 11n), [])
  +rpm = Bool.pick(F64, re, f_arg(xs, 4n), Bool.pick(F64, Bool.and(Bool.not(pl), Nat.is_eq(na, 11n)), f_arg(xs, 10n), 0.0f64))
  +ok = Bool.and(Bool.and(Bool.and(Nat.is_lt(0n, k), Nat.is_le(k, 40n)), F64.is_lt(0.0f64, h)),
    Bool.pick(Bool, re, rg_valid(ns, xs), Bool.and(Bool.or(Bool.not(on), cl_valid(xs, c0, False{})), Bool.or(Bool.or(pl, Nat.is_lt(na, 11n)), F64.is_lt(0.0f64, rpm)))))
  +shape = Bool.or(re, Bool.or(Nat.is_eq(na, 3n), Bool.or(Nat.is_eq(na, 10n), Nat.is_eq(na, 11n))))
  fe_args(Bool.and(ok, shape), p, S.u64_of(S.Sx_a{S.arg_at(xs, 0n)}), Bool.pick(U64, String.eq(verb, "forced"), 2u64, 1u64),
    cl_of(on, xs, c0, pl, pts_of(ns, 0.0f64, False{})), k, h, F64.div(F64.mul(rpm, 6.283185307179586f64), 60.0f64), ld0(fld),
    verb, "NODE K H [PX PY PZ DX DY DZ R [RPM]] or NODE K H plane PX PY PZ NX NY NZ R or NODE K H region RPM PX PY PZ DX DY DZ R0 A0 R1 A1 R2 A2 ... (held inside the polygon of radius from the axis and axial position along it, at least three vertices, RPM 0 for a still part), with 1 <= K <= 40, H > 0, a non-zero axis or normal, R > 0 and RPM > 0", old)

def rest_of(xs: List<&2, String>) -> List<&2, String>:
  match xs:
    case []: []
    case x <> +t: t

def field_out(+p: M.Part, +xs: List<&2, String>, +old: List<&2, M.CE>) -> String:
  +of = S.arg_at(xs, 0n)
  +t = rest_of(xs)
  Bool.pick(String, String.eq(of, "load"), load_out(p, t, old, True{}), Bool.pick(String, String.eq(of, "modes"), modes_out(p, t, old, "modes", True{}),
    "error invalid-input | field | why: needs load or modes and then the arguments of that command | fix: correct the arguments"))

def spin_out(+p: M.Part, +xs: List<&2, String>, +old: List<&2, M.CE>) -> String:
  +rpm = f_arg(xs, 1n)
  +h = f_arg(xs, 2n)
  +ok = Bool.and(Nat.is_eq(List.length(&2, String, xs), 10n), Bool.and(Bool.and(F64.is_lt(0.0f64, rpm), F64.is_lt(0.0f64, h)), cl_valid(xs, 3n, True{})))
  fe_args(ok, p, S.u64_of(S.Sx_a{S.arg_at(xs, 0n)}), 0u64, cl_of(F64.is_lt(0.0f64, f_arg(xs, 9n)), xs, 3n, False{}, []), 0n, h, F64.div(F64.mul(rpm, 6.283185307179586f64), 60.0f64), ld0(False{}),
    "spin", "NODE RPM H PX PY PZ DX DY DZ R with RPM > 0, H > 0, a non-zero axis and a clamp radius R > 0 about it (R = 0 spins a free, balanced part)", old)

def mach_open(op: Bool, +b: M.Body, +t: K3X.TL, +five: Bool, +ns: Nat) -> String:
  match op:
    case True{}: "refused machine-needs-solid | machine | fix: thicken-open the shell to a solid first"
    case False{}: K3X.machine(mach_placed(b), t, five, ns)

def mach_node(r: M.NR, +t: K3X.TL, +five: Bool, +ns: Nat) -> String:
  match r:
    case M.NR_err{kd, dg}: "error: node failed; nothing analysed" ++ M.nr_why(kd, dg)
    case M.NR_ok{+b, fx}: mach_open(M.bd_open(b), b, t, five, ns)

def mach_args(ok: Bool, +p: M.Part, +n: U64, +t: K3X.TL, +five: Bool, +ns: Nat, +old: List<&2, M.CE>) -> String:
  match ok:
    case True{}: mach_node(node_res(M.ev_for(p, [n], old), n), t, five, ns)
    case False{}: "error invalid-input | machine | why: needs NODE D FL HD HL AXES NS: ball diameter D > 0, flute length FL > 0, holder diameter HD > 0 and length HL > 0, AXES 3 or 5, 1 <= NS <= 8 samples per face side | fix: correct the arguments"

def sc_sp(n: Nat, xs: List<&2, String>) -> List<&2, List<&2, String>>:
  match n:
    case 0n: []
    case 1n+(+m):
      match xs:
        case []: []
        case +h <> +t: [S.arg_at(h <> t, 0n), S.arg_at(h <> t, 1n), S.arg_at(h <> t, 2n), S.arg_at(h <> t, 3n), S.arg_at(h <> t, 4n),
          S.arg_at(h <> t, 5n), S.arg_at(h <> t, 6n), S.arg_at(h <> t, 7n), S.arg_at(h <> t, 8n)] <> sc_sp(m, arg_drop(h <> t, 9n))

def sc_specs(+xs: List<&2, String>) -> List<&2, List<&2, String>>:
  sc_sp(List.length(&2, String, xs), xs)

def sc_ref_id_m(m: Maybe<&2, U64>, +s: String) -> U64:
  match m:
    case Some{id}: id
    case None{}: S.u64_of(S.Sx_a{s})

def sc_ref_id(+pts: List<&2, M.PartRef>, +s: String) -> U64:
  sc_ref_id_m(M.pr_find(pts, s), s)

def sc_ids(+pts: List<&2, M.PartRef>, xs: List<&2, List<&2, String>>) -> List<&2, U64>:
  match xs:
    case []: []
    case +h <> t: sc_ref_id(pts, S.arg_at(h, 1n)) <> sc_ids(pts, t)

def sc_num(+s: String) -> String:
  S.f_show(f_or_nan(S.dec(s)))

def sc_json_id(+sp: List<&2, String>, +id: U64, +nt: Nat) -> String:
  "{\"name\":\"" ++ S.arg_at(sp, 0n) ++ "\",\"mesh\":\"" ++ S.arg_at(sp, 0n) ++ ".obj\",\"node\":" ++ U64.show(id) ++
    ",\"color\":[" ++ sc_num(S.arg_at(sp, 2n)) ++ "," ++ sc_num(S.arg_at(sp, 3n)) ++ "," ++ sc_num(S.arg_at(sp, 4n)) ++
    "],\"rotor\":" ++ sc_num(S.arg_at(sp, 5n)) ++ ",\"explode\":[" ++ sc_num(S.arg_at(sp, 6n)) ++ "," ++ sc_num(S.arg_at(sp, 7n)) ++ "," ++
    sc_num(S.arg_at(sp, 8n)) ++ "],\"tris\":" ++ Nat.show(nt) ++ "}"

def sc_json(+sp: List<&2, String>, +nt: Nat) -> String:
  sc_json_id(sp, S.u64_of(S.Sx_a{S.arg_at(sp, 1n)}), nt)

def bufs_ne_zz(xs: List<&2, ByteBuf>, zz: Bool) -> Bool:
  match xs:
    case []: zz
    case +h <> t:
      match zz:
        case True{}: True{}
        case False{}: bufs_ne_zz(t, U32.is_gt(ByteBuf.len(h), 0))

def bufs_nonempty(xs: List<&2, ByteBuf>) -> Bool:
  bufs_ne_zz(xs, False{})

def sc_open_b(show: Bool, +t: M10.Tres, bufs: List<&2, ByteBuf>, +out: String, +sp: List<&2, String>, +id: U64) -> IO(String):
  match show:
    case False{}: IO.pure(String, "!" ++ S.arg_at(sp, 0n) ++ " refused " ++ M10.tres_why(t))
    case True{}:
      +js = sc_json_id(sp, id, M10.tres_nt(t))
      do IO<String>:
        w : Unit <- write_buf_chunks(out, bufs)
        IO.pure(String, String.take(js, Nat.sub(String.length(js), 1n)) ++ ",\"open\":true}")

def sc_tw_b(ok: Bool, +t: M10.Tres, +bufs: List<&2, ByteBuf>, +out: String, +sp: List<&2, String>, +id: U64) -> IO(String):
  match ok:
    case False{}: sc_open_b(Bool.and(String.starts_with(M10.tres_why(t), "tess-mesh-not-closed"), bufs_nonempty(bufs)), t, bufs, out, sp, id)
    case True{}:
      do IO<String>:
        w : Unit <- write_buf_chunks(out, bufs)
        IO.pure(String, sc_json_id(sp, id, M10.tres_nt(t)))

def sc_one_b(r: TS.TresB, +out: String, +sp: List<&2, String>, +id: U64) -> IO(String):
  TS.TresB{+t, +bufs} = r
  sc_tw_b(M10.tres_ok_of(t), t, bufs, out, sp, id)

def sc_one(r: M.NR, +dir: String, +sp: List<&2, String>, +id: U64, +q: M10.Q) -> IO(String):
  match r:
    case M.NR_err{k, d}: IO.pure(String, "!" ++ S.arg_at(sp, 0n) ++ " node failed" ++ M.nr_why(k, d))
    case M.NR_ok{+b, fx}: sc_one_b(TS.body_q_buf(b, q), dir ++ "/" ++ S.arg_at(sp, 0n) ++ ".obj", sp, id)

def sc_bad(+xs: List<&2, String>) -> String:
  match xs:
    case []: ""
    case +h <> t: Bool.pick(String, String.starts_with(h, "!"), String.drop(h, 1n) ++ "; ", "") ++ sc_bad(t)

def sc_good(+xs: List<&2, String>, +first: Bool) -> String:
  match xs:
    case []: ""
    case +h <> t:
      +bad = String.starts_with(h, "!")
      Bool.pick(String, bad, "", Bool.pick(String, first, "", ",
") ++ h) ++ sc_good(t, Bool.and(first, bad))

def sc_all(xs: List<&2, List<&2, String>>, +pts: List<&2, M.PartRef>, +cs: List<&2, M.CE>, +dir: String, +q: M10.Q) -> IO(List<&2, String>):
  match xs:
    case []: IO.pure(List<&2, String>, [])
    case +h <> t:
      +id = sc_ref_id(pts, S.arg_at(h, 1n))
      do IO<List<&2, String>>:
        a : String <- sc_one(node_res(cs, id), dir, h, id, q)
        r : List<&2, String> <- sc_all(t, pts, cs, dir, q)
        IO.pure(List<&2, String>, a <> r)

def sc_fin(+dir: String, +title: String, +es: List<&2, String>) -> IO(String):
  do IO<String>:
    w : Unit <- write_file(dir ++ "/scene.json", "{\"name\":\"" ++ title ++ "\",\"subtitle\":\"BendCAD scene\",\"parts\":[
" ++ sc_good(es, True{}) ++ "
]}
")
    IO.pure(String, "wrote " ++ dir ++ "/scene.json parts " ++ Nat.show(List.length(&2, String, es)) ++
      Bool.pick(String, String.eq(sc_bad(es), ""), "", " | refused: " ++ sc_bad(es)))

def sc_pal_m(m: Nat) -> List<&2, String>:
  match m:
    case 0n: ["0.68", "0.74", "0.80"]
    case 1n: ["0.82", "0.62", "0.42"]
    case 2n: ["0.48", "0.72", "0.56"]
    case 3n: ["0.78", "0.52", "0.52"]
    case 4n: ["0.64", "0.58", "0.78"]
    case _: ["0.76", "0.74", "0.48"]

def sc_pal(+k: Nat) -> List<&2, String>:
  sc_pal_m(Nat.mod(k, 6n))

def sc_ins_all(xs: List<&2, AS.IN>, +k: Nat, +dir: String, +q: M10.Q) -> IO(List<&2, String>):
  match xs:
    case []: IO.pure(List<&2, String>, [])
    case +h <> t:
      +c = sc_pal(k)
      +id = KA.in_node(h)
      +sp = {[AS.in_name(h), U64.show(id), S.arg_at(c, 0n), S.arg_at(c, 1n), S.arg_at(c, 2n), "0", "0", "0", "0"] : List<&2, String>}
      do IO<List<&2, String>>:
        a : String <- sc_one(AS.in_nr(h), dir, sp, id, q)
        r : List<&2, String> <- sc_ins_all(t, Nat.add(k, 1n), dir, q)
        IO.pure(List<&2, String>, a <> r)

def sc_asm_sol(+s: AS.AS, +a: AS.Asm, +cs: List<&2, M.CE>, +dir: String, +title: String, +q: M10.Q) -> IO(String):
  match s:
    case AS.AS_conf{+ids, +res}: IO.pure(String, AS.conf_rep(a, ids, res))
    case AS.AS_ok{+sx, +dof, +red, +res}:
      do IO<String>:
        es : List<&2, String> <- sc_ins_all(AS.place_all(AS.asm_insts(a), sx, cs, 0n), 0n, dir, q)
        sc_fin(dir, title, es)

def sc_asm_ok(ok: Bool, +e: String, +a: AS.Asm, +cs: List<&2, M.CE>, +dir: String, +title: String, +q: M10.Q) -> IO(String):
  match ok:
    case False{}: IO.pure(String, e)
    case True{}: sc_asm_sol(AS.asm_solve(a, cs), a, cs, dir, title, q)

def sc_asm_ar(ar: AS.AR, +p: M.Part, +dir: String, +title: String, +q: M10.Q, +old: List<&2, M.CE>) -> IO(String):
  match ar:
    case AS.AR_err{+why, +fix}: IO.pure(String, "error invalid-input | scene | why: " ++ why ++ " | fix: " ++ fix)
    case AS.AR_ok{+a}:
      +cs = M.ev_for(p, AS.inst_ids(AS.asm_insts(a)), old)
      +e = AS.nodes_err(AS.asm_insts(a), AS.asm_mates(a), cs)
      sc_asm_ok(String.eq(e, ""), e, a, cs, dir, title, q)

def sc_is_asm_3(is3: Bool, +p: M.Part, +a2: String) -> Bool:
  match is3:
    case True{}: KA.is_some_s(M.ad_find(M.pt_asms(p), a2))
    case False{}: False{}

def sc_is_asm_2(is2: Bool, +n: Nat, +p: M.Part, +a2: String) -> Bool:
  match is2:
    case True{}: Nat.is_eq(List.length(&2, M.AsmDef, M.pt_asms(p)), 1n)
    case False{}: sc_is_asm_3(Nat.is_eq(n, 3n), p, a2)

def sc_is_asm_1(flag: Bool, +n: Nat, +p: M.Part, +a2: String) -> Bool:
  match flag:
    case True{}: True{}
    case False{}: sc_is_asm_2(Nat.is_eq(n, 2n), n, p, a2)

def sc_is_asm(+p: M.Part, +rest: List<&2, String>) -> Bool:
  +n = List.length(&2, String, rest)
  +a2 = S.arg_at(rest, 2n)
  sc_is_asm_1(String.eq(a2, "--asm"), n, p, a2)

def sc_asm_toks_go(isflag: Bool, +rest: List<&2, String>) -> List<&2, String>:
  match isflag:
    case True{}: arg_drop(rest, 3n)
    case False{}: arg_drop(rest, 2n)

def sc_asm_toks(+rest: List<&2, String>) -> List<&2, String>:
  sc_asm_toks_go(String.eq(S.arg_at(rest, 2n), "--asm"), rest)

def sc_io_go(isasm: Bool, +p: M.Part, +rest: List<&2, String>, +old: List<&2, M.CE>) -> IO(String):
  match isasm:
    case True{}: sc_asm_ar(AS.asm_parse_for(p, sc_asm_toks(rest)), p, S.arg_at(rest, 0n), S.arg_at(rest, 1n), M10.q_preset(2u64), old)
    case False{}:
      +dir = S.arg_at(rest, 0n)
      +title = S.arg_at(rest, 1n)
      +sp = sc_specs(arg_drop(rest, 2n))
      +pts = M.pt_pts(p)
      do IO<String>:
        es : List<&2, String> <- sc_all(sp, pts, M.ev_for(p, sc_ids(pts, sp), old), dir, M10.q_preset(2u64))
        sc_fin(dir, title, es)

def scene_io(+p: M.Part, +rest: List<&2, String>, +old: List<&2, M.CE>) -> IO(String):
  sc_io_go(sc_is_asm(p, rest), p, rest, old)

def mach_out(+p: M.Part, +xs: List<&2, String>, +old: List<&2, M.CE>) -> String:
  +d = f_arg(xs, 1n)
  +fl = f_arg(xs, 2n)
  +hd = f_arg(xs, 3n)
  +hl = f_arg(xs, 4n)
  +ax = S.u64_of(S.Sx_a{S.arg_at(xs, 5n)})
  +ns = U64.to_nat(S.u64_of(S.Sx_a{S.arg_at(xs, 6n)}))
  +ok = Bool.and(Bool.and(Nat.is_eq(List.length(&2, String, xs), 7n), fin_all([d, fl, hd, hl])),
    Bool.and(Bool.and(Bool.and(F64.is_lt(0.0f64, d), F64.is_lt(0.0f64, fl)), Bool.and(F64.is_lt(0.0f64, hd), F64.is_lt(0.0f64, hl))),
      Bool.and(Bool.or(U64.is_eq(ax, 3u64), U64.is_eq(ax, 5u64)), Bool.and(Nat.is_lt(0n, ns), Nat.is_le(ns, 8n)))))
  mach_args(ok, p, S.u64_of(S.Sx_a{S.arg_at(xs, 0n)}), K3X.TL{F64.mul(0.5f64, d), fl, F64.mul(0.5f64, hd), hl}, U64.is_eq(ax, 5u64), ns, old)

def draw_write(+w: Bool, +d: DW.Dw, +out: String, +id: U64) -> IO(String):
  match w:
    case True{}:
      do IO<String>:
        u : Unit <- write_file(out, DW.dw_s(d))
        IO.pure(String, "wrote " ++ out ++ " drawing node " ++ U64.show(id) ++ " views FRONT TOP LEFT (ISO first-angle) segments visible=" ++ Nat.show(DW.dw_nv(d)) ++
          " hidden=" ++ Nat.show(DW.dw_nh(d)) ++ " threads=" ++ Nat.show(DW.dw_nt(d)) ++ " (ISO 6410-1 conventional) format DXF R12 layers VISIBLE HIDDEN THIN DIM TEXT CENTER sizes from the certified box, holes, bores, shafts and threads tagged and listed from their exact faces; edges sampled and silhouettes taken from a closed mesh, both within chord 0.05 mm, hidden-line depth tolerance 0.1 mm")
    case False{}: IO.pure(String, "refused " ++ DW.dw_why(d) ++ " | drawing | fix: report the design; the mesh behind the views must close")

def make_mw(m: Maybe<&2, M.Grade>) -> String:
  match m:
    case None{}: "this part has no material; bind one with (material NODE GRADE)"
    case Some{+g}:
      M.Gr{node, +gn, +rho, cte, e, nu} = g
      Bool.pick(String, F64.is_lt(rho, 3000.0f64), "", "this part is " ++ gn)

def make_q(ok: Bool, +pr: String, +b: M.Body, +id: U64, +mw: String) -> String:
  match ok:
    case True{}: MK.make_body(b, id, pr, mw)
    case False{}: "error invalid-input | make @ node " ++ U64.show(id) ++ " | why: make-process-unknown: " ++ pr ++ " | fix: write make NODE mill, make NODE lathe, make NODE fdm or make NODE sla"

def make_p(+pr: String, +b: M.Body, +id: U64, +mw: String) -> String:
  make_q(Bool.or(Bool.or(String.eq(pr, "mill"), String.eq(pr, "lathe")), Bool.or(String.eq(pr, "fdm"), String.eq(pr, "sla"))), pr, b, id, mw)

def make_out(r: M.NR, +pr: String, +id: U64, +mw: String) -> String:
  match r:
    case M.NR_err{k, d}: "error: node failed; nothing to check" ++ M.nr_why(k, d)
    case M.NR_ok{+b, fx}: make_p(pr, b, id, mw)

def draw_out(r: M.NR, +out: String, +id: U64, +es: List<&2, KSD.Ent>) -> IO(String):
  match r:
    case M.NR_err{k, d}: IO.pure(String, "error: node failed; nothing drawn" ++ M.nr_why(k, d))
    case M.NR_ok{+b, fx}:
      +d = HO.draw(b, id, es)
      draw_write(DW.dw_ok(d), d, out, id)

def draw_ev(+p: M.Part, +id: U64, +out: String, +cs: List<&2, M.CE>) -> IO(String):
  draw_out(node_solid(cs, "drawing", id), out, id, KSD.ents_of(p, id, cs))

def draw_q(+p: M.Part, +id: U64, +out: String, +old: List<&2, M.CE>) -> IO(String):
  draw_ev(p, id, out, M.ev_for(p, [id], old))

def step_write_go(+w: Bool, +r: SW.WS, +out: String) -> IO(String):
  match w:
    case True{}:
      do IO<String>:
        u : Unit <- write_file(out, SW.ws_s(r))
        IO.pure(String, "wrote " ++ out ++ " entities " ++ Nat.show(SW.ws_nent(r)) ++ " products " ++
          Nat.show(SW.ws_nprod(r)))
    case False{}: IO.pure(String, "refused " ++ SW.ws_why(r) ++ " | step | fix: keep analytic curves, trim-seg coedges and plane/sphere/cylinder/torus/bezier-patch faces")

def step_out(r: M.NR, +out: String) -> IO(String):
  match r:
    case M.NR_err{k, d}: IO.pure(String, "error: node failed; nothing exported" ++ M.nr_why(k, d))
    case M.NR_ok{+b, fx}:
      +w = SW.sw_ms(b)
      do IO<String>:
        o : String <- step_write_go(SW.ws_ok(w), w, out)
        IO.pure(String, o ++ SW.hx_note(b))

def step_k2(r: M.NR, +p: M.Part, +n: U64, +out: String) -> IO(String):
  match r:
    case M.NR_err{k, d}: IO.pure(String, "error: node failed; nothing exported" ++ M.nr_why(k, d))
    case M.NR_ok{+b, fx}:
      +st = SW.sw_stage(M.bd_brep(b), M.bd_pl(b), 1n)
      +kb = KX.k2_block(KM.mat_of(M.pt_ms(p), M.pt_ns(p), n), KA.part_ts(p), n, SW.er2_n(st))
      +w = SW.sw_wrap42(st, 1n, KX.kb_s(kb), KX.kb_n(kb))
      do IO<String>:
        o : String <- step_write_go(SW.ws_ok(w), w, out)
        IO.pure(String, o ++ SW.hx_note(b))

def is_some_g(m: Maybe<&2, M.Grade>) -> Bool:
  match m:
    case None{}: False{}
    case Some{x}: True{}


def has_k2(+p: M.Part, +n: U64) -> Bool:
  M.Pt{+ps, +ns, +ms, +ts, pts, asms, tgs} = p
  Bool.or(is_some_g(KM.mat_of(ms, ns, n)), KT.th_any(ts, n))


def asm_step_io(+w: KA.AW, +out: String) -> IO(String):
  KA.AW{+ws, +names} = w
  do IO<String>:
    u : String <- step_write_go(SW.ws_ok(ws), ws, out)
    IO.pure(String, u ++ "\ninstances " ++ names)

def asm_k(c14: Bool, +p: M.Part, +rest: List<&2, String>, +old: List<&2, M.CE>) -> String:
  match c14:
    case True{}: AS.asm_go(p, rest, old)
    case False{}: KA.k2_asm(p, rest, old)

def asm_io(+st: Bool, +p: M.Part, +rest: List<&2, String>, +old: List<&2, M.CE>) -> IO(String):
  match st:
    case True{}: asm_step_io(KA.k2_step(p, rest, old), S.arg_at(rest, 1n))
    case False{}: IO.pure(String, asm_k(U64.is_eq(KA.k2_code(S.arg_at(rest, 0n)), 0u64), p, rest, old))

def step_k(k2: Bool, +r: M.NR, +p: M.Part, +n: U64, +out: String) -> IO(String):
  match k2:
    case True{}: step_k2(r, p, n, out)
    case False{}: step_out(r, out)

def step_pick(+p: M.Part, +n: U64, +out: String, +old: List<&2, M.CE>) -> IO(String):
  +r = node_solid(M.ev_for(p, [n], old), "step", n)
  step_k(has_k2(p, n), r, p, n, out)

def arc_write_go(+w: Bool, +e: BL.ES, +out: String) -> IO(String):
  match w:
    case True{}:
      do IO<String>:
        u : Unit <- write_file(out, BL.es_s(e))
        IO.pure(String, "wrote " ++ out ++ " archive " ++ BL.ar_ver())
    case False{}: IO.pure(String, "refused " ++ BL.es_why(e) ++ " | archive | fix: keep analytic curves and plane/sphere/cylinder/torus/bezier-patch faces")

def arc_out_open(+open: Bool, +b: M.Body, +out: String, +lin: String) -> IO(String):
  match open:
    case True{}: IO.pure(String, "refused archive-open-shell-not-in-profile | archive | fix: thicken-open the shell to a solid first")
    case False{}:
      +e = BL.ar_mk("mm", lin, M.bd_brep(b))
      arc_write_go(BL.es_ok_of(e), e, out)

def arc_out(r: M.NR, +out: String, +lin: String) -> IO(String):
  match r:
    case M.NR_err{k, d}: IO.pure(String, "error: node failed; nothing archived" ++ M.nr_why(k, d))
    case M.NR_ok{+b, fx}: arc_out_open(M.bd_open(b), b, out, lin)

law stl_end:
  for w: File & Result<&1, &1, (U32 & String), Unit>
  IO(Unit)

def stl_end(w):
  (f, r) = w
  do IO<Unit>:
    u : Unit <- IO.pass(Unit, r)
    w2 : File & Result<&1, &1, (U32 & String), Unit> <- File.write(f, "endsolid bendcad
")
    write_go(w2)

def stl_write_bufs(xs: List<&2, ByteBuf>, w: File & Result<&1, &1, (U32 & String), Unit>) -> IO(File & Result<&1, &1, (U32 & String), Unit>):
  match xs:
    case []: IO.pure(File & Result<&1, &1, (U32 & String), Unit>, w)
    case x <> t:
      (f, r) = w
      do IO<File & Result<&1, &1, (U32 & String), Unit>>:
        u : Unit <- IO.pass(Unit, r)
        w2 : File & Result<&1, &1, (U32 & String), Unit> <- File.write_buf(f, x)
        stl_write_bufs(t, w2)

def stl_put(n: Nat, ts: List<&2, MO.MO_F>, w: File & Result<&1, &1, (U32 & String), Unit>, +tb: B.Tb<&2, MO.MO_VPB>) -> IO(Unit):
  match n:
    case 0n: stl_end(w)
    case 1n+m:
      match ts:
        case []: stl_end(w)
        case +h <> +t:
          +bs = MO.mo_stl_batch(h <> t)
          do IO<Unit>:
            w2 : File & Result<&1, &1, (U32 & String), Unit> <- stl_write_bufs(MO.mo_stl_fmt_buf_batch(MO.mo_bs_chunks(bs), tb), w)
            stl_put(m, MO.mo_bs_rest(bs), w2, tb)

def stl_file(+path: String, +vs: List<&2, V.Point>, +ts: List<&2, MO.MO_F>) -> IO(Unit):
  +tb = MO.mo_vpb_tb(vs)
  do IO<Unit>:
    f : File <- IO.try(File, File.open(path, "w"))
    w : File & Result<&1, &1, (U32 & String), Unit> <- File.write(f, "solid bendcad\n")
    stl_put(Nat.add(Nat.div(List.length(&2, MO.MO_F, ts), 16384n), 2n), ts, w, tb)

def stl_g_go(+w: Bool, +g: MO.MO_G, +out: String) -> IO(String):
  match w:
    case True{}:
      do IO<String>:
        u : Unit <- stl_file(out, MO.mo_g_vs(g), MO.mo_g_ts(g))
        IO.pure(String, "wrote " ++ out ++ " nverts " ++ Nat.show(List.length(&2, V.Point, MO.mo_g_vs(g))) ++ " ntris " ++
          Nat.show(List.length(&2, MO.MO_F, MO.mo_g_ts(g))) ++ " (sampled, not certified)")
    case False{}: IO.pure(String, "refused " ++ MO.mo_g_why(g) ++ " | stl | fix: tessellate the node first (tess)")

def stl_tres_go(+w: Bool, +t: M10.Tres, +out: String, +id: U64, +q: M10.Q) -> IO(String):
  match w:
    case False{}: IO.pure(String, "refused " ++ M10.tres_why(t) ++ " | stl @ node " ++ U64.show(id) ++
      tess_fix(String.starts_with(M10.tres_why(t), "tess-mesh-not-closed"), t, q))
    case True{}:
      +g = MO.mo_mesh(M10.tres_obj(t))
      stl_g_go(MO.mo_g_ok(g), g, out)

def stl_tp_go(+w: Bool, +m: TS.TPM, +out: String, +id: U64, +q: M10.Q) -> IO(String):
  match w:
    case False{}: stl_tres_go(False{}, TS.tp_t(m), out, id, q)
    case True{}: stl_g_go(True{}, MO.MO_G{True{}, TS.tp_ps(m), stl_tp_fs(TS.tp_ts(m), []), ""}, out)

def stl_body(+b: M.Body, +out: String, +id: U64, +q: M10.Q) -> IO(String):
  +m = TS.body_mesh(b, q)
  stl_tp_go(M10.tres_ok_of(TS.tp_t(m)), m, out, id, q)

def stl_out(r: M.NR, +out: String, +id: U64, +q: M10.Q) -> IO(String):
  match r:
    case M.NR_err{k, d}: IO.pure(String, "error: node failed; nothing exported" ++ M.nr_why(k, d))
    case M.NR_ok{+b, fx}: stl_body(b, out, id, q)

def stl_with(+bad: Bool, r: M.NR, +out: String, +id: U64, +a2: String, +p: U64, +q: M10.Q) ->
    IO(String):
  match bad:
    case True{}: IO.pure(String, tess_q_err(a2, p, q))
    case False{}: stl_out(r, out, id, q)

def stl_args(r: M.NR, +out: String, +id: U64, +a2: String, +a3: String, +a4: String, +a5: String,
    +a6: String) -> IO(String):
  +p = tess_p(a2)
  +base = M10.q_preset(p)
  +q = M10.q_mk(tess_f(a3, M10.q_chord(base)), tess_f(a4, M10.q_angle(base)), tess_mx(a5, M10.q_max(base)),
    tess_prof(a6, M10.q_prof(base)))
  stl_with(Bool.not(String.eq(tess_q_err(a2, p, q), "")), r, out, id, a2, p, q)

def mf3_write_go(+w: Bool, +r: MO.MO_B, +out: String) -> IO(String):
  match w:
    case True{}:
      do IO<String>:
        u : Unit <- write_bytes(out, MO.mo_b_xs(r))
        IO.pure(String, "wrote " ++ out ++ " nverts " ++ Nat.show(MO.mo_b_nv(r)) ++ " ntris " ++
          Nat.show(MO.mo_b_nt(r)) ++ " (sampled, not certified)")
    case False{}: IO.pure(String, "refused " ++ MO.mo_b_why(r) ++ " | 3mf | fix: tessellate the node first (tess)")

def mf3_tres_go(+w: Bool, +t: M10.Tres, +out: String, +id: U64, +q: M10.Q) -> IO(String):
  match w:
    case False{}: IO.pure(String, "refused " ++ M10.tres_why(t) ++ " | 3mf @ node " ++ U64.show(id) ++
      tess_fix(String.starts_with(M10.tres_why(t), "tess-mesh-not-closed"), t, q))
    case True{}:
      +r = MO.mo_threemf(M10.tres_obj(t))
      mf3_write_go(MO.mo_b_ok(r), r, out)

def mf3_bfb_go(+w: Bool, +r: MO.MO_BFB, +out: String) -> IO(String):
  match w:
    case True{}:
      do IO<String>:
        u : Unit <- write_buf_chunks(out, MO.mo_bfb_bufs(r))
        IO.pure(String, "wrote " ++ out ++ " nverts " ++ Nat.show(MO.mo_bfb_nv(r)) ++ " ntris " ++
          Nat.show(MO.mo_bfb_nt(r)) ++ " (sampled, not certified)")
    case False{}: IO.pure(String, "refused " ++ MO.mo_bfb_why(r) ++ " | 3mf | fix: tessellate the node first (tess)")

def mf3_tp_go(+w: Bool, +m: TS.TPM, +out: String, +id: U64, +q: M10.Q) -> IO(String):
  match w:
    case False{}: mf3_tres_go(False{}, TS.tp_t(m), out, id, q)
    case True{}:
      +r = MO.mo_threemf_buf(TS.tp_ps(m), stl_tp_fs(TS.tp_ts(m), []))
      mf3_bfb_go(MO.mo_bfb_ok(r), r, out)

def mf3_out(r: M.NR, +out: String, +id: U64, +q: M10.Q) -> IO(String):
  match r:
    case M.NR_err{k, d}: IO.pure(String, "error: node failed; nothing exported" ++ M.nr_why(k, d))
    case M.NR_ok{+b, fx}:
      +m = TS.body_mesh(b, q)
      mf3_tp_go(M10.tres_ok_of(TS.tp_t(m)), m, out, id, q)

def mf3_with(+bad: Bool, r: M.NR, +out: String, +id: U64, +a2: String, +p: U64, +q: M10.Q) ->
    IO(String):
  match bad:
    case True{}: IO.pure(String, tess_q_err(a2, p, q))
    case False{}: mf3_out(r, out, id, q)

def mf3_args(r: M.NR, +out: String, +id: U64, +a2: String, +a3: String, +a4: String, +a5: String,
    +a6: String) -> IO(String):
  +p = tess_p(a2)
  +base = M10.q_preset(p)
  +q = M10.q_mk(tess_f(a3, M10.q_chord(base)), tess_f(a4, M10.q_angle(base)), tess_mx(a5, M10.q_max(base)),
    tess_prof(a6, M10.q_prof(base)))
  mf3_with(Bool.not(String.eq(tess_q_err(a2, p, q), "")), r, out, id, a2, p, q)

def op_blob_tol_go(+ok: Bool, +b: Ty.Brep, +pr: BL.PR, +nd: U64) -> M.NR:
  match ok:
    case False{}: M.bad("import", "node " ++ U64.show(nd),
      "import-validation-failed at brep stage " ++ M.stage_why(M.stage_of(b, M.fuel_of(b))),
      "re-import the STEP file")
    case True{}: M.op_blob_pay(True{}, pr, nd)

def op_blob_tol_pay(+w: Bool, +pr: BL.PR, +nd: U64) -> M.NR:
  match w:
    case False{}: M.bad("import", "node " ++ U64.show(nd), BL.pr_why(pr), "re-import the STEP file")
    case True{}:
      +b = BL.pr_b(pr)
      +te = SR.sr_brep_tol(b, Ty.P_manifold_solid{}, M.fuel_of(b))
      op_blob_tol_go(SR.sr_te_ok(te), b, pr, nd)

def op_blob_tol(+payload: String, +nd: U64) -> M.NR:
  +pr = BL.pay_brep(payload)
  op_blob_tol_pay(BL.pr_ok_of(pr), pr, nd)

def imp_nr(+w: Bool, +e: BL.ES) -> M.NR:
  match w:
    case False{}: M.bad("import", "step data", BL.es_why(e), "re-import the STEP file")
    case True{}: op_blob_tol(BL.es_s(e), 0u64)

def imp_b1(+w: Bool, +p: BL.PR) -> M.NR:
  match w:
    case False{}: M.bad("import", "step data", BL.pr_why(p), "re-import the STEP file")
    case True{}:
      +e = BL.brep_s(HL.heal(BL.pr_b(p)))
      imp_nr(BL.es_ok_of(e), e)

def imp_step(+data: String) -> M.NR:
  +p = SN.file(data)
  imp_b1(BL.pr_ok_of(p), p)

def imp_apr_nr(+w: Bool, +e: BL.ES, +tol: Bool) -> M.NR:
  match w:
    case False{}: M.bad("import", "archive data", BL.es_why(e), "use a BendCAD BCAD2 archive")
    case True{}:
      match tol:
        case True{}: op_blob_tol(BL.es_s(e), 0u64)
        case False{}: M.op_blob(1u64, BL.es_s(e), 0u64)

def imp_apr(+w: Bool, +a: BL.APR) -> M.NR:
  match w:
    case False{}: M.bad("import", "archive data", BL.apr_why(a), "use a BendCAD BCAD2 archive")
    case True{}:
      +e = BL.brep_s(BL.apr_b(a))
      imp_apr_nr(BL.es_ok_of(e), e, SR.sr_has_tol(BL.apr_lineage(a)))

def imp_arc(+data: String) -> M.NR:
  +a = BL.ar_parse(data)
  imp_apr(BL.apr_ok(a), a)

def imp_line(+tag: String, +src: String, +r: M.NR) -> String:
  tag ++ " " ++ src ++ " | " ++ nr_s(r)

def imp_save_go(+w: Bool, +e: BL.ES, +out: String, +rep: String) -> IO(Unit):
  match w:
    case False{}: IO.print(rep ++ "\nrefused " ++ BL.es_why(e) ++ " | archive | fix: keep analytic geometry")
    case True{}:
      do IO<Unit>:
        u : Unit <- write_file(out, BL.es_s(e))
        IO.print(rep ++ "\nwrote " ++ out ++ " archive " ++ BL.ar_ver())

def imp_save(+save: Bool, +out: String, r: M.NR, +lin: String, +rep: String) -> IO(Unit):
  match save:
    case False{}: IO.print(rep)
    case True{}:
      match r:
        case M.NR_err{k, d}: IO.print(rep)
        case M.NR_ok{+b, fx}:
          +e = BL.ar_mk("mm", lin, M.bd_brep(b))
          imp_save_go(BL.es_ok_of(e), e, out, rep)

def geo_step_import_go(+data: String, +file: String, +out: String) -> IO(Unit):
  +r = imp_step(data)
  imp_save(Bool.not(String.eq(out, "")), out, r, "step:" ++ file ++ ":tol", imp_line("imported", file, r))

def geo_step_import(+file: String, +out: String) -> IO(Unit):
  do IO<Unit>:
    data : String <- read_file(file)
    geo_step_import_go(data, file, out)

def geo_reopen_v(+v: Bool, r: M.NR) -> String:
  match v:
    case False{}: ""
    case True{}: "\n" ++ node_faces(r)

def geo_reopen_go(+w: Bool, +a: BL.APR, +file: String, +verb: String) -> IO(Unit):
  match w:
    case False{}: IO.print("error invalid-input | reopen " ++ file ++ " | why: " ++ BL.apr_why(a) ++
      " | fix: reopen a BendCAD BCAD2 archive")
    case True{}:
      +r = imp_apr(True{}, a)
      IO.print("reopened " ++ file ++ " units " ++ BL.apr_units(a) ++ " lineage " ++
        BL.apr_lineage(a) ++ " | " ++ nr_s(r) ++ geo_reopen_v(String.eq(verb, "-v"), r))

def geo_reopen_data(+data: String, +file: String, +verb: String) -> IO(Unit):
  +a = BL.ar_parse(data)
  geo_reopen_go(BL.apr_ok(a), a, file, verb)

def geo_reopen(+file: String, +verb: String) -> IO(Unit):
  do IO<Unit>:
    data : String <- read_file(file)
    geo_reopen_data(data, file, verb)

def geo_step_of_go(+w: Bool, +a: BL.APR, +out: String) -> IO(Unit):
  match w:
    case False{}: IO.print("error invalid-input | step_of | why: " ++ BL.apr_why(a) ++
      " | fix: export from a BendCAD BCAD2 archive")
    case True{}:
      +s = SW.sw_pr(BL.pr_ok(BL.apr_b(a)), M.pl_id())
      do IO<Unit>:
        o : String <- step_write_go(SW.ws_ok(s), s, out)
        IO.print(o)

def geo_step_of_data(+data: String, +out: String) -> IO(Unit):
  +a = BL.ar_parse(data)
  geo_step_of_go(BL.apr_ok(a), a, out)

def geo_step_of(+file: String, +out: String) -> IO(Unit):
  do IO<Unit>:
    data : String <- read_file(file)
    geo_step_of_data(data, out)

def geo_stl_of(+file: String, +out: String, +a2: String, +a3: String, +a4: String, +a5: String,
    +a6: String) -> IO(Unit):
  do IO<Unit>:
    data : String <- read_file(file)
    o : String <- stl_args(imp_arc(data), out, 0u64, a2, a3, a4, a5, a6)
    IO.print(o)

def geo_mf3_of(+file: String, +out: String, +a2: String, +a3: String, +a4: String, +a5: String,
    +a6: String) -> IO(Unit):
  do IO<Unit>:
    data : String <- read_file(file)
    o : String <- mf3_args(imp_arc(data), out, 0u64, a2, a3, a4, a5, a6)
    IO.print(o)

def sk_join_tail(t: List<&2, String>) -> String:
  match t:
    case []: ""
    case h <> u: " " ++ h ++ sk_join_tail(u)

def sk_join(xs: List<&2, String>) -> String:
  match xs:
    case []: ""
    case h <> t: h ++ sk_join_tail(t)

def solve_sk_ps_one(ok: Bool, +xs: List<&2, S.Sx>, +ns: List<&2, S.NI>, +e: X.Env) -> String:
  match ok:
    case False{}: "error invalid-input | solve_sketch | why: sketch is not one complete balanced s-expression | fix: pass a valid (sketch ...) s-expression"
    case True{}: SK2.sk_report(S.sk_of_sx(S.sx_nth(xs, 0n), ns), e)

def solve_sk_ps(r: S.PS, +ns: List<&2, S.NI>, +e: X.Env) -> String:
  S.PS{+ok, +xs} = r
  solve_sk_ps_one(Bool.and(ok, Nat.is_eq(List.length(&2, S.Sx, xs), 1n)), xs, ns, e)

def solve_sk_inline(+src: String, +ns: List<&2, S.NI>, +e: X.Env) -> String:
  solve_sk_ps(S.parse(src), ns, e)

def solve_sk_op(o: M.Op, +id: U64, +e: X.Env) -> String:
  match o:
    case M.O_sketch{hh, host, sk}: SK2.sk_report(sk, e)
    case _: "error invalid-input | solve_sketch | why: not-a-sketch: node " ++ U64.show(id) ++ " is not a sketch | fix: pass a sketch node ID or an inline (sketch ...) s-expression"

def solve_sk_id(m: Maybe<&2, U64>, one: Bool, +rest: List<&2, String>, +ps: List<&2, M.Param>, +ns: List<&2, M.Node>, +e: X.Env) -> String:
  match m:
    case Some{+id}:
      match one:
        case True{}: solve_sk_op(M.nd_op(ns, id), id, e)
        case False{}: solve_sk_inline(sk_join(rest), S.nis_of(ps), e)
    case None{}: solve_sk_inline(sk_join(rest), S.nis_of(ps), e)

def solve_sk_go(emp: Bool, +rest: List<&2, String>, +p: M.Part) -> String:
  match emp:
    case True{}: "error invalid-input | solve_sketch | why: missing-argument | fix: pass a sketch node ID or an inline (sketch ...) s-expression"
    case False{}:
      M.Pt{+ps, +ns, ms, ts, pts, asms, tgs} = p
      solve_sk_id(U64.read(S.arg_at(rest, 0n)), Nat.is_eq(List.length(&2, String, rest), 1n), rest, ps, ns, X.env_of(M.pvs_of(ps)))

def solve_sk_out(+p: M.Part, +rest: List<&2, String>) -> String:
  solve_sk_go(String.is_empty(S.arg_at(rest, 0n)), rest, p)

def edges_nr(r: M.NR, +id: U64) -> String:
  match r:
    case M.NR_err{k, d}:
      M.Dg{w, l, y, f} = d
      E.line(k, w, l, y, f)
    case M.NR_ok{+b, fx}:
      +pl = M.bd_pl(b)
      ED.edges_report(M.bd_brep(b), M.bd_fns(b), M.pl_m(pl), M.pl_tx(pl), M.pl_ty(pl), M.pl_tz(pl), id)

def edges_out(+p: M.Part, +id: U64, +old: List<&2, M.CE>) -> String:
  edges_nr(node_solid(M.ev_for(p, [id], old), "edges", id), id)

def geo12(+c: String) -> U64:
  Bool.pick(U64, String.eq(c, "step_import"), 1u64, Bool.pick(U64, String.eq(c, "reopen"), 2u64,
    Bool.pick(U64, String.eq(c, "step_of"), 3u64, Bool.pick(U64, String.eq(c, "stl_of"), 4u64,
      Bool.pick(U64, String.eq(c, "3mf_of"), 5u64, Bool.pick(U64, String.eq(c, "solve_sketch"), 6u64, 0u64))))))

def geo_go(code: U64, +args: List<&2, String>) -> IO(Unit):
  match code:
    case 1u64: geo_step_import(S.arg_at(args, 3n), S.arg_at(args, 4n))
    case 2u64: geo_reopen(S.arg_at(args, 3n), S.arg_at(args, 4n))
    case 3u64: geo_step_of(S.arg_at(args, 3n), S.arg_at(args, 4n))
    case 4u64: geo_stl_of(S.arg_at(args, 3n), S.arg_at(args, 4n), S.arg_at(args, 5n), S.arg_at(args, 6n),
      S.arg_at(args, 7n), S.arg_at(args, 8n), S.arg_at(args, 9n))
    case 5u64: geo_mf3_of(S.arg_at(args, 3n), S.arg_at(args, 4n), S.arg_at(args, 5n), S.arg_at(args, 6n),
      S.arg_at(args, 7n), S.arg_at(args, 8n), S.arg_at(args, 9n))
    case 6u64: IO.print(solve_sk_inline(sk_join(arg_drop(args, 3n)), [], X.env_of([])))
    case _: IO.print(GQ.geom(arg_drop(args, 2n)))

def pmi_fr(+fr: PM.FR, +out: String) -> IO(String):
  match fr:
    case PM.FR_ok{+s, +n}:
      do IO<String>:
        w : Unit <- write_file(out, s)
        IO.pure(String, "wrote " ++ out ++ " ap242 PMI " ++ Nat.show(n) ++ " entities")
    case PM.FR_err{+why, +fix}: IO.pure(String, "error invalid-input | pmi step42 | why: " ++ why ++
      " | fix: " ++ fix)
    case PM.FR_line{+l}: IO.pure(String, l)

def pmi_vc_go(+code: U64, +p: M.Part, +rest: List<&2, String>) -> IO(String):
  match code:
    case 4u64: pmi_fr(PM.pmi_file(p, rest), S.arg_at(rest, 1n))
    case _: IO.pure(String, PM.pmi_go(p, rest))

def pmi_k(fits: Bool, +p: M.Part, +ms: List<&2, M.Grade>, +rest: List<&2, String>) -> IO(String):
  match fits:
    case True{}: IO.pure(String, KF.fits_s(p, ms, AS.cat(AS.sdrop(rest, 1n))))
    case False{}: pmi_vc_go(PM.verb_code(S.arg_at(rest, 0n)), p, rest)

def pmi_run(+p: M.Part, +rest: List<&2, String>) -> IO(String):
  M.Pt{+ps, +ns, +ms, +ts, pts, asms, tgs} = p
  pmi_k(String.eq(S.arg_at(rest, 0n), "fits"), p, ms, rest)

def flat_k(+g: SH.GR, +id: U64, +sc: SH.SC, +e: X.Env, +klo: F64, +khi: F64) -> String:
  match g:
    case SH.GR_ok{}: SH.flat_rep(id, sc, e, klo, khi)
    case SH.GR_no{+why, +fix}: "error invalid-input | flat | why: " ++ why ++ " | fix: " ++ fix

def gflat_o(o: M.Op, +sid: U64, +e: X.Env, +id: U64, +klo: F64, +khi: F64) -> String:
  match o:
    case M.O_sheet{+t, +w, +l0, +bs}: GSH.flat_rep(id, sid, t, w, l0, bs, e, klo, khi)
    case _: "error invalid-input | flat | why: flat-needs-sheet | fix: run flat on a flat, bend, hem or sheet node, or a node built on one"

def gflat_g(g: SH.GR, +o: M.Op, +sid: U64, +e: X.Env, +id: U64, +klo: F64, +khi: F64) -> String:
  match g:
    case SH.GR_ok{}: gflat_o(o, sid, e, id, klo, khi)
    case SH.GR_no{+why, +fix}: "error invalid-input | flat | why: " ++ why ++ " | fix: " ++ fix

def gflat_k(ok: Bool, +o: M.Op, +sid: U64, +e: X.Env, +id: U64, +klo: F64, +khi: F64) -> String:
  match ok:
    case False{}: "error invalid-input | flat | why: flat-needs-sheet | fix: run flat on a flat, bend, hem or sheet node, or a node built on one"
    case True{}: gflat_g(SH.k_go(SH.k_ok(klo, khi), klo, khi), o, sid, e, id, klo, khi)

def flat_sc(+ok: Bool, +sc: SH.SC, +ns: List<&2, M.Node>, +e: X.Env, +id: U64, +klo: F64, +khi: F64) -> String:
  match ok:
    case False{}: gflat_k(M.sf_ok(M.sf_find(ns, id)), M.nd_op(ns, M.sf_id(M.sf_find(ns, id))), M.sf_id(M.sf_find(ns, id)), e, id, klo, khi)
    case True{}: flat_k(SH.k_go(SH.k_ok(klo, khi), klo, khi), id, sc, e, klo, khi)

def flat_nr(+ok: Bool, +sc: SH.SC, +ns: List<&2, M.Node>, +e: X.Env, +id: U64, +klo: F64, +khi: F64) -> String:
  match ok:
    case False{}: "error: node " ++ U64.show(id) ++ "; nothing flattened"
    case True{}: flat_sc(SH.sc_sc_ok(sc), sc, ns, e, id, klo, khi)

def flat_has(+has: Bool, +cs: List<&2, M.CE>, +ns: List<&2, M.Node>, +e: X.Env, +id: U64, +klo: F64,
    +khi: F64) -> String:
  match has:
    case False{}: "error invalid-input | flat | why: unknown-node " ++ U64.show(id) ++ " | fix: name an evaluated node"
    case True{}: flat_nr(M.nr_ok(node_res(cs, id)), M.sh_chain(ns, id), ns, e, id, klo, khi)

def flat_go(+p: M.Part, +xs: List<&2, String>, +old: List<&2, M.CE>) -> String:
  M.Pt{+ps, +ns, +ms, +ts, pts, asms, tgs} = p
  +id = S.u64_of(S.Sx_a{S.arg_at(xs, 0n)})
  +klo = f_or_nan(S.dec(S.arg_at(xs, 1n)))
  +khi = f_or_nan(S.dec(S.arg_at(xs, 2n)))
  +cs = M.ev_for(p, [id], old)
  flat_has(M.ce_has(cs, id), cs, ns, X.env_of(M.pvs_of(ps)), id, klo, khi)

def fd_write2(ok: Bool, +u: UFD.UF, +out: String, +txt: String) -> IO(String):
  match ok:
    case True{}:
      do IO<String>:
        w : Unit <- write_file(out, UFD.uf_dxf(u))
        IO.pure(String, txt ++ "wrote " ++ out ++ " flat pattern DXF R12 layers CUT BEND TEXT\n" ++ UFD.uf_rep(u))
    case False{}: IO.pure(String, txt ++ "refused flat-dxf-mesh-incomplete | flat | fix: report the design; a face or edge of the part has no triangles\n")

def fd_write(+u: UFD.UF, +out: String, +txt: String) -> IO(String):
  fd_write2(UFD.uf_ok(u), u, out, txt)

def fd_op(o: M.Op, +b: M.Body, +e: X.Env, +k: F64, +id: U64, +sid: U64, +out: String, +txt: String) -> IO(String):
  match o:
    case M.O_sheet{+t, +w, +l0, +bs}: fd_write(UFD.unfold(b, X.xp_ev(l0, e) <> GSH.legs_ev(bs, e), UFD.bfs_of(bs, e), X.xp_ev(t, e), X.xp_ev(w, e), k, id, sid), out, txt)
    case _: IO.pure(String, txt ++ "refused flat-dxf-needs-sheet-op | flat | fix: build the part with (sheet ...) to export its flat pattern\n")

def fd_body(r: M.NR, +o: M.Op, +e: X.Env, +k: F64, +id: U64, +sid: U64, +out: String, +txt: String) -> IO(String):
  match r:
    case M.NR_ok{+b, fx}: fd_op(o, b, e, k, id, sid, out, txt)
    case M.NR_err{kd, dg}: IO.pure(String, txt)

def fd_placed(pl: Bool, +r: M.NR, +o: M.Op, +e: X.Env, +k: F64, +id: U64, +sid: U64, +out: String, +txt: String) -> IO(String):
  match pl:
    case True{}: IO.pure(String, txt ++ "refused flat-dxf-placed | flat | fix: run flat on the node before its move or rotate\n")
    case False{}: fd_body(r, o, e, k, id, sid, out, txt)

def fd_txt(ok: Bool, +p: M.Part, +xs: List<&2, String>, +txt: String, +old: List<&2, M.CE>) -> IO(String):
  match ok:
    case False{}: IO.pure(String, txt)
    case True{}:
      M.Pt{+ps, +ns, +ms, +ts, pts, asms, tgs} = p
      +id = S.u64_of(S.Sx_a{S.arg_at(xs, 0n)})
      +k = F64.mul(0.5f64, F64.add(f_or_nan(S.dec(S.arg_at(xs, 1n))), f_or_nan(S.dec(S.arg_at(xs, 2n)))))
      +sf = M.sf_find(ns, id)
      fd_placed(M.sf_placed(sf), node_res(M.ev_for(p, [id], old), id), M.nd_op(ns, M.sf_id(sf)), X.env_of(M.pvs_of(ps)), k, id, M.sf_id(sf), S.arg_at(xs, 3n), txt)

def flat_io(+p: M.Part, +xs: List<&2, String>, +old: List<&2, M.CE>) -> IO(String):
  +txt = flat_go(p, xs, old)
  fd_txt(Bool.and(Nat.is_eq(List.length(&2, String, xs), 4n), Bool.not(String.starts_with(txt, "error"))), p, xs, txt, old)

def surf_nr(+ok: Bool, +so: SU.SO, +e: X.Env, +id: U64) -> String:
  match ok:
    case False{}: "error: node " ++ U64.show(id) ++ "; nothing surfaced"
    case True{}: SU.surf_rep(id, so, e)

def surf_has(+has: Bool, +cs: List<&2, M.CE>, +ns: List<&2, M.Node>, +e: X.Env, +id: U64) -> String:
  match has:
    case False{}: "error invalid-input | surf | why: unknown-node " ++ U64.show(id) ++ " | fix: name an evaluated node"
    case True{}: surf_nr(M.nr_ok(node_res(cs, id)), M.su_chain(ns, id), e, id)

def blade_nr(+ok: Bool, +bo: BA.BO, +e: X.Env, +id: U64) -> String:
  match ok:
    case False{}: "error: node " ++ U64.show(id) ++ "; nothing bladed"
    case True{}: BA.blade_rep(id, bo, e)

def blade_has(+has: Bool, +cs: List<&2, M.CE>, +ns: List<&2, M.Node>, +e: X.Env, +id: U64) -> String:
  match has:
    case False{}: "error invalid-input | blade | why: unknown-node " ++ U64.show(id) ++ " | fix: name an evaluated node"
    case True{}: blade_nr(M.nr_ok(node_res(cs, id)), M.bl_chain(ns, id), e, id)

def blade_go(+p: M.Part, +xs: List<&2, String>, +old: List<&2, M.CE>) -> String:
  M.Pt{+ps, +ns, +ms, +ts, pts, asms, tgs} = p
  +id = S.u64_of(S.Sx_a{S.arg_at(xs, 0n)})
  +cs = M.ev_for(p, [id], old)
  blade_has(M.ce_has(cs, id), cs, ns, X.env_of(M.pvs_of(ps)), id)

def surf_go(+p: M.Part, +xs: List<&2, String>, +old: List<&2, M.CE>) -> String:
  M.Pt{+ps, +ns, +ms, +ts, pts, asms, tgs} = p
  +id = S.u64_of(S.Sx_a{S.arg_at(xs, 0n)})
  +cs = M.ev_for(p, [id], old)
  surf_has(M.ce_has(cs, id), cs, ns, X.env_of(M.pvs_of(ps)), id)

def pair_go(rel: Bool, +a: M.NR, +b: M.NR, +tol: F64) -> String:
  match rel:
    case True{}: KG.rel_fast(a, b)
    case False{}: QD.clear_s_t(a, b, tol)

def pair_q(+rel: Bool, +p: M.Part, +a: U64, +b: U64, +old: List<&2, M.CE>, +tol: F64) -> String:
  +cs = M.ev_for(p, [a, b], old)
  q_say(node_res(cs, a), q_say(node_res(cs, b), pair_go(rel, node_res(cs, a), node_res(cs, b), tol)))

def tol_arg(+t: F64) -> F64:
  Bool.pick(F64, Bool.and(T.is_finite(t), F64.is_lt(0.0f64, t)), t, 0.0f64)

def seal_cmd(+p: M.Part, +xs: List<&2, String>, +old: List<&2, M.CE>) -> String:
  +a = S.u64_of(S.Sx_a{S.arg_at(xs, 0n)})
  +b = S.u64_of(S.Sx_a{S.arg_at(xs, 1n)})
  +cs = M.ev_for(p, [a, b], old)
  q_say(node_res(cs, a), q_say(node_res(cs, b), SL.seal_s(node_res(cs, a), node_res(cs, b), S.arg_at(xs, 0n), S.arg_at(xs, 1n), KT.f_of(S.arg_at(xs, 2n)), S.arg_at(xs, 3n))))

def flange_cmd(+p: M.Part, +xs: List<&2, String>, +old: List<&2, M.CE>) -> String:
  +a = S.u64_of(S.Sx_a{S.arg_at(xs, 0n)})
  +cs = M.ev_for(p, [a], old)
  q_say(node_res(cs, a), SL.flange_s(node_res(cs, a), S.arg_at(xs, 0n), KT.f_of(S.arg_at(xs, 1n))))

def fan_go(+p: M.Part, +xs: List<&2, String>, +old: List<&2, M.CE>) -> String:
  +id = S.u64_of(S.Sx_a{S.arg_at(xs, 0n)})
  +cs = M.ev_for(p, [id], old)
  +rho = KT.f_of(S.arg_at(xs, 2n))
  q_say(node_res(cs, id), FN.fan_s(node_res(cs, id), id, KT.f_of(S.arg_at(xs, 1n)), Bool.pick(F64, String.eq(S.arg_at(xs, 2n), ""), 1.2f64, rho)))

def run_go(code: U64, +cmd: String, +path: String, +rest: List<&2, String>, +p: M.Part, +old: List<&2, M.CE>) -> IO(String):
  match code:
    case 1u64: IO.pure(String, S.part_show(p))
    case 2u64: IO.pure(String, ces_s(M.ev_part(p, old)))
    case 3u64: IO.pure(String, node_faces_vf(node_raw(M.ev_for(p, [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})], old), S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})), String.eq(S.arg_at(rest, 1n), "-v"), Bool.or(String.eq(S.arg_at(rest, 1n), "-f"), String.eq(S.arg_at(rest, 1n), "-v"))))
    case 4u64: IO.pure(String, nr_s(node_raw(M.ev_for(p, [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})], old), S.u64_of(S.Sx_a{S.arg_at(rest, 0n)}))))
    case 5u64: IO.pure(String, sens(p, S.arg_at(rest, 0n), S.u64_of(S.Sx_a{S.arg_at(rest, 1n)})))
    case 6u64: apply_parsed(edits_parse(rest), path, p)
    case 7u64: tess_args(node_solid(M.ev_for(p, [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})], old), "tess", S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})), S.arg_at(rest, 1n),
      S.u64_of(S.Sx_a{S.arg_at(rest, 0n)}), S.arg_at(rest, 2n), S.arg_at(rest, 3n), S.arg_at(rest, 4n), S.arg_at(rest, 5n), S.arg_at(rest, 6n))
    case 8u64: IO.pure(String, zone_line(p, S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})))
    case 9u64: IO.pure(String, qv_classify_s(node_res(M.ev_for(p, [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})], old), S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})), f_arg(rest, 1n), f_arg(rest, 2n), f_arg(rest, 3n)))
    case 10u64: IO.pure(String, chk_q(p, S.u64_of(S.Sx_a{S.arg_at(rest, 0n)}), old))
    case 11u64: IO.pure(String, qv_dist_s(node_res(M.ev_for(p, [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})], old), S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})), f_arg(rest, 1n), f_arg(rest, 2n), f_arg(rest, 3n)))
    case 12u64: IO.pure(String, qv_extrema_s(node_res(M.ev_for(p, [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})], old), S.u64_of(S.Sx_a{S.arg_at(rest, 0n)}))))
    case 13u64: IO.pure(String, mass_out(p, S.u64_of(S.Sx_a{S.arg_at(rest, 0n)}), S.arg_at(rest, 1n), old))
    case 14u64: IO.pure(String, qv_sect_s(node_res(M.ev_for(p, [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})], old), S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})), f_arg(rest, 1n), f_arg(rest, 2n), f_arg(rest, 3n), f_arg(rest, 4n)))
    case 15u64: IO.pure(String, pair_q(True{}, p, S.u64_of(S.Sx_a{S.arg_at(rest, 0n)}), S.u64_of(S.Sx_a{S.arg_at(rest, 1n)}), old, 0.0f64))
    case 16u64: IO.pure(String, pair_q(False{}, p, S.u64_of(S.Sx_a{S.arg_at(rest, 0n)}), S.u64_of(S.Sx_a{S.arg_at(rest, 1n)}), old, tol_arg(tess_f(S.arg_at(rest, 2n), 0.0f64))))
    case 17u64: IO.pure(String, wall_q(p, S.u64_of(S.Sx_a{S.arg_at(rest, 0n)}), old))
    case 18u64: step_pick(p, S.u64_of(S.Sx_a{S.arg_at(rest, 0n)}), S.arg_at(rest, 1n), old)
    case 19u64: arc_out(node_res(M.ev_for(p, [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})], old), S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})), S.arg_at(rest, 1n),
      S.arg_at(rest, 2n))
    case 20u64: stl_args(node_solid(M.ev_for(p, [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})], old), "stl", S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})), S.arg_at(rest, 1n),
      S.u64_of(S.Sx_a{S.arg_at(rest, 0n)}), S.arg_at(rest, 2n), S.arg_at(rest, 3n), S.arg_at(rest, 4n), S.arg_at(rest, 5n), S.arg_at(rest, 6n))
    case 21u64: mf3_args(node_solid(M.ev_for(p, [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})], old), "3mf", S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})), S.arg_at(rest, 1n),
      S.u64_of(S.Sx_a{S.arg_at(rest, 0n)}), S.arg_at(rest, 2n), S.arg_at(rest, 3n), S.arg_at(rest, 4n), S.arg_at(rest, 5n), S.arg_at(rest, 6n))
    case 22u64: asm_io(String.eq(S.arg_at(rest, 0n), "step"), p, rest, old)
    case 23u64: pmi_run(p, rest)
    case 24u64: flat_io(p, rest, old)
    case 25u64: IO.pure(String, surf_go(p, rest, old))
    case 26u64: IO.pure(String, blade_go(p, rest, old))
    case 27u64: IO.pure(String, diag_s(M.ev_part(p, old)))
    case 28u64: IO.pure(String, threads_out(p, S.u64_of(S.Sx_a{S.arg_at(rest, 0n)}), old))
    case 29u64: IO.pure(String, bal_out(p, rest, old))
    case 30u64: IO.pure(String, K3B.rotor_s(S.arg_at(rest, 0n)))
    case 31u64: IO.pure(String, modes_out(p, rest, old, "modes", False{}))
    case 44u64: IO.pure(String, modes_out(p, rest, old, "forced", False{}))
    case 45u64: IO.pure(String, load_out(p, rest, old, False{}))
    case 48u64: IO.pure(String, field_out(p, rest, old))
    case 46u64: IO.pure(String, solve_sk_out(p, rest))
    case 47u64: IO.pure(String, edges_out(p, S.u64_of(S.Sx_a{S.arg_at(rest, 0n)}), old))
    case 32u64: IO.pure(String, spin_out(p, rest, old))
    case 33u64: IO.pure(String, mach_out(p, rest, old))
    case 35u64: scene_io(p, rest, old)
    case 36u64: IO.pure(String, KSD.std_out(p, S.arg_at(rest, 0n), old))
    case 39u64: IO.pure(String, FZ.fasten_out(p, rest, old))
    case 40u64: IO.pure(String, FZ.iface_out(p, rest, old))
    case 41u64: IO.pure(String, fan_go(p, rest, old))
    case 42u64: IO.pure(String, seal_cmd(p, rest, old))
    case 43u64: IO.pure(String, flange_cmd(p, rest, old))
    case 37u64: draw_q(p, S.u64_of(S.Sx_a{S.arg_at(rest, 0n)}), S.arg_at(rest, 1n), old)
    case 38u64: IO.pure(String, make_out(node_solid(M.ev_for(p, [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})], old), "make", S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})), S.arg_at(rest, 1n), S.u64_of(S.Sx_a{S.arg_at(rest, 0n)}), make_mw(KM.mat_of(M.pt_ms(p), M.pt_ns(p), S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})))))
    case _: IO.pure(String, "error unknown command " ++ cmd ++ " | use new, show, eval, apply, measure, faces, edges, sens, tess, zone, classify, check, dist, extrema, mass, section, interf, clearance, wall, step, archive, stl, 3mf, asm, pmi, flat, surf, blade, diag, threads, balance, rotor, modes, forced, load, field, solve_sketch, spin, machine, batch, scene, std, drawing, make, fasten, iface, fan, seal, flange")

def run_cancel_go(is_diag: Bool, +cmd: String, +path: String) -> IO(String):
  match is_diag:
    case True{}: IO.pure(String, E.json_err(0u64, T.F_cancelled{}, cmd, path, "request-cancelled", "reissue the request"))
    case False{}: IO.pure(String, E.line(T.F_cancelled{}, cmd, path, "request-cancelled", "reissue the request"))

def run_over_go(is_diag: Bool, +cmd: String, +path: String) -> IO(String):
  match is_diag:
    case True{}: IO.pure(String, E.json_err(0u64, T.F_exhausted{}, cmd, path, "node-budget-exceeded", "raise --max-nodes N or split the design"))
    case False{}: IO.pure(String, E.line(T.F_exhausted{}, cmd, path, "node-budget-exceeded", "raise --max-nodes N or split the design"))

def batch_split(xs: List<&2, String>, +cur: List<&2, String>, +acc: List<&2, List<&2, String>>) -> List<&2, List<&2, String>>:
  match xs:
    case []: List.reverse(&2, List<&2, String>, Bool.pick(List<&2, List<&2, String>>, Nat.is_eq(List.length(&2, String, cur), 0n), acc, List.reverse(&2, String, cur) <> acc))
    case +h <> +t:
      +sep = String.eq(h, "::")
      batch_split(t, Bool.pick(List<&2, String>, sep, [], h <> cur),
        Bool.pick(List<&2, List<&2, String>>, Bool.and(sep, Bool.not(Nat.is_eq(List.length(&2, String, cur), 0n))), List.reverse(&2, String, cur) <> acc, acc))

def words_tail(t: List<&2, String>) -> String:
  match t:
    case []: ""
    case h <> u: " " ++ h ++ words_tail(u)

def words(xs: List<&2, String>) -> String:
  match xs:
    case []: ""
    case h <> t: h ++ words_tail(t)

def batch_go(cs: List<&2, List<&2, String>>, +path: String, +p: M.Part, +old: List<&2, M.CE>) -> IO(Unit):
  match cs:
    case []: IO.print("batch done")
    case +h <> +t:
      do IO<Unit>:
        u : Unit <- IO.print("== " ++ words(h))
        v : String <- run_go(cmd_code(S.arg_at(h, 0n)), S.arg_at(h, 0n), path, arg_drop(h, 1n), p, old)
        w : Unit <- IO.print(v)
        batch_go(t, path, p, old)

def batch_run(+path: String, +rest: List<&2, String>, +p: M.Part) -> IO(Unit):
  batch_go(batch_split(rest, [], []), path, p, M.ev_part(p, []))

def run_one(batch: Bool, +code: U64, +cmd: String, +path: String, +rest: List<&2, String>, +p: M.Part) -> IO(String):
  match batch:
    case True{}:
      do IO<String>:
        u : Unit <- batch_run(path, rest, p)
        IO.pure(String, "")
    case False{}: run_go(code, cmd, path, rest, p, [])

def run_dec(d: R.Dec, +code: U64, +cmd: String, +path: String, +rest: List<&2, String>, +p: M.Part) -> IO(String):
  match d:
    case R.D_go{}: run_one(U64.is_eq(code, 34u64), code, cmd, path, rest, p)
    case R.D_cancel{}: run_cancel_go(String.eq(cmd, "diag"), cmd, path)
    case R.D_over{}: run_over_go(String.eq(cmd, "diag"), cmd, path)

def run_part(+cmd: String, +path: String, +rest: List<&2, String>, +p: M.Part, +cap: U64, +cancel: Bool) -> IO(String):
  M.Pt{+ps, +ns, +ms, +ts, pts, asms, tgs} = p
  run_dec(R.dec_of(cancel, R.over_ids(M.nd_ids(ns), U64.to_nat(cap))), cmd_code(cmd), cmd, path, rest, p)

def run_ok(ok: Bool, +xs: List<&2, S.Sx>, +cmd: String, +path: String, +rest: List<&2, String>, +cap: U64, +cancel: Bool) -> IO(String):
  match ok:
    case True{}: run_part(cmd, path, rest, S.part_of(xs), cap, cancel)
    case False{}: IO.pure(String, "error invalid-input | design @ " ++ path ++ " | why: the design file is not one complete balanced s-expression (truncated or unbalanced parentheses); nothing was evaluated | fix: restore the complete design file")

def run_ps(r: S.PS, +cmd: String, +path: String, +rest: List<&2, String>, +cap: U64, +cancel: Bool) -> IO(String):
  S.PS{+ok, +xs} = r
  run_ok(ok, xs, cmd, path, rest, cap, cancel)

def run(+cmd: String, +path: String, +rest: List<&2, String>, +src: String, +cap: U64, +cancel: Bool) -> IO(String):
  run_ps(S.parse(src), cmd, path, rest, cap, cancel)

type SE is Data:
  SE{ path: String, src: String, part: M.Part, cs: List<&2, M.CE> }

def se_path(+e: SE) -> String:
  SE{p, s, pt, cs} = e
  p

def sc_find_zz(sc: List<&2, SE>, done: Bool, +acc: Maybe<&2, SE>, +path: String) -> Maybe<&2, SE>:
  match sc:
    case []: acc
    case +e <> +t:
      match done:
        case True{}: acc
        case False{}:
          +hit = String.eq(se_path(e), path)
          sc_find_zz(t, hit, Bool.pick(Maybe<&2, SE>, hit, Some{e}, acc), path)

def sc_find(sc: List<&2, SE>, +path: String) -> Maybe<&2, SE>:
  sc_find_zz(sc, False{}, None{}, path)

def sc_take(n: Nat, xs: List<&2, SE>, +acc: List<&2, SE>) -> List<&2, SE>:
  match n:
    case 0n: List.reverse(&2, SE, acc)
    case 1n+m:
      match xs:
        case []: List.reverse(&2, SE, acc)
        case +h <> t: sc_take(m, t, h <> acc)

def sc_del_go(sc: List<&2, SE>, +path: String, +acc: List<&2, SE>) -> List<&2, SE>:
  match sc:
    case []: List.reverse(&2, SE, acc)
    case +e <> t:
      sc_del_go(t, path, Bool.pick(List<&2, SE>, String.eq(se_path(e), path), acc, e <> acc))

def sc_put(sc: List<&2, SE>, +path: String, +src: String, +part: M.Part, +cs: List<&2, M.CE>) -> List<&2, SE>:
  sc_take(16n, SE{path, src, part, cs} <> sc_del_go(sc, path, []), [])

def ce_id_of(+c: M.CE) -> U64:
  M.CE{id, key, r} = c
  id

def ce_ids(cs: List<&2, M.CE>, +acc: List<&2, U64>) -> List<&2, U64>:
  match cs:
    case []: acc
    case +c <> t: ce_ids(t, ce_id_of(c) <> acc)

def ce_drop_ids(old: List<&2, M.CE>, +ids: List<&2, U64>, +acc: List<&2, M.CE>) -> List<&2, M.CE>:
  match old:
    case []: List.reverse(&2, M.CE, acc)
    case +c <> t: ce_drop_ids(t, ids, Bool.pick(List<&2, M.CE>, M.u_has(ids, ce_id_of(c)), acc, c <> acc))

def ce_merge(+new_cs: List<&2, M.CE>, +old_cs: List<&2, M.CE>) -> List<&2, M.CE>:
  List.append(&2, M.CE, new_cs, ce_drop_ids(old_cs, ce_ids(new_cs, []), []))

def ar_ids(r: AS.AR) -> List<&2, U64>:
  match r:
    case AS.AR_ok{+a}: AS.inst_ids(AS.asm_insts(a))
    case AS.AR_err{why, fix}: []

def asm_rest_c14(vc: U64, +rest: List<&2, String>) -> List<&2, String>:
  match vc:
    case 4u64: arg_drop(rest, 5n)
    case 5u64: arg_drop(rest, 2n)
    case 6u64: []
    case _: arg_drop(rest, 1n)

def asm_rest_ip(isip: Bool, +k2: U64, +p: M.Part, +rest: List<&2, String>) -> List<&2, String>:
  match isip:
    case True{}: arg_drop(rest, 1n)
    case False{}: KA.k2_toks(k2, p, rest)

def asm_rest_k2(isc14: Bool, +k2: U64, +v: String, +p: M.Part, +rest: List<&2, String>) -> List<&2, String>:
  match isc14:
    case True{}: asm_rest_c14(AS.verb_code(v), rest)
    case False{}: asm_rest_ip(Bool.or(U64.is_eq(k2, 6u64), U64.is_eq(k2, 7u64)), k2, p, rest)

def asm_rest_step(isst: Bool, +v: String, +p: M.Part, +rest: List<&2, String>) -> List<&2, String>:
  match isst:
    case True{}: arg_drop(rest, 2n)
    case False{}:
      +k2 = KA.k2_code(v)
      asm_rest_k2(U64.is_eq(k2, 0u64), k2, v, p, rest)

def asm_rest_toks(+p: M.Part, +rest: List<&2, String>) -> List<&2, String>:
  +v = S.arg_at(rest, 0n)
  asm_rest_step(String.eq(v, "step"), v, p, rest)

def asm_verb_ids_go(isl: Bool, +p: M.Part, +rest: List<&2, String>) -> List<&2, U64>:
  match isl:
    case True{}: []
    case False{}: ar_ids(AS.asm_parse_for(p, asm_rest_toks(p, rest)))

def asm_verb_ids(+p: M.Part, +rest: List<&2, String>) -> List<&2, U64>:
  asm_verb_ids_go(String.eq(S.arg_at(rest, 0n), "list"), p, rest)

def sc_verb_ids_go(isasm: Bool, +p: M.Part, +rest: List<&2, String>) -> List<&2, U64>:
  match isasm:
    case True{}: ar_ids(AS.asm_parse_for(p, sc_asm_toks(rest)))
    case False{}: sc_ids(M.pt_pts(p), sc_specs(arg_drop(rest, 2n)))

def sc_verb_ids(+p: M.Part, +rest: List<&2, String>) -> List<&2, U64>:
  sc_verb_ids_go(sc_is_asm(p, rest), p, rest)

def verb_ids(code: U64, +p: M.Part, +rest: List<&2, String>) -> List<&2, U64>:
  match code:
    case 3u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 4u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 7u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 9u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 10u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 11u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 12u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 13u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 14u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 15u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)}), S.u64_of(S.Sx_a{S.arg_at(rest, 1n)})]
    case 16u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)}), S.u64_of(S.Sx_a{S.arg_at(rest, 1n)})]
    case 17u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 18u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 19u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 20u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 21u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 22u64: asm_verb_ids(p, rest)
    case 24u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 25u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 26u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 28u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 29u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 31u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 32u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 33u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 35u64: sc_verb_ids(p, rest)
    case 37u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 38u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 41u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 42u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)}), S.u64_of(S.Sx_a{S.arg_at(rest, 1n)})]
    case 43u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 47u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 44u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 45u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 0n)})]
    case 48u64: [S.u64_of(S.Sx_a{S.arg_at(rest, 1n)})]
    case _: []

def batch_need_all_zz(cs: List<&2, List<&2, String>>, zz: Bool) -> Bool:
  match cs:
    case []: zz
    case +h <> t:
      match zz:
        case True{}: True{}
        case False{}:
          +c = cmd_code(S.arg_at(h, 0n))
          batch_need_all_zz(t, Bool.or(U64.is_eq(c, 2u64), U64.is_eq(c, 27u64)))

def batch_ids(cs: List<&2, List<&2, String>>, +p: M.Part, +acc: List<&2, U64>) -> List<&2, U64>:
  match cs:
    case []: acc
    case +h <> t: batch_ids(t, p, List.append(&2, U64, verb_ids(cmd_code(S.arg_at(h, 0n)), p, arg_drop(h, 1n)), acc))

def srv_ev_ids(ids: List<&2, U64>, +p: M.Part, +old: List<&2, M.CE>) -> List<&2, M.CE>:
  match ids:
    case []: old
    case h <> t: ce_merge(M.ev_for(p, h <> t, old), old)

def srv_ev_batch(all: Bool, +bcs: List<&2, List<&2, String>>, +p: M.Part, +old: List<&2, M.CE>) -> List<&2, M.CE>:
  match all:
    case True{}: M.ev_part(p, old)
    case False{}: srv_ev_ids(batch_ids(bcs, p, []), p, old)

def srv_ev_for(code: U64, +p: M.Part, +rest: List<&2, String>, +old: List<&2, M.CE>) -> List<&2, M.CE>:
  match code:
    case 2u64: M.ev_part(p, old)
    case 27u64: M.ev_part(p, old)
    case 34u64:
      +bcs = batch_split(rest, [], [])
      srv_ev_batch(batch_need_all_zz(bcs, False{}), bcs, p, old)
    case _: srv_ev_ids(verb_ids(code, p, rest), p, old)

def batch_collect(cs: List<&2, List<&2, String>>, +path: String, +p: M.Part, +old: List<&2, M.CE>, +acc: String) -> IO(String):
  match cs:
    case []: IO.pure(String, acc ++ "batch done")
    case +h <> +t:
      do IO<String>:
        v : String <- run_go(cmd_code(S.arg_at(h, 0n)), S.arg_at(h, 0n), path, arg_drop(h, 1n), p, old)
        batch_collect(t, path, p, old, acc ++ "== " ++ words(h) ++ "\n" ++ v ++ "\n")

def srv_run_one(is_batch: Bool, +code: U64, +verb: String, +path: String, +rest: List<&2, String>, +p: M.Part, +cs: List<&2, M.CE>) -> IO(String):
  match is_batch:
    case True{}: batch_collect(batch_split(rest, [], []), path, p, cs, "")
    case False{}: run_go(code, verb, path, rest, p, cs)

def req_end() -> String:
  "<<end>>"

def req_args_zz(xs: List<&2, String>, done: Bool, +rev: List<&2, String>) -> List<&2, String>:
  match xs:
    case []: List.reverse(&2, String, rev)
    case +h <> +t:
      match done:
        case True{}: List.reverse(&2, String, rev)
        case False{}:
          +stop = String.eq(h, req_end())
          req_args_zz(t, stop, Bool.pick(List<&2, String>, stop, rev, h <> rev))

def req_args(xs: List<&2, String>) -> List<&2, String>:
  req_args_zz(xs, False{}, [])

law srv_close:
  for m: Socket & Result<&1, &1, (U32 & String) & List<&2, U32>, Unit>
  for sc: List<&2, SE>
  IO(List<&2, SE>)

def srv_close(m, sc):
  (s, r) = m
  do IO<List<&2, SE>>:
    u : Unit <- Socket.close(s)
    IO.pure(List<&2, SE>, sc)

law srv_answer:
  for s: Socket
  for act: IO(String)
  for sc: List<&2, SE>
  IO(List<&2, SE>)

def srv_answer(s, act, sc):
  do IO<List<&2, SE>>:
    out : String <- act
    m : Socket & Result<&1, &1, (U32 & String) & List<&2, U32>, Unit> <- TCP.send(s, out ++ "\n")
    srv_close(m, sc)

def srv_commit_go(ok: Bool, s: Socket, +path: String, +p: M.Part, +cs: List<&2, M.CE>, +errs: String, +sc: List<&2, SE>) -> IO(List<&2, SE>):
  match ok:
    case True{}: srv_answer(s, commit_e(path, p, cs, errs), sc_put(sc, path, S.part_show(p), p, cs))
    case False{}: srv_answer(s, commit_e(path, p, cs, errs), sc)

def srv_commit(s: Socket, +path: String, +p: M.Part, +cs: List<&2, M.CE>, +sc: List<&2, SE>) -> IO(List<&2, SE>):
  +errs = part_errs(p, cs)
  srv_commit_go(Bool.and(ces_ok(cs), String.eq(errs, "")), s, path, p, cs, errs, sc)

def srv_apply(ok: Bool, s: Socket, +path: String, +p: M.Part, +m: String, +old_cs: List<&2, M.CE>, +sc: List<&2, SE>) -> IO(List<&2, SE>):
  match ok:
    case False{}: srv_answer(s, IO.pure(String, Bool.pick(String, String.is_empty(m), "error invalid-input | apply | why: edits must be (param NAME NOM [LO HI | CLASS]) with finite numbers LO <= NOM <= HI and CLASS an ISO 286 tolerance class, (node ID OP INTENT), (delete ID), (material ...), (delete-material ID), (thread ...), (part NAME NODE), (delete-part NAME), (assembly NAME ...), (delete-assembly NAME), (tag NODE KEY VALUE), (delete-tag NODE KEY), (rename-param OLD NEW) or (delete-param NAME) | fix: correct the edit syntax",
      "error invalid-input | edit | why: " ++ m ++ "\nrejected: the design was not changed")), sc)
    case True{}: srv_commit(s, path, p, M.ev_part(p, old_cs), sc)

def srv_query(s: Socket, +path: String, +verb: String, +rest: List<&2, String>, +src: String, +p: M.Part, +cs: List<&2, M.CE>, +sc: List<&2, SE>) -> IO(List<&2, SE>):
  +code = cmd_code(verb)
  srv_answer(s, srv_run_one(U64.is_eq(code, 34u64), code, verb, path, rest, p, cs), sc_put(sc, path, src, p, cs))

def srv_ps(r: S.PS, s: Socket, +path: String, +p: M.Part, +old_cs: List<&2, M.CE>, +sc: List<&2, SE>) -> IO(List<&2, SE>):
  S.PS{+ok, +xs} = r
  srv_apply(Bool.and(ok, edits_ok(xs)), s, path, edits(xs, p), cls_go(xs), old_cs, sc)

def srv_cmd(isapply: Bool, s: Socket, +path: String, +verb: String, +rest: List<&2, String>, +src: String, +p: M.Part, +old_cs: List<&2, M.CE>, +sc: List<&2, SE>) -> IO(List<&2, SE>):
  match isapply:
    case True{}: srv_ps(edits_parse(rest), s, path, p, old_cs, sc)
    case False{}: srv_query(s, path, verb, rest, src, p, srv_ev_for(cmd_code(verb), p, rest, old_cs), sc)

def srv_parse_ok(ok: Bool, +xs: List<&2, S.Sx>, s: Socket, +path: String, +verb: String, +rest: List<&2, String>, +src: String, +old_cs: List<&2, M.CE>, +sc: List<&2, SE>) -> IO(List<&2, SE>):
  match ok:
    case False{}: srv_answer(s, IO.pure(String, "error invalid-input | design @ " ++ path ++ " | why: the design file is not one complete balanced s-expression (truncated or unbalanced parentheses); nothing was evaluated | fix: restore the complete design file"), sc)
    case True{}: srv_cmd(String.eq(verb, "apply"), s, path, verb, rest, src, S.part_of(xs), old_cs, sc)

def srv_parse_ps(r: S.PS, s: Socket, +path: String, +verb: String, +rest: List<&2, String>, +src: String, +old_cs: List<&2, M.CE>, +sc: List<&2, SE>) -> IO(List<&2, SE>):
  S.PS{+ok, +xs} = r
  srv_parse_ok(ok, xs, s, path, verb, rest, src, old_cs, sc)

def srv_hit(same: Bool, s: Socket, +path: String, +verb: String, +rest: List<&2, String>, +src: String, +epart: M.Part, +ecs: List<&2, M.CE>, +sc: List<&2, SE>) -> IO(List<&2, SE>):
  match same:
    case True{}: srv_cmd(String.eq(verb, "apply"), s, path, verb, rest, src, epart, ecs, sc)
    case False{}: srv_parse_ps(S.parse(src), s, path, verb, rest, src, ecs, sc)

def srv_lookup(m: Maybe<&2, SE>, s: Socket, +path: String, +verb: String, +rest: List<&2, String>, +src: String, +sc: List<&2, SE>) -> IO(List<&2, SE>):
  match m:
    case Some{+e}:
      SE{ep, +esrc, +epart, +ecs} = e
      srv_hit(String.eq(esrc, src), s, path, verb, rest, src, epart, ecs, sc)
    case None{}: srv_parse_ps(S.parse(src), s, path, verb, rest, src, [], sc)

def srv_handle(s: Socket, +args: List<&2, String>, +sc: List<&2, SE>) -> IO(List<&2, SE>):
  +path = S.arg_at(args, 0n)
  do IO<List<&2, SE>>:
    src : String <- read_file(path)
    srv_lookup(sc_find(sc, path), s, path, S.arg_at(args, 1n), arg_drop(args, 2n), src, sc)

def trim_nl(+t: String) -> String:
  S.arg_at(MO.mo_lines(t), 0n)

def srv_req_go(s: Socket, m: Maybe<&1, String>, sc: List<&2, SE>) -> IO(List<&2, SE>):
  match m:
    case None{}:
      do IO<List<&2, SE>>:
        u : Unit <- Socket.close(s)
        IO.pure(List<&2, SE>, sc)
    case Some{path}:
      do IO<List<&2, SE>>:
        text : String <- read_file(trim_nl(path))
        srv_handle(s, req_args(MO.mo_lines(text)), sc)

law srv_req:
  for q: Socket & Result<&1, &1, (U32 & String), Maybe<&1, String>>
  for sc: List<&2, SE>
  IO(List<&2, SE>)

def srv_req(q, sc):
  (s, r) = q
  do IO<List<&2, SE>>:
    m : Maybe<&1, String> <- IO.pass(Maybe<&1, String>, r)
    srv_req_go(s, m, sc)

law srv_conn:
  for m: Listener & Result<&1, &1, (U32 & String), Socket>
  for sc: List<&2, SE>
  IO(Listener & List<&2, SE>)

def srv_conn(m, sc):
  (l, r) = m
  do IO<Listener & List<&2, SE>>:
    s : Socket <- IO.pass(Socket, r)
    q : Socket & Result<&1, &1, (U32 & String), Maybe<&1, String>> <- TCP.recv(s, 4096)
    sc2 : List<&2, SE> <- srv_req(q, sc)
    IO.pure(Listener & List<&2, SE>, (l, sc2))

law srv_loop:
  for n: Nat
  for x: Listener & List<&2, SE>
  IO(Unit)

def srv_loop(n, x):
  match n:
    case 0n: IO.print("serve request budget spent")
    case 1n+f:
      (l, sc) = x
      do IO<Unit>:
        m : Listener & Result<&1, &1, (U32 & String), Socket> <- TCP.accept(l)
        y : Listener & List<&2, SE> <- srv_conn(m, sc)
        srv_loop(f, y)

def serve(+port: U32) -> IO(Unit):
  do IO<Unit>:
    r : Result<&1, &1, (U32 & String), Listener> <- TCP.listen("127.0.0.1", port)
    l : Listener <- IO.pass(Listener, r)
    u : Unit <- IO.print("serving 127.0.0.1:" ++ U32.show(port))
    srv_loop(1000000n, (l, []))

def main_new(+path: String) -> IO(Unit):
  do IO<Unit>:
    w : Unit <- write_file(path, "(bendcad 1)
")
    IO.print("created " ++ path)

def say_go(empty: Bool, +o: String) -> IO(Unit):
  match empty:
    case True{}: IO.pure(Unit, Unit{})
    case False{}: IO.print(o)

def say(+o: String) -> IO(Unit):
  say_go(String.eq(o, ""), o)

def main_old_go(+path: String, +cmd: String, +rest: List<&2, String>, +cap: U64, +cancel: Bool) -> IO(Unit):
  do IO<Unit>:
    src : String <- read_file(path)
    o : String <- run(cmd, path, rest, src, cap, cancel)
    say(o)

def main_isnew_go(isnew: Bool, +path: String, +verb: String, +rest: List<&2, String>, +cap: U64, +cancel: Bool) -> IO(Unit):
  match isnew:
    case True{}: main_new(path)
    case False{}: main_old_go(path, verb, rest, cap, cancel)

def main_flag_go(bad: Bool, +path: String, +verb: String, +rest: List<&2, String>, +cap: U64, +cancel: Bool, +err: String) -> IO(Unit):
  match bad:
    case True{}: IO.print(E.line(T.F_invalid{}, "args", path, err, "use [--max-nodes N] [--cancelled] before the verb"))
    case False{}: main_isnew_go(String.eq(verb, "new"), path, verb, rest, cap, cancel)

def main_fl(+path: String, +fl: R.Fl) -> IO(Unit):
  R.Fl{+cap, +cancel, +verb, +rest, +err} = fl
  main_flag_go(Bool.not(String.eq(err, "")), path, verb, rest, cap, cancel, err)

def main_sel(+path: String, +tokens: List<&2, String>) -> IO(Unit):
  main_fl(path, R.parse(tokens))

def main_geo(isgeo: Bool, +args: List<&2, String>) -> IO(Unit):
  match isgeo:
    case True{}: geo_go(geo12(S.arg_at(args, 2n)), args)
    case False{}: main_sel(S.arg_at(args, 1n), arg_drop(args, 2n))

def main_view(isview: Bool, +args: List<&2, String>) -> IO(Unit):
  match isview:
    case True{}: VS.view(U64.to_u32(S.u64_of(S.Sx_a{S.arg_at(args, 2n)})), S.arg_at(args, 3n))
    case False{}: main_geo(String.eq(S.arg_at(args, 1n), "geom"), args)

def main_srv(issrv: Bool, +args: List<&2, String>) -> IO(Unit):
  match issrv:
    case True{}: serve(U64.to_u32(S.u64_of(S.Sx_a{S.arg_at(args, 2n)})))
    case False{}: main_view(String.eq(S.arg_at(args, 1n), "view"), args)

def main_go(+args: List<&2, String>) -> IO(Unit):
  main_srv(String.eq(S.arg_at(args, 1n), "serve"), args)

def main() -> IO(Unit):
  do IO<Unit>:
    args : List<String> <- IO.args()
    main_go(S.args_l(args))

