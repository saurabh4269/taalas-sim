#!/usr/bin/env bash
# WP10 corrected prospective: 30 B2Q cells via bound matched_v2 runner (P8/P64 only).
set -euo pipefail
REPO_ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$REPO_ROOT"

PRED="$REPO_ROOT/results/matched_v2/prospective/seals/geometry_reuse_corrected_v1_predictions.json"
if [ ! -f "$PRED" ]; then
  echo "missing frozen predictions seal" >&2
  exit 2
fi

PARALLEL_JOBS=${PARALLEL_JOBS:-$(nproc 2>/dev/null || echo 4)}
export PARALLEL_JOBS

run_one() {
  local fam=$1 p=$2 seed=$3
  FAMILY="$fam" P="$p" SEED="$seed" ATTEMPT_ID="geometry_reuse_corrected_v1_P${p}_${fam}_s${seed}" \
    bash "$REPO_ROOT/fpga/matched_v2/runner/run_prospective_b2q_cell.sh"
}
export -f run_one
export REPO_ROOT

JOBLIST=$(mktemp)
trap 'rm -f "$JOBLIST"' EXIT
for SEED in 7 13 29; do
  for P in 8 64; do
    for FAM in bram lutram init_p init_s logic; do
      printf '%s %s %s\n' "$FAM" "$P" "$SEED" >>"$JOBLIST"
    done
  done
done

echo "bound B2Q sweep: $(wc -l <"$JOBLIST") cells PARALLEL_JOBS=$PARALLEL_JOBS"
if command -v parallel >/dev/null 2>&1 && [ "$PARALLEL_JOBS" -gt 1 ]; then
  parallel --colsep ' ' --halt soon,fail=1 --jobs "$PARALLEL_JOBS" run_one {1} {2} {3} :::: "$JOBLIST"
else
  while read -r fam p seed; do
    run_one "$fam" "$p" "$seed"
  done <"$JOBLIST"
fi