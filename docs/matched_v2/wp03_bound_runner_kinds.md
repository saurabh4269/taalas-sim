# WP03 bound runner: image / series kinds

`fpga/matched_v2/runner/run_bound_cell.sh` pins synthesis to WP02 acceptance `0a5d430…` and attaches `resolved_sources` before publish (`validate_bound_core_receipt`).

| Env | Default | Meaning |
|---|---|---|
| `IMAGE` | `T16` | `T16` or `PR16` (`S0_IMAGE_ID` / receipt image) |
| `FAMILY` | (required) | Storage family (`init_s` for INIT-S worker) |
| `P` / `SEED` | — | Read parallelism and nextpnr placement seed |
| `SERIES` | `matched_v2_core` | `matched_v2_core`, `matched_v2_replication`, or `matched_v2_intervention` |
| `SCHEDULED_CODES_FILE` | — | WP09 frozen `.codes` (intervention only) |
| `INTERVENTION_VARIANT` | — | e.g. `rearranged_synthetic` |

Campaign publish for `matched_v2_accepted` uses `eval/matched_v2/matched_v2_accepted/run_bound_accepted_cell.py` (bound attempt → campaign tree, unbound → `provisional_unbound/`).