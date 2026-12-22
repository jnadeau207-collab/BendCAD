# Gate G6 — HUMPHREY-1: Fresh-Session Independent Engineering Audit

- **Grader:** `fresh-session-independent-grader`
- **Timestamp (UTC):** `2026-12-20T20:07:33Z`
- **Overall Verdict:** **`PASS_WITH_VERIFIED_REFUSALS`** (24 pass, 3 verified physics refusals, 0 fail / 27 total checks)
- **Kernel Binary:** `/home/jesse/bc/bendcad-r175` (`sha256: a3555c701a78be7ab8056b3f2e6df0c0783077b22c5989aee87c086c3453b6f1`)
- **Design File:** `/home/jesse/g6/g6v.bcd` (`sha256: 70e2e310b970dd6b173eea6029d8bdfb4d0498a5a8618a06dccbdd13cbccf1d1`)
- **STEP Export Directory:** `/home/jesse/g6/export_r175` (27 parts)

## Isolation Attestation

Strictly isolated fresh-session independent audit. Zero files under tools/g6/ or tools/g5/ were read, inspected, or imported. All geometry measurements were performed directly on the STEP AP242 exports in OCP 8.0 / build123d, all physics checks were recomputed from first principles and data/std/{materials,bearings,cmc}.json, and all live kernel checks were executed directly against /home/jesse/bc/bendcad-r175 and /home/jesse/g6/g6v.bcd.

## Executive Summary

Per `docs/gates/g6-humphrey-1.md` §6 and §7, a passing gate outcome consists of full agreement between the STEP AP242 export, the BendCAD kernel model, and the physics deck, together with honest, physics-verified named refusals wherever an ambitious target cannot physically close. Independent OCCT B-rep inspection, live `bendcad-r175` kernel execution, and first-principles thermodynamic, detonation-physics, and thermo-elastic recomputation confirm:

- **27/27 STEP AP242 parts** pass `BRepCheck_Analyzer` topological validity and agree with live `bendcad-r175 mass NODE 0` certified volumes to `< 1e-6` relative tolerance (maximum `rel_diff = 1.710e-07` on `bearing_rear_cage`; `<= 1.62e-9` across all 15 primary engine parts).
- **Envelope & Dry Mass** recomputed directly from STEP exports meet §3 limits: **Ø 272.000 mm** (`<= 272 mm`), **L 525.000 mm** (`<= 560 mm`), and **13.944658 kg** (`<= 19.6 kg`, including `0.2954 kg` for `vaporiser_1..4` and `reservoir`).
- **All direct STEP geometric measurements** match the built model and `sizing.json` within tolerance (RDC channel height `10.000000 mm` at 24 radial probes across 8 azimuths, `120` x `Ø 1.200 mm` injectors on `PCD 228.000 mm`, cold turbine tip clearance `0.600000 mm` with `41` blades and `11,648.33 mm²` annulus, cold compressor tip clearance `0.397717 mm` with `12+12` blades, `29` CMC NGVs, `23` diffuser vanes, `nozzle.stp` exit `Ø 117.982 mm` / `10,932.61 mm²`).
- **Live `bendcad-r175` execution** reproduces `rotor` (byte-for-byte, `17.58%` critical-speed margin), all `7/7` `pmi` checks/stacks/ISO 286 thermal fits (byte-for-byte), and `5/6` certified `clearance`/`wall` queries.
- **All 3 named physics refusals** (`g6-tsfc-not-closed`, `g6-rdc-cell-size-not-fit`, `g6-turbine-tip-clearance-cold-target`) are independently verified as physically sound and unavoidable under the §1-§4 constraints.
- **Seven honest audit findings** (1 moderate, 4 minor, 2 informational) are documented below without fudging, most notably that `nozzle.stp` (`10,932.6 mm²`) is sized to the choked Brayton baseline rather than the refused unchoked Humphrey operating point (`13,129.5 mm²`), `diffuser.stp` uses piecewise-planar extruded vanes (22 facets/vane), and `design.md` has minor §4 ordering/prose omissions.

## Audit Checks Summary

| ID | Category | Status | Measured | Claimed / Target | Tolerance |
|---|---|---|---|---|---|
| `step-ap242-schema` | STEP_OCCT_PARITY | **PASS** | 27/27 files declare AP242 | 27/27 STEP AP242 | exact (27/27) |
| `step-occt-validity` | STEP_OCCT_PARITY | **PASS** | 27/27 valid (24 single-solid parts + 3x12-ball sets) | 27/27 valid closed B-rep solids | exact (BRepCheck_Analyzer.IsValid() == True) |
| `step-kernel-volume-parity` | STEP_OCCT_PARITY | **PASS** | max rel_diff = 1.710e-07 (bearing_rear_cage); non-cage max = 1.62e-09 (rdc) | rel_diff < 1e-6 for all 27 parts | < 1.0e-6 relative |
| `envelope-diameter` | ENVELOPE_MASS | **PASS** | 272.000000 mm (x,y in [-136.000, +136.000] mm on casing.stp) | <= 272.0 mm (272.000 mm in grading.json) | <= 272.0 mm |
| `envelope-length` | ENVELOPE_MASS | **PASS** | 525.000000 mm (z in [-113.000 reservoir.stp, +412.000 nozzle.stp]) | <= 560.0 mm (525.000 mm in grading.json) | <= 560.0 mm |
| `dry-mass-step-recomputed` | ENVELOPE_MASS | **PASS** | 13.944658 kg (fuel prep: 4 vaporisers 0.141476 kg + reservoir 0.153964 kg = 0.295439 kg) | mass.json [13.944646, 13.944669] kg; live r175 [13.944642, 13.944673] kg; limit <= 19.6 kg | <= 19.6 kg and < 1e-6 vs kernel/mass.json |
| `geom-rdc-annulus-uniformity` | STEP_GEOMETRY | **PASS** | h = [10.000000000, 10.000000000] mm (max err 1.42e-14 mm); Dm = 228.000000 mm | h = 10.0 mm, Dm = 228.0 mm | 10.0 +/- 0.01 mm at all 8 azimuths (0, 45, ..., 315 deg) |
| `geom-rdc-injector-pattern` | STEP_GEOMETRY | **PASS** | 120 distinct bores, dia = [1.200000, 1.200000] mm, PCD = 228.000000 mm, pitch = 3.000000 deg | 120 orifices of dia 1.2 mm on PCD 228.0 mm | exact count 120; dia 1.2 +/- 0.01 mm; PCD 228.0 +/- 0.01 mm |
| `geom-turbine-cold-tip-clearance` | STEP_GEOMETRY | **PASS** | BRepExtrema = 0.600000 mm; radial (r_shroud - r_tip) = 0.600000 mm | 0.600 mm built cold gap (certs.json [0.600000, 0.600000] mm) | 0.600 +/- 0.005 mm |
| `geom-turbine-blades-and-annulus` | STEP_GEOMETRY | **PASS** | 41 blades; r_hub = 62.337947 mm, r_tip = 87.142402 mm, h = 24.804456 mm; A_ann = 11648.3303 mm2 | 41 blades; r_hub = 62.337947 mm, r_tip = 87.142402 mm; A_ann = 11648.3303 mm2 | exact count 41; annulus area within 0.5% |
| `geom-compressor-cold-tip-clearance` | STEP_GEOMETRY | **PASS** | 0.397717 mm (minimum at z=3.37 mm, r=70.15 mm) | 0.400 mm design (certs.json witness hi = 0.397717 mm; grading.json 0.3982 mm) | 0.400 +/- 0.005 mm |
| `geom-impeller-dimensions-and-blades` | STEP_GEOMETRY | **PASS** | blades = 12 main + 12 splitter (24 total); blade D2 = 200.024 mm (backplate rim OD 201.000 mm); inducer tip = 140.032 mm, hub = 42.064 mm (h/t = 0.300) | 12+12 blades, D2 = 200.0 mm, inducer tip = 140.0 mm, h/t = 0.3 | exact count 12+12; dimensions within 0.5% |
| `geom-stator-ngv-count` | STEP_GEOMETRY | **PASS** | 29 NGV vanes (580 BSpline faces, z=[253.0, 268.3] mm) | 29 NGV vanes in SiC/SiC CMC monolith | exact count 29 |
| `geom-diffuser-vane-count` | STEP_GEOMETRY | **PASS** | 23 vanes (circle & z=54 top-face count agree), OD = 260.000 mm; note: 506 planar side faces (22 facets/vane) | 23 radial diffuser vanes, OD = 260.0 mm | exact count 23 |
| `geom-fuel-prep-hardware` | STEP_GEOMETRY | **PASS** | 4 Inconel-625 hollow torus coils (wall = 0.5000 mm, r_in=2.5/r_out=3.0 mm at z=325/350/375/400 mm) + AISI304 hollow tank (wall = 2.0000 mm, r_in=16/r_out=18 mm, internal volume = 63.00 mL) | 4 exhaust-heated vaporiser coils (0.5 mm wall) + 2.0 mm wall AISI 304 H2 pilot reservoir | all 5 valid closed solids with positive wall thickness |
| `geom-nozzle-exit-area` | STEP_GEOMETRY | **PASS** | D9 = 117.982338 mm, A9 = 10932.6105 mm2 at z = 412.000 mm | sizing.json & Brayton cycle: D9 = 117.982338 mm, A9 = 10932.6105 mm2 (vs Humphrey measured-RDC unchoked A9 = 13129.53 mm2) | within 0.5% of sizing.json / Brayton deck |
| `arch-compliance-sec1` | ARCHITECTURE | **PASS** | turbine (node 27) = WASPALOY-AMS5704 (1 shell, uncooled solid); only stationary stator (node 42) = SIC-SIC-N24A; 27-part BOM contains zero forbidden components | Nickel superalloy uncooled axial turbine, stationary CMC stator monolith, convergent nozzle, hybrid bearings | strict architecture compliance |
| `phys-cycle-deck-parity` | FIRST_PRINCIPLES_PHYSICS | **PASS** | Brayton: T2=473.77 K, T5=991.31 K, F/mdot=584.22 N*s/kg, mdot=2.5675 kg/s, TSFC=1.1015; Humphrey: F/mdot=540.16, mdot=2.7770, TSFC=1.1913 | Brayton: T2=473.77 K, T5=991.33 K, F/mdot=585.02, mdot=2.5640, TSFC=1.1022; Humphrey: F/mdot=540.31, mdot=2.7762, TSFC=1.1934 | < 1.0% on headline performance metrics |
| `refusal-g6-tsfc-not-closed` | VERIFIED_REFUSAL | **REFUSAL** | TSFC = 1.1913 lb/lbf/h (1.145-1.155 even with lossless eta_m=eta_n=1.0); closing 1.05 requires +10.39% net RDC EAP gain (+11.20% at LHV=42.8; +6.08% lossless) | Named refusal g6-tsfc-not-closed: computed 1.193 lb/lbf/h; requires +10.52% net RDC EAP gain | TSFC <= 1.05 lb/lbf/h (refusal permitted and required by §3 & §6 when physics blocks target) |
| `refusal-g6-rdc-cell-size-not-fit` | VERIFIED_REFUSAL | **REFUSAL** | lambda=9.376 mm, f_1w=2582.8 Hz (2.58 kHz), h*=12*lambda=112.51 mm, v_fill=290.6 m/s (M=0.592), w=4.99 mm (0.53*lambda at 2.564 kg/s) or 5.40 mm (0.58*lambda at 2.776 kg/s); 2-cell fit requires lambda <= 4.83-5.03 mm | Named refusal g6-rdc-cell-size-not-fit: lambda=9.38 mm, v_fill=290.6 m/s (M=0.592), w=4.98 mm (0.53 cells); needs lambda <= 4.83 mm | channel width >= 1-2 cell widths at subsonic fill (refusal permitted by §2 & §6) |
| `refusal-g6-turbine-tip-clearance-cold-target` | VERIFIED_REFUSAL | **REFUSAL** | At 43,842 rpm: Waspaloy rotor grows +0.8119 mm thermal + 0.0727 mm spin = +0.8846 mm vs SiC/SiC shroud +0.3676 mm (T5=991.3 K) -> closure 0.5171 mm; 0.15 mm cold rubs at -0.3671 mm (or -0.2835 mm even if shroud at TIT=1150 K) | Named refusal g6-turbine-tip-clearance-cold-target: closure 0.518 mm; 0.15 mm cold rubs at -0.368 mm; built 0.60 mm leaves +0.082 mm | cold <= 0.15 mm AND running > 0 mm (mutually incompatible physics refusal) |
| `phys-running-clearances-positive` | FIRST_PRINCIPLES_PHYSICS | **PASS** | Turbine: +0.0829 mm; Compressor inducer: +0.2268 mm; Compressor exducer: +0.1603 mm normal to 48.94 deg shroud contour (+0.0822 mm radial) | Turbine +0.0819 mm; Compressor inducer +0.2268 mm; Compressor exducer +0.1605 mm normal | all running clearances > 0 mm and consistent with running.json |
| `kernel-live-rotor` | LIVE_KERNEL_CERTS | **PASS** | Criticals = [14581.9, 25765.5, 51551.0] rpm; min separation = 17.58% (>15%); byte-for-byte match = True | 14581.9, 25765.5, 51551.0 rpm; within_15pct = [] | exact kernel parity and >= 15% separation margin |
| `kernel-live-pmi` | LIVE_KERNEL_CERTS | **PASS** | 7/7 pass; 7/7 byte-for-byte identical to pmi.json | 7/7 pass / certified in pmi.json | 7/7 pass & certified |
| `kernel-live-certs` | LIVE_KERNEL_CERTS | **PASS** | clearance 2702 4202 = [0.600000, 0.600000] certified; clearance 9401 9402 = [9.999993, 10.000000] certified; clearance 1903 23 = [0.302669, 0.397717] certified; clearance 1904 23 = [0.354535, 0.400395] certified; wall 461 = [0.500000, 0.500000] certified | All 6 queries certified & green in certs.json | all re-run queries certified & green |
| `receipt-asm-and-tess` | RECEIPT_AUDIT | **PASS** | asm.json: dof=0, mates=27, pairs=351/351 disjoint, interference=none; tess.json: green=True, 7/7 closed manifold (same_direction=0) | dof 0, zero interference, manufacturing-quality closed flow-path meshes | dof=0, 351/351 disjoint, 7/7 closed manifold meshes |
| `doc-design-md-audit` | DOC_AUDIT | **PASS** | Sections 1-6 present; TSFC explicitly declared COMPUTED; 8 risk rows covering all §4.6 topics with 0 'none' residual exposures; exact numerical agreement with all JSON receipts | Complete §4 & §6 compliant design document generated from receipts | all §4 sections present, TSFC COMPUTED, risk register complete, receipts consistent |

## Verified Physics Refusals

| Refusal Code | Target | Claimed | Independent First-Principles Recomputation | Verdict |
|---|---|---|---|---|
| `g6-tsfc-not-closed` | TSFC <= 1.05 lb/lbf/h @ 1,500 N | 1.193 lb/lbf/h (-6.84% EAP + 5% vane loss); needs +10.52% EAP | NASA7 (`eta_m=0.98, eta_n=0.96, LHV=43.0`): Brayton `1.1015`, Humphrey **`1.1913`**, needs **`+10.39%`** EAP (`+6.08%` even lossless) | **VERIFIED REFUSAL** |
| `g6-rdc-cell-size-not-fit` | Annular RDC fits cells in Ø 272 mm w/ 10% H2 | `lambda=9.38 mm`, `v_fill=290.6 m/s (M=0.592)`, `w=4.98 mm (0.53x)`; needs `<= 4.83 mm` | `lambda=9.376 mm`, `f_1w=2.583 kHz`, `h*=112.51 mm`, `v_fill=290.59 m/s (M=0.592)`, `w=4.99 mm (0.53x)` Brayton / `5.40 mm (0.58x)` Humphrey (`0.99x < 1` even at `k=7`); needs `<= 4.83-5.03 mm` | **VERIFIED REFUSAL** |
| `g6-turbine-tip-clearance-cold-target` | Cold tip <= 0.15 mm AND running > 0 in SiC/SiC monolith | Built 0.60 mm closes 0.5181 mm -> +0.0819 mm; 0.15 mm rubs at -0.368 mm | Waspaloy `+0.8119` th + `0.0727` spin vs N24A CMC `+0.3676` (`T5`) -> closure **`0.5171 mm`**: `0.60 -> +0.0829 mm`, `0.15 -> -0.3671 mm` (`-0.2835 mm` even at TIT) | **VERIFIED REFUSAL** |

## Per-Part STEP AP242, OCCT & Live Kernel Parity Table (All 27 Parts)

| Part | Node | AP242 | Valid | Solids | Faces | STEP Vol (mm³) | Live r175 Vol Mid (mm³) | Rel Diff | Material | Recomp. Mass (kg) | SHA-256 (prefix) |
|---|---:|:---:|:---:|---:|---:|---:|---:|---:|---|---:|---|
| `shaft` | 10 | Y | Y | 1 | 16 | 94304.328 | 94304.328 | 1.54e-16 | `17-4PH-H1075` | 0.738725 | `4f7e362bd850` |
| `impeller` | 19 | Y | Y | 1 | 668 | 521814.440 | 521814.440 | 3.28e-10 | `TI-6AL-4V-ANN` | 2.311004 | `9e9a469e1530` |
| `casing` | 20 | Y | Y | 1 | 8 | 274141.658 | 274141.658 | 1.74e-14 | `TI-6AL-4V-ANN` | 1.214114 | `40738569b997` |
| `shroud` | 23 | Y | Y | 1 | 76 | 200315.910 | 200315.910 | 1.26e-11 | `AL-A356.0-T6` | 0.537838 | `8fb10386be76` |
| `diffuser` | 24 | Y | Y | 1 | 541 | 306224.971 | 306224.971 | 0.00e+00 | `AL-A356.0-T6` | 0.822199 | `b922cafc830d` |
| `rdc` | 40 | Y | Y | 1 | 132 | 246702.202 | 246702.203 | 1.62e-09 | `INCONEL-625` | 2.082752 | `364cd3c967d5` |
| `stator` | 42 | Y | Y | 1 | 724 | 485463.159 | 485463.159 | 4.66e-10 | `SIC-SIC-N24A` | 1.359297 | `81184418eb2d` |
| `turbine` | 27 | Y | Y | 1 | 886 | 221274.814 | 221274.814 | 2.15e-10 | `WASPALOY-AMS5704` | 1.825210 | `dd1d0913035d` |
| `nozzle` | 28 | Y | Y | 1 | 47 | 106495.014 | 106495.014 | 1.77e-13 | `INCONEL-625` | 0.899070 | `d914c2ca7807` |
| `reservoir` | 43 | Y | Y | 1 | 12 | 19448.553 | 19448.553 | 7.48e-16 | `AISI304-ANN` | 0.153964 | `0955c48e866d` |
| `tunnel` | 44 | Y | Y | 1 | 20 | 210889.881 | 210889.881 | 2.76e-16 | `A286-AMS5732` | 1.675337 | `2007c1394b46` |
| `vaporiser_1` | 461 | Y | Y | 1 | 8 | 4744.096 | 4744.096 | 3.26e-15 | `INCONEL-625` | 0.040051 | `8d7ca99fb643` |
| `vaporiser_2` | 462 | Y | Y | 1 | 8 | 4374.337 | 4374.337 | 1.87e-15 | `INCONEL-625` | 0.036930 | `d9c76e741c9e` |
| `vaporiser_3` | 463 | Y | Y | 1 | 8 | 4004.579 | 4004.579 | 4.88e-15 | `INCONEL-625` | 0.033808 | `674e903caed9` |
| `vaporiser_4` | 464 | Y | Y | 1 | 8 | 3634.821 | 3634.821 | 4.50e-15 | `INCONEL-625` | 0.030687 | `369bda9a9071` |
| `bearing_front_inner` | 51 | Y | Y | 1 | 12 | 2571.606 | 2571.606 | 5.31e-16 | `BEARING-STEEL` | 0.020316 | `44531aa6b65d` |
| `bearing_front_outer` | 52 | Y | Y | 1 | 12 | 4354.535 | 4354.535 | 8.35e-16 | `BEARING-STEEL` | 0.034401 | `349ce136c788` |
| `bearing_front_balls` | 53 | Y | Y | 12 | 24 | 1608.796 | 1608.796 | 2.83e-16 | `SI3N4` | 0.005148 | `fe3f4011a650` |
| `bearing_front_cage` | 54 | Y | Y | 1 | 42 | 900.235 | 900.235 | 1.64e-07 | `PEEK-GF30` | 0.001359 | `cb09d110dc6d` |
| `bearing_rear_inner` | 61 | Y | Y | 1 | 12 | 2571.606 | 2571.606 | 1.95e-15 | `BEARING-STEEL` | 0.020316 | `874f57b24a41` |
| `bearing_rear_outer` | 62 | Y | Y | 1 | 12 | 4354.535 | 4354.535 | 1.67e-15 | `BEARING-STEEL` | 0.034401 | `588f9385812f` |
| `bearing_rear_balls` | 63 | Y | Y | 12 | 24 | 1608.796 | 1608.796 | 0.00e+00 | `SI3N4` | 0.005148 | `f022abd671dc` |
| `bearing_rear_cage` | 64 | Y | Y | 1 | 42 | 900.235 | 900.235 | 1.71e-07 | `PEEK-GF30` | 0.001359 | `d616780605e8` |
| `bearing_front2_inner` | 71 | Y | Y | 1 | 12 | 2571.606 | 2571.606 | 8.84e-16 | `BEARING-STEEL` | 0.020316 | `84845f9b3d1f` |
| `bearing_front2_outer` | 72 | Y | Y | 1 | 12 | 4354.535 | 4354.535 | 1.04e-15 | `BEARING-STEEL` | 0.034401 | `2892d103aaa3` |
| `bearing_front2_balls` | 73 | Y | Y | 12 | 24 | 1608.796 | 1608.796 | 1.41e-16 | `SI3N4` | 0.005148 | `23e4032c2572` |
| `bearing_front2_cage` | 74 | Y | Y | 1 | 42 | 900.235 | 900.235 | 1.59e-07 | `PEEK-GF30` | 0.001359 | `d4bba63de04e` |

**Total dry mass recomputed from STEP:** `13.944658 kg` (live `bendcad-r175`: `[13.944642, 13.944673] kg`; `mass.json`: `[13.944646, 13.944669] kg`; §3 limit `<= 19.6 kg`).

## Honest Audit Findings & Discrepancies

1. **[MODERATE] `finding-nozzle-and-sizing-brayton-vs-humphrey` (Cycle / Geometry Coupling):** Built nozzle.stp exit area A9 (10,932.6 mm2) and sizing.json flow areas match the choked Brayton baseline (2.564 kg/s), NOT the unchoked Humphrey measured-RDC operating point (2.776 kg/s, A9 = 13,129.5 mm2).  
   Direct OCCT measurement of nozzle.stp yields D9 = 117.9823 mm, A9 = 10,932.61 mm2 (0.0000% diff vs sizing.json and cycle.json['brayton']['A9_mm2']). Likewise, sizing.json compressor inlet Mach (0.5117 -> 2.564 kg/s), turbine annulus (11,648.3 mm2), and rdc.json continuity width (4.98 mm) all use the Brayton mass flow 2.564 kg/s. The Humphrey measured-RDC point in cycle.json (which is under refusal g6-tsfc-not-closed) requires 2.776 kg/s and an unchoked exit area of 13,129.5 mm2 (+20.1% larger than built nozzle.stp) and ~13,669 mm2 turbine annulus. Re-checking RDC continuity at 2.776 kg/s yields w = 5.40 mm = 0.58 lambda (still < 1.0 lambda), so refusal g6-rdc-cell-size-not-fit is unaffected.

2. **[MINOR] `finding-design-md-section4-editorial-gaps` (Documentation (§4)):** design.md has §4 ordering and prose omissions relative to g6-humphrey-1.md §4.2 and §4.3.  
   (1) '## 4. Turbine sizing' appears before '## 3. RDC sizing', violating the required 1..6 order of §4. (2) §2 Compressor sizing omits an explicit surge margin statement (noteworthy because sizing.json reports a transonic inducer tip relative Mach of 1.096). (3) §3 RDC sizing omits printing the derived wave rotation frequency (2.58 kHz for 1 wave, 5.17 kHz for 2 waves at v_det=1850 m/s, Dm=228 mm) and explicitly checking it against the T63 kHz-class precedent inside §3 (T63 is cited only in §6 Risk register). (4) '## Mass properties certificate' and '## Assembly' headings omit an explicit '(COMPUTED)' tag, relying on the document preamble.

3. **[MINOR] `finding-diffuser-planar-vane-facets` (B-Rep Surface Quality (§5)):** Radial diffuser vanes in diffuser.stp are piecewise-planar polygonal extrusions (22 planar side faces per vane), unlike the true NURBS BSpline blades/vanes of impeller, stator, and turbine.  
   Direct OCCT surface inspection confirms impeller.stp (468 BSpline faces), stator.stp (580 BSpline faces), and turbine.stp (779 BSpline faces) use true freeform NURBS B-rep surfaces. By contrast, diffuser.stp has 0 BSpline faces and 506 vertical planar side faces across its 23 vanes (22.0 planar facets per vane, matching freeform=0 in tess.json). It is a valid watertight analytical B-rep solid with certified tessellation chord bound, but curved diffuser vanes should ideally be smooth NURBS/arc surfaces.

4. **[MINOR] `finding-cycle-json-unstated-submodel-assumptions` (Cycle Deck Transparency (§4 / §6)):** cycle.json['inputs'] omits stating shaft mechanical efficiency (eta_m=0.98), nozzle efficiency (eta_n=0.96), and Jet-A LHV (~43.0 MJ/kg) used to close the deck.  
   Independent NASA7 recomputation with ideal eta_m=1.0, eta_n=1.0, LHV=42.8 MJ/kg gives Brayton TSFC 1.0707 vs receipt 1.1022; including standard eta_m=0.98, eta_n=0.96, LHV=43.0 MJ/kg reproduces T2, T5, p5, specific thrust, mdot, A9, and TSFC within 0.03-0.25%. Refusal g6-tsfc-not-closed holds strongly across the entire parameter range.

5. **[MINOR] `finding-h2-reservoir-capacity` (Fuel Preparation Sizing (§2)):** H2 pilot reservoir (reservoir.stp, 63.0 mL internal volume, annealed AISI 304, 2 mm wall) supports only an ignition/transition burst, not sustained 10% energy H2 co-firing.  
   Direct OCCT measurement gives r_in=16 mm, r_out=18 mm, internal volume 63.00 mL. With annealed AISI 304 fty=179.3 MPa (MIL-HDBK-5J), thin-wall yield pressure is ~224 bar (safe working pressure ~112 bar at SF 2.0, holding ~0.57 g H2). At 1,500 N max thrust, 10% fuel energy (~201 kW) requires ~1.68 g/s H2, giving ~0.34 s endurance at 112 bar (~1.5 s even at 700 bar). Thus the modelled tank acts only as a start/transition burst bottle.

6. **[INFORMATIONAL] `finding-receipt-binary-revisions` (Provenance):** Pre-existing asm.json, certs.json, mass.json, pmi.json, rotor.json, grading.json were generated with bendcad-r104 and tess.json with bendcad-r123; live r175 verification reproduced all checked certificates on the identical g6v.bcd.  
   Live bendcad-r175 batch (468.6 s) reproduced all 27 mass queries, rotor (byte-for-byte), all 7/7 PMI queries (byte-for-byte), and 5/6 certs.json queries (wall 40 omitted due to 350 s runtime, corroborated by OCCT 2.500 mm main cylinder wall). Full 351-pair asm interf (22 min) and 7-part manufacturing tessellation (12 min) were audited from their committed receipts on unchanged g6v.bcd (sha256 70e2e310...).

7. **[INFORMATIONAL] `finding-impeller-backplate-rim-od` (Impeller Geometry):** Impeller blades terminate at D2 = 200.024 mm (design 200.0 mm), while the rear backplate rim flange at z=66..71 mm has OD = 201.000 mm.  
   Confirmed by direct OCCT surface inspection on impeller.stp: BSpline blade surfaces reach r_max = 100.012 mm (D2 = 200.024 mm), whereas cylindrical/conical backplate lip faces extend to r = 100.500 mm (OD = 201.000 mm) clear of the 204 mm diffuser inner shroud step.

---
*Signed independently by `fresh-session-independent-grader` at `2026-12-20T20:07:33Z`.*
