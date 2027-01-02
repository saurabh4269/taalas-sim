# BRAM family — pre-acceptance shadow matrix (Operation Geometry)

**Label:** `pre-acceptance shadow` (all receipts)  
**Branch:** `cursor/fccm-matched-v2-shadow-bram`  
**Campaign base:** `e0d34505ea9853bd16bb12bd456c32ce278e00d8`

## Pinned implementation closure

| Component | Git SHA / record |
|---|---|
| RTL + generator (WP02) | `a2707890601b85bfd9ed3d2ec113faa1e48fdaf1` |
| Runner (WP03) | `fda3e11eb86a0b6cc8ac6129f098693903f9b9a9` |
| WP04 intervention manifest | `a31a6d4d95375e3da945bbe74916bd3826b8c9d0` |
| openXC7 flake | `68a64b2137d6229599ae149f43c8dfa43235cd26` |
| Device / constraint | `xc7a200tsbg484-1`, 10 ns OOC (`fpga/constraints/p_storage_ooc.xdc`) |

Shadow receipts count toward the final matrix only if the accepted closure is byte-identical; otherwise cells are rerun after G0.

## Cell inventory (BRAM)

| Block | Cells |
|---|---:|
| WP06+WP07 core | T16/PR16 × P8,P32,P64 × seeds 7,13,29 → **18** |
| WP08 replication T16 P16 | seeds 1,2,3,5,7,11,13,17,23,29 → **10** |
| WP08 replication T16 P64 | seeds 1,2,3,5,11,17,23 → **7** |
| WP09 intervention | T16 P8 seed 7 rearranged_synthetic → **1** |
| **Total** | **36** |

Published paths:

- `results/matched_v2/core/bram/P<P>/s<seed>/<IMAGE>/`
- `results/matched_v2/replication/P<P>/bram/s<seed>/T16/`
- `results/matched_v2/intervention_runs/bram/T16_P8_s7_rearranged_synthetic/`

Each directory contains `terminal_receipt.json`, `status_summary.json`, and the experiment receipt JSON when qualified.

## Run status

**Completed 2026-12-31 UTC:** 36/36 cells **qualified**, 0 failed/invalid.  
**Summed yosys+nextpnr wall:** 3412 s (~0.95 h) on one 4-vCPU cloud VM (sequential).  
**Implementation closure SHA256** (recorded on every `terminal_receipt.json`):  
`079384bfbfcf2378f7cbc1f253af27d281bedc95fd517dc025d76e76abb00efe`

Progress log: `results/matched_v2/core/bram/shadow_batch_progress.jsonl`.

### Note on execution overlay

Runs used WP02 RTL/generator semantics at `a270789` plus the WP03 runner readmemh absolute-path fix and WP04 intervention hex swap (local coordinator overlay; not committed outside this results branch). Full routed artifacts remain in the run worktree under `taalas-sim-run/results/matched_v2/shadow_bram_runs/` (gitignored on runner checkout).