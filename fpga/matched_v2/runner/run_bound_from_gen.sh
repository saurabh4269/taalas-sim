#!/usr/bin/env bash
# Yosys/nextpnr/receipt with bound resolved_sources from pre-filled $CELL_ATTEMPT_DIR/gen (WP09).
set -euo pipefail

ROOT=${WORKTREE_ROOT:?WORKTREE_ROOT required}
COORDINATOR_ROOT=${COORDINATOR_ROOT:-$ROOT}
CELL_ATTEMPT_DIR=${CELL_ATTEMPT_DIR:?CELL_ATTEMPT_DIR required}
PYTHON=${PYTHON:-python3}
cd "$ROOT"
export PYTHONPATH="${COORDINATOR_ROOT}${PYTHONPATH:+:$PYTHONPATH}"
coord() { ( cd "$COORDINATOR_ROOT" && "$PYTHON" "$@" ); }

GEN_DIR="${GEN_DIR:-$CELL_ATTEMPT_DIR/gen}"
OUT="$CELL_ATTEMPT_DIR"
RECEIPT_DIR="$OUT/receipt_publish"
mkdir -p "$RECEIPT_DIR"
export RECEIPT_DIR

MATCHED_FAMILY=${MATCHED_FAMILY:?}
P=${P:?}
IMPLEMENTATION_SEED=${IMPLEMENTATION_SEED:-7}
IMPLEMENTATION_ATTEMPT=${IMPLEMENTATION_ATTEMPT:?}
S0_IMAGE_ID=${S0_IMAGE_ID:-T16}
CLK_NS=${CLK_NS:-10}
CANDIDATE_LABEL=${CANDIDATE_LABEL:-}

if [ -n "${OPENXC7_ENV:-}" ] && [ -f "$OPENXC7_ENV" ]; then
  # shellcheck disable=SC1091
  source "$OPENXC7_ENV"
fi
CHIPDB=${CHIPDB:?}
export PATH="/home/ubuntu/taalas-ws/yosys-nix/bin:${PATH:-}"

case "$MATCHED_FAMILY" in
  init_p) STYLE=init_p ;;
  *) STYLE=$MATCHED_FAMILY ;;
esac

MANIFEST="$GEN_DIR/synthesis_manifest.json"
META="$GEN_DIR/cell_meta.json"
cp -f "$META" "$OUT/cell_meta.json"
cp -f "$MANIFEST" "$OUT/wp02_synthesis_manifest.json"
[ -n "$CANDIDATE_LABEL" ] && printf '%s\n' "$CANDIDATE_LABEL" >"$OUT/candidate_label.txt"

coord -c "
from pathlib import Path
from fpga.matched_v2.runner.source_closure import assert_clean_tree
from fpga.matched_v2.runner.wp02_pin import assert_wp02_rtl_generator_tree_or_exit
assert_wp02_rtl_generator_tree_or_exit(Path('$ROOT'))
assert_clean_tree(Path('$ROOT'))
"

SYNTH_YS="$GEN_DIR/synth.ys"
OOC_XDC="$GEN_DIR/ooc.xdc"
XDC_TEMPLATE="$ROOT/fpga/constraints/p_storage_ooc.xdc"

coord -m fpga.matched_v2.generator.write_synth_ys --manifest "$MANIFEST" --out "$SYNTH_YS" --repo-root "$ROOT"

TIME_WRAP=(/usr/bin/time -v)
run_timed() {
  local tlog=$1
  shift
  /usr/bin/time -v -o "$tlog" "$@"
}

set +e
run_timed "$OUT/yosys.time" yosys -l "$OUT/yosys.log" -s "$SYNTH_YS"
YRC=$?
set -e
NETLIST_JSON="$GEN_DIR/netlist.json"
if [ "$YRC" -ne 0 ]; then
  coord -m fpga.matched_v2.runner.publish_gate --attempt-dir "$OUT" --yosys-exit "$YRC" --nextpnr-exit 127 --archive-on-fail
  exit "$YRC"
fi
[ -f "$NETLIST_JSON" ] || { coord -m fpga.matched_v2.runner.publish_gate --attempt-dir "$OUT" --yosys-exit 1 --nextpnr-exit 127 --archive-on-fail; exit 1; }
cp -f "$NETLIST_JSON" "$OUT/netlist.json"

coord -m fpga.matched_v2.runner.post_synth_gates \
  --attempt-dir "$OUT" \
  --gen-dir "$GEN_DIR" \
  --family "$MATCHED_FAMILY" \
  --p "$P" \
  --cell-meta "$META" \
  --out "$OUT/post_synth_gates.json" \
  --fail-fast

MACRO_TRITS=$("$PYTHON" -c "import json; print(json.load(open('$META'))['n_trits'])")
coord fpga/box_queue/clock_manifest.py --template "$XDC_TEMPLATE" --period-ns "$CLK_NS" --out "$OOC_XDC"
FREQ_MHZ=$("$PYTHON" -c "print(1000.0/float('${CLK_NS%.*}'))")

set +e
run_timed "$OUT/nextpnr.time" nextpnr-xilinx \
  --xdc "$OOC_XDC" --freq "$FREQ_MHZ" --timing-allow-fail \
  --placer static --router router2 --seed "$IMPLEMENTATION_SEED" \
  --chipdb "$CHIPDB" --json "$NETLIST_JSON" \
  --write "$OUT/routed.json" --fasm "$OUT/routed.fasm" \
  >"$OUT/nextpnr.log" 2>&1
NPR=$?
set -e

if ! coord -m fpga.matched_v2.runner.publish_gate --attempt-dir "$OUT" --yosys-exit "$YRC" --nextpnr-exit "$NPR" --archive-on-fail; then
  exit "$NPR"
fi

OVER=null
[ -f "$OUT/routed.json" ] && OVER=$("$PYTHON" -c "import json; d=json.load(open('$OUT/routed.json')); print(d.get('overutilized','null'))" 2>/dev/null || echo null)
WO_ARGS=()
[ "$OVER" != "null" ] && [ -n "$OVER" ] && WO_ARGS=(--wire-overuse "$OVER")

PARTITION=$(coord -c "from eval.s0_matrix import resolve_partition; print(resolve_partition(image_id='${S0_IMAGE_ID}', p=int('${P}')))")
export RECEIPT_FORCE_OVERWRITE=1
receipt_dest=$(coord -c "from fpga.p_storage.experiment_paths import receipt_path; from pathlib import Path; print(receipt_path(Path('$ROOT'), p=$P, style='$STYLE', seed=$IMPLEMENTATION_SEED, attempt='$IMPLEMENTATION_ATTEMPT'))")
receipt_dest="$RECEIPT_DIR/$(basename "$receipt_dest")"
rm -rf "$RECEIPT_DIR"
mkdir -p "$RECEIPT_DIR"

coord fpga/p_storage/write_receipt.py \
  --out-dir "$OUT" --dest "$receipt_dest" --style "$STYLE" --p "$P" \
  --period-ns "$CLK_NS" --implementation-seed "$IMPLEMENTATION_SEED" \
  --image-id "$S0_IMAGE_ID" --partition "$PARTITION" --macro-trits "$MACRO_TRITS" \
  --experiment-id "matched_v2_intervention" \
  --synth-exit "$YRC" --nextpnr-exit "$NPR" \
  "${WO_ARGS[@]+"${WO_ARGS[@]}"}"

GATES_JSON="$OUT/post_synth_gates.json"
coord -m fpga.matched_v2.runner.source_closure \
  --checkout-root "$ROOT" --gen-dir "$GEN_DIR" --manifest "$MANIFEST" \
  --synth-ys "$SYNTH_YS" --ooc-xdc "$OOC_XDC" --family "$MATCHED_FAMILY" --p "$P" \
  --gates-json "$GATES_JSON" --chipdb "$CHIPDB" --out "$OUT/resolved_sources.json"

coord -c "
from pathlib import Path
from fpga.matched_v2.runner.source_closure import attach_to_receipt
attach_to_receipt(Path('$receipt_dest'), __import__('json').loads(Path('$OUT/resolved_sources.json').read_text()))
"

coord -c "
from pathlib import Path
from eval.matched_v2.prospective.source_closure import validate_bound_core_receipt
import json, sys
doc = json.loads(Path('$receipt_dest').read_text())
issues = validate_bound_core_receipt(doc)
if issues:
    for i in issues: print(i, file=sys.stderr)
    sys.exit(4)
"

echo "$receipt_dest"
exit 0