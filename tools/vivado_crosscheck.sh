#!/usr/bin/env bash
# WP11 historical Vivado cross-check: OOC P-storage on xc7a200tsbg484-1 vs openXC7 receipts.
# Labels: measured_eda, vivado_timed (post-route STA). Not board-measured.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"

VIVADO=${VIVADO:-}
if [ -z "$VIVADO" ]; then
  for cand in /home/ubuntu/Xilinx/*/Vivado/bin/vivado /home/ubuntu/Xilinx/Vivado/*/bin/vivado /opt/Xilinx/Vivado/*/bin/vivado /opt/Xilinx/*/Vivado/bin/vivado; do
    if [ -x "$cand" ]; then
      VIVADO=$cand
      # shellcheck disable=SC1090
      source "$(dirname "$cand")/../settings64.sh"
      break
    fi
  done
fi
if [ -z "$VIVADO" ] || ! command -v vivado >/dev/null 2>&1; then
  echo "ERROR: Vivado not installed or not on PATH" >&2
  exit 127
fi

echo "=== Vivado qualification ==="
vivado -version | head -3 | tee logs/vivado_crosscheck_version.txt

MANIFEST_DIR=${VIVADO_MANIFEST_DIR:-runs/vivado_crosscheck/manifests}
RUN_ROOT=${VIVADO_RUN_ROOT:-runs/vivado_crosscheck}
LOG_DIR=${VIVADO_LOG_DIR:-logs/vivado_crosscheck}
mkdir -p "$MANIFEST_DIR" "$RUN_ROOT" "$LOG_DIR"

qualify_trivial() {
  # OOC-only (no Digilent board_part DB in trimmed Standard install).
  python3 fpga/p_storage/emit.py --image t16 --p 8 --styles bram
  local manifest=$MANIFEST_DIR/ooc_t16_bram_P8.json
  python3 fpga/vivado/generate_manifests.py write-ooc --storage BRAM --p 8 --image T16 "$manifest"
  local log=$LOG_DIR/qual_t16_p8_bram_trivial.log
  echo "=== qualification: T16 P8 BRAM OOC (trivial workload) ==="
  vivado -mode batch -source tools/vivado_ooc_impl.tcl -tclargs "$manifest" Default qual_trivial >"$log" 2>&1
  if ! find "$ROOT/runs/vivado_crosscheck" -path '*qual_trivial*/reports/util.rpt' -print -quit 2>/dev/null | grep -q .; then
    echo "ERROR: trivial OOC qualification failed (see $log)" >&2
    tail -50 "$log" >&2
    exit 1
  fi
  echo "OK trivial T16 P8 BRAM OOC routed"
}

qualify_historical_cell() {
  # One paper cell: T16 P16 BRAM (openXC7 receipt seed 7).
  python3 fpga/p_storage/emit.py --image t16 --p 16 --styles bram
  local manifest=$MANIFEST_DIR/ooc_t16_bram_P16.json
  python3 fpga/vivado/generate_manifests.py write-ooc --storage BRAM --p 16 --image T16 "$manifest"
  local log=$LOG_DIR/qual_t16_p16_bram.log
  echo "=== qualification: T16 P16 BRAM OOC ==="
  vivado -mode batch -source tools/vivado_ooc_impl.tcl -tclargs "$manifest" Default qual_t16_p16_bram >"$log" 2>&1
  if ! find "$ROOT/runs/vivado_crosscheck" -path '*qual_t16_p16_bram*/reports/util.rpt' -print -quit 2>/dev/null | grep -q .; then
    echo "ERROR: T16 P16 BRAM qualification failed (see $log)" >&2
    tail -50 "$log" >&2
    exit 1
  fi
  echo "OK T16 P16 BRAM OOC routed"
}

run_historical_matrix() {
  local images=${CROSSCHECK_IMAGES:-T16 PR16}
  local p_list=${CROSSCHECK_P_WIDTHS:-16}
  local families=(INIT-P INIT-S LOGIC LUTRAM BRAM)
  if [ -n "${CROSSCHECK_FAMILIES:-}" ]; then
    # shellcheck disable=SC2206
    families=($CROSSCHECK_FAMILIES)
  fi
  local directives=(Default ExtraNetDelay_high SpreadLogic_high)

  for image in $images; do
    local emit_image=${image,,}
    for p in $p_list; do
      python3 fpga/p_storage/emit.py --image "$emit_image" --p "$p" \
        --styles init_p init_s logic_inferred dist bram
      for storage in "${families[@]}"; do
        local slug=${storage,,}
        slug=${slug//-/}
        local manifest=$MANIFEST_DIR/ooc_${emit_image}_${slug}_P${p}.json
        python3 fpga/vivado/generate_manifests.py write-ooc --storage "$storage" --p "$p" --image "$image" "$manifest"
        for idx in "${!directives[@]}"; do
          local directive=${directives[$idx]}
          local suffix="d${idx}"
          local log=$LOG_DIR/${emit_image}_${storage}_P${p}_${suffix}.log
          echo "=== Vivado $image $storage P=$p directive=$directive ==="
          if [ "${CROSSCHECK_FORCE:-0}" != 1 ]; then
            if find "$RUN_ROOT" -maxdepth 1 -type d -name "ooc_${emit_image}_${slug}_P${p}_${suffix}_*" \
              -exec test -f '{}/reports/util.rpt' \; -print -quit 2>/dev/null | grep -q .; then
              echo "skip existing ${image} ${storage} P${p} ${directive}"
              continue
            fi
          fi
          local run_dir=""
          if ! vivado -mode batch -source tools/vivado_ooc_impl.tcl -tclargs "$manifest" "$directive" "$suffix" >"$log" 2>&1; then
            echo "WARN: Vivado failed ${image} ${storage} P${p} ${directive} (see $log)" >&2
            run_dir=$(find "$RUN_ROOT" -maxdepth 1 -type d -name "ooc_${emit_image}_${slug}_P${p}_${suffix}_*" 2>/dev/null | tail -1)
            python3 fpga/vivado/log_crosscheck_failure.py \
              --log "$log" --image "$image" --storage "$storage" --p "$p" --directive "$directive" \
              ${run_dir:+--run-dir "$run_dir"} || true
          fi
        done
      done
    done
  done
}

QUAL_ONLY=${VIVADO_QUAL_ONLY:-0}
if [ "$QUAL_ONLY" = 1 ]; then
  qualify_trivial
  qualify_historical_cell
  exit 0
fi

if [ "${VIVADO_SKIP_QUALIFY:-0}" != 1 ]; then
  qualify_trivial
  qualify_historical_cell
fi

if [ "${VIVADO_MATRIX_ONLY:-0}" != 1 ] || [ "${VIVADO_RUN_MATRIX:-1}" = 1 ]; then
  run_historical_matrix
fi

python3 eval/vivado_crosscheck_v1.py \
  --images ${CROSSCHECK_IMAGES:-T16 PR16} \
  --p-widths ${CROSSCHECK_P_WIDTHS:-16} \
  --vivado-runs-root "$RUN_ROOT" \
  --out results/vivado_crosscheck_v1.json

echo "Wrote results/vivado_crosscheck_v1.json"