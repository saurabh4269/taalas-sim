#!/usr/bin/env bash
# B2Q prospective target: 30 cells on XC7A100T (P8/P64 x 5 families x seeds 7/13/29).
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
  local dest="$ROOT/results/matched_v2/device_replication/b2q_target/B2Q/P${p}/s${seed}/B2Q"
  local canon="p_storage_P${p}_${style}_s${seed}_geometry_reuse_corrected_v1.json"
  if [ -f "$dest/$canon" ] && [ -f "$dest/b2q_loaded_memory_audit.json" ]; then
    if "$PYTHON" -c "
import json,sys
d=json.load(open('$dest/b2q_loaded_memory_audit.json'))
sys.exit(0 if d.get('gate_ok') else 1)
" 2>/dev/null; then
      echo "skip gated $fam P$p s$seed"
      return 0
    fi
  fi
  FAMILY="$fam" P="$p" SEED="$seed" \
    bash "$ROOT/fpga/matched_v2/device_replication/run_prospective_b2q_cell_device.sh"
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

echo "B2Q device matrix: $(wc -l <"$JOBLIST") cells PARALLEL_JOBS=$PARALLEL_JOBS"
if command -v parallel >/dev/null 2>&1 && [ "$PARALLEL_JOBS" -gt 1 ]; then
  parallel --colsep ' ' --halt soon,fail=1 --jobs "$PARALLEL_JOBS" run_one {1} {2} {3} :::: "$JOBLIST"
else
  while read -r fam p seed; do
    run_one "$fam" "$p" "$seed"
  done <"$JOBLIST"
fi

"$PYTHON" "$ROOT/fpga/matched_v2/device_replication/validate_b2q_target_matrix.py" \
  --runs-root "$ROOT/results/matched_v2/device_replication/b2q_target"