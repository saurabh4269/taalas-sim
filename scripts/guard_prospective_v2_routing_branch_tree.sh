#!/usr/bin/env bash
# Refuse staging canonical prospective v2 runs/ artifacts on the routing branch (ADR-145).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
ROUTING_BRANCH=${PROSPECTIVE_V2_BRANCH:-cursor/prospective-multi-image-v2-d574}
HEAD_BRANCH=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "")
if [ "$HEAD_BRANCH" != "$ROUTING_BRANCH" ]; then
  exit 0
fi
bad=0
while IFS= read -r -d '' f; do
  case "$f" in
    results/matched_v2/prospective_v2/runs/MI2_*/P*/s*/*) ;;
    results/matched_v2/prospective_v2/memory_archives/MI2_*/*) ;;
    *) continue ;;
  esac
  if [[ "$f" == *"/_attempts/"* ]]; then
    continue
  fi
  echo "refuse: canonical v2 artifact on routing branch — use scripts/push_prospective_v2_receipt_archive.sh: $f" >&2
  bad=1
done < <(git diff --cached --name-only 2>/dev/null || true)
exit "$bad"