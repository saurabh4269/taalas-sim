#!/usr/bin/env bash
# Elaborate Nexys board shell + UART stacks for Yosys (no full-chip synth).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
# shellcheck disable=SC1091
. "$ROOT/fpga/yosys/xilinx_libs.sh"
GEN=$ROOT/fpga/gen
RTL=$ROOT/fpga/rtl
mkdir -p "$GEN"
if [ ! -f "$GEN/const.svh" ]; then
  cat > "$GEN/const.svh" <<'EOF'
localparam signed [31:0] ONE_Q = 32'sd65536;
localparam signed [31:0] ATTN_SCALE = 32'sd65536;
localparam signed [31:0] NEG_EXP_LIM = -32'sd1048576;
localparam signed [63:0] EPS_Q64 = 64'sd0;
localparam int T_MAX_P = 1024;
EOF
fi
if [ ! -f "$GEN/rom_init.svh" ]; then
  printf '%s\n' '// yosys elab stub (synthesis ignores $readmemh initial hooks)' > "$GEN/rom_init.svh"
fi
YS=$(mktemp)
trap 'rm -f "$YS"' EXIT
{
  echo "read_verilog -lib $CELLS_SIM"
  if [ -n "${CELLS_XTRA:-}" ] && [ -f "$CELLS_XTRA" ]; then
    echo "read_verilog -lib $CELLS_XTRA"
  fi
  echo "read_verilog -sv $RTL/nexys_clk_shell.sv"
  echo "hierarchy -check -top nexys_clk_shell"
  echo "read_verilog -sv $RTL/uart_phy.sv $RTL/taalas_counters.sv $RTL/taalas_protocol_v2.sv $RTL/uart_axis.sv $RTL/uart_axis_rearm.sv"
  echo "hierarchy -check -top taalas_protocol_v2"
  echo "hierarchy -check -top uart_axis"
  echo "hierarchy -check -top uart_axis_rearm"
  if [ -f "$GEN/weight_rom_lut.sv" ] && [ -f "$GEN/embed.hex" ]; then
    ROOT=$ROOT NEXYS_ROM_SV=$GEN/weight_rom_lut.sv sh "$ROOT/fpga/nexys_synth.inc.sh"
    echo "hierarchy -check -top chip_top_nexys_video"
    echo "chparam -set USE_PROTOCOL_V2 0 chip_top_nexys_video"
    echo "hierarchy -check -top chip_top_nexys_video"
  fi
} > "$YS"
yosys -q -s "$YS"
echo "nexys_elab ok yosys $(yosys -V 2>&1 | head -1)"