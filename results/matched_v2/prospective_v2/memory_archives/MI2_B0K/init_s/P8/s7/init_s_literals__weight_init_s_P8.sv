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
  (* keep *) LUT6 #(.INIT(64'h3875ab31922ca168)) u_s0_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc18a40c04c125c87)) u_s0_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h3875ab31922ca168)) u_s0_g0_p0 (.addr(word_addr[5:0]), .out(u_s0_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hc18a40c04c125c87)) u_s0_g0_p1 (.addr(word_addr[5:0]), .out(u_s0_g0_p1_y));
`endif
  wire u_s0_g1_p0_y, u_s0_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hd2b8892053cd1aa1)) u_s0_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2d4556d70432e01e)) u_s0_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hd2b8892053cd1aa1)) u_s0_g1_p0 (.addr(word_addr[5:0]), .out(u_s0_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h2d4556d70432e01e)) u_s0_g1_p1 (.addr(word_addr[5:0]), .out(u_s0_g1_p1_y));
`endif
  wire u_s0_g2_p0_y, u_s0_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h3c6515308068916a)) u_s0_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8282428955034415)) u_s0_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h3c6515308068916a)) u_s0_g2_p0 (.addr(word_addr[5:0]), .out(u_s0_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h8282428955034415)) u_s0_g2_p1 (.addr(word_addr[5:0]), .out(u_s0_g2_p1_y));
`endif
  wire u_s0_g3_p0_y, u_s0_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h02a8880414881aeb)) u_s0_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'hcc4474f109314110)) u_s0_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h02a8880414881aeb)) u_s0_g3_p0 (.addr(word_addr[5:0]), .out(u_s0_g3_p0_y));
  lut6_bit_plane #(.INIT(64'hcc4474f109314110)) u_s0_g3_p1 (.addr(word_addr[5:0]), .out(u_s0_g3_p1_y));
`endif
  wire u_s0_g4_p0_y, u_s0_g4_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc3ca090d449a4085)) u_s0_g4_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g4_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2835743288449378)) u_s0_g4_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g4_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc3ca090d449a4085)) u_s0_g4_p0 (.addr(word_addr[5:0]), .out(u_s0_g4_p0_y));
  lut6_bit_plane #(.INIT(64'h2835743288449378)) u_s0_g4_p1 (.addr(word_addr[5:0]), .out(u_s0_g4_p1_y));
`endif
  wire u_s0_g5_p0_y, u_s0_g5_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6c45f6d66c36f818)) u_s0_g5_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g5_p0_y));
  (* keep *) LUT6 #(.INIT(64'h10a8000083c907e3)) u_s0_g5_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g5_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6c45f6d66c36f818)) u_s0_g5_p0 (.addr(word_addr[5:0]), .out(u_s0_g5_p0_y));
  lut6_bit_plane #(.INIT(64'h10a8000083c907e3)) u_s0_g5_p1 (.addr(word_addr[5:0]), .out(u_s0_g5_p1_y));
`endif
  wire u_s0_g6_p0_y, u_s0_g6_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0240020080b004a3)) u_s0_g6_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g6_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4d05c49018059a40)) u_s0_g6_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g6_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0240020080b004a3)) u_s0_g6_p0 (.addr(word_addr[5:0]), .out(u_s0_g6_p0_y));
  lut6_bit_plane #(.INIT(64'h4d05c49018059a40)) u_s0_g6_p1 (.addr(word_addr[5:0]), .out(u_s0_g6_p1_y));
`endif
  wire u_s0_g7_p0_y, u_s0_g7_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2084008436002c02)) u_s0_g7_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g7_p0_y));
  (* keep *) LUT6 #(.INIT(64'h18200000c8610124)) u_s0_g7_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g7_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2084008436002c02)) u_s0_g7_p0 (.addr(word_addr[5:0]), .out(u_s0_g7_p0_y));
  lut6_bit_plane #(.INIT(64'h18200000c8610124)) u_s0_g7_p1 (.addr(word_addr[5:0]), .out(u_s0_g7_p1_y));
`endif
  wire u_s0_g8_p0_y, u_s0_g8_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h440f64d2ecc31c01)) u_s0_g8_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g8_p0_y));
  (* keep *) LUT6 #(.INIT(64'h3a7099291234e1e8)) u_s0_g8_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g8_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h440f64d2ecc31c01)) u_s0_g8_p0 (.addr(word_addr[5:0]), .out(u_s0_g8_p0_y));
  lut6_bit_plane #(.INIT(64'h3a7099291234e1e8)) u_s0_g8_p1 (.addr(word_addr[5:0]), .out(u_s0_g8_p1_y));
`endif
  wire u_s0_g9_p0_y, u_s0_g9_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h054362968a60a557)) u_s0_g9_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g9_p0_y));
  (* keep *) LUT6 #(.INIT(64'hda8c9c68359d0aa0)) u_s0_g9_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g9_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h054362968a60a557)) u_s0_g9_p0 (.addr(word_addr[5:0]), .out(u_s0_g9_p0_y));
  lut6_bit_plane #(.INIT(64'hda8c9c68359d0aa0)) u_s0_g9_p1 (.addr(word_addr[5:0]), .out(u_s0_g9_p1_y));
`endif
  wire u_s0_g10_p0_y, u_s0_g10_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2c1193608300036a)) u_s0_g10_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g10_p0_y));
  (* keep *) LUT6 #(.INIT(64'h524c000000fe9c85)) u_s0_g10_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g10_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2c1193608300036a)) u_s0_g10_p0 (.addr(word_addr[5:0]), .out(u_s0_g10_p0_y));
  lut6_bit_plane #(.INIT(64'h524c000000fe9c85)) u_s0_g10_p1 (.addr(word_addr[5:0]), .out(u_s0_g10_p1_y));
`endif
  wire u_s0_g11_p0_y, u_s0_g11_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h30715b2988542280)) u_s0_g11_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g11_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0982a4c202024c32)) u_s0_g11_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g11_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h30715b2988542280)) u_s0_g11_p0 (.addr(word_addr[5:0]), .out(u_s0_g11_p0_y));
  lut6_bit_plane #(.INIT(64'h0982a4c202024c32)) u_s0_g11_p1 (.addr(word_addr[5:0]), .out(u_s0_g11_p1_y));
`endif
  wire u_s0_g12_p0_y, u_s0_g12_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'ha4664050e9440f04)) u_s0_g12_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g12_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5390152e1211b0f3)) u_s0_g12_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g12_p1_y));
`else
  lut6_bit_plane #(.INIT(64'ha4664050e9440f04)) u_s0_g12_p0 (.addr(word_addr[5:0]), .out(u_s0_g12_p0_y));
  lut6_bit_plane #(.INIT(64'h5390152e1211b0f3)) u_s0_g12_p1 (.addr(word_addr[5:0]), .out(u_s0_g12_p1_y));
`endif
  wire u_s0_g13_p0_y, u_s0_g13_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h9120711781618742)) u_s0_g13_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g13_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6acc04c86c1e20bc)) u_s0_g13_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g13_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h9120711781618742)) u_s0_g13_p0 (.addr(word_addr[5:0]), .out(u_s0_g13_p0_y));
  lut6_bit_plane #(.INIT(64'h6acc04c86c1e20bc)) u_s0_g13_p1 (.addr(word_addr[5:0]), .out(u_s0_g13_p1_y));
`endif
  wire u_s0_g14_p0_y, u_s0_g14_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4b006510086598c0)) u_s0_g14_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g14_p0_y));
  (* keep *) LUT6 #(.INIT(64'h9060800025080027)) u_s0_g14_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g14_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4b006510086598c0)) u_s0_g14_p0 (.addr(word_addr[5:0]), .out(u_s0_g14_p0_y));
  lut6_bit_plane #(.INIT(64'h9060800025080027)) u_s0_g14_p1 (.addr(word_addr[5:0]), .out(u_s0_g14_p1_y));
`endif
  wire u_s0_g15_p0_y, u_s0_g15_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h120c0000000f20c8)) u_s0_g15_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g15_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc8234a870880c901)) u_s0_g15_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g15_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h120c0000000f20c8)) u_s0_g15_p0 (.addr(word_addr[5:0]), .out(u_s0_g15_p0_y));
  lut6_bit_plane #(.INIT(64'hc8234a870880c901)) u_s0_g15_p1 (.addr(word_addr[5:0]), .out(u_s0_g15_p1_y));
`endif
  wire u_s0_g16_p0_y, u_s0_g16_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'he24b0008cf14410f)) u_s0_g16_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g16_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1db06cb610c994c0)) u_s0_g16_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g16_p1_y));
`else
  lut6_bit_plane #(.INIT(64'he24b0008cf14410f)) u_s0_g16_p0 (.addr(word_addr[5:0]), .out(u_s0_g16_p0_y));
  lut6_bit_plane #(.INIT(64'h1db06cb610c994c0)) u_s0_g16_p1 (.addr(word_addr[5:0]), .out(u_s0_g16_p1_y));
`endif
  wire u_s0_g17_p0_y, u_s0_g17_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h84334747c000d350)) u_s0_g17_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g17_p0_y));
  (* keep *) LUT6 #(.INIT(64'h73808828176f24af)) u_s0_g17_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g17_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h84334747c000d350)) u_s0_g17_p0 (.addr(word_addr[5:0]), .out(u_s0_g17_p0_y));
  lut6_bit_plane #(.INIT(64'h73808828176f24af)) u_s0_g17_p1 (.addr(word_addr[5:0]), .out(u_s0_g17_p1_y));
`endif
  wire u_s0_g18_p0_y, u_s0_g18_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h11d40d3912bcb8c8)) u_s0_g18_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g18_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0c0ba042a5030616)) u_s0_g18_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g18_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h11d40d3912bcb8c8)) u_s0_g18_p0 (.addr(word_addr[5:0]), .out(u_s0_g18_p0_y));
  lut6_bit_plane #(.INIT(64'h0c0ba042a5030616)) u_s0_g18_p1 (.addr(word_addr[5:0]), .out(u_s0_g18_p1_y));
`endif
  wire u_s0_g19_p0_y, u_s0_g19_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h528c9888169e0838)) u_s0_g19_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g19_p0_y));
  (* keep *) LUT6 #(.INIT(64'h256164118841e741)) u_s0_g19_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g19_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h528c9888169e0838)) u_s0_g19_p0 (.addr(word_addr[5:0]), .out(u_s0_g19_p0_y));
  lut6_bit_plane #(.INIT(64'h256164118841e741)) u_s0_g19_p1 (.addr(word_addr[5:0]), .out(u_s0_g19_p1_y));
`endif
  wire u_s0_g20_p0_y, u_s0_g20_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'he467a443a1c20740)) u_s0_g20_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g20_p0_y));
  (* keep *) LUT6 #(.INIT(64'h02985b044229f080)) u_s0_g20_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g20_p1_y));
`else
  lut6_bit_plane #(.INIT(64'he467a443a1c20740)) u_s0_g20_p0 (.addr(word_addr[5:0]), .out(u_s0_g20_p0_y));
  lut6_bit_plane #(.INIT(64'h02985b044229f080)) u_s0_g20_p1 (.addr(word_addr[5:0]), .out(u_s0_g20_p1_y));
`endif
  wire u_s0_g21_p0_y, u_s0_g21_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h519045178ae0c647)) u_s0_g21_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g21_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0a4c9868741e39b8)) u_s0_g21_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g21_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h519045178ae0c647)) u_s0_g21_p0 (.addr(word_addr[5:0]), .out(u_s0_g21_p0_y));
  lut6_bit_plane #(.INIT(64'h0a4c9868741e39b8)) u_s0_g21_p1 (.addr(word_addr[5:0]), .out(u_s0_g21_p1_y));
`endif
  wire u_s0_g22_p0_y, u_s0_g22_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0605446180901108)) u_s0_g22_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g22_p0_y));
  (* keep *) LUT6 #(.INIT(64'h00081000190a4404)) u_s0_g22_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g22_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0605446180901108)) u_s0_g22_p0 (.addr(word_addr[5:0]), .out(u_s0_g22_p0_y));
  lut6_bit_plane #(.INIT(64'h00081000190a4404)) u_s0_g22_p1 (.addr(word_addr[5:0]), .out(u_s0_g22_p1_y));
`endif
  wire u_s0_g23_p0_y, u_s0_g23_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h102c03a00208085a)) u_s0_g23_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g23_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0a40244290616400)) u_s0_g23_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g23_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h102c03a00208085a)) u_s0_g23_p0 (.addr(word_addr[5:0]), .out(u_s0_g23_p0_y));
  lut6_bit_plane #(.INIT(64'h0a40244290616400)) u_s0_g23_p1 (.addr(word_addr[5:0]), .out(u_s0_g23_p1_y));
`endif
  wire u_s0_g24_p0_y, u_s0_g24_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h06500bb9141f648f)) u_s0_g24_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g24_p0_y));
  (* keep *) LUT6 #(.INIT(64'h38af4444e8e00360)) u_s0_g24_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g24_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h06500bb9141f648f)) u_s0_g24_p0 (.addr(word_addr[5:0]), .out(u_s0_g24_p0_y));
  lut6_bit_plane #(.INIT(64'h38af4444e8e00360)) u_s0_g24_p1 (.addr(word_addr[5:0]), .out(u_s0_g24_p1_y));
`endif
  wire u_s0_g25_p0_y, u_s0_g25_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h28043859a5342010)) u_s0_g25_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g25_p0_y));
  (* keep *) LUT6 #(.INIT(64'h56bb02a45ac99fcf)) u_s0_g25_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g25_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h28043859a5342010)) u_s0_g25_p0 (.addr(word_addr[5:0]), .out(u_s0_g25_p0_y));
  lut6_bit_plane #(.INIT(64'h56bb02a45ac99fcf)) u_s0_g25_p1 (.addr(word_addr[5:0]), .out(u_s0_g25_p1_y));
`endif
  wire u_s0_g26_p0_y, u_s0_g26_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc60a4492d84a1c05)) u_s0_g26_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g26_p0_y));
  (* keep *) LUT6 #(.INIT(64'h20d09b090734c32a)) u_s0_g26_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g26_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc60a4492d84a1c05)) u_s0_g26_p0 (.addr(word_addr[5:0]), .out(u_s0_g26_p0_y));
  lut6_bit_plane #(.INIT(64'h20d09b090734c32a)) u_s0_g26_p1 (.addr(word_addr[5:0]), .out(u_s0_g26_p1_y));
`endif
  wire u_s0_g27_p0_y, u_s0_g27_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0c4465560101c40e)) u_s0_g27_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g27_p0_y));
  (* keep *) LUT6 #(.INIT(64'hf2b88aa874900a20)) u_s0_g27_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g27_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0c4465560101c40e)) u_s0_g27_p0 (.addr(word_addr[5:0]), .out(u_s0_g27_p0_y));
  lut6_bit_plane #(.INIT(64'hf2b88aa874900a20)) u_s0_g27_p1 (.addr(word_addr[5:0]), .out(u_s0_g27_p1_y));
`endif
  wire u_s0_g28_p0_y, u_s0_g28_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hed528040044f4c0c)) u_s0_g28_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g28_p0_y));
  (* keep *) LUT6 #(.INIT(64'h12ac553b68b010f2)) u_s0_g28_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g28_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hed528040044f4c0c)) u_s0_g28_p0 (.addr(word_addr[5:0]), .out(u_s0_g28_p0_y));
  lut6_bit_plane #(.INIT(64'h12ac553b68b010f2)) u_s0_g28_p1 (.addr(word_addr[5:0]), .out(u_s0_g28_p1_y));
`endif
  wire u_s0_g29_p0_y, u_s0_g29_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'ha8442511811442a0)) u_s0_g29_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g29_p0_y));
  (* keep *) LUT6 #(.INIT(64'h57b3d28c7ec88859)) u_s0_g29_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g29_p1_y));
`else
  lut6_bit_plane #(.INIT(64'ha8442511811442a0)) u_s0_g29_p0 (.addr(word_addr[5:0]), .out(u_s0_g29_p0_y));
  lut6_bit_plane #(.INIT(64'h57b3d28c7ec88859)) u_s0_g29_p1 (.addr(word_addr[5:0]), .out(u_s0_g29_p1_y));
`endif
  wire u_s0_g30_p0_y, u_s0_g30_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8034253004080062)) u_s0_g30_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g30_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0d08184008242808)) u_s0_g30_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g30_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8034253004080062)) u_s0_g30_p0 (.addr(word_addr[5:0]), .out(u_s0_g30_p0_y));
  lut6_bit_plane #(.INIT(64'h0d08184008242808)) u_s0_g30_p1 (.addr(word_addr[5:0]), .out(u_s0_g30_p1_y));
`endif
  wire u_s0_g31_p0_y, u_s0_g31_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h09410a0008008804)) u_s0_g31_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g31_p0_y));
  (* keep *) LUT6 #(.INIT(64'h00080012a0000260)) u_s0_g31_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g31_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h09410a0008008804)) u_s0_g31_p0 (.addr(word_addr[5:0]), .out(u_s0_g31_p0_y));
  lut6_bit_plane #(.INIT(64'h00080012a0000260)) u_s0_g31_p1 (.addr(word_addr[5:0]), .out(u_s0_g31_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hc38a40c86c1a7c85)) u_s1_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h3c75061392658368)) u_s1_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc38a40c86c1a7c85)) u_s1_g0_p0 (.addr(word_addr[5:0]), .out(u_s1_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h3c75061392658368)) u_s1_g0_p1 (.addr(word_addr[5:0]), .out(u_s1_g0_p1_y));
`endif
  wire u_s1_g1_p0_y, u_s1_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6c4574df0632e01a)) u_s1_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h92b08920d1c912e1)) u_s1_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6c4574df0632e01a)) u_s1_g1_p0 (.addr(word_addr[5:0]), .out(u_s1_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h92b08920d1c912e1)) u_s1_g1_p1 (.addr(word_addr[5:0]), .out(u_s1_g1_p1_y));
`endif
  wire u_s1_g2_p0_y, u_s1_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2571991d16b49128)) u_s1_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h028e64c069030ed0)) u_s1_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2571991d16b49128)) u_s1_g2_p0 (.addr(word_addr[5:0]), .out(u_s1_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h028e64c069030ed0)) u_s1_g2_p1 (.addr(word_addr[5:0]), .out(u_s1_g2_p1_y));
`endif
  wire u_s1_g3_p0_y, u_s1_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h22a4890825ca12b1)) u_s1_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h454b44d34a20e500)) u_s1_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h22a4890825ca12b1)) u_s1_g3_p0 (.addr(word_addr[5:0]), .out(u_s1_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h454b44d34a20e500)) u_s1_g3_p1 (.addr(word_addr[5:0]), .out(u_s1_g3_p1_y));
`endif
  wire u_s1_g4_p0_y, u_s1_g4_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc58254c20c125c85)) u_s1_g4_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g4_p0_y));
  (* keep *) LUT6 #(.INIT(64'h3a758b30832ca308)) u_s1_g4_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g4_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc58254c20c125c85)) u_s1_g4_p0 (.addr(word_addr[5:0]), .out(u_s1_g4_p0_y));
  lut6_bit_plane #(.INIT(64'h3a758b30832ca308)) u_s1_g4_p1 (.addr(word_addr[5:0]), .out(u_s1_g4_p1_y));
`endif
  wire u_s1_g5_p0_y, u_s1_g5_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2d4414d60620e44e)) u_s1_g5_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g5_p0_y));
  (* keep *) LUT6 #(.INIT(64'h02b28a2840951ba1)) u_s1_g5_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g5_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2d4414d60620e44e)) u_s1_g5_p0 (.addr(word_addr[5:0]), .out(u_s1_g5_p0_y));
  lut6_bit_plane #(.INIT(64'h02b28a2840951ba1)) u_s1_g5_p1 (.addr(word_addr[5:0]), .out(u_s1_g5_p1_y));
`endif
  wire u_s1_g6_p0_y, u_s1_g6_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h20220808013020cc)) u_s1_g6_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g6_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1c00e49214070210)) u_s1_g6_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g6_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h20220808013020cc)) u_s1_g6_p0 (.addr(word_addr[5:0]), .out(u_s1_g6_p0_y));
  lut6_bit_plane #(.INIT(64'h1c00e49214070210)) u_s1_g6_p1 (.addr(word_addr[5:0]), .out(u_s1_g6_p1_y));
`endif
  wire u_s1_g7_p0_y, u_s1_g7_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h001c802432883480)) u_s1_g7_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g7_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4400700288218305)) u_s1_g7_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g7_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h001c802432883480)) u_s1_g7_p0 (.addr(word_addr[5:0]), .out(u_s1_g7_p0_y));
  lut6_bit_plane #(.INIT(64'h4400700288218305)) u_s1_g7_p1 (.addr(word_addr[5:0]), .out(u_s1_g7_p1_y));
`endif
  wire u_s1_g8_p0_y, u_s1_g8_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h13f09f2d12b9b0f1)) u_s1_g8_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g8_p0_y));
  (* keep *) LUT6 #(.INIT(64'he40f2050ed444f0e)) u_s1_g8_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g8_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h13f09f2d12b9b0f1)) u_s1_g8_p0 (.addr(word_addr[5:0]), .out(u_s1_g8_p0_y));
  lut6_bit_plane #(.INIT(64'he40f2050ed444f0e)) u_s1_g8_p1 (.addr(word_addr[5:0]), .out(u_s1_g8_p1_y));
`endif
  wire u_s1_g9_p0_y, u_s1_g9_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h7a849c48251e28b8)) u_s1_g9_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g9_p0_y));
  (* keep *) LUT6 #(.INIT(64'h813163378261c746)) u_s1_g9_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g9_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h7a849c48251e28b8)) u_s1_g9_p0 (.addr(word_addr[5:0]), .out(u_s1_g9_p0_y));
  lut6_bit_plane #(.INIT(64'h813163378261c746)) u_s1_g9_p1 (.addr(word_addr[5:0]), .out(u_s1_g9_p1_y));
`endif
  wire u_s1_g10_p0_y, u_s1_g10_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h10846e408484d062)) u_s1_g10_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g10_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc922800111020504)) u_s1_g10_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g10_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h10846e408484d062)) u_s1_g10_p0 (.addr(word_addr[5:0]), .out(u_s1_g10_p0_y));
  lut6_bit_plane #(.INIT(64'hc922800111020504)) u_s1_g10_p1 (.addr(word_addr[5:0]), .out(u_s1_g10_p1_y));
`endif
  wire u_s1_g11_p0_y, u_s1_g11_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h10010a1012003846)) u_s1_g11_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g11_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0a00900980014208)) u_s1_g11_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g11_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h10010a1012003846)) u_s1_g11_p0 (.addr(word_addr[5:0]), .out(u_s1_g11_p0_y));
  lut6_bit_plane #(.INIT(64'h0a00900980014208)) u_s1_g11_p1 (.addr(word_addr[5:0]), .out(u_s1_g11_p1_y));
`endif
  wire u_s1_g12_p0_y, u_s1_g12_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h16d41f27109890f3)) u_s1_g12_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g12_p0_y));
  (* keep *) LUT6 #(.INIT(64'he8020050a9420f00)) u_s1_g12_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g12_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h16d41f27109890f3)) u_s1_g12_p0 (.addr(word_addr[5:0]), .out(u_s1_g12_p0_y));
  lut6_bit_plane #(.INIT(64'he8020050a9420f00)) u_s1_g12_p1 (.addr(word_addr[5:0]), .out(u_s1_g12_p1_y));
`endif
  wire u_s1_g13_p0_y, u_s1_g13_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h688c8ce8340e3838)) u_s1_g13_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g13_p0_y));
  (* keep *) LUT6 #(.INIT(64'h957171178341c746)) u_s1_g13_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g13_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h688c8ce8340e3838)) u_s1_g13_p0 (.addr(word_addr[5:0]), .out(u_s1_g13_p0_y));
  lut6_bit_plane #(.INIT(64'h957171178341c746)) u_s1_g13_p1 (.addr(word_addr[5:0]), .out(u_s1_g13_p1_y));
`endif
  wire u_s1_g14_p0_y, u_s1_g14_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc80b411c104e0d04)) u_s1_g14_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g14_p0_y));
  (* keep *) LUT6 #(.INIT(64'h10a40221c0808261)) u_s1_g14_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g14_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc80b411c104e0d04)) u_s1_g14_p0 (.addr(word_addr[5:0]), .out(u_s1_g14_p0_y));
  lut6_bit_plane #(.INIT(64'h10a40221c0808261)) u_s1_g14_p1 (.addr(word_addr[5:0]), .out(u_s1_g14_p1_y));
`endif
  wire u_s1_g15_p0_y, u_s1_g15_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8a5414d0402ec080)) u_s1_g15_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g15_p0_y));
  (* keep *) LUT6 #(.INIT(64'h70a30b080cc0281a)) u_s1_g15_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g15_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8a5414d0402ec080)) u_s1_g15_p0 (.addr(word_addr[5:0]), .out(u_s1_g15_p0_y));
  lut6_bit_plane #(.INIT(64'h70a30b080cc0281a)) u_s1_g15_p1 (.addr(word_addr[5:0]), .out(u_s1_g15_p1_y));
`endif
  wire u_s1_g16_p0_y, u_s1_g16_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h12144fb412a9b0c2)) u_s1_g16_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g16_p0_y));
  (* keep *) LUT6 #(.INIT(64'hec6ba043e5120f2d)) u_s1_g16_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g16_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h12144fb412a9b0c2)) u_s1_g16_p0 (.addr(word_addr[5:0]), .out(u_s1_g16_p0_y));
  lut6_bit_plane #(.INIT(64'hec6ba043e5120f2d)) u_s1_g16_p1 (.addr(word_addr[5:0]), .out(u_s1_g16_p1_y));
`endif
  wire u_s1_g17_p0_y, u_s1_g17_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h728d9828753e38b8)) u_s1_g17_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g17_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8d3247158840c743)) u_s1_g17_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g17_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h728d9828753e38b8)) u_s1_g17_p0 (.addr(word_addr[5:0]), .out(u_s1_g17_p0_y));
  lut6_bit_plane #(.INIT(64'h8d3247158840c743)) u_s1_g17_p1 (.addr(word_addr[5:0]), .out(u_s1_g17_p1_y));
`endif
  wire u_s1_g18_p0_y, u_s1_g18_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4598454fd4049028)) u_s1_g18_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g18_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8266a20029086686)) u_s1_g18_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g18_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4598454fd4049028)) u_s1_g18_p0 (.addr(word_addr[5:0]), .out(u_s1_g18_p0_y));
  lut6_bit_plane #(.INIT(64'h8266a20029086686)) u_s1_g18_p1 (.addr(word_addr[5:0]), .out(u_s1_g18_p1_y));
`endif
  wire u_s1_g19_p0_y, u_s1_g19_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h000210000e11404e)) u_s1_g19_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g19_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4959093dd16014a0)) u_s1_g19_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g19_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h000210000e11404e)) u_s1_g19_p0 (.addr(word_addr[5:0]), .out(u_s1_g19_p0_y));
  lut6_bit_plane #(.INIT(64'h4959093dd16014a0)) u_s1_g19_p1 (.addr(word_addr[5:0]), .out(u_s1_g19_p1_y));
`endif
  wire u_s1_g20_p0_y, u_s1_g20_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h02841b0043007007)) u_s1_g20_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g20_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2500847310cd0d28)) u_s1_g20_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g20_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h02841b0043007007)) u_s1_g20_p0 (.addr(word_addr[5:0]), .out(u_s1_g20_p0_y));
  lut6_bit_plane #(.INIT(64'h2500847310cd0d28)) u_s1_g20_p1 (.addr(word_addr[5:0]), .out(u_s1_g20_p1_y));
`endif
  wire u_s1_g21_p0_y, u_s1_g21_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h20750a6964141090)) u_s1_g21_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g21_p0_y));
  (* keep *) LUT6 #(.INIT(64'hd18001061a412647)) u_s1_g21_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g21_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h20750a6964141090)) u_s1_g21_p0 (.addr(word_addr[5:0]), .out(u_s1_g21_p0_y));
  lut6_bit_plane #(.INIT(64'hd18001061a412647)) u_s1_g21_p1 (.addr(word_addr[5:0]), .out(u_s1_g21_p1_y));
`endif
  wire u_s1_g22_p0_y, u_s1_g22_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc8aa8042e4024e05)) u_s1_g22_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g22_p0_y));
  (* keep *) LUT6 #(.INIT(64'h121119191295b002)) u_s1_g22_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g22_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc8aa8042e4024e05)) u_s1_g22_p0 (.addr(word_addr[5:0]), .out(u_s1_g22_p0_y));
  lut6_bit_plane #(.INIT(64'h121119191295b002)) u_s1_g22_p1 (.addr(word_addr[5:0]), .out(u_s1_g22_p1_y));
`endif
  wire u_s1_g23_p0_y, u_s1_g23_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0862450280406743)) u_s1_g23_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g23_p0_y));
  (* keep *) LUT6 #(.INIT(64'h120c98a062ba0018)) u_s1_g23_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g23_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0862450280406743)) u_s1_g23_p0 (.addr(word_addr[5:0]), .out(u_s1_g23_p0_y));
  lut6_bit_plane #(.INIT(64'h120c98a062ba0018)) u_s1_g23_p1 (.addr(word_addr[5:0]), .out(u_s1_g23_p1_y));
`endif
  wire u_s1_g24_p0_y, u_s1_g24_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h124017ad149bb0bb)) u_s1_g24_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g24_p0_y));
  (* keep *) LUT6 #(.INIT(64'he4afe042e9404b44)) u_s1_g24_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g24_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h124017ad149bb0bb)) u_s1_g24_p0 (.addr(word_addr[5:0]), .out(u_s1_g24_p0_y));
  lut6_bit_plane #(.INIT(64'he4afe042e9404b44)) u_s1_g24_p1 (.addr(word_addr[5:0]), .out(u_s1_g24_p1_y));
`endif
  wire u_s1_g25_p0_y, u_s1_g25_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2d0cbcc824306818)) u_s1_g25_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g25_p0_y));
  (* keep *) LUT6 #(.INIT(64'h90714317434997c2)) u_s1_g25_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g25_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2d0cbcc824306818)) u_s1_g25_p0 (.addr(word_addr[5:0]), .out(u_s1_g25_p0_y));
  lut6_bit_plane #(.INIT(64'h90714317434997c2)) u_s1_g25_p1 (.addr(word_addr[5:0]), .out(u_s1_g25_p1_y));
`endif
  wire u_s1_g26_p0_y, u_s1_g26_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00901225823df001)) u_s1_g26_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g26_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4b61641068420f42)) u_s1_g26_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g26_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00901225823df001)) u_s1_g26_p0 (.addr(word_addr[5:0]), .out(u_s1_g26_p0_y));
  lut6_bit_plane #(.INIT(64'h4b61641068420f42)) u_s1_g26_p1 (.addr(word_addr[5:0]), .out(u_s1_g26_p1_y));
`endif
  wire u_s1_g27_p0_y, u_s1_g27_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h70aa2808751e19b8)) u_s1_g27_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g27_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0f45d5118201c447)) u_s1_g27_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g27_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h70aa2808751e19b8)) u_s1_g27_p0 (.addr(word_addr[5:0]), .out(u_s1_g27_p0_y));
  lut6_bit_plane #(.INIT(64'h0f45d5118201c447)) u_s1_g27_p1 (.addr(word_addr[5:0]), .out(u_s1_g27_p1_y));
`endif
  wire u_s1_g28_p0_y, u_s1_g28_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0e086616458b0410)) u_s1_g28_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g28_p0_y));
  (* keep *) LUT6 #(.INIT(64'he1f5196022506981)) u_s1_g28_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g28_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0e086616458b0410)) u_s1_g28_p0 (.addr(word_addr[5:0]), .out(u_s1_g28_p0_y));
  lut6_bit_plane #(.INIT(64'he1f5196022506981)) u_s1_g28_p1 (.addr(word_addr[5:0]), .out(u_s1_g28_p1_y));
`endif
  wire u_s1_g29_p0_y, u_s1_g29_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1511250288616d41)) u_s1_g29_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g29_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4a80922d771a103a)) u_s1_g29_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g29_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1511250288616d41)) u_s1_g29_p0 (.addr(word_addr[5:0]), .out(u_s1_g29_p0_y));
  lut6_bit_plane #(.INIT(64'h4a80922d771a103a)) u_s1_g29_p1 (.addr(word_addr[5:0]), .out(u_s1_g29_p1_y));
`endif
  wire u_s1_g30_p0_y, u_s1_g30_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1b00113100a480aa)) u_s1_g30_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g30_p0_y));
  (* keep *) LUT6 #(.INIT(64'he006c0c0e1000005)) u_s1_g30_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g30_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1b00113100a480aa)) u_s1_g30_p0 (.addr(word_addr[5:0]), .out(u_s1_g30_p0_y));
  lut6_bit_plane #(.INIT(64'he006c0c0e1000005)) u_s1_g30_p1 (.addr(word_addr[5:0]), .out(u_s1_g30_p1_y));
`endif
  wire u_s1_g31_p0_y, u_s1_g31_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h700c842800500288)) u_s1_g31_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g31_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0c6002170000c106)) u_s1_g31_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g31_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h700c842800500288)) u_s1_g31_p0 (.addr(word_addr[5:0]), .out(u_s1_g31_p0_y));
  lut6_bit_plane #(.INIT(64'h0c6002170000c106)) u_s1_g31_p1 (.addr(word_addr[5:0]), .out(u_s1_g31_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'ha00e8a30638ce704)) u_s2_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h198074c30c031879)) u_s2_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'ha00e8a30638ce704)) u_s2_g0_p0 (.addr(word_addr[5:0]), .out(u_s2_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h198074c30c031879)) u_s2_g0_p1 (.addr(word_addr[5:0]), .out(u_s2_g0_p1_y));
`endif
  wire u_s2_g1_p0_y, u_s2_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8272e82b31311380)) u_s2_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h350c04c00640a45e)) u_s2_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8272e82b31311380)) u_s2_g1_p0 (.addr(word_addr[5:0]), .out(u_s2_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h350c04c00640a45e)) u_s2_g1_p1 (.addr(word_addr[5:0]), .out(u_s2_g1_p1_y));
`endif
  wire u_s2_g2_p0_y, u_s2_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc5a1541508d0532c)) u_s2_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0a5aab2020068492)) u_s2_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc5a1541508d0532c)) u_s2_g2_p0 (.addr(word_addr[5:0]), .out(u_s2_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0a5aab2020068492)) u_s2_g2_p1 (.addr(word_addr[5:0]), .out(u_s2_g2_p1_y));
`endif
  wire u_s2_g3_p0_y, u_s2_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h781b26221081cc6e)) u_s2_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h82005858c1341181)) u_s2_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h781b26221081cc6e)) u_s2_g3_p0 (.addr(word_addr[5:0]), .out(u_s2_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h82005858c1341181)) u_s2_g3_p1 (.addr(word_addr[5:0]), .out(u_s2_g3_p1_y));
`endif
  wire u_s2_g4_p0_y, u_s2_g4_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h438864cc0d031c95)) u_s2_g4_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g4_p0_y));
  (* keep *) LUT6 #(.INIT(64'h38758330b22c8328)) u_s2_g4_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g4_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h438864cc0d031c95)) u_s2_g4_p0 (.addr(word_addr[5:0]), .out(u_s2_g4_p0_y));
  lut6_bit_plane #(.INIT(64'h38758330b22c8328)) u_s2_g4_p1 (.addr(word_addr[5:0]), .out(u_s2_g4_p1_y));
`endif
  wire u_s2_g5_p0_y, u_s2_g5_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2c4554d30532e01e)) u_s2_g5_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g5_p0_y));
  (* keep *) LUT6 #(.INIT(64'h02b28820e0cc1a21)) u_s2_g5_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g5_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2c4554d30532e01e)) u_s2_g5_p0 (.addr(word_addr[5:0]), .out(u_s2_g5_p0_y));
  lut6_bit_plane #(.INIT(64'h02b28820e0cc1a21)) u_s2_g5_p1 (.addr(word_addr[5:0]), .out(u_s2_g5_p1_y));
`endif
  wire u_s2_g6_p0_y, u_s2_g6_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4d1c60907c078a10)) u_s2_g6_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g6_p0_y));
  (* keep *) LUT6 #(.INIT(64'h90600028827004e1)) u_s2_g6_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g6_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4d1c60907c078a10)) u_s2_g6_p0 (.addr(word_addr[5:0]), .out(u_s2_g6_p0_y));
  lut6_bit_plane #(.INIT(64'h90600028827004e1)) u_s2_g6_p1 (.addr(word_addr[5:0]), .out(u_s2_g6_p1_y));
`endif
  wire u_s2_g7_p0_y, u_s2_g7_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0667400308310100)) u_s2_g7_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g7_p0_y));
  (* keep *) LUT6 #(.INIT(64'h21880a8422803402)) u_s2_g7_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g7_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0667400308310100)) u_s2_g7_p0 (.addr(word_addr[5:0]), .out(u_s2_g7_p0_y));
  lut6_bit_plane #(.INIT(64'h21880a8422803402)) u_s2_g7_p1 (.addr(word_addr[5:0]), .out(u_s2_g7_p1_y));
`endif
  wire u_s2_g8_p0_y, u_s2_g8_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcd0a60d0ed420a05)) u_s2_g8_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g8_p0_y));
  (* keep *) LUT6 #(.INIT(64'h12349b241238b0e0)) u_s2_g8_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g8_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcd0a60d0ed420a05)) u_s2_g8_p0 (.addr(word_addr[5:0]), .out(u_s2_g8_p0_y));
  lut6_bit_plane #(.INIT(64'h12349b241238b0e0)) u_s2_g8_p1 (.addr(word_addr[5:0]), .out(u_s2_g8_p1_y));
`endif
  wire u_s2_g9_p0_y, u_s2_g9_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8540721780614757)) u_s2_g9_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g9_p0_y));
  (* keep *) LUT6 #(.INIT(64'h628c8ce8741e18a8)) u_s2_g9_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g9_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8540721780614757)) u_s2_g9_p0 (.addr(word_addr[5:0]), .out(u_s2_g9_p0_y));
  lut6_bit_plane #(.INIT(64'h628c8ce8741e18a8)) u_s2_g9_p1 (.addr(word_addr[5:0]), .out(u_s2_g9_p1_y));
`endif
  wire u_s2_g10_p0_y, u_s2_g10_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h08146f301204b062)) u_s2_g10_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g10_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc22a8004e4120405)) u_s2_g10_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g10_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h08146f301204b062)) u_s2_g10_p0 (.addr(word_addr[5:0]), .out(u_s2_g10_p0_y));
  lut6_bit_plane #(.INIT(64'hc22a8004e4120405)) u_s2_g10_p1 (.addr(word_addr[5:0]), .out(u_s2_g10_p1_y));
`endif
  wire u_s2_g11_p0_y, u_s2_g11_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h72808808357e0088)) u_s2_g11_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g11_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0d2272470000d503)) u_s2_g11_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g11_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h72808808357e0088)) u_s2_g11_p0 (.addr(word_addr[5:0]), .out(u_s2_g11_p0_y));
  lut6_bit_plane #(.INIT(64'h0d2272470000d503)) u_s2_g11_p1 (.addr(word_addr[5:0]), .out(u_s2_g11_p1_y));
`endif
  wire u_s2_g12_p0_y, u_s2_g12_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h13d49f2d16a9b0f2)) u_s2_g12_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g12_p0_y));
  (* keep *) LUT6 #(.INIT(64'he42b6040a9424f0c)) u_s2_g12_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g12_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h13d49f2d16a9b0f2)) u_s2_g12_p0 (.addr(word_addr[5:0]), .out(u_s2_g12_p0_y));
  lut6_bit_plane #(.INIT(64'he42b6040a9424f0c)) u_s2_g12_p1 (.addr(word_addr[5:0]), .out(u_s2_g12_p1_y));
`endif
  wire u_s2_g13_p0_y, u_s2_g13_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h72a098683d1c08b9)) u_s2_g13_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g13_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8d5363178220d546)) u_s2_g13_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g13_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h72a098683d1c08b9)) u_s2_g13_p0 (.addr(word_addr[5:0]), .out(u_s2_g13_p0_y));
  lut6_bit_plane #(.INIT(64'h8d5363178220d546)) u_s2_g13_p1 (.addr(word_addr[5:0]), .out(u_s2_g13_p1_y));
`endif
  wire u_s2_g14_p0_y, u_s2_g14_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h39140f300224b060)) u_s2_g14_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g14_p0_y));
  (* keep *) LUT6 #(.INIT(64'h808900c4c1020805)) u_s2_g14_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g14_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h39140f300224b060)) u_s2_g14_p0 (.addr(word_addr[5:0]), .out(u_s2_g14_p0_y));
  lut6_bit_plane #(.INIT(64'h808900c4c1020805)) u_s2_g14_p1 (.addr(word_addr[5:0]), .out(u_s2_g14_p1_y));
`endif
  wire u_s2_g15_p0_y, u_s2_g15_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h52880820050e2888)) u_s2_g15_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g15_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8d6177578800c501)) u_s2_g15_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g15_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h52880820050e2888)) u_s2_g15_p0 (.addr(word_addr[5:0]), .out(u_s2_g15_p0_y));
  lut6_bit_plane #(.INIT(64'h8d6177578800c501)) u_s2_g15_p1 (.addr(word_addr[5:0]), .out(u_s2_g15_p1_y));
`endif
  wire u_s2_g16_p0_y, u_s2_g16_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h12940bb03389b0c2)) u_s2_g16_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g16_p0_y));
  (* keep *) LUT6 #(.INIT(64'he52b804e8c540f2d)) u_s2_g16_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g16_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h12940bb03389b0c2)) u_s2_g16_p0 (.addr(word_addr[5:0]), .out(u_s2_g16_p0_y));
  lut6_bit_plane #(.INIT(64'he52b804e8c540f2d)) u_s2_g16_p1 (.addr(word_addr[5:0]), .out(u_s2_g16_p1_y));
`endif
  wire u_s2_g17_p0_y, u_s2_g17_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h724d1828753e1838)) u_s2_g17_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g17_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8d2244178ac1c743)) u_s2_g17_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g17_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h724d1828753e1838)) u_s2_g17_p0 (.addr(word_addr[5:0]), .out(u_s2_g17_p0_y));
  lut6_bit_plane #(.INIT(64'h8d2244178ac1c743)) u_s2_g17_p1 (.addr(word_addr[5:0]), .out(u_s2_g17_p1_y));
`endif
  wire u_s2_g18_p0_y, u_s2_g18_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00a014480d4266d0)) u_s2_g18_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g18_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1e120905c2948108)) u_s2_g18_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g18_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00a014480d4266d0)) u_s2_g18_p0 (.addr(word_addr[5:0]), .out(u_s2_g18_p0_y));
  lut6_bit_plane #(.INIT(64'h1e120905c2948108)) u_s2_g18_p1 (.addr(word_addr[5:0]), .out(u_s2_g18_p1_y));
`endif
  wire u_s2_g19_p0_y, u_s2_g19_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h29c1000e90612601)) u_s2_g19_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g19_p0_y));
  (* keep *) LUT6 #(.INIT(64'h92167a8142180958)) u_s2_g19_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g19_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h29c1000e90612601)) u_s2_g19_p0 (.addr(word_addr[5:0]), .out(u_s2_g19_p0_y));
  lut6_bit_plane #(.INIT(64'h92167a8142180958)) u_s2_g19_p1 (.addr(word_addr[5:0]), .out(u_s2_g19_p1_y));
`endif
  wire u_s2_g20_p0_y, u_s2_g20_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h02101b284228f005)) u_s2_g20_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g20_p0_y));
  (* keep *) LUT6 #(.INIT(64'he48084d024d60600)) u_s2_g20_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g20_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h02101b284228f005)) u_s2_g20_p0 (.addr(word_addr[5:0]), .out(u_s2_g20_p0_y));
  lut6_bit_plane #(.INIT(64'he48084d024d60600)) u_s2_g20_p1 (.addr(word_addr[5:0]), .out(u_s2_g20_p1_y));
`endif
  wire u_s2_g21_p0_y, u_s2_g21_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2a0d1ac8501e10b8)) u_s2_g21_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g21_p0_y));
  (* keep *) LUT6 #(.INIT(64'h9592251582614647)) u_s2_g21_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g21_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2a0d1ac8501e10b8)) u_s2_g21_p0 (.addr(word_addr[5:0]), .out(u_s2_g21_p0_y));
  lut6_bit_plane #(.INIT(64'h9592251582614647)) u_s2_g21_p1 (.addr(word_addr[5:0]), .out(u_s2_g21_p1_y));
`endif
  wire u_s2_g22_p0_y, u_s2_g22_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h92e8820600000001)) u_s2_g22_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g22_p0_y));
  (* keep *) LUT6 #(.INIT(64'h65150430c840ea40)) u_s2_g22_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g22_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h92e8820600000001)) u_s2_g22_p0 (.addr(word_addr[5:0]), .out(u_s2_g22_p0_y));
  lut6_bit_plane #(.INIT(64'h65150430c840ea40)) u_s2_g22_p1 (.addr(word_addr[5:0]), .out(u_s2_g22_p1_y));
`endif
  wire u_s2_g23_p0_y, u_s2_g23_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2c04d14445064c00)) u_s2_g23_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g23_p0_y));
  (* keep *) LUT6 #(.INIT(64'h9220002910000102)) u_s2_g23_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g23_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2c04d14445064c00)) u_s2_g23_p0 (.addr(word_addr[5:0]), .out(u_s2_g23_p0_y));
  lut6_bit_plane #(.INIT(64'h9220002910000102)) u_s2_g23_p1 (.addr(word_addr[5:0]), .out(u_s2_g23_p1_y));
`endif
  wire u_s2_g24_p0_y, u_s2_g24_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h13f4172d0210a2e2)) u_s2_g24_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g24_p0_y));
  (* keep *) LUT6 #(.INIT(64'hec02e0d2a1024c0c)) u_s2_g24_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g24_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h13f4172d0210a2e2)) u_s2_g24_p0 (.addr(word_addr[5:0]), .out(u_s2_g24_p0_y));
  lut6_bit_plane #(.INIT(64'hec02e0d2a1024c0c)) u_s2_g24_p1 (.addr(word_addr[5:0]), .out(u_s2_g24_p1_y));
`endif
  wire u_s2_g25_p0_y, u_s2_g25_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h628b98ec748a18b8)) u_s2_g25_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g25_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0840611381656507)) u_s2_g25_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g25_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h628b98ec748a18b8)) u_s2_g25_p0 (.addr(word_addr[5:0]), .out(u_s2_g25_p0_y));
  lut6_bit_plane #(.INIT(64'h0840611381656507)) u_s2_g25_p1 (.addr(word_addr[5:0]), .out(u_s2_g25_p1_y));
`endif
  wire u_s2_g26_p0_y, u_s2_g26_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'he921441819560f2a)) u_s2_g26_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g26_p0_y));
  (* keep *) LUT6 #(.INIT(64'h049e0a0382295005)) u_s2_g26_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g26_p1_y));
`else
  lut6_bit_plane #(.INIT(64'he921441819560f2a)) u_s2_g26_p0 (.addr(word_addr[5:0]), .out(u_s2_g26_p0_y));
  lut6_bit_plane #(.INIT(64'h049e0a0382295005)) u_s2_g26_p1 (.addr(word_addr[5:0]), .out(u_s2_g26_p1_y));
`endif
  wire u_s2_g27_p0_y, u_s2_g27_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8305953080410600)) u_s2_g27_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g27_p0_y));
  (* keep *) LUT6 #(.INIT(64'h602a2008453c3938)) u_s2_g27_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g27_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8305953080410600)) u_s2_g27_p0 (.addr(word_addr[5:0]), .out(u_s2_g27_p0_y));
  lut6_bit_plane #(.INIT(64'h602a2008453c3938)) u_s2_g27_p1 (.addr(word_addr[5:0]), .out(u_s2_g27_p1_y));
`endif
  wire u_s2_g28_p0_y, u_s2_g28_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h11f40b2d22789122)) u_s2_g28_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g28_p0_y));
  (* keep *) LUT6 #(.INIT(64'hee0ad410cd022e9c)) u_s2_g28_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g28_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h11f40b2d22789122)) u_s2_g28_p0 (.addr(word_addr[5:0]), .out(u_s2_g28_p0_y));
  lut6_bit_plane #(.INIT(64'hee0ad410cd022e9c)) u_s2_g28_p1 (.addr(word_addr[5:0]), .out(u_s2_g28_p1_y));
`endif
  wire u_s2_g29_p0_y, u_s2_g29_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h709298887ede98b8)) u_s2_g29_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g29_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8d64655381214546)) u_s2_g29_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g29_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h709298887ede98b8)) u_s2_g29_p0 (.addr(word_addr[5:0]), .out(u_s2_g29_p0_y));
  lut6_bit_plane #(.INIT(64'h8d64655381214546)) u_s2_g29_p1 (.addr(word_addr[5:0]), .out(u_s2_g29_p1_y));
`endif
  wire u_s2_g30_p0_y, u_s2_g30_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h06900a010235d003)) u_s2_g30_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g30_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc023445079c20d00)) u_s2_g30_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g30_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h06900a010235d003)) u_s2_g30_p0 (.addr(word_addr[5:0]), .out(u_s2_g30_p0_y));
  lut6_bit_plane #(.INIT(64'hc023445079c20d00)) u_s2_g30_p1 (.addr(word_addr[5:0]), .out(u_s2_g30_p1_y));
`endif
  wire u_s2_g31_p0_y, u_s2_g31_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h10aa00885c100b28)) u_s2_g31_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g31_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8d55151602c0c406)) u_s2_g31_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g31_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h10aa00885c100b28)) u_s2_g31_p0 (.addr(word_addr[5:0]), .out(u_s2_g31_p0_y));
  lut6_bit_plane #(.INIT(64'h8d55151602c0c406)) u_s2_g31_p1 (.addr(word_addr[5:0]), .out(u_s2_g31_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h3045033083aca108)) u_s3_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4588e4c06c021601)) u_s3_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h3045033083aca108)) u_s3_g0_p0 (.addr(word_addr[5:0]), .out(u_s3_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h4588e4c06c021601)) u_s3_g0_p1 (.addr(word_addr[5:0]), .out(u_s3_g0_p1_y));
`endif
  wire u_s3_g1_p0_y, u_s3_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h93b0882043011201)) u_s3_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h284744c304b4e092)) u_s3_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h93b0882043011201)) u_s3_g1_p0 (.addr(word_addr[5:0]), .out(u_s3_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h284744c304b4e092)) u_s3_g1_p1 (.addr(word_addr[5:0]), .out(u_s3_g1_p1_y));
`endif
  wire u_s3_g2_p0_y, u_s3_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0b78a38014030013)) u_s3_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb085445881f046ec)) u_s3_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0b78a38014030013)) u_s3_g2_p0 (.addr(word_addr[5:0]), .out(u_s3_g2_p0_y));
  lut6_bit_plane #(.INIT(64'hb085445881f046ec)) u_s3_g2_p1 (.addr(word_addr[5:0]), .out(u_s3_g2_p1_y));
`endif
  wire u_s3_g3_p0_y, u_s3_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2e44d85985140319)) u_s3_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0198238452c14c66)) u_s3_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2e44d85985140319)) u_s3_g3_p0 (.addr(word_addr[5:0]), .out(u_s3_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0198238452c14c66)) u_s3_g3_p1 (.addr(word_addr[5:0]), .out(u_s3_g3_p1_y));
`endif
  wire u_s3_g4_p0_y, u_s3_g4_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc18044cc4d925c97)) u_s3_g4_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g4_p0_y));
  (* keep *) LUT6 #(.INIT(64'h3c7dab33222c8368)) u_s3_g4_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g4_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc18044cc4d925c97)) u_s3_g4_p0 (.addr(word_addr[5:0]), .out(u_s3_g4_p0_y));
  lut6_bit_plane #(.INIT(64'h3c7dab33222c8368)) u_s3_g4_p1 (.addr(word_addr[5:0]), .out(u_s3_g4_p1_y));
`endif
  wire u_s3_g5_p0_y, u_s3_g5_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'had4c36d70622e41e)) u_s3_g5_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g5_p0_y));
  (* keep *) LUT6 #(.INIT(64'h12b2890819dd1ba1)) u_s3_g5_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g5_p1_y));
`else
  lut6_bit_plane #(.INIT(64'had4c36d70622e41e)) u_s3_g5_p0 (.addr(word_addr[5:0]), .out(u_s3_g5_p0_y));
  lut6_bit_plane #(.INIT(64'h12b2890819dd1ba1)) u_s3_g5_p1 (.addr(word_addr[5:0]), .out(u_s3_g5_p1_y));
`endif
  wire u_s3_g6_p0_y, u_s3_g6_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h180da2a2240b8412)) u_s3_g6_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g6_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2182180d4af07108)) u_s3_g6_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g6_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h180da2a2240b8412)) u_s3_g6_p0 (.addr(word_addr[5:0]), .out(u_s3_g6_p0_y));
  lut6_bit_plane #(.INIT(64'h2182180d4af07108)) u_s3_g6_p1 (.addr(word_addr[5:0]), .out(u_s3_g6_p1_y));
`endif
  wire u_s3_g7_p0_y, u_s3_g7_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'he6604c90c9308001)) u_s3_g7_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g7_p0_y));
  (* keep *) LUT6 #(.INIT(64'h009e8005328b40f2)) u_s3_g7_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g7_p1_y));
`else
  lut6_bit_plane #(.INIT(64'he6604c90c9308001)) u_s3_g7_p0 (.addr(word_addr[5:0]), .out(u_s3_g7_p0_y));
  lut6_bit_plane #(.INIT(64'h009e8005328b40f2)) u_s3_g7_p1 (.addr(word_addr[5:0]), .out(u_s3_g7_p1_y));
`endif
  wire u_s3_g8_p0_y, u_s3_g8_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h13d01f2c12bdb0e0)) u_s3_g8_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g8_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc0098040ed420f04)) u_s3_g8_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g8_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h13d01f2c12bdb0e0)) u_s3_g8_p0 (.addr(word_addr[5:0]), .out(u_s3_g8_p0_y));
  lut6_bit_plane #(.INIT(64'hc0098040ed420f04)) u_s3_g8_p1 (.addr(word_addr[5:0]), .out(u_s3_g8_p1_y));
`endif
  wire u_s3_g9_p0_y, u_s3_g9_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h728c8ce8749e08b8)) u_s3_g9_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g9_p0_y));
  (* keep *) LUT6 #(.INIT(64'h057163178b41c745)) u_s3_g9_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g9_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h728c8ce8749e08b8)) u_s3_g9_p0 (.addr(word_addr[5:0]), .out(u_s3_g9_p0_y));
  lut6_bit_plane #(.INIT(64'h057163178b41c745)) u_s3_g9_p1 (.addr(word_addr[5:0]), .out(u_s3_g9_p1_y));
`endif
  wire u_s3_g10_p0_y, u_s3_g10_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h19842f3002248060)) u_s3_g10_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g10_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8003000905000007)) u_s3_g10_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g10_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h19842f3002248060)) u_s3_g10_p0 (.addr(word_addr[5:0]), .out(u_s3_g10_p0_y));
  lut6_bit_plane #(.INIT(64'h8003000905000007)) u_s3_g10_p1 (.addr(word_addr[5:0]), .out(u_s3_g10_p1_y));
`endif
  wire u_s3_g11_p0_y, u_s3_g11_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h92800810766630ca)) u_s3_g11_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g11_p0_y));
  (* keep *) LUT6 #(.INIT(64'h086052070800c101)) u_s3_g11_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g11_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h92800810766630ca)) u_s3_g11_p0 (.addr(word_addr[5:0]), .out(u_s3_g11_p0_y));
  lut6_bit_plane #(.INIT(64'h086052070800c101)) u_s3_g11_p1 (.addr(word_addr[5:0]), .out(u_s3_g11_p1_y));
`endif
  wire u_s3_g12_p0_y, u_s3_g12_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hed0b404069424d0c)) u_s3_g12_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g12_p0_y));
  (* keep *) LUT6 #(.INIT(64'h12549f2912a9b0f2)) u_s3_g12_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g12_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hed0b404069424d0c)) u_s3_g12_p0 (.addr(word_addr[5:0]), .out(u_s3_g12_p0_y));
  lut6_bit_plane #(.INIT(64'h12549f2912a9b0f2)) u_s3_g12_p1 (.addr(word_addr[5:0]), .out(u_s3_g12_p1_y));
`endif
  wire u_s3_g13_p0_y, u_s3_g13_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8d53731782415546)) u_s3_g13_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g13_p0_y));
  (* keep *) LUT6 #(.INIT(64'h52a888c87d1c08a9)) u_s3_g13_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g13_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8d53731782415546)) u_s3_g13_p0 (.addr(word_addr[5:0]), .out(u_s3_g13_p0_y));
  lut6_bit_plane #(.INIT(64'h52a888c87d1c08a9)) u_s3_g13_p1 (.addr(word_addr[5:0]), .out(u_s3_g13_p1_y));
`endif
  wire u_s3_g14_p0_y, u_s3_g14_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc20b008029da0c87)) u_s3_g14_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g14_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0830a62102041060)) u_s3_g14_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g14_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc20b008029da0c87)) u_s3_g14_p0 (.addr(word_addr[5:0]), .out(u_s3_g14_p0_y));
  lut6_bit_plane #(.INIT(64'h0830a62102041060)) u_s3_g14_p1 (.addr(word_addr[5:0]), .out(u_s3_g14_p1_y));
`endif
  wire u_s3_g15_p0_y, u_s3_g15_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h885274d642204400)) u_s3_g15_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g15_p0_y));
  (* keep *) LUT6 #(.INIT(64'h70a400080c5c221a)) u_s3_g15_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g15_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h885274d642204400)) u_s3_g15_p0 (.addr(word_addr[5:0]), .out(u_s3_g15_p0_y));
  lut6_bit_plane #(.INIT(64'h70a400080c5c221a)) u_s3_g15_p1 (.addr(word_addr[5:0]), .out(u_s3_g15_p1_y));
`endif
  wire u_s3_g16_p0_y, u_s3_g16_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'he002a042a5520f1d)) u_s3_g16_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g16_p0_y));
  (* keep *) LUT6 #(.INIT(64'h11944f3952acb060)) u_s3_g16_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g16_p1_y));
`else
  lut6_bit_plane #(.INIT(64'he002a042a5520f1d)) u_s3_g16_p0 (.addr(word_addr[5:0]), .out(u_s3_g16_p0_y));
  lut6_bit_plane #(.INIT(64'h11944f3952acb060)) u_s3_g16_p1 (.addr(word_addr[5:0]), .out(u_s3_g16_p1_y));
`endif
  wire u_s3_g17_p0_y, u_s3_g17_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'had6247158840e743)) u_s3_g17_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g17_p0_y));
  (* keep *) LUT6 #(.INIT(64'h12049888529e1898)) u_s3_g17_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g17_p1_y));
`else
  lut6_bit_plane #(.INIT(64'had6247158840e743)) u_s3_g17_p0 (.addr(word_addr[5:0]), .out(u_s3_g17_p0_y));
  lut6_bit_plane #(.INIT(64'h12049888529e1898)) u_s3_g17_p1 (.addr(word_addr[5:0]), .out(u_s3_g17_p1_y));
`endif
  wire u_s3_g18_p0_y, u_s3_g18_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8828a04021420f16)) u_s3_g18_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g18_p0_y));
  (* keep *) LUT6 #(.INIT(64'h11144f3552989008)) u_s3_g18_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g18_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8828a04021420f16)) u_s3_g18_p0 (.addr(word_addr[5:0]), .out(u_s3_g18_p0_y));
  lut6_bit_plane #(.INIT(64'h11144f3552989008)) u_s3_g18_p1 (.addr(word_addr[5:0]), .out(u_s3_g18_p1_y));
`endif
  wire u_s3_g19_p0_y, u_s3_g19_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h294165148061a701)) u_s3_g19_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g19_p0_y));
  (* keep *) LUT6 #(.INIT(64'h10088088069c0838)) u_s3_g19_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g19_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h294165148061a701)) u_s3_g19_p0 (.addr(word_addr[5:0]), .out(u_s3_g19_p0_y));
  lut6_bit_plane #(.INIT(64'h10088088069c0838)) u_s3_g19_p1 (.addr(word_addr[5:0]), .out(u_s3_g19_p1_y));
`endif
  wire u_s3_g20_p0_y, u_s3_g20_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hed69844780c40d28)) u_s3_g20_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g20_p0_y));
  (* keep *) LUT6 #(.INIT(64'h12145b200408b0c3)) u_s3_g20_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g20_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hed69844780c40d28)) u_s3_g20_p0 (.addr(word_addr[5:0]), .out(u_s3_g20_p0_y));
  lut6_bit_plane #(.INIT(64'h12145b200408b0c3)) u_s3_g20_p1 (.addr(word_addr[5:0]), .out(u_s3_g20_p1_y));
`endif
  wire u_s3_g21_p0_y, u_s3_g21_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8422641682c14743)) u_s3_g21_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g21_p0_y));
  (* keep *) LUT6 #(.INIT(64'h620c18e9653e1818)) u_s3_g21_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g21_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8422641682c14743)) u_s3_g21_p0 (.addr(word_addr[5:0]), .out(u_s3_g21_p0_y));
  lut6_bit_plane #(.INIT(64'h620c18e9653e1818)) u_s3_g21_p1 (.addr(word_addr[5:0]), .out(u_s3_g21_p1_y));
`endif
  wire u_s3_g22_p0_y, u_s3_g22_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h80e01080050244b2)) u_s3_g22_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g22_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0114411dc2849800)) u_s3_g22_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g22_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h80e01080050244b2)) u_s3_g22_p0 (.addr(word_addr[5:0]), .out(u_s3_g22_p0_y));
  lut6_bit_plane #(.INIT(64'h0114411dc2849800)) u_s3_g22_p1 (.addr(word_addr[5:0]), .out(u_s3_g22_p1_y));
`endif
  wire u_s3_g23_p0_y, u_s3_g23_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h294144188141c601)) u_s3_g23_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g23_p0_y));
  (* keep *) LUT6 #(.INIT(64'h12160880641601b8)) u_s3_g23_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g23_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h294144188141c601)) u_s3_g23_p0 (.addr(word_addr[5:0]), .out(u_s3_g23_p0_y));
  lut6_bit_plane #(.INIT(64'h12160880641601b8)) u_s3_g23_p1 (.addr(word_addr[5:0]), .out(u_s3_g23_p1_y));
`endif
  wire u_s3_g24_p0_y, u_s3_g24_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h11f10b29025cc1a3)) u_s3_g24_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g24_p0_y));
  (* keep *) LUT6 #(.INIT(64'hce0ee410fd830e5c)) u_s3_g24_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g24_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h11f10b29025cc1a3)) u_s3_g24_p0 (.addr(word_addr[5:0]), .out(u_s3_g24_p0_y));
  lut6_bit_plane #(.INIT(64'hce0ee410fd830e5c)) u_s3_g24_p1 (.addr(word_addr[5:0]), .out(u_s3_g24_p1_y));
`endif
  wire u_s3_g25_p0_y, u_s3_g25_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h629b9aac76da1838)) u_s3_g25_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g25_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8c60655381214547)) u_s3_g25_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g25_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h629b9aac76da1838)) u_s3_g25_p0 (.addr(word_addr[5:0]), .out(u_s3_g25_p0_y));
  lut6_bit_plane #(.INIT(64'h8c60655381214547)) u_s3_g25_p1 (.addr(word_addr[5:0]), .out(u_s3_g25_p1_y));
`endif
  wire u_s3_g26_p0_y, u_s3_g26_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc40e6082a1020015)) u_s3_g26_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g26_p0_y));
  (* keep *) LUT6 #(.INIT(64'h13001d1c12acb0e8)) u_s3_g26_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g26_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc40e6082a1020015)) u_s3_g26_p0 (.addr(word_addr[5:0]), .out(u_s3_g26_p0_y));
  lut6_bit_plane #(.INIT(64'h13001d1c12acb0e8)) u_s3_g26_p1 (.addr(word_addr[5:0]), .out(u_s3_g26_p1_y));
`endif
  wire u_s3_g27_p0_y, u_s3_g27_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0d4162178160c117)) u_s3_g27_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g27_p0_y));
  (* keep *) LUT6 #(.INIT(64'hd28c8ca0508a02c8)) u_s3_g27_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g27_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0d4162178160c117)) u_s3_g27_p0 (.addr(word_addr[5:0]), .out(u_s3_g27_p0_y));
  lut6_bit_plane #(.INIT(64'hd28c8ca0508a02c8)) u_s3_g27_p1 (.addr(word_addr[5:0]), .out(u_s3_g27_p1_y));
`endif
  wire u_s3_g28_p0_y, u_s3_g28_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h52520224913ff49d)) u_s3_g28_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g28_p0_y));
  (* keep *) LUT6 #(.INIT(64'ha1a5e14028400360)) u_s3_g28_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g28_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h52520224913ff49d)) u_s3_g28_p0 (.addr(word_addr[5:0]), .out(u_s3_g28_p0_y));
  lut6_bit_plane #(.INIT(64'ha1a5e14028400360)) u_s3_g28_p1 (.addr(word_addr[5:0]), .out(u_s3_g28_p1_y));
`endif
  wire u_s3_g29_p0_y, u_s3_g29_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'he00c24c805334018)) u_s3_g29_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g29_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1b31033442c093c0)) u_s3_g29_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g29_p1_y));
`else
  lut6_bit_plane #(.INIT(64'he00c24c805334018)) u_s3_g29_p0 (.addr(word_addr[5:0]), .out(u_s3_g29_p0_y));
  lut6_bit_plane #(.INIT(64'h1b31033442c093c0)) u_s3_g29_p1 (.addr(word_addr[5:0]), .out(u_s3_g29_p1_y));
`endif
  wire u_s3_g30_p0_y, u_s3_g30_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h280409080234e2ca)) u_s3_g30_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g30_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1508e4a65c020c15)) u_s3_g30_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g30_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h280409080234e2ca)) u_s3_g30_p0 (.addr(word_addr[5:0]), .out(u_s3_g30_p0_y));
  lut6_bit_plane #(.INIT(64'h1508e4a65c020c15)) u_s3_g30_p1 (.addr(word_addr[5:0]), .out(u_s3_g30_p1_y));
`endif
  wire u_s3_g31_p0_y, u_s3_g31_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hd0b80920728e1be0)) u_s3_g31_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g31_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0d0074528800801f)) u_s3_g31_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g31_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hd0b80920728e1be0)) u_s3_g31_p0 (.addr(word_addr[5:0]), .out(u_s3_g31_p0_y));
  lut6_bit_plane #(.INIT(64'h0d0074528800801f)) u_s3_g31_p1 (.addr(word_addr[5:0]), .out(u_s3_g31_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h018240ca78924c97)) u_s4_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h78749e3482248068)) u_s4_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h018240ca78924c97)) u_s4_g0_p0 (.addr(word_addr[5:0]), .out(u_s4_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h78749e3482248068)) u_s4_g0_p1 (.addr(word_addr[5:0]), .out(u_s4_g0_p1_y));
`endif
  wire u_s4_g1_p0_y, u_s4_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h205054f35622400c)) u_s4_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h88a0890820801e23)) u_s4_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h205054f35622400c)) u_s4_g1_p0 (.addr(word_addr[5:0]), .out(u_s4_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h88a0890820801e23)) u_s4_g1_p1 (.addr(word_addr[5:0]), .out(u_s4_g1_p1_y));
`endif
  wire u_s4_g2_p0_y, u_s4_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h45a2105d0af4732c)) u_s4_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0a0ca2a2240a8452)) u_s4_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h45a2105d0af4732c)) u_s4_g2_p0 (.addr(word_addr[5:0]), .out(u_s4_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0a0ca2a2240a8452)) u_s4_g2_p1 (.addr(word_addr[5:0]), .out(u_s4_g2_p1_y));
`endif
  wire u_s4_g3_p0_y, u_s4_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1806a001309140b2)) u_s4_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h86504c8049208801)) u_s4_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1806a001309140b2)) u_s4_g3_p0 (.addr(word_addr[5:0]), .out(u_s4_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h86504c8049208801)) u_s4_g3_p1 (.addr(word_addr[5:0]), .out(u_s4_g3_p1_y));
`endif
  wire u_s4_g4_p0_y, u_s4_g4_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h818054cf4c925c95)) u_s4_g4_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g4_p0_y));
  (* keep *) LUT6 #(.INIT(64'h3877ab30a224a328)) u_s4_g4_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g4_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h818054cf4c925c95)) u_s4_g4_p0 (.addr(word_addr[5:0]), .out(u_s4_g4_p0_y));
  lut6_bit_plane #(.INIT(64'h3877ab30a224a328)) u_s4_g4_p1 (.addr(word_addr[5:0]), .out(u_s4_g4_p1_y));
`endif
  wire u_s4_g5_p0_y, u_s4_g5_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2d4d36d70622e01c)) u_s4_g5_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g5_p0_y));
  (* keep *) LUT6 #(.INIT(64'h82b08928a1cd1ba1)) u_s4_g5_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g5_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2d4d36d70622e01c)) u_s4_g5_p0 (.addr(word_addr[5:0]), .out(u_s4_g5_p0_y));
  lut6_bit_plane #(.INIT(64'h82b08928a1cd1ba1)) u_s4_g5_p1 (.addr(word_addr[5:0]), .out(u_s4_g5_p1_y));
`endif
  wire u_s4_g6_p0_y, u_s4_g6_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h82c58a00130ae452)) u_s4_g6_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g6_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4d0a54d308e01228)) u_s4_g6_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g6_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h82c58a00130ae452)) u_s4_g6_p0 (.addr(word_addr[5:0]), .out(u_s4_g6_p0_y));
  lut6_bit_plane #(.INIT(64'h4d0a54d308e01228)) u_s4_g6_p1 (.addr(word_addr[5:0]), .out(u_s4_g6_p1_y));
`endif
  wire u_s4_g7_p0_y, u_s4_g7_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'ha0780af0cb040001)) u_s4_g7_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g7_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0286000214cbe47a)) u_s4_g7_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g7_p1_y));
`else
  lut6_bit_plane #(.INIT(64'ha0780af0cb040001)) u_s4_g7_p0 (.addr(word_addr[5:0]), .out(u_s4_g7_p0_y));
  lut6_bit_plane #(.INIT(64'h0286000214cbe47a)) u_s4_g7_p1 (.addr(word_addr[5:0]), .out(u_s4_g7_p1_y));
`endif
  wire u_s4_g8_p0_y, u_s4_g8_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc508e0424d030b14)) u_s4_g8_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g8_p0_y));
  (* keep *) LUT6 #(.INIT(64'h12541b2912bcb0ea)) u_s4_g8_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g8_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc508e0424d030b14)) u_s4_g8_p0 (.addr(word_addr[5:0]), .out(u_s4_g8_p0_y));
  lut6_bit_plane #(.INIT(64'h12541b2912bcb0ea)) u_s4_g8_p1 (.addr(word_addr[5:0]), .out(u_s4_g8_p1_y));
`endif
  wire u_s4_g9_p0_y, u_s4_g9_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2d6373578841e747)) u_s4_g9_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g9_p0_y));
  (* keep *) LUT6 #(.INIT(64'h528888a874ae18b8)) u_s4_g9_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g9_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2d6373578841e747)) u_s4_g9_p0 (.addr(word_addr[5:0]), .out(u_s4_g9_p0_y));
  lut6_bit_plane #(.INIT(64'h528888a874ae18b8)) u_s4_g9_p1 (.addr(word_addr[5:0]), .out(u_s4_g9_p1_y));
`endif
  wire u_s4_g10_p0_y, u_s4_g10_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6241501819004d0e)) u_s4_g10_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g10_p0_y));
  (* keep *) LUT6 #(.INIT(64'h18b42a22a4809060)) u_s4_g10_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g10_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6241501819004d0e)) u_s4_g10_p0 (.addr(word_addr[5:0]), .out(u_s4_g10_p0_y));
  lut6_bit_plane #(.INIT(64'h18b42a22a4809060)) u_s4_g10_p1 (.addr(word_addr[5:0]), .out(u_s4_g10_p1_y));
`endif
  wire u_s4_g11_p0_y, u_s4_g11_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h884816b180a14004)) u_s4_g11_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g11_p0_y));
  (* keep *) LUT6 #(.INIT(64'h40a228000c44bd2a)) u_s4_g11_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g11_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h884816b180a14004)) u_s4_g11_p0 (.addr(word_addr[5:0]), .out(u_s4_g11_p0_y));
  lut6_bit_plane #(.INIT(64'h40a228000c44bd2a)) u_s4_g11_p1 (.addr(word_addr[5:0]), .out(u_s4_g11_p1_y));
`endif
  wire u_s4_g12_p0_y, u_s4_g12_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1294972616a990f0)) u_s4_g12_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g12_p0_y));
  (* keep *) LUT6 #(.INIT(64'hed0b4040a9400d04)) u_s4_g12_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g12_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1294972616a990f0)) u_s4_g12_p0 (.addr(word_addr[5:0]), .out(u_s4_g12_p0_y));
  lut6_bit_plane #(.INIT(64'hed0b4040a9400d04)) u_s4_g12_p1 (.addr(word_addr[5:0]), .out(u_s4_g12_p1_y));
`endif
  wire u_s4_g13_p0_y, u_s4_g13_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h62888cc87c1e1829)) u_s4_g13_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g13_p0_y));
  (* keep *) LUT6 #(.INIT(64'h085163178361c744)) u_s4_g13_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g13_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h62888cc87c1e1829)) u_s4_g13_p0 (.addr(word_addr[5:0]), .out(u_s4_g13_p0_y));
  lut6_bit_plane #(.INIT(64'h085163178361c744)) u_s4_g13_p1 (.addr(word_addr[5:0]), .out(u_s4_g13_p1_y));
`endif
  wire u_s4_g14_p0_y, u_s4_g14_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h19340f3010a492e0)) u_s4_g14_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g14_p0_y));
  (* keep *) LUT6 #(.INIT(64'h800b00c5e9020915)) u_s4_g14_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g14_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h19340f3010a492e0)) u_s4_g14_p0 (.addr(word_addr[5:0]), .out(u_s4_g14_p0_y));
  lut6_bit_plane #(.INIT(64'h800b00c5e9020915)) u_s4_g14_p1 (.addr(word_addr[5:0]), .out(u_s4_g14_p1_y));
`endif
  wire u_s4_g15_p0_y, u_s4_g15_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5280880835932808)) u_s4_g15_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g15_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8c7373d70020c501)) u_s4_g15_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g15_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5280880835932808)) u_s4_g15_p0 (.addr(word_addr[5:0]), .out(u_s4_g15_p0_y));
  lut6_bit_plane #(.INIT(64'h8c7373d70020c501)) u_s4_g15_p1 (.addr(word_addr[5:0]), .out(u_s4_g15_p1_y));
`endif
  wire u_s4_g16_p0_y, u_s4_g16_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h92900a0008080081)) u_s4_g16_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g16_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2c090045c1820120)) u_s4_g16_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g16_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h92900a0008080081)) u_s4_g16_p0 (.addr(word_addr[5:0]), .out(u_s4_g16_p0_y));
  lut6_bit_plane #(.INIT(64'h2c090045c1820120)) u_s4_g16_p1 (.addr(word_addr[5:0]), .out(u_s4_g16_p1_y));
`endif
  wire u_s4_g17_p0_y, u_s4_g17_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h48081cc0601c2808)) u_s4_g17_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g17_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0132600280419705)) u_s4_g17_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g17_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h48081cc0601c2808)) u_s4_g17_p0 (.addr(word_addr[5:0]), .out(u_s4_g17_p0_y));
  lut6_bit_plane #(.INIT(64'h0132600280419705)) u_s4_g17_p1 (.addr(word_addr[5:0]), .out(u_s4_g17_p1_y));
`endif
  wire u_s4_g18_p0_y, u_s4_g18_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h02104b1112a5b000)) u_s4_g18_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g18_p0_y));
  (* keep *) LUT6 #(.INIT(64'he82b0042a8424d24)) u_s4_g18_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g18_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h02104b1112a5b000)) u_s4_g18_p0 (.addr(word_addr[5:0]), .out(u_s4_g18_p0_y));
  lut6_bit_plane #(.INIT(64'he82b0042a8424d24)) u_s4_g18_p1 (.addr(word_addr[5:0]), .out(u_s4_g18_p1_y));
`endif
  wire u_s4_g19_p0_y, u_s4_g19_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h72069ac864920838)) u_s4_g19_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g19_p0_y));
  (* keep *) LUT6 #(.INIT(64'h082000168140c641)) u_s4_g19_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g19_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h72069ac864920838)) u_s4_g19_p0 (.addr(word_addr[5:0]), .out(u_s4_g19_p0_y));
  lut6_bit_plane #(.INIT(64'h082000168140c641)) u_s4_g19_p1 (.addr(word_addr[5:0]), .out(u_s4_g19_p1_y));
`endif
  wire u_s4_g20_p0_y, u_s4_g20_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hed2ba04684420f0d)) u_s4_g20_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g20_p0_y));
  (* keep *) LUT6 #(.INIT(64'h12141b3912a8f0c2)) u_s4_g20_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g20_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hed2ba04684420f0d)) u_s4_g20_p0 (.addr(word_addr[5:0]), .out(u_s4_g20_p0_y));
  lut6_bit_plane #(.INIT(64'h12141b3912a8f0c2)) u_s4_g20_p1 (.addr(word_addr[5:0]), .out(u_s4_g20_p1_y));
`endif
  wire u_s4_g21_p0_y, u_s4_g21_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h852267178a41c743)) u_s4_g21_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g21_p0_y));
  (* keep *) LUT6 #(.INIT(64'h520c98e8753e08b8)) u_s4_g21_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g21_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h852267178a41c743)) u_s4_g21_p0 (.addr(word_addr[5:0]), .out(u_s4_g21_p0_y));
  lut6_bit_plane #(.INIT(64'h520c98e8753e08b8)) u_s4_g21_p1 (.addr(word_addr[5:0]), .out(u_s4_g21_p1_y));
`endif
  wire u_s4_g22_p0_y, u_s4_g22_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0808a04021024e16)) u_s4_g22_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g22_p0_y));
  (* keep *) LUT6 #(.INIT(64'h12104d1d12bc9029)) u_s4_g22_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g22_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0808a04021024e16)) u_s4_g22_p0 (.addr(word_addr[5:0]), .out(u_s4_g22_p0_y));
  lut6_bit_plane #(.INIT(64'h12104d1d12bc9029)) u_s4_g22_p1 (.addr(word_addr[5:0]), .out(u_s4_g22_p1_y));
`endif
  wire u_s4_g23_p0_y, u_s4_g23_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h056124138041e703)) u_s4_g23_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g23_p0_y));
  (* keep *) LUT6 #(.INIT(64'h100c9880448e0818)) u_s4_g23_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g23_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h056124138041e703)) u_s4_g23_p0 (.addr(word_addr[5:0]), .out(u_s4_g23_p0_y));
  lut6_bit_plane #(.INIT(64'h100c9880448e0818)) u_s4_g23_p1 (.addr(word_addr[5:0]), .out(u_s4_g23_p1_y));
`endif
  wire u_s4_g24_p0_y, u_s4_g24_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcc0be4d0fd420f1c)) u_s4_g24_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g24_p0_y));
  (* keep *) LUT6 #(.INIT(64'h10f01b2d02b8f0a3)) u_s4_g24_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g24_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcc0be4d0fd420f1c)) u_s4_g24_p0 (.addr(word_addr[5:0]), .out(u_s4_g24_p0_y));
  lut6_bit_plane #(.INIT(64'h10f01b2d02b8f0a3)) u_s4_g24_p1 (.addr(word_addr[5:0]), .out(u_s4_g24_p1_y));
`endif
  wire u_s4_g25_p0_y, u_s4_g25_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8d44271780216547)) u_s4_g25_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g25_p0_y));
  (* keep *) LUT6 #(.INIT(64'h609a98287e9e1838)) u_s4_g25_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g25_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8d44271780216547)) u_s4_g25_p0 (.addr(word_addr[5:0]), .out(u_s4_g25_p0_y));
  lut6_bit_plane #(.INIT(64'h609a98287e9e1838)) u_s4_g25_p1 (.addr(word_addr[5:0]), .out(u_s4_g25_p1_y));
`endif
  wire u_s4_g26_p0_y, u_s4_g26_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h80014410d8480d45)) u_s4_g26_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g26_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2f001309009402a0)) u_s4_g26_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g26_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h80014410d8480d45)) u_s4_g26_p0 (.addr(word_addr[5:0]), .out(u_s4_g26_p0_y));
  lut6_bit_plane #(.INIT(64'h2f001309009402a0)) u_s4_g26_p1 (.addr(word_addr[5:0]), .out(u_s4_g26_p1_y));
`endif
  wire u_s4_g27_p0_y, u_s4_g27_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0840365000000004)) u_s4_g27_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g27_p0_y));
  (* keep *) LUT6 #(.INIT(64'h00aa000810c81a60)) u_s4_g27_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g27_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0840365000000004)) u_s4_g27_p0 (.addr(word_addr[5:0]), .out(u_s4_g27_p0_y));
  lut6_bit_plane #(.INIT(64'h00aa000810c81a60)) u_s4_g27_p1 (.addr(word_addr[5:0]), .out(u_s4_g27_p1_y));
`endif
  wire u_s4_g28_p0_y, u_s4_g28_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h11e5ab0d22100322)) u_s4_g28_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g28_p0_y));
  (* keep *) LUT6 #(.INIT(64'hee0a4490d94a3c9d)) u_s4_g28_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g28_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h11e5ab0d22100322)) u_s4_g28_p0 (.addr(word_addr[5:0]), .out(u_s4_g28_p0_y));
  lut6_bit_plane #(.INIT(64'hee0a4490d94a3c9d)) u_s4_g28_p1 (.addr(word_addr[5:0]), .out(u_s4_g28_p1_y));
`endif
  wire u_s4_g29_p0_y, u_s4_g29_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h72b39a2c7cda9a31)) u_s4_g29_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g29_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8c4c2553012564c6)) u_s4_g29_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g29_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h72b39a2c7cda9a31)) u_s4_g29_p0 (.addr(word_addr[5:0]), .out(u_s4_g29_p0_y));
  lut6_bit_plane #(.INIT(64'h8c4c2553012564c6)) u_s4_g29_p1 (.addr(word_addr[5:0]), .out(u_s4_g29_p1_y));
`endif
  wire u_s4_g30_p0_y, u_s4_g30_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2a042a0803b4026a)) u_s4_g30_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g30_p0_y));
  (* keep *) LUT6 #(.INIT(64'h112844b2584a0c85)) u_s4_g30_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g30_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2a042a0803b4026a)) u_s4_g30_p0 (.addr(word_addr[5:0]), .out(u_s4_g30_p0_y));
  lut6_bit_plane #(.INIT(64'h112844b2584a0c85)) u_s4_g30_p1 (.addr(word_addr[5:0]), .out(u_s4_g30_p1_y));
`endif
  wire u_s4_g31_p0_y, u_s4_g31_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h10bb002050a81ba0)) u_s4_g31_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g31_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0d4434560111440e)) u_s4_g31_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g31_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h10bb002050a81ba0)) u_s4_g31_p0 (.addr(word_addr[5:0]), .out(u_s4_g31_p0_y));
  lut6_bit_plane #(.INIT(64'h0d4434560111440e)) u_s4_g31_p1 (.addr(word_addr[5:0]), .out(u_s4_g31_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h287f1b110224a32a)) u_s5_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h808044c405435c55)) u_s5_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h287f1b110224a32a)) u_s5_g0_p0 (.addr(word_addr[5:0]), .out(u_s5_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h808044c405435c55)) u_s5_g0_p1 (.addr(word_addr[5:0]), .out(u_s5_g0_p1_y));
`endif
  wire u_s5_g1_p0_y, u_s5_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h02b28800249d13b1)) u_s5_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6d4824f00a20e406)) u_s5_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h02b28800249d13b1)) u_s5_g1_p0 (.addr(word_addr[5:0]), .out(u_s5_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h6d4824f00a20e406)) u_s5_g1_p1 (.addr(word_addr[5:0]), .out(u_s5_g1_p1_y));
`endif
  wire u_s5_g2_p0_y, u_s5_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5405a48084820a50)) u_s5_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2312090c0234e088)) u_s5_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5405a48084820a50)) u_s5_g2_p0 (.addr(word_addr[5:0]), .out(u_s5_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h2312090c0234e088)) u_s5_g2_p1 (.addr(word_addr[5:0]), .out(u_s5_g2_p1_y));
`endif
  wire u_s5_g3_p0_y, u_s5_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h052304008800a10f)) u_s5_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h004c100126960080)) u_s5_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h052304008800a10f)) u_s5_g3_p0 (.addr(word_addr[5:0]), .out(u_s5_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h004c100126960080)) u_s5_g3_p1 (.addr(word_addr[5:0]), .out(u_s5_g3_p1_y));
`endif
  wire u_s5_g4_p0_y, u_s5_g4_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h858240cd5d935d85)) u_s5_g4_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g4_p0_y));
  (* keep *) LUT6 #(.INIT(64'h3a3daf208204a260)) u_s5_g4_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g4_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h858240cd5d935d85)) u_s5_g4_p0 (.addr(word_addr[5:0]), .out(u_s5_g4_p0_y));
  lut6_bit_plane #(.INIT(64'h3a3daf208204a260)) u_s5_g4_p1 (.addr(word_addr[5:0]), .out(u_s5_g4_p1_y));
`endif
  wire u_s5_g5_p0_y, u_s5_g5_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h855836d31e31e44a)) u_s5_g5_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g5_p0_y));
  (* keep *) LUT6 #(.INIT(64'h02a0890821c41aa0)) u_s5_g5_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g5_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h855836d31e31e44a)) u_s5_g5_p0 (.addr(word_addr[5:0]), .out(u_s5_g5_p0_y));
  lut6_bit_plane #(.INIT(64'h02a0890821c41aa0)) u_s5_g5_p1 (.addr(word_addr[5:0]), .out(u_s5_g5_p1_y));
`endif
  wire u_s5_g6_p0_y, u_s5_g6_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h104010ab84028033)) u_s5_g6_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g6_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc29a000063010204)) u_s5_g6_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g6_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h104010ab84028033)) u_s5_g6_p0 (.addr(word_addr[5:0]), .out(u_s5_g6_p0_y));
  lut6_bit_plane #(.INIT(64'hc29a000063010204)) u_s5_g6_p1 (.addr(word_addr[5:0]), .out(u_s5_g6_p1_y));
`endif
  wire u_s5_g7_p0_y, u_s5_g7_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2188888884100213)) u_s5_g7_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g7_p0_y));
  (* keep *) LUT6 #(.INIT(64'h9871447040034900)) u_s5_g7_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g7_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2188888884100213)) u_s5_g7_p0 (.addr(word_addr[5:0]), .out(u_s5_g7_p0_y));
  lut6_bit_plane #(.INIT(64'h9871447040034900)) u_s5_g7_p1 (.addr(word_addr[5:0]), .out(u_s5_g7_p1_y));
`endif
  wire u_s5_g8_p0_y, u_s5_g8_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'he00b800009030304)) u_s5_g8_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g8_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1004022030b894e0)) u_s5_g8_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g8_p1_y));
`else
  lut6_bit_plane #(.INIT(64'he00b800009030304)) u_s5_g8_p0 (.addr(word_addr[5:0]), .out(u_s5_g8_p0_y));
  lut6_bit_plane #(.INIT(64'h1004022030b894e0)) u_s5_g8_p1 (.addr(word_addr[5:0]), .out(u_s5_g8_p1_y));
`endif
  wire u_s5_g9_p0_y, u_s5_g9_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8c6553078101c300)) u_s5_g9_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g9_p0_y));
  (* keep *) LUT6 #(.INIT(64'h508808a836ae3888)) u_s5_g9_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g9_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8c6553078101c300)) u_s5_g9_p0 (.addr(word_addr[5:0]), .out(u_s5_g9_p0_y));
  lut6_bit_plane #(.INIT(64'h508808a836ae3888)) u_s5_g9_p1 (.addr(word_addr[5:0]), .out(u_s5_g9_p1_y));
`endif
  wire u_s5_g10_p0_y, u_s5_g10_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h808800c6e0820005)) u_s5_g10_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g10_p0_y));
  (* keep *) LUT6 #(.INIT(64'h29504c301a25e262)) u_s5_g10_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g10_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h808800c6e0820005)) u_s5_g10_p0 (.addr(word_addr[5:0]), .out(u_s5_g10_p0_y));
  lut6_bit_plane #(.INIT(64'h29504c301a25e262)) u_s5_g10_p1 (.addr(word_addr[5:0]), .out(u_s5_g10_p1_y));
`endif
  wire u_s5_g11_p0_y, u_s5_g11_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0d6262460800dd02)) u_s5_g11_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g11_p0_y));
  (* keep *) LUT6 #(.INIT(64'h12881838a11902d0)) u_s5_g11_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g11_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0d6262460800dd02)) u_s5_g11_p0 (.addr(word_addr[5:0]), .out(u_s5_g11_p0_y));
  lut6_bit_plane #(.INIT(64'h12881838a11902d0)) u_s5_g11_p1 (.addr(word_addr[5:0]), .out(u_s5_g11_p1_y));
`endif
  wire u_s5_g12_p0_y, u_s5_g12_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h18348f249089b060)) u_s5_g12_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g12_p0_y));
  (* keep *) LUT6 #(.INIT(64'h830000c069524d86)) u_s5_g12_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g12_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h18348f249089b060)) u_s5_g12_p0 (.addr(word_addr[5:0]), .out(u_s5_g12_p0_y));
  lut6_bit_plane #(.INIT(64'h830000c069524d86)) u_s5_g12_p1 (.addr(word_addr[5:0]), .out(u_s5_g12_p1_y));
`endif
  wire u_s5_g13_p0_y, u_s5_g13_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h408808286f1e38aa)) u_s5_g13_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g13_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0843535780a1c354)) u_s5_g13_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g13_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h408808286f1e38aa)) u_s5_g13_p0 (.addr(word_addr[5:0]), .out(u_s5_g13_p0_y));
  lut6_bit_plane #(.INIT(64'h0843535780a1c354)) u_s5_g13_p1 (.addr(word_addr[5:0]), .out(u_s5_g13_p1_y));
`endif
  wire u_s5_g14_p0_y, u_s5_g14_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h466d828505020601)) u_s5_g14_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g14_p0_y));
  (* keep *) LUT6 #(.INIT(64'h009055721a0198e0)) u_s5_g14_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g14_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h466d828505020601)) u_s5_g14_p0 (.addr(word_addr[5:0]), .out(u_s5_g14_p0_y));
  lut6_bit_plane #(.INIT(64'h009055721a0198e0)) u_s5_g14_p1 (.addr(word_addr[5:0]), .out(u_s5_g14_p1_y));
`endif
  wire u_s5_g15_p0_y, u_s5_g15_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0722c44580000301)) u_s5_g15_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g15_p0_y));
  (* keep *) LUT6 #(.INIT(64'h105d0020138e28ac)) u_s5_g15_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g15_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0722c44580000301)) u_s5_g15_p0 (.addr(word_addr[5:0]), .out(u_s5_g15_p0_y));
  lut6_bit_plane #(.INIT(64'h105d0020138e28ac)) u_s5_g15_p1 (.addr(word_addr[5:0]), .out(u_s5_g15_p1_y));
`endif
  wire u_s5_g16_p0_y, u_s5_g16_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h12500f3952acb0c1)) u_s5_g16_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g16_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc92b80c2ad430f14)) u_s5_g16_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g16_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h12500f3952acb0c1)) u_s5_g16_p0 (.addr(word_addr[5:0]), .out(u_s5_g16_p0_y));
  lut6_bit_plane #(.INIT(64'hc92b80c2ad430f14)) u_s5_g16_p1 (.addr(word_addr[5:0]), .out(u_s5_g16_p1_y));
`endif
  wire u_s5_g17_p0_y, u_s5_g17_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h120c98e874be08b8)) u_s5_g17_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g17_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8d6364178a41e743)) u_s5_g17_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g17_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h120c98e874be08b8)) u_s5_g17_p0 (.addr(word_addr[5:0]), .out(u_s5_g17_p0_y));
  lut6_bit_plane #(.INIT(64'h8d6364178a41e743)) u_s5_g17_p1 (.addr(word_addr[5:0]), .out(u_s5_g17_p1_y));
`endif
  wire u_s5_g18_p0_y, u_s5_g18_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0505450482859008)) u_s5_g18_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g18_p0_y));
  (* keep *) LUT6 #(.INIT(64'h92e20090210a4681)) u_s5_g18_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g18_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0505450482859008)) u_s5_g18_p0 (.addr(word_addr[5:0]), .out(u_s5_g18_p0_y));
  lut6_bit_plane #(.INIT(64'h92e20090210a4681)) u_s5_g18_p1 (.addr(word_addr[5:0]), .out(u_s5_g18_p1_y));
`endif
  wire u_s5_g19_p0_y, u_s5_g19_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8020028142080258)) u_s5_g19_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g19_p0_y));
  (* keep *) LUT6 #(.INIT(64'h49c011160c612c20)) u_s5_g19_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g19_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8020028142080258)) u_s5_g19_p0 (.addr(word_addr[5:0]), .out(u_s5_g19_p0_y));
  lut6_bit_plane #(.INIT(64'h49c011160c612c20)) u_s5_g19_p1 (.addr(word_addr[5:0]), .out(u_s5_g19_p1_y));
`endif
  wire u_s5_g20_p0_y, u_s5_g20_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0538c4449e649c88)) u_s5_g20_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g20_p0_y));
  (* keep *) LUT6 #(.INIT(64'h120020b161900316)) u_s5_g20_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g20_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0538c4449e649c88)) u_s5_g20_p0 (.addr(word_addr[5:0]), .out(u_s5_g20_p0_y));
  lut6_bit_plane #(.INIT(64'h120020b161900316)) u_s5_g20_p1 (.addr(word_addr[5:0]), .out(u_s5_g20_p1_y));
`endif
  wire u_s5_g21_p0_y, u_s5_g21_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h06000400400500c8)) u_s5_g21_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g21_p0_y));
  (* keep *) LUT6 #(.INIT(64'h7142502d03c08810)) u_s5_g21_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g21_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h06000400400500c8)) u_s5_g21_p0 (.addr(word_addr[5:0]), .out(u_s5_g21_p0_y));
  lut6_bit_plane #(.INIT(64'h7142502d03c08810)) u_s5_g21_p1 (.addr(word_addr[5:0]), .out(u_s5_g21_p1_y));
`endif
  wire u_s5_g22_p0_y, u_s5_g22_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h01a0441b400442c8)) u_s5_g22_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g22_p0_y));
  (* keep *) LUT6 #(.INIT(64'h04038204a0000116)) u_s5_g22_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g22_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h01a0441b400442c8)) u_s5_g22_p0 (.addr(word_addr[5:0]), .out(u_s5_g22_p0_y));
  lut6_bit_plane #(.INIT(64'h04038204a0000116)) u_s5_g22_p1 (.addr(word_addr[5:0]), .out(u_s5_g22_p1_y));
`endif
  wire u_s5_g23_p0_y, u_s5_g23_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0442104004914002)) u_s5_g23_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g23_p0_y));
  (* keep *) LUT6 #(.INIT(64'h22390224422c8200)) u_s5_g23_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g23_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0442104004914002)) u_s5_g23_p0 (.addr(word_addr[5:0]), .out(u_s5_g23_p0_y));
  lut6_bit_plane #(.INIT(64'h22390224422c8200)) u_s5_g23_p1 (.addr(word_addr[5:0]), .out(u_s5_g23_p1_y));
`endif
  wire u_s5_g24_p0_y, u_s5_g24_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hac72aa42a0040304)) u_s5_g24_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g24_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1180553c58b89ce3)) u_s5_g24_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g24_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hac72aa42a0040304)) u_s5_g24_p0 (.addr(word_addr[5:0]), .out(u_s5_g24_p0_y));
  lut6_bit_plane #(.INIT(64'h1180553c58b89ce3)) u_s5_g24_p1 (.addr(word_addr[5:0]), .out(u_s5_g24_p1_y));
`endif
  wire u_s5_g25_p0_y, u_s5_g25_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h80b06915814033f2)) u_s5_g25_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g25_p0_y));
  (* keep *) LUT6 #(.INIT(64'h444694c05a83c40c)) u_s5_g25_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g25_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h80b06915814033f2)) u_s5_g25_p0 (.addr(word_addr[5:0]), .out(u_s5_g25_p0_y));
  lut6_bit_plane #(.INIT(64'h444694c05a83c40c)) u_s5_g25_p1 (.addr(word_addr[5:0]), .out(u_s5_g25_p1_y));
`endif
  wire u_s5_g26_p0_y, u_s5_g26_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0098110d0235a081)) u_s5_g26_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g26_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8001e41071420d40)) u_s5_g26_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g26_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0098110d0235a081)) u_s5_g26_p0 (.addr(word_addr[5:0]), .out(u_s5_g26_p0_y));
  lut6_bit_plane #(.INIT(64'h8001e41071420d40)) u_s5_g26_p1 (.addr(word_addr[5:0]), .out(u_s5_g26_p1_y));
`endif
  wire u_s5_g27_p0_y, u_s5_g27_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h40aa002855181a28)) u_s5_g27_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g27_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0d410c1080000402)) u_s5_g27_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g27_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h40aa002855181a28)) u_s5_g27_p0 (.addr(word_addr[5:0]), .out(u_s5_g27_p0_y));
  lut6_bit_plane #(.INIT(64'h0d410c1080000402)) u_s5_g27_p1 (.addr(word_addr[5:0]), .out(u_s5_g27_p1_y));
`endif
  wire u_s5_g28_p0_y, u_s5_g28_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2829c44068400e02)) u_s5_g28_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g28_p0_y));
  (* keep *) LUT6 #(.INIT(64'h50500a00801df00d)) u_s5_g28_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g28_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2829c44068400e02)) u_s5_g28_p0 (.addr(word_addr[5:0]), .out(u_s5_g28_p0_y));
  lut6_bit_plane #(.INIT(64'h50500a00801df00d)) u_s5_g28_p1 (.addr(word_addr[5:0]), .out(u_s5_g28_p1_y));
`endif
  wire u_s5_g29_p0_y, u_s5_g29_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h13518347886186c6)) u_s5_g29_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g29_p0_y));
  (* keep *) LUT6 #(.INIT(64'ha08c200825161130)) u_s5_g29_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g29_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h13518347886186c6)) u_s5_g29_p0 (.addr(word_addr[5:0]), .out(u_s5_g29_p0_y));
  lut6_bit_plane #(.INIT(64'ha08c200825161130)) u_s5_g29_p1 (.addr(word_addr[5:0]), .out(u_s5_g29_p1_y));
`endif
  wire u_s5_g30_p0_y, u_s5_g30_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1b901b2d12bdb2a0)) u_s5_g30_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g30_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc02b6450ed420d05)) u_s5_g30_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g30_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1b901b2d12bdb2a0)) u_s5_g30_p0 (.addr(word_addr[5:0]), .out(u_s5_g30_p0_y));
  lut6_bit_plane #(.INIT(64'hc02b6450ed420d05)) u_s5_g30_p1 (.addr(word_addr[5:0]), .out(u_s5_g30_p1_y));
`endif
  wire u_s5_g31_p0_y, u_s5_g31_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h52888808759e0ab8)) u_s5_g31_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g31_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0d5143178a01c507)) u_s5_g31_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g31_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h52888808759e0ab8)) u_s5_g31_p0 (.addr(word_addr[5:0]), .out(u_s5_g31_p0_y));
  lut6_bit_plane #(.INIT(64'h0d5143178a01c507)) u_s5_g31_p1 (.addr(word_addr[5:0]), .out(u_s5_g31_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hc286e08420020e95)) u_s6_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2c58091312b4a128)) u_s6_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc286e08420020e95)) u_s6_g0_p0 (.addr(word_addr[5:0]), .out(u_s6_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h2c58091312b4a128)) u_s6_g0_p1 (.addr(word_addr[5:0]), .out(u_s6_g0_p1_y));
`endif
  wire u_s6_g1_p0_y, u_s6_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4d4954e14300a402)) u_s6_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h02928900349f1af1)) u_s6_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4d4954e14300a402)) u_s6_g1_p0 (.addr(word_addr[5:0]), .out(u_s6_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h02928900349f1af1)) u_s6_g1_p1 (.addr(word_addr[5:0]), .out(u_s6_g1_p1_y));
`endif
  wire u_s6_g2_p0_y, u_s6_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h24044088a9805a16)) u_s6_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0a78110400308181)) u_s6_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h24044088a9805a16)) u_s6_g2_p0 (.addr(word_addr[5:0]), .out(u_s6_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0a78110400308181)) u_s6_g2_p1 (.addr(word_addr[5:0]), .out(u_s6_g2_p1_y));
`endif
  wire u_s6_g3_p0_y, u_s6_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h805122a0c0218004)) u_s6_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0a869004241c1200)) u_s6_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h805122a0c0218004)) u_s6_g3_p0 (.addr(word_addr[5:0]), .out(u_s6_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0a869004241c1200)) u_s6_g3_p1 (.addr(word_addr[5:0]), .out(u_s6_g3_p1_y));
`endif
  wire u_s6_g4_p0_y, u_s6_g4_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hec250474a3e4836c)) u_s6_g4_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g4_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0298438a0c1b0493)) u_s6_g4_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g4_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hec250474a3e4836c)) u_s6_g4_p0 (.addr(word_addr[5:0]), .out(u_s6_g4_p0_y));
  lut6_bit_plane #(.INIT(64'h0298438a0c1b0493)) u_s6_g4_p1 (.addr(word_addr[5:0]), .out(u_s6_g4_p1_y));
`endif
  wire u_s6_g5_p0_y, u_s6_g5_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hd1b8212092c11e63)) u_s6_g5_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g5_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2e4458db6532a018)) u_s6_g5_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g5_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hd1b8212092c11e63)) u_s6_g5_p0 (.addr(word_addr[5:0]), .out(u_s6_g5_p0_y));
  lut6_bit_plane #(.INIT(64'h2e4458db6532a018)) u_s6_g5_p1 (.addr(word_addr[5:0]), .out(u_s6_g5_p1_y));
`endif
  wire u_s6_g6_p0_y, u_s6_g6_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1004a282950b8453)) u_s6_g6_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g6_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc932180c027071ac)) u_s6_g6_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g6_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1004a282950b8453)) u_s6_g6_p0 (.addr(word_addr[5:0]), .out(u_s6_g6_p0_y));
  lut6_bit_plane #(.INIT(64'hc932180c027071ac)) u_s6_g6_p1 (.addr(word_addr[5:0]), .out(u_s6_g6_p1_y));
`endif
  wire u_s6_g7_p0_y, u_s6_g7_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h9560528089208105)) u_s6_g7_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g7_p0_y));
  (* keep *) LUT6 #(.INIT(64'h688c8520349e74f2)) u_s6_g7_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g7_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h9560528089208105)) u_s6_g7_p0 (.addr(word_addr[5:0]), .out(u_s6_g7_p0_y));
  lut6_bit_plane #(.INIT(64'h688c8520349e74f2)) u_s6_g7_p1 (.addr(word_addr[5:0]), .out(u_s6_g7_p1_y));
`endif
  wire u_s6_g8_p0_y, u_s6_g8_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h12941f2d063192f2)) u_s6_g8_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g8_p0_y));
  (* keep *) LUT6 #(.INIT(64'he40b0050e9480d04)) u_s6_g8_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g8_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h12941f2d063192f2)) u_s6_g8_p0 (.addr(word_addr[5:0]), .out(u_s6_g8_p0_y));
  lut6_bit_plane #(.INIT(64'he40b0050e9480d04)) u_s6_g8_p1 (.addr(word_addr[5:0]), .out(u_s6_g8_p1_y));
`endif
  wire u_s6_g9_p0_y, u_s6_g9_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h728908483418281a)) u_s6_g9_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g9_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8950631783214544)) u_s6_g9_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g9_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h728908483418281a)) u_s6_g9_p0 (.addr(word_addr[5:0]), .out(u_s6_g9_p0_y));
  lut6_bit_plane #(.INIT(64'h8950631783214544)) u_s6_g9_p1 (.addr(word_addr[5:0]), .out(u_s6_g9_p1_y));
`endif
  wire u_s6_g10_p0_y, u_s6_g10_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h800b008031820504)) u_s6_g10_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g10_p0_y));
  (* keep *) LUT6 #(.INIT(64'h18042f200204d262)) u_s6_g10_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g10_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h800b008031820504)) u_s6_g10_p0 (.addr(word_addr[5:0]), .out(u_s6_g10_p0_y));
  lut6_bit_plane #(.INIT(64'h18042f200204d262)) u_s6_g10_p1 (.addr(word_addr[5:0]), .out(u_s6_g10_p1_y));
`endif
  wire u_s6_g11_p0_y, u_s6_g11_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc85036874020c800)) u_s6_g11_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g11_p0_y));
  (* keep *) LUT6 #(.INIT(64'h02a2000825592002)) u_s6_g11_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g11_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc85036874020c800)) u_s6_g11_p0 (.addr(word_addr[5:0]), .out(u_s6_g11_p0_y));
  lut6_bit_plane #(.INIT(64'h02a2000825592002)) u_s6_g11_p1 (.addr(word_addr[5:0]), .out(u_s6_g11_p1_y));
`endif
  wire u_s6_g12_p0_y, u_s6_g12_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1014083922bcf4c2)) u_s6_g12_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g12_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8280b4c44d030211)) u_s6_g12_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g12_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1014083922bcf4c2)) u_s6_g12_p0 (.addr(word_addr[5:0]), .out(u_s6_g12_p0_y));
  lut6_bit_plane #(.INIT(64'h8280b4c44d030211)) u_s6_g12_p1 (.addr(word_addr[5:0]), .out(u_s6_g12_p1_y));
`endif
  wire u_s6_g13_p0_y, u_s6_g13_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h129888a073ae18a0)) u_s6_g13_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g13_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2d6356538c408707)) u_s6_g13_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g13_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h129888a073ae18a0)) u_s6_g13_p0 (.addr(word_addr[5:0]), .out(u_s6_g13_p0_y));
  lut6_bit_plane #(.INIT(64'h2d6356538c408707)) u_s6_g13_p1 (.addr(word_addr[5:0]), .out(u_s6_g13_p1_y));
`endif
  wire u_s6_g14_p0_y, u_s6_g14_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2210100c0b20780a)) u_s6_g14_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g14_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1d24202380808235)) u_s6_g14_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g14_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2210100c0b20780a)) u_s6_g14_p0 (.addr(word_addr[5:0]), .out(u_s6_g14_p0_y));
  lut6_bit_plane #(.INIT(64'h1d24202380808235)) u_s6_g14_p1 (.addr(word_addr[5:0]), .out(u_s6_g14_p1_y));
`endif
  wire u_s6_g15_p0_y, u_s6_g15_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2a5d12e1602a0080)) u_s6_g15_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g15_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4182a80402409c0a)) u_s6_g15_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g15_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2a5d12e1602a0080)) u_s6_g15_p0 (.addr(word_addr[5:0]), .out(u_s6_g15_p0_y));
  lut6_bit_plane #(.INIT(64'h4182a80402409c0a)) u_s6_g15_p1 (.addr(word_addr[5:0]), .out(u_s6_g15_p1_y));
`endif
  wire u_s6_g16_p0_y, u_s6_g16_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h80a8a0c6a5020624)) u_s6_g16_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g16_p0_y));
  (* keep *) LUT6 #(.INIT(64'h20144d39529cf848)) u_s6_g16_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g16_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h80a8a0c6a5020624)) u_s6_g16_p0 (.addr(word_addr[5:0]), .out(u_s6_g16_p0_y));
  lut6_bit_plane #(.INIT(64'h20144d39529cf848)) u_s6_g16_p1 (.addr(word_addr[5:0]), .out(u_s6_g16_p1_y));
`endif
  wire u_s6_g17_p0_y, u_s6_g17_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8d6344558840a703)) u_s6_g17_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g17_p0_y));
  (* keep *) LUT6 #(.INIT(64'h120488a875be00b8)) u_s6_g17_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g17_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8d6344558840a703)) u_s6_g17_p0 (.addr(word_addr[5:0]), .out(u_s6_g17_p0_y));
  lut6_bit_plane #(.INIT(64'h120488a875be00b8)) u_s6_g17_p1 (.addr(word_addr[5:0]), .out(u_s6_g17_p1_y));
`endif
  wire u_s6_g18_p0_y, u_s6_g18_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1710511552a59029)) u_s6_g18_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g18_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8822a040a9420756)) u_s6_g18_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g18_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1710511552a59029)) u_s6_g18_p0 (.addr(word_addr[5:0]), .out(u_s6_g18_p0_y));
  lut6_bit_plane #(.INIT(64'h8822a040a9420756)) u_s6_g18_p1 (.addr(word_addr[5:0]), .out(u_s6_g18_p1_y));
`endif
  wire u_s6_g19_p0_y, u_s6_g19_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h100610c0061b0018)) u_s6_g19_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g19_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0961471591608700)) u_s6_g19_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g19_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h100610c0061b0018)) u_s6_g19_p0 (.addr(word_addr[5:0]), .out(u_s6_g19_p0_y));
  lut6_bit_plane #(.INIT(64'h0961471591608700)) u_s6_g19_p1 (.addr(word_addr[5:0]), .out(u_s6_g19_p1_y));
`endif
  wire u_s6_g20_p0_y, u_s6_g20_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6d2d805fc8040928)) u_s6_g20_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g20_p0_y));
  (* keep *) LUT6 #(.INIT(64'h12804200201934c3)) u_s6_g20_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g20_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6d2d805fc8040928)) u_s6_g20_p0 (.addr(word_addr[5:0]), .out(u_s6_g20_p0_y));
  lut6_bit_plane #(.INIT(64'h12804200201934c3)) u_s6_g20_p1 (.addr(word_addr[5:0]), .out(u_s6_g20_p1_y));
`endif
  wire u_s6_g21_p0_y, u_s6_g21_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h80224a0080400360)) u_s6_g21_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g21_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6941116825232008)) u_s6_g21_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g21_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h80224a0080400360)) u_s6_g21_p0 (.addr(word_addr[5:0]), .out(u_s6_g21_p0_y));
  lut6_bit_plane #(.INIT(64'h6941116825232008)) u_s6_g21_p1 (.addr(word_addr[5:0]), .out(u_s6_g21_p1_y));
`endif
  wire u_s6_g22_p0_y, u_s6_g22_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h290f4d1852fc8c48)) u_s6_g22_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g22_p0_y));
  (* keep *) LUT6 #(.INIT(64'h00e09080050302b3)) u_s6_g22_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g22_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h290f4d1852fc8c48)) u_s6_g22_p0 (.addr(word_addr[5:0]), .out(u_s6_g22_p0_y));
  lut6_bit_plane #(.INIT(64'h00e09080050302b3)) u_s6_g22_p1 (.addr(word_addr[5:0]), .out(u_s6_g22_p1_y));
`endif
  wire u_s6_g23_p0_y, u_s6_g23_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h12968806428e10e0)) u_s6_g23_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g23_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6d6154598c50a001)) u_s6_g23_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g23_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h12968806428e10e0)) u_s6_g23_p0 (.addr(word_addr[5:0]), .out(u_s6_g23_p0_y));
  lut6_bit_plane #(.INIT(64'h6d6154598c50a001)) u_s6_g23_p1 (.addr(word_addr[5:0]), .out(u_s6_g23_p1_y));
`endif
  wire u_s6_g24_p0_y, u_s6_g24_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h169c030b02809003)) u_s6_g24_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g24_p0_y));
  (* keep *) LUT6 #(.INIT(64'he063805020420904)) u_s6_g24_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g24_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h169c030b02809003)) u_s6_g24_p0 (.addr(word_addr[5:0]), .out(u_s6_g24_p0_y));
  lut6_bit_plane #(.INIT(64'he063805020420904)) u_s6_g24_p1 (.addr(word_addr[5:0]), .out(u_s6_g24_p1_y));
`endif
  wire u_s6_g25_p0_y, u_s6_g25_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h40220048586a086c)) u_s6_g25_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g25_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0f445d32a1040202)) u_s6_g25_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g25_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h40220048586a086c)) u_s6_g25_p0 (.addr(word_addr[5:0]), .out(u_s6_g25_p0_y));
  lut6_bit_plane #(.INIT(64'h0f445d32a1040202)) u_s6_g25_p1 (.addr(word_addr[5:0]), .out(u_s6_g25_p1_y));
`endif
  wire u_s6_g26_p0_y, u_s6_g26_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0a140a0102a4c260)) u_s6_g26_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g26_p0_y));
  (* keep *) LUT6 #(.INIT(64'h80214450190a0c04)) u_s6_g26_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g26_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0a140a0102a4c260)) u_s6_g26_p0 (.addr(word_addr[5:0]), .out(u_s6_g26_p0_y));
  lut6_bit_plane #(.INIT(64'h80214450190a0c04)) u_s6_g26_p1 (.addr(word_addr[5:0]), .out(u_s6_g26_p1_y));
`endif
  wire u_s6_g27_p0_y, u_s6_g27_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00a8080004282990)) u_s6_g27_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g27_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0840361080004402)) u_s6_g27_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g27_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00a8080004282990)) u_s6_g27_p0 (.addr(word_addr[5:0]), .out(u_s6_g27_p0_y));
  lut6_bit_plane #(.INIT(64'h0840361080004402)) u_s6_g27_p1 (.addr(word_addr[5:0]), .out(u_s6_g27_p1_y));
`endif
  wire u_s6_g28_p0_y, u_s6_g28_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hac2d64d0e9420f50)) u_s6_g28_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g28_p0_y));
  (* keep *) LUT6 #(.INIT(64'h10d01b2d023df0a9)) u_s6_g28_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g28_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hac2d64d0e9420f50)) u_s6_g28_p0 (.addr(word_addr[5:0]), .out(u_s6_g28_p0_y));
  lut6_bit_plane #(.INIT(64'h10d01b2d023df0a9)) u_s6_g28_p1 (.addr(word_addr[5:0]), .out(u_s6_g28_p1_y));
`endif
  wire u_s6_g29_p0_y, u_s6_g29_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h157147178a41e747)) u_s6_g29_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g29_p0_y));
  (* keep *) LUT6 #(.INIT(64'h688a98c8759e18b8)) u_s6_g29_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g29_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h157147178a41e747)) u_s6_g29_p0 (.addr(word_addr[5:0]), .out(u_s6_g29_p0_y));
  lut6_bit_plane #(.INIT(64'h688a98c8759e18b8)) u_s6_g29_p1 (.addr(word_addr[5:0]), .out(u_s6_g29_p1_y));
`endif
  wire u_s6_g30_p0_y, u_s6_g30_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6e1aa042a0204248)) u_s6_g30_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g30_p0_y));
  (* keep *) LUT6 #(.INIT(64'h10c054b410090003)) u_s6_g30_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g30_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6e1aa042a0204248)) u_s6_g30_p0 (.addr(word_addr[5:0]), .out(u_s6_g30_p0_y));
  lut6_bit_plane #(.INIT(64'h10c054b410090003)) u_s6_g30_p1 (.addr(word_addr[5:0]), .out(u_s6_g30_p1_y));
`endif
  wire u_s6_g31_p0_y, u_s6_g31_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h40bb050090ca3fe0)) u_s6_g31_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g31_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0a04b8c22410801e)) u_s6_g31_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g31_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h40bb050090ca3fe0)) u_s6_g31_p0 (.addr(word_addr[5:0]), .out(u_s6_g31_p0_y));
  lut6_bit_plane #(.INIT(64'h0a04b8c22410801e)) u_s6_g31_p1 (.addr(word_addr[5:0]), .out(u_s6_g31_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h38748b300224a16a)) u_s7_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc08244c46d035e15)) u_s7_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h38748b300224a16a)) u_s7_g0_p0 (.addr(word_addr[5:0]), .out(u_s7_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hc08244c46d035e15)) u_s7_g0_p1 (.addr(word_addr[5:0]), .out(u_s7_g0_p1_y));
`endif
  wire u_s7_g1_p0_y, u_s7_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h02a08808359c12a9)) u_s7_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6c4176d70a20e416)) u_s7_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h02a08808359c12a9)) u_s7_g1_p0 (.addr(word_addr[5:0]), .out(u_s7_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h6c4176d70a20e416)) u_s7_g1_p1 (.addr(word_addr[5:0]), .out(u_s7_g1_p1_y));
`endif
  wire u_s7_g2_p0_y, u_s7_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5d33955614011b21)) u_s7_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h20040a080324e4c2)) u_s7_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5d33955614011b21)) u_s7_g2_p0 (.addr(word_addr[5:0]), .out(u_s7_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h20040a080324e4c2)) u_s7_g2_p1 (.addr(word_addr[5:0]), .out(u_s7_g2_p1_y));
`endif
  wire u_s7_g3_p0_y, u_s7_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0c0600000880b22e)) u_s7_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8040624563214180)) u_s7_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0c0600000880b22e)) u_s7_g3_p0 (.addr(word_addr[5:0]), .out(u_s7_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h8040624563214180)) u_s7_g3_p1 (.addr(word_addr[5:0]), .out(u_s7_g3_p1_y));
`endif
  wire u_s7_g4_p0_y, u_s7_g4_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h83ea196868302385)) u_s7_g4_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g4_p0_y));
  (* keep *) LUT6 #(.INIT(64'h34056692940fc47a)) u_s7_g4_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g4_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h83ea196868302385)) u_s7_g4_p0 (.addr(word_addr[5:0]), .out(u_s7_g4_p0_y));
  lut6_bit_plane #(.INIT(64'h34056692940fc47a)) u_s7_g4_p1 (.addr(word_addr[5:0]), .out(u_s7_g4_p1_y));
`endif
  wire u_s7_g5_p0_y, u_s7_g5_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0a4552cf341eb198)) u_s7_g5_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g5_p0_y));
  (* keep *) LUT6 #(.INIT(64'hd528280089610a45)) u_s7_g5_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g5_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0a4552cf341eb198)) u_s7_g5_p0 (.addr(word_addr[5:0]), .out(u_s7_g5_p0_y));
  lut6_bit_plane #(.INIT(64'hd528280089610a45)) u_s7_g5_p1 (.addr(word_addr[5:0]), .out(u_s7_g5_p1_y));
`endif
  wire u_s7_g6_p0_y, u_s7_g6_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc207e6c0f10b0e14)) u_s7_g6_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g6_p0_y));
  (* keep *) LUT6 #(.INIT(64'h044011290cb49023)) u_s7_g6_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g6_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc207e6c0f10b0e14)) u_s7_g6_p0 (.addr(word_addr[5:0]), .out(u_s7_g6_p0_y));
  lut6_bit_plane #(.INIT(64'h044011290cb49023)) u_s7_g6_p1 (.addr(word_addr[5:0]), .out(u_s7_g6_p1_y));
`endif
  wire u_s7_g7_p0_y, u_s7_g7_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc47165304a204d04)) u_s7_g7_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g7_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2284900d34181213)) u_s7_g7_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g7_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc47165304a204d04)) u_s7_g7_p0 (.addr(word_addr[5:0]), .out(u_s7_g7_p0_y));
  lut6_bit_plane #(.INIT(64'h2284900d34181213)) u_s7_g7_p1 (.addr(word_addr[5:0]), .out(u_s7_g7_p1_y));
`endif
  wire u_s7_g8_p0_y, u_s7_g8_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'he04140c849564f0b)) u_s7_g8_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g8_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1a349f258289b0e0)) u_s7_g8_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g8_p1_y));
`else
  lut6_bit_plane #(.INIT(64'he04140c849564f0b)) u_s7_g8_p0 (.addr(word_addr[5:0]), .out(u_s7_g8_p0_y));
  lut6_bit_plane #(.INIT(64'h1a349f258289b0e0)) u_s7_g8_p1 (.addr(word_addr[5:0]), .out(u_s7_g8_p1_y));
`endif
  wire u_s7_g9_p0_y, u_s7_g9_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8d4055d78261c442)) u_s7_g9_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g9_p0_y));
  (* keep *) LUT6 #(.INIT(64'h728808287d1e38a8)) u_s7_g9_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g9_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8d4055d78261c442)) u_s7_g9_p0 (.addr(word_addr[5:0]), .out(u_s7_g9_p0_y));
  lut6_bit_plane #(.INIT(64'h728808287d1e38a8)) u_s7_g9_p1 (.addr(word_addr[5:0]), .out(u_s7_g9_p1_y));
`endif
  wire u_s7_g10_p0_y, u_s7_g10_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc208800041124c14)) u_s7_g10_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g10_p0_y));
  (* keep *) LUT6 #(.INIT(64'h11140c311880b0e2)) u_s7_g10_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g10_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc208800041124c14)) u_s7_g10_p0 (.addr(word_addr[5:0]), .out(u_s7_g10_p0_y));
  lut6_bit_plane #(.INIT(64'h11140c311880b0e2)) u_s7_g10_p1 (.addr(word_addr[5:0]), .out(u_s7_g10_p1_y));
`endif
  wire u_s7_g11_p0_y, u_s7_g11_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8d2256c78000c700)) u_s7_g11_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g11_p0_y));
  (* keep *) LUT6 #(.INIT(64'h52842808137c20bc)) u_s7_g11_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g11_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8d2256c78000c700)) u_s7_g11_p0 (.addr(word_addr[5:0]), .out(u_s7_g11_p0_y));
  lut6_bit_plane #(.INIT(64'h52842808137c20bc)) u_s7_g11_p1 (.addr(word_addr[5:0]), .out(u_s7_g11_p1_y));
`endif
  wire u_s7_g12_p0_y, u_s7_g12_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc00c80c0cd020c15)) u_s7_g12_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g12_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1b101d381294b0e0)) u_s7_g12_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g12_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc00c80c0cd020c15)) u_s7_g12_p0 (.addr(word_addr[5:0]), .out(u_s7_g12_p0_y));
  lut6_bit_plane #(.INIT(64'h1b101d381294b0e0)) u_s7_g12_p1 (.addr(word_addr[5:0]), .out(u_s7_g12_p1_y));
`endif
  wire u_s7_g13_p0_y, u_s7_g13_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0d6263578821c743)) u_s7_g13_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g13_p0_y));
  (* keep *) LUT6 #(.INIT(64'h528c0828779e2828)) u_s7_g13_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g13_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0d6263578821c743)) u_s7_g13_p0 (.addr(word_addr[5:0]), .out(u_s7_g13_p0_y));
  lut6_bit_plane #(.INIT(64'h528c0828779e2828)) u_s7_g13_p1 (.addr(word_addr[5:0]), .out(u_s7_g13_p1_y));
`endif
  wire u_s7_g14_p0_y, u_s7_g14_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0004051008009062)) u_s7_g14_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g14_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc96a00c600000105)) u_s7_g14_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g14_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0004051008009062)) u_s7_g14_p0 (.addr(word_addr[5:0]), .out(u_s7_g14_p0_y));
  lut6_bit_plane #(.INIT(64'hc96a00c600000105)) u_s7_g14_p1 (.addr(word_addr[5:0]), .out(u_s7_g14_p1_y));
`endif
  wire u_s7_g15_p0_y, u_s7_g15_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h10000800002808c4)) u_s7_g15_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g15_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4844160300004202)) u_s7_g15_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g15_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h10000800002808c4)) u_s7_g15_p0 (.addr(word_addr[5:0]), .out(u_s7_g15_p0_y));
  lut6_bit_plane #(.INIT(64'h4844160300004202)) u_s7_g15_p1 (.addr(word_addr[5:0]), .out(u_s7_g15_p1_y));
`endif
  wire u_s7_g16_p0_y, u_s7_g16_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h12905300100990c0)) u_s7_g16_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g16_p0_y));
  (* keep *) LUT6 #(.INIT(64'h61210041e000090d)) u_s7_g16_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g16_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h12905300100990c0)) u_s7_g16_p0 (.addr(word_addr[5:0]), .out(u_s7_g16_p0_y));
  lut6_bit_plane #(.INIT(64'h61210041e000090d)) u_s7_g16_p1 (.addr(word_addr[5:0]), .out(u_s7_g16_p1_y));
`endif
  wire u_s7_g17_p0_y, u_s7_g17_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'he008982874130898)) u_s7_g17_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g17_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0132441402400740)) u_s7_g17_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g17_p1_y));
`else
  lut6_bit_plane #(.INIT(64'he008982874130898)) u_s7_g17_p0 (.addr(word_addr[5:0]), .out(u_s7_g17_p0_y));
  lut6_bit_plane #(.INIT(64'h0132441402400740)) u_s7_g17_p1 (.addr(word_addr[5:0]), .out(u_s7_g17_p1_y));
`endif
  wire u_s7_g18_p0_y, u_s7_g18_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1b004d1952948a48)) u_s7_g18_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g18_p0_y));
  (* keep *) LUT6 #(.INIT(64'h80608046a5022586)) u_s7_g18_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g18_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1b004d1952948a48)) u_s7_g18_p0 (.addr(word_addr[5:0]), .out(u_s7_g18_p0_y));
  lut6_bit_plane #(.INIT(64'h80608046a5022586)) u_s7_g18_p1 (.addr(word_addr[5:0]), .out(u_s7_g18_p1_y));
`endif
  wire u_s7_g19_p0_y, u_s7_g19_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h9016904004110878)) u_s7_g19_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g19_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0820441081409603)) u_s7_g19_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g19_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h9016904004110878)) u_s7_g19_p0 (.addr(word_addr[5:0]), .out(u_s7_g19_p0_y));
  lut6_bit_plane #(.INIT(64'h0820441081409603)) u_s7_g19_p1 (.addr(word_addr[5:0]), .out(u_s7_g19_p1_y));
`endif
  wire u_s7_g20_p0_y, u_s7_g20_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'ha02880c6a5420735)) u_s7_g20_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g20_p0_y));
  (* keep *) LUT6 #(.INIT(64'h12144f39528cb8ca)) u_s7_g20_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g20_p1_y));
`else
  lut6_bit_plane #(.INIT(64'ha02880c6a5420735)) u_s7_g20_p0 (.addr(word_addr[5:0]), .out(u_s7_g20_p0_y));
  lut6_bit_plane #(.INIT(64'h12144f39528cb8ca)) u_s7_g20_p1 (.addr(word_addr[5:0]), .out(u_s7_g20_p1_y));
`endif
  wire u_s7_g21_p0_y, u_s7_g21_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h29f365178a41c701)) u_s7_g21_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g21_p0_y));
  (* keep *) LUT6 #(.INIT(64'h520c18e8041e0838)) u_s7_g21_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g21_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h29f365178a41c701)) u_s7_g21_p0 (.addr(word_addr[5:0]), .out(u_s7_g21_p0_y));
  lut6_bit_plane #(.INIT(64'h520c18e8041e0838)) u_s7_g21_p1 (.addr(word_addr[5:0]), .out(u_s7_g21_p1_y));
`endif
  wire u_s7_g22_p0_y, u_s7_g22_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h02808604140fc481)) u_s7_g22_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g22_p0_y));
  (* keep *) LUT6 #(.INIT(64'h600520716ac00b60)) u_s7_g22_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g22_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h02808604140fc481)) u_s7_g22_p0 (.addr(word_addr[5:0]), .out(u_s7_g22_p0_y));
  lut6_bit_plane #(.INIT(64'h600520716ac00b60)) u_s7_g22_p1 (.addr(word_addr[5:0]), .out(u_s7_g22_p1_y));
`endif
  wire u_s7_g23_p0_y, u_s7_g23_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2c80944080154601)) u_s7_g23_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g23_p0_y));
  (* keep *) LUT6 #(.INIT(64'h111343a50380a858)) u_s7_g23_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g23_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2c80944080154601)) u_s7_g23_p0 (.addr(word_addr[5:0]), .out(u_s7_g23_p0_y));
  lut6_bit_plane #(.INIT(64'h111343a50380a858)) u_s7_g23_p1 (.addr(word_addr[5:0]), .out(u_s7_g23_p1_y));
`endif
  wire u_s7_g24_p0_y, u_s7_g24_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0f509a0186257019)) u_s7_g24_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g24_p0_y));
  (* keep *) LUT6 #(.INIT(64'ha0a544d079420d42)) u_s7_g24_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g24_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0f509a0186257019)) u_s7_g24_p0 (.addr(word_addr[5:0]), .out(u_s7_g24_p0_y));
  lut6_bit_plane #(.INIT(64'ha0a544d079420d42)) u_s7_g24_p1 (.addr(word_addr[5:0]), .out(u_s7_g24_p1_y));
`endif
  wire u_s7_g25_p0_y, u_s7_g25_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h60ae244914183ab0)) u_s7_g25_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g25_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1b511b960a00c406)) u_s7_g25_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g25_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h60ae244914183ab0)) u_s7_g25_p0 (.addr(word_addr[5:0]), .out(u_s7_g25_p0_y));
  lut6_bit_plane #(.INIT(64'h1b511b960a00c406)) u_s7_g25_p1 (.addr(word_addr[5:0]), .out(u_s7_g25_p1_y));
`endif
  wire u_s7_g26_p0_y, u_s7_g26_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h06528b0502008222)) u_s7_g26_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g26_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc001449059480c4c)) u_s7_g26_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g26_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h06528b0502008222)) u_s7_g26_p0 (.addr(word_addr[5:0]), .out(u_s7_g26_p0_y));
  lut6_bit_plane #(.INIT(64'hc001449059480c4c)) u_s7_g26_p1 (.addr(word_addr[5:0]), .out(u_s7_g26_p1_y));
`endif
  wire u_s7_g27_p0_y, u_s7_g27_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h000a000004900a18)) u_s7_g27_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g27_p0_y));
  (* keep *) LUT6 #(.INIT(64'h9840271000204426)) u_s7_g27_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g27_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h000a000004900a18)) u_s7_g27_p0 (.addr(word_addr[5:0]), .out(u_s7_g27_p0_y));
  lut6_bit_plane #(.INIT(64'h9840271000204426)) u_s7_g27_p1 (.addr(word_addr[5:0]), .out(u_s7_g27_p1_y));
`endif
  wire u_s7_g28_p0_y, u_s7_g28_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc70a4490dc0b1c1d)) u_s7_g28_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g28_p0_y));
  (* keep *) LUT6 #(.INIT(64'h10e59b0922b00362)) u_s7_g28_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g28_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc70a4490dc0b1c1d)) u_s7_g28_p0 (.addr(word_addr[5:0]), .out(u_s7_g28_p0_y));
  lut6_bit_plane #(.INIT(64'h10e59b0922b00362)) u_s7_g28_p1 (.addr(word_addr[5:0]), .out(u_s7_g28_p1_y));
`endif
  wire u_s7_g29_p0_y, u_s7_g29_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8c44255301216446)) u_s7_g29_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g29_p0_y));
  (* keep *) LUT6 #(.INIT(64'h32b198287edc1a90)) u_s7_g29_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g29_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8c44255301216446)) u_s7_g29_p0 (.addr(word_addr[5:0]), .out(u_s7_g29_p0_y));
  lut6_bit_plane #(.INIT(64'h32b198287edc1a90)) u_s7_g29_p1 (.addr(word_addr[5:0]), .out(u_s7_g29_p1_y));
`endif
  wire u_s7_g30_p0_y, u_s7_g30_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h40284432ed400c05)) u_s7_g30_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g30_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1a900b0102a58268)) u_s7_g30_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g30_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h40284432ed400c05)) u_s7_g30_p0 (.addr(word_addr[5:0]), .out(u_s7_g30_p0_y));
  lut6_bit_plane #(.INIT(64'h1a900b0102a58268)) u_s7_g30_p1 (.addr(word_addr[5:0]), .out(u_s7_g30_p1_y));
`endif
  wire u_s7_g31_p0_y, u_s7_g31_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0d4426578000c403)) u_s7_g31_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g31_p0_y));
  (* keep *) LUT6 #(.INIT(64'h503a8800709e09a0)) u_s7_g31_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g31_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0d4426578000c403)) u_s7_g31_p0 (.addr(word_addr[5:0]), .out(u_s7_g31_p0_y));
  lut6_bit_plane #(.INIT(64'h503a8800709e09a0)) u_s7_g31_p1 (.addr(word_addr[5:0]), .out(u_s7_g31_p1_y));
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
