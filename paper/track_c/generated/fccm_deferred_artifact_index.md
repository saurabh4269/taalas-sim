# Deferred from FCCM 8-page body (anon export supplemental)

PR **#211** body is **8/8** (`fccm_page_budget_report.md`). Headline tables/figures for
prospective v2, EXT2 verify, incremental benefit, and patched cosim stay in-body; see index below.

Trim executed on PR **#178** per `fccm_trim_plan.md`. Re-score 4 temporarily dropped
experimental-contract, cost-stack, and LUTRAM lane map + Table~VI; **#211** restored them.

| Former in-body content | Artifact path |
|------------------------|---------------|
| Related work (full) | `paper/sections/fccm_related_work.tex`, `related_work_additions.tex` |
| Evidence audit narrative | `docs/matched_v2/audits/codex_audit_receipts_20270101.md` |
| Claim register | `generated/track_c_claim_register_20270101.{md,json}` |
| Tournament populations / scenarios / WTL / physical clamp | `generated/table_tournament_{populations,scenarios,summary,wtl_bram,physical_clamp}.tex` |
| DF_max mapper census table + crossover/reservation figures | `generated/table_mapper_policy.tex`, `table_reservation_policy.tex`, figures `track_c_crossover_regime.png` |
| T16 full fmax + LOO MAE tables | `generated/table_t16_{routed_fmax,blind_extrapolation}.tex` |
| T32 blind table (full) | `generated/table_t32_blind_extrapolation.tex` |
| Blind v2 compare + by-seed | `generated/table_blind_holdout_mae_{compare,by_seed}.tex` |
| Logic / func-equiv sensitivity | `../sections/logic_exclusion_and_equiv.tex`, generated tables |
| Mechanism / INIT mechanism tables | `sections/mechanism.tex`, `table_init_mechanism.tex`, … |
| Seed-variance figures/tables + seed10 | `table_seed_variance.tex`, `table_seed10_replication.tex`, PNG figures |
| Calibration status | `generated/table_calibration_status.tex` |
| Prospective PR16 primary MAE rollup | `generated/prospective_v1_score.{json,md}` |
| EXT2 full 60-row grid (pending) | matched_v2 EXT2 receipts (owner insert) |