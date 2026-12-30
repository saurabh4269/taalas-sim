# PILOT7 P=8 BRAM vs LUTRAM paired replication (10 seeds)

Measured EDA, nextpnr_timed, OOC_100MHz.

| Seed | BRAM MHz | LUTRAM MHz | Δ (LUTRAM−BRAM) |
|-----:|---------:|-----------:|----------------:|
| 1 | 237.25 | 229.78 | -7.47 |
| 2 | 218.15 | 240.21 | +22.06 |
| 3 | 243.37 | 239.98 | -3.39 |
| 5 | 220.26 | 226.86 | +6.60 |
| 7 | 173.40 | 222.12 | +48.72 |
| 11 | 225.33 | 232.50 | +7.17 |
| 13 | 221.34 | 219.54 | -1.80 |
| 17 | 216.97 | 250.75 | +33.78 |
| 23 | 215.19 | 218.25 | +3.06 |
| 29 | 228.36 | 244.44 | +16.08 |

- Median BRAM: **220.80** MHz; median LUTRAM: **231.14** MHz.
- Median paired Δ (LUTRAM−BRAM): **+6.88** MHz (bootstrap 95% CI [-1.80, +24.93] MHz).
- Wilcoxon signed-rank (LUTRAM vs BRAM, two-sided): W+=45.0, p≈0.07446 (wilcoxon_signed_rank_normal_approx, n_nonzero=10).
- Seed wins: LUTRAM **7**, BRAM **3**, ties **0**.

**Median routed resources:**
- BRAM: LUTX=1101.0, FF=75.0, RAMB36eq=0.5
- LUTRAM: LUTX=1210.0, FF=75.0, dist_RAM_cells=24.0
