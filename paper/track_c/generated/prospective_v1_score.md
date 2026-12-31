# Track C prospective_v1 phase-2 score

- observed=measured_eda nextpnr-timed; predicted=frozen production seal
- Receipt source: `/agent/repos/taalas-sim/sealed/prospective_v1`
- Bundle `prospective_bundle_sha256`: `ecb0b0c2a186140239bbf895648177d86b97c4c1c95d2a1f9d5d634dfffe3744`
- Anchor commit prefix: `3d6c1c3`
- Cohort receipts: **88** (expected grid **75**)
- Primary MAE rows (timing_met, routed): **45**
- Exclusions (reported, not dropped silently): **43**
- Timing misses: **0**
- Route failures: **0**

## Pooled MAE (primary)

- LUT `slice_lutx` MAE: **434.6492160075181** (95% bootstrap CI [355.04941937716376, 516.1696813073221])
- Routed fmax MAE (MHz): **23.464859824437482** (95% bootstrap CI [19.271674643475084, 27.903110155219036])

## Per-family MAE

| Family | n | LUT MAE | fmax MAE |
|--------|---:|--------:|---------:|
| bram | 15 | 730.4257948533564 | 28.23148920776999 |
| dist | 15 | 236.30344860613587 | 19.69916313296508 |
| logic_inferred | 15 | 337.2184045630622 | 22.463927132577382 |

## Winner agreement (predicted vs measured $DF_{\max}$ oracle)

- Pooled agreement: **1.0** over **15** workloads

| Predicted winner family | n | agree | rate |
|-------------------------|--:|------:|-----:|
| bram | 15 | 15 | 1.0 |

## Mapper calibrated bounded regret

- Mean bounded loss: **0.0** (95% bootstrap CI [0.0, 0.0])
- Median bounded loss: **0.0**

## Exclusion reasons

- `datapath_gate_failed`: **30**
- `free_diagnostic_excluded`: **13**

