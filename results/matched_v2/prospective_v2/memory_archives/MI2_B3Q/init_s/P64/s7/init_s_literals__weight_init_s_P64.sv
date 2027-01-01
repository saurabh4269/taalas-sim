`default_nettype none
// INIT-S aligned storage: 512 projected LUT6 leaves, P=64, Dw=256.
(* keep_hierarchy = "yes" *)
module weight_init_s_read_p #(
  parameter int P = 1,
  parameter int N_TRITS = 16384,
  parameter int ADDR_W = 8
) (
  input  wire             clk,
  input  wire [ADDR_W-1:0] word_addr,
  output logic [2*P-1:0] trit_pack
);
  logic [P-1:0] lane_b0;
  logic [P-1:0] lane_b1;
  wire [3:0] grp_sel = word_addr[ADDR_W-1:6];
  wire u_s0_g0_p0_y, u_s0_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hd10870d2a9ca0c6f)) u_s0_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2ed08b054635f380)) u_s0_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hd10870d2a9ca0c6f)) u_s0_g0_p0 (.addr(word_addr[5:0]), .out(u_s0_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h2ed08b054635f380)) u_s0_g0_p1 (.addr(word_addr[5:0]), .out(u_s0_g0_p1_y));
`endif
  wire u_s0_g1_p0_y, u_s0_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h05b041969b41e54f)) u_s0_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'hfa44a461249e0ab0)) u_s0_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h05b041969b41e54f)) u_s0_g1_p0 (.addr(word_addr[5:0]), .out(u_s0_g1_p0_y));
  lut6_bit_plane #(.INIT(64'hfa44a461249e0ab0)) u_s0_g1_p1 (.addr(word_addr[5:0]), .out(u_s0_g1_p1_y));
`endif
  wire u_s0_g2_p0_y, u_s0_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0c0e2969a5802a73)) u_s0_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb1c01004581fc48c)) u_s0_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0c0e2969a5802a73)) u_s0_g2_p0 (.addr(word_addr[5:0]), .out(u_s0_g2_p0_y));
  lut6_bit_plane #(.INIT(64'hb1c01004581fc48c)) u_s0_g2_p1 (.addr(word_addr[5:0]), .out(u_s0_g2_p1_y));
`endif
  wire u_s0_g3_p0_y, u_s0_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h08112304ce94aaf2)) u_s0_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc2c2d86930094004)) u_s0_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h08112304ce94aaf2)) u_s0_g3_p0 (.addr(word_addr[5:0]), .out(u_s0_g3_p0_y));
  lut6_bit_plane #(.INIT(64'hc2c2d86930094004)) u_s0_g3_p1 (.addr(word_addr[5:0]), .out(u_s0_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[0] = u_s0_g0_p0_y; lane_b1[0] = u_s0_g0_p1_y; end
      2'd1: begin lane_b0[0] = u_s0_g1_p0_y; lane_b1[0] = u_s0_g1_p1_y; end
      2'd2: begin lane_b0[0] = u_s0_g2_p0_y; lane_b1[0] = u_s0_g2_p1_y; end
      2'd3: begin lane_b0[0] = u_s0_g3_p0_y; lane_b1[0] = u_s0_g3_p1_y; end
      default: begin lane_b0[0] = 1'b0; lane_b1[0] = 1'b0; end
    endcase
  end
  wire u_s1_g0_p0_y, u_s1_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h36d28b0f0695c104)) u_s1_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h810d50d0e9621a43)) u_s1_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h36d28b0f0695c104)) u_s1_g0_p0 (.addr(word_addr[5:0]), .out(u_s1_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h810d50d0e9621a43)) u_s1_g0_p1 (.addr(word_addr[5:0]), .out(u_s1_g0_p1_y));
`endif
  wire u_s1_g1_p0_y, u_s1_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'ha8869c286c9c1ab0)) u_s1_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h157163949263a147)) u_s1_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'ha8869c286c9c1ab0)) u_s1_g1_p0 (.addr(word_addr[5:0]), .out(u_s1_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h157163949263a147)) u_s1_g1_p1 (.addr(word_addr[5:0]), .out(u_s1_g1_p1_y));
`endif
  wire u_s1_g2_p0_y, u_s1_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h634410084068ad0d)) u_s1_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0cb343f306871232)) u_s1_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h634410084068ad0d)) u_s1_g2_p0 (.addr(word_addr[5:0]), .out(u_s1_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0cb343f306871232)) u_s1_g2_p1 (.addr(word_addr[5:0]), .out(u_s1_g2_p1_y));
`endif
  wire u_s1_g3_p0_y, u_s1_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcd4c846e30cb0506)) u_s1_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h30112a01441478b9)) u_s1_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcd4c846e30cb0506)) u_s1_g3_p0 (.addr(word_addr[5:0]), .out(u_s1_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h30112a01441478b9)) u_s1_g3_p1 (.addr(word_addr[5:0]), .out(u_s1_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[1] = u_s1_g0_p0_y; lane_b1[1] = u_s1_g0_p1_y; end
      2'd1: begin lane_b0[1] = u_s1_g1_p0_y; lane_b1[1] = u_s1_g1_p1_y; end
      2'd2: begin lane_b0[1] = u_s1_g2_p0_y; lane_b1[1] = u_s1_g2_p1_y; end
      2'd3: begin lane_b0[1] = u_s1_g3_p0_y; lane_b1[1] = u_s1_g3_p1_y; end
      default: begin lane_b0[1] = 1'b0; lane_b1[1] = 1'b0; end
    endcase
  end
  wire u_s2_g0_p0_y, u_s2_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6ae08c4c00364100)) u_s2_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h040d6090f0403c10)) u_s2_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6ae08c4c00364100)) u_s2_g0_p0 (.addr(word_addr[5:0]), .out(u_s2_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h040d6090f0403c10)) u_s2_g0_p1 (.addr(word_addr[5:0]), .out(u_s2_g0_p1_y));
`endif
  wire u_s2_g1_p0_y, u_s2_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'ha2a28c0d0d101e00)) u_s2_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h185123c0c22ea1ce)) u_s2_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'ha2a28c0d0d101e00)) u_s2_g1_p0 (.addr(word_addr[5:0]), .out(u_s2_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h185123c0c22ea1ce)) u_s2_g1_p1 (.addr(word_addr[5:0]), .out(u_s2_g1_p1_y));
`endif
  wire u_s2_g2_p0_y, u_s2_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'he62a1084f1256d05)) u_s2_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1995a6720a828052)) u_s2_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'he62a1084f1256d05)) u_s2_g2_p0 (.addr(word_addr[5:0]), .out(u_s2_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1995a6720a828052)) u_s2_g2_p1 (.addr(word_addr[5:0]), .out(u_s2_g2_p1_y));
`endif
  wire u_s2_g3_p0_y, u_s2_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8f4e74561201c400)) u_s2_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h50100a8985fa38e9)) u_s2_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8f4e74561201c400)) u_s2_g3_p0 (.addr(word_addr[5:0]), .out(u_s2_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h50100a8985fa38e9)) u_s2_g3_p1 (.addr(word_addr[5:0]), .out(u_s2_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[2] = u_s2_g0_p0_y; lane_b1[2] = u_s2_g0_p1_y; end
      2'd1: begin lane_b0[2] = u_s2_g1_p0_y; lane_b1[2] = u_s2_g1_p1_y; end
      2'd2: begin lane_b0[2] = u_s2_g2_p0_y; lane_b1[2] = u_s2_g2_p1_y; end
      2'd3: begin lane_b0[2] = u_s2_g3_p0_y; lane_b1[2] = u_s2_g3_p1_y; end
      default: begin lane_b0[2] = 1'b0; lane_b1[2] = 1'b0; end
    endcase
  end
  wire u_s3_g0_p0_y, u_s3_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h59298050a8b20966)) u_s3_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h22d00f0d160ce480)) u_s3_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h59298050a8b20966)) u_s3_g0_p0 (.addr(word_addr[5:0]), .out(u_s3_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h22d00f0d160ce480)) u_s3_g0_p1 (.addr(word_addr[5:0]), .out(u_s3_g0_p1_y));
`endif
  wire u_s3_g1_p0_y, u_s3_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h07b6411293418d47)) u_s3_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb840a464443e0010)) u_s3_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h07b6411293418d47)) u_s3_g1_p0 (.addr(word_addr[5:0]), .out(u_s3_g1_p0_y));
  lut6_bit_plane #(.INIT(64'hb840a464443e0010)) u_s3_g1_p1 (.addr(word_addr[5:0]), .out(u_s3_g1_p1_y));
`endif
  wire u_s3_g2_p0_y, u_s3_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h18d08637a6800072)) u_s3_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'he70350805049fd0d)) u_s3_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h18d08637a6800072)) u_s3_g2_p0 (.addr(word_addr[5:0]), .out(u_s3_g2_p0_y));
  lut6_bit_plane #(.INIT(64'he70350805049fd0d)) u_s3_g2_p1 (.addr(word_addr[5:0]), .out(u_s3_g2_p1_y));
`endif
  wire u_s3_g3_p0_y, u_s3_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h71928a299ef529c9)) u_s3_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8864655621024406)) u_s3_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h71928a299ef529c9)) u_s3_g3_p0 (.addr(word_addr[5:0]), .out(u_s3_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h8864655621024406)) u_s3_g3_p1 (.addr(word_addr[5:0]), .out(u_s3_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[3] = u_s3_g0_p0_y; lane_b1[3] = u_s3_g0_p1_y; end
      2'd1: begin lane_b0[3] = u_s3_g1_p0_y; lane_b1[3] = u_s3_g1_p1_y; end
      2'd2: begin lane_b0[3] = u_s3_g2_p0_y; lane_b1[3] = u_s3_g2_p1_y; end
      2'd3: begin lane_b0[3] = u_s3_g3_p0_y; lane_b1[3] = u_s3_g3_p1_y; end
      default: begin lane_b0[3] = 1'b0; lane_b1[3] = 1'b0; end
    endcase
  end
  wire u_s4_g0_p0_y, u_s4_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h02d2050a2200a008)) u_s4_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h48214210988a0612)) u_s4_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h02d2050a2200a008)) u_s4_g0_p0 (.addr(word_addr[5:0]), .out(u_s4_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h48214210988a0612)) u_s4_g0_p1 (.addr(word_addr[5:0]), .out(u_s4_g0_p1_y));
`endif
  wire u_s4_g1_p0_y, u_s4_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'ha000c8c025ae10a8)) u_s4_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h05a201068a01ec47)) u_s4_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'ha000c8c025ae10a8)) u_s4_g1_p0 (.addr(word_addr[5:0]), .out(u_s4_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h05a201068a01ec47)) u_s4_g1_p1 (.addr(word_addr[5:0]), .out(u_s4_g1_p1_y));
`endif
  wire u_s4_g2_p0_y, u_s4_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf6690884d140ed0d)) u_s4_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h00908361248010f0)) u_s4_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf6690884d140ed0d)) u_s4_g2_p0 (.addr(word_addr[5:0]), .out(u_s4_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h00908361248010f0)) u_s4_g2_p1 (.addr(word_addr[5:0]), .out(u_s4_g2_p1_y));
`endif
  wire u_s4_g3_p0_y, u_s4_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8626e75280208440)) u_s4_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h31c10088069b390b)) u_s4_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8626e75280208440)) u_s4_g3_p0 (.addr(word_addr[5:0]), .out(u_s4_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h31c10088069b390b)) u_s4_g3_p1 (.addr(word_addr[5:0]), .out(u_s4_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[4] = u_s4_g0_p0_y; lane_b1[4] = u_s4_g0_p1_y; end
      2'd1: begin lane_b0[4] = u_s4_g1_p0_y; lane_b1[4] = u_s4_g1_p1_y; end
      2'd2: begin lane_b0[4] = u_s4_g2_p0_y; lane_b1[4] = u_s4_g2_p1_y; end
      2'd3: begin lane_b0[4] = u_s4_g3_p0_y; lane_b1[4] = u_s4_g3_p1_y; end
      default: begin lane_b0[4] = 1'b0; lane_b1[4] = 1'b0; end
    endcase
  end
  wire u_s5_g0_p0_y, u_s5_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8a90158e0408c409)) u_s5_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h102dca60a3162366)) u_s5_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8a90158e0408c409)) u_s5_g0_p0 (.addr(word_addr[5:0]), .out(u_s5_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h102dca60a3162366)) u_s5_g0_p1 (.addr(word_addr[5:0]), .out(u_s5_g0_p1_y));
`endif
  wire u_s5_g1_p0_y, u_s5_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h9808ccc105224488)) u_s5_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4297102872c5a971)) u_s5_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h9808ccc105224488)) u_s5_g1_p0 (.addr(word_addr[5:0]), .out(u_s5_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h4297102872c5a971)) u_s5_g1_p1 (.addr(word_addr[5:0]), .out(u_s5_g1_p1_y));
`endif
  wire u_s5_g2_p0_y, u_s5_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h7a5c38ec49484e49)) u_s5_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0101000022b681a6)) u_s5_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h7a5c38ec49484e49)) u_s5_g2_p0 (.addr(word_addr[5:0]), .out(u_s5_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0101000022b681a6)) u_s5_g2_p1 (.addr(word_addr[5:0]), .out(u_s5_g2_p1_y));
`endif
  wire u_s5_g3_p0_y, u_s5_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf6604cc601000010)) u_s5_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0093911876814805)) u_s5_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf6604cc601000010)) u_s5_g3_p0 (.addr(word_addr[5:0]), .out(u_s5_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0093911876814805)) u_s5_g3_p1 (.addr(word_addr[5:0]), .out(u_s5_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[5] = u_s5_g0_p0_y; lane_b1[5] = u_s5_g0_p1_y; end
      2'd1: begin lane_b0[5] = u_s5_g1_p0_y; lane_b1[5] = u_s5_g1_p1_y; end
      2'd2: begin lane_b0[5] = u_s5_g2_p0_y; lane_b1[5] = u_s5_g2_p1_y; end
      2'd3: begin lane_b0[5] = u_s5_g3_p0_y; lane_b1[5] = u_s5_g3_p1_y; end
      default: begin lane_b0[5] = 1'b0; lane_b1[5] = 1'b0; end
    endcase
  end
  wire u_s6_g0_p0_y, u_s6_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h42c2150412b00489)) u_s6_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0515ea58ad421a70)) u_s6_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h42c2150412b00489)) u_s6_g0_p0 (.addr(word_addr[5:0]), .out(u_s6_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0515ea58ad421a70)) u_s6_g0_p1 (.addr(word_addr[5:0]), .out(u_s6_g0_p1_y));
`endif
  wire u_s6_g1_p0_y, u_s6_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'ha804942620965c80)) u_s6_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h553243098241a366)) u_s6_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'ha804942620965c80)) u_s6_g1_p0 (.addr(word_addr[5:0]), .out(u_s6_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h553243098241a366)) u_s6_g1_p1 (.addr(word_addr[5:0]), .out(u_s6_g1_p1_y));
`endif
  wire u_s6_g2_p0_y, u_s6_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0421021523100332)) u_s6_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5140606a48491081)) u_s6_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0421021523100332)) u_s6_g2_p0 (.addr(word_addr[5:0]), .out(u_s6_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h5140606a48491081)) u_s6_g2_p1 (.addr(word_addr[5:0]), .out(u_s6_g2_p1_y));
`endif
  wire u_s6_g3_p0_y, u_s6_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h003943004225b9c0)) u_s6_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h9546944404820230)) u_s6_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h003943004225b9c0)) u_s6_g3_p0 (.addr(word_addr[5:0]), .out(u_s6_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h9546944404820230)) u_s6_g3_p1 (.addr(word_addr[5:0]), .out(u_s6_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[6] = u_s6_g0_p0_y; lane_b1[6] = u_s6_g0_p1_y; end
      2'd1: begin lane_b0[6] = u_s6_g1_p0_y; lane_b1[6] = u_s6_g1_p1_y; end
      2'd2: begin lane_b0[6] = u_s6_g2_p0_y; lane_b1[6] = u_s6_g2_p1_y; end
      2'd3: begin lane_b0[6] = u_s6_g3_p0_y; lane_b1[6] = u_s6_g3_p1_y; end
      default: begin lane_b0[6] = 1'b0; lane_b1[6] = 1'b0; end
    endcase
  end
  wire u_s7_g0_p0_y, u_s7_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h08e4f34400b01170)) u_s7_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc309000808060803)) u_s7_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h08e4f34400b01170)) u_s7_g0_p0 (.addr(word_addr[5:0]), .out(u_s7_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hc309000808060803)) u_s7_g0_p1 (.addr(word_addr[5:0]), .out(u_s7_g0_p1_y));
`endif
  wire u_s7_g1_p0_y, u_s7_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'he2291c1419810c86)) u_s7_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0180c080c020a120)) u_s7_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'he2291c1419810c86)) u_s7_g1_p0 (.addr(word_addr[5:0]), .out(u_s7_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0180c080c020a120)) u_s7_g1_p1 (.addr(word_addr[5:0]), .out(u_s7_g1_p1_y));
`endif
  wire u_s7_g2_p0_y, u_s7_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hec1dc08a8c030c11)) u_s7_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h02e21b0512b0a3ac)) u_s7_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hec1dc08a8c030c11)) u_s7_g2_p0 (.addr(word_addr[5:0]), .out(u_s7_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h02e21b0512b0a3ac)) u_s7_g2_p1 (.addr(word_addr[5:0]), .out(u_s7_g2_p1_y));
`endif
  wire u_s7_g3_p0_y, u_s7_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h052252538820d353)) u_s7_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6a09a8a8779e0c80)) u_s7_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h052252538820d353)) u_s7_g3_p0 (.addr(word_addr[5:0]), .out(u_s7_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h6a09a8a8779e0c80)) u_s7_g3_p1 (.addr(word_addr[5:0]), .out(u_s7_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[7] = u_s7_g0_p0_y; lane_b1[7] = u_s7_g0_p1_y; end
      2'd1: begin lane_b0[7] = u_s7_g1_p0_y; lane_b1[7] = u_s7_g1_p1_y; end
      2'd2: begin lane_b0[7] = u_s7_g2_p0_y; lane_b1[7] = u_s7_g2_p1_y; end
      2'd3: begin lane_b0[7] = u_s7_g3_p0_y; lane_b1[7] = u_s7_g3_p1_y; end
      default: begin lane_b0[7] = 1'b0; lane_b1[7] = 1'b0; end
    endcase
  end
  wire u_s8_g0_p0_y, u_s8_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h04154a510681f824)) u_s8_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4ac8a10a103a0600)) u_s8_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h04154a510681f824)) u_s8_g0_p0 (.addr(word_addr[5:0]), .out(u_s8_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h4ac8a10a103a0600)) u_s8_g0_p1 (.addr(word_addr[5:0]), .out(u_s8_g0_p1_y));
`endif
  wire u_s8_g1_p0_y, u_s8_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h583d080211122176)) u_s8_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8182c0042c285609)) u_s8_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h583d080211122176)) u_s8_g1_p0 (.addr(word_addr[5:0]), .out(u_s8_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h8182c0042c285609)) u_s8_g1_p1 (.addr(word_addr[5:0]), .out(u_s8_g1_p1_y));
`endif
  wire u_s8_g2_p0_y, u_s8_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0002a342008092bc)) u_s8_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h600540198d0a2901)) u_s8_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0002a342008092bc)) u_s8_g2_p0 (.addr(word_addr[5:0]), .out(u_s8_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h600540198d0a2901)) u_s8_g2_p1 (.addr(word_addr[5:0]), .out(u_s8_g2_p1_y));
`endif
  wire u_s8_g3_p0_y, u_s8_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h210409a821d41014)) u_s8_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h440252461e21c241)) u_s8_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h210409a821d41014)) u_s8_g3_p0 (.addr(word_addr[5:0]), .out(u_s8_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h440252461e21c241)) u_s8_g3_p1 (.addr(word_addr[5:0]), .out(u_s8_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[8] = u_s8_g0_p0_y; lane_b1[8] = u_s8_g0_p1_y; end
      2'd1: begin lane_b0[8] = u_s8_g1_p0_y; lane_b1[8] = u_s8_g1_p1_y; end
      2'd2: begin lane_b0[8] = u_s8_g2_p0_y; lane_b1[8] = u_s8_g2_p1_y; end
      2'd3: begin lane_b0[8] = u_s8_g3_p0_y; lane_b1[8] = u_s8_g3_p1_y; end
      default: begin lane_b0[8] = 1'b0; lane_b1[8] = 1'b0; end
    endcase
  end
  wire u_s9_g0_p0_y, u_s9_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'he103800a02420240)) u_s9_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h12f056d170a9a835)) u_s9_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'he103800a02420240)) u_s9_g0_p0 (.addr(word_addr[5:0]), .out(u_s9_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h12f056d170a9a835)) u_s9_g0_p1 (.addr(word_addr[5:0]), .out(u_s9_g0_p1_y));
`endif
  wire u_s9_g1_p0_y, u_s9_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1090810944e01321)) u_s9_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h69293a42100f8412)) u_s9_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1090810944e01321)) u_s9_g1_p0 (.addr(word_addr[5:0]), .out(u_s9_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h69293a42100f8412)) u_s9_g1_p1 (.addr(word_addr[5:0]), .out(u_s9_g1_p1_y));
`endif
  wire u_s9_g2_p0_y, u_s9_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4154a252080a4890)) u_s9_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h22200c05a380a74d)) u_s9_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4154a252080a4890)) u_s9_g2_p0 (.addr(word_addr[5:0]), .out(u_s9_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h22200c05a380a74d)) u_s9_g2_p1 (.addr(word_addr[5:0]), .out(u_s9_g2_p1_y));
`endif
  wire u_s9_g3_p0_y, u_s9_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h961818890d269469)) u_s9_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2883232612094a96)) u_s9_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h961818890d269469)) u_s9_g3_p0 (.addr(word_addr[5:0]), .out(u_s9_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h2883232612094a96)) u_s9_g3_p1 (.addr(word_addr[5:0]), .out(u_s9_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[9] = u_s9_g0_p0_y; lane_b1[9] = u_s9_g0_p1_y; end
      2'd1: begin lane_b0[9] = u_s9_g1_p0_y; lane_b1[9] = u_s9_g1_p1_y; end
      2'd2: begin lane_b0[9] = u_s9_g2_p0_y; lane_b1[9] = u_s9_g2_p1_y; end
      2'd3: begin lane_b0[9] = u_s9_g3_p0_y; lane_b1[9] = u_s9_g3_p1_y; end
      default: begin lane_b0[9] = 1'b0; lane_b1[9] = 1'b0; end
    endcase
  end
  wire u_s10_g0_p0_y, u_s10_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h560c812310004221)) u_s10_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8093084023152046)) u_s10_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h560c812310004221)) u_s10_g0_p0 (.addr(word_addr[5:0]), .out(u_s10_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h8093084023152046)) u_s10_g0_p1 (.addr(word_addr[5:0]), .out(u_s10_g0_p1_y));
`endif
  wire u_s10_g1_p0_y, u_s10_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0422c4c001104809)) u_s10_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h49dd103790c285a2)) u_s10_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0422c4c001104809)) u_s10_g1_p0 (.addr(word_addr[5:0]), .out(u_s10_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h49dd103790c285a2)) u_s10_g1_p1 (.addr(word_addr[5:0]), .out(u_s10_g1_p1_y));
`endif
  wire u_s10_g2_p0_y, u_s10_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1858d11b03784911)) u_s10_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0027204024072004)) u_s10_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1858d11b03784911)) u_s10_g2_p0 (.addr(word_addr[5:0]), .out(u_s10_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0027204024072004)) u_s10_g2_p1 (.addr(word_addr[5:0]), .out(u_s10_g2_p1_y));
`endif
  wire u_s10_g3_p0_y, u_s10_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h042c02416147886d)) u_s10_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2243002c82800012)) u_s10_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h042c02416147886d)) u_s10_g3_p0 (.addr(word_addr[5:0]), .out(u_s10_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h2243002c82800012)) u_s10_g3_p1 (.addr(word_addr[5:0]), .out(u_s10_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[10] = u_s10_g0_p0_y; lane_b1[10] = u_s10_g0_p1_y; end
      2'd1: begin lane_b0[10] = u_s10_g1_p0_y; lane_b1[10] = u_s10_g1_p1_y; end
      2'd2: begin lane_b0[10] = u_s10_g2_p0_y; lane_b1[10] = u_s10_g2_p1_y; end
      2'd3: begin lane_b0[10] = u_s10_g3_p0_y; lane_b1[10] = u_s10_g3_p1_y; end
      default: begin lane_b0[10] = 1'b0; lane_b1[10] = 1'b0; end
    endcase
  end
  wire u_s11_g0_p0_y, u_s11_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h937002c12a06480f)) u_s11_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0801652e916012e0)) u_s11_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h937002c12a06480f)) u_s11_g0_p0 (.addr(word_addr[5:0]), .out(u_s11_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0801652e916012e0)) u_s11_g0_p1 (.addr(word_addr[5:0]), .out(u_s11_g0_p1_y));
`endif
  wire u_s11_g1_p0_y, u_s11_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h098c400b34134136)) u_s11_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'hf270821402ec3c88)) u_s11_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h098c400b34134136)) u_s11_g1_p0 (.addr(word_addr[5:0]), .out(u_s11_g1_p0_y));
  lut6_bit_plane #(.INIT(64'hf270821402ec3c88)) u_s11_g1_p1 (.addr(word_addr[5:0]), .out(u_s11_g1_p1_y));
`endif
  wire u_s11_g2_p0_y, u_s11_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0629106584040038)) u_s11_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h81026b1808b08041)) u_s11_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0629106584040038)) u_s11_g2_p0 (.addr(word_addr[5:0]), .out(u_s11_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h81026b1808b08041)) u_s11_g2_p1 (.addr(word_addr[5:0]), .out(u_s11_g2_p1_y));
`endif
  wire u_s11_g3_p0_y, u_s11_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2143272c80882211)) u_s11_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h04345813255744ec)) u_s11_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2143272c80882211)) u_s11_g3_p0 (.addr(word_addr[5:0]), .out(u_s11_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h04345813255744ec)) u_s11_g3_p1 (.addr(word_addr[5:0]), .out(u_s11_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[11] = u_s11_g0_p0_y; lane_b1[11] = u_s11_g0_p1_y; end
      2'd1: begin lane_b0[11] = u_s11_g1_p0_y; lane_b1[11] = u_s11_g1_p1_y; end
      2'd2: begin lane_b0[11] = u_s11_g2_p0_y; lane_b1[11] = u_s11_g2_p1_y; end
      2'd3: begin lane_b0[11] = u_s11_g3_p0_y; lane_b1[11] = u_s11_g3_p1_y; end
      default: begin lane_b0[11] = 1'b0; lane_b1[11] = 1'b0; end
    endcase
  end
  wire u_s12_g0_p0_y, u_s12_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0240421141b8c405)) u_s12_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0035a5ee0c442ae0)) u_s12_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0240421141b8c405)) u_s12_g0_p0 (.addr(word_addr[5:0]), .out(u_s12_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0035a5ee0c442ae0)) u_s12_g0_p1 (.addr(word_addr[5:0]), .out(u_s12_g0_p1_y));
`endif
  wire u_s12_g1_p0_y, u_s12_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h070be10e20364f11)) u_s12_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h80b40c11d44810c0)) u_s12_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h070be10e20364f11)) u_s12_g1_p0 (.addr(word_addr[5:0]), .out(u_s12_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h80b40c11d44810c0)) u_s12_g1_p1 (.addr(word_addr[5:0]), .out(u_s12_g1_p1_y));
`endif
  wire u_s12_g2_p0_y, u_s12_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc09847bc18822c50)) u_s12_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1e2500410250932c)) u_s12_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc09847bc18822c50)) u_s12_g2_p0 (.addr(word_addr[5:0]), .out(u_s12_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1e2500410250932c)) u_s12_g2_p1 (.addr(word_addr[5:0]), .out(u_s12_g2_p1_y));
`endif
  wire u_s12_g3_p0_y, u_s12_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h04c4921549224481)) u_s12_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb0292c0030852902)) u_s12_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h04c4921549224481)) u_s12_g3_p0 (.addr(word_addr[5:0]), .out(u_s12_g3_p0_y));
  lut6_bit_plane #(.INIT(64'hb0292c0030852902)) u_s12_g3_p1 (.addr(word_addr[5:0]), .out(u_s12_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[12] = u_s12_g0_p0_y; lane_b1[12] = u_s12_g0_p1_y; end
      2'd1: begin lane_b0[12] = u_s12_g1_p0_y; lane_b1[12] = u_s12_g1_p1_y; end
      2'd2: begin lane_b0[12] = u_s12_g2_p0_y; lane_b1[12] = u_s12_g2_p1_y; end
      2'd3: begin lane_b0[12] = u_s12_g3_p0_y; lane_b1[12] = u_s12_g3_p1_y; end
      default: begin lane_b0[12] = 1'b0; lane_b1[12] = 1'b0; end
    endcase
  end
  wire u_s13_g0_p0_y, u_s13_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2b908a4007056202)) u_s13_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5029153a88901d0c)) u_s13_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2b908a4007056202)) u_s13_g0_p0 (.addr(word_addr[5:0]), .out(u_s13_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h5029153a88901d0c)) u_s13_g0_p1 (.addr(word_addr[5:0]), .out(u_s13_g0_p1_y));
`endif
  wire u_s13_g1_p0_y, u_s13_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf10810495c100064)) u_s13_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0e00849081e34489)) u_s13_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf10810495c100064)) u_s13_g1_p0 (.addr(word_addr[5:0]), .out(u_s13_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0e00849081e34489)) u_s13_g1_p1 (.addr(word_addr[5:0]), .out(u_s13_g1_p1_y));
`endif
  wire u_s13_g2_p0_y, u_s13_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6144c00ad2406900)) u_s13_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h10a23f242c998294)) u_s13_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6144c00ad2406900)) u_s13_g2_p0 (.addr(word_addr[5:0]), .out(u_s13_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h10a23f242c998294)) u_s13_g2_p1 (.addr(word_addr[5:0]), .out(u_s13_g2_p1_y));
`endif
  wire u_s13_g3_p0_y, u_s13_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc05a60082a812260)) u_s13_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h27058801453a0c9e)) u_s13_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc05a60082a812260)) u_s13_g3_p0 (.addr(word_addr[5:0]), .out(u_s13_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h27058801453a0c9e)) u_s13_g3_p1 (.addr(word_addr[5:0]), .out(u_s13_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[13] = u_s13_g0_p0_y; lane_b1[13] = u_s13_g0_p1_y; end
      2'd1: begin lane_b0[13] = u_s13_g1_p0_y; lane_b1[13] = u_s13_g1_p1_y; end
      2'd2: begin lane_b0[13] = u_s13_g2_p0_y; lane_b1[13] = u_s13_g2_p1_y; end
      2'd3: begin lane_b0[13] = u_s13_g3_p0_y; lane_b1[13] = u_s13_g3_p1_y; end
      default: begin lane_b0[13] = 1'b0; lane_b1[13] = 1'b0; end
    endcase
  end
  wire u_s14_g0_p0_y, u_s14_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc713012e84550e9c)) u_s14_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h00e820916980e042)) u_s14_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc713012e84550e9c)) u_s14_g0_p0 (.addr(word_addr[5:0]), .out(u_s14_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h00e820916980e042)) u_s14_g0_p1 (.addr(word_addr[5:0]), .out(u_s14_g0_p1_y));
`endif
  wire u_s14_g1_p0_y, u_s14_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hac5a66008208e308)) u_s14_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5380997b68d400b6)) u_s14_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hac5a66008208e308)) u_s14_g1_p0 (.addr(word_addr[5:0]), .out(u_s14_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h5380997b68d400b6)) u_s14_g1_p1 (.addr(word_addr[5:0]), .out(u_s14_g1_p1_y));
`endif
  wire u_s14_g2_p0_y, u_s14_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc2da0003b5484c00)) u_s14_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h19002a1408b0b03a)) u_s14_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc2da0003b5484c00)) u_s14_g2_p0 (.addr(word_addr[5:0]), .out(u_s14_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h19002a1408b0b03a)) u_s14_g2_p1 (.addr(word_addr[5:0]), .out(u_s14_g2_p1_y));
`endif
  wire u_s14_g3_p0_y, u_s14_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h384062460d264a20)) u_s14_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0089081830001551)) u_s14_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h384062460d264a20)) u_s14_g3_p0 (.addr(word_addr[5:0]), .out(u_s14_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0089081830001551)) u_s14_g3_p1 (.addr(word_addr[5:0]), .out(u_s14_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[14] = u_s14_g0_p0_y; lane_b1[14] = u_s14_g0_p1_y; end
      2'd1: begin lane_b0[14] = u_s14_g1_p0_y; lane_b1[14] = u_s14_g1_p1_y; end
      2'd2: begin lane_b0[14] = u_s14_g2_p0_y; lane_b1[14] = u_s14_g2_p1_y; end
      2'd3: begin lane_b0[14] = u_s14_g3_p0_y; lane_b1[14] = u_s14_g3_p1_y; end
      default: begin lane_b0[14] = 1'b0; lane_b1[14] = 1'b0; end
    endcase
  end
  wire u_s15_g0_p0_y, u_s15_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'he6110005124d68a8)) u_s15_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h082ea3f2e8a00341)) u_s15_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'he6110005124d68a8)) u_s15_g0_p0 (.addr(word_addr[5:0]), .out(u_s15_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h082ea3f2e8a00341)) u_s15_g0_p1 (.addr(word_addr[5:0]), .out(u_s15_g0_p1_y));
`endif
  wire u_s15_g1_p0_y, u_s15_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h402a41c08028a261)) u_s15_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'haac0143a24c0108a)) u_s15_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h402a41c08028a261)) u_s15_g1_p0 (.addr(word_addr[5:0]), .out(u_s15_g1_p0_y));
  lut6_bit_plane #(.INIT(64'haac0143a24c0108a)) u_s15_g1_p1 (.addr(word_addr[5:0]), .out(u_s15_g1_p1_y));
`endif
  wire u_s15_g2_p0_y, u_s15_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h90b7ca745a063504)) u_s15_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0608140984f08a68)) u_s15_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h90b7ca745a063504)) u_s15_g2_p0 (.addr(word_addr[5:0]), .out(u_s15_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0608140984f08a68)) u_s15_g2_p1 (.addr(word_addr[5:0]), .out(u_s15_g2_p1_y));
`endif
  wire u_s15_g3_p0_y, u_s15_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc05052092004394b)) u_s15_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h20882996ddda06b0)) u_s15_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc05052092004394b)) u_s15_g3_p0 (.addr(word_addr[5:0]), .out(u_s15_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h20882996ddda06b0)) u_s15_g3_p1 (.addr(word_addr[5:0]), .out(u_s15_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[15] = u_s15_g0_p0_y; lane_b1[15] = u_s15_g0_p1_y; end
      2'd1: begin lane_b0[15] = u_s15_g1_p0_y; lane_b1[15] = u_s15_g1_p1_y; end
      2'd2: begin lane_b0[15] = u_s15_g2_p0_y; lane_b1[15] = u_s15_g2_p1_y; end
      2'd3: begin lane_b0[15] = u_s15_g3_p0_y; lane_b1[15] = u_s15_g3_p1_y; end
      default: begin lane_b0[15] = 1'b0; lane_b1[15] = 1'b0; end
    endcase
  end
  wire u_s16_g0_p0_y, u_s16_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0cb0a72d4691d180)) u_s16_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hd10d50d229602e0b)) u_s16_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0cb0a72d4691d180)) u_s16_g0_p0 (.addr(word_addr[5:0]), .out(u_s16_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hd10d50d229602e0b)) u_s16_g0_p1 (.addr(word_addr[5:0]), .out(u_s16_g0_p1_y));
`endif
  wire u_s16_g1_p0_y, u_s16_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hb2a48ca874be18a0)) u_s16_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4d1871168a01e747)) u_s16_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hb2a48ca874be18a0)) u_s16_g1_p0 (.addr(word_addr[5:0]), .out(u_s16_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h4d1871168a01e747)) u_s16_g1_p1 (.addr(word_addr[5:0]), .out(u_s16_g1_p1_y));
`endif
  wire u_s16_g2_p0_y, u_s16_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6856ab220a4aa160)) u_s16_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h97a94091f5b01e15)) u_s16_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6856ab220a4aa160)) u_s16_g2_p0 (.addr(word_addr[5:0]), .out(u_s16_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h97a94091f5b01e15)) u_s16_g2_p1 (.addr(word_addr[5:0]), .out(u_s16_g2_p1_y));
`endif
  wire u_s16_g3_p0_y, u_s16_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hd0b88929414818e0)) u_s16_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h294174522807c41d)) u_s16_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hd0b88929414818e0)) u_s16_g3_p0 (.addr(word_addr[5:0]), .out(u_s16_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h294174522807c41d)) u_s16_g3_p1 (.addr(word_addr[5:0]), .out(u_s16_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[16] = u_s16_g0_p0_y; lane_b1[16] = u_s16_g0_p1_y; end
      2'd1: begin lane_b0[16] = u_s16_g1_p0_y; lane_b1[16] = u_s16_g1_p1_y; end
      2'd2: begin lane_b0[16] = u_s16_g2_p0_y; lane_b1[16] = u_s16_g2_p1_y; end
      2'd3: begin lane_b0[16] = u_s16_g3_p0_y; lane_b1[16] = u_s16_g3_p1_y; end
      default: begin lane_b0[16] = 1'b0; lane_b1[16] = 1'b0; end
    endcase
  end
  wire u_s17_g0_p0_y, u_s17_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6057080516052a80)) u_s17_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h192090d089d2006f)) u_s17_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6057080516052a80)) u_s17_g0_p0 (.addr(word_addr[5:0]), .out(u_s17_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h192090d089d2006f)) u_s17_g0_p1 (.addr(word_addr[5:0]), .out(u_s17_g0_p1_y));
`endif
  wire u_s17_g1_p0_y, u_s17_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf800a661649c00b0)) u_s17_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h01ba098c1a413c4f)) u_s17_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf800a661649c00b0)) u_s17_g1_p0 (.addr(word_addr[5:0]), .out(u_s17_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h01ba098c1a413c4f)) u_s17_g1_p1 (.addr(word_addr[5:0]), .out(u_s17_g1_p1_y));
`endif
  wire u_s17_g2_p0_y, u_s17_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf60240c951503d8d)) u_s17_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h089cae360c8d0050)) u_s17_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf60240c951503d8d)) u_s17_g2_p0 (.addr(word_addr[5:0]), .out(u_s17_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h089cae360c8d0050)) u_s17_g2_p1 (.addr(word_addr[5:0]), .out(u_s17_g2_p1_y));
`endif
  wire u_s17_g3_p0_y, u_s17_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0a4464d280016416)) u_s17_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h54bb820d41dc09a9)) u_s17_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0a4464d280016416)) u_s17_g3_p0 (.addr(word_addr[5:0]), .out(u_s17_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h54bb820d41dc09a9)) u_s17_g3_p1 (.addr(word_addr[5:0]), .out(u_s17_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[17] = u_s17_g0_p0_y; lane_b1[17] = u_s17_g0_p1_y; end
      2'd1: begin lane_b0[17] = u_s17_g1_p0_y; lane_b1[17] = u_s17_g1_p1_y; end
      2'd2: begin lane_b0[17] = u_s17_g2_p0_y; lane_b1[17] = u_s17_g2_p1_y; end
      2'd3: begin lane_b0[17] = u_s17_g3_p0_y; lane_b1[17] = u_s17_g3_p1_y; end
      default: begin lane_b0[17] = 1'b0; lane_b1[17] = 1'b0; end
    endcase
  end
  wire u_s18_g0_p0_y, u_s18_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h16540d2d160ce480)) u_s18_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0929b050e8720016)) u_s18_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h16540d2d160ce480)) u_s18_g0_p0 (.addr(word_addr[5:0]), .out(u_s18_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0929b050e8720016)) u_s18_g0_p1 (.addr(word_addr[5:0]), .out(u_s18_g0_p1_y));
`endif
  wire u_s18_g1_p0_y, u_s18_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf8009871459c00b0)) u_s18_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h07be43048a41ed41)) u_s18_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf8009871459c00b0)) u_s18_g1_p0 (.addr(word_addr[5:0]), .out(u_s18_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h07be43048a41ed41)) u_s18_g1_p1 (.addr(word_addr[5:0]), .out(u_s18_g1_p1_y));
`endif
  wire u_s18_g2_p0_y, u_s18_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h15238048a0520b22)) u_s18_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h02d031a6540960d8)) u_s18_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h15238048a0520b22)) u_s18_g2_p0 (.addr(word_addr[5:0]), .out(u_s18_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h02d031a6540960d8)) u_s18_g2_p1 (.addr(word_addr[5:0]), .out(u_s18_g2_p1_y));
`endif
  wire u_s18_g3_p0_y, u_s18_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h08354322e281b3f6)) u_s18_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'hd50894491d0e0c09)) u_s18_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h08354322e281b3f6)) u_s18_g3_p0 (.addr(word_addr[5:0]), .out(u_s18_g3_p0_y));
  lut6_bit_plane #(.INIT(64'hd50894491d0e0c09)) u_s18_g3_p1 (.addr(word_addr[5:0]), .out(u_s18_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[18] = u_s18_g0_p0_y; lane_b1[18] = u_s18_g0_p1_y; end
      2'd1: begin lane_b0[18] = u_s18_g1_p0_y; lane_b1[18] = u_s18_g1_p1_y; end
      2'd2: begin lane_b0[18] = u_s18_g2_p0_y; lane_b1[18] = u_s18_g2_p1_y; end
      2'd3: begin lane_b0[18] = u_s18_g3_p0_y; lane_b1[18] = u_s18_g3_p1_y; end
      default: begin lane_b0[18] = 1'b0; lane_b1[18] = 1'b0; end
    endcase
  end
  wire u_s19_g0_p0_y, u_s19_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h024205050212e100)) u_s19_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h11214050a9c01c36)) u_s19_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h024205050212e100)) u_s19_g0_p0 (.addr(word_addr[5:0]), .out(u_s19_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h11214050a9c01c36)) u_s19_g0_p1 (.addr(word_addr[5:0]), .out(u_s19_g0_p1_y));
`endif
  wire u_s19_g1_p0_y, u_s19_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc000c4e8459e18a0)) u_s19_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h051b03108201e547)) u_s19_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc000c4e8459e18a0)) u_s19_g1_p0 (.addr(word_addr[5:0]), .out(u_s19_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h051b03108201e547)) u_s19_g1_p1 (.addr(word_addr[5:0]), .out(u_s19_g1_p1_y));
`endif
  wire u_s19_g2_p0_y, u_s19_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h696ba04880400c47)) u_s19_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h168057b5079d10b8)) u_s19_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h696ba04880400c47)) u_s19_g2_p0 (.addr(word_addr[5:0]), .out(u_s19_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h168057b5079d10b8)) u_s19_g2_p1 (.addr(word_addr[5:0]), .out(u_s19_g2_p1_y));
`endif
  wire u_s19_g3_p0_y, u_s19_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h002e410fb7858f00)) u_s19_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'hf500a800487030aa)) u_s19_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h002e410fb7858f00)) u_s19_g3_p0 (.addr(word_addr[5:0]), .out(u_s19_g3_p0_y));
  lut6_bit_plane #(.INIT(64'hf500a800487030aa)) u_s19_g3_p1 (.addr(word_addr[5:0]), .out(u_s19_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[19] = u_s19_g0_p0_y; lane_b1[19] = u_s19_g0_p1_y; end
      2'd1: begin lane_b0[19] = u_s19_g1_p0_y; lane_b1[19] = u_s19_g1_p1_y; end
      2'd2: begin lane_b0[19] = u_s19_g2_p0_y; lane_b1[19] = u_s19_g2_p1_y; end
      2'd3: begin lane_b0[19] = u_s19_g3_p0_y; lane_b1[19] = u_s19_g3_p1_y; end
      default: begin lane_b0[19] = 1'b0; lane_b1[19] = 1'b0; end
    endcase
  end
  wire u_s20_g0_p0_y, u_s20_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h26d201071619a480)) u_s20_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h912460f0a9c21a62)) u_s20_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h26d201071619a480)) u_s20_g0_p0 (.addr(word_addr[5:0]), .out(u_s20_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h912460f0a9c21a62)) u_s20_g0_p1 (.addr(word_addr[5:0]), .out(u_s20_g0_p1_y));
`endif
  wire u_s20_g1_p0_y, u_s20_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hb800acc1441c4208)) u_s20_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h03b503109241a967)) u_s20_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hb800acc1441c4208)) u_s20_g1_p0 (.addr(word_addr[5:0]), .out(u_s20_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h03b503109241a967)) u_s20_g1_p1 (.addr(word_addr[5:0]), .out(u_s20_g1_p1_y));
`endif
  wire u_s20_g2_p0_y, u_s20_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h11f10e0716154030)) u_s20_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h880830f0c8682a06)) u_s20_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h11f10e0716154030)) u_s20_g2_p0 (.addr(word_addr[5:0]), .out(u_s20_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h880830f0c8682a06)) u_s20_g2_p1 (.addr(word_addr[5:0]), .out(u_s20_g2_p1_y));
`endif
  wire u_s20_g3_p0_y, u_s20_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h603290014c3850a1)) u_s20_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0b8d01fe0282a152)) u_s20_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h603290014c3850a1)) u_s20_g3_p0 (.addr(word_addr[5:0]), .out(u_s20_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0b8d01fe0282a152)) u_s20_g3_p1 (.addr(word_addr[5:0]), .out(u_s20_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[20] = u_s20_g0_p0_y; lane_b1[20] = u_s20_g0_p1_y; end
      2'd1: begin lane_b0[20] = u_s20_g1_p0_y; lane_b1[20] = u_s20_g1_p1_y; end
      2'd2: begin lane_b0[20] = u_s20_g2_p0_y; lane_b1[20] = u_s20_g2_p1_y; end
      2'd3: begin lane_b0[20] = u_s20_g3_p0_y; lane_b1[20] = u_s20_g3_p1_y; end
      default: begin lane_b0[20] = 1'b0; lane_b1[20] = 1'b0; end
    endcase
  end
  wire u_s21_g0_p0_y, u_s21_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4e08c2119119a415)) u_s21_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h10f404622244186a)) u_s21_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4e08c2119119a415)) u_s21_g0_p0 (.addr(word_addr[5:0]), .out(u_s21_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h10f404622244186a)) u_s21_g0_p1 (.addr(word_addr[5:0]), .out(u_s21_g0_p1_y));
`endif
  wire u_s21_g1_p0_y, u_s21_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2f2a12270805ca05)) u_s21_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc094009097c230a8)) u_s21_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2f2a12270805ca05)) u_s21_g1_p0 (.addr(word_addr[5:0]), .out(u_s21_g1_p0_y));
  lut6_bit_plane #(.INIT(64'hc094009097c230a8)) u_s21_g1_p1 (.addr(word_addr[5:0]), .out(u_s21_g1_p1_y));
`endif
  wire u_s21_g2_p0_y, u_s21_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h11d41ea716193191)) u_s21_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h480be048e8c40a22)) u_s21_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h11d41ea716193191)) u_s21_g2_p0 (.addr(word_addr[5:0]), .out(u_s21_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h480be048e8c40a22)) u_s21_g2_p1 (.addr(word_addr[5:0]), .out(u_s21_g2_p1_y));
`endif
  wire u_s21_g3_p0_y, u_s21_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h500898415d1e08a8)) u_s21_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0993033682c0a750)) u_s21_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h500898415d1e08a8)) u_s21_g3_p0 (.addr(word_addr[5:0]), .out(u_s21_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0993033682c0a750)) u_s21_g3_p1 (.addr(word_addr[5:0]), .out(u_s21_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[21] = u_s21_g0_p0_y; lane_b1[21] = u_s21_g0_p1_y; end
      2'd1: begin lane_b0[21] = u_s21_g1_p0_y; lane_b1[21] = u_s21_g1_p1_y; end
      2'd2: begin lane_b0[21] = u_s21_g2_p0_y; lane_b1[21] = u_s21_g2_p1_y; end
      2'd3: begin lane_b0[21] = u_s21_g3_p0_y; lane_b1[21] = u_s21_g3_p1_y; end
      default: begin lane_b0[21] = 1'b0; lane_b1[21] = 1'b0; end
    endcase
  end
  wire u_s22_g0_p0_y, u_s22_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h96476cb14d4d3881)) u_s22_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h68a8800a80320540)) u_s22_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h96476cb14d4d3881)) u_s22_g0_p0 (.addr(word_addr[5:0]), .out(u_s22_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h68a8800a80320540)) u_s22_g0_p1 (.addr(word_addr[5:0]), .out(u_s22_g0_p1_y));
`endif
  wire u_s22_g1_p0_y, u_s22_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h784528c001260032)) u_s22_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h07821100ea095f05)) u_s22_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h784528c001260032)) u_s22_g1_p0 (.addr(word_addr[5:0]), .out(u_s22_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h07821100ea095f05)) u_s22_g1_p1 (.addr(word_addr[5:0]), .out(u_s22_g1_p1_y));
`endif
  wire u_s22_g2_p0_y, u_s22_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h692de450a8421b63)) u_s22_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h82c213a714bde49c)) u_s22_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h692de450a8421b63)) u_s22_g2_p0 (.addr(word_addr[5:0]), .out(u_s22_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h82c213a714bde49c)) u_s22_g2_p1 (.addr(word_addr[5:0]), .out(u_s22_g2_p1_y));
`endif
  wire u_s22_g3_p0_y, u_s22_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h01bb031c82e1b157)) u_s22_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'hfc04fc411d1e4008)) u_s22_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h01bb031c82e1b157)) u_s22_g3_p0 (.addr(word_addr[5:0]), .out(u_s22_g3_p0_y));
  lut6_bit_plane #(.INIT(64'hfc04fc411d1e4008)) u_s22_g3_p1 (.addr(word_addr[5:0]), .out(u_s22_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[22] = u_s22_g0_p0_y; lane_b1[22] = u_s22_g0_p1_y; end
      2'd1: begin lane_b0[22] = u_s22_g1_p0_y; lane_b1[22] = u_s22_g1_p1_y; end
      2'd2: begin lane_b0[22] = u_s22_g2_p0_y; lane_b1[22] = u_s22_g2_p1_y; end
      2'd3: begin lane_b0[22] = u_s22_g3_p0_y; lane_b1[22] = u_s22_g3_p1_y; end
      default: begin lane_b0[22] = 1'b0; lane_b1[22] = 1'b0; end
    endcase
  end
  wire u_s23_g0_p0_y, u_s23_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hd80d6058a8620e4f)) u_s23_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h06f29627441df0b0)) u_s23_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hd80d6058a8620e4f)) u_s23_g0_p0 (.addr(word_addr[5:0]), .out(u_s23_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h06f29627441df0b0)) u_s23_g0_p1 (.addr(word_addr[5:0]), .out(u_s23_g0_p1_y));
`endif
  wire u_s23_g1_p0_y, u_s23_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0095408ae224b145)) u_s23_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'hf860ac611d9a0e10)) u_s23_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0095408ae224b145)) u_s23_g1_p0 (.addr(word_addr[5:0]), .out(u_s23_g1_p0_y));
  lut6_bit_plane #(.INIT(64'hf860ac611d9a0e10)) u_s23_g1_p1 (.addr(word_addr[5:0]), .out(u_s23_g1_p1_y));
`endif
  wire u_s23_g2_p0_y, u_s23_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h10a20a45a280a078)) u_s23_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h61014118184b4901)) u_s23_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h10a20a45a280a078)) u_s23_g2_p0 (.addr(word_addr[5:0]), .out(u_s23_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h61014118184b4901)) u_s23_g2_p1 (.addr(word_addr[5:0]), .out(u_s23_g2_p1_y));
`endif
  wire u_s23_g3_p0_y, u_s23_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h50402c08508c0a98)) u_s23_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8734129280012461)) u_s23_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h50402c08508c0a98)) u_s23_g3_p0 (.addr(word_addr[5:0]), .out(u_s23_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h8734129280012461)) u_s23_g3_p1 (.addr(word_addr[5:0]), .out(u_s23_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[23] = u_s23_g0_p0_y; lane_b1[23] = u_s23_g0_p1_y; end
      2'd1: begin lane_b0[23] = u_s23_g1_p0_y; lane_b1[23] = u_s23_g1_p1_y; end
      2'd2: begin lane_b0[23] = u_s23_g2_p0_y; lane_b1[23] = u_s23_g2_p1_y; end
      2'd3: begin lane_b0[23] = u_s23_g3_p0_y; lane_b1[23] = u_s23_g3_p1_y; end
      default: begin lane_b0[23] = 1'b0; lane_b1[23] = 1'b0; end
    endcase
  end
  wire u_s24_g0_p0_y, u_s24_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0109b298e1628256)) u_s24_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6e720c241c1541a8)) u_s24_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0109b298e1628256)) u_s24_g0_p0 (.addr(word_addr[5:0]), .out(u_s24_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h6e720c241c1541a8)) u_s24_g0_p1 (.addr(word_addr[5:0]), .out(u_s24_g0_p1_y));
`endif
  wire u_s24_g1_p0_y, u_s24_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h01d9900efa6531ad)) u_s24_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb8260c4101100a00)) u_s24_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h01d9900efa6531ad)) u_s24_g1_p0 (.addr(word_addr[5:0]), .out(u_s24_g1_p0_y));
  lut6_bit_plane #(.INIT(64'hb8260c4101100a00)) u_s24_g1_p1 (.addr(word_addr[5:0]), .out(u_s24_g1_p1_y));
`endif
  wire u_s24_g2_p0_y, u_s24_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h42a80311000604a7)) u_s24_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h3814d86032503808)) u_s24_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h42a80311000604a7)) u_s24_g2_p0 (.addr(word_addr[5:0]), .out(u_s24_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h3814d86032503808)) u_s24_g2_p1 (.addr(word_addr[5:0]), .out(u_s24_g2_p1_y));
`endif
  wire u_s24_g3_p0_y, u_s24_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h080e120396116400)) u_s24_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'hd0602420014219fc)) u_s24_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h080e120396116400)) u_s24_g3_p0 (.addr(word_addr[5:0]), .out(u_s24_g3_p0_y));
  lut6_bit_plane #(.INIT(64'hd0602420014219fc)) u_s24_g3_p1 (.addr(word_addr[5:0]), .out(u_s24_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[24] = u_s24_g0_p0_y; lane_b1[24] = u_s24_g0_p1_y; end
      2'd1: begin lane_b0[24] = u_s24_g1_p0_y; lane_b1[24] = u_s24_g1_p1_y; end
      2'd2: begin lane_b0[24] = u_s24_g2_p0_y; lane_b1[24] = u_s24_g2_p1_y; end
      2'd3: begin lane_b0[24] = u_s24_g3_p0_y; lane_b1[24] = u_s24_g3_p1_y; end
      default: begin lane_b0[24] = 1'b0; lane_b1[24] = 1'b0; end
    endcase
  end
  wire u_s25_g0_p0_y, u_s25_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h200f28d068460bc7)) u_s25_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0ff0170614899030)) u_s25_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h200f28d068460bc7)) u_s25_g0_p0 (.addr(word_addr[5:0]), .out(u_s25_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0ff0170614899030)) u_s25_g0_p1 (.addr(word_addr[5:0]), .out(u_s25_g0_p1_y));
`endif
  wire u_s25_g1_p0_y, u_s25_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h009490ae62c49160)) u_s25_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h74226f410c336c08)) u_s25_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h009490ae62c49160)) u_s25_g1_p0 (.addr(word_addr[5:0]), .out(u_s25_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h74226f410c336c08)) u_s25_g1_p1 (.addr(word_addr[5:0]), .out(u_s25_g1_p1_y));
`endif
  wire u_s25_g2_p0_y, u_s25_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h840ae3e2220446aa)) u_s25_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h59200c089d192905)) u_s25_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h840ae3e2220446aa)) u_s25_g2_p0 (.addr(word_addr[5:0]), .out(u_s25_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h59200c089d192905)) u_s25_g2_p1 (.addr(word_addr[5:0]), .out(u_s25_g2_p1_y));
`endif
  wire u_s25_g3_p0_y, u_s25_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h81416d5860e43920)) u_s25_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h362c90029c114080)) u_s25_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h81416d5860e43920)) u_s25_g3_p0 (.addr(word_addr[5:0]), .out(u_s25_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h362c90029c114080)) u_s25_g3_p1 (.addr(word_addr[5:0]), .out(u_s25_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[25] = u_s25_g0_p0_y; lane_b1[25] = u_s25_g0_p1_y; end
      2'd1: begin lane_b0[25] = u_s25_g1_p0_y; lane_b1[25] = u_s25_g1_p1_y; end
      2'd2: begin lane_b0[25] = u_s25_g2_p0_y; lane_b1[25] = u_s25_g2_p1_y; end
      2'd3: begin lane_b0[25] = u_s25_g3_p0_y; lane_b1[25] = u_s25_g3_p1_y; end
      default: begin lane_b0[25] = 1'b0; lane_b1[25] = 1'b0; end
    endcase
  end
  wire u_s26_g0_p0_y, u_s26_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'he70e631d5268a48c)) u_s26_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h00309cc0a4101932)) u_s26_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'he70e631d5268a48c)) u_s26_g0_p0 (.addr(word_addr[5:0]), .out(u_s26_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h00309cc0a4101932)) u_s26_g0_p1 (.addr(word_addr[5:0]), .out(u_s26_g0_p1_y));
`endif
  wire u_s26_g1_p0_y, u_s26_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h145b420144265308)) u_s26_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'ha38491b298c184b2)) u_s26_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h145b420144265308)) u_s26_g1_p0 (.addr(word_addr[5:0]), .out(u_s26_g1_p0_y));
  lut6_bit_plane #(.INIT(64'ha38491b298c184b2)) u_s26_g1_p1 (.addr(word_addr[5:0]), .out(u_s26_g1_p1_y));
`endif
  wire u_s26_g2_p0_y, u_s26_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4722220080036418)) u_s26_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h10c4546c5b3c8100)) u_s26_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4722220080036418)) u_s26_g2_p0 (.addr(word_addr[5:0]), .out(u_s26_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h10c4546c5b3c8100)) u_s26_g2_p1 (.addr(word_addr[5:0]), .out(u_s26_g2_p1_y));
`endif
  wire u_s26_g3_p0_y, u_s26_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h000284cc20004010)) u_s26_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h33541122c3498e27)) u_s26_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h000284cc20004010)) u_s26_g3_p0 (.addr(word_addr[5:0]), .out(u_s26_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h33541122c3498e27)) u_s26_g3_p1 (.addr(word_addr[5:0]), .out(u_s26_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[26] = u_s26_g0_p0_y; lane_b1[26] = u_s26_g0_p1_y; end
      2'd1: begin lane_b0[26] = u_s26_g1_p0_y; lane_b1[26] = u_s26_g1_p1_y; end
      2'd2: begin lane_b0[26] = u_s26_g2_p0_y; lane_b1[26] = u_s26_g2_p1_y; end
      2'd3: begin lane_b0[26] = u_s26_g3_p0_y; lane_b1[26] = u_s26_g3_p1_y; end
      default: begin lane_b0[26] = 1'b0; lane_b1[26] = 1'b0; end
    endcase
  end
  wire u_s27_g0_p0_y, u_s27_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h030970110841b8a5)) u_s27_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h20c08922e41c4248)) u_s27_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h030970110841b8a5)) u_s27_g0_p0 (.addr(word_addr[5:0]), .out(u_s27_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h20c08922e41c4248)) u_s27_g0_p1 (.addr(word_addr[5:0]), .out(u_s27_g0_p1_y));
`endif
  wire u_s27_g1_p0_y, u_s27_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h183d6ae0d02641d8)) u_s27_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'he1c0951c2fc12e22)) u_s27_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h183d6ae0d02641d8)) u_s27_g1_p0 (.addr(word_addr[5:0]), .out(u_s27_g1_p0_y));
  lut6_bit_plane #(.INIT(64'he1c0951c2fc12e22)) u_s27_g1_p1 (.addr(word_addr[5:0]), .out(u_s27_g1_p1_y));
`endif
  wire u_s27_g2_p0_y, u_s27_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h004359441469018c)) u_s27_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h74200021a0028031)) u_s27_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h004359441469018c)) u_s27_g2_p0 (.addr(word_addr[5:0]), .out(u_s27_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h74200021a0028031)) u_s27_g2_p1 (.addr(word_addr[5:0]), .out(u_s27_g2_p1_y));
`endif
  wire u_s27_g3_p0_y, u_s27_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h3a6512a3412e84a4)) u_s27_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h440200080c506252)) u_s27_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h3a6512a3412e84a4)) u_s27_g3_p0 (.addr(word_addr[5:0]), .out(u_s27_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h440200080c506252)) u_s27_g3_p1 (.addr(word_addr[5:0]), .out(u_s27_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[27] = u_s27_g0_p0_y; lane_b1[27] = u_s27_g0_p1_y; end
      2'd1: begin lane_b0[27] = u_s27_g1_p0_y; lane_b1[27] = u_s27_g1_p1_y; end
      2'd2: begin lane_b0[27] = u_s27_g2_p0_y; lane_b1[27] = u_s27_g2_p1_y; end
      2'd3: begin lane_b0[27] = u_s27_g3_p0_y; lane_b1[27] = u_s27_g3_p1_y; end
      default: begin lane_b0[27] = 1'b0; lane_b1[27] = 1'b0; end
    endcase
  end
  wire u_s28_g0_p0_y, u_s28_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h806d411119a22b80)) u_s28_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2090a2caa4045458)) u_s28_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h806d411119a22b80)) u_s28_g0_p0 (.addr(word_addr[5:0]), .out(u_s28_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h2090a2caa4045458)) u_s28_g0_p1 (.addr(word_addr[5:0]), .out(u_s28_g0_p1_y));
`endif
  wire u_s28_g1_p0_y, u_s28_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h3e05a03a41a60309)) u_s28_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h016847808a006c00)) u_s28_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h3e05a03a41a60309)) u_s28_g1_p0 (.addr(word_addr[5:0]), .out(u_s28_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h016847808a006c00)) u_s28_g1_p1 (.addr(word_addr[5:0]), .out(u_s28_g1_p1_y));
`endif
  wire u_s28_g2_p0_y, u_s28_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h061024b028940eb0)) u_s28_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb8a81840c7600045)) u_s28_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h061024b028940eb0)) u_s28_g2_p0 (.addr(word_addr[5:0]), .out(u_s28_g2_p0_y));
  lut6_bit_plane #(.INIT(64'hb8a81840c7600045)) u_s28_g2_p1 (.addr(word_addr[5:0]), .out(u_s28_g2_p1_y));
`endif
  wire u_s28_g3_p0_y, u_s28_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5102895848e31458)) u_s28_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h22e810a7a70029a0)) u_s28_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5102895848e31458)) u_s28_g3_p0 (.addr(word_addr[5:0]), .out(u_s28_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h22e810a7a70029a0)) u_s28_g3_p1 (.addr(word_addr[5:0]), .out(u_s28_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[28] = u_s28_g0_p0_y; lane_b1[28] = u_s28_g0_p1_y; end
      2'd1: begin lane_b0[28] = u_s28_g1_p0_y; lane_b1[28] = u_s28_g1_p1_y; end
      2'd2: begin lane_b0[28] = u_s28_g2_p0_y; lane_b1[28] = u_s28_g2_p1_y; end
      2'd3: begin lane_b0[28] = u_s28_g3_p0_y; lane_b1[28] = u_s28_g3_p1_y; end
      default: begin lane_b0[28] = 1'b0; lane_b1[28] = 1'b0; end
    endcase
  end
  wire u_s29_g0_p0_y, u_s29_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8500231b0b406a6c)) u_s29_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5258d8a0b41c0183)) u_s29_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8500231b0b406a6c)) u_s29_g0_p0 (.addr(word_addr[5:0]), .out(u_s29_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h5258d8a0b41c0183)) u_s29_g0_p1 (.addr(word_addr[5:0]), .out(u_s29_g0_p1_y));
`endif
  wire u_s29_g1_p0_y, u_s29_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hd05148014526738c)) u_s29_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h058c921220198c33)) u_s29_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hd05148014526738c)) u_s29_g1_p0 (.addr(word_addr[5:0]), .out(u_s29_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h058c921220198c33)) u_s29_g1_p1 (.addr(word_addr[5:0]), .out(u_s29_g1_p1_y));
`endif
  wire u_s29_g2_p0_y, u_s29_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2550c40a18349920)) u_s29_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0a222a2464002404)) u_s29_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2550c40a18349920)) u_s29_g2_p0 (.addr(word_addr[5:0]), .out(u_s29_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0a222a2464002404)) u_s29_g2_p1 (.addr(word_addr[5:0]), .out(u_s29_g2_p1_y));
`endif
  wire u_s29_g3_p0_y, u_s29_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h10d0010020c5906d)) u_s29_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6501889744020910)) u_s29_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h10d0010020c5906d)) u_s29_g3_p0 (.addr(word_addr[5:0]), .out(u_s29_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h6501889744020910)) u_s29_g3_p1 (.addr(word_addr[5:0]), .out(u_s29_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[29] = u_s29_g0_p0_y; lane_b1[29] = u_s29_g0_p1_y; end
      2'd1: begin lane_b0[29] = u_s29_g1_p0_y; lane_b1[29] = u_s29_g1_p1_y; end
      2'd2: begin lane_b0[29] = u_s29_g2_p0_y; lane_b1[29] = u_s29_g2_p1_y; end
      2'd3: begin lane_b0[29] = u_s29_g3_p0_y; lane_b1[29] = u_s29_g3_p1_y; end
      default: begin lane_b0[29] = 1'b0; lane_b1[29] = 1'b0; end
    endcase
  end
  wire u_s30_g0_p0_y, u_s30_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8593045289433064)) u_s30_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h3244882552144108)) u_s30_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8593045289433064)) u_s30_g0_p0 (.addr(word_addr[5:0]), .out(u_s30_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h3244882552144108)) u_s30_g0_p1 (.addr(word_addr[5:0]), .out(u_s30_g0_p1_y));
`endif
  wire u_s30_g1_p0_y, u_s30_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h187101108d43742a)) u_s30_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8308c6e860180800)) u_s30_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h187101108d43742a)) u_s30_g1_p0 (.addr(word_addr[5:0]), .out(u_s30_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h8308c6e860180800)) u_s30_g1_p1 (.addr(word_addr[5:0]), .out(u_s30_g1_p1_y));
`endif
  wire u_s30_g2_p0_y, u_s30_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'ha514601a281f7b00)) u_s30_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1ae9180412200056)) u_s30_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'ha514601a281f7b00)) u_s30_g2_p0 (.addr(word_addr[5:0]), .out(u_s30_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1ae9180412200056)) u_s30_g2_p1 (.addr(word_addr[5:0]), .out(u_s30_g2_p1_y));
`endif
  wire u_s30_g3_p0_y, u_s30_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h9d5456e830d5210c)) u_s30_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h60898917ca2a88a0)) u_s30_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h9d5456e830d5210c)) u_s30_g3_p0 (.addr(word_addr[5:0]), .out(u_s30_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h60898917ca2a88a0)) u_s30_g3_p1 (.addr(word_addr[5:0]), .out(u_s30_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[30] = u_s30_g0_p0_y; lane_b1[30] = u_s30_g0_p1_y; end
      2'd1: begin lane_b0[30] = u_s30_g1_p0_y; lane_b1[30] = u_s30_g1_p1_y; end
      2'd2: begin lane_b0[30] = u_s30_g2_p0_y; lane_b1[30] = u_s30_g2_p1_y; end
      2'd3: begin lane_b0[30] = u_s30_g3_p0_y; lane_b1[30] = u_s30_g3_p1_y; end
      default: begin lane_b0[30] = 1'b0; lane_b1[30] = 1'b0; end
    endcase
  end
  wire u_s31_g0_p0_y, u_s31_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h48252734d8f012a0)) u_s31_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h101800830207681a)) u_s31_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h48252734d8f012a0)) u_s31_g0_p0 (.addr(word_addr[5:0]), .out(u_s31_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h101800830207681a)) u_s31_g0_p1 (.addr(word_addr[5:0]), .out(u_s31_g0_p1_y));
`endif
  wire u_s31_g1_p0_y, u_s31_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h7a414e2802ae1c88)) u_s31_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0580319289118077)) u_s31_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h7a414e2802ae1c88)) u_s31_g1_p0 (.addr(word_addr[5:0]), .out(u_s31_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0580319289118077)) u_s31_g1_p1 (.addr(word_addr[5:0]), .out(u_s31_g1_p1_y));
`endif
  wire u_s31_g2_p0_y, u_s31_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h24c3114c84a1050a)) u_s31_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h532400314948c851)) u_s31_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h24c3114c84a1050a)) u_s31_g2_p0 (.addr(word_addr[5:0]), .out(u_s31_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h532400314948c851)) u_s31_g2_p1 (.addr(word_addr[5:0]), .out(u_s31_g2_p1_y));
`endif
  wire u_s31_g3_p0_y, u_s31_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0ae11d04808806b2)) u_s31_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc41420296615294c)) u_s31_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0ae11d04808806b2)) u_s31_g3_p0 (.addr(word_addr[5:0]), .out(u_s31_g3_p0_y));
  lut6_bit_plane #(.INIT(64'hc41420296615294c)) u_s31_g3_p1 (.addr(word_addr[5:0]), .out(u_s31_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[31] = u_s31_g0_p0_y; lane_b1[31] = u_s31_g0_p1_y; end
      2'd1: begin lane_b0[31] = u_s31_g1_p0_y; lane_b1[31] = u_s31_g1_p1_y; end
      2'd2: begin lane_b0[31] = u_s31_g2_p0_y; lane_b1[31] = u_s31_g2_p1_y; end
      2'd3: begin lane_b0[31] = u_s31_g3_p0_y; lane_b1[31] = u_s31_g3_p1_y; end
      default: begin lane_b0[31] = 1'b0; lane_b1[31] = 1'b0; end
    endcase
  end
  wire u_s32_g0_p0_y, u_s32_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h02540e35042ba294)) u_s32_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h582bf040f8d0596b)) u_s32_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h02540e35042ba294)) u_s32_g0_p0 (.addr(word_addr[5:0]), .out(u_s32_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h582bf040f8d0596b)) u_s32_g0_p1 (.addr(word_addr[5:0]), .out(u_s32_g0_p1_y));
`endif
  wire u_s32_g1_p0_y, u_s32_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf1452d08b597a980)) u_s32_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0c3252b04a081645)) u_s32_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf1452d08b597a980)) u_s32_g1_p0 (.addr(word_addr[5:0]), .out(u_s32_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0c3252b04a081645)) u_s32_g1_p1 (.addr(word_addr[5:0]), .out(u_s32_g1_p1_y));
`endif
  wire u_s32_g2_p0_y, u_s32_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hb180054c56146788)) u_s32_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h46384291a9499047)) u_s32_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hb180054c56146788)) u_s32_g2_p0 (.addr(word_addr[5:0]), .out(u_s32_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h46384291a9499047)) u_s32_g2_p1 (.addr(word_addr[5:0]), .out(u_s32_g2_p1_y));
`endif
  wire u_s32_g3_p0_y, u_s32_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'ha416b491e0c948a8)) u_s32_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h12e90b261926a557)) u_s32_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'ha416b491e0c948a8)) u_s32_g3_p0 (.addr(word_addr[5:0]), .out(u_s32_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h12e90b261926a557)) u_s32_g3_p1 (.addr(word_addr[5:0]), .out(u_s32_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[32] = u_s32_g0_p0_y; lane_b1[32] = u_s32_g0_p1_y; end
      2'd1: begin lane_b0[32] = u_s32_g1_p0_y; lane_b1[32] = u_s32_g1_p1_y; end
      2'd2: begin lane_b0[32] = u_s32_g2_p0_y; lane_b1[32] = u_s32_g2_p1_y; end
      2'd3: begin lane_b0[32] = u_s32_g3_p0_y; lane_b1[32] = u_s32_g3_p1_y; end
      default: begin lane_b0[32] = 1'b0; lane_b1[32] = 1'b0; end
    endcase
  end
  wire u_s33_g0_p0_y, u_s33_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6001882010166dc5)) u_s33_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h128865d76d089200)) u_s33_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6001882010166dc5)) u_s33_g0_p0 (.addr(word_addr[5:0]), .out(u_s33_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h128865d76d089200)) u_s33_g0_p1 (.addr(word_addr[5:0]), .out(u_s33_g0_p1_y));
`endif
  wire u_s33_g1_p0_y, u_s33_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'ha03a10208a1c3265)) u_s33_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1f4160c654a28598)) u_s33_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'ha03a10208a1c3265)) u_s33_g1_p0 (.addr(word_addr[5:0]), .out(u_s33_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h1f4160c654a28598)) u_s33_g1_p1 (.addr(word_addr[5:0]), .out(u_s33_g1_p1_y));
`endif
  wire u_s33_g2_p0_y, u_s33_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf10280482636030c)) u_s33_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0c3426b2598198f2)) u_s33_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf10280482636030c)) u_s33_g2_p0 (.addr(word_addr[5:0]), .out(u_s33_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0c3426b2598198f2)) u_s33_g2_p1 (.addr(word_addr[5:0]), .out(u_s33_g2_p1_y));
`endif
  wire u_s33_g3_p0_y, u_s33_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8c54d014230347e3)) u_s33_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h73010ba1406c081c)) u_s33_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8c54d014230347e3)) u_s33_g3_p0 (.addr(word_addr[5:0]), .out(u_s33_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h73010ba1406c081c)) u_s33_g3_p1 (.addr(word_addr[5:0]), .out(u_s33_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[33] = u_s33_g0_p0_y; lane_b1[33] = u_s33_g0_p1_y; end
      2'd1: begin lane_b0[33] = u_s33_g1_p0_y; lane_b1[33] = u_s33_g1_p1_y; end
      2'd2: begin lane_b0[33] = u_s33_g2_p0_y; lane_b1[33] = u_s33_g2_p1_y; end
      2'd3: begin lane_b0[33] = u_s33_g3_p0_y; lane_b1[33] = u_s33_g3_p1_y; end
      default: begin lane_b0[33] = 1'b0; lane_b1[33] = 1'b0; end
    endcase
  end
  wire u_s34_g0_p0_y, u_s34_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h08aa7583cc509222)) u_s34_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h02408828022d694c)) u_s34_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h08aa7583cc509222)) u_s34_g0_p0 (.addr(word_addr[5:0]), .out(u_s34_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h02408828022d694c)) u_s34_g0_p1 (.addr(word_addr[5:0]), .out(u_s34_g0_p1_y));
`endif
  wire u_s34_g1_p0_y, u_s34_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h41f342b44460b13e)) u_s34_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h90042943191e0a00)) u_s34_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h41f342b44460b13e)) u_s34_g1_p0 (.addr(word_addr[5:0]), .out(u_s34_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h90042943191e0a00)) u_s34_g1_p1 (.addr(word_addr[5:0]), .out(u_s34_g1_p1_y));
`endif
  wire u_s34_g2_p0_y, u_s34_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0c2d2492e8c21802)) u_s34_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'hf0c2884c1605a68c)) u_s34_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0c2d2492e8c21802)) u_s34_g2_p0 (.addr(word_addr[5:0]), .out(u_s34_g2_p0_y));
  lut6_bit_plane #(.INIT(64'hf0c2884c1605a68c)) u_s34_g2_p1 (.addr(word_addr[5:0]), .out(u_s34_g2_p1_y));
`endif
  wire u_s34_g3_p0_y, u_s34_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h018140200044a155)) u_s34_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'hcc401d46678048a0)) u_s34_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h018140200044a155)) u_s34_g3_p0 (.addr(word_addr[5:0]), .out(u_s34_g3_p0_y));
  lut6_bit_plane #(.INIT(64'hcc401d46678048a0)) u_s34_g3_p1 (.addr(word_addr[5:0]), .out(u_s34_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[34] = u_s34_g0_p0_y; lane_b1[34] = u_s34_g0_p1_y; end
      2'd1: begin lane_b0[34] = u_s34_g1_p0_y; lane_b1[34] = u_s34_g1_p1_y; end
      2'd2: begin lane_b0[34] = u_s34_g2_p0_y; lane_b1[34] = u_s34_g2_p1_y; end
      2'd3: begin lane_b0[34] = u_s34_g3_p0_y; lane_b1[34] = u_s34_g3_p1_y; end
      default: begin lane_b0[34] = 1'b0; lane_b1[34] = 1'b0; end
    endcase
  end
  wire u_s35_g0_p0_y, u_s35_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h49254011ad40a703)) u_s35_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h14d011a612b548d8)) u_s35_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h49254011ad40a703)) u_s35_g0_p0 (.addr(word_addr[5:0]), .out(u_s35_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h14d011a612b548d8)) u_s35_g0_p1 (.addr(word_addr[5:0]), .out(u_s35_g0_p1_y));
`endif
  wire u_s35_g1_p0_y, u_s35_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00ca02245625a9de)) u_s35_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8400fcc001484201)) u_s35_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00ca02245625a9de)) u_s35_g1_p0 (.addr(word_addr[5:0]), .out(u_s35_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h8400fcc001484201)) u_s35_g1_p1 (.addr(word_addr[5:0]), .out(u_s35_g1_p1_y));
`endif
  wire u_s35_g2_p0_y, u_s35_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h02902f91528dc490)) u_s35_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'ha969806ca060010c)) u_s35_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h02902f91528dc490)) u_s35_g2_p0 (.addr(word_addr[5:0]), .out(u_s35_g2_p0_y));
  lut6_bit_plane #(.INIT(64'ha969806ca060010c)) u_s35_g2_p1 (.addr(word_addr[5:0]), .out(u_s35_g2_p1_y));
`endif
  wire u_s35_g3_p0_y, u_s35_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h500321615024489c)) u_s35_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h808c040083423661)) u_s35_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h500321615024489c)) u_s35_g3_p0 (.addr(word_addr[5:0]), .out(u_s35_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h808c040083423661)) u_s35_g3_p1 (.addr(word_addr[5:0]), .out(u_s35_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[35] = u_s35_g0_p0_y; lane_b1[35] = u_s35_g0_p1_y; end
      2'd1: begin lane_b0[35] = u_s35_g1_p0_y; lane_b1[35] = u_s35_g1_p1_y; end
      2'd2: begin lane_b0[35] = u_s35_g2_p0_y; lane_b1[35] = u_s35_g2_p1_y; end
      2'd3: begin lane_b0[35] = u_s35_g3_p0_y; lane_b1[35] = u_s35_g3_p1_y; end
      default: begin lane_b0[35] = 1'b0; lane_b1[35] = 1'b0; end
    endcase
  end
  wire u_s36_g0_p0_y, u_s36_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h02f2966001156604)) u_s36_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h15040891d8888943)) u_s36_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h02f2966001156604)) u_s36_g0_p0 (.addr(word_addr[5:0]), .out(u_s36_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h15040891d8888943)) u_s36_g0_p1 (.addr(word_addr[5:0]), .out(u_s36_g0_p1_y));
`endif
  wire u_s36_g1_p0_y, u_s36_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'he42cc81031861a90)) u_s36_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h011013c20a612006)) u_s36_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'he42cc81031861a90)) u_s36_g1_p0 (.addr(word_addr[5:0]), .out(u_s36_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h011013c20a612006)) u_s36_g1_p1 (.addr(word_addr[5:0]), .out(u_s36_g1_p1_y));
`endif
  wire u_s36_g2_p0_y, u_s36_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00800b201415a680)) u_s36_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0d2100ca81c21903)) u_s36_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00800b201415a680)) u_s36_g2_p0 (.addr(word_addr[5:0]), .out(u_s36_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0d2100ca81c21903)) u_s36_g2_p1 (.addr(word_addr[5:0]), .out(u_s36_g2_p1_y));
`endif
  wire u_s36_g3_p0_y, u_s36_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hb040086970024888)) u_s36_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0180001084400347)) u_s36_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hb040086970024888)) u_s36_g3_p0 (.addr(word_addr[5:0]), .out(u_s36_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0180001084400347)) u_s36_g3_p1 (.addr(word_addr[5:0]), .out(u_s36_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[36] = u_s36_g0_p0_y; lane_b1[36] = u_s36_g0_p1_y; end
      2'd1: begin lane_b0[36] = u_s36_g1_p0_y; lane_b1[36] = u_s36_g1_p1_y; end
      2'd2: begin lane_b0[36] = u_s36_g2_p0_y; lane_b1[36] = u_s36_g2_p1_y; end
      2'd3: begin lane_b0[36] = u_s36_g3_p0_y; lane_b1[36] = u_s36_g3_p1_y; end
      default: begin lane_b0[36] = 1'b0; lane_b1[36] = 1'b0; end
    endcase
  end
  wire u_s37_g0_p0_y, u_s37_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0ec2112543818074)) u_s37_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h700d0888884a3b03)) u_s37_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0ec2112543818074)) u_s37_g0_p0 (.addr(word_addr[5:0]), .out(u_s37_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h700d0888884a3b03)) u_s37_g0_p1 (.addr(word_addr[5:0]), .out(u_s37_g0_p1_y));
`endif
  wire u_s37_g1_p0_y, u_s37_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'he0092c4815820024)) u_s37_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h01300314ca049443)) u_s37_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'he0092c4815820024)) u_s37_g1_p0 (.addr(word_addr[5:0]), .out(u_s37_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h01300314ca049443)) u_s37_g1_p1 (.addr(word_addr[5:0]), .out(u_s37_g1_p1_y));
`endif
  wire u_s37_g2_p0_y, u_s37_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h628624001005c4c0)) u_s37_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8c29100f20280023)) u_s37_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h628624001005c4c0)) u_s37_g2_p0 (.addr(word_addr[5:0]), .out(u_s37_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h8c29100f20280023)) u_s37_g2_p1 (.addr(word_addr[5:0]), .out(u_s37_g2_p1_y));
`endif
  wire u_s37_g3_p0_y, u_s37_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h186050c444220600)) u_s37_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h019c8320234020c1)) u_s37_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h186050c444220600)) u_s37_g3_p0 (.addr(word_addr[5:0]), .out(u_s37_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h019c8320234020c1)) u_s37_g3_p1 (.addr(word_addr[5:0]), .out(u_s37_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[37] = u_s37_g0_p0_y; lane_b1[37] = u_s37_g0_p1_y; end
      2'd1: begin lane_b0[37] = u_s37_g1_p0_y; lane_b1[37] = u_s37_g1_p1_y; end
      2'd2: begin lane_b0[37] = u_s37_g2_p0_y; lane_b1[37] = u_s37_g2_p1_y; end
      2'd3: begin lane_b0[37] = u_s37_g3_p0_y; lane_b1[37] = u_s37_g3_p1_y; end
      default: begin lane_b0[37] = 1'b0; lane_b1[37] = 1'b0; end
    endcase
  end
  wire u_s38_g0_p0_y, u_s38_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h83c21fe5543c0084)) u_s38_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h740da01089428f23)) u_s38_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h83c21fe5543c0084)) u_s38_g0_p0 (.addr(word_addr[5:0]), .out(u_s38_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h740da01089428f23)) u_s38_g0_p1 (.addr(word_addr[5:0]), .out(u_s38_g0_p1_y));
`endif
  wire u_s38_g1_p0_y, u_s38_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h7a00bc61200a08b2)) u_s38_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h00bb038ec201b345)) u_s38_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h7a00bc61200a08b2)) u_s38_g1_p0 (.addr(word_addr[5:0]), .out(u_s38_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h00bb038ec201b345)) u_s38_g1_p1 (.addr(word_addr[5:0]), .out(u_s38_g1_p1_y));
`endif
  wire u_s38_g2_p0_y, u_s38_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc9214078a8420903)) u_s38_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h12d01f075495809c)) u_s38_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc9214078a8420903)) u_s38_g2_p0 (.addr(word_addr[5:0]), .out(u_s38_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h12d01f075495809c)) u_s38_g2_p1 (.addr(word_addr[5:0]), .out(u_s38_g2_p1_y));
`endif
  wire u_s38_g3_p0_y, u_s38_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h01d9039282c0a355)) u_s38_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'hfe20ac68742a4888)) u_s38_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h01d9039282c0a355)) u_s38_g3_p0 (.addr(word_addr[5:0]), .out(u_s38_g3_p0_y));
  lut6_bit_plane #(.INIT(64'hfe20ac68742a4888)) u_s38_g3_p1 (.addr(word_addr[5:0]), .out(u_s38_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[38] = u_s38_g0_p0_y; lane_b1[38] = u_s38_g0_p1_y; end
      2'd1: begin lane_b0[38] = u_s38_g1_p0_y; lane_b1[38] = u_s38_g1_p1_y; end
      2'd2: begin lane_b0[38] = u_s38_g2_p0_y; lane_b1[38] = u_s38_g2_p1_y; end
      2'd3: begin lane_b0[38] = u_s38_g3_p0_y; lane_b1[38] = u_s38_g3_p1_y; end
      default: begin lane_b0[38] = 1'b0; lane_b1[38] = 1'b0; end
    endcase
  end
  wire u_s39_g0_p0_y, u_s39_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h7055c820b2180583)) u_s39_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808275048a10254)) u_s39_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h7055c820b2180583)) u_s39_g0_p0 (.addr(word_addr[5:0]), .out(u_s39_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0808275048a10254)) u_s39_g0_p1 (.addr(word_addr[5:0]), .out(u_s39_g0_p1_y));
`endif
  wire u_s39_g1_p0_y, u_s39_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h10b809408f591163)) u_s39_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6245540820028404)) u_s39_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h10b809408f591163)) u_s39_g1_p0 (.addr(word_addr[5:0]), .out(u_s39_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h6245540820028404)) u_s39_g1_p1 (.addr(word_addr[5:0]), .out(u_s39_g1_p1_y));
`endif
  wire u_s39_g2_p0_y, u_s39_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00894070090eec03)) u_s39_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'hbe749307245113a0)) u_s39_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00894070090eec03)) u_s39_g2_p0 (.addr(word_addr[5:0]), .out(u_s39_g2_p0_y));
  lut6_bit_plane #(.INIT(64'hbe749307245113a0)) u_s39_g2_p1 (.addr(word_addr[5:0]), .out(u_s39_g2_p1_y));
`endif
  wire u_s39_g3_p0_y, u_s39_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h045b33070101e144)) u_s39_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'hbba0c4e81cce0480)) u_s39_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h045b33070101e144)) u_s39_g3_p0 (.addr(word_addr[5:0]), .out(u_s39_g3_p0_y));
  lut6_bit_plane #(.INIT(64'hbba0c4e81cce0480)) u_s39_g3_p1 (.addr(word_addr[5:0]), .out(u_s39_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[39] = u_s39_g0_p0_y; lane_b1[39] = u_s39_g0_p1_y; end
      2'd1: begin lane_b0[39] = u_s39_g1_p0_y; lane_b1[39] = u_s39_g1_p1_y; end
      2'd2: begin lane_b0[39] = u_s39_g2_p0_y; lane_b1[39] = u_s39_g2_p1_y; end
      2'd3: begin lane_b0[39] = u_s39_g3_p0_y; lane_b1[39] = u_s39_g3_p1_y; end
      default: begin lane_b0[39] = 1'b0; lane_b1[39] = 1'b0; end
    endcase
  end
  wire u_s40_g0_p0_y, u_s40_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2489c4aaa5048d02)) u_s40_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h09761b05008032ac)) u_s40_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2489c4aaa5048d02)) u_s40_g0_p0 (.addr(word_addr[5:0]), .out(u_s40_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h09761b05008032ac)) u_s40_g0_p1 (.addr(word_addr[5:0]), .out(u_s40_g0_p1_y));
`endif
  wire u_s40_g1_p0_y, u_s40_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h060043964a614043)) u_s40_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h606f940914022f08)) u_s40_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h060043964a614043)) u_s40_g1_p0 (.addr(word_addr[5:0]), .out(u_s40_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h606f940914022f08)) u_s40_g1_p1 (.addr(word_addr[5:0]), .out(u_s40_g1_p1_y));
`endif
  wire u_s40_g2_p0_y, u_s40_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00806cf1180ec068)) u_s40_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'had3f920aa2a01384)) u_s40_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00806cf1180ec068)) u_s40_g2_p0 (.addr(word_addr[5:0]), .out(u_s40_g2_p0_y));
  lut6_bit_plane #(.INIT(64'had3f920aa2a01384)) u_s40_g2_p1 (.addr(word_addr[5:0]), .out(u_s40_g2_p1_y));
`endif
  wire u_s40_g3_p0_y, u_s40_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h284b1bc28820c84b)) u_s40_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h82a4c40460431680)) u_s40_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h284b1bc28820c84b)) u_s40_g3_p0 (.addr(word_addr[5:0]), .out(u_s40_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h82a4c40460431680)) u_s40_g3_p1 (.addr(word_addr[5:0]), .out(u_s40_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[40] = u_s40_g0_p0_y; lane_b1[40] = u_s40_g0_p1_y; end
      2'd1: begin lane_b0[40] = u_s40_g1_p0_y; lane_b1[40] = u_s40_g1_p1_y; end
      2'd2: begin lane_b0[40] = u_s40_g2_p0_y; lane_b1[40] = u_s40_g2_p1_y; end
      2'd3: begin lane_b0[40] = u_s40_g3_p0_y; lane_b1[40] = u_s40_g3_p1_y; end
      default: begin lane_b0[40] = 1'b0; lane_b1[40] = 1'b0; end
    endcase
  end
  wire u_s41_g0_p0_y, u_s41_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h480247a410c08668)) u_s41_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h13fc0048c5381103)) u_s41_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h480247a410c08668)) u_s41_g0_p0 (.addr(word_addr[5:0]), .out(u_s41_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h13fc0048c5381103)) u_s41_g0_p1 (.addr(word_addr[5:0]), .out(u_s41_g0_p1_y));
`endif
  wire u_s41_g1_p0_y, u_s41_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h60c5b4a59062e68c)) u_s41_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h9e00435008151150)) u_s41_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h60c5b4a59062e68c)) u_s41_g1_p0 (.addr(word_addr[5:0]), .out(u_s41_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h9e00435008151150)) u_s41_g1_p1 (.addr(word_addr[5:0]), .out(u_s41_g1_p1_y));
`endif
  wire u_s41_g2_p0_y, u_s41_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc2624424c51c0808)) u_s41_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h3d18a8030281c420)) u_s41_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc2624424c51c0808)) u_s41_g2_p0 (.addr(word_addr[5:0]), .out(u_s41_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h3d18a8030281c420)) u_s41_g2_p1 (.addr(word_addr[5:0]), .out(u_s41_g2_p1_y));
`endif
  wire u_s41_g3_p0_y, u_s41_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0b04840e21280503)) u_s41_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h103a43114a02f8dc)) u_s41_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0b04840e21280503)) u_s41_g3_p0 (.addr(word_addr[5:0]), .out(u_s41_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h103a43114a02f8dc)) u_s41_g3_p1 (.addr(word_addr[5:0]), .out(u_s41_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[41] = u_s41_g0_p0_y; lane_b1[41] = u_s41_g0_p1_y; end
      2'd1: begin lane_b0[41] = u_s41_g1_p0_y; lane_b1[41] = u_s41_g1_p1_y; end
      2'd2: begin lane_b0[41] = u_s41_g2_p0_y; lane_b1[41] = u_s41_g2_p1_y; end
      2'd3: begin lane_b0[41] = u_s41_g3_p0_y; lane_b1[41] = u_s41_g3_p1_y; end
      default: begin lane_b0[41] = 1'b0; lane_b1[41] = 1'b0; end
    endcase
  end
  wire u_s42_g0_p0_y, u_s42_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h46050a3105112294)) u_s42_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h284845c250e4c849)) u_s42_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h46050a3105112294)) u_s42_g0_p0 (.addr(word_addr[5:0]), .out(u_s42_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h284845c250e4c849)) u_s42_g0_p1 (.addr(word_addr[5:0]), .out(u_s42_g0_p1_y));
`endif
  wire u_s42_g1_p0_y, u_s42_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8bc3200935111938)) u_s42_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h30381010006866c1)) u_s42_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8bc3200935111938)) u_s42_g1_p0 (.addr(word_addr[5:0]), .out(u_s42_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h30381010006866c1)) u_s42_g1_p1 (.addr(word_addr[5:0]), .out(u_s42_g1_p1_y));
`endif
  wire u_s42_g2_p0_y, u_s42_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8d189386244aa00e)) u_s42_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5280283109000230)) u_s42_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8d189386244aa00e)) u_s42_g2_p0 (.addr(word_addr[5:0]), .out(u_s42_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h5280283109000230)) u_s42_g2_p1 (.addr(word_addr[5:0]), .out(u_s42_g2_p1_y));
`endif
  wire u_s42_g3_p0_y, u_s42_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2884b012204fa6a4)) u_s42_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h976345248fb04908)) u_s42_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2884b012204fa6a4)) u_s42_g3_p0 (.addr(word_addr[5:0]), .out(u_s42_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h976345248fb04908)) u_s42_g3_p1 (.addr(word_addr[5:0]), .out(u_s42_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[42] = u_s42_g0_p0_y; lane_b1[42] = u_s42_g0_p1_y; end
      2'd1: begin lane_b0[42] = u_s42_g1_p0_y; lane_b1[42] = u_s42_g1_p1_y; end
      2'd2: begin lane_b0[42] = u_s42_g2_p0_y; lane_b1[42] = u_s42_g2_p1_y; end
      2'd3: begin lane_b0[42] = u_s42_g3_p0_y; lane_b1[42] = u_s42_g3_p1_y; end
      default: begin lane_b0[42] = 1'b0; lane_b1[42] = 1'b0; end
    endcase
  end
  wire u_s43_g0_p0_y, u_s43_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'ha002715210a20043)) u_s43_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4889042d851194b0)) u_s43_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'ha002715210a20043)) u_s43_g0_p0 (.addr(word_addr[5:0]), .out(u_s43_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h4889042d851194b0)) u_s43_g0_p1 (.addr(word_addr[5:0]), .out(u_s43_g0_p1_y));
`endif
  wire u_s43_g1_p0_y, u_s43_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1124181011060c07)) u_s43_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8cd2e0acc46041f0)) u_s43_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1124181011060c07)) u_s43_g1_p0 (.addr(word_addr[5:0]), .out(u_s43_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h8cd2e0acc46041f0)) u_s43_g1_p1 (.addr(word_addr[5:0]), .out(u_s43_g1_p1_y));
`endif
  wire u_s43_g2_p0_y, u_s43_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8c038ac41226a720)) u_s43_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h206c152b40184858)) u_s43_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8c038ac41226a720)) u_s43_g2_p0 (.addr(word_addr[5:0]), .out(u_s43_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h206c152b40184858)) u_s43_g2_p1 (.addr(word_addr[5:0]), .out(u_s43_g2_p1_y));
`endif
  wire u_s43_g3_p0_y, u_s43_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h180cba1b473450fe)) u_s43_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc4c245e498010701)) u_s43_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h180cba1b473450fe)) u_s43_g3_p0 (.addr(word_addr[5:0]), .out(u_s43_g3_p0_y));
  lut6_bit_plane #(.INIT(64'hc4c245e498010701)) u_s43_g3_p1 (.addr(word_addr[5:0]), .out(u_s43_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[43] = u_s43_g0_p0_y; lane_b1[43] = u_s43_g0_p1_y; end
      2'd1: begin lane_b0[43] = u_s43_g1_p0_y; lane_b1[43] = u_s43_g1_p1_y; end
      2'd2: begin lane_b0[43] = u_s43_g2_p0_y; lane_b1[43] = u_s43_g2_p1_y; end
      2'd3: begin lane_b0[43] = u_s43_g3_p0_y; lane_b1[43] = u_s43_g3_p1_y; end
      default: begin lane_b0[43] = 1'b0; lane_b1[43] = 1'b0; end
    endcase
  end
  wire u_s44_g0_p0_y, u_s44_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0c2907d848a09a19)) u_s44_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h20c2902035150580)) u_s44_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0c2907d848a09a19)) u_s44_g0_p0 (.addr(word_addr[5:0]), .out(u_s44_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h20c2902035150580)) u_s44_g0_p1 (.addr(word_addr[5:0]), .out(u_s44_g0_p1_y));
`endif
  wire u_s44_g1_p0_y, u_s44_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0a9510ae2004a130)) u_s44_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb168c95048e95c03)) u_s44_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0a9510ae2004a130)) u_s44_g1_p0 (.addr(word_addr[5:0]), .out(u_s44_g1_p0_y));
  lut6_bit_plane #(.INIT(64'hb168c95048e95c03)) u_s44_g1_p1 (.addr(word_addr[5:0]), .out(u_s44_g1_p1_y));
`endif
  wire u_s44_g2_p0_y, u_s44_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'ha51a900ea6013008)) u_s44_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h40244ab0594a0242)) u_s44_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'ha51a900ea6013008)) u_s44_g2_p0 (.addr(word_addr[5:0]), .out(u_s44_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h40244ab0594a0242)) u_s44_g2_p1 (.addr(word_addr[5:0]), .out(u_s44_g2_p1_y));
`endif
  wire u_s44_g3_p0_y, u_s44_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc03004120c002440)) u_s44_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1f04a10c20308838)) u_s44_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc03004120c002440)) u_s44_g3_p0 (.addr(word_addr[5:0]), .out(u_s44_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h1f04a10c20308838)) u_s44_g3_p1 (.addr(word_addr[5:0]), .out(u_s44_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[44] = u_s44_g0_p0_y; lane_b1[44] = u_s44_g0_p1_y; end
      2'd1: begin lane_b0[44] = u_s44_g1_p0_y; lane_b1[44] = u_s44_g1_p1_y; end
      2'd2: begin lane_b0[44] = u_s44_g2_p0_y; lane_b1[44] = u_s44_g2_p1_y; end
      2'd3: begin lane_b0[44] = u_s44_g3_p0_y; lane_b1[44] = u_s44_g3_p1_y; end
      default: begin lane_b0[44] = 1'b0; lane_b1[44] = 1'b0; end
    endcase
  end
  wire u_s45_g0_p0_y, u_s45_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h80366510a8291040)) u_s45_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4dc082430780c810)) u_s45_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h80366510a8291040)) u_s45_g0_p0 (.addr(word_addr[5:0]), .out(u_s45_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h4dc082430780c810)) u_s45_g0_p1 (.addr(word_addr[5:0]), .out(u_s45_g0_p1_y));
`endif
  wire u_s45_g1_p0_y, u_s45_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h01a190460a850406)) u_s45_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'he0446498e062a2c0)) u_s45_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h01a190460a850406)) u_s45_g1_p0 (.addr(word_addr[5:0]), .out(u_s45_g1_p0_y));
  lut6_bit_plane #(.INIT(64'he0446498e062a2c0)) u_s45_g1_p1 (.addr(word_addr[5:0]), .out(u_s45_g1_p1_y));
`endif
  wire u_s45_g2_p0_y, u_s45_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h40064c9912c09f20)) u_s45_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h01189042000e000a)) u_s45_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h40064c9912c09f20)) u_s45_g2_p0 (.addr(word_addr[5:0]), .out(u_s45_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h01189042000e000a)) u_s45_g2_p1 (.addr(word_addr[5:0]), .out(u_s45_g2_p1_y));
`endif
  wire u_s45_g3_p0_y, u_s45_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1e02003c22b0189a)) u_s45_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h408843c0084ea241)) u_s45_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1e02003c22b0189a)) u_s45_g3_p0 (.addr(word_addr[5:0]), .out(u_s45_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h408843c0084ea241)) u_s45_g3_p1 (.addr(word_addr[5:0]), .out(u_s45_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[45] = u_s45_g0_p0_y; lane_b1[45] = u_s45_g0_p1_y; end
      2'd1: begin lane_b0[45] = u_s45_g1_p0_y; lane_b1[45] = u_s45_g1_p1_y; end
      2'd2: begin lane_b0[45] = u_s45_g2_p0_y; lane_b1[45] = u_s45_g2_p1_y; end
      2'd3: begin lane_b0[45] = u_s45_g3_p0_y; lane_b1[45] = u_s45_g3_p1_y; end
      default: begin lane_b0[45] = 1'b0; lane_b1[45] = 1'b0; end
    endcase
  end
  wire u_s46_g0_p0_y, u_s46_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h7174101461d4d1ed)) u_s46_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0e8983e802220802)) u_s46_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h7174101461d4d1ed)) u_s46_g0_p0 (.addr(word_addr[5:0]), .out(u_s46_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0e8983e802220802)) u_s46_g0_p1 (.addr(word_addr[5:0]), .out(u_s46_g0_p1_y));
`endif
  wire u_s46_g1_p0_y, u_s46_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h85b3c00088014f44)) u_s46_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1a0c0d5c21e2a0bb)) u_s46_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h85b3c00088014f44)) u_s46_g1_p0 (.addr(word_addr[5:0]), .out(u_s46_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h1a0c0d5c21e2a0bb)) u_s46_g1_p1 (.addr(word_addr[5:0]), .out(u_s46_g1_p1_y));
`endif
  wire u_s46_g2_p0_y, u_s46_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1110900e0428182d)) u_s46_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h488062d013008000)) u_s46_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1110900e0428182d)) u_s46_g2_p0 (.addr(word_addr[5:0]), .out(u_s46_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h488062d013008000)) u_s46_g2_p1 (.addr(word_addr[5:0]), .out(u_s46_g2_p1_y));
`endif
  wire u_s46_g3_p0_y, u_s46_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h080c04b094488040)) u_s46_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0041730940201a2d)) u_s46_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h080c04b094488040)) u_s46_g3_p0 (.addr(word_addr[5:0]), .out(u_s46_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0041730940201a2d)) u_s46_g3_p1 (.addr(word_addr[5:0]), .out(u_s46_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[46] = u_s46_g0_p0_y; lane_b1[46] = u_s46_g0_p1_y; end
      2'd1: begin lane_b0[46] = u_s46_g1_p0_y; lane_b1[46] = u_s46_g1_p1_y; end
      2'd2: begin lane_b0[46] = u_s46_g2_p0_y; lane_b1[46] = u_s46_g2_p1_y; end
      2'd3: begin lane_b0[46] = u_s46_g3_p0_y; lane_b1[46] = u_s46_g3_p1_y; end
      default: begin lane_b0[46] = 1'b0; lane_b1[46] = 1'b0; end
    endcase
  end
  wire u_s47_g0_p0_y, u_s47_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h040d00e616967010)) u_s47_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h73228218a86089cb)) u_s47_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h040d00e616967010)) u_s47_g0_p0 (.addr(word_addr[5:0]), .out(u_s47_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h73228218a86089cb)) u_s47_g0_p1 (.addr(word_addr[5:0]), .out(u_s47_g0_p1_y));
`endif
  wire u_s47_g1_p0_y, u_s47_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6c57b0904052030c)) u_s47_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h12080804200594b2)) u_s47_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6c57b0904052030c)) u_s47_g1_p0 (.addr(word_addr[5:0]), .out(u_s47_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h12080804200594b2)) u_s47_g1_p1 (.addr(word_addr[5:0]), .out(u_s47_g1_p1_y));
`endif
  wire u_s47_g2_p0_y, u_s47_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0240669041098610)) u_s47_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'ha839904626a21100)) u_s47_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0240669041098610)) u_s47_g2_p0 (.addr(word_addr[5:0]), .out(u_s47_g2_p0_y));
  lut6_bit_plane #(.INIT(64'ha839904626a21100)) u_s47_g2_p1 (.addr(word_addr[5:0]), .out(u_s47_g2_p1_y));
`endif
  wire u_s47_g3_p0_y, u_s47_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h3843a1c14020481c)) u_s47_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h009010020cd82221)) u_s47_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h3843a1c14020481c)) u_s47_g3_p0 (.addr(word_addr[5:0]), .out(u_s47_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h009010020cd82221)) u_s47_g3_p1 (.addr(word_addr[5:0]), .out(u_s47_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[47] = u_s47_g0_p0_y; lane_b1[47] = u_s47_g0_p1_y; end
      2'd1: begin lane_b0[47] = u_s47_g1_p0_y; lane_b1[47] = u_s47_g1_p1_y; end
      2'd2: begin lane_b0[47] = u_s47_g2_p0_y; lane_b1[47] = u_s47_g2_p1_y; end
      2'd3: begin lane_b0[47] = u_s47_g3_p0_y; lane_b1[47] = u_s47_g3_p1_y; end
      default: begin lane_b0[47] = 1'b0; lane_b1[47] = 1'b0; end
    endcase
  end
  wire u_s48_g0_p0_y, u_s48_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h920432d5a8410843)) u_s48_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h60900028153ec530)) u_s48_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h920432d5a8410843)) u_s48_g0_p0 (.addr(word_addr[5:0]), .out(u_s48_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h60900028153ec530)) u_s48_g0_p1 (.addr(word_addr[5:0]), .out(u_s48_g0_p1_y));
`endif
  wire u_s48_g1_p0_y, u_s48_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4953020f40008506)) u_s48_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'ha2809d00a11e4aa0)) u_s48_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4953020f40008506)) u_s48_g1_p0 (.addr(word_addr[5:0]), .out(u_s48_g1_p0_y));
  lut6_bit_plane #(.INIT(64'ha2809d00a11e4aa0)) u_s48_g1_p1 (.addr(word_addr[5:0]), .out(u_s48_g1_p1_y));
`endif
  wire u_s48_g2_p0_y, u_s48_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h023435b55889b0b0)) u_s48_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'hfd4bc048a0624f0c)) u_s48_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h023435b55889b0b0)) u_s48_g2_p0 (.addr(word_addr[5:0]), .out(u_s48_g2_p0_y));
  lut6_bit_plane #(.INIT(64'hfd4bc048a0624f0c)) u_s48_g2_p1 (.addr(word_addr[5:0]), .out(u_s48_g2_p1_y));
`endif
  wire u_s48_g3_p0_y, u_s48_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hd2290a69543c0818)) u_s48_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h048661148a4377e3)) u_s48_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hd2290a69543c0818)) u_s48_g3_p0 (.addr(word_addr[5:0]), .out(u_s48_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h048661148a4377e3)) u_s48_g3_p1 (.addr(word_addr[5:0]), .out(u_s48_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[48] = u_s48_g0_p0_y; lane_b1[48] = u_s48_g0_p1_y; end
      2'd1: begin lane_b0[48] = u_s48_g1_p0_y; lane_b1[48] = u_s48_g1_p1_y; end
      2'd2: begin lane_b0[48] = u_s48_g2_p0_y; lane_b1[48] = u_s48_g2_p1_y; end
      2'd3: begin lane_b0[48] = u_s48_g3_p0_y; lane_b1[48] = u_s48_g3_p1_y; end
      default: begin lane_b0[48] = 1'b0; lane_b1[48] = 1'b0; end
    endcase
  end
  wire u_s49_g0_p0_y, u_s49_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h05e00c08571fe324)) u_s49_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h501f211028401cc3)) u_s49_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h05e00c08571fe324)) u_s49_g0_p0 (.addr(word_addr[5:0]), .out(u_s49_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h501f211028401cc3)) u_s49_g0_p1 (.addr(word_addr[5:0]), .out(u_s49_g0_p1_y));
`endif
  wire u_s49_g1_p0_y, u_s49_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hb2846c50bc9b0091)) u_s49_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h047b03864300bc4e)) u_s49_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hb2846c50bc9b0091)) u_s49_g1_p0 (.addr(word_addr[5:0]), .out(u_s49_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h047b03864300bc4e)) u_s49_g1_p1 (.addr(word_addr[5:0]), .out(u_s49_g1_p1_y));
`endif
  wire u_s49_g2_p0_y, u_s49_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h34a01805569de280)) u_s49_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4809c0caa962146f)) u_s49_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h34a01805569de280)) u_s49_g2_p0 (.addr(word_addr[5:0]), .out(u_s49_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h4809c0caa962146f)) u_s49_g2_p1 (.addr(word_addr[5:0]), .out(u_s49_g2_p1_y));
`endif
  wire u_s49_g3_p0_y, u_s49_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hfe0090e174a80888)) u_s49_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h01b925040a42b747)) u_s49_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hfe0090e174a80888)) u_s49_g3_p0 (.addr(word_addr[5:0]), .out(u_s49_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h01b925040a42b747)) u_s49_g3_p1 (.addr(word_addr[5:0]), .out(u_s49_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[49] = u_s49_g0_p0_y; lane_b1[49] = u_s49_g0_p1_y; end
      2'd1: begin lane_b0[49] = u_s49_g1_p0_y; lane_b1[49] = u_s49_g1_p1_y; end
      2'd2: begin lane_b0[49] = u_s49_g2_p0_y; lane_b1[49] = u_s49_g2_p1_y; end
      2'd3: begin lane_b0[49] = u_s49_g3_p0_y; lane_b1[49] = u_s49_g3_p1_y; end
      default: begin lane_b0[49] = 1'b0; lane_b1[49] = 1'b0; end
    endcase
  end
  wire u_s50_g0_p0_y, u_s50_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h400fca5028421e0b)) u_s50_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h15a015a5d5144134)) u_s50_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h400fca5028421e0b)) u_s50_g0_p0 (.addr(word_addr[5:0]), .out(u_s50_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h15a015a5d5144134)) u_s50_g0_p1 (.addr(word_addr[5:0]), .out(u_s50_g0_p1_y));
`endif
  wire u_s50_g1_p0_y, u_s50_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0179031cc324b94c)) u_s50_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0e847c403c114022)) u_s50_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0179031cc324b94c)) u_s50_g1_p0 (.addr(word_addr[5:0]), .out(u_s50_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0e847c403c114022)) u_s50_g1_p1 (.addr(word_addr[5:0]), .out(u_s50_g1_p1_y));
`endif
  wire u_s50_g2_p0_y, u_s50_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4009a0c0a062047b)) u_s50_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h02701915579cf280)) u_s50_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4009a0c0a062047b)) u_s50_g2_p0 (.addr(word_addr[5:0]), .out(u_s50_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h02701915579cf280)) u_s50_g2_p1 (.addr(word_addr[5:0]), .out(u_s50_g2_p1_y));
`endif
  wire u_s50_g3_p0_y, u_s50_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h01dd21968a40a747)) u_s50_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'hfa029821448c4808)) u_s50_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h01dd21968a40a747)) u_s50_g3_p0 (.addr(word_addr[5:0]), .out(u_s50_g3_p0_y));
  lut6_bit_plane #(.INIT(64'hfa029821448c4808)) u_s50_g3_p1 (.addr(word_addr[5:0]), .out(u_s50_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[50] = u_s50_g0_p0_y; lane_b1[50] = u_s50_g0_p1_y; end
      2'd1: begin lane_b0[50] = u_s50_g1_p0_y; lane_b1[50] = u_s50_g1_p1_y; end
      2'd2: begin lane_b0[50] = u_s50_g2_p0_y; lane_b1[50] = u_s50_g2_p1_y; end
      2'd3: begin lane_b0[50] = u_s50_g3_p0_y; lane_b1[50] = u_s50_g3_p1_y; end
      default: begin lane_b0[50] = 1'b0; lane_b1[50] = 1'b0; end
    endcase
  end
  wire u_s51_g0_p0_y, u_s51_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'ha00fe8d8a0424243)) u_s51_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0fa01525411490b4)) u_s51_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'ha00fe8d8a0424243)) u_s51_g0_p0 (.addr(word_addr[5:0]), .out(u_s51_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0fa01525411490b4)) u_s51_g0_p1 (.addr(word_addr[5:0]), .out(u_s51_g0_p1_y));
`endif
  wire u_s51_g1_p0_y, u_s51_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00594212c3449d0c)) u_s51_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h9e840c6814030000)) u_s51_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00594212c3449d0c)) u_s51_g1_p0 (.addr(word_addr[5:0]), .out(u_s51_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h9e840c6814030000)) u_s51_g1_p1 (.addr(word_addr[5:0]), .out(u_s51_g1_p1_y));
`endif
  wire u_s51_g2_p0_y, u_s51_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h481c448280423803)) u_s51_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h30c08b2d5284c2ac)) u_s51_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h481c448280423803)) u_s51_g2_p0 (.addr(word_addr[5:0]), .out(u_s51_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h30c08b2d5284c2ac)) u_s51_g2_p1 (.addr(word_addr[5:0]), .out(u_s51_g2_p1_y));
`endif
  wire u_s51_g3_p0_y, u_s51_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h01ae210202458106)) u_s51_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'ha200de28259a4a80)) u_s51_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h01ae210202458106)) u_s51_g3_p0 (.addr(word_addr[5:0]), .out(u_s51_g3_p0_y));
  lut6_bit_plane #(.INIT(64'ha200de28259a4a80)) u_s51_g3_p1 (.addr(word_addr[5:0]), .out(u_s51_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[51] = u_s51_g0_p0_y; lane_b1[51] = u_s51_g0_p1_y; end
      2'd1: begin lane_b0[51] = u_s51_g1_p0_y; lane_b1[51] = u_s51_g1_p1_y; end
      2'd2: begin lane_b0[51] = u_s51_g2_p0_y; lane_b1[51] = u_s51_g2_p1_y; end
      2'd3: begin lane_b0[51] = u_s51_g3_p0_y; lane_b1[51] = u_s51_g3_p1_y; end
      default: begin lane_b0[51] = 1'b0; lane_b1[51] = 1'b0; end
    endcase
  end
  wire u_s52_g0_p0_y, u_s52_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8f4610504121494c)) u_s52_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h70298088a80012a2)) u_s52_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8f4610504121494c)) u_s52_g0_p0 (.addr(word_addr[5:0]), .out(u_s52_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h70298088a80012a2)) u_s52_g0_p1 (.addr(word_addr[5:0]), .out(u_s52_g0_p1_y));
`endif
  wire u_s52_g1_p0_y, u_s52_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hd8083c4910824002)) u_s52_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h203202b4ea0cb8f0)) u_s52_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hd8083c4910824002)) u_s52_g1_p0 (.addr(word_addr[5:0]), .out(u_s52_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h203202b4ea0cb8f0)) u_s52_g1_p1 (.addr(word_addr[5:0]), .out(u_s52_g1_p1_y));
`endif
  wire u_s52_g2_p0_y, u_s52_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h02d231164081b09c)) u_s52_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h24214c40bc424903)) u_s52_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h02d231164081b09c)) u_s52_g2_p0 (.addr(word_addr[5:0]), .out(u_s52_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h24214c40bc424903)) u_s52_g2_p1 (.addr(word_addr[5:0]), .out(u_s52_g2_p1_y));
`endif
  wire u_s52_g3_p0_y, u_s52_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hd0288813048a4400)) u_s52_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h029003282b101377)) u_s52_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hd0288813048a4400)) u_s52_g3_p0 (.addr(word_addr[5:0]), .out(u_s52_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h029003282b101377)) u_s52_g3_p1 (.addr(word_addr[5:0]), .out(u_s52_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[52] = u_s52_g0_p0_y; lane_b1[52] = u_s52_g0_p1_y; end
      2'd1: begin lane_b0[52] = u_s52_g1_p0_y; lane_b1[52] = u_s52_g1_p1_y; end
      2'd2: begin lane_b0[52] = u_s52_g2_p0_y; lane_b1[52] = u_s52_g2_p1_y; end
      2'd3: begin lane_b0[52] = u_s52_g3_p0_y; lane_b1[52] = u_s52_g3_p1_y; end
      default: begin lane_b0[52] = 1'b0; lane_b1[52] = 1'b0; end
    endcase
  end
  wire u_s53_g0_p0_y, u_s53_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h08810241ab10a120)) u_s53_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h61487c0600c6500d)) u_s53_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h08810241ab10a120)) u_s53_g0_p0 (.addr(word_addr[5:0]), .out(u_s53_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h61487c0600c6500d)) u_s53_g0_p1 (.addr(word_addr[5:0]), .out(u_s53_g0_p1_y));
`endif
  wire u_s53_g1_p0_y, u_s53_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0b98002a9631012c)) u_s53_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2422a25001c60650)) u_s53_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0b98002a9631012c)) u_s53_g1_p0 (.addr(word_addr[5:0]), .out(u_s53_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h2422a25001c60650)) u_s53_g1_p1 (.addr(word_addr[5:0]), .out(u_s53_g1_p1_y));
`endif
  wire u_s53_g2_p0_y, u_s53_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h04359686b4861142)) u_s53_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h838048484b00a685)) u_s53_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h04359686b4861142)) u_s53_g2_p0 (.addr(word_addr[5:0]), .out(u_s53_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h838048484b00a685)) u_s53_g2_p1 (.addr(word_addr[5:0]), .out(u_s53_g2_p1_y));
`endif
  wire u_s53_g3_p0_y, u_s53_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0080c008005f0221)) u_s53_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'he45f037581204810)) u_s53_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0080c008005f0221)) u_s53_g3_p0 (.addr(word_addr[5:0]), .out(u_s53_g3_p0_y));
  lut6_bit_plane #(.INIT(64'he45f037581204810)) u_s53_g3_p1 (.addr(word_addr[5:0]), .out(u_s53_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[53] = u_s53_g0_p0_y; lane_b1[53] = u_s53_g0_p1_y; end
      2'd1: begin lane_b0[53] = u_s53_g1_p0_y; lane_b1[53] = u_s53_g1_p1_y; end
      2'd2: begin lane_b0[53] = u_s53_g2_p0_y; lane_b1[53] = u_s53_g2_p1_y; end
      2'd3: begin lane_b0[53] = u_s53_g3_p0_y; lane_b1[53] = u_s53_g3_p1_y; end
      default: begin lane_b0[53] = 1'b0; lane_b1[53] = 1'b0; end
    endcase
  end
  wire u_s54_g0_p0_y, u_s54_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h89ca41c670980040)) u_s54_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h002106308100f02a)) u_s54_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h89ca41c670980040)) u_s54_g0_p0 (.addr(word_addr[5:0]), .out(u_s54_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h002106308100f02a)) u_s54_g0_p1 (.addr(word_addr[5:0]), .out(u_s54_g0_p1_y));
`endif
  wire u_s54_g1_p0_y, u_s54_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h001631c042430004)) u_s54_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'hd2218a2c39949d01)) u_s54_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h001631c042430004)) u_s54_g1_p0 (.addr(word_addr[5:0]), .out(u_s54_g1_p0_y));
  lut6_bit_plane #(.INIT(64'hd2218a2c39949d01)) u_s54_g1_p1 (.addr(word_addr[5:0]), .out(u_s54_g1_p1_y));
`endif
  wire u_s54_g2_p0_y, u_s54_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h02c44d2d560ca488)) u_s54_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h440900c0a8420903)) u_s54_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h02c44d2d560ca488)) u_s54_g2_p0 (.addr(word_addr[5:0]), .out(u_s54_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h440900c0a8420903)) u_s54_g2_p1 (.addr(word_addr[5:0]), .out(u_s54_g2_p1_y));
`endif
  wire u_s54_g3_p0_y, u_s54_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc440946045000880)) u_s54_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h031943908a008046)) u_s54_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc440946045000880)) u_s54_g3_p0 (.addr(word_addr[5:0]), .out(u_s54_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h031943908a008046)) u_s54_g3_p1 (.addr(word_addr[5:0]), .out(u_s54_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[54] = u_s54_g0_p0_y; lane_b1[54] = u_s54_g0_p1_y; end
      2'd1: begin lane_b0[54] = u_s54_g1_p0_y; lane_b1[54] = u_s54_g1_p1_y; end
      2'd2: begin lane_b0[54] = u_s54_g2_p0_y; lane_b1[54] = u_s54_g2_p1_y; end
      2'd3: begin lane_b0[54] = u_s54_g3_p0_y; lane_b1[54] = u_s54_g3_p1_y; end
      default: begin lane_b0[54] = 1'b0; lane_b1[54] = 1'b0; end
    endcase
  end
  wire u_s55_g0_p0_y, u_s55_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6c0de442a8421b23)) u_s55_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h02c2131555b8204c)) u_s55_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6c0de442a8421b23)) u_s55_g0_p0 (.addr(word_addr[5:0]), .out(u_s55_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h02c2131555b8204c)) u_s55_g0_p1 (.addr(word_addr[5:0]), .out(u_s55_g0_p1_y));
`endif
  wire u_s55_g1_p0_y, u_s55_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h01930290c240b1e5)) u_s55_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'hfa601c6801920c00)) u_s55_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h01930290c240b1e5)) u_s55_g1_p0 (.addr(word_addr[5:0]), .out(u_s55_g1_p0_y));
  lut6_bit_plane #(.INIT(64'hfa601c6801920c00)) u_s55_g1_p1 (.addr(word_addr[5:0]), .out(u_s55_g1_p1_y));
`endif
  wire u_s55_g2_p0_y, u_s55_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1670910604a93084)) u_s55_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h60092050e9424e40)) u_s55_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1670910604a93084)) u_s55_g2_p0 (.addr(word_addr[5:0]), .out(u_s55_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h60092050e9424e40)) u_s55_g2_p1 (.addr(word_addr[5:0]), .out(u_s55_g2_p1_y));
`endif
  wire u_s55_g3_p0_y, u_s55_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h7000c8c0055e2000)) u_s55_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h005303050281cde6)) u_s55_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h7000c8c0055e2000)) u_s55_g3_p0 (.addr(word_addr[5:0]), .out(u_s55_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h005303050281cde6)) u_s55_g3_p1 (.addr(word_addr[5:0]), .out(u_s55_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[55] = u_s55_g0_p0_y; lane_b1[55] = u_s55_g0_p1_y; end
      2'd1: begin lane_b0[55] = u_s55_g1_p0_y; lane_b1[55] = u_s55_g1_p1_y; end
      2'd2: begin lane_b0[55] = u_s55_g2_p0_y; lane_b1[55] = u_s55_g2_p1_y; end
      2'd3: begin lane_b0[55] = u_s55_g3_p0_y; lane_b1[55] = u_s55_g3_p1_y; end
      default: begin lane_b0[55] = 1'b0; lane_b1[55] = 1'b0; end
    endcase
  end
  wire u_s56_g0_p0_y, u_s56_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0720440101384002)) u_s56_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hd0171818b04109c1)) u_s56_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0720440101384002)) u_s56_g0_p0 (.addr(word_addr[5:0]), .out(u_s56_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hd0171818b04109c1)) u_s56_g0_p1 (.addr(word_addr[5:0]), .out(u_s56_g0_p1_y));
`endif
  wire u_s56_g1_p0_y, u_s56_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8a0c250d823080d1)) u_s56_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h14f25a22240c0424)) u_s56_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8a0c250d823080d1)) u_s56_g1_p0 (.addr(word_addr[5:0]), .out(u_s56_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h14f25a22240c0424)) u_s56_g1_p1 (.addr(word_addr[5:0]), .out(u_s56_g1_p1_y));
`endif
  wire u_s56_g2_p0_y, u_s56_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hb493a102a0811a00)) u_s56_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h01204e41505ac002)) u_s56_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hb493a102a0811a00)) u_s56_g2_p0 (.addr(word_addr[5:0]), .out(u_s56_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h01204e41505ac002)) u_s56_g2_p1 (.addr(word_addr[5:0]), .out(u_s56_g2_p1_y));
`endif
  wire u_s56_g3_p0_y, u_s56_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h10291c960cc00044)) u_s56_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0c04a1012034c9a9)) u_s56_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h10291c960cc00044)) u_s56_g3_p0 (.addr(word_addr[5:0]), .out(u_s56_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0c04a1012034c9a9)) u_s56_g3_p1 (.addr(word_addr[5:0]), .out(u_s56_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[56] = u_s56_g0_p0_y; lane_b1[56] = u_s56_g0_p1_y; end
      2'd1: begin lane_b0[56] = u_s56_g1_p0_y; lane_b1[56] = u_s56_g1_p1_y; end
      2'd2: begin lane_b0[56] = u_s56_g2_p0_y; lane_b1[56] = u_s56_g2_p1_y; end
      2'd3: begin lane_b0[56] = u_s56_g3_p0_y; lane_b1[56] = u_s56_g3_p1_y; end
      default: begin lane_b0[56] = 1'b0; lane_b1[56] = 1'b0; end
    endcase
  end
  wire u_s57_g0_p0_y, u_s57_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hd2141036349110c8)) u_s57_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h00696a4101206700)) u_s57_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hd2141036349110c8)) u_s57_g0_p0 (.addr(word_addr[5:0]), .out(u_s57_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h00696a4101206700)) u_s57_g0_p1 (.addr(word_addr[5:0]), .out(u_s57_g0_p1_y));
`endif
  wire u_s57_g1_p0_y, u_s57_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1532194088091453)) u_s57_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'haa85042254e64388)) u_s57_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1532194088091453)) u_s57_g1_p0 (.addr(word_addr[5:0]), .out(u_s57_g1_p0_y));
  lut6_bit_plane #(.INIT(64'haa85042254e64388)) u_s57_g1_p1 (.addr(word_addr[5:0]), .out(u_s57_g1_p1_y));
`endif
  wire u_s57_g2_p0_y, u_s57_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h64444820b87c5100)) u_s57_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1ba8338204810afd)) u_s57_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h64444820b87c5100)) u_s57_g2_p0 (.addr(word_addr[5:0]), .out(u_s57_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1ba8338204810afd)) u_s57_g2_p1 (.addr(word_addr[5:0]), .out(u_s57_g2_p1_y));
`endif
  wire u_s57_g3_p0_y, u_s57_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2808b02c21b80023)) u_s57_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h45e345c1dc002084)) u_s57_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2808b02c21b80023)) u_s57_g3_p0 (.addr(word_addr[5:0]), .out(u_s57_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h45e345c1dc002084)) u_s57_g3_p1 (.addr(word_addr[5:0]), .out(u_s57_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[57] = u_s57_g0_p0_y; lane_b1[57] = u_s57_g0_p1_y; end
      2'd1: begin lane_b0[57] = u_s57_g1_p0_y; lane_b1[57] = u_s57_g1_p1_y; end
      2'd2: begin lane_b0[57] = u_s57_g2_p0_y; lane_b1[57] = u_s57_g2_p1_y; end
      2'd3: begin lane_b0[57] = u_s57_g3_p0_y; lane_b1[57] = u_s57_g3_p1_y; end
      default: begin lane_b0[57] = 1'b0; lane_b1[57] = 1'b0; end
    endcase
  end
  wire u_s58_g0_p0_y, u_s58_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1ae00189d8881206)) u_s58_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h201538760621a948)) u_s58_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1ae00189d8881206)) u_s58_g0_p0 (.addr(word_addr[5:0]), .out(u_s58_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h201538760621a948)) u_s58_g0_p1 (.addr(word_addr[5:0]), .out(u_s58_g0_p1_y));
`endif
  wire u_s58_g1_p0_y, u_s58_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h200405b8222408d8)) u_s58_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h50634a0515109724)) u_s58_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h200405b8222408d8)) u_s58_g1_p0 (.addr(word_addr[5:0]), .out(u_s58_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h50634a0515109724)) u_s58_g1_p1 (.addr(word_addr[5:0]), .out(u_s58_g1_p1_y));
`endif
  wire u_s58_g2_p0_y, u_s58_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'ha152900704a8410c)) u_s58_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4409679010408a12)) u_s58_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'ha152900704a8410c)) u_s58_g2_p0 (.addr(word_addr[5:0]), .out(u_s58_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h4409679010408a12)) u_s58_g2_p1 (.addr(word_addr[5:0]), .out(u_s58_g2_p1_y));
`endif
  wire u_s58_g3_p0_y, u_s58_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h802844100d010641)) u_s58_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h3a41a029602490bc)) u_s58_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h802844100d010641)) u_s58_g3_p0 (.addr(word_addr[5:0]), .out(u_s58_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h3a41a029602490bc)) u_s58_g3_p1 (.addr(word_addr[5:0]), .out(u_s58_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[58] = u_s58_g0_p0_y; lane_b1[58] = u_s58_g0_p1_y; end
      2'd1: begin lane_b0[58] = u_s58_g1_p0_y; lane_b1[58] = u_s58_g1_p1_y; end
      2'd2: begin lane_b0[58] = u_s58_g2_p0_y; lane_b1[58] = u_s58_g2_p1_y; end
      2'd3: begin lane_b0[58] = u_s58_g3_p0_y; lane_b1[58] = u_s58_g3_p1_y; end
      default: begin lane_b0[58] = 1'b0; lane_b1[58] = 1'b0; end
    endcase
  end
  wire u_s59_g0_p0_y, u_s59_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h30325d8c20a4100a)) u_s59_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h418c0201ce4163d0)) u_s59_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h30325d8c20a4100a)) u_s59_g0_p0 (.addr(word_addr[5:0]), .out(u_s59_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h418c0201ce4163d0)) u_s59_g0_p1 (.addr(word_addr[5:0]), .out(u_s59_g0_p1_y));
`endif
  wire u_s59_g1_p0_y, u_s59_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h292db430b2888016)) u_s59_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'hd4d242874d6209c0)) u_s59_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h292db430b2888016)) u_s59_g1_p0 (.addr(word_addr[5:0]), .out(u_s59_g1_p0_y));
  lut6_bit_plane #(.INIT(64'hd4d242874d6209c0)) u_s59_g1_p1 (.addr(word_addr[5:0]), .out(u_s59_g1_p1_y));
`endif
  wire u_s59_g2_p0_y, u_s59_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1110583208c8415b)) u_s59_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'hee62a644f721a620)) u_s59_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1110583208c8415b)) u_s59_g2_p0 (.addr(word_addr[5:0]), .out(u_s59_g2_p0_y));
  lut6_bit_plane #(.INIT(64'hee62a644f721a620)) u_s59_g2_p1 (.addr(word_addr[5:0]), .out(u_s59_g2_p1_y));
`endif
  wire u_s59_g3_p0_y, u_s59_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h210c89c0b0cb844a)) u_s59_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'hca50762b0c305290)) u_s59_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h210c89c0b0cb844a)) u_s59_g3_p0 (.addr(word_addr[5:0]), .out(u_s59_g3_p0_y));
  lut6_bit_plane #(.INIT(64'hca50762b0c305290)) u_s59_g3_p1 (.addr(word_addr[5:0]), .out(u_s59_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[59] = u_s59_g0_p0_y; lane_b1[59] = u_s59_g0_p1_y; end
      2'd1: begin lane_b0[59] = u_s59_g1_p0_y; lane_b1[59] = u_s59_g1_p1_y; end
      2'd2: begin lane_b0[59] = u_s59_g2_p0_y; lane_b1[59] = u_s59_g2_p1_y; end
      2'd3: begin lane_b0[59] = u_s59_g3_p0_y; lane_b1[59] = u_s59_g3_p1_y; end
      default: begin lane_b0[59] = 1'b0; lane_b1[59] = 1'b0; end
    endcase
  end
  wire u_s60_g0_p0_y, u_s60_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h03428041e0201007)) u_s60_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc4a133861505cff8)) u_s60_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h03428041e0201007)) u_s60_g0_p0 (.addr(word_addr[5:0]), .out(u_s60_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hc4a133861505cff8)) u_s60_g0_p1 (.addr(word_addr[5:0]), .out(u_s60_g0_p1_y));
`endif
  wire u_s60_g1_p0_y, u_s60_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h020895202aad0cf3)) u_s60_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h3093608255520004)) u_s60_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h020895202aad0cf3)) u_s60_g1_p0 (.addr(word_addr[5:0]), .out(u_s60_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h3093608255520004)) u_s60_g1_p1 (.addr(word_addr[5:0]), .out(u_s60_g1_p1_y));
`endif
  wire u_s60_g2_p0_y, u_s60_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h92937a60258483c2)) u_s60_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6c60051b10432439)) u_s60_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h92937a60258483c2)) u_s60_g2_p0 (.addr(word_addr[5:0]), .out(u_s60_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h6c60051b10432439)) u_s60_g2_p1 (.addr(word_addr[5:0]), .out(u_s60_g2_p1_y));
`endif
  wire u_s60_g3_p0_y, u_s60_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h93041917510f8626)) u_s60_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6052e0c08a2069d9)) u_s60_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h93041917510f8626)) u_s60_g3_p0 (.addr(word_addr[5:0]), .out(u_s60_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h6052e0c08a2069d9)) u_s60_g3_p1 (.addr(word_addr[5:0]), .out(u_s60_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[60] = u_s60_g0_p0_y; lane_b1[60] = u_s60_g0_p1_y; end
      2'd1: begin lane_b0[60] = u_s60_g1_p0_y; lane_b1[60] = u_s60_g1_p1_y; end
      2'd2: begin lane_b0[60] = u_s60_g2_p0_y; lane_b1[60] = u_s60_g2_p1_y; end
      2'd3: begin lane_b0[60] = u_s60_g3_p0_y; lane_b1[60] = u_s60_g3_p1_y; end
      default: begin lane_b0[60] = 1'b0; lane_b1[60] = 1'b0; end
    endcase
  end
  wire u_s61_g0_p0_y, u_s61_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6c8086218411d510)) u_s61_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0161595859aa204b)) u_s61_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6c8086218411d510)) u_s61_g0_p0 (.addr(word_addr[5:0]), .out(u_s61_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0161595859aa204b)) u_s61_g0_p1 (.addr(word_addr[5:0]), .out(u_s61_g0_p1_y));
`endif
  wire u_s61_g1_p0_y, u_s61_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h9582408c8eb10851)) u_s61_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h200598503104402c)) u_s61_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h9582408c8eb10851)) u_s61_g1_p0 (.addr(word_addr[5:0]), .out(u_s61_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h200598503104402c)) u_s61_g1_p1 (.addr(word_addr[5:0]), .out(u_s61_g1_p1_y));
`endif
  wire u_s61_g2_p0_y, u_s61_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h3519313200805968)) u_s61_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc26202406a52a604)) u_s61_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h3519313200805968)) u_s61_g2_p0 (.addr(word_addr[5:0]), .out(u_s61_g2_p0_y));
  lut6_bit_plane #(.INIT(64'hc26202406a52a604)) u_s61_g2_p1 (.addr(word_addr[5:0]), .out(u_s61_g2_p1_y));
`endif
  wire u_s61_g3_p0_y, u_s61_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h028018001543860c)) u_s61_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2815a3a0a0204950)) u_s61_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h028018001543860c)) u_s61_g3_p0 (.addr(word_addr[5:0]), .out(u_s61_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h2815a3a0a0204950)) u_s61_g3_p1 (.addr(word_addr[5:0]), .out(u_s61_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[61] = u_s61_g0_p0_y; lane_b1[61] = u_s61_g0_p1_y; end
      2'd1: begin lane_b0[61] = u_s61_g1_p0_y; lane_b1[61] = u_s61_g1_p1_y; end
      2'd2: begin lane_b0[61] = u_s61_g2_p0_y; lane_b1[61] = u_s61_g2_p1_y; end
      2'd3: begin lane_b0[61] = u_s61_g3_p0_y; lane_b1[61] = u_s61_g3_p1_y; end
      default: begin lane_b0[61] = 1'b0; lane_b1[61] = 1'b0; end
    endcase
  end
  wire u_s62_g0_p0_y, u_s62_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8009459c0c210240)) u_s62_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h77329a43821c5981)) u_s62_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8009459c0c210240)) u_s62_g0_p0 (.addr(word_addr[5:0]), .out(u_s62_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h77329a43821c5981)) u_s62_g0_p1 (.addr(word_addr[5:0]), .out(u_s62_g0_p1_y));
`endif
  wire u_s62_g1_p0_y, u_s62_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h623110260a44440c)) u_s62_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h9d0eac11003b3272)) u_s62_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h623110260a44440c)) u_s62_g1_p0 (.addr(word_addr[5:0]), .out(u_s62_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h9d0eac11003b3272)) u_s62_g1_p1 (.addr(word_addr[5:0]), .out(u_s62_g1_p1_y));
`endif
  wire u_s62_g2_p0_y, u_s62_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h03720a60494c2057)) u_s62_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'ha400a58736011020)) u_s62_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h03720a60494c2057)) u_s62_g2_p0 (.addr(word_addr[5:0]), .out(u_s62_g2_p0_y));
  lut6_bit_plane #(.INIT(64'ha400a58736011020)) u_s62_g2_p1 (.addr(word_addr[5:0]), .out(u_s62_g2_p1_y));
`endif
  wire u_s62_g3_p0_y, u_s62_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h680d984430200573)) u_s62_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h958044884ec4208c)) u_s62_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h680d984430200573)) u_s62_g3_p0 (.addr(word_addr[5:0]), .out(u_s62_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h958044884ec4208c)) u_s62_g3_p1 (.addr(word_addr[5:0]), .out(u_s62_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[62] = u_s62_g0_p0_y; lane_b1[62] = u_s62_g0_p1_y; end
      2'd1: begin lane_b0[62] = u_s62_g1_p0_y; lane_b1[62] = u_s62_g1_p1_y; end
      2'd2: begin lane_b0[62] = u_s62_g2_p0_y; lane_b1[62] = u_s62_g2_p1_y; end
      2'd3: begin lane_b0[62] = u_s62_g3_p0_y; lane_b1[62] = u_s62_g3_p1_y; end
      default: begin lane_b0[62] = 1'b0; lane_b1[62] = 1'b0; end
    endcase
  end
  wire u_s63_g0_p0_y, u_s63_g0_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h02041850482b3283)) u_s63_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hf430c488b4148020)) u_s63_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h02041850482b3283)) u_s63_g0_p0 (.addr(word_addr[5:0]), .out(u_s63_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hf430c488b4148020)) u_s63_g0_p1 (.addr(word_addr[5:0]), .out(u_s63_g0_p1_y));
`endif
  wire u_s63_g1_p0_y, u_s63_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hd04d194229102d08)) u_s63_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2020c428808c10f1)) u_s63_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hd04d194229102d08)) u_s63_g1_p0 (.addr(word_addr[5:0]), .out(u_s63_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h2020c428808c10f1)) u_s63_g1_p1 (.addr(word_addr[5:0]), .out(u_s63_g1_p1_y));
`endif
  wire u_s63_g2_p0_y, u_s63_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h351c18092640c1ab)) u_s63_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0ae2e7e4d0170e04)) u_s63_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h351c18092640c1ab)) u_s63_g2_p0 (.addr(word_addr[5:0]), .out(u_s63_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0ae2e7e4d0170e04)) u_s63_g2_p1 (.addr(word_addr[5:0]), .out(u_s63_g2_p1_y));
`endif
  wire u_s63_g3_p0_y, u_s63_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h10380bc0de8aa8f4)) u_s63_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0841740601600101)) u_s63_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h10380bc0de8aa8f4)) u_s63_g3_p0 (.addr(word_addr[5:0]), .out(u_s63_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0841740601600101)) u_s63_g3_p1 (.addr(word_addr[5:0]), .out(u_s63_g3_p1_y));
`endif
  always_comb begin
    unique case (grp_sel)
      2'd0: begin lane_b0[63] = u_s63_g0_p0_y; lane_b1[63] = u_s63_g0_p1_y; end
      2'd1: begin lane_b0[63] = u_s63_g1_p0_y; lane_b1[63] = u_s63_g1_p1_y; end
      2'd2: begin lane_b0[63] = u_s63_g2_p0_y; lane_b1[63] = u_s63_g2_p1_y; end
      2'd3: begin lane_b0[63] = u_s63_g3_p0_y; lane_b1[63] = u_s63_g3_p1_y; end
      default: begin lane_b0[63] = 1'b0; lane_b1[63] = 1'b0; end
    endcase
  end
  integer k;
  always_ff @(posedge clk) begin
    for (k = 0; k < P; k = k + 1)
      trit_pack[2*k +: 2] <= {lane_b1[k], lane_b0[k]};
  end
endmodule
`default_nettype wire
