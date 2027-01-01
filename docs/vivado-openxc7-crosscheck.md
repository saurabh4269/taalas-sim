# Vivado vs openXC7 (historical storage OOC)

Supplements WP11. Primary artifact: [`results/vivado_crosscheck_v1.json`](../results/vivado_crosscheck_v1.json) when present.

## Scope

- Part: `xc7a200tsbg484-1`, OOC 100 MHz (`fpga/constraints/p_storage_ooc.xdc`).
- Images: **T16** (`t16_clean_v1` openXC7), **PR16** (sealed `pr16_prospective_v1` receipts).
- Width **P16**, five storage families, Vivado **three** `place_design -directive` corners vs openXC7 **implementation seeds** 7/13/29.

## Honest comparison rules

- Vivado numbers are **vivado-timed (post-route, OOC)** from `report_timing_summary` after `route_design`.
- openXC7 numbers are **nextpnr-timed** from committed receipts.
- LUT/FF/BRAM counts use each tool’s post-route accounting; they are related but not bitwise comparable.
- A failed route or missing receipt is recorded in `failures[]`, not silently dropped.
- **Withdrawn (2026-01-01, PR #177 §4):** six P16 rows (**T16/PR16 × LOGIC/LUTRAM/BRAM**) — Vivado arms synthesized empty shells before absolute `.hex` path fix; see `withdrawn_comparisons` and `comparison_status: withdrawn` in the JSON. Do not treat as a completed cross-check matrix.

## Driver

- `tools/vivado_crosscheck.sh` / `tools/vivado_ooc_impl.tcl`
- `eval/vivado_crosscheck_v1.py` aggregates receipts.