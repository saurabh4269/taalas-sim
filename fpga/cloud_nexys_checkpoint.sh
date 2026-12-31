#!/usr/bin/env bash
# Snapshot router progress into checkpoints/ and commit (for long-running detached flows).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
SEED=${NEXYS_IMPL_SEED:?set NEXYS_IMPL_SEED}
OUT="${CLOUD_NEXYS_OUT:-$ROOT/runs/cloud_nexys_video_seed${SEED}}"
TAG=${1:-manual}
CHECKPOINT_DIR="$ROOT/checkpoints/nexys_fullchip_seed${SEED}"
mkdir -p "$CHECKPOINT_DIR"
for f in nextpnr-place.log nextpnr-route.log; do
  [ -f "$OUT/$f" ] && tail -n 500 "$OUT/$f" > "$CHECKPOINT_DIR/${f%.log}_${TAG}.tail.txt"
done
python3 "$ROOT/fpga/write_nexys_fullchip_cloudvm_receipt.py" \
  --seed "$SEED" --out-dir "$OUT" --status route_incomplete --note "checkpoint:${TAG}"