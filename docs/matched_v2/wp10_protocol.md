# WP10 — Prospective geometry-reuse holdout (agent E)

**Last updated:** 2027-01-01 (UTC)

## Two-series policy

| Series | Architecture | Protocol | Predictions | Target EDA |
|---|---|---|---|---|
| `geometry_reuse_v1` | Historical `t16_clean_v1` / pre–matched_v2 | `preregistered/geometry_reuse_v1_protocol_historical.json` | `preregistered/geometry_reuse_v1_predictions_historical.json` | Halted unless `GEOMETRY_REUSE_HISTORICAL_EDA=1` |
| `geometry_reuse_corrected_v1` | Corrected matched_v2 aligned closure (WP02 **`0a5d430`**) | `results/matched_v2/prospective/seals/geometry_reuse_corrected_v1_protocol.json` | Draft skeleton `geometry_reuse_corrected_v1_predictions_draft.json`; frozen `geometry_reuse_corrected_v1_predictions.json` after T16 core receipts | Only after predictions seal + orchestrator release |

Numerical predictions from the historical architecture **must not** be transferred to the corrected series.

## Release sequence (binding)

1. **By 1 Jan 06:00 IST** — Commit immutable **protocol** (hypotheses, B2Q eligibility, grid P8/P64 × five families × seeds 7/13/29, baselines, exclusions, corrected-reference rule, analysis script hash). **No numerical predictions** in this commit.
2a. **Before source receipts land** — Commit **predictions draft** (`geometry_reuse_corrected_v1_predictions_draft.json` + `draft_skeleton_sha256`) pinning WP02 acceptance **`0a5d4304530de95c5bf3864ae9bb1c7e67f97eea`**, B2Q holdout bytes, and **30** keyed rows with expected `results/matched_v2/core/<family>/P<P>/s<seed>/T16/` paths (**no `predicted` triplets**).

2b. **After corrected T16 reference receipts exist** — One-step finalize: `make geometry-reuse-corrected-predictions` writes frozen predictions seal (exact packed metrics from WP02-pinned receipts only; seed-7 fallback for non-LOGIC documented per row).
3. **Only then** — Dispatch corrected B2Q implementation jobs into `results/matched_v2/prospective/runs/`.

## Holdout image

- Projection: `b2_q` (128×128, N=16 384)
- `logical_trits_sha256`: `076787d4b1a79186c0b05a748e3e1829c1edbda2bf90c075bb03dc8dbf3eb3d2`
- Unused in prior `results/` / `sealed/` p_storage outcomes at protocol freeze

## Commands

```bash
# Stage 1 protocol (corrected)
PYTHONPATH=. python3 eval/matched_v2/prospective/score_geometry_reuse_corrected.py --write-protocol

# Stage 2a draft (skeleton only; B2Q still unobserved)
make geometry-reuse-corrected-predictions-draft

# Stage 2b freeze (after 30/30 WP02-pinned T16 core receipts)
make geometry-reuse-corrected-predictions

# Scoring (after target receipts)
PYTHONPATH=. python3 eval/matched_v2/prospective/score_geometry_reuse_corrected.py
```

## Scoring deadline

Corrected prospective scoring target: **3 Jan 18:00 IST** (per orchestration WP10).

Functional equivalence of families remains a separate qualification track; this holdout tests **implementation-cost transfer** on packed LUTX/FFX/BRAM (nextpnr-timed / post-synth labels on timing fields).