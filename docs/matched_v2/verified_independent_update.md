# Independent verified cross-stream update (`verified_independent_update`)

Addresses the non-circularity objection: coefficient bits are derived from the **target logical OP layout** and a **parent-only fabric template**, not from a donor target route’s INIT/FASM.

**Driver:** `fpga/matched_v2/reuse/run_verified_independent_update.py`  
**Receipt:** `results/matched_v2/reuse/committed/verified_independent_update.json`  
**Pass/fail table:** [verified_independent_update_table.md](verified_independent_update_table.md)

## Results — TASK B BRAM + INIT-S (2027-01-01, in progress)

Driver: `fpga/matched_v2/reuse/run_verified_independent_bram_init_s.sh`  
Receipt: `results/matched_v2/reuse/committed/verified_independent_update_bram_init_s.json`  
EXT2-style families **bram** (RAMB36 `INIT_xx`/`INITP_xx` FASM) and **init_s** (LUT6 planes) at **P8** and **P64**, seed **7**: parent-only template, Yosys readmemh closure for BRAM encode (`bram_yosys_init.py`), swapped-site negative control added.

## Results (2027-01-01, B2Q, seed 7, bound WP02 @ `0a5d430`)

| family | P | Independent FASM→decode | Claim |
|--------|--:|-------------------------|--------|
| **lutram** | 8 | **pass** (0/16384 trits); **512** nonzero INIT writes; incremental **~11.7 s** wall-clock | Full non-circular coefficient path |
| **lutram** | 64 | **pass** (0/16384); **512** writes; incremental **~10.6 s** | Same |
| **init_p** | 8 | **fail** — parent-only prjxray LHS map blocked (Yosys INIT ≠ post-route FASM literals); routed-json encode decode **1410** word mismatches | **Restricted:** no FASM claim for INIT-P until BEL→LHS calibration lands |

Functional check: **simulated** Verilator smoke on independent `emit_cell` B2Q gen (32 vectors), not fasm2bels post-impl netlist.

## init_p synth fingerprint vs identical non-INIT FASM

On bound WP02 parents, cross-stream B2Q changes only the **paramod `matched_unit_p` / top `u` wrapper** connectivity in the INIT-stripped structural fingerprint (typically one differing netlist entry per direction) while all **512** `weight_init_p_read_p` `LUT6_2` leaf **names and sites** stay fixed; those wrapper cells are outside the coefficient-site template, so post-place **non-INIT FASM is unchanged** and only INIT coefficient lines move.

## Step labels

| Step | Label |
|---|---|
| Template route @ `0a5d430` | measured_eda |
| Logical oracle (emit B2Q layout) | derived |
| Encode + patch FASM + decode | measured_eda |
| Verilator smoke | simulated |
| Incremental / full-rebuild wall | measured wall-clock |

Full target P&R is optional **external rebuild oracle** timing only.