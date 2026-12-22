# Gate G5 (Micro Turbojet) — Independent Fresh-Session Grading Report

- **Timestamp (UTC):** `2026-12-20T23:32:21Z`
- **Overall Verdict:** **`FAIL`** (`22 pass`, `2 verified_refusal`, `4 fail`, `28 total`)
- **Canonical Binary:** `/home/jesse/bc/bendcad-r175` (SHA-256 `a3555c701a78be7ab8056b3f2e6df0c0783077b22c5989aee87c086c3453b6f1`)
- **Design DB:** `/home/jesse/g5/g5.bcd` (SHA-256 `4d639ed144fbda1c9776068bf221affb46d7ab873d62452ad4b51b4f7449c8e4`)
- **Export Dir:** `/home/jesse/g5/export_r175/` (`manifest.json` SHA-256 `1260ee8bafc81681786b9cadee5d8a8e9972259023ffcd3291e1cd033f0a982e`; `g5_assembly.stp` SHA-256 `9ad1d70b9101aa0a5ee841046f7a98a9cc26bdc873c84fcb70c4e54a631d4cff`)
- **Independent Geometry Kernel:** OpenCascade (`OCP 7.8` via WSL Python 3.14), `scipy`, `numpy`, `trimesh`
- **Isolation Confirmation:** Zero files under `tools/g5/` or `tools/g6/` were listed, read, grepped, or imported. Neither pre-existing `fresh_grading.json` nor `fresh_grading.md` was read prior to completing this audit.

---

## Executive Summary

The exported B-rep geometry, mass properties, rotor balance, assembly placement, casing-vs-diffuser clearance, thermal ISO 286 bearing fits, 19 manufacturing STLs, 1-D cycle & nozzle area, Timoshenko rotor critical speeds, and Campbell/forced-response blade dynamics are **mathematically and geometrically strong** (`22/28` checks pass cleanly, with `< 1.4e-7` non-screw volume parity, `< 5e-6` helical screw volume parity, `0` unexpected assembly interferences out of `861` solid pairs, and `< 0.08%` independent Timoshenko FE rotor critical-speed agreement). Both declared refusals (`g5-impeller-envelope-70mm` and `g5-ap242-pmi-kernel-subset`) are **physically/technically genuine and transparently disclosed** (`2/28` verified refusals).

However, **4 undisclosed Gate G5 requirements fail direct independent verification** without a named refusal, requiring an overall verdict of **`FAIL`** per Gate §5 (*"A clean refusal is a valid outcome. A decorated miss is not."*):

1. **`pmi_dim_geometry_parity` (§4/§5) — FAIL:** Unbound AP242 `DIMENSIONAL_SIZE` entities embedded in the exported shop `.stp` files contradict the actual built OCCT geometry on 3 manufactured parts by `0.93–3.00 mm`:
   - `intake.stp` (`#579`, `#597`): PMI states `flange_od = 78.0 [77.9, 78.1] mm` and `length = 13.0 [12.9, 13.1] mm`, whereas OCCT measures **`flange_od = 76.0000 mm`** (`-2.0 mm`) and **`length = 16.0000 mm`** (`+3.0 mm`, `Z = [-24.0, -8.0]`, confirmed in `g5.bcd` node `2901`).
   - `exhaust.stp`: PMI states `length = 62.0 [61.9, 62.1] mm`, whereas OCCT measures **`length = 61.0000 mm`** (`Z = [169.0, 230.0]`, `-1.0 mm`).
   - `impeller.stp` (`#49487`): PMI states `inducer_d = 48.0 [47.97, 48.03] mm`, whereas OCCT measures **`48.9322 mm`** at the inducer leading edge (`z = 2.0`, `+0.93 mm`).
   - *(Minor additional PMI defects: `spacer.stp` built bore is `8.0000 mm` vs PMI `8.02 [8.01, 8.04] mm`; `glow_plug`/`fuel_adapter`/`lube_adapter` model M5x0.8 6g OD at `4.952 mm` vs PMI `[4.96, 5.00] mm`; `diffuser`/`ngv` encode dimensionless `vane_count` with `LENGTH_MEASURE` in millimetres.)*
2. **`blade_root_blends_and_5axis_corner_radius` (§2/§4) — FAIL:** Gate §2 requires *"every internal corner radius at least the tool radius"* (`R >= 1.0 mm`), Gate §4 requires *"impeller and turbine blades with their true surfaces and root blends"*, and `design.md` §11 claims *"root fillet radius set >= 1.0 mm = tool radius."* Direct OCCT dihedral-angle inspection proves **`impeller.stp` has `3,708` sharp blade-to-hub edges (`48.3°–132.8°`, `0` smooth `<= 15°`)** and **`turbine.stp` has `4,022` sharp blade-to-hub edges (`79.5°–95.2°`, `0` smooth)**, and `g5.bcd` contains zero fillet/blend operators (`node 1999 = (union 1901 1960)`, `node 2799 = (union 2701 2771)`).
3. **`tapped_holes_semantic_threads` (§4) — FAIL:** Gate §4 requires *"tapped holes as semantic thread features."* While shaft (`2x M8x1 6g`), lock nuts (`2x M8x1 6H`), casing ports (`3x M5x0.8 6H`), pre-transform glow/adapter base nodes (`310007`/`360009` `M5x0.8 6g`, not propagated to final nodes `31/33/35`), and the 3 modelled helical M3 screws (`50/51/52`) certify, **0 of the 38 M3 tapped holes** (`Ø2.5 mm` tap drills verified in OCCT on `front_cover`, `diffuser`, `tunnel`, and `exhaust`) carry semantic `(thread ...)` features in `g5.bcd`.
4. **`seals_starter_torque_and_joints` (§1/§4) — FAIL:** Zero seal design nodes exist in `g5.bcd` / `export_r175` (Gate §4: *"nut, fasteners, seals"*); zero starter interface exists in the model or document (Gate §1: *"starter interface"*); and `design.md` contains `0` mentions of torque path, starter interface, seals, O-rings/gaskets, or a joint table naming how every joint is held, located, and sealed (Gate §1).

---

## Full Check Summary (`28` Checks)

| ID | Sec | Status | Key Independent Measurement |
|---|---|---|---|
| `step_ap242_schema_30parts` | §4 | **pass** | 30/30 part `.stp` + `g5_assembly.stp` carry `AP242_MANAGED_MODEL_BASED_3D_ENGINEERING_MIM_LF` |
| `step_occt_solid_validity_30parts` | §4 | **pass** | 30/30 `BRepCheck_Analyzer.IsValid() == True`, 1 solid each |
| `step_vs_live_volume_parity_27nonscrew` | §2/§4/§5 | **pass** | Max `rel_err = 1.34e-7` (`< 1e-6`) vs live `bendcad-r175 mass` & `mass.json` |
| `step_vs_live_volume_parity_3screws` | §4/§5 | **pass** | `3.71e-6` (`4.56e-8` @ `Eps=1e-5`), `3.73e-6`, `4.57e-6` (`< 1e-5`) |
| `dry_mass_and_material_densities` | §2/§5 | **pass** | `2.165296 kg` all parts (`2.131589 kg` excl. screws) vs `mass.json` `[2.165295, 2.165299] kg`, `<= 2.5 kg` |
| `casing_vs_diffuser_interf_clearance` | §2/§4 | **pass** | OCCT `Common = 0.000000 mm³`, radial gap `0.1315 mm`; live `interf 20 24 = disjoint`, `clearance = [0.1244, 0.1314] mm` |
| `assembly_step_validity_and_placement` | §4/§5 | **pass** | `42/42` valid solids at true world coords (`Z=[-24, 230]`, `L=254 mm`, casing `OD=108 mm`) |
| `assembly_dof_and_all_pairs_interference` | §4 | **pass** | Live `asm solve g5_main`: `dof=0`, `shift=0`; OCCT all-pairs: strictly 3 overlaps (`31.485 mm³` M5 threads) |
| `stl_manufacturing_exports_19parts` | §4 | **pass** | 19/19 non-empty, watertight, `0` zero-area tris, max STL-vs-STEP bbox diff `0.0168 mm` |
| `ap242_pmi_kernel_subset_refusal` | §4/§5/§6 | **verified_refusal** | `g5-ap242-pmi-kernel-subset`: 19/19 `DATUM`/`DIMENSIONAL_SIZE`/`FLATNESS` (8/19 `PARALLELISM`), 0/19 texture/location/runout/material |
| `pmi_dim_geometry_parity` | §4/§5 | **fail** | `intake` (`78` vs `76`, `13` vs `16`), `exhaust` (`62` vs `61`), `impeller` (`48.0` vs `48.93`) |
| `iso286_bearing_fits_cold_and_hot` | §2/§4 | **pass** | Live `pmi fits` bit-for-bit match; `G7/h6` `[+0.0051,+0.0391]` & `H6/k5` `[-0.0063,+0.0087]` @ 175°C verified |
| `tapped_holes_semantic_threads` | §4 | **fail** | `0/38` M3 tapped holes carry semantic `(thread ...)` in `g5.bcd`; `31/33/35` lose pre-transform threads |
| `rotor_balance_iso21940_g25` | §2/§5 | **pass** | `e_per=0.2015 µm`; live `balance 27 <= 0.0248 µm`; OCCT 8-part rotor static & couple `e = 1e-6 µm` |
| `cold_and_running_clearances` | §2/§5 | **pass** | All 7 cold gaps verified in OCCT; running turbine tip `0.206–0.215 mm`, comp tip `0.089–0.119 mm` |
| `impeller_envelope_70mm_refusal` | §1/§5/§6 | **verified_refusal** | `g5-impeller-envelope-70mm`: OCCT blade `71.239 mm` / hub `71.600 mm`; CFD `PR=2.190` (`~96–97 N`) justifies refusal |
| `brayton_cycle_offdesign_and_cfd_thrust` | §1/§3/§5 | **pass** | Design `99.3–100.2 N` / real-gas `99.96 N` / CFD `~96.2–97.1 N` in `100 N ± 10%`; nozzle `46.40 mm` (`1690.9 mm²`) |
| `compressor_turbine_geometry_and_triangles` | §1/§3/§5 | **pass** | Counts `6+6 / 6 / 18 / 27 / 23` verified; OCCT turbine TE `-59.3°` vs `-59.2°`, NGV TE `-62.0°` vs `58.9°` |
| `combustor_sizing_and_air_split` | §1/§3 | **pass** | Hastelloy-X `0.500 mm` wall, 111 holes, 6 vaporisers, CFD split `20.36/30.65/48.99%`, `phi_pz=1.20` |
| `bearing_speed_load_and_l10h_life` | §1/§3 | **pass** | SKF 708 CE/HCP4A: `1.69x` speed margin, `n·dm=1.78e6`, ISO 281 `L10h=1259.1 h` (`877–2718 h` for `Y=1.0–1.47`) |
| `stress_and_creep_mil_hdbk_5j` | §1/§3 | **pass** | MIL-HDBK-5J `Fty(T)` exact; 3D B-rep blade root `301–337 MPa < 502.7 MPa`, rupture `1,831–2,856 h >> 25 h` |
| `rotor_critical_speeds_independent_fe` | §2/§5 | **pass** | Indep SciPy Timoshenko FE matches live `bendcad rotor` to `0.011–0.078%`; margin `+17.9% > 15%` |
| `blade_modes_campbell_and_forced_response` | §2/§5 | **pass** | Blade nodes match modal `.bcd`s; Campbell dwell clear; NGV M5 forced `9.14 <= 25.14–25.70 MPa` |
| `blade_root_blends_and_5axis_corner_radius` | §2/§4 | **fail** | Sharp blade-hub edges (`3,708` impeller, `4,022` turbine, `0` smooth); contradicts Gate §2/§4 & `design.md` §11 |
| `min_wall_thicknesses_live_parity` | §2 | **pass** | Live `wall` on `20, 22, 28, 15` matches `walls.json` bit-for-bit |
| `fuel_lube_paths_and_readiness` | §1/§2 | **pass** | Fuel `0.1257 mm²` & lube `0.7854 mm²` paths open (`0` blocked); `readiness.json 10/10` |
| `risk_register_coverage` | §3.7 | **pass** | All 5 required risks documented with evidence, mitigation, and residual exposure |
| `seals_starter_torque_and_joints` | §1/§4 | **fail** | Missing seal nodes, starter interface, torque path, and joint holding/locating/sealing spec |

---

## OCCT vs Live `bendcad-r175` Part Parity Table (All 30 Parts)

| Part | Node | Valid | Sol | AP242 | PMI | Mat | `V_live` (mm³) | `V_occt` (mm³) | Rel Err | OD `2*r_max` (mm) | `Z` Range (mm) |
|---|---:|:---:|---:|:---:|:---:|:---:|---:|---:|---:|---:|---:|
| `shaft` | 10 | T | 1 | YES | T | F | 12122.4129 | 12122.4129 | `0.00e+00` | 10.0000 | -9.00..180.00 |
| `impeller` | 19 | T | 1 | YES | T | F | 34166.4823 | 34166.4824 | `1.91e-09` | 71.6000 | -1.00..30.00 |
| `turbine` | 27 | T | 1 | YES | T | F | 13376.8710 | 13376.8710 | `2.57e-11` | 65.9564 | 162.00..172.00 |
| `nut_front` | 4222 | T | 1 | YES | T | F | 694.7110 | 694.7110 | `1.19e-10` | 15.0111 | -7.50..-1.00 |
| `nut_rear` | 4223 | T | 1 | YES | T | F | 694.7110 | 694.7110 | `1.19e-10` | 15.0111 | 172.00..178.50 |
| `spacer` | 4224 | T | 1 | YES | T | F | 1068.1415 | 1068.1415 | `0.00e+00` | 12.0000 | 145.00..162.00 |
| `bearing_front_inner` | 4201 | T | 1 | YES | F | T | 415.4222 | 415.4222 | `1.04e-09` | 12.2000 | 30.00..37.00 |
| `bearing_front_cage` | 4204 | T | 1 | YES | F | T | 195.3510 | 195.3510 | `1.34e-07` | 17.1000 | 32.50..36.18 |
| `bearing_front_outer` | 4202 | T | 1 | YES | F | T | 838.7856 | 838.7856 | `1.60e-09` | 22.0000 | 30.00..37.00 |
| `bearing_rear_inner` | 4211 | T | 1 | YES | F | T | 415.4222 | 415.4222 | `1.04e-09` | 12.2000 | 138.00..145.00 |
| `bearing_rear_cage` | 4214 | T | 1 | YES | F | T | 195.3510 | 195.3510 | `1.34e-07` | 17.1000 | 140.50..144.18 |
| `bearing_rear_outer` | 4212 | T | 1 | YES | F | T | 838.7856 | 838.7856 | `1.60e-09` | 22.0000 | 138.00..145.00 |
| `spring` | 4221 | T | 1 | YES | F | T | 29.6959 | 29.6959 | `1.08e-15` | 21.8000 | 37.00..37.40 |
| `tunnel` | 15 | T | 1 | YES | T | F | 54309.0556 | 54309.0556 | `4.48e-12` | 46.0000 | 28.00..145.00 |
| `front_cover` | 23 | T | 1 | YES | T | F | 56685.2913 | 56685.2894 | `3.37e-08` | 106.3000 | -8.00..25.60 |
| `intake` | 29 | T | 1 | YES | T | F | 13911.4928 | 13911.4928 | `7.14e-10` | 76.0000 | -24.00..-8.00 |
| `diffuser` | 24 | T | 1 | YES | T | F | 31282.9699 | 31282.9702 | `8.74e-09` | 106.1361 | 18.60..40.00 |
| `liner` | 22 | T | 1 | YES | T | F | 22015.1450 | 22015.1449 | `5.42e-10` | 92.0000 | 50.00..150.50 |
| `fuel_ring` | 30 | T | 1 | YES | T | F | 1120.9927 | 1120.9927 | `2.07e-10` | 111.0180 | 44.00..53.00 |
| `lube_tube` | 34 | T | 1 | YES | T | F | 99.6670 | 99.6670 | `2.85e-16` | 111.0180 | 41.00..43.00 |
| `ngv` | 26 | T | 1 | YES | T | F | 20607.1628 | 20607.1627 | `2.00e-10` | 90.9000 | 145.00..174.00 |
| `casing` | 20 | T | 1 | YES | T | F | 43778.9457 | 43778.9457 | `7.61e-11` | 118.2709 | 14.00..175.00 |
| `exhaust` | 28 | T | 1 | YES | T | F | 44719.3167 | 44719.3167 | `5.35e-10` | 106.3000 | 169.00..230.00 |
| `glow_plug` | 31 | T | 1 | YES | T | F | 390.6026 | 390.6026 | `2.91e-16` | 130.0346 | 80.38..89.62 |
| `fuel_adapter` | 33 | T | 1 | YES | T | F | 261.3134 | 261.3134 | `0.00e+00` | 136.0331 | 41.46..49.54 |
| `lube_adapter` | 35 | T | 1 | YES | T | F | 261.3134 | 261.3134 | `2.18e-16` | 136.0331 | 37.96..46.04 |
| `ball` | 13 | T | 1 | YES | F | T | 32.7372 | 32.7372 | `3.79e-08` | 18.9690 | 1.52..5.48 |
| `screw_m3x6`* | 50 | T | 1 | YES | F | T | 103.2447 | 103.2443 | `3.71e-06` | 5.6800 | -3.00..6.00 |
| `screw_m3x8`* | 51 | T | 1 | YES | F | T | 114.6663 | 114.6659 | `3.73e-06` | 5.6800 | -3.00..8.00 |
| `screw_m3x10`* | 52 | T | 1 | YES | F | T | 126.0879 | 126.0873 | `4.57e-06` | 5.6800 | -3.00..10.00 |

*\*Helical screws evaluated with `BRepGProp.VolumeProperties_s(..., Eps=1e-4)` (`screw_m3x6` reaches `4.56e-08` at `Eps=1e-5`).*

---

## Independent Physics & Engineering Audit Highlights

- **Rotor Dynamics (Timoshenko Beam FE, Synchronous Forward Whirl):** Independent Python/SciPy FE solver using OCCT-extracted disc inertias (`impeller`: `m=0.094572 kg, Jd=23.232, Jp=36.597 kg·mm²`; `turbine`: `m=0.109970 kg, Jd=17.626, Jp=33.962 kg·mm²`) and independently recomputed Hertzian bearing stiffness (`k_rad = 59,781 N/mm`) reproduces live `bendcad-r175 rotor` within **`0.011%–0.078%`**:
  - Cold (`293.15 K`): `[44,652, 89,185, 142,901]` vs live `[44,647, 89,145, 142,789] rpm`
  - Running (`448.8 K`): `[43,230, 86,819, 139,825]` vs live `[43,225, 86,782, 139,718] rpm` (closest margin `+17.9% > 15%`).
- **Clearances & Growth:** All 7 cold gaps verified positive directly in OCCT (`turbine tip = 0.3018 mm`, `compressor tip >= 0.223 mm`, `impeller-diffuser radial/axial = 0.500 mm`, `impeller-tunnel = 0.500 mm`, `turbine-exhaust cone = 2.000 mm`, `turbine disc rim front to NGV hub rear = 1.500 mm` at `r = 20.4–21.5 mm`). Independent thermal + Timoshenko centrifugal growth confirms all running clearances stay strictly positive at both RT `E` and hot `E(T)` (`turbine tip 0.206–0.215 mm`, `compressor tip 0.116–0.119 mm` at inducer `r = 25 mm` and `0.089–0.091 mm` at exducer `r = 35.62 mm`).
- **Secondary Documentation & Receipt Caveats (non-fatal, recorded for completeness):**
  - `g5_assembly.stp` flattens all 42 solids under a single `PRODUCT('BENDCAD')` (`NAUO = 0`) and omits the 38 M3 screws (which exist only as 3 prototype `.stp` files and in `mass.json`).
  - `design.md` §9 lists 7 clearance rows while `running/running.json` has 6 rows (and `design.md` §13 says "across all 6 pairs"), and `design.md` §9 truncates the 4 `pmi fits` kernel output strings mid-number.
  - `fem/stress.json` 1-D blade pull (`2,934.3 N`, `314.6 MPa`, `2,856 h`) is `7.2%` below the exact 3D B-rep blade pull (`3,146.8 N`) used in `running/running.json` and `clear/blades.json`; margins remain ample under both (`300.7 MPa` on OCCT `10.465 mm²` root area, `337.4 MPa` on `9.328 mm²`, rupture life `1,831–2,856 h >> 25 h`).
  - `sizing_full.json` states turbine axial chord `bx = 9.0 mm` (`Z = 0.718`) vs OCCT measured `7.678 mm` (`Z = 0.84`), and 1-D cosine diffuser throat `618.2 mm²` vs actual 2D 6-vane gap `32.0 mm` (`~1,159 mm²`).
  - `fuel/paths.json` and `lube/paths.json` were generated on `g5p.bcd` / `bendcad-r1j` rather than re-run on `g5.bcd` / `bendcad-r175`.
  - Live `bendcad-r175 balance 19` (impeller alone) is `undecided` (`<= 0.368 µm` vs `0.2015 µm`) due to Bezier patch interval width, whereas OCCT exact geometry gives `< 1e-6 µm`.

---

## Verified Named Refusals

1. **`g5-impeller-envelope-70mm` — `verified_refusal`:** OCCT confirms `impeller.stp` blade OD = `71.239 mm`, hub OD = `71.600 mm` (`+1.24 mm` over Gate §1 `70 mm` cap). At 3-level converged OpenFOAM CFD `PR = 2.190` / `mdot = 0.2663 kg/s`, static thrust is `~96.2–97.1 N`, leaving only `~6–7 N` above the `90 N` floor — verifying the physical tradeoff preventing `D2 <= 70 mm` on the Campbell-clear 6-fold stage. Transparently disclosed in `design.md` and `sizing_full.json`.
2. **`g5-ap242-pmi-kernel-subset` — `verified_refusal`:** Direct STEP entity parsing confirms 19/19 manufactured `.stp` files embed `DATUM`, `DATUM_FEATURE`, `DIMENSIONAL_SIZE`, `FLATNESS_TOLERANCE` (8/19 `PARALLELISM_TOLERANCE`), while 0/19 embed `SURFACE_TEXTURE`, `DIMENSIONAL_LOCATION`, `CIRCULAR_RUNOUT_TOLERANCE`, or merged `MATERIAL_DESIGNATION` (11/11 `step`-exported standard parts embed `MATERIAL_DESIGNATION`). Transparently disclosed in `design.md` and `pmi.json` (but does not cover the erroneous dimensional numbers cited in `pmi_dim_geometry_parity`).
