# EXT2 — Actual implementation reuse (feasibility)

**Package:** `cursor/fccm-matched-v2-ext2`  
**Last updated:** 2026-01-01 (weight-opaque synth variant — struct match + graft reuse on opaque T16 parent; PR branch `cursor/weight-opaque-synth-c7fa`)

## Retractions (PR #177 §5, Codex evidence audit)

The following claims in earlier EXT2 drafts were **withdrawn** until independent evidence passes the gates below:

| Withdrawn claim | Why |
|-----------------|-----|
| **“Patched hardware verified”** (reviewer OK on all four P8 families) | FASM patch checker parsed the legacy space-separated FASM token format, so prjxray `TILE.BEL.INIT[63:0] = …` lines reported **0** donor sites and **0** writes while JSON patch reported thousands of `patched_init_fields` — false pass. BRAM scoreboard used **donor `gen/weight_words` hex closure**, not independent patched INIT decode. |
| **Unchanged-route timing validation** | Parent/donor **full-route** `nextpnr.log` fmax (e.g. 167–217 MHz on P8) is **not** fmax of an INIT-only edit on the parent route. **152.79 MHz** (P64 BRAM large case) is **`patched_timing.py` netlist INIT patch + full re-place+route**, labeled separately as `patched_netlist_reroute_fmax_mhz`. |
| **~37–46 s P8 / ~136 s P64 “saved” vs PR16** | Prior `time_saved` used **JSON patch wall only**, omitting reviewer verification and patched-netlist reroute. Savings now use **`end_to_end_reuse_s`** = patch + `verification_wall_s` + optional `patched_netlist_reroute_wall_s` vs `pr16_full_route_s`. |

## Functional verification (reviewer protocol)

Per reuse trial we report `comparison.reviewer_verification` in `feasibility_report.json`:

| Check | What it proves | Label |
|--------|----------------|-------|
| **FASM coefficient patch** | prjxray LHS map from T16 `routed.fasm`; **nonzero** `patched_init_feature_writes` when JSON/`keys_requiring_edit` require edits; **independent PR16 readback** (`pr16_coefficient_readback_ok`) | `measured_eda` |
| **FASM placement** | Non-INIT prjxray features identical to T16 full route | `measured_eda` |
| **Emit closure (not functional alone)** | `pack_op_words(checkpoint)` digest == donor `cell_meta` == `gen/weight_words.hex` (`emit_closure_ok`) | `measured_eda` |
| **Scoreboard (patched hardware)** | WP01 scoreboard on words from **patched post-route JSON primitive read**; fails if words come from donor hex closure (`words_independent_patched_read`) | `simulated` |
| **FASM mechanism** | T16 vs PR16 at same seed: BEL/PIP Jaccard + WP11 non-INIT symdiff | `measured_eda` |
| **Timing (split)** | `parent_full_route_fmax_mhz` / `donor_full_route_fmax_mhz` = unchanged full routes; `patched_netlist_reroute_fmax_mhz` = INIT-patched netlist reroute only | `nextpnr_timed` |

**`functional_ok`** = FASM gates **and** scoreboard **only** (emit closure reported separately).

## Nonzero-edit P8 reference (INIT-P, seed 7, T16→PR16)

**Measured_eda** coefficient FASM patch on WP03 artifacts (not rerunning nextpnr):

| Field | Value |
|--------|--------|
| Parent | `results/matched_v2/reuse/eda_runs_wp03/init_p/T16_OP_init_p_P8__seed7/ext2_t16_init_p_s7/routed.fasm` |
| Donor | `…/init_p/PR16_OP_init_p_P8__seed7/ext2_pr16_init_p_s7/routed.fasm` |
| `keys_requiring_edit` | **512** |
| `patched_init_feature_writes` | **512** |
| `pr16_coefficient_readback_ok` | **true** |
| JSON patch (same pair) | `patched_init_fields` **1024** routed cells (see `run_feasibility --report-only`) |
| Record | `results/matched_v2/reuse/p8_init_p_nonzero_fasm_case.json` |

Unchanged-route parent/donor fmax **167.11 MHz** (both images, seed 7). Patched-netlist reroute fmax is **not** claimed equal to that without a fresh `patched_timing.py` run.

**WP02 acceptance:** git **`0a5d4304530de95c5bf3864ae9bb1c7e67f97eea`** (PR **#147**). Record: `results/matched_v2/qualification/wp02_acceptance_record.json`. Carry-over: `wp02_carryover.py` + `5ac4cf6` single-slot matrix.

**P64 core matrix:** `run_p64_core_matrix.py` — in flight on `cursor/post-route-scoreboard-p64-c7fa` (PR **#158**).

**Timing note:** nextpnr report-only on finished `routed.json` crashes (`std::out_of_range`). Patched timing uses netlist INIT patch + reroute (`patched_timing.py`).

### Mechanism (P8 seed 7, T16 vs PR16 full routes, xc7a200t)

| Family | BEL Jaccard | PIP Jaccard | Non-INIT key symdiff | Coefficient FASM diffs | Parent / donor fmax (MHz) |
|--------|-------------|-------------|----------------------|-------------------------|---------------------------|
| init_p | 1.0 | 1.0 | **0** | yes (512 coeff lines) | 167.11 / 167.11 |
| init_s | 1.0 | 1.0 | **0** | yes | 183.76 / 183.76 |
| lutram | 1.0 | 1.0 | **0** | yes | 140.21 / 140.21 |
| bram | 1.0 | 1.0 | **0** | yes | 217.44 / 217.44 |

Placement-equivalent at fixed seed: coefficient INIT/INITP values differ; reuse value is **honest wall-time accounting** plus FASM/scoreboard gates above — not “same fmax as parent without reroute.”

## Commands

```bash
export PATH=/home/ubuntu/taalas-ws/yosys-nix/bin:$PATH
python3 -m unittest fpga.matched_v2.reuse.test_ext2_reuse -v
python3 -m fpga.matched_v2.reuse.run_feasibility --report-only --families init_p,bram,lutram,init_s
```

## Measured cohort (T16 ↔ PR16, P8 seed 7)

Regenerate: `feasibility_report.json`. **Do not** treat pre-audit “reviewer OK” / savings table as authoritative; use post-audit `functional_ok`, `end_to_end_reuse_s`, and split timing fields.

## Cross-stream reuse (B2Q, WP04 rearranged synthetic) — P8 seed 7

**Measured_eda** target full routes + **failure receipts** for in-place T16-route patch (placement not equivalent to T16@seed7; unlike T16→PR16).

| Target | `scheduled_op` digest (P8) | Full route wall (s) | fmax (MHz) | Netlist struct ≡ T16 parent | Coeff reuse on T16 route |
|--------|----------------------------|---------------------|------------|-----------------------------|---------------------------|
| **B2Q** (`b2_q`) | `a2423158…` | ~46 | ~145.5 | **no** | **failure** (FASM readback mismatch) |
| **REARRANGED_SYNTHETIC** (WP04) | `6e4f0c74…` | ~46 | ~145.5 | **no** | **failure** |

T16 parent reference @ seed 7: fmax **167.11 MHz**, full route wall **~50 s**. Report: `results/matched_v2/reuse/stream_reuse_eval/P8_seed7_cross_stream_report.json`. Driver: `fpga/matched_v2/reuse/run_stream_reuse_eval.py`.

**P64:** not run — no qualified T16 INIT-P P64 parent artifact in tree at evaluation time.

### Root cause (T16 parent route → B2Q, P8 seed 7)

**Not placement nondeterminism.** Same seed **7**, but T16 and B2Q post-synth JSON fingerprints (INIT stripped, `u_unit` excluded) **differ** for `init_p`, `lutram`, and `bram`. T16→PR16 on the same artifacts **matches** (BEL/PIP Jaccard **1.0**). Evidence: `results/matched_v2/reuse/stream_reuse_eval/root_cause_B2Q_P8_s7.json`; driver `fpga/matched_v2/reuse/root_cause_cross_stream.py`.

**Mechanism:** RTL storage **geometry is fixed** (INIT-P: **512** `LUT6_2` leaves + **330** decode `LUT6` in `weight_init_p_read_p`). Weight change propagates through read/decode; Yosys/ABC **re-clusters** ~**314** net `LUT6` and `matched_weight_unit_p` **paramod** instances — connectivity on the **512** named coefficient leaves is unchanged, but the global synth graph is not. Full routes therefore bind **different BELs** (INIT-P coeff `u_p*$LUT` BEL Jaccard **~0.17** vs **1.0** for PR16).

| Family | Synth struct ≡ T16 | BEL Jaccard | Donor coeff FASM sites missing on parent | FASM readback keys fail | Trit mm parent route vs B2Q hex | Trit mm cell-name INIT graft on routed JSON |
|--------|-------------------|-------------|------------------------------------------|-------------------------|----------------------------------|---------------------------------------------|
| **init_p** | **no** | 0.19 | **866** / 1858 | **1970** | **1370** / 16384 | **0** / 16384 |
| **lutram** | **no** | 0.07 | **1016** / 1538 | **2272** | **1370** / 16384 | **0** / 16384 |
| **bram** | **no** | 0.15 | **632** / 1030 | **1504** | **1370** / 16384 | **1370** / 16384 |

**Readback interpretation:** FASM patch fails because coefficients are keyed by **fabric site**, not logical `u_p` name — partial overlap cannot exhaustively match donor map. **INIT-P / LUTRAM:** logical graft on shared routed cell names recovers **all 16384** trits, proving content fits the **same macro layout** but not the **parent physical binding**. **BRAM:** naive INIT graft does not update RAMB `INIT_xx` parameterization on the parent route; in-place reuse still blocked by synth/placement mismatch.

**Weight-invariant reuse (measured control):** T16→PR16 **init_p / init_s / lutram / bram** @ seed 7 — struct match + BEL Jaccard **1.0** (`feasibility_report.json`). Cross-stream B2Q — **failure receipts** for all three storage families tested.

### Weight-opaque synthesis boundary (variant, P8 seed 7)

Separate from frozen WP02 **`0a5d430`** and the prospective B2Q sweep. `MATCHED_SYNTH_PROFILE=opaque` (`-DMATCHED_V2_WEIGHT_OPAQUE`): placeholder INIT in generated leaves, `keep_hierarchy` on storage modules, no `readmemh` weight bind during Yosys. Real `weight_words.hex` still emitted for readback oracle.

| Family | Opaque synth fingerprint ≡ T16 / B2Q / WP04? | T16 opaque fmax (MHz) | Bound **0a5d430** T16 fmax (MHz) | Legacy **wp03** ext2 T16 fmax (MHz) | B2Q graft trit mm | WP04 graft trit mm |
|--------|---------------------------------------------|----------------------|--------------------------------|-------------------------------|-------------------|---------------------|
| **init_p** | **yes** (all three) | **145.52** | **145.52** (PR **#173**) | **167.11** | **0** / 16384 | **0** / 16384 |
| **lutram** | **yes** | **174.92** | **174.92** (PR **#167**) | **140.21** | **0** / 16384 | **0** / 16384 |
| **bram** | **yes** | **216.50** | **216.50** (PR **#172**) | **217.44** | **0** / 16384 | **0** / 16384 |

**Digest audit:** `committed/digest_compare_P8_s7.json` — opaque T16 **netlist/routed/fasm** sha256 **≠** canonical reruns at **`0a5d430`** (`run_bound_wp02_t16.py`); verdict **`opaque_route_differs_from_bound_wp02`** (routes are **not** bound-receipt copies). **Canonical cross-stream parent (P8 s7 slice):** `committed/root_cause_bound_wp02_0a5d430_P8_s7.json`. **Full grid driver:** `fpga/matched_v2/reuse/run_bound_root_cause_grid.py` → `committed/root_cause_bound_wp02_0a5d430_grid.json` + [root_cause_bound_grid.md](root_cause_bound_grid.md) (P8/P64 × seeds **7/13/29** × five families × B2Q + REARRANGED_SYNTHETIC; **`measured_eda`**, bound parents @ **`0a5d430`**, chipdb prefix **`3de06982…`**). **Bitstream frame audit (P8 s7 B2Q):** `committed/frame_audit_P8_s7_summary.json` — parent vs patched `fasm2frames` line diffs **128 / 36 / 68** (bram/lutram/init_p); **0** non‑coefficient FASM keys in delta.

Route opaque T16 parent once per family; coefficient-only **FASM site patch** (no reroute) with **non-INIT symdiff = 0**; exhaustive post-route decode vs target `weight_words.hex`. **Committed record:** `results/matched_v2/reuse/opaque_eval/committed/opaque_eval_P8_s7.json` plus per-target `readback/` and `patched_fasm/` ( **`measured_eda`** ). Opaque T16 timing proof carries **own** `nextpnr.log` digest and **netlist.json** sha256 (not WP02 ext2 receipts). **INIT-P** opaque B2Q/WP04 full routes vs T16 parent: **BEL/PIP Jaccard 1.0** (init_p @ seed 7). Driver: `fpga/matched_v2/reuse/run_opaque_eval.py`; unit test `fpga/matched_v2/generator/test_opaque_synth.py`.

**Functional:** 16384-trit post-route decode is authoritative. Verilator smoke: **lutram/bram/init_p PASS** (PR **#183** `layout.op_stream` emit + `advance`-gated INIT read). Opaque boundary still gated separately from bound-grid **`measured_eda`** parents.

## Handoff

Orchestrator updates repo-wide status/history. **Do not merge** until orchestrator accepts.