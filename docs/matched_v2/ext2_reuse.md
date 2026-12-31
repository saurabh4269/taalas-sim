# EXT2 — Actual implementation reuse (feasibility)

**Package:** `cursor/fccm-matched-v2-ext2`  
**Last updated:** 2026-12-31 (reviewer verification pass, cloud VM)

## Functional verification (reviewer protocol)

Per reuse trial we now report `comparison.reviewer_verification` in `feasibility_report.json`:

| Check | What it proves | Label |
|--------|----------------|-------|
| **FASM placement** | Patch `routed.fasm` from T16 parent; non-INIT prjxray features identical to T16 full route | `measured_eda` |
| **FASM INIT content** | Patched FASM INIT/INITP tokens match **PR16 full-route** `routed.fasm` (not a JSON self-compare) | `measured_eda` |
| **WP01 checkpoint chain** | `pack_op_words(checkpoint donor)` digest == `cell_meta.word_digest` == `gen/weight_words.hex` | `measured_eda` |
| **Scoreboard** | `eval.matched_v2.oracle` OP transaction stream on checkpoint words (`simulated` primitive read) | `simulated` |
| **Patched decode** | Optional `decode_words.py` from patched `routed.json` vs hex (ABC netlist leaf order often `derived`/fail) | `derived` |

Timing: **patch inherits parent route**; `nextpnr_timed` `routed_fmax_mhz` from parent `nextpnr.log` (no `--read` retime API in openXC7 build). Donor full-route fmax from donor log for seed lottery comparison.

## Commands

```bash
export PATH=/home/ubuntu/taalas-ws/yosys-nix/bin:$PATH
python3 -m unittest fpga.matched_v2.reuse.test_ext2_reuse -v
python3 -m eval.matched_v2.oracle.test_wp01_oracle
python3 -m fpga.matched_v2.reuse.run_feasibility --report-only
python3 -m fpga.matched_v2.reuse.run_matrix --core-only --run-eda --p 8 --seeds 1,7,42
python3 -m fpga.matched_v2.reuse.run_matrix --large-case --run-eda   # P64 BRAM anchor
```

WP03 runner: `fda3e11` worktree, `xc7a200tsbg484.bin` CHIPDB.

## Measured cohort (T16 ↔ PR16, P8 seed 7)

Summary table: `results/matched_v2/reuse/feasibility_reviewer_table_p8.json`.

| Family | Reviewer OK | Saved vs PR16 full (s) | Parent / donor Fmax (MHz) |
|--------|-------------|-------------------------|----------------------------|
| BRAM | yes | ~37 | 217.44 / 217.44 |
| LUTRAM | yes | ~46 | see report |
| INIT-P | yes | ~46 | 167.11 / 167.11 |
| INIT-S | yes | ~40 | see report |
| LOGIC | n/a (unsupported) | — | — |

Scale matrix (P8/16/32/64, both directions, seeds 1/7/42): incremental `results/matched_v2/reuse/feasibility_matrix.jsonl` via `run_matrix.py --core-only`. Ext1 exploration images blocked until `eval.matched_v2.populations` + generator image IDs land on this branch.

## Handoff

Orchestrator updates repo-wide status/history. **Do not merge** until orchestrator accepts.