// Four LUT6_2 cells, two ways of tying I5.
// rom4_vcc drives I5 from a kept VCC. rom4_literal ties I5 to 1'b1.
// The INIT values are fixed. This is not the model ROM.
`default_nettype none

module rom4_vcc (
    input  wire [6:0] addr,
    output wire [1:0] trit
);
    wire vcc;
    wire [3:0] b0, b1;
    wire [1:0] row;
    (* keep *) VCC u_vcc (.P(vcc));
    (* keep *) LUT6_2 #(.INIT(64'h0000000f00000001)) u0 (
        .I0(addr[0]), .I1(addr[1]), .I2(addr[2]), .I3(addr[3]), .I4(addr[4]),
        .I5(vcc), .O5(b0[0]), .O6(b1[0]));
    (* keep *) LUT6_2 #(.INIT(64'h000000f000000010)) u1 (
        .I0(addr[0]), .I1(addr[1]), .I2(addr[2]), .I3(addr[3]), .I4(addr[4]),
        .I5(vcc), .O5(b0[1]), .O6(b1[1]));
    (* keep *) LUT6_2 #(.INIT(64'h00000f0000000100)) u2 (
        .I0(addr[0]), .I1(addr[1]), .I2(addr[2]), .I3(addr[3]), .I4(addr[4]),
        .I5(vcc), .O5(b0[2]), .O6(b1[2]));
    (* keep *) LUT6_2 #(.INIT(64'h0000f00000000100)) u3 (
        .I0(addr[0]), .I1(addr[1]), .I2(addr[2]), .I3(addr[3]), .I4(addr[4]),
        .I5(vcc), .O5(b0[3]), .O6(b1[3]));
    assign row = {b1[addr[6:5]], b0[addr[6:5]]};
    assign trit = row;
endmodule

module rom4_literal (
    input  wire [6:0] addr,
    output wire [1:0] trit
);
    wire [3:0] b0, b1;
    wire [1:0] row;
    (* keep *) LUT6_2 #(.INIT(64'h0000000f00000001)) u0 (
        .I0(addr[0]), .I1(addr[1]), .I2(addr[2]), .I3(addr[3]), .I4(addr[4]),
        .I5(1'b1), .O5(b0[0]), .O6(b1[0]));
    (* keep *) LUT6_2 #(.INIT(64'h000000f000000010)) u1 (
        .I0(addr[0]), .I1(addr[1]), .I2(addr[2]), .I3(addr[3]), .I4(addr[4]),
        .I5(1'b1), .O5(b0[1]), .O6(b1[1]));
    (* keep *) LUT6_2 #(.INIT(64'h00000f0000000100)) u2 (
        .I0(addr[0]), .I1(addr[1]), .I2(addr[2]), .I3(addr[3]), .I4(addr[4]),
        .I5(1'b1), .O5(b0[2]), .O6(b1[2]));
    (* keep *) LUT6_2 #(.INIT(64'h0000f00000000100)) u3 (
        .I0(addr[0]), .I1(addr[1]), .I2(addr[2]), .I3(addr[3]), .I4(addr[4]),
        .I5(1'b1), .O5(b0[3]), .O6(b1[3]));
    assign row = {b1[addr[6:5]], b0[addr[6:5]]};
    assign trit = row;
endmodule
`default_nettype wire
