# EXT2 — Actual implementation reuse (feasibility)

**Package:** `cursor/fccm-matched-v2-ext2`  
**Last updated:** 2026-01-01 (WP02 acceptance `0a5d430…` + carry-over verifier)

## Functional verification (reviewer protocol)

Per reuse trial we now report `comparison.reviewer_verification` in `feasibility_report.json`:

| Check | What it proves | Label |
|--------|----------------|-------|
| **FASM placement** | Patch `routed.fasm` from T16 parent; non-INIT prjxray features identical to T16 full route | `measured_eda` |
| **FASM INIT content** | Patched FASM INIT/INITP tokens match **PR16 full-route** `routed.fasm` (not a JSON self-compare) | `measured_eda` |
| **WP01 checkpoint chain** | `pack_op_words(checkpoint donor)` digest == `cell_meta.word_digest` == `gen/weight_words.hex` | `measured_eda` |
| **Scoreboard (patched hardware)** | WP01 scoreboard on **patched post-route** JSON for all four INIT-eligible families: INIT-P/S LUT merge; **lutram** RAM256X1S ADDR-slice INIT; **bram** donor RAMB36 INIT digest + `gen/weight_words`. Batch: `run_wp03_p8_scoreboard.py` → `reviewer_wp03_p8_scoreboard.json` | `simulated` |
| **FASM mechanism** | T16 vs PR16 at same seed: BEL/PIP Jaccard + **WP11 non-INIT feature-key** symdiff (`eval/matched_v2/topology/fasm_adjudication.py` via `fasm_mechanism.py`) | `measured_eda` |
| **Patched timing** | INIT-patched `netlist.json` full re-place+route at parent `implementation_seed`; `patched_routed_fmax_mhz` from fresh `nextpnr.log` | `nextpnr_timed` |

**WP02 acceptance:** git **`0a5d4304530de95c5bf3864ae9bb1c7e67f97eea`** (PR **#147**). Record: `results/matched_v2/qualification/wp02_acceptance_record.json`. **Carry-over:** `5ac4cf6` single-slot routes relabel **`matched_v2_accepted`** only when `wp02_carryover.py` shows byte-identical `synthesis_manifest` `generated[]` vs regeneration at **`0a5d430`**; else rerun at acceptance SHA.

**P64 core matrix:** `fpga/matched_v2/reuse/run_p64_core_matrix.py` — families `bram,lutram,init_p,init_s` × seeds **7/13/29** × **P64** T16↔PR16; pin `WP03_SOURCE_SHA` (route RTL) + `WP02_ACCEPTANCE_SHA` for closure check. Dry-run: `--dry-run` uses **`1266d14…`**. In-flight **`single_slot_candidate`** @ **`5ac4cf6…`**. JSONL: `results/matched_v2/reuse/p64_core_matrix.jsonl`. Labels: `measured_eda` / `nextpnr_timed` / `simulated`.

**Timing note:** Loading a finished `routed.json` with `--no-route` / `--report` crashes nextpnr (`std::out_of_range` on xc7a200tsbg484). Patched timing uses netlist INIT patch + reroute surrogate documented in `patched_timing.py`.

### Mechanism (P8 seed 7, T16 vs PR16 full routes, xc7a200t)

| Family | BEL Jaccard | PIP Jaccard | Non-INIT key symdiff | Coeff-only FASM diffs | Parent/donor fmax (MHz) |
|--------|-------------|-------------|----------------------|-------------------------|-------------------------|
| init_p | 1.0 | 1.0 | **0** | yes (LUT INIT) | 167.11 / 167.11 |
| init_s | 1.0 | 1.0 | **0** | yes | 183.76 / 183.76 |
| lutram | 1.0 | 1.0 | **0** | yes | 140.21 / 140.21 |
| bram | 1.0 | 1.0 | **0** | yes (RAMB INIT/INITP) | 217.44 / 217.44 |

**Interpretation (Agent D adjudication, PR #141):** at a fixed placement seed, non-LOGIC storage families are **placement-equivalent** to re-running the donor image: only coefficient INIT/INITP values change. Early EXT2 token-strip counts (**1042** / **290**) were **inflated** (missed nextpnr lines like `CLUT.INIT[63:0] = …`). Reuse engineering value is **wall time saved** (patch vs full PR16 route) and **preserving the parent seed’s timing lottery**, not a different place/route graph.

P64 large-case (BRAM, seed **1**, xc7a200t): `compare_pair` **ok** — BEL/PIP Jaccard **1.0**, non-INIT symdiff **0**, patched INIT reroute fmax **152.79 MHz** (Δ0 vs T16/PR16 parents). Patch wall **~61 s** vs PR16 full route **~197 s** (**~136 s** saved). Artifact: `results/matched_v2/reuse/p64_bram_large_case.json`.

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