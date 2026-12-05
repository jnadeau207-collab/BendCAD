import Base
import ../c00/types.bend as T
import ../c01/types.bend as V
import ../c04/types.bend as Ty
import ../c06/iv.bend as I
import ../c06/model.bend as M
import ../c06/sx.bend as SX
import ../c07/sol.bend as SO
import ../c07/im.bend as Im
import ../c07/emb.bend as EM
import ../c07/ivx.bend as X
import ../c08/bool.bend as BO
import ../base/par.bend as B
import ./qaccel.bend as QA
import ./qmass.bend as QM
import ./qclear.bend as QL
import ../c10/mesh.bend as M10

type Ag is Data:
  Ag{ nin: Nat, nout: Nat, nunc: Nat }

def loc_c(+mi: List<&2, I.I>, +w: List<&2, I.I>, +j: Nat) -> F64:
  I.imid(I.iadd(I.iadd(I.imul(M.i_nth(mi, j), M.i_nth(w, 0n)), I.imul(M.i_nth(mi, Nat.add(j, 3n)), M.i_nth(w, 1n))), I.imul(M.i_nth(mi, Nat.add(j, 6n)), M.i_nth(w, 2n))))

def w3(+ti: List<&2, I.I>, +x: F64, +y: F64, +z: F64) -> List<&2, I.I>:
  [I.isub(I.ipt(x), M.i_nth(ti, 0n)), I.isub(I.ipt(y), M.i_nth(ti, 1n)), I.isub(I.ipt(z), M.i_nth(ti, 2n))]

def loc_w(+mi: List<&2, I.I>, +w: List<&2, I.I>) -> V.Point:
  V.Pt{loc_c(mi, w, 0n), loc_c(mi, w, 1n), loc_c(mi, w, 2n)}

def loc_pt(+p: M.Pl, +x: F64, +y: F64, +z: F64) -> V.Point:
  loc_w(M.pl_mi(p), w3(M.pl_ti(p), x, y, z))

def cls_s(+r: U64) -> String:
  Bool.pick(String, U64.is_eq(r, 0u64), "outside", Bool.pick(String, U64.is_eq(r, 1u64), "inside", Bool.pick(String, U64.is_eq(r, 3u64), "boundary", "uncertain | why: every ray met a tangency, an edge or an unsupported face | fix: move the point off the boundary")))

def fin3(+x: F64, +y: F64, +z: F64) -> Bool:
  Bool.and(T.is_finite(x), Bool.and(T.is_finite(y), T.is_finite(z)))

def classify_bd(ok: Bool, +b: M.Body, +x: F64, +y: F64, +z: F64) -> String:
  match ok:
    case False{}: "error invalid-input | classify | why: the point needs three finite numbers | fix: classify NODE X Y Z"
    case True{}: cls_s(SO.classify(SO.fds_of(M.bd_brep(b)), loc_pt(M.bd_pl(b), x, y, z)))

def classify_s(r: M.NR, +x: F64, +y: F64, +z: F64) -> String:
  match r:
    case M.NR_err{k, d}: "error: node failed; nothing classified" ++ M.nr_why(k, d)
    case M.NR_ok{+b, fx}:
      Bool.pick(String, M.bd_open(b), "refused classify-needs-solid | classify | fix: thicken-open the shell to a solid first",
        classify_bd(fin3(x, y, z), b, x, y, z))

def fi_s(fs: List<&2, SO.Fi>) -> String:
  match fs:
    case []: ""
    case f <> t:
      SO.Fi{c, a, b} = f
      c ++ " " ++ Nat.show(a) ++ " " ++ Nat.show(b) ++ "
" ++ fi_s(t)

def fi_real_go(fs: List<&2, SO.Fi>, +acc: List<&2, SO.Fi>) -> List<&2, SO.Fi>:
  match fs:
    case []: acc
    case SO.Fi{+c, +a, +b} <> t:
      fi_real_go(t, Bool.pick(List<&2, SO.Fi>, BO.is_contact(c), acc, SO.Fi{c, a, b} <> acc))

def fi_real(fs: List<&2, SO.Fi>) -> List<&2, SO.Fi>:
  List.reverse(&2, SO.Fi, fi_real_go(fs, []))

def check_bd(+b: M.Body) -> String:
  +br = M.bd_brep(b)
  +fd = SO.fds_of(br)
  +fs = fi_real(List.append(&2, SO.Fi, SO.solid_fi(br, fd), EM.emb_fi(br, fd)))
  +cc = BO.coin_contact(br)
  Bool.pick(String, Bool.not(BO.CR_ok(cc)),
    "coincident-vertices " ++ Nat.show(BO.CR_a(cc)) ++ " " ++ Nat.show(BO.CR_b(cc)) ++
      " within one solid",
    Bool.pick(String, Nat.is_eq(List.length(&2, SO.Fi, fs), 0n),
      "ok: embedded, shells outward, cavities nested", fi_s(fs)))

def check_s(r: M.NR) -> String:
  match r:
    case M.NR_err{k, d}: "error: node failed; nothing checked" ++ M.nr_why(k, d)
    case M.NR_ok{+b, fx}:
      Bool.pick(String, M.bd_open(b), "refused check-needs-solid | check | fix: thicken-open the shell to a solid first",
        check_bd(b))

def wbox(+b: M.Body) -> QA.Ab:
  +m = M.body_ms(b)
  QA.Ab{M.ms_x0(m), M.ms_x1(m), M.ms_y0(m), M.ms_y1(m), M.ms_z0(m), M.ms_z1(m)}

def wpts(xs: List<&2, BO.SM>, +mi: List<&2, I.I>, +ti: List<&2, I.I>) -> List<&2, V.Point>:
  match xs:
    case []: []
    case BO.SM{+q, +s} <> t: QA.ab_wpt(mi, ti, q) <> wpts(t, mi, ti)

def sms_of(+b: M.Body) -> List<&2, V.Point>:
  +br = M.bd_brep(b)
  +pl = M.bd_pl(b)
  wpts(BO.sm_of(br, Ty.brep_sos(br), 0n), M.pl_mi(pl), M.pl_ti(pl))

def ag_zero() -> Ag:
  Ag{0n, 0n, 0n}

def ag_add(+a: Ag, +c: U64) -> Ag:
  Ag{+nin, +nout, +nunc} = a
  Bool.pick(Ag, U64.is_eq(c, 1u64), Ag{Nat.add(nin, 1n), nout, nunc},
    Bool.pick(Ag, U64.is_eq(c, 0u64), Ag{nin, Nat.add(nout, 1n), nunc}, Ag{nin, nout, Nat.add(nunc, 1n)}))

def ag_classify(ps: List<&2, V.Point>, +fs: List<&2, SO.Fd>, +bb: List<&2, I.I>, +p: M.Pl,
    +acc: Ag) -> Ag:
  match ps:
    case []: acc
    case V.Pt{+x, +y, +z} <> t: ag_classify(t, fs, bb, p, ag_add(acc, SO.classify_in(fs, bb, loc_pt(p, x, y, z))))

def ag_of(+b: M.Body, ps: List<&2, V.Point>) -> Ag:
  +fs = SO.fds_of(M.bd_brep(b))
  ag_classify(ps, fs, SO.bbox(fs, []), M.bd_pl(b), ag_zero())

def wov_bx(+a: QA.Ab, +b: QA.Ab) -> List<&2, I.I>:
  [I.I{F64.max(QA.ab_x0(a), QA.ab_x0(b)), F64.min(QA.ab_x1(a), QA.ab_x1(b))},
    I.I{F64.max(QA.ab_y0(a), QA.ab_y0(b)), F64.min(QA.ab_y1(a), QA.ab_y1(b))},
    I.I{F64.max(QA.ab_z0(a), QA.ab_z0(b)), F64.min(QA.ab_z1(a), QA.ab_z1(b))}]

def wit_hit_b(in_a: Bool, +x: F64, +y: F64, +z: F64, +fb: List<&2, SO.Fd>, +bb: List<&2, I.I>, +pb: M.Pl) -> Bool:
  match in_a:
    case False{}: False{}
    case True{}: U64.is_eq(SO.classify_in(fb, bb, loc_pt(pb, x, y, z)), 1u64)

def wit_hit(+c: List<&2, I.I>, +fa: List<&2, SO.Fd>, +ba: List<&2, I.I>, +pa: M.Pl,
    +fb: List<&2, SO.Fd>, +bb: List<&2, I.I>, +pb: M.Pl) -> Bool:
  +x = I.imid(X.vn(c, 0n))
  +y = I.imid(X.vn(c, 1n))
  +z = I.imid(X.vn(c, 2n))
  wit_hit_b(U64.is_eq(SO.classify_in(fa, ba, loc_pt(pa, x, y, z)), 1u64), x, y, z, fb, bb, pb)

def wit_map(cs: List<&2, List<&2, I.I>>, +fa: List<&2, SO.Fd>, +ba: List<&2, I.I>, +pa: M.Pl,
    +fb: List<&2, SO.Fd>, +bb: List<&2, I.I>, +pb: M.Pl) -> List<&2, Bool>:
  match cs:
    case []: []
    case +c <> t: wit_hit(c, fa, ba, pa, fb, bb, pb) <> wit_map(t, fa, ba, pa, fb, bb, pb)

def wit_any_zz(bs: List<&2, Bool>, zz: Bool) -> Bool:
  match bs:
    case []: zz
    case +h <> t:
      match zz:
        case True{}: True{}
        case False{}: wit_any_zz(t, h)

def wit_any(bs: List<&2, Bool>) -> Bool:
  wit_any_zz(bs, False{})

def wit_batch_go(cs: List<&2, List<&2, I.I>>) -> List<&2, List<&2, List<&2, I.I>>>:
  match cs:
    case []: []
    case +c <> t: QM.sub_go(1n, [c]) <> wit_batch_go(t)

def wit_batches(+bss: List<&2, List<&2, List<&2, I.I>>>, +hit: Bool, +fa: List<&2, SO.Fd>,
    +ba: List<&2, I.I>, +pa: M.Pl, +fb: List<&2, SO.Fd>, +bb: List<&2, I.I>, +pb: M.Pl) -> Bool:
  match bss:
    case []: hit
    case +bs <> t:
      match hit:
        case True{}: True{}
        case False{}: wit_batches(t, wit_any(wit_map(bs, fa, ba, pa, fb, bb, pb)), fa, ba, pa, fb, bb, pb)

def wit_line(wit: Bool, +fb: String) -> String:
  match wit:
    case True{}: "relation interference status=certified witness=subdiv"
    case False{}: fb

def fd_abs(fs: List<&2, SO.Fd>, +p: M.Pl) -> List<&2, QA.Ab>:
  match fs:
    case []: []
    case f <> t: QA.ab_world(QA.ab_of_iv(SO.fd_bx(f)), p) <> fd_abs(t, p)

def any_ov_zz(bs: List<&2, QA.Ab>, zz: Bool, +t: QA.Bvh, +tb: B.Tb<&2, QA.Ab>) -> Bool:
  match bs:
    case []: zz
    case b <> rest:
      match zz:
        case True{}: True{}
        case False{}: any_ov_zz(rest, QA.bvh_has(t, b, tb), t, tb)

def any_ov(bs: List<&2, QA.Ab>, +t: QA.Bvh, +tb: B.Tb<&2, QA.Ab>) -> Bool:
  any_ov_zz(bs, False{}, t, tb)

def shells_ov(+fa: List<&2, SO.Fd>, +pa: M.Pl, +fb: List<&2, SO.Fd>, +pb: M.Pl) -> Bool:
  +bb = fd_abs(fb, pb)
  +tb = B.tb_of(QA.Ab, bb, QA.ab_zero())
  any_ov(fd_abs(fa, pa), QA.bvh_build(bb), tb)

def shells_ov_go(ok: Bool, +fa: List<&2, SO.Fd>, +pa: M.Pl, +fb: List<&2, SO.Fd>, +pb: M.Pl) -> Bool:
  match ok:
    case False{}: True{}
    case True{}: shells_ov(fa, pa, fb, pb)

def box_in_box(+a: QA.Ab, +b: QA.Ab) -> Bool:
  Bool.and(F64.is_le(QA.ab_x0(b), QA.ab_x0(a)),
    Bool.and(F64.is_le(QA.ab_x1(a), QA.ab_x1(b)),
      Bool.and(F64.is_le(QA.ab_y0(b), QA.ab_y0(a)),
        Bool.and(F64.is_le(QA.ab_y1(a), QA.ab_y1(b)),
          Bool.and(F64.is_le(QA.ab_z0(b), QA.ab_z0(a)), F64.is_le(QA.ab_z1(a), QA.ab_z1(b)))))))

def ag_counts(+ai: Nat, +ao: Nat, +au: Nat, +bi: Nat, +bo: Nat, +bu: Nat) -> String:
  "a:in=" ++ Nat.show(ai) ++ " out=" ++ Nat.show(ao) ++ " uncertain=" ++ Nat.show(au) ++ " b:in=" ++
    Nat.show(bi) ++ " out=" ++ Nat.show(bo) ++ " uncertain=" ++ Nat.show(bu)

def ain_go(+ov: Bool, +cont: Bool, +ai: Nat, +ao: Nat, +au: Nat, +bi: Nat, +bu: Nat) -> Bool:
  Bool.and(Nat.is_eq(Nat.add(ao, au), 0n),
    Bool.and(Nat.is_eq(Nat.add(bi, bu), 0n),
      Bool.and(Nat.is_lt(0n, ai), Bool.and(Bool.not(ov), cont))))

def in_either(+ov: Bool, +ainb: Bool, +bina: Bool, aa: Ag, bb: Ag) -> Bool:
  Ag{+ai, +ao, +au} = aa
  Ag{+bi, +bo, +bu} = bb
  Bool.or(ain_go(ov, ainb, ai, ao, au, bi, bu), ain_go(ov, bina, bi, bo, bu, ai, au))

def rel_vb(+box_dis: Bool, +ov: Bool, +ainb: Bool, +bina: Bool, +ai: Nat, +ao: Nat, +au: Nat,
    bb: Ag) -> String:
  Ag{+bi, +bo, +bu} = bb
  Bool.pick(String, box_dis, "relation disjoint status=certified",
    Bool.pick(String, ain_go(ov, ainb, ai, ao, au, bi, bu), "relation inside a-in-b status=certified",
      Bool.pick(String, ain_go(ov, bina, bi, bo, bu, ai, au), "relation inside b-in-a status=certified",
        Bool.pick(String, Bool.or(Nat.is_lt(0n, ai), Nat.is_lt(0n, bi)),
          "relation interference status=certified " ++ ag_counts(ai, ao, au, bi, bo, bu),
          Bool.pick(String,
            Bool.and(Bool.not(ov),
              Bool.and(Nat.is_eq(Nat.add(ai, au), 0n), Nat.is_eq(Nat.add(bi, bu), 0n))),
            "relation disjoint status=certified",
            "relation uncertain status=estimated " ++ ag_counts(ai, ao, au, bi, bo, bu) ++
              " boxes-overlap=" ++ Bool.pick(String, ov, "1", "0"))))))

def ag_nin(+a: Ag) -> Nat:
  Ag{nin, nout, nunc} = a
  nin

def shells_overlap(+a: M.Body, +b: M.Body) -> Bool:
  +fa = SO.fds_of(M.bd_brep(a))
  +fb = SO.fds_of(M.bd_brep(b))
  shells_ov_go(Bool.and(QA.fd_allok(fa), QA.fd_allok(fb)), fa, M.bd_pl(a), fb, M.bd_pl(b))

def loc_ci(+mi: List<&2, I.I>, +d0: I.I, +d1: I.I, +d2: I.I, +j: Nat) -> I.I:
  I.iadd(I.iadd(I.imul(M.i_nth(mi, j), d0), I.imul(M.i_nth(mi, Nat.add(j, 3n)), d1)),
    I.imul(M.i_nth(mi, Nat.add(j, 6n)), d2))

def loc_bx(+p: M.Pl, +w: List<&2, I.I>) -> List<&2, I.I>:
  +ti = M.pl_ti(p)
  +mi = M.pl_mi(p)
  +d0 = I.isub(X.vn(w, 0n), M.i_nth(ti, 0n))
  +d1 = I.isub(X.vn(w, 1n), M.i_nth(ti, 1n))
  +d2 = I.isub(X.vn(w, 2n), M.i_nth(ti, 2n))
  [loc_ci(mi, d0, d1, d2, 0n), loc_ci(mi, d0, d1, d2, 1n), loc_ci(mi, d0, d1, d2, 2n)]

def ipos_cl(+v: I.I) -> I.I:
  I.I{F64.max(0.0f64, I.i_lo(v)), F64.max(0.0f64, I.i_hi(v))}

def im_may0(s: Im.Im, +lw: List<&2, I.I>) -> Bool:
  match s:
    case Im.M_pl{o, n}: X.has0(X.vdot(n, X.vsub(lw, o)))
    case Im.M_sp{o, r}:
      +m = X.vsub(lw, o)
      X.has0(I.isub(X.vdot(m, m), I.isq(r)))
    case Im.M_cy{o, +a, r}:
      +c = Im.cross(X.vsub(lw, o), a)
      X.has0(I.isub(X.vdot(c, c), I.imul(X.vdot(a, a), I.isq(r))))
    case Im.M_co{o, +a, k}:
      +m = X.vsub(lw, o)
      +c = Im.cross(m, a)
      X.has0(I.isub(X.vdot(c, c), I.imul(I.isq(k), I.isq(X.vdot(m, a)))))
    case Im.M_to{o, +a, bigr, r}:
      +m = X.vsub(lw, o)
      +an = I.isqrt(X.vdot(a, a))
      +c = Im.cross(m, a)
      +rho = I.idiv(I.isqrt(ipos_cl(X.vdot(c, c))), an)
      +h = I.idiv(X.vdot(m, a), an)
      X.has0(I.isub(I.iadd(I.isq(I.isub(rho, bigr)), I.isq(h)), I.isq(r)))
    case Im.M_no{}: True{}

def fd_hit_im(ov: Bool, +f: SO.Fd, +lw: List<&2, I.I>) -> Bool:
  match ov:
    case False{}: False{}
    case True{}: im_may0(SO.fd_im(f), lw)

def fd_hit_ok(ok: Bool, +f: SO.Fd, +lw: List<&2, I.I>) -> Bool:
  match ok:
    case False{}: True{}
    case True{}: fd_hit_im(Bool.not(X.vdisj(SO.fd_bx(f), lw)), f, lw)

def fd_hit_bx(+f: SO.Fd, +lw: List<&2, I.I>) -> Bool:
  fd_hit_ok(SO.fd_ok(f), f, lw)

def fd_filt_cons(keep: Bool, +f: SO.Fd, +acc: List<&2, SO.Fd>) -> List<&2, SO.Fd>:
  match keep:
    case False{}: acc
    case True{}: f <> acc

def fd_filt(fs: List<&2, SO.Fd>, +lw: List<&2, I.I>, +acc: List<&2, SO.Fd>) -> List<&2, SO.Fd>:
  match fs:
    case []: acc
    case +f <> t: fd_filt(t, lw, fd_filt_cons(fd_hit_bx(f, lw), f, acc))

type WC is Data:
  WC{ fa: List<&2, SO.Fd>, ba: List<&2, I.I>, pa: M.Pl,
      fb: List<&2, SO.Fd>, bb: List<&2, I.I>, pb: M.Pl }

type ON is Data:
  ON{ d: Nat, bx: List<&2, I.I>, ia: Bool, ib: Bool, aa: List<&2, SO.Fd>, ab: List<&2, SO.Fd> }

type OS is Data:
  OS{ code: U64, fs: List<&2, SO.Fd> }

type OR is Data:
  OR_hit{}
  OR_go{ st: List<&2, ON> }

def os_chk(cls: U64) -> OS:
  match cls:
    case 0u64: OS{0u64, []}
    case 1u64: OS{1u64, []}
    case _: OS{2u64, []}

def os_list(rem: List<&2, SO.Fd>, +c: List<&2, I.I>, +fs: List<&2, SO.Fd>, +bb: List<&2, I.I>, +pl: M.Pl) -> OS:
  match rem:
    case []:
      +x = I.imid(X.vn(c, 0n))
      +y = I.imid(X.vn(c, 1n))
      +z = I.imid(X.vn(c, 2n))
      os_chk(SO.classify_in(fs, bb, loc_pt(pl, x, y, z)))
    case +h <> t: OS{2u64, h <> t}

def os_upd(known: Bool, +c: List<&2, I.I>, +act: List<&2, SO.Fd>, +fs: List<&2, SO.Fd>, +bb: List<&2, I.I>, +pl: M.Pl) -> OS:
  match known:
    case True{}: OS{1u64, []}
    case False{}: os_list(fd_filt(act, loc_bx(pl, c), []), c, fs, bb, pl)

def oct_leaf_b(in_a: Bool, +c: List<&2, I.I>, ib: Bool, +fb: List<&2, SO.Fd>, +bb: List<&2, I.I>, +pb: M.Pl) -> Bool:
  match in_a:
    case False{}: False{}
    case True{}:
      match ib:
        case True{}: True{}
        case False{}:
          +x = I.imid(X.vn(c, 0n))
          +y = I.imid(X.vn(c, 1n))
          +z = I.imid(X.vn(c, 2n))
          U64.is_eq(SO.classify_in(fb, bb, loc_pt(pb, x, y, z)), 1u64)

def oct_leaf_a(ia: Bool, +c: List<&2, I.I>, +ib: Bool, +w: WC) -> Bool:
  match ia:
    case True{}:
      WC{fa, ba, pa, +fb, +bb, +pb} = w
      oct_leaf_b(True{}, c, ib, fb, bb, pb)
    case False{}:
      WC{+fa, +ba, +pa, +fb, +bb, +pb} = w
      +x = I.imid(X.vn(c, 0n))
      +y = I.imid(X.vn(c, 1n))
      +z = I.imid(X.vn(c, 2n))
      oct_leaf_b(U64.is_eq(SO.classify_in(fa, ba, loc_pt(pa, x, y, z)), 1u64), c, ib, fb, bb, pb)

def oct_mid_in(ia: Bool, ib: Bool, +c: List<&2, I.I>, +w: WC) -> Bool:
  match ia:
    case True{}:
      WC{fa, ba, pa, +fb, +bb, +pb} = w
      +x = I.imid(X.vn(c, 0n))
      +y = I.imid(X.vn(c, 1n))
      +z = I.imid(X.vn(c, 2n))
      U64.is_eq(SO.classify_in(fb, bb, loc_pt(pb, x, y, z)), 1u64)
    case False{}:
      match ib:
        case False{}: False{}
        case True{}:
          WC{+fa, +ba, +pa, fb, bb, pb} = w
          +x = I.imid(X.vn(c, 0n))
          +y = I.imid(X.vn(c, 1n))
          +z = I.imid(X.vn(c, 2n))
          U64.is_eq(SO.classify_in(fa, ba, loc_pt(pa, x, y, z)), 1u64)

def oct_push(cs: List<&2, List<&2, I.I>>, +d: Nat, +ia: Bool, +ib: Bool, +aa: List<&2, SO.Fd>, +ab: List<&2, SO.Fd>, +acc: List<&2, ON>) -> List<&2, ON>:
  match cs:
    case []: acc
    case +c <> t: oct_push(t, d, ia, ib, aa, ab, ON{d, c, ia, ib, aa, ab} <> acc)

def oct_or_hit(hit: Bool, +rest: List<&2, ON>) -> OR:
  match hit:
    case True{}: OR_hit{}
    case False{}: OR_go{rest}

def oct_or_sub(hit: Bool, +d: Nat, +c: List<&2, I.I>, +ia: Bool, +ib: Bool, +aa: List<&2, SO.Fd>, +ab: List<&2, SO.Fd>, +rest: List<&2, ON>) -> OR:
  match hit:
    case True{}: OR_hit{}
    case False{}: OR_go{oct_push(QM.sub_go(1n, [c]), d, ia, ib, aa, ab, rest)}

def oct_desc(d: Nat, +c: List<&2, I.I>, +ia: Bool, +ib: Bool, +aa: List<&2, SO.Fd>, +ab: List<&2, SO.Fd>, +w: WC, +rest: List<&2, ON>) -> OR:
  match d:
    case 0n: oct_or_hit(oct_leaf_a(ia, c, ib, w), rest)
    case 1n+d1: oct_or_sub(oct_mid_in(ia, ib, c, w), d1, c, ia, ib, aa, ab, rest)

def oct_step_b(sb: OS, +d: Nat, +c: List<&2, I.I>, +ia: Bool, +aa: List<&2, SO.Fd>, +w: WC, +rest: List<&2, ON>) -> OR:
  match sb:
    case OS{cb, +ab2}:
      match cb:
        case 0u64: OR_go{rest}
        case 1u64:
          match ia:
            case True{}: OR_hit{}
            case False{}: oct_desc(d, c, False{}, True{}, aa, [], w, rest)
        case _: oct_desc(d, c, ia, False{}, aa, ab2, w, rest)

def oct_step_a(sa: OS, +d: Nat, +c: List<&2, I.I>, +ib: Bool, +ab: List<&2, SO.Fd>, +w: WC, +rest: List<&2, ON>) -> OR:
  match sa:
    case OS{ca, +aa2}:
      match ca:
        case 0u64: OR_go{rest}
        case 1u64:
          WC{fa, ba, pa, +fb, +bb, +pb} = w
          oct_step_b(os_upd(ib, c, ab, fb, bb, pb), d, c, True{}, [], w, rest)
        case _:
          WC{fa, ba, pa, +fb, +bb, +pb} = w
          oct_step_b(os_upd(ib, c, ab, fb, bb, pb), d, c, False{}, aa2, w, rest)

def oct_step(n: ON, +w: WC, +rest: List<&2, ON>) -> OR:
  ON{+d, +c, +ia, +ib, +aa, +ab} = n
  WC{+fa, +ba, +pa, fb, bb, pb} = w
  oct_step_a(os_upd(ia, c, aa, fa, ba, pa), d, c, ib, ab, w, rest)

def oct_run(fuel: Nat, r: OR, +w: WC) -> Bool:
  match fuel:
    case 0n: False{}
    case 1n+f:
      match r:
        case OR_hit{}: True{}
        case OR_go{st}:
          match st:
            case []: False{}
            case +n <> rest: oct_run(f, oct_step(n, w, rest), w)

type OE is Data:
  OE{ hit: Bool, ns: List<&2, ON> }

def oe_b(sb: OS, +d: Nat, +c: List<&2, I.I>, +ia: Bool, +aa: List<&2, SO.Fd>, +acc: List<&2, ON>) -> OE:
  match sb:
    case OS{cb, +ab2}:
      match cb:
        case 0u64: OE{False{}, acc}
        case 1u64:
          match ia:
            case True{}: OE{True{}, []}
            case False{}: OE{False{}, ON{d, c, False{}, True{}, aa, []} <> acc}
        case _: OE{False{}, ON{d, c, ia, False{}, aa, ab2} <> acc}

def oe_a(sa: OS, +d: Nat, +c: List<&2, I.I>, +ib: Bool, +ab: List<&2, SO.Fd>, +w: WC, +acc: List<&2, ON>) -> OE:
  match sa:
    case OS{ca, +aa2}:
      match ca:
        case 0u64: OE{False{}, acc}
        case 1u64:
          WC{fa, ba, pa, +fb, +bb, +pb} = w
          oe_b(os_upd(ib, c, ab, fb, bb, pb), d, c, True{}, [], acc)
        case _:
          WC{fa, ba, pa, +fb, +bb, +pb} = w
          oe_b(os_upd(ib, c, ab, fb, bb, pb), d, c, False{}, aa2, acc)

def oe_one(+d: Nat, +c: List<&2, I.I>, +ia: Bool, +ib: Bool, +aa: List<&2, SO.Fd>, +ab: List<&2, SO.Fd>, +w: WC, +acc: List<&2, ON>) -> OE:
  WC{+fa, +ba, +pa, fb, bb, pb} = w
  oe_a(os_upd(ia, c, aa, fa, ba, pa), d, c, ib, ab, w, acc)

def oe_cs(cs: List<&2, List<&2, I.I>>, st: OE, +d: Nat, +ia: Bool, +ib: Bool, +aa: List<&2, SO.Fd>, +ab: List<&2, SO.Fd>, +w: WC) -> OE:
  match cs:
    case []: st
    case +c <> t:
      match st:
        case OE{hit, +acc}:
          match hit:
            case True{}: OE{True{}, []}
            case False{}: oe_cs(t, oe_one(d, c, ia, ib, aa, ab, w, acc), d, ia, ib, aa, ab, w)

def oe_split(xs: List<&2, ON>, st: OE, +w: WC) -> OE:
  match xs:
    case []: st
    case ON{d, +c, +ia, +ib, +aa, +ab} <> t:
      match st:
        case OE{hit, +acc}:
          match hit:
            case True{}: OE{True{}, []}
            case False{}:
              oe_split(t, oe_cs(QM.sub_go(1n, [c]), OE{False{}, acc}, 2n, ia, ib, aa, ab, w), w)

def oct_par_go(+w: WC, +n: ON) -> Bool:
  ON{d, +c, +ia, +ib, +aa, +ab} = n
  oct_run(80n, oct_or_sub(oct_mid_in(ia, ib, c, w), 1n, c, ia, ib, aa, ab, []), w)

def oct_par_one(w: WC, n: ON) -> Bool:
  oct_par_go(w, n)

def oct_run_oe(r: OE, +w: WC) -> Bool:
  match r:
    case OE{hit, +ns}:
      match hit:
        case True{}: True{}
        case False{}: wit_any(B.pmap_g(~ON, ~WC, ~Bool, ~oct_par_one, 1, w, ns))

def oct_try1(hit: Bool, +ns1: List<&2, ON>, +w: WC) -> Bool:
  match hit:
    case True{}: True{}
    case False{}: oct_run_oe(oe_split(ns1, OE{False{}, []}, w), w)

def oct_probe1(ns: List<&2, ON>, hit: Bool, +w: WC) -> Bool:
  match ns:
    case []: hit
    case ON{d, +c, +ia, +ib, aa, ab} <> t:
      match hit:
        case True{}: True{}
        case False{}: oct_probe1(t, oct_leaf_a(ia, c, ib, w), w)

def oct_after1(r: OE, +w: WC) -> Bool:
  match r:
    case OE{hit, +ns1}:
      match hit:
        case True{}: True{}
        case False{}: oct_try1(oct_probe1(ns1, False{}, w), ns1, w)

def oct_wc(+swap: Bool, +fa: List<&2, SO.Fd>, +pa: M.Pl, +fb: List<&2, SO.Fd>, +pb: M.Pl) -> WC:
  match swap:
    case False{}: WC{fa, SO.bbox(fa, []), pa, fb, SO.bbox(fb, []), pb}
    case True{}: WC{fb, SO.bbox(fb, []), pb, fa, SO.bbox(fa, []), pa}

def oct_start(+w: WC, +wa: QA.Ab, +wb: QA.Ab) -> Bool:
  WC{+wfa, wba, wpa, +wfb, wbb, wpb} = w
  oct_after1(oe_cs(QM.sub_go(1n, [wov_bx(wa, wb)]), OE{False{}, []}, 3n, False{}, False{}, wfa, wfb, w), w)

def oct_wit_go(+a: M.Body, +b: M.Body, +wa: QA.Ab, +wb: QA.Ab) -> Bool:
  +fa = SO.fds_of(M.bd_brep(a))
  +fb = SO.fds_of(M.bd_brep(b))
  +sw = Nat.is_lt(List.length(&2, SO.Fd, fb), List.length(&2, SO.Fd, fa))
  oct_start(oct_wc(sw, fa, M.bd_pl(a), fb, M.bd_pl(b)), wa, wb)

def wit_not_in(nest: Bool, +a: M.Body, +b: M.Body, +wa: QA.Ab, +wb: QA.Ab) -> Bool:
  match nest:
    case True{}: False{}
    case False{}: oct_wit_go(a, b, wa, wb)

def wit_go(+ovl: Bool, +a: M.Body, +b: M.Body, +wa: QA.Ab, +wb: QA.Ab) -> Bool:
  match ovl:
    case False{}: False{}
    case True{}:
      +aa = ag_of(b, sms_of(a))
      +bb = ag_of(a, sms_of(b))
      wit_not_in(in_either(shells_overlap(a, b), box_in_box(wa, wb), box_in_box(wb, wa), aa, bb), a, b, wa, wb)

def ri_wit(hit: Bool, +a: M.Body, +b: M.Body, +wa: QA.Ab, +wb: QA.Ab) -> Bool:
  match hit:
    case True{}: True{}
    case False{}: oct_wit_go(a, b, wa, wb)

def ri_not_in(nest: Bool, +a: M.Body, +b: M.Body, +wa: QA.Ab, +wb: QA.Ab, +aa: Ag, +bb: Ag) -> Bool:
  match nest:
    case True{}: False{}
    case False{}: ri_wit(Bool.or(Nat.is_lt(0n, ag_nin(aa)), Nat.is_lt(0n, ag_nin(bb))), a, b, wa, wb)

def rel_interf_go(dis: Bool, +a: M.Body, +b: M.Body, +wa: QA.Ab, +wb: QA.Ab, +aa: Ag, +bb: Ag) -> Bool:
  match dis:
    case True{}: False{}
    case False{}:
      ri_not_in(in_either(shells_overlap(a, b), box_in_box(wa, wb), box_in_box(wb, wa), aa, bb), a, b, wa, wb, aa, bb)

def rel_interf_ag(+a: M.Body, +b: M.Body, +aa: Ag, +bb: Ag) -> Bool:
  +wa = wbox(a)
  +wb = wbox(b)
  rel_interf_go(QA.ab_disjoint(wa, wb), a, b, wa, wb, aa, bb)

def ri_lazy(dis: Bool, +a: M.Body, +b: M.Body) -> Bool:
  match dis:
    case True{}: False{}
    case False{}: rel_interf_ag(a, b, ag_of(b, sms_of(a)), ag_of(a, sms_of(b)))

def rel_interf(+a: M.Body, +b: M.Body) -> Bool:
  ri_lazy(QA.ab_disjoint(wbox(a), wbox(b)), a, b)

def loc_v(+p: M.Pl, v: V.Point) -> V.Point:
  V.Pt{+x, +y, +z} = v
  loc_pt(p, x, y, z)

def sm_lw(xs: List<&2, BO.SM>, +ma: List<&2, I.I>, +ta: List<&2, I.I>, +pb: M.Pl) -> List<&2, BO.SM>:
  match xs:
    case []: []
    case BO.SM{+q, +s} <> t: BO.SM{loc_v(pb, QA.ab_wpt(ma, ta, q)), s} <> sm_lw(t, ma, ta, pb)

def cr_runs_zz(xs: List<&2, BO.SM>, zz: Bool, cs: List<&2, U64>, +s0: Nat, +hi: Bool, +ho: Bool) -> Bool:
  match xs:
    case []: zz
    case BO.SM{q, +s} <> t:
      match zz:
        case True{}: True{}
        case False{}:
          match cs:
            case []: False{}
            case +c <> ct:
              +hi2 = Bool.or(Bool.and(Nat.is_eq(s, s0), hi), U64.is_eq(c, 1u64))
              +ho2 = Bool.or(Bool.and(Nat.is_eq(s, s0), ho), U64.is_eq(c, 0u64))
              cr_runs_zz(t, Bool.and(hi2, ho2), ct, s, hi2, ho2)

def cr_runs(xs: List<&2, BO.SM>, cs: List<&2, U64>, +s0: Nat, +hi: Bool, +ho: Bool) -> Bool:
  cr_runs_zz(xs, False{}, cs, s0, hi, ho)

type Cd is Data:
  Cd{ hit: Bool, ag: Ag }

type Cx is Data:
  Cx{ hit: Bool, aa: Ag, bb: Ag }

def ag_fold(cs: List<&2, U64>, +acc: Ag) -> Ag:
  match cs:
    case []: acc
    case +c <> t: ag_fold(t, ag_add(acc, c))

def cd_mk(+xs: List<&2, BO.SM>, +cs: List<&2, U64>) -> Cd:
  Cd{cr_runs(xs, cs, 0n, False{}, False{}), ag_fold(cs, ag_zero())}

def cd_cls(+xs: List<&2, BO.SM>, +fs: List<&2, SO.Fd>) -> Cd:
  cd_mk(xs, BO.cj_run(fs, SO.bbox(fs, []), xs))

def cr_pts(+br: Ty.Brep, +pa: M.Pl, +pb: M.Pl) -> List<&2, BO.SM>:
  sm_lw(BO.sm_of(br, Ty.brep_sos(br), 0n), M.pl_mi(pa), M.pl_ti(pa), pb)

def cd_one(+a: M.Body, +b: M.Body) -> Cd:
  cd_cls(cr_pts(M.bd_brep(a), M.bd_pl(a), M.bd_pl(b)), SO.fds_of(M.bd_brep(b)))

def cx_mk(da: Cd, db: Cd) -> Cx:
  Cd{ha, ga} = da
  Cd{hb, gb} = db
  Cx{Bool.or(ha, hb), ga, gb}

def cx_of(+a: M.Body, +b: M.Body) -> Cx:
  cx_mk(cd_one(a, b), cd_one(b, a))

def cav_boxes_go(fs: List<&2, SO.Fd>, +p: M.Pl, +wb: QA.Ab) -> List<&2, QA.Ab>:
  match fs:
    case []: []
    case +f <> t:
      Bool.pick(QA.Ab, SO.fd_ok(f), QA.ab_world(QA.ab_of_iv(SO.fd_bx(f)), p), wb) <> cav_boxes_go(t, p, wb)

def cavs_disjoint(+cb: List<&2, QA.Ab>, +db: List<&2, QA.Ab>) -> Bool:
  +tb = B.tb_of(QA.Ab, db, QA.ab_zero())
  Bool.not(any_ov(cb, QA.bvh_build(db), tb))

def cav_line(+r: U64, +nov: Bool, +c: Nat, +o: Nat) -> String:
  Bool.pick(String, Bool.and(U64.is_eq(r, 1u64), nov), "cavity " ++ Nat.show(c) ++ " inside " ++ Nat.show(o) ++ " status=certified",
    Bool.pick(String, U64.is_eq(r, 0u64), "cavity " ++ Nat.show(c) ++ " outside " ++ Nat.show(o) ++ " status=certified",
      "cavity " ++ Nat.show(c) ++ " nesting-uncertain " ++ Nat.show(o) ++ " status=estimated"))

def cav_rest_cons(eq: Bool, +d: Nat, +acc: List<&2, Nat>) -> List<&2, Nat>:
  match eq:
    case True{}: acc
    case False{}: d <> acc

def cav_rest(cs: List<&2, Ty.HShell>, +c: Nat, +acc: List<&2, Nat>) -> List<&2, Nat>:
  match cs:
    case []: acc
    case h <> t:
      Ty.HS{+d, +g} = h
      cav_rest(t, c, cav_rest_cons(Nat.is_eq(d, c), d, acc))

def cav_pair_line(+r: U64, +nov: Bool, +c: Nat, +d: Nat) -> String:
  Bool.pick(String, Bool.and(U64.is_eq(r, 0u64), nov), "cavities " ++ Nat.show(c) ++ " " ++ Nat.show(d) ++ " disjoint status=certified\n",
    Bool.pick(String, U64.is_eq(r, 1u64), "cavities " ++ Nat.show(c) ++ " " ++ Nat.show(d) ++ " nested status=certified\n",
      "cavities " ++ Nat.show(c) ++ " " ++ Nat.show(d) ++ " uncertain status=estimated\n"))

def cav_class(m: Maybe<&2, List<&2, I.I>>, +sub: List<&2, SO.Fd>) -> U64:
  match m:
    case None{}: 2u64
    case Some{q}: SO.classify_in(sub, SO.bbox(sub, []), SO.pt_of(q))

def rel_verdict(+box_dis: Bool, +ov: Bool, +ainb: Bool, +bina: Bool, +aa: Ag, +bb: Ag) -> String:
  Ag{+ai, +ao, +au} = aa
  rel_vb(box_dis, ov, ainb, bina, ai, ao, au, bb)

def pts_min_one(qs: List<&2, V.Point>, +p: V.Point, +best: F64) -> F64:
  match qs:
    case []: best
    case q <> t: pts_min_one(t, p, F64.min(best, M10.pt_dist(p, q)))

def pts_min(ps: List<&2, V.Point>, +qs: List<&2, V.Point>, +best: F64) -> F64:
  match ps:
    case []: best
    case p <> t: pts_min(t, qs, pts_min_one(qs, p, best))

def cav_nil(cs: List<&2, Ty.HShell>) -> Bool:
  match cs:
    case []: True{}
    case +h <> t: False{}

def so_one(+s: Ty.Solid, rest: List<&2, Ty.Solid>) -> Bool:
  Ty.So{g, o, +cs} = s
  match rest:
    case []: cav_nil(cs)
    case +h <> r: False{}

def one_go(ss: List<&2, Ty.Solid>) -> Bool:
  match ss:
    case []: False{}
    case +s <> t: so_one(s, t)

def one_shell(+b: M.Body) -> Bool:
  one_go(Ty.brep_sos(M.bd_brep(b)))

def ag_clean(+a: Ag) -> Bool:
  Ag{+i, +o, u} = a
  Bool.and(Nat.is_eq(i, 0n), Nat.is_lt(0n, o))

def rel_sample(+a: M.Body, +b: M.Body, +wa: QA.Ab, +wb: QA.Ab) -> String:
  wit_line(wit_go(True{}, a, b, wa, wb),
    rel_verdict(False{}, shells_overlap(a, b), box_in_box(wa, wb), box_in_box(wb, wa), ag_of(b, sms_of(a)), ag_of(a, sms_of(b))))

def s_pre_zz(a: String, zz: Bool, b: String) -> Bool:
  match a:
    case SNil{}:
      match zz:
        case False{}: False{}
        case True{}:
          match b:
            case SNil{}: True{}
            case SCon{bh, bt}: False{}
    case SCon{ah, at}:
      match zz:
        case False{}: False{}
        case True{}:
          match b:
            case SNil{}: True{}
            case SCon{bh, bt}: s_pre_zz(at, U32.is_eq(SX.chr_code(ah), SX.chr_code(bh)), bt)

def s_pre(a: String, b: String) -> Bool:
  s_pre_zz(a, True{}, b)

def iv_txt(+v: I.I) -> String:
  "[" ++ F64.show(I.i_lo(v)) ++ ", " ++ F64.show(I.i_hi(v)) ++ "]"

def ex_hit(+smp: String, +vol: I.I, +proof: String) -> String:
  Bool.pick(String, s_pre(smp, "relation uncertain"),
    "relation interference status=certified method=exact-intersection volume=" ++ iv_txt(vol) ++ " " ++ proof,
    smp)

def ex_some(empty: Bool, +vol: I.I, +proof: String, +a: M.Body, +b: M.Body, +wa: QA.Ab, +wb: QA.Ab) -> String:
  match empty:
    case True{}: "relation disjoint status=certified method=exact-intersection"
    case False{}: ex_hit(rel_sample(a, b, wa, wb), vol, proof)

def cl_pick(ok: Bool, +lo: F64, +a: M.Body, +b: M.Body, +wa: QA.Ab, +wb: QA.Ab) -> String:
  match ok:
    case True{}: "relation disjoint status=certified method=certified-clearance lo=" ++ F64.show(lo)
    case False{}: rel_sample(a, b, wa, wb)

def cl_go(+a: M.Body, +b: M.Body, +wa: QA.Ab, +wb: QA.Ab) -> String:
  +sa = sms_of(a)
  +sb = sms_of(b)
  +hi = pts_min(sa, sb, V.dbl_max())
  +lo = I.i_lo(QL.cert_lo_t(a, b, QA.ab_ab_lo(wa, wb), hi, 0.0f64))
  cl_pick(Bool.and(F64.is_lt(0.0f64, lo), Bool.and(Bool.and(one_shell(a), one_shell(b)), Bool.and(ag_clean(ag_of(b, sa)), ag_clean(ag_of(a, sb))))), lo, a, b, wa, wb)

def ex_sel(ok: Bool, +vol: I.I, +sh: Nat, +proof: String, +a: M.Body, +b: M.Body, +wa: QA.Ab, +wb: QA.Ab) -> String:
  match ok:
    case False{}: cl_go(a, b, wa, wb)
    case True{}: ex_some(Bool.or(F64.is_le(I.i_hi(vol), 0.0f64), Nat.is_eq(sh, 0n)), vol, proof, a, b, wa, wb)

def ex_go(r: BO.Out, +a: M.Body, +b: M.Body, +wa: QA.Ab, +wb: QA.Ab) -> String:
  BO.Out{ok, kind, what, loc, why, fix, carry, brep, cells, fns, rv, nc, +vol, area, bb, lin, hasm, mat, fc, fm, +sh, ho, nct, +proof, del, fk49} = r
  ex_sel(ok, vol, sh, proof, a, b, wa, wb)

def rel_pair_go(dis: Bool, +a: M.Body, +b: M.Body, +wa: QA.Ab, +wb: QA.Ab) -> String:
  match dis:
    case True{}: "relation disjoint status=certified"
    case False{}: ex_go(BO.run(BO.tag_inter(), M.bool_in(a), M.bool_in(b), 0u64, 0u64, 0u64, False{}), a, b, wa, wb)

def cav_boxes(+fs: List<&2, SO.Fd>, +s: Nat, +p: M.Pl, +wb: QA.Ab) -> List<&2, QA.Ab>:
  cav_boxes_go(SO.of_sh(fs, s), p, wb)

def cav_vs2(ds: List<&2, Nat>, +fs: List<&2, SO.Fd>, +p: M.Pl, +c: Nat, +cb: List<&2, QA.Ab>,
    +wb: QA.Ab) -> String:
  match ds:
    case []: ""
    case +d <> t:
      +sub = SO.of_sh(fs, d)
      +r = cav_class(SO.ip_q(SO.ip_find(fs, None{}, c, 0n)), sub)
      +nov = cavs_disjoint(cb, cav_boxes(fs, d, p, wb))
      cav_pair_line(r, nov, c, d) ++ cav_vs2(t, fs, p, c, cb, wb)

def cav_go(cs: List<&2, Ty.HShell>, +all: List<&2, Ty.HShell>, +fs: List<&2, SO.Fd>, +p: M.Pl, +o: Nat,
    +wb: QA.Ab) -> String:
  match cs:
    case []: ""
    case h <> t:
      Ty.HS{+c, +g} = h
      +out = SO.of_sh(fs, o)
      +cb = cav_boxes(fs, c, p, wb)
      cav_line(cav_class(SO.ip_q(SO.ip_find(fs, None{}, c, 0n)), out), cavs_disjoint(cb, cav_boxes(fs, o, p, wb)), c, o) ++ "\n" ++
        cav_vs2(cav_rest(all, c, []), fs, p, c, cb, wb) ++ cav_go(t, all, fs, p, o, wb)

def cav_solid(s: Ty.Solid, +fs: List<&2, SO.Fd>, +p: M.Pl, +wb: QA.Ab) -> String:
  Ty.So{g, o, +cs} = s
  Ty.HS{+oi, +og} = o
  cav_go(cs, cs, fs, p, oi, wb)

def cav_solids(ss: List<&2, Ty.Solid>, +fs: List<&2, SO.Fd>, +p: M.Pl, +wb: QA.Ab) -> String:
  match ss:
    case []: ""
    case s <> t: cav_solid(s, fs, p, wb) ++ cav_solids(t, fs, p, wb)

def cav_exact(+b: M.Body) -> String:
  +br = M.bd_brep(b)
  cav_solids(Ty.brep_sos(br), SO.fds_of(br), M.bd_pl(b), wbox(b))

def rel_pair(+a: M.Body, +b: M.Body) -> String:
  +wa = wbox(a)
  +wb = wbox(b)
  +dis = QA.ab_disjoint(wa, wb)
  rel_pair_go(dis, a, b, wa, wb)

def f_eqs_zz(xs: List<&2, F64>, zz: Bool, ys: List<&2, F64>) -> Bool:
  match xs:
    case []:
      match zz:
        case False{}: False{}
        case True{}:
          match ys:
            case []: True{}
            case y <> t: False{}
    case +x <> xt:
      match zz:
        case False{}: False{}
        case True{}:
          match ys:
            case []: False{}
            case +y <> yt: f_eqs_zz(xt, F64.is_eq(x, y), yt)

def f_eqs(xs: List<&2, F64>, ys: List<&2, F64>) -> Bool:
  f_eqs_zz(xs, True{}, ys)

def iv_fs(xs: List<&2, I.I>) -> List<&2, F64>:
  match xs:
    case []: []
    case +x <> t: I.i_lo(x) <> I.i_hi(x) <> iv_fs(t)

def pl_same(+p: M.Pl, +q: M.Pl) -> Bool:
  Bool.and(Bool.and(f_eqs(M.m3_l(M.pl_m(p)), M.m3_l(M.pl_m(q))), f_eqs(iv_fs(M.pl_mi(p)), iv_fs(M.pl_mi(q)))),
    Bool.and(f_eqs(iv_fs(M.pl_ti(p)), iv_fs(M.pl_ti(q))),
      Bool.and(F64.is_eq(M.pl_tx(p), M.pl_tx(q)), Bool.and(F64.is_eq(M.pl_ty(p), M.pl_ty(q)), F64.is_eq(M.pl_tz(p), M.pl_tz(q))))))

def loc_a(sm: Bool, +a: M.Body) -> M.Body:
  match sm:
    case True{}: M.Bd{M.bd_cells(a), M.bd_brep(a), M.bd_fns(a), M.pl_id(), M.bd_rv(a), M.bd_xb(a)}
    case False{}: a

def same_pl(+a: M.Body, +b: M.Body) -> Bool:
  pl_same(M.bd_pl(a), M.bd_pl(b))

def rel_loc(+sm: Bool, +a: M.Body, +b: M.Body) -> String:
  rel_pair(loc_a(sm, a), loc_a(sm, b))

def rel_s(ra: M.NR, rb: M.NR) -> String:
  match ra:
    case M.NR_err{k, d}: "error: node failed; nothing compared" ++ M.nr_why(k, d)
    case M.NR_ok{+a, fa}:
      match rb:
        case M.NR_err{k, d}: "error: node failed; nothing compared" ++ M.nr_why(k, d)
        case M.NR_ok{+b, fb}:
          Bool.pick(String, Bool.or(M.bd_open(a), M.bd_open(b)),
            "refused interf-needs-solid | interf | fix: thicken-open the shell to a solid first",
            cav_exact(a) ++ cav_exact(b) ++ rel_loc(same_pl(a, b), a, b))
