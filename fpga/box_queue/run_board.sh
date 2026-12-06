#!/bin/sh
# Place chip_top_fpga_board. The core clock is the divided 22.5 MHz net,
# not the 90 MHz pin. `list` starts nothing.
set -eu
HERE=$(CDPATH= cd "$(dirname "$0")" && pwd)
ROOT=$(CDPATH= cd "$HERE/../.." && pwd)
STAGE=${1:-}
case "$STAGE" in
  list|"")
    printf '%s\n' place
    exit 0
    ;;
  place) ;;
  *) echo "stage must be place" >&2; exit 2 ;;
esac
OUT=$ROOT/runs/box_queue/board
# shellcheck disable=SC1091
. "$HERE/guard.sh"
box_queue_guard "$OUT"
mkdir -p "$OUT" "$ROOT/results"
if [ -f "$ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  . "$ROOT/env/openxc7.sh"
fi
CELLS=${YOSYS_XILINX_CELLS:-/usr/share/yosys/xilinx/cells_sim.v}
PY=${PYTHON:-python3}
if [ ! -f "$CELLS" ] || ! command -v yosys >/dev/null 2>&1 || ! command -v nextpnr-xilinx >/dev/null 2>&1; then
  echo "yosys, nextpnr-xilinx, or cells_sim.v is missing" >&2
  exit 1
fi
: "${CHIPDB:?CHIPDB unset}"
ROM=$ROOT/fpga/gen/weight_rom_lut.sv
if [ ! -f "$ROM" ]; then
  echo "missing $ROM" >&2
  exit 1
fi
{
  echo "read_verilog -lib $CELLS"
  printf 'read_verilog -I %s/fpga/rtl -I %s/fpga/gen -sv \\\n' "$ROOT" "$ROOT"
  printf '  %s \\\n' \
    "$ROOT/fpga/rtl/q16_div.sv" \
    "$ROOT/fpga/rtl/q16_sqrt.sv" \
    "$ROOT/fpga/rtl/uart_axis_rearm.sv" \
    "$ROOT/fpga/rtl/board_clk_div.sv" \
    "$ROOT/fpga/rtl/chip_core.sv" \
    "$ROOT/fpga/rtl/chip_top_fpga_board.sv" \
    "$ROM"
  echo "hierarchy -check -top chip_top_fpga_board"
  echo "synth_xilinx -top chip_top_fpga_board -family xc7"
  echo "stat"
  echo "write_json $OUT/chip.json"
} > "$OUT/synth.ys"
set +e
/usr/bin/time -v -o "$OUT/yosys.time" yosys -q -l "$OUT/yosys.log" -s "$OUT/synth.ys"
yrc=$?
set -e
echo "$yrc" > "$OUT/yosys.exit"
if [ "$yrc" -ne 0 ]; then
  rc=$yrc
fi
if [ "$yrc" -eq 0 ]; then
set +e
/usr/bin/time -v -o "$OUT/place.time" nextpnr-xilinx \
  --chipdb "$CHIPDB" --json "$OUT/chip.json" --xdc "$ROOT/fpga/constraints/chip_board.xdc" \
  --placer static --router router2 --no-route \
  --write "$OUT/chip_placed.json" --timing-allow-fail -v \
  -l "$OUT/nextpnr-place.log"
rc=$?
set -e
echo "$rc" > "$OUT/place.exit"
fi
"$PY" - "$ROOT/results/board_clock.json" "$rc" "$HERE" << 'PY'
import json, sys
from pathlib import Path
sys.path.insert(0, sys.argv[3])
from manifest import attach
dest, rc = sys.argv[1], int(sys.argv[2])
doc = {
    "experiment": "board clock",
    "pin_period_ns": 11.111,
    "core_clock": "board_clk divided by 4, 22.5 MHz, 44.444 ns",
    "uart_clks_per_bit": 195,
    "evidence": "measured" if rc == 0 else "tool exit recorded",
    "note": "If nextpnr rejects create_generated_clock, this exit is that fact. The XDC is not rewritten to clock the core from the pin.",
}
Path(dest).write_text(json.dumps(attach(doc, exit_code=rc), indent=2) + "\n")
print(dest)
PY
exit "$rc"
