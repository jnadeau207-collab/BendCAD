import Base
import ../c00/types.bend as T
import ../base/par.bend as B
import ../base/num.bend as NU
import ../c05/solve.bend as S
import ./xp.bend as X
import ./iv.bend as I
import ./prof.bend as F
import ./spl.bend as SP

type SkPt is Data:
  SkPt{ name: String, x: X.Xp, y: X.Xp, fixed: Bool }

type SkVar is Data:
  SkVar{ name: String, v: X.Xp, fixed: Bool }

type SkCn is Data:
  C_coinc{ p: String, q: String }
  C_horiz{ a: String, b: String }
  C_vert{ a: String, b: String }
  C_dist{ p: String, q: String, d: X.Xp }
  C_hdist{ p: String, q: String, d: X.Xp }
  C_vdist{ p: String, q: String, d: X.Xp }
  C_radius{ r: String, v: X.Xp }
  C_angle{ a: String, b: String, c: String, d: String, deg: X.Xp }
  C_par{ a: String, b: String, c: String, d: String }
  C_perp{ a: String, b: String, c: String, d: String }
  C_tan_lc{ a: String, b: String, o: String, r: String }
  C_tan_cc{ o1: String, r1: String, o2: String, r2: String }
  C_on_circ{ p: String, o: String, r: String }
  C_fix{ p: String, x: X.Xp, y: X.Xp }
  C_fix_x{ p: String, v: X.Xp }
  C_fix_y{ p: String, v: X.Xp }
  C_fix_var{ r: String, v: X.Xp }
  C_on_line{ p: String, a: String, b: String }
  C_midpoint{ m: String, a: String, b: String }
  C_equal{ a: String, b: String, c: String, d: String }
  C_same{ r1: String, r2: String }
  C_sym{ p: String, q: String, a: String, b: String }
  C_bad{ why: String }

type SkSeg is Data:
  SG_line{ to: String }
  SG_arc{ c: String, r: String, rx: X.Xp, use_var: Bool, to: String, ccw: Bool }
  SG_spl{ via: List<&2, String> }

type SkLp is Data:
  SL_path{ start: String, segs: List<&2, SkSeg> }
  SL_circ{ c: String, r: String, rx: X.Xp, use_var: Bool }
  SL_open{ start: String, segs: List<&2, SkSeg> }
  SL_ell{ c: String, a: String, b: String }

type SkRg is Data:
  SRg{ outer: SkLp, holes: List<&2, SkLp> }

type Sk is Data:
  Sk{ pts: List<&2, SkPt>, vars: List<&2, SkVar>, cns: List<&2, SkCn>, rgs: List<&2, SkRg>, full: Bool, err: String }

type SolPt is Data:
  SolPt{ name: String, x: F64, y: F64, fixed: Bool }

type SolVar is Data:
  SolVar{ name: String, v: F64, fixed: Bool }

type SkRes is Data:
  SK_ok{ ps: List<&2, F64>, dof: Nat, red: List<&2, U64>, rgs: List<&2, F.Region>, pts: List<&2, SolPt>, vars: List<&2, SolVar> }
  SK_conflict{ ids: List<&2, U64>, cert: Bool }
  SK_err{ kind: T.FailKind, why: String, fix: String }

type BI is Data:
  BI{ name: String, idx: Nat, is_pt: Bool }

type CB is Data:
  CB_ok{ cs: List<&2, S.Cn> }
  CB_err{ why: String, fix: String }

type MR is Data:
  MR_ok{ rgs: List<&2, F.Region> }
  MR_err{ why: String, fix: String }

type ML is Data:
  ML_ok{ lp: F.Loop }
  ML_err{ why: String, fix: String }

type MLs is Data:
  MLs_ok{ lps: List<&2, F.Loop> }
  MLs_err{ why: String, fix: String }

type MS is Data:
  MS_ok{ segs: List<&2, F.Seg> }
  MS_err{ why: String, fix: String }

type Snap is Data:
  Snap{ ok: Bool, x: F64, y: F64 }

def sk_empty() -> Sk:
  Sk{[], [], [], [], False{}, ""}

def sk_tol() -> T.Tol:
  T.mk_tol(1.0e-10f64, 1.0e-11f64, 1.0e-11f64, 1.0e-9f64, 1.0e-10f64)

def sk_res_ok(r: SkRes) -> Bool:
  match r:
    case SK_ok{ps, dof, red, rgs, pts, vars}: True{}
    case SK_conflict{ids, cert}: False{}
    case SK_err{k, w, f}: False{}

def sk_res_conflict(r: SkRes) -> Bool:
  match r:
    case SK_conflict{ids, cert}: True{}
    case _: False{}

def sk_res_dof(r: SkRes) -> Nat:
  match r:
    case SK_ok{ps, dof, red, rgs, pts, vars}: dof
    case _: 0n

def sk_res_rgs(r: SkRes) -> List<&2, F.Region>:
  match r:
    case SK_ok{ps, dof, red, rgs, pts, vars}: rgs
    case _: []

def sk_gate(full: Bool, +dof: Nat, +r: SkRes) -> SkRes:
  match full:
    case False{}: r
    case True{}:
      match dof:
        case 0n: r
        case 1n+m:
          SK_err{T.F_invalid{}, "sketch-underconstrained: dof=" ++ Nat.show(1n+m),
            "add constraints until dof=0 or remove (fully-constrained)"}

def chars_w(cs: List<&2, Char>, +acc: List<&2, U64>) -> List<&2, U64>:
  match cs:
    case []: acc
    case c <> t: U32.to_u64(Char.to_u32(c)) <> chars_w(t, acc)

def str_w(+s: String, +acc: List<&2, U64>) -> List<&2, U64>:
  U64.from_nat(String.length(s)) <> chars_w(String.to_list(s), acc)

def strs_w(ss: List<&2, String>, +acc: List<&2, U64>) -> List<&2, U64>:
  match ss:
    case []: 848u64 <> acc
    case +s <> t: str_w(s, strs_w(t, acc))

def b_w(b: Bool) -> U64:
  match b:
    case True{}: 1u64
    case False{}: 0u64

def pts_w(ps: List<&2, SkPt>, +e: X.Env, +acc: List<&2, U64>) -> List<&2, U64>:
  match ps:
    case []: 801u64 <> acc
    case SkPt{+nm, x, y, fx} <> t:
      802u64 <> b_w(fx) <> str_w(nm, X.xp_w(x, e, X.xp_w(y, e, pts_w(t, e, acc))))

def vars_w(vs: List<&2, SkVar>, +e: X.Env, +acc: List<&2, U64>) -> List<&2, U64>:
  match vs:
    case []: 803u64 <> acc
    case SkVar{+nm, v, fx} <> t:
      804u64 <> b_w(fx) <> str_w(nm, X.xp_w(v, e, vars_w(t, e, acc)))

def cn_w(c: SkCn, +e: X.Env, +acc: List<&2, U64>) -> List<&2, U64>:
  match c:
    case C_coinc{p, q}: 810u64 <> str_w(p, str_w(q, acc))
    case C_horiz{a, b}: 811u64 <> str_w(a, str_w(b, acc))
    case C_vert{a, b}: 812u64 <> str_w(a, str_w(b, acc))
    case C_dist{p, q, d}: 813u64 <> str_w(p, str_w(q, X.xp_w(d, e, acc)))
    case C_hdist{p, q, d}: 814u64 <> str_w(p, str_w(q, X.xp_w(d, e, acc)))
    case C_vdist{p, q, d}: 815u64 <> str_w(p, str_w(q, X.xp_w(d, e, acc)))
    case C_radius{r, v}: 816u64 <> str_w(r, X.xp_w(v, e, acc))
    case C_angle{a, b, cc, d, deg}: 817u64 <> str_w(a, str_w(b, str_w(cc, str_w(d, X.xp_w(deg, e, acc)))))
    case C_par{a, b, cc, d}: 818u64 <> str_w(a, str_w(b, str_w(cc, str_w(d, acc))))
    case C_perp{a, b, cc, d}: 819u64 <> str_w(a, str_w(b, str_w(cc, str_w(d, acc))))
    case C_tan_lc{a, b, o, r}: 820u64 <> str_w(a, str_w(b, str_w(o, str_w(r, acc))))
    case C_tan_cc{o1, r1, o2, r2}: 821u64 <> str_w(o1, str_w(r1, str_w(o2, str_w(r2, acc))))
    case C_on_circ{p, o, r}: 822u64 <> str_w(p, str_w(o, str_w(r, acc)))
    case C_fix{p, x, y}: 823u64 <> str_w(p, X.xp_w(x, e, X.xp_w(y, e, acc)))
    case C_fix_x{p, v}: 824u64 <> str_w(p, X.xp_w(v, e, acc))
    case C_fix_y{p, v}: 825u64 <> str_w(p, X.xp_w(v, e, acc))
    case C_fix_var{r, v}: 826u64 <> str_w(r, X.xp_w(v, e, acc))
    case C_on_line{p, a, b}: 827u64 <> str_w(p, str_w(a, str_w(b, acc)))
    case C_midpoint{m, a, b}: 828u64 <> str_w(m, str_w(a, str_w(b, acc)))
    case C_equal{a, b, cc, d}: 829u64 <> str_w(a, str_w(b, str_w(cc, str_w(d, acc))))
    case C_same{r1, r2}: 830u64 <> str_w(r1, str_w(r2, acc))
    case C_sym{p, q, a, b}: 831u64 <> str_w(p, str_w(q, str_w(a, str_w(b, acc))))
    case C_bad{w}: 832u64 <> str_w(w, acc)

def cns_w(cs: List<&2, SkCn>, +e: X.Env, +acc: List<&2, U64>) -> List<&2, U64>:
  match cs:
    case []: 805u64 <> acc
    case h <> t: cn_w(h, e, cns_w(t, e, acc))

def skseg_w(s: SkSeg, +e: X.Env, +acc: List<&2, U64>) -> List<&2, U64>:
  match s:
    case SG_line{to}: 840u64 <> str_w(to, acc)
    case SG_arc{c, r, rx, uv, to, ccw}:
      841u64 <> b_w(uv) <> b_w(ccw) <> str_w(c, str_w(r, str_w(to, X.xp_w(rx, e, acc))))
    case SG_spl{via}: 849u64 <> strs_w(via, acc)

def sksegs_w(ss: List<&2, SkSeg>, +e: X.Env, +acc: List<&2, U64>) -> List<&2, U64>:
  match ss:
    case []: 842u64 <> acc
    case h <> t: skseg_w(h, e, sksegs_w(t, e, acc))

def sklp_w(l: SkLp, +e: X.Env, +acc: List<&2, U64>) -> List<&2, U64>:
  match l:
    case SL_path{st, ss}: 843u64 <> str_w(st, sksegs_w(ss, e, acc))
    case SL_open{st, ss}: 845u64 <> str_w(st, sksegs_w(ss, e, acc))
    case SL_circ{c, r, rx, uv}: 844u64 <> b_w(uv) <> str_w(c, str_w(r, X.xp_w(rx, e, acc)))
    case SL_ell{c, a, b}: 850u64 <> str_w(c, str_w(a, str_w(b, acc)))

def sklps_w(ls: List<&2, SkLp>, +e: X.Env, +acc: List<&2, U64>) -> List<&2, U64>:
  match ls:
    case []: 845u64 <> acc
    case h <> t: sklp_w(h, e, sklps_w(t, e, acc))

def skrgs_w(rs: List<&2, SkRg>, +e: X.Env, +acc: List<&2, U64>) -> List<&2, U64>:
  match rs:
    case []: 846u64 <> acc
    case SRg{o, hs} <> t: 847u64 <> sklp_w(o, e, sklps_w(hs, e, skrgs_w(t, e, acc)))

def sk_w(sk: Sk, +e: X.Env, +acc: List<&2, U64>) -> List<&2, U64>:
  Sk{pts, vars, cns, rgs, full, err} = sk
  800u64 <> b_w(full) <> str_w(err, pts_w(pts, e, vars_w(vars, e, cns_w(cns, e, skrgs_w(rgs, e, acc)))))

def pt_miss(ps: List<&2, SkPt>, +e: X.Env) -> U64:
  match ps:
    case []: 0u64
    case SkPt{nm, x, y, fx} <> t: X.miss_pick(X.xp_miss(x, e), X.miss_pick(X.xp_miss(y, e), pt_miss(t, e)))

def var_miss(vs: List<&2, SkVar>, +e: X.Env) -> U64:
  match vs:
    case []: 0u64
    case SkVar{nm, v, fx} <> t: X.miss_pick(X.xp_miss(v, e), var_miss(t, e))

def cn_miss1(c: SkCn, +e: X.Env) -> U64:
  match c:
    case C_dist{p, q, d}: X.xp_miss(d, e)
    case C_hdist{p, q, d}: X.xp_miss(d, e)
    case C_vdist{p, q, d}: X.xp_miss(d, e)
    case C_radius{r, v}: X.xp_miss(v, e)
    case C_angle{a, b, cc, d, deg}: X.xp_miss(deg, e)
    case C_fix{p, x, y}: X.miss_pick(X.xp_miss(x, e), X.xp_miss(y, e))
    case C_fix_x{p, v}: X.xp_miss(v, e)
    case C_fix_y{p, v}: X.xp_miss(v, e)
    case C_fix_var{r, v}: X.xp_miss(v, e)
    case _: 0u64

def cns_miss(cs: List<&2, SkCn>, +e: X.Env) -> U64:
  match cs:
    case []: 0u64
    case h <> t: X.miss_pick(cn_miss1(h, e), cns_miss(t, e))

def seg_miss1(s: SkSeg, +e: X.Env) -> U64:
  match s:
    case SG_line{to}: 0u64
    case SG_spl{via}: 0u64
    case SG_arc{c, r, rx, uv, to, ccw}:
      match uv:
        case True{}: 0u64
        case False{}: X.xp_miss(rx, e)

def segs_miss(ss: List<&2, SkSeg>, +e: X.Env) -> U64:
  match ss:
    case []: 0u64
    case h <> t: X.miss_pick(seg_miss1(h, e), segs_miss(t, e))

def lp_miss1(l: SkLp, +e: X.Env) -> U64:
  match l:
    case SL_path{st, ss}: segs_miss(ss, e)
    case SL_open{st, ss}: segs_miss(ss, e)
    case SL_ell{c, a, b}: 0u64
    case SL_circ{c, r, rx, uv}:
      match uv:
        case True{}: 0u64
        case False{}: X.xp_miss(rx, e)

def lps_miss(ls: List<&2, SkLp>, +e: X.Env) -> U64:
  match ls:
    case []: 0u64
    case h <> t: X.miss_pick(lp_miss1(h, e), lps_miss(t, e))

def rgs_miss(rs: List<&2, SkRg>, +e: X.Env) -> U64:
  match rs:
    case []: 0u64
    case SRg{o, hs} <> t: X.miss_pick(lp_miss1(o, e), X.miss_pick(lps_miss(hs, e), rgs_miss(t, e)))

def sk_miss(+sk: Sk, +e: X.Env) -> U64:
  Sk{pts, vars, cns, rgs, full, err} = sk
  X.miss_pick(pt_miss(pts, e), X.miss_pick(var_miss(vars, e), X.miss_pick(cns_miss(cns, e), rgs_miss(rgs, e))))

def bi_has_zz(bs: List<&2, BI>, zz: Bool, +nm: String) -> Bool:
  match bs:
    case []: zz
    case BI{n, i, ip} <> t:
      match zz:
        case True{}: True{}
        case False{}: bi_has_zz(t, String.eq(n, nm), nm)

def bi_has(bs: List<&2, BI>, +nm: String) -> Bool:
  bi_has_zz(bs, False{}, nm)

def bool_same(a: Bool, b: Bool) -> Bool:
  match a b:
    case True{} True{}: True{}
    case False{} False{}: True{}
    case _ _: False{}

def bi_find_kind(same: Bool, +idx: Nat) -> Maybe<&2, Nat>:
  match same:
    case True{}: Some{idx}
    case False{}: None{}

def bi_find_go(hit: Bool, +ip: Bool, +want_pt: Bool, +idx: Nat, +rest: Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match hit:
    case False{}: rest
    case True{}: bi_find_kind(bool_same(ip, want_pt), idx)

def bi_find(bs: List<&2, BI>, +nm: String, +want_pt: Bool) -> Maybe<&2, Nat>:
  match bs:
    case []: None{}
    case BI{+n, +idx, +ip} <> t:
      bi_find_go(String.eq(n, nm), ip, want_pt, idx, bi_find(t, nm, want_pt))

def dup_err_has(has: Bool, +nm: String) -> String:
  match has:
    case True{}: "sketch-duplicate-name: " ++ nm
    case False{}: ""

def dup_err1(emp: Bool, +has: Bool, +nm: String, +ewhy: String) -> String:
  match emp:
    case True{}: ewhy
    case False{}: dup_err_has(has, nm)

def dup_pt_zz(ps: List<&2, SkPt>, done: Bool, +acc: String, +seen: List<&2, BI>) -> String:
  match ps:
    case []: acc
    case SkPt{+nm, x, y, fx} <> t:
      match done:
        case True{}: acc
        case False{}:
          +err = dup_err1(String.is_empty(nm), bi_has(seen, nm), nm, "empty-point-name")
          dup_pt_zz(t, Bool.not(String.is_empty(err)), err, BI{nm, 0n, True{}} <> seen)

def dup_pt(ps: List<&2, SkPt>, +seen: List<&2, BI>) -> String:
  dup_pt_zz(ps, False{}, "", seen)

def dup_var_zz(vs: List<&2, SkVar>, done: Bool, +acc: String, +seen: List<&2, BI>) -> String:
  match vs:
    case []: acc
    case SkVar{+nm, v, fx} <> t:
      match done:
        case True{}: acc
        case False{}:
          +err = dup_err1(String.is_empty(nm), bi_has(seen, nm), nm, "empty-var-name")
          dup_var_zz(t, Bool.not(String.is_empty(err)), err, BI{nm, 0n, False{}} <> seen)

def dup_var(vs: List<&2, SkVar>, +seen: List<&2, BI>) -> String:
  dup_var_zz(vs, False{}, "", seen)

def build_bi_pts(ps: List<&2, SkPt>, +i: Nat) -> List<&2, BI>:
  match ps:
    case []: []
    case SkPt{nm, x, y, fx} <> t: BI{nm, i, True{}} <> build_bi_pts(t, Nat.add(i, 2n))

def build_bi_vars(vs: List<&2, SkVar>, +i: Nat) -> List<&2, BI>:
  match vs:
    case []: []
    case SkVar{nm, v, fx} <> t: BI{nm, i, False{}} <> build_bi_vars(t, Nat.add(i, 1n))

def build_bi(+pts: List<&2, SkPt>, +vars: List<&2, SkVar>) -> List<&2, BI>:
  +np = Nat.mul(List.length(&2, SkPt, pts), 2n)
  List.append(&2, BI, build_bi_pts(pts, 0n), build_bi_vars(vars, np))

def dup_check_go(emp: Bool, +dp: String, +pts: List<&2, SkPt>, +vars: List<&2, SkVar>) -> String:
  match emp:
    case False{}: dp
    case True{}: dup_var(vars, build_bi_pts(pts, 0n))

def dup_check(+pts: List<&2, SkPt>, +vars: List<&2, SkVar>) -> String:
  +dp = dup_pt(pts, [])
  dup_check_go(String.is_empty(dp), dp, pts, vars)

def pts_vals(ps: List<&2, SkPt>, +e: X.Env) -> List<&2, F64>:
  match ps:
    case []: []
    case SkPt{nm, x, y, fx} <> t: X.xp_ev(x, e) <> X.xp_ev(y, e) <> pts_vals(t, e)

def vars_vals(vs: List<&2, SkVar>, +e: X.Env) -> List<&2, F64>:
  match vs:
    case []: []
    case SkVar{nm, v, fx} <> t: X.xp_ev(v, e) <> vars_vals(t, e)

def pts_free(ps: List<&2, SkPt>) -> List<&2, Bool>:
  match ps:
    case []: []
    case SkPt{nm, x, y, +fx} <> t: Bool.not(fx) <> Bool.not(fx) <> pts_free(t)

def vars_free(vs: List<&2, SkVar>) -> List<&2, Bool>:
  match vs:
    case []: []
    case SkVar{nm, v, +fx} <> t: Bool.not(fx) <> vars_free(t)

def init_ps(+pts: List<&2, SkPt>, +vars: List<&2, SkVar>, +e: X.Env) -> List<&2, F64>:
  List.append(&2, F64, pts_vals(pts, e), vars_vals(vars, e))

def init_free(+pts: List<&2, SkPt>, +vars: List<&2, SkVar>) -> List<&2, Bool>:
  List.append(&2, Bool, pts_free(pts), vars_free(vars))

def mk_pt(+i: Nat) -> S.Pt:
  S.Pt{i, Nat.add(i, 1n)}

def cb_unk(+kind: String, +nm: String) -> CB:
  CB_err{"sketch-unknown-" ++ kind ++ ": " ++ nm, "declare (" ++ kind ++ " " ++ nm ++ " ...) before referencing it"}

def cb_cons(r: CB, +c: S.Cn) -> CB:
  match r:
    case CB_err{w, f}: CB_err{w, f}
    case CB_ok{cs}: CB_ok{c <> cs}

def cb_mk1p(k: U64, +id: U64, +i: Nat, +v1: F64, +v2: F64) -> CB:
  match k:
    case 0u64: CB_ok{[S.K_fix_pt{id, mk_pt(i), v1, v2}]}
    case 1u64: CB_ok{[S.K_fix{id, i, v1}]}
    case _: CB_ok{[S.K_fix{id, Nat.add(i, 1n), v1}]}

def cb_p1_go(m: Maybe<&2, Nat>, +nm: String, +k: U64, +id: U64, +v1: F64, +v2: F64) -> CB:
  match m:
    case None{}: cb_unk("pt", nm)
    case Some{i}: cb_mk1p(k, id, i, v1, v2)

def cb_p1(+bs: List<&2, BI>, +nm: String, +k: U64, +id: U64, +v1: F64, +v2: F64) -> CB:
  cb_p1_go(bi_find(bs, nm, True{}), nm, k, id, v1, v2)

def cb_mk1v(k: U64, +id: U64, +i: Nat, +v: F64) -> CB:
  match k:
    case 0u64: CB_ok{[S.K_radius{id, i, v}]}
    case _: CB_ok{[S.K_fix{id, i, v}]}

def cb_v1_go(m: Maybe<&2, Nat>, +nm: String, +k: U64, +id: U64, +v: F64) -> CB:
  match m:
    case None{}: cb_unk("var", nm)
    case Some{i}: cb_mk1v(k, id, i, v)

def cb_v1(+bs: List<&2, BI>, +nm: String, +k: U64, +id: U64, +v: F64) -> CB:
  cb_v1_go(bi_find(bs, nm, False{}), nm, k, id, v)

def cb_mk2p(k: U64, +id: U64, +i: Nat, +j: Nat, +v: F64) -> CB:
  match k:
    case 0u64: CB_ok{[S.K_coinc{id, mk_pt(i), mk_pt(j)}]}
    case 1u64: CB_ok{[S.K_horiz{id, mk_pt(i), mk_pt(j)}]}
    case 2u64: CB_ok{[S.K_vert{id, mk_pt(i), mk_pt(j)}]}
    case 3u64: CB_ok{[S.K_dist{id, mk_pt(i), mk_pt(j), v}]}
    case 4u64: CB_ok{[S.K_hdist{id, mk_pt(i), mk_pt(j), v}]}
    case _: CB_ok{[S.K_vdist{id, mk_pt(i), mk_pt(j), v}]}

def cb_p2_b(m: Maybe<&2, Nat>, +q: String, +k: U64, +id: U64, +i: Nat, +v: F64) -> CB:
  match m:
    case None{}: cb_unk("pt", q)
    case Some{j}: cb_mk2p(k, id, i, j, v)

def cb_p2_a(m: Maybe<&2, Nat>, +p: String, +q: String, +bs: List<&2, BI>, +k: U64, +id: U64, +v: F64) -> CB:
  match m:
    case None{}: cb_unk("pt", p)
    case Some{i}: cb_p2_b(bi_find(bs, q, True{}), q, k, id, i, v)

def cb_p2(+bs: List<&2, BI>, +p: String, +q: String, +k: U64, +id: U64, +v: F64) -> CB:
  cb_p2_a(bi_find(bs, p, True{}), p, q, bs, k, id, v)

def cb_v2_b(m: Maybe<&2, Nat>, +r2: String, +id: U64, +i1: Nat) -> CB:
  match m:
    case None{}: cb_unk("var", r2)
    case Some{i2}: CB_ok{[S.K_same{id, i1, i2}]}

def cb_v2_a(m: Maybe<&2, Nat>, +r1: String, +r2: String, +bs: List<&2, BI>, +id: U64) -> CB:
  match m:
    case None{}: cb_unk("var", r1)
    case Some{i1}: cb_v2_b(bi_find(bs, r2, False{}), r2, id, i1)

def cb_v2(+bs: List<&2, BI>, +r1: String, +r2: String, +id: U64) -> CB:
  cb_v2_a(bi_find(bs, r1, False{}), r1, r2, bs, id)

def cb_mk3p(k: U64, +id: U64, +i1: Nat, +i2: Nat, +i3: Nat) -> CB:
  match k:
    case 0u64: CB_ok{[S.K_on_line{id, mk_pt(i1), mk_pt(i2), mk_pt(i3)}]}
    case _: CB_ok{[S.K_midpoint{id, mk_pt(i1), mk_pt(i2), mk_pt(i3)}]}

def cb_p3_c(m: Maybe<&2, Nat>, +c: String, +k: U64, +id: U64, +i1: Nat, +i2: Nat) -> CB:
  match m:
    case None{}: cb_unk("pt", c)
    case Some{i3}: cb_mk3p(k, id, i1, i2, i3)

def cb_p3_b(m: Maybe<&2, Nat>, +b: String, +c: String, +bs: List<&2, BI>, +k: U64, +id: U64, +i1: Nat) -> CB:
  match m:
    case None{}: cb_unk("pt", b)
    case Some{i2}: cb_p3_c(bi_find(bs, c, True{}), c, k, id, i1, i2)

def cb_p3_a(m: Maybe<&2, Nat>, +a: String, +b: String, +c: String, +bs: List<&2, BI>, +k: U64, +id: U64) -> CB:
  match m:
    case None{}: cb_unk("pt", a)
    case Some{i1}: cb_p3_b(bi_find(bs, b, True{}), b, c, bs, k, id, i1)

def cb_p3(+bs: List<&2, BI>, +a: String, +b: String, +c: String, +k: U64, +id: U64) -> CB:
  cb_p3_a(bi_find(bs, a, True{}), a, b, c, bs, k, id)

def iv_at(xs: List<&2, I.I>, +i: Nat) -> I.I:
  match xs:
    case []: I.ipt(0.0f64)
    case h <> t:
      match i:
        case 0n: h
        case 1n+m: iv_at(t, m)

def ang_cn_go(fin: Bool, +id: U64, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +deg: F64) -> CB:
  match fin:
    case False{}: CB_err{"nonfinite-angle", "use a finite angle in degrees"}
    case True{}:
      +sc = I.sin_cos_deg(deg)
      CB_ok{[S.K_angle{id, mk_pt(a), mk_pt(b), mk_pt(c), mk_pt(d), I.imid(iv_at(sc, 0n)), I.imid(iv_at(sc, 1n))}]}

def ang_cn(+id: U64, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +deg: F64) -> CB:
  ang_cn_go(T.is_finite(deg), id, a, b, c, d, deg)

def cb_mk4p(k: U64, +id: U64, +i1: Nat, +i2: Nat, +i3: Nat, +i4: Nat, +deg: F64) -> CB:
  match k:
    case 0u64: ang_cn(id, i1, i2, i3, i4, deg)
    case 1u64: CB_ok{[S.K_par{id, mk_pt(i1), mk_pt(i2), mk_pt(i3), mk_pt(i4)}]}
    case 2u64: CB_ok{[S.K_perp{id, mk_pt(i1), mk_pt(i2), mk_pt(i3), mk_pt(i4)}]}
    case 3u64: CB_ok{[S.K_equal{id, mk_pt(i1), mk_pt(i2), mk_pt(i3), mk_pt(i4)}]}
    case _: CB_ok{[S.K_sym{id, mk_pt(i1), mk_pt(i2), mk_pt(i3), mk_pt(i4)}]}

def cb_p4_d(m: Maybe<&2, Nat>, +d: String, +k: U64, +id: U64, +i1: Nat, +i2: Nat, +i3: Nat, +deg: F64) -> CB:
  match m:
    case None{}: cb_unk("pt", d)
    case Some{i4}: cb_mk4p(k, id, i1, i2, i3, i4, deg)

def cb_p4_c(m: Maybe<&2, Nat>, +c: String, +d: String, +bs: List<&2, BI>, +k: U64, +id: U64, +i1: Nat, +i2: Nat, +deg: F64) -> CB:
  match m:
    case None{}: cb_unk("pt", c)
    case Some{i3}: cb_p4_d(bi_find(bs, d, True{}), d, k, id, i1, i2, i3, deg)

def cb_p4_b(m: Maybe<&2, Nat>, +b: String, +c: String, +d: String, +bs: List<&2, BI>, +k: U64, +id: U64, +i1: Nat, +deg: F64) -> CB:
  match m:
    case None{}: cb_unk("pt", b)
    case Some{i2}: cb_p4_c(bi_find(bs, c, True{}), c, d, bs, k, id, i1, i2, deg)

def cb_p4_a(m: Maybe<&2, Nat>, +a: String, +b: String, +c: String, +d: String, +bs: List<&2, BI>, +k: U64, +id: U64, +deg: F64) -> CB:
  match m:
    case None{}: cb_unk("pt", a)
    case Some{i1}: cb_p4_b(bi_find(bs, b, True{}), b, c, d, bs, k, id, i1, deg)

def cb_p4(+bs: List<&2, BI>, +a: String, +b: String, +c: String, +d: String, +k: U64, +id: U64, +deg: F64) -> CB:
  cb_p4_a(bi_find(bs, a, True{}), a, b, c, d, bs, k, id, deg)

def cb_on_c_r(m: Maybe<&2, Nat>, +r: String, +id: U64, +pi: Nat, +oi: Nat) -> CB:
  match m:
    case None{}: cb_unk("var", r)
    case Some{ri}: CB_ok{[S.K_on_circ{id, mk_pt(pi), mk_pt(oi), ri}]}

def cb_on_c_o(m: Maybe<&2, Nat>, +o: String, +r: String, +bs: List<&2, BI>, +id: U64, +pi: Nat) -> CB:
  match m:
    case None{}: cb_unk("pt", o)
    case Some{oi}: cb_on_c_r(bi_find(bs, r, False{}), r, id, pi, oi)

def cb_on_c_p(m: Maybe<&2, Nat>, +p: String, +o: String, +r: String, +bs: List<&2, BI>, +id: U64) -> CB:
  match m:
    case None{}: cb_unk("pt", p)
    case Some{pi}: cb_on_c_o(bi_find(bs, o, True{}), o, r, bs, id, pi)

def cb_tan_lc_r(m: Maybe<&2, Nat>, +r: String, +id: U64, +ai: Nat, +bi: Nat, +oi: Nat) -> CB:
  match m:
    case None{}: cb_unk("var", r)
    case Some{ri}: CB_ok{[S.K_tan_lc{id, mk_pt(ai), mk_pt(bi), mk_pt(oi), ri}]}

def cb_tan_lc_o(m: Maybe<&2, Nat>, +o: String, +r: String, +bs: List<&2, BI>, +id: U64, +ai: Nat, +bi: Nat) -> CB:
  match m:
    case None{}: cb_unk("pt", o)
    case Some{oi}: cb_tan_lc_r(bi_find(bs, r, False{}), r, id, ai, bi, oi)

def cb_tan_lc_b(m: Maybe<&2, Nat>, +b: String, +o: String, +r: String, +bs: List<&2, BI>, +id: U64, +ai: Nat) -> CB:
  match m:
    case None{}: cb_unk("pt", b)
    case Some{bi}: cb_tan_lc_o(bi_find(bs, o, True{}), o, r, bs, id, ai, bi)

def cb_tan_lc_a(m: Maybe<&2, Nat>, +a: String, +b: String, +o: String, +r: String, +bs: List<&2, BI>, +id: U64) -> CB:
  match m:
    case None{}: cb_unk("pt", a)
    case Some{ai}: cb_tan_lc_b(bi_find(bs, b, True{}), b, o, r, bs, id, ai)

def cb_tan_cc_r2(m: Maybe<&2, Nat>, +r2: String, +id: U64, +i1: Nat, +k1: Nat, +i2: Nat) -> CB:
  match m:
    case None{}: cb_unk("var", r2)
    case Some{k2}: CB_ok{[S.K_tan_cc{id, mk_pt(i1), k1, mk_pt(i2), k2}]}

def cb_tan_cc_o2(m: Maybe<&2, Nat>, +o2: String, +r2: String, +bs: List<&2, BI>, +id: U64, +i1: Nat, +k1: Nat) -> CB:
  match m:
    case None{}: cb_unk("pt", o2)
    case Some{i2}: cb_tan_cc_r2(bi_find(bs, r2, False{}), r2, id, i1, k1, i2)

def cb_tan_cc_r1(m: Maybe<&2, Nat>, +r1: String, +o2: String, +r2: String, +bs: List<&2, BI>, +id: U64, +i1: Nat) -> CB:
  match m:
    case None{}: cb_unk("var", r1)
    case Some{k1}: cb_tan_cc_o2(bi_find(bs, o2, True{}), o2, r2, bs, id, i1, k1)

def cb_tan_cc_o1(m: Maybe<&2, Nat>, +o1: String, +r1: String, +o2: String, +r2: String, +bs: List<&2, BI>, +id: U64) -> CB:
  match m:
    case None{}: cb_unk("pt", o1)
    case Some{i1}: cb_tan_cc_r1(bi_find(bs, r1, False{}), r1, o2, r2, bs, id, i1)

def cn_build1(c: SkCn, +id: U64, +bs: List<&2, BI>, +e: X.Env) -> CB:
  match c:
    case C_coinc{p, q}: cb_p2(bs, p, q, 0u64, id, 0.0f64)
    case C_horiz{a, b}: cb_p2(bs, a, b, 1u64, id, 0.0f64)
    case C_vert{a, b}: cb_p2(bs, a, b, 2u64, id, 0.0f64)
    case C_dist{p, q, d}: cb_p2(bs, p, q, 3u64, id, X.xp_ev(d, e))
    case C_hdist{p, q, d}: cb_p2(bs, p, q, 4u64, id, X.xp_ev(d, e))
    case C_vdist{p, q, d}: cb_p2(bs, p, q, 5u64, id, X.xp_ev(d, e))
    case C_radius{r, v}: cb_v1(bs, r, 0u64, id, X.xp_ev(v, e))
    case C_angle{a, b, cc, d, deg}: cb_p4(bs, a, b, cc, d, 0u64, id, X.xp_ev(deg, e))
    case C_par{a, b, cc, d}: cb_p4(bs, a, b, cc, d, 1u64, id, 0.0f64)
    case C_perp{a, b, cc, d}: cb_p4(bs, a, b, cc, d, 2u64, id, 0.0f64)
    case C_tan_lc{+a, b, o, r}: cb_tan_lc_a(bi_find(bs, a, True{}), a, b, o, r, bs, id)
    case C_tan_cc{+o1, r1, o2, r2}: cb_tan_cc_o1(bi_find(bs, o1, True{}), o1, r1, o2, r2, bs, id)
    case C_on_circ{+p, o, r}: cb_on_c_p(bi_find(bs, p, True{}), p, o, r, bs, id)
    case C_fix{p, x, y}: cb_p1(bs, p, 0u64, id, X.xp_ev(x, e), X.xp_ev(y, e))
    case C_fix_x{p, v}: cb_p1(bs, p, 1u64, id, X.xp_ev(v, e), 0.0f64)
    case C_fix_y{p, v}: cb_p1(bs, p, 2u64, id, X.xp_ev(v, e), 0.0f64)
    case C_fix_var{r, v}: cb_v1(bs, r, 1u64, id, X.xp_ev(v, e))
    case C_on_line{p, a, b}: cb_p3(bs, p, a, b, 0u64, id)
    case C_midpoint{m, a, b}: cb_p3(bs, m, a, b, 1u64, id)
    case C_equal{a, b, cc, d}: cb_p4(bs, a, b, cc, d, 3u64, id, 0.0f64)
    case C_same{r1, r2}: cb_v2(bs, r1, r2, id)
    case C_sym{p, q, a, b}: cb_p4(bs, p, q, a, b, 4u64, id, 0.0f64)
    case C_bad{w}: CB_err{w, "check sketch constraint syntax"}

def cb_cat(a: CB, b: CB) -> CB:
  match a:
    case CB_err{w, f}: CB_err{w, f}
    case CB_ok{xs}:
      match b:
        case CB_err{w, f}: CB_err{w, f}
        case CB_ok{ys}: CB_ok{List.append(&2, S.Cn, xs, ys)}

def cns_build(cs: List<&2, SkCn>, +id: U64, +bs: List<&2, BI>, +e: X.Env) -> CB:
  match cs:
    case []: CB_ok{[]}
    case h <> t: cb_cat(cn_build1(h, id, bs, e), cns_build(t, U64.add(id, 1u64), bs, e))

def f_at(+tb: B.Tb<&2, F64>, +i: Nat) -> F64:
  B.tb_get(F64, tb, U32.from_nat(i))

def ulp1(+x: F64) -> F64:
  F64.max(F64.mul(F64.abs(x), 2.220446049250313e-16f64), 4.9e-324f64)

def snap_try_y(ys: List<&2, F64>, hit: Snap, +cx: F64, +cy: F64, +r: F64, +qx: F64, +qy: F64, +uy: F64) -> Snap:
  match ys:
    case []: hit
    case +h <> t:
      Snap{+ok, sx, sy} = hit
      match ok:
        case True{}: Snap{True{}, sx, sy}
        case False{}:
          +yy = F64.add(qy, F64.mul(h, uy))
          +good = F.on_circ(cx, cy, r, qx, yy)
          snap_try_y(t, Snap{good, qx, yy}, cx, cy, r, qx, qy, uy)

def snap_try_x(xs: List<&2, F64>, hit: Snap, +cx: F64, +cy: F64, +r: F64, +qx: F64, +qy: F64, +ux: F64, +uy: F64) -> Snap:
  match xs:
    case []: hit
    case +h <> t:
      Snap{+ok, sx, sy} = hit
      match ok:
        case True{}: Snap{True{}, sx, sy}
        case False{}:
          +xx = F64.add(qx, F64.mul(h, ux))
          +r1 = snap_try_y([0.0f64, 1.0f64, F64.neg(1.0f64), 2.0f64, F64.neg(2.0f64)], Snap{False{}, xx, qy}, cx, cy, r, xx, qy, uy)
          snap_try_x(t, r1, cx, cy, r, qx, qy, ux, uy)

def snap_proj(close: Bool, +cx: F64, +cy: F64, +r: F64, +px: F64, +py: F64, +d: F64) -> Snap:
  match close:
    case False{}: Snap{False{}, px, py}
    case True{}:
      +qx = F64.add(cx, F64.mul(r, F64.div(F64.sub(px, cx), d)))
      +qy = F64.add(cy, F64.mul(r, F64.div(F64.sub(py, cy), d)))
      +ux = ulp1(F64.max(F64.abs(qx), 1.0f64))
      +uy = ulp1(F64.max(F64.abs(qy), 1.0f64))
      snap_try_x([0.0f64, 1.0f64, F64.neg(1.0f64), 2.0f64, F64.neg(2.0f64)], Snap{False{}, qx, qy}, cx, cy, r, qx, qy, ux, uy)

def snap_circ_go(on: Bool, +cx: F64, +cy: F64, +r: F64, +px: F64, +py: F64) -> Snap:
  match on:
    case True{}: Snap{True{}, px, py}
    case False{}:
      +dx = F64.sub(px, cx)
      +dy = F64.sub(py, cy)
      +d = F64.sqrt(F64.add(F64.mul(dx, dx), F64.mul(dy, dy)))
      +close = Bool.and(F64.is_lt(0.0f64, d), F64.is_le(F64.abs(F64.sub(d, r)), F64.mul(1.0e-8f64, F64.add(1.0f64, r))))
      snap_proj(close, cx, cy, r, px, py, d)

def snap_circ_pt(+cx: F64, +cy: F64, +r: F64, +px: F64, +py: F64) -> Snap:
  snap_circ_go(F.on_circ(cx, cy, r, px, py), cx, cy, r, px, py)

def tb_snap_pt(sn: Snap, +i: Nat, +tb: B.Tb<&2, F64>) -> B.Tb<&2, F64>:
  Snap{ok, x, y} = sn
  match ok:
    case False{}: tb
    case True{}: B.tb_set(F64, B.tb_set(F64, tb, U32.from_nat(i), x), U32.from_nat(Nat.add(i, 1n)), y)

def snap_pt_idx(m: Maybe<&2, Nat>, +cx: F64, +cy: F64, +r: F64, +tb: B.Tb<&2, F64>) -> B.Tb<&2, F64>:
  match m:
    case None{}: tb
    case Some{+i}: tb_snap_pt(snap_circ_pt(cx, cy, r, f_at(tb, i), f_at(tb, Nat.add(i, 1n))), i, tb)

def snap_arc_r(mc: Maybe<&2, Nat>, +r: F64, +a: String, +b: String, +bs: List<&2, BI>, +tb: B.Tb<&2, F64>) -> B.Tb<&2, F64>:
  match mc:
    case None{}: tb
    case Some{+ci}:
      +cx = f_at(tb, ci)
      +cy = f_at(tb, Nat.add(ci, 1n))
      +tb1 = snap_pt_idx(bi_find(bs, a, True{}), cx, cy, r, tb)
      snap_pt_idx(bi_find(bs, b, True{}), cx, cy, r, tb1)

def snap_arc_v(mv: Maybe<&2, Nat>, +c: String, +a: String, +b: String, +bs: List<&2, BI>, +tb: B.Tb<&2, F64>) -> B.Tb<&2, F64>:
  match mv:
    case None{}: tb
    case Some{+ri}: snap_arc_r(bi_find(bs, c, True{}), f_at(tb, ri), a, b, bs, tb)

def snap_arc_uv(uv: Bool, +c: String, +r: String, +rx: X.Xp, +prev: String, +to: String, +bs: List<&2, BI>, +e: X.Env, +tb: B.Tb<&2, F64>) -> B.Tb<&2, F64>:
  match uv:
    case True{}: snap_arc_v(bi_find(bs, r, False{}), c, prev, to, bs, tb)
    case False{}: snap_arc_r(bi_find(bs, c, True{}), X.xp_ev(rx, e), prev, to, bs, tb)

def last_nm(ss: List<&2, String>, +z: String) -> String:
  match ss:
    case []: z
    case +s <> t: last_nm(t, s)

def snap_segs(ss: List<&2, SkSeg>, +prev: String, +bs: List<&2, BI>, +e: X.Env, +tb: B.Tb<&2, F64>) -> B.Tb<&2, F64>:
  match ss:
    case []: tb
    case SG_line{+to} <> t: snap_segs(t, to, bs, e, tb)
    case SG_spl{+via} <> t: snap_segs(t, last_nm(via, prev), bs, e, tb)
    case SG_arc{+c, +r, +rx, uv, +to, ccw} <> t:
      snap_segs(t, to, bs, e, snap_arc_uv(uv, c, r, rx, prev, to, bs, e, tb))

def snap_lp(l: SkLp, +bs: List<&2, BI>, +e: X.Env, +tb: B.Tb<&2, F64>) -> B.Tb<&2, F64>:
  match l:
    case SL_path{st, ss}: snap_segs(ss, st, bs, e, tb)
    case SL_open{st, ss}: snap_segs(ss, st, bs, e, tb)
    case SL_circ{c, r, rx, uv}: tb
    case SL_ell{c, a, b}: tb

def snap_lps(ls: List<&2, SkLp>, +bs: List<&2, BI>, +e: X.Env, +tb: B.Tb<&2, F64>) -> B.Tb<&2, F64>:
  match ls:
    case []: tb
    case h <> t: snap_lps(t, bs, e, snap_lp(h, bs, e, tb))

def snap_rgs(rs: List<&2, SkRg>, +bs: List<&2, BI>, +e: X.Env, +tb: B.Tb<&2, F64>) -> B.Tb<&2, F64>:
  match rs:
    case []: tb
    case SRg{o, hs} <> t: snap_rgs(t, bs, e, snap_lps(hs, bs, e, snap_lp(o, bs, e, tb)))

def mat_seg_ln(m: Maybe<&2, Nat>, +nm: String, +tb: B.Tb<&2, F64>, rest: MS) -> MS:
  match m:
    case None{}: MS_err{"sketch-unknown-pt: " ++ nm, "declare (pt " ++ nm ++ " ...) before referencing it in a profile"}
    case Some{+i}:
      match rest:
        case MS_err{w, f}: MS_err{w, f}
        case MS_ok{ss}: MS_ok{F.S_line{X.X_k{f_at(tb, i)}, X.X_k{f_at(tb, Nat.add(i, 1n))}} <> ss}

def mat_arc_fin(mt: Maybe<&2, Nat>, +to: String, +ci: Nat, +r: F64, +ccw: Bool, +tb: B.Tb<&2, F64>, rest: MS) -> MS:
  match mt:
    case None{}: MS_err{"sketch-unknown-pt: " ++ to, "declare (pt " ++ to ++ " ...) before referencing it in an arc"}
    case Some{+ti}:
      match rest:
        case MS_err{w, f}: MS_err{w, f}
        case MS_ok{ss}:
          MS_ok{F.S_arc{X.X_k{f_at(tb, ci)}, X.X_k{f_at(tb, Nat.add(ci, 1n))}, X.X_k{r},
            X.X_k{f_at(tb, ti)}, X.X_k{f_at(tb, Nat.add(ti, 1n))}, ccw} <> ss}

def mat_arc_to(mc: Maybe<&2, Nat>, +cnm: String, +r: F64, +to: String, +ccw: Bool, +bs: List<&2, BI>, +tb: B.Tb<&2, F64>, rest: MS) -> MS:
  match mc:
    case None{}: MS_err{"sketch-unknown-pt: " ++ cnm, "declare (pt " ++ cnm ++ " ...) before referencing it in an arc"}
    case Some{+ci}: mat_arc_fin(bi_find(bs, to, True{}), to, ci, r, ccw, tb, rest)

def mat_arc_v(mv: Maybe<&2, Nat>, +rnm: String, +c: String, +to: String, +ccw: Bool, +bs: List<&2, BI>, +tb: B.Tb<&2, F64>, rest: MS) -> MS:
  match mv:
    case None{}: MS_err{"sketch-unknown-var: " ++ rnm, "declare (var " ++ rnm ++ " ...) or pass a numeric radius"}
    case Some{+ri}: mat_arc_to(bi_find(bs, c, True{}), c, f_at(tb, ri), to, ccw, bs, tb, rest)

def mat_arc_uv(uv: Bool, +c: String, +r: String, +rx: X.Xp, +to: String, +ccw: Bool, +bs: List<&2, BI>, +e: X.Env, +tb: B.Tb<&2, F64>, rest: MS) -> MS:
  match uv:
    case True{}: mat_arc_v(bi_find(bs, r, False{}), r, c, to, ccw, bs, tb, rest)
    case False{}: mat_arc_to(bi_find(bs, c, True{}), c, X.xp_ev(rx, e), to, ccw, bs, tb, rest)

type VP is Data:
  VP{ ok: Bool, nm: String, ps: List<&2, SP.P> }

def via_at(m: Maybe<&2, Nat>, +nm: String, +tb: B.Tb<&2, F64>, r: VP) -> VP:
  match m:
    case None{}: VP{False{}, nm, []}
    case Some{+i}:
      VP{+ok, +w, +ps} = r
      VP{ok, w, SP.P{f_at(tb, i), f_at(tb, Nat.add(i, 1n))} <> ps}

def via_pts(ns: List<&2, String>, +bs: List<&2, BI>, +tb: B.Tb<&2, F64>) -> VP:
  match ns:
    case []: VP{True{}, "", []}
    case +n <> t: via_at(bi_find(bs, n, True{}), n, tb, via_pts(t, bs, tb))

def mat_spl_go(code: U64, +shut: Bool, +nm: String, +ps: List<&2, SP.P>, rest: MS) -> MS:
  match code:
    case 0u64:
      match rest:
        case MS_err{w, f}: MS_err{w, f}
        case MS_ok{+ss}: MS_ok{SP.through(shut, ps, ss)}
    case 1u64: MS_err{"sketch-unknown-pt: " ++ nm, "declare (pt " ++ nm ++ " ...) before referencing it in a spline"}
    case 2u64: MS_err{"spline-points-coincide", "keep the points of a spline at least 0.001 mm apart"}
    case _: MS_err{"spline-needs-more-points", "a spline needs one point beyond its start, and a closed spline three different points"}

def mat_spl(vp: VP, +shut: Bool, rest: MS) -> MS:
  VP{+ok, +nm, +ps} = vp
  +n = List.length(&2, SP.P, ps)
  +code = Bool.pick(U64, Bool.not(ok), 1u64, Bool.pick(U64, Nat.is_lt(n, Bool.pick(Nat, shut, 4n, 2n)), 3u64,
    Bool.pick(U64, SP.bunched(SP.tl(ps), False{}, SP.hd(ps, SP.zero())), 2u64, 0u64)))
  mat_spl_go(code, shut, nm, ps, rest)

def mat_segs(ss: List<&2, SkSeg>, +prev: String, +bs: List<&2, BI>, +e: X.Env, +tb: B.Tb<&2, F64>) -> MS:
  match ss:
    case []: MS_ok{[]}
    case SG_line{+to} <> t: mat_seg_ln(bi_find(bs, to, True{}), to, tb, mat_segs(t, to, bs, e, tb))
    case SG_spl{+via} <> t:
      +fin = last_nm(via, prev)
      mat_spl(via_pts(prev <> via, bs, tb), String.eq(fin, prev), mat_segs(t, fin, bs, e, tb))
    case SG_arc{+c, +r, +rx, uv, +to, ccw} <> t:
      mat_arc_uv(uv, c, r, rx, to, ccw, bs, e, tb, mat_segs(t, to, bs, e, tb))

def mat_path_st(m: Maybe<&2, Nat>, +nm: String, +ms: MS, +tb: B.Tb<&2, F64>) -> ML:
  match m:
    case None{}: ML_err{"sketch-unknown-pt: " ++ nm, "declare (pt " ++ nm ++ " ...) before referencing it in a path"}
    case Some{+i}:
      match ms:
        case MS_err{w, f}: ML_err{w, f}
        case MS_ok{ss}: ML_ok{F.L_path{X.X_k{f_at(tb, i)}, X.X_k{f_at(tb, Nat.add(i, 1n))}, ss}}

def mat_circ_r(mc: Maybe<&2, Nat>, +cnm: String, +r: F64, +tb: B.Tb<&2, F64>) -> ML:
  match mc:
    case None{}: ML_err{"sketch-unknown-pt: " ++ cnm, "declare (pt " ++ cnm ++ " ...) before referencing it in a circle"}
    case Some{+ci}: ML_ok{F.L_circ{X.X_k{f_at(tb, ci)}, X.X_k{f_at(tb, Nat.add(ci, 1n))}, X.X_k{r}}}

def mat_circ_v(mv: Maybe<&2, Nat>, +rnm: String, +c: String, +bs: List<&2, BI>, +tb: B.Tb<&2, F64>) -> ML:
  match mv:
    case None{}: ML_err{"sketch-unknown-var: " ++ rnm, "declare (var " ++ rnm ++ " ...) or pass a numeric radius"}
    case Some{+ri}: mat_circ_r(bi_find(bs, c, True{}), c, f_at(tb, ri), tb)

def mat_ell_go(ok: Bool, +nm: String, +c: SP.P, +a: SP.P, +r: F64) -> ML:
  match ok:
    case True{}: ML_ok{F.L_path{X.X_k{SP.px(a)}, X.X_k{SP.py(a)}, SP.ellipse(c, a, r)}}
    case False{}: ML_err{"ellipse-not-drawable: " ++ nm, "declare the centre and one point on each axis, and keep them apart"}

def mat_ell(vp: VP) -> ML:
  VP{+ok, +nm, +ps} = vp
  +c = SP.hd(ps, SP.zero())
  +a = SP.nth1(ps, SP.zero())
  +d = SP.psub(a, c)
  +r = F64.div(F64.abs(SP.dot(SP.turn(1.0f64, d), SP.psub(SP.last(ps, SP.zero()), c))), SP.len(d))
  mat_ell_go(Bool.and(ok, Bool.and(F64.is_lt(1.0e-3f64, r), F64.is_lt(1.0e-3f64, SP.len(d)))), nm, c, a, r)

def lp_open(l: F.Loop) -> F.Loop:
  match l:
    case F.L_path{x, y, segs}: F.L_open{x, y, segs}
    case F.L_circ{x, y, r}: F.L_circ{x, y, r}
    case F.L_open{x, y, segs}: F.L_open{x, y, segs}

def ml_open(m: ML) -> ML:
  match m:
    case ML_err{w, f}: ML_err{w, f}
    case ML_ok{lp}: ML_ok{lp_open(lp)}

def mat_lp(l: SkLp, +bs: List<&2, BI>, +e: X.Env, +tb: B.Tb<&2, F64>) -> ML:
  match l:
    case SL_path{+st, ss}: mat_path_st(bi_find(bs, st, True{}), st, mat_segs(ss, st, bs, e, tb), tb)
    case SL_open{+st, ss}: ml_open(mat_path_st(bi_find(bs, st, True{}), st, mat_segs(ss, st, bs, e, tb), tb))
    case SL_circ{+c, +r, +rx, uv}:
      match uv:
        case True{}: mat_circ_v(bi_find(bs, r, False{}), r, c, bs, tb)
        case False{}: mat_circ_r(bi_find(bs, c, True{}), c, X.xp_ev(rx, e), tb)
    case SL_ell{+c, +a, +b}: mat_ell(via_pts([c, a, b], bs, tb))

def mat_lps_cons(a: ML, b: MLs) -> MLs:
  match a:
    case ML_err{w, f}: MLs_err{w, f}
    case ML_ok{lp}:
      match b:
        case MLs_err{w, f}: MLs_err{w, f}
        case MLs_ok{lps}: MLs_ok{lp <> lps}

def mat_lps(ls: List<&2, SkLp>, +bs: List<&2, BI>, +e: X.Env, +tb: B.Tb<&2, F64>) -> MLs:
  match ls:
    case []: MLs_ok{[]}
    case h <> t: mat_lps_cons(mat_lp(h, bs, e, tb), mat_lps(t, bs, e, tb))

def mat_rg_cons(a: ML, hs: MLs, rest: MR) -> MR:
  match a:
    case ML_err{w, f}: MR_err{w, f}
    case ML_ok{o}:
      match hs:
        case MLs_err{w, f}: MR_err{w, f}
        case MLs_ok{hl}:
          match rest:
            case MR_err{w, f}: MR_err{w, f}
            case MR_ok{rs}: MR_ok{F.Rg{o, hl} <> rs}

def mat_rgs(rs: List<&2, SkRg>, +bs: List<&2, BI>, +e: X.Env, +tb: B.Tb<&2, F64>) -> MR:
  match rs:
    case []: MR_ok{[]}
    case SRg{o, hs} <> t: mat_rg_cons(mat_lp(o, bs, e, tb), mat_lps(hs, bs, e, tb), mat_rgs(t, bs, e, tb))

def sol_pts_of(ps: List<&2, SkPt>, +i: Nat, +tb: B.Tb<&2, F64>) -> List<&2, SolPt>:
  match ps:
    case []: []
    case SkPt{nm, x, y, fx} <> t:
      SolPt{nm, f_at(tb, i), f_at(tb, Nat.add(i, 1n)), fx} <> sol_pts_of(t, Nat.add(i, 2n), tb)

def sol_vars_of(vs: List<&2, SkVar>, +i: Nat, +tb: B.Tb<&2, F64>) -> List<&2, SolVar>:
  match vs:
    case []: []
    case SkVar{nm, v, fx} <> t:
      SolVar{nm, f_at(tb, i), fx} <> sol_vars_of(t, Nat.add(i, 1n), tb)

def pe_name(+c: U64) -> String:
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
    case _: "profile-error"

def check_rgs_ck(ck: F.CK, +ok_res: SkRes) -> SkRes:
  match ck:
    case F.CK_ok{ls, ps}: ok_res
    case F.CK_err{er}:
      SK_err{T.F_invalid{}, "sketch-profile-" ++ pe_name(F.er_code(er)),
        "adjust sketch constraints or profile loop order so every region is simple, closed and positive-area"}

def rg_open(r: F.Region) -> Bool:
  F.Rg{o, hs} = r
  match o:
    case F.L_open{x, y, segs}: True{}
    case _: False{}

def shut_rgs(rs: List<&2, F.Region>) -> List<&2, F.Region>:
  match rs:
    case []: []
    case +r <> t:
      +u = shut_rgs(t)
      Bool.pick(List<&2, F.Region>, rg_open(r), u, r <> u)

def check_rgs(empty: Bool, +rgs: List<&2, F.Region>, +e: X.Env, +ok_res: SkRes) -> SkRes:
  match empty:
    case True{}: ok_res
    case False{}: check_rgs_ck(F.prof_check(rgs, e), ok_res)

def finish_mr(mr: MR, +sol_ps: List<&2, F64>, +dof: Nat, +red: List<&2, U64>, +pts: List<&2, SkPt>, +vars: List<&2, SkVar>, +e: X.Env, +tb: B.Tb<&2, F64>) -> SkRes:
  match mr:
    case MR_err{w, f}: SK_err{T.F_invalid{}, w, f}
    case MR_ok{+rgs}:
      +np = Nat.mul(List.length(&2, SkPt, pts), 2n)
      +ok_res = {SK_ok{sol_ps, dof, red, rgs, sol_pts_of(pts, 0n, tb), sol_vars_of(vars, np, tb)} : SkRes}
      +shut = shut_rgs(rgs)
      check_rgs(Nat.is_eq(List.length(&2, F.Region, shut), 0n), shut, e, ok_res)

def finish_sol(sol: S.Sol, +full: Bool, +pts: List<&2, SkPt>, +vars: List<&2, SkVar>, +rgs: List<&2, SkRg>, +bs: List<&2, BI>, +e: X.Env) -> SkRes:
  match sol:
    case S.Sv_conflict{ids, cert}: SK_conflict{ids, cert}
    case S.Sv_err{+k}:
      SK_err{k, "sketch-solver-failed: " ++ T.FailKind.show(k),
        "check constraint arguments (distinct endpoints, positive distances/radii, finite values)"}
    case S.Sv_ok{+sol_ps, +dof, +red}:
      +tb0 = B.tb_of(F64, sol_ps, 0.0f64)
      +tb = snap_rgs(rgs, bs, e, tb0)
      +mr = mat_rgs(rgs, bs, e, tb)
      sk_gate(full, dof, finish_mr(mr, sol_ps, dof, red, pts, vars, e, tb))

def run_cb(cb: CB, +full: Bool, +pts: List<&2, SkPt>, +vars: List<&2, SkVar>, +rgs: List<&2, SkRg>, +bs: List<&2, BI>, +e: X.Env) -> SkRes:
  match cb:
    case CB_err{w, f}: SK_err{T.F_invalid{}, w, f}
    case CB_ok{cs}:
      finish_sol(S.solve(init_ps(pts, vars, e), init_free(pts, vars), cs, sk_tol(), 200n), full, pts, vars, rgs, bs, e)

def solve_dup_go(emp: Bool, +dup: String, +sk: Sk, +e: X.Env) -> SkRes:
  match emp:
    case False{}: SK_err{T.F_invalid{}, dup, "use distinct names for every point and variable in the sketch"}
    case True{}:
      Sk{+pts, +vars, +cns, +rgs, +full, err} = sk
      +bs = build_bi(pts, vars)
      run_cb(cns_build(cns, 1u64, bs, e), full, pts, vars, rgs, bs, e)

def solve_dup(+dup: String, +sk: Sk, +e: X.Env) -> SkRes:
  solve_dup_go(String.is_empty(dup), dup, sk, e)

def solve_miss_go(ok: Bool, +sk: Sk, +e: X.Env) -> SkRes:
  match ok:
    case False{}: SK_err{T.F_invalid{}, "unknown-parameter", "define every referenced parameter with (param NAME NOM)"}
    case True{}:
      Sk{+pts, +vars, cns, rgs, full, err} = sk
      solve_dup(dup_check(pts, vars), sk, e)

def solve_miss(+miss: U64, +sk: Sk, +e: X.Env) -> SkRes:
  solve_miss_go(U64.is_eq(miss, 0u64), sk, e)

def solve_sk_go(emp: Bool, +err: String, +sk: Sk, +e: X.Env) -> SkRes:
  match emp:
    case False{}: SK_err{T.F_invalid{}, err, "fix the sketch syntax"}
    case True{}: solve_miss(sk_miss(sk, e), sk, e)

def solve_sk(+sk: Sk, +e: X.Env) -> SkRes:
  Sk{pts, vars, cns, rgs, full, +err} = sk
  solve_sk_go(String.is_empty(err), err, sk, e)

def sk_ids_show(xs: List<&2, U64>) -> String:
  S.ids_show(xs)

def sk_proof_ok(+dof: Nat, +red: List<&2, U64>, +rgs: List<&2, F.Region>) -> String:
  "sketch dof=" ++ Nat.show(dof) ++ " red=[" ++ S.ids_show(red) ++ "] regions=" ++ Nat.show(List.length(&2, F.Region, rgs))

def fx_tag(fx: Bool) -> String:
  match fx:
    case True{}: "fixed"
    case False{}: "free"

def sol_pts_show(ps: List<&2, SolPt>) -> String:
  match ps:
    case []: ""
    case SolPt{nm, x, y, fx} <> t:
      "\npt " ++ nm ++ " " ++ NU.f_show(x) ++ " " ++ NU.f_show(y) ++ " " ++ fx_tag(fx) ++ sol_pts_show(t)

def sol_vars_show(vs: List<&2, SolVar>) -> String:
  match vs:
    case []: ""
    case SolVar{nm, v, fx} <> t:
      "\nvar " ++ nm ++ " " ++ NU.f_show(v) ++ " " ++ fx_tag(fx) ++ sol_vars_show(t)

def sk_res_report(r: SkRes) -> String:
  match r:
    case SK_ok{ps, +dof, +red, +rgs, +pts, +vars}:
      "sketch status=ok dof=" ++ Nat.show(dof) ++ " red=[" ++ S.ids_show(red) ++
        "] points=" ++ Nat.show(List.length(&2, SolPt, pts)) ++
        " vars=" ++ Nat.show(List.length(&2, SolVar, vars)) ++
        " regions=" ++ Nat.show(List.length(&2, F.Region, rgs)) ++
        sol_pts_show(pts) ++ sol_vars_show(vars)
    case SK_conflict{+ids, +cert}:
      match cert:
        case True{}: "sketch status=conflict certified=true ids=[" ++ S.ids_show(ids) ++ "]"
        case False{}: "sketch status=unresolved certified=false ids=[" ++ S.ids_show(ids) ++ "]"
    case SK_err{k, w, f}:
      "error " ++ T.FailKind.show(k) ++ " | solve_sketch | why: " ++ w ++ " | fix: " ++ f

def sk_report(+sk: Sk, +e: X.Env) -> String:
  sk_res_report(solve_sk(sk, e))
