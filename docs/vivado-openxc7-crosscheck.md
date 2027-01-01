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

## Driver

- `tools/vivado_crosscheck.sh` / `tools/vivado_ooc_impl.tcl`
- `eval/vivado_crosscheck_v1.py` aggregates receipts (run dirs use `d0`/`d1`/`d2` suffixes).
- Failed Vivado arms append to [`results/vivado_crosscheck_failures.json`](../results/vivado_crosscheck_failures.json).
- Retry INIT-P/S/LOGIC only: `CROSSCHECK_FORCE=1 CROSSCHECK_FAMILIES="INIT-P INIT-S LOGIC" VIVADO_SKIP_QUALIFY=1 bash tools/vivado_crosscheck.sh`
- Missing T16 P16 openXC7 seeds 13/29: `bash tools/run_t16_p16_openxc7_seeds.sh` (requires `env/openxc7.sh` + yosys on PATH).