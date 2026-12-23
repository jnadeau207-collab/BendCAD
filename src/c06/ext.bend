import Base
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c04/types.bend as Ty
import ../c07/sol.bend as SO
import ../c07/ivx.bend as X
import ../c07/mem.bend as Mm
import ../base/par.bend as B
import ../k1/sf.bend as KS
import ../k1/fb.bend as FB
import ./iv.bend as I

type Bx is Data:
  Bx{ x0: F64, x1: F64, y0: F64, y1: F64, z0: F64, z1: F64 }

def pd(+p: V.Point, +d: V.Dir) -> F64:
  F64.add(F64.add(F64.mul(V.pt_x(p), V.dr_x(d)), F64.mul(V.pt_y(p), V.dr_y(d))), F64.mul(V.pt_z(p), V.dr_z(d)))

def none() -> F64:
  F64.neg(1.0e300f64)

def arc_in(+t: F64, +lo: F64, +hi: F64) -> Bool:
  Bool.and(F64.is_le(F64.sub(lo, 1.0e-9f64), t), F64.is_le(t, F64.add(hi, 1.0e-9f64)))

def th(+t: F64) -> F64:
  F64.mul(4.0f64, KS.fatan2(t, 1.0f64))

def cc_sup(+w: G.Circle3, +d: G.Dom, +n: V.Dir) -> F64:
  G.Cc{+c, +u, +v, +r} = w
  G.Dom{+lo, +hi} = d
  +x = KS.dot(u, n)
  +y = KS.dot(v, n)
  Bool.pick(F64, arc_in(KS.fatan2(y, x), th(F64.min(lo, hi)), th(F64.max(lo, hi))),
    F64.add(pd(c, n), F64.mul(r, F64.sqrt(F64.add(F64.mul(x, x), F64.mul(y, y))))), none())

def rq_at(+x: F64, +a: F64, +b: F64, +c: F64, +w0: F64, +w1: F64, +w2: F64) -> F64:
  +ok = Bool.and(F64.is_lt(0.0f64, x), F64.is_lt(x, 1.0e12f64))
  +z = Bool.pick(F64, ok, x, 0.0f64)
  +q = F64.mul(2.0f64, F64.mul(w1, z))
  +s = F64.mul(w2, F64.mul(z, z))
  Bool.pick(F64, ok, F64.div(F64.add(F64.add(F64.mul(w0, a), F64.mul(q, b)), F64.mul(s, c)), F64.add(F64.add(w0, q), s)), none())

def bz_at(+x: F64, +a: F64, +b: F64, +c: F64, +e: F64) -> F64:
  +ok = Bool.and(F64.is_lt(0.0f64, x), F64.is_lt(x, 1.0e12f64))
  +t = Bool.pick(F64, ok, F64.div(x, F64.add(1.0f64, x)), 0.0f64)
  +s = F64.sub(1.0f64, t)
  Bool.pick(F64, ok, F64.add(F64.add(F64.mul(F64.mul(s, F64.mul(s, s)), a), F64.mul(F64.mul(3.0f64, F64.mul(t, F64.mul(s, s))), b)),
    F64.add(F64.mul(F64.mul(3.0f64, F64.mul(s, F64.mul(t, t))), c), F64.mul(F64.mul(t, F64.mul(t, t)), e))), none())

def root_q(+a: F64, +b: F64, +c: F64) -> F64:
  +s = F64.sqrt(F64.max(0.0f64, F64.sub(F64.mul(b, b), F64.mul(4.0f64, F64.mul(a, c)))))
  F64.mul(F64.neg(0.5f64), Bool.pick(F64, F64.is_lt(b, 0.0f64), F64.sub(b, s), F64.add(b, s)))

def rq_sup(+w: G.RQBez, +n: V.Dir) -> F64:
  G.Rq{+p0, +p1, +p2, +w0, +w1, +w2} = w
  +a = pd(p0, n)
  +b = pd(p1, n)
  +c = pd(p2, n)
  +k2 = F64.mul(F64.mul(w1, w2), F64.sub(c, b))
  +k1 = F64.mul(F64.mul(w0, w2), F64.sub(c, a))
  +k0 = F64.mul(F64.mul(w0, w1), F64.sub(b, a))
  +q = root_q(k2, k1, k0)
  F64.max(rq_at(F64.div(q, k2), a, b, c, w0, w1, w2), rq_at(F64.div(k0, q), a, b, c, w0, w1, w2))

def bz_sup(+w: G.Bez3, +n: V.Dir) -> F64:
  G.Bz{+p0, +p1, +p2, +p3} = w
  +a = pd(p0, n)
  +b = pd(p1, n)
  +c = pd(p2, n)
  +e = pd(p3, n)
  +k2 = F64.sub(e, c)
  +k0 = F64.sub(b, a)
  +q = root_q(k2, F64.mul(2.0f64, F64.sub(c, b)), k0)
  F64.max(bz_at(F64.div(q, k2), a, b, c, e), bz_at(F64.div(k0, q), a, b, c, e))

def ek_sup(k: Ty.EdgeKind, +n: V.Dir) -> F64:
  match k:
    case Ty.EK_curve{G.GV_cc{+w}, +d}: cc_sup(w, d, n)
    case Ty.EK_curve{G.GV_rq{+w}, d}: rq_sup(w, n)
    case Ty.EK_curve{G.GV_bz{+w}, d}: bz_sup(w, n)
    case _: none()

def es_sup(es: List<&2, Ty.Edge>, +n: V.Dir, +acc: F64) -> F64:
  match es:
    case []: acc
    case Ty.Ed{g, a, b, +k} <> t: es_sup(t, n, F64.max(acc, ek_sup(k, n)))

def vs_sup(vs: List<&2, Ty.Vertex>, +n: V.Dir, +acc: F64) -> F64:
  match vs:
    case []: acc
    case Ty.Vx{g, +p} <> t: vs_sup(t, n, F64.max(acc, pd(p, n)))

def ek_plain(k: Ty.EdgeKind) -> Bool:
  match k:
    case Ty.EK_curve{G.GV_cc{w}, d}: True{}
    case Ty.EK_curve{G.GV_rq{w}, d}: True{}
    case Ty.EK_curve{G.GV_bz{w}, d}: True{}
    case Ty.EK_curve{G.GV_ln{w}, d}: True{}
    case Ty.EK_degenerate{}: True{}
    case _: False{}

def es_plain(es: List<&2, Ty.Edge>, +ok: Bool) -> Bool:
  match es:
    case []: ok
    case Ty.Ed{g, a, b, +k} <> t: es_plain(t, Bool.and(ok, ek_plain(k)))

def er_bx(m: Maybe<&2, List<&2, Mm.Er>>) -> List<&2, I.I>:
  match m:
    case None{}: []
    case Some{es}: SO.eb_go(es, [])

def ek_bx(plain: Bool, +k: Ty.EdgeKind) -> List<&2, I.I>:
  match plain:
    case True{}: []
    case False{}: er_bx(SO.ek_ers(k, True{}))

def ed_bx(u: U64, e: Ty.Edge) -> List<&2, I.I>:
  Ty.Ed{g, a, b, +k} = e
  ek_bx(ek_plain(k), k)

def fs_slv(fs: List<&2, Ty.Face>, +m: F64) -> F64:
  match fs:
    case []: m
    case +f <> t: fs_slv(t, F64.max(m, Ty.fa_slv(f)))

def axis_sup(+x: I.I, +n: F64) -> F64:
  F64.max(F64.mul(n, I.i_lo(x)), F64.mul(n, I.i_hi(x)))

def bx_sup(+b: List<&2, I.I>, +n: V.Dir) -> F64:
  F64.add(F64.add(axis_sup(X.vn(b, 0n), V.dr_x(n)), axis_sup(X.vn(b, 1n), V.dr_y(n))), axis_sup(X.vn(b, 2n), V.dr_z(n)))

def off_ax(+n: V.Dir, +a: V.Dir, +k: F64) -> V.Dir:
  V.Dr{F64.sub(V.dr_x(n), F64.mul(k, V.dr_x(a))), F64.sub(V.dr_y(n), F64.mul(k, V.dr_y(a))), F64.sub(V.dr_z(n), F64.mul(k, V.dr_z(a)))}

def rim_dir(+q: V.Dir, +l: F64, +a: V.Dir) -> V.Dir:
  Bool.pick(V.Dir, F64.is_lt(l, 1.0e-9f64), KS.perp_of(a), KS.dscale(F64.div(1.0f64, F64.max(l, 1.0e-300f64)), q))

def to_at(+o: V.Point, +big: F64, +r: F64, +u: V.Dir, +n: V.Dir) -> V.Point:
  KS.padd(KS.padd(o, big, u), r, n)

type XP is Data:
  XP{ v: F64, p: V.Point }

def to_xp1(+w: G.Torus, +n: V.Dir, +q: V.Dir, +l: F64) -> XP:
  G.To{+o, +a, +big, +r} = w
  XP{F64.add(pd(o, n), F64.add(F64.mul(big, l), r)), to_at(o, big, r, rim_dir(q, l, a), n)}

def to_xp0(+w: G.Torus, +n: V.Dir, +q: V.Dir) -> XP:
  to_xp1(w, n, q, KS.dlen(q))

def to_ax(w: G.Torus) -> V.Dir:
  G.To{o, +a, big, r} = w
  a

def to_xp(+w: G.Torus, +n: V.Dir) -> XP:
  to_xp0(w, n, off_ax(n, to_ax(w), KS.dot(n, to_ax(w))))

def xp_of(g: G.GVal, +n: V.Dir) -> XP:
  match g:
    case G.GV_sp{+w}:
      G.Sp{+c, +r} = w
      XP{F64.add(pd(c, n), r), KS.padd(c, r, n)}
    case G.GV_to{+w}: to_xp(w, n)
    case _: XP{none(), V.Pt{0.0f64, 0.0f64, 0.0f64}}

def fj_i(j: SO.FJ) -> Nat:
  SO.FJ{h, sh} = j
  Ty.HF{fi, g} = h
  fi

def likely(on: Bool, +kb: FB.KB, +j: SO.FJ, +p: V.Point) -> Bool:
  match on:
    case False{}: False{}
    case True{}: FB.pt_in_face(kb, fj_i(j), p)

def outside(on: Bool, +ix: Ty.Ix, +j: SO.FJ, +p: V.Point) -> Bool:
  match on:
    case False{}: True{}
    case True{}: U64.is_eq(SO.at_face(SO.fj_f(ix, j), ix, p), 0u64)

type LK is Data:
  LK{ top: F64, rest: List<&2, SO.FJ> }

def lk_x(x: XP, +j: SO.FJ, +kb: FB.KB, +top: F64, +rest: List<&2, SO.FJ>) -> LK:
  XP{+v, +p} = x
  +above = F64.is_lt(top, v)
  +hit = likely(above, kb, j, p)
  LK{Bool.pick(F64, hit, v, top), Bool.pick(List<&2, SO.FJ>, Bool.and(above, Bool.not(hit)), j <> rest, rest)}

def lk_go(js: List<&2, SO.FJ>, +ix: Ty.Ix, +kb: FB.KB, +n: V.Dir, +acc: LK) -> LK:
  match js:
    case []: acc
    case +j <> +t:
      LK{+top, +rest} = acc
      lk_go(t, ix, kb, n, lk_x(xp_of(Ty.fa_surf(SO.fj_f(ix, j)), n), j, kb, top, rest))

def rs_x(x: XP, +j: SO.FJ, +ix: Ty.Ix, +top: F64) -> F64:
  XP{+v, +p} = x
  Bool.pick(F64, outside(F64.is_lt(top, v), ix, j, p), top, v)

def rs_sup(js: List<&2, SO.FJ>, +ix: Ty.Ix, +n: V.Dir, +top: F64) -> F64:
  match js:
    case []: top
    case +j <> +t: rs_sup(t, ix, n, rs_x(xp_of(Ty.fa_surf(SO.fj_f(ix, j)), n), j, ix, top))

def lk_sup(k: LK, +ix: Ty.Ix, +n: V.Dir) -> F64:
  LK{+top, rest} = k
  rs_sup(rest, ix, n, top)

def js_sup(js: List<&2, SO.FJ>, +kbs: List<&2, FB.KB>, +ix: Ty.Ix, +n: V.Dir, +acc: F64) -> F64:
  match js:
    case []: acc
    case +j <> +t:
      match kbs:
        case []: rs_sup(j <> t, ix, n, acc)
        case +kb <> u: lk_sup(lk_go(j <> t, ix, kb, n, LK{acc, []}), ix, n)

def all_sup(fs: List<&2, SO.Fd>, +n: V.Dir, +acc: F64) -> F64:
  match fs:
    case []: acc
    case +f <> t: all_sup(t, n, F64.max(acc, bx_sup(SO.fd_bx(f), n)))

def bs_sup(bs: List<&2, List<&2, I.I>>, +n: V.Dir, +acc: F64) -> F64:
  match bs:
    case []: acc
    case [] <> t: bs_sup(t, n, acc)
    case (x <> y) <> t: bs_sup(t, n, F64.max(acc, bx_sup(x <> y, n)))

def fa_cls(g: G.GVal) -> U64:
  match g:
    case G.GV_pl{w}: 0u64
    case G.GV_cy{w}: 0u64
    case G.GV_co{w}: 0u64
    case G.GV_sp{w}: 1u64
    case G.GV_to{w}: 1u64
    case _: 2u64

def js_of(js: List<&2, SO.FJ>, +ix: Ty.Ix, +c: U64) -> List<&2, SO.FJ>:
  match js:
    case []: []
    case +j <> t:
      +r = js_of(t, ix, c)
      Bool.pick(List<&2, SO.FJ>, U64.is_eq(fa_cls(Ty.fa_surf(SO.fj_f(ix, j))), c), j <> r, r)

type BC is Data:
  BC{ rd: List<&2, SO.FJ>, kb: List<&2, FB.KB>, fd: List<&2, SO.Fd>, eb: List<&2, List<&2, I.I>> }

def eb_of(plain: Bool, +br: Ty.Brep) -> List<&2, List<&2, I.I>>:
  match plain:
    case True{}: []
    case False{}: B.pmap_g(~Ty.Edge, ~U64, ~List<&2, I.I>, ~ed_bx, 1, 0u64, Ty.brep_es(br))

def kb_if(js: List<&2, SO.FJ>, +br: Ty.Brep) -> List<&2, FB.KB>:
  match js:
    case []: []
    case j <> t: [FB.kb_of(br)]

def bc_js(+ix: Ty.Ix, +br: Ty.Brep, +js: List<&2, SO.FJ>, +eb: List<&2, List<&2, I.I>>) -> BC:
  +rd = js_of(js, ix, 1u64)
  BC{rd, kb_if(rd, br), SO.fds_js(ix, js_of(js, ix, 2u64)), eb}

def bc_of(need: Bool, +plain: Bool, +ix: Ty.Ix, +br: Ty.Brep) -> BC:
  match need:
    case False{}: BC{[], [], [], []}
    case True{}: bc_js(ix, br, SO.fj_shs(Ty.brep_shs(br), 0n), eb_of(plain, br))

def ix_if(need: Bool, +br: Ty.Brep) -> Ty.Ix:
  match need:
    case True{}: Ty.ix_of(br)
    case False{}: Ty.ix_mk([], [], [], [], [], [], [])

def fs_flat(fs: List<&2, Ty.Face>, +ok: Bool) -> Bool:
  match fs:
    case []: ok
    case +f <> t: fs_flat(t, Bool.and(ok, U64.is_eq(fa_cls(Ty.fa_surf(f)), 0u64)))

def sup_go(+br: Ty.Brep, +ix: Ty.Ix, +c: BC, +n: V.Dir) -> F64:
  BC{+rd, +kb, +fd, +eb} = c
  js_sup(rd, kb, ix, n, all_sup(fd, n, bs_sup(eb, n, es_sup(Ty.brep_es(br), n, vs_sup(Ty.brep_vs(br), n, none())))))

def wide(+v: F64, +e: F64) -> F64:
  F64.add(v, F64.add(e, F64.mul(F64.abs(v), 1.4210854715202004e-14f64)))

def side(+br: Ty.Brep, +ix: Ty.Ix, +c: BC, +n: V.Dir, +e: F64) -> F64:
  wide(sup_go(br, ix, c, n), e)

type DJ is Data:
  DJ{ br: Ty.Brep, ix: Ty.Ix, c: BC, e: F64 }

def dj_side(j: DJ, n: V.Dir) -> F64:
  DJ{+br, +ix, +c, +e} = j
  side(br, ix, c, n, e)

def bx_l(xs: List<&2, F64>) -> Bx:
  match xs:
    case +a <> +b <> +c <> +d <> +e <> +f <> t: Bx{F64.neg(a), b, F64.neg(c), d, F64.neg(e), f}
    case _: Bx{0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64}

def grain(c: BC) -> U32:
  BC{rd, kb, fd, eb} = c
  match rd:
    case []: 7
    case j <> t: 1

def box_e(+br: Ty.Brep, +ix: Ty.Ix, +c: BC, +e: F64, +x: V.Dir, +y: V.Dir, +z: V.Dir) -> Bx:
  +m = F64.neg(1.0f64)
  bx_l(B.pmap_g(~V.Dir, ~DJ, ~F64, ~dj_side, grain(c), DJ{br, ix, c, e}, [KS.dscale(m, x), x, KS.dscale(m, y), y, KS.dscale(m, z), z]))

def box_n(+br: Ty.Brep, +plain: Bool, +need: Bool, +ix: Ty.Ix, +x: V.Dir, +y: V.Dir, +z: V.Dir) -> Bx:
  box_e(br, ix, bc_of(need, plain, ix, br), fs_slv(Ty.brep_fas(br), 0.0f64), x, y, z)

def box_p(+br: Ty.Brep, +plain: Bool, +need: Bool, +x: V.Dir, +y: V.Dir, +z: V.Dir) -> Bx:
  box_n(br, plain, need, ix_if(need, br), x, y, z)

def box_of(+br: Ty.Brep, +x: V.Dir, +y: V.Dir, +z: V.Dir) -> Bx:
  +plain = es_plain(Ty.brep_es(br), True{})
  box_p(br, plain, Bool.not(Bool.and(plain, fs_flat(Ty.brep_fas(br), True{}))), x, y, z)

def box(+br: Ty.Brep) -> Bx:
  box_of(br, V.Dr{1.0f64, 0.0f64, 0.0f64}, V.Dr{0.0f64, 1.0f64, 0.0f64}, V.Dr{0.0f64, 0.0f64, 1.0f64})
