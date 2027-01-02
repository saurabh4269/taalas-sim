# Task A: patched implementation simulation

Driver: `fpga/matched_v2/reuse/run_patched_implementation_sim.py`  
Receipt: `results/matched_v2/reuse/committed/patched_implementation_sim.json`  
Table: [patched_implementation_sim_table.md](patched_implementation_sim_table.md)

## What this is

**`dut_mode`: `decoded_content_rtl_cosimulation`** — Verilator exercises Yosys synth `matched_weight_unit` with coefficient storage loaded from an **independent decode** of the patched post-route INIT merge. This validates **decoded coefficient content + RTL behavior**, not timing or interconnect on the placed fabric.

Families in the paper receipt: **lutram** (PR #192 path) and **init_p** (PR #197 pin_perm path).

## Netlist reconstruction (measured_eda)

Independent B2Q logical words → prjxray FASM → parent bound WP02 T16 `routed.json`:

| family | merge |
|--------|--------|
| lutram | `apply_patched_fasm_to_routed_doc` |
| init_p | `apply_calibrated_fasm_to_routed_init_p` after `calibrate_from_parent` / per-LUT pin permutation |

`fasm2bels` is attempted (`attempt_fasm2bels_netlist`): pip/venv first, conda only if `FASM2BELS_ALLOW_CONDA`. Cloud default skips conda (TOS); gate-level unisim MAC not run when verilog is absent.

Regenerate the table: `python -m fpga.matched_v2.reuse.render_patched_implementation_sim` (reads `results/matched_v2/reuse/committed/patched_implementation_sim.json`).

## Functional simulation (simulated)

`matched_cosim_top` + B2Q golden (`load_b2_q`). INIT-P sim dirs regenerate `weight_init_p_P{p}.sv` from decoded OP words.

| Check | Label |
|---|---|
| Patched FASM → routed.json → storage decode vs B2Q oracle | measured_eda |
| Exhaustive MAC / tags / ordering | simulated |
| Stall / b2b / reset (`run_stall_qualification`) | simulated |
| Stall calibration: patched vs RTL emit vs unpatched T16 | simulated |

## Negative controls

| Control | lutram | init_p |
|---|---|---|
| Flip coefficient bit | scoreboard (**simulated**) | scoreboard |
| Swap | mis-apply two **distinct** `lhs_to_cell` targets | swap two **distinct FASM literal** values |
| Unpatched T16 storage | scoreboard vs B2Q | same |