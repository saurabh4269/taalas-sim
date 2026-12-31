| Cohort | P | Family | n | Min | Median | Max | IQR | σ |
|--------|---|--------|---|-----|--------|-----|-----|---|
| pilot7_clean_v1 | 8 | BRAM | 10 | 173.40 | 220.80 | 243.37 | 14.06 | 17.75 |
| pilot7_clean_v1 | 16 | LOGIC | 10 | 183.05 | 194.05 | 220.46 | 18.81 | 11.36 |
| t2_clean_v1 | 16 | BRAM | 10 | 188.36 | 205.06 | 212.00 | 13.40 | 7.51 |
| pilot7_clean_v1 | 32 | INIT-S | 10 | 163.51 | 174.26 | 193.69 | 17.03 | 9.19 |
| t2_clean_v1 | 32 | BRAM | 10 | 160.98 | 167.26 | 185.70 | 18.57 | 8.99 |

**Winner stability (fraction of seeds, measured_eda nextpnr-timed):**

- `pilot7_clean_v1` P=8 (3 seeds with all five families): BRAM 33%, LUTRAM 67%
- `pilot7_clean_v1` P=16 (3 seeds with all five families): BRAM 33%, INIT-S 33%, LOGIC 33%
- `pilot7_clean_v1` P=32 (3 seeds with all five families): INIT-P 33%, INIT-S 33%, LOGIC 33%
- `t2_clean_v1` P=16 (3 baseline seeds 7/13/29): BRAM 67%, INIT-S 33%
- `t2_clean_v1` P=32 (3 baseline seeds 7/13/29): INIT-P 33%, INIT-S 67%
