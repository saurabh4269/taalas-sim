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

## Content vs seed (corrected pre-acceptance, PR #150)

```bash
PYTHONPATH=. python3 -m eval.matched_v2.analysis.write_preaccept_bundle
```

Inputs: `results/matched_v2/device_replication/runs/wp02_preaccept/placement_metrics.json` (WP02 `a270789`, **known backpressure defect** — not acceptance RTL).

Main figure candidate: `paper/matched_v2/generated/preaccept_wp02_100t/figures/fig_content_vs_seed.pdf` (same-seed |Δfmax| vs cross-seed spread, per family; **Δfmax only**).

**Placement/routing identity:** resolved for **non-LOGIC** (PR **#141**, `fasm_adjudication.py`, `results/matched_v2/topology/fasm_adjudication_*_P16_s7.json`): BEL/PIP Jaccard **1.0** on 100T/200T; coefficient INIT/INITP only. LOGIC: BEL ~0.24, PIP ~0.06. Extend with shadow matrices after fixed-RTL rerun.

**Paper #115 writer register** (snapshot `20ce092`, no `main.tex` edit): `paper/matched_v2/generated/historical_linear_layout/paper_115_mixed_seed_retraction_register.md`.

## WP12 follow-on

Reusable modules: `content_vs_seed.decomposition_from_cells`, `historical_confound.historical_timing_confound_audit`, `placement_metrics.load_placement_metrics`. Rerun when fixed RTL receipts replace pre-acceptance runs. Do not pool historical and `matched_v2_corrected` receipts.