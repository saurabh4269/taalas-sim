# Quarantined: bound B2Q sweep without WP02 hex emit (2027-01-01)

**Status:** `invalid` — do not index for WP10 corrected prospective scoring.

## Why

Bound sweep relaunched at **`ead4b3b5`** used coordinator `fpga/matched_v2/generator/emit_cell.py` **before** commit **`e77452eb`**, which restored WP02 pinned behavior:

- readmemh `@0` address marker on `weight_words_*.hex`
- `store_word_bits()` padding (e.g. P8 LUTRAM 32-bit hex width)

Published receipts and partial attempts from that run therefore fail the Codex audit loaded-memory gate (`09ba8765…` P8 BRAM file bytes, etc.). Scheduled OP digests may still match.

## Contents

- `B2Q_published_runs_ead4b3b5/` — published target receipts copied under `runs/B2Q/` before halt.
- `_attempts_partial/` — in-flight `B2Q_OP_*` attempt trees from the halted sweep.

Pre-amendment proof receipt (P8 BRAM seed 7, `b2q_proof_*`) lives under `../disclosed_pre_amendment/` for paper disclosure only.

## Valid path

Re-run after **`e77452eb`** (or later):

`PARALLEL_JOBS=<nproc> fpga/matched_v2/runner/run_geometry_reuse_corrected_bound_sweep.sh`

Each cell must pass `validate_b2q_target_loaded_memory` before `publish_prospective_target_receipt.py` writes `b2q_loaded_memory_audit.json` alongside the receipt.