#!/usr/bin/env bash
# E12 pilot: Vivado OOC for T2/T16 matched storage at P∈{8,32}, five families, seed-7 parity with openXC7.
# Labels: vivado_timed measured_eda (measurement_kind=vivado_postroute_sta).
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"

VIVADO=${VIVADO:-vivado}
IMAGES=${E12_IMAGES:-t2 t16}
P_LIST=${E12_P_WIDTHS:-8 32}
SEED=${IMPLEMENTATION_SEED:-7}
ATTEMPT_SUFFIX=${E12_OPENXC7_ATTEMPT:-clean_v1}
MANIFEST_DIR=${VIVADO_MANIFEST_DIR:-runs/vivado/manifests_e12}
REPORT_ROOT=${VIVADO_REPORT_ROOT:-runs/vivado/e12_ooc_runs}
LOG_DIR=${VIVADO_LOG_DIR:-logs/vivado_e12}

if ! command -v "$VIVADO" >/dev/null 2>&1; then
  echo "ERROR: Vivado not on PATH (set VIVADO or source /opt/Xilinx/.../settings64.sh)" >&2
  exit 127
fi

mkdir -p "$MANIFEST_DIR" "$REPORT_ROOT" "$LOG_DIR"

STORAGE_LIST=(INIT-P INIT-S LOGIC LUTRAM BRAM)
EMIT_STYLES=(init_p init_s logic_inferred dist bram)

emit_for_image() {
  local image=$1
  shift
  local p_args=()
  for p in "$@"; do p_args+=("$p"); done
  python3 fpga/p_storage/emit.py --image "$image" --p "${p_args[@]}" --styles "${EMIT_STYLES[@]}"
}

run_one() {
  local image_id=$1 storage=$2 p=$3
  local image_lc=${image_id,,}
  local slug=${storage,,}
  slug=${slug//-/}
  local manifest="$MANIFEST_DIR/ooc_${image_lc}_${slug}_P${p}.json"
  python3 fpga/vivado/generate_manifests.py write-ooc \
    --storage "$storage" --p "$p" --image "$image_id" \
  "$manifest"
  local log="$LOG_DIR/${image_lc}_${storage}_P${p}.log"
  local timef="$LOG_DIR/${image_lc}_${storage}_P${p}.time"
  echo "=== Vivado $image_id $storage P=$p ==="
  /usr/bin/time -v -o "$timef" \
    "$VIVADO" -mode batch -source fpga/vivado/run_manifest.tcl -tclargs "$manifest" \
    >"$log" 2>&1
}

for image in $IMAGES; do
  image_id=${image^^}
  case $image in
    t2) image_id=T2 ;;
    t16) image_id=T16 ;;
  esac
  emit_for_image "$image" $P_LIST
  for idx in "${!STORAGE_LIST[@]}"; do
    storage="${STORAGE_LIST[$idx]}"
    for p in $P_LIST; do
      run_one "$image_id" "$storage" "$p"
    done
  done
done

python3 eval/vivado_crosscheck.py \
  --images T2 T16 \
  --p-widths $P_LIST \
  --openxc7-attempt "t2_clean_v1" \
  --openxc7-attempt-t16 "t16_clean_v1" \
  --vivado-report-root "$ROOT/runs/vivado" \
  --out results/vivado_e12_crosscheck_summary.json

echo "Wrote results/vivado_e12_crosscheck_summary.json"