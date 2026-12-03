#!/usr/bin/env bash
# Open FPGA flow: Yosys synth_ecp5 -> nextpnr-ecp5 -> ecppack (Lattice ECP5, Project Trellis).
# usage: run_fpga.sh <slice|tile|proj> <device: 25k|45k|85k> [freq_mhz]
# Needs: source env/eda.sh (yosys), NEXTPNR_BIN/TRELLIS_BIN (nix store bins, see README).
set -euo pipefail
B=$1; DEV=${2:-85k}; FREQ=${3:-25}
HERE=$(cd "$(dirname "$0")" && pwd); ROOT=$HERE/..
source "$ROOT/env/eda.sh"
A=${ANKHDJET_ROOT:-/workspace/taalas-research/ankhdjet}/rtl
NEXTPNR=${NEXTPNR_BIN:-/nix/store/abd8xa84bdrfbqyvc9wlilmi7k03fv2y-nextpnr-0.8/bin}
TRELLIS=${TRELLIS_BIN:-/nix/store/wf8vmqmwn3aa368pyjk99s0fz7yvv06i-trellis-unstable-2022-09-14/bin}
OUT=$ROOT/runs/fpga/${B}_${DEV}; mkdir -p "$OUT"
python3 "$HERE/gen_rom.py" >/dev/null
case $B in tile) CTRL=$A/tt_digital/cirom_dig_ctrl.sv;; *) CTRL=$A/grid/cirom_grid_ctrl.sv;; esac
# PIPE=1 swaps in the FPGA-only pipelined controller (same module name).
# ASIC RTL is not modified. Example: PIPE=1 fpga/run_fpga.sh proj 45k 100
TOP=$HERE/gen/fpga_${B}_top.sv
ROM=$HERE/gen/rom_lut.sv
if [ "${PIPE:-0}" = 1 ]; then
  case $B in tile) CTRL=$HERE/rtl/cirom_dig_ctrl_pipe.sv;; *) CTRL=$HERE/rtl/cirom_grid_ctrl_pipe.sv;; esac
  OUT=$ROOT/runs/fpga/${B}_${DEV}_pipe; mkdir -p "$OUT"
  sed -e 's/rom_lut #/rom_lut_pipe #/' -e 's/\.wl(wl)/.clk(clk), .rst_n(rst_n), .wl(wl)/' \
    "$HERE/gen/fpga_${B}_top.sv" > "$OUT/top.sv"
  TOP=$OUT/top.sv
  ROM=$HERE/rtl/rom_lut_pipe.sv
fi
case $DEV in 25k) DEVF=--25k; PKG=CABGA256;; 45k) DEVF=--45k; PKG=CABGA256;; 85k) DEVF=--85k; PKG=CABGA381;; esac
if [ "${REUSE_SYNTH:-0}" = 1 ] && [ -f "$OUT/$B.json" ]; then echo "reusing $OUT/$B.json"; else
/usr/bin/time -v -o "$OUT/yosys.time" yosys -q -l "$OUT/yosys.log" -p \
  "read_verilog -sv $CTRL $ROM $TOP; synth_ecp5 -top fpga_${B}_top -json $OUT/$B.json; stat"
fi
set +e
/usr/bin/time -v -o "$OUT/nextpnr.time" "$NEXTPNR/nextpnr-ecp5" $DEVF --package $PKG --speed 6 \
  --json "$OUT/$B.json" --textcfg "$OUT/$B.cfg" --freq "$FREQ" --lpf-allow-unconstrained --timing-allow-fail \
  --seed 1 --report "$OUT/report.json" -l "$OUT/nextpnr.log"
RC=$?
set -e
echo "nextpnr exit $RC" | tee "$OUT/status.txt"
if [ $RC -eq 0 ]; then
  PATH=$TRELLIS:$PATH LD_LIBRARY_PATH= "$TRELLIS/ecppack" --compress "$OUT/$B.cfg" --bit "$OUT/$B.bit" \
    && echo "bitstream $(stat -c %s "$OUT/$B.bit") bytes" | tee -a "$OUT/status.txt"
fi
