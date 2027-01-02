# Incremental update benefit (Task C)

Recorded **2027-01-01T18:13:18Z**; device `xc7a200tsbg484`; target **B2Q**; template bound_wp02_0a5d430 @ 0a5d4304530de95c5bf3864ae9bb1c7e67f97eea.

Bitstream production: **excluded** for both arms (derived).

| family | P | template (s) | incr.\ outer mean (s) | incr.\ phase sum (s) | encode | patch | decode | verify | full rebuild mean (s) | peak RSS rebuild (GiB) | peak RSS incremental (GiB) | break-even cold | break-even existing | decode pass |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| lutram | 8 | 3.267 | 0.572 | 0.535 | 0.189 | 0.296 | 0.045 | 0.004 | 51.543 | 2.164 | 0.105 | 1 | 1 | yes |
| lutram | 64 | 14.853 | 2.872 | 2.65 | 0.62 | 1.835 | 0.19 | 0.004 | 221.097 | 2.3 | 0.324 | 1 | 1 | yes |

Peak RSS GiB = KiB / 1048576. **Paper headline** uses **incr. outer** (`outer_wall` in `incremental_benefit_measure.json`), not phase sums. Break-even columns are **derived**; manuscript does not claim cold break-even **1** (Codex re-score 3). Receipt bytes pinned at **`9384cae1`**.
