import Base
import ../base/num.bend as N

type Fa is Data:
  Fa{ m: String, v: List<&2, F64> }

def fas() -> List<&2, Fa>:
  [Fa{"M1.6", [1.6f64, 0.35f64, 1.7f64, 1.8f64, 2.0f64, 1.25f64, 3.14f64, 1.6f64, 3.5f64, 1.8f64, F64.nan(), F64.nan(), F64.nan(), 3.2f64, 1.5f64, 0.7f64, 15.0f64]},
   Fa{"M2", [2.0f64, 0.4f64, 2.2f64, 2.4f64, 2.6f64, 1.6f64, 3.98f64, 2.0f64, 4.4f64, 2.2f64, F64.nan(), F64.nan(), F64.nan(), 4.0f64, 1.5f64, 1.0f64, 16.0f64]},
   Fa{"M2.5", [2.5f64, 0.45f64, 2.7f64, 2.9f64, 3.1f64, 2.05f64, 4.68f64, 2.5f64, 5.5f64, 3.0f64, F64.nan(), F64.nan(), F64.nan(), 5.0f64, 2.0f64, 1.1f64, 17.0f64]},
   Fa{"M3", [3.0f64, 0.5f64, 3.2f64, 3.4f64, 3.6f64, 2.5f64, 5.68f64, 3.0f64, 6.5f64, 3.5f64, 6.72f64, 1.86f64, 6.94f64, 5.5f64, 2.5f64, 1.3f64, 18.0f64]},
   Fa{"M4", [4.0f64, 0.7f64, 4.3f64, 4.5f64, 4.8f64, 3.3f64, 7.22f64, 4.0f64, 8.0f64, 4.8f64, 8.96f64, 2.48f64, 9.18f64, 7.0f64, 3.0f64, 2.0f64, 20.0f64]},
   Fa{"M5", [5.0f64, 0.8f64, 5.3f64, 5.5f64, 5.8f64, 4.2f64, 8.72f64, 5.0f64, 10.0f64, 5.8f64, 11.2f64, 3.1f64, 11.47f64, 8.0f64, 4.0f64, 2.5f64, 22.0f64]},
   Fa{"M6", [6.0f64, 1.0f64, 6.4f64, 6.6f64, 7.0f64, 5.0f64, 10.22f64, 6.0f64, 11.0f64, 6.8f64, 13.44f64, 3.72f64, 13.71f64, 10.0f64, 5.0f64, 3.0f64, 24.0f64]},
   Fa{"M8", [8.0f64, 1.25f64, 8.4f64, 9.0f64, 10.0f64, 6.8f64, 13.27f64, 8.0f64, 15.0f64, 8.8f64, 17.92f64, 4.96f64, 18.25f64, 13.0f64, 6.0f64, 4.0f64, 28.0f64]},
   Fa{"M10", [10.0f64, 1.5f64, 10.5f64, 11.0f64, 12.0f64, 8.5f64, 16.27f64, 10.0f64, 18.0f64, 10.8f64, 22.4f64, 6.2f64, 22.73f64, 16.0f64, 8.0f64, 5.0f64, 32.0f64]},
   Fa{"M12", [12.0f64, 1.75f64, 13.0f64, 13.5f64, 14.5f64, 10.2f64, 18.27f64, 12.0f64, 20.0f64, 12.8f64, 26.88f64, 7.44f64, 27.21f64, 18.0f64, 10.0f64, 6.0f64, 36.0f64]},
   Fa{"M16", [16.0f64, 2.0f64, 17.0f64, 17.5f64, 18.5f64, 14.0f64, 24.0f64, 16.0f64, 26.0f64, 16.8f64, 33.6f64, 8.8f64, 33.99f64, 24.0f64, 14.0f64, 8.0f64, 44.0f64]},
   Fa{"M20", [20.0f64, 2.5f64, 21.0f64, 22.0f64, 24.0f64, 17.5f64, 30.33f64, 20.0f64, 33.0f64, 21.0f64, 40.32f64, 10.16f64, 40.71f64, 30.0f64, 17.0f64, 10.0f64, 52.0f64]}]

def fa_hit(h: Fa, +m: String) -> Bool:
  Fa{+hm, +hv} = h
  String.eq(hm, m)

def fa_go_zz(xs: List<&2, Fa>, done: Bool, +acc: Fa, +m: String) -> Fa:
  match xs:
    case []: acc
    case +h <> +t:
      match done:
        case True{}: acc
        case False{}:
          +hit = fa_hit(h, m)
          fa_go_zz(t, hit, Bool.pick(Fa, hit, h, acc), m)

def fa_go(xs: List<&2, Fa>, +m: String) -> Fa:
  fa_go_zz(xs, False{}, Fa{"", []}, m)

def fa(+m: String) -> Fa:
  fa_go(fas(), m)

def fa_m(+a: Fa) -> String:
  Fa{+k, v} = a
  k

def fa_ok(+m: String) -> Bool:
  Bool.not(String.is_empty(fa_m(fa(m))))

def fv_go(xs: List<&2, F64>, +i: Nat) -> F64:
  match xs:
    case []: F64.nan()
    case +h <> +t:
      match i:
        case 0n: h
        case 1n+j: fv_go(t, j)

def fv(+a: Fa, +i: Nat) -> F64:
  Fa{m, +v} = a
  fv_go(v, i)

def d(+m: String) -> F64:
  fv(fa(m), 0n)

def p(+m: String) -> F64:
  fv(fa(m), 1n)

def clear_fine(+m: String) -> F64:
  fv(fa(m), 2n)

def clear_medium(+m: String) -> F64:
  fv(fa(m), 3n)

def clear_coarse(+m: String) -> F64:
  fv(fa(m), 4n)

def tap_drill(+m: String) -> F64:
  fv(fa(m), 5n)

def shcs_dk(+m: String) -> F64:
  fv(fa(m), 6n)

def shcs_k(+m: String) -> F64:
  fv(fa(m), 7n)

def cbore_d(+m: String) -> F64:
  fv(fa(m), 8n)

def cbore_t(+m: String) -> F64:
  fv(fa(m), 9n)

def csk_dk(+m: String) -> F64:
  fv(fa(m), 10n)

def csk_k(+m: String) -> F64:
  fv(fa(m), 11n)

def csk_d(+m: String) -> F64:
  fv(fa(m), 12n)

def hex_af(+m: String) -> F64:
  fv(fa(m), 13n)

def shcs_s(+m: String) -> F64:
  fv(fa(m), 14n)

def shcs_t(+m: String) -> F64:
  fv(fa(m), 15n)

def shcs_b(+m: String) -> F64:
  fv(fa(m), 16n)

def sizes() -> String:
  "M1.6 M2 M2.5 M3 M4 M5 M6 M8 M10 M12 M16 M20"

def sw_go(xs: List<&2, Fa>, +i: Nat) -> String:
  match xs:
    case []: ""
    case +h <> +t:
      Fa{+hm, +hv} = h
      +r = sw_go(t, i)
      +v = fv_go(hv, i)
      Bool.pick(String, F64.is_eq(v, v), Bool.pick(String, String.is_empty(r), hm, hm ++ " " ++ r), r)

def sizes_with(+i: Nat) -> String:
  sw_go(fas(), i)

def cite(+t: String) -> String:
  Bool.pick(String, String.eq(t, "clear"), "ISO 273:1979 clearance holes, fine H12 / medium H13 / coarse H14 | source: engineersbible.com/counterbore-socket-iso (ISO 273 series columns)", Bool.pick(String, String.eq(t, "tap"), "HSS machine taps, DIN 371 / DIN 376 shank, metric coarse thread: nominal band [d_lo, d_hi], rated thread depth as a multiple of the nominal diameter for through holes (kt, 0 = no through-hole tap held) and blind holes (kb) | source: Hoffmann Group: HOLEX Clever Tap Form B 131265 (spiral point, M3 to M24, through holes to 3xD, blind holes to 2xD), hoffmann-group.com/US/en/hus/p/131265-M3; GARANT machine tap 134200 (M2 to M10, blind holes to 3xD), hoffmann-group.com/US/en/hus/p/134200-M3", Bool.pick(String, String.eq(t, "shcs"), "ISO 4762 hexagon socket head cap screw: dk max (knurled head), k max, socket s nominal, socket depth t min and thread length b (reference) | source: westfieldfasteners.co.uk/Standards/ScrewBolt-SHCap-M.html", Bool.pick(String, String.eq(t, "cbore"), "DIN 974-1:2008 counterbore diameter for ISO 4762 without washer; depth k + allowance | source: engineersbible.com/counterbore-socket-iso", Bool.pick(String, String.eq(t, "cskh"), "ISO 10642 hexagon socket countersunk head screw, dk theoretical max and k max, 90 degree head | source: westfieldfasteners.co.uk/Standards/ScrewBolt-SHCsk-M.html", Bool.pick(String, String.eq(t, "csk"), "DIN 74 form F / ISO 15065 90 degree countersink for ISO 10642 | source: engineersbible.com countersunk-iso table, reproduced at xometry.com/resources/machining/what-are-countersink-holes", Bool.pick(String, String.eq(t, "hex"), "ISO 4032 hexagon nut width across flats s (ISO 272) | source: ISO 4032 s nominal", Bool.pick(String, String.eq(t, "ring_shaft"), "DIN 471:2011 retaining rings for shafts, normal type: ring s, groove diameter d2, groove width m, edge margin n min | source: fasten.it/en/Norms/Norm/DIN 471 (the d1 = 3 width is printed 05 there; read as 0.5)", Bool.pick(String, String.eq(t, "ring_bore"), "DIN 472:2011 retaining rings for bores, normal type: ring s, groove diameter d2, groove width m, edge margin n min | source: fasten.it/en/Norms/Norm/DIN 472", Bool.pick(String, String.eq(t, "key"), "DIN 6885-1 parallel keys and keyways: shaft diameter over d_lo up to d_hi, key b x h, shaft keyway depth t1, hub keyway depth t2 | source: fasten.it/en/norms/norm/din_6885-1 (1968 table)", Bool.pick(String, String.eq(t, "drill"), "ISO 235 / DIN 338 RN / BS 328 parallel shank jobber drills, 118 degree point: diameter band (d_lo, d_hi] and flute length l2; the metric series is every 0.1 mm from 1.0 to 13.9 and every 0.25 mm from 14.0 to 16.0 | source: Dormer A002 catalogue page (DIN 338 RN / BS 328 / ISO 235), static.chipdip.ru/lib/996/DOC027996834.pdf, every listed size from 1.00 to 16.00 mm; series steps after BS 328 as summarised at en.wikipedia.org/wiki/Drill_bit_sizes", Bool.pick(String, String.eq(t, "endmill"), "solid carbide flat end mill, dimensions after DIN 6527 L: cutter diameter dc, cutting edge length lc, overall length l1, shank diameter ds | source: Hoffmann Group HOLEX article 202277 (one product page per diameter), hoffmann-group.com/US/en/hus/p/202277-<dc>", Bool.pick(String, String.eq(t, "csink"), "DIN 335 C 90 degree HSS countersink: outer diameter d1 and shank ds; a countersink cuts any 90 degree seat up to d1 | source: PFERD HSS countersink DIN 335 C 90 degree range, br.pferd.com/en/hss-countersink-din-335-c-90 (items 25202100 to 25202121)", Bool.pick(String, String.eq(t, "groove_insert"), "DIN 471 external partial-profile grooving insert, groove width m (H13), one insert per width; a wider groove takes several plunges of the widest insert that fits | source: Hoffmann Group GARANT 271005 (DIN 471 external, widths 0.5, 0.7, 0.8, 0.9, 1.1, 1.3, 1.6, 1.85, 2.15, 2.65), hoffmann-group.com/p/271005", Bool.pick(String, String.eq(t, "thread_insert"), "16ER ISO metric full-profile external threading insert, 60 degree, one insert per pitch p | source: shop.butlerbros.com 16ER ... ISO listings (pitches 0.70, 0.75, 0.80, 1.00, 1.50, 1.75, 3.00); kramp.com Huvema DSW16ERISO series, 1.00 to 3.00 in 0.25 steps", Bool.pick(String, String.eq(t, "endmill_reach"), "solid carbide flat end mill with a neck: cutter diameter dc, cutting edge length lc, usable length l1 (reach under the neck), neck diameter d1, shank ds, machining group grp (1 = N non-ferrous and O other only, 2 = P steel, M stainless, K cast iron); the neck is narrower than the cutter, so a wall or floor down to l1 is cut in axial steps of at most lc | source: Hoffmann Group GARANT 202247 (solid carbide MTC end mill, long reach, uncoated, N/O), hoffmann-group.com/US/en/hus/p/202247-<dc>; GARANT Master Steel SlotMachine 205556 (TiAlN, long neck, P/M/K), hoffmann-group.com/US/en/hus/p/205556-<dc>; dc, lc, D1 and L1 read from each product page", Bool.pick(String, String.eq(t, "bore_bar"), "steel boring bar A..SCLCR 95 degree for CC.. inserts, helical flutes: shank diameter ds, minimum bore dmin, overall length l, head length l1 | source: Hoffmann Group GARANT Master Turn 260030 (A08H, A10K, A12L SCLCR06; A16Q, A20R SCLCR09; A25R SCLCR12), hoffmann-group.com/GR/el/pangakis/p/260030-<ds>%402F<insert>; Hole diameter min. D1 from each product page", Bool.pick(String, String.eq(t, "bar_overhang"), "maximum tool overhang of a steel boring bar as a multiple of the bar diameter BD, for turning, grooving and threading | source: Sandvik Coromant, General turning: tool set-up, sandvik.coromant.com/en-gb/knowledge/general-turning/tool-set-up (steel bars 4 x BD turning, 3 x BD grooving and threading; carbide 6 and 5 and damped 7 to 14 are not held)", Bool.pick(String, String.eq(t, "igroove_insert"), "solid carbide micro grooving insert, internal, square profile: minimum bore dmin, insert width w, maximum radial cutting depth ap, usable length l1 from the bore mouth | source: Hoffmann Group GARANT 270314 4,2/1 (micro grooving insert, internal, right-hand, L1 = 20 mm), hoffmann-group.com/US/en/hus/p/270314-4%2C2@2F1", Bool.pick(String, String.eq(t, "fgroove_tool"), "axial (face) grooving cutting head: smallest and largest groove diameter of the first plunge d1 and d2, insert width w, maximum groove depth tmax; a wider groove takes several plunges | source: Hoffmann Group GARANT 273823 (Schneidentraeger konkav fuer Planeinstich, links), hoffmann-group.com/p/273823-<d1>%402F<d2>, variants 26/41, 38/55, 52/72, 67/100 and 90/130 read from their product pages", Bool.pick(String, String.eq(t, "slitting_saw"), "HSS metal slitting saw, fine teeth (DIN 1837, tooth form A): diameter d, thickness t (the kerf), arbor bore, maximum cutting depth cut (radial reach past the arbor collar); a slot whose walls stand t or more apart and that opens to a setup in its own plane is sawn on a spindle square to its walls, in passes of t | source: Hoffmann Group (Re-Bo) metal circular saw blade fine, uncoated, family 175000 (DIN 1837), hoffmann-group.com/US/en/hus/p/175000-<d>X<t>: Diameter of mounting hole D3 and Maximum cutting depth read from the 40X1, 50X1, 63X1, 63X2,5, 80X1 and 100X1 product pages; only those six are held", Bool.pick(String, String.eq(t, "tap_long"), "HSS-E-PM machine tap, extra long, for through holes in aluminium and non-ferrous alloys only (ISO 513 group N): nominal band [d_lo, d_hi] and rated thread depth as a multiple of the nominal diameter for through holes (kt); the core hole is the standard tap drill | source: Hoffmann Group GARANT Master Tap Alu machine tap extra long, DLC, 131115 (M3 to M20, through hole, to depth 4 x D, machining group N; M3: core hole 2.5, usable length L1 12 mm), hoffmann-group.com/US/en/hus/p/131115-M3 (read 2026-11-27)", Bool.pick(String, String.eq(t, "nema_flange"), "NEMA ICS 16-2001 Table 4, mounting flanges of inch-dimension step motors: frame, bolt circle M of the C flange (tapped holes), pilot diameter N max and its lower deviation, maximum flange P, pilot depth T min and max, and the major diameter of the C flange's tapped thread (UNC 4-40 for frame 17, 8-32 for frame 23), in inches; four holes on M at 45 degrees to the flats | source: engineersedge.com/motors/stepper_motor_size_dimensions_table_14794.htm (NEMA ICS 16 Table 4); pilot depth T from aspina-group.com/en/learning-zone/columns/what-is/034 (NEMA ICS 16-2001 Tables 2 and 4); UNC #4 and #8 major diameters 0.112 and 0.164 in (ASME B1.1)", Bool.pick(String, String.eq(t, "iso898_1"), "ISO 898-1 property classes of steel bolts and screws: class, minimum tensile strength Rm and minimum 0.2 % proof strength Rp0.2 in MPa (8.8 for d up to 16 mm) | source: TR Fastenings knowledge base, 'Steel screws and bolts ISO 898-1 EN 20898-1, mechanical properties', trfastenings.com/knowledge-base/metric-screws/screws-and-bolts-mechanical-properties (read 2026-11-27)", Bool.pick(String, String.eq(t, "c45_normalized"), "C45 (1.0503) normalized (+N) to EN 10083-2: section band (t_lo, t_hi] in mm, minimum tensile strength Rm and minimum yield ReH in MPa | source: Applus Laboratories materials portal, datasheet C45 / 1.0503 (citing DIN EN 10083-2:1996), appluslaboratories.com/materials-portal/datasheet/c45-1-0503 (read 2026-11-27); the 2006 edition was not read", Bool.pick(String, String.eq(t, "clamp_basis"), "ASSUMED clamp-joint factors, not read from a standard: thread friction mu_G 0.12 and head friction mu_K 0.12 (lightly oiled steel screws), clamp-to-shaft friction mu 0.10 (low end for steel on steel), torque-wrench scatter alpha_A 1.6, assembly utilisation nu 0.9 of the proof strength | source: assumed values, labelled in every result; the preload and torque formulas are the textbook combined-stress and thread-torque relations", Bool.pick(String, String.eq(t, "shaft_flat"), "MISUMI rotary shafts E-SFHRT (one end tapped, D tolerance h8): set-screw flat alteration FC, flat depth H from the shaft surface by shaft diameter band (d_lo, d_hi] in mm; the catalog states no tolerance on H; FC is not offered on D2 and D2.5 | source: MISUMI Economy Series e-catalog 2025 (Thailand), Rotary Shafts pp. 06-041/06-042, th.c.misumi-ec.com/book/THA_EconomySeries_e-catalog2025/files/basic-html/page628.html and page629.html (read 2026-11-28): FC 'Add set screw flats' table D 3~5 H 0.5, 6~17 H 1, 18~40 H 2, 50 H 3; E-SFHRT D h8", Bool.pick(String, String.eq(t, "heatset_insert"), "Brass heat-set threaded insert for 3D-printed thermoplastics, non-flanged: thread d, insert outer diameter max, pilot hole diameter and its plus tolerance (minus 0), insert length; the hole depth must hold the insert length | source: Accu, 'Threaded Heat-Set Insert Pilot Hole Size Charts for 3D Printing', Heat-Set Inserts Pilot Hole Chart (M3 non-flanged: outer diameter max 4.4, pilot hole 4.0 -0/+0.1), accu-components.com/p/488-threaded-insert-hole-size-charts-for-3d-printing-pla-petg-resin (read 2026-11-28); length 5.7 of the ruthex RX-M3x5.7 insert, 3djake.com/ruthex/threaded-insert-m3-100-pieces (listing title M3x5.7)", Bool.pick(String, String.eq(t, "as568_face"), "AS568 O-ring sizes, 200 series (0.139 in cross section), face-seal glands: dash number, cross section and its +/- tolerance, O-ring inside diameter and its tolerance, gland inside diameter D for internal vacuum and gland outside diameter E for internal pressure with their tolerances, in inches as published; the kernel converts at 25.4 mm/in | source: Marco Rubber and Plastics, marcorubber.com/o-ring-groove-design-face-seal.htm, tables 'Face Seal O-Ring Gland Width and Depth Default Recommendations' and 'Face Seal O-Ring Gland Diameter Default Recommendations' (read 2026-11-28)", Bool.pick(String, String.eq(t, "face_gland"), "Face-seal O-ring gland default recommendation by AS568 series: series (dash number hundreds), cross section and tolerance, gland width and tolerance, gland depth and tolerance, gland corner radii R1 (groove bottom) and R2 (groove edge), in inches as published; the page gives no squeeze or gland-fill limits | source: Marco Rubber and Plastics, marcorubber.com/o-ring-groove-design-face-seal.htm, tables 'Face Seal O-Ring Gland Width and Depth Default Recommendations' and 'Face Seal O-Ring Gland Diameter Default Recommendations' (read 2026-11-28)", Bool.pick(String, String.eq(t, "en1092_01_pn16"), "EN 1092-1 type 01 plate flange (slip-on, for welding), PN 16: DN, pipe outside diameter, bore, bolt circle K, flange outside diameter D, thickness B, bolt hole diameter, bolt thread M major diameter, number of bolt holes, in mm | source: projectmaterials.com, 'Plate Flange Sizes (EN 1092-1)', table 'Plate Flange PN 16', blog.projectmaterials.com/flanges/flange-dimensions/en-1092-plate-flange-sizes (read 2026-11-28); DN 50 D, K, hole and bolts also on tubes-international.com/technical-information/flange-connection-sizes-pn-and-asa (EN 1092-1 PN10/16 connection sizes)", Bool.pick(String, String.eq(t, "iso492_bore"), "ISO 492 tolerance class Normal, radial bearings: mean bore diameter deviation (upper, lower) in micrometres, held for the bands read | source: SKF rolling bearings catalogue, table 'Normal tolerances for radial bearings, except tapered roller bearings', inner ring (scribd.com/document/456880483/SKF-Tolerances, read 2026-11-27)", Bool.pick(String, String.eq(t, "radial_clearance"), "Radial internal clearance of deep groove ball bearings with a cylindrical bore before mounting, clearance class CN (Normal): nominal bore band (d_lo, d_hi] and clearance min and max in micrometres | source: JTEKT (Koyo) Basic Bearing Knowledge, Table 10-2 'Radial internal clearance of deep groove ball bearings (cylindrical bore)', jtekt.co.jp/products/bearing/en/support/bearing-knowledge/10-2000.html (read 2026-11-27)", "")))))))))))))))))))))))))))))))))

def table_of(+c: String) -> String:
  Bool.pick(String, String.eq(c, "clear_fine"), "clear", Bool.pick(String, String.eq(c, "clear_medium"), "clear", Bool.pick(String, String.eq(c, "clear_coarse"), "clear", Bool.pick(String, String.eq(c, "shcs_dk"), "shcs", Bool.pick(String, String.eq(c, "shcs_k"), "shcs", Bool.pick(String, String.eq(c, "shcs_s"), "shcs", Bool.pick(String, String.eq(c, "shcs_t"), "shcs", Bool.pick(String, String.eq(c, "shcs_b"), "shcs", Bool.pick(String, String.eq(c, "cbore_d"), "cbore", Bool.pick(String, String.eq(c, "cbore_t"), "cbore", Bool.pick(String, String.eq(c, "csk_dk"), "cskh", Bool.pick(String, String.eq(c, "csk_k"), "cskh", Bool.pick(String, String.eq(c, "csk_d"), "csk", Bool.pick(String, String.eq(c, "hex_af"), "hex", ""))))))))))))))

def t_ring_shaft() -> List<&2, List<&2, F64>>:
  [[3.0f64, 0.4f64, 2.8f64, 0.5f64, 0.3f64],
   [4.0f64, 0.4f64, 3.8f64, 0.5f64, 0.3f64],
   [5.0f64, 0.6f64, 4.8f64, 0.7f64, 0.3f64],
   [6.0f64, 0.7f64, 5.7f64, 0.8f64, 0.5f64],
   [7.0f64, 0.8f64, 6.7f64, 0.9f64, 0.5f64],
   [8.0f64, 0.8f64, 7.6f64, 0.9f64, 0.6f64],
   [9.0f64, 1.0f64, 8.6f64, 1.1f64, 0.6f64],
   [10.0f64, 1.0f64, 9.6f64, 1.1f64, 0.6f64],
   [11.0f64, 1.0f64, 10.5f64, 1.1f64, 0.8f64],
   [12.0f64, 1.0f64, 11.5f64, 1.1f64, 0.8f64],
   [13.0f64, 1.0f64, 12.4f64, 1.1f64, 0.9f64],
   [14.0f64, 1.0f64, 13.4f64, 1.1f64, 0.9f64],
   [15.0f64, 1.0f64, 14.3f64, 1.1f64, 1.1f64],
   [16.0f64, 1.0f64, 15.2f64, 1.1f64, 1.2f64],
   [17.0f64, 1.0f64, 16.2f64, 1.1f64, 1.2f64],
   [18.0f64, 1.2f64, 17.0f64, 1.3f64, 1.5f64],
   [19.0f64, 1.2f64, 18.0f64, 1.3f64, 1.5f64],
   [20.0f64, 1.2f64, 19.0f64, 1.3f64, 1.5f64],
   [21.0f64, 1.2f64, 20.0f64, 1.3f64, 1.5f64],
   [22.0f64, 1.2f64, 21.0f64, 1.3f64, 1.5f64],
   [24.0f64, 1.2f64, 22.9f64, 1.3f64, 1.7f64],
   [25.0f64, 1.2f64, 23.9f64, 1.3f64, 1.7f64],
   [26.0f64, 1.2f64, 24.9f64, 1.3f64, 1.7f64],
   [28.0f64, 1.5f64, 26.6f64, 1.6f64, 2.1f64],
   [29.0f64, 1.5f64, 27.6f64, 1.6f64, 2.1f64],
   [30.0f64, 1.5f64, 28.6f64, 1.6f64, 2.1f64]]

def t_ring_bore() -> List<&2, List<&2, F64>>:
  [[8.0f64, 0.8f64, 8.4f64, 0.9f64, 0.6f64],
   [9.0f64, 0.8f64, 9.4f64, 0.9f64, 0.6f64],
   [10.0f64, 1.0f64, 10.4f64, 1.1f64, 0.6f64],
   [11.0f64, 1.0f64, 11.4f64, 1.1f64, 0.6f64],
   [12.0f64, 1.0f64, 12.5f64, 1.1f64, 0.8f64],
   [13.0f64, 1.0f64, 13.6f64, 1.1f64, 0.9f64],
   [14.0f64, 1.0f64, 14.6f64, 1.1f64, 0.9f64],
   [15.0f64, 1.0f64, 15.7f64, 1.1f64, 1.1f64],
   [16.0f64, 1.0f64, 16.8f64, 1.1f64, 1.2f64],
   [17.0f64, 1.0f64, 17.8f64, 1.1f64, 1.2f64],
   [18.0f64, 1.0f64, 19.0f64, 1.1f64, 1.5f64],
   [19.0f64, 1.0f64, 20.0f64, 1.1f64, 1.5f64],
   [20.0f64, 1.0f64, 21.0f64, 1.1f64, 1.5f64],
   [21.0f64, 1.0f64, 22.0f64, 1.1f64, 1.5f64],
   [22.0f64, 1.0f64, 23.0f64, 1.1f64, 1.5f64],
   [24.0f64, 1.2f64, 25.2f64, 1.3f64, 1.8f64],
   [25.0f64, 1.2f64, 26.2f64, 1.3f64, 1.8f64],
   [26.0f64, 1.2f64, 27.2f64, 1.3f64, 1.8f64],
   [28.0f64, 1.2f64, 29.4f64, 1.3f64, 2.1f64],
   [30.0f64, 1.2f64, 31.4f64, 1.3f64, 2.1f64],
   [31.0f64, 1.2f64, 32.7f64, 1.3f64, 2.6f64],
   [32.0f64, 1.2f64, 33.7f64, 1.3f64, 2.6f64],
   [34.0f64, 1.5f64, 35.7f64, 1.6f64, 2.6f64],
   [35.0f64, 1.5f64, 37.0f64, 1.6f64, 3.0f64],
   [36.0f64, 1.5f64, 38.0f64, 1.6f64, 3.0f64],
   [37.0f64, 1.5f64, 39.0f64, 1.6f64, 3.0f64],
   [38.0f64, 1.5f64, 40.0f64, 1.6f64, 3.0f64],
   [40.0f64, 1.75f64, 42.5f64, 1.85f64, 3.8f64]]

def t_key() -> List<&2, List<&2, F64>>:
  [[6.0f64, 8.0f64, 2.0f64, 2.0f64, 1.2f64, 1.0f64],
   [8.0f64, 10.0f64, 3.0f64, 3.0f64, 1.8f64, 1.4f64],
   [10.0f64, 12.0f64, 4.0f64, 4.0f64, 2.5f64, 1.8f64],
   [12.0f64, 17.0f64, 5.0f64, 5.0f64, 3.0f64, 2.3f64],
   [17.0f64, 22.0f64, 6.0f64, 6.0f64, 3.5f64, 2.8f64],
   [22.0f64, 30.0f64, 8.0f64, 7.0f64, 4.0f64, 3.3f64],
   [30.0f64, 38.0f64, 10.0f64, 8.0f64, 5.0f64, 3.3f64],
   [38.0f64, 44.0f64, 12.0f64, 8.0f64, 5.0f64, 3.3f64],
   [44.0f64, 50.0f64, 14.0f64, 9.0f64, 5.5f64, 3.8f64]]

def t_drill() -> List<&2, List<&2, F64>>:
  [[0.95f64, 1.06f64, 12.0f64],
   [1.06f64, 1.18f64, 14.0f64],
   [1.18f64, 1.32f64, 16.0f64],
   [1.32f64, 1.5f64, 18.0f64],
   [1.5f64, 1.7f64, 20.0f64],
   [1.7f64, 1.9f64, 22.0f64],
   [1.9f64, 2.12f64, 24.0f64],
   [2.12f64, 2.36f64, 27.0f64],
   [2.36f64, 2.65f64, 30.0f64],
   [2.65f64, 3.0f64, 33.0f64],
   [3.0f64, 3.35f64, 36.0f64],
   [3.35f64, 3.75f64, 39.0f64],
   [3.75f64, 4.25f64, 43.0f64],
   [4.25f64, 4.75f64, 47.0f64],
   [4.75f64, 5.3f64, 52.0f64],
   [5.3f64, 6.0f64, 57.0f64],
   [6.0f64, 6.7f64, 63.0f64],
   [6.7f64, 7.5f64, 69.0f64],
   [7.5f64, 8.5f64, 75.0f64],
   [8.5f64, 9.5f64, 81.0f64],
   [9.5f64, 10.6f64, 87.0f64],
   [10.6f64, 11.8f64, 94.0f64],
   [11.8f64, 13.2f64, 101.0f64],
   [13.2f64, 14.0f64, 108.0f64],
   [14.0f64, 15.0f64, 114.0f64],
   [15.0f64, 16.0f64, 120.0f64]]

def t_endmill() -> List<&2, List<&2, F64>>:
  [[1.0f64, 3.0f64, 50.0f64, 3.0f64],
   [1.5f64, 4.0f64, 50.0f64, 3.0f64],
   [2.0f64, 5.0f64, 50.0f64, 3.0f64],
   [2.5f64, 6.0f64, 50.0f64, 6.0f64],
   [3.0f64, 8.0f64, 57.0f64, 6.0f64],
   [4.0f64, 11.0f64, 57.0f64, 6.0f64],
   [5.0f64, 13.0f64, 57.0f64, 6.0f64],
   [6.0f64, 13.0f64, 57.0f64, 6.0f64],
   [8.0f64, 19.0f64, 63.0f64, 8.0f64],
   [10.0f64, 22.0f64, 72.0f64, 10.0f64],
   [12.0f64, 26.0f64, 83.0f64, 12.0f64],
   [16.0f64, 32.0f64, 92.0f64, 16.0f64],
   [20.0f64, 38.0f64, 104.0f64, 20.0f64]]

def t_csink() -> List<&2, List<&2, F64>>:
  [[4.3f64, 4.0f64],
   [5.0f64, 4.0f64],
   [6.0f64, 5.0f64],
   [6.3f64, 5.0f64],
   [7.0f64, 6.0f64],
   [8.0f64, 6.0f64],
   [8.3f64, 6.0f64],
   [10.0f64, 6.0f64],
   [10.4f64, 6.0f64],
   [11.5f64, 8.0f64],
   [12.4f64, 8.0f64],
   [15.0f64, 10.0f64],
   [16.5f64, 10.0f64],
   [19.0f64, 10.0f64],
   [20.5f64, 10.0f64],
   [25.0f64, 10.0f64],
   [28.0f64, 12.0f64],
   [31.0f64, 12.0f64],
   [37.0f64, 12.0f64],
   [40.0f64, 15.0f64]]

def t_tap() -> List<&2, List<&2, F64>>:
  [[1.95f64, 2.55f64, 0.0f64, 3.0f64],
   [2.95f64, 10.05f64, 3.0f64, 3.0f64],
   [11.95f64, 24.05f64, 3.0f64, 2.0f64]]

def t_groove_insert() -> List<&2, List<&2, F64>>:
  [[0.5f64],
   [0.7f64],
   [0.8f64],
   [0.9f64],
   [1.1f64],
   [1.3f64],
   [1.6f64],
   [1.85f64],
   [2.15f64],
   [2.65f64]]

def t_thread_insert() -> List<&2, List<&2, F64>>:
  [[0.7f64],
   [0.75f64],
   [0.8f64],
   [1.0f64],
   [1.25f64],
   [1.5f64],
   [1.75f64],
   [2.0f64],
   [2.25f64],
   [2.5f64],
   [2.75f64],
   [3.0f64]]

def t_endmill_reach() -> List<&2, List<&2, F64>>:
  [[4.0f64, 6.5f64, 24.0f64, 3.7f64, 6.0f64, 1.0f64],
   [5.0f64, 8.0f64, 30.0f64, 4.7f64, 6.0f64, 1.0f64],
   [6.0f64, 10.0f64, 42.0f64, 5.7f64, 6.0f64, 1.0f64],
   [6.0f64, 13.0f64, 42.0f64, 5.4f64, 6.0f64, 2.0f64],
   [8.0f64, 13.0f64, 62.0f64, 7.4f64, 8.0f64, 1.0f64],
   [8.0f64, 21.0f64, 62.0f64, 7.2f64, 8.0f64, 2.0f64],
   [10.0f64, 16.0f64, 58.0f64, 9.2f64, 10.0f64, 1.0f64],
   [10.0f64, 22.0f64, 58.0f64, 9.0f64, 10.0f64, 2.0f64],
   [12.0f64, 19.0f64, 73.0f64, 11.0f64, 12.0f64, 1.0f64],
   [12.0f64, 26.0f64, 73.0f64, 10.8f64, 12.0f64, 2.0f64],
   [16.0f64, 25.0f64, 100.0f64, 15.0f64, 16.0f64, 1.0f64],
   [16.0f64, 36.0f64, 100.0f64, 14.4f64, 16.0f64, 2.0f64],
   [20.0f64, 32.0f64, 98.0f64, 19.0f64, 20.0f64, 1.0f64],
   [20.0f64, 41.0f64, 98.0f64, 18.0f64, 20.0f64, 2.0f64]]

def t_bore_bar() -> List<&2, List<&2, F64>>:
  [[8.0f64, 10.0f64, 100.0f64, 20.0f64],
   [10.0f64, 12.0f64, 125.0f64, 20.0f64],
   [12.0f64, 14.0f64, 140.0f64, 24.3f64],
   [16.0f64, 18.0f64, 180.0f64, 31.0f64],
   [20.0f64, 22.0f64, 200.0f64, 36.0f64],
   [25.0f64, 27.0f64, 200.0f64, 43.0f64]]

def t_bar_overhang() -> List<&2, List<&2, F64>>:
  [[4.0f64, 3.0f64, 3.0f64]]

def t_igroove_insert() -> List<&2, List<&2, F64>>:
  [[4.2f64, 1.0f64, 0.8f64, 20.0f64]]

def t_fgroove_tool() -> List<&2, List<&2, F64>>:
  [[26.0f64, 41.0f64, 4.0f64, 15.0f64],
   [38.0f64, 55.0f64, 4.0f64, 15.0f64],
   [52.0f64, 72.0f64, 4.0f64, 15.0f64],
   [67.0f64, 100.0f64, 4.0f64, 15.0f64],
   [90.0f64, 130.0f64, 4.0f64, 15.0f64]]

def t_slitting_saw() -> List<&2, List<&2, F64>>:
  [[40.0f64, 1.0f64, 10.0f64, 10.25f64],
   [50.0f64, 1.0f64, 13.0f64, 12.75f64],
   [63.0f64, 1.0f64, 16.0f64, 19.25f64],
   [63.0f64, 2.5f64, 16.0f64, 19.25f64],
   [80.0f64, 1.0f64, 22.0f64, 23.0f64],
   [100.0f64, 1.0f64, 22.0f64, 30.25f64]]

def t_tap_long() -> List<&2, List<&2, F64>>:
  [[2.95f64, 20.05f64, 4.0f64]]

def t_nema_flange() -> List<&2, List<&2, F64>>:
  [[17.0f64, 1.725f64, 0.8661f64, F64.neg(0.002f64), 2.36f64, 0.03f64, 0.09f64, 0.112f64],
   [23.0f64, 2.625f64, 1.5f64, F64.neg(0.002f64), 3.21f64, 0.06f64, 0.13f64, 0.164f64]]

def t_iso898_1() -> List<&2, List<&2, F64>>:
  [[8.8f64, 800.0f64, 640.0f64],
   [10.9f64, 1040.0f64, 940.0f64],
   [12.9f64, 1220.0f64, 1100.0f64]]

def t_c45_normalized() -> List<&2, List<&2, F64>>:
  [[0.0f64, 16.0f64, 620.0f64, 340.0f64],
   [16.0f64, 100.0f64, 580.0f64, 305.0f64]]

def t_clamp_basis() -> List<&2, List<&2, F64>>:
  [[0.12f64, 0.12f64, 0.1f64, 1.6f64, 0.9f64]]

def t_shaft_flat() -> List<&2, List<&2, F64>>:
  [[2.5f64, 5.0f64, 0.5f64],
   [5.0f64, 17.0f64, 1.0f64],
   [17.0f64, 40.0f64, 2.0f64],
   [49.0f64, 50.0f64, 3.0f64]]

def t_heatset_insert() -> List<&2, List<&2, F64>>:
  [[3.0f64, 4.4f64, 4.0f64, 0.1f64, 5.7f64]]

def t_as568_face() -> List<&2, List<&2, F64>>:
  [[201.0f64, 0.139f64, 0.004f64, 0.171f64, 0.005f64, 0.174f64, 0.002f64, 0.449f64, 0.002f64],
   [202.0f64, 0.139f64, 0.004f64, 0.234f64, 0.005f64, 0.238f64, 0.002f64, 0.512f64, 0.002f64],
   [203.0f64, 0.139f64, 0.004f64, 0.296f64, 0.005f64, 0.3f64, 0.002f64, 0.574f64, 0.002f64],
   [204.0f64, 0.139f64, 0.004f64, 0.359f64, 0.005f64, 0.364f64, 0.002f64, 0.637f64, 0.002f64],
   [205.0f64, 0.139f64, 0.004f64, 0.421f64, 0.005f64, 0.427f64, 0.002f64, 0.699f64, 0.002f64],
   [206.0f64, 0.139f64, 0.004f64, 0.484f64, 0.005f64, 0.491f64, 0.002f64, 0.762f64, 0.002f64],
   [207.0f64, 0.139f64, 0.004f64, 0.546f64, 0.007f64, 0.554f64, 0.002f64, 0.824f64, 0.002f64],
   [208.0f64, 0.139f64, 0.004f64, 0.609f64, 0.009f64, 0.618f64, 0.002f64, 0.887f64, 0.002f64],
   [209.0f64, 0.139f64, 0.004f64, 0.671f64, 0.009f64, 0.681f64, 0.002f64, 0.949f64, 0.002f64],
   [210.0f64, 0.139f64, 0.004f64, 0.734f64, 0.01f64, 0.745f64, 0.002f64, 1.012f64, 0.002f64],
   [211.0f64, 0.139f64, 0.004f64, 0.796f64, 0.01f64, 0.808f64, 0.002f64, 1.074f64, 0.002f64],
   [212.0f64, 0.139f64, 0.004f64, 0.859f64, 0.01f64, 0.872f64, 0.002f64, 1.137f64, 0.002f64],
   [213.0f64, 0.139f64, 0.004f64, 0.921f64, 0.01f64, 0.935f64, 0.002f64, 1.199f64, 0.002f64],
   [214.0f64, 0.139f64, 0.004f64, 0.984f64, 0.01f64, 0.999f64, 0.002f64, 1.262f64, 0.002f64],
   [215.0f64, 0.139f64, 0.004f64, 1.046f64, 0.01f64, 1.062f64, 0.002f64, 1.324f64, 0.002f64],
   [216.0f64, 0.139f64, 0.004f64, 1.109f64, 0.012f64, 1.126f64, 0.002f64, 1.387f64, 0.002f64],
   [217.0f64, 0.139f64, 0.004f64, 1.171f64, 0.012f64, 1.189f64, 0.002f64, 1.449f64, 0.002f64],
   [218.0f64, 0.139f64, 0.004f64, 1.234f64, 0.012f64, 1.253f64, 0.002f64, 1.512f64, 0.002f64],
   [219.0f64, 0.139f64, 0.004f64, 1.296f64, 0.012f64, 1.315f64, 0.002f64, 1.574f64, 0.002f64],
   [220.0f64, 0.139f64, 0.004f64, 1.359f64, 0.012f64, 1.379f64, 0.002f64, 1.637f64, 0.002f64],
   [221.0f64, 0.139f64, 0.004f64, 1.421f64, 0.012f64, 1.442f64, 0.002f64, 1.699f64, 0.002f64],
   [222.0f64, 0.139f64, 0.004f64, 1.484f64, 0.015f64, 1.506f64, 0.002f64, 1.762f64, 0.002f64],
   [223.0f64, 0.139f64, 0.004f64, 1.609f64, 0.015f64, 1.633f64, 0.002f64, 1.887f64, 0.002f64],
   [224.0f64, 0.139f64, 0.004f64, 1.734f64, 0.015f64, 1.76f64, 0.002f64, 2.012f64, 0.002f64],
   [225.0f64, 0.139f64, 0.004f64, 1.859f64, 0.018f64, 1.887f64, 0.002f64, 2.137f64, 0.002f64],
   [226.0f64, 0.139f64, 0.004f64, 1.984f64, 0.018f64, 2.014f64, 0.002f64, 2.262f64, 0.002f64],
   [227.0f64, 0.139f64, 0.004f64, 2.109f64, 0.018f64, 2.141f64, 0.002f64, 2.387f64, 0.002f64],
   [228.0f64, 0.139f64, 0.004f64, 2.234f64, 0.02f64, 2.268f64, 0.002f64, 2.512f64, 0.002f64],
   [229.0f64, 0.139f64, 0.004f64, 2.359f64, 0.02f64, 2.394f64, 0.002f64, 2.637f64, 0.002f64],
   [230.0f64, 0.139f64, 0.004f64, 2.484f64, 0.02f64, 2.521f64, 0.002f64, 2.762f64, 0.002f64],
   [231.0f64, 0.139f64, 0.004f64, 2.609f64, 0.02f64, 2.648f64, 0.002f64, 2.887f64, 0.002f64],
   [232.0f64, 0.139f64, 0.004f64, 2.734f64, 0.024f64, 2.775f64, 0.002f64, 3.012f64, 0.002f64],
   [233.0f64, 0.139f64, 0.004f64, 2.859f64, 0.024f64, 2.902f64, 0.002f64, 3.137f64, 0.002f64],
   [234.0f64, 0.139f64, 0.004f64, 2.984f64, 0.024f64, 3.029f64, 0.002f64, 3.262f64, 0.002f64],
   [235.0f64, 0.139f64, 0.004f64, 3.109f64, 0.024f64, 3.156f64, 0.002f64, 3.387f64, 0.002f64],
   [236.0f64, 0.139f64, 0.004f64, 3.234f64, 0.024f64, 3.283f64, 0.002f64, 3.512f64, 0.002f64],
   [237.0f64, 0.139f64, 0.004f64, 3.359f64, 0.024f64, 3.409f64, 0.002f64, 3.637f64, 0.002f64],
   [238.0f64, 0.139f64, 0.004f64, 3.484f64, 0.024f64, 3.536f64, 0.002f64, 3.762f64, 0.002f64],
   [239.0f64, 0.139f64, 0.004f64, 3.609f64, 0.028f64, 3.663f64, 0.002f64, 3.887f64, 0.002f64],
   [240.0f64, 0.139f64, 0.004f64, 3.734f64, 0.028f64, 3.79f64, 0.002f64, 4.012f64, 0.002f64],
   [241.0f64, 0.139f64, 0.004f64, 3.859f64, 0.028f64, 3.917f64, 0.002f64, 4.137f64, 0.002f64],
   [242.0f64, 0.139f64, 0.004f64, 3.984f64, 0.028f64, 4.044f64, 0.002f64, 4.262f64, 0.002f64],
   [243.0f64, 0.139f64, 0.004f64, 4.109f64, 0.028f64, 4.171f64, 0.002f64, 4.387f64, 0.002f64],
   [244.0f64, 0.139f64, 0.004f64, 4.234f64, 0.03f64, 4.298f64, 0.002f64, 4.512f64, 0.002f64],
   [245.0f64, 0.139f64, 0.004f64, 4.359f64, 0.03f64, 4.424f64, 0.002f64, 4.637f64, 0.002f64],
   [246.0f64, 0.139f64, 0.004f64, 4.484f64, 0.03f64, 4.551f64, 0.002f64, 4.762f64, 0.002f64],
   [247.0f64, 0.139f64, 0.004f64, 4.609f64, 0.03f64, 4.678f64, 0.002f64, 4.887f64, 0.002f64],
   [248.0f64, 0.139f64, 0.004f64, 4.734f64, 0.03f64, 4.805f64, 0.002f64, 5.012f64, 0.002f64],
   [249.0f64, 0.139f64, 0.004f64, 4.859f64, 0.035f64, 4.932f64, 0.002f64, 5.137f64, 0.002f64],
   [250.0f64, 0.139f64, 0.004f64, 4.984f64, 0.035f64, 5.059f64, 0.002f64, 5.262f64, 0.002f64],
   [251.0f64, 0.139f64, 0.004f64, 5.109f64, 0.035f64, 5.186f64, 0.002f64, 5.387f64, 0.002f64],
   [252.0f64, 0.139f64, 0.004f64, 5.234f64, 0.035f64, 5.313f64, 0.002f64, 5.512f64, 0.002f64],
   [253.0f64, 0.139f64, 0.004f64, 5.359f64, 0.035f64, 5.439f64, 0.002f64, 5.637f64, 0.002f64],
   [254.0f64, 0.139f64, 0.004f64, 5.484f64, 0.035f64, 5.566f64, 0.002f64, 5.762f64, 0.002f64],
   [255.0f64, 0.139f64, 0.004f64, 5.609f64, 0.035f64, 5.693f64, 0.002f64, 5.887f64, 0.002f64],
   [256.0f64, 0.139f64, 0.004f64, 5.734f64, 0.035f64, 5.82f64, 0.002f64, 6.012f64, 0.002f64],
   [257.0f64, 0.139f64, 0.004f64, 5.859f64, 0.035f64, 5.947f64, 0.002f64, 6.137f64, 0.002f64],
   [258.0f64, 0.139f64, 0.004f64, 5.984f64, 0.035f64, 6.074f64, 0.002f64, 6.262f64, 0.002f64],
   [259.0f64, 0.139f64, 0.004f64, 6.234f64, 0.04f64, 6.328f64, 0.002f64, 6.512f64, 0.002f64],
   [260.0f64, 0.139f64, 0.004f64, 6.484f64, 0.04f64, 6.581f64, 0.002f64, 6.762f64, 0.002f64],
   [261.0f64, 0.139f64, 0.004f64, 6.734f64, 0.04f64, 6.835f64, 0.002f64, 7.012f64, 0.002f64],
   [262.0f64, 0.139f64, 0.004f64, 6.984f64, 0.04f64, 7.089f64, 0.002f64, 7.262f64, 0.002f64],
   [263.0f64, 0.139f64, 0.004f64, 7.234f64, 0.045f64, 7.343f64, 0.002f64, 7.512f64, 0.002f64],
   [264.0f64, 0.139f64, 0.004f64, 7.484f64, 0.045f64, 7.596f64, 0.002f64, 7.762f64, 0.002f64],
   [265.0f64, 0.139f64, 0.004f64, 7.734f64, 0.045f64, 7.85f64, 0.002f64, 8.012f64, 0.002f64],
   [266.0f64, 0.139f64, 0.004f64, 7.984f64, 0.045f64, 8.104f64, 0.002f64, 8.262f64, 0.002f64],
   [267.0f64, 0.139f64, 0.004f64, 8.234f64, 0.05f64, 8.358f64, 0.002f64, 8.512f64, 0.002f64],
   [268.0f64, 0.139f64, 0.004f64, 8.484f64, 0.05f64, 8.611f64, 0.002f64, 8.762f64, 0.002f64],
   [269.0f64, 0.139f64, 0.004f64, 8.734f64, 0.05f64, 8.865f64, 0.002f64, 9.012f64, 0.002f64],
   [270.0f64, 0.139f64, 0.004f64, 8.984f64, 0.05f64, 9.119f64, 0.002f64, 9.262f64, 0.002f64],
   [271.0f64, 0.139f64, 0.004f64, 9.234f64, 0.055f64, 9.373f64, 0.002f64, 9.512f64, 0.002f64],
   [272.0f64, 0.139f64, 0.004f64, 9.484f64, 0.055f64, 9.626f64, 0.002f64, 9.762f64, 0.002f64],
   [273.0f64, 0.139f64, 0.004f64, 9.734f64, 0.055f64, 9.88f64, 0.002f64, 10.012f64, 0.002f64],
   [274.0f64, 0.139f64, 0.004f64, 9.984f64, 0.055f64, 10.134f64, 0.002f64, 10.262f64, 0.002f64],
   [275.0f64, 0.139f64, 0.004f64, 10.484f64, 0.055f64, 10.641f64, 0.002f64, 10.762f64, 0.002f64],
   [276.0f64, 0.139f64, 0.004f64, 10.984f64, 0.065f64, 11.149f64, 0.002f64, 11.262f64, 0.002f64],
   [277.0f64, 0.139f64, 0.004f64, 11.484f64, 0.065f64, 11.656f64, 0.002f64, 11.762f64, 0.002f64],
   [278.0f64, 0.139f64, 0.004f64, 11.984f64, 0.065f64, 12.164f64, 0.002f64, 12.262f64, 0.002f64],
   [279.0f64, 0.139f64, 0.004f64, 12.984f64, 0.065f64, 13.179f64, 0.002f64, 13.262f64, 0.002f64],
   [280.0f64, 0.139f64, 0.004f64, 13.984f64, 0.065f64, 14.194f64, 0.002f64, 14.262f64, 0.002f64],
   [281.0f64, 0.139f64, 0.004f64, 14.984f64, 0.065f64, 15.209f64, 0.002f64, 15.262f64, 0.002f64],
   [282.0f64, 0.139f64, 0.004f64, 15.955f64, 0.075f64, 16.194f64, 0.002f64, 16.233f64, 0.002f64],
   [283.0f64, 0.139f64, 0.004f64, 16.955f64, 0.08f64, 17.209f64, 0.002f64, 17.233f64, 0.002f64],
   [284.0f64, 0.139f64, 0.004f64, 17.955f64, 0.085f64, 18.224f64, 0.002f64, 18.233f64, 0.002f64]]

def t_face_gland() -> List<&2, List<&2, F64>>:
  [[0.0f64, 0.07f64, 0.003f64, 0.084f64, 0.002f64, 0.052f64, 0.002f64, 0.01f64, 0.005f64],
   [100.0f64, 0.103f64, 0.003f64, 0.121f64, 0.003f64, 0.078f64, 0.003f64, 0.01f64, 0.005f64],
   [200.0f64, 0.139f64, 0.004f64, 0.16f64, 0.003f64, 0.106f64, 0.003f64, 0.018f64, 0.005f64],
   [300.0f64, 0.21f64, 0.005f64, 0.24f64, 0.003f64, 0.164f64, 0.004f64, 0.028f64, 0.005f64],
   [400.0f64, 0.275f64, 0.006f64, 0.31f64, 0.003f64, 0.215f64, 0.004f64, 0.028f64, 0.005f64]]

def t_en1092_01_pn16() -> List<&2, List<&2, F64>>:
  [[10.0f64, 17.2f64, 18.0f64, 60.0f64, 90.0f64, 14.0f64, 14.0f64, 12.0f64, 4.0f64],
   [15.0f64, 21.3f64, 22.0f64, 65.0f64, 95.0f64, 14.0f64, 14.0f64, 12.0f64, 4.0f64],
   [20.0f64, 26.9f64, 27.5f64, 75.0f64, 105.0f64, 16.0f64, 14.0f64, 12.0f64, 4.0f64],
   [25.0f64, 33.7f64, 34.5f64, 85.0f64, 115.0f64, 16.0f64, 14.0f64, 12.0f64, 4.0f64],
   [32.0f64, 42.4f64, 43.5f64, 100.0f64, 140.0f64, 18.0f64, 18.0f64, 16.0f64, 4.0f64],
   [40.0f64, 48.3f64, 49.5f64, 110.0f64, 150.0f64, 18.0f64, 18.0f64, 16.0f64, 4.0f64],
   [50.0f64, 60.3f64, 61.5f64, 125.0f64, 165.0f64, 20.0f64, 18.0f64, 16.0f64, 4.0f64],
   [65.0f64, 76.1f64, 77.5f64, 145.0f64, 185.0f64, 20.0f64, 18.0f64, 16.0f64, 4.0f64],
   [80.0f64, 88.9f64, 90.5f64, 160.0f64, 200.0f64, 20.0f64, 18.0f64, 16.0f64, 8.0f64],
   [100.0f64, 114.3f64, 116.0f64, 180.0f64, 220.0f64, 22.0f64, 18.0f64, 16.0f64, 8.0f64],
   [125.0f64, 139.7f64, 141.5f64, 210.0f64, 250.0f64, 22.0f64, 18.0f64, 16.0f64, 8.0f64],
   [150.0f64, 168.3f64, 170.5f64, 240.0f64, 285.0f64, 24.0f64, 22.0f64, 20.0f64, 8.0f64],
   [200.0f64, 219.1f64, 221.5f64, 295.0f64, 340.0f64, 26.0f64, 22.0f64, 20.0f64, 12.0f64],
   [250.0f64, 273.0f64, 276.5f64, 355.0f64, 405.0f64, 29.0f64, 26.0f64, 24.0f64, 12.0f64],
   [300.0f64, 323.9f64, 327.5f64, 410.0f64, 460.0f64, 32.0f64, 26.0f64, 24.0f64, 12.0f64],
   [350.0f64, 355.6f64, 359.0f64, 470.0f64, 520.0f64, 35.0f64, 26.0f64, 24.0f64, 16.0f64],
   [400.0f64, 406.4f64, 411.0f64, 525.0f64, 580.0f64, 38.0f64, 30.0f64, 27.0f64, 16.0f64],
   [450.0f64, 457.0f64, 462.0f64, 585.0f64, 640.0f64, 42.0f64, 30.0f64, 27.0f64, 20.0f64],
   [500.0f64, 508.0f64, 513.5f64, 650.0f64, 715.0f64, 46.0f64, 33.0f64, 30.0f64, 20.0f64],
   [600.0f64, 610.0f64, 616.5f64, 770.0f64, 840.0f64, 55.0f64, 36.0f64, 33.0f64, 20.0f64],
   [700.0f64, 711.0f64, 714.2f64, 840.0f64, 910.0f64, 63.0f64, 36.0f64, 33.0f64, 24.0f64],
   [800.0f64, 813.0f64, 815.8f64, 950.0f64, 1025.0f64, 74.0f64, 39.0f64, 36.0f64, 24.0f64],
   [900.0f64, 914.0f64, 917.4f64, 1050.0f64, 1125.0f64, 82.0f64, 39.0f64, 36.0f64, 28.0f64],
   [1000.0f64, 1016.0f64, 1019.0f64, 1170.0f64, 1255.0f64, 90.0f64, 42.0f64, 39.0f64, 28.0f64]]

def t_iso492_bore() -> List<&2, List<&2, F64>>:
  [[2.5f64, 10.0f64, 0.0f64, F64.neg(8.0f64)]]

def t_radial_clearance() -> List<&2, List<&2, F64>>:
  [[2.5f64, 6.0f64, 2.0f64, 13.0f64],
   [6.0f64, 10.0f64, 2.0f64, 13.0f64],
   [10.0f64, 18.0f64, 3.0f64, 18.0f64],
   [18.0f64, 24.0f64, 5.0f64, 20.0f64],
   [24.0f64, 30.0f64, 5.0f64, 20.0f64]]

def tab(+t: String) -> List<&2, List<&2, F64>>:
  Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "ring_shaft"), t_ring_shaft(), Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "ring_bore"), t_ring_bore(), Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "key"), t_key(), Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "drill"), t_drill(), Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "endmill"), t_endmill(), Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "csink"), t_csink(), Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "tap"), t_tap(), Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "groove_insert"), t_groove_insert(), Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "thread_insert"), t_thread_insert(), Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "endmill_reach"), t_endmill_reach(), Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "bore_bar"), t_bore_bar(), Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "bar_overhang"), t_bar_overhang(), Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "igroove_insert"), t_igroove_insert(), Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "fgroove_tool"), t_fgroove_tool(), Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "slitting_saw"), t_slitting_saw(), Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "tap_long"), t_tap_long(), Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "nema_flange"), t_nema_flange(), Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "iso898_1"), t_iso898_1(), Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "c45_normalized"), t_c45_normalized(), Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "clamp_basis"), t_clamp_basis(), Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "shaft_flat"), t_shaft_flat(), Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "heatset_insert"), t_heatset_insert(), Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "as568_face"), t_as568_face(), Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "face_gland"), t_face_gland(), Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "en1092_01_pn16"), t_en1092_01_pn16(), Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "iso492_bore"), t_iso492_bore(), Bool.pick(List<&2, List<&2, F64>>, String.eq(t, "radial_clearance"), t_radial_clearance(), [])))))))))))))))))))))))))))

def row_go_zz(rs: List<&2, List<&2, F64>>, done: Bool, +acc: List<&2, F64>, +key: Bool, +d: F64) -> List<&2, F64>:
  match rs:
    case []: acc
    case +r <> +t:
      match done:
        case True{}: acc
        case False{}:
          +a = fv_go(r, 0n)
          +b = fv_go(r, 1n)
          +hit = Bool.pick(Bool, key, Bool.and(F64.is_lt(a, d), F64.is_le(d, F64.add(b, 1.0e-9f64))), F64.is_le(F64.abs(F64.sub(a, d)), 1.0e-9f64))
          row_go_zz(t, hit, Bool.pick(List<&2, F64>, hit, r, acc), key, d)

def row_go(rs: List<&2, List<&2, F64>>, +key: Bool, +d: F64) -> List<&2, F64>:
  row_go_zz(rs, False{}, [], key, d)

def row(+t: String, +d: F64) -> List<&2, F64>:
  row_go(tab(t), Bool.or(String.eq(t, "key"), Bool.or(String.eq(t, "drill"), Bool.or(String.eq(t, "tap"), Bool.or(String.eq(t, "tap_long"), Bool.or(String.eq(t, "iso492_bore"), Bool.or(String.eq(t, "radial_clearance"), Bool.or(String.eq(t, "c45_normalized"), String.eq(t, "shaft_flat")))))))), d)

def row_ok(+r: List<&2, F64>) -> Bool:
  Bool.not(Nat.is_eq(List.length(&2, F64, r), 0n))

def rk_go(rs: List<&2, List<&2, F64>>, +key: Bool) -> String:
  match rs:
    case []: ""
    case +r <> +t:
      +s = Bool.pick(String, key, N.f_show(fv_go(r, 0n)) ++ "-" ++ N.f_show(fv_go(r, 1n)), N.f_show(fv_go(r, 0n)))
      +rest = rk_go(t, key)
      Bool.pick(String, String.is_empty(rest), s, s ++ " " ++ rest)

def row_keys(+t: String) -> String:
  rk_go(tab(t), Bool.or(String.eq(t, "key"), Bool.or(String.eq(t, "drill"), Bool.or(String.eq(t, "tap"), Bool.or(String.eq(t, "tap_long"), Bool.or(String.eq(t, "iso492_bore"), Bool.or(String.eq(t, "radial_clearance"), Bool.or(String.eq(t, "c45_normalized"), String.eq(t, "shaft_flat")))))))))

def mats() -> List<&2, Fa>:
  [Fa{"AL2618-T61", [2767.9904710203127f64, 2.079e-05f64, 73773.90303690147f64, 0.33f64, 379.21165112425984f64, 289.5798063130712f64]},
   Fa{"AL-A356.0-T6", [2684.9507568897034f64, 2.151e-05f64, 71705.47584895095f64, 0.33f64, 262.0007771403977f64, 193.0532042087141f64]},
   Fa{"IN718-AMS5663", [8220.931698930328f64, 1.278e-05f64, 202705.86441914982f64, 0.29f64, 1241.0563127703049f64, 1034.213593975254f64]},
   Fa{"IN718-AMS5383", [8220.931698930328f64, 1.278e-05f64, 202705.86441914982f64, 0.29f64, 827.3708751802033f64, 723.9495157826778f64]},
   Fa{"HASTELLOY-X", [8220.931698930328f64, 1.368e-05f64, 205463.76733641716f64, 0.32f64, 703.2652439031729f64, 303.36932089940785f64]},
   Fa{"INCONEL-625", [8442.370936611953f64, 1.2851999999999998e-05f64, 205463.76733641716f64, 0.28f64, 820.476117887035f64, 379.21165112425984f64]},
   Fa{"A286-AMS5732", [7944.132651828297f64, 1.6559999999999997e-05f64, 200637.4372311993f64, 0.31f64, 896.3184481118869f64, 586.0543699193107f64]},
   Fa{"17-4PH-H1075", [7833.413032987483f64, 1.1429999999999999e-05f64, 196500.5828552983f64, 0.27f64, 999.7398075094123f64, 861.8446616460451f64]},
   Fa{"AISI304-ANN", [7916.452747118094f64, 1.602e-05f64, 199947.96150188247f64, 0.27f64, 503.31728240129036f64, 179.2636896223774f64]},
   Fa{"TI-6AL-4V-ANN", [4428.7847536325f64, 9.09e-06f64, 116521.3982545453f64, 0.31f64, 861.8446616460451f64, 786.0023314211932f64]},
   Fa{"WASPALOY-AMS5704", [8248.611603640531f64, 1.2149999999999999e-05f64, 210979.57317095186f64, 0.3f64, 1206.5825263044633f64, 827.3708751802033f64]}]

def mat(+g: String) -> Fa:
  fa_go(mats(), g)

def mat_ok(+g: String) -> Bool:
  Bool.not(String.is_empty(fa_m(mat(g))))

def mat_cite(+g: String) -> String:
  Bool.pick(String, String.eq(g, "AL2618-T61"), "2618-T61 aluminium alloy die forging AMS-A-22771, MIL-HDBK-5J Table 3.2.13.0(b) p512; expansion Figure 3.2.13.0 p511", Bool.pick(String, String.eq(g, "AL-A356.0-T6"), "A356.0-T6 aluminium alloy casting, strength class 1 AMS-A-21180, MIL-HDBK-5J Table 3.9.5.0(b) p809; expansion Figure 3.9.4.0 p807", Bool.pick(String, String.eq(g, "IN718-AMS5663"), "Inconel 718 forging, solution treated and aged AMS 5663, MIL-HDBK-5J Table 6.3.5.0(c) p1093; expansion Figure 6.3.5.0 p1091", Bool.pick(String, String.eq(g, "IN718-AMS5383"), "Inconel 718 investment casting AMS 5383, MIL-HDBK-5J Table 6.3.5.0(d) p1094; expansion Figure 6.3.5.0 p1091", Bool.pick(String, String.eq(g, "HASTELLOY-X"), "Hastelloy X sheet, solution treated AMS 5536, MIL-HDBK-5J Table 6.3.1.0(b) p1062; expansion Figure 6.3.1.0 p1063", Bool.pick(String, String.eq(g, "INCONEL-625"), "Inconel 625 sheet, annealed AMS 5599, MIL-HDBK-5J Table 6.3.3.0(b) p1075; expansion Figure 6.3.3.0 p1074", Bool.pick(String, String.eq(g, "A286-AMS5732"), "A-286 bar, solution treated and aged AMS 5732, MIL-HDBK-5J Table 6.2.1.0(b) p1046; expansion Figure 6.2.1.0 p1045", Bool.pick(String, String.eq(g, "17-4PH-H1075"), "17-4PH stainless steel forging, H1075 AMS 5643, MIL-HDBK-5J Table 2.6.9.0(d) p252; expansion Figure 2.6.9.0 (H1075 curve) p255", Bool.pick(String, String.eq(g, "AISI304-ANN"), "AISI 304 stainless steel sheet, annealed (properties of AISI 301 annealed per footnote b) AMS 5513, MIL-HDBK-5J Table 2.7.1.0(b) p277; expansion Figure 2.7.1.0 (annealed) p278", Bool.pick(String, String.eq(g, "TI-6AL-4V-ANN"), "Ti-6Al-4V bar, annealed AMS 4928, MIL-HDBK-5J Table 5.4.1.0(c1) p946; expansion Figure 5.4.1.0 p952", Bool.pick(String, String.eq(g, "WASPALOY-AMS5704"), "Waspaloy forging, solution, stabilization and precipitation heat treated AMS 5704, MIL-HDBK-5J Table 6.3.8.0(b) p1131; expansion Figure 6.3.8.0 p1132", "")))))))))))

def mat_grades() -> String:
  "AL2618-T61 AL-A356.0-T6 IN718-AMS5663 IN718-AMS5383 HASTELLOY-X INCONEL-625 A286-AMS5732 17-4PH-H1075 AISI304-ANN TI-6AL-4V-ANN WASPALOY-AMS5704"

def brgs() -> List<&2, Fa>:
  [Fa{"608", [8.0f64, 22.0f64, 7.0f64, 7.0f64, 3.969f64, 14.7f64, 11.8f64, 17.6f64, 0.52f64, 3.45f64, 1.37f64, 0.3f64, 10.0f64, 20.0f64, 0.012f64]}]

def brg(+g: String) -> Fa:
  fa_go(brgs(), g)

def brg_ok(+g: String) -> Bool:
  Bool.not(String.is_empty(fa_m(brg(g))))

def brg_cite(+g: String) -> String:
  Bool.pick(String, String.eq(g, "608"), "SKF 608 deep groove ball bearing, single row, open, pressed steel cage; SKF 608 product listing via RS Components 286-7530 (read 2026-11-27): 8 x 22 x 7 mm, C 3.45 kN, C0 1.37 kN; Schaeffler 608 data sheet via RS Components (docs.rs-online.com/4e0c/A700000009419801.pdf, read 2026-11-27): d1 min 10, D2 max 20, r max 0.3, 0.012 kg; NSK 608 product pages (oss.nsk.com/608mc5-apn.html, read 2026-11-27): 7 balls of 3.969 mm; GMN 608 data sheet (gmnbt.com/assets/pdf/Radial/608.pdf, read 2026-11-27): pitch circle 14.7, inner ring outside diameter 11.8, outer ring inside diameter 17.6", "")

def brg_names() -> String:
  "608"
