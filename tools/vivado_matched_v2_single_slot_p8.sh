#!/usr/bin/env bash
# WP02 single-slot candidate @ 5ac4cf6: 20 P8 Vivado runs (tied + dynamic_ready).
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"

WP02_SLOT_SHA=${WP02_SLOT_SHA:-5ac4cf63f32954251e6b462a64df86587f4fdaa5}
RELEASE_LABEL=${RELEASE_LABEL:-matched_v2_single_slot_candidate}
GEN_TIED=${MATCHED_V2_GEN_TIED:-results/matched_v2/vivado/single_slot_p8/gen_tied}
GEN_DYN=${MATCHED_V2_GEN_DYN:-results/matched_v2/vivado/single_slot_p8/gen_dynamic_ready}
RUN_LOG=${MATCHED_V2_SLOT_LOG:-logs/vivado_matched_v2_single_slot_p8}
RECEIPT_TIED=${RECEIPT_TIED:-results/matched_v2/vivado/single_slot_p8_tied_vivado.json}
RECEIPT_DYN=${RECEIPT_DYN:-results/matched_v2/vivado/single_slot_p8_dynamic_vivado.json}
DELTA_JSON=${DELTA_JSON:-results/matched_v2/vivado/single_slot_p8_delta.json}

export WP02_SOURCE_COMMIT="$WP02_SLOT_SHA"
export MATCHED_V2_RELEASE_LABEL="$RELEASE_LABEL"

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

mkdir -p "$GEN_TIED" "$GEN_DYN" "$RUN_LOG" "$(dirname "$RECEIPT_TIED")"

FAMILIES=(bram lutram init_p init_s logic)
IMAGES=(t16 pr16)

run_variant() {
  local gen_root=$1
  local run_tag=$2
  local ooc_mode=$3
  local receipt=$4
  local stall=$5
  if [ "$stall" = 1 ]; then
    export MATCHED_V2_STALL_TIMING=1
  else
    unset MATCHED_V2_STALL_TIMING
  fi
  for image in "${IMAGES[@]}"; do
    for family in "${FAMILIES[@]}"; do
      cell_dir=$gen_root/${image}_P8_${family}
      if [ ! -f "$cell_dir/synthesis_manifest.json" ]; then
        echo "=== generate $image P8 $family ooc=$ooc_mode slot=$WP02_SLOT_SHA ==="
        python3 -m fpga.matched_v2.generator.generate \
          --image "$image" \
          --p 8 \
          --family "$family" \
          --out-dir "$cell_dir" \
          --source-commit "$WP02_SLOT_SHA" \
          --ooc-rsp-mode "$ooc_mode"
      fi
      log=$RUN_LOG/${run_tag}_${image}_P8_${family}.log
      if find "$ROOT/runs/matched_v2_vivado" -maxdepth 1 -type d -name "${image}_P8_${family}_${run_tag}_*" \
        -exec test -f '{}/reports/util.rpt' \; -print -quit 2>/dev/null | grep -q .; then
        echo "skip vivado $run_tag $image P8 $family"
        continue
      fi
      echo "=== vivado $run_tag $image P8 $family ==="
      vivado -mode batch -source tools/vivado_matched_v2_impl.tcl \
        -tclargs "$cell_dir/synthesis_manifest.json" Default "$run_tag" \
        >"$log" 2>&1 || echo "WARN: Vivado failed $run_tag $image P8 $family (see $log)" >&2
    done
  done
  python3 eval/matched_v2/vivado_receipt_p8.py \
    --gen-root "$gen_root" \
    --out "$receipt" \
    --wp02-commit "$WP02_SLOT_SHA" \
    --release-label "$RELEASE_LABEL" \
    --run-tag "$run_tag"
  echo "Wrote $receipt"
}

run_variant "$GEN_TIED" slot_p8_tied tied_high "$RECEIPT_TIED" 0
run_variant "$GEN_DYN" slot_p8_dyn dynamic_ready "$RECEIPT_DYN" 1

python3 eval/matched_v2/vivado_delta_single_slot_p8.py \
  --a270789 results/matched_v2/vivado/pre_acceptance_p8_vivado.json \
  --fix-1266-tied results/matched_v2/vivado/fix_candidate_p8_tied_vivado.json \
  --fix-1266-dynamic results/matched_v2/vivado/fix_candidate_p8_dynamic_vivado.json \
  --candidate-tied "$RECEIPT_TIED" \
  --candidate-dynamic "$RECEIPT_DYN" \
  --out "$DELTA_JSON"

echo "Delta: $DELTA_JSON"