# Pins for chip_top_fpga_io on xc7a200tsbg484 (Digilent Nexys Video).
# Balls follow the Nexys Video master XDC so nextpnr-xilinx has a legal
# package pin for every top port when CHIPDB is the SBG484 200T db.
# This is not a board build and is not board-measured.
#
#   clk      R4    board clock (100 MHz), LVCMOS33
#   rst      G4    CPU_RESETN ball used as a legal pin (core rst is
#                  active-high; polarity is not a pack concern)
#   uart_rx  V18   Sch=uart_tx_in,  LVCMOS33
#   uart_tx  AA19  Sch=uart_rx_out, LVCMOS33
#
# Do not use fpga/constraints/chip.xdc here: those are AC701 FBG676 balls
# (P16, U4, T19, U19) and U19 does not exist on SBG484.

set_property PACKAGE_PIN R4 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
set_property PACKAGE_PIN G4 [get_ports rst]
set_property IOSTANDARD LVCMOS15 [get_ports rst]
set_property PACKAGE_PIN V18 [get_ports uart_rx]
set_property IOSTANDARD LVCMOS33 [get_ports uart_rx]
set_property PACKAGE_PIN AA19 [get_ports uart_tx]
set_property IOSTANDARD LVCMOS33 [get_ports uart_tx]
create_clock -period 10.000 -name clk [get_ports clk]
