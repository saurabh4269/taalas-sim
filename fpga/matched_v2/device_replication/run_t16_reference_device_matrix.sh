#!/usr/bin/env bash
# T16 geometry_reuse_corrected reference: 30 cells on XC7A100T (same corners as B2Q target).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$ROOT"

PYTHON="${PYTHON:-$ROOT/.venv/bin/python}"
export PYTHON
PARALLEL_JOBS=${PARALLEL_JOBS:-$(nproc 2>/dev/null || echo 4)}
export PARALLEL_JOBS

run_one() {
  local fam=$1 p=$2 seed=$3
  local style
  case "$fam" in
    lutram) style=dist ;;
    logic) style=logic_inferred ;;
    *) style="$fam" ;;
  esac
  local dest="$ROOT/results/matched_v2/device_replication/t16_reference/T16/P${p}/s${seed}/T16"
  local canon="p_storage_P${p}_${style}_s${seed}_geometry_reuse_corrected_v1.json"
  if [ -f "$dest/$canon" ] && "$PYTHON" -c "
import json,sys
from eval.matched_v2.prospective.source_closure import validate_bound_core_receipt
d=json.load(open('$dest/$canon'))
issues=validate_bound_core_receipt(d)
sys.exit(0 if not issues and d.get('device')=='xc7a100t-csg324-1' else 1)
" 2>/dev/null; then
    echo "skip bound $fam P$p s$seed"
    return 0
  fi
  FAMILY="$fam" P="$p" SEED="$seed" \
    bash "$ROOT/fpga/matched_v2/device_replication/run_t16_reference_cell_device.sh"
}
export -f run_one
export ROOT PYTHON

JOBLIST=$(mktemp)
trap 'rm -f "$JOBLIST"' EXIT
for SEED in 7 13 29; do
  for P in 8 64; do
    for FAM in bram lutram init_p init_s logic; do
      printf '%s %s %s\n' "$FAM" "$P" "$SEED" >>"$JOBLIST"
    done
  done
done

echo "T16 reference device matrix: $(wc -l <"$JOBLIST") cells PARALLEL_JOBS=$PARALLEL_JOBS"
if command -v parallel >/dev/null 2>&1 && [ "$PARALLEL_JOBS" -gt 1 ]; then
  parallel --colsep ' ' --halt soon,fail=1 --jobs "$PARALLEL_JOBS" run_one {1} {2} {3} :::: "$JOBLIST"
else
  while read -r fam p seed; do
    run_one "$fam" "$p" "$seed"
  done <"$JOBLIST"
fi

"$PYTHON" fpga/matched_v2/device_replication/validate_t16_reference_matrix.py \
  --runs-root "$ROOT/results/matched_v2/device_replication/t16_reference"