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

## BRAM verified-update timings (not Task C #199)

Separate **`run_verified_independent_update`** harness intervals; **do not** compare to Task C LUTRAM rows above.

| family | P | Receipt file | `incremental_update_timing` (s) | FASM writes (negative control) | Scope label |
|---|---:|---|---:|---:|---|
| bram | 8 | `verified_independent_update.json` | **29.413** | **136** (full harness; **144** coeff sites in template map) | **full verified-update harness** (includes BRAM FASM self-check path; not split encode/patch/decode/verify) |
| bram | 64 | `verified_independent_update_bram_init_s.json` | **18.710** | **144** | **full harness** (subset rerun receipt) |
| bram | 64 | `verified_independent_update.json` | **20.118** | **144** | **full harness** (combined 8-family receipt) |

Write-count **136** vs **144** on P8: negative-control `nonzero_fasm_writes` counts sparse INIT features touched on flip, not `n_coeff_sites` (**144** RAMB coefficient sites). All times **measured_wall-clock**.

Task C re-score (**`incremental_benefit_measure.json`**, schema **v2**): LUTRAM P8/P64 only; bitstream **excluded** both arms; peak RSS GiB uses **KiB / 1048576** (P8 rebuild mean **2.164** GiB, P64 **2.300** GiB); dual break-even (**cold** template amortization vs **existing-template** marginal).