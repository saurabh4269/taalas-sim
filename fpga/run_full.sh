#!/usr/bin/env bash
# Synthesize the whole 4-layer model for a Xilinx 7-series part.
#
#   fpga/run_full.sh            # chip_top_fpga, synth_xilinx -noiopad
#                               # writes results/fpga_full_synth.json
#   fpga/run_full.sh stat       # re-read an existing yosys.log
#   CHIPDB=... fpga/run_full.sh pnr
#                               # chip_top_fpga_io, IO buffers on, then nextpnr
#
# -noiopad skips IBUF/OBUF. nextpnr-xilinx then errors with
# "IO port '...' is missing an IO buffer". The pnr mode therefore
# resynthesizes without -noiopad and will not reuse a -noiopad netlist.
# Place-and-route needs nextpnr-xilinx and a chipdb. This VM has neither.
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

if [ "$MODE" = "pnr" ]; then
  TOP=chip_top_fpga_io
  PADFLAG=""
  PADSTAMP=iopad
  DEST=$ROOT/results/fpga_full_pnr_synth.json
else
  TOP=chip_top_fpga
  PADFLAG="-noiopad"
  PADSTAMP=noiopad
  DEST=$ROOT/results/fpga_full_synth.json
fi
STAMP="$TOP $PADSTAMP"

if [ "$MODE" = "synth" ] || [ "$MODE" = "pnr" ]; then
cat > "$OUT/synth.ys" <<EOF
read_verilog -lib $CELLS
read_verilog -I $HERE/rtl -I $HERE/gen -sv \\
  $HERE/rtl/q16_sqrt.sv \\
  $HERE/rtl/uart_axis.sv \\
  $HERE/rtl/chip_core.sv \\
  $HERE/rtl/chip_top_fpga.sv \\
  $HERE/rtl/chip_top_fpga_io.sv \\
  $HERE/gen/weight_rom_lut.sv
hierarchy -check -top $TOP
synth_xilinx -top $TOP -family xc7 $PADFLAG
tee -o $OUT/stat.json stat -json
stat
write_json $OUT/chip.json
EOF

  HAVE=$(cat "$OUT/synth.stamp" 2>/dev/null || true)
  if [ "${REUSE_SYNTH:-0}" = 1 ] && [ -f "$OUT/chip.json" ] && [ "$HAVE" = "$STAMP" ]; then
    echo "reusing $OUT/chip.json ($STAMP)"
  else
    if [ "${REUSE_SYNTH:-0}" = 1 ]; then
      echo "not reusing $OUT/chip.json (stamp '${HAVE:-none}' != '$STAMP'); resynthesizing"
    fi
    /usr/bin/time -v -o "$OUT/yosys.time" yosys -q -l "$OUT/yosys.log" -s "$OUT/synth.ys"
    printf '%s\n' "$STAMP" > "$OUT/synth.stamp"
  fi
fi

if [ "$MODE" = "stat" ] && grep -q 'chip_top_fpga_io' "$OUT/yosys.log"; then
  DEST=$ROOT/results/fpga_full_pnr_synth.json
  TOP=chip_top_fpga_io
  PADSTAMP=iopad
fi

"$PY" "$HERE/parse_xilinx_stat.py" "$OUT" "$DEST" "$TOP" "$PADSTAMP"

if [ "$MODE" != "pnr" ]; then
  if command -v nextpnr-xilinx >/dev/null 2>&1 && [ -n "${CHIPDB:-}" ]; then
    echo "nextpnr-xilinx is installed; rerun: CHIPDB=$CHIPDB $0 pnr"
  else
    echo "synthesis only. Place and route on the box:"
    echo "  CHIPDB=/path/to/xc7a200tfbg676-1.bin fpga/run_full.sh pnr"
  fi
  exit 0
fi

if ! command -v nextpnr-xilinx >/dev/null 2>&1; then
  echo "nextpnr-xilinx is not on PATH. Install the openXC7 nextpnr and a chipdb, then:" >&2
  echo "  CHIPDB=/path/to/xc7a200tfbg676-1.bin fpga/run_full.sh pnr" >&2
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
