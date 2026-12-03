#!/usr/bin/env bash
# Synthesize the whole 4-layer model for a Xilinx 7-series part.
# Place-and-route needs nextpnr-xilinx and a chipdb, which this VM does not have.
#
#   fpga/run_full.sh                  # yosys synth_xilinx, write results/fpga_full_synth.json
#   CHIPDB=/path/to/xc7a200t....bin fpga/run_full.sh pnr
#
# The packed ROM is weight_rom_lut.sv (one LUT6_2 per 32 ternary weights).
# Verilator uses weight_rom_mem.sv instead; do not pass both.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$HERE/..
MODE=${1:-synth}
OUT=$ROOT/runs/fpga/full
mkdir -p "$OUT" "$ROOT/results"
PY=${PYTHON:-$ROOT/.venv/bin/python}
if [ ! -x "$PY" ]; then PY=python3; fi
if [ "$MODE" != "stat" ]; then
"$PY" "$HERE/gen_model.py" --lut
fi

CELLS=${YOSYS_XILINX_CELLS:-/usr/share/yosys/xilinx/cells_sim.v}
if [ ! -f "$CELLS" ]; then
  echo "missing $CELLS" >&2
  exit 1
fi

cat > "$OUT/synth.ys" <<EOF
read_verilog -lib $CELLS
read_verilog -I $HERE/rtl -I $HERE/gen -sv \\
  $HERE/rtl/q16_sqrt.sv \\
  $HERE/rtl/uart_axis.sv \\
  $HERE/rtl/chip_core.sv \\
  $HERE/rtl/chip_top_fpga.sv \\
  $HERE/gen/weight_rom_lut.sv
hierarchy -check -top chip_top_fpga
synth_xilinx -top chip_top_fpga -family xc7 -noiopad
stat
write_json $OUT/chip.json
EOF

if [ "$MODE" = "synth" ] || [ "$MODE" = "pnr" ]; then
  if [ ! -f "$OUT/chip.json" ] || [ "${REUSE_SYNTH:-0}" != 1 ]; then
    /usr/bin/time -v -o "$OUT/yosys.time" yosys -q -l "$OUT/yosys.log" -s "$OUT/synth.ys"
  fi
fi
if [ ! -f "$OUT/yosys.log" ]; then
  echo "no $OUT/yosys.log to summarize" >&2
  exit 1
fi

"$PY" - "$OUT" "$ROOT/results/fpga_full_synth.json" <<'PY'
import json, re, sys
from pathlib import Path
out, dest = Path(sys.argv[1]), Path(sys.argv[2])
log = (out / "yosys.log").read_text(errors="replace")
blocks = []
cur = None
for line in log.splitlines():
    if re.search(r"Number of cells:\s+\d+", line):
        cur = {}
        blocks.append(cur)
        continue
    if cur is not None:
        m = re.match(r"\s{2,}(\S+)\s+(\d+)\s*$", line)
        if m and not m.group(1).startswith("Number"):
            cur[m.group(1)] = int(m.group(2))
        elif line.strip() and not line.startswith(" "):
            cur = None
cells = blocks[-1] if blocks else {}
lut_cells = ("LUT1", "LUT2", "LUT3", "LUT4", "LUT5", "LUT6", "LUT6_2")
lut = sum(cells.get(n, 0) for n in lut_cells)
ff = sum(v for k, v in cells.items() if k.startswith("FD"))
bram36 = cells.get("RAMB36E1", 0)
bram18 = cells.get("RAMB18E1", 0)
time_txt = (out / "yosys.time").read_text(errors="replace") if (out / "yosys.time").is_file() else ""
wall = rss = None
mw = re.search(r"Elapsed \(wall clock\) time \(.*\):\s+(\S+)", time_txt)
mr = re.search(r"Maximum resident set size \(kbytes\):\s*(\d+)", time_txt)
if mw:
    wall = mw.group(1)
if mr:
    rss = int(mr.group(1))
row = {
    "device": "xc7a200t",
    "device_lut": 134600,
    "device_ff": 269200,
    "device_bram36": 365,
    "device_dsp": 740,
    "device_capacity": "XC7A200T datasheet counts, not a measurement of this run",
    "flow": "yosys 0.33 synth_xilinx -family xc7 -noiopad (synthesis only, no bitstream, no fmax)",
    "yosys_wall": wall,
    "yosys_peak_rss_kb": rss,
    "cells_total": sum(cells.values()),
    "lut_sites": lut,
    "lut6_2": cells.get("LUT6_2", 0),
    "ff": ff,
    "bram36": bram36,
    "bram18": bram18,
    "bram36_equiv": bram36 + bram18 / 2,
    "dsp": cells.get("DSP48E1", 0),
    "carry4": cells.get("CARRY4", 0),
    "muxf7": cells.get("MUXF7", 0),
    "muxf8": cells.get("MUXF8", 0),
    "cells": cells,
    "fits_lut": lut <= 134600 if lut else None,
    "note": "LUT6_2 is one LUT6 site (O5 and O6). 20480 of them are the weight ROM, 32 ternary weights each. MUXF7/MUXF8 are slice muxes, not extra LUT sites, and they constrain packing. This is not a placed design and not an fmax.",
}
dest.write_text(json.dumps(row, indent=2) + "\n")
print(json.dumps({k: row[k] for k in ("lut_sites", "lut6_2", "ff", "bram36_equiv", "fits_lut")}, indent=2))
PY

if [ "$MODE" != "pnr" ]; then
  if command -v nextpnr-xilinx >/dev/null 2>&1 && [ -n "${CHIPDB:-}" ]; then
    echo "nextpnr-xilinx is installed; rerun: CHIPDB=$CHIPDB $0 pnr"
  else
    echo "synthesis only. Place and route on the box:"
    echo "  CHIPDB=/path/to/xc7a200t<pkg>-1.bin fpga/run_full.sh pnr"
  fi
  exit 0
fi

if ! command -v nextpnr-xilinx >/dev/null 2>&1; then
  echo "nextpnr-xilinx is not on PATH. Install the openXC7 nextpnr and a chipdb, then:" >&2
  echo "  CHIPDB=/path/to/xc7a200t<pkg>-1.bin fpga/run_full.sh pnr" >&2
  exit 2
fi
if [ -z "${CHIPDB:-}" ] || [ ! -f "$CHIPDB" ]; then
  echo "set CHIPDB to the xc7a200t chipdb file" >&2
  exit 2
fi
/usr/bin/time -v -o "$OUT/nextpnr.time" nextpnr-xilinx \
  --chipdb "$CHIPDB" \
  --xdc "$HERE/constraints/chip.xdc" \
  --json "$OUT/chip.json" \
  --fasm "$OUT/chip.fasm" \
  --write "$OUT/chip_routed.json" \
  --timing-allow-fail \
  -l "$OUT/nextpnr.log"
echo "routed log $OUT/nextpnr.log"
