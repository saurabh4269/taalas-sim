# INIT-P shadow matrix (pre-acceptance)

**Label:** `pre-acceptance shadow`  
**Branch:** `cursor/fccm-matched-v2-shadow-init_p`  
**Base:** `e0d34505ea9853bd16bb12bd456c32ce278e00d8`

Shadow receipts count toward the final matrix only if post-acceptance implementation closure is **byte-identical** to the pinned record below; otherwise cells are rerun at gate G1.

## Implementation closure (pinned)

| Field | Value |
|---|---|
| RTL commit | `a2707890601b85bfd9ed3d2ec113faa1e48fdaf1` (`cursor/fccm-matched-v2-wp02`) |
| Generator (RTL pin) | `a2707890601b85bfd9ed3d2ec113faa1e48fdaf1` |
| Generator (executed on runner) | `fda3e11eb86a0b6cc8ac6129f098693903f9b9a9` (absolute `weight_words` hex path) |
| Runner | `fda3e11eb86a0b6cc8ac6129f098693903f9b9a9` (`cursor/fccm-matched-v2-wp03`) |
| WP04 intervention manifest | `origin/cursor/fccm-matched-v2-wp04` |
| Device | `xc7a200tsbg484-1` |
| OOC constraint | 10 ns (100 MHz) |
| openXC7 flake rev | `68a64b2137d6229599ae149f43c8dfa43235cd26` |
| CHIPDB file | `xc7a200tsbg484.bin` |
| CHIPDB SHA-256 | `3de06982745b44f6ece2aab03667239436392bbd3f292aeccd6e9355814b4224` |

## WP06+WP07 core matrix (INIT-P)

- **Design:** T16, PR16 × P8, P32, P64 × seeds 7, 13, 29 → **18 cells**
- **Driver wall time (2-wide parallel):** **1747 s** (`shadow_matrix_summary.json`)
- **Outcome:** **18/18 qualified**, `route_legal=true`, `measured_eda` + `nextpnr_timed` fmax on all cells
- **Artifacts:** `results/matched_v2/core/init_p/P<P>/s<seed>/<image>/` (terminal receipt, taalas-experiment-v2 JSON, logs)

## WP08 replication

None under the first `pre-acceptance shadow` pass. The **fix_candidate_shadow** pass adds T16 **P16** × WP08 seeds **1, 2, 3, 5, 7, 11, 13, 17, 23, 29** (10 cells); see below.

## WP09 intervention

- **Cell:** T16 P8 seed 7, rearranged synthetic (WP04 histogram-preserving lane sort)
- **Recipe:** unchanged matched_v2 INIT-P synthesis path; coefficients from WP04 `t16_p8_op_rearranged_synthetic.codes`
- **Path:** `results/matched_v2/intervention_runs/init_p/t16_p8_s7_rearranged_synthetic/`
- **Outcome:** qualified (`terminal_receipt.json`)

## Run log

| UTC window | Event |
|---|---|
| 2026-12-31 | openXC7 `68a64b2` installed on cloud VM; SBG484 `CHIPDB` pinned |
| 2026-12-31 | Core 18-cell matrix completed |
| 2026-12-31 | WP09 intervention cell completed |
| 2027-01-01 | **fix_candidate_shadow** on `codex/wp02-init-rom-replay` @ `1266d14…` (29 cells qualified; delta report vs `a270789…`) |

---

# INIT-P fix_candidate_shadow (WP02 stall-fix candidate)

**Label:** `fix_candidate_shadow`  
**Branch:** `cursor/fccm-fix-candidate-shadow-init-p-3fc7` (from `cursor/fccm-matched-v2-shadow-init_p`)  
**RTL pin:** `1266d14bad106f6367b400dde8422bce7d3ae787` (`codex/wp02-init-rom-replay`; parent `8095c4c…`; `matched_weight_unit.sv` replay fix)  
**Runner / constraints / openXC7 / CHIPDB:** unchanged from pre-acceptance closure (`fda3e11…`, 10 ns OOC, flake `68a64b2…`, CHIPDB SHA `3de06982…`).

Carry-over rule: if post-G0 WP02 acceptance is **byte-identical** on `matched_weight_unit.sv`, these receipts may count toward the final matrix without rerun.

## Cells

| Block | Count | Path |
|---|---:|---|
| WP06+WP07 core | 18 | `results/matched_v2/core/init_p/fix_candidate_shadow/P<P>/s<seed>/<image>/` |
| WP08 T16 P16 replication | 10 | `results/matched_v2/replication/P16/init_p/fix_candidate_shadow/s<seed>/T16/` |
| WP09 intervention | 1 | `results/matched_v2/intervention_runs/init_p/fix_candidate_shadow/t16_p8_s7_rearranged_synthetic/` |

**Driver wall time (2-wide parallel):** **2221 s** (`fix_candidate_shadow/shadow_matrix_summary.json`). Peak RSS during driver: **~2.3 GiB** (`logs/fix_candidate_matrix.time`).

**Outcome:** **29/29 qualified**, `route_legal=true`.

## Delta vs pre-acceptance (`a270789…`)

Machine-readable: `results/matched_v2/core/init_p/fix_candidate_shadow/delta_vs_a270789.json`.

For all **18 core** cells and the **WP09** intervention cell, **Δfmax = 0 MHz** and **Δlut_cells = 0** (Yosys `lut_cells` and `packed_lutx` unchanged). The WP08 P16 block has no `a270789` baseline in this family; reported as absolute fmax/LUT only.

Interpretation: the stall-replay RTL change does not alter the synthesized INIT-P OOC netlist on these cells; timing and resource deltas are null within receipt precision.

---

# INIT-P bound T16 prospective core (WP02 @ `0a5d430`)

**Label:** WP03 bound `resolved_sources` (runner [PR #179](https://github.com/saurabh4269/taalas-sim/pull/179) @ `2598777…`, validator [PR #144](https://github.com/saurabh4269/taalas-sim/pull/144) @ `5d7a012` `validate_bound_core_receipt`).  
**Branch:** `cursor/fccm-single-slot-shadow-init-p-3fc7` ([PR #173](https://github.com/saurabh4269/taalas-sim/pull/173)).

- **Cells:** T16 × P8, P64 × seeds 7, 13, 29 → **6** canonical flat receipts under `results/matched_v2/core/init_p/P<P>/s<seed>/T16/p_storage_P<P>_init_p_s<seed>.json`.
- **Driver:** `results/matched_v2/core/init_p/run_bound_t16_init_p.sh` → `fpga/matched_v2/runner/run_bound_cell.sh` (`ATTEMPT_ID=bound_init_p_P<P>_s<seed>`).
- **Provisional unbound** receipts moved to `.../T16/provisional_unbound/` (not at flat level).
- **Summary:** `results/matched_v2/core/init_p/bound_rerun/bound_publish_summary.json`; failed first-pass attempts documented in `bound_rerun/archived_failures_summary.json` (worktrees gitignored).

**Outcome (2027-01-01 cloud):** **6/6** `validate_bound_core_receipt` → `[]`; **Δslice_lutx = 0** vs provisional on every cell; routed fmax unchanged vs provisional on this VM (same nextpnr-timed path, not a separate LOGIC-style fmax regression).

---

# INIT-P matched_v2_accepted matrix (WP02 @ `0a5d430`)

**Label:** `matched_v2_accepted`  
**RTL:** `0a5d4304530de95c5bf3864ae9bb1c7e67f97eea`  
**Driver:** `results/matched_v2/core/init_p/run_matched_v2_accepted_matrix.py` (coordinator = repo checkout with vendored WP03 runner).

| Block | Cells | Published path |
|---|---:|---|
| Core T16 P8/P64 | 6 skip (bound prospective canonical) | flat `P{8,64}/s{7,13,29}/T16/` |
| Core T16 P32 | 3 | `matched_v2_accepted/P32/s*/T16/` |
| Core PR16 | 9 | `matched_v2_accepted/P*/s*/PR16/` |
| WP08 T16 P16 | 10 | `replication/P16/init_p/matched_v2_accepted/s*/T16/` |
| WP09 intervention | 1 | `intervention_runs/init_p/matched_v2_accepted/t16_p8_s7_rearranged_synthetic/` |

**Outcome (2027-01-01):** **29/29** qualified in `matched_v2_accepted/matrix_summary.json`; archived failures under `matched_v2_accepted/archived_failures/` when present.

**Bound upgrade (2027-01-01):** **22/22** non-intervention cells qualified with `run_bound_cell.sh` + `validate_bound_core_receipt`. **WP09 intervention held** (no bound rerun; set `RUN_WP09_INTERVENTION=1` in `run_bound_accepted_23.sh`). Prior unbound under `provisional_unbound/`; bound WP09 artifact parked in `provisional_unbound/` while held. Summary: `bound_accepted/bound_accepted_summary.json` (`wp09_held: true`). WP03 runner delta: `fpga/matched_v2/runner/BOUND_RUNNER_EXTENSIONS.md`.