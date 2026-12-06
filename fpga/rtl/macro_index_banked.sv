// Bank-local macro index: 4 layer banks x 80 macros (same numeric macro_i as chip_core).
`default_nettype none
module macro_index_banked (
    input  logic [8:0] macro_i,
    output logic [1:0] layer_bank,
    output logic [6:0] macro_in_bank
);
    assign layer_bank = macro_i[8:7];
    assign macro_in_bank = macro_i[6:0];
endmodule
`default_nettype wire