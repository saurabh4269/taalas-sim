# Patched implementation simulation (Task A)

Receipt: `results/matched_v2/reuse/committed/patched_implementation_sim.json` (2027-01-01 cloud VM).

| family | P | netlist reconstruct | decode 16384 | exhaustive MAC/tags | stall / b2b / reset | neg flip | neg swap | neg unpatched | overall |
|---|---:|---|---|---|---|---|---|---|---|
| lutram | 8 | pass measured_eda | pass | **pass** simulated | **fail** simulated | pass | pass | pass | **fail** |
| lutram | 64 | pass measured_eda | pass | **pass** simulated | **fail** simulated | pass | **fail** (swap did not move decode) | pass | **fail** |

**Netlist:** independent B2Q FASM → parent `routed.json` (fasm2bels absent). **DUT:** Verilator `matched_cosim_top` + patched storage decode hex. **Golden:** B2Q `load_b2_q` OP transactions.

**Stall suite:** `run_stall_qualification` reports ordering/scoreboard mismatch under randomized reset/backpressure (violations list empty; `burst_mismatch_count` / pending stream). Exhaustive in-order walk **passes** at both widths. Treat stall row as **simulated fail** pending cosim driver review (not measured board).

**Vectors:** exhaustive = all legal OP transactions per width (2048 @ P8, 256 @ P64). Negative scoreboard controls use 512 transactions.