T16 consumer integration (`t16_consumer_v1`, seed 7, digest `858d7fd5bbef9627…`). Timing: **measured_eda** nextpnr-timed. Simulation: **simulated** bit-exact stream checks.

| P | Family | fmax (MHz) | MAC/s | SLICE_LUTX | Δ vs T2 | CP owner | route |
|---:|---|---:|---:|---:|---:|---|---|
| 8 | init_p | 140.41 | 1.123e+09 | 4062 | 2563 | wrapper | ok |
| 8 | init_s | 166.53 | 1.332e+09 | 2575 | 1268 | wrapper | ok |
| 8 | logic_inferred | — | — | — | — | unverified | fail |
| 8 | dist | 155.06 | 1.240e+09 | 2055 | 845 | wrapper | ok |
| 8 | bram | 227.48 | 1.820e+09 | 1114 | 13 | wrapper | ok |
| 8 | free | 239.06 | 1.912e+09 | 1136 | 14 | wrapper | ok |
| 32 | init_p | 122.99 | 3.936e+09 | 7024 | 2445 | wrapper | ok |
| 32 | init_s | 128.88 | 4.124e+09 | 5621 | 1298 | wrapper | ok |
| 32 | logic_inferred | — | — | — | — | unverified | fail |
| 32 | dist | 174.67 | 5.589e+09 | 4813 | 827 | wrapper | ok |
| 32 | bram | 185.84 | 5.947e+09 | 3920 | 19 | wrapper | ok |
| 32 | free | 168.63 | 5.396e+09 | 3942 | 20 | wrapper | ok |
| 64 | init_p | 147.56 | 9.444e+09 | 11085 | 2578 | wrapper | ok |
| 64 | init_s | 152.18 | 9.740e+09 | 9542 | 1035 | wrapper | ok |
| 64 | logic_inferred | 122.47 | 7.838e+09 | 10256 | 1749 | wrapper | ok |
| 64 | dist | 116.20 | 7.437e+09 | 8469 | 654 | wrapper | ok |
| 64 | bram | 116.10 | 7.430e+09 | 7656 | 14 | wrapper | ok |
| 64 | free | 129.80 | 8.307e+09 | 7678 | 15 | wrapper | ok |
