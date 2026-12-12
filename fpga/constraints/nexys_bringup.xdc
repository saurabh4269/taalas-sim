# Digilent Nexys Video Rev. A (XC7A200T-1SBG484C)
# Pins from https://github.com/Digilent/digilent-xdc/blob/master/Nexys-Video-Master.xdc
# board_clk R4 100 MHz; cpu_resetn G4 (active low, LVCMOS15); nexys_clk_shell B25
# FPGA uart_tx = AA19 (Sch=uart_rx_out); FPGA uart_rx = V18 (Sch=uart_tx_in)
# 8 user LEDs, LVCMOS25

set_property PACKAGE_PIN R4 [get_ports board_clk]
set_property IOSTANDARD LVCMOS33 [get_ports board_clk]

set_property PACKAGE_PIN G4 [get_ports cpu_resetn]
set_property IOSTANDARD LVCMOS15 [get_ports cpu_resetn]

set_property PACKAGE_PIN V18 [get_ports uart_rx]
set_property IOSTANDARD LVCMOS33 [get_ports uart_rx]
set_property PACKAGE_PIN AA19 [get_ports uart_tx]
set_property IOSTANDARD LVCMOS33 [get_ports uart_tx]

set_property PACKAGE_PIN T14 [get_ports {led[0]}]
set_property IOSTANDARD LVCMOS25 [get_ports {led[0]}]
set_property PACKAGE_PIN T15 [get_ports {led[1]}]
set_property IOSTANDARD LVCMOS25 [get_ports {led[1]}]
set_property PACKAGE_PIN T16 [get_ports {led[2]}]
set_property IOSTANDARD LVCMOS25 [get_ports {led[2]}]
set_property PACKAGE_PIN U16 [get_ports {led[3]}]
set_property IOSTANDARD LVCMOS25 [get_ports {led[3]}]
set_property PACKAGE_PIN V15 [get_ports {led[4]}]
set_property IOSTANDARD LVCMOS25 [get_ports {led[4]}]
set_property PACKAGE_PIN W16 [get_ports {led[5]}]
set_property IOSTANDARD LVCMOS25 [get_ports {led[5]}]
set_property PACKAGE_PIN W15 [get_ports {led[6]}]
set_property IOSTANDARD LVCMOS25 [get_ports {led[6]}]
set_property PACKAGE_PIN Y13 [get_ports {led[7]}]
set_property IOSTANDARD LVCMOS25 [get_ports {led[7]}]

create_clock -period 10.000 [get_ports board_clk]
