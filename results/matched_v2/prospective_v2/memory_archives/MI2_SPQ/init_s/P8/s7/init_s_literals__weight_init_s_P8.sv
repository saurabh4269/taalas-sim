`default_nettype none
// INIT-S aligned storage: 512 projected LUT6 leaves, P=8, Dw=2048.
(* keep_hierarchy = "yes" *)
module weight_init_s_read_p #(
  parameter int P = 1,
  parameter int N_TRITS = 16384,
  parameter int ADDR_W = 11
) (
  input  wire             clk,
  input  wire [ADDR_W-1:0] word_addr,
  output logic [2*P-1:0] trit_pack
);
  logic [P-1:0] lane_b0;
  logic [P-1:0] lane_b1;
  wire [31:0] grp_sel = word_addr[ADDR_W-1:6];
  wire u_s0_g0_p0_y, u_s0_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g0_p0 (.addr(word_addr[5:0]), .out(u_s0_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g0_p1 (.addr(word_addr[5:0]), .out(u_s0_g0_p1_y));
`endif
  wire u_s0_g1_p0_y, u_s0_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g1_p0 (.addr(word_addr[5:0]), .out(u_s0_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g1_p1 (.addr(word_addr[5:0]), .out(u_s0_g1_p1_y));
`endif
  wire u_s0_g2_p0_y, u_s0_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h529002026002140a)) u_s0_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0100100810440000)) u_s0_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h529002026002140a)) u_s0_g2_p0 (.addr(word_addr[5:0]), .out(u_s0_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0100100810440000)) u_s0_g2_p1 (.addr(word_addr[5:0]), .out(u_s0_g2_p1_y));
`endif
  wire u_s0_g3_p0_y, u_s0_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1002000041414020)) u_s0_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h044c800808040000)) u_s0_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1002000041414020)) u_s0_g3_p0 (.addr(word_addr[5:0]), .out(u_s0_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h044c800808040000)) u_s0_g3_p1 (.addr(word_addr[5:0]), .out(u_s0_g3_p1_y));
`endif
  wire u_s0_g4_p0_y, u_s0_g4_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g4_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g4_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g4_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g4_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g4_p0 (.addr(word_addr[5:0]), .out(u_s0_g4_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g4_p1 (.addr(word_addr[5:0]), .out(u_s0_g4_p1_y));
`endif
  wire u_s0_g5_p0_y, u_s0_g5_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g5_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g5_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g5_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g5_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g5_p0 (.addr(word_addr[5:0]), .out(u_s0_g5_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g5_p1 (.addr(word_addr[5:0]), .out(u_s0_g5_p1_y));
`endif
  wire u_s0_g6_p0_y, u_s0_g6_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6240100840801020)) u_s0_g6_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g6_p0_y));
  (* keep *) LUT6 #(.INIT(64'h119026002040040a)) u_s0_g6_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g6_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6240100840801020)) u_s0_g6_p0 (.addr(word_addr[5:0]), .out(u_s0_g6_p0_y));
  lut6_bit_plane #(.INIT(64'h119026002040040a)) u_s0_g6_p1 (.addr(word_addr[5:0]), .out(u_s0_g6_p1_y));
`endif
  wire u_s0_g7_p0_y, u_s0_g7_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h044680008c004000)) u_s0_g7_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g7_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0089020040418020)) u_s0_g7_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g7_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h044680008c004000)) u_s0_g7_p0 (.addr(word_addr[5:0]), .out(u_s0_g7_p0_y));
  lut6_bit_plane #(.INIT(64'h0089020040418020)) u_s0_g7_p1 (.addr(word_addr[5:0]), .out(u_s0_g7_p1_y));
`endif
  wire u_s0_g8_p0_y, u_s0_g8_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g8_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g8_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g8_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g8_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g8_p0 (.addr(word_addr[5:0]), .out(u_s0_g8_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g8_p1 (.addr(word_addr[5:0]), .out(u_s0_g8_p1_y));
`endif
  wire u_s0_g9_p0_y, u_s0_g9_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g9_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g9_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g9_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g9_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g9_p0 (.addr(word_addr[5:0]), .out(u_s0_g9_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g9_p1 (.addr(word_addr[5:0]), .out(u_s0_g9_p1_y));
`endif
  wire u_s0_g10_p0_y, u_s0_g10_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h01901418b2c08403)) u_s0_g10_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g10_p0_y));
  (* keep *) LUT6 #(.INIT(64'h52652222402200e0)) u_s0_g10_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g10_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h01901418b2c08403)) u_s0_g10_p0 (.addr(word_addr[5:0]), .out(u_s0_g10_p0_y));
  lut6_bit_plane #(.INIT(64'h52652222402200e0)) u_s0_g10_p1 (.addr(word_addr[5:0]), .out(u_s0_g10_p1_y));
`endif
  wire u_s0_g11_p0_y, u_s0_g11_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1408204a0c440130)) u_s0_g11_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g11_p0_y));
  (* keep *) LUT6 #(.INIT(64'h42c60a000101c000)) u_s0_g11_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g11_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1408204a0c440130)) u_s0_g11_p0 (.addr(word_addr[5:0]), .out(u_s0_g11_p0_y));
  lut6_bit_plane #(.INIT(64'h42c60a000101c000)) u_s0_g11_p1 (.addr(word_addr[5:0]), .out(u_s0_g11_p1_y));
`endif
  wire u_s0_g12_p0_y, u_s0_g12_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g12_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g12_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g12_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g12_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g12_p0 (.addr(word_addr[5:0]), .out(u_s0_g12_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g12_p1 (.addr(word_addr[5:0]), .out(u_s0_g12_p1_y));
`endif
  wire u_s0_g13_p0_y, u_s0_g13_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g13_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g13_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g13_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g13_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g13_p0 (.addr(word_addr[5:0]), .out(u_s0_g13_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g13_p1 (.addr(word_addr[5:0]), .out(u_s0_g13_p1_y));
`endif
  wire u_s0_g14_p0_y, u_s0_g14_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0180150062840401)) u_s0_g14_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g14_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5261402a00620022)) u_s0_g14_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g14_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0180150062840401)) u_s0_g14_p0 (.addr(word_addr[5:0]), .out(u_s0_g14_p0_y));
  lut6_bit_plane #(.INIT(64'h5261402a00620022)) u_s0_g14_p1 (.addr(word_addr[5:0]), .out(u_s0_g14_p1_y));
`endif
  wire u_s0_g15_p0_y, u_s0_g15_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h100c000808000030)) u_s0_g15_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g15_p0_y));
  (* keep *) LUT6 #(.INIT(64'h400282000000c000)) u_s0_g15_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g15_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h100c000808000030)) u_s0_g15_p0 (.addr(word_addr[5:0]), .out(u_s0_g15_p0_y));
  lut6_bit_plane #(.INIT(64'h400282000000c000)) u_s0_g15_p1 (.addr(word_addr[5:0]), .out(u_s0_g15_p1_y));
`endif
  wire u_s0_g16_p0_y, u_s0_g16_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g16_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g16_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g16_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g16_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g16_p0 (.addr(word_addr[5:0]), .out(u_s0_g16_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g16_p1 (.addr(word_addr[5:0]), .out(u_s0_g16_p1_y));
`endif
  wire u_s0_g17_p0_y, u_s0_g17_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g17_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g17_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g17_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g17_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g17_p0 (.addr(word_addr[5:0]), .out(u_s0_g17_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g17_p1 (.addr(word_addr[5:0]), .out(u_s0_g17_p1_y));
`endif
  wire u_s0_g18_p0_y, u_s0_g18_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4251020a10000402)) u_s0_g18_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g18_p0_y));
  (* keep *) LUT6 #(.INIT(64'h01801010e06280a9)) u_s0_g18_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g18_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4251020a10000402)) u_s0_g18_p0 (.addr(word_addr[5:0]), .out(u_s0_g18_p0_y));
  lut6_bit_plane #(.INIT(64'h01801010e06280a9)) u_s0_g18_p1 (.addr(word_addr[5:0]), .out(u_s0_g18_p1_y));
`endif
  wire u_s0_g19_p0_y, u_s0_g19_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h12c38a0849444000)) u_s0_g19_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g19_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4408000004010930)) u_s0_g19_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g19_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h12c38a0849444000)) u_s0_g19_p0 (.addr(word_addr[5:0]), .out(u_s0_g19_p0_y));
  lut6_bit_plane #(.INIT(64'h4408000004010930)) u_s0_g19_p1 (.addr(word_addr[5:0]), .out(u_s0_g19_p1_y));
`endif
  wire u_s0_g20_p0_y, u_s0_g20_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g20_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g20_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g20_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g20_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g20_p0 (.addr(word_addr[5:0]), .out(u_s0_g20_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g20_p1 (.addr(word_addr[5:0]), .out(u_s0_g20_p1_y));
`endif
  wire u_s0_g21_p0_y, u_s0_g21_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g21_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g21_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g21_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g21_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g21_p0 (.addr(word_addr[5:0]), .out(u_s0_g21_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g21_p1 (.addr(word_addr[5:0]), .out(u_s0_g21_p1_y));
`endif
  wire u_s0_g22_p0_y, u_s0_g22_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0180000010001400)) u_s0_g22_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g22_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000100000020020)) u_s0_g22_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g22_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0180000010001400)) u_s0_g22_p0 (.addr(word_addr[5:0]), .out(u_s0_g22_p0_y));
  lut6_bit_plane #(.INIT(64'h0000100000020020)) u_s0_g22_p1 (.addr(word_addr[5:0]), .out(u_s0_g22_p1_y));
`endif
  wire u_s0_g23_p0_y, u_s0_g23_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4688020008010020)) u_s0_g23_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g23_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0040200004040100)) u_s0_g23_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g23_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4688020008010020)) u_s0_g23_p0 (.addr(word_addr[5:0]), .out(u_s0_g23_p0_y));
  lut6_bit_plane #(.INIT(64'h0040200004040100)) u_s0_g23_p1 (.addr(word_addr[5:0]), .out(u_s0_g23_p1_y));
`endif
  wire u_s0_g24_p0_y, u_s0_g24_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g24_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g24_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g24_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g24_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g24_p0 (.addr(word_addr[5:0]), .out(u_s0_g24_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g24_p1 (.addr(word_addr[5:0]), .out(u_s0_g24_p1_y));
`endif
  wire u_s0_g25_p0_y, u_s0_g25_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g25_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g25_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g25_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g25_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g25_p0 (.addr(word_addr[5:0]), .out(u_s0_g25_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g25_p1 (.addr(word_addr[5:0]), .out(u_s0_g25_p1_y));
`endif
  wire u_s0_g26_p0_y, u_s0_g26_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0080020030801400)) u_s0_g26_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g26_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1110100080000000)) u_s0_g26_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g26_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0080020030801400)) u_s0_g26_p0 (.addr(word_addr[5:0]), .out(u_s0_g26_p0_y));
  lut6_bit_plane #(.INIT(64'h1110100080000000)) u_s0_g26_p1 (.addr(word_addr[5:0]), .out(u_s0_g26_p1_y));
`endif
  wire u_s0_g27_p0_y, u_s0_g27_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5007020804040020)) u_s0_g27_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g27_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0240000200408000)) u_s0_g27_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g27_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5007020804040020)) u_s0_g27_p0 (.addr(word_addr[5:0]), .out(u_s0_g27_p0_y));
  lut6_bit_plane #(.INIT(64'h0240000200408000)) u_s0_g27_p1 (.addr(word_addr[5:0]), .out(u_s0_g27_p1_y));
`endif
  wire u_s0_g28_p0_y, u_s0_g28_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g28_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g28_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g28_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g28_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g28_p0 (.addr(word_addr[5:0]), .out(u_s0_g28_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g28_p1 (.addr(word_addr[5:0]), .out(u_s0_g28_p1_y));
`endif
  wire u_s0_g29_p0_y, u_s0_g29_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g29_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g29_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g29_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g29_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g29_p0 (.addr(word_addr[5:0]), .out(u_s0_g29_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g29_p1 (.addr(word_addr[5:0]), .out(u_s0_g29_p1_y));
`endif
  wire u_s0_g30_p0_y, u_s0_g30_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00c0000800000400)) u_s0_g30_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g30_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000110000400000)) u_s0_g30_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g30_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00c0000800000400)) u_s0_g30_p0 (.addr(word_addr[5:0]), .out(u_s0_g30_p0_y));
  lut6_bit_plane #(.INIT(64'h0000110000400000)) u_s0_g30_p1 (.addr(word_addr[5:0]), .out(u_s0_g30_p1_y));
`endif
  wire u_s0_g31_p0_y, u_s0_g31_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1080000800040000)) u_s0_g31_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g31_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g31_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g31_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1080000800040000)) u_s0_g31_p0 (.addr(word_addr[5:0]), .out(u_s0_g31_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g31_p1 (.addr(word_addr[5:0]), .out(u_s0_g31_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      5'd0: begin lane_b0[0] = u_s0_g0_p0_y; lane_b1[0] = u_s0_g0_p1_y; end
      5'd1: begin lane_b0[0] = u_s0_g1_p0_y; lane_b1[0] = u_s0_g1_p1_y; end
      5'd2: begin lane_b0[0] = u_s0_g2_p0_y; lane_b1[0] = u_s0_g2_p1_y; end
      5'd3: begin lane_b0[0] = u_s0_g3_p0_y; lane_b1[0] = u_s0_g3_p1_y; end
      5'd4: begin lane_b0[0] = u_s0_g4_p0_y; lane_b1[0] = u_s0_g4_p1_y; end
      5'd5: begin lane_b0[0] = u_s0_g5_p0_y; lane_b1[0] = u_s0_g5_p1_y; end
      5'd6: begin lane_b0[0] = u_s0_g6_p0_y; lane_b1[0] = u_s0_g6_p1_y; end
      5'd7: begin lane_b0[0] = u_s0_g7_p0_y; lane_b1[0] = u_s0_g7_p1_y; end
      5'd8: begin lane_b0[0] = u_s0_g8_p0_y; lane_b1[0] = u_s0_g8_p1_y; end
      5'd9: begin lane_b0[0] = u_s0_g9_p0_y; lane_b1[0] = u_s0_g9_p1_y; end
      5'd10: begin lane_b0[0] = u_s0_g10_p0_y; lane_b1[0] = u_s0_g10_p1_y; end
      5'd11: begin lane_b0[0] = u_s0_g11_p0_y; lane_b1[0] = u_s0_g11_p1_y; end
      5'd12: begin lane_b0[0] = u_s0_g12_p0_y; lane_b1[0] = u_s0_g12_p1_y; end
      5'd13: begin lane_b0[0] = u_s0_g13_p0_y; lane_b1[0] = u_s0_g13_p1_y; end
      5'd14: begin lane_b0[0] = u_s0_g14_p0_y; lane_b1[0] = u_s0_g14_p1_y; end
      5'd15: begin lane_b0[0] = u_s0_g15_p0_y; lane_b1[0] = u_s0_g15_p1_y; end
      5'd16: begin lane_b0[0] = u_s0_g16_p0_y; lane_b1[0] = u_s0_g16_p1_y; end
      5'd17: begin lane_b0[0] = u_s0_g17_p0_y; lane_b1[0] = u_s0_g17_p1_y; end
      5'd18: begin lane_b0[0] = u_s0_g18_p0_y; lane_b1[0] = u_s0_g18_p1_y; end
      5'd19: begin lane_b0[0] = u_s0_g19_p0_y; lane_b1[0] = u_s0_g19_p1_y; end
      5'd20: begin lane_b0[0] = u_s0_g20_p0_y; lane_b1[0] = u_s0_g20_p1_y; end
      5'd21: begin lane_b0[0] = u_s0_g21_p0_y; lane_b1[0] = u_s0_g21_p1_y; end
      5'd22: begin lane_b0[0] = u_s0_g22_p0_y; lane_b1[0] = u_s0_g22_p1_y; end
      5'd23: begin lane_b0[0] = u_s0_g23_p0_y; lane_b1[0] = u_s0_g23_p1_y; end
      5'd24: begin lane_b0[0] = u_s0_g24_p0_y; lane_b1[0] = u_s0_g24_p1_y; end
      5'd25: begin lane_b0[0] = u_s0_g25_p0_y; lane_b1[0] = u_s0_g25_p1_y; end
      5'd26: begin lane_b0[0] = u_s0_g26_p0_y; lane_b1[0] = u_s0_g26_p1_y; end
      5'd27: begin lane_b0[0] = u_s0_g27_p0_y; lane_b1[0] = u_s0_g27_p1_y; end
      5'd28: begin lane_b0[0] = u_s0_g28_p0_y; lane_b1[0] = u_s0_g28_p1_y; end
      5'd29: begin lane_b0[0] = u_s0_g29_p0_y; lane_b1[0] = u_s0_g29_p1_y; end
      5'd30: begin lane_b0[0] = u_s0_g30_p0_y; lane_b1[0] = u_s0_g30_p1_y; end
      5'd31: begin lane_b0[0] = u_s0_g31_p0_y; lane_b1[0] = u_s0_g31_p1_y; end
      default: begin lane_b0[0] = 1'b0; lane_b1[0] = 1'b0; end
    endcase
  end
  wire u_s1_g0_p0_y, u_s1_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g0_p0 (.addr(word_addr[5:0]), .out(u_s1_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g0_p1 (.addr(word_addr[5:0]), .out(u_s1_g0_p1_y));
`endif
  wire u_s1_g1_p0_y, u_s1_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g1_p0 (.addr(word_addr[5:0]), .out(u_s1_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g1_p1 (.addr(word_addr[5:0]), .out(u_s1_g1_p1_y));
`endif
  wire u_s1_g2_p0_y, u_s1_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h11002000b0400042)) u_s1_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6200000840201020)) u_s1_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h11002000b0400042)) u_s1_g2_p0 (.addr(word_addr[5:0]), .out(u_s1_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h6200000840201020)) u_s1_g2_p1 (.addr(word_addr[5:0]), .out(u_s1_g2_p1_y));
`endif
  wire u_s1_g3_p0_y, u_s1_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4089020000008020)) u_s1_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1404000009004000)) u_s1_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4089020000008020)) u_s1_g3_p0 (.addr(word_addr[5:0]), .out(u_s1_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h1404000009004000)) u_s1_g3_p1 (.addr(word_addr[5:0]), .out(u_s1_g3_p1_y));
`endif
  wire u_s1_g4_p0_y, u_s1_g4_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g4_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g4_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g4_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g4_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g4_p0 (.addr(word_addr[5:0]), .out(u_s1_g4_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g4_p1 (.addr(word_addr[5:0]), .out(u_s1_g4_p1_y));
`endif
  wire u_s1_g5_p0_y, u_s1_g5_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g5_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g5_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g5_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g5_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g5_p0 (.addr(word_addr[5:0]), .out(u_s1_g5_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g5_p1 (.addr(word_addr[5:0]), .out(u_s1_g5_p1_y));
`endif
  wire u_s1_g6_p0_y, u_s1_g6_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h108022002002040a)) u_s1_g6_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g6_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2000100810800020)) u_s1_g6_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g6_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h108022002002040a)) u_s1_g6_p0 (.addr(word_addr[5:0]), .out(u_s1_g6_p0_y));
  lut6_bit_plane #(.INIT(64'h2000100810800020)) u_s1_g6_p1 (.addr(word_addr[5:0]), .out(u_s1_g6_p1_y));
`endif
  wire u_s1_g7_p0_y, u_s1_g7_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1001000041010020)) u_s1_g7_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g7_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0040800800040000)) u_s1_g7_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g7_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1001000041010020)) u_s1_g7_p0 (.addr(word_addr[5:0]), .out(u_s1_g7_p0_y));
  lut6_bit_plane #(.INIT(64'h0040800800040000)) u_s1_g7_p1 (.addr(word_addr[5:0]), .out(u_s1_g7_p1_y));
`endif
  wire u_s1_g8_p0_y, u_s1_g8_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g8_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g8_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g8_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g8_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g8_p0 (.addr(word_addr[5:0]), .out(u_s1_g8_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g8_p1 (.addr(word_addr[5:0]), .out(u_s1_g8_p1_y));
`endif
  wire u_s1_g9_p0_y, u_s1_g9_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g9_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g9_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g9_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g9_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g9_p0 (.addr(word_addr[5:0]), .out(u_s1_g9_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g9_p1 (.addr(word_addr[5:0]), .out(u_s1_g9_p1_y));
`endif
  wire u_s1_g10_p0_y, u_s1_g10_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5110000800800403)) u_s1_g10_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g10_p0_y));
  (* keep *) LUT6 #(.INIT(64'h00e00002402a0000)) u_s1_g10_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g10_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5110000800800403)) u_s1_g10_p0 (.addr(word_addr[5:0]), .out(u_s1_g10_p0_y));
  lut6_bit_plane #(.INIT(64'h00e00002402a0000)) u_s1_g10_p1 (.addr(word_addr[5:0]), .out(u_s1_g10_p1_y));
`endif
  wire u_s1_g11_p0_y, u_s1_g11_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0200800005400020)) u_s1_g11_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g11_p0_y));
  (* keep *) LUT6 #(.INIT(64'h448e020800000010)) u_s1_g11_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g11_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0200800005400020)) u_s1_g11_p0 (.addr(word_addr[5:0]), .out(u_s1_g11_p0_y));
  lut6_bit_plane #(.INIT(64'h448e020800000010)) u_s1_g11_p1 (.addr(word_addr[5:0]), .out(u_s1_g11_p1_y));
`endif
  wire u_s1_g12_p0_y, u_s1_g12_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g12_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g12_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g12_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g12_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g12_p0 (.addr(word_addr[5:0]), .out(u_s1_g12_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g12_p1 (.addr(word_addr[5:0]), .out(u_s1_g12_p1_y));
`endif
  wire u_s1_g13_p0_y, u_s1_g13_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g13_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g13_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g13_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g13_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g13_p0 (.addr(word_addr[5:0]), .out(u_s1_g13_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g13_p1 (.addr(word_addr[5:0]), .out(u_s1_g13_p1_y));
`endif
  wire u_s1_g14_p0_y, u_s1_g14_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00e01200202a1480)) u_s1_g14_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g14_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5310000010000003)) u_s1_g14_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g14_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00e01200202a1480)) u_s1_g14_p0 (.addr(word_addr[5:0]), .out(u_s1_g14_p0_y));
  lut6_bit_plane #(.INIT(64'h5310000010000003)) u_s1_g14_p1 (.addr(word_addr[5:0]), .out(u_s1_g14_p1_y));
`endif
  wire u_s1_g15_p0_y, u_s1_g15_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h04ce020800010010)) u_s1_g15_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g15_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4200a0000540c020)) u_s1_g15_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g15_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h04ce020800010010)) u_s1_g15_p0 (.addr(word_addr[5:0]), .out(u_s1_g15_p0_y));
  lut6_bit_plane #(.INIT(64'h4200a0000540c020)) u_s1_g15_p1 (.addr(word_addr[5:0]), .out(u_s1_g15_p1_y));
`endif
  wire u_s1_g16_p0_y, u_s1_g16_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g16_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g16_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g16_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g16_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g16_p0 (.addr(word_addr[5:0]), .out(u_s1_g16_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g16_p1 (.addr(word_addr[5:0]), .out(u_s1_g16_p1_y));
`endif
  wire u_s1_g17_p0_y, u_s1_g17_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g17_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g17_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g17_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g17_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g17_p0 (.addr(word_addr[5:0]), .out(u_s1_g17_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g17_p1 (.addr(word_addr[5:0]), .out(u_s1_g17_p1_y));
`endif
  wire u_s1_g18_p0_y, u_s1_g18_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00001000c0420008)) u_s1_g18_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g18_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5040000810000400)) u_s1_g18_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g18_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00001000c0420008)) u_s1_g18_p0 (.addr(word_addr[5:0]), .out(u_s1_g18_p0_y));
  lut6_bit_plane #(.INIT(64'h5040000810000400)) u_s1_g18_p1 (.addr(word_addr[5:0]), .out(u_s1_g18_p1_y));
`endif
  wire u_s1_g19_p0_y, u_s1_g19_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0008000004000110)) u_s1_g19_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g19_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0280820808440000)) u_s1_g19_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g19_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0008000004000110)) u_s1_g19_p0 (.addr(word_addr[5:0]), .out(u_s1_g19_p0_y));
  lut6_bit_plane #(.INIT(64'h0280820808440000)) u_s1_g19_p1 (.addr(word_addr[5:0]), .out(u_s1_g19_p1_y));
`endif
  wire u_s1_g20_p0_y, u_s1_g20_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g20_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g20_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g20_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g20_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g20_p0 (.addr(word_addr[5:0]), .out(u_s1_g20_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g20_p1 (.addr(word_addr[5:0]), .out(u_s1_g20_p1_y));
`endif
  wire u_s1_g21_p0_y, u_s1_g21_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g21_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g21_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g21_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g21_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g21_p0 (.addr(word_addr[5:0]), .out(u_s1_g21_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g21_p1 (.addr(word_addr[5:0]), .out(u_s1_g21_p1_y));
`endif
  wire u_s1_g22_p0_y, u_s1_g22_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6040000810001402)) u_s1_g22_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g22_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1280320060020088)) u_s1_g22_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g22_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6040000810001402)) u_s1_g22_p0 (.addr(word_addr[5:0]), .out(u_s1_g22_p0_y));
  lut6_bit_plane #(.INIT(64'h1280320060020088)) u_s1_g22_p1 (.addr(word_addr[5:0]), .out(u_s1_g22_p1_y));
`endif
  wire u_s1_g23_p0_y, u_s1_g23_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0240020009440000)) u_s1_g23_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g23_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4409000004018000)) u_s1_g23_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g23_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0240020009440000)) u_s1_g23_p0 (.addr(word_addr[5:0]), .out(u_s1_g23_p0_y));
  lut6_bit_plane #(.INIT(64'h4409000004018000)) u_s1_g23_p1 (.addr(word_addr[5:0]), .out(u_s1_g23_p1_y));
`endif
  wire u_s1_g24_p0_y, u_s1_g24_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g24_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g24_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g24_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g24_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g24_p0 (.addr(word_addr[5:0]), .out(u_s1_g24_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g24_p1 (.addr(word_addr[5:0]), .out(u_s1_g24_p1_y));
`endif
  wire u_s1_g25_p0_y, u_s1_g25_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g25_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g25_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g25_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g25_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g25_p0 (.addr(word_addr[5:0]), .out(u_s1_g25_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g25_p1 (.addr(word_addr[5:0]), .out(u_s1_g25_p1_y));
`endif
  wire u_s1_g26_p0_y, u_s1_g26_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1310101080020000)) u_s1_g26_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g26_p0_y));
  (* keep *) LUT6 #(.INIT(64'h00c0820830841400)) u_s1_g26_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g26_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1310101080020000)) u_s1_g26_p0 (.addr(word_addr[5:0]), .out(u_s1_g26_p0_y));
  lut6_bit_plane #(.INIT(64'h00c0820830841400)) u_s1_g26_p1 (.addr(word_addr[5:0]), .out(u_s1_g26_p1_y));
`endif
  wire u_s1_g27_p0_y, u_s1_g27_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0240a002c0408100)) u_s1_g27_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g27_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5407020808010020)) u_s1_g27_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g27_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0240a002c0408100)) u_s1_g27_p0 (.addr(word_addr[5:0]), .out(u_s1_g27_p0_y));
  lut6_bit_plane #(.INIT(64'h5407020808010020)) u_s1_g27_p1 (.addr(word_addr[5:0]), .out(u_s1_g27_p1_y));
`endif
  wire u_s1_g28_p0_y, u_s1_g28_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g28_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g28_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g28_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g28_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g28_p0 (.addr(word_addr[5:0]), .out(u_s1_g28_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g28_p1 (.addr(word_addr[5:0]), .out(u_s1_g28_p1_y));
`endif
  wire u_s1_g29_p0_y, u_s1_g29_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g29_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g29_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g29_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g29_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g29_p0 (.addr(word_addr[5:0]), .out(u_s1_g29_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g29_p1 (.addr(word_addr[5:0]), .out(u_s1_g29_p1_y));
`endif
  wire u_s1_g30_p0_y, u_s1_g30_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1110100080020000)) u_s1_g30_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g30_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0080c00830001400)) u_s1_g30_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g30_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1110100080020000)) u_s1_g30_p0 (.addr(word_addr[5:0]), .out(u_s1_g30_p0_y));
  lut6_bit_plane #(.INIT(64'h0080c00830001400)) u_s1_g30_p1 (.addr(word_addr[5:0]), .out(u_s1_g30_p1_y));
`endif
  wire u_s1_g31_p0_y, u_s1_g31_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0040800000408100)) u_s1_g31_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g31_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5487020800050020)) u_s1_g31_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g31_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0040800000408100)) u_s1_g31_p0 (.addr(word_addr[5:0]), .out(u_s1_g31_p0_y));
  lut6_bit_plane #(.INIT(64'h5487020800050020)) u_s1_g31_p1 (.addr(word_addr[5:0]), .out(u_s1_g31_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      5'd0: begin lane_b0[1] = u_s1_g0_p0_y; lane_b1[1] = u_s1_g0_p1_y; end
      5'd1: begin lane_b0[1] = u_s1_g1_p0_y; lane_b1[1] = u_s1_g1_p1_y; end
      5'd2: begin lane_b0[1] = u_s1_g2_p0_y; lane_b1[1] = u_s1_g2_p1_y; end
      5'd3: begin lane_b0[1] = u_s1_g3_p0_y; lane_b1[1] = u_s1_g3_p1_y; end
      5'd4: begin lane_b0[1] = u_s1_g4_p0_y; lane_b1[1] = u_s1_g4_p1_y; end
      5'd5: begin lane_b0[1] = u_s1_g5_p0_y; lane_b1[1] = u_s1_g5_p1_y; end
      5'd6: begin lane_b0[1] = u_s1_g6_p0_y; lane_b1[1] = u_s1_g6_p1_y; end
      5'd7: begin lane_b0[1] = u_s1_g7_p0_y; lane_b1[1] = u_s1_g7_p1_y; end
      5'd8: begin lane_b0[1] = u_s1_g8_p0_y; lane_b1[1] = u_s1_g8_p1_y; end
      5'd9: begin lane_b0[1] = u_s1_g9_p0_y; lane_b1[1] = u_s1_g9_p1_y; end
      5'd10: begin lane_b0[1] = u_s1_g10_p0_y; lane_b1[1] = u_s1_g10_p1_y; end
      5'd11: begin lane_b0[1] = u_s1_g11_p0_y; lane_b1[1] = u_s1_g11_p1_y; end
      5'd12: begin lane_b0[1] = u_s1_g12_p0_y; lane_b1[1] = u_s1_g12_p1_y; end
      5'd13: begin lane_b0[1] = u_s1_g13_p0_y; lane_b1[1] = u_s1_g13_p1_y; end
      5'd14: begin lane_b0[1] = u_s1_g14_p0_y; lane_b1[1] = u_s1_g14_p1_y; end
      5'd15: begin lane_b0[1] = u_s1_g15_p0_y; lane_b1[1] = u_s1_g15_p1_y; end
      5'd16: begin lane_b0[1] = u_s1_g16_p0_y; lane_b1[1] = u_s1_g16_p1_y; end
      5'd17: begin lane_b0[1] = u_s1_g17_p0_y; lane_b1[1] = u_s1_g17_p1_y; end
      5'd18: begin lane_b0[1] = u_s1_g18_p0_y; lane_b1[1] = u_s1_g18_p1_y; end
      5'd19: begin lane_b0[1] = u_s1_g19_p0_y; lane_b1[1] = u_s1_g19_p1_y; end
      5'd20: begin lane_b0[1] = u_s1_g20_p0_y; lane_b1[1] = u_s1_g20_p1_y; end
      5'd21: begin lane_b0[1] = u_s1_g21_p0_y; lane_b1[1] = u_s1_g21_p1_y; end
      5'd22: begin lane_b0[1] = u_s1_g22_p0_y; lane_b1[1] = u_s1_g22_p1_y; end
      5'd23: begin lane_b0[1] = u_s1_g23_p0_y; lane_b1[1] = u_s1_g23_p1_y; end
      5'd24: begin lane_b0[1] = u_s1_g24_p0_y; lane_b1[1] = u_s1_g24_p1_y; end
      5'd25: begin lane_b0[1] = u_s1_g25_p0_y; lane_b1[1] = u_s1_g25_p1_y; end
      5'd26: begin lane_b0[1] = u_s1_g26_p0_y; lane_b1[1] = u_s1_g26_p1_y; end
      5'd27: begin lane_b0[1] = u_s1_g27_p0_y; lane_b1[1] = u_s1_g27_p1_y; end
      5'd28: begin lane_b0[1] = u_s1_g28_p0_y; lane_b1[1] = u_s1_g28_p1_y; end
      5'd29: begin lane_b0[1] = u_s1_g29_p0_y; lane_b1[1] = u_s1_g29_p1_y; end
      5'd30: begin lane_b0[1] = u_s1_g30_p0_y; lane_b1[1] = u_s1_g30_p1_y; end
      5'd31: begin lane_b0[1] = u_s1_g31_p0_y; lane_b1[1] = u_s1_g31_p1_y; end
      default: begin lane_b0[1] = 1'b0; lane_b1[1] = 1'b0; end
    endcase
  end
  wire u_s2_g0_p0_y, u_s2_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g0_p0 (.addr(word_addr[5:0]), .out(u_s2_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g0_p1 (.addr(word_addr[5:0]), .out(u_s2_g0_p1_y));
`endif
  wire u_s2_g1_p0_y, u_s2_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g1_p0 (.addr(word_addr[5:0]), .out(u_s2_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g1_p1 (.addr(word_addr[5:0]), .out(u_s2_g1_p1_y));
`endif
  wire u_s2_g2_p0_y, u_s2_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h118022003040040a)) u_s2_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6000100840a010a0)) u_s2_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h118022003040040a)) u_s2_g2_p0 (.addr(word_addr[5:0]), .out(u_s2_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h6000100840a010a0)) u_s2_g2_p1 (.addr(word_addr[5:0]), .out(u_s2_g2_p1_y));
`endif
  wire u_s2_g3_p0_y, u_s2_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0089020000418020)) u_s2_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h004400008d004000)) u_s2_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0089020000418020)) u_s2_g3_p0 (.addr(word_addr[5:0]), .out(u_s2_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h004400008d004000)) u_s2_g3_p1 (.addr(word_addr[5:0]), .out(u_s2_g3_p1_y));
`endif
  wire u_s2_g4_p0_y, u_s2_g4_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g4_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g4_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g4_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g4_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g4_p0 (.addr(word_addr[5:0]), .out(u_s2_g4_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g4_p1 (.addr(word_addr[5:0]), .out(u_s2_g4_p1_y));
`endif
  wire u_s2_g5_p0_y, u_s2_g5_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g5_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g5_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g5_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g5_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g5_p0 (.addr(word_addr[5:0]), .out(u_s2_g5_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g5_p1 (.addr(word_addr[5:0]), .out(u_s2_g5_p1_y));
`endif
  wire u_s2_g6_p0_y, u_s2_g6_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h118022022000040a)) u_s2_g6_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g6_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6000100810801020)) u_s2_g6_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g6_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h118022022000040a)) u_s2_g6_p0 (.addr(word_addr[5:0]), .out(u_s2_g6_p0_y));
  lut6_bit_plane #(.INIT(64'h6000100810801020)) u_s2_g6_p1 (.addr(word_addr[5:0]), .out(u_s2_g6_p1_y));
`endif
  wire u_s2_g7_p0_y, u_s2_g7_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1001020040010020)) u_s2_g7_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g7_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0044000000040000)) u_s2_g7_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g7_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1001020040010020)) u_s2_g7_p0 (.addr(word_addr[5:0]), .out(u_s2_g7_p0_y));
  lut6_bit_plane #(.INIT(64'h0044000000040000)) u_s2_g7_p1 (.addr(word_addr[5:0]), .out(u_s2_g7_p1_y));
`endif
  wire u_s2_g8_p0_y, u_s2_g8_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g8_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g8_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g8_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g8_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g8_p0 (.addr(word_addr[5:0]), .out(u_s2_g8_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g8_p1 (.addr(word_addr[5:0]), .out(u_s2_g8_p1_y));
`endif
  wire u_s2_g9_p0_y, u_s2_g9_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g9_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g9_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g9_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g9_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g9_p0 (.addr(word_addr[5:0]), .out(u_s2_g9_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g9_p1 (.addr(word_addr[5:0]), .out(u_s2_g9_p1_y));
`endif
  wire u_s2_g10_p0_y, u_s2_g10_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00e01000202a0400)) u_s2_g10_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g10_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5210000000000002)) u_s2_g10_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g10_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00e01000202a0400)) u_s2_g10_p0 (.addr(word_addr[5:0]), .out(u_s2_g10_p0_y));
  lut6_bit_plane #(.INIT(64'h5210000000000002)) u_s2_g10_p1 (.addr(word_addr[5:0]), .out(u_s2_g10_p1_y));
`endif
  wire u_s2_g11_p0_y, u_s2_g11_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h148c000800000010)) u_s2_g11_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g11_p0_y));
  (* keep *) LUT6 #(.INIT(64'h420080000500c020)) u_s2_g11_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g11_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h148c000800000010)) u_s2_g11_p0 (.addr(word_addr[5:0]), .out(u_s2_g11_p0_y));
  lut6_bit_plane #(.INIT(64'h420080000500c020)) u_s2_g11_p1 (.addr(word_addr[5:0]), .out(u_s2_g11_p1_y));
`endif
  wire u_s2_g12_p0_y, u_s2_g12_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g12_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g12_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g12_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g12_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g12_p0 (.addr(word_addr[5:0]), .out(u_s2_g12_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g12_p1 (.addr(word_addr[5:0]), .out(u_s2_g12_p1_y));
`endif
  wire u_s2_g13_p0_y, u_s2_g13_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g13_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g13_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g13_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g13_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g13_p0 (.addr(word_addr[5:0]), .out(u_s2_g13_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g13_p1 (.addr(word_addr[5:0]), .out(u_s2_g13_p1_y));
`endif
  wire u_s2_g14_p0_y, u_s2_g14_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00e00000402a0000)) u_s2_g14_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g14_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5010000810000002)) u_s2_g14_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g14_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00e00000402a0000)) u_s2_g14_p0 (.addr(word_addr[5:0]), .out(u_s2_g14_p0_y));
  lut6_bit_plane #(.INIT(64'h5010000810000002)) u_s2_g14_p1 (.addr(word_addr[5:0]), .out(u_s2_g14_p1_y));
`endif
  wire u_s2_g15_p0_y, u_s2_g15_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h448e000800000010)) u_s2_g15_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g15_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000800005400020)) u_s2_g15_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g15_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h448e000800000010)) u_s2_g15_p0 (.addr(word_addr[5:0]), .out(u_s2_g15_p0_y));
  lut6_bit_plane #(.INIT(64'h0000800005400020)) u_s2_g15_p1 (.addr(word_addr[5:0]), .out(u_s2_g15_p1_y));
`endif
  wire u_s2_g16_p0_y, u_s2_g16_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g16_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g16_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g16_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g16_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g16_p0 (.addr(word_addr[5:0]), .out(u_s2_g16_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g16_p1 (.addr(word_addr[5:0]), .out(u_s2_g16_p1_y));
`endif
  wire u_s2_g17_p0_y, u_s2_g17_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g17_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g17_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g17_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g17_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g17_p0 (.addr(word_addr[5:0]), .out(u_s2_g17_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g17_p1 (.addr(word_addr[5:0]), .out(u_s2_g17_p1_y));
`endif
  wire u_s2_g18_p0_y, u_s2_g18_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6040000810001402)) u_s2_g18_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g18_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1280320060020088)) u_s2_g18_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g18_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6040000810001402)) u_s2_g18_p0 (.addr(word_addr[5:0]), .out(u_s2_g18_p0_y));
  lut6_bit_plane #(.INIT(64'h1280320060020088)) u_s2_g18_p1 (.addr(word_addr[5:0]), .out(u_s2_g18_p1_y));
`endif
  wire u_s2_g19_p0_y, u_s2_g19_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0240020009440000)) u_s2_g19_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g19_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4009000044018000)) u_s2_g19_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g19_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0240020009440000)) u_s2_g19_p0 (.addr(word_addr[5:0]), .out(u_s2_g19_p0_y));
  lut6_bit_plane #(.INIT(64'h4009000044018000)) u_s2_g19_p1 (.addr(word_addr[5:0]), .out(u_s2_g19_p1_y));
`endif
  wire u_s2_g20_p0_y, u_s2_g20_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g20_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g20_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g20_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g20_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g20_p0 (.addr(word_addr[5:0]), .out(u_s2_g20_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g20_p1 (.addr(word_addr[5:0]), .out(u_s2_g20_p1_y));
`endif
  wire u_s2_g21_p0_y, u_s2_g21_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g21_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g21_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g21_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g21_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g21_p0 (.addr(word_addr[5:0]), .out(u_s2_g21_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g21_p1 (.addr(word_addr[5:0]), .out(u_s2_g21_p1_y));
`endif
  wire u_s2_g22_p0_y, u_s2_g22_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4040000810000402)) u_s2_g22_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g22_p0_y));
  (* keep *) LUT6 #(.INIT(64'h00801000e0020008)) u_s2_g22_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g22_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4040000810000402)) u_s2_g22_p0 (.addr(word_addr[5:0]), .out(u_s2_g22_p0_y));
  lut6_bit_plane #(.INIT(64'h00801000e0020008)) u_s2_g22_p1 (.addr(word_addr[5:0]), .out(u_s2_g22_p1_y));
`endif
  wire u_s2_g23_p0_y, u_s2_g23_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0280820809440000)) u_s2_g23_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g23_p0_y));
  (* keep *) LUT6 #(.INIT(64'h400c000004010100)) u_s2_g23_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g23_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0280820809440000)) u_s2_g23_p0 (.addr(word_addr[5:0]), .out(u_s2_g23_p0_y));
  lut6_bit_plane #(.INIT(64'h400c000004010100)) u_s2_g23_p1 (.addr(word_addr[5:0]), .out(u_s2_g23_p1_y));
`endif
  wire u_s2_g24_p0_y, u_s2_g24_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g24_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g24_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g24_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g24_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g24_p0 (.addr(word_addr[5:0]), .out(u_s2_g24_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g24_p1 (.addr(word_addr[5:0]), .out(u_s2_g24_p1_y));
`endif
  wire u_s2_g25_p0_y, u_s2_g25_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g25_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g25_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g25_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g25_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g25_p0 (.addr(word_addr[5:0]), .out(u_s2_g25_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g25_p1 (.addr(word_addr[5:0]), .out(u_s2_g25_p1_y));
`endif
  wire u_s2_g26_p0_y, u_s2_g26_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g26_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g26_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g26_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g26_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g26_p0 (.addr(word_addr[5:0]), .out(u_s2_g26_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g26_p1 (.addr(word_addr[5:0]), .out(u_s2_g26_p1_y));
`endif
  wire u_s2_g27_p0_y, u_s2_g27_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g27_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g27_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g27_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g27_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g27_p0 (.addr(word_addr[5:0]), .out(u_s2_g27_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g27_p1 (.addr(word_addr[5:0]), .out(u_s2_g27_p1_y));
`endif
  wire u_s2_g28_p0_y, u_s2_g28_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g28_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g28_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g28_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g28_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g28_p0 (.addr(word_addr[5:0]), .out(u_s2_g28_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g28_p1 (.addr(word_addr[5:0]), .out(u_s2_g28_p1_y));
`endif
  wire u_s2_g29_p0_y, u_s2_g29_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g29_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g29_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g29_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g29_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g29_p0 (.addr(word_addr[5:0]), .out(u_s2_g29_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g29_p1 (.addr(word_addr[5:0]), .out(u_s2_g29_p1_y));
`endif
  wire u_s2_g30_p0_y, u_s2_g30_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1140100080200000)) u_s2_g30_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g30_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0080000830821402)) u_s2_g30_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g30_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1140100080200000)) u_s2_g30_p0 (.addr(word_addr[5:0]), .out(u_s2_g30_p0_y));
  lut6_bit_plane #(.INIT(64'h0080000830821402)) u_s2_g30_p1 (.addr(word_addr[5:0]), .out(u_s2_g30_p1_y));
`endif
  wire u_s2_g31_p0_y, u_s2_g31_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h06c8000200418000)) u_s2_g31_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g31_p0_y));
  (* keep *) LUT6 #(.INIT(64'h500422080c040020)) u_s2_g31_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g31_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h06c8000200418000)) u_s2_g31_p0 (.addr(word_addr[5:0]), .out(u_s2_g31_p0_y));
  lut6_bit_plane #(.INIT(64'h500422080c040020)) u_s2_g31_p1 (.addr(word_addr[5:0]), .out(u_s2_g31_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      5'd0: begin lane_b0[2] = u_s2_g0_p0_y; lane_b1[2] = u_s2_g0_p1_y; end
      5'd1: begin lane_b0[2] = u_s2_g1_p0_y; lane_b1[2] = u_s2_g1_p1_y; end
      5'd2: begin lane_b0[2] = u_s2_g2_p0_y; lane_b1[2] = u_s2_g2_p1_y; end
      5'd3: begin lane_b0[2] = u_s2_g3_p0_y; lane_b1[2] = u_s2_g3_p1_y; end
      5'd4: begin lane_b0[2] = u_s2_g4_p0_y; lane_b1[2] = u_s2_g4_p1_y; end
      5'd5: begin lane_b0[2] = u_s2_g5_p0_y; lane_b1[2] = u_s2_g5_p1_y; end
      5'd6: begin lane_b0[2] = u_s2_g6_p0_y; lane_b1[2] = u_s2_g6_p1_y; end
      5'd7: begin lane_b0[2] = u_s2_g7_p0_y; lane_b1[2] = u_s2_g7_p1_y; end
      5'd8: begin lane_b0[2] = u_s2_g8_p0_y; lane_b1[2] = u_s2_g8_p1_y; end
      5'd9: begin lane_b0[2] = u_s2_g9_p0_y; lane_b1[2] = u_s2_g9_p1_y; end
      5'd10: begin lane_b0[2] = u_s2_g10_p0_y; lane_b1[2] = u_s2_g10_p1_y; end
      5'd11: begin lane_b0[2] = u_s2_g11_p0_y; lane_b1[2] = u_s2_g11_p1_y; end
      5'd12: begin lane_b0[2] = u_s2_g12_p0_y; lane_b1[2] = u_s2_g12_p1_y; end
      5'd13: begin lane_b0[2] = u_s2_g13_p0_y; lane_b1[2] = u_s2_g13_p1_y; end
      5'd14: begin lane_b0[2] = u_s2_g14_p0_y; lane_b1[2] = u_s2_g14_p1_y; end
      5'd15: begin lane_b0[2] = u_s2_g15_p0_y; lane_b1[2] = u_s2_g15_p1_y; end
      5'd16: begin lane_b0[2] = u_s2_g16_p0_y; lane_b1[2] = u_s2_g16_p1_y; end
      5'd17: begin lane_b0[2] = u_s2_g17_p0_y; lane_b1[2] = u_s2_g17_p1_y; end
      5'd18: begin lane_b0[2] = u_s2_g18_p0_y; lane_b1[2] = u_s2_g18_p1_y; end
      5'd19: begin lane_b0[2] = u_s2_g19_p0_y; lane_b1[2] = u_s2_g19_p1_y; end
      5'd20: begin lane_b0[2] = u_s2_g20_p0_y; lane_b1[2] = u_s2_g20_p1_y; end
      5'd21: begin lane_b0[2] = u_s2_g21_p0_y; lane_b1[2] = u_s2_g21_p1_y; end
      5'd22: begin lane_b0[2] = u_s2_g22_p0_y; lane_b1[2] = u_s2_g22_p1_y; end
      5'd23: begin lane_b0[2] = u_s2_g23_p0_y; lane_b1[2] = u_s2_g23_p1_y; end
      5'd24: begin lane_b0[2] = u_s2_g24_p0_y; lane_b1[2] = u_s2_g24_p1_y; end
      5'd25: begin lane_b0[2] = u_s2_g25_p0_y; lane_b1[2] = u_s2_g25_p1_y; end
      5'd26: begin lane_b0[2] = u_s2_g26_p0_y; lane_b1[2] = u_s2_g26_p1_y; end
      5'd27: begin lane_b0[2] = u_s2_g27_p0_y; lane_b1[2] = u_s2_g27_p1_y; end
      5'd28: begin lane_b0[2] = u_s2_g28_p0_y; lane_b1[2] = u_s2_g28_p1_y; end
      5'd29: begin lane_b0[2] = u_s2_g29_p0_y; lane_b1[2] = u_s2_g29_p1_y; end
      5'd30: begin lane_b0[2] = u_s2_g30_p0_y; lane_b1[2] = u_s2_g30_p1_y; end
      5'd31: begin lane_b0[2] = u_s2_g31_p0_y; lane_b1[2] = u_s2_g31_p1_y; end
      default: begin lane_b0[2] = 1'b0; lane_b1[2] = 1'b0; end
    endcase
  end
  wire u_s3_g0_p0_y, u_s3_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g0_p0 (.addr(word_addr[5:0]), .out(u_s3_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g0_p1 (.addr(word_addr[5:0]), .out(u_s3_g0_p1_y));
`endif
  wire u_s3_g1_p0_y, u_s3_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g1_p0 (.addr(word_addr[5:0]), .out(u_s3_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g1_p1 (.addr(word_addr[5:0]), .out(u_s3_g1_p1_y));
`endif
  wire u_s3_g2_p0_y, u_s3_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h11802202b000000a)) u_s3_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6240040840a01020)) u_s3_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h11802202b000000a)) u_s3_g2_p0 (.addr(word_addr[5:0]), .out(u_s3_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h6240040840a01020)) u_s3_g2_p1 (.addr(word_addr[5:0]), .out(u_s3_g2_p1_y));
`endif
  wire u_s3_g3_p0_y, u_s3_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h000b020002018020)) u_s3_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0444000089044000)) u_s3_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h000b020002018020)) u_s3_g3_p0 (.addr(word_addr[5:0]), .out(u_s3_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0444000089044000)) u_s3_g3_p1 (.addr(word_addr[5:0]), .out(u_s3_g3_p1_y));
`endif
  wire u_s3_g4_p0_y, u_s3_g4_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g4_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g4_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g4_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g4_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g4_p0 (.addr(word_addr[5:0]), .out(u_s3_g4_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g4_p1 (.addr(word_addr[5:0]), .out(u_s3_g4_p1_y));
`endif
  wire u_s3_g5_p0_y, u_s3_g5_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g5_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g5_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g5_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g5_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g5_p0 (.addr(word_addr[5:0]), .out(u_s3_g5_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g5_p1 (.addr(word_addr[5:0]), .out(u_s3_g5_p1_y));
`endif
  wire u_s3_g6_p0_y, u_s3_g6_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2000000810800020)) u_s3_g6_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g6_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1180220020000402)) u_s3_g6_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g6_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2000000810800020)) u_s3_g6_p0 (.addr(word_addr[5:0]), .out(u_s3_g6_p0_y));
  lut6_bit_plane #(.INIT(64'h1180220020000402)) u_s3_g6_p1 (.addr(word_addr[5:0]), .out(u_s3_g6_p1_y));
`endif
  wire u_s3_g7_p0_y, u_s3_g7_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0040000004000000)) u_s3_g7_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g7_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0089020040010020)) u_s3_g7_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g7_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0040000004000000)) u_s3_g7_p0 (.addr(word_addr[5:0]), .out(u_s3_g7_p0_y));
  lut6_bit_plane #(.INIT(64'h0089020040010020)) u_s3_g7_p1 (.addr(word_addr[5:0]), .out(u_s3_g7_p1_y));
`endif
  wire u_s3_g8_p0_y, u_s3_g8_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g8_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g8_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g8_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g8_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g8_p0 (.addr(word_addr[5:0]), .out(u_s3_g8_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g8_p1 (.addr(word_addr[5:0]), .out(u_s3_g8_p1_y));
`endif
  wire u_s3_g9_p0_y, u_s3_g9_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g9_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g9_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g9_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g9_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g9_p0 (.addr(word_addr[5:0]), .out(u_s3_g9_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g9_p1 (.addr(word_addr[5:0]), .out(u_s3_g9_p1_y));
`endif
  wire u_s3_g10_p0_y, u_s3_g10_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00c00000402a0000)) u_s3_g10_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g10_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5210000010000002)) u_s3_g10_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g10_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00c00000402a0000)) u_s3_g10_p0 (.addr(word_addr[5:0]), .out(u_s3_g10_p0_y));
  lut6_bit_plane #(.INIT(64'h5210000010000002)) u_s3_g10_p1 (.addr(word_addr[5:0]), .out(u_s3_g10_p1_y));
`endif
  wire u_s3_g11_p0_y, u_s3_g11_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h44ce000800000000)) u_s3_g11_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g11_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000200005000020)) u_s3_g11_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g11_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h44ce000800000000)) u_s3_g11_p0 (.addr(word_addr[5:0]), .out(u_s3_g11_p0_y));
  lut6_bit_plane #(.INIT(64'h0000200005000020)) u_s3_g11_p1 (.addr(word_addr[5:0]), .out(u_s3_g11_p1_y));
`endif
  wire u_s3_g12_p0_y, u_s3_g12_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g12_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g12_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g12_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g12_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g12_p0 (.addr(word_addr[5:0]), .out(u_s3_g12_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g12_p1 (.addr(word_addr[5:0]), .out(u_s3_g12_p1_y));
`endif
  wire u_s3_g13_p0_y, u_s3_g13_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g13_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g13_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g13_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g13_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g13_p0 (.addr(word_addr[5:0]), .out(u_s3_g13_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g13_p1 (.addr(word_addr[5:0]), .out(u_s3_g13_p1_y));
`endif
  wire u_s3_g14_p0_y, u_s3_g14_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00e00000402a0000)) u_s3_g14_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g14_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5210000800000002)) u_s3_g14_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g14_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00e00000402a0000)) u_s3_g14_p0 (.addr(word_addr[5:0]), .out(u_s3_g14_p0_y));
  lut6_bit_plane #(.INIT(64'h5210000800000002)) u_s3_g14_p1 (.addr(word_addr[5:0]), .out(u_s3_g14_p1_y));
`endif
  wire u_s3_g15_p0_y, u_s3_g15_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h048c020800000010)) u_s3_g15_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g15_p0_y));
  (* keep *) LUT6 #(.INIT(64'h020080000540c020)) u_s3_g15_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g15_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h048c020800000010)) u_s3_g15_p0 (.addr(word_addr[5:0]), .out(u_s3_g15_p0_y));
  lut6_bit_plane #(.INIT(64'h020080000540c020)) u_s3_g15_p1 (.addr(word_addr[5:0]), .out(u_s3_g15_p1_y));
`endif
  wire u_s3_g16_p0_y, u_s3_g16_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g16_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g16_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g16_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g16_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g16_p0 (.addr(word_addr[5:0]), .out(u_s3_g16_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g16_p1 (.addr(word_addr[5:0]), .out(u_s3_g16_p1_y));
`endif
  wire u_s3_g17_p0_y, u_s3_g17_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g17_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g17_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g17_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g17_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g17_p0 (.addr(word_addr[5:0]), .out(u_s3_g17_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g17_p1 (.addr(word_addr[5:0]), .out(u_s3_g17_p1_y));
`endif
  wire u_s3_g18_p0_y, u_s3_g18_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6040000810001402)) u_s3_g18_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g18_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1280320060020008)) u_s3_g18_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g18_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6040000810001402)) u_s3_g18_p0 (.addr(word_addr[5:0]), .out(u_s3_g18_p0_y));
  lut6_bit_plane #(.INIT(64'h1280320060020008)) u_s3_g18_p1 (.addr(word_addr[5:0]), .out(u_s3_g18_p1_y));
`endif
  wire u_s3_g19_p0_y, u_s3_g19_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0200020009440000)) u_s3_g19_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g19_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4009000044018000)) u_s3_g19_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g19_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0200020009440000)) u_s3_g19_p0 (.addr(word_addr[5:0]), .out(u_s3_g19_p0_y));
  lut6_bit_plane #(.INIT(64'h4009000044018000)) u_s3_g19_p1 (.addr(word_addr[5:0]), .out(u_s3_g19_p1_y));
`endif
  wire u_s3_g20_p0_y, u_s3_g20_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g20_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g20_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g20_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g20_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g20_p0 (.addr(word_addr[5:0]), .out(u_s3_g20_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g20_p1 (.addr(word_addr[5:0]), .out(u_s3_g20_p1_y));
`endif
  wire u_s3_g21_p0_y, u_s3_g21_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g21_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g21_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g21_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g21_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g21_p0 (.addr(word_addr[5:0]), .out(u_s3_g21_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g21_p1 (.addr(word_addr[5:0]), .out(u_s3_g21_p1_y));
`endif
  wire u_s3_g22_p0_y, u_s3_g22_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4040000810001402)) u_s3_g22_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g22_p0_y));
  (* keep *) LUT6 #(.INIT(64'h10801000e0020008)) u_s3_g22_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g22_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4040000810001402)) u_s3_g22_p0 (.addr(word_addr[5:0]), .out(u_s3_g22_p0_y));
  lut6_bit_plane #(.INIT(64'h10801000e0020008)) u_s3_g22_p1 (.addr(word_addr[5:0]), .out(u_s3_g22_p1_y));
`endif
  wire u_s3_g23_p0_y, u_s3_g23_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0280820809440000)) u_s3_g23_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g23_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4008000004010110)) u_s3_g23_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g23_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0280820809440000)) u_s3_g23_p0 (.addr(word_addr[5:0]), .out(u_s3_g23_p0_y));
  lut6_bit_plane #(.INIT(64'h4008000004010110)) u_s3_g23_p1 (.addr(word_addr[5:0]), .out(u_s3_g23_p1_y));
`endif
  wire u_s3_g24_p0_y, u_s3_g24_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g24_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g24_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g24_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g24_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g24_p0 (.addr(word_addr[5:0]), .out(u_s3_g24_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g24_p1 (.addr(word_addr[5:0]), .out(u_s3_g24_p1_y));
`endif
  wire u_s3_g25_p0_y, u_s3_g25_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g25_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g25_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g25_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g25_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g25_p0 (.addr(word_addr[5:0]), .out(u_s3_g25_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g25_p1 (.addr(word_addr[5:0]), .out(u_s3_g25_p1_y));
`endif
  wire u_s3_g26_p0_y, u_s3_g26_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g26_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g26_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g26_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g26_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g26_p0 (.addr(word_addr[5:0]), .out(u_s3_g26_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g26_p1 (.addr(word_addr[5:0]), .out(u_s3_g26_p1_y));
`endif
  wire u_s3_g27_p0_y, u_s3_g27_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g27_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g27_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1000000000000000)) u_s3_g27_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g27_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g27_p0 (.addr(word_addr[5:0]), .out(u_s3_g27_p0_y));
  lut6_bit_plane #(.INIT(64'h1000000000000000)) u_s3_g27_p1 (.addr(word_addr[5:0]), .out(u_s3_g27_p1_y));
`endif
  wire u_s3_g28_p0_y, u_s3_g28_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g28_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g28_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g28_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g28_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g28_p0 (.addr(word_addr[5:0]), .out(u_s3_g28_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g28_p1 (.addr(word_addr[5:0]), .out(u_s3_g28_p1_y));
`endif
  wire u_s3_g29_p0_y, u_s3_g29_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g29_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g29_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g29_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g29_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g29_p0 (.addr(word_addr[5:0]), .out(u_s3_g29_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g29_p1 (.addr(word_addr[5:0]), .out(u_s3_g29_p1_y));
`endif
  wire u_s3_g30_p0_y, u_s3_g30_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1000000000000000)) u_s3_g30_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g30_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000820800400)) u_s3_g30_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g30_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1000000000000000)) u_s3_g30_p0 (.addr(word_addr[5:0]), .out(u_s3_g30_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000820800400)) u_s3_g30_p1 (.addr(word_addr[5:0]), .out(u_s3_g30_p1_y));
`endif
  wire u_s3_g31_p0_y, u_s3_g31_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0440000000008000)) u_s3_g31_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g31_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1000020800000020)) u_s3_g31_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g31_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0440000000008000)) u_s3_g31_p0 (.addr(word_addr[5:0]), .out(u_s3_g31_p0_y));
  lut6_bit_plane #(.INIT(64'h1000020800000020)) u_s3_g31_p1 (.addr(word_addr[5:0]), .out(u_s3_g31_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      5'd0: begin lane_b0[3] = u_s3_g0_p0_y; lane_b1[3] = u_s3_g0_p1_y; end
      5'd1: begin lane_b0[3] = u_s3_g1_p0_y; lane_b1[3] = u_s3_g1_p1_y; end
      5'd2: begin lane_b0[3] = u_s3_g2_p0_y; lane_b1[3] = u_s3_g2_p1_y; end
      5'd3: begin lane_b0[3] = u_s3_g3_p0_y; lane_b1[3] = u_s3_g3_p1_y; end
      5'd4: begin lane_b0[3] = u_s3_g4_p0_y; lane_b1[3] = u_s3_g4_p1_y; end
      5'd5: begin lane_b0[3] = u_s3_g5_p0_y; lane_b1[3] = u_s3_g5_p1_y; end
      5'd6: begin lane_b0[3] = u_s3_g6_p0_y; lane_b1[3] = u_s3_g6_p1_y; end
      5'd7: begin lane_b0[3] = u_s3_g7_p0_y; lane_b1[3] = u_s3_g7_p1_y; end
      5'd8: begin lane_b0[3] = u_s3_g8_p0_y; lane_b1[3] = u_s3_g8_p1_y; end
      5'd9: begin lane_b0[3] = u_s3_g9_p0_y; lane_b1[3] = u_s3_g9_p1_y; end
      5'd10: begin lane_b0[3] = u_s3_g10_p0_y; lane_b1[3] = u_s3_g10_p1_y; end
      5'd11: begin lane_b0[3] = u_s3_g11_p0_y; lane_b1[3] = u_s3_g11_p1_y; end
      5'd12: begin lane_b0[3] = u_s3_g12_p0_y; lane_b1[3] = u_s3_g12_p1_y; end
      5'd13: begin lane_b0[3] = u_s3_g13_p0_y; lane_b1[3] = u_s3_g13_p1_y; end
      5'd14: begin lane_b0[3] = u_s3_g14_p0_y; lane_b1[3] = u_s3_g14_p1_y; end
      5'd15: begin lane_b0[3] = u_s3_g15_p0_y; lane_b1[3] = u_s3_g15_p1_y; end
      5'd16: begin lane_b0[3] = u_s3_g16_p0_y; lane_b1[3] = u_s3_g16_p1_y; end
      5'd17: begin lane_b0[3] = u_s3_g17_p0_y; lane_b1[3] = u_s3_g17_p1_y; end
      5'd18: begin lane_b0[3] = u_s3_g18_p0_y; lane_b1[3] = u_s3_g18_p1_y; end
      5'd19: begin lane_b0[3] = u_s3_g19_p0_y; lane_b1[3] = u_s3_g19_p1_y; end
      5'd20: begin lane_b0[3] = u_s3_g20_p0_y; lane_b1[3] = u_s3_g20_p1_y; end
      5'd21: begin lane_b0[3] = u_s3_g21_p0_y; lane_b1[3] = u_s3_g21_p1_y; end
      5'd22: begin lane_b0[3] = u_s3_g22_p0_y; lane_b1[3] = u_s3_g22_p1_y; end
      5'd23: begin lane_b0[3] = u_s3_g23_p0_y; lane_b1[3] = u_s3_g23_p1_y; end
      5'd24: begin lane_b0[3] = u_s3_g24_p0_y; lane_b1[3] = u_s3_g24_p1_y; end
      5'd25: begin lane_b0[3] = u_s3_g25_p0_y; lane_b1[3] = u_s3_g25_p1_y; end
      5'd26: begin lane_b0[3] = u_s3_g26_p0_y; lane_b1[3] = u_s3_g26_p1_y; end
      5'd27: begin lane_b0[3] = u_s3_g27_p0_y; lane_b1[3] = u_s3_g27_p1_y; end
      5'd28: begin lane_b0[3] = u_s3_g28_p0_y; lane_b1[3] = u_s3_g28_p1_y; end
      5'd29: begin lane_b0[3] = u_s3_g29_p0_y; lane_b1[3] = u_s3_g29_p1_y; end
      5'd30: begin lane_b0[3] = u_s3_g30_p0_y; lane_b1[3] = u_s3_g30_p1_y; end
      5'd31: begin lane_b0[3] = u_s3_g31_p0_y; lane_b1[3] = u_s3_g31_p1_y; end
      default: begin lane_b0[3] = 1'b0; lane_b1[3] = 1'b0; end
    endcase
  end
  wire u_s4_g0_p0_y, u_s4_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g0_p0 (.addr(word_addr[5:0]), .out(u_s4_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g0_p1 (.addr(word_addr[5:0]), .out(u_s4_g0_p1_y));
`endif
  wire u_s4_g1_p0_y, u_s4_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g1_p0 (.addr(word_addr[5:0]), .out(u_s4_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g1_p1 (.addr(word_addr[5:0]), .out(u_s4_g1_p1_y));
`endif
  wire u_s4_g2_p0_y, u_s4_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h52d0060060221400)) u_s4_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0100101090000002)) u_s4_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h52d0060060221400)) u_s4_g2_p0 (.addr(word_addr[5:0]), .out(u_s4_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0100101090000002)) u_s4_g2_p1 (.addr(word_addr[5:0]), .out(u_s4_g2_p1_y));
`endif
  wire u_s4_g3_p0_y, u_s4_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1004004049414070)) u_s4_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h400b800006008400)) u_s4_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1004004049414070)) u_s4_g3_p0 (.addr(word_addr[5:0]), .out(u_s4_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h400b800006008400)) u_s4_g3_p1 (.addr(word_addr[5:0]), .out(u_s4_g3_p1_y));
`endif
  wire u_s4_g4_p0_y, u_s4_g4_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g4_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g4_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g4_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g4_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g4_p0 (.addr(word_addr[5:0]), .out(u_s4_g4_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g4_p1 (.addr(word_addr[5:0]), .out(u_s4_g4_p1_y));
`endif
  wire u_s4_g5_p0_y, u_s4_g5_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g5_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g5_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g5_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g5_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g5_p0 (.addr(word_addr[5:0]), .out(u_s4_g5_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g5_p1 (.addr(word_addr[5:0]), .out(u_s4_g5_p1_y));
`endif
  wire u_s4_g6_p0_y, u_s4_g6_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g6_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g6_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g6_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g6_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g6_p0 (.addr(word_addr[5:0]), .out(u_s4_g6_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g6_p1 (.addr(word_addr[5:0]), .out(u_s4_g6_p1_y));
`endif
  wire u_s4_g7_p0_y, u_s4_g7_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g7_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g7_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g7_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g7_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g7_p0 (.addr(word_addr[5:0]), .out(u_s4_g7_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g7_p1 (.addr(word_addr[5:0]), .out(u_s4_g7_p1_y));
`endif
  wire u_s4_g8_p0_y, u_s4_g8_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g8_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g8_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g8_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g8_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g8_p0 (.addr(word_addr[5:0]), .out(u_s4_g8_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g8_p1 (.addr(word_addr[5:0]), .out(u_s4_g8_p1_y));
`endif
  wire u_s4_g9_p0_y, u_s4_g9_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g9_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g9_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g9_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g9_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g9_p0 (.addr(word_addr[5:0]), .out(u_s4_g9_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g9_p1 (.addr(word_addr[5:0]), .out(u_s4_g9_p1_y));
`endif
  wire u_s4_g10_p0_y, u_s4_g10_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5010000800000002)) u_s4_g10_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g10_p0_y));
  (* keep *) LUT6 #(.INIT(64'h00c0000000220000)) u_s4_g10_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g10_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5010000800000002)) u_s4_g10_p0 (.addr(word_addr[5:0]), .out(u_s4_g10_p0_y));
  lut6_bit_plane #(.INIT(64'h00c0000000220000)) u_s4_g10_p1 (.addr(word_addr[5:0]), .out(u_s4_g10_p1_y));
`endif
  wire u_s4_g11_p0_y, u_s4_g11_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000005000020)) u_s4_g11_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g11_p0_y));
  (* keep *) LUT6 #(.INIT(64'h04cc020800000010)) u_s4_g11_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g11_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000005000020)) u_s4_g11_p0 (.addr(word_addr[5:0]), .out(u_s4_g11_p0_y));
  lut6_bit_plane #(.INIT(64'h04cc020800000010)) u_s4_g11_p1 (.addr(word_addr[5:0]), .out(u_s4_g11_p1_y));
`endif
  wire u_s4_g12_p0_y, u_s4_g12_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g12_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g12_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g12_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g12_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g12_p0 (.addr(word_addr[5:0]), .out(u_s4_g12_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g12_p1 (.addr(word_addr[5:0]), .out(u_s4_g12_p1_y));
`endif
  wire u_s4_g13_p0_y, u_s4_g13_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g13_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g13_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g13_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g13_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g13_p0 (.addr(word_addr[5:0]), .out(u_s4_g13_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g13_p1 (.addr(word_addr[5:0]), .out(u_s4_g13_p1_y));
`endif
  wire u_s4_g14_p0_y, u_s4_g14_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00c0000040220000)) u_s4_g14_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g14_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5210000000000002)) u_s4_g14_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g14_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00c0000040220000)) u_s4_g14_p0 (.addr(word_addr[5:0]), .out(u_s4_g14_p0_y));
  lut6_bit_plane #(.INIT(64'h5210000000000002)) u_s4_g14_p1 (.addr(word_addr[5:0]), .out(u_s4_g14_p1_y));
`endif
  wire u_s4_g15_p0_y, u_s4_g15_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h04cc000800000000)) u_s4_g15_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g15_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000005000020)) u_s4_g15_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g15_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h04cc000800000000)) u_s4_g15_p0 (.addr(word_addr[5:0]), .out(u_s4_g15_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000005000020)) u_s4_g15_p1 (.addr(word_addr[5:0]), .out(u_s4_g15_p1_y));
`endif
  wire u_s4_g16_p0_y, u_s4_g16_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g16_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g16_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g16_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g16_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g16_p0 (.addr(word_addr[5:0]), .out(u_s4_g16_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g16_p1 (.addr(word_addr[5:0]), .out(u_s4_g16_p1_y));
`endif
  wire u_s4_g17_p0_y, u_s4_g17_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g17_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g17_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g17_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g17_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g17_p0 (.addr(word_addr[5:0]), .out(u_s4_g17_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g17_p1 (.addr(word_addr[5:0]), .out(u_s4_g17_p1_y));
`endif
  wire u_s4_g18_p0_y, u_s4_g18_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h10803000e0020008)) u_s4_g18_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g18_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6040000810001402)) u_s4_g18_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g18_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h10803000e0020008)) u_s4_g18_p0 (.addr(word_addr[5:0]), .out(u_s4_g18_p0_y));
  lut6_bit_plane #(.INIT(64'h6040000810001402)) u_s4_g18_p1 (.addr(word_addr[5:0]), .out(u_s4_g18_p1_y));
`endif
  wire u_s4_g19_p0_y, u_s4_g19_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4009000004010100)) u_s4_g19_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g19_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0280820809440000)) u_s4_g19_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g19_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4009000004010100)) u_s4_g19_p0 (.addr(word_addr[5:0]), .out(u_s4_g19_p0_y));
  lut6_bit_plane #(.INIT(64'h0280820809440000)) u_s4_g19_p1 (.addr(word_addr[5:0]), .out(u_s4_g19_p1_y));
`endif
  wire u_s4_g20_p0_y, u_s4_g20_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g20_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g20_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g20_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g20_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g20_p0 (.addr(word_addr[5:0]), .out(u_s4_g20_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g20_p1 (.addr(word_addr[5:0]), .out(u_s4_g20_p1_y));
`endif
  wire u_s4_g21_p0_y, u_s4_g21_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g21_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g21_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g21_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g21_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g21_p0 (.addr(word_addr[5:0]), .out(u_s4_g21_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g21_p1 (.addr(word_addr[5:0]), .out(u_s4_g21_p1_y));
`endif
  wire u_s4_g22_p0_y, u_s4_g22_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1080320060020008)) u_s4_g22_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g22_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6040000800001402)) u_s4_g22_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g22_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1080320060020008)) u_s4_g22_p0 (.addr(word_addr[5:0]), .out(u_s4_g22_p0_y));
  lut6_bit_plane #(.INIT(64'h6040000800001402)) u_s4_g22_p1 (.addr(word_addr[5:0]), .out(u_s4_g22_p1_y));
`endif
  wire u_s4_g23_p0_y, u_s4_g23_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4009000044018000)) u_s4_g23_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g23_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0200020009440000)) u_s4_g23_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g23_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4009000044018000)) u_s4_g23_p0 (.addr(word_addr[5:0]), .out(u_s4_g23_p0_y));
  lut6_bit_plane #(.INIT(64'h0200020009440000)) u_s4_g23_p1 (.addr(word_addr[5:0]), .out(u_s4_g23_p1_y));
`endif
  wire u_s4_g24_p0_y, u_s4_g24_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g24_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g24_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g24_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g24_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g24_p0 (.addr(word_addr[5:0]), .out(u_s4_g24_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g24_p1 (.addr(word_addr[5:0]), .out(u_s4_g24_p1_y));
`endif
  wire u_s4_g25_p0_y, u_s4_g25_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g25_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g25_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g25_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g25_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g25_p0 (.addr(word_addr[5:0]), .out(u_s4_g25_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g25_p1 (.addr(word_addr[5:0]), .out(u_s4_g25_p1_y));
`endif
  wire u_s4_g26_p0_y, u_s4_g26_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00c0800030801400)) u_s4_g26_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g26_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1110100080000000)) u_s4_g26_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g26_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00c0800030801400)) u_s4_g26_p0 (.addr(word_addr[5:0]), .out(u_s4_g26_p0_y));
  lut6_bit_plane #(.INIT(64'h1110100080000000)) u_s4_g26_p1 (.addr(word_addr[5:0]), .out(u_s4_g26_p1_y));
`endif
  wire u_s4_g27_p0_y, u_s4_g27_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5487020800010020)) u_s4_g27_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g27_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0240800080408100)) u_s4_g27_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g27_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5487020800010020)) u_s4_g27_p0 (.addr(word_addr[5:0]), .out(u_s4_g27_p0_y));
  lut6_bit_plane #(.INIT(64'h0240800080408100)) u_s4_g27_p1 (.addr(word_addr[5:0]), .out(u_s4_g27_p1_y));
`endif
  wire u_s4_g28_p0_y, u_s4_g28_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g28_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g28_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g28_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g28_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g28_p0 (.addr(word_addr[5:0]), .out(u_s4_g28_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g28_p1 (.addr(word_addr[5:0]), .out(u_s4_g28_p1_y));
`endif
  wire u_s4_g29_p0_y, u_s4_g29_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g29_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g29_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g29_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g29_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g29_p0 (.addr(word_addr[5:0]), .out(u_s4_g29_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g29_p1 (.addr(word_addr[5:0]), .out(u_s4_g29_p1_y));
`endif
  wire u_s4_g30_p0_y, u_s4_g30_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0090020870821422)) u_s4_g30_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g30_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1161d00080240000)) u_s4_g30_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g30_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0090020870821422)) u_s4_g30_p0 (.addr(word_addr[5:0]), .out(u_s4_g30_p0_y));
  lut6_bit_plane #(.INIT(64'h1161d00080240000)) u_s4_g30_p1 (.addr(word_addr[5:0]), .out(u_s4_g30_p1_y));
`endif
  wire u_s4_g31_p0_y, u_s4_g31_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h100020080c064030)) u_s4_g31_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g31_p0_y));
  (* keep *) LUT6 #(.INIT(64'h06ca000200018000)) u_s4_g31_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g31_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h100020080c064030)) u_s4_g31_p0 (.addr(word_addr[5:0]), .out(u_s4_g31_p0_y));
  lut6_bit_plane #(.INIT(64'h06ca000200018000)) u_s4_g31_p1 (.addr(word_addr[5:0]), .out(u_s4_g31_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      5'd0: begin lane_b0[4] = u_s4_g0_p0_y; lane_b1[4] = u_s4_g0_p1_y; end
      5'd1: begin lane_b0[4] = u_s4_g1_p0_y; lane_b1[4] = u_s4_g1_p1_y; end
      5'd2: begin lane_b0[4] = u_s4_g2_p0_y; lane_b1[4] = u_s4_g2_p1_y; end
      5'd3: begin lane_b0[4] = u_s4_g3_p0_y; lane_b1[4] = u_s4_g3_p1_y; end
      5'd4: begin lane_b0[4] = u_s4_g4_p0_y; lane_b1[4] = u_s4_g4_p1_y; end
      5'd5: begin lane_b0[4] = u_s4_g5_p0_y; lane_b1[4] = u_s4_g5_p1_y; end
      5'd6: begin lane_b0[4] = u_s4_g6_p0_y; lane_b1[4] = u_s4_g6_p1_y; end
      5'd7: begin lane_b0[4] = u_s4_g7_p0_y; lane_b1[4] = u_s4_g7_p1_y; end
      5'd8: begin lane_b0[4] = u_s4_g8_p0_y; lane_b1[4] = u_s4_g8_p1_y; end
      5'd9: begin lane_b0[4] = u_s4_g9_p0_y; lane_b1[4] = u_s4_g9_p1_y; end
      5'd10: begin lane_b0[4] = u_s4_g10_p0_y; lane_b1[4] = u_s4_g10_p1_y; end
      5'd11: begin lane_b0[4] = u_s4_g11_p0_y; lane_b1[4] = u_s4_g11_p1_y; end
      5'd12: begin lane_b0[4] = u_s4_g12_p0_y; lane_b1[4] = u_s4_g12_p1_y; end
      5'd13: begin lane_b0[4] = u_s4_g13_p0_y; lane_b1[4] = u_s4_g13_p1_y; end
      5'd14: begin lane_b0[4] = u_s4_g14_p0_y; lane_b1[4] = u_s4_g14_p1_y; end
      5'd15: begin lane_b0[4] = u_s4_g15_p0_y; lane_b1[4] = u_s4_g15_p1_y; end
      5'd16: begin lane_b0[4] = u_s4_g16_p0_y; lane_b1[4] = u_s4_g16_p1_y; end
      5'd17: begin lane_b0[4] = u_s4_g17_p0_y; lane_b1[4] = u_s4_g17_p1_y; end
      5'd18: begin lane_b0[4] = u_s4_g18_p0_y; lane_b1[4] = u_s4_g18_p1_y; end
      5'd19: begin lane_b0[4] = u_s4_g19_p0_y; lane_b1[4] = u_s4_g19_p1_y; end
      5'd20: begin lane_b0[4] = u_s4_g20_p0_y; lane_b1[4] = u_s4_g20_p1_y; end
      5'd21: begin lane_b0[4] = u_s4_g21_p0_y; lane_b1[4] = u_s4_g21_p1_y; end
      5'd22: begin lane_b0[4] = u_s4_g22_p0_y; lane_b1[4] = u_s4_g22_p1_y; end
      5'd23: begin lane_b0[4] = u_s4_g23_p0_y; lane_b1[4] = u_s4_g23_p1_y; end
      5'd24: begin lane_b0[4] = u_s4_g24_p0_y; lane_b1[4] = u_s4_g24_p1_y; end
      5'd25: begin lane_b0[4] = u_s4_g25_p0_y; lane_b1[4] = u_s4_g25_p1_y; end
      5'd26: begin lane_b0[4] = u_s4_g26_p0_y; lane_b1[4] = u_s4_g26_p1_y; end
      5'd27: begin lane_b0[4] = u_s4_g27_p0_y; lane_b1[4] = u_s4_g27_p1_y; end
      5'd28: begin lane_b0[4] = u_s4_g28_p0_y; lane_b1[4] = u_s4_g28_p1_y; end
      5'd29: begin lane_b0[4] = u_s4_g29_p0_y; lane_b1[4] = u_s4_g29_p1_y; end
      5'd30: begin lane_b0[4] = u_s4_g30_p0_y; lane_b1[4] = u_s4_g30_p1_y; end
      5'd31: begin lane_b0[4] = u_s4_g31_p0_y; lane_b1[4] = u_s4_g31_p1_y; end
      default: begin lane_b0[4] = 1'b0; lane_b1[4] = 1'b0; end
    endcase
  end
  wire u_s5_g0_p0_y, u_s5_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s5_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s5_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s5_g0_p0 (.addr(word_addr[5:0]), .out(u_s5_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s5_g0_p1 (.addr(word_addr[5:0]), .out(u_s5_g0_p1_y));
`endif
  wire u_s5_g1_p0_y, u_s5_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s5_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s5_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s5_g1_p0 (.addr(word_addr[5:0]), .out(u_s5_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s5_g1_p1 (.addr(word_addr[5:0]), .out(u_s5_g1_p1_y));
`endif
  wire u_s5_g2_p0_y, u_s5_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h52d0020060221402)) u_s5_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000101890800020)) u_s5_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h52d0020060221402)) u_s5_g2_p0 (.addr(word_addr[5:0]), .out(u_s5_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000101890800020)) u_s5_g2_p1 (.addr(word_addr[5:0]), .out(u_s5_g2_p1_y));
`endif
  wire u_s5_g3_p0_y, u_s5_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1004020041410030)) u_s5_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0042800006008000)) u_s5_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1004020041410030)) u_s5_g3_p0 (.addr(word_addr[5:0]), .out(u_s5_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0042800006008000)) u_s5_g3_p1 (.addr(word_addr[5:0]), .out(u_s5_g3_p1_y));
`endif
  wire u_s5_g4_p0_y, u_s5_g4_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s5_g4_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g4_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s5_g4_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g4_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s5_g4_p0 (.addr(word_addr[5:0]), .out(u_s5_g4_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s5_g4_p1 (.addr(word_addr[5:0]), .out(u_s5_g4_p1_y));
`endif
  wire u_s5_g5_p0_y, u_s5_g5_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s5_g5_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g5_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s5_g5_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g5_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s5_g5_p0 (.addr(word_addr[5:0]), .out(u_s5_g5_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s5_g5_p1 (.addr(word_addr[5:0]), .out(u_s5_g5_p1_y));
`endif
  wire u_s5_g6_p0_y, u_s5_g6_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6200000840a01020)) u_s5_g6_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g6_p0_y));
  (* keep *) LUT6 #(.INIT(64'h11902202b000040a)) u_s5_g6_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g6_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6200000840a01020)) u_s5_g6_p0 (.addr(word_addr[5:0]), .out(u_s5_g6_p0_y));
  lut6_bit_plane #(.INIT(64'h11902202b000040a)) u_s5_g6_p1 (.addr(word_addr[5:0]), .out(u_s5_g6_p1_y));
`endif
  wire u_s5_g7_p0_y, u_s5_g7_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h044400008d044000)) u_s5_g7_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g7_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0089020040018020)) u_s5_g7_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g7_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h044400008d044000)) u_s5_g7_p0 (.addr(word_addr[5:0]), .out(u_s5_g7_p0_y));
  lut6_bit_plane #(.INIT(64'h0089020040018020)) u_s5_g7_p1 (.addr(word_addr[5:0]), .out(u_s5_g7_p1_y));
`endif
  wire u_s5_g8_p0_y, u_s5_g8_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s5_g8_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g8_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s5_g8_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g8_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s5_g8_p0 (.addr(word_addr[5:0]), .out(u_s5_g8_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s5_g8_p1 (.addr(word_addr[5:0]), .out(u_s5_g8_p1_y));
`endif
  wire u_s5_g9_p0_y, u_s5_g9_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s5_g9_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g9_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s5_g9_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g9_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s5_g9_p0 (.addr(word_addr[5:0]), .out(u_s5_g9_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s5_g9_p1 (.addr(word_addr[5:0]), .out(u_s5_g9_p1_y));
`endif
  wire u_s5_g10_p0_y, u_s5_g10_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00c01000400a0400)) u_s5_g10_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g10_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5210000000000002)) u_s5_g10_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g10_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00c01000400a0400)) u_s5_g10_p0 (.addr(word_addr[5:0]), .out(u_s5_g10_p0_y));
  lut6_bit_plane #(.INIT(64'h5210000000000002)) u_s5_g10_p1 (.addr(word_addr[5:0]), .out(u_s5_g10_p1_y));
`endif
  wire u_s5_g11_p0_y, u_s5_g11_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h048c000800000010)) u_s5_g11_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g11_p0_y));
  (* keep *) LUT6 #(.INIT(64'h420080000500c020)) u_s5_g11_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g11_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h048c000800000010)) u_s5_g11_p0 (.addr(word_addr[5:0]), .out(u_s5_g11_p0_y));
  lut6_bit_plane #(.INIT(64'h420080000500c020)) u_s5_g11_p1 (.addr(word_addr[5:0]), .out(u_s5_g11_p1_y));
`endif
  wire u_s5_g12_p0_y, u_s5_g12_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s5_g12_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g12_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s5_g12_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g12_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s5_g12_p0 (.addr(word_addr[5:0]), .out(u_s5_g12_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s5_g12_p1 (.addr(word_addr[5:0]), .out(u_s5_g12_p1_y));
`endif
  wire u_s5_g13_p0_y, u_s5_g13_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s5_g13_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g13_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s5_g13_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g13_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s5_g13_p0 (.addr(word_addr[5:0]), .out(u_s5_g13_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s5_g13_p1 (.addr(word_addr[5:0]), .out(u_s5_g13_p1_y));
`endif
  wire u_s5_g14_p0_y, u_s5_g14_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00c0000040220000)) u_s5_g14_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g14_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5210000800000002)) u_s5_g14_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g14_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00c0000040220000)) u_s5_g14_p0 (.addr(word_addr[5:0]), .out(u_s5_g14_p0_y));
  lut6_bit_plane #(.INIT(64'h5210000800000002)) u_s5_g14_p1 (.addr(word_addr[5:0]), .out(u_s5_g14_p1_y));
`endif
  wire u_s5_g15_p0_y, u_s5_g15_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h04cc000800000010)) u_s5_g15_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g15_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000005000020)) u_s5_g15_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g15_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h04cc000800000010)) u_s5_g15_p0 (.addr(word_addr[5:0]), .out(u_s5_g15_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000005000020)) u_s5_g15_p1 (.addr(word_addr[5:0]), .out(u_s5_g15_p1_y));
`endif
  wire u_s5_g16_p0_y, u_s5_g16_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1291230260024808)) u_s5_g16_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g16_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0040500000600021)) u_s5_g16_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g16_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1291230260024808)) u_s5_g16_p0 (.addr(word_addr[5:0]), .out(u_s5_g16_p0_y));
  lut6_bit_plane #(.INIT(64'h0040500000600021)) u_s5_g16_p1 (.addr(word_addr[5:0]), .out(u_s5_g16_p1_y));
`endif
  wire u_s5_g17_p0_y, u_s5_g17_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h568508004203c520)) u_s5_g17_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g17_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0048200080440810)) u_s5_g17_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g17_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h568508004203c520)) u_s5_g17_p0 (.addr(word_addr[5:0]), .out(u_s5_g17_p0_y));
  lut6_bit_plane #(.INIT(64'h0048200080440810)) u_s5_g17_p1 (.addr(word_addr[5:0]), .out(u_s5_g17_p1_y));
`endif
  wire u_s5_g18_p0_y, u_s5_g18_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1231320250020088)) u_s5_g18_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g18_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6100000880601403)) u_s5_g18_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g18_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1231320250020088)) u_s5_g18_p0 (.addr(word_addr[5:0]), .out(u_s5_g18_p0_y));
  lut6_bit_plane #(.INIT(64'h6100000880601403)) u_s5_g18_p1 (.addr(word_addr[5:0]), .out(u_s5_g18_p1_y));
`endif
  wire u_s5_g19_p0_y, u_s5_g19_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h50a308084100c020)) u_s5_g19_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g19_p0_y));
  (* keep *) LUT6 #(.INIT(64'h020802028a000810)) u_s5_g19_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g19_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h50a308084100c020)) u_s5_g19_p0 (.addr(word_addr[5:0]), .out(u_s5_g19_p0_y));
  lut6_bit_plane #(.INIT(64'h020802028a000810)) u_s5_g19_p1 (.addr(word_addr[5:0]), .out(u_s5_g19_p1_y));
`endif
  wire u_s5_g20_p0_y, u_s5_g20_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0180810020261c00)) u_s5_g20_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g20_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1210502a10c80023)) u_s5_g20_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g20_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0180810020261c00)) u_s5_g20_p0 (.addr(word_addr[5:0]), .out(u_s5_g20_p0_y));
  lut6_bit_plane #(.INIT(64'h1210502a10c80023)) u_s5_g20_p1 (.addr(word_addr[5:0]), .out(u_s5_g20_p1_y));
`endif
  wire u_s5_g21_p0_y, u_s5_g21_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h568c0a0808030420)) u_s5_g21_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g21_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0040a0020244c901)) u_s5_g21_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g21_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h568c0a0808030420)) u_s5_g21_p0 (.addr(word_addr[5:0]), .out(u_s5_g21_p0_y));
  lut6_bit_plane #(.INIT(64'h0040a0020244c901)) u_s5_g21_p1 (.addr(word_addr[5:0]), .out(u_s5_g21_p1_y));
`endif
  wire u_s5_g22_p0_y, u_s5_g22_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6040000800001402)) u_s5_g22_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g22_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1080300060020008)) u_s5_g22_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g22_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6040000800001402)) u_s5_g22_p0 (.addr(word_addr[5:0]), .out(u_s5_g22_p0_y));
  lut6_bit_plane #(.INIT(64'h1080300060020008)) u_s5_g22_p1 (.addr(word_addr[5:0]), .out(u_s5_g22_p1_y));
`endif
  wire u_s5_g23_p0_y, u_s5_g23_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0200020009440000)) u_s5_g23_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g23_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4009000004018000)) u_s5_g23_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g23_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0200020009440000)) u_s5_g23_p0 (.addr(word_addr[5:0]), .out(u_s5_g23_p0_y));
  lut6_bit_plane #(.INIT(64'h4009000004018000)) u_s5_g23_p1 (.addr(word_addr[5:0]), .out(u_s5_g23_p1_y));
`endif
  wire u_s5_g24_p0_y, u_s5_g24_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s5_g24_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g24_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s5_g24_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g24_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s5_g24_p0 (.addr(word_addr[5:0]), .out(u_s5_g24_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s5_g24_p1 (.addr(word_addr[5:0]), .out(u_s5_g24_p1_y));
`endif
  wire u_s5_g25_p0_y, u_s5_g25_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s5_g25_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g25_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s5_g25_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g25_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s5_g25_p0 (.addr(word_addr[5:0]), .out(u_s5_g25_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s5_g25_p1 (.addr(word_addr[5:0]), .out(u_s5_g25_p1_y));
`endif
  wire u_s5_g26_p0_y, u_s5_g26_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0090120820825c22)) u_s5_g26_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g26_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0161c00090640000)) u_s5_g26_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g26_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0090120820825c22)) u_s5_g26_p0 (.addr(word_addr[5:0]), .out(u_s5_g26_p0_y));
  lut6_bit_plane #(.INIT(64'h0161c00090640000)) u_s5_g26_p1 (.addr(word_addr[5:0]), .out(u_s5_g26_p1_y));
`endif
  wire u_s5_g27_p0_y, u_s5_g27_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h100020080c464130)) u_s5_g27_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g27_p0_y));
  (* keep *) LUT6 #(.INIT(64'h46ce000240018000)) u_s5_g27_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g27_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h100020080c464130)) u_s5_g27_p0 (.addr(word_addr[5:0]), .out(u_s5_g27_p0_y));
  lut6_bit_plane #(.INIT(64'h46ce000240018000)) u_s5_g27_p1 (.addr(word_addr[5:0]), .out(u_s5_g27_p1_y));
`endif
  wire u_s5_g28_p0_y, u_s5_g28_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s5_g28_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g28_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s5_g28_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g28_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s5_g28_p0 (.addr(word_addr[5:0]), .out(u_s5_g28_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s5_g28_p1 (.addr(word_addr[5:0]), .out(u_s5_g28_p1_y));
`endif
  wire u_s5_g29_p0_y, u_s5_g29_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s5_g29_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g29_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s5_g29_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g29_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s5_g29_p0 (.addr(word_addr[5:0]), .out(u_s5_g29_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s5_g29_p1 (.addr(word_addr[5:0]), .out(u_s5_g29_p1_y));
`endif
  wire u_s5_g30_p0_y, u_s5_g30_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1310101080020000)) u_s5_g30_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g30_p0_y));
  (* keep *) LUT6 #(.INIT(64'h00c0800030801400)) u_s5_g30_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g30_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1310101080020000)) u_s5_g30_p0 (.addr(word_addr[5:0]), .out(u_s5_g30_p0_y));
  lut6_bit_plane #(.INIT(64'h00c0800030801400)) u_s5_g30_p1 (.addr(word_addr[5:0]), .out(u_s5_g30_p1_y));
`endif
  wire u_s5_g31_p0_y, u_s5_g31_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0240800080408100)) u_s5_g31_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g31_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5487020808010020)) u_s5_g31_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g31_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0240800080408100)) u_s5_g31_p0 (.addr(word_addr[5:0]), .out(u_s5_g31_p0_y));
  lut6_bit_plane #(.INIT(64'h5487020808010020)) u_s5_g31_p1 (.addr(word_addr[5:0]), .out(u_s5_g31_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      5'd0: begin lane_b0[5] = u_s5_g0_p0_y; lane_b1[5] = u_s5_g0_p1_y; end
      5'd1: begin lane_b0[5] = u_s5_g1_p0_y; lane_b1[5] = u_s5_g1_p1_y; end
      5'd2: begin lane_b0[5] = u_s5_g2_p0_y; lane_b1[5] = u_s5_g2_p1_y; end
      5'd3: begin lane_b0[5] = u_s5_g3_p0_y; lane_b1[5] = u_s5_g3_p1_y; end
      5'd4: begin lane_b0[5] = u_s5_g4_p0_y; lane_b1[5] = u_s5_g4_p1_y; end
      5'd5: begin lane_b0[5] = u_s5_g5_p0_y; lane_b1[5] = u_s5_g5_p1_y; end
      5'd6: begin lane_b0[5] = u_s5_g6_p0_y; lane_b1[5] = u_s5_g6_p1_y; end
      5'd7: begin lane_b0[5] = u_s5_g7_p0_y; lane_b1[5] = u_s5_g7_p1_y; end
      5'd8: begin lane_b0[5] = u_s5_g8_p0_y; lane_b1[5] = u_s5_g8_p1_y; end
      5'd9: begin lane_b0[5] = u_s5_g9_p0_y; lane_b1[5] = u_s5_g9_p1_y; end
      5'd10: begin lane_b0[5] = u_s5_g10_p0_y; lane_b1[5] = u_s5_g10_p1_y; end
      5'd11: begin lane_b0[5] = u_s5_g11_p0_y; lane_b1[5] = u_s5_g11_p1_y; end
      5'd12: begin lane_b0[5] = u_s5_g12_p0_y; lane_b1[5] = u_s5_g12_p1_y; end
      5'd13: begin lane_b0[5] = u_s5_g13_p0_y; lane_b1[5] = u_s5_g13_p1_y; end
      5'd14: begin lane_b0[5] = u_s5_g14_p0_y; lane_b1[5] = u_s5_g14_p1_y; end
      5'd15: begin lane_b0[5] = u_s5_g15_p0_y; lane_b1[5] = u_s5_g15_p1_y; end
      5'd16: begin lane_b0[5] = u_s5_g16_p0_y; lane_b1[5] = u_s5_g16_p1_y; end
      5'd17: begin lane_b0[5] = u_s5_g17_p0_y; lane_b1[5] = u_s5_g17_p1_y; end
      5'd18: begin lane_b0[5] = u_s5_g18_p0_y; lane_b1[5] = u_s5_g18_p1_y; end
      5'd19: begin lane_b0[5] = u_s5_g19_p0_y; lane_b1[5] = u_s5_g19_p1_y; end
      5'd20: begin lane_b0[5] = u_s5_g20_p0_y; lane_b1[5] = u_s5_g20_p1_y; end
      5'd21: begin lane_b0[5] = u_s5_g21_p0_y; lane_b1[5] = u_s5_g21_p1_y; end
      5'd22: begin lane_b0[5] = u_s5_g22_p0_y; lane_b1[5] = u_s5_g22_p1_y; end
      5'd23: begin lane_b0[5] = u_s5_g23_p0_y; lane_b1[5] = u_s5_g23_p1_y; end
      5'd24: begin lane_b0[5] = u_s5_g24_p0_y; lane_b1[5] = u_s5_g24_p1_y; end
      5'd25: begin lane_b0[5] = u_s5_g25_p0_y; lane_b1[5] = u_s5_g25_p1_y; end
      5'd26: begin lane_b0[5] = u_s5_g26_p0_y; lane_b1[5] = u_s5_g26_p1_y; end
      5'd27: begin lane_b0[5] = u_s5_g27_p0_y; lane_b1[5] = u_s5_g27_p1_y; end
      5'd28: begin lane_b0[5] = u_s5_g28_p0_y; lane_b1[5] = u_s5_g28_p1_y; end
      5'd29: begin lane_b0[5] = u_s5_g29_p0_y; lane_b1[5] = u_s5_g29_p1_y; end
      5'd30: begin lane_b0[5] = u_s5_g30_p0_y; lane_b1[5] = u_s5_g30_p1_y; end
      5'd31: begin lane_b0[5] = u_s5_g31_p0_y; lane_b1[5] = u_s5_g31_p1_y; end
      default: begin lane_b0[5] = 1'b0; lane_b1[5] = 1'b0; end
    endcase
  end
  wire u_s6_g0_p0_y, u_s6_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s6_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s6_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s6_g0_p0 (.addr(word_addr[5:0]), .out(u_s6_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s6_g0_p1 (.addr(word_addr[5:0]), .out(u_s6_g0_p1_y));
`endif
  wire u_s6_g1_p0_y, u_s6_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s6_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s6_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s6_g1_p0 (.addr(word_addr[5:0]), .out(u_s6_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s6_g1_p1 (.addr(word_addr[5:0]), .out(u_s6_g1_p1_y));
`endif
  wire u_s6_g2_p0_y, u_s6_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h11902200b000000a)) u_s6_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6200040840a01020)) u_s6_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h11902200b000000a)) u_s6_g2_p0 (.addr(word_addr[5:0]), .out(u_s6_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h6200040840a01020)) u_s6_g2_p1 (.addr(word_addr[5:0]), .out(u_s6_g2_p1_y));
`endif
  wire u_s6_g3_p0_y, u_s6_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h008b020002018020)) u_s6_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0444000089044000)) u_s6_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h008b020002018020)) u_s6_g3_p0 (.addr(word_addr[5:0]), .out(u_s6_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0444000089044000)) u_s6_g3_p1 (.addr(word_addr[5:0]), .out(u_s6_g3_p1_y));
`endif
  wire u_s6_g4_p0_y, u_s6_g4_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s6_g4_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g4_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s6_g4_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g4_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s6_g4_p0 (.addr(word_addr[5:0]), .out(u_s6_g4_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s6_g4_p1 (.addr(word_addr[5:0]), .out(u_s6_g4_p1_y));
`endif
  wire u_s6_g5_p0_y, u_s6_g5_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s6_g5_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g5_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s6_g5_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g5_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s6_g5_p0 (.addr(word_addr[5:0]), .out(u_s6_g5_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s6_g5_p1 (.addr(word_addr[5:0]), .out(u_s6_g5_p1_y));
`endif
  wire u_s6_g6_p0_y, u_s6_g6_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1080220020000402)) u_s6_g6_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g6_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2000100010000020)) u_s6_g6_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g6_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1080220020000402)) u_s6_g6_p0 (.addr(word_addr[5:0]), .out(u_s6_g6_p0_y));
  lut6_bit_plane #(.INIT(64'h2000100010000020)) u_s6_g6_p1 (.addr(word_addr[5:0]), .out(u_s6_g6_p1_y));
`endif
  wire u_s6_g7_p0_y, u_s6_g7_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1001020041010020)) u_s6_g7_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g7_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0040000000000000)) u_s6_g7_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g7_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1001020041010020)) u_s6_g7_p0 (.addr(word_addr[5:0]), .out(u_s6_g7_p0_y));
  lut6_bit_plane #(.INIT(64'h0040000000000000)) u_s6_g7_p1 (.addr(word_addr[5:0]), .out(u_s6_g7_p1_y));
`endif
  wire u_s6_g8_p0_y, u_s6_g8_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0180140030ca9443)) u_s6_g8_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g8_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5241020a80200020)) u_s6_g8_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g8_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0180140030ca9443)) u_s6_g8_p0 (.addr(word_addr[5:0]), .out(u_s6_g8_p0_y));
  lut6_bit_plane #(.INIT(64'h5241020a80200020)) u_s6_g8_p1 (.addr(word_addr[5:0]), .out(u_s6_g8_p1_y));
`endif
  wire u_s6_g9_p0_y, u_s6_g9_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h100c22080e040130)) u_s6_g9_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g9_p0_y));
  (* keep *) LUT6 #(.INIT(64'h42c288000141c000)) u_s6_g9_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g9_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h100c22080e040130)) u_s6_g9_p0 (.addr(word_addr[5:0]), .out(u_s6_g9_p0_y));
  lut6_bit_plane #(.INIT(64'h42c288000141c000)) u_s6_g9_p1 (.addr(word_addr[5:0]), .out(u_s6_g9_p1_y));
`endif
  wire u_s6_g10_p0_y, u_s6_g10_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00c00000002a0000)) u_s6_g10_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g10_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5210000800000002)) u_s6_g10_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g10_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00c00000002a0000)) u_s6_g10_p0 (.addr(word_addr[5:0]), .out(u_s6_g10_p0_y));
  lut6_bit_plane #(.INIT(64'h5210000800000002)) u_s6_g10_p1 (.addr(word_addr[5:0]), .out(u_s6_g10_p1_y));
`endif
  wire u_s6_g11_p0_y, u_s6_g11_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h04cc000800000010)) u_s6_g11_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g11_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000800005004020)) u_s6_g11_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g11_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h04cc000800000010)) u_s6_g11_p0 (.addr(word_addr[5:0]), .out(u_s6_g11_p0_y));
  lut6_bit_plane #(.INIT(64'h0000800005004020)) u_s6_g11_p1 (.addr(word_addr[5:0]), .out(u_s6_g11_p1_y));
`endif
  wire u_s6_g12_p0_y, u_s6_g12_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4080060000461080)) u_s6_g12_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g12_p0_y));
  (* keep *) LUT6 #(.INIT(64'h12704008d0080403)) u_s6_g12_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g12_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4080060000461080)) u_s6_g12_p0 (.addr(word_addr[5:0]), .out(u_s6_g12_p0_y));
  lut6_bit_plane #(.INIT(64'h12704008d0080403)) u_s6_g12_p1 (.addr(word_addr[5:0]), .out(u_s6_g12_p1_y));
`endif
  wire u_s6_g13_p0_y, u_s6_g13_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h548e000800030000)) u_s6_g13_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g13_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0240a20001448120)) u_s6_g13_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g13_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h548e000800030000)) u_s6_g13_p0 (.addr(word_addr[5:0]), .out(u_s6_g13_p0_y));
  lut6_bit_plane #(.INIT(64'h0240a20001448120)) u_s6_g13_p1 (.addr(word_addr[5:0]), .out(u_s6_g13_p1_y));
`endif
  wire u_s6_g14_p0_y, u_s6_g14_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0110141032808403)) u_s6_g14_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g14_p0_y));
  (* keep *) LUT6 #(.INIT(64'h52c5020ac02000a0)) u_s6_g14_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g14_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0110141032808403)) u_s6_g14_p0 (.addr(word_addr[5:0]), .out(u_s6_g14_p0_y));
  lut6_bit_plane #(.INIT(64'h52c5020ac02000a0)) u_s6_g14_p1 (.addr(word_addr[5:0]), .out(u_s6_g14_p1_y));
`endif
  wire u_s6_g15_p0_y, u_s6_g15_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h140820080c440030)) u_s6_g15_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g15_p0_y));
  (* keep *) LUT6 #(.INIT(64'h42c60a000101c000)) u_s6_g15_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g15_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h140820080c440030)) u_s6_g15_p0 (.addr(word_addr[5:0]), .out(u_s6_g15_p0_y));
  lut6_bit_plane #(.INIT(64'h42c60a000101c000)) u_s6_g15_p1 (.addr(word_addr[5:0]), .out(u_s6_g15_p1_y));
`endif
  wire u_s6_g16_p0_y, u_s6_g16_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h21800010a0620009)) u_s6_g16_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g16_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1250222a10800002)) u_s6_g16_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g16_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h21800010a0620009)) u_s6_g16_p0 (.addr(word_addr[5:0]), .out(u_s6_g16_p0_y));
  lut6_bit_plane #(.INIT(64'h1250222a10800002)) u_s6_g16_p1 (.addr(word_addr[5:0]), .out(u_s6_g16_p1_y));
`endif
  wire u_s6_g17_p0_y, u_s6_g17_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h040c000000010030)) u_s6_g17_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g17_p0_y));
  (* keep *) LUT6 #(.INIT(64'h42c3000a0104c000)) u_s6_g17_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g17_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h040c000000010030)) u_s6_g17_p0 (.addr(word_addr[5:0]), .out(u_s6_g17_p0_y));
  lut6_bit_plane #(.INIT(64'h42c3000a0104c000)) u_s6_g17_p1 (.addr(word_addr[5:0]), .out(u_s6_g17_p1_y));
`endif
  wire u_s6_g18_p0_y, u_s6_g18_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1290320250020088)) u_s6_g18_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g18_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6140000880601403)) u_s6_g18_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g18_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1290320250020088)) u_s6_g18_p0 (.addr(word_addr[5:0]), .out(u_s6_g18_p0_y));
  lut6_bit_plane #(.INIT(64'h6140000880601403)) u_s6_g18_p1 (.addr(word_addr[5:0]), .out(u_s6_g18_p1_y));
`endif
  wire u_s6_g19_p0_y, u_s6_g19_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h548700084100c000)) u_s6_g19_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g19_p0_y));
  (* keep *) LUT6 #(.INIT(64'h020802028a040010)) u_s6_g19_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g19_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h548700084100c000)) u_s6_g19_p0 (.addr(word_addr[5:0]), .out(u_s6_g19_p0_y));
  lut6_bit_plane #(.INIT(64'h020802028a040010)) u_s6_g19_p1 (.addr(word_addr[5:0]), .out(u_s6_g19_p1_y));
`endif
  wire u_s6_g20_p0_y, u_s6_g20_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1070500810c00023)) u_s6_g20_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g20_p0_y));
  (* keep *) LUT6 #(.INIT(64'h01818300e0045c00)) u_s6_g20_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g20_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1070500810c00023)) u_s6_g20_p0 (.addr(word_addr[5:0]), .out(u_s6_g20_p0_y));
  lut6_bit_plane #(.INIT(64'h01818300e0045c00)) u_s6_g20_p1 (.addr(word_addr[5:0]), .out(u_s6_g20_p1_y));
`endif
  wire u_s6_g21_p0_y, u_s6_g21_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0043a00000448800)) u_s6_g21_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g21_p0_y));
  (* keep *) LUT6 #(.INIT(64'h560c080048030420)) u_s6_g21_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g21_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0043a00000448800)) u_s6_g21_p0 (.addr(word_addr[5:0]), .out(u_s6_g21_p0_y));
  lut6_bit_plane #(.INIT(64'h560c080048030420)) u_s6_g21_p1 (.addr(word_addr[5:0]), .out(u_s6_g21_p1_y));
`endif
  wire u_s6_g22_p0_y, u_s6_g22_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1080320040020008)) u_s6_g22_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g22_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6040000800801402)) u_s6_g22_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g22_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1080320040020008)) u_s6_g22_p0 (.addr(word_addr[5:0]), .out(u_s6_g22_p0_y));
  lut6_bit_plane #(.INIT(64'h6040000800801402)) u_s6_g22_p1 (.addr(word_addr[5:0]), .out(u_s6_g22_p1_y));
`endif
  wire u_s6_g23_p0_y, u_s6_g23_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h400d000044018000)) u_s6_g23_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g23_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0200020009440000)) u_s6_g23_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g23_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h400d000044018000)) u_s6_g23_p0 (.addr(word_addr[5:0]), .out(u_s6_g23_p0_y));
  lut6_bit_plane #(.INIT(64'h0200020009440000)) u_s6_g23_p1 (.addr(word_addr[5:0]), .out(u_s6_g23_p1_y));
`endif
  wire u_s6_g24_p0_y, u_s6_g24_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s6_g24_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g24_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s6_g24_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g24_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s6_g24_p0 (.addr(word_addr[5:0]), .out(u_s6_g24_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s6_g24_p1 (.addr(word_addr[5:0]), .out(u_s6_g24_p1_y));
`endif
  wire u_s6_g25_p0_y, u_s6_g25_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s6_g25_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g25_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s6_g25_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g25_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s6_g25_p0 (.addr(word_addr[5:0]), .out(u_s6_g25_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s6_g25_p1 (.addr(word_addr[5:0]), .out(u_s6_g25_p1_y));
`endif
  wire u_s6_g26_p0_y, u_s6_g26_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0080000030821402)) u_s6_g26_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g26_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1140100080200000)) u_s6_g26_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g26_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0080000030821402)) u_s6_g26_p0 (.addr(word_addr[5:0]), .out(u_s6_g26_p0_y));
  lut6_bit_plane #(.INIT(64'h1140100080200000)) u_s6_g26_p1 (.addr(word_addr[5:0]), .out(u_s6_g26_p1_y));
`endif
  wire u_s6_g27_p0_y, u_s6_g27_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5006220804040020)) u_s6_g27_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g27_p0_y));
  (* keep *) LUT6 #(.INIT(64'h06c8000200408000)) u_s6_g27_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g27_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5006220804040020)) u_s6_g27_p0 (.addr(word_addr[5:0]), .out(u_s6_g27_p0_y));
  lut6_bit_plane #(.INIT(64'h06c8000200408000)) u_s6_g27_p1 (.addr(word_addr[5:0]), .out(u_s6_g27_p1_y));
`endif
  wire u_s6_g28_p0_y, u_s6_g28_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s6_g28_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g28_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s6_g28_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g28_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s6_g28_p0 (.addr(word_addr[5:0]), .out(u_s6_g28_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s6_g28_p1 (.addr(word_addr[5:0]), .out(u_s6_g28_p1_y));
`endif
  wire u_s6_g29_p0_y, u_s6_g29_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s6_g29_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g29_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s6_g29_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g29_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s6_g29_p0 (.addr(word_addr[5:0]), .out(u_s6_g29_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s6_g29_p1 (.addr(word_addr[5:0]), .out(u_s6_g29_p1_y));
`endif
  wire u_s6_g30_p0_y, u_s6_g30_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1110100080020000)) u_s6_g30_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g30_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0080800030801400)) u_s6_g30_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g30_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1110100080020000)) u_s6_g30_p0 (.addr(word_addr[5:0]), .out(u_s6_g30_p0_y));
  lut6_bit_plane #(.INIT(64'h0080800030801400)) u_s6_g30_p1 (.addr(word_addr[5:0]), .out(u_s6_g30_p1_y));
`endif
  wire u_s6_g31_p0_y, u_s6_g31_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0240800000408000)) u_s6_g31_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g31_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5487020800010020)) u_s6_g31_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g31_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0240800000408000)) u_s6_g31_p0 (.addr(word_addr[5:0]), .out(u_s6_g31_p0_y));
  lut6_bit_plane #(.INIT(64'h5487020800010020)) u_s6_g31_p1 (.addr(word_addr[5:0]), .out(u_s6_g31_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      5'd0: begin lane_b0[6] = u_s6_g0_p0_y; lane_b1[6] = u_s6_g0_p1_y; end
      5'd1: begin lane_b0[6] = u_s6_g1_p0_y; lane_b1[6] = u_s6_g1_p1_y; end
      5'd2: begin lane_b0[6] = u_s6_g2_p0_y; lane_b1[6] = u_s6_g2_p1_y; end
      5'd3: begin lane_b0[6] = u_s6_g3_p0_y; lane_b1[6] = u_s6_g3_p1_y; end
      5'd4: begin lane_b0[6] = u_s6_g4_p0_y; lane_b1[6] = u_s6_g4_p1_y; end
      5'd5: begin lane_b0[6] = u_s6_g5_p0_y; lane_b1[6] = u_s6_g5_p1_y; end
      5'd6: begin lane_b0[6] = u_s6_g6_p0_y; lane_b1[6] = u_s6_g6_p1_y; end
      5'd7: begin lane_b0[6] = u_s6_g7_p0_y; lane_b1[6] = u_s6_g7_p1_y; end
      5'd8: begin lane_b0[6] = u_s6_g8_p0_y; lane_b1[6] = u_s6_g8_p1_y; end
      5'd9: begin lane_b0[6] = u_s6_g9_p0_y; lane_b1[6] = u_s6_g9_p1_y; end
      5'd10: begin lane_b0[6] = u_s6_g10_p0_y; lane_b1[6] = u_s6_g10_p1_y; end
      5'd11: begin lane_b0[6] = u_s6_g11_p0_y; lane_b1[6] = u_s6_g11_p1_y; end
      5'd12: begin lane_b0[6] = u_s6_g12_p0_y; lane_b1[6] = u_s6_g12_p1_y; end
      5'd13: begin lane_b0[6] = u_s6_g13_p0_y; lane_b1[6] = u_s6_g13_p1_y; end
      5'd14: begin lane_b0[6] = u_s6_g14_p0_y; lane_b1[6] = u_s6_g14_p1_y; end
      5'd15: begin lane_b0[6] = u_s6_g15_p0_y; lane_b1[6] = u_s6_g15_p1_y; end
      5'd16: begin lane_b0[6] = u_s6_g16_p0_y; lane_b1[6] = u_s6_g16_p1_y; end
      5'd17: begin lane_b0[6] = u_s6_g17_p0_y; lane_b1[6] = u_s6_g17_p1_y; end
      5'd18: begin lane_b0[6] = u_s6_g18_p0_y; lane_b1[6] = u_s6_g18_p1_y; end
      5'd19: begin lane_b0[6] = u_s6_g19_p0_y; lane_b1[6] = u_s6_g19_p1_y; end
      5'd20: begin lane_b0[6] = u_s6_g20_p0_y; lane_b1[6] = u_s6_g20_p1_y; end
      5'd21: begin lane_b0[6] = u_s6_g21_p0_y; lane_b1[6] = u_s6_g21_p1_y; end
      5'd22: begin lane_b0[6] = u_s6_g22_p0_y; lane_b1[6] = u_s6_g22_p1_y; end
      5'd23: begin lane_b0[6] = u_s6_g23_p0_y; lane_b1[6] = u_s6_g23_p1_y; end
      5'd24: begin lane_b0[6] = u_s6_g24_p0_y; lane_b1[6] = u_s6_g24_p1_y; end
      5'd25: begin lane_b0[6] = u_s6_g25_p0_y; lane_b1[6] = u_s6_g25_p1_y; end
      5'd26: begin lane_b0[6] = u_s6_g26_p0_y; lane_b1[6] = u_s6_g26_p1_y; end
      5'd27: begin lane_b0[6] = u_s6_g27_p0_y; lane_b1[6] = u_s6_g27_p1_y; end
      5'd28: begin lane_b0[6] = u_s6_g28_p0_y; lane_b1[6] = u_s6_g28_p1_y; end
      5'd29: begin lane_b0[6] = u_s6_g29_p0_y; lane_b1[6] = u_s6_g29_p1_y; end
      5'd30: begin lane_b0[6] = u_s6_g30_p0_y; lane_b1[6] = u_s6_g30_p1_y; end
      5'd31: begin lane_b0[6] = u_s6_g31_p0_y; lane_b1[6] = u_s6_g31_p1_y; end
      default: begin lane_b0[6] = 1'b0; lane_b1[6] = 1'b0; end
    endcase
  end
  wire u_s7_g0_p0_y, u_s7_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h010034b090400000)) u_s7_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h72d0020a62a21480)) u_s7_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h010034b090400000)) u_s7_g0_p0 (.addr(word_addr[5:0]), .out(u_s7_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h72d0020a62a21480)) u_s7_g0_p1 (.addr(word_addr[5:0]), .out(u_s7_g0_p1_y));
`endif
  wire u_s7_g1_p0_y, u_s7_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h44cba00806048400)) u_s7_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1204004049414870)) u_s7_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h44cba00806048400)) u_s7_g1_p0 (.addr(word_addr[5:0]), .out(u_s7_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h1204004049414870)) u_s7_g1_p1 (.addr(word_addr[5:0]), .out(u_s7_g1_p1_y));
`endif
  wire u_s7_g2_p0_y, u_s7_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000101810000000)) u_s7_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5080060020201402)) u_s7_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000101810000000)) u_s7_g2_p0 (.addr(word_addr[5:0]), .out(u_s7_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h5080060020201402)) u_s7_g2_p1 (.addr(word_addr[5:0]), .out(u_s7_g2_p1_y));
`endif
  wire u_s7_g3_p0_y, u_s7_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0042800004008400)) u_s7_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1004000041410030)) u_s7_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0042800004008400)) u_s7_g3_p0 (.addr(word_addr[5:0]), .out(u_s7_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h1004000041410030)) u_s7_g3_p1 (.addr(word_addr[5:0]), .out(u_s7_g3_p1_y));
`endif
  wire u_s7_g4_p0_y, u_s7_g4_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0100140020c00080)) u_s7_g4_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g4_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5260020a00221002)) u_s7_g4_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g4_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0100140020c00080)) u_s7_g4_p0 (.addr(word_addr[5:0]), .out(u_s7_g4_p0_y));
  lut6_bit_plane #(.INIT(64'h5260020a00221002)) u_s7_g4_p1 (.addr(word_addr[5:0]), .out(u_s7_g4_p1_y));
`endif
  wire u_s7_g5_p0_y, u_s7_g5_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0009000002008400)) u_s7_g5_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g5_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1404020009404020)) u_s7_g5_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g5_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0009000002008400)) u_s7_g5_p0 (.addr(word_addr[5:0]), .out(u_s7_g5_p0_y));
  lut6_bit_plane #(.INIT(64'h1404020009404020)) u_s7_g5_p1 (.addr(word_addr[5:0]), .out(u_s7_g5_p1_y));
`endif
  wire u_s7_g6_p0_y, u_s7_g6_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s7_g6_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g6_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s7_g6_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g6_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s7_g6_p0 (.addr(word_addr[5:0]), .out(u_s7_g6_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s7_g6_p1 (.addr(word_addr[5:0]), .out(u_s7_g6_p1_y));
`endif
  wire u_s7_g7_p0_y, u_s7_g7_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s7_g7_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g7_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s7_g7_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g7_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s7_g7_p0 (.addr(word_addr[5:0]), .out(u_s7_g7_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s7_g7_p1 (.addr(word_addr[5:0]), .out(u_s7_g7_p1_y));
`endif
  wire u_s7_g8_p0_y, u_s7_g8_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000621000)) u_s7_g8_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g8_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1050000800000002)) u_s7_g8_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g8_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000621000)) u_s7_g8_p0 (.addr(word_addr[5:0]), .out(u_s7_g8_p0_y));
  lut6_bit_plane #(.INIT(64'h1050000800000002)) u_s7_g8_p1 (.addr(word_addr[5:0]), .out(u_s7_g8_p1_y));
`endif
  wire u_s7_g9_p0_y, u_s7_g9_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h408c020800000000)) u_s7_g9_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g9_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0240000045400020)) u_s7_g9_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g9_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h408c020800000000)) u_s7_g9_p0 (.addr(word_addr[5:0]), .out(u_s7_g9_p0_y));
  lut6_bit_plane #(.INIT(64'h0240000045400020)) u_s7_g9_p1 (.addr(word_addr[5:0]), .out(u_s7_g9_p1_y));
`endif
  wire u_s7_g10_p0_y, u_s7_g10_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5010000000000002)) u_s7_g10_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g10_p0_y));
  (* keep *) LUT6 #(.INIT(64'h00c0000040220000)) u_s7_g10_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g10_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5010000000000002)) u_s7_g10_p0 (.addr(word_addr[5:0]), .out(u_s7_g10_p0_y));
  lut6_bit_plane #(.INIT(64'h00c0000040220000)) u_s7_g10_p1 (.addr(word_addr[5:0]), .out(u_s7_g10_p1_y));
`endif
  wire u_s7_g11_p0_y, u_s7_g11_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000005000020)) u_s7_g11_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g11_p0_y));
  (* keep *) LUT6 #(.INIT(64'h04cc000800000000)) u_s7_g11_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g11_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000005000020)) u_s7_g11_p0 (.addr(word_addr[5:0]), .out(u_s7_g11_p0_y));
  lut6_bit_plane #(.INIT(64'h04cc000800000000)) u_s7_g11_p1 (.addr(word_addr[5:0]), .out(u_s7_g11_p1_y));
`endif
  wire u_s7_g12_p0_y, u_s7_g12_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1000000000000000)) u_s7_g12_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g12_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0080000000000400)) u_s7_g12_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g12_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1000000000000000)) u_s7_g12_p0 (.addr(word_addr[5:0]), .out(u_s7_g12_p0_y));
  lut6_bit_plane #(.INIT(64'h0080000000000400)) u_s7_g12_p1 (.addr(word_addr[5:0]), .out(u_s7_g12_p1_y));
`endif
  wire u_s7_g13_p0_y, u_s7_g13_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4000000004000000)) u_s7_g13_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g13_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0040000000000000)) u_s7_g13_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g13_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4000000004000000)) u_s7_g13_p0 (.addr(word_addr[5:0]), .out(u_s7_g13_p0_y));
  lut6_bit_plane #(.INIT(64'h0040000000000000)) u_s7_g13_p1 (.addr(word_addr[5:0]), .out(u_s7_g13_p1_y));
`endif
  wire u_s7_g14_p0_y, u_s7_g14_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5010000810000002)) u_s7_g14_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g14_p0_y));
  (* keep *) LUT6 #(.INIT(64'h00c0000000220000)) u_s7_g14_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g14_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5010000810000002)) u_s7_g14_p0 (.addr(word_addr[5:0]), .out(u_s7_g14_p0_y));
  lut6_bit_plane #(.INIT(64'h00c0000000220000)) u_s7_g14_p1 (.addr(word_addr[5:0]), .out(u_s7_g14_p1_y));
`endif
  wire u_s7_g15_p0_y, u_s7_g15_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000005000020)) u_s7_g15_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g15_p0_y));
  (* keep *) LUT6 #(.INIT(64'h04cc020800000000)) u_s7_g15_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g15_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000005000020)) u_s7_g15_p0 (.addr(word_addr[5:0]), .out(u_s7_g15_p0_y));
  lut6_bit_plane #(.INIT(64'h04cc020800000000)) u_s7_g15_p1 (.addr(word_addr[5:0]), .out(u_s7_g15_p1_y));
`endif
  wire u_s7_g16_p0_y, u_s7_g16_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h61808010a266942b)) u_s7_g16_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g16_p0_y));
  (* keep *) LUT6 #(.INIT(64'h125536aa50804040)) u_s7_g16_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g16_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h61808010a266942b)) u_s7_g16_p0 (.addr(word_addr[5:0]), .out(u_s7_g16_p0_y));
  lut6_bit_plane #(.INIT(64'h125536aa50804040)) u_s7_g16_p1 (.addr(word_addr[5:0]), .out(u_s7_g16_p1_y));
`endif
  wire u_s7_g17_p0_y, u_s7_g17_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0408024284890830)) u_s7_g17_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g17_p0_y));
  (* keep *) LUT6 #(.INIT(64'h52e7a8084144c500)) u_s7_g17_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g17_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0408024284890830)) u_s7_g17_p0 (.addr(word_addr[5:0]), .out(u_s7_g17_p0_y));
  lut6_bit_plane #(.INIT(64'h52e7a8084144c500)) u_s7_g17_p1 (.addr(word_addr[5:0]), .out(u_s7_g17_p1_y));
`endif
  wire u_s7_g18_p0_y, u_s7_g18_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6100000880601403)) u_s7_g18_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g18_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1211320250020088)) u_s7_g18_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g18_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6100000880601403)) u_s7_g18_p0 (.addr(word_addr[5:0]), .out(u_s7_g18_p0_y));
  lut6_bit_plane #(.INIT(64'h1211320250020088)) u_s7_g18_p1 (.addr(word_addr[5:0]), .out(u_s7_g18_p1_y));
`endif
  wire u_s7_g19_p0_y, u_s7_g19_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h020802028a000810)) u_s7_g19_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g19_p0_y));
  (* keep *) LUT6 #(.INIT(64'h50a308084100c020)) u_s7_g19_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g19_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h020802028a000810)) u_s7_g19_p0 (.addr(word_addr[5:0]), .out(u_s7_g19_p0_y));
  lut6_bit_plane #(.INIT(64'h50a308084100c020)) u_s7_g19_p1 (.addr(word_addr[5:0]), .out(u_s7_g19_p1_y));
`endif
  wire u_s7_g20_p0_y, u_s7_g20_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0050500880800003)) u_s7_g20_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g20_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1181030060021880)) u_s7_g20_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g20_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0050500880800003)) u_s7_g20_p0 (.addr(word_addr[5:0]), .out(u_s7_g20_p0_y));
  lut6_bit_plane #(.INIT(64'h1181030060021880)) u_s7_g20_p1 (.addr(word_addr[5:0]), .out(u_s7_g20_p1_y));
`endif
  wire u_s7_g21_p0_y, u_s7_g21_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0242220000440800)) u_s7_g21_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g21_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5404080800030420)) u_s7_g21_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g21_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0242220000440800)) u_s7_g21_p0 (.addr(word_addr[5:0]), .out(u_s7_g21_p0_y));
  lut6_bit_plane #(.INIT(64'h5404080800030420)) u_s7_g21_p1 (.addr(word_addr[5:0]), .out(u_s7_g21_p1_y));
`endif
  wire u_s7_g22_p0_y, u_s7_g22_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1080320060020008)) u_s7_g22_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g22_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6040000810001402)) u_s7_g22_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g22_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1080320060020008)) u_s7_g22_p0 (.addr(word_addr[5:0]), .out(u_s7_g22_p0_y));
  lut6_bit_plane #(.INIT(64'h6040000810001402)) u_s7_g22_p1 (.addr(word_addr[5:0]), .out(u_s7_g22_p1_y));
`endif
  wire u_s7_g23_p0_y, u_s7_g23_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4009000004018000)) u_s7_g23_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g23_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0200020009440000)) u_s7_g23_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g23_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4009000004018000)) u_s7_g23_p0 (.addr(word_addr[5:0]), .out(u_s7_g23_p0_y));
  lut6_bit_plane #(.INIT(64'h0200020009440000)) u_s7_g23_p1 (.addr(word_addr[5:0]), .out(u_s7_g23_p1_y));
`endif
  wire u_s7_g24_p0_y, u_s7_g24_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0090020830821402)) u_s7_g24_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g24_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1100100080200000)) u_s7_g24_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g24_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0090020830821402)) u_s7_g24_p0 (.addr(word_addr[5:0]), .out(u_s7_g24_p0_y));
  lut6_bit_plane #(.INIT(64'h1100100080200000)) u_s7_g24_p1 (.addr(word_addr[5:0]), .out(u_s7_g24_p1_y));
`endif
  wire u_s7_g25_p0_y, u_s7_g25_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5002220804044020)) u_s7_g25_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g25_p0_y));
  (* keep *) LUT6 #(.INIT(64'h06cc000200408000)) u_s7_g25_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g25_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5002220804044020)) u_s7_g25_p0 (.addr(word_addr[5:0]), .out(u_s7_g25_p0_y));
  lut6_bit_plane #(.INIT(64'h06cc000200408000)) u_s7_g25_p1 (.addr(word_addr[5:0]), .out(u_s7_g25_p1_y));
`endif
  wire u_s7_g26_p0_y, u_s7_g26_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00c0800030841400)) u_s7_g26_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g26_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1210101080020000)) u_s7_g26_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g26_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00c0800030841400)) u_s7_g26_p0 (.addr(word_addr[5:0]), .out(u_s7_g26_p0_y));
  lut6_bit_plane #(.INIT(64'h1210101080020000)) u_s7_g26_p1 (.addr(word_addr[5:0]), .out(u_s7_g26_p1_y));
`endif
  wire u_s7_g27_p0_y, u_s7_g27_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5487020808010020)) u_s7_g27_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g27_p0_y));
  (* keep *) LUT6 #(.INIT(64'h02408000c0408100)) u_s7_g27_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g27_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5487020808010020)) u_s7_g27_p0 (.addr(word_addr[5:0]), .out(u_s7_g27_p0_y));
  lut6_bit_plane #(.INIT(64'h02408000c0408100)) u_s7_g27_p1 (.addr(word_addr[5:0]), .out(u_s7_g27_p1_y));
`endif
  wire u_s7_g28_p0_y, u_s7_g28_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0060c00a50290002)) u_s7_g28_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g28_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0180150000820800)) u_s7_g28_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g28_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0060c00a50290002)) u_s7_g28_p0 (.addr(word_addr[5:0]), .out(u_s7_g28_p0_y));
  lut6_bit_plane #(.INIT(64'h0180150000820800)) u_s7_g28_p1 (.addr(word_addr[5:0]), .out(u_s7_g28_p1_y));
`endif
  wire u_s7_g29_p0_y, u_s7_g29_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h008200004105c801)) u_s7_g29_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g29_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0404020800020530)) u_s7_g29_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g29_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h008200004105c801)) u_s7_g29_p0 (.addr(word_addr[5:0]), .out(u_s7_g29_p0_y));
  lut6_bit_plane #(.INIT(64'h0404020800020530)) u_s7_g29_p1 (.addr(word_addr[5:0]), .out(u_s7_g29_p1_y));
`endif
  wire u_s7_g30_p0_y, u_s7_g30_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0080800030801400)) u_s7_g30_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g30_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1110100080000000)) u_s7_g30_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g30_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0080800030801400)) u_s7_g30_p0 (.addr(word_addr[5:0]), .out(u_s7_g30_p0_y));
  lut6_bit_plane #(.INIT(64'h1110100080000000)) u_s7_g30_p1 (.addr(word_addr[5:0]), .out(u_s7_g30_p1_y));
`endif
  wire u_s7_g31_p0_y, u_s7_g31_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5487020800010020)) u_s7_g31_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g31_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0240800000408100)) u_s7_g31_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g31_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5487020800010020)) u_s7_g31_p0 (.addr(word_addr[5:0]), .out(u_s7_g31_p0_y));
  lut6_bit_plane #(.INIT(64'h0240800000408100)) u_s7_g31_p1 (.addr(word_addr[5:0]), .out(u_s7_g31_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      5'd0: begin lane_b0[7] = u_s7_g0_p0_y; lane_b1[7] = u_s7_g0_p1_y; end
      5'd1: begin lane_b0[7] = u_s7_g1_p0_y; lane_b1[7] = u_s7_g1_p1_y; end
      5'd2: begin lane_b0[7] = u_s7_g2_p0_y; lane_b1[7] = u_s7_g2_p1_y; end
      5'd3: begin lane_b0[7] = u_s7_g3_p0_y; lane_b1[7] = u_s7_g3_p1_y; end
      5'd4: begin lane_b0[7] = u_s7_g4_p0_y; lane_b1[7] = u_s7_g4_p1_y; end
      5'd5: begin lane_b0[7] = u_s7_g5_p0_y; lane_b1[7] = u_s7_g5_p1_y; end
      5'd6: begin lane_b0[7] = u_s7_g6_p0_y; lane_b1[7] = u_s7_g6_p1_y; end
      5'd7: begin lane_b0[7] = u_s7_g7_p0_y; lane_b1[7] = u_s7_g7_p1_y; end
      5'd8: begin lane_b0[7] = u_s7_g8_p0_y; lane_b1[7] = u_s7_g8_p1_y; end
      5'd9: begin lane_b0[7] = u_s7_g9_p0_y; lane_b1[7] = u_s7_g9_p1_y; end
      5'd10: begin lane_b0[7] = u_s7_g10_p0_y; lane_b1[7] = u_s7_g10_p1_y; end
      5'd11: begin lane_b0[7] = u_s7_g11_p0_y; lane_b1[7] = u_s7_g11_p1_y; end
      5'd12: begin lane_b0[7] = u_s7_g12_p0_y; lane_b1[7] = u_s7_g12_p1_y; end
      5'd13: begin lane_b0[7] = u_s7_g13_p0_y; lane_b1[7] = u_s7_g13_p1_y; end
      5'd14: begin lane_b0[7] = u_s7_g14_p0_y; lane_b1[7] = u_s7_g14_p1_y; end
      5'd15: begin lane_b0[7] = u_s7_g15_p0_y; lane_b1[7] = u_s7_g15_p1_y; end
      5'd16: begin lane_b0[7] = u_s7_g16_p0_y; lane_b1[7] = u_s7_g16_p1_y; end
      5'd17: begin lane_b0[7] = u_s7_g17_p0_y; lane_b1[7] = u_s7_g17_p1_y; end
      5'd18: begin lane_b0[7] = u_s7_g18_p0_y; lane_b1[7] = u_s7_g18_p1_y; end
      5'd19: begin lane_b0[7] = u_s7_g19_p0_y; lane_b1[7] = u_s7_g19_p1_y; end
      5'd20: begin lane_b0[7] = u_s7_g20_p0_y; lane_b1[7] = u_s7_g20_p1_y; end
      5'd21: begin lane_b0[7] = u_s7_g21_p0_y; lane_b1[7] = u_s7_g21_p1_y; end
      5'd22: begin lane_b0[7] = u_s7_g22_p0_y; lane_b1[7] = u_s7_g22_p1_y; end
      5'd23: begin lane_b0[7] = u_s7_g23_p0_y; lane_b1[7] = u_s7_g23_p1_y; end
      5'd24: begin lane_b0[7] = u_s7_g24_p0_y; lane_b1[7] = u_s7_g24_p1_y; end
      5'd25: begin lane_b0[7] = u_s7_g25_p0_y; lane_b1[7] = u_s7_g25_p1_y; end
      5'd26: begin lane_b0[7] = u_s7_g26_p0_y; lane_b1[7] = u_s7_g26_p1_y; end
      5'd27: begin lane_b0[7] = u_s7_g27_p0_y; lane_b1[7] = u_s7_g27_p1_y; end
      5'd28: begin lane_b0[7] = u_s7_g28_p0_y; lane_b1[7] = u_s7_g28_p1_y; end
      5'd29: begin lane_b0[7] = u_s7_g29_p0_y; lane_b1[7] = u_s7_g29_p1_y; end
      5'd30: begin lane_b0[7] = u_s7_g30_p0_y; lane_b1[7] = u_s7_g30_p1_y; end
      5'd31: begin lane_b0[7] = u_s7_g31_p0_y; lane_b1[7] = u_s7_g31_p1_y; end
      default: begin lane_b0[7] = 1'b0; lane_b1[7] = 1'b0; end
    endcase
  end
  integer k;
  always_ff @(posedge clk) begin
    for (k = 0; k < P; k = k + 1)
      trit_pack[2*k +: 2] <= {lane_b1[k], lane_b0[k]};
  end
endmodule
`default_nettype wire
