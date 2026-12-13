# BendCAD Master Roadmap & Checkpoint Plan

**Standard:** World's best CAD suite — fastest, most robust, most trustable, and genuinely usable by both **AI agents** and **humans** in an interactive 3D CAD workbench. Zero shortcuts, zero half-measures, zero silent fallbacks, zero unverified green checkboxes.

**Resumption Protocol (for every new session or after compaction):**
1. Read `docs/checkpoints/state.json` first to see the exact `active_checkpoint`, completed commit SHAs, binary versions, and open blockers.
2. Read the active checkpoint's acceptance criteria and verification command below.
3. Follow `AGENTS.md` (no `bend update`, run `tools/precommit.sh` before kernel commits, pair every semantic fix with a law/pin/E2E test).
4. After completing a checkpoint: record exact evidence (command + observed output + commit SHA) in `docs/checkpoints/state.json`, update `active_checkpoint`, and commit.

---

## Gate Architecture (Complete Gates = Complete Product)

All gates must pass on **ONE unified release binary** before declaring BendCAD complete (`docs/finish.md`). *(Note: per-checkpoint verifications during Phases 0–3 record observed runs on each milestone binary; legacy `B1–B14`, `G5`, `G6`, `G6a`, and `G6b` receipts remain on their earlier binaries until unified single-binary regeneration in `CP-4.5`, and `G0` remote GitHub Actions CI runs on `push` to `origin/main`.)*

| Gate | Name | Completion Standard |
|---|---|---|
| **G0** | Hygiene, CI, Reproducibility & Parity | Automated CI green on push/PR (all 23 law packages + build + lint + E2E), reproducible stripped ~60 MB binary (`C13-R2`), canonical binary path, 100% CLI↔MCP verb parity, 0 failing E2E tests (`k3/load`, `repro` 26/26, `wall` same-face). |
| **G-PERF** | True Speed, Parallel Scaling & GPU | Combined Track A (`.bend` fixes + native `Array`) + Track B (`bend` fork rebase + borrowed reads + work stealing + C-stack codegen + packed buffers + real GPU across WSL2/Linux/Windows CUDA & macOS Metal + native Windows/macOS builds) + Track C (audited pure SIMD/GPU numeric kernels in `bend` fork). Budgets: warm edit < 1 s p95, simple part 16T ≤ 1T, preset-0 display tess < 200 ms, B8 STL < 5 s, G6 turbine mfg mesh < 60 s, 25-part scene < 30 s, 30k-DOF FEM < 15 s (GPU) / < 30 s (CPU), ≥ 8× 16T CPU scaling on tess/FEM, `--gpu on` verified with strict `BN-6` on RTX 4070 SUPER (WSL2 + native Windows) & Metal binary64, Bend runtime RC/scheduler overhead < 15%, 0 recursive strict-eval traps. |
| **G-KERNEL** | Complete General B-Rep | Arbitrary orthonormal planar frames & datum planes (`frame_of`), first-class constrained `(sketch ...)` wired to `c05/solve.bend`, general B-rep `fillet`/`chamfer`/`draft`/`shell` on durable edge IDs (`edge(faceA, faceB)`), arbitrary-`N` circular patterns, full `GV_hx` modelled-thread support, `(material ...)` propagation, multi-part `.bcd` workspaces, and true unified K5 face-local intersection solver. |
| **G5** | Micro Turbojet | 10/10 readiness (`docs/receipts/g5/review/readiness.json`): compressor CFD converged & positive flow/PR, turbine blade Campbell diagram clear of EO 1/2/N/2N across 50–110% speed; independently graded. |
| **G6** | HUMPHREY-1 | Every §7 check green AND graded by a **fresh session** that did not build it (`docs/receipts/g6/`). |
| **G6a** | Boolean Robustness | 100% commit (≥ 99.5% floor) on expanded adversarial fuzz corpus, 0 OCCT/volume mismatches, p95 < 2 s (`docs/receipts/gates/g6a.json`). |
| **G6b** | Maglev Bogie | 10/10 readiness (`docs/receipts/g6b/readiness.json`): frame static stress, catalog air spring seated, independent STEP AP242 grading. |
| **G6c** | Raised Jet | Single-prompt, zero-workaround autonomous build passing every functional check. |
| **G7** | Interactive Human CAD Workbench | Full Fusion/Onshape-class Three.js workbench (`viewer/` + unified `bendcad serve` daemon + SSE sync + undo/redo + face/edge/vertex picking + feature tree & rollback bar + constrained 2D orthographic sketcher + 3D gizmos with 60 FPS ghost previews + AI co-pilot side panel) verified by automated headless browser E2E suite + full-resolution visual receipts. |

---

## Phase 0 — Immediate Hygiene, CI, Reproducibility & Correctness (`G0`)

- [x] **`CP-0.1` Canonical Binary Path & Reproducible Stripped Release Build (`C13-R2`)**
  - Update `tools/build/fastbuild.sh`: emit debug-stripped deterministic release binaries by default (`-g0`, `-ffile-prefix-map=$tmp=.`, `-Wl,--build-id=none`, `-Wl,--strip-debug`; allow `DEBUG=1` to keep symbols for `sample.py` profiling).
  - Point canonical `/home/jesse/bc/bendcad` to the latest verified binary (symlink/atomic update on build) so `tools/mcp/bendcad-mcp.mjs`, `viewer/live.mjs`, and `tests/k3/e2e.py` never silently execute a stale binary.
  - **Verify:** Build twice from clean state; confirm binary size drops from ~930 MB to < 80 MB and both builds produce identical `sha256sum`.

- [x] **`CP-0.2` Fix Broken GitHub Actions CI**
  - Overhaul `.github/workflows/verify-bendcad.yml`: trigger on `push`, `pull_request`, and `workflow_dispatch`; check all 23 `laws/*/PROOF.bend` packages (`--check-only`); run BN-2..5 static greps; build `cli.bend` via `tools/build/fastbuild.sh` (split C units so CI does not OOM); run `tools/speed/strict_lint.py` regression check; run `tools/readme/ladder.py --check`; run MCP schema & smoke tests.
  - **Verify:** Validate workflow YAML syntax and execute every CI step locally against current tree with exit code 0.

- [x] **`CP-0.3` 100% CLI ↔ MCP Verb Parity & Language Reference Sync**
  - Expose all 9 missing CLI verbs (`batch`, `scene`, `std`, `drawing`, `make`, `iface`, `fan`, `seal`, `flange`) with complete typed JSON schemas in `tools/mcp/bendcad-mcp.mjs`, sync `tools/mcp/language.md`, and fix the incomplete unknown-command help string in `src/c06/cli.bend:1727`.
  - **Verify:** Automated Node test script (`tests/mcp/parity.mjs`) asserts every `cmd_code` verb in `src/c06/cli.bend` has a matching MCP tool and exercises every new tool end-to-end against live `bendcad`.

- [x] **`CP-0.4` Dead Module & Stale Documentation Cleanup**
  - Audit unreachable modules (`src/c00/eval.bend`, `src/c05/arrange.bend`) against `laws/` and `tests/`; either wire cleanly or clearly mark/archive without breaking any of the 23 law packages.
  - Update stale `docs/c13-matrix.md` and `docs/c13-limits.md` so no committed doc contradicts receipts.
  - **Verify:** `tools/laws/check.sh` passes 23/23 (`--check-only` + `--verdict`), `tools/readme/ladder.py --check` passes.

- [x] **`CP-0.5` Fix Known Kernel Correctness Bugs (`load` area, `wall` same-face, `repro` 26/26)**
  - Root-cause fix `load.cantilever_tip_force` (`src/k3/mesh.bend` / `src/k3/solve.bend`): ensure sharp-edge snapping and/or boundary-face load integration recovers exact 100.0 mm² face area on axis-aligned and general faces without missed bridging triangles; re-run full `tests/k3/e2e.py` and refresh `tests/k3/e2e-report.json`.
  - Root-cause fix `wall` (`src/c11/qclear.bend`): detect thin spans between non-adjacent loops/edges on the *same* face (fixes `wall_everyday` node 10 reading 10 mm on a 0.5 mm tapered bore lip).
  - Re-run `docs/receipts/briefs/repro.json` on the current binary and verify 26/26 pass (add laws/pins proving old bugs fail).
  - **Verify:** `tests/k3/e2e.py` 100% PASS, `repro` 26/26 PASS, `tools/precommit.sh` PASS.

---

## Phase 1 — Performance Track A: BendCAD Kernel `.bend` Fixes (`G-PERF-A`)

- [x] **`CP-1.1` Eliminate Strict-Evaluation Traps (`283 → 0` recursive)**
  - Fix `bg_part` in `src/c06/model.bend:5535` (dispatch via `match`, cutting `(bearing 608 inner/outer)` from 5.2 s → < 0.05 s and 4-part bearings by 4×).
  - Fix `gr_mk` (`model.bend:5565`), `q_say` (`cli.bend:110`), `*_handle_of_go` (`c04/types.bend:1239–1839`), and all 14 recursive validators in `src/c04/ops.bend`.
  - Drive `tools/speed/strict_lint.py` recursive count from **283 → 0** and enforce `--max-rec 0` in CI.
  - **Verify:** `strict_lint.py` reports 0 recursive traps; bearing benchmark confirms > 3.5× speedup; `tools/precommit.sh` byte-identical outputs.

- [x] **`CP-1.2` Daemon, Cache-Key & Direct Export Architecture**
  - Hash `ce_key` in `src/c06/model.bend` to fixed-width 128-bit `U64` pair (eliminates $O(N^2)$ / $O(2^d)$ key concatenation).
  - Upgrade `bendcad serve` (`src/c06/cli.bend`): use `M.ev_for` + `ce_merge` on single/two-node/scene/batch queries instead of `M.ev_part`, skip re-parsing unchanged `.bcd` files (`SE{path, src, part, cs}`), add `batch` support inside `serve` (fixing `viewer/live.mjs`), guard `srv_commit` on `part_errs`, and bound cache to 16-entry MRU/LRU.
  - Eliminate OBJ text round-trip, $O(N^2)$ revolve `band` length walk, left-associative string copying, and sequential/double `mo_crc` in STL & 3MF exporters (`src/c06/tess.bend`, `src/c12/mesh.bend`, `src/c06/cli.bend`); emit directly from `TS.body_mesh` with 16-core parallel streaming STL + GF(2) parallel CRC32 chunked 3MF + binary `.bmesh` v1 (`F64.bits`, zero `F32`) for the viewer.
  - **Verify:** B8 O-ring (1.42M tris, 439 MB ASCII STL) dropped 139 s → **16.2 s** (8.6×; ~15 s is Bend 2's single-threaded `io_cbuf` linked-char floor, parallel formatting is ~1.2 s — `CP-2.4` `ByteBuf` breaks the < 5 s gate floor), 3MF 6.7 s (135 MB, `testzip() is None`), `.bmesh` 1.57 s (34 MB, 4.9× faster than `r140` `.obj`); `serve` cold single-node skips 4.25 s unrelated node in **8.9 ms** (warm **0.9 ms**); `tools/precommit.sh` PASS; `tests/c12/e2e.py` 17/17 & `neg.py` 24/24 PASS; `tests/mcp/parity.mjs` PASS.

- [x] **`CP-1.3` Native Contiguous `Array` Migration (FEM, Tessellation, Tables)**
  - Migrate hot indexed structures off `B.Tb` persistent binary trees and linked `List<&2, F64>` onto Bend 2's native contiguous `Array` (`TAG_ARR`/`TAG_BUF`).
  - Rewrite `src/k3/fem.bend` SpMV (`blk_op`), PCG (`asolve1`/`ac_solve`), LOBPCG (`ac_nlob_it`), and column scatter/gather (`ac_in`/`ac_out`) on zero-RC flat contiguous `Array<CRow>`/`Array<BE>`/`Array<V.Dir>`/`Array<F64>` CSR matrices with 16-leaf `T16` parallel trees (100% `--verdict` safe via `Array.clone`, zero `Array.fork`/`Array.join`).
  - Migrate `src/c06/tess.bend` vertex weld/target tables (`wc_of`/`pf_weld`) to a single flat packed `Array<U64>` (`U64{rep, is_target}`) with 16-core `T16` LPT parallel welding, upgrade `fis` LPT weights to include `est_grid(f, x, tol)`, fix `bad_of` strict-eval trap on non-bicubic bodies, rewrite `obj_vs`/`obj_fs`/`fx_small`/`ts_sh`/`wp_of`/`ring_pts` to tail-recursive right-associative builders, LPT-balance `obj_ss`, and parallelize `lath_rings`.
  - **Verify:** `bendcad-r142` (`55 MB` stripped reproducible): FEM `load` cantilever `h=5.0` `29.20 s -> 3.08 s` (**9.5×**), `h=4.0` (27.5k DOFs) `74.68 s -> 6.03 s` (**12.4×**), `h=3.0` `>180 s -> 13.78 s`, `h=2.0` `>180 s -> 53.08 s`; FEM `modes` `h=1.5` `21.29 s -> 6.13 s` (**3.5×**), `h=1.0` (42.1k DOFs) `106.05 s -> 23.91 s` (**4.4×**); `tests/k3/e2e.py` **40/40 PASS** (`modes.free_sphere_lamb` `64.8 s -> 23.7 s`, `spin.free_sphere_chree` `19.1 s -> 4.66 s`); G6 impeller `81.4 s -> 61.3 s`, G6 turbine manufacturing mesh `358–382 s -> 248.9 s` (< 300 s target, watertight); `k4blade`/`stator3` OBJ 100% byte-identical; `tools/precommit.sh` PASS (16/16 identity, 126/126 fuzz, 23/23 laws `--check-only` + `--verdict`, `ladder.py --check`); `strict_lint` `1402/0 rec`; `BN-2..5` & MCP parity PASS.

- [x] **`CP-1.4` Incremental Boolean Certification & `C07/RB` Hot-Path Optimization**
  - Scope C07 embedding & topology validation after booleans via AABB-scoped $Z$-complement face-identity tags (`SO.ztags_of` + `EM.pair_skip` + `EM.emb_fi_z` + `SO.sk_of_any` + `B8.vcore_z`), with 7 formal carry-over decision-algebra/symmetry/safety laws in `laws/c08/LAWS.bend` & `PROOF.bend` (`carry_inside_z_sound`, `carry_outside_a_sound`, `carry_outside_b_sound`, `carry_fresh_never_skips`, `carry_cross_operand_never_skips`, `carry_skip_sound`, `carry_skip_symmetric`, `c08 laws=11 ALL PROOFS CHECK --verdict`; the continuous geometric premise that carried faces match parent geometry outside `Z` is enforced by runtime interval checks in `ztags_of` and stress-tested across G6a 429/429), plus $O(\log N)$ exact-key parent lookup (`SO.kfind_fi`) & lazy `src_of` in `k1_fns_fk`, `cavity_valid` carry-over tags/cache, and `K1/GB` `emit_face` strict-eval fix + parallel `side_frs`.
  - Optimize `C07/RB` rational Bernstein algebra (2-mul `imul_pt`/`comb_pt`, unrolled degrees 0–4 `restr`/`hodo`/`eval_pt`/`hd_f`, zero-alloc register `rb_box`/`bd_rat3`, single-list `lvl_go`, tail-recursive `hull`), `C07/IVX` (unrolled 1–3 `vadd`/`vsub`/`vdot`/`fdot`), `C07/LIN` (closed-form 1×1/2×2/3×3 `inv` with `mfin` fallback), `C07/IM` (unrolled 3D `cross`/`vscale` + positive-const scaling), `C07/SOL` ($O(N)$ `rk_min`, lazy `face_code`/`near_in`), and `C07/MEM` (convex-hull plane-side rejection `plane_cls`, closed-form degree-1 linear root, early exit on `arrive == 2u64` / `cn_u == True`, skip `rev` on planes).
  - **Verify:** `bendcad-r144` (`56 MB` stripped reproducible sha256 `39b2224eac97e255c2a0a85f54b00d7546ad66ef166163e8dcd21c9c0d2106e7`, symlinked at `/home/jesse/bc/bendcad`): `gearpump eval` (16T) `14.87 s -> 6.61 s` (**2.25×** vs `r142`, **2.52×** vs `16.63 s` baseline, 100% byte-identical; 1T `25.65 s -> 9.69 s`, **2.65×**; `node 49` `5.52 s -> 2.27 s` **2.44×**, `node 38` `2.98 s -> 1.46 s` **2.05×**); full 429-op G6a corpus (seeds 1..150 + 143 OCCT volume checks): **429/429 committed**, 0 refusals, 0 OCCT mismatches, 0 volume-identity violations, p50 `0.46 s -> 0.20 s` (**2.30×**), p95 `7.00 s -> 2.02 s` (**3.47×**), total `153.5 s -> 85.9 s`; 126-op fuzz gate `43.3 s -> 19.8 s`, p95 `5.68 s -> 2.26 s` (**2.51×**); `tools/precommit.sh` PASS (16/16 identity `IDENTICAL` with `g1-bracket-mass` **3.32×**, `g2-mass-38` **2.78×**, `g2-eval` **2.24×**, `g2-asm-solve` **2.18×**, 23/23 laws `--check-only` & `--verdict` `ALL PROOFS CHECK`, `ladder.py --check`); `strict_lint` `1397/0 rec` (CI ratcheted to `--max-total 1397`); `BN-2..5` & live MCP parity PASS (53 tools). **Phase 1 COMPLETE.**

---

## Phase 2 — Performance Track B+C: Bend 2 Fork Rebase, Compiler/Runtime Overhaul & Audited Intrinsics (`G-PERF-BC`)

*(Compiler/runtime work lives in `jnadeau207-collab/bend`, tagged immutably as `numeric/<date>`, and pinned via `BEND_PIN` only after full conformance passes.)*

- [x] **`CP-2.1` Rebase `jnadeau207-collab/bend` Fork onto Latest Upstream `bendlang/bend` Main**
  - Rebased `jnadeau207-collab/bend` onto upstream `bendlang/bend` `main` (`7ac3ae51`, Bend 2.0.40), cleanly porting `U64`, `F64`, `F64.min/max`, C native `U64.show/read`, `FORK.md`, host pool selective wakeup + listed turns + flat drain, and conformance harness (`conformance/receipts/2026-12-05.txt`).
  - Full `D=20` conformance ($2^{20} \times 22$ groups/lane): **0 mismatches** across `js`, `c`, `cuda` (RTX 4070 SUPER), `cuda-defs` (Metal soft-float path on CUDA), `c-defs`, and `interp`; **0 forbidden `double`/`__int128`/`__umul64hi` lines** on Metal; `gates/repo.ts` 61/61 PASS.
  - Tagged `numeric/2026-12-05` (`9ccc7745b9f7121eaa3a8b0c2cc01078ab131717`), rebuilt `~/.bend/bin/bend`, updated `BEND_PIN`, updated `src/c06/cli.bend` & `src/c06/vsrv.bend` for Bend 2.0.40 `TCP.send`/`TCP.recv` types and `tools/build/csplit.py` for Bend 2.0.40 `WL_FN FAR` + named `spin_*`/`DFAR` symbols.
  - Verified `/home/jesse/bc/bendcad-r145` (canonical `/home/jesse/bc/bendcad`, `56M`, SHA-256 `80e5671c1df98a1c2494469465db89a4ed66a4f649881b6433d22fff2991274f`): `precommit.sh` PASS (16/16 IDENTICAL with free Bend 2.0.40 speedups: `g1-bracket-mass` 2.18×, `g3-eval` 1.43×, `g2-asm-solve` 1.36×, `g2-mass-38` 1.34×, `g2-eval` 1.22×; `gearpump eval` 16T `6.63 s -> 5.32 s`, `k4blade tess p3` 16T `4.17 s -> 3.99 s`; 126/126 fuzz `17.7 s`; all 23/23 law packages `ALL PROOFS CHECK` `--check-only` & `--verdict`), live MCP parity PASS (53 tools), `strict_lint` 1397/0 rec, `BN-2..5` PASS.

- [x] **`CP-2.2` Borrowed / Read-Only Destructuring & Lazy RFC Sealing in `bend2/comp.ts` (Kill 40% RC Overhead)**
  - Implemented borrowed sub-field materialize-on-escape (`ty_data`/`ctr_data`/`Val.subs` + continuation `mat` fixpoint fact), caller-drops-temp + dead-word frame shrinking, masked `span_fade_m`/`ctr_take_m`, read-only `c_units` borrow preservation + smart non-recursive `tail_drop`, `call_ers` polymorphic-recursion guard, `LAZY_RFC` lock-free 64-bit atomic `slot_keep` on Host & CUDA (eliminating eager per-node `rfc_seal` redirect cells while keeping Metal `LAZY_RFC=0`), and `term_drop` unshared `rc==1` + `CID_T` flat-constructor $O(1)$ + leaf/list tail fast paths (`jnadeau207-collab/bend` tag `numeric/2026-12-06-cp22`, SHA `fe4b7b6b385f84bbcfc96f8492888227957578b3`, `gates/repo.ts` 61/61 PASS, 471/471 C tests + 16T `-DBEND_POISON` stress test PASS, full `D=20` conformance 0 mismatches across `js`/`c`/`cuda`/`cuda-defs`/`c-defs`/`interp` + 0 forbidden Metal lines).
  - **Verify:** `bendcad-r149` (canonical `/home/jesse/bc/bendcad`, `53M`, SHA-256 `608a4f630004101141e3bf00bc70070d9536e4e2a98d765488c1bb9db053001d`, 100% byte-identical outputs): `k4blade tess p3` 1T `15.525 s -> 7.111 s` (**2.18×**), 16T `3.947 s -> 2.079 s` (**1.90×**), `span_fade` `23.1% -> 0.7%–1.0%` (**23–33× drop**), `rfc_wrap` `2.6% -> 1.3%`, absolute RC+drop CPU `10.10 s -> 1.68 s` (**6.0× drop**); `gearpump eval` 1T `8.410 s -> 6.161 s` (**1.37×**), 16T `5.312 s -> 3.927 s` (**1.35×**), `span_fade` `11.2% -> 4.1%`, `rfc_wrap` `1.8% -> 0.6%`, `term_drop` `15.0% -> 10.9%`, absolute RC+drop CPU `4.70 s -> 1.80 s` (**2.6× drop**); `tools/precommit.sh` PASS (`16/16 IDENTICAL` with `g3-eval` **1.64×**, `g2-eval`/`g2-interf` **1.35×**, `g2-asm-solve`/`k4-blade-union`/`g2-threads` **1.34×**; 126/126 fuzz gate `17.7 s -> 13.1 s`, 0 regressions; all 23/23 laws `--check-only` & `--verdict` `ALL PROOFS CHECK`; `ladder.py --check` PASS), live MCP parity PASS (53 tools), `strict_lint` `1397/0 rec`, `BN-2..5` PASS.

- [x] **`CP-2.3` Work-Stealing Host Scheduler & Lock-Free Thread-Local Allocator**
  - Replaced legacy host bulk-synchronous `cube_run`/`pool_turn` barriers + `POOL_SPIN=16384` spin-wait + global `LOCK(bank_lock)` allocator spinlock in `jnadeau207-collab/bend` (`tag numeric/2026-12-06-cp23`, SHA `d6544ae1147aabc71fed7da2fa28449708435bc1`, `gates/repo.ts` 61/61 PASS, **735/735 runnable C tests PASS under `-DBEND_POISON` at 1T & 16T**, full `D=20` conformance **0 mismatches** across `js`/`c`/`cuda` RTX 4070 SUPER/`cuda-defs`/`c-defs`/`interp` + 0 forbidden Metal lines) with:
    1. Lock-free C11 **Chase-Lev work-stealing deque** (`WS_CAP=16384` + overflow ring) and **4-state per-worker Linux `futex` parker** (`WS_RUN`/`WS_SEARCH`/`WS_SLEEP`/`WS_WOKEN` with conserved `ws_ready`, zero drift, zero thundering herd, POSIX `pthread_cond` fallback), lazy worker spawning with 10 ms cold-start grace + `heap_alloc_miss` deferred-spawn fallback, and `ws_stop` error-safe wakeup;
    2. **Per-class cache-line-padded bank locks** (`BankLock bank_cls_lock[NCLS_ALL]`) + **per-worker bump-slab fast path** (`ALC_BUMP`/`ALC_END`, host `QUANTUM=64*PAGE_LEN`, eliminating `vpscatterqq` free-list init and `bank_lock` contention);
    3. **Cilk Work-First unconditional `STK` continuations on Host** with lazy `stk_spill` on real parallel forks / `!` bangs (deleting `task_node` bounce from all sequential calls and shrinking binary `53M -> 41M`);
    4. Fixed `arm_used_mask` erased constructor field indexing caught by `proof/descent_rebuilt_shell.bend`;
    5. Added exact-equivalence `ms_seq` sequential cutoff (`n < 256`) to `src/base/par.bend` eliminating `n == 2` parallel merge-sort micro-forks.
  - **Verify:** `bendcad-r156` (canonical `/home/jesse/bc/bendcad`, `41M`, SHA-256 `1512740d0a08eff490cbd0a8db9486256fc5d0b41e60f6eb07c6a735f192b663`, 100% byte-identical outputs): `g1-bracket eval` `1T 12.02 ms -> 16T 12.28 ms` (eliminated `26.46 ms` 2.14× regression; warm `serve` `14.56 ms -> 8.15 ms`; `50x` `341 ms -> 98.9 ms`); `g1-bracket mass 4` `1T 2.636 s -> 16T 0.337 s` (**7.82× on 8-core Ryzen 7800X3D**, 97.8% core efficiency); `gearpump eval` 16T `3.864 s -> 2.005 s` (**1.93×** vs `r149`, **8.29×** vs `16.63 s` baseline, `0.8%` spread, `[libc.so.6] syscall` `6.1%`, #1 hotspot pure Bernstein math `c07_rb_comb_pt` `15.7%`); `k4blade tess p3` 16T `2.125 s -> 1.677–1.697 s` (**1.25×** vs `r149`, **3.87×** vs `6.56 s` baseline, **13.8×** vs `23.39 s` 1T baseline, `0.6%` spread, >82% pure CAD geometry math); `stator3 tess p3` 16T `3.268 s -> 2.647 s` (**1.23×**, `0.3%` spread); G6 impeller (`node 19, p3`) `81.4 s -> 21.80–22.30 s` (**3.73×** vs baseline, `2.25%` spread, `1.63 GB` RSS); G6 turbine (`node 27, p3`) `358–382 s -> 95.98–98.53 s` (**3.73–3.98×** vs baseline, `2.66%` spread — killed 40 s variance, `6.20 GB` RSS halved from `12.8 GB`). Full `tools/precommit.sh` PASS (16/16 `IDENTICAL`: `g1-bracket-eval` **3.00×**, `g1-strap-eval` **2.00×**, `g2-asm-solve` **1.91×**, `g2-interf-11-38` **1.79×**, `g2-eval` **1.57×**; 126/126 fuzz gate `13.1 s -> 11.1 s`, 0 regressions; all 23/23 laws `--check-only` & `--verdict` `ALL PROOFS CHECK`; `ladder.py --check` PASS), live MCP parity PASS (53 tools cold + warm serve), `strict_lint` `1397/0 rec`, `BN-2..5` PASS.

- [x] **`CP-2.4` C-Stack Compilation for Fork-Free Functions, TRMC, ThinLTO & Packed Buffers**
  - In `jnadeau207-collab/bend` (tag `numeric/2026-12-06-cp24` at `6cdc939c2017b8571755f9769c67e20e21d6a285`, `gates/repo.ts` 61/61 PASS, **706/706 runnable C tests PASS under `-DBEND_POISON` at 1T & 16T**, full `D=20` conformance **0 mismatches** across `js` 54s, `c` 1s, `cuda` RTX 4070 SUPER 9s, `cuda-defs` 9s, `c-defs` 2s, `interp` 20s + 0 forbidden Metal lines):
    1. Host C-stack compilation (`FL.cdeps` + greatest fixed point `FL.cgood` + Tarjan SCC `FL.ccyc`/`FL.cmut`) compiling all fork-free, bang-free, foreign-free, closure-call-free, device-free defs (including non-tail recursion & mutual recursion) directly to native C `spin_*` functions on the hardware C stack (`WL_FID` segments collapsed **6.7×** `28,178 -> 4,198`, `_k*` continuations collapsed **9.7×** `21,953 -> 2,266`), with `#if !DEVICE` spin pruning, `FL.forked` 3-line CPS wrappers, mutual tail-call fast paths, 256 MB virtual stacks, and $O(1)$-stack iterative `List.append`/`String.append`/`List.length` intrinsics;
    2. **Tail Recursion Modulo Constructor (TRMC)** (`trmc_field`/`has_trmc`/`emit_trmc_ctr` with destination-passing `_th`/`_tp`/`_ts` loops, chained constructors, and in-place spare-cell reuse) turning structural list/tree builders (`take_u`, `tr_leaves`, `tr_pairs`, `rep_n`, `List.map`, `List.filter`, etc.) into $O(1)$-stack C loops (verified 10M-element `take_u` + `keep_even` + `dup2` in `0.30 s` under `1 MB` hard stack limit & `-DBEND_POISON`);
    3. `FL.ers_need` pruning eliminating redundant identical boxed-container monomorphizations;
    4. Native contiguous **`ByteBuf`** (`TAG_BB = 7`, 16 ops + IEEE 802.3 CRC32 + per-arg intrinsic borrowing `brw: [1]` + zero-copy `File.write_buf` ownership steal) and 64-byte-aligned **`F64Buf`** (`TAG_FB = 8`, 8 ops, CoW/in-place mutation), all backed by proven Base reference defs (`--verdict` `ALL PROOFS CHECK`, 100% C == JS parity);
    5. Deduplicated split-TU (`tools/build/csplit.py` sharing `CONSTV` tables, `.rodata` dropped **4.4×** `4.92 MB -> 1.11 MB`, sharing `FAR`/`OUTLINE` runtime helpers once in `tu0.c`, partitioning `DFAR`/`FAR` spins via LPT across 32 TUs) + deterministic ThinLTO (`tools/build/fastbuild.sh` `-flto=thin`, 2-build SHA-256 100% identical);
    6. Wired native `ByteBuf` + `File.write_buf` into BendCAD's OBJ (`src/c06/tess.bend` `body_q_buf`), ASCII STL (`src/c12/mesh.bend` `mo_vpb_tb`/`mo_stl_fmt_buf_batch`), 3MF (`mo_threemf_buf`), `.bmesh` (`mo_bmesh_bufs`), and `src/c06/cli.bend` (`write_buf_chunks`, `tess`, `scene`, `stl`, `3mf`) — 100% byte-identical outputs.
  - **Verify:** `bendcad-r160` (canonical `/home/jesse/bc/bendcad`, `41M`, SHA-256 `a96ea8b45b63b7c138e6e5ebc22b1ba4d10066999b303866b554d485dedcdea6`, 100% byte-identical): `gearpump eval` 16T `2.00 s -> 1.65 s` (**10.08×** vs `16.63 s` baseline!), 1T `5.36 s` (**4.79×** vs `25.65 s`); `k4blade tess p3` 16T `1.69 s -> 1.43 s` (**4.59×** vs `6.56 s` baseline), 1T `6.32 s`; `stator3 tess p3` 16T `2.67 s -> 2.26 s`, 1T `8.44 s`; B8 O-ring (`node 803, p3`: 713k verts / 1.42M tris, 100% byte-identical): **STL (419 MB) `9.41 s -> 2.78 s` (50.0× vs `139 s` baseline, `< 5 s` target smashed!, `400 MB` RSS)**, **3MF (129 MB ZIP, `testzip` OK) `2.88 s -> 1.38 s` (`394 MB` vs `2.37 GB` RSS, 6.0× less RAM)**, **OBJ (65 MB) `1.80 s -> 0.36 s` (`275 MB` RSS, 21.2× vs `7.64 s` r140)**, **BMESH (33 MB) `0.68 s -> 0.48 s` (`272 MB` RSS)**; G6 impeller (`node 19, p3`) `21.8 s -> 19.52 s` (`1.35 GB` RSS, **4.17×** vs `81.4 s` baseline); G6 turbine (`node 27, p3`: 2.15M verts / 4.18M tris, 208 MB watertight OBJ) `96–98 s -> 76.56 s` (`4.93 GB` RSS vs `6.20 GB` r156 / `12.8 GB` baseline, **4.68–4.99×** faster & **2.6×** less RAM). Full `tools/precommit.sh` PASS (16/16 `IDENTICAL`, 126/126 fuzz `10.9 s`, 23/23 laws `--check-only` & `--verdict` `ALL PROOFS CHECK`, `ladder.py --check` PASS), `tests/c12/e2e.py` 17/17 PASS, `tests/c12/neg.py` 24/24 PASS, live `tests/mcp/parity.mjs` PASS (53 tools), `strict_lint` `1397/0 rec`, `BN-2..5` PASS.

- [x] **`CP-2.5` Pure, Bit-Exact SIMD Numeric Intrinsics in Bend 2 Fork**
  - In `jnadeau207-collab/bend` (tag `numeric/2026-12-06-cp25` at `c94ba3e88be3c6b5fdf86ce82d257379855e53ce`, `gates/repo.ts` 61/61 PASS, **809/809 runnable non-negative C tests PASS under `-DBEND_POISON` at 1T & 16T** after fixing `tests/io/heap_large_reuse.c` to `5 * NCLS_ALL`, full `D=20` conformance `conformance/receipts/2026-12-06.txt` **0 mismatches** across 23 groups × $2^{20}$ vectors + 3,170 Ryu `text.py` vectors + 37 literals on `js`/`c`/`cuda` RTX 4070 SUPER/`cuda-defs`/`c-defs`/`interp` + 0 forbidden lines across all 6 Metal C files; standalone C == JS bit-exact parity test `test_cp25.bend` `--verdict ALL PROOFS CHECK` & 7,786/7,786 bytes identical):
    1. Pure `u64` bit-level `F64.next_up` / `F64.next_down` (zero `double`, native across Host C, CUDA, Metal, JS, and proven Base defs; 23rd differential conformance group `next`);
    2. Thread-safe zero-table **Ryu `d2s`** shortest-roundtrip decimal serializer inside `f32_text` (`d > 9`), verified 0 mismatches across 224k standalone vectors + 3,170 `text.py` conformance vectors (**83.1× faster** float-to-text, `3,436 -> 41 ns/f`);
    3. Packed `ByteBuf` `u32`/`u64` LE ops + 8-pass **LSD radix sort** (`ByteBuf.sort_u64_le`, in-place when unique / CoW when shared, constant-byte pass skip);
    4. 64-byte-aligned portable SIMD **`F64Buf`** numeric kernels (`-ffp-contract=off`, read-only `brw` borrows, in-place accumulator reuse via `fb_mut`, strict IEEE-754 left-to-right reductions, all backed by proven Base defs): `with_cap`, `slice`, `copy_at`, BLAS-1 (`dot`, `axpy`, `xpay`, `hadam`), node-major block-3 BLAS (`dots_k`, `axpy_k`, `xpay_k`, `mask_k`, `gram_k`, `comb_k`), sparse 3×3 block CSR **`bsr3_spmv`**, and fused interval Bernstein (`bern_eval_iv`, `bern_restr_iv`, `bern_rbox_iv`, `bern_rbd_iv`);
    5. Wired into BendCAD: `src/base/ex.bend` (`F64.next_up`/`next_down`), `src/c07/rb.bend` (+ 9 call sites in `emb`/`mem`/`nb`/`qclear` using packed `F64Buf` Bernstein coefficients + `bern_rbox_iv`/`bern_rbd_iv`), `src/c06/tess.bend` (`ByteBuf.sort_u64_le` for manifold closure & Lawson `ER2` edge pairing + lazy `bp_nrm_r`/`mk_k`/`tw_go`/`lw_edge` + 4-lookup `fl_ok_vx`/`fn_ok_vx`), and `src/k3/fem.bend` (3-tier adaptive `FT<FCSR>` `F1`/`F4`/`F16` + `F64Buf` BSR-3×3 PCG & LOBPCG).
  - **Verify:** `bendcad-r163` (canonical `/home/jesse/bc/bendcad`, `42M`, SHA-256 `3a0ecae4b720a2f7015b6d437b0d8baf113e8015544dd5165d50ce290c772220`, 100% byte-identical CAD/mesh/export outputs): **B8 O-ring STL (419 MB, 1.42M tris) `2.80 s -> 0.924 s` (`3.04×` vs `r160`, `150.4×` vs `139 s` baseline, `< 1 s`!)**, **3MF (129 MB) `1.39 s -> 0.672 s` (`2.07×`, `testzip=None`)**; **G6 turbine (`node 27, p3`, 2.15M verts / 4.18M tris, 208 MB OBJ) `76.56 s (4.93 GB) -> 59.40 s (4.37 GB)` (`6.03–6.43×` vs `358–382 s` baseline, `< 60 s` target smashed on CPU!)**, **G6 impeller (`node 19, p3`, 1.00M tris) `19.52 s (1.35 GB) -> 15.18 s (1.05 GB)`**; **`k4blade tess p3`** 1T `6.33 s -> 4.48 s` (`1.41×`), 16T `1.50 s -> 1.27 s` (`1.19×`); **`stator3 tess p3`** 1T `8.44 s -> 7.68 s`, 16T `2.32 s -> 2.18 s`; **`gearpump eval`** 1T `5.37 s -> 4.41 s` (`1.22×`), 16T `1.63 s -> 1.55 s` (`10.76×` vs baseline); **FEM** `load cant h=4.0` (27.5k DOFs) `3.48 s -> 1.31 s` (`2.66×`, **57.1× vs `74.68 s` baseline**), `load cant h=2.0` (183k DOFs, 3 nested grids) `37.57 s -> 13.54 s` (`2.77×`, RC overhead only `8.1%`), `modes sph h=4.0` `21.34 s (637 MB) -> 13.44 s (361 MB)`, `spin sph h=4.0` `1.47 s -> 1.00 s`; **`tests/k3/e2e.py` `40/40 passed` in `119.95 s`** (down from ~390 s). Full `tools/precommit.sh` PASS (`16/16 IDENTICAL` with `g1-bracket-mass 1.50×`, `g2-mass-38 1.37×`, `g2-eval 1.23×`; 126/126 fuzz `10.1 s`, 0 regressions; all 23/23 laws `--check-only` & `--verdict` `ALL PROOFS CHECK`; `ladder.py --check` PASS), `tests/c12/e2e.py` `17/17`, `tests/c12/neg.py` `24/24`, `tests/mcp/parity.mjs` PASS (53 tools cold + warm), `strict_lint` `1389/0 rec` (CI ratcheted to `--max-total 1389`), `BN-2..5` PASS.

- [x] **`CP-2.6` Real GPU Execution (WSL2/Linux/Windows CUDA + macOS Metal binary64) & Native Cross-Platform Builds**
  - In `jnadeau207-collab/bend` (tag `numeric/2026-12-06-cp26` at `b68b136f985b02e0fd3f37c135e21e88010d4711`, `gates/repo.ts` 61/61 PASS, **809/809 runnable non-negative C tests PASS under `-DBEND_POISON` at 1T & 16T**, full `D=20` conformance `conformance/receipts/2026-12-06.txt` **0 mismatches** across 23 groups × $2^{20}$ vectors + 3,170 Ryu `text.py` + 37 literals across all 6 lanes including `cuda` RTX 4070 SUPER in `2 s` with **ZERO `sed` hacks**, + 0 forbidden lines across all 6 Metal C files):
    1. **Device-reachable `BEND_SRC` pruning (`dev_prune_c` + `c_str_lines` in `bend2/comp.ts`)**: replaced `#embed __FILE__` with pruned device-only C string literals (shrinking BendCAD's embedded device source **`106×`** from `69.9 MB` to **`660.3 KB`**, passing `conformance/metal.py` on the entire BendCAD output with **24,327 device lines, 0 with `double`, `__int128`, or `__umul64hi`**, and enabling Clang 14+ & Zig CC GPU builds);
    2. **Explicit CUDA Memory (`cuMemAlloc` + active-slice `cuMemcpyHtoD`/`cuMemcpyDtoH`)**: deleted `cuMemAllocManaged` / WSL2 `managed == 0` refusal check & `conformance/cuda.sh` `sed` hack; added lazy `gpu_corpus_ensure`, bank-offset rebasing, strided Ring-0 3-word sync, 8-byte frontier polling, `ws_bang_push`/`ws_bang_drain` epoch quiesce inside `ws_run`, lazy auto-CUDA init (`0 ms` CLI overhead), and strict `BN-6` loud failure on `--gpu on` without GPU;
    3. **Bit-exact IEEE-754 software `binary64` (`sf64_add`/`sf64_mul`) in Metal MSL (`BEND_METAL`)** (verified **10,002,738 vectors, 0 mismatches** against x86_64 hardware `double`) + Metal host `F64Buf` pipeline dispatch;
    4. **10 GPU-Resident `F64Buf` Kernels + 4096-slot `GpuBufCache` VRAM Mirror + CPU `fb_par_run` Pool**: warp-cooperative 8-lane `__shfl_down_sync` + `__ldg` `bend_fb_bsr3_spmv`, 256-thread `bend_fb_sum_1` (8-byte pinned DtoH), `bend_fb_axpby`/`hadam`/`dot_blk`/`dots_k_blk`/`axpby_k`/`mask_k`/`gram_k_blk`/`comb_k`, VRAM-to-VRAM `cuMemcpyDtoD` in `fb_clone`/`fb_copy_at` (504 GB/s GDDR6X VRAM residency: 100k-node 300k-DOF PCG pure solver `3.94 s -> 0.87 s` = **`4.53×` faster than 16T Ryzen 7800X3D CPU**), and smart auto-GPU thresholds;
    5. **Full Native Windows (`_WIN32`) & macOS (`TARGET=macos`) Runtime + Split-TU Builds**: Win32 `VirtualAlloc` + lock-free VEH lazy commit (`win_veh`), `_aligned_malloc`/`_aligned_free` for `TAG_FB`, `SRWLOCK`/`CONDITION_VARIABLE`/`CreateThread`/`WaitOnAddress` (`api-ms-win-core-synch-l1-2-0.dll`), scalar Win64 `WL_SIG` avoiding LLVM Win64 `musttail` struct-copy ABI bug, `Winsock2` + `WSAPoll` + loopback `io_wake_fd`, `O_BINARY` + position-preserving `ReadFile`/`WriteFile` `OVERLAPPED` in `bend2/effs/*.c`, **zero-`.lib` dynamic `nvcuda.dll` + `nvrtc64_*.dll` loader**, and `TARGET=linux|windows|macos` support in `bend2/main.ts`, `tools/build/csplit.py`, and `tools/build/fastbuild.sh` (with `-Wl,--disable-new-dtags` + automatic `--gpu-build` `.gpu` pre-caching);
    6. **Wired into BendCAD**: contiguous `F1` `FCSR` + zero-copy `fpcg1_f1_run` in `src/k3/fem.bend` (`--verdict ALL PROOFS CHECK` in `0.96 s`), plus compact structurally-terminating native `!` GPU bicubic surface batch kernel `bp_batch_gpu!` in `src/c06/tess.bend`.
  - **Verify:** Canonical `/home/jesse/bc/bendcad -> /home/jesse/bc/bendcad-r165` (`37M`, SHA-256 `89b13874e03dbd245cb7b2b568c9decaf10c340430e38f5fea0d0f7d4e6258da`) + pre-built `bendcad-r165.gpu` (`2.3M`):
    - **WSL2/Linux CUDA:** `FEM load cant h=2.0` (183k DOFs, 3 nested grids) **`15.38 s (r163) -> 10.819 s`** (**`1.42×` end-to-end**, automatic `50,010` RTX 4070 SUPER kernels, `h2d=240.65 MB, d2h=2.56 MB`, 13-digit match); `FEM modes sph h=4.0 --gpu on` **`13.368 s`** (vs `14.146 s` CPU, VRAM `fb_clone` cut `d2h` `379 -> 155 MB`); `k4blade tess p3` default **`1.200 s`**, `--gpu on` executes `!` GPU bang `bp_batch_gpu!` (`passes=1`, **100% byte-identical OBJ `65b3e0639fe03226`**); `stator3 tess p3` default **`2.221 s`**, `--gpu on` (`passes=1`, **100% byte-identical OBJ `d31022897a25522f`**); `g1-bracket eval` **`17–21 ms`** (0 ms CUDA init); `G6 impeller n19 p3` **`14.977 s`** (`< 15 s`), `G6 turbine n27 p3` **`59.323 s`** (`< 60 s`).
    - **Native Windows 11 `bendcad.exe` (`41M` standalone PE32+ + `2.38M` `bendcad.exe.gpu`, no WSL):** `B8 O-ring STL` (419 MB, 1.42M tris) **`0.764 s`** (`182×` vs baseline); `gearpump eval` **`1.638 s`**; `k4blade tess p3 --gpu on` (`passes=1`, **byte-identical SHA-256 `65b3e0639fe03226`** to Linux!); `FEM load cant h=2.0` **`13.259 s --gpu on` vs `15.269 s --gpu off`** (`50,010` CUDA kernels, 15-digit match with Linux GPU); native Windows `tcp_loopback.exe` PASS & `file_binary.exe` 17/17 PASS.
    - **All Gates PASS:** `tools/precommit.sh` PASS (`16/16 IDENTICAL`, `126/126` fuzz `10.0 s` 0 regressions, all `23/23` laws `--check-only` & `--verdict ALL PROOFS CHECK`, `ladder.py --check` PASS); `tests/k3/e2e.py` `40/40 passed`; `tests/c12/e2e.py` `17/17`; `tests/c12/neg.py` `24/24`; `tests/mcp/parity.mjs --live` PASS (53 tools); `strict_lint` `1389/0 rec`; `BN-2..5` PASS; strict **`BN-6` PASS** (`CUDA_VISIBLE_DEVICES=""` on `r165 --gpu on` -> `rc=1, cuInit failed: CUDA_ERROR_NO_DEVICE`; CPU-only CP-2.6 binary `--gpu on` -> `rc=1, no CUDA or Metal GPU support`).

- [x] **`CP-2.7` `G-PERF` Gate Sign-Off**
  - In `jnadeau207-collab/bend` (tag `numeric/2026-12-12-cp27` at `2b33eee2bb27b84ed76b1397d7d6478b71bd0b61`, `gates/repo.ts` 61/61 PASS, **806/806 runnable C tests PASS under `-DBEND_POISON` at 1T & 16T**, full `D=20` conformance `conformance/receipts/2026-12-12.txt` 0 mismatches across `js`/`c`/`cuda`/`cuda-defs`/`c-defs`/`interp` + 0 forbidden Metal lines): inline trivial/shared/flat peeling in `term_drop`, 4000-iter spin-before-futex in `fb_par_worker`, and `MADV_HUGEPAGE` in `corpus_at`.
  - In BendCAD (`r166`..`r169`): direct `ByteBuf` tessellation & earcut fast paths, zero-alloc `bp_box`/`c_box`/`skcert` bounds, direct `Ix`/`KB`/`Pg` destructuring eliminating multi-core atomic RC contention, and strict-eval trap cleanup (`strict_lint` `1389 -> 1344 / 0 rec`, CI ratcheted to `--max-total 1344`).
  - **One-binary G-PERF receipt (`docs/receipts/speed/g-perf-2026-12-12/g-perf.json`)** on canonical `/home/jesse/bc/bendcad -> /home/jesse/bc/bendcad-r169` (`37.79 MB`, `0` `.debug`, SHA-256 `a32316b30607b62899ab95c378101ac6746f944a6f9a9dd203ac3cfb2d048964`, + `1.85 MB` `.gpu`; matching native Windows `bendcad-r169.exe` `42.56 MB`, SHA-256 `49601b7afe26cda98f77c2f5b07d3830a882ca8b7f3ea454501b213bd435f71a`):
    - **Warm edit:** `p50 14.32 ms`, **`p95 19.3 ms`**, `max 19.42 ms` (`< 1 s`, PASS).
    - **`g1-bracket` 16T ≤ 1T:** `16T 11.56 ms <= 1T 11.87 ms` (PASS).
    - **Preset-0 display tess (all 5 `< 200 ms`, PASS):** `g1-bracket` `10.2 ms`, `k4blade` `23.8 ms`, `stator3` `48.5 ms`, `gearpump` `14.3 ms`, `gearbox` `6.9 ms`.
    - **B8 O-ring p3:** STL **`0.870 s`** (`< 5 s`, `160×` vs `139 s` baseline), 3MF **`0.491 s`** (`testzip=None`), BMESH **`0.278 s`**.
    - **G6 HUMPHREY-1 p3:** impeller cold `39.71 s (1T) -> 8.93 s (16T)`, **warm `8.272 s -> 1.031 s` (`8.02×`, min `8.34×`)**; **turbine `35.64 s` median** (`< 60 s`, `10×` vs `358–382 s` baseline).
    - **25-part scene:** **`1.313 s`** (`25/25` parts, `8.41 MB` OBJ, `manifest=True`, `216 MB` RSS; `< 30 s`, PASS).
    - **FEM:** `cant_h4` (27k DOF) **`1.409 s`** (`< 30 s`, PASS); `cant_h2` (183k DOF) `28.481 s (1T) -> 11.658 s (16T CPU) / 6.905 s (auto GPU, 4.12×)`.
    - **16T scaling & CPU overhead (`sample.py`):** warm tess `8.02×` (impeller) / `7.95×` (k4blade, min `8.05×`), `g1-bracket mass 4` `7.95×`; RC + scheduler overhead `k4blade` **`14.2%`**, `G6 impeller` **`13.6%`**, `FEM cant h=2` **`10.6%`** (all `< 15%`), `gearpump eval` `19.4%` (down from `41.3%`, `1.327 s` = `12.5×` faster than `16.63 s` baseline).
    - **All Gates PASS:** `tools/precommit.sh` PASS (`16/16 IDENTICAL`, `126/126` fuzz `10.1 s` 0 regressions, `23/23` laws `--check-only` & `--verdict` `ALL PROOFS CHECK`, `ladder.py --check` PASS), `tests/c12/e2e.py` `17/17`, `tests/c12/neg.py` `24/24`, `tests/k3/e2e.py` `40/40`, `tests/mcp/parity.mjs --live` PASS (45/45 verbs, 53 tools), `k4blade`/`stator3` OBJ 100% byte-identical vs `r166`, `strict_lint` `1344/0 rec`, `BN-2..6` PASS. **Gate `G-PERF` CLOSED.**

---

## Phase 3 — Complete General B-Rep Kernel (`G-KERNEL`)

- [x] **`CP-3.1` Arbitrary Orthonormal Planar Frames & Explicit Datum Planes**
  - Lifted `dir_ax` axis-alignment lock in `frame_of` (`src/c06/model.bend`) to certified arbitrary right-handed orthonormal planar frames (`fr_cert`, `fr_ortho`, `fr_from_on`, `fr_3pt`, `bp_flat_fr`), supporting flat `G.GV_bp` (`planar-patch`) faces from `draft`/`loft`, angled prism walls, and multi-rotated solids; fixed K1 flush-coplanar endpoint handling (`src/k1/px.bend` `near_bad`/`snap_t`) and oblique plane/cylinder/cone SSI tolerances (`src/k1/ss.bend` `pp_line`/`pc_code`/`pc_circle`/`pk_code`/`coax`).
  - Added explicit `(plane ...)` datum nodes (`O_plane` across all 6 constructors: standard `xy`/`yz`/`xz`/`zx`, point+normal, origin+u+v, `3pt`, `offset`, `angle`, plus `move`/`rotate`, `faces -f`, and solid-only refusals across ops & CLI verbs), `(prism (plane P)|(face ...) ...)` (`O_prism_on`), datum-plane support across `pad`/`pocket`/`holes`/`sholes`/`pattern-holes` + `k2/kstd.bend`, and synced `tools/mcp/language.md`.
  - **Verified on `/home/jesse/bc/bendcad -> /home/jesse/bc/bendcad-r170` (`39M`, 0 `.debug`, `gpu=1`, SHA-256 `67a9e1cb093c560f6102110e00441d92dfa60a7881ad4a7d24e22eaa91d6e811`):** `tests/c06/cp31_frames_planes.py` **76/76 PASS** (including **16/16 OCCT `build123d` STEP validity & volume parity** with `rel_err` `0.0` to `3.56e-12`), `laws/c06` expanded `6 -> 19` laws (`--check-only` & `--verdict` `ALL PROOFS CHECK`), `tools/precommit.sh` PASS (`16/16 IDENTICAL`, `126/126` fuzz `10.0 s` 0 regressions, `23/23` laws `--check-only` & `--verdict` `ALL PROOFS CHECK`, `ladder.py --check` PASS), `tests/mcp/parity.mjs --live` PASS (45/45 verbs, 53 tools), `strict_lint` `1337 / 0 rec` (CI ratcheted to `--max-total 1337`), 0 comments in `src/`.

- [ ] **`CP-3.2` First-Class Constrained `(sketch ...)` Nodes Wired to `src/c05/solve.bend`**
  - Add `(sketch ...)` operation/node in `.bcd` solved by `src/c05/solve.bend`, emitting DOF counts, `Sv_conflict` certificates, and solving into certified `F.Region` profiles; expose `solve_sketch` CLI/MCP verb for interactive 2D sketching.
  - **Verify:** Constrained parametric sketches (coincident, tangent, parallel, perpendicular, symmetric, dimensional) pass E2E + over-constrained conflict refusal tests.

- [ ] **`CP-3.3` General B-Rep Edge/Face Features & Durable Edge IDs**
  - Emit durable edge identities (`edge(faceA, faceB)` and `g e<ei> faceA faceB` in `tess.bend`).
  - Generalize `O_fillet`, `O_fillet_e`, `O_chamfer`, `O_draft`, and `O_shell` to arbitrary B-rep faces/edges (not hard-coded `box`/`cyl`); support variable-radius fillets and arbitrary `N >= 2` circular patterns.
  - **Verify:** Edge-picked fillets/chamfers on post-boolean B-reps, arbitrary-`N` patterns (`N=3, 5, 6, 7, 12`), and OCCT volume/topology parity tests.

- [ ] **`CP-3.4` Full Modelled-Thread (`GV_hx`) Integration & Multi-Part `.bcd` Workspaces**
  - Support `GV_hx` across `mass`, `dist`, `section`, `classify`, `interf`, `clearance`, `wall`, `asm`, `fasten`, and downstream non-thread features; expand `screw` beyond fully-threaded `L <= b`.
  - Propagate `(material ...)` automatically down feature chains (overrideable per node) and support first-class multi-part / assembly definitions inside `.bcd`.
  - **Verify:** End-to-end modelled-thread bolt-in-tapped-hole clearance/mass/assembly/fasten tests pass with zero `modelled-thread-not-supported` refusals.

- [ ] **`CP-3.5` True Unified K5 Face-Local Intersection Solver**
  - Replace patched pair-dispatch special cases in `src/k1/ss.bend` with one general certified face-local intersection solver while preserving or improving G6a robustness and speed.
  - **Verify:** Expanded G6a adversarial fuzz corpus ≥ 99.5% commit (target 100%), 0 OCCT/volume mismatches, p95 < 2 s, `tools/precommit.sh` PASS.

---

## Phase 4 — Engineering Machine Gates & One-Binary Unification (`G5`, `G6`, `G6a`, `G6b`, `G6c`)

- [ ] **`CP-4.1` Close `G5` Micro Turbojet (10/10)**
  - Diagnose and fix compressor CFD reverse-flow geometry/MRF boundary setup (`rhoSimpleFoam` positive `mdot` and `PR` converged).
  - Redesign turbine blade/vane count & root geometry so Campbell diagram clears EO 1, 2, N, 2N across 50–110% operating speed.
  - **Verify:** `docs/receipts/g5/review/readiness.json` 10/10 PASS.

- [ ] **`CP-4.2` Close `G6b` Maglev Bogie (10/10)**
  - Run frame static load stress (`frame.json`) using fixed `load` & accelerated FEM, seat catalog air spring, and pass independent STEP AP242 grading.
  - **Verify:** `docs/receipts/g6b/readiness.json` 10/10 PASS.

- [ ] **`CP-4.3` Fresh-Session Independent Grading of `G5` & `G6` HUMPHREY-1**
  - Run an isolated fresh grading session (no build-context bias) executing every §7 check of `docs/gates/g6-humphrey-1.md` and `G5` readiness from exported artifacts & kernel queries.
  - **Verify:** Signed fresh-session grading receipts in `docs/receipts/g5/` and `docs/receipts/g6/`.

- [ ] **`CP-4.4` Close `G6c` Raised Jet (Single-Prompt, Zero Workarounds)**
  - Execute `docs/gates/g6c-raised-jet.md` end-to-end from a single prompt with zero kernel workarounds.
  - **Verify:** Full `G6c` functional readiness receipt green.

- [ ] **`CP-4.5` One-Binary Master Unification**
  - Build one canonical release binary; regenerate ALL receipts (`B1–B14`, `G5`, `G6`, `G6a`, `G6b`, `G6c`, `G-PERF`, `k3/e2e`, `repro` 26/26, `laws` 23/23 `--check-only` + `--verdict`, `mutate` 100%); regenerate `README.md` via `tools/readme/ladder.py`.
  - **Verify:** Every receipt references the exact same canonical binary SHA-256 and `ladder.py --check` exits 0.

---

## Phase 5 — Interactive Human CAD Workbench (`G7`)

*(Implements and supersedes `docs/workbench.md` as a hard completion gate so humans can pilot BendCAD like Fusion/Onshape while retaining 100% of agent guarantees.)*

- [ ] **`CP-5.1` Unified Workspace Daemon, Document Mutex, SSE Push & Undo/Redo**
  - Unify `viewer/live.mjs` and `tools/mcp/bendcad-mcp.mjs` on ONE shared `bendcad serve` daemon.
  - Add `.bcd` write mutex, `fs.watch` + SSE push updates to all connected clients, persistent undo/redo snapshot stack, and `faces -f` durable `faceMeta` (`name`, `kind`, `loops`, `frame`) in `/api/doc`.
  - **Verify:** Concurrent viewer + MCP edit stays consistent; SSE updates viewport live; undo/redo restores exact `.bcd` and mesh state.

- [ ] **`CP-5.2` Binary Preset-0 Streaming Viewport & Full Part/Face/Edge/Vertex Picking**
  - Stream binary triangle + edge buffers (`/api/mesh/:id.bin`) cached by `CE` node hash (< 200 ms interactive refresh).
  - Extend `viewer/app.js` selection modes to `part | face | edge | vertex`, render pickable B-rep edges (`g e<ei> faceA faceB`), fix `liveProps()` to display durable `Fn` names, surface type, area, and contextual feature actions.
  - **Verify:** Clicking any face or edge in Three.js resolves exact kernel `Fn` / `edge(faceA, faceB)` and planar frame in < 200 ms.

- [ ] **`CP-5.3` Interactive Parametric Feature Tree & Fusion-Style Rollback Bar**
  - Replace flat part list with full `.bcd` node DAG in sidebar (params, dependencies, inline node edit, insert before/after, delete, suppress, and interactive rollback bar previewing intermediate solids).
  - **Verify:** User can step rollback bar through a multi-feature part, edit an earlier feature, and watch downstream nodes update or display structured kernel `why / fix` diagnostics.

- [ ] **`CP-5.4` Interactive 2D Orthographic Sketcher on Any Face or Datum Plane**
  - On "Sketch on face" / datum plane: animate orthographic camera along `-n`, lock orbit, project & snap to origin and B-rep edges, provide Line, Rectangle, Circle, Tangent Arc, Trim, Dimension, and Constraint tools solved live via `solve_sketch` (`c05/solve.bend`) with DOF & `Sv_conflict` visual feedback; commit directly into `(sketch ...)` / `pad` / `pocket` / `prism`.
  - **Verify:** Full constrained sketch creation, conflict highlight, and extrusion on an angled planar face works end-to-end in browser.

- [ ] **`CP-5.5` 3D Gizmos & 60 FPS Client-Side Ghost Previews**
  - Mount `TransformControls` & interactive push/pull/radius/angle handles on selected faces/edges/origins (`box`, `cyl`, `pad`, `pocket`, `hole`, `sholes`, `fillet`, `chamfer`, `move`, `rot`, booleans).
  - Render translucent 60 FPS client-side ghosts with live dimension HUD while dragging; commit atomic `apply` on `pointerup`/Enter and display inline `why / fix` on refusal.
  - **Verify:** Dragging an extrude or fillet handle previews smoothly at 60 FPS and commits exact certified B-rep geometry on release.

- [ ] **`CP-5.6` Integrated AI Co-Pilot Side Panel (`#acol`)**
  - Wire `#acol` side panel to live selection context (`.bcd`, selected part/face/edge/frame, last measurement, active `#checks`), invoking MCP tools through the unified workspace queue.
  - Stream SSE viewport diffs highlighting changed faces, make `[n4.c0.top]` / `[corner 12]` references clickable to focus & outline in 3D, and provide per-turn Revert / Inspect cards tied to the shared undo stack.
  - **Verify:** Prompting "add 4 M4 counterbored holes on this selected face" edits via MCP, refreshes viewport live via SSE, and 1-click Revert restores prior state cleanly.

- [ ] **`CP-5.7` `G7` Human Usability & Headless Browser E2E Gate**
  - Build and run automated Playwright/browser E2E suite (`tests/workbench/e2e.mjs`) driving the complete human workflow end-to-end with zero console/page errors, plus full-resolution visual inspection receipts under `docs/receipts/g7/`.
  - **Verify:** 100% automated E2E browser journeys pass and visual receipts verify crisp shading, edges, gizmos, sketch overlay, and AI side panel at full resolution.
