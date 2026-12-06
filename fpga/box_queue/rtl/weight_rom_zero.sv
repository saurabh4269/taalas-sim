// Weightless control for the pack matrix. Combinational contract, no
// LUT6_2 and no memory. trit is 0 for every address.
`default_nettype none
module weight_rom (
    input  wire [8:0]  macro_i,
    input  wire [10:0] addr,
    output wire [1:0]  trit
);
    assign trit = {macro_i[0], addr[0]} & 2'b00;
endmodule
`default_nettype wire
