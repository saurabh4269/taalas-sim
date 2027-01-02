#!/usr/bin/env bash
# Yosys/nextpnr/receipt from pre-filled $CELL_ATTEMPT_DIR/gen (WP09 synthetic).
set -euo pipefail
ROOT=${WORKTREE_ROOT:?}
COORDINATOR_ROOT=${COORDINATOR_ROOT:?}
CELL_ATTEMPT_DIR=${CELL_ATTEMPT_DIR:?}
PYTHON=${PYTHON:-python3}
cd "$ROOT"
GEN_DIR="$CELL_ATTEMPT_DIR/gen"
OUT="$CELL_ATTEMPT_DIR"
RECEIPT_DIR="$OUT/receipt_publish"
mkdir -p "$RECEIPT_DIR"
export RECEIPT_DIR
source "${OPENXC7_ENV:?}"
STYLE=${MATCHED_STYLE:-init_p}
case "$STYLE" in init_p) STYLE=init_p; MATCHED_FAMILY=init_p ;; esac
P=${P:?}
IMPLEMENTATION_SEED=${IMPLEMENTATION_SEED:-7}
IMPLEMENTATION_ATTEMPT=${IMPLEMENTATION_ATTEMPT:-matched_v2_intervention_v1}
S0_IMAGE_ID=${S0_IMAGE_ID:-T16}
CLK_NS=${CLK_NS:-10}
META="$GEN_DIR/cell_meta.json"
MANIFEST="$GEN_DIR/synthesis_manifest.json"
cp -f "$META" "$OUT/cell_meta.json"
cp -f "$MANIFEST" "$OUT/wp02_synthesis_manifest.json"
[ -n "${CANDIDATE_LABEL:-}" ] && printf '%s\n' "$CANDIDATE_LABEL" >"$OUT/candidate_label.txt"
(
  cd "$COORDINATOR_ROOT"
  "$PYTHON" -m fpga.matched_v2.generator.write_synth_ys --manifest "$MANIFEST" --out "$OUT/synth.ys"
)
TIME_WRAP=(/usr/bin/time -v)
run_timed() {
  local tlog=$1
  shift
  /usr/bin/time -v -o "$tlog" "$@"
}
set +e
run_timed "$OUT/yosys.time" yosys -l "$OUT/yosys.log" -s "$OUT/synth.ys"
YRC=$?
set -e
[ "$YRC" -eq 0 ] || exit "$YRC"
MACRO_TRITS=$("$PYTHON" -c "import json; print(json.load(open('$META'))['n_trits'])")
"$PYTHON" "$ROOT/fpga/box_queue/clock_manifest.py" \
  --template "$ROOT/fpga/constraints/p_storage_ooc.xdc" \
  --period-ns "$CLK_NS" \
  --out "$OUT/ooc.xdc"
FREQ_MHZ=$("$PYTHON" -c "print(1000.0/float('${CLK_NS%.*}'))")
set +e
run_timed "$OUT/nextpnr.time" nextpnr-xilinx \
  --xdc "$OUT/ooc.xdc" --freq "$FREQ_MHZ" --timing-allow-fail \
  --placer static --router router2 --seed "$IMPLEMENTATION_SEED" \
  --chipdb "$CHIPDB" --json "$OUT/netlist.json" \
  --write "$OUT/routed.json" --fasm "$OUT/routed.fasm" \
  >"$OUT/nextpnr.log" 2>&1
NPR=$?
set -e
OVER=null
[ -f "$OUT/routed.json" ] && OVER=$("$PYTHON" -c "import json; d=json.load(open('$OUT/routed.json')); print(d.get('overutilized','null'))" 2>/dev/null || echo null)
WO_ARGS=()
[ "$OVER" != "null" ] && [ -n "$OVER" ] && WO_ARGS=(--wire-overuse "$OVER")
PARTITION=$("$PYTHON" -c "from eval.s0_matrix import resolve_partition; print(resolve_partition(image_id='${S0_IMAGE_ID}', p=int('${P}')))")
export RECEIPT_FORCE_OVERWRITE=1
case "$MATCHED_FAMILY" in
  init_p) style=init_p ;;
  *) style=$MATCHED_FAMILY ;;
esac
receipt_dest=$("$PYTHON" -c "from fpga.p_storage.experiment_paths import receipt_path; from pathlib import Path; print(receipt_path(Path('$ROOT'), p=$P, style='$style', seed=$IMPLEMENTATION_SEED, attempt='$IMPLEMENTATION_ATTEMPT'))")
receipt_dest="$RECEIPT_DIR/$(basename "$receipt_dest")"
"$PYTHON" "$ROOT/fpga/p_storage/write_receipt.py" \
  --out-dir "$OUT" --dest "$receipt_dest" --style "$style" --p "$P" \
  --period-ns "$CLK_NS" --implementation-seed "$IMPLEMENTATION_SEED" \
  --image-id "$S0_IMAGE_ID" --partition "$PARTITION" --macro-trits "$MACRO_TRITS" \
  --experiment-id "matched_v2_intervention" \
  --synth-exit "$YRC" --nextpnr-exit "$NPR" \
  "${WO_ARGS[@]+"${WO_ARGS[@]}"}"
echo "$receipt_dest"
exit "$NPR"