#!/bin/sh
# Latency-matched full-core Artix comparison.
#   run_artix_rom.sh list
#   run_artix_rom.sh lut place
#   run_artix_rom.sh lut route
#   run_artix_rom.sh dist place|route
#   run_artix_rom.sh bram place|route
#
# All three styles register trit for one cycle and use chip_core after
# fpga/box_queue/lat1.py (S_MVM_LAT). The XDC period is 40 ns. That is a
# timing constraint on this run's copy of the clock. It is not the 90 MHz
# pin and it is not the board divider.
# One style at a time. Output is runs/box_queue/artix_<style>/, not runs/fpga/full.
set -eu
HERE=$(CDPATH= cd "$(dirname "$0")" && pwd)
ROOT=$(CDPATH= cd "$HERE/../.." && pwd)
STYLE=${1:-}
STAGE=${2:-}
case "$STYLE" in
  list|"")
    printf '%s\n' "lut place" "lut route" "dist place" "dist route" "bram place" "bram route"
    exit 0
    ;;
  lut|dist|bram) ;;
  *) echo "style must be lut, dist, or bram" >&2; exit 2 ;;
esac
case "$STAGE" in
  place|route) ;;
  *) echo "stage must be place or route" >&2; exit 2 ;;
esac
OUT=$ROOT/runs/box_queue/artix_$STYLE
# shellcheck disable=SC1091
. "$HERE/guard.sh"
box_queue_guard "$OUT"
mkdir -p "$OUT/src" "$ROOT/results"
if [ -f "$ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  . "$ROOT/env/openxc7.sh"
fi
CELLS=${YOSYS_XILINX_CELLS:-/usr/share/yosys/xilinx/cells_sim.v}
PY=${PYTHON:-python3}
HEX=$ROOT/fpga/gen/weights.hex
SRC=$OUT/src
"$PY" -c 'import sys; sys.path.insert(0, sys.argv[1]); from lat1 import write_core; from pathlib import Path; write_core(Path(sys.argv[2]), Path(sys.argv[3]))' \
  "$HERE" "$ROOT/fpga/rtl/chip_core.sv" "$SRC/chip_core.sv"

case "$STYLE" in
  lut)
    if [ ! -f "$ROOT/fpga/gen/weight_rom_lut.sv" ]; then
      echo "missing fpga/gen/weight_rom_lut.sv" >&2
      exit 1
    fi
    sed 's/^module weight_rom /module weight_rom_combo /' \
      "$ROOT/fpga/gen/weight_rom_lut.sv" > "$SRC/weight_rom_combo.sv"
    ROM_FILES="$SRC/weight_rom_combo.sv $HERE/rtl/weight_rom_lat1_lut.sv"
    ;;
  dist|bram)
    if [ ! -f "$HEX" ]; then
      echo "missing $HEX" >&2
      exit 1
    fi
    ROM_FILES="$HERE/rtl/weight_rom_lat1_mem.sv $HERE/rtl/weight_rom_is_$STYLE.sv"
    ;;
esac

RTL="$ROOT/fpga/rtl/q16_div.sv $ROOT/fpga/rtl/q16_sqrt.sv $ROOT/fpga/rtl/uart_axis.sv $SRC/chip_core.sv $ROOT/fpga/rtl/chip_top_fpga.sv $ROOT/fpga/rtl/chip_top_fpga_io.sv $ROM_FILES"
sed 's/create_clock -period 11\.111/create_clock -period 40/' \
  "$ROOT/fpga/constraints/chip.xdc" > "$OUT/clock40.xdc"
if ! grep -q 'create_clock -period 40' "$OUT/clock40.xdc"; then
  echo "failed to write the 40 ns clock" >&2
  exit 1
fi

report() {
  rc=$1
  "$PY" - "$ROOT/results/artix_rom_$STYLE.json" "$OUT" "$STYLE" "$STAGE" "$rc" "$HERE" << 'PY'
import json, sys
from pathlib import Path
sys.path.insert(0, sys.argv[6])
from manifest import attach
from route_log import parse
dest, out, style, stage, rc = sys.argv[1:6]
out = Path(out)
log = out / ("nextpnr-place.log" if stage == "place" else "nextpnr-route.log")
doc = {
    "experiment": "artix latency-matched ROM",
    "style": style,
    "stage": stage,
    "clock_ns": 40,
    "clock_note": "40 ns is this run's constraint. It is not the 90 MHz pin and not the board divider.",
    "read_contract": "trit is registered. S_MVM presents the address; S_MVM_LAT uses it. Two core clocks per weight.",
    "evidence": "measured" if Path(log).is_file() else "not run",
    "route_log": parse(log.read_text(errors="replace")) if log.is_file() else None,
}
Path(dest).write_text(json.dumps(attach(doc, exit_code=int(rc)), indent=2) + "\n")
print(dest)
PY
}

if [ "$STAGE" = route ] && [ ! -f "$OUT/chip_placed.json" ]; then
  echo "place first: $0 $STYLE place" >&2
  exit 1
fi

if [ ! -f "$CELLS" ] || ! command -v yosys >/dev/null 2>&1 || ! command -v nextpnr-xilinx >/dev/null 2>&1; then
  echo "yosys, nextpnr-xilinx, or cells_sim.v is missing" >&2
  report 1
  exit 1
fi
: "${CHIPDB:?set CHIPDB or source env/openxc7.sh}"

if [ "$STAGE" = place ]; then
  {
    echo "verilog_defines -DWEIGHT_HEX=\"\\\"$HEX\\\"\""
    echo "read_verilog -lib $CELLS"
    printf 'read_verilog -I %s/fpga/rtl -I %s/fpga/gen -sv' "$ROOT" "$ROOT"
    for f in $RTL; do printf ' \\\n  %s' "$f"; done
    printf '\n'
    echo "hierarchy -check -top chip_top_fpga_io"
    echo "synth_xilinx -top chip_top_fpga_io -family xc7"
    echo "stat"
    echo "write_json $OUT/chip.json"
  } > "$OUT/synth.ys"
  set +e
  /usr/bin/time -v -o "$OUT/yosys.time" yosys -q -l "$OUT/yosys.log" -s "$OUT/synth.ys"
  yrc=$?
  set -e
  echo "$yrc" > "$OUT/yosys.exit"
  if [ "$yrc" -ne 0 ]; then
    report "$yrc"
    exit "$yrc"
  fi
  set +e
  /usr/bin/time -v -o "$OUT/place.time" nextpnr-xilinx \
    --chipdb "$CHIPDB" --json "$OUT/chip.json" --xdc "$OUT/clock40.xdc" \
    --placer static --router router2 --freq 25 --no-route \
    --write "$OUT/chip_placed.json" --timing-allow-fail -v \
    -l "$OUT/nextpnr-place.log"
  rc=$?
  set -e
  echo "$rc" > "$OUT/place.exit"
  report "$rc"
  exit "$rc"
fi

set +e
/usr/bin/time -v -o "$OUT/route.time" nextpnr-xilinx \
  --chipdb "$CHIPDB" --json "$OUT/chip_placed.json" \
  --placer static --router router2 --no-pack --no-place \
  --timing-allow-fail -v --debug-router \
  -l "$OUT/nextpnr-route.log"
rc=$?
set -e
echo "$rc" > "$OUT/route.exit"
report "$rc"
exit "$rc"
