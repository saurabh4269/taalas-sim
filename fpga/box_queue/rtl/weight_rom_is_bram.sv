`default_nettype none
module weight_rom (
    input  wire        clk,
    input  wire [8:0]  macro_i,
    input  wire [10:0] addr,
    output logic [1:0] trit
);
    weight_rom_bram u (.clk(clk), .macro_i(macro_i), .addr(addr), .trit(trit));
endmodule
`default_nettype wire
