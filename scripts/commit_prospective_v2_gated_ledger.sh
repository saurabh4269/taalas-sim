#!/usr/bin/env bash
# Git-commit blinded gated-hash ledger only (no receipts/metrics). Safe under parallel routing.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
BRANCH=${PROSPECTIVE_V2_BRANCH:-cursor/prospective-multi-image-v2-d574}
LEDGER=results/matched_v2/prospective_v2/seals/prospective_multi_image_v2_gated_hash_ledger.json
SIDE="$LEDGER.sha256"
MSG=${1:-prospective v2: gated hash ledger update}

if [ ! -f "$LEDGER" ]; then
  echo "missing $LEDGER" >&2
  exit 0
fi

git add "$LEDGER" "$SIDE"
if git diff --cached --quiet; then
  exit 0
fi

bash "$ROOT/scripts/guard_prospective_v2_routing_branch_tree.sh"

case "$MSG" in *"[skip ci]"*) ;; *) MSG="$MSG [skip ci]";; esac
git commit -m "$MSG"

attempt=0
max=8
until [ "$attempt" -ge "$max" ]; do
  git fetch origin "$BRANCH"
  if ! git rebase "origin/$BRANCH"; then
    git rebase --abort 2>/dev/null || true
    attempt=$((attempt + 1))
    sleep $((2 ** attempt))
    continue
  fi
  if git push origin HEAD:"$BRANCH"; then
    exit 0
  fi
  attempt=$((attempt + 1))
  sleep $((2 ** attempt))
done
echo "ledger commit/push failed after $max attempts" >&2
exit 1