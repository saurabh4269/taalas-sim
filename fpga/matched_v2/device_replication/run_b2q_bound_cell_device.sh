#!/usr/bin/env bash
# B2Q prospective target on XC7A100T: WP02 worktree + coordinator B2Q emit, bound closure.
set -euo pipefail

ROOT=${WORKTREE_ROOT:?WORKTREE_ROOT required}
COORDINATOR_ROOT=${COORDINATOR_ROOT:?COORDINATOR_ROOT required}
cd "$ROOT"

PYTHON=${PYTHON:-$COORDINATOR_ROOT/.venv/bin/python3}
export COORDINATOR_ROOT
export PYTHONPATH="${COORDINATOR_ROOT}${PYTHONPATH:+:$PYTHONPATH}"
coord() {
  ( cd "$COORDINATOR_ROOT" && "$PYTHON" "$@" )
}
CELL_ATTEMPT_DIR=${CELL_ATTEMPT_DIR:?CELL_ATTEMPT_DIR required}
CELL_ATTEMPT_DIR=$(cd "$CELL_ATTEMPT_DIR" && pwd)
SOURCE_GIT_SHA=${SOURCE_GIT_SHA:-0a5d4304530de95c5bf3864ae9bb1c7e67f97eea}
MATCHED_IMAGE=${MATCHED_IMAGE:-b2q}
MATCHED_FAMILY=${MATCHED_FAMILY:?MATCHED_FAMILY required}
P=${P:?P required}
IMPLEMENTATION_SEED=${IMPLEMENTATION_SEED:-7}
IMPLEMENTATION_ATTEMPT=${IMPLEMENTATION_ATTEMPT:-geometry_reuse_corrected_v1_P${P}_${MATCHED_FAMILY}_s${IMPLEMENTATION_SEED}}
S0_IMAGE_ID=${S0_IMAGE_ID:-B2Q}
CLK_NS=${CLK_NS:-10}
CANDIDATE_LABEL=${CANDIDATE_LABEL:-measured_eda / nextpnr_timed}

GEN_DIR="$ROOT/.matched_v2_gen/${IMPLEMENTATION_ATTEMPT}"
OUT="$CELL_ATTEMPT_DIR"
mkdir -p "$GEN_DIR" "$OUT"
RECEIPT_DIR="$OUT/receipt_publish"
mkdir -p "$RECEIPT_DIR"
export RECEIPT_DIR

MEMCAP_KIB=${MEMCAP_KIB:-9437184}
MEMCAP=("$COORDINATOR_ROOT/fpga/box_queue/run_memcap.sh" "$MEMCAP_KIB")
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
elif [ -f "$COORDINATOR_ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  source "$COORDINATOR_ROOT/env/openxc7.sh"
fi
if [ ! -x "$PYTHON" ] 2>/dev/null && [ -x "$COORDINATOR_ROOT/$PYTHON" ]; then
  PYTHON="$COORDINATOR_ROOT/$PYTHON"
fi
CHIPDB=${CHIPDB:-}
ROUTE_DEVICE=${ROUTE_DEVICE:-xc7a100t-csg324-1}
RECEIPT_DEVICE=${RECEIPT_DEVICE:-$ROUTE_DEVICE}
RECEIPT_SERIES_ID=${RECEIPT_SERIES_ID:-wp11_b2q_xc7a100t_csg324}
NEXYS_XDC_SRC="${DEVICE_XDC_TEMPLATE:-$COORDINATOR_ROOT/fpga/matched_v2/device_replication/constraints/p_storage_nexys_a7_ooc.xdc}"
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

rm -rf "$GEN_DIR"
mkdir -p "$GEN_DIR"
coord -c "
from pathlib import Path
from fpga.matched_v2.generator.emit_cell import emit_one_cell
emit_one_cell(
    image='b2q',
    p=int('$P'),
    family='$MATCHED_FAMILY',
    out_dir=Path('$GEN_DIR'),
    source_commit='$SOURCE_GIT_SHA',
    repo_root=Path('$ROOT'),
)
"

MANIFEST="$GEN_DIR/synthesis_manifest.json"
META="$GEN_DIR/cell_meta.json"
if [ ! -f "$MANIFEST" ] || [ ! -f "$META" ]; then
  echo "generator did not write synthesis_manifest.json / cell_meta.json" >&2
  exit 2
fi

coord -c "
from pathlib import Path
import json, sys
from eval.matched_v2.prospective.target_loaded_memory_gate import (
    t16_part_digests_for,
    validate_b2q_target_loaded_memory,
)
gen = Path('$GEN_DIR')
meta = json.loads((gen / 'cell_meta.json').read_text())
t16 = t16_part_digests_for(p=int('$P'), family='$MATCHED_FAMILY')
issues = validate_b2q_target_loaded_memory(
    gen_dir=gen, family='$MATCHED_FAMILY', p=int('$P'), cell_meta=meta, t16_reference_digests=t16,
)
if issues:
    for i in issues:
        print(i, file=sys.stderr)
    sys.exit(5)
"

cp -f "$META" "$OUT/cell_meta.json"
cp -f "$MANIFEST" "$OUT/wp02_synthesis_manifest.json"
if [ "$MATCHED_FAMILY" = "bram" ] || [ "$MATCHED_FAMILY" = "lutram" ]; then
  coord -c "
from pathlib import Path
from fpga.matched_v2.runner.source_closure import normalize_word_hex_svh
normalize_word_hex_svh(gen_dir=Path('$GEN_DIR'), checkout_root=Path('$ROOT'), p=int('$P'))
"
fi
printf '%s\n' "$CANDIDATE_LABEL" > "$OUT/candidate_label.txt"

coord -c "
from pathlib import Path
from fpga.matched_v2.runner.source_closure import assert_clean_tree
from fpga.matched_v2.runner.wp02_pin import assert_wp02_rtl_generator_tree_or_exit
assert_wp02_rtl_generator_tree_or_exit(Path('$ROOT'))
assert_clean_tree(Path('$ROOT'))
"

SYNTH_YS="$GEN_DIR/synth.ys"
OOC_XDC="$GEN_DIR/ooc.xdc"
XDC_TEMPLATE="$GEN_DIR/p_storage_nexys_a7_ooc.xdc"
cp -f "$NEXYS_XDC_SRC" "$XDC_TEMPLATE"

coord -m fpga.matched_v2.generator.write_synth_ys \
  --manifest "$MANIFEST" \
  --out "$SYNTH_YS" \
  --repo-root "$ROOT"

if ! command -v yosys >/dev/null 2>&1; then
  echo "yosys missing" >&2
  exit 127
fi

YOSYS_CWD="$ROOT"
if storage_uses=$(
  coord -c "
from pathlib import Path
from fpga.matched_v2.runner.source_closure import storage_readmemh_uses_gen_cwd_hex
print('gen' if storage_readmemh_uses_gen_cwd_hex(Path('$ROOT')) else 'root')
" 2>/dev/null
); then
  if [ "$storage_uses" = "gen" ] && { [ "$MATCHED_FAMILY" = "bram" ] || [ "$MATCHED_FAMILY" = "lutram" ]; }; then
    YOSYS_CWD="$GEN_DIR"
  fi
fi

set +e
run_timed "$OUT/memory_cap" "$OUT/yosys.time" \
  sh -c 'cd "$1" && yosys -l "$2" -s "$3"' _ "$YOSYS_CWD" "$OUT/yosys.log" "$SYNTH_YS"
YRC=$?
set -e
NETLIST_JSON="$GEN_DIR/netlist.json"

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

coord -m fpga.matched_v2.runner.post_synth_gates \
  --attempt-dir "$OUT" \
  --family "$MATCHED_FAMILY" \
  --cell-meta "$META" \
  --out "$OUT/post_synth_gates.json" \
  --fail-fast

MACRO_TRITS=$("$PYTHON" -c "import json; print(json.load(open('$META'))['n_trits'])")

coord fpga/box_queue/clock_manifest.py \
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
    --json "$NETLIST_JSON" \
    --write "$OUT/routed.json" \
    --fasm "$OUT/routed.fasm" \
    > "$OUT/nextpnr.log" 2>&1
NPR=$?
set -e

if ! coord -m fpga.matched_v2.runner.publish_gate \
  --attempt-dir "$OUT" \
  --yosys-exit "$YRC" \
  --nextpnr-exit "$NPR" \
  --archive-on-fail
then
  exit "$NPR"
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
  --experiment-id "geometry_reuse_corrected_v1" \
  --device "$RECEIPT_DEVICE" \
  --series-id "$RECEIPT_SERIES_ID" \
  --inputs-root "$ROOT" \
  --synth-exit "$YRC" \
  --nextpnr-exit "$NPR" \
  --force-overwrite \
  "${WO_ARGS[@]+"${WO_ARGS[@]}"}"

GATES_JSON="$OUT/post_synth_gates.json"
coord -m fpga.matched_v2.runner.source_closure \
  --checkout-root "$ROOT" \
  --gen-dir "$GEN_DIR" \
  --manifest "$MANIFEST" \
  --synth-ys "$SYNTH_YS" \
  --ooc-xdc "$OOC_XDC" \
  --constraint-template "$XDC_TEMPLATE" \
  --family "$MATCHED_FAMILY" \
  --p "$P" \
  --gates-json "$GATES_JSON" \
  --chipdb "$CHIPDB" \
  --out "$OUT/resolved_sources.json"

coord -c "
import json
from pathlib import Path
root = Path('$OUT/resolved_sources.json')
doc = json.loads(root.read_text())
doc['routing_device'] = '$RECEIPT_DEVICE'
log = Path('$OUT/nextpnr.log').read_text(errors='replace') if Path('$OUT/nextpnr.log').is_file() else ''
import re
m = re.search(r\"device '([^']+)'\", log)
if m:
    doc['nextpnr_device_from_log'] = m.group(1)
doc['nextpnr_chipdb_cli'] = '$CHIPDB'
root.write_text(json.dumps(doc, indent=2) + '\n')
"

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
    for i in issues:
        print(i, file=sys.stderr)
    sys.exit(4)
"

echo "$receipt_dest"
exit 0