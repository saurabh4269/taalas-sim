#!/usr/bin/env bash
# Isolated single-cell run using WP02 synthesis_manifest.json + bound resolved_sources.
set -euo pipefail

ROOT=${WORKTREE_ROOT:?WORKTREE_ROOT required}
COORDINATOR_ROOT=${COORDINATOR_ROOT:-$ROOT}
cd "$ROOT"

PYTHON=${PYTHON:-python3}
export PYTHONPATH="${COORDINATOR_ROOT}${PYTHONPATH:+:$PYTHONPATH}"
CELL_ATTEMPT_DIR=${CELL_ATTEMPT_DIR:?CELL_ATTEMPT_DIR required}
CELL_ATTEMPT_DIR=$(cd "$CELL_ATTEMPT_DIR" && pwd)
SOURCE_GIT_SHA=${SOURCE_GIT_SHA:-}
MATCHED_IMAGE=${MATCHED_IMAGE:?MATCHED_IMAGE required t16|pr16}
MATCHED_FAMILY=${MATCHED_FAMILY:?MATCHED_FAMILY required}
P=${P:?P required}
IMPLEMENTATION_SEED=${IMPLEMENTATION_SEED:-7}
IMPLEMENTATION_ATTEMPT=${IMPLEMENTATION_ATTEMPT:-matched_v2_v1}
S0_IMAGE_ID=${S0_IMAGE_ID:-T16}
CLK_NS=${CLK_NS:-10}
CANDIDATE_LABEL=${CANDIDATE_LABEL:-}

GEN_DIR="$ROOT/.matched_v2_gen/${IMPLEMENTATION_ATTEMPT}"
OUT="$CELL_ATTEMPT_DIR"
mkdir -p "$GEN_DIR" "$OUT"
RECEIPT_DIR="$OUT/receipt_publish"
mkdir -p "$RECEIPT_DIR"
export RECEIPT_DIR

MEMCAP_KIB=${MEMCAP_KIB:-9437184}
MEMCAP=("$ROOT/fpga/box_queue/run_memcap.sh" "$MEMCAP_KIB")
TIME_WRAP=()
if command -v /usr/bin/time >/dev/null 2>&1; then
  TIME_WRAP=(/usr/bin/time -v)
elif command -v gtime >/dev/null 2>&1; then
  TIME_WRAP=(gtime -v)
fi
run_timed() {
  local stamp=$1 tlog=$2
  shift 2
  if [ "${#TIME_WRAP[@]}" -gt 0 ]; then
    MEMCAP_STAMP="$stamp" "${MEMCAP[@]}" "${TIME_WRAP[@]}" -o "$tlog" "$@"
  else
    MEMCAP_STAMP="$stamp" "${MEMCAP[@]}" "$@"
  fi
}

if [ -n "${OPENXC7_ENV:-}" ] && [ -f "$OPENXC7_ENV" ]; then
  # shellcheck disable=SC1091
  source "$OPENXC7_ENV"
elif [ -f "$ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
fi
CHIPDB=${CHIPDB:-}
XDC_TEMPLATE="$ROOT/fpga/constraints/p_storage_ooc.xdc"
FREQ_MHZ=$("$PYTHON" -c "print(1000.0/float('${CLK_NS%.*}'))")

case "$MATCHED_FAMILY" in
  bram) STYLE=bram ;;
  lutram) STYLE=dist ;;
  init_p) STYLE=init_p ;;
  init_s) STYLE=init_s ;;
  logic) STYLE=logic_inferred ;;
  *)
    echo "unknown MATCHED_FAMILY=$MATCHED_FAMILY" >&2
    exit 2
    ;;
esac

HEAD_ARG=()
if [ -n "$SOURCE_GIT_SHA" ]; then
  HEAD_ARG=(--source-commit "$SOURCE_GIT_SHA")
fi

"$PYTHON" -m fpga.matched_v2.generator.generate \
  --image "$MATCHED_IMAGE" \
  --p "$P" \
  --family "$MATCHED_FAMILY" \
  --out-dir "$GEN_DIR" \
  "${HEAD_ARG[@]}"

MANIFEST="$GEN_DIR/synthesis_manifest.json"
META="$GEN_DIR/cell_meta.json"
if [ ! -f "$MANIFEST" ] || [ ! -f "$META" ]; then
  echo "generator did not write synthesis_manifest.json / cell_meta.json" >&2
  exit 2
fi

cp -f "$META" "$OUT/cell_meta.json"
cp -f "$MANIFEST" "$OUT/wp02_synthesis_manifest.json"
if [ -n "$CANDIDATE_LABEL" ]; then
  printf '%s\n' "$CANDIDATE_LABEL" > "$OUT/candidate_label.txt"
fi

"$PYTHON" -c "from pathlib import Path; from fpga.matched_v2.runner.source_closure import assert_clean_tree; assert_clean_tree(Path('$ROOT'))"

SYNTH_YS="$GEN_DIR/synth.ys"
OOC_XDC="$GEN_DIR/ooc.xdc"

"$PYTHON" -m fpga.matched_v2.generator.write_synth_ys \
  --manifest "$MANIFEST" \
  --out "$SYNTH_YS" \
  --repo-root "$ROOT"

if ! command -v yosys >/dev/null 2>&1; then
  echo "yosys missing" >&2
  exit 127
fi

set +e
run_timed "$OUT/memory_cap" "$OUT/yosys.time" \
  yosys -l "$OUT/yosys.log" -s "$SYNTH_YS"
YRC=$?
set -e
if [ "$YRC" -ne 0 ]; then
  exit "$YRC"
fi

"$PYTHON" -m fpga.matched_v2.runner.post_synth_gates \
  --attempt-dir "$OUT" \
  --family "$MATCHED_FAMILY" \
  --cell-meta "$META" \
  --out "$OUT/post_synth_gates.json" \
  --fail-fast

MACRO_TRITS=$("$PYTHON" -c "import json; print(json.load(open('$META'))['n_trits'])")

"$PYTHON" "$ROOT/fpga/box_queue/clock_manifest.py" \
  --template "$XDC_TEMPLATE" \
  --period-ns "$CLK_NS" \
  --out "$OOC_XDC"

if ! command -v nextpnr-xilinx >/dev/null || [ -z "$CHIPDB" ] || [ ! -f "$CHIPDB" ]; then
  echo "nextpnr-xilinx or CHIPDB missing" >&2
  exit 125
fi

set +e
run_timed "$OUT/memory_cap" "$OUT/nextpnr.time" \
  nextpnr-xilinx \
    --xdc "$OOC_XDC" \
    --freq "$FREQ_MHZ" \
    --timing-allow-fail \
    --placer static \
    --router router2 \
    --seed "$IMPLEMENTATION_SEED" \
    --chipdb "$CHIPDB" \
    --json "$OUT/netlist.json" \
    --write "$OUT/routed.json" \
    --fasm "$OUT/routed.fasm" \
    > "$OUT/nextpnr.log" 2>&1
NPR=$?
set -e

OVER=null
if [ -f "$OUT/routed.json" ]; then
  OVER=$("$PYTHON" -c "import json; d=json.load(open('$OUT/routed.json')); print(d.get('overutilized', 'null'))" 2>/dev/null || echo null)
fi
WO_ARGS=()
if [ "$OVER" != "null" ] && [ -n "$OVER" ]; then
  WO_ARGS=(--wire-overuse "$OVER")
fi

PARTITION=$("$PYTHON" -c "from eval.s0_matrix import resolve_partition; print(resolve_partition(image_id='${S0_IMAGE_ID}', p=int('${P}')))")
export RECEIPT_FORCE_OVERWRITE=1
receipt_dest=$("$PYTHON" -c "from fpga.p_storage.experiment_paths import receipt_path; from pathlib import Path; print(receipt_path(Path('$ROOT'), p=$P, style='$STYLE', seed=$IMPLEMENTATION_SEED, attempt='$IMPLEMENTATION_ATTEMPT'))")
receipt_dest="$RECEIPT_DIR/$(basename "$receipt_dest")"

"$PYTHON" "$ROOT/fpga/p_storage/write_receipt.py" \
  --out-dir "$OUT" \
  --dest "$receipt_dest" \
  --style "$STYLE" \
  --p "$P" \
  --period-ns "$CLK_NS" \
  --implementation-seed "$IMPLEMENTATION_SEED" \
  --image-id "$S0_IMAGE_ID" \
  --partition "$PARTITION" \
  --macro-trits "$MACRO_TRITS" \
  --experiment-id "matched_v2" \
  --synth-exit "$YRC" \
  --nextpnr-exit "$NPR" \
  "${WO_ARGS[@]+"${WO_ARGS[@]}"}"

GATES_JSON="$OUT/post_synth_gates.json"
"$PYTHON" -m fpga.matched_v2.runner.source_closure \
  --checkout-root "$ROOT" \
  --gen-dir "$GEN_DIR" \
  --manifest "$MANIFEST" \
  --synth-ys "$SYNTH_YS" \
  --ooc-xdc "$OOC_XDC" \
  --family "$MATCHED_FAMILY" \
  --p "$P" \
  --gates-json "$GATES_JSON" \
  --chipdb "$CHIPDB" \
  --out "$OUT/resolved_sources.json"

"$PYTHON" -c "
from pathlib import Path
from fpga.matched_v2.runner.source_closure import attach_to_receipt
attach_to_receipt(Path('$receipt_dest'), __import__('json').loads(Path('$OUT/resolved_sources.json').read_text()))
"

"$PYTHON" -c "
from pathlib import Path
from eval.matched_v2.prospective.source_closure import validate_bound_resolved_sources
import json, sys
doc = json.loads(Path('$receipt_dest').read_text())
issues = validate_bound_resolved_sources(doc)
if issues:
    for i in issues:
        print(i, file=sys.stderr)
    sys.exit(4)
"

echo "$receipt_dest"
exit "$NPR"