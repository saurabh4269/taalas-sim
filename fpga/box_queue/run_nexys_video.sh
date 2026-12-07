#!/bin/sh
# Place/route chip_top_nexys_video for Digilent Nexys Video (SBG484).
# Requires CHIPDB for xc7a200tsbg484 (not the default FBG676 chipdb).
set -eu
HERE=$(CDPATH= cd "$(dirname "$0")" && pwd)
ROOT=$(CDPATH= cd "$HERE/../.." && pwd)
STAGE=${1:-}
case "$STAGE" in
  list|"")
    printf '%s\n' place route
    exit 0
    ;;
  place|route) ;;
  *) echo "stage must be place or route" >&2; exit 2 ;;
esac
OUT=$ROOT/runs/box_queue/nexys_video
# shellcheck disable=SC1091
. "$HERE/guard.sh"
box_queue_guard "$OUT"
# NEXYS_PNR_ONLY=1 skips the board-smoke gate for place-and-route only. P&R
# programs nothing. Bitstream packing and programming stay behind that gate
# and behind bitstream_init_gate.sh. The skip is logged so receipts show it.
if [ "${NEXYS_PNR_ONLY:-0}" = 1 ]; then
  echo "NEXYS_PNR_ONLY=1: smoke gate skipped for P&R only (no bitstream, no programming)" >&2
elif ! sh "$HERE/check_nexys_smoke_gate.sh"; then
  echo "refusing full Nexys P&R until bringup smoke gate passes" >&2
  exit 3
fi
mkdir -p "$OUT" "$ROOT/results"
if [ -f "$ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  . "$ROOT/env/openxc7.sh"
fi
CHIPDB_SBG=""
for cand in \
  "${CHIPDB:-}" \
  "${ARTIX7_CHIPDB:-}/xc7a200tsbg484-1.bin" \
  "${ARTIX7_CHIPDB:-}/xc7a200tsbg484.bin"
do
  if [ -n "$cand" ] && [ -f "$cand" ]; then
    case "$cand" in
      *sbg484*) CHIPDB_SBG=$cand; break ;;
    esac
  fi
done
if [ -z "$CHIPDB_SBG" ]; then
  echo "no xc7a200tsbg484 chipdb; build openXC7 SBG484 db or use fpga/vivado/nexys_video.tcl" >&2
  exit 1
fi
export CHIPDB=$CHIPDB_SBG
CELLS=${YOSYS_XILINX_CELLS:-/usr/share/yosys/xilinx/cells_sim.v}
PY=${PYTHON:-python3}
MEMCAP_KIB=${MEMCAP_KIB:-9437184}
MEMCAP="$ROOT/fpga/box_queue/run_memcap.sh"
ROM=$ROOT/fpga/gen/weight_rom_lut.sv
if [ ! -f "$ROM" ]; then
  "$PY" "$ROOT/fpga/gen_model.py"
fi
if [ "$STAGE" = place ] || [ ! -f "$OUT/chip.json" ]; then
{
  echo "read_verilog -lib $CELLS"
  # Last source file must not end with a backslash: otherwise the next
  # command (hierarchy) is folded into read_verilog and Yosys errors
  # "Found option, expected arguments" in under a second.
  cat <<YS
read_verilog -I $ROOT/fpga/rtl -I $ROOT/fpga/gen -sv \
  $ROOT/fpga/rtl/q16_div.sv \
  $ROOT/fpga/rtl/q16_sqrt.sv \
  $ROOT/fpga/rtl/uart_axis.sv \
  $ROOT/fpga/rtl/uart_axis_rearm.sv \
  $ROOT/fpga/rtl/board_clk_div.sv \
  $ROOT/fpga/rtl/chip_core.sv \
  $ROOT/fpga/rtl/chip_top_nexys_video.sv \
  $ROM
hierarchy -check -top chip_top_nexys_video
synth_xilinx -top chip_top_nexys_video -family xc7
write_json $OUT/chip.json
YS
} > "$OUT/synth.ys"
  MEMCAP_STAMP="$OUT/memory_cap" "$MEMCAP" "$MEMCAP_KIB" /usr/bin/time -v -o "$OUT/yosys.time" yosys -q -l "$OUT/yosys.log" -s "$OUT/synth.ys"
fi
case "$STAGE" in
  place)
    MEMCAP_STAMP="$OUT/memory_cap" "$MEMCAP" "$MEMCAP_KIB" nextpnr-xilinx --chipdb "$CHIPDB" --json "$OUT/chip.json" \
      --xdc "$ROOT/fpga/constraints/nexys_video.xdc" \
      --placer static --router router2 --no-route \
      --write "$OUT/chip_placed.json" --timing-allow-fail -v \
      -l "$OUT/nextpnr-place.log"
    ;;
  route)
    MEMCAP_STAMP="$OUT/memory_cap" "$MEMCAP" "$MEMCAP_KIB" nextpnr-xilinx --chipdb "$CHIPDB" --json "$OUT/chip_placed.json" \
      --xdc "$ROOT/fpga/constraints/nexys_video.xdc" \
      --placer static --router router2 \
      --write "$OUT/chip_routed.json" --fasm "$OUT/chip.fasm" --timing-allow-fail -v \
      -l "$OUT/nextpnr-route.log"
    ;;
esac