#!/usr/bin/env bash
# Matched T16 P=16 BRAM vs LUTRAM (dist) ten-seed replication (ADR-097 seed set).
# Image T16 b0_q 128×128, attempt t16_clean_v1, partition holdout_size.
#
# Usage:
#   fpga/p_storage/run_t16_p16_bram_lutram_seed10.sh
#   PARALLEL_JOBS=2 fpga/p_storage/run_t16_p16_bram_lutram_seed10.sh
#   SKIP_EXISTING=1  # default: skip receipts already on disk (seed 7 on main)
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
if [ -x "$ROOT/.venv/bin/python" ]; then
  PYTHON=${PYTHON:-$ROOT/.venv/bin/python}
else
  PYTHON=${PYTHON:-python3}
fi
export PYTHONPATH="${PYTHONPATH:+$PYTHONPATH:}$ROOT"

export TAALAS_WS=${TAALAS_WS:-/home/ubuntu/taalas-ws}
if [ -f "$ROOT/env/openxc7.sh" ]; then
  set +u
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
  set -u
fi
YOSYS_NIX=${YOSYS_NIX:-$TAALAS_WS/yosys-nix}
if [ -x "$YOSYS_NIX/bin/yosys" ]; then
  export PATH="$YOSYS_NIX/bin:$PATH"
fi
if [ -n "${ARTIX7_CHIPDB:-}" ] && [ -f "$ARTIX7_CHIPDB/xc7a200tsbg484.bin" ]; then
  export CHIPDB="$ARTIX7_CHIPDB/xc7a200tsbg484.bin"
fi

export CLK_NS=10
export S0_EXPERIMENT_ID=E01
export S0_IMAGE_ID=T16
export S0_PARTITION=holdout_size
export IMPLEMENTATION_ATTEMPT=t16_clean_v1
export MEMCAP_KIB=${MEMCAP_KIB:-9437184}
export PARALLEL_JOBS=${PARALLEL_JOBS:-2}
export P_SWEEP=16
SEEDS=${SEEDS:-"1 2 3 5 7 11 13 17 23 29"}
STYLES=${STYLES:-"bram dist"}
SKIP_EXISTING=${SKIP_EXISTING:-1}

# Shared emit for P=16 (parallel jobs must not race on fpga/gen/p_storage).
"$PYTHON" fpga/p_storage/emit.py --image t16 --p 16

run_one() {
  local style=$1 seed=$2
  export IMPLEMENTATION_SEED="$seed"
  export P_SWEEP_FORCE=1
  export P_SWEEP=16
  export STYLE_SWEEP="$style"
  local dest
  dest=$("$PYTHON" -c "from fpga.p_storage.experiment_paths import receipt_path; from pathlib import Path; print(receipt_path(Path('$ROOT'), p=16, style='$style', seed=int('$seed'), attempt='t16_clean_v1'))")
  if [ "${SKIP_EXISTING}" = "1" ] && [ -f "$dest" ]; then
    echo "skip existing $dest"
    return 0
  fi
  echo "=== T16 P=16 style=$style seed=$seed attempt=t16_clean_v1 ==="
  bash "$ROOT/fpga/box_queue/run_storage_width.sh"
}

export -f run_one
export ROOT PYTHON SKIP_EXISTING

JOBLIST=$(mktemp)
trap 'rm -f "$JOBLIST"' EXIT
for style in $STYLES; do
  for seed in $SEEDS; do
    printf '%s %s\n' "$style" "$seed"
  done
done >"$JOBLIST"

echo "T16 P16 BRAM vs LUTRAM: $(wc -l <"$JOBLIST") jobs, PARALLEL_JOBS=$PARALLEL_JOBS seeds=[$SEEDS]"

SWEEP_START=$(date +%s)
if command -v parallel >/dev/null 2>&1; then
  parallel --halt soon,fail=1 --jobs "$PARALLEL_JOBS" run_one {1} {2} :::: "$JOBLIST"
else
  while IFS= read -r line; do
    set -- $line
    while [ "$(jobs -rp | wc -l)" -ge "$PARALLEL_JOBS" ]; do
      wait -n
    done
    run_one "$1" "$2" &
  done <"$JOBLIST"
  wait
fi
SWEEP_END=$(date +%s)
echo "T16 P16 paired sweep wall_s=$((SWEEP_END - SWEEP_START))"

"$PYTHON" "$ROOT/eval/track_c/paired_family_replication_report.py" --verify-seed7
echo "T16 P16 paired replication complete"