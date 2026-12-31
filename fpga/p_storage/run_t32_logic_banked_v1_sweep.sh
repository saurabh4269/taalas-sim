#!/usr/bin/env bash
# Post-hoc T32 LOGIC-only OOC cohort (ADR-103 banked ROM). NOT t32_clean_v1 blind scoring.
# Other five families stay on sealed t32_clean_v1 — banked emitter touches only logic_inferred RTL.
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
export STYLE_SWEEP="logic_inferred"
export P_SWEEP_FORCE=1
export P_GRID="4 8 16 32 64"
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

if [ -z "${PARALLEL_JOBS:-}" ]; then
  # LOGIC corners peak lower than INIT-P multi-bank tops on this VM.
  export T32_PEAK_RSS_KIB="${T32_LOGIC_PEAK_RSS_KIB:-2621440}"
  export T32_PARALLEL_JOBS_MAX="${T32_PARALLEL_JOBS_MAX:-6}"
  PARALLEL_JOBS=$(bash "$ROOT/fpga/p_storage/t32_parallel_jobs.sh" 2>/dev/null || echo 2)
fi
export PARALLEL_JOBS

run_corner() {
  local seed=$1 p=$2
  export IMPLEMENTATION_SEED="$seed"
  export P_SWEEP="$p"
  export STYLE_SWEEP="logic_inferred"
  echo "=== t32_logic_banked_v1 LOGIC seed=$seed P=$p ==="
  bash "$ROOT/fpga/box_queue/run_storage_width.sh"
}

export -f run_corner
export ROOT IMPLEMENTATION_ATTEMPT S0_IMAGE_ID S0_EXPERIMENT_ID CLK_NS MEMCAP_KIB RECEIPT_DIR CHIPDB
export RECEIPT_FORCE_OVERWRITE STYLE_SWEEP P_SWEEP_FORCE

JOBLIST=$(mktemp)
trap 'rm -f "$JOBLIST"' EXIT
SEEDS=${SEEDS:-7 13 29}
for SEED in $SEEDS; do
  for P in $P_GRID; do
    printf '%s %s\n' "$SEED" "$P" >>"$JOBLIST"
  done
done

echo "t32_logic_banked_v1 LOGIC-only: $(wc -l <"$JOBLIST") corners, PARALLEL_JOBS=$PARALLEL_JOBS"

if [ "$PARALLEL_JOBS" -gt 1 ] && command -v parallel >/dev/null 2>&1; then
  parallel --colsep ' ' --halt soon,fail=1 --jobs "$PARALLEL_JOBS" run_corner {1} {2} :::: "$JOBLIST"
else
  while read -r seed p; do
    run_corner "$seed" "$p" &
    while [ "$(jobs -r | wc -l)" -ge "$PARALLEL_JOBS" ]; do sleep 5; done
  done <"$JOBLIST"
  wait
fi
echo "Done. Receipts: results/p_storage_P*_logic_inferred_*_t32_logic_banked_v1.json"