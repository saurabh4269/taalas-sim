# FCCM Track C: 8-page body vs anonymized artifact (PR #211)

Body limit: **8** pages (`\label{lastbodypage}`); references excluded. Built with `make -C paper/track_c clean && anon-pdf` after `track-c-pipeline`.

## In body (headline evidence)

| Kind | Item |
|------|------|
| Section | Related work (positioning prose) + Table~I family taxonomy |
| Figures | Fig. matched datapath; Fig. experimental contract / receipt attestation |
| Section | System model, harness, toolchain pins |
| Section | Prospective B2Q geometry reuse + Tables II–III (inventory, geometry) |
| Section | Prospective multi-image v2 primary + supplementary (Tables, frozen failure disclosure) |
| Section | Reuse boundary: DF_max definition, frame audit table, cost-stack figure |
| Section | EXT2 independent verify: evidence matrix, verified update, patched cosim, incremental benefit, legacy-vs-template; LUTRAM lane figure + Table~VI |
| Section | Cohort notes (WP02 prototype), reproducibility, threats, evidence audit, discussion, conclusion, acknowledgment |

## Artifact only (indexed in `fccm_deferred_artifact_index.md`)

| Content | Path / note |
|---------|-------------|
| Full related-work chapter | `paper/sections/fccm_related_work.tex` |
| Tournament / mapper WTL / population tables | `generated/table_tournament_*.tex` |
| T16/T32 full blind + LOO MAE tables | `generated/table_t16_*.tex`, `table_t32_blind_extrapolation.tex` |
| Crossover regime + reservation policy | `table_mapper_policy.tex`, `track_c_crossover_regime.png`, … |
| Mechanism / INIT mechanism long form | `sections/mechanism.tex`, `table_init_mechanism.tex` |
| Seed-variance figures, seed-10 replication | `table_seed_variance.tex`, PNG figures |
| Logic / func-equiv sensitivity | `logic_exclusion_and_equiv.tex` |
| Claim register, full audit narrative | `generated/track_c_claim_register_*`, `docs/matched_v2/audits/…` |
| EXT2 full 60-row grid (when available) | matched_v2 EXT2 receipts |
| Amendment chronology (five edits) | prospective seals JSON in export |