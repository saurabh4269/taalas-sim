#!/bin/sh
# Divider x I5 pack matrix, plus ROM-only and weightless controls.
#   run_pack_matrix.sh list
#   run_pack_matrix.sh seq_vcc
# One corner at a time. Pack only. Does not route and does not write
# runs/fpga/full. Exit codes are stored per corner. A failed pack is not
# reported as success.
set -eu
HERE=$(CDPATH= cd "$(dirname "$0")" && pwd)
ROOT=$(CDPATH= cd "$HERE/../.." && pwd)
CORNER=${1:-}
case "$CORNER" in
  list|"")
    printf '%s\n' seq_vcc seq_literal combo_vcc combo_literal rom_vcc rom_literal weightless_seq weightless_combo banklocal_seq_vcc banklocal_seq_literal
    exit 0
    ;;
  seq_vcc|seq_literal|combo_vcc|combo_literal|rom_vcc|rom_literal|weightless_seq|weightless_combo|banklocal_seq_vcc|banklocal_seq_literal) ;;
  *) echo "unknown corner $CORNER" >&2; exit 2 ;;
esac
OUT=$ROOT/runs/box_queue/pack/$CORNER
# shellcheck disable=SC1091
. "$HERE/guard.sh"
box_queue_guard "$OUT"
mkdir -p "$OUT" "$ROOT/results" "$ROOT/runs/box_queue/pack/src"
SAVED_CHIPDB=${CHIPDB:-}
if [ -f "$ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  . "$ROOT/env/openxc7.sh"
fi
if [ -n "${SAVED_CHIPDB}" ] && [ -f "$SAVED_CHIPDB" ]; then
  CHIPDB=$SAVED_CHIPDB
  export CHIPDB
fi
PY=${PYTHON:-python3}
MEMCAP_KIB=${MEMCAP_KIB:-9437184}
MEMCAP="$ROOT/fpga/box_queue/run_memcap.sh"
CELLS=${YOSYS_XILINX_CELLS:-/usr/share/yosys/xilinx/cells_sim.v}
SRC=$ROOT/runs/box_queue/pack/src
LUT=$ROOT/fpga/gen/weight_rom_lut.sv
if [ ! -f "$LUT" ]; then
  echo "missing $LUT" >&2
  exit 1
fi
if [ ! -f "$SRC/weight_rom_vcc.sv" ]; then
  cp "$LUT" "$SRC/weight_rom_vcc.sv"
fi
if [ ! -f "$SRC/weight_rom_literal.sv" ]; then
  "$PY" - "$LUT" "$SRC/weight_rom_literal.sv" << 'PY'
import sys
text = open(sys.argv[1]).read()
n_i5, n_vcc = text.count(".I5(vcc)"), text.count("VCC u_vcc")
if n_i5 != 20480 or n_vcc != 320:
    raise SystemExit(f"unexpected ROM shape: I5 {n_i5}, VCC {n_vcc}")
text = text.replace(".I5(vcc)", ".I5(1'b1)")
lines = [ln for ln in text.splitlines() if "u_vcc" not in ln and ln.strip() != "wire vcc;"]
open(sys.argv[2], "w").write("\n".join(lines) + "\n")
print(f"literal ROM: dropped {n_vcc} VCC cells, retied {n_i5} I5 pins")
PY
fi
COMBO=$ROOT/runs/box_queue/pack/rtl_combo
if [ ! -f "$COMBO/chip_core.sv" ]; then
  mkdir -p "$COMBO"
  git -C "$ROOT" show 12ff2f3:fpga/rtl/chip_core.sv > "$COMBO/chip_core.sv"
  git -C "$ROOT" show 12ff2f3:fpga/rtl/q16_sqrt.sv > "$COMBO/q16_sqrt.sv"
fi

SEQ="$ROOT/fpga/rtl/q16_div.sv $ROOT/fpga/rtl/q16_sqrt.sv $ROOT/fpga/rtl/uart_axis.sv $ROOT/fpga/rtl/chip_core.sv $ROOT/fpga/rtl/chip_top_fpga.sv $ROOT/fpga/rtl/chip_top_fpga_io.sv"
COMB="$COMBO/q16_sqrt.sv $ROOT/fpga/rtl/uart_axis.sv $COMBO/chip_core.sv $ROOT/fpga/rtl/chip_top_fpga.sv $ROOT/fpga/rtl/chip_top_fpga_io.sv"
BANK_ROM="$ROOT/fpga/rtl/weight_rom_bank_local.sv $HERE/rtl/weight_rom_banklocal_shim.sv"
TOP=chip_top_fpga_io
# chip.xdc is AC701 FBG676 (U19 etc. do not exist on SBG484).
case "${CHIPDB:-}" in
  *sbg484*) XDC=$ROOT/fpga/constraints/chip_sbg484.xdc ;;
  *) XDC=$ROOT/fpga/constraints/chip.xdc ;;
esac
case "$CORNER" in
  seq_vcc) FILES="$SEQ $SRC/weight_rom_vcc.sv" ;;
  seq_literal) FILES="$SEQ $SRC/weight_rom_literal.sv" ;;
  combo_vcc) FILES="$COMB $SRC/weight_rom_vcc.sv" ;;
  combo_literal) FILES="$COMB $SRC/weight_rom_literal.sv" ;;
  weightless_seq) FILES="$SEQ $HERE/rtl/weight_rom_zero.sv" ;;
  weightless_combo) FILES="$COMB $HERE/rtl/weight_rom_zero.sv" ;;
  rom_vcc) FILES="$SRC/weight_rom_vcc.sv"; TOP=weight_rom; XDC=auto ;;
  rom_literal) FILES="$SRC/weight_rom_literal.sv"; TOP=weight_rom; XDC=auto ;;
  banklocal_seq_vcc|banklocal_seq_literal)
    if [ ! -f "$ROOT/fpga/gen/weights_init.svh" ]; then
      echo "missing fpga/gen/weights_init.svh (run make compile / gen_model)" >&2
      exit 1
    fi
    FILES="$SEQ $BANK_ROM"
    ;;
esac

if [ ! -f "$CELLS" ] || ! command -v yosys >/dev/null 2>&1 || ! command -v nextpnr-xilinx >/dev/null 2>&1; then
  echo "yosys, nextpnr-xilinx, or cells_sim.v is missing" >&2
  exit 1
fi
: "${CHIPDB:?CHIPDB unset}"

{
  echo "read_verilog -lib $CELLS"
  printf 'read_verilog -I %s/fpga/rtl -I %s/fpga/gen -sv' "$ROOT" "$ROOT"
  for f in $FILES; do printf ' \\\n  %s' "$f"; done
  printf '\n'
  echo "hierarchy -check -top $TOP"
  echo "synth_xilinx -top $TOP -family xc7"
  echo "stat"
  echo "write_json $OUT/chip.json"
} > "$OUT/synth.ys"
rc=0
set +e
MEMCAP_STAMP="$OUT/memory_cap" "$MEMCAP" "$MEMCAP_KIB" /usr/bin/time -v -o "$OUT/yosys.time" yosys -q -l "$OUT/yosys.log" -s "$OUT/synth.ys"
yrc=$?
set -e
echo "$yrc" > "$OUT/yosys.exit"
if [ "$yrc" -ne 0 ]; then
  echo "yosys exit $yrc" >&2
  rc=$yrc
fi
if [ "$yrc" -eq 0 ] && [ "$XDC" = auto ]; then
  : "${PRJXRAY_DB_DIR:?PRJXRAY_DB_DIR unset}"
  CSV=$("$PY" "$HERE/write_xdc.py" --package-csv "$CHIPDB" "$PRJXRAY_DB_DIR")
  "$PY" "$HERE/write_xdc.py" "$OUT/chip.json" "$TOP" "$CSV" "$OUT/pins.xdc"
  XDC=$OUT/pins.xdc
fi
if [ "$yrc" -eq 0 ]; then
set +e
MEMCAP_STAMP="$OUT/memory_cap" "$MEMCAP" "$MEMCAP_KIB" /usr/bin/time -v -o "$OUT/pack.time" nextpnr-xilinx \
  --chipdb "$CHIPDB" --json "$OUT/chip.json" --xdc "$XDC" \
  --placer static --router router2 --pack-only --write "$OUT/packed.json" \
  -v -l "$OUT/nextpnr.log"
rc=$?
set -e
echo "$rc" > "$OUT/pack.exit"
fi
rc=${rc:-$yrc}
"$PY" "$HERE/pack_receipt.py" "$ROOT/results/pack_matrix_$CORNER.json" "$OUT" "$CORNER"
exit "$rc"
