#!/usr/bin/env bash
# Matched ten-seed INIT-S vs BRAM replication: T16 b0_q 128×128, P=64, t16_clean_v1 (ADR-115).
# Same seed set as ADR-097 / eval.track_c.seed_replication_report.ALL_SEEDS.
#
# Usage:
#   fpga/p_storage/run_t16_p64_init_s_bram_seed10.sh
#   PARALLEL_JOBS=2 EXTRA_SEEDS="1 2 3 5 11 17 23" fpga/p_storage/run_t16_p64_init_s_bram_seed10.sh
#   VERIFY_SEED7=1 fpga/p_storage/run_t16_p64_init_s_bram_seed10.sh   # force re-route seed 7
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
PYTHON=${PYTHON:-$ROOT/.venv/bin/python3}
if [ ! -x "$PYTHON" ]; then
  PYTHON=python3
fi
export PYTHONPATH="${PYTHONPATH:+$PYTHONPATH:}$ROOT"

export TAALAS_WS=${TAALAS_WS:-/home/ubuntu/taalas-research}
export YOSYS_NIX=${YOSYS_NIX:-$TAALAS_WS/yosys-nix}

if [ -f "$ROOT/env/openxc7.sh" ]; then
  set +u
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
  set -u
fi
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
export IMPLEMENTATION_ATTEMPT="${IMPLEMENTATION_ATTEMPT:-t16_clean_v1}"
export MEMCAP_KIB=${MEMCAP_KIB:-9437184}
export PARALLEL_JOBS=${PARALLEL_JOBS:-2}
EXTRA_SEEDS=${EXTRA_SEEDS:-"1 2 3 5 11 17 23"}
TOPUP_SEEDS=${TOPUP_SEEDS:-"13 29"}
ALL_SEEDS="$EXTRA_SEEDS 7 $TOPUP_SEEDS"

run_one() {
  local p=$1 style=$2 seed=$3
  export IMPLEMENTATION_SEED="$seed"
  export P_SWEEP_FORCE=1
  export P_SWEEP="$p"
  export STYLE_SWEEP="$style"
  local dest
  dest=$("$PYTHON" -c "from fpga.p_storage.experiment_paths import receipt_path; from pathlib import Path; print(receipt_path(Path('$ROOT'), p=int('$p'), style='$style', seed=int('$seed'), attempt='$IMPLEMENTATION_ATTEMPT'))")
  if [ -f "$dest" ]; then
    if [ "${VERIFY_SEED7:-0}" = 1 ] && [ "$seed" = 7 ]; then
      echo "re-run seed 7 (VERIFY_SEED7) $dest"
    else
      echo "skip existing $dest"
      return 0
    fi
  fi
  echo "=== T16 P=$p $style seed=$seed attempt=$IMPLEMENTATION_ATTEMPT partition=$S0_PARTITION ==="
  bash "$ROOT/fpga/box_queue/run_storage_width.sh"
}

export -f run_one
export ROOT PYTHON IMPLEMENTATION_ATTEMPT S0_IMAGE_ID S0_PARTITION S0_EXPERIMENT_ID CLK_NS MEMCAP_KIB

# Single emit for P=64 avoids parallel emit races (L-135).
"$PYTHON" fpga/p_storage/emit.py --image t16 --p 64

JOBLIST=$(mktemp)
trap 'rm -f "$JOBLIST"' EXIT
for seed in $ALL_SEEDS; do
  for style in init_s bram; do
    printf '%s %s %s\n' 64 "$style" "$seed"
  done
done | sort -k3,3n -k2,2 >>"$JOBLIST"

echo "=== T16 P64 INIT-S vs BRAM seed10: $(wc -l <"$JOBLIST") jobs, PARALLEL_JOBS=$PARALLEL_JOBS seeds=[$ALL_SEEDS] ==="
SWEEP_START=$(date +%s)
if command -v parallel >/dev/null 2>&1; then
  parallel --halt soon,fail=1 --jobs "$PARALLEL_JOBS" run_one {1} {2} {3} :::: "$JOBLIST"
else
  while IFS= read -r line; do
    set -- $line
    while [ "$(jobs -rp | wc -l)" -ge "$PARALLEL_JOBS" ]; do
      wait -n
    done
    run_one "$1" "$2" "$3" &
  done <"$JOBLIST"
  wait
fi
SWEEP_END=$(date +%s)
echo "T16 P64 paired seed10 wall_s=$((SWEEP_END - SWEEP_START))"

"$PYTHON" "$ROOT/eval/track_c/t16_p64_paired_replication.py"
echo "t16 P64 paired replication complete"