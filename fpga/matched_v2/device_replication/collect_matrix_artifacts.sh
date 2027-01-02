#!/usr/bin/env bash
# Stage commit-friendly wp02_preaccept artifacts (per .gitignore rules).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
OUT="$ROOT/results/matched_v2/device_replication/runs/wp02_preaccept"
cd "$ROOT"
git add -f "$OUT/.gitignore" 2>/dev/null || true
while IFS= read -r -d '' f; do
  git add -f "$f"
done < <(find "$OUT" -type f \( \
  -name status_summary.json -o \
  -name matrix_summary.json -o \
  -name candidate_label.txt -o \
  -name cell_meta.json -o \
  -path '*/receipt_publish/*.json' \) -print0 2>/dev/null)
if git diff --cached --quiet; then
  echo "nothing to stage"
else
  git commit -m "WP11 device: wp02 pre-acceptance matrix receipts (incremental)" || true
  git push origin cursor/fccm-matched-v2-wp11-device || true
fi