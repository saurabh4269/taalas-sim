#!/usr/bin/env bash
# Staged PILOT7 (N=2048,P=8) BRAM synthesis preflight for later box execution.
# Projected/checklist only on the cloud agent; actual RAMB mapping is measured_eda on the box.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
PYTHON=${PYTHON:-python3}
P=8
STYLE=bram
OUT="runs/fpga/pilot7_preflight_P${P}"
mkdir -p "$OUT" runs/fpga
head -n 2048 fpga/gen/weights.hex > runs/fpga/weight_slice2048.hex
ln -sfn "$ROOT/runs/fpga/weight_slice2048.hex" fpga/sim/weight_slice2048.hex
"$PYTHON" fpga/p_storage/emit.py --p "$P" --styles "$STYLE"
READ_CMD="read_verilog -sv"
if command -v yosys >/dev/null 2>&1 && yosys -q -p "help read_slang" >/dev/null 2>&1; then
  READ_CMD="read_slang"
fi
SLANG_TOP=""
if [ "$READ_CMD" = read_slang ]; then
  SLANG_TOP="--top p_storage_${STYLE}_P${P}"
fi
printf '`define WEIGHT_STORAGE_WORD_HEX "fpga/gen/p_storage/weight_words_P%s.hex"\n' "$P" > "$OUT/word_hex.svh"
cat >"$OUT/synth.ys" <<EOF
read_verilog -lib +/xilinx/cells_sim.v
$READ_CMD $SLANG_TOP -I $OUT -DWEIGHT_STORAGE_USE_WORD_HEX -DWEIGHT_STORAGE_SLICE \\
  fpga/rtl/lut6_trit_cell.sv \\
  fpga/rtl/ternary_mac_p.sv \\
  fpga/rtl/weight_unit_p.sv \\
  fpga/rtl/weight_storage_mem_p.sv \\
  fpga/rtl/weight_storage_free_p.sv \\
  fpga/gen/p_storage/weight_lut_read_P${P}.sv \\
  fpga/gen/p_storage/weight_const_fold_P${P}.sv \\
  fpga/gen/p_storage/top_${STYLE}_P${P}.sv
hierarchy -check -top p_storage_${STYLE}_P${P}
memory_dff
synth_xilinx -flatten -abc9 -family xc7
stat
EOF
if ! command -v yosys >/dev/null; then
  echo "skip pilot7 preflight: no yosys (unverified)"
  exit 0
fi
/usr/bin/time -o "$OUT/time.txt" yosys -l "$OUT/yosys.log" -s "$OUT/synth.ys" >"$OUT/stdout.log" 2>&1
echo "pilot7 preflight complete (synthesis attempted; RAMB audit stays box-gated)"
exit 0