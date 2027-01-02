# Incremental update benefit (Task C)

Compares **full B2Q rebuild** (synth + place + route + verified decoded-trit endpoint) against **independent verified incremental update** on bound WP02 T16 parents @ `0a5d430`, target image **B2Q**, seed **7**, openXC7 pin `68a64b2`, device **xc7a200tsbg484**.

**Drivers:** `fpga/matched_v2/reuse/run_incremental_benefit_measure.py`, `benefit_measure_worker.py` (fresh subprocess per rep)  
**Receipt:** `results/matched_v2/reuse/committed/incremental_benefit_measure.json`  
**Table:** [incremental_benefit_table.md](incremental_benefit_table.md)

## Methodology (schema **v3**, ADR-154)

- **Fresh Python process** per incremental rep and per full-rebuild rep; shared logical oracle serialized once to `shared_inputs.json` (not double-counted inside a single arm’s outer timer).
- **Outer wall-clock** (`measured_wall-clock` / `measured_eda`) covers encode + patch + decode + verify for incremental, and WP03 rebuild + verified endpoint for full rebuild.
- **Cold template** measured in a separate process: full T16 synth+place+route + template map (`bootstrap_parent=true`, nonzero `template_route_wall_s`).
- **Peak RSS** on incremental: process-lifetime `ru_maxrss` per subprocess; rebuild peaks similarly labeled **`measured_eda`**.
- **Break-even** derived from **outer** mean rebuild minus **outer** mean incremental (cold charges one template; existing-template scenario omits it).
- Bitstream production **excluded** both arms.

## All families (5 repetitions, cloud VM 2027-01-02, **measured_eda**)

Campaign: `run_benefit_fair_measure.sh` → `run_incremental_benefit_measure.py --families lutram,bram,init_s,init_p --ps 8,64 --seed 7 --reps 5`. Wall **6:32:05**, driver peak RSS **2412268** KiB (`logs/benefit_fair_measure.time` on agent VM, not in git).

See [incremental_benefit_table.md](incremental_benefit_table.md) for cold route+map, incremental **outer** means, phase splits, rebuild **outer** means, peak RSS, dual break-even, and **both endpoints pass** (= **0/16384** on every rep).

Highlight (LUTRAM, outer means): P8 incremental **0.683** s vs rebuild **49.336** s; P64 **3.134** s vs **221.39** s. v2 receipt (LUTRAM-only, phase-sum / oracle-outside-timer) is **superseded** for timing claims (L-230).

## BRAM verified-update timings (Task B harness, not Task C outer means)

Separate **`run_verified_independent_update`** harness intervals; **do not** compare to Task C **outer** rows above.

| family | P | Receipt file | `incremental_update_timing` (s) | FASM writes (negative control) | Scope label |
|---|---:|---|---:|---:|---|
| bram | 8 | `verified_independent_update.json` | **29.413** | **136** (full harness; **144** coeff sites in template map) | **full verified-update harness** (includes BRAM FASM self-check path; not split encode/patch/decode/verify) |
| bram | 64 | `verified_independent_update_bram_init_s.json` | **18.710** | **144** | **full harness** (subset rerun receipt) |
| bram | 64 | `verified_independent_update.json` | **20.118** | **144** | **full harness** (combined 8-family receipt) |

Write-count **136** vs **144** on P8: negative-control `nonzero_fasm_writes` counts sparse INIT features touched on flip, not `n_coeff_sites` (**144** RAMB coefficient sites). All times **measured_wall-clock**.

Task C v3 includes **bram** at P8/P64 with the same outer-timer + decoded-trit endpoint contract as LUTRAM (BRAM uses FASM calibration encode path in `incremental_update_core`).