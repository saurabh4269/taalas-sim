#!/usr/bin/env bash
# geometry_reuse_corrected_v1: B2Q b2_q target grid after frozen predictions seal (WP10 agent E).
# Grid: P∈{8,64} × five families × seeds 7/13/29 → 30 corners per seed batch.
# Usage:
#   SEEDS=7 RECEIPT_DIR=results/matched_v2/prospective/runs/seed7 \
#     fpga/p_storage/run_geometry_reuse_corrected_sweep.sh
#   PARALLEL_JOBS=2 fpga/p_storage/run_geometry_reuse_corrected_sweep.sh
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
echo "INVALID: legacy p_storage B2Q driver quarantined (Codex audit PR #144 @ 1e7b2a8b)." >&2
echo "Use fpga/matched_v2/runner/run_prospective_b2q_cell.sh or run_geometry_reuse_corrected_bound_sweep.sh." >&2
exit 4
export PYTHON=${PYTHON:-python3}

PRED_SEAL="$ROOT/results/matched_v2/prospective/seals/geometry_reuse_corrected_v1_predictions.json"
PRED_SHA="$ROOT/results/matched_v2/prospective/seals/geometry_reuse_corrected_v1_predictions.sha256"
PROTO="$ROOT/results/matched_v2/prospective/seals/geometry_reuse_corrected_v1_protocol.json"
if [ ! -f "$PRED_SEAL" ] || [ ! -f "$PRED_SHA" ]; then
  echo "missing frozen predictions seal; run make geometry-reuse-corrected-predictions first" >&2
  exit 2
fi
if [ ! -f "$PROTO" ]; then
  echo "missing protocol seal $PROTO" >&2
  exit 2
fi
ACTUAL_SHA=$("$PYTHON" -c "import json; print(json.load(open('$PRED_SEAL'))['predictions_sha256'])")
PINNED_SHA=$(tr -d '[:space:]' <"$PRED_SHA")
if [ "$ACTUAL_SHA" != "$PINNED_SHA" ]; then
  echo "predictions sha256 mismatch (file vs .sha256 sidecar)" >&2
  exit 2
fi

export RECEIPT_DIR="${RECEIPT_DIR:-results/matched_v2/prospective/runs/seed7}"
export S0_IMAGE_ID=B2Q
export S0_PARTITION=holdout_content
export S0_EXPERIMENT_ID=E01
export CLK_NS=10
export IMPLEMENTATION_ATTEMPT="${IMPLEMENTATION_ATTEMPT:-geometry_reuse_corrected_v1}"
export MEMCAP_KIB=${MEMCAP_KIB:-9437184}
if [ -z "${PARALLEL_JOBS:-}" ]; then
  PARALLEL_JOBS=$(nproc 2>/dev/null || echo 2)
fi
export PARALLEL_JOBS

bash "$ROOT/fpga/cloud_nexys_toolchain_install.sh"

TAALAS_WS=${TAALAS_WS:-/home/ubuntu/taalas-ws}
export TAALAS_WS
if [ -f "$TAALAS_WS/openxc7-cloud.sh" ]; then
  set +u
  # shellcheck disable=SC1091
  source "$TAALAS_WS/openxc7-cloud.sh"
  set -u
else
  export YOSYS_NIX=${YOSYS_NIX:-$TAALAS_WS/yosys-nix}
  if [ -f "$ROOT/env/openxc7.sh" ]; then
    set +u
    # shellcheck disable=SC1091
    source "$ROOT/env/openxc7.sh"
    set -u
  fi
  if [ -x "$YOSYS_NIX/bin/yosys" ]; then
    export PATH="$ROOT/env/openxc7-bin:$YOSYS_NIX/bin:$PATH"
  fi
  if [ -n "${ARTIX7_CHIPDB:-}" ] && [ -f "$ARTIX7_CHIPDB/xc7a200tsbg484.bin" ]; then
    export CHIPDB="$ARTIX7_CHIPDB/xc7a200tsbg484.bin"
  fi
fi
if ! command -v yosys >/dev/null 2>&1; then
  echo "yosys not on PATH after openXC7 setup" >&2
  exit 127
fi

mkdir -p "$ROOT/$RECEIPT_DIR"

echo "=== Pre-emit B2Q P=8,64 (skip per-corner emit for parallel safety) ==="
"$PYTHON" fpga/p_storage/emit.py --image b2q --p 8 64
export SKIP_P_STORAGE_EMIT=1

run_corner() {
  local seed=$1 p=$2 style=$3
  export IMPLEMENTATION_SEED="$seed"
  export P_SWEEP_FORCE=1
  export P_SWEEP="$p"
  export STYLE_SWEEP="$style"
  echo "=== B2Q geometry_reuse_corrected corner seed=$seed P=$p style=$style attempt=$IMPLEMENTATION_ATTEMPT ==="
  bash "$ROOT/fpga/box_queue/run_storage_width.sh"
}

export -f run_corner
export ROOT IMPLEMENTATION_ATTEMPT S0_IMAGE_ID S0_PARTITION S0_EXPERIMENT_ID CLK_NS MEMCAP_KIB RECEIPT_DIR
export PATH YOSYS_NIX ARTIX7_CHIPDB CHIPDB PRJXRAY_DB_DIR PRJXRAY FASM PYTHONPATH NEXTPNR_XILINX_DIR PYTHON

JOBLIST=$(mktemp)
trap 'rm -f "$JOBLIST"' EXIT
SEEDS=${SEEDS:-7 13 29}
for SEED in $SEEDS; do
  for P in 8 64; do
    for STYLE in init_p init_s logic_inferred dist bram; do
      printf '%s %s %s\n' "$SEED" "$P" "$STYLE" >>"$JOBLIST"
    done
  done
done

echo "=== geometry_reuse_corrected_v1 sweep: $(wc -l <"$JOBLIST") corners, PARALLEL_JOBS=$PARALLEL_JOBS RECEIPT_DIR=$RECEIPT_DIR predictions_sha256=$ACTUAL_SHA ==="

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
echo "geometry_reuse_corrected_v1 sweep wall_s=$((SWEEP_END - SWEEP_START))"

python3 "$ROOT/fpga/p_storage/write_sealed_manifest.py" \
  --dir "$ROOT/$RECEIPT_DIR" \
  --attempt "$IMPLEMENTATION_ATTEMPT" \
  --image-id B2Q \
  --preregistered-manifest "$PRED_SEAL"