# Verified independent update

Target image **B2Q**; template bound_wp02_0a5d430 @ 0a5d4304530de95c5bf3864ae9bb1c7e67f97eea.

| family | P | seed | template_route | template_mapping | logical_oracle | physical_patch | independent_decode | negative_control | functional_sim | incremental_update_timing | full_rebuild_oracle_timing | overall |
|---|---:|---:|---|---|---|---|---|---|---|---|---|---|
| init_p | 8 | 7 | pass | pass | pass | **fail** | **fail** | **fail** | pass | info | — | **fail** |
| lutram | 8 | 7 | pass | pass | pass | pass | pass | pass | pass | info | — | pass |
| lutram | 64 | 7 | pass | pass | pass | pass | pass | pass | pass | info | — | pass |
