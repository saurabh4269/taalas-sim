# INIT-S shadow matrix worker (pre-acceptance)

**Label:** `pre-acceptance shadow`  
**Branch:** `cursor/fccm-matched-v2-shadow-init_s`  
**Base:** `e0d34505ea9853bd16bb12bd456c32ce278e00d8`

## Implementation closure (pinned)

| Component | SHA / revision |
|---|---|
| RTL + generator (WP02) | `a270789` (`cursor/fccm-matched-v2-wp02`, PR #147) |
| Runner (WP03) | `fda3e11` (`cursor/fccm-matched-v2-wp03`, PR #146) |
| WP04 intervention manifest | `a31a6d4` (`cursor/fccm-matched-v2-wp04`, PR #145) |
| Device | `xc7a200tsbg484-1` |
| OOC clock | 10 ns (100 MHz target) |
| openXC7 flake | `68a64b2137d6229599ae149f43c8dfa43235cd26` |
| ChipDB (sbg484) SHA256 | `3de06982745b44f6ece2aab03667239436392bbd3f292aeccd6e9355814b4224` |

Worktree `source_git_sha` for generation: `fda3e11`. Per-cell `shadow_receipt.json` and `terminal_receipt.json` repeat the closure block above.

## Cell plan (INIT-S family)

| Work package | Cells | Outcome |
|---|---:|---|
| WP06+WP07 core | T16/PR16 × P8,P32,P64 × seeds 7,13,29 | 18/18 **qualified** |
| WP08 replication | T16 P64 seeds 1,2,3,5,11,17,23 | 7/7 **qualified** |
| WP09 intervention | T16 P8 seed 7 rearranged synthetic | **skipped** (see below) |

## WP09

Pinned generator (`fda3e11`) has no manifest-backed scheduled-stream override for the WP04 rearranged coefficients. Running the intervention would change synthesis inputs relative to the reference recipe. Recorded as `skipped` / `intervention_requires_generator_stream_override` under `results/matched_v2/intervention_runs/init_s/`.

## Run notes

- Toolchain: `fpga/cloud_nexys_toolchain_install.sh` (openXC7 rev `68a64b2`); Yosys from nixpkgs pin in install script.
- Cloud VM: 4 vCPU, 16 GiB swap; up to **2** concurrent `nextpnr` jobs.
- Batch wall clock (remaining 24 cells): 2026-12-31T18:46:10Z → 2026-12-31T19:30:19Z (~44 min).
- Sum of per-cell yosys+nextpnr wall times (25 qualified EDA cells): **3560 s**.

Receipts: `results/matched_v2/core/init_s/**`, `results/matched_v2/replication/P64/init_s/**`, `results/matched_v2/intervention_runs/init_s/**`.

---

## fix_candidate_shadow (WP02 ROM replay skid, `1266d14`)

**Label:** `fix_candidate_shadow`  
**Branch:** `cursor/fccm-matched-v2-shadow-init_s-fix-3d90` (stacked on pre-acceptance shadow PR)  
**RTL pin:** `1266d14` on `codex/wp02-init-rom-replay` (parent `8095c4c`); only `fpga/matched_v2/rtl/matched_weight_unit.sv` differs from generator closure `a270789`.  
**Runner / constraints / openXC7 / chipdb:** unchanged (`fda3e11`, 10 ns OOC, chipdb SHA256 as above).

| Work package | Cells | Outcome |
|---|---:|---|
| WP06+07 core | 18 | 18/18 **qualified** |
| WP08 replication (T16 P64 extra seeds) | 7 | 7/7 **qualified** |
| WP09 intervention | 1 | **skipped** (same generator limit) |

**Deltas vs pre-acceptance shadow (`a270789` RTL):** every qualified cell records `delta_vs_baseline_a270789` in `terminal_receipt.json`. Aggregated table: `results/matched_v2/core/init_s/fix_candidate_shadow/delta_vs_a270789_summary.json`.

**Pattern (INIT-S, measured_eda LUT count):** P8 cells +316 LUTs vs baseline; P32 +1134; P64 +2225 (constant across seeds/images at each width). **Fmax:** mixed sign per cell (see summary JSON); largest negative deltas cluster on P8 (−27 to −51 MHz vs baseline).

Batch wall clock (24 cells after pilot): 2027-01-01T00:05:04Z → 2027-01-01T01:03:02Z (~58 min, parallelism 2). Sum of per-cell yosys+nextpnr wall times (25 qualified): **4458 s**.

If final WP02 acceptance lands with a byte-identical `matched_weight_unit.sv` to `1266d14`, these receipts may carry over; otherwise rerun at acceptance SHA.

Receipt paths use `fix_candidate_shadow/` segment under each family tree (baseline `a270789` receipts unchanged).

---

## single_slot_shadow (WP02 `5ac4cf6`, codex/wp02-single-slot)

**Label:** `single_slot_shadow`  
**RTL pin:** `5ac4cf6` (single clock-enabled response register; Yosys LUT count below `a270789`).  
**Runner:** `fda3e11`; **OOC wrapper:** `TAG_W=16` (`emit_ooc.py` sha `9ab3aec6…` on branch; differs from acceptance `37436edc…`).  
**Outcome:** **26/26** qualified EDA (WP09 intervention included after generator stream override). Receipts under `single_slot_shadow/` subtrees.

**Carry-over to WP02 acceptance (`0a5d430`):** **not eligible** — regenerated OOC top byte-differs from acceptance generator while `weight_init_*` matches (`results/matched_v2/qualification/wp02_carryover_single_slot_shadow.json`).

---

## matched_v2_accepted T16 core (WP02 `0a5d4304530de95c5bf3864ae9bb1c7e67f97eea`)

Six **T16** core cells (INIT-S, P8/P64 × seeds 7/13/29) rerun at acceptance SHA for agent **E** / geometry reuse predictions.

| Path | File |
|---|---|
| `results/matched_v2/core/init_s/P8/s{7,13,29}/T16/` | **only** `p_storage_P8_init_s_s<seed>.json` |
| `results/matched_v2/core/init_s/P64/s{7,13,29}/T16/` | **only** `p_storage_P64_init_s_s<seed>.json` |

Co-located EDA/support artifacts for acceptance reruns live under `…/wp02_accepted_support/T16/` (terminal receipt, manifests, logs). Shadow-published `p_storage_*_shadow*.json` belong in `…/shadow_publish/`, not under `…/T16/` (geometry validator warns on extras there).

Each receipt: `schema_version=taalas-experiment-v2`, `storage_style=init_s`, `inputs.git_head=0a5d4304530de95c5bf3864ae9bb1c7e67f97eea`, `route_completed=true`, `wire_overuse=0`, `resources.datapath_gate_ok=true`, `resources.routed_physical_bels` with `slice_lutx` / `slice_ffx` / `ramb36e1`.

Pre-push check (INIT-S only, all six PASS field validation):

`PYTHONPATH=. python3 eval/matched_v2/prospective/validate_core_receipts.py --dry-run-finalize` → **canonical p_storage receipts under core: 6** (full **30/30** rows pending other families).

---

## `matched_v2_accepted` (WP02 `0a5d430…`, full INIT-S scope)

Same **26-cell** scope as shadow campaigns (18 core + 7 WP08 replication + 1 WP09 intervention). Published under `matched_v2_accepted/` subtrees; live summary at `results/matched_v2/core/init_s/matched_v2_accepted/campaign_summary.json` (routed fmax, attempt counts, failure archive paths). WP09 **rearranged_synthetic** uses WP04 `load_variant_scheduled_stream(ROOT, manifest, "rearranged_synthetic")` inside `emit_one_cell` (not `t16_trits()` / row-major resort). Frozen sidecars: `.codes` + `*_packed.hex`. **Gate:** `fpga/matched_v2/generator/loaded_memory.py` fingerprints INIT/readmemh bytes actually synthesized; `post_synth_gates.py` compares treatment to a regenerated control `gen_dir` (not `word_hex.svh` metadata). Bound intervention receipt body pinned at **`7f17ff42…`** (PR **#171** campaign). Acceptance: `PYTHONPATH=. python3 eval/matched_v2/validate_intervention_receipts.py`.

**Bound scope (2027-01-01):** **20/20** cells in the PR16 + T16 P32 + WP08 + WP09 slice rerun with `run_bound_cell.sh` / `run_bound_accepted_cell.py`; each passes `validate_bound_core_receipt`. Prior unbound JSON under `provisional_unbound/`. WP03 kind env vars: `docs/matched_v2/wp03_bound_runner_kinds.md`. The six T16 P8/P64 seal receipts at flat `core/init_s/P{8,64}/s*/T16/` remain the WP02-bound canonical core for agent E.