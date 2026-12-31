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

Worktree `source_git_sha` for generation: `fda3e11` (includes WP02 RTL + hex-path fix). Closure components are recorded separately above.

ChipDB SHA256 recorded per cell in `shadow_receipt.json` from live `CHIPDB` at run time.

## Cell plan (INIT-S family)

| Work package | Cells |
|---|---:|
| WP06+WP07 core | T16/PR16 × P8,P32,P64 × seeds 7,13,29 (18) |
| WP08 replication | T16 P64 seeds 1,2,3,5,11,17,23 (7) |
| WP09 intervention | T16 P8 seed 7 rearranged synthetic (see below) |

## WP09

Generator at pinned commits has no manifest-backed scheduled-stream override; using the rearranged coefficients would require a synthesis-input change beyond the reference recipe. Recorded as **skipped** with reason `intervention_requires_generator_stream_override`.

## Status

See terminal receipts under `results/matched_v2/core/init_s/`, `results/matched_v2/replication/P64/init_s/`, and `results/matched_v2/intervention_runs/init_s/`.