#!/usr/bin/env bash
# WP11: Vivado OOC for matched_v2 pre-acceptance candidate (WP02 a270789 generator).
# 10 cells: T16/PR16 x 5 families @ P8. Labels: measured_eda, vivado_timed.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"

WP02_SOURCE_COMMIT=${WP02_SOURCE_COMMIT:-a2707890601b85bfd9ed3d2ec113faa1e48fdaf1}
RELEASE_LABEL=${RELEASE_LABEL:-matched_v2_pre_acceptance_candidate}
GEN_ROOT=${MATCHED_V2_GEN_ROOT:-results/matched_v2/vivado/pre_acceptance_p8/gen}
RUN_LOG=${MATCHED_V2_VIVADO_LOG:-logs/vivado_matched_v2_p8}
RECEIPT=${MATCHED_V2_VIVADO_RECEIPT:-results/matched_v2/vivado/pre_acceptance_p8_vivado.json}

VIVADO=${VIVADO:-}
if ! command -v vivado >/dev/null 2>&1; then
  for cand in /home/ubuntu/Xilinx/*/Vivado/bin/vivado /home/ubuntu/Xilinx/Vivado/*/bin/vivado; do
    if [ -x "$cand" ]; then
      # shellcheck disable=SC1090
      source "$(dirname "$cand")/../settings64.sh"
      break
    fi
  done
fi
command -v vivado >/dev/null 2>&1 || { echo "vivado not on PATH" >&2; exit 127; }

mkdir -p "$GEN_ROOT" "$RUN_LOG" "$(dirname "$RECEIPT")"

FAMILIES=(bram lutram init_p init_s logic)
IMAGES=(t16 pr16)

for image in "${IMAGES[@]}"; do
  for family in "${FAMILIES[@]}"; do
    cell_dir=$GEN_ROOT/${image}_P8_${family}
    if [ ! -f "$cell_dir/synthesis_manifest.json" ]; then
      echo "=== generate $image P8 $family ==="
      python3 -m fpga.matched_v2.generator.generate \
        --image "$image" \
        --p 8 \
        --family "$family" \
        --out-dir "$cell_dir" \
        --source-commit "$WP02_SOURCE_COMMIT"
    fi
    log=$RUN_LOG/${image}_P8_${family}.log
    if find "$ROOT/runs/matched_v2_vivado" -maxdepth 1 -type d -name "${image}_P8_${family}_*" -exec test -f '{}/reports/util.rpt' \; -print -quit 2>/dev/null | grep -q .; then
      echo "skip vivado (util.rpt present) $image P8 $family"
      continue
    fi
    echo "=== vivado $image P8 $family ==="
    vivado -mode batch -source tools/vivado_matched_v2_impl.tcl \
      -tclargs "$cell_dir/synthesis_manifest.json" Default p8 \
      >"$log" 2>&1 || {
        echo "WARN: Vivado failed $image P8 $family (see $log)" >&2
      }
  done
done

python3 eval/matched_v2/vivado_receipt_p8.py \
  --gen-root "$GEN_ROOT" \
  --out "$RECEIPT" \
  --wp02-commit "$WP02_SOURCE_COMMIT" \
  --release-label "$RELEASE_LABEL"

echo "Wrote $RECEIPT"