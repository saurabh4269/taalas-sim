// Yosys techmap: behavioral INIT-S bit plane -> Xilinx LUT6 primitive.
module lut6_bit_plane #(
    parameter bit [63:0] INIT = 64'h0
) (
    input  wire [5:0] addr,
    output wire       out
);
    LUT6 #(.INIT(INIT)) _TECHMAP_REPLACE_ (
        .I0(addr[0]),
        .I1(addr[1]),
        .I2(addr[2]),
        .I3(addr[3]),
        .I4(addr[4]),
        .I5(addr[5]),
        .O(out)
    );
endmodule