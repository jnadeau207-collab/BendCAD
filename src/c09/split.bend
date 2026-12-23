import Base
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c04/types.bend as Ty
import ../base/par.bend as B
import ../c06/build.bend as BD
import ../k1/sf.bend as KS
import ../c12/heal.bend as HL
import ./edge.bend as ED
import ./local.bend as LB
import ./shift.bend as SHF

type End is Data:
  End{ ok: Bool, a: Nat, b: Nat, c: Nat, s: Nat, far: Bool, p: V.Point, q: V.Point }

type Cq is Data:
  Cq{ o: V.Point, a: V.Dir, q: F64, rr: F64 }

type Job is Data:
  Job{ ei: Nat, fa: Nat, fb: Nat, v0: Nat, v1: Nat, nv: Nat, ne: Nat, e0: End, e1: End }

def is_ln(k: Ty.EdgeKind) -> Bool:
  match k:
    case Ty.EK_curve{G.GV_ln{w}, d}: True{}
    case Ty.EK_curve{G.GV_bz{+w}, d}: ED.bz_is_line(w)
    case _: False{}

def fans(es: List<&2, Ty.Edge>, +i: Nat, +gone: List<&2, Nat>, +v: Nat, +but: Nat) -> List<&2, Nat>:
  match es:
    case []: []
    case +e <> +t:
      +on = Bool.and(Bool.not(HL.has(gone, i, Nat.is_eq(i, but))), Bool.or(Nat.is_eq(HL.ev0(e), v), Nat.is_eq(HL.ev1(e), v)))
      List.append(&2, Nat, Bool.pick(List<&2, Nat>, on, [i], []), fans(t, Nat.add(i, 1n), gone, v, but))

def end0() -> End:
  End{False{}, 0n, 0n, 0n, 0n, False{}, V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Pt{0.0f64, 0.0f64, 0.0f64}}

def end_ok(e: End) -> Bool:
  End{+ok, a, b, c, s, far, p, q} = e
  ok

def end_p(e: End) -> V.Point:
  End{ok, a, b, c, s, far, +p, q} = e
  p

def end_q(e: End) -> V.Point:
  End{ok, a, b, c, s, far, p, +q} = e
  q

def end_a(e: End) -> Nat:
  End{ok, +a, b, c, s, far, p, q} = e
  a

def end_b(e: End) -> Nat:
  End{ok, a, +b, c, s, far, p, q} = e
  b

def end_c(e: End) -> Nat:
  End{ok, a, b, +c, s, far, p, q} = e
  c

def end_s(e: End) -> Nat:
  End{ok, a, b, c, +s, far, p, q} = e
  s

def end_x(e: End) -> Nat:
  End{ok, +a, b, c, +s, +far, p, q} = e
  Bool.pick(Nat, far, a, s)

def end_y(e: End) -> Nat:
  End{ok, a, +b, c, +s, +far, p, q} = e
  Bool.pick(Nat, far, s, b)

def on_b(e: End, +i: Nat) -> Bool:
  End{ok, a, +b, c, +s, +far, p, q} = e
  Bool.or(Nat.is_eq(i, b), Bool.and(far, Nat.is_eq(i, s)))

def far_of(+e: Ty.Edge, +v: Nat, +tv: B.Tb<&2, V.Point>) -> V.Point:
  HL.pt_at(tv, Bool.pick(Nat, Nat.is_eq(HL.ev0(e), v), HL.ev1(e), HL.ev0(e)))

def reach(+v: V.Point, +w: V.Point, +n: V.Dir, +t: V.Dir, +s: F64, +k: F64) -> F64:
  +d = KS.psub(w, v)
  F64.div(s, F64.sub(KS.dot(d, n), F64.mul(k, KS.dot(d, t))))

def inside(+x: F64) -> Bool:
  Bool.and(F64.is_lt(1.0e-9f64, x), F64.is_lt(x, 0.999999999f64))

def level(+f: HL.Fx, +g: HL.Fx) -> Bool:
  +a = KS.sf_of(HL.fx_s(f))
  +b = KS.sf_of(HL.fx_s(g))
  Bool.and(Bool.and(SHF.flat_f(f), SHF.flat_f(g)), Bool.and(F64.is_le(KS.dlen(KS.cross(KS.sf_a(a), KS.sf_a(b))), 1.0e-12f64),
    F64.is_le(F64.abs(KS.dot(KS.sf_a(a), KS.psub(KS.sf_o(b), KS.sf_o(a)))), F64.mul(1.0e-12f64, HL.reach(KS.sf_o(a))))))

def against(+a: V.Dir, +b: V.Dir) -> Bool:
  F64.is_le(KS.dot(KS.dunit(a), KS.dunit(b)), F64.neg(0.9999999999999f64))

def end_set(+a: Nat, +b: Nat, +s1: Nat, +ca: Nat, +cb: Nat, +v: Nat, +fs: List<&2, HL.Fx>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, V.Point>,
    +na: V.Dir, +nb: V.Dir, +t: V.Dir, +s: F64, +k: F64) -> End:
  +ea = HL.edge_of(te, HL.Lk{a, True{}})
  +eb = HL.edge_of(te, HL.Lk{b, True{}})
  +es = HL.edge_of(te, HL.Lk{s1, True{}})
  +o = HL.pt_at(tv, v)
  +wa = far_of(ea, v, tv)
  +wb = far_of(eb, v, tv)
  +ws = far_of(es, v, tv)
  +x = reach(o, wa, na, t, s, k)
  +y = reach(o, wb, nb, t, s, k)
  +one = Nat.is_eq(ca, cb)
  +near = against(KS.psub(ws, o), KS.psub(wa, o))
  +far = Bool.and(Bool.not(one), against(KS.psub(ws, o), KS.psub(wb, o)))
  +seam = Bool.or(one, Bool.and(Bool.or(near, far), Bool.and(is_ln(Ty.ed_kind(es)), level(HL.nth_f(fs, ca), HL.nth_f(fs, cb)))))
  +ok = Bool.and(Bool.and(Bool.and(is_ln(Ty.ed_kind(ea)), is_ln(Ty.ed_kind(eb))), Bool.and(seam, SHF.flat_f(HL.nth_f(fs, ca)))), Bool.and(inside(x), inside(y)))
  End{ok, a, b, Bool.pick(Nat, far, ca, cb), s1, far, KS.padd(o, x, KS.psub(wa, o)), KS.padd(o, y, KS.psub(wb, o))}

def touch_of(+fs: List<&2, HL.Fx>, +e: Nat, +f: Nat) -> Bool:
  HL.has(SHF.owners(fs, e, 0n), f, False{})

def on_face(xs: List<&2, Nat>, +fs: List<&2, HL.Fx>, +f: Nat, +d: Nat) -> Nat:
  match xs:
    case []: d
    case +x <> +t: Bool.pick(Nat, touch_of(fs, x, f), x, on_face(t, fs, f, d))

def off_face(xs: List<&2, Nat>, +fs: List<&2, HL.Fx>, +f: Nat, +g: Nat, +d: Nat) -> Nat:
  match xs:
    case []: d
    case +x <> +t: Bool.pick(Nat, Bool.or(touch_of(fs, x, f), touch_of(fs, x, g)), off_face(t, fs, f, g, d), x)

def end_of(+xs: List<&2, Nat>, +fa: Nat, +fb: Nat, +v: Nat, +fs: List<&2, HL.Fx>, +te: B.Tb<&2, Ty.Edge>, +tv: B.Tb<&2, V.Point>,
    +na: V.Dir, +nb: V.Dir, +t: V.Dir, +s: F64, +k: F64) -> End:
  +n = List.length(&2, Nat, xs)
  +a = on_face(xs, fs, fa, 0n)
  +b = on_face(xs, fs, fb, 0n)
  +c = off_face(xs, fs, fa, fb, a)
  +ca = SHF.other_f(SHF.owners(fs, a, 0n), fa, fa)
  +cb = SHF.other_f(SHF.owners(fs, b, 0n), fb, fb)
  +own = Bool.and(Bool.and(touch_of(fs, a, fa), touch_of(fs, b, fb)), Bool.not(Nat.is_eq(a, b)))
  +two = Bool.and(Nat.is_eq(n, 2n), Nat.is_eq(ca, cb))
  +tri = Bool.and(Bool.and(Nat.is_eq(n, 3n), Bool.not(Nat.is_eq(ca, cb))), Bool.and(touch_of(fs, c, ca), touch_of(fs, c, cb)))
  Bool.pick(End, Bool.and(own, Bool.or(two, tri)), end_set(a, b, c, ca, cb, v, fs, te, tv, na, nb, t, s, k), end0())

def quad_of(g: G.GVal) -> Cq:
  match g:
    case G.GV_cy{w}:
      G.Cy{+o, +a, +r} = w
      Cq{o, KS.dunit(a), 1.0f64, F64.mul(r, r)}
    case G.GV_co{w}:
      G.Co{+o, +a, +k} = w
      Cq{o, KS.dunit(a), F64.add(1.0f64, F64.mul(k, k)), 0.0f64}
    case _: Cq{V.Pt{0.0f64, 0.0f64, 0.0f64}, V.Dr{0.0f64, 0.0f64, 1.0f64}, 0.0f64, 0.0f64}

def arc_w(c: Cq, +v: V.Point, +p: V.Point, +q: V.Point) -> F64:
  Cq{+o, +a, +k, +rr} = c
  +d = KS.psub(KS.padd(p, 0.5f64, KS.psub(q, p)), v)
  +m = KS.psub(v, o)
  +ad = KS.dot(a, d)
  +am = KS.dot(a, m)
  +qa = F64.sub(KS.dot(d, d), F64.mul(k, F64.mul(ad, ad)))
  +qb = F64.sub(KS.dot(m, d), F64.mul(k, F64.mul(am, ad)))
  +qc = F64.sub(F64.sub(KS.dot(m, m), F64.mul(k, F64.mul(am, am))), rr)
  F64.sub(F64.div(F64.add(F64.neg(qb), F64.sqrt(F64.sub(F64.mul(qb, qb), F64.mul(qa, qc)))), qc), 1.0f64)

def arc_k(fil: Bool, +g: G.GVal, +v: V.Point, +p: V.Point, +q: V.Point) -> Ty.EdgeKind:
  match fil:
    case False{}: LB.ln_ek(p, q)
    case True{}: Ty.EK_curve{G.GV_rq{G.Rq{p, v, q, 1.0f64, arc_w(quad_of(g), v, p, q), 1.0f64}}, G.Dom{0.0f64, 1.0f64}}

def cone_at(up: Bool, +a0: V.Point, +b0: V.Point, +o0: V.Point, +a1: V.Point, +b1: V.Point, +o1: V.Point) -> G.GVal:
  match up:
    case True{}: SHF.cn_s(SHF.cn_from(a1, b1, o1, SHF.apex_of(a0, o0, a1, o1)))
    case False{}: SHF.cn_s(SHF.cn_from(a0, b0, o0, SHF.apex_of(a0, o0, a1, o1)))

def roll(+o: V.Point, +w: V.Point, +na: V.Dir, +nb: V.Dir, +t: V.Dir, +s0: F64, +s1: F64, +r: F64) -> G.GVal:
  +m = KS.dunit(KS.dadd(na, 1.0f64, nb))
  Bool.pick(G.GVal, F64.is_eq(s0, s1), G.GV_cy{G.Cy{KS.padd(o, F64.div(s0, KS.dot(na, m)), m), t, r}},
    cone_at(F64.is_lt(s0, s1), KS.padd(o, s0, na), KS.padd(o, s0, nb), o, KS.padd(w, s1, na), KS.padd(w, s1, nb), w))

def bevel(+o: V.Point, +na: V.Dir, +nb: V.Dir, +t: V.Dir, +s: F64) -> G.GVal:
  +d = KS.dunit(KS.dadd(nb, F64.neg(1.0f64), na))
  +out = KS.dot(KS.cross(t, d), KS.dadd(na, 1.0f64, nb))
  G.GV_pl{G.Pl{KS.padd(o, s, na), t, Bool.pick(V.Dir, F64.is_lt(out, 0.0f64), d, KS.dscale(F64.neg(1.0f64), d))}}

def vs_to(vs: List<&2, V.Point>, +i: Nat, +j: Job) -> List<&2, V.Point>:
  match vs:
    case []: []
    case +p <> +t:
      Job{ei, fa, fb, +v0, +v1, nv, ne, +e0, +e1} = j
      Bool.pick(V.Point, Nat.is_eq(i, v0), end_p(e0), Bool.pick(V.Point, Nat.is_eq(i, v1), end_p(e1), p)) <> vs_to(t, Nat.add(i, 1n), j)

def v_to(+v: Nat, +from: Nat, +to: Nat, +on: Bool) -> Nat:
  Bool.pick(Nat, Bool.and(on, Nat.is_eq(v, from)), to, v)

def line_e(+a: Nat, +b: Nat, +tw: B.Tb<&2, V.Point>) -> Ty.Edge:
  Ty.Ed{0u64, BD.hv(a), BD.hv(b), LB.ln_ek(HL.pt_at(tw, a), HL.pt_at(tw, b))}

def es_to(es: List<&2, Ty.Edge>, +i: Nat, +j: Job, +tw: B.Tb<&2, V.Point>) -> List<&2, Ty.Edge>:
  match es:
    case []: []
    case +e <> +t:
      Job{+ei, fa, fb, +v0, +v1, +nv, ne, +e0, +e1} = j
      +b0 = on_b(e0, i)
      +b1 = on_b(e1, i)
      +hit = Bool.or(Bool.or(b0, b1), Bool.or(Bool.or(Nat.is_eq(i, ei), Bool.or(Nat.is_eq(i, end_a(e0)), Nat.is_eq(i, end_a(e1)))), Bool.or(Nat.is_eq(i, end_s(e0)), Nat.is_eq(i, end_s(e1)))))
      +x = v_to(v_to(HL.ev0(e), v0, nv, b0), v1, Nat.add(nv, 1n), b1)
      +y = v_to(v_to(HL.ev1(e), v0, nv, b0), v1, Nat.add(nv, 1n), b1)
      Bool.pick(Ty.Edge, hit, line_e(x, y, tw), e) <> es_to(t, Nat.add(i, 1n), j, tw)

def swap_l(ls: List<&2, HL.Lk>, +a: Nat, +b: Nat) -> List<&2, HL.Lk>:
  match ls:
    case []: []
    case +l <> +t: Bool.pick(HL.Lk, Nat.is_eq(HL.lk_e(l), a), HL.Lk{b, HL.lk_f(l)}, l) <> swap_l(t, a, b)

def swap_ls(ls: List<&2, List<&2, HL.Lk>>, +a: Nat, +b: Nat) -> List<&2, List<&2, HL.Lk>>:
  match ls:
    case []: []
    case +l <> +t: swap_l(l, a, b) <> swap_ls(t, a, b)

def first_or(ls: List<&2, HL.Lk>, +d: HL.Lk) -> HL.Lk:
  match ls:
    case []: d
    case +h <> t: h

def wedge(+x: HL.Lk, +y: HL.Lk, +a: Nat, +b: Nat, +s: Nat) -> List<&2, HL.Lk>:
  +ab = Bool.and(Nat.is_eq(HL.lk_e(x), a), Nat.is_eq(HL.lk_e(y), b))
  +ba = Bool.and(Nat.is_eq(HL.lk_e(x), b), Nat.is_eq(HL.lk_e(y), a))
  Bool.pick(List<&2, HL.Lk>, Bool.or(ab, ba), [HL.Lk{s, ab}], [])

def slip(ls: List<&2, HL.Lk>, +h: HL.Lk, +a: Nat, +b: Nat, +s: Nat) -> List<&2, HL.Lk>:
  match ls:
    case []: []
    case +l <> +t: l <> List.append(&2, HL.Lk, wedge(l, first_or(t, h), a, b, s), slip(t, h, a, b, s))

def slips(ls: List<&2, List<&2, HL.Lk>>, +a: Nat, +b: Nat, +s: Nat) -> List<&2, List<&2, HL.Lk>>:
  match ls:
    case []: []
    case +l <> +t: slip(l, first_or(l, HL.lk0()), a, b, s) <> slips(t, a, b, s)

def slip_if(on: Bool, +ls: List<&2, List<&2, HL.Lk>>, +a: Nat, +b: Nat, +s: Nat) -> List<&2, List<&2, HL.Lk>>:
  match on:
    case False{}: ls
    case True{}: slips(ls, a, b, s)

def swap_if(on: Bool, +ls: List<&2, List<&2, HL.Lk>>, +a: Nat, +b: Nat) -> List<&2, List<&2, HL.Lk>>:
  match on:
    case False{}: ls
    case True{}: swap_ls(ls, a, b)

def fs_to(fs: List<&2, HL.Fx>, +i: Nat, +j: Job) -> List<&2, HL.Fx>:
  match fs:
    case []: []
    case +f <> +t:
      Job{+ei, fa, +fb, v0, v1, nv, +ne, +e0, +e1} = j
      +l0 = swap_if(Nat.is_eq(i, fb), HL.fx_ls(f), ei, ne)
      +l1 = slip_if(Nat.is_eq(i, end_c(e0)), l0, end_x(e0), end_y(e0), Nat.add(ne, 1n))
      HL.fx_with(f, slip_if(Nat.is_eq(i, end_c(e1)), l1, end_x(e1), end_y(e1), Nat.add(ne, 2n))) <> fs_to(t, Nat.add(i, 1n), j)

def flag_of(ls: List<&2, HL.Lk>, +e: Nat, +hit: Bool) -> Bool:
  match ls:
    case []: hit
    case +l <> +t: flag_of(t, e, Bool.pick(Bool, Nat.is_eq(HL.lk_e(l), e), HL.lk_f(l), hit))

def ring_of(fwd: Bool, +ei: Nat, +ne: Nat) -> List<&2, HL.Lk>:
  match fwd:
    case False{}: [HL.Lk{ei, True{}}, HL.Lk{Nat.add(ne, 2n), True{}}, HL.Lk{ne, False{}}, HL.Lk{Nat.add(ne, 1n), False{}}]
    case True{}: [HL.Lk{ei, False{}}, HL.Lk{Nat.add(ne, 1n), True{}}, HL.Lk{ne, True{}}, HL.Lk{Nat.add(ne, 2n), False{}}]

def side_e(+a: Nat, +b: Nat, +k: Ty.EdgeKind) -> Ty.Edge:
  Ty.Ed{0u64, BD.hv(a), BD.hv(b), k}

def carve(+j: Job, +b: HL.Bod, +br: Ty.Brep, +fns: List<&2, BD.Fn>, +g: G.GVal, +fil: Bool, +same: Bool, +nm: BD.Fn) -> BD.Bt:
  Job{+ei, +fa, fb, +v0, +v1, +nv, +ne, +e0, +e1} = j
  +tv = HL.tb_v(b)
  +vs = List.append(&2, V.Point, vs_to(HL.bod_vs(b), 0n, j), [end_q(e0), end_q(e1)])
  +tw = B.tb_of(V.Point, vs, V.Pt{0.0f64, 0.0f64, 0.0f64})
  +es = List.append(&2, Ty.Edge, es_to(HL.bod_es(b), 0n, j, tw), [line_e(nv, Nat.add(nv, 1n), tw),
    side_e(v0, nv, arc_k(fil, g, HL.pt_at(tv, v0), end_p(e0), end_q(e0))), side_e(v1, Nat.add(nv, 1n), arc_k(fil, g, HL.pt_at(tv, v1), end_p(e1), end_q(e1)))])
  +f = HL.nth_f(HL.bod_fs(b), fa)
  +fs = List.append(&2, HL.Fx, fs_to(HL.bod_fs(b), 0n, j), [HL.Fx{g, same, HL.fx_sh(f), [ring_of(flag_of(SHF.lks(HL.fx_ls(f)), ei, False{}), ei, ne)]}])
  BD.Bt{HL.built(HL.Bod{vs, es, fs, HL.bod_gone(b)}, br), List.append(&2, BD.Fn, fns, [nm])}

def lay(ok: Bool, +j: Job, +b: HL.Bod, +br: Ty.Brep, +fns: List<&2, BD.Fn>, +g: G.GVal, +fil: Bool, +same: Bool, +nm: BD.Fn) -> SHF.Ft:
  match ok:
    case False{}: SHF.Ft{1u64, BD.Bt{br, fns}}
    case True{}: SHF.Ft{0u64, carve(j, b, br, fns, g, fil, same, nm)}

def apart(+x: End, +y: End) -> Bool:
  Bool.and(end_ok(x), Bool.and(end_ok(y), Bool.and(Bool.not(Nat.is_eq(end_a(x), end_a(y))), Bool.and(Bool.not(Nat.is_eq(end_b(x), end_b(y))), Bool.not(Nat.is_eq(end_s(x), end_s(y)))))))

def sides(+inf: ED.EInfo, +b: HL.Bod, +br: Ty.Brep, +fns: List<&2, BD.Fn>, +ei: Nat, +r0: F64, +r1: F64, +fil: Bool, +nd: U64) -> SHF.Ft:
  +te = HL.tb_e(b)
  +tv = HL.tb_v(b)
  +fs = HL.bod_fs(b)
  +e = HL.edge_of(te, HL.Lk{ei, True{}})
  +v0 = HL.ev0(e)
  +v1 = HL.ev1(e)
  +o = HL.pt_at(tv, v0)
  +w = HL.pt_at(tv, v1)
  +t = KS.dunit(KS.psub(w, o))
  +cvx = U64.is_eq(ED.ei_sense(inf), 1u64)
  +sg = Bool.pick(F64, cvx, F64.neg(1.0f64), 1.0f64)
  +n1 = ED.ei_n1(inf)
  +n2 = ED.ei_n2(inf)
  +c = KS.dot(n1, n2)
  +na = KS.dunit(KS.dscale(sg, KS.dadd(n2, F64.neg(c), n1)))
  +nb = KS.dunit(KS.dscale(sg, KS.dadd(n1, F64.neg(c), n2)))
  +s0 = ED.blend_setback(inf, r0, fil)
  +s1 = ED.blend_setback(inf, r1, fil)
  +k = F64.div(F64.sub(s1, s0), KS.dist(o, w))
  +fa = ED.ei_f1(inf)
  +fb = ED.ei_f2(inf)
  +x = end_of(fans(HL.bod_es(b), 0n, HL.bod_gone(b), v0, ei), fa, fb, v0, fs, te, tv, na, nb, t, s0, k)
  +y = end_of(fans(HL.bod_es(b), 0n, HL.bod_gone(b), v1, ei), fa, fb, v1, fs, te, tv, na, nb, t, s1, k)
  +g = Bool.pick(G.GVal, fil, roll(o, w, na, nb, t, s0, s1, r0), bevel(o, na, nb, t, s0))
  +i = Bool.pick(Nat, fil, Bool.pick(Nat, F64.is_eq(r0, r1), 4n, 5n), 2n)
  lay(Bool.and(Bool.and(is_ln(Ty.ed_kind(e)), apart(x, y)), Bool.and(SHF.flat_f(HL.nth_f(fs, fa)), SHF.flat_f(HL.nth_f(fs, fb)))),
    Job{ei, fa, fb, v0, v1, List.length(&2, V.Point, HL.bod_vs(b)), List.length(&2, Ty.Edge, HL.bod_es(b)), x, y}, b, br, fns, g, fil, Bool.or(cvx, Bool.not(fil)), BD.Fn{nd, 0n, 3u64, i, 0n})

def edge(+inf: ED.EInfo, +br: Ty.Brep, +fns: List<&2, BD.Fn>, +r0: F64, +r1: F64, +fil: Bool, +nd: U64) -> SHF.Ft:
  +b = HL.bod_of(br)
  +ei = ED.ei_ei(inf)
  +e = HL.edge_of(HL.tb_e(b), HL.Lk{ei, True{}})
  +o = HL.pt_at(HL.tb_v(b), HL.ev0(e))
  +on = F64.is_le(KS.dist(o, ED.ei_p0(inf)), KS.dist(o, ED.ei_p1(inf)))
  sides(inf, b, br, fns, ei, Bool.pick(F64, on, r0, r1), Bool.pick(F64, on, r1, r0), fil, nd)

def bt_b(t: BD.Bt) -> Ty.Brep:
  BD.Bt{+br, fns} = t
  br

def bt_f(t: BD.Bt) -> List<&2, BD.Fn>:
  BD.Bt{br, +fns} = t
  fns
