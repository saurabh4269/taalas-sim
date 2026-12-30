#!/usr/bin/env bash
# Post-hoc T32 six-family OOC cohort with ADR-103 banked LOGIC ROM (NOT t32_clean_v1 blind scoring).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"
export RECEIPT_DIR="${RECEIPT_DIR:-results}"
export S0_IMAGE_ID=T32
unset S0_PARTITION
export S0_EXPERIMENT_ID=E01
export CLK_NS=10
export IMPLEMENTATION_ATTEMPT="${IMPLEMENTATION_ATTEMPT:-t32_logic_banked_v1}"
export MEMCAP_KIB=${MEMCAP_KIB:-9437184}
if [ -z "${PARALLEL_JOBS:-}" ]; then
  PARALLEL_JOBS=$(bash "$ROOT/fpga/p_storage/t32_parallel_jobs.sh" 2>/dev/null || echo 2)
fi
export PARALLEL_JOBS
export P_SWEEP_FORCE=1
export P_GRID="4 8 16 32 64"
export STYLE_SWEEP="init_p init_s logic_inferred dist bram free"
export RECEIPT_FORCE_OVERWRITE="${RECEIPT_FORCE_OVERWRITE:-1}"

bash "$ROOT/fpga/cloud_nexys_toolchain_install.sh" || true
if [ -f "$ROOT/env/openxc7.sh" ]; then
  set +u
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
  set -u
fi
YOSYS_NIX=${YOSYS_NIX:-/home/ubuntu/taalas-ws/yosys-nix}
if [ -x "$YOSYS_NIX/bin/yosys" ]; then
  export PATH="$YOSYS_NIX/bin:$PATH"
fi
if [ -n "${ARTIX7_CHIPDB:-}" ] && [ -f "$ARTIX7_CHIPDB/xc7a200tsbg484.bin" ]; then
  export CHIPDB="$ARTIX7_CHIPDB/xc7a200tsbg484.bin"
elif [ -f "$ROOT/env/openxc7.sh" ]; then
  set +u
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
  set -u
  export CHIPDB="$ARTIX7_CHIPDB/xc7a200tsbg484.bin"
fi

run_corner() {
  local seed=$1 p=$2 style=$3
  export IMPLEMENTATION_SEED="$seed"
  export P_SWEEP="$p"
  export STYLE_SWEEP="$style"
  echo "=== t32_logic_banked_v1 seed=$seed P=$p style=$style ==="
  bash "$ROOT/fpga/box_queue/run_storage_width.sh"
}

export -f run_corner
export ROOT IMPLEMENTATION_ATTEMPT S0_IMAGE_ID S0_EXPERIMENT_ID CLK_NS MEMCAP_KIB RECEIPT_DIR CHIPDB
export RECEIPT_FORCE_OVERWRITE STYLE_SWEEP

JOBLIST=$(mktemp)
trap 'rm -f "$JOBLIST"' EXIT
SEEDS=${SEEDS:-7 13 29}
for SEED in $SEEDS; do
  for P in $P_GRID; do
    for STYLE in init_p init_s logic_inferred dist bram free; do
      printf '%s %s %s\n' "$SEED" "$P" "$STYLE" >>"$JOBLIST"
    done
  done
done

echo "t32_logic_banked_v1: $(wc -l <"$JOBLIST") corners, PARALLEL_JOBS=$PARALLEL_JOBS"

if [ "$PARALLEL_JOBS" -gt 1 ] && command -v parallel >/dev/null 2>&1; then
  parallel --colsep ' ' --halt soon,fail=1 --jobs "$PARALLEL_JOBS" run_corner {1} {2} {3} :::: "$JOBLIST"
else
  while read -r seed p style; do
    run_corner "$seed" "$p" "$style" &
    while [ "$(jobs -r | wc -l)" -ge "$PARALLEL_JOBS" ]; do sleep 5; done
  done <"$JOBLIST"
  wait
fi
echo "Done. Receipts: results/p_storage_P*_*_t32_logic_banked_v1.json"