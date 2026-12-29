#!/usr/bin/env bash
# T32 six-family openXC7 OOC: P=4,8,16,32,64; default seed 7 only (13/29 → sealed/t32_clean_v1/seed{N}/).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
export RECEIPT_DIR="${RECEIPT_DIR:-sealed/t32_clean_v1/seed7}"
export S0_IMAGE_ID=T32
unset S0_PARTITION
export S0_EXPERIMENT_ID=E01
export CLK_NS=10
export IMPLEMENTATION_ATTEMPT="${IMPLEMENTATION_ATTEMPT:-t32_clean_v1}"
export MEMCAP_KIB=${MEMCAP_KIB:-9437184}
if [ -z "${PARALLEL_JOBS:-}" ]; then
  PARALLEL_JOBS=$(bash "$ROOT/fpga/p_storage/t32_parallel_jobs.sh")
fi
export PARALLEL_JOBS

if [ "${T32_P_SWEEP_REDUCED:-0}" = 1 ]; then
  P_GRID="8 32 64"
  echo "T32 reduced P grid: $P_GRID"
else
  P_GRID="4 8 16 32 64"
fi
export P_SWEEP_FORCE=1
export STYLE_SWEEP="init_p init_s logic_inferred dist bram free"

bash "$ROOT/fpga/cloud_nexys_toolchain_install.sh" || true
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

ALLOW_OVERWRITE=0
while [ $# -gt 0 ]; do
  case "$1" in
    --allow-overwrite) ALLOW_OVERWRITE=1; shift ;;
    -h|--help)
      echo "Usage: $0 [--allow-overwrite]  (env: SEEDS default 7, PARALLEL_JOBS, RECEIPT_DIR, T32_P_SWEEP_REDUCED)" >&2
      exit 0
      ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done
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
  echo "=== T32 corner seed=$seed P=$p style=$style attempt=$IMPLEMENTATION_ATTEMPT ==="
  bash "$ROOT/fpga/box_queue/run_storage_width.sh"
}

export -f run_corner
export ROOT IMPLEMENTATION_ATTEMPT S0_IMAGE_ID S0_EXPERIMENT_ID CLK_NS MEMCAP_KIB RECEIPT_DIR
export RECEIPT_FORCE_OVERWRITE="${RECEIPT_FORCE_OVERWRITE:-}"

JOBLIST=$(mktemp)
trap 'rm -f "$JOBLIST"' EXIT
SEEDS=${SEEDS:-7}
for SEED in $SEEDS; do
  for P in $P_GRID; do
    for STYLE in init_p init_s logic_inferred dist bram free; do
      printf '%s %s %s\n' "$SEED" "$P" "$STYLE" >>"$JOBLIST"
    done
  done
done

echo "T32 clean sweep: $(wc -l <"$JOBLIST") corners, PARALLEL_JOBS=$PARALLEL_JOBS attempt=$IMPLEMENTATION_ATTEMPT"

if [ "$PARALLEL_JOBS" -gt 1 ] && command -v parallel >/dev/null 2>&1; then
  parallel --colsep ' ' --halt soon,fail=1 --jobs "$PARALLEL_JOBS" run_corner {1} {2} {3} :::: "$JOBLIST"
else
  # xargs -P when GNU parallel is not on PATH (cloud VM apt may lack the package).
  while read -r seed p style; do
    [ -z "${seed:-}" ] && continue
    printf '%s\0%s\0%s\0' "$seed" "$p" "$style"
  done <"$JOBLIST" | xargs -0 -P "$PARALLEL_JOBS" -n 3 bash -c 'run_corner "$1" "$2" "$3"' _
fi

python3 "$ROOT/fpga/p_storage/write_sealed_manifest.py" --dir "$ROOT/$RECEIPT_DIR"
