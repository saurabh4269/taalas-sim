# Digilent Nexys Video Rev. A (XC7A200T-1SBG484C).
# Pins from https://github.com/Digilent/digilent-xdc/blob/master/Nexys-Video-Master.xdc
# Core uses nexys_clk_shell cohort B25 (projected 25 MHz from 100 MHz MMCM). UART
# CLKS_PER_BIT=217 gives ~115200 baud at 25 MHz (projected).
# nextpnr may ignore create_generated_clock; qualify timing after route (S0 §11.2).
# cpu_resetn is the CPU_RESETN button (G4, active low, LVCMOS15).
# FPGA uart_tx = AA19 (Sch=uart_rx_out); FPGA uart_rx = V18 (Sch=uart_tx_in).
# nextpnr-himbaechel ignores create_generated_clock; do not drop the /4 divider
# to silence that warning. Time core_clk at 25 MHz after the board run.

set_property PACKAGE_PIN R4 [get_ports board_clk]
set_property IOSTANDARD LVCMOS33 [get_ports board_clk]

set_property PACKAGE_PIN G4 [get_ports cpu_resetn]
set_property IOSTANDARD LVCMOS15 [get_ports cpu_resetn]

set_property PACKAGE_PIN V18 [get_ports uart_rx]
set_property IOSTANDARD LVCMOS33 [get_ports uart_rx]
set_property PACKAGE_PIN AA19 [get_ports uart_tx]
set_property IOSTANDARD LVCMOS33 [get_ports uart_tx]

create_clock -period 10.000 [get_ports board_clk]
# Intended processing clock for B25 (projected; verify against routed netlist):
# create_generated_clock -name core_clk -multiply_by 1 -divide_by 4 [get_pins ...]
