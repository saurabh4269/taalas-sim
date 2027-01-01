# Incremental update benefit (Task C)

Recorded **2027-01-01T12:47:55Z**; device `xc7a200tsbg484`; target **B2Q**; template bound_wp02_0a5d430 @ 0a5d4304530de95c5bf3864ae9bb1c7e67f97eea.

| family | P | template (s) | incremental mean (s) | encode | patch | decode | verify | full rebuild mean (s) | peak RSS mean (KiB) | break-even updates | decode pass |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| lutram | 8 | 75.904 | 0.511 | 0.226 | 0.229 | 0.052 | 0.003 | 73.333 | 2269014 | 2 | yes |
| lutram | 64 | 295.025 | 2.655 | 0.806 | 1.628 | 0.219 | 0.002 | 261.333 | 2411681 | 2 | yes |

All wall times labeled **measured_wall-clock** or **measured_eda** in the JSON receipt.
