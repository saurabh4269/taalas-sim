// One ternary weight at LUT6_2 O5/O6 packing (INIT[addr], INIT[32+addr]).
// Simulation: behavioral decode. Synthesis OOC uses generated LUT6_2 instances.
`default_nettype none

module lut6_trit_cell #(
    parameter bit [63:0] INIT = 64'h0
) (
    input  wire [4:0]  col,
    input  wire        vcc,
    output wire        o5,
    output wire        o6
);
    assign o5 = INIT[col];
    assign o6 = INIT[32+col];
endmodule

`ifdef WEIGHT_STORAGE_XILINX_PRIM
module lut6_trit_cell_prim #(
    parameter bit [63:0] INIT = 64'h0
) (
    input  wire [4:0] col,
    input  wire       vcc,
    output wire       o5,
    output wire       o6
);
    (* keep *)
    LUT6_2 #(
        .INIT(INIT)
    ) u (
        .I0(col[0]),
        .I1(col[1]),
        .I2(col[2]),
        .I3(col[3]),
        .I4(col[4]),
        .I5(vcc),
        .O5(o5),
        .O6(o6)
    );
endmodule
`endif

`default_nettype wire