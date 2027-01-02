# Canonical gated receipt rule (prospective_multi_image_v2)

This policy applies when more than one gated byte stream exists for the same `cell_key`.

## Canonical artifact

The **canonical** blinded gated receipt for a cell is the file at:

`results/matched_v2/prospective_v2/runs/<image>/P<p>/s<seed>/p_storage_P<p>_<style>_s<seed>_prospective_multi_image_v2.json`

plus its committed `.nextpnr.log` sidecar, when all of the following hold:

1. The bound run reached `terminal_status=qualified` (legal route, publish gate passed).
2. The coordinator checkout used for `fpga/matched_v2/runner/run_matched_cell.sh` contained disclosure runner fix **`aba561f19157f92ce638aa9352b13bfe343dff4c`** (`aba561f1`) or a later documented runner amendment on this branch.
3. Scientific WP02 input closure remained **`0a5d4304530de95c5bf3864ae9bb1c7e67f97eea`**.
4. The on-disk JSON is the output of `publish_target_receipt.py` after that qualified run (includes ADR-130 toolchain stamp fields).

If an earlier hash was appended to `prospective_multi_image_v2_gated_hash_ledger.json` **before** the qualified bound receipt existed, that ledger row is **not** canonical; record an append-only **correction** and archive every retained byte stream under `superseded_gated_receipts/`.

## Republish

Once a `cell_key` is in the ledger, the launcher and publisher **must not** replace the canonical receipt with a different sha256. Mismatch is resolved only via a committed ledger correction, not silent re-routing.