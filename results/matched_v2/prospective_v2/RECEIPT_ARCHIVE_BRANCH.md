# Receipt archive branch (`cursor/prospective-v2-receipt-archive`)

## Purpose

VM-local `results/matched_v2/prospective_v2/runs/MI2_*` canonical receipts are **not** durable on the routing branch. After each gated publish, coordinators push an **append-only** bundle here:

- gated target receipt JSON
- `.nextpnr.log` sidecar
- `.loaded_memory_audit.json` sidecar
- referenced files under `memory_archives/`

## Policy (ADR-145)

- **Never merge** this branch into `main` until **50/50** gated cells are archived and the cohort is ready for `score.py`.
- **Blinding** means no one runs cohort-scoring metrics on incomplete routing; it does **not** mean artifacts exist on a single VM only.
- `eval/matched_v2/prospective_v2/score.py` must **not** read this branch before 50/50 (scoring uses pinned receipts merged per the 50/50 procedure).
- Archive worktree commits include a **skip-ci** tag (**ADR-147**); pushes to this branch do not run repo `ci` / `frozen-checkpoint` / `artifact` workflows.

## Commands

```bash
# After one cell publishes (or from run_prospective_v2_cell.sh automatically):
bash scripts/push_prospective_v2_receipt_archive.sh --cell-key 'MI2_B0K/P64/s7/bram'

# Backfill everything on disk / everything in the hash ledger:
bash scripts/push_prospective_v2_receipt_archive.sh --all-on-disk
bash scripts/push_prospective_v2_receipt_archive.sh --all-ledger
```

Restore on a fresh VM (hash ledger + this branch, no local `runs/`):

```bash
git fetch origin cursor/prospective-v2-receipt-archive
git checkout origin/cursor/prospective-v2-receipt-archive -- results/matched_v2/prospective_v2/runs/MI2_*
git checkout origin/cursor/prospective-v2-receipt-archive -- results/matched_v2/prospective_v2/memory_archives/
```