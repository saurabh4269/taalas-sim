#!/usr/bin/env bash
# T16 six-family openXC7 OOC: P=4,8,16,32,64; seed 7; attempt t16_clean_v1 (S0 size holdout).
# All rows use partition holdout_size (blind size extrapolation for Track C).
# Usage:
#   fpga/p_storage/run_t16_clean_sweep.sh
#   PARALLEL_JOBS=2 fpga/p_storage/run_t16_clean_sweep.sh
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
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

export S0_IMAGE_ID=T16
export S0_PARTITION=holdout_size
export S0_EXPERIMENT_ID=E01
export CLK_NS=10
export IMPLEMENTATION_SEED="${IMPLEMENTATION_SEED:-7}"
export IMPLEMENTATION_ATTEMPT="${IMPLEMENTATION_ATTEMPT:-t16_clean_v1}"
export MEMCAP_KIB=${MEMCAP_KIB:-9437184}
export PARALLEL_JOBS=${PARALLEL_JOBS:-2}

run_corner() {
  local p=$1 style=$2
  export IMPLEMENTATION_SEED="${IMPLEMENTATION_SEED:-7}"
  export P_SWEEP_FORCE=1
  export P_SWEEP="$p"
  export STYLE_SWEEP="$style"
  echo "=== T16 corner P=$p style=$style seed=$IMPLEMENTATION_SEED attempt=$IMPLEMENTATION_ATTEMPT ==="
  bash "$ROOT/fpga/box_queue/run_storage_width.sh"
}

export -f run_corner
export ROOT IMPLEMENTATION_ATTEMPT S0_IMAGE_ID S0_PARTITION S0_EXPERIMENT_ID CLK_NS MEMCAP_KIB IMPLEMENTATION_SEED

JOBLIST=$(mktemp)
trap 'rm -f "$JOBLIST"' EXIT
for P in 4 8 16 32 64; do
  for STYLE in init_p init_s logic_inferred dist bram free; do
    printf '%s %s\n' "$P" "$STYLE" >>"$JOBLIST"
  done
done

echo "=== T16 OOC sweep: $(wc -l <"$JOBLIST") corners, PARALLEL_JOBS=$PARALLEL_JOBS attempt=$IMPLEMENTATION_ATTEMPT partition=$S0_PARTITION ==="

SWEEP_START=$(date +%s)
if command -v parallel >/dev/null 2>&1; then
  parallel --halt soon,fail=1 --jobs "$PARALLEL_JOBS" run_corner {1} {2} :::: "$JOBLIST"
else
  while IFS= read -r line; do
    set -- $line
    while [ "$(jobs -rp | wc -l)" -ge "$PARALLEL_JOBS" ]; do
      wait -n
    done
    run_corner "$1" "$2" &
  done <"$JOBLIST"
  wait
fi
SWEEP_END=$(date +%s)
echo "T16 clean_v1 sweep wall_s=$((SWEEP_END - SWEEP_START))"