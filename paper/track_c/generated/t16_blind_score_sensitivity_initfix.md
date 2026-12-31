# T16 blind POST-HOC sensitivity (uniform INIT datapath gates)

> **Protocol deviation:** historical blind scoring ignores `datapath_gate_ok`; sensitivity applies prospective-style gates on **corrected** census flags.

## Historical (unchanged rule)

- Scored rows: **43**
- Pooled LUT MAE: **974.8798806853068**
- Pooled fmax MAE (MHz): **32.10707004353316**

## Sensitivity (corrected INIT gates)

- Scored rows: **43**
- Pooled LUT MAE: **974.8798806853068** (95% clustered CI [725.4663276343024, 1156.5448351802386])
- Pooled fmax MAE (MHz): **32.10707004353316** (95% clustered CI [22.98157408862392, 40.491623548612274])

## T16 calibration-fit INIT audit (multi_image pool)

- INIT rows in cal-width fit pool: **6**
- Stored `datapath_gate_ok=false`: **6**
- Corrected gate pass: **6**

