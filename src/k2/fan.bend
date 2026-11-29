import Base
import ../c06/model.bend as M
import ../c06/sx.bend as S
import ../k1/sf.bend as KS
import ./kgap.bend as KG

type Ar is Data:
  Ar{ cx: F64, cy: F64, r: F64, t0: F64, t1: F64, z0: F64, z1: F64 }

type Pp is Data:
  Pp{ same: List<&2, Ar>, rest: List<&2, Ar> }

type Bl is Data:
  Bl{ rc: F64, th: F64, r1: F64, b1: F64, r2: F64, b2: F64, w: F64 }

type BS is Data:
  BS{ ok: Bool, why: String, bs: List<&2, Bl> }

type Be is Data:
  Be{ r: F64, beta: F64 }

type Cm is Data:
  Cm{ n: Nat, x0: F64, y0: F64, x1: F64, y1: F64 }

def ex_sq(n: Nat, +y: F64) -> F64:
  match n:
    case 0n: y
    case 1n+k: ex_sq(k, F64.mul(y, y))

def ex_tay(n: Nat, +x: F64, +term: F64, +acc: F64, +i: F64) -> F64:
  match n:
    case 0n: acc
    case 1n+k:
      +t = F64.div(F64.mul(term, x), i)
      ex_tay(k, x, t, F64.add(acc, t), F64.add(i, 1.0f64))

def fexp(+x: F64) -> F64:
  ex_sq(20n, ex_tay(12n, F64.div(x, 1048576.0f64), 1.0f64, 1.0f64, 1.0f64))

def ln_sq(n: Nat, +x: F64) -> F64:
  match n:
    case 0n: x
    case 1n+k: ln_sq(k, F64.sqrt(x))

def ln_ser(n: Nat, +y2: F64, +p: F64, +acc: F64, +d: F64) -> F64:
  match n:
    case 0n: acc
    case 1n+k: ln_ser(k, y2, F64.mul(p, y2), F64.add(acc, F64.div(p, d)), F64.add(d, 2.0f64))

def fln(+x: F64) -> F64:
  +m = ln_sq(20n, x)
  +y = F64.div(F64.sub(m, 1.0f64), F64.add(m, 1.0f64))
  F64.mul(2097152.0f64, ln_ser(8n, F64.mul(y, y), y, 0.0f64, 1.0f64))

def fpow(+x: F64, +a: F64) -> F64:
  fexp(F64.mul(a, fln(x)))

def r4(+x: F64) -> F64:
  F64.div(KS.f_round(F64.mul(x, 10000.0f64)), 10000.0f64)

def deg(+a: F64) -> F64:
  F64.mul(a, F64.div(180.0f64, KS.pi()))

def ar_of(+t: KG.TR) -> Ar:
  KG.TR{+k, +ax, +ay, +bx, +by, +r, +t0, +t1, +z0, +z1, +xe} = t
  Ar{ax, ay, r, t0, t1, z0, z1}

def ar_off(+a: Ar) -> Bool:
  Ar{+cx, +cy, +r, +t0, +t1, +z0, +z1} = a
  F64.is_lt(F64.mul(1.0e-9f64, F64.add(1.0f64, r)), F64.add(F64.abs(cx), F64.abs(cy)))

def arcs_go(ts: List<&2, KG.TR>, +acc: List<&2, Ar>) -> List<&2, Ar>:
  match ts:
    case []: acc
    case +h <> +t:
      +a = ar_of(h)
      +keep = Bool.and(U64.is_eq(KG.tr_k(h), 2u64), ar_off(a))
      arcs_go(t, Bool.pick(List<&2, Ar>, keep, a <> acc, acc))

def same_c(+a: Ar, +b: Ar) -> Bool:
  Ar{+ax, +ay, +ar, +a0, +a1, +az0, +az1} = a
  Ar{+bx, +by, +br, +b0, +b1, +bz0, +bz1} = b
  +s = F64.add(1.0f64, F64.add(F64.abs(ax), F64.abs(ay)))
  F64.is_le(F64.add(F64.abs(F64.sub(ax, bx)), F64.abs(F64.sub(ay, by))), F64.mul(1.0e-9f64, s))

def part_go(xs: List<&2, Ar>, +h: Ar, +s: List<&2, Ar>, +o: List<&2, Ar>) -> Pp:
  match xs:
    case []: Pp{s, o}
    case +x <> +t:
      +c = same_c(h, x)
      part_go(t, h, Bool.pick(List<&2, Ar>, c, x <> s, s), Bool.pick(List<&2, Ar>, c, o, x <> o))

def pp_same(+p: Pp) -> List<&2, Ar>:
  Pp{+same, +rest} = p
  same

def pp_rest(+p: Pp) -> List<&2, Ar>:
  Pp{+same, +rest} = p
  rest

def be_at(+cx: F64, +cy: F64, +rc: F64, +t: F64, +s: F64) -> Be:
  +px = F64.add(cx, F64.mul(rc, KS.fcos(t)))
  +py = F64.add(cy, F64.mul(rc, KS.fsin(t)))
  +r = F64.sqrt(F64.add(F64.mul(px, px), F64.mul(py, py)))
  +tx = F64.neg(KS.fsin(t))
  +ty = KS.fcos(t)
  +sg = Bool.pick(F64, F64.is_lt(F64.add(F64.mul(tx, px), F64.mul(ty, py)), 0.0f64), F64.neg(1.0f64), 1.0f64)
  +ux = F64.mul(sg, tx)
  +uy = F64.mul(sg, ty)
  +ex = F64.div(F64.mul(F64.neg(s), py), r)
  +ey = F64.div(F64.mul(s, px), r)
  +cb = F64.neg(F64.add(F64.mul(ux, ex), F64.mul(uy, ey)))
  +sb = F64.div(F64.add(F64.mul(ux, px), F64.mul(uy, py)), r)
  Be{r, KS.fatan2(sb, cb)}

def bl_ends(+rc: F64, +th: F64, +w: F64, +ea: Be, +eb: Be) -> Bl:
  Be{+ra, +ba} = ea
  Be{+rb, +bb} = eb
  Bool.pick(Bl, F64.is_lt(ra, rb), Bl{rc, th, ra, ba, rb, bb, w}, Bl{rc, th, rb, bb, ra, ba, w})

def on_r(+cx: F64, +cy: F64, +r: F64, +x: F64, +y: F64) -> Bool:
  +dx = F64.sub(x, cx)
  +dy = F64.sub(y, cy)
  F64.is_le(F64.abs(F64.sub(F64.sqrt(F64.add(F64.mul(dx, dx), F64.mul(dy, dy))), r)), F64.mul(1.0e-6f64, F64.add(1.0f64, r)))

def cap_hit(+t: KG.TR, +cx: F64, +cy: F64, +ri: F64, +ro: F64) -> Bool:
  KG.TR{+k, +ax, +ay, +bx, +by, r, t0, t1, z0, z1, xe} = t
  Bool.and(U64.is_eq(k, 1u64), Bool.or(Bool.and(on_r(cx, cy, ri, ax, ay), on_r(cx, cy, ro, bx, by)), Bool.and(on_r(cx, cy, ro, ax, ay), on_r(cx, cy, ri, bx, by))))

def cm_add(+c: Cm, +t: KG.TR) -> Cm:
  Cm{+n, +x0, +y0, +x1, +y1} = c
  KG.TR{k, +ax, +ay, +bx, +by, r, t0, t1, z0, z1, xe} = t
  +mx = F64.mul(0.5f64, F64.add(ax, bx))
  +my = F64.mul(0.5f64, F64.add(ay, by))
  Bool.pick(Cm, Nat.is_eq(n, 0n), Cm{1n, mx, my, x1, y1}, Bool.pick(Cm, Nat.is_eq(n, 1n), Cm{2n, x0, y0, mx, my}, Cm{Nat.add(n, 1n), x0, y0, x1, y1}))

def cap_go(ls: List<&2, KG.TR>, +cx: F64, +cy: F64, +ri: F64, +ro: F64, +acc: Cm) -> Cm:
  match ls:
    case []: acc
    case +h <> +t: cap_go(t, cx, cy, ri, ro, Bool.pick(Cm, cap_hit(h, cx, cy, ri, ro), cm_add(acc, h), acc))

def bl_cm(+c: Cm, +ax: F64, +ay: F64, +rc: F64, +th: F64, +w: F64, +s: F64) -> Bl:
  Cm{+n, +x0, +y0, +x1, +y1} = c
  +ea = be_at(ax, ay, rc, KS.fatan2(F64.sub(y0, ay), F64.sub(x0, ax)), s)
  +eb = be_at(ax, ay, rc, KS.fatan2(F64.sub(y1, ay), F64.sub(x1, ax)), s)
  Bool.pick(Bl, Nat.is_eq(n, 2n), bl_ends(rc, th, w, ea, eb), Bl{rc, F64.nan(), 0.0f64, 0.0f64, 0.0f64, 0.0f64, w})

def bl_of(+a: Ar, +b: Ar, +s: F64, +ls: List<&2, KG.TR>) -> Bl:
  Ar{+ax, +ay, +ar, +a0, +a1, +az0, +az1} = a
  Ar{+bx, +by, +br, +b0, +b1, +bz0, +bz1} = b
  +rc = F64.mul(0.5f64, F64.add(ar, br))
  bl_cm(cap_go(ls, ax, ay, F64.min(ar, br), F64.max(ar, br), Cm{0n, 0.0f64, 0.0f64, 0.0f64, 0.0f64}), ax, ay, rc, F64.abs(F64.sub(ar, br)), F64.sub(F64.min(az1, bz1), F64.max(az0, bz0)), s)

def L_one(xs: List<&2, Ar>) -> Ar:
  match xs:
    case []: Ar{0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64}
    case +h <> +t: h

def bl_add(+h: Ar, +same: List<&2, Ar>, +s: F64, +ls: List<&2, KG.TR>, +acc: BS) -> BS:
  BS{+ok, +why, +bs} = acc
  +one = Nat.is_eq(List.length(&2, Ar, same), 1n)
  Bool.pick(BS, one, BS{ok, why, bl_of(h, L_one(same), s, ls) <> bs},
    BS{False{}, Bool.pick(String, ok, "blade-faces-not-paired: each blade needs exactly two concentric off-axis cylinder faces", why), bs})

def bl_go(fuel: Nat, +xs: List<&2, Ar>, +s: F64, +ls: List<&2, KG.TR>, +acc: BS) -> BS:
  match fuel:
    case 0n: acc
    case 1n+k:
      match xs:
        case []: acc
        case +h <> +t:
          +pp = part_go(t, h, [], [])
          bl_go(k, pp_rest(pp), s, ls, bl_add(h, pp_same(pp), s, ls, acc))

def near(+a: F64, +b: F64) -> Bool:
  F64.is_le(F64.abs(F64.sub(a, b)), F64.mul(1.0e-6f64, F64.add(1.0f64, F64.abs(a))))

def bl_eq(+a: Bl, +b: Bl) -> Bool:
  Bl{+rca, +tha, +r1a, +b1a, +r2a, +b2a, +wa} = a
  Bl{+rcb, +thb, +r1b, +b1b, +r2b, +b2b, +wb} = b
  Bool.and(Bool.and(Bool.and(near(rca, rcb), near(tha, thb)), Bool.and(near(r1a, r1b), near(b1a, b1b))),
    Bool.and(Bool.and(near(r2a, r2b), near(b2a, b2b)), near(wa, wb)))

def all_eq_zz(xs: List<&2, Bl>, zz: Bool, +h: Bl) -> Bool:
  match xs:
    case []: zz
    case +x <> +t:
      match zz:
        case False{}: False{}
        case True{}: all_eq_zz(t, bl_eq(h, x), h)

def L_bl(xs: List<&2, Bl>) -> Bl:
  match xs:
    case []: Bl{0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64, 0.0f64}
    case +h <> +t: h

def bl_s(+b: Bl) -> String:
  Bl{+rc, +th, +r1, +b1, +r2, +b2, +w} = b
  " [r1=" ++ S.f_show(r4(r1)) ++ " beta1=" ++ S.f_show(r4(deg(b1))) ++ " r2=" ++ S.f_show(r4(r2)) ++ " beta2=" ++ S.f_show(r4(deg(b2))) ++ " t=" ++ S.f_show(r4(th)) ++ " w=" ++ S.f_show(r4(w)) ++ "]"

def bls_s(xs: List<&2, Bl>) -> String:
  match xs:
    case []: ""
    case +h <> +t: bl_s(h) ++ bls_s(t)

def bl_bad(+b: Bl) -> Bool:
  Bl{+rc, +th, +r1, +b1, +r2, +b2, +w} = b
  Bool.not(F64.is_eq(th, th))

def any_bad_zz(xs: List<&2, Bl>, zz: Bool) -> Bool:
  match xs:
    case []: zz
    case +h <> +t:
      match zz:
        case True{}: True{}
        case False{}: any_bad_zz(t, bl_bad(h))

def shape(+b2: F64) -> String:
  Bool.pick(String, F64.is_lt(F64.abs(F64.sub(b2, 90.0f64)), 0.5f64), "radial",
    Bool.pick(String, F64.is_lt(b2, 90.0f64), "backward-curved", "forward-curved"))

def geo_line(+id: U64, +z: Nat, +b: Bl) -> String:
  Bl{+rc, +th, +r1, +b1, +r2, +b2, +w} = b
  "fan " ++ U64.show(id) ++ " blades=" ++ Nat.show(z) ++ " axis z through (0,0) camber-radius=" ++ S.f_show(r4(rc)) ++ " thickness=" ++ S.f_show(r4(th)) ++
    " inlet r1=" ++ S.f_show(r4(r1)) ++ " beta1=" ++ S.f_show(r4(deg(b1))) ++ " deg outlet r2=" ++ S.f_show(r4(r2)) ++ " beta2=" ++ S.f_show(r4(deg(b2))) ++
    " deg width=" ++ S.f_show(r4(w)) ++ " shape=" ++ shape(deg(b2))

def slip(+z: F64, +b2: F64, +eps: F64) -> F64:
  +sw = F64.sub(1.0f64, F64.div(F64.sqrt(KS.fsin(b2)), fpow(z, 0.7f64)))
  +el = fexp(F64.div(F64.mul(F64.neg(8.16f64), KS.fsin(b2)), z))
  +q = F64.div(F64.sub(eps, el), F64.sub(1.0f64, el))
  Bool.pick(F64, F64.is_le(eps, el), sw, F64.mul(sw, F64.sub(1.0f64, F64.mul(q, F64.mul(q, q)))))

def perf_line(+rpm: F64, +rho: F64, +z: Nat, +b: Bl) -> String:
  Bl{+rc, +th, +r1, +b1, +r2, +b2, +w} = b
  +zf = U64.to_f64(U64.from_nat(z))
  +om = F64.div(F64.mul(F64.mul(2.0f64, KS.pi()), F64.abs(rpm)), 60.0f64)
  +u1 = F64.mul(om, F64.mul(r1, 0.001f64))
  +u2 = F64.mul(om, F64.mul(r2, 0.001f64))
  +wm = F64.mul(w, 0.001f64)
  +tm = F64.mul(th, 0.001f64)
  +a1 = F64.mul(wm, F64.sub(F64.mul(F64.mul(2.0f64, KS.pi()), F64.mul(r1, 0.001f64)), F64.div(F64.mul(zf, tm), KS.fsin(b1))))
  +a2 = F64.mul(wm, F64.sub(F64.mul(F64.mul(2.0f64, KS.pi()), F64.mul(r2, 0.001f64)), F64.div(F64.mul(zf, tm), KS.fsin(b2))))
  +q = F64.mul(a1, F64.div(F64.mul(u1, KS.fsin(b1)), KS.fcos(b1)))
  +eps = F64.div(r1, r2)
  +el = fexp(F64.div(F64.mul(F64.neg(8.16f64), KS.fsin(b2)), zf))
  +sg = slip(zf, b2, eps)
  +cm2 = F64.div(q, a2)
  +cu2 = F64.sub(F64.mul(sg, u2), F64.div(F64.mul(cm2, KS.fcos(b2)), KS.fsin(b2)))
  +dp = F64.mul(F64.mul(rho, u2), cu2)
  +dp0 = F64.mul(F64.mul(rho, sg), F64.mul(u2, u2))
  "fan at " ++ S.f_show(r4(rpm)) ++ " r/min rho=" ++ S.f_show(r4(rho)) ++ " kg/m3: u2=" ++ S.f_show(r4(u2)) ++ " m/s shock-free-flow=" ++ S.f_show(r4(F64.mul(q, 3600.0f64))) ++
    " m3/h (zero incidence at r1, no inlet swirl) slip=" ++ S.f_show(r4(sg)) ++ " (Wiesner, r1/r2=" ++ S.f_show(r4(eps)) ++ " limit=" ++ S.f_show(r4(el)) ++ ") cu2=" ++ S.f_show(r4(cu2)) ++
    " m/s pressure-rise=" ++ S.f_show(r4(dp)) ++ " Pa shut-off=" ++ S.f_show(r4(dp0)) ++ " Pa air-power=" ++ S.f_show(r4(F64.mul(dp, q))) ++
    " W method=euler-1d-wiesner-slip (ideal impeller, losses excluded: an upper bound on the static-to-total rise) status=analyzed"

def fan_k(code: U64, +id: U64, +rpm: F64, +rho: F64, +why: String, +bs: List<&2, Bl>) -> String:
  match code:
    case 1u64: "error invalid-input | fan | why: " ++ why ++ " | fix: fan reads blades extruded along z on a wheel turning about the z axis"
    case 2u64: "error invalid-input | fan | why: no-blades: no off-axis cylinder faces | fix: model the blades as arcs in a z prism"
    case 3u64: "error invalid-input | fan | why: blades-differ: the blades are not identical in camber, thickness, radii or angles:" ++ bls_s(bs) ++ " | fix: build the blades as one pattern"
    case 5u64: "error invalid-input | fan | why: blade-ends-not-found: a blade needs two end faces joining its two arcs | fix: close each blade with a line at both ends"
    case 4u64: "error invalid-input | fan | why: speed and density must be positive finite numbers | fix: fan NODE RPM [RHO]"
    case _:
      +z = List.length(&2, Bl, bs)
      geo_line(id, z, L_bl(bs)) ++ "\n" ++ perf_line(rpm, rho, z, L_bl(bs))

def fan_b2(+r: BS, +tl: KG.TL, +id: U64, +rpm: F64, +rho: F64) -> String:
  BS{+ok, +why, +bs} = r
  +bad_in = Bool.not(Bool.and(Bool.and(F64.is_lt(0.0f64, F64.abs(rpm)), F64.is_lt(F64.abs(rpm), 1.0e7f64)), Bool.and(F64.is_lt(0.0f64, rho), F64.is_lt(rho, 1.0e5f64))))
  +code = Bool.pick(U64, bad_in, 4u64, Bool.pick(U64, Bool.not(KG.tl_ok(tl)), 1u64, Bool.pick(U64, Bool.not(ok), 1u64,
    Bool.pick(U64, Nat.is_eq(List.length(&2, Bl, bs), 0n), 2u64, Bool.pick(U64, any_bad_zz(bs, False{}), 5u64, Bool.pick(U64, Bool.not(all_eq_zz(bs, True{}, L_bl(bs))), 3u64, 0u64))))))
  fan_k(code, id, rpm, rho, Bool.pick(String, KG.tl_ok(tl), why, KG.tl_why(tl)), bs)

def fan_bs(+tl: KG.TL, +id: U64, +rpm: F64, +rho: F64) -> String:
  +xs = arcs_go(KG.tl_ts(tl), [])
  +s = Bool.pick(F64, F64.is_lt(rpm, 0.0f64), F64.neg(1.0f64), 1.0f64)
  fan_b2(bl_go(List.length(&2, Ar, xs), xs, s, KG.tl_ts(tl), BS{True{}, "", []}), tl, id, rpm, rho)

def fan_s(+r: M.NR, +id: U64, +rpm: F64, +rho: F64) -> String:
  fan_bs(KG.traces(M.nr_body(r), []), id, rpm, rho)
