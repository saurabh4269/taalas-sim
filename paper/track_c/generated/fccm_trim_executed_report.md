# FCCM 8-page body trim executed (PR #178)

**Measured (local `make -C paper/track_c anon` + `make lint-paper`, 2027-01-01):**

| Metric | Value | Limit |
|--------|------:|------:|
| Total PDF pages | 3 | — |
| Body pages (`\label{lastbodypage}`) | **3** | **8** |
| Body overflow | 0 | 0 |

CI gate: `paper.yml` job `track-c-anon` (`TRACK_C_ENFORCE_BODY_PAGES=1`).

## New section outline (`main.tex`)

1. Abstract (B2Q + EXT2 headlines; secondary cohort one-liner; artifact pointer)
2. Introduction (two headline contributions; supporting evidence → cohort summary)
3. Methods (`sec:methods`: families, packing/checkpoint `0a5d430`, ridge + mapper)
4. Results
   - `sec:b2q-geometry-reuse` + Table `tab:b2q-geometry-reuse`
   - `sec:ext2-weight-swap` (EXT2 placeholder; 60-row grid pending)
   - `sec:cohort-summary` + tournament + blind MAE tables
5. Threats to validity (itemize)
6. Evidence audit retractions (short withdrawal list)
7. Conclusion
8. Acknowledgment (`lastbodypage` label before bibliography)

Deferred manifest: `generated/fccm_deferred_artifact_index.md`.

## Removed / relegated from body (not restated if retracted)

- Standalone Background, Related work, Calibration status, mechanism/crossover/reservation figures
- Mapper census table, tournament populations / scenarios / WTL / physical-clamp tables
- T16/T32 full blind tables, blind compare/by-seed, logic/func-equiv section
- Seed-variance figures/tables, seed10 replication, prospective PR16 rollup table
- Long evidence-audit prose (artifact + 5-line withdrawal list in body)

## Headline contributions (lead)

1. Prospective B2Q packed-triplet reuse (200T + 100T exploratory)
2. In-place EXT2 weight-swap (`0a5d430` production; WP02 prototype as limitation); **PLACEHOLDER** for full grid