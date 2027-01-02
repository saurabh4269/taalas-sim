# Track C claim register (post Codex audit 2027-01-01)

Audit: [`docs/matched_v2/audits/codex_audit_receipts_20270101.md`](../../docs/matched_v2/audits/codex_audit_receipts_20270101.md). PR **#177**.

Historical PILOT7/T2/T16/PR16/T32 **clean_v1** receipts cited in the paper are labeled **historical linear-layout microbenchmarks** unless a footnote states otherwise (linear packed coefficients; OP MAC schedule equivalence not established).

## Surviving claims

| ID | Claim | Receipt | Label |
|---|---|---|---|
| `t2_blind_mae_selected` | T2 width holdout projected MAE (selected v2): 324.9 SLICE_LUTX, 13.53 MHz fmax (n=30, seeds 7/13/29). | `paper/track_c/generated/table_blind_holdout_mae_compare.tex` | projected |
| `loo_t2_to_t16` | T2-cal → T16-holdout LOO: fmax MAE 39.42 MHz, LUTX MAE 1315.9 (honest extrapolation). | `paper/track_c/generated/loo_image_size_cv.json` | projected on measured_eda |
| `loo_t16_to_t2` | T16-cal → T2-cal LOO: fmax MAE 24.42 MHz, LUTX MAE 893.9. | `paper/track_c/generated/loo_image_size_cv.json` | projected on measured_eda |
| `t32_blind_mae_59` | T32 blind MAE on 59 scored routed timing_met rows: LUTX MAE 1305, fmax MAE 28.8 MHz vs ce734aa freeze. | `paper/track_c/generated/table_t32_blind_extrapolation.tex` | measured_eda observations / projected freeze |
| `t32_cohort_accounting` | T32 sealed cohort: 90 implementation attempts, 75 routed, 74 timing_met, 15 LOGIC datapath_pruned, 1 timing_miss, 15 FREE diagnostic, 59 scored. | `sealed/t32_clean_v1/seed7/p_storage_P16_logic_inferred_s7_t32_clean_v1.json (example pruned); sealed manifests` | measured_eda |
| `tournament_12_groups` | Tournament uses 12 blind workload groups (9 fit-disjoint PRIMARY + 3 retrospective T16 cal widths); scenario-dependent evaluable-oracle denominators (e.g. 2 PRIMARY at 225 MHz / 0% BRAM preconsume). | `paper/track_c/generated/table_tournament_populations.tex` | measured_eda holdout + modeled scenarios |
| `tournament_100mhz_tie` | At 100 MHz / 0% modeled BRAM preconsume, mapper_calibrated ties always_bram (median bounded loss 0) over 12 workload groups in Table tournament-summary. | `paper/track_c/generated/table_tournament_summary.tex` | measured_eda |
| `t2_dfmax_census_seed7` | Descriptive DF_max minima on T2 seed-7 clean_v1: BRAM at every P (no crossover on this cohort). | `paper/track_c/generated/table_mapper_policy.tex` | measured_eda nextpnr-timed |
| `t16_holdout_fmax_seed7` | T16 holdout_size seed-7 routed fmax table (INIT-S vs BRAM at P=64 on that receipt grid). | `paper/track_c/generated/table_t16_routed_fmax.tex` | measured_eda nextpnr-timed (historical linear-layout microbenchmarks) |
| `pilot7_seed_variance` | PILOT7 fmax spread across seeds 7/13/29 at P∈{8,16,32} with stable packed resource columns. | `paper/track_c/generated/table_seed_variance.tex` | measured_eda nextpnr-timed (historical linear-layout) |
| `model_bpc_anchor` | S0 character model held-out BPC 1.57312 (95% CI [1.556,1.590]). | `results/model_accuracy_s0.json` | measured_software |
| `pr16_primary_mae` | PR16 prospective primary MAE 434.65 LUTX / 23.46 MHz on 45 scored rows (88 receipt attempts). | `paper/track_c/generated/prospective_v1_score.md` | measured_eda / frozen preregistered |
| `logic_exclusion_t32` | T32 LOGIC monolithic arms datapath_pruned (15/90); not scored in T32 blind MAE denominator. | `results/t32_logic_banked_v1_cohort_report.json` | measured_eda |
| `o01_t16_logic_diagnosis` | T16 LOGIC O-01 diagnosed as pre-L-95 RAM inference; committed t16_clean_v1 uses readmemh logic style. | `results/logic_synth_diagnosis.json` | measured_eda / simulated diagnosis |

## Withdrawn claims (do not restate in manuscript)

- **matched_mac_functional_ranking** (P0 §1): Linear vs OP packing breaks MAC operand schedule; exact-path functional 0/15 at P8/P32/P64.
- **only_weight_realization_varies** (P0 §1): Retract; label rows historical linear-layout microbenchmarks.
- **logic_rearranged_intervention** (P0 §3): Both runs loaded original T16 ROM banks; treatments ineffective.
- **vivado_six_comparisons** (P0 §4): 18 P16 arms reported 3 LUT / 9 FF empty designs; withdraw six comparisons and 10/10 validation.
- **ext2_patched_verified_reuse** (P0 §5): Zero donor INIT sites written; scoreboard oracle self-check.
- **t32_90_90_nextpnr** (P1 §8): 90 attempts, 75 routed, 74 met, 59 scored.
- **t16_never_in_production_fit** (P1 §8): Production 64-row pool includes 15 T16 cal-width rows.
- **func_equiv_coverage_yes** (P2 §11): Coverage inventory only; exact-path failures dominate.
- **pnr_identical_rerun** (P1 §7 / §9): Withdrawn sentence; no repeated identical-seed P&R pair evidenced.
- **t16_p16_bram_10_10_generalization** (P1 §7): 10/10 at P16 is descriptive; INIT-S only 5/10 wins at P64; source guards differ.
