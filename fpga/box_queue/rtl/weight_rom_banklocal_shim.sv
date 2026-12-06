// Pack-factorial corner: bank-local macro index (behavioral ROM).
// Not bit-identical to LUT-INIT weight_rom; isolates selector packing.
`default_nettype none
module weight_rom (
    input  wire [8:0]  macro_i,
    input  wire [10:0] addr,
    output wire [1:0]  trit
);
    weight_rom_bank_local u (.macro_i(macro_i), .addr(addr), .trit(trit));
endmodule
`default_nettype wire