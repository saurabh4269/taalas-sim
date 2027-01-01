`default_nettype none
// INIT-P aligned storage: 512 projected LUT6_2 leaves, P=64, Dw=256.
(* keep_hierarchy = "yes" *)
module weight_init_p_read_p #(
  parameter int P = 1,
  parameter int N_TRITS = 16384,
  parameter int ADDR_W = 8
) (
  input  wire             clk,
  input  wire [ADDR_W-1:0] word_addr,
  output logic [2*P-1:0] trit_pack
);
  logic vcc;
  assign vcc = 1'b1;
  logic [P-1:0] lane_o5;
  logic [P-1:0] lane_o6;
  wire [7:0] grp_sel = word_addr[ADDR_W-1:5];
  wire u_p0_g0_o5, u_p0_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hfc921833036c6340)) u_p0_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g0_o5), .O6(u_p0_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hfc921833036c6340)) u_p0_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g0_o5), .o6(u_p0_g0_o6));
`endif
  wire u_p0_g1_o5, u_p0_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5d08148da2d6c970)) u_p0_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g1_o5), .O6(u_p0_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h5d08148da2d6c970)) u_p0_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g1_o5), .o6(u_p0_g1_o6));
`endif
  wire u_p0_g2_o5, u_p0_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8e01a65671ae18a1)) u_p0_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g2_o5), .O6(u_p0_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h8e01a65671ae18a1)) u_p0_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g2_o5), .o6(u_p0_g2_o6));
`endif
  wire u_p0_g3_o5, u_p0_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0f8665c2f0709a29)) u_p0_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g3_o5), .O6(u_p0_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0f8665c2f0709a29)) u_p0_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g3_o5), .o6(u_p0_g3_o6));
`endif
  wire u_p0_g4_o5, u_p0_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2e91b3f2d16e4c0d)) u_p0_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g4_o5), .O6(u_p0_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h2e91b3f2d16e4c0d)) u_p0_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g4_o5), .o6(u_p0_g4_o6));
`endif
  wire u_p0_g5_o5, u_p0_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0e55bfb3f18a404c)) u_p0_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g5_o5), .O6(u_p0_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0e55bfb3f18a404c)) u_p0_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g5_o5), .o6(u_p0_g5_o6));
`endif
  wire u_p0_g6_o5, u_p0_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3d9e9bb8c2216447)) u_p0_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g6_o5), .O6(u_p0_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h3d9e9bb8c2216447)) u_p0_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g6_o5), .o6(u_p0_g6_o6));
`endif
  wire u_p0_g7_o5, u_p0_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h73ab8ba98c547456)) u_p0_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g7_o5), .O6(u_p0_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h73ab8ba98c547456)) u_p0_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g7_o5), .o6(u_p0_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[0] = u_p0_g0_o5; lane_o6[0] = u_p0_g0_o6; end
      3'd1: begin lane_o5[0] = u_p0_g1_o5; lane_o6[0] = u_p0_g1_o6; end
      3'd2: begin lane_o5[0] = u_p0_g2_o5; lane_o6[0] = u_p0_g2_o6; end
      3'd3: begin lane_o5[0] = u_p0_g3_o5; lane_o6[0] = u_p0_g3_o6; end
      3'd4: begin lane_o5[0] = u_p0_g4_o5; lane_o6[0] = u_p0_g4_o6; end
      3'd5: begin lane_o5[0] = u_p0_g5_o5; lane_o6[0] = u_p0_g5_o6; end
      3'd6: begin lane_o5[0] = u_p0_g6_o5; lane_o6[0] = u_p0_g6_o6; end
      3'd7: begin lane_o5[0] = u_p0_g7_o5; lane_o6[0] = u_p0_g7_o6; end
      default: begin lane_o5[0] = 1'b0; lane_o6[0] = 1'b0; end
    endcase
  end
  wire u_p1_g0_o5, u_p1_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h54910091a16c5c0e)) u_p1_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g0_o5), .O6(u_p1_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h54910091a16c5c0e)) u_p1_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g0_o5), .o6(u_p1_g0_o6));
`endif
  wire u_p1_g1_o5, u_p1_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h06c497a7a81a2848)) u_p1_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g1_o5), .O6(u_p1_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h06c497a7a81a2848)) u_p1_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g1_o5), .o6(u_p1_g1_o6));
`endif
  wire u_p1_g2_o5, u_p1_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c9a4818d20434c6)) u_p1_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g2_o5), .O6(u_p1_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c9a4818d20434c6)) u_p1_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g2_o5), .o6(u_p1_g2_o6));
`endif
  wire u_p1_g3_o5, u_p1_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6f23c00980dc15b4)) u_p1_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g3_o5), .O6(u_p1_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h6f23c00980dc15b4)) u_p1_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g3_o5), .o6(u_p1_g3_o6));
`endif
  wire u_p1_g4_o5, u_p1_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2c9132b3036e410c)) u_p1_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g4_o5), .O6(u_p1_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h2c9132b3036e410c)) u_p1_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g4_o5), .o6(u_p1_g4_o6));
`endif
  wire u_p1_g5_o5, u_p1_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c15bbb3e1a2404c)) u_p1_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g5_o5), .O6(u_p1_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c15bbb3e1a2404c)) u_p1_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g5_o5), .o6(u_p1_g5_o6));
`endif
  wire u_p1_g6_o5, u_p1_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h159a83b848415441)) u_p1_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g6_o5), .O6(u_p1_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h159a83b848415441)) u_p1_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g6_o5), .o6(u_p1_g6_o6));
`endif
  wire u_p1_g7_o5, u_p1_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h060d8ba880527456)) u_p1_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g7_o5), .O6(u_p1_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h060d8ba880527456)) u_p1_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g7_o5), .o6(u_p1_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[1] = u_p1_g0_o5; lane_o6[1] = u_p1_g0_o6; end
      3'd1: begin lane_o5[1] = u_p1_g1_o5; lane_o6[1] = u_p1_g1_o6; end
      3'd2: begin lane_o5[1] = u_p1_g2_o5; lane_o6[1] = u_p1_g2_o6; end
      3'd3: begin lane_o5[1] = u_p1_g3_o5; lane_o6[1] = u_p1_g3_o6; end
      3'd4: begin lane_o5[1] = u_p1_g4_o5; lane_o6[1] = u_p1_g4_o6; end
      3'd5: begin lane_o5[1] = u_p1_g5_o5; lane_o6[1] = u_p1_g5_o6; end
      3'd6: begin lane_o5[1] = u_p1_g6_o5; lane_o6[1] = u_p1_g6_o6; end
      3'd7: begin lane_o5[1] = u_p1_g7_o5; lane_o6[1] = u_p1_g7_o6; end
      default: begin lane_o5[1] = 1'b0; lane_o6[1] = 1'b0; end
    endcase
  end
  wire u_p2_g0_o5, u_p2_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha481b372516e4c0c)) u_p2_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g0_o5), .O6(u_p2_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha481b372516e4c0c)) u_p2_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g0_o5), .o6(u_p2_g0_o6));
`endif
  wire u_p2_g1_o5, u_p2_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1d34be33c2c2404c)) u_p2_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g1_o5), .O6(u_p2_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h1d34be33c2c2404c)) u_p2_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g1_o5), .o6(u_p2_g1_o6));
`endif
  wire u_p2_g2_o5, u_p2_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9e98ab9961064406)) u_p2_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g2_o5), .O6(u_p2_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h9e98ab9961064406)) u_p2_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g2_o5), .o6(u_p2_g2_o6));
`endif
  wire u_p2_g3_o5, u_p2_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h72a38b08885c7456)) u_p2_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g3_o5), .O6(u_p2_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h72a38b08885c7456)) u_p2_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g3_o5), .o6(u_p2_g3_o6));
`endif
  wire u_p2_g4_o5, u_p2_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hdd6e5c0d029022b0)) u_p2_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g4_o5), .O6(u_p2_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'hdd6e5c0d029022b0)) u_p2_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g4_o5), .o6(u_p2_g4_o6));
`endif
  wire u_p2_g5_o5, u_p2_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb52a008802d58b21)) u_p2_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g5_o5), .O6(u_p2_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hb52a008802d58b21)) u_p2_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g5_o5), .o6(u_p2_g5_o6));
`endif
  wire u_p2_g6_o5, u_p2_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc22344c735980938)) u_p2_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g6_o5), .O6(u_p2_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'hc22344c735980938)) u_p2_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g6_o5), .o6(u_p2_g6_o6));
`endif
  wire u_p2_g7_o5, u_p2_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h043c35d631018829)) u_p2_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g7_o5), .O6(u_p2_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h043c35d631018829)) u_p2_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g7_o5), .o6(u_p2_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[2] = u_p2_g0_o5; lane_o6[2] = u_p2_g0_o6; end
      3'd1: begin lane_o5[2] = u_p2_g1_o5; lane_o6[2] = u_p2_g1_o6; end
      3'd2: begin lane_o5[2] = u_p2_g2_o5; lane_o6[2] = u_p2_g2_o6; end
      3'd3: begin lane_o5[2] = u_p2_g3_o5; lane_o6[2] = u_p2_g3_o6; end
      3'd4: begin lane_o5[2] = u_p2_g4_o5; lane_o6[2] = u_p2_g4_o6; end
      3'd5: begin lane_o5[2] = u_p2_g5_o5; lane_o6[2] = u_p2_g5_o6; end
      3'd6: begin lane_o5[2] = u_p2_g6_o5; lane_o6[2] = u_p2_g6_o6; end
      3'd7: begin lane_o5[2] = u_p2_g7_o5; lane_o6[2] = u_p2_g7_o6; end
      default: begin lane_o5[2] = 1'b0; lane_o6[2] = 1'b0; end
    endcase
  end
  wire u_p3_g0_o5, u_p3_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2091a372dc4c4c8d)) u_p3_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g0_o5), .O6(u_p3_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h2091a372dc4c4c8d)) u_p3_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g0_o5), .o6(u_p3_g0_o6));
`endif
  wire u_p3_g1_o5, u_p3_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1434bf25e18a4048)) u_p3_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g1_o5), .O6(u_p3_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h1434bf25e18a4048)) u_p3_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g1_o5), .o6(u_p3_g1_o6));
`endif
  wire u_p3_g2_o5, u_p3_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9cd0abb163255406)) u_p3_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g2_o5), .O6(u_p3_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h9cd0abb163255406)) u_p3_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g2_o5), .o6(u_p3_g2_o6));
`endif
  wire u_p3_g3_o5, u_p3_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h71a18908085c74d7)) u_p3_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g3_o5), .O6(u_p3_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h71a18908085c74d7)) u_p3_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g3_o5), .o6(u_p3_g3_o6));
`endif
  wire u_p3_g4_o5, u_p3_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02802292d46c440d)) u_p3_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g4_o5), .O6(u_p3_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h02802292d46c440d)) u_p3_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g4_o5), .o6(u_p3_g4_o6));
`endif
  wire u_p3_g5_o5, u_p3_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2255baf114a8450c)) u_p3_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g5_o5), .O6(u_p3_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h2255baf114a8450c)) u_p3_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g5_o5), .o6(u_p3_g5_o6));
`endif
  wire u_p3_g6_o5, u_p3_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h25109b3242414400)) u_p3_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g6_o5), .O6(u_p3_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h25109b3242414400)) u_p3_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g6_o5), .o6(u_p3_g6_o6));
`endif
  wire u_p3_g7_o5, u_p3_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h03054b28cc7804c6)) u_p3_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g7_o5), .O6(u_p3_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h03054b28cc7804c6)) u_p3_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g7_o5), .o6(u_p3_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[3] = u_p3_g0_o5; lane_o6[3] = u_p3_g0_o6; end
      3'd1: begin lane_o5[3] = u_p3_g1_o5; lane_o6[3] = u_p3_g1_o6; end
      3'd2: begin lane_o5[3] = u_p3_g2_o5; lane_o6[3] = u_p3_g2_o6; end
      3'd3: begin lane_o5[3] = u_p3_g3_o5; lane_o6[3] = u_p3_g3_o6; end
      3'd4: begin lane_o5[3] = u_p3_g4_o5; lane_o6[3] = u_p3_g4_o6; end
      3'd5: begin lane_o5[3] = u_p3_g5_o5; lane_o6[3] = u_p3_g5_o6; end
      3'd6: begin lane_o5[3] = u_p3_g6_o5; lane_o6[3] = u_p3_g6_o6; end
      3'd7: begin lane_o5[3] = u_p3_g7_o5; lane_o6[3] = u_p3_g7_o6; end
      default: begin lane_o5[3] = 1'b0; lane_o6[3] = 1'b0; end
    endcase
  end
  wire u_p4_g0_o5, u_p4_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h551c6485a8009172)) u_p4_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g0_o5), .O6(u_p4_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h551c6485a8009172)) u_p4_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g0_o5), .o6(u_p4_g0_o6));
`endif
  wire u_p4_g1_o5, u_p4_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h82c2510e3d3da2c1)) u_p4_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g1_o5), .O6(u_p4_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h82c2510e3d3da2c1)) u_p4_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g1_o5), .o6(u_p4_g1_o6));
`endif
  wire u_p4_g2_o5, u_p4_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h210644009a80bbf1)) u_p4_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g2_o5), .O6(u_p4_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h210644009a80bbf1)) u_p4_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g2_o5), .o6(u_p4_g2_o6));
`endif
  wire u_p4_g3_o5, u_p4_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hac409455419b4b88)) u_p4_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g3_o5), .O6(u_p4_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hac409455419b4b88)) u_p4_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g3_o5), .o6(u_p4_g3_o6));
`endif
  wire u_p4_g4_o5, u_p4_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha8c09072561e0405)) u_p4_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g4_o5), .O6(u_p4_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'ha8c09072561e0405)) u_p4_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g4_o5), .o6(u_p4_g4_o6));
`endif
  wire u_p4_g5_o5, u_p4_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h040aa2b0c2c05504)) u_p4_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g5_o5), .O6(u_p4_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h040aa2b0c2c05504)) u_p4_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g5_o5), .o6(u_p4_g5_o6));
`endif
  wire u_p4_g6_o5, u_p4_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h91a0a9de20020001)) u_p4_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g6_o5), .O6(u_p4_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h91a0a9de20020001)) u_p4_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g6_o5), .o6(u_p4_g6_o6));
`endif
  wire u_p4_g7_o5, u_p4_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02830308ec40a467)) u_p4_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g7_o5), .O6(u_p4_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h02830308ec40a467)) u_p4_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g7_o5), .o6(u_p4_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[4] = u_p4_g0_o5; lane_o6[4] = u_p4_g0_o6; end
      3'd1: begin lane_o5[4] = u_p4_g1_o5; lane_o6[4] = u_p4_g1_o6; end
      3'd2: begin lane_o5[4] = u_p4_g2_o5; lane_o6[4] = u_p4_g2_o6; end
      3'd3: begin lane_o5[4] = u_p4_g3_o5; lane_o6[4] = u_p4_g3_o6; end
      3'd4: begin lane_o5[4] = u_p4_g4_o5; lane_o6[4] = u_p4_g4_o6; end
      3'd5: begin lane_o5[4] = u_p4_g5_o5; lane_o6[4] = u_p4_g5_o6; end
      3'd6: begin lane_o5[4] = u_p4_g6_o5; lane_o6[4] = u_p4_g6_o6; end
      3'd7: begin lane_o5[4] = u_p4_g7_o5; lane_o6[4] = u_p4_g7_o6; end
      default: begin lane_o5[4] = 1'b0; lane_o6[4] = 1'b0; end
    endcase
  end
  wire u_p5_g0_o5, u_p5_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h78684c0404930120)) u_p5_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g0_o5), .O6(u_p5_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h78684c0404930120)) u_p5_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g0_o5), .o6(u_p5_g0_o6));
`endif
  wire u_p5_g1_o5, u_p5_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h900a608804719203)) u_p5_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g1_o5), .O6(u_p5_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h900a608804719203)) u_p5_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g1_o5), .o6(u_p5_g1_o6));
`endif
  wire u_p5_g2_o5, u_p5_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h022e44840c101b29)) u_p5_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g2_o5), .O6(u_p5_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h022e44840c101b29)) u_p5_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g2_o5), .o6(u_p5_g2_o6));
`endif
  wire u_p5_g3_o5, u_p5_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h025c059660220209)) u_p5_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g3_o5), .O6(u_p5_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h025c059660220209)) u_p5_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g3_o5), .o6(u_p5_g3_o6));
`endif
  wire u_p5_g4_o5, u_p5_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h896cd80a14102394)) u_p5_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g4_o5), .O6(u_p5_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h896cd80a14102394)) u_p5_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g4_o5), .o6(u_p5_g4_o6));
`endif
  wire u_p5_g5_o5, u_p5_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h050844d04ad59104)) u_p5_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g5_o5), .O6(u_p5_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h050844d04ad59104)) u_p5_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g5_o5), .o6(u_p5_g5_o6));
`endif
  wire u_p5_g6_o5, u_p5_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h82e1b55e65060aa0)) u_p5_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g6_o5), .O6(u_p5_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h82e1b55e65060aa0)) u_p5_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g6_o5), .o6(u_p5_g6_o6));
`endif
  wire u_p5_g7_o5, u_p5_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h111061d4e8408023)) u_p5_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g7_o5), .O6(u_p5_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h111061d4e8408023)) u_p5_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g7_o5), .o6(u_p5_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[5] = u_p5_g0_o5; lane_o6[5] = u_p5_g0_o6; end
      3'd1: begin lane_o5[5] = u_p5_g1_o5; lane_o6[5] = u_p5_g1_o6; end
      3'd2: begin lane_o5[5] = u_p5_g2_o5; lane_o6[5] = u_p5_g2_o6; end
      3'd3: begin lane_o5[5] = u_p5_g3_o5; lane_o6[5] = u_p5_g3_o6; end
      3'd4: begin lane_o5[5] = u_p5_g4_o5; lane_o6[5] = u_p5_g4_o6; end
      3'd5: begin lane_o5[5] = u_p5_g5_o5; lane_o6[5] = u_p5_g5_o6; end
      3'd6: begin lane_o5[5] = u_p5_g6_o5; lane_o6[5] = u_p5_g6_o6; end
      3'd7: begin lane_o5[5] = u_p5_g7_o5; lane_o6[5] = u_p5_g7_o6; end
      default: begin lane_o5[5] = 1'b0; lane_o6[5] = 1'b0; end
    endcase
  end
  wire u_p6_g0_o5, u_p6_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha842597b43142684)) u_p6_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g0_o5), .O6(u_p6_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha842597b43142684)) u_p6_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g0_o5), .o6(u_p6_g0_o6));
`endif
  wire u_p6_g1_o5, u_p6_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7d3c22c882c35d24)) u_p6_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g1_o5), .O6(u_p6_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h7d3c22c882c35d24)) u_p6_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g1_o5), .o6(u_p6_g1_o6));
`endif
  wire u_p6_g2_o5, u_p6_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hda01b347255e4c10)) u_p6_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g2_o5), .O6(u_p6_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'hda01b347255e4c10)) u_p6_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g2_o5), .o6(u_p6_g2_o6));
`endif
  wire u_p6_g3_o5, u_p6_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h009f6380bc409839)) u_p6_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g3_o5), .O6(u_p6_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h009f6380bc409839)) u_p6_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g3_o5), .o6(u_p6_g3_o6));
`endif
  wire u_p6_g4_o5, u_p6_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4611a3b48962580b)) u_p6_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g4_o5), .O6(u_p6_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h4611a3b48962580b)) u_p6_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g4_o5), .o6(u_p6_g4_o6));
`endif
  wire u_p6_g5_o5, u_p6_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4ad59f25152840d8)) u_p6_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g5_o5), .O6(u_p6_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h4ad59f25152840d8)) u_p6_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g5_o5), .o6(u_p6_g5_o6));
`endif
  wire u_p6_g6_o5, u_p6_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h251e0a30c261b54f)) u_p6_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g6_o5), .O6(u_p6_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h251e0a30c261b54f)) u_p6_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g6_o5), .o6(u_p6_g6_o6));
`endif
  wire u_p6_g7_o5, u_p6_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hec408829011271d6)) u_p6_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g7_o5), .O6(u_p6_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'hec408829011271d6)) u_p6_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g7_o5), .o6(u_p6_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[6] = u_p6_g0_o5; lane_o6[6] = u_p6_g0_o6; end
      3'd1: begin lane_o5[6] = u_p6_g1_o5; lane_o6[6] = u_p6_g1_o6; end
      3'd2: begin lane_o5[6] = u_p6_g2_o5; lane_o6[6] = u_p6_g2_o6; end
      3'd3: begin lane_o5[6] = u_p6_g3_o5; lane_o6[6] = u_p6_g3_o6; end
      3'd4: begin lane_o5[6] = u_p6_g4_o5; lane_o6[6] = u_p6_g4_o6; end
      3'd5: begin lane_o5[6] = u_p6_g5_o5; lane_o6[6] = u_p6_g5_o6; end
      3'd6: begin lane_o5[6] = u_p6_g6_o5; lane_o6[6] = u_p6_g6_o6; end
      3'd7: begin lane_o5[6] = u_p6_g7_o5; lane_o6[6] = u_p6_g7_o6; end
      default: begin lane_o5[6] = 1'b0; lane_o6[6] = 1'b0; end
    endcase
  end
  wire u_p7_g0_o5, u_p7_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd44ec1082a9032b2)) u_p7_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g0_o5), .O6(u_p7_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hd44ec1082a9032b2)) u_p7_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g0_o5), .o6(u_p7_g0_o6));
`endif
  wire u_p7_g1_o5, u_p7_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf13a804a0ac475b1)) u_p7_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g1_o5), .O6(u_p7_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hf13a804a0ac475b1)) u_p7_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g1_o5), .o6(u_p7_g1_o6));
`endif
  wire u_p7_g2_o5, u_p7_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4a0346452578a91a)) u_p7_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g2_o5), .O6(u_p7_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h4a0346452578a91a)) u_p7_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g2_o5), .o6(u_p7_g2_o6));
`endif
  wire u_p7_g3_o5, u_p7_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h805c55d63381aa29)) u_p7_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g3_o5), .O6(u_p7_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h805c55d63381aa29)) u_p7_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g3_o5), .o6(u_p7_g3_o6));
`endif
  wire u_p7_g4_o5, u_p7_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'haa42505000112485)) u_p7_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g4_o5), .O6(u_p7_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'haa42505000112485)) u_p7_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g4_o5), .o6(u_p7_g4_o6));
`endif
  wire u_p7_g5_o5, u_p7_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h142c2a4882c29124)) u_p7_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g5_o5), .O6(u_p7_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h142c2a4882c29124)) u_p7_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g5_o5), .o6(u_p7_g5_o6));
`endif
  wire u_p7_g6_o5, u_p7_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd224b1e029c34800)) u_p7_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g6_o5), .O6(u_p7_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'hd224b1e029c34800)) u_p7_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g6_o5), .o6(u_p7_g6_o6));
`endif
  wire u_p7_g7_o5, u_p7_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02110300ac848429)) u_p7_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g7_o5), .O6(u_p7_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h02110300ac848429)) u_p7_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g7_o5), .o6(u_p7_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[7] = u_p7_g0_o5; lane_o6[7] = u_p7_g0_o6; end
      3'd1: begin lane_o5[7] = u_p7_g1_o5; lane_o6[7] = u_p7_g1_o6; end
      3'd2: begin lane_o5[7] = u_p7_g2_o5; lane_o6[7] = u_p7_g2_o6; end
      3'd3: begin lane_o5[7] = u_p7_g3_o5; lane_o6[7] = u_p7_g3_o6; end
      3'd4: begin lane_o5[7] = u_p7_g4_o5; lane_o6[7] = u_p7_g4_o6; end
      3'd5: begin lane_o5[7] = u_p7_g5_o5; lane_o6[7] = u_p7_g5_o6; end
      3'd6: begin lane_o5[7] = u_p7_g6_o5; lane_o6[7] = u_p7_g6_o6; end
      3'd7: begin lane_o5[7] = u_p7_g7_o5; lane_o6[7] = u_p7_g7_o6; end
      default: begin lane_o5[7] = 1'b0; lane_o6[7] = 1'b0; end
    endcase
  end
  wire u_p8_g0_o5, u_p8_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha09600964d006c01)) u_p8_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g0_o5), .O6(u_p8_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha09600964d006c01)) u_p8_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g0_o5), .o6(u_p8_g0_o6));
`endif
  wire u_p8_g1_o5, u_p8_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h050aa3360ac44801)) u_p8_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g1_o5), .O6(u_p8_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h050aa3360ac44801)) u_p8_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g1_o5), .o6(u_p8_g1_o6));
`endif
  wire u_p8_g2_o5, u_p8_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1e0e2701a1500008)) u_p8_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g2_o5), .O6(u_p8_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h1e0e2701a1500008)) u_p8_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g2_o5), .o6(u_p8_g2_o6));
`endif
  wire u_p8_g3_o5, u_p8_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h43940908b4284471)) u_p8_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g3_o5), .O6(u_p8_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h43940908b4284471)) u_p8_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g3_o5), .o6(u_p8_g3_o6));
`endif
  wire u_p8_g4_o5, u_p8_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h09956008b0400004)) u_p8_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g4_o5), .O6(u_p8_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h09956008b0400004)) u_p8_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g4_o5), .o6(u_p8_g4_o6));
`endif
  wire u_p8_g5_o5, u_p8_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0400000808042202)) u_p8_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g5_o5), .O6(u_p8_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0400000808042202)) u_p8_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g5_o5), .o6(u_p8_g5_o6));
`endif
  wire u_p8_g6_o5, u_p8_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0cc34008820401d4)) u_p8_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g6_o5), .O6(u_p8_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0cc34008820401d4)) u_p8_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g6_o5), .o6(u_p8_g6_o6));
`endif
  wire u_p8_g7_o5, u_p8_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8180881128600182)) u_p8_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g7_o5), .O6(u_p8_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h8180881128600182)) u_p8_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g7_o5), .o6(u_p8_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[8] = u_p8_g0_o5; lane_o6[8] = u_p8_g0_o6; end
      3'd1: begin lane_o5[8] = u_p8_g1_o5; lane_o6[8] = u_p8_g1_o6; end
      3'd2: begin lane_o5[8] = u_p8_g2_o5; lane_o6[8] = u_p8_g2_o6; end
      3'd3: begin lane_o5[8] = u_p8_g3_o5; lane_o6[8] = u_p8_g3_o6; end
      3'd4: begin lane_o5[8] = u_p8_g4_o5; lane_o6[8] = u_p8_g4_o6; end
      3'd5: begin lane_o5[8] = u_p8_g5_o5; lane_o6[8] = u_p8_g5_o6; end
      3'd6: begin lane_o5[8] = u_p8_g6_o5; lane_o6[8] = u_p8_g6_o6; end
      3'd7: begin lane_o5[8] = u_p8_g7_o5; lane_o6[8] = u_p8_g7_o6; end
      default: begin lane_o5[8] = 1'b0; lane_o6[8] = 1'b0; end
    endcase
  end
  wire u_p9_g0_o5, u_p9_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1b9020848407d01a)) u_p9_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g0_o5), .O6(u_p9_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h1b9020848407d01a)) u_p9_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g0_o5), .o6(u_p9_g0_o6));
`endif
  wire u_p9_g1_o5, u_p9_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h82c0617455188282)) u_p9_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g1_o5), .O6(u_p9_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h82c0617455188282)) u_p9_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g1_o5), .o6(u_p9_g1_o6));
`endif
  wire u_p9_g2_o5, u_p9_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h21be500ada00a351)) u_p9_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g2_o5), .O6(u_p9_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h21be500ada00a351)) u_p9_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g2_o5), .o6(u_p9_g2_o6));
`endif
  wire u_p9_g3_o5, u_p9_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb02c882740930188)) u_p9_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g3_o5), .O6(u_p9_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hb02c882740930188)) u_p9_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g3_o5), .o6(u_p9_g3_o6));
`endif
  wire u_p9_g4_o5, u_p9_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h840211101a0466e2)) u_p9_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g4_o5), .O6(u_p9_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h840211101a0466e2)) u_p9_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g4_o5), .o6(u_p9_g4_o6));
`endif
  wire u_p9_g5_o5, u_p9_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7430000202422af8)) u_p9_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g5_o5), .O6(u_p9_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h7430000202422af8)) u_p9_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g5_o5), .o6(u_p9_g5_o6));
`endif
  wire u_p9_g6_o5, u_p9_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hca09ca0b05b40090)) u_p9_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g6_o5), .O6(u_p9_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'hca09ca0b05b40090)) u_p9_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g6_o5), .o6(u_p9_g6_o6));
`endif
  wire u_p9_g7_o5, u_p9_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h52626400080c1b2e)) u_p9_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g7_o5), .O6(u_p9_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h52626400080c1b2e)) u_p9_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g7_o5), .o6(u_p9_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[9] = u_p9_g0_o5; lane_o6[9] = u_p9_g0_o6; end
      3'd1: begin lane_o5[9] = u_p9_g1_o5; lane_o6[9] = u_p9_g1_o6; end
      3'd2: begin lane_o5[9] = u_p9_g2_o5; lane_o6[9] = u_p9_g2_o6; end
      3'd3: begin lane_o5[9] = u_p9_g3_o5; lane_o6[9] = u_p9_g3_o6; end
      3'd4: begin lane_o5[9] = u_p9_g4_o5; lane_o6[9] = u_p9_g4_o6; end
      3'd5: begin lane_o5[9] = u_p9_g5_o5; lane_o6[9] = u_p9_g5_o6; end
      3'd6: begin lane_o5[9] = u_p9_g6_o5; lane_o6[9] = u_p9_g6_o6; end
      3'd7: begin lane_o5[9] = u_p9_g7_o5; lane_o6[9] = u_p9_g7_o6; end
      default: begin lane_o5[9] = 1'b0; lane_o6[9] = 1'b0; end
    endcase
  end
  wire u_p10_g0_o5, u_p10_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb1008e00041f4188)) u_p10_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g0_o5), .O6(u_p10_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hb1008e00041f4188)) u_p10_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g0_o5), .o6(u_p10_g0_o6));
`endif
  wire u_p10_g1_o5, u_p10_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h848220901114882a)) u_p10_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g1_o5), .O6(u_p10_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h848220901114882a)) u_p10_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g1_o5), .o6(u_p10_g1_o6));
`endif
  wire u_p10_g2_o5, u_p10_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0064015e4208a8a0)) u_p10_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g2_o5), .O6(u_p10_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0064015e4208a8a0)) u_p10_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g2_o5), .o6(u_p10_g2_o6));
`endif
  wire u_p10_g3_o5, u_p10_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01014016e0488481)) u_p10_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g3_o5), .O6(u_p10_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h01014016e0488481)) u_p10_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g3_o5), .o6(u_p10_g3_o6));
`endif
  wire u_p10_g4_o5, u_p10_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10044450023b3000)) u_p10_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g4_o5), .O6(u_p10_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h10044450023b3000)) u_p10_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g4_o5), .o6(u_p10_g4_o6));
`endif
  wire u_p10_g5_o5, u_p10_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h31239ac04e000506)) u_p10_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g5_o5), .O6(u_p10_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h31239ac04e000506)) u_p10_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g5_o5), .o6(u_p10_g5_o6));
`endif
  wire u_p10_g6_o5, u_p10_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h930026a560abc808)) u_p10_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g6_o5), .O6(u_p10_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h930026a560abc808)) u_p10_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g6_o5), .o6(u_p10_g6_o6));
`endif
  wire u_p10_g7_o5, u_p10_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h05a01903b04266c8)) u_p10_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g7_o5), .O6(u_p10_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h05a01903b04266c8)) u_p10_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g7_o5), .o6(u_p10_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[10] = u_p10_g0_o5; lane_o6[10] = u_p10_g0_o6; end
      3'd1: begin lane_o5[10] = u_p10_g1_o5; lane_o6[10] = u_p10_g1_o6; end
      3'd2: begin lane_o5[10] = u_p10_g2_o5; lane_o6[10] = u_p10_g2_o6; end
      3'd3: begin lane_o5[10] = u_p10_g3_o5; lane_o6[10] = u_p10_g3_o6; end
      3'd4: begin lane_o5[10] = u_p10_g4_o5; lane_o6[10] = u_p10_g4_o6; end
      3'd5: begin lane_o5[10] = u_p10_g5_o5; lane_o6[10] = u_p10_g5_o6; end
      3'd6: begin lane_o5[10] = u_p10_g6_o5; lane_o6[10] = u_p10_g6_o6; end
      3'd7: begin lane_o5[10] = u_p10_g7_o5; lane_o6[10] = u_p10_g7_o6; end
      default: begin lane_o5[10] = 1'b0; lane_o6[10] = 1'b0; end
    endcase
  end
  wire u_p11_g0_o5, u_p11_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h044b4889a1203260)) u_p11_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g0_o5), .O6(u_p11_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h044b4889a1203260)) u_p11_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g0_o5), .o6(u_p11_g0_o6));
`endif
  wire u_p11_g1_o5, u_p11_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5114840208032230)) u_p11_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g1_o5), .O6(u_p11_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h5114840208032230)) u_p11_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g1_o5), .o6(u_p11_g1_o6));
`endif
  wire u_p11_g2_o5, u_p11_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4801680130061192)) u_p11_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g2_o5), .O6(u_p11_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h4801680130061192)) u_p11_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g2_o5), .o6(u_p11_g2_o6));
`endif
  wire u_p11_g3_o5, u_p11_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf45214c1008d2928)) u_p11_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g3_o5), .O6(u_p11_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hf45214c1008d2928)) u_p11_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g3_o5), .o6(u_p11_g3_o6));
`endif
  wire u_p11_g4_o5, u_p11_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3210004204004ea0)) u_p11_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g4_o5), .O6(u_p11_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h3210004204004ea0)) u_p11_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g4_o5), .o6(u_p11_g4_o6));
`endif
  wire u_p11_g5_o5, u_p11_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a50a2143000040a)) u_p11_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g5_o5), .O6(u_p11_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a50a2143000040a)) u_p11_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g5_o5), .o6(u_p11_g5_o6));
`endif
  wire u_p11_g6_o5, u_p11_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2416032480c00080)) u_p11_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g6_o5), .O6(u_p11_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h2416032480c00080)) u_p11_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g6_o5), .o6(u_p11_g6_o6));
`endif
  wire u_p11_g7_o5, u_p11_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h208c032101020092)) u_p11_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g7_o5), .O6(u_p11_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h208c032101020092)) u_p11_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g7_o5), .o6(u_p11_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[11] = u_p11_g0_o5; lane_o6[11] = u_p11_g0_o6; end
      3'd1: begin lane_o5[11] = u_p11_g1_o5; lane_o6[11] = u_p11_g1_o6; end
      3'd2: begin lane_o5[11] = u_p11_g2_o5; lane_o6[11] = u_p11_g2_o6; end
      3'd3: begin lane_o5[11] = u_p11_g3_o5; lane_o6[11] = u_p11_g3_o6; end
      3'd4: begin lane_o5[11] = u_p11_g4_o5; lane_o6[11] = u_p11_g4_o6; end
      3'd5: begin lane_o5[11] = u_p11_g5_o5; lane_o6[11] = u_p11_g5_o6; end
      3'd6: begin lane_o5[11] = u_p11_g6_o5; lane_o6[11] = u_p11_g6_o6; end
      3'd7: begin lane_o5[11] = u_p11_g7_o5; lane_o6[11] = u_p11_g7_o6; end
      default: begin lane_o5[11] = 1'b0; lane_o6[11] = 1'b0; end
    endcase
  end
  wire u_p12_g0_o5, u_p12_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h38002b0004004499)) u_p12_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g0_o5), .O6(u_p12_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h38002b0004004499)) u_p12_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g0_o5), .o6(u_p12_g0_o6));
`endif
  wire u_p12_g1_o5, u_p12_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0680201030111d0a)) u_p12_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g1_o5), .O6(u_p12_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0680201030111d0a)) u_p12_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g1_o5), .o6(u_p12_g1_o6));
`endif
  wire u_p12_g2_o5, u_p12_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00260003c3002100)) u_p12_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g2_o5), .O6(u_p12_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h00260003c3002100)) u_p12_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g2_o5), .o6(u_p12_g2_o6));
`endif
  wire u_p12_g3_o5, u_p12_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h14006804804480e0)) u_p12_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g3_o5), .O6(u_p12_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h14006804804480e0)) u_p12_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g3_o5), .o6(u_p12_g3_o6));
`endif
  wire u_p12_g4_o5, u_p12_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc244045405a11b81)) u_p12_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g4_o5), .O6(u_p12_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'hc244045405a11b81)) u_p12_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g4_o5), .o6(u_p12_g4_o6));
`endif
  wire u_p12_g5_o5, u_p12_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h08844141f402321a)) u_p12_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g5_o5), .O6(u_p12_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h08844141f402321a)) u_p12_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g5_o5), .o6(u_p12_g5_o6));
`endif
  wire u_p12_g6_o5, u_p12_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd00001802082185a)) u_p12_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g6_o5), .O6(u_p12_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'hd00001802082185a)) u_p12_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g6_o5), .o6(u_p12_g6_o6));
`endif
  wire u_p12_g7_o5, u_p12_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h414200c106200a10)) u_p12_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g7_o5), .O6(u_p12_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h414200c106200a10)) u_p12_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g7_o5), .o6(u_p12_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[12] = u_p12_g0_o5; lane_o6[12] = u_p12_g0_o6; end
      3'd1: begin lane_o5[12] = u_p12_g1_o5; lane_o6[12] = u_p12_g1_o6; end
      3'd2: begin lane_o5[12] = u_p12_g2_o5; lane_o6[12] = u_p12_g2_o6; end
      3'd3: begin lane_o5[12] = u_p12_g3_o5; lane_o6[12] = u_p12_g3_o6; end
      3'd4: begin lane_o5[12] = u_p12_g4_o5; lane_o6[12] = u_p12_g4_o6; end
      3'd5: begin lane_o5[12] = u_p12_g5_o5; lane_o6[12] = u_p12_g5_o6; end
      3'd6: begin lane_o5[12] = u_p12_g6_o5; lane_o6[12] = u_p12_g6_o6; end
      3'd7: begin lane_o5[12] = u_p12_g7_o5; lane_o6[12] = u_p12_g7_o6; end
      default: begin lane_o5[12] = 1'b0; lane_o6[12] = 1'b0; end
    endcase
  end
  wire u_p13_g0_o5, u_p13_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2004242014494101)) u_p13_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g0_o5), .O6(u_p13_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h2004242014494101)) u_p13_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g0_o5), .o6(u_p13_g0_o6));
`endif
  wire u_p13_g1_o5, u_p13_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000200000b01002)) u_p13_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g1_o5), .O6(u_p13_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000200000b01002)) u_p13_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g1_o5), .o6(u_p13_g1_o6));
`endif
  wire u_p13_g2_o5, u_p13_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12a301d088002009)) u_p13_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g2_o5), .O6(u_p13_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h12a301d088002009)) u_p13_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g2_o5), .o6(u_p13_g2_o6));
`endif
  wire u_p13_g3_o5, u_p13_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0004890012020081)) u_p13_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g3_o5), .O6(u_p13_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0004890012020081)) u_p13_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g3_o5), .o6(u_p13_g3_o6));
`endif
  wire u_p13_g4_o5, u_p13_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h34c442408208910c)) u_p13_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g4_o5), .O6(u_p13_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h34c442408208910c)) u_p13_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g4_o5), .o6(u_p13_g4_o6));
`endif
  wire u_p13_g5_o5, u_p13_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h24022e894a254120)) u_p13_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g5_o5), .O6(u_p13_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h24022e894a254120)) u_p13_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g5_o5), .o6(u_p13_g5_o6));
`endif
  wire u_p13_g6_o5, u_p13_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h858014740066a00b)) u_p13_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g6_o5), .O6(u_p13_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h858014740066a00b)) u_p13_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g6_o5), .o6(u_p13_g6_o6));
`endif
  wire u_p13_g7_o5, u_p13_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h08314a07d14a04e8)) u_p13_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g7_o5), .O6(u_p13_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h08314a07d14a04e8)) u_p13_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g7_o5), .o6(u_p13_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[13] = u_p13_g0_o5; lane_o6[13] = u_p13_g0_o6; end
      3'd1: begin lane_o5[13] = u_p13_g1_o5; lane_o6[13] = u_p13_g1_o6; end
      3'd2: begin lane_o5[13] = u_p13_g2_o5; lane_o6[13] = u_p13_g2_o6; end
      3'd3: begin lane_o5[13] = u_p13_g3_o5; lane_o6[13] = u_p13_g3_o6; end
      3'd4: begin lane_o5[13] = u_p13_g4_o5; lane_o6[13] = u_p13_g4_o6; end
      3'd5: begin lane_o5[13] = u_p13_g5_o5; lane_o6[13] = u_p13_g5_o6; end
      3'd6: begin lane_o5[13] = u_p13_g6_o5; lane_o6[13] = u_p13_g6_o6; end
      3'd7: begin lane_o5[13] = u_p13_g7_o5; lane_o6[13] = u_p13_g7_o6; end
      default: begin lane_o5[13] = 1'b0; lane_o6[13] = 1'b0; end
    endcase
  end
  wire u_p14_g0_o5, u_p14_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h58406820a03511d6)) u_p14_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g0_o5), .O6(u_p14_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h58406820a03511d6)) u_p14_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g0_o5), .o6(u_p14_g0_o6));
`endif
  wire u_p14_g1_o5, u_p14_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0384c840a430172e)) u_p14_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g1_o5), .O6(u_p14_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0384c840a430172e)) u_p14_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g1_o5), .o6(u_p14_g1_o6));
`endif
  wire u_p14_g2_o5, u_p14_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h40b080d834062501)) u_p14_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g2_o5), .O6(u_p14_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h40b080d834062501)) u_p14_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g2_o5), .o6(u_p14_g2_o6));
`endif
  wire u_p14_g3_o5, u_p14_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb46356e10b84010e)) u_p14_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g3_o5), .O6(u_p14_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hb46356e10b84010e)) u_p14_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g3_o5), .o6(u_p14_g3_o6));
`endif
  wire u_p14_g4_o5, u_p14_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he00406440808d800)) u_p14_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g4_o5), .O6(u_p14_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'he00406440808d800)) u_p14_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g4_o5), .o6(u_p14_g4_o6));
`endif
  wire u_p14_g5_o5, u_p14_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3165900006000603)) u_p14_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g5_o5), .O6(u_p14_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h3165900006000603)) u_p14_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g5_o5), .o6(u_p14_g5_o6));
`endif
  wire u_p14_g6_o5, u_p14_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9b01060304aaa018)) u_p14_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g6_o5), .O6(u_p14_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h9b01060304aaa018)) u_p14_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g6_o5), .o6(u_p14_g6_o6));
`endif
  wire u_p14_g7_o5, u_p14_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h84239011320404a0)) u_p14_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g7_o5), .O6(u_p14_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h84239011320404a0)) u_p14_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g7_o5), .o6(u_p14_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[14] = u_p14_g0_o5; lane_o6[14] = u_p14_g0_o6; end
      3'd1: begin lane_o5[14] = u_p14_g1_o5; lane_o6[14] = u_p14_g1_o6; end
      3'd2: begin lane_o5[14] = u_p14_g2_o5; lane_o6[14] = u_p14_g2_o6; end
      3'd3: begin lane_o5[14] = u_p14_g3_o5; lane_o6[14] = u_p14_g3_o6; end
      3'd4: begin lane_o5[14] = u_p14_g4_o5; lane_o6[14] = u_p14_g4_o6; end
      3'd5: begin lane_o5[14] = u_p14_g5_o5; lane_o6[14] = u_p14_g5_o6; end
      3'd6: begin lane_o5[14] = u_p14_g6_o5; lane_o6[14] = u_p14_g6_o6; end
      3'd7: begin lane_o5[14] = u_p14_g7_o5; lane_o6[14] = u_p14_g7_o6; end
      default: begin lane_o5[14] = 1'b0; lane_o6[14] = 1'b0; end
    endcase
  end
  wire u_p15_g0_o5, u_p15_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1413010028209452)) u_p15_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g0_o5), .O6(u_p15_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h1413010028209452)) u_p15_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g0_o5), .o6(u_p15_g0_o6));
`endif
  wire u_p15_g1_o5, u_p15_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h61e0900f080a2ad0)) u_p15_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g1_o5), .O6(u_p15_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h61e0900f080a2ad0)) u_p15_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g1_o5), .o6(u_p15_g1_o6));
`endif
  wire u_p15_g2_o5, u_p15_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c00420113a601d4)) u_p15_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g2_o5), .O6(u_p15_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c00420113a601d4)) u_p15_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g2_o5), .o6(u_p15_g2_o6));
`endif
  wire u_p15_g3_o5, u_p15_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf1220001001d0b82)) u_p15_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g3_o5), .O6(u_p15_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hf1220001001d0b82)) u_p15_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g3_o5), .o6(u_p15_g3_o6));
`endif
  wire u_p15_g4_o5, u_p15_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2014808004005030)) u_p15_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g4_o5), .O6(u_p15_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h2014808004005030)) u_p15_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g4_o5), .o6(u_p15_g4_o6));
`endif
  wire u_p15_g5_o5, u_p15_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1186a03040000401)) u_p15_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g5_o5), .O6(u_p15_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h1186a03040000401)) u_p15_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g5_o5), .o6(u_p15_g5_o6));
`endif
  wire u_p15_g6_o5, u_p15_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2501040200c81910)) u_p15_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g6_o5), .O6(u_p15_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h2501040200c81910)) u_p15_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g6_o5), .o6(u_p15_g6_o6));
`endif
  wire u_p15_g7_o5, u_p15_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0708910128634480)) u_p15_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g7_o5), .O6(u_p15_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0708910128634480)) u_p15_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g7_o5), .o6(u_p15_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[15] = u_p15_g0_o5; lane_o6[15] = u_p15_g0_o6; end
      3'd1: begin lane_o5[15] = u_p15_g1_o5; lane_o6[15] = u_p15_g1_o6; end
      3'd2: begin lane_o5[15] = u_p15_g2_o5; lane_o6[15] = u_p15_g2_o6; end
      3'd3: begin lane_o5[15] = u_p15_g3_o5; lane_o6[15] = u_p15_g3_o6; end
      3'd4: begin lane_o5[15] = u_p15_g4_o5; lane_o6[15] = u_p15_g4_o6; end
      3'd5: begin lane_o5[15] = u_p15_g5_o5; lane_o6[15] = u_p15_g5_o6; end
      3'd6: begin lane_o5[15] = u_p15_g6_o5; lane_o6[15] = u_p15_g6_o6; end
      3'd7: begin lane_o5[15] = u_p15_g7_o5; lane_o6[15] = u_p15_g7_o6; end
      default: begin lane_o5[15] = 1'b0; lane_o6[15] = 1'b0; end
    endcase
  end
  wire u_p16_g0_o5, u_p16_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0491b3f2996c4c0d)) u_p16_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g0_o5), .O6(u_p16_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0491b3f2996c4c0d)) u_p16_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g0_o5), .o6(u_p16_g0_o6));
`endif
  wire u_p16_g1_o5, u_p16_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0455bf33f02a404c)) u_p16_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g1_o5), .O6(u_p16_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0455bf33f02a404c)) u_p16_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g1_o5), .o6(u_p16_g1_o6));
`endif
  wire u_p16_g2_o5, u_p16_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3c9aab3dc3014442)) u_p16_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g2_o5), .O6(u_p16_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h3c9aab3dc3014442)) u_p16_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g2_o5), .o6(u_p16_g2_o6));
`endif
  wire u_p16_g3_o5, u_p16_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h72238a29881c75d6)) u_p16_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g3_o5), .O6(u_p16_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h72238a29881c75d6)) u_p16_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g3_o5), .o6(u_p16_g3_o6));
`endif
  wire u_p16_g4_o5, u_p16_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb84af80b02950320)) u_p16_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g4_o5), .O6(u_p16_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'hb84af80b02950320)) u_p16_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g4_o5), .o6(u_p16_g4_o6));
`endif
  wire u_p16_g5_o5, u_p16_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h310e2aa886d0d505)) u_p16_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g5_o5), .O6(u_p16_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h310e2aa886d0d505)) u_p16_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g5_o5), .o6(u_p16_g5_o6));
`endif
  wire u_p16_g6_o5, u_p16_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd226b5e62dd80809)) u_p16_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g6_o5), .O6(u_p16_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'hd226b5e62dd80809)) u_p16_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g6_o5), .o6(u_p16_g6_o6));
`endif
  wire u_p16_g7_o5, u_p16_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h001d27c2f5228809)) u_p16_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g7_o5), .O6(u_p16_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h001d27c2f5228809)) u_p16_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g7_o5), .o6(u_p16_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[16] = u_p16_g0_o5; lane_o6[16] = u_p16_g0_o6; end
      3'd1: begin lane_o5[16] = u_p16_g1_o5; lane_o6[16] = u_p16_g1_o6; end
      3'd2: begin lane_o5[16] = u_p16_g2_o5; lane_o6[16] = u_p16_g2_o6; end
      3'd3: begin lane_o5[16] = u_p16_g3_o5; lane_o6[16] = u_p16_g3_o6; end
      3'd4: begin lane_o5[16] = u_p16_g4_o5; lane_o6[16] = u_p16_g4_o6; end
      3'd5: begin lane_o5[16] = u_p16_g5_o5; lane_o6[16] = u_p16_g5_o6; end
      3'd6: begin lane_o5[16] = u_p16_g6_o5; lane_o6[16] = u_p16_g6_o6; end
      3'd7: begin lane_o5[16] = u_p16_g7_o5; lane_o6[16] = u_p16_g7_o6; end
      default: begin lane_o5[16] = 1'b0; lane_o6[16] = 1'b0; end
    endcase
  end
  wire u_p17_g0_o5, u_p17_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0f81b2f2d06e4d0d)) u_p17_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g0_o5), .O6(u_p17_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0f81b2f2d06e4d0d)) u_p17_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g0_o5), .o6(u_p17_g0_o6));
`endif
  wire u_p17_g1_o5, u_p17_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0294ff33fd2b004c)) u_p17_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g1_o5), .O6(u_p17_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0294ff33fd2b004c)) u_p17_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g1_o5), .o6(u_p17_g1_o6));
`endif
  wire u_p17_g2_o5, u_p17_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3ddaa9b8c2054643)) u_p17_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g2_o5), .O6(u_p17_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h3ddaa9b8c2054643)) u_p17_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g2_o5), .o6(u_p17_g2_o6));
`endif
  wire u_p17_g3_o5, u_p17_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h73638a298c9c74d6)) u_p17_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g3_o5), .O6(u_p17_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h73638a298c9c74d6)) u_p17_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g3_o5), .o6(u_p17_g3_o6));
`endif
  wire u_p17_g4_o5, u_p17_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd9405c09021120b0)) u_p17_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g4_o5), .O6(u_p17_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'hd9405c09021120b0)) u_p17_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g4_o5), .o6(u_p17_g4_o6));
`endif
  wire u_p17_g5_o5, u_p17_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h112820d846518927)) u_p17_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g5_o5), .O6(u_p17_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h112820d846518927)) u_p17_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g5_o5), .o6(u_p17_g5_o6));
`endif
  wire u_p17_g6_o5, u_p17_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc2616446359a0a38)) u_p17_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g6_o5), .O6(u_p17_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'hc2616446359a0a38)) u_p17_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g6_o5), .o6(u_p17_g6_o6));
`endif
  wire u_p17_g7_o5, u_p17_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0cdc34d6f3228a29)) u_p17_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g7_o5), .O6(u_p17_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0cdc34d6f3228a29)) u_p17_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g7_o5), .o6(u_p17_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[17] = u_p17_g0_o5; lane_o6[17] = u_p17_g0_o6; end
      3'd1: begin lane_o5[17] = u_p17_g1_o5; lane_o6[17] = u_p17_g1_o6; end
      3'd2: begin lane_o5[17] = u_p17_g2_o5; lane_o6[17] = u_p17_g2_o6; end
      3'd3: begin lane_o5[17] = u_p17_g3_o5; lane_o6[17] = u_p17_g3_o6; end
      3'd4: begin lane_o5[17] = u_p17_g4_o5; lane_o6[17] = u_p17_g4_o6; end
      3'd5: begin lane_o5[17] = u_p17_g5_o5; lane_o6[17] = u_p17_g5_o6; end
      3'd6: begin lane_o5[17] = u_p17_g6_o5; lane_o6[17] = u_p17_g6_o6; end
      3'd7: begin lane_o5[17] = u_p17_g7_o5; lane_o6[17] = u_p17_g7_o6; end
      default: begin lane_o5[17] = 1'b0; lane_o6[17] = 1'b0; end
    endcase
  end
  wire u_p18_g0_o5, u_p18_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha16c594e1c9122a1)) u_p18_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g0_o5), .O6(u_p18_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha16c594e1c9122a1)) u_p18_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g0_o5), .o6(u_p18_g0_o6));
`endif
  wire u_p18_g1_o5, u_p18_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h302a284806d495b7)) u_p18_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g1_o5), .O6(u_p18_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h302a284806d495b7)) u_p18_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g1_o5), .o6(u_p18_g1_o6));
`endif
  wire u_p18_g2_o5, u_p18_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd244f5c424930a38)) u_p18_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g2_o5), .O6(u_p18_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'hd244f5c424930a38)) u_p18_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g2_o5), .o6(u_p18_g2_o6));
`endif
  wire u_p18_g3_o5, u_p18_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h005c05d67f03ca09)) u_p18_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g3_o5), .O6(u_p18_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h005c05d67f03ca09)) u_p18_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g3_o5), .o6(u_p18_g3_o6));
`endif
  wire u_p18_g4_o5, u_p18_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8364800c248032b2)) u_p18_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g4_o5), .O6(u_p18_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h8364800c248032b2)) u_p18_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g4_o5), .o6(u_p18_g4_o6));
`endif
  wire u_p18_g5_o5, u_p18_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc2c200480c14aab0)) u_p18_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g5_o5), .O6(u_p18_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hc2c200480c14aab0)) u_p18_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g5_o5), .o6(u_p18_g5_o6));
`endif
  wire u_p18_g6_o5, u_p18_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4821040604180128)) u_p18_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g6_o5), .O6(u_p18_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h4821040604180128)) u_p18_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g6_o5), .o6(u_p18_g6_o6));
`endif
  wire u_p18_g7_o5, u_p18_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0010705404050a28)) u_p18_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g7_o5), .O6(u_p18_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0010705404050a28)) u_p18_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g7_o5), .o6(u_p18_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[18] = u_p18_g0_o5; lane_o6[18] = u_p18_g0_o6; end
      3'd1: begin lane_o5[18] = u_p18_g1_o5; lane_o6[18] = u_p18_g1_o6; end
      3'd2: begin lane_o5[18] = u_p18_g2_o5; lane_o6[18] = u_p18_g2_o6; end
      3'd3: begin lane_o5[18] = u_p18_g3_o5; lane_o6[18] = u_p18_g3_o6; end
      3'd4: begin lane_o5[18] = u_p18_g4_o5; lane_o6[18] = u_p18_g4_o6; end
      3'd5: begin lane_o5[18] = u_p18_g5_o5; lane_o6[18] = u_p18_g5_o6; end
      3'd6: begin lane_o5[18] = u_p18_g6_o5; lane_o6[18] = u_p18_g6_o6; end
      3'd7: begin lane_o5[18] = u_p18_g7_o5; lane_o6[18] = u_p18_g7_o6; end
      default: begin lane_o5[18] = 1'b0; lane_o6[18] = 1'b0; end
    endcase
  end
  wire u_p19_g0_o5, u_p19_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hab6c400c049122b2)) u_p19_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g0_o5), .O6(u_p19_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hab6c400c049122b2)) u_p19_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g0_o5), .o6(u_p19_g0_o6));
`endif
  wire u_p19_g1_o5, u_p19_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb10a40480ed597a7)) u_p19_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g1_o5), .O6(u_p19_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hb10a40480ed597a7)) u_p19_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g1_o5), .o6(u_p19_g1_o6));
`endif
  wire u_p19_g2_o5, u_p19_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h520374c425108b18)) u_p19_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g2_o5), .O6(u_p19_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h520374c425108b18)) u_p19_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g2_o5), .o6(u_p19_g2_o6));
`endif
  wire u_p19_g3_o5, u_p19_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h801c07467780c829)) u_p19_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g3_o5), .O6(u_p19_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h801c07467780c829)) u_p19_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g3_o5), .o6(u_p19_g3_o6));
`endif
  wire u_p19_g4_o5, u_p19_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h469022b6886cc948)) u_p19_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g4_o5), .O6(u_p19_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h469022b6886cc948)) u_p19_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g4_o5), .o6(u_p19_g4_o6));
`endif
  wire u_p19_g5_o5, u_p19_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4ac51f253128004a)) u_p19_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g5_o5), .O6(u_p19_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h4ac51f253128004a)) u_p19_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g5_o5), .o6(u_p19_g5_o6));
`endif
  wire u_p19_g6_o5, u_p19_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2d580a0842237447)) u_p19_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g6_o5), .O6(u_p19_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h2d580a0842237447)) u_p19_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g6_o5), .o6(u_p19_g6_o6));
`endif
  wire u_p19_g7_o5, u_p19_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6c408829001a1504)) u_p19_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g7_o5), .O6(u_p19_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h6c408829001a1504)) u_p19_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g7_o5), .o6(u_p19_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[19] = u_p19_g0_o5; lane_o6[19] = u_p19_g0_o6; end
      3'd1: begin lane_o5[19] = u_p19_g1_o5; lane_o6[19] = u_p19_g1_o6; end
      3'd2: begin lane_o5[19] = u_p19_g2_o5; lane_o6[19] = u_p19_g2_o6; end
      3'd3: begin lane_o5[19] = u_p19_g3_o5; lane_o6[19] = u_p19_g3_o6; end
      3'd4: begin lane_o5[19] = u_p19_g4_o5; lane_o6[19] = u_p19_g4_o6; end
      3'd5: begin lane_o5[19] = u_p19_g5_o5; lane_o6[19] = u_p19_g5_o6; end
      3'd6: begin lane_o5[19] = u_p19_g6_o5; lane_o6[19] = u_p19_g6_o6; end
      3'd7: begin lane_o5[19] = u_p19_g7_o5; lane_o6[19] = u_p19_g7_o6; end
      default: begin lane_o5[19] = 1'b0; lane_o6[19] = 1'b0; end
    endcase
  end
  wire u_p20_g0_o5, u_p20_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h049122f0ea6c5c0e)) u_p20_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g0_o5), .O6(u_p20_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h049122f0ea6c5c0e)) u_p20_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g0_o5), .o6(u_p20_g0_o6));
`endif
  wire u_p20_g1_o5, u_p20_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h06d49727b00a20c8)) u_p20_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g1_o5), .O6(u_p20_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h06d49727b00a20c8)) u_p20_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g1_o5), .o6(u_p20_g1_o6));
`endif
  wire u_p20_g2_o5, u_p20_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2dd00819d204b5e2)) u_p20_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g2_o5), .O6(u_p20_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h2dd00819d204b5e2)) u_p20_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g2_o5), .o6(u_p20_g2_o6));
`endif
  wire u_p20_g3_o5, u_p20_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h71628a09029c35d6)) u_p20_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g3_o5), .O6(u_p20_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h71628a09029c35d6)) u_p20_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g3_o5), .o6(u_p20_g3_o6));
`endif
  wire u_p20_g4_o5, u_p20_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2080224004178c09)) u_p20_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g4_o5), .O6(u_p20_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h2080224004178c09)) u_p20_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g4_o5), .o6(u_p20_g4_o6));
`endif
  wire u_p20_g5_o5, u_p20_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2005ab328220040c)) u_p20_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g5_o5), .O6(u_p20_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h2005ab328220040c)) u_p20_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g5_o5), .o6(u_p20_g5_o6));
`endif
  wire u_p20_g6_o5, u_p20_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h841033a002430042)) u_p20_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g6_o5), .O6(u_p20_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h841033a002430042)) u_p20_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g6_o5), .o6(u_p20_g6_o6));
`endif
  wire u_p20_g7_o5, u_p20_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00230a21810c8454)) u_p20_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g7_o5), .O6(u_p20_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h00230a21810c8454)) u_p20_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g7_o5), .o6(u_p20_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[20] = u_p20_g0_o5; lane_o6[20] = u_p20_g0_o6; end
      3'd1: begin lane_o5[20] = u_p20_g1_o5; lane_o6[20] = u_p20_g1_o6; end
      3'd2: begin lane_o5[20] = u_p20_g2_o5; lane_o6[20] = u_p20_g2_o6; end
      3'd3: begin lane_o5[20] = u_p20_g3_o5; lane_o6[20] = u_p20_g3_o6; end
      3'd4: begin lane_o5[20] = u_p20_g4_o5; lane_o6[20] = u_p20_g4_o6; end
      3'd5: begin lane_o5[20] = u_p20_g5_o5; lane_o6[20] = u_p20_g5_o6; end
      3'd6: begin lane_o5[20] = u_p20_g6_o5; lane_o6[20] = u_p20_g6_o6; end
      3'd7: begin lane_o5[20] = u_p20_g7_o5; lane_o6[20] = u_p20_g7_o6; end
      default: begin lane_o5[20] = 1'b0; lane_o6[20] = 1'b0; end
    endcase
  end
  wire u_p21_g0_o5, u_p21_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h441f418ca8a09272)) u_p21_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g0_o5), .O6(u_p21_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h441f418ca8a09272)) u_p21_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g0_o5), .o6(u_p21_g0_o6));
`endif
  wire u_p21_g1_o5, u_p21_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc3c0500e0c0da290)) u_p21_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g1_o5), .O6(u_p21_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hc3c0500e0c0da290)) u_p21_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g1_o5), .o6(u_p21_g1_o6));
`endif
  wire u_p21_g2_o5, u_p21_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2d014c018232b3d2)) u_p21_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g2_o5), .O6(u_p21_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h2d014c018232b3d2)) u_p21_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g2_o5), .o6(u_p21_g2_o6));
`endif
  wire u_p21_g3_o5, u_p21_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hec60d441019d2188)) u_p21_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g3_o5), .O6(u_p21_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hec60d441019d2188)) u_p21_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g3_o5), .o6(u_p21_g3_o6));
`endif
  wire u_p21_g4_o5, u_p21_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha0a012720052000d)) u_p21_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g4_o5), .O6(u_p21_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'ha0a012720052000d)) u_p21_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g4_o5), .o6(u_p21_g4_o6));
`endif
  wire u_p21_g5_o5, u_p21_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h240d3a108bf0050c)) u_p21_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g5_o5), .O6(u_p21_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h240d3a108bf0050c)) u_p21_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g5_o5), .o6(u_p21_g5_o6));
`endif
  wire u_p21_g6_o5, u_p21_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3600a1f0014b0401)) u_p21_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g6_o5), .O6(u_p21_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h3600a1f0014b0401)) u_p21_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g6_o5), .o6(u_p21_g6_o6));
`endif
  wire u_p21_g7_o5, u_p21_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02810300f80694c4)) u_p21_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g7_o5), .O6(u_p21_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h02810300f80694c4)) u_p21_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g7_o5), .o6(u_p21_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[21] = u_p21_g0_o5; lane_o6[21] = u_p21_g0_o6; end
      3'd1: begin lane_o5[21] = u_p21_g1_o5; lane_o6[21] = u_p21_g1_o6; end
      3'd2: begin lane_o5[21] = u_p21_g2_o5; lane_o6[21] = u_p21_g2_o6; end
      3'd3: begin lane_o5[21] = u_p21_g3_o5; lane_o6[21] = u_p21_g3_o6; end
      3'd4: begin lane_o5[21] = u_p21_g4_o5; lane_o6[21] = u_p21_g4_o6; end
      3'd5: begin lane_o5[21] = u_p21_g5_o5; lane_o6[21] = u_p21_g5_o6; end
      3'd6: begin lane_o5[21] = u_p21_g6_o5; lane_o6[21] = u_p21_g6_o6; end
      3'd7: begin lane_o5[21] = u_p21_g7_o5; lane_o6[21] = u_p21_g7_o6; end
      default: begin lane_o5[21] = 1'b0; lane_o6[21] = 1'b0; end
    endcase
  end
  wire u_p22_g0_o5, u_p22_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha964dc1a14110100)) u_p22_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g0_o5), .O6(u_p22_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha964dc1a14110100)) u_p22_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g0_o5), .o6(u_p22_g0_o6));
`endif
  wire u_p22_g1_o5, u_p22_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h380a285807f09507)) u_p22_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g1_o5), .O6(u_p22_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h380a285807f09507)) u_p22_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g1_o5), .o6(u_p22_g1_o6));
`endif
  wire u_p22_g2_o5, u_p22_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h920521d62d100a09)) u_p22_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g2_o5), .O6(u_p22_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h920521d62d100a09)) u_p22_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g2_o5), .o6(u_p22_g2_o6));
`endif
  wire u_p22_g3_o5, u_p22_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h001c31d674228001)) u_p22_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g3_o5), .O6(u_p22_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h001c31d674228001)) u_p22_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g3_o5), .o6(u_p22_g3_o6));
`endif
  wire u_p22_g4_o5, u_p22_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hea424c0004900000)) u_p22_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g4_o5), .O6(u_p22_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'hea424c0004900000)) u_p22_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g4_o5), .o6(u_p22_g4_o6));
`endif
  wire u_p22_g5_o5, u_p22_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h082c20c04650dc27)) u_p22_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g5_o5), .O6(u_p22_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h082c20c04650dc27)) u_p22_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g5_o5), .o6(u_p22_g5_o6));
`endif
  wire u_p22_g6_o5, u_p22_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd204a54425934000)) u_p22_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g6_o5), .O6(u_p22_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'hd204a54425934000)) u_p22_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g6_o5), .o6(u_p22_g6_o6));
`endif
  wire u_p22_g7_o5, u_p22_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0009018430200219)) u_p22_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g7_o5), .O6(u_p22_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0009018430200219)) u_p22_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g7_o5), .o6(u_p22_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[22] = u_p22_g0_o5; lane_o6[22] = u_p22_g0_o6; end
      3'd1: begin lane_o5[22] = u_p22_g1_o5; lane_o6[22] = u_p22_g1_o6; end
      3'd2: begin lane_o5[22] = u_p22_g2_o5; lane_o6[22] = u_p22_g2_o6; end
      3'd3: begin lane_o5[22] = u_p22_g3_o5; lane_o6[22] = u_p22_g3_o6; end
      3'd4: begin lane_o5[22] = u_p22_g4_o5; lane_o6[22] = u_p22_g4_o6; end
      3'd5: begin lane_o5[22] = u_p22_g5_o5; lane_o6[22] = u_p22_g5_o6; end
      3'd6: begin lane_o5[22] = u_p22_g6_o5; lane_o6[22] = u_p22_g6_o6; end
      3'd7: begin lane_o5[22] = u_p22_g7_o5; lane_o6[22] = u_p22_g7_o6; end
      default: begin lane_o5[22] = 1'b0; lane_o6[22] = 1'b0; end
    endcase
  end
  wire u_p23_g0_o5, u_p23_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2091b446c86e4908)) u_p23_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g0_o5), .O6(u_p23_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h2091b446c86e4908)) u_p23_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g0_o5), .o6(u_p23_g0_o6));
`endif
  wire u_p23_g1_o5, u_p23_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h04403fa1f3a84048)) u_p23_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g1_o5), .O6(u_p23_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h04403fa1f3a84048)) u_p23_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g1_o5), .o6(u_p23_g1_o6));
`endif
  wire u_p23_g2_o5, u_p23_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h35740b30ca005040)) u_p23_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g2_o5), .O6(u_p23_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h35740b30ca005040)) u_p23_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g2_o5), .o6(u_p23_g2_o6));
`endif
  wire u_p23_g3_o5, u_p23_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h68850b0a907a54d4)) u_p23_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g3_o5), .O6(u_p23_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h68850b0a907a54d4)) u_p23_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g3_o5), .o6(u_p23_g3_o6));
`endif
  wire u_p23_g4_o5, u_p23_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0704c910588112c0)) u_p23_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g4_o5), .O6(u_p23_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0704c910588112c0)) u_p23_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g4_o5), .o6(u_p23_g4_o6));
`endif
  wire u_p23_g5_o5, u_p23_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h60b0060f000720f0)) u_p23_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g5_o5), .O6(u_p23_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h60b0060f000720f0)) u_p23_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g5_o5), .o6(u_p23_g5_o6));
`endif
  wire u_p23_g6_o5, u_p23_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0805444000880018)) u_p23_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g6_o5), .O6(u_p23_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0805444000880018)) u_p23_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g6_o5), .o6(u_p23_g6_o6));
`endif
  wire u_p23_g7_o5, u_p23_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7070044201015209)) u_p23_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g7_o5), .O6(u_p23_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h7070044201015209)) u_p23_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g7_o5), .o6(u_p23_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[23] = u_p23_g0_o5; lane_o6[23] = u_p23_g0_o6; end
      3'd1: begin lane_o5[23] = u_p23_g1_o5; lane_o6[23] = u_p23_g1_o6; end
      3'd2: begin lane_o5[23] = u_p23_g2_o5; lane_o6[23] = u_p23_g2_o6; end
      3'd3: begin lane_o5[23] = u_p23_g3_o5; lane_o6[23] = u_p23_g3_o6; end
      3'd4: begin lane_o5[23] = u_p23_g4_o5; lane_o6[23] = u_p23_g4_o6; end
      3'd5: begin lane_o5[23] = u_p23_g5_o5; lane_o6[23] = u_p23_g5_o6; end
      3'd6: begin lane_o5[23] = u_p23_g6_o5; lane_o6[23] = u_p23_g6_o6; end
      3'd7: begin lane_o5[23] = u_p23_g7_o5; lane_o6[23] = u_p23_g7_o6; end
      default: begin lane_o5[23] = 1'b0; lane_o6[23] = 1'b0; end
    endcase
  end
  wire u_p24_g0_o5, u_p24_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h54120105a860d052)) u_p24_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g0_o5), .O6(u_p24_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h54120105a860d052)) u_p24_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g0_o5), .o6(u_p24_g0_o6));
`endif
  wire u_p24_g1_o5, u_p24_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc2c0510e180a2a90)) u_p24_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g1_o5), .O6(u_p24_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hc2c0510e180a2a90)) u_p24_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g1_o5), .o6(u_p24_g1_o6));
`endif
  wire u_p24_g2_o5, u_p24_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2d0044099280b1f4)) u_p24_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g2_o5), .O6(u_p24_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h2d0044099280b1f4)) u_p24_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g2_o5), .o6(u_p24_g2_o6));
`endif
  wire u_p24_g3_o5, u_p24_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hbc60c441009d2992)) u_p24_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g3_o5), .O6(u_p24_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hbc60c441009d2992)) u_p24_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g3_o5), .o6(u_p24_g3_o6));
`endif
  wire u_p24_g4_o5, u_p24_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9ca0100b4111e684)) u_p24_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g4_o5), .O6(u_p24_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h9ca0100b4111e684)) u_p24_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g4_o5), .o6(u_p24_g4_o6));
`endif
  wire u_p24_g5_o5, u_p24_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1928a08ae2c24024)) u_p24_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g5_o5), .O6(u_p24_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h1928a08ae2c24024)) u_p24_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g5_o5), .o6(u_p24_g5_o6));
`endif
  wire u_p24_g6_o5, u_p24_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h820bb32731404408)) u_p24_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g6_o5), .O6(u_p24_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h820bb32731404408)) u_p24_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g6_o5), .o6(u_p24_g6_o6));
`endif
  wire u_p24_g7_o5, u_p24_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h129b4280e8408c37)) u_p24_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g7_o5), .O6(u_p24_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h129b4280e8408c37)) u_p24_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g7_o5), .o6(u_p24_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[24] = u_p24_g0_o5; lane_o6[24] = u_p24_g0_o6; end
      3'd1: begin lane_o5[24] = u_p24_g1_o5; lane_o6[24] = u_p24_g1_o6; end
      3'd2: begin lane_o5[24] = u_p24_g2_o5; lane_o6[24] = u_p24_g2_o6; end
      3'd3: begin lane_o5[24] = u_p24_g3_o5; lane_o6[24] = u_p24_g3_o6; end
      3'd4: begin lane_o5[24] = u_p24_g4_o5; lane_o6[24] = u_p24_g4_o6; end
      3'd5: begin lane_o5[24] = u_p24_g5_o5; lane_o6[24] = u_p24_g5_o6; end
      3'd6: begin lane_o5[24] = u_p24_g6_o5; lane_o6[24] = u_p24_g6_o6; end
      3'd7: begin lane_o5[24] = u_p24_g7_o5; lane_o6[24] = u_p24_g7_o6; end
      default: begin lane_o5[24] = 1'b0; lane_o6[24] = 1'b0; end
    endcase
  end
  wire u_p25_g0_o5, u_p25_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9031ac0440000380)) u_p25_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g0_o5), .O6(u_p25_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h9031ac0440000380)) u_p25_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g0_o5), .o6(u_p25_g0_o6));
`endif
  wire u_p25_g1_o5, u_p25_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h000200640084300a)) u_p25_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g1_o5), .O6(u_p25_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h000200640084300a)) u_p25_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g1_o5), .o6(u_p25_g1_o6));
`endif
  wire u_p25_g2_o5, u_p25_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h11e4409088003001)) u_p25_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g2_o5), .O6(u_p25_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h11e4409088003001)) u_p25_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g2_o5), .o6(u_p25_g2_o6));
`endif
  wire u_p25_g3_o5, u_p25_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h003d080676005209)) u_p25_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g3_o5), .O6(u_p25_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h003d080676005209)) u_p25_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g3_o5), .o6(u_p25_g3_o6));
`endif
  wire u_p25_g4_o5, u_p25_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h30180101010166d8)) u_p25_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g4_o5), .O6(u_p25_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h30180101010166d8)) u_p25_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g4_o5), .o6(u_p25_g4_o6));
`endif
  wire u_p25_g5_o5, u_p25_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5b21901400004c80)) u_p25_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g5_o5), .O6(u_p25_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h5b21901400004c80)) u_p25_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g5_o5), .o6(u_p25_g5_o6));
`endif
  wire u_p25_g6_o5, u_p25_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h220f1207c5d00190)) u_p25_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g6_o5), .O6(u_p25_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h220f1207c5d00190)) u_p25_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g6_o5), .o6(u_p25_g6_o6));
`endif
  wire u_p25_g7_o5, u_p25_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h162e7001c0500014)) u_p25_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g7_o5), .O6(u_p25_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h162e7001c0500014)) u_p25_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g7_o5), .o6(u_p25_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[25] = u_p25_g0_o5; lane_o6[25] = u_p25_g0_o6; end
      3'd1: begin lane_o5[25] = u_p25_g1_o5; lane_o6[25] = u_p25_g1_o6; end
      3'd2: begin lane_o5[25] = u_p25_g2_o5; lane_o6[25] = u_p25_g2_o6; end
      3'd3: begin lane_o5[25] = u_p25_g3_o5; lane_o6[25] = u_p25_g3_o6; end
      3'd4: begin lane_o5[25] = u_p25_g4_o5; lane_o6[25] = u_p25_g4_o6; end
      3'd5: begin lane_o5[25] = u_p25_g5_o5; lane_o6[25] = u_p25_g5_o6; end
      3'd6: begin lane_o5[25] = u_p25_g6_o5; lane_o6[25] = u_p25_g6_o6; end
      3'd7: begin lane_o5[25] = u_p25_g7_o5; lane_o6[25] = u_p25_g7_o6; end
      default: begin lane_o5[25] = 1'b0; lane_o6[25] = 1'b0; end
    endcase
  end
  wire u_p26_g0_o5, u_p26_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc80184a20120124d)) u_p26_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g0_o5), .O6(u_p26_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hc80184a20120124d)) u_p26_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g0_o5), .o6(u_p26_g0_o6));
`endif
  wire u_p26_g1_o5, u_p26_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h53064c0008b0103e)) u_p26_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g1_o5), .O6(u_p26_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h53064c0008b0103e)) u_p26_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g1_o5), .o6(u_p26_g1_o6));
`endif
  wire u_p26_g2_o5, u_p26_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00908050b8446603)) u_p26_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g2_o5), .O6(u_p26_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h00908050b8446603)) u_p26_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g2_o5), .o6(u_p26_g2_o6));
`endif
  wire u_p26_g3_o5, u_p26_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1456d2c008882801)) u_p26_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g3_o5), .O6(u_p26_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h1456d2c008882801)) u_p26_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g3_o5), .o6(u_p26_g3_o6));
`endif
  wire u_p26_g4_o5, u_p26_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4411953c1b806000)) u_p26_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g4_o5), .O6(u_p26_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h4411953c1b806000)) u_p26_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g4_o5), .o6(u_p26_g4_o6));
`endif
  wire u_p26_g5_o5, u_p26_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h512510040a022ad3)) u_p26_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g5_o5), .O6(u_p26_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h512510040a022ad3)) u_p26_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g5_o5), .o6(u_p26_g5_o6));
`endif
  wire u_p26_g6_o5, u_p26_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2a41448801b63316)) u_p26_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g6_o5), .O6(u_p26_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h2a41448801b63316)) u_p26_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g6_o5), .o6(u_p26_g6_o6));
`endif
  wire u_p26_g7_o5, u_p26_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc558848208257b29)) u_p26_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g7_o5), .O6(u_p26_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'hc558848208257b29)) u_p26_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g7_o5), .o6(u_p26_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[26] = u_p26_g0_o5; lane_o6[26] = u_p26_g0_o6; end
      3'd1: begin lane_o5[26] = u_p26_g1_o5; lane_o6[26] = u_p26_g1_o6; end
      3'd2: begin lane_o5[26] = u_p26_g2_o5; lane_o6[26] = u_p26_g2_o6; end
      3'd3: begin lane_o5[26] = u_p26_g3_o5; lane_o6[26] = u_p26_g3_o6; end
      3'd4: begin lane_o5[26] = u_p26_g4_o5; lane_o6[26] = u_p26_g4_o6; end
      3'd5: begin lane_o5[26] = u_p26_g5_o5; lane_o6[26] = u_p26_g5_o6; end
      3'd6: begin lane_o5[26] = u_p26_g6_o5; lane_o6[26] = u_p26_g6_o6; end
      3'd7: begin lane_o5[26] = u_p26_g7_o5; lane_o6[26] = u_p26_g7_o6; end
      default: begin lane_o5[26] = 1'b0; lane_o6[26] = 1'b0; end
    endcase
  end
  wire u_p27_g0_o5, u_p27_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0413010129602e00)) u_p27_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g0_o5), .O6(u_p27_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0413010129602e00)) u_p27_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g0_o5), .o6(u_p27_g0_o6));
`endif
  wire u_p27_g1_o5, u_p27_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0570940382026250)) u_p27_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g1_o5), .O6(u_p27_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0570940382026250)) u_p27_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g1_o5), .o6(u_p27_g1_o6));
`endif
  wire u_p27_g2_o5, u_p27_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c10222941e61094)) u_p27_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g2_o5), .O6(u_p27_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c10222941e61094)) u_p27_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g2_o5), .o6(u_p27_g2_o6));
`endif
  wire u_p27_g3_o5, u_p27_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h60820000005d4a36)) u_p27_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g3_o5), .O6(u_p27_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h60820000005d4a36)) u_p27_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g3_o5), .o6(u_p27_g3_o6));
`endif
  wire u_p27_g4_o5, u_p27_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1a8a4080e0309454)) u_p27_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g4_o5), .O6(u_p27_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h1a8a4080e0309454)) u_p27_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g4_o5), .o6(u_p27_g4_o6));
`endif
  wire u_p27_g5_o5, u_p27_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0780085a88011024)) u_p27_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g5_o5), .O6(u_p27_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0780085a88011024)) u_p27_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g5_o5), .o6(u_p27_g5_o6));
`endif
  wire u_p27_g6_o5, u_p27_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8da2100170404142)) u_p27_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g6_o5), .O6(u_p27_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8da2100170404142)) u_p27_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g6_o5), .o6(u_p27_g6_o6));
`endif
  wire u_p27_g7_o5, u_p27_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1103566904c08182)) u_p27_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g7_o5), .O6(u_p27_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h1103566904c08182)) u_p27_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g7_o5), .o6(u_p27_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[27] = u_p27_g0_o5; lane_o6[27] = u_p27_g0_o6; end
      3'd1: begin lane_o5[27] = u_p27_g1_o5; lane_o6[27] = u_p27_g1_o6; end
      3'd2: begin lane_o5[27] = u_p27_g2_o5; lane_o6[27] = u_p27_g2_o6; end
      3'd3: begin lane_o5[27] = u_p27_g3_o5; lane_o6[27] = u_p27_g3_o6; end
      3'd4: begin lane_o5[27] = u_p27_g4_o5; lane_o6[27] = u_p27_g4_o6; end
      3'd5: begin lane_o5[27] = u_p27_g5_o5; lane_o6[27] = u_p27_g5_o6; end
      3'd6: begin lane_o5[27] = u_p27_g6_o5; lane_o6[27] = u_p27_g6_o6; end
      3'd7: begin lane_o5[27] = u_p27_g7_o5; lane_o6[27] = u_p27_g7_o6; end
      default: begin lane_o5[27] = 1'b0; lane_o6[27] = 1'b0; end
    endcase
  end
  wire u_p28_g0_o5, u_p28_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4c09500122148462)) u_p28_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g0_o5), .O6(u_p28_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h4c09500122148462)) u_p28_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g0_o5), .o6(u_p28_g0_o6));
`endif
  wire u_p28_g1_o5, u_p28_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h82845012240b0e08)) u_p28_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g1_o5), .O6(u_p28_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h82845012240b0e08)) u_p28_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g1_o5), .o6(u_p28_g1_o6));
`endif
  wire u_p28_g2_o5, u_p28_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8831200d168a00f0)) u_p28_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g2_o5), .O6(u_p28_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h8831200d168a00f0)) u_p28_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g2_o5), .o6(u_p28_g2_o6));
`endif
  wire u_p28_g3_o5, u_p28_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h71025421001c0982)) u_p28_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g3_o5), .O6(u_p28_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h71025421001c0982)) u_p28_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g3_o5), .o6(u_p28_g3_o6));
`endif
  wire u_p28_g4_o5, u_p28_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h000800cad0a00100)) u_p28_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g4_o5), .O6(u_p28_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h000800cad0a00100)) u_p28_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g4_o5), .o6(u_p28_g4_o6));
`endif
  wire u_p28_g5_o5, u_p28_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000241051a08082)) u_p28_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g5_o5), .O6(u_p28_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000241051a08082)) u_p28_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g5_o5), .o6(u_p28_g5_o6));
`endif
  wire u_p28_g6_o5, u_p28_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h109201d0ca010c01)) u_p28_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g6_o5), .O6(u_p28_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h109201d0ca010c01)) u_p28_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g6_o5), .o6(u_p28_g6_o6));
`endif
  wire u_p28_g7_o5, u_p28_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0804297214338081)) u_p28_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g7_o5), .O6(u_p28_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0804297214338081)) u_p28_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g7_o5), .o6(u_p28_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[28] = u_p28_g0_o5; lane_o6[28] = u_p28_g0_o6; end
      3'd1: begin lane_o5[28] = u_p28_g1_o5; lane_o6[28] = u_p28_g1_o6; end
      3'd2: begin lane_o5[28] = u_p28_g2_o5; lane_o6[28] = u_p28_g2_o6; end
      3'd3: begin lane_o5[28] = u_p28_g3_o5; lane_o6[28] = u_p28_g3_o6; end
      3'd4: begin lane_o5[28] = u_p28_g4_o5; lane_o6[28] = u_p28_g4_o6; end
      3'd5: begin lane_o5[28] = u_p28_g5_o5; lane_o6[28] = u_p28_g5_o6; end
      3'd6: begin lane_o5[28] = u_p28_g6_o5; lane_o6[28] = u_p28_g6_o6; end
      3'd7: begin lane_o5[28] = u_p28_g7_o5; lane_o6[28] = u_p28_g7_o6; end
      default: begin lane_o5[28] = 1'b0; lane_o6[28] = 1'b0; end
    endcase
  end
  wire u_p29_g0_o5, u_p29_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha20484364c110001)) u_p29_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g0_o5), .O6(u_p29_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha20484364c110001)) u_p29_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g0_o5), .o6(u_p29_g0_o6));
`endif
  wire u_p29_g1_o5, u_p29_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1412aa8003e05121)) u_p29_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g1_o5), .O6(u_p29_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h1412aa8003e05121)) u_p29_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g1_o5), .o6(u_p29_g1_o6));
`endif
  wire u_p29_g2_o5, u_p29_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h32c401f008004009)) u_p29_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g2_o5), .O6(u_p29_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h32c401f008004009)) u_p29_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g2_o5), .o6(u_p29_g2_o6));
`endif
  wire u_p29_g3_o5, u_p29_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00940b0037024401)) u_p29_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g3_o5), .O6(u_p29_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h00940b0037024401)) u_p29_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g3_o5), .o6(u_p29_g3_o6));
`endif
  wire u_p29_g4_o5, u_p29_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h400444563ca00201)) u_p29_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g4_o5), .O6(u_p29_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h400444563ca00201)) u_p29_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g4_o5), .o6(u_p29_g4_o6));
`endif
  wire u_p29_g5_o5, u_p29_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h441204201b20d0d4)) u_p29_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g5_o5), .O6(u_p29_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h441204201b20d0d4)) u_p29_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g5_o5), .o6(u_p29_g5_o6));
`endif
  wire u_p29_g6_o5, u_p29_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1d20010022020223)) u_p29_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g6_o5), .O6(u_p29_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h1d20010022020223)) u_p29_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g6_o5), .o6(u_p29_g6_o6));
`endif
  wire u_p29_g7_o5, u_p29_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4041090017281000)) u_p29_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g7_o5), .O6(u_p29_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h4041090017281000)) u_p29_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g7_o5), .o6(u_p29_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[29] = u_p29_g0_o5; lane_o6[29] = u_p29_g0_o6; end
      3'd1: begin lane_o5[29] = u_p29_g1_o5; lane_o6[29] = u_p29_g1_o6; end
      3'd2: begin lane_o5[29] = u_p29_g2_o5; lane_o6[29] = u_p29_g2_o6; end
      3'd3: begin lane_o5[29] = u_p29_g3_o5; lane_o6[29] = u_p29_g3_o6; end
      3'd4: begin lane_o5[29] = u_p29_g4_o5; lane_o6[29] = u_p29_g4_o6; end
      3'd5: begin lane_o5[29] = u_p29_g5_o5; lane_o6[29] = u_p29_g5_o6; end
      3'd6: begin lane_o5[29] = u_p29_g6_o5; lane_o6[29] = u_p29_g6_o6; end
      3'd7: begin lane_o5[29] = u_p29_g7_o5; lane_o6[29] = u_p29_g7_o6; end
      default: begin lane_o5[29] = 1'b0; lane_o6[29] = 1'b0; end
    endcase
  end
  wire u_p30_g0_o5, u_p30_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0405401829800044)) u_p30_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g0_o5), .O6(u_p30_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0405401829800044)) u_p30_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g0_o5), .o6(u_p30_g0_o6));
`endif
  wire u_p30_g1_o5, u_p30_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h71155d4286222034)) u_p30_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g1_o5), .O6(u_p30_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h71155d4286222034)) u_p30_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g1_o5), .o6(u_p30_g1_o6));
`endif
  wire u_p30_g2_o5, u_p30_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hca08a00130230416)) u_p30_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g2_o5), .O6(u_p30_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'hca08a00130230416)) u_p30_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g2_o5), .o6(u_p30_g2_o6));
`endif
  wire u_p30_g3_o5, u_p30_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h924214800001e904)) u_p30_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g3_o5), .O6(u_p30_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h924214800001e904)) u_p30_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g3_o5), .o6(u_p30_g3_o6));
`endif
  wire u_p30_g4_o5, u_p30_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h622013040084804a)) u_p30_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g4_o5), .O6(u_p30_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h622013040084804a)) u_p30_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g4_o5), .o6(u_p30_g4_o6));
`endif
  wire u_p30_g5_o5, u_p30_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1045810000801609)) u_p30_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g5_o5), .O6(u_p30_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h1045810000801609)) u_p30_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g5_o5), .o6(u_p30_g5_o6));
`endif
  wire u_p30_g6_o5, u_p30_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h52062821858044c8)) u_p30_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g6_o5), .O6(u_p30_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h52062821858044c8)) u_p30_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g6_o5), .o6(u_p30_g6_o6));
`endif
  wire u_p30_g7_o5, u_p30_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9212240148008a40)) u_p30_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g7_o5), .O6(u_p30_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h9212240148008a40)) u_p30_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g7_o5), .o6(u_p30_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[30] = u_p30_g0_o5; lane_o6[30] = u_p30_g0_o6; end
      3'd1: begin lane_o5[30] = u_p30_g1_o5; lane_o6[30] = u_p30_g1_o6; end
      3'd2: begin lane_o5[30] = u_p30_g2_o5; lane_o6[30] = u_p30_g2_o6; end
      3'd3: begin lane_o5[30] = u_p30_g3_o5; lane_o6[30] = u_p30_g3_o6; end
      3'd4: begin lane_o5[30] = u_p30_g4_o5; lane_o6[30] = u_p30_g4_o6; end
      3'd5: begin lane_o5[30] = u_p30_g5_o5; lane_o6[30] = u_p30_g5_o6; end
      3'd6: begin lane_o5[30] = u_p30_g6_o5; lane_o6[30] = u_p30_g6_o6; end
      3'd7: begin lane_o5[30] = u_p30_g7_o5; lane_o6[30] = u_p30_g7_o6; end
      default: begin lane_o5[30] = 1'b0; lane_o6[30] = 1'b0; end
    endcase
  end
  wire u_p31_g0_o5, u_p31_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h18c84480e0351016)) u_p31_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g0_o5), .O6(u_p31_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h18c84480e0351016)) u_p31_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g0_o5), .o6(u_p31_g0_o6));
`endif
  wire u_p31_g1_o5, u_p31_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h128648604c181414)) u_p31_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g1_o5), .O6(u_p31_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h128648604c181414)) u_p31_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g1_o5), .o6(u_p31_g1_o6));
`endif
  wire u_p31_g2_o5, u_p31_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h019100a4bc04b111)) u_p31_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g2_o5), .O6(u_p31_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h019100a4bc04b111)) u_p31_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g2_o5), .o6(u_p31_g2_o6));
`endif
  wire u_p31_g3_o5, u_p31_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8c4c85e303903008)) u_p31_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g3_o5), .O6(u_p31_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h8c4c85e303903008)) u_p31_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g3_o5), .o6(u_p31_g3_o6));
`endif
  wire u_p31_g4_o5, u_p31_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0195804840200221)) u_p31_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g4_o5), .O6(u_p31_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0195804840200221)) u_p31_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g4_o5), .o6(u_p31_g4_o6));
`endif
  wire u_p31_g5_o5, u_p31_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4492c0210a210240)) u_p31_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g5_o5), .O6(u_p31_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h4492c0210a210240)) u_p31_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g5_o5), .o6(u_p31_g5_o6));
`endif
  wire u_p31_g6_o5, u_p31_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9430040802008803)) u_p31_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g6_o5), .O6(u_p31_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h9430040802008803)) u_p31_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g6_o5), .o6(u_p31_g6_o6));
`endif
  wire u_p31_g7_o5, u_p31_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h40d42158002a4280)) u_p31_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g7_o5), .O6(u_p31_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h40d42158002a4280)) u_p31_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g7_o5), .o6(u_p31_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[31] = u_p31_g0_o5; lane_o6[31] = u_p31_g0_o6; end
      3'd1: begin lane_o5[31] = u_p31_g1_o5; lane_o6[31] = u_p31_g1_o6; end
      3'd2: begin lane_o5[31] = u_p31_g2_o5; lane_o6[31] = u_p31_g2_o6; end
      3'd3: begin lane_o5[31] = u_p31_g3_o5; lane_o6[31] = u_p31_g3_o6; end
      3'd4: begin lane_o5[31] = u_p31_g4_o5; lane_o6[31] = u_p31_g4_o6; end
      3'd5: begin lane_o5[31] = u_p31_g5_o5; lane_o6[31] = u_p31_g5_o6; end
      3'd6: begin lane_o5[31] = u_p31_g6_o5; lane_o6[31] = u_p31_g6_o6; end
      3'd7: begin lane_o5[31] = u_p31_g7_o5; lane_o6[31] = u_p31_g7_o6; end
      default: begin lane_o5[31] = 1'b0; lane_o6[31] = 1'b0; end
    endcase
  end
  wire u_p32_g0_o5, u_p32_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h72340b2885cbe4d7)) u_p32_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g0_o5), .O6(u_p32_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h72340b2885cbe4d7)) u_p32_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g0_o5), .o6(u_p32_g0_o6));
`endif
  wire u_p32_g1_o5, u_p32_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6f41050500947af0)) u_p32_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g1_o5), .O6(u_p32_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h6f41050500947af0)) u_p32_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g1_o5), .o6(u_p32_g1_o6));
`endif
  wire u_p32_g2_o5, u_p32_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h84cc8bb05921544f)) u_p32_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g2_o5), .O6(u_p32_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h84cc8bb05921544f)) u_p32_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g2_o5), .o6(u_p32_g2_o6));
`endif
  wire u_p32_g3_o5, u_p32_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4e86c488a0793243)) u_p32_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g3_o5), .O6(u_p32_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h4e86c488a0793243)) u_p32_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g3_o5), .o6(u_p32_g3_o6));
`endif
  wire u_p32_g4_o5, u_p32_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h549033f1836fcc0e)) u_p32_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g4_o5), .O6(u_p32_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h549033f1836fcc0e)) u_p32_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g4_o5), .o6(u_p32_g4_o6));
`endif
  wire u_p32_g5_o5, u_p32_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5d659507a28a48e0)) u_p32_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g5_o5), .O6(u_p32_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h5d659507a28a48e0)) u_p32_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g5_o5), .o6(u_p32_g5_o6));
`endif
  wire u_p32_g6_o5, u_p32_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8e9c02a05163f556)) u_p32_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g6_o5), .O6(u_p32_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8e9c02a05163f556)) u_p32_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g6_o5), .o6(u_p32_g6_o6));
`endif
  wire u_p32_g7_o5, u_p32_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6eab86a810547956)) u_p32_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g7_o5), .O6(u_p32_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h6eab86a810547956)) u_p32_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g7_o5), .o6(u_p32_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[32] = u_p32_g0_o5; lane_o6[32] = u_p32_g0_o6; end
      3'd1: begin lane_o5[32] = u_p32_g1_o5; lane_o6[32] = u_p32_g1_o6; end
      3'd2: begin lane_o5[32] = u_p32_g2_o5; lane_o6[32] = u_p32_g2_o6; end
      3'd3: begin lane_o5[32] = u_p32_g3_o5; lane_o6[32] = u_p32_g3_o6; end
      3'd4: begin lane_o5[32] = u_p32_g4_o5; lane_o6[32] = u_p32_g4_o6; end
      3'd5: begin lane_o5[32] = u_p32_g5_o5; lane_o6[32] = u_p32_g5_o6; end
      3'd6: begin lane_o5[32] = u_p32_g6_o5; lane_o6[32] = u_p32_g6_o6; end
      3'd7: begin lane_o5[32] = u_p32_g7_o5; lane_o6[32] = u_p32_g7_o6; end
      default: begin lane_o5[32] = 1'b0; lane_o6[32] = 1'b0; end
    endcase
  end
  wire u_p33_g0_o5, u_p33_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc96e4c0d16910320)) u_p33_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g0_o5), .O6(u_p33_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hc96e4c0d16910320)) u_p33_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g0_o5), .o6(u_p33_g0_o6));
`endif
  wire u_p33_g1_o5, u_p33_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h900a60d84ee58d25)) u_p33_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g1_o5), .O6(u_p33_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h900a60d84ee58d25)) u_p33_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g1_o5), .o6(u_p33_g1_o6));
`endif
  wire u_p33_g2_o5, u_p33_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5227544624d88b38)) u_p33_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g2_o5), .O6(u_p33_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h5227544624d88b38)) u_p33_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g2_o5), .o6(u_p33_g2_o6));
`endif
  wire u_p33_g3_o5, u_p33_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h005c35566b82ca28)) u_p33_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g3_o5), .O6(u_p33_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h005c35566b82ca28)) u_p33_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g3_o5), .o6(u_p33_g3_o6));
`endif
  wire u_p33_g4_o5, u_p33_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he882bf931234004c)) u_p33_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g4_o5), .O6(u_p33_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'he882bf931234004c)) u_p33_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g4_o5), .o6(u_p33_g4_o6));
`endif
  wire u_p33_g5_o5, u_p33_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h100c22b08bf0050f)) u_p33_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g5_o5), .O6(u_p33_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h100c22b08bf0050f)) u_p33_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g5_o5), .o6(u_p33_g5_o6));
`endif
  wire u_p33_g6_o5, u_p33_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9200815c08ce4281)) u_p33_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g6_o5), .O6(u_p33_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h9200815c08ce4281)) u_p33_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g6_o5), .o6(u_p33_g6_o6));
`endif
  wire u_p33_g7_o5, u_p33_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h06454bd2e8089025)) u_p33_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g7_o5), .O6(u_p33_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h06454bd2e8089025)) u_p33_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g7_o5), .o6(u_p33_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[33] = u_p33_g0_o5; lane_o6[33] = u_p33_g0_o6; end
      3'd1: begin lane_o5[33] = u_p33_g1_o5; lane_o6[33] = u_p33_g1_o6; end
      3'd2: begin lane_o5[33] = u_p33_g2_o5; lane_o6[33] = u_p33_g2_o6; end
      3'd3: begin lane_o5[33] = u_p33_g3_o5; lane_o6[33] = u_p33_g3_o6; end
      3'd4: begin lane_o5[33] = u_p33_g4_o5; lane_o6[33] = u_p33_g4_o6; end
      3'd5: begin lane_o5[33] = u_p33_g5_o5; lane_o6[33] = u_p33_g5_o6; end
      3'd6: begin lane_o5[33] = u_p33_g6_o5; lane_o6[33] = u_p33_g6_o6; end
      3'd7: begin lane_o5[33] = u_p33_g7_o5; lane_o6[33] = u_p33_g7_o6; end
      default: begin lane_o5[33] = 1'b0; lane_o6[33] = 1'b0; end
    endcase
  end
  wire u_p34_g0_o5, u_p34_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha260510c108102f1)) u_p34_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g0_o5), .O6(u_p34_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha260510c108102f1)) u_p34_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g0_o5), .o6(u_p34_g0_o6));
`endif
  wire u_p34_g1_o5, u_p34_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h890a000842d5b337)) u_p34_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g1_o5), .O6(u_p34_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h890a000842d5b337)) u_p34_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g1_o5), .o6(u_p34_g1_o6));
`endif
  wire u_p34_g2_o5, u_p34_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h428746f20d101909)) u_p34_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g2_o5), .O6(u_p34_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h428746f20d101909)) u_p34_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g2_o5), .o6(u_p34_g2_o6));
`endif
  wire u_p34_g3_o5, u_p34_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h048e05c470610009)) u_p34_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g3_o5), .O6(u_p34_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h048e05c470610009)) u_p34_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g3_o5), .o6(u_p34_g3_o6));
`endif
  wire u_p34_g4_o5, u_p34_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1304c000a89218a3)) u_p34_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g4_o5), .O6(u_p34_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h1304c000a89218a3)) u_p34_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g4_o5), .o6(u_p34_g4_o6));
`endif
  wire u_p34_g5_o5, u_p34_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha2c240461d0c00a0)) u_p34_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g5_o5), .O6(u_p34_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'ha2c240461d0c00a0)) u_p34_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g5_o5), .o6(u_p34_g5_o6));
`endif
  wire u_p34_g6_o5, u_p34_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h010e400182008256)) u_p34_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g6_o5), .O6(u_p34_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h010e400182008256)) u_p34_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g6_o5), .o6(u_p34_g6_o6));
`endif
  wire u_p34_g7_o5, u_p34_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf160202406810292)) u_p34_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g7_o5), .O6(u_p34_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'hf160202406810292)) u_p34_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g7_o5), .o6(u_p34_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[34] = u_p34_g0_o5; lane_o6[34] = u_p34_g0_o6; end
      3'd1: begin lane_o5[34] = u_p34_g1_o5; lane_o6[34] = u_p34_g1_o6; end
      3'd2: begin lane_o5[34] = u_p34_g2_o5; lane_o6[34] = u_p34_g2_o6; end
      3'd3: begin lane_o5[34] = u_p34_g3_o5; lane_o6[34] = u_p34_g3_o6; end
      3'd4: begin lane_o5[34] = u_p34_g4_o5; lane_o6[34] = u_p34_g4_o6; end
      3'd5: begin lane_o5[34] = u_p34_g5_o5; lane_o6[34] = u_p34_g5_o6; end
      3'd6: begin lane_o5[34] = u_p34_g6_o5; lane_o6[34] = u_p34_g6_o6; end
      3'd7: begin lane_o5[34] = u_p34_g7_o5; lane_o6[34] = u_p34_g7_o6; end
      default: begin lane_o5[34] = 1'b0; lane_o6[34] = 1'b0; end
    endcase
  end
  wire u_p35_g0_o5, u_p35_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc16e490c129122f0)) u_p35_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g0_o5), .O6(u_p35_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hc16e490c129122f0)) u_p35_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g0_o5), .o6(u_p35_g0_o6));
`endif
  wire u_p35_g1_o5, u_p35_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he92a404806c58f07)) u_p35_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g1_o5), .O6(u_p35_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'he92a404806c58f07)) u_p35_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g1_o5), .o6(u_p35_g1_o6));
`endif
  wire u_p35_g2_o5, u_p35_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h020744560d989928)) u_p35_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g2_o5), .O6(u_p35_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h020744560d989928)) u_p35_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g2_o5), .o6(u_p35_g2_o6));
`endif
  wire u_p35_g3_o5, u_p35_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h041c34566923ca29)) u_p35_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g3_o5), .O6(u_p35_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h041c34566923ca29)) u_p35_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g3_o5), .o6(u_p35_g3_o6));
`endif
  wire u_p35_g4_o5, u_p35_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he8831c8712448348)) u_p35_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g4_o5), .O6(u_p35_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'he8831c8712448348)) u_p35_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g4_o5), .o6(u_p35_g4_o6));
`endif
  wire u_p35_g5_o5, u_p35_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h140c16b020b0c143)) u_p35_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g5_o5), .O6(u_p35_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h140c16b020b0c143)) u_p35_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g5_o5), .o6(u_p35_g5_o6));
`endif
  wire u_p35_g6_o5, u_p35_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8031851648cc6aa1)) u_p35_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g6_o5), .O6(u_p35_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8031851648cc6aa1)) u_p35_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g6_o5), .o6(u_p35_g6_o6));
`endif
  wire u_p35_g7_o5, u_p35_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0e457ad2f0b28021)) u_p35_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g7_o5), .O6(u_p35_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0e457ad2f0b28021)) u_p35_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g7_o5), .o6(u_p35_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[35] = u_p35_g0_o5; lane_o6[35] = u_p35_g0_o6; end
      3'd1: begin lane_o5[35] = u_p35_g1_o5; lane_o6[35] = u_p35_g1_o6; end
      3'd2: begin lane_o5[35] = u_p35_g2_o5; lane_o6[35] = u_p35_g2_o6; end
      3'd3: begin lane_o5[35] = u_p35_g3_o5; lane_o6[35] = u_p35_g3_o6; end
      3'd4: begin lane_o5[35] = u_p35_g4_o5; lane_o6[35] = u_p35_g4_o6; end
      3'd5: begin lane_o5[35] = u_p35_g5_o5; lane_o6[35] = u_p35_g5_o6; end
      3'd6: begin lane_o5[35] = u_p35_g6_o5; lane_o6[35] = u_p35_g6_o6; end
      3'd7: begin lane_o5[35] = u_p35_g7_o5; lane_o6[35] = u_p35_g7_o6; end
      default: begin lane_o5[35] = 1'b0; lane_o6[35] = 1'b0; end
    endcase
  end
  wire u_p36_g0_o5, u_p36_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h886e440440903220)) u_p36_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g0_o5), .O6(u_p36_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h886e440440903220)) u_p36_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g0_o5), .o6(u_p36_g0_o6));
`endif
  wire u_p36_g1_o5, u_p36_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h013802c85c445c25)) u_p36_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g1_o5), .O6(u_p36_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h013802c85c445c25)) u_p36_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g1_o5), .o6(u_p36_g1_o6));
`endif
  wire u_p36_g2_o5, u_p36_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0b02240724989a98)) u_p36_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g2_o5), .O6(u_p36_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0b02240724989a98)) u_p36_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g2_o5), .o6(u_p36_g2_o6));
`endif
  wire u_p36_g3_o5, u_p36_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h002050530a8280a8)) u_p36_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g3_o5), .O6(u_p36_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h002050530a8280a8)) u_p36_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g3_o5), .o6(u_p36_g3_o6));
`endif
  wire u_p36_g4_o5, u_p36_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h561126a5a942d91a)) u_p36_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g4_o5), .O6(u_p36_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h561126a5a942d91a)) u_p36_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g4_o5), .o6(u_p36_g4_o6));
`endif
  wire u_p36_g5_o5, u_p36_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hcbe11506341c6ab0)) u_p36_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g5_o5), .O6(u_p36_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hcbe11506341c6ab0)) u_p36_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g5_o5), .o6(u_p36_g5_o6));
`endif
  wire u_p36_g6_o5, u_p36_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h24564000d221b764)) u_p36_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g6_o5), .O6(u_p36_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h24564000d221b764)) u_p36_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g6_o5), .o6(u_p36_g6_o6));
`endif
  wire u_p36_g7_o5, u_p36_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha822966910d14912)) u_p36_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g7_o5), .O6(u_p36_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'ha822966910d14912)) u_p36_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g7_o5), .o6(u_p36_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[36] = u_p36_g0_o5; lane_o6[36] = u_p36_g0_o6; end
      3'd1: begin lane_o5[36] = u_p36_g1_o5; lane_o6[36] = u_p36_g1_o6; end
      3'd2: begin lane_o5[36] = u_p36_g2_o5; lane_o6[36] = u_p36_g2_o6; end
      3'd3: begin lane_o5[36] = u_p36_g3_o5; lane_o6[36] = u_p36_g3_o6; end
      3'd4: begin lane_o5[36] = u_p36_g4_o5; lane_o6[36] = u_p36_g4_o6; end
      3'd5: begin lane_o5[36] = u_p36_g5_o5; lane_o6[36] = u_p36_g5_o6; end
      3'd6: begin lane_o5[36] = u_p36_g6_o5; lane_o6[36] = u_p36_g6_o6; end
      3'd7: begin lane_o5[36] = u_p36_g7_o5; lane_o6[36] = u_p36_g7_o6; end
      default: begin lane_o5[36] = 1'b0; lane_o6[36] = 1'b0; end
    endcase
  end
  wire u_p37_g0_o5, u_p37_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h189700c18040010c)) u_p37_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g0_o5), .O6(u_p37_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h189700c18040010c)) u_p37_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g0_o5), .o6(u_p37_g0_o6));
`endif
  wire u_p37_g1_o5, u_p37_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02900194e02b0008)) u_p37_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g1_o5), .O6(u_p37_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h02900194e02b0008)) u_p37_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g1_o5), .o6(u_p37_g1_o6));
`endif
  wire u_p37_g2_o5, u_p37_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'had300800120c46a1)) u_p37_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g2_o5), .O6(u_p37_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'had300800120c46a1)) u_p37_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g2_o5), .o6(u_p37_g2_o6));
`endif
  wire u_p37_g3_o5, u_p37_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h610128c80a984406)) u_p37_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g3_o5), .O6(u_p37_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h610128c80a984406)) u_p37_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g3_o5), .o6(u_p37_g3_o6));
`endif
  wire u_p37_g4_o5, u_p37_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h44930ca58240f148)) u_p37_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g4_o5), .O6(u_p37_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h44930ca58240f148)) u_p37_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g4_o5), .o6(u_p37_g4_o6));
`endif
  wire u_p37_g5_o5, u_p37_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc4a000ac281cc840)) u_p37_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g5_o5), .O6(u_p37_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hc4a000ac281cc840)) u_p37_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g5_o5), .o6(u_p37_g5_o6));
`endif
  wire u_p37_g6_o5, u_p37_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h81c0401f560f33e0)) u_p37_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g6_o5), .O6(u_p37_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h81c0401f560f33e0)) u_p37_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g6_o5), .o6(u_p37_g6_o6));
`endif
  wire u_p37_g7_o5, u_p37_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'had00e48c505a1320)) u_p37_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g7_o5), .O6(u_p37_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'had00e48c505a1320)) u_p37_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g7_o5), .o6(u_p37_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[37] = u_p37_g0_o5; lane_o6[37] = u_p37_g0_o6; end
      3'd1: begin lane_o5[37] = u_p37_g1_o5; lane_o6[37] = u_p37_g1_o6; end
      3'd2: begin lane_o5[37] = u_p37_g2_o5; lane_o6[37] = u_p37_g2_o6; end
      3'd3: begin lane_o5[37] = u_p37_g3_o5; lane_o6[37] = u_p37_g3_o6; end
      3'd4: begin lane_o5[37] = u_p37_g4_o5; lane_o6[37] = u_p37_g4_o6; end
      3'd5: begin lane_o5[37] = u_p37_g5_o5; lane_o6[37] = u_p37_g5_o6; end
      3'd6: begin lane_o5[37] = u_p37_g6_o5; lane_o6[37] = u_p37_g6_o6; end
      3'd7: begin lane_o5[37] = u_p37_g7_o5; lane_o6[37] = u_p37_g7_o6; end
      default: begin lane_o5[37] = 1'b0; lane_o6[37] = 1'b0; end
    endcase
  end
  wire u_p38_g0_o5, u_p38_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h009506f0e060d80c)) u_p38_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g0_o5), .O6(u_p38_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h009506f0e060d80c)) u_p38_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g0_o5), .o6(u_p38_g0_o6));
`endif
  wire u_p38_g1_o5, u_p38_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h06d09307700e6440)) u_p38_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g1_o5), .O6(u_p38_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h06d09307700e6440)) u_p38_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g1_o5), .o6(u_p38_g1_o6));
`endif
  wire u_p38_g2_o5, u_p38_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4d100809a206b562)) u_p38_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g2_o5), .O6(u_p38_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h4d100809a206b562)) u_p38_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g2_o5), .o6(u_p38_g2_o6));
`endif
  wire u_p38_g3_o5, u_p38_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he0008809021e65d6)) u_p38_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g3_o5), .O6(u_p38_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'he0008809021e65d6)) u_p38_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g3_o5), .o6(u_p38_g3_o6));
`endif
  wire u_p38_g4_o5, u_p38_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h141404a4abead81a)) u_p38_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g4_o5), .O6(u_p38_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h141404a4abead81a)) u_p38_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g4_o5), .o6(u_p38_g4_o6));
`endif
  wire u_p38_g5_o5, u_p38_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h92e0950f280e2ab0)) u_p38_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g5_o5), .O6(u_p38_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h92e0950f280e2ab0)) u_p38_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g5_o5), .o6(u_p38_g5_o6));
`endif
  wire u_p38_g6_o5, u_p38_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2ddc48095223b176)) u_p38_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g6_o5), .O6(u_p38_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h2ddc48095223b176)) u_p38_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g6_o5), .o6(u_p38_g6_o6));
`endif
  wire u_p38_g7_o5, u_p38_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'heda08429025d6bd2)) u_p38_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g7_o5), .O6(u_p38_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'heda08429025d6bd2)) u_p38_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g7_o5), .o6(u_p38_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[38] = u_p38_g0_o5; lane_o6[38] = u_p38_g0_o6; end
      3'd1: begin lane_o5[38] = u_p38_g1_o5; lane_o6[38] = u_p38_g1_o6; end
      3'd2: begin lane_o5[38] = u_p38_g2_o5; lane_o6[38] = u_p38_g2_o6; end
      3'd3: begin lane_o5[38] = u_p38_g3_o5; lane_o6[38] = u_p38_g3_o6; end
      3'd4: begin lane_o5[38] = u_p38_g4_o5; lane_o6[38] = u_p38_g4_o6; end
      3'd5: begin lane_o5[38] = u_p38_g5_o5; lane_o6[38] = u_p38_g5_o6; end
      3'd6: begin lane_o5[38] = u_p38_g6_o5; lane_o6[38] = u_p38_g6_o6; end
      3'd7: begin lane_o5[38] = u_p38_g7_o5; lane_o6[38] = u_p38_g7_o6; end
      default: begin lane_o5[38] = 1'b0; lane_o6[38] = 1'b0; end
    endcase
  end
  wire u_p39_g0_o5, u_p39_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c9302f2a168490d)) u_p39_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g0_o5), .O6(u_p39_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c9302f2a168490d)) u_p39_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g0_o5), .o6(u_p39_g0_o6));
`endif
  wire u_p39_g1_o5, u_p39_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h06d4b313e92a4048)) u_p39_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g1_o5), .O6(u_p39_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h06d4b313e92a4048)) u_p39_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g1_o5), .o6(u_p39_g1_o6));
`endif
  wire u_p39_g2_o5, u_p39_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0d522918f28444c3)) u_p39_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g2_o5), .O6(u_p39_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0d522918f28444c3)) u_p39_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g2_o5), .o6(u_p39_g2_o6));
`endif
  wire u_p39_g3_o5, u_p39_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h65019a09003c6556)) u_p39_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g3_o5), .O6(u_p39_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h65019a09003c6556)) u_p39_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g3_o5), .o6(u_p39_g3_o6));
`endif
  wire u_p39_g4_o5, u_p39_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8224011878910ca5)) u_p39_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g4_o5), .O6(u_p39_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h8224011878910ca5)) u_p39_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g4_o5), .o6(u_p39_g4_o6));
`endif
  wire u_p39_g5_o5, u_p39_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20308000c2811530)) u_p39_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g5_o5), .O6(u_p39_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h20308000c2811530)) u_p39_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g5_o5), .o6(u_p39_g5_o6));
`endif
  wire u_p39_g6_o5, u_p39_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf8c863e100230006)) u_p39_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g6_o5), .O6(u_p39_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'hf8c863e100230006)) u_p39_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g6_o5), .o6(u_p39_g6_o6));
`endif
  wire u_p39_g7_o5, u_p39_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h50b09101ae4524c2)) u_p39_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g7_o5), .O6(u_p39_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h50b09101ae4524c2)) u_p39_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g7_o5), .o6(u_p39_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[39] = u_p39_g0_o5; lane_o6[39] = u_p39_g0_o6; end
      3'd1: begin lane_o5[39] = u_p39_g1_o5; lane_o6[39] = u_p39_g1_o6; end
      3'd2: begin lane_o5[39] = u_p39_g2_o5; lane_o6[39] = u_p39_g2_o6; end
      3'd3: begin lane_o5[39] = u_p39_g3_o5; lane_o6[39] = u_p39_g3_o6; end
      3'd4: begin lane_o5[39] = u_p39_g4_o5; lane_o6[39] = u_p39_g4_o6; end
      3'd5: begin lane_o5[39] = u_p39_g5_o5; lane_o6[39] = u_p39_g5_o6; end
      3'd6: begin lane_o5[39] = u_p39_g6_o5; lane_o6[39] = u_p39_g6_o6; end
      3'd7: begin lane_o5[39] = u_p39_g7_o5; lane_o6[39] = u_p39_g7_o6; end
      default: begin lane_o5[39] = 1'b0; lane_o6[39] = 1'b0; end
    endcase
  end
  wire u_p40_g0_o5, u_p40_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01280100884000e2)) u_p40_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g0_o5), .O6(u_p40_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h01280100884000e2)) u_p40_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g0_o5), .o6(u_p40_g0_o6));
`endif
  wire u_p40_g1_o5, u_p40_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h848000025a0c1800)) u_p40_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g1_o5), .O6(u_p40_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h848000025a0c1800)) u_p40_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g1_o5), .o6(u_p40_g1_o6));
`endif
  wire u_p40_g2_o5, u_p40_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h28e0c301020b0060)) u_p40_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g2_o5), .O6(u_p40_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h28e0c301020b0060)) u_p40_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g2_o5), .o6(u_p40_g2_o6));
`endif
  wire u_p40_g3_o5, u_p40_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h30201000005704c0)) u_p40_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g3_o5), .O6(u_p40_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h30201000005704c0)) u_p40_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g3_o5), .o6(u_p40_g3_o6));
`endif
  wire u_p40_g4_o5, u_p40_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h98900e4102458118)) u_p40_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g4_o5), .O6(u_p40_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h98900e4102458118)) u_p40_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g4_o5), .o6(u_p40_g4_o6));
`endif
  wire u_p40_g5_o5, u_p40_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h86e054bc48088a00)) u_p40_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g5_o5), .O6(u_p40_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h86e054bc48088a00)) u_p40_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g5_o5), .o6(u_p40_g5_o6));
`endif
  wire u_p40_g6_o5, u_p40_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h09c440137430bb60)) u_p40_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g6_o5), .O6(u_p40_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h09c440137430bb60)) u_p40_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g6_o5), .o6(u_p40_g6_o6));
`endif
  wire u_p40_g7_o5, u_p40_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0ea0808561550140)) u_p40_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g7_o5), .O6(u_p40_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0ea0808561550140)) u_p40_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g7_o5), .o6(u_p40_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[40] = u_p40_g0_o5; lane_o6[40] = u_p40_g0_o6; end
      3'd1: begin lane_o5[40] = u_p40_g1_o5; lane_o6[40] = u_p40_g1_o6; end
      3'd2: begin lane_o5[40] = u_p40_g2_o5; lane_o6[40] = u_p40_g2_o6; end
      3'd3: begin lane_o5[40] = u_p40_g3_o5; lane_o6[40] = u_p40_g3_o6; end
      3'd4: begin lane_o5[40] = u_p40_g4_o5; lane_o6[40] = u_p40_g4_o6; end
      3'd5: begin lane_o5[40] = u_p40_g5_o5; lane_o6[40] = u_p40_g5_o6; end
      3'd6: begin lane_o5[40] = u_p40_g6_o5; lane_o6[40] = u_p40_g6_o6; end
      3'd7: begin lane_o5[40] = u_p40_g7_o5; lane_o6[40] = u_p40_g7_o6; end
      default: begin lane_o5[40] = 1'b0; lane_o6[40] = 1'b0; end
    endcase
  end
  wire u_p41_g0_o5, u_p41_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1b04c01a60581105)) u_p41_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g0_o5), .O6(u_p41_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h1b04c01a60581105)) u_p41_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g0_o5), .o6(u_p41_g0_o6));
`endif
  wire u_p41_g1_o5, u_p41_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h22884c0311602124)) u_p41_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g1_o5), .O6(u_p41_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h22884c0311602124)) u_p41_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g1_o5), .o6(u_p41_g1_o6));
`endif
  wire u_p41_g2_o5, u_p41_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h88612854210c400b)) u_p41_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g2_o5), .O6(u_p41_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h88612854210c400b)) u_p41_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g2_o5), .o6(u_p41_g2_o6));
`endif
  wire u_p41_g3_o5, u_p41_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h501048c00380a000)) u_p41_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g3_o5), .O6(u_p41_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h501048c00380a000)) u_p41_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g3_o5), .o6(u_p41_g3_o6));
`endif
  wire u_p41_g4_o5, u_p41_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4404a4080b390891)) u_p41_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g4_o5), .O6(u_p41_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h4404a4080b390891)) u_p41_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g4_o5), .o6(u_p41_g4_o6));
`endif
  wire u_p41_g5_o5, u_p41_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc0118406100800d9)) u_p41_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g5_o5), .O6(u_p41_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hc0118406100800d9)) u_p41_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g5_o5), .o6(u_p41_g5_o6));
`endif
  wire u_p41_g6_o5, u_p41_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h286c000893010596)) u_p41_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g6_o5), .O6(u_p41_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h286c000893010596)) u_p41_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g6_o5), .o6(u_p41_g6_o6));
`endif
  wire u_p41_g7_o5, u_p41_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd8520431012da902)) u_p41_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g7_o5), .O6(u_p41_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'hd8520431012da902)) u_p41_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g7_o5), .o6(u_p41_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[41] = u_p41_g0_o5; lane_o6[41] = u_p41_g0_o6; end
      3'd1: begin lane_o5[41] = u_p41_g1_o5; lane_o6[41] = u_p41_g1_o6; end
      3'd2: begin lane_o5[41] = u_p41_g2_o5; lane_o6[41] = u_p41_g2_o6; end
      3'd3: begin lane_o5[41] = u_p41_g3_o5; lane_o6[41] = u_p41_g3_o6; end
      3'd4: begin lane_o5[41] = u_p41_g4_o5; lane_o6[41] = u_p41_g4_o6; end
      3'd5: begin lane_o5[41] = u_p41_g5_o5; lane_o6[41] = u_p41_g5_o6; end
      3'd6: begin lane_o5[41] = u_p41_g6_o5; lane_o6[41] = u_p41_g6_o6; end
      3'd7: begin lane_o5[41] = u_p41_g7_o5; lane_o6[41] = u_p41_g7_o6; end
      default: begin lane_o5[41] = 1'b0; lane_o6[41] = 1'b0; end
    endcase
  end
  wire u_p42_g0_o5, u_p42_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha04017665f8b2088)) u_p42_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g0_o5), .O6(u_p42_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha04017665f8b2088)) u_p42_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g0_o5), .o6(u_p42_g0_o6));
`endif
  wire u_p42_g1_o5, u_p42_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1c27a030c2804c0b)) u_p42_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g1_o5), .O6(u_p42_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h1c27a030c2804c0b)) u_p42_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g1_o5), .o6(u_p42_g1_o6));
`endif
  wire u_p42_g2_o5, u_p42_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h930c04c208335818)) u_p42_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g2_o5), .O6(u_p42_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h930c04c208335818)) u_p42_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g2_o5), .o6(u_p42_g2_o6));
`endif
  wire u_p42_g3_o5, u_p42_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h039c84a834605041)) u_p42_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g3_o5), .O6(u_p42_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h039c84a834605041)) u_p42_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g3_o5), .o6(u_p42_g3_o6));
`endif
  wire u_p42_g4_o5, u_p42_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0001800088020840)) u_p42_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g4_o5), .O6(u_p42_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0001800088020840)) u_p42_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g4_o5), .o6(u_p42_g4_o6));
`endif
  wire u_p42_g5_o5, u_p42_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h18001000013001d1)) u_p42_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g5_o5), .O6(u_p42_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h18001000013001d1)) u_p42_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g5_o5), .o6(u_p42_g5_o6));
`endif
  wire u_p42_g6_o5, u_p42_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000a06002044007)) u_p42_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g6_o5), .O6(u_p42_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000a06002044007)) u_p42_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g6_o5), .o6(u_p42_g6_o6));
`endif
  wire u_p42_g7_o5, u_p42_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0150005002880285)) u_p42_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g7_o5), .O6(u_p42_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0150005002880285)) u_p42_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g7_o5), .o6(u_p42_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[42] = u_p42_g0_o5; lane_o6[42] = u_p42_g0_o6; end
      3'd1: begin lane_o5[42] = u_p42_g1_o5; lane_o6[42] = u_p42_g1_o6; end
      3'd2: begin lane_o5[42] = u_p42_g2_o5; lane_o6[42] = u_p42_g2_o6; end
      3'd3: begin lane_o5[42] = u_p42_g3_o5; lane_o6[42] = u_p42_g3_o6; end
      3'd4: begin lane_o5[42] = u_p42_g4_o5; lane_o6[42] = u_p42_g4_o6; end
      3'd5: begin lane_o5[42] = u_p42_g5_o5; lane_o6[42] = u_p42_g5_o6; end
      3'd6: begin lane_o5[42] = u_p42_g6_o5; lane_o6[42] = u_p42_g6_o6; end
      3'd7: begin lane_o5[42] = u_p42_g7_o5; lane_o6[42] = u_p42_g7_o6; end
      default: begin lane_o5[42] = 1'b0; lane_o6[42] = 1'b0; end
    endcase
  end
  wire u_p43_g0_o5, u_p43_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h208403060c110880)) u_p43_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g0_o5), .O6(u_p43_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h208403060c110880)) u_p43_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g0_o5), .o6(u_p43_g0_o6));
`endif
  wire u_p43_g1_o5, u_p43_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1b55a040040a1501)) u_p43_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g1_o5), .O6(u_p43_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h1b55a040040a1501)) u_p43_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g1_o5), .o6(u_p43_g1_o6));
`endif
  wire u_p43_g2_o5, u_p43_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9201404704182020)) u_p43_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g2_o5), .O6(u_p43_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h9201404704182020)) u_p43_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g2_o5), .o6(u_p43_g2_o6));
`endif
  wire u_p43_g3_o5, u_p43_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9028042168048000)) u_p43_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g3_o5), .O6(u_p43_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h9028042168048000)) u_p43_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g3_o5), .o6(u_p43_g3_o6));
`endif
  wire u_p43_g4_o5, u_p43_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd4043400098001e0)) u_p43_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g4_o5), .O6(u_p43_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'hd4043400098001e0)) u_p43_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g4_o5), .o6(u_p43_g4_o6));
`endif
  wire u_p43_g5_o5, u_p43_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h000e48000ab01575)) u_p43_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g5_o5), .O6(u_p43_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h000e48000ab01575)) u_p43_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g5_o5), .o6(u_p43_g5_o6));
`endif
  wire u_p43_g6_o5, u_p43_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2010895094432200)) u_p43_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g6_o5), .O6(u_p43_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h2010895094432200)) u_p43_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g6_o5), .o6(u_p43_g6_o6));
`endif
  wire u_p43_g7_o5, u_p43_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h04022261c19c0002)) u_p43_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g7_o5), .O6(u_p43_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h04022261c19c0002)) u_p43_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g7_o5), .o6(u_p43_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[43] = u_p43_g0_o5; lane_o6[43] = u_p43_g0_o6; end
      3'd1: begin lane_o5[43] = u_p43_g1_o5; lane_o6[43] = u_p43_g1_o6; end
      3'd2: begin lane_o5[43] = u_p43_g2_o5; lane_o6[43] = u_p43_g2_o6; end
      3'd3: begin lane_o5[43] = u_p43_g3_o5; lane_o6[43] = u_p43_g3_o6; end
      3'd4: begin lane_o5[43] = u_p43_g4_o5; lane_o6[43] = u_p43_g4_o6; end
      3'd5: begin lane_o5[43] = u_p43_g5_o5; lane_o6[43] = u_p43_g5_o6; end
      3'd6: begin lane_o5[43] = u_p43_g6_o5; lane_o6[43] = u_p43_g6_o6; end
      3'd7: begin lane_o5[43] = u_p43_g7_o5; lane_o6[43] = u_p43_g7_o6; end
      default: begin lane_o5[43] = 1'b0; lane_o6[43] = 1'b0; end
    endcase
  end
  wire u_p44_g0_o5, u_p44_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a0088a820591144)) u_p44_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g0_o5), .O6(u_p44_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a0088a820591144)) u_p44_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g0_o5), .o6(u_p44_g0_o6));
`endif
  wire u_p44_g1_o5, u_p44_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6c084c030074a004)) u_p44_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g1_o5), .O6(u_p44_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h6c084c030074a004)) u_p44_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g1_o5), .o6(u_p44_g1_o6));
`endif
  wire u_p44_g2_o5, u_p44_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00ba21d072400607)) u_p44_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g2_o5), .O6(u_p44_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h00ba21d072400607)) u_p44_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g2_o5), .o6(u_p44_g2_o6));
`endif
  wire u_p44_g3_o5, u_p44_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h18644840e1818008)) u_p44_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g3_o5), .O6(u_p44_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h18644840e1818008)) u_p44_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g3_o5), .o6(u_p44_g3_o6));
`endif
  wire u_p44_g4_o5, u_p44_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he080030106519800)) u_p44_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g4_o5), .O6(u_p44_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'he080030106519800)) u_p44_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g4_o5), .o6(u_p44_g4_o6));
`endif
  wire u_p44_g5_o5, u_p44_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h226000501c086100)) u_p44_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g5_o5), .O6(u_p44_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h226000501c086100)) u_p44_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g5_o5), .o6(u_p44_g5_o6));
`endif
  wire u_p44_g6_o5, u_p44_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h41010200002a3500)) u_p44_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g6_o5), .O6(u_p44_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h41010200002a3500)) u_p44_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g6_o5), .o6(u_p44_g6_o6));
`endif
  wire u_p44_g7_o5, u_p44_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h04a2c2813044206a)) u_p44_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g7_o5), .O6(u_p44_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h04a2c2813044206a)) u_p44_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g7_o5), .o6(u_p44_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[44] = u_p44_g0_o5; lane_o6[44] = u_p44_g0_o6; end
      3'd1: begin lane_o5[44] = u_p44_g1_o5; lane_o6[44] = u_p44_g1_o6; end
      3'd2: begin lane_o5[44] = u_p44_g2_o5; lane_o6[44] = u_p44_g2_o6; end
      3'd3: begin lane_o5[44] = u_p44_g3_o5; lane_o6[44] = u_p44_g3_o6; end
      3'd4: begin lane_o5[44] = u_p44_g4_o5; lane_o6[44] = u_p44_g4_o6; end
      3'd5: begin lane_o5[44] = u_p44_g5_o5; lane_o6[44] = u_p44_g5_o6; end
      3'd6: begin lane_o5[44] = u_p44_g6_o5; lane_o6[44] = u_p44_g6_o6; end
      3'd7: begin lane_o5[44] = u_p44_g7_o5; lane_o6[44] = u_p44_g7_o6; end
      default: begin lane_o5[44] = 1'b0; lane_o6[44] = 1'b0; end
    endcase
  end
  wire u_p45_g0_o5, u_p45_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0e0500c8a1608104)) u_p45_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g0_o5), .O6(u_p45_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0e0500c8a1608104)) u_p45_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g0_o5), .o6(u_p45_g0_o6));
`endif
  wire u_p45_g1_o5, u_p45_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h27909d0610042000)) u_p45_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g1_o5), .O6(u_p45_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h27909d0610042000)) u_p45_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g1_o5), .o6(u_p45_g1_o6));
`endif
  wire u_p45_g2_o5, u_p45_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c10200030430653)) u_p45_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g2_o5), .O6(u_p45_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c10200030430653)) u_p45_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g2_o5), .o6(u_p45_g2_o6));
`endif
  wire u_p45_g3_o5, u_p45_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00425049088c05a2)) u_p45_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g3_o5), .O6(u_p45_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h00425049088c05a2)) u_p45_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g3_o5), .o6(u_p45_g3_o6));
`endif
  wire u_p45_g4_o5, u_p45_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h83085140404086a0)) u_p45_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g4_o5), .O6(u_p45_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h83085140404086a0)) u_p45_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g4_o5), .o6(u_p45_g4_o6));
`endif
  wire u_p45_g5_o5, u_p45_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h301c485842000400)) u_p45_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g5_o5), .O6(u_p45_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h301c485842000400)) u_p45_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g5_o5), .o6(u_p45_g5_o6));
`endif
  wire u_p45_g6_o5, u_p45_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h03801001e8508440)) u_p45_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g6_o5), .O6(u_p45_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h03801001e8508440)) u_p45_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g6_o5), .o6(u_p45_g6_o6));
`endif
  wire u_p45_g7_o5, u_p45_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10e01015ef0440c0)) u_p45_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g7_o5), .O6(u_p45_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h10e01015ef0440c0)) u_p45_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g7_o5), .o6(u_p45_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[45] = u_p45_g0_o5; lane_o6[45] = u_p45_g0_o6; end
      3'd1: begin lane_o5[45] = u_p45_g1_o5; lane_o6[45] = u_p45_g1_o6; end
      3'd2: begin lane_o5[45] = u_p45_g2_o5; lane_o6[45] = u_p45_g2_o6; end
      3'd3: begin lane_o5[45] = u_p45_g3_o5; lane_o6[45] = u_p45_g3_o6; end
      3'd4: begin lane_o5[45] = u_p45_g4_o5; lane_o6[45] = u_p45_g4_o6; end
      3'd5: begin lane_o5[45] = u_p45_g5_o5; lane_o6[45] = u_p45_g5_o6; end
      3'd6: begin lane_o5[45] = u_p45_g6_o5; lane_o6[45] = u_p45_g6_o6; end
      3'd7: begin lane_o5[45] = u_p45_g7_o5; lane_o6[45] = u_p45_g7_o6; end
      default: begin lane_o5[45] = 1'b0; lane_o6[45] = 1'b0; end
    endcase
  end
  wire u_p46_g0_o5, u_p46_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20888d040a070240)) u_p46_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g0_o5), .O6(u_p46_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h20888d040a070240)) u_p46_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g0_o5), .o6(u_p46_g0_o6));
`endif
  wire u_p46_g1_o5, u_p46_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd0c24400231c1a03)) u_p46_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g1_o5), .O6(u_p46_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hd0c24400231c1a03)) u_p46_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g1_o5), .o6(u_p46_g1_o6));
`endif
  wire u_p46_g2_o5, u_p46_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2066c5128e000004)) u_p46_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g2_o5), .O6(u_p46_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h2066c5128e000004)) u_p46_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g2_o5), .o6(u_p46_g2_o6));
`endif
  wire u_p46_g3_o5, u_p46_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3a0e09260040d001)) u_p46_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g3_o5), .O6(u_p46_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h3a0e09260040d001)) u_p46_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g3_o5), .o6(u_p46_g3_o6));
`endif
  wire u_p46_g4_o5, u_p46_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4080062200015000)) u_p46_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g4_o5), .O6(u_p46_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h4080062200015000)) u_p46_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g4_o5), .o6(u_p46_g4_o6));
`endif
  wire u_p46_g5_o5, u_p46_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8220046005180801)) u_p46_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g5_o5), .O6(u_p46_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h8220046005180801)) u_p46_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g5_o5), .o6(u_p46_g5_o6));
`endif
  wire u_p46_g6_o5, u_p46_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00440a0002091000)) u_p46_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g6_o5), .O6(u_p46_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h00440a0002091000)) u_p46_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g6_o5), .o6(u_p46_g6_o6));
`endif
  wire u_p46_g7_o5, u_p46_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h100044810004280a)) u_p46_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g7_o5), .O6(u_p46_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h100044810004280a)) u_p46_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g7_o5), .o6(u_p46_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[46] = u_p46_g0_o5; lane_o6[46] = u_p46_g0_o6; end
      3'd1: begin lane_o5[46] = u_p46_g1_o5; lane_o6[46] = u_p46_g1_o6; end
      3'd2: begin lane_o5[46] = u_p46_g2_o5; lane_o6[46] = u_p46_g2_o6; end
      3'd3: begin lane_o5[46] = u_p46_g3_o5; lane_o6[46] = u_p46_g3_o6; end
      3'd4: begin lane_o5[46] = u_p46_g4_o5; lane_o6[46] = u_p46_g4_o6; end
      3'd5: begin lane_o5[46] = u_p46_g5_o5; lane_o6[46] = u_p46_g5_o6; end
      3'd6: begin lane_o5[46] = u_p46_g6_o5; lane_o6[46] = u_p46_g6_o6; end
      3'd7: begin lane_o5[46] = u_p46_g7_o5; lane_o6[46] = u_p46_g7_o6; end
      default: begin lane_o5[46] = 1'b0; lane_o6[46] = 1'b0; end
    endcase
  end
  wire u_p47_g0_o5, u_p47_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha048ad0406010040)) u_p47_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g0_o5), .O6(u_p47_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha048ad0406010040)) u_p47_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g0_o5), .o6(u_p47_g0_o6));
`endif
  wire u_p47_g1_o5, u_p47_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h580160c007b0030f)) u_p47_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g1_o5), .O6(u_p47_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h580160c007b0030f)) u_p47_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g1_o5), .o6(u_p47_g1_o6));
`endif
  wire u_p47_g2_o5, u_p47_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb20704420dd8102c)) u_p47_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g2_o5), .O6(u_p47_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'hb20704420dd8102c)) u_p47_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g2_o5), .o6(u_p47_g2_o6));
`endif
  wire u_p47_g3_o5, u_p47_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1b0c05a260115001)) u_p47_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g3_o5), .O6(u_p47_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h1b0c05a260115001)) u_p47_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g3_o5), .o6(u_p47_g3_o6));
`endif
  wire u_p47_g4_o5, u_p47_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h994998d100140128)) u_p47_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g4_o5), .O6(u_p47_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h994998d100140128)) u_p47_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g4_o5), .o6(u_p47_g4_o6));
`endif
  wire u_p47_g5_o5, u_p47_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a95611061600028)) u_p47_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g5_o5), .O6(u_p47_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a95611061600028)) u_p47_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g5_o5), .o6(u_p47_g5_o6));
`endif
  wire u_p47_g6_o5, u_p47_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0126100b90014a60)) u_p47_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g6_o5), .O6(u_p47_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0126100b90014a60)) u_p47_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g6_o5), .o6(u_p47_g6_o6));
`endif
  wire u_p47_g7_o5, u_p47_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h182c20984102c001)) u_p47_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g7_o5), .O6(u_p47_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h182c20984102c001)) u_p47_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g7_o5), .o6(u_p47_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[47] = u_p47_g0_o5; lane_o6[47] = u_p47_g0_o6; end
      3'd1: begin lane_o5[47] = u_p47_g1_o5; lane_o6[47] = u_p47_g1_o6; end
      3'd2: begin lane_o5[47] = u_p47_g2_o5; lane_o6[47] = u_p47_g2_o6; end
      3'd3: begin lane_o5[47] = u_p47_g3_o5; lane_o6[47] = u_p47_g3_o6; end
      3'd4: begin lane_o5[47] = u_p47_g4_o5; lane_o6[47] = u_p47_g4_o6; end
      3'd5: begin lane_o5[47] = u_p47_g5_o5; lane_o6[47] = u_p47_g5_o6; end
      3'd6: begin lane_o5[47] = u_p47_g6_o5; lane_o6[47] = u_p47_g6_o6; end
      3'd7: begin lane_o5[47] = u_p47_g7_o5; lane_o6[47] = u_p47_g7_o6; end
      default: begin lane_o5[47] = 1'b0; lane_o6[47] = 1'b0; end
    endcase
  end
  wire u_p48_g0_o5, u_p48_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h448110f0a9644e0d)) u_p48_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g0_o5), .O6(u_p48_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h448110f0a9644e0d)) u_p48_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g0_o5), .o6(u_p48_g0_o6));
`endif
  wire u_p48_g1_o5, u_p48_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h06d4af37a90a00c8)) u_p48_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g1_o5), .O6(u_p48_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h06d4af37a90a00c8)) u_p48_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g1_o5), .o6(u_p48_g1_o6));
`endif
  wire u_p48_g2_o5, u_p48_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2cda8908d30564d6)) u_p48_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g2_o5), .O6(u_p48_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h2cda8908d30564d6)) u_p48_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g2_o5), .o6(u_p48_g2_o6));
`endif
  wire u_p48_g3_o5, u_p48_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf0638a09089c25b6)) u_p48_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g3_o5), .O6(u_p48_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hf0638a09089c25b6)) u_p48_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g3_o5), .o6(u_p48_g3_o6));
`endif
  wire u_p48_g4_o5, u_p48_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'habc8fa1254150169)) u_p48_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g4_o5), .O6(u_p48_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'habc8fa1254150169)) u_p48_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g4_o5), .o6(u_p48_g4_o6));
`endif
  wire u_p48_g5_o5, u_p48_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h201e6af0df60950f)) u_p48_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g5_o5), .O6(u_p48_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h201e6af0df60950f)) u_p48_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g5_o5), .o6(u_p48_g5_o6));
`endif
  wire u_p48_g6_o5, u_p48_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7122b9388ad146c3)) u_p48_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g6_o5), .O6(u_p48_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h7122b9388ad146c3)) u_p48_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g6_o5), .o6(u_p48_g6_o6));
`endif
  wire u_p48_g7_o5, u_p48_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12593b7eeca2c401)) u_p48_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g7_o5), .O6(u_p48_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h12593b7eeca2c401)) u_p48_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g7_o5), .o6(u_p48_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[48] = u_p48_g0_o5; lane_o6[48] = u_p48_g0_o6; end
      3'd1: begin lane_o5[48] = u_p48_g1_o5; lane_o6[48] = u_p48_g1_o6; end
      3'd2: begin lane_o5[48] = u_p48_g2_o5; lane_o6[48] = u_p48_g2_o6; end
      3'd3: begin lane_o5[48] = u_p48_g3_o5; lane_o6[48] = u_p48_g3_o6; end
      3'd4: begin lane_o5[48] = u_p48_g4_o5; lane_o6[48] = u_p48_g4_o6; end
      3'd5: begin lane_o5[48] = u_p48_g5_o5; lane_o6[48] = u_p48_g5_o6; end
      3'd6: begin lane_o5[48] = u_p48_g6_o5; lane_o6[48] = u_p48_g6_o6; end
      3'd7: begin lane_o5[48] = u_p48_g7_o5; lane_o6[48] = u_p48_g7_o6; end
      default: begin lane_o5[48] = 1'b0; lane_o6[48] = 1'b0; end
    endcase
  end
  wire u_p49_g0_o5, u_p49_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha9624c0c0681a1f2)) u_p49_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g0_o5), .O6(u_p49_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha9624c0c0681a1f2)) u_p49_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g0_o5), .o6(u_p49_g0_o6));
`endif
  wire u_p49_g1_o5, u_p49_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hec0a00c812f4fb37)) u_p49_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g1_o5), .O6(u_p49_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hec0a00c812f4fb37)) u_p49_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g1_o5), .o6(u_p49_g1_o6));
`endif
  wire u_p49_g2_o5, u_p49_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h902444d62c5a0a08)) u_p49_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g2_o5), .O6(u_p49_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h902444d62c5a0a08)) u_p49_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g2_o5), .o6(u_p49_g2_o6));
`endif
  wire u_p49_g3_o5, u_p49_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0e1c65d670238a01)) u_p49_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g3_o5), .O6(u_p49_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0e1c65d670238a01)) u_p49_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g3_o5), .o6(u_p49_g3_o6));
`endif
  wire u_p49_g4_o5, u_p49_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2b4fec0a94901261)) u_p49_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g4_o5), .O6(u_p49_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h2b4fec0a94901261)) u_p49_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g4_o5), .o6(u_p49_g4_o6));
`endif
  wire u_p49_g5_o5, u_p49_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha29a6ad05d61950f)) u_p49_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g5_o5), .O6(u_p49_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'ha29a6ad05d61950f)) u_p49_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g5_o5), .o6(u_p49_g5_o6));
`endif
  wire u_p49_g6_o5, u_p49_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h512375048ecc02e1)) u_p49_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g6_o5), .O6(u_p49_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h512375048ecc02e1)) u_p49_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g6_o5), .o6(u_p49_g6_o6));
`endif
  wire u_p49_g7_o5, u_p49_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h915079566eab86a9)) u_p49_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g7_o5), .O6(u_p49_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h915079566eab86a9)) u_p49_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g7_o5), .o6(u_p49_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[49] = u_p49_g0_o5; lane_o6[49] = u_p49_g0_o6; end
      3'd1: begin lane_o5[49] = u_p49_g1_o5; lane_o6[49] = u_p49_g1_o6; end
      3'd2: begin lane_o5[49] = u_p49_g2_o5; lane_o6[49] = u_p49_g2_o6; end
      3'd3: begin lane_o5[49] = u_p49_g3_o5; lane_o6[49] = u_p49_g3_o6; end
      3'd4: begin lane_o5[49] = u_p49_g4_o5; lane_o6[49] = u_p49_g4_o6; end
      3'd5: begin lane_o5[49] = u_p49_g5_o5; lane_o6[49] = u_p49_g5_o6; end
      3'd6: begin lane_o5[49] = u_p49_g6_o5; lane_o6[49] = u_p49_g6_o6; end
      3'd7: begin lane_o5[49] = u_p49_g7_o5; lane_o6[49] = u_p49_g7_o6; end
      default: begin lane_o5[49] = 1'b0; lane_o6[49] = 1'b0; end
    endcase
  end
  wire u_p50_g0_o5, u_p50_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h081122f2c16e4c0c)) u_p50_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g0_o5), .O6(u_p50_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h081122f2c16e4c0c)) u_p50_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g0_o5), .o6(u_p50_g0_o6));
`endif
  wire u_p50_g1_o5, u_p50_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h06458721d82a405a)) u_p50_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g1_o5), .O6(u_p50_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h06458721d82a405a)) u_p50_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g1_o5), .o6(u_p50_g1_o6));
`endif
  wire u_p50_g2_o5, u_p50_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8c98092862056446)) u_p50_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g2_o5), .O6(u_p50_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h8c98092862056446)) u_p50_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g2_o5), .o6(u_p50_g2_o6));
`endif
  wire u_p50_g3_o5, u_p50_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6a01c828005c3556)) u_p50_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g3_o5), .O6(u_p50_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h6a01c828005c3556)) u_p50_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g3_o5), .o6(u_p50_g3_o6));
`endif
  wire u_p50_g4_o5, u_p50_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h16103268a92bcc03)) u_p50_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g4_o5), .O6(u_p50_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h16103268a92bcc03)) u_p50_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g4_o5), .o6(u_p50_g4_o6));
`endif
  wire u_p50_g5_o5, u_p50_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5d61950f001a6ab0)) u_p50_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g5_o5), .O6(u_p50_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h5d61950f001a6ab0)) u_p50_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g5_o5), .o6(u_p50_g5_o6));
`endif
  wire u_p50_g6_o5, u_p50_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2acc12801123c55e)) u_p50_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g6_o5), .O6(u_p50_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h2acc12801123c55e)) u_p50_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g6_o5), .o6(u_p50_g6_o6));
`endif
  wire u_p50_g7_o5, u_p50_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he8aa842812447bd6)) u_p50_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g7_o5), .O6(u_p50_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'he8aa842812447bd6)) u_p50_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g7_o5), .o6(u_p50_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[50] = u_p50_g0_o5; lane_o6[50] = u_p50_g0_o6; end
      3'd1: begin lane_o5[50] = u_p50_g1_o5; lane_o6[50] = u_p50_g1_o6; end
      3'd2: begin lane_o5[50] = u_p50_g2_o5; lane_o6[50] = u_p50_g2_o6; end
      3'd3: begin lane_o5[50] = u_p50_g3_o5; lane_o6[50] = u_p50_g3_o6; end
      3'd4: begin lane_o5[50] = u_p50_g4_o5; lane_o6[50] = u_p50_g4_o6; end
      3'd5: begin lane_o5[50] = u_p50_g5_o5; lane_o6[50] = u_p50_g5_o6; end
      3'd6: begin lane_o5[50] = u_p50_g6_o5; lane_o6[50] = u_p50_g6_o6; end
      3'd7: begin lane_o5[50] = u_p50_g7_o5; lane_o6[50] = u_p50_g7_o6; end
      default: begin lane_o5[50] = 1'b0; lane_o6[50] = 1'b0; end
    endcase
  end
  wire u_p51_g0_o5, u_p51_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h189122a2e0680105)) u_p51_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g0_o5), .O6(u_p51_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h189122a2e0680105)) u_p51_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g0_o5), .o6(u_p51_g0_o6));
`endif
  wire u_p51_g1_o5, u_p51_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02441521802a024a)) u_p51_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g1_o5), .O6(u_p51_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h02441521802a024a)) u_p51_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g1_o5), .o6(u_p51_g1_o6));
`endif
  wire u_p51_g2_o5, u_p51_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h84d80a085227c447)) u_p51_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g2_o5), .O6(u_p51_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h84d80a085227c447)) u_p51_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g2_o5), .o6(u_p51_g2_o6));
`endif
  wire u_p51_g3_o5, u_p51_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb9028028025c3456)) u_p51_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g3_o5), .O6(u_p51_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hb9028028025c3456)) u_p51_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g3_o5), .o6(u_p51_g3_o6));
`endif
  wire u_p51_g4_o5, u_p51_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha94fd812561023a8)) u_p51_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g4_o5), .O6(u_p51_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'ha94fd812561023a8)) u_p51_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g4_o5), .o6(u_p51_g4_o6));
`endif
  wire u_p51_g5_o5, u_p51_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h041e62b0ebe1944d)) u_p51_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g5_o5), .O6(u_p51_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h041e62b0ebe1944d)) u_p51_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g5_o5), .o6(u_p51_g5_o6));
`endif
  wire u_p51_g6_o5, u_p51_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd321854c248c1081)) u_p51_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g6_o5), .O6(u_p51_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'hd321854c248c1081)) u_p51_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g6_o5), .o6(u_p51_g6_o6));
`endif
  wire u_p51_g7_o5, u_p51_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00d16992b82a8429)) u_p51_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g7_o5), .O6(u_p51_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h00d16992b82a8429)) u_p51_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g7_o5), .o6(u_p51_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[51] = u_p51_g0_o5; lane_o6[51] = u_p51_g0_o6; end
      3'd1: begin lane_o5[51] = u_p51_g1_o5; lane_o6[51] = u_p51_g1_o6; end
      3'd2: begin lane_o5[51] = u_p51_g2_o5; lane_o6[51] = u_p51_g2_o6; end
      3'd3: begin lane_o5[51] = u_p51_g3_o5; lane_o6[51] = u_p51_g3_o6; end
      3'd4: begin lane_o5[51] = u_p51_g4_o5; lane_o6[51] = u_p51_g4_o6; end
      3'd5: begin lane_o5[51] = u_p51_g5_o5; lane_o6[51] = u_p51_g5_o6; end
      3'd6: begin lane_o5[51] = u_p51_g6_o5; lane_o6[51] = u_p51_g6_o6; end
      3'd7: begin lane_o5[51] = u_p51_g7_o5; lane_o6[51] = u_p51_g7_o6; end
      default: begin lane_o5[51] = 1'b0; lane_o6[51] = 1'b0; end
    endcase
  end
  wire u_p52_g0_o5, u_p52_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he14c480d0a912272)) u_p52_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g0_o5), .O6(u_p52_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'he14c480d0a912272)) u_p52_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g0_o5), .o6(u_p52_g0_o6));
`endif
  wire u_p52_g1_o5, u_p52_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he02a40cc0ed58f11)) u_p52_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g1_o5), .O6(u_p52_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'he02a40cc0ed58f11)) u_p52_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g1_o5), .o6(u_p52_g1_o6));
`endif
  wire u_p52_g2_o5, u_p52_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h322746468cd899b8)) u_p52_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g2_o5), .O6(u_p52_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h322746468cd899b8)) u_p52_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g2_o5), .o6(u_p52_g2_o6));
`endif
  wire u_p52_g3_o5, u_p52_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1c4c3557e103ca88)) u_p52_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g3_o5), .O6(u_p52_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h1c4c3557e103ca88)) u_p52_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g3_o5), .o6(u_p52_g3_o6));
`endif
  wire u_p52_g4_o5, u_p52_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he8a2180306042500)) u_p52_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g4_o5), .O6(u_p52_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'he8a2180306042500)) u_p52_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g4_o5), .o6(u_p52_g4_o6));
`endif
  wire u_p52_g5_o5, u_p52_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c0c04b022c0c006)) u_p52_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g5_o5), .O6(u_p52_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c0c04b022c0c006)) u_p52_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g5_o5), .o6(u_p52_g5_o6));
`endif
  wire u_p52_g6_o5, u_p52_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h032185564c0c42a1)) u_p52_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g6_o5), .O6(u_p52_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h032185564c0c42a1)) u_p52_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g6_o5), .o6(u_p52_g6_o6));
`endif
  wire u_p52_g7_o5, u_p52_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h021529daf8208421)) u_p52_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g7_o5), .O6(u_p52_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h021529daf8208421)) u_p52_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g7_o5), .o6(u_p52_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[52] = u_p52_g0_o5; lane_o6[52] = u_p52_g0_o6; end
      3'd1: begin lane_o5[52] = u_p52_g1_o5; lane_o6[52] = u_p52_g1_o6; end
      3'd2: begin lane_o5[52] = u_p52_g2_o5; lane_o6[52] = u_p52_g2_o6; end
      3'd3: begin lane_o5[52] = u_p52_g3_o5; lane_o6[52] = u_p52_g3_o6; end
      3'd4: begin lane_o5[52] = u_p52_g4_o5; lane_o6[52] = u_p52_g4_o6; end
      3'd5: begin lane_o5[52] = u_p52_g5_o5; lane_o6[52] = u_p52_g5_o6; end
      3'd6: begin lane_o5[52] = u_p52_g6_o5; lane_o6[52] = u_p52_g6_o6; end
      3'd7: begin lane_o5[52] = u_p52_g7_o5; lane_o6[52] = u_p52_g7_o6; end
      default: begin lane_o5[52] = 1'b0; lane_o6[52] = 1'b0; end
    endcase
  end
  wire u_p53_g0_o5, u_p53_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h916c4c4c24913332)) u_p53_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g0_o5), .O6(u_p53_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h916c4c4c24913332)) u_p53_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g0_o5), .o6(u_p53_g0_o6));
`endif
  wire u_p53_g1_o5, u_p53_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he1c200481c159da1)) u_p53_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g1_o5), .O6(u_p53_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'he1c200481c159da1)) u_p53_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g1_o5), .o6(u_p53_g1_o6));
`endif
  wire u_p53_g2_o5, u_p53_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h43054442849a8938)) u_p53_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g2_o5), .O6(u_p53_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h43054442849a8938)) u_p53_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g2_o5), .o6(u_p53_g2_o6));
`endif
  wire u_p53_g3_o5, u_p53_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h087c155773038a28)) u_p53_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g3_o5), .O6(u_p53_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h087c155773038a28)) u_p53_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g3_o5), .o6(u_p53_g3_o6));
`endif
  wire u_p53_g4_o5, u_p53_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h69c1bc9706240328)) u_p53_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g4_o5), .O6(u_p53_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h69c1bc9706240328)) u_p53_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g4_o5), .o6(u_p53_g4_o6));
`endif
  wire u_p53_g5_o5, u_p53_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h000876b021f1884e)) u_p53_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g5_o5), .O6(u_p53_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h000876b021f1884e)) u_p53_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g5_o5), .o6(u_p53_g5_o6));
`endif
  wire u_p53_g6_o5, u_p53_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8022a55669c44aa9)) u_p53_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g6_o5), .O6(u_p53_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8022a55669c44aa9)) u_p53_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g6_o5), .o6(u_p53_g6_o6));
`endif
  wire u_p53_g7_o5, u_p53_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h294529d2d0a28005)) u_p53_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g7_o5), .O6(u_p53_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h294529d2d0a28005)) u_p53_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g7_o5), .o6(u_p53_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[53] = u_p53_g0_o5; lane_o6[53] = u_p53_g0_o6; end
      3'd1: begin lane_o5[53] = u_p53_g1_o5; lane_o6[53] = u_p53_g1_o6; end
      3'd2: begin lane_o5[53] = u_p53_g2_o5; lane_o6[53] = u_p53_g2_o6; end
      3'd3: begin lane_o5[53] = u_p53_g3_o5; lane_o6[53] = u_p53_g3_o6; end
      3'd4: begin lane_o5[53] = u_p53_g4_o5; lane_o6[53] = u_p53_g4_o6; end
      3'd5: begin lane_o5[53] = u_p53_g5_o5; lane_o6[53] = u_p53_g5_o6; end
      3'd6: begin lane_o5[53] = u_p53_g6_o5; lane_o6[53] = u_p53_g6_o6; end
      3'd7: begin lane_o5[53] = u_p53_g7_o5; lane_o6[53] = u_p53_g7_o6; end
      default: begin lane_o5[53] = 1'b0; lane_o6[53] = 1'b0; end
    endcase
  end
  wire u_p54_g0_o5, u_p54_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hba6e48494491b3a0)) u_p54_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g0_o5), .O6(u_p54_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hba6e48494491b3a0)) u_p54_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g0_o5), .o6(u_p54_g0_o6));
`endif
  wire u_p54_g1_o5, u_p54_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha12a084806441525)) u_p54_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g1_o5), .O6(u_p54_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'ha12a084806441525)) u_p54_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g1_o5), .o6(u_p54_g1_o6));
`endif
  wire u_p54_g2_o5, u_p54_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5a20748324d28818)) u_p54_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g2_o5), .O6(u_p54_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h5a20748324d28818)) u_p54_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g2_o5), .o6(u_p54_g2_o6));
`endif
  wire u_p54_g3_o5, u_p54_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00581116ee028828)) u_p54_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g3_o5), .O6(u_p54_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h00581116ee028828)) u_p54_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g3_o5), .o6(u_p54_g3_o6));
`endif
  wire u_p54_g4_o5, u_p54_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h34930ca782409108)) u_p54_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g4_o5), .O6(u_p54_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h34930ca782409108)) u_p54_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g4_o5), .o6(u_p54_g4_o6));
`endif
  wire u_p54_g5_o5, u_p54_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h008004a0205b4840)) u_p54_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g5_o5), .O6(u_p54_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h008004a0205b4840)) u_p54_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g5_o5), .o6(u_p54_g5_o6));
`endif
  wire u_p54_g6_o5, u_p54_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h81d0401c400e31a0)) u_p54_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g6_o5), .O6(u_p54_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h81d0401c400e31a0)) u_p54_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g6_o5), .o6(u_p54_g6_o6));
`endif
  wire u_p54_g7_o5, u_p54_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'had00048150100320)) u_p54_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g7_o5), .O6(u_p54_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'had00048150100320)) u_p54_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g7_o5), .o6(u_p54_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[54] = u_p54_g0_o5; lane_o6[54] = u_p54_g0_o6; end
      3'd1: begin lane_o5[54] = u_p54_g1_o5; lane_o6[54] = u_p54_g1_o6; end
      3'd2: begin lane_o5[54] = u_p54_g2_o5; lane_o6[54] = u_p54_g2_o6; end
      3'd3: begin lane_o5[54] = u_p54_g3_o5; lane_o6[54] = u_p54_g3_o6; end
      3'd4: begin lane_o5[54] = u_p54_g4_o5; lane_o6[54] = u_p54_g4_o6; end
      3'd5: begin lane_o5[54] = u_p54_g5_o5; lane_o6[54] = u_p54_g5_o6; end
      3'd6: begin lane_o5[54] = u_p54_g6_o5; lane_o6[54] = u_p54_g6_o6; end
      3'd7: begin lane_o5[54] = u_p54_g7_o5; lane_o6[54] = u_p54_g7_o6; end
      default: begin lane_o5[54] = 1'b0; lane_o6[54] = 1'b0; end
    endcase
  end
  wire u_p55_g0_o5, u_p55_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h516c4c0da2119272)) u_p55_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g0_o5), .O6(u_p55_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h516c4c0da2119272)) u_p55_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g0_o5), .o6(u_p55_g0_o6));
`endif
  wire u_p55_g1_o5, u_p55_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc2c2404c0c35ae33)) u_p55_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g1_o5), .O6(u_p55_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hc2c2404c0c35ae33)) u_p55_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g1_o5), .o6(u_p55_g1_o6));
`endif
  wire u_p55_g2_o5, u_p55_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h012344039e18ab28)) u_p55_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g2_o5), .O6(u_p55_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h012344039e18ab28)) u_p55_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g2_o5), .o6(u_p55_g2_o6));
`endif
  wire u_p55_g3_o5, u_p55_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hac60345741838988)) u_p55_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g3_o5), .O6(u_p55_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hac60345741838988)) u_p55_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g3_o5), .o6(u_p55_g3_o6));
`endif
  wire u_p55_g4_o5, u_p55_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h50112685a264d15a)) u_p55_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g4_o5), .O6(u_p55_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h50112685a264d15a)) u_p55_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g4_o5), .o6(u_p55_g4_o6));
`endif
  wire u_p55_g5_o5, u_p55_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h82c00594351d8a00)) u_p55_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g5_o5), .O6(u_p55_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h82c00594351d8a00)) u_p55_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g5_o5), .o6(u_p55_g5_o6));
`endif
  wire u_p55_g6_o5, u_p55_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h21564013d209bfe0)) u_p55_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g6_o5), .O6(u_p55_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h21564013d209bfe0)) u_p55_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g6_o5), .o6(u_p55_g6_o6));
`endif
  wire u_p55_g7_o5, u_p55_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'haf0cb82f00930300)) u_p55_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g7_o5), .O6(u_p55_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'haf0cb82f00930300)) u_p55_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g7_o5), .o6(u_p55_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[55] = u_p55_g0_o5; lane_o6[55] = u_p55_g0_o6; end
      3'd1: begin lane_o5[55] = u_p55_g1_o5; lane_o6[55] = u_p55_g1_o6; end
      3'd2: begin lane_o5[55] = u_p55_g2_o5; lane_o6[55] = u_p55_g2_o6; end
      3'd3: begin lane_o5[55] = u_p55_g3_o5; lane_o6[55] = u_p55_g3_o6; end
      3'd4: begin lane_o5[55] = u_p55_g4_o5; lane_o6[55] = u_p55_g4_o6; end
      3'd5: begin lane_o5[55] = u_p55_g5_o5; lane_o6[55] = u_p55_g5_o6; end
      3'd6: begin lane_o5[55] = u_p55_g6_o5; lane_o6[55] = u_p55_g6_o6; end
      3'd7: begin lane_o5[55] = u_p55_g7_o5; lane_o6[55] = u_p55_g7_o6; end
      default: begin lane_o5[55] = 1'b0; lane_o6[55] = 1'b0; end
    endcase
  end
  wire u_p56_g0_o5, u_p56_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha048510208852ee0)) u_p56_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g0_o5), .O6(u_p56_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha048510208852ee0)) u_p56_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g0_o5), .o6(u_p56_g0_o6));
`endif
  wire u_p56_g1_o5, u_p56_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h112c280022905536)) u_p56_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g1_o5), .O6(u_p56_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h112c280022905536)) u_p56_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g1_o5), .o6(u_p56_g1_o6));
`endif
  wire u_p56_g2_o5, u_p56_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7202866385d00008)) u_p56_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g2_o5), .O6(u_p56_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h7202866385d00008)) u_p56_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g2_o5), .o6(u_p56_g2_o6));
`endif
  wire u_p56_g3_o5, u_p56_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h029a0300ac405009)) u_p56_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g3_o5), .O6(u_p56_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h029a0300ac405009)) u_p56_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g3_o5), .o6(u_p56_g3_o6));
`endif
  wire u_p56_g4_o5, u_p56_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h048007a0c302d800)) u_p56_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g4_o5), .O6(u_p56_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h048007a0c302d800)) u_p56_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g4_o5), .o6(u_p56_g4_o6));
`endif
  wire u_p56_g5_o5, u_p56_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h32c11224040a6480)) u_p56_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g5_o5), .O6(u_p56_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h32c11224040a6480)) u_p56_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g5_o5), .o6(u_p56_g5_o6));
`endif
  wire u_p56_g6_o5, u_p56_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h86010e0000663194)) u_p56_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g6_o5), .O6(u_p56_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h86010e0000663194)) u_p56_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g6_o5), .o6(u_p56_g6_o6));
`endif
  wire u_p56_g7_o5, u_p56_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'had804c0110502100)) u_p56_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g7_o5), .O6(u_p56_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'had804c0110502100)) u_p56_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g7_o5), .o6(u_p56_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[56] = u_p56_g0_o5; lane_o6[56] = u_p56_g0_o6; end
      3'd1: begin lane_o5[56] = u_p56_g1_o5; lane_o6[56] = u_p56_g1_o6; end
      3'd2: begin lane_o5[56] = u_p56_g2_o5; lane_o6[56] = u_p56_g2_o6; end
      3'd3: begin lane_o5[56] = u_p56_g3_o5; lane_o6[56] = u_p56_g3_o6; end
      3'd4: begin lane_o5[56] = u_p56_g4_o5; lane_o6[56] = u_p56_g4_o6; end
      3'd5: begin lane_o5[56] = u_p56_g5_o5; lane_o6[56] = u_p56_g5_o6; end
      3'd6: begin lane_o5[56] = u_p56_g6_o5; lane_o6[56] = u_p56_g6_o6; end
      3'd7: begin lane_o5[56] = u_p56_g7_o5; lane_o6[56] = u_p56_g7_o6; end
      default: begin lane_o5[56] = 1'b0; lane_o6[56] = 1'b0; end
    endcase
  end
  wire u_p57_g0_o5, u_p57_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0884880a00600045)) u_p57_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g0_o5), .O6(u_p57_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0884880a00600045)) u_p57_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g0_o5), .o6(u_p57_g0_o6));
`endif
  wire u_p57_g1_o5, u_p57_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4610000020042009)) u_p57_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g1_o5), .O6(u_p57_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h4610000020042009)) u_p57_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g1_o5), .o6(u_p57_g1_o6));
`endif
  wire u_p57_g2_o5, u_p57_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10220a0088101060)) u_p57_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g2_o5), .O6(u_p57_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h10220a0088101060)) u_p57_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g2_o5), .o6(u_p57_g2_o6));
`endif
  wire u_p57_g3_o5, u_p57_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h120c448120c12104)) u_p57_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g3_o5), .O6(u_p57_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h120c448120c12104)) u_p57_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g3_o5), .o6(u_p57_g3_o6));
`endif
  wire u_p57_g4_o5, u_p57_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8400d102489008a1)) u_p57_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g4_o5), .O6(u_p57_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h8400d102489008a1)) u_p57_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g4_o5), .o6(u_p57_g4_o6));
`endif
  wire u_p57_g5_o5, u_p57_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h24320808cbc01500)) u_p57_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g5_o5), .O6(u_p57_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h24320808cbc01500)) u_p57_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g5_o5), .o6(u_p57_g5_o6));
`endif
  wire u_p57_g6_o5, u_p57_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8ac941a920060402)) u_p57_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g6_o5), .O6(u_p57_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8ac941a920060402)) u_p57_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g6_o5), .o6(u_p57_g6_o6));
`endif
  wire u_p57_g7_o5, u_p57_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h81d102217c0c0c42)) u_p57_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g7_o5), .O6(u_p57_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h81d102217c0c0c42)) u_p57_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g7_o5), .o6(u_p57_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[57] = u_p57_g0_o5; lane_o6[57] = u_p57_g0_o6; end
      3'd1: begin lane_o5[57] = u_p57_g1_o5; lane_o6[57] = u_p57_g1_o6; end
      3'd2: begin lane_o5[57] = u_p57_g2_o5; lane_o6[57] = u_p57_g2_o6; end
      3'd3: begin lane_o5[57] = u_p57_g3_o5; lane_o6[57] = u_p57_g3_o6; end
      3'd4: begin lane_o5[57] = u_p57_g4_o5; lane_o6[57] = u_p57_g4_o6; end
      3'd5: begin lane_o5[57] = u_p57_g5_o5; lane_o6[57] = u_p57_g5_o6; end
      3'd6: begin lane_o5[57] = u_p57_g6_o5; lane_o6[57] = u_p57_g6_o6; end
      3'd7: begin lane_o5[57] = u_p57_g7_o5; lane_o6[57] = u_p57_g7_o6; end
      default: begin lane_o5[57] = 1'b0; lane_o6[57] = 1'b0; end
    endcase
  end
  wire u_p58_g0_o5, u_p58_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h51110004ac428808)) u_p58_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g0_o5), .O6(u_p58_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h51110004ac428808)) u_p58_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g0_o5), .o6(u_p58_g0_o6));
`endif
  wire u_p58_g1_o5, u_p58_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h06c01504591d806a)) u_p58_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g1_o5), .O6(u_p58_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h06c01504591d806a)) u_p58_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g1_o5), .o6(u_p58_g1_o6));
`endif
  wire u_p58_g2_o5, u_p58_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0910401842003360)) u_p58_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g2_o5), .O6(u_p58_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0910401842003360)) u_p58_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g2_o5), .o6(u_p58_g2_o6));
`endif
  wire u_p58_g3_o5, u_p58_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha400c011105e0780)) u_p58_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g3_o5), .O6(u_p58_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'ha400c011105e0780)) u_p58_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g3_o5), .o6(u_p58_g3_o6));
`endif
  wire u_p58_g4_o5, u_p58_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h72609000080043a1)) u_p58_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g4_o5), .O6(u_p58_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h72609000080043a1)) u_p58_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g4_o5), .o6(u_p58_g4_o6));
`endif
  wire u_p58_g5_o5, u_p58_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4f002506303248d8)) u_p58_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g5_o5), .O6(u_p58_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h4f002506303248d8)) u_p58_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g5_o5), .o6(u_p58_g5_o6));
`endif
  wire u_p58_g6_o5, u_p58_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h086300400380c0b0)) u_p58_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g6_o5), .O6(u_p58_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h086300400380c0b0)) u_p58_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g6_o5), .o6(u_p58_g6_o6));
`endif
  wire u_p58_g7_o5, u_p58_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7014254009a890a1)) u_p58_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g7_o5), .O6(u_p58_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h7014254009a890a1)) u_p58_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g7_o5), .o6(u_p58_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[58] = u_p58_g0_o5; lane_o6[58] = u_p58_g0_o6; end
      3'd1: begin lane_o5[58] = u_p58_g1_o5; lane_o6[58] = u_p58_g1_o6; end
      3'd2: begin lane_o5[58] = u_p58_g2_o5; lane_o6[58] = u_p58_g2_o6; end
      3'd3: begin lane_o5[58] = u_p58_g3_o5; lane_o6[58] = u_p58_g3_o6; end
      3'd4: begin lane_o5[58] = u_p58_g4_o5; lane_o6[58] = u_p58_g4_o6; end
      3'd5: begin lane_o5[58] = u_p58_g5_o5; lane_o6[58] = u_p58_g5_o6; end
      3'd6: begin lane_o5[58] = u_p58_g6_o5; lane_o6[58] = u_p58_g6_o6; end
      3'd7: begin lane_o5[58] = u_p58_g7_o5; lane_o6[58] = u_p58_g7_o6; end
      default: begin lane_o5[58] = 1'b0; lane_o6[58] = 1'b0; end
    endcase
  end
  wire u_p59_g0_o5, u_p59_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8060024148041410)) u_p59_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g0_o5), .O6(u_p59_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h8060024148041410)) u_p59_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g0_o5), .o6(u_p59_g0_o6));
`endif
  wire u_p59_g1_o5, u_p59_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h013b082a02007241)) u_p59_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g1_o5), .O6(u_p59_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h013b082a02007241)) u_p59_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g1_o5), .o6(u_p59_g1_o6));
`endif
  wire u_p59_g2_o5, u_p59_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0e40022180240410)) u_p59_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g2_o5), .O6(u_p59_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0e40022180240410)) u_p59_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g2_o5), .o6(u_p59_g2_o6));
`endif
  wire u_p59_g3_o5, u_p59_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00a60100b00078f8)) u_p59_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g3_o5), .O6(u_p59_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h00a60100b00078f8)) u_p59_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g3_o5), .o6(u_p59_g3_o6));
`endif
  wire u_p59_g4_o5, u_p59_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h003202230448c480)) u_p59_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g4_o5), .O6(u_p59_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h003202230448c480)) u_p59_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g4_o5), .o6(u_p59_g4_o6));
`endif
  wire u_p59_g5_o5, u_p59_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02a0209080115a02)) u_p59_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g5_o5), .O6(u_p59_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h02a0209080115a02)) u_p59_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g5_o5), .o6(u_p59_g5_o6));
`endif
  wire u_p59_g6_o5, u_p59_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1040cc1702090000)) u_p59_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g6_o5), .O6(u_p59_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h1040cc1702090000)) u_p59_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g6_o5), .o6(u_p59_g6_o6));
`endif
  wire u_p59_g7_o5, u_p59_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0403420818540020)) u_p59_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g7_o5), .O6(u_p59_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0403420818540020)) u_p59_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g7_o5), .o6(u_p59_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[59] = u_p59_g0_o5; lane_o6[59] = u_p59_g0_o6; end
      3'd1: begin lane_o5[59] = u_p59_g1_o5; lane_o6[59] = u_p59_g1_o6; end
      3'd2: begin lane_o5[59] = u_p59_g2_o5; lane_o6[59] = u_p59_g2_o6; end
      3'd3: begin lane_o5[59] = u_p59_g3_o5; lane_o6[59] = u_p59_g3_o6; end
      3'd4: begin lane_o5[59] = u_p59_g4_o5; lane_o6[59] = u_p59_g4_o6; end
      3'd5: begin lane_o5[59] = u_p59_g5_o5; lane_o6[59] = u_p59_g5_o6; end
      3'd6: begin lane_o5[59] = u_p59_g6_o5; lane_o6[59] = u_p59_g6_o6; end
      3'd7: begin lane_o5[59] = u_p59_g7_o5; lane_o6[59] = u_p59_g7_o6; end
      default: begin lane_o5[59] = 1'b0; lane_o6[59] = 1'b0; end
    endcase
  end
  wire u_p60_g0_o5, u_p60_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h200006c186608010)) u_p60_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g0_o5), .O6(u_p60_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h200006c186608010)) u_p60_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g0_o5), .o6(u_p60_g0_o6));
`endif
  wire u_p60_g1_o5, u_p60_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1044a06023085402)) u_p60_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g1_o5), .O6(u_p60_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h1044a06023085402)) u_p60_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g1_o5), .o6(u_p60_g1_o6));
`endif
  wire u_p60_g2_o5, u_p60_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h210002020c006030)) u_p60_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g2_o5), .O6(u_p60_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h210002020c006030)) u_p60_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g2_o5), .o6(u_p60_g2_o6));
`endif
  wire u_p60_g3_o5, u_p60_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0300162810440080)) u_p60_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g3_o5), .O6(u_p60_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0300162810440080)) u_p60_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g3_o5), .o6(u_p60_g3_o6));
`endif
  wire u_p60_g4_o5, u_p60_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10010e1043408002)) u_p60_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g4_o5), .O6(u_p60_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h10010e1043408002)) u_p60_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g4_o5), .o6(u_p60_g4_o6));
`endif
  wire u_p60_g5_o5, u_p60_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h30108018cb006420)) u_p60_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g5_o5), .O6(u_p60_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h30108018cb006420)) u_p60_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g5_o5), .o6(u_p60_g5_o6));
`endif
  wire u_p60_g6_o5, u_p60_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1341c28060161040)) u_p60_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g6_o5), .O6(u_p60_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h1341c28060161040)) u_p60_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g6_o5), .o6(u_p60_g6_o6));
`endif
  wire u_p60_g7_o5, u_p60_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8d08090212404050)) u_p60_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g7_o5), .O6(u_p60_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h8d08090212404050)) u_p60_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g7_o5), .o6(u_p60_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[60] = u_p60_g0_o5; lane_o6[60] = u_p60_g0_o6; end
      3'd1: begin lane_o5[60] = u_p60_g1_o5; lane_o6[60] = u_p60_g1_o6; end
      3'd2: begin lane_o5[60] = u_p60_g2_o5; lane_o6[60] = u_p60_g2_o6; end
      3'd3: begin lane_o5[60] = u_p60_g3_o5; lane_o6[60] = u_p60_g3_o6; end
      3'd4: begin lane_o5[60] = u_p60_g4_o5; lane_o6[60] = u_p60_g4_o6; end
      3'd5: begin lane_o5[60] = u_p60_g5_o5; lane_o6[60] = u_p60_g5_o6; end
      3'd6: begin lane_o5[60] = u_p60_g6_o5; lane_o6[60] = u_p60_g6_o6; end
      3'd7: begin lane_o5[60] = u_p60_g7_o5; lane_o6[60] = u_p60_g7_o6; end
      default: begin lane_o5[60] = 1'b0; lane_o6[60] = 1'b0; end
    endcase
  end
  wire u_p61_g0_o5, u_p61_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8440100c4811a400)) u_p61_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g0_o5), .O6(u_p61_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h8440100c4811a400)) u_p61_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g0_o5), .o6(u_p61_g0_o6));
`endif
  wire u_p61_g1_o5, u_p61_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4028086a02047301)) u_p61_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g1_o5), .O6(u_p61_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h4028086a02047301)) u_p61_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g1_o5), .o6(u_p61_g1_o6));
`endif
  wire u_p61_g2_o5, u_p61_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4a0c030300220010)) u_p61_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g2_o5), .O6(u_p61_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h4a0c030300220010)) u_p61_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g2_o5), .o6(u_p61_g2_o6));
`endif
  wire u_p61_g3_o5, u_p61_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00d6000060008871)) u_p61_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g3_o5), .O6(u_p61_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h00d6000060008871)) u_p61_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g3_o5), .o6(u_p61_g3_o6));
`endif
  wire u_p61_g4_o5, u_p61_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8b20805444160500)) u_p61_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g4_o5), .O6(u_p61_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h8b20805444160500)) u_p61_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g4_o5), .o6(u_p61_g4_o6));
`endif
  wire u_p61_g5_o5, u_p61_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0b19231020600060)) u_p61_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g5_o5), .O6(u_p61_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0b19231020600060)) u_p61_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g5_o5), .o6(u_p61_g5_o6));
`endif
  wire u_p61_g6_o5, u_p61_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0227300689d04b08)) u_p61_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g6_o5), .O6(u_p61_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0227300689d04b08)) u_p61_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g6_o5), .o6(u_p61_g6_o6));
`endif
  wire u_p61_g7_o5, u_p61_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h121d094a4182c401)) u_p61_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g7_o5), .O6(u_p61_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h121d094a4182c401)) u_p61_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g7_o5), .o6(u_p61_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[61] = u_p61_g0_o5; lane_o6[61] = u_p61_g0_o6; end
      3'd1: begin lane_o5[61] = u_p61_g1_o5; lane_o6[61] = u_p61_g1_o6; end
      3'd2: begin lane_o5[61] = u_p61_g2_o5; lane_o6[61] = u_p61_g2_o6; end
      3'd3: begin lane_o5[61] = u_p61_g3_o5; lane_o6[61] = u_p61_g3_o6; end
      3'd4: begin lane_o5[61] = u_p61_g4_o5; lane_o6[61] = u_p61_g4_o6; end
      3'd5: begin lane_o5[61] = u_p61_g5_o5; lane_o6[61] = u_p61_g5_o6; end
      3'd6: begin lane_o5[61] = u_p61_g6_o5; lane_o6[61] = u_p61_g6_o6; end
      3'd7: begin lane_o5[61] = u_p61_g7_o5; lane_o6[61] = u_p61_g7_o6; end
      default: begin lane_o5[61] = 1'b0; lane_o6[61] = 1'b0; end
    endcase
  end
  wire u_p62_g0_o5, u_p62_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10202000409744a8)) u_p62_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g0_o5), .O6(u_p62_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h10202000409744a8)) u_p62_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g0_o5), .o6(u_p62_g0_o6));
`endif
  wire u_p62_g1_o5, u_p62_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h68080c0b14009114)) u_p62_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g1_o5), .O6(u_p62_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h68080c0b14009114)) u_p62_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g1_o5), .o6(u_p62_g1_o6));
`endif
  wire u_p62_g2_o5, u_p62_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6626f06191100000)) u_p62_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g2_o5), .O6(u_p62_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h6626f06191100000)) u_p62_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g2_o5), .o6(u_p62_g2_o6));
`endif
  wire u_p62_g3_o5, u_p62_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10620b0181109098)) u_p62_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g3_o5), .O6(u_p62_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h10620b0181109098)) u_p62_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g3_o5), .o6(u_p62_g3_o6));
`endif
  wire u_p62_g4_o5, u_p62_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8b69d058449004a0)) u_p62_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g4_o5), .O6(u_p62_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h8b69d058449004a0)) u_p62_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g4_o5), .o6(u_p62_g4_o6));
`endif
  wire u_p62_g5_o5, u_p62_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h28186a10c2e01484)) u_p62_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g5_o5), .O6(u_p62_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h28186a10c2e01484)) u_p62_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g5_o5), .o6(u_p62_g5_o6));
`endif
  wire u_p62_g6_o5, u_p62_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h532f31a408d04c02)) u_p62_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g6_o5), .O6(u_p62_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h532f31a408d04c02)) u_p62_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g6_o5), .o6(u_p62_g6_o6));
`endif
  wire u_p62_g7_o5, u_p62_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12dd2910ec02c481)) u_p62_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g7_o5), .O6(u_p62_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h12dd2910ec02c481)) u_p62_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g7_o5), .o6(u_p62_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[62] = u_p62_g0_o5; lane_o6[62] = u_p62_g0_o6; end
      3'd1: begin lane_o5[62] = u_p62_g1_o5; lane_o6[62] = u_p62_g1_o6; end
      3'd2: begin lane_o5[62] = u_p62_g2_o5; lane_o6[62] = u_p62_g2_o6; end
      3'd3: begin lane_o5[62] = u_p62_g3_o5; lane_o6[62] = u_p62_g3_o6; end
      3'd4: begin lane_o5[62] = u_p62_g4_o5; lane_o6[62] = u_p62_g4_o6; end
      3'd5: begin lane_o5[62] = u_p62_g5_o5; lane_o6[62] = u_p62_g5_o6; end
      3'd6: begin lane_o5[62] = u_p62_g6_o5; lane_o6[62] = u_p62_g6_o6; end
      3'd7: begin lane_o5[62] = u_p62_g7_o5; lane_o6[62] = u_p62_g7_o6; end
      default: begin lane_o5[62] = 1'b0; lane_o6[62] = 1'b0; end
    endcase
  end
  wire u_p63_g0_o5, u_p63_g0_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h81240678589b3100)) u_p63_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g0_o5), .O6(u_p63_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h81240678589b3100)) u_p63_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g0_o5), .o6(u_p63_g0_o6));
`endif
  wire u_p63_g1_o5, u_p63_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc48004480a550190)) u_p63_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g1_o5), .O6(u_p63_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hc48004480a550190)) u_p63_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g1_o5), .o6(u_p63_g1_o6));
`endif
  wire u_p63_g2_o5, u_p63_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h89c1045630263000)) u_p63_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g2_o5), .O6(u_p63_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h89c1045630263000)) u_p63_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g2_o5), .o6(u_p63_g2_o6));
`endif
  wire u_p63_g3_o5, u_p63_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0580c000322c3261)) u_p63_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g3_o5), .O6(u_p63_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0580c000322c3261)) u_p63_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g3_o5), .o6(u_p63_g3_o6));
`endif
  wire u_p63_g4_o5, u_p63_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h60408048941b5201)) u_p63_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g4_o5), .O6(u_p63_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h60408048941b5201)) u_p63_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g4_o5), .o6(u_p63_g4_o6));
`endif
  wire u_p63_g5_o5, u_p63_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4b011524301e4810)) u_p63_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g5_o5), .O6(u_p63_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h4b011524301e4810)) u_p63_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g5_o5), .o6(u_p63_g5_o6));
`endif
  wire u_p63_g6_o5, u_p63_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h344e220003900991)) u_p63_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g6_o5), .O6(u_p63_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h344e220003900991)) u_p63_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g6_o5), .o6(u_p63_g6_o6));
`endif
  wire u_p63_g7_o5, u_p63_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h76143c5001298203)) u_p63_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g7_o5), .O6(u_p63_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h76143c5001298203)) u_p63_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g7_o5), .o6(u_p63_g7_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      3'd0: begin lane_o5[63] = u_p63_g0_o5; lane_o6[63] = u_p63_g0_o6; end
      3'd1: begin lane_o5[63] = u_p63_g1_o5; lane_o6[63] = u_p63_g1_o6; end
      3'd2: begin lane_o5[63] = u_p63_g2_o5; lane_o6[63] = u_p63_g2_o6; end
      3'd3: begin lane_o5[63] = u_p63_g3_o5; lane_o6[63] = u_p63_g3_o6; end
      3'd4: begin lane_o5[63] = u_p63_g4_o5; lane_o6[63] = u_p63_g4_o6; end
      3'd5: begin lane_o5[63] = u_p63_g5_o5; lane_o6[63] = u_p63_g5_o6; end
      3'd6: begin lane_o5[63] = u_p63_g6_o5; lane_o6[63] = u_p63_g6_o6; end
      3'd7: begin lane_o5[63] = u_p63_g7_o5; lane_o6[63] = u_p63_g7_o6; end
      default: begin lane_o5[63] = 1'b0; lane_o6[63] = 1'b0; end
    endcase
  end
  integer k;
  always_ff @(posedge clk) begin
    for (k = 0; k < P; k = k + 1)
      trit_pack[2*k +: 2] <= {lane_o6[k], lane_o5[k]};
  end
endmodule
`default_nettype wire
