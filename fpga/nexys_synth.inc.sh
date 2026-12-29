# Shared Verilog closure for chip_top_nexys_video Yosys synthesis (both USE_PROTOCOL_V2 paths).
# Caller sets ROOT. Emits read_verilog lines to stdout (no read_verilog -lib).
set -eu
ROOT=${ROOT:?set ROOT to the repository root}
RTL=$ROOT/fpga/rtl
GEN=$ROOT/fpga/gen
ROM=${NEXYS_ROM_SV:-$GEN/weight_rom_lut.sv}
cat <<EOF
read_verilog -I $RTL -I $GEN -sv \\
  $RTL/q16_div.sv \\
  $RTL/q16_sqrt.sv \\
  $RTL/chip_core.sv \\
  $RTL/nexys_clk_shell.sv \\
  $RTL/nexys_reset_ctrl.sv \\
  $RTL/reset_sync.sv \\
  $RTL/uart_phy.sv \\
  $RTL/taalas_counters.sv \\
  $RTL/taalas_protocol_v2.sv \\
  $RTL/uart_axis.sv \\
  $RTL/uart_axis_rearm.sv \\
  $RTL/chip_top_nexys_video.sv \\
  $ROM
EOF