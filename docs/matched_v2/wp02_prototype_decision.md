# WP02 prototype decision evidence (2 Jan pull-forward)

**Frozen acceptance RTL (unchanged):** `0a5d4304530de95c5bf3864ae9bb1c7e67f97eea`  
**Prototype RTL:** `bfaa8c9fd979547c6488d31fec908bd5f2688f19` (`cursor/wp02-fatal-tag-illegal-read-222f`)  
**Runner closure:** WP03 bound runner (PR [#179](https://github.com/saurabh4269/taalas-sim/pull/179)) with `--prototype-rtl` pin overrides for `validate_bound_core_receipt` (`wp02_acceptance_sha` → prototype SHA; `matched_weight_unit` digest `694e3a25…`).  
**Results root:** `results/matched_v2/prototype_decision/` (separate from frozen family-PR seals).

## (1) Bound T16 core campaign — measured_eda / nextpnr_timed

| Cohort | Cells | Receipt gate |
|--------|------:|--------------|
| Baseline @ `0a5d430` | 30 (5×P8/P64×seeds 7/13/29) | Stock `validate_bound_core_receipt` |
| Prototype @ `bfaa8c9` | 30 | Same validator with prototype SHA + unit digest |

**Outcome:** **30/30** prototype cells exited 0 with **empty** `validate_issues` (bound core receipts published under `prototype_decision/bound_cells/`). Baseline metrics harvested from on-disk receipts (`baseline_cells/`), not re-written family-PR JSON (sparse bound publish in PR **#167** / **#171**–**#173** refs).

Driver: `eval/matched_v2/qualification/wp02_prototype_decision.py` + `run_prototype_decision_campaign.sh`.

## (2) Resource / fmax deltas vs frozen baseline runner

Labels: **LUTX/FFX/RAMB** from `resources.routed_physical_bels` (`measured_eda`); **fmax** from `resources.routed_fmax_mhz` (`nextpnr_timed`). Deltas = prototype − baseline.

| family | P | ΔLUTX (mean) | ΔFFX | Δfmax MHz (mean / min) |
|--------|--:|-------------:|-----:|----------------------:|
| bram | 8 | +24 | +2 | −31.5 / −37.5 |
| bram | 64 | +21 | +2 | −27.4 / −30.8 |
| init_p | 8 | +24 | +2 | −14.9 / −28.4 |
| init_p | 64 | +21 | +2 | −24.7 / −39.8 |
| init_s | 8 | +24 | +2 | −5.2 / −14.4 |
| init_s | 64 | +21 | +2 | −34.4 / −36.9 |
| logic | 8 | +24 | +2 | +9.5 / +2.9 |
| logic | 64 | +21 | +2 | −33.4 / −40.8 |
| lutram | 8 | +24 | +2 | +2.4 / −12.8 |
| lutram | 64 | +21 | +2 | −18.9 / −25.6 |

**Pooled (30 cells):** ΔLUTX **+22.5** (range **+21…+24**); ΔFFX **+2**; Δfmax **−17.9 MHz** mean (range **−40.8…+18.3**). Logic P8 is the only cohort with positive mean fmax delta; BRAM/INIT-P/INIT-S/LOGIC P64 show **25–41 MHz** regressions vs the acceptance-bound cells on this VM.

Machine-readable: `results/matched_v2/prototype_decision/prototype_vs_frozen_delta.json`.

## (3) Simulated functional + formal

| Harness | RTL | Result |
|---------|-----|--------|
| Icarus audit (`fpga/matched_v2/formal/run_audit_formal.sh`) | Prototype `matched_weight_unit.sv` | **PASS** — fatal corner tag `BEEF` → `rsp_error_code=2`; illegal RAM read probe → OOB code **1**, legal beat clean |
| `fpga/matched_v2/sim/test_full_matrix.py` (40 configs + continuous stress) | Prototype unit on branch checkout (`bfaa8c9`) | **20/20 T16** green in `wp02_sim_matrix_summary.json` (`WP02_MATRIX_SHA=bfaa8c9…`, Verilator `-I<cell_dir>`); **PR16 20/40 not run** on this pull-forward |
| `continuous_req_stress` spot-check (T16 P8 lutram) | Worktree @ `bfaa8c9` | **0** errors / **128** drained (`wp02_stress_lutram_p8_sample.json`) |

## Recommendation (2 Jan)

1. **Do not re-seal acceptance at `bfaa8c9` on the 2 Jan path without an explicit owner go.** The prototype meets the **bound receipt** closure and fixes the audited fatal/illegal-read corners in sim, but costs **~+22 LUT6-equiv SLICE_LUTX** and **~18 MHz** mean routed fmax vs the frozen `0a5d430` bound cohort on xc7a200t (nextpnr-timed, this cloud VM). Several families at P64 exceed **−30 MHz**.
2. **Keep `0a5d430` as the FCCM acceptance DUT**; treat prototype as **WP02.1 evidence branch** (owner sign-off still needs PR16 matrix half if the full **40/40** gate is required; T16 half is green).
3. **If the paper must claim the audit fixes before silicon:** land documentation + formal hooks on `main` without changing the frozen generator/unit seal, or add a **second seal** (`bfaa8c9`) with a clearly labeled alternate timing table — not an in-place overwrite of LOGIC/INIT/LUTRAM/BRAM family pins.
4. **Prospective / sealed references:** WP10 B2Q and `validate_bound_resolved_sources` pin acceptance at **`0a5d430`** (ADR-124). Adopting prototype RTL on `main` without an explicit re-seal does **not** retroactively invalidate committed seals; it **must not** silently replace that pin in prospective runners (`--prototype-rtl` / `WP02_PIN_SHA` remain campaign-only overrides).