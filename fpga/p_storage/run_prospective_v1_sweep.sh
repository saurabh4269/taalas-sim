#!/usr/bin/env bash
# PR16 prospective_v1 openXC7 OOC: P=4,8,16,32,64 × six families; per implementation seed.
# Receipts under sealed/prospective_v1/seed{N}/ (attempt pr16_prospective_v1, partition holdout_content).
# Usage:
#   SEEDS=13 RECEIPT_DIR=sealed/prospective_v1/seed13 fpga/p_storage/run_prospective_v1_sweep.sh
#   PARALLEL_JOBS=2 fpga/p_storage/run_prospective_v1_sweep.sh
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
export PYTHON=${PYTHON:-$ROOT/.venv/bin/python}
if [ ! -x "$PYTHON" ]; then
  PYTHON=python3
fi

export RECEIPT_DIR="${RECEIPT_DIR:-sealed/prospective_v1/seed7}"
export S0_IMAGE_ID=PR16
export S0_PARTITION=holdout_content
export S0_EXPERIMENT_ID=E01
export CLK_NS=10
export IMPLEMENTATION_ATTEMPT="${IMPLEMENTATION_ATTEMPT:-pr16_prospective_v1}"
export MEMCAP_KIB=${MEMCAP_KIB:-9437184}
if [ -z "${PARALLEL_JOBS:-}" ]; then
  PARALLEL_JOBS=$(bash "$ROOT/fpga/p_storage/pr16_parallel_jobs.sh")
fi
export PARALLEL_JOBS

bash "$ROOT/fpga/cloud_nexys_toolchain_install.sh"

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

mkdir -p "$ROOT/$RECEIPT_DIR"

run_corner() {
  local seed=$1 p=$2 style=$3
  export IMPLEMENTATION_SEED="$seed"
  export P_SWEEP_FORCE=1
  export P_SWEEP="$p"
  export STYLE_SWEEP="$style"
  echo "=== PR16 prospective corner seed=$seed P=$p style=$style attempt=$IMPLEMENTATION_ATTEMPT ==="
  bash "$ROOT/fpga/box_queue/run_storage_width.sh"
}

export -f run_corner
export ROOT IMPLEMENTATION_ATTEMPT S0_IMAGE_ID S0_PARTITION S0_EXPERIMENT_ID CLK_NS MEMCAP_KIB RECEIPT_DIR

JOBLIST=$(mktemp)
trap 'rm -f "$JOBLIST"' EXIT
SEEDS=${SEEDS:-13}
for SEED in $SEEDS; do
  for P in 4 8 16 32 64; do
    for STYLE in init_p init_s logic_inferred dist bram free; do
      printf '%s %s %s\n' "$SEED" "$P" "$STYLE" >>"$JOBLIST"
    done
  done
done

echo "=== PR16 prospective_v1 sweep: $(wc -l <"$JOBLIST") corners, PARALLEL_JOBS=$PARALLEL_JOBS RECEIPT_DIR=$RECEIPT_DIR ==="

SWEEP_START=$(date +%s)
if [ "$PARALLEL_JOBS" -gt 1 ] && command -v parallel >/dev/null 2>&1; then
  parallel --colsep ' ' --halt soon,fail=1 --jobs "$PARALLEL_JOBS" run_corner {1} {2} {3} :::: "$JOBLIST"
else
  while read -r seed p style; do
    [ -z "${seed:-}" ] && continue
    while [ "$(jobs -rp | wc -l)" -ge "$PARALLEL_JOBS" ]; do
      wait -n
    done
    run_corner "$seed" "$p" "$style" &
  done <"$JOBLIST"
  wait
fi
SWEEP_END=$(date +%s)
echo "PR16 prospective_v1 sweep wall_s=$((SWEEP_END - SWEEP_START))"

PREREG_MANIFEST="$ROOT/paper/track_c/preregistered/prospective_v1/manifest.json"
python3 "$ROOT/fpga/p_storage/write_sealed_manifest.py" \
  --dir "$ROOT/$RECEIPT_DIR" \
  --attempt "$IMPLEMENTATION_ATTEMPT" \
  --image-id PR16 \
  --preregistered-manifest "$PREREG_MANIFEST"