import Base
import ../base/num.bend as N
import ../base/par.bend as B
import ../c01/types.bend as V
import ./blob.bend as BL

type MO_P is Data:
  MO_P{ ok: Bool, p: V.Point }

type MO_F is Data:
  MO_F{ ok: Bool, a: Nat, b: Nat, c: Nat }

type MO_G is Data:
  MO_G{ ok: Bool, vs: List<&2, V.Point>, ts: List<&2, MO_F>, why: String }

type MO_R is Data:
  MO_R{ ok: Bool, s: String, nv: Nat, nt: Nat, why: String }

type MO_B is Data:
  MO_B{ ok: Bool, xs: List<&2, U32>, nv: Nat, nt: Nat, why: String }

type MO_LS is Data:
  MO_LS{ cur: List<&2, Char>, acc: List<&2, String> }

type MO_BY is Data:
  MO_BY{ xs: List<&2, U32>, n: U32 }

def mo_mkstr_go(cs: List<&2, Char>, +acc: String) -> String:
  match cs:
    case []: acc
    case h <> t: mo_mkstr_go(t, SCon{h, acc})

def mo_mkstr(+cs: List<&2, Char>) -> String:
  mo_mkstr_go(cs, "")

def mo_lines_nx3(+cr: Bool, h: Char, +cur: List<&2, Char>, +acc: List<&2, String>) -> MO_LS:
  match cr:
    case True{}: MO_LS{cur, acc}
    case False{}: MO_LS{h <> cur, acc}

def mo_lines_nx2(+nl: Bool, +cr: Bool, h: Char, +cur: List<&2, Char>, +acc: List<&2, String>) ->
    MO_LS:
  match nl:
    case True{}: MO_LS{[], mo_mkstr(cur) <> acc}
    case False{}: mo_lines_nx3(cr, h, cur, acc)

def mo_lines_nx(+c: U32, h: Char, +st: MO_LS) -> MO_LS:
  match st:
    case MO_LS{+cur, +acc}: mo_lines_nx2(U32.is_eq(c, 10), U32.is_eq(c, 13), h, cur, acc)

def mo_lines_end(+st: MO_LS) -> List<&2, String>:
  match st:
    case MO_LS{+cur, +acc}: List.reverse(&2, String, mo_mkstr(cur) <> acc)

def mo_lines_go(s: String, +st: MO_LS) -> List<&2, String>:
  match s:
    case SNil{}: mo_lines_end(st)
    case SCon{+h, t}: mo_lines_go(t, mo_lines_nx(N.chr_code(h), h, st))

def mo_lines(+s: String) -> List<&2, String>:
  mo_lines_go(s, MO_LS{[], []})

def mo_p_ok(+r: MO_P) -> Bool:
  MO_P{ok, p} = r
  ok

def mo_p_v(+r: MO_P) -> V.Point:
  MO_P{ok, p} = r
  p

def mo_f_ok(+r: MO_F) -> Bool:
  MO_F{ok, a, b, c} = r
  ok

def mo_f_a(+r: MO_F) -> Nat:
  MO_F{ok, a, b, c} = r
  a

def mo_f_b(+r: MO_F) -> Nat:
  MO_F{ok, a, b, c} = r
  b

def mo_f_c(+r: MO_F) -> Nat:
  MO_F{ok, a, b, c} = r
  c

def mo_head2(+c0: U32, +c1: U32) -> U64:
  Bool.pick(U64, Bool.and(U32.is_eq(c0, 118), U32.is_eq(c1, 32)), 1u64,
    Bool.pick(U64, Bool.and(U32.is_eq(c0, 102), U32.is_eq(c1, 32)), 2u64, 0u64))

def mo_head(+s: String) -> U64:
  match s:
    case SNil{}: 0u64
    case SCon{h, t}:
      match t:
        case SNil{}: 0u64
        case SCon{h2, r}: mo_head2(N.chr_code(h), N.chr_code(h2))

def mo_v3(mx: Maybe<&2, F64>, my: Maybe<&2, F64>, mz: Maybe<&2, F64>) -> MO_P:
  match mx:
    case None{}: MO_P{False{}, V.Pt{0.0f64, 0.0f64, 0.0f64}}
    case Some{x}:
      match my:
        case None{}: MO_P{False{}, V.Pt{0.0f64, 0.0f64, 0.0f64}}
        case Some{y}:
          match mz:
            case None{}: MO_P{False{}, V.Pt{0.0f64, 0.0f64, 0.0f64}}
            case Some{z}: MO_P{True{}, V.Pt{x, y, z}}

def mo_v4(+w: Bool, +fs: List<&2, String>) -> MO_P:
  match w:
    case False{}: MO_P{False{}, V.Pt{0.0f64, 0.0f64, 0.0f64}}
    case True{}: mo_v3(N.num(BL.fld(fs, 1n)), N.num(BL.fld(fs, 2n)), N.num(BL.fld(fs, 3n)))

def mo_v(+line: String) -> MO_P:
  +fs = BL.s_split(line, 32)
  mo_v4(Nat.is_eq(List.length(&2, String, fs), 4n), fs)

def mo_f3p(+w: Bool, +x: U64, +y: U64, +z: U64) -> MO_F:
  match w:
    case False{}: MO_F{False{}, 0n, 0n, 0n}
    case True{}: MO_F{True{}, Nat.sub(U64.to_nat(x), 1n), Nat.sub(U64.to_nat(y), 1n),
      Nat.sub(U64.to_nat(z), 1n)}

def mo_f3(mx: Maybe<&2, U64>, my: Maybe<&2, U64>, mz: Maybe<&2, U64>) -> MO_F:
  match mx:
    case None{}: MO_F{False{}, 0n, 0n, 0n}
    case Some{+x}:
      match my:
        case None{}: MO_F{False{}, 0n, 0n, 0n}
        case Some{+y}:
          match mz:
            case None{}: MO_F{False{}, 0n, 0n, 0n}
            case Some{+z}: mo_f3p(Bool.and(U64.is_le(1u64, x), Bool.and(U64.is_le(1u64, y),
              U64.is_le(1u64, z))), x, y, z)

def mo_f4(+w: Bool, +fs: List<&2, String>) -> MO_F:
  match w:
    case False{}: MO_F{False{}, 0n, 0n, 0n}
    case True{}: mo_f3(U64.read(BL.fld(fs, 1n)), U64.read(BL.fld(fs, 2n)), U64.read(BL.fld(fs, 3n)))

def mo_f(+line: String) -> MO_F:
  +fs = BL.s_split(line, 32)
  mo_f4(Nat.is_eq(List.length(&2, String, fs), 4n), fs)

def mo_nx_vt(+w: Bool, +r: MO_P, +ok: Bool, +vs: List<&2, V.Point>, +ts: List<&2, MO_F>,
    +why: String) -> MO_G:
  match w:
    case False{}: MO_G{False{}, vs, ts, "mesh-bad-vertex"}
    case True{}: MO_G{ok, mo_p_v(r) <> vs, ts, why}

def mo_nx_ft(+w: Bool, +r: MO_F, +ok: Bool, +vs: List<&2, V.Point>, +ts: List<&2, MO_F>,
    +why: String) -> MO_G:
  match w:
    case False{}: MO_G{False{}, vs, ts, "mesh-bad-face"}
    case True{}: MO_G{ok, vs, r <> ts, why}

def mo_nx_k(+k: U64, +h: String, +ok: Bool, +vs: List<&2, V.Point>, +ts: List<&2, MO_F>,
    +why: String) -> MO_G:
  match k:
    case 1u64:
      +r = mo_v(h)
      mo_nx_vt(mo_p_ok(r), r, ok, vs, ts, why)
    case 2u64:
      +r = mo_f(h)
      mo_nx_ft(mo_f_ok(r), r, ok, vs, ts, why)
    case _: MO_G{ok, vs, ts, why}

def mo_nx(+k: U64, +h: String, +st: MO_G) -> MO_G:
  match st:
    case MO_G{+ok, +vs, +ts, +why}: mo_nx_k(k, h, ok, vs, ts, why)

def mo_go(ls: List<&2, String>, +st: MO_G) -> MO_G:
  match ls:
    case []: st
    case +h <> t: mo_go(t, mo_nx(mo_head(h), h, st))

def mo_parse(+obj: String) -> MO_G:
  mo_go(mo_lines(obj), MO_G{True{}, [], [], ""})

def mo_max3(+a: Nat, +b: Nat, +c: Nat) -> Nat:
  Nat.max(a, Nat.max(b, c))

def mo_max_go(ts: List<&2, MO_F>, +m: Nat) -> Nat:
  match ts:
    case []: m
    case +h <> t: mo_max_go(t, mo_max3(mo_f_a(h), mo_f_b(h), mo_f_c(h)))

def mo_max(ts: List<&2, MO_F>) -> Nat:
  mo_max_go(ts, 0n)

def mo_fin_v3(+hix: Bool, +vs: List<&2, V.Point>, +ts: List<&2, MO_F>) -> MO_G:
  match hix:
    case False{}: MO_G{False{}, vs, ts, "mesh-index-out-of-range"}
    case True{}: MO_G{True{}, vs, ts, ""}

def mo_fin_v2(+hnt: Bool, +hix: Bool, +vs: List<&2, V.Point>, +ts: List<&2, MO_F>) -> MO_G:
  match hnt:
    case False{}: MO_G{False{}, vs, ts, "mesh-empty"}
    case True{}: mo_fin_v3(hix, vs, ts)

def mo_fin_v(+hnv: Bool, +hnt: Bool, +hix: Bool, +vs: List<&2, V.Point>, +ts: List<&2, MO_F>) ->
    MO_G:
  match hnv:
    case False{}: MO_G{False{}, vs, ts, "mesh-empty"}
    case True{}: mo_fin_v2(hnt, hix, vs, ts)

def mo_fin_t(+ok: Bool, +vs: List<&2, V.Point>, +ts: List<&2, MO_F>, +why: String) -> MO_G:
  match ok:
    case False{}: MO_G{False{}, vs, ts, why}
    case True{}: mo_fin_v(Nat.is_lt(0n, List.length(&2, V.Point, vs)),
      Nat.is_lt(0n, List.length(&2, MO_F, ts)),
      Nat.is_lt(mo_max(ts), List.length(&2, V.Point, vs)), vs, ts)

def mo_fin(+g: MO_G) -> MO_G:
  match g:
    case MO_G{+ok, +vs, +ts, +why}: mo_fin_t(ok, List.reverse(&2, V.Point, vs),
      List.reverse(&2, MO_F, ts), why)

def mo_mesh(+obj: String) -> MO_G:
  mo_fin(mo_parse(obj))

def mo_g_ok(+r: MO_G) -> Bool:
  MO_G{ok, vs, ts, why} = r
  ok

def mo_g_vs(+r: MO_G) -> List<&2, V.Point>:
  MO_G{ok, vs, ts, why} = r
  vs

def mo_g_ts(+r: MO_G) -> List<&2, MO_F>:
  MO_G{ok, vs, ts, why} = r
  ts

def mo_g_why(+r: MO_G) -> String:
  MO_G{ok, vs, ts, why} = r
  why

def mo_f3s(+p: V.Point) -> String:
  N.f_show(V.pt_x(p)) ++ " " ++ N.f_show(V.pt_y(p)) ++ " " ++ N.f_show(V.pt_z(p))

def mo_nr_l(+w: Bool, +nx: F64, +ny: F64, +nz: F64, +len: F64) -> V.Point:
  match w:
    case True{}: V.Pt{0.0f64, 0.0f64, 0.0f64}
    case False{}: V.Pt{F64.div(nx, len), F64.div(ny, len), F64.div(nz, len)}

def mo_nr(+a: V.Point, +b: V.Point, +c: V.Point) -> V.Point:
  +ux = F64.sub(V.pt_x(b), V.pt_x(a))
  +uy = F64.sub(V.pt_y(b), V.pt_y(a))
  +uz = F64.sub(V.pt_z(b), V.pt_z(a))
  +vx = F64.sub(V.pt_x(c), V.pt_x(a))
  +vy = F64.sub(V.pt_y(c), V.pt_y(a))
  +vz = F64.sub(V.pt_z(c), V.pt_z(a))
  +nx = F64.sub(F64.mul(uy, vz), F64.mul(uz, vy))
  +ny = F64.sub(F64.mul(uz, vx), F64.mul(ux, vz))
  +nz = F64.sub(F64.mul(ux, vy), F64.mul(uy, vx))
  +len = F64.sqrt(F64.add(F64.mul(nx, nx), F64.add(F64.mul(ny, ny), F64.mul(nz, nz))))
  mo_nr_l(F64.is_eq(len, 0.0f64), nx, ny, nz, len)

def mo_facet(+a: V.Point, +b: V.Point, +c: V.Point) -> String:
  " facet normal " ++ mo_f3s(mo_nr(a, b, c)) ++ "\n  outer loop\n   vertex " ++ mo_f3s(a) ++
    "\n   vertex " ++ mo_f3s(b) ++ "\n   vertex " ++ mo_f3s(c) ++ "\n  endloop\n endfacet\n"

def mo_ux(+i: Nat) -> U32:
  U32.from_nat(i)

def mo_stl_go(ts: List<&2, MO_F>, +tb: B.Tb<&2, V.Point>, +acc: List<&2, String>) ->
    List<&2, String>:
  match ts:
    case []: List.reverse(&2, String, acc)
    case +h <> t: mo_stl_go(t, tb, mo_facet(B.tb_get(V.Point, tb, mo_ux(mo_f_a(h))),
      B.tb_get(V.Point, tb, mo_ux(mo_f_b(h))), B.tb_get(V.Point, tb, mo_ux(mo_f_c(h)))) <> acc)

def mo_chunk_go(n: Nat, ts: List<&2, MO_F>, +tb: B.Tb<&2, V.Point>) -> String:
  match n:
    case 0n: ""
    case 1n+m:
      match ts:
        case []: ""
        case +h <> t: mo_facet(B.tb_get(V.Point, tb, mo_ux(mo_f_a(h))), B.tb_get(V.Point, tb, mo_ux(mo_f_b(h))), B.tb_get(V.Point, tb, mo_ux(mo_f_c(h)))) ++ mo_chunk_go(m, t, tb)

def mo_chunk_n() -> Nat:
  2048n

def mo_chunk(+ts: List<&2, MO_F>, +tb: B.Tb<&2, V.Point>) -> String:
  mo_chunk_go(mo_chunk_n(), ts, tb)

def mo_drop_go(n: Nat, ts: List<&2, MO_F>) -> List<&2, MO_F>:
  match n:
    case 0n: ts
    case 1n+m:
      match ts:
        case []: []
        case h <> t: mo_drop_go(m, t)

def mo_drop(+ts: List<&2, MO_F>) -> List<&2, MO_F>:
  mo_drop_go(mo_chunk_n(), ts)

def mo_tb(+vs: List<&2, V.Point>) -> B.Tb<&2, V.Point>:
  B.tb_of(V.Point, vs, V.Pt{0.0f64, 0.0f64, 0.0f64})

def mo_stl_of(+vs: List<&2, V.Point>, +ts: List<&2, MO_F>) -> String:
  "solid bendcad\n" ++ BL.jn(mo_stl_go(ts, B.tb_of(V.Point, vs, V.Pt{0.0f64, 0.0f64, 0.0f64}),
    []), "") ++ "endsolid bendcad\n"

def mo_stl_t(+w: Bool, +g: MO_G) -> MO_R:
  match w:
    case False{}: MO_R{False{}, "", 0n, 0n, mo_g_why(g)}
    case True{}: MO_R{True{}, mo_stl_of(mo_g_vs(g), mo_g_ts(g)),
      List.length(&2, V.Point, mo_g_vs(g)), List.length(&2, MO_F, mo_g_ts(g)), ""}

def mo_stl(+obj: String) -> MO_R:
  +g = mo_mesh(obj)
  mo_stl_t(mo_g_ok(g), g)

def mo_xml_v(+p: V.Point) -> String:
  "    <vertex x=\"" ++ N.f_show(V.pt_x(p)) ++ "\" y=\"" ++ N.f_show(V.pt_y(p)) ++ "\" z=\"" ++
    N.f_show(V.pt_z(p)) ++ "\" />\n"

def mo_xml_vs_go(ps: List<&2, V.Point>, +acc: List<&2, String>) -> List<&2, String>:
  match ps:
    case []: List.reverse(&2, String, acc)
    case h <> t: mo_xml_vs_go(t, mo_xml_v(h) <> acc)

def mo_xml_t(+f: MO_F) -> String:
  "    <triangle v1=\"" ++ Nat.show(mo_f_a(f)) ++ "\" v2=\"" ++ Nat.show(mo_f_b(f)) ++
    "\" v3=\"" ++ Nat.show(mo_f_c(f)) ++ "\" />\n"

def mo_xml_ts_go(ts: List<&2, MO_F>, +acc: List<&2, String>) -> List<&2, String>:
  match ts:
    case []: List.reverse(&2, String, acc)
    case h <> t: mo_xml_ts_go(t, mo_xml_t(h) <> acc)

def mo_xml_hd() -> String:
  "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<model unit=\"millimeter\" xml:lang=\"en-US\" xmlns=\"http://schemas.microsoft.com/3dmanufacturing/core/2015/02\">\n <resources>\n  <object id=\"1\" type=\"model\">\n   <mesh>\n    <vertices>\n"

def mo_xml_mid() -> String:
  "    </vertices>\n    <triangles>\n"

def mo_xml_ft() -> String:
  "    </triangles>\n   </mesh>\n  </object>\n </resources>\n <build>\n  <item objectid=\"1\" />\n </build>\n</model>\n"

def mo_xml_of(+vs: List<&2, V.Point>, +ts: List<&2, MO_F>) -> String:
  mo_xml_hd() ++ BL.jn(mo_xml_vs_go(vs, []), "") ++ mo_xml_mid() ++
    BL.jn(mo_xml_ts_go(ts, []), "") ++ mo_xml_ft()

def mo_by_xs(+r: MO_BY) -> List<&2, U32>:
  MO_BY{xs, n} = r
  xs

def mo_by_n(+r: MO_BY) -> U32:
  MO_BY{xs, n} = r
  n

def mo_bytes_go(s: String, +acc: List<&2, U32>, +n: U32) -> MO_BY:
  match s:
    case SNil{}: MO_BY{List.reverse(&2, U32, acc), n}
    case SCon{h, t}: mo_bytes_go(t, N.chr_code(h) <> acc, U32.add(n, 1))

def mo_bytes(+s: String) -> MO_BY:
  mo_bytes_go(s, [], 0)

def mo_crc_bit(+k: Nat, +crc: U32) -> U32:
  match k:
    case 0n: crc
    case 1n+j: mo_crc_bit(j, U32.xor(U32.shr(crc), U32.and(Bool.pick(U32,
      U32.is_eq(U32.and(crc, 1), 1), 4294967295, 0), 3988292384)))

def mo_crc_go(xs: List<&2, U32>, +crc: U32) -> U32:
  match xs:
    case []: U32.xor(crc, 4294967295)
    case +h <> t: mo_crc_go(t, mo_crc_bit(8n, U32.xor(crc, h)))

def mo_crc_nib(i: U32) -> U32:
  match i:
    case 0: 0
    case 1: 498536548
    case 2: 997073096
    case 3: 651767980
    case 4: 1994146192
    case 5: 1802195444
    case 6: 1303535960
    case 7: 1342533948
    case 8: 3988292384
    case 9: 4027552580
    case 10: 3604390888
    case 11: 3412177804
    case 12: 2607071920
    case 13: 2262029012
    case 14: 2685067896
    case _: 3183342108

def mo_crc_byte(+crc: U32, +b: U32) -> U32:
  +c1 = U32.xor(U32.div(crc, 16), mo_crc_nib(U32.and(U32.xor(crc, b), 15)))
  U32.xor(U32.div(c1, 16), mo_crc_nib(U32.and(U32.xor(c1, U32.div(b, 16)), 15)))

def mo_crc_step(xs: List<&2, U32>, +crc: U32) -> U32:
  match xs:
    case []: crc
    case +h <> t: mo_crc_step(t, mo_crc_byte(crc, h))

def mo_crc_chunks(cs: List<&2, List<&2, U32>>, +crc: U32) -> U32:
  match cs:
    case []: U32.xor(crc, 4294967295)
    case +c <> t: mo_crc_chunks(t, mo_crc_step(c, crc))

def mo_crc_fast(+xs: List<&2, U32>) -> U32:
  U32.xor(mo_crc_step(xs, 4294967295), 4294967295)

def mo_crc(+xs: List<&2, U32>) -> U32:
  mo_crc_fast(xs)

def mo_l2(+a: U32, +b: U32) -> List<&2, U32>:
  a <> b <> []

def mo_l4(+a: U32, +b: U32, +c: U32, +d: U32) -> List<&2, U32>:
  a <> b <> c <> d <> []

def mo_shr8(+u: U32) -> U32:
  U32.div(u, 256)

def mo_le16(+u: U32) -> List<&2, U32>:
  mo_l2(U32.and(u, 255), U32.and(mo_shr8(u), 255))

def mo_le32(+u: U32) -> List<&2, U32>:
  mo_l4(U32.and(u, 255), U32.and(mo_shr8(u), 255), U32.and(mo_shr8(mo_shr8(u)), 255),
    U32.and(mo_shr8(mo_shr8(mo_shr8(u))), 255))

def mo_len(+xs: List<&2, U32>) -> U32:
  U32.from_nat(List.length(&2, U32, xs))

def mo_ct() -> String:
  "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<Types xmlns=\"http://schemas.openxmlformats.org/package/2006/content-types\">\n <Default Extension=\"rels\" ContentType=\"application/vnd.openxmlformats-package.relationships+xml\" />\n <Default Extension=\"model\" ContentType=\"application/vnd.ms-package.3dmanufacturing-3dmodel+xml\" />\n</Types>\n"

def mo_rels() -> String:
  "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\">\n <Relationship Target=\"/3D/3dmodel.model\" Id=\"rel0\" Type=\"http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel\" />\n</Relationships>\n"

def mo_nm_ct() -> String:
  "[Content_Types].xml"

def mo_nm_rels() -> String:
  "_rels/.rels"

def mo_nm_model() -> String:
  "3D/3dmodel.model"

def mo_app(+a: List<&2, U32>, +b: List<&2, U32>) -> List<&2, U32>:
  List.append(&2, U32, a, b)

def mo_lh(+nm: List<&2, U32>, +nn: U32, +crc: U32, +sz: U32) -> List<&2, U32>:
  mo_app(mo_l4(80, 75, 3, 4), mo_app(mo_le16(20), mo_app(mo_le16(0), mo_app(mo_le16(0),
    mo_app(mo_le16(0), mo_app(mo_le16(33), mo_app(mo_le32(crc), mo_app(mo_le32(sz),
      mo_app(mo_le32(sz), mo_app(mo_le16(nn), mo_app(mo_le16(0), nm)))))))))))

def mo_ch(+nm: List<&2, U32>, +nn: U32, +crc: U32, +sz: U32, +off: U32) -> List<&2, U32>:
  mo_app(mo_l4(80, 75, 1, 2), mo_app(mo_le16(20), mo_app(mo_le16(20), mo_app(mo_le16(0),
    mo_app(mo_le16(0), mo_app(mo_le16(0), mo_app(mo_le16(33), mo_app(mo_le32(crc),
      mo_app(mo_le32(sz), mo_app(mo_le32(sz), mo_app(mo_le16(nn), mo_app(mo_le16(0),
        mo_app(mo_le16(0), mo_app(mo_le16(0), mo_app(mo_le16(0), mo_app(mo_le32(0),
          mo_app(mo_le32(off), nm)))))))))))))))))

def mo_eocd(+cdsz: U32, +cdoff: U32) -> List<&2, U32>:
  mo_app(mo_l4(80, 75, 5, 6), mo_app(mo_le16(0), mo_app(mo_le16(0), mo_app(mo_le16(3),
    mo_app(mo_le16(3), mo_app(mo_le32(cdsz), mo_app(mo_le32(cdoff), mo_le16(0))))))))

def mo_zip_of(+m1: MO_BY, +m2: MO_BY, +m3: MO_BY, +f1: MO_BY, +f2: MO_BY, +f3: MO_BY) ->
    List<&2, U32>:
  +cr1 = mo_crc_fast(mo_by_xs(f1))
  +cr2 = mo_crc_fast(mo_by_xs(f2))
  +cr3 = mo_crc_fast(mo_by_xs(f3))
  +h1 = mo_lh(mo_by_xs(m1), mo_by_n(m1), cr1, mo_by_n(f1))
  +o2 = U32.add(mo_len(h1), mo_by_n(f1))
  +h2 = mo_lh(mo_by_xs(m2), mo_by_n(m2), cr2, mo_by_n(f2))
  +o3 = U32.add(o2, U32.add(mo_len(h2), mo_by_n(f2)))
  +h3 = mo_lh(mo_by_xs(m3), mo_by_n(m3), cr3, mo_by_n(f3))
  +cdo = U32.add(o3, U32.add(mo_len(h3), mo_by_n(f3)))
  +c1 = mo_ch(mo_by_xs(m1), mo_by_n(m1), cr1, mo_by_n(f1), 0)
  +c2 = mo_ch(mo_by_xs(m2), mo_by_n(m2), cr2, mo_by_n(f2), o2)
  +c3 = mo_ch(mo_by_xs(m3), mo_by_n(m3), cr3, mo_by_n(f3), o3)
  +cdsz = U32.add(U32.add(mo_len(c1), mo_len(c2)), mo_len(c3))
  mo_app(h1, mo_app(mo_by_xs(f1), mo_app(h2, mo_app(mo_by_xs(f2), mo_app(h3,
    mo_app(mo_by_xs(f3), mo_app(c1, mo_app(c2, mo_app(c3, mo_eocd(cdsz, cdo))))))))))

def mo_r_ok(+r: MO_R) -> Bool:
  MO_R{ok, s, nv, nt, why} = r
  ok

def mo_r_s(+r: MO_R) -> String:
  MO_R{ok, s, nv, nt, why} = r
  s

def mo_r_nv(+r: MO_R) -> Nat:
  MO_R{ok, s, nv, nt, why} = r
  nv

def mo_r_nt(+r: MO_R) -> Nat:
  MO_R{ok, s, nv, nt, why} = r
  nt

def mo_r_why(+r: MO_R) -> String:
  MO_R{ok, s, nv, nt, why} = r
  why

def mo_b_ok(+r: MO_B) -> Bool:
  MO_B{ok, xs, nv, nt, why} = r
  ok

def mo_b_xs(+r: MO_B) -> List<&2, U32>:
  MO_B{ok, xs, nv, nt, why} = r
  xs

def mo_b_nv(+r: MO_B) -> Nat:
  MO_B{ok, xs, nv, nt, why} = r
  nv

def mo_b_nt(+r: MO_B) -> Nat:
  MO_B{ok, xs, nv, nt, why} = r
  nt

def mo_b_why(+r: MO_B) -> String:
  MO_B{ok, xs, nv, nt, why} = r
  why

def mo_threemf_t(+w: Bool, +g: MO_G) -> MO_B:
  match w:
    case False{}: MO_B{False{}, [], 0n, 0n, mo_g_why(g)}
    case True{}:
      +vs = mo_g_vs(g)
      +ts = mo_g_ts(g)
      MO_B{True{}, mo_zip_of(mo_bytes(mo_nm_ct()), mo_bytes(mo_nm_rels()), mo_bytes(mo_nm_model()),
        mo_bytes(mo_ct()), mo_bytes(mo_rels()), mo_bytes(mo_xml_of(vs, ts))),
        List.length(&2, V.Point, vs), List.length(&2, MO_F, ts), ""}

def mo_threemf(+obj: String) -> MO_B:
  +g = mo_mesh(obj)
  mo_threemf_t(mo_g_ok(g), g)

# --- Fast parallel direct STL, 3MF (chunked), and binary .bmesh emitters ---

type MO_VP is Data:
  MO_VP{ p: V.Point, s: String }

type MO_P1 is Data:
  MO_P1{ ch: List<&2, V.Point>, rest: List<&2, V.Point> }

type MO_F1 is Data:
  MO_F1{ ch: List<&2, MO_F>, rest: List<&2, MO_F> }

type MO_BS is Data:
  MO_BS{ chunks: List<&2, List<&2, MO_F>>, rest: List<&2, MO_F> }

type MO_BC is Data:
  MO_BC{ ok: Bool, chunks: List<&2, List<&2, U32>>, nv: Nat, nt: Nat, why: String }

def mo_bc_ok(+r: MO_BC) -> Bool:
  MO_BC{ok, cs, nv, nt, why} = r
  ok

def mo_bc_chunks(+r: MO_BC) -> List<&2, List<&2, U32>>:
  MO_BC{ok, cs, nv, nt, why} = r
  cs

def mo_bc_nv(+r: MO_BC) -> Nat:
  MO_BC{ok, cs, nv, nt, why} = r
  nv

def mo_bc_nt(+r: MO_BC) -> Nat:
  MO_BC{ok, cs, nv, nt, why} = r
  nt

def mo_bc_why(+r: MO_BC) -> String:
  MO_BC{ok, cs, nv, nt, why} = r
  why

def mo_vp_p(+v: MO_VP) -> V.Point:
  MO_VP{p, s} = v
  p

def mo_vp_s(+v: MO_VP) -> String:
  MO_VP{p, s} = v
  s

def mo_f3s_push(+p: V.Point, +tail: String) -> String:
  N.f_show(V.pt_x(p)) ++ (" " ++ (N.f_show(V.pt_y(p)) ++ (" " ++ (N.f_show(V.pt_z(p)) ++ tail))))

def mo_vp_one(+p: V.Point) -> MO_VP:
  MO_VP{p, "\n   vertex " ++ mo_f3s_push(p, "")}

def mo_vp_list(ps: List<&2, V.Point>, +acc: List<&2, MO_VP>) -> List<&2, MO_VP>:
  match ps:
    case []: List.reverse(&2, MO_VP, acc)
    case +h <> t: mo_vp_list(t, mo_vp_one(h) <> acc)

def mo_vp_chunk(u: U32, ps: List<&2, V.Point>) -> List<&2, MO_VP>:
  mo_vp_list(ps, [])

def mo_p1_ch(+r: MO_P1) -> List<&2, V.Point>:
  MO_P1{ch, rest} = r
  ch

def mo_p1_rest(+r: MO_P1) -> List<&2, V.Point>:
  MO_P1{ch, rest} = r
  rest

def mo_f1_ch(+r: MO_F1) -> List<&2, MO_F>:
  MO_F1{ch, rest} = r
  ch

def mo_f1_rest(+r: MO_F1) -> List<&2, MO_F>:
  MO_F1{ch, rest} = r
  rest

def mo_pt_take(n: Nat, xs: List<&2, V.Point>, +acc: List<&2, V.Point>) -> MO_P1:
  match n:
    case 0n: MO_P1{List.reverse(&2, V.Point, acc), xs}
    case 1n+m:
      match xs:
        case []: MO_P1{List.reverse(&2, V.Point, acc), []}
        case +h <> t: mo_pt_take(m, t, h <> acc)

def mo_pt_split_go(fuel: Nat, xs: List<&2, V.Point>, +sz: Nat, +acc: List<&2, List<&2, V.Point>>) -> List<&2, List<&2, V.Point>>:
  match fuel:
    case 0n: List.reverse(&2, List<&2, V.Point>, acc)
    case 1n+m:
      match xs:
        case []: List.reverse(&2, List<&2, V.Point>, acc)
        case +h <> t:
          +r = mo_pt_take(sz, h <> t, [])
          mo_pt_split_go(m, mo_p1_rest(r), sz, mo_p1_ch(r) <> acc)

def mo_pt_split(+xs: List<&2, V.Point>, +sz: Nat) -> List<&2, List<&2, V.Point>>:
  mo_pt_split_go(Nat.add(Nat.div(List.length(&2, V.Point, xs), sz), 2n), xs, sz, [])

def mo_rev_app_vp(rev: List<&2, MO_VP>, +tail: List<&2, MO_VP>) -> List<&2, MO_VP>:
  match rev:
    case []: tail
    case h <> t: mo_rev_app_vp(t, h <> tail)

def mo_vp_cat(cs: List<&2, List<&2, MO_VP>>, +acc: List<&2, MO_VP>) -> List<&2, MO_VP>:
  match cs:
    case []: List.reverse(&2, MO_VP, acc)
    case c <> t: mo_vp_cat(t, mo_rev_app_vp(c, acc))

def mo_vp_tb(+vs: List<&2, V.Point>) -> B.Tb<&2, MO_VP>:
  +pcs = mo_pt_split(vs, 512n)
  +vps = mo_vp_cat(B.pmap_g(~List<&2, V.Point>, ~U32, ~List<&2, MO_VP>, ~mo_vp_chunk, 1, 0, pcs), [])
  B.tb_of(MO_VP, vps, MO_VP{V.Pt{0.0f64, 0.0f64, 0.0f64}, "\n   vertex 0 0 0"})

def mo_facet_push(+a: MO_VP, +b: MO_VP, +c: MO_VP, +tail: String) -> String:
  " facet normal " ++ mo_f3s_push(mo_nr(mo_vp_p(a), mo_vp_p(b), mo_vp_p(c)),
    "\n  outer loop" ++ (mo_vp_s(a) ++ (mo_vp_s(b) ++ (mo_vp_s(c) ++ ("\n  endloop\n endfacet\n" ++ tail)))))

def mo_stl_ch_rev(ts: List<&2, MO_F>, +tb: B.Tb<&2, MO_VP>, +acc: String) -> String:
  match ts:
    case []: acc
    case +h <> t:
      +va = B.tb_get(MO_VP, tb, mo_ux(mo_f_a(h)))
      +vb = B.tb_get(MO_VP, tb, mo_ux(mo_f_b(h)))
      +vc = B.tb_get(MO_VP, tb, mo_ux(mo_f_c(h)))
      mo_stl_ch_rev(t, tb, mo_facet_push(va, vb, vc, acc))

def mo_stl_ch_f(tb: B.Tb<&2, MO_VP>, ts: List<&2, MO_F>) -> String:
  mo_stl_ch_rev(List.reverse(&2, MO_F, ts), tb, "")

def mo_f_take(n: Nat, xs: List<&2, MO_F>, +acc: List<&2, MO_F>) -> MO_F1:
  match n:
    case 0n: MO_F1{List.reverse(&2, MO_F, acc), xs}
    case 1n+m:
      match xs:
        case []: MO_F1{List.reverse(&2, MO_F, acc), []}
        case +h <> t: mo_f_take(m, t, h <> acc)

def mo_f_batch_go(k: Nat, xs: List<&2, MO_F>, +sz: Nat, +acc: List<&2, List<&2, MO_F>>) -> MO_BS:
  match k:
    case 0n: MO_BS{List.reverse(&2, List<&2, MO_F>, acc), xs}
    case 1n+m:
      match xs:
        case []: MO_BS{List.reverse(&2, List<&2, MO_F>, acc), []}
        case +h <> t:
          +r = mo_f_take(sz, h <> t, [])
          mo_f_batch_go(m, mo_f1_rest(r), sz, mo_f1_ch(r) <> acc)

def mo_stl_batch(+ts: List<&2, MO_F>) -> MO_BS:
  mo_f_batch_go(64n, ts, 512n, [])

def mo_bs_chunks(+b: MO_BS) -> List<&2, List<&2, MO_F>>:
  MO_BS{cs, rest} = b
  cs

def mo_bs_rest(+b: MO_BS) -> List<&2, MO_F>:
  MO_BS{cs, rest} = b
  rest

def mo_stl_fmt_batch(+cs: List<&2, List<&2, MO_F>>, +tb: B.Tb<&2, MO_VP>) -> List<&2, String>:
  B.pmap_g(~List<&2, MO_F>, ~B.Tb<&2, MO_VP>, ~String, ~mo_stl_ch_f, 1, tb, cs)

def mo_f_split(+xs: List<&2, MO_F>, +sz: Nat) -> List<&2, List<&2, MO_F>>:
  mo_bs_chunks(mo_f_batch_go(Nat.add(Nat.div(List.length(&2, MO_F, xs), sz), 2n), xs, sz, []))

def mo_xml_v_push(+p: V.Point, +tail: String) -> String:
  "    <vertex x=\"" ++ (N.f_show(V.pt_x(p)) ++ ("\" y=\"" ++ (N.f_show(V.pt_y(p)) ++ ("\" z=\"" ++ (N.f_show(V.pt_z(p)) ++ ("\" />\n" ++ tail))))))

def mo_xml_t_push(+f: MO_F, +tail: String) -> String:
  "    <triangle v1=\"" ++ (Nat.show(mo_f_a(f)) ++ ("\" v2=\"" ++ (Nat.show(mo_f_b(f)) ++ ("\" v3=\"" ++ (Nat.show(mo_f_c(f)) ++ ("\" />\n" ++ tail))))))

def mo_xml_vs_push(ps: List<&2, V.Point>, +acc: String) -> String:
  match ps:
    case []: acc
    case h <> t: mo_xml_vs_push(t, mo_xml_v_push(h, acc))

def mo_xml_ts_push(ts: List<&2, MO_F>, +acc: String) -> String:
  match ts:
    case []: acc
    case h <> t: mo_xml_ts_push(t, mo_xml_t_push(h, acc))

type MO_BYC is Data:
  MO_BYC{ xs: List<&2, U32>, n: U32, crc: U32 }

def mo_byc_xs(+r: MO_BYC) -> List<&2, U32>:
  MO_BYC{xs, n, crc} = r
  xs

def mo_byc_n(+r: MO_BYC) -> U32:
  MO_BYC{xs, n, crc} = r
  n

def mo_byc_crc(+r: MO_BYC) -> U32:
  MO_BYC{xs, n, crc} = r
  crc

def mo_bytes_crc_go(s: String, +acc: List<&2, U32>, +n: U32, +crc: U32) -> MO_BYC:
  match s:
    case SNil{}: MO_BYC{List.reverse(&2, U32, acc), n, U32.xor(crc, 4294967295)}
    case SCon{+h, t}:
      +b = N.chr_code(h)
      mo_bytes_crc_go(t, b <> acc, U32.add(n, 1), mo_crc_byte(crc, b))

def mo_bytes_crc(+s: String) -> MO_BYC:
  mo_bytes_crc_go(s, [], 0, 4294967295)

def mo_gf2_times(mat: List<&2, U32>, +vec: U32, +acc: U32) -> U32:
  match mat:
    case []: acc
    case +m <> t:
      mo_gf2_times(t, U32.shr(vec), U32.xor(acc, Bool.pick(U32, U32.is_eq(U32.and(vec, 1), 1), m, 0)))

def mo_gf2_sq_go(rows: List<&2, U32>, +mat: List<&2, U32>, +acc: List<&2, U32>) -> List<&2, U32>:
  match rows:
    case []: List.reverse(&2, U32, acc)
    case +r <> t: mo_gf2_sq_go(t, mat, mo_gf2_times(mat, r, 0) <> acc)

def mo_gf2_sq(+mat: List<&2, U32>) -> List<&2, U32>:
  mo_gf2_sq_go(mat, mat, [])

def mo_gf2_odd0() -> List<&2, U32>:
  [3988292384, 1, 2, 4, 8, 16, 32, 64, 128, 256, 512, 1024, 2048, 4096, 8192, 16384,
    32768, 65536, 131072, 262144, 524288, 1048576, 2097152, 4194304, 8388608, 16777216,
    33554432, 67108864, 134217728, 268435456, 536870912, 1073741824]

def mo_crc_comb_go(fuel: Nat, zero: Bool, +crc1: U32, +len2: U32, +mat: List<&2, U32>) -> U32:
  match fuel:
    case 0n: crc1
    case 1n+f:
      match zero:
        case True{}: crc1
        case False{}:
          +sq = mo_gf2_sq(mat)
          +c2 = Bool.pick(U32, U32.is_eq(U32.and(len2, 1), 1), mo_gf2_times(sq, crc1, 0), crc1)
          +l2 = U32.shr(len2)
          mo_crc_comb_go(f, U32.is_eq(l2, 0), c2, l2, sq)

def mo_crc_combine(+crc1: U32, +crc2: U32, +len2: U32, +m4: List<&2, U32>) -> U32:
  U32.xor(mo_crc_comb_go(32n, U32.is_eq(len2, 0), crc1, len2, m4), crc2)

def mo_bycs_crc(bs: List<&2, MO_BYC>, +acc: U32, +m4: List<&2, U32>) -> U32:
  match bs:
    case []: acc
    case +b <> t: mo_bycs_crc(t, mo_crc_combine(acc, mo_byc_crc(b), mo_byc_n(b), m4), m4)

def mo_bycs_len(bs: List<&2, MO_BYC>, +acc: U32) -> U32:
  match bs:
    case []: acc
    case +b <> t: mo_bycs_len(t, U32.add(acc, mo_byc_n(b)))

def mo_bycs_xs(bs: List<&2, MO_BYC>) -> List<&2, List<&2, U32>>:
  match bs:
    case []: []
    case b <> t: mo_byc_xs(b) <> mo_bycs_xs(t)

def mo_xml_vb_f(u: U32, ps: List<&2, V.Point>) -> MO_BYC:
  mo_bytes_crc(mo_xml_vs_push(List.reverse(&2, V.Point, ps), ""))

def mo_xml_tb_f(u: U32, ts: List<&2, MO_F>) -> MO_BYC:
  mo_bytes_crc(mo_xml_ts_push(List.reverse(&2, MO_F, ts), ""))

def mo_zip_chunks(+m1: MO_BY, +m2: MO_BY, +m3: MO_BY, +f1: MO_BY, +f2: MO_BY, +f3s: List<&2, MO_BYC>) -> List<&2, List<&2, U32>>:
  +m4 = mo_gf2_sq(mo_gf2_sq(mo_gf2_odd0()))
  +f3cs = mo_bycs_xs(f3s)
  +f3n = mo_bycs_len(f3s, 0)
  +cr1 = mo_crc_fast(mo_by_xs(f1))
  +cr2 = mo_crc_fast(mo_by_xs(f2))
  +cr3 = mo_bycs_crc(f3s, 0, m4)
  +h1 = mo_lh(mo_by_xs(m1), mo_by_n(m1), cr1, mo_by_n(f1))
  +o2 = U32.add(mo_len(h1), mo_by_n(f1))
  +h2 = mo_lh(mo_by_xs(m2), mo_by_n(m2), cr2, mo_by_n(f2))
  +o3 = U32.add(o2, U32.add(mo_len(h2), mo_by_n(f2)))
  +h3 = mo_lh(mo_by_xs(m3), mo_by_n(m3), cr3, f3n)
  +cdo = U32.add(o3, U32.add(mo_len(h3), f3n))
  +c1 = mo_ch(mo_by_xs(m1), mo_by_n(m1), cr1, mo_by_n(f1), 0)
  +c2 = mo_ch(mo_by_xs(m2), mo_by_n(m2), cr2, mo_by_n(f2), o2)
  +c3 = mo_ch(mo_by_xs(m3), mo_by_n(m3), cr3, f3n, o3)
  +cdsz = U32.add(U32.add(mo_len(c1), mo_len(c2)), mo_len(c3))
  h1 <> mo_by_xs(f1) <> h2 <> mo_by_xs(f2) <> h3 <> List.append(&2, List<&2, U32>, f3cs, [c1, c2, c3, mo_eocd(cdsz, cdo)])

def mo_threemf_g(+vs: List<&2, V.Point>, +ts: List<&2, MO_F>) -> MO_BC:
  +vbs = B.pmap_g(~List<&2, V.Point>, ~U32, ~MO_BYC, ~mo_xml_vb_f, 1, 0, mo_pt_split(vs, 512n))
  +tbs = B.pmap_g(~List<&2, MO_F>, ~U32, ~MO_BYC, ~mo_xml_tb_f, 1, 0, mo_f_split(ts, 1024n))
  +f3s = {mo_bytes_crc(mo_xml_hd()) <> List.append(&2, MO_BYC, vbs, mo_bytes_crc(mo_xml_mid()) <> List.append(&2, MO_BYC, tbs, [mo_bytes_crc(mo_xml_ft())])) : List<&2, MO_BYC>}
  MO_BC{True{}, mo_zip_chunks(mo_bytes(mo_nm_ct()), mo_bytes(mo_nm_rels()), mo_bytes(mo_nm_model()),
    mo_bytes(mo_ct()), mo_bytes(mo_rels()), f3s),
    List.length(&2, V.Point, vs), List.length(&2, MO_F, ts), ""}

def mo_le64_go(+w: U64, +tail: List<&2, U32>) -> List<&2, U32>:
  +w1 = U64.div(w, 256u64)
  +w2 = U64.div(w1, 256u64)
  +w3 = U64.div(w2, 256u64)
  +w4 = U64.div(w3, 256u64)
  +w5 = U64.div(w4, 256u64)
  +w6 = U64.div(w5, 256u64)
  +w7 = U64.div(w6, 256u64)
  U64.to_u32(U64.and(w, 255u64)) <> U64.to_u32(U64.and(w1, 255u64)) <>
    U64.to_u32(U64.and(w2, 255u64)) <> U64.to_u32(U64.and(w3, 255u64)) <>
    U64.to_u32(U64.and(w4, 255u64)) <> U64.to_u32(U64.and(w5, 255u64)) <>
    U64.to_u32(U64.and(w6, 255u64)) <> U64.to_u32(U64.and(w7, 255u64)) <> tail

def mo_le32_go(+u: U32, +tail: List<&2, U32>) -> List<&2, U32>:
  +u1 = U32.div(u, 256)
  +u2 = U32.div(u1, 256)
  +u3 = U32.div(u2, 256)
  U32.and(u, 255) <> U32.and(u1, 255) <> U32.and(u2, 255) <> U32.and(u3, 255) <> tail

def mo_bm_vs_rev(ps: List<&2, V.Point>, +acc: List<&2, U32>) -> List<&2, U32>:
  match ps:
    case []: acc
    case h <> t:
      V.Pt{+x, +y, +z} = h
      mo_bm_vs_rev(t, mo_le64_go(F64.bits(x), mo_le64_go(F64.bits(y), mo_le64_go(F64.bits(z), acc))))

def mo_bm_v_f(u: U32, ps: List<&2, V.Point>) -> List<&2, U32>:
  mo_bm_vs_rev(List.reverse(&2, V.Point, ps), [])

def mo_bm_ts_rev(ts: List<&2, MO_F>, +acc: List<&2, U32>) -> List<&2, U32>:
  match ts:
    case []: acc
    case h <> t:
      MO_F{ok, +a, +b, +c} = h
      mo_bm_ts_rev(t, mo_le32_go(U32.from_nat(a), mo_le32_go(U32.from_nat(b), mo_le32_go(U32.from_nat(c), acc))))

def mo_bm_t_f(u: U32, ts: List<&2, MO_F>) -> List<&2, U32>:
  mo_bm_ts_rev(List.reverse(&2, MO_F, ts), [])

def mo_bmesh_chunks(+vs: List<&2, V.Point>, +ts: List<&2, MO_F>) -> List<&2, List<&2, U32>>:
  +nv = List.length(&2, V.Point, vs)
  +nt = List.length(&2, MO_F, ts)
  +hdr = {66 <> 77 <> 83 <> 72 <> mo_le32_go(1, mo_le32_go(U32.from_nat(nv), mo_le32_go(U32.from_nat(nt), []))) : List<&2, U32>}
  +vcs = B.pmap_g(~List<&2, V.Point>, ~U32, ~List<&2, U32>, ~mo_bm_v_f, 1, 0, mo_pt_split(vs, 512n))
  +tcs = B.pmap_g(~List<&2, MO_F>, ~U32, ~List<&2, U32>, ~mo_bm_t_f, 1, 0, mo_f_split(ts, 1024n))
  hdr <> List.append(&2, List<&2, U32>, vcs, tcs)

# --- Zero-copy native ByteBuf exporters (100% byte-identical to String/List) ---

def mo_push_f_fin(ok: Bool, b: ByteBuf, +v: F64) -> ByteBuf:
  match ok:
    case True{}: ByteBuf.push_f64(b, v)
    case False{}: ByteBuf.push_str(b, N.f_show(v))

def mo_push_f_go(whole: Bool, b: ByteBuf, +n: U64, +v: F64) -> ByteBuf:
  match whole:
    case True{}: ByteBuf.push_u64(b, n)
    case False{}: mo_push_f_fin(F64.is_eq(v, v), b, v)

def mo_push_f(b: ByteBuf, +v: F64) -> ByteBuf:
  +n = F64.to_u64(v)
  mo_push_f_go(U64.is_eq(F64.bits(U64.to_f64(n)), F64.bits(v)), b, n, v)

def mo_f3_buf(b: ByteBuf, +p: V.Point) -> ByteBuf:
  mo_push_f(ByteBuf.push_u8(mo_push_f(ByteBuf.push_u8(mo_push_f(b, V.pt_x(p)), 32), V.pt_y(p)), 32), V.pt_z(p))

type MO_VPB is Data:
  MO_VPB{ p: V.Point, b: ByteBuf }

def mo_vpb_p(+v: MO_VPB) -> V.Point:
  MO_VPB{p, b} = v
  p

def mo_vpb_b(+v: MO_VPB) -> ByteBuf:
  MO_VPB{p, b} = v
  b

def mo_vpb_one(+p: V.Point) -> MO_VPB:
  MO_VPB{p, mo_f3_buf(ByteBuf.push_str(ByteBuf.with_cap(72), "\n   vertex "), p)}

def mo_vpb_list(ps: List<&2, V.Point>, +acc: List<&2, MO_VPB>) -> List<&2, MO_VPB>:
  match ps:
    case []: List.reverse(&2, MO_VPB, acc)
    case +h <> t: mo_vpb_list(t, mo_vpb_one(h) <> acc)

def mo_vpb_chunk(u: U32, ps: List<&2, V.Point>) -> List<&2, MO_VPB>:
  mo_vpb_list(ps, [])

def mo_rev_app_vpb(rev: List<&2, MO_VPB>, +tail: List<&2, MO_VPB>) -> List<&2, MO_VPB>:
  match rev:
    case []: tail
    case h <> t: mo_rev_app_vpb(t, h <> tail)

def mo_vpb_cat(cs: List<&2, List<&2, MO_VPB>>, +acc: List<&2, MO_VPB>) -> List<&2, MO_VPB>:
  match cs:
    case []: List.reverse(&2, MO_VPB, acc)
    case c <> t: mo_vpb_cat(t, mo_rev_app_vpb(c, acc))

def mo_vpb_tb(+vs: List<&2, V.Point>) -> B.Tb<&2, MO_VPB>:
  +pcs = mo_pt_split(vs, 512n)
  +vps = mo_vpb_cat(B.pmap_g(~List<&2, V.Point>, ~U32, ~List<&2, MO_VPB>, ~mo_vpb_chunk, 1, 0, pcs), [])
  B.tb_of(MO_VPB, vps, MO_VPB{V.Pt{0.0f64, 0.0f64, 0.0f64}, ByteBuf.push_str(ByteBuf.with_cap(20), "\n   vertex 0 0 0")})

def mo_facet_buf(b: ByteBuf, +va: MO_VPB, +vb: MO_VPB, +vc: MO_VPB) -> ByteBuf:
  +b1 = mo_f3_buf(ByteBuf.push_str(b, " facet normal "), mo_nr(mo_vpb_p(va), mo_vpb_p(vb), mo_vpb_p(vc)))
  +b2 = ByteBuf.append(ByteBuf.append(ByteBuf.append(ByteBuf.push_str(b1, "\n  outer loop"), mo_vpb_b(va)), mo_vpb_b(vb)), mo_vpb_b(vc))
  ByteBuf.push_str(b2, "\n  endloop\n endfacet\n")

def mo_stl_ch_buf_go(ts: List<&2, MO_F>, +tb: B.Tb<&2, MO_VPB>, acc: ByteBuf) -> ByteBuf:
  match ts:
    case []: acc
    case +h <> t:
      +va = B.tb_get(MO_VPB, tb, mo_ux(mo_f_a(h)))
      +vb = B.tb_get(MO_VPB, tb, mo_ux(mo_f_b(h)))
      +vc = B.tb_get(MO_VPB, tb, mo_ux(mo_f_c(h)))
      mo_stl_ch_buf_go(t, tb, mo_facet_buf(acc, va, vb, vc))

def mo_stl_ch_buf_f(tb: B.Tb<&2, MO_VPB>, ts: List<&2, MO_F>) -> ByteBuf:
  mo_stl_ch_buf_go(ts, tb, ByteBuf.with_cap(163840))

def mo_stl_fmt_buf_batch(+cs: List<&2, List<&2, MO_F>>, +tb: B.Tb<&2, MO_VPB>) -> List<&2, ByteBuf>:
  B.pmap_g(~List<&2, MO_F>, ~B.Tb<&2, MO_VPB>, ~ByteBuf, ~mo_stl_ch_buf_f, 1, tb, cs)

type MO_BBC is Data:
  MO_BBC{ b: ByteBuf, n: U32, crc: U32 }

type MO_BFB is Data:
  MO_BFB{ ok: Bool, bufs: List<&2, ByteBuf>, nv: Nat, nt: Nat, why: String }

def mo_bfb_ok(+r: MO_BFB) -> Bool:
  MO_BFB{ok, bufs, nv, nt, why} = r
  ok

def mo_bfb_bufs(+r: MO_BFB) -> List<&2, ByteBuf>:
  MO_BFB{ok, bufs, nv, nt, why} = r
  bufs

def mo_bfb_nv(+r: MO_BFB) -> Nat:
  MO_BFB{ok, bufs, nv, nt, why} = r
  nv

def mo_bfb_nt(+r: MO_BFB) -> Nat:
  MO_BFB{ok, bufs, nv, nt, why} = r
  nt

def mo_bfb_why(+r: MO_BFB) -> String:
  MO_BFB{ok, bufs, nv, nt, why} = r
  why

def mo_bbc_b(+r: MO_BBC) -> ByteBuf:
  MO_BBC{b, n, crc} = r
  b

def mo_bbc_n(+r: MO_BBC) -> U32:
  MO_BBC{b, n, crc} = r
  n

def mo_bbc_crc(+r: MO_BBC) -> U32:
  MO_BBC{b, n, crc} = r
  crc

def mo_bbc_of(+b: ByteBuf) -> MO_BBC:
  MO_BBC{b, ByteBuf.len(b), ByteBuf.crc32(b)}

def mo_bbc_str(+s: String) -> MO_BBC:
  mo_bbc_of(ByteBuf.push_str(ByteBuf.empty(), s))

def mo_xml_v_buf(b: ByteBuf, +p: V.Point) -> ByteBuf:
  +b1 = mo_push_f(ByteBuf.push_str(b, "    <vertex x=\""), V.pt_x(p))
  +b2 = mo_push_f(ByteBuf.push_str(b1, "\" y=\""), V.pt_y(p))
  +b3 = mo_push_f(ByteBuf.push_str(b2, "\" z=\""), V.pt_z(p))
  ByteBuf.push_str(b3, "\" />\n")

def mo_xml_vs_buf(ps: List<&2, V.Point>, acc: ByteBuf) -> ByteBuf:
  match ps:
    case []: acc
    case h <> t: mo_xml_vs_buf(t, mo_xml_v_buf(acc, h))

def mo_xml_vb_buf_f(u: U32, ps: List<&2, V.Point>) -> MO_BBC:
  mo_bbc_of(mo_xml_vs_buf(ps, ByteBuf.with_cap(40960)))

def mo_xml_t_buf(b: ByteBuf, +f: MO_F) -> ByteBuf:
  +b1 = ByteBuf.push_u64(ByteBuf.push_str(b, "    <triangle v1=\""), U64.from_nat(mo_f_a(f)))
  +b2 = ByteBuf.push_u64(ByteBuf.push_str(b1, "\" v2=\""), U64.from_nat(mo_f_b(f)))
  +b3 = ByteBuf.push_u64(ByteBuf.push_str(b2, "\" v3=\""), U64.from_nat(mo_f_c(f)))
  ByteBuf.push_str(b3, "\" />\n")

def mo_xml_ts_buf(ts: List<&2, MO_F>, acc: ByteBuf) -> ByteBuf:
  match ts:
    case []: acc
    case h <> t: mo_xml_ts_buf(t, mo_xml_t_buf(acc, h))

def mo_xml_tb_buf_f(u: U32, ts: List<&2, MO_F>) -> MO_BBC:
  mo_bbc_of(mo_xml_ts_buf(ts, ByteBuf.with_cap(65536)))

def mo_bbcs_crc(bs: List<&2, MO_BBC>, +acc: U32, +m4: List<&2, U32>) -> U32:
  match bs:
    case []: acc
    case +b <> t: mo_bbcs_crc(t, mo_crc_combine(acc, mo_bbc_crc(b), mo_bbc_n(b), m4), m4)

def mo_bbcs_len(bs: List<&2, MO_BBC>, +acc: U32) -> U32:
  match bs:
    case []: acc
    case +b <> t: mo_bbcs_len(t, U32.add(acc, mo_bbc_n(b)))

def mo_bbcs_bs(bs: List<&2, MO_BBC>) -> List<&2, ByteBuf>:
  match bs:
    case []: []
    case b <> t: mo_bbc_b(b) <> mo_bbcs_bs(t)

def mo_lh_buf(+nm: String, +nn: U32, +crc: U32, +sz: U32) -> ByteBuf:
  +b0 = ByteBuf.push_u32_le(ByteBuf.with_cap(64), 67324752)
  +b1 = ByteBuf.push_u16_le(ByteBuf.push_u16_le(ByteBuf.push_u16_le(ByteBuf.push_u16_le(ByteBuf.push_u16_le(b0, 20), 0), 0), 0), 33)
  +b2 = ByteBuf.push_u32_le(ByteBuf.push_u32_le(ByteBuf.push_u32_le(b1, crc), sz), sz)
  ByteBuf.push_str(ByteBuf.push_u16_le(ByteBuf.push_u16_le(b2, nn), 0), nm)

def mo_ch_buf(+nm: String, +nn: U32, +crc: U32, +sz: U32, +off: U32) -> ByteBuf:
  +b0 = ByteBuf.push_u32_le(ByteBuf.with_cap(80), 33639248)
  +b1 = ByteBuf.push_u16_le(ByteBuf.push_u16_le(ByteBuf.push_u16_le(ByteBuf.push_u16_le(ByteBuf.push_u16_le(ByteBuf.push_u16_le(b0, 20), 20), 0), 0), 0), 33)
  +b2 = ByteBuf.push_u32_le(ByteBuf.push_u32_le(ByteBuf.push_u32_le(b1, crc), sz), sz)
  +b3 = ByteBuf.push_u16_le(ByteBuf.push_u16_le(ByteBuf.push_u16_le(ByteBuf.push_u16_le(ByteBuf.push_u16_le(b2, nn), 0), 0), 0), 0)
  ByteBuf.push_str(ByteBuf.push_u32_le(ByteBuf.push_u32_le(b3, 0), off), nm)

def mo_eocd_buf(+cdsz: U32, +cdoff: U32) -> ByteBuf:
  +b0 = ByteBuf.push_u32_le(ByteBuf.with_cap(24), 101010256)
  +b1 = ByteBuf.push_u16_le(ByteBuf.push_u16_le(ByteBuf.push_u16_le(ByteBuf.push_u16_le(b0, 0), 0), 3), 3)
  ByteBuf.push_u16_le(ByteBuf.push_u32_le(ByteBuf.push_u32_le(b1, cdsz), cdoff), 0)

def mo_zip_bufs(+n1: String, +n2: String, +n3: String, +f1: MO_BBC, +f2: MO_BBC, +f3s: List<&2, MO_BBC>) -> List<&2, ByteBuf>:
  +m4 = mo_gf2_sq(mo_gf2_sq(mo_gf2_odd0()))
  +f3bs = mo_bbcs_bs(f3s)
  +f3n = mo_bbcs_len(f3s, 0)
  +cr1 = mo_bbc_crc(f1)
  +cr2 = mo_bbc_crc(f2)
  +cr3 = mo_bbcs_crc(f3s, 0, m4)
  +nn1 = U32.from_nat(String.length(n1))
  +nn2 = U32.from_nat(String.length(n2))
  +nn3 = U32.from_nat(String.length(n3))
  +h1 = mo_lh_buf(n1, nn1, cr1, mo_bbc_n(f1))
  +o2 = U32.add(ByteBuf.len(h1), mo_bbc_n(f1))
  +h2 = mo_lh_buf(n2, nn2, cr2, mo_bbc_n(f2))
  +o3 = U32.add(o2, U32.add(ByteBuf.len(h2), mo_bbc_n(f2)))
  +h3 = mo_lh_buf(n3, nn3, cr3, f3n)
  +cdo = U32.add(o3, U32.add(ByteBuf.len(h3), f3n))
  +c1 = mo_ch_buf(n1, nn1, cr1, mo_bbc_n(f1), 0)
  +c2 = mo_ch_buf(n2, nn2, cr2, mo_bbc_n(f2), o2)
  +c3 = mo_ch_buf(n3, nn3, cr3, f3n, o3)
  +cdsz = U32.add(U32.add(ByteBuf.len(c1), ByteBuf.len(c2)), ByteBuf.len(c3))
  h1 <> mo_bbc_b(f1) <> h2 <> mo_bbc_b(f2) <> h3 <> List.append(&2, ByteBuf, f3bs, [c1, c2, c3, mo_eocd_buf(cdsz, cdo)])

def mo_threemf_buf(+vs: List<&2, V.Point>, +ts: List<&2, MO_F>) -> MO_BFB:
  +vbs = B.pmap_g(~List<&2, V.Point>, ~U32, ~MO_BBC, ~mo_xml_vb_buf_f, 1, 0, mo_pt_split(vs, 512n))
  +tbs = B.pmap_g(~List<&2, MO_F>, ~U32, ~MO_BBC, ~mo_xml_tb_buf_f, 1, 0, mo_f_split(ts, 1024n))
  +f3s = {mo_bbc_str(mo_xml_hd()) <> List.append(&2, MO_BBC, vbs, mo_bbc_str(mo_xml_mid()) <> List.append(&2, MO_BBC, tbs, [mo_bbc_str(mo_xml_ft())])) : List<&2, MO_BBC>}
  MO_BFB{True{}, mo_zip_bufs(mo_nm_ct(), mo_nm_rels(), mo_nm_model(),
    mo_bbc_str(mo_ct()), mo_bbc_str(mo_rels()), f3s),
    List.length(&2, V.Point, vs), List.length(&2, MO_F, ts), ""}

def mo_bm_vs_buf(ps: List<&2, V.Point>, acc: ByteBuf) -> ByteBuf:
  match ps:
    case []: acc
    case h <> t:
      V.Pt{+x, +y, +z} = h
      mo_bm_vs_buf(t, ByteBuf.push_f64_le(ByteBuf.push_f64_le(ByteBuf.push_f64_le(acc, x), y), z))

def mo_bm_v_buf_f(u: U32, ps: List<&2, V.Point>) -> ByteBuf:
  mo_bm_vs_buf(ps, ByteBuf.with_cap(12288))

def mo_bm_ts_buf(ts: List<&2, MO_F>, acc: ByteBuf) -> ByteBuf:
  match ts:
    case []: acc
    case h <> t:
      MO_F{ok, +a, +b, +c} = h
      mo_bm_ts_buf(t, ByteBuf.push_u32_le(ByteBuf.push_u32_le(ByteBuf.push_u32_le(acc, U32.from_nat(a)), U32.from_nat(b)), U32.from_nat(c)))

def mo_bm_t_buf_f(u: U32, ts: List<&2, MO_F>) -> ByteBuf:
  mo_bm_ts_buf(ts, ByteBuf.with_cap(12288))

def mo_bmesh_bufs(+vs: List<&2, V.Point>, +ts: List<&2, MO_F>) -> List<&2, ByteBuf>:
  +nv = List.length(&2, V.Point, vs)
  +nt = List.length(&2, MO_F, ts)
  +hdr = ByteBuf.push_u32_le(ByteBuf.push_u32_le(ByteBuf.push_u32_le(ByteBuf.push_str(ByteBuf.with_cap(16), "BMSH"), 1), U32.from_nat(nv)), U32.from_nat(nt))
  +vcs = B.pmap_g(~List<&2, V.Point>, ~U32, ~ByteBuf, ~mo_bm_v_buf_f, 1, 0, mo_pt_split(vs, 512n))
  +tcs = B.pmap_g(~List<&2, MO_F>, ~U32, ~ByteBuf, ~mo_bm_t_buf_f, 1, 0, mo_f_split(ts, 1024n))
  hdr <> List.append(&2, ByteBuf, vcs, tcs)
