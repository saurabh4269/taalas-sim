#!/usr/bin/env bash
# CI-sized out-of-context Yosys synth for one P-storage tile (macro 0).
# Usage: fpga/p_storage/synth_smoke.sh [style] [P]
# Writes results/p_storage_smoke_{style}_P{P}.json
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
STYLE=${1:-lut}
P=${2:-1}
if [[ ! "$P" =~ ^[0-9]+$ ]]; then
  echo "bad P" >&2
  exit 2
fi
for s in lut dist bram const; do
  if [[ "$STYLE" == "$s" ]]; then
    break
  fi
done
if [[ "$STYLE" != "$s" ]]; then
  echo "style must be lut|dist|bram|const" >&2
  exit 2
fi
PYTHON=${PYTHON:-python3}
# Prerequisite for WEIGHT_STORAGE_SLICE: PILOT7 trits (default) or weights.hex macro slice.
mkdir -p runs/fpga fpga/gen/p_storage
if [[ -f fpga/gen/p_storage/pilot7_trits.hex ]]; then
  cp fpga/gen/p_storage/pilot7_trits.hex runs/fpga/weight_slice2048.hex
elif [[ -f fpga/gen/weights.hex ]]; then
  head -n 2048 fpga/gen/weights.hex > runs/fpga/weight_slice2048.hex
else
  echo "missing pilot7_trits.hex or weights.hex; run emit.py" >&2
  exit 2
fi
ln -sfn "$ROOT/runs/fpga/weight_slice2048.hex" fpga/sim/weight_slice2048.hex
# weight_storage_mem_p.sv uses `parameter string`, which the built-in Verilog
# frontend rejects. Yosys >= 0.67 ships read_slang; older ones need the plugin.
READ_CMD="read_verilog -sv"
if command -v yosys >/dev/null 2>&1 && yosys -q -p "help read_slang" >/dev/null 2>&1; then
  READ_CMD="read_slang"
fi
"$PYTHON" fpga/p_storage/emit.py --p "$P" --styles "$STYLE" --image pilot7
SMOKE_SEED=${SMOKE_SEED:-1}
SMOKE_ATTEMPT=${SMOKE_ATTEMPT:-smoke}
OUT=$("$PYTHON" -c "from fpga.p_storage.experiment_paths import run_dir; from pathlib import Path; print(run_dir(Path('$ROOT'), p=$P, style='$STYLE', seed=$SMOKE_SEED, attempt='$SMOKE_ATTEMPT'))")
mkdir -p "$OUT"
TOP="p_storage_${STYLE}_P${P}"
LOG="$OUT/yosys.log"
if [ "$READ_CMD" = read_slang ]; then
  SLANG_TOP="--top ${TOP}"
else
  SLANG_TOP=""
fi
printf '`define WEIGHT_STORAGE_WORD_HEX "fpga/gen/p_storage/weight_words_P%s.hex"\n' "$P" > "$OUT/word_hex.svh"
DIST_DEF=""
if [ "$STYLE" = dist ]; then
  DIST_DEF="-DWEIGHT_STORAGE_LUTRAM_COMB_READ"
fi
cat >"$OUT/synth.ys" <<EOF
read_verilog -lib +/xilinx/cells_sim.v
$READ_CMD $SLANG_TOP -I $OUT -DWEIGHT_STORAGE_USE_WORD_HEX -DWEIGHT_STORAGE_SLICE $DIST_DEF \\
  fpga/rtl/lut6_trit_cell.sv \\
  fpga/rtl/ternary_mac_p.sv \\
  fpga/rtl/weight_unit_p.sv \\
  fpga/rtl/weight_storage_mem_p.sv \\
  fpga/gen/p_storage/weight_lut_read_P8.sv \\
  fpga/gen/p_storage/weight_const_fold_P${P}.sv \\
  fpga/gen/p_storage/top_${STYLE}_P${P}.sv
hierarchy -check -top ${TOP}
synth_xilinx -flatten -abc9 -family xc7
stat -json
EOF
if ! command -v yosys >/dev/null; then
  echo "skip smoke: no yosys"
  exit 0
fi
set +e
/usr/bin/time -o "$OUT/time.txt" yosys -l "$LOG" -s "$OUT/synth.ys" >"$OUT/stdout.log" 2>&1
RC=$?
set -e
DEST=$("$PYTHON" -c "from fpga.p_storage.experiment_paths import receipt_path; from pathlib import Path; print(receipt_path(Path('$ROOT'), p=$P, style='$STYLE', seed=$SMOKE_SEED, attempt='$SMOKE_ATTEMPT'))")
"$PYTHON" fpga/p_storage/write_receipt.py \
  --out-dir "$OUT" \
  --dest "$DEST" \
  --style "$STYLE" \
  --p "$P" \
  --period-ns 10 \
  --implementation-seed "$SMOKE_SEED" \
  --image-id "${S0_IMAGE_ID:-PILOT7}" \
  --partition "${S0_PARTITION:-development}" \
  --synth-exit "$RC" \
  --nextpnr-exit "$RC"
echo "wrote $DEST (exit $RC)"
exit "$RC"