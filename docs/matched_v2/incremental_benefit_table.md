# Incremental update benefit (Task C)

Recorded **2027-01-02T03:37:57Z**; device `xc7a200tsbg484`; target **B2Q**; template bound_wp02_0a5d430 @ 0a5d4304530de95c5bf3864ae9bb1c7e67f97eea.

Bitstream production: **excluded** for both arms (derived).

| family | P | cold route+map (s) | incremental outer mean (s) | encode | patch | decode | verify | full rebuild outer mean (s) | peak RSS rebuild (GiB) | peak RSS incremental (GiB) | break-even cold | break-even existing | both endpoints pass |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| lutram | 8 | 48.184 | 0.683 | 0.218 | 0.349 | 0.053 | 0.005 | 49.336 | 2.164 | 0.105 | 1 | 1 | yes |
| bram | 8 | 41.971 | 5.841 | 2.851 | 0.193 | 2.759 | 0.004 | 40.655 | 2.144 | 0.105 | 2 | 1 | yes |
| init_s | 8 | 48.199 | 0.362 | 0.0 | 0.162 | 0.143 | 0.005 | 51.425 | 2.144 | 0.105 | 1 | 1 | yes |
| init_p | 8 | 54.956 | 0.691 | 0.113 | 0.401 | 0.106 | 0.004 | 51.063 | 2.151 | 0.18 | 2 | 1 | yes |
| lutram | 64 | 237.912 | 3.134 | 0.662 | 2.008 | 0.2 | 0.004 | 221.39 | 2.3 | 0.329 | 2 | 1 | yes |
| bram | 64 | 225.162 | 4.368 | 0.658 | 1.62 | 1.857 | 0.004 | 221.556 | 2.296 | 0.329 | 2 | 1 | yes |
| init_s | 64 | 208.461 | 1.535 | 0.0 | 0.996 | 0.289 | 0.004 | 205.442 | 2.285 | 0.329 | 2 | 1 | yes |
| init_p | 64 | 206.513 | 2.576 | 0.443 | 1.678 | 0.226 | 0.004 | 206.295 | 2.296 | 0.329 | 2 | 1 | yes |

Peak RSS GiB = KiB / 1048576. **Paper headline** uses **outer** timers (`matched_v2_incremental_benefit_v3`, **ADR-155**): **5** fresh-process reps; cold template route+map measured separately; break-even **derived** from outer means. v2 receipt (**`9384cae1`**, 3 reps) superseded for timing claims.