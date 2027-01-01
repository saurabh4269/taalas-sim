#!/usr/bin/env bash
# Coordinator: poll remote ledger until 50/50, then run sealed score pipeline (no routing).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
BRANCH=${PROSPECTIVE_V2_ROUTING_BRANCH:-cursor/prospective-multi-image-v2-d574}
INTERVAL=${POLL_SECONDS:-120}

while true; do
  git fetch origin "$BRANCH" >/dev/null 2>&1 || true
  n=$(git show "origin/$BRANCH:results/matched_v2/prospective_v2/seals/prospective_multi_image_v2_gated_hash_ledger.json" \
    | python3 -c "import json,sys; print(len(json.load(sys.stdin).get('entries',[])))")
  echo "$(date -u +%Y-%m-%dT%H:%M:%SZ) ledger $n/50 on origin/$BRANCH"
  if [ "$n" -ge 50 ]; then
    git checkout "$BRANCH" -- results/matched_v2/prospective_v2/seals/prospective_multi_image_v2_gated_hash_ledger.json \
      results/matched_v2/prospective_v2/seals/prospective_multi_image_v2_gated_hash_ledger.json.sha256 2>/dev/null || true
    bash "$ROOT/scripts/score_prospective_v2_cohort.sh"
    exit $?
  fi
  sleep "$INTERVAL"
done