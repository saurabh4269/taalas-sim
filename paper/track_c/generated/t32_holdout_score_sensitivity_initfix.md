# T32 sealed holdout POST-HOC sensitivity (uniform INIT datapath gates)

> **Protocol deviation:** historical `evaluate_t32_frozen_holdout` ignores datapath; sensitivity enforces gate on corrected receipts.

## Historical (committed freeze)

- Scored rows: **59**
- Pooled LUT MAE: **1304.6373229267958**
- Pooled fmax MAE (MHz): **28.845027163722616**

## Sensitivity (corrected INIT gates)

- Scored rows: **59**
- Pooled LUT MAE: **1304.6373229267958** (95% clustered CI [1235.0201632992319, 1354.8812217594568])
- Pooled fmax MAE (MHz): **28.845027163722616** (95% clustered CI [21.96251810202242, 35.85253609523384])

## T32 holdout INIT audit

- INIT receipts (all sealed): **30**
- Stored `datapath_gate_ok=false`: **30**
- Corrected gate pass: **30**

- INIT rows in historical scored set: **29**; sensitivity scored set: **29**
