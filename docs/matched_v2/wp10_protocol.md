# WP10 — Prospective geometry-reuse holdout (agent E)

**Last updated:** 2026-12-31 (UTC)

## Two-series policy

| Series | Architecture | Protocol | Predictions | Target EDA |
|---|---|---|---|---|
| `geometry_reuse_v1` | Historical `t16_clean_v1` / pre–matched_v2 | `preregistered/geometry_reuse_v1_protocol_historical.json` | `preregistered/geometry_reuse_v1_predictions_historical.json` | Halted unless `GEOMETRY_REUSE_HISTORICAL_EDA=1` |
| `geometry_reuse_corrected_v1` | Corrected matched_v2 aligned closure | `results/matched_v2/prospective/seals/geometry_reuse_corrected_v1_protocol.json` | `geometry_reuse_corrected_v1_predictions.json` (after corrected-source receipts) | Only after predictions seal + orchestrator release |

Numerical predictions from the historical architecture **must not** be transferred to the corrected series.

## Release sequence (binding)

1. **By 1 Jan 06:00 IST** — Commit immutable **protocol** (hypotheses, B2Q eligibility, grid P8/P64 × five families × seeds 7/13/29, baselines, exclusions, corrected-reference rule, analysis script hash). **No numerical predictions** in this commit.
2. **After corrected T16 reference receipts exist** — Commit **predictions seal** with exact packed-resource values copied only from corrected-source observations (and documented seed-7 fallback for non-LOGIC when a seed row is missing).
3. **Only then** — Dispatch corrected B2Q implementation jobs into `results/matched_v2/prospective/runs/`.

## Holdout image

- Projection: `b2_q` (128×128, N=16 384)
- `logical_trits_sha256`: `076787d4b1a79186c0b05a748e3e1829c1edbda2bf90c075bb03dc8dbf3eb3d2`
- Unused in prior `results/` / `sealed/` p_storage outcomes at protocol freeze

## Commands

```bash
# Stage 1 protocol (corrected)
PYTHONPATH=. python3 eval/matched_v2/prospective/score_geometry_reuse_corrected.py --write-protocol

# Stage 2 predictions (when results/matched_v2/core/.../T16 receipts exist)
PYTHONPATH=. python3 eval/matched_v2/prospective/build_predictions_seal.py

# Scoring (after target receipts)
PYTHONPATH=. python3 eval/matched_v2/prospective/score_geometry_reuse_corrected.py
```

## Scoring deadline

Corrected prospective scoring target: **3 Jan 18:00 IST** (per orchestration WP10).

Functional equivalence of families remains a separate qualification track; this holdout tests **implementation-cost transfer** on packed LUTX/FFX/BRAM (nextpnr-timed / post-synth labels on timing fields).