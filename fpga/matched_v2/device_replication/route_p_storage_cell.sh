#!/usr/bin/env bash
# Route one P-storage OOC cell on the caller's CHIPDB (Nexys A7 XDC template).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$ROOT"
PYTHON=${PYTHON:-python3}
STYLE=${1:?style}
P=${2:?p}
IMAGE=${S0_IMAGE_ID:-T16}
SEED=${IMPLEMENTATION_SEED:-7}
ATTEMPT=${IMPLEMENTATION_ATTEMPT:-wp11_device}
CLK_NS=${CLK_NS:-10}
FREQ_MHZ=$("$PYTHON" -c "print(1000.0/float('${CLK_NS%.*}'))")
XDC_TEMPLATE="$ROOT/fpga/matched_v2/device_replication/constraints/p_storage_nexys_a7_ooc.xdc"
RECEIPT_DIR=${RECEIPT_DIR:-results/matched_v2/device_replication/qualification/historical_probe}
CHIPDB=${CHIPDB:?set CHIPDB}

case "$IMAGE" in
  T16) EMIT_IMAGE=t16 ;;
  PR16) EMIT_IMAGE=pr16 ;;
  T2) EMIT_IMAGE=t2 ;;
  *) echo "unsupported S0_IMAGE_ID=$IMAGE" >&2; exit 2 ;;
esac

export RECEIPT_DIR S0_IMAGE_ID=$IMAGE IMPLEMENTATION_SEED=$SEED IMPLEMENTATION_ATTEMPT=$ATTEMPT CLK_NS
READ_CMD="read_verilog -sv"
if yosys -q -p "help read_slang" >/dev/null 2>&1; then
  READ_CMD="read_slang"
fi

"$PYTHON" fpga/p_storage/emit.py --image "$EMIT_IMAGE" --p "$P"
MACRO_TRITS=$("$PYTHON" -c "from fpga.p_storage.memory import image_n_trits; print(image_n_trits('$IMAGE'))")
TRITS_SRC=fpga/gen/p_storage/${EMIT_IMAGE}_trits.hex
mkdir -p runs/fpga fpga/sim
cp -f "$TRITS_SRC" "runs/fpga/weight_slice${MACRO_TRITS}.hex"
ln -sfn "$ROOT/runs/fpga/weight_slice${MACRO_TRITS}.hex" "fpga/sim/weight_slice${MACRO_TRITS}.hex"
ln -sfn "$ROOT/runs/fpga/weight_slice${MACRO_TRITS}.hex" fpga/sim/weight_slice2048.hex

OUT=$("$PYTHON" -c "from fpga.p_storage.experiment_paths import run_dir; from pathlib import Path; print(run_dir(Path('$ROOT'), p=$P, style='$STYLE', seed=$SEED, attempt='$ATTEMPT'))")
mkdir -p "$OUT"
"$PYTHON" fpga/box_queue/clock_manifest.py --template "$XDC_TEMPLATE" --period-ns "$CLK_NS" --out "$OUT/ooc.xdc"
TOP="p_storage_${STYLE}_P${P}"
printf '`define WEIGHT_STORAGE_WORD_HEX "fpga/gen/p_storage/weight_words_P%s.hex"\n' "$P" > "$OUT/word_hex.svh"
WORD_HEX_INC=""
case "$STYLE" in
  bram|dist|logic_inferred) WORD_HEX_INC="$OUT" ;;
esac
WH_INC_ARGS=()
if [ -n "$WORD_HEX_INC" ]; then WH_INC_ARGS=(--word-hex-inc "$WORD_HEX_INC"); fi
SLANG_TOP=""
if [ "$READ_CMD" = read_slang ]; then SLANG_TOP="--top ${TOP}"; fi
"$PYTHON" fpga/p_storage/write_synth_ys.py --style "$STYLE" --p "$P" --out "$OUT/synth.ys" \
  --read-cmd "$READ_CMD" --slang-top "$SLANG_TOP" --top "$TOP" "${WH_INC_ARGS[@]}"
yosys -l "$OUT/yosys.log" -s "$OUT/synth.ys"
"$PYTHON" fpga/p_storage/verify_ooc_datapath.py --style "$STYLE" --p "$P" --netlist "$OUT/netlist.json" --n-trits "$MACRO_TRITS"
PART_FOR_P=$("$PYTHON" -c "from eval.s0_matrix import resolve_partition; print(resolve_partition(image_id='$IMAGE', p=int('$P')))")
set +e
nextpnr-xilinx --xdc "$OUT/ooc.xdc" --freq "$FREQ_MHZ" --timing-allow-fail --placer static --router router2 \
  --seed "$SEED" --chipdb "$CHIPDB" --json "$OUT/netlist.json" --write "$OUT/routed.json" --fasm "$OUT/routed.fasm" \
  > "$OUT/nextpnr.log" 2>&1
NPR=$?
set -e
"$PYTHON" fpga/p_storage/write_receipt.py --out-dir "$OUT" --style "$STYLE" --p "$P" --period-ns "$CLK_NS" \
  --implementation-seed "$SEED" --image-id "$IMAGE" --partition "$PART_FOR_P" --macro-trits "$MACRO_TRITS" \
  --experiment-id E01 --synth-exit 0 --nextpnr-exit "$NPR" --force-overwrite \
  --dest "$("$PYTHON" -c "from fpga.p_storage.experiment_paths import receipt_path; from pathlib import Path; print(receipt_path(Path('$ROOT'), p=$P, style='$STYLE', seed=$SEED, attempt='$ATTEMPT'))")"
exit "$NPR"