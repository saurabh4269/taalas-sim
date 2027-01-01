# Patched implementation simulation (Task A)

Receipt: `results/matched_v2/reuse/committed/patched_implementation_sim.json` (auto-rendered).

**DUT mode:** `decoded_content_rtl_cosimulation` — simulated Verilator cosim; numbers labeled simulated / measured_eda / measured_wall-clock in JSON.

| family | P | decode 16384 | exhaustive MAC (all lanes) | stall suite | stall cal (3-way) | neg flip DUT | neg swap | neg unpatched DUT | overall |
|--------|--:|----------------|------------------------------|-------------||-------------------|--------------|----------|---------------------|---------|
| init_p | 8 | pass 0 measured_eda | pass simulated P=? resets=0 | pass simulated | **fail** (fail/fail/pass) | pass | pass | pass | **pass** |
| init_p | 64 | pass 0 measured_eda | pass simulated P=? resets=0 | pass simulated | **fail** (fail/fail/pass) | pass | pass | pass | **pass** |
| lutram | 8 | pass 0 measured_eda | pass simulated P=? resets=0 | pass simulated | **fail** (pass/pass/pass) | pass | pass | pass | **pass** |
| lutram | 64 | pass 0 measured_eda | pass simulated P=? resets=0 | pass simulated | **fail** (pass/pass/pass) | pass | pass | pass | **pass** |

See `cosim_binary_sha256` in the JSON for per-storage-source Verilator binary digests.
