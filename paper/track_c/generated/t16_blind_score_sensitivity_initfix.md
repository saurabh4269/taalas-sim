# T16 blind POST-HOC sensitivity (uniform INIT datapath gates)

> **Protocol deviation:** historical blind scoring ignores `datapath_gate_ok`; sensitivity applies prospective-style gates on **corrected** census flags.

## Historical (unchanged rule)

- Scored rows: **61**
- Pooled LUT MAE: **872.5720141952607**
- Pooled fmax MAE (MHz): **26.184610939913792**

## Sensitivity (corrected INIT gates)

- Scored rows: **61**
- Pooled LUT MAE: **872.5720141952607** (95% clustered CI [682.0220575796432, 1028.5900596800457])
- Pooled fmax MAE (MHz): **26.184610939913792** (95% clustered CI [18.441231059946116, 33.68543883615845])

## T16 calibration-fit INIT audit (multi_image pool)

- INIT rows in cal-width fit pool: **6**
- Stored `datapath_gate_ok=false`: **6**
- Corrected gate pass: **6**

