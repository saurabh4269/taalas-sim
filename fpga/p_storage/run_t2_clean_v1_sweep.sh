#!/usr/bin/env bash
# S0 T2 six-family openXC7 OOC at P ∈ {4,8,16,32,64} for implementation seeds 13 and 29.
# Attempt id: t2_clean_v1 (calibration P∈{8,32,64}; holdout_width P∈{4,16} per S0 matrix).
# Usage:
#   fpga/p_storage/run_t2_clean_v1_sweep.sh
#   SEEDS="13" PARALLEL_JOBS=2 fpga/p_storage/run_t2_clean_v1_sweep.sh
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

export S0_IMAGE_ID=T2
unset S0_PARTITION
export S0_EXPERIMENT_ID=E01
export CLK_NS=10
export IMPLEMENTATION_ATTEMPT="${IMPLEMENTATION_ATTEMPT:-t2_clean_v1}"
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
  echo "=== T2 corner seed=$seed P=$p style=$style attempt=$IMPLEMENTATION_ATTEMPT ==="
  bash "$ROOT/fpga/box_queue/run_storage_width.sh"
}

export -f run_corner
export ROOT IMPLEMENTATION_ATTEMPT S0_IMAGE_ID S0_EXPERIMENT_ID CLK_NS MEMCAP_KIB
export RECEIPT_FORCE_OVERWRITE="${RECEIPT_FORCE_OVERWRITE:-}"

JOBLIST=$(mktemp)
trap 'rm -f "$JOBLIST"' EXIT
SEEDS=${SEEDS:-13 29}
for SEED in $SEEDS; do
  for P in 4 8 16 32 64; do
    for STYLE in init_p init_s logic_inferred dist bram free; do
      receipt="$ROOT/results/p_storage_P${P}_${STYLE}_s${SEED}_${IMPLEMENTATION_ATTEMPT}.json"
      if [ "$ALLOW_OVERWRITE" != 1 ] && [ -f "$receipt" ]; then
        if "$PYTHON" -c "import json,sys; d=json.load(open(sys.argv[1])); sys.exit(0 if d.get('route_completed') else 1)" "$receipt" 2>/dev/null; then
          continue
        fi
      fi
      printf '%s %s %s\n' "$SEED" "$P" "$STYLE" >>"$JOBLIST"
    done
  done
done

echo "T2 clean sweep: $(wc -l <"$JOBLIST") corners, PARALLEL_JOBS=$PARALLEL_JOBS attempt=$IMPLEMENTATION_ATTEMPT"

if command -v parallel >/dev/null 2>&1; then
  parallel --halt soon,fail=1 --jobs "$PARALLEL_JOBS" run_corner {1} {2} {3} :::: "$JOBLIST"
else
  while IFS= read -r line; do
    set -- $line
    while [ "$(jobs -rp | wc -l)" -ge "$PARALLEL_JOBS" ]; do
      wait -n
    done
    run_corner "$1" "$2" "$3" &
  done <"$JOBLIST"
  wait
fi

echo "T2 clean_v1 multi-seed sweep complete"