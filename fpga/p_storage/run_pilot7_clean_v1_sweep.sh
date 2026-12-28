#!/usr/bin/env bash
# Post-ADR-081 PILOT7 six-family OOC at P ∈ {8,16,32} for implementation seeds 13 and 29.
# Attempt id: pilot7_clean_v1 (immutable receipts; no overwrite unless --allow-overwrite).
# Usage:
#   fpga/p_storage/run_pilot7_clean_v1_sweep.sh
#   SEEDS="13" PARALLEL_JOBS=3 fpga/p_storage/run_pilot7_clean_v1_sweep.sh
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
PYTHON=${PYTHON:-python3}

ALLOW_OVERWRITE=0
while [ $# -gt 0 ]; do
  case "$1" in
    --allow-overwrite) ALLOW_OVERWRITE=1; shift ;;
    -h|--help)
      echo "Usage: $0 [--allow-overwrite]  (env: SEEDS, PARALLEL_JOBS, IMPLEMENTATION_ATTEMPT)" >&2
      exit 0
      ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done

if [ -f "$ROOT/env/openxc7.sh" ]; then
  set +u
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
  set -u
fi
YOSYS_NIX=${YOSYS_NIX:-/home/ubuntu/taalas-research/yosys-nix}
if [ -x "$YOSYS_NIX/bin/yosys" ]; then
  export PATH="$YOSYS_NIX/bin:$PATH"
fi
if [ -n "${ARTIX7_CHIPDB:-}" ] && [ -f "$ARTIX7_CHIPDB/xc7a200tsbg484.bin" ]; then
  export CHIPDB="$ARTIX7_CHIPDB/xc7a200tsbg484.bin"
fi

export S0_IMAGE_ID=PILOT7
export S0_PARTITION="${S0_PARTITION:-development}"
export S0_EXPERIMENT_ID=E01
export CLK_NS=10
export IMPLEMENTATION_ATTEMPT="${IMPLEMENTATION_ATTEMPT:-pilot7_clean_v1}"
export MEMCAP_KIB=${MEMCAP_KIB:-9437184}
export PARALLEL_JOBS=${PARALLEL_JOBS:-2}

if [ "$ALLOW_OVERWRITE" = 1 ]; then
  export RECEIPT_FORCE_OVERWRITE=1
else
  unset RECEIPT_FORCE_OVERWRITE
fi

run_corner() {
  local seed=$1 p=$2 style=$3
  export IMPLEMENTATION_SEED="$seed"
  export P_SWEEP_FORCE=1
  export P_SWEEP="$p"
  export STYLE_SWEEP="$style"
  echo "=== corner seed=$seed P=$p style=$style attempt=$IMPLEMENTATION_ATTEMPT ==="
  bash "$ROOT/fpga/box_queue/run_storage_width.sh"
}

export -f run_corner
export ROOT IMPLEMENTATION_ATTEMPT S0_IMAGE_ID S0_PARTITION S0_EXPERIMENT_ID CLK_NS MEMCAP_KIB
export RECEIPT_FORCE_OVERWRITE="${RECEIPT_FORCE_OVERWRITE:-}"

JOBLIST=$(mktemp)
trap 'rm -f "$JOBLIST"' EXIT
SEEDS=${SEEDS:-13 29}
for SEED in $SEEDS; do
  for P in 8 16 32; do
    for STYLE in init_p init_s logic_inferred dist bram free; do
      printf '%s %s %s\n' "$SEED" "$P" "$STYLE" >>"$JOBLIST"
    done
  done
done

echo "PILOT7 clean sweep: $(wc -l <"$JOBLIST") corners, PARALLEL_JOBS=$PARALLEL_JOBS attempt=$IMPLEMENTATION_ATTEMPT"

if command -v parallel >/dev/null 2>&1; then
  parallel --halt soon,fail=1 --jobs "$PARALLEL_JOBS" run_corner {1} {2} {3} :::: "$JOBLIST"
else
  # Fallback: batched background jobs
  while IFS= read -r line; do
  set -- $line
    while [ "$(jobs -rp | wc -l)" -ge "$PARALLEL_JOBS" ]; do
      wait -n
    done
    run_corner "$1" "$2" "$3" &
  done <"$JOBLIST"
  wait
fi

for SEED in $SEEDS; do
  "$PYTHON" "$ROOT/fpga/p_storage/pilot7_summary.py" \
    --seed "$SEED" \
    --attempt "$IMPLEMENTATION_ATTEMPT" \
    --out "$ROOT/results/pilot7_p8_ooc_summary_s${SEED}_${IMPLEMENTATION_ATTEMPT}.json" || true
done

echo "PILOT7 clean_v1 sweep complete"