import Base
import ../c01/types.bend as V
import ../c06/iv.bend as I
import ../c06/model.bend as M
import ../c06/sx.bend as S
import ../c14/asm.bend as A4
import ../c11/qinterf.bend as QI
import ../c11/qdist.bend as QD
import ../c07/sol.bend as SO
import ../c12/stepw.bend as SW
import ../k1/sf.bend as KS
import ./mat.bend as KM
import ./thr.bend as KT
import ./kgap.bend as KG
import ../base/par.bend as B

type MS is Data:
  MS{ ok: Bool, txt: String, tot: I.I }

type WA is Data:
  WA{ p: V.Point, d: V.Dir, lo: F64, hi: F64 }

def mx(+m: V.Mat3, +d: V.Dir) -> V.Dir:
  V.M3{+a, +b, +c, +e, +f, +g, +h, +i, +j} = m
  V.Dr{F64.add(F64.add(F64.mul(a, V.dr_x(d)), F64.mul(b, V.dr_y(d))), F64.mul(c, V.dr_z(d))),
    F64.add(F64.add(F64.mul(e, V.dr_x(d)), F64.mul(f, V.dr_y(d))), F64.mul(g, V.dr_z(d))),
    F64.add(F64.add(F64.mul(h, V.dr_x(d)), F64.mul(i, V.dr_y(d))), F64.mul(j, V.dr_z(d)))}

def place_pt(+b: M.Body, +p: V.Point) -> V.Point:
  +pl = M.bd_pl(b)
  +w = mx(M.pl_m(pl), KS.psub(p, KS.pt(0.0f64, 0.0f64, 0.0f64)))
  KS.pt(F64.add(V.dr_x(w), M.pl_tx(pl)), F64.add(V.dr_y(w), M.pl_ty(pl)), F64.add(V.dr_z(w), M.pl_tz(pl)))

def place_dr(+b: M.Body, +d: V.Dir) -> V.Dir:
  mx(M.pl_m(M.bd_pl(b)), d)

def in_find_zz(xs: List<&2, A4.IN>, done: Bool, +acc: Maybe<&2, A4.IN>, +nm: String) -> Maybe<&2, A4.IN>:
  match xs:
    case []: acc
    case +h <> +t:
      match done:
        case True{}: acc
        case False{}:
          +hit = String.eq(A4.in_name(h), nm)
          in_find_zz(t, hit, Bool.pick(Maybe<&2, A4.IN>, hit, Some{h}, acc), nm)

def in_find(xs: List<&2, A4.IN>, +nm: String) -> Maybe<&2, A4.IN>:
  in_find_zz(xs, False{}, None{}, nm)

def in_node(+x: A4.IN) -> U64:
  A4.IN{+i, +r} = x
  A4.inst_node(i)

def mass_one(g: Maybe<&2, M.Grade>, +h: A4.IN, +ok: Bool, +txt: String, +tot: I.I) -> MS:
  match g:
    case None{}: MS{False{}, txt ++ "error invalid-input | asm mass | why: material-not-bound " ++ A4.in_name(h) ++
      " | fix: bind (material NODE GRADE DENSITY CTE) to node " ++ U64.show(in_node(h)) ++ "
", tot}
    case Some{+x}:
      M.Gr{+n, +gr, +rho, +cte, e, nu} = x
      +k = KM.mass_iv(M.ms_vol(M.body_ms(M.nr_body(A4.in_nr(h)))), rho)
      MS{ok, txt ++ A4.in_name(h) ++ " " ++ gr ++ " mass=[" ++ S.f_show(I.i_lo(k)) ++ ", " ++ S.f_show(I.i_hi(k)) ++ "] kg
",
        I.iadd(tot, k)}

def mass_go(xs: List<&2, A4.IN>, +ms: List<&2, M.Grade>, +ns: List<&2, M.Node>, +acc: MS) -> MS:
  match xs:
    case []: acc
    case +h <> +t:
      MS{+ok, +txt, +tot} = acc
      mass_go(t, ms, ns, mass_one(KM.mat_of(ms, ns, in_node(h)), h, ok, txt, tot))

def mass_fmt(+r: MS) -> String:
  MS{+ok, +txt, +tot} = r
  Bool.pick(String, ok, "assembly mass\n" ++ txt ++ "total=[" ++ S.f_show(I.i_lo(tot)) ++ ", " ++ S.f_show(I.i_hi(tot)) ++
    "] kg status=certified", txt)

def mass_rep(+xs: List<&2, A4.IN>, +ms: List<&2, M.Grade>, +ns: List<&2, M.Node>) -> String:
  mass_fmt(mass_go(xs, ms, ns, MS{True{}, "", I.ipt(0.0f64)}))

def th_find_zz(ts: List<&2, M.Thr>, done: Bool, +acc: Maybe<&2, M.Thr>, +n: U64, +nm: String) -> Maybe<&2, M.Thr>:
  match ts:
    case []: acc
    case +h <> +t:
      match done:
        case True{}: acc
        case False{}:
          +hit = Bool.and(U64.is_eq(KT.th_node(h), n), String.eq(KT.th_name(h), nm))
          th_find_zz(t, hit, Bool.pick(Maybe<&2, M.Thr>, hit, Some{h}, acc), n, nm)

def th_find(ts: List<&2, M.Thr>, +n: U64, +nm: String) -> Maybe<&2, M.Thr>:
  th_find_zz(ts, False{}, None{}, n, nm)

def axial_pt(+t: KT.TG, +z: F64) -> V.Point:
  +a = KT.tg_ax(t)
  +o = KT.tg_o(t)
  KS.padd(o, F64.sub(z, KS.dot(KS.psub(o, KS.pt(0.0f64, 0.0f64, 0.0f64)), a)), a)

def wa_of(+b: M.Body, +th: M.Thr) -> WA:
  +t = KT.tg_named(b, KT.th_face(th))
  +z = KT.th_z(th)
  +d = place_dr(b, KT.tg_ax(t))
  +p0 = place_pt(b, axial_pt(t, V.v2_x(z)))
  +p1 = place_pt(b, axial_pt(t, V.v2_y(z)))
  WA{p0, d, KS.dot(KS.psub(p0, KS.pt(0.0f64, 0.0f64, 0.0f64)), d), KS.dot(KS.psub(p1, KS.pt(0.0f64, 0.0f64, 0.0f64)), d)}

def wa_p(+w: WA) -> V.Point:
  WA{+p, +d, +lo, +hi} = w
  p

def wa_d(+w: WA) -> V.Dir:
  WA{+p, +d, +lo, +hi} = w
  d

def wa_rng(+w: WA, +d: V.Dir) -> V.Vec2:
  WA{+p, +dd, +lo, +hi} = w
  +s0 = KS.dot(KS.psub(p, KS.pt(0.0f64, 0.0f64, 0.0f64)), d)
  +s1 = F64.add(s0, F64.mul(F64.sub(hi, lo), KS.dot(dd, d)))
  V.V2{F64.min(s0, s1), F64.max(s0, s1)}

def coaxial(+a: WA, +b: WA) -> Bool:
  +da = wa_d(a)
  +db = wa_d(b)
  +off = KS.psub(wa_p(b), wa_p(a))
  +perp = KS.dadd(off, F64.neg(KS.dot(off, da)), da)
  +tol = F64.mul(1.0e-9f64, F64.add(1.0f64, KS.dlen(KS.psub(wa_p(a), KS.pt(0.0f64, 0.0f64, 0.0f64)))))
  Bool.and(F64.is_le(KS.dlen(KS.cross(da, db)), 1.0e-12f64), F64.is_le(KS.dlen(perp), tol))

def r6(+x: F64) -> F64:
  F64.div(KS.f_round(F64.mul(x, 1000000.0f64)), 1000000.0f64)

def eng_e(+wa: WA, +wb: WA) -> F64:
  +ra = wa_rng(wa, wa_d(wb))
  +rb = wa_rng(wb, wa_d(wb))
  F64.max(0.0f64, F64.sub(F64.min(V.v2_y(ra), V.v2_y(rb)), F64.max(V.v2_x(ra), V.v2_x(rb))))

def eng_w(+wa: WA, +wb: WA) -> F64:
  +ra = wa_rng(wa, wa_d(wb))
  +rb = wa_rng(wb, wa_d(wb))
  F64.mul(1.0e-12f64, F64.add(1.0f64, F64.max(F64.abs(V.v2_y(ra)), F64.abs(V.v2_y(rb)))))

def eng_line(+na: String, +nb: String, +e: F64, +w: F64, +d: F64) -> String:
  "engage " ++ na ++ " " ++ nb ++ " engagement=[" ++ S.f_show(F64.max(0.0f64, F64.sub(e, w))) ++ ", " ++ S.f_show(F64.add(e, w)) ++
    "] ratio=" ++ S.f_show(r6(F64.div(e, d))) ++ " d=" ++ S.f_show(d) ++ " status=certified"

def eng_k(+code: U64, +na: String, +nb: String, +da: String, +db: String, +wa: WA, +wb: WA, +d: F64) -> String:
  match code:
    case 1u64: "error invalid-input | asm engage | why: thread-designation-mismatch: " ++ da ++ " in " ++ db ++ " | fix: mate threads of one designation"
    case 2u64: "error invalid-input | asm engage | why: threads-not-coaxial: " ++ na ++ " " ++ nb ++ " | fix: place the parts on one axis"
    case _: eng_line(na, nb, eng_e(wa, wb), eng_w(wa, wb), d)

def same_desig(+a: KT.DS, +b: KT.DS) -> Bool:
  Bool.and(F64.is_eq(KT.ds_d(a), KT.ds_d(b)), F64.is_eq(KT.ds_p(a), KT.ds_p(b)))

def engage_go(+sa: A4.IN, +ta: M.Thr, +sb: A4.IN, +tb: M.Thr) -> String:
  +wa = wa_of(M.nr_body(A4.in_nr(sa)), ta)
  +wb = wa_of(M.nr_body(A4.in_nr(sb)), tb)
  +da = KT.desig(KT.th_d(ta))
  +db = KT.desig(KT.th_d(tb))
  +code = Bool.pick(U64, Bool.not(same_desig(da, db)), 1u64, Bool.pick(U64, Bool.not(coaxial(wa, wb)), 2u64, 0u64))
  eng_k(code, A4.in_name(sa) ++ "." ++ KT.th_name(ta), A4.in_name(sb) ++ "." ++ KT.th_name(tb), KT.ds_name(da), KT.ds_name(db), wa, wb, KT.ds_d(da))

def eng_th(ta: Maybe<&2, M.Thr>, tb: Maybe<&2, M.Thr>, +a: A4.IN, +b: A4.IN) -> String:
  match ta:
    case None{}: "error invalid-input | asm engage | why: unknown-thread-feature on " ++ A4.in_name(a) ++ " | fix: name a thread bound with (thread ...)"
    case Some{+x}:
      match tb:
        case None{}: "error invalid-input | asm engage | why: unknown-thread-feature on " ++ A4.in_name(b) ++ " | fix: name a thread bound with (thread ...)"
        case Some{+y}: engage_go(a, x, b, y)


def eng_go(ma: Maybe<&2, A4.IN>, mb: Maybe<&2, A4.IN>, +ts: List<&2, M.Thr>, +xs: List<&2, String>) -> String:
  match ma:
    case None{}: "error invalid-input | asm engage | why: unknown-instance " ++ S.arg_at(xs, 1n) ++ " | fix: asm engage INST THREAD INST THREAD (assembly ...)"
    case Some{+a}:
      match mb:
        case None{}: "error invalid-input | asm engage | why: unknown-instance " ++ S.arg_at(xs, 3n) ++ " | fix: asm engage INST THREAD INST THREAD (assembly ...)"
        case Some{+b}: eng_th(th_find(ts, in_node(a), S.arg_at(xs, 2n)), th_find(ts, in_node(b), S.arg_at(xs, 4n)), a, b)

def part_ms(+p: M.Part) -> List<&2, M.Grade>:
  M.Pt{+ps, +ns, +ms, +ts, pts, asms, tgs} = p
  ms

def part_ts(+p: M.Part) -> List<&2, M.Thr>:
  M.Pt{+ps, +ns, +ms, +ts, pts, asms, tgs} = p
  ts

def sel_take_zz(xs: List<&2, String>, done: Bool, +rev: List<&2, String>) -> List<&2, String>:
  match xs:
    case []: List.reverse(&2, String, rev)
    case +h <> +t:
      match done:
        case True{}: List.reverse(&2, String, rev)
        case False{}:
          +stop = U32.is_eq(KT.s_head(h), 40)
          sel_take_zz(t, stop, Bool.pick(List<&2, String>, stop, rev, h <> rev))

def sel_of(xs: List<&2, String>, +i: Nat) -> List<&2, String>:
  match xs:
    case []: []
    case +h <> +t:
      match i:
        case 0n: sel_take_zz(h <> t, False{}, [])
        case 1n+j: sel_of(t, j)

def k2_skip_zz(xs: List<&2, String>, done: Bool, +i: Nat) -> Nat:
  match xs:
    case []: i
    case +h <> +t:
      match done:
        case True{}: i
        case False{}:
          +hit = U32.is_eq(KT.s_head(h), 40)
          k2_skip_zz(t, hit, Bool.pick(Nat, hit, i, Nat.add(i, 1n)))

def k2_skip(xs: List<&2, String>, +i: Nat) -> Nat:
  k2_skip_zz(xs, False{}, i)

def is_some_s(m: Maybe<&2, String>) -> Bool:
  match m:
    case None{}: False{}
    case Some{x}: True{}

def s_last(xs: List<&2, String>, +acc: String) -> String:
  match xs:
    case []: acc
    case +h <> t: s_last(t, h)

def s_init(xs: List<&2, String>) -> List<&2, String>:
  match xs:
    case []: []
    case +h <> t:
      match t:
        case []: []
        case y <> u: h <> s_init(y <> u)

def s_has_paren_zz(xs: List<&2, String>, zz: Bool) -> Bool:
  match xs:
    case []: zz
    case +h <> t:
      match zz:
        case True{}: True{}
        case False{}: s_has_paren_zz(t, U32.is_eq(KT.s_head(h), 40))

def s_has_paren(xs: List<&2, String>) -> Bool:
  s_has_paren_zz(xs, False{})

def all_face_zz(xs: List<&2, String>, zz: Bool) -> Bool:
  match xs:
    case []: zz
    case +h <> t:
      match zz:
        case False{}: False{}
        case True{}: all_face_zz(t, String.starts_with(h, "n"))

def gap_sels_np2(use: Bool, +full: List<&2, String>) -> List<&2, String>:
  match use:
    case True{}: full
    case False{}: []

def gap_sels_np1(hit: Bool, +full: List<&2, String>, +p: M.Part) -> List<&2, String>:
  match hit:
    case True{}: s_init(full)
    case False{}:
      +one = Nat.is_eq(List.length(&2, M.AsmDef, M.pt_asms(p)), 1n)
      +af = all_face_zz(full, True{})
      gap_sels_np2(Bool.and(one, af), full)

def gap_sels_np(xs: List<&2, String>, +p: M.Part) -> List<&2, String>:
  match xs:
    case []: []
    case +h <> +t:
      +full = {h <> t : List<&2, String>}
      +lst = s_last(full, "")
      gap_sels_np1(is_some_s(M.ad_find(M.pt_asms(p), lst)), full, p)

def gap_sels_p(hasp: Bool, +p: M.Part, +xs: List<&2, String>, +tail: List<&2, String>) -> List<&2, String>:
  match hasp:
    case True{}: sel_of(xs, 3n)
    case False{}: gap_sels_np(tail, p)

def gap_sels(+p: M.Part, +xs: List<&2, String>) -> List<&2, String>:
  +tail = A4.sdrop(xs, 3n)
  gap_sels_p(s_has_paren(tail), p, xs, tail)

def gap_toks_np2(use: Bool, +lst: String) -> List<&2, String>:
  match use:
    case True{}: []
    case False{}: [lst]

def gap_toks_np1(hit: Bool, +lst: String, +full: List<&2, String>, +p: M.Part) -> List<&2, String>:
  match hit:
    case True{}: [lst]
    case False{}:
      +one = Nat.is_eq(List.length(&2, M.AsmDef, M.pt_asms(p)), 1n)
      +af = all_face_zz(full, True{})
      gap_toks_np2(Bool.and(one, af), lst)

def gap_toks_np(xs: List<&2, String>, +p: M.Part) -> List<&2, String>:
  match xs:
    case []: []
    case +h <> +t:
      +full = {h <> t : List<&2, String>}
      +lst = s_last(full, "")
      gap_toks_np1(is_some_s(M.ad_find(M.pt_asms(p), lst)), lst, full, p)

def gap_toks_p(hasp: Bool, +p: M.Part, +xs: List<&2, String>, +tail: List<&2, String>) -> List<&2, String>:
  match hasp:
    case True{}: A4.sdrop(xs, k2_skip(xs, 0n))
    case False{}: gap_toks_np(tail, p)

def gap_toks(+p: M.Part, +xs: List<&2, String>) -> List<&2, String>:
  +tail = A4.sdrop(xs, 3n)
  gap_toks_p(s_has_paren(tail), p, xs, tail)

def k2_toks(+code: U64, +p: M.Part, +xs: List<&2, String>) -> List<&2, String>:
  match code:
    case 1u64: A4.sdrop(xs, 1n)
    case 2u64: A4.sdrop(xs, 5n)
    case 3u64: gap_toks(p, xs)
    case 4u64: A4.sdrop(xs, 5n)
    case 8u64: A4.sdrop(xs, 7n)
    case _: A4.sdrop(xs, k2_skip(xs, 0n))

def gap_go(ma: Maybe<&2, A4.IN>, mb: Maybe<&2, A4.IN>, +p: M.Part, +xs: List<&2, String>) -> String:
  match ma:
    case None{}: "error invalid-input | asm gap | why: unknown-instance " ++ S.arg_at(xs, 1n) ++ " | fix: asm gap INST INST [FACE ...] (assembly ...)"
    case Some{+a}:
      match mb:
        case None{}: "error invalid-input | asm gap | why: unknown-instance " ++ S.arg_at(xs, 2n) ++ " | fix: asm gap INST INST [FACE ...] (assembly ...)"
        case Some{+b}: KG.gap_s(A4.in_name(a), A4.in_name(b), KG.traces(M.nr_body(A4.in_nr(a)), []), KG.traces(M.nr_body(A4.in_nr(b)), gap_sels(p, xs)))

def mesh_go(ma: Maybe<&2, A4.IN>, mb: Maybe<&2, A4.IN>, +xs: List<&2, String>) -> String:
  match ma:
    case None{}: "error invalid-input | asm mesh | why: unknown-instance " ++ S.arg_at(xs, 1n) ++ " | fix: asm mesh INST TEETH INST TEETH (assembly ...)"
    case Some{+a}:
      match mb:
        case None{}: "error invalid-input | asm mesh | why: unknown-instance " ++ S.arg_at(xs, 3n) ++ " | fix: asm mesh INST TEETH INST TEETH (assembly ...)"
        case Some{+b}:
          +ba = M.nr_body(A4.in_nr(a))
          +bb = M.nr_body(A4.in_nr(b))
          KG.mesh_s(A4.in_name(a), A4.in_name(b), KG.traces(ba, []), KG.traces(bb, []), KT.f_of(S.arg_at(xs, 2n)), KT.f_of(S.arg_at(xs, 4n)),
            place_pt(ba, KS.pt(0.0f64, 0.0f64, 0.0f64)), place_pt(bb, KS.pt(0.0f64, 0.0f64, 0.0f64)))

def swing_go(ma: Maybe<&2, A4.IN>, mb: Maybe<&2, A4.IN>, +xs: List<&2, String>) -> String:
  match ma:
    case None{}: "error invalid-input | asm swing | why: unknown-instance " ++ S.arg_at(xs, 1n) ++ " | fix: asm swing MOVING FIXED PX PY DEG0 DEG1 (assembly ...)"
    case Some{+a}:
      match mb:
        case None{}: "error invalid-input | asm swing | why: unknown-instance " ++ S.arg_at(xs, 2n) ++ " | fix: asm swing MOVING FIXED PX PY DEG0 DEG1 (assembly ...)"
        case Some{+b}:
          KG.swing_s(A4.in_name(a), A4.in_name(b), M.nr_body(A4.in_nr(a)), M.nr_body(A4.in_nr(b)),
            KT.f_of(S.arg_at(xs, 3n)), KT.f_of(S.arg_at(xs, 4n)), KT.f_of(S.arg_at(xs, 5n)), KT.f_of(S.arg_at(xs, 6n)))

def k2_solved(+code: U64, +p: M.Part, +a: A4.Asm, +ins: List<&2, A4.IN>, +xs: List<&2, String>) -> String:
  match code:
    case 1u64: mass_rep(ins, part_ms(p), M.pt_ns(p))
    case 2u64: eng_go(in_find(ins, S.arg_at(xs, 1n)), in_find(ins, S.arg_at(xs, 3n)), part_ts(p), xs)
    case 3u64: gap_go(in_find(ins, S.arg_at(xs, 1n)), in_find(ins, S.arg_at(xs, 2n)), p, xs)
    case 4u64: mesh_go(in_find(ins, S.arg_at(xs, 1n)), in_find(ins, S.arg_at(xs, 3n)), xs)
    case 8u64: swing_go(in_find(ins, S.arg_at(xs, 1n)), in_find(ins, S.arg_at(xs, 2n)), xs)
    case _: "error invalid-input | asm | why: unknown verb"

def k2_sol(+code: U64, +p: M.Part, +a: A4.Asm, +s: A4.AS, +cs: List<&2, M.CE>, +xs: List<&2, String>) -> String:
  match s:
    case A4.AS_conf{+ids, +res}: A4.conf_rep(a, ids, res)
    case A4.AS_ok{+sx, +dof, +red, +res}: k2_solved(code, p, a, A4.place_all(A4.asm_insts(a), sx, cs, 0n), xs)

def k2_ar_err(ok: Bool, +e: String, +code: U64, +p: M.Part, +a: A4.Asm, +cs: List<&2, M.CE>, +xs: List<&2, String>) -> String:
  match ok:
    case True{}: k2_sol(code, p, a, A4.asm_solve(a, cs), cs, xs)
    case False{}: e

def k2_ar(+code: U64, +p: M.Part, +ar: A4.AR, +xs: List<&2, String>, +old: List<&2, M.CE>) -> String:
  match ar:
    case A4.AR_err{+why, +fix}: "error invalid-input | asm | why: " ++ why ++ " | fix: " ++ fix
    case A4.AR_ok{+a}:
      +cs = M.ev_for(p, A4.inst_ids(A4.asm_insts(a)), old)
      +e = A4.nodes_err(A4.asm_insts(a), A4.asm_mates(a), cs)
      k2_ar_err(String.eq(e, ""), e, code, p, a, cs, xs)

def k2_code(+v: String) -> U64:
  Bool.pick(U64, String.eq(v, "mass"), 1u64, Bool.pick(U64, String.eq(v, "engage"), 2u64,
    Bool.pick(U64, String.eq(v, "gap"), 3u64, Bool.pick(U64, String.eq(v, "mesh"), 4u64,
      Bool.pick(U64, String.eq(v, "interf"), 6u64, Bool.pick(U64, String.eq(v, "clear"), 7u64, Bool.pick(U64, String.eq(v, "swing"), 8u64, 0u64)))))))

type PD is Data:
  PD{ name: String, a: String, fa: String, b: String, fb: String }

def pd_name(+d: PD) -> String:
  PD{+n, +a, +fa, +b, +fb} = d
  n

def pd_hit(+d: PD, +x: String, +y: String) -> Bool:
  PD{+n, +a, +fa, +b, +fb} = d
  Bool.or(Bool.and(String.eq(a, x), String.eq(b, y)), Bool.and(String.eq(a, y), String.eq(b, x)))

def pd_none() -> PD:
  PD{"", "", "", "", ""}

def pd_find_zz(ds: List<&2, PD>, done: Bool, +acc: PD, +x: String, +y: String) -> PD:
  match ds:
    case []: acc
    case +h <> +t:
      match done:
        case True{}: acc
        case False{}:
          +hit = pd_hit(h, x, y)
          pd_find_zz(t, hit, Bool.pick(PD, hit, h, acc), x, y)

def pd_find(ds: List<&2, PD>, +x: String, +y: String) -> PD:
  pd_find_zz(ds, False{}, pd_none(), x, y)

def fwa(+b: M.Body, +t: KT.TG) -> WA:
  +sp = KT.tg_span(t)
  +d = place_dr(b, KT.tg_ax(t))
  +p0 = place_pt(b, axial_pt(t, V.v2_x(sp)))
  +p1 = place_pt(b, axial_pt(t, V.v2_y(sp)))
  WA{p0, d, KS.dot(KS.psub(p0, KS.pt(0.0f64, 0.0f64, 0.0f64)), d), KS.dot(KS.psub(p1, KS.pt(0.0f64, 0.0f64, 0.0f64)), d)}

def tg_at(+b: M.Body, +f: String) -> KT.TG:
  KT.tg_named(b, f)

def inside_f(+fds: List<&2, SO.Fd>, +pl: M.Pl, +p: V.Point) -> Bool:
  U64.is_eq(SO.classify(fds, QI.loc_pt(pl, V.pt_x(p), V.pt_y(p), V.pt_z(p))), 1u64)

def inside(+b: M.Body, +p: V.Point) -> Bool:
  inside_f(SO.fds_of(M.bd_brep(b)), M.bd_pl(b), p)

def perp_of(+d: V.Dir) -> V.Dir:
  +x = KS.dr(1.0f64, 0.0f64, 0.0f64)
  +y = KS.dr(0.0f64, 1.0f64, 0.0f64)
  KS.dunit(KS.cross(d, Bool.pick(V.Dir, F64.is_lt(F64.abs(KS.dot(d, x)), 0.9f64), x, y)))

def inside_both(in_a: Bool, +fdb: List<&2, SO.Fd>, +plb: M.Pl, +p: V.Point) -> Bool:
  match in_a:
    case False{}: False{}
    case True{}: inside_f(fdb, plb, p)

def wit_go_zz(n: Nat, zz: Bool, +fda: List<&2, SO.Fd>, +pla: M.Pl, +fdb: List<&2, SO.Fd>, +plb: M.Pl,
    +c: V.Point, +d: V.Dir, +e: V.Dir, +r: F64, +k: F64) -> Bool:
  match n:
    case 0n: zz
    case 1n+m:
      match zz:
        case True{}: True{}
        case False{}:
          +th = F64.mul(k, F64.div(KS.two_pi(), 8.0f64))
          +dir = KS.dadd(KS.dscale(KS.fcos(th), e), KS.fsin(th), KS.cross(d, e))
          +p = KS.padd(c, r, dir)
          wit_go_zz(m, inside_both(inside_f(fda, pla, p), fdb, plb, p), fda, pla, fdb, plb, c, d, e, r, F64.add(k, 1.0f64))

def wit_go(n: Nat, +ba: M.Body, +bb: M.Body, +c: V.Point, +d: V.Dir, +e: V.Dir, +r: F64, +k: F64) -> Bool:
  wit_go_zz(n, False{}, SO.fds_of(M.bd_brep(ba)), M.bd_pl(ba), SO.fds_of(M.bd_brep(bb)), M.bd_pl(bb), c, d, e, r, k)

def press_wit_go(ok: Bool, +ba: M.Body, +bb: M.Body, +c: V.Point, +d: V.Dir, +rh: F64, +rs: F64) -> F64:
  match ok:
    case False{}: F64.neg(1.0f64)
    case True{}: Bool.pick(F64, wit_go(8n, ba, bb, c, d, perp_of(d), F64.mul(0.5f64, F64.add(rh, rs)), 0.0f64), F64.sub(rs, rh), F64.neg(1.0f64))

def press_wit(+ba: M.Body, +ta: KT.TG, +bb: M.Body, +tb: KT.TG) -> F64:
  +wa = fwa(ba, ta)
  +wb = fwa(bb, tb)
  +d = wa_d(wb)
  +ra = wa_rng(wa, d)
  +rb = wa_rng(wb, d)
  +zlo = F64.max(V.v2_x(ra), V.v2_x(rb))
  +zhi = F64.min(V.v2_y(ra), V.v2_y(rb))
  +rh = Bool.pick(F64, KT.tg_inner(ta), KT.tg_r(ta), KT.tg_r(tb))
  +rs = Bool.pick(F64, KT.tg_inner(ta), KT.tg_r(tb), KT.tg_r(ta))
  +o = wa_p(wb)
  +c = KS.padd(o, F64.sub(F64.mul(0.5f64, F64.add(zlo, zhi)), KS.dot(KS.psub(o, KS.pt(0.0f64, 0.0f64, 0.0f64)), d)), d)
  +ok = Bool.and(Bool.and(coaxial(wa, wb), Bool.xor(KT.tg_inner(ta), KT.tg_inner(tb))),
    Bool.and(F64.is_lt(zlo, zhi), F64.is_lt(rh, rs)))
  press_wit_go(ok, ba, bb, c, d, rh, rs)

def is_press(+x: S.Sx) -> Bool:
  String.eq(S.sx_s(S.sx_nth(S.sx_xs(x), 0n)), "press")

def pd_of(+x: S.Sx) -> PD:
  +xs = S.sx_xs(x)
  +six = Nat.is_eq(List.length(&2, S.Sx, xs), 6n)
  PD{S.sx_s(S.sx_nth(xs, 1n)), S.sx_s(S.sx_nth(xs, 2n)), Bool.pick(String, six, S.sx_s(S.sx_nth(xs, 3n)), ""),
    S.sx_s(S.sx_nth(xs, Bool.pick(Nat, six, 4n, 3n))), Bool.pick(String, six, S.sx_s(S.sx_nth(xs, 5n)), "")}

def presses(xs: List<&2, S.Sx>) -> List<&2, PD>:
  match xs:
    case []: []
    case +h <> +t:
      +r = presses(t)
      Bool.pick(List<&2, PD>, is_press(h), pd_of(h) <> r, r)

def s_pre_zz(a: String, b: String, zz: Bool) -> Bool:
  match a b:
    case SNil{} SNil{}: zz
    case SNil{} SCon{bh, bt}: False{}
    case SCon{ah, at} SNil{}: zz
    case SCon{ah, at} SCon{bh, bt}:
      match zz:
        case False{}: False{}
        case True{}: s_pre_zz(at, bt, U32.is_eq(S.chr_code(ah), S.chr_code(bh)))

def s_pre(a: String, b: String) -> Bool:
  s_pre_zz(a, b, True{})

def s_has_zz(a: String, zz: Bool, +b: String) -> Bool:
  match a:
    case SNil{}: zz
    case SCon{+h, +t}:
      match zz:
        case True{}: True{}
        case False{}: s_has_zz(t, s_pre(SCon{h, t}, b), b)

def s_has(a: String, +b: String) -> Bool:
  s_has_zz(a, False{}, b)

def press_bad(+v: String, +nm: String, +x: String, +y: String) -> String:
  "error invalid-input | " ++ v ++ " | why: declared-press-not-interfering " ++ nm ++ " between " ++ x ++ " and " ++ y ++
    " | fix: name the hole and shaft faces (press NAME A AFACE B BFACE) and check the fit classes and the placements
"

def wit_s(+v: String, +w: F64, +nm: String, +x: String, +y: String) -> String:
  Bool.pick(String, F64.is_lt(0.0f64, w), "relation interference status=certified witness=press radial=" ++ S.f_show(w) ++
    "
declared press-fit " ++ nm ++ " status=declared
", press_bad(v, nm, x, y))

def press_wit_of(+d: PD, +x: A4.IN, +y: A4.IN) -> F64:
  PD{+n, +a, +fa, +b, +fb} = d
  +xa = String.eq(a, A4.in_name(x))
  +bx = M.nr_body(A4.in_nr(x))
  +by = M.nr_body(A4.in_nr(y))
  +fx = Bool.pick(String, xa, fa, fb)
  +fy = Bool.pick(String, xa, fb, fa)
  press_wit(bx, tg_at(bx, fx), by, tg_at(by, fy))

def press_unc(+faces: Bool, +d: PD, +x: A4.IN, +y: A4.IN) -> String:
  match faces:
    case False{}: press_bad("asm interf", pd_name(d), A4.in_name(x), A4.in_name(y))
    case True{}: wit_s("asm interf", press_wit_of(d, x, y), pd_name(d), A4.in_name(x), A4.in_name(y))

def pd_faces(+d: PD) -> Bool:
  PD{+n, +a, +fa, +b, +fb} = d
  Bool.and(Bool.not(String.eq(fa, "")), Bool.not(String.eq(fb, "")))

def press_cert_w(faces: Bool, +d: PD, +x: A4.IN, +y: A4.IN) -> String:
  match faces:
    case True{}: "witness=press radial=" ++ S.f_show(press_wit_of(d, x, y)) ++ "\n"
    case False{}: ""

def press_cert(+faces: Bool, +d: PD, +x: A4.IN, +y: A4.IN) -> String:
  press_cert_w(faces, d, x, y) ++
    "declared press-fit " ++ pd_name(d) ++ " status=declared\n"

def press_go(+code: U64, +d: PD, +rel: String, +x: A4.IN, +y: A4.IN) -> String:
  match code:
    case 0u64: rel ++ "
"
    case 1u64: rel ++ "
" ++ press_cert(pd_faces(d), d, x, y)
    case 2u64: rel ++ "
" ++ press_bad("asm interf", pd_name(d), A4.in_name(x), A4.in_name(y))
    case _: press_unc(pd_faces(d), d, x, y)

def snap9(+x: F64) -> F64:
  F64.div(KS.f_round(F64.mul(x, 1.0e9f64)), 1.0e9f64)

def snap_pl(+p: M.Pl) -> M.Pl:
  M.Pl{+m, +tx, +ty, +tz, +mi, ti} = p
  +x = snap9(tx)
  +y = snap9(ty)
  +z = snap9(tz)
  M.Pl{m, x, y, z, mi, [I.ipt(x), I.ipt(y), I.ipt(z)]}

def snap_nr(r: M.NR) -> M.NR:
  match r:
    case M.NR_err{+k, +d}: M.NR_err{k, d}
    case M.NR_ok{+b, +fx}: M.NR_ok{M.Bd{M.bd_cells(b), M.bd_brep(b), M.bd_fns(b), snap_pl(M.bd_pl(b)), M.bd_rv(b), M.bd_xb(b)}, fx}

def snap_ins(ins: List<&2, A4.IN>) -> List<&2, A4.IN>:
  match ins:
    case []: []
    case h <> t:
      A4.IN{+i, r} = h
      A4.IN{i, snap_nr(r)} <> snap_ins(t)

def pair_s(+d: PD, +rel: String, +x: A4.IN, +y: A4.IN) -> String:
  +code = Bool.pick(U64, String.eq(pd_name(d), ""), 0u64, Bool.pick(U64, s_has(rel, "relation interference"), 1u64,
    Bool.pick(U64, s_has(rel, "relation uncertain"), 3u64, 2u64)))
  press_go(code, d, rel, x, y)

type PP is Data:
  PP{ x: A4.IN, y: A4.IN }

def pp_in(+x: A4.IN, ys: List<&2, A4.IN>, +acc: List<&2, PP>) -> List<&2, PP>:
  match ys:
    case []: acc
    case +y <> +t: pp_in(x, t, PP{x, y} <> acc)

def pps(xs: List<&2, A4.IN>) -> List<&2, PP>:
  match xs:
    case []: []
    case +x <> +t: List.append(&2, PP, List.reverse(&2, PP, pp_in(x, t, [])), pps(t))

type PX is Data:
  PX{ ds: List<&2, PD>, cl: Bool }

def press_decl(faces: Bool, +d: PD, +x: A4.IN, +y: A4.IN) -> String:
  match faces:
    case True{}: wit_s("asm clear", press_wit_of(d, x, y), pd_name(d), A4.in_name(x), A4.in_name(y))
    case False{}: "declared press-fit " ++ pd_name(d) ++ " status=declared\n"

def clear_pair(pr: Bool, +d: PD, +x: A4.IN, +y: A4.IN) -> String:
  match pr:
    case True{}: press_decl(pd_faces(d), d, x, y)
    case False{}: QD.clear_s(A4.in_nr(x), A4.in_nr(y)) ++ "\n"

def pp_k(cl: Bool, +d: PD, +x: A4.IN, +y: A4.IN) -> String:
  match cl:
    case True{}: clear_pair(Bool.not(String.eq(pd_name(d), "")), d, x, y)
    case False{}: pair_s(d, KG.rel_fast(A4.in_nr(x), A4.in_nr(y)), x, y)

def px_cl(+c: PX) -> Bool:
  PX{+ds, +cl} = c
  cl

def pp_s(+c: PX, +q: PP) -> String:
  PX{+ds, +cl} = c
  PP{+x, +y} = q
  "pair " ++ A4.in_name(x) ++ " " ++ A4.in_name(y) ++ "\n" ++ pp_k(cl, pd_find(ds, A4.in_name(x), A4.in_name(y)), x, y)

def pp_f(c: PX, q: PP) -> String:
  pp_s(c, q)

def cat_s(xs: List<&2, String>) -> String:
  match xs:
    case []: ""
    case +x <> +t: x ++ cat_s(t)

def ip_go(+xs: List<&2, A4.IN>, +c: PX) -> String:
  cat_s(B.pmap_g(~PP, ~PX, ~String, ~pp_f, 1, c, pps(xs)))

def is_some_in(m: Maybe<&2, A4.IN>) -> Bool:
  match m:
    case None{}: False{}
    case Some{x}: True{}

def pd_both_in(ok_a: Bool, +ins: List<&2, A4.IN>, +b: String) -> Bool:
  match ok_a:
    case False{}: False{}
    case True{}: is_some_in(in_find(ins, b))

def pd_known_err(bad: Bool, +n: String, +acc: String) -> String:
  match bad:
    case False{}: acc
    case True{}: "error invalid-input | asm interf | why: press-names-unknown-instance " ++ n ++
      " | fix: write (press NAME A AFACE B BFACE) with two instance names\n"

def pd_known_zz(ds: List<&2, PD>, done: Bool, +acc: String, +ins: List<&2, A4.IN>) -> String:
  match ds:
    case []: acc
    case PD{+n, +a, +fa, +b, +fb} <> +t:
      match done:
        case True{}: acc
        case False{}:
          +bad = Bool.not(pd_both_in(is_some_in(in_find(ins, a)), ins, b))
          pd_known_zz(t, bad, pd_known_err(bad, n, acc), ins)

def pd_known(ds: List<&2, PD>, +ins: List<&2, A4.IN>) -> String:
  pd_known_zz(ds, False{}, "", ins)

def ip_rep_go(ok: Bool, +e: String, +ins: List<&2, A4.IN>, +c: PX) -> String:
  match ok:
    case True{}: "assembly pairs ninst " ++ Nat.show(List.length(&2, A4.IN, ins)) ++ "\n" ++ ip_go(ins, c)
    case False{}: e

def ip_rep(+ins: List<&2, A4.IN>, +c: PX) -> String:
  PX{+ds, +cl} = c
  +e = pd_known(ds, ins)
  ip_rep_go(String.eq(e, ""), e, ins, PX{ds, cl})

def ip_place(cl: Bool, +ins: List<&2, A4.IN>) -> List<&2, A4.IN>:
  match cl:
    case True{}: ins
    case False{}: snap_ins(ins)

def ip_sol(+s: A4.AS, +a: A4.Asm, +cs: List<&2, M.CE>, +c: PX) -> String:
  match s:
    case A4.AS_conf{+ids, +res}: A4.conf_rep(a, ids, res)
    case A4.AS_ok{+sx, +dof, +red, +res}: ip_rep(ip_place(px_cl(c), A4.place_all(A4.asm_insts(a), sx, cs, 0n)), c)

def ip_ok(+ok: Bool, +e: String, +a: A4.Asm, +cs: List<&2, M.CE>, +c: PX) -> String:
  match ok:
    case False{}: e
    case True{}: ip_sol(A4.asm_solve(a, cs), a, cs, c)

def ip_ar(+p: M.Part, +ar: A4.AR, +c: PX, +old: List<&2, M.CE>) -> String:
  match ar:
    case A4.AR_err{+why, +fix}: "error invalid-input | asm | why: " ++ why ++ " | fix: " ++ fix
    case A4.AR_ok{+a}:
      +cs = M.ev_for(p, A4.inst_ids(A4.asm_insts(a)), old)
      +e = A4.nodes_err(A4.asm_insts(a), A4.asm_mates(a), cs)
      ip_ok(String.eq(e, ""), e, a, cs, c)

def top_items(+r: S.PS) -> List<&2, S.Sx>:
  S.PS{+ok, +xs} = r
  S.sx_xs(S.sx_nth(xs, 0n))

def k2_interf_at(+p: M.Part, r: A4.AT, +cl: Bool, +old: List<&2, M.CE>) -> String:
  match r:
    case A4.AT_err{+why, +fix}: "error invalid-input | asm | why: " ++ why ++ " | fix: " ++ fix
    case A4.AT_ok{+txt}: ip_ar(p, A4.asm_parse_p(M.pt_pts(p), txt), PX{presses(top_items(S.parse(txt))), cl}, old)

def k2_interf(+p: M.Part, +xs: List<&2, String>, +cl: Bool, +old: List<&2, M.CE>) -> String:
  k2_interf_at(p, A4.asm_resolve_toks(p, A4.sdrop(xs, 1n)), cl, old)

def k2_pick(+i: Bool, +code: U64, +p: M.Part, +xs: List<&2, String>, +old: List<&2, M.CE>) -> String:
  match i:
    case True{}: k2_interf(p, xs, U64.is_eq(code, 7u64), old)
    case False{}: k2_ar(code, p, A4.asm_parse_for(p, k2_toks(code, p, xs)), xs, old)

def k2_asm(+p: M.Part, +xs: List<&2, String>, +old: List<&2, M.CE>) -> String:
  +code = k2_code(S.arg_at(xs, 0n))
  k2_pick(Bool.or(U64.is_eq(code, 6u64), U64.is_eq(code, 7u64)), code, p, xs, old)

type AW is Data:
  AW{ ws: SW.WS, names: String }

def aw_err(+why: String) -> AW:
  AW{SW.WS{False{}, "", why, 0n, 0n}, ""}

def step_ins(ins: List<&2, A4.IN>, +acc: SW.ER2) -> SW.ER2:
  match ins:
    case []: acc
    case +h <> +t:
      +b = M.nr_body(A4.in_nr(h))
      +st = SW.sw_stage(M.bd_brep(b), snap_pl(M.bd_pl(b)), SW.er2_n(acc))
      +r = SW.er2_cat_s(acc, st)
      step_ins(t, SW.sw_sid_cat(SW.er2_ok_of(r), r, acc, st))

def in_names(ins: List<&2, A4.IN>, +acc: String) -> String:
  match ins:
    case []: acc
    case +h <> +t: in_names(t, Bool.pick(String, String.eq(acc, ""), A4.in_name(h), acc ++ "," ++ A4.in_name(h)))

def step_placed(+ins: List<&2, A4.IN>) -> AW:
  +r = step_ins(ins, SW.ER2{True{}, "", "", 1n, []})
  AW{SW.sw_wrap42(r, List.length(&2, A4.IN, ins), "", 0n), in_names(ins, "")}

def step_sol(+s: A4.AS, +a: A4.Asm, +cs: List<&2, M.CE>) -> AW:
  match s:
    case A4.AS_conf{+ids, +res}: aw_err("assembly-conflict: mates cannot all hold")
    case A4.AS_ok{+sx, +dof, +red, +res}: step_placed(A4.place_all(A4.asm_insts(a), sx, cs, 0n))

def step_ok(+ok: Bool, +e: String, +a: A4.Asm, +cs: List<&2, M.CE>) -> AW:
  match ok:
    case False{}: aw_err(e)
    case True{}: step_sol(A4.asm_solve(a, cs), a, cs)

def step_ar(+p: M.Part, +ar: A4.AR, +old: List<&2, M.CE>) -> AW:
  match ar:
    case A4.AR_err{+why, +fix}: aw_err(why)
    case A4.AR_ok{+a}:
      +cs = M.ev_for(p, A4.inst_ids(A4.asm_insts(a)), old)
      +e = A4.nodes_err(A4.asm_insts(a), A4.asm_mates(a), cs)
      step_ok(String.eq(e, ""), e, a, cs)

def k2_step(+p: M.Part, +xs: List<&2, String>, +old: List<&2, M.CE>) -> AW:
  step_ar(p, A4.asm_parse_for(p, A4.sdrop(xs, 2n)), old)
