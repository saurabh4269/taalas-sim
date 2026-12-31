# EXT2 — Actual implementation reuse (feasibility)

**Package:** `cursor/fccm-matched-v2-ext2`  
**Last updated:** 2026-12-31 (patched-hardware scoreboard + netlist reroute timing, cloud VM)

## Functional verification (reviewer protocol)

Per reuse trial we now report `comparison.reviewer_verification` in `feasibility_report.json`:

| Check | What it proves | Label |
|--------|----------------|-------|
| **FASM placement** | Patch `routed.fasm` from T16 parent; non-INIT prjxray features identical to T16 full route | `measured_eda` |
| **FASM INIT content** | Patched FASM INIT/INITP tokens match **PR16 full-route** `routed.fasm` (not a JSON self-compare) | `measured_eda` |
| **WP01 checkpoint chain** | `pack_op_words(checkpoint donor)` digest == `cell_meta.word_digest` == `gen/weight_words.hex` | `measured_eda` |
| **Scoreboard (patched hardware)** | WP01 transaction scoreboard on words from **post-route** patched `routed.json` primitive read (`patched_hardware.py`: merges SLICE_LUTX LUT5/LUT6 splits for INIT-P/S) | `simulated` |
| **FASM mechanism** | T16 vs PR16 **full routes** at same seed: non-INIT FASM multiset symmetric difference count (`fasm_mechanism.py`) | `measured_eda` |
| **Patched timing** | INIT-patched `netlist.json` full re-place+route at parent `implementation_seed`; `patched_routed_fmax_mhz` from fresh `nextpnr.log` | `nextpnr_timed` |

**Blocked post-route sim:** `lutram` (distributed-RAM hierarchy) and `bram` (RAMB INIT read model) — scoreboard reports `simulate_blocked` with explicit reason; FASM + WP01 oracle still gate those families.

**Timing note:** Loading a finished `routed.json` with `--no-route` / `--report` crashes nextpnr (`std::out_of_range` on xc7a200tsbg484). Patched timing uses netlist INIT patch + reroute surrogate documented in `patched_timing.py`.

### Headline (P8 seed 7, T16 vs PR16 full routes)

| Family | Non-INIT FASM symdiff | Positional match | Parent/donor fmax (MHz) |
|--------|----------------------|------------------|-------------------------|
| init_p | 1042 | false | 167.11 / 167.11 |
| init_s | 1042 | false | 183.76 / 183.76 |
| lutram | 1042 | false | 140.21 / 140.21 |
| bram | 290 | false | 217.44 / 217.44 |

Equal reported fmax at seed 7 does **not** imply identical placement: non-INIT FASM differs (image changes netlist content before place). Patched INIT-P reroute timing at seed 7: **167.11 MHz** (Δ0 vs T16 parent).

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

Summary tables: `results/matched_v2/reuse/feasibility_reviewer_table_p8_v2.json`, `results/matched_v2/reuse/p8_patched_timing.json`.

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