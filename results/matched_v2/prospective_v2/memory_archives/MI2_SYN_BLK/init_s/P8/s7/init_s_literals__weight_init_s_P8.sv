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
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g0_p0 (.addr(word_addr[5:0]), .out(u_s0_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g0_p1 (.addr(word_addr[5:0]), .out(u_s0_g0_p1_y));
`endif
  wire u_s0_g1_p0_y, u_s0_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g1_p0 (.addr(word_addr[5:0]), .out(u_s0_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g1_p1 (.addr(word_addr[5:0]), .out(u_s0_g1_p1_y));
`endif
  wire u_s0_g2_p0_y, u_s0_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g2_p0 (.addr(word_addr[5:0]), .out(u_s0_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g2_p1 (.addr(word_addr[5:0]), .out(u_s0_g2_p1_y));
`endif
  wire u_s0_g3_p0_y, u_s0_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g3_p0 (.addr(word_addr[5:0]), .out(u_s0_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g3_p1 (.addr(word_addr[5:0]), .out(u_s0_g3_p1_y));
`endif
  wire u_s0_g4_p0_y, u_s0_g4_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g4_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g4_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g4_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g4_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g4_p0 (.addr(word_addr[5:0]), .out(u_s0_g4_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g4_p1 (.addr(word_addr[5:0]), .out(u_s0_g4_p1_y));
`endif
  wire u_s0_g5_p0_y, u_s0_g5_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g5_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g5_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g5_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g5_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g5_p0 (.addr(word_addr[5:0]), .out(u_s0_g5_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g5_p1 (.addr(word_addr[5:0]), .out(u_s0_g5_p1_y));
`endif
  wire u_s0_g6_p0_y, u_s0_g6_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g6_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g6_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g6_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g6_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g6_p0 (.addr(word_addr[5:0]), .out(u_s0_g6_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g6_p1 (.addr(word_addr[5:0]), .out(u_s0_g6_p1_y));
`endif
  wire u_s0_g7_p0_y, u_s0_g7_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g7_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g7_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g7_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g7_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g7_p0 (.addr(word_addr[5:0]), .out(u_s0_g7_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g7_p1 (.addr(word_addr[5:0]), .out(u_s0_g7_p1_y));
`endif
  wire u_s0_g8_p0_y, u_s0_g8_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g8_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g8_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g8_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g8_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g8_p0 (.addr(word_addr[5:0]), .out(u_s0_g8_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g8_p1 (.addr(word_addr[5:0]), .out(u_s0_g8_p1_y));
`endif
  wire u_s0_g9_p0_y, u_s0_g9_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g9_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g9_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g9_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g9_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g9_p0 (.addr(word_addr[5:0]), .out(u_s0_g9_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g9_p1 (.addr(word_addr[5:0]), .out(u_s0_g9_p1_y));
`endif
  wire u_s0_g10_p0_y, u_s0_g10_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g10_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g10_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g10_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g10_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g10_p0 (.addr(word_addr[5:0]), .out(u_s0_g10_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g10_p1 (.addr(word_addr[5:0]), .out(u_s0_g10_p1_y));
`endif
  wire u_s0_g11_p0_y, u_s0_g11_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g11_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g11_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g11_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g11_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g11_p0 (.addr(word_addr[5:0]), .out(u_s0_g11_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g11_p1 (.addr(word_addr[5:0]), .out(u_s0_g11_p1_y));
`endif
  wire u_s0_g12_p0_y, u_s0_g12_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g12_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g12_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g12_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g12_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g12_p0 (.addr(word_addr[5:0]), .out(u_s0_g12_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g12_p1 (.addr(word_addr[5:0]), .out(u_s0_g12_p1_y));
`endif
  wire u_s0_g13_p0_y, u_s0_g13_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g13_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g13_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g13_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g13_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g13_p0 (.addr(word_addr[5:0]), .out(u_s0_g13_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g13_p1 (.addr(word_addr[5:0]), .out(u_s0_g13_p1_y));
`endif
  wire u_s0_g14_p0_y, u_s0_g14_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g14_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g14_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g14_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g14_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g14_p0 (.addr(word_addr[5:0]), .out(u_s0_g14_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g14_p1 (.addr(word_addr[5:0]), .out(u_s0_g14_p1_y));
`endif
  wire u_s0_g15_p0_y, u_s0_g15_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g15_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g15_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g15_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g15_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g15_p0 (.addr(word_addr[5:0]), .out(u_s0_g15_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g15_p1 (.addr(word_addr[5:0]), .out(u_s0_g15_p1_y));
`endif
  wire u_s0_g16_p0_y, u_s0_g16_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g16_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g16_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g16_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g16_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g16_p0 (.addr(word_addr[5:0]), .out(u_s0_g16_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g16_p1 (.addr(word_addr[5:0]), .out(u_s0_g16_p1_y));
`endif
  wire u_s0_g17_p0_y, u_s0_g17_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g17_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g17_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g17_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g17_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g17_p0 (.addr(word_addr[5:0]), .out(u_s0_g17_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g17_p1 (.addr(word_addr[5:0]), .out(u_s0_g17_p1_y));
`endif
  wire u_s0_g18_p0_y, u_s0_g18_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g18_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g18_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g18_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g18_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g18_p0 (.addr(word_addr[5:0]), .out(u_s0_g18_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g18_p1 (.addr(word_addr[5:0]), .out(u_s0_g18_p1_y));
`endif
  wire u_s0_g19_p0_y, u_s0_g19_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g19_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g19_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g19_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g19_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g19_p0 (.addr(word_addr[5:0]), .out(u_s0_g19_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g19_p1 (.addr(word_addr[5:0]), .out(u_s0_g19_p1_y));
`endif
  wire u_s0_g20_p0_y, u_s0_g20_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g20_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g20_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g20_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g20_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g20_p0 (.addr(word_addr[5:0]), .out(u_s0_g20_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g20_p1 (.addr(word_addr[5:0]), .out(u_s0_g20_p1_y));
`endif
  wire u_s0_g21_p0_y, u_s0_g21_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g21_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g21_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g21_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g21_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g21_p0 (.addr(word_addr[5:0]), .out(u_s0_g21_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g21_p1 (.addr(word_addr[5:0]), .out(u_s0_g21_p1_y));
`endif
  wire u_s0_g22_p0_y, u_s0_g22_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g22_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g22_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g22_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g22_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g22_p0 (.addr(word_addr[5:0]), .out(u_s0_g22_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g22_p1 (.addr(word_addr[5:0]), .out(u_s0_g22_p1_y));
`endif
  wire u_s0_g23_p0_y, u_s0_g23_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g23_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g23_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g23_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g23_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g23_p0 (.addr(word_addr[5:0]), .out(u_s0_g23_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g23_p1 (.addr(word_addr[5:0]), .out(u_s0_g23_p1_y));
`endif
  wire u_s0_g24_p0_y, u_s0_g24_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g24_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g24_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g24_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g24_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g24_p0 (.addr(word_addr[5:0]), .out(u_s0_g24_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g24_p1 (.addr(word_addr[5:0]), .out(u_s0_g24_p1_y));
`endif
  wire u_s0_g25_p0_y, u_s0_g25_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g25_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g25_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g25_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g25_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g25_p0 (.addr(word_addr[5:0]), .out(u_s0_g25_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g25_p1 (.addr(word_addr[5:0]), .out(u_s0_g25_p1_y));
`endif
  wire u_s0_g26_p0_y, u_s0_g26_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g26_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g26_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g26_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g26_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g26_p0 (.addr(word_addr[5:0]), .out(u_s0_g26_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g26_p1 (.addr(word_addr[5:0]), .out(u_s0_g26_p1_y));
`endif
  wire u_s0_g27_p0_y, u_s0_g27_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g27_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g27_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g27_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g27_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g27_p0 (.addr(word_addr[5:0]), .out(u_s0_g27_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g27_p1 (.addr(word_addr[5:0]), .out(u_s0_g27_p1_y));
`endif
  wire u_s0_g28_p0_y, u_s0_g28_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g28_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g28_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g28_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g28_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g28_p0 (.addr(word_addr[5:0]), .out(u_s0_g28_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g28_p1 (.addr(word_addr[5:0]), .out(u_s0_g28_p1_y));
`endif
  wire u_s0_g29_p0_y, u_s0_g29_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g29_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g29_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g29_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g29_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g29_p0 (.addr(word_addr[5:0]), .out(u_s0_g29_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g29_p1 (.addr(word_addr[5:0]), .out(u_s0_g29_p1_y));
`endif
  wire u_s0_g30_p0_y, u_s0_g30_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g30_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g30_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g30_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g30_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g30_p0 (.addr(word_addr[5:0]), .out(u_s0_g30_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g30_p1 (.addr(word_addr[5:0]), .out(u_s0_g30_p1_y));
`endif
  wire u_s0_g31_p0_y, u_s0_g31_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s0_g31_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g31_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s0_g31_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g31_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s0_g31_p0 (.addr(word_addr[5:0]), .out(u_s0_g31_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s0_g31_p1 (.addr(word_addr[5:0]), .out(u_s0_g31_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g0_p0 (.addr(word_addr[5:0]), .out(u_s1_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g0_p1 (.addr(word_addr[5:0]), .out(u_s1_g0_p1_y));
`endif
  wire u_s1_g1_p0_y, u_s1_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g1_p0 (.addr(word_addr[5:0]), .out(u_s1_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g1_p1 (.addr(word_addr[5:0]), .out(u_s1_g1_p1_y));
`endif
  wire u_s1_g2_p0_y, u_s1_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g2_p0 (.addr(word_addr[5:0]), .out(u_s1_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g2_p1 (.addr(word_addr[5:0]), .out(u_s1_g2_p1_y));
`endif
  wire u_s1_g3_p0_y, u_s1_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g3_p0 (.addr(word_addr[5:0]), .out(u_s1_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g3_p1 (.addr(word_addr[5:0]), .out(u_s1_g3_p1_y));
`endif
  wire u_s1_g4_p0_y, u_s1_g4_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g4_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g4_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g4_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g4_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g4_p0 (.addr(word_addr[5:0]), .out(u_s1_g4_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g4_p1 (.addr(word_addr[5:0]), .out(u_s1_g4_p1_y));
`endif
  wire u_s1_g5_p0_y, u_s1_g5_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g5_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g5_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g5_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g5_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g5_p0 (.addr(word_addr[5:0]), .out(u_s1_g5_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g5_p1 (.addr(word_addr[5:0]), .out(u_s1_g5_p1_y));
`endif
  wire u_s1_g6_p0_y, u_s1_g6_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g6_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g6_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g6_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g6_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g6_p0 (.addr(word_addr[5:0]), .out(u_s1_g6_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g6_p1 (.addr(word_addr[5:0]), .out(u_s1_g6_p1_y));
`endif
  wire u_s1_g7_p0_y, u_s1_g7_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g7_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g7_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g7_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g7_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g7_p0 (.addr(word_addr[5:0]), .out(u_s1_g7_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g7_p1 (.addr(word_addr[5:0]), .out(u_s1_g7_p1_y));
`endif
  wire u_s1_g8_p0_y, u_s1_g8_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g8_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g8_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g8_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g8_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g8_p0 (.addr(word_addr[5:0]), .out(u_s1_g8_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g8_p1 (.addr(word_addr[5:0]), .out(u_s1_g8_p1_y));
`endif
  wire u_s1_g9_p0_y, u_s1_g9_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g9_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g9_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g9_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g9_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g9_p0 (.addr(word_addr[5:0]), .out(u_s1_g9_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g9_p1 (.addr(word_addr[5:0]), .out(u_s1_g9_p1_y));
`endif
  wire u_s1_g10_p0_y, u_s1_g10_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g10_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g10_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g10_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g10_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g10_p0 (.addr(word_addr[5:0]), .out(u_s1_g10_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g10_p1 (.addr(word_addr[5:0]), .out(u_s1_g10_p1_y));
`endif
  wire u_s1_g11_p0_y, u_s1_g11_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g11_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g11_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g11_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g11_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g11_p0 (.addr(word_addr[5:0]), .out(u_s1_g11_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g11_p1 (.addr(word_addr[5:0]), .out(u_s1_g11_p1_y));
`endif
  wire u_s1_g12_p0_y, u_s1_g12_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g12_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g12_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g12_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g12_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g12_p0 (.addr(word_addr[5:0]), .out(u_s1_g12_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g12_p1 (.addr(word_addr[5:0]), .out(u_s1_g12_p1_y));
`endif
  wire u_s1_g13_p0_y, u_s1_g13_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g13_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g13_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g13_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g13_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g13_p0 (.addr(word_addr[5:0]), .out(u_s1_g13_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g13_p1 (.addr(word_addr[5:0]), .out(u_s1_g13_p1_y));
`endif
  wire u_s1_g14_p0_y, u_s1_g14_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g14_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g14_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g14_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g14_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g14_p0 (.addr(word_addr[5:0]), .out(u_s1_g14_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g14_p1 (.addr(word_addr[5:0]), .out(u_s1_g14_p1_y));
`endif
  wire u_s1_g15_p0_y, u_s1_g15_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g15_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g15_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g15_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g15_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g15_p0 (.addr(word_addr[5:0]), .out(u_s1_g15_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g15_p1 (.addr(word_addr[5:0]), .out(u_s1_g15_p1_y));
`endif
  wire u_s1_g16_p0_y, u_s1_g16_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g16_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g16_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g16_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g16_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g16_p0 (.addr(word_addr[5:0]), .out(u_s1_g16_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g16_p1 (.addr(word_addr[5:0]), .out(u_s1_g16_p1_y));
`endif
  wire u_s1_g17_p0_y, u_s1_g17_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g17_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g17_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g17_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g17_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g17_p0 (.addr(word_addr[5:0]), .out(u_s1_g17_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g17_p1 (.addr(word_addr[5:0]), .out(u_s1_g17_p1_y));
`endif
  wire u_s1_g18_p0_y, u_s1_g18_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g18_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g18_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g18_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g18_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g18_p0 (.addr(word_addr[5:0]), .out(u_s1_g18_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g18_p1 (.addr(word_addr[5:0]), .out(u_s1_g18_p1_y));
`endif
  wire u_s1_g19_p0_y, u_s1_g19_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g19_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g19_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g19_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g19_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g19_p0 (.addr(word_addr[5:0]), .out(u_s1_g19_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g19_p1 (.addr(word_addr[5:0]), .out(u_s1_g19_p1_y));
`endif
  wire u_s1_g20_p0_y, u_s1_g20_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g20_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g20_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g20_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g20_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g20_p0 (.addr(word_addr[5:0]), .out(u_s1_g20_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g20_p1 (.addr(word_addr[5:0]), .out(u_s1_g20_p1_y));
`endif
  wire u_s1_g21_p0_y, u_s1_g21_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g21_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g21_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g21_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g21_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g21_p0 (.addr(word_addr[5:0]), .out(u_s1_g21_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g21_p1 (.addr(word_addr[5:0]), .out(u_s1_g21_p1_y));
`endif
  wire u_s1_g22_p0_y, u_s1_g22_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g22_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g22_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g22_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g22_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g22_p0 (.addr(word_addr[5:0]), .out(u_s1_g22_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g22_p1 (.addr(word_addr[5:0]), .out(u_s1_g22_p1_y));
`endif
  wire u_s1_g23_p0_y, u_s1_g23_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g23_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g23_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g23_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g23_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g23_p0 (.addr(word_addr[5:0]), .out(u_s1_g23_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g23_p1 (.addr(word_addr[5:0]), .out(u_s1_g23_p1_y));
`endif
  wire u_s1_g24_p0_y, u_s1_g24_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g24_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g24_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g24_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g24_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g24_p0 (.addr(word_addr[5:0]), .out(u_s1_g24_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g24_p1 (.addr(word_addr[5:0]), .out(u_s1_g24_p1_y));
`endif
  wire u_s1_g25_p0_y, u_s1_g25_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g25_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g25_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g25_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g25_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g25_p0 (.addr(word_addr[5:0]), .out(u_s1_g25_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g25_p1 (.addr(word_addr[5:0]), .out(u_s1_g25_p1_y));
`endif
  wire u_s1_g26_p0_y, u_s1_g26_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g26_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g26_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g26_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g26_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g26_p0 (.addr(word_addr[5:0]), .out(u_s1_g26_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g26_p1 (.addr(word_addr[5:0]), .out(u_s1_g26_p1_y));
`endif
  wire u_s1_g27_p0_y, u_s1_g27_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g27_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g27_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g27_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g27_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g27_p0 (.addr(word_addr[5:0]), .out(u_s1_g27_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g27_p1 (.addr(word_addr[5:0]), .out(u_s1_g27_p1_y));
`endif
  wire u_s1_g28_p0_y, u_s1_g28_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g28_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g28_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g28_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g28_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g28_p0 (.addr(word_addr[5:0]), .out(u_s1_g28_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g28_p1 (.addr(word_addr[5:0]), .out(u_s1_g28_p1_y));
`endif
  wire u_s1_g29_p0_y, u_s1_g29_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g29_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g29_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g29_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g29_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g29_p0 (.addr(word_addr[5:0]), .out(u_s1_g29_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g29_p1 (.addr(word_addr[5:0]), .out(u_s1_g29_p1_y));
`endif
  wire u_s1_g30_p0_y, u_s1_g30_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g30_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g30_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g30_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g30_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g30_p0 (.addr(word_addr[5:0]), .out(u_s1_g30_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g30_p1 (.addr(word_addr[5:0]), .out(u_s1_g30_p1_y));
`endif
  wire u_s1_g31_p0_y, u_s1_g31_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g31_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g31_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s1_g31_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g31_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s1_g31_p0 (.addr(word_addr[5:0]), .out(u_s1_g31_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s1_g31_p1 (.addr(word_addr[5:0]), .out(u_s1_g31_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g0_p0 (.addr(word_addr[5:0]), .out(u_s2_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g0_p1 (.addr(word_addr[5:0]), .out(u_s2_g0_p1_y));
`endif
  wire u_s2_g1_p0_y, u_s2_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g1_p0 (.addr(word_addr[5:0]), .out(u_s2_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g1_p1 (.addr(word_addr[5:0]), .out(u_s2_g1_p1_y));
`endif
  wire u_s2_g2_p0_y, u_s2_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g2_p0 (.addr(word_addr[5:0]), .out(u_s2_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g2_p1 (.addr(word_addr[5:0]), .out(u_s2_g2_p1_y));
`endif
  wire u_s2_g3_p0_y, u_s2_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g3_p0 (.addr(word_addr[5:0]), .out(u_s2_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g3_p1 (.addr(word_addr[5:0]), .out(u_s2_g3_p1_y));
`endif
  wire u_s2_g4_p0_y, u_s2_g4_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g4_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g4_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g4_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g4_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g4_p0 (.addr(word_addr[5:0]), .out(u_s2_g4_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g4_p1 (.addr(word_addr[5:0]), .out(u_s2_g4_p1_y));
`endif
  wire u_s2_g5_p0_y, u_s2_g5_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g5_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g5_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g5_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g5_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g5_p0 (.addr(word_addr[5:0]), .out(u_s2_g5_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g5_p1 (.addr(word_addr[5:0]), .out(u_s2_g5_p1_y));
`endif
  wire u_s2_g6_p0_y, u_s2_g6_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g6_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g6_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g6_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g6_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g6_p0 (.addr(word_addr[5:0]), .out(u_s2_g6_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g6_p1 (.addr(word_addr[5:0]), .out(u_s2_g6_p1_y));
`endif
  wire u_s2_g7_p0_y, u_s2_g7_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g7_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g7_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g7_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g7_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g7_p0 (.addr(word_addr[5:0]), .out(u_s2_g7_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g7_p1 (.addr(word_addr[5:0]), .out(u_s2_g7_p1_y));
`endif
  wire u_s2_g8_p0_y, u_s2_g8_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g8_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g8_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g8_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g8_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g8_p0 (.addr(word_addr[5:0]), .out(u_s2_g8_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g8_p1 (.addr(word_addr[5:0]), .out(u_s2_g8_p1_y));
`endif
  wire u_s2_g9_p0_y, u_s2_g9_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g9_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g9_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g9_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g9_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g9_p0 (.addr(word_addr[5:0]), .out(u_s2_g9_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g9_p1 (.addr(word_addr[5:0]), .out(u_s2_g9_p1_y));
`endif
  wire u_s2_g10_p0_y, u_s2_g10_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g10_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g10_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g10_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g10_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g10_p0 (.addr(word_addr[5:0]), .out(u_s2_g10_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g10_p1 (.addr(word_addr[5:0]), .out(u_s2_g10_p1_y));
`endif
  wire u_s2_g11_p0_y, u_s2_g11_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g11_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g11_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g11_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g11_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g11_p0 (.addr(word_addr[5:0]), .out(u_s2_g11_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g11_p1 (.addr(word_addr[5:0]), .out(u_s2_g11_p1_y));
`endif
  wire u_s2_g12_p0_y, u_s2_g12_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g12_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g12_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g12_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g12_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g12_p0 (.addr(word_addr[5:0]), .out(u_s2_g12_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g12_p1 (.addr(word_addr[5:0]), .out(u_s2_g12_p1_y));
`endif
  wire u_s2_g13_p0_y, u_s2_g13_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g13_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g13_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g13_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g13_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g13_p0 (.addr(word_addr[5:0]), .out(u_s2_g13_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g13_p1 (.addr(word_addr[5:0]), .out(u_s2_g13_p1_y));
`endif
  wire u_s2_g14_p0_y, u_s2_g14_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g14_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g14_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g14_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g14_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g14_p0 (.addr(word_addr[5:0]), .out(u_s2_g14_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g14_p1 (.addr(word_addr[5:0]), .out(u_s2_g14_p1_y));
`endif
  wire u_s2_g15_p0_y, u_s2_g15_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g15_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g15_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g15_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g15_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g15_p0 (.addr(word_addr[5:0]), .out(u_s2_g15_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g15_p1 (.addr(word_addr[5:0]), .out(u_s2_g15_p1_y));
`endif
  wire u_s2_g16_p0_y, u_s2_g16_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g16_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g16_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g16_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g16_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g16_p0 (.addr(word_addr[5:0]), .out(u_s2_g16_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g16_p1 (.addr(word_addr[5:0]), .out(u_s2_g16_p1_y));
`endif
  wire u_s2_g17_p0_y, u_s2_g17_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g17_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g17_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g17_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g17_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g17_p0 (.addr(word_addr[5:0]), .out(u_s2_g17_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g17_p1 (.addr(word_addr[5:0]), .out(u_s2_g17_p1_y));
`endif
  wire u_s2_g18_p0_y, u_s2_g18_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g18_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g18_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g18_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g18_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g18_p0 (.addr(word_addr[5:0]), .out(u_s2_g18_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g18_p1 (.addr(word_addr[5:0]), .out(u_s2_g18_p1_y));
`endif
  wire u_s2_g19_p0_y, u_s2_g19_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g19_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g19_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g19_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g19_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g19_p0 (.addr(word_addr[5:0]), .out(u_s2_g19_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g19_p1 (.addr(word_addr[5:0]), .out(u_s2_g19_p1_y));
`endif
  wire u_s2_g20_p0_y, u_s2_g20_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g20_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g20_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g20_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g20_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g20_p0 (.addr(word_addr[5:0]), .out(u_s2_g20_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g20_p1 (.addr(word_addr[5:0]), .out(u_s2_g20_p1_y));
`endif
  wire u_s2_g21_p0_y, u_s2_g21_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g21_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g21_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g21_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g21_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g21_p0 (.addr(word_addr[5:0]), .out(u_s2_g21_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g21_p1 (.addr(word_addr[5:0]), .out(u_s2_g21_p1_y));
`endif
  wire u_s2_g22_p0_y, u_s2_g22_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g22_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g22_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g22_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g22_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g22_p0 (.addr(word_addr[5:0]), .out(u_s2_g22_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g22_p1 (.addr(word_addr[5:0]), .out(u_s2_g22_p1_y));
`endif
  wire u_s2_g23_p0_y, u_s2_g23_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g23_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g23_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g23_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g23_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g23_p0 (.addr(word_addr[5:0]), .out(u_s2_g23_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g23_p1 (.addr(word_addr[5:0]), .out(u_s2_g23_p1_y));
`endif
  wire u_s2_g24_p0_y, u_s2_g24_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g24_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g24_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g24_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g24_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g24_p0 (.addr(word_addr[5:0]), .out(u_s2_g24_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g24_p1 (.addr(word_addr[5:0]), .out(u_s2_g24_p1_y));
`endif
  wire u_s2_g25_p0_y, u_s2_g25_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g25_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g25_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g25_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g25_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g25_p0 (.addr(word_addr[5:0]), .out(u_s2_g25_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g25_p1 (.addr(word_addr[5:0]), .out(u_s2_g25_p1_y));
`endif
  wire u_s2_g26_p0_y, u_s2_g26_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g26_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g26_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g26_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g26_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g26_p0 (.addr(word_addr[5:0]), .out(u_s2_g26_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g26_p1 (.addr(word_addr[5:0]), .out(u_s2_g26_p1_y));
`endif
  wire u_s2_g27_p0_y, u_s2_g27_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g27_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g27_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g27_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g27_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g27_p0 (.addr(word_addr[5:0]), .out(u_s2_g27_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g27_p1 (.addr(word_addr[5:0]), .out(u_s2_g27_p1_y));
`endif
  wire u_s2_g28_p0_y, u_s2_g28_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g28_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g28_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g28_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g28_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g28_p0 (.addr(word_addr[5:0]), .out(u_s2_g28_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g28_p1 (.addr(word_addr[5:0]), .out(u_s2_g28_p1_y));
`endif
  wire u_s2_g29_p0_y, u_s2_g29_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g29_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g29_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g29_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g29_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g29_p0 (.addr(word_addr[5:0]), .out(u_s2_g29_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g29_p1 (.addr(word_addr[5:0]), .out(u_s2_g29_p1_y));
`endif
  wire u_s2_g30_p0_y, u_s2_g30_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g30_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g30_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g30_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g30_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g30_p0 (.addr(word_addr[5:0]), .out(u_s2_g30_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g30_p1 (.addr(word_addr[5:0]), .out(u_s2_g30_p1_y));
`endif
  wire u_s2_g31_p0_y, u_s2_g31_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s2_g31_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g31_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s2_g31_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g31_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s2_g31_p0 (.addr(word_addr[5:0]), .out(u_s2_g31_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s2_g31_p1 (.addr(word_addr[5:0]), .out(u_s2_g31_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g0_p0 (.addr(word_addr[5:0]), .out(u_s3_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g0_p1 (.addr(word_addr[5:0]), .out(u_s3_g0_p1_y));
`endif
  wire u_s3_g1_p0_y, u_s3_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g1_p0 (.addr(word_addr[5:0]), .out(u_s3_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g1_p1 (.addr(word_addr[5:0]), .out(u_s3_g1_p1_y));
`endif
  wire u_s3_g2_p0_y, u_s3_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g2_p0 (.addr(word_addr[5:0]), .out(u_s3_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g2_p1 (.addr(word_addr[5:0]), .out(u_s3_g2_p1_y));
`endif
  wire u_s3_g3_p0_y, u_s3_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g3_p0 (.addr(word_addr[5:0]), .out(u_s3_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g3_p1 (.addr(word_addr[5:0]), .out(u_s3_g3_p1_y));
`endif
  wire u_s3_g4_p0_y, u_s3_g4_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g4_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g4_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g4_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g4_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g4_p0 (.addr(word_addr[5:0]), .out(u_s3_g4_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g4_p1 (.addr(word_addr[5:0]), .out(u_s3_g4_p1_y));
`endif
  wire u_s3_g5_p0_y, u_s3_g5_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g5_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g5_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g5_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g5_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g5_p0 (.addr(word_addr[5:0]), .out(u_s3_g5_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g5_p1 (.addr(word_addr[5:0]), .out(u_s3_g5_p1_y));
`endif
  wire u_s3_g6_p0_y, u_s3_g6_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g6_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g6_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g6_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g6_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g6_p0 (.addr(word_addr[5:0]), .out(u_s3_g6_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g6_p1 (.addr(word_addr[5:0]), .out(u_s3_g6_p1_y));
`endif
  wire u_s3_g7_p0_y, u_s3_g7_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g7_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g7_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g7_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g7_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g7_p0 (.addr(word_addr[5:0]), .out(u_s3_g7_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g7_p1 (.addr(word_addr[5:0]), .out(u_s3_g7_p1_y));
`endif
  wire u_s3_g8_p0_y, u_s3_g8_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g8_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g8_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g8_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g8_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g8_p0 (.addr(word_addr[5:0]), .out(u_s3_g8_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g8_p1 (.addr(word_addr[5:0]), .out(u_s3_g8_p1_y));
`endif
  wire u_s3_g9_p0_y, u_s3_g9_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g9_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g9_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g9_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g9_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g9_p0 (.addr(word_addr[5:0]), .out(u_s3_g9_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g9_p1 (.addr(word_addr[5:0]), .out(u_s3_g9_p1_y));
`endif
  wire u_s3_g10_p0_y, u_s3_g10_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g10_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g10_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g10_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g10_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g10_p0 (.addr(word_addr[5:0]), .out(u_s3_g10_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g10_p1 (.addr(word_addr[5:0]), .out(u_s3_g10_p1_y));
`endif
  wire u_s3_g11_p0_y, u_s3_g11_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g11_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g11_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g11_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g11_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g11_p0 (.addr(word_addr[5:0]), .out(u_s3_g11_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g11_p1 (.addr(word_addr[5:0]), .out(u_s3_g11_p1_y));
`endif
  wire u_s3_g12_p0_y, u_s3_g12_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g12_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g12_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g12_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g12_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g12_p0 (.addr(word_addr[5:0]), .out(u_s3_g12_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g12_p1 (.addr(word_addr[5:0]), .out(u_s3_g12_p1_y));
`endif
  wire u_s3_g13_p0_y, u_s3_g13_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g13_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g13_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g13_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g13_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g13_p0 (.addr(word_addr[5:0]), .out(u_s3_g13_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g13_p1 (.addr(word_addr[5:0]), .out(u_s3_g13_p1_y));
`endif
  wire u_s3_g14_p0_y, u_s3_g14_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g14_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g14_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g14_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g14_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g14_p0 (.addr(word_addr[5:0]), .out(u_s3_g14_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g14_p1 (.addr(word_addr[5:0]), .out(u_s3_g14_p1_y));
`endif
  wire u_s3_g15_p0_y, u_s3_g15_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g15_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g15_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g15_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g15_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g15_p0 (.addr(word_addr[5:0]), .out(u_s3_g15_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g15_p1 (.addr(word_addr[5:0]), .out(u_s3_g15_p1_y));
`endif
  wire u_s3_g16_p0_y, u_s3_g16_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g16_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g16_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g16_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g16_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g16_p0 (.addr(word_addr[5:0]), .out(u_s3_g16_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g16_p1 (.addr(word_addr[5:0]), .out(u_s3_g16_p1_y));
`endif
  wire u_s3_g17_p0_y, u_s3_g17_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g17_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g17_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g17_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g17_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g17_p0 (.addr(word_addr[5:0]), .out(u_s3_g17_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g17_p1 (.addr(word_addr[5:0]), .out(u_s3_g17_p1_y));
`endif
  wire u_s3_g18_p0_y, u_s3_g18_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g18_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g18_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g18_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g18_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g18_p0 (.addr(word_addr[5:0]), .out(u_s3_g18_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g18_p1 (.addr(word_addr[5:0]), .out(u_s3_g18_p1_y));
`endif
  wire u_s3_g19_p0_y, u_s3_g19_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g19_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g19_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g19_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g19_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g19_p0 (.addr(word_addr[5:0]), .out(u_s3_g19_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g19_p1 (.addr(word_addr[5:0]), .out(u_s3_g19_p1_y));
`endif
  wire u_s3_g20_p0_y, u_s3_g20_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g20_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g20_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g20_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g20_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g20_p0 (.addr(word_addr[5:0]), .out(u_s3_g20_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g20_p1 (.addr(word_addr[5:0]), .out(u_s3_g20_p1_y));
`endif
  wire u_s3_g21_p0_y, u_s3_g21_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g21_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g21_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g21_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g21_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g21_p0 (.addr(word_addr[5:0]), .out(u_s3_g21_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g21_p1 (.addr(word_addr[5:0]), .out(u_s3_g21_p1_y));
`endif
  wire u_s3_g22_p0_y, u_s3_g22_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g22_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g22_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g22_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g22_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g22_p0 (.addr(word_addr[5:0]), .out(u_s3_g22_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g22_p1 (.addr(word_addr[5:0]), .out(u_s3_g22_p1_y));
`endif
  wire u_s3_g23_p0_y, u_s3_g23_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g23_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g23_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g23_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g23_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g23_p0 (.addr(word_addr[5:0]), .out(u_s3_g23_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g23_p1 (.addr(word_addr[5:0]), .out(u_s3_g23_p1_y));
`endif
  wire u_s3_g24_p0_y, u_s3_g24_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g24_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g24_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g24_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g24_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g24_p0 (.addr(word_addr[5:0]), .out(u_s3_g24_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g24_p1 (.addr(word_addr[5:0]), .out(u_s3_g24_p1_y));
`endif
  wire u_s3_g25_p0_y, u_s3_g25_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g25_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g25_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g25_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g25_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g25_p0 (.addr(word_addr[5:0]), .out(u_s3_g25_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g25_p1 (.addr(word_addr[5:0]), .out(u_s3_g25_p1_y));
`endif
  wire u_s3_g26_p0_y, u_s3_g26_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g26_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g26_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g26_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g26_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g26_p0 (.addr(word_addr[5:0]), .out(u_s3_g26_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g26_p1 (.addr(word_addr[5:0]), .out(u_s3_g26_p1_y));
`endif
  wire u_s3_g27_p0_y, u_s3_g27_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g27_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g27_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g27_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g27_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g27_p0 (.addr(word_addr[5:0]), .out(u_s3_g27_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g27_p1 (.addr(word_addr[5:0]), .out(u_s3_g27_p1_y));
`endif
  wire u_s3_g28_p0_y, u_s3_g28_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g28_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g28_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g28_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g28_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g28_p0 (.addr(word_addr[5:0]), .out(u_s3_g28_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g28_p1 (.addr(word_addr[5:0]), .out(u_s3_g28_p1_y));
`endif
  wire u_s3_g29_p0_y, u_s3_g29_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g29_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g29_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g29_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g29_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g29_p0 (.addr(word_addr[5:0]), .out(u_s3_g29_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g29_p1 (.addr(word_addr[5:0]), .out(u_s3_g29_p1_y));
`endif
  wire u_s3_g30_p0_y, u_s3_g30_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g30_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g30_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g30_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g30_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g30_p0 (.addr(word_addr[5:0]), .out(u_s3_g30_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g30_p1 (.addr(word_addr[5:0]), .out(u_s3_g30_p1_y));
`endif
  wire u_s3_g31_p0_y, u_s3_g31_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s3_g31_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g31_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s3_g31_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g31_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s3_g31_p0 (.addr(word_addr[5:0]), .out(u_s3_g31_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s3_g31_p1 (.addr(word_addr[5:0]), .out(u_s3_g31_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g0_p0 (.addr(word_addr[5:0]), .out(u_s4_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g0_p1 (.addr(word_addr[5:0]), .out(u_s4_g0_p1_y));
`endif
  wire u_s4_g1_p0_y, u_s4_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g1_p0 (.addr(word_addr[5:0]), .out(u_s4_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g1_p1 (.addr(word_addr[5:0]), .out(u_s4_g1_p1_y));
`endif
  wire u_s4_g2_p0_y, u_s4_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g2_p0 (.addr(word_addr[5:0]), .out(u_s4_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g2_p1 (.addr(word_addr[5:0]), .out(u_s4_g2_p1_y));
`endif
  wire u_s4_g3_p0_y, u_s4_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g3_p0 (.addr(word_addr[5:0]), .out(u_s4_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g3_p1 (.addr(word_addr[5:0]), .out(u_s4_g3_p1_y));
`endif
  wire u_s4_g4_p0_y, u_s4_g4_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g4_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g4_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g4_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g4_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g4_p0 (.addr(word_addr[5:0]), .out(u_s4_g4_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g4_p1 (.addr(word_addr[5:0]), .out(u_s4_g4_p1_y));
`endif
  wire u_s4_g5_p0_y, u_s4_g5_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g5_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g5_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g5_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g5_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g5_p0 (.addr(word_addr[5:0]), .out(u_s4_g5_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g5_p1 (.addr(word_addr[5:0]), .out(u_s4_g5_p1_y));
`endif
  wire u_s4_g6_p0_y, u_s4_g6_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g6_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g6_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g6_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g6_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g6_p0 (.addr(word_addr[5:0]), .out(u_s4_g6_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g6_p1 (.addr(word_addr[5:0]), .out(u_s4_g6_p1_y));
`endif
  wire u_s4_g7_p0_y, u_s4_g7_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g7_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g7_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g7_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g7_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g7_p0 (.addr(word_addr[5:0]), .out(u_s4_g7_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g7_p1 (.addr(word_addr[5:0]), .out(u_s4_g7_p1_y));
`endif
  wire u_s4_g8_p0_y, u_s4_g8_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g8_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g8_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g8_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g8_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g8_p0 (.addr(word_addr[5:0]), .out(u_s4_g8_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g8_p1 (.addr(word_addr[5:0]), .out(u_s4_g8_p1_y));
`endif
  wire u_s4_g9_p0_y, u_s4_g9_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g9_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g9_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g9_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g9_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g9_p0 (.addr(word_addr[5:0]), .out(u_s4_g9_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g9_p1 (.addr(word_addr[5:0]), .out(u_s4_g9_p1_y));
`endif
  wire u_s4_g10_p0_y, u_s4_g10_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g10_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g10_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g10_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g10_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g10_p0 (.addr(word_addr[5:0]), .out(u_s4_g10_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g10_p1 (.addr(word_addr[5:0]), .out(u_s4_g10_p1_y));
`endif
  wire u_s4_g11_p0_y, u_s4_g11_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g11_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g11_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g11_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g11_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g11_p0 (.addr(word_addr[5:0]), .out(u_s4_g11_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g11_p1 (.addr(word_addr[5:0]), .out(u_s4_g11_p1_y));
`endif
  wire u_s4_g12_p0_y, u_s4_g12_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g12_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g12_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g12_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g12_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g12_p0 (.addr(word_addr[5:0]), .out(u_s4_g12_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g12_p1 (.addr(word_addr[5:0]), .out(u_s4_g12_p1_y));
`endif
  wire u_s4_g13_p0_y, u_s4_g13_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g13_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g13_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g13_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g13_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g13_p0 (.addr(word_addr[5:0]), .out(u_s4_g13_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g13_p1 (.addr(word_addr[5:0]), .out(u_s4_g13_p1_y));
`endif
  wire u_s4_g14_p0_y, u_s4_g14_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g14_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g14_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g14_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g14_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g14_p0 (.addr(word_addr[5:0]), .out(u_s4_g14_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g14_p1 (.addr(word_addr[5:0]), .out(u_s4_g14_p1_y));
`endif
  wire u_s4_g15_p0_y, u_s4_g15_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g15_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g15_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g15_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g15_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g15_p0 (.addr(word_addr[5:0]), .out(u_s4_g15_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g15_p1 (.addr(word_addr[5:0]), .out(u_s4_g15_p1_y));
`endif
  wire u_s4_g16_p0_y, u_s4_g16_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g16_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g16_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g16_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g16_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g16_p0 (.addr(word_addr[5:0]), .out(u_s4_g16_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g16_p1 (.addr(word_addr[5:0]), .out(u_s4_g16_p1_y));
`endif
  wire u_s4_g17_p0_y, u_s4_g17_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g17_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g17_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g17_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g17_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g17_p0 (.addr(word_addr[5:0]), .out(u_s4_g17_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g17_p1 (.addr(word_addr[5:0]), .out(u_s4_g17_p1_y));
`endif
  wire u_s4_g18_p0_y, u_s4_g18_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g18_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g18_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g18_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g18_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g18_p0 (.addr(word_addr[5:0]), .out(u_s4_g18_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g18_p1 (.addr(word_addr[5:0]), .out(u_s4_g18_p1_y));
`endif
  wire u_s4_g19_p0_y, u_s4_g19_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g19_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g19_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g19_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g19_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g19_p0 (.addr(word_addr[5:0]), .out(u_s4_g19_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g19_p1 (.addr(word_addr[5:0]), .out(u_s4_g19_p1_y));
`endif
  wire u_s4_g20_p0_y, u_s4_g20_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g20_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g20_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g20_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g20_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g20_p0 (.addr(word_addr[5:0]), .out(u_s4_g20_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g20_p1 (.addr(word_addr[5:0]), .out(u_s4_g20_p1_y));
`endif
  wire u_s4_g21_p0_y, u_s4_g21_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g21_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g21_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g21_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g21_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g21_p0 (.addr(word_addr[5:0]), .out(u_s4_g21_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g21_p1 (.addr(word_addr[5:0]), .out(u_s4_g21_p1_y));
`endif
  wire u_s4_g22_p0_y, u_s4_g22_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g22_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g22_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g22_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g22_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g22_p0 (.addr(word_addr[5:0]), .out(u_s4_g22_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g22_p1 (.addr(word_addr[5:0]), .out(u_s4_g22_p1_y));
`endif
  wire u_s4_g23_p0_y, u_s4_g23_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g23_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g23_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g23_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g23_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g23_p0 (.addr(word_addr[5:0]), .out(u_s4_g23_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g23_p1 (.addr(word_addr[5:0]), .out(u_s4_g23_p1_y));
`endif
  wire u_s4_g24_p0_y, u_s4_g24_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g24_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g24_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g24_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g24_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g24_p0 (.addr(word_addr[5:0]), .out(u_s4_g24_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g24_p1 (.addr(word_addr[5:0]), .out(u_s4_g24_p1_y));
`endif
  wire u_s4_g25_p0_y, u_s4_g25_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g25_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g25_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g25_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g25_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g25_p0 (.addr(word_addr[5:0]), .out(u_s4_g25_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g25_p1 (.addr(word_addr[5:0]), .out(u_s4_g25_p1_y));
`endif
  wire u_s4_g26_p0_y, u_s4_g26_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g26_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g26_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g26_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g26_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g26_p0 (.addr(word_addr[5:0]), .out(u_s4_g26_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g26_p1 (.addr(word_addr[5:0]), .out(u_s4_g26_p1_y));
`endif
  wire u_s4_g27_p0_y, u_s4_g27_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g27_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g27_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g27_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g27_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g27_p0 (.addr(word_addr[5:0]), .out(u_s4_g27_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g27_p1 (.addr(word_addr[5:0]), .out(u_s4_g27_p1_y));
`endif
  wire u_s4_g28_p0_y, u_s4_g28_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g28_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g28_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g28_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g28_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g28_p0 (.addr(word_addr[5:0]), .out(u_s4_g28_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g28_p1 (.addr(word_addr[5:0]), .out(u_s4_g28_p1_y));
`endif
  wire u_s4_g29_p0_y, u_s4_g29_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g29_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g29_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g29_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g29_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g29_p0 (.addr(word_addr[5:0]), .out(u_s4_g29_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g29_p1 (.addr(word_addr[5:0]), .out(u_s4_g29_p1_y));
`endif
  wire u_s4_g30_p0_y, u_s4_g30_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g30_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g30_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g30_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g30_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g30_p0 (.addr(word_addr[5:0]), .out(u_s4_g30_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g30_p1 (.addr(word_addr[5:0]), .out(u_s4_g30_p1_y));
`endif
  wire u_s4_g31_p0_y, u_s4_g31_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g31_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g31_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s4_g31_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g31_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g31_p0 (.addr(word_addr[5:0]), .out(u_s4_g31_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s4_g31_p1 (.addr(word_addr[5:0]), .out(u_s4_g31_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g0_p0 (.addr(word_addr[5:0]), .out(u_s5_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g0_p1 (.addr(word_addr[5:0]), .out(u_s5_g0_p1_y));
`endif
  wire u_s5_g1_p0_y, u_s5_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g1_p0 (.addr(word_addr[5:0]), .out(u_s5_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g1_p1 (.addr(word_addr[5:0]), .out(u_s5_g1_p1_y));
`endif
  wire u_s5_g2_p0_y, u_s5_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g2_p0 (.addr(word_addr[5:0]), .out(u_s5_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g2_p1 (.addr(word_addr[5:0]), .out(u_s5_g2_p1_y));
`endif
  wire u_s5_g3_p0_y, u_s5_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g3_p0 (.addr(word_addr[5:0]), .out(u_s5_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g3_p1 (.addr(word_addr[5:0]), .out(u_s5_g3_p1_y));
`endif
  wire u_s5_g4_p0_y, u_s5_g4_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g4_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g4_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g4_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g4_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g4_p0 (.addr(word_addr[5:0]), .out(u_s5_g4_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g4_p1 (.addr(word_addr[5:0]), .out(u_s5_g4_p1_y));
`endif
  wire u_s5_g5_p0_y, u_s5_g5_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g5_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g5_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g5_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g5_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g5_p0 (.addr(word_addr[5:0]), .out(u_s5_g5_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g5_p1 (.addr(word_addr[5:0]), .out(u_s5_g5_p1_y));
`endif
  wire u_s5_g6_p0_y, u_s5_g6_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g6_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g6_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g6_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g6_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g6_p0 (.addr(word_addr[5:0]), .out(u_s5_g6_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g6_p1 (.addr(word_addr[5:0]), .out(u_s5_g6_p1_y));
`endif
  wire u_s5_g7_p0_y, u_s5_g7_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g7_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g7_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g7_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g7_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g7_p0 (.addr(word_addr[5:0]), .out(u_s5_g7_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g7_p1 (.addr(word_addr[5:0]), .out(u_s5_g7_p1_y));
`endif
  wire u_s5_g8_p0_y, u_s5_g8_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g8_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g8_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g8_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g8_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g8_p0 (.addr(word_addr[5:0]), .out(u_s5_g8_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g8_p1 (.addr(word_addr[5:0]), .out(u_s5_g8_p1_y));
`endif
  wire u_s5_g9_p0_y, u_s5_g9_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g9_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g9_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g9_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g9_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g9_p0 (.addr(word_addr[5:0]), .out(u_s5_g9_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g9_p1 (.addr(word_addr[5:0]), .out(u_s5_g9_p1_y));
`endif
  wire u_s5_g10_p0_y, u_s5_g10_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g10_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g10_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g10_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g10_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g10_p0 (.addr(word_addr[5:0]), .out(u_s5_g10_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g10_p1 (.addr(word_addr[5:0]), .out(u_s5_g10_p1_y));
`endif
  wire u_s5_g11_p0_y, u_s5_g11_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g11_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g11_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g11_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g11_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g11_p0 (.addr(word_addr[5:0]), .out(u_s5_g11_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g11_p1 (.addr(word_addr[5:0]), .out(u_s5_g11_p1_y));
`endif
  wire u_s5_g12_p0_y, u_s5_g12_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g12_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g12_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g12_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g12_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g12_p0 (.addr(word_addr[5:0]), .out(u_s5_g12_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g12_p1 (.addr(word_addr[5:0]), .out(u_s5_g12_p1_y));
`endif
  wire u_s5_g13_p0_y, u_s5_g13_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g13_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g13_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g13_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g13_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g13_p0 (.addr(word_addr[5:0]), .out(u_s5_g13_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g13_p1 (.addr(word_addr[5:0]), .out(u_s5_g13_p1_y));
`endif
  wire u_s5_g14_p0_y, u_s5_g14_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g14_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g14_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g14_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g14_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g14_p0 (.addr(word_addr[5:0]), .out(u_s5_g14_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g14_p1 (.addr(word_addr[5:0]), .out(u_s5_g14_p1_y));
`endif
  wire u_s5_g15_p0_y, u_s5_g15_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g15_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g15_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g15_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g15_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g15_p0 (.addr(word_addr[5:0]), .out(u_s5_g15_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g15_p1 (.addr(word_addr[5:0]), .out(u_s5_g15_p1_y));
`endif
  wire u_s5_g16_p0_y, u_s5_g16_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g16_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g16_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g16_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g16_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g16_p0 (.addr(word_addr[5:0]), .out(u_s5_g16_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g16_p1 (.addr(word_addr[5:0]), .out(u_s5_g16_p1_y));
`endif
  wire u_s5_g17_p0_y, u_s5_g17_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g17_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g17_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g17_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g17_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g17_p0 (.addr(word_addr[5:0]), .out(u_s5_g17_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g17_p1 (.addr(word_addr[5:0]), .out(u_s5_g17_p1_y));
`endif
  wire u_s5_g18_p0_y, u_s5_g18_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g18_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g18_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g18_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g18_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g18_p0 (.addr(word_addr[5:0]), .out(u_s5_g18_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g18_p1 (.addr(word_addr[5:0]), .out(u_s5_g18_p1_y));
`endif
  wire u_s5_g19_p0_y, u_s5_g19_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g19_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g19_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g19_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g19_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g19_p0 (.addr(word_addr[5:0]), .out(u_s5_g19_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g19_p1 (.addr(word_addr[5:0]), .out(u_s5_g19_p1_y));
`endif
  wire u_s5_g20_p0_y, u_s5_g20_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g20_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g20_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g20_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g20_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g20_p0 (.addr(word_addr[5:0]), .out(u_s5_g20_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g20_p1 (.addr(word_addr[5:0]), .out(u_s5_g20_p1_y));
`endif
  wire u_s5_g21_p0_y, u_s5_g21_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g21_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g21_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g21_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g21_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g21_p0 (.addr(word_addr[5:0]), .out(u_s5_g21_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g21_p1 (.addr(word_addr[5:0]), .out(u_s5_g21_p1_y));
`endif
  wire u_s5_g22_p0_y, u_s5_g22_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g22_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g22_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g22_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g22_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g22_p0 (.addr(word_addr[5:0]), .out(u_s5_g22_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g22_p1 (.addr(word_addr[5:0]), .out(u_s5_g22_p1_y));
`endif
  wire u_s5_g23_p0_y, u_s5_g23_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g23_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g23_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g23_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g23_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g23_p0 (.addr(word_addr[5:0]), .out(u_s5_g23_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g23_p1 (.addr(word_addr[5:0]), .out(u_s5_g23_p1_y));
`endif
  wire u_s5_g24_p0_y, u_s5_g24_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g24_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g24_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g24_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g24_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g24_p0 (.addr(word_addr[5:0]), .out(u_s5_g24_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g24_p1 (.addr(word_addr[5:0]), .out(u_s5_g24_p1_y));
`endif
  wire u_s5_g25_p0_y, u_s5_g25_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g25_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g25_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g25_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g25_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g25_p0 (.addr(word_addr[5:0]), .out(u_s5_g25_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g25_p1 (.addr(word_addr[5:0]), .out(u_s5_g25_p1_y));
`endif
  wire u_s5_g26_p0_y, u_s5_g26_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g26_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g26_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g26_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g26_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g26_p0 (.addr(word_addr[5:0]), .out(u_s5_g26_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g26_p1 (.addr(word_addr[5:0]), .out(u_s5_g26_p1_y));
`endif
  wire u_s5_g27_p0_y, u_s5_g27_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g27_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g27_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g27_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g27_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g27_p0 (.addr(word_addr[5:0]), .out(u_s5_g27_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g27_p1 (.addr(word_addr[5:0]), .out(u_s5_g27_p1_y));
`endif
  wire u_s5_g28_p0_y, u_s5_g28_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g28_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g28_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g28_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g28_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g28_p0 (.addr(word_addr[5:0]), .out(u_s5_g28_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g28_p1 (.addr(word_addr[5:0]), .out(u_s5_g28_p1_y));
`endif
  wire u_s5_g29_p0_y, u_s5_g29_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g29_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g29_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g29_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g29_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g29_p0 (.addr(word_addr[5:0]), .out(u_s5_g29_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g29_p1 (.addr(word_addr[5:0]), .out(u_s5_g29_p1_y));
`endif
  wire u_s5_g30_p0_y, u_s5_g30_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g30_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g30_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g30_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g30_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g30_p0 (.addr(word_addr[5:0]), .out(u_s5_g30_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g30_p1 (.addr(word_addr[5:0]), .out(u_s5_g30_p1_y));
`endif
  wire u_s5_g31_p0_y, u_s5_g31_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s5_g31_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g31_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s5_g31_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g31_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s5_g31_p0 (.addr(word_addr[5:0]), .out(u_s5_g31_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s5_g31_p1 (.addr(word_addr[5:0]), .out(u_s5_g31_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g0_p0 (.addr(word_addr[5:0]), .out(u_s6_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g0_p1 (.addr(word_addr[5:0]), .out(u_s6_g0_p1_y));
`endif
  wire u_s6_g1_p0_y, u_s6_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g1_p0 (.addr(word_addr[5:0]), .out(u_s6_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g1_p1 (.addr(word_addr[5:0]), .out(u_s6_g1_p1_y));
`endif
  wire u_s6_g2_p0_y, u_s6_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g2_p0 (.addr(word_addr[5:0]), .out(u_s6_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g2_p1 (.addr(word_addr[5:0]), .out(u_s6_g2_p1_y));
`endif
  wire u_s6_g3_p0_y, u_s6_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g3_p0 (.addr(word_addr[5:0]), .out(u_s6_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g3_p1 (.addr(word_addr[5:0]), .out(u_s6_g3_p1_y));
`endif
  wire u_s6_g4_p0_y, u_s6_g4_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g4_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g4_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g4_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g4_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g4_p0 (.addr(word_addr[5:0]), .out(u_s6_g4_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g4_p1 (.addr(word_addr[5:0]), .out(u_s6_g4_p1_y));
`endif
  wire u_s6_g5_p0_y, u_s6_g5_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g5_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g5_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g5_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g5_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g5_p0 (.addr(word_addr[5:0]), .out(u_s6_g5_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g5_p1 (.addr(word_addr[5:0]), .out(u_s6_g5_p1_y));
`endif
  wire u_s6_g6_p0_y, u_s6_g6_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g6_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g6_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g6_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g6_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g6_p0 (.addr(word_addr[5:0]), .out(u_s6_g6_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g6_p1 (.addr(word_addr[5:0]), .out(u_s6_g6_p1_y));
`endif
  wire u_s6_g7_p0_y, u_s6_g7_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g7_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g7_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g7_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g7_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g7_p0 (.addr(word_addr[5:0]), .out(u_s6_g7_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g7_p1 (.addr(word_addr[5:0]), .out(u_s6_g7_p1_y));
`endif
  wire u_s6_g8_p0_y, u_s6_g8_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g8_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g8_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g8_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g8_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g8_p0 (.addr(word_addr[5:0]), .out(u_s6_g8_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g8_p1 (.addr(word_addr[5:0]), .out(u_s6_g8_p1_y));
`endif
  wire u_s6_g9_p0_y, u_s6_g9_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g9_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g9_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g9_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g9_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g9_p0 (.addr(word_addr[5:0]), .out(u_s6_g9_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g9_p1 (.addr(word_addr[5:0]), .out(u_s6_g9_p1_y));
`endif
  wire u_s6_g10_p0_y, u_s6_g10_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g10_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g10_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g10_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g10_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g10_p0 (.addr(word_addr[5:0]), .out(u_s6_g10_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g10_p1 (.addr(word_addr[5:0]), .out(u_s6_g10_p1_y));
`endif
  wire u_s6_g11_p0_y, u_s6_g11_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g11_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g11_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g11_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g11_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g11_p0 (.addr(word_addr[5:0]), .out(u_s6_g11_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g11_p1 (.addr(word_addr[5:0]), .out(u_s6_g11_p1_y));
`endif
  wire u_s6_g12_p0_y, u_s6_g12_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g12_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g12_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g12_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g12_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g12_p0 (.addr(word_addr[5:0]), .out(u_s6_g12_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g12_p1 (.addr(word_addr[5:0]), .out(u_s6_g12_p1_y));
`endif
  wire u_s6_g13_p0_y, u_s6_g13_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g13_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g13_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g13_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g13_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g13_p0 (.addr(word_addr[5:0]), .out(u_s6_g13_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g13_p1 (.addr(word_addr[5:0]), .out(u_s6_g13_p1_y));
`endif
  wire u_s6_g14_p0_y, u_s6_g14_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g14_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g14_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g14_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g14_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g14_p0 (.addr(word_addr[5:0]), .out(u_s6_g14_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g14_p1 (.addr(word_addr[5:0]), .out(u_s6_g14_p1_y));
`endif
  wire u_s6_g15_p0_y, u_s6_g15_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g15_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g15_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g15_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g15_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g15_p0 (.addr(word_addr[5:0]), .out(u_s6_g15_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g15_p1 (.addr(word_addr[5:0]), .out(u_s6_g15_p1_y));
`endif
  wire u_s6_g16_p0_y, u_s6_g16_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g16_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g16_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g16_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g16_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g16_p0 (.addr(word_addr[5:0]), .out(u_s6_g16_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g16_p1 (.addr(word_addr[5:0]), .out(u_s6_g16_p1_y));
`endif
  wire u_s6_g17_p0_y, u_s6_g17_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g17_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g17_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g17_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g17_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g17_p0 (.addr(word_addr[5:0]), .out(u_s6_g17_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g17_p1 (.addr(word_addr[5:0]), .out(u_s6_g17_p1_y));
`endif
  wire u_s6_g18_p0_y, u_s6_g18_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g18_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g18_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g18_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g18_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g18_p0 (.addr(word_addr[5:0]), .out(u_s6_g18_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g18_p1 (.addr(word_addr[5:0]), .out(u_s6_g18_p1_y));
`endif
  wire u_s6_g19_p0_y, u_s6_g19_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g19_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g19_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g19_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g19_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g19_p0 (.addr(word_addr[5:0]), .out(u_s6_g19_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g19_p1 (.addr(word_addr[5:0]), .out(u_s6_g19_p1_y));
`endif
  wire u_s6_g20_p0_y, u_s6_g20_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g20_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g20_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g20_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g20_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g20_p0 (.addr(word_addr[5:0]), .out(u_s6_g20_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g20_p1 (.addr(word_addr[5:0]), .out(u_s6_g20_p1_y));
`endif
  wire u_s6_g21_p0_y, u_s6_g21_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g21_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g21_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g21_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g21_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g21_p0 (.addr(word_addr[5:0]), .out(u_s6_g21_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g21_p1 (.addr(word_addr[5:0]), .out(u_s6_g21_p1_y));
`endif
  wire u_s6_g22_p0_y, u_s6_g22_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g22_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g22_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g22_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g22_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g22_p0 (.addr(word_addr[5:0]), .out(u_s6_g22_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g22_p1 (.addr(word_addr[5:0]), .out(u_s6_g22_p1_y));
`endif
  wire u_s6_g23_p0_y, u_s6_g23_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g23_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g23_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g23_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g23_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g23_p0 (.addr(word_addr[5:0]), .out(u_s6_g23_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g23_p1 (.addr(word_addr[5:0]), .out(u_s6_g23_p1_y));
`endif
  wire u_s6_g24_p0_y, u_s6_g24_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g24_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g24_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g24_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g24_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g24_p0 (.addr(word_addr[5:0]), .out(u_s6_g24_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g24_p1 (.addr(word_addr[5:0]), .out(u_s6_g24_p1_y));
`endif
  wire u_s6_g25_p0_y, u_s6_g25_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g25_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g25_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g25_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g25_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g25_p0 (.addr(word_addr[5:0]), .out(u_s6_g25_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g25_p1 (.addr(word_addr[5:0]), .out(u_s6_g25_p1_y));
`endif
  wire u_s6_g26_p0_y, u_s6_g26_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g26_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g26_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g26_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g26_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g26_p0 (.addr(word_addr[5:0]), .out(u_s6_g26_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g26_p1 (.addr(word_addr[5:0]), .out(u_s6_g26_p1_y));
`endif
  wire u_s6_g27_p0_y, u_s6_g27_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g27_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g27_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g27_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g27_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g27_p0 (.addr(word_addr[5:0]), .out(u_s6_g27_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g27_p1 (.addr(word_addr[5:0]), .out(u_s6_g27_p1_y));
`endif
  wire u_s6_g28_p0_y, u_s6_g28_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g28_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g28_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g28_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g28_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g28_p0 (.addr(word_addr[5:0]), .out(u_s6_g28_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g28_p1 (.addr(word_addr[5:0]), .out(u_s6_g28_p1_y));
`endif
  wire u_s6_g29_p0_y, u_s6_g29_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g29_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g29_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g29_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g29_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g29_p0 (.addr(word_addr[5:0]), .out(u_s6_g29_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g29_p1 (.addr(word_addr[5:0]), .out(u_s6_g29_p1_y));
`endif
  wire u_s6_g30_p0_y, u_s6_g30_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g30_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g30_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g30_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g30_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g30_p0 (.addr(word_addr[5:0]), .out(u_s6_g30_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g30_p1 (.addr(word_addr[5:0]), .out(u_s6_g30_p1_y));
`endif
  wire u_s6_g31_p0_y, u_s6_g31_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s6_g31_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g31_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s6_g31_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g31_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s6_g31_p0 (.addr(word_addr[5:0]), .out(u_s6_g31_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s6_g31_p1 (.addr(word_addr[5:0]), .out(u_s6_g31_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g0_p0 (.addr(word_addr[5:0]), .out(u_s7_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g0_p1 (.addr(word_addr[5:0]), .out(u_s7_g0_p1_y));
`endif
  wire u_s7_g1_p0_y, u_s7_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g1_p0 (.addr(word_addr[5:0]), .out(u_s7_g1_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g1_p1 (.addr(word_addr[5:0]), .out(u_s7_g1_p1_y));
`endif
  wire u_s7_g2_p0_y, u_s7_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g2_p0 (.addr(word_addr[5:0]), .out(u_s7_g2_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g2_p1 (.addr(word_addr[5:0]), .out(u_s7_g2_p1_y));
`endif
  wire u_s7_g3_p0_y, u_s7_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g3_p0 (.addr(word_addr[5:0]), .out(u_s7_g3_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g3_p1 (.addr(word_addr[5:0]), .out(u_s7_g3_p1_y));
`endif
  wire u_s7_g4_p0_y, u_s7_g4_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g4_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g4_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g4_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g4_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g4_p0 (.addr(word_addr[5:0]), .out(u_s7_g4_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g4_p1 (.addr(word_addr[5:0]), .out(u_s7_g4_p1_y));
`endif
  wire u_s7_g5_p0_y, u_s7_g5_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g5_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g5_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g5_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g5_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g5_p0 (.addr(word_addr[5:0]), .out(u_s7_g5_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g5_p1 (.addr(word_addr[5:0]), .out(u_s7_g5_p1_y));
`endif
  wire u_s7_g6_p0_y, u_s7_g6_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g6_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g6_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g6_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g6_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g6_p0 (.addr(word_addr[5:0]), .out(u_s7_g6_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g6_p1 (.addr(word_addr[5:0]), .out(u_s7_g6_p1_y));
`endif
  wire u_s7_g7_p0_y, u_s7_g7_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g7_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g7_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g7_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g7_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g7_p0 (.addr(word_addr[5:0]), .out(u_s7_g7_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g7_p1 (.addr(word_addr[5:0]), .out(u_s7_g7_p1_y));
`endif
  wire u_s7_g8_p0_y, u_s7_g8_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g8_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g8_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g8_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g8_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g8_p0 (.addr(word_addr[5:0]), .out(u_s7_g8_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g8_p1 (.addr(word_addr[5:0]), .out(u_s7_g8_p1_y));
`endif
  wire u_s7_g9_p0_y, u_s7_g9_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g9_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g9_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g9_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g9_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g9_p0 (.addr(word_addr[5:0]), .out(u_s7_g9_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g9_p1 (.addr(word_addr[5:0]), .out(u_s7_g9_p1_y));
`endif
  wire u_s7_g10_p0_y, u_s7_g10_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g10_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g10_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g10_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g10_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g10_p0 (.addr(word_addr[5:0]), .out(u_s7_g10_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g10_p1 (.addr(word_addr[5:0]), .out(u_s7_g10_p1_y));
`endif
  wire u_s7_g11_p0_y, u_s7_g11_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g11_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g11_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g11_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g11_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g11_p0 (.addr(word_addr[5:0]), .out(u_s7_g11_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g11_p1 (.addr(word_addr[5:0]), .out(u_s7_g11_p1_y));
`endif
  wire u_s7_g12_p0_y, u_s7_g12_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g12_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g12_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g12_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g12_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g12_p0 (.addr(word_addr[5:0]), .out(u_s7_g12_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g12_p1 (.addr(word_addr[5:0]), .out(u_s7_g12_p1_y));
`endif
  wire u_s7_g13_p0_y, u_s7_g13_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g13_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g13_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g13_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g13_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g13_p0 (.addr(word_addr[5:0]), .out(u_s7_g13_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g13_p1 (.addr(word_addr[5:0]), .out(u_s7_g13_p1_y));
`endif
  wire u_s7_g14_p0_y, u_s7_g14_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g14_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g14_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g14_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g14_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g14_p0 (.addr(word_addr[5:0]), .out(u_s7_g14_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g14_p1 (.addr(word_addr[5:0]), .out(u_s7_g14_p1_y));
`endif
  wire u_s7_g15_p0_y, u_s7_g15_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g15_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g15_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g15_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g15_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g15_p0 (.addr(word_addr[5:0]), .out(u_s7_g15_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g15_p1 (.addr(word_addr[5:0]), .out(u_s7_g15_p1_y));
`endif
  wire u_s7_g16_p0_y, u_s7_g16_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g16_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g16_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g16_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g16_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g16_p0 (.addr(word_addr[5:0]), .out(u_s7_g16_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g16_p1 (.addr(word_addr[5:0]), .out(u_s7_g16_p1_y));
`endif
  wire u_s7_g17_p0_y, u_s7_g17_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g17_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g17_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g17_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g17_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g17_p0 (.addr(word_addr[5:0]), .out(u_s7_g17_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g17_p1 (.addr(word_addr[5:0]), .out(u_s7_g17_p1_y));
`endif
  wire u_s7_g18_p0_y, u_s7_g18_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g18_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g18_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g18_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g18_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g18_p0 (.addr(word_addr[5:0]), .out(u_s7_g18_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g18_p1 (.addr(word_addr[5:0]), .out(u_s7_g18_p1_y));
`endif
  wire u_s7_g19_p0_y, u_s7_g19_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g19_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g19_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g19_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g19_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g19_p0 (.addr(word_addr[5:0]), .out(u_s7_g19_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g19_p1 (.addr(word_addr[5:0]), .out(u_s7_g19_p1_y));
`endif
  wire u_s7_g20_p0_y, u_s7_g20_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g20_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g20_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g20_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g20_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g20_p0 (.addr(word_addr[5:0]), .out(u_s7_g20_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g20_p1 (.addr(word_addr[5:0]), .out(u_s7_g20_p1_y));
`endif
  wire u_s7_g21_p0_y, u_s7_g21_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g21_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g21_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g21_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g21_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g21_p0 (.addr(word_addr[5:0]), .out(u_s7_g21_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g21_p1 (.addr(word_addr[5:0]), .out(u_s7_g21_p1_y));
`endif
  wire u_s7_g22_p0_y, u_s7_g22_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g22_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g22_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g22_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g22_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g22_p0 (.addr(word_addr[5:0]), .out(u_s7_g22_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g22_p1 (.addr(word_addr[5:0]), .out(u_s7_g22_p1_y));
`endif
  wire u_s7_g23_p0_y, u_s7_g23_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g23_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g23_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g23_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g23_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g23_p0 (.addr(word_addr[5:0]), .out(u_s7_g23_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g23_p1 (.addr(word_addr[5:0]), .out(u_s7_g23_p1_y));
`endif
  wire u_s7_g24_p0_y, u_s7_g24_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g24_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g24_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g24_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g24_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g24_p0 (.addr(word_addr[5:0]), .out(u_s7_g24_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g24_p1 (.addr(word_addr[5:0]), .out(u_s7_g24_p1_y));
`endif
  wire u_s7_g25_p0_y, u_s7_g25_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g25_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g25_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g25_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g25_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g25_p0 (.addr(word_addr[5:0]), .out(u_s7_g25_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g25_p1 (.addr(word_addr[5:0]), .out(u_s7_g25_p1_y));
`endif
  wire u_s7_g26_p0_y, u_s7_g26_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g26_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g26_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g26_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g26_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g26_p0 (.addr(word_addr[5:0]), .out(u_s7_g26_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g26_p1 (.addr(word_addr[5:0]), .out(u_s7_g26_p1_y));
`endif
  wire u_s7_g27_p0_y, u_s7_g27_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g27_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g27_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g27_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g27_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g27_p0 (.addr(word_addr[5:0]), .out(u_s7_g27_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g27_p1 (.addr(word_addr[5:0]), .out(u_s7_g27_p1_y));
`endif
  wire u_s7_g28_p0_y, u_s7_g28_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g28_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g28_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g28_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g28_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g28_p0 (.addr(word_addr[5:0]), .out(u_s7_g28_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g28_p1 (.addr(word_addr[5:0]), .out(u_s7_g28_p1_y));
`endif
  wire u_s7_g29_p0_y, u_s7_g29_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g29_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g29_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g29_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g29_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g29_p0 (.addr(word_addr[5:0]), .out(u_s7_g29_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g29_p1 (.addr(word_addr[5:0]), .out(u_s7_g29_p1_y));
`endif
  wire u_s7_g30_p0_y, u_s7_g30_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g30_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g30_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g30_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g30_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g30_p0 (.addr(word_addr[5:0]), .out(u_s7_g30_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g30_p1 (.addr(word_addr[5:0]), .out(u_s7_g30_p1_y));
`endif
  wire u_s7_g31_p0_y, u_s7_g31_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s7_g31_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g31_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g31_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g31_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s7_g31_p0 (.addr(word_addr[5:0]), .out(u_s7_g31_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s7_g31_p1 (.addr(word_addr[5:0]), .out(u_s7_g31_p1_y));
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
