# chip_top_fpga_board on the AC701. The pin is the 90 MHz oscillator.
# The core clock is board_clk divided by 4 inside board_clk_div (22.5 MHz,
# 44.444 ns). Do not retarget that pin to 40 ns and call it the core clock.
# Balls are UG952, the same ones as fpga/constraints/chip.xdc. This file
# has not been tried on a board.
#
# UART CLKS_PER_BIT is 195 on the 22.5 MHz core clock: 22.5e6/195 is about
# 115385 baud, 0.16% above 115200. It is not the divisor 104.

set_property PACKAGE_PIN P16 [get_ports board_clk]
set_property IOSTANDARD LVCMOS33 [get_ports board_clk]
set_property PACKAGE_PIN U4 [get_ports rst]
set_property IOSTANDARD SSTL15 [get_ports rst]
set_property PACKAGE_PIN T19 [get_ports uart_rx]
set_property IOSTANDARD LVCMOS18 [get_ports uart_rx]
set_property PACKAGE_PIN U19 [get_ports uart_tx]
set_property IOSTANDARD LVCMOS18 [get_ports uart_tx]

create_clock -period 11.111 -name board_clk [get_ports board_clk]
# The divided clock. nextpnr-xilinx may reject create_generated_clock.
# The run records that exit and does not fall back to clocking the core
# from this pin.
create_generated_clock -name core_clk -source [get_ports board_clk] -divide_by 4 [get_nets core_clk]
