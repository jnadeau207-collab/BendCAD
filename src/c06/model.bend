import Base
import ../c00/types.bend as T
import ../c01/types.bend as V
import ../c04/types.bend as Ty
import ../c03/types.bend as G
import ../c04/ops.bend as B4
import ../base/par.bend as B
import ../base/ex.bend as E
import ../c05/exact.bend as XE
import ./xp.bend as X
import ./prof.bend as F
import ./build.bend as BD
import ./revolve.bend as RV
import ./psw.bend as PW
import ./iv.bend as I
import ../c08/bool.bend as B8
import ../c07/sol.bend as SO
import ../c07/mem.bend as Mm
import ../c07/im.bend as MM
import ../k1/fb.bend as FB
import ../c09/feat.bend as F9
import ../c12/blob.bend as BL
import ../c16/sheet.bend as SH
import ../c16/gsheet.bend as GSH
import ../c16/surf.bend as SU
import ../c16/blade.bend as BA
import ../c16/skin.bend as SK
import ../c16/skcert.bend as SC
import ../k3/div.bend as KD
import ../k2/std.bend as SD
import ../base/num.bend as NU
import ../k1/sf.bend as KSF
import ../c09/hx.bend as HX
import ./gear.bend as GR
import ./sketch.bend as SK2
import ../c09/edge.bend as ED
import ../c09/rim.bend as RM
import ../c09/cap.bend as CAP
import ../c09/shift.bend as SHF
import ../c09/local.bend as LB
import ../c09/split.bend as SPE
import ./loft.bend as LO
import ./osw.bend as OW
import ./ext.bend as EX

type Sel is Data:
  Sel{ nd: U64, k: Nat, side: U64, nm: String }

def sel_nd(s: Sel) -> U64:
  Sel{nd, k, side, nm} = s
  nd

def sel_k(s: Sel) -> Nat:
  Sel{nd, k, side, nm} = s
  k

def sel_side(s: Sel) -> U64:
  Sel{nd, k, side, nm} = s
  side

def sel_is_plane(s: Sel) -> Bool:
  U64.is_eq(sel_side(s), 2u64)

def sel_is_sketch(s: Sel) -> Bool:
  U64.is_eq(sel_side(s), 3u64)

type Hl is Data:
  Hl{ x: X.Xp, y: X.Xp, r: X.Xp }

type Hs is Data:
  Hs{ k: U64, sz: String, cls: String, x: X.Xp, y: X.Xp, r: X.Xp }

type SkS is Data:
  SkS{ src: U64, runs: List<&2, List<&2, X.Xp>>, fr: List<&2, X.Xp> }

type Op is Data:
  O_prism{ rs: List<&2, F.Region>, z0: X.Xp, z1: X.Xp }
  O_box{ x: X.Xp, y: X.Xp, z: X.Xp }
  O_cyl{ r: X.Xp, h: X.Xp }
  O_pad{ base: U64, f: Sel, rs: List<&2, F.Region>, h: X.Xp }
  O_pocket{ base: U64, f: Sel, rs: List<&2, F.Region>, d: X.Xp, thru: Bool }
  O_holes{ base: U64, f: Sel, hs: List<&2, Hl>, d: X.Xp, thru: Bool }
  O_sholes{ base: U64, f: Sel, hs: List<&2, Hs>, d: X.Xp, thru: Bool }
  O_groove{ base: U64, f: Sel, std: String, z: X.Xp }
  O_keyway{ base: U64, f: Sel, side: U64, l: X.Xp, z: X.Xp, thru: Bool }
  O_xthread{ base: U64, f: Sel, sz: String, cls: String }
  O_screw{ std: String, sz: String, l: X.Xp, thr: Bool }
  O_bearing{ g: String, part: String }
  O_gear{ m: X.Xp, z: U64, b: X.Xp, ds: X.Xp, bore: X.Xp }
  O_move{ base: U64, tx: X.Xp, ty: X.Xp, tz: X.Xp, q: U64 }
  O_rot{ base: U64, ax: U64, deg: X.Xp }
  O_unk{ name: String }
  O_blob{ fmt: U64, payload: String }
  O_revolve{ rs: List<&2, F.Region> }
  O_cone{ r: X.Xp, h: X.Xp }
  O_sph{ r: X.Xp }
  O_tor{ bigr: X.Xp, r: X.Xp }
  O_union{ a: U64, b: U64 }
  O_difference{ a: U64, b: U64 }
  O_intersection{ a: U64, b: U64 }
  O_sw_line{ z: X.Xp, rs: List<&2, F.Region>, g: U64, gd: U64, tw: U64 }
  O_sw_arc{ deg: U64, rs: List<&2, F.Region>, g: U64, gd: U64, tw: U64 }
  O_sw_path{ rs: List<&2, F.Region>, wall: Bool }
  O_loft{ z: X.Xp, bot: F.Region, top: F.Region, twist: U64, cont: U64 }
  O_chamfer{ base: U64, d: X.Xp }
  O_echamf{ base: U64, f: Sel, cx: X.Xp, cy: X.Xp, r: X.Xp, c: X.Xp, fl: Bool }
  O_lchamf{ base: U64, nd: U64, n1: String, n2: String, c: X.Xp }
  O_fillet{ base: U64, r: X.Xp }
  O_fillet_e{ base: U64, n: U64, r0: X.Xp, r1: X.Xp }
  O_draft{ base: U64, inset: X.Xp }
  O_offset{ base: U64, d: X.Xp }
  O_shell{ base: U64, t: X.Xp, open: Bool }
  O_thicken{ base: U64, t: X.Xp }
  O_pat_lin{ base: U64, nx: U64, dx: X.Xp, ny: U64, dy: X.Xp, nz: U64, dz: X.Xp }
  O_pat_circ{ base: U64, n: U64, r: X.Xp }
  O_ph_lin{ base: U64, f: Sel, nx: U64, ny: U64, dx: X.Xp, dy: X.Xp, x0: X.Xp, y0: X.Xp, r: X.Xp, d: X.Xp, thru: Bool }
  O_ph_circ{ base: U64, f: Sel, n: U64, rad: X.Xp, cx: X.Xp, cy: X.Xp, r: X.Xp, d: X.Xp, thru: Bool }
  O_flat{ l: X.Xp, w: X.Xp, t: X.Xp }
  O_bend{ base: U64, n: U64, r: X.Xp, deg: U64 }
  O_hem{ base: U64, n: U64, l: X.Xp }
  O_sheet{ t: X.Xp, w: X.Xp, l0: X.Xp, bs: List<&2, GSH.GB> }
  O_loft_open{ z: X.Xp, bot: F.Region, top: F.Region, twist: U64, cont: U64 }
  O_sw_open{ deg: U64, rs: List<&2, F.Region>, g: U64, gd: U64, tw: U64 }
  O_patch{ ps: List<&2, X.Xp> }
  O_thicken_open{ base: U64, t: X.Xp }
  O_naca4{ m: U64, p: U64, t: U64, c: X.Xp, n: U64 }
  O_blade{ secs: List<&2, U64>, z: X.Xp, tw: U64, tp: U64 }
  O_skin{ secs: List<&2, SkS> }
  O_plane{ kind: U64, base: U64, f: Sel, ax: U64, xs: List<&2, X.Xp> }
  O_prism_on{ f: Sel, rs: List<&2, F.Region>, z0: X.Xp, z1: X.Xp }
  O_sketch{ has_host: Bool, host: Sel, sk: SK2.Sk }
  O_prism_sk{ sk: U64, z0: X.Xp, z1: X.Xp }
  O_rev_sk{ sk: U64, deg: X.Xp }
  O_loft_sk{ sk: U64, to: U64 }
  O_sw_sk{ sk: U64, to: U64, rs: List<&2, F.Region> }
  O_lfillet{ base: U64, nd: U64, n1: String, n2: String, r0: X.Xp, r1: X.Xp }
  O_rim{ base: U64, nd: U64, n1: String, n2: String, r: X.Xp, fl: Bool }
  O_draft_f{ base: U64, ref: Sel, deg: X.Xp, fs: List<&2, String> }
  O_shell_f{ base: U64, t: X.Xp, fs: List<&2, String> }
  O_supp{ base: U64, txt: String }
  O_mirror{ base: U64, ax: U64, f: Sel }

type Mat is Data:
  M_create{}
  M_add{}
  M_remove{}
  M_same{}
  M_unknown{}

type Cnt is Data:
  C_any{}
  C_eq{ n: Nat }

type It is Data:
  It{ mat: Mat, fc: Cnt, fm: Cnt, sh: Cnt, ho: Cnt }

type Fx is Data:
  Fx{ mat: Mat, fc: Nat, fm: Nat, sh: Nat, ho: Nat }

type Dim is Data:
  Dm{ nom: F64, lo: F64, hi: F64 }

type Param is Data:
  Pm{ id: U64, name: String, dim: Dim, cls: String }

type Node is Data:
  Nd{ id: U64, op: Op, it: It }

type Grade is Data:
  Gr{ node: U64, grade: String, rho: F64, cte: F64, e: F64, nu: F64 }

type Thr is Data:
  Th{ node: U64, name: String, face: String, desig: String, cls: String, z0: F64, z1: F64 }

type PartRef is Data:
  PR{ name: String, node: U64 }

type AsmDef is Data:
  AD{ name: String, body: String }

type Tag is Data:
  Tg{ node: U64, key: String, val: String }

type Part is Data:
  Pt{ ps: List<&2, Param>, ns: List<&2, Node>, ms: List<&2, Grade>, ts: List<&2, Thr>, pts: List<&2, PartRef>, asms: List<&2, AsmDef>, tgs: List<&2, Tag> }

def pr_name(+r: PartRef) -> String:
  PR{+n, id} = r
  n

def pr_node(+r: PartRef) -> U64:
  PR{n, +id} = r
  id

def ad_name(+a: AsmDef) -> String:
  AD{+n, b} = a
  n

def ad_body(+a: AsmDef) -> String:
  AD{n, +b} = a
  b

def pt_ns(+p: Part) -> List<&2, Node>:
  Pt{ps, +ns, ms, ts, pts, asms, tgs} = p
  ns

def pt_ms(+p: Part) -> List<&2, Grade>:
  Pt{ps, ns, +ms, ts, pts, asms, tgs} = p
  ms

def pt_pts(+p: Part) -> List<&2, PartRef>:
  Pt{ps, ns, ms, ts, +pts, asms, tgs} = p
  pts

def pt_asms(+p: Part) -> List<&2, AsmDef>:
  Pt{ps, ns, ms, ts, pts, +asms, +tgs} = p
  asms

def tg_node(+t: Tag) -> U64:
  Tg{+n, k, v} = t
  n

def tg_key(+t: Tag) -> String:
  Tg{n, +k, v} = t
  k

def tg_same(+t: Tag, +n: U64, +k: String) -> Bool:
  Bool.and(U64.is_eq(tg_node(t), n), String.eq(tg_key(t), k))

def tg_del(xs: List<&2, Tag>, +n: U64, +k: String) -> List<&2, Tag>:
  match xs:
    case []: []
    case +h <> +t:
      +rest = tg_del(t, n, k)
      Bool.pick(List<&2, Tag>, tg_same(h, n, k), rest, h <> rest)

def tg_set(xs: List<&2, Tag>, +g: Tag) -> List<&2, Tag>:
  List.append(&2, Tag, tg_del(xs, tg_node(g), tg_key(g)), [g])

def tg_drop(xs: List<&2, Tag>, +n: U64) -> List<&2, Tag>:
  match xs:
    case []: []
    case +h <> +t:
      +rest = tg_drop(t, n)
      Bool.pick(List<&2, Tag>, U64.is_eq(tg_node(h), n), rest, h <> rest)

def pr_find_zz(xs: List<&2, PartRef>, done: Bool, +acc: Maybe<&2, U64>, +nm: String) -> Maybe<&2, U64>:
  match xs:
    case []: acc
    case +h <> +t:
      match done:
        case True{}: acc
        case False{}:
          +hit = String.eq(pr_name(h), nm)
          pr_find_zz(t, hit, Bool.pick(Maybe<&2, U64>, hit, Some{pr_node(h)}, acc), nm)

def pr_find(xs: List<&2, PartRef>, +nm: String) -> Maybe<&2, U64>:
  pr_find_zz(xs, False{}, None{}, nm)

def pr_set_hit(hit: Bool, +pre: List<&2, PartRef>, +r: PartRef, +t: List<&2, PartRef>) -> List<&2, PartRef>:
  match hit:
    case True{}: List.append(&2, PartRef, List.reverse(&2, PartRef, pre), r <> t)
    case False{}: []

def pr_set_zz(xs: List<&2, PartRef>, done: Bool, +res: List<&2, PartRef>, +pre: List<&2, PartRef>, +r: PartRef) -> List<&2, PartRef>:
  match xs:
    case []:
      match done:
        case True{}: res
        case False{}: List.reverse(&2, PartRef, r <> pre)
    case +h <> +t:
      match done:
        case True{}: res
        case False{}:
          +hit = String.eq(pr_name(h), pr_name(r))
          pr_set_zz(t, hit, pr_set_hit(hit, pre, r, t), h <> pre, r)

def pr_set(xs: List<&2, PartRef>, +r: PartRef) -> List<&2, PartRef>:
  pr_set_zz(xs, False{}, [], [], r)

def pr_del(xs: List<&2, PartRef>, +nm: String) -> List<&2, PartRef>:
  match xs:
    case []: []
    case +h <> +t:
      +rest = pr_del(t, nm)
      Bool.pick(List<&2, PartRef>, String.eq(pr_name(h), nm), rest, h <> rest)

def ad_find_zz(xs: List<&2, AsmDef>, done: Bool, +acc: Maybe<&2, String>, +nm: String) -> Maybe<&2, String>:
  match xs:
    case []: acc
    case +h <> +t:
      match done:
        case True{}: acc
        case False{}:
          +hit = String.eq(ad_name(h), nm)
          ad_find_zz(t, hit, Bool.pick(Maybe<&2, String>, hit, Some{ad_body(h)}, acc), nm)

def ad_find(xs: List<&2, AsmDef>, +nm: String) -> Maybe<&2, String>:
  ad_find_zz(xs, False{}, None{}, nm)

def ad_set_hit(hit: Bool, +pre: List<&2, AsmDef>, +a: AsmDef, +t: List<&2, AsmDef>) -> List<&2, AsmDef>:
  match hit:
    case True{}: List.append(&2, AsmDef, List.reverse(&2, AsmDef, pre), a <> t)
    case False{}: []

def ad_set_zz(xs: List<&2, AsmDef>, done: Bool, +res: List<&2, AsmDef>, +pre: List<&2, AsmDef>, +a: AsmDef) -> List<&2, AsmDef>:
  match xs:
    case []:
      match done:
        case True{}: res
        case False{}: List.reverse(&2, AsmDef, a <> pre)
    case +h <> +t:
      match done:
        case True{}: res
        case False{}:
          +hit = String.eq(ad_name(h), ad_name(a))
          ad_set_zz(t, hit, ad_set_hit(hit, pre, a, t), h <> pre, a)

def ad_set(xs: List<&2, AsmDef>, +a: AsmDef) -> List<&2, AsmDef>:
  ad_set_zz(xs, False{}, [], [], a)

def ad_del(xs: List<&2, AsmDef>, +nm: String) -> List<&2, AsmDef>:
  match xs:
    case []: []
    case +h <> +t:
      +rest = ad_del(t, nm)
      Bool.pick(List<&2, AsmDef>, String.eq(ad_name(h), nm), rest, h <> rest)

type Pl is Data:
  Pl{ m: V.Mat3, tx: F64, ty: F64, tz: F64, mi: List<&2, I.I>, ti: List<&2, I.I> }

type Ms is Data:
  Ms{ vol: I.I, area: I.I, x0: F64, x1: F64, y0: F64, y1: F64, z0: F64, z1: F64, nv: Nat, ne: Nat, nf: Nat,
    ns: Nat, genus: Nat, lin: F64 }

type Acc is Data:
  Acc{ vol: I.I, area: I.I, per: I.I }

type Bb is Data:
  Bb{ x0: F64, x1: F64, y0: F64, y1: F64, z0: F64, z1: F64 }

type Xb is Data:
  Xb{ mx: List<&2, Ms>, nc: Nat, bo: Bool, pr: String, dl: List<&2, B8.Del>, fk: List<&2, SO.KF>, sk: List<&2, F.Region> }

type Body is Data:
  Bd{ cells: List<&2, BD.Cl>, brep: Ty.Brep, fns: List<&2, BD.Fn>, pl: Pl, rv: List<&2, F.Lp>, xb: Xb }

type Dg is Data:
  Dg{ what: String, loc: String, why: String, fix: String }

type NR is Data:
  NR_ok{ b: Body, fx: Fx }
  NR_err{ kind: T.FailKind, d: Dg }

type CE is Data:
  CE{ id: U64, key: List<&2, U64>, r: NR }

type NS is Data:
  NS{ k: List<&2, U64>, lp: Nat, ce: Nat }

def nr_err(+k: T.FailKind, +w: String, +l: String, +y: String, +f: String) -> NR:
  NR_err{k, Dg{w, l, y, f}}

def nr_why(+k: T.FailKind, +d: Dg) -> String:
  Dg{+w, +l, +y, +f} = d
  " | " ++ T.FailKind.show(k) ++ " " ++ w ++ " @ " ++ l ++ " | why: " ++ y ++ " | fix: " ++ f

def nr_err_why(r: NR) -> String:
  match r:
    case NR_err{k, d}: nr_why(k, d)
    case NR_ok{b, fx}: ""

def bad(+w: String, +l: String, +y: String, +f: String) -> NR:
  nr_err(T.F_invalid{}, w, l, y, f)

def m3_id() -> V.Mat3:
  V.M3{1.0f64, 0.0f64, 0.0f64, 0.0f64, 1.0f64, 0.0f64, 0.0f64, 0.0f64, 1.0f64}

def ipts(xs: List<&2, F64>) -> List<&2, I.I>:
  match xs:
    case []: []
    case +x <> t: I.ipt(x) <> ipts(t)

def pl_id() -> Pl:
  Pl{m3_id(), 0.0f64, 0.0f64, 0.0f64, ipts([1.0f64, 0.0f64, 0.0f64, 0.0f64, 1.0f64, 0.0f64, 0.0f64, 0.0f64, 1.0f64]), ipts([0.0f64, 0.0f64, 0.0f64])}

def pe_why(+c: U64) -> String:
  match c:
    case 1u64: "nonfinite-coordinate"
    case 2u64: "zero-length-segment"
    case 3u64: "nonpositive-radius"
    case 4u64: "arc-start-off-circle"
    case 5u64: "arc-end-off-circle"
    case 6u64: "arc-endpoints-same-direction"
    case 7u64: "loop-encloses-no-area"
    case 8u64: "repeated-point"
    case 9u64: "curves-cross-or-touch"
    case 10u64: "adjacent-segments-overlap"
    case 11u64: "orientation-uncertain"
    case 12u64: "hole-outside-outer"
    case 13u64: "holes-nested"
    case 14u64: "regions-overlap"
    case 15u64: "clearance-not-certified"
    case 16u64: "arc-split-point-not-certified"
    case 17u64: "unknown-parameter"
    case 18u64: "footprint-outside-face"
    case 19u64: "footprint-contains-or-meets-existing-feature"
    case 20u64: "profile-crosses-revolve-axis"
    case 21u64: "hole-touches-revolve-axis"
    case 22u64: "axis-pinch"
    case 23u64: "consecutive-axis-segments"
    case 24u64: "surface-not-representable"
    case 25u64: "profile-reaches-path-turn-axis"
    case 26u64: "path-piece-degenerate"
    case 27u64: "path-not-tangent-continuous"
    case 28u64: "path-not-one-turn"
    case 29u64: "sweep-needs-one-loop"
    case 30u64: "wall-profile-not-closed-by-line"
    case 31u64: "outline-is-open"
    case 32u64: "path-too-close-to-itself"
    case _: "profile-error"

def pe_fix(+c: U64) -> String:
  match c:
    case 1u64: "make every coordinate expression finite"
    case 2u64: "remove the zero-length segment"
    case 3u64: "use a positive radius"
    case 4u64: "put the arc start on its circle (distance to center = radius)"
    case 5u64: "put the arc end on its circle (distance to center = radius)"
    case 6u64: "use a full circle loop or distinct arc endpoints"
    case 7u64: "give the loop at least two non-collinear pieces"
    case 8u64: "remove the repeated vertex"
    case 9u64: "separate the crossing or touching curves"
    case 10u64: "remove the backtracking segment"
    case 11u64: "give the loop a clearly nonzero area"
    case 12u64: "move the hole inside its outer loop"
    case 13u64: "do not nest holes; make an island region instead"
    case 14u64: "keep regions disjoint or put islands inside holes"
    case 15u64: "increase the clearance between these curves"
    case 16u64: "move the arc so its quadrant points are representable"
    case 17u64: "define the parameter"
    case 18u64: "keep the footprint strictly inside the selected face"
    case 19u64: "keep the footprint clear of existing features on the face"
    case 20u64: "keep the whole profile at x >= 0 (x is the radius)"
    case 21u64: "keep holes strictly off the axis"
    case 22u64: "touch the axis only along an axis segment, not at a lone vertex"
    case 23u64: "merge consecutive segments that lie on the axis"
    case 24u64: "adjust the slanted line or arc (cone apex not certifiable, or arc centre at x < 0)"
    case 25u64: "keep every path arc radius larger than the profile's reach toward its centre (radius + u > 0 on counter-clockwise arcs, radius - u > 0 on clockwise arcs)"
    case 26u64: "give every path line a non-zero length and every path arc a positive radius"
    case 27u64: "join consecutive path lines and arcs tangentially"
    case 28u64: "use one closed counter-clockwise path whose turns add up to one full turn"
    case 29u64: "give the path and the profile one loop each, without holes"
    case 30u64: "close a wall profile with one straight segment back to its start; that segment becomes the caps"
    case 31u64: "close the outline with a last segment back to its start, or use the sketch as a sweep path"
    case 32u64: "keep parts of the path further apart than the profile is wide, or use a narrower profile"
    case _: "report this"

def pe_nr(e: F.Er, +what: String) -> NR:
  F.Er{+code, +lp, +sg} = e
  nr_err(Bool.pick(T.FailKind, Bool.or(U64.is_eq(code, 11u64), Bool.or(U64.is_eq(code, 15u64),
      U64.is_eq(code, 16u64))), T.F_uncertain{}, T.F_invalid{}),
    what, "loop " ++ Nat.show(lp) ++ " segment " ++ Nat.show(sg), pe_why(code), pe_fix(code))

def iabs(+c: I.I) -> I.I:
  +l = I.i_lo(c)
  +h = I.i_hi(c)
  +s = Bool.and(F64.is_le(l, 0.0f64), F64.is_le(0.0f64, h))
  I.I{Bool.pick(F64, s, 0.0f64, F64.min(F64.abs(l), F64.abs(h))), F64.max(F64.abs(l), F64.abs(h))}

def cr_i(+ax: F64, +ay: F64, +bx: F64, +by: F64) -> I.I:
  I.iscale(I.of_ex(F.cr_ex(ax, ay, bx, by)), 0.5f64)

def pc_theta(+cx: F64, +cy: F64, +ax: F64, +ay: F64, +bx: F64, +by: F64) -> I.I:
  +c = I.of_ex(XE.orient2(cx, cy, ax, ay, bx, by))
  I.atan2q(iabs(c), I.of_ex(F.dot_ex(cx, cy, ax, ay, bx, by)))

def pc_sin(+cx: F64, +cy: F64, +ax: F64, +ay: F64, +bx: F64, +by: F64) -> I.I:
  +c = I.of_ex(XE.orient2(cx, cy, ax, ay, bx, by))
  I.idiv(iabs(c), I.isqrt(I.imul(I.of_ex(F.d2_ex(ax, ay, cx, cy)), I.of_ex(F.d2_ex(bx, by, cx, cy)))))

def arc_pc_area(p: F.Pc, +cx: F64, +cy: F64, +r: F64, +ccw: Bool) -> I.I:
  match p:
    case F.P_ln{ax, ay, bx, by}: cr_i(ax, ay, bx, by)
    case F.P_ar{+ax, +ay, px, py, w, +bx, +by}:
      +th = pc_theta(cx, cy, ax, ay, bx, by)
      +sg = I.iscale(I.imul(I.isq(I.ipt(r)), I.isub(th, pc_sin(cx, cy, ax, ay, bx, by))), 0.5f64)
      I.iadd(cr_i(ax, ay, bx, by), Bool.pick(I.I, ccw, sg, I.ineg(sg)))

def arc_pc_len(p: F.Pc, +cx: F64, +cy: F64, +r: F64) -> I.I:
  match p:
    case F.P_ln{ax, ay, bx, by}: I.isqrt(I.of_ex(F.d2_ex(ax, ay, bx, by)))
    case F.P_ar{+ax, +ay, px, py, w, +bx, +by}: I.imul(I.ipt(r), pc_theta(cx, cy, ax, ay, bx, by))

def arcs_area(ps: List<&2, F.Pc>, +cx: F64, +cy: F64, +r: F64, +ccw: Bool) -> I.I:
  match ps:
    case []: I.ipt(0.0f64)
    case p <> t: I.iadd(arc_pc_area(p, cx, cy, r, ccw), arcs_area(t, cx, cy, r, ccw))

def arcs_len(ps: List<&2, F.Pc>, +cx: F64, +cy: F64, +r: F64) -> I.I:
  match ps:
    case []: I.ipt(0.0f64)
    case p <> t: I.iadd(arc_pc_len(p, cx, cy, r), arcs_len(t, cx, cy, r))

def sg_area(s: F.Sg) -> I.I:
  match s:
    case F.G_ln{p}: arc_pc_area(p, 0.0f64, 0.0f64, 1.0f64, True{})
    case F.G_ar{cx, cy, r, ccw, ps}: arcs_area(ps, cx, cy, r, ccw)

def sg_len(s: F.Sg) -> I.I:
  match s:
    case F.G_ln{p}: arc_pc_len(p, 0.0f64, 0.0f64, 1.0f64)
    case F.G_ar{cx, cy, r, ccw, ps}: arcs_len(ps, cx, cy, r)

def sgs_area(ss: List<&2, F.Sg>) -> I.I:
  match ss:
    case []: I.ipt(0.0f64)
    case s <> t: I.iadd(sg_area(s), sgs_area(t))

def sgs_len(ss: List<&2, F.Sg>) -> I.I:
  match ss:
    case []: I.ipt(0.0f64)
    case s <> t: I.iadd(sg_len(s), sgs_len(t))

def lp_area(l: F.Lp) -> I.I:
  match l:
    case F.K_path{sgs}: sgs_area(sgs)
    case F.K_circ{cx, cy, r}: I.imul(I.pi_i(), I.isq(I.ipt(r)))

def lp_len(l: F.Lp) -> I.I:
  match l:
    case F.K_path{sgs}: sgs_len(sgs)
    case F.K_circ{cx, cy, r}: I.imul(I.iscale(I.pi_i(), 2.0f64), I.ipt(r))

def ilen(+mat: Bool, +lo: F64, +hi: F64) -> I.I:
  Bool.pick(I.I, mat, I.isub(I.ipt(hi), I.ipt(lo)), I.ipt(0.0f64))

def walls_h(ws: List<&2, BD.Wl>) -> I.I:
  match ws:
    case []: I.ipt(0.0f64)
    case w <> t:
      BD.Wl{lo, hi, ins} = w
      I.iadd(I.isub(I.ipt(hi), I.ipt(lo)), walls_h(t))

def acc_add(a: Acc, +v: I.I, +s: I.I, +p: I.I) -> Acc:
  Acc{+av, +aa, +ap} = a
  Acc{I.iadd(av, v), I.iadd(aa, s), I.iadd(ap, p)}

def ms_go(ds: List<&2, BD.Cd>, +tb: B.Tb<&2, BD.Cd>, +acc: Acc) -> Acc:
  match ds:
    case []: acc
    case +d <> t:
      +c = BD.cd_c(d)
      +l = BD.cl_lp(c)
      +a = lp_area(l)
      +pr = lp_len(l)
      +p = BD.cl_par(c)
      +has = Bool.not(Nat.is_eq(p, 0n))
      +pc = BD.cd_c(B.tb_get(BD.Cd, tb, U32.from_nat(Nat.sub(p, 1n))))
      +pm = Bool.and(has, BD.cl_mat(pc))
      +mat = BD.cl_mat(c)
      +v = I.imul(a, I.isub(ilen(mat, BD.cl_lo(c), BD.cl_hi(c)), ilen(pm, BD.cl_lo(pc), BD.cl_hi(pc))))
      +topn = Bool.pick(F64, Bool.and(mat, Bool.not(BD.cd_ttr(d))), 1.0f64, 0.0f64)
      +botn = Bool.pick(F64, Bool.and(mat, Bool.not(BD.cd_btr(d))), 1.0f64, 0.0f64)
      +tsub = Bool.pick(F64, Bool.and(pm, Bool.not(BD.cd_ttr(d))), 1.0f64, 0.0f64)
      +bsub = Bool.pick(F64, Bool.and(pm, Bool.not(BD.cd_btr(d))), 1.0f64, 0.0f64)
      +hz = I.iscale(a, F64.sub(F64.add(topn, botn), F64.add(tsub, bsub)))
      +wa = I.imul(pr, walls_h(BD.cd_ws(d)))
      ms_go(t, tb, acc_add(acc, v, I.iadd(hz, wa), I.imul(pr, I.iadd(walls_h(BD.cd_ws(d)), I.ipt(2.0f64)))))

def bb_pt(b: Bb, +x: F64, +y: F64) -> Bb:
  Bb{x0, x1, y0, y1, z0, z1} = b
  Bb{F64.min(x0, x), F64.max(x1, x), F64.min(y0, y), F64.max(y1, y), z0, z1}

def bb_pcs(ps: List<&2, F.Pc>, +b: Bb) -> Bb:
  match ps:
    case []: b
    case +p <> t: bb_pcs(t, bb_pt(b, F.pc_ax(p), F.pc_ay(p)))

def bb_lp(l: F.Lp, +b: Bb) -> Bb:
  match l:
    case F.K_path{sgs}: bb_pcs(F.sgs_pcs(sgs), b)
    case F.K_circ{+cx, +cy, +r}:
      bb_pt(bb_pt(b, I.dn(F64.sub(cx, r)), I.dn(F64.sub(cy, r))), I.up(F64.add(cx, r)), I.up(F64.add(cy, r)))

def bb_z(b: Bb, +lo: F64, +hi: F64) -> Bb:
  Bb{x0, x1, y0, y1, z0, z1} = b
  Bb{x0, x1, y0, y1, F64.min(z0, lo), F64.max(z1, hi)}

def bb_cell1(mat: Bool, +c: BD.Cl, +b: Bb) -> Bb:
  match mat:
    case True{}: bb_z(bb_lp(BD.cl_lp(c), b), BD.cl_lo(c), BD.cl_hi(c))
    case False{}: b

def bb_cells(cs: List<&2, BD.Cl>, +b: Bb) -> Bb:
  match cs:
    case []: b
    case +c <> t: bb_cells(t, bb_cell1(BD.cl_mat(c), c, b))

def inf() -> F64:
  F64.div(1.0f64, 0.0f64)

def bb_empty() -> Bb:
  Bb{inf(), F64.neg(inf()), inf(), F64.neg(inf()), inf(), F64.neg(inf())}

def amax(+a: F64, +b: F64) -> F64:
  F64.max(F64.abs(a), F64.abs(b))

def bb_m(b: Bb) -> F64:
  Bb{x0, x1, y0, y1, z0, z1} = b
  F64.max(amax(x0, x1), F64.max(amax(y0, y1), amax(z0, z1)))

def bb_wid(b: Bb, +e: F64) -> Bb:
  Bb{x0, x1, y0, y1, z0, z1} = b
  Bb{I.dn(F64.sub(x0, e)), I.up(F64.add(x1, e)), I.dn(F64.sub(y0, e)), I.up(F64.add(y1, e)),
    I.dn(F64.sub(z0, e)), I.up(F64.add(z1, e))}

def br_counts(+b: Ty.Brep) -> List<&2, Nat>:
  +nf = List.length(&2, Ty.Face, Ty.brep_fas(b))
  [List.length(&2, Ty.Vertex, Ty.brep_vs(b)), List.length(&2, Ty.Edge, Ty.brep_es(b)), nf,
    List.length(&2, Ty.Loop, Ty.brep_lps(b)), List.length(&2, Ty.Shell, Ty.brep_shs(b)), List.length(&2, Ty.Solid, Ty.brep_sos(b))]

def nth_n(xs: List<&2, Nat>, +i: Nat) -> Nat:
  match xs:
    case []: 0n
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: nth_n(t, j)

def genus_of(+b: Ty.Brep) -> Nat:
  +c = br_counts(b)
  +v = nth_n(c, 0n)
  +e = nth_n(c, 1n)
  +f = nth_n(c, 2n)
  +l = nth_n(c, 3n)
  +s = nth_n(c, 4n)
  +r = Nat.sub(l, f)
  Nat.div(Nat.sub(Nat.add(Nat.add(Nat.mul(2n, s), e), r), Nat.add(v, f)), 2n)

def pl_bb(b: Bb, p: Pl) -> Bb:
  Bb{+x0, +x1, +y0, +y1, +z0, +z1} = b
  Pl{m, +tx, +ty, +tz, mi, ti} = p
  V.M3{+a, +m2, +c, +d, +e, +f, +g, +h, +i} = m
  +px0 = F64.add(F64.add(F64.min(F64.mul(a, x0), F64.mul(a, x1)), F64.min(F64.mul(m2, y0), F64.mul(m2, y1))), F64.min(F64.mul(c, z0), F64.mul(c, z1)))
  +px1 = F64.add(F64.add(F64.max(F64.mul(a, x0), F64.mul(a, x1)), F64.max(F64.mul(m2, y0), F64.mul(m2, y1))), F64.max(F64.mul(c, z0), F64.mul(c, z1)))
  +py0 = F64.add(F64.add(F64.min(F64.mul(d, x0), F64.mul(d, x1)), F64.min(F64.mul(e, y0), F64.mul(e, y1))), F64.min(F64.mul(f, z0), F64.mul(f, z1)))
  +py1 = F64.add(F64.add(F64.max(F64.mul(d, x0), F64.mul(d, x1)), F64.max(F64.mul(e, y0), F64.mul(e, y1))), F64.max(F64.mul(f, z0), F64.mul(f, z1)))
  +pz0 = F64.add(F64.add(F64.min(F64.mul(g, x0), F64.mul(g, x1)), F64.min(F64.mul(h, y0), F64.mul(h, y1))), F64.min(F64.mul(i, z0), F64.mul(i, z1)))
  +pz1 = F64.add(F64.add(F64.max(F64.mul(g, x0), F64.mul(g, x1)), F64.max(F64.mul(h, y0), F64.mul(h, y1))), F64.max(F64.mul(i, z0), F64.mul(i, z1)))
  Bb{I.dn(F64.add(px0, tx)), I.up(F64.add(px1, tx)), I.dn(F64.add(py0, ty)), I.up(F64.add(py1, ty)),
    I.dn(F64.add(pz0, tz)), I.up(F64.add(pz1, tz))}

def ms_mk(acc: Acc, b: Bb, +lin: F64, +br: Ty.Brep) -> Ms:
  Acc{vol, +area, per} = acc
  Bb{x0, x1, y0, y1, z0, z1} = b
  +c = br_counts(br)
  Ms{I.iwiden(vol, F64.mul(I.i_hi(area), lin)), I.iwiden(area, F64.mul(I.i_hi(per), lin)), x0, x1, y0, y1, z0, z1,
    nth_n(c, 0n), nth_n(c, 1n), nth_n(c, 2n), nth_n(c, 5n), genus_of(br), lin}

def ipt_exact_zz(xs: List<&2, I.I>, zz: Bool) -> Bool:
  match xs:
    case []: zz
    case +x <> t:
      match zz:
        case False{}: False{}
        case True{}: ipt_exact_zz(t, Bool.and(F64.is_eq(I.i_lo(x), I.i_hi(x)), Bool.or(F64.is_eq(F64.abs(I.i_lo(x)), 1.0f64), F64.is_eq(I.i_lo(x), 0.0f64))))

def ipt_exact(xs: List<&2, I.I>) -> Bool:
  ipt_exact_zz(xs, True{})

def ti_pt(+t: F64, +a: I.I) -> Bool:
  Bool.and(F64.is_eq(I.i_lo(a), I.i_hi(a)), F64.is_eq(I.i_lo(a), t))

def ti_tail(xs: List<&2, I.I>) -> Bool:
  match xs:
    case []: True{}
    case +x <> t: ti_tail(t)

def ti3z(+ok: Bool, +tz: F64, xs: List<&2, I.I>) -> Bool:
  match xs:
    case []: False{}
    case z <> t: Bool.and(Bool.and(ok, ti_pt(tz, z)), ti_tail(t))

def ti3y(+ok: Bool, +ty: F64, +tz: F64, xs: List<&2, I.I>) -> Bool:
  match xs:
    case []: False{}
    case +y <> t: ti3z(Bool.and(ok, ti_pt(ty, y)), tz, t)

def ti3(+tx: F64, +ty: F64, +tz: F64, xs: List<&2, I.I>) -> Bool:
  match xs:
    case []: False{}
    case +x <> t: ti3y(ti_pt(tx, x), ty, tz, t)

def pl_exact(p: Pl) -> Bool:
  Pl{m, +tx, +ty, +tz, mi, +ti} = p
  Bool.and(ipt_exact(mi), ti3(tx, ty, tz, ti))

def i_nth(xs: List<&2, I.I>, +i: Nat) -> I.I:
  match xs:
    case []: I.ipt(F64.nan())
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: i_nth(t, j)

def pl_mi(p: Pl) -> List<&2, I.I>:
  Pl{m, tx, ty, tz, mi, ti} = p
  mi

def pl_ti(p: Pl) -> List<&2, I.I>:
  Pl{m, tx, ty, tz, mi, ti} = p
  ti

def pl_m(p: Pl) -> V.Mat3:
  Pl{m, tx, ty, tz, mi, ti} = p
  m

def pl_tx(p: Pl) -> F64:
  Pl{m, tx, ty, tz, mi, ti} = p
  tx

def pl_ty(p: Pl) -> F64:
  Pl{m, tx, ty, tz, mi, ti} = p
  ty

def pl_tz(p: Pl) -> F64:
  Pl{m, tx, ty, tz, mi, ti} = p
  tz

def bb_iv(b: Bb, +x: I.I, +y: I.I, +z: I.I) -> Bb:
  Bb{x0, x1, y0, y1, z0, z1} = b
  Bb{F64.min(x0, I.i_lo(x)), F64.max(x1, I.i_hi(x)), F64.min(y0, I.i_lo(y)), F64.max(y1, I.i_hi(y)),
    F64.min(z0, I.i_lo(z)), F64.max(z1, I.i_hi(z))}

def ext_add(+c: I.I, +e: I.I) -> I.I:
  I.I{I.dn(F64.sub(I.i_lo(c), I.i_hi(e))), I.up(F64.add(I.i_hi(c), I.i_hi(e)))}

def row_h(+mi: List<&2, I.I>, +r: Nat) -> I.I:
  +k = Nat.mul(r, 3n)
  I.isqrt(I.iadd(I.isq(i_nth(mi, k)), I.isq(i_nth(mi, Nat.add(k, 1n)))))

def row_n(+mi: List<&2, I.I>, +r: Nat) -> I.I:
  +k = Nat.mul(r, 3n)
  I.isqrt(I.iadd(I.iadd(I.isq(i_nth(mi, k)), I.isq(i_nth(mi, Nat.add(k, 1n)))), I.isq(i_nth(mi, Nat.add(k, 2n)))))

def is_pt(+a: I.I) -> Bool:
  F64.is_eq(I.i_lo(a), I.i_hi(a))

def pmul(+a: I.I, +b: I.I) -> I.I:
  +x = I.i_lo(a)
  +y = I.i_lo(b)
  +p = F64.mul(x, y)
  Bool.pick(I.I, Bool.and(Bool.and(is_pt(a), is_pt(b)), F64.is_eq(F64.fma(x, y, F64.neg(p)), 0.0f64)), I.ipt(p), I.imul(a, b))

def padd(+a: I.I, +b: I.I) -> I.I:
  +x = I.i_lo(a)
  +y = I.i_lo(b)
  +s = F64.add(x, y)
  +big = Bool.pick(F64, F64.is_le(F64.abs(y), F64.abs(x)), x, y)
  +small = Bool.pick(F64, F64.is_le(F64.abs(y), F64.abs(x)), y, x)
  Bool.pick(I.I, Bool.and(Bool.and(is_pt(a), is_pt(b)), F64.is_eq(F64.sub(s, big), small)), I.ipt(s), I.iadd(a, b))

def i_dot3(+a: List<&2, I.I>, +r: Nat, +b: List<&2, I.I>, +c: Nat, +st: Nat) -> I.I:
  +k = Nat.mul(r, 3n)
  padd(padd(pmul(i_nth(a, k), i_nth(b, c)), pmul(i_nth(a, Nat.add(k, 1n)), i_nth(b, Nat.add(c, st)))),
    pmul(i_nth(a, Nat.add(k, 2n)), i_nth(b, Nat.add(c, Nat.mul(2n, st)))))

def im_ap(+a: List<&2, I.I>, +v: List<&2, I.I>) -> List<&2, I.I>:
  [i_dot3(a, 0n, v, 0n, 1n), i_dot3(a, 1n, v, 0n, 1n), i_dot3(a, 2n, v, 0n, 1n)]

def gp_go(+mi: List<&2, I.I>, +ti: List<&2, I.I>, +x: F64, +y: F64, +z: F64) -> List<&2, I.I>:
  +w = im_ap(mi, [I.ipt(x), I.ipt(y), I.ipt(z)])
  [I.iadd(i_nth(w, 0n), i_nth(ti, 0n)), I.iadd(i_nth(w, 1n), i_nth(ti, 1n)), I.iadd(i_nth(w, 2n), i_nth(ti, 2n))]

def bb_gtor(b: Bb, +p: Pl, +cx: F64, +cy: F64, +cz: F64, +big: F64, +r: F64) -> Bb:
  +mi = pl_mi(p)
  +w = gp_go(mi, pl_ti(p), cx, cy, cz)
  +bi = I.ipt(F64.abs(big))
  +ri = I.ipt(F64.abs(r))
  bb_iv(b, ext_add(i_nth(w, 0n), I.iadd(I.imul(bi, row_h(mi, 0n)), I.imul(ri, row_n(mi, 0n)))),
    ext_add(i_nth(w, 1n), I.iadd(I.imul(bi, row_h(mi, 1n)), I.imul(ri, row_n(mi, 1n)))),
    ext_add(i_nth(w, 2n), I.iadd(I.imul(bi, row_h(mi, 2n)), I.imul(ri, row_n(mi, 2n)))))

def bb_gpt(b: Bb, +p: Pl, +x: F64, +y: F64, +z: F64) -> Bb:
  +w = gp_go(pl_mi(p), pl_ti(p), x, y, z)
  bb_iv(b, i_nth(w, 0n), i_nth(w, 1n), i_nth(w, 2n))

def bb_gsg(b: Bb, s: F.Sg, +p: Pl, +lo: F64, +hi: F64) -> Bb:
  match s:
    case F.G_ln{+q}:
      +ax = F.pc_ax(q)
      +ay = F.pc_ay(q)
      +bx = F.pc_bx(q)
      +by = F.pc_by(q)
      bb_gpt(bb_gpt(bb_gpt(bb_gpt(b, p, ax, ay, lo), p, ax, ay, hi), p, bx, by, lo), p, bx, by, hi)
    case F.G_ar{+cx, +cy, +r, ccw, ps}: bb_gtor(bb_gtor(b, p, cx, cy, lo, r, 0.0f64), p, cx, cy, hi, r, 0.0f64)

def bb_gsgs(ss: List<&2, F.Sg>, +b: Bb, +p: Pl, +lo: F64, +hi: F64) -> Bb:
  match ss:
    case []: b
    case s <> t: bb_gsgs(t, bb_gsg(b, s, p, lo, hi), p, lo, hi)

def bb_glp(l: F.Lp, +b: Bb, +p: Pl, +lo: F64, +hi: F64) -> Bb:
  match l:
    case F.K_path{sgs}: bb_gsgs(sgs, b, p, lo, hi)
    case F.K_circ{+cx, +cy, +r}: bb_gtor(bb_gtor(b, p, cx, cy, lo, r, 0.0f64), p, cx, cy, hi, r, 0.0f64)

def bb_gcell1(mat: Bool, +c: BD.Cl, +b: Bb, +p: Pl) -> Bb:
  match mat:
    case True{}: bb_glp(BD.cl_lp(c), b, p, BD.cl_lo(c), BD.cl_hi(c))
    case False{}: b

def bb_gcells(cs: List<&2, BD.Cl>, +b: Bb, +p: Pl) -> Bb:
  match cs:
    case []: b
    case +c <> t: bb_gcells(t, bb_gcell1(BD.cl_mat(c), c, b, p), p)

def prism_bb_go(ex: Bool, +bb0: Bb, +lin: F64, +pl: Pl, +cells: List<&2, BD.Cl>) -> Bb:
  match ex:
    case True{}: pl_bb(bb_wid(bb0, lin), pl)
    case False{}: bb_wid(bb_gcells(cells, bb_empty(), pl), F64.mul(2.0f64, lin))

def prism_ms(bd: Body) -> Ms:
  Bd{+cells, brep, fns, +pl, rv, xb} = bd
  +ds = BD.cds_of(cells)
  +tb = B.tb_of(BD.Cd, ds, BD.cd_pad())
  +acc = ms_go(ds, tb, Acc{I.ipt(0.0f64), I.ipt(0.0f64), I.ipt(0.0f64)})
  +bb0 = bb_cells(cells, bb_empty())
  +lin = F64.mul(bb_m(bb0), 1.7763568394002505e-15f64)
  ms_mk(acc, prism_bb_go(pl_exact(pl), bb0, lin, pl, cells), lin, brep)

def bd_rv(b: Body) -> List<&2, F.Lp>:
  Bd{cells, brep, fns, pl, rv, xb} = b
  rv

def bd_pl(b: Body) -> Pl:
  Bd{cells, brep, fns, pl, rv, xb} = b
  pl

def bd_brep(b: Body) -> Ty.Brep:
  Bd{cells, brep, fns, pl, rv, xb} = b
  brep

def xb_id() -> Xb:
  Xb{[], 0n, False{}, "", [], [], []}

def bd_xb(b: Body) -> Xb:
  Bd{cells, brep, fns, pl, rv, xb} = b
  xb

def xb_fk(x: Xb) -> List<&2, SO.KF>:
  Xb{mx, nc, bo, pr, dl, fk, sk} = x
  fk

def xb_mx(x: Xb) -> List<&2, Ms>:
  Xb{mx, nc, bo, pr, dl, fk44, sk44} = x
  mx

def xb_nc(x: Xb) -> Nat:
  Xb{mx, nc, bo, pr, dl, fk45, sk45} = x
  nc

def xb_bo(x: Xb) -> Bool:
  Xb{mx, nc, bo, pr, dl, fk46, sk46} = x
  bo

def xb_pr(x: Xb) -> String:
  Xb{mx, nc, bo, pr, dl, fk47, sk47} = x
  pr

def xb_dl(x: Xb) -> List<&2, B8.Del>:
  Xb{mx, nc, bo, pr, dl, fk48, sk48} = x
  dl

def xb_sk(x: Xb) -> List<&2, F.Region>:
  Xb{mx, nc, bo, pr, dl, fk49, sk49} = x
  sk49

def r_line(+ax: F64, +ay: F64, +bx: F64, +by: F64) -> I.I:
  +ra = I.ipt(ax)
  +rb = I.ipt(bx)
  I.idiv(I.imul(I.isub(I.ipt(by), I.ipt(ay)), I.iadd(I.iadd(I.isq(ra), I.imul(ra, rb)), I.isq(rb))), I.ipt(6.0f64))

def r_seg(+cx: F64, +cy: F64, +r: F64, +ax: F64, +ay: F64, +bx: F64, +by: F64, +ccw: Bool) -> I.I:
  +th = pc_theta(cx, cy, ax, ay, bx, by)
  +aseg = I.iscale(I.imul(I.isq(I.ipt(r)), I.isub(th, pc_sin(cx, cy, ax, ay, bx, by))), 0.5f64)
  +half = I.idiv(I.isqrt(I.of_ex(F.d2_ex(ax, ay, bx, by))), I.ipt(F64.mul(2.0f64, r)))
  +sx = I.of_ex(E.ex_add(E.ex_dif(ax, cx), E.ex_dif(bx, cx)))
  +sy = I.of_ex(E.ex_add(E.ex_dif(ay, cy), E.ex_dif(by, cy)))
  +bxu = I.idiv(sx, I.isqrt(I.iadd(I.isq(sx), I.isq(sy))))
  +cub = I.imul(I.imul(half, half), half)
  +t = I.iadd(I.imul(aseg, I.ipt(cx)), I.imul(I.iscale(I.imul(I.imul(I.isq(I.ipt(r)), I.ipt(r)), cub), F64.div(2.0f64, 3.0f64)), bxu))
  I.iadd(r_line(ax, ay, bx, by), Bool.pick(I.I, ccw, t, I.ineg(t)))

def r_pc(p: F.Pc, +cx: F64, +cy: F64, +r: F64, +ccw: Bool) -> I.I:
  match p:
    case F.P_ln{ax, ay, bx, by}: r_line(ax, ay, bx, by)
    case F.P_ar{ax, ay, px, py, w, bx, by}: r_seg(cx, cy, r, ax, ay, bx, by, ccw)

def a_pc(p: F.Pc, +cx: F64, +cy: F64, +r: F64, +ccw: Bool) -> I.I:
  match p:
    case F.P_ln{+ax, ay, +bx, by}:
      I.iscale(I.imul(I.isqrt(I.of_ex(F.d2_ex(ax, ay, bx, by))), I.iadd(I.ipt(ax), I.ipt(bx))), 0.5f64)
    case F.P_ar{+ax, +ay, px, py, w, +bx, +by}:
      +th = pc_theta(cx, cy, ax, ay, bx, by)
      +dy = I.isub(I.ipt(by), I.ipt(ay))
      I.iadd(I.imul(I.imul(I.ipt(r), I.ipt(cx)), th), I.imul(I.ipt(r), Bool.pick(I.I, ccw, dy, I.ineg(dy))))

def rpcs(ps: List<&2, F.Pc>, +cx: F64, +cy: F64, +r: F64, +ccw: Bool, +area: Bool) -> I.I:
  match ps:
    case []: I.ipt(0.0f64)
    case +p <> t:
      I.iadd(Bool.pick(I.I, area, Bool.pick(I.I, RV.pc_axis(p), I.ipt(0.0f64), a_pc(p, cx, cy, r, ccw)), r_pc(p, cx, cy, r, ccw)),
        rpcs(t, cx, cy, r, ccw, area))

def rsg(s: F.Sg, +area: Bool) -> I.I:
  match s:
    case F.G_ln{p}: rpcs([p], 0.0f64, 0.0f64, 1.0f64, True{}, area)
    case F.G_ar{cx, cy, r, ccw, ps}: rpcs(ps, cx, cy, r, ccw, area)

def rsgs(ss: List<&2, F.Sg>, +area: Bool) -> I.I:
  match ss:
    case []: I.ipt(0.0f64)
    case s <> t: I.iadd(rsg(s, area), rsgs(t, area))

def rlps(ls: List<&2, F.Lp>, +area: Bool) -> I.I:
  match ls:
    case []: I.ipt(0.0f64)
    case l <> t: I.iadd(rsgs(RV.lp_sgs(l), area), rlps(t, area))

def rbb_pcs(ps: List<&2, F.Pc>, +b: Bb) -> Bb:
  match ps:
    case []: b
    case +p <> t:
      +x = F.pc_ax(p)
      +y = F.pc_ay(p)
      rbb_pcs(t, bb_z(bb_pt(bb_pt(b, x, x), F64.neg(x), F64.neg(x)), y, y))

def rbb(ls: List<&2, F.Lp>, +b: Bb) -> Bb:
  match ls:
    case []: b
    case l <> t: rbb(t, rbb_pcs(F.lp_pcs(l), b))

def rbb_gsg(b: Bb, s: F.Sg, +p: Pl) -> Bb:
  match s:
    case F.G_ln{+q}:
      bb_gtor(bb_gtor(b, p, 0.0f64, 0.0f64, F.pc_ay(q), F.pc_ax(q), 0.0f64), p, 0.0f64, 0.0f64, F.pc_by(q), F.pc_bx(q), 0.0f64)
    case F.G_ar{+cx, +cy, +r, ccw, ps}: bb_gtor(b, p, 0.0f64, 0.0f64, cy, cx, r)

def rbb_gsgs(ss: List<&2, F.Sg>, +b: Bb, +p: Pl) -> Bb:
  match ss:
    case []: b
    case s <> t: rbb_gsgs(t, rbb_gsg(b, s, p), p)

def rbb_glps(ls: List<&2, F.Lp>, +b: Bb, +p: Pl) -> Bb:
  match ls:
    case []: b
    case l <> t:
      match l:
        case F.K_path{sgs}: rbb_glps(t, rbb_gsgs(sgs, b, p), p)
        case F.K_circ{+cx, +cy, +r}: rbb_glps(t, bb_gtor(b, p, 0.0f64, 0.0f64, cy, cx, r), p)

def rev_bb_go(ex: Bool, +bb0: Bb, +lin: F64, +pl: Pl, +rv: List<&2, F.Lp>) -> Bb:
  match ex:
    case True{}: pl_bb(bb_wid(bb0, lin), pl)
    case False{}: bb_wid(rbb_glps(rv, bb_empty(), pl), F64.mul(2.0f64, lin))

def rev_ms(+rv: List<&2, F.Lp>, +br: Ty.Brep, +pl: Pl) -> Ms:
  +tp = I.iscale(I.pi_i(), 2.0f64)
  +vol = I.imul(tp, rlps(rv, False{}))
  +area = I.imul(tp, rlps(rv, True{}))
  +bb0 = rbb(rv, bb_empty())
  +lin = F64.mul(bb_m(bb0), 1.7763568394002505e-15f64)
  +bb = rev_bb_go(pl_exact(pl), bb0, lin, pl, rv)
  ms_mk(Acc{vol, area, I.ipt(F64.mul(4.0f64, F64.mul(bb_m(bb0), 100.0f64)))}, bb, lin, br)

def ms_vol(m: Ms) -> I.I:
  Ms{vol, area, x0, x1, y0, y1, z0, z1, nv, ne, nf, ns, genus, lin} = m
  vol

def ms_ns(m: Ms) -> Nat:
  Ms{vol, area, x0, x1, y0, y1, z0, z1, nv, ne, nf, ns, genus, lin} = m
  ns

def ms_genus(m: Ms) -> Nat:
  Ms{vol, area, x0, x1, y0, y1, z0, z1, nv, ne, nf, ns, genus, lin} = m
  genus

def ms_area(m: Ms) -> I.I:
  Ms{vol, area, x0, x1, y0, y1, z0, z1, nv, ne, nf, ns, genus, lin} = m
  area

def ms_x0(m: Ms) -> F64:
  Ms{vol, area, x0, x1, y0, y1, z0, z1, nv, ne, nf, ns, genus, lin} = m
  x0

def ms_x1(m: Ms) -> F64:
  Ms{vol, area, x0, x1, y0, y1, z0, z1, nv, ne, nf, ns, genus, lin} = m
  x1

def ms_y0(m: Ms) -> F64:
  Ms{vol, area, x0, x1, y0, y1, z0, z1, nv, ne, nf, ns, genus, lin} = m
  y0

def ms_y1(m: Ms) -> F64:
  Ms{vol, area, x0, x1, y0, y1, z0, z1, nv, ne, nf, ns, genus, lin} = m
  y1

def ms_z0(m: Ms) -> F64:
  Ms{vol, area, x0, x1, y0, y1, z0, z1, nv, ne, nf, ns, genus, lin} = m
  z0

def ms_z1(m: Ms) -> F64:
  Ms{vol, area, x0, x1, y0, y1, z0, z1, nv, ne, nf, ns, genus, lin} = m
  z1

def ms_lin(m: Ms) -> F64:
  Ms{vol, area, x0, x1, y0, y1, z0, z1, nv, ne, nf, ns, genus, lin} = m
  lin

def ms_bb(+m: Ms) -> Bb:
  Bb{ms_x0(m), ms_x1(m), ms_y0(m), ms_y1(m), ms_z0(m), ms_z1(m)}

def ms_with_bb(+m: Ms, b: Bb) -> Ms:
  Ms{vol, area, x0, x1, y0, y1, z0, z1, nv, ne, nf, ns, genus, lin} = m
  Bb{nx0, nx1, ny0, ny1, nz0, nz1} = b
  Ms{vol, area, nx0, nx1, ny0, ny1, nz0, nz1, nv, ne, nf, ns, genus, lin}

def hw_nth(xs: List<&2, F64>, +i: Nat) -> F64:
  match xs:
    case []: 0.0f64
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: hw_nth(t, j)

def i_hw(+x: I.I) -> F64:
  F64.mul(0.5f64, F64.sub(I.i_hi(x), I.i_lo(x)))

def hw_list(xs: List<&2, I.I>) -> List<&2, F64>:
  match xs:
    case []: []
    case +x <> t: i_hw(x) <> hw_list(t)

def maxabs3(+b: Bb) -> List<&2, F64>:
  Bb{x0, x1, y0, y1, z0, z1} = b
  [F64.max(F64.abs(x0), F64.abs(x1)), F64.max(F64.abs(y0), F64.abs(y1)),
    F64.max(F64.abs(z0), F64.abs(z1))]

def slop_row(+h0: F64, +h1: F64, +h2: F64, +m0: F64, +m1: F64, +m2: F64, +ht: F64) -> F64:
  F64.add(F64.add(F64.add(F64.mul(h0, m0), F64.mul(h1, m1)), F64.mul(h2, m2)), ht)

def pl_slop(+b: Bb, +p: Pl) -> F64:
  +hw = hw_list(pl_mi(p))
  +ht = hw_list(pl_ti(p))
  +mx = maxabs3(b)
  +m0 = hw_nth(mx, 0n)
  +m1 = hw_nth(mx, 1n)
  +m2 = hw_nth(mx, 2n)
  F64.max(slop_row(hw_nth(hw, 0n), hw_nth(hw, 1n), hw_nth(hw, 2n), m0, m1, m2, hw_nth(ht, 0n)),
    F64.max(slop_row(hw_nth(hw, 3n), hw_nth(hw, 4n), hw_nth(hw, 5n), m0, m1, m2, hw_nth(ht, 1n)),
      slop_row(hw_nth(hw, 6n), hw_nth(hw, 7n), hw_nth(hw, 8n), m0, m1, m2, hw_nth(ht, 2n))))

def ms_placed_bb(ex: Bool, +w: Bb, +b: Bb, +p: Pl) -> Bb:
  match ex:
    case True{}: w
    case False{}: bb_wid(w, pl_slop(b, p))

def ms_placed(+s: Ms, +p: Pl) -> Ms:
  +b = ms_bb(s)
  +w = pl_bb(b, p)
  ms_with_bb(s, ms_placed_bb(pl_exact(p), w, b, p))

def body_ms_rv(rv: List<&2, F.Lp>, +bd: Body) -> Ms:
  match rv:
    case []: prism_ms(bd)
    case _ <> _: rev_ms(bd_rv(bd), bd_brep(bd), bd_pl(bd))

def body_mx(+bd: Body, m: List<&2, Ms>) -> Ms:
  match m:
    case s <> t: ms_placed(s, bd_pl(bd))
    case []: body_ms_rv(bd_rv(bd), bd)

def body_ms(+bd: Body) -> Ms:
  body_mx(bd, xb_mx(bd_xb(bd)))

def bb_shift(b: EX.Bx, +dx: F64, +dy: F64, +dz: F64) -> Bb:
  EX.Bx{x0, x1, y0, y1, z0, z1} = b
  Bb{F64.add(x0, dx), F64.add(x1, dx), F64.add(y0, dy), F64.add(y1, dy), F64.add(z0, dz), F64.add(z1, dz)}

def bb_meet(a: Bb, b: Bb) -> Bb:
  Bb{ax0, ax1, ay0, ay1, az0, az1} = a
  Bb{bx0, bx1, by0, by1, bz0, bz1} = b
  Bb{F64.max(ax0, bx0), F64.min(ax1, bx1), F64.max(ay0, by0), F64.min(ay1, by1), F64.max(az0, bz0), F64.min(az1, bz1)}

def pl_box(+br: Ty.Brep, p: Pl) -> Bb:
  Pl{m, +tx, +ty, +tz, mi, ti} = p
  V.M3{+a, +b, +c, +d, +e, +f, +g, +h, +i} = m
  bb_shift(EX.box_of(br, V.Dr{a, b, c}, V.Dr{d, e, f}, V.Dr{g, h, i}), tx, ty, tz)

def body_msx_go(on: Bool, +m: Ms, +bd: Body) -> Ms:
  match on:
    case False{}: m
    case True{}: ms_with_bb(m, bb_meet(ms_bb(m), bb_wid(pl_box(bd_brep(bd), bd_pl(bd)), F64.add(ms_lin(m), pl_slop(ms_bb(m), bd_pl(bd))))))

def unit_ent(+x: F64) -> Bool:
  Bool.or(F64.is_eq(x, 0.0f64), F64.is_eq(F64.abs(x), 1.0f64))

def pl_square(p: Pl) -> Bool:
  Pl{m, tx, ty, tz, mi, ti} = p
  V.M3{+a, +b, +c, +d, +e, +f, +g, +h, +i} = m
  Bool.and(Bool.and(unit_ent(a), Bool.and(unit_ent(b), unit_ent(c))), Bool.and(Bool.and(unit_ent(d), Bool.and(unit_ent(e), unit_ent(f))),
    Bool.and(unit_ent(g), Bool.and(unit_ent(h), unit_ent(i)))))

def has_mx(m: List<&2, Ms>) -> Bool:
  match m:
    case []: False{}
    case s <> t: True{}

def body_msx(+bd: Body) -> Ms:
  body_msx_go(Bool.and(Bool.not(Bool.and(has_mx(xb_mx(bd_xb(bd))), pl_square(bd_pl(bd)))), Bool.not(Nat.is_eq(List.length(&2, Ty.Vertex, Ty.brep_vs(bd_brep(bd))), 0n))), body_ms(bd), bd)

def xk(+v: F64) -> X.Xp:
  X.X_k{v}

def rect_rg(+x: X.Xp, +y: X.Xp) -> F.Region:
  F.Rg{F.L_path{xk(0.0f64), xk(0.0f64), [F.S_line{x, xk(0.0f64)}, F.S_line{x, y}, F.S_line{xk(0.0f64), y}]}, []}

def circ_rg(+r: X.Xp) -> F.Region:
  F.Rg{F.L_circ{xk(0.0f64), xk(0.0f64), r}, []}

def hl_rg(h: Hl) -> F.Region:
  Hl{x, y, r} = h
  F.Rg{F.L_circ{x, y, r}, []}

def hls_rgs(hs: List<&2, Hl>) -> List<&2, F.Region>:
  match hs:
    case []: []
    case h <> t: hl_rg(h) <> hls_rgs(t)

def rl_mat(r: F.Rl) -> Bool:
  match r:
    case F.K_hole{o}: False{}
    case _: True{}

def cells_new(ls: List<&2, F.Lp>, ps: List<&2, Nat>, rls: List<&2, F.Rl>, +base: Nat, +nd: U64, +k: Nat,
    +lo1: F64, +hi1: F64, +m1: Bool, +lo0: F64, +hi0: F64, +m0: Bool) -> List<&2, BD.Cl>:
  match ls:
    case []: []
    case l <> t:
      match ps:
        case []: []
        case +p <> pt:
          match rls:
            case []: []
            case +r <> rt:
              +ins = rl_mat(r)
              BD.Cl{Nat.add(base, k), p, nd, k, l, Bool.pick(Bool, ins, m1, m0), Bool.pick(F64, ins, lo1, lo0),
                Bool.pick(F64, ins, hi1, hi0)} <> cells_new(t, pt, rt, base, nd, Nat.add(k, 1n), lo1, hi1, m1, lo0, hi0, m0)

def chk_fin2(+a: F64, +b: F64) -> Bool:
  Bool.and(T.is_finite(a), Bool.and(T.is_finite(b), F64.is_lt(a, b)))

def fuel_of(+b: Ty.Brep) -> Nat:
  Nat.add(Nat.mul(4n, Nat.add(List.length(&2, Ty.Coedge, Ty.brep_ces(b)), List.length(&2, Ty.Vertex, Ty.brep_vs(b)))), 64n)

def stage_why(+c: U64) -> String:
  match c:
    case 2u64: "incidence"
    case 3u64: "edge-use"
    case 4u64: "loop-closure-or-trim"
    case 5u64: "face-kind"
    case 6u64: "ownership"
    case 7u64: "embedding"
    case 8u64: "vertex-link"
    case 9u64: "shell-connectivity"
    case 10u64: "coincident-vertices"
    case 11u64: "segment-crossing"
    case 12u64: "orientation"
    case _: "stage-unknown"

def okc(+c: Nat, +s: U64) -> U64:
  Bool.pick(U64, Ty.okd_ok(c), 0u64, s)

def pk0(+a: U64, +b: U64) -> U64:
  Bool.pick(U64, U64.is_eq(a, 0u64), b, a)

def stage_of(+b: Ty.Brep, +fuel: Nat) -> U64:
  pk0(okc(B4.brep_incid_c(b, fuel), 2u64), pk0(okc(B4.brep_use_c(b, Ty.P_manifold_solid{}, fuel), 3u64),
    pk0(okc(B4.brep_loop_c(b, fuel), 4u64), pk0(okc(B4.brep_facekind_c(b, fuel), 5u64),
      pk0(okc(B4.brep_prof_c(b, Ty.P_manifold_solid{}, fuel), 6u64), pk0(okc(B4.brep_embed_c(b, fuel), 7u64),
        pk0(okc(B4.brep_link_c(b, Ty.P_manifold_solid{}, fuel), 8u64), pk0(okc(B4.brep_conn_c(b, fuel), 9u64),
          pk0(okc(B4.brep_coin_c(b, fuel), 10u64), pk0(okc(B4.brep_xing_c(b, fuel), 11u64),
            okc(B4.brep_orient_c(b, fuel), 12u64)))))))))))

def stage_of_open(+b: Ty.Brep, +fuel: Nat) -> U64:
  pk0(okc(B4.brep_incid_c(b, fuel), 2u64), pk0(okc(B4.brep_use_c(b, Ty.P_open_shell{}, fuel), 3u64),
    pk0(okc(B4.brep_loop_c(b, fuel), 4u64), pk0(okc(B4.brep_facekind_c(b, fuel), 5u64),
      pk0(okc(B4.brep_prof_c(b, Ty.P_open_shell{}, fuel), 6u64), pk0(okc(B4.brep_embed_c(b, fuel), 7u64),
        pk0(okc(B4.brep_link_c(b, Ty.P_open_shell{}, fuel), 8u64), pk0(okc(B4.brep_conn_c(b, fuel), 9u64),
          pk0(okc(B4.brep_coin_c(b, fuel), 10u64), pk0(okc(B4.brep_xing_c(b, fuel), 11u64),
            okc(B4.brep_orient_c(b, fuel), 12u64)))))))))))

def ck_go(ok: Bool, +b: Ty.Brep, +fns: List<&2, BD.Fn>, +cs: List<&2, BD.Cl>, +pl: Pl, +what: String, +rv: List<&2, F.Lp>) -> NR:
  match ok:
    case True{}: NR_ok{Bd{cs, b, fns, pl, rv, xb_id()}, Fx{M_same{}, 0n, 0n, 0n, 0n}}
    case False{}:
      nr_err(T.F_uncertain{}, what, "brep stage " ++ stage_why(stage_of(b, fuel_of(b))),
        "the built boundary failed validation; no geometry is published", "report this design")

def tres_ok(r: Ty.TRes) -> Bool:
  match r:
    case Ty.Tok{v}: True{}
    case Ty.Terr{k}: False{}

def bt_check(bt: BD.Bt, +cs: List<&2, BD.Cl>, +pl: Pl, +what: String, +rv: List<&2, F.Lp>) -> NR:
  BD.Bt{+b0, +fns} = bt
  +b = B8.xf_sl(b0)
  ck_go(tres_ok(B4.brep_checked(b, Ty.P_manifold_solid{}, fuel_of(b))), b, fns, cs, pl, what, rv)

def ck_go_open(ok: Bool, +b: Ty.Brep, +fns: List<&2, BD.Fn>, +cs: List<&2, BD.Cl>, +pl: Pl, +what: String,
    +rv: List<&2, F.Lp>) -> NR:
  match ok:
    case True{}: NR_ok{Bd{cs, b, fns, pl, rv, xb_id()}, Fx{M_same{}, 0n, 0n, 0n, 0n}}
    case False{}:
      nr_err(T.F_uncertain{}, what, "brep stage " ++ stage_why(stage_of_open(b, fuel_of(b))),
        "the built boundary failed validation; no geometry is published", "report this design")

def bt_check_open(bt: BD.Bt, +cs: List<&2, BD.Cl>, +pl: Pl, +what: String, +rv: List<&2, F.Lp>) -> NR:
  BD.Bt{+b0, +fns} = bt
  +b = B8.xf_sl(b0)
  ck_go_open(tres_ok(B4.brep_checked(b, Ty.P_open_shell{}, fuel_of(b))), b, fns, cs, pl, what, rv)

def bd_open(+b: Body) -> Bool:
  +br = bd_brep(b)
  Bool.and(Ty.okd_ok(B4.brep_use_c(br, Ty.P_open_shell{}, fuel_of(br))),
    Bool.not(Ty.okd_ok(B4.brep_use_c(br, Ty.P_manifold_solid{}, fuel_of(br)))))

def body_of_cells(+cs: List<&2, BD.Cl>, +pl: Pl, +what: String) -> NR:
  +bt = BD.build(cs)
  bt_check(bt, cs, pl, what, [])

def prism_ck(c: F.CK, +rls: List<&2, F.Rl>, +nd: U64, +z0: F64, +z1: F64) -> NR:
  match c:
    case F.CK_err{e}: pe_nr(e, "prism profile")
    case F.CK_ok{ls, ps}:
      body_of_cells(cells_new(ls, ps, rls, 0n, nd, 0n, z0, z1, True{}, 0.0f64, 0.0f64, False{}), pl_id(), "prism")

def prism_go(ok: Bool, +rs: List<&2, F.Region>, +e: X.Env, +nd: U64, +z0: F64, +z1: F64) -> NR:
  match ok:
    case False{}: bad("prism heights", "node " ++ U64.show(nd), "need finite z0 < z1", "set z0 below z1")
    case True{}:
      +rls = F.rg_rls(rs, 0n, F.K_free{})
      prism_ck(F.prof_check(rs, e), rls, nd, z0, z1)

def op_prism(+rs: List<&2, F.Region>, +z0: X.Xp, +z1: X.Xp, +e: X.Env, +nd: U64) -> NR:
  +a = X.xp_ev(z0, e)
  +b = X.xp_ev(z1, e)
  prism_go(chk_fin2(a, b), rs, e, nd, a, b)

def find_cell_ex_zz(cs: List<&2, BD.Cd>, done: Bool, +acc: Nat, +nd: U64, +k: Nat) -> Nat:
  match cs:
    case []: acc
    case +d <> t:
      match done:
        case True{}: acc
        case False{}:
          +c = BD.cd_c(d)
          +hit = Bool.and(U64.is_eq(BD.cl_nd(c), nd), Nat.is_eq(BD.cl_k(c), k))
          find_cell_ex_zz(t, hit, Bool.pick(Nat, hit, Nat.add(BD.cl_id(c), 1n), acc), nd, k)

def find_cell_ex(cs: List<&2, BD.Cd>, +nd: U64, +k: Nat) -> Nat:
  find_cell_ex_zz(cs, False{}, 0n, nd, k)

def find_cell_nth_zz(cs: List<&2, BD.Cd>, done: Bool, +acc: Nat, +k: Nat, +i: Nat) -> Nat:
  match cs:
    case []: acc
    case +d <> t:
      match done:
        case True{}: acc
        case False{}:
          +c = BD.cd_c(d)
          +hit = Nat.is_eq(k, i)
          find_cell_nth_zz(t, hit, Bool.pick(Nat, hit, Nat.add(BD.cl_id(c), 1n), acc), k, Nat.add(i, 1n))

def find_cell_nth(cs: List<&2, BD.Cd>, +k: Nat, +i: Nat) -> Nat:
  find_cell_nth_zz(cs, False{}, 0n, k, i)

def find_cell_fb(fb: Bool, +cs: List<&2, BD.Cd>, +k: Nat, +ix: Nat) -> Nat:
  match fb:
    case True{}: find_cell_nth(cs, k, 0n)
    case False{}: ix

def find_cell(+cs: List<&2, BD.Cd>, +nd: U64, +k: Nat, +base: U64) -> Nat:
  +ix = find_cell_ex(cs, nd, k)
  find_cell_fb(Bool.and(Nat.is_eq(ix, 0n), U64.is_eq(nd, base)), cs, k, ix)

def kid_lps(cs: List<&2, BD.Cl>, +pid: Nat) -> List<&2, F.Lp>:
  match cs:
    case []: []
    case +c <> t:
      +r = kid_lps(t, pid)
      Bool.pick(List<&2, F.Lp>, Nat.is_eq(BD.cl_par(c), pid), BD.cl_lp(c) <> r, r)

def obst_rls(n: Nat) -> List<&2, F.Rl>:
  match n:
    case 0n: []
    case 1n+m: F.K_obst{0n} <> obst_rls(m)

def rl_shift(rs: List<&2, F.Rl>, +s: Nat) -> List<&2, F.Rl>:
  match rs:
    case []: []
    case r <> +t:
      match r:
        case F.K_hole{o}: F.K_hole{Nat.add(o, s)} <> rl_shift(t, s)
        case F.K_in{c}: F.K_in{c} <> rl_shift(t, s)
        case F.K_free{}: F.K_in{0n} <> rl_shift(t, s)
        case F.K_root{}: F.K_root{} <> rl_shift(t, s)
        case F.K_obst{c}: F.K_obst{c} <> rl_shift(t, s)

def lp_drop(ls: List<&2, F.Lp>, +n: Nat) -> List<&2, F.Lp>:
  match ls:
    case []: []
    case l <> +t:
      match n:
        case 0n: l <> t
        case 1n+m: lp_drop(t, m)

def n_drop(ls: List<&2, Nat>, +n: Nat) -> List<&2, Nat>:
  match ls:
    case []: []
    case l <> +t:
      match n:
        case 0n: l <> t
        case 1n+m: n_drop(t, m)

def rl_drop(ls: List<&2, F.Rl>, +n: Nat) -> List<&2, F.Rl>:
  match ls:
    case []: []
    case l <> +t:
      match n:
        case 0n: l <> t
        case 1n+m: rl_drop(t, m)

def par_map(ps: List<&2, Nat>, +opar: Nat, +m1: Nat, +base: Nat) -> List<&2, Nat>:
  match ps:
    case []: []
    case +p <> t:
      Bool.pick(Nat, Nat.is_eq(p, 1n), opar, Nat.add(base, Nat.sub(p, m1))) <> par_map(t, opar, m1, base)

def feat_ck(c: F.CK, +rls: List<&2, F.Rl>, +m1: Nat, +opar: Nat, +cs: List<&2, BD.Cl>, +nd: U64,
    +lo1: F64, +hi1: F64, +mat1: Bool, +lo0: F64, +hi0: F64, +pl: Pl, +what: String) -> NR:
  match c:
    case F.CK_err{e}: pe_nr(e, what ++ " footprint")
    case F.CK_ok{+ls, +ps}:
      +base = List.length(&2, BD.Cl, cs)
      body_of_cells(List.append(&2, BD.Cl, cs, cells_new(lp_drop(ls, m1), par_map(n_drop(ps, m1), opar, m1, base),
        rl_drop(rls, m1), base, nd, 0n, lo1, hi1, mat1, lo0, hi0, True{})), pl, what)

def feat_ev(r: F.EV, +o: BD.Cl, +cs: List<&2, BD.Cl>, +rs: List<&2, F.Region>, +nd: U64, +lo1: F64, +hi1: F64,
    +mat1: Bool, +pl: Pl, +what: String) -> NR:
  match r:
    case F.EV_err{e}: pe_nr(e, what ++ " footprint")
    case F.EV_ok{fls}:
      +id1 = Nat.add(BD.cl_id(o), 1n)
      +kids = kid_lps(cs, id1)
      +nk = List.length(&2, F.Lp, kids)
      +m1 = Nat.add(nk, 1n)
      +rls = List.append(&2, F.Rl, F.K_root{} <> obst_rls(nk), rl_shift(F.rg_rls(rs, 0n, F.K_free{}), m1))
      feat_ck(F.check(List.append(&2, F.Lp, BD.cl_lp(o) <> kids, fls), rls), rls, m1, id1, cs, nd, lo1, hi1,
        mat1, BD.cl_lo(o), BD.cl_hi(o), pl, what)

def bd_cells(b: Body) -> List<&2, BD.Cl>:
  Bd{cells, brep, fns, pl, rv, xb} = b
  cells

def bd_fns(b: Body) -> List<&2, BD.Fn>:
  Bd{cells, brep, fns, pl, rv, xb} = b
  fns

def ivl(+kind: U64, +side: U64, +lo: F64, +hi: F64, +a: F64, +thru: Bool) -> List<&2, F64>:
  match kind:
    case 0u64: Bool.pick(List<&2, F64>, U64.is_eq(side, 0u64), [lo, F64.add(hi, a), 1.0f64], [F64.sub(lo, a), hi, 1.0f64])
    case _:
      Bool.pick(List<&2, F64>, thru, [0.0f64, 0.0f64, 0.0f64],
        Bool.pick(List<&2, F64>, U64.is_eq(side, 0u64), [lo, F64.sub(hi, a), 1.0f64], [F64.add(lo, a), hi, 1.0f64]))

def f_nth(xs: List<&2, F64>, +i: Nat) -> F64:
  match xs:
    case []: 0.0f64
    case x <> t:
      match i:
        case 0n: x
        case 1n+j: f_nth(t, j)

def kind_what(+kind: U64) -> String:
  match kind:
    case 0u64: "pad"
    case 1u64: "pocket"
    case _: "holes"

def q_mat(+q: U64) -> V.Mat3:
  match q:
    case 1u64: V.M3{0.0f64, F64.neg(1.0f64), 0.0f64, 1.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 1.0f64}
    case 2u64: V.M3{F64.neg(1.0f64), 0.0f64, 0.0f64, 0.0f64, F64.neg(1.0f64), 0.0f64, 0.0f64, 0.0f64, 1.0f64}
    case 3u64: V.M3{0.0f64, 1.0f64, 0.0f64, F64.neg(1.0f64), 0.0f64, 0.0f64, 0.0f64, 0.0f64, 1.0f64}
    case 4u64: V.M3{1.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, F64.neg(1.0f64), 0.0f64, 1.0f64, 0.0f64}
    case 5u64: V.M3{0.0f64, 0.0f64, 1.0f64, 0.0f64, 1.0f64, 0.0f64, F64.neg(1.0f64), 0.0f64, 0.0f64}
    case _: m3_id()

def m3_mul(a: V.Mat3, b: V.Mat3) -> V.Mat3:
  V.M3{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7, +a8} = a
  V.M3{+b0, +b1, +b2, +b3, +b4, +b5, +b6, +b7, +b8} = b
  V.M3{F64.add(F64.add(F64.mul(a0, b0), F64.mul(a1, b3)), F64.mul(a2, b6)),
    F64.add(F64.add(F64.mul(a0, b1), F64.mul(a1, b4)), F64.mul(a2, b7)),
    F64.add(F64.add(F64.mul(a0, b2), F64.mul(a1, b5)), F64.mul(a2, b8)),
    F64.add(F64.add(F64.mul(a3, b0), F64.mul(a4, b3)), F64.mul(a5, b6)),
    F64.add(F64.add(F64.mul(a3, b1), F64.mul(a4, b4)), F64.mul(a5, b7)),
    F64.add(F64.add(F64.mul(a3, b2), F64.mul(a4, b5)), F64.mul(a5, b8)),
    F64.add(F64.add(F64.mul(a6, b0), F64.mul(a7, b3)), F64.mul(a8, b6)),
    F64.add(F64.add(F64.mul(a6, b1), F64.mul(a7, b4)), F64.mul(a8, b7)),
    F64.add(F64.add(F64.mul(a6, b2), F64.mul(a7, b5)), F64.mul(a8, b8))}

def m3_ap(m: V.Mat3, +x: F64, +y: F64, +z: F64) -> List<&2, F64>:
  V.M3{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7, +a8} = m
  [F64.add(F64.add(F64.mul(a0, x), F64.mul(a1, y)), F64.mul(a2, z)),
    F64.add(F64.add(F64.mul(a3, x), F64.mul(a4, y)), F64.mul(a5, z)),
    F64.add(F64.add(F64.mul(a6, x), F64.mul(a7, y)), F64.mul(a8, z))]

def m3_l(m: V.Mat3) -> List<&2, F64>:
  V.M3{a0, a1, a2, a3, a4, a5, a6, a7, a8} = m
  [a0, a1, a2, a3, a4, a5, a6, a7, a8]

def im_mul(+a: List<&2, I.I>, +b: List<&2, I.I>) -> List<&2, I.I>:
  [i_dot3(a, 0n, b, 0n, 3n), i_dot3(a, 0n, b, 1n, 3n), i_dot3(a, 0n, b, 2n, 3n),
    i_dot3(a, 1n, b, 0n, 3n), i_dot3(a, 1n, b, 1n, 3n), i_dot3(a, 1n, b, 2n, 3n),
    i_dot3(a, 2n, b, 0n, 3n), i_dot3(a, 2n, b, 1n, 3n), i_dot3(a, 2n, b, 2n, 3n)]

def pl_move(p: Pl, +q: U64, +dx: F64, +dy: F64, +dz: F64) -> Pl:
  Pl{m, tx, ty, tz, mi, +ti} = p
  +r = q_mat(q)
  +t = m3_ap(r, tx, ty, tz)
  +ri = ipts(m3_l(r))
  +tr = im_ap(ri, ti)
  Pl{m3_mul(r, m), F64.add(f_nth(t, 0n), dx), F64.add(f_nth(t, 1n), dy), F64.add(f_nth(t, 2n), dz), im_mul(ri, mi),
    [padd(i_nth(tr, 0n), I.ipt(dx)), padd(i_nth(tr, 1n), I.ipt(dy)), padd(i_nth(tr, 2n), I.ipt(dz))]}

def rot_im(+ax: U64, +c: I.I, +s: I.I) -> List<&2, I.I>:
  +o = I.ipt(1.0f64)
  +z = I.ipt(0.0f64)
  Bool.pick(List<&2, I.I>, U64.is_eq(ax, 0u64), [o, z, z, z, c, I.ineg(s), z, s, c],
    Bool.pick(List<&2, I.I>, U64.is_eq(ax, 1u64), [c, z, s, z, o, z, I.ineg(s), z, c], [c, I.ineg(s), z, s, c, z, z, z, o]))

def im_mid(xs: List<&2, I.I>) -> List<&2, F64>:
  match xs:
    case []: []
    case +x <> t: I.imid(x) <> im_mid(t)

def m3_of(+xs: List<&2, F64>) -> V.Mat3:
  V.M3{f_nth(xs, 0n), f_nth(xs, 1n), f_nth(xs, 2n), f_nth(xs, 3n), f_nth(xs, 4n), f_nth(xs, 5n), f_nth(xs, 6n), f_nth(xs, 7n), f_nth(xs, 8n)}

def pl_rot(p: Pl, +ax: U64, +sc: List<&2, I.I>) -> Pl:
  Pl{m, tx, ty, tz, mi, ti} = p
  +ri = rot_im(ax, i_nth(sc, 0n), i_nth(sc, 1n))
  +r = m3_of(im_mid(ri))
  +t = m3_ap(r, tx, ty, tz)
  Pl{m3_mul(r, m), f_nth(t, 0n), f_nth(t, 1n), f_nth(t, 2n), im_mul(ri, mi), im_ap(ri, ti)}

def pl_cat(a: Pl, b: Pl) -> Pl:
  Pl{+m, +tx, +ty, +tz, +mi, +ti} = a
  Pl{+bm, +bx, +by, +bz, +bmi, +bti} = b
  +t = m3_ap(m, bx, by, bz)
  +tr = im_ap(mi, bti)
  Pl{m3_mul(m, bm), F64.add(f_nth(t, 0n), tx), F64.add(f_nth(t, 1n), ty), F64.add(f_nth(t, 2n), tz), im_mul(mi, bmi),
    [padd(i_nth(tr, 0n), i_nth(ti, 0n)), padd(i_nth(tr, 1n), i_nth(ti, 1n)), padd(i_nth(tr, 2n), i_nth(ti, 2n))]}

def v3_p(+x: F64, +y: F64, +z: F64) -> String:
  "(" ++ NU.f_show(F64.add(x, 0.0f64)) ++ "," ++ NU.f_show(F64.add(y, 0.0f64)) ++ "," ++ NU.f_show(F64.add(z, 0.0f64)) ++ ")"

def pl_proof(p: Pl) -> String:
  Pl{m, +tx, +ty, +tz, mi, ti} = p
  V.M3{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7, +a8} = m
  "datum-plane o=" ++ v3_p(tx, ty, tz) ++ " x=" ++ v3_p(a0, a3, a6) ++ " y=" ++ v3_p(a1, a4, a7) ++ " n=" ++ v3_p(a2, a5, a8)

def bd_is_plane(+b: Body) -> Bool:
  String.starts_with(xb_pr(bd_xb(b)), "datum-plane")

def bd_is_sketch(+b: Body) -> Bool:
  String.starts_with(xb_pr(bd_xb(b)), "sketch")

def xb_move_go(isp: Bool, +x: Xb, +p: Pl) -> Xb:
  match isp:
    case False{}: x
    case True{}: Xb{xb_mx(x), xb_nc(x), xb_bo(x), pl_proof(p), xb_dl(x), xb_fk(x), xb_sk(x)}

def xb_move_pl(+b: Body, +p: Pl) -> Xb:
  xb_move_go(bd_is_plane(b), bd_xb(b), p)

def op_move(+b: Body, +tx: X.Xp, +ty: X.Xp, +tz: X.Xp, +q: U64, +e: X.Env, +nd: U64) -> NR:
  +x = X.xp_ev(tx, e)
  +y = X.xp_ev(ty, e)
  +z = X.xp_ev(tz, e)
  +ok = Bool.and(T.is_finite(x), Bool.and(T.is_finite(y), Bool.and(T.is_finite(z), U64.is_lt(q, 6u64))))
  +np = pl_move(bd_pl(b), q, x, y, z)
  Bool.pick(NR, ok, NR_ok{Bd{bd_cells(b), bd_brep(b), bd_fns(b), np, bd_rv(b), xb_move_pl(b, np)}, Fx{M_same{}, 0n, 0n, 0n, 0n}},
    bad("move", "node " ++ U64.show(nd), "nonfinite-translation-or-bad-turn", "finite offsets and a turn code 0-5"))

def op_rot(+b: Body, +ax: U64, +deg: X.Xp, +e: X.Env, +nd: U64) -> NR:
  +d = X.xp_ev(deg, e)
  +ok = Bool.and(Bool.and(T.is_finite(d), F64.is_le(F64.abs(d), 1000000.0f64)), U64.is_lt(ax, 3u64))
  +np = pl_rot(bd_pl(b), ax, I.sin_cos_deg(d))
  Bool.pick(NR, ok, NR_ok{Bd{bd_cells(b), bd_brep(b), bd_fns(b), np, bd_rv(b), xb_move_pl(b, np)}, Fx{M_same{}, 0n, 0n, 0n, 0n}},
    bad("rotate", "node " ++ U64.show(nd), "bad-axis-or-angle", "an axis x, y or z and a finite angle in degrees with |angle| <= 1000000"))

def seg_w(s: F.Seg, +e: X.Env, +acc: List<&2, U64>) -> List<&2, U64>:
  match s:
    case F.S_line{x, y}: 21u64 <> X.xp_w(x, e, X.xp_w(y, e, acc))
    case F.S_arc{cx, cy, r, x, y, ccw}:
      22u64 <> Bool.pick(U64, ccw, 1u64, 0u64) <> X.xp_w(cx, e, X.xp_w(cy, e, X.xp_w(r, e, X.xp_w(x, e, X.xp_w(y, e, acc)))))

def segs_w(ss: List<&2, F.Seg>, +e: X.Env, +acc: List<&2, U64>) -> List<&2, U64>:
  match ss:
    case []: 29u64 <> acc
    case s <> t: seg_w(s, e, segs_w(t, e, acc))

def loop_w(l: F.Loop, +e: X.Env, +acc: List<&2, U64>) -> List<&2, U64>:
  match l:
    case F.L_path{x, y, segs}: 31u64 <> X.xp_w(x, e, X.xp_w(y, e, segs_w(segs, e, acc)))
    case F.L_open{x, y, segs}: 33u64 <> X.xp_w(x, e, X.xp_w(y, e, segs_w(segs, e, acc)))
    case F.L_circ{cx, cy, r}: 32u64 <> X.xp_w(cx, e, X.xp_w(cy, e, X.xp_w(r, e, acc)))

def loops_w(ls: List<&2, F.Loop>, +e: X.Env, +acc: List<&2, U64>) -> List<&2, U64>:
  match ls:
    case []: 39u64 <> acc
    case l <> t: loop_w(l, e, loops_w(t, e, acc))

def rgs_w(rs: List<&2, F.Region>, +e: X.Env, +acc: List<&2, U64>) -> List<&2, U64>:
  match rs:
    case []: 49u64 <> acc
    case r <> t:
      F.Rg{o, hs} = r
      41u64 <> loop_w(o, e, loops_w(hs, e, rgs_w(t, e, acc)))

def hls_w(hs: List<&2, Hl>, +e: X.Env, +acc: List<&2, U64>) -> List<&2, U64>:
  match hs:
    case []: 59u64 <> acc
    case h <> t:
      Hl{x, y, r} = h
      51u64 <> X.xp_w(x, e, X.xp_w(y, e, X.xp_w(r, e, hls_w(t, e, acc))))

def chars_w(cs: List<&2, Char>, +acc: List<&2, U64>) -> List<&2, U64>:
  match cs:
    case []: acc
    case c <> t: U32.to_u64(Char.to_u32(c)) <> chars_w(t, acc)

def sel_w(s: Sel, +acc: List<&2, U64>) -> List<&2, U64>:
  Sel{nd, k, side, +nm} = s
  nd <> U64.from_nat(k) <> side <> U64.from_nat(String.length(nm)) <> chars_w(String.to_list(nm), acc)

def str_w(+s: String, +acc: List<&2, U64>) -> List<&2, U64>:
  U64.from_nat(String.length(s)) <> chars_w(String.to_list(s), acc)

def hss_w(hs: List<&2, Hs>, +e: X.Env, +acc: List<&2, U64>) -> List<&2, U64>:
  match hs:
    case []: 58u64 <> acc
    case h <> t:
      Hs{k, +sz, +cls, x, y, r} = h
      52u64 <> k <> str_w(sz, str_w(cls, X.xp_w(x, e, X.xp_w(y, e, X.xp_w(r, e, hss_w(t, e, acc))))))

def xps_w(xs: List<&2, X.Xp>, +e: X.Env, +acc: List<&2, U64>) -> List<&2, U64>:
  match xs:
    case []: 61u64 <> acc
    case x <> t: X.xp_w(x, e, xps_w(t, e, acc))

def us_w_go(xs: List<&2, U64>, +acc: List<&2, U64>) -> List<&2, U64>:
  match xs:
    case []: acc
    case +h <> t: h <> us_w_go(t, acc)

def us_w(+xs: List<&2, U64>, +acc: List<&2, U64>) -> List<&2, U64>:
  U64.from_nat(List.length(&2, U64, xs)) <> us_w_go(xs, acc)

def runs_w(rs: List<&2, List<&2, X.Xp>>, +e: X.Env, +acc: List<&2, U64>) -> List<&2, U64>:
  match rs:
    case []: 62u64 <> acc
    case r <> t: xps_w(r, e, runs_w(t, e, acc))

def sks_w(ss: List<&2, SkS>, +e: X.Env, +acc: List<&2, U64>) -> List<&2, U64>:
  match ss:
    case []: 63u64 <> acc
    case SkS{src, rs, fr} <> t: src <> runs_w(rs, e, xps_w(fr, e, sks_w(t, e, acc)))

def gbs_w(bs: List<&2, GSH.GB>, +e: X.Env) -> List<&2, U64>:
  match bs:
    case []: []
    case +b <> +r: Bool.pick(U64, GSH.gb_up(b), 1u64, 0u64) <> X.xp_w(GSH.gb_r(b), e, X.xp_w(GSH.gb_l(b), e, gbs_w(r, e)))

def strs_w(ss: List<&2, String>, +acc: List<&2, U64>) -> List<&2, U64>:
  match ss:
    case []: 99u64 <> acc
    case +s <> t: str_w(s, strs_w(t, acc))

def op_w(o: Op, +e: X.Env) -> List<&2, U64>:
  match o:
    case O_prism{rs, z0, z1}: 1u64 <> rgs_w(rs, e, X.xp_w(z0, e, X.xp_w(z1, e, [])))
    case O_box{x, y, z}: 2u64 <> X.xp_w(x, e, X.xp_w(y, e, X.xp_w(z, e, [])))
    case O_cyl{r, h}: 3u64 <> X.xp_w(r, e, X.xp_w(h, e, []))
    case O_pad{base, f, rs, h}: 4u64 <> base <> sel_w(f, rgs_w(rs, e, X.xp_w(h, e, [])))
    case O_pocket{base, f, rs, d, thru}:
      5u64 <> base <> Bool.pick(U64, thru, 1u64, 0u64) <> sel_w(f, rgs_w(rs, e, X.xp_w(d, e, [])))
    case O_holes{base, f, hs, d, thru}:
      6u64 <> base <> Bool.pick(U64, thru, 1u64, 0u64) <> sel_w(f, hls_w(hs, e, X.xp_w(d, e, [])))
    case O_sholes{base, f, hs, d, thru}:
      47u64 <> base <> Bool.pick(U64, thru, 1u64, 0u64) <> sel_w(f, hss_w(hs, e, X.xp_w(d, e, [])))
    case O_groove{base, f, +std, z}: 48u64 <> base <> sel_w(f, str_w(std, X.xp_w(z, e, [])))
    case O_xthread{base, f, +sz, +cls}: 50u64 <> base <> sel_w(f, str_w(sz, str_w(cls, [])))
    case O_screw{+std, +sz, l, thr}: 51u64 <> Bool.pick(U64, thr, 1u64, 0u64) <> str_w(std, str_w(sz, X.xp_w(l, e, [])))
    case O_bearing{+g, +part}: 53u64 <> str_w(g, str_w(part, []))
    case O_gear{m, z, b, ds, bore}: 54u64 <> z <> X.xp_w(m, e, X.xp_w(b, e, X.xp_w(ds, e, X.xp_w(bore, e, []))))
    case O_keyway{base, f, side, l, z, thru}: 49u64 <> base <> side <> Bool.pick(U64, thru, 1u64, 0u64) <> sel_w(f, X.xp_w(l, e, X.xp_w(z, e, [])))
    case O_move{base, tx, ty, tz, q}: 7u64 <> base <> q <> X.xp_w(tx, e, X.xp_w(ty, e, X.xp_w(tz, e, [])))
    case O_rot{base, ax, deg}: 12u64 <> base <> ax <> X.xp_w(deg, e, [])
    case O_unk{name}: [13u64]
    case O_blob{fmt, +payload}: 31u64 <> fmt <> BL.fnv_s(payload) <> U64.from_nat(BL.s_len(payload)) <> []
    case O_revolve{rs}: 8u64 <> rgs_w(rs, e, [])
    case O_cone{r, h}: 9u64 <> X.xp_w(r, e, X.xp_w(h, e, []))
    case O_sph{r}: 10u64 <> X.xp_w(r, e, [])
    case O_tor{bigr, r}: 11u64 <> X.xp_w(bigr, e, X.xp_w(r, e, []))
    case O_union{a, b}: B8.tag_union() <> a <> b <> []
    case O_difference{a, b}: B8.tag_diff() <> a <> b <> []
    case O_intersection{a, b}: B8.tag_inter() <> a <> b <> []
    case O_sw_line{z, rs, g, gd, tw}: 17u64 <> g <> gd <> tw <> X.xp_w(z, e, rgs_w(rs, e, []))
    case O_sw_arc{deg, rs, g, gd, tw}: 18u64 <> deg <> g <> gd <> tw <> rgs_w(rs, e, [])
    case O_sw_path{rs, +wall}: Bool.pick(U64, wall, 45u64, 44u64) <> rgs_w(rs, e, [])
    case O_loft{z, bot, top, twist, cont}: 19u64 <> twist <> cont <> X.xp_w(z, e, rgs_w([bot, top], e, []))
    case O_chamfer{base, d}: 20u64 <> base <> X.xp_w(d, e, [])
    case O_echamf{base, f, cx, cy, r, c, fl}: Bool.pick(U64, fl, 43u64, 41u64) <> base <> sel_w(f, X.xp_w(cx, e, X.xp_w(cy, e, X.xp_w(r, e, X.xp_w(c, e, [])))))
    case O_lchamf{base, nd, +n1, +n2, c}: 42u64 <> base <> nd <> U64.from_nat(String.length(n1)) <> chars_w(String.to_list(n1), U64.from_nat(String.length(n2)) <> chars_w(String.to_list(n2), X.xp_w(c, e, [])))
    case O_fillet{base, r}: 21u64 <> base <> X.xp_w(r, e, [])
    case O_fillet_e{base, n, r0, r1}: 22u64 <> base <> n <> X.xp_w(r0, e, X.xp_w(r1, e, []))
    case O_draft{base, inset}: 23u64 <> base <> X.xp_w(inset, e, [])
    case O_offset{base, d}: 24u64 <> base <> X.xp_w(d, e, [])
    case O_shell{base, t, open}: 25u64 <> base <> Bool.pick(U64, open, 1u64, 0u64) <> X.xp_w(t, e, [])
    case O_thicken{base, t}: 26u64 <> base <> X.xp_w(t, e, [])
    case O_pat_lin{base, nx, dx, ny, dy, nz, dz}:
      27u64 <> base <> nx <> ny <> nz <> X.xp_w(dx, e, X.xp_w(dy, e, X.xp_w(dz, e, [])))
    case O_pat_circ{base, n, r}: 28u64 <> base <> n <> X.xp_w(r, e, [])
    case O_ph_lin{base, f, nx, ny, dx, dy, x0, y0, r, d, thru}:
      29u64 <> base <> nx <> ny <> Bool.pick(U64, thru, 1u64, 0u64) <> sel_w(f, X.xp_w(dx, e, X.xp_w(dy, e, X.xp_w(x0, e, X.xp_w(y0, e, X.xp_w(r, e, X.xp_w(d, e, [])))))))
    case O_ph_circ{base, f, n, rad, cx, cy, r, d, thru}:
      30u64 <> base <> n <> Bool.pick(U64, thru, 1u64, 0u64) <> sel_w(f, X.xp_w(rad, e, X.xp_w(cx, e, X.xp_w(cy, e, X.xp_w(r, e, X.xp_w(d, e, []))))))
    case O_flat{l, w, t}: 32u64 <> X.xp_w(l, e, X.xp_w(w, e, X.xp_w(t, e, [])))
    case O_bend{base, n, r, deg}: 33u64 <> base <> n <> deg <> X.xp_w(r, e, [])
    case O_hem{base, n, l}: 34u64 <> base <> n <> X.xp_w(l, e, [])
    case O_sheet{t, w, l0, bs}: 71u64 <> X.xp_w(t, e, X.xp_w(w, e, X.xp_w(l0, e, gbs_w(bs, e))))
    case O_loft_open{z, bot, top, twist, cont}: 35u64 <> twist <> cont <> X.xp_w(z, e, rgs_w([bot, top], e, []))
    case O_sw_open{deg, rs, g, gd, tw}: 36u64 <> deg <> g <> gd <> tw <> rgs_w(rs, e, [])
    case O_patch{ps}: 37u64 <> xps_w(ps, e, [])
    case O_thicken_open{base, t}: 38u64 <> base <> X.xp_w(t, e, [])
    case O_naca4{m, p, t, c, n}: 39u64 <> m <> p <> t <> n <> X.xp_w(c, e, [])
    case O_blade{secs, z, tw, tp}: 40u64 <> tw <> tp <> us_w(secs, X.xp_w(z, e, []))
    case O_skin{secs}: 46u64 <> sks_w(secs, e, [])
    case O_plane{kind, base, f, ax, xs}: 72u64 <> kind <> base <> ax <> sel_w(f, xps_w(xs, e, []))
    case O_prism_on{f, rs, z0, z1}: 73u64 <> sel_w(f, rgs_w(rs, e, X.xp_w(z0, e, X.xp_w(z1, e, []))))
    case O_sketch{hh, host, sk}: 74u64 <> Bool.pick(U64, hh, 1u64, 0u64) <> sel_w(host, SK2.sk_w(sk, e, []))
    case O_prism_sk{sk, z0, z1}: 75u64 <> sk <> X.xp_w(z0, e, X.xp_w(z1, e, []))
    case O_rev_sk{sk, deg}: 76u64 <> sk <> X.xp_w(deg, e, [])
    case O_loft_sk{sk, to}: [82u64, sk, to]
    case O_sw_sk{sk, to, rs}: 83u64 <> sk <> to <> rgs_w(rs, e, [])
    case O_lfillet{base, nd, +n1, +n2, r0, r1}: 77u64 <> base <> nd <> str_w(n1, str_w(n2, X.xp_w(r0, e, X.xp_w(r1, e, []))))
    case O_rim{base, nd, +n1, +n2, r, fl}: 85u64 <> Bool.pick(U64, fl, 1u64, 0u64) <> base <> nd <> str_w(n1, str_w(n2, X.xp_w(r, e, [])))
    case O_draft_f{base, ref, deg, fs}: 78u64 <> base <> sel_w(ref, X.xp_w(deg, e, strs_w(fs, [])))
    case O_shell_f{base, t, fs}: 79u64 <> base <> X.xp_w(t, e, strs_w(fs, []))
    case O_supp{base, txt}: 80u64 <> base <> strs_w([txt], [])
    case O_mirror{base, ax, f}: 81u64 <> base <> ax <> sel_w(f, [])

def op_base(o: Op) -> U64:
  match o:
    case O_pad{base, f, rs, h}: base
    case O_pocket{base, f, rs, d, thru}: base
    case O_holes{base, f, hs, d, thru}: base
    case O_sholes{base, f, hs, d, thru}: base
    case O_groove{base, f, std, z}: base
    case O_keyway{base, f, side, l, z, thru}: base
    case O_xthread{base, f, sz, cls}: base
    case O_move{base, tx, ty, tz, q}: base
    case O_rot{base, ax, deg}: base
    case O_union{a, b}: a
    case O_difference{a, b}: a
    case O_intersection{a, b}: a
    case O_chamfer{base, d}: base
    case O_echamf{base, f, cx, cy, r, c, fl}: base
    case O_lchamf{base, nd, n1, n2, c}: base
    case O_fillet{base, r}: base
    case O_fillet_e{base, n, r0, r1}: base
    case O_draft{base, inset}: base
    case O_offset{base, d}: base
    case O_shell{base, t, open}: base
    case O_thicken{base, t}: base
    case O_pat_lin{base, nx, dx, ny, dy, nz, dz}: base
    case O_pat_circ{base, n, r}: base
    case O_ph_lin{base, f, nx, ny, dx, dy, x0, y0, r, d, thru}: base
    case O_ph_circ{base, f, n, rad, cx, cy, r, d, thru}: base
    case O_bend{base, n, r, deg}: base
    case O_hem{base, n, l}: base
    case O_thicken_open{base, t}: base
    case O_plane{kind, base, f, ax, xs}: base
    case O_prism_on{f, rs, z0, z1}: sel_nd(f)
    case O_sketch{hh, host, sk}: sel_nd(host)
    case O_prism_sk{sk, z0, z1}: sk
    case O_rev_sk{sk, deg}: sk
    case O_loft_sk{sk, to}: sk
    case O_sw_sk{sk, to, rs}: sk
    case O_lfillet{base, nd, n1, n2, r0, r1}: base
    case O_rim{base, nd, n1, n2, r, fl}: base
    case O_draft_f{base, ref, deg, fs}: base
    case O_shell_f{base, t, fs}: base
    case O_supp{base, txt}: base
    case O_mirror{base, ax, f}: base
    case _: 0u64

def op_has_base(o: Op) -> Bool:
  match o:
    case O_pad{base, f, rs, h}: True{}
    case O_pocket{base, f, rs, d, thru}: True{}
    case O_holes{base, f, hs, d, thru}: True{}
    case O_sholes{base, f, hs, d, thru}: True{}
    case O_groove{base, f, std, z}: True{}
    case O_keyway{base, f, side, l, z, thru}: True{}
    case O_xthread{base, f, sz, cls}: True{}
    case O_move{base, tx, ty, tz, q}: True{}
    case O_rot{base, ax, deg}: True{}
    case O_union{a, b}: True{}
    case O_difference{a, b}: True{}
    case O_intersection{a, b}: True{}
    case O_chamfer{base, d}: True{}
    case O_echamf{base, f, cx, cy, r, c, fl}: True{}
    case O_lchamf{base, nd, n1, n2, c}: True{}
    case O_fillet{base, r}: True{}
    case O_fillet_e{base, n, r0, r1}: True{}
    case O_draft{base, inset}: True{}
    case O_offset{base, d}: True{}
    case O_shell{base, t, open}: True{}
    case O_thicken{base, t}: True{}
    case O_pat_lin{base, nx, dx, ny, dy, nz, dz}: True{}
    case O_pat_circ{base, n, r}: True{}
    case O_ph_lin{base, f, nx, ny, dx, dy, x0, y0, r, d, thru}: True{}
    case O_ph_circ{base, f, n, rad, cx, cy, r, d, thru}: True{}
    case O_bend{base, n, r, deg}: True{}
    case O_hem{base, n, l}: True{}
    case O_thicken_open{base, t}: True{}
    case O_plane{+kind, base, f, ax, xs}: Bool.or(U64.is_eq(kind, 4u64), U64.is_eq(kind, 5u64))
    case O_prism_on{f, rs, z0, z1}: True{}
    case O_sketch{hh, host, sk}: hh
    case O_prism_sk{sk, z0, z1}: True{}
    case O_rev_sk{sk, deg}: True{}
    case O_mirror{base, ax, f}: True{}
    case O_loft_sk{sk, to}: True{}
    case O_sw_sk{sk, to, rs}: True{}
    case O_lfillet{base, nd, n1, n2, r0, r1}: True{}
    case O_rim{base, nd, n1, n2, r, fl}: True{}
    case O_draft_f{base, ref, deg, fs}: True{}
    case O_shell_f{base, t, fs}: True{}
    case O_supp{base, txt}: True{}
    case _: False{}

def op_base2(o: Op) -> U64:
  match o:
    case O_union{a, b}: b
    case O_difference{a, b}: b
    case O_intersection{a, b}: b
    case O_pad{base, f, rs, h}: sel_nd(f)
    case O_pocket{base, f, rs, d, thru}: sel_nd(f)
    case O_holes{base, f, hs, d, thru}: sel_nd(f)
    case O_sholes{base, f, hs, d, thru}: sel_nd(f)
    case O_ph_lin{base, f, nx, ny, dx, dy, x0, y0, r, d, thru}: sel_nd(f)
    case O_ph_circ{base, f, n, rad, cx, cy, r, d, thru}: sel_nd(f)
    case O_draft_f{base, ref, deg, fs}: sel_nd(ref)
    case O_mirror{base, ax, f}: sel_nd(f)
    case O_loft_sk{sk, to}: to
    case O_sw_sk{sk, to, rs}: to
    case _: 0u64

def op_has_b2(o: Op) -> Bool:
  match o:
    case O_union{a, b}: True{}
    case O_difference{a, b}: True{}
    case O_intersection{a, b}: True{}
    case O_pad{base, +f, rs, h}: Bool.or(sel_is_plane(f), sel_is_sketch(f))
    case O_pocket{base, +f, rs, d, thru}: Bool.or(sel_is_plane(f), sel_is_sketch(f))
    case O_holes{base, f, hs, d, thru}: sel_is_plane(f)
    case O_sholes{base, f, hs, d, thru}: sel_is_plane(f)
    case O_ph_lin{base, f, nx, ny, dx, dy, x0, y0, r, d, thru}: sel_is_plane(f)
    case O_ph_circ{base, f, n, rad, cx, cy, r, d, thru}: sel_is_plane(f)
    case O_draft_f{base, ref, deg, fs}: sel_is_plane(ref)
    case O_mirror{base, +ax, f}: U64.is_eq(ax, 9u64)
    case O_loft_sk{sk, to}: True{}
    case O_sw_sk{sk, +to, rs}: Bool.not(U64.is_eq(to, 0u64))
    case _: False{}

def op_is_bool(o: Op) -> Bool:
  match o:
    case O_union{a, b}: True{}
    case O_difference{a, b}: True{}
    case O_intersection{a, b}: True{}
    case _: False{}

def op_name(o: Op) -> String:
  match o:
    case O_prism{rs, z0, z1}: "prism"
    case O_box{x, y, z}: "box"
    case O_cyl{r, h}: "cylinder"
    case O_pad{base, f, rs, h}: "pad"
    case O_pocket{base, f, rs, d, thru}: "pocket"
    case O_holes{base, f, hs, d, thru}: "holes"
    case O_sholes{base, f, hs, d, thru}: "holes"
    case O_groove{base, f, std, z}: "groove"
    case O_keyway{base, f, side, l, z, thru}: "keyway"
    case O_xthread{base, f, sz, cls}: "xthread"
    case O_screw{std, sz, l, thr}: "screw"
    case O_bearing{g, part}: "bearing"
    case O_gear{m, z, b, ds, bore}: "gear"
    case O_move{base, tx, ty, tz, q}: "move"
    case O_rot{base, ax, deg}: "rotate"
    case O_unk{name}: "unknown"
    case O_blob{fmt, payload}: "import"
    case O_revolve{rs}: "revolve"
    case O_cone{r, h}: "cone"
    case O_sph{r}: "sphere"
    case O_tor{bigr, r}: "torus"
    case O_union{a, b}: "union"
    case O_difference{a, b}: "difference"
    case O_intersection{a, b}: "intersection"
    case O_sw_line{z, rs, g, gd, tw}: "sweep"
    case O_sw_arc{deg, rs, g, gd, tw}: "sweep"
    case O_sw_path{rs, wall}: "sweep"
    case O_loft{z, bot, top, twist, cont}: "loft"
    case O_chamfer{base, d}: "chamfer"
    case O_echamf{base, f, cx, cy, r, c, fl}: Bool.pick(String, fl, "fillet", "chamfer")
    case O_lchamf{base, nd, n1, n2, c}: "chamfer"
    case O_fillet{base, r}: "fillet"
    case O_fillet_e{base, n, r0, r1}: "fillet"
    case O_draft{base, inset}: "draft"
    case O_offset{base, d}: "offset"
    case O_shell{base, t, open}: "shell"
    case O_thicken{base, t}: "thicken"
    case O_pat_lin{base, nx, dx, ny, dy, nz, dz}: "pattern"
    case O_pat_circ{base, n, r}: "pattern"
    case O_ph_lin{base, f, nx, ny, dx, dy, x0, y0, r, d, thru}: "pattern-holes"
    case O_ph_circ{base, f, n, rad, cx, cy, r, d, thru}: "pattern-holes"
    case O_flat{l, w, t}: "flat"
    case O_bend{base, n, r, deg}: "bend"
    case O_hem{base, n, l}: "hem"
    case O_sheet{t, w, l0, bs}: "sheet"
    case O_loft_open{z, bot, top, twist, cont}: "loft-open"
    case O_sw_open{deg, rs, g, gd, tw}: "sweep-open"
    case O_patch{ps}: "patch"
    case O_thicken_open{base, t}: "thicken-open"
    case O_naca4{m, p, t, c, n}: "naca4"
    case O_blade{secs, z, tw, tp}: "blade"
    case O_skin{secs}: "skin"
    case O_plane{kind, base, f, ax, xs}: "plane"
    case O_prism_on{f, rs, z0, z1}: "prism"
    case O_sketch{hh, host, sk}: "sketch"
    case O_prism_sk{sk, z0, z1}: "prism"
    case O_rev_sk{sk, deg}: "revolve"
    case O_loft_sk{sk, to}: "loft"
    case O_sw_sk{sk, to, rs}: "sweep"
    case O_lfillet{base, nd, n1, n2, r0, r1}: "fillet"
    case O_rim{base, nd, n1, n2, r, fl}: Bool.pick(String, fl, "fillet", "chamfer")
    case O_draft_f{base, ref, deg, fs}: "draft"
    case O_shell_f{base, t, fs}: "shell"
    case O_supp{base, txt}: "suppressed"
    case O_mirror{base, ax, f}: "mirror"

def rls_holes(rs: List<&2, F.Rl>) -> List<&2, Bool>:
  match rs:
    case []: []
    case r <> t: Bool.not(rl_mat(r)) <> rls_holes(t)

def rev_go(e: F.Er, +ls: List<&2, F.Lp>, +ps: List<&2, Nat>, +hs: List<&2, Bool>, +nd: U64) -> NR:
  F.Er{+code, +lp, +sg} = e
  match code:
    case 0u64: bt_check(RV.rev_brep(ls, ps, hs, nd), [], pl_id(), "revolve", ls)
    case _: pe_nr(F.Er{code, lp, sg}, "revolve profile")

def rev_ck(c: F.CK, +rls: List<&2, F.Rl>, +nd: U64) -> NR:
  match c:
    case F.CK_err{e}: pe_nr(e, "revolve profile")
    case F.CK_ok{+ls, +ps}:
      +hs = rls_holes(rls)
      +pp = RV.lps_prep(ls, hs)
      rev_go(RV.ax_codes(pp, hs, 0n), pp, ps, hs, nd)

def op_rev(+rs: List<&2, F.Region>, +e: X.Env, +nd: U64) -> NR:
  rev_ck(F.prof_check(rs, e), F.rg_rls(rs, 0n, F.K_free{}), nd)

def path_rg(+x0: X.Xp, +y0: X.Xp, +segs: List<&2, F.Seg>) -> F.Region:
  F.Rg{F.L_path{x0, y0, segs}, []}

def cone_rg(+r: X.Xp, +h: X.Xp) -> F.Region:
  path_rg(xk(0.0f64), xk(0.0f64), [F.S_line{r, xk(0.0f64)}, F.S_line{xk(0.0f64), h}])

def sph_rg(+r: X.Xp) -> F.Region:
  path_rg(xk(0.0f64), X.X_neg{r}, [F.S_arc{xk(0.0f64), xk(0.0f64), r, xk(0.0f64), r, True{}}])

def tor_rg(+bigr: X.Xp, +r: X.Xp) -> F.Region:
  F.Rg{F.L_circ{bigr, xk(0.0f64), r}, []}

def bool_tag(o: Op) -> U64:
  match o:
    case O_union{a, b}: B8.tag_union()
    case O_difference{a, b}: B8.tag_diff()
    case O_intersection{a, b}: B8.tag_inter()
    case _: 0u64

def bb_reach(+b: Bb, +p: Pl) -> F64:
  Bb{+x0, +x1, +y0, +y1, +z0, +z1} = b
  +mx = F64.max(F64.abs(x0), F64.abs(x1))
  +my = F64.max(F64.abs(y0), F64.abs(y1))
  +mz = F64.max(F64.abs(z0), F64.abs(z1))
  +t = F64.add(F64.add(F64.mul(pl_tx(p), pl_tx(p)), F64.mul(pl_ty(p), pl_ty(p))), F64.mul(pl_tz(p), pl_tz(p)))
  I.up(F64.add(I.up(F64.sqrt(I.up(F64.add(F64.add(F64.mul(mx, mx), F64.mul(my, my)), F64.mul(mz, mz))))), I.up(F64.sqrt(t))))

def pl_lin_go(ex: Bool, +lin: F64, +b: Bb, +p: Pl) -> F64:
  match ex:
    case True{}: lin
    case False{}:
      +r = bb_reach(b, p)
      I.up(F64.add(lin, pl_slop(Bb{F64.neg(r), r, F64.neg(r), r, F64.neg(r), r}, p)))

def pl_lin(+lin: F64, +b: Bb, +p: Pl) -> F64:
  pl_lin_go(pl_exact(p), lin, b, p)

def bool_in(+x: Body) -> B8.In:
  +m = body_ms(x)
  +p = bd_pl(x)
  B8.In{bd_brep(x), bd_cells(x), bd_fns(x), pl_m(p), pl_tx(p), pl_ty(p), pl_tz(p), bd_rv(x), ms_vol(m),
    ms_area(m), B8.BX{ms_x0(m), ms_x1(m), ms_y0(m), ms_y1(m), ms_z0(m), ms_z1(m)}, pl_lin(ms_lin(m), ms_bb(m), p),
    xb_bo(bd_xb(x)), pl_exact(p), SO.pool_kf(xb_fk(bd_xb(x)))}

def bool_mat(+t: U64) -> Mat:
  Bool.pick(Mat, U64.is_eq(t, 1u64), M_add{},
    Bool.pick(Mat, U64.is_eq(t, 2u64), M_remove{},
      Bool.pick(Mat, U64.is_eq(t, 3u64), M_same{}, M_unknown{})))

def bool_kind(+t: U64) -> T.FailKind:
  Bool.pick(T.FailKind, U64.is_eq(t, 0u64), T.F_invalid{},
    Bool.pick(T.FailKind, U64.is_eq(t, 1u64), T.F_uncertain{}, T.F_unsupported{}))

def bb_bx(b: EX.Bx) -> Bb:
  EX.Bx{x0, x1, y0, y1, z0, z1} = b
  Bb{x0, x1, y0, y1, z0, z1}

def br_bb(+br: Ty.Brep) -> Bb:
  bb_bx(EX.box(br))

def stored_bb(+r: B8.Out, +b: Ty.Brep) -> Bb:
  +k = B8.Out_bb(r)
  bb_meet(Bb{B8.BX_x0(k), B8.BX_x1(k), B8.BX_y0(k), B8.BX_y1(k), B8.BX_z0(k), B8.BX_z1(k)}, bb_wid(br_bb(b), F64.max(B8.Out_lin(r), 1.0e-15f64)))

def stored_ms_bb(bb: Bb, +r: B8.Out, +b: Ty.Brep) -> Ms:
  Bb{+x0, +x1, +y0, +y1, +z0, +z1} = bb
  Ms{B8.Out_vol(r), B8.Out_area(r), x0, x1, y0, y1, z0, z1,
    List.length(&2, Ty.Vertex, Ty.brep_vs(b)), List.length(&2, Ty.Edge, Ty.brep_es(b)),
    List.length(&2, Ty.Face, Ty.brep_fas(b)), B8.Out_sh(r), B8.Out_ho(r), B8.Out_lin(r)}

def bool_stored_go(fs: List<&2, Ty.Face>, +r: B8.Out, +b: Ty.Brep) -> Ms:
  match fs:
    case []: Ms{I.ipt(0.0f64), I.ipt(0.0f64), 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0n, 0n, 0n, 0n, 0n, 0.0f64}
    case _ <> _: stored_ms_bb(stored_bb(r, b), r, b)

def bool_stored_ms(+r: B8.Out, +b: Ty.Brep) -> Ms:
  bool_stored_go(Ty.brep_fas(b), r, b)

def bool_body(+r: B8.Out) -> Body:
  +b = B8.Out_brep(r)
  Bd{B8.Out_cells(r), b, B8.Out_fns(r), pl_id(), B8.Out_rv(r),
    Xb{[bool_stored_ms(r, b)], B8.Out_nc(r), True{}, B8.Out_proof(r), B8.Out_del(r), B8.Out_fk(r), []}}

def bool_rewrap(+r: B8.Out, +b: Body) -> Body:
  Bd{bd_cells(b), bd_brep(b), bd_fns(b), bd_pl(b), bd_rv(b),
    Xb{xb_mx(bd_xb(b)), xb_nc(bd_xb(b)), xb_bo(bd_xb(b)), B8.Out_proof(r), B8.Out_del(r), [], []}}

def bool_carry_go(c: U64, +r: B8.Out, +b: Body, +b2: Body) -> Body:
  match c:
    case 2u64: bool_rewrap(r, b2)
    case 1u64: bool_rewrap(r, b)
    case _: bool_body(r)

def bool_carry(+r: B8.Out, +b: Body, +b2: Body) -> Body:
  bool_carry_go(B8.Out_carry(r), r, b, b2)

def bool_nr_go(ok: Bool, +r: B8.Out, +b: Body, +b2: Body) -> NR:
  match ok:
    case True{}:
      NR_ok{bool_carry(r, b, b2),
        Fx{bool_mat(B8.Out_mat(r)), B8.Out_fc(r), B8.Out_fm(r), B8.Out_sh(r), B8.Out_ho(r)}}
    case False{}:
      nr_err(bool_kind(B8.Out_kind(r)), B8.Out_what(r), B8.Out_loc(r), B8.Out_why(r), B8.Out_fix(r))

def bool_nr(+r: B8.Out, +b: Body, +b2: Body) -> NR:
  bool_nr_go(B8.Out_ok(r), r, b, b2)

def bool_run(+o: Op, +b: Body, +b2: Body, +nd: U64) -> NR:
  bool_nr(B8.run(bool_tag(o), bool_in(b), bool_in(b2), nd, op_base(o), op_base2(o),
    U64.is_eq(op_base(o), op_base2(o))), b, b2)

def feat_k1_go(one: Bool, +tag: U64, +b: Body, +tb: Body, +nd: U64, +kind: U64) -> NR:
  match one:
    case True{}: bool_nr(B8.run(tag, bool_in(b), bool_in(tb), nd, 0u64, 0u64, False{}), b, tb)
    case False{}:
      bad(kind_what(kind), "node " ++ U64.show(nd), "feature-on-compound",
        "features on multi-solid booleans need per-solid application")

def feat_k1_nr(+t: NR, +tag: U64, +b: Body, +nd: U64, +kind: U64) -> NR:
  match t:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+tb, fx}: feat_k1_go(Nat.is_eq(B8.nsolids(bd_brep(b)), 1n), tag, b, tb, nd, kind)

def feat_k1(+kind: U64, +b: Body, +rs: List<&2, F.Region>, +lo: F64, +hi: F64,
    +thru: Bool, +e: X.Env, +nd: U64) -> NR:
  +m = body_ms(b)
  +z0 = ms_z0(m)
  +z1 = ms_z1(m)
  +mg = F64.add(F64.sub(z1, z0), 1.0f64)
  +t0 = Bool.pick(F64, thru, F64.sub(z0, mg), lo)
  +t1 = Bool.pick(F64, thru, F64.add(z1, mg), hi)
  +tag = Bool.pick(U64, U64.is_eq(kind, 0u64), B8.tag_union(), B8.tag_diff())
  feat_k1_nr(op_prism(rs, xk(t0), xk(t1), e, nd), tag, b, nd, kind)

def feat_or(+k: NR, +orig: NR) -> NR:
  match k:
    case NR_ok{+b, fx}: NR_ok{b, fx}
    case NR_err{kk, d}: orig

def feat_brk(+brk: Bool, +kind: U64, +b: Body, +rs: List<&2, F.Region>, +lo: F64, +hi: F64, +thru: Bool,
    +e: X.Env, +nd: U64, +err: NR) -> NR:
  match brk:
    case True{}: err
    case False{}: feat_or(feat_k1(kind, b, rs, lo, hi, thru, e, nd), err)

def feat_fb(r: NR, +kind: U64, +b: Body, +rs: List<&2, F.Region>, +lo: F64, +hi: F64, +iv: List<&2, F64>,
    +e: X.Env, +nd: U64) -> NR:
  match r:
    case NR_ok{+bb, fx}: NR_ok{bb, fx}
    case NR_err{k, d}:
      Dg{+w, +l, +y, +f} = d
      +a0 = f_nth(iv, 0n)
      +a1 = f_nth(iv, 1n)
      +top = Bool.not(F64.is_eq(a1, hi))
      +brk = Bool.and(U64.is_eq(kind, 2u64), String.eq(y, "curves-cross-or-touch"))
      feat_brk(brk, kind, b, rs, Bool.pick(F64, top, F64.min(a1, hi), F64.min(a0, lo)),
        Bool.pick(F64, top, F64.max(a1, hi), F64.max(a0, lo)), F64.is_eq(f_nth(iv, 2n), 0.0f64), e, nd, NR_err{k, Dg{w, l, y, f}})

def feat_go(code: U64, +o: BD.Cl, +cs: List<&2, BD.Cl>, +rs: List<&2, F.Region>, +e: X.Env, +nd: U64,
    +iv: List<&2, F64>, +pl: Pl, +kind: U64, +b: Body) -> NR:
  match code:
    case 0u64:
      +r = feat_ev(F.loops_ev(F.rg_loops(rs), e, 0n), o, cs, rs, nd, f_nth(iv, 0n), f_nth(iv, 1n),
        F64.is_eq(f_nth(iv, 2n), 1.0f64), pl, kind_what(kind))
      feat_fb(r, kind, b, rs, BD.cl_lo(o), BD.cl_hi(o), iv, e, nd)
    case 1u64: bad(kind_what(kind), "node " ++ U64.show(nd), "face-not-found", "select a face by its creating node, cell and side")
    case 5u64: nr_err(T.F_unsupported{}, kind_what(kind), "node " ++ U64.show(nd), "features-need-an-extruded-body",
      "features act on prism, box and cylinder bodies along z; other placements need booleans (C08)")
    case 6u64: bad(kind_what(kind), "node " ++ U64.show(nd), "feature-on-empty-compound",
      "features need material to act on; pick a non-empty base node")
    case 2u64: bad(kind_what(kind), "node " ++ U64.show(nd), "no-such-face", "that cell's top or bottom is part of another face; select the owning cell")
    case 3u64: bad(kind_what(kind), "node " ++ U64.show(nd), "nonpositive-amount", "use a positive finite height or depth")
    case _: bad(kind_what(kind), "node " ++ U64.show(nd), "depth-reaches-opposite-face", "use a smaller depth or a through cut")

def sel_nm(s: Sel) -> String:
  Sel{nd, k, side, nm} = s
  nm

def name_idx_zz(fs: List<&2, BD.Fn>, done: Bool, +i: Nat, +nm: String) -> Nat:
  match fs:
    case []: i
    case +f <> t:
      match done:
        case True{}: i
        case False{}:
          +hit = String.eq(BD.fn_name(f), nm)
          name_idx_zz(t, hit, Bool.pick(Nat, hit, i, Nat.add(i, 1n)), nm)

def name_idx(fs: List<&2, BD.Fn>, +nm: String, +i: Nat) -> Nat:
  name_idx_zz(fs, False{}, i, nm)

def name_pieces(fs: List<&2, BD.Fn>, +nm: String, +n: Nat) -> Nat:
  match fs:
    case []: n
    case +f <> t: name_pieces(t, nm, Bool.pick(Nat, Bool.and(String.eq(BD.fn_base(f), nm), U64.is_lt(0u64, BD.fn_piece_of(f))), Nat.add(n, 1n), n))

def fa_nth(fs: List<&2, Ty.Face>, +i: Nat) -> Ty.Face:
  match fs:
    case []: Ty.Fa{0u64, Ty.surf_zero(), [], True{}, 0.0f64, 0.0f64}
    case f <> t:
      match i:
        case 0n: f
        case 1n+j: fa_nth(t, j)

type FR is Data:
  FR{ ok: Bool, o: V.Point, u: V.Dir, w: V.Dir, n: V.Dir }

def fr_ok(+f: FR) -> Bool:
  FR{ok, o, u, w, n} = f
  ok

def fr_o(+f: FR) -> V.Point:
  FR{ok, o, u, w, n} = f
  o

def fr_u(+f: FR) -> V.Dir:
  FR{ok, o, u, w, n} = f
  u

def fr_w(+f: FR) -> V.Dir:
  FR{ok, o, u, w, n} = f
  w

def fr_n(+f: FR) -> V.Dir:
  FR{ok, o, u, w, n} = f
  n

def unit_ax(+x: F64) -> Bool:
  Bool.or(F64.is_eq(x, 0.0f64), F64.is_eq(F64.abs(x), 1.0f64))

def dir_ax(+d: V.Dir) -> Bool:
  Bool.and(unit_ax(V.dr_x(d)), Bool.and(unit_ax(V.dr_y(d)), unit_ax(V.dr_z(d))))

def dcross(+a: V.Dir, +b: V.Dir) -> V.Dir:
  V.Dr{F64.sub(F64.mul(V.dr_y(a), V.dr_z(b)), F64.mul(V.dr_z(a), V.dr_y(b))),
    F64.sub(F64.mul(V.dr_z(a), V.dr_x(b)), F64.mul(V.dr_x(a), V.dr_z(b))),
    F64.sub(F64.mul(V.dr_x(a), V.dr_y(b)), F64.mul(V.dr_y(a), V.dr_x(b)))}

def dneg(+a: V.Dir) -> V.Dir:
  V.Dr{F64.neg(V.dr_x(a)), F64.neg(V.dr_y(a)), F64.neg(V.dr_z(a))}

def fr_eps() -> F64:
  1.0e-12f64

def ddot3(+a: V.Dir, +b: V.Dir) -> F64:
  F64.add(F64.add(F64.mul(V.dr_x(a), V.dr_x(b)), F64.mul(V.dr_y(a), V.dr_y(b))), F64.mul(V.dr_z(a), V.dr_z(b)))

def dnorm_go(ok: Bool, +s: F64) -> F64:
  match ok:
    case True{}: F64.sqrt(s)
    case False{}: 0.0f64

def dnorm3(+a: V.Dir) -> F64:
  +s = ddot3(a, a)
  dnorm_go(Bool.and(T.is_finite(s), F64.is_lt(0.0f64, s)), s)

def ddiv_go(ok: Bool, +a: V.Dir, +l: F64) -> V.Dir:
  match ok:
    case True{}: V.Dr{F64.div(V.dr_x(a), l), F64.div(V.dr_y(a), l), F64.div(V.dr_z(a), l)}
    case False{}: V.Dr{0.0f64, 0.0f64, 0.0f64}

def dunit3(+a: V.Dir) -> V.Dir:
  +l = dnorm3(a)
  ddiv_go(Bool.and(T.is_finite(l), F64.is_lt(0.0f64, l)), a, l)

def psub_fr(+a: V.Point, +b: V.Point) -> V.Dir:
  V.Dr{F64.sub(V.pt_x(a), V.pt_x(b)), F64.sub(V.pt_y(a), V.pt_y(b)), F64.sub(V.pt_z(a), V.pt_z(b))}

def pt_fin3(+p: V.Point) -> Bool:
  Bool.and(T.is_finite(V.pt_x(p)), Bool.and(T.is_finite(V.pt_y(p)), T.is_finite(V.pt_z(p))))

def dr_fin3(+d: V.Dir) -> Bool:
  Bool.and(T.is_finite(V.dr_x(d)), Bool.and(T.is_finite(V.dr_y(d)), T.is_finite(V.dr_z(d))))

def fr_bad() -> FR:
  FR{False{}, V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Dr{1.0f64, 0.0f64, 0.0f64}, V.Dr{0.0f64, 1.0f64, 0.0f64}, V.Dr{0.0f64, 0.0f64, 1.0f64}}

def fr_id() -> FR:
  FR{True{}, V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Dr{1.0f64, 0.0f64, 0.0f64}, V.Dr{0.0f64, 1.0f64, 0.0f64}, V.Dr{0.0f64, 0.0f64, 1.0f64}}

def abs_lt(+x: F64, +e: F64) -> Bool:
  Bool.and(F64.is_lt(F64.neg(e), x), F64.is_lt(x, e))

def unit_ok3(+d: V.Dir) -> Bool:
  Bool.and(dr_fin3(d), abs_lt(F64.sub(ddot3(d, d), 1.0f64), F64.mul(2.0f64, fr_eps())))

def orth_ok3(+a: V.Dir, +b: V.Dir) -> Bool:
  abs_lt(ddot3(a, b), fr_eps())

def fr_cert_raw(+o: V.Point, +u: V.Dir, +w: V.Dir, +n: V.Dir) -> Bool:
  Bool.and(pt_fin3(o),
    Bool.and(unit_ok3(u),
      Bool.and(unit_ok3(w),
        Bool.and(unit_ok3(n),
          Bool.and(orth_ok3(u, w),
            Bool.and(orth_ok3(u, n),
              Bool.and(orth_ok3(w, n),
                F64.is_lt(0.0f64, ddot3(dcross(u, w), n)))))))))

def fr_cert(+f: FR) -> Bool:
  FR{ok, +o, +u, +w, +n} = f
  fr_cert_raw(o, u, w, n)

def fr_gate(cert: Bool, extra: Bool, +o: V.Point, +u: V.Dir, +w: V.Dir, +n: V.Dir) -> FR:
  match cert:
    case False{}: fr_bad()
    case True{}:
      match extra:
        case False{}: fr_bad()
        case True{}: FR{True{}, o, u, w, n}

def dsign(same: Bool, +d: V.Dir) -> V.Dir:
  match same:
    case True{}: d
    case False{}: dneg(d)

def fr_check_go(extra: Bool, +o: V.Point, +u: V.Dir, +w: V.Dir, +n: V.Dir) -> FR:
  match extra:
    case False{}: fr_bad()
    case True{}: fr_gate(fr_cert_raw(o, u, w, n), True{}, o, u, w, n)

def fr_check_gate(+o: V.Point, +u: V.Dir, +w: V.Dir, +n: V.Dir, +extra: Bool) -> FR:
  fr_check_go(extra, o, u, w, n)

def fr_ortho_n(+o: V.Point, +u: V.Dir, +n: V.Dir, +extra: Bool) -> FR:
  fr_check_gate(o, u, dunit3(dcross(n, u)), n, extra)

def fr_ortho_c(+o: V.Point, +u: V.Dir, +c0: V.Dir, +same: Bool, +lv: F64, +ok0: Bool) -> FR:
  fr_ortho_n(o, u, dsign(same, dunit3(c0)), Bool.and(ok0, F64.is_lt(F64.mul(fr_eps(), lv), dnorm3(c0))))

def fr_ortho_u(+o: V.Point, +u: V.Dir, +v0: V.Dir, +same: Bool, +ok0: Bool) -> FR:
  +lv = dnorm3(v0)
  fr_ortho_c(o, u, dcross(u, v0), same, lv, Bool.and(ok0, F64.is_lt(0.0f64, lv)))

def fr_ortho(+o: V.Point, +u0: V.Dir, +v0: V.Dir, +same: Bool) -> FR:
  fr_ortho_u(o, dunit3(u0), v0, same, Bool.and(pt_fin3(o), Bool.and(Bool.and(dr_fin3(u0), dr_fin3(v0)), F64.is_lt(0.0f64, dnorm3(u0)))))

def fr_on_u(+o: V.Point, +n: V.Dir, +u: V.Dir, +extra: Bool) -> FR:
  fr_check_gate(o, u, dunit3(dcross(n, u)), n, extra)

def fr_on_ref(+o: V.Point, +n: V.Dir, +ref: V.Dir, +extra: Bool) -> FR:
  +dn = ddot3(ref, n)
  fr_on_u(o, n, dunit3(V.Dr{F64.sub(V.dr_x(ref), F64.mul(dn, V.dr_x(n))), F64.sub(V.dr_y(ref), F64.mul(dn, V.dr_y(n))), F64.sub(V.dr_z(ref), F64.mul(dn, V.dr_z(n)))}), extra)

def fr_on_n(+o: V.Point, +n: V.Dir, +extra: Bool) -> FR:
  fr_on_ref(o, n, Bool.pick(V.Dir, F64.is_lt(F64.abs(V.dr_x(n)), 0.9f64), V.Dr{1.0f64, 0.0f64, 0.0f64}, V.Dr{0.0f64, 1.0f64, 0.0f64}), extra)

def fr_from_on(+o: V.Point, +n0: V.Dir) -> FR:
  fr_on_n(o, dunit3(n0), Bool.and(pt_fin3(o), Bool.and(dr_fin3(n0), F64.is_lt(0.0f64, dnorm3(n0)))))

def fr_3pt(+a: V.Point, +b: V.Point, +c: V.Point) -> FR:
  fr_ortho(a, psub_fr(b, a), psub_fr(c, a), True{})

def fr_std_go(ax: U64, +d: F64) -> FR:
  match ax:
    case 0u64: fr_check_gate(V.Pt{0.0f64, 0.0f64, d}, V.Dr{1.0f64, 0.0f64, 0.0f64}, V.Dr{0.0f64, 1.0f64, 0.0f64}, V.Dr{0.0f64, 0.0f64, 1.0f64}, T.is_finite(d))
    case 1u64: fr_check_gate(V.Pt{d, 0.0f64, 0.0f64}, V.Dr{0.0f64, 1.0f64, 0.0f64}, V.Dr{0.0f64, 0.0f64, 1.0f64}, V.Dr{1.0f64, 0.0f64, 0.0f64}, T.is_finite(d))
    case 2u64: fr_check_gate(V.Pt{0.0f64, F64.neg(d), 0.0f64}, V.Dr{1.0f64, 0.0f64, 0.0f64}, V.Dr{0.0f64, 0.0f64, 1.0f64}, V.Dr{0.0f64, F64.neg(1.0f64), 0.0f64}, T.is_finite(d))
    case 3u64: fr_check_gate(V.Pt{0.0f64, d, 0.0f64}, V.Dr{0.0f64, 0.0f64, 1.0f64}, V.Dr{1.0f64, 0.0f64, 0.0f64}, V.Dr{0.0f64, 1.0f64, 0.0f64}, T.is_finite(d))
    case _: fr_bad()

def fr_std(+ax: U64, +d: F64) -> FR:
  fr_std_go(ax, d)

def bp_off1(+o: V.Point, +n: V.Dir, +p: V.Point) -> F64:
  F64.abs(ddot3(psub_fr(p, o), n))

def bp_off4(+o: V.Point, +n: V.Dir, +a: V.Point, +b: V.Point, +c: V.Point, +d: V.Point) -> F64:
  F64.max(F64.max(bp_off1(o, n, a), bp_off1(o, n, b)), F64.max(bp_off1(o, n, c), bp_off1(o, n, d)))

def bp_fin4(+a: V.Point, +b: V.Point, +c: V.Point, +d: V.Point) -> Bool:
  Bool.and(Bool.and(pt_fin3(a), pt_fin3(b)), Bool.and(pt_fin3(c), pt_fin3(d)))

def bp_off_all(w: G.BezP, +o: V.Point, +n: V.Dir) -> F64:
  G.Bp{p00, p01, p02, p03, p10, p11, p12, p13, p20, p21, p22, p23, p30, p31, p32, p33} = w
  F64.max(F64.max(bp_off4(o, n, p00, p01, p02, p03), bp_off4(o, n, p10, p11, p12, p13)),
    F64.max(bp_off4(o, n, p20, p21, p22, p23), bp_off4(o, n, p30, p31, p32, p33)))

def bp_fin_all(w: G.BezP) -> Bool:
  G.Bp{p00, p01, p02, p03, p10, p11, p12, p13, p20, p21, p22, p23, p30, p31, p32, p33} = w
  Bool.and(Bool.and(bp_fin4(p00, p01, p02, p03), bp_fin4(p10, p11, p12, p13)),
    Bool.and(bp_fin4(p20, p21, p22, p23), bp_fin4(p30, p31, p32, p33)))

def bp_flat_n(+w: G.BezP, +o: V.Point, +u: V.Dir, +n: V.Dir, +sc: F64, +ok0: Bool) -> FR:
  +off = bp_off_all(w, o, n)
  fr_check_gate(o, u, dunit3(dcross(n, u)), n, Bool.and(ok0, Bool.and(T.is_finite(off), F64.is_lt(off, F64.mul(fr_eps(), sc)))))

def bp_flat_c(+w: G.BezP, +o: V.Point, +u: V.Dir, +c0: V.Dir, +same: Bool, +lv: F64, +sc: F64, +ok0: Bool) -> FR:
  bp_flat_n(w, o, u, dsign(same, dunit3(c0)), sc, Bool.and(ok0, F64.is_lt(F64.mul(fr_eps(), lv), dnorm3(c0))))

def bp_flat_u(+w: G.BezP, +o: V.Point, +u: V.Dir, +v0: V.Dir, +d33: F64, +lu: F64, +same: Bool) -> FR:
  +lv = dnorm3(v0)
  +sc = F64.add(1.0f64, F64.max(lu, F64.max(lv, d33)))
  bp_flat_c(w, o, u, dcross(u, v0), same, lv, sc, Bool.and(bp_fin_all(w), Bool.and(F64.is_lt(0.0f64, lu), F64.is_lt(0.0f64, lv))))

def bp_flat_uv(+w: G.BezP, +p00: V.Point, +p03: V.Point, +p30: V.Point, +p33: V.Point, +same: Bool) -> FR:
  +u0 = psub_fr(p03, p00)
  bp_flat_u(w, p00, dunit3(u0), psub_fr(p30, p00), dnorm3(psub_fr(p33, p00)), dnorm3(u0), same)

def bp_p00(w: G.BezP) -> V.Point:
  G.Bp{p00, p01, p02, p03, p10, p11, p12, p13, p20, p21, p22, p23, p30, p31, p32, p33} = w
  p00

def bp_p03(w: G.BezP) -> V.Point:
  G.Bp{p00, p01, p02, p03, p10, p11, p12, p13, p20, p21, p22, p23, p30, p31, p32, p33} = w
  p03

def bp_p30(w: G.BezP) -> V.Point:
  G.Bp{p00, p01, p02, p03, p10, p11, p12, p13, p20, p21, p22, p23, p30, p31, p32, p33} = w
  p30

def bp_p33(w: G.BezP) -> V.Point:
  G.Bp{p00, p01, p02, p03, p10, p11, p12, p13, p20, p21, p22, p23, p30, p31, p32, p33} = w
  p33

def bp_flat_fr(+w: G.BezP, +same: Bool) -> FR:
  bp_flat_uv(w, bp_p00(w), bp_p03(w), bp_p30(w), bp_p33(w), same)

def frame_of(f: Ty.Face) -> FR:
  Ty.Fa{g, +sf, ls, +same, slv, sla} = f
  match sf:
    case G.GV_pl{w}:
      G.Pl{+o, +u, +v} = w
      fr_ortho(o, u, v, same)
    case G.GV_bp{w}: bp_flat_fr(w, same)
    case _: fr_bad()

def fa_planar(f: Ty.Face) -> Bool:
  Ty.Fa{g, +sf, ls, +same, slv, sla} = f
  match sf:
    case G.GV_pl{w}: True{}
    case G.GV_bp{w}: fr_ok(bp_flat_fr(w, same))
    case _: False{}

def pl_frame(p: Pl, +fr: FR) -> Pl:
  Pl{+m, +tx, +ty, +tz, +mi, +ti} = p
  FR{ok, +o, +u, +y, +n} = fr
  +fm = {V.M3{V.dr_x(u), V.dr_x(y), V.dr_x(n), V.dr_y(u), V.dr_y(y), V.dr_y(n), V.dr_z(u), V.dr_z(y), V.dr_z(n)} : V.Mat3}
  +fi = ipts(m3_l(fm))
  +t = m3_ap(m, V.pt_x(o), V.pt_y(o), V.pt_z(o))
  +tr = im_ap(mi, ipts([V.pt_x(o), V.pt_y(o), V.pt_z(o)]))
  Pl{m3_mul(m, fm), F64.add(f_nth(t, 0n), tx), F64.add(f_nth(t, 1n), ty), F64.add(f_nth(t, 2n), tz), im_mul(mi, fi),
    [padd(i_nth(tr, 0n), i_nth(ti, 0n)), padd(i_nth(tr, 1n), i_nth(ti, 1n)), padd(i_nth(tr, 2n), i_nth(ti, 2n))]}

def pl_of_fr(+fr: FR) -> Pl:
  pl_frame(pl_id(), fr)

def fr_of_pl(+p: Pl) -> FR:
  Pl{+m, +tx, +ty, +tz, mi, ti} = p
  V.M3{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7, +a8} = m
  fr_check_gate(V.Pt{tx, ty, tz}, V.Dr{a0, a3, a6}, V.Dr{a1, a4, a7}, V.Dr{a2, a5, a8}, True{})

def fn_off(fs: List<&2, BD.Fn>, +off: Nat) -> List<&2, BD.Fn>:
  match fs:
    case []: []
    case f <> t:
      BD.Fn{nd, k, role, i, j} = f
      BD.Fn{nd, Nat.add(k, off), role, i, j} <> fn_off(t, off)

def feat_nm_one(one: Bool, +tag: U64, +b: Body, +tool: Body, +nd: U64, +kind: U64) -> NR:
  match one:
    case True{}: bool_nr(B8.run(tag, bool_in(b), bool_in(tool), nd, 0u64, 0u64, False{}), b, tool)
    case False{}:
      bad(kind_what(kind), "node " ++ U64.show(nd), "feature-on-compound",
        "features on multi-solid bodies need per-solid application")

def feat_nm_nr(+t: NR, +tag: U64, +b: Body, +fr: FR, +nd: U64, +kind: U64, +off: Nat) -> NR:
  match t:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+tb, fx}:
      +tool = {Bd{bd_cells(tb), bd_brep(tb), fn_off(bd_fns(tb), off), pl_frame(bd_pl(b), fr), bd_rv(tb), bd_xb(tb)} : Body}
      feat_nm_one(Nat.is_eq(B8.nsolids(bd_brep(b)), 1n), tag, b, tool, nd, kind)

def feat_nm_go(+code: U64, +kind: U64, +b: Body, +nm: String, +fr: FR, +rs: List<&2, F.Region>, +lo: F64, +hi: F64,
    +e: X.Env, +nd: U64, +np: Nat, +off: Nat) -> NR:
  match code:
    case 0u64:
      +tag = Bool.pick(U64, U64.is_eq(kind, 0u64), B8.tag_union(), B8.tag_diff())
      feat_nm_nr(op_prism(rs, xk(lo), xk(hi), e, nd), tag, b, fr, nd, kind, off)
    case 1u64: bad(kind_what(kind), "node " ++ U64.show(nd), "face-not-found: " ++ nm, "select a face name from the faces verb")
    case 2u64: bad(kind_what(kind), "node " ++ U64.show(nd), "ambiguous-face: " ++ nm ++ " was split into " ++ Nat.show(np) ++ " pieces",
      "select one of " ++ nm ++ ".p0 to " ++ nm ++ ".p" ++ Nat.show(Nat.sub(np, 1n)))
    case 3u64: bad(kind_what(kind), "node " ++ U64.show(nd), "feature-face-not-planar: " ++ nm, "features act on planar faces")
    case 4u64: bad(kind_what(kind), "node " ++ U64.show(nd), "feature-frame-degenerate: " ++ nm,
      "the selected planar face does not yield an orthonormal frame")
    case _: bad(kind_what(kind), "node " ++ U64.show(nd), "nonpositive-amount", "use a positive finite height or depth")

def op_feat_nm_k(+off: Nat, +kind: U64, +b: Body, +nm: String, +rs: List<&2, F.Region>, +amt: X.Xp, +thru: Bool, +e: X.Env, +nd: U64) -> NR:
  +fns = bd_fns(b)
  +fi = name_idx(fns, nm, 0n)
  +nf = List.length(&2, BD.Fn, fns)
  +np = name_pieces(fns, nm, 0n)
  +fa = fa_nth(Ty.brep_fas(bd_brep(b)), fi)
  +fr = frame_of(fa)
  +a = X.xp_ev(amt, e)
  +ms = body_ms(b)
  +big = F64.add(F64.add(F64.add(F64.sub(ms_x1(ms), ms_x0(ms)), F64.sub(ms_y1(ms), ms_y0(ms))), F64.sub(ms_z1(ms), ms_z0(ms))), 1.0f64)
  +aok = Bool.or(Bool.and(thru, Bool.not(U64.is_eq(kind, 0u64))), Bool.and(T.is_finite(a), F64.is_lt(0.0f64, a)))
  +lo = Bool.pick(F64, U64.is_eq(kind, 0u64), 0.0f64, Bool.pick(F64, thru, F64.neg(big), F64.neg(a)))
  +hi = Bool.pick(F64, U64.is_eq(kind, 0u64), a, 0.0f64)
  +code = Bool.pick(U64, Nat.is_lt(fi, nf),
    Bool.pick(U64, fa_planar(fa), Bool.pick(U64, fr_ok(fr), Bool.pick(U64, aok, 0u64, 5u64), 4u64), 3u64),
    Bool.pick(U64, Nat.is_lt(0n, np), 2u64, 1u64))
  feat_nm_go(code, kind, b, nm, fr, rs, lo, hi, e, nd, np, off)

type FI is Data:
  FI{ planar: Bool, fr: FR }

def op_feat_nm(+kind: U64, +b: Body, +nm: String, +rs: List<&2, F.Region>, +amt: X.Xp, +thru: Bool, +e: X.Env, +nd: U64) -> NR:
  op_feat_nm_k(0n, kind, b, nm, rs, amt, thru, e, nd)

def fi_planar(+x: FI) -> Bool:
  FI{planar, fr} = x
  planar

def fi_fr(+x: FI) -> FR:
  FI{planar, fr} = x
  fr

def face_fi(+f: Ty.Face) -> FI:
  FI{fa_planar(f), frame_of(f)}

def fi_at(+br: Ty.Brep, +i: Nat) -> FI:
  face_fi(fa_nth(Ty.brep_fas(br), i))

def tri_rg(+ax: F64, +ay: F64, +bx: F64, +by: F64, +cx: F64, +cy: F64) -> F.Region:
  path_rg(xk(ax), xk(ay), [F.S_line{xk(bx), xk(by)}, F.S_line{xk(cx), xk(cy)}])

def ech_rg(+hole: Bool, +r: F64, +c: F64) -> F.Region:
  +e = F64.mul(0.25f64, c)
  +lo = F64.neg(F64.add(c, e))
  +rin = F64.sub(r, e)
  +rout = F64.add(F64.add(r, c), e)
  +bin = F64.sub(F64.sub(r, c), e)
  +bout = F64.add(r, e)
  Bool.pick(F.Region, hole, tri_rg(rin, lo, rout, e, rin, e), tri_rg(bin, e, bout, lo, bout, e))

def efil_rg(+hole: Bool, +r: F64, +c: F64) -> F.Region:
  +e = F64.mul(0.25f64, c)
  +lo = F64.neg(c)
  Bool.pick(F.Region, hole,
    path_rg(xk(F64.sub(r, e)), xk(e), [F.S_line{xk(F64.sub(r, e)), xk(lo)}, F.S_line{xk(r), xk(lo)},
      F.S_arc{xk(F64.add(r, c)), xk(lo), xk(c), xk(F64.add(r, c)), xk(0.0f64), False{}}, F.S_line{xk(F64.add(r, c)), xk(e)}]),
    path_rg(xk(F64.sub(r, c)), xk(e), [F.S_line{xk(F64.sub(r, c)), xk(0.0f64)},
      F.S_arc{xk(F64.sub(r, c)), xk(lo), xk(c), xk(r), xk(lo), False{}}, F.S_line{xk(F64.add(r, e)), xk(lo)},
      F.S_line{xk(F64.add(r, e)), xk(e)}]))

def fd_by_zz(fs: List<&2, SO.Fd>, done: Bool, +acc: SO.Fd, +fi: Nat) -> SO.Fd:
  match fs:
    case []: acc
    case +f <> t:
      match done:
        case True{}: acc
        case False{}:
          +hit = Nat.is_eq(SO.fd_fi(f), fi)
          fd_by_zz(t, hit, Bool.pick(SO.Fd, hit, f, acc), fi)

def fd_by(fs: List<&2, SO.Fd>, +fi: Nat) -> SO.Fd:
  fd_by_zz(fs, False{}, SO.fd_dflt(), fi)

def on_face(+b: Ty.Brep, +fi: Nat, +p: V.Point) -> Bool:
  +fd = fd_by(SO.fds_of(b), fi)
  U64.is_eq(Mm.member(SO.fd_fc(fd), MM.p3(p), SO.fd_im(fd)), 1u64)

def lin3(+a: F64, +x: F64, +u: F64, +y: F64, +w: F64) -> F64:
  F64.add(F64.add(a, F64.mul(x, u)), F64.mul(y, w))

def pt3(+x: F64, +y: F64, +z: F64) -> V.Point:
  V.Pt{x, y, z}

def fr_at(+fr: FR, +x: F64, +y: F64) -> FR:
  FR{ok, +o, +u, +w, +n} = fr
  +px = lin3(V.pt_x(o), x, V.dr_x(u), y, V.dr_x(w))
  +py = lin3(V.pt_y(o), x, V.dr_y(u), y, V.dr_y(w))
  +pz = lin3(V.pt_z(o), x, V.dr_z(u), y, V.dr_z(w))
  FR{ok, pt3(px, py, pz), u, w, n}

def fr_pt(+fr: FR) -> V.Point:
  FR{ok, o, u, w, n} = fr
  o

def ech_place(t: NR, +b: Body, +fr: FR, +off: Nat) -> NR:
  match t:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+tb, fx}: NR_ok{{Bd{bd_cells(tb), bd_brep(tb), fn_off(bd_fns(tb), off), pl_frame(bd_pl(b), fr), bd_rv(tb), bd_xb(tb)} : Body}, fx}

def ech_df(t: NR, +b: Body, +nd: U64) -> NR:
  match t:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+tool, fx}: bool_nr(B8.run(B8.tag_diff(), bool_in(b), bool_in(tool), nd, 0u64, 0u64, False{}), b, tool)

def ech_nr(+t: NR, +b: Body, +fr: FR, +nd: U64, +off: Nat) -> NR:
  ech_df(ech_place(t, b, fr, off), b, nd)

def ech_mk(tl: Bool, +t: NR, +b: Body, +fr: FR, +nd: U64, +off: Nat) -> NR:
  match tl:
    case True{}: ech_place(t, b, fr, off)
    case False{}: ech_nr(t, b, fr, nd, off)

def ech_go2(+code: U64, +b: Body, +nm: String, +fr: FR, +hole: Bool, +r: F64, +c: F64, +fl: Bool, +e: X.Env, +nd: U64, +np: Nat,
    +wh: String, +off: Nat, +tl: Bool) -> NR:
  match code:
    case 0u64: ech_mk(tl, op_rev([Bool.pick(F.Region, fl, efil_rg(hole, r, c), ech_rg(hole, r, c))], e, nd), b, fr, nd, off)
    case 1u64: bad(wh, "node " ++ U64.show(nd), "face-not-found: " ++ nm, "select a face name from the faces verb")
    case 2u64: bad(wh, "node " ++ U64.show(nd), "ambiguous-face: " ++ nm ++ " was split into " ++ Nat.show(np) ++ " pieces",
      "select one of " ++ nm ++ ".p0 to " ++ nm ++ ".p" ++ Nat.show(Nat.sub(np, 1n)))
    case 3u64: bad(wh, "node " ++ U64.show(nd), "feature-face-not-planar: " ++ nm, "circular edge features act on circles in planar faces")
    case 4u64: bad(wh, "node " ++ U64.show(nd), "feature-frame-degenerate: " ++ nm,
      "the selected planar face does not yield an orthonormal frame")
    case _: bad(wh, "node " ++ U64.show(nd), "bad-" ++ wh, "use a positive " ++ wh ++ " smaller than the circle radius, or on a hole edge smaller than four times the hole radius")

def ech_go(+code: U64, +b: Body, +nm: String, +fr: FR, +hole: Bool, +r: F64, +c: F64, +fl: Bool, +e: X.Env, +nd: U64, +np: Nat, +off: Nat, +tl: Bool) -> NR:
  ech_go2(code, b, nm, fr, hole, r, c, fl, e, nd, np, Bool.pick(String, fl, "fillet", "chamfer"), off, tl)

def blend_ok(fit: Bool, +r: NR, +far: F64, +lim: F64, +sb: F64, +nm: String, +wh: String, +nd: U64) -> NR:
  match fit:
    case True{}: r
    case False{}: bad(wh, "node " ++ U64.show(nd), "blend-wider-than-face: " ++ nm ++ " reaches " ++ NU.f_show(far) ++ " mm from the edge and the " ++ wh ++ " needs " ++ NU.f_show(sb),
      "use at most " ++ NU.f_show(lim) ++ " on this edge")

def blend_two(r: NR, +b: Body, +fi: Nat, +far: F64, +lim: F64, +sb: F64, +wh: String, +nd: U64, +vr: Bool) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+rb, +fx}:
      +nm = ED.fn_at(bd_fns(b), fi)
      +has = Bool.and(Bool.not(vr), ED.fn_has_piece(bd_fns(rb), nm))
      blend_ok(Bool.or(has, F64.is_le(sb, F64.mul(far, 1.000000001f64))), NR_ok{rb, fx}, far, lim, sb, nm, wh, nd)

def blend_nr(+r: NR, +b: Body, +inf: ED.EInfo, +sz: F64, +fil: Bool, +vr: Bool, +nd: U64) -> NR:
  +sb = ED.blend_setback(inf, sz, fil)
  +wh = Bool.pick(String, fil, "fillet", "chamfer")
  +f1 = ED.face_reach(bd_brep(b), ED.ei_f1(inf), inf)
  +f2 = ED.face_reach(bd_brep(b), ED.ei_f2(inf), inf)
  +lim = F64.div(F64.mul(sz, F64.min(f1, f2)), sb)
  blend_two(blend_two(r, b, ED.ei_f1(inf), f1, lim, sb, wh, nd, vr), b, ED.ei_f2(inf), f2, lim, sb, wh, nd, vr)

def ech_fit_go(code: U64, +r: NR, +b: Body, +inf: ED.EInfo, +c: F64, +fl: Bool, +nd: U64) -> NR:
  match code:
    case 0u64: blend_nr(r, b, inf, c, fl, False{}, nd)
    case _: r

def ech_fit(tl: Bool, +r: NR, +b: Body, +o: V.Point, +rad: F64, +c: F64, +fl: Bool, +nd: U64) -> NR:
  match tl:
    case True{}: r
    case False{}:
      +inf = ED.circ_find(bd_brep(b), o, rad)
      ech_fit_go(ED.ei_code(inf), r, b, inf, c, fl, nd)

def op_echamf_k(+off: Nat, +b: Body, +s: Sel, +xx: X.Xp, +yy: X.Xp, +rr: X.Xp, +cc: X.Xp, +fl: Bool, +e: X.Env, +nd: U64, +tl: Bool) -> NR:
  +nm = sel_nm(s)
  +fns = bd_fns(b)
  +fi = name_idx(fns, nm, 0n)
  +nf = List.length(&2, BD.Fn, fns)
  +np = name_pieces(fns, nm, 0n)
  +inf = fi_at(bd_brep(b), fi)
  +x = X.xp_ev(xx, e)
  +y = X.xp_ev(yy, e)
  +r = X.xp_ev(rr, e)
  +c = X.xp_ev(cc, e)
  +fr = fr_at(fi_fr(inf), x, y)
  +probe = fr_pt(fr_at(fi_fr(inf), F64.add(x, F64.add(r, F64.mul(0.5f64, c))), y))
  +hole = on_face(bd_brep(b), fi, probe)
  +cok = Bool.and(Bool.and(T.is_finite(c), F64.is_lt(0.0f64, c)), Bool.and(T.is_finite(r), F64.is_lt(c, Bool.pick(F64, hole, F64.mul(4.0f64, r), r))))
  +code = Bool.pick(U64, Nat.is_lt(fi, nf),
    Bool.pick(U64, fi_planar(inf), Bool.pick(U64, fr_ok(fr), Bool.pick(U64, cok, 0u64, 5u64), 4u64), 3u64),
    Bool.pick(U64, Nat.is_lt(0n, np), 2u64, 1u64))
  ech_fit(tl, ech_go(code, b, nm, fr, hole, r, c, fl, e, nd, np, off, tl), b, fr_o(fr), r, c, fl, nd)

def op_echamf(+b: Body, +s: Sel, +xx: X.Xp, +yy: X.Xp, +rr: X.Xp, +cc: X.Xp, +fl: Bool, +e: X.Env, +nd: U64) -> NR:
  op_echamf_k(0n, b, s, xx, yy, rr, cc, fl, e, nd, False{})

def dsc(+k: F64, +d: V.Dir) -> V.Dir:
  V.Dr{F64.mul(k, V.dr_x(d)), F64.mul(k, V.dr_y(d)), F64.mul(k, V.dr_z(d))}

def pmove(+p: V.Point, +k: F64, +d: V.Dir) -> V.Point:
  pt3(F64.add(V.pt_x(p), F64.mul(k, V.dr_x(d))), F64.add(V.pt_y(p), F64.mul(k, V.dr_y(d))), F64.add(V.pt_z(p), F64.mul(k, V.dr_z(d))))

def pdot(+a: V.Point, +b: V.Point, +d: V.Dir) -> F64:
  F64.add(F64.add(F64.mul(F64.sub(V.pt_x(b), V.pt_x(a)), V.dr_x(d)), F64.mul(F64.sub(V.pt_y(b), V.pt_y(a)), V.dr_y(d))),
    F64.mul(F64.sub(V.pt_z(b), V.pt_z(a)), V.dr_z(d)))

def efr_to_fr(f: ED.EFr) -> FR:
  ED.EFr{ok, o, u, w, n} = f
  FR{ok, o, u, w, n}

def lch_nr(+t: NR, +b: Body, +fr: FR, +nd: U64) -> NR:
  match t:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+tb, fx}:
      +tool = {Bd{bd_cells(tb), bd_brep(tb), bd_fns(tb), pl_frame(bd_pl(b), fr), bd_rv(tb), bd_xb(tb)} : Body}
      bool_nr(B8.run(B8.tag_diff(), bool_in(b), bool_in(tool), nd, 0u64, 0u64, False{}), b, tool)

def lch_un_nr(+t: NR, +b: Body, +fr: FR, +nd: U64) -> NR:
  match t:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+tb, fx}:
      +tool = {Bd{bd_cells(tb), bd_brep(tb), bd_fns(tb), pl_frame(bd_pl(b), fr), bd_rv(tb), bd_xb(tb)} : Body}
      bool_nr(B8.run(B8.tag_union(), bool_in(b), bool_in(tool), nd, 0u64, 0u64, False{}), b, tool)

def edge_pad(+fds: List<&2, SO.Fd>, +o: V.Point, +u: V.Dir, +d: V.Dir, +zpos: F64, +sgn: F64, +c: F64, +pmax: F64) -> F64:
  +eps = F64.mul(0.05f64, c)
  +pt = pmove(pmove(o, F64.add(zpos, F64.mul(sgn, eps)), d), F64.neg(eps), u)
  +ins = U64.is_eq(SO.classify(fds, pt), 1u64)
  Bool.pick(F64, ins, 0.0f64, pmax)

def ccv_ein_pick(ok1: Bool, +ok2: Bool, +e1: F64, +e2: F64, +e3: F64) -> F64:
  match ok1:
    case True{}: e1
    case False{}: Bool.pick(F64, ok2, e2, e3)

def ccv_ein(+fds: List<&2, SO.Fd>, +o: V.Point, +u: V.Dir, +d: V.Dir, +len: F64, +sin_a: F64, +rmax: F64) -> F64:
  +mid = pmove(o, F64.mul(0.5f64, len), d)
  +e1 = F64.min(F64.mul(0.25f64, rmax), 0.5f64)
  +e2 = F64.min(F64.mul(0.08f64, rmax), 0.15f64)
  +e3 = F64.min(F64.mul(0.02f64, rmax), 0.03f64)
  +p1 = pmove(mid, F64.neg(F64.div(e1, sin_a)), u)
  +p2 = pmove(mid, F64.neg(F64.div(e2, sin_a)), u)
  +in1 = U64.is_eq(SO.classify(fds, p1), 1u64)
  +in2 = U64.is_eq(SO.classify(fds, p2), 1u64)
  ccv_ein_pick(in1, in2, e1, e2, e3)

def lch_spec_run(ok: Bool, +sp: ED.ToolSpec, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case False{}: bad("chamfer", "node " ++ U64.show(nd), "bad-chamfer", "use a positive chamfer on two non-coplanar faces")
    case True{}: lch_nr(op_prism([ED.ts_rg(sp)], xk(ED.ts_z0(sp)), xk(ED.ts_z1(sp)), e, nd), b, efr_to_fr(ED.ts_fr(sp)), nd)

def lch_circ_run(ok: Bool, +inf: ED.EInfo, +c: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case False{}: bad("chamfer", "node " ++ U64.show(nd), "bad-chamfer", "use a positive chamfer smaller than the circle radius")
    case True{}:
      +fr = {FR{True{}, ED.ei_c(inf), ED.ei_u(inf), ED.ei_v(inf), ED.ei_dir(inf)} : FR}
      ech_nr(op_rev([ech_rg(ED.ei_hole(inf), ED.ei_r(inf), c)], e, nd), b, fr, nd, 0n)

def lch_kind_old(kd: U64, +inf: ED.EInfo, +c: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match kd:
    case 0u64:
      +fr = ED.edge_bis_frame(ED.ei_p0(inf), ED.ei_p1(inf), ED.ei_n1(inf), ED.ei_n2(inf))
      +fds = SO.fds_of(bd_brep(b))
      +pmax = F64.mul(0.25f64, c)
      +pad0 = edge_pad(fds, ED.efr_o(fr), ED.efr_u(fr), ED.efr_n(fr), 0.0f64, F64.neg(1.0f64), c, pmax)
      +pad1 = edge_pad(fds, ED.efr_o(fr), ED.efr_u(fr), ED.efr_n(fr), ED.ei_len(inf), 1.0f64, c, pmax)
      +sp = ED.lchamf_spec(inf, c, pad0, pad1)
      lch_spec_run(ED.ts_ok(sp), sp, b, e, nd)
    case 1u64:
      +r = ED.ei_r(inf)
      +rmax = Bool.pick(F64, ED.ei_hole(inf), F64.mul(4.0f64, r), r)
      lch_circ_run(F64.is_lt(c, rmax), inf, c, b, e, nd)
    case _: bad("chamfer", "node " ++ U64.show(nd), "faces-share-no-edge", "select a linear or circular convex edge")

def lch_pick_nr(is_un: Bool, +t: NR, +b: Body, +fr: FR, +nd: U64) -> NR:
  match is_un:
    case True{}: lch_un_nr(t, b, fr, nd)
    case False{}: lch_nr(t, b, fr, nd)

def lfil_tool_run(ok: Bool, +is_un: Bool, +sp: ED.ToolSpec, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case False{}: bad("fillet", "node " ++ U64.show(nd), "bad-fillet", "use positive fillet radii on two non-coplanar faces")
    case True{}: lch_pick_nr(is_un, op_prism([ED.ts_rg(sp)], xk(ED.ts_z0(sp)), xk(ED.ts_z1(sp)), e, nd), b, efr_to_fr(ED.ts_fr(sp)), nd)

def ms_div_go(+r: KD.MR, +br: Ty.Brep) -> Ms:
  KD.MR{c, +m, +e, +slv, +rad, +ar, +sla} = r
  +bb0 = br_bb(br)
  +lin = F64.mul(bb_m(bb0), 1.7763568394002505e-15f64)
  ms_mk(Acc{i_nth(KD.mv_iv(m, e, slv, rad), 0n), I.iwiden(I.ipt(ar), F64.add(sla, F64.mul(ar, 1.0e-12f64))), I.ipt(F64.mul(8.0f64, bb_m(bb0)))}, bb_wid(bb0, lin), lin, br)

def ms_div(+br: Ty.Brep) -> Ms:
  ms_div_go(KD.brep_mom(br), br)

def bt_div_ok(+b: Body, +fx: Fx, +pl: Pl, +dl: List<&2, B8.Del>) -> NR:
  NR_ok{Bd{[], bd_brep(b), bd_fns(b), pl, [], Xb{[ms_div(bd_brep(b))], 0n, False{}, "", dl, [], []}}, fx}

def bt_div_nr(r: NR, +pl: Pl, +dl: List<&2, B8.Del>) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+b, fx}: bt_div_ok(b, fx, pl, dl)

def spl_pub(+br: Ty.Brep, +fns: List<&2, BD.Fn>, +cvx: Bool, +b: Body) -> NR:
  +m = ms_div(br)
  NR_ok{Bd{[], br, fns, bd_pl(b), [], Xb{[m], 0n, False{}, "local-blend-certified", [], [], []}},
    Fx{Bool.pick(Mat, cvx, M_remove{}, M_add{}), 1n, 2n, ms_ns(m), ms_genus(m)}}

def spl_sound(code: U64, +br: Ty.Brep) -> Bool:
  match code:
    case 0u64: B8.VR_ok(B8.vcore(br))
    case _: False{}

def lch_pick_k(ok: Bool, +bt: BD.Bt, +inf: ED.EInfo, +c: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case True{}: spl_pub(SPE.bt_b(bt), SPE.bt_f(bt), True{}, b)
    case False{}: lch_kind_old(0u64, inf, c, b, e, nd)

def lch_ft(m: SHF.Ft, +inf: ED.EInfo, +c: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  SHF.Ft{+code, +bt} = m
  lch_pick_k(spl_sound(code, SPE.bt_b(bt)), bt, inf, c, b, e, nd)

def lch_ln(+inf: ED.EInfo, +c: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  lch_ft(SPE.edge(inf, bd_brep(b), bd_fns(b), c, c, False{}, nd), inf, c, b, e, nd)

def lch_kind(kd: U64, +inf: ED.EInfo, +c: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match kd:
    case 0u64: lch_ln(inf, c, b, e, nd)
    case +k: lch_kind_old(k, inf, c, b, e, nd)

def lch_sense(sns: U64, +inf: ED.EInfo, +c: F64, +b: Body, +n1: String, +n2: String, +e: X.Env, +nd: U64) -> NR:
  match sns:
    case 1u64: lch_kind(ED.ei_kind(inf), inf, c, b, e, nd)
    case 2u64: nr_err(T.F_unsupported{}, "chamfer", "node " ++ U64.show(nd), "edge-not-convex: " ++ n1 ++ " " ++ n2,
      "chamfers add no material; a concave edge needs a fillet or a pad")
    case _: bad("chamfer", "node " ++ U64.show(nd), "faces-share-no-edge: " ++ n1 ++ " " ++ n2, "select two faces meeting along a convex edge")

def lch_chk(cok: Bool, +inf: ED.EInfo, +c: F64, +b: Body, +n1: String, +n2: String, +e: X.Env, +nd: U64) -> NR:
  match cok:
    case False{}: bad("chamfer", "node " ++ U64.show(nd), "bad-chamfer", "use a positive chamfer")
    case True{}: lch_sense(ED.ei_sense(inf), inf, c, b, n1, n2, e, nd)

def lch_code(code: U64, +inf: ED.EInfo, +c: F64, +b: Body, +n1: String, +n2: String, +e: X.Env, +nd: U64) -> NR:
  match code:
    case 0u64: lch_chk(Bool.and(T.is_finite(c), F64.is_lt(0.0f64, c)), inf, c, b, n1, n2, e, nd)
    case 1u64: bad("chamfer", "node " ++ U64.show(nd), "face-not-found: " ++ n1 ++ " or " ++ n2, "select face names from the faces verb")
    case _: bad("chamfer", "node " ++ U64.show(nd), "faces-share-no-edge: " ++ n1 ++ " " ++ n2, "name two faces that meet along one edge (use the edges verb)")

def op_lchamf(+b: Body, +n1: String, +n2: String, +cc: X.Xp, +e: X.Env, +nd: U64) -> NR:
  +inf = ED.edge_find(bd_brep(b), bd_fns(b), n1, n2)
  +c = X.xp_ev(cc, e)
  blend_nr(lch_code(ED.ei_code(inf), inf, c, b, n1, n2, e, nd), b, inf, c, False{}, False{}, nd)

def lfil_var_go(+is_cvx: Bool, +bt: BD.Bt, +fr: FR, +b: Body, +nd: U64) -> NR:
  lch_pick_nr(Bool.not(is_cvx), bt_div_nr(bt_check(bt, [], pl_id(), "fillet", []), pl_id(), []), b, fr, nd)

def lfil_var_ok(ok: Bool, +is_cvx: Bool, +sin_a: F64, +cos_a: F64, +ra: F64, +rb: F64, +z0: F64, +z1: F64, +e_in: F64, +fr: FR, +b: Body, +nd: U64) -> NR:
  match ok:
    case False{}: bad("fillet", "node " ++ U64.show(nd), "bad-fillet", "variable-radius fillet radii must stay positive along the edge")
    case True{}: lfil_var_go(is_cvx, SHF.coned(ED.var_fillet_tool_bt(sin_a, cos_a, ra, rb, z0, z1, is_cvx, e_in, nd), V.Pt{0.0f64, 0.0f64, z0}, V.Pt{0.0f64, 0.0f64, z1}, False{}), fr, b, nd)

def pad_if_cvx(is_cvx: Bool, +fds: List<&2, SO.Fd>, +o: V.Point, +u: V.Dir, +d: V.Dir, +zpos: F64, +sgn: F64, +c: F64, +pmax: F64) -> F64:
  match is_cvx:
    case False{}: 0.0f64
    case True{}: edge_pad(fds, o, u, d, zpos, sgn, c, pmax)

def ein_if_ccv(is_cvx: Bool, +fds: List<&2, SO.Fd>, +o: V.Point, +u: V.Dir, +d: V.Dir, +len: F64, +sin_a: F64, +rmax: F64) -> F64:
  match is_cvx:
    case True{}: 0.0f64
    case False{}: ccv_ein(fds, o, u, d, len, sin_a, rmax)

def lfil_ln_var(+is_cvx: Bool, +inf: ED.EInfo, +r0: F64, +r1: F64, +b: Body, +nd: U64) -> NR:
  +efr = ED.edge_bis_frame(ED.ei_p0(inf), ED.ei_p1(inf), ED.ei_n1(inf), ED.ei_n2(inf))
  +sin_a = ED.ddot(ED.efr_u(efr), ED.ei_n1(inf))
  +cos_a = F64.sqrt(F64.max(0.0f64, F64.sub(1.0f64, F64.mul(sin_a, sin_a))))
  +len = ED.ei_len(inf)
  +flp = F64.is_lt(ED.ddot(ED.efr_n(efr), ED.ei_dir(inf)), 0.0f64)
  +ra0 = Bool.pick(F64, flp, r1, r0)
  +rb0 = Bool.pick(F64, flp, r0, r1)
  +fds = SO.fds_of(bd_brep(b))
  +rmax = F64.max(r0, r1)
  +pmax0 = F64.min(F64.mul(0.1f64, ra0), F64.mul(0.05f64, len))
  +pmax1 = F64.min(F64.mul(0.1f64, rb0), F64.mul(0.05f64, len))
  +pad0 = pad_if_cvx(is_cvx, fds, ED.efr_o(efr), ED.efr_u(efr), ED.efr_n(efr), 0.0f64, F64.neg(1.0f64), ra0, pmax0)
  +pad1 = pad_if_cvx(is_cvx, fds, ED.efr_o(efr), ED.efr_u(efr), ED.efr_n(efr), len, 1.0f64, rb0, pmax1)
  +z0 = F64.neg(pad0)
  +z1 = F64.add(len, pad1)
  +dr = F64.div(F64.sub(rb0, ra0), len)
  +ra = F64.add(ra0, F64.mul(dr, z0))
  +rb = F64.add(ra0, F64.mul(dr, z1))
  +e_in = ein_if_ccv(is_cvx, fds, ED.efr_o(efr), ED.efr_u(efr), ED.efr_n(efr), len, sin_a, rmax)
  +ok = Bool.and(ED.efr_ok(efr), Bool.and(F64.is_lt(1.0e-6f64, sin_a), Bool.and(F64.is_lt(1.0e-6f64, cos_a), Bool.and(F64.is_lt(0.0f64, ra), F64.is_lt(0.0f64, rb)))))
  lfil_var_ok(ok, is_cvx, sin_a, cos_a, ra, rb, z0, z1, e_in, efr_to_fr(efr), b, nd)

def lfil_ln_const_go(is_cvx: Bool, +efr: ED.EFr, +fds: List<&2, SO.Fd>, +inf: ED.EInfo, +r: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match is_cvx:
    case True{}:
      +pmax = F64.mul(0.25f64, r)
      +pad0 = edge_pad(fds, ED.efr_o(efr), ED.efr_u(efr), ED.efr_n(efr), 0.0f64, F64.neg(1.0f64), r, pmax)
      +pad1 = edge_pad(fds, ED.efr_o(efr), ED.efr_u(efr), ED.efr_n(efr), ED.ei_len(inf), 1.0f64, r, pmax)
      +sp = ED.lfillet_cvx_spec(inf, r, pad0, pad1)
      lfil_tool_run(ED.ts_ok(sp), False{}, sp, b, e, nd)
    case False{}:
      +sin_a = ED.ddot(ED.efr_u(efr), ED.ei_n1(inf))
      +e_in = ccv_ein(fds, ED.efr_o(efr), ED.efr_u(efr), ED.efr_n(efr), ED.ei_len(inf), sin_a, r)
      +sp = ED.lfillet_ccv_spec(inf, r, e_in, 0.0f64, 0.0f64)
      lfil_tool_run(ED.ts_ok(sp), True{}, sp, b, e, nd)

def lfil_ln_const(+is_cvx: Bool, +inf: ED.EInfo, +r: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  +efr = ED.edge_bis_frame(ED.ei_p0(inf), ED.ei_p1(inf), ED.ei_n1(inf), ED.ei_n2(inf))
  lfil_ln_const_go(is_cvx, efr, SO.fds_of(bd_brep(b)), inf, r, b, e, nd)

def lfil_ln_old(eq: Bool, +is_cvx: Bool, +inf: ED.EInfo, +r0: F64, +r1: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match eq:
    case True{}: lfil_ln_const(is_cvx, inf, r0, b, e, nd)
    case False{}: lfil_ln_var(is_cvx, inf, r0, r1, b, nd)

def lfil_ln_pick(ok: Bool, +bt: BD.Bt, +is_cvx: Bool, +inf: ED.EInfo, +r0: F64, +r1: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case True{}: spl_pub(SPE.bt_b(bt), SPE.bt_f(bt), is_cvx, b)
    case False{}: lfil_ln_old(F64.is_eq(r0, r1), is_cvx, inf, r0, r1, b, e, nd)

def lfil_ft(m: SHF.Ft, +is_cvx: Bool, +inf: ED.EInfo, +r0: F64, +r1: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  SHF.Ft{+code, +bt} = m
  lfil_ln_pick(spl_sound(code, SPE.bt_b(bt)), bt, is_cvx, inf, r0, r1, b, e, nd)

def lfil_ln_eq(+is_cvx: Bool, +inf: ED.EInfo, +r0: F64, +r1: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  lfil_ft(SPE.edge(inf, bd_brep(b), bd_fns(b), r0, r1, True{}, nd), is_cvx, inf, r0, r1, b, e, nd)

def lfil_cc_do(is_cvx: Bool, +hole: Bool, +r: F64, +r0: F64, +fr: FR, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match is_cvx:
    case True{}: ech_nr(op_rev([efil_rg(hole, r, r0)], e, nd), b, fr, nd, 0n)
    case False{}:
      +e_in = F64.min(F64.mul(0.25f64, r0), F64.mul(0.25f64, r))
      lch_un_nr(op_rev([ED.cfillet_ccv_rg(hole, r, r0, e_in)], e, nd), b, fr, nd)

def lfil_cc_run(ok: Bool, +is_cvx: Bool, +inf: ED.EInfo, +r0: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case False{}: bad("fillet", "node " ++ U64.show(nd), "bad-fillet", "fillet radius is too large for this circular edge")
    case True{}:
      +fr = {FR{True{}, ED.ei_c(inf), ED.ei_u(inf), ED.ei_v(inf), ED.ei_dir(inf)} : FR}
      lfil_cc_do(is_cvx, ED.ei_hole(inf), ED.ei_r(inf), r0, fr, b, e, nd)

def lfil_cc_eq(eq: Bool, +is_cvx: Bool, +inf: ED.EInfo, +r0: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match eq:
    case False{}: nr_err(T.F_unsupported{}, "fillet", "node " ++ U64.show(nd), "fillet-circle-variable-not-supported", "use a constant radius for circular edges")
    case True{}:
      +r = ED.ei_r(inf)
      +hole = ED.ei_hole(inf)
      +rmax = Bool.pick(F64, is_cvx, Bool.pick(F64, hole, F64.mul(4.0f64, r), r), Bool.pick(F64, hole, r, F64.mul(4.0f64, r)))
      lfil_cc_run(F64.is_lt(r0, rmax), is_cvx, inf, r0, b, e, nd)

def lfil_kind(kd: U64, +is_cvx: Bool, +inf: ED.EInfo, +r0: F64, +r1: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match kd:
    case 0u64: lfil_ln_eq(is_cvx, inf, r0, r1, b, e, nd)
    case 1u64: lfil_cc_eq(F64.is_eq(r0, r1), is_cvx, inf, r0, b, e, nd)
    case _: bad("fillet", "node " ++ U64.show(nd), "faces-share-no-edge", "select a linear or circular edge")

def lfil_sense(sns: U64, +inf: ED.EInfo, +r0: F64, +r1: F64, +b: Body, +n1: String, +n2: String, +e: X.Env, +nd: U64) -> NR:
  match sns:
    case 1u64: lfil_kind(ED.ei_kind(inf), True{}, inf, r0, r1, b, e, nd)
    case 2u64: lfil_kind(ED.ei_kind(inf), False{}, inf, r0, r1, b, e, nd)
    case _: bad("fillet", "node " ++ U64.show(nd), "edge-not-filletable: " ++ n1 ++ " " ++ n2, "select two faces meeting along a convex or concave edge")

def lfil_chk(ok: Bool, +inf: ED.EInfo, +r0: F64, +r1: F64, +b: Body, +n1: String, +n2: String, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case False{}: bad("fillet", "node " ++ U64.show(nd), "bad-fillet", "use positive finite fillet radii")
    case True{}: lfil_sense(ED.ei_sense(inf), inf, r0, r1, b, n1, n2, e, nd)

def lfil_code(code: U64, +inf: ED.EInfo, +r0: F64, +r1: F64, +b: Body, +n1: String, +n2: String, +e: X.Env, +nd: U64) -> NR:
  match code:
    case 0u64: lfil_chk(Bool.and(ED.f_pos(r0), ED.f_pos(r1)), inf, r0, r1, b, n1, n2, e, nd)
    case 1u64: bad("fillet", "node " ++ U64.show(nd), "face-not-found: " ++ n1 ++ " or " ++ n2, "select face names from the faces verb")
    case _: bad("fillet", "node " ++ U64.show(nd), "faces-share-no-edge: " ++ n1 ++ " " ++ n2, "name two faces that meet along one edge (use the edges verb)")

def op_lfillet(+b: Body, +n1: String, +n2: String, +r0x: X.Xp, +r1x: X.Xp, +e: X.Env, +nd: U64) -> NR:
  +inf = ED.edge_find(bd_brep(b), bd_fns(b), n1, n2)
  +r0 = X.xp_ev(r0x, e)
  +r1 = X.xp_ev(r1x, e)
  blend_nr(lfil_code(ED.ei_code(inf), inf, r0, r1, b, n1, n2, e, nd), b, inf, F64.max(r0, r1), True{}, Bool.not(F64.is_eq(r0, r1)), nd)

def sg_add(s: F.Seg, +e: X.Env, +acc: V.Point) -> V.Point:
  match s:
    case F.S_line{x, y}: pt3(F64.add(V.pt_x(acc), X.xp_ev(x, e)), F64.add(V.pt_y(acc), X.xp_ev(y, e)), F64.add(V.pt_z(acc), 1.0f64))
    case F.S_arc{cx, cy, r, x, y, ccw}: pt3(F64.add(V.pt_x(acc), X.xp_ev(x, e)), F64.add(V.pt_y(acc), X.xp_ev(y, e)), F64.add(V.pt_z(acc), 1.0f64))

def sg_acc(ss: List<&2, F.Seg>, +e: X.Env, +acc: V.Point) -> V.Point:
  match ss:
    case []: acc
    case s <> t: sg_acc(t, e, sg_add(s, e, acc))

def lp_probe(l: F.Loop, +e: X.Env) -> V.Vec2:
  match l:
    case F.L_circ{cx, cy, r}: V.V2{X.xp_ev(cx, e), X.xp_ev(cy, e)}
    case F.L_open{x, y, segs}: V.V2{X.xp_ev(x, e), X.xp_ev(y, e)}
    case F.L_path{x, y, segs}:
      +s = sg_acc(segs, e, pt3(X.xp_ev(x, e), X.xp_ev(y, e), 1.0f64))
      V.V2{F64.div(V.pt_x(s), V.pt_z(s)), F64.div(V.pt_y(s), V.pt_z(s))}

def rgs_probe(rs: List<&2, F.Region>, +e: X.Env) -> V.Vec2:
  match rs:
    case []: V.V2{0.0f64, 0.0f64}
    case r <> t:
      F.Rg{o, hs} = r
      lp_probe(o, e)

def dir_eq(+a: V.Dir, +b: V.Dir) -> Bool:
  Bool.and(F64.is_eq(V.dr_x(a), V.dr_x(b)), Bool.and(F64.is_eq(V.dr_y(a), V.dr_y(b)), F64.is_eq(V.dr_z(a), V.dr_z(b))))

def on_fd(+fds: List<&2, SO.Fd>, +fi: Nat, +p: V.Point) -> Bool:
  +fd = fd_by(fds, fi)
  U64.is_eq(Mm.member(SO.fd_fc(fd), MM.p3(p), SO.fd_im(fd)), 1u64)

def cand_hit(par: Bool, +strict: Bool, +fds: List<&2, SO.Fd>, +fi: Nat, +fr: FR, +n: V.Dir, +p: V.Point) -> Bool:
  match par:
    case False{}: False{}
    case True{}:
      match strict:
        case False{}: True{}
        case True{}: on_fd(fds, fi, pmove(p, F64.neg(pdot(fr_o(fr), p, n)), n))

def cand_go(fs: List<&2, BD.Fn>, fas: List<&2, Ty.Face>, +fds: List<&2, SO.Fd>, +fi: Nat, +n: V.Dir, +p: V.Point,
    +strict: Bool, +base: U64) -> String:
  match fs:
    case []: ""
    case f <> t:
      match fas:
        case []: ""
        case +a <> u:
          +fr = frame_of(a)
          +par = Bool.and(fa_planar(a), Bool.and(fr_ok(fr), dir_eq(fr_n(fr), n)))
          Bool.pick(String, cand_hit(par, strict, fds, fi, fr, n, p), " (face " ++ U64.show(base) ++ " " ++ BD.fn_name(f) ++ ")", "") ++
            cand_go(t, u, fds, Nat.add(fi, 1n), n, p, strict, base)

def cand_or(+s: String, +b: Body, +fds: List<&2, SO.Fd>, +n: V.Dir, +p: V.Point, +base: U64) -> String:
  Bool.pick(String, String.is_empty(s), cand_go(bd_fns(b), Ty.brep_fas(bd_brep(b)), fds, 0n, n, p, False{}, base), s)

def faces_for(+b: Body, +fr: FR, +rs: List<&2, F.Region>, +e: X.Env, +base: U64) -> String:
  +q = rgs_probe(rs, e)
  +p = fr_pt(fr_at(fr, V.v2_x(q), V.v2_y(q)))
  +fds = SO.fds_of(bd_brep(b))
  cand_or(cand_go(bd_fns(b), Ty.brep_fas(bd_brep(b)), fds, 0n, fr_n(fr), p, True{}, base), b, fds, fr_n(fr), p, base)

def side_n(+side: U64) -> V.Dir:
  V.Dr{0.0f64, 0.0f64, Bool.pick(F64, U64.is_eq(side, 0u64), 1.0f64, F64.neg(1.0f64))}

def cell_fr(+side: U64) -> FR:
  FR{True{}, pt3(0.0f64, 0.0f64, 0.0f64), V.Dr{1.0f64, 0.0f64, 0.0f64}, V.Dr{0.0f64, 1.0f64, 0.0f64}, side_n(side)}

def cell_nm(+o: BD.Cl, +side: U64) -> String:
  "n" ++ U64.show(BD.cl_nd(o)) ++ ".c" ++ Nat.show(BD.cl_k(o)) ++ Bool.pick(String, U64.is_eq(side, 0u64), ".top", ".bottom")

def base_idx_zz(fs: List<&2, BD.Fn>, done: Bool, +i: Nat, +nm: String) -> Nat:
  match fs:
    case []: i
    case +f <> t:
      match done:
        case True{}: i
        case False{}:
          +hit = String.eq(BD.fn_base(f), nm)
          base_idx_zz(t, hit, Bool.pick(Nat, hit, i, Nat.add(i, 1n)), nm)

def base_idx(fs: List<&2, BD.Fn>, +nm: String, +i: Nat) -> Nat:
  base_idx_zz(fs, False{}, i, nm)

def feat_bc_go(ok: Bool, +kind: U64, +b: Body, +nm: String, +z: F64, +side: U64, +rs: List<&2, F.Region>, +a: F64,
    +thru: Bool, +e: X.Env, +nd: U64, +base: U64) -> NR:
  match ok:
    case True{}:
      +up = Bool.not(Bool.xor(U64.is_eq(kind, 0u64), U64.is_eq(side, 0u64)))
      feat_k1(kind, b, rs, Bool.pick(F64, up, z, F64.sub(z, a)), Bool.pick(F64, up, F64.add(z, a), z), thru, e, nd)
    case False{}:
      bad(kind_what(kind), "node " ++ U64.show(nd), "face-not-found: " ++ nm ++ " is not a face of node " ++ U64.show(base),
        "select the face by name (coordinates in its frame, faces " ++ U64.show(base) ++ " -f):" ++ faces_for(b, cell_fr(side), rs, e, base))

def feat_bc(+kind: U64, +b: Body, +o: BD.Cl, +side: U64, +rs: List<&2, F.Region>, +a: F64, +thru: Bool, +e: X.Env,
    +nd: U64, +base: U64) -> NR:
  +nm = cell_nm(o, side)
  +fns = bd_fns(b)
  +fi = base_idx(fns, nm, 0n)
  +fa = fa_nth(Ty.brep_fas(bd_brep(b)), fi)
  +fr = frame_of(fa)
  +ok = Bool.and(Nat.is_lt(fi, List.length(&2, BD.Fn, fns)), Bool.and(fa_planar(fa), Bool.and(fr_ok(fr), dir_eq(fr_n(fr), side_n(side)))))
  feat_bc_go(ok, kind, b, nm, V.pt_z(fr_o(fr)), side, rs, a, thru, e, nd, base)

def feat_cell_go(code: U64, +o: BD.Cl, +cs: List<&2, BD.Cl>, +rs: List<&2, F.Region>, +e: X.Env, +nd: U64,
    +iv: List<&2, F64>, +pl: Pl, +kind: U64, +b: Body, +side: U64, +a: F64, +thru: Bool, +base: U64) -> NR:
  match code:
    case 7u64: feat_bc(kind, b, o, side, rs, a, thru, e, nd, base)
    case _: feat_go(code, o, cs, rs, e, nd, iv, pl, kind, b)

def op_feat_cell(+kind: U64, +b: Body, +s: Sel, +rs: List<&2, F.Region>, +amt: X.Xp, +thru: Bool, +e: X.Env, +nd: U64, +base: U64) -> NR:
  Sel{+snd, +sk, +side, nm} = s
  +cs = bd_cells(b)
  +ds = BD.cds_of(cs)
  +ix = find_cell(ds, snd, sk, base)
  +d = B.tb_get(BD.Cd, B.tb_of(BD.Cd, ds, BD.cd_pad()), U32.from_nat(Nat.sub(ix, 1n)))
  +o = BD.cd_c(d)
  +owner = Bool.and(BD.cl_mat(o), Bool.not(Bool.pick(Bool, U64.is_eq(side, 0u64), BD.cd_ttr(d), BD.cd_btr(d))))
  +a = X.xp_ev(amt, e)
  +aok = Bool.or(Bool.and(thru, Bool.not(U64.is_eq(kind, 0u64))), Bool.and(T.is_finite(a), F64.is_lt(0.0f64, a)))
  +iv = ivl(kind, side, BD.cl_lo(o), BD.cl_hi(o), a, thru)
  +nonempty = Bool.or(F64.is_eq(f_nth(iv, 2n), 0.0f64), F64.is_lt(f_nth(iv, 0n), f_nth(iv, 1n)))
  +isEmpty = Bool.and(Nat.is_eq(List.length(&2, BD.Cl, cs), 0n),
    Nat.is_eq(List.length(&2, Ty.Solid, Ty.brep_sos(bd_brep(b))), 0n))
  +isBool = xb_bo(bd_xb(b))
  +code = Bool.pick(U64, isEmpty, 6u64,
    Bool.pick(U64, Nat.is_eq(List.length(&2, BD.Cl, cs), 0n), 5u64,
      Bool.pick(U64, Nat.is_eq(ix, 0n), 1u64, Bool.pick(U64, Bool.not(owner), 2u64,
        Bool.pick(U64, Bool.not(aok), 3u64, Bool.pick(U64, Bool.not(nonempty), 4u64,
          Bool.pick(U64, isBool, 7u64, 0u64)))))))
  feat_cell_go(code, o, cs, rs, e, nd, iv, bd_pl(b), kind, b, side, a, thru, base)

def op_feat_sel(+named: Bool, +kind: U64, +b: Body, +s: Sel, +rs: List<&2, F.Region>, +amt: X.Xp, +thru: Bool, +e: X.Env, +nd: U64, +base: U64) -> NR:
  match named:
    case True{}:
      Sel{snd, sk, side, +nm} = s
      op_feat_nm(kind, b, nm, rs, amt, thru, e, nd)
    case False{}: op_feat_cell(kind, b, s, rs, amt, thru, e, nd, base)

def so_cavs(ss: List<&2, Ty.Solid>, +n: Nat) -> Nat:
  match ss:
    case []: n
    case s <> t:
      Ty.So{g, o, cv} = s
      so_cavs(t, Nat.add(n, List.length(&2, Ty.HShell, cv)))

def n_cav(+br: Ty.Brep) -> Nat:
  so_cavs(Ty.brep_sos(br), 0n)

def sel_fr_go(named: Bool, +b: Body, +nm: String, +side: U64) -> FR:
  match named:
    case True{}: frame_of(fa_nth(Ty.brep_fas(bd_brep(b)), name_idx(bd_fns(b), nm, 0n)))
    case False{}: cell_fr(side)

def sel_s(+s: Sel) -> String:
  Sel{+nd, +k, +side, +nm} = s
  Bool.pick(String, U64.is_eq(side, 2u64),
    "(plane " ++ U64.show(nd) ++ ")",
    Bool.pick(String, U64.is_eq(side, 3u64),
      "(sketch " ++ U64.show(nd) ++ ")",
      "(face " ++ U64.show(nd) ++ " " ++ Bool.pick(String, String.is_empty(nm), Nat.show(k) ++ Bool.pick(String, U64.is_eq(side, 0u64), " top", " bottom"), nm) ++ ")"))

def seal_go(sealed: Bool, +rb: Body, +fx: Fx, +kind: U64, +b: Body, +s: Sel, +rs: List<&2, F.Region>, +e: X.Env,
    +nd: U64, +base: U64) -> NR:
  match sealed:
    case False{}: NR_ok{rb, fx}
    case True{}:
      Sel{snd, sk, +side, +nm} = s
      bad(kind_what(kind), "node " ++ U64.show(nd), "feature-sealed-cavity: the cut from " ++ sel_s(s) ++
        " does not open on that face and would leave a closed void",
        "start the cut on the face it opens through:" ++ faces_for(b, sel_fr_go(Bool.not(String.is_empty(nm)), b, nm, side), rs, e, base))

def feat_seal(r: NR, +kind: U64, +b: Body, +s: Sel, +rs: List<&2, F.Region>, +e: X.Env, +nd: U64, +base: U64) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+rb, fx}:
      seal_go(Bool.and(Bool.not(U64.is_eq(kind, 0u64)), Nat.is_lt(n_cav(bd_brep(b)), n_cav(bd_brep(rb)))), rb, fx, kind, b, s, rs, e, nd, base)

def op_feat(+kind: U64, +b: Body, +s: Sel, +rs: List<&2, F.Region>, +amt: X.Xp, +thru: Bool, +e: X.Env, +nd: U64, +base: U64) -> NR:
  feat_seal(op_feat_sel(Bool.not(String.is_empty(sel_nm(s))), kind, b, s, rs, amt, thru, e, nd, base), kind, b, s, rs, e, nd, base)

def fn_w(f: BD.Fn) -> List<&2, U64>:
  BD.Fn{nd, k, role, i, j} = f
  [nd, U64.from_nat(k), role, U64.from_nat(i), U64.from_nat(j)]

def lp_at(ls: List<&2, Ty.Loop>, +i: Nat) -> Ty.Loop:
  match ls:
    case []: Ty.Lp{0u64, [], Ty.LK_outer{}}
    case l <> t:
      match i:
        case 0n: l
        case 1n+j: lp_at(t, j)

def lps_nce(ls: List<&2, Ty.HLoop>, +b: Ty.Brep) -> Nat:
  match ls:
    case []: 0n
    case h <> t:
      Ty.HL{idx, gen} = h
      Nat.add(List.length(&2, Ty.HCoedge, Ty.lp_ces(lp_at(Ty.brep_lps(b), idx))), lps_nce(t, b))

def fa_sig(+b: Ty.Brep, f: Ty.Face) -> List<&2, Nat>:
  Ty.Fa{g, s, +ls, same, slv, sla} = f
  [List.length(&2, Ty.HLoop, ls), lps_nce(ls, b)]

def ns_of(fns: List<&2, BD.Fn>, fas: List<&2, Ty.Face>, +b: Ty.Brep) -> List<&2, NS>:
  match fns:
    case []: []
    case f <> t:
      match fas:
        case []: []
        case +a <> u:
          +s = fa_sig(b, a)
          NS{fn_w(f), nth_n(s, 0n), nth_n(s, 1n)} <> ns_of(t, u, b)

def kcmp_zz(a: List<&2, U64>, b: List<&2, U64>, zz: B.Sgn) -> B.Sgn:
  match a b:
    case Nil{} Nil{}: zz
    case Nil{} _:
      match zz:
        case B.Sn{}: B.Sn{}
        case B.Sp{}: B.Sp{}
        case B.Su{}: B.Su{}
        case B.Sz{}: B.Sn{}
    case _ Nil{}:
      match zz:
        case B.Sn{}: B.Sn{}
        case B.Sp{}: B.Sp{}
        case B.Su{}: B.Su{}
        case B.Sz{}: B.Sp{}
    case Con{+x, xt} Con{+y, yt}:
      match zz:
        case B.Sn{}: B.Sn{}
        case B.Sp{}: B.Sp{}
        case B.Su{}: B.Su{}
        case B.Sz{}: kcmp_zz(xt, yt, B.sgn_pick(U64.is_lt(x, y), U64.is_lt(y, x)))

def kcmp(a: List<&2, U64>, b: List<&2, U64>) -> B.Sgn:
  kcmp_zz(a, b, B.Sz{})

def ns_k(x: NS) -> List<&2, U64>:
  NS{k, lp, ce} = x
  k

def ns_lp(x: NS) -> Nat:
  NS{k, lp, ce} = x
  lp

def ns_ce(x: NS) -> Nat:
  NS{k, lp, ce} = x
  ce

def ns_cmp(a: NS, b: NS) -> B.Sgn:
  kcmp(ns_k(a), ns_k(b))

def so_ns(s: B.So<&2, NS>) -> List<&2, NS>:
  B.So{ok, xs} = s
  xs

def ns_sort(+xs: List<&2, NS>) -> List<&2, NS>:
  so_ns(B.msort(~NS, ~ns_cmp, xs))

def diff_go(n: Nat, rs: List<&2, NS>, bs: List<&2, NS>, +fc: Nat, +fm: Nat) -> List<&2, Nat>:
  match n:
    case 0n: [fc, fm]
    case 1n+(+m):
      match rs:
        case []: [fc, fm]
        case +r <> +rt:
          match bs:
            case []: diff_go(m, rt, [], Nat.add(fc, 1n), fm)
            case +b <> +bt:
              +c = kcmp(ns_k(r), ns_k(b))
              +lt = F.sgn_neg(c)
              +gt = F.sgn_pos(c)
              +chg = Bool.or(Bool.not(Nat.is_eq(ns_lp(r), ns_lp(b))), Bool.not(Nat.is_eq(ns_ce(r), ns_ce(b))))
              diff_go(m, Bool.pick(List<&2, NS>, gt, r <> rt, rt), Bool.pick(List<&2, NS>, lt, b <> bt, bt),
                Bool.pick(Nat, lt, Nat.add(fc, 1n), fc),
                Bool.pick(Nat, Bool.and(Bool.not(lt), Bool.and(Bool.not(gt), chg)), Nat.add(fm, 1n), fm))

def fn_twin(+a: BD.Fn, +b: BD.Fn) -> Bool:
  BD.Fn{+n, +k, +r, +i, +j} = a
  BD.Fn{+m, +l, +q, +x, +y} = b
  Bool.and(Bool.and(U64.is_eq(n, m), Nat.is_eq(k, l)), Bool.and(U64.is_eq(r, q), Bool.and(Nat.is_eq(i, x), Nat.is_eq(j, y))))

def fn_among(fs: List<&2, BD.Fn>, +f: BD.Fn, +hit: Bool) -> Bool:
  match fs:
    case []: hit
    case +h <> +t: fn_among(t, f, Bool.or(hit, fn_twin(h, f)))

def fns_within(fs: List<&2, BD.Fn>, +all: List<&2, BD.Fn>, +ok: Bool) -> Bool:
  match fs:
    case []: ok
    case +h <> +t: fns_within(t, all, Bool.and(ok, fn_among(all, h, False{})))

def fns_moot(same: Bool, +fs: List<&2, BD.Fn>, +all: List<&2, BD.Fn>) -> Bool:
  match same:
    case False{}: False{}
    case True{}: fns_within(fs, all, True{})

def mat_moot(m: Mat, +fs: List<&2, BD.Fn>, +all: List<&2, BD.Fn>) -> Bool:
  match m:
    case M_add{}: fns_moot(Nat.is_eq(List.length(&2, BD.Fn, fs), List.length(&2, BD.Fn, all)), fs, all)
    case M_remove{}: fns_moot(Nat.is_eq(List.length(&2, BD.Fn, fs), List.length(&2, BD.Fn, all)), fs, all)
    case _: False{}

def mat_met(moot: Bool, +m: Mat, +c: Body, +b: Body) -> Mat:
  match moot:
    case False{}: m
    case True{}:
      +x = ms_vol(ms_div(bd_brep(c)))
      +y = ms_vol(ms_div(bd_brep(b)))
      Bool.pick(Mat, Bool.and(F64.is_le(I.i_lo(x), I.i_hi(y)), F64.is_le(I.i_lo(y), I.i_hi(x))), M_same{}, m)

def met_fx(f: Fx, +c: Body, +b: Body) -> NR:
  Fx{+m, +fc, +fm, +sh, +ho} = f
  NR_ok{c, Fx{mat_met(mat_moot(m, bd_fns(c), bd_fns(b)), m, c, b), fc, fm, sh, ho}}

def bool_met(r: NR, +b: Body) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+c, +fx}: met_fx(fx, c, b)

def body_ns(+b: Body) -> List<&2, NS>:
  +br = bd_brep(b)
  ns_sort(ns_of(bd_fns(b), Ty.brep_fas(br), br))

def mat_eq(+r: I.I, +b: I.I) -> Bool:
  Bool.and(F64.is_eq(I.i_lo(r), I.i_lo(b)), F64.is_eq(I.i_hi(r), I.i_hi(b)))

def mat_go(eq: Bool, +r: I.I, +b: I.I) -> Mat:
  match eq:
    case True{}: M_same{}
    case False{}: Bool.pick(Mat, F64.is_lt(I.i_hi(b), I.i_lo(r)), M_add{}, Bool.pick(Mat, F64.is_lt(I.i_hi(r), I.i_lo(b)), M_remove{}, M_unknown{}))

def mat_cmp(+r: I.I, +b: I.I) -> Mat:
  mat_go(mat_eq(r, b), r, b)

def fx_diff(hasb: Bool, +b: Body, +r: Body, +rm: Ms) -> Fx:
  match hasb:
    case False{}: Fx{M_create{}, List.length(&2, NS, body_ns(r)), 0n, ms_ns(rm), ms_genus(rm)}
    case True{}:
      +rn = body_ns(r)
      +bn = body_ns(b)
      +d = diff_go(Nat.add(List.length(&2, NS, rn), List.length(&2, NS, bn)), rn, bn, 0n, 0n)
      Fx{mat_cmp(ms_vol(rm), ms_vol(body_ms(b))), nth_n(d, 0n), nth_n(d, 1n), ms_ns(rm), ms_genus(rm)}

def fx_move(isMove: Bool, +hasb: Bool, +b: Body, +r: Body, +rm: Ms) -> Fx:
  match isMove:
    case True{}: Fx{Bool.pick(Mat, hasb, M_same{}, M_create{}), 0n, 0n, ms_ns(rm), ms_genus(rm)}
    case False{}: fx_diff(hasb, b, r, rm)

def fx_of(o: Op, +hasb: Bool, +b: Body, +r: Body) -> Fx:
  match o:
    case O_plane{kind, base, f, ax, xs}: Fx{M_same{}, 0n, 0n, 0n, 0n}
    case O_prism_on{f, rs, z0, z1}: fx_diff(False{}, b, r, body_ms(r))
    case O_sketch{hh, host, sk}: Fx{M_same{}, 0n, 0n, 0n, 0n}
    case O_prism_sk{sk, z0, z1}: fx_diff(False{}, b, r, body_ms(r))
    case O_rev_sk{sk, deg}: fx_diff(False{}, b, r, body_ms(r))
    case O_loft_sk{sk, to}: fx_diff(False{}, b, r, body_ms(r))
    case O_sw_sk{sk, to, rs}: fx_diff(False{}, b, r, body_ms(r))
    case O_move{base, tx, ty, tz, q}: fx_move(True{}, hasb, b, r, body_ms(r))
    case O_rot{base, ax, deg}: fx_move(True{}, hasb, b, r, body_ms(r))
    case O_supp{base, txt}: fx_move(True{}, hasb, b, r, body_ms(r))
    case O_mirror{base, ax, f}: fx_move(True{}, hasb, b, r, body_ms(r))
    case _: fx_diff(hasb, b, r, body_ms(r))

def mat_tag(m: Mat) -> U64:
  match m:
    case M_create{}: 0u64
    case M_add{}: 1u64
    case M_remove{}: 2u64
    case M_same{}: 3u64
    case M_unknown{}: 4u64

def mat_show(m: Mat) -> String:
  match m:
    case M_create{}: "create"
    case M_add{}: "add"
    case M_remove{}: "remove"
    case M_same{}: "same"
    case M_unknown{}: "uncertain"

def cnt_ok(c: Cnt, +n: Nat) -> Bool:
  match c:
    case C_any{}: True{}
    case C_eq{m}: Nat.is_eq(m, n)

def fx_show(f: Fx) -> String:
  Fx{mat, fc, fm, sh, ho} = f
  "material=" ++ mat_show(mat) ++ " faces_created=" ++ Nat.show(fc) ++ " faces_modified=" ++ Nat.show(fm) ++
    " solids=" ++ Nat.show(sh) ++ " through_holes=" ++ Nat.show(ho)

def cnt_show(c: Cnt) -> String:
  match c:
    case C_any{}: "any"
    case C_eq{n}: Nat.show(n)

def it_show(i: It) -> String:
  It{mat, fc, fm, sh, ho} = i
  "material=" ++ mat_show(mat) ++ " faces_created=" ++ cnt_show(fc) ++ " faces_modified=" ++ cnt_show(fm) ++
    " solids=" ++ cnt_show(sh) ++ " through_holes=" ++ cnt_show(ho)

def it_ok(i: It, f: Fx) -> Bool:
  It{im, ifc, ifm, ish, iho} = i
  Fx{m, fc, fm, sh, ho} = f
  Bool.and(U64.is_eq(mat_tag(im), mat_tag(m)), Bool.and(cnt_ok(ifc, fc), Bool.and(cnt_ok(ifm, fm),
    Bool.and(cnt_ok(ish, sh), cnt_ok(iho, ho)))))

def gate_go(ok: Bool, +r: Body, +f: Fx, +it: It, +nd: U64) -> NR:
  match ok:
    case True{}: NR_ok{r, f}
    case False{}:
      bad("intent", "node " ++ U64.show(nd), "declared " ++ it_show(it) ++ " but measured " ++ fx_show(f),
        "fix the operation or declare the effect it has")

def fx_or(isb: Bool, +f0: Fx, +o: Op, +hasb: Bool, +b: Body, +rb: Body) -> Fx:
  match isb:
    case True{}: f0
    case False{}: fx_of(o, hasb, b, rb)

def publish(r: NR, +o: Op, +hasb: Bool, +b: Body, +it: It, +nd: U64) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+rb, f0}:
      +f = fx_or(op_is_bool(o), f0, o, hasb, b, rb)
      gate_go(it_ok(it, f), rb, f, it, nd)

def cnt_w(c: Cnt) -> U64:
  match c:
    case C_any{}: 18446744073709551615u64
    case C_eq{n}: U64.from_nat(n)

def it_w(i: It) -> List<&2, U64>:
  It{mat, fc, fm, sh, ho} = i
  [mat_tag(mat), cnt_w(fc), cnt_w(fm), cnt_w(sh), cnt_w(ho)]

def dm_pt(+nom: F64, +lo: F64, +hi: F64) -> F64:
  Bool.pick(F64, Bool.and(F64.is_le(lo, nom), F64.is_le(nom, hi)), nom, F64.mul(0.5f64, F64.add(lo, hi)))

def pm_pt(+cls: String, +nom: F64, +lo: F64, +hi: F64) -> F64:
  Bool.pick(F64, String.is_empty(cls), nom, dm_pt(nom, lo, hi))

def pvs_of(ps: List<&2, Param>) -> List<&2, X.PV>:
  match ps:
    case []: []
    case p <> t:
      Pm{id, name, dim, +cls} = p
      Dm{+nom, +lo, +hi} = dim
      X.PV{id, pm_pt(cls, nom, lo, hi)} <> pvs_of(t)

def ce_id(c: CE) -> U64:
  CE{id, key, r} = c
  id

def ce_key(c: CE) -> List<&2, U64>:
  CE{id, key, r} = c
  key

def ce_r(c: CE) -> NR:
  CE{id, key, r} = c
  r

def keq_zz(a: List<&2, U64>, b: List<&2, U64>, zz: Bool) -> Bool:
  match a b:
    case Nil{} Nil{}: zz
    case Con{x, xt} Con{y, yt}:
      match zz:
        case False{}: False{}
        case True{}: keq_zz(xt, yt, U64.is_eq(x, y))
    case _ _: False{}

def keq(a: List<&2, U64>, b: List<&2, U64>) -> Bool:
  keq_zz(a, b, True{})

def ce_find_miss(done: Bool, +acc: CE, +id: U64) -> CE:
  match done:
    case True{}: acc
    case False{}: CE{0u64, [], bad("node", "id " ++ U64.show(id), "missing-input-node: no node with this id in the design", "reference a node id that the design defines")}

def ce_find_zz(cs: List<&2, CE>, done: Bool, +acc: CE, +id: U64) -> CE:
  match cs:
    case []: ce_find_miss(done, acc, id)
    case +c <> t:
      match done:
        case True{}: acc
        case False{}:
          +hit = U64.is_eq(ce_id(c), id)
          ce_find_zz(t, hit, Bool.pick(CE, hit, c, acc), id)

def ce_find(cs: List<&2, CE>, +id: U64) -> CE:
  ce_find_zz(cs, False{}, CE{0u64, [], NR_err{T.F_invalid{}, Dg{"", "", "", ""}}}, id)

def ce_has_zz(cs: List<&2, CE>, zz: Bool, +id: U64) -> Bool:
  match cs:
    case []: zz
    case c <> t:
      match zz:
        case True{}: True{}
        case False{}: ce_has_zz(t, U64.is_eq(ce_id(c), id), id)

def ce_has(cs: List<&2, CE>, +id: U64) -> Bool:
  ce_has_zz(cs, False{}, id)

def nr_ok(r: NR) -> Bool:
  match r:
    case NR_ok{b, f}: True{}
    case NR_err{k, d}: False{}

def nr_body(r: NR) -> Body:
  match r:
    case NR_ok{b, f}: b
    case NR_err{k, d}: Bd{[], Ty.brep_empty(), [], pl_id(), [], xb_id()}

def nd_id(n: Node) -> U64:
  Nd{id, op, it} = n
  id

def pm_id(p: Param) -> U64:
  Pm{id, name, dim, cls} = p
  id

def nd_ids(ns: List<&2, Node>) -> List<&2, U64>:
  match ns:
    case []: []
    case n <> t: nd_id(n) <> nd_ids(t)

def pm_ids(ps: List<&2, Param>) -> List<&2, U64>:
  match ps:
    case []: []
    case p <> t: pm_id(p) <> pm_ids(t)

def u_cmp_go(+a: U64, +b: U64) -> B.Sgn:
  B.sgn_pick(U64.is_lt(a, b), U64.is_lt(b, a))

def u_cmp(a: U64, b: U64) -> B.Sgn:
  u_cmp_go(a, b)

def so_u(s: B.So<&2, U64>) -> List<&2, U64>:
  B.So{ok, xs} = s
  xs

def u_dup_zz(xs: List<&2, U64>, zz: Bool, +prev: U64, +first: Bool) -> Bool:
  match xs:
    case []: zz
    case +h <> t:
      match zz:
        case True{}: True{}
        case False{}: u_dup_zz(t, Bool.and(Bool.not(first), U64.is_eq(h, prev)), h, False{})

def u_dup(xs: List<&2, U64>, +prev: U64, +first: Bool) -> Bool:
  u_dup_zz(xs, False{}, prev, first)

def ids_dup(+xs: List<&2, U64>) -> Bool:
  u_dup(so_u(B.msort(~U64, ~u_cmp, xs)), 0u64, True{})

def n2f(+n: Nat) -> F64:
  U64.to_f64(U64.from_nat(n))

def fpos(+v: F64) -> Bool:
  Bool.and(T.is_finite(v), F64.is_lt(0.0f64, v))

def eq0(+v: F64) -> Bool:
  F64.is_eq(v, 0.0f64)

def why_unsup(+y: String) -> Bool:
  Bool.or(String.eq(y, "guide-not-admitted"), Bool.or(String.eq(y, "twist-not-admitted"),
    Bool.or(String.eq(y, "sweep-angle-not-certified"), Bool.or(String.eq(y, "continuity-not-met"),
      Bool.or(String.eq(y, "chamfer-base-not-admitted"), Bool.or(String.eq(y, "fillet-base-not-admitted"),
        Bool.or(String.eq(y, "fillet-edge-not-admitted"), Bool.or(String.eq(y, "draft-base-not-admitted"),
          Bool.or(String.eq(y, "offset-base-not-admitted"), Bool.or(String.eq(y, "shell-base-not-admitted"),
            Bool.or(String.eq(y, "pattern-copies-overlap"), Bool.or(String.eq(y, "pattern-angle-not-certified"),
              Bool.or(String.eq(y, "pattern-count-not-admitted"), Bool.or(String.eq(y, "bend-angle-not-certified"),
                Bool.or(String.eq(y, "bend-edge-not-admitted"), Bool.or(String.eq(y, "bend-radius-too-tight"),
  Bool.or(String.eq(y, "loft-open-not-planar"), Bool.or(String.eq(y, "sweep-profile-not-admitted"),
    Bool.or(String.eq(y, "thicken-curvature-not-certified"), Bool.or(String.eq(y, "naca-digits-not-admitted"),
      Bool.or(String.eq(y, "naca-points-not-admitted"), Bool.or(String.eq(y, "blade-sections-not-admitted"),
        String.eq(y, "taper-not-admitted")))))))))))))))))))))))

def why_k(u: Bool, +c: Bool) -> T.FailKind:
  match u:
    case True{}: T.F_unsupported{}
    case False{}:
      match c:
        case True{}: T.F_uncertain{}
        case False{}: T.F_invalid{}

def why_nr(+what: String, +nd: U64, +y: String) -> NR:
  nr_err(why_k(why_unsup(y), String.eq(y, "loft-not-certified")), what, "node " ++ U64.show(nd), y, "stay inside the admitted feature")

def unc_nr(+what: String, +nd: U64, +y: String) -> NR:
  nr_err(T.F_uncertain{}, what, "node " ++ U64.show(nd), y, "report this design")

def nd_op_zz(ns: List<&2, Node>, done: Bool, +acc: Op, +id: U64) -> Op:
  match ns:
    case []: acc
    case Nd{nid, op, it} <> t:
      match done:
        case True{}: acc
        case False{}:
          +hit = U64.is_eq(nid, id)
          nd_op_zz(t, hit, Bool.pick(Op, hit, op, acc), id)

def nd_op(ns: List<&2, Node>, +id: U64) -> Op:
  nd_op_zz(ns, False{}, O_unk{"missing"}, id)

def base_kind(o: Op) -> U64:
  match o:
    case O_box{x, y, z}: 1u64
    case O_cyl{r, h}: 2u64
    case _: 0u64

def ms_formula(+vol: F64, +br: Ty.Brep) -> Ms:
  +bb0 = br_bb(br)
  +lin = F64.mul(bb_m(bb0), 1.7763568394002505e-15f64)
  +bm = bb_m(bb0)
  ms_mk(Acc{I.ipt(vol), I.ipt(F64.mul(24.0f64, F64.mul(bm, bm))), I.ipt(F64.mul(8.0f64, bm))}, bb_wid(bb0, lin), lin, br)

def ms_set_vol(+m: Ms, +v: F64) -> Ms:
  Ms{vol, +area, x0, x1, y0, y1, z0, z1, nv, ne, nf, ns, genus, +lin} = m
  Ms{I.iwiden(I.ipt(v), F64.mul(I.i_hi(area), lin)), area, x0, x1, y0, y1, z0, z1, nv, ne, nf, ns, genus, lin}

def ms_put_vol(+m: Ms, +v: I.I) -> Ms:
  Ms{vol, area, x0, x1, y0, y1, z0, z1, nv, ne, nf, ns, genus, lin} = m
  Ms{v, area, x0, x1, y0, y1, z0, z1, nv, ne, nf, ns, genus, lin}

def ms_put_va(+m: Ms, +v: I.I, +a: I.I) -> Ms:
  Ms{vol, area, x0, x1, y0, y1, z0, z1, nv, ne, nf, ns, genus, lin} = m
  Ms{v, a, x0, x1, y0, y1, z0, z1, nv, ne, nf, ns, genus, lin}

def ms_true(+m: Ms, +br: Ty.Brep) -> Ms:
  ms_put_va(m, ms_vol(m), ms_area(ms_div(br)))

def dels_why(fs: List<&2, BD.Fn>, +w: U64) -> List<&2, B8.Del>:
  match fs:
    case []: []
    case f <> t: B8.Del{f, w} <> dels_why(t, w)

def nr_rv(clear: Bool, +rv: List<&2, F.Lp>) -> List<&2, F.Lp>:
  match clear:
    case True{}: []
    case False{}: rv

def nr_take_ok(+b: Body, +fx: Fx, +vol: F64, +pr: String, +dl: List<&2, B8.Del>, +bo: Bool, +clear: Bool) -> NR:
  NR_ok{Bd{[], bd_brep(b), bd_fns(b), bd_pl(b), nr_rv(clear, bd_rv(b)), Xb{[ms_set_vol(body_ms(b), vol)], xb_nc(bd_xb(b)), bo, pr, dl, [], []}}, fx}

def nr_take(r: NR, +vol: F64, +pr: String, +dl: List<&2, B8.Del>, +bo: Bool, +clear: Bool) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+b, fx}: nr_take_ok(b, fx, vol, pr, dl, bo, clear)

def nr_pr_ok(+b: Body, +fx: Fx, +pr: String) -> NR:
  NR_ok{Bd{bd_cells(b), bd_brep(b), bd_fns(b), bd_pl(b), bd_rv(b), Xb{xb_mx(bd_xb(b)), xb_nc(bd_xb(b)), xb_bo(bd_xb(b)), pr, xb_dl(bd_xb(b)), [], []}}, fx}

def nr_pr(r: NR, +pr: String) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+b, fx}: nr_pr_ok(b, fx, pr)

def nr_ident(+b: Body, +pr: String) -> NR:
  NR_ok{Bd{[], bd_brep(b), bd_fns(b), bd_pl(b), [], Xb{[body_ms(b)], xb_nc(bd_xb(b)), False{}, pr, [], [], []}},
    Fx{M_same{}, 0n, 0n, 0n, 0n}}

def nr_rewhy_ok(+b: Body, +fx: Fx, +w: U64) -> NR:
  NR_ok{Bd{bd_cells(b), bd_brep(b), bd_fns(b), bd_pl(b), bd_rv(b), Xb{xb_mx(bd_xb(b)), xb_nc(bd_xb(b)), xb_bo(bd_xb(b)), xb_pr(bd_xb(b)), dels_why(bd_fns(b), w), [], []}}, fx}

def nr_rewhy(r: NR, +w: U64) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+b, fx}: nr_rewhy_ok(b, fx, w)

def mesh_nr(r: NR, +vol: F64, +dl: List<&2, B8.Del>, +pr: String) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+b, fx}:
      NR_ok{Bd{[], bd_brep(b), bd_fns(b), pl_id(), [], Xb{[ms_true(ms_formula(vol, bd_brep(b)), bd_brep(b))], 0n, False{}, pr, dl, [], []}}, fx}

def mesh_go(bt: BD.Bt, +vol: F64, +what: String, +dl: List<&2, B8.Del>, +pr: String) -> NR:
  mesh_nr(bt_check(bt, [], pl_id(), what, []), vol, dl, pr)

def mesh_go_open(bt: BD.Bt, +what: String) -> NR:
  mesh_nr(bt_check_open(bt, [], pl_id(), what, []), 0.0f64, [], "open-shell-1")

def sw_pe_go(z: Bool, +e: F.Er, +nd: U64) -> NR:
  match z:
    case True{}: why_nr("sweep", nd, "degenerate-feature")
    case False{}: pe_nr(e, "sweep profile")

def sw_pe(e: F.Er, +nd: U64) -> NR:
  F.Er{+code, lp, sg} = e
  sw_pe_go(U64.is_eq(code, 7u64), F.Er{code, lp, sg}, nd)

def sw_lp(c: F.CK, +z: X.Xp, +rs: List<&2, F.Region>, +g: U64, +e: X.Env, +nd: U64) -> NR:
  match c:
    case F.CK_err{e}: sw_pe(e, nd)
    case F.CK_ok{ls, ps}: nr_pr(op_prism(rs, xk(0.0f64), z, e, nd), F9.guide_pr(g))

def sw_lt(ok: Bool, +z: X.Xp, +rs: List<&2, F.Region>, +g: U64, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case False{}: why_nr("sweep", nd, "twist-not-admitted")
    case True{}: sw_lp(F.prof_check(rs, e), z, rs, g, e, nd)

def sw_lg(ok: Bool, +z: X.Xp, +rs: List<&2, F.Region>, +g: U64, +tw: U64, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case False{}: why_nr("sweep", nd, "guide-not-admitted")
    case True{}: sw_lt(String.eq(F9.why_twist(tw), ""), z, rs, g, e, nd)

def sw_lz(ok: Bool, +z: X.Xp, +rs: List<&2, F.Region>, +g: U64, +gd: U64, +tw: U64, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case False{}: why_nr("sweep", nd, "degenerate-feature")
    case True{}: sw_lg(String.eq(F9.why_guide(0u64, g, gd, 0u64), ""), z, rs, g, tw, e, nd)

def op_sw_line(+z: X.Xp, +rs: List<&2, F.Region>, +g: U64, +gd: U64, +tw: U64, +e: X.Env, +nd: U64) -> NR:
  sw_lz(fpos(X.xp_ev(z, e)), z, rs, g, gd, tw, e, nd)

def lps_area(ls: List<&2, F.Lp>) -> I.I:
  match ls:
    case []: I.ipt(0.0f64)
    case l <> t: I.iadd(lp_area(l), lps_area(t))

def turn_ms(+full: Ms, +pp: List<&2, F.Lp>, +deg: F64, +br: Ty.Brep) -> Ms:
  +k = I.idiv(I.ipt(deg), I.ipt(360.0f64))
  +bb0 = br_bb(br)
  +lin = F64.mul(bb_m(bb0), 1.7763568394002505e-15f64)
  ms_mk(Acc{I.imul(ms_vol(full), k), I.iadd(I.imul(ms_area(full), k), I.iscale(lps_area(pp), 2.0f64)), I.ipt(F64.mul(4.0f64, F64.mul(bb_m(bb0), 100.0f64)))}, bb_wid(bb0, lin), lin, br)

def turn_pub(r: NR, +pp: List<&2, F.Lp>, +deg: F64, +g: U64) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+b, fx}:
      NR_ok{Bd{[], bd_brep(b), bd_fns(b), pl_id(), [], Xb{[turn_ms(rev_ms(pp, bd_brep(b), pl_id()), pp, deg, bd_brep(b))], 0n, False{}, F9.guide_pr(g), [], [], []}}, fx}

def turn_rr(r: RV.RR, +pp: List<&2, F.Lp>, +deg: F64, +g: U64) -> NR:
  RV.RR{+code, lp, b} = r
  match code:
    case 0u64: turn_pub(bt_check(b, [], pl_id(), "sweep", []), pp, deg, g)
    case _: pe_nr(F.Er{code, lp, 0n}, "sweep profile")

def sw_full(full: Bool, +pp: List<&2, F.Lp>, +ps: List<&2, Nat>, +hs: List<&2, Bool>, +deg: F64, +g: U64, +nd: U64) -> NR:
  match full:
    case True{}: nr_pr(rev_go(F.Er{0u64, 0n, 0n}, pp, ps, hs, nd), F9.guide_pr(g))
    case False{}: turn_rr(OW.turn(pp, ps, hs, deg, nd), pp, deg, g)

def sw_ax_go(ok: Bool, +e: F.Er, +pp: List<&2, F.Lp>, +ps: List<&2, Nat>, +hs: List<&2, Bool>, +deg: F64, +g: U64, +nd: U64) -> NR:
  match ok:
    case False{}: pe_nr(e, "sweep profile")
    case True{}: sw_full(F64.is_eq(deg, 360.0f64), pp, ps, hs, deg, g, nd)

def sw_ax(e: F.Er, +pp: List<&2, F.Lp>, +ps: List<&2, Nat>, +hs: List<&2, Bool>, +deg: F64, +g: U64, +nd: U64) -> NR:
  F.Er{+code, lp, sg} = e
  sw_ax_go(U64.is_eq(code, 0u64), F.Er{code, lp, sg}, pp, ps, hs, deg, g, nd)

def sw_ap(c: F.CK, +deg: F64, +rs: List<&2, F.Region>, +g: U64, +nd: U64) -> NR:
  match c:
    case F.CK_err{e}: sw_pe(e, nd)
    case F.CK_ok{ls, ps}:
      +hs = rls_holes(F.rg_rls(rs, 0n, F.K_free{}))
      +pp = RV.lps_prep(ls, hs)
      sw_ax(RV.ax_codes(pp, hs, 0n), pp, ps, hs, deg, g, nd)

def sw_at(ok: Bool, +deg: F64, +rs: List<&2, F.Region>, +g: U64, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case False{}: why_nr("sweep", nd, "twist-not-admitted")
    case True{}: sw_ap(F.prof_check(rs, e), deg, rs, g, nd)

def sw_ag(ok: Bool, +deg: F64, +rs: List<&2, F.Region>, +g: U64, +tw: U64, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case False{}: why_nr("sweep", nd, "guide-not-admitted")
    case True{}: sw_at(String.eq(F9.why_twist(tw), ""), deg, rs, g, e, nd)

def sw_aa(ok: Bool, +deg: U64, +rs: List<&2, F.Region>, +g: U64, +gd: U64, +tw: U64, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case False{}: why_nr("sweep", nd, "sweep-angle-not-certified")
    case True{}: sw_ag(String.eq(F9.why_guide(1u64, g, gd, deg), ""), U64.to_f64(deg), rs, g, tw, e, nd)

def psw_ms(+pr: PW.PR, +l: F.Lp, +br: Ty.Brep) -> Ms:
  +a = lp_area(l)
  +m1 = rlps([l], False{})
  +tp = I.iscale(I.pi_i(), 2.0f64)
  +run = I.iwiden(I.ipt(PW.pr_run(pr)), F64.mul(PW.pr_run(pr), 8.881784197001252e-16f64))
  +tl = PW.pr_tl(pr)
  +vol = I.iadd(I.imul(a, I.iadd(run, tl)), I.imul(tp, m1))
  +p = lp_len(l)
  +area = I.iadd(I.imul(p, I.iadd(run, tl)), I.imul(tp, rlps([l], True{})))
  +bb0 = br_bb(br)
  +lin = F64.mul(bb_m(bb0), 1.7763568394002505e-15f64)
  ms_mk(Acc{vol, area, I.ipt(F64.mul(4.0f64, F64.mul(bb_m(bb0), 100.0f64)))}, bb_wid(bb0, lin), lin, br)

def psw_pub(r: NR, +pr: PW.PR, +l: F.Lp) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+b, fx}: NR_ok{Bd{[], bd_brep(b), bd_fns(b), pl_id(), [], Xb{[psw_ms(pr, l, bd_brep(b))], 0n, False{}, "path-sweep", [], [], []}}, fx}

def psw_wpub(r: NR) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+b, fx}: NR_ok{Bd{[], bd_brep(b), bd_fns(b), pl_id(), [], Xb{[ms_div(bd_brep(b))], 0n, False{}, "wall-sweep", [], [], []}}, fx}

def psw_out(wall: Bool, +r: NR, +pr: PW.PR, +l: F.Lp) -> NR:
  match wall:
    case True{}: psw_wpub(r)
    case False{}: psw_pub(r, pr, l)

def psw_rr(r: RV.RR, +pr: PW.PR, +l: F.Lp, +wall: Bool) -> NR:
  RV.RR{+code, lp, b} = r
  match code:
    case 0u64: psw_out(wall, bt_check(b, [], pl_id(), "sweep", []), pr, l)
    case _: pe_nr(F.Er{code, 0n, 0n}, "sweep path")

def lp_one(ls: List<&2, F.Lp>) -> Maybe<&2, F.Lp>:
  match ls:
    case []: None{}
    case +l <> t:
      match t:
        case []: Some{l}
        case _: None{}

def path_free(+ps: List<&2, PW.RP>, +us: List<&2, PW.PP>) -> Bool:
  Bool.or(PW.all_ccw(ps, True{}), OW.is_free(ps, True{}, PW.umin(us, 1.0e300f64), PW.umax(us, F64.neg(1.0e300f64))))

def psw_free(ok: Bool, +pr: PW.PR, +l: F.Lp, +wall: Bool, +nd: U64) -> RV.RR:
  match ok:
    case True{}: PW.sweep(pr, l, wall, nd)
    case False{}: RV.sec_bad(32u64)

def psw_two(a: Maybe<&2, F.Lp>, b: Maybe<&2, F.Lp>, +wall: Bool, +nd: U64) -> NR:
  match a:
    case None{}: pe_nr(F.Er{29u64, 0n, 0n}, "sweep path")
    case Some{+p}:
      match b:
        case None{}: pe_nr(F.Er{29u64, 0n, 0n}, "sweep profile")
        case Some{+q}:
          +pr = PW.path_of(p)
          +l = RV.as_path(q)
          psw_rr(psw_free(path_free(PW.rps_of(RV.lp_sgs(RV.as_path(p))), PW.pps_of(RV.lp_sgs(l))), pr, l, wall, nd), pr, l, wall)

def psw_ck(cp: F.CK, cq: F.CK, +wall: Bool, +nd: U64) -> NR:
  match cp:
    case F.CK_err{e}: pe_nr(e, "sweep path")
    case F.CK_ok{lp, pp}:
      match cq:
        case F.CK_err{e}: sw_pe(e, nd)
        case F.CK_ok{lq, pq}: psw_two(lp_one(lp), lp_one(lq), wall, nd)

def op_sw_path(+rs: List<&2, F.Region>, +wall: Bool, +e: X.Env, +nd: U64) -> NR:
  match rs:
    case []: why_nr("sweep", nd, "degenerate-feature")
    case +p <> +t: psw_ck(F.prof_check([p], e), F.prof_check(t, e), wall, nd)

def op_sw_arc(+deg: U64, +rs: List<&2, F.Region>, +g: U64, +gd: U64, +tw: U64, +e: X.Env, +nd: U64) -> NR:
  sw_aa(String.eq(F9.why_sw_ang(deg), ""), deg, rs, g, gd, tw, e, nd)

def rg_out(r: F.Region) -> F.Loop:
  F.Rg{o, hs} = r
  o

def rg_has_h(r: F.Region) -> Bool:
  F.Rg{o, hs} = r
  Bool.not(Nat.is_eq(List.length(&2, F.Loop, hs), 0n))

def ev_code(ev: F.EV) -> U64:
  match ev:
    case F.EV_ok{ls}: 0u64
    case F.EV_err{e}:
      F.Er{code, lp, sg} = e
      code

def lp0(ls: List<&2, F.Lp>) -> F.Lp:
  match ls:
    case []: F.K_circ{0.0f64, 0.0f64, 1.0f64}
    case h <> t: h

def ev_lp(ev: F.EV) -> F.Lp:
  match ev:
    case F.EV_ok{ls}: lp0(ls)
    case F.EV_err{e}: F.K_circ{0.0f64, 0.0f64, 1.0f64}

def loft_pe(ev: F.EV, +nd: U64) -> NR:
  match ev:
    case F.EV_ok{ls}: why_nr("loft", nd, "loft-topology-mismatch")
    case F.EV_err{e}: pe_nr(e, "loft profile")

def loft_which(bot_ok: Bool, +eb: F.EV, +et: F.EV, +nd: U64) -> NR:
  match bot_ok:
    case True{}: loft_pe(et, nd)
    case False{}: loft_pe(eb, nd)

def loft_kind(k: U64, +why: String, +l: F9.LF, +bot: F.Region, +zv: F64, +e: X.Env, +nd: U64) -> NR:
  match k:
    case 0u64: why_nr("loft", nd, why)
    case 1u64: op_prism([bot], xk(0.0f64), xk(zv), e, nd)
    case 2u64: mesh_go(F9.frust_bt(F9.lf_x0(l), F9.lf_y0(l), F9.lf_x1(l), F9.lf_y1(l), F9.lf_u0(l), F9.lf_v0(l), F9.lf_u1(l), F9.lf_v1(l), zv, nd), F9.vol_frust(zv, F9.lf_x0(l), F9.lf_y0(l), F9.lf_x1(l), F9.lf_y1(l), F9.lf_u0(l), F9.lf_v0(l), F9.lf_u1(l), F9.lf_v1(l)), "loft", [], "")
    case _: unc_nr("loft", nd, "loft-not-certified")

def loft_use(+l: F9.LF, +bot: F.Region, +zv: F64, +e: X.Env, +nd: U64) -> NR:
  loft_kind(F9.lf_kind(l), F9.lf_why(l), l, bot, zv, e, nd)

def loft_err(bad: Bool, +cb: U64, +eb: F.EV, +et: F.EV, +zv: F64, +bot: F.Region, +twist: U64, +cont: U64, +e: X.Env, +nd: U64) -> NR:
  match bad:
    case True{}: loft_which(U64.is_eq(cb, 0u64), eb, et, nd)
    case False{}: loft_use(F9.loft_lf(False{}, ev_lp(eb), ev_lp(et), U64.to_nat(twist), cont, zv), bot, zv, e, nd)

def loft_c7(bad: Bool, +cb: U64, +eb: F.EV, +et: F.EV, +zv: F64, +bot: F.Region, +twist: U64, +cont: U64, +e: X.Env, +nd: U64) -> NR:
  match bad:
    case True{}: why_nr("loft", nd, "degenerate-feature")
    case False{}: loft_err(Bool.or(Bool.not(U64.is_eq(cb, 0u64)), Bool.not(U64.is_eq(ev_code(et), 0u64))), cb, eb, et, zv, bot, twist, cont, e, nd)

def loft_ev2(+cb: U64, +ct: U64, +eb: F.EV, +et: F.EV, +zv: F64, +bot: F.Region, +twist: U64, +cont: U64, +e: X.Env, +nd: U64) -> NR:
  loft_c7(Bool.or(U64.is_eq(cb, 7u64), U64.is_eq(ct, 7u64)), cb, eb, et, zv, bot, twist, cont, e, nd)

def loft_ev(+eb: F.EV, +et: F.EV, +zv: F64, +bot: F.Region, +twist: U64, +cont: U64, +e: X.Env, +nd: U64) -> NR:
  loft_ev2(ev_code(eb), ev_code(et), eb, et, zv, bot, twist, cont, e, nd)

def loft_holes(bad: Bool, +zv: F64, +bot: F.Region, +top: F.Region, +twist: U64, +cont: U64, +e: X.Env, +nd: U64) -> NR:
  match bad:
    case True{}: why_nr("loft", nd, "loft-topology-mismatch")
    case False{}: loft_ev(F.loops_ev([rg_out(bot)], e, 0n), F.loops_ev([rg_out(top)], e, 0n), zv, bot, twist, cont, e, nd)

def loft_z(ok: Bool, +zv: F64, +bot: F.Region, +top: F.Region, +twist: U64, +cont: U64, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case False{}: why_nr("loft", nd, "degenerate-feature")
    case True{}: loft_holes(Bool.or(rg_has_h(bot), rg_has_h(top)), zv, bot, top, twist, cont, e, nd)

def op_loft(+z: X.Xp, +bot: F.Region, +top: F.Region, +twist: U64, +cont: U64, +e: X.Env, +nd: U64) -> NR:
  +zv = X.xp_ev(z, e)
  loft_z(Bool.and(T.is_finite(zv), F64.is_lt(0.0f64, zv)), zv, bot, top, twist, cont, e, nd)

def bd_set_pl(+b: Body, +pl: Pl) -> Body:
  Bd{bd_cells(b), bd_brep(b), bd_fns(b), pl, bd_rv(b), bd_xb(b)}

def nr_set_pl(r: NR, +pl: Pl) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+b, fx}: NR_ok{bd_set_pl(b, pl), fx}

def tilt(+b: Body) -> Bool:
  Bool.not(pl_square(bd_pl(b)))

def own_in(on: Bool, +b: Body) -> Body:
  match on:
    case False{}: b
    case True{}: bd_set_pl(b, pl_id())

def own_out(on: Bool, +r: NR, +b: Body) -> NR:
  match on:
    case False{}: r
    case True{}: nr_set_pl(r, bd_pl(b))

def unwrap_op_go(fuel: Nat, o: Op, +ns: List<&2, Node>) -> Op:
  match fuel:
    case 0n: o
    case 1n+k:
      match o:
        case O_move{base, tx, ty, tz, q}: unwrap_op_go(k, nd_op(ns, base), ns)
        case O_rot{base, ax, deg}: unwrap_op_go(k, nd_op(ns, base), ns)
        case O_supp{base, txt}: unwrap_op_go(k, nd_op(ns, base), ns)
        case _: o

def unwrap_op(+ns: List<&2, Node>, +id: U64) -> Op:
  unwrap_op_go(Nat.add(List.length(&2, Node, ns), 1n), nd_op(ns, id), ns)

def m3_tr_dir(m: V.Mat3, +d: V.Dir) -> V.Dir:
  V.M3{+a, +b, +c, +d0, +e, +f, +g, +h, +i} = m
  +x = V.dr_x(d)
  +y = V.dr_y(d)
  +z = V.dr_z(d)
  V.Dr{F64.add(F64.add(F64.mul(a, x), F64.mul(d0, y)), F64.mul(g, z)),
       F64.add(F64.add(F64.mul(b, x), F64.mul(e, y)), F64.mul(h, z)),
       F64.add(F64.add(F64.mul(c, x), F64.mul(f, y)), F64.mul(i, z))}

def pl_inv_dir(+d: V.Dir, pl: Pl) -> V.Dir:
  Pl{m, tx, ty, tz, mi, ti} = pl
  m3_tr_dir(m, d)

def pl_inv_pt(+p: V.Point, +pl: Pl) -> V.Point:
  +dx = F64.sub(V.pt_x(p), pl_tx(pl))
  +dy = F64.sub(V.pt_y(p), pl_ty(pl))
  +dz = F64.sub(V.pt_z(p), pl_tz(pl))
  +v = pl_inv_dir(V.Dr{dx, dy, dz}, pl)
  pt3(V.dr_x(v), V.dr_y(v), V.dr_z(v))

def pl_origin(+pl: Pl) -> V.Point:
  pt3(pl_tx(pl), pl_ty(pl), pl_tz(pl))

def m3_col2(m: V.Mat3) -> V.Dir:
  V.M3{a, b, c, d0, e, f, g, h, i} = m
  V.Dr{c, f, i}

def pl_z_dir(pl: Pl) -> V.Dir:
  Pl{m, tx, ty, tz, mi, ti} = pl
  m3_col2(m)

type OnePoly is Data:
  OnePoly{ ok: Bool, p: ED.Poly2, lo: F64, hi: F64 }

def one_cell_poly_go(cs: List<&2, BD.Cl>) -> OnePoly:
  match cs:
    case +c <> t:
      match t:
        case []:
          +p = ED.lp_poly2(BD.cl_lp(c))
          +ok = Bool.and(BD.cl_mat(c), ED.poly_ok(p))
          OnePoly{ok, p, BD.cl_lo(c), BD.cl_hi(c)}
        case _: OnePoly{False{}, ED.Poly2{False{}, [], []}, 0.0f64, 0.0f64}
    case []: OnePoly{False{}, ED.Poly2{False{}, [], []}, 0.0f64, 0.0f64}

def one_cell_poly(+b: Body) -> OnePoly:
  Bool.pick(OnePoly, xb_bo(bd_xb(b)), OnePoly{False{}, ED.Poly2{False{}, [], []}, 0.0f64, 0.0f64}, one_cell_poly_go(bd_cells(b)))

def ch_fold(eps: List<&2, ED.EP>, +r: NR, +d: F64, +e: X.Env, +nd: U64) -> NR:
  match eps:
    case []: r
    case +ep <> t:
      match r:
        case NR_err{k, dg}: NR_err{k, dg}
        case NR_ok{+cur, fx}:
          ch_fold(t, op_lchamf(cur, ED.ep_fa(ep), ED.ep_fb(ep), xk(d), e, nd), d, e, nd)

def ch_gen_eps(eps: List<&2, ED.EP>, +d: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match eps:
    case []: why_nr("chamfer", nd, "chamfer-base-not-admitted")
    case +h <> t: ch_fold(h <> t, NR_ok{b, Fx{M_same{}, 0n, 0n, 0n, 0n}}, d, e, nd)

def ch_box_c(bad: Bool, +x: F64, +y: F64, +z: F64, +d: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match bad:
    case True{}: why_nr("chamfer", nd, "chamfer-consumes-face")
    case False{}: nr_set_pl(nr_take(op_prism([F9.chamfer_rg(x, y, d)], xk(0.0f64), xk(z), e, nd), F9.vol_chamfer_box(x, y, z, d), "", dels_why(bd_fns(b), 3u64), False{}, True{}), bd_pl(b))

def ch_box(o: Op, +d: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match o:
    case O_box{x, y, z}:
      +xv = X.xp_ev(x, e)
      +yv = X.xp_ev(y, e)
      +zv = X.xp_ev(z, e)
      ch_box_c(Bool.not(Bool.and(F64.is_lt(F64.mul(2.0f64, d), xv), F64.is_lt(F64.mul(2.0f64, d), yv))), xv, yv, zv, d, b, e, nd)
    case _: why_nr("chamfer", nd, "chamfer-base-not-admitted")

def ch_cyl_c(bad: Bool, +r: F64, +h: F64, +d: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match bad:
    case True{}: why_nr("chamfer", nd, "chamfer-consumes-face")
    case False{}: nr_set_pl(nr_take(op_rev([F9.cyl_chamfer_rg(r, h, d)], e, nd), F9.vol_chamfer_cyl(r, h, d), "", dels_why(bd_fns(b), 3u64), False{}, True{}), bd_pl(b))

def ch_cyl(o: Op, +d: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match o:
    case O_cyl{r, h}:
      +rv = X.xp_ev(r, e)
      +hv = X.xp_ev(h, e)
      ch_cyl_c(Bool.not(Bool.and(F64.is_lt(d, rv), F64.is_lt(F64.mul(2.0f64, d), hv))), rv, hv, d, b, e, nd)
    case _: why_nr("chamfer", nd, "chamfer-base-not-admitted")

def ch_kind(k: U64, +o: Op, +d: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match k:
    case 1u64: ch_box(o, d, b, e, nd)
    case 2u64: ch_cyl(o, d, b, e, nd)
    case _: ch_gen_eps(ED.convex_pairs(bd_brep(b), bd_fns(b)), d, b, e, nd)

def ch_d(bad: Bool, +dv: F64, +o: Op, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match bad:
    case True{}: why_nr("chamfer", nd, "degenerate-feature")
    case False{}: ch_kind(base_kind(o), o, dv, b, e, nd)

def op_chamfer(+base: U64, +d: X.Xp, +b: Body, +e: X.Env, +nd: U64, +ns: List<&2, Node>) -> NR:
  +dv = X.xp_ev(d, e)
  ch_d(Bool.not(fpos(dv)), dv, unwrap_op(ns, base), b, e, nd)

def fi_fold(eps: List<&2, ED.EP>, +r: NR, +rv: F64, +e: X.Env, +nd: U64) -> NR:
  match eps:
    case []: r
    case +ep <> t:
      match r:
        case NR_err{k, dg}: NR_err{k, dg}
        case NR_ok{+cur, fx}:
          fi_fold(t, op_lfillet(cur, ED.ep_fa(ep), ED.ep_fb(ep), xk(rv), xk(rv), e, nd), rv, e, nd)

def fi_gen_eps(eps: List<&2, ED.EP>, +rv: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match eps:
    case []: why_nr("fillet", nd, "fillet-base-not-admitted")
    case +h <> t: fi_fold(h <> t, NR_ok{b, Fx{M_same{}, 0n, 0n, 0n, 0n}}, rv, e, nd)

def fi_box_c(bad: Bool, +x: F64, +y: F64, +z: F64, +r: F64, +b: Body, +nd: U64) -> NR:
  match bad:
    case True{}: why_nr("fillet", nd, "fillet-consumes-face")
    case False{}: nr_set_pl(mesh_go(F9.fillet_bt(x, y, z, r, nd), F9.vol_fillet_box(x, y, z, r), "fillet", dels_why(bd_fns(b), 4u64), ""), bd_pl(b))

def fi_box(o: Op, +r: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match o:
    case O_box{x, y, z}:
      +xv = X.xp_ev(x, e)
      +yv = X.xp_ev(y, e)
      +zv = X.xp_ev(z, e)
      +two = F64.mul(2.0f64, r)
      fi_box_c(Bool.not(Bool.and(F64.is_lt(two, xv), Bool.and(F64.is_lt(two, yv), F64.is_lt(two, zv)))), xv, yv, zv, r, b, nd)
    case _: why_nr("fillet", nd, "fillet-base-not-admitted")

def fi_cyl_c(bad: Bool, +rc: F64, +h: F64, +r: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match bad:
    case True{}: why_nr("fillet", nd, "fillet-consumes-face")
    case False{}: nr_set_pl(nr_take(op_rev([F9.cyl_fillet_rg(rc, h, r)], e, nd), F9.vol_fillet_cyl(rc, h, r), "", dels_why(bd_fns(b), 4u64), False{}, True{}), bd_pl(b))

def fi_cyl(o: Op, +r: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match o:
    case O_cyl{rc0, h0}:
      +rc = X.xp_ev(rc0, e)
      +hv = X.xp_ev(h0, e)
      fi_cyl_c(Bool.not(Bool.and(F64.is_lt(r, rc), F64.is_lt(F64.mul(2.0f64, r), hv))), rc, hv, r, b, e, nd)
    case _: why_nr("fillet", nd, "fillet-base-not-admitted")

def fi_kind(k: U64, +o: Op, +r: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match k:
    case 1u64: fi_box(o, r, b, e, nd)
    case 2u64: fi_cyl(o, r, b, e, nd)
    case _: fi_gen_eps(ED.convex_pairs(bd_brep(b), bd_fns(b)), r, b, e, nd)

def fi_d(bad: Bool, +rv: F64, +o: Op, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match bad:
    case True{}: why_nr("fillet", nd, "degenerate-feature")
    case False{}: fi_kind(base_kind(o), o, rv, b, e, nd)

def op_fillet(+base: U64, +r: X.Xp, +b: Body, +e: X.Env, +nd: U64, +ns: List<&2, Node>) -> NR:
  +rv = X.xp_ev(r, e)
  fi_d(Bool.not(fpos(rv)), rv, unwrap_op(ns, base), b, e, nd)

def larger(+a: F64, +b: F64) -> F64:
  Bool.pick(F64, F64.is_lt(a, b), b, a)

def fe_eq(eq: Bool, +x: F64, +y: F64, +z: F64, +r0: F64, +r1: F64, +n: U64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match eq:
    case True{}: nr_set_pl(nr_take(op_prism([F9.fil_edge_rg(n, x, y, r0)], xk(0.0f64), xk(z), e, nd), F9.vol_fillet_edge(x, y, z, r0, r1), "", dels_why(bd_fns(b), 4u64), False{}, True{}), bd_pl(b))
    case False{}: bt_div_nr(bt_check(SHF.coned(ED.box_var_fillet_bt(x, y, z, n, r0, r1, nd), ED.box_vf_rot(n, x, y, 0.0f64, 0.0f64, 0.0f64), ED.box_vf_rot(n, x, y, 0.0f64, 0.0f64, z), True{}), [], pl_id(), "fillet", []), bd_pl(b), dels_why(bd_fns(b), 4u64))

def fe_cons(bad: Bool, +x: F64, +y: F64, +z: F64, +r0: F64, +r1: F64, +n: U64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match bad:
    case True{}: why_nr("fillet", nd, "fillet-consumes-face")
    case False{}: fe_eq(F64.is_eq(r0, r1), x, y, z, r0, r1, n, b, e, nd)

def fe_box(o: Op, +n: U64, +r0: F64, +r1: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match o:
    case O_box{x, y, z}:
      +xv = X.xp_ev(x, e)
      +yv = X.xp_ev(y, e)
      +zv = X.xp_ev(z, e)
      +two = F64.mul(2.0f64, larger(r0, r1))
      fe_cons(Bool.not(Bool.and(F64.is_lt(two, xv), F64.is_lt(two, yv))), xv, yv, zv, r0, r1, n, b, e, nd)
    case _: why_nr("fillet", nd, "fillet-edge-not-admitted")

def fe_admit(ok: Bool, +o: Op, +n: U64, +r0: F64, +r1: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case False{}: why_nr("fillet", nd, "fillet-edge-not-admitted")
    case True{}: fe_box(o, n, r0, r1, b, e, nd)

def fe_d(bad: Bool, +a: F64, +c: F64, +n: U64, +o: Op, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match bad:
    case True{}: why_nr("fillet", nd, "degenerate-feature")
    case False{}: fe_admit(Bool.and(U64.is_eq(base_kind(o), 1u64), U64.is_lt(n, 4u64)), o, n, a, c, b, e, nd)

def op_fillet_e(+base: U64, +n: U64, +r0: X.Xp, +r1: X.Xp, +b: Body, +e: X.Env, +nd: U64, +ns: List<&2, Node>) -> NR:
  +a = X.xp_ev(r0, e)
  +c = X.xp_ev(r1, e)
  fe_d(Bool.not(Bool.and(fpos(a), fpos(c))), a, c, n, unwrap_op(ns, base), b, e, nd)

def dr_build(id0: Bool, +x: F64, +y: F64, +z: F64, +inset: F64, +b: Body, +nd: U64) -> NR:
  match id0:
    case True{}: nr_ident(b, "draft-identity")
    case False{}: nr_set_pl(mesh_go(F9.frust_bt(0.0f64, 0.0f64, x, y, inset, inset, F64.sub(x, inset), F64.sub(y, inset), z, nd), F9.vol_draft(x, y, z, inset), "draft", dels_why(bd_fns(b), 5u64), ""), bd_pl(b))

def dr_cons(bad: Bool, +x: F64, +y: F64, +z: F64, +inset: F64, +b: Body, +nd: U64) -> NR:
  match bad:
    case True{}: why_nr("draft", nd, "draft-consumes-face")
    case False{}: dr_build(eq0(inset), x, y, z, inset, b, nd)

def dr_box(o: Op, +inset: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match o:
    case O_box{x, y, z}:
      +xv = X.xp_ev(x, e)
      +yv = X.xp_ev(y, e)
      +zv = X.xp_ev(z, e)
      +two = F64.mul(2.0f64, inset)
      dr_cons(Bool.and(F64.is_lt(0.0f64, inset), Bool.not(Bool.and(F64.is_lt(two, xv), F64.is_lt(two, yv)))), xv, yv, zv, inset, b, nd)
    case _: why_nr("draft", nd, "draft-base-not-admitted")

def dr_cyl_rg(+r: F64, +rt: F64, +h: F64) -> F.Region:
  F9.rg(0.0f64, 0.0f64, [F9.ln(r, 0.0f64), F9.ln(rt, h), F9.ln(0.0f64, h)])

def vol_draft_cyl(+r: F64, +rt: F64, +h: F64) -> F64:
  F64.div(F64.mul(F9.pi(), F64.mul(h, F64.add(F64.mul(r, r), F64.add(F64.mul(r, rt), F64.mul(rt, rt))))), 3.0f64)

def dr_cyl_go(id0: Bool, +r: F64, +rt: F64, +h: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match id0:
    case True{}: nr_ident(b, "draft-identity")
    case False{}: nr_set_pl(nr_take(op_rev([dr_cyl_rg(r, rt, h)], e, nd), vol_draft_cyl(r, rt, h), "", dels_why(bd_fns(b), 5u64), False{}, True{}), bd_pl(b))

def dr_cyl_c(bad: Bool, +r: F64, +rt: F64, +h: F64, +inset: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match bad:
    case True{}: why_nr("draft", nd, "draft-consumes-face")
    case False{}: dr_cyl_go(eq0(inset), r, rt, h, b, e, nd)

def dr_cyl(o: Op, +inset: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match o:
    case O_cyl{r0, h0}:
      +rv = X.xp_ev(r0, e)
      +hv = X.xp_ev(h0, e)
      +rt = F64.sub(rv, inset)
      dr_cyl_c(Bool.not(fpos(rt)), rv, rt, hv, inset, b, e, nd)
    case _: why_nr("draft", nd, "draft-base-not-admitted")

def dr_poly_ck(ck: F.CK, +bot: ED.Poly2, +top: ED.Poly2, +lo: F64, +hi: F64, +b: Body, +nd: U64) -> NR:
  match ck:
    case F.CK_err{er}: why_nr("draft", nd, "draft-consumes-face")
    case F.CK_ok{ls, ps}: bt_div_nr(bt_check(ED.draft_poly_bt(bot, top, lo, hi, nd), [], pl_id(), "draft", []), bd_pl(b), dels_why(bd_fns(b), 5u64))

def dr_poly_go(id0: Bool, +bot: ED.Poly2, +lo: F64, +hi: F64, +inset: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match id0:
    case True{}: nr_ident(b, "draft-identity")
    case False{}:
      +n = List.length(&2, F64, ED.poly_xs(bot))
      +top = ED.poly_offset(bot, ED.f_rep(n, inset))
      dr_poly_ck(F.prof_check([ED.poly_rg(top)], e), bot, top, lo, hi, b, nd)

def sh_diff_k1(inner: NR, +outer: Body, +nd: U64) -> NR:
  match inner:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+ib, fx}:
      +ibp = bd_set_pl(ib, bd_pl(outer))
      nr_rewhy(bool_nr(B8.run(B8.tag_diff(), bool_in(outer), bool_in(ibp), nd, 0u64, 0u64, False{}), outer, ibp), 7u64)

def shift_why(c: U64, +what: String, +eats: String) -> String:
  match c:
    case 1u64: what ++ "-surface-not-supported"
    case 3u64: what ++ "-smooth-neighbour-left-behind"
    case 5u64: what ++ "-face-not-a-straight-wall"
    case _: eats

def shift_fix(c: U64) -> String:
  match c:
    case 1u64: "free-form faces cannot be moved"
    case 3u64: "choose the faces that run smoothly into it as well"
    case 5u64: "choose flat walls or round walls that stand along the pull direction"
    case _: "use a smaller size"

def shift_solid(ok: Bool, +r: NR, +what: String, +eats: String, +nd: U64) -> NR:
  match ok:
    case True{}: r
    case False{}: bad(what, "node " ++ U64.show(nd), eats, "use a smaller size")

def nr_solid(r: NR) -> Bool:
  match r:
    case NR_err{k, d}: True{}
    case NR_ok{+b, fx}: F64.is_lt(0.0f64, I.i_lo(ms_vol(body_ms(b))))

def shift_nr(m: SHF.Ft, +what: String, +eats: String, +nd: U64) -> NR:
  SHF.Ft{+code, +bt} = m
  match code:
    case 0u64:
      +r = bt_div_nr(bt_check(bt, [], pl_id(), what, []), pl_id(), [])
      shift_solid(nr_solid(r), r, what, eats, nd)
    case +c: bad(what, "node " ++ U64.show(nd), shift_why(c, what, eats), shift_fix(c))

def sh_any(+open_fs: List<&2, String>, +t: F64, +b: Body, +nd: U64) -> NR:
  sh_diff_k1(shift_nr(SHF.hollow(bd_brep(b), bd_fns(b), open_fs, t, nd), "shell", "shell-consumes-solid", nd), b, nd)

def of_any(+d: F64, +b: Body, +nd: U64) -> NR:
  bt_div_nr(shift_nr(SHF.grown(bd_brep(b), bd_fns(b), d), "offset", "offset-self-intersection", nd), bd_pl(b), dels_why(bd_fns(b), 6u64))

def of_any_id(id0: Bool, +d: F64, +b: Body, +nd: U64) -> NR:
  match id0:
    case True{}: nr_ident(b, "offset-identity")
    case False{}: of_any(d, b, nd)

def dr_any_z(bb: Bb, +inset: F64, +b: Body, +nd: U64) -> NR:
  Bb{x0, x1, y0, y1, +z0, +z1} = bb
  bt_div_nr(shift_nr(SHF.tapered(bd_brep(b), bd_fns(b), SHF.Pull{V.Pt{0.0f64, 0.0f64, z0}, V.Dr{0.0f64, 0.0f64, 1.0f64}, KSF.fatan2(inset, F64.sub(z1, z0))}), "draft", "draft-consumes-face", nd),
    bd_pl(b), dels_why(bd_fns(b), 5u64))

def dr_any(id0: Bool, +inset: F64, +b: Body, +nd: U64) -> NR:
  match id0:
    case True{}: nr_ident(b, "draft-identity")
    case False{}: dr_any_z(br_bb(bd_brep(b)), inset, b, nd)

def dr_poly(op: OnePoly, +inset: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  OnePoly{ok, +p, +lo, +hi} = op
  match ok:
    case False{}: dr_any(eq0(inset), inset, b, nd)
    case True{}: dr_poly_go(eq0(inset), p, lo, hi, inset, b, e, nd)

def dr_k(k: U64, +o: Op, +inset: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match k:
    case 1u64: dr_box(o, inset, b, e, nd)
    case 2u64: dr_cyl(o, inset, b, e, nd)
    case _: dr_poly(one_cell_poly(b), inset, b, e, nd)

def op_draft(+base: U64, +inset: X.Xp, +b: Body, +e: X.Env, +nd: U64, +ns: List<&2, Node>) -> NR:
  +o = unwrap_op(ns, base)
  dr_k(base_kind(o), o, X.xp_ev(inset, e), b, e, nd)

def of_box_b(ok: Bool, +x: F64, +y: F64, +z: F64, +d: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case False{}: why_nr("offset", nd, "offset-self-intersection")
    case True{}: nr_take(op_prism([F9.rg(F64.neg(d), F64.neg(d), [F9.ln(F64.add(x, d), F64.neg(d)), F9.ln(F64.add(x, d), F64.add(y, d)), F9.ln(F64.neg(d), F64.add(y, d))])], xk(F64.neg(d)), xk(F64.add(z, d)), e, nd), F9.vol_offset_box(x, y, z, d), "", dels_why(bd_fns(b), 6u64), False{}, True{})

def of_id(id0: Bool, +px: Bool, +py: Bool, +pz: Bool, +x: F64, +y: F64, +z: F64, +d: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match id0:
    case True{}: nr_ident(b, "offset-identity")
    case False{}: of_box_b(Bool.and(px, Bool.and(py, pz)), x, y, z, d, b, e, nd)

def of_box(o: Op, +d: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match o:
    case O_box{x, y, z}:
      +xv = X.xp_ev(x, e)
      +yv = X.xp_ev(y, e)
      +zv = X.xp_ev(z, e)
      of_id(eq0(d), fpos(F64.add(xv, F64.mul(2.0f64, d))), fpos(F64.add(yv, F64.mul(2.0f64, d))), fpos(F64.add(zv, F64.mul(2.0f64, d))), xv, yv, zv, d, b, e, nd)
    case _: why_nr("offset", nd, "offset-base-not-admitted")

def of_cyl_b(ok: Bool, +r: F64, +h: F64, +d: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case False{}: why_nr("offset", nd, "offset-self-intersection")
    case True{}: nr_take(op_prism([circ_rg(xk(F64.add(r, d)))], xk(F64.neg(d)), xk(F64.add(h, d)), e, nd), F9.vol_offset_cyl(r, h, d), "", dels_why(bd_fns(b), 6u64), False{}, True{})

def of_cyl_id(id0: Bool, +pr: Bool, +ph: Bool, +r: F64, +h: F64, +d: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match id0:
    case True{}: nr_ident(b, "offset-identity")
    case False{}: of_cyl_b(Bool.and(pr, ph), r, h, d, b, e, nd)

def of_cyl(o: Op, +d: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match o:
    case O_cyl{r, h}:
      +rv = X.xp_ev(r, e)
      +hv = X.xp_ev(h, e)
      of_cyl_id(eq0(d), fpos(F64.add(rv, d)), fpos(F64.add(hv, F64.mul(2.0f64, d))), rv, hv, d, b, e, nd)
    case _: why_nr("offset", nd, "offset-base-not-admitted")

def of_kind(k: U64, +o: Op, +d: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match k:
    case 1u64: of_box(o, d, b, e, nd)
    case 2u64: of_cyl(o, d, b, e, nd)
    case _: of_any_id(eq0(d), d, b, nd)

def op_offset(+base: U64, +d: X.Xp, +b: Body, +e: X.Env, +nd: U64, +ns: List<&2, Node>) -> NR:
  +o = nd_op(ns, base)
  of_kind(base_kind(o), o, X.xp_ev(d, e), b, e, nd)

def nr_shell_ok(+b: Body, +fx: Fx, +vol: F64, +dl: List<&2, B8.Del>) -> NR:
  NR_ok{Bd{[], bd_brep(b), bd_fns(b), bd_pl(b), [], Xb{[ms_set_vol(body_ms(b), vol)], xb_nc(bd_xb(b)), True{}, xb_pr(bd_xb(b)), dl, [], []}}, fx}

def nr_shell(r: NR, +vol: F64, +dl: List<&2, B8.Del>) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+b, fx}: nr_shell_ok(b, fx, vol, dl)

def sh_diff(inner: NR, +outer: Body, +vol: F64, +nd: U64) -> NR:
  match inner:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+ib, fx}:
      +ibp = bd_set_pl(ib, bd_pl(outer))
      nr_shell(bool_nr(B8.run(B8.tag_diff(), bool_in(outer), bool_in(ibp), nd, 0u64, 0u64, False{}), outer, ibp), vol, dels_why(bd_fns(outer), 7u64))

def sh_box_go(open: Bool, +x: F64, +y: F64, +z: F64, +t: F64, +b: Body, +base: U64, +e: X.Env, +nd: U64) -> NR:
  match open:
    case True{}: nr_take(op_feat(1u64, b, Sel{base, 0n, 0u64, ""}, [F9.rg(t, t, [F9.ln(F64.sub(x, t), t), F9.ln(F64.sub(x, t), F64.sub(y, t)), F9.ln(t, F64.sub(y, t))])], xk(F64.sub(z, t)), False{}, e, nd, base), F9.vol_shell_open(x, y, z, t), "", dels_why(bd_fns(b), 7u64), False{}, True{})
    case False{}: sh_diff(op_prism([F9.rg(t, t, [F9.ln(F64.sub(x, t), t), F9.ln(F64.sub(x, t), F64.sub(y, t)), F9.ln(t, F64.sub(y, t))])], xk(t), xk(F64.sub(z, t)), e, nd), b, F9.vol_shell_box(x, y, z, t), nd)

def sh_box_c(bad: Bool, +open: Bool, +x: F64, +y: F64, +z: F64, +t: F64, +b: Body, +base: U64, +e: X.Env, +nd: U64) -> NR:
  match bad:
    case True{}: why_nr("shell", nd, "shell-consumes-solid")
    case False{}: sh_box_go(open, x, y, z, t, b, base, e, nd)

def sh_box(o: Op, +open: Bool, +t: F64, +b: Body, +base: U64, +e: X.Env, +nd: U64) -> NR:
  match o:
    case O_box{x, y, z}:
      +xv = X.xp_ev(x, e)
      +yv = X.xp_ev(y, e)
      +zv = X.xp_ev(z, e)
      +two = F64.mul(2.0f64, t)
      sh_box_c(Bool.or(Bool.not(F64.is_lt(two, xv)), Bool.or(Bool.not(F64.is_lt(two, yv)), Bool.or(Bool.not(F64.is_lt(two, zv)), Bool.and(open, Bool.not(F64.is_lt(t, zv)))))), open, xv, yv, zv, t, b, base, e, nd)
    case _: why_nr("shell", nd, "shell-base-not-admitted")

def vol_shell_cyl_open(+r: F64, +h: F64, +t: F64) -> F64:
  +ri = F64.sub(r, t)
  +hi = F64.sub(h, t)
  F64.mul(F9.pi(), F64.sub(F64.mul(F64.mul(r, r), h), F64.mul(F64.mul(ri, ri), hi)))

def sh_cyl_open_c(bad: Bool, +r: F64, +h: F64, +t: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match bad:
    case True{}: why_nr("shell", nd, "shell-consumes-solid")
    case False{}: sh_diff(op_prism([circ_rg(xk(F64.sub(r, t)))], xk(t), xk(F64.add(h, t)), e, nd), b, vol_shell_cyl_open(r, h, t), nd)

def sh_cyl_c(bad: Bool, +r: F64, +h: F64, +t: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match bad:
    case True{}: why_nr("shell", nd, "shell-consumes-solid")
    case False{}: sh_diff(op_prism([circ_rg(xk(F64.sub(r, t)))], xk(t), xk(F64.sub(h, t)), e, nd), b, F9.vol_shell_cyl(r, h, t), nd)

def sh_cyl_o_go(open: Bool, +rv: F64, +hv: F64, +t: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match open:
    case True{}: sh_cyl_open_c(Bool.or(Bool.not(F64.is_lt(t, rv)), Bool.not(F64.is_lt(t, hv))), rv, hv, t, b, e, nd)
    case False{}: sh_cyl_c(Bool.or(Bool.not(F64.is_lt(t, rv)), Bool.not(F64.is_lt(F64.mul(2.0f64, t), hv))), rv, hv, t, b, e, nd)

def sh_cyl_o(+open: Bool, +r: X.Xp, +h: X.Xp, +t: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  sh_cyl_o_go(open, X.xp_ev(r, e), X.xp_ev(h, e), t, b, e, nd)

def sh_cyl(o: Op, +open: Bool, +t: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match o:
    case O_cyl{r, h}: sh_cyl_o(open, r, h, t, b, e, nd)
    case _: why_nr("shell", nd, "shell-base-not-admitted")

def sh_poly_ck(ck: F.CK, +rg: F.Region, +zlo: F64, +zhi: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match ck:
    case F.CK_err{er}: why_nr("shell", nd, "shell-consumes-solid")
    case F.CK_ok{ls, ps}: sh_diff_k1(op_prism([rg], xk(zlo), xk(zhi), e, nd), b, nd)

def sh_poly_z(zok: Bool, +p: ED.Poly2, +ts: List<&2, F64>, +zlo: F64, +zhi: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match zok:
    case False{}: why_nr("shell", nd, "shell-consumes-solid")
    case True{}:
      +pin = ED.poly_offset(p, ts)
      +rg = ED.poly_rg(pin)
      sh_poly_ck(F.prof_check([rg], e), rg, zlo, zhi, b, e, nd)

def sh_open_list(open: Bool, +b: Body) -> List<&2, String>:
  match open:
    case False{}: []
    case True{}:
      +tnm = ED.top_face_nm(bd_brep(b), bd_fns(b))
      Bool.pick(List<&2, String>, String.is_empty(tnm), [], [tnm])

def sh_gen(op: OnePoly, +open: Bool, +t: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  OnePoly{ok, +p, +lo, +hi} = op
  match ok:
    case True{}:
      +zlo = F64.add(lo, t)
      +zhi = Bool.pick(F64, open, F64.add(hi, t), F64.sub(hi, t))
      +n = List.length(&2, F64, ED.poly_xs(p))
      +zok = Bool.pick(Bool, open, F64.is_lt(t, F64.sub(hi, lo)), F64.is_lt(F64.mul(2.0f64, t), F64.sub(hi, lo)))
      sh_poly_z(zok, p, ED.f_rep(n, t), zlo, zhi, b, e, nd)
    case False{}: sh_any(sh_open_list(open, b), t, b, nd)

def sh_kind(k: U64, +o: Op, +open: Bool, +t: F64, +b: Body, +base: U64, +e: X.Env, +nd: U64) -> NR:
  match k:
    case 1u64: sh_box(o, open, t, b, base, e, nd)
    case 2u64: sh_cyl(o, open, t, b, e, nd)
    case _: sh_gen(one_cell_poly(b), open, t, b, e, nd)

def sh_t(bad: Bool, +o: Op, +open: Bool, +t: F64, +b: Body, +base: U64, +e: X.Env, +nd: U64) -> NR:
  match bad:
    case True{}: why_nr("shell", nd, "degenerate-feature")
    case False{}: sh_kind(base_kind(o), o, open, t, b, base, e, nd)

def op_shell(+base: U64, +t: X.Xp, +open: Bool, +b: Body, +e: X.Env, +nd: U64, +ns: List<&2, Node>) -> NR:
  +tv = X.xp_ev(t, e)
  +o = unwrap_op(ns, base)
  sh_t(Bool.not(fpos(tv)), o, open, tv, b, base, e, nd)

def th_d(bad: Bool, +tv: F64, +b: Body, +e: X.Env, +nd: U64, +ns: List<&2, Node>, +base: U64) -> NR:
  match bad:
    case True{}: why_nr("thicken", nd, "degenerate-feature")
    case False{}: nr_rewhy(op_offset(base, xk(tv), b, e, nd, ns), 8u64)

def op_thicken(+base: U64, +t: X.Xp, +b: Body, +e: X.Env, +nd: U64, +ns: List<&2, Node>) -> NR:
  +tv = X.xp_ev(t, e)
  th_d(Bool.not(fpos(tv)), tv, b, e, nd, ns, base)

def p_ix(+p: Nat, +nx: Nat) -> Nat:
  F9.modn(p, nx)

def p_iy(+p: Nat, +nx: Nat, +ny: Nat) -> Nat:
  F9.modn(Nat.div(p, nx), ny)

def p_iz(+p: Nat, +nx: Nat, +ny: Nat) -> Nat:
  Nat.div(p, Nat.mul(nx, ny))

def shf(+a: F64, +i: Nat, +d: F64) -> F64:
  F64.add(a, F64.mul(n2f(i), d))

def sep1(+a0: F64, +a1: F64, +b0: F64, +b1: F64) -> Bool:
  Bool.or(F64.is_lt(a1, b0), F64.is_lt(b1, a0))

def sep3(+ax0: F64, +ax1: F64, +ay0: F64, +ay1: F64, +az0: F64, +az1: F64, +bx0: F64, +bx1: F64, +by0: F64, +by1: F64, +bz0: F64, +bz1: F64) -> Bool:
  Bool.or(sep1(ax0, ax1, bx0, bx1), Bool.or(sep1(ay0, ay1, by0, by1), sep1(az0, az1, bz0, bz1)))

def ov_pair(+j: Nat, +i: Nat, +x0: F64, +x1: F64, +y0: F64, +y1: F64, +z0: F64, +z1: F64, +dx: F64, +dy: F64, +dz: F64, +nx: Nat, +ny: Nat) -> Bool:
  Bool.not(sep3(shf(x0, p_ix(j, nx), dx), shf(x1, p_ix(j, nx), dx), shf(y0, p_iy(j, nx, ny), dy), shf(y1, p_iy(j, nx, ny), dy), shf(z0, p_iz(j, nx, ny), dz), shf(z1, p_iz(j, nx, ny), dz), shf(x0, p_ix(i, nx), dx), shf(x1, p_ix(i, nx), dx), shf(y0, p_iy(i, nx, ny), dy), shf(y1, p_iy(i, nx, ny), dy), shf(z0, p_iz(i, nx, ny), dz), shf(z1, p_iz(i, nx, ny), dz)))

def ov_j_zz(j: Nat, zz: Bool, +i: Nat, +x0: F64, +x1: F64, +y0: F64, +y1: F64, +z0: F64, +z1: F64, +dx: F64, +dy: F64, +dz: F64, +nx: Nat, +ny: Nat) -> Bool:
  match j:
    case 0n: zz
    case 1n++k:
      match zz:
        case True{}: True{}
        case False{}: ov_j_zz(k, ov_pair(k, i, x0, x1, y0, y1, z0, z1, dx, dy, dz, nx, ny), i, x0, x1, y0, y1, z0, z1, dx, dy, dz, nx, ny)

def ov_j(j: Nat, +i: Nat, +x0: F64, +x1: F64, +y0: F64, +y1: F64, +z0: F64, +z1: F64, +dx: F64, +dy: F64, +dz: F64, +nx: Nat, +ny: Nat) -> Bool:
  ov_j_zz(j, False{}, i, x0, x1, y0, y1, z0, z1, dx, dy, dz, nx, ny)

def ov_i_zz(i: Nat, zz: Bool, +x0: F64, +x1: F64, +y0: F64, +y1: F64, +z0: F64, +z1: F64, +dx: F64, +dy: F64, +dz: F64, +nx: Nat, +ny: Nat) -> Bool:
  match i:
    case 0n: zz
    case 1n++k:
      match zz:
        case True{}: True{}
        case False{}: ov_i_zz(k, ov_j(k, k, x0, x1, y0, y1, z0, z1, dx, dy, dz, nx, ny), x0, x1, y0, y1, z0, z1, dx, dy, dz, nx, ny)

def ov_i(i: Nat, +x0: F64, +x1: F64, +y0: F64, +y1: F64, +z0: F64, +z1: F64, +dx: F64, +dy: F64, +dz: F64, +nx: Nat, +ny: Nat) -> Bool:
  ov_i_zz(i, False{}, x0, x1, y0, y1, z0, z1, dx, dy, dz, nx, ny)

def retag(fs: List<&2, BD.Fn>, +nd: U64, +i: Nat) -> List<&2, BD.Fn>:
  match fs:
    case []: []
    case f <> t: BD.Fn{nd, 0n, 2u64, i, 0n} <> retag(t, nd, Nat.add(i, 1n))

def nr_pat_go(+acc: Body, +bv: I.I, +base: Body, +n: Nat, +nd: U64) -> NR:
  NR_ok{Bd{[], bd_brep(acc), retag(bd_fns(acc), nd, 0n), bd_pl(acc), [], Xb{[ms_put_vol(body_ms(acc), I.I{F64.mul(I.i_lo(bv), n2f(n)), F64.mul(I.i_hi(bv), n2f(n))})], xb_nc(bd_xb(acc)), True{}, xb_pr(bd_xb(acc)), dels_why(bd_fns(base), 9u64), [], []}}, Fx{M_add{}, 0n, 0n, 0n, 0n}}

def nr_pat_body(+acc: Body, +base: Body, +n: Nat, +nd: U64) -> NR:
  nr_pat_go(acc, ms_vol(body_ms(base)), base, n, nd)

def pat_finish(r: NR, +b0: Body, +n: Nat, +nd: U64) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{b, fx}: nr_pat_body(b, b0, n, nd)

def pat_union_mv(mv: NR, +acc: Body, +nd: U64) -> NR:
  match mv:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+mb, fx}: bool_nr(B8.run(B8.tag_union(), bool_in(acc), bool_in(mb), nd, 0u64, 0u64, False{}), acc, mb)

def pat_union(+b0: Body, +acc: Body, +i: Nat, +dx: F64, +dy: F64, +dz: F64, +nx: Nat, +ny: Nat, +e: X.Env, +nd: U64) -> NR:
  pat_union_mv(op_move(b0, xk(shf(0.0f64, p_ix(i, nx), dx)), xk(shf(0.0f64, p_iy(i, nx, ny), dy)), xk(shf(0.0f64, p_iz(i, nx, ny), dz)), 0u64, e, nd), acc, nd)

def pat_step(left: Nat, +r: NR, +i: Nat, +n: Nat, +b0: Body, +dx: F64, +dy: F64, +dz: F64, +nx: Nat, +ny: Nat, +e: X.Env, +nd: U64) -> NR:
  match left:
    case 0n: pat_finish(r, b0, n, nd)
    case 1n+k:
      match r:
        case NR_err{k0, d}: NR_err{k0, d}
        case NR_ok{b, fx}: pat_step(k, pat_union(b0, b, i, dx, dy, dz, nx, ny, e, nd), Nat.add(i, 1n), n, b0, dx, dy, dz, nx, ny, e, nd)

def pat_lin_id(id0: Bool, +b: Body, +nx: Nat, +ny: Nat, +nz: Nat, +dx: F64, +dy: F64, +dz: F64, +e: X.Env, +nd: U64) -> NR:
  match id0:
    case True{}: nr_ident(b, "pattern-identity")
    case False{}: pat_step(Nat.sub(Nat.mul(nx, Nat.mul(ny, nz)), 1n), NR_ok{b, Fx{M_same{}, 0n, 0n, 0n, 0n}}, 1n, Nat.mul(nx, Nat.mul(ny, nz)), b, dx, dy, dz, nx, ny, e, nd)

def pat_lin_ov(hit: Bool, +b: Body, +nx: Nat, +ny: Nat, +nz: Nat, +dx: F64, +dy: F64, +dz: F64, +e: X.Env, +nd: U64) -> NR:
  match hit:
    case True{}: why_nr("pattern", nd, "pattern-copies-overlap")
    case False{}: pat_lin_id(Bool.and(Nat.is_eq(nx, 1n), Bool.and(Nat.is_eq(ny, 1n), Nat.is_eq(nz, 1n))), b, nx, ny, nz, dx, dy, dz, e, nd)

def pat_lin_z(bad: Bool, +b: Body, +nx: Nat, +ny: Nat, +nz: Nat, +dx: F64, +dy: F64, +dz: F64, +e: X.Env, +nd: U64) -> NR:
  match bad:
    case True{}: why_nr("pattern", nd, "pattern-count-not-admitted")
    case False{}:
      +m = body_ms(b)
      pat_lin_ov(ov_i(Nat.mul(nx, Nat.mul(ny, nz)), ms_x0(m), ms_x1(m), ms_y0(m), ms_y1(m), ms_z0(m), ms_z1(m), dx, dy, dz, nx, ny), b, nx, ny, nz, dx, dy, dz, e, nd)

def op_pat_lin(+base: U64, +nx: U64, +dx: X.Xp, +ny: U64, +dy: X.Xp, +nz: U64, +dz: X.Xp, +b: Body, +e: X.Env, +nd: U64) -> NR:
  pat_lin_z(Bool.or(U64.is_eq(nx, 0u64), Bool.or(U64.is_eq(ny, 0u64), U64.is_eq(nz, 0u64))), b, U64.to_nat(nx), U64.to_nat(ny), U64.to_nat(nz), X.xp_ev(dx, e), X.xp_ev(dy, e), X.xp_ev(dz, e), e, nd)

def circ_mv(mv: NR, +acc: Body, +e: X.Env, +nd: U64) -> NR:
  match mv:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+mb, fx}: bool_nr(B8.run(B8.tag_union(), bool_in(acc), bool_in(mb), nd, 0u64, 0u64, False{}), acc, mb)

def circ_rot_u(r: NR, +src: Body, +deg: F64, +e: X.Env, +nd: U64) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{acc, fx}: circ_mv(op_rot(src, 2u64, xk(deg), e, nd), acc, e, nd)

def circ_rot_fold(left: Nat, +i: Nat, +nf: F64, +r: NR, +src: Body, +e: X.Env, +nd: U64) -> NR:
  match left:
    case 0n: r
    case 1n+k:
      +deg = F64.div(F64.mul(360.0f64, n2f(i)), nf)
      circ_rot_fold(k, Nat.add(i, 1n), nf, circ_rot_u(r, src, deg, e, nd), src, e, nd)

def circ_fin_k1(r: NR, +b: Body, +nd: U64) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+acc, fx}:
      NR_ok{Bd{[], bd_brep(acc), retag(bd_fns(acc), nd, 0n), bd_pl(acc), [],
        Xb{[body_ms(acc)], xb_nc(bd_xb(acc)), True{}, xb_pr(bd_xb(acc)), dels_why(bd_fns(b), 9u64), [], []}},
        Fx{M_add{}, 0n, 0n, 0n, 0n}}

def pat_circ_run(b0r: NR, +n: Nat, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match b0r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+b0, fx}: circ_fin_k1(circ_rot_fold(Nat.sub(n, 1n), 1n, n2f(n), NR_ok{b0, fx}, b0, e, nd), b, nd)

def pat_circ_r0_ov(hit: Bool, +n: Nat, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match hit:
    case True{}: why_nr("pattern", nd, "pattern-copies-overlap")
    case False{}: pat_circ_run(NR_ok{b, Fx{M_same{}, 0n, 0n, 0n, 0n}}, n, b, e, nd)

def pat_circ_z(r0: Bool, +n: Nat, +r: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match r0:
    case False{}: pat_circ_run(op_move(b, xk(r), xk(0.0f64), xk(0.0f64), 0u64, e, nd), n, b, e, nd)
    case True{}:
      +m = body_ms(b)
      +zm = F64.mul(0.5f64, F64.add(ms_z0(m), ms_z1(m)))
      +p0 = pl_inv_pt(pt3(0.0f64, 0.0f64, zm), bd_pl(b))
      +hit = U64.is_eq(SO.classify(SO.fds_of(bd_brep(b)), p0), 1u64)
      pat_circ_r0_ov(hit, n, b, e, nd)

def pat_circ_one_r(r0: Bool, +r: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match r0:
    case True{}: nr_ident(b, "pattern-identity")
    case False{}: op_move(b, xk(r), xk(0.0f64), xk(0.0f64), 0u64, e, nd)

def pat_circ_one(one: Bool, +n: Nat, +r: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match one:
    case False{}: pat_circ_z(eq0(r), n, r, b, e, nd)
    case True{}: pat_circ_one_r(eq0(r), r, b, e, nd)

def pat_circ_r(bad: Bool, +n: Nat, +b: Body, +r: F64, +e: X.Env, +nd: U64) -> NR:
  match bad:
    case True{}: why_nr("pattern", nd, "pattern-angle-not-certified")
    case False{}: pat_circ_one(Nat.is_eq(n, 1n), n, r, b, e, nd)

def pat_circ_n(z: Bool, +n: Nat, +bad: Bool, +b: Body, +r: F64, +e: X.Env, +nd: U64) -> NR:
  match z:
    case True{}: why_nr("pattern", nd, "pattern-count-not-admitted")
    case False{}: pat_circ_r(bad, n, b, r, e, nd)

def op_pat_circ(+base: U64, +n: U64, +r: X.Xp, +b: Body, +e: X.Env, +nd: U64) -> NR:
  +rv = X.xp_ev(r, e)
  +ok_r = Bool.and(T.is_finite(rv), F64.is_le(0.0f64, rv))
  pat_circ_n(U64.is_eq(n, 0u64), U64.to_nat(n), Bool.not(ok_r), b, rv, e, nd)

def hl_cell(+i: Nat, +j: Nat, +dx: F64, +dy: F64, +x0: F64, +y0: F64, +r: F64) -> Hl:
  Hl{xk(F64.add(x0, F64.mul(n2f(i), dx))), xk(F64.add(y0, F64.mul(n2f(j), dy))), xk(r)}

def hl_row(left: Nat, +j: Nat, +i: Nat, +dx: F64, +dy: F64, +x0: F64, +y0: F64, +r: F64) -> List<&2, Hl>:
  match left:
    case 0n: []
    case 1n+k: hl_cell(i, j, dx, dy, x0, y0, r) <> hl_row(k, Nat.add(j, 1n), i, dx, dy, x0, y0, r)

def hl_grid(left: Nat, +i: Nat, +ny: Nat, +dx: F64, +dy: F64, +x0: F64, +y0: F64, +r: F64) -> List<&2, Hl>:
  match left:
    case 0n: []
    case 1n+k: List.append(&2, Hl, hl_row(ny, 0n, i, dx, dy, x0, y0, r), hl_grid(k, Nat.add(i, 1n), ny, dx, dy, x0, y0, r))

def hl_circ_go(left: Nat, +i: Nat, +nf: F64, +rad: F64, +cx: F64, +cy: F64, +r: F64) -> List<&2, Hl>:
  match left:
    case 0n: []
    case 1n+k:
      +deg = F64.div(F64.mul(360.0f64, n2f(i)), nf)
      +sc = I.sin_cos_deg(deg)
      +cs = ED.iv_first(sc)
      +sn = ED.iv_second(sc)
      Hl{xk(F64.add(cx, F64.mul(rad, cs))), xk(F64.add(cy, F64.mul(rad, sn))), xk(r)} <>
        hl_circ_go(k, Nat.add(i, 1n), nf, rad, cx, cy, r)

def hl_circ_n(+n: Nat, +rad: F64, +cx: F64, +cy: F64, +r: F64) -> List<&2, Hl>:
  hl_circ_go(n, 0n, n2f(n), rad, cx, cy, r)

def blob_fns_go(+k: Nat, +nd: U64, +acc: List<&2, BD.Fn>) -> List<&2, BD.Fn>:
  match k:
    case 0n: acc
    case 1n+j:
      +i = Nat.sub(k, 1n)
      blob_fns_go(j, nd, BD.Fn{nd, i, 2u64, i, 0n} <> acc)

def blob_fns(+nf: Nat, +nd: U64) -> List<&2, BD.Fn>:
  blob_fns_go(nf, nd, [])

def blob_ms(+ir: BL.IR) -> Ms:
  +m = BL.ir_m(ir)
  +vol = BL.im_vol(m)
  +ar = BL.im_ar(m)
  +bb = BL.im_bb(m)
  +ct = BL.im_ct(m)
  Ms{I.I{BL.li_lo(vol), BL.li_hi(vol)}, I.I{BL.li_lo(ar), BL.li_hi(ar)}, BL.lb_x0(bb), BL.lb_x1(bb),
    BL.lb_y0(bb), BL.lb_y1(bb), BL.lb_z0(bb), BL.lb_z1(bb), BL.lc_nv(ct), BL.lc_ne(ct), BL.lc_nf(ct),
    BL.lc_ns(ct), BL.lc_genus(ct), BL.im_lin(m)}

def sh_rec(+fuel: Nat, +o: Op, +ns: List<&2, Node>) -> SH.SC:
  match fuel:
    case 0n: SH.SC_bad{}
    case 1n+k:
      match o:
        case O_flat{l, w, t}: SH.SC_ok{l, w, t, []}
        case O_bend{base, n, r, deg}: SH.sc_push(sh_rec(k, nd_op(ns, base), ns), SH.FT_bend{n, r, deg})
        case O_hem{base, n, l}: SH.sc_push(sh_rec(k, nd_op(ns, base), ns), SH.FT_hem{n, l})
        case _: SH.SC_bad{}
def sh_chain(+ns: List<&2, Node>, +id: U64) -> SH.SC:
  sh_rec(Nat.add(List.length(&2, Node, ns), 1n), nd_op(ns, id), ns)
def sheet_pr(+rot: Bool, +pr: SH.PR, +mx: X.Xp, +my: X.Xp) -> SH.PR:
  match rot:
    case True{}: SH.rot180(pr, mx, my)
    case False{}: pr
def sheet_build(+sc: SH.SC, +b: Body, +e: X.Env, +nd: U64, +l: F64, +t: F64, +w: F64) -> NR:
  +fs = SH.sc_feats(sc)
  +kp = SH.sc_prof(sc)
  +kk = SH.kp_k(kp)
  +lx = SH.sc_l(sc)
  +tx = SH.sc_t(sc)
  +rx = SH.first_rx(fs)
  +lhx = SH.first_lhx(fs)
  +pr = sheet_pr(SH.kp_rot(kp), SH.sh_prof(SH.pk_of_k(kk), lx, tx, rx, lhx), SH.prof_w(kk, lx, tx, rx, lhx),
    SH.prof_h(kk, lx, tx, rx, lhx))
  nr_take(op_prism([SH.to_region(pr)], xk(0.0f64), SH.sc_w(sc), e, nd),
    SH.sh_vol(kk, l, t, SH.first_r(fs, e), w, SH.first_lh(fs, e)), "", dels_why(bd_fns(b), 8u64), False{}, True{})
def sheet_go(+g: SH.GR, +sc: SH.SC, +b: Body, +e: X.Env, +nd: U64, +what: String, +l: F64, +t: F64,
    +w: F64) -> NR:
  match g:
    case SH.GR_ok{}: sheet_build(sc, b, e, nd, l, t, w)
    case SH.GR_no{+why, +fix}: nr_err(why_k(why_unsup(why), False{}), what, "node " ++ U64.show(nd), why, fix)
def gs_prism(r: NR, +nd: U64) -> NR:
  match r:
    case NR_ok{+b, fx}: NR_ok{b, fx}
    case NR_err{+k, +d}:
      Dg{+w, +l, +y, +f} = d
      nr_err(k, "sheet", "node " ++ U64.show(nd), "sheet-profile-invalid: " ++ y,
        "change the legs or bend directions so the profile does not cross itself; the prism path said: " ++ f)

def gsheet_go(g: SH.GR, +t: X.Xp, +w: X.Xp, +l0: X.Xp, +bs: List<&2, GSH.GB>, +e: X.Env, +nd: U64) -> NR:
  match g:
    case SH.GR_ok{}: nr_take(gs_prism(op_prism([SH.to_region(GSH.prof(t, l0, bs))], xk(0.0f64), w, e, nd), nd), GSH.vol(t, w, l0, bs, e), "", [], False{}, True{})
    case SH.GR_no{+why, +fix}: nr_err(why_k(why_unsup(why), False{}), "sheet", "node " ++ U64.show(nd), why, fix)

def op_gsheet(+t: X.Xp, +w: X.Xp, +l0: X.Xp, +bs: List<&2, GSH.GB>, +e: X.Env, +nd: U64) -> NR:
  gsheet_go(GSH.gate(t, w, l0, bs, e), t, w, l0, bs, e, nd)

def sf_code(o: Op) -> U64:
  match o:
    case O_sheet{t, w, l0, bs}: 1u64
    case O_move{base, tx, ty, tz, q}: 2u64
    case O_rot{base, ax, deg}: 2u64
    case O_supp{base, txt}: 2u64
    case _: Bool.pick(U64, op_has_base(o), 3u64, 0u64)

type SF is Data:
  SF{ id: U64, placed: Bool, ok: Bool }

def sf_rec_zz(fuel: Nat, done: Bool, +acc: SF, +id: U64, +placed: Bool, +ns: List<&2, Node>) -> SF:
  match fuel:
    case 0n: Bool.pick(SF, done, acc, SF{0u64, placed, False{}})
    case 1n+(+k):
      match done:
        case True{}: acc
        case False{}:
          +op = nd_op(ns, id)
          +c = sf_code(op)
          +is1 = U64.is_eq(c, 1u64)
          +stop = Bool.or(is1, U64.is_eq(c, 0u64))
          sf_rec_zz(k, stop, Bool.pick(SF, is1, SF{id, placed, True{}}, SF{0u64, placed, False{}}),
            op_base(op), Bool.or(placed, U64.is_eq(c, 2u64)), ns)

def sf_rec(+fuel: Nat, +id: U64, +placed: Bool, +ns: List<&2, Node>) -> SF:
  sf_rec_zz(fuel, False{}, SF{0u64, placed, False{}}, id, placed, ns)

def sf_find(+ns: List<&2, Node>, +id: U64) -> SF:
  sf_rec(Nat.add(List.length(&2, Node, ns), 1n), id, False{}, ns)

def sf_id(+s: SF) -> U64:
  SF{+id, placed, ok} = s
  id

def sf_placed(+s: SF) -> Bool:
  SF{id, +placed, ok} = s
  placed

def sf_ok(+s: SF) -> Bool:
  SF{id, placed, +ok} = s
  ok

def op_sheet(+f: SH.FT, +base: U64, +b: Body, +e: X.Env, +nd: U64, +ns: List<&2, Node>) -> NR:
  +sc = SH.sc_push(sh_chain(ns, base), f)
  +l = X.xp_ev(SH.sc_l(sc), e)
  +w = X.xp_ev(SH.sc_w(sc), e)
  +t = X.xp_ev(SH.sc_t(sc), e)
  sheet_go(SH.ck_chain(sc, e, l, w, t), sc, b, e, nd, Bool.pick(String, SH.ft_is_bend(f), "bend", "hem"), l, t, w)

def su_refuse(+g: SU.GR, +what: String, +nd: U64) -> NR:
  match g:
    case SU.GR_ok{}: bad(what, "node " ++ U64.show(nd), "refusal-missing", "report this design")
    case SU.GR_no{+why, +fix}: nr_err(why_k(why_unsup(why), False{}), what, "node " ++ U64.show(nd), why, fix)

def su_go(o: Op) -> SU.SO:
  match o:
    case O_loft_open{z, bot, top, twist, cont}: SU.SO_lo{z, bot, top, twist, cont}
    case O_sw_open{deg, rs, g, gd, tw}: SU.SO_sw{deg, rs, g, gd, tw}
    case O_patch{ps}: SU.SO_pt{ps}
    case _: SU.SO_bad{}

def su_chain(+ns: List<&2, Node>, +id: U64) -> SU.SO:
  su_go(nd_op(ns, id))

def loft_open_0(+why: String, +nd: U64) -> NR:
  Bool.pick(NR, String.eq(why, "loft-face-not-planar"), su_refuse(SU.lo_go(False{}), "loft-open", nd),
    why_nr("loft-open", nd, why))

def loft_open_kind(k: U64, +why: String, +l: F9.LF, +zv: F64, +nd: U64) -> NR:
  match k:
    case 0u64: loft_open_0(why, nd)
    case 1u64: mesh_go_open(SU.loft_open_bt(SU.lo_of_lf(l, zv), nd), "loft-open")
    case 2u64: mesh_go_open(SU.loft_open_bt(SU.lo_of_lf(l, zv), nd), "loft-open")
    case _: unc_nr("loft-open", nd, "loft-not-certified")

def loft_open_use(+l: F9.LF, +zv: F64, +nd: U64) -> NR:
  loft_open_kind(F9.lf_kind(l), F9.lf_why(l), l, zv, nd)

def loft_open_err(bad: Bool, +cb: U64, +eb: F.EV, +et: F.EV, +zv: F64, +twist: U64, +cont: U64, +nd: U64) -> NR:
  match bad:
    case True{}: loft_which(U64.is_eq(cb, 0u64), eb, et, nd)
    case False{}:
      loft_open_use(F9.loft_lf(False{}, ev_lp(eb), ev_lp(et), U64.to_nat(twist), cont, zv), zv, nd)

def loft_open_c7(bad: Bool, +cb: U64, +eb: F.EV, +et: F.EV, +zv: F64, +twist: U64, +cont: U64, +nd: U64) -> NR:
  match bad:
    case True{}: why_nr("loft-open", nd, "degenerate-feature")
    case False{}:
      loft_open_err(Bool.or(Bool.not(U64.is_eq(cb, 0u64)), Bool.not(U64.is_eq(ev_code(et), 0u64))), cb, eb,
        et, zv, twist, cont, nd)

def loft_open_ev2(+cb: U64, +ct: U64, +eb: F.EV, +et: F.EV, +zv: F64, +twist: U64, +cont: U64, +nd: U64) -> NR:
  loft_open_c7(Bool.or(U64.is_eq(cb, 7u64), U64.is_eq(ct, 7u64)), cb, eb, et, zv, twist, cont, nd)

def loft_open_ev(+eb: F.EV, +et: F.EV, +zv: F64, +twist: U64, +cont: U64, +nd: U64) -> NR:
  loft_open_ev2(ev_code(eb), ev_code(et), eb, et, zv, twist, cont, nd)

def loft_open_holes(bad: Bool, +zv: F64, +bot: F.Region, +top: F.Region, +twist: U64, +cont: U64,
    +e: X.Env, +nd: U64) -> NR:
  match bad:
    case True{}: why_nr("loft-open", nd, "loft-topology-mismatch")
    case False{}: loft_open_ev(F.loops_ev([rg_out(bot)], e, 0n), F.loops_ev([rg_out(top)], e, 0n), zv, twist, cont, nd)

def loft_open_z(ok: Bool, +zv: F64, +bot: F.Region, +top: F.Region, +twist: U64, +cont: U64, +e: X.Env,
    +nd: U64) -> NR:
  match ok:
    case False{}: why_nr("loft-open", nd, "degenerate-feature")
    case True{}: loft_open_holes(Bool.or(rg_has_h(bot), rg_has_h(top)), zv, bot, top, twist, cont, e, nd)

def op_loft_open(+z: X.Xp, +bot: F.Region, +top: F.Region, +twist: U64, +cont: U64, +e: X.Env,
    +nd: U64) -> NR:
  +zv = X.xp_ev(z, e)
  loft_open_z(Bool.and(T.is_finite(zv), F64.is_lt(0.0f64, zv)), zv, bot, top, twist, cont, e, nd)

def sw_open_rect(ok: Bool, +deg: U64, +r: SU.RT, +nd: U64) -> NR:
  match ok:
    case False{}: su_refuse(SU.sp_go(False{}), "sweep-open", nd)
    case True{}: mesh_go_open(SU.swo_open_bt(SU.swo_of(deg, r), SU.qd_of(deg), nd), "sweep-open")

def sw_open_single(ok: Bool, +deg: U64, +pp: List<&2, F.Lp>, +nd: U64) -> NR:
  match ok:
    case False{}: pe_nr(F.Er{24u64, 0n, 0n}, "sweep profile")
    case True{}:
      +r = SU.sw_rect_of(F.lp_pcs(SU.lp0(pp)))
      sw_open_rect(SU.rt_ok(r), deg, r, nd)

def sw_open_ax_go(ok: Bool, +e: F.Er, +pp: List<&2, F.Lp>, +hs: List<&2, Bool>, +deg: U64, +nd: U64) -> NR:
  match ok:
    case False{}: pe_nr(e, "sweep profile")
    case True{}: sw_open_single(SU.pp_single(pp, hs), deg, pp, nd)

def sw_open_ax(e: F.Er, +pp: List<&2, F.Lp>, +hs: List<&2, Bool>, +deg: U64, +nd: U64) -> NR:
  F.Er{+code, +lp, +sg} = e
  sw_open_ax_go(U64.is_eq(code, 0u64), F.Er{code, lp, sg}, pp, hs, deg, nd)

def sw_open_ap(c: F.CK, +deg: U64, +rs: List<&2, F.Region>, +nd: U64) -> NR:
  match c:
    case F.CK_err{e}: sw_pe(e, nd)
    case F.CK_ok{ls, ps}:
      +hs = rls_holes(F.rg_rls(rs, 0n, F.K_free{}))
      +pp = RV.lps_prep(ls, hs)
      sw_open_ax(RV.ax_codes(pp, hs, 0n), pp, hs, deg, nd)

def sw_open_at(ok: Bool, +deg: U64, +rs: List<&2, F.Region>, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case False{}: why_nr("sweep-open", nd, "twist-not-admitted")
    case True{}: sw_open_ap(F.prof_check(rs, e), deg, rs, nd)

def sw_open_ag(ok: Bool, +deg: U64, +rs: List<&2, F.Region>, +tw: U64, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case False{}: why_nr("sweep-open", nd, "guide-not-admitted")
    case True{}: sw_open_at(String.eq(F9.why_twist(tw), ""), deg, rs, e, nd)

def sw_open_aa(ok: Bool, +deg: U64, +rs: List<&2, F.Region>, +g: U64, +gd: U64, +tw: U64, +e: X.Env,
    +nd: U64) -> NR:
  match ok:
    case False{}: su_refuse(SU.sa_go(False{}, deg), "sweep-open", nd)
    case True{}: sw_open_ag(String.eq(F9.why_guide(1u64, g, gd, deg), ""), deg, rs, tw, e, nd)

def op_sw_open(+deg: U64, +rs: List<&2, F.Region>, +g: U64, +gd: U64, +tw: U64, +e: X.Env, +nd: U64) -> NR:
  sw_open_aa(Bool.and(String.eq(F9.why_sw_ang(deg), ""), U64.is_ne(deg, 360u64)), deg, rs, g, gd, tw, e, nd)

def op_patch_go(ok: Bool, +p: SU.PP, +nd: U64) -> NR:
  match ok:
    case True{}: mesh_go_open(SU.patch_open_bt(p, nd), "patch")
    case False{}: su_refuse(SU.pa_go(False{}), "patch", nd)

def op_patch(+ps: List<&2, X.Xp>, +e: X.Env, +nd: U64) -> NR:
  +p = SU.pp_ev(ps, e)
  op_patch_go(SU.pa_ok(p), p, nd)

def th_base_ok(o: Op) -> Bool:
  match o:
    case O_loft_open{z, bot, top, twist, cont}: True{}
    case O_sw_open{deg, rs, g, gd, tw}: True{}
    case O_patch{ps}: True{}
    case _: False{}

def th_lo_size(ok: Bool, +d: SU.DD, +b: Body, +nd: U64) -> NR:
  match ok:
    case False{}: su_refuse(SU.ts_go(False{}), "thicken-open", nd)
    case True{}: mesh_nr(bt_check(SU.duct_bt(d, nd), [], pl_id(), "thicken-open", []), SU.duct_vol(d),
      dels_why(bd_fns(b), 10u64), "")

def th_lo_kind(k: U64, +l: F9.LF, +zv: F64, +tv: F64, +b: Body, +nd: U64) -> NR:
  match k:
    case 1u64: th_lo_size(SU.duct_inner_ok(SU.duct_dims(SU.lo_of_lf(l, zv), tv)), SU.duct_dims(SU.lo_of_lf(l, zv), tv), b, nd)
    case 2u64: th_lo_size(SU.duct_inner_ok(SU.duct_dims(SU.lo_of_lf(l, zv), tv)), SU.duct_dims(SU.lo_of_lf(l, zv), tv), b, nd)
    case 0u64: loft_open_0(F9.lf_why(l), nd)
    case _: unc_nr("thicken-open", nd, "loft-not-certified")

def th_lo_ev(+eb: F.EV, +et: F.EV, +zv: F64, +tv: F64, +twist: U64, +cont: U64, +b: Body, +nd: U64) -> NR:
  +l = F9.loft_lf(False{}, ev_lp(eb), ev_lp(et), U64.to_nat(twist), cont, zv)
  th_lo_kind(F9.lf_kind(l), l, zv, tv, b, nd)

def thicken_loft(+z: X.Xp, +bot: F.Region, +top: F.Region, +twist: U64, +cont: U64, +tv: F64, +b: Body,
    +e: X.Env, +nd: U64) -> NR:
  th_lo_ev(F.loops_ev([rg_out(bot)], e, 0n), F.loops_ev([rg_out(top)], e, 0n), X.xp_ev(z, e), tv, twist,
    cont, b, nd)

def th_sw_size(ok: Bool, +s: SU.SWO, +tv: F64, +b: Body, +nd: U64) -> NR:
  match ok:
    case False{}: su_refuse(SU.ts_go(False{}), "thicken-open", nd)
    case True{}:
      mesh_nr(bt_check(SU.sec_bt(SU.sec_dims(s, tv), SU.qd_n(SU.qd_of(SU.swo_deg(s))), nd), [],
        pl_id(), "thicken-open", []), SU.sec_vol(s, tv), dels_why(bd_fns(b), 10u64), "")

def th_sw_rect(ok: Bool, +deg: U64, +r: SU.RT, +tv: F64, +b: Body, +nd: U64) -> NR:
  match ok:
    case False{}: su_refuse(SU.sp_go(False{}), "thicken-open", nd)
    case True{}:
      +s = SU.swo_of(deg, r)
      th_sw_size(SU.sec_t_ok(s, tv), s, tv, b, nd)

def th_sw_single(ok: Bool, +deg: U64, +pp: List<&2, F.Lp>, +tv: F64, +b: Body, +nd: U64) -> NR:
  match ok:
    case False{}: pe_nr(F.Er{24u64, 0n, 0n}, "sweep profile")
    case True{}:
      +r = SU.sw_rect_of(F.lp_pcs(SU.lp0(pp)))
      th_sw_rect(SU.rt_ok(r), deg, r, tv, b, nd)

def th_sw_ax_go(ok: Bool, +e: F.Er, +pp: List<&2, F.Lp>, +hs: List<&2, Bool>, +deg: U64, +tv: F64,
    +b: Body, +nd: U64) -> NR:
  match ok:
    case False{}: pe_nr(e, "sweep profile")
    case True{}: th_sw_single(SU.pp_single(pp, hs), deg, pp, tv, b, nd)

def th_sw_ax(e: F.Er, +pp: List<&2, F.Lp>, +hs: List<&2, Bool>, +deg: U64, +tv: F64, +b: Body,
    +nd: U64) -> NR:
  F.Er{+code, +lp, +sg} = e
  th_sw_ax_go(U64.is_eq(code, 0u64), F.Er{code, lp, sg}, pp, hs, deg, tv, b, nd)

def th_sw_ap(c: F.CK, +deg: U64, +rs: List<&2, F.Region>, +tv: F64, +b: Body, +nd: U64) -> NR:
  match c:
    case F.CK_err{e}: sw_pe(e, nd)
    case F.CK_ok{ls, ps}:
      +hs = rls_holes(F.rg_rls(rs, 0n, F.K_free{}))
      +pp = RV.lps_prep(ls, hs)
      th_sw_ax(RV.ax_codes(pp, hs, 0n), pp, hs, deg, tv, b, nd)

def thicken_swo(+deg: U64, +rs: List<&2, F.Region>, +tv: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  th_sw_ap(F.prof_check(rs, e), deg, rs, tv, b, nd)

def thicken_patch_go(ok: Bool, +p: SU.PP, +tv: F64, +b: Body, +nd: U64) -> NR:
  match ok:
    case True{}:
      mesh_nr(bt_check(SU.slab_bt(p, tv, nd), [], pl_id(), "thicken-open", []), SU.slab_vol(p, tv),
        dels_why(bd_fns(b), 10u64), "")
    case False{}: su_refuse(SU.tc_go(False{}), "thicken-open", nd)

def thicken_patch(+ps: List<&2, X.Xp>, +tv: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  +p = SU.pp_ev(ps, e)
  thicken_patch_go(SU.rect_slab_ok(p), p, tv, b, nd)

def th_kind(o: Op, +tv: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match o:
    case O_loft_open{z, bot, top, twist, cont}: thicken_loft(z, bot, top, twist, cont, tv, b, e, nd)
    case O_sw_open{deg, rs, g, gd, tw}: thicken_swo(deg, rs, tv, b, e, nd)
    case O_patch{ps}: thicken_patch(ps, tv, b, e, nd)
    case _: su_refuse(SU.th_go(False{}), "thicken-open", nd)

def th_t(ok: Bool, +o: Op, +tv: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case False{}: su_refuse(SU.dg_go(False{}, tv), "thicken-open", nd)
    case True{}: th_kind(o, tv, b, e, nd)

def op_thicken_open_go(ok: Bool, +o: Op, +tv: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case True{}: th_t(Bool.and(T.is_finite(tv), F64.is_lt(0.0f64, tv)), o, tv, b, e, nd)
    case False{}: su_refuse(SU.th_go(False{}), "thicken-open", nd)

def op_thicken_open(+base: U64, +t: X.Xp, +b: Body, +e: X.Env, +nd: U64, +ns: List<&2, Node>) -> NR:
  +o = nd_op(ns, base)
  +tv = X.xp_ev(t, e)
  op_thicken_open_go(th_base_ok(o), o, tv, b, e, nd)
def bl_refuse(+g: BA.GR, +what: String, +nd: U64) -> NR:
  match g:
    case BA.GR_ok{}: bad(what, "node " ++ U64.show(nd), "refusal-missing", "report this design")
    case BA.GR_no{+why, +fix}:
      nr_err(why_k(why_unsup(why), String.eq(why, "blade-stack-not-ruled")), what, "node " ++ U64.show(nd),
        why, fix)

def bl_mesh(r: NR, +v: I.I) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+b, fx}:
      NR_ok{Bd{bd_cells(b), bd_brep(b), bd_fns(b), bd_pl(b), bd_rv(b),
        Xb{[ms_put_vol(body_ms(b), v)], xb_nc(bd_xb(b)), xb_bo(bd_xb(b)), xb_pr(bd_xb(b)), xb_dl(bd_xb(b)), [], []}},
        fx}

def sk_mesh(r: NR, +v: I.I, +a: I.I) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+b, fx}:
      NR_ok{Bd{bd_cells(b), bd_brep(b), bd_fns(b), bd_pl(b), bd_rv(b),
        Xb{[ms_put_va(body_ms(b), v, a)], xb_nc(bd_xb(b)), xb_bo(bd_xb(b)), xb_pr(bd_xb(b)), xb_dl(bd_xb(b)), [], []}},
        fx}

def bl_mesh_go(bt: BD.Bt, +v: I.I, +what: String) -> NR:
  bl_mesh(mesh_go(bt, I.imid(v), what, [], ""), v)

def na_build(+sec: BA.Sec, +nd: U64) -> NR:
  +ses = BA.place_secs([sec, sec], 1.0f64, 0u64, 100u64)
  +m = BA.ring_m(BA.sec_k(sec))
  +z0 = I.imid(BA.se_z(BA.se_at(ses, 0n)))
  +z1 = I.imid(BA.se_z(BA.se_at(ses, 1n)))
  bl_mesh_go(BA.blade_bt(ses, 2n, m, nd, z0, z1), BA.blade_vol_I(ses, m, 1.0f64, 2n), "naca4")

def na_fin(+fin: Bool, +sec: BA.Sec, +nd: U64) -> NR:
  match fin:
    case False{}: bl_refuse(BA.fin_go(False{}), "naca4", nd)
    case True{}: na_build(sec, nd)

def na_np(+np: Bool, +fin: Bool, +sec: BA.Sec, +nd: U64) -> NR:
  match np:
    case False{}: bl_refuse(BA.np_go(False{}), "naca4", nd)
    case True{}: na_fin(fin, sec, nd)

def na_dg(+dg: Bool, +m: U64, +p: U64, +t: U64, +cv: F64, +n: U64, +e: X.Env, +nd: U64) -> NR:
  match dg:
    case False{}: bl_refuse(BA.dg_go(False{}), "naca4", nd)
    case True{}: na_np(BA.np_ok(n), Bool.and(T.is_finite(cv), F64.is_lt(0.0f64, cv)),
      BA.Sec{m, p, t, cv, BA.ring_k(BA.nq_of(n))}, nd)

def op_naca4(+m: U64, +p: U64, +t: U64, +c: X.Xp, +n: U64, +e: X.Env, +nd: U64) -> NR:
  +cv = X.xp_ev(c, e)
  na_dg(BA.dg_ok(m, p, t), m, p, t, cv, n, e, nd)

def bl_is_na(o: Op) -> Bool:
  match o:
    case O_naca4{m, p, t, c, n}: True{}
    case _: False{}

def bl_na(o: Op) -> BA.NA:
  match o:
    case O_naca4{m, p, t, c, n}: BA.NA{m, p, t, c, n}
    case _: BA.NA{10u64, 0u64, 5u64, xk(0.0f64), 0u64}

def bl_nas_go(+ns: List<&2, Node>, ids: List<&2, U64>) -> List<&2, BA.NA>:
  match ids:
    case []: []
    case +h <> t: bl_na(nd_op(ns, h)) <> bl_nas_go(ns, t)

def bl_nas_ok_zz(ids: List<&2, U64>, zz: Bool, +ns: List<&2, Node>) -> Bool:
  match ids:
    case []: zz
    case +h <> t:
      match zz:
        case False{}: False{}
        case True{}: bl_nas_ok_zz(t, bl_is_na(nd_op(ns, h)), ns)

def bl_nas_ok_go(+ns: List<&2, Node>, ids: List<&2, U64>) -> Bool:
  bl_nas_ok_zz(ids, True{}, ns)

def bl_build(+ss: List<&2, BA.Sec>, +zv: F64, +tw: U64, +tp: U64, +nd: U64) -> NR:
  +n = List.length(&2, BA.Sec, ss)
  +ses = BA.place_secs(ss, zv, tw, tp)
  +m = BA.ring_m(BA.sec_k(BA.se_at_sec(ss)))
  +z0 = I.imid(BA.se_z(BA.se_at(ses, 0n)))
  +z1 = I.imid(BA.se_z(BA.se_at(ses, Nat.sub(n, 1n))))
  bl_mesh_go(BA.blade_bt(ses, n, m, nd, z0, z1), BA.blade_vol_I(ses, m, zv, n), "blade")

def bl_rl(+ruled: Bool, +ss: List<&2, BA.Sec>, +zv: F64, +tw: U64, +tp: U64, +nd: U64) -> NR:
  match ruled:
    case False{}: bl_refuse(BA.rl_go(False{}), "blade", nd)
    case True{}: bl_build(ss, zv, tw, tp, nd)

def bl_cf(+fin: Bool, +ss: List<&2, BA.Sec>, +zv: F64, +tw: U64, +tp: U64, +nd: U64) -> NR:
  match fin:
    case False{}: bl_refuse(BA.fin_go(False{}), "blade", nd)
    case True{}: bl_rl(BA.ruled_ok(ss), ss, zv, tw, tp, nd)

def bl_np(+np: Bool, +nas: List<&2, BA.NA>, +ss: List<&2, BA.Sec>, +zv: F64, +tw: U64, +tp: U64,
    +nd: U64) -> NR:
  match np:
    case False{}: bl_refuse(BA.np_go(False{}), "blade", nd)
    case True{}: bl_cf(BA.secs_fin_ok(ss), ss, zv, tw, tp, nd)

def bl_dg(+dg: Bool, +nas: List<&2, BA.NA>, +ss: List<&2, BA.Sec>, +zv: F64, +tw: U64, +tp: U64,
    +nd: U64) -> NR:
  match dg:
    case False{}: bl_refuse(BA.dg_go(False{}), "blade", nd)
    case True{}: bl_np(BA.nas_np_ok(nas), nas, ss, zv, tw, tp, nd)

def bl_secs(+ok: Bool, +nas: List<&2, BA.NA>, +e: X.Env, +zv: F64, +tw: U64, +tp: U64, +nd: U64) -> NR:
  match ok:
    case False{}: bl_refuse(BA.rl_go(False{}), "blade", nd)
    case True{}:
      +ss = BA.secs_of(nas, e)
      bl_dg(BA.secs_dg_ok(ss), nas, ss, zv, tw, tp, nd)

def bl_zv(+fin: Bool, +secs: List<&2, U64>, +zv: F64, +tw: U64, +tp: U64, +e: X.Env, +nd: U64,
    +ns: List<&2, Node>) -> NR:
  match fin:
    case False{}: bl_refuse(BA.fin_go(False{}), "blade", nd)
    case True{}: bl_secs(bl_nas_ok_go(ns, secs), bl_nas_go(ns, secs), e, zv, tw, tp, nd)

def bl_tp(+ok: Bool, +secs: List<&2, U64>, +z: X.Xp, +tw: U64, +tp: U64, +e: X.Env, +nd: U64,
    +ns: List<&2, Node>) -> NR:
  match ok:
    case False{}: bl_refuse(BA.tp_go(False{}, tp), "blade", nd)
    case True{}:
      +zv = X.xp_ev(z, e)
      bl_zv(Bool.and(T.is_finite(zv), F64.is_lt(0.0f64, zv)), secs, zv, tw, tp, e, nd, ns)

def bl_tw(+ok: Bool, +secs: List<&2, U64>, +z: X.Xp, +tw: U64, +tp: U64, +e: X.Env, +nd: U64,
    +ns: List<&2, Node>) -> NR:
  match ok:
    case False{}: bl_refuse(BA.tw_go(False{}, tw), "blade", nd)
    case True{}: bl_tp(BA.tp_ok(tp), secs, z, tw, tp, e, nd, ns)

def bl_ns(+ok: Bool, +secs: List<&2, U64>, +z: X.Xp, +tw: U64, +tp: U64, +e: X.Env, +nd: U64,
    +ns: List<&2, Node>) -> NR:
  match ok:
    case False{}: bl_refuse(BA.ns_go(False{}), "blade", nd)
    case True{}: bl_tw(BA.tw_ok(tw), secs, z, tw, tp, e, nd, ns)

def sk_xy(xs: List<&2, X.Xp>, +e: X.Env) -> List<&2, V.Vec2>:
  match xs:
    case []: []
    case x <> t:
      match t:
        case []: []
        case y <> u: V.V2{X.xp_ev(x, e), X.xp_ev(y, e)} <> sk_xy(u, e)

def sk_rs(rs: List<&2, List<&2, X.Xp>>, +e: X.Env) -> List<&2, List<&2, V.Vec2>>:
  match rs:
    case []: []
    case r <> t: sk_xy(r, e) <> sk_rs(t, e)

def sk_f(xs: List<&2, X.Xp>, +i: Nat, +e: X.Env) -> F64:
  match xs:
    case []: 0.0f64
    case x <> t:
      match i:
        case 0n: X.xp_ev(x, e)
        case 1n+j: sk_f(t, j, e)

def sk_fr(+xs: List<&2, X.Xp>, +e: X.Env) -> SK.Fr:
  SK.Fr{V.Pt{sk_f(xs, 0n, e), sk_f(xs, 1n, e), sk_f(xs, 2n, e)}, V.Dr{sk_f(xs, 3n, e), sk_f(xs, 4n, e), sk_f(xs, 5n, e)},
    V.Dr{sk_f(xs, 6n, e), sk_f(xs, 7n, e), sk_f(xs, 8n, e)}, sk_f(xs, 9n, e)}

def sk_na(+a: BA.NA, +e: X.Env) -> List<&2, List<&2, V.Vec2>>:
  BA.NA{+m, +p, +t, +c, +n} = a
  SK.naca_runs(m, p, t, X.xp_ev(c, e), Nat.max(4n, U64.to_nat(n)))

def sk_src(nn: Bool, +s: SkS, +e: X.Env, +ns: List<&2, Node>) -> List<&2, List<&2, V.Vec2>>:
  match nn:
    case True{}:
      SkS{+src, rs, fr} = s
      sk_na(bl_na(nd_op(ns, src)), e)
    case False{}:
      SkS{src, +rs, fr} = s
      sk_rs(rs, e)

def sk_sc(+s: SkS, +e: X.Env, +ns: List<&2, Node>) -> SK.Sc:
  SkS{+src, +rs, +fr} = s
  +f = sk_fr(fr, e)
  SK.Sc{(sk_src(Bool.not(U64.is_eq(src, 0u64)), SkS{src, rs, fr}, e, ns)), f}

def sk_scs(ss: List<&2, SkS>, +e: X.Env, +ns: List<&2, Node>) -> List<&2, SK.Sc>:
  match ss:
    case []: []
    case +s <> t: sk_sc(s, e, ns) <> sk_scs(t, e, ns)

def sk_one_ok(len_ok: Bool, +src: U64, +ns: List<&2, Node>) -> Bool:
  match len_ok:
    case False{}: False{}
    case True{}:
      match src:
        case 0u64: True{}
        case _: bl_is_na(nd_op(ns, src))

def sk_src_ok_zz(ss: List<&2, SkS>, zz: Bool, +ns: List<&2, Node>) -> Bool:
  match ss:
    case []: zz
    case SkS{+src, rs, +fr} <> t:
      match zz:
        case False{}: False{}
        case True{}: sk_src_ok_zz(t, sk_one_ok(Nat.is_eq(List.length(&2, X.Xp, fr), 10n), src, ns), ns)

def sk_src_ok(ss: List<&2, SkS>, +ns: List<&2, Node>) -> Bool:
  sk_src_ok_zz(ss, True{}, ns)

def ck_a(+c: SC.Ck) -> Nat:
  SC.Ck{ok, +a, b} = c
  a

def ck_b(+c: SC.Ck) -> Nat:
  SC.Ck{ok, a, +b} = c
  b

def sk_ckg(ok: Bool, +r: SK.SkR, +nd: U64) -> NR:
  match ok:
    case True{}: sk_mesh(mesh_go(SK.skr_bt(r), I.imid(SK.skr_vol(r)), "skin", [], ""), SK.skr_vol(r), SK.skr_ar(r))
    case False{}:
      nr_err(T.F_uncertain{}, "skin", "node " ++ U64.show(nd),
        "skin-self-intersection-uncertain: faces " ++ Nat.show(ck_a(SK.skr_ck(r))) ++ " and " ++ Nat.show(ck_b(SK.skr_ck(r))) ++ " could not be certified apart",
        "space the sections further apart, reduce twist between sections, or add sections")

def sk_ck(+r: SK.SkR, +nd: U64) -> NR:
  sk_ckg(SK.ck_ok(SK.skr_ck(r)), r, nd)

def sk_go(ok: Bool, +cs: List<&2, SK.Sc>, +nd: U64) -> NR:
  match ok:
    case False{}: nr_err(T.F_unsupported{}, "skin", "node " ++ U64.show(nd),
      "skin-sections-incompatible: every section needs the same runs with the same point counts (2 or more each)",
      "give every section the same run structure, or use naca4 sections with the same point count")
    case True{}: sk_ck(SK.sk_run(cs, nd), nd)

def sk_srcs(ok: Bool, +ss: List<&2, SkS>, +e: X.Env, +nd: U64, +ns: List<&2, Node>) -> NR:
  match ok:
    case False{}: nr_err(T.F_invalid{}, "skin", "node " ++ U64.show(nd),
      "skin-section-invalid: a section names a node that is not naca4, or its frame is not 10 numbers",
      "use (sec (naca N) (frame ox oy oz ux uy uz vx vy vz s)) or (sec (run x y ...) ... (frame ...))")
    case True{}:
      +cs = sk_scs(ss, e, ns)
      sk_go(SK.sk_ok(cs), cs, nd)

def op_skin(+ss: List<&2, SkS>, +e: X.Env, +nd: U64, +ns: List<&2, Node>) -> NR:
  sk_srcs(sk_src_ok(ss, ns), ss, e, nd, ns)

def op_blade(+secs: List<&2, U64>, +z: X.Xp, +tw: U64, +tp: U64, +e: X.Env, +nd: U64,
    +ns: List<&2, Node>) -> NR:
  bl_ns(BA.ns_ok(List.length(&2, U64, secs)), secs, z, tw, tp, e, nd, ns)

def bl_bo(o: Op, +ns: List<&2, Node>) -> BA.BO:
  match o:
    case O_blade{+secs, z, tw, tp}:
      Bool.pick(BA.BO, bl_nas_ok_go(ns, secs), BA.BO_bd{bl_nas_go(ns, secs), z, tw, tp}, BA.BO_bad{})
    case _: BA.BO_bad{}

def bl_chain(+ns: List<&2, Node>, +id: U64) -> BA.BO:
  bl_bo(nd_op(ns, id), ns)

def sharp(+d: Ms, +w: Ms) -> Bool:
  +lo = I.i_lo(ms_vol(d))
  +hi = I.i_hi(ms_vol(d))
  Bool.and(Bool.and(T.is_finite(lo), T.is_finite(hi)), Bool.and(F64.is_lt(0.0f64, lo), Bool.and(F64.is_le(hi, F64.mul(1.000001f64, I.i_hi(ms_vol(w)))),
    F64.is_le(F64.sub(hi, lo), F64.mul(1.0e-3f64, hi)))))

def blob_best(+d: Ms, +w: Ms) -> Ms:
  Bool.pick(Ms, sharp(d, w), d, w)

def op_blob_ms(+w: Bool, +ir: BL.IR, +b: Ty.Brep, +nd: U64) -> NR:
  match w:
    case False{}: bad("import", "node " ++ U64.show(nd), BL.ir_why(ir), "re-import the STEP file")
    case True{}: NR_ok{Bd{[], b, blob_fns(BL.lc_nf(BL.im_ct(BL.ir_m(ir))), nd), pl_id(), [],
      Xb{blob_best(ms_div(b), blob_ms(ir)) <> [], 0n, False{}, "import:step", [], [], []}}, Fx{M_same{}, 0n, 0n, 0n, 0n}}

def op_blob_go(+ir: BL.IR, +b: Ty.Brep, +nd: U64) -> NR:
  op_blob_ms(BL.ir_ok_of(ir), ir, b, nd)

def op_blob_ck(+t: Ty.TRes, +b: Ty.Brep, +nd: U64) -> NR:
  match t:
    case Ty.Tok{v}: op_blob_go(BL.imp_ms(b), b, nd)
    case Ty.Terr{k}: bad("import", "node " ++ U64.show(nd),
      "import-validation-failed at brep stage " ++ stage_why(stage_of(b, fuel_of(b))), "re-import the STEP file")

def op_blob_pay(+w: Bool, +pr: BL.PR, +nd: U64) -> NR:
  match w:
    case False{}: bad("import", "node " ++ U64.show(nd), BL.pr_why(pr), "re-import the STEP file")
    case True{}:
      +b = BL.pr_b(pr)
      op_blob_ck(B4.brep_checked(b, Ty.P_manifold_solid{}, fuel_of(b)), b, nd)

def op_blob_fmt(+w: Bool, +payload: String, +nd: U64) -> NR:
  match w:
    case False{}: bad("import", "node " ++ U64.show(nd), "import-format-unknown", "use format 1 payloads")
    case True{}:
      +pr = BL.pay_brep(payload)
      op_blob_pay(BL.pr_ok_of(pr), pr, nd)

def op_blob(+fmt: U64, +payload: String, +nd: U64) -> NR:
  op_blob_fmt(U64.is_eq(fmt, 1u64), payload, nd)

def pl_pt(+p: V.Point, +pl: Pl) -> V.Point:
  Pl{m, +tx, +ty, +tz, mi, ti} = pl
  +v = m3_ap(m, V.pt_x(p), V.pt_y(p), V.pt_z(p))
  V.Pt{F64.add(f_nth(v, 0n), tx), F64.add(f_nth(v, 1n), ty), F64.add(f_nth(v, 2n), tz)}

def tl_of(+br: Ty.Brep) -> B.Tb<&2, Ty.Loop>:
  B.tb_of(Ty.Loop, Ty.brep_lps(br), Ty.Lp{0u64, [], Ty.LK_outer{}})

def tc_of(+br: Ty.Brep) -> B.Tb<&2, Ty.Coedge>:
  B.tb_of(Ty.Coedge, Ty.brep_ces(br), Ty.Ce{0u64, Ty.HE{0n, 0u64}, True{}, G.GV_f{0.0f64}})

def te_of(+br: Ty.Brep) -> B.Tb<&2, Ty.Edge>:
  B.tb_of(Ty.Edge, Ty.brep_es(br), Ty.Ed{0u64, Ty.HV{0n, 0u64}, Ty.HV{0n, 0u64}, Ty.EK_degenerate{}})

def tv_of(+br: Ty.Brep) -> B.Tb<&2, Ty.Vertex>:
  B.tb_of(Ty.Vertex, Ty.brep_vs(br), Ty.Vx{0u64, V.Pt{0.0f64, 0.0f64, 0.0f64}})

def vpt(+tv: B.Tb<&2, Ty.Vertex>, +h: Ty.HVertex, +pl: Pl) -> V.Point:
  pl_pt(Ty.vx_p(B.tb_get(Ty.Vertex, tv, U32.from_nat(Ty.hv_idx(h)))), pl)

def v2_add(+acc: V.Vec2, +d: F64) -> V.Vec2:
  V.V2{F64.min(V.v2_x(acc), d), F64.max(V.v2_y(acc), d)}

def ext0() -> V.Vec2:
  V.V2{1.0e300f64, F64.neg(1.0e300f64)}

def ces_ext(hs: List<&2, Ty.HCoedge>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>, +pl: Pl, +o: V.Point, +d: V.Dir, +acc: V.Vec2) -> V.Vec2:
  match hs:
    case []: acc
    case +h <> +t:
      +ed = B.tb_get(Ty.Edge, te, U32.from_nat(Ty.he_idx(Ty.ce_edge(B.tb_get(Ty.Coedge, tc, U32.from_nat(Ty.hc_idx(h)))))))
      ces_ext(t, tc, te, tv, pl, o, d, v2_add(v2_add(acc, pdot(o, vpt(tv, Ty.ed_v0(ed), pl), d)), pdot(o, vpt(tv, Ty.ed_v1(ed), pl), d)))

def lps_ext(ls: List<&2, Ty.HLoop>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>, +pl: Pl, +o: V.Point, +d: V.Dir, +acc: V.Vec2) -> V.Vec2:
  match ls:
    case []: acc
    case +l <> +t: lps_ext(t, tl, tc, te, tv, pl, o, d, ces_ext(Ty.lp_ces(B.tb_get(Ty.Loop, tl, U32.from_nat(Ty.hlp_idx(l)))), tc, te, tv, pl, o, d, acc))

def fa_ext(+br: Ty.Brep, +f: Ty.Face, +o: V.Point, +d: V.Dir) -> V.Vec2:
  Ty.Fa{g, sf, +ls, same, slv, sla} = f
  lps_ext(ls, tl_of(br), tc_of(br), te_of(br), tv_of(br), pl_id(), o, d, ext0())

def hs_ser(+c: String) -> Nat:
  Bool.pick(Nat, String.eq(c, "fine"), 2n, Bool.pick(Nat, Bool.or(String.is_empty(c), String.eq(c, "medium")), 3n,
    Bool.pick(Nat, String.eq(c, "coarse"), 4n, 99n)))

def hs_series(+c: String) -> String:
  Bool.pick(String, String.is_empty(c), "medium", c)

def hs_cls(+c: String) -> String:
  Bool.pick(String, String.is_empty(c), "6H", c)

def hs_cls_ok(+c: String) -> Bool:
  Bool.or(String.is_empty(c), Bool.or(String.eq(c, "5H"), Bool.or(String.eq(c, "6H"), Bool.or(String.eq(c, "7H"), String.eq(c, "6G")))))

def hs_kind(+k: U64) -> String:
  Bool.pick(String, U64.is_eq(k, 0u64), "hole", Bool.pick(String, U64.is_eq(k, 1u64), "clearance",
    Bool.pick(String, U64.is_eq(k, 2u64), "counterbore", Bool.pick(String, U64.is_eq(k, 3u64), "countersink", Bool.pick(String, U64.is_eq(k, 6u64), "dbore", Bool.pick(String, U64.is_eq(k, 7u64), "insert", "tapped"))))))

def hs_col(+k: U64) -> Nat:
  Bool.pick(Nat, U64.is_eq(k, 2u64), 8n, Bool.pick(Nat, U64.is_eq(k, 3u64), 12n, 5n))

def hs_has(+k: U64, +sz: String) -> Bool:
  +v = SD.fv(SD.fa(sz), hs_col(k))
  Bool.or(U64.is_eq(k, 1u64), F64.is_eq(v, v))

def db_d(+sz: String) -> F64:
  +m = NU.dec(String.drop(sz, 1n))
  Bool.pick(F64, Bool.and(String.starts_with(sz, "D"), NU.is_some(m)), NU.some_v(m), F64.nan())

def db_row(+sz: String) -> List<&2, F64>:
  SD.row("shaft_flat", db_d(sz))

def db_ok(+sz: String) -> Bool:
  +d = db_d(sz)
  Bool.and(F64.is_eq(d, d), SD.row_ok(db_row(sz)))

def db_h(+sz: String) -> F64:
  SD.fv_go(db_row(sz), 2n)

def in_d(+sz: String) -> F64:
  +m = NU.dec(String.drop(sz, 1n))
  Bool.pick(F64, Bool.and(String.starts_with(sz, "M"), NU.is_some(m)), NU.some_v(m), F64.nan())

def in_row(+sz: String) -> List<&2, F64>:
  SD.row("heatset_insert", in_d(sz))

def in_ok(+sz: String) -> Bool:
  +d = in_d(sz)
  Bool.and(F64.is_eq(d, d), SD.row_ok(in_row(sz)))

def hs_code(+h: Hs) -> U64:
  Hs{+k, +sz, +cls, x, y, r} = h
  Bool.pick(U64, U64.is_eq(k, 0u64), 0u64,
  Bool.pick(U64, U64.is_eq(k, 9u64), 1u64,
  Bool.pick(U64, U64.is_eq(k, 6u64), Bool.pick(U64, db_ok(sz), 0u64, 6u64),
  Bool.pick(U64, U64.is_eq(k, 7u64), Bool.pick(U64, in_ok(sz), 0u64, 7u64),
  Bool.pick(U64, Bool.not(SD.fa_ok(sz)), 2u64,
  Bool.pick(U64, Bool.and(U64.is_lt(k, 4u64), Nat.is_eq(hs_ser(cls), 99n)), 3u64,
  Bool.pick(U64, Bool.and(U64.is_lt(3u64, k), Bool.not(hs_cls_ok(cls))), 4u64,
  Bool.pick(U64, Bool.not(hs_has(k, sz)), 5u64, 0u64))))))))

type Hb is Data:
  Hb{ c: U64, h: Hs }

def hb_go_zz(hs: List<&2, Hs>, done: Bool, +acc: Hb) -> Hb:
  match hs:
    case []: acc
    case +h <> +t:
      match done:
        case True{}: acc
        case False{}:
          +c = hs_code(h)
          +bad = Bool.not(U64.is_eq(c, 0u64))
          hb_go_zz(t, bad, Bool.pick(Hb, bad, Hb{c, h}, acc))

def hb_go(hs: List<&2, Hs>) -> Hb:
  hb_go_zz(hs, False{}, Hb{0u64, Hs{0u64, "", "", xk(0.0f64), xk(0.0f64), xk(0.0f64)}})

def hs_bore(+h: Hs, +e: X.Env) -> F64:
  Hs{+k, +sz, +cls, x, y, +r} = h
  Bool.pick(F64, U64.is_eq(k, 0u64), X.xp_ev(r, e), Bool.pick(F64, U64.is_eq(k, 6u64), F64.add(F64.mul(0.5f64, db_d(sz)), X.xp_ev(r, e)), Bool.pick(F64, U64.is_eq(k, 7u64), F64.mul(0.5f64, SD.fv_go(in_row(sz), 2n)),
    F64.mul(0.5f64, SD.fv(SD.fa(sz), Bool.pick(Nat, U64.is_lt(3u64, k), 5n, hs_ser(cls)))))))

def db_rg2(+sn: GR.Sn, +sx: F64, +sy: F64, +ex: F64, +ey: F64) -> F.Region:
  GR.Sn{+ok, +cx, +cy, +r, +qx, +qy} = sn
  F.Rg{F.L_path{xk(sx), xk(sy), [F.S_line{xk(ex), xk(ey)}, F.S_arc{xk(cx), xk(cy), xk(r), xk(sx), xk(sy), True{}}]}, []}

def db_rg(+x: F64, +y: F64, +rb: F64, +f: F64) -> F.Region:
  +s = F64.sqrt(F64.sub(F64.mul(rb, rb), F64.mul(f, f)))
  +sx = F64.add(x, f)
  +sy = F64.sub(y, s)
  +ey = F64.add(y, s)
  db_rg2(GR.snap_f(True{}, GR.Ar{sx, ey, sx, sy, x, y, rb, False{}}), sx, sy, sx, ey)

def hs_rg1(db: Bool, +h: Hs, +e: X.Env) -> F.Region:
  match db:
    case True{}:
      Hs{k, +sz, cls, +x, +y, +r} = h
      db_rg(X.xp_ev(x, e), X.xp_ev(y, e), hs_bore(h, e), F64.add(F64.sub(F64.mul(0.5f64, db_d(sz)), db_h(sz)), X.xp_ev(r, e)))
    case False{}:
      Hs{k, sz, cls, +x, +y, r} = h
      F.Rg{F.L_circ{x, y, xk(hs_bore(h, e))}, []}

def hs_isdb(+h: Hs) -> Bool:
  Hs{+k, sz, cls, x, y, r} = h
  U64.is_eq(k, 6u64)

def hs_rgs(hs: List<&2, Hs>, +e: X.Env) -> List<&2, F.Region>:
  match hs:
    case []: []
    case +h <> +t:
      hs_rg1(hs_isdb(h), h, e) <> hs_rgs(t, e)

def hs_bad(+c: U64, +h: Hs, +nd: U64) -> NR:
  Hs{+k, +sz, +cls, x, y, r} = h
  +l = "node " ++ U64.show(nd)
  Bool.pick(NR, U64.is_eq(c, 7u64), bad("holes", l, "std-insert-unknown: " ++ sz, "write (insert M3 X Y) for a heat-set insert with a kernel record: M3"),
  Bool.pick(NR, U64.is_eq(c, 6u64), bad("holes", l, "std-dbore-shaft-unknown: " ++ sz,
      "write (dbore Dd X Y [ALLOWANCE]) for a MISUMI rotary shaft of diameter d with the FC set-screw flat: d over 2.5 up to 40, or 50"),
  Bool.pick(NR, U64.is_eq(c, 1u64), bad("holes", l, "std-kind-unknown: " ++ sz,
      "kinds: hole, clearance, counterbore, countersink, tapped; write (KIND SIZE [SERIES|CLASS] X Y) or (hole X Y R)"),
  Bool.pick(NR, U64.is_eq(c, 2u64), bad("holes", l, "std-size-unknown: " ++ sz, "sizes with records: " ++ SD.sizes()),
  Bool.pick(NR, U64.is_eq(c, 3u64), bad("holes", l, "std-series-unknown: " ++ cls, "use fine, medium or coarse (ISO 273)"),
  Bool.pick(NR, U64.is_eq(c, 4u64), bad("holes", l, "std-class-unknown: " ++ cls, "use an internal class: 5H, 6H, 7H or 6G"),
    bad("holes", l, "std-no-record: " ++ hs_kind(k) ++ " " ++ sz, "sizes with a " ++ hs_kind(k) ++ " record: " ++ SD.sizes_with(hs_col(k)))))))))

def hs_cb(r: NR, +sz: String, +cd: F64, +ct: F64) -> NR:
  match r:
    case NR_ok{+b, fx}: NR_ok{b, fx}
    case NR_err{k, d}:
      Dg{+w, +l, +y, f} = d
      NR_err{k, Dg{w, l, "counterbore " ++ sz ++ " (DIN 974-1 " ++ NU.f_show(cd) ++ " x " ++ NU.f_show(ct) ++ " deep): " ++ y,
        "the counterbore for an ISO 4762 " ++ sz ++ " head is " ++ NU.f_show(ct) ++ " deep; use a smaller size or a part thicker than " ++ NU.f_show(ct)}}

def hs_loc_of(+cell: Bool, +fr: FR, +x: F64, +y: F64) -> V.Vec2:
  +o = fr_o(fr)
  +u = fr_u(fr)
  +w = fr_w(fr)
  +dx = F64.sub(x, V.pt_x(o))
  +dy = F64.sub(y, V.pt_y(o))
  Bool.pick(V.Vec2, cell, V.V2{F64.add(F64.mul(dx, V.dr_x(u)), F64.mul(dy, V.dr_y(u))), F64.add(F64.mul(dx, V.dr_x(w)), F64.mul(dy, V.dr_y(w)))},
    V.V2{x, y})

def hs_cbo(+bi: Body, +h: Hs, +nm: String, +fr: FR, +cell: Bool, +off: Nat, +e: X.Env, +nd: U64) -> NR:
  Hs{k, +sz, cls, +x, +y, r} = h
  +a = SD.fa(sz)
  +cd = SD.fv(a, 8n)
  +ct = SD.fv(a, 9n)
  +q = hs_loc_of(cell, fr, X.xp_ev(x, e), X.xp_ev(y, e))
  hs_cb(op_feat_nm_k(off, 2u64, bi, nm, [F.Rg{F.L_circ{xk(V.v2_x(q)), xk(V.v2_y(q)), xk(F64.mul(0.5f64, cd))}, []}], xk(ct), False{}, e, nd), sz, cd, ct)

def hs_csk(+bi: Body, +h: Hs, +nm: String, +fr: FR, +cell: Bool, +off: Nat, +e: X.Env, +nd: U64) -> NR:
  Hs{k, +sz, cls, +x, +y, r} = h
  +rb = hs_bore(h, e)
  +q = hs_loc_of(cell, fr, X.xp_ev(x, e), X.xp_ev(y, e))
  op_echamf_k(off, bi, Sel{0u64, 0n, 0u64, nm}, xk(V.v2_x(q)), xk(V.v2_y(q)), xk(rb), xk(F64.sub(F64.mul(0.5f64, SD.fv(SD.fa(sz), 12n)), rb)), False{}, e, nd, True{})

def hs_step(k: U64, +bi: Body, +fx: Fx, +h: Hs, +nm: String, +fr: FR, +cell: Bool, +off: Nat, +e: X.Env, +nd: U64) -> NR:
  match k:
    case 2u64: hs_cbo(bi, h, nm, fr, cell, off, e, nd)
    case _: NR_ok{bi, fx}

def hs_next(r: NR, +h: Hs, +nm: String, +fr: FR, +cell: Bool, +off: Nat, +e: X.Env, +nd: U64) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+bi, fx}:
      Hs{+k, sz, cls, x, y, rr} = h
      hs_step(k, bi, fx, h, nm, fr, cell, off, e, nd)

def hs_fold(hs: List<&2, Hs>, +r: NR, +nm: String, +fr: FR, +cell: Bool, +off: Nat, +e: X.Env, +nd: U64) -> NR:
  match hs:
    case []: r
    case +h <> +t: hs_fold(t, hs_next(r, h, nm, fr, cell, off, e, nd), nm, fr, cell, Nat.add(off, 1n), e, nd)

type Tz is Data:
  Tz_no{}
  Tz_r{ r: NR }

def tz_un(a: NR, t: NR, +nd: U64) -> NR:
  match a:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+ab, fa}:
      match t:
        case NR_err{k2, d2}: NR_err{k2, d2}
        case NR_ok{+tb, ft}: bool_nr(B8.run(B8.tag_union(), bool_in(ab), bool_in(tb), nd, 0u64, 0u64, False{}), ab, tb)

def tz_add(acc: Tz, +t: NR, +nd: U64) -> Tz:
  match acc:
    case Tz_no{}: Tz_r{t}
    case Tz_r{+a}: Tz_r{tz_un(a, t, nd)}

def ck_one(is3: Bool, +h: Hs, +bi: Body, +nm: String, +fr: FR, +cell: Bool, +off: Nat, +e: X.Env, +nd: U64, +acc: Tz) -> Tz:
  match is3:
    case False{}: acc
    case True{}: tz_add(acc, hs_csk(bi, h, nm, fr, cell, off, e, nd), nd)

def ck_tools(hs: List<&2, Hs>, +bi: Body, +nm: String, +fr: FR, +cell: Bool, +off: Nat, +e: X.Env, +nd: U64, +acc: Tz) -> Tz:
  match hs:
    case []: acc
    case +h <> t:
      Hs{+k, sz, cls, x, y, r} = h
      ck_tools(t, bi, nm, fr, cell, Nat.add(off, 1n), e, nd, ck_one(U64.is_eq(k, 3u64), h, bi, nm, fr, cell, off, e, nd, acc))

def ck_fin2(r: NR, +bi: Body, +nd: U64) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+t, ft}: bool_nr(B8.run(B8.tag_diff(), bool_in(bi), bool_in(t), nd, 0u64, 0u64, False{}), bi, t)

def ck_fin(tz: Tz, +bi: Body, +fx: Fx, +nd: U64) -> NR:
  match tz:
    case Tz_no{}: NR_ok{bi, fx}
    case Tz_r{+r}: ck_fin2(r, bi, nd)

def hs_ck(r: NR, +hs: List<&2, Hs>, +nm: String, +fr: FR, +cell: Bool, +off: Nat, +e: X.Env, +nd: U64) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+bi, +fx}: ck_fin(ck_tools(hs, bi, nm, fr, cell, off, e, nd, Tz_no{}), bi, fx, nd)

def sel_name(+b: Body, +s: Sel, +base: U64) -> String:
  Sel{+snd, +sk, +side, +nm} = s
  +ds = BD.cds_of(bd_cells(b))
  +ix = find_cell(ds, snd, sk, base)
  +o = BD.cd_c(B.tb_get(BD.Cd, B.tb_of(BD.Cd, ds, BD.cd_pad()), U32.from_nat(Nat.sub(ix, 1n))))
  Bool.pick(String, String.is_empty(nm), cell_nm(o, side), nm)

def pl_dir(+d: V.Dir, +pl: Pl) -> V.Dir:
  Pl{+m, tx, ty, tz, mi, ti} = pl
  +v = m3_ap(m, V.dr_x(d), V.dr_y(d), V.dr_z(d))
  V.Dr{f_nth(v, 0n), f_nth(v, 1n), f_nth(v, 2n)}

def dlen3(+d: V.Dir) -> F64:
  F64.sqrt(F64.add(F64.add(F64.mul(V.dr_x(d), V.dr_x(d)), F64.mul(V.dr_y(d), V.dr_y(d))), F64.mul(V.dr_z(d), V.dr_z(d))))

def psub3(+a: V.Point, +b: V.Point) -> V.Dir:
  V.Dr{F64.sub(V.pt_x(a), V.pt_x(b)), F64.sub(V.pt_y(a), V.pt_y(b)), F64.sub(V.pt_z(a), V.pt_z(b))}

def cyl_hit(s: G.GVal, +pl: Pl, +p: V.Point, +n: V.Dir, +r: F64) -> Bool:
  match s:
    case G.GV_cy{w}:
      G.Cy{+o, +a, +rr} = w
      +aw = pl_dir(a, pl)
      +sc = F64.mul(1.0e-9f64, F64.add(1.0f64, dlen3(psub3(p, V.Pt{0.0f64, 0.0f64, 0.0f64}))))
      Bool.and(F64.is_le(F64.abs(F64.sub(rr, r)), F64.mul(1.0e-9f64, F64.add(1.0f64, r))),
        Bool.and(F64.is_le(dlen3(dcross(aw, n)), F64.mul(1.0e-9f64, dlen3(aw))), F64.is_le(dlen3(dcross(psub3(p, pl_pt(o, pl)), aw)), F64.mul(sc, dlen3(aw)))))
    case _: False{}

def cyls_has_zz(fas: List<&2, Ty.Face>, zz: Bool, +pl: Pl, +p: V.Point, +n: V.Dir, +r: F64) -> Bool:
  match fas:
    case []: zz
    case Ty.Fa{g, +sf, ls, same, slv, sla} <> +t:
      match zz:
        case True{}: True{}
        case False{}: cyls_has_zz(t, cyl_hit(sf, pl, p, n, r), pl, p, n, r)

def cyls_has(fas: List<&2, Ty.Face>, +pl: Pl, +p: V.Point, +n: V.Dir, +r: F64) -> Bool:
  cyls_has_zz(fas, False{}, pl, p, n, r)

def hs_miss_one(+h: Hs, +rb: Body, +b: Body, +fr: FR, +cell: Bool, +e: X.Env) -> Bool:
  Hs{k, sz, cls, +x, +y, r} = h
  +q = hs_loc_of(cell, fr, X.xp_ev(x, e), X.xp_ev(y, e))
  +p = pl_pt(fr_o(fr_at(fr, V.v2_x(q), V.v2_y(q))), bd_pl(b))
  Bool.not(cyls_has(Ty.brep_fas(bd_brep(rb)), bd_pl(rb), p, pl_dir(fr_n(fr), bd_pl(b)), hs_bore(h, e)))

def hs_miss_zz(hs: List<&2, Hs>, done: Bool, +acc: Hb, +rb: Body, +b: Body, +fr: FR, +cell: Bool, +e: X.Env) -> Hb:
  match hs:
    case []: acc
    case +h <> +t:
      match done:
        case True{}: acc
        case False{}:
          +miss = hs_miss_one(h, rb, b, fr, cell, e)
          hs_miss_zz(t, miss, Bool.pick(Hb, miss, Hb{1u64, h}, acc), rb, b, fr, cell, e)

def hs_miss(hs: List<&2, Hs>, +rb: Body, +b: Body, +fr: FR, +cell: Bool, +e: X.Env) -> Hb:
  hs_miss_zz(hs, False{}, Hb{0u64, Hs{0u64, "", "", xk(0.0f64), xk(0.0f64), xk(0.0f64)}}, rb, b, fr, cell, e)

def hs_gone(+x: Hb, +rb: Body, +fx: Fx, +e: X.Env, +nd: U64) -> NR:
  Hb{+c, +h} = x
  Hs{+k, +sz, cls, hx, hy, r} = h
  +a = SD.fa(sz)
  Bool.pick(NR, U64.is_eq(c, 0u64), NR_ok{rb, fx},
    bad("holes", "node " ++ U64.show(nd), "std-bore-consumed: the " ++ NU.f_show(F64.mul(2.0f64, hs_bore(h, e))) ++ " bore of " ++ hs_kind(k) ++ " " ++ sz ++
      Bool.pick(String, U64.is_eq(k, 2u64), " (DIN 974-1 counterbore " ++ NU.f_show(SD.fv(a, 8n)) ++ " x " ++ NU.f_show(SD.fv(a, 9n)) ++ " deep)",
        Bool.pick(String, U64.is_eq(k, 3u64), " (DIN 74 F countersink to " ++ NU.f_show(SD.fv(a, 12n)) ++ ")", "")) ++ " is not left in the part",
      "the part is too thin under this feature; use a smaller size or a thicker part"))

def hs_post(r: NR, +hs: List<&2, Hs>, +b: Body, +fr: FR, +cell: Bool, +e: X.Env, +nd: U64) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+rb, fx}: hs_gone(hs_miss(hs, rb, b, fr, cell, e), rb, fx, e, nd)

def hx_sf(s: G.GVal) -> Bool:
  match s:
    case G.GV_hx{w}: True{}
    case _: False{}

def hx_fa(+f: Ty.Face) -> Bool:
  Ty.Fa{g, +sf, ls, same, slv, sla} = f
  hx_sf(sf)

def hx_fas_zz(fs: List<&2, Ty.Face>, zz: Bool) -> Bool:
  match fs:
    case []: zz
    case +f <> +t:
      match zz:
        case True{}: True{}
        case False{}: hx_fas_zz(t, hx_fa(f))

def hx_fas(fs: List<&2, Ty.Face>) -> Bool:
  hx_fas_zz(fs, False{})

def has_hx(+b: Body) -> Bool:
  hx_fas(Ty.brep_fas(bd_brep(b)))

def bp_sf(s: G.GVal) -> Bool:
  match s:
    case G.GV_bp{w}: True{}
    case _: False{}

def bp_fa(+f: Ty.Face) -> Bool:
  Ty.Fa{g, +sf, ls, same, slv, sla} = f
  bp_sf(sf)

def bp_fas_zz(fs: List<&2, Ty.Face>, zz: Bool) -> Bool:
  match fs:
    case []: zz
    case +f <> +t:
      match zz:
        case True{}: True{}
        case False{}: bp_fas_zz(t, bp_fa(f))

def bp_fas(fs: List<&2, Ty.Face>) -> Bool:
  bp_fas_zz(fs, False{})

def has_bp(+b: Body) -> Bool:
  bp_fas(Ty.brep_fas(bd_brep(b)))

def hs_isk5(+h: Hs) -> Bool:
  Hs{+k, sz, cls, x, y, r} = h
  U64.is_eq(k, 5u64)

def hs_mods_zz(hs: List<&2, Hs>, zz: Bool) -> Bool:
  match hs:
    case []: zz
    case +h <> +t:
      match zz:
        case True{}: True{}
        case False{}: hs_mods_zz(t, hs_isk5(h))

def hs_mods(hs: List<&2, Hs>) -> Bool:
  hs_mods_zz(hs, False{})

type Cc2 is Data:
  Cc2{ ok: Bool, c: V.Point, u: V.Dir, r: F64, v: Nat, w: V.Dir }

def cc_bad() -> Cc2:
  Cc2{False{}, V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Dr{1.0f64, 0.0f64, 0.0f64}, 0.0f64, 0n, V.Dr{0.0f64, 0.0f64, 1.0f64}}

def cc_g(g: G.GVal, +closed: Bool, +vi: Nat) -> Cc2:
  match g:
    case G.GV_cc{cw}:
      G.Cc{+c, +u, +v, +r} = cw
      Cc2{closed, c, u, r, vi, dcross(u, v)}
    case _: cc_bad()

def cc_k(k: Ty.EdgeKind, +closed: Bool, +vi: Nat) -> Cc2:
  match k:
    case Ty.EK_curve{cv, d}: cc_g(cv, closed, vi)
    case _: cc_bad()

def cc_of(+e: Ty.Edge) -> Cc2:
  Ty.Ed{g, +v0, +v1, +k} = e
  cc_k(k, Nat.is_eq(Ty.hv_idx(v0), Ty.hv_idx(v1)), Ty.hv_idx(v0))

def cc_okv(+x: Cc2) -> Bool:
  Cc2{+ok, c, u, r, v, w} = x
  ok

def cc_c(+x: Cc2) -> V.Point:
  Cc2{ok, +c, u, r, v, w} = x
  c

def cc_u(+x: Cc2) -> V.Dir:
  Cc2{ok, c, +u, r, v, w} = x
  u

def cc_r(+x: Cc2) -> F64:
  Cc2{ok, c, u, +r, v, w} = x
  r

def cc_w(+x: Cc2) -> V.Dir:
  Cc2{ok, c, u, r, v, +w} = x
  w

def cc_ccw(+x: Cc2, +a: V.Dir) -> Bool:
  +w = cc_w(x)
  F64.is_lt(0.0f64, F64.add(F64.add(F64.mul(V.dr_x(w), V.dr_x(a)), F64.mul(V.dr_y(w), V.dr_y(a))), F64.mul(V.dr_z(w), V.dr_z(a))))

def cc_v(+x: Cc2) -> Nat:
  Cc2{ok, c, u, r, +v, w} = x
  v

type Bf is Data:
  Bf{ ok: Bool, fi: Nat, ea: Nat, eb: Nat, va: Nat, vb: Nat, o: V.Point, u: V.Dir, a: V.Dir, l: F64, ca: Bool, cb: Bool }

def bf_ok(+x: Bf) -> Bool:
  Bf{+ok, fi, ea, eb, va, vb, o, u, a, l, ca, cb} = x
  ok

def bf_l(+x: Bf) -> F64:
  Bf{ok, fi, ea, eb, va, vb, o, u, a, +l, ca, cb} = x
  l

def r_eq(+a: F64, +b: F64) -> Bool:
  F64.is_le(F64.abs(F64.sub(a, b)), F64.mul(1.0e-9f64, F64.add(1.0f64, F64.abs(b))))

def bf_mk(+fi: Nat, +ea: Nat, +eb: Nat, +ca: Cc2, +cb: Cc2, +a: V.Dir, +rb: F64, +ok0: Bool) -> Bf:
  +d = pdot(cc_c(ca), cc_c(cb), a)
  +lo = F64.is_lt(0.0f64, d)
  Bf{Bool.and(ok0, Bool.and(Bool.and(cc_okv(ca), cc_okv(cb)), Bool.and(r_eq(cc_r(ca), rb), r_eq(cc_r(cb), rb)))), fi,
    Bool.pick(Nat, lo, ea, eb), Bool.pick(Nat, lo, eb, ea), Bool.pick(Nat, lo, cc_v(ca), cc_v(cb)), Bool.pick(Nat, lo, cc_v(cb), cc_v(ca)),
    Bool.pick(V.Point, lo, cc_c(ca), cc_c(cb)), Bool.pick(V.Dir, lo, cc_u(ca), cc_u(cb)), a, F64.abs(d),
    Bool.pick(Bool, lo, cc_ccw(ca, a), cc_ccw(cb, a)), Bool.pick(Bool, lo, cc_ccw(cb, a), cc_ccw(ca, a))}

def hc_hd(xs: List<&2, Ty.HCoedge>) -> Ty.HCoedge:
  match xs:
    case []: Ty.HC{0n, 0u64}
    case h <> t: h

def hl_nth(xs: List<&2, Ty.HLoop>, +i: Nat) -> Ty.HLoop:
  match xs:
    case []: Ty.HL{0n, 0u64}
    case h <> t:
      match i:
        case 0n: h
        case 1n+j: hl_nth(t, j)

def ce_ed(+tc: B.Tb<&2, Ty.Coedge>, +h: Ty.HCoedge) -> Nat:
  Ty.he_idx(Ty.ce_edge(B.tb_get(Ty.Coedge, tc, U32.from_nat(Ty.hc_idx(h)))))

def lp_edge(+lp: Ty.Loop, +tc: B.Tb<&2, Ty.Coedge>) -> Nat:
  ce_ed(tc, hc_hd(Ty.lp_ces(lp)))

def lp_n(+lp: Ty.Loop) -> Nat:
  List.length(&2, Ty.HCoedge, Ty.lp_ces(lp))

def cs_has_zz(cs: List<&2, Ty.HCoedge>, zz: Bool, +tc: B.Tb<&2, Ty.Coedge>, +e: Nat) -> Bool:
  match cs:
    case []: zz
    case +h <> +t:
      match zz:
        case True{}: True{}
        case False{}: cs_has_zz(t, Nat.is_eq(ce_ed(tc, h), e), tc, e)

def cs_has(cs: List<&2, Ty.HCoedge>, +tc: B.Tb<&2, Ty.Coedge>, +e: Nat) -> Bool:
  cs_has_zz(cs, False{}, tc, e)

def lp_code(+lp: Ty.Loop, +tc: B.Tb<&2, Ty.Coedge>, +e: Nat) -> Nat:
  Bool.pick(Nat, cs_has(Ty.lp_ces(lp), tc, e), Bool.pick(Nat, Nat.is_eq(lp_n(lp), 1n), 1n, 100n), 0n)

def ls_code(ls: List<&2, Ty.HLoop>, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +e: Nat) -> Nat:
  match ls:
    case []: 0n
    case +h <> +t: Nat.add(lp_code(B.tb_get(Ty.Loop, tl, U32.from_nat(Ty.hlp_idx(h))), tc, e), ls_code(t, tl, tc, e))

def pl_perp(s: G.GVal, +a: V.Dir) -> Bool:
  match s:
    case G.GV_pl{w}:
      G.Pl{o, +u, +v} = w
      +n = dcross(u, v)
      F64.is_le(dlen3(dcross(n, a)), F64.mul(1.0e-9f64, dlen3(n)))
    case _: False{}

def fa_code(+f: Ty.Face, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +e: Nat, +a: V.Dir) -> Nat:
  Ty.Fa{g, +sf, +ls, same, slv, sla} = f
  +c = ls_code(ls, tl, tc, e)
  Bool.pick(Nat, Bool.or(Nat.is_eq(c, 0n), pl_perp(sf, a)), c, 100n)

def adj_go(fs: List<&2, Ty.Face>, +i: Nat, +fb: Nat, +e: Nat, +a: V.Dir, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>) -> Nat:
  match fs:
    case []: 0n
    case +f <> +t:
      +rest = adj_go(t, Nat.add(i, 1n), fb, e, a, tl, tc)
      Bool.pick(Nat, Nat.is_eq(i, fb), rest, Nat.add(fa_code(f, tl, tc, e, a), rest))

def bf_ed(+fi: Nat, +ea: Nat, +eb: Nat, +ok0: Bool, +a: V.Dir, +br: Ty.Brep, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +rb: F64) -> Bf:
  +fs = Ty.brep_fas(br)
  +te = te_of(br)
  bf_mk(fi, ea, eb, cc_of(B.tb_get(Ty.Edge, te, U32.from_nat(ea))), cc_of(B.tb_get(Ty.Edge, te, U32.from_nat(eb))), a, rb,
    Bool.and(Bool.and(ok0, Bool.not(Nat.is_eq(ea, eb))), Bool.and(Bool.and(Nat.is_eq(adj_go(fs, 0n, fi, ea, a, tl, tc), 1n), Nat.is_eq(adj_go(fs, 0n, fi, eb, a, tl, tc), 1n)),
      Nat.is_eq(List.length(&2, Ty.Solid, Ty.brep_sos(br)), 1n))))

def bf_lp(+fi: Nat, +la: Ty.Loop, +lb: Ty.Loop, +two: Bool, +a: V.Dir, +br: Ty.Brep, +tl: B.Tb<&2, Ty.Loop>, +rb: F64) -> Bf:
  +tc = tc_of(br)
  bf_ed(fi, lp_edge(la, tc), lp_edge(lb, tc), Bool.and(two, Bool.and(Nat.is_eq(lp_n(la), 1n), Nat.is_eq(lp_n(lb), 1n))), a, br, tl, tc, rb)

def bf_face(+fi: Nat, +ls: List<&2, Ty.HLoop>, +a: V.Dir, +br: Ty.Brep, +rb: F64) -> Bf:
  +tl = tl_of(br)
  bf_lp(fi, B.tb_get(Ty.Loop, tl, U32.from_nat(Ty.hlp_idx(hl_nth(ls, 0n)))), B.tb_get(Ty.Loop, tl, U32.from_nat(Ty.hlp_idx(hl_nth(ls, 1n)))),
    Nat.is_eq(List.length(&2, Ty.HLoop, ls), 2n), a, br, tl, rb)

def cy_ax(s: G.GVal) -> V.Dir:
  match s:
    case G.GV_cy{w}:
      G.Cy{o, +a, r} = w
      a
    case _: V.Dr{0.0f64, 0.0f64, 1.0f64}

def bf_fa(+fi: Nat, +f: Ty.Face, +br: Ty.Brep, +rb: F64) -> Bf:
  Ty.Fa{g, +sf, +ls, same, slv, sla} = f
  bf_face(fi, ls, cy_ax(sf), br, rb)

def cy_idx_zz(fs: List<&2, Ty.Face>, done: Bool, +i: Nat, +pl: Pl, +p: V.Point, +n: V.Dir, +r: F64) -> Nat:
  match fs:
    case []: i
    case Ty.Fa{g, +sf, ls, same, slv, sla} <> +t:
      match done:
        case True{}: i
        case False{}:
          +hit = cyl_hit(sf, pl, p, n, r)
          cy_idx_zz(t, hit, Bool.pick(Nat, hit, i, Nat.add(i, 1n)), pl, p, n, r)

def cy_idx(fs: List<&2, Ty.Face>, +i: Nat, +pl: Pl, +p: V.Point, +n: V.Dir, +r: F64) -> Nat:
  cy_idx_zz(fs, False{}, i, pl, p, n, r)

def bf_at(+fi: Nat, +br: Ty.Brep, +rb: F64) -> Bf:
  bf_fa(fi, fa_nth(Ty.brep_fas(br), fi), br, rb)

def bf_find(+b: Body, +p: V.Point, +n: V.Dir, +r: F64) -> Bf:
  +br = bd_brep(b)
  bf_at(cy_idx(Ty.brep_fas(br), 0n, bd_pl(b), p, n, r), br, r)

type Fq is Data:
  Fq{ k2: I.I, m2: I.I, rb: I.I, h: I.I }

def fq_g(+q: Fq, +s: F64) -> I.I:
  Fq{+k2, +m2, +rb, +h} = q
  I.isqrt(I.iadd(I.imul(k2, I.isq(I.iadd(rb, I.iscale(h, s)))), m2))

def fq_sum(n: Nat, +q: Fq, +i: F64, +off: F64, +acc: I.I) -> I.I:
  match n:
    case 0n: acc
    case 1n+j: fq_sum(j, q, F64.add(i, 1.0f64), off, I.iadd(acc, fq_g(q, F64.div(F64.add(i, off), 256.0f64))))

def fl_iv(+q: Fq) -> I.I:
  +mid = fq_sum(256n, q, 0.0f64, 0.5f64, I.ipt(0.0f64))
  +tr = I.iadd(fq_sum(255n, q, 1.0f64, 0.0f64, I.ipt(0.0f64)), I.iscale(I.iadd(fq_g(q, 0.0f64), fq_g(q, 1.0f64)), 0.5f64))
  I.I{F64.div(I.i_lo(mid), 256.0f64), F64.div(I.i_hi(tr), 256.0f64)}

type Tv is Data:
  Tv{ dv: I.I, da: I.I }

def tv_m1(+h: I.I, +rb: I.I, +w0: I.I, +w1: I.I) -> I.I:
  I.imul(h, I.iadd(I.imul(rb, I.iscale(I.iadd(w0, w1), 0.5f64)), I.imul(h, I.idiv(I.iadd(w0, I.iscale(w1, 2.0f64)), I.ipt(6.0f64)))))

def tv_mk(+dv: I.I, +pos: I.I, +neg: I.I) -> Tv:
  Tv{I.iwiden(dv, F64.mul(1.0e-12f64, I.i_hi(dv))), I.iwiden(I.isub(pos, neg), F64.mul(1.0e-12f64, F64.add(I.i_hi(pos), I.i_hi(neg))))}

def tv_band(+ext: Bool, +pp: F64, +rin: F64, +rout: F64, +win: F64, +wout: F64) -> I.I:
  I.iadd(I.iscale(I.ipt(rin), Bool.pick(F64, ext, win, F64.sub(pp, win))), I.iscale(I.ipt(rout), Bool.pick(F64, ext, F64.sub(pp, wout), wout)))

def tv_g2(+th: I.I, +fl: I.I, +bd: I.I, +cyl: I.I, +m1: I.I, +c: F64) -> Tv:
  tv_mk(I.imul(th, m1), I.imul(th, I.iadd(bd, I.iscale(fl, 2.0f64))), I.iadd(cyl, I.iscale(I.idiv(m1, I.ipt(c)), 2.0f64)))

def tv_fq(+rin: F64, +h: F64, +dz: F64, +c: F64) -> Fq:
  Fq{I.iadd(I.isq(I.ipt(h)), I.isq(I.ipt(dz))), I.imul(I.isq(I.ipt(c)), I.isq(I.ipt(h))), I.ipt(rin), I.ipt(h)}

def thr_ivh(+pp: F64, +rin: F64, +rout: F64, +win: F64, +wout: F64, +ext: Bool, +c: F64, +l: F64, +h: F64) -> Tv:
  tv_g2(I.idiv(I.ipt(l), I.ipt(c)), fl_iv(tv_fq(rin, h, F64.mul(0.5f64, F64.abs(F64.sub(win, wout))), c)), tv_band(ext, pp, rin, rout, win, wout),
    I.imul(I.iscale(I.pi_i(), 2.0f64), I.iscale(I.ipt(Bool.pick(F64, ext, rout, rin)), l)), tv_m1(I.ipt(h), I.ipt(rin), I.ipt(win), I.ipt(wout)), c)

def thr_ivg(+pp: F64, +rin: F64, +rout: F64, +win: F64, +wout: F64, +ext: Bool, +c: F64, +l: F64) -> Tv:
  thr_ivh(pp, rin, rout, win, wout, ext, c, l, F64.sub(rout, rin))

def thr_ms(+m: Ms, +g: Tv, +br: Ty.Brep) -> Ms:
  Ms{+vol, +area, +x0, +x1, +y0, +y1, +z0, +z1, nv, ne, nf, ns, gn, +lin} = m
  Tv{+dv, +da} = g
  +c = br_counts(br)
  Ms{I.isub(vol, dv), I.iadd(area, da), x0, x1, y0, y1, z0, z1, nth_n(c, 0n), nth_n(c, 1n), nth_n(c, 2n), nth_n(c, 5n), genus_of(br), lin}

def xb_thr(+x: Xb, +m: Ms) -> Xb:
  Xb{mx, +nc, bo, +pr, +dl, fk, sk} = x
  Xb{[m], nc, True{}, pr, dl, [], []}

def bd_unpl(+b: Body) -> Body:
  Bd{+cells, +brep, +fns, pl, +rv, +xb} = b
  Bd{cells, brep, fns, pl_id(), rv, xb}

def thr_body(+bi: Body, +bt: BD.Bt, +g: Tv) -> Body:
  BD.Bt{+br, +fns} = bt
  Bd{bd_cells(bi), br, fns, bd_pl(bi), [], xb_thr(bd_xb(bi), thr_ms(body_ms(bd_unpl(bi)), g, br))}

def fn_at(xs: List<&2, BD.Fn>, +i: Nat) -> BD.Fn:
  match xs:
    case []: BD.Fn{0u64, 0n, 0u64, 0n, 0n}
    case f <> t:
      match i:
        case 0n: f
        case 1n+j: fn_at(t, j)

def thr_mkx(+bi: Body, +x: Bf, +pp: F64, +fs: List<&2, HX.Fp>, +ext: Bool, +g: Tv) -> Body:
  Bf{ok, +fi, +ea, +eb, +va, +vb, +o, +u, +a, +l, +ca, +cb} = x
  thr_body(bi, HX.thread_bt(bd_brep(bi), bd_fns(bi), fi, HX.Ce2{ea, eb, ca, cb}, va, vb, HX.Tq{o, u, dcross(a, u), a, F64.div(pp, HX.two_pi()), l}, fs, fn_at(bd_fns(bi), fi), ext), g)

def thr_mk(+bi: Body, +x: Bf, +pp: F64, +rb: F64, +rr: F64) -> Body:
  thr_mkx(bi, x, pp, HX.fps_of(pp, rb, rr), False{}, thr_ivg(pp, rb, rr, HX.wb_of(pp, rb, rr), F64.mul(0.125f64, pp), False{}, F64.div(pp, HX.two_pi()), bf_l(x)))

def hs_wp(+cell: Bool, +fr: FR, +b: Body, +x: X.Xp, +y: X.Xp, +e: X.Env) -> V.Point:
  +q = hs_loc_of(cell, fr, X.xp_ev(x, e), X.xp_ev(y, e))
  pl_pt(fr_o(fr_at(fr, V.v2_x(q), V.v2_y(q))), bd_pl(b))

def prof_ok(+pp: F64, +rb: F64, +rr: F64) -> Bool:
  Bool.and(F64.is_lt(rb, rr), F64.is_lt(HX.wb_of(pp, rb, rr), pp))

def bore_one(k5: Bool, +h: Hs, +bi: Body, +b: Body, +fr: FR, +cell: Bool, +e: X.Env) -> Bool:
  match k5:
    case False{}: True{}
    case True{}:
      Hs{k, +sz, cls, +x, +y, r} = h
      +a = SD.fa(sz)
      +rb = hs_bore(h, e)
      Bool.and(prof_ok(SD.fv(a, 1n), rb, F64.mul(0.5f64, SD.fv(a, 0n))), bf_ok(bf_find(bi, hs_wp(cell, fr, b, x, y, e), pl_dir(fr_n(fr), bd_pl(b)), rb)))

def bore_bad_zz(hs: List<&2, Hs>, done: Bool, +acc: Hb, +bi: Body, +b: Body, +fr: FR, +cell: Bool, +e: X.Env) -> Hb:
  match hs:
    case []: acc
    case +h <> +t:
      match done:
        case True{}: acc
        case False{}:
          +bad = Bool.not(bore_one(hs_isk5(h), h, bi, b, fr, cell, e))
          bore_bad_zz(t, bad, Bool.pick(Hb, bad, Hb{1u64, h}, acc), bi, b, fr, cell, e)

def bore_bad(hs: List<&2, Hs>, +bi: Body, +b: Body, +fr: FR, +cell: Bool, +e: X.Env) -> Hb:
  bore_bad_zz(hs, False{}, Hb{0u64, Hs{0u64, "", "", xk(0.0f64), xk(0.0f64), xk(0.0f64)}}, bi, b, fr, cell, e)

def ring_rgs(hs: List<&2, Hs>, +fr: FR, +cell: Bool, +e: X.Env) -> List<&2, F.Region>:
  match hs:
    case []: []
    case +h <> +t:
      Hs{+k, +sz, cls, +x, +y, r} = h
      +q = hs_loc_of(cell, fr, X.xp_ev(x, e), X.xp_ev(y, e))
      +rest = ring_rgs(t, fr, cell, e)
      Bool.pick(List<&2, F.Region>, U64.is_eq(k, 5u64), F.Rg{F.L_circ{xk(V.v2_x(q)), xk(V.v2_y(q)), xk(F64.mul(0.5f64, SD.fv(SD.fa(sz), 0n)))}, []} <> rest, rest)

def ring_one(k5: Bool, +h: Hs, +bc: Body, +b: Body, +fr: FR, +cell: Bool, +e: X.Env) -> Bool:
  match k5:
    case False{}: True{}
    case True{}:
      Hs{k, +sz, cls, +x, +y, r} = h
      bf_ok(bf_find(bc, hs_wp(cell, fr, b, x, y, e), pl_dir(fr_n(fr), bd_pl(b)), F64.mul(0.5f64, SD.fv(SD.fa(sz), 0n))))

def rings_ok_zz(hs: List<&2, Hs>, zz: Bool, +bc: Body, +b: Body, +fr: FR, +cell: Bool, +e: X.Env) -> Bool:
  match hs:
    case []: zz
    case +h <> +t:
      match zz:
        case False{}: False{}
        case True{}: rings_ok_zz(t, ring_one(hs_isk5(h), h, bc, b, fr, cell, e), bc, b, fr, cell, e)

def rings_ok(hs: List<&2, Hs>, +bc: Body, +b: Body, +fr: FR, +cell: Bool, +e: X.Env) -> Bool:
  rings_ok_zz(hs, True{}, bc, b, fr, cell, e)

def cnt_eq(+a: List<&2, Nat>, +b: List<&2, Nat>) -> Bool:
  Bool.and(Bool.and(Nat.is_eq(nth_n(a, 0n), nth_n(b, 0n)), Bool.and(Nat.is_eq(nth_n(a, 1n), nth_n(b, 1n)), Nat.is_eq(nth_n(a, 2n), nth_n(b, 2n)))),
    Bool.and(Nat.is_eq(nth_n(a, 3n), nth_n(b, 3n)), Bool.and(Nat.is_eq(nth_n(a, 4n), nth_n(b, 4n)), Nat.is_eq(nth_n(a, 5n), nth_n(b, 5n)))))

def ring_ok(rc: NR, +hs: List<&2, Hs>, +b: Body, +fr: FR, +cell: Bool, +e: X.Env, +cn: List<&2, Nat>) -> Bool:
  match rc:
    case NR_err{k, dg}: False{}
    case NR_ok{+bc, fx}: Bool.and(cnt_eq(br_counts(bd_brep(bc)), cn), rings_ok(hs, bc, b, fr, cell, e))

def thr_fin(ok: Bool, +x: Bf, +bi: Body, +fx: Fx, +a: SD.Fa, +rb: F64, +nd: U64) -> NR:
  match ok:
    case True{}: NR_ok{thr_mk(bi, x, SD.fv(a, 1n), rb, F64.mul(0.5f64, SD.fv(a, 0n))), fx}
    case False{}: bad("holes", "node " ++ U64.show(nd), "thread-model-lost-bore: a bore that passed the checks was not found for its thread", "report this design; it is a kernel defect")

def thr_one(k5: Bool, +h: Hs, +bi: Body, +fx: Fx, +b: Body, +fr: FR, +cell: Bool, +e: X.Env, +nd: U64) -> NR:
  match k5:
    case False{}: NR_ok{bi, fx}
    case True{}:
      Hs{k, +sz, cls, +x, +y, r} = h
      +rb = hs_bore(h, e)
      +bf = bf_find(bi, hs_wp(cell, fr, b, x, y, e), pl_dir(fr_n(fr), bd_pl(b)), rb)
      thr_fin(bf_ok(bf), bf, bi, fx, SD.fa(sz), rb, nd)

def thr_nr(r: NR, +h: Hs, +b: Body, +fr: FR, +cell: Bool, +e: X.Env, +nd: U64) -> NR:
  match r:
    case NR_err{k, dg}: NR_err{k, dg}
    case NR_ok{+bi, +fx}: thr_one(hs_isk5(h), h, bi, fx, b, fr, cell, e, nd)

def thr_all(hs: List<&2, Hs>, +r: NR, +b: Body, +fr: FR, +cell: Bool, +e: X.Env, +nd: U64) -> NR:
  match hs:
    case []: r
    case +h <> +t: thr_all(t, thr_nr(r, h, b, fr, cell, e, nd), b, fr, cell, e, nd)

def thr_ck(ok: Bool, +bi: Body, +fx: Fx, +hs: List<&2, Hs>, +b: Body, +fr: FR, +cell: Bool, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case False{}:
      bad("holes", "node " ++ U64.show(nd), "thread-model-breaks-out: the major diameter of a modelled thread meets other faces of the part",
        "keep every modelled thread's major diameter inside solid material: move the hole, thicken the wall, or keep the thread semantic (tapped without modelled)")
    case True{}: thr_all(hs, NR_ok{bi, fx}, b, fr, cell, e, nd)

def thr_pb(+h: Hs, +e: X.Env, +nd: U64) -> NR:
  Hs{k, +sz, cls, x, y, r} = h
  bad("holes", "node " ++ U64.show(nd), "thread-model-needs-a-plain-bore: the " ++ NU.f_show(F64.mul(2.0f64, hs_bore(h, e))) ++ " bore of tapped " ++ sz ++
      " is not one cylinder between two flat faces square to its axis in a single solid",
    "model the thread on a through hole whose two ends are flat faces square to the hole")

def thr_c(ok: Bool, +h: Hs, +bi: Body, +fx: Fx, +hs: List<&2, Hs>, +b: Body, +nm: String, +fr: FR, +cell: Bool, +d: X.Xp, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case False{}: thr_pb(h, e, nd)
    case True{}:
      thr_ck(ring_ok(op_feat_nm_k(900n, 2u64, bi, nm, ring_rgs(hs, fr, cell, e), d, True{}, e, nd), hs, b, fr, cell, e, br_counts(bd_brep(bi))),
        bi, fx, hs, b, fr, cell, e, nd)

def thr_b(+x: Hb, +bi: Body, +fx: Fx, +hs: List<&2, Hs>, +b: Body, +nm: String, +fr: FR, +cell: Bool, +d: X.Xp, +e: X.Env, +nd: U64) -> NR:
  Hb{+c, +h} = x
  thr_c(U64.is_eq(c, 0u64), h, bi, fx, hs, b, nm, fr, cell, d, e, nd)

def thr_r(r: NR, +hs: List<&2, Hs>, +b: Body, +nm: String, +fr: FR, +cell: Bool, +d: X.Xp, +e: X.Env, +nd: U64) -> NR:
  match r:
    case NR_err{k, dg}: NR_err{k, dg}
    case NR_ok{+bi, +fx}: thr_b(bore_bad(hs, bi, b, fr, cell, e), bi, fx, hs, b, nm, fr, cell, d, e, nd)

def thr_th(thru: Bool, +r: NR, +hs: List<&2, Hs>, +b: Body, +nm: String, +fr: FR, +cell: Bool, +d: X.Xp, +e: X.Env, +nd: U64) -> NR:
  match thru:
    case False{}:
      bad("holes", "node " ++ U64.show(nd), "thread-model-needs-a-through-hole",
        "model the thread on a through hole: write (holes BASE FACE through (tapped SIZE [CLASS] X Y modelled)); a blind tapped hole keeps the semantic thread (tapped SIZE [CLASS] X Y)")
    case True{}: thr_r(r, hs, b, nm, fr, cell, d, e, nd)

def thr_go(mods: Bool, +thru: Bool, +r: NR, +hs: List<&2, Hs>, +b: Body, +nm: String, +fr: FR, +cell: Bool, +d: X.Xp, +e: X.Env, +nd: U64) -> NR:
  match mods:
    case False{}: r
    case True{}: thr_th(thru, r, hs, b, nm, fr, cell, d, e, nd)

def hs_go(c: U64, +h: Hs, +b: Body, +f: Sel, +hs: List<&2, Hs>, +d: X.Xp, +thru: Bool, +e: X.Env, +nd: U64, +base: U64) -> NR:
  match c:
    case 0u64:
      +nm = sel_name(b, f, base)
      +fr = frame_of(fa_nth(Ty.brep_fas(bd_brep(b)), name_idx(bd_fns(b), nm, 0n)))
      +cell = String.is_empty(sel_nm(f))
      thr_go(hs_mods(hs), thru, hs_post(hs_ck(hs_fold(hs, op_feat(2u64, b, f, hs_rgs(hs, e), d, thru, e, nd, base), nm, fr, cell, List.length(&2, Hs, hs), e, nd), hs, nm, fr, cell, List.length(&2, Hs, hs), e, nd), hs, b, fr, cell, e, nd),
        hs, b, nm, fr, cell, d, e, nd)
    case _: hs_bad(c, h, nd)

def hb_run(+x: Hb, +b: Body, +f: Sel, +hs: List<&2, Hs>, +d: X.Xp, +thru: Bool, +e: X.Env, +nd: U64, +base: U64) -> NR:
  Hb{+c, +h} = x
  hs_go(c, h, b, f, hs, d, thru, e, nd, base)

def op_sholes(+b: Body, +f: Sel, +hs: List<&2, Hs>, +d: X.Xp, +thru: Bool, +e: X.Env, +nd: U64, +base: U64) -> NR:
  hb_run(hb_go(hs), b, f, hs, d, thru, e, nd, base)

type Cyf is Data:
  Cyf{ ok: Bool, o: V.Point, a: V.Dir, r: F64, shaft: Bool }

def cyf_s(s: G.GVal, +same: Bool) -> Cyf:
  match s:
    case G.GV_cy{w}:
      G.Cy{+o, +a, +r} = w
      Cyf{True{}, o, a, r, same}
    case _: Cyf{False{}, V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Dr{0.0f64, 0.0f64, 1.0f64}, 0.0f64, False{}}

def cyf_of(+f: Ty.Face) -> Cyf:
  Ty.Fa{g, +sf, ls, +same, slv, sla} = f
  cyf_s(sf, same)

def cyf_ok(+c: Cyf) -> Bool:
  Cyf{+ok, o, a, r, sh} = c
  ok

def cyf_o(+c: Cyf) -> V.Point:
  Cyf{ok, +o, a, r, sh} = c
  o

def cyf_a(+c: Cyf) -> V.Dir:
  Cyf{ok, o, +a, r, sh} = c
  a

def cyf_r(+c: Cyf) -> F64:
  Cyf{ok, o, a, +r, sh} = c
  r

def cyf_sh(+c: Cyf) -> Bool:
  Cyf{ok, o, a, r, +sh} = c
  sh

def ax_canon(+a: V.Dir) -> V.Dir:
  +x = V.dr_x(a)
  +y = V.dr_y(a)
  +z = V.dr_z(a)
  +neg = Bool.or(F64.is_lt(x, 0.0f64), Bool.and(F64.is_eq(x, 0.0f64), Bool.or(F64.is_lt(y, 0.0f64), Bool.and(F64.is_eq(y, 0.0f64), F64.is_lt(z, 0.0f64)))))
  Bool.pick(V.Dir, neg, dneg(a), a)

def ax_perp(+a: V.Dir) -> V.Dir:
  Bool.pick(V.Dir, F64.is_lt(F64.abs(V.dr_x(a)), 0.5f64), dcross(a, V.Dr{1.0f64, 0.0f64, 0.0f64}), dcross(a, V.Dr{0.0f64, 1.0f64, 0.0f64}))

def ax_at(+o: V.Point, +a: V.Dir, +z: F64) -> V.Point:
  +k = F64.sub(z, pdot(V.Pt{0.0f64, 0.0f64, 0.0f64}, o, a))
  V.Pt{F64.add(V.pt_x(o), F64.mul(k, V.dr_x(a))), F64.add(V.pt_y(o), F64.mul(k, V.dr_y(a))), F64.add(V.pt_z(o), F64.mul(k, V.dr_z(a)))}

def d_nom(+d: F64) -> F64:
  F64.div(KSF.f_round(F64.mul(d, 10.0f64)), 10.0f64)

def r6m(+x: F64) -> F64:
  F64.div(KSF.f_round(F64.mul(x, 1.0e6f64)), 1.0e6f64)

def gv_tab(+std: String) -> String:
  Bool.pick(String, String.eq(std, "DIN471"), "ring_shaft", Bool.pick(String, String.eq(std, "DIN472"), "ring_bore", ""))

def gv_name(+std: String) -> String:
  Bool.pick(String, String.eq(std, "DIN471"), "DIN 471", "DIN 472")

def gv_span_s(+sp: V.Vec2) -> String:
  "admissible=[" ++ NU.f_show(V.v2_x(sp)) ++ ", " ++ NU.f_show(V.v2_y(sp)) ++ "]"

def dir_s3(+d: V.Dir) -> String:
  "(" ++ NU.f_show(F64.add(V.dr_x(d), 0.0f64)) ++ "," ++ NU.f_show(F64.add(V.dr_y(d), 0.0f64)) ++ "," ++ NU.f_show(F64.add(V.dr_z(d), 0.0f64)) ++ ")"

def rz_rg(+lo: F64, +hi: F64, +m: F64) -> F.Region:
  path_rg(xk(lo), xk(0.0f64), [F.S_line{xk(hi), xk(0.0f64)}, F.S_line{xk(hi), xk(m)}, F.S_line{xk(lo), xk(m)}])

def gv_lo(+sh: Bool, +r: F64, +d2: F64) -> F64:
  Bool.pick(F64, sh, F64.mul(0.5f64, d2), F64.sub(r, F64.min(1.0f64, F64.mul(0.5f64, r))))

def gv_hi(+sh: Bool, +r: F64, +d2: F64) -> F64:
  Bool.pick(F64, sh, F64.add(r, F64.max(1.0f64, F64.mul(0.25f64, r))), F64.mul(0.5f64, d2))

def gv_rg(+sh: Bool, +r: F64, +d2: F64, +m: F64) -> F.Region:
  rz_rg(gv_lo(sh, r, d2), gv_hi(sh, r, d2), m)

def gv_fr2(+o: V.Point, +a: V.Dir, +u: V.Dir) -> FR:
  FR{True{}, o, u, dcross(a, u), a}

def gv_fr(+o: V.Point, +a: V.Dir, +z: F64) -> FR:
  gv_fr2(ax_at(o, a, z), a, ax_perp(a))

def rev_rs(o: Op) -> List<&2, F.Region>:
  match o:
    case O_revolve{rs}: rs
    case _: []

type Nv is Data:
  Nv{ ok: Bool, rs: List<&2, F.Region> }

def nv_ok(+v: Nv) -> Bool:
  Nv{+o, rs} = v
  o

def nv_rs(+v: Nv) -> List<&2, F.Region>:
  Nv{o, +rs} = v
  rs

def nv_and(+v: Nv, +c: Bool) -> Nv:
  Nv{Bool.and(nv_ok(v), c), nv_rs(v)}

def v2_of(+x: X.Xp, +y: X.Xp, +e: X.Env) -> V.Vec2:
  V.V2{X.xp_ev(x, e), X.xp_ev(y, e)}

def sg_end(s: F.Seg, +e: X.Env) -> V.Vec2:
  match s:
    case F.S_line{+x, +y}: v2_of(x, y, e)
    case F.S_arc{cx, cy, r, +x, +y, ccw}: v2_of(x, y, e)

def sg_line(s: F.Seg) -> Bool:
  match s:
    case F.S_line{x, y}: True{}
    case F.S_arc{cx, cy, r, x, y, ccw}: False{}

def sg_nth(xs: List<&2, F.Seg>, +i: Nat) -> F.Seg:
  match xs:
    case []: F.S_line{xk(0.0f64), xk(0.0f64)}
    case +h <> +t:
      match i:
        case 0n: h
        case 1n+j: sg_nth(t, j)

def sg_take(xs: List<&2, F.Seg>, +n: Nat) -> List<&2, F.Seg>:
  match xs:
    case []: []
    case +h <> +t:
      match n:
        case 0n: []
        case 1n+k: h <> sg_take(t, k)

def sg_drop(xs: List<&2, F.Seg>, +n: Nat) -> List<&2, F.Seg>:
  match xs:
    case []: []
    case +h <> +t:
      match n:
        case 0n: h <> t
        case 1n+k: sg_drop(t, k)

def sg_cat(xs: List<&2, F.Seg>, +ys: List<&2, F.Seg>) -> List<&2, F.Seg>:
  match xs:
    case []: ys
    case +h <> +t: h <> sg_cat(t, ys)

def sg_start(+x0: X.Xp, +y0: X.Xp, +segs: List<&2, F.Seg>, +i: Nat, +e: X.Env) -> V.Vec2:
  Bool.pick(V.Vec2, Nat.is_eq(i, 0n), v2_of(x0, y0, e), sg_end(sg_nth(segs, Nat.sub(i, 1n)), e))

def v2_eq(+a: V.Vec2, +b: V.Vec2) -> Bool:
  Bool.and(F64.is_eq(V.v2_x(a), V.v2_x(b)), F64.is_eq(V.v2_y(a), V.v2_y(b)))

def sg_x(s: F.Seg) -> X.Xp:
  match s:
    case F.S_line{x, y}: x
    case F.S_arc{cx, cy, r, x, y, ccw}: x

def sg_y(s: F.Seg) -> X.Xp:
  match s:
    case F.S_line{x, y}: y
    case F.S_arc{cx, cy, r, x, y, ccw}: y

def sg_at(+x0: X.Xp, +y0: X.Xp, +segs: List<&2, F.Seg>, +i: Nat) -> F.Seg:
  Bool.pick(F.Seg, Nat.is_eq(i, 0n), F.S_line{x0, y0}, sg_nth(segs, Nat.sub(i, 1n)))

def sg_to(+x0: X.Xp, +y0: X.Xp, +segs: List<&2, F.Seg>, +i: Nat) -> F.Seg:
  Bool.pick(F.Seg, Nat.is_lt(i, List.length(&2, F.Seg, segs)), sg_nth(segs, i), F.S_line{x0, y0})

def nt_pts(+up: Bool, +px: X.Xp, +qx: X.Xp, +r2: X.Xp, +z: X.Xp, +zm: X.Xp) -> List<&2, F.Seg>:
  Bool.pick(List<&2, F.Seg>, up, [F.S_line{px, z}, F.S_line{r2, z}, F.S_line{r2, zm}, F.S_line{qx, zm}],
    [F.S_line{px, zm}, F.S_line{r2, zm}, F.S_line{r2, z}, F.S_line{qx, z}])

def nt_segs(ps: List<&2, F.Seg>, +p: V.Vec2, +q: V.Vec2, +e: X.Env) -> List<&2, F.Seg>:
  match ps:
    case []: []
    case +h <> +t:
      +v = sg_end(h, e)
      +rest = nt_segs(t, p, q, e)
      Bool.pick(List<&2, F.Seg>, Bool.or(v2_eq(v, p), v2_eq(v, q)), rest, h <> rest)

def nt_horiz(+s: V.Vec2, +p: V.Vec2) -> Bool:
  F64.is_eq(V.v2_y(s), V.v2_y(p))

def nt_left(+at: Bool, +i: Nat, +segs: List<&2, F.Seg>, +x0: X.Xp, +y0: X.Xp, +p: V.Vec2, +e: X.Env) -> Bool:
  Bool.and(at, Bool.and(Nat.is_lt(0n, i), Bool.and(sg_line(sg_nth(segs, Nat.sub(i, 1n))), nt_horiz(sg_start(x0, y0, segs, Nat.sub(i, 1n), e), p))))

def nt_right(+at: Bool, +i: Nat, +segs: List<&2, F.Seg>, +q: V.Vec2, +e: X.Env) -> Bool:
  +n = List.length(&2, F.Seg, segs)
  Bool.and(at, Bool.and(Nat.is_lt(Nat.add(i, 1n), n), Bool.and(sg_line(sg_nth(segs, Nat.add(i, 1n))), nt_horiz(sg_end(sg_nth(segs, Nat.add(i, 1n)), e), q))))

def nt_tail(+i: Nat, +n: Nat, +segs: List<&2, F.Seg>) -> List<&2, F.Seg>:
  Bool.pick(List<&2, F.Seg>, Nat.is_lt(i, n), sg_drop(segs, Nat.add(i, 1n)), [])

def nt_join(+segs: List<&2, F.Seg>, +i: Nat, +ml: Bool, +mr: Bool, +mid: List<&2, F.Seg>) -> List<&2, F.Seg>:
  +n = List.length(&2, F.Seg, segs)
  sg_cat(sg_take(segs, Bool.pick(Nat, ml, Nat.sub(i, 1n), i)), sg_cat(mid, nt_tail(i, n, segs)))

def nt_ok(+i: Nat, +segs: List<&2, F.Seg>, +p: V.Vec2, +q: V.Vec2, +r: F64, +z: F64, +m: F64) -> Bool:
  +n = List.length(&2, F.Seg, segs)
  +line = Bool.or(Nat.is_eq(i, n), sg_line(sg_nth(segs, i)))
  +vert = Bool.and(F64.is_le(F64.abs(F64.sub(V.v2_x(p), r)), F64.mul(1.0e-12f64, F64.add(1.0f64, r))), F64.is_le(F64.abs(F64.sub(V.v2_x(q), r)), F64.mul(1.0e-12f64, F64.add(1.0f64, r))))
  +lo = F64.min(V.v2_y(p), V.v2_y(q))
  +hi = F64.max(V.v2_y(p), V.v2_y(q))
  Bool.and(Bool.and(Bool.not(Nat.is_lt(n, i)), line), Bool.and(vert, Bool.and(F64.is_le(lo, z), F64.is_le(F64.add(z, m), hi))))

def nt_lp2(+x0: X.Xp, +y0: X.Xp, +segs: List<&2, F.Seg>, +i: Nat, +r: F64, +z: F64, +m: F64, +e: X.Env, +p: V.Vec2, +q: V.Vec2, +ps: List<&2, F.Seg>) -> Nv:
  +n = List.length(&2, F.Seg, segs)
  +ml = nt_left(v2_eq(sg_end(sg_nth(ps, 0n), e), p), i, segs, x0, y0, p, e)
  +mr = nt_right(v2_eq(sg_end(sg_nth(ps, 3n), e), q), i, segs, q, e)
  +mid = sg_cat(nt_segs(ps, p, q, e), Bool.pick(List<&2, F.Seg>, Bool.and(Nat.is_lt(i, n), Bool.not(mr)), [sg_nth(segs, i)], []))
  Nv{nt_ok(i, segs, p, q, r, z, m), [F.Rg{F.L_path{x0, y0, nt_join(segs, i, ml, mr, mid)}, []}]}

def nt_lp(+x0: X.Xp, +y0: X.Xp, +segs: List<&2, F.Seg>, +i: Nat, +r: F64, +r2: F64, +zz: X.Xp, +m: F64, +e: X.Env) -> Nv:
  +sp = sg_at(x0, y0, segs, i)
  +sq = sg_to(x0, y0, segs, i)
  +p = sg_end(sp, e)
  +q = sg_end(sq, e)
  nt_lp2(x0, y0, segs, i, r, X.xp_ev(zz, e), m, e, p, q, nt_pts(F64.is_lt(V.v2_y(p), V.v2_y(q)), sg_x(sp), sg_x(sq), xk(r2), zz, X.X_add{zz, xk(m)}))

def nt_rg(rg: F.Region, +i: Nat, +r: F64, +r2: F64, +zz: X.Xp, +m: F64, +e: X.Env) -> Nv:
  F.Rg{o, +hs} = rg
  match o:
    case F.L_path{+x0, +y0, +segs}: nv_and(nt_lp(x0, y0, segs, i, r, r2, zz, m, e), Nat.is_eq(List.length(&2, F.Loop, hs), 0n))
    case F.L_circ{cx, cy, cr}: Nv{False{}, []}
    case F.L_open{x, y, segs}: Nv{False{}, []}

def rg_nth(xs: List<&2, F.Region>, +i: Nat) -> F.Region:
  match xs:
    case []: F.Rg{F.L_circ{xk(0.0f64), xk(0.0f64), xk(0.0f64)}, []}
    case +h <> +t:
      match i:
        case 0n: h
        case 1n+j: rg_nth(t, j)

def rg_set(xs: List<&2, F.Region>, +i: Nat, +r: F.Region) -> List<&2, F.Region>:
  match xs:
    case []: []
    case +h <> +t:
      match i:
        case 0n: r <> t
        case 1n+j: h <> rg_set(t, j, r)

def fn_nth(xs: List<&2, BD.Fn>, +i: Nat) -> BD.Fn:
  match xs:
    case []: BD.Fn{0u64, 0n, 0u64, 0n, 0n}
    case +h <> +t:
      match i:
        case 0n: h
        case 1n+j: fn_nth(t, j)

def nt_fn(+f: BD.Fn, +base: U64, +rs: List<&2, F.Region>, +r: F64, +r2: F64, +zz: X.Xp, +m: F64, +e: X.Env) -> Nv:
  BD.Fn{+fnd, +k, +rl, +i, +j} = f
  +ok = Bool.and(U64.is_eq(fnd, base), Bool.and(U64.is_eq(rl, 3u64), Bool.and(Nat.is_eq(k, 0n), Nat.is_eq(List.length(&2, F.Region, rs), 1n))))
  +v = nt_rg(rg_nth(rs, k), i, r, r2, zz, m, e)
  Nv{Bool.and(ok, nv_ok(v)), rg_set(rs, k, rg_nth(nv_rs(v), 0n))}

type Gz is Data:
  Gz{ ok: Bool, rs: List<&2, F.Region>, xs: List<&2, X.Xp>, ys: List<&2, X.Xp>, d: X.Xp, dn: F64 }

def gz_rs(+g: Gz) -> List<&2, F.Region>:
  Gz{ok, +rs, xs, ys, d, dn} = g
  rs

def gz_ys(+x0: X.Xp, +y0: X.Xp, +segs: List<&2, F.Seg>, +i: Nat, +zz: X.Xp, +m: F64) -> List<&2, X.Xp>:
  +sp = sg_at(x0, y0, segs, i)
  +sq = sg_to(x0, y0, segs, i)
  +sy = Bool.pick(X.Xp, Nat.is_lt(0n, i), sg_y(sg_at(x0, y0, segs, Nat.sub(i, 1n))), sg_y(sp))
  +ey = Bool.pick(X.Xp, Nat.is_lt(Nat.add(i, 1n), List.length(&2, F.Seg, segs)), sg_y(sg_nth(segs, Nat.add(i, 1n))), sg_y(sq))
  [sg_y(sp), sg_y(sq), zz, X.X_add{zz, xk(m)}, sy, ey]

def gz_of(o: F.Loop, +i: Nat, +zz: X.Xp, +m: F64, +r2: F64, +v: Nv, +dn: F64) -> Gz:
  match o:
    case F.L_path{+x0, +y0, +segs}:
      +px = sg_x(sg_at(x0, y0, segs, i))
      Gz{nv_ok(v), nv_rs(v), [px, sg_x(sg_to(x0, y0, segs, i)), xk(r2)], gz_ys(x0, y0, segs, i, zz, m), X.X_mul{xk(2.0f64), px}, dn}
    case F.L_circ{cx, cy, cr}: Gz{False{}, [], [], [], xk(0.0f64), dn}
    case F.L_open{x, y, segs}: Gz{False{}, [], [], [], xk(0.0f64), dn}

def fn_kof(+f: BD.Fn) -> Nat:
  BD.Fn{nd, +k, rl, i, j} = f
  k

def fn_iof(+f: BD.Fn) -> Nat:
  BD.Fn{nd, k, rl, +i, j} = f
  i

def gv_zone(+b: Body, +s: Sel, +std: String, +zz: X.Xp, +e: X.Env, +rv: List<&2, F.Region>, +base: U64) -> Gz:
  +fns = bd_fns(b)
  +fi = name_idx(fns, sel_nm(s), 0n)
  +c = cyf_of(fa_nth(Ty.brep_fas(bd_brep(b)), fi))
  +dn = d_nom(F64.mul(2.0f64, cyf_r(c)))
  +row = SD.row(gv_tab(std), dn)
  +r2 = F64.mul(0.5f64, SD.fv_go(row, 2n))
  +m = SD.fv_go(row, 3n)
  +f = fn_nth(fns, fi)
  gz_of(rg_out(rg_nth(rv, fn_kof(f))), fn_iof(f), zz, m, r2, nt_fn(f, base, rv, cyf_r(c), r2, zz, m, e), dn)

def gv_mk2(ok: Bool, +rs: List<&2, F.Region>, +b: Body, +c: Cyf, +d2: F64, +m: F64, +z: F64, +base: U64, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case True{}: op_rev(rs, e, base)
    case False{}: ech_nr(op_rev([gv_rg(cyf_sh(c), cyf_r(c), d2, m)], e, nd), b, gv_fr(cyf_o(c), ax_canon(cyf_a(c)), z), nd, 0n)

def gv_mk(+v: Nv, +b: Body, +c: Cyf, +d2: F64, +m: F64, +z: F64, +base: U64, +e: X.Env, +nd: U64) -> NR:
  gv_mk2(nv_ok(v), nv_rs(v), b, c, d2, m, z, base, e, nd)

def gv_go(code: U64, +b: Body, +nm: String, +np: Nat, +c: Cyf, +std: String, +z: F64, +m: F64, +d2: F64, +sp: V.Vec2, +e: X.Env, +nd: U64,
    +rv: List<&2, F.Region>, +base: U64, +fi: Nat, +zz: X.Xp) -> NR:
  match code:
    case 0u64: gv_mk(nt_fn(fn_nth(bd_fns(b), fi), base, rv, cyf_r(c), F64.mul(0.5f64, d2), zz, m, e), b, c, d2, m, z, base, e, nd)
    case 1u64: bad("groove", "node " ++ U64.show(nd), "face-not-found: " ++ nm, "select a face name from the faces verb")
    case 2u64: bad("groove", "node " ++ U64.show(nd), "ambiguous-face: " ++ nm ++ " was split into " ++ Nat.show(np) ++ " pieces",
      "select one of " ++ nm ++ ".p0 to " ++ nm ++ ".p" ++ Nat.show(Nat.sub(np, 1n)))
    case 3u64: bad("groove", "node " ++ U64.show(nd), "groove-face-not-cylindrical: " ++ nm, "ring grooves act on a cylindrical shaft or bore face; select it from faces NODE -f")
    case 4u64: bad("groove", "node " ++ U64.show(nd), "std-unknown: " ++ std, "use (ring DIN471) on a shaft or (ring DIN472) on a bore")
    case 5u64: bad("groove", "node " ++ U64.show(nd), Bool.pick(String, String.eq(std, "DIN471"), "std-wrong-side: DIN 471 is for shafts and " ++ nm ++ " is a bore",
        "std-wrong-side: DIN 472 is for bores and " ++ nm ++ " is a shaft"),
      Bool.pick(String, String.eq(std, "DIN471"), "use (ring DIN472) on a bore", "use (ring DIN471) on a shaft"))
    case 6u64: bad("groove", "node " ++ U64.show(nd), "std-no-record: " ++ gv_name(std) ++ " has no row for d1=" ++ NU.f_show(d_nom(F64.mul(2.0f64, cyf_r(c)))),
      Bool.pick(String, String.eq(std, "DIN471"), "shaft", "bore") ++ " diameters with records: " ++ SD.row_keys(gv_tab(std)))
    case 7u64: bad("groove", "node " ++ U64.show(nd), "groove-outside-face: z=[" ++ NU.f_show(z) ++ ", " ++ NU.f_show(F64.add(z, m)) ++ "] " ++
        gv_span_s(V.V2{V.v2_x(sp), F64.sub(V.v2_y(sp), m)}) ++ " along=" ++ dir_s3(ax_canon(cyf_a(c))) ++ " Z=dot(point,along) frame=node-before-placement",
      "write Z with " ++ NU.f_show(V.v2_x(sp)) ++ " <= Z <= " ++ NU.f_show(F64.sub(V.v2_y(sp), m)))
    case _: nr_err(T.F_unsupported{}, "groove", "node " ++ U64.show(nd), "groove-axis-oblique: " ++ nm, "grooves act on cylinders whose axis is along x, y or z")

def op_groove(+b: Body, +s: Sel, +std: String, +zz: X.Xp, +e: X.Env, +nd: U64, +rv: List<&2, F.Region>, +base: U64) -> NR:
  +nm = sel_nm(s)
  +fns = bd_fns(b)
  +fi = name_idx(fns, nm, 0n)
  +np = name_pieces(fns, nm, 0n)
  +br = bd_brep(b)
  +fa = fa_nth(Ty.brep_fas(br), fi)
  +c = cyf_of(fa)
  +t = gv_tab(std)
  +row = SD.row(t, d_nom(F64.mul(2.0f64, cyf_r(c))))
  +m = SD.fv_go(row, 3n)
  +d2 = SD.fv_go(row, 2n)
  +z = X.xp_ev(zz, e)
  +a = ax_canon(cyf_a(c))
  +sp = fa_ext(br, fa, V.Pt{0.0f64, 0.0f64, 0.0f64}, a)
  +inside = Bool.and(F64.is_le(F64.sub(V.v2_x(sp), 1.0e-9f64), z), F64.is_le(F64.add(z, m), F64.add(V.v2_y(sp), 1.0e-9f64)))
  +side = Bool.or(Bool.and(String.eq(std, "DIN471"), cyf_sh(c)), Bool.and(String.eq(std, "DIN472"), Bool.not(cyf_sh(c))))
  +code = Bool.pick(U64, Nat.is_lt(fi, List.length(&2, BD.Fn, fns)),
    Bool.pick(U64, Bool.not(cyf_ok(c)), 3u64, Bool.pick(U64, Bool.not(dir_ax(a)), 8u64, Bool.pick(U64, String.is_empty(t), 4u64,
      Bool.pick(U64, Bool.not(side), 5u64, Bool.pick(U64, Bool.not(SD.row_ok(row)), 6u64, Bool.pick(U64, Bool.not(inside), 7u64, 0u64)))))),
    Bool.pick(U64, Nat.is_lt(0n, np), 2u64, 1u64))
  gv_go(code, b, nm, np, c, std, z, m, d2, sp, e, nd, rv, base, fi, zz)

def side_dir(+s: U64) -> V.Dir:
  Bool.pick(V.Dir, U64.is_eq(s, 0u64), V.Dr{1.0f64, 0.0f64, 0.0f64}, Bool.pick(V.Dir, U64.is_eq(s, 1u64), V.Dr{F64.neg(1.0f64), 0.0f64, 0.0f64},
    Bool.pick(V.Dir, U64.is_eq(s, 2u64), V.Dr{0.0f64, 1.0f64, 0.0f64}, Bool.pick(V.Dir, U64.is_eq(s, 3u64), V.Dr{0.0f64, F64.neg(1.0f64), 0.0f64},
      Bool.pick(V.Dir, U64.is_eq(s, 4u64), V.Dr{0.0f64, 0.0f64, 1.0f64}, V.Dr{0.0f64, 0.0f64, F64.neg(1.0f64)})))))

def kw_rg(+sh: Bool, +bw: F64, +l: F64, +sp: F64) -> F.Region:
  +h = F64.mul(0.5f64, bw)
  Bool.pick(F.Region, sh,
    path_rg(xk(h), xk(F64.neg(h)), [F.S_line{xk(F64.sub(l, h)), xk(F64.neg(h))}, F.S_arc{xk(F64.sub(l, h)), xk(0.0f64), xk(h), xk(F64.sub(l, h)), xk(h), True{}},
      F.S_line{xk(h), xk(h)}, F.S_arc{xk(h), xk(0.0f64), xk(h), xk(h), xk(F64.neg(h)), True{}}]),
    path_rg(xk(F64.neg(1.0f64)), xk(F64.neg(h)), [F.S_line{xk(F64.add(sp, 1.0f64)), xk(F64.neg(h))}, F.S_line{xk(F64.add(sp, 1.0f64)), xk(h)}, F.S_line{xk(F64.neg(1.0f64)), xk(h)}]))

def kw_lo(+sh: Bool, +r: F64, +bw: F64, +t1: F64) -> F64:
  Bool.pick(F64, sh, F64.sub(r, t1), F64.mul(0.5f64, F64.sqrt(F64.sub(F64.mul(r, r), F64.mul(0.25f64, F64.mul(bw, bw))))))

def kw_hi(+sh: Bool, +r: F64, +t2: F64) -> F64:
  Bool.pick(F64, sh, F64.add(r, F64.max(1.0f64, F64.mul(0.5f64, r))), F64.add(r, t2))

def kw_fr2(+o: V.Point, +a: V.Dir, +sd: V.Dir) -> FR:
  FR{True{}, o, a, dcross(sd, a), sd}

def kw_tool(+sh: Bool, +r: F64, +bw: F64, +l: F64, +len: F64, +t1: F64, +t2: F64, +e: X.Env, +nd: U64) -> NR:
  op_prism([kw_rg(sh, bw, l, len)], xk(kw_lo(sh, r, bw, t1)), xk(kw_hi(sh, r, t2)), e, nd)

def kw_cut(+b: Body, +sh: Bool, +r: F64, +o: V.Point, +a: V.Dir, +sd: V.Dir, +l: F64, +z0: F64, +s1: F64, +row: List<&2, F64>, +e: X.Env, +nd: U64) -> NR:
  ech_nr(kw_tool(sh, r, SD.fv_go(row, 2n), l, F64.sub(s1, z0), SD.fv_go(row, 4n), SD.fv_go(row, 5n), e, nd), b, kw_fr2(ax_at(o, a, z0), a, sd), nd, 0n)

def kw_fix(+fits: Bool, +sp: V.Vec2, +l: F64, +bw: F64) -> String:
  Bool.pick(String, fits, "write Z with " ++ NU.f_show(V.v2_x(sp)) ++ " <= Z <= " ++ NU.f_show(F64.sub(V.v2_y(sp), l)),
    "the face is " ++ NU.f_show(r6m(F64.sub(V.v2_y(sp), V.v2_x(sp)))) ++ " long: use L between the key width " ++ NU.f_show(bw) ++ " and that length, or select a longer face piece")

def body_span(+b: Body, +a: V.Dir) -> V.Vec2:
  +m = body_ms(b)
  V.V2{F64.sub(pdot(V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Pt{ms_x0(m), ms_y0(m), ms_z0(m)}, a), 1.0f64),
    F64.add(pdot(V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Pt{ms_x1(m), ms_y1(m), ms_z1(m)}, a), 1.0f64)}

def kw_span(+b: Body, +fa: Ty.Face, +a: V.Dir, +thru: Bool) -> V.Vec2:
  Bool.pick(V.Vec2, thru, body_span(b, a), fa_ext(bd_brep(b), fa, V.Pt{0.0f64, 0.0f64, 0.0f64}, a))

type Pz is Data:
  Pz{ ok: Bool, rs: List<&2, F.Region>, z0: X.Xp, z1: X.Xp }

def pz_gr(r: GR.Gr, +b: X.Xp) -> Pz:
  GR.Gr{+ok, +rg, nf, dev} = r
  Pz{ok, [rg], xk(0.0f64), b}

def pz_of(o: Op, +e: X.Env) -> Pz:
  match o:
    case O_prism{+rs, +z0, +z1}: Pz{True{}, rs, z0, z1}
    case O_gear{+m, +z, +b, +ds, +bore}: pz_gr(GR.gear_rg(GR.gp_of(X.xp_ev(m, e), U64.to_f64(z), X.xp_ev(ds, e)), X.xp_ev(bore, e)), b)
    case _: Pz{False{}, [], xk(0.0f64), xk(0.0f64)}

def lp_nth(ls: List<&2, F.Loop>, +i: Nat) -> F.Loop:
  match ls:
    case []: F.L_circ{xk(0.0f64), xk(0.0f64), xk(0.0f64)}
    case +h <> +t:
      match i:
        case 0n: h
        case 1n+j: lp_nth(t, j)

def ls_set(ls: List<&2, F.Loop>, +i: Nat, +l: F.Loop) -> List<&2, F.Loop>:
  match ls:
    case []: []
    case +h <> +t:
      match i:
        case 0n: l <> t
        case 1n+j: h <> ls_set(t, j, l)

def rev_app_rg(rev: List<&2, F.Region>, +tail: List<&2, F.Region>) -> List<&2, F.Region>:
  match rev:
    case []: tail
    case h <> t: rev_app_rg(t, h <> tail)

def rs_setl_one(hit: Bool, +o: F.Loop, +hs: List<&2, F.Loop>, +k: Nat, +l: F.Loop) -> F.Region:
  match hit:
    case False{}: F.Rg{o, hs}
    case True{}:
      match k:
        case 0n: F.Rg{l, hs}
        case 1n+j: F.Rg{o, ls_set(hs, j, l)}

def rs_setl_zz(rs: List<&2, F.Region>, done: Bool, +rev: List<&2, F.Region>, +k: Nat, +l: F.Loop) -> List<&2, F.Region>:
  match rs:
    case []: rev_app_rg(rev, [])
    case F.Rg{+o, +hs} <> +t:
      match done:
        case True{}: rev_app_rg(rev, F.Rg{o, hs} <> t)
        case False{}:
          +n = Nat.add(1n, List.length(&2, F.Loop, hs))
          +hit = Nat.is_lt(k, n)
          rs_setl_zz(t, hit, rs_setl_one(hit, o, hs, k, l) <> rev, Nat.sub(k, n), l)

def rs_setl(rs: List<&2, F.Region>, +k: Nat, +l: F.Loop) -> List<&2, F.Region>:
  rs_setl_zz(rs, False{}, [], k, l)

def kw_pt(+cx: X.Xp, +cy: X.Xp, +sd: V.Dir, +u: F64, +w: F64) -> F.Seg:
  F.S_line{X.X_add{cx, xk(F64.sub(F64.mul(u, V.dr_x(sd)), F64.mul(w, V.dr_y(sd))))}, X.X_add{cy, xk(F64.add(F64.mul(u, V.dr_y(sd)), F64.mul(w, V.dr_x(sd))))}}

def kw_lp(+cx: X.Xp, +cy: X.Xp, +r: X.Xp, +rn: F64, +sd: V.Dir, +bw: F64, +t2: F64) -> F.Loop:
  +h = F64.mul(0.5f64, bw)
  +y0 = F64.sqrt(F64.sub(F64.mul(rn, rn), F64.mul(h, h)))
  +a = kw_pt(cx, cy, sd, y0, F64.neg(h))
  +t = F64.add(rn, t2)
  F.L_path{sg_x(a), sg_y(a), [kw_pt(cx, cy, sd, t, F64.neg(h)), kw_pt(cx, cy, sd, t, h), kw_pt(cx, cy, sd, y0, h), F.S_arc{cx, cy, r, sg_x(a), sg_y(a), True{}}]}

def kw_nt2(lp: F.Loop, +good: Bool, +rs: List<&2, F.Region>, +k: Nat, +rn: F64, +sd: V.Dir, +bw: F64, +t2: F64) -> Nv:
  match lp:
    case F.L_circ{+cx, +cy, +r}: Nv{good, rs_setl(rs, k, kw_lp(cx, cy, r, rn, sd, bw, t2))}
    case F.L_path{x0, y0, segs}: Nv{False{}, []}
    case F.L_open{x, y, segs}: Nv{False{}, []}

def kw_nt(+pz: Pz, +f: BD.Fn, +base: U64, +sh: Bool, +thru: Bool, +a: V.Dir, +sd: V.Dir, +rn: F64, +bw: F64, +t2: F64) -> Nv:
  Pz{+ok, +rs, z0, z1} = pz
  BD.Fn{+fnd, +k, +rl, i, j} = f
  +ax = Bool.and(Bool.and(F64.is_eq(V.dr_x(a), 0.0f64), F64.is_eq(V.dr_y(a), 0.0f64)), F64.is_eq(V.dr_z(sd), 0.0f64))
  +wall = Bool.and(U64.is_lt(rl, 8u64), Bool.and(U64.is_lt(1u64, rl), Bool.not(U64.is_eq(rl, 4u64))))
  +good = Bool.and(Bool.and(ok, Bool.and(U64.is_eq(fnd, base), wall)), Bool.and(Bool.and(thru, Bool.not(sh)), ax))
  kw_nt2(lp_nth(F.rg_loops(rs), k), good, rs, k, rn, sd, bw, t2)

def pz_z0(+p: Pz) -> X.Xp:
  Pz{ok, rs, +z0, z1} = p
  z0

def pz_z1(+p: Pz) -> X.Xp:
  Pz{ok, rs, z0, +z1} = p
  z1

def kw_mk(ok: Bool, +v: Nv, +pz: Pz, +b: Body, +c: Cyf, +sd: V.Dir, +l: F64, +z: F64, +sp: V.Vec2, +row: List<&2, F64>, +e: X.Env, +nd: U64, +base: U64) -> NR:
  match ok:
    case True{}: op_prism(nv_rs(v), pz_z0(pz), pz_z1(pz), e, base)
    case False{}: kw_cut(b, cyf_sh(c), cyf_r(c), cyf_o(c), ax_canon(cyf_a(c)), sd, l, Bool.pick(F64, cyf_sh(c), z, V.v2_x(sp)), V.v2_y(sp), row, e, nd)

def kw_go(code: U64, +b: Body, +nm: String, +np: Nat, +c: Cyf, +sd: V.Dir, +l: F64, +z: F64, +row: List<&2, F64>, +sp: V.Vec2, +e: X.Env, +nd: U64,
    +fi: Nat, +pz: Pz, +base: U64, +thru: Bool) -> NR:
  match code:
    case 0u64:
      +v = kw_nt(pz, fn_nth(bd_fns(b), fi), base, cyf_sh(c), thru, ax_canon(cyf_a(c)), sd, cyf_r(c), SD.fv_go(row, 2n), SD.fv_go(row, 5n))
      kw_mk(nv_ok(v), v, pz, b, c, sd, l, z, sp, row, e, nd, base)
    case 1u64: bad("keyway", "node " ++ U64.show(nd), "face-not-found: " ++ nm, "select a face name from the faces verb")
    case 2u64: bad("keyway", "node " ++ U64.show(nd), "ambiguous-face: " ++ nm ++ " was split into " ++ Nat.show(np) ++ " pieces",
      "select one of " ++ nm ++ ".p0 to " ++ nm ++ ".p" ++ Nat.show(Nat.sub(np, 1n)))
    case 3u64: bad("keyway", "node " ++ U64.show(nd), "keyway-face-not-cylindrical: " ++ nm, "keyways act on a cylindrical shaft or hub bore face; select it from faces NODE -f")
    case 4u64: bad("keyway", "node " ++ U64.show(nd), "keyway-side-not-radial: the side must be perpendicular to the axis " ++ dir_s3(ax_canon(cyf_a(c))),
      "use +x, -x, +y, -y, +z or -z perpendicular to the cylinder axis")
    case 5u64: bad("keyway", "node " ++ U64.show(nd), "std-no-record: DIN 6885-1 has no row for d1=" ++ NU.f_show(d_nom(F64.mul(2.0f64, cyf_r(c)))),
      "shaft diameter ranges with records (over-to): " ++ SD.row_keys("key"))
    case 6u64: bad("keyway", "node " ++ U64.show(nd), Bool.pick(String, cyf_sh(c), "keyway-shaft-needs-length: " ++ nm ++ " is a shaft", "keyway-hub-is-through: " ++ nm ++ " is a bore"),
      Bool.pick(String, cyf_sh(c), "write (keyway BASE FACE SIDE L Z) with the keyseat length L and start Z", "write (keyway BASE FACE SIDE through) for a hub keyway"))
    case 7u64: bad("keyway", "node " ++ U64.show(nd), "keyway-outside-face: z=[" ++ NU.f_show(z) ++ ", " ++ NU.f_show(F64.add(z, l)) ++ "] face-span=[" ++
        NU.f_show(V.v2_x(sp)) ++ ", " ++ NU.f_show(V.v2_y(sp)) ++ "] along=" ++ dir_s3(ax_canon(cyf_a(c))) ++ " Z=dot(point,along) frame=node-before-placement",
      kw_fix(F64.is_le(V.v2_x(sp), F64.sub(V.v2_y(sp), l)), sp, l, SD.fv_go(row, 2n)))
    case _: nr_err(T.F_unsupported{}, "keyway", "node " ++ U64.show(nd), "keyway-axis-oblique: " ++ nm, "keyways act on cylinders whose axis is along x, y or z")

def op_keyway(+b: Body, +s: Sel, +side: U64, +ll: X.Xp, +zz: X.Xp, +thru: Bool, +e: X.Env, +nd: U64, +po: Op, +base: U64) -> NR:
  +nm = sel_nm(s)
  +fns = bd_fns(b)
  +fi = name_idx(fns, nm, 0n)
  +np = name_pieces(fns, nm, 0n)
  +br = bd_brep(b)
  +fa = fa_nth(Ty.brep_fas(br), fi)
  +c = cyf_of(fa)
  +row = SD.row("key", d_nom(F64.mul(2.0f64, cyf_r(c))))
  +a = ax_canon(cyf_a(c))
  +sd = side_dir(side)
  +l = Bool.pick(F64, thru, 0.0f64, X.xp_ev(ll, e))
  +z = Bool.pick(F64, thru, 0.0f64, X.xp_ev(zz, e))
  +sp = kw_span(b, fa, a, thru)
  +inside = Bool.or(thru, Bool.and(Bool.and(F64.is_le(F64.sub(V.v2_x(sp), 1.0e-9f64), z), F64.is_le(F64.add(z, l), F64.add(V.v2_y(sp), 1.0e-9f64))),
    F64.is_le(SD.fv_go(row, 2n), l)))
  +radial = Bool.and(U64.is_lt(side, 6u64), F64.is_le(F64.abs(F64.add(F64.add(F64.mul(V.dr_x(sd), V.dr_x(a)), F64.mul(V.dr_y(sd), V.dr_y(a))), F64.mul(V.dr_z(sd), V.dr_z(a)))), 1.0e-12f64))
  +code = Bool.pick(U64, Nat.is_lt(fi, List.length(&2, BD.Fn, fns)),
    Bool.pick(U64, Bool.not(cyf_ok(c)), 3u64, Bool.pick(U64, Bool.not(dir_ax(a)), 8u64, Bool.pick(U64, Bool.not(radial), 4u64,
      Bool.pick(U64, Bool.not(SD.row_ok(row)), 5u64, Bool.pick(U64, Bool.xor(thru, Bool.not(cyf_sh(c))), 6u64, Bool.pick(U64, Bool.not(inside), 7u64, 0u64)))))),
    Bool.pick(U64, Nat.is_lt(0n, np), 2u64, 1u64))
  kw_go(code, b, nm, np, c, sd, l, z, row, sp, e, nd, fi, pz_of(po, e), base, thru)

type Fp is Data:
  Fp{ ok: Bool, r0: F64, r1: F64, z0: F64, z1: F64 }

def fp_big() -> F64:
  1.0e300f64

def fp_eps() -> F64:
  1.0e-6f64

def fp_mk(+ok: Bool, +ra: F64, +rb: F64, +za: F64, +zb: F64) -> Fp:
  Fp{ok, F64.sub(F64.max(0.0f64, ra), fp_eps()), F64.add(rb, fp_eps()), F64.sub(F64.min(za, zb), fp_eps()), F64.add(F64.max(za, zb), fp_eps())}

def hs_fp(+h: Hs, +cell: Bool, +fr: FR, +dp: F64, +e: X.Env) -> Fp:
  Hs{+k, +sz, cls, +x, +y, r} = h
  +rb = hs_bore(h, e)
  +a = SD.fa(sz)
  +q = hs_loc_of(cell, fr, X.xp_ev(x, e), X.xp_ev(y, e))
  +c = fr_o(fr_at(fr, V.v2_x(q), V.v2_y(q)))
  +n = fr_n(fr)
  +ck = Bool.pick(F64, U64.is_eq(k, 3u64), F64.sub(F64.mul(0.5f64, SD.fv(a, 12n)), rb), 0.0f64)
  +rr = Bool.pick(F64, U64.is_eq(k, 2u64), F64.max(rb, F64.mul(0.5f64, SD.fv(a, 8n))),
    Bool.pick(F64, U64.is_eq(k, 5u64), F64.max(rb, F64.mul(0.5f64, SD.fv(a, 0n))), F64.add(rb, F64.mul(1.25f64, ck))))
  +dd = F64.max(dp, F64.max(Bool.pick(F64, U64.is_eq(k, 2u64), SD.fv(a, 9n), 0.0f64), F64.mul(1.25f64, ck)))
  +rc = F64.sqrt(F64.add(F64.mul(V.pt_x(c), V.pt_x(c)), F64.mul(V.pt_y(c), V.pt_y(c))))
  fp_mk(Bool.and(F64.is_eq(V.dr_x(n), 0.0f64), F64.is_eq(V.dr_y(n), 0.0f64)), F64.sub(rc, rr), F64.add(rc, rr),
    F64.sub(V.pt_z(c), F64.mul(V.dr_z(n), dd)), F64.add(V.pt_z(c), F64.mul(V.dr_z(n), F64.mul(0.25f64, ck))))

def hs_fps(hs: List<&2, Hs>, +cell: Bool, +fr: FR, +dp: F64, +e: X.Env) -> List<&2, Fp>:
  match hs:
    case []: []
    case +h <> t: hs_fp(h, cell, fr, dp, e) <> hs_fps(t, cell, fr, dp, e)

def hl_hs(hs: List<&2, Hl>) -> List<&2, Hs>:
  match hs:
    case []: []
    case h <> t:
      Hl{x, y, r} = h
      Hs{0u64, "", "", x, y, r} <> hl_hs(t)

def ft_fps_go(isp: Bool, +b: Body, +f: Sel, +hs: List<&2, Hs>, +d: X.Xp, +thru: Bool, +e: X.Env, +base: U64) -> List<&2, Fp>:
  match isp:
    case True{}: [Fp{False{}, 0.0f64, 0.0f64, 0.0f64, 0.0f64}]
    case False{}:
      +nm = sel_name(b, f, base)
      +fr = frame_of(fa_nth(Ty.brep_fas(bd_brep(b)), name_idx(bd_fns(b), nm, 0n)))
      hs_fps(hs, String.is_empty(sel_nm(f)), fr, Bool.pick(F64, thru, fp_big(), X.xp_ev(d, e)), e)

def ft_fps(+b: Body, +f: Sel, +hs: List<&2, Hs>, +d: X.Xp, +thru: Bool, +e: X.Env, +base: U64) -> List<&2, Fp>:
  ft_fps_go(sel_is_plane(f), b, f, hs, d, thru, e, base)

def kw_fp(+b: Body, +s: Sel, +ll: X.Xp, +zz: X.Xp, +thru: Bool, +e: X.Env) -> Fp:
  +c = cyf_of(fa_nth(Ty.brep_fas(bd_brep(b)), name_idx(bd_fns(b), sel_nm(s), 0n)))
  +row = SD.row("key", d_nom(F64.mul(2.0f64, cyf_r(c))))
  +a = ax_canon(cyf_a(c))
  +o = cyf_o(c)
  +bw = SD.fv_go(row, 2n)
  +lo = kw_lo(cyf_sh(c), cyf_r(c), bw, SD.fv_go(row, 4n))
  +hi = kw_hi(cyf_sh(c), cyf_r(c), SD.fv_go(row, 5n))
  +t0 = Bool.pick(F64, thru, F64.neg(fp_big()), X.xp_ev(zz, e))
  +t1 = Bool.pick(F64, thru, fp_big(), F64.add(X.xp_ev(zz, e), X.xp_ev(ll, e)))
  +ok = Bool.and(Bool.and(F64.is_eq(V.dr_x(a), 0.0f64), F64.is_eq(V.dr_y(a), 0.0f64)), Bool.and(F64.is_eq(V.pt_x(o), 0.0f64), F64.is_eq(V.pt_y(o), 0.0f64)))
  fp_mk(ok, lo, F64.sqrt(F64.add(F64.max(F64.mul(lo, lo), F64.mul(hi, hi)), F64.mul(0.25f64, F64.mul(bw, bw)))), F64.mul(V.dr_z(a), t0), F64.mul(V.dr_z(a), t1))

def fp_no() -> List<&2, Fp>:
  [Fp{False{}, 0.0f64, 0.0f64, 0.0f64, 0.0f64}]

def op_fps(+o: Op, +b: Body, +e: X.Env, +base: U64) -> List<&2, Fp>:
  match o:
    case O_sholes{bs, +f, +hs, +d, +thru}: ft_fps(b, f, hs, d, thru, e, base)
    case O_holes{bs, +f, hs, +d, +thru}: ft_fps(b, f, hl_hs(hs), d, thru, e, base)
    case O_keyway{bs, +f, side, +l, +z, +thru}: [kw_fp(b, f, l, z, thru, e)]
    case _: fp_no()

def xt_cls_ok(+c: String) -> Bool:
  Bool.or(String.is_empty(c), Bool.or(String.eq(c, "4h"), Bool.or(String.eq(c, "6h"), Bool.or(String.eq(c, "6g"), Bool.or(String.eq(c, "6f"), String.eq(c, "6e"))))))

def cy_rad(s: G.GVal) -> F64:
  match s:
    case G.GV_cy{w}:
      G.Cy{o, a, +r} = w
      F64.abs(r)
    case _: F64.nan()

type Xq is Data:
  Xq{ fi: Nat, ea: Nat, eb: Nat, o: V.Point, a: V.Dir, l: F64, rr: F64, rc: F64, tol: F64 }

def xq_of(+x: Bf, +rr: F64, +rc: F64) -> Xq:
  Bf{ok, +fi, +ea, +eb, va, vb, +o, u, +a, +l, ca, cb} = x
  Xq{fi, ea, eb, o, a, l, rr, rc, F64.mul(1.0e-9f64, F64.add(1.0f64, F64.add(rc, l)))}

def xq_fi(+q: Xq) -> Nat:
  Xq{+fi, ea, eb, o, a, l, rr, rc, tol} = q
  fi

def xq_ea(+q: Xq) -> Nat:
  Xq{fi, +ea, eb, o, a, l, rr, rc, tol} = q
  ea

def xq_eb(+q: Xq) -> Nat:
  Xq{fi, ea, +eb, o, a, l, rr, rc, tol} = q
  eb

def xq_rad(+q: Xq, +p: V.Point) -> F64:
  Xq{fi, ea, eb, +o, +a, l, rr, rc, tol} = q
  dlen3(dcross(psub3(p, o), a))

def xq_ax(+q: Xq, +p: V.Point) -> F64:
  Xq{fi, ea, eb, +o, +a, l, rr, rc, tol} = q
  pdot(o, p, a)

def xq_in(+q: Xq, +hi: F64) -> Bool:
  Xq{fi, ea, eb, o, a, l, +rr, rc, +tol} = q
  F64.is_lt(hi, F64.sub(rr, tol))

def xq_out(+q: Xq, +lo: F64) -> Bool:
  Xq{fi, ea, eb, o, a, l, rr, +rc, +tol} = q
  F64.is_lt(F64.add(rc, tol), lo)

def xq_slab(+q: Xq, +z: V.Vec2) -> Bool:
  Xq{fi, ea, eb, o, a, +l, rr, rc, +tol} = q
  Bool.or(F64.is_le(V.v2_y(z), tol), F64.is_le(F64.sub(l, tol), V.v2_x(z)))

def bx8(+bx: List<&2, I.I>) -> List<&2, V.Point>:
  +x = i_nth(bx, 0n)
  +y = i_nth(bx, 1n)
  +z = i_nth(bx, 2n)
  [V.Pt{I.i_lo(x), I.i_lo(y), I.i_lo(z)}, V.Pt{I.i_hi(x), I.i_lo(y), I.i_lo(z)}, V.Pt{I.i_lo(x), I.i_hi(y), I.i_lo(z)}, V.Pt{I.i_hi(x), I.i_hi(y), I.i_lo(z)},
   V.Pt{I.i_lo(x), I.i_lo(y), I.i_hi(z)}, V.Pt{I.i_hi(x), I.i_lo(y), I.i_hi(z)}, V.Pt{I.i_lo(x), I.i_hi(y), I.i_hi(z)}, V.Pt{I.i_hi(x), I.i_hi(y), I.i_hi(z)}]

def ps_rmax(ps: List<&2, V.Point>, +q: Xq, +acc: F64) -> F64:
  match ps:
    case []: acc
    case +p <> t: ps_rmax(t, q, F64.max(acc, xq_rad(q, p)))

def ps_zr(ps: List<&2, V.Point>, +q: Xq, +acc: V.Vec2) -> V.Vec2:
  match ps:
    case []: acc
    case +p <> t: ps_zr(t, q, v2_add(acc, xq_ax(q, p)))

def fd_clr(+d: SO.Fd, +q: Xq) -> Bool:
  +cs = bx8(SO.fd_bx(d))
  Bool.and(Nat.is_eq(List.length(&2, I.I, SO.fd_bx(d)), 3n), Bool.or(xq_in(q, ps_rmax(cs, q, 0.0f64)), xq_slab(q, ps_zr(cs, q, ext0()))))

def sg_min(+q: Xq, +p0: V.Point, +p1: V.Point) -> F64:
  Xq{fi, ea, eb, +o, +a, l, rr, rc, tol} = q
  +w = dcross(psub3(p0, o), a)
  +m = dcross(psub3(p1, p0), a)
  +mm = dlen3(m)
  +t = F64.min(1.0f64, F64.max(0.0f64, F64.neg(F64.div(F64.add(F64.add(F64.mul(V.dr_x(w), V.dr_x(m)), F64.mul(V.dr_y(w), V.dr_y(m))), F64.mul(V.dr_z(w), V.dr_z(m))), F64.mul(mm, mm)))))
  Bool.pick(F64, F64.is_lt(0.0f64, mm), dlen3(V.Dr{F64.add(V.dr_x(w), F64.mul(t, V.dr_x(m))), F64.add(V.dr_y(w), F64.mul(t, V.dr_y(m))), F64.add(V.dr_z(w), F64.mul(t, V.dr_z(m)))}), dlen3(w))

def tri_in(+q: Xq, +p0: V.Point, +p1: V.Point, +p2: V.Point) -> Bool:
  Xq{fi, ea, eb, +o, +a, l, rr, rc, tol} = q
  +s0 = pdot(V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Pt{V.dr_x(dcross(psub3(p1, p0), psub3(o, p0))), V.dr_y(dcross(psub3(p1, p0), psub3(o, p0))), V.dr_z(dcross(psub3(p1, p0), psub3(o, p0)))}, a)
  +s1 = pdot(V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Pt{V.dr_x(dcross(psub3(p2, p1), psub3(o, p1))), V.dr_y(dcross(psub3(p2, p1), psub3(o, p1))), V.dr_z(dcross(psub3(p2, p1), psub3(o, p1)))}, a)
  +s2 = pdot(V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Pt{V.dr_x(dcross(psub3(p0, p2), psub3(o, p2))), V.dr_y(dcross(psub3(p0, p2), psub3(o, p2))), V.dr_z(dcross(psub3(p0, p2), psub3(o, p2)))}, a)
  Bool.or(Bool.and(F64.is_le(0.0f64, s0), Bool.and(F64.is_le(0.0f64, s1), F64.is_le(0.0f64, s2))), Bool.and(F64.is_le(s0, 0.0f64), Bool.and(F64.is_le(s1, 0.0f64), F64.is_le(s2, 0.0f64))))

def rq_rng(+q: Xq, +p0: V.Point, +p1: V.Point, +p2: V.Point) -> V.Vec2:
  V.V2{Bool.pick(F64, tri_in(q, p0, p1, p2), 0.0f64, F64.min(sg_min(q, p0, p1), F64.min(sg_min(q, p1, p2), sg_min(q, p2, p0)))),
    F64.max(xq_rad(q, p0), F64.max(xq_rad(q, p1), xq_rad(q, p2)))}

def cv_rng(c: G.GVal, +q: Xq, +p0: V.Point, +p1: V.Point) -> V.Vec2:
  match c:
    case G.GV_ln{w}: V.V2{sg_min(q, p0, p1), F64.max(xq_rad(q, p0), xq_rad(q, p1))}
    case G.GV_cc{w}:
      G.Cc{+cc, u, v, +r} = w
      +dc = xq_rad(q, cc)
      V.V2{F64.abs(F64.sub(dc, r)), F64.add(dc, r)}
    case G.GV_rq{w}:
      G.Rq{+a0, +a1, +a2, w0, w1, w2} = w
      rq_rng(q, a0, a1, a2)
    case _: V.V2{0.0f64, 1.0e300f64}

def ek_rng(k: Ty.EdgeKind, +q: Xq, +p0: V.Point, +p1: V.Point) -> V.Vec2:
  match k:
    case Ty.EK_curve{c, d}: cv_rng(c, q, p0, p1)
    case _: V.V2{0.0f64, 1.0e300f64}

def ed_rng(+e: Ty.Edge, +q: Xq, +tv: B.Tb<&2, Ty.Vertex>) -> V.Vec2:
  Ty.Ed{g, +v0, +v1, +k} = e
  ek_rng(k, q, vpt(tv, v0, pl_id()), vpt(tv, v1, pl_id()))

def rg_join(+a: V.Vec2, +b: V.Vec2) -> V.Vec2:
  V.V2{F64.min(V.v2_x(a), V.v2_x(b)), F64.max(V.v2_y(a), V.v2_y(b))}

def cs_rng(cs: List<&2, Ty.HCoedge>, +q: Xq, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>, +acc: V.Vec2) -> V.Vec2:
  match cs:
    case []: acc
    case +h <> t: cs_rng(t, q, tc, te, tv, rg_join(acc, ed_rng(B.tb_get(Ty.Edge, te, U32.from_nat(ce_ed(tc, h))), q, tv)))

def lp_xok(+lp: Ty.Loop, +q: Xq, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>) -> Bool:
  +cs = Ty.lp_ces(lp)
  +rg = cs_rng(cs, q, tc, te, tv, V.V2{1.0e300f64, 0.0f64})
  Bool.or(Bool.or(cs_has(cs, tc, xq_ea(q)), cs_has(cs, tc, xq_eb(q))), Bool.or(xq_in(q, V.v2_y(rg)), xq_out(q, V.v2_x(rg))))

def ls_xok_zz(ls: List<&2, Ty.HLoop>, zz: Bool, +q: Xq, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>) -> Bool:
  match ls:
    case []: zz
    case +h <> t:
      match zz:
        case False{}: False{}
        case True{}: ls_xok_zz(t, lp_xok(B.tb_get(Ty.Loop, tl, U32.from_nat(Ty.hlp_idx(h))), q, tc, te, tv), q, tl, tc, te, tv)

def ls_xok(ls: List<&2, Ty.HLoop>, +q: Xq, +tl: B.Tb<&2, Ty.Loop>, +tc: B.Tb<&2, Ty.Coedge>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, Ty.Vertex>) -> Bool:
  ls_xok_zz(ls, True{}, q, tl, tc, te, tv)

type Xt is Data:
  Xt{ q: Xq, tf: B.Tb<&2, Ty.Face>, tl: B.Tb<&2, Ty.Loop>, tc: B.Tb<&2, Ty.Coedge>, te: B.Tb<&2, Ty.Edge>, tv: B.Tb<&2, Ty.Vertex> }

def xt_end(+ls: List<&2, Ty.HLoop>, +x: Xt) -> Bool:
  Xt{+q, tf, +tl, +tc, +te, +tv} = x
  ls_xok(ls, q, tl, tc, te, tv)

def xt_isend(+ls: List<&2, Ty.HLoop>, +x: Xt) -> Bool:
  Xt{+q, tf, +tl, +tc, te, tv} = x
  Bool.or(Nat.is_lt(0n, ls_code(ls, tl, tc, xq_ea(q))), Nat.is_lt(0n, ls_code(ls, tl, tc, xq_eb(q))))

def xt_one(+d: SO.Fd, +x: Xt) -> Bool:
  Xt{+q, +tf, tl, tc, te, tv} = x
  +j = SO.fd_fi(d)
  +ls = Ty.fa_loops(B.tb_get(Ty.Face, tf, U32.from_nat(j)))
  Bool.or(Nat.is_eq(j, xq_fi(q)), Bool.pick(Bool, xt_isend(ls, x), xt_end(ls, x), fd_clr(d, q)))

def xt_fds_zz(fs: List<&2, SO.Fd>, zz: Bool, +x: Xt) -> Bool:
  match fs:
    case []: zz
    case +d <> t:
      match zz:
        case False{}: False{}
        case True{}: xt_fds_zz(t, xt_one(d, x), x)

def xt_fds(fs: List<&2, SO.Fd>, +x: Xt) -> Bool:
  xt_fds_zz(fs, True{}, x)

def xt_ring(+br: Ty.Brep, +q: Xq) -> Bool:
  +fs = SO.fds_of(br)
  Bool.and(Nat.is_eq(List.length(&2, SO.Fd, fs), List.length(&2, Ty.Face, Ty.brep_fas(br))),
    xt_fds(fs, Xt{q, B.tb_of(Ty.Face, Ty.brep_fas(br), Ty.Fa{0u64, Ty.surf_zero(), [], True{}, 0.0f64, 0.0f64}), tl_of(br), tc_of(br), te_of(br), tv_of(br)}))

def xt_bad(+c: U64, +sz: String, +rc: F64, +big: F64, +rr: F64, +nd: U64) -> NR:
  +l = "node " ++ U64.show(nd)
  Bool.pick(NR, U64.is_eq(c, 1u64), bad("xthread", l, "xthread-needs-a-plain-cylinder: the face is not one cylinder between two flat ends square to it in a single solid",
      "select the cylindrical face of a shaft or stud whose two ends are flat faces square to it"),
  Bool.pick(NR, U64.is_eq(c, 2u64), bad("xthread", l, "xthread-diameter-above-major: the face diameter " ++ NU.f_show(F64.mul(2.0f64, rc)) ++ " exceeds the " ++ sz ++ " major diameter " ++ NU.f_show(F64.mul(2.0f64, big)),
      "turn the shaft to the class's major window (std " ++ sz ++ ") before threading it"),
  Bool.pick(NR, U64.is_eq(c, 3u64), bad("xthread", l, "xthread-diameter-below-minor: the face diameter " ++ NU.f_show(F64.mul(2.0f64, rc)) ++ " leaves no " ++ sz ++ " crest above the basic minor diameter " ++ NU.f_show(F64.mul(2.0f64, rr)),
      "thread a shaft whose diameter is inside the class's major window"),
    bad("xthread", l, "thread-model-breaks-out: another face of the part reaches the thread shell between the " ++ NU.f_show(F64.mul(2.0f64, rr)) ++ " minor and " ++ NU.f_show(F64.mul(2.0f64, rc)) ++ " crest diameters",
      "keep the threaded length clear of other features (cross holes, flats, keyways), or keep the thread semantic with (thread ...)"))))

def xt_code(+okb: Bool, +rc: F64, +big: F64, +rr: F64, +p: F64) -> U64:
  Bool.pick(U64, Bool.not(Bool.and(okb, F64.is_eq(rc, rc))), 1u64, Bool.pick(U64, F64.is_lt(F64.mul(big, F64.add(1.0f64, 1.0e-9f64)), rc), 2u64,
    Bool.pick(U64, Bool.or(F64.is_le(rc, rr), F64.is_le(p, HX.wx_of(p, rr, rc))), 3u64, 0u64)))

def xt_build(+b: Body, +x: Bf, +p: F64, +rr: F64, +rc: F64) -> NR:
  NR_ok{thr_mkx(b, x, p, HX.fps_x(p, rr, rc), True{}, thr_ivg(p, rr, rc, F64.mul(0.25f64, p), HX.wx_of(p, rr, rc), True{}, F64.div(p, HX.two_pi()), bf_l(x))),
    Fx{M_remove{}, 4n, 2n, 1n, 0n}}

def xt_rb(ok: Bool, +b: Body, +x: Bf, +p: F64, +rr: F64, +rc: F64, +big: F64, +sz: String, +nd: U64) -> NR:
  match ok:
    case True{}: xt_build(b, x, p, rr, rc)
    case False{}: xt_bad(4u64, sz, rc, big, rr, nd)

def xt_c(c: U64, +b: Body, +x: Bf, +p: F64, +rr: F64, +rc: F64, +big: F64, +sz: String, +nd: U64) -> NR:
  match c:
    case 0u64:
      xt_rb(xt_ring(bd_brep(b), xq_of(x, rr, rc)), b, x, p, rr, rc, big, sz, nd)
    case _: xt_bad(c, sz, rc, big, rr, nd)

def xt_r(+b: Body, +x: Bf, +rc: F64, +big: F64, +p: F64, +sz: String, +nd: U64) -> NR:
  +rr = F64.sub(big, F64.mul(0.5f64, F64.mul(1.0825317547305483f64, p)))
  xt_c(xt_code(bf_ok(x), rc, big, rr, p), b, x, p, rr, rc, big, sz, nd)

def xt_go(+b: Body, +fi: Nat, +sz: String, +nd: U64) -> NR:
  +br = bd_brep(b)
  +rc = cy_rad(Ty.fa_surf(fa_nth(Ty.brep_fas(br), fi)))
  +a = SD.fa(sz)
  xt_r(b, bf_at(fi, br, rc), rc, F64.mul(0.5f64, SD.fv(a, 0n)), SD.fv(a, 1n), sz, nd)

def xt_pre(c: U64, +b: Body, +f: Sel, +sz: String, +cls: String, +nd: U64, +base: U64) -> NR:
  match c:
    case 0u64: xt_go(b, name_idx(bd_fns(b), sel_name(b, f, base), 0n), sz, nd)
    case 1u64: bad("xthread", "node " ++ U64.show(nd), "std-size-unknown: " ++ sz, "sizes with records: " ++ SD.sizes())
    case _: bad("xthread", "node " ++ U64.show(nd), "std-class-unknown: " ++ cls, "use an external class: 4h, 6h, 6g, 6f or 6e")

def xt_root_fb(r: NR, +b: Body) -> NR:
  match r:
    case NR_ok{nb, fx}: NR_ok{nb, fx}
    case NR_err{fk, dg}: NR_ok{b, Fx{M_same{}, 0n, 0n, 0n, 0n}}

def xt_root_sub(rt: NR, +b: Body, +fr: FR, +nd: U64) -> NR:
  match rt:
    case NR_err{fk, dg}: NR_ok{b, Fx{M_same{}, 0n, 0n, 0n, 0n}}
    case NR_ok{+tb, fx}:
      +tbf = {Bd{bd_cells(tb), bd_brep(tb), bd_fns(tb), pl_frame(bd_pl(b), fr), bd_rv(tb), bd_xb(tb)} : Body}
      xt_root_fb(bool_nr(B8.run(B8.tag_diff(), bool_in(b), bool_in(tbf), nd, nd, nd, False{}), b, tbf), b)

def xt_root_bf(ok: Bool, +b: Body, +o: V.Point, +u: V.Dir, +a: V.Dir, +l: F64, +rr: F64, +rc: F64, +nd: U64) -> NR:
  match ok:
    case False{}: NR_ok{b, Fx{M_same{}, 0n, 0n, 0n, 0n}}
    case True{}:
      +rg = {F.Rg{F.L_circ{xk(0.0f64), xk(0.0f64), xk(F64.add(rc, 0.05f64))}, [F.L_circ{xk(0.0f64), xk(0.0f64), xk(rr)}]} : F.Region}
      xt_root_sub(op_prism([rg], xk(0.0f64), xk(l), X.env_of([]), nd), b, FR{True{}, o, u, dcross(a, u), a}, nd)

def xt_root_x(x: Bf, +b: Body, +rr: F64, +rc: F64, +nd: U64) -> NR:
  Bf{+ok, xfi, ea, eb, va, vb, +xo, +xu, +xa, +xl, ca, cb} = x
  xt_root_bf(Bool.and(ok, Bool.and(F64.is_lt(0.0f64, rr), F64.is_lt(rr, rc))), b, xo, xu, xa, xl, rr, rc, nd)

def xt_root(+b: Body, +fi: Nat, +sz: String, +nd: U64) -> NR:
  +br = bd_brep(b)
  +rc = cy_rad(Ty.fa_surf(fa_nth(Ty.brep_fas(br), fi)))
  +a = SD.fa(sz)
  +big = F64.mul(0.5f64, SD.fv(a, 0n))
  +p = SD.fv(a, 1n)
  +rr = F64.sub(big, F64.mul(0.5f64, F64.mul(1.0825317547305483f64, p)))
  xt_root_x(bf_at(fi, br, rc), b, rr, rc, nd)

def xt_root_or(isr: Bool, +b: Body, +f: Sel, +sz: String, +cls: String, +nd: U64, +base: U64) -> NR:
  match isr:
    case True{}: xt_root(b, name_idx(bd_fns(b), sel_name(b, f, base), 0n), sz, nd)
    case False{}: xt_pre(Bool.pick(U64, Bool.not(SD.fa_ok(sz)), 1u64, Bool.pick(U64, Bool.not(xt_cls_ok(cls)), 2u64, 0u64)), b, f, sz, cls, nd, base)

def op_xthread(+b: Body, +f: Sel, +sz: String, +cls: String, +nd: U64, +base: U64) -> NR:
  xt_root_or(String.eq(cls, "__root__"), b, f, sz, cls, nd, base)

def sc_es(+p: F64) -> F64:
  F64.div(F64.add(15.0f64, F64.mul(11.0f64, p)), 1000.0f64)

def sc_rc(+d: F64, +p: F64) -> F64:
  F64.mul(0.5f64, F64.sub(d, F64.mul(2.0f64, sc_es(p))))

def fn_kk(+f: BD.Fn, +k: Nat) -> BD.Fn:
  BD.Fn{+nd, kk, +rl, +i, +j} = f
  BD.Fn{nd, k, rl, i, j}

def fns_kk(fs: List<&2, BD.Fn>, +k: Nat) -> List<&2, BD.Fn>:
  match fs:
    case []: []
    case +f <> t: fn_kk(f, k) <> fns_kk(t, k)

def cl_kk(+c: BD.Cl, +k: Nat) -> BD.Cl:
  BD.Cl{+id, +par, +nd, kk, +lp, +mat, +lo, +hi} = c
  BD.Cl{id, par, nd, k, lp, mat, lo, hi}

def cls_kk(cs: List<&2, BD.Cl>, +k: Nat) -> List<&2, BD.Cl>:
  match cs:
    case []: []
    case +c <> t: cl_kk(c, k) <> cls_kk(t, k)

def bd_kk(+b: Body, +k: Nat) -> Body:
  Bd{+cells, +brep, +fns, +pl, +rv, +xb} = b
  Bd{cls_kk(cells, k), brep, fns_kk(fns, k), pl, rv, xb}

def nr_kk(r: NR, +k: Nat) -> NR:
  match r:
    case NR_ok{+b, +fx}: NR_ok{bd_kk(b, k), fx}
    case NR_err{+fk, +d}: NR_err{fk, d}

def sc_b2(rb: NR, +a: Body, +tag: U64, +nd: U64) -> NR:
  match rb:
    case NR_ok{+b, fx}: bool_nr(B8.run(tag, bool_in(a), bool_in(b), nd, nd, nd, False{}), a, b)
    case NR_err{+fk, +d}: NR_err{fk, d}

def sc_bool(ra: NR, +rb: NR, +tag: U64, +nd: U64) -> NR:
  match ra:
    case NR_ok{+a, fx}: sc_b2(rb, a, tag, nd)
    case NR_err{+fk, +d}: NR_err{fk, d}

def hex_rg(+s: F64) -> F.Region:
  +r = F64.div(s, F64.sqrt(3.0f64))
  +h = F64.mul(0.5f64, r)
  +y = F64.mul(0.5f64, s)
  F.Rg{F.L_path{xk(r), xk(0.0f64), [F.S_line{xk(h), xk(y)}, F.S_line{xk(F64.neg(h)), xk(y)}, F.S_line{xk(F64.neg(r)), xk(0.0f64)},
    F.S_line{xk(F64.neg(h)), xk(F64.neg(y))}, F.S_line{xk(h), xk(F64.neg(y))}]}, []}

def sc_shank(partial: Bool, +d: F64, +rc: F64, +b: F64, +l: F64, +e: X.Env, +nd: U64) -> NR:
  match partial:
    case False{}: op_prism([circ_rg(xk(rc))], xk(0.0f64), xk(l), e, nd)
    case True{}:
      sc_bool(op_prism([circ_rg(xk(rc))], xk(0.0f64), xk(b), e, nd),
        nr_kk(op_prism([circ_rg(xk(F64.mul(0.5f64, d)))], xk(b), xk(l), e, nd), 3n), B8.tag_union(), nd)

def sc_body(+root: Bool, +sz: String, +l: F64, +e: X.Env, +nd: U64) -> NR:
  +a = SD.fa(sz)
  +d = SD.fv(a, 0n)
  +p = SD.fv(a, 1n)
  +b = SD.fv(a, 16n)
  +hk = F64.add(l, SD.fv(a, 7n))
  +rr = F64.sub(F64.mul(0.5f64, d), F64.mul(0.5f64, F64.mul(1.0825317547305483f64, p)))
  +r0 = Bool.pick(F64, root, rr, sc_rc(d, p))
  +sh = sc_shank(F64.is_lt(F64.add(b, 1.0e-9f64), l), d, r0, b, l, e, nd)
  sc_bool(sc_bool(sh,
      nr_kk(op_prism([circ_rg(xk(F64.mul(0.5f64, SD.fv(a, 6n))))], xk(l), xk(hk), e, nd), 1n), B8.tag_union(), nd),
    nr_kk(op_prism([hex_rg(SD.fv(a, 14n))], xk(F64.sub(hk, SD.fv(a, 15n))), xk(F64.add(hk, 1.0f64)), e, nd), 2n), B8.tag_diff(), nd)

def sc_thr(r: NR, +sz: String, +nd: U64) -> NR:
  match r:
    case NR_ok{+b, fx}: xt_go(b, name_idx(bd_fns(b), "n" ++ U64.show(nd) ++ ".c0.wall.0.0", 0n), sz, nd)
    case NR_err{+fk, +d}: NR_err{fk, d}

def sc_go(thr: Bool, +root: Bool, +sz: String, +l: F64, +e: X.Env, +nd: U64) -> NR:
  match thr:
    case True{}: sc_thr(sc_body(False{}, sz, l, e, nd), sz, nd)
    case False{}: sc_body(root, sz, l, e, nd)

def sc_code(+std: String, +sz: String, +l: F64) -> U64:
  Bool.pick(U64, Bool.not(Bool.or(String.eq(std, "ISO4762"), String.eq(std, "__root__"))), 1u64, Bool.pick(U64, Bool.not(SD.fa_ok(sz)), 2u64,
    Bool.pick(U64, Bool.not(F64.is_lt(0.0f64, l)), 3u64, 0u64)))

def sc_pre(c: U64, +std: String, +sz: String, +l: F64, +thr: Bool, +e: X.Env, +nd: U64) -> NR:
  match c:
    case 0u64: sc_go(thr, String.eq(std, "__root__"), sz, l, e, nd)
    case 1u64: bad("screw", "node " ++ U64.show(nd), "screw-standard-unknown: " ++ std, "held: ISO4762 (hexagon socket head cap screw)")
    case 2u64: bad("screw", "node " ++ U64.show(nd), "std-size-unknown: " ++ sz, "sizes with records: " ++ SD.sizes())
    case _: bad("screw", "node " ++ U64.show(nd), "screw-length-not-positive: L=" ++ NU.f_show(l), "give a length above 0")

def op_screw(+std: String, +sz: String, +l: X.Xp, +thr: Bool, +e: X.Env, +nd: U64) -> NR:
  sc_pre(sc_code(std, sz, X.xp_ev(l, e)), std, sz, X.xp_ev(l, e), thr, e, nd)

def bg_v(+g: String, +i: Nat) -> F64:
  SD.fv(SD.brg(g), i)

def bg_h(+g: String, +i: Nat) -> F64:
  F64.mul(0.5f64, bg_v(g, i))

def bg_cl2(+r: List<&2, F64>) -> F64:
  F64.mul(0.0005f64, F64.add(SD.fv_go(r, 2n), SD.fv_go(r, 3n)))

def bg_cl(+g: String) -> F64:
  bg_cl2(SD.row("radial_clearance", bg_v(g, 0n)))

def bg_rg(+g: String) -> F64:
  F64.mul(bg_v(g, 8n), bg_v(g, 4n))

def bg_ci(+g: String) -> F64:
  F64.add(F64.sub(F64.sub(bg_h(g, 5n), bg_h(g, 4n)), F64.mul(0.5f64, bg_cl(g))), bg_rg(g))

def bg_co(+g: String) -> F64:
  F64.sub(F64.add(F64.add(bg_h(g, 5n), bg_h(g, 4n)), F64.mul(0.5f64, bg_cl(g))), bg_rg(g))

def bg_dz(+rg: F64, +u: F64) -> F64:
  F64.sqrt(F64.sub(F64.mul(rg, rg), F64.mul(u, u)))

def bg_in_rg(+a: F64, +rs: F64, +ri: F64, +ci: F64, +rg: F64, +zc: F64, +dz: F64, +bw: F64) -> F.Region:
  path_rg(xk(a), xk(rs), [F.S_arc{xk(F64.add(a, rs)), xk(rs), xk(rs), xk(F64.add(a, rs)), xk(0.0f64), True{}},
    F.S_line{xk(ri), xk(0.0f64)}, F.S_line{xk(ri), xk(F64.sub(zc, dz))},
    F.S_arc{xk(ci), xk(zc), xk(rg), xk(ri), xk(F64.add(zc, dz)), False{}},
    F.S_line{xk(ri), xk(bw)}, F.S_line{xk(F64.add(a, rs)), xk(bw)},
    F.S_arc{xk(F64.add(a, rs)), xk(F64.sub(bw, rs)), xk(rs), xk(a), xk(F64.sub(bw, rs)), True{}}])

def bg_out_rg(+ro: F64, +rs: F64, +rd: F64, +co: F64, +rg: F64, +zc: F64, +dz: F64, +bw: F64) -> F.Region:
  path_rg(xk(ro), xk(0.0f64), [F.S_line{xk(F64.sub(rd, rs)), xk(0.0f64)},
    F.S_arc{xk(F64.sub(rd, rs)), xk(rs), xk(rs), xk(rd), xk(rs), True{}},
    F.S_line{xk(rd), xk(F64.sub(bw, rs))},
    F.S_arc{xk(F64.sub(rd, rs)), xk(F64.sub(bw, rs)), xk(rs), xk(F64.sub(rd, rs)), xk(bw), True{}},
    F.S_line{xk(ro), xk(bw)}, F.S_line{xk(ro), xk(F64.add(zc, dz))},
    F.S_arc{xk(co), xk(zc), xk(rg), xk(ro), xk(F64.sub(zc, dz)), False{}}])

def bg_inner(+g: String, +e: X.Env, +nd: U64) -> NR:
  op_rev([bg_in_rg(bg_h(g, 0n), bg_v(g, 11n), bg_h(g, 6n), bg_ci(g), bg_rg(g), bg_h(g, 2n),
    bg_dz(bg_rg(g), F64.sub(bg_ci(g), bg_h(g, 6n))), bg_v(g, 2n))], e, nd)

def bg_outer(+g: String, +e: X.Env, +nd: U64) -> NR:
  op_rev([bg_out_rg(bg_h(g, 7n), bg_v(g, 11n), bg_h(g, 1n), bg_co(g), bg_rg(g), bg_h(g, 2n),
    bg_dz(bg_rg(g), F64.sub(bg_h(g, 7n), bg_co(g))), bg_v(g, 2n))], e, nd)

def bg_at(r: NR, +g: String, +k: Nat, +e: X.Env, +nd: U64) -> NR:
  match r:
    case NR_ok{+b, fx}:
      nr_kk(op_rot(nr_body(op_move(b, xk(bg_h(g, 5n)), xk(0.0f64), xk(bg_h(g, 2n)), 0u64, e, nd)), 2u64,
        xk(F64.div(F64.mul(360.0f64, n2f(k)), bg_v(g, 3n))), e, nd), k)
    case NR_err{+fk, +d}: NR_err{fk, d}

def bg_balls(+n: Nat, +g: String, +k: Nat, acc: NR, +r: F64, +e: X.Env, +nd: U64) -> NR:
  match n:
    case 0n: acc
    case 1n+(+m): bg_balls(m, g, Nat.add(k, 1n), sc_bool(acc, bg_at(op_rev([sph_rg(xk(r))], e, nd), g, k, e, nd), B8.tag_union(), nd), r, e, nd)

def bg_n(+g: String) -> Nat:
  U64.to_nat(F64.to_u64(bg_v(g, 3n)))

def bg_cage_rg(+g: String) -> F.Region:
  +w = bg_v(g, 4n)
  +x0 = F64.add(bg_h(g, 6n), F64.mul(0.1f64, w))
  +x1 = F64.sub(bg_h(g, 7n), F64.mul(0.1f64, w))
  +z0 = F64.sub(bg_h(g, 2n), F64.mul(0.25f64, w))
  +z1 = F64.add(bg_h(g, 2n), F64.mul(0.675f64, w))
  path_rg(xk(x0), xk(z0), [F.S_line{xk(x1), xk(z0)}, F.S_line{xk(x1), xk(z1)}, F.S_line{xk(x0), xk(z1)}])

def bg_cage(+n: Nat, +g: String, +k: Nat, acc: NR, +e: X.Env, +nd: U64) -> NR:
  match n:
    case 0n: acc
    case 1n+(+m): bg_cage(m, g, Nat.add(k, 1n), sc_bool(acc, bg_at(op_rev([sph_rg(xk(F64.mul(0.525f64, bg_v(g, 4n))))], e, nd), g, Nat.add(k, 1n), e, nd), B8.tag_diff(), nd), e, nd)

def bg_fx(r: NR) -> NR:
  match r:
    case NR_ok{+b, fx}:
      Fx{+mt, +fc, +fm, +sh, +ho} = fx
      NR_ok{b, Fx{M_create{}, fc, fm, sh, ho}}
    case NR_err{+fk, +d}: NR_err{fk, d}

def bg_part_3(is_balls: Bool, +g: String, +e: X.Env, +nd: U64) -> NR:
  match is_balls:
    case True{}: bg_balls(Nat.sub(bg_n(g), 1n), g, 1n, bg_at(op_rev([sph_rg(xk(bg_h(g, 4n)))], e, nd), g, 0n, e, nd), bg_h(g, 4n), e, nd)
    case False{}: bg_cage(bg_n(g), g, 0n, op_rev([bg_cage_rg(g)], e, nd), e, nd)

def bg_part_2(is_outer: Bool, +g: String, +p: String, +e: X.Env, +nd: U64) -> NR:
  match is_outer:
    case True{}: bg_outer(g, e, nd)
    case False{}: bg_part_3(String.eq(p, "balls"), g, e, nd)

def bg_part_1(is_inner: Bool, +g: String, +p: String, +e: X.Env, +nd: U64) -> NR:
  match is_inner:
    case True{}: bg_inner(g, e, nd)
    case False{}: bg_part_2(String.eq(p, "outer"), g, p, e, nd)

def bg_part(+g: String, +p: String, +e: X.Env, +nd: U64) -> NR:
  bg_part_1(String.eq(p, "inner"), g, p, e, nd)

def bg_code(+g: String, +p: String) -> U64:
  Bool.pick(U64, Bool.not(SD.brg_ok(g)), 1u64,
  Bool.pick(U64, Bool.not(Bool.or(String.eq(p, "inner"), Bool.or(String.eq(p, "outer"), Bool.or(String.eq(p, "balls"), String.eq(p, "cage"))))), 2u64,
  Bool.pick(U64, Bool.not(SD.row_ok(SD.row("radial_clearance", bg_v(g, 0n)))), 3u64, 0u64)))

def bg_go(c: U64, +g: String, +p: String, +e: X.Env, +nd: U64) -> NR:
  match c:
    case 0u64: bg_fx(bg_part(g, p, e, nd))
    case 1u64: bad("bearing", "node " ++ U64.show(nd), "bearing-not-in-catalog: " ++ g, "bearings with full records: " ++ SD.brg_names())
    case 2u64: bad("bearing", "node " ++ U64.show(nd), "bearing-part-unknown: " ++ p, "inner, outer, balls or cage")
    case _: bad("bearing", "node " ++ U64.show(nd), "radial-clearance-not-held: bore " ++ NU.f_show(bg_v(g, 0n)), "radial_clearance holds bores over 2.5 up to 30 mm")

def op_bearing(+g: String, +p: String, +e: X.Env, +nd: U64) -> NR:
  bg_go(bg_code(g, p), g, p, e, nd)

def gr_code(+m: F64, +z: F64, +b: F64, +ds: F64, +bore: F64) -> U64:
  Bool.pick(U64, Bool.not(Bool.and(T.is_finite(m), F64.is_lt(0.0f64, m))), 1u64,
  Bool.pick(U64, Bool.or(F64.is_lt(z, 17.0f64), F64.is_lt(41.0f64, z)), 2u64,
  Bool.pick(U64, Bool.not(Bool.and(T.is_finite(b), F64.is_lt(0.0f64, b))), 3u64,
  Bool.pick(U64, Bool.not(Bool.and(F64.is_le(0.0f64, ds), F64.is_le(ds, F64.mul(0.2f64, m)))), 4u64,
  Bool.pick(U64, Bool.not(Bool.and(F64.is_lt(0.0f64, bore), F64.is_lt(bore, F64.sub(F64.mul(0.5f64, F64.mul(m, z)), F64.mul(2.25f64, m))))), 5u64, 0u64)))))

def gr_mk_go(ok: Bool, +rg: F.Region, +b: F64, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case True{}: op_prism([rg], xk(0.0f64), xk(b), e, nd)
    case False{}: bad("gear", "node " ++ U64.show(nd), "gear-arc-not-representable", "report the design: no representable arc centre puts both ends of a flank arc on its circle")

def gr_mk(r: GR.Gr, +b: F64, +e: X.Env, +nd: U64) -> NR:
  GR.Gr{+ok, +rg, nf, dev} = r
  gr_mk_go(ok, rg, b, e, nd)

def gr_go(c: U64, +m: F64, +z: F64, +b: F64, +ds: F64, +bore: F64, +e: X.Env, +nd: U64) -> NR:
  match c:
    case 0u64: gr_mk(GR.gear_rg(GR.gp_of(m, z, ds), bore), b, e, nd)
    case 1u64: bad("gear", "node " ++ U64.show(nd), "gear-module-not-positive", "give a module above 0")
    case 2u64: bad("gear", "node " ++ U64.show(nd), "gear-teeth-not-modelled: z=" ++ NU.f_show(z),
      "the generator builds standard spur gears (no profile shift, ISO 53 profile A) from 17 teeth (fewer are undercut) to 41 teeth (more put the root circle below the base circle); other counts need profile shift or a generated root, which it does not build yet")
    case 3u64: bad("gear", "node " ++ U64.show(nd), "gear-face-width-not-positive", "give a face width above 0")
    case 4u64: bad("gear", "node " ++ U64.show(nd), "gear-thickness-reduction-out-of-range: ds=" ++ NU.f_show(ds), "give a tooth thickness reduction from 0 to 0.2 m (half the circular backlash of the pair)")
    case _: bad("gear", "node " ++ U64.show(nd), "gear-bore-out-of-range: bore radius " ++ NU.f_show(bore), "give a bore radius above 0 and below the root radius less one module")

def op_gear(+m: F64, +z: F64, +b: F64, +ds: F64, +bore: F64, +e: X.Env, +nd: U64) -> NR:
  gr_go(gr_code(m, z, b, ds, bore), m, z, b, ds, bore, e, nd)

def pl_nr(r: NR, +w: String, +id: U64) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+b, +fx}:
      Bool.pick(NR, bd_is_plane(b),
        bad(w, "node " ++ U64.show(id), "datum-plane-not-a-solid: node " ++ U64.show(id) ++ " is a datum plane, which " ++ w ++ " does not take",
          "select a solid node instead of a datum plane"),
        Bool.pick(NR, bd_is_sketch(b),
          bad(w, "node " ++ U64.show(id), "sketch-not-a-solid: node " ++ U64.show(id) ++ " is a sketch, which " ++ w ++ " does not take",
            "extrude or revolve the sketch with (prism (sketch ID) ...), (pad ...), (pocket ...), or (revolve (sketch ID)), or run solve_sketch"),
          NR_ok{b, fx}))

def pl_ms0() -> Ms:
  Ms{I.ipt(0.0f64), I.ipt(0.0f64), 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0n, 0n, 0n, 0n, 0n, 0.0f64}

def plane_body(+pl: Pl) -> Body:
  Bd{[], Ty.Br{[], [], [], [], [], [], [], Ty.Cp{[], []}, 0u64}, [], pl, [], Xb{[pl_ms0()], 0n, False{}, pl_proof(pl), [], [], []}}

def sketch_body(+pl: Pl, +dof: Nat, +red: List<&2, U64>, +rgs: List<&2, F.Region>) -> Body:
  Bd{[], Ty.Br{[], [], [], [], [], [], [], Ty.Cp{[], []}, 0u64}, [], pl, [], Xb{[pl_ms0()], 0n, False{}, SK2.sk_proof_ok(dof, red, rgs), [], [], rgs}}

def pl_rot_loc(p: Pl, +ax: U64, +sc: List<&2, I.I>) -> Pl:
  Pl{+m, +tx, +ty, +tz, +mi, +ti} = p
  +ri = rot_im(ax, i_nth(sc, 0n), i_nth(sc, 1n))
  +r = m3_of(im_mid(ri))
  Pl{m3_mul(m, r), tx, ty, tz, im_mul(mi, ri), ti}

def pl_shift_z(+p: Pl, +d: F64) -> Pl:
  pl_frame(p, FR{True{}, V.Pt{0.0f64, 0.0f64, d}, V.Dr{1.0f64, 0.0f64, 0.0f64}, V.Dr{0.0f64, 1.0f64, 0.0f64}, V.Dr{0.0f64, 0.0f64, 1.0f64}})

def pl_ev_xs(xs: List<&2, X.Xp>, +e: X.Env) -> List<&2, F64>:
  match xs:
    case []: []
    case +x <> t: X.xp_ev(x, e) <> pl_ev_xs(t, e)

def plane_nr_go(ok: Bool, +fr: FR, +nd: U64, +why: String, +fix: String) -> NR:
  match ok:
    case True{}: NR_ok{plane_body(pl_of_fr(fr)), Fx{M_same{}, 0n, 0n, 0n, 0n}}
    case False{}: bad("plane", "node " ++ U64.show(nd), why, fix)

def plane_nr_fr(+fr: FR, +nd: U64, +why: String, +fix: String) -> NR:
  plane_nr_go(fr_ok(fr), fr, nd, why, fix)

type PR is Data:
  PR_ok{ pl: Pl }
  PR_err{ r: NR }

def pl_ref_fa_go(code: U64, +what: String, +b: Body, +nm: String, +fr: FR, +np: Nat, +nd: U64) -> PR:
  match code:
    case 0u64: PR_ok{pl_frame(bd_pl(b), fr)}
    case 1u64: PR_err{bad(what, "node " ++ U64.show(nd), "face-not-found: " ++ nm, "select a face name from the faces verb")}
    case 2u64: PR_err{bad(what, "node " ++ U64.show(nd), "ambiguous-face: " ++ nm ++ " was split into " ++ Nat.show(np) ++ " pieces",
      "select one of " ++ nm ++ ".p0 to " ++ nm ++ ".p" ++ Nat.show(Nat.sub(np, 1n)))}
    case 3u64: PR_err{bad(what, "node " ++ U64.show(nd), "plane-face-not-planar: " ++ nm, "select a planar face or a datum plane")}
    case _: PR_err{bad(what, "node " ++ U64.show(nd), "plane-frame-degenerate: " ++ nm, "the selected planar face does not yield an orthonormal frame")}

def pl_ref_nm(miss: Bool, +b: Body, +f: Sel, +base: U64) -> String:
  match miss:
    case True{}: ""
    case False{}: sel_name(b, f, base)

def pl_ref_lookup(empty: Bool, +what: String, +b: Body, +f: Sel, +nm: String, +fns: List<&2, BD.Fn>, +nf: Nat, +nd: U64) -> PR:
  match empty:
    case True{}: pl_ref_fa_go(1u64, what, b, sel_s(f), fr_bad(), 0n, nd)
    case False{}:
      +fi = name_idx(fns, nm, 0n)
      +np = name_pieces(fns, nm, 0n)
      +fa = fa_nth(Ty.brep_fas(bd_brep(b)), fi)
      +fr = frame_of(fa)
      +code = Bool.pick(U64, Nat.is_lt(fi, nf),
        Bool.pick(U64, fa_planar(fa), Bool.pick(U64, fr_ok(fr), 0u64, 4u64), 3u64),
        Bool.pick(U64, Nat.is_lt(0n, np), 2u64, 1u64))
      pl_ref_fa_go(code, what, b, nm, fr, np, nd)

def pl_ref_fa(+what: String, +base: U64, +f: Sel, +b: Body, +nd: U64) -> PR:
  +fns = bd_fns(b)
  +nf = List.length(&2, BD.Fn, fns)
  +isc = String.is_empty(sel_nm(f))
  +ix = find_cell(BD.cds_of(bd_cells(b)), sel_nd(f), sel_k(f), base)
  +nm = pl_ref_nm(Bool.and(isc, Nat.is_eq(ix, 0n)), b, f, base)
  pl_ref_lookup(String.is_empty(nm), what, b, f, nm, fns, nf, nd)

def pl_ref_pl(ok: Bool, +what: String, +base: U64, +b: Body, +nd: U64) -> PR:
  match ok:
    case True{}: PR_ok{bd_pl(b)}
    case False{}: PR_err{bad(what, "node " ++ U64.show(nd), "not-a-datum-plane: node " ++ U64.show(base) ++ " is not a datum plane",
      "reference a (plane ...) node or select a planar face with (face NODE NAME)")}

def pl_ref_notsk(iss: Bool, +what: String, +base: U64, +f: Sel, +b: Body, +nd: U64) -> PR:
  match iss:
    case True{}: PR_err{bad(what, "node " ++ U64.show(nd), "sketch-has-no-faces: node " ++ U64.show(base) ++ " is a sketch",
      "select a planar face of a solid or a datum plane with (plane ID)")}
    case False{}: pl_ref_fa(what, base, f, b, nd)

def pl_ref_notpl(isp: Bool, +what: String, +base: U64, +f: Sel, +b: Body, +nd: U64) -> PR:
  match isp:
    case True{}: PR_err{bad(what, "node " ++ U64.show(nd), "datum-plane-has-no-faces: node " ++ U64.show(base) ++ " is a datum plane",
      "reference it with (plane " ++ U64.show(base) ++ ") instead of (face ...)")}
    case False{}: pl_ref_notsk(bd_is_sketch(b), what, base, f, b, nd)

def pl_ref_sel(isp: Bool, +what: String, +base: U64, +f: Sel, +b: Body, +nd: U64) -> PR:
  match isp:
    case True{}: pl_ref_pl(bd_is_plane(b), what, base, b, nd)
    case False{}: pl_ref_notpl(bd_is_plane(b), what, base, f, b, nd)

def pl_ref(+what: String, +base: U64, +f: Sel, +b: Body, +nd: U64) -> PR:
  pl_ref_sel(sel_is_plane(f), what, base, f, b, nd)

def pr_pl(r: PR) -> Pl:
  match r:
    case PR_ok{pl}: pl
    case PR_err{e}: pl_id()

def mir_ref_go(sel: Bool, +ax: U64, +f: Sel, +b: Body, +nd: U64) -> PR:
  match sel:
    case True{}: pl_ref("mirror", sel_nd(f), f, b, nd)
    case False{}: PR_ok{pl_frame(pl_id(), fr_std(ax, 0.0f64))}

def mir_ref(+ax: U64, +f: Sel, +b: Body, +nd: U64) -> PR:
  mir_ref_go(U64.is_eq(ax, 9u64), ax, f, b, nd)

def pl_flip(+x: F64, +z: F64) -> Pl:
  Pl{V.M3{x, 0.0f64, 0.0f64, 0.0f64, 1.0f64, 0.0f64, 0.0f64, 0.0f64, z}, 0.0f64, 0.0f64, 0.0f64,
    ipts([x, 0.0f64, 0.0f64, 0.0f64, 1.0f64, 0.0f64, 0.0f64, 0.0f64, z]), ipts([0.0f64, 0.0f64, 0.0f64])}

def im_t(+m: List<&2, I.I>) -> List<&2, I.I>:
  [i_nth(m, 0n), i_nth(m, 3n), i_nth(m, 6n), i_nth(m, 1n), i_nth(m, 4n), i_nth(m, 7n), i_nth(m, 2n), i_nth(m, 5n), i_nth(m, 8n)]

def im_neg(xs: List<&2, I.I>) -> List<&2, I.I>:
  match xs:
    case []: []
    case x <> t: I.ineg(x) <> im_neg(t)

def pl_mids(+mi: List<&2, I.I>, +ti: List<&2, I.I>, +t: List<&2, F64>) -> Pl:
  Pl{m3_of(im_mid(mi)), f_nth(t, 0n), f_nth(t, 1n), f_nth(t, 2n), mi, ti}

def pl_of_im(+mi: List<&2, I.I>, +ti: List<&2, I.I>) -> Pl:
  pl_mids(mi, ti, im_mid(ti))

def pl_inv_go(+mi: List<&2, I.I>, +ti: List<&2, I.I>) -> Pl:
  pl_of_im(mi, im_neg(im_ap(mi, ti)))

def pl_inv(+p: Pl) -> Pl:
  pl_inv_go(im_t(pl_mi(p)), pl_ti(p))

def pl_refl(+q: Pl) -> Pl:
  pl_cat(pl_cat(q, pl_flip(1.0f64, F64.neg(1.0f64))), pl_inv(q))

def bb_mir(b: Bb) -> Bb:
  Bb{x0, x1, y0, y1, z0, z1} = b
  Bb{F64.neg(x1), F64.neg(x0), y0, y1, z0, z1}

def ms_mir(+s: Ms) -> Ms:
  ms_with_bb(s, bb_mir(ms_bb(s)))

def mir_xb(x: Xb, +m: Ms) -> Xb:
  Xb{mx, nc, bo, pr, dl, fk, sk} = x
  Xb{[ms_mir(m)], nc, True{}, pr, dl, [], []}

def mir_pl(+q: Pl, +p: Pl) -> Pl:
  pl_cat(pl_cat(pl_refl(q), p), pl_flip(F64.neg(1.0f64), 1.0f64))

def mir_body(+b: Body, +q: Pl) -> Body:
  Bd{[], B8.mir_brep(bd_brep(b)), bd_fns(b), mir_pl(q, bd_pl(b)), [], mir_xb(bd_xb(b), body_ms(bd_set_pl(b, pl_id())))}

def op_mirror_go(r: PR, +b: Body, +nd: U64) -> NR:
  match r:
    case PR_err{er}: er
    case PR_ok{+q}: NR_ok{mir_body(b, q), Fx{M_same{}, 0n, 0n, 0n, 0n}}

def op_mirror_hx(hx: Bool, +ax: U64, +f: Sel, +b: Body, +b2: Body, +nd: U64) -> NR:
  match hx:
    case True{}: bad("mirror", "node " ++ U64.show(nd), "mirrored-thread-is-left-handed", "mirror the body first and cut its modelled threads afterwards")
    case False{}: op_mirror_go(mir_ref(ax, f, b2, nd), b, nd)

def op_mirror(+ax: U64, +f: Sel, +b: Body, +b2: Body, +nd: U64) -> NR:
  op_mirror_hx(has_hx(b), ax, f, b, b2, nd)

def op_plane_off_go(ok: Bool, +pl: Pl, +d: F64, +nd: U64) -> NR:
  match ok:
    case True{}: NR_ok{plane_body(pl_shift_z(pl, d)), Fx{M_same{}, 0n, 0n, 0n, 0n}}
    case False{}: bad("plane", "node " ++ U64.show(nd), "nonfinite-offset", "use a finite offset distance")

def op_plane_off(r: PR, +d: F64, +nd: U64) -> NR:
  match r:
    case PR_err{er}: er
    case PR_ok{+pl}: op_plane_off_go(T.is_finite(d), pl, d, nd)

def op_plane_ang_go(ok: Bool, +pl: Pl, +ax: U64, +deg: F64, +nd: U64) -> NR:
  match ok:
    case True{}: NR_ok{plane_body(pl_rot_loc(pl, ax, I.sin_cos_deg(deg))), Fx{M_same{}, 0n, 0n, 0n, 0n}}
    case False{}: bad("plane", "node " ++ U64.show(nd), "bad-plane-angle", "give axis x, y or z and a finite angle in degrees with |angle| <= 1000000")

def op_plane_ang(r: PR, +ax: U64, +deg: F64, +nd: U64) -> NR:
  match r:
    case PR_err{er}: er
    case PR_ok{+pl}:
      op_plane_ang_go(Bool.and(U64.is_lt(ax, 3u64), Bool.and(T.is_finite(deg), F64.is_le(F64.abs(deg), 1000000.0f64))), pl, ax, deg, nd)

def op_plane_go(kind: U64, +base: U64, +f: Sel, +ax: U64, +vs: List<&2, F64>, +b: Body, +nd: U64) -> NR:
  match kind:
    case 0u64: plane_nr_fr(fr_std(ax, f_nth(vs, 0n)), nd, "bad-plane-spec", "use xy, yz, xz or zx with an optional finite offset")
    case 1u64: plane_nr_fr(fr_from_on(V.Pt{f_nth(vs, 0n), f_nth(vs, 1n), f_nth(vs, 2n)}, V.Dr{f_nth(vs, 3n), f_nth(vs, 4n), f_nth(vs, 5n)}), nd,
      "plane-normal-degenerate", "give a finite origin and a non-zero finite normal vector")
    case 2u64: plane_nr_fr(fr_ortho(V.Pt{f_nth(vs, 0n), f_nth(vs, 1n), f_nth(vs, 2n)}, V.Dr{f_nth(vs, 3n), f_nth(vs, 4n), f_nth(vs, 5n)},
      V.Dr{f_nth(vs, 6n), f_nth(vs, 7n), f_nth(vs, 8n)}, True{}), nd,
      "plane-frame-degenerate", "give a finite origin and two non-collinear finite direction vectors")
    case 3u64: plane_nr_fr(fr_3pt(V.Pt{f_nth(vs, 0n), f_nth(vs, 1n), f_nth(vs, 2n)}, V.Pt{f_nth(vs, 3n), f_nth(vs, 4n), f_nth(vs, 5n)},
      V.Pt{f_nth(vs, 6n), f_nth(vs, 7n), f_nth(vs, 8n)}), nd,
      "plane-points-collinear", "give three non-collinear finite points")
    case 4u64: op_plane_off(pl_ref("plane", base, f, b, nd), f_nth(vs, 0n), nd)
    case 5u64: op_plane_ang(pl_ref("plane", base, f, b, nd), ax, f_nth(vs, 0n), nd)
    case _: bad("plane", "node " ++ U64.show(nd), "bad-plane-spec",
      "use (plane xy|yz|xz|zx [D]), (plane OX OY OZ NX NY NZ), (plane OX OY OZ UX UY UZ VX VY VZ), (plane 3pt AX..CZ), (plane offset ...), or (plane angle ...)")

def op_plane(+kind: U64, +base: U64, +f: Sel, +ax: U64, +xs: List<&2, X.Xp>, +b: Body, +e: X.Env, +nd: U64) -> NR:
  op_plane_go(kind, base, f, ax, pl_ev_xs(xs, e), b, nd)

def prism_on_nr(t: NR, +pl: Pl) -> NR:
  match t:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+tb, fx}: NR_ok{Bd{bd_cells(tb), bd_brep(tb), bd_fns(tb), pl, bd_rv(tb), bd_xb(tb)}, fx}

def op_prism_on_go(r: PR, +rs: List<&2, F.Region>, +z0: X.Xp, +z1: X.Xp, +e: X.Env, +nd: U64) -> NR:
  match r:
    case PR_err{er}: er
    case PR_ok{+pl}: prism_on_nr(op_prism(rs, z0, z1, e, nd), pl)

def op_prism_on(+f: Sel, +rs: List<&2, F.Region>, +z0: X.Xp, +z1: X.Xp, +b: Body, +e: X.Env, +nd: U64) -> NR:
  op_prism_on_go(pl_ref("prism", sel_nd(f), f, b, nd), rs, z0, z1, e, nd)

def feat_pl_nr(+t: NR, +tag: U64, +b: Body, +pl: Pl, +nd: U64, +kind: U64, +off: Nat) -> NR:
  match t:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+tb, fx}:
      +tool = {Bd{bd_cells(tb), bd_brep(tb), fn_off(bd_fns(tb), off), pl, bd_rv(tb), bd_xb(tb)} : Body}
      feat_nm_one(Nat.is_eq(B8.nsolids(bd_brep(b)), 1n), tag, b, tool, nd, kind)

def feat_pl_reach(+b: Body, pl: Pl) -> F64:
  Pl{m, +tx, +ty, +tz, mi, ti} = pl
  +ms = body_ms(b)
  +cx = F64.mul(0.5f64, F64.add(ms_x0(ms), ms_x1(ms)))
  +cy = F64.mul(0.5f64, F64.add(ms_y0(ms), ms_y1(ms)))
  +cz = F64.mul(0.5f64, F64.add(ms_z0(ms), ms_z1(ms)))
  +span = F64.add(F64.add(F64.sub(ms_x1(ms), ms_x0(ms)), F64.sub(ms_y1(ms), ms_y0(ms))), F64.sub(ms_z1(ms), ms_z0(ms)))
  +dist = F64.add(F64.add(F64.abs(F64.sub(tx, cx)), F64.abs(F64.sub(ty, cy))), F64.abs(F64.sub(tz, cz)))
  F64.add(F64.add(span, dist), 1.0f64)

def feat_pl_go(code: U64, +kind: U64, +b: Body, +pl: Pl, +pnd: U64, +rs: List<&2, F.Region>, +lo: F64, +hi: F64, +e: X.Env, +nd: U64, +off: Nat) -> NR:
  match code:
    case 0u64:
      +tag = Bool.pick(U64, U64.is_eq(kind, 0u64), B8.tag_union(), B8.tag_diff())
      feat_pl_nr(op_prism(rs, xk(lo), xk(hi), e, nd), tag, b, pl, nd, kind, off)
    case 1u64: bad(kind_what(kind), "node " ++ U64.show(nd), "not-a-datum-plane: node " ++ U64.show(pnd) ++ " is not a datum plane",
      "reference a (plane ...) node or select a face with (face NODE NAME)")
    case 2u64: bad(kind_what(kind), "node " ++ U64.show(nd), "plane-frame-degenerate: node " ++ U64.show(pnd),
      "the datum plane does not have an orthonormal frame")
    case _: bad(kind_what(kind), "node " ++ U64.show(nd), "nonpositive-amount", "use a positive finite height or depth")

def op_feat_pl_k(+off: Nat, +kind: U64, +b: Body, +b2: Body, +pnd: U64, +rs: List<&2, F.Region>, +amt: X.Xp, +thru: Bool, +e: X.Env, +nd: U64) -> NR:
  +pl = bd_pl(b2)
  +a = X.xp_ev(amt, e)
  +reach = feat_pl_reach(b, pl)
  +aok = Bool.or(Bool.and(thru, Bool.not(U64.is_eq(kind, 0u64))), Bool.and(T.is_finite(a), F64.is_lt(0.0f64, a)))
  +lo = Bool.pick(F64, U64.is_eq(kind, 0u64), 0.0f64, Bool.pick(F64, thru, F64.neg(reach), F64.neg(a)))
  +hi = Bool.pick(F64, U64.is_eq(kind, 0u64), a, Bool.pick(F64, thru, reach, 0.0f64))
  +code = Bool.pick(U64, bd_is_plane(b2),
    Bool.pick(U64, fr_ok(fr_of_pl(pl)), Bool.pick(U64, aok, 0u64, 3u64), 2u64), 1u64)
  feat_pl_go(code, kind, b, pl, pnd, rs, lo, hi, e, nd, off)

def seal_pl_go(sealed: Bool, +rb: Body, +fx: Fx, +kind: U64, +s: Sel, +nd: U64) -> NR:
  match sealed:
    case False{}: NR_ok{rb, fx}
    case True{}:
      bad(kind_what(kind), "node " ++ U64.show(nd), "feature-sealed-cavity: the cut from " ++ sel_s(s) ++
        " does not open on the boundary and would leave a closed void",
        "place the datum plane on or outside the face the cut opens through, or use through")

def feat_seal_pl_cut(cut: Bool, +rb: Body, +fx: Fx, +kind: U64, +b: Body, +s: Sel, +nd: U64) -> NR:
  match cut:
    case False{}: NR_ok{rb, fx}
    case True{}: seal_pl_go(Nat.is_lt(n_cav(bd_brep(b)), n_cav(bd_brep(rb))), rb, fx, kind, s, nd)

def feat_seal_pl(r: NR, +kind: U64, +b: Body, +s: Sel, +nd: U64) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+rb, fx}:
      feat_seal_pl_cut(Bool.not(U64.is_eq(kind, 0u64)), rb, fx, kind, b, s, nd)

def op_sketch_res(r: SK2.SkRes, +pl: Pl, +nd: U64) -> NR:
  match r:
    case SK2.SK_ok{ps, dof, red, rgs, pts, vars}: NR_ok{sketch_body(pl, dof, red, rgs), Fx{M_same{}, 0n, 0n, 0n, 0n}}
    case SK2.SK_conflict{+ids, +cert}:
      +idstr = SK2.sk_ids_show(ids)
      nr_err(Bool.pick(T.FailKind, cert, T.F_invalid{}, T.F_nonconverged{}), "sketch", "node " ++ U64.show(nd),
        Bool.pick(String, cert, "sketch-constraints-conflict: certified ids=[" ++ idstr ++ "]",
          "sketch-solver-unresolved: ids=[" ++ idstr ++ "]"),
        "relax or remove one of the conflicting constraints (run solve_sketch for details)")
    case SK2.SK_err{k, w, f}: nr_err(k, "sketch", "node " ++ U64.show(nd), w, f)

def op_sketch_pr(r: PR, +sk: SK2.Sk, +e: X.Env, +nd: U64) -> NR:
  match r:
    case PR_err{er}: er
    case PR_ok{+pl}: op_sketch_res(SK2.solve_sk(sk, e), pl, nd)

def op_sketch(hh: Bool, +host: Sel, +sk: SK2.Sk, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match hh:
    case False{}: op_sketch_res(SK2.solve_sk(sk, e), pl_id(), nd)
    case True{}: op_sketch_pr(pl_ref("sketch", sel_nd(host), host, b, nd), sk, e, nd)

def op_prism_sk_rgs(emp: Bool, +rgs: List<&2, F.Region>, +pl: Pl, +sk: U64, +z0: X.Xp, +z1: X.Xp, +e: X.Env, +nd: U64) -> NR:
  match emp:
    case True{}: bad("prism", "node " ++ U64.show(nd), "sketch-has-no-profile: sketch node " ++ U64.show(sk) ++ " defines no profile regions",
      "add at least one (region ...), (path ...), or (circle ...) to the sketch")
    case False{}: prism_on_nr(op_prism(rgs, z0, z1, e, nd), pl)

def op_prism_sk_go(iss: Bool, +sk: U64, +z0: X.Xp, +z1: X.Xp, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match iss:
    case False{}: bad("prism", "node " ++ U64.show(nd), "not-a-sketch: node " ++ U64.show(sk) ++ " is not a sketch",
      "reference a (sketch ...) node or pass explicit (region ...) profiles")
    case True{}:
      +rgs = xb_sk(bd_xb(b))
      op_prism_sk_rgs(Nat.is_eq(List.length(&2, F.Region, rgs), 0n), rgs, bd_pl(b), sk, z0, z1, e, nd)

def op_prism_sk(+sk: U64, +z0: X.Xp, +z1: X.Xp, +b: Body, +e: X.Env, +nd: U64) -> NR:
  op_prism_sk_go(bd_is_sketch(b), sk, z0, z1, b, e, nd)

def rev_up() -> FR:
  FR{True{}, V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Dr{1.0f64, 0.0f64, 0.0f64}, V.Dr{0.0f64, 0.0f64, F64.neg(1.0f64)}, V.Dr{0.0f64, 1.0f64, 0.0f64}}

def rev_turn_go(ok: Bool, +deg: F64, +rgs: List<&2, F.Region>, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case False{}: bad("revolve", "node " ++ U64.show(nd), "revolve-angle-out-of-range: the angle must be more than 0 and at most 360 degrees", "give an angle between 0 and 360 degrees")
    case True{}: sw_ap(F.prof_check(rgs, e), deg, rgs, 0u64, nd)

def rev_turn(+deg: F64, +rgs: List<&2, F.Region>, +e: X.Env, +nd: U64) -> NR:
  rev_turn_go(Bool.and(F64.is_le(0.001f64, deg), F64.is_le(deg, 360.0f64)), deg, rgs, e, nd)

def op_rev_sk_rgs(emp: Bool, +rgs: List<&2, F.Region>, +pl: Pl, +sk: U64, +deg: X.Xp, +e: X.Env, +nd: U64) -> NR:
  match emp:
    case True{}: bad("revolve", "node " ++ U64.show(nd), "sketch-has-no-profile: sketch node " ++ U64.show(sk) ++ " defines no profile regions",
      "add at least one (region ...), (path ...), or (circle ...) to the sketch")
    case False{}: prism_on_nr(rev_turn(X.xp_ev(deg, e), rgs, e, nd), pl_frame(pl, rev_up()))

def op_rev_sk_go(iss: Bool, +sk: U64, +deg: X.Xp, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match iss:
    case False{}: bad("revolve", "node " ++ U64.show(nd), "not-a-sketch: node " ++ U64.show(sk) ++ " is not a sketch",
      "reference a (sketch ...) node or pass explicit (region ...) profiles")
    case True{}:
      +rgs = xb_sk(bd_xb(b))
      op_rev_sk_rgs(Nat.is_eq(List.length(&2, F.Region, rgs), 0n), rgs, bd_pl(b), sk, deg, e, nd)

def op_rev_sk(+sk: U64, +deg: X.Xp, +b: Body, +e: X.Env, +nd: U64) -> NR:
  op_rev_sk_go(bd_is_sketch(b), sk, deg, b, e, nd)

def one_loop(rgs: List<&2, F.Region>) -> Bool:
  match rgs:
    case []: False{}
    case +r <> t: Bool.and(Nat.is_eq(List.length(&2, F.Region, t), 0n), Bool.not(rg_has_h(r)))

def first_out(rgs: List<&2, F.Region>) -> List<&2, F.Loop>:
  match rgs:
    case []: []
    case r <> t: [rg_out(r)]

def pl_fr(p: Pl) -> SK.Fr:
  Pl{m, tx, ty, tz, mi, ti} = p
  V.M3{a0, a1, a2, a3, a4, a5, a6, a7, a8} = m
  SK.Fr{V.Pt{tx, ty, tz}, V.Dr{a0, a3, a6}, V.Dr{a1, a4, a7}, 1.0f64}

def osw_out(r: RV.RR) -> NR:
  RV.RR{+code, lp, b} = r
  match code:
    case 0u64: psw_wpub(bt_check(b, [], pl_id(), "sweep", []))
    case _: pe_nr(F.Er{code, 0n, 0n}, "sweep path")

def osw_pr(sr: F.SR, +ls: List<&2, F.Lp>, +nd: U64) -> NR:
  match sr:
    case F.SR_err{e}: pe_nr(e, "sweep path")
    case F.SR_ok{+sgs}: osw_out(OW.sweep(sgs, ls, nd))

def osw_ck(c: F.CK, +rs: List<&2, F.Region>, +sr: F.SR, +nd: U64) -> NR:
  match c:
    case F.CK_err{e}: sw_pe(e, nd)
    case F.CK_ok{ls, ps}: osw_pr(sr, RV.lps_prep(ls, rls_holes(F.rg_rls(rs, 0n, F.K_free{}))), nd)

def osw_one(ok: Bool, +rs: List<&2, F.Region>, +sr: F.SR, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case False{}: bad("sweep", "node " ++ U64.show(nd), "sweep-needs-one-outline: the section must be one closed outline, with or without holes", "keep one outline in the section")
    case True{}: osw_ck(F.prof_check(rs, e), rs, sr, nd)

def osw_path(l: F.Loop, +rs: List<&2, F.Region>, +e: X.Env, +nd: U64) -> NR:
  match l:
    case F.L_open{x, y, segs}: osw_one(Nat.is_eq(List.length(&2, F.Region, rs), 1n), rs, F.open_ev(x, y, segs, e), e, nd)
    case F.L_path{+x, +y, +segs}: op_sw_path(F.Rg{F.L_path{x, y, segs}, []} <> rs, False{}, e, nd)
    case F.L_circ{+x, +y, +r}: op_sw_path(F.Rg{F.L_circ{x, y, r}, []} <> rs, False{}, e, nd)

def rim_say(+wh: String, +nd: U64, +why: String, +fix: String) -> NR:
  bad(wh, "node " ++ U64.show(nd), why, fix)

def rim_most(+lim: F64) -> String:
  "use at most " ++ NU.f_show(lim)

def rim_no(+code: U64, +lim: F64, +wh: String, +n1: String, +n2: String, +nd: U64) -> NR:
  match code:
    case 1u64: rim_say(wh, nd, "face-not-found: " ++ n1 ++ " or " ++ n2, "select face names from the faces verb")
    case 2u64: rim_say(wh, nd, "faces-share-no-edge: " ++ n1 ++ " " ++ n2, "name two faces that meet along one edge (use the edges verb)")
    case 3u64: rim_say(wh, nd, "rim-needs-a-flat-face: " ++ n1 ++ " " ++ n2, "a rim follows the outline of a flat face; use the edge form for this edge")
    case 4u64: rim_say(wh, nd, "rim-wall-not-straight: " ++ n1 ++ " " ++ n2, "a rim needs lines and arcs whose walls are flat, cylindrical or conical about the face normal")
    case 7u64: rim_say(wh, nd, "rim-taller-than-wall: the wall beside the rim is too short", rim_most(lim))
    case 8u64: rim_say(wh, nd, "rim-meets-another-edge: another edge of the face is too close", rim_most(lim))
    case 10u64: rim_say(wh, nd, "rim-ends-against-wall: the rim runs into a neighbouring wall at a slant", "round the corner where the rim ends first")
    case 12u64: rim_say(wh, nd, "edge-not-convex: " ++ n1 ++ " " ++ n2, "chamfers add no material; an inside edge needs a fillet or a pad")
    case _: rim_say(wh, nd, "rim-corner-too-tight: a corner of the rim has too small a radius", rim_most(lim))

def rim_tool(shut: Bool, +path: F.Loop, +prof: F.Loop, +e: X.Env, +nd: U64) -> NR:
  match shut:
    case True{}: op_sw_path([F.Rg{path, []}, F.Rg{prof, []}], False{}, e, nd)
    case False{}: osw_path(path, [F.Rg{prof, []}], e, nd)

def rim_cut(cvx: Bool, +t: NR, +b: Body, +fr: FR, +nd: U64) -> NR:
  match cvx:
    case True{}: lch_nr(t, b, fr, nd)
    case False{}: lch_un_nr(t, b, fr, nd)

def rim_solo(fl: Bool, +b: Body, +n1: String, +n2: String, +r: X.Xp, +e: X.Env, +nd: U64) -> NR:
  match fl:
    case True{}: op_lfillet(b, n1, n2, r, r, e, nd)
    case False{}: op_lchamf(b, n1, n2, r, e, nd)

def ms_nf(m: Ms) -> Nat:
  Ms{vol, area, x0, x1, y0, y1, z0, z1, nv, ne, nf, ns, genus, lin} = m
  nf

def rim_pub(+br: Ty.Brep, +fns: List<&2, BD.Fn>, +cvx: Bool, +b: Body) -> NR:
  +m = ms_div(br)
  +n = Nat.sub(ms_nf(m), List.length(&2, Ty.Face, Ty.brep_fas(bd_brep(b))))
  NR_ok{Bd{[], br, fns, bd_pl(b), [], Xb{[m], 0n, False{}, "local-blend-certified", [], [], []}},
    Fx{Bool.pick(Mat, cvx, M_remove{}, M_add{}), n, Nat.add(n, 1n), ms_ns(m), ms_genus(m)}}

def rim_try(ok: Bool, +br: Ty.Brep, +fns: List<&2, BD.Fn>, +cvx: Bool, +path: F.Loop, +prof: F.Loop, +fr: ED.EFr, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case True{}: rim_pub(br, fns, cvx, b)
    case False{}: rim_cut(cvx, rim_tool(True{}, path, prof, e, nd), b, efr_to_fr(fr), nd)

def sound(on: Bool, +br: Ty.Brep, +ft: List<&2, U64>, +et: List<&2, U64>) -> Bool:
  match on:
    case False{}: False{}
    case True{}: B8.VR_ok(B8.vcore_t(br, SO.fds_of(br), ft, et))

def rim_lb(l: LB.Lb, +cvx: Bool, +path: F.Loop, +prof: F.Loop, +fr: ED.EFr, +b: Body, +e: X.Env, +nd: U64) -> NR:
  LB.Lb{+ok, +bt, +ft, +et} = l
  BD.Bt{+br, +fns} = bt
  rim_try(sound(ok, br, ft, et), br, fns, cvx, path, prof, fr, b, e, nd)

def rim_run(shut: Bool, +path: F.Loop, +prof: F.Loop, +cvx: Bool, +fr: ED.EFr, +b: Body, +n1: String, +n2: String, +z: F64, +fl: Bool, +e: X.Env, +nd: U64) -> NR:
  match shut:
    case True{}: rim_lb(LB.rim_bt(bd_brep(b), bd_fns(b), n1, n2, fr, cvx, fl, z, nd), cvx, path, prof, fr, b, e, nd)
    case False{}: rim_cut(cvx, rim_tool(False{}, path, prof, e, nd), b, efr_to_fr(fr), nd)

def rim_do(m: RM.Rm, +b: Body, +n1: String, +n2: String, +r: X.Xp, +fl: Bool, +e: X.Env, +nd: U64) -> NR:
  RM.Rm{+code, +lim, +cvx, +shut, +fr, +path, +prof} = m
  match code:
    case 0u64: rim_run(shut, path, prof, cvx, fr, b, n1, n2, X.xp_ev(r, e), fl, e, nd)
    case 9u64: rim_solo(fl, b, n1, n2, r, e, nd)
    case +c: rim_no(c, lim, Bool.pick(String, fl, "fillet", "chamfer"), n1, n2, nd)

def bd_with(+b: Body, bt: BD.Bt) -> Body:
  BD.Bt{+br, +fns} = bt
  Bd{Bool.pick(List<&2, BD.Cl>, Nat.is_eq(List.length(&2, BD.Fn, fns), List.length(&2, BD.Fn, bd_fns(b))), bd_cells(b), []), br, fns, bd_pl(b), bd_rv(b), bd_xb(b)}

def rim_at(+b: Body, +z: F64, +n1: String, +n2: String, +r: X.Xp, +fl: Bool, +e: X.Env, +nd: U64) -> NR:
  rim_do(RM.rim(bd_brep(b), bd_fns(b), n1, n2, z, fl), b, n1, n2, r, fl, e, nd)

def rim_on(ok: Bool, +z: F64, +b: Body, +n1: String, +n2: String, +r: X.Xp, +fl: Bool, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case False{}: rim_say(Bool.pick(String, fl, "fillet", "chamfer"), nd, "degenerate-feature", "use a positive size")
    case True{}: rim_at(bd_with(b, CAP.cap(bd_brep(b), bd_fns(b), n1, n2)), z, n1, n2, r, fl, e, nd)

def op_rim(+b: Body, +n1: String, +n2: String, +r: X.Xp, +fl: Bool, +e: X.Env, +nd: U64) -> NR:
  +z = X.xp_ev(r, e)
  rim_on(fpos(z), z, b, n1, n2, r, fl, e, nd)

def osw_first(ls: List<&2, F.Loop>, +rs: List<&2, F.Region>, +e: X.Env, +nd: U64) -> NR:
  match ls:
    case []: bad("sweep", "node " ++ U64.show(nd), "sketch-has-no-path: the sketch holds no line to follow", "add one (trace ...) or closed outline to the sketch")
    case l <> t: osw_path(l, rs, e, nd)

def op_sw_sk_go(code: U64, +rs: List<&2, F.Region>, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match code:
    case 1u64: bad("sweep", "node " ++ U64.show(nd), "not-a-sketch: a sweep follows a sketch", "reference (sketch ...) nodes for the path and the section")
    case 2u64: bad("sweep", "node " ++ U64.show(nd), "sweep-needs-one-path: the path sketch must hold exactly one path", "keep one path in the sketch")
    case _: prism_on_nr(osw_first(first_out(xb_sk(bd_xb(b))), rs, e, nd), bd_pl(b))

def osw_code(sks: Bool, +b: Body) -> U64:
  match sks:
    case False{}: 1u64
    case True{}: Bool.pick(U64, one_loop(xb_sk(bd_xb(b))), 0u64, 2u64)

def op_sw_sk(own: Bool, +rs: List<&2, F.Region>, +b: Body, +b2: Body, +e: X.Env, +nd: U64) -> NR:
  match own:
    case True{}: op_sw_sk_go(osw_code(bd_is_sketch(b), b), rs, b, e, nd)
    case False{}: op_sw_sk_go(osw_code(Bool.and(bd_is_sketch(b), bd_is_sketch(b2)), b), xb_sk(bd_xb(b2)), b, e, nd)

def loft_ls(l: LO.Ls, +nd: U64) -> NR:
  match l:
    case LO.Ls{ok, +cs}:
      match ok:
        case True{}: sk_go(SK.sk_ok(cs), cs, nd)
        case False{}: bad("loft", "node " ++ U64.show(nd), "loft-outlines-differ: the two outlines have different numbers of edges",
          "give both sketches the same number of lines and arcs, or make one of them a circle")

def loft_eb(eb: F.EV, +la: F.Lp, +fa: SK.Fr, +fb: SK.Fr, +nd: U64) -> NR:
  match eb:
    case F.EV_err{er}: pe_nr(er, "loft profile")
    case F.EV_ok{ls}: loft_ls(LO.sections(la, fa, lp0(ls), fb), nd)

def loft_ea(ea: F.EV, +eb: F.EV, +fa: SK.Fr, +fb: SK.Fr, +nd: U64) -> NR:
  match ea:
    case F.EV_err{er}: pe_nr(er, "loft profile")
    case F.EV_ok{ls}: loft_eb(eb, lp0(ls), fa, fb, nd)

def op_loft_sk_go(code: U64, +b: Body, +b2: Body, +e: X.Env, +nd: U64) -> NR:
  match code:
    case 1u64: bad("loft", "node " ++ U64.show(nd), "not-a-sketch: a loft joins two sketch nodes", "reference two (sketch ...) nodes, or pass a height and two regions")
    case 2u64: bad("loft", "node " ++ U64.show(nd), "loft-needs-one-outline: each sketch must hold exactly one closed outline without holes", "keep one closed outline in each sketch")
    case _: loft_ea(F.loops_ev(first_out(xb_sk(bd_xb(b))), e, 0n), F.loops_ev(first_out(xb_sk(bd_xb(b2))), e, 0n), pl_fr(bd_pl(b)), pl_fr(bd_pl(b2)), nd)

def op_loft_sk(+sk: U64, +to: U64, +b: Body, +b2: Body, +e: X.Env, +nd: U64) -> NR:
  op_loft_sk_go(Bool.pick(U64, Bool.not(Bool.and(bd_is_sketch(b), bd_is_sketch(b2))), 1u64,
    Bool.pick(U64, Bool.not(Bool.and(one_loop(xb_sk(bd_xb(b))), one_loop(xb_sk(bd_xb(b2))))), 2u64, 0u64)), b, b2, e, nd)

def feat_sk_go(code: U64, +kind: U64, +b: Body, +pl: Pl, +snd: U64, +rgs: List<&2, F.Region>, +lo: F64, +hi: F64, +e: X.Env, +nd: U64, +off: Nat) -> NR:
  match code:
    case 0u64:
      +tag = Bool.pick(U64, U64.is_eq(kind, 0u64), B8.tag_union(), B8.tag_diff())
      feat_pl_nr(op_prism(rgs, xk(lo), xk(hi), e, nd), tag, b, pl, nd, kind, off)
    case 1u64: bad(kind_what(kind), "node " ++ U64.show(nd), "not-a-sketch: node " ++ U64.show(snd) ++ " is not a sketch",
      "reference a (sketch ...) node or select a face/plane with explicit regions")
    case 2u64: bad(kind_what(kind), "node " ++ U64.show(nd), "sketch-has-no-profile: sketch node " ++ U64.show(snd) ++ " defines no profile regions",
      "add at least one (region ...), (path ...), or (circle ...) to the sketch")
    case 3u64: bad(kind_what(kind), "node " ++ U64.show(nd), "plane-frame-degenerate: node " ++ U64.show(snd),
      "the sketch host plane does not have an orthonormal frame")
    case _: bad(kind_what(kind), "node " ++ U64.show(nd), "nonpositive-amount", "use a positive finite height or depth")

def op_feat_sk_k(+off: Nat, +kind: U64, +b: Body, +b2: Body, +snd: U64, +amt: X.Xp, +thru: Bool, +e: X.Env, +nd: U64) -> NR:
  +pl = bd_pl(b2)
  +rgs = xb_sk(bd_xb(b2))
  +a = X.xp_ev(amt, e)
  +reach = feat_pl_reach(b, pl)
  +aok = Bool.or(Bool.and(thru, Bool.not(U64.is_eq(kind, 0u64))), Bool.and(T.is_finite(a), F64.is_lt(0.0f64, a)))
  +lo = Bool.pick(F64, U64.is_eq(kind, 0u64), 0.0f64, Bool.pick(F64, thru, F64.neg(reach), F64.neg(a)))
  +hi = Bool.pick(F64, U64.is_eq(kind, 0u64), a, Bool.pick(F64, thru, reach, 0.0f64))
  +code = Bool.pick(U64, bd_is_sketch(b2),
    Bool.pick(U64, Nat.is_lt(0n, List.length(&2, F.Region, rgs)),
      Bool.pick(U64, fr_ok(fr_of_pl(pl)), Bool.pick(U64, aok, 0u64, 4u64), 3u64), 2u64), 1u64)
  feat_sk_go(code, kind, b, pl, snd, rgs, lo, hi, e, nd, off)

def op_feat_sk_chk(ishole: Bool, +kind: U64, +b: Body, +b2: Body, +s: Sel, +amt: X.Xp, +thru: Bool, +e: X.Env, +nd: U64) -> NR:
  match ishole:
    case True{}: bad("holes", "node " ++ U64.show(nd), "holes-does-not-take-sketch", "use (plane ID) or (face NODE NAME) for holes")
    case False{}: feat_seal_pl(op_feat_sk_k(0n, kind, b, b2, sel_nd(s), amt, thru, e, nd), kind, b, s, nd)

def op_feat_p_sk(iss: Bool, +kind: U64, +b: Body, +b2: Body, +s: Sel, +rs: List<&2, F.Region>, +amt: X.Xp, +thru: Bool, +e: X.Env, +nd: U64, +base: U64) -> NR:
  match iss:
    case True{}: op_feat_sk_chk(U64.is_eq(kind, 2u64), kind, b, b2, s, amt, thru, e, nd)
    case False{}: op_feat(kind, b, s, rs, amt, thru, e, nd, base)

def op_feat_p_go(isp: Bool, +kind: U64, +b: Body, +b2: Body, +s: Sel, +rs: List<&2, F.Region>, +amt: X.Xp, +thru: Bool, +e: X.Env, +nd: U64, +base: U64) -> NR:
  match isp:
    case True{}: feat_seal_pl(op_feat_pl_k(0n, kind, b, b2, sel_nd(s), rs, amt, thru, e, nd), kind, b, s, nd)
    case False{}: op_feat_p_sk(sel_is_sketch(s), kind, b, b2, s, rs, amt, thru, e, nd, base)

def op_feat_p(+kind: U64, +b: Body, +b2: Body, +s: Sel, +rs: List<&2, F.Region>, +amt: X.Xp, +thru: Bool, +e: X.Env, +nd: U64, +base: U64) -> NR:
  op_feat_p_go(sel_is_plane(s), kind, b, b2, s, rs, amt, thru, e, nd, base)

def hs_cbo_pl(+bi: Body, +b2: Body, +pnd: U64, +h: Hs, +off: Nat, +e: X.Env, +nd: U64) -> NR:
  Hs{k, +sz, cls, +x, +y, r} = h
  +a = SD.fa(sz)
  +cd = SD.fv(a, 8n)
  +ct = SD.fv(a, 9n)
  hs_cb(op_feat_pl_k(off, 2u64, bi, b2, pnd, [F.Rg{F.L_circ{x, y, xk(F64.mul(0.5f64, cd))}, []}], xk(ct), False{}, e, nd), sz, cd, ct)

def hs_step_pl(k: U64, +bi: Body, +fx: Fx, +b2: Body, +pnd: U64, +h: Hs, +off: Nat, +e: X.Env, +nd: U64) -> NR:
  match k:
    case 2u64: hs_cbo_pl(bi, b2, pnd, h, off, e, nd)
    case _: NR_ok{bi, fx}

def hs_next_pl(r: NR, +b2: Body, +pnd: U64, +h: Hs, +off: Nat, +e: X.Env, +nd: U64) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+bi, fx}:
      Hs{+k, sz, cls, x, y, rr} = h
      hs_step_pl(k, bi, fx, b2, pnd, h, off, e, nd)

def hs_fold_pl(hs: List<&2, Hs>, +r: NR, +b2: Body, +pnd: U64, +off: Nat, +e: X.Env, +nd: U64) -> NR:
  match hs:
    case []: r
    case +h <> +t: hs_fold_pl(t, hs_next_pl(r, b2, pnd, h, off, e, nd), b2, pnd, Nat.add(off, 1n), e, nd)

def ech_place_pl(t: NR, +pl: Pl, +x: F64, +y: F64, +off: Nat) -> NR:
  match t:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+tb, fx}:
      +p = pl_frame(pl, fr_at(fr_id(), x, y))
      NR_ok{{Bd{bd_cells(tb), bd_brep(tb), fn_off(bd_fns(tb), off), p, bd_rv(tb), bd_xb(tb)} : Body}, fx}

def hs_csk_pl(+b2: Body, +h: Hs, +off: Nat, +e: X.Env, +nd: U64) -> NR:
  Hs{k, +sz, cls, +x, +y, r} = h
  +rb = hs_bore(h, e)
  +c = F64.sub(F64.mul(0.5f64, SD.fv(SD.fa(sz), 12n)), rb)
  ech_place_pl(op_rev([ech_rg(True{}, rb, c)], e, nd), bd_pl(b2), X.xp_ev(x, e), X.xp_ev(y, e), off)

def ck_one_pl(is3: Bool, +h: Hs, +b2: Body, +off: Nat, +e: X.Env, +nd: U64, +acc: Tz) -> Tz:
  match is3:
    case False{}: acc
    case True{}: tz_add(acc, hs_csk_pl(b2, h, off, e, nd), nd)

def ck_tools_pl(hs: List<&2, Hs>, +b2: Body, +off: Nat, +e: X.Env, +nd: U64, +acc: Tz) -> Tz:
  match hs:
    case []: acc
    case +h <> t:
      Hs{+k, sz, cls, x, y, r} = h
      ck_tools_pl(t, b2, Nat.add(off, 1n), e, nd, ck_one_pl(U64.is_eq(k, 3u64), h, b2, off, e, nd, acc))

def hs_ck_pl(r: NR, +hs: List<&2, Hs>, +b2: Body, +off: Nat, +e: X.Env, +nd: U64) -> NR:
  match r:
    case NR_err{k, d}: NR_err{k, d}
    case NR_ok{+bi, +fx}: ck_fin(ck_tools_pl(hs, b2, off, e, nd, Tz_no{}), bi, fx, nd)

def thr_c_pl(ok: Bool, +h: Hs, +bi: Body, +fx: Fx, +hs: List<&2, Hs>, +b2: Body, +pnd: U64, +d: X.Xp, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case False{}: thr_pb(h, e, nd)
    case True{}:
      thr_ck(ring_ok(op_feat_pl_k(900n, 2u64, bi, b2, pnd, ring_rgs(hs, fr_id(), False{}, e), d, True{}, e, nd), hs, b2, fr_id(), False{}, e, br_counts(bd_brep(bi))),
        bi, fx, hs, b2, fr_id(), False{}, e, nd)

def thr_b_pl(+x: Hb, +bi: Body, +fx: Fx, +hs: List<&2, Hs>, +b2: Body, +pnd: U64, +d: X.Xp, +e: X.Env, +nd: U64) -> NR:
  Hb{+c, +h} = x
  thr_c_pl(U64.is_eq(c, 0u64), h, bi, fx, hs, b2, pnd, d, e, nd)

def thr_r_pl(r: NR, +hs: List<&2, Hs>, +b2: Body, +pnd: U64, +d: X.Xp, +e: X.Env, +nd: U64) -> NR:
  match r:
    case NR_err{k, dg}: NR_err{k, dg}
    case NR_ok{+bi, +fx}: thr_b_pl(bore_bad(hs, bi, b2, fr_id(), False{}, e), bi, fx, hs, b2, pnd, d, e, nd)

def thr_th_pl(thru: Bool, +r: NR, +hs: List<&2, Hs>, +b2: Body, +pnd: U64, +d: X.Xp, +e: X.Env, +nd: U64) -> NR:
  match thru:
    case False{}:
      bad("holes", "node " ++ U64.show(nd), "thread-model-needs-a-through-hole",
        "model the thread on a through hole: write (holes BASE FACE through (tapped SIZE [CLASS] X Y modelled)); a blind tapped hole keeps the semantic thread (tapped SIZE [CLASS] X Y)")
    case True{}: thr_r_pl(r, hs, b2, pnd, d, e, nd)

def thr_go_pl(mods: Bool, +thru: Bool, +r: NR, +hs: List<&2, Hs>, +b2: Body, +pnd: U64, +d: X.Xp, +e: X.Env, +nd: U64) -> NR:
  match mods:
    case False{}: r
    case True{}: thr_th_pl(thru, r, hs, b2, pnd, d, e, nd)

def hs_go_pl(c: U64, +h: Hs, +b: Body, +b2: Body, +f: Sel, +hs: List<&2, Hs>, +d: X.Xp, +thru: Bool, +e: X.Env, +nd: U64) -> NR:
  match c:
    case 0u64:
      +pnd = sel_nd(f)
      +off = List.length(&2, Hs, hs)
      +r0 = feat_seal_pl(op_feat_pl_k(0n, 2u64, b, b2, pnd, hs_rgs(hs, e), d, thru, e, nd), 2u64, b, f, nd)
      thr_go_pl(hs_mods(hs), thru, hs_post(hs_ck_pl(hs_fold_pl(hs, r0, b2, pnd, off, e, nd), hs, b2, off, e, nd), hs, b2, fr_id(), False{}, e, nd),
        hs, b2, pnd, d, e, nd)
    case _: hs_bad(c, h, nd)

def hb_run_pl(+x: Hb, +b: Body, +b2: Body, +f: Sel, +hs: List<&2, Hs>, +d: X.Xp, +thru: Bool, +e: X.Env, +nd: U64) -> NR:
  Hb{+c, +h} = x
  hs_go_pl(c, h, b, b2, f, hs, d, thru, e, nd)

def op_sholes_p_go(isp: Bool, +b: Body, +b2: Body, +f: Sel, +hs: List<&2, Hs>, +d: X.Xp, +thru: Bool, +e: X.Env, +nd: U64, +base: U64) -> NR:
  match isp:
    case True{}: hb_run_pl(hb_go(hs), b, b2, f, hs, d, thru, e, nd)
    case False{}: op_sholes(b, f, hs, d, thru, e, nd, base)

def op_sholes_p(+b: Body, +b2: Body, +f: Sel, +hs: List<&2, Hs>, +d: X.Xp, +thru: Bool, +e: X.Env, +nd: U64, +base: U64) -> NR:
  op_sholes_p_go(sel_is_plane(f), b, b2, f, hs, d, thru, e, nd, base)

def ph_lin_pz(bad: Bool, +f: Sel, +nx: Nat, +ny: Nat, +dx: F64, +dy: F64, +x0: F64, +y0: F64, +r: F64, +d: X.Xp, +thru: Bool, +b: Body, +b2: Body, +e: X.Env, +nd: U64, +base: U64) -> NR:
  match bad:
    case True{}: why_nr("pattern-holes", nd, "pattern-count-not-admitted")
    case False{}: op_feat_p(2u64, b, b2, f, hls_rgs(hl_grid(nx, 0n, ny, dx, dy, x0, y0, r)), d, thru, e, nd, base)

def op_ph_lin_p(+base: U64, +f: Sel, +nx: U64, +ny: U64, +dx: X.Xp, +dy: X.Xp, +x0: X.Xp, +y0: X.Xp, +r: X.Xp, +d: X.Xp, +thru: Bool, +b: Body, +b2: Body, +e: X.Env, +nd: U64) -> NR:
  ph_lin_pz(Bool.or(U64.is_eq(nx, 0u64), U64.is_eq(ny, 0u64)), f, U64.to_nat(nx), U64.to_nat(ny), X.xp_ev(dx, e), X.xp_ev(dy, e), X.xp_ev(x0, e), X.xp_ev(y0, e), X.xp_ev(r, e), d, thru, b, b2, e, nd, base)

def ph_circ_pa(ok: Bool, +n: Nat, +f: Sel, +rad: F64, +cx: F64, +cy: F64, +r: F64, +d: X.Xp, +thru: Bool, +b: Body, +b2: Body, +e: X.Env, +nd: U64, +base: U64) -> NR:
  match ok:
    case False{}: why_nr("pattern-holes", nd, "pattern-angle-not-certified")
    case True{}: op_feat_p(2u64, b, b2, f, hls_rgs(hl_circ_n(n, rad, cx, cy, r)), d, thru, e, nd, base)

def ph_circ_pn(z: Bool, +n: Nat, +ok: Bool, +f: Sel, +rad: F64, +cx: F64, +cy: F64, +r: F64, +d: X.Xp, +thru: Bool, +b: Body, +b2: Body, +e: X.Env, +nd: U64, +base: U64) -> NR:
  match z:
    case True{}: why_nr("pattern-holes", nd, "pattern-count-not-admitted")
    case False{}: ph_circ_pa(ok, n, f, rad, cx, cy, r, d, thru, b, b2, e, nd, base)

def op_ph_circ_p(+base: U64, +f: Sel, +n: U64, +rad: X.Xp, +cx: X.Xp, +cy: X.Xp, +r: X.Xp, +d: X.Xp, +thru: Bool, +b: Body, +b2: Body, +e: X.Env, +nd: U64) -> NR:
  +rv = X.xp_ev(rad, e)
  +ok = Bool.and(T.is_finite(rv), Bool.or(U64.is_eq(n, 1u64), F64.is_lt(0.0f64, rv)))
  ph_circ_pn(U64.is_eq(n, 0u64), U64.to_nat(n), ok, f, rv, X.xp_ev(cx, e), X.xp_ev(cy, e), X.xp_ev(r, e), d, thru, b, b2, e, nd, base)

def drf_sp_go(ok: Bool, +sp: ED.ToolSpec, +cur: Body, +fn: String, +e: X.Env, +nd: U64) -> NR:
  match ok:
    case False{}: bad("draft", "node " ++ U64.show(nd), "draft-face-parallel-to-pull: " ++ fn, "select planar faces not parallel to the neutral plane")
    case True{}: lch_nr(op_prism([ED.ts_rg(sp)], xk(ED.ts_z0(sp)), xk(ED.ts_z1(sp)), e, nd), cur, efr_to_fr(ED.ts_fr(sp)), nd)

def drf_fa_pl(okpl: Bool, +fr: ED.EFr, +cur: Body, +fi: Nat, +fn: String, +or0: V.Point, +nr0: V.Dir, +dv: F64, +e: X.Env, +nd: U64) -> NR:
  match okpl:
    case False{}: bad("draft", "node " ++ U64.show(nd), "draft-face-not-planar: " ++ fn, "draft faces must be planar")
    case True{}:
      +fp = ED.face_cent(bd_brep(cur), fi)
      +bb = br_bb(bd_brep(cur))
      +span = F64.add(bb_m(bb), 1.0f64)
      +sp = ED.draft_wedge_spec(ED.efr_o(fr), ED.efr_n(fr), fp, or0, nr0, dv, span)
      drf_sp_go(ED.ts_ok(sp), sp, cur, fn, e, nd)

def drf_fa_hit(hit: Bool, +cur: Body, +fi: Nat, +fn: String, +or0: V.Point, +nr0: V.Dir, +dv: F64, +e: X.Env, +nd: U64) -> NR:
  match hit:
    case False{}: bad("draft", "node " ++ U64.show(nd), "face-not-found: " ++ fn, "select planar face names from the faces verb")
    case True{}:
      +fr = ED.face_efr(bd_brep(cur), fi)
      drf_fa_pl(ED.efr_ok(fr), fr, cur, fi, fn, or0, nr0, dv, e, nd)

def drf_one(+cur: Body, +fn: String, +or0: V.Point, +nr0: V.Dir, +dv: F64, +e: X.Env, +nd: U64) -> NR:
  +fns = bd_fns(cur)
  +nf = List.length(&2, BD.Fn, fns)
  +fi = ED.fn_find(fns, fn)
  drf_fa_hit(Nat.is_lt(fi, nf), cur, fi, fn, or0, nr0, dv, e, nd)

def drf_fold(fs: List<&2, String>, +r: NR, +or0: V.Point, +nr0: V.Dir, +dv: F64, +e: X.Env, +nd: U64) -> NR:
  match fs:
    case []: r
    case +fn <> t:
      match r:
        case NR_err{k, dg}: NR_err{k, dg}
        case NR_ok{+cur, fx}: drf_fold(t, drf_one(cur, fn, or0, nr0, dv, e, nd), or0, nr0, dv, e, nd)

def drf_or(r: NR, +fs: List<&2, String>, +or0: V.Point, +nr0: V.Dir, +dv: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match r:
    case NR_ok{+t, +fx}: NR_ok{t, fx}
    case NR_err{k, d}: drf_fold(fs, NR_ok{b, Fx{M_same{}, 0n, 0n, 0n, 0n}}, or0, nr0, dv, e, nd)

def drf_end(alone: Bool, +r: NR, +fs: List<&2, String>, +or0: V.Point, +nr0: V.Dir, +dv: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match alone:
    case True{}: drf_or(r, fs, or0, nr0, dv, b, e, nd)
    case False{}: r

def drf_way(+alone: Bool, +fs: List<&2, String>, +or0: V.Point, +nr0: V.Dir, +dv: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  drf_end(alone, bt_div_nr(shift_nr(SHF.leaned(bd_brep(b), bd_fns(b), fs, SHF.Pull{or0, nr0, F64.div(F64.mul(dv, 3.141592653589793f64), 180.0f64)}), "draft", "draft-consumes-face", nd), bd_pl(b), dels_why(bd_fns(b), 5u64)), fs, or0, nr0, dv, b, e, nd)

def drf_pr(pr: PR, +fs: List<&2, String>, +dv: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match pr:
    case PR_err{er}: er
    case PR_ok{+rpl}:
      +or0 = pl_inv_pt(pl_origin(rpl), bd_pl(b))
      +nr0 = pl_inv_dir(pl_z_dir(rpl), bd_pl(b))
      drf_way(SHF.lone(bd_brep(b), bd_fns(b), fs, nr0), fs, or0, nr0, dv, b, e, nd)

def drf_ref(isp: Bool, +base: U64, +ref: Sel, +fs: List<&2, String>, +dv: F64, +b: Body, +b2: Body, +e: X.Env, +nd: U64) -> NR:
  match isp:
    case True{}: drf_pr(pl_ref("draft", sel_nd(ref), ref, b2, nd), fs, dv, b, e, nd)
    case False{}: drf_pr(pl_ref("draft", base, ref, b, nd), fs, dv, b, e, nd)

def drf_deg(okd: Bool, +base: U64, +ref: Sel, +fs: List<&2, String>, +dv: F64, +b: Body, +b2: Body, +e: X.Env, +nd: U64) -> NR:
  match okd:
    case False{}: why_nr("draft", nd, "degenerate-feature")
    case True{}: drf_ref(sel_is_plane(ref), base, ref, fs, dv, b, b2, e, nd)

def drf_id(id0: Bool, +base: U64, +ref: Sel, +fs: List<&2, String>, +dv: F64, +b: Body, +b2: Body, +e: X.Env, +nd: U64) -> NR:
  match id0:
    case True{}: nr_ident(b, "draft-identity")
    case False{}: drf_deg(Bool.and(T.is_finite(dv), Bool.and(F64.is_lt(0.0f64, dv), F64.is_lt(dv, 89.0f64))), base, ref, fs, dv, b, b2, e, nd)

def drf_nonempty(fs: List<&2, String>, +base: U64, +ref: Sel, +dv: F64, +b: Body, +b2: Body, +e: X.Env, +nd: U64) -> NR:
  match fs:
    case []: why_nr("draft", nd, "degenerate-feature")
    case +h <> t: drf_id(eq0(dv), base, ref, h <> t, dv, b, b2, e, nd)

def op_draft_f(+base: U64, +ref: Sel, +deg: X.Xp, +fs: List<&2, String>, +b: Body, +b2: Body, +e: X.Env, +nd: U64) -> NR:
  drf_nonempty(fs, base, ref, X.xp_ev(deg, e), b, b2, e, nd)

def shf_cyl_c(bad: Bool, +r: F64, +zlo: F64, +zhi: F64, +t: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match bad:
    case True{}: why_nr("shell", nd, "shell-consumes-solid")
    case False{}: sh_diff_k1(op_prism([circ_rg(xk(F64.sub(r, t)))], xk(zlo), xk(zhi), e, nd), b, nd)

def shf_cyl(o: Op, +fs: List<&2, String>, +t: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match o:
    case O_cyl{r0, h0}:
      +rv = X.xp_ev(r0, e)
      +hv = X.xp_ev(h0, e)
      +otop = ED.has_open_z(bd_brep(b), bd_fns(b), fs, True{})
      +obot = ED.has_open_z(bd_brep(b), bd_fns(b), fs, False{})
      +zlo = Bool.pick(F64, obot, F64.neg(t), t)
      +zhi = Bool.pick(F64, otop, F64.add(hv, t), F64.sub(hv, t))
      +bad = Bool.or(Bool.not(F64.is_lt(t, rv)), Bool.not(F64.is_lt(zlo, zhi)))
      shf_cyl_c(bad, rv, zlo, zhi, t, b, e, nd)
    case _: why_nr("shell", nd, "shell-base-not-admitted")

def shf_poly(op: OnePoly, +fs: List<&2, String>, +t: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  OnePoly{ok, +p, +lo, +hi} = op
  match ok:
    case True{}:
      +otop = ED.has_open_z(bd_brep(b), bd_fns(b), fs, True{})
      +obot = ED.has_open_z(bd_brep(b), bd_fns(b), fs, False{})
      +zlo = Bool.pick(F64, obot, F64.sub(lo, t), F64.add(lo, t))
      +zhi = Bool.pick(F64, otop, F64.add(hi, t), F64.sub(hi, t))
      +ts = ED.poly_wall_ts(p, bd_brep(b), bd_fns(b), fs, t)
      sh_poly_z(F64.is_lt(zlo, zhi), p, ts, zlo, zhi, b, e, nd)
    case False{}: sh_any(fs, t, b, nd)

def shf_kind(k: U64, +o: Op, +fs: List<&2, String>, +t: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match k:
    case 2u64: shf_cyl(o, fs, t, b, e, nd)
    case _: shf_poly(one_cell_poly(b), fs, t, b, e, nd)

def shf_miss(miss: Bool, +mnm: String, +o: Op, +fs: List<&2, String>, +t: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match miss:
    case False{}: bad("shell", "node " ++ U64.show(nd), "face-not-found: " ++ mnm, "select face names from the faces verb")
    case True{}: shf_kind(base_kind(o), o, fs, t, b, e, nd)

def shf_t(badt: Bool, +o: Op, +fs: List<&2, String>, +t: F64, +b: Body, +e: X.Env, +nd: U64) -> NR:
  match badt:
    case True{}: why_nr("shell", nd, "degenerate-feature")
    case False{}:
      +mnm = ED.missing_face(fs, bd_fns(b))
      shf_miss(String.is_empty(mnm), mnm, o, fs, t, b, e, nd)

def op_shell_f(+base: U64, +t: X.Xp, +fs: List<&2, String>, +b: Body, +e: X.Env, +nd: U64, +ns: List<&2, Node>) -> NR:
  +tv = X.xp_ev(t, e)
  shf_t(Bool.not(fpos(tv)), unwrap_op(ns, base), fs, tv, b, e, nd)

def op_build(o: Op, +b: Body, +b2: Body, +e: X.Env, +nd: U64, +ns: List<&2, Node>) -> NR:
  match o:
    case O_prism{rs, z0, z1}: op_prism(rs, z0, z1, e, nd)
    case O_box{x, y, z}: op_prism([rect_rg(x, y)], xk(0.0f64), z, e, nd)
    case O_cyl{r, h}: op_prism([circ_rg(r)], xk(0.0f64), h, e, nd)
    case O_pad{base, f, rs, h}: op_feat_p(0u64, b, b2, f, rs, h, False{}, e, nd, base)
    case O_pocket{base, f, rs, d, thru}: op_feat_p(1u64, b, b2, f, rs, d, thru, e, nd, base)
    case O_holes{base, f, hs, d, thru}: op_feat_p(2u64, b, b2, f, hls_rgs(hs), d, thru, e, nd, base)
    case O_sholes{base, f, hs, d, thru}: op_sholes_p(b, b2, f, hs, d, thru, e, nd, base)
    case O_groove{+base, f, std, z}: op_groove(b, f, std, z, e, nd, rev_rs(nd_op(ns, base)), base)
    case O_keyway{+base, f, side, l, z, thru}: op_keyway(b, f, side, l, z, thru, e, nd, nd_op(ns, base), base)
    case O_xthread{+base, f, sz, cls}: op_xthread(b, f, sz, cls, nd, base)
    case O_screw{std, sz, l, thr}: op_screw(std, sz, l, thr, e, nd)
    case O_bearing{g, part}: op_bearing(g, part, e, nd)
    case O_gear{m, z, b, ds, bore}: op_gear(X.xp_ev(m, e), U64.to_f64(z), X.xp_ev(b, e), X.xp_ev(ds, e), X.xp_ev(bore, e), e, nd)
    case O_move{base, tx, ty, tz, q}: op_move(b, tx, ty, tz, q, e, nd)
    case O_rot{base, ax, deg}: op_rot(b, ax, deg, e, nd)
    case O_unk{name}: bad(name, "node " ++ U64.show(nd), "unknown-op", "use box, cylinder, prism, plane, sketch, pad, pocket, holes, move, rotate, mirror, revolve, cone, sphere, torus, sweep, loft, chamfer, fillet, draft, offset, shell, thicken, pattern, pattern-holes, flat, bend, hem, loft-open, sweep-open, patch, thicken-open, naca4, blade or import")
    case O_blob{fmt, payload}: op_blob(fmt, payload, nd)
    case O_revolve{rs}: op_rev(rs, e, nd)
    case O_cone{r, h}: op_rev([cone_rg(r, h)], e, nd)
    case O_sph{r}: op_rev([sph_rg(r)], e, nd)
    case O_tor{bigr, r}: op_rev([tor_rg(bigr, r)], e, nd)
    case O_union{an, bn}: bool_met(bool_run(o, b, b2, nd), b)
    case O_difference{an, bn}: bool_met(bool_run(o, b, b2, nd), b)
    case O_intersection{an, bn}: bool_met(bool_run(o, b, b2, nd), b)
    case O_sw_line{z, rs, g, gd, tw}: op_sw_line(z, rs, g, gd, tw, e, nd)
    case O_sw_arc{deg, rs, g, gd, tw}: op_sw_arc(deg, rs, g, gd, tw, e, nd)
    case O_sw_path{rs, wall}: op_sw_path(rs, wall, e, nd)
    case O_loft{z, bot, top, twist, cont}: op_loft(z, bot, top, twist, cont, e, nd)
    case O_chamfer{base, d}: op_chamfer(base, d, b, e, nd, ns)
    case O_echamf{base, f, cx, cy, r, c, fl}: op_echamf(b, f, cx, cy, r, c, fl, e, nd)
    case O_lchamf{base, sn, n1, n2, c}: own_out(tilt(b), op_lchamf(own_in(tilt(b), b), n1, n2, c, e, nd), b)
    case O_fillet{base, r}: op_fillet(base, r, b, e, nd, ns)
    case O_fillet_e{base, n, r0, r1}: op_fillet_e(base, n, r0, r1, b, e, nd, ns)
    case O_draft{base, inset}: op_draft(base, inset, b, e, nd, ns)
    case O_offset{base, d}: op_offset(base, d, b, e, nd, ns)
    case O_shell{base, t, open}: op_shell(base, t, open, b, e, nd, ns)
    case O_thicken{base, t}: op_thicken(base, t, b, e, nd, ns)
    case O_pat_lin{base, nx, dx, ny, dy, nz, dz}: op_pat_lin(base, nx, dx, ny, dy, nz, dz, b, e, nd)
    case O_pat_circ{base, n, r}: op_pat_circ(base, n, r, b, e, nd)
    case O_ph_lin{base, f, nx, ny, dx, dy, x0, y0, r, d, thru}: op_ph_lin_p(base, f, nx, ny, dx, dy, x0, y0, r, d, thru, b, b2, e, nd)
    case O_ph_circ{base, f, n, rad, cx, cy, r, d, thru}: op_ph_circ_p(base, f, n, rad, cx, cy, r, d, thru, b, b2, e, nd)
    case O_flat{l, w, t}: op_prism([rect_rg(l, w)], xk(0.0f64), t, e, nd)
    case O_bend{base, n, r, deg}: op_sheet(SH.FT_bend{n, r, deg}, base, b, e, nd, ns)
    case O_hem{base, n, l}: op_sheet(SH.FT_hem{n, l}, base, b, e, nd, ns)
    case O_sheet{t, w, l0, bs}: op_gsheet(t, w, l0, bs, e, nd)
    case O_loft_open{z, bot, top, twist, cont}: op_loft_open(z, bot, top, twist, cont, e, nd)
    case O_sw_open{deg, rs, g, gd, tw}: op_sw_open(deg, rs, g, gd, tw, e, nd)
    case O_patch{ps}: op_patch(ps, e, nd)
    case O_thicken_open{base, t}: op_thicken_open(base, t, b, e, nd, ns)
    case O_naca4{m, p, t, c, n}: op_naca4(m, p, t, c, n, e, nd)
    case O_blade{secs, z, tw, tp}: op_blade(secs, z, tw, tp, e, nd, ns)
    case O_skin{secs}: op_skin(secs, e, nd, ns)
    case O_plane{kind, base, f, ax, xs}: op_plane(kind, base, f, ax, xs, b, e, nd)
    case O_prism_on{f, rs, z0, z1}: op_prism_on(f, rs, z0, z1, b, e, nd)
    case O_sketch{hh, host, sk}: op_sketch(hh, host, sk, b, e, nd)
    case O_prism_sk{sk, z0, z1}: op_prism_sk(sk, z0, z1, b, e, nd)
    case O_rev_sk{sk, deg}: op_rev_sk(sk, deg, b, e, nd)
    case O_loft_sk{sk, to}: op_loft_sk(sk, to, b, b2, e, nd)
    case O_sw_sk{sk, +to, rs}: op_sw_sk(U64.is_eq(to, 0u64), rs, b, b2, e, nd)
    case O_lfillet{base, sn, n1, n2, r0, r1}: own_out(tilt(b), op_lfillet(own_in(tilt(b), b), n1, n2, r0, r1, e, nd), b)
    case O_rim{base, sn, n1, n2, r, fl}: own_out(tilt(b), op_rim(own_in(tilt(b), b), n1, n2, r, fl, e, nd), b)
    case O_draft_f{base, ref, deg, fs}: op_draft_f(base, ref, deg, fs, b, b2, e, nd)
    case O_shell_f{base, t, fs}: op_shell_f(base, t, fs, b, e, nd, ns)
    case O_supp{base, txt}: op_move(b, xk(0.0f64), xk(0.0f64), xk(0.0f64), 0u64, e, nd)
    case O_mirror{base, ax, f}: op_mirror(ax, f, b, b2, nd)

def hx_hand(+u: V.Dir, +v: V.Dir, +a: V.Dir, +c: F64, +pl: Pl) -> String:
  +n = dcross(pl_dir(u, pl), pl_dir(v, pl))
  +aw = pl_dir(a, pl)
  +s = F64.add(F64.add(F64.mul(V.dr_x(n), V.dr_x(aw)), F64.mul(V.dr_y(n), V.dr_y(aw))), F64.mul(V.dr_z(n), V.dr_z(aw)))
  Bool.pick(String, F64.is_lt(0.0f64, F64.mul(c, s)), "right", "left")

def hx_deg(+dr: F64, +dz: F64) -> F64:
  r6m(F64.div(F64.mul(KSF.fatan2(F64.abs(dz), F64.abs(dr)), 180.0f64), 3.141592653589793f64))

def hs_sem1(+h: Hs, +root: Bool) -> Hs:
  Hs{+k, +sz, +cls, +x, +y, +r} = h
  Bool.pick(Hs, U64.is_eq(k, 5u64), Bool.pick(Hs, root, Hs{0u64, "", "", x, y, xk(F64.mul(0.5f64, SD.fv(SD.fa(sz), 0n)))}, Hs{4u64, sz, cls, x, y, r}), Hs{k, sz, cls, x, y, r})

def hs_semk(hs: List<&2, Hs>, +root: Bool) -> List<&2, Hs>:
  match hs:
    case []: []
    case +h <> t: hs_sem1(h, root) <> hs_semk(t, root)

def op_semk(o: Op, +root: Bool) -> Op:
  match o:
    case O_sholes{+base, +f, +hs, +d, +thru}: O_sholes{base, f, hs_semk(hs, root), d, thru}
    case O_xthread{+base, +f, +sz, +cls}:
      Bool.pick(Op, root, O_xthread{base, f, sz, "__root__"}, O_move{base, xk(0.0f64), xk(0.0f64), xk(0.0f64), 0u64})
    case O_screw{std, +sz, +l, +thr}:
      Bool.pick(Op, Bool.and(root, thr), O_screw{"__root__", sz, l, False{}}, O_screw{std, sz, l, False{}})
    case _: o

def nds_semk(ns: List<&2, Node>, +root: Bool) -> List<&2, Node>:
  match ns:
    case []: []
    case +n <> t:
      Nd{+id, +o, +it} = n
      Nd{id, op_semk(o, root), it} <> nds_semk(t, root)

def part_semk(+p: Part, +root: Bool) -> Part:
  Pt{+ps, +ns, +ms, +ts, +pts, +asms, +tgs} = p
  Pt{ps, nds_semk(ns, root), ms, ts, pts, asms, tgs}

def tooth_s(+h: Hs, +e: X.Env, +nd: U64, +i: Nat) -> String:
  Hs{+k, +sz, +cls, x, y, r} = h
  +a = SD.fa(sz)
  +pp = SD.fv(a, 1n)
  +rb = hs_bore(h, e)
  Bool.pick(String, U64.is_eq(k, 5u64), "thread-teeth h" ++ U64.show(nd) ++ "-" ++ Nat.show(Nat.add(i, 1n)) ++ " " ++ sz ++ " " ++ hs_cls(cls) ++
    " crest-land=" ++ NU.f_show(r6m(F64.sub(pp, HX.wb_of(pp, rb, F64.mul(0.5f64, SD.fv(a, 0n)))))) ++ " root-flat=" ++ NU.f_show(r6m(F64.mul(0.125f64, pp))) ++
    " (ISO 68-1 internal profile at the " ++ NU.f_show(F64.mul(2.0f64, rb)) ++ " tap drill; min-wall above is measured to the thread root at the major diameter " ++ NU.f_show(SD.fv(a, 0n)) ++ ")\n", "")

def teeth_go(hs: List<&2, Hs>, +e: X.Env, +nd: U64, +i: Nat) -> String:
  match hs:
    case []: ""
    case +h <> t: tooth_s(h, e, nd, i) ++ teeth_go(t, e, nd, Nat.add(i, 1n))

def xtooth_s(+sz: String, +cls: String, +nd: U64) -> String:
  +a = SD.fa(sz)
  +d = SD.fv(a, 0n)
  +pp = SD.fv(a, 1n)
  +rr = F64.sub(F64.mul(0.5f64, d), F64.mul(0.5f64, F64.mul(1.0825317547305483f64, pp)))
  +c = Bool.pick(String, String.is_empty(cls), "6g", cls)
  "thread-teeth x" ++ U64.show(nd) ++ " " ++ sz ++ " " ++ c ++
    " root-flat=" ++ NU.f_show(r6m(F64.mul(0.25f64, pp))) ++
    " (ISO 68-1 external profile; min-wall above is measured to the thread root at the minor diameter " ++ NU.f_show(r6m(F64.mul(2.0f64, rr))) ++ ")\n"

def op_teeth(o: Op, +e: X.Env, +nd: U64) -> String:
  match o:
    case O_sholes{base, f, +hs, d, thru}: teeth_go(hs, e, nd, 0n)
    case O_xthread{base, f, +sz, +cls}: xtooth_s(sz, cls, nd)
    case O_screw{std, +sz, l, thr}:
      match thr:
        case True{}: xtooth_s(sz, "6g", nd)
        case False{}: ""
    case _: ""

def op_isx(o: Op) -> Bool:
  match o:
    case O_xthread{base, f, sz, cls}: True{}
    case _: False{}

def part_op(+p: Part, +nd: U64) -> Op:
  Pt{ps, +ns, ms, ts, pts, asms, tgs} = p
  nd_op(ns, nd)

def part_isx(+p: Part, +nd: U64) -> Bool:
  Pt{ps, +ns, ms, ts, pts, asms, tgs} = p
  op_isx(nd_op(ns, nd))

def part_teeth_go(fuel: Nat, go: Bool, +ns: List<&2, Node>, +e: X.Env, +nd: U64) -> String:
  match fuel:
    case 0n: ""
    case 1n+k:
      match go:
        case False{}: ""
        case True{}:
          +o = nd_op(ns, nd)
          op_teeth(o, e, nd) ++ part_teeth_go(k, op_has_base(o), ns, e, op_base(o))

def part_teeth(+p: Part, +nd: U64) -> String:
  Pt{+ps, +ns, ms, ts, pts, asms, tgs} = p
  part_teeth_go(Nat.add(List.length(&2, Node, ns), 1n), True{}, ns, X.env_of(pvs_of(ps)), nd)

def op_place(o: Op) -> Bool:
  match o:
    case O_move{base, tx, ty, tz, q}: True{}
    case O_rot{base, ax, deg}: True{}
    case O_supp{base, txt}: True{}
    case _: False{}

def hx_guard(hx: Bool, +o: Op, +b: Body, +b2: Body, +e: X.Env, +nd: U64, +ns: List<&2, Node>) -> NR:
  op_build(o, b, b2, e, nd, ns)

def has_hx_if(cond: Bool, +b: Body) -> Bool:
  match cond:
    case False{}: False{}
    case True{}: has_hx(b)

def hit_hx_b2(h1: Bool, +hasb2: Bool, +b2: Body) -> Bool:
  match h1:
    case True{}: True{}
    case False{}: has_hx_if(hasb2, b2)

def hit_hx_chk(pl: Bool, +hasb: Bool, +b: Body, +hasb2: Bool, +b2: Body) -> Bool:
  match pl:
    case True{}: False{}
    case False{}: hit_hx_b2(has_hx_if(hasb, b), hasb2, b2)

def op_takes_plane(o: Op) -> Bool:
  match o:
    case O_move{base, tx, ty, tz, q}: True{}
    case O_rot{base, ax, deg}: True{}
    case O_supp{base, txt}: True{}
    case O_plane{kind, base, f, ax, xs}: True{}
    case O_prism_on{f, rs, z0, z1}: True{}
    case O_sketch{hh, host, sk}: True{}
    case _: False{}

def op_takes_sketch(o: Op) -> Bool:
  match o:
    case O_move{base, tx, ty, tz, q}: True{}
    case O_rot{base, ax, deg}: True{}
    case O_prism_sk{sk, z0, z1}: True{}
    case O_rev_sk{sk, deg}: True{}
    case O_loft_sk{sk, to}: True{}
    case O_sw_sk{sk, to, rs}: True{}
    case O_lfillet{base, nd, n1, n2, r0, r1}: True{}
    case O_rim{base, nd, n1, n2, r, fl}: True{}
    case O_draft_f{base, ref, deg, fs}: True{}
    case O_shell_f{base, t, fs}: True{}
    case O_supp{base, txt}: True{}
    case _: False{}

def has_pl_if(cond: Bool, +b: Body) -> Bool:
  match cond:
    case False{}: False{}
    case True{}: bd_is_plane(b)

def has_sk_if(cond: Bool, +b: Body) -> Bool:
  match cond:
    case False{}: False{}
    case True{}: bd_is_sketch(b)

def hit_pl_chk(+o: Op, +hasb: Bool, +b: Body, +b2: Body) -> Bool:
  Bool.or(has_pl_if(Bool.and(hasb, Bool.not(op_takes_plane(o))), b),
    has_pl_if(op_is_bool(o), b2))

def hit_sk_chk(+o: Op, +hasb: Bool, +b: Body, +b2: Body) -> Bool:
  Bool.or(has_sk_if(Bool.and(hasb, Bool.not(op_takes_sketch(o))), b),
    has_sk_if(op_is_bool(o), b2))

def sk_guard(issk: Bool, +hx: Bool, +o: Op, +b: Body, +b2: Body, +e: X.Env, +nd: U64, +ns: List<&2, Node>) -> NR:
  match issk:
    case False{}: hx_guard(hx, o, b, b2, e, nd, ns)
    case True{}:
      bad(op_name(o), "node " ++ U64.show(nd), "sketch-not-a-solid: " ++ op_name(o) ++ " expects a solid body, not a sketch",
        "extrude or revolve the sketch with (prism (sketch ID) ...), (pad ...), (pocket ...), or (revolve (sketch ID))")

def pl_guard(ispl: Bool, +issk: Bool, +hx: Bool, +o: Op, +b: Body, +b2: Body, +e: X.Env, +nd: U64, +ns: List<&2, Node>) -> NR:
  match ispl:
    case False{}: sk_guard(issk, hx, o, b, b2, e, nd, ns)
    case True{}:
      bad(op_name(o), "node " ++ U64.show(nd), "datum-plane-not-a-solid: " ++ op_name(o) ++ " expects a solid body, not a datum plane",
        "pass a solid node as the base body; use (plane ID) as a feature face selector or in (prism (plane ID) ...)")

def hit_go(hit: Bool, +old: CE, +o: Op, +hasb: Bool, +b: Body, +b2: Body, +e: X.Env, +it: It, +nd: U64,
    +ns: List<&2, Node>) -> NR:
  match hit:
    case True{}: ce_r(old)
    case False{}: publish(pl_guard(hit_pl_chk(o, hasb, b, b2), hit_sk_chk(o, hasb, b, b2), hit_hx_chk(op_place(o), hasb, b, op_has_b2(o), b2), o, b, b2, e, nd, ns), o, hasb, b, it, nd)

def node_hit(has: Bool, +oc: CE, +key: List<&2, U64>) -> Bool:
  match has:
    case False{}: False{}
    case True{}: keq(ce_key(oc), key)

def node_go(okb: Bool, +o: Op, +hasb: Bool, +b: Body, +b2: Body, +e: X.Env, +it: It, +nd: U64,
    +key: List<&2, U64>, +old: List<&2, CE>, +ns: List<&2, Node>) -> NR:
  match okb:
    case False{}: bad(op_name(o), "node " ++ U64.show(nd), "input-node-missing-or-failed", "fix the input node first")
    case True{}:
      +oc = ce_find(old, nd)
      hit_go(node_hit(ce_has(old, nd), oc, key), oc, o, hasb, b, b2, e, it, nd, ns)

type EW is Data:
  EW{ n: Node, lv: Nat, fa: Bool, fb: Bool }

type EC is Data:
  EC{ e: X.Env, old: List<&2, CE>, acc: List<&2, CE>, all: List<&2, Node> }

type NL is Data:
  NL{ id: U64, lv: Nat }

def ew_lv(w: EW) -> Nat:
  EW{n, +lv, fa, fb} = w
  lv

type HK is Data:
  HK{ a: U64, b: U64 }

def hk_mix1(+x: U64) -> U64:
  +z1 = U64.mul(U64.xor(x, U64.div(x, 1073741824u64)), 13787848793156543929u64)
  +z2 = U64.mul(U64.xor(z1, U64.div(z1, 134217728u64)), 10723151780598845931u64)
  U64.xor(z2, U64.div(z2, 2147483648u64))

def hk_mix2(+x: U64) -> U64:
  +z1 = U64.mul(U64.xor(x, U64.div(x, 8589934592u64)), 18397679294719823053u64)
  +z2 = U64.mul(U64.xor(z1, U64.div(z1, 8589934592u64)), 14181476777654086739u64)
  U64.xor(z2, U64.div(z2, 8589934592u64))

def hk_step(h: HK, +v: U64) -> HK:
  HK{+a, +b} = h
  +na = hk_mix1(U64.xor(a, U64.add(v, 11400714819323198485u64)))
  +nb = hk_mix2(U64.xor(b, U64.add(v, na)))
  HK{na, nb}

def hk_list(xs: List<&2, U64>, +h: HK) -> HK:
  match xs:
    case []: hk_step(h, 15284606196452699599u64)
    case +x <> t: hk_list(t, hk_step(h, x))

def hk_opt(has: Bool, +xs: List<&2, U64>, +h: HK) -> HK:
  match has:
    case False{}: hk_step(h, 0u64)
    case True{}: hk_list(xs, hk_step(h, 1u64))

def hk_pair(h: HK) -> List<&2, U64>:
  HK{a, b} = h
  [a, b]

def ce_dummy() -> CE:
  CE{0u64, [], NR_err{T.F_invalid{}, Dg{"", "", "", ""}}}

def ev_base_ce(has: Bool, +acc: List<&2, CE>, +id: U64) -> CE:
  match has:
    case False{}: ce_dummy()
    case True{}: ce_find(acc, id)

def ev_base_ok_has(has_in: Bool, +bc: CE) -> Bool:
  match has_in:
    case False{}: False{}
    case True{}: nr_ok(ce_r(bc))

def ev_base_ok(has: Bool, f: Bool, +acc: List<&2, CE>, +id: U64, +bc: CE) -> Bool:
  match has:
    case False{}: True{}
    case True{}:
      match f:
        case False{}: False{}
        case True{}: ev_base_ok_has(ce_has(acc, id), bc)

def hk_init() -> HK:
  HK{14695981039346656037u64, 7258068421735789309u64}

def ev_one(c: EC, w: EW) -> CE:
  EC{+e, +old, +acc, +all} = c
  EW{n, lv, +fa, +fb} = w
  Nd{+nd, +o, +it} = n
  +hasb = op_has_base(o)
  +hasb2 = op_has_b2(o)
  +bc = ev_base_ce(hasb, acc, op_base(o))
  +bc2 = ev_base_ce(hasb2, acc, op_base2(o))
  +okb = Bool.and(ev_base_ok(hasb, fa, acc, op_base(o), bc), ev_base_ok(hasb2, fb, acc, op_base2(o), bc2))
  +key = hk_pair(hk_opt(hasb2, ce_key(bc2), hk_opt(hasb, ce_key(bc), hk_list(it_w(it), hk_list(op_w(o, e), hk_init())))))
  CE{nd, key, node_go(okb, o, hasb, nr_body(ce_r(bc)), nr_body(ce_r(bc2)), e, it, nd, key, old, all)}

def nl_lv_zz(xs: List<&2, NL>, done: Bool, +acc: Nat, +id: U64) -> Nat:
  match xs:
    case []: acc
    case NL{+i, +l} <> t:
      match done:
        case True{}: acc
        case False{}:
          +hit = U64.is_eq(i, id)
          nl_lv_zz(t, hit, Bool.pick(Nat, hit, l, acc), id)

def nl_lv(xs: List<&2, NL>, +id: U64) -> Nat:
  nl_lv_zz(xs, False{}, 0n, id)

def nl_has_zz(xs: List<&2, NL>, zz: Bool, +id: U64) -> Bool:
  match xs:
    case []: zz
    case NL{+i, l} <> t:
      match zz:
        case True{}: True{}
        case False{}: nl_has_zz(t, U64.is_eq(i, id), id)

def nl_has(xs: List<&2, NL>, +id: U64) -> Bool:
  nl_has_zz(xs, False{}, id)

def nd_op_of(n: Node) -> Op:
  Nd{id, op, it} = n
  op

def ews(ns: List<&2, Node>, +seen: List<&2, NL>) -> List<&2, EW>:
  match ns:
    case []: []
    case +n <> t:
      +o = nd_op_of(n)
      +ia = Bool.and(op_has_base(o), nl_has(seen, op_base(o)))
      +ib = Bool.and(op_has_b2(o), nl_has(seen, op_base2(o)))
      +l = Nat.add(1n, Nat.max(Bool.pick(Nat, ia, nl_lv(seen, op_base(o)), 0n), Bool.pick(Nat, ib, nl_lv(seen, op_base2(o)), 0n)))
      EW{n, l, ia, ib} <> ews(t, NL{nd_id(n), l} <> seen)

def ew_at(ws: List<&2, EW>, +l: Nat) -> List<&2, EW>:
  match ws:
    case []: []
    case +w <> t:
      +r = ew_at(t, l)
      Bool.pick(List<&2, EW>, Nat.is_eq(ew_lv(w), l), w <> r, r)

def ew_max(ws: List<&2, EW>) -> Nat:
  match ws:
    case []: 0n
    case +w <> t: Nat.max(ew_lv(w), ew_max(t))

def ev_lvls(fuel: Nat, +l: Nat, +ws: List<&2, EW>, +e: X.Env, +old: List<&2, CE>, +acc: List<&2, CE>, +all: List<&2, Node>) -> List<&2, CE>:
  match fuel:
    case 0n: acc
    case 1n+f:
      +now = B.pmap_g(~EW, ~EC, ~CE, ~ev_one, 1, EC{e, old, acc, all}, ew_at(ws, l))
      ev_lvls(f, Nat.add(l, 1n), ws, e, old, List.append(&2, CE, now, acc), all)

def ce_at(+id: U64, +c: CE) -> CE:
  CE{id, ce_key(c), ce_r(c)}

def ce_ord(ns: List<&2, Node>, +cs: List<&2, CE>) -> List<&2, CE>:
  match ns:
    case []: []
    case +n <> t:
      +id = nd_id(n)
      ce_at(id, ce_find(cs, id)) <> ce_ord(t, cs)

def ev_nodes(+ns: List<&2, Node>, +e: X.Env, +old: List<&2, CE>, +all: List<&2, Node>) -> List<&2, CE>:
  +ws = ews(ns, [])
  ce_ord(ns, ev_lvls(ew_max(ws), 1n, ws, e, old, [], all))

def ev_go(ok: Bool, +p: Part, +old: List<&2, CE>) -> List<&2, CE>:
  match ok:
    case False{}: [CE{0u64, [], bad("part", "-", "duplicate-node-or-parameter-id", "give every node and parameter a distinct id")}]
    case True{}:
      Pt{ps, +ns, +ms, +ts, pts, asms, tgs} = p
      ev_nodes(ns, X.env_of(pvs_of(ps)), old, ns)

def ev_part(+p: Part, +old: List<&2, CE>) -> List<&2, CE>:
  Pt{+ps, +ns, +ms, +ts, pts, asms, tgs} = p
  ev_go(Bool.not(Bool.or(ids_dup(nd_ids(ns)), ids_dup(pm_ids(ps)))), p, old)

def u_has_zz(xs: List<&2, U64>, zz: Bool, +i: U64) -> Bool:
  match xs:
    case []: zz
    case h <> t:
      match zz:
        case True{}: True{}
        case False{}: u_has_zz(t, U64.is_eq(h, i), i)

def u_has(xs: List<&2, U64>, +i: U64) -> Bool:
  u_has_zz(xs, False{}, i)

def need_push(+o: Op, +t: List<&2, U64>) -> List<&2, U64>:
  +t2 = Bool.pick(List<&2, U64>, op_has_b2(o), op_base2(o) <> t, t)
  Bool.pick(List<&2, U64>, op_has_base(o), op_base(o) <> t2, t2)

def nd_need(fuel: Nat, +ns: List<&2, Node>, todo: List<&2, U64>, +acc: List<&2, U64>) -> List<&2, U64>:
  match fuel:
    case 0n: acc
    case 1n+f:
      match todo:
        case []: acc
        case +h <> +t:
          +seen = u_has(acc, h)
          nd_need(f, ns, Bool.pick(List<&2, U64>, seen, t, need_push(nd_op(ns, h), t)), Bool.pick(List<&2, U64>, seen, acc, h <> acc))

def nd_keep(ns: List<&2, Node>, +keep: List<&2, U64>) -> List<&2, Node>:
  match ns:
    case []: []
    case +n <> t:
      +r = nd_keep(t, keep)
      Bool.pick(List<&2, Node>, u_has(keep, nd_id(n)), n <> r, r)

def ev_sub(ok: Bool, +ps: List<&2, Param>, +sub: List<&2, Node>, +all: List<&2, Node>, +old: List<&2, CE>) -> List<&2, CE>:
  match ok:
    case False{}: [CE{0u64, [], bad("part", "-", "duplicate-node-or-parameter-id", "give every node and parameter a distinct id")}]
    case True{}: ev_nodes(sub, X.env_of(pvs_of(ps)), old, all)

def ev_for(+p: Part, +ids: List<&2, U64>, +old: List<&2, CE>) -> List<&2, CE>:
  Pt{+ps, +ns, +ms, +ts, pts, asms, tgs} = p
  +fuel = Nat.add(Nat.mul(3n, List.length(&2, Node, ns)), Nat.add(List.length(&2, U64, ids), 1n))
  ev_sub(Bool.not(Bool.or(ids_dup(nd_ids(ns)), ids_dup(pm_ids(ps)))), ps, nd_keep(ns, nd_need(fuel, ns, ids, [])), ns, old)

