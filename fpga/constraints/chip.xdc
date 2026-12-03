# Clock for the box place-and-route. 20 ns is a starting constraint, not a
# measured fmax. Pin LOCs are board-specific and are not filled in here;
# nextpnr-xilinx will need them before it can write a bitstream for a board.
create_clock -period 20.000 -name clk [get_ports clk]
