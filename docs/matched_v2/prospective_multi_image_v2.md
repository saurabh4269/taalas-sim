# Prospective multi-image v2 (preregistered)

Addresses Codex PC review: **one T16/B2Q pair is not enough** to test geometry-style reuse across content. This cohort is fully preregistered **before** any new target routing.

## Cohort id

`prospective_multi_image_v2`

## Holdout images (128×128 = 16 384 trits)

| image_id | Source |
|---|---|
| `MI2_B0K` | Primary checkpoint `b0_k` (unused in prior q_proj holdouts) |
| `MI2_B3Q` | Primary checkpoint `b3_q` |
| `MI2_SPQ` | `model/checkpoint_sparse` `b0_q` (no second HF checkpoint in repo) |
| `MI2_SYN_BLK` | Deterministic 8×8 block-repeat synthetic |
| `MI2_DEG_Z` | All-zero (preregistered **boundary** / constant-folding probe) |

Prior routed exclusions: T16 `b0_q`, PR16 `b1_q`, B2Q `b2_q` (v1). Pickaxe audit: `results/matched_v2/prospective_v2/seals/prospective_multi_image_v2_prior_routing_audit.json`.

## Grid

- **5** images × **5** families × **P∈{8,64}** × **seed 7** → **50** cells
- Toolchain: **xc7a200tsbg484**, ADR-130 log attestation at publish (when EDA starts)
- **Loaded memory:** every gated cell must archive literal synthesis memory files under `results/matched_v2/prospective_v2/memory_archives/` (non-empty `loaded_memory_parts` + `archived_memory_files`).

## Hypotheses (frozen before EDA)

- **H1 (non-logic):** packed triplet **exact match** to frozen prediction (T16 `t16_clean_v1` copy rule at seal time).
- **H2 (logic):** packed triplet **must differ** from frozen T16 baseline for same (P, seed).
- **H boundary (`MI2_DEG_Z`):** H1 mismatch is a **registered boundary** result, not a protocol failure.

## Seals (stage 1 — no target EDA until pushed)

```bash
PYTHONPATH=. python3 eval/matched_v2/prospective_v2/freeze_seals.py
PYTHONPATH=. python3 -m pytest eval/test_prospective_multi_image_v2.py -q
```

Artifacts:

- `results/matched_v2/prospective_v2/seals/prospective_multi_image_v2_protocol.json` (+ `.sha256`)
- `results/matched_v2/prospective_v2/seals/prospective_multi_image_v2_predictions.json` (+ `.sha256`)
- Scorer: `eval/matched_v2/prospective_v2/score.py` (sha pinned in protocol)

## Stage 2 (routing in flight)

Driver: `fpga/matched_v2/runner/run_prospective_v2_cell.sh`, batch `scripts/launch_prospective_v2_50.sh` (`MAX_PARALLEL` defaults to **4**; **`SHARD`/`SHARD_TOTAL`** with deterministic partition by sorted `cell_key` — see `eval/matched_v2/prospective_v2/shard_cells.py`). After each gated publish: **hash-only** ledger on the routing branch (**ADR-142**) and **immediate** artifact push to **`cursor/prospective-v2-receipt-archive`** (**ADR-145**, `scripts/push_prospective_v2_receipt_archive.sh`). See `results/matched_v2/prospective_v2/RECEIPT_ARCHIVE_BRANCH.md`. At **50/50**, merge archive + run pinned `score.py` (no cohort scoring before 50/50).

### Resume shards (2027-01-01, **25/50** ledger)

Prior shards completed with no active routing. Owner-launched **five** shards cover the **25** missing keys only (manifest `routing_shard_manifest_2027-01-01T160000Z.json`); check with `verify_routing_shard_manifest.py`. **Coordinator does not route** — integrity only: archive hash match before any orphan retract, `ledger_publish_gate` on republish. At **50/50**: `scripts/score_prospective_v2_cohort.sh` (frozen `score.py` **`5824116d…`**, `score_integrity_sidecar.py`, supplementary WP02, `reconcile_gated_memory_archives.py`) or poll via `scripts/wait_score_prospective_v2_at_50.sh`.

| Shard | Agent | Scope (abbrev.) |
|---|---|---|
| S5 | `bc-8d095e49` | logic P64: B0K, B3Q, SPQ |
| S6 | `bc-b11d4070` | logic P64 SYN_BLK, DEG_Z; logic P8 SPQ, SYN_BLK |
| S7 | `bc-594e9afd` | bram P8/P64 + dist P8 (8 cells) |
| S8 | `bc-3a43876b` | dist P64; init_p P8/P64 (6 cells) |
| S9 | `bc-9581471e` | init_s P8/P64 SPQ, SYN_BLK, DEG_Z (4 cells) |

### Coordinator reporting (cloud)

Poll only (`scripts/wait_score_prospective_v2_at_50.sh`). **No periodic status.** Report to owner only when: **(a)** **50/50** scoring finished (H1/H2, `MI2_DEG_Z` boundary, supplementary WP02); **(b)** bogus `routing_attempt_failed` or other integrity break (`logs/prospective_v2_integrity_alert.txt`); **(c)** ≥3 real failures on one cell (`logs/prospective_v2_intervention_required.txt`).

### Disclosure-only amendments (after seal)

Post-freeze operational fixes are recorded beside the frozen seals, not by rewriting them:

- `results/matched_v2/prospective_v2/seals/prospective_multi_image_v2_protocol_amendment_2027-01-01T114500Z.json` (+ `.sha256`) — documents **`aba561f1`** bound-runner Yosys/clean-tree fixes; predictions, criteria, cell list, and scorer pin unchanged.
- `…T120000Z.json` — four-shard routing + clean-tree diagnosis (**ADR-143**).
- `…T123000Z.json` — `MI2_B0K/P64/s7/bram` ledger correction (**ADR-144**).
- `…T130000Z.json` — receipt archive branch (**ADR-145**).
- `…T133000Z.json` — three orphan ledger retractions disclosed; `score.py` integrity fields `rerouted_cells` / `rows[].rerouted` at **50/50** (**ADR-146**).
- `…T140000Z.json` — shard 2 restore: archive hashes match prior ledger; supersede re-route for those three keys; gate skips ledger-gated cells without local receipt (**ADR-146** amended).
- `…T150000Z.json` — restore frozen `score.py` pin; sidecar + WP02 supplementary + prediction-reference confound (**ADR-148**).