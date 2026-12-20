// Yosys techmap: behavioral INIT-P leaf -> Xilinx LUT6_2 primitive.
module lut6_trit_cell (
    input  wire [4:0] col,
    input  wire       vcc,
    output wire       o5,
    output wire       o6
);
    parameter [63:0] INIT = 0;
    LUT6_2 #(.INIT(INIT)) _TECHMAP_REPLACE_ (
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