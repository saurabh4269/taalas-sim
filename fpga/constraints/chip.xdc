# Pins for chip_top_fpga_io on xc7a200tfbg676.
# Balls and IOSTANDARDs are the AC701 (XC7A200T-FBG676) assignments in
# Xilinx UG952 v1.4. This repo has not been run on that board. The balls
# are here so nextpnr-xilinx has a legal package pin for every top port.
#
#   clk      P16  FPGA_EMCCLK  LVCMOS33   UG952 Table 1-8 (SiT8103, 90 MHz)
#   rst      U4   CPU_RESET    SSTL15     UG952 Table 1-24 (active-high button)
#   uart_rx  T19  USB_UART_TX  LVCMOS18   UG952 Table 1-18 (FPGA data in)
#   uart_tx  U19  USB_UART_RX  LVCMOS18   UG952 Table 1-18 (FPGA data out)
#
# 11.111 ns is that EMCCLK oscillator period, not a measured fmax.
# nextpnr is invoked with --timing-allow-fail.
# The wrapper inverts rst: the button is active-high and the core reset
# is active-low. Board polarity has not been checked in hardware.

set_property PACKAGE_PIN P16 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
set_property PACKAGE_PIN U4 [get_ports rst]
set_property IOSTANDARD SSTL15 [get_ports rst]
set_property PACKAGE_PIN T19 [get_ports uart_rx]
set_property IOSTANDARD LVCMOS18 [get_ports uart_rx]
set_property PACKAGE_PIN U19 [get_ports uart_tx]
set_property IOSTANDARD LVCMOS18 [get_ports uart_tx]
create_clock -period 11.111 -name clk [get_ports clk]
