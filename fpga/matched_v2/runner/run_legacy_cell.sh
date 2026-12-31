#!/usr/bin/env bash
# Isolated single-cell OOC implementation using production P-storage closure.
# Invoked from Python runner with env vars set; never writes shared fpga/gen/p_storage.
set -euo pipefail

ROOT=${WORKTREE_ROOT:?WORKTREE_ROOT required}
cd "$ROOT"

PYTHON=${PYTHON:-python3}
CELL_ATTEMPT_DIR=${CELL_ATTEMPT_DIR:?CELL_ATTEMPT_DIR required}
mkdir -p "$CELL_ATTEMPT_DIR"

S0_IMAGE_ID=${S0_IMAGE_ID:-PILOT7}
IMPLEMENTATION_SEED=${IMPLEMENTATION_SEED:-7}
IMPLEMENTATION_ATTEMPT=${IMPLEMENTATION_ATTEMPT:-matched_v2_v1}
P=${P:?P required}
STYLE=${STYLE:?STYLE required}
CLK_NS=${CLK_NS:-10}
RECEIPT_DIR=${RECEIPT_DIR:-$CELL_ATTEMPT_DIR/receipt_publish}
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

READ_CMD="read_verilog -sv"
if command -v yosys >/dev/null 2>&1 && yosys -q -p "help read_slang" >/dev/null 2>&1; then
  READ_CMD="read_slang"
fi

if [ -f "$ROOT/env/eda.sh" ]; then
  # shellcheck disable=SC1091
  source "$ROOT/env/eda.sh" 2>/dev/null || true
fi
SAVED_CHIPDB=${CHIPDB:-}
if [ -f "$ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
fi
if [ -n "$SAVED_CHIPDB" ] && [ -f "$SAVED_CHIPDB" ]; then
  export CHIPDB=$SAVED_CHIPDB
fi
CHIPDB=${CHIPDB:-}
XDC_TEMPLATE="$ROOT/fpga/constraints/p_storage_ooc.xdc"
FREQ_MHZ=$("$PYTHON" -c "print(1000.0/float('${CLK_NS%.*}'))")

EMIT_IMAGE=pilot7
case "${S0_IMAGE_ID}" in
  T2) EMIT_IMAGE=t2 ;;
  T16) EMIT_IMAGE=t16 ;;
  T32) EMIT_IMAGE=t32 ;;
  PR16) EMIT_IMAGE=pr16 ;;
esac

# Private emit into worktree gen/ (never parent checkout).
GEN_ROOT="$CELL_ATTEMPT_DIR/private_gen"
mkdir -p "$GEN_ROOT/p_storage"
rm -rf "$ROOT/fpga/gen/p_storage"
mkdir -p "$ROOT/fpga/gen"
ln -sfn "$GEN_ROOT/p_storage" "$ROOT/fpga/gen/p_storage"

"$PYTHON" "$ROOT/fpga/p_storage/emit.py" --image "$EMIT_IMAGE" --p "$P"

MACRO_TRITS=$("$PYTHON" -c "from fpga.p_storage.memory import image_n_trits; print(image_n_trits('${S0_IMAGE_ID}'))")
TRITS_SRC="$GEN_ROOT/p_storage/${EMIT_IMAGE}_trits.hex"
case "${S0_IMAGE_ID}" in
  T2) TRITS_SRC="$GEN_ROOT/p_storage/t2_trits.hex" ;;
  T16) TRITS_SRC="$GEN_ROOT/p_storage/t16_trits.hex" ;;
  T32) TRITS_SRC="$GEN_ROOT/p_storage/t32_trits.hex" ;;
  PR16) TRITS_SRC="$GEN_ROOT/p_storage/pr16_trits.hex" ;;
  PILOT7|M0) TRITS_SRC="$GEN_ROOT/p_storage/pilot7_trits.hex" ;;
esac

RUN_FPGA="$CELL_ATTEMPT_DIR/sim_weight"
mkdir -p "$RUN_FPGA"
cp -f "$TRITS_SRC" "$RUN_FPGA/weight_slice${MACRO_TRITS}.hex"
mkdir -p "$ROOT/fpga/sim"
ln -sfn "$RUN_FPGA/weight_slice${MACRO_TRITS}.hex" "$ROOT/fpga/sim/weight_slice${MACRO_TRITS}.hex"
ln -sfn "$RUN_FPGA/weight_slice${MACRO_TRITS}.hex" "$ROOT/fpga/sim/weight_slice2048.hex"

PARTITION=${S0_PARTITION:-development}
if [ -z "${S0_PARTITION:-}" ]; then
  PARTITION=$("$PYTHON" -c "from eval.s0_matrix import resolve_partition; print(resolve_partition(image_id='${S0_IMAGE_ID}', p=int('${P}')))")
fi

OUT="$CELL_ATTEMPT_DIR"
mkdir -p "$OUT"
rm -f "$OUT/memory_cap"

"$PYTHON" "$ROOT/fpga/box_queue/clock_manifest.py" \
  --template "$XDC_TEMPLATE" \
  --period-ns "$CLK_NS" \
  --out "$OUT/ooc.xdc"
XDC_OOC="$OUT/ooc.xdc"
TOP="p_storage_${STYLE}_P${P}"
if [ "$READ_CMD" = read_slang ]; then
  SLANG_TOP="--top ${TOP}"
else
  SLANG_TOP=""
fi
printf '`define WEIGHT_STORAGE_WORD_HEX "%s/weight_words_P%s.hex"\n' "$GEN_ROOT/p_storage" "$P" > "$OUT/word_hex.svh"
WORD_HEX_INC=""
case "$STYLE" in
  bram|dist|logic_inferred) WORD_HEX_INC="$OUT" ;;
esac
WH_INC_ARGS=()
if [ -n "$WORD_HEX_INC" ]; then
  WH_INC_ARGS=(--word-hex-inc "$WORD_HEX_INC")
fi
"$PYTHON" "$ROOT/fpga/p_storage/write_synth_ys.py" \
  --style "$STYLE" \
  --p "$P" \
  --out "$OUT/synth.ys" \
  --read-cmd "$READ_CMD" \
  --slang-top "$SLANG_TOP" \
  --top "$TOP" \
  "${WH_INC_ARGS[@]}"

if ! command -v yosys >/dev/null 2>&1; then
  echo "yosys missing; abort" >&2
  exit 127
fi

set +e
run_timed "$OUT/memory_cap" "$OUT/yosys.time" \
  yosys -l "$OUT/yosys.log" -s "$OUT/synth.ys"
YRC=$?
set -e
if [ "$YRC" -ne 0 ]; then
  exit "$YRC"
fi

if ! "$PYTHON" "$ROOT/fpga/p_storage/verify_ooc_datapath.py" \
  --style "$STYLE" --p "$P" --netlist "$OUT/netlist.json" --n-trits "$MACRO_TRITS"; then
  exit 3
fi

INIT_HEX_ARGS=()
case "${S0_IMAGE_ID}" in
  T2) INIT_HEX_ARGS=(--weights-hex "$GEN_ROOT/p_storage/t2_trits.hex") ;;
  T16) INIT_HEX_ARGS=(--weights-hex "$GEN_ROOT/p_storage/t16_trits.hex") ;;
  T32) INIT_HEX_ARGS=(--weights-hex "$GEN_ROOT/p_storage/t32_trits.hex") ;;
  PR16) INIT_HEX_ARGS=(--weights-hex "$GEN_ROOT/p_storage/pr16_trits.hex") ;;
esac
if [ "$STYLE" = init_p ] || [ "$STYLE" = init_s ] || [ "$STYLE" = lut ]; then
  if ! "$PYTHON" "$ROOT/fpga/p_storage/verify_ooc_init.py" \
    --style "$STYLE" --p "$P" --netlist "$OUT/netlist.json" --n-trits "$MACRO_TRITS" \
    "${INIT_HEX_ARGS[@]}"; then
    exit 4
  fi
fi

NPR=$YRC
if command -v nextpnr-xilinx >/dev/null && [ -n "$CHIPDB" ] && [ -f "$CHIPDB" ]; then
  set +e
  run_timed "$OUT/memory_cap" "$OUT/nextpnr.time" \
    nextpnr-xilinx \
      --xdc "$XDC_OOC" \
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
else
  echo "nextpnr-xilinx or CHIPDB missing" >&2
  exit 125
fi

OVER=null
if [ -f "$OUT/routed.json" ]; then
  OVER=$("$PYTHON" -c "import json; d=json.load(open('$OUT/routed.json')); print(d.get('overutilized', 'null'))" 2>/dev/null || echo null)
fi
WO_ARGS=()
if [ "$OVER" != "null" ] && [ -n "$OVER" ]; then
  WO_ARGS=(--wire-overuse "$OVER")
fi

receipt_dest=$("$PYTHON" -c "from fpga.p_storage.experiment_paths import receipt_path; from pathlib import Path; print(receipt_path(Path('$ROOT'), p=$P, style='$STYLE', seed=$IMPLEMENTATION_SEED, attempt='$IMPLEMENTATION_ATTEMPT'))")
export RECEIPT_FORCE_OVERWRITE=1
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
  --experiment-id "E01" \
  --synth-exit "$YRC" \
  --nextpnr-exit "$NPR" \
  "${WO_ARGS[@]+"${WO_ARGS[@]}"}"

echo "$receipt_dest"
exit "$NPR"