# Patched implementation simulation (Task A)

Receipt: `results/matched_v2/reuse/committed/patched_implementation_sim.json` (auto-rendered).

**DUT mode:** `decoded_content_rtl_cosimulation` — simulated Verilator cosim; numbers labeled simulated / measured_eda / measured_wall-clock in JSON.

| family | P | decode 16384 | exhaustive MAC (all lanes) | stall suite | stall cal (3-way) | neg flip DUT | neg swap | neg unpatched DUT | overall |
|--------|--:|----------------|------------------------------|-------------||-------------------|--------------|----------|---------------------|---------|
| init_p | 8 | pass 0 measured_eda | pass simulated P=8 mac_mm=0 resets=43 | pass simulated | pass (pass/pass/pass) | pass simulated mac_mm=1 sb_mm=1 | pass simulated mac_mm=12 sb_mm=2 | pass simulated mac_mm=2246 sb_mm=512 | **pass** |
| init_p | 64 | pass 0 measured_eda | pass simulated P=64 mac_mm=0 resets=5 | pass simulated | pass (pass/pass/pass) | pass simulated mac_mm=1 sb_mm=1 | pass simulated mac_mm=68 sb_mm=2 | pass simulated mac_mm=8890 sb_mm=256 | **pass** |
| lutram | 8 | pass 0 measured_eda | pass simulated P=8 mac_mm=0 resets=43 | pass simulated | pass (pass/pass/pass) | pass simulated mac_mm=1 sb_mm=1 | pass simulated mac_mm=6648 sb_mm=1663 | pass simulated mac_mm=2246 sb_mm=512 | **pass** |
| lutram | 64 | pass 0 measured_eda | pass simulated P=64 mac_mm=0 resets=5 | pass simulated | pass (pass/pass/pass) | pass simulated mac_mm=1 sb_mm=1 | pass simulated mac_mm=3206 sb_mm=104 | pass simulated mac_mm=8890 sb_mm=256 | **pass** |

See `cosim_binary_sha256` in the JSON for per-storage-source Verilator binary digests.
