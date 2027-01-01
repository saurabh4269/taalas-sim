# Incremental update benefit (Task C)

Compares **full B2Q rebuild** (synth + place + route + FASM) against **independent verified incremental update** on bound WP02 T16 parents @ `0a5d430`, target image **B2Q**, seed **7**, openXC7 pin `68a64b2`, device **xc7a200tsbg484**.

**Drivers:** `fpga/matched_v2/reuse/run_incremental_benefit_measure.py`, `run_verified_independent_update.py` (split timers)  
**Receipt:** `results/matched_v2/reuse/committed/incremental_benefit_measure.json`  
**Table:** [incremental_benefit_table.md](incremental_benefit_table.md)

## LUTRAM (3 repetitions each, cloud VM 2027-01-01)

| P | Template creation (measured_wall-clock) | Incremental total mean (s) | encode | patch | decode | verify | Full rebuild mean (measured_eda) | Peak RSS mean (KiB) | Break-even updates (derived) |
|--:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 8 | route **75.164** + map **0.74** = **75.904** | **0.511** | 0.226 | 0.229 | 0.052 | 0.003 | **73.333** | **2269014** | **2** |
| 64 | route **290.394** + map **4.63** = **295.025** | **2.655** | 0.806 | 1.628 | 0.219 | 0.002 | **261.333** | **2411681** | **2** |

Break-even uses `ceil(template_total_wall_s / (full_rebuild_mean_s − incremental_total_mean_s))` with **no** extrapolated multi-update savings claims.

## Timer fix (verified receipt)

Earlier `incremental_update_timing.wall_s` values (**11.734** P8, **10.754** P64 in the first receipt) included negative-control re-encode/decode and other work outside encode/patch/decode/verify. After the fix, a single verification run reports **0.611** s (P8) and **2.583** s (P64) **measured_wall-clock** totals aligned with the benefit harness means above.

BRAM / INIT-S: **not measured** on this branch at Task C time (pipelines not on base).