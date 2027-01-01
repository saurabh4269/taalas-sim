# Bound WP02 root-cause grid (`measured_eda`)

Acceptance SHA `0a5d4304530d…`; chipdb prefix `3de06982745b44f6`. Parents: bound WP02 T16 @ acceptance SHA (`bound_wp02_0a5d430`); label **`measured_eda`**. Full grid (P8/P64 × seeds 7/13/29 × five families) may be **`grid_in_progress`** in JSON while `run_bound_grid_batch.sh` runs on the cloud VM.

| P | seed | family | target | BEL J | PIP J | noninit symdiff | trit mm /16384 | synth match | status |
|---:|---:|---|---|---:|---:|---:|---:|---|---|
| 8 | 7 | bram | B2Q | 1.0 | 1.0 | 0 | 0 | True | ok |
| 8 | 7 | bram | REARRANGED_SYNTHETIC | 1.0 | 1.0 | 0 | 0 | True | ok |
| 8 | 7 | lutram | B2Q | 1.0 | 1.0 | 0 | 0 | True | ok |
| 8 | 7 | lutram | REARRANGED_SYNTHETIC | 1.0 | 1.0 | 0 | 0 | True | ok |
| 8 | 7 | init_p | B2Q | 1.0 | 1.0 | 0 | 0 | False | failure_receipt |
| 8 | 7 | init_p | REARRANGED_SYNTHETIC | 1.0 | 1.0 | 0 | 0 | False | failure_receipt |

## Bitstream frame audit (P8 seed 7, B2Q)

`fasm2frames` on parent vs coefficient-patched FASM (`committed/frame_audit_P8_s7_summary.json`).

| family | differing frame lines | FASM changed keys | non-coeff routing keys | all INIT/BRAM-coeff only |
|---|---:|---:|---:|---|
| bram | 128 | 136 | 0 | yes |
| lutram | 36 | 512 | 0 | yes |
| init_p | 68 | 512 | 0 | yes |
