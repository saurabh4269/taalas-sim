# Bound runner extensions (INIT-P PR #173 → WP03)

PR **#179** ships `run_bound_cell.sh` for factorial cells (`IMAGE=T16|PR16`, `FAMILY`, `P`, `SEED`).  
INIT-P **matched_v2_accepted** needed two minimal additions on branch `cursor/fccm-single-slot-shadow-init-p-3fc7`:

1. **`run_bound_intervention.sh`** + **`intervention_bound.py`** + **`run_bound_from_gen.sh`**  
   WP09 rearranged-synthetic intervention uses pre-built `gen/` (not `fpga.matched_v2.generator.generate`). The from-gen script mirrors `run_matched_cell.sh` post-gen: `publish_gate`, `source_closure`, `attach_to_receipt`, `validate_bound_core_receipt`.

2. **No CLI change** for PR16 / WP08 P16: `IMAGE=PR16` or `IMAGE=T16` with `P=16` already works via existing `CellSpec` / `run-single`.

Orchestrator: `results/matched_v2/core/init_p/run_bound_accepted_23.sh` (22× `run_bound_cell` + 1× `run_bound_intervention`).