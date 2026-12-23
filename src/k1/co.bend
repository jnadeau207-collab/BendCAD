import Base
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c04/types.bend as Ty
import ./sf.bend as S
import ./ef.bend as EF
import ./fb.bend as FB
import ./px.bend as PX
import ./ls.bend as L

type CP is Data:
  CP{ fa: Nat, fb: Nat, so: Bool }

type EP is Data:
  EP{ ea: Nat, eb: Nat, n: V.Dir }

type CX is Data:
  CX{ hs: List<&2, PX.HX>, g: PX.GV, ok: Bool }

def cp_fa(+c: CP) -> Nat:
  CP{fa, fb, so} = c
  fa

def cp_fb(+c: CP) -> Nat:
  CP{fa, fb, so} = c
  fb

def cp_so(+c: CP) -> Bool:
  CP{fa, fb, so} = c
  so

def same_orient(+ba: FB.KB, +fa: Nat, +bb: FB.KB, +fb: Nat) -> Bool:
  +na = FB.plane_n(FB.face_surf(ba, fa))
  +nb = FB.plane_n(FB.face_surf(bb, fb))
  +d = F64.is_lt(0.0f64, S.dot(na, nb))
  Bool.xor(d, Bool.xor(FB.face_same(ba, fa), FB.face_same(bb, fb)))

type CQ is Data:
  CQ{ pl: Bool, sf: S.SF, bx: FB.BB }

def cq_pl(+q: CQ) -> Bool:
  CQ{+pl, sf, bx} = q
  pl

def cq_sf(+q: CQ) -> S.SF:
  CQ{pl, +sf, bx} = q
  sf

def cq_bx(+q: CQ) -> FB.BB:
  CQ{pl, sf, +bx} = q
  bx

def cq_of(+b: FB.KB, +i: Nat) -> CQ:
  +s = S.sf_of(FB.face_surf(b, i))
  CQ{U64.is_eq(S.sf_kind(s), S.k_plane()), s, FB.face_bb(b, i)}

def cqs_of(fs: List<&2, Nat>, +b: FB.KB) -> List<&2, CQ>:
  match fs:
    case []: []
    case +h <> t: cq_of(b, h) <> cqs_of(t, b)

def cp_hit(ov: Bool, +sa: S.SF, +sb: S.SF) -> Bool:
  match ov:
    case False{}: False{}
    case True{}: FB.cop_sf(sa, sb)

def cp_push(hit: Bool, +fa: Nat, +h: Nat, +ba: FB.KB, +bb: FB.KB, +rest: List<&2, CP>) -> List<&2, CP>:
  match hit:
    case False{}: rest
    case True{}: CP{fa, h, same_orient(ba, fa, bb, h)} <> rest

def cps_b(fbs: List<&2, Nat>, +qs: List<&2, CQ>, +ba: FB.KB, +fa: Nat, +qa: CQ, +bb: FB.KB) -> List<&2, CP>:
  match fbs:
    case []: []
    case +h <> +t:
      match qs:
        case []: []
        case +q <> +qt:
          +rest = cps_b(t, qt, ba, fa, qa, bb)
          cp_push(cp_hit(Bool.and(cq_pl(q), Bool.not(FB.bb_dis(cq_bx(qa), cq_bx(q)))), cq_sf(qa), cq_sf(q)), fa, h, ba, bb, rest)

def cps_go(pl: Bool, +qs: List<&2, CQ>, +ba: FB.KB, +fa: Nat, +qa: CQ, +bb: FB.KB) -> List<&2, CP>:
  match pl:
    case False{}: []
    case True{}: cps_b(L.nat_range(FB.nfaces(bb)), qs, ba, fa, qa, bb)

def cps_a(fas: List<&2, Nat>, +qas: List<&2, CQ>, +ba: FB.KB, +bb: FB.KB, +qs: List<&2, CQ>) -> List<&2, CP>:
  match fas:
    case []: []
    case +h <> +t:
      match qas:
        case []: []
        case +qa <> +qt: List.append(&2, CP, cps_go(cq_pl(qa), qs, ba, h, qa, bb), cps_a(t, qt, ba, bb, qs))

def coin_pairs(+ba: FB.KB, +bb: FB.KB) -> List<&2, CP>:
  +na = L.nat_range(FB.nfaces(ba))
  cps_a(na, cqs_of(na, ba), ba, bb, cqs_of(L.nat_range(FB.nfaces(bb)), bb))

def ep_ea(+e: EP) -> Nat:
  EP{ea, eb, n} = e
  ea

def ep_eb(+e: EP) -> Nat:
  EP{ea, eb, n} = e
  eb

def ep_n(+e: EP) -> V.Dir:
  EP{ea, eb, n} = e
  n

def ep_has_zz(xs: List<&2, EP>, zz: Bool, +a: Nat, +b: Nat) -> Bool:
  match xs:
    case []: zz
    case +h <> +t:
      match zz:
        case True{}: True{}
        case False{}: ep_has_zz(t, Bool.and(Nat.is_eq(ep_ea(h), a), Nat.is_eq(ep_eb(h), b)), a, b)

def ep_has(xs: List<&2, EP>, +a: Nat, +b: Nat) -> Bool:
  ep_has_zz(xs, False{}, a, b)

def eps_eb(ebs: List<&2, Nat>, +ea: Nat, +n: V.Dir, +acc: List<&2, EP>) -> List<&2, EP>:
  match ebs:
    case []: acc
    case +h <> +t: eps_eb(t, ea, n, Bool.pick(List<&2, EP>, ep_has(acc, ea, h), acc, EP{ea, h, n} <> acc))

def eps_ea(eas: List<&2, Nat>, +ebs: List<&2, Nat>, +n: V.Dir, +acc: List<&2, EP>) -> List<&2, EP>:
  match eas:
    case []: acc
    case +h <> +t: eps_ea(t, ebs, n, eps_eb(ebs, h, n, acc))

def no_sh_es(es: List<&2, Nat>, +b: FB.KB) -> List<&2, Nat>:
  match es:
    case []: []
    case +h <> +t:
      +rest = no_sh_es(t, b)
      Bool.pick(List<&2, Nat>, PX.is_sh_k(Ty.ed_kind(FB.edge_at(b, h))), rest, h <> rest)

def edge_pairs(cs: List<&2, CP>, +ba: FB.KB, +bb: FB.KB, +acc: List<&2, EP>) -> List<&2, EP>:
  match cs:
    case []: acc
    case +h <> +t:
      +n = FB.plane_n(FB.face_surf(ba, cp_fa(h)))
      edge_pairs(t, ba, bb, eps_ea(no_sh_es(PX.face_es(ba, cp_fa(h)), ba), no_sh_es(PX.face_es(bb, cp_fb(h)), bb), n, acc))

def ek1(xs: List<&2, Ty.EdgeKind>) -> Ty.EdgeKind:
  match xs:
    case []: Ty.EK_degenerate{}
    case +h <> +t: h

def bz_line(+p0: V.Point, +p1: V.Point, +p2: V.Point, +p3: V.Point) -> Bool:
  +d = S.psub(p3, p0)
  +l2 = S.dot(d, d)
  +dl = S.dlen(d)
  +d1 = S.psub(p1, p0)
  +d2 = S.psub(p2, p0)
  +u1 = F64.div(S.dot(d1, d), l2)
  +u2 = F64.div(S.dot(d2, d), l2)
  +lim = F64.mul(1.0e-11f64, F64.mul(dl, F64.add(1.0f64, F64.add(dl, S.dist(p0, S.pt(0.0f64, 0.0f64, 0.0f64))))))
  +col = Bool.and(F64.is_le(S.dlen(S.cross(d1, d)), lim), F64.is_le(S.dlen(S.cross(d2, d)), lim))
  +mon = Bool.and(F64.is_le(F64.neg(1.0e-12f64), u1), Bool.and(F64.is_le(u1, F64.add(u2, 1.0e-12f64)), F64.is_le(u2, F64.add(1.0f64, 1.0e-12f64))))
  Bool.and(F64.is_lt(1.0e-12f64, dl), Bool.and(col, mon))

def rq_wall(+w: G.RQBez, +n: V.Dir) -> List<&2, G.GVal>:
  G.Rq{+p0, +p1, +p2, +w0, +w1, +w2} = w
  +m = S.padd(p0, 0.5f64, S.psub(p2, p0))
  +kk = F64.div(F64.mul(w1, w1), F64.sub(1.0f64, F64.mul(w1, w1)))
  +c0 = S.padd(m, kk, S.psub(m, p1))
  [G.GV_cy{G.Cy{c0, n, S.dist(p0, c0)}}]

def extr_go(+c: G.GVal, +n: V.Dir) -> List<&2, G.GVal>:
  match c:
    case G.GV_ln{w}:
      G.Ln{+p, +d} = w
      [G.GV_pl{G.Pl{p, S.dunit(d), n}}]
    case G.GV_cc{w}:
      G.Cc{+c0, +u, +v, +r} = w
      [G.GV_cy{G.Cy{c0, n, r}}]
    case G.GV_rq{+w}: Bool.pick(List<&2, G.GVal>, EF.rq_round(w), rq_wall(w, n), [])
    case G.GV_bz{w}:
      G.Bz{+p0, +p1, +p2, +p3} = w
      +d = S.psub(p3, p0)
      Bool.pick(List<&2, G.GVal>, bz_line(p0, p1, p2, p3), [G.GV_pl{G.Pl{p0, S.dunit(d), n}}], [])
    case _: []

def extr_of(+k: List<&2, Ty.EdgeKind>, +n: V.Dir) -> List<&2, G.GVal>:
  extr_go(EF.ek_curve(ek1(k)), n)

def g1(xs: List<&2, G.GVal>) -> G.GVal:
  match xs:
    case []: G.GV_f{0.0f64}
    case +h <> +t: h

def rq_ang(+c0: V.Point, +n: V.Dir, +a: V.Dir, +q: V.Point) -> F64:
  +d = S.psub(q, c0)
  S.fatan2(S.dot(S.cross(a, d), n), S.dot(a, d))

def rq_bis(n: Nat, +g: G.GVal, +c0: V.Point, +nn: V.Dir, +a: V.Dir, +target: F64, +lo: F64, +hi: F64) -> F64:
  match n:
    case 0n: F64.mul(0.5f64, F64.add(lo, hi))
    case 1n+m:
      +mid = F64.mul(0.5f64, F64.add(lo, hi))
      +am = rq_ang(c0, nn, a, EF.ev(g, mid))
      +up = F64.is_lt(am, target)
      rq_bis(m, g, c0, nn, a, target, Bool.pick(F64, up, mid, lo), Bool.pick(F64, up, hi, mid))

def rq_t(+p0: V.Point, +p1: V.Point, +p2: V.Point, +w: F64, +p: V.Point) -> F64:
  +m = S.padd(p0, 0.5f64, S.psub(p2, p0))
  +kk = F64.div(F64.mul(w, w), F64.sub(1.0f64, F64.mul(w, w)))
  +c0 = S.padd(m, kk, S.psub(m, p1))
  +nn = S.dunit(S.cross(S.psub(p0, c0), S.psub(p1, c0)))
  +a = S.psub(p0, c0)
  +g = {G.GV_rq{G.Rq{p0, p1, p2, 1.0f64, w, 1.0f64}} : G.GVal}
  rq_bis(80n, g, c0, nn, a, rq_ang(c0, nn, a, p), 0.0f64, 1.0f64)

def co_bz_inv(n: Nat, +a: F64, +b: F64, +u1: F64, +u2: F64, +u: F64) -> F64:
  match n:
    case 0n: F64.mul(0.5f64, F64.add(a, b))
    case 1n+m:
      +mid = F64.mul(0.5f64, F64.add(a, b))
      +s = F64.sub(1.0f64, mid)
      +um = F64.add(F64.add(F64.mul(3.0f64, F64.mul(F64.mul(s, s), F64.mul(mid, u1))),
        F64.mul(3.0f64, F64.mul(s, F64.mul(F64.mul(mid, mid), u2)))), F64.mul(mid, F64.mul(mid, mid)))
      +lt = F64.is_lt(um, u)
      co_bz_inv(m, Bool.pick(F64, lt, mid, a), Bool.pick(F64, lt, b, mid), u1, u2, u)

def ta_bz_inv(in01: Bool, +u1: F64, +u2: F64, +s: F64) -> F64:
  match in01:
    case True{}: co_bz_inv(55n, 0.0f64, 1.0f64, u1, u2, s)
    case False{}: s

def ta_bz(ok: Bool, +p0: V.Point, +p1: V.Point, +p2: V.Point, +p3: V.Point, +p: V.Point) -> F64:
  match ok:
    case False{}: F64.neg(1.0f64)
    case True{}:
      +d = S.psub(p3, p0)
      +l2 = S.dot(d, d)
      +s = F64.div(S.dot(S.psub(p, p0), d), l2)
      +u1 = F64.max(0.0f64, F64.min(1.0f64, F64.div(S.dot(S.psub(p1, p0), d), l2)))
      +u2 = F64.max(0.0f64, F64.min(1.0f64, F64.div(S.dot(S.psub(p2, p0), d), l2)))
      ta_bz_inv(Bool.and(F64.is_le(0.0f64, s), F64.is_le(s, 1.0f64)), u1, u2, s)

def rq_ta(round: Bool, w: G.RQBez, +p: V.Point) -> F64:
  match round:
    case False{}: EF.cn_t(w, p)
    case True{}:
      G.Rq{+p0, +p1, +p2, +w0, +w1, +w2} = w
      rq_t(p0, p1, p2, w1, p)

def ta_go(+c: G.GVal, +p: V.Point) -> F64:
  match c:
    case G.GV_ln{w}:
      G.Ln{+p0, +d} = w
      F64.div(S.dot(S.psub(p, p0), d), S.dot(d, d))
    case G.GV_cc{w}:
      G.Cc{+c0, +u, +v, +r} = w
      +q = S.psub(p, c0)
      +phi = S.fatan2(S.dot(q, v), S.dot(q, u))
      +h = F64.mul(0.25f64, phi)
      F64.div(S.fsin(h), S.fcos(h))
    case G.GV_rq{+w}: rq_ta(EF.rq_round(w), w, p)
    case G.GV_bz{w}:
      G.Bz{+p0, +p1, +p2, +p3} = w
      ta_bz(bz_line(p0, p1, p2, p3), p0, p1, p2, p3, p)
    case _: F64.neg(1.0f64)

def ta_of(+k: List<&2, Ty.EdgeKind>, +p: V.Point) -> F64:
  ta_go(EF.ek_curve(ek1(k)), p)

def cx_hs(+c: CX) -> List<&2, PX.HX>:
  CX{hs, g, ok} = c
  hs

def cx_g(+c: CX) -> PX.GV:
  CX{hs, g, ok} = c
  g

def cx_ok(+c: CX) -> Bool:
  CX{hs, g, ok} = c
  ok

def hx_faces(fs: List<&2, Nat>, +side: U64, +e: Nat, +t: F64, +p: V.Point, +v: Nat,
    +acc: List<&2, PX.HX>) -> List<&2, PX.HX>:
  match fs:
    case []: acc
    case +h <> +r: hx_faces(r, side, e, t, p, v, PX.HX{side, e, t, p, v, h} <> acc)

def strict_in(+t: F64, +lo: F64, +hi: F64) -> Bool:
  Bool.and(F64.is_lt(lo, t), F64.is_lt(t, hi))

def one_hit(hs: List<&2, EF.EH>, +ka: List<&2, Ty.EdgeKind>, +ea: Nat, +eb: Nat, +ba: FB.KB,
    +bb: FB.KB, +lob: F64, +hib: F64, +c: CX) -> CX:
  match hs:
    case []: c
    case +h <> +t:
      +p = EF.eh_p(h)
      +tb = EF.eh_t(h)
      +ta = ta_of(ka, p)
      +kk = ek1(ka)
      +inb = strict_in(tb, lob, hib)
      +ina = strict_in(ta, EF.ek_lo(kk), EF.ek_hi(kk))
      +on = F64.is_lt(S.dist(EF.ev(EF.ek_curve(kk), ta), p), 1.0e-6f64)
      +keep = Bool.and(inb, Bool.and(ina, on))
      +r = PX.gv_add(cx_g(c), p)
      +v = PX.vi_i(r)
      +nhs = hx_faces(FB.edge_faces(ba, ea), 1u64, eb, tb, p, v,
        hx_faces(FB.edge_faces(bb, eb), 0u64, ea, ta, p, v, cx_hs(c)))
      one_hit(t, ka, ea, eb, ba, bb, lob, hib,
        Bool.pick(CX, keep, CX{nhs, PX.vi_g(r), Bool.and(cx_ok(c), EF.eh_ok(h))}, c))

def surfs(fs: List<&2, Nat>, +b: FB.KB) -> List<&2, G.GVal>:
  match fs:
    case []: []
    case +h <> +t: FB.face_surf(b, h) <> surfs(t, b)

def sw_hit(hs: List<&2, EF.EH>, +ka: List<&2, Ty.EdgeKind>, +kb: List<&2, Ty.EdgeKind>, +ea: Nat, +eb: Nat, +ba: FB.KB,
    +bb: FB.KB, +c: CX) -> CX:
  match hs:
    case []: c
    case +h <> +t:
      +p = EF.eh_p(h)
      +ta = EF.eh_t(h)
      +tb = ta_of(kb, p)
      +ka1 = ek1(ka)
      +kb1 = ek1(kb)
      +ina = strict_in(ta, EF.ek_lo(ka1), EF.ek_hi(ka1))
      +inb = strict_in(tb, EF.ek_lo(kb1), EF.ek_hi(kb1))
      +on = F64.is_lt(S.dist(EF.ev(EF.ek_curve(kb1), tb), p), 1.0e-6f64)
      +keep = Bool.and(inb, Bool.and(ina, on))
      +r = PX.gv_add(cx_g(c), p)
      +v = PX.vi_i(r)
      +nhs = hx_faces(FB.edge_faces(ba, ea), 1u64, eb, tb, p, v,
        hx_faces(FB.edge_faces(bb, eb), 0u64, ea, ta, p, v, cx_hs(c)))
      sw_hit(t, ka, kb, ea, eb, ba, bb,
        Bool.pick(CX, keep, CX{nhs, PX.vi_g(r), Bool.and(cx_ok(c), EF.eh_ok(h))}, c))

def sw_go(ok: Bool, on: Bool, +ex: List<&2, G.GVal>, +gs: List<&2, G.GVal>, +ka: List<&2, Ty.EdgeKind>, +kb: List<&2, Ty.EdgeKind>,
    +ea: Nat, +eb: Nat, +ba: FB.KB, +bb: FB.KB, +c: CX) -> CX:
  match ok:
    case False{}: CX{cx_hs(c), cx_g(c), False{}}
    case True{}:
      match on:
        case True{}: c
        case False{}: sw_hit(EF.ehs_hs(EF.edge_hits(ek1(ka), S.sf_of(g1(ex)), gs)), ka, kb, ea, eb, ba, bb, c)

def pair_sw(+n: V.Dir, +gs: List<&2, G.GVal>, +ka: List<&2, Ty.EdgeKind>, +kb: List<&2, Ty.EdgeKind>,
    +ea: Nat, +eb: Nat, +ba: FB.KB, +bb: FB.KB, +c: CX) -> CX:
  +ex = extr_of(kb, n)
  +ok = Bool.not(Nat.is_eq(List.length(&2, G.GVal, ex), 0n))
  +on = Bool.and(ok, Bool.or(PX.in_plane(ek1(ka), S.sf_of(g1(ex))), PX.on_cyl(ek1(ka), S.sf_of(g1(ex)))))
  sw_go(ok, on, ex, gs, ka, kb, ea, eb, ba, bb, c)

def pair_go(ok: Bool, on: Bool, +ex: List<&2, G.GVal>, +gs: List<&2, G.GVal>, +ka: List<&2, Ty.EdgeKind>, +kb: List<&2, Ty.EdgeKind>,
    +ea: Nat, +eb: Nat, +ba: FB.KB, +bb: FB.KB, +n: V.Dir, +c: CX) -> CX:
  match ok:
    case False{}: pair_sw(n, gs, ka, kb, ea, eb, ba, bb, c)
    case True{}:
      match on:
        case True{}: c
        case False{}:
          +r = EF.edge_hits(ek1(kb), S.sf_of(g1(ex)), gs)
          one_hit(EF.ehs_hs(r), ka, ea, eb, ba, bb, EF.ek_lo(ek1(kb)), EF.ek_hi(ek1(kb)), c)

def pair_x(+e: EP, +ba: FB.KB, +bb: FB.KB, +c: CX) -> CX:
  +ea = ep_ea(e)
  +eb = ep_eb(e)
  +ka = {[Ty.ed_kind(FB.edge_at(ba, ea))] : List<&2, Ty.EdgeKind>}
  +kb = {[Ty.ed_kind(FB.edge_at(bb, eb))] : List<&2, Ty.EdgeKind>}
  +ex = extr_of(ka, ep_n(e))
  +gs = List.append(&2, G.GVal, surfs(FB.edge_faces(ba, ea), ba), surfs(FB.edge_faces(bb, eb), bb))
  +ok = Bool.not(Nat.is_eq(List.length(&2, G.GVal, ex), 0n))
  +on = Bool.and(ok, Bool.or(PX.in_plane(ek1(kb), S.sf_of(g1(ex))), PX.on_cyl(ek1(kb), S.sf_of(g1(ex)))))
  pair_go(ok, on, ex, gs, ka, kb, ea, eb, ba, bb, ep_n(e), c)

def pairs_x(es: List<&2, EP>, +ba: FB.KB, +bb: FB.KB, +c: CX) -> CX:
  match es:
    case []: c
    case +h <> +t: pairs_x(t, ba, bb, pair_x(h, ba, bb, c))

def crossings(+cps: List<&2, CP>, +ba: FB.KB, +bb: FB.KB, +g: PX.GV) -> CX:
  pairs_x(edge_pairs(cps, ba, bb, []), ba, bb, CX{[], g, True{}})

def partner_of(cs: List<&2, CP>, +sd: U64, +fi: Nat) -> List<&2, CP>:
  match cs:
    case []: []
    case +h <> +t:
      +rest = partner_of(t, sd, fi)
      +m = Bool.pick(Bool, U64.is_eq(sd, 0u64), Nat.is_eq(cp_fa(h), fi), Nat.is_eq(cp_fb(h), fi))
      Bool.pick(List<&2, CP>, m, h <> rest, rest)

def on_code_zz(cs: List<&2, CP>, done: Bool, +acc: U64, +sd: U64, +ob: FB.KB, +p: V.Point) -> U64:
  match cs:
    case []: acc
    case +h <> +t:
      match done:
        case True{}: acc
        case False{}:
          +pf = Bool.pick(Nat, U64.is_eq(sd, 0u64), cp_fb(h), cp_fa(h))
          +inn = FB.pt_in_face(ob, pf, p)
          on_code_zz(t, inn, Bool.pick(U64, inn, Bool.pick(U64, cp_so(h), 4u64, 5u64), acc), sd, ob, p)

def on_code(cs: List<&2, CP>, +sd: U64, +ob: FB.KB, +p: V.Point) -> U64:
  on_code_zz(cs, False{}, 0u64, sd, ob, p)

def all_fo(fs: List<&2, Nat>, +side: U64, +e: Nat, +t: F64, +p: V.Point, +v: Nat, +acc: List<&2, PX.HX>) -> List<&2, PX.HX>:
  match fs:
    case []: acc
    case +h <> +r: all_fo(r, side, e, t, p, v, PX.HX{side, e, t, p, v, h} <> acc)

def tj_one(+side: U64, +ea: Nat, +ka: List<&2, Ty.EdgeKind>, +p: V.Point, +ob: FB.KB, +c: CX) -> CX:
  +kk = ek1(ka)
  +ta = ta_of(ka, p)
  +on = F64.is_lt(S.dist(EF.ev(EF.ek_curve(kk), ta), p), 1.0e-9f64)
  +inn = strict_in(ta, EF.ek_lo(kk), EF.ek_hi(kk))
  +notend = Bool.and(F64.is_lt(1.0e-9f64, S.dist(EF.ev(EF.ek_curve(kk), EF.ek_lo(kk)), p)),
    F64.is_lt(1.0e-9f64, S.dist(EF.ev(EF.ek_curve(kk), EF.ek_hi(kk)), p)))
  +r = PX.gv_add(cx_g(c), p)
  Bool.pick(CX, Bool.and(on, Bool.and(inn, notend)),
    CX{all_fo(L.nat_range(FB.nfaces(ob)), side, ea, ta, p, PX.vi_i(r), cx_hs(c)), PX.vi_g(r), cx_ok(c)}, c)

def tj_ends(+side: U64, +ea: Nat, +b: FB.KB, +ob: FB.KB, +eb: Nat, +c: CX) -> CX:
  +ka = {[Ty.ed_kind(FB.edge_at(b, ea))] : List<&2, Ty.EdgeKind>}
  +edb = FB.edge_at(ob, eb)
  +p0 = FB.vpt(ob, Ty.ed_v0(edb))
  +p1 = FB.vpt(ob, Ty.ed_v1(edb))
  tj_one(side, ea, ka, p1, ob, tj_one(side, ea, ka, p0, ob, c))

def tj_pairs(es: List<&2, EP>, +ba: FB.KB, +bb: FB.KB, +c: CX) -> CX:
  match es:
    case []: c
    case +h <> +t:
      +c1 = tj_ends(0u64, ep_ea(h), ba, bb, ep_eb(h), c)
      tj_pairs(t, ba, bb, tj_ends(1u64, ep_eb(h), bb, ba, ep_ea(h), c1))

def tjunctions(+cps: List<&2, CP>, +ba: FB.KB, +bb: FB.KB, +g: PX.GV) -> CX:
  tj_pairs(edge_pairs(cps, ba, bb, []), ba, bb, CX{[], g, True{}})
