# WP11 — Second Artix-7 device (openXC7 replication)

**Branch:** `cursor/fccm-matched-v2-wp11-device`  
**Base:** `e0d3450`  
**Runs in parallel with** the Vivado WP11 branch; does not replace it.

## Objective

Replicate the matched P8 matrix on **XC7A100T-CSG324-1** (Nexys A7 class) using the same openXC7 revision as the primary cohort (`68a64b2137d6229599ae149f43c8dfa43235cd26`), so device-geometry effects can be read separately from the 200T SBG484 runs.

## Step 1 — Qualification (deadline 1 Jan 2026 12:00 IST)

1. Install toolchain: `bash fpga/cloud_nexys_toolchain_install.sh` (or HF cache tarball when `HF_TOKEN` is set).
2. Run: `bash fpga/matched_v2/device_replication/qualify_part.sh`
3. Acceptance: `bash fpga/matched_v2/device_replication/test_qualification.sh`

Preregistration: [part_preregistration.md](../../fpga/matched_v2/device_replication/part_preregistration.md).

**Kill:** no chipdb build campaign; stop after 2 h unresolved qualification.

## Step 2 — P8 matrix (deadline 3 Jan 2026 20:00 IST)

WP02 RC **`a270789`** on `cursor/fccm-matched-v2-wp02` (PR #147) via WP03 `run_matched_cell.sh` / `run-single` (merged on this branch). **Pre-acceptance only:** confirmed **backpressure defect** tracked in WP05 ([PR #151](https://github.com/saurabh4269/taalas-sim/pull/151)); **rerun the matrix on the fixed WP02 commit when relayed.** Device routing uses `run_matched_cell_device.sh` (Nexys A7 XDC + `xc7a100tcsg324` chipdb forwarded from the coordinator).

```bash
export PYTHON=$PWD/.venv/bin/python3
bash fpga/matched_v2/device_replication/run_p8_matrix.sh
# optional: WP11_SEEDS="7 13 29" WP02_SOURCE_SHA=a2707890601b85bfd9ed3d2ec113faa1e48fdaf1
```

Labels: `candidate_label` = `pre-acceptance candidate`; receipts keep **measured_eda** / **nextpnr_timed**.

Labels: `measured_eda` (synthesis/routed resources), `nextpnr_timed` (nextpnr delay estimates).

## Artifacts

| Path | Content |
|---|---|
| `results/matched_v2/device_replication/qualification/` | Step 1 receipts |
| `results/matched_v2/device_replication/runs/` | Step 2 matrix receipts |

## Handoff

- One PR into `main`; agent does not merge.
- Orchestrator integrates shared `docs/status.md` / `history.md` at review.

## Step 1 result (2026-12-31 UTC)

| Check | Outcome |
|---|---|
| Toolchain | openXC7 nix flake `68a64b2137d6229599ae149f43c8dfa43235cd26` via `fpga/cloud_nexys_toolchain_install.sh` (`.venv` completed after `python3.12-venv`) |
| Chipdb | `xc7a100tcsg324.bin` + `package_pins.csv` under prjxray `artix7/xc7a100tcsg324-1/` |
| Trivial counter | **nextpnr_timed** routed Fmax ≈ 563 MHz @ 100 MHz target (`runs/fpga/wp11_qual/trivial/`) |
| Historical T16 P8 BRAM s7 | **measured_eda** route completed on 100T CSG324 (`qualification/historical_probe/p_storage_P8_bram_s7_wp11_device_qual.json`) |

Receipt: `results/matched_v2/device_replication/qualification/qualification.json`.  
`bash fpga/matched_v2/device_replication/test_qualification.sh` passes.

## WP02 pre-acceptance smoke (2026-12-31 UTC)

T16 P8 BRAM seed 7 at `a270789` → `qualified` on `xc7a100tcsg324.bin` (`runs/wp02_preaccept/.../smoke_t16_p8_bram_s7`).

Full matrix **30/30 qualified** on cloud VM (`runs/wp02_preaccept/`): T16 + PR16 × five families × seeds 7/13/29. Placement analysis: `matrix_analysis.md` + `placement_metrics.json` (BEL-site Jaccard from `routed.json`, non-INIT FASM symdiff T16 vs PR16). **Do not** read stable `slice_lutx` counts as seed-invariant placement.

**Placement findings (pre-acceptance @ a270789):** packing census (`lut_cells_yosys`, `slice_lutx`) seed-invariant per (image, family); **BEL occupancy sets vary strongly with seed** (e.g. bram Jaccard ≈0.01–0.23 across seeds). **Non-LOGIC T16 vs PR16 at the same seed:** BEL Jaccard **1.0**, non-INIT FASM symdiff **0**, identical **nextpnr_timed** fmax — routes match apart from INIT/content. **LOGIC** differs in placement and timing between images.

```bash
.venv/bin/python fpga/matched_v2/device_replication/compute_placement_metrics.py
```

## fix_candidate @ 1266d14 (2027-01-01 UTC)

Stall-fix branch `codex/wp02-init-rom-replay` **`1266d14bad106f6367b400dde8422bce7d3ae787`** (parent `8095c4c`; RTL: `matched_weight_unit.sv` only). **30/30 qualified** on 100T with label **`fix_candidate (WP02 1266d14)`** under `runs/wp02_fix_1266d14/`.

**vs a270789 baseline:** per-cell BEL Jaccard **1.0**, PIP Jaccard **1.0**, non-INIT FASM symdiff **0**, **Δfmax = 0** on all 30 cells — routed artifacts match the pre-acceptance matrix (placement/timing unchanged for this OOC closure). **Non-LOGIC** T16 vs PR16 at same seed: same as baseline (BEL/PIP J=1, FASM symdiff 0, matched fmax).

PR: stacks on device branch ([#160](https://github.com/saurabh4269/taalas-sim/pull/160)). **Do not merge.**

## single_slot_candidate @ 5ac4cf6 (2027-01-01 UTC)

Branch `codex/wp02-single-slot` **`5ac4cf63f32954251e6b462a64df86587f4fdaa5`**. **30/30 qualified** under `runs/wp02_single_slot_5ac4cf6/`, label **`single_slot_candidate (WP02 5ac4cf6)`**.

Coordinator **`emit_ooc.py`** now sets **`TAG_W=16`** explicitly on `matched_weight_unit_p` (full-width tag shift); archived `a270789` device tops used implicit width with only 8-bit tag walk.

**vs a270789:** placement/timing **differ** (RTL changed); BEL/PIP Jaccard ≈0.15–0.39 per cell, large non-INIT FASM symdiff, non-zero Δfmax. **Non-LOGIC** same-seed T16 vs PR16: BEL/PIP J=1, FASM symdiff 0, matched fmax (as with earlier matrices).

PR [#166](https://github.com/saurabh4269/taalas-sim/pull/166) (stack). **Do not merge.**

## WP02 acceptance @ 0a5d430 (2027-01-01 UTC)

Official pin: **`0a5d4304530de95c5bf3864ae9bb1c7e67f97eea`** on `cursor/fccm-matched-v2-wp02` (PR **#147**). Qualification record: `results/matched_v2/qualification/wp02_acceptance_record.json`.

| Artifact | sha256 |
|---|---|
| `fpga/matched_v2/rtl/matched_weight_unit.sv` | `986ed8b29849349a65bcb7b9c6d5f6d9ca24dc491552c647db94ba80608d486d` (= single-slot `5ac4cf6`) |
| `fpga/matched_v2/generator/emit_ooc.py` | `37436edcd19ea7a6a8513752790af0f769bfe58825ccd33d539f94f8acdab5ca` (EXT2 **#158** `TAG_W=16`; differs from per-branch coordinator patches) |

**Simulated (acceptance record):** 240/240 stress, 40/40 sim matrix. **Measured EDA (acceptance record):** 20/20 synth cells regenerated.

**100T device matrix (bound):** **30/30 qualified** under `runs/wp02_accepted_0a5d430_bound/`, label **`matched_v2_accepted bound (rtl_commit 0a5d430)`**. Runner: `run_bound_accepted_matrix.sh` → `run_bound_cell_device.sh` (detached worktree @ `0a5d430`, full 12-file RTL/generator pin, `resolved_sources` + `validate_bound_core_receipt` per PR **#179** / **#144**). Provisional coordinator-mix run archived at `wp02_accepted_0a5d430_provisional/` (12-row `matrix_summary.json` partial rerun — do not cite).

Validation: `bound_receipt_validation.json` (**30/30** `validate_bound_core_receipt` clean). Vs provisional: bram/lutram/init **ΔLUTX=0** on all 12 RAM-family cells; **18/30** LOGIC/image rows show LUTX/fmax drift where provisional used coordinator generator paths (see `bound_vs_provisional.json`).

**Carry-over from `5ac4cf6`:** **0/30** — archived `top_*_P8.sv` from the single-slot matrix differs from acceptance generator output even when RTL hashes match; receipts **not** relabeled (`wp02_carryover_5ac4cf6.json`).

_Last updated: 2027-01-01 (WP02 acceptance device matrix 30/30 @ 0a5d430)._