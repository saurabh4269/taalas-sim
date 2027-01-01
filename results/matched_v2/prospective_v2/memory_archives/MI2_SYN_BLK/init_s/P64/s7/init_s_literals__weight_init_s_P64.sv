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
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s8_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s8_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s8_g0_p0 (.addr(word_addr[5:0]), .out(u_s8_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s8_g0_p1 (.addr(word_addr[5:0]), .out(u_s8_g0_p1_y));
`endif
  wire u_s8_g1_p0_y, u_s8_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s8_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s8_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s8_g1_p0 (.addr(word_addr[5:0]), .out(u_s8_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s8_g1_p1 (.addr(word_addr[5:0]), .out(u_s8_g1_p1_y));
`endif
  wire u_s8_g2_p0_y, u_s8_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s8_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s8_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s8_g2_p0 (.addr(word_addr[5:0]), .out(u_s8_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s8_g2_p1 (.addr(word_addr[5:0]), .out(u_s8_g2_p1_y));
`endif
  wire u_s8_g3_p0_y, u_s8_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s8_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s8_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s8_g3_p0 (.addr(word_addr[5:0]), .out(u_s8_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s8_g3_p1 (.addr(word_addr[5:0]), .out(u_s8_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s9_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s9_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s9_g0_p0 (.addr(word_addr[5:0]), .out(u_s9_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s9_g0_p1 (.addr(word_addr[5:0]), .out(u_s9_g0_p1_y));
`endif
  wire u_s9_g1_p0_y, u_s9_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s9_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s9_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s9_g1_p0 (.addr(word_addr[5:0]), .out(u_s9_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s9_g1_p1 (.addr(word_addr[5:0]), .out(u_s9_g1_p1_y));
`endif
  wire u_s9_g2_p0_y, u_s9_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s9_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s9_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s9_g2_p0 (.addr(word_addr[5:0]), .out(u_s9_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s9_g2_p1 (.addr(word_addr[5:0]), .out(u_s9_g2_p1_y));
`endif
  wire u_s9_g3_p0_y, u_s9_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s9_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s9_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s9_g3_p0 (.addr(word_addr[5:0]), .out(u_s9_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s9_g3_p1 (.addr(word_addr[5:0]), .out(u_s9_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s10_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s10_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s10_g0_p0 (.addr(word_addr[5:0]), .out(u_s10_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s10_g0_p1 (.addr(word_addr[5:0]), .out(u_s10_g0_p1_y));
`endif
  wire u_s10_g1_p0_y, u_s10_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s10_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s10_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s10_g1_p0 (.addr(word_addr[5:0]), .out(u_s10_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s10_g1_p1 (.addr(word_addr[5:0]), .out(u_s10_g1_p1_y));
`endif
  wire u_s10_g2_p0_y, u_s10_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s10_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s10_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s10_g2_p0 (.addr(word_addr[5:0]), .out(u_s10_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s10_g2_p1 (.addr(word_addr[5:0]), .out(u_s10_g2_p1_y));
`endif
  wire u_s10_g3_p0_y, u_s10_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s10_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s10_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s10_g3_p0 (.addr(word_addr[5:0]), .out(u_s10_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s10_g3_p1 (.addr(word_addr[5:0]), .out(u_s10_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s11_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s11_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s11_g0_p0 (.addr(word_addr[5:0]), .out(u_s11_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s11_g0_p1 (.addr(word_addr[5:0]), .out(u_s11_g0_p1_y));
`endif
  wire u_s11_g1_p0_y, u_s11_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s11_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s11_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s11_g1_p0 (.addr(word_addr[5:0]), .out(u_s11_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s11_g1_p1 (.addr(word_addr[5:0]), .out(u_s11_g1_p1_y));
`endif
  wire u_s11_g2_p0_y, u_s11_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s11_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s11_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s11_g2_p0 (.addr(word_addr[5:0]), .out(u_s11_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s11_g2_p1 (.addr(word_addr[5:0]), .out(u_s11_g2_p1_y));
`endif
  wire u_s11_g3_p0_y, u_s11_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s11_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s11_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s11_g3_p0 (.addr(word_addr[5:0]), .out(u_s11_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s11_g3_p1 (.addr(word_addr[5:0]), .out(u_s11_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s12_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s12_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s12_g0_p0 (.addr(word_addr[5:0]), .out(u_s12_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s12_g0_p1 (.addr(word_addr[5:0]), .out(u_s12_g0_p1_y));
`endif
  wire u_s12_g1_p0_y, u_s12_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s12_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s12_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s12_g1_p0 (.addr(word_addr[5:0]), .out(u_s12_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s12_g1_p1 (.addr(word_addr[5:0]), .out(u_s12_g1_p1_y));
`endif
  wire u_s12_g2_p0_y, u_s12_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s12_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s12_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s12_g2_p0 (.addr(word_addr[5:0]), .out(u_s12_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s12_g2_p1 (.addr(word_addr[5:0]), .out(u_s12_g2_p1_y));
`endif
  wire u_s12_g3_p0_y, u_s12_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s12_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s12_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s12_g3_p0 (.addr(word_addr[5:0]), .out(u_s12_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s12_g3_p1 (.addr(word_addr[5:0]), .out(u_s12_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s13_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s13_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s13_g0_p0 (.addr(word_addr[5:0]), .out(u_s13_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s13_g0_p1 (.addr(word_addr[5:0]), .out(u_s13_g0_p1_y));
`endif
  wire u_s13_g1_p0_y, u_s13_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s13_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s13_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s13_g1_p0 (.addr(word_addr[5:0]), .out(u_s13_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s13_g1_p1 (.addr(word_addr[5:0]), .out(u_s13_g1_p1_y));
`endif
  wire u_s13_g2_p0_y, u_s13_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s13_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s13_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s13_g2_p0 (.addr(word_addr[5:0]), .out(u_s13_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s13_g2_p1 (.addr(word_addr[5:0]), .out(u_s13_g2_p1_y));
`endif
  wire u_s13_g3_p0_y, u_s13_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s13_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s13_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s13_g3_p0 (.addr(word_addr[5:0]), .out(u_s13_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s13_g3_p1 (.addr(word_addr[5:0]), .out(u_s13_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s14_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s14_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s14_g0_p0 (.addr(word_addr[5:0]), .out(u_s14_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s14_g0_p1 (.addr(word_addr[5:0]), .out(u_s14_g0_p1_y));
`endif
  wire u_s14_g1_p0_y, u_s14_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s14_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s14_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s14_g1_p0 (.addr(word_addr[5:0]), .out(u_s14_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s14_g1_p1 (.addr(word_addr[5:0]), .out(u_s14_g1_p1_y));
`endif
  wire u_s14_g2_p0_y, u_s14_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s14_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s14_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s14_g2_p0 (.addr(word_addr[5:0]), .out(u_s14_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s14_g2_p1 (.addr(word_addr[5:0]), .out(u_s14_g2_p1_y));
`endif
  wire u_s14_g3_p0_y, u_s14_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s14_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s14_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s14_g3_p0 (.addr(word_addr[5:0]), .out(u_s14_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s14_g3_p1 (.addr(word_addr[5:0]), .out(u_s14_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s15_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s15_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s15_g0_p0 (.addr(word_addr[5:0]), .out(u_s15_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s15_g0_p1 (.addr(word_addr[5:0]), .out(u_s15_g0_p1_y));
`endif
  wire u_s15_g1_p0_y, u_s15_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s15_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s15_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s15_g1_p0 (.addr(word_addr[5:0]), .out(u_s15_g1_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s15_g1_p1 (.addr(word_addr[5:0]), .out(u_s15_g1_p1_y));
`endif
  wire u_s15_g2_p0_y, u_s15_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s15_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s15_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s15_g2_p0 (.addr(word_addr[5:0]), .out(u_s15_g2_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s15_g2_p1 (.addr(word_addr[5:0]), .out(u_s15_g2_p1_y));
`endif
  wire u_s15_g3_p0_y, u_s15_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s15_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s15_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s15_g3_p0 (.addr(word_addr[5:0]), .out(u_s15_g3_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s15_g3_p1 (.addr(word_addr[5:0]), .out(u_s15_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s16_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s16_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s16_g0_p0 (.addr(word_addr[5:0]), .out(u_s16_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s16_g0_p1 (.addr(word_addr[5:0]), .out(u_s16_g0_p1_y));
`endif
  wire u_s16_g1_p0_y, u_s16_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s16_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s16_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s16_g1_p0 (.addr(word_addr[5:0]), .out(u_s16_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s16_g1_p1 (.addr(word_addr[5:0]), .out(u_s16_g1_p1_y));
`endif
  wire u_s16_g2_p0_y, u_s16_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s16_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s16_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s16_g2_p0 (.addr(word_addr[5:0]), .out(u_s16_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s16_g2_p1 (.addr(word_addr[5:0]), .out(u_s16_g2_p1_y));
`endif
  wire u_s16_g3_p0_y, u_s16_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s16_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s16_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s16_g3_p0 (.addr(word_addr[5:0]), .out(u_s16_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s16_g3_p1 (.addr(word_addr[5:0]), .out(u_s16_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s17_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s17_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s17_g0_p0 (.addr(word_addr[5:0]), .out(u_s17_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s17_g0_p1 (.addr(word_addr[5:0]), .out(u_s17_g0_p1_y));
`endif
  wire u_s17_g1_p0_y, u_s17_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s17_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s17_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s17_g1_p0 (.addr(word_addr[5:0]), .out(u_s17_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s17_g1_p1 (.addr(word_addr[5:0]), .out(u_s17_g1_p1_y));
`endif
  wire u_s17_g2_p0_y, u_s17_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s17_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s17_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s17_g2_p0 (.addr(word_addr[5:0]), .out(u_s17_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s17_g2_p1 (.addr(word_addr[5:0]), .out(u_s17_g2_p1_y));
`endif
  wire u_s17_g3_p0_y, u_s17_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s17_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s17_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s17_g3_p0 (.addr(word_addr[5:0]), .out(u_s17_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s17_g3_p1 (.addr(word_addr[5:0]), .out(u_s17_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s18_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s18_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s18_g0_p0 (.addr(word_addr[5:0]), .out(u_s18_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s18_g0_p1 (.addr(word_addr[5:0]), .out(u_s18_g0_p1_y));
`endif
  wire u_s18_g1_p0_y, u_s18_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s18_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s18_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s18_g1_p0 (.addr(word_addr[5:0]), .out(u_s18_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s18_g1_p1 (.addr(word_addr[5:0]), .out(u_s18_g1_p1_y));
`endif
  wire u_s18_g2_p0_y, u_s18_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s18_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s18_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s18_g2_p0 (.addr(word_addr[5:0]), .out(u_s18_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s18_g2_p1 (.addr(word_addr[5:0]), .out(u_s18_g2_p1_y));
`endif
  wire u_s18_g3_p0_y, u_s18_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s18_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s18_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s18_g3_p0 (.addr(word_addr[5:0]), .out(u_s18_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s18_g3_p1 (.addr(word_addr[5:0]), .out(u_s18_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s19_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s19_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s19_g0_p0 (.addr(word_addr[5:0]), .out(u_s19_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s19_g0_p1 (.addr(word_addr[5:0]), .out(u_s19_g0_p1_y));
`endif
  wire u_s19_g1_p0_y, u_s19_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s19_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s19_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s19_g1_p0 (.addr(word_addr[5:0]), .out(u_s19_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s19_g1_p1 (.addr(word_addr[5:0]), .out(u_s19_g1_p1_y));
`endif
  wire u_s19_g2_p0_y, u_s19_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s19_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s19_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s19_g2_p0 (.addr(word_addr[5:0]), .out(u_s19_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s19_g2_p1 (.addr(word_addr[5:0]), .out(u_s19_g2_p1_y));
`endif
  wire u_s19_g3_p0_y, u_s19_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s19_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s19_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s19_g3_p0 (.addr(word_addr[5:0]), .out(u_s19_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s19_g3_p1 (.addr(word_addr[5:0]), .out(u_s19_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s20_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s20_g0_p0 (.addr(word_addr[5:0]), .out(u_s20_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s20_g0_p1 (.addr(word_addr[5:0]), .out(u_s20_g0_p1_y));
`endif
  wire u_s20_g1_p0_y, u_s20_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s20_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s20_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s20_g1_p0 (.addr(word_addr[5:0]), .out(u_s20_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s20_g1_p1 (.addr(word_addr[5:0]), .out(u_s20_g1_p1_y));
`endif
  wire u_s20_g2_p0_y, u_s20_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s20_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s20_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s20_g2_p0 (.addr(word_addr[5:0]), .out(u_s20_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s20_g2_p1 (.addr(word_addr[5:0]), .out(u_s20_g2_p1_y));
`endif
  wire u_s20_g3_p0_y, u_s20_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s20_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s20_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s20_g3_p0 (.addr(word_addr[5:0]), .out(u_s20_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s20_g3_p1 (.addr(word_addr[5:0]), .out(u_s20_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s21_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s21_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s21_g0_p0 (.addr(word_addr[5:0]), .out(u_s21_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s21_g0_p1 (.addr(word_addr[5:0]), .out(u_s21_g0_p1_y));
`endif
  wire u_s21_g1_p0_y, u_s21_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s21_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s21_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s21_g1_p0 (.addr(word_addr[5:0]), .out(u_s21_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s21_g1_p1 (.addr(word_addr[5:0]), .out(u_s21_g1_p1_y));
`endif
  wire u_s21_g2_p0_y, u_s21_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s21_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s21_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s21_g2_p0 (.addr(word_addr[5:0]), .out(u_s21_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s21_g2_p1 (.addr(word_addr[5:0]), .out(u_s21_g2_p1_y));
`endif
  wire u_s21_g3_p0_y, u_s21_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s21_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s21_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s21_g3_p0 (.addr(word_addr[5:0]), .out(u_s21_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s21_g3_p1 (.addr(word_addr[5:0]), .out(u_s21_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s22_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s22_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s22_g0_p0 (.addr(word_addr[5:0]), .out(u_s22_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s22_g0_p1 (.addr(word_addr[5:0]), .out(u_s22_g0_p1_y));
`endif
  wire u_s22_g1_p0_y, u_s22_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s22_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s22_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s22_g1_p0 (.addr(word_addr[5:0]), .out(u_s22_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s22_g1_p1 (.addr(word_addr[5:0]), .out(u_s22_g1_p1_y));
`endif
  wire u_s22_g2_p0_y, u_s22_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s22_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s22_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s22_g2_p0 (.addr(word_addr[5:0]), .out(u_s22_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s22_g2_p1 (.addr(word_addr[5:0]), .out(u_s22_g2_p1_y));
`endif
  wire u_s22_g3_p0_y, u_s22_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s22_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s22_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s22_g3_p0 (.addr(word_addr[5:0]), .out(u_s22_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s22_g3_p1 (.addr(word_addr[5:0]), .out(u_s22_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s23_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s23_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s23_g0_p0 (.addr(word_addr[5:0]), .out(u_s23_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s23_g0_p1 (.addr(word_addr[5:0]), .out(u_s23_g0_p1_y));
`endif
  wire u_s23_g1_p0_y, u_s23_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s23_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s23_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s23_g1_p0 (.addr(word_addr[5:0]), .out(u_s23_g1_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s23_g1_p1 (.addr(word_addr[5:0]), .out(u_s23_g1_p1_y));
`endif
  wire u_s23_g2_p0_y, u_s23_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s23_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s23_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s23_g2_p0 (.addr(word_addr[5:0]), .out(u_s23_g2_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s23_g2_p1 (.addr(word_addr[5:0]), .out(u_s23_g2_p1_y));
`endif
  wire u_s23_g3_p0_y, u_s23_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s23_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s23_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s23_g3_p0 (.addr(word_addr[5:0]), .out(u_s23_g3_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s23_g3_p1 (.addr(word_addr[5:0]), .out(u_s23_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s24_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s24_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s24_g0_p0 (.addr(word_addr[5:0]), .out(u_s24_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s24_g0_p1 (.addr(word_addr[5:0]), .out(u_s24_g0_p1_y));
`endif
  wire u_s24_g1_p0_y, u_s24_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s24_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s24_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s24_g1_p0 (.addr(word_addr[5:0]), .out(u_s24_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s24_g1_p1 (.addr(word_addr[5:0]), .out(u_s24_g1_p1_y));
`endif
  wire u_s24_g2_p0_y, u_s24_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s24_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s24_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s24_g2_p0 (.addr(word_addr[5:0]), .out(u_s24_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s24_g2_p1 (.addr(word_addr[5:0]), .out(u_s24_g2_p1_y));
`endif
  wire u_s24_g3_p0_y, u_s24_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s24_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s24_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s24_g3_p0 (.addr(word_addr[5:0]), .out(u_s24_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s24_g3_p1 (.addr(word_addr[5:0]), .out(u_s24_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s25_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s25_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s25_g0_p0 (.addr(word_addr[5:0]), .out(u_s25_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s25_g0_p1 (.addr(word_addr[5:0]), .out(u_s25_g0_p1_y));
`endif
  wire u_s25_g1_p0_y, u_s25_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s25_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s25_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s25_g1_p0 (.addr(word_addr[5:0]), .out(u_s25_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s25_g1_p1 (.addr(word_addr[5:0]), .out(u_s25_g1_p1_y));
`endif
  wire u_s25_g2_p0_y, u_s25_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s25_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s25_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s25_g2_p0 (.addr(word_addr[5:0]), .out(u_s25_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s25_g2_p1 (.addr(word_addr[5:0]), .out(u_s25_g2_p1_y));
`endif
  wire u_s25_g3_p0_y, u_s25_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s25_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s25_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s25_g3_p0 (.addr(word_addr[5:0]), .out(u_s25_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s25_g3_p1 (.addr(word_addr[5:0]), .out(u_s25_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s26_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s26_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s26_g0_p0 (.addr(word_addr[5:0]), .out(u_s26_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s26_g0_p1 (.addr(word_addr[5:0]), .out(u_s26_g0_p1_y));
`endif
  wire u_s26_g1_p0_y, u_s26_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s26_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s26_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s26_g1_p0 (.addr(word_addr[5:0]), .out(u_s26_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s26_g1_p1 (.addr(word_addr[5:0]), .out(u_s26_g1_p1_y));
`endif
  wire u_s26_g2_p0_y, u_s26_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s26_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s26_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s26_g2_p0 (.addr(word_addr[5:0]), .out(u_s26_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s26_g2_p1 (.addr(word_addr[5:0]), .out(u_s26_g2_p1_y));
`endif
  wire u_s26_g3_p0_y, u_s26_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s26_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s26_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s26_g3_p0 (.addr(word_addr[5:0]), .out(u_s26_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s26_g3_p1 (.addr(word_addr[5:0]), .out(u_s26_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s27_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s27_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s27_g0_p0 (.addr(word_addr[5:0]), .out(u_s27_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s27_g0_p1 (.addr(word_addr[5:0]), .out(u_s27_g0_p1_y));
`endif
  wire u_s27_g1_p0_y, u_s27_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s27_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s27_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s27_g1_p0 (.addr(word_addr[5:0]), .out(u_s27_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s27_g1_p1 (.addr(word_addr[5:0]), .out(u_s27_g1_p1_y));
`endif
  wire u_s27_g2_p0_y, u_s27_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s27_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s27_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s27_g2_p0 (.addr(word_addr[5:0]), .out(u_s27_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s27_g2_p1 (.addr(word_addr[5:0]), .out(u_s27_g2_p1_y));
`endif
  wire u_s27_g3_p0_y, u_s27_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s27_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s27_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s27_g3_p0 (.addr(word_addr[5:0]), .out(u_s27_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s27_g3_p1 (.addr(word_addr[5:0]), .out(u_s27_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s28_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s28_g0_p0 (.addr(word_addr[5:0]), .out(u_s28_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s28_g0_p1 (.addr(word_addr[5:0]), .out(u_s28_g0_p1_y));
`endif
  wire u_s28_g1_p0_y, u_s28_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s28_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s28_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s28_g1_p0 (.addr(word_addr[5:0]), .out(u_s28_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s28_g1_p1 (.addr(word_addr[5:0]), .out(u_s28_g1_p1_y));
`endif
  wire u_s28_g2_p0_y, u_s28_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s28_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s28_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s28_g2_p0 (.addr(word_addr[5:0]), .out(u_s28_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s28_g2_p1 (.addr(word_addr[5:0]), .out(u_s28_g2_p1_y));
`endif
  wire u_s28_g3_p0_y, u_s28_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s28_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s28_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s28_g3_p0 (.addr(word_addr[5:0]), .out(u_s28_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s28_g3_p1 (.addr(word_addr[5:0]), .out(u_s28_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s29_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s29_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s29_g0_p0 (.addr(word_addr[5:0]), .out(u_s29_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s29_g0_p1 (.addr(word_addr[5:0]), .out(u_s29_g0_p1_y));
`endif
  wire u_s29_g1_p0_y, u_s29_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s29_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s29_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s29_g1_p0 (.addr(word_addr[5:0]), .out(u_s29_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s29_g1_p1 (.addr(word_addr[5:0]), .out(u_s29_g1_p1_y));
`endif
  wire u_s29_g2_p0_y, u_s29_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s29_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s29_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s29_g2_p0 (.addr(word_addr[5:0]), .out(u_s29_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s29_g2_p1 (.addr(word_addr[5:0]), .out(u_s29_g2_p1_y));
`endif
  wire u_s29_g3_p0_y, u_s29_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s29_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s29_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s29_g3_p0 (.addr(word_addr[5:0]), .out(u_s29_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s29_g3_p1 (.addr(word_addr[5:0]), .out(u_s29_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s30_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s30_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s30_g0_p0 (.addr(word_addr[5:0]), .out(u_s30_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s30_g0_p1 (.addr(word_addr[5:0]), .out(u_s30_g0_p1_y));
`endif
  wire u_s30_g1_p0_y, u_s30_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s30_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s30_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s30_g1_p0 (.addr(word_addr[5:0]), .out(u_s30_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s30_g1_p1 (.addr(word_addr[5:0]), .out(u_s30_g1_p1_y));
`endif
  wire u_s30_g2_p0_y, u_s30_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s30_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s30_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s30_g2_p0 (.addr(word_addr[5:0]), .out(u_s30_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s30_g2_p1 (.addr(word_addr[5:0]), .out(u_s30_g2_p1_y));
`endif
  wire u_s30_g3_p0_y, u_s30_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s30_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s30_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s30_g3_p0 (.addr(word_addr[5:0]), .out(u_s30_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s30_g3_p1 (.addr(word_addr[5:0]), .out(u_s30_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s31_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s31_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s31_g0_p0 (.addr(word_addr[5:0]), .out(u_s31_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s31_g0_p1 (.addr(word_addr[5:0]), .out(u_s31_g0_p1_y));
`endif
  wire u_s31_g1_p0_y, u_s31_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s31_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s31_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s31_g1_p0 (.addr(word_addr[5:0]), .out(u_s31_g1_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s31_g1_p1 (.addr(word_addr[5:0]), .out(u_s31_g1_p1_y));
`endif
  wire u_s31_g2_p0_y, u_s31_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s31_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s31_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s31_g2_p0 (.addr(word_addr[5:0]), .out(u_s31_g2_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s31_g2_p1 (.addr(word_addr[5:0]), .out(u_s31_g2_p1_y));
`endif
  wire u_s31_g3_p0_y, u_s31_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s31_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s31_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s31_g3_p0 (.addr(word_addr[5:0]), .out(u_s31_g3_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s31_g3_p1 (.addr(word_addr[5:0]), .out(u_s31_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s32_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s32_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s32_g0_p0 (.addr(word_addr[5:0]), .out(u_s32_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s32_g0_p1 (.addr(word_addr[5:0]), .out(u_s32_g0_p1_y));
`endif
  wire u_s32_g1_p0_y, u_s32_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s32_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s32_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s32_g1_p0 (.addr(word_addr[5:0]), .out(u_s32_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s32_g1_p1 (.addr(word_addr[5:0]), .out(u_s32_g1_p1_y));
`endif
  wire u_s32_g2_p0_y, u_s32_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s32_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s32_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s32_g2_p0 (.addr(word_addr[5:0]), .out(u_s32_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s32_g2_p1 (.addr(word_addr[5:0]), .out(u_s32_g2_p1_y));
`endif
  wire u_s32_g3_p0_y, u_s32_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s32_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s32_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s32_g3_p0 (.addr(word_addr[5:0]), .out(u_s32_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s32_g3_p1 (.addr(word_addr[5:0]), .out(u_s32_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s33_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s33_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s33_g0_p0 (.addr(word_addr[5:0]), .out(u_s33_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s33_g0_p1 (.addr(word_addr[5:0]), .out(u_s33_g0_p1_y));
`endif
  wire u_s33_g1_p0_y, u_s33_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s33_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s33_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s33_g1_p0 (.addr(word_addr[5:0]), .out(u_s33_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s33_g1_p1 (.addr(word_addr[5:0]), .out(u_s33_g1_p1_y));
`endif
  wire u_s33_g2_p0_y, u_s33_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s33_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s33_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s33_g2_p0 (.addr(word_addr[5:0]), .out(u_s33_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s33_g2_p1 (.addr(word_addr[5:0]), .out(u_s33_g2_p1_y));
`endif
  wire u_s33_g3_p0_y, u_s33_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s33_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s33_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s33_g3_p0 (.addr(word_addr[5:0]), .out(u_s33_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s33_g3_p1 (.addr(word_addr[5:0]), .out(u_s33_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s34_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s34_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s34_g0_p0 (.addr(word_addr[5:0]), .out(u_s34_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s34_g0_p1 (.addr(word_addr[5:0]), .out(u_s34_g0_p1_y));
`endif
  wire u_s34_g1_p0_y, u_s34_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s34_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s34_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s34_g1_p0 (.addr(word_addr[5:0]), .out(u_s34_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s34_g1_p1 (.addr(word_addr[5:0]), .out(u_s34_g1_p1_y));
`endif
  wire u_s34_g2_p0_y, u_s34_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s34_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s34_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s34_g2_p0 (.addr(word_addr[5:0]), .out(u_s34_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s34_g2_p1 (.addr(word_addr[5:0]), .out(u_s34_g2_p1_y));
`endif
  wire u_s34_g3_p0_y, u_s34_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s34_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s34_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s34_g3_p0 (.addr(word_addr[5:0]), .out(u_s34_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s34_g3_p1 (.addr(word_addr[5:0]), .out(u_s34_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s35_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s35_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s35_g0_p0 (.addr(word_addr[5:0]), .out(u_s35_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s35_g0_p1 (.addr(word_addr[5:0]), .out(u_s35_g0_p1_y));
`endif
  wire u_s35_g1_p0_y, u_s35_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s35_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s35_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s35_g1_p0 (.addr(word_addr[5:0]), .out(u_s35_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s35_g1_p1 (.addr(word_addr[5:0]), .out(u_s35_g1_p1_y));
`endif
  wire u_s35_g2_p0_y, u_s35_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s35_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s35_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s35_g2_p0 (.addr(word_addr[5:0]), .out(u_s35_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s35_g2_p1 (.addr(word_addr[5:0]), .out(u_s35_g2_p1_y));
`endif
  wire u_s35_g3_p0_y, u_s35_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s35_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s35_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s35_g3_p0 (.addr(word_addr[5:0]), .out(u_s35_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s35_g3_p1 (.addr(word_addr[5:0]), .out(u_s35_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s36_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s36_g0_p0 (.addr(word_addr[5:0]), .out(u_s36_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s36_g0_p1 (.addr(word_addr[5:0]), .out(u_s36_g0_p1_y));
`endif
  wire u_s36_g1_p0_y, u_s36_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s36_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s36_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s36_g1_p0 (.addr(word_addr[5:0]), .out(u_s36_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s36_g1_p1 (.addr(word_addr[5:0]), .out(u_s36_g1_p1_y));
`endif
  wire u_s36_g2_p0_y, u_s36_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s36_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s36_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s36_g2_p0 (.addr(word_addr[5:0]), .out(u_s36_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s36_g2_p1 (.addr(word_addr[5:0]), .out(u_s36_g2_p1_y));
`endif
  wire u_s36_g3_p0_y, u_s36_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s36_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s36_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s36_g3_p0 (.addr(word_addr[5:0]), .out(u_s36_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s36_g3_p1 (.addr(word_addr[5:0]), .out(u_s36_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s37_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s37_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s37_g0_p0 (.addr(word_addr[5:0]), .out(u_s37_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s37_g0_p1 (.addr(word_addr[5:0]), .out(u_s37_g0_p1_y));
`endif
  wire u_s37_g1_p0_y, u_s37_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s37_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s37_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s37_g1_p0 (.addr(word_addr[5:0]), .out(u_s37_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s37_g1_p1 (.addr(word_addr[5:0]), .out(u_s37_g1_p1_y));
`endif
  wire u_s37_g2_p0_y, u_s37_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s37_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s37_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s37_g2_p0 (.addr(word_addr[5:0]), .out(u_s37_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s37_g2_p1 (.addr(word_addr[5:0]), .out(u_s37_g2_p1_y));
`endif
  wire u_s37_g3_p0_y, u_s37_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s37_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s37_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s37_g3_p0 (.addr(word_addr[5:0]), .out(u_s37_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s37_g3_p1 (.addr(word_addr[5:0]), .out(u_s37_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s38_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s38_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s38_g0_p0 (.addr(word_addr[5:0]), .out(u_s38_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s38_g0_p1 (.addr(word_addr[5:0]), .out(u_s38_g0_p1_y));
`endif
  wire u_s38_g1_p0_y, u_s38_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s38_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s38_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s38_g1_p0 (.addr(word_addr[5:0]), .out(u_s38_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s38_g1_p1 (.addr(word_addr[5:0]), .out(u_s38_g1_p1_y));
`endif
  wire u_s38_g2_p0_y, u_s38_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s38_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s38_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s38_g2_p0 (.addr(word_addr[5:0]), .out(u_s38_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s38_g2_p1 (.addr(word_addr[5:0]), .out(u_s38_g2_p1_y));
`endif
  wire u_s38_g3_p0_y, u_s38_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s38_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s38_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s38_g3_p0 (.addr(word_addr[5:0]), .out(u_s38_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s38_g3_p1 (.addr(word_addr[5:0]), .out(u_s38_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s39_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s39_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s39_g0_p0 (.addr(word_addr[5:0]), .out(u_s39_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s39_g0_p1 (.addr(word_addr[5:0]), .out(u_s39_g0_p1_y));
`endif
  wire u_s39_g1_p0_y, u_s39_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s39_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s39_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s39_g1_p0 (.addr(word_addr[5:0]), .out(u_s39_g1_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s39_g1_p1 (.addr(word_addr[5:0]), .out(u_s39_g1_p1_y));
`endif
  wire u_s39_g2_p0_y, u_s39_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s39_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s39_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s39_g2_p0 (.addr(word_addr[5:0]), .out(u_s39_g2_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s39_g2_p1 (.addr(word_addr[5:0]), .out(u_s39_g2_p1_y));
`endif
  wire u_s39_g3_p0_y, u_s39_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s39_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s39_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s39_g3_p0 (.addr(word_addr[5:0]), .out(u_s39_g3_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s39_g3_p1 (.addr(word_addr[5:0]), .out(u_s39_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s40_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s40_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s40_g0_p0 (.addr(word_addr[5:0]), .out(u_s40_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s40_g0_p1 (.addr(word_addr[5:0]), .out(u_s40_g0_p1_y));
`endif
  wire u_s40_g1_p0_y, u_s40_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s40_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s40_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s40_g1_p0 (.addr(word_addr[5:0]), .out(u_s40_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s40_g1_p1 (.addr(word_addr[5:0]), .out(u_s40_g1_p1_y));
`endif
  wire u_s40_g2_p0_y, u_s40_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s40_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s40_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s40_g2_p0 (.addr(word_addr[5:0]), .out(u_s40_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s40_g2_p1 (.addr(word_addr[5:0]), .out(u_s40_g2_p1_y));
`endif
  wire u_s40_g3_p0_y, u_s40_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s40_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s40_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s40_g3_p0 (.addr(word_addr[5:0]), .out(u_s40_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s40_g3_p1 (.addr(word_addr[5:0]), .out(u_s40_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s41_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s41_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s41_g0_p0 (.addr(word_addr[5:0]), .out(u_s41_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s41_g0_p1 (.addr(word_addr[5:0]), .out(u_s41_g0_p1_y));
`endif
  wire u_s41_g1_p0_y, u_s41_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s41_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s41_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s41_g1_p0 (.addr(word_addr[5:0]), .out(u_s41_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s41_g1_p1 (.addr(word_addr[5:0]), .out(u_s41_g1_p1_y));
`endif
  wire u_s41_g2_p0_y, u_s41_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s41_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s41_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s41_g2_p0 (.addr(word_addr[5:0]), .out(u_s41_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s41_g2_p1 (.addr(word_addr[5:0]), .out(u_s41_g2_p1_y));
`endif
  wire u_s41_g3_p0_y, u_s41_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s41_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s41_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s41_g3_p0 (.addr(word_addr[5:0]), .out(u_s41_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s41_g3_p1 (.addr(word_addr[5:0]), .out(u_s41_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s42_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s42_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s42_g0_p0 (.addr(word_addr[5:0]), .out(u_s42_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s42_g0_p1 (.addr(word_addr[5:0]), .out(u_s42_g0_p1_y));
`endif
  wire u_s42_g1_p0_y, u_s42_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s42_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s42_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s42_g1_p0 (.addr(word_addr[5:0]), .out(u_s42_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s42_g1_p1 (.addr(word_addr[5:0]), .out(u_s42_g1_p1_y));
`endif
  wire u_s42_g2_p0_y, u_s42_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s42_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s42_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s42_g2_p0 (.addr(word_addr[5:0]), .out(u_s42_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s42_g2_p1 (.addr(word_addr[5:0]), .out(u_s42_g2_p1_y));
`endif
  wire u_s42_g3_p0_y, u_s42_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s42_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s42_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s42_g3_p0 (.addr(word_addr[5:0]), .out(u_s42_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s42_g3_p1 (.addr(word_addr[5:0]), .out(u_s42_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s43_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s43_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s43_g0_p0 (.addr(word_addr[5:0]), .out(u_s43_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s43_g0_p1 (.addr(word_addr[5:0]), .out(u_s43_g0_p1_y));
`endif
  wire u_s43_g1_p0_y, u_s43_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s43_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s43_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s43_g1_p0 (.addr(word_addr[5:0]), .out(u_s43_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s43_g1_p1 (.addr(word_addr[5:0]), .out(u_s43_g1_p1_y));
`endif
  wire u_s43_g2_p0_y, u_s43_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s43_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s43_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s43_g2_p0 (.addr(word_addr[5:0]), .out(u_s43_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s43_g2_p1 (.addr(word_addr[5:0]), .out(u_s43_g2_p1_y));
`endif
  wire u_s43_g3_p0_y, u_s43_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s43_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s43_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s43_g3_p0 (.addr(word_addr[5:0]), .out(u_s43_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s43_g3_p1 (.addr(word_addr[5:0]), .out(u_s43_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s44_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s44_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s44_g0_p0 (.addr(word_addr[5:0]), .out(u_s44_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s44_g0_p1 (.addr(word_addr[5:0]), .out(u_s44_g0_p1_y));
`endif
  wire u_s44_g1_p0_y, u_s44_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s44_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s44_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s44_g1_p0 (.addr(word_addr[5:0]), .out(u_s44_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s44_g1_p1 (.addr(word_addr[5:0]), .out(u_s44_g1_p1_y));
`endif
  wire u_s44_g2_p0_y, u_s44_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s44_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s44_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s44_g2_p0 (.addr(word_addr[5:0]), .out(u_s44_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s44_g2_p1 (.addr(word_addr[5:0]), .out(u_s44_g2_p1_y));
`endif
  wire u_s44_g3_p0_y, u_s44_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s44_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s44_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s44_g3_p0 (.addr(word_addr[5:0]), .out(u_s44_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s44_g3_p1 (.addr(word_addr[5:0]), .out(u_s44_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s45_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s45_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s45_g0_p0 (.addr(word_addr[5:0]), .out(u_s45_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s45_g0_p1 (.addr(word_addr[5:0]), .out(u_s45_g0_p1_y));
`endif
  wire u_s45_g1_p0_y, u_s45_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s45_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s45_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s45_g1_p0 (.addr(word_addr[5:0]), .out(u_s45_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s45_g1_p1 (.addr(word_addr[5:0]), .out(u_s45_g1_p1_y));
`endif
  wire u_s45_g2_p0_y, u_s45_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s45_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s45_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s45_g2_p0 (.addr(word_addr[5:0]), .out(u_s45_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s45_g2_p1 (.addr(word_addr[5:0]), .out(u_s45_g2_p1_y));
`endif
  wire u_s45_g3_p0_y, u_s45_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s45_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s45_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s45_g3_p0 (.addr(word_addr[5:0]), .out(u_s45_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s45_g3_p1 (.addr(word_addr[5:0]), .out(u_s45_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s46_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s46_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s46_g0_p0 (.addr(word_addr[5:0]), .out(u_s46_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s46_g0_p1 (.addr(word_addr[5:0]), .out(u_s46_g0_p1_y));
`endif
  wire u_s46_g1_p0_y, u_s46_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s46_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s46_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s46_g1_p0 (.addr(word_addr[5:0]), .out(u_s46_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s46_g1_p1 (.addr(word_addr[5:0]), .out(u_s46_g1_p1_y));
`endif
  wire u_s46_g2_p0_y, u_s46_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s46_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s46_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s46_g2_p0 (.addr(word_addr[5:0]), .out(u_s46_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s46_g2_p1 (.addr(word_addr[5:0]), .out(u_s46_g2_p1_y));
`endif
  wire u_s46_g3_p0_y, u_s46_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s46_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s46_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s46_g3_p0 (.addr(word_addr[5:0]), .out(u_s46_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s46_g3_p1 (.addr(word_addr[5:0]), .out(u_s46_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s47_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s47_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s47_g0_p0 (.addr(word_addr[5:0]), .out(u_s47_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s47_g0_p1 (.addr(word_addr[5:0]), .out(u_s47_g0_p1_y));
`endif
  wire u_s47_g1_p0_y, u_s47_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s47_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s47_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s47_g1_p0 (.addr(word_addr[5:0]), .out(u_s47_g1_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s47_g1_p1 (.addr(word_addr[5:0]), .out(u_s47_g1_p1_y));
`endif
  wire u_s47_g2_p0_y, u_s47_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s47_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s47_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s47_g2_p0 (.addr(word_addr[5:0]), .out(u_s47_g2_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s47_g2_p1 (.addr(word_addr[5:0]), .out(u_s47_g2_p1_y));
`endif
  wire u_s47_g3_p0_y, u_s47_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s47_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s47_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s47_g3_p0 (.addr(word_addr[5:0]), .out(u_s47_g3_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s47_g3_p1 (.addr(word_addr[5:0]), .out(u_s47_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s48_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s48_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s48_g0_p0 (.addr(word_addr[5:0]), .out(u_s48_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s48_g0_p1 (.addr(word_addr[5:0]), .out(u_s48_g0_p1_y));
`endif
  wire u_s48_g1_p0_y, u_s48_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s48_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s48_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s48_g1_p0 (.addr(word_addr[5:0]), .out(u_s48_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s48_g1_p1 (.addr(word_addr[5:0]), .out(u_s48_g1_p1_y));
`endif
  wire u_s48_g2_p0_y, u_s48_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s48_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s48_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s48_g2_p0 (.addr(word_addr[5:0]), .out(u_s48_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s48_g2_p1 (.addr(word_addr[5:0]), .out(u_s48_g2_p1_y));
`endif
  wire u_s48_g3_p0_y, u_s48_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s48_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s48_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s48_g3_p0 (.addr(word_addr[5:0]), .out(u_s48_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s48_g3_p1 (.addr(word_addr[5:0]), .out(u_s48_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s49_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s49_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s49_g0_p0 (.addr(word_addr[5:0]), .out(u_s49_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s49_g0_p1 (.addr(word_addr[5:0]), .out(u_s49_g0_p1_y));
`endif
  wire u_s49_g1_p0_y, u_s49_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s49_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s49_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s49_g1_p0 (.addr(word_addr[5:0]), .out(u_s49_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s49_g1_p1 (.addr(word_addr[5:0]), .out(u_s49_g1_p1_y));
`endif
  wire u_s49_g2_p0_y, u_s49_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s49_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s49_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s49_g2_p0 (.addr(word_addr[5:0]), .out(u_s49_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s49_g2_p1 (.addr(word_addr[5:0]), .out(u_s49_g2_p1_y));
`endif
  wire u_s49_g3_p0_y, u_s49_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s49_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s49_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s49_g3_p0 (.addr(word_addr[5:0]), .out(u_s49_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s49_g3_p1 (.addr(word_addr[5:0]), .out(u_s49_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s50_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s50_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s50_g0_p0 (.addr(word_addr[5:0]), .out(u_s50_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s50_g0_p1 (.addr(word_addr[5:0]), .out(u_s50_g0_p1_y));
`endif
  wire u_s50_g1_p0_y, u_s50_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s50_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s50_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s50_g1_p0 (.addr(word_addr[5:0]), .out(u_s50_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s50_g1_p1 (.addr(word_addr[5:0]), .out(u_s50_g1_p1_y));
`endif
  wire u_s50_g2_p0_y, u_s50_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s50_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s50_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s50_g2_p0 (.addr(word_addr[5:0]), .out(u_s50_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s50_g2_p1 (.addr(word_addr[5:0]), .out(u_s50_g2_p1_y));
`endif
  wire u_s50_g3_p0_y, u_s50_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s50_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s50_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s50_g3_p0 (.addr(word_addr[5:0]), .out(u_s50_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s50_g3_p1 (.addr(word_addr[5:0]), .out(u_s50_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s51_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s51_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s51_g0_p0 (.addr(word_addr[5:0]), .out(u_s51_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s51_g0_p1 (.addr(word_addr[5:0]), .out(u_s51_g0_p1_y));
`endif
  wire u_s51_g1_p0_y, u_s51_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s51_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s51_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s51_g1_p0 (.addr(word_addr[5:0]), .out(u_s51_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s51_g1_p1 (.addr(word_addr[5:0]), .out(u_s51_g1_p1_y));
`endif
  wire u_s51_g2_p0_y, u_s51_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s51_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s51_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s51_g2_p0 (.addr(word_addr[5:0]), .out(u_s51_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s51_g2_p1 (.addr(word_addr[5:0]), .out(u_s51_g2_p1_y));
`endif
  wire u_s51_g3_p0_y, u_s51_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s51_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s51_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s51_g3_p0 (.addr(word_addr[5:0]), .out(u_s51_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s51_g3_p1 (.addr(word_addr[5:0]), .out(u_s51_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s52_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s52_g0_p0 (.addr(word_addr[5:0]), .out(u_s52_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s52_g0_p1 (.addr(word_addr[5:0]), .out(u_s52_g0_p1_y));
`endif
  wire u_s52_g1_p0_y, u_s52_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s52_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s52_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s52_g1_p0 (.addr(word_addr[5:0]), .out(u_s52_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s52_g1_p1 (.addr(word_addr[5:0]), .out(u_s52_g1_p1_y));
`endif
  wire u_s52_g2_p0_y, u_s52_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s52_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s52_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s52_g2_p0 (.addr(word_addr[5:0]), .out(u_s52_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s52_g2_p1 (.addr(word_addr[5:0]), .out(u_s52_g2_p1_y));
`endif
  wire u_s52_g3_p0_y, u_s52_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s52_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s52_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s52_g3_p0 (.addr(word_addr[5:0]), .out(u_s52_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s52_g3_p1 (.addr(word_addr[5:0]), .out(u_s52_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s53_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s53_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s53_g0_p0 (.addr(word_addr[5:0]), .out(u_s53_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s53_g0_p1 (.addr(word_addr[5:0]), .out(u_s53_g0_p1_y));
`endif
  wire u_s53_g1_p0_y, u_s53_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s53_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s53_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s53_g1_p0 (.addr(word_addr[5:0]), .out(u_s53_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s53_g1_p1 (.addr(word_addr[5:0]), .out(u_s53_g1_p1_y));
`endif
  wire u_s53_g2_p0_y, u_s53_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s53_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s53_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s53_g2_p0 (.addr(word_addr[5:0]), .out(u_s53_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s53_g2_p1 (.addr(word_addr[5:0]), .out(u_s53_g2_p1_y));
`endif
  wire u_s53_g3_p0_y, u_s53_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s53_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s53_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s53_g3_p0 (.addr(word_addr[5:0]), .out(u_s53_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s53_g3_p1 (.addr(word_addr[5:0]), .out(u_s53_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s54_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s54_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s54_g0_p0 (.addr(word_addr[5:0]), .out(u_s54_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s54_g0_p1 (.addr(word_addr[5:0]), .out(u_s54_g0_p1_y));
`endif
  wire u_s54_g1_p0_y, u_s54_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s54_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s54_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s54_g1_p0 (.addr(word_addr[5:0]), .out(u_s54_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s54_g1_p1 (.addr(word_addr[5:0]), .out(u_s54_g1_p1_y));
`endif
  wire u_s54_g2_p0_y, u_s54_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s54_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s54_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s54_g2_p0 (.addr(word_addr[5:0]), .out(u_s54_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s54_g2_p1 (.addr(word_addr[5:0]), .out(u_s54_g2_p1_y));
`endif
  wire u_s54_g3_p0_y, u_s54_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s54_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s54_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s54_g3_p0 (.addr(word_addr[5:0]), .out(u_s54_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s54_g3_p1 (.addr(word_addr[5:0]), .out(u_s54_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s55_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s55_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s55_g0_p0 (.addr(word_addr[5:0]), .out(u_s55_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s55_g0_p1 (.addr(word_addr[5:0]), .out(u_s55_g0_p1_y));
`endif
  wire u_s55_g1_p0_y, u_s55_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s55_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s55_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s55_g1_p0 (.addr(word_addr[5:0]), .out(u_s55_g1_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s55_g1_p1 (.addr(word_addr[5:0]), .out(u_s55_g1_p1_y));
`endif
  wire u_s55_g2_p0_y, u_s55_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s55_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s55_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s55_g2_p0 (.addr(word_addr[5:0]), .out(u_s55_g2_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s55_g2_p1 (.addr(word_addr[5:0]), .out(u_s55_g2_p1_y));
`endif
  wire u_s55_g3_p0_y, u_s55_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s55_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s55_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s55_g3_p0 (.addr(word_addr[5:0]), .out(u_s55_g3_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s55_g3_p1 (.addr(word_addr[5:0]), .out(u_s55_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s56_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s56_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s56_g0_p0 (.addr(word_addr[5:0]), .out(u_s56_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s56_g0_p1 (.addr(word_addr[5:0]), .out(u_s56_g0_p1_y));
`endif
  wire u_s56_g1_p0_y, u_s56_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s56_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s56_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s56_g1_p0 (.addr(word_addr[5:0]), .out(u_s56_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s56_g1_p1 (.addr(word_addr[5:0]), .out(u_s56_g1_p1_y));
`endif
  wire u_s56_g2_p0_y, u_s56_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s56_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s56_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s56_g2_p0 (.addr(word_addr[5:0]), .out(u_s56_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s56_g2_p1 (.addr(word_addr[5:0]), .out(u_s56_g2_p1_y));
`endif
  wire u_s56_g3_p0_y, u_s56_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8888888888888888)) u_s56_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s56_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8888888888888888)) u_s56_g3_p0 (.addr(word_addr[5:0]), .out(u_s56_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s56_g3_p1 (.addr(word_addr[5:0]), .out(u_s56_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s57_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s57_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s57_g0_p0 (.addr(word_addr[5:0]), .out(u_s57_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s57_g0_p1 (.addr(word_addr[5:0]), .out(u_s57_g0_p1_y));
`endif
  wire u_s57_g1_p0_y, u_s57_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s57_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s57_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s57_g1_p0 (.addr(word_addr[5:0]), .out(u_s57_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s57_g1_p1 (.addr(word_addr[5:0]), .out(u_s57_g1_p1_y));
`endif
  wire u_s57_g2_p0_y, u_s57_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s57_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s57_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s57_g2_p0 (.addr(word_addr[5:0]), .out(u_s57_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s57_g2_p1 (.addr(word_addr[5:0]), .out(u_s57_g2_p1_y));
`endif
  wire u_s57_g3_p0_y, u_s57_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s57_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0808080808080808)) u_s57_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf3f3f3f3f3f3f3f3)) u_s57_g3_p0 (.addr(word_addr[5:0]), .out(u_s57_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0808080808080808)) u_s57_g3_p1 (.addr(word_addr[5:0]), .out(u_s57_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s58_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s58_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s58_g0_p0 (.addr(word_addr[5:0]), .out(u_s58_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s58_g0_p1 (.addr(word_addr[5:0]), .out(u_s58_g0_p1_y));
`endif
  wire u_s58_g1_p0_y, u_s58_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s58_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s58_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s58_g1_p0 (.addr(word_addr[5:0]), .out(u_s58_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s58_g1_p1 (.addr(word_addr[5:0]), .out(u_s58_g1_p1_y));
`endif
  wire u_s58_g2_p0_y, u_s58_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s58_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s58_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s58_g2_p0 (.addr(word_addr[5:0]), .out(u_s58_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s58_g2_p1 (.addr(word_addr[5:0]), .out(u_s58_g2_p1_y));
`endif
  wire u_s58_g3_p0_y, u_s58_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1414141414141414)) u_s58_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6161616161616161)) u_s58_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1414141414141414)) u_s58_g3_p0 (.addr(word_addr[5:0]), .out(u_s58_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h6161616161616161)) u_s58_g3_p1 (.addr(word_addr[5:0]), .out(u_s58_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s59_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s59_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s59_g0_p0 (.addr(word_addr[5:0]), .out(u_s59_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s59_g0_p1 (.addr(word_addr[5:0]), .out(u_s59_g0_p1_y));
`endif
  wire u_s59_g1_p0_y, u_s59_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s59_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s59_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s59_g1_p0 (.addr(word_addr[5:0]), .out(u_s59_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s59_g1_p1 (.addr(word_addr[5:0]), .out(u_s59_g1_p1_y));
`endif
  wire u_s59_g2_p0_y, u_s59_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s59_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s59_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s59_g2_p0 (.addr(word_addr[5:0]), .out(u_s59_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s59_g2_p1 (.addr(word_addr[5:0]), .out(u_s59_g2_p1_y));
`endif
  wire u_s59_g3_p0_y, u_s59_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8080808080808080)) u_s59_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4141414141414141)) u_s59_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8080808080808080)) u_s59_g3_p0 (.addr(word_addr[5:0]), .out(u_s59_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h4141414141414141)) u_s59_g3_p1 (.addr(word_addr[5:0]), .out(u_s59_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s60_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s60_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s60_g0_p0 (.addr(word_addr[5:0]), .out(u_s60_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s60_g0_p1 (.addr(word_addr[5:0]), .out(u_s60_g0_p1_y));
`endif
  wire u_s60_g1_p0_y, u_s60_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s60_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s60_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s60_g1_p0 (.addr(word_addr[5:0]), .out(u_s60_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s60_g1_p1 (.addr(word_addr[5:0]), .out(u_s60_g1_p1_y));
`endif
  wire u_s60_g2_p0_y, u_s60_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s60_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s60_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s60_g2_p0 (.addr(word_addr[5:0]), .out(u_s60_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s60_g2_p1 (.addr(word_addr[5:0]), .out(u_s60_g2_p1_y));
`endif
  wire u_s60_g3_p0_y, u_s60_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0000000000000000)) u_s60_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2626262626262626)) u_s60_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0000000000000000)) u_s60_g3_p0 (.addr(word_addr[5:0]), .out(u_s60_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h2626262626262626)) u_s60_g3_p1 (.addr(word_addr[5:0]), .out(u_s60_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s61_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s61_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s61_g0_p0 (.addr(word_addr[5:0]), .out(u_s61_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s61_g0_p1 (.addr(word_addr[5:0]), .out(u_s61_g0_p1_y));
`endif
  wire u_s61_g1_p0_y, u_s61_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s61_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s61_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s61_g1_p0 (.addr(word_addr[5:0]), .out(u_s61_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s61_g1_p1 (.addr(word_addr[5:0]), .out(u_s61_g1_p1_y));
`endif
  wire u_s61_g2_p0_y, u_s61_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s61_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s61_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s61_g2_p0 (.addr(word_addr[5:0]), .out(u_s61_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s61_g2_p1 (.addr(word_addr[5:0]), .out(u_s61_g2_p1_y));
`endif
  wire u_s61_g3_p0_y, u_s61_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcccccccccccccccc)) u_s61_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2222222222222222)) u_s61_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcccccccccccccccc)) u_s61_g3_p0 (.addr(word_addr[5:0]), .out(u_s61_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h2222222222222222)) u_s61_g3_p1 (.addr(word_addr[5:0]), .out(u_s61_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s62_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s62_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s62_g0_p0 (.addr(word_addr[5:0]), .out(u_s62_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s62_g0_p1 (.addr(word_addr[5:0]), .out(u_s62_g0_p1_y));
`endif
  wire u_s62_g1_p0_y, u_s62_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s62_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s62_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s62_g1_p0 (.addr(word_addr[5:0]), .out(u_s62_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s62_g1_p1 (.addr(word_addr[5:0]), .out(u_s62_g1_p1_y));
`endif
  wire u_s62_g2_p0_y, u_s62_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s62_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s62_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s62_g2_p0 (.addr(word_addr[5:0]), .out(u_s62_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s62_g2_p1 (.addr(word_addr[5:0]), .out(u_s62_g2_p1_y));
`endif
  wire u_s62_g3_p0_y, u_s62_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8181818181818181)) u_s62_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5858585858585858)) u_s62_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8181818181818181)) u_s62_g3_p0 (.addr(word_addr[5:0]), .out(u_s62_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h5858585858585858)) u_s62_g3_p1 (.addr(word_addr[5:0]), .out(u_s62_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s63_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s63_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s63_g0_p0 (.addr(word_addr[5:0]), .out(u_s63_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s63_g0_p1 (.addr(word_addr[5:0]), .out(u_s63_g0_p1_y));
`endif
  wire u_s63_g1_p0_y, u_s63_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s63_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s63_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s63_g1_p0 (.addr(word_addr[5:0]), .out(u_s63_g1_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s63_g1_p1 (.addr(word_addr[5:0]), .out(u_s63_g1_p1_y));
`endif
  wire u_s63_g2_p0_y, u_s63_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s63_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s63_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s63_g2_p0 (.addr(word_addr[5:0]), .out(u_s63_g2_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s63_g2_p1 (.addr(word_addr[5:0]), .out(u_s63_g2_p1_y));
`endif
  wire u_s63_g3_p0_y, u_s63_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0202020202020202)) u_s63_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s63_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0202020202020202)) u_s63_g3_p0 (.addr(word_addr[5:0]), .out(u_s63_g3_p0_y));
  lut6_bit_plane #(.INIT(64'hb5b5b5b5b5b5b5b5)) u_s63_g3_p1 (.addr(word_addr[5:0]), .out(u_s63_g3_p1_y));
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
