# Verified independent update (BRAM + INIT-S)

Target image **B2Q**; template bound_wp02_0a5d430 @ 0a5d4304530de95c5bf3864ae9bb1c7e67f97eea.

Receipt: `results/matched_v2/reuse/committed/verified_independent_update_bram_init_s.json` (2027-01-01; **init_s** rows committed; **bram** decode still open — see L-183/L-184).

| family | P | seed | template_route | template_mapping | logical_oracle | physical_patch | independent_decode | negative_control | negative_control_swapped_site | functional_sim | incremental_update_timing | overall |
|---|---:|---:|---|---|---|---|---|---|---|---|---|---|
| init_s | 8 | 7 | pass | pass | pass | pass | **pass** (0/16384) | pass | pass | pass | ~17 s | **pass** |
| init_s | 64 | 7 | pass | pass | pass | pass | **pass** (0/16384) | pass | pass | pass | ~21 s | **pass** |
| bram | 8 | 7 | — | — | — | — | **fail** (FASM self-check **3913**/16384; prior **687** partly scoring) | — | — | — | — | **fail** |
| bram | 64 | 7 | — | — | — | — | **fail** (perm calibration **INITP_04**) | — | — | — | — | **fail** |