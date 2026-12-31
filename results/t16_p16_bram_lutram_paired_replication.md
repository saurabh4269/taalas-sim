# T16 P=16 paired BRAM vs LUTRAM (ten seeds)

**Label:** measured_eda, **fmax:** nextpnr_timed, **n=10** paired seeds.

| Seed | BRAM MHz | LUTRAM MHz | Δ (BRAM−LUTRAM) |
|------|---------:|-----------:|----------------:|
| 1 | 191.90 | 182.95 | +8.95 |
| 2 | 208.90 | 179.05 | +29.85 |
| 3 | 209.69 | 156.76 | +52.93 |
| 5 | 198.81 | 166.22 | +32.59 |
| 7 | 198.29 | 192.72 | +5.57 |
| 11 | 210.26 | 162.31 | +47.95 |
| 13 | 206.87 | 184.91 | +21.96 |
| 17 | 219.30 | 171.44 | +47.86 |
| 23 | 201.49 | 184.33 | +17.16 |
| 29 | 224.11 | 187.16 | +36.95 |

Median BRAM $f_{\max}$: **207.885** MHz; median LUTRAM: **181.0** MHz (measured_eda, nextpnr-timed).
Median Δ (BRAM−LUTRAM): **31.22 MHz** (bootstrap 95% CI [15.46, 47.86] MHz).
Wilcoxon signed-rank (two-sided): W=55.0, p=0.001953 (wilcoxon_signed_rank_exact).

