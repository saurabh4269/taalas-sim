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
  (* keep *) LUT6 #(.INIT(64'hed6d2869eb244808)) u_s0_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h12805480109b14c3)) u_s0_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hed6d2869eb244808)) u_s0_g0_p0 (.addr(word_addr[5:0]), .out(u_s0_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h12805480109b14c3)) u_s0_g0_p1 (.addr(word_addr[5:0]), .out(u_s0_g0_p1_y));
`endif
  wire u_s0_g1_p0_y, u_s0_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h82b2c90680c413f1)) u_s0_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h710914e87f23ec0e)) u_s0_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h82b2c90680c413f1)) u_s0_g1_p0 (.addr(word_addr[5:0]), .out(u_s0_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h710914e87f23ec0e)) u_s0_g1_p1 (.addr(word_addr[5:0]), .out(u_s0_g1_p1_y));
`endif
  wire u_s0_g2_p0_y, u_s0_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'he0470040eb58c80f)) u_s0_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1f98fdbf14a312f0)) u_s0_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'he0470040eb58c80f)) u_s0_g2_p0 (.addr(word_addr[5:0]), .out(u_s0_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1f98fdbf14a312f0)) u_s0_g2_p1 (.addr(word_addr[5:0]), .out(u_s0_g2_p1_y));
`endif
  wire u_s0_g3_p0_y, u_s0_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'ha87967b752aad544)) u_s0_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h57869848ac552299)) u_s0_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s0_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'ha87967b752aad544)) u_s0_g3_p0 (.addr(word_addr[5:0]), .out(u_s0_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h57869848ac552299)) u_s0_g3_p1 (.addr(word_addr[5:0]), .out(u_s0_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h12045e8d118b74d7)) u_s1_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hcd7b2072e2540b20)) u_s1_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h12045e8d118b74d7)) u_s1_g0_p0 (.addr(word_addr[5:0]), .out(u_s1_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hcd7b2072e2540b20)) u_s1_g0_p1 (.addr(word_addr[5:0]), .out(u_s1_g0_p1_y));
`endif
  wire u_s1_g1_p0_y, u_s1_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'he14934e95f21cc0c)) u_s1_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0a86c11280de13f2)) u_s1_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'he14934e95f21cc0c)) u_s1_g1_p0 (.addr(word_addr[5:0]), .out(u_s1_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0a86c11280de13f2)) u_s1_g1_p1 (.addr(word_addr[5:0]), .out(u_s1_g1_p1_y));
`endif
  wire u_s1_g2_p0_y, u_s1_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1f38fd3310251270)) u_s1_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'he0470048e55aed05)) u_s1_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1f38fd3310251270)) u_s1_g2_p0 (.addr(word_addr[5:0]), .out(u_s1_g2_p0_y));
  lut6_bit_plane #(.INIT(64'he0470048e55aed05)) u_s1_g2_p1 (.addr(word_addr[5:0]), .out(u_s1_g2_p1_y));
`endif
  wire u_s1_g3_p0_y, u_s1_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5784990805552abb)) u_s1_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'ha87966d7daaa4544)) u_s1_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s1_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5784990805552abb)) u_s1_g3_p0 (.addr(word_addr[5:0]), .out(u_s1_g3_p0_y));
  lut6_bit_plane #(.INIT(64'ha87966d7daaa4544)) u_s1_g3_p1 (.addr(word_addr[5:0]), .out(u_s1_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h20562a90ef14e21a)) u_s2_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5da8946710831121)) u_s2_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h20562a90ef14e21a)) u_s2_g0_p0 (.addr(word_addr[5:0]), .out(u_s2_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h5da8946710831121)) u_s2_g0_p1 (.addr(word_addr[5:0]), .out(u_s2_g0_p1_y));
`endif
  wire u_s2_g1_p0_y, u_s2_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h88717a2361251920)) u_s2_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h718684801acae44a)) u_s2_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h88717a2361251920)) u_s2_g1_p0 (.addr(word_addr[5:0]), .out(u_s2_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h718684801acae44a)) u_s2_g1_p1 (.addr(word_addr[5:0]), .out(u_s2_g1_p1_y));
`endif
  wire u_s2_g2_p0_y, u_s2_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1eb8751306241368)) u_s2_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h004700cce1daec85)) u_s2_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1eb8751306241368)) u_s2_g2_p0 (.addr(word_addr[5:0]), .out(u_s2_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h004700cce1daec85)) u_s2_g2_p1 (.addr(word_addr[5:0]), .out(u_s2_g2_p1_y));
`endif
  wire u_s2_g3_p0_y, u_s2_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h16a6990005153a1e)) u_s2_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'ha9486696d22ac500)) u_s2_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s2_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h16a6990005153a1e)) u_s2_g3_p0 (.addr(word_addr[5:0]), .out(u_s2_g3_p0_y));
  lut6_bit_plane #(.INIT(64'ha9486696d22ac500)) u_s2_g3_p1 (.addr(word_addr[5:0]), .out(u_s2_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h6d792040c244c928)) u_s3_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1200d001209236d7)) u_s3_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6d792040c244c928)) u_s3_g0_p0 (.addr(word_addr[5:0]), .out(u_s3_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h1200d001209236d7)) u_s3_g0_p1 (.addr(word_addr[5:0]), .out(u_s3_g0_p1_y));
`endif
  wire u_s3_g1_p0_y, u_s3_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8a92291240c013a1)) u_s3_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h750904e91f20ec0c)) u_s3_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8a92291240c013a1)) u_s3_g1_p0 (.addr(word_addr[5:0]), .out(u_s3_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h750904e91f20ec0c)) u_s3_g1_p1 (.addr(word_addr[5:0]), .out(u_s3_g1_p1_y));
`endif
  wire u_s3_g2_p0_y, u_s3_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'he047a2c0851a6987)) u_s3_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1d38543712a41060)) u_s3_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'he047a2c0851a6987)) u_s3_g2_p0 (.addr(word_addr[5:0]), .out(u_s3_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1d38543712a41060)) u_s3_g2_p1 (.addr(word_addr[5:0]), .out(u_s3_g2_p1_y));
`endif
  wire u_s3_g3_p0_y, u_s3_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'ha86166f7f1281100)) u_s3_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5084990008c5288a)) u_s3_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s3_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'ha86166f7f1281100)) u_s3_g3_p0 (.addr(word_addr[5:0]), .out(u_s3_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h5084990008c5288a)) u_s3_g3_p1 (.addr(word_addr[5:0]), .out(u_s3_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h301442810c8df496)) u_s4_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hcd28886422400900)) u_s4_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h301442810c8df496)) u_s4_g0_p0 (.addr(word_addr[5:0]), .out(u_s4_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hcd28886422400900)) u_s4_g0_p1 (.addr(word_addr[5:0]), .out(u_s4_g0_p1_y));
`endif
  wire u_s4_g1_p0_y, u_s4_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h505822c051228805)) u_s4_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0aa40100088033a2)) u_s4_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h505822c051228805)) u_s4_g1_p0 (.addr(word_addr[5:0]), .out(u_s4_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0aa40100088033a2)) u_s4_g1_p1 (.addr(word_addr[5:0]), .out(u_s4_g1_p1_y));
`endif
  wire u_s4_g2_p0_y, u_s4_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h924055182aa4a78a)) u_s4_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h089ea2c6c40b0805)) u_s4_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h924055182aa4a78a)) u_s4_g2_p0 (.addr(word_addr[5:0]), .out(u_s4_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h089ea2c6c40b0805)) u_s4_g2_p1 (.addr(word_addr[5:0]), .out(u_s4_g2_p1_y));
`endif
  wire u_s4_g3_p0_y, u_s4_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h13249f6c84830850)) u_s4_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'ha0d020025b042105)) u_s4_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s4_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h13249f6c84830850)) u_s4_g3_p0 (.addr(word_addr[5:0]), .out(u_s4_g3_p0_y));
  lut6_bit_plane #(.INIT(64'ha0d020025b042105)) u_s4_g3_p1 (.addr(word_addr[5:0]), .out(u_s4_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'he4fba040ec464b22)) u_s5_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1a004cbd1099b4d5)) u_s5_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'he4fba040ec464b22)) u_s5_g0_p0 (.addr(word_addr[5:0]), .out(u_s5_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h1a004cbd1099b4d5)) u_s5_g0_p1 (.addr(word_addr[5:0]), .out(u_s5_g0_p1_y));
`endif
  wire u_s5_g1_p0_y, u_s5_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0a734a30a5941360)) u_s5_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'hd108a5c05a61cc0c)) u_s5_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0a734a30a5941360)) u_s5_g1_p0 (.addr(word_addr[5:0]), .out(u_s5_g1_p0_y));
  lut6_bit_plane #(.INIT(64'hd108a5c05a61cc0c)) u_s5_g1_p1 (.addr(word_addr[5:0]), .out(u_s5_g1_p1_y));
`endif
  wire u_s5_g2_p0_y, u_s5_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1f9855331aa41068)) u_s5_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'he067a288a11b6d17)) u_s5_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1f9855331aa41068)) u_s5_g2_p0 (.addr(word_addr[5:0]), .out(u_s5_g2_p0_y));
  lut6_bit_plane #(.INIT(64'he067a288a11b6d17)) u_s5_g2_p1 (.addr(word_addr[5:0]), .out(u_s5_g2_p1_y));
`endif
  wire u_s5_g3_p0_y, u_s5_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5294010000c728de)) u_s5_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'ha9616671e1000100)) u_s5_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s5_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5294010000c728de)) u_s5_g3_p0 (.addr(word_addr[5:0]), .out(u_s5_g3_p0_y));
  lut6_bit_plane #(.INIT(64'ha9616671e1000100)) u_s5_g3_p1 (.addr(word_addr[5:0]), .out(u_s5_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h1a804c2c1009a4d1)) u_s6_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h653b2252ec021b28)) u_s6_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1a804c2c1009a4d1)) u_s6_g0_p0 (.addr(word_addr[5:0]), .out(u_s6_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h653b2252ec021b28)) u_s6_g0_p1 (.addr(word_addr[5:0]), .out(u_s6_g0_p1_y));
`endif
  wire u_s6_g1_p0_y, u_s6_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5188b5ed73004408)) u_s6_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2e77421280d2b172)) u_s6_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5188b5ed73004408)) u_s6_g1_p0 (.addr(word_addr[5:0]), .out(u_s6_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h2e77421280d2b172)) u_s6_g1_p1 (.addr(word_addr[5:0]), .out(u_s6_g1_p1_y));
`endif
  wire u_s6_g2_p0_y, u_s6_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h80458280a51a6797)) u_s6_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h3d98453b08209868)) u_s6_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h80458280a51a6797)) u_s6_g2_p0 (.addr(word_addr[5:0]), .out(u_s6_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h3d98453b08209868)) u_s6_g2_p1 (.addr(word_addr[5:0]), .out(u_s6_g2_p1_y));
`endif
  wire u_s6_g3_p0_y, u_s6_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hac686e61e1008100)) u_s6_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1296010218c720e4)) u_s6_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s6_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hac686e61e1008100)) u_s6_g3_p0 (.addr(word_addr[5:0]), .out(u_s6_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h1296010218c720e4)) u_s6_g3_p1 (.addr(word_addr[5:0]), .out(u_s6_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hcd2ba040a0420a0d)) u_s7_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h128044391199f4c2)) u_s7_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcd2ba040a0420a0d)) u_s7_g0_p0 (.addr(word_addr[5:0]), .out(u_s7_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h128044391199f4c2)) u_s7_g0_p1 (.addr(word_addr[5:0]), .out(u_s7_g0_p1_y));
`endif
  wire u_s7_g1_p0_y, u_s7_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0ae44016800411a0)) u_s7_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h500b35201223480d)) u_s7_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0ae44016800411a0)) u_s7_g1_p0 (.addr(word_addr[5:0]), .out(u_s7_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h500b35201223480d)) u_s7_g1_p1 (.addr(word_addr[5:0]), .out(u_s7_g1_p1_y));
`endif
  wire u_s7_g2_p0_y, u_s7_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h12f0511f12241028)) u_s7_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h61052ae0e943ee57)) u_s7_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h12f0511f12241028)) u_s7_g2_p0 (.addr(word_addr[5:0]), .out(u_s7_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h61052ae0e943ee57)) u_s7_g2_p1 (.addr(word_addr[5:0]), .out(u_s7_g2_p1_y));
`endif
  wire u_s7_g3_p0_y, u_s7_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5c1c912020072898)) u_s7_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8061620fc0289126)) u_s7_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s7_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5c1c912020072898)) u_s7_g3_p0 (.addr(word_addr[5:0]), .out(u_s7_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h8061620fc0289126)) u_s7_g3_p1 (.addr(word_addr[5:0]), .out(u_s7_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hc1a5804220521b21)) u_s8_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h02004ca9538da418)) u_s8_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc1a5804220521b21)) u_s8_g0_p0 (.addr(word_addr[5:0]), .out(u_s8_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h02004ca9538da418)) u_s8_g0_p1 (.addr(word_addr[5:0]), .out(u_s8_g0_p1_y));
`endif
  wire u_s8_g1_p0_y, u_s8_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h020742007a4ab3ca)) u_s8_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5408304100310030)) u_s8_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h020742007a4ab3ca)) u_s8_g1_p0 (.addr(word_addr[5:0]), .out(u_s8_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h5408304100310030)) u_s8_g1_p1 (.addr(word_addr[5:0]), .out(u_s8_g1_p1_y));
`endif
  wire u_s8_g2_p0_y, u_s8_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1d88051118201a40)) u_s8_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0047228085110116)) u_s8_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1d88051118201a40)) u_s8_g2_p0 (.addr(word_addr[5:0]), .out(u_s8_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0047228085110116)) u_s8_g2_p1 (.addr(word_addr[5:0]), .out(u_s8_g2_p1_y));
`endif
  wire u_s8_g3_p0_y, u_s8_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h10048102042760ce)) u_s8_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h81486e29e3000301)) u_s8_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s8_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h10048102042760ce)) u_s8_g3_p0 (.addr(word_addr[5:0]), .out(u_s8_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h81486e29e3000301)) u_s8_g3_p1 (.addr(word_addr[5:0]), .out(u_s8_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h4188a04208424a03)) u_s9_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h18010494008d900c)) u_s9_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4188a04208424a03)) u_s9_g0_p0 (.addr(word_addr[5:0]), .out(u_s9_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h18010494008d900c)) u_s9_g0_p1 (.addr(word_addr[5:0]), .out(u_s9_g0_p1_y));
`endif
  wire u_s9_g1_p0_y, u_s9_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h28044040a5103192)) u_s9_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h509835205209cc0c)) u_s9_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h28044040a5103192)) u_s9_g1_p0 (.addr(word_addr[5:0]), .out(u_s9_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h509835205209cc0c)) u_s9_g1_p1 (.addr(word_addr[5:0]), .out(u_s9_g1_p1_y));
`endif
  wire u_s9_g2_p0_y, u_s9_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h10e0454f1284c928)) u_s9_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h641a1880a90022d7)) u_s9_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h10e0454f1284c928)) u_s9_g2_p0 (.addr(word_addr[5:0]), .out(u_s9_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h641a1880a90022d7)) u_s9_g2_p1 (.addr(word_addr[5:0]), .out(u_s9_g2_p1_y));
`endif
  wire u_s9_g3_p0_y, u_s9_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h250034100ac10002)) u_s9_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0229026bb528b1a4)) u_s9_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s9_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h250034100ac10002)) u_s9_g3_p0 (.addr(word_addr[5:0]), .out(u_s9_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0229026bb528b1a4)) u_s9_g3_p1 (.addr(word_addr[5:0]), .out(u_s9_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h2504444146901000)) u_s10_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hca18aba0000b24d3)) u_s10_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2504444146901000)) u_s10_g0_p0 (.addr(word_addr[5:0]), .out(u_s10_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hca18aba0000b24d3)) u_s10_g0_p1 (.addr(word_addr[5:0]), .out(u_s10_g0_p1_y));
`endif
  wire u_s10_g1_p0_y, u_s10_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h151383a018c3cc5e)) u_s10_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8a8c184201001080)) u_s10_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h151383a018c3cc5e)) u_s10_g1_p0 (.addr(word_addr[5:0]), .out(u_s10_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h8a8c184201001080)) u_s10_g1_p1 (.addr(word_addr[5:0]), .out(u_s10_g1_p1_y));
`endif
  wire u_s10_g2_p0_y, u_s10_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00459620054826d2)) u_s10_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h350a410b42a41828)) u_s10_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00459620054826d2)) u_s10_g2_p0 (.addr(word_addr[5:0]), .out(u_s10_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h350a410b42a41828)) u_s10_g2_p1 (.addr(word_addr[5:0]), .out(u_s10_g2_p1_y));
`endif
  wire u_s10_g3_p0_y, u_s10_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h9bc186f981000020)) u_s10_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0016490200066c10)) u_s10_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s10_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h9bc186f981000020)) u_s10_g3_p0 (.addr(word_addr[5:0]), .out(u_s10_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0016490200066c10)) u_s10_g3_p1 (.addr(word_addr[5:0]), .out(u_s10_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h4a119bb402032013)) u_s11_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h04a44042a8d0c040)) u_s11_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4a119bb402032013)) u_s11_g0_p0 (.addr(word_addr[5:0]), .out(u_s11_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h04a44042a8d0c040)) u_s11_g0_p1 (.addr(word_addr[5:0]), .out(u_s11_g0_p1_y));
`endif
  wire u_s11_g1_p0_y, u_s11_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h26445c6025141090)) u_s11_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h519280061ac3ec47)) u_s11_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h26445c6025141090)) u_s11_g1_p0 (.addr(word_addr[5:0]), .out(u_s11_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h519280061ac3ec47)) u_s11_g1_p1 (.addr(word_addr[5:0]), .out(u_s11_g1_p1_y));
`endif
  wire u_s11_g2_p0_y, u_s11_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00410a8005102797)) u_s11_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0588440708201060)) u_s11_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00410a8005102797)) u_s11_g2_p0 (.addr(word_addr[5:0]), .out(u_s11_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0588440708201060)) u_s11_g2_p1 (.addr(word_addr[5:0]), .out(u_s11_g2_p1_y));
`endif
  wire u_s11_g3_p0_y, u_s11_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h80206251a1201180)) u_s11_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h001001060086684e)) u_s11_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s11_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h80206251a1201180)) u_s11_g3_p0 (.addr(word_addr[5:0]), .out(u_s11_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h001001060086684e)) u_s11_g3_p1 (.addr(word_addr[5:0]), .out(u_s11_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h848040414c004380)) u_s12_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h78018bbc90192816)) u_s12_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h848040414c004380)) u_s12_g0_p0 (.addr(word_addr[5:0]), .out(u_s12_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h78018bbc90192816)) u_s12_g0_p1 (.addr(word_addr[5:0]), .out(u_s12_g0_p1_y));
`endif
  wire u_s12_g1_p0_y, u_s12_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0d03830427934d7a)) u_s12_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h009814a058288081)) u_s12_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0d03830427934d7a)) u_s12_g1_p0 (.addr(word_addr[5:0]), .out(u_s12_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h009814a058288081)) u_s12_g1_p1 (.addr(word_addr[5:0]), .out(u_s12_g1_p1_y));
`endif
  wire u_s12_g2_p0_y, u_s12_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0298500202285040)) u_s12_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h404580a88d122406)) u_s12_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0298500202285040)) u_s12_g2_p0 (.addr(word_addr[5:0]), .out(u_s12_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h404580a88d122406)) u_s12_g2_p1 (.addr(word_addr[5:0]), .out(u_s12_g2_p1_y));
`endif
  wire u_s12_g3_p0_y, u_s12_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h7010110004942c00)) u_s12_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8140668182000201)) u_s12_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s12_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h7010110004942c00)) u_s12_g3_p0 (.addr(word_addr[5:0]), .out(u_s12_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h8140668182000201)) u_s12_g3_p1 (.addr(word_addr[5:0]), .out(u_s12_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h2821043202998040)) u_s13_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8286c84040464001)) u_s13_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2821043202998040)) u_s13_g0_p0 (.addr(word_addr[5:0]), .out(u_s13_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h8286c84040464001)) u_s13_g0_p1 (.addr(word_addr[5:0]), .out(u_s13_g0_p1_y));
`endif
  wire u_s13_g1_p0_y, u_s13_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h503b13a05a08880d)) u_s13_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2c044040211021b0)) u_s13_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h503b13a05a08880d)) u_s13_g1_p0 (.addr(word_addr[5:0]), .out(u_s13_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h2c044040211021b0)) u_s13_g1_p1 (.addr(word_addr[5:0]), .out(u_s13_g1_p1_y));
`endif
  wire u_s13_g2_p0_y, u_s13_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0928800e00240948)) u_s13_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h004440810519e283)) u_s13_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0928800e00240948)) u_s13_g2_p0 (.addr(word_addr[5:0]), .out(u_s13_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h004440810519e283)) u_s13_g2_p1 (.addr(word_addr[5:0]), .out(u_s13_g2_p1_y));
`endif
  wire u_s13_g3_p0_y, u_s13_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h141008000a442040)) u_s13_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'ha900a24121010034)) u_s13_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s13_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h141008000a442040)) u_s13_g3_p0 (.addr(word_addr[5:0]), .out(u_s13_g3_p0_y));
  lut6_bit_plane #(.INIT(64'ha900a24121010034)) u_s13_g3_p1 (.addr(word_addr[5:0]), .out(u_s13_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h2000441180998004)) u_s14_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc0c0a90000220081)) u_s14_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2000441180998004)) u_s14_g0_p0 (.addr(word_addr[5:0]), .out(u_s14_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hc0c0a90000220081)) u_s14_g0_p1 (.addr(word_addr[5:0]), .out(u_s14_g0_p1_y));
`endif
  wire u_s14_g1_p0_y, u_s14_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5019312110e1c804)) u_s14_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2e04c0502d1031a2)) u_s14_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5019312110e1c804)) u_s14_g1_p0 (.addr(word_addr[5:0]), .out(u_s14_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h2e04c0502d1031a2)) u_s14_g1_p1 (.addr(word_addr[5:0]), .out(u_s14_g1_p1_y));
`endif
  wire u_s14_g2_p0_y, u_s14_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h10a0410e10241828)) u_s14_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4004aaa085132316)) u_s14_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h10a0410e10241828)) u_s14_g2_p0 (.addr(word_addr[5:0]), .out(u_s14_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h4004aaa085132316)) u_s14_g2_p1 (.addr(word_addr[5:0]), .out(u_s14_g2_p1_y));
`endif
  wire u_s14_g3_p0_y, u_s14_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4012900008962448)) u_s14_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'ha2250201b1208320)) u_s14_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s14_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4012900008962448)) u_s14_g3_p0 (.addr(word_addr[5:0]), .out(u_s14_g3_p0_y));
  lut6_bit_plane #(.INIT(64'ha2250201b1208320)) u_s14_g3_p1 (.addr(word_addr[5:0]), .out(u_s14_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0348915060901320)) u_s15_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h20144a80094eec48)) u_s15_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0348915060901320)) u_s15_g0_p0 (.addr(word_addr[5:0]), .out(u_s15_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h20144a80094eec48)) u_s15_g0_p1 (.addr(word_addr[5:0]), .out(u_s15_g0_p1_y));
`endif
  wire u_s15_g1_p0_y, u_s15_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h360706e00a8ee84a)) u_s15_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h09a0210700010525)) u_s15_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h360706e00a8ee84a)) u_s15_g1_p0 (.addr(word_addr[5:0]), .out(u_s15_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h09a0210700010525)) u_s15_g1_p1 (.addr(word_addr[5:0]), .out(u_s15_g1_p1_y));
`endif
  wire u_s15_g2_p0_y, u_s15_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0988551210641840)) u_s15_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h40448280a4112596)) u_s15_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0988551210641840)) u_s15_g2_p0 (.addr(word_addr[5:0]), .out(u_s15_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h40448280a4112596)) u_s15_g2_p1 (.addr(word_addr[5:0]), .out(u_s15_g2_p1_y));
`endif
  wire u_s15_g3_p0_y, u_s15_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0006110200856044)) u_s15_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h892866a990000623)) u_s15_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s15_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0006110200856044)) u_s15_g3_p0 (.addr(word_addr[5:0]), .out(u_s15_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h892866a990000623)) u_s15_g3_p1 (.addr(word_addr[5:0]), .out(u_s15_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h12845b8c158be4d3)) u_s16_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hed7ba073ea640b2c)) u_s16_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h12845b8c158be4d3)) u_s16_g0_p0 (.addr(word_addr[5:0]), .out(u_s16_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hed7ba073ea640b2c)) u_s16_g0_p1 (.addr(word_addr[5:0]), .out(u_s16_g0_p1_y));
`endif
  wire u_s16_g1_p0_y, u_s16_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'he14934e97528e80c)) u_s16_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1ab6c3128ac717f3)) u_s16_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'he14934e97528e80c)) u_s16_g1_p0 (.addr(word_addr[5:0]), .out(u_s16_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h1ab6c3128ac717f3)) u_s16_g1_p1 (.addr(word_addr[5:0]), .out(u_s16_g1_p1_y));
`endif
  wire u_s16_g2_p0_y, u_s16_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcd3ba064a4030104)) u_s16_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h32c449080becf2aa)) u_s16_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcd3ba064a4030104)) u_s16_g2_p0 (.addr(word_addr[5:0]), .out(u_s16_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h32c449080becf2aa)) u_s16_g2_p1 (.addr(word_addr[5:0]), .out(u_s16_g2_p1_y));
`endif
  wire u_s16_g3_p0_y, u_s16_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0fa442038b04a717)) u_s16_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'ha00a08c070f20880)) u_s16_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s16_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0fa442038b04a717)) u_s16_g3_p0 (.addr(word_addr[5:0]), .out(u_s16_g3_p0_y));
  lut6_bit_plane #(.INIT(64'ha00a08c070f20880)) u_s16_g3_p1 (.addr(word_addr[5:0]), .out(u_s16_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h12844491109b14d3)) u_s17_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'he97bb948cb644928)) u_s17_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h12844491109b14d3)) u_s17_g0_p0 (.addr(word_addr[5:0]), .out(u_s17_g0_p0_y));
  lut6_bit_plane #(.INIT(64'he97bb948cb644928)) u_s17_g0_p1 (.addr(word_addr[5:0]), .out(u_s17_g0_p1_y));
`endif
  wire u_s17_g1_p0_y, u_s17_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h710924e85623ec0e)) u_s17_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0eb6ca12809413e1)) u_s17_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h710924e85623ec0e)) u_s17_g1_p0 (.addr(word_addr[5:0]), .out(u_s17_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0eb6ca12809413e1)) u_s17_g1_p1 (.addr(word_addr[5:0]), .out(u_s17_g1_p1_y));
`endif
  wire u_s17_g2_p0_y, u_s17_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h02c46a084aa4e6ca)) u_s17_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0d2b904484030924)) u_s17_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h02c46a084aa4e6ca)) u_s17_g2_p0 (.addr(word_addr[5:0]), .out(u_s17_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0d2b904484030924)) u_s17_g2_p1 (.addr(word_addr[5:0]), .out(u_s17_g2_p1_y));
`endif
  wire u_s17_g3_p0_y, u_s17_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h000a09c870aa1880)) u_s17_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1d0080238801e205)) u_s17_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s17_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h000a09c870aa1880)) u_s17_g3_p0 (.addr(word_addr[5:0]), .out(u_s17_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h1d0080238801e205)) u_s17_g3_p1 (.addr(word_addr[5:0]), .out(u_s17_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h12005c8d118ba4f7)) u_s18_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'he57f2040e2540b00)) u_s18_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h12005c8d118ba4f7)) u_s18_g0_p0 (.addr(word_addr[5:0]), .out(u_s18_g0_p0_y));
  lut6_bit_plane #(.INIT(64'he57f2040e2540b00)) u_s18_g0_p1 (.addr(word_addr[5:0]), .out(u_s18_g0_p1_y));
`endif
  wire u_s18_g1_p0_y, u_s18_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hf15904e15921e80c)) u_s18_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0a86c81220d617f3)) u_s18_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf15904e15921e80c)) u_s18_g1_p0 (.addr(word_addr[5:0]), .out(u_s18_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0a86c81220d617f3)) u_s18_g1_p1 (.addr(word_addr[5:0]), .out(u_s18_g1_p1_y));
`endif
  wire u_s18_g2_p0_y, u_s18_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h16404e291aac94ea)) u_s18_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h41b100c4c5134115)) u_s18_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h16404e291aac94ea)) u_s18_g2_p0 (.addr(word_addr[5:0]), .out(u_s18_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h41b100c4c5134115)) u_s18_g2_p1 (.addr(word_addr[5:0]), .out(u_s18_g2_p1_y));
`endif
  wire u_s18_g3_p0_y, u_s18_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h530899e001ce28f8)) u_s18_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'hac6362032c011105)) u_s18_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s18_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h530899e001ce28f8)) u_s18_g3_p0 (.addr(word_addr[5:0]), .out(u_s18_g3_p0_y));
  lut6_bit_plane #(.INIT(64'hac6362032c011105)) u_s18_g3_p1 (.addr(word_addr[5:0]), .out(u_s18_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h1000469d1189b4d5)) u_s19_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'he57ba04066440b00)) u_s19_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1000469d1189b4d5)) u_s19_g0_p0 (.addr(word_addr[5:0]), .out(u_s19_g0_p0_y));
  lut6_bit_plane #(.INIT(64'he57ba04066440b00)) u_s19_g0_p1 (.addr(word_addr[5:0]), .out(u_s19_g0_p1_y));
`endif
  wire u_s19_g1_p0_y, u_s19_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h511824e05a61cc0d)) u_s19_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0e665212a09413f2)) u_s19_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h511824e05a61cc0d)) u_s19_g1_p0 (.addr(word_addr[5:0]), .out(u_s19_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0e665212a09413f2)) u_s19_g1_p1 (.addr(word_addr[5:0]), .out(u_s19_g1_p1_y));
`endif
  wire u_s19_g2_p0_y, u_s19_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc00f00c0e15a4c15)) u_s19_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1e507533128492ea)) u_s19_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc00f00c0e15a4c15)) u_s19_g2_p0 (.addr(word_addr[5:0]), .out(u_s19_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1e507533128492ea)) u_s19_g2_p1 (.addr(word_addr[5:0]), .out(u_s19_g2_p1_y));
`endif
  wire u_s19_g3_p0_y, u_s19_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'ha0716616ca20d585)) u_s19_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h528498280597281a)) u_s19_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s19_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'ha0716616ca20d585)) u_s19_g3_p0 (.addr(word_addr[5:0]), .out(u_s19_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h528498280597281a)) u_s19_g3_p1 (.addr(word_addr[5:0]), .out(u_s19_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h120456af108bb4d3)) u_s20_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'he97ba940e2644b08)) u_s20_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h120456af108bb4d3)) u_s20_g0_p0 (.addr(word_addr[5:0]), .out(u_s20_g0_p0_y));
  lut6_bit_plane #(.INIT(64'he97ba940e2644b08)) u_s20_g0_p1 (.addr(word_addr[5:0]), .out(u_s20_g0_p1_y));
`endif
  wire u_s20_g1_p0_y, u_s20_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h710924e85e23ec0d)) u_s20_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8a765b12a09413e2)) u_s20_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h710924e85e23ec0d)) u_s20_g1_p0 (.addr(word_addr[5:0]), .out(u_s20_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h8a765b12a09413e2)) u_s20_g1_p1 (.addr(word_addr[5:0]), .out(u_s20_g1_p1_y));
`endif
  wire u_s20_g2_p0_y, u_s20_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'he04700cce15a6d05)) u_s20_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1e98553302a11260)) u_s20_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'he04700cce15a6d05)) u_s20_g2_p0 (.addr(word_addr[5:0]), .out(u_s20_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1e98553302a11260)) u_s20_g2_p1 (.addr(word_addr[5:0]), .out(u_s20_g2_p1_y));
`endif
  wire u_s20_g3_p0_y, u_s20_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'ha84066b6c2204100)) u_s20_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h16a4990805d528bc)) u_s20_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s20_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'ha84066b6c2204100)) u_s20_g3_p0 (.addr(word_addr[5:0]), .out(u_s20_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h16a4990805d528bc)) u_s20_g3_p1 (.addr(word_addr[5:0]), .out(u_s20_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h20404011008d9082)) u_s21_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc92e800ca0420b45)) u_s21_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h20404011008d9082)) u_s21_g0_p0 (.addr(word_addr[5:0]), .out(u_s21_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hc92e800ca0420b45)) u_s21_g0_p1 (.addr(word_addr[5:0]), .out(u_s21_g0_p1_y));
`endif
  wire u_s21_g1_p0_y, u_s21_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h551a24e010238a4c)) u_s21_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0aa4c008885c31a1)) u_s21_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h551a24e010238a4c)) u_s21_g1_p0 (.addr(word_addr[5:0]), .out(u_s21_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0aa4c008885c31a1)) u_s21_g1_p1 (.addr(word_addr[5:0]), .out(u_s21_g1_p1_y));
`endif
  wire u_s21_g2_p0_y, u_s21_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0a69100c02e481a8)) u_s21_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h40940081a51b1245)) u_s21_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0a69100c02e481a8)) u_s21_g2_p0 (.addr(word_addr[5:0]), .out(u_s21_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h40940081a51b1245)) u_s21_g2_p1 (.addr(word_addr[5:0]), .out(u_s21_g2_p1_y));
`endif
  wire u_s21_g3_p0_y, u_s21_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h860ca5e0820f0480)) u_s21_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h207342020d10890e)) u_s21_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s21_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h860ca5e0820f0480)) u_s21_g3_p0 (.addr(word_addr[5:0]), .out(u_s21_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h207342020d10890e)) u_s21_g3_p1 (.addr(word_addr[5:0]), .out(u_s21_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h85a0404b6b744328)) u_s22_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4a10bbb0140b3493)) u_s22_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h85a0404b6b744328)) u_s22_g0_p0 (.addr(word_addr[5:0]), .out(u_s22_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h4a10bbb0140b3493)) u_s22_g0_p1 (.addr(word_addr[5:0]), .out(u_s22_g0_p1_y));
`endif
  wire u_s22_g1_p0_y, u_s22_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h413283064ac34e42)) u_s22_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h22c83ce821343021)) u_s22_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h413283064ac34e42)) u_s22_g1_p0 (.addr(word_addr[5:0]), .out(u_s22_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h22c83ce821343021)) u_s22_g1_p1 (.addr(word_addr[5:0]), .out(u_s22_g1_p1_y));
`endif
  wire u_s22_g2_p0_y, u_s22_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0c0d2048a0428840)) u_s22_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h52f0109000913332)) u_s22_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0c0d2048a0428840)) u_s22_g2_p0 (.addr(word_addr[5:0]), .out(u_s22_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h52f0109000913332)) u_s22_g2_p1 (.addr(word_addr[5:0]), .out(u_s22_g2_p1_y));
`endif
  wire u_s22_g3_p0_y, u_s22_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h003200168800b363)) u_s22_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5a05106025170088)) u_s22_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s22_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h003200168800b363)) u_s22_g3_p0 (.addr(word_addr[5:0]), .out(u_s22_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h5a05106025170088)) u_s22_g3_p1 (.addr(word_addr[5:0]), .out(u_s22_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'he0de0810f2247100)) u_s23_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0b00140e004b8458)) u_s23_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'he0de0810f2247100)) u_s23_g0_p0 (.addr(word_addr[5:0]), .out(u_s23_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0b00140e004b8458)) u_s23_g0_p1 (.addr(word_addr[5:0]), .out(u_s23_g0_p1_y));
`endif
  wire u_s23_g1_p0_y, u_s23_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0a26520c259e1130)) u_s23_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'hd10905c05a61e00d)) u_s23_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0a26520c259e1130)) u_s23_g1_p0 (.addr(word_addr[5:0]), .out(u_s23_g1_p0_y));
  lut6_bit_plane #(.INIT(64'hd10905c05a61e00d)) u_s23_g1_p1 (.addr(word_addr[5:0]), .out(u_s23_g1_p1_y));
`endif
  wire u_s23_g2_p0_y, u_s23_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h80650288251a2515)) u_s23_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1c98550202201860)) u_s23_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h80650288251a2515)) u_s23_g2_p0 (.addr(word_addr[5:0]), .out(u_s23_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1c98550202201860)) u_s23_g2_p1 (.addr(word_addr[5:0]), .out(u_s23_g2_p1_y));
`endif
  wire u_s23_g3_p0_y, u_s23_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8148343091008101)) u_s23_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h14040102084728d8)) u_s23_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s23_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8148343091008101)) u_s23_g3_p0 (.addr(word_addr[5:0]), .out(u_s23_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h14040102084728d8)) u_s23_g3_p1 (.addr(word_addr[5:0]), .out(u_s23_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hc46020e0c0020005)) u_s24_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0290440001898252)) u_s24_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc46020e0c0020005)) u_s24_g0_p0 (.addr(word_addr[5:0]), .out(u_s24_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0290440001898252)) u_s24_g0_p1 (.addr(word_addr[5:0]), .out(u_s24_g0_p1_y));
`endif
  wire u_s24_g1_p0_y, u_s24_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0a04e81624001133)) u_s24_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h507915e05a23c80c)) u_s24_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0a04e81624001133)) u_s24_g1_p0 (.addr(word_addr[5:0]), .out(u_s24_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h507915e05a23c80c)) u_s24_g1_p1 (.addr(word_addr[5:0]), .out(u_s24_g1_p1_y));
`endif
  wire u_s24_g2_p0_y, u_s24_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1d8c045340801260)) u_s24_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h02438280053fa097)) u_s24_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1d8c045340801260)) u_s24_g2_p0 (.addr(word_addr[5:0]), .out(u_s24_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h02438280053fa097)) u_s24_g2_p1 (.addr(word_addr[5:0]), .out(u_s24_g2_p1_y));
`endif
  wire u_s24_g3_p0_y, u_s24_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h100640000ac62876)) u_s24_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8c68b46951280200)) u_s24_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s24_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h100640000ac62876)) u_s24_g3_p0 (.addr(word_addr[5:0]), .out(u_s24_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h8c68b46951280200)) u_s24_g3_p1 (.addr(word_addr[5:0]), .out(u_s24_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hc0a6284028504a81)) u_s25_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0a0151955089b03a)) u_s25_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc0a6284028504a81)) u_s25_g0_p0 (.addr(word_addr[5:0]), .out(u_s25_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0a0151955089b03a)) u_s25_g0_p1 (.addr(word_addr[5:0]), .out(u_s25_g0_p1_y));
`endif
  wire u_s25_g1_p0_y, u_s25_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0804800e214011a2)) u_s25_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h503834a04001821d)) u_s25_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0804800e214011a2)) u_s25_g1_p0 (.addr(word_addr[5:0]), .out(u_s25_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h503834a04001821d)) u_s25_g1_p1 (.addr(word_addr[5:0]), .out(u_s25_g1_p1_y));
`endif
  wire u_s25_g2_p0_y, u_s25_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h80458084051a8416)) u_s25_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1b88111200201260)) u_s25_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h80458084051a8416)) u_s25_g2_p0 (.addr(word_addr[5:0]), .out(u_s25_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1b88111200201260)) u_s25_g2_p1 (.addr(word_addr[5:0]), .out(u_s25_g2_p1_y));
`endif
  wire u_s25_g3_p0_y, u_s25_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8d08a6c982000013)) u_s25_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5014010008466884)) u_s25_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s25_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8d08a6c982000013)) u_s25_g3_p0 (.addr(word_addr[5:0]), .out(u_s25_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h5014010008466884)) u_s25_g3_p1 (.addr(word_addr[5:0]), .out(u_s25_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h2a105411578db030)) u_s26_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8524284828420c41)) u_s26_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2a105411578db030)) u_s26_g0_p0 (.addr(word_addr[5:0]), .out(u_s26_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h8524284828420c41)) u_s26_g0_p1 (.addr(word_addr[5:0]), .out(u_s26_g0_p1_y));
`endif
  wire u_s26_g1_p0_y, u_s26_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hd47130a00003c804)) u_s26_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h01004018aa403082)) u_s26_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hd47130a00003c804)) u_s26_g1_p0 (.addr(word_addr[5:0]), .out(u_s26_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h01004018aa403082)) u_s26_g1_p1 (.addr(word_addr[5:0]), .out(u_s26_g1_p1_y));
`endif
  wire u_s26_g2_p0_y, u_s26_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h10c20a00239a6485)) u_s26_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4d09e43208409860)) u_s26_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h10c20a00239a6485)) u_s26_g2_p0 (.addr(word_addr[5:0]), .out(u_s26_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h4d09e43208409860)) u_s26_g2_p1 (.addr(word_addr[5:0]), .out(u_s26_g2_p1_y));
`endif
  wire u_s26_g3_p0_y, u_s26_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6800b6e9671a4c00)) u_s26_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h12b4010288212086)) u_s26_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s26_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6800b6e9671a4c00)) u_s26_g3_p0 (.addr(word_addr[5:0]), .out(u_s26_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h12b4010288212086)) u_s26_g3_p1 (.addr(word_addr[5:0]), .out(u_s26_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h18011bb880192412)) u_s27_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h84e6c0426c444900)) u_s27_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h18011bb880192412)) u_s27_g0_p0 (.addr(word_addr[5:0]), .out(u_s27_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h84e6c0426c444900)) u_s27_g0_p1 (.addr(word_addr[5:0]), .out(u_s27_g0_p1_y));
`endif
  wire u_s27_g1_p0_y, u_s27_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hd0c83ca010280005)) u_s27_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0d00c01405c14d72)) u_s27_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hd0c83ca010280005)) u_s27_g1_p0 (.addr(word_addr[5:0]), .out(u_s27_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0d00c01405c14d72)) u_s27_g1_p1 (.addr(word_addr[5:0]), .out(u_s27_g1_p1_y));
`endif
  wire u_s27_g2_p0_y, u_s27_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc0558200a5136793)) u_s27_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1d08610710840020)) u_s27_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc0558200a5136793)) u_s27_g2_p0 (.addr(word_addr[5:0]), .out(u_s27_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1d08610710840020)) u_s27_g2_p1 (.addr(word_addr[5:0]), .out(u_s27_g2_p1_y));
`endif
  wire u_s27_g3_p0_y, u_s27_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'ha80806b9c5100210)) u_s27_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h44020102086420c0)) u_s27_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s27_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'ha80806b9c5100210)) u_s27_g3_p0 (.addr(word_addr[5:0]), .out(u_s27_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h44020102086420c0)) u_s27_g3_p1 (.addr(word_addr[5:0]), .out(u_s27_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h08846fac126cec4a)) u_s28_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h474b9053ac901324)) u_s28_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h08846fac126cec4a)) u_s28_g0_p0 (.addr(word_addr[5:0]), .out(u_s28_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h474b9053ac901324)) u_s28_g0_p1 (.addr(word_addr[5:0]), .out(u_s28_g0_p1_y));
`endif
  wire u_s28_g1_p0_y, u_s28_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h30809949606011a0)) u_s28_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0f5346b00e82c458)) u_s28_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h30809949606011a0)) u_s28_g1_p0 (.addr(word_addr[5:0]), .out(u_s28_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0f5346b00e82c458)) u_s28_g1_p1 (.addr(word_addr[5:0]), .out(u_s28_g1_p1_y));
`endif
  wire u_s28_g2_p0_y, u_s28_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0045a24005120416)) u_s28_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1598041510a01040)) u_s28_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0045a24005120416)) u_s28_g2_p0 (.addr(word_addr[5:0]), .out(u_s28_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1598041510a01040)) u_s28_g2_p1 (.addr(word_addr[5:0]), .out(u_s28_g2_p1_y));
`endif
  wire u_s28_g3_p0_y, u_s28_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'ha060364981000200)) u_s28_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5004010200c76cc0)) u_s28_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s28_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'ha060364981000200)) u_s28_g3_p0 (.addr(word_addr[5:0]), .out(u_s28_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h5004010200c76cc0)) u_s28_g3_p1 (.addr(word_addr[5:0]), .out(u_s28_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h4d20a20200030961)) u_s29_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h12004009d294e00c)) u_s29_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4d20a20200030961)) u_s29_g0_p0 (.addr(word_addr[5:0]), .out(u_s29_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h12004009d294e00c)) u_s29_g0_p1 (.addr(word_addr[5:0]), .out(u_s29_g0_p1_y));
`endif
  wire u_s29_g1_p0_y, u_s29_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8284489a1a401182)) u_s29_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h7838b02001834c24)) u_s29_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8284489a1a401182)) u_s29_g1_p0 (.addr(word_addr[5:0]), .out(u_s29_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h7838b02001834c24)) u_s29_g1_p1 (.addr(word_addr[5:0]), .out(u_s29_g1_p1_y));
`endif
  wire u_s29_g2_p0_y, u_s29_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00e044825c444018)) u_s29_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4c18aa20a0100404)) u_s29_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00e044825c444018)) u_s29_g2_p0 (.addr(word_addr[5:0]), .out(u_s29_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h4c18aa20a0100404)) u_s29_g2_p1 (.addr(word_addr[5:0]), .out(u_s29_g2_p1_y));
`endif
  wire u_s29_g3_p0_y, u_s29_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0502105009100004)) u_s29_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h02a4482932a4bba2)) u_s29_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s29_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0502105009100004)) u_s29_g3_p0 (.addr(word_addr[5:0]), .out(u_s29_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h02a4482932a4bba2)) u_s29_g3_p1 (.addr(word_addr[5:0]), .out(u_s29_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h382114b81009a012)) u_s30_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc482c84060604381)) u_s30_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h382114b81009a012)) u_s30_g0_p0 (.addr(word_addr[5:0]), .out(u_s30_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hc482c84060604381)) u_s30_g0_p1 (.addr(word_addr[5:0]), .out(u_s30_g0_p1_y));
`endif
  wire u_s30_g1_p0_y, u_s30_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h52b8302848658005)) u_s30_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2c04c05423907df2)) u_s30_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h52b8302848658005)) u_s30_g1_p0 (.addr(word_addr[5:0]), .out(u_s30_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h2c04c05423907df2)) u_s30_g1_p1 (.addr(word_addr[5:0]), .out(u_s30_g1_p1_y));
`endif
  wire u_s30_g2_p0_y, u_s30_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0d0a653b18e01800)) u_s30_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc0d592000612449f)) u_s30_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0d0a653b18e01800)) u_s30_g2_p0 (.addr(word_addr[5:0]), .out(u_s30_g2_p0_y));
  lut6_bit_plane #(.INIT(64'hc0d592000612449f)) u_s30_g2_p1 (.addr(word_addr[5:0]), .out(u_s30_g2_p1_y));
`endif
  wire u_s30_g3_p0_y, u_s30_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1210810608e760c0)) u_s30_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'ha9681670a1081600)) u_s30_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s30_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1210810608e760c0)) u_s30_g3_p0 (.addr(word_addr[5:0]), .out(u_s30_g3_p0_y));
  lut6_bit_plane #(.INIT(64'ha9681670a1081600)) u_s30_g3_p1 (.addr(word_addr[5:0]), .out(u_s30_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h12004009139ce48a)) u_s31_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4570a24024020a01)) u_s31_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h12004009139ce48a)) u_s31_g0_p0 (.addr(word_addr[5:0]), .out(u_s31_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h4570a24024020a01)) u_s31_g0_p1 (.addr(word_addr[5:0]), .out(u_s31_g0_p1_y));
`endif
  wire u_s31_g1_p0_y, u_s31_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h505ab1240223cc04)) u_s31_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0a0540188c101122)) u_s31_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h505ab1240223cc04)) u_s31_g1_p0 (.addr(word_addr[5:0]), .out(u_s31_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0a0540188c101122)) u_s31_g1_p1 (.addr(word_addr[5:0]), .out(u_s31_g1_p1_y));
`endif
  wire u_s31_g2_p0_y, u_s31_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h80608204251e4591)) u_s31_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4d14485348c01a40)) u_s31_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h80608204251e4591)) u_s31_g2_p0 (.addr(word_addr[5:0]), .out(u_s31_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h4d14485348c01a40)) u_s31_g2_p1 (.addr(word_addr[5:0]), .out(u_s31_g2_p1_y));
`endif
  wire u_s31_g3_p0_y, u_s31_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcc08b6f0400e0211)) u_s31_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h109141060120a8c6)) u_s31_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s31_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcc08b6f0400e0211)) u_s31_g3_p0 (.addr(word_addr[5:0]), .out(u_s31_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h109141060120a8c6)) u_s31_g3_p1 (.addr(word_addr[5:0]), .out(u_s31_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0480471346b09020)) u_s32_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hf809b0c4014b2f1d)) u_s32_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0480471346b09020)) u_s32_g0_p0 (.addr(word_addr[5:0]), .out(u_s32_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hf809b0c4014b2f1d)) u_s32_g0_p1 (.addr(word_addr[5:0]), .out(u_s32_g0_p1_y));
`endif
  wire u_s32_g1_p0_y, u_s32_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2006c8082cd72979)) u_s32_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc1f834f3c3209204)) u_s32_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2006c8082cd72979)) u_s32_g1_p0 (.addr(word_addr[5:0]), .out(u_s32_g1_p0_y));
  lut6_bit_plane #(.INIT(64'hc1f834f3c3209204)) u_s32_g1_p1 (.addr(word_addr[5:0]), .out(u_s32_g1_p1_y));
`endif
  wire u_s32_g2_p0_y, u_s32_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h20d28ab026006480)) u_s32_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5905454881b00940)) u_s32_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h20d28ab026006480)) u_s32_g2_p0 (.addr(word_addr[5:0]), .out(u_s32_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h5905454881b00940)) u_s32_g2_p1 (.addr(word_addr[5:0]), .out(u_s32_g2_p1_y));
`endif
  wire u_s32_g3_p0_y, u_s32_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h08cc1808151e02a0)) u_s32_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h653347a442c1e40e)) u_s32_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s32_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h08cc1808151e02a0)) u_s32_g3_p0 (.addr(word_addr[5:0]), .out(u_s32_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h653347a442c1e40e)) u_s32_g3_p1 (.addr(word_addr[5:0]), .out(u_s32_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hf0658040914e445d)) u_s33_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h07004f9346b03022)) u_s33_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf0658040914e445d)) u_s33_g0_p0 (.addr(word_addr[5:0]), .out(u_s33_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h07004f9346b03022)) u_s33_g0_p1 (.addr(word_addr[5:0]), .out(u_s33_g0_p1_y));
`endif
  wire u_s33_g1_p0_y, u_s33_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hcd7826d5c3008404)) u_s33_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h128788283cfe389b)) u_s33_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hcd7826d5c3008404)) u_s33_g1_p0 (.addr(word_addr[5:0]), .out(u_s33_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h128788283cfe389b)) u_s33_g1_p1 (.addr(word_addr[5:0]), .out(u_s33_g1_p1_y));
`endif
  wire u_s33_g2_p0_y, u_s33_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h15000c2903902443)) u_s33_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc0edf3c684674bb8)) u_s33_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h15000c2903902443)) u_s33_g2_p0 (.addr(word_addr[5:0]), .out(u_s33_g2_p0_y));
  lut6_bit_plane #(.INIT(64'hc0edf3c684674bb8)) u_s33_g2_p1 (.addr(word_addr[5:0]), .out(u_s33_g2_p1_y));
`endif
  wire u_s33_g3_p0_y, u_s33_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h7004a10519f36a5e)) u_s33_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0d621690e4009581)) u_s33_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s33_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h7004a10519f36a5e)) u_s33_g3_p0 (.addr(word_addr[5:0]), .out(u_s33_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0d621690e4009581)) u_s33_g3_p1 (.addr(word_addr[5:0]), .out(u_s33_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h07521f31e69031a2)) u_s34_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hf88580c8194f4c1d)) u_s34_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h07521f31e69031a2)) u_s34_g0_p0 (.addr(word_addr[5:0]), .out(u_s34_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hf88580c8194f4c1d)) u_s34_g0_p1 (.addr(word_addr[5:0]), .out(u_s34_g0_p1_y));
`endif
  wire u_s34_g1_p0_y, u_s34_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h12078aa834ff08f8)) u_s34_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8d683457c300d404)) u_s34_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h12078aa834ff08f8)) u_s34_g1_p0 (.addr(word_addr[5:0]), .out(u_s34_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h8d683457c300d404)) u_s34_g1_p1 (.addr(word_addr[5:0]), .out(u_s34_g1_p1_y));
`endif
  wire u_s34_g2_p0_y, u_s34_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5d29b56610018234)) u_s34_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h02c24a996fb47c83)) u_s34_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5d29b56610018234)) u_s34_g2_p0 (.addr(word_addr[5:0]), .out(u_s34_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h02c24a996fb47c83)) u_s34_g2_p1 (.addr(word_addr[5:0]), .out(u_s34_g2_p1_y));
`endif
  wire u_s34_g3_p0_y, u_s34_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hd5a30500ca40f64d)) u_s34_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h08445ada25160912)) u_s34_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s34_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hd5a30500ca40f64d)) u_s34_g3_p0 (.addr(word_addr[5:0]), .out(u_s34_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h08445ada25160912)) u_s34_g3_p1 (.addr(word_addr[5:0]), .out(u_s34_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hd885c0c0914b4c1d)) u_s35_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h07120f3166b030e0)) u_s35_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hd885c0c0914b4c1d)) u_s35_g0_p0 (.addr(word_addr[5:0]), .out(u_s35_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h07120f3166b030e0)) u_s35_g0_p1 (.addr(word_addr[5:0]), .out(u_s35_g0_p1_y));
`endif
  wire u_s35_g1_p0_y, u_s35_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'had683477c300c404)) u_s35_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1207cb083cfe08fa)) u_s35_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'had683477c300c404)) u_s35_g1_p0 (.addr(word_addr[5:0]), .out(u_s35_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h1207cb083cfe08fa)) u_s35_g1_p1 (.addr(word_addr[5:0]), .out(u_s35_g1_p1_y));
`endif
  wire u_s35_g2_p0_y, u_s35_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5c19a5468403103c)) u_s35_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h00c24a196bf06583)) u_s35_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5c19a5468403103c)) u_s35_g2_p0 (.addr(word_addr[5:0]), .out(u_s35_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h00c24a196bf06583)) u_s35_g2_p1 (.addr(word_addr[5:0]), .out(u_s35_g2_p1_y));
`endif
  wire u_s35_g3_p0_y, u_s35_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h45aa24008a40b24f)) u_s35_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1a559a6d35be49b0)) u_s35_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s35_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h45aa24008a40b24f)) u_s35_g3_p0 (.addr(word_addr[5:0]), .out(u_s35_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h1a559a6d35be49b0)) u_s35_g3_p1 (.addr(word_addr[5:0]), .out(u_s35_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h07781f3f66b01020)) u_s36_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'he80520c0094b4e1e)) u_s36_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h07781f3f66b01020)) u_s36_g0_p0 (.addr(word_addr[5:0]), .out(u_s36_g0_p0_y));
  lut6_bit_plane #(.INIT(64'he80520c0094b4e1e)) u_s36_g0_p1 (.addr(word_addr[5:0]), .out(u_s36_g0_p1_y));
`endif
  wire u_s36_g1_p0_y, u_s36_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h428688082c9e2a18)) u_s36_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h89782057c361d404)) u_s36_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h428688082c9e2a18)) u_s36_g1_p0 (.addr(word_addr[5:0]), .out(u_s36_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h89782057c361d404)) u_s36_g1_p1 (.addr(word_addr[5:0]), .out(u_s36_g1_p1_y));
`endif
  wire u_s36_g2_p0_y, u_s36_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'ha0c24a986b746582)) u_s36_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5f3c9526800b927c)) u_s36_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'ha0c24a986b746582)) u_s36_g2_p0 (.addr(word_addr[5:0]), .out(u_s36_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h5f3c9526800b927c)) u_s36_g2_p1 (.addr(word_addr[5:0]), .out(u_s36_g2_p1_y));
`endif
  wire u_s36_g3_p0_y, u_s36_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0a449b2c35be40b0)) u_s36_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h45aa24008a40b24e)) u_s36_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s36_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0a449b2c35be40b0)) u_s36_g3_p0 (.addr(word_addr[5:0]), .out(u_s36_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h45aa24008a40b24e)) u_s36_g3_p1 (.addr(word_addr[5:0]), .out(u_s36_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0a08573d42a09020)) u_s37_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hf047a04088074f45)) u_s37_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0a08573d42a09020)) u_s37_g0_p0 (.addr(word_addr[5:0]), .out(u_s37_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hf047a04088074f45)) u_s37_g0_p1 (.addr(word_addr[5:0]), .out(u_s37_g0_p1_y));
`endif
  wire u_s37_g1_p0_y, u_s37_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h128780683a9f0890)) u_s37_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h88606411c1009466)) u_s37_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h128780683a9f0890)) u_s37_g1_p0 (.addr(word_addr[5:0]), .out(u_s37_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h88606411c1009466)) u_s37_g1_p1 (.addr(word_addr[5:0]), .out(u_s37_g1_p1_y));
`endif
  wire u_s37_g2_p0_y, u_s37_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00f3b24324660332)) u_s37_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1d004c2800883845)) u_s37_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00f3b24324660332)) u_s37_g2_p0 (.addr(word_addr[5:0]), .out(u_s37_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1d004c2800883845)) u_s37_g2_p1 (.addr(word_addr[5:0]), .out(u_s37_g2_p1_y));
`endif
  wire u_s37_g3_p0_y, u_s37_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0e209a10e50413a1)) u_s37_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h600525e21220601e)) u_s37_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s37_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0e209a10e50413a1)) u_s37_g3_p0 (.addr(word_addr[5:0]), .out(u_s37_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h600525e21220601e)) u_s37_g3_p1 (.addr(word_addr[5:0]), .out(u_s37_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hd0e1c40084470cdd)) u_s38_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h25022b3b6b80b302)) u_s38_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hd0e1c40084470cdd)) u_s38_g0_p0 (.addr(word_addr[5:0]), .out(u_s38_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h25022b3b6b80b302)) u_s38_g0_p1 (.addr(word_addr[5:0]), .out(u_s38_g0_p1_y));
`endif
  wire u_s38_g1_p0_y, u_s38_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hed88145201006602)) u_s38_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h125368883cfe09d8)) u_s38_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hed88145201006602)) u_s38_g1_p0 (.addr(word_addr[5:0]), .out(u_s38_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h125368883cfe09d8)) u_s38_g1_p1 (.addr(word_addr[5:0]), .out(u_s38_g1_p1_y));
`endif
  wire u_s38_g2_p0_y, u_s38_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2d0c244380010035)) u_s38_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h82805b0c7778e482)) u_s38_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2d0c244380010035)) u_s38_g2_p0 (.addr(word_addr[5:0]), .out(u_s38_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h82805b0c7778e482)) u_s38_g2_p1 (.addr(word_addr[5:0]), .out(u_s38_g2_p1_y));
`endif
  wire u_s38_g3_p0_y, u_s38_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5192600182608156)) u_s38_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0e0d926c601f5481)) u_s38_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s38_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5192600182608156)) u_s38_g3_p0 (.addr(word_addr[5:0]), .out(u_s38_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0e0d926c601f5481)) u_s38_g3_p1 (.addr(word_addr[5:0]), .out(u_s38_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h10209b2f001210b0)) u_s39_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'he00b405009440e02)) u_s39_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h10209b2f001210b0)) u_s39_g0_p0 (.addr(word_addr[5:0]), .out(u_s39_g0_p0_y));
  lut6_bit_plane #(.INIT(64'he00b405009440e02)) u_s39_g0_p1 (.addr(word_addr[5:0]), .out(u_s39_g0_p1_y));
`endif
  wire u_s39_g1_p0_y, u_s39_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h008008082c142821)) u_s39_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h81413315c0204404)) u_s39_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h008008082c142821)) u_s39_g1_p0 (.addr(word_addr[5:0]), .out(u_s39_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h81413315c0204404)) u_s39_g1_p1 (.addr(word_addr[5:0]), .out(u_s39_g1_p1_y));
`endif
  wire u_s39_g2_p0_y, u_s39_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1ca9b00784031234)) u_s39_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h00524c104b48e08b)) u_s39_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1ca9b00784031234)) u_s39_g2_p0 (.addr(word_addr[5:0]), .out(u_s39_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h00524c104b48e08b)) u_s39_g2_p1 (.addr(word_addr[5:0]), .out(u_s39_g2_p1_y));
`endif
  wire u_s39_g3_p0_y, u_s39_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h45aa44808a40bb07)) u_s39_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0a45997c75be4090)) u_s39_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s39_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h45aa44808a40bb07)) u_s39_g3_p0 (.addr(word_addr[5:0]), .out(u_s39_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0a45997c75be4090)) u_s39_g3_p1 (.addr(word_addr[5:0]), .out(u_s39_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h282364e428640a4a)) u_s40_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h55101801410b3005)) u_s40_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h282364e428640a4a)) u_s40_g0_p0 (.addr(word_addr[5:0]), .out(u_s40_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h55101801410b3005)) u_s40_g0_p1 (.addr(word_addr[5:0]), .out(u_s40_g0_p1_y));
`endif
  wire u_s40_g1_p0_y, u_s40_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h59d8813452cc16e1)) u_s40_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h260340c32d10e01e)) u_s40_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h59d8813452cc16e1)) u_s40_g1_p0 (.addr(word_addr[5:0]), .out(u_s40_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h260340c32d10e01e)) u_s40_g1_p1 (.addr(word_addr[5:0]), .out(u_s40_g1_p1_y));
`endif
  wire u_s40_g2_p0_y, u_s40_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h200268990a44e90a)) u_s40_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0828902600211030)) u_s40_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h200268990a44e90a)) u_s40_g2_p0 (.addr(word_addr[5:0]), .out(u_s40_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0828902600211030)) u_s40_g2_p1 (.addr(word_addr[5:0]), .out(u_s40_g2_p1_y));
`endif
  wire u_s40_g3_p0_y, u_s40_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1a10380605b60030)) u_s40_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h65a805000a412e88)) u_s40_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s40_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1a10380605b60030)) u_s40_g3_p0 (.addr(word_addr[5:0]), .out(u_s40_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h65a805000a412e88)) u_s40_g3_p1 (.addr(word_addr[5:0]), .out(u_s40_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hf44720608800124a)) u_s41_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h01285a8d73a9c004)) u_s41_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hf44720608800124a)) u_s41_g0_p0 (.addr(word_addr[5:0]), .out(u_s41_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h01285a8d73a9c004)) u_s41_g0_p1 (.addr(word_addr[5:0]), .out(u_s41_g0_p1_y));
`endif
  wire u_s41_g1_p0_y, u_s41_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0100001183001242)) u_s41_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4210b026786741a1)) u_s41_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0100001183001242)) u_s41_g1_p0 (.addr(word_addr[5:0]), .out(u_s41_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h4210b026786741a1)) u_s41_g1_p1 (.addr(word_addr[5:0]), .out(u_s41_g1_p1_y));
`endif
  wire u_s41_g2_p0_y, u_s41_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h58a4110690011221)) u_s41_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h000304110144698a)) u_s41_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h58a4110690011221)) u_s41_g2_p0 (.addr(word_addr[5:0]), .out(u_s41_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h000304110144698a)) u_s41_g2_p1 (.addr(word_addr[5:0]), .out(u_s41_g2_p1_y));
`endif
  wire u_s41_g3_p0_y, u_s41_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2c2204400400b422)) u_s41_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h131481b592e600d0)) u_s41_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s41_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2c2204400400b422)) u_s41_g3_p0 (.addr(word_addr[5:0]), .out(u_s41_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h131481b592e600d0)) u_s41_g3_p1 (.addr(word_addr[5:0]), .out(u_s41_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h684120f0094c6c1a)) u_s42_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h9024090de2300025)) u_s42_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h684120f0094c6c1a)) u_s42_g0_p0 (.addr(word_addr[5:0]), .out(u_s42_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h9024090de2300025)) u_s42_g0_p1 (.addr(word_addr[5:0]), .out(u_s42_g0_p1_y));
`endif
  wire u_s42_g1_p0_y, u_s42_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h9040311091210400)) u_s42_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h20b284880e980810)) u_s42_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h9040311091210400)) u_s42_g1_p0 (.addr(word_addr[5:0]), .out(u_s42_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h20b284880e980810)) u_s42_g1_p1 (.addr(word_addr[5:0]), .out(u_s42_g1_p1_y));
`endif
  wire u_s42_g2_p0_y, u_s42_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h011847a80f60a082)) u_s42_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h58e4a85180114321)) u_s42_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h011847a80f60a082)) u_s42_g2_p0 (.addr(word_addr[5:0]), .out(u_s42_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h58e4a85180114321)) u_s42_g2_p1 (.addr(word_addr[5:0]), .out(u_s42_g2_p1_y));
`endif
  wire u_s42_g3_p0_y, u_s42_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8214b96400ee46c0)) u_s42_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h40a240004510992e)) u_s42_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s42_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8214b96400ee46c0)) u_s42_g3_p0 (.addr(word_addr[5:0]), .out(u_s42_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h40a240004510992e)) u_s42_g3_p1 (.addr(word_addr[5:0]), .out(u_s42_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h285900f009438418)) u_s43_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h10004d0c02b01105)) u_s43_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h285900f009438418)) u_s43_g0_p0 (.addr(word_addr[5:0]), .out(u_s43_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h10004d0c02b01105)) u_s43_g0_p1 (.addr(word_addr[5:0]), .out(u_s43_g0_p1_y));
`endif
  wire u_s43_g1_p0_y, u_s43_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h9640711081612004)) u_s43_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h40228ea86e1e1808)) u_s43_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h9640711081612004)) u_s43_g1_p0 (.addr(word_addr[5:0]), .out(u_s43_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h40228ea86e1e1808)) u_s43_g1_p1 (.addr(word_addr[5:0]), .out(u_s43_g1_p1_y));
`endif
  wire u_s43_g2_p0_y, u_s43_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h20434a9963d46302)) u_s43_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h5808952694239030)) u_s43_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h20434a9963d46302)) u_s43_g2_p0 (.addr(word_addr[5:0]), .out(u_s43_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h5808952694239030)) u_s43_g2_p1 (.addr(word_addr[5:0]), .out(u_s43_g2_p1_y));
`endif
  wire u_s43_g3_p0_y, u_s43_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1a501a25712a0030)) u_s43_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h642104400841a64a)) u_s43_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s43_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1a501a25712a0030)) u_s43_g3_p0 (.addr(word_addr[5:0]), .out(u_s43_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h642104400841a64a)) u_s43_g3_p1 (.addr(word_addr[5:0]), .out(u_s43_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0b0210bb0b24ec9a)) u_s44_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hd4258100a4100361)) u_s44_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0b0210bb0b24ec9a)) u_s44_g0_p0 (.addr(word_addr[5:0]), .out(u_s44_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hd4258100a4100361)) u_s44_g0_p1 (.addr(word_addr[5:0]), .out(u_s44_g0_p1_y));
`endif
  wire u_s44_g1_p0_y, u_s44_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h104c30d9903660c0)) u_s44_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h29a382264a009f0b)) u_s44_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h104c30d9903660c0)) u_s44_g1_p0 (.addr(word_addr[5:0]), .out(u_s44_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h29a382264a009f0b)) u_s44_g1_p1 (.addr(word_addr[5:0]), .out(u_s44_g1_p1_y));
`endif
  wire u_s44_g2_p0_y, u_s44_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00104530804ce0ca)) u_s44_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0988100f00b20530)) u_s44_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00104530804ce0ca)) u_s44_g2_p0 (.addr(word_addr[5:0]), .out(u_s44_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0988100f00b20530)) u_s44_g2_p1 (.addr(word_addr[5:0]), .out(u_s44_g2_p1_y));
`endif
  wire u_s44_g3_p0_y, u_s44_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h82500130201e408c)) u_s44_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h45a3c00080009803)) u_s44_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s44_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h82500130201e408c)) u_s44_g3_p0 (.addr(word_addr[5:0]), .out(u_s44_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h45a3c00080009803)) u_s44_g3_p1 (.addr(word_addr[5:0]), .out(u_s44_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hd6640b01e2100325)) u_s45_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2802209009054c9a)) u_s45_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hd6640b01e2100325)) u_s45_g0_p0 (.addr(word_addr[5:0]), .out(u_s45_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h2802209009054c9a)) u_s45_g0_p1 (.addr(word_addr[5:0]), .out(u_s45_g0_p1_y));
`endif
  wire u_s45_g1_p0_y, u_s45_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2026ce882e9a991a)) u_s45_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h94c83111916100a0)) u_s45_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2026ce882e9a991a)) u_s45_g1_p0 (.addr(word_addr[5:0]), .out(u_s45_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h94c83111916100a0)) u_s45_g1_p1 (.addr(word_addr[5:0]), .out(u_s45_g1_p1_y));
`endif
  wire u_s45_g2_p0_y, u_s45_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5828900614131231)) u_s45_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0006289003442102)) u_s45_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5828900614131231)) u_s45_g2_p0 (.addr(word_addr[5:0]), .out(u_s45_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0006289003442102)) u_s45_g2_p1 (.addr(word_addr[5:0]), .out(u_s45_g2_p1_y));
`endif
  wire u_s45_g3_p0_y, u_s45_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h64a044400800b408)) u_s45_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1010911f103a0090)) u_s45_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s45_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h64a044400800b408)) u_s45_g3_p0 (.addr(word_addr[5:0]), .out(u_s45_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h1010911f103a0090)) u_s45_g3_p1 (.addr(word_addr[5:0]), .out(u_s45_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h4100180922203385)) u_s46_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h000124b08c440058)) u_s46_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4100180922203385)) u_s46_g0_p0 (.addr(word_addr[5:0]), .out(u_s46_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h000124b08c440058)) u_s46_g0_p1 (.addr(word_addr[5:0]), .out(u_s46_g0_p1_y));
`endif
  wire u_s46_g1_p0_y, u_s46_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h205040a83c1e6088)) u_s46_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0500380200010701)) u_s46_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h205040a83c1e6088)) u_s46_g1_p0 (.addr(word_addr[5:0]), .out(u_s46_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0500380200010701)) u_s46_g1_p1 (.addr(word_addr[5:0]), .out(u_s46_g1_p1_y));
`endif
  wire u_s46_g2_p0_y, u_s46_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h48a0b04680220430)) u_s46_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0041419841dce08e)) u_s46_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h48a0b04680220430)) u_s46_g2_p0 (.addr(word_addr[5:0]), .out(u_s46_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0041419841dce08e)) u_s46_g2_p1 (.addr(word_addr[5:0]), .out(u_s46_g2_p1_y));
`endif
  wire u_s46_g3_p0_y, u_s46_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h21a204000840b006)) u_s46_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0200a82660aa4010)) u_s46_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s46_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h21a204000840b006)) u_s46_g3_p0 (.addr(word_addr[5:0]), .out(u_s46_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0200a82660aa4010)) u_s46_g3_p1 (.addr(word_addr[5:0]), .out(u_s46_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0b288a0d42000005)) u_s47_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6491609019450a4a)) u_s47_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0b288a0d42000005)) u_s47_g0_p0 (.addr(word_addr[5:0]), .out(u_s47_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h6491609019450a4a)) u_s47_g0_p1 (.addr(word_addr[5:0]), .out(u_s47_g0_p1_y));
`endif
  wire u_s47_g1_p0_y, u_s47_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h408ac4882ed01a11)) u_s47_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8841221141018006)) u_s47_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h408ac4882ed01a11)) u_s47_g1_p0 (.addr(word_addr[5:0]), .out(u_s47_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h8841221141018006)) u_s47_g1_p1 (.addr(word_addr[5:0]), .out(u_s47_g1_p1_y));
`endif
  wire u_s47_g2_p0_y, u_s47_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h684530b101900722)) u_s47_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h86b04f024800f880)) u_s47_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h684530b101900722)) u_s47_g2_p0 (.addr(word_addr[5:0]), .out(u_s47_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h86b04f024800f880)) u_s47_g2_p1 (.addr(word_addr[5:0]), .out(u_s47_g2_p1_y));
`endif
  wire u_s47_g3_p0_y, u_s47_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h018a84a193208217)) u_s47_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2a44014000142080)) u_s47_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s47_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h018a84a193208217)) u_s47_g3_p0 (.addr(word_addr[5:0]), .out(u_s47_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h2a44014000142080)) u_s47_g3_p1 (.addr(word_addr[5:0]), .out(u_s47_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h6755ae31ec18a222)) u_s48_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h98a041ce10624400)) u_s48_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6755ae31ec18a222)) u_s48_g0_p0 (.addr(word_addr[5:0]), .out(u_s48_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h98a041ce10624400)) u_s48_g0_p1 (.addr(word_addr[5:0]), .out(u_s48_g0_p1_y));
`endif
  wire u_s48_g1_p0_y, u_s48_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hd2754aa110ba8b72)) u_s48_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h2d80b45e22016485)) u_s48_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hd2754aa110ba8b72)) u_s48_g1_p0 (.addr(word_addr[5:0]), .out(u_s48_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h2d80b45e22016485)) u_s48_g1_p1 (.addr(word_addr[5:0]), .out(u_s48_g1_p1_y));
`endif
  wire u_s48_g2_p0_y, u_s48_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc1af6050f8501b00)) u_s48_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0e508faf070fe49b)) u_s48_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc1af6050f8501b00)) u_s48_g2_p0 (.addr(word_addr[5:0]), .out(u_s48_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0e508faf070fe49b)) u_s48_g2_p1 (.addr(word_addr[5:0]), .out(u_s48_g2_p1_y));
`endif
  wire u_s48_g3_p0_y, u_s48_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0e73d236628b95a9)) u_s48_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb18c2dc91d702a10)) u_s48_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s48_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0e73d236628b95a9)) u_s48_g3_p0 (.addr(word_addr[5:0]), .out(u_s48_g3_p0_y));
  lut6_bit_plane #(.INIT(64'hb18c2dc91d702a10)) u_s48_g3_p1 (.addr(word_addr[5:0]), .out(u_s48_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hb8a4d0cc1163445d)) u_s49_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h07510f33e69090a2)) u_s49_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hb8a4d0cc1163445d)) u_s49_g0_p0 (.addr(word_addr[5:0]), .out(u_s49_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h07510f33e69090a2)) u_s49_g0_p1 (.addr(word_addr[5:0]), .out(u_s49_g0_p1_y));
`endif
  wire u_s49_g1_p0_y, u_s49_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h85c81457cb014405)) u_s49_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h7a174b8820fe1a7a)) u_s49_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h85c81457cb014405)) u_s49_g1_p0 (.addr(word_addr[5:0]), .out(u_s49_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h7a174b8820fe1a7a)) u_s49_g1_p1 (.addr(word_addr[5:0]), .out(u_s49_g1_p1_y));
`endif
  wire u_s49_g2_p0_y, u_s49_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h10a04e0d57b030c0)) u_s49_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'hef19b0d288070e3e)) u_s49_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h10a04e0d57b030c0)) u_s49_g2_p0 (.addr(word_addr[5:0]), .out(u_s49_g2_p0_y));
  lut6_bit_plane #(.INIT(64'hef19b0d288070e3e)) u_s49_g2_p1 (.addr(word_addr[5:0]), .out(u_s49_g2_p1_y));
`endif
  wire u_s49_g3_p0_y, u_s49_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h3e809a0e3c9f4c99)) u_s49_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h812645518020b366)) u_s49_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s49_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h3e809a0e3c9f4c99)) u_s49_g3_p0 (.addr(word_addr[5:0]), .out(u_s49_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h812645518020b366)) u_s49_g3_p1 (.addr(word_addr[5:0]), .out(u_s49_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hd021c0c0a94f4c9c)) u_s50_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h07001f3d42b03320)) u_s50_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hd021c0c0a94f4c9c)) u_s50_g0_p0 (.addr(word_addr[5:0]), .out(u_s50_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h07001f3d42b03320)) u_s50_g0_p1 (.addr(word_addr[5:0]), .out(u_s50_g0_p1_y));
`endif
  wire u_s50_g1_p0_y, u_s50_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h89682256c3009405)) u_s50_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1607c0083cde2998)) u_s50_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h89682256c3009405)) u_s50_g1_p0 (.addr(word_addr[5:0]), .out(u_s50_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h1607c0083cde2998)) u_s50_g1_p1 (.addr(word_addr[5:0]), .out(u_s50_g1_p1_y));
`endif
  wire u_s50_g2_p0_y, u_s50_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1f08052690019060)) u_s50_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h20420ad06b146f97)) u_s50_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1f08052690019060)) u_s50_g2_p0 (.addr(word_addr[5:0]), .out(u_s50_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h20420ad06b146f97)) u_s50_g2_p1 (.addr(word_addr[5:0]), .out(u_s50_g2_p1_y));
`endif
  wire u_s50_g3_p0_y, u_s50_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h75aa85004a40ba4f)) u_s50_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8a5170b535b10110)) u_s50_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s50_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h75aa85004a40ba4f)) u_s50_g3_p0 (.addr(word_addr[5:0]), .out(u_s50_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h8a5170b535b10110)) u_s50_g3_p1 (.addr(word_addr[5:0]), .out(u_s50_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h07040b0942b03120)) u_s51_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'ha8614040894ec408)) u_s51_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h07040b0942b03120)) u_s51_g0_p0 (.addr(word_addr[5:0]), .out(u_s51_g0_p0_y));
  lut6_bit_plane #(.INIT(64'ha8614040894ec408)) u_s51_g0_p1 (.addr(word_addr[5:0]), .out(u_s51_g0_p1_y));
`endif
  wire u_s51_g1_p0_y, u_s51_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h520640093cde2998)) u_s51_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h89a82314c2009604)) u_s51_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h520640093cde2998)) u_s51_g1_p0 (.addr(word_addr[5:0]), .out(u_s51_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h89a82314c2009604)) u_s51_g1_p1 (.addr(word_addr[5:0]), .out(u_s51_g1_p1_y));
`endif
  wire u_s51_g2_p0_y, u_s51_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0d42088b001f0807)) u_s51_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h00acd460822032d8)) u_s51_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0d42088b001f0807)) u_s51_g2_p0 (.addr(word_addr[5:0]), .out(u_s51_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h00acd460822032d8)) u_s51_g2_p1 (.addr(word_addr[5:0]), .out(u_s51_g2_p1_y));
`endif
  wire u_s51_g3_p0_y, u_s51_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8006688200700056)) u_s51_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0a298228680f2c89)) u_s51_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s51_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8006688200700056)) u_s51_g3_p0 (.addr(word_addr[5:0]), .out(u_s51_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h0a298228680f2c89)) u_s51_g3_p1 (.addr(word_addr[5:0]), .out(u_s51_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'hd829c0c098430e1d)) u_s52_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h07000b2d46903022)) u_s52_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hd829c0c098430e1d)) u_s52_g0_p0 (.addr(word_addr[5:0]), .out(u_s52_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h07000b2d46903022)) u_s52_g0_p1 (.addr(word_addr[5:0]), .out(u_s52_g0_p1_y));
`endif
  wire u_s52_g1_p0_y, u_s52_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8d283414c301c606)) u_s52_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1217c8083cfe0990)) u_s52_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8d283414c301c606)) u_s52_g1_p0 (.addr(word_addr[5:0]), .out(u_s52_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h1217c8083cfe0990)) u_s52_g1_p1 (.addr(word_addr[5:0]), .out(u_s52_g1_p1_y));
`endif
  wire u_s52_g2_p0_y, u_s52_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4c2d952694210274)) u_s52_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h22524a984a5c688b)) u_s52_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4c2d952694210274)) u_s52_g2_p0 (.addr(word_addr[5:0]), .out(u_s52_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h22524a984a5c688b)) u_s52_g2_p1 (.addr(word_addr[5:0]), .out(u_s52_g2_p1_y));
`endif
  wire u_s52_g3_p0_y, u_s52_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'hc5a18500ca409e49)) u_s52_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1044385705364030)) u_s52_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s52_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'hc5a18500ca409e49)) u_s52_g3_p0 (.addr(word_addr[5:0]), .out(u_s52_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h1044385705364030)) u_s52_g3_p1 (.addr(word_addr[5:0]), .out(u_s52_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h5428c09011438e42)) u_s53_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h03800b2d423070a5)) u_s53_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5428c09011438e42)) u_s53_g0_p0 (.addr(word_addr[5:0]), .out(u_s53_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h03800b2d423070a5)) u_s53_g0_p1 (.addr(word_addr[5:0]), .out(u_s53_g0_p1_y));
`endif
  wire u_s53_g1_p0_y, u_s53_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h9b20a3148101000c)) u_s53_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h40080088741a6090)) u_s53_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h9b20a3148101000c)) u_s53_g1_p0 (.addr(word_addr[5:0]), .out(u_s53_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h40080088741a6090)) u_s53_g1_p1 (.addr(word_addr[5:0]), .out(u_s53_g1_p1_y));
`endif
  wire u_s53_g2_p0_y, u_s53_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h01204d387bf82d82)) u_s53_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h7c90a2478407423c)) u_s53_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h01204d387bf82d82)) u_s53_g2_p0 (.addr(word_addr[5:0]), .out(u_s53_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h7c90a2478407423c)) u_s53_g2_p1 (.addr(word_addr[5:0]), .out(u_s53_g2_p1_y));
`endif
  wire u_s53_g3_p0_y, u_s53_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1a559bfe32aec498)) u_s53_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h64aa64008d003b21)) u_s53_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s53_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1a559bfe32aec498)) u_s53_g3_p0 (.addr(word_addr[5:0]), .out(u_s53_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h64aa64008d003b21)) u_s53_g3_p1 (.addr(word_addr[5:0]), .out(u_s53_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'he00410c019e26e17)) u_s54_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0670872506109120)) u_s54_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'he00410c019e26e17)) u_s54_g0_p0 (.addr(word_addr[5:0]), .out(u_s54_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h0670872506109120)) u_s54_g0_p1 (.addr(word_addr[5:0]), .out(u_s54_g0_p1_y));
`endif
  wire u_s54_g1_p0_y, u_s54_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h817865d5c32061c4)) u_s54_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h72848a08209e0a19)) u_s54_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h817865d5c32061c4)) u_s54_g1_p0 (.addr(word_addr[5:0]), .out(u_s54_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h72848a08209e0a19)) u_s54_g1_p1 (.addr(word_addr[5:0]), .out(u_s54_g1_p1_y));
`endif
  wire u_s54_g2_p0_y, u_s54_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h010048397bf4a982)) u_s54_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h4c1cb34684031234)) u_s54_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h010048397bf4a982)) u_s54_g2_p0 (.addr(word_addr[5:0]), .out(u_s54_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h4c1cb34684031234)) u_s54_g2_p1 (.addr(word_addr[5:0]), .out(u_s54_g2_p1_y));
`endif
  wire u_s54_g3_p0_y, u_s54_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h12559ba732bf40d8)) u_s54_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h65aa44008d003303)) u_s54_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s54_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h12559ba732bf40d8)) u_s54_g3_p0 (.addr(word_addr[5:0]), .out(u_s54_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h65aa44008d003303)) u_s54_g3_p1 (.addr(word_addr[5:0]), .out(u_s54_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h07500f2f629010e1)) u_s55_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hf80960c0194f4e1c)) u_s55_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h07500f2f629010e1)) u_s55_g0_p0 (.addr(word_addr[5:0]), .out(u_s55_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hf80960c0194f4e1c)) u_s55_g0_p1 (.addr(word_addr[5:0]), .out(u_s55_g0_p1_y));
`endif
  wire u_s55_g1_p0_y, u_s55_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6207c8083cfe09fb)) u_s55_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h8d783577c1010404)) u_s55_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6207c8083cfe09fb)) u_s55_g1_p0 (.addr(word_addr[5:0]), .out(u_s55_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h8d783577c1010404)) u_s55_g1_p1 (.addr(word_addr[5:0]), .out(u_s55_g1_p1_y));
`endif
  wire u_s55_g2_p0_y, u_s55_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2452089a4c0ee00f)) u_s55_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1828144400f00250)) u_s55_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2452089a4c0ee00f)) u_s55_g2_p0 (.addr(word_addr[5:0]), .out(u_s55_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h1828144400f00250)) u_s55_g2_p1 (.addr(word_addr[5:0]), .out(u_s55_g2_p1_y));
`endif
  wire u_s55_g3_p0_y, u_s55_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0044209104100030)) u_s55_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h45a10124da489609)) u_s55_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s55_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0044209104100030)) u_s55_g3_p0 (.addr(word_addr[5:0]), .out(u_s55_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h45a10124da489609)) u_s55_g3_p1 (.addr(word_addr[5:0]), .out(u_s55_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0c18709219cf8812)) u_s56_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h82e00b0d00104025)) u_s56_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0c18709219cf8812)) u_s56_g0_p0 (.addr(word_addr[5:0]), .out(u_s56_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h82e00b0d00104025)) u_s56_g0_p1 (.addr(word_addr[5:0]), .out(u_s56_g0_p1_y));
`endif
  wire u_s56_g1_p0_y, u_s56_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h980031100121008c)) u_s56_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h600a46083a984b00)) u_s56_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h980031100121008c)) u_s56_g1_p0 (.addr(word_addr[5:0]), .out(u_s56_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h600a46083a984b00)) u_s56_g1_p1 (.addr(word_addr[5:0]), .out(u_s56_g1_p1_y));
`endif
  wire u_s56_g2_p0_y, u_s56_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h000408d96b502d02)) u_s56_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h54a8d50690030030)) u_s56_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h000408d96b502d02)) u_s56_g2_p0 (.addr(word_addr[5:0]), .out(u_s56_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h54a8d50690030030)) u_s56_g2_p1 (.addr(word_addr[5:0]), .out(u_s56_g2_p1_y));
`endif
  wire u_s56_g3_p0_y, u_s56_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1055239710ba0050)) u_s56_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h05aa04084c013608)) u_s56_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s56_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1055239710ba0050)) u_s56_g3_p0 (.addr(word_addr[5:0]), .out(u_s56_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h05aa04084c013608)) u_s56_g3_p1 (.addr(word_addr[5:0]), .out(u_s56_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h090a0a8813a86002)) u_s57_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1025450084101360)) u_s57_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h090a0a8813a86002)) u_s57_g0_p0 (.addr(word_addr[5:0]), .out(u_s57_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h1025450084101360)) u_s57_g0_p1 (.addr(word_addr[5:0]), .out(u_s57_g0_p1_y));
`endif
  wire u_s57_g1_p0_y, u_s57_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h265060d1207660d0)) u_s57_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0922022000889f02)) u_s57_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h265060d1207660d0)) u_s57_g1_p0 (.addr(word_addr[5:0]), .out(u_s57_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0922022000889f02)) u_s57_g1_p1 (.addr(word_addr[5:0]), .out(u_s57_g1_p1_y));
`endif
  wire u_s57_g2_p0_y, u_s57_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h1c00b52694230430)) u_s57_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h82e14a1860506101)) u_s57_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h1c00b52694230430)) u_s57_g2_p0 (.addr(word_addr[5:0]), .out(u_s57_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h82e14a1860506101)) u_s57_g2_p1 (.addr(word_addr[5:0]), .out(u_s57_g2_p1_y));
`endif
  wire u_s57_g3_p0_y, u_s57_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h05a0240080402242)) u_s57_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1a500a17741e4120)) u_s57_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s57_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h05a0240080402242)) u_s57_g3_p0 (.addr(word_addr[5:0]), .out(u_s57_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h1a500a17741e4120)) u_s57_g3_p1 (.addr(word_addr[5:0]), .out(u_s57_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h680050d019452d18)) u_s58_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h15008b0d22101065)) u_s58_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h680050d019452d18)) u_s58_g0_p0 (.addr(word_addr[5:0]), .out(u_s58_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h15008b0d22101065)) u_s58_g0_p1 (.addr(word_addr[5:0]), .out(u_s58_g0_p1_y));
`endif
  wire u_s58_g1_p0_y, u_s58_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h8141311580210104)) u_s58_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h20268c882e9e380a)) u_s58_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h8141311580210104)) u_s58_g1_p0 (.addr(word_addr[5:0]), .out(u_s58_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h20268c882e9e380a)) u_s58_g1_p1 (.addr(word_addr[5:0]), .out(u_s58_g1_p1_y));
`endif
  wire u_s58_g2_p0_y, u_s58_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6c80b00580901630)) u_s58_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h021040000d48e0c8)) u_s58_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6c80b00580901630)) u_s58_g2_p0 (.addr(word_addr[5:0]), .out(u_s58_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h021040000d48e0c8)) u_s58_g2_p1 (.addr(word_addr[5:0]), .out(u_s58_g2_p1_y));
`endif
  wire u_s58_g3_p0_y, u_s58_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h00a2448002009002)) u_s58_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1a54801410ae40f0)) u_s58_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s58_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h00a2448002009002)) u_s58_g3_p0 (.addr(word_addr[5:0]), .out(u_s58_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h1a54801410ae40f0)) u_s58_g3_p1 (.addr(word_addr[5:0]), .out(u_s58_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h010a1b0b03222007)) u_s59_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'he0616480b0440058)) u_s59_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h010a1b0b03222007)) u_s59_g0_p0 (.addr(word_addr[5:0]), .out(u_s59_g0_p0_y));
  lut6_bit_plane #(.INIT(64'he0616480b0440058)) u_s59_g0_p1 (.addr(word_addr[5:0]), .out(u_s59_g0_p1_y));
`endif
  wire u_s59_g1_p0_y, u_s59_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h005740c1ae306888)) u_s59_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1980900600059522)) u_s59_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h005740c1ae306888)) u_s59_g1_p0 (.addr(word_addr[5:0]), .out(u_s59_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h1980900600059522)) u_s59_g1_p1 (.addr(word_addr[5:0]), .out(u_s59_g1_p1_y));
`endif
  wire u_s59_g2_p0_y, u_s59_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0eb8d70604230078)) u_s59_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h200308b92adc6d02)) u_s59_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0eb8d70604230078)) u_s59_g2_p0 (.addr(word_addr[5:0]), .out(u_s59_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h200308b92adc6d02)) u_s59_g2_p1 (.addr(word_addr[5:0]), .out(u_s59_g2_p1_y));
`endif
  wire u_s59_g3_p0_y, u_s59_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6429044008053e80)) u_s59_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1210b0a513a80030)) u_s59_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s59_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6429044008053e80)) u_s59_g3_p0 (.addr(word_addr[5:0]), .out(u_s59_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h1210b0a513a80030)) u_s59_g3_p1 (.addr(word_addr[5:0]), .out(u_s59_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h601810d00947cc18)) u_s60_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h1140890d229011a1)) u_s60_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h601810d00947cc18)) u_s60_g0_p0 (.addr(word_addr[5:0]), .out(u_s60_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h1140890d229011a1)) u_s60_g0_p1 (.addr(word_addr[5:0]), .out(u_s60_g0_p1_y));
`endif
  wire u_s60_g1_p0_y, u_s60_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h9460301381210304)) u_s60_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h400d8ca86a9e2898)) u_s60_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h9460301381210304)) u_s60_g1_p0 (.addr(word_addr[5:0]), .out(u_s60_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h400d8ca86a9e2898)) u_s60_g1_p1 (.addr(word_addr[5:0]), .out(u_s60_g1_p1_y));
`endif
  wire u_s60_g2_p0_y, u_s60_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h08a8920600210230)) u_s60_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h604548b918dcb802)) u_s60_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h08a8920600210230)) u_s60_g2_p0 (.addr(word_addr[5:0]), .out(u_s60_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h604548b918dcb802)) u_s60_g2_p1 (.addr(word_addr[5:0]), .out(u_s60_g2_p1_y));
`endif
  wire u_s60_g3_p0_y, u_s60_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h6421040008003a80)) u_s60_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h121230b0023a0010)) u_s60_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s60_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h6421040008003a80)) u_s60_g3_p0 (.addr(word_addr[5:0]), .out(u_s60_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h121230b0023a0010)) u_s60_g3_p1 (.addr(word_addr[5:0]), .out(u_s60_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h12240e0d0418c085)) u_s61_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hc81b50d008c43b0a)) u_s61_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h12240e0d0418c085)) u_s61_g0_p0 (.addr(word_addr[5:0]), .out(u_s61_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hc81b50d008c43b0a)) u_s61_g0_p1 (.addr(word_addr[5:0]), .out(u_s61_g0_p1_y));
`endif
  wire u_s61_g1_p0_y, u_s61_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h4802cc0a3c508f01)) u_s61_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h92452130c302308c)) u_s61_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h4802cc0a3c508f01)) u_s61_g1_p0 (.addr(word_addr[5:0]), .out(u_s61_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h92452130c302308c)) u_s61_g1_p1 (.addr(word_addr[5:0]), .out(u_s61_g1_p1_y));
`endif
  wire u_s61_g2_p0_y, u_s61_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h5c08902600031435)) u_s61_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h200348186b5ce180)) u_s61_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h5c08902600031435)) u_s61_g2_p0 (.addr(word_addr[5:0]), .out(u_s61_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h200348186b5ce180)) u_s61_g2_p1 (.addr(word_addr[5:0]), .out(u_s61_g2_p1_y));
`endif
  wire u_s61_g3_p0_y, u_s61_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h24a344408800b60f)) u_s61_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h9a540bb7719e4190)) u_s61_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s61_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h24a344408800b60f)) u_s61_g3_p0 (.addr(word_addr[5:0]), .out(u_s61_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h9a540bb7719e4190)) u_s61_g3_p1 (.addr(word_addr[5:0]), .out(u_s61_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h0b08008803646c92)) u_s62_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'hb434c404a4101161)) u_s62_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0b08008803646c92)) u_s62_g0_p0 (.addr(word_addr[5:0]), .out(u_s62_g0_p0_y));
  lut6_bit_plane #(.INIT(64'hb434c404a4101161)) u_s62_g0_p1 (.addr(word_addr[5:0]), .out(u_s62_g0_p1_y));
`endif
  wire u_s62_g1_p0_y, u_s62_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h104430d8506200d0)) u_s62_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0822820608908b02)) u_s62_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h104430d8506200d0)) u_s62_g1_p0 (.addr(word_addr[5:0]), .out(u_s62_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h0822820608908b02)) u_s62_g1_p1 (.addr(word_addr[5:0]), .out(u_s62_g1_p1_y));
`endif
  wire u_s62_g2_p0_y, u_s62_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h82b8d24644220270)) u_s62_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h394129b010d42502)) u_s62_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h82b8d24644220270)) u_s62_g2_p0 (.addr(word_addr[5:0]), .out(u_s62_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h394129b010d42502)) u_s62_g2_p1 (.addr(word_addr[5:0]), .out(u_s62_g2_p1_y));
`endif
  wire u_s62_g3_p0_y, u_s62_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2c2002024c05fd80)) u_s62_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h930431ac13a80056)) u_s62_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s62_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2c2002024c05fd80)) u_s62_g3_p0 (.addr(word_addr[5:0]), .out(u_s62_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h930431ac13a80056)) u_s62_g3_p1 (.addr(word_addr[5:0]), .out(u_s62_g3_p1_y));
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
  (* keep *) LUT6 #(.INIT(64'h200020b2882838da)) u_s63_g0_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g0_p0_y));
  (* keep *) LUT6 #(.INIT(64'h902c8b0c66900300)) u_s63_g0_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g0_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h200020b2882838da)) u_s63_g0_p0 (.addr(word_addr[5:0]), .out(u_s63_g0_p0_y));
  lut6_bit_plane #(.INIT(64'h902c8b0c66900300)) u_s63_g0_p1 (.addr(word_addr[5:0]), .out(u_s63_g0_p1_y));
`endif
  wire u_s63_g1_p0_y, u_s63_g1_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0008305181200446)) u_s63_g1_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g1_p0_y));
  (* keep *) LUT6 #(.INIT(64'h6633c02a4c0c0a88)) u_s63_g1_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g1_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0008305181200446)) u_s63_g1_p0 (.addr(word_addr[5:0]), .out(u_s63_g1_p0_y));
  lut6_bit_plane #(.INIT(64'h6633c02a4c0c0a88)) u_s63_g1_p1 (.addr(word_addr[5:0]), .out(u_s63_g1_p1_y));
`endif
  wire u_s63_g2_p0_y, u_s63_g2_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h2102089948d42182)) u_s63_g2_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g2_p0_y));
  (* keep *) LUT6 #(.INIT(64'h0828b02200231230)) u_s63_g2_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g2_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h2102089948d42182)) u_s63_g2_p0 (.addr(word_addr[5:0]), .out(u_s63_g2_p0_y));
  lut6_bit_plane #(.INIT(64'h0828b02200231230)) u_s63_g2_p1 (.addr(word_addr[5:0]), .out(u_s63_g2_p1_y));
`endif
  wire u_s63_g3_p0_y, u_s63_g3_p1_y;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6 #(.INIT(64'h0a18b89f402a4030)) u_s63_g3_p0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g3_p0_y));
  (* keep *) LUT6 #(.INIT(64'h602004400b403a07)) u_s63_g3_p1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O(u_s63_g3_p1_y));
`else
  lut6_bit_plane #(.INIT(64'h0a18b89f402a4030)) u_s63_g3_p0 (.addr(word_addr[5:0]), .out(u_s63_g3_p0_y));
  lut6_bit_plane #(.INIT(64'h602004400b403a07)) u_s63_g3_p1 (.addr(word_addr[5:0]), .out(u_s63_g3_p1_y));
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
