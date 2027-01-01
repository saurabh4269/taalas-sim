# BRAM — `matched_v2_accepted` matrix (WP02 **0a5d430**)

**Label:** `matched_v2_accepted`  
**Branch / PR:** `cursor/fccm-matched-v2-shadow-bram-single-slot-684c` ([#172](https://github.com/saurabh4269/taalas-sim/pull/172))  
**Do not merge** until G0 / orchestrator direction.

## Closure

| Field | Value |
|---|---|
| WP02 acceptance | `0a5d4304530de95c5bf3864ae9bb1c7e67f97eea` (PR #147) |
| Runner | `fda3e11eb86a0b6cc8ac6129f098693903f9b9a9` |
| `emit_ooc.py` | `37436edc…` (TAG_W=16, EXT2 #158) |
| Device / clock | `xc7a200tsbg484-1`, 10 ns OOC |

Driver: `scripts/matched_v2_accepted_bram_matrix.py`  
Run logs (runner checkout): `taalas-sim-run/results/matched_v2/accepted_bram_runs/` (not in git).

## Cells (**36**)

Same inventory as [shadow_bram.md](shadow_bram.md): 18 core (T16+PR16 × P8,P32,P64 × s7,13,29), 17 replication, 1 intervention.

## Publish paths

- Core: `results/matched_v2/core/bram/P<P>/s<seed>/<IMAGE>/`
- T16 canonical (agent E): `…/T16/p_storage_P<P>_bram_s<seed>.json` only under `T16/` (shadow artifacts in `shadow_publish/`)
- Replication: `results/matched_v2/replication/P<P>/bram/s<seed>/T16/`
- Intervention: `results/matched_v2/intervention_runs/bram/T16_P8_s7_rearranged_synthetic/`
- Campaign meta: `results/matched_v2/accepted/bram/` (`attempt_manifest.json`, `status_summary.json`, `archive_failures/`)

## Status

See `results/matched_v2/accepted/bram/status_summary.json` and `attempt_manifest.json`.