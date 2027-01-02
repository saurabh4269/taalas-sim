# Incremental update benefit (Task C)

Compares **full B2Q rebuild** (synth + place + route + FASM) against **independent verified incremental update** on bound WP02 T16 parents @ `0a5d430`, target image **B2Q**, seed **7**, openXC7 pin `68a64b2`, device **xc7a200tsbg484**.

**Drivers:** `fpga/matched_v2/reuse/run_incremental_benefit_measure.py`, `run_verified_independent_update.py` (split timers)  
**Receipt:** `results/matched_v2/reuse/committed/incremental_benefit_measure.json`  
**Table:** [incremental_benefit_table.md](incremental_benefit_table.md)

## LUTRAM (3 repetitions each, cloud VM 2027-01-01, **measured_eda** re-run)

Campaign: `run_codex_rescore_eda_campaign.py` after L-199 PYTHONPATH fix; parent routes rebootstrap; equal arms; fractional `/usr/bin/time` seconds.

| P | Template map (measured_wall-clock) | Incremental total mean (s) | encode | patch | decode | verify | Full rebuild mean (measured_eda) | Peak RSS rebuild (GiB) | Break-even cold / existing (derived) |
|--:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 8 | **3.267** (route **0** — parent already qualified) | **0.535** | 0.189 | 0.296 | 0.045 | 0.004 | **51.543** | **2.164** | **1** / **1** |
| 64 | **14.853** | **2.65** | 0.62 | 1.835 | 0.19 | 0.004 | **221.097** | **2.3** | **1** / **1** |

Break-even uses dual scenarios in schema **v2** (`cold_template_charged` vs `existing_template`); **no** extrapolated multi-update savings claims. `trit_mismatch_last` **0** on all incremental reps.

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

Task C re-score (**`incremental_benefit_measure.json`**, schema **v2**): LUTRAM P8/P64 only; bitstream **excluded** both arms; peak RSS GiB uses **KiB / 1048576**; dual break-even (**cold** vs **existing-template**). Receipt **`recorded_at_utc` `2027-01-01T18:13:18Z`** from cloud VM campaign (**measured_eda** / **measured_wall-clock** labels in JSON).