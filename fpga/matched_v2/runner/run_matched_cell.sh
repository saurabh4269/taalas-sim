#!/usr/bin/env bash
# Isolated single-cell run using WP02 synthesis_manifest.json + bound resolved_sources.
set -euo pipefail

ROOT=${WORKTREE_ROOT:?WORKTREE_ROOT required}
COORDINATOR_ROOT=${COORDINATOR_ROOT:-$ROOT}
cd "$ROOT"

# Coordinator generator may emit RTL that expects current fpga/p_storage (WP02 worktree pin is older).
if [ "$COORDINATOR_ROOT" != "$ROOT" ] && [ -d "$COORDINATOR_ROOT/fpga/p_storage" ]; then
  mkdir -p "$ROOT/fpga"
  rm -rf "$ROOT/fpga/p_storage"
  cp -a "$COORDINATOR_ROOT/fpga/p_storage" "$ROOT/fpga/p_storage"
fi

PYTHON=${PYTHON:-python3}
if [ -x "${COORDINATOR_ROOT:-$ROOT}/.venv/bin/python" ]; then
  PYTHON="${COORDINATOR_ROOT:-$ROOT}/.venv/bin/python"
fi
export COORDINATOR_ROOT
export PYTHON
export PYTHONPATH="${COORDINATOR_ROOT}${PYTHONPATH:+:$PYTHONPATH}"
coord() {
  ( cd "$COORDINATOR_ROOT" && "$PYTHON" "$@" )
}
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
export MATCHED_V2_RUNNER_RUN_ID="${IMPLEMENTATION_ATTEMPT}"
export MATCHED_V2_GENERATOR_COMMIT="$(coord -c 'import subprocess; print(subprocess.check_output([\"git\",\"rev-parse\",\"HEAD\"], text=True).strip())' 2>/dev/null || true)"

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
# fpga/constraints/p_storage_ooc.xdc is Nexys Video (SBG484); package chipdb must match.
if [ -n "${ARTIX7_CHIPDB:-}" ] && [ -f "$ARTIX7_CHIPDB/xc7a200tsbg484.bin" ]; then
  export CHIPDB="$ARTIX7_CHIPDB/xc7a200tsbg484.bin"
elif [ -n "${ARTIX7_CHIPDB:-}" ] && [ -f "$ARTIX7_CHIPDB/xc7a200tsbg484-1.bin" ]; then
  export CHIPDB="$ARTIX7_CHIPDB/xc7a200tsbg484-1.bin"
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

GEN_EXTRA=()
if [ -n "${MATCHED_SCHEDULED_CODES_FILE:-}" ]; then
  GEN_EXTRA+=(--scheduled-codes-file "$MATCHED_SCHEDULED_CODES_FILE")
fi
if [ -n "${MATCHED_INTERVENTION_VARIANT:-}" ]; then
  GEN_EXTRA+=(--intervention-variant "$MATCHED_INTERVENTION_VARIANT")
fi
if [ -n "${MATCHED_IMAGE_CODES_FILE:-}" ]; then
  GEN_EXTRA+=(--image-codes-file "$MATCHED_IMAGE_CODES_FILE")
fi

if [ "${MATCHED_SKIP_GENERATE:-0}" = 1 ] && [ -f "$GEN_DIR/synthesis_manifest.json" ] && [ -f "$GEN_DIR/cell_meta.json" ]; then
  echo "MATCHED_SKIP_GENERATE=1: using prebuilt gen/" >&2
else
  (
    cd "$COORDINATOR_ROOT"
    PYTHONPATH="$COORDINATOR_ROOT${PYTHONPATH:+:$PYTHONPATH}" "$PYTHON" -m fpga.matched_v2.generator.generate \
      --image "$MATCHED_IMAGE" \
      --p "$P" \
      --family "$MATCHED_FAMILY" \
      --out-dir "$GEN_DIR" \
      "${HEAD_ARG[@]}" \
      "${GEN_EXTRA[@]+"${GEN_EXTRA[@]}"}"
  )
fi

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

# Legacy parallel runs left ephemeral weight_words*.hex at worktree root; remove before clean-tree gate.
rm -f "$ROOT/weight_words.hex" "$ROOT"/weight_words_P*.hex 2>/dev/null || true

if [ "${PROTOTYPE_RTL:-0}" = "1" ]; then
  coord -c "
from pathlib import Path
from fpga.matched_v2.runner.source_closure import assert_clean_tree
from fpga.matched_v2.runner.wp02_pin import assert_prototype_rtl_generator_tree_or_exit
assert_prototype_rtl_generator_tree_or_exit(Path('$ROOT'))
assert_clean_tree(Path('$ROOT'))
"
else
  coord -c "
from pathlib import Path
from fpga.matched_v2.runner.source_closure import assert_clean_tree
from fpga.matched_v2.runner.wp02_pin import assert_wp02_rtl_generator_tree_or_exit
assert_wp02_rtl_generator_tree_or_exit(Path('$ROOT'))
assert_clean_tree(Path('$ROOT'))
"
fi

SYNTH_YS="$GEN_DIR/synth.ys"
OOC_XDC="$GEN_DIR/ooc.xdc"

coord -m fpga.matched_v2.generator.write_synth_ys \
  --manifest "$MANIFEST" \
  --out "$SYNTH_YS" \
  --repo-root "$ROOT"

if ! command -v yosys >/dev/null 2>&1; then
  echo "yosys missing" >&2
  exit 127
fi

YOSYS_CWD="$ROOT"
case "$MATCHED_FAMILY" in
  bram|lutram) YOSYS_CWD="$GEN_DIR" ;;
esac

set +e
run_timed "$OUT/memory_cap" "$OUT/yosys.time" \
  bash -c "cd \"${YOSYS_CWD}\" && yosys -l \"${OUT}/yosys.log\" -s \"${SYNTH_YS}\""
YRC=$?
set -e
NETLIST_JSON="$GEN_DIR/netlist.json"
if [ ! -f "$NETLIST_JSON" ] && [ -f "$ROOT/netlist.json" ]; then
  mv -f "$ROOT/netlist.json" "$NETLIST_JSON"
fi

if [ "$YRC" -ne 0 ]; then
  coord -m fpga.matched_v2.runner.publish_gate \
    --attempt-dir "$OUT" \
    --yosys-exit "$YRC" \
    --nextpnr-exit 127 \
    --archive-on-fail
  exit "$YRC"
fi
if [ ! -f "$NETLIST_JSON" ]; then
  echo "missing yosys netlist $NETLIST_JSON" >&2
  coord -m fpga.matched_v2.runner.publish_gate \
    --attempt-dir "$OUT" \
    --yosys-exit 1 \
    --nextpnr-exit 127 \
    --archive-on-fail
  exit 1
fi
cp -f "$NETLIST_JSON" "$OUT/netlist.json"

GATES_EXTRA=(--fail-fast)
DEG_BRAM_BOUNDARY=0
DEG_Z_BRAM_BOUNDARY_MODE=0
if [ "${MATCHED_V2_DEGENERATE_BRAM_BOUNDARY:-0}" = 1 ] \
  && [ "$S0_IMAGE_ID" = "MI2_DEG_Z" ] \
  && [ "$MATCHED_FAMILY" = "bram" ]; then
  GATES_EXTRA=()
  DEG_Z_BRAM_BOUNDARY_MODE=1
fi
GATES_CONTROL_ARG=()
if [ -n "${CONTROL_GEN_DIR:-}" ]; then
  GATES_CONTROL_ARG=(--control-gen-dir "$CONTROL_GEN_DIR")
fi
if [ "$DEG_Z_BRAM_BOUNDARY_MODE" = 1 ]; then
  coord -m fpga.matched_v2.runner.post_synth_gates \
    --attempt-dir "$OUT" \
    --gen-dir "$GEN_DIR" \
    "${GATES_CONTROL_ARG[@]+"${GATES_CONTROL_ARG[@]}"}" \
    --family "$MATCHED_FAMILY" \
    --p "$P" \
    --cell-meta "$META" \
    --out "$OUT/post_synth_gates.json" \
    "${GATES_EXTRA[@]}" || true
else
  coord -m fpga.matched_v2.runner.post_synth_gates \
    --attempt-dir "$OUT" \
    --gen-dir "$GEN_DIR" \
    "${GATES_CONTROL_ARG[@]+"${GATES_CONTROL_ARG[@]}"}" \
    --family "$MATCHED_FAMILY" \
    --p "$P" \
    --cell-meta "$META" \
    --out "$OUT/post_synth_gates.json" \
    "${GATES_EXTRA[@]}"
fi

if [ "${MATCHED_V2_DEGENERATE_BRAM_BOUNDARY:-0}" = 1 ] \
  && [ "$S0_IMAGE_ID" = "MI2_DEG_Z" ] \
  && [ "$MATCHED_FAMILY" = "bram" ]; then
  if coord -c "
import json, sys
g = json.load(open('$OUT/post_synth_gates.json'))
fpc = g.get('family_primitive_check') or {}
ok = (
    fpc.get('family') == 'bram'
    and int(fpc.get('ramb36') or 0) == 0
    and int(fpc.get('ramb18') or 0) == 0
    and not fpc.get('passed')
)
sys.exit(0 if ok else 1)
"; then
    DEG_BRAM_BOUNDARY=1
  else
    echo "degenerate BRAM boundary: post_synth_gates do not match constant-fold pattern" >&2
    exit 1
  fi
elif [ "${#GATES_EXTRA[@]}" -eq 0 ]; then
  coord -c "
import json, sys
g = json.load(open('$OUT/post_synth_gates.json'))
sys.exit(0 if g.get('passed') else 1)
" || exit 1
fi

MACRO_TRITS=$("$PYTHON" -c "import json; print(json.load(open('$META'))['n_trits'])")

coord fpga/box_queue/clock_manifest.py \
  --template "$XDC_TEMPLATE" \
  --period-ns "$CLK_NS" \
  --out "$OOC_XDC"

if [ "$DEG_BRAM_BOUNDARY" = 1 ]; then
  printf '%s\n' \
    "prospective_multi_image_v2: MI2_DEG_Z BRAM yosys boundary (nextpnr skipped)" \
    "Info: Using uarch 'xc7a200t' for device 'xc7a200tsbg484'" \
    "nextpnr not run (yosys RAMB18/RAMB36 constant-fold boundary)" \
    > "$OUT/nextpnr.log"
  NPR=125
else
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
    --json "$NETLIST_JSON" \
    --write "$OUT/routed.json" \
    --fasm "$OUT/routed.fasm" \
    > "$OUT/nextpnr.log" 2>&1
NPR=$?
set -e
fi

if [ "$DEG_BRAM_BOUNDARY" != 1 ]; then
  if ! coord -m fpga.matched_v2.runner.publish_gate \
    --attempt-dir "$OUT" \
    --yosys-exit "$YRC" \
    --nextpnr-exit "$NPR" \
    --archive-on-fail
  then
    exit "$NPR"
  fi
fi

OVER=null
if [ -f "$OUT/routed.json" ]; then
  OVER=$("$PYTHON" -c "import json; d=json.load(open('$OUT/routed.json')); print(d.get('overutilized', 'null'))" 2>/dev/null || echo null)
fi
WO_ARGS=()
if [ "$OVER" != "null" ] && [ -n "$OVER" ]; then
  WO_ARGS=(--wire-overuse "$OVER")
fi

PARTITION=$(coord -c "from eval.s0_matrix import resolve_partition; print(resolve_partition(image_id='${S0_IMAGE_ID}', p=int('${P}')))")
export RECEIPT_FORCE_OVERWRITE=1
receipt_dest=$(coord -c "from fpga.p_storage.experiment_paths import receipt_path; from pathlib import Path; print(receipt_path(Path('$ROOT'), p=$P, style='$STYLE', seed=$IMPLEMENTATION_SEED, attempt='$IMPLEMENTATION_ATTEMPT'))")
receipt_dest="$RECEIPT_DIR/$(basename "$receipt_dest")"

rm -rf "$RECEIPT_DIR"
mkdir -p "$RECEIPT_DIR"

coord fpga/p_storage/write_receipt.py \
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
SC_ARGS=()
if [ "${PROTOTYPE_RTL:-0}" = "1" ]; then
  SC_ARGS+=(--prototype-rtl)
fi
coord -m fpga.matched_v2.runner.source_closure \
  --checkout-root "$ROOT" \
  --gen-dir "$GEN_DIR" \
  --manifest "$MANIFEST" \
  --synth-ys "$SYNTH_YS" \
  --ooc-xdc "$OOC_XDC" \
  --family "$MATCHED_FAMILY" \
  --p "$P" \
  --gates-json "$GATES_JSON" \
  --chipdb "$CHIPDB" \
  --out "$OUT/resolved_sources.json" \
  "${SC_ARGS[@]}"

coord -c "
from pathlib import Path
from fpga.matched_v2.runner.source_closure import attach_to_receipt
attach_to_receipt(Path('$receipt_dest'), __import__('json').loads(Path('$OUT/resolved_sources.json').read_text()))
"

if [ "$DEG_BRAM_BOUNDARY" = 1 ]; then
  coord -c "
from pathlib import Path
import json
from eval.matched_v2.prospective_v2.boundary_receipt import annotate_yosys_boundary_receipt
gates = json.loads(Path('$GATES_JSON').read_text())
doc = json.loads(Path('$receipt_dest').read_text())
doc = annotate_yosys_boundary_receipt(doc, gates=gates, p=int('$P'))
Path('$receipt_dest').write_text(json.dumps(doc, indent=2) + '\n')
"
fi

if [ "${PROSPECTIVE_V2_PUBLISH:-0}" != 1 ]; then
  coord -c "
from pathlib import Path
import json, os, sys
from eval.matched_v2.prospective.source_closure import (
    PROTOTYPE_MATCHED_WEIGHT_UNIT_SHA256,
    WP02_PROTOTYPE_RTL_SHA,
    validate_bound_core_receipt,
)
doc = json.loads(Path('$receipt_dest').read_text())
pin = os.environ.get('WP02_PIN_SHA') or None
unit = os.environ.get('WP02_UNIT_SHA') or None
kwargs = {}
if pin == WP02_PROTOTYPE_RTL_SHA:
    kwargs['acceptance_sha'] = pin
    kwargs['matched_weight_unit_sha256'] = unit or PROTOTYPE_MATCHED_WEIGHT_UNIT_SHA256
issues = validate_bound_core_receipt(doc, **kwargs)
if issues:
    for i in issues:
        print(i, file=sys.stderr)
    sys.exit(4)
"
fi

echo "$receipt_dest"
exit 0