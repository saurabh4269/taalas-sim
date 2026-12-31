# Analyst B — historical linear-layout deliverable (WP12 prep)

**Owner:** Analyst B (geometry / integrated analysis)  
**Deadline:** 1 Jan 2026 18:00 IST  
**Series:** `linear_layout_historical` — row-major packed coefficients in the historical emitter; **not** the declared S0 output-parallel schedule (Operation Geometry orchestration §1).

## Regenerate

```bash
PYTHONPATH=. python3 -m eval.matched_v2.analysis.bundle
# or via Track C pipeline:
make track-c-pipeline
```

## Outputs

| Artifact | Path |
|---|---|
| Analysis JSON | `paper/matched_v2/generated/historical_linear_layout/geometry_seed_analysis.json` |
| Population reconciliation | `paper/matched_v2/generated/historical_linear_layout/population_reconciliation.json` |
| Main figure (IEEE column PDF) | `paper/matched_v2/generated/historical_linear_layout/figures/fig_geometry_vs_seed.pdf` |
| TeX macros | `paper/matched_v2/generated/historical_linear_layout/macros_geometry_seed.tex` |
| Mirror (legacy Track C) | `paper/track_c/generated/` (same filenames) |

## Tests

```bash
PYTHONPATH=. python3 eval/test_matched_v2_historical_analysis.py
PYTHONPATH=. python3 eval/test_geometry_seed_analysis.py
```

## WP12 follow-on

Reusable modules under `eval/matched_v2/analysis/` (`loaders.load_manifest`, `metrics.delta_coefficient_change`, `metrics.delta_seed_change`) will ingest `results/matched_v2/**` when the corrected series lands. Do not pool historical and `matched_v2_corrected` receipts.