# Track C prospective_v1 POST-HOC sensitivity (corrected INIT datapath flags)

> **Protocol deviation (disclosed):** Same frozen predictions and primary exclusion rules as phase-2 scoring, but `datapath_gate_ok` is replaced by census-corrected flags from `results/datapath_reeval_v1.json` (ADR-118). **Not** the preregistered primary endpoint.

- observed=measured_eda nextpnr-timed (corrected datapath_gate_ok census); predicted=frozen production seal
- Receipt source: `/agent/repos/taalas-sim/sealed/prospective_v1`
- Bundle `prospective_bundle_sha256`: `ecb0b0c2a186140239bbf895648177d86b97c4c1c95d2a1f9d5d634dfffe3744`
- Anchor commit prefix: `3d6c1c3`
- Cohort receipts: **88** (expected grid **75**)
- Primary MAE rows (timing_met, routed): **75**
- Exclusions (reported, not dropped silently): **13**
- Timing misses: **0**
- Route failures: **0**

## Pooled MAE (primary)

- LUT `slice_lutx` MAE: **451.6858576852742** (95% clustered bootstrap CI [401.4959784935178, 507.8302854871113]; clusters **15** workloads)
- Routed fmax MAE (MHz): **25.142974196234608** (95% clustered bootstrap CI [21.0707087313411, 28.99638196872133])

## Per-family MAE

| Family | n | LUT MAE | fmax MAE |
|--------|---:|--------:|---------:|
| bram | 15 | 730.4257948533564 | 28.23148920776999 |
| dist | 15 | 236.30344860613587 | 19.69916313296508 |
| init_p | 15 | 809.8651263622519 | 32.93779178035506 |
| init_s | 15 | 144.61651404156447 | 22.382499727505532 |
| logic_inferred | 15 | 337.2184045630622 | 22.463927132577382 |

## Winner agreement (predicted vs measured $DF_{\max}$ oracle)

- Pooled agreement: **15** / **15** (**1.0**; grid **15** cells = **5** widths × **3** seeds, up to **5** families per workload)

| Predicted winner family | n | agree | rate |
|-------------------------|--:|------:|-----:|
| bram | 15 | 15 | 1.0 |

## Mapper calibrated bounded regret

- Mean bounded loss: **0.0** (95% bootstrap CI [0.0, 0.0])
- Median bounded loss: **0.0**

## Exclusion reasons

- `free_diagnostic_excluded`: **13**
