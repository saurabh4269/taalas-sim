# WP03 bound runner extensions (FCCM cloud, branch `cursor/fccm-matched-v2-wp02-acceptance-logic-4250`)

Minimal deltas atop PR **#179** `run_bound_cell.sh` for the full LOGIC `matched_v2_accepted` matrix.

## Core / replication (`run_bound_cell.sh`)

| Env / arg | Values used |
|-----------|-------------|
| `IMAGE` | `T16`, `PR16` |
| `OUT_ROOT` | `results/matched_v2/core/logic/P{P}/s{seed}/{IMAGE}` or `results/matched_v2/replication/P16/logic/s{seed}/T16` |
| `ATTEMPT_ID` | `bound_{image}_{p}_s{seed}` (lower-case image) |
| `--source-sha` | WP02 `0a5d4304530de95c5bf3864ae9bb1c7e67f97eea` (unchanged) |

Publish: `scripts/publish_bound_core_receipt.py --kind core|wp08`.

## WP09 intervention

- Driver: `fpga/matched_v2/runner/run_bound_intervention_cell.sh` → `scripts/run_bound_intervention_wp09.py`
- Codes: `results/matched_v2/intervention_definition/t16_p8_op_rearranged_synthetic.codes`
- Pre-seeds `.matched_v2_gen/<attempt_id>/` under WP02 worktree; `MATCHED_SKIP_GENERATE=1`
- Publish: `--kind wp09_intervention` (flat under `intervention_runs/logic/T16_OP_logic_P8__seed7/`)
- Gate: treatment `op_stream_digest` must differ from control T16 P8 (`8350bedf…`); loaded `weight_words_P8_logic_bank{0,1}.hex` from rearranged pack

## Shared glue (pending upstream #179)

- `run_matched_cell.sh`: `MATCHED_SKIP_GENERATE`, WP02 `write_synth_ys` without `--repo-root`, Yosys `netlist.json` staging, CHIPDB **sbg484** after `openxc7.sh`
- `source_closure.py`: allow ephemeral `synth.v` / `netlist.json` in worktree cwd
- `publish_gate.py`: legal route with `--timing-allow-fail` non-zero exit
- `post_synth_gates.py`: WP09_intervention digest check uses `op_stream_digest` vs `word_digest`