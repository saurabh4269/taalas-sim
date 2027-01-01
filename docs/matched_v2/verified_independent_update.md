# Independent verified cross-stream update (`verified_independent_update`)

Addresses the non-circularity objection: coefficient bits are derived from the **target logical OP layout** and a **parent-only fabric template**, not from a donor target route’s INIT/FASM.

**Driver:** `fpga/matched_v2/reuse/run_verified_independent_update.py`  
**Receipt:** `results/matched_v2/reuse/committed/verified_independent_update.json`  
**Pass/fail table:** [verified_independent_update_table.md](verified_independent_update_table.md)

## Results — TASK B BRAM + INIT-S (2027-01-01, measured_eda)

Driver: `fpga/matched_v2/reuse/run_verified_independent_bram_init_s.sh`  
Receipt: `results/matched_v2/reuse/committed/verified_independent_update_bram_init_s.json`  
Table: [verified_independent_update_table_bram_init_s.md](verified_independent_update_table_bram_init_s.md)

Bound WP02 T16 parents @ **`0a5d430`**, target **B2Q**, seed **7**:

| family | P | FASM writes | Independent decode (trits / 16384) | Claim |
|--------|--:|------------:|-------------------------------------|--------|
| **init_s** | 8 | **512** | **0** mismatch | FASM-direct decode + pin perm (L-184); full receipt row **pass** |
| **init_s** | 64 | **512** | **0** mismatch | Same |
| **bram** | 8 | **144** | **0** (self-check + independent decode) | **pass** — fabric INIT decode + zip perm encode (L-185); **29.3** s incremental (**measured_wall-clock**) |
| **bram** | 64 | **144** | **0** (self-check + independent decode) | **pass** — dual `RAMB36` RW72 + **288** coeff sites (`bram_fasm_dual_rw72_v1`); **20.1** s incremental (**measured_wall-clock**) |

Verilator smoke: **simulated** **pass** on INIT-S and BRAM P8/P64 (32 vectors, cloud VM).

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