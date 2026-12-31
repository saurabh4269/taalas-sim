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