# Quarantined: invalid legacy B2Q batch (2027-01-01)

**Status:** `invalid` — do not use for WP10 corrected prospective scoring.

## Why

Codex audit of PR **#144** @ `1e7b2a8b`: target jobs used `fpga/p_storage/run_geometry_reuse_corrected_sweep.sh`, which invokes **legacy** `weight_unit_p` + generic `write_receipt.py`, not the WP02 **`0a5d430`** bound matched_v2 runner. Receipts would not pass `validate_bound_core_receipt` and could share mutable RAM/LOGIC inputs with T16.

## Contents

- `b2q_batch_20270101/` — five partial legacy receipts (seed **7**, P8 only) from the halted sweep.

## Valid path

Use `fpga/matched_v2/runner/run_prospective_b2q_cell.sh` (WP02 worktree, `S0_IMAGE_ID=B2Q`, `validate_bound_core_receipt`, B2Q loaded-memory gate).

Frozen predictions (`predictions_sha256` `d998a49f…`) and protocol (`44f2b07e…`) are unchanged.