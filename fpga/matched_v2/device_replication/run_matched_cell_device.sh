#!/usr/bin/env bash
# Isolated single-cell run using WP02 synthesis_manifest.json + cell_meta.json.
set -euo pipefail

ROOT=${WORKTREE_ROOT:?WORKTREE_ROOT required}
COORDINATOR_ROOT=${COORDINATOR_ROOT:-$ROOT}
cd "$ROOT"

PYTHON=${PYTHON:-python3}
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

GEN_DIR="$CELL_ATTEMPT_DIR/gen"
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
# openxc7 may set a repo-relative PYTHON; worktree cwd breaks that.
if [ ! -x "$PYTHON" ] 2>/dev/null && [ -x "$COORDINATOR_ROOT/$PYTHON" ]; then
  PYTHON="$COORDINATOR_ROOT/$PYTHON"
fi
if [ ! -x "$PYTHON" ] 2>/dev/null && [ -x "$COORDINATOR_ROOT/.venv/bin/python3" ]; then
  PYTHON="$COORDINATOR_ROOT/.venv/bin/python3"
fi
CHIPDB=${CHIPDB:-}
XDC_TEMPLATE="${XDC_TEMPLATE:-$COORDINATOR_ROOT/fpga/matched_v2/device_replication/constraints/p_storage_nexys_a7_ooc.xdc}"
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
(
  cd "$COORDINATOR_ROOT"
  "$PYTHON" -m fpga.matched_v2.generator.generate \
    --image "$MATCHED_IMAGE" \
    --p "$P" \
    --family "$MATCHED_FAMILY" \
    --out-dir "$GEN_DIR" \
    "${HEAD_ARG[@]}"
)

MANIFEST="$GEN_DIR/synthesis_manifest.json"
META="$GEN_DIR/cell_meta.json"
if [ ! -f "$MANIFEST" ] || [ ! -f "$META" ]; then
  echo "generator did not write synthesis_manifest.json / cell_meta.json" >&2
  exit 2
fi

cp -f "$META" "$OUT/cell_meta.json"
cp -f "$MANIFEST" "$OUT/wp02_synthesis_manifest.json"
"$PYTHON" "$COORDINATOR_ROOT/fpga/matched_v2/device_replication/patch_synth_manifest_worktree.py" "$MANIFEST"
if [ -n "$CANDIDATE_LABEL" ]; then
  printf '%s\n' "$CANDIDATE_LABEL" > "$OUT/candidate_label.txt"
fi

(
  cd "$COORDINATOR_ROOT"
  "$PYTHON" -m fpga.matched_v2.generator.write_synth_ys \
    --manifest "$MANIFEST" \
    --out "$OUT/synth.ys"
)

if ! command -v yosys >/dev/null 2>&1; then
  echo "yosys missing" >&2
  exit 127
fi

# Yosys resolves $readmemh paths relative to the cwd; hex lives under GEN_DIR.
set +e
(
  cd "$GEN_DIR"
  run_timed "$OUT/memory_cap" "$OUT/yosys.time" \
    yosys -l "$OUT/yosys.log" -s "$OUT/synth.ys"
)
YRC=$?
set -e
if [ "$YRC" -ne 0 ]; then
  exit "$YRC"
fi

# Legacy OOC datapath gate targets p_storage_* hierarchy; matched_v2 defers to WP05.
SKIP_VERIFY=${MATCHED_SKIP_LEGACY_VERIFY:-1}
MACRO_TRITS=$("$PYTHON" -c "import json; print(json.load(open('$META'))['n_trits'])")
if [ "$SKIP_VERIFY" = 0 ]; then
  if ! "$PYTHON" fpga/p_storage/verify_ooc_datapath.py \
    --style "$STYLE" --p "$P" --netlist "$OUT/netlist.json" --n-trits "$MACRO_TRITS"; then
    exit 3
  fi
fi

"$PYTHON" "$ROOT/fpga/box_queue/clock_manifest.py" \
  --template "$XDC_TEMPLATE" \
  --period-ns "$CLK_NS" \
  --out "$OUT/ooc.xdc"

if ! command -v nextpnr-xilinx >/dev/null || [ -z "$CHIPDB" ] || [ ! -f "$CHIPDB" ]; then
  echo "nextpnr-xilinx or CHIPDB missing" >&2
  exit 125
fi

set +e
run_timed "$OUT/memory_cap" "$OUT/nextpnr.time" \
  nextpnr-xilinx \
    --xdc "$OUT/ooc.xdc" \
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
# Receipt lands in worktree-local RECEIPT_DIR (attempt dir).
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

echo "$receipt_dest"
exit "$NPR"