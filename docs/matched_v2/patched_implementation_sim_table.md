# Patched implementation simulation (Task A)

Receipt: `results/matched_v2/reuse/committed/patched_implementation_sim.json` (cloud VM; auto-rendered after sim).

**DUT mode:** `decoded_content_rtl_cosimulation` — Yosys `matched_weight_unit` RTL with storage loaded from **independent post-route primitive decode**, not placed-and-routed fabric. **fasm2bels** gate-level reconstruct attempted when installable; see receipt `fasm2bels_attempt` (conda TOS blocked on cloud VM at 2027-01-01).

| family | P | reconstruct + decode 16384 | exhaustive MAC/tags | stall / b2b / reset | stall calibration (3-way) | neg flip | neg swap | neg unpatched | overall |
|--------|--:|----------------------------|---------------------|-------------------|---------------------------|----------|----------|---------------|---------|
| lutram | 8 | pass measured_eda | pass simulated | pass simulated | pass (patched / RTL emit / T16) | pass | pass (16384 mm) | pass | **pass** |
| lutram | 64 | pass measured_eda | pass simulated | pass simulated | pass | pass | pass (16384 mm) | pass | **pass** |
| init_p | 8 | pass measured_eda (pin_perm) | pass simulated | pass simulated | pass | pass | pass (44 mm, literal swap) | pass | **pass** |
| init_p | 64 | pass measured_eda (pin_perm) | pass simulated | pass simulated | pass | pass | pass (44 mm) | pass | **pass** |

**Stall control (L-184):** `run_stall_qualification` failed on all three storage sources before pipelined scoreboard fix; after fix, patched decode, pure RTL emit, and unpatched parent T16 all pass with `burst_mismatch_count=0`.

**INIT-P patch path:** PR #197 / `init_p_prjxray_calib` per-LUT pin permutation + calibrated FASM merge (`run_init_p_boundary`).

**Vectors:** exhaustive = all legal B2Q OP transactions per width; negative scoreboard probes use 512 transactions where applicable.

**Not covered:** post-route interconnect delay, fasm2bels→unisim fabric MAC (verilog not produced on cloud), board/`nextpnr_timed` timing.

See `cosim_binary_sha256` in the JSON for per-storage-source Verilator binary digests. Regenerate with `python -m fpga.matched_v2.reuse.render_patched_implementation_sim` after receipt updates.
