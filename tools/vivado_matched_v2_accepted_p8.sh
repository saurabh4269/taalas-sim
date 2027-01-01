#!/usr/bin/env bash
# WP02 accepted @ 0a5d430: 20 P8 Vivado OOC cells using acceptance generator (worktree).
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"

ACCEPT_SHA=${WP02_ACCEPT_SHA:-0a5d4304530de95c5bf3864ae9bb1c7e67f97eea}
WORKTREE=${WP02_ACCEPT_WORKTREE:-/tmp/wp02-accept-0a5d430}
RELEASE_LABEL=${RELEASE_LABEL:-matched_v2_accepted}
GEN_TIED=${MATCHED_V2_GEN_TIED:-results/matched_v2/vivado/accepted_p8/gen_tied}
GEN_DYN=${MATCHED_V2_GEN_DYN:-results/matched_v2/vivado/accepted_p8/gen_dynamic_ready}
RUN_LOG=${MATCHED_V2_ACCEPT_LOG:-logs/vivado_matched_v2_accepted_p8}
RECEIPT_TIED=${RECEIPT_TIED:-results/matched_v2/vivado/accepted_p8_tied_vivado.json}
RECEIPT_DYN=${RECEIPT_DYN:-results/matched_v2/vivado/accepted_p8_dynamic_vivado.json}

if [ ! -d "$WORKTREE" ]; then
  git worktree add -f "$WORKTREE" "$ACCEPT_SHA"
elif [ ! -f "$WORKTREE/.git" ] && [ ! -d "$WORKTREE/.git" ]; then
  echo "ERROR: $WORKTREE exists but is not a git worktree" >&2
  exit 1
fi

export MATCHED_V2_RELEASE_LABEL="$RELEASE_LABEL"
export WP02_SOURCE_COMMIT="$ACCEPT_SHA"
export MATCHED_V2_ACCEPT_RTL_DIR="$WORKTREE"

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

patch_dyn_manifest() {
  local cell_dir=$1
  python3 - "$cell_dir" <<'PY'
import json, sys
from pathlib import Path
cell = Path(sys.argv[1])
manifest_path = cell / "synthesis_manifest.json"
doc = json.loads(manifest_path.read_text())
family, p = doc["family"], doc["p"]
doc["ooc_top_module"] = f"matched_v2_{family}_P{p}_dynready"
manifest_path.write_text(json.dumps(doc, indent=2) + "\n")
PY
}

run_variant() {
  local gen_root=$1
  local run_tag=$2
  local dynamic=$3
  local receipt=$4
  if [ "$dynamic" = 1 ]; then
    export MATCHED_V2_STALL_TIMING=1
  else
    unset MATCHED_V2_STALL_TIMING
  fi
  for image in "${IMAGES[@]}"; do
    for family in "${FAMILIES[@]}"; do
      cell_dir=$gen_root/${image}_P8_${family}
      if [ ! -f "$cell_dir/synthesis_manifest.json" ]; then
        echo "=== generate (accept) $image P8 $family dyn=$dynamic ==="
        (cd "$WORKTREE" && python3 -m fpga.matched_v2.generator.generate \
          --image "$image" \
          --p 8 \
          --family "$family" \
          --out-dir "$ROOT/$cell_dir" \
          --source-commit "$ACCEPT_SHA")
        if [ "$dynamic" = 1 ]; then
          patch_dyn_manifest "$cell_dir"
        fi
      elif [ "$dynamic" = 1 ]; then
        patch_dyn_manifest "$cell_dir"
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
    --wp02-commit "$ACCEPT_SHA" \
    --release-label "$RELEASE_LABEL" \
    --run-tag "$run_tag"
  echo "Wrote $receipt"
}

run_variant "$GEN_DYN" accept_p8_dyn 1 "$RECEIPT_DYN"
python3 eval/matched_v2/stall_backpressure_per_family.py \
  --receipt "$RECEIPT_DYN" \
  --out results/matched_v2/vivado/accepted_p8_dynamic_stall_per_family.json
run_variant "$GEN_TIED" accept_p8_tied 0 "$RECEIPT_TIED"