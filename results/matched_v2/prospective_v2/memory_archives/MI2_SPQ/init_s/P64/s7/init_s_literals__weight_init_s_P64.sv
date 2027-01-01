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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g2_p0 (.addr(word_addr[5:0]), .out(u_s0_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g2_p1 (.addr(word_addr[5:0]), .out(u_s0_g2_p1_y));
`endif
  wire u_s0_g3_p0_y, u_s0_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s0_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g3_p0 (.addr(word_addr[5:0]), .out(u_s0_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s0_g3_p1 (.addr(word_addr[5:0]), .out(u_s0_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g2_p0 (.addr(word_addr[5:0]), .out(u_s1_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g2_p1 (.addr(word_addr[5:0]), .out(u_s1_g2_p1_y));
`endif
  wire u_s1_g3_p0_y, u_s1_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s1_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g3_p0 (.addr(word_addr[5:0]), .out(u_s1_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s1_g3_p1 (.addr(word_addr[5:0]), .out(u_s1_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g2_p0 (.addr(word_addr[5:0]), .out(u_s2_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g2_p1 (.addr(word_addr[5:0]), .out(u_s2_g2_p1_y));
`endif
  wire u_s2_g3_p0_y, u_s2_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s2_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g3_p0 (.addr(word_addr[5:0]), .out(u_s2_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s2_g3_p1 (.addr(word_addr[5:0]), .out(u_s2_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g2_p0 (.addr(word_addr[5:0]), .out(u_s3_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g2_p1 (.addr(word_addr[5:0]), .out(u_s3_g2_p1_y));
`endif
  wire u_s3_g3_p0_y, u_s3_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s3_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g3_p0 (.addr(word_addr[5:0]), .out(u_s3_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s3_g3_p1 (.addr(word_addr[5:0]), .out(u_s3_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g2_p0 (.addr(word_addr[5:0]), .out(u_s4_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g2_p1 (.addr(word_addr[5:0]), .out(u_s4_g2_p1_y));
`endif
  wire u_s4_g3_p0_y, u_s4_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s4_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g3_p0 (.addr(word_addr[5:0]), .out(u_s4_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s4_g3_p1 (.addr(word_addr[5:0]), .out(u_s4_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h1291230260024808)) u_s5_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0040500000600021)) u_s5_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1291230260024808)) u_s5_g2_p0 (.addr(word_addr[5:0]), .out(u_s5_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0040500000600021)) u_s5_g2_p1 (.addr(word_addr[5:0]), .out(u_s5_g2_p1_y));
`endif
  wire u_s5_g3_p0_y, u_s5_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h568508004203c520)) u_s5_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0048200080440810)) u_s5_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h568508004203c520)) u_s5_g3_p0 (.addr(word_addr[5:0]), .out(u_s5_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0048200080440810)) u_s5_g3_p1 (.addr(word_addr[5:0]), .out(u_s5_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h21800010a0620009)) u_s6_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1250222a10800002)) u_s6_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h21800010a0620009)) u_s6_g2_p0 (.addr(word_addr[5:0]), .out(u_s6_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1250222a10800002)) u_s6_g2_p1 (.addr(word_addr[5:0]), .out(u_s6_g2_p1_y));
`endif
  wire u_s6_g3_p0_y, u_s6_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h040c000000010030)) u_s6_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h42c3000a0104c000)) u_s6_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h040c000000010030)) u_s6_g3_p0 (.addr(word_addr[5:0]), .out(u_s6_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h42c3000a0104c000)) u_s6_g3_p1 (.addr(word_addr[5:0]), .out(u_s6_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h61808010a266942b)) u_s7_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h125536aa50804040)) u_s7_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h61808010a266942b)) u_s7_g2_p0 (.addr(word_addr[5:0]), .out(u_s7_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h125536aa50804040)) u_s7_g2_p1 (.addr(word_addr[5:0]), .out(u_s7_g2_p1_y));
`endif
  wire u_s7_g3_p0_y, u_s7_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0408024284890830)) u_s7_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h52e7a8084144c500)) u_s7_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0408024284890830)) u_s7_g3_p0 (.addr(word_addr[5:0]), .out(u_s7_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h52e7a8084144c500)) u_s7_g3_p1 (.addr(word_addr[5:0]), .out(u_s7_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h529002026002140a)) u_s8_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0100100810440000)) u_s8_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h529002026002140a)) u_s8_g0_p0 (.addr(word_addr[5:0]), .out(u_s8_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0100100810440000)) u_s8_g0_p1 (.addr(word_addr[5:0]), .out(u_s8_g0_p1_y));
`endif
  wire u_s8_g1_p0_y, u_s8_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1002000041414020)) u_s8_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h044c800808040000)) u_s8_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1002000041414020)) u_s8_g1_p0 (.addr(word_addr[5:0]), .out(u_s8_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h044c800808040000)) u_s8_g1_p1 (.addr(word_addr[5:0]), .out(u_s8_g1_p1_y));
`endif
  wire u_s8_g2_p0_y, u_s8_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4251020a10000402)) u_s8_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h01801010e06280a9)) u_s8_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4251020a10000402)) u_s8_g2_p0 (.addr(word_addr[5:0]), .out(u_s8_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h01801010e06280a9)) u_s8_g2_p1 (.addr(word_addr[5:0]), .out(u_s8_g2_p1_y));
`endif
  wire u_s8_g3_p0_y, u_s8_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h12c38a0849444000)) u_s8_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4408000004010930)) u_s8_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h12c38a0849444000)) u_s8_g3_p0 (.addr(word_addr[5:0]), .out(u_s8_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h4408000004010930)) u_s8_g3_p1 (.addr(word_addr[5:0]), .out(u_s8_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h11002000b0400042)) u_s9_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6200000840201020)) u_s9_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h11002000b0400042)) u_s9_g0_p0 (.addr(word_addr[5:0]), .out(u_s9_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h6200000840201020)) u_s9_g0_p1 (.addr(word_addr[5:0]), .out(u_s9_g0_p1_y));
`endif
  wire u_s9_g1_p0_y, u_s9_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4089020000008020)) u_s9_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1404000009004000)) u_s9_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4089020000008020)) u_s9_g1_p0 (.addr(word_addr[5:0]), .out(u_s9_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h1404000009004000)) u_s9_g1_p1 (.addr(word_addr[5:0]), .out(u_s9_g1_p1_y));
`endif
  wire u_s9_g2_p0_y, u_s9_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00001000c0420008)) u_s9_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5040000810000400)) u_s9_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00001000c0420008)) u_s9_g2_p0 (.addr(word_addr[5:0]), .out(u_s9_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h5040000810000400)) u_s9_g2_p1 (.addr(word_addr[5:0]), .out(u_s9_g2_p1_y));
`endif
  wire u_s9_g3_p0_y, u_s9_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0008000004000110)) u_s9_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0280820808440000)) u_s9_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0008000004000110)) u_s9_g3_p0 (.addr(word_addr[5:0]), .out(u_s9_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0280820808440000)) u_s9_g3_p1 (.addr(word_addr[5:0]), .out(u_s9_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h118022003040040a)) u_s10_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6000100840a010a0)) u_s10_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h118022003040040a)) u_s10_g0_p0 (.addr(word_addr[5:0]), .out(u_s10_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h6000100840a010a0)) u_s10_g0_p1 (.addr(word_addr[5:0]), .out(u_s10_g0_p1_y));
`endif
  wire u_s10_g1_p0_y, u_s10_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0089020000418020)) u_s10_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h004400008d004000)) u_s10_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0089020000418020)) u_s10_g1_p0 (.addr(word_addr[5:0]), .out(u_s10_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h004400008d004000)) u_s10_g1_p1 (.addr(word_addr[5:0]), .out(u_s10_g1_p1_y));
`endif
  wire u_s10_g2_p0_y, u_s10_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6040000810001402)) u_s10_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1280320060020088)) u_s10_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6040000810001402)) u_s10_g2_p0 (.addr(word_addr[5:0]), .out(u_s10_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1280320060020088)) u_s10_g2_p1 (.addr(word_addr[5:0]), .out(u_s10_g2_p1_y));
`endif
  wire u_s10_g3_p0_y, u_s10_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0240020009440000)) u_s10_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4009000044018000)) u_s10_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0240020009440000)) u_s10_g3_p0 (.addr(word_addr[5:0]), .out(u_s10_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h4009000044018000)) u_s10_g3_p1 (.addr(word_addr[5:0]), .out(u_s10_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h11802202b000000a)) u_s11_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6240040840a01020)) u_s11_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h11802202b000000a)) u_s11_g0_p0 (.addr(word_addr[5:0]), .out(u_s11_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h6240040840a01020)) u_s11_g0_p1 (.addr(word_addr[5:0]), .out(u_s11_g0_p1_y));
`endif
  wire u_s11_g1_p0_y, u_s11_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h000b020002018020)) u_s11_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0444000089044000)) u_s11_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h000b020002018020)) u_s11_g1_p0 (.addr(word_addr[5:0]), .out(u_s11_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0444000089044000)) u_s11_g1_p1 (.addr(word_addr[5:0]), .out(u_s11_g1_p1_y));
`endif
  wire u_s11_g2_p0_y, u_s11_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6040000810001402)) u_s11_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1280320060020008)) u_s11_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6040000810001402)) u_s11_g2_p0 (.addr(word_addr[5:0]), .out(u_s11_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1280320060020008)) u_s11_g2_p1 (.addr(word_addr[5:0]), .out(u_s11_g2_p1_y));
`endif
  wire u_s11_g3_p0_y, u_s11_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0200020009440000)) u_s11_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4009000044018000)) u_s11_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0200020009440000)) u_s11_g3_p0 (.addr(word_addr[5:0]), .out(u_s11_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h4009000044018000)) u_s11_g3_p1 (.addr(word_addr[5:0]), .out(u_s11_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h52d0060060221400)) u_s12_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0100101090000002)) u_s12_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h52d0060060221400)) u_s12_g0_p0 (.addr(word_addr[5:0]), .out(u_s12_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0100101090000002)) u_s12_g0_p1 (.addr(word_addr[5:0]), .out(u_s12_g0_p1_y));
`endif
  wire u_s12_g1_p0_y, u_s12_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1004004049414070)) u_s12_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h400b800006008400)) u_s12_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1004004049414070)) u_s12_g1_p0 (.addr(word_addr[5:0]), .out(u_s12_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h400b800006008400)) u_s12_g1_p1 (.addr(word_addr[5:0]), .out(u_s12_g1_p1_y));
`endif
  wire u_s12_g2_p0_y, u_s12_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h10803000e0020008)) u_s12_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6040000810001402)) u_s12_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h10803000e0020008)) u_s12_g2_p0 (.addr(word_addr[5:0]), .out(u_s12_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h6040000810001402)) u_s12_g2_p1 (.addr(word_addr[5:0]), .out(u_s12_g2_p1_y));
`endif
  wire u_s12_g3_p0_y, u_s12_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4009000004010100)) u_s12_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0280820809440000)) u_s12_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4009000004010100)) u_s12_g3_p0 (.addr(word_addr[5:0]), .out(u_s12_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0280820809440000)) u_s12_g3_p1 (.addr(word_addr[5:0]), .out(u_s12_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h52d0020060221402)) u_s13_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000101890800020)) u_s13_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h52d0020060221402)) u_s13_g0_p0 (.addr(word_addr[5:0]), .out(u_s13_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000101890800020)) u_s13_g0_p1 (.addr(word_addr[5:0]), .out(u_s13_g0_p1_y));
`endif
  wire u_s13_g1_p0_y, u_s13_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1004020041410030)) u_s13_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0042800006008000)) u_s13_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1004020041410030)) u_s13_g1_p0 (.addr(word_addr[5:0]), .out(u_s13_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0042800006008000)) u_s13_g1_p1 (.addr(word_addr[5:0]), .out(u_s13_g1_p1_y));
`endif
  wire u_s13_g2_p0_y, u_s13_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1231320250020088)) u_s13_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6100000880601403)) u_s13_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1231320250020088)) u_s13_g2_p0 (.addr(word_addr[5:0]), .out(u_s13_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h6100000880601403)) u_s13_g2_p1 (.addr(word_addr[5:0]), .out(u_s13_g2_p1_y));
`endif
  wire u_s13_g3_p0_y, u_s13_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h50a308084100c020)) u_s13_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h020802028a000810)) u_s13_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h50a308084100c020)) u_s13_g3_p0 (.addr(word_addr[5:0]), .out(u_s13_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h020802028a000810)) u_s13_g3_p1 (.addr(word_addr[5:0]), .out(u_s13_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h11902200b000000a)) u_s14_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6200040840a01020)) u_s14_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h11902200b000000a)) u_s14_g0_p0 (.addr(word_addr[5:0]), .out(u_s14_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h6200040840a01020)) u_s14_g0_p1 (.addr(word_addr[5:0]), .out(u_s14_g0_p1_y));
`endif
  wire u_s14_g1_p0_y, u_s14_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h008b020002018020)) u_s14_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0444000089044000)) u_s14_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h008b020002018020)) u_s14_g1_p0 (.addr(word_addr[5:0]), .out(u_s14_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0444000089044000)) u_s14_g1_p1 (.addr(word_addr[5:0]), .out(u_s14_g1_p1_y));
`endif
  wire u_s14_g2_p0_y, u_s14_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1290320250020088)) u_s14_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6140000880601403)) u_s14_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1290320250020088)) u_s14_g2_p0 (.addr(word_addr[5:0]), .out(u_s14_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h6140000880601403)) u_s14_g2_p1 (.addr(word_addr[5:0]), .out(u_s14_g2_p1_y));
`endif
  wire u_s14_g3_p0_y, u_s14_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h548700084100c000)) u_s14_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h020802028a040010)) u_s14_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h548700084100c000)) u_s14_g3_p0 (.addr(word_addr[5:0]), .out(u_s14_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h020802028a040010)) u_s14_g3_p1 (.addr(word_addr[5:0]), .out(u_s14_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000101810000000)) u_s15_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5080060020201402)) u_s15_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000101810000000)) u_s15_g0_p0 (.addr(word_addr[5:0]), .out(u_s15_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h5080060020201402)) u_s15_g0_p1 (.addr(word_addr[5:0]), .out(u_s15_g0_p1_y));
`endif
  wire u_s15_g1_p0_y, u_s15_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0042800004008400)) u_s15_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1004000041410030)) u_s15_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0042800004008400)) u_s15_g1_p0 (.addr(word_addr[5:0]), .out(u_s15_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h1004000041410030)) u_s15_g1_p1 (.addr(word_addr[5:0]), .out(u_s15_g1_p1_y));
`endif
  wire u_s15_g2_p0_y, u_s15_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6100000880601403)) u_s15_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1211320250020088)) u_s15_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6100000880601403)) u_s15_g2_p0 (.addr(word_addr[5:0]), .out(u_s15_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1211320250020088)) u_s15_g2_p1 (.addr(word_addr[5:0]), .out(u_s15_g2_p1_y));
`endif
  wire u_s15_g3_p0_y, u_s15_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h020802028a000810)) u_s15_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h50a308084100c020)) u_s15_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h020802028a000810)) u_s15_g3_p0 (.addr(word_addr[5:0]), .out(u_s15_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h50a308084100c020)) u_s15_g3_p1 (.addr(word_addr[5:0]), .out(u_s15_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s16_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s16_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s16_g0_p0 (.addr(word_addr[5:0]), .out(u_s16_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s16_g0_p1 (.addr(word_addr[5:0]), .out(u_s16_g0_p1_y));
`endif
  wire u_s16_g1_p0_y, u_s16_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s16_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s16_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s16_g1_p0 (.addr(word_addr[5:0]), .out(u_s16_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s16_g1_p1 (.addr(word_addr[5:0]), .out(u_s16_g1_p1_y));
`endif
  wire u_s16_g2_p0_y, u_s16_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s16_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s16_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s16_g2_p0 (.addr(word_addr[5:0]), .out(u_s16_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s16_g2_p1 (.addr(word_addr[5:0]), .out(u_s16_g2_p1_y));
`endif
  wire u_s16_g3_p0_y, u_s16_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s16_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s16_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s16_g3_p0 (.addr(word_addr[5:0]), .out(u_s16_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s16_g3_p1 (.addr(word_addr[5:0]), .out(u_s16_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s17_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s17_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s17_g0_p0 (.addr(word_addr[5:0]), .out(u_s17_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s17_g0_p1 (.addr(word_addr[5:0]), .out(u_s17_g0_p1_y));
`endif
  wire u_s17_g1_p0_y, u_s17_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s17_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s17_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s17_g1_p0 (.addr(word_addr[5:0]), .out(u_s17_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s17_g1_p1 (.addr(word_addr[5:0]), .out(u_s17_g1_p1_y));
`endif
  wire u_s17_g2_p0_y, u_s17_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s17_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s17_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s17_g2_p0 (.addr(word_addr[5:0]), .out(u_s17_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s17_g2_p1 (.addr(word_addr[5:0]), .out(u_s17_g2_p1_y));
`endif
  wire u_s17_g3_p0_y, u_s17_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s17_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s17_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s17_g3_p0 (.addr(word_addr[5:0]), .out(u_s17_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s17_g3_p1 (.addr(word_addr[5:0]), .out(u_s17_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s18_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s18_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s18_g0_p0 (.addr(word_addr[5:0]), .out(u_s18_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s18_g0_p1 (.addr(word_addr[5:0]), .out(u_s18_g0_p1_y));
`endif
  wire u_s18_g1_p0_y, u_s18_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s18_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s18_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s18_g1_p0 (.addr(word_addr[5:0]), .out(u_s18_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s18_g1_p1 (.addr(word_addr[5:0]), .out(u_s18_g1_p1_y));
`endif
  wire u_s18_g2_p0_y, u_s18_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s18_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s18_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s18_g2_p0 (.addr(word_addr[5:0]), .out(u_s18_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s18_g2_p1 (.addr(word_addr[5:0]), .out(u_s18_g2_p1_y));
`endif
  wire u_s18_g3_p0_y, u_s18_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s18_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s18_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s18_g3_p0 (.addr(word_addr[5:0]), .out(u_s18_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s18_g3_p1 (.addr(word_addr[5:0]), .out(u_s18_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s19_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s19_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s19_g0_p0 (.addr(word_addr[5:0]), .out(u_s19_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s19_g0_p1 (.addr(word_addr[5:0]), .out(u_s19_g0_p1_y));
`endif
  wire u_s19_g1_p0_y, u_s19_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s19_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s19_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s19_g1_p0 (.addr(word_addr[5:0]), .out(u_s19_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s19_g1_p1 (.addr(word_addr[5:0]), .out(u_s19_g1_p1_y));
`endif
  wire u_s19_g2_p0_y, u_s19_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s19_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s19_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s19_g2_p0 (.addr(word_addr[5:0]), .out(u_s19_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s19_g2_p1 (.addr(word_addr[5:0]), .out(u_s19_g2_p1_y));
`endif
  wire u_s19_g3_p0_y, u_s19_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s19_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s19_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s19_g3_p0 (.addr(word_addr[5:0]), .out(u_s19_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s19_g3_p1 (.addr(word_addr[5:0]), .out(u_s19_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s20_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s20_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s20_g0_p0 (.addr(word_addr[5:0]), .out(u_s20_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s20_g0_p1 (.addr(word_addr[5:0]), .out(u_s20_g0_p1_y));
`endif
  wire u_s20_g1_p0_y, u_s20_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s20_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s20_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s20_g1_p0 (.addr(word_addr[5:0]), .out(u_s20_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s20_g1_p1 (.addr(word_addr[5:0]), .out(u_s20_g1_p1_y));
`endif
  wire u_s20_g2_p0_y, u_s20_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s20_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s20_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s20_g2_p0 (.addr(word_addr[5:0]), .out(u_s20_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s20_g2_p1 (.addr(word_addr[5:0]), .out(u_s20_g2_p1_y));
`endif
  wire u_s20_g3_p0_y, u_s20_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s20_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s20_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s20_g3_p0 (.addr(word_addr[5:0]), .out(u_s20_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s20_g3_p1 (.addr(word_addr[5:0]), .out(u_s20_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s21_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s21_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s21_g0_p0 (.addr(word_addr[5:0]), .out(u_s21_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s21_g0_p1 (.addr(word_addr[5:0]), .out(u_s21_g0_p1_y));
`endif
  wire u_s21_g1_p0_y, u_s21_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s21_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s21_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s21_g1_p0 (.addr(word_addr[5:0]), .out(u_s21_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s21_g1_p1 (.addr(word_addr[5:0]), .out(u_s21_g1_p1_y));
`endif
  wire u_s21_g2_p0_y, u_s21_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0180810020261c00)) u_s21_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1210502a10c80023)) u_s21_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0180810020261c00)) u_s21_g2_p0 (.addr(word_addr[5:0]), .out(u_s21_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1210502a10c80023)) u_s21_g2_p1 (.addr(word_addr[5:0]), .out(u_s21_g2_p1_y));
`endif
  wire u_s21_g3_p0_y, u_s21_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h568c0a0808030420)) u_s21_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0040a0020244c901)) u_s21_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h568c0a0808030420)) u_s21_g3_p0 (.addr(word_addr[5:0]), .out(u_s21_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0040a0020244c901)) u_s21_g3_p1 (.addr(word_addr[5:0]), .out(u_s21_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s22_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s22_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s22_g0_p0 (.addr(word_addr[5:0]), .out(u_s22_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s22_g0_p1 (.addr(word_addr[5:0]), .out(u_s22_g0_p1_y));
`endif
  wire u_s22_g1_p0_y, u_s22_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s22_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s22_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s22_g1_p0 (.addr(word_addr[5:0]), .out(u_s22_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s22_g1_p1 (.addr(word_addr[5:0]), .out(u_s22_g1_p1_y));
`endif
  wire u_s22_g2_p0_y, u_s22_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1070500810c00023)) u_s22_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h01818300e0045c00)) u_s22_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1070500810c00023)) u_s22_g2_p0 (.addr(word_addr[5:0]), .out(u_s22_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h01818300e0045c00)) u_s22_g2_p1 (.addr(word_addr[5:0]), .out(u_s22_g2_p1_y));
`endif
  wire u_s22_g3_p0_y, u_s22_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0043a00000448800)) u_s22_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h560c080048030420)) u_s22_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0043a00000448800)) u_s22_g3_p0 (.addr(word_addr[5:0]), .out(u_s22_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h560c080048030420)) u_s22_g3_p1 (.addr(word_addr[5:0]), .out(u_s22_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0100140020c00080)) u_s23_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5260020a00221002)) u_s23_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0100140020c00080)) u_s23_g0_p0 (.addr(word_addr[5:0]), .out(u_s23_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h5260020a00221002)) u_s23_g0_p1 (.addr(word_addr[5:0]), .out(u_s23_g0_p1_y));
`endif
  wire u_s23_g1_p0_y, u_s23_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0009000002008400)) u_s23_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1404020009404020)) u_s23_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0009000002008400)) u_s23_g1_p0 (.addr(word_addr[5:0]), .out(u_s23_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h1404020009404020)) u_s23_g1_p1 (.addr(word_addr[5:0]), .out(u_s23_g1_p1_y));
`endif
  wire u_s23_g2_p0_y, u_s23_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0050500880800003)) u_s23_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1181030060021880)) u_s23_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0050500880800003)) u_s23_g2_p0 (.addr(word_addr[5:0]), .out(u_s23_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1181030060021880)) u_s23_g2_p1 (.addr(word_addr[5:0]), .out(u_s23_g2_p1_y));
`endif
  wire u_s23_g3_p0_y, u_s23_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0242220000440800)) u_s23_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5404080800030420)) u_s23_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0242220000440800)) u_s23_g3_p0 (.addr(word_addr[5:0]), .out(u_s23_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h5404080800030420)) u_s23_g3_p1 (.addr(word_addr[5:0]), .out(u_s23_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h6240100840801020)) u_s24_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h119026002040040a)) u_s24_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6240100840801020)) u_s24_g0_p0 (.addr(word_addr[5:0]), .out(u_s24_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h119026002040040a)) u_s24_g0_p1 (.addr(word_addr[5:0]), .out(u_s24_g0_p1_y));
`endif
  wire u_s24_g1_p0_y, u_s24_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h044680008c004000)) u_s24_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0089020040418020)) u_s24_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h044680008c004000)) u_s24_g1_p0 (.addr(word_addr[5:0]), .out(u_s24_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0089020040418020)) u_s24_g1_p1 (.addr(word_addr[5:0]), .out(u_s24_g1_p1_y));
`endif
  wire u_s24_g2_p0_y, u_s24_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0180000010001400)) u_s24_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000100000020020)) u_s24_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0180000010001400)) u_s24_g2_p0 (.addr(word_addr[5:0]), .out(u_s24_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000100000020020)) u_s24_g2_p1 (.addr(word_addr[5:0]), .out(u_s24_g2_p1_y));
`endif
  wire u_s24_g3_p0_y, u_s24_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4688020008010020)) u_s24_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0040200004040100)) u_s24_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4688020008010020)) u_s24_g3_p0 (.addr(word_addr[5:0]), .out(u_s24_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0040200004040100)) u_s24_g3_p1 (.addr(word_addr[5:0]), .out(u_s24_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h108022002002040a)) u_s25_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2000100810800020)) u_s25_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h108022002002040a)) u_s25_g0_p0 (.addr(word_addr[5:0]), .out(u_s25_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h2000100810800020)) u_s25_g0_p1 (.addr(word_addr[5:0]), .out(u_s25_g0_p1_y));
`endif
  wire u_s25_g1_p0_y, u_s25_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1001000041010020)) u_s25_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0040800800040000)) u_s25_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1001000041010020)) u_s25_g1_p0 (.addr(word_addr[5:0]), .out(u_s25_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0040800800040000)) u_s25_g1_p1 (.addr(word_addr[5:0]), .out(u_s25_g1_p1_y));
`endif
  wire u_s25_g2_p0_y, u_s25_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6040000810001402)) u_s25_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1280320060020088)) u_s25_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6040000810001402)) u_s25_g2_p0 (.addr(word_addr[5:0]), .out(u_s25_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1280320060020088)) u_s25_g2_p1 (.addr(word_addr[5:0]), .out(u_s25_g2_p1_y));
`endif
  wire u_s25_g3_p0_y, u_s25_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0240020009440000)) u_s25_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4409000004018000)) u_s25_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0240020009440000)) u_s25_g3_p0 (.addr(word_addr[5:0]), .out(u_s25_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h4409000004018000)) u_s25_g3_p1 (.addr(word_addr[5:0]), .out(u_s25_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h118022022000040a)) u_s26_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6000100810801020)) u_s26_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h118022022000040a)) u_s26_g0_p0 (.addr(word_addr[5:0]), .out(u_s26_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h6000100810801020)) u_s26_g0_p1 (.addr(word_addr[5:0]), .out(u_s26_g0_p1_y));
`endif
  wire u_s26_g1_p0_y, u_s26_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1001020040010020)) u_s26_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0044000000040000)) u_s26_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1001020040010020)) u_s26_g1_p0 (.addr(word_addr[5:0]), .out(u_s26_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0044000000040000)) u_s26_g1_p1 (.addr(word_addr[5:0]), .out(u_s26_g1_p1_y));
`endif
  wire u_s26_g2_p0_y, u_s26_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4040000810000402)) u_s26_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h00801000e0020008)) u_s26_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4040000810000402)) u_s26_g2_p0 (.addr(word_addr[5:0]), .out(u_s26_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h00801000e0020008)) u_s26_g2_p1 (.addr(word_addr[5:0]), .out(u_s26_g2_p1_y));
`endif
  wire u_s26_g3_p0_y, u_s26_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0280820809440000)) u_s26_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h400c000004010100)) u_s26_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0280820809440000)) u_s26_g3_p0 (.addr(word_addr[5:0]), .out(u_s26_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h400c000004010100)) u_s26_g3_p1 (.addr(word_addr[5:0]), .out(u_s26_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h2000000810800020)) u_s27_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1180220020000402)) u_s27_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2000000810800020)) u_s27_g0_p0 (.addr(word_addr[5:0]), .out(u_s27_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h1180220020000402)) u_s27_g0_p1 (.addr(word_addr[5:0]), .out(u_s27_g0_p1_y));
`endif
  wire u_s27_g1_p0_y, u_s27_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0040000004000000)) u_s27_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0089020040010020)) u_s27_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0040000004000000)) u_s27_g1_p0 (.addr(word_addr[5:0]), .out(u_s27_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0089020040010020)) u_s27_g1_p1 (.addr(word_addr[5:0]), .out(u_s27_g1_p1_y));
`endif
  wire u_s27_g2_p0_y, u_s27_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4040000810001402)) u_s27_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h10801000e0020008)) u_s27_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4040000810001402)) u_s27_g2_p0 (.addr(word_addr[5:0]), .out(u_s27_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h10801000e0020008)) u_s27_g2_p1 (.addr(word_addr[5:0]), .out(u_s27_g2_p1_y));
`endif
  wire u_s27_g3_p0_y, u_s27_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0280820809440000)) u_s27_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4008000004010110)) u_s27_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0280820809440000)) u_s27_g3_p0 (.addr(word_addr[5:0]), .out(u_s27_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h4008000004010110)) u_s27_g3_p1 (.addr(word_addr[5:0]), .out(u_s27_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s28_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s28_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s28_g0_p0 (.addr(word_addr[5:0]), .out(u_s28_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s28_g0_p1 (.addr(word_addr[5:0]), .out(u_s28_g0_p1_y));
`endif
  wire u_s28_g1_p0_y, u_s28_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s28_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s28_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s28_g1_p0 (.addr(word_addr[5:0]), .out(u_s28_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s28_g1_p1 (.addr(word_addr[5:0]), .out(u_s28_g1_p1_y));
`endif
  wire u_s28_g2_p0_y, u_s28_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1080320060020008)) u_s28_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6040000800001402)) u_s28_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1080320060020008)) u_s28_g2_p0 (.addr(word_addr[5:0]), .out(u_s28_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h6040000800001402)) u_s28_g2_p1 (.addr(word_addr[5:0]), .out(u_s28_g2_p1_y));
`endif
  wire u_s28_g3_p0_y, u_s28_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4009000044018000)) u_s28_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0200020009440000)) u_s28_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4009000044018000)) u_s28_g3_p0 (.addr(word_addr[5:0]), .out(u_s28_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0200020009440000)) u_s28_g3_p1 (.addr(word_addr[5:0]), .out(u_s28_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h6200000840a01020)) u_s29_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h11902202b000040a)) u_s29_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6200000840a01020)) u_s29_g0_p0 (.addr(word_addr[5:0]), .out(u_s29_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h11902202b000040a)) u_s29_g0_p1 (.addr(word_addr[5:0]), .out(u_s29_g0_p1_y));
`endif
  wire u_s29_g1_p0_y, u_s29_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h044400008d044000)) u_s29_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0089020040018020)) u_s29_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h044400008d044000)) u_s29_g1_p0 (.addr(word_addr[5:0]), .out(u_s29_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0089020040018020)) u_s29_g1_p1 (.addr(word_addr[5:0]), .out(u_s29_g1_p1_y));
`endif
  wire u_s29_g2_p0_y, u_s29_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6040000800001402)) u_s29_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1080300060020008)) u_s29_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6040000800001402)) u_s29_g2_p0 (.addr(word_addr[5:0]), .out(u_s29_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1080300060020008)) u_s29_g2_p1 (.addr(word_addr[5:0]), .out(u_s29_g2_p1_y));
`endif
  wire u_s29_g3_p0_y, u_s29_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0200020009440000)) u_s29_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4009000004018000)) u_s29_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0200020009440000)) u_s29_g3_p0 (.addr(word_addr[5:0]), .out(u_s29_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h4009000004018000)) u_s29_g3_p1 (.addr(word_addr[5:0]), .out(u_s29_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h1080220020000402)) u_s30_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2000100010000020)) u_s30_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1080220020000402)) u_s30_g0_p0 (.addr(word_addr[5:0]), .out(u_s30_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h2000100010000020)) u_s30_g0_p1 (.addr(word_addr[5:0]), .out(u_s30_g0_p1_y));
`endif
  wire u_s30_g1_p0_y, u_s30_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1001020041010020)) u_s30_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0040000000000000)) u_s30_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1001020041010020)) u_s30_g1_p0 (.addr(word_addr[5:0]), .out(u_s30_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0040000000000000)) u_s30_g1_p1 (.addr(word_addr[5:0]), .out(u_s30_g1_p1_y));
`endif
  wire u_s30_g2_p0_y, u_s30_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1080320040020008)) u_s30_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6040000800801402)) u_s30_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1080320040020008)) u_s30_g2_p0 (.addr(word_addr[5:0]), .out(u_s30_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h6040000800801402)) u_s30_g2_p1 (.addr(word_addr[5:0]), .out(u_s30_g2_p1_y));
`endif
  wire u_s30_g3_p0_y, u_s30_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h400d000044018000)) u_s30_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0200020009440000)) u_s30_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h400d000044018000)) u_s30_g3_p0 (.addr(word_addr[5:0]), .out(u_s30_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0200020009440000)) u_s30_g3_p1 (.addr(word_addr[5:0]), .out(u_s30_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s31_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s31_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s31_g0_p0 (.addr(word_addr[5:0]), .out(u_s31_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s31_g0_p1 (.addr(word_addr[5:0]), .out(u_s31_g0_p1_y));
`endif
  wire u_s31_g1_p0_y, u_s31_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s31_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s31_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s31_g1_p0 (.addr(word_addr[5:0]), .out(u_s31_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s31_g1_p1 (.addr(word_addr[5:0]), .out(u_s31_g1_p1_y));
`endif
  wire u_s31_g2_p0_y, u_s31_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1080320060020008)) u_s31_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6040000810001402)) u_s31_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1080320060020008)) u_s31_g2_p0 (.addr(word_addr[5:0]), .out(u_s31_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h6040000810001402)) u_s31_g2_p1 (.addr(word_addr[5:0]), .out(u_s31_g2_p1_y));
`endif
  wire u_s31_g3_p0_y, u_s31_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4009000004018000)) u_s31_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0200020009440000)) u_s31_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4009000004018000)) u_s31_g3_p0 (.addr(word_addr[5:0]), .out(u_s31_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0200020009440000)) u_s31_g3_p1 (.addr(word_addr[5:0]), .out(u_s31_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s32_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s32_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s32_g0_p0 (.addr(word_addr[5:0]), .out(u_s32_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s32_g0_p1 (.addr(word_addr[5:0]), .out(u_s32_g0_p1_y));
`endif
  wire u_s32_g1_p0_y, u_s32_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s32_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s32_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s32_g1_p0 (.addr(word_addr[5:0]), .out(u_s32_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s32_g1_p1 (.addr(word_addr[5:0]), .out(u_s32_g1_p1_y));
`endif
  wire u_s32_g2_p0_y, u_s32_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s32_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s32_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s32_g2_p0 (.addr(word_addr[5:0]), .out(u_s32_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s32_g2_p1 (.addr(word_addr[5:0]), .out(u_s32_g2_p1_y));
`endif
  wire u_s32_g3_p0_y, u_s32_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s32_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s32_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s32_g3_p0 (.addr(word_addr[5:0]), .out(u_s32_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s32_g3_p1 (.addr(word_addr[5:0]), .out(u_s32_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s33_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s33_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s33_g0_p0 (.addr(word_addr[5:0]), .out(u_s33_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s33_g0_p1 (.addr(word_addr[5:0]), .out(u_s33_g0_p1_y));
`endif
  wire u_s33_g1_p0_y, u_s33_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s33_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s33_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s33_g1_p0 (.addr(word_addr[5:0]), .out(u_s33_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s33_g1_p1 (.addr(word_addr[5:0]), .out(u_s33_g1_p1_y));
`endif
  wire u_s33_g2_p0_y, u_s33_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s33_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s33_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s33_g2_p0 (.addr(word_addr[5:0]), .out(u_s33_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s33_g2_p1 (.addr(word_addr[5:0]), .out(u_s33_g2_p1_y));
`endif
  wire u_s33_g3_p0_y, u_s33_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s33_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s33_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s33_g3_p0 (.addr(word_addr[5:0]), .out(u_s33_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s33_g3_p1 (.addr(word_addr[5:0]), .out(u_s33_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s34_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s34_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s34_g0_p0 (.addr(word_addr[5:0]), .out(u_s34_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s34_g0_p1 (.addr(word_addr[5:0]), .out(u_s34_g0_p1_y));
`endif
  wire u_s34_g1_p0_y, u_s34_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s34_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s34_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s34_g1_p0 (.addr(word_addr[5:0]), .out(u_s34_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s34_g1_p1 (.addr(word_addr[5:0]), .out(u_s34_g1_p1_y));
`endif
  wire u_s34_g2_p0_y, u_s34_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s34_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s34_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s34_g2_p0 (.addr(word_addr[5:0]), .out(u_s34_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s34_g2_p1 (.addr(word_addr[5:0]), .out(u_s34_g2_p1_y));
`endif
  wire u_s34_g3_p0_y, u_s34_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s34_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s34_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s34_g3_p0 (.addr(word_addr[5:0]), .out(u_s34_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s34_g3_p1 (.addr(word_addr[5:0]), .out(u_s34_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s35_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s35_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s35_g0_p0 (.addr(word_addr[5:0]), .out(u_s35_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s35_g0_p1 (.addr(word_addr[5:0]), .out(u_s35_g0_p1_y));
`endif
  wire u_s35_g1_p0_y, u_s35_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s35_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s35_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s35_g1_p0 (.addr(word_addr[5:0]), .out(u_s35_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s35_g1_p1 (.addr(word_addr[5:0]), .out(u_s35_g1_p1_y));
`endif
  wire u_s35_g2_p0_y, u_s35_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s35_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s35_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s35_g2_p0 (.addr(word_addr[5:0]), .out(u_s35_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s35_g2_p1 (.addr(word_addr[5:0]), .out(u_s35_g2_p1_y));
`endif
  wire u_s35_g3_p0_y, u_s35_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s35_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s35_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s35_g3_p0 (.addr(word_addr[5:0]), .out(u_s35_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s35_g3_p1 (.addr(word_addr[5:0]), .out(u_s35_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s36_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s36_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s36_g0_p0 (.addr(word_addr[5:0]), .out(u_s36_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s36_g0_p1 (.addr(word_addr[5:0]), .out(u_s36_g0_p1_y));
`endif
  wire u_s36_g1_p0_y, u_s36_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s36_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s36_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s36_g1_p0 (.addr(word_addr[5:0]), .out(u_s36_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s36_g1_p1 (.addr(word_addr[5:0]), .out(u_s36_g1_p1_y));
`endif
  wire u_s36_g2_p0_y, u_s36_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s36_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s36_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s36_g2_p0 (.addr(word_addr[5:0]), .out(u_s36_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s36_g2_p1 (.addr(word_addr[5:0]), .out(u_s36_g2_p1_y));
`endif
  wire u_s36_g3_p0_y, u_s36_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s36_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s36_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s36_g3_p0 (.addr(word_addr[5:0]), .out(u_s36_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s36_g3_p1 (.addr(word_addr[5:0]), .out(u_s36_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s37_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s37_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s37_g0_p0 (.addr(word_addr[5:0]), .out(u_s37_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s37_g0_p1 (.addr(word_addr[5:0]), .out(u_s37_g0_p1_y));
`endif
  wire u_s37_g1_p0_y, u_s37_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s37_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s37_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s37_g1_p0 (.addr(word_addr[5:0]), .out(u_s37_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s37_g1_p1 (.addr(word_addr[5:0]), .out(u_s37_g1_p1_y));
`endif
  wire u_s37_g2_p0_y, u_s37_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s37_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s37_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s37_g2_p0 (.addr(word_addr[5:0]), .out(u_s37_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s37_g2_p1 (.addr(word_addr[5:0]), .out(u_s37_g2_p1_y));
`endif
  wire u_s37_g3_p0_y, u_s37_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s37_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s37_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s37_g3_p0 (.addr(word_addr[5:0]), .out(u_s37_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s37_g3_p1 (.addr(word_addr[5:0]), .out(u_s37_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0180140030ca9443)) u_s38_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5241020a80200020)) u_s38_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0180140030ca9443)) u_s38_g0_p0 (.addr(word_addr[5:0]), .out(u_s38_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h5241020a80200020)) u_s38_g0_p1 (.addr(word_addr[5:0]), .out(u_s38_g0_p1_y));
`endif
  wire u_s38_g1_p0_y, u_s38_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h100c22080e040130)) u_s38_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h42c288000141c000)) u_s38_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h100c22080e040130)) u_s38_g1_p0 (.addr(word_addr[5:0]), .out(u_s38_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h42c288000141c000)) u_s38_g1_p1 (.addr(word_addr[5:0]), .out(u_s38_g1_p1_y));
`endif
  wire u_s38_g2_p0_y, u_s38_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s38_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s38_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s38_g2_p0 (.addr(word_addr[5:0]), .out(u_s38_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s38_g2_p1 (.addr(word_addr[5:0]), .out(u_s38_g2_p1_y));
`endif
  wire u_s38_g3_p0_y, u_s38_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s38_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s38_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s38_g3_p0 (.addr(word_addr[5:0]), .out(u_s38_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s38_g3_p1 (.addr(word_addr[5:0]), .out(u_s38_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000621000)) u_s39_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1050000800000002)) u_s39_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000621000)) u_s39_g0_p0 (.addr(word_addr[5:0]), .out(u_s39_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h1050000800000002)) u_s39_g0_p1 (.addr(word_addr[5:0]), .out(u_s39_g0_p1_y));
`endif
  wire u_s39_g1_p0_y, u_s39_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h408c020800000000)) u_s39_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0240000045400020)) u_s39_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h408c020800000000)) u_s39_g1_p0 (.addr(word_addr[5:0]), .out(u_s39_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0240000045400020)) u_s39_g1_p1 (.addr(word_addr[5:0]), .out(u_s39_g1_p1_y));
`endif
  wire u_s39_g2_p0_y, u_s39_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0090020830821402)) u_s39_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1100100080200000)) u_s39_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0090020830821402)) u_s39_g2_p0 (.addr(word_addr[5:0]), .out(u_s39_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1100100080200000)) u_s39_g2_p1 (.addr(word_addr[5:0]), .out(u_s39_g2_p1_y));
`endif
  wire u_s39_g3_p0_y, u_s39_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5002220804044020)) u_s39_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h06cc000200408000)) u_s39_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5002220804044020)) u_s39_g3_p0 (.addr(word_addr[5:0]), .out(u_s39_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h06cc000200408000)) u_s39_g3_p1 (.addr(word_addr[5:0]), .out(u_s39_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h01901418b2c08403)) u_s40_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h52652222402200e0)) u_s40_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h01901418b2c08403)) u_s40_g0_p0 (.addr(word_addr[5:0]), .out(u_s40_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h52652222402200e0)) u_s40_g0_p1 (.addr(word_addr[5:0]), .out(u_s40_g0_p1_y));
`endif
  wire u_s40_g1_p0_y, u_s40_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1408204a0c440130)) u_s40_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h42c60a000101c000)) u_s40_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1408204a0c440130)) u_s40_g1_p0 (.addr(word_addr[5:0]), .out(u_s40_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h42c60a000101c000)) u_s40_g1_p1 (.addr(word_addr[5:0]), .out(u_s40_g1_p1_y));
`endif
  wire u_s40_g2_p0_y, u_s40_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0080020030801400)) u_s40_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1110100080000000)) u_s40_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0080020030801400)) u_s40_g2_p0 (.addr(word_addr[5:0]), .out(u_s40_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1110100080000000)) u_s40_g2_p1 (.addr(word_addr[5:0]), .out(u_s40_g2_p1_y));
`endif
  wire u_s40_g3_p0_y, u_s40_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5007020804040020)) u_s40_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0240000200408000)) u_s40_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5007020804040020)) u_s40_g3_p0 (.addr(word_addr[5:0]), .out(u_s40_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0240000200408000)) u_s40_g3_p1 (.addr(word_addr[5:0]), .out(u_s40_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h5110000800800403)) u_s41_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h00e00002402a0000)) u_s41_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5110000800800403)) u_s41_g0_p0 (.addr(word_addr[5:0]), .out(u_s41_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h00e00002402a0000)) u_s41_g0_p1 (.addr(word_addr[5:0]), .out(u_s41_g0_p1_y));
`endif
  wire u_s41_g1_p0_y, u_s41_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0200800005400020)) u_s41_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h448e020800000010)) u_s41_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0200800005400020)) u_s41_g1_p0 (.addr(word_addr[5:0]), .out(u_s41_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h448e020800000010)) u_s41_g1_p1 (.addr(word_addr[5:0]), .out(u_s41_g1_p1_y));
`endif
  wire u_s41_g2_p0_y, u_s41_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1310101080020000)) u_s41_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h00c0820830841400)) u_s41_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1310101080020000)) u_s41_g2_p0 (.addr(word_addr[5:0]), .out(u_s41_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h00c0820830841400)) u_s41_g2_p1 (.addr(word_addr[5:0]), .out(u_s41_g2_p1_y));
`endif
  wire u_s41_g3_p0_y, u_s41_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0240a002c0408100)) u_s41_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5407020808010020)) u_s41_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0240a002c0408100)) u_s41_g3_p0 (.addr(word_addr[5:0]), .out(u_s41_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h5407020808010020)) u_s41_g3_p1 (.addr(word_addr[5:0]), .out(u_s41_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h00e01000202a0400)) u_s42_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5210000000000002)) u_s42_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00e01000202a0400)) u_s42_g0_p0 (.addr(word_addr[5:0]), .out(u_s42_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h5210000000000002)) u_s42_g0_p1 (.addr(word_addr[5:0]), .out(u_s42_g0_p1_y));
`endif
  wire u_s42_g1_p0_y, u_s42_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h148c000800000010)) u_s42_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h420080000500c020)) u_s42_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h148c000800000010)) u_s42_g1_p0 (.addr(word_addr[5:0]), .out(u_s42_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h420080000500c020)) u_s42_g1_p1 (.addr(word_addr[5:0]), .out(u_s42_g1_p1_y));
`endif
  wire u_s42_g2_p0_y, u_s42_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s42_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s42_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s42_g2_p0 (.addr(word_addr[5:0]), .out(u_s42_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s42_g2_p1 (.addr(word_addr[5:0]), .out(u_s42_g2_p1_y));
`endif
  wire u_s42_g3_p0_y, u_s42_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s42_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s42_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s42_g3_p0 (.addr(word_addr[5:0]), .out(u_s42_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s42_g3_p1 (.addr(word_addr[5:0]), .out(u_s42_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h00c00000402a0000)) u_s43_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5210000010000002)) u_s43_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00c00000402a0000)) u_s43_g0_p0 (.addr(word_addr[5:0]), .out(u_s43_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h5210000010000002)) u_s43_g0_p1 (.addr(word_addr[5:0]), .out(u_s43_g0_p1_y));
`endif
  wire u_s43_g1_p0_y, u_s43_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h44ce000800000000)) u_s43_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000200005000020)) u_s43_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h44ce000800000000)) u_s43_g1_p0 (.addr(word_addr[5:0]), .out(u_s43_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000200005000020)) u_s43_g1_p1 (.addr(word_addr[5:0]), .out(u_s43_g1_p1_y));
`endif
  wire u_s43_g2_p0_y, u_s43_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s43_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s43_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s43_g2_p0 (.addr(word_addr[5:0]), .out(u_s43_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s43_g2_p1 (.addr(word_addr[5:0]), .out(u_s43_g2_p1_y));
`endif
  wire u_s43_g3_p0_y, u_s43_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s43_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1000000000000000)) u_s43_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s43_g3_p0 (.addr(word_addr[5:0]), .out(u_s43_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h1000000000000000)) u_s43_g3_p1 (.addr(word_addr[5:0]), .out(u_s43_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h5010000800000002)) u_s44_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h00c0000000220000)) u_s44_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5010000800000002)) u_s44_g0_p0 (.addr(word_addr[5:0]), .out(u_s44_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h00c0000000220000)) u_s44_g0_p1 (.addr(word_addr[5:0]), .out(u_s44_g0_p1_y));
`endif
  wire u_s44_g1_p0_y, u_s44_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000005000020)) u_s44_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h04cc020800000010)) u_s44_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000005000020)) u_s44_g1_p0 (.addr(word_addr[5:0]), .out(u_s44_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h04cc020800000010)) u_s44_g1_p1 (.addr(word_addr[5:0]), .out(u_s44_g1_p1_y));
`endif
  wire u_s44_g2_p0_y, u_s44_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00c0800030801400)) u_s44_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1110100080000000)) u_s44_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00c0800030801400)) u_s44_g2_p0 (.addr(word_addr[5:0]), .out(u_s44_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1110100080000000)) u_s44_g2_p1 (.addr(word_addr[5:0]), .out(u_s44_g2_p1_y));
`endif
  wire u_s44_g3_p0_y, u_s44_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5487020800010020)) u_s44_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0240800080408100)) u_s44_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5487020800010020)) u_s44_g3_p0 (.addr(word_addr[5:0]), .out(u_s44_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0240800080408100)) u_s44_g3_p1 (.addr(word_addr[5:0]), .out(u_s44_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h00c01000400a0400)) u_s45_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5210000000000002)) u_s45_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00c01000400a0400)) u_s45_g0_p0 (.addr(word_addr[5:0]), .out(u_s45_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h5210000000000002)) u_s45_g0_p1 (.addr(word_addr[5:0]), .out(u_s45_g0_p1_y));
`endif
  wire u_s45_g1_p0_y, u_s45_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h048c000800000010)) u_s45_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h420080000500c020)) u_s45_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h048c000800000010)) u_s45_g1_p0 (.addr(word_addr[5:0]), .out(u_s45_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h420080000500c020)) u_s45_g1_p1 (.addr(word_addr[5:0]), .out(u_s45_g1_p1_y));
`endif
  wire u_s45_g2_p0_y, u_s45_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0090120820825c22)) u_s45_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0161c00090640000)) u_s45_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0090120820825c22)) u_s45_g2_p0 (.addr(word_addr[5:0]), .out(u_s45_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0161c00090640000)) u_s45_g2_p1 (.addr(word_addr[5:0]), .out(u_s45_g2_p1_y));
`endif
  wire u_s45_g3_p0_y, u_s45_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h100020080c464130)) u_s45_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h46ce000240018000)) u_s45_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h100020080c464130)) u_s45_g3_p0 (.addr(word_addr[5:0]), .out(u_s45_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h46ce000240018000)) u_s45_g3_p1 (.addr(word_addr[5:0]), .out(u_s45_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h00c00000002a0000)) u_s46_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5210000800000002)) u_s46_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00c00000002a0000)) u_s46_g0_p0 (.addr(word_addr[5:0]), .out(u_s46_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h5210000800000002)) u_s46_g0_p1 (.addr(word_addr[5:0]), .out(u_s46_g0_p1_y));
`endif
  wire u_s46_g1_p0_y, u_s46_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h04cc000800000010)) u_s46_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000800005004020)) u_s46_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h04cc000800000010)) u_s46_g1_p0 (.addr(word_addr[5:0]), .out(u_s46_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000800005004020)) u_s46_g1_p1 (.addr(word_addr[5:0]), .out(u_s46_g1_p1_y));
`endif
  wire u_s46_g2_p0_y, u_s46_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0080000030821402)) u_s46_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1140100080200000)) u_s46_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0080000030821402)) u_s46_g2_p0 (.addr(word_addr[5:0]), .out(u_s46_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1140100080200000)) u_s46_g2_p1 (.addr(word_addr[5:0]), .out(u_s46_g2_p1_y));
`endif
  wire u_s46_g3_p0_y, u_s46_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5006220804040020)) u_s46_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h06c8000200408000)) u_s46_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5006220804040020)) u_s46_g3_p0 (.addr(word_addr[5:0]), .out(u_s46_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h06c8000200408000)) u_s46_g3_p1 (.addr(word_addr[5:0]), .out(u_s46_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h5010000000000002)) u_s47_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h00c0000040220000)) u_s47_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5010000000000002)) u_s47_g0_p0 (.addr(word_addr[5:0]), .out(u_s47_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h00c0000040220000)) u_s47_g0_p1 (.addr(word_addr[5:0]), .out(u_s47_g0_p1_y));
`endif
  wire u_s47_g1_p0_y, u_s47_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000005000020)) u_s47_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h04cc000800000000)) u_s47_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000005000020)) u_s47_g1_p0 (.addr(word_addr[5:0]), .out(u_s47_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h04cc000800000000)) u_s47_g1_p1 (.addr(word_addr[5:0]), .out(u_s47_g1_p1_y));
`endif
  wire u_s47_g2_p0_y, u_s47_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00c0800030841400)) u_s47_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1210101080020000)) u_s47_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00c0800030841400)) u_s47_g2_p0 (.addr(word_addr[5:0]), .out(u_s47_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1210101080020000)) u_s47_g2_p1 (.addr(word_addr[5:0]), .out(u_s47_g2_p1_y));
`endif
  wire u_s47_g3_p0_y, u_s47_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5487020808010020)) u_s47_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h02408000c0408100)) u_s47_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5487020808010020)) u_s47_g3_p0 (.addr(word_addr[5:0]), .out(u_s47_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h02408000c0408100)) u_s47_g3_p1 (.addr(word_addr[5:0]), .out(u_s47_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s48_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s48_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s48_g0_p0 (.addr(word_addr[5:0]), .out(u_s48_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s48_g0_p1 (.addr(word_addr[5:0]), .out(u_s48_g0_p1_y));
`endif
  wire u_s48_g1_p0_y, u_s48_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s48_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s48_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s48_g1_p0 (.addr(word_addr[5:0]), .out(u_s48_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s48_g1_p1 (.addr(word_addr[5:0]), .out(u_s48_g1_p1_y));
`endif
  wire u_s48_g2_p0_y, u_s48_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s48_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s48_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s48_g2_p0 (.addr(word_addr[5:0]), .out(u_s48_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s48_g2_p1 (.addr(word_addr[5:0]), .out(u_s48_g2_p1_y));
`endif
  wire u_s48_g3_p0_y, u_s48_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s48_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s48_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s48_g3_p0 (.addr(word_addr[5:0]), .out(u_s48_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s48_g3_p1 (.addr(word_addr[5:0]), .out(u_s48_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s49_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s49_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s49_g0_p0 (.addr(word_addr[5:0]), .out(u_s49_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s49_g0_p1 (.addr(word_addr[5:0]), .out(u_s49_g0_p1_y));
`endif
  wire u_s49_g1_p0_y, u_s49_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s49_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s49_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s49_g1_p0 (.addr(word_addr[5:0]), .out(u_s49_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s49_g1_p1 (.addr(word_addr[5:0]), .out(u_s49_g1_p1_y));
`endif
  wire u_s49_g2_p0_y, u_s49_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s49_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s49_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s49_g2_p0 (.addr(word_addr[5:0]), .out(u_s49_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s49_g2_p1 (.addr(word_addr[5:0]), .out(u_s49_g2_p1_y));
`endif
  wire u_s49_g3_p0_y, u_s49_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s49_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s49_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s49_g3_p0 (.addr(word_addr[5:0]), .out(u_s49_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s49_g3_p1 (.addr(word_addr[5:0]), .out(u_s49_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s50_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s50_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s50_g0_p0 (.addr(word_addr[5:0]), .out(u_s50_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s50_g0_p1 (.addr(word_addr[5:0]), .out(u_s50_g0_p1_y));
`endif
  wire u_s50_g1_p0_y, u_s50_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s50_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s50_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s50_g1_p0 (.addr(word_addr[5:0]), .out(u_s50_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s50_g1_p1 (.addr(word_addr[5:0]), .out(u_s50_g1_p1_y));
`endif
  wire u_s50_g2_p0_y, u_s50_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s50_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s50_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s50_g2_p0 (.addr(word_addr[5:0]), .out(u_s50_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s50_g2_p1 (.addr(word_addr[5:0]), .out(u_s50_g2_p1_y));
`endif
  wire u_s50_g3_p0_y, u_s50_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s50_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s50_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s50_g3_p0 (.addr(word_addr[5:0]), .out(u_s50_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s50_g3_p1 (.addr(word_addr[5:0]), .out(u_s50_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s51_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s51_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s51_g0_p0 (.addr(word_addr[5:0]), .out(u_s51_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s51_g0_p1 (.addr(word_addr[5:0]), .out(u_s51_g0_p1_y));
`endif
  wire u_s51_g1_p0_y, u_s51_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s51_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s51_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s51_g1_p0 (.addr(word_addr[5:0]), .out(u_s51_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s51_g1_p1 (.addr(word_addr[5:0]), .out(u_s51_g1_p1_y));
`endif
  wire u_s51_g2_p0_y, u_s51_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s51_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s51_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s51_g2_p0 (.addr(word_addr[5:0]), .out(u_s51_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s51_g2_p1 (.addr(word_addr[5:0]), .out(u_s51_g2_p1_y));
`endif
  wire u_s51_g3_p0_y, u_s51_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s51_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s51_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s51_g3_p0 (.addr(word_addr[5:0]), .out(u_s51_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s51_g3_p1 (.addr(word_addr[5:0]), .out(u_s51_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s52_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s52_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s52_g0_p0 (.addr(word_addr[5:0]), .out(u_s52_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s52_g0_p1 (.addr(word_addr[5:0]), .out(u_s52_g0_p1_y));
`endif
  wire u_s52_g1_p0_y, u_s52_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s52_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s52_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s52_g1_p0 (.addr(word_addr[5:0]), .out(u_s52_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s52_g1_p1 (.addr(word_addr[5:0]), .out(u_s52_g1_p1_y));
`endif
  wire u_s52_g2_p0_y, u_s52_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s52_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s52_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s52_g2_p0 (.addr(word_addr[5:0]), .out(u_s52_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s52_g2_p1 (.addr(word_addr[5:0]), .out(u_s52_g2_p1_y));
`endif
  wire u_s52_g3_p0_y, u_s52_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s52_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s52_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s52_g3_p0 (.addr(word_addr[5:0]), .out(u_s52_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s52_g3_p1 (.addr(word_addr[5:0]), .out(u_s52_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s53_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s53_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s53_g0_p0 (.addr(word_addr[5:0]), .out(u_s53_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s53_g0_p1 (.addr(word_addr[5:0]), .out(u_s53_g0_p1_y));
`endif
  wire u_s53_g1_p0_y, u_s53_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s53_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s53_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s53_g1_p0 (.addr(word_addr[5:0]), .out(u_s53_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s53_g1_p1 (.addr(word_addr[5:0]), .out(u_s53_g1_p1_y));
`endif
  wire u_s53_g2_p0_y, u_s53_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s53_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s53_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s53_g2_p0 (.addr(word_addr[5:0]), .out(u_s53_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s53_g2_p1 (.addr(word_addr[5:0]), .out(u_s53_g2_p1_y));
`endif
  wire u_s53_g3_p0_y, u_s53_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s53_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s53_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s53_g3_p0 (.addr(word_addr[5:0]), .out(u_s53_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s53_g3_p1 (.addr(word_addr[5:0]), .out(u_s53_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h4080060000461080)) u_s54_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h12704008d0080403)) u_s54_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4080060000461080)) u_s54_g0_p0 (.addr(word_addr[5:0]), .out(u_s54_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h12704008d0080403)) u_s54_g0_p1 (.addr(word_addr[5:0]), .out(u_s54_g0_p1_y));
`endif
  wire u_s54_g1_p0_y, u_s54_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h548e000800030000)) u_s54_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0240a20001448120)) u_s54_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h548e000800030000)) u_s54_g1_p0 (.addr(word_addr[5:0]), .out(u_s54_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0240a20001448120)) u_s54_g1_p1 (.addr(word_addr[5:0]), .out(u_s54_g1_p1_y));
`endif
  wire u_s54_g2_p0_y, u_s54_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s54_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s54_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s54_g2_p0 (.addr(word_addr[5:0]), .out(u_s54_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s54_g2_p1 (.addr(word_addr[5:0]), .out(u_s54_g2_p1_y));
`endif
  wire u_s54_g3_p0_y, u_s54_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s54_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s54_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s54_g3_p0 (.addr(word_addr[5:0]), .out(u_s54_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s54_g3_p1 (.addr(word_addr[5:0]), .out(u_s54_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h1000000000000000)) u_s55_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0080000000000400)) u_s55_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1000000000000000)) u_s55_g0_p0 (.addr(word_addr[5:0]), .out(u_s55_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0080000000000400)) u_s55_g0_p1 (.addr(word_addr[5:0]), .out(u_s55_g0_p1_y));
`endif
  wire u_s55_g1_p0_y, u_s55_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4000000004000000)) u_s55_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0040000000000000)) u_s55_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4000000004000000)) u_s55_g1_p0 (.addr(word_addr[5:0]), .out(u_s55_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0040000000000000)) u_s55_g1_p1 (.addr(word_addr[5:0]), .out(u_s55_g1_p1_y));
`endif
  wire u_s55_g2_p0_y, u_s55_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0060c00a50290002)) u_s55_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0180150000820800)) u_s55_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0060c00a50290002)) u_s55_g2_p0 (.addr(word_addr[5:0]), .out(u_s55_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0180150000820800)) u_s55_g2_p1 (.addr(word_addr[5:0]), .out(u_s55_g2_p1_y));
`endif
  wire u_s55_g3_p0_y, u_s55_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h008200004105c801)) u_s55_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0404020800020530)) u_s55_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h008200004105c801)) u_s55_g3_p0 (.addr(word_addr[5:0]), .out(u_s55_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0404020800020530)) u_s55_g3_p1 (.addr(word_addr[5:0]), .out(u_s55_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0180150062840401)) u_s56_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5261402a00620022)) u_s56_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0180150062840401)) u_s56_g0_p0 (.addr(word_addr[5:0]), .out(u_s56_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h5261402a00620022)) u_s56_g0_p1 (.addr(word_addr[5:0]), .out(u_s56_g0_p1_y));
`endif
  wire u_s56_g1_p0_y, u_s56_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h100c000808000030)) u_s56_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h400282000000c000)) u_s56_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h100c000808000030)) u_s56_g1_p0 (.addr(word_addr[5:0]), .out(u_s56_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h400282000000c000)) u_s56_g1_p1 (.addr(word_addr[5:0]), .out(u_s56_g1_p1_y));
`endif
  wire u_s56_g2_p0_y, u_s56_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00c0000800000400)) u_s56_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000110000400000)) u_s56_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00c0000800000400)) u_s56_g2_p0 (.addr(word_addr[5:0]), .out(u_s56_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000110000400000)) u_s56_g2_p1 (.addr(word_addr[5:0]), .out(u_s56_g2_p1_y));
`endif
  wire u_s56_g3_p0_y, u_s56_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1080000800040000)) u_s56_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s56_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1080000800040000)) u_s56_g3_p0 (.addr(word_addr[5:0]), .out(u_s56_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s56_g3_p1 (.addr(word_addr[5:0]), .out(u_s56_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h00e01200202a1480)) u_s57_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5310000010000003)) u_s57_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00e01200202a1480)) u_s57_g0_p0 (.addr(word_addr[5:0]), .out(u_s57_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h5310000010000003)) u_s57_g0_p1 (.addr(word_addr[5:0]), .out(u_s57_g0_p1_y));
`endif
  wire u_s57_g1_p0_y, u_s57_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h04ce020800010010)) u_s57_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4200a0000540c020)) u_s57_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h04ce020800010010)) u_s57_g1_p0 (.addr(word_addr[5:0]), .out(u_s57_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h4200a0000540c020)) u_s57_g1_p1 (.addr(word_addr[5:0]), .out(u_s57_g1_p1_y));
`endif
  wire u_s57_g2_p0_y, u_s57_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1110100080020000)) u_s57_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0080c00830001400)) u_s57_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1110100080020000)) u_s57_g2_p0 (.addr(word_addr[5:0]), .out(u_s57_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0080c00830001400)) u_s57_g2_p1 (.addr(word_addr[5:0]), .out(u_s57_g2_p1_y));
`endif
  wire u_s57_g3_p0_y, u_s57_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0040800000408100)) u_s57_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5487020800050020)) u_s57_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0040800000408100)) u_s57_g3_p0 (.addr(word_addr[5:0]), .out(u_s57_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h5487020800050020)) u_s57_g3_p1 (.addr(word_addr[5:0]), .out(u_s57_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h00e00000402a0000)) u_s58_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5010000810000002)) u_s58_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00e00000402a0000)) u_s58_g0_p0 (.addr(word_addr[5:0]), .out(u_s58_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h5010000810000002)) u_s58_g0_p1 (.addr(word_addr[5:0]), .out(u_s58_g0_p1_y));
`endif
  wire u_s58_g1_p0_y, u_s58_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h448e000800000010)) u_s58_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000800005400020)) u_s58_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h448e000800000010)) u_s58_g1_p0 (.addr(word_addr[5:0]), .out(u_s58_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000800005400020)) u_s58_g1_p1 (.addr(word_addr[5:0]), .out(u_s58_g1_p1_y));
`endif
  wire u_s58_g2_p0_y, u_s58_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1140100080200000)) u_s58_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0080000830821402)) u_s58_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1140100080200000)) u_s58_g2_p0 (.addr(word_addr[5:0]), .out(u_s58_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0080000830821402)) u_s58_g2_p1 (.addr(word_addr[5:0]), .out(u_s58_g2_p1_y));
`endif
  wire u_s58_g3_p0_y, u_s58_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h06c8000200418000)) u_s58_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h500422080c040020)) u_s58_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h06c8000200418000)) u_s58_g3_p0 (.addr(word_addr[5:0]), .out(u_s58_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h500422080c040020)) u_s58_g3_p1 (.addr(word_addr[5:0]), .out(u_s58_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h00e00000402a0000)) u_s59_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5210000800000002)) u_s59_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00e00000402a0000)) u_s59_g0_p0 (.addr(word_addr[5:0]), .out(u_s59_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h5210000800000002)) u_s59_g0_p1 (.addr(word_addr[5:0]), .out(u_s59_g0_p1_y));
`endif
  wire u_s59_g1_p0_y, u_s59_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h048c020800000010)) u_s59_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h020080000540c020)) u_s59_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h048c020800000010)) u_s59_g1_p0 (.addr(word_addr[5:0]), .out(u_s59_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h020080000540c020)) u_s59_g1_p1 (.addr(word_addr[5:0]), .out(u_s59_g1_p1_y));
`endif
  wire u_s59_g2_p0_y, u_s59_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1000000000000000)) u_s59_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000820800400)) u_s59_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1000000000000000)) u_s59_g2_p0 (.addr(word_addr[5:0]), .out(u_s59_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000820800400)) u_s59_g2_p1 (.addr(word_addr[5:0]), .out(u_s59_g2_p1_y));
`endif
  wire u_s59_g3_p0_y, u_s59_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0440000000008000)) u_s59_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1000020800000020)) u_s59_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0440000000008000)) u_s59_g3_p0 (.addr(word_addr[5:0]), .out(u_s59_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h1000020800000020)) u_s59_g3_p1 (.addr(word_addr[5:0]), .out(u_s59_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h00c0000040220000)) u_s60_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5210000000000002)) u_s60_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00c0000040220000)) u_s60_g0_p0 (.addr(word_addr[5:0]), .out(u_s60_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h5210000000000002)) u_s60_g0_p1 (.addr(word_addr[5:0]), .out(u_s60_g0_p1_y));
`endif
  wire u_s60_g1_p0_y, u_s60_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h04cc000800000000)) u_s60_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000005000020)) u_s60_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h04cc000800000000)) u_s60_g1_p0 (.addr(word_addr[5:0]), .out(u_s60_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000005000020)) u_s60_g1_p1 (.addr(word_addr[5:0]), .out(u_s60_g1_p1_y));
`endif
  wire u_s60_g2_p0_y, u_s60_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0090020870821422)) u_s60_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1161d00080240000)) u_s60_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0090020870821422)) u_s60_g2_p0 (.addr(word_addr[5:0]), .out(u_s60_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1161d00080240000)) u_s60_g2_p1 (.addr(word_addr[5:0]), .out(u_s60_g2_p1_y));
`endif
  wire u_s60_g3_p0_y, u_s60_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h100020080c064030)) u_s60_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h06ca000200018000)) u_s60_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h100020080c064030)) u_s60_g3_p0 (.addr(word_addr[5:0]), .out(u_s60_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h06ca000200018000)) u_s60_g3_p1 (.addr(word_addr[5:0]), .out(u_s60_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h00c0000040220000)) u_s61_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5210000800000002)) u_s61_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00c0000040220000)) u_s61_g0_p0 (.addr(word_addr[5:0]), .out(u_s61_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h5210000800000002)) u_s61_g0_p1 (.addr(word_addr[5:0]), .out(u_s61_g0_p1_y));
`endif
  wire u_s61_g1_p0_y, u_s61_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h04cc000800000010)) u_s61_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0000000005000020)) u_s61_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h04cc000800000010)) u_s61_g1_p0 (.addr(word_addr[5:0]), .out(u_s61_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0000000005000020)) u_s61_g1_p1 (.addr(word_addr[5:0]), .out(u_s61_g1_p1_y));
`endif
  wire u_s61_g2_p0_y, u_s61_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1310101080020000)) u_s61_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h00c0800030801400)) u_s61_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1310101080020000)) u_s61_g2_p0 (.addr(word_addr[5:0]), .out(u_s61_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h00c0800030801400)) u_s61_g2_p1 (.addr(word_addr[5:0]), .out(u_s61_g2_p1_y));
`endif
  wire u_s61_g3_p0_y, u_s61_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0240800080408100)) u_s61_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5487020808010020)) u_s61_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0240800080408100)) u_s61_g3_p0 (.addr(word_addr[5:0]), .out(u_s61_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h5487020808010020)) u_s61_g3_p1 (.addr(word_addr[5:0]), .out(u_s61_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0110141032808403)) u_s62_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h52c5020ac02000a0)) u_s62_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0110141032808403)) u_s62_g0_p0 (.addr(word_addr[5:0]), .out(u_s62_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h52c5020ac02000a0)) u_s62_g0_p1 (.addr(word_addr[5:0]), .out(u_s62_g0_p1_y));
`endif
  wire u_s62_g1_p0_y, u_s62_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h140820080c440030)) u_s62_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h42c60a000101c000)) u_s62_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h140820080c440030)) u_s62_g1_p0 (.addr(word_addr[5:0]), .out(u_s62_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h42c60a000101c000)) u_s62_g1_p1 (.addr(word_addr[5:0]), .out(u_s62_g1_p1_y));
`endif
  wire u_s62_g2_p0_y, u_s62_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1110100080020000)) u_s62_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0080800030801400)) u_s62_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1110100080020000)) u_s62_g2_p0 (.addr(word_addr[5:0]), .out(u_s62_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0080800030801400)) u_s62_g2_p1 (.addr(word_addr[5:0]), .out(u_s62_g2_p1_y));
`endif
  wire u_s62_g3_p0_y, u_s62_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0240800000408000)) u_s62_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5487020800010020)) u_s62_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0240800000408000)) u_s62_g3_p0 (.addr(word_addr[5:0]), .out(u_s62_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h5487020800010020)) u_s62_g3_p1 (.addr(word_addr[5:0]), .out(u_s62_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h5010000810000002)) u_s63_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h00c0000000220000)) u_s63_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5010000810000002)) u_s63_g0_p0 (.addr(word_addr[5:0]), .out(u_s63_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h00c0000000220000)) u_s63_g0_p1 (.addr(word_addr[5:0]), .out(u_s63_g0_p1_y));
`endif
  wire u_s63_g1_p0_y, u_s63_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000005000020)) u_s63_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h04cc020800000000)) u_s63_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000005000020)) u_s63_g1_p0 (.addr(word_addr[5:0]), .out(u_s63_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h04cc020800000000)) u_s63_g1_p1 (.addr(word_addr[5:0]), .out(u_s63_g1_p1_y));
`endif
  wire u_s63_g2_p0_y, u_s63_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0080800030801400)) u_s63_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1110100080000000)) u_s63_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0080800030801400)) u_s63_g2_p0 (.addr(word_addr[5:0]), .out(u_s63_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1110100080000000)) u_s63_g2_p1 (.addr(word_addr[5:0]), .out(u_s63_g2_p1_y));
`endif
  wire u_s63_g3_p0_y, u_s63_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5487020800010020)) u_s63_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0240800000408100)) u_s63_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5487020800010020)) u_s63_g3_p0 (.addr(word_addr[5:0]), .out(u_s63_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0240800000408100)) u_s63_g3_p1 (.addr(word_addr[5:0]), .out(u_s63_g3_p1_y));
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
