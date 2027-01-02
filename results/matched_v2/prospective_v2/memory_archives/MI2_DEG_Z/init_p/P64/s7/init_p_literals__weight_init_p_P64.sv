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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g0_o5), .O6(u_p0_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g0_o5), .o6(u_p0_g0_o6));
`endif
  wire u_p0_g1_o5, u_p0_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g1_o5), .O6(u_p0_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g1_o5), .o6(u_p0_g1_o6));
`endif
  wire u_p0_g2_o5, u_p0_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g2_o5), .O6(u_p0_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g2_o5), .o6(u_p0_g2_o6));
`endif
  wire u_p0_g3_o5, u_p0_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g3_o5), .O6(u_p0_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g3_o5), .o6(u_p0_g3_o6));
`endif
  wire u_p0_g4_o5, u_p0_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g4_o5), .O6(u_p0_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g4_o5), .o6(u_p0_g4_o6));
`endif
  wire u_p0_g5_o5, u_p0_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g5_o5), .O6(u_p0_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g5_o5), .o6(u_p0_g5_o6));
`endif
  wire u_p0_g6_o5, u_p0_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g6_o5), .O6(u_p0_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g6_o5), .o6(u_p0_g6_o6));
`endif
  wire u_p0_g7_o5, u_p0_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g7_o5), .O6(u_p0_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g7_o5), .o6(u_p0_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g0_o5), .O6(u_p1_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g0_o5), .o6(u_p1_g0_o6));
`endif
  wire u_p1_g1_o5, u_p1_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g1_o5), .O6(u_p1_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g1_o5), .o6(u_p1_g1_o6));
`endif
  wire u_p1_g2_o5, u_p1_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g2_o5), .O6(u_p1_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g2_o5), .o6(u_p1_g2_o6));
`endif
  wire u_p1_g3_o5, u_p1_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g3_o5), .O6(u_p1_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g3_o5), .o6(u_p1_g3_o6));
`endif
  wire u_p1_g4_o5, u_p1_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g4_o5), .O6(u_p1_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g4_o5), .o6(u_p1_g4_o6));
`endif
  wire u_p1_g5_o5, u_p1_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g5_o5), .O6(u_p1_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g5_o5), .o6(u_p1_g5_o6));
`endif
  wire u_p1_g6_o5, u_p1_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g6_o5), .O6(u_p1_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g6_o5), .o6(u_p1_g6_o6));
`endif
  wire u_p1_g7_o5, u_p1_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g7_o5), .O6(u_p1_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g7_o5), .o6(u_p1_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g0_o5), .O6(u_p2_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g0_o5), .o6(u_p2_g0_o6));
`endif
  wire u_p2_g1_o5, u_p2_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g1_o5), .O6(u_p2_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g1_o5), .o6(u_p2_g1_o6));
`endif
  wire u_p2_g2_o5, u_p2_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g2_o5), .O6(u_p2_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g2_o5), .o6(u_p2_g2_o6));
`endif
  wire u_p2_g3_o5, u_p2_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g3_o5), .O6(u_p2_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g3_o5), .o6(u_p2_g3_o6));
`endif
  wire u_p2_g4_o5, u_p2_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g4_o5), .O6(u_p2_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g4_o5), .o6(u_p2_g4_o6));
`endif
  wire u_p2_g5_o5, u_p2_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g5_o5), .O6(u_p2_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g5_o5), .o6(u_p2_g5_o6));
`endif
  wire u_p2_g6_o5, u_p2_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g6_o5), .O6(u_p2_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g6_o5), .o6(u_p2_g6_o6));
`endif
  wire u_p2_g7_o5, u_p2_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g7_o5), .O6(u_p2_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g7_o5), .o6(u_p2_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g0_o5), .O6(u_p3_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g0_o5), .o6(u_p3_g0_o6));
`endif
  wire u_p3_g1_o5, u_p3_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g1_o5), .O6(u_p3_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g1_o5), .o6(u_p3_g1_o6));
`endif
  wire u_p3_g2_o5, u_p3_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g2_o5), .O6(u_p3_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g2_o5), .o6(u_p3_g2_o6));
`endif
  wire u_p3_g3_o5, u_p3_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g3_o5), .O6(u_p3_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g3_o5), .o6(u_p3_g3_o6));
`endif
  wire u_p3_g4_o5, u_p3_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g4_o5), .O6(u_p3_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g4_o5), .o6(u_p3_g4_o6));
`endif
  wire u_p3_g5_o5, u_p3_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g5_o5), .O6(u_p3_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g5_o5), .o6(u_p3_g5_o6));
`endif
  wire u_p3_g6_o5, u_p3_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g6_o5), .O6(u_p3_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g6_o5), .o6(u_p3_g6_o6));
`endif
  wire u_p3_g7_o5, u_p3_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g7_o5), .O6(u_p3_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g7_o5), .o6(u_p3_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g0_o5), .O6(u_p4_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g0_o5), .o6(u_p4_g0_o6));
`endif
  wire u_p4_g1_o5, u_p4_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g1_o5), .O6(u_p4_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g1_o5), .o6(u_p4_g1_o6));
`endif
  wire u_p4_g2_o5, u_p4_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g2_o5), .O6(u_p4_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g2_o5), .o6(u_p4_g2_o6));
`endif
  wire u_p4_g3_o5, u_p4_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g3_o5), .O6(u_p4_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g3_o5), .o6(u_p4_g3_o6));
`endif
  wire u_p4_g4_o5, u_p4_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g4_o5), .O6(u_p4_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g4_o5), .o6(u_p4_g4_o6));
`endif
  wire u_p4_g5_o5, u_p4_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g5_o5), .O6(u_p4_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g5_o5), .o6(u_p4_g5_o6));
`endif
  wire u_p4_g6_o5, u_p4_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g6_o5), .O6(u_p4_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g6_o5), .o6(u_p4_g6_o6));
`endif
  wire u_p4_g7_o5, u_p4_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g7_o5), .O6(u_p4_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g7_o5), .o6(u_p4_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g0_o5), .O6(u_p5_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g0_o5), .o6(u_p5_g0_o6));
`endif
  wire u_p5_g1_o5, u_p5_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g1_o5), .O6(u_p5_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g1_o5), .o6(u_p5_g1_o6));
`endif
  wire u_p5_g2_o5, u_p5_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g2_o5), .O6(u_p5_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g2_o5), .o6(u_p5_g2_o6));
`endif
  wire u_p5_g3_o5, u_p5_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g3_o5), .O6(u_p5_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g3_o5), .o6(u_p5_g3_o6));
`endif
  wire u_p5_g4_o5, u_p5_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g4_o5), .O6(u_p5_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g4_o5), .o6(u_p5_g4_o6));
`endif
  wire u_p5_g5_o5, u_p5_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g5_o5), .O6(u_p5_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g5_o5), .o6(u_p5_g5_o6));
`endif
  wire u_p5_g6_o5, u_p5_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g6_o5), .O6(u_p5_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g6_o5), .o6(u_p5_g6_o6));
`endif
  wire u_p5_g7_o5, u_p5_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g7_o5), .O6(u_p5_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g7_o5), .o6(u_p5_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g0_o5), .O6(u_p6_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g0_o5), .o6(u_p6_g0_o6));
`endif
  wire u_p6_g1_o5, u_p6_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g1_o5), .O6(u_p6_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g1_o5), .o6(u_p6_g1_o6));
`endif
  wire u_p6_g2_o5, u_p6_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g2_o5), .O6(u_p6_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g2_o5), .o6(u_p6_g2_o6));
`endif
  wire u_p6_g3_o5, u_p6_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g3_o5), .O6(u_p6_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g3_o5), .o6(u_p6_g3_o6));
`endif
  wire u_p6_g4_o5, u_p6_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g4_o5), .O6(u_p6_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g4_o5), .o6(u_p6_g4_o6));
`endif
  wire u_p6_g5_o5, u_p6_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g5_o5), .O6(u_p6_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g5_o5), .o6(u_p6_g5_o6));
`endif
  wire u_p6_g6_o5, u_p6_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g6_o5), .O6(u_p6_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g6_o5), .o6(u_p6_g6_o6));
`endif
  wire u_p6_g7_o5, u_p6_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g7_o5), .O6(u_p6_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g7_o5), .o6(u_p6_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g0_o5), .O6(u_p7_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g0_o5), .o6(u_p7_g0_o6));
`endif
  wire u_p7_g1_o5, u_p7_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g1_o5), .O6(u_p7_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g1_o5), .o6(u_p7_g1_o6));
`endif
  wire u_p7_g2_o5, u_p7_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g2_o5), .O6(u_p7_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g2_o5), .o6(u_p7_g2_o6));
`endif
  wire u_p7_g3_o5, u_p7_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g3_o5), .O6(u_p7_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g3_o5), .o6(u_p7_g3_o6));
`endif
  wire u_p7_g4_o5, u_p7_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g4_o5), .O6(u_p7_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g4_o5), .o6(u_p7_g4_o6));
`endif
  wire u_p7_g5_o5, u_p7_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g5_o5), .O6(u_p7_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g5_o5), .o6(u_p7_g5_o6));
`endif
  wire u_p7_g6_o5, u_p7_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g6_o5), .O6(u_p7_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g6_o5), .o6(u_p7_g6_o6));
`endif
  wire u_p7_g7_o5, u_p7_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g7_o5), .O6(u_p7_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g7_o5), .o6(u_p7_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p8_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g0_o5), .O6(u_p8_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p8_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g0_o5), .o6(u_p8_g0_o6));
`endif
  wire u_p8_g1_o5, u_p8_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p8_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g1_o5), .O6(u_p8_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p8_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g1_o5), .o6(u_p8_g1_o6));
`endif
  wire u_p8_g2_o5, u_p8_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p8_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g2_o5), .O6(u_p8_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p8_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g2_o5), .o6(u_p8_g2_o6));
`endif
  wire u_p8_g3_o5, u_p8_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p8_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g3_o5), .O6(u_p8_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p8_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g3_o5), .o6(u_p8_g3_o6));
`endif
  wire u_p8_g4_o5, u_p8_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p8_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g4_o5), .O6(u_p8_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p8_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g4_o5), .o6(u_p8_g4_o6));
`endif
  wire u_p8_g5_o5, u_p8_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p8_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g5_o5), .O6(u_p8_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p8_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g5_o5), .o6(u_p8_g5_o6));
`endif
  wire u_p8_g6_o5, u_p8_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p8_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g6_o5), .O6(u_p8_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p8_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g6_o5), .o6(u_p8_g6_o6));
`endif
  wire u_p8_g7_o5, u_p8_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p8_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g7_o5), .O6(u_p8_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p8_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g7_o5), .o6(u_p8_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p9_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g0_o5), .O6(u_p9_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p9_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g0_o5), .o6(u_p9_g0_o6));
`endif
  wire u_p9_g1_o5, u_p9_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p9_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g1_o5), .O6(u_p9_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p9_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g1_o5), .o6(u_p9_g1_o6));
`endif
  wire u_p9_g2_o5, u_p9_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p9_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g2_o5), .O6(u_p9_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p9_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g2_o5), .o6(u_p9_g2_o6));
`endif
  wire u_p9_g3_o5, u_p9_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p9_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g3_o5), .O6(u_p9_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p9_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g3_o5), .o6(u_p9_g3_o6));
`endif
  wire u_p9_g4_o5, u_p9_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p9_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g4_o5), .O6(u_p9_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p9_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g4_o5), .o6(u_p9_g4_o6));
`endif
  wire u_p9_g5_o5, u_p9_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p9_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g5_o5), .O6(u_p9_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p9_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g5_o5), .o6(u_p9_g5_o6));
`endif
  wire u_p9_g6_o5, u_p9_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p9_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g6_o5), .O6(u_p9_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p9_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g6_o5), .o6(u_p9_g6_o6));
`endif
  wire u_p9_g7_o5, u_p9_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p9_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g7_o5), .O6(u_p9_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p9_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g7_o5), .o6(u_p9_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p10_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g0_o5), .O6(u_p10_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p10_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g0_o5), .o6(u_p10_g0_o6));
`endif
  wire u_p10_g1_o5, u_p10_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p10_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g1_o5), .O6(u_p10_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p10_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g1_o5), .o6(u_p10_g1_o6));
`endif
  wire u_p10_g2_o5, u_p10_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p10_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g2_o5), .O6(u_p10_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p10_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g2_o5), .o6(u_p10_g2_o6));
`endif
  wire u_p10_g3_o5, u_p10_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p10_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g3_o5), .O6(u_p10_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p10_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g3_o5), .o6(u_p10_g3_o6));
`endif
  wire u_p10_g4_o5, u_p10_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p10_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g4_o5), .O6(u_p10_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p10_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g4_o5), .o6(u_p10_g4_o6));
`endif
  wire u_p10_g5_o5, u_p10_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p10_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g5_o5), .O6(u_p10_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p10_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g5_o5), .o6(u_p10_g5_o6));
`endif
  wire u_p10_g6_o5, u_p10_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p10_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g6_o5), .O6(u_p10_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p10_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g6_o5), .o6(u_p10_g6_o6));
`endif
  wire u_p10_g7_o5, u_p10_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p10_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g7_o5), .O6(u_p10_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p10_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g7_o5), .o6(u_p10_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p11_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g0_o5), .O6(u_p11_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p11_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g0_o5), .o6(u_p11_g0_o6));
`endif
  wire u_p11_g1_o5, u_p11_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p11_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g1_o5), .O6(u_p11_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p11_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g1_o5), .o6(u_p11_g1_o6));
`endif
  wire u_p11_g2_o5, u_p11_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p11_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g2_o5), .O6(u_p11_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p11_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g2_o5), .o6(u_p11_g2_o6));
`endif
  wire u_p11_g3_o5, u_p11_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p11_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g3_o5), .O6(u_p11_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p11_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g3_o5), .o6(u_p11_g3_o6));
`endif
  wire u_p11_g4_o5, u_p11_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p11_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g4_o5), .O6(u_p11_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p11_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g4_o5), .o6(u_p11_g4_o6));
`endif
  wire u_p11_g5_o5, u_p11_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p11_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g5_o5), .O6(u_p11_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p11_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g5_o5), .o6(u_p11_g5_o6));
`endif
  wire u_p11_g6_o5, u_p11_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p11_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g6_o5), .O6(u_p11_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p11_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g6_o5), .o6(u_p11_g6_o6));
`endif
  wire u_p11_g7_o5, u_p11_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p11_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g7_o5), .O6(u_p11_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p11_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g7_o5), .o6(u_p11_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p12_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g0_o5), .O6(u_p12_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p12_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g0_o5), .o6(u_p12_g0_o6));
`endif
  wire u_p12_g1_o5, u_p12_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p12_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g1_o5), .O6(u_p12_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p12_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g1_o5), .o6(u_p12_g1_o6));
`endif
  wire u_p12_g2_o5, u_p12_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p12_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g2_o5), .O6(u_p12_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p12_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g2_o5), .o6(u_p12_g2_o6));
`endif
  wire u_p12_g3_o5, u_p12_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p12_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g3_o5), .O6(u_p12_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p12_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g3_o5), .o6(u_p12_g3_o6));
`endif
  wire u_p12_g4_o5, u_p12_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p12_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g4_o5), .O6(u_p12_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p12_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g4_o5), .o6(u_p12_g4_o6));
`endif
  wire u_p12_g5_o5, u_p12_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p12_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g5_o5), .O6(u_p12_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p12_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g5_o5), .o6(u_p12_g5_o6));
`endif
  wire u_p12_g6_o5, u_p12_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p12_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g6_o5), .O6(u_p12_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p12_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g6_o5), .o6(u_p12_g6_o6));
`endif
  wire u_p12_g7_o5, u_p12_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p12_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g7_o5), .O6(u_p12_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p12_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g7_o5), .o6(u_p12_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p13_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g0_o5), .O6(u_p13_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p13_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g0_o5), .o6(u_p13_g0_o6));
`endif
  wire u_p13_g1_o5, u_p13_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p13_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g1_o5), .O6(u_p13_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p13_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g1_o5), .o6(u_p13_g1_o6));
`endif
  wire u_p13_g2_o5, u_p13_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p13_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g2_o5), .O6(u_p13_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p13_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g2_o5), .o6(u_p13_g2_o6));
`endif
  wire u_p13_g3_o5, u_p13_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p13_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g3_o5), .O6(u_p13_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p13_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g3_o5), .o6(u_p13_g3_o6));
`endif
  wire u_p13_g4_o5, u_p13_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p13_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g4_o5), .O6(u_p13_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p13_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g4_o5), .o6(u_p13_g4_o6));
`endif
  wire u_p13_g5_o5, u_p13_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p13_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g5_o5), .O6(u_p13_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p13_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g5_o5), .o6(u_p13_g5_o6));
`endif
  wire u_p13_g6_o5, u_p13_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p13_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g6_o5), .O6(u_p13_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p13_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g6_o5), .o6(u_p13_g6_o6));
`endif
  wire u_p13_g7_o5, u_p13_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p13_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g7_o5), .O6(u_p13_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p13_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g7_o5), .o6(u_p13_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p14_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g0_o5), .O6(u_p14_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p14_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g0_o5), .o6(u_p14_g0_o6));
`endif
  wire u_p14_g1_o5, u_p14_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p14_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g1_o5), .O6(u_p14_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p14_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g1_o5), .o6(u_p14_g1_o6));
`endif
  wire u_p14_g2_o5, u_p14_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p14_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g2_o5), .O6(u_p14_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p14_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g2_o5), .o6(u_p14_g2_o6));
`endif
  wire u_p14_g3_o5, u_p14_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p14_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g3_o5), .O6(u_p14_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p14_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g3_o5), .o6(u_p14_g3_o6));
`endif
  wire u_p14_g4_o5, u_p14_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p14_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g4_o5), .O6(u_p14_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p14_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g4_o5), .o6(u_p14_g4_o6));
`endif
  wire u_p14_g5_o5, u_p14_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p14_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g5_o5), .O6(u_p14_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p14_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g5_o5), .o6(u_p14_g5_o6));
`endif
  wire u_p14_g6_o5, u_p14_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p14_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g6_o5), .O6(u_p14_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p14_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g6_o5), .o6(u_p14_g6_o6));
`endif
  wire u_p14_g7_o5, u_p14_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p14_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g7_o5), .O6(u_p14_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p14_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g7_o5), .o6(u_p14_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p15_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g0_o5), .O6(u_p15_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p15_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g0_o5), .o6(u_p15_g0_o6));
`endif
  wire u_p15_g1_o5, u_p15_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p15_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g1_o5), .O6(u_p15_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p15_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g1_o5), .o6(u_p15_g1_o6));
`endif
  wire u_p15_g2_o5, u_p15_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p15_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g2_o5), .O6(u_p15_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p15_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g2_o5), .o6(u_p15_g2_o6));
`endif
  wire u_p15_g3_o5, u_p15_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p15_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g3_o5), .O6(u_p15_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p15_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g3_o5), .o6(u_p15_g3_o6));
`endif
  wire u_p15_g4_o5, u_p15_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p15_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g4_o5), .O6(u_p15_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p15_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g4_o5), .o6(u_p15_g4_o6));
`endif
  wire u_p15_g5_o5, u_p15_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p15_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g5_o5), .O6(u_p15_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p15_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g5_o5), .o6(u_p15_g5_o6));
`endif
  wire u_p15_g6_o5, u_p15_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p15_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g6_o5), .O6(u_p15_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p15_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g6_o5), .o6(u_p15_g6_o6));
`endif
  wire u_p15_g7_o5, u_p15_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p15_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g7_o5), .O6(u_p15_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p15_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g7_o5), .o6(u_p15_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p16_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g0_o5), .O6(u_p16_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p16_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g0_o5), .o6(u_p16_g0_o6));
`endif
  wire u_p16_g1_o5, u_p16_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p16_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g1_o5), .O6(u_p16_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p16_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g1_o5), .o6(u_p16_g1_o6));
`endif
  wire u_p16_g2_o5, u_p16_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p16_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g2_o5), .O6(u_p16_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p16_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g2_o5), .o6(u_p16_g2_o6));
`endif
  wire u_p16_g3_o5, u_p16_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p16_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g3_o5), .O6(u_p16_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p16_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g3_o5), .o6(u_p16_g3_o6));
`endif
  wire u_p16_g4_o5, u_p16_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p16_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g4_o5), .O6(u_p16_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p16_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g4_o5), .o6(u_p16_g4_o6));
`endif
  wire u_p16_g5_o5, u_p16_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p16_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g5_o5), .O6(u_p16_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p16_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g5_o5), .o6(u_p16_g5_o6));
`endif
  wire u_p16_g6_o5, u_p16_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p16_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g6_o5), .O6(u_p16_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p16_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g6_o5), .o6(u_p16_g6_o6));
`endif
  wire u_p16_g7_o5, u_p16_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p16_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g7_o5), .O6(u_p16_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p16_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g7_o5), .o6(u_p16_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p17_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g0_o5), .O6(u_p17_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p17_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g0_o5), .o6(u_p17_g0_o6));
`endif
  wire u_p17_g1_o5, u_p17_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p17_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g1_o5), .O6(u_p17_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p17_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g1_o5), .o6(u_p17_g1_o6));
`endif
  wire u_p17_g2_o5, u_p17_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p17_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g2_o5), .O6(u_p17_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p17_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g2_o5), .o6(u_p17_g2_o6));
`endif
  wire u_p17_g3_o5, u_p17_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p17_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g3_o5), .O6(u_p17_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p17_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g3_o5), .o6(u_p17_g3_o6));
`endif
  wire u_p17_g4_o5, u_p17_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p17_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g4_o5), .O6(u_p17_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p17_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g4_o5), .o6(u_p17_g4_o6));
`endif
  wire u_p17_g5_o5, u_p17_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p17_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g5_o5), .O6(u_p17_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p17_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g5_o5), .o6(u_p17_g5_o6));
`endif
  wire u_p17_g6_o5, u_p17_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p17_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g6_o5), .O6(u_p17_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p17_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g6_o5), .o6(u_p17_g6_o6));
`endif
  wire u_p17_g7_o5, u_p17_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p17_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g7_o5), .O6(u_p17_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p17_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g7_o5), .o6(u_p17_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p18_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g0_o5), .O6(u_p18_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p18_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g0_o5), .o6(u_p18_g0_o6));
`endif
  wire u_p18_g1_o5, u_p18_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p18_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g1_o5), .O6(u_p18_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p18_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g1_o5), .o6(u_p18_g1_o6));
`endif
  wire u_p18_g2_o5, u_p18_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p18_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g2_o5), .O6(u_p18_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p18_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g2_o5), .o6(u_p18_g2_o6));
`endif
  wire u_p18_g3_o5, u_p18_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p18_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g3_o5), .O6(u_p18_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p18_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g3_o5), .o6(u_p18_g3_o6));
`endif
  wire u_p18_g4_o5, u_p18_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p18_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g4_o5), .O6(u_p18_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p18_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g4_o5), .o6(u_p18_g4_o6));
`endif
  wire u_p18_g5_o5, u_p18_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p18_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g5_o5), .O6(u_p18_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p18_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g5_o5), .o6(u_p18_g5_o6));
`endif
  wire u_p18_g6_o5, u_p18_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p18_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g6_o5), .O6(u_p18_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p18_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g6_o5), .o6(u_p18_g6_o6));
`endif
  wire u_p18_g7_o5, u_p18_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p18_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g7_o5), .O6(u_p18_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p18_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g7_o5), .o6(u_p18_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p19_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g0_o5), .O6(u_p19_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p19_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g0_o5), .o6(u_p19_g0_o6));
`endif
  wire u_p19_g1_o5, u_p19_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p19_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g1_o5), .O6(u_p19_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p19_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g1_o5), .o6(u_p19_g1_o6));
`endif
  wire u_p19_g2_o5, u_p19_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p19_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g2_o5), .O6(u_p19_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p19_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g2_o5), .o6(u_p19_g2_o6));
`endif
  wire u_p19_g3_o5, u_p19_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p19_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g3_o5), .O6(u_p19_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p19_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g3_o5), .o6(u_p19_g3_o6));
`endif
  wire u_p19_g4_o5, u_p19_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p19_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g4_o5), .O6(u_p19_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p19_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g4_o5), .o6(u_p19_g4_o6));
`endif
  wire u_p19_g5_o5, u_p19_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p19_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g5_o5), .O6(u_p19_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p19_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g5_o5), .o6(u_p19_g5_o6));
`endif
  wire u_p19_g6_o5, u_p19_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p19_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g6_o5), .O6(u_p19_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p19_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g6_o5), .o6(u_p19_g6_o6));
`endif
  wire u_p19_g7_o5, u_p19_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p19_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g7_o5), .O6(u_p19_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p19_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g7_o5), .o6(u_p19_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p20_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g0_o5), .O6(u_p20_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p20_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g0_o5), .o6(u_p20_g0_o6));
`endif
  wire u_p20_g1_o5, u_p20_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p20_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g1_o5), .O6(u_p20_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p20_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g1_o5), .o6(u_p20_g1_o6));
`endif
  wire u_p20_g2_o5, u_p20_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p20_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g2_o5), .O6(u_p20_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p20_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g2_o5), .o6(u_p20_g2_o6));
`endif
  wire u_p20_g3_o5, u_p20_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p20_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g3_o5), .O6(u_p20_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p20_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g3_o5), .o6(u_p20_g3_o6));
`endif
  wire u_p20_g4_o5, u_p20_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p20_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g4_o5), .O6(u_p20_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p20_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g4_o5), .o6(u_p20_g4_o6));
`endif
  wire u_p20_g5_o5, u_p20_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p20_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g5_o5), .O6(u_p20_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p20_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g5_o5), .o6(u_p20_g5_o6));
`endif
  wire u_p20_g6_o5, u_p20_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p20_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g6_o5), .O6(u_p20_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p20_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g6_o5), .o6(u_p20_g6_o6));
`endif
  wire u_p20_g7_o5, u_p20_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p20_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g7_o5), .O6(u_p20_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p20_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g7_o5), .o6(u_p20_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p21_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g0_o5), .O6(u_p21_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p21_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g0_o5), .o6(u_p21_g0_o6));
`endif
  wire u_p21_g1_o5, u_p21_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p21_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g1_o5), .O6(u_p21_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p21_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g1_o5), .o6(u_p21_g1_o6));
`endif
  wire u_p21_g2_o5, u_p21_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p21_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g2_o5), .O6(u_p21_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p21_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g2_o5), .o6(u_p21_g2_o6));
`endif
  wire u_p21_g3_o5, u_p21_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p21_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g3_o5), .O6(u_p21_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p21_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g3_o5), .o6(u_p21_g3_o6));
`endif
  wire u_p21_g4_o5, u_p21_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p21_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g4_o5), .O6(u_p21_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p21_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g4_o5), .o6(u_p21_g4_o6));
`endif
  wire u_p21_g5_o5, u_p21_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p21_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g5_o5), .O6(u_p21_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p21_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g5_o5), .o6(u_p21_g5_o6));
`endif
  wire u_p21_g6_o5, u_p21_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p21_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g6_o5), .O6(u_p21_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p21_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g6_o5), .o6(u_p21_g6_o6));
`endif
  wire u_p21_g7_o5, u_p21_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p21_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g7_o5), .O6(u_p21_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p21_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g7_o5), .o6(u_p21_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p22_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g0_o5), .O6(u_p22_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p22_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g0_o5), .o6(u_p22_g0_o6));
`endif
  wire u_p22_g1_o5, u_p22_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p22_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g1_o5), .O6(u_p22_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p22_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g1_o5), .o6(u_p22_g1_o6));
`endif
  wire u_p22_g2_o5, u_p22_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p22_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g2_o5), .O6(u_p22_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p22_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g2_o5), .o6(u_p22_g2_o6));
`endif
  wire u_p22_g3_o5, u_p22_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p22_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g3_o5), .O6(u_p22_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p22_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g3_o5), .o6(u_p22_g3_o6));
`endif
  wire u_p22_g4_o5, u_p22_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p22_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g4_o5), .O6(u_p22_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p22_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g4_o5), .o6(u_p22_g4_o6));
`endif
  wire u_p22_g5_o5, u_p22_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p22_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g5_o5), .O6(u_p22_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p22_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g5_o5), .o6(u_p22_g5_o6));
`endif
  wire u_p22_g6_o5, u_p22_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p22_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g6_o5), .O6(u_p22_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p22_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g6_o5), .o6(u_p22_g6_o6));
`endif
  wire u_p22_g7_o5, u_p22_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p22_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g7_o5), .O6(u_p22_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p22_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g7_o5), .o6(u_p22_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p23_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g0_o5), .O6(u_p23_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p23_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g0_o5), .o6(u_p23_g0_o6));
`endif
  wire u_p23_g1_o5, u_p23_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p23_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g1_o5), .O6(u_p23_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p23_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g1_o5), .o6(u_p23_g1_o6));
`endif
  wire u_p23_g2_o5, u_p23_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p23_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g2_o5), .O6(u_p23_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p23_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g2_o5), .o6(u_p23_g2_o6));
`endif
  wire u_p23_g3_o5, u_p23_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p23_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g3_o5), .O6(u_p23_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p23_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g3_o5), .o6(u_p23_g3_o6));
`endif
  wire u_p23_g4_o5, u_p23_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p23_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g4_o5), .O6(u_p23_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p23_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g4_o5), .o6(u_p23_g4_o6));
`endif
  wire u_p23_g5_o5, u_p23_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p23_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g5_o5), .O6(u_p23_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p23_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g5_o5), .o6(u_p23_g5_o6));
`endif
  wire u_p23_g6_o5, u_p23_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p23_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g6_o5), .O6(u_p23_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p23_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g6_o5), .o6(u_p23_g6_o6));
`endif
  wire u_p23_g7_o5, u_p23_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p23_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g7_o5), .O6(u_p23_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p23_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g7_o5), .o6(u_p23_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p24_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g0_o5), .O6(u_p24_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p24_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g0_o5), .o6(u_p24_g0_o6));
`endif
  wire u_p24_g1_o5, u_p24_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p24_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g1_o5), .O6(u_p24_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p24_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g1_o5), .o6(u_p24_g1_o6));
`endif
  wire u_p24_g2_o5, u_p24_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p24_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g2_o5), .O6(u_p24_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p24_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g2_o5), .o6(u_p24_g2_o6));
`endif
  wire u_p24_g3_o5, u_p24_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p24_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g3_o5), .O6(u_p24_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p24_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g3_o5), .o6(u_p24_g3_o6));
`endif
  wire u_p24_g4_o5, u_p24_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p24_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g4_o5), .O6(u_p24_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p24_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g4_o5), .o6(u_p24_g4_o6));
`endif
  wire u_p24_g5_o5, u_p24_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p24_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g5_o5), .O6(u_p24_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p24_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g5_o5), .o6(u_p24_g5_o6));
`endif
  wire u_p24_g6_o5, u_p24_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p24_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g6_o5), .O6(u_p24_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p24_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g6_o5), .o6(u_p24_g6_o6));
`endif
  wire u_p24_g7_o5, u_p24_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p24_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g7_o5), .O6(u_p24_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p24_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g7_o5), .o6(u_p24_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p25_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g0_o5), .O6(u_p25_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p25_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g0_o5), .o6(u_p25_g0_o6));
`endif
  wire u_p25_g1_o5, u_p25_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p25_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g1_o5), .O6(u_p25_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p25_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g1_o5), .o6(u_p25_g1_o6));
`endif
  wire u_p25_g2_o5, u_p25_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p25_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g2_o5), .O6(u_p25_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p25_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g2_o5), .o6(u_p25_g2_o6));
`endif
  wire u_p25_g3_o5, u_p25_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p25_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g3_o5), .O6(u_p25_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p25_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g3_o5), .o6(u_p25_g3_o6));
`endif
  wire u_p25_g4_o5, u_p25_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p25_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g4_o5), .O6(u_p25_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p25_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g4_o5), .o6(u_p25_g4_o6));
`endif
  wire u_p25_g5_o5, u_p25_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p25_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g5_o5), .O6(u_p25_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p25_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g5_o5), .o6(u_p25_g5_o6));
`endif
  wire u_p25_g6_o5, u_p25_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p25_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g6_o5), .O6(u_p25_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p25_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g6_o5), .o6(u_p25_g6_o6));
`endif
  wire u_p25_g7_o5, u_p25_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p25_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g7_o5), .O6(u_p25_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p25_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g7_o5), .o6(u_p25_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p26_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g0_o5), .O6(u_p26_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p26_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g0_o5), .o6(u_p26_g0_o6));
`endif
  wire u_p26_g1_o5, u_p26_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p26_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g1_o5), .O6(u_p26_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p26_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g1_o5), .o6(u_p26_g1_o6));
`endif
  wire u_p26_g2_o5, u_p26_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p26_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g2_o5), .O6(u_p26_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p26_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g2_o5), .o6(u_p26_g2_o6));
`endif
  wire u_p26_g3_o5, u_p26_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p26_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g3_o5), .O6(u_p26_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p26_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g3_o5), .o6(u_p26_g3_o6));
`endif
  wire u_p26_g4_o5, u_p26_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p26_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g4_o5), .O6(u_p26_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p26_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g4_o5), .o6(u_p26_g4_o6));
`endif
  wire u_p26_g5_o5, u_p26_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p26_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g5_o5), .O6(u_p26_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p26_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g5_o5), .o6(u_p26_g5_o6));
`endif
  wire u_p26_g6_o5, u_p26_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p26_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g6_o5), .O6(u_p26_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p26_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g6_o5), .o6(u_p26_g6_o6));
`endif
  wire u_p26_g7_o5, u_p26_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p26_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g7_o5), .O6(u_p26_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p26_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g7_o5), .o6(u_p26_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p27_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g0_o5), .O6(u_p27_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p27_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g0_o5), .o6(u_p27_g0_o6));
`endif
  wire u_p27_g1_o5, u_p27_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p27_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g1_o5), .O6(u_p27_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p27_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g1_o5), .o6(u_p27_g1_o6));
`endif
  wire u_p27_g2_o5, u_p27_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p27_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g2_o5), .O6(u_p27_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p27_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g2_o5), .o6(u_p27_g2_o6));
`endif
  wire u_p27_g3_o5, u_p27_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p27_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g3_o5), .O6(u_p27_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p27_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g3_o5), .o6(u_p27_g3_o6));
`endif
  wire u_p27_g4_o5, u_p27_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p27_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g4_o5), .O6(u_p27_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p27_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g4_o5), .o6(u_p27_g4_o6));
`endif
  wire u_p27_g5_o5, u_p27_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p27_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g5_o5), .O6(u_p27_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p27_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g5_o5), .o6(u_p27_g5_o6));
`endif
  wire u_p27_g6_o5, u_p27_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p27_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g6_o5), .O6(u_p27_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p27_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g6_o5), .o6(u_p27_g6_o6));
`endif
  wire u_p27_g7_o5, u_p27_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p27_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g7_o5), .O6(u_p27_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p27_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g7_o5), .o6(u_p27_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p28_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g0_o5), .O6(u_p28_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p28_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g0_o5), .o6(u_p28_g0_o6));
`endif
  wire u_p28_g1_o5, u_p28_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p28_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g1_o5), .O6(u_p28_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p28_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g1_o5), .o6(u_p28_g1_o6));
`endif
  wire u_p28_g2_o5, u_p28_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p28_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g2_o5), .O6(u_p28_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p28_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g2_o5), .o6(u_p28_g2_o6));
`endif
  wire u_p28_g3_o5, u_p28_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p28_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g3_o5), .O6(u_p28_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p28_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g3_o5), .o6(u_p28_g3_o6));
`endif
  wire u_p28_g4_o5, u_p28_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p28_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g4_o5), .O6(u_p28_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p28_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g4_o5), .o6(u_p28_g4_o6));
`endif
  wire u_p28_g5_o5, u_p28_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p28_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g5_o5), .O6(u_p28_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p28_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g5_o5), .o6(u_p28_g5_o6));
`endif
  wire u_p28_g6_o5, u_p28_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p28_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g6_o5), .O6(u_p28_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p28_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g6_o5), .o6(u_p28_g6_o6));
`endif
  wire u_p28_g7_o5, u_p28_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p28_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g7_o5), .O6(u_p28_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p28_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g7_o5), .o6(u_p28_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p29_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g0_o5), .O6(u_p29_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p29_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g0_o5), .o6(u_p29_g0_o6));
`endif
  wire u_p29_g1_o5, u_p29_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p29_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g1_o5), .O6(u_p29_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p29_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g1_o5), .o6(u_p29_g1_o6));
`endif
  wire u_p29_g2_o5, u_p29_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p29_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g2_o5), .O6(u_p29_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p29_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g2_o5), .o6(u_p29_g2_o6));
`endif
  wire u_p29_g3_o5, u_p29_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p29_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g3_o5), .O6(u_p29_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p29_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g3_o5), .o6(u_p29_g3_o6));
`endif
  wire u_p29_g4_o5, u_p29_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p29_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g4_o5), .O6(u_p29_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p29_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g4_o5), .o6(u_p29_g4_o6));
`endif
  wire u_p29_g5_o5, u_p29_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p29_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g5_o5), .O6(u_p29_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p29_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g5_o5), .o6(u_p29_g5_o6));
`endif
  wire u_p29_g6_o5, u_p29_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p29_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g6_o5), .O6(u_p29_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p29_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g6_o5), .o6(u_p29_g6_o6));
`endif
  wire u_p29_g7_o5, u_p29_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p29_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g7_o5), .O6(u_p29_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p29_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g7_o5), .o6(u_p29_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p30_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g0_o5), .O6(u_p30_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p30_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g0_o5), .o6(u_p30_g0_o6));
`endif
  wire u_p30_g1_o5, u_p30_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p30_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g1_o5), .O6(u_p30_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p30_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g1_o5), .o6(u_p30_g1_o6));
`endif
  wire u_p30_g2_o5, u_p30_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p30_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g2_o5), .O6(u_p30_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p30_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g2_o5), .o6(u_p30_g2_o6));
`endif
  wire u_p30_g3_o5, u_p30_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p30_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g3_o5), .O6(u_p30_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p30_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g3_o5), .o6(u_p30_g3_o6));
`endif
  wire u_p30_g4_o5, u_p30_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p30_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g4_o5), .O6(u_p30_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p30_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g4_o5), .o6(u_p30_g4_o6));
`endif
  wire u_p30_g5_o5, u_p30_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p30_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g5_o5), .O6(u_p30_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p30_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g5_o5), .o6(u_p30_g5_o6));
`endif
  wire u_p30_g6_o5, u_p30_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p30_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g6_o5), .O6(u_p30_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p30_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g6_o5), .o6(u_p30_g6_o6));
`endif
  wire u_p30_g7_o5, u_p30_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p30_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g7_o5), .O6(u_p30_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p30_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g7_o5), .o6(u_p30_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p31_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g0_o5), .O6(u_p31_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p31_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g0_o5), .o6(u_p31_g0_o6));
`endif
  wire u_p31_g1_o5, u_p31_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p31_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g1_o5), .O6(u_p31_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p31_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g1_o5), .o6(u_p31_g1_o6));
`endif
  wire u_p31_g2_o5, u_p31_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p31_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g2_o5), .O6(u_p31_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p31_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g2_o5), .o6(u_p31_g2_o6));
`endif
  wire u_p31_g3_o5, u_p31_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p31_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g3_o5), .O6(u_p31_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p31_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g3_o5), .o6(u_p31_g3_o6));
`endif
  wire u_p31_g4_o5, u_p31_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p31_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g4_o5), .O6(u_p31_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p31_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g4_o5), .o6(u_p31_g4_o6));
`endif
  wire u_p31_g5_o5, u_p31_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p31_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g5_o5), .O6(u_p31_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p31_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g5_o5), .o6(u_p31_g5_o6));
`endif
  wire u_p31_g6_o5, u_p31_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p31_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g6_o5), .O6(u_p31_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p31_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g6_o5), .o6(u_p31_g6_o6));
`endif
  wire u_p31_g7_o5, u_p31_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p31_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g7_o5), .O6(u_p31_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p31_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g7_o5), .o6(u_p31_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p32_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g0_o5), .O6(u_p32_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p32_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g0_o5), .o6(u_p32_g0_o6));
`endif
  wire u_p32_g1_o5, u_p32_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p32_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g1_o5), .O6(u_p32_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p32_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g1_o5), .o6(u_p32_g1_o6));
`endif
  wire u_p32_g2_o5, u_p32_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p32_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g2_o5), .O6(u_p32_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p32_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g2_o5), .o6(u_p32_g2_o6));
`endif
  wire u_p32_g3_o5, u_p32_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p32_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g3_o5), .O6(u_p32_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p32_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g3_o5), .o6(u_p32_g3_o6));
`endif
  wire u_p32_g4_o5, u_p32_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p32_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g4_o5), .O6(u_p32_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p32_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g4_o5), .o6(u_p32_g4_o6));
`endif
  wire u_p32_g5_o5, u_p32_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p32_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g5_o5), .O6(u_p32_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p32_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g5_o5), .o6(u_p32_g5_o6));
`endif
  wire u_p32_g6_o5, u_p32_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p32_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g6_o5), .O6(u_p32_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p32_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g6_o5), .o6(u_p32_g6_o6));
`endif
  wire u_p32_g7_o5, u_p32_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p32_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g7_o5), .O6(u_p32_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p32_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g7_o5), .o6(u_p32_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p33_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g0_o5), .O6(u_p33_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p33_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g0_o5), .o6(u_p33_g0_o6));
`endif
  wire u_p33_g1_o5, u_p33_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p33_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g1_o5), .O6(u_p33_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p33_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g1_o5), .o6(u_p33_g1_o6));
`endif
  wire u_p33_g2_o5, u_p33_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p33_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g2_o5), .O6(u_p33_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p33_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g2_o5), .o6(u_p33_g2_o6));
`endif
  wire u_p33_g3_o5, u_p33_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p33_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g3_o5), .O6(u_p33_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p33_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g3_o5), .o6(u_p33_g3_o6));
`endif
  wire u_p33_g4_o5, u_p33_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p33_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g4_o5), .O6(u_p33_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p33_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g4_o5), .o6(u_p33_g4_o6));
`endif
  wire u_p33_g5_o5, u_p33_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p33_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g5_o5), .O6(u_p33_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p33_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g5_o5), .o6(u_p33_g5_o6));
`endif
  wire u_p33_g6_o5, u_p33_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p33_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g6_o5), .O6(u_p33_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p33_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g6_o5), .o6(u_p33_g6_o6));
`endif
  wire u_p33_g7_o5, u_p33_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p33_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g7_o5), .O6(u_p33_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p33_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g7_o5), .o6(u_p33_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p34_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g0_o5), .O6(u_p34_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p34_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g0_o5), .o6(u_p34_g0_o6));
`endif
  wire u_p34_g1_o5, u_p34_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p34_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g1_o5), .O6(u_p34_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p34_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g1_o5), .o6(u_p34_g1_o6));
`endif
  wire u_p34_g2_o5, u_p34_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p34_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g2_o5), .O6(u_p34_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p34_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g2_o5), .o6(u_p34_g2_o6));
`endif
  wire u_p34_g3_o5, u_p34_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p34_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g3_o5), .O6(u_p34_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p34_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g3_o5), .o6(u_p34_g3_o6));
`endif
  wire u_p34_g4_o5, u_p34_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p34_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g4_o5), .O6(u_p34_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p34_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g4_o5), .o6(u_p34_g4_o6));
`endif
  wire u_p34_g5_o5, u_p34_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p34_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g5_o5), .O6(u_p34_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p34_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g5_o5), .o6(u_p34_g5_o6));
`endif
  wire u_p34_g6_o5, u_p34_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p34_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g6_o5), .O6(u_p34_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p34_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g6_o5), .o6(u_p34_g6_o6));
`endif
  wire u_p34_g7_o5, u_p34_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p34_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g7_o5), .O6(u_p34_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p34_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g7_o5), .o6(u_p34_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p35_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g0_o5), .O6(u_p35_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p35_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g0_o5), .o6(u_p35_g0_o6));
`endif
  wire u_p35_g1_o5, u_p35_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p35_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g1_o5), .O6(u_p35_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p35_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g1_o5), .o6(u_p35_g1_o6));
`endif
  wire u_p35_g2_o5, u_p35_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p35_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g2_o5), .O6(u_p35_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p35_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g2_o5), .o6(u_p35_g2_o6));
`endif
  wire u_p35_g3_o5, u_p35_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p35_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g3_o5), .O6(u_p35_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p35_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g3_o5), .o6(u_p35_g3_o6));
`endif
  wire u_p35_g4_o5, u_p35_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p35_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g4_o5), .O6(u_p35_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p35_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g4_o5), .o6(u_p35_g4_o6));
`endif
  wire u_p35_g5_o5, u_p35_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p35_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g5_o5), .O6(u_p35_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p35_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g5_o5), .o6(u_p35_g5_o6));
`endif
  wire u_p35_g6_o5, u_p35_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p35_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g6_o5), .O6(u_p35_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p35_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g6_o5), .o6(u_p35_g6_o6));
`endif
  wire u_p35_g7_o5, u_p35_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p35_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g7_o5), .O6(u_p35_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p35_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g7_o5), .o6(u_p35_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p36_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g0_o5), .O6(u_p36_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p36_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g0_o5), .o6(u_p36_g0_o6));
`endif
  wire u_p36_g1_o5, u_p36_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p36_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g1_o5), .O6(u_p36_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p36_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g1_o5), .o6(u_p36_g1_o6));
`endif
  wire u_p36_g2_o5, u_p36_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p36_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g2_o5), .O6(u_p36_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p36_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g2_o5), .o6(u_p36_g2_o6));
`endif
  wire u_p36_g3_o5, u_p36_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p36_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g3_o5), .O6(u_p36_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p36_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g3_o5), .o6(u_p36_g3_o6));
`endif
  wire u_p36_g4_o5, u_p36_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p36_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g4_o5), .O6(u_p36_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p36_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g4_o5), .o6(u_p36_g4_o6));
`endif
  wire u_p36_g5_o5, u_p36_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p36_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g5_o5), .O6(u_p36_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p36_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g5_o5), .o6(u_p36_g5_o6));
`endif
  wire u_p36_g6_o5, u_p36_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p36_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g6_o5), .O6(u_p36_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p36_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g6_o5), .o6(u_p36_g6_o6));
`endif
  wire u_p36_g7_o5, u_p36_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p36_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g7_o5), .O6(u_p36_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p36_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g7_o5), .o6(u_p36_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p37_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g0_o5), .O6(u_p37_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p37_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g0_o5), .o6(u_p37_g0_o6));
`endif
  wire u_p37_g1_o5, u_p37_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p37_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g1_o5), .O6(u_p37_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p37_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g1_o5), .o6(u_p37_g1_o6));
`endif
  wire u_p37_g2_o5, u_p37_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p37_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g2_o5), .O6(u_p37_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p37_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g2_o5), .o6(u_p37_g2_o6));
`endif
  wire u_p37_g3_o5, u_p37_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p37_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g3_o5), .O6(u_p37_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p37_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g3_o5), .o6(u_p37_g3_o6));
`endif
  wire u_p37_g4_o5, u_p37_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p37_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g4_o5), .O6(u_p37_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p37_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g4_o5), .o6(u_p37_g4_o6));
`endif
  wire u_p37_g5_o5, u_p37_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p37_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g5_o5), .O6(u_p37_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p37_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g5_o5), .o6(u_p37_g5_o6));
`endif
  wire u_p37_g6_o5, u_p37_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p37_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g6_o5), .O6(u_p37_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p37_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g6_o5), .o6(u_p37_g6_o6));
`endif
  wire u_p37_g7_o5, u_p37_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p37_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g7_o5), .O6(u_p37_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p37_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g7_o5), .o6(u_p37_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p38_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g0_o5), .O6(u_p38_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p38_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g0_o5), .o6(u_p38_g0_o6));
`endif
  wire u_p38_g1_o5, u_p38_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p38_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g1_o5), .O6(u_p38_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p38_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g1_o5), .o6(u_p38_g1_o6));
`endif
  wire u_p38_g2_o5, u_p38_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p38_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g2_o5), .O6(u_p38_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p38_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g2_o5), .o6(u_p38_g2_o6));
`endif
  wire u_p38_g3_o5, u_p38_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p38_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g3_o5), .O6(u_p38_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p38_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g3_o5), .o6(u_p38_g3_o6));
`endif
  wire u_p38_g4_o5, u_p38_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p38_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g4_o5), .O6(u_p38_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p38_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g4_o5), .o6(u_p38_g4_o6));
`endif
  wire u_p38_g5_o5, u_p38_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p38_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g5_o5), .O6(u_p38_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p38_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g5_o5), .o6(u_p38_g5_o6));
`endif
  wire u_p38_g6_o5, u_p38_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p38_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g6_o5), .O6(u_p38_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p38_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g6_o5), .o6(u_p38_g6_o6));
`endif
  wire u_p38_g7_o5, u_p38_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p38_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g7_o5), .O6(u_p38_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p38_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g7_o5), .o6(u_p38_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p39_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g0_o5), .O6(u_p39_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p39_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g0_o5), .o6(u_p39_g0_o6));
`endif
  wire u_p39_g1_o5, u_p39_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p39_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g1_o5), .O6(u_p39_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p39_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g1_o5), .o6(u_p39_g1_o6));
`endif
  wire u_p39_g2_o5, u_p39_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p39_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g2_o5), .O6(u_p39_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p39_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g2_o5), .o6(u_p39_g2_o6));
`endif
  wire u_p39_g3_o5, u_p39_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p39_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g3_o5), .O6(u_p39_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p39_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g3_o5), .o6(u_p39_g3_o6));
`endif
  wire u_p39_g4_o5, u_p39_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p39_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g4_o5), .O6(u_p39_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p39_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g4_o5), .o6(u_p39_g4_o6));
`endif
  wire u_p39_g5_o5, u_p39_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p39_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g5_o5), .O6(u_p39_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p39_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g5_o5), .o6(u_p39_g5_o6));
`endif
  wire u_p39_g6_o5, u_p39_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p39_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g6_o5), .O6(u_p39_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p39_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g6_o5), .o6(u_p39_g6_o6));
`endif
  wire u_p39_g7_o5, u_p39_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p39_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g7_o5), .O6(u_p39_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p39_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g7_o5), .o6(u_p39_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p40_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g0_o5), .O6(u_p40_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p40_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g0_o5), .o6(u_p40_g0_o6));
`endif
  wire u_p40_g1_o5, u_p40_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p40_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g1_o5), .O6(u_p40_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p40_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g1_o5), .o6(u_p40_g1_o6));
`endif
  wire u_p40_g2_o5, u_p40_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p40_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g2_o5), .O6(u_p40_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p40_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g2_o5), .o6(u_p40_g2_o6));
`endif
  wire u_p40_g3_o5, u_p40_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p40_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g3_o5), .O6(u_p40_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p40_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g3_o5), .o6(u_p40_g3_o6));
`endif
  wire u_p40_g4_o5, u_p40_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p40_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g4_o5), .O6(u_p40_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p40_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g4_o5), .o6(u_p40_g4_o6));
`endif
  wire u_p40_g5_o5, u_p40_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p40_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g5_o5), .O6(u_p40_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p40_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g5_o5), .o6(u_p40_g5_o6));
`endif
  wire u_p40_g6_o5, u_p40_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p40_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g6_o5), .O6(u_p40_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p40_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g6_o5), .o6(u_p40_g6_o6));
`endif
  wire u_p40_g7_o5, u_p40_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p40_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g7_o5), .O6(u_p40_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p40_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g7_o5), .o6(u_p40_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p41_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g0_o5), .O6(u_p41_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p41_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g0_o5), .o6(u_p41_g0_o6));
`endif
  wire u_p41_g1_o5, u_p41_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p41_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g1_o5), .O6(u_p41_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p41_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g1_o5), .o6(u_p41_g1_o6));
`endif
  wire u_p41_g2_o5, u_p41_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p41_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g2_o5), .O6(u_p41_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p41_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g2_o5), .o6(u_p41_g2_o6));
`endif
  wire u_p41_g3_o5, u_p41_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p41_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g3_o5), .O6(u_p41_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p41_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g3_o5), .o6(u_p41_g3_o6));
`endif
  wire u_p41_g4_o5, u_p41_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p41_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g4_o5), .O6(u_p41_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p41_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g4_o5), .o6(u_p41_g4_o6));
`endif
  wire u_p41_g5_o5, u_p41_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p41_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g5_o5), .O6(u_p41_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p41_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g5_o5), .o6(u_p41_g5_o6));
`endif
  wire u_p41_g6_o5, u_p41_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p41_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g6_o5), .O6(u_p41_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p41_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g6_o5), .o6(u_p41_g6_o6));
`endif
  wire u_p41_g7_o5, u_p41_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p41_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g7_o5), .O6(u_p41_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p41_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g7_o5), .o6(u_p41_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p42_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g0_o5), .O6(u_p42_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p42_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g0_o5), .o6(u_p42_g0_o6));
`endif
  wire u_p42_g1_o5, u_p42_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p42_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g1_o5), .O6(u_p42_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p42_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g1_o5), .o6(u_p42_g1_o6));
`endif
  wire u_p42_g2_o5, u_p42_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p42_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g2_o5), .O6(u_p42_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p42_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g2_o5), .o6(u_p42_g2_o6));
`endif
  wire u_p42_g3_o5, u_p42_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p42_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g3_o5), .O6(u_p42_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p42_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g3_o5), .o6(u_p42_g3_o6));
`endif
  wire u_p42_g4_o5, u_p42_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p42_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g4_o5), .O6(u_p42_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p42_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g4_o5), .o6(u_p42_g4_o6));
`endif
  wire u_p42_g5_o5, u_p42_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p42_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g5_o5), .O6(u_p42_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p42_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g5_o5), .o6(u_p42_g5_o6));
`endif
  wire u_p42_g6_o5, u_p42_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p42_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g6_o5), .O6(u_p42_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p42_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g6_o5), .o6(u_p42_g6_o6));
`endif
  wire u_p42_g7_o5, u_p42_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p42_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g7_o5), .O6(u_p42_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p42_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g7_o5), .o6(u_p42_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p43_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g0_o5), .O6(u_p43_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p43_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g0_o5), .o6(u_p43_g0_o6));
`endif
  wire u_p43_g1_o5, u_p43_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p43_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g1_o5), .O6(u_p43_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p43_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g1_o5), .o6(u_p43_g1_o6));
`endif
  wire u_p43_g2_o5, u_p43_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p43_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g2_o5), .O6(u_p43_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p43_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g2_o5), .o6(u_p43_g2_o6));
`endif
  wire u_p43_g3_o5, u_p43_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p43_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g3_o5), .O6(u_p43_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p43_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g3_o5), .o6(u_p43_g3_o6));
`endif
  wire u_p43_g4_o5, u_p43_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p43_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g4_o5), .O6(u_p43_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p43_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g4_o5), .o6(u_p43_g4_o6));
`endif
  wire u_p43_g5_o5, u_p43_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p43_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g5_o5), .O6(u_p43_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p43_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g5_o5), .o6(u_p43_g5_o6));
`endif
  wire u_p43_g6_o5, u_p43_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p43_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g6_o5), .O6(u_p43_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p43_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g6_o5), .o6(u_p43_g6_o6));
`endif
  wire u_p43_g7_o5, u_p43_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p43_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g7_o5), .O6(u_p43_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p43_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g7_o5), .o6(u_p43_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p44_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g0_o5), .O6(u_p44_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p44_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g0_o5), .o6(u_p44_g0_o6));
`endif
  wire u_p44_g1_o5, u_p44_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p44_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g1_o5), .O6(u_p44_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p44_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g1_o5), .o6(u_p44_g1_o6));
`endif
  wire u_p44_g2_o5, u_p44_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p44_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g2_o5), .O6(u_p44_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p44_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g2_o5), .o6(u_p44_g2_o6));
`endif
  wire u_p44_g3_o5, u_p44_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p44_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g3_o5), .O6(u_p44_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p44_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g3_o5), .o6(u_p44_g3_o6));
`endif
  wire u_p44_g4_o5, u_p44_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p44_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g4_o5), .O6(u_p44_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p44_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g4_o5), .o6(u_p44_g4_o6));
`endif
  wire u_p44_g5_o5, u_p44_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p44_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g5_o5), .O6(u_p44_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p44_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g5_o5), .o6(u_p44_g5_o6));
`endif
  wire u_p44_g6_o5, u_p44_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p44_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g6_o5), .O6(u_p44_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p44_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g6_o5), .o6(u_p44_g6_o6));
`endif
  wire u_p44_g7_o5, u_p44_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p44_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g7_o5), .O6(u_p44_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p44_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g7_o5), .o6(u_p44_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p45_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g0_o5), .O6(u_p45_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p45_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g0_o5), .o6(u_p45_g0_o6));
`endif
  wire u_p45_g1_o5, u_p45_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p45_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g1_o5), .O6(u_p45_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p45_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g1_o5), .o6(u_p45_g1_o6));
`endif
  wire u_p45_g2_o5, u_p45_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p45_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g2_o5), .O6(u_p45_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p45_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g2_o5), .o6(u_p45_g2_o6));
`endif
  wire u_p45_g3_o5, u_p45_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p45_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g3_o5), .O6(u_p45_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p45_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g3_o5), .o6(u_p45_g3_o6));
`endif
  wire u_p45_g4_o5, u_p45_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p45_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g4_o5), .O6(u_p45_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p45_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g4_o5), .o6(u_p45_g4_o6));
`endif
  wire u_p45_g5_o5, u_p45_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p45_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g5_o5), .O6(u_p45_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p45_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g5_o5), .o6(u_p45_g5_o6));
`endif
  wire u_p45_g6_o5, u_p45_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p45_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g6_o5), .O6(u_p45_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p45_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g6_o5), .o6(u_p45_g6_o6));
`endif
  wire u_p45_g7_o5, u_p45_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p45_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g7_o5), .O6(u_p45_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p45_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g7_o5), .o6(u_p45_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p46_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g0_o5), .O6(u_p46_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p46_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g0_o5), .o6(u_p46_g0_o6));
`endif
  wire u_p46_g1_o5, u_p46_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p46_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g1_o5), .O6(u_p46_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p46_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g1_o5), .o6(u_p46_g1_o6));
`endif
  wire u_p46_g2_o5, u_p46_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p46_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g2_o5), .O6(u_p46_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p46_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g2_o5), .o6(u_p46_g2_o6));
`endif
  wire u_p46_g3_o5, u_p46_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p46_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g3_o5), .O6(u_p46_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p46_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g3_o5), .o6(u_p46_g3_o6));
`endif
  wire u_p46_g4_o5, u_p46_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p46_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g4_o5), .O6(u_p46_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p46_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g4_o5), .o6(u_p46_g4_o6));
`endif
  wire u_p46_g5_o5, u_p46_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p46_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g5_o5), .O6(u_p46_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p46_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g5_o5), .o6(u_p46_g5_o6));
`endif
  wire u_p46_g6_o5, u_p46_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p46_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g6_o5), .O6(u_p46_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p46_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g6_o5), .o6(u_p46_g6_o6));
`endif
  wire u_p46_g7_o5, u_p46_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p46_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g7_o5), .O6(u_p46_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p46_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g7_o5), .o6(u_p46_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p47_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g0_o5), .O6(u_p47_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p47_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g0_o5), .o6(u_p47_g0_o6));
`endif
  wire u_p47_g1_o5, u_p47_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p47_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g1_o5), .O6(u_p47_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p47_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g1_o5), .o6(u_p47_g1_o6));
`endif
  wire u_p47_g2_o5, u_p47_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p47_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g2_o5), .O6(u_p47_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p47_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g2_o5), .o6(u_p47_g2_o6));
`endif
  wire u_p47_g3_o5, u_p47_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p47_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g3_o5), .O6(u_p47_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p47_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g3_o5), .o6(u_p47_g3_o6));
`endif
  wire u_p47_g4_o5, u_p47_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p47_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g4_o5), .O6(u_p47_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p47_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g4_o5), .o6(u_p47_g4_o6));
`endif
  wire u_p47_g5_o5, u_p47_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p47_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g5_o5), .O6(u_p47_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p47_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g5_o5), .o6(u_p47_g5_o6));
`endif
  wire u_p47_g6_o5, u_p47_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p47_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g6_o5), .O6(u_p47_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p47_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g6_o5), .o6(u_p47_g6_o6));
`endif
  wire u_p47_g7_o5, u_p47_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p47_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g7_o5), .O6(u_p47_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p47_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g7_o5), .o6(u_p47_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p48_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g0_o5), .O6(u_p48_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p48_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g0_o5), .o6(u_p48_g0_o6));
`endif
  wire u_p48_g1_o5, u_p48_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p48_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g1_o5), .O6(u_p48_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p48_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g1_o5), .o6(u_p48_g1_o6));
`endif
  wire u_p48_g2_o5, u_p48_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p48_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g2_o5), .O6(u_p48_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p48_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g2_o5), .o6(u_p48_g2_o6));
`endif
  wire u_p48_g3_o5, u_p48_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p48_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g3_o5), .O6(u_p48_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p48_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g3_o5), .o6(u_p48_g3_o6));
`endif
  wire u_p48_g4_o5, u_p48_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p48_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g4_o5), .O6(u_p48_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p48_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g4_o5), .o6(u_p48_g4_o6));
`endif
  wire u_p48_g5_o5, u_p48_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p48_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g5_o5), .O6(u_p48_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p48_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g5_o5), .o6(u_p48_g5_o6));
`endif
  wire u_p48_g6_o5, u_p48_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p48_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g6_o5), .O6(u_p48_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p48_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g6_o5), .o6(u_p48_g6_o6));
`endif
  wire u_p48_g7_o5, u_p48_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p48_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g7_o5), .O6(u_p48_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p48_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g7_o5), .o6(u_p48_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p49_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g0_o5), .O6(u_p49_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p49_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g0_o5), .o6(u_p49_g0_o6));
`endif
  wire u_p49_g1_o5, u_p49_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p49_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g1_o5), .O6(u_p49_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p49_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g1_o5), .o6(u_p49_g1_o6));
`endif
  wire u_p49_g2_o5, u_p49_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p49_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g2_o5), .O6(u_p49_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p49_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g2_o5), .o6(u_p49_g2_o6));
`endif
  wire u_p49_g3_o5, u_p49_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p49_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g3_o5), .O6(u_p49_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p49_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g3_o5), .o6(u_p49_g3_o6));
`endif
  wire u_p49_g4_o5, u_p49_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p49_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g4_o5), .O6(u_p49_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p49_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g4_o5), .o6(u_p49_g4_o6));
`endif
  wire u_p49_g5_o5, u_p49_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p49_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g5_o5), .O6(u_p49_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p49_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g5_o5), .o6(u_p49_g5_o6));
`endif
  wire u_p49_g6_o5, u_p49_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p49_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g6_o5), .O6(u_p49_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p49_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g6_o5), .o6(u_p49_g6_o6));
`endif
  wire u_p49_g7_o5, u_p49_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p49_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g7_o5), .O6(u_p49_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p49_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g7_o5), .o6(u_p49_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p50_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g0_o5), .O6(u_p50_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p50_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g0_o5), .o6(u_p50_g0_o6));
`endif
  wire u_p50_g1_o5, u_p50_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p50_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g1_o5), .O6(u_p50_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p50_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g1_o5), .o6(u_p50_g1_o6));
`endif
  wire u_p50_g2_o5, u_p50_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p50_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g2_o5), .O6(u_p50_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p50_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g2_o5), .o6(u_p50_g2_o6));
`endif
  wire u_p50_g3_o5, u_p50_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p50_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g3_o5), .O6(u_p50_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p50_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g3_o5), .o6(u_p50_g3_o6));
`endif
  wire u_p50_g4_o5, u_p50_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p50_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g4_o5), .O6(u_p50_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p50_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g4_o5), .o6(u_p50_g4_o6));
`endif
  wire u_p50_g5_o5, u_p50_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p50_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g5_o5), .O6(u_p50_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p50_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g5_o5), .o6(u_p50_g5_o6));
`endif
  wire u_p50_g6_o5, u_p50_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p50_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g6_o5), .O6(u_p50_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p50_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g6_o5), .o6(u_p50_g6_o6));
`endif
  wire u_p50_g7_o5, u_p50_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p50_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g7_o5), .O6(u_p50_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p50_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g7_o5), .o6(u_p50_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p51_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g0_o5), .O6(u_p51_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p51_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g0_o5), .o6(u_p51_g0_o6));
`endif
  wire u_p51_g1_o5, u_p51_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p51_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g1_o5), .O6(u_p51_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p51_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g1_o5), .o6(u_p51_g1_o6));
`endif
  wire u_p51_g2_o5, u_p51_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p51_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g2_o5), .O6(u_p51_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p51_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g2_o5), .o6(u_p51_g2_o6));
`endif
  wire u_p51_g3_o5, u_p51_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p51_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g3_o5), .O6(u_p51_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p51_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g3_o5), .o6(u_p51_g3_o6));
`endif
  wire u_p51_g4_o5, u_p51_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p51_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g4_o5), .O6(u_p51_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p51_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g4_o5), .o6(u_p51_g4_o6));
`endif
  wire u_p51_g5_o5, u_p51_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p51_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g5_o5), .O6(u_p51_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p51_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g5_o5), .o6(u_p51_g5_o6));
`endif
  wire u_p51_g6_o5, u_p51_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p51_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g6_o5), .O6(u_p51_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p51_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g6_o5), .o6(u_p51_g6_o6));
`endif
  wire u_p51_g7_o5, u_p51_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p51_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g7_o5), .O6(u_p51_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p51_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g7_o5), .o6(u_p51_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p52_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g0_o5), .O6(u_p52_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p52_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g0_o5), .o6(u_p52_g0_o6));
`endif
  wire u_p52_g1_o5, u_p52_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p52_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g1_o5), .O6(u_p52_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p52_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g1_o5), .o6(u_p52_g1_o6));
`endif
  wire u_p52_g2_o5, u_p52_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p52_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g2_o5), .O6(u_p52_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p52_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g2_o5), .o6(u_p52_g2_o6));
`endif
  wire u_p52_g3_o5, u_p52_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p52_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g3_o5), .O6(u_p52_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p52_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g3_o5), .o6(u_p52_g3_o6));
`endif
  wire u_p52_g4_o5, u_p52_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p52_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g4_o5), .O6(u_p52_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p52_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g4_o5), .o6(u_p52_g4_o6));
`endif
  wire u_p52_g5_o5, u_p52_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p52_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g5_o5), .O6(u_p52_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p52_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g5_o5), .o6(u_p52_g5_o6));
`endif
  wire u_p52_g6_o5, u_p52_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p52_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g6_o5), .O6(u_p52_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p52_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g6_o5), .o6(u_p52_g6_o6));
`endif
  wire u_p52_g7_o5, u_p52_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p52_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g7_o5), .O6(u_p52_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p52_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g7_o5), .o6(u_p52_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p53_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g0_o5), .O6(u_p53_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p53_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g0_o5), .o6(u_p53_g0_o6));
`endif
  wire u_p53_g1_o5, u_p53_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p53_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g1_o5), .O6(u_p53_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p53_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g1_o5), .o6(u_p53_g1_o6));
`endif
  wire u_p53_g2_o5, u_p53_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p53_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g2_o5), .O6(u_p53_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p53_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g2_o5), .o6(u_p53_g2_o6));
`endif
  wire u_p53_g3_o5, u_p53_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p53_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g3_o5), .O6(u_p53_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p53_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g3_o5), .o6(u_p53_g3_o6));
`endif
  wire u_p53_g4_o5, u_p53_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p53_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g4_o5), .O6(u_p53_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p53_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g4_o5), .o6(u_p53_g4_o6));
`endif
  wire u_p53_g5_o5, u_p53_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p53_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g5_o5), .O6(u_p53_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p53_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g5_o5), .o6(u_p53_g5_o6));
`endif
  wire u_p53_g6_o5, u_p53_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p53_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g6_o5), .O6(u_p53_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p53_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g6_o5), .o6(u_p53_g6_o6));
`endif
  wire u_p53_g7_o5, u_p53_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p53_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g7_o5), .O6(u_p53_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p53_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g7_o5), .o6(u_p53_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p54_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g0_o5), .O6(u_p54_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p54_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g0_o5), .o6(u_p54_g0_o6));
`endif
  wire u_p54_g1_o5, u_p54_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p54_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g1_o5), .O6(u_p54_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p54_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g1_o5), .o6(u_p54_g1_o6));
`endif
  wire u_p54_g2_o5, u_p54_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p54_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g2_o5), .O6(u_p54_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p54_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g2_o5), .o6(u_p54_g2_o6));
`endif
  wire u_p54_g3_o5, u_p54_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p54_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g3_o5), .O6(u_p54_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p54_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g3_o5), .o6(u_p54_g3_o6));
`endif
  wire u_p54_g4_o5, u_p54_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p54_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g4_o5), .O6(u_p54_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p54_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g4_o5), .o6(u_p54_g4_o6));
`endif
  wire u_p54_g5_o5, u_p54_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p54_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g5_o5), .O6(u_p54_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p54_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g5_o5), .o6(u_p54_g5_o6));
`endif
  wire u_p54_g6_o5, u_p54_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p54_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g6_o5), .O6(u_p54_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p54_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g6_o5), .o6(u_p54_g6_o6));
`endif
  wire u_p54_g7_o5, u_p54_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p54_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g7_o5), .O6(u_p54_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p54_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g7_o5), .o6(u_p54_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p55_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g0_o5), .O6(u_p55_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p55_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g0_o5), .o6(u_p55_g0_o6));
`endif
  wire u_p55_g1_o5, u_p55_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p55_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g1_o5), .O6(u_p55_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p55_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g1_o5), .o6(u_p55_g1_o6));
`endif
  wire u_p55_g2_o5, u_p55_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p55_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g2_o5), .O6(u_p55_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p55_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g2_o5), .o6(u_p55_g2_o6));
`endif
  wire u_p55_g3_o5, u_p55_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p55_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g3_o5), .O6(u_p55_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p55_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g3_o5), .o6(u_p55_g3_o6));
`endif
  wire u_p55_g4_o5, u_p55_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p55_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g4_o5), .O6(u_p55_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p55_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g4_o5), .o6(u_p55_g4_o6));
`endif
  wire u_p55_g5_o5, u_p55_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p55_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g5_o5), .O6(u_p55_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p55_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g5_o5), .o6(u_p55_g5_o6));
`endif
  wire u_p55_g6_o5, u_p55_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p55_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g6_o5), .O6(u_p55_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p55_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g6_o5), .o6(u_p55_g6_o6));
`endif
  wire u_p55_g7_o5, u_p55_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p55_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g7_o5), .O6(u_p55_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p55_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g7_o5), .o6(u_p55_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p56_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g0_o5), .O6(u_p56_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p56_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g0_o5), .o6(u_p56_g0_o6));
`endif
  wire u_p56_g1_o5, u_p56_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p56_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g1_o5), .O6(u_p56_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p56_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g1_o5), .o6(u_p56_g1_o6));
`endif
  wire u_p56_g2_o5, u_p56_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p56_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g2_o5), .O6(u_p56_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p56_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g2_o5), .o6(u_p56_g2_o6));
`endif
  wire u_p56_g3_o5, u_p56_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p56_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g3_o5), .O6(u_p56_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p56_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g3_o5), .o6(u_p56_g3_o6));
`endif
  wire u_p56_g4_o5, u_p56_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p56_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g4_o5), .O6(u_p56_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p56_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g4_o5), .o6(u_p56_g4_o6));
`endif
  wire u_p56_g5_o5, u_p56_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p56_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g5_o5), .O6(u_p56_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p56_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g5_o5), .o6(u_p56_g5_o6));
`endif
  wire u_p56_g6_o5, u_p56_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p56_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g6_o5), .O6(u_p56_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p56_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g6_o5), .o6(u_p56_g6_o6));
`endif
  wire u_p56_g7_o5, u_p56_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p56_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g7_o5), .O6(u_p56_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p56_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g7_o5), .o6(u_p56_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p57_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g0_o5), .O6(u_p57_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p57_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g0_o5), .o6(u_p57_g0_o6));
`endif
  wire u_p57_g1_o5, u_p57_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p57_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g1_o5), .O6(u_p57_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p57_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g1_o5), .o6(u_p57_g1_o6));
`endif
  wire u_p57_g2_o5, u_p57_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p57_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g2_o5), .O6(u_p57_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p57_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g2_o5), .o6(u_p57_g2_o6));
`endif
  wire u_p57_g3_o5, u_p57_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p57_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g3_o5), .O6(u_p57_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p57_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g3_o5), .o6(u_p57_g3_o6));
`endif
  wire u_p57_g4_o5, u_p57_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p57_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g4_o5), .O6(u_p57_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p57_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g4_o5), .o6(u_p57_g4_o6));
`endif
  wire u_p57_g5_o5, u_p57_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p57_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g5_o5), .O6(u_p57_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p57_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g5_o5), .o6(u_p57_g5_o6));
`endif
  wire u_p57_g6_o5, u_p57_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p57_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g6_o5), .O6(u_p57_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p57_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g6_o5), .o6(u_p57_g6_o6));
`endif
  wire u_p57_g7_o5, u_p57_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p57_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g7_o5), .O6(u_p57_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p57_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g7_o5), .o6(u_p57_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p58_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g0_o5), .O6(u_p58_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p58_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g0_o5), .o6(u_p58_g0_o6));
`endif
  wire u_p58_g1_o5, u_p58_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p58_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g1_o5), .O6(u_p58_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p58_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g1_o5), .o6(u_p58_g1_o6));
`endif
  wire u_p58_g2_o5, u_p58_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p58_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g2_o5), .O6(u_p58_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p58_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g2_o5), .o6(u_p58_g2_o6));
`endif
  wire u_p58_g3_o5, u_p58_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p58_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g3_o5), .O6(u_p58_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p58_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g3_o5), .o6(u_p58_g3_o6));
`endif
  wire u_p58_g4_o5, u_p58_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p58_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g4_o5), .O6(u_p58_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p58_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g4_o5), .o6(u_p58_g4_o6));
`endif
  wire u_p58_g5_o5, u_p58_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p58_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g5_o5), .O6(u_p58_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p58_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g5_o5), .o6(u_p58_g5_o6));
`endif
  wire u_p58_g6_o5, u_p58_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p58_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g6_o5), .O6(u_p58_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p58_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g6_o5), .o6(u_p58_g6_o6));
`endif
  wire u_p58_g7_o5, u_p58_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p58_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g7_o5), .O6(u_p58_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p58_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g7_o5), .o6(u_p58_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p59_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g0_o5), .O6(u_p59_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p59_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g0_o5), .o6(u_p59_g0_o6));
`endif
  wire u_p59_g1_o5, u_p59_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p59_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g1_o5), .O6(u_p59_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p59_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g1_o5), .o6(u_p59_g1_o6));
`endif
  wire u_p59_g2_o5, u_p59_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p59_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g2_o5), .O6(u_p59_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p59_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g2_o5), .o6(u_p59_g2_o6));
`endif
  wire u_p59_g3_o5, u_p59_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p59_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g3_o5), .O6(u_p59_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p59_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g3_o5), .o6(u_p59_g3_o6));
`endif
  wire u_p59_g4_o5, u_p59_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p59_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g4_o5), .O6(u_p59_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p59_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g4_o5), .o6(u_p59_g4_o6));
`endif
  wire u_p59_g5_o5, u_p59_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p59_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g5_o5), .O6(u_p59_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p59_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g5_o5), .o6(u_p59_g5_o6));
`endif
  wire u_p59_g6_o5, u_p59_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p59_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g6_o5), .O6(u_p59_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p59_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g6_o5), .o6(u_p59_g6_o6));
`endif
  wire u_p59_g7_o5, u_p59_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p59_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g7_o5), .O6(u_p59_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p59_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g7_o5), .o6(u_p59_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p60_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g0_o5), .O6(u_p60_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p60_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g0_o5), .o6(u_p60_g0_o6));
`endif
  wire u_p60_g1_o5, u_p60_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p60_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g1_o5), .O6(u_p60_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p60_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g1_o5), .o6(u_p60_g1_o6));
`endif
  wire u_p60_g2_o5, u_p60_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p60_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g2_o5), .O6(u_p60_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p60_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g2_o5), .o6(u_p60_g2_o6));
`endif
  wire u_p60_g3_o5, u_p60_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p60_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g3_o5), .O6(u_p60_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p60_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g3_o5), .o6(u_p60_g3_o6));
`endif
  wire u_p60_g4_o5, u_p60_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p60_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g4_o5), .O6(u_p60_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p60_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g4_o5), .o6(u_p60_g4_o6));
`endif
  wire u_p60_g5_o5, u_p60_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p60_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g5_o5), .O6(u_p60_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p60_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g5_o5), .o6(u_p60_g5_o6));
`endif
  wire u_p60_g6_o5, u_p60_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p60_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g6_o5), .O6(u_p60_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p60_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g6_o5), .o6(u_p60_g6_o6));
`endif
  wire u_p60_g7_o5, u_p60_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p60_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g7_o5), .O6(u_p60_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p60_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g7_o5), .o6(u_p60_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p61_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g0_o5), .O6(u_p61_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p61_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g0_o5), .o6(u_p61_g0_o6));
`endif
  wire u_p61_g1_o5, u_p61_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p61_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g1_o5), .O6(u_p61_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p61_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g1_o5), .o6(u_p61_g1_o6));
`endif
  wire u_p61_g2_o5, u_p61_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p61_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g2_o5), .O6(u_p61_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p61_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g2_o5), .o6(u_p61_g2_o6));
`endif
  wire u_p61_g3_o5, u_p61_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p61_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g3_o5), .O6(u_p61_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p61_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g3_o5), .o6(u_p61_g3_o6));
`endif
  wire u_p61_g4_o5, u_p61_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p61_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g4_o5), .O6(u_p61_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p61_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g4_o5), .o6(u_p61_g4_o6));
`endif
  wire u_p61_g5_o5, u_p61_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p61_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g5_o5), .O6(u_p61_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p61_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g5_o5), .o6(u_p61_g5_o6));
`endif
  wire u_p61_g6_o5, u_p61_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p61_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g6_o5), .O6(u_p61_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p61_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g6_o5), .o6(u_p61_g6_o6));
`endif
  wire u_p61_g7_o5, u_p61_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p61_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g7_o5), .O6(u_p61_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p61_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g7_o5), .o6(u_p61_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p62_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g0_o5), .O6(u_p62_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p62_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g0_o5), .o6(u_p62_g0_o6));
`endif
  wire u_p62_g1_o5, u_p62_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p62_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g1_o5), .O6(u_p62_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p62_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g1_o5), .o6(u_p62_g1_o6));
`endif
  wire u_p62_g2_o5, u_p62_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p62_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g2_o5), .O6(u_p62_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p62_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g2_o5), .o6(u_p62_g2_o6));
`endif
  wire u_p62_g3_o5, u_p62_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p62_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g3_o5), .O6(u_p62_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p62_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g3_o5), .o6(u_p62_g3_o6));
`endif
  wire u_p62_g4_o5, u_p62_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p62_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g4_o5), .O6(u_p62_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p62_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g4_o5), .o6(u_p62_g4_o6));
`endif
  wire u_p62_g5_o5, u_p62_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p62_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g5_o5), .O6(u_p62_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p62_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g5_o5), .o6(u_p62_g5_o6));
`endif
  wire u_p62_g6_o5, u_p62_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p62_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g6_o5), .O6(u_p62_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p62_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g6_o5), .o6(u_p62_g6_o6));
`endif
  wire u_p62_g7_o5, u_p62_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p62_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g7_o5), .O6(u_p62_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p62_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g7_o5), .o6(u_p62_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p63_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g0_o5), .O6(u_p63_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p63_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g0_o5), .o6(u_p63_g0_o6));
`endif
  wire u_p63_g1_o5, u_p63_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p63_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g1_o5), .O6(u_p63_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p63_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g1_o5), .o6(u_p63_g1_o6));
`endif
  wire u_p63_g2_o5, u_p63_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p63_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g2_o5), .O6(u_p63_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p63_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g2_o5), .o6(u_p63_g2_o6));
`endif
  wire u_p63_g3_o5, u_p63_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p63_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g3_o5), .O6(u_p63_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p63_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g3_o5), .o6(u_p63_g3_o6));
`endif
  wire u_p63_g4_o5, u_p63_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p63_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g4_o5), .O6(u_p63_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p63_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g4_o5), .o6(u_p63_g4_o6));
`endif
  wire u_p63_g5_o5, u_p63_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p63_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g5_o5), .O6(u_p63_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p63_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g5_o5), .o6(u_p63_g5_o6));
`endif
  wire u_p63_g6_o5, u_p63_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p63_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g6_o5), .O6(u_p63_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p63_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g6_o5), .o6(u_p63_g6_o6));
`endif
  wire u_p63_g7_o5, u_p63_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p63_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g7_o5), .O6(u_p63_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p63_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g7_o5), .o6(u_p63_g7_o6));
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
