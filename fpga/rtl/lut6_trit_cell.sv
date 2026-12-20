// INIT-P LUT6_2 leaf (O5/O6 packing) and INIT-S single-plane LUT6 bit cell.
// Behavioral models match Xilinx INIT semantics for simulation.
`default_nettype none

(* keep_hierarchy = "yes" *)
module lut6_bit_plane #(
    parameter bit [63:0] INIT = 64'h0
) (
    input  wire [5:0] addr,
    output wire       out
);
    assign out = INIT[addr];
endmodule

`ifdef WEIGHT_STORAGE_XILINX_PRIM
module lut6_bit_plane_prim #(
    parameter bit [63:0] INIT = 64'h0
) (
    input  wire [5:0] addr,
    output wire       out
);
    (* keep *)
    LUT6 #(
        .INIT(INIT)
    ) u (
        .I0(addr[0]),
        .I1(addr[1]),
        .I2(addr[2]),
        .I3(addr[3]),
        .I4(addr[4]),
        .I5(addr[5]),
        .O6(out)
    );
endmodule
`endif

(* keep_hierarchy = "yes" *)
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