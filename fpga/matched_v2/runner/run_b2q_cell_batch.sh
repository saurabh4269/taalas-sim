#!/usr/bin/env bash
# Run a whitespace-separated list of "FAMILY P SEED" lines (one cell per line).
set -euo pipefail
REPO_ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$REPO_ROOT"
export PYTHONPATH=.
PYTHON="${PYTHON:-$REPO_ROOT/.venv/bin/python}"
PARALLEL_JOBS=${PARALLEL_JOBS:-2}

run_one() {
  local fam=$1 p=$2 seed=$3
  local style
  case "$fam" in
    lutram) style=dist ;;
    logic) style=logic_inferred ;;
    *) style="$fam" ;;
  esac
  local dest="$REPO_ROOT/results/matched_v2/prospective/runs/B2Q/P${p}/s${seed}/B2Q"
  local canon="p_storage_P${p}_${style}_s${seed}_geometry_reuse_corrected_v1.json"
  local audit="${canon%.json}.loaded_memory_audit.json"
  if [ -f "$dest/$canon" ] && [ -f "$dest/$audit" ]; then
    if "$PYTHON" -c "import json,sys; d=json.load(open('$dest/$audit')); sys.exit(0 if d.get('gate_ok') else 1)" 2>/dev/null; then
      echo "skip gated $fam P$p s$seed"
      return 0
    fi
  fi
  FAMILY="$fam" P="$p" SEED="$seed" ATTEMPT_ID="geometry_reuse_corrected_v1_P${p}_${fam}_s${seed}" \
    bash "$REPO_ROOT/fpga/matched_v2/runner/run_prospective_b2q_cell.sh"
}
export -f run_one
export REPO_ROOT PYTHON

LIST=$(mktemp)
trap 'rm -f "$LIST"' EXIT
if [ -n "${1:-}" ] && [ -f "$1" ]; then
  cp "$1" "$LIST"
else
  cat >"$LIST"
fi

echo "B2Q cell batch: $(wc -l <"$LIST") cells PARALLEL_JOBS=$PARALLEL_JOBS"
if command -v parallel >/dev/null 2>&1 && [ "$PARALLEL_JOBS" -gt 1 ]; then
  parallel --colsep ' ' --halt soon,fail=1 --jobs "$PARALLEL_JOBS" run_one {1} {2} {3} :::: "$LIST"
else
  while read -r fam p seed; do
    [ -z "${fam:-}" ] && continue
    run_one "$fam" "$p" "$seed"
  done <"$LIST"
fi