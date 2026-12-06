# Digilent Nexys Video (XC7A200T-1SBG484C). 100 MHz system clock.
# Core uses board_clk/4 inside board_clk_div (25 MHz). UART CLKS_PER_BIT=217
# gives ~115200 baud at 25 MHz. Pin names from Digilent master constraint set.

set_property PACKAGE_PIN R4 [get_ports board_clk]
set_property IOSTANDARD LVCMOS33 [get_ports board_clk]

set_property PACKAGE_PIN C12 [get_ports rst]
set_property IOSTANDARD LVCMOS15 [get_ports rst]

set_property PACKAGE_PIN A16 [get_ports uart_rx]
set_property IOSTANDARD LVCMOS33 [get_ports uart_rx]
set_property PACKAGE_PIN A17 [get_ports uart_tx]
set_property IOSTANDARD LVCMOS33 [get_ports uart_tx]

create_clock -period 10.000 -name board_clk [get_ports board_clk]
create_generated_clock -name core_clk -source [get_ports board_clk] -divide_by 4 [get_nets core_clk]