// Two-level ROM selector: layer bank then macro-in-bank (prototype for routing study).
// Behavioral model matches weight_rom for bit-exact sim when banks are 80 macros each.
`default_nettype none
module weight_rom_bank_local (
    input  logic [8:0]  macro_i,
    input  logic [10:0] addr,
    output logic [1:0]  trit
);
    logic [1:0] weight_mem [0:655359];
    initial begin
        `include "weights_init.svh"
    end
    wire [1:0] layer_bank = macro_i[8:7];
    wire [6:0] macro_in_bank = macro_i[6:0];
    wire [8:0] flat_idx = {layer_bank, macro_in_bank};
    assign trit = weight_mem[{flat_idx, addr}];
endmodule
`default_nettype wire