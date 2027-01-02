# Patched implementation simulation (Task A)

Receipt: `results/matched_v2/reuse/committed/patched_implementation_sim.json` (auto-rendered).

**DUT mode:** `decoded_content_rtl_cosimulation` — simulated Verilator cosim; numbers labeled simulated / measured_eda / measured_wall-clock in JSON.

| family | P | decode 16384 | exhaustive MAC (all lanes) | stall suite | stall cal (3-way) | neg flip DUT | neg swap | neg unpatched DUT | overall |
|--------|--:|----------------|------------------------------|-------------||-------------------|--------------|----------|---------------------|---------|
| bram | 8 | pass 0 measured_eda | pass simulated P=8 mac_mm=0 resets=43 | pass simulated | pass (pass/pass/pass) | pass simulated corr_tri=1 mac_mm=0 sb_mm=1 | pass simulated corr_tri=2 eda=not_applicable mac_mm=0 sb_mm=2 | pass simulated corr_tri=512 mac_mm=0 sb_mm=512 | **pass** |
| bram | 64 | pass 0 measured_eda | pass simulated P=64 mac_mm=0 resets=5 | pass simulated | pass (pass/pass/pass) | pass simulated corr_tri=1 mac_mm=0 sb_mm=1 | pass simulated corr_tri=2 eda=not_applicable mac_mm=0 sb_mm=2 | pass simulated corr_tri=256 mac_mm=0 sb_mm=256 | **pass** |
| init_p | 8 | pass 0 measured_eda | pass simulated P=8 mac_mm=0 resets=43 | pass simulated | pass (pass/pass/pass) | pass simulated corr_tri=1 mac_mm=0 sb_mm=1 | pass simulated corr_tri=36 eda=pass mac_mm=0 sb_mm=2 | pass simulated corr_tri=512 mac_mm=0 sb_mm=512 | **pass** |
| init_p | 64 | pass 0 measured_eda | pass simulated P=64 mac_mm=0 resets=5 | pass simulated | pass (pass/pass/pass) | pass simulated corr_tri=1 mac_mm=0 sb_mm=1 | pass simulated corr_tri=40 eda=pass mac_mm=0 sb_mm=2 | pass simulated corr_tri=256 mac_mm=0 sb_mm=256 | **pass** |
| init_s | 8 | pass 0 measured_eda | pass simulated P=8 mac_mm=0 resets=43 | pass simulated | pass (pass/pass/pass) | pass simulated corr_tri=1 mac_mm=0 sb_mm=1 | pass simulated corr_tri=2 eda=not_applicable mac_mm=0 sb_mm=2 | pass simulated corr_tri=512 mac_mm=0 sb_mm=512 | **pass** |
| init_s | 64 | pass 0 measured_eda | pass simulated P=64 mac_mm=0 resets=5 | pass simulated | pass (pass/pass/pass) | pass simulated corr_tri=1 mac_mm=0 sb_mm=1 | pass simulated corr_tri=2 eda=not_applicable mac_mm=0 sb_mm=2 | pass simulated corr_tri=256 mac_mm=0 sb_mm=256 | **pass** |
| lutram | 8 | pass 0 measured_eda | pass simulated P=8 mac_mm=0 resets=43 | pass simulated | pass (pass/pass/pass) | pass simulated corr_tri=1 mac_mm=0 sb_mm=1 | pass simulated corr_tri=58 eda=pass mac_mm=0 sb_mm=2 | pass simulated corr_tri=512 mac_mm=0 sb_mm=512 | **pass** |
| lutram | 64 | pass 0 measured_eda | pass simulated P=64 mac_mm=0 resets=5 | pass simulated | pass (pass/pass/pass) | pass simulated corr_tri=1 mac_mm=0 sb_mm=1 | pass simulated corr_tri=46 eda=pass mac_mm=0 sb_mm=2 | pass simulated corr_tri=256 mac_mm=0 sb_mm=256 | **pass** |

See `cosim_binary_sha256` in the JSON for per-storage-source Verilator binary digests.
