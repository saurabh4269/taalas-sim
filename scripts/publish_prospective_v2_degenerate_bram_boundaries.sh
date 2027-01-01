#!/usr/bin/env bash
# Publish MI2_DEG_Z P8/P64 BRAM yosys-boundary cells (constant-fold RAMB=0).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
export MATCHED_V2_DEGENERATE_BRAM_BOUNDARY=1
export PROSPECTIVE_V2_ARCHIVE_PUSH=1
export PROSPECTIVE_V2_LEDGER_COMMIT=0
for spec in "MI2_DEG_Z bram 8" "MI2_DEG_Z bram 64"; do
  read -r IMAGE FAMILY P <<<"$spec"
  echo "=== boundary ${IMAGE} P${P} bram ==="
  IMAGE_ID="$IMAGE" FAMILY="$FAMILY" P="$P" SEED=7 \
    bash "$ROOT/fpga/matched_v2/runner/run_prospective_v2_cell.sh"
  style=bram
  key=$("$ROOT/.venv/bin/python" -c "from eval.matched_v2.prospective_v2.hash_ledger import cell_key; print(cell_key(image_id='$IMAGE', p=$P, seed=7, style='$style'))")
  bash "$ROOT/scripts/push_prospective_v2_receipt_archive.sh" --cell-key "$key"
  bash "$ROOT/scripts/commit_prospective_v2_gated_ledger.sh" \
    "prospective v2: ledger gated ${key} yosys_boundary [skip ci]"
done