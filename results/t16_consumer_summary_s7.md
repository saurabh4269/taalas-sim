T16 E06 calibration cohort (`t16_consumer_v1`, seed 7, digest `858d7fd5bbef9627…`). RTL: **live** `weight_unit_p` OOC probe top (`p_storage_*_P*`), not storage-only. Timing: **measured_eda** nextpnr-timed. Stream checks: **simulated** (`eval/test_t16_consumer.py`).

| P | Family | fmax (MHz) | MAC/s | SLICE_LUTX | Δ vs T16 clean | Δ vs T2 depth | CP (nextpnr) | route |
|---:|---|---:|---:|---:|---:|---:|---|---|
| 8 | init_p | 140.41 | 1.123e+09 | 4062 | 0 | 2563 | mixed | ok |
| 8 | init_s | 166.53 | 1.332e+09 | 2575 | 0 | 1268 | mixed | ok |
| 8 | logic_inferred | — | — | — | — | — | unverified | fail |
| 8 | dist | 155.06 | 1.240e+09 | 2055 | 0 | 845 | mixed | ok |
| 8 | bram | 227.48 | 1.820e+09 | 1114 | 0 | 13 | compute (Q→D) | ok |
| 8 | free | 239.06 | 1.912e+09 | 1136 | 0 | 14 | compute (Q→D) | ok |
| 32 | init_p | 122.99 | 3.936e+09 | 7024 | 0 | 2445 | mixed | ok |
| 32 | init_s | 128.88 | 4.124e+09 | 5621 | 0 | 1298 | mixed | ok |
| 32 | logic_inferred | — | — | — | — | — | unverified | fail |
| 32 | dist | 174.67 | 5.589e+09 | 4813 | 0 | 827 | compute (Q→D) | ok |
| 32 | bram | 185.84 | 5.947e+09 | 3920 | 0 | 19 | compute (Q→D) | ok |
| 32 | free | 168.63 | 5.396e+09 | 3942 | 0 | 20 | mixed | ok |
| 64 | init_p | 147.56 | 9.444e+09 | 11085 | 0 | 2578 | mixed | ok |
| 64 | init_s | 152.18 | 9.740e+09 | 9542 | 0 | 1035 | mixed | ok |
| 64 | logic_inferred | 122.47 | 7.838e+09 | 10256 | 0 | 1749 | mixed | ok |
| 64 | dist | 116.20 | 7.437e+09 | 8469 | 0 | 654 | compute (Q→D) | ok |
| 64 | bram | 116.10 | 7.430e+09 | 7656 | 0 | 14 | mixed | ok |
| 64 | free | 129.80 | 8.307e+09 | 7678 | 0 | 15 | mixed | ok |
