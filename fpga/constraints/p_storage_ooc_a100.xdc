# Out-of-context P-storage wrapper on XC7A100T-CSG324 (Digilent Nexys A7 pinout).
# Tiny IO only; not a board bitstream. Same port names as p_storage_ooc.xdc (200T).

set_property PACKAGE_PIN E3 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -period 10.000 [get_ports clk]

set_property PACKAGE_PIN D4 [get_ports stim]
set_property IOSTANDARD LVCMOS33 [get_ports stim]

set_property PACKAGE_PIN C12 [get_ports rst_n]
set_property IOSTANDARD LVCMOS33 [get_ports rst_n]

set_property PACKAGE_PIN H17 [get_ports {probe[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {probe[0]}]
set_property PACKAGE_PIN K15 [get_ports {probe[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {probe[1]}]
set_property PACKAGE_PIN J13 [get_ports {probe[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {probe[2]}]
set_property PACKAGE_PIN N14 [get_ports {probe[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {probe[3]}]
set_property PACKAGE_PIN R18 [get_ports {probe[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {probe[4]}]
set_property PACKAGE_PIN V17 [get_ports {probe[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {probe[5]}]
set_property PACKAGE_PIN U17 [get_ports {probe[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {probe[6]}]
set_property PACKAGE_PIN U16 [get_ports {probe[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {probe[7]}]