#!/usr/bin/env bash
# Generate T16/T2 projection assets for Nexys fallback board builds.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
PYTHON=${PYTHON:-python3}
STORAGE=${STORAGE:-bram}
IMAGE=${IMAGE:-t16}
P=${P:-16}

case "$STORAGE" in
  bram|init_s) ;;
  *) echo "STORAGE must be bram or init_s" >&2; exit 2 ;;
esac
case "$IMAGE" in
  t16|t2) ;;
  *) echo "IMAGE must be t16 or t2" >&2; exit 2 ;;
esac

DEPTH=$("$PYTHON" -c "from fpga.p_storage.memory import image_n_trits; print(image_n_trits({'t16':'T16','t2':'T2'}['${IMAGE}']))")
ADDR_W=$("$PYTHON" -c "import math; d=int('${DEPTH}'); print(max(1, math.ceil(math.log2(d))))")

"$PYTHON" fpga/nexys_fallback/gen_golden.py --image "$IMAGE" --p "$P"
"$PYTHON" fpga/p_storage/emit.py --image "$IMAGE" --p "$P"

mkdir -p "$ROOT/fpga/gen/nexys_fallback" "$ROOT/fpga/gen/p_storage"
printf '`define WEIGHT_STORAGE_WORD_HEX "fpga/gen/p_storage/weight_words_P%s.hex"\n' "$P" \
  > "$ROOT/fpga/gen/p_storage/word_hex.svh"

# Yosys elaborates all modules in weight_storage_mem_p.sv; $readmemh paths must exist.
mkdir -p "$ROOT/runs/fpga" "$ROOT/fpga/sim"
SLICE_HEX="$ROOT/runs/fpga/weight_slice${DEPTH}.hex"
if [ -f "$ROOT/fpga/gen/p_storage/${IMAGE}_trits.hex" ]; then
  cp "$ROOT/fpga/gen/p_storage/${IMAGE}_trits.hex" "$SLICE_HEX"
elif [ -f "$ROOT/fpga/gen/weights.hex" ]; then
  head -n "$DEPTH" "$ROOT/fpga/gen/weights.hex" > "$SLICE_HEX"
else
  echo "missing weight trits for readmemh stub" >&2
  exit 1
fi
ln -sfn "$SLICE_HEX" "$ROOT/fpga/sim/weight_slice2048.hex"

case "$STORAGE" in
  bram) STYLE=2; BUILD_ID_HEX=FB160002 ;;
  init_s) STYLE=4; BUILD_ID_HEX=FB160004 ;;
esac

cat > "$ROOT/fpga/gen/nexys_fallback/build_params.env" <<EOF
export FB_STORAGE=${STORAGE}
export FB_IMAGE=${IMAGE}
export FB_P=${P}
export FB_DEPTH=${DEPTH}
export FB_ADDR_W=${ADDR_W}
export FB_STYLE=${STYLE}
export FB_BUILD_ID_HEX=${BUILD_ID_HEX}
EOF
echo "prepare: IMAGE=${IMAGE} P=${P} STORAGE=${STORAGE} DEPTH=${DEPTH}"