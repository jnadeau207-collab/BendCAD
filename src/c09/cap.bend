import Base
import ../c01/types.bend as V
import ../c03/types.bend as G
import ../c04/types.bend as Ty
import ../base/par.bend as B
import ../c06/build.bend as BD
import ../k1/sf.bend as KS
import ../c12/heal.bend as HL
import ./edge.bend as ED
import ./rim.bend as RM

type Way is Data:
  Way{ ok: Bool, cur: List<&2, HL.Lk>, out: List<&2, List<&2, HL.Lk>>, rest: List<&2, HL.Lk> }

type Take is Data:
  Take{ hit: Bool, l: HL.Lk, rest: List<&2, HL.Lk> }

type Jn is Data:
  Jn{ hit: Bool, b: HL.Bod, fns: List<&2, BD.Fn>, fi: Nat }

def lk_flat(ls: List<&2, List<&2, HL.Lk>>) -> List<&2, HL.Lk>:
  match ls:
    case []: []
    case +h <> +t: List.append(&2, HL.Lk, h, lk_flat(t))

def both(ls: List<&2, HL.Lk>, +other: List<&2, HL.Lk>) -> List<&2, Nat>:
  match ls:
    case []: []
    case +h <> +t:
      List.append(&2, Nat, Bool.pick(List<&2, Nat>, Nat.is_eq(HL.times(other, HL.lk_e(h), 0n), 0n), [], [HL.lk_e(h)]), both(t, other))

def but(ls: List<&2, HL.Lk>, +off: List<&2, Nat>) -> List<&2, HL.Lk>:
  match ls:
    case []: []
    case +h <> +t: List.append(&2, HL.Lk, Bool.pick(List<&2, HL.Lk>, HL.has(off, HL.lk_e(h), False{}), [], [h]), but(t, off))

def take(ls: List<&2, HL.Lk>, +te: B.Tb<&2, Ty.Edge>, +v: Nat, +pre: List<&2, HL.Lk>) -> Take:
  match ls:
    case []: Take{False{}, HL.lk0(), pre}
    case +h <> +t: Bool.pick(Take, Nat.is_eq(HL.tail(te, h), v), Take{True{}, h, List.append(&2, HL.Lk, pre, t)}, take(t, te, v, h <> pre))

def one(ls: List<&2, HL.Lk>) -> HL.Lk:
  match ls:
    case []: HL.lk0()
    case +h <> t: h

def rear(ls: List<&2, HL.Lk>, +l: HL.Lk) -> HL.Lk:
  match ls:
    case []: l
    case +h <> +t: rear(t, h)

def none(ls: List<&2, HL.Lk>) -> Bool:
  match ls:
    case []: True{}
    case _ <> _: False{}

def grown(t: Take, +cur: List<&2, HL.Lk>, +out: List<&2, List<&2, HL.Lk>>) -> Way:
  Take{+hit, +l, +rest} = t
  Way{hit, l <> cur, out, rest}

def started(rest: List<&2, HL.Lk>, +out: List<&2, List<&2, HL.Lk>>) -> Way:
  match rest:
    case []: Way{True{}, [], out, []}
    case +h <> +t: Way{True{}, [h], out, t}

def stepped(shut: Bool, +te: B.Tb<&2, Ty.Edge>, +cur: List<&2, HL.Lk>, +out: List<&2, List<&2, HL.Lk>>, +rest: List<&2, HL.Lk>) -> Way:
  match shut:
    case True{}: started(rest, List.reverse(&2, HL.Lk, cur) <> out)
    case False{}: grown(take(rest, te, HL.head(te, one(cur)), []), cur, out)

def chain(n: Nat, w: Way, +te: B.Tb<&2, Ty.Edge>) -> Way:
  match n:
    case 0n: w
    case 1n+(+m):
      Way{+ok, +cur, +out, +rest} = w
      +idle = Bool.or(Bool.not(ok), none(cur))
      chain(m, Bool.pick(Way, idle, Way{ok, cur, out, rest}, stepped(Nat.is_eq(HL.head(te, one(cur)), HL.tail(te, rear(cur, HL.lk0()))), te, cur, out, rest)), te)

def far_p(+k: Ty.EdgeKind, +u: V.Dir, +m: F64) -> F64:
  F64.max(m, F64.max(ED.ddot(ED.vsub(HL.at_f(k, 0.0f64), V.Pt{0.0f64, 0.0f64, 0.0f64}), u),
    F64.max(ED.ddot(ED.vsub(HL.at_f(k, 0.25f64), V.Pt{0.0f64, 0.0f64, 0.0f64}), u),
      F64.max(ED.ddot(ED.vsub(HL.at_f(k, 0.5f64), V.Pt{0.0f64, 0.0f64, 0.0f64}), u), ED.ddot(ED.vsub(HL.at_f(k, 0.75f64), V.Pt{0.0f64, 0.0f64, 0.0f64}), u)))))

def far_l(ls: List<&2, HL.Lk>, +te: B.Tb<&2, Ty.Edge>, +u: V.Dir, +m: F64) -> F64:
  match ls:
    case []: m
    case +h <> +t: far_l(t, te, u, far_p(Ty.ed_kind(HL.edge_of(te, h)), u, m))

def lead(ls: List<&2, List<&2, HL.Lk>>, +te: B.Tb<&2, Ty.Edge>, +u: V.Dir, +top: List<&2, HL.Lk>, +m: F64, +rest: List<&2, List<&2, HL.Lk>>) -> List<&2, List<&2, HL.Lk>>:
  match ls:
    case []: top <> rest
    case +h <> +t:
      +d = far_l(h, te, u, F64.neg(1.0e300f64))
      +on = F64.is_lt(m, d)
      +was = Bool.pick(List<&2, HL.Lk>, on, top, h)
      lead(t, te, u, Bool.pick(List<&2, HL.Lk>, on, h, top), F64.max(m, d), Bool.pick(List<&2, List<&2, HL.Lk>>, none(was), rest, was <> rest))

def out_n(+f: HL.Fx) -> V.Dir:
  ED.dsc(RM.sg(HL.fx_same(f)), KS.sf_a(KS.sf_of(HL.fx_s(f))))

def flat(+f: HL.Fx) -> Bool:
  U64.is_eq(KS.sf_kind(KS.sf_of(HL.fx_s(f))), KS.k_plane())

def level(+a: HL.Fx, +c: HL.Fx) -> Bool:
  +n = out_n(a)
  +o = KS.sf_o(KS.sf_of(HL.fx_s(a)))
  +d = ED.ddot(ED.vsub(KS.sf_o(KS.sf_of(HL.fx_s(c))), o), n)
  Bool.and(Bool.and(flat(a), flat(c)), Bool.and(Nat.is_eq(HL.fx_sh(a), HL.fx_sh(c)),
    Bool.and(F64.is_le(ED.dlen(ED.vsub(ED.pmove(o, 1.0f64, n), ED.pmove(o, 1.0f64, out_n(c)))), 1.0e-12f64), F64.is_le(F64.abs(d), F64.mul(1.0e-12f64, HL.reach(o))))))

def but_f(fs: List<&2, HL.Fx>, +i: Nat, +fi: Nat, +j: Nat, +f: HL.Fx) -> List<&2, HL.Fx>:
  match fs:
    case []: []
    case +h <> +t: List.append(&2, HL.Fx, Bool.pick(List<&2, HL.Fx>, Nat.is_eq(i, j), [], [Bool.pick(HL.Fx, Nat.is_eq(i, fi), f, h)]), but_f(t, Nat.add(i, 1n), fi, j, f))

def but_n(fs: List<&2, BD.Fn>, +i: Nat, +j: Nat) -> List<&2, BD.Fn>:
  match fs:
    case []: []
    case +h <> +t: List.append(&2, BD.Fn, Bool.pick(List<&2, BD.Fn>, Nat.is_eq(i, j), [], [h]), but_n(t, Nat.add(i, 1n), j))

def dropped(xs: List<&2, Nat>, +b: HL.Bod) -> HL.Bod:
  match xs:
    case []: b
    case +h <> +t: dropped(t, HL.drop_e(b, h))

def wired(w: Way, +b: HL.Bod, +fns: List<&2, BD.Fn>, +fi: Nat, +j: Nat, +f: HL.Fx, +off: List<&2, Nat>, +te: B.Tb<&2, Ty.Edge>) -> Jn:
  Way{+ok, +cur, +out, +rest} = w
  +g = HL.fx_with(f, lead(out, te, KS.sf_e1(KS.sf_of(HL.fx_s(f))), [], F64.neg(1.0e300f64), []))
  Bool.pick(Jn, Bool.and(ok, Bool.and(none(cur), none(rest))),
    Jn{True{}, HL.with_fs(dropped(off, b), but_f(HL.bod_fs(b), 0n, fi, j, g)), but_n(fns, 0n, j), Bool.pick(Nat, Nat.is_lt(j, fi), Nat.sub(fi, 1n), fi)}, Jn{False{}, b, fns, fi})

def joined(+b: HL.Bod, +fns: List<&2, BD.Fn>, +fi: Nat, +j: Nat, +f: HL.Fx, +c: HL.Fx, +off: List<&2, Nat>) -> Jn:
  +te = HL.tb_e(b)
  +ls = but(List.append(&2, HL.Lk, lk_flat(HL.fx_ls(f)), lk_flat(HL.fx_ls(c))), off)
  wired(chain(Nat.mul(2n, Nat.add(1n, List.length(&2, HL.Lk, ls))), started(ls, []), te), b, fns, fi, j, f, off, te)

def meet(near: Bool, +b: HL.Bod, +fns: List<&2, BD.Fn>, +fi: Nat, +j: Nat, +f: HL.Fx, +c: HL.Fx) -> Jn:
  match near:
    case False{}: Jn{False{}, b, fns, fi}
    case True{}:
      +off = both(lk_flat(HL.fx_ls(f)), lk_flat(HL.fx_ls(c)))
      Bool.pick(Jn, HL.none_n(off), Jn{False{}, b, fns, fi}, joined(b, fns, fi, j, f, c, off))

def jn_hit(j: Jn) -> Bool:
  Jn{+hit, b, fns, fi} = j
  hit

def jn_b(j: Jn) -> HL.Bod:
  Jn{hit, +b, fns, fi} = j
  b

def jn_fns(j: Jn) -> List<&2, BD.Fn>:
  Jn{hit, b, +fns, fi} = j
  fns

def jn_fi(j: Jn) -> Nat:
  Jn{hit, b, fns, +fi} = j
  fi

def tried(+b: HL.Bod, +fns: List<&2, BD.Fn>, +fi: Nat, +j: Nat) -> Jn:
  +f = HL.nth_f(HL.bod_fs(b), fi)
  +c = HL.nth_f(HL.bod_fs(b), j)
  meet(Bool.and(Bool.not(Nat.is_eq(j, fi)), Bool.and(Nat.is_lt(j, List.length(&2, HL.Fx, HL.bod_fs(b))), level(f, c))), b, fns, fi, j, f, c)

def kept(+hit: Bool, +r: Jn) -> Jn:
  Jn{Bool.or(hit, jn_hit(r)), jn_b(r), jn_fns(r), jn_fi(r)}

def sweep(n: Nat, +j: Nat, +s: Jn) -> Jn:
  match n:
    case 0n: s
    case 1n+(+m):
      +r = tried(jn_b(s), jn_fns(s), jn_fi(s), j)
      sweep(m, Bool.pick(Nat, jn_hit(r), 0n, Nat.add(j, 1n)), kept(jn_hit(s), r))

def sealed(j: Jn, +br: Ty.Brep, +fns0: List<&2, BD.Fn>) -> BD.Bt:
  Jn{+hit, +b, +fns, fi} = j
  match hit:
    case False{}: BD.Bt{br, fns0}
    case True{}: BD.Bt{HL.built(b, br), fns}

def flat_i(h: RM.Hit, +br: Ty.Brep) -> Nat:
  RM.Hit{+code, ei, +f1, +f2} = h
  Bool.pick(Nat, ED.efr_ok(ED.fa_out_n(RM.face_at(RM.cx_of(br), f1))), f1, f2)

def hit_ok(h: RM.Hit) -> Bool:
  RM.Hit{+code, ei, f1, f2} = h
  U64.is_eq(code, 0u64)

def whole(ok: Bool, +br: Ty.Brep, +fns: List<&2, BD.Fn>, +fi: Nat) -> BD.Bt:
  match ok:
    case False{}: BD.Bt{br, fns}
    case True{}: sealed(sweep(Nat.mul(3n, List.length(&2, BD.Fn, fns)), 0n, Jn{False{}, HL.bod_of(br), fns, fi}), br, fns)

def cap(+br: Ty.Brep, +fns: List<&2, BD.Fn>, +n1: String, +n2: String) -> BD.Bt:
  +h = RM.hit_of(br, fns, n1, n2)
  whole(hit_ok(h), br, fns, flat_i(h, br))
