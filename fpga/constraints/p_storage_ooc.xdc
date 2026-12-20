# Out-of-context P-storage wrapper. Tiny IO only, so nextpnr-himbaechel
# will not abort with "unconstrained IO not supported".
# Pins are Digilent Nexys Video (XC7A200T-1SBG484C); this is not a board build.
# clk = R4 100 MHz, stim = UART rx, probe = 8 user LEDs.

set_property PACKAGE_PIN R4 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -period 10.000 [get_ports clk]

set_property PACKAGE_PIN V18 [get_ports stim]
set_property IOSTANDARD LVCMOS33 [get_ports stim]

set_property PACKAGE_PIN N17 [get_ports rst_n]
set_property IOSTANDARD LVCMOS33 [get_ports rst_n]

set_property PACKAGE_PIN T14 [get_ports {probe[0]}]
set_property IOSTANDARD LVCMOS25 [get_ports {probe[0]}]
set_property PACKAGE_PIN T15 [get_ports {probe[1]}]
set_property IOSTANDARD LVCMOS25 [get_ports {probe[1]}]
set_property PACKAGE_PIN T16 [get_ports {probe[2]}]
set_property IOSTANDARD LVCMOS25 [get_ports {probe[2]}]
set_property PACKAGE_PIN U16 [get_ports {probe[3]}]
set_property IOSTANDARD LVCMOS25 [get_ports {probe[3]}]
set_property PACKAGE_PIN V15 [get_ports {probe[4]}]
set_property IOSTANDARD LVCMOS25 [get_ports {probe[4]}]
set_property PACKAGE_PIN W16 [get_ports {probe[5]}]
set_property IOSTANDARD LVCMOS25 [get_ports {probe[5]}]
set_property PACKAGE_PIN W15 [get_ports {probe[6]}]
set_property IOSTANDARD LVCMOS25 [get_ports {probe[6]}]
set_property PACKAGE_PIN Y13 [get_ports {probe[7]}]
set_property IOSTANDARD LVCMOS25 [get_ports {probe[7]}]
