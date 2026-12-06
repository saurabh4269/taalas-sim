#!/bin/sh
# ECP5 b0_gate projection. One of: real, roll, bram.
# real and roll are LUT ROMs. bram is the 16 trained chunks in a block ROM.
# All three use the pipelined controller so the bitline sample is the
# 2-cycle contract in rom_lut_pipe.sv. The published 54.5 MHz result is the
# older non-pipelined rolled proxy and is not one of these runs.
# Writes runs/box_queue/ecp5_<which>/ only. Does not rewrite fpga/gen.
set -eu
HERE=$(CDPATH= cd "$(dirname "$0")" && pwd)
ROOT=$(CDPATH= cd "$HERE/../.." && pwd)
WHICH=${1:-}
case "$WHICH" in
  list|"")
    printf '%s\n' real roll bram
    exit 0
    ;;
  real|roll|bram) ;;
  *) echo "which must be real, roll, or bram" >&2; exit 2 ;;
esac
OUT=$ROOT/runs/box_queue/ecp5_$WHICH
# shellcheck disable=SC1091
. "$HERE/guard.sh"
box_queue_guard "$OUT"
mkdir -p "$OUT" "$ROOT/results"
PY=${PYTHON:-python3}
case "$WHICH" in
  real) "$PY" "$ROOT/fpga/gen_rom.py" --real-gate --dest "$OUT/gen" ;;
  roll) "$PY" "$ROOT/fpga/gen_rom.py" --dest "$OUT/gen" ;;
  bram) "$PY" "$ROOT/fpga/gen_rom.py" --real-gate --bram --dest "$OUT/gen" ;;
esac
if [ -f "$ROOT/env/eda.sh" ]; then
  # shellcheck disable=SC1091
  . "$ROOT/env/eda.sh"
fi
CTRL=$ROOT/fpga/rtl/cirom_grid_ctrl_pipe.sv
if [ "$WHICH" = bram ]; then
  TOP=$OUT/gen/fpga_proj_bram_top.sv
  ROM=$OUT/gen/rom_bram.sv
  TOPNAME=fpga_proj_bram_top
else
  # Only the ROM instance. The controller line also contains .wl(wl) and
  # already has clk and rst_n.
  sed -e 's/rom_lut #/rom_lut_pipe #/' \
      -e 's/u_rom (.wl(wl)/u_rom (.clk(clk), .rst_n(rst_n), .wl(wl)/' \
      "$OUT/gen/fpga_proj_top.sv" > "$OUT/top.sv"
  TOP=$OUT/top.sv
  ROM=$ROOT/fpga/rtl/rom_lut_pipe.sv
  TOPNAME=fpga_proj_top
fi
if ! command -v yosys >/dev/null 2>&1 || ! command -v nextpnr-ecp5 >/dev/null 2>&1; then
  echo "yosys or nextpnr-ecp5 is missing" >&2
  exit 1
fi
set +e
/usr/bin/time -v -o "$OUT/yosys.time" yosys -q -l "$OUT/yosys.log" -p \
  "read_verilog -sv $CTRL $ROM $TOP; synth_ecp5 -top $TOPNAME -json $OUT/proj.json; stat"
yrc=$?
set -e
echo "$yrc" > "$OUT/yosys.exit"
if [ "$yrc" -ne 0 ]; then
  rc=$yrc
fi
if [ "$yrc" -eq 0 ]; then
set +e
/usr/bin/time -v -o "$OUT/nextpnr.time" nextpnr-ecp5 --45k --package CABGA256 --speed 6 \
  --json "$OUT/proj.json" --textcfg "$OUT/proj.cfg" --freq 100 \
  --lpf-allow-unconstrained --timing-allow-fail --seed 1 \
  --report "$OUT/report.json" -l "$OUT/nextpnr.log"
rc=$?
set -e
echo "$rc" > "$OUT/nextpnr.exit"
fi
"$PY" - "$ROOT/results/ecp5_gate_$WHICH.json" "$WHICH" "$rc" "$HERE" << 'PY'
import json, sys
from pathlib import Path
sys.path.insert(0, sys.argv[4])
from manifest import attach
dest, which, rc = sys.argv[1:4]
doc = {
    "experiment": "ecp5 b0_gate",
    "which": which,
    "controller": "cirom_grid_ctrl_pipe",
    "latency": "2-cycle bitline sample, same window rom_lut_pipe states",
    "device": "nextpnr --45k, package CABGA256",
    "target_mhz": 100,
    "evidence": "measured" if int(rc) == 0 else "tool exit recorded",
    "note": "The 54.5 MHz file results/fpga_proj.json is the non-pipelined rolled proxy. It is not this run.",
}
Path(dest).write_text(json.dumps(attach(doc, exit_code=int(rc)), indent=2) + "\n")
print(dest)
PY
exit "$rc"
