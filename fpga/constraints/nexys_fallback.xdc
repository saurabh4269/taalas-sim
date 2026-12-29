# Nexys Video XC7A200T-1SBG484C — fallback board (one projection + golden checker).
# Pins: R4 clk, G4 cpu_resetn, V18 uart_rx, AA19 uart_tx (Digilent master).

set_property PACKAGE_PIN R4 [get_ports board_clk]
set_property IOSTANDARD LVCMOS33 [get_ports board_clk]
set_property PACKAGE_PIN G4 [get_ports cpu_resetn]
set_property IOSTANDARD LVCMOS15 [get_ports cpu_resetn]
set_property PACKAGE_PIN V18 [get_ports uart_rx]
set_property IOSTANDARD LVCMOS33 [get_ports uart_rx]
set_property PACKAGE_PIN AA19 [get_ports uart_tx]
set_property IOSTANDARD LVCMOS33 [get_ports uart_tx]

# User LEDs (status from golden checker); pins from nexys_bringup.xdc
set_property PACKAGE_PIN T14 [get_ports {status_led[0]}]
set_property IOSTANDARD LVCMOS25 [get_ports {status_led[0]}]
set_property PACKAGE_PIN T15 [get_ports {status_led[1]}]
set_property IOSTANDARD LVCMOS25 [get_ports {status_led[1]}]
set_property PACKAGE_PIN T16 [get_ports {status_led[2]}]
set_property IOSTANDARD LVCMOS25 [get_ports {status_led[2]}]
set_property PACKAGE_PIN U16 [get_ports {status_led[3]}]
set_property IOSTANDARD LVCMOS25 [get_ports {status_led[3]}]
set_property PACKAGE_PIN V15 [get_ports {status_led[4]}]
set_property IOSTANDARD LVCMOS25 [get_ports {status_led[4]}]
set_property PACKAGE_PIN W16 [get_ports {status_led[5]}]
set_property IOSTANDARD LVCMOS25 [get_ports {status_led[5]}]
set_property PACKAGE_PIN W15 [get_ports {status_led[6]}]
set_property IOSTANDARD LVCMOS25 [get_ports {status_led[6]}]
set_property PACKAGE_PIN Y13 [get_ports {status_led[7]}]
set_property IOSTANDARD LVCMOS25 [get_ports {status_led[7]}]

create_clock -period 10.000 -name board_clk [get_ports board_clk]
# B25 core (MMCM /4): 25 MHz processing clock (projected; verify in nextpnr report).
create_clock -period 40.000 -name core_clk [get_nets core_clk]