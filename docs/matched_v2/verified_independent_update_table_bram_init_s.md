# Verified independent update

Target image **B2Q**; template bound_wp02_0a5d430 @ 0a5d4304530de95c5bf3864ae9bb1c7e67f97eea.

| family | P | seed | template_route | template_mapping | logical_oracle | physical_patch | independent_decode | negative_control | negative_control_swapped_site | functional_sim | incremental_update_timing | full_rebuild_oracle_timing | overall |
|---|---:|---:|---|---|---|---|---|---|---|---|---|---|---|
| bram | 8 | 7 | pass | pass | pass | pass | **fail** | pass | pass | **fail** | info | — | **fail** |
| bram | 64 | 7 | pass | pass | pass | pass | **fail** | pass | pass | **fail** | info | — | **fail** |
| init_s | 8 | 7 | pass | pass | pass | **fail** | **fail** | **fail** | **fail** | **fail** | info | — | **fail** |
| init_s | 64 | 7 | pass | pass | pass | **fail** | **fail** | **fail** | **fail** | **fail** | info | — | **fail** |
