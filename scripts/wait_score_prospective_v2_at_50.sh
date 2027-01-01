#!/usr/bin/env bash
# Coordinator: poll remote ledger until 50/50, then run sealed score pipeline (no routing).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
BRANCH=${PROSPECTIVE_V2_ROUTING_BRANCH:-cursor/prospective-multi-image-v2-d574}
INTERVAL=${POLL_SECONDS:-120}

LEDGER_JSON="results/matched_v2/prospective_v2/seals/prospective_multi_image_v2_gated_hash_ledger.json"
mkdir -p "$ROOT/logs"

while true; do
  git fetch origin "$BRANCH" >/dev/null 2>&1 || true
  ledger_blob=$(git show "origin/$BRANCH:$LEDGER_JSON" 2>/dev/null) || ledger_blob=""
  if [ -z "$ledger_blob" ]; then
    sleep "$INTERVAL"
    continue
  fi
  n=$(printf '%s' "$ledger_blob" | python3 -c "import json,sys; print(len(json.load(sys.stdin).get('entries',[])))")
  printf '%s' "$ledger_blob" | PYTHONPATH="$ROOT" python3 -m eval.matched_v2.prospective_v2.coordinator_ledger_alerts \
    >>"$ROOT/logs/wait_score_prospective_v2.log" 2>&1 || true
  echo "$(date -u +%Y-%m-%dT%H:%M:%SZ) ledger $n/50" >>"$ROOT/logs/wait_score_prospective_v2.log"
  if [ "$n" -ge 50 ]; then
    git checkout "$BRANCH" -- "$LEDGER_JSON" \
      results/matched_v2/prospective_v2/seals/prospective_multi_image_v2_gated_hash_ledger.json.sha256 2>/dev/null || true
    bash "$ROOT/scripts/score_prospective_v2_cohort.sh" >>"$ROOT/logs/wait_score_prospective_v2.log" 2>&1
    ec=$?
    echo "score_exit=$ec" >"$ROOT/logs/prospective_v2_score_complete.marker"
    exit "$ec"
  fi
  sleep "$INTERVAL"
done