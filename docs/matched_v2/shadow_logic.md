# LOGIC family — pre-acceptance shadow matrix (WP06+WP07+WP09)

**Label:** `pre-acceptance shadow` (owner-authorized run ahead of 2 Jan 2026 18:00 IST gate).

## Pinned implementation closure

| Component | Commit / value |
|---|---|
| RTL + generator (scientific pin) | `a2707890601b85bfd9ed3d2ec113faa1e48fdaf1` (`cursor/fccm-matched-v2-wp02`) |
| Runner (executable pin) | `fda3e11eb86a0b6cc8ac6129f098693903f9b9a9` (`cursor/fccm-matched-v2-wp03`) |
| WP04 intervention manifest | branch `cursor/fccm-matched-v2-wp04` |
| Device | `xc7a200tsbg484-1` |
| Constraint | 10 ns OOC (100 MHz target) |
| openXC7 flake rev | `68a64b2137d6229599ae149f43c8dfa43235cd26` |
| Matrix base | `e0d34505ea9853bd16bb12bd456c32ce278e00d8` |

Shadow receipts count toward the accepted matrix only if this closure is byte-identical at gate acceptance; otherwise cells are rerun.

Executable runs use worktree `fda3e11` (includes absolute `readmemh` path fix required for BRAM/LUTRAM). Generator metadata records `source_commit` from runner dispatch.

## Cells

- **Core (18):** images T16, PR16 × P8, P32, P64 × seeds 7, 13, 29 → `results/matched_v2/core/logic/`.
- **WP08 replication:** none for LOGIC.
- **WP09 intervention (1):** T16 P8 seed 7, histogram-preserving rearranged synthetic stream → `results/matched_v2/intervention_runs/logic/`.

## Progress (2026-12-31 UTC)

| Scope | Cells | Terminal | Failures |
|---|---:|---|---|
| Core WP06+WP07 | 18 | 18 **qualified** | 0 |
| WP09 intervention | 1 | **qualified** | 0 |

Aggregate attempt wall time (yosys + nextpnr sums per cell): **1638 s** (~27.3 min of stage time; parallel dispatch ~15 min wall on 3 workers). Rolled-up table: [`shadow_matrix_summary.json`](../results/matched_v2/core/logic/shadow_matrix_summary.json).

Each attempt directory holds `status_summary.json`, `implementation_closure.json`, and `receipt_publish/*.json` (`pre-acceptance shadow`).

---

## WP02 ROM-replay fix candidate (`fix_candidate_shadow`)

**Branch pin:** `codex/wp02-init-rom-replay` @ `1266d14bad106f6367b400dde8422bce7d3ae787` (parent stall work `8095c4c`; **only** `matched_weight_unit.sv` differs from `a270789` baseline). Runner/constraints/tooling unchanged (`fda3e11`, 10 ns OOC, openXC7 `68a64b2`, `xc7a200tsbg484` chipdb).

| Scope | Cells | Terminal |
|---|---:|---|
| Core WP06+WP07 | 18 | 18 qualified |
| WP08 P16 replication (T16) | 10 | 10 qualified |
| WP09 intervention | 1 | qualified |

Receipts: label `fix_candidate_shadow`; `wp02_candidate_sha` field on each published receipt. Attempt ids prefixed `fix_shadow_*`. Deltas vs `a270789` pre-acceptance shadow: [`fix_candidate_shadow_summary.json`](../results/matched_v2/core/logic/fix_candidate_shadow_summary.json).

If the gate accepts a WP02 SHA whose `matched_weight_unit.sv` is byte-identical to this pin, these shadow receipts carry over.

---

## WP02 acceptance (`matched_v2_accepted`) — LOGIC T16 for prospective (WP10)

**Acceptance SHA:** `0a5d4304530de95c5bf3864ae9bb1c7e67f97eea` (PR #147, `cursor/fccm-matched-v2-wp02`). Record: [`wp02_acceptance_record.json`](../results/matched_v2/qualification/wp02_acceptance_record.json).

**Carry-over:** `single_slot_shadow` gen closure is **not** byte-identical to acceptance generator (`emit_ooc.py` **37436edc…** vs shadow patch **2279071e…**; dynready tops added at acceptance). **0/29** carry-over; see [`wp02_acceptance_carryover_logic.json`](../results/matched_v2/core/logic/wp02_acceptance_carryover_logic.json).

**Full matrix (29/29 qualified):** label `matched_v2_accepted`; attempt ids `accept_*`. Driver: `scripts/run_wp02_accepted_logic_matrix.py`. Campaign roll-up: [`campaign_summary.json`](../results/matched_v2/core/logic/campaign_summary.json) (alias fields in [`wp02_accepted_logic_summary.json`](../results/matched_v2/core/logic/wp02_accepted_logic_summary.json)).

**WP10 sealed predictions (agent E):** six T16 `taalas-experiment-v2` receipts at `results/matched_v2/core/logic/P{8,64}/s{7,13,29}/T16/p_storage_P*_logic_inferred_s*.json` with `inputs.git_head` = acceptance SHA. Publisher: `scripts/export_wp02_core_t16_receipt.py`.

## WP02 single-slot candidate (`single_slot_shadow`)

**Pin:** `codex/wp02-single-slot` @ `5ac4cf63f32954251e6b462a64df86587f4fdaa5` (supersedes `1266d14`). **OOC wrapper:** `emit_ooc.py` uses **`[15:0]`** `req_tag`/`rsp_tag` matching RTL `TAG_W=16`; `req_tag[14:0]` shift (corrected vs archived `a270789` shadow receipts that used **`[7:0]`** tags). Wrapper hash recorded in each `implementation_closure.json` under `ooc_wrapper.ooc_emit_ooc_py_sha256`.

| Scope | Cells | Terminal |
|---|---:|---|
| Core + WP08 P16 + WP09 | 29 | 29 qualified |

Deltas vs **`a270789`** pre-acceptance shadow and vs **`1266d14`** fix candidate: [`single_slot_shadow_summary.json`](../results/matched_v2/core/logic/single_slot_shadow_summary.json). Attempt ids `slot_shadow_*`; receipt label `single_slot_shadow` + `wp02_candidate_sha`.