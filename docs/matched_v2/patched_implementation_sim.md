# Task A: patched implementation simulation

Driver: `fpga/matched_v2/reuse/run_patched_implementation_sim.py`  
Receipt: `results/matched_v2/reuse/committed/patched_implementation_sim.json`

## Netlist reconstruction (measured_eda)

Independent B2Q logical words are forward-encoded into prjxray coefficient FASM and merged into the **parent** bound WP02 T16 `routed.json` via `apply_patched_fasm_to_routed_doc`. That JSON is the simulatable post-route structural netlist (placed cells + INIT parameters).

`fasm2bels` / RapidWright is probed but **not** required on the cloud path: when absent, INIT merge on nextpnr JSON is the reconstruction method (`patched_implementation_reconstruct.py`).

## Functional simulation (simulated)

Verilator runs `matched_cosim_top` (`cosim_build.py` / `cosim_cli`) over the synth `matched_weight_unit` control path with **storage** loaded from the patched post-route primitive decode (`word_hex.svh`), not from `emit_cell` hex. The golden model is the B2Q logical checkpoint OP layout (WP01 `Scoreboard` / exhaustive `iter_op_transactions`).

| Check | Label |
|---|---|
| Patched FASM → routed.json → storage decode vs B2Q oracle | measured_eda |
| Exhaustive or smoke MAC / tag / response ordering | simulated |
| Stall, backpressure, reset mid-stream (`run_stall_qualification`) | simulated |

**Not covered:** post-route interconnect delay, `fasm2bels` gate-level fabric, board timing.

## Negative controls (must fail)

| Control | Expect |
|---|---|
| Flip one coefficient bit before load | Scoreboard mismatch (**simulated**) |
| Swap two template site assignments in encode map | Decode ≠ B2Q oracle (**measured_eda**) |
| Unpatched parent T16 storage image vs B2Q golden | Scoreboard mismatch (**simulated**) |