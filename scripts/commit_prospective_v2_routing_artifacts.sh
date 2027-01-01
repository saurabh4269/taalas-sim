#!/usr/bin/env bash
# At 50/50: merge cursor/prospective-v2-receipt-archive into routing branch OR bulk-copy artifacts.
# During routing, per-cell pushes go to the archive branch only (ADR-145).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
BRANCH=${PROSPECTIVE_V2_BRANCH:-cursor/prospective-multi-image-v2-d574}
RUNS=results/matched_v2/prospective_v2/runs
ARCH=results/matched_v2/prospective_v2/memory_archives
LEDGER=results/matched_v2/prospective_v2/seals/prospective_multi_image_v2_gated_hash_ledger.json

expect=${PROSPECTIVE_V2_EXPECT_CELLS:-50}
found=$(find "$RUNS" -name 'p_storage_*_prospective_multi_image_v2.json' ! -path '*/_attempts/*' 2>/dev/null | wc -l)
if [ "$found" -lt "$expect" ]; then
  echo "only $found/$expect gated receipts; refusing bulk artifact commit" >&2
  exit 2
fi

bash "$ROOT/scripts/guard_prospective_v2_routing_branch_tree.sh" || true

git add "$LEDGER" "${LEDGER}.sha256" || true

while IFS= read -r -d '' j; do
  git add "$j"
  base="${j%.json}"
  [ -f "${base}.loaded_memory_audit.json" ] && git add "${base}.loaded_memory_audit.json"
  [ -f "${base}.nextpnr.log" ] && git add "${base}.nextpnr.log"
done < <(find "$RUNS" -name 'p_storage_*_prospective_multi_image_v2.json' ! -path '*/_attempts/*' -print0)

if [ -d "$ARCH" ]; then
  git add "$ARCH"
fi

if git diff --cached --quiet; then
  echo "nothing to commit for routing artifacts" >&2
  exit 0
fi

git commit -m "prospective v2: commit $found/$expect gated target receipts and archives"

attempt=0
max=6
until [ "$attempt" -ge "$max" ]; do
  if git pull --rebase origin "$BRANCH" && git push origin HEAD:"$BRANCH"; then
    exit 0
  fi
  attempt=$((attempt + 1))
  sleep $((2 ** attempt))
done
exit 1