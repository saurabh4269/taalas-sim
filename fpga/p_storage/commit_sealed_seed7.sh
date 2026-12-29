#!/usr/bin/env bash
# Commit new seed-7 sealed receipts + refreshed manifest (no scores in commit message body).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
COHORT=sealed/t32_clean_v1/seed7
if ! git status --porcelain "$COHORT"/*.json 2>/dev/null | grep -q .; then
  exit 0
fi
python3 "$ROOT/fpga/p_storage/write_sealed_manifest.py" --dir "$ROOT/$COHORT"
git add "$COHORT"/p_storage_*.json "$COHORT"/manifest.json "$COHORT"/manifest.sha256
if git diff --cached --quiet; then
  exit 0
fi
n=$(ls "$COHORT"/p_storage_*.json 2>/dev/null | wc -l)
git commit -m "$(cat <<EOF
Seal T32 seed-7 receipts (${n} corners, manifest refresh).

Measured_eda holdout only; no performance scores.
EOF
)"
git push