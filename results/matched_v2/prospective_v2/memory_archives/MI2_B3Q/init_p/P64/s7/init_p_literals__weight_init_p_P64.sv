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
  (* keep *) LUT6_2 #(.INIT(64'h4635f380a9ca0c6f)) u_p0_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g0_o5), .O6(u_p0_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h4635f380a9ca0c6f)) u_p0_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g0_o5), .o6(u_p0_g0_o6));
`endif
  wire u_p0_g1_o5, u_p0_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2ed08b05d10870d2)) u_p0_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g1_o5), .O6(u_p0_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h2ed08b05d10870d2)) u_p0_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g1_o5), .o6(u_p0_g1_o6));
`endif
  wire u_p0_g2_o5, u_p0_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h249e0ab09b41e54f)) u_p0_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g2_o5), .O6(u_p0_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h249e0ab09b41e54f)) u_p0_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g2_o5), .o6(u_p0_g2_o6));
`endif
  wire u_p0_g3_o5, u_p0_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hfa44a46105b04196)) u_p0_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g3_o5), .O6(u_p0_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hfa44a46105b04196)) u_p0_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g3_o5), .o6(u_p0_g3_o6));
`endif
  wire u_p0_g4_o5, u_p0_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h581fc48ca5802a73)) u_p0_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g4_o5), .O6(u_p0_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h581fc48ca5802a73)) u_p0_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g4_o5), .o6(u_p0_g4_o6));
`endif
  wire u_p0_g5_o5, u_p0_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb1c010040c0e2969)) u_p0_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g5_o5), .O6(u_p0_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hb1c010040c0e2969)) u_p0_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g5_o5), .o6(u_p0_g5_o6));
`endif
  wire u_p0_g6_o5, u_p0_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h30094004ce94aaf2)) u_p0_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g6_o5), .O6(u_p0_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h30094004ce94aaf2)) u_p0_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g6_o5), .o6(u_p0_g6_o6));
`endif
  wire u_p0_g7_o5, u_p0_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc2c2d86908112304)) u_p0_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g7_o5), .O6(u_p0_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'hc2c2d86908112304)) u_p0_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g7_o5), .o6(u_p0_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'he9621a430695c104)) u_p1_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g0_o5), .O6(u_p1_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'he9621a430695c104)) u_p1_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g0_o5), .o6(u_p1_g0_o6));
`endif
  wire u_p1_g1_o5, u_p1_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h810d50d036d28b0f)) u_p1_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g1_o5), .O6(u_p1_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h810d50d036d28b0f)) u_p1_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g1_o5), .o6(u_p1_g1_o6));
`endif
  wire u_p1_g2_o5, u_p1_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9263a1476c9c1ab0)) u_p1_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g2_o5), .O6(u_p1_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h9263a1476c9c1ab0)) u_p1_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g2_o5), .o6(u_p1_g2_o6));
`endif
  wire u_p1_g3_o5, u_p1_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h15716394a8869c28)) u_p1_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g3_o5), .O6(u_p1_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h15716394a8869c28)) u_p1_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g3_o5), .o6(u_p1_g3_o6));
`endif
  wire u_p1_g4_o5, u_p1_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h068712324068ad0d)) u_p1_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g4_o5), .O6(u_p1_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h068712324068ad0d)) u_p1_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g4_o5), .o6(u_p1_g4_o6));
`endif
  wire u_p1_g5_o5, u_p1_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0cb343f363441008)) u_p1_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g5_o5), .O6(u_p1_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0cb343f363441008)) u_p1_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g5_o5), .o6(u_p1_g5_o6));
`endif
  wire u_p1_g6_o5, u_p1_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h441478b930cb0506)) u_p1_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g6_o5), .O6(u_p1_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h441478b930cb0506)) u_p1_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g6_o5), .o6(u_p1_g6_o6));
`endif
  wire u_p1_g7_o5, u_p1_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h30112a01cd4c846e)) u_p1_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g7_o5), .O6(u_p1_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h30112a01cd4c846e)) u_p1_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g7_o5), .o6(u_p1_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'hf0403c1000364100)) u_p2_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g0_o5), .O6(u_p2_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hf0403c1000364100)) u_p2_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g0_o5), .o6(u_p2_g0_o6));
`endif
  wire u_p2_g1_o5, u_p2_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h040d60906ae08c4c)) u_p2_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g1_o5), .O6(u_p2_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h040d60906ae08c4c)) u_p2_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g1_o5), .o6(u_p2_g1_o6));
`endif
  wire u_p2_g2_o5, u_p2_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc22ea1ce0d101e00)) u_p2_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g2_o5), .O6(u_p2_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'hc22ea1ce0d101e00)) u_p2_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g2_o5), .o6(u_p2_g2_o6));
`endif
  wire u_p2_g3_o5, u_p2_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h185123c0a2a28c0d)) u_p2_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g3_o5), .O6(u_p2_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h185123c0a2a28c0d)) u_p2_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g3_o5), .o6(u_p2_g3_o6));
`endif
  wire u_p2_g4_o5, u_p2_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a828052f1256d05)) u_p2_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g4_o5), .O6(u_p2_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a828052f1256d05)) u_p2_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g4_o5), .o6(u_p2_g4_o6));
`endif
  wire u_p2_g5_o5, u_p2_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1995a672e62a1084)) u_p2_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g5_o5), .O6(u_p2_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h1995a672e62a1084)) u_p2_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g5_o5), .o6(u_p2_g5_o6));
`endif
  wire u_p2_g6_o5, u_p2_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h85fa38e91201c400)) u_p2_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g6_o5), .O6(u_p2_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h85fa38e91201c400)) u_p2_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g6_o5), .o6(u_p2_g6_o6));
`endif
  wire u_p2_g7_o5, u_p2_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h50100a898f4e7456)) u_p2_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g7_o5), .O6(u_p2_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h50100a898f4e7456)) u_p2_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g7_o5), .o6(u_p2_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h160ce480a8b20966)) u_p3_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g0_o5), .O6(u_p3_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h160ce480a8b20966)) u_p3_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g0_o5), .o6(u_p3_g0_o6));
`endif
  wire u_p3_g1_o5, u_p3_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h22d00f0d59298050)) u_p3_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g1_o5), .O6(u_p3_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h22d00f0d59298050)) u_p3_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g1_o5), .o6(u_p3_g1_o6));
`endif
  wire u_p3_g2_o5, u_p3_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h443e001093418d47)) u_p3_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g2_o5), .O6(u_p3_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h443e001093418d47)) u_p3_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g2_o5), .o6(u_p3_g2_o6));
`endif
  wire u_p3_g3_o5, u_p3_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb840a46407b64112)) u_p3_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g3_o5), .O6(u_p3_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hb840a46407b64112)) u_p3_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g3_o5), .o6(u_p3_g3_o6));
`endif
  wire u_p3_g4_o5, u_p3_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5049fd0da6800072)) u_p3_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g4_o5), .O6(u_p3_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h5049fd0da6800072)) u_p3_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g4_o5), .o6(u_p3_g4_o6));
`endif
  wire u_p3_g5_o5, u_p3_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he703508018d08637)) u_p3_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g5_o5), .O6(u_p3_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'he703508018d08637)) u_p3_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g5_o5), .o6(u_p3_g5_o6));
`endif
  wire u_p3_g6_o5, u_p3_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h210244069ef529c9)) u_p3_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g6_o5), .O6(u_p3_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h210244069ef529c9)) u_p3_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g6_o5), .o6(u_p3_g6_o6));
`endif
  wire u_p3_g7_o5, u_p3_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8864655671928a29)) u_p3_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g7_o5), .O6(u_p3_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h8864655671928a29)) u_p3_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g7_o5), .o6(u_p3_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h988a06122200a008)) u_p4_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g0_o5), .O6(u_p4_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h988a06122200a008)) u_p4_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g0_o5), .o6(u_p4_g0_o6));
`endif
  wire u_p4_g1_o5, u_p4_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4821421002d2050a)) u_p4_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g1_o5), .O6(u_p4_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h4821421002d2050a)) u_p4_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g1_o5), .o6(u_p4_g1_o6));
`endif
  wire u_p4_g2_o5, u_p4_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a01ec4725ae10a8)) u_p4_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g2_o5), .O6(u_p4_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a01ec4725ae10a8)) u_p4_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g2_o5), .o6(u_p4_g2_o6));
`endif
  wire u_p4_g3_o5, u_p4_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h05a20106a000c8c0)) u_p4_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g3_o5), .O6(u_p4_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h05a20106a000c8c0)) u_p4_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g3_o5), .o6(u_p4_g3_o6));
`endif
  wire u_p4_g4_o5, u_p4_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h248010f0d140ed0d)) u_p4_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g4_o5), .O6(u_p4_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h248010f0d140ed0d)) u_p4_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g4_o5), .o6(u_p4_g4_o6));
`endif
  wire u_p4_g5_o5, u_p4_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00908361f6690884)) u_p4_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g5_o5), .O6(u_p4_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h00908361f6690884)) u_p4_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g5_o5), .o6(u_p4_g5_o6));
`endif
  wire u_p4_g6_o5, u_p4_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h069b390b80208440)) u_p4_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g6_o5), .O6(u_p4_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h069b390b80208440)) u_p4_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g6_o5), .o6(u_p4_g6_o6));
`endif
  wire u_p4_g7_o5, u_p4_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h31c100888626e752)) u_p4_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g7_o5), .O6(u_p4_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h31c100888626e752)) u_p4_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g7_o5), .o6(u_p4_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'ha31623660408c409)) u_p5_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g0_o5), .O6(u_p5_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha31623660408c409)) u_p5_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g0_o5), .o6(u_p5_g0_o6));
`endif
  wire u_p5_g1_o5, u_p5_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h102dca608a90158e)) u_p5_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g1_o5), .O6(u_p5_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h102dca608a90158e)) u_p5_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g1_o5), .o6(u_p5_g1_o6));
`endif
  wire u_p5_g2_o5, u_p5_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h72c5a97105224488)) u_p5_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g2_o5), .O6(u_p5_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h72c5a97105224488)) u_p5_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g2_o5), .o6(u_p5_g2_o6));
`endif
  wire u_p5_g3_o5, u_p5_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h429710289808ccc1)) u_p5_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g3_o5), .O6(u_p5_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h429710289808ccc1)) u_p5_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g3_o5), .o6(u_p5_g3_o6));
`endif
  wire u_p5_g4_o5, u_p5_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h22b681a649484e49)) u_p5_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g4_o5), .O6(u_p5_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h22b681a649484e49)) u_p5_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g4_o5), .o6(u_p5_g4_o6));
`endif
  wire u_p5_g5_o5, u_p5_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h010100007a5c38ec)) u_p5_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g5_o5), .O6(u_p5_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h010100007a5c38ec)) u_p5_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g5_o5), .o6(u_p5_g5_o6));
`endif
  wire u_p5_g6_o5, u_p5_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7681480501000010)) u_p5_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g6_o5), .O6(u_p5_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h7681480501000010)) u_p5_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g6_o5), .o6(u_p5_g6_o6));
`endif
  wire u_p5_g7_o5, u_p5_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00939118f6604cc6)) u_p5_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g7_o5), .O6(u_p5_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h00939118f6604cc6)) u_p5_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g7_o5), .o6(u_p5_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'had421a7012b00489)) u_p6_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g0_o5), .O6(u_p6_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'had421a7012b00489)) u_p6_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g0_o5), .o6(u_p6_g0_o6));
`endif
  wire u_p6_g1_o5, u_p6_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0515ea5842c21504)) u_p6_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g1_o5), .O6(u_p6_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0515ea5842c21504)) u_p6_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g1_o5), .o6(u_p6_g1_o6));
`endif
  wire u_p6_g2_o5, u_p6_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8241a36620965c80)) u_p6_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g2_o5), .O6(u_p6_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h8241a36620965c80)) u_p6_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g2_o5), .o6(u_p6_g2_o6));
`endif
  wire u_p6_g3_o5, u_p6_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h55324309a8049426)) u_p6_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g3_o5), .O6(u_p6_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h55324309a8049426)) u_p6_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g3_o5), .o6(u_p6_g3_o6));
`endif
  wire u_p6_g4_o5, u_p6_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4849108123100332)) u_p6_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g4_o5), .O6(u_p6_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h4849108123100332)) u_p6_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g4_o5), .o6(u_p6_g4_o6));
`endif
  wire u_p6_g5_o5, u_p6_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5140606a04210215)) u_p6_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g5_o5), .O6(u_p6_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h5140606a04210215)) u_p6_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g5_o5), .o6(u_p6_g5_o6));
`endif
  wire u_p6_g6_o5, u_p6_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h048202304225b9c0)) u_p6_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g6_o5), .O6(u_p6_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h048202304225b9c0)) u_p6_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g6_o5), .o6(u_p6_g6_o6));
`endif
  wire u_p6_g7_o5, u_p6_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9546944400394300)) u_p6_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g7_o5), .O6(u_p6_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h9546944400394300)) u_p6_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g7_o5), .o6(u_p6_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0806080300b01170)) u_p7_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g0_o5), .O6(u_p7_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0806080300b01170)) u_p7_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g0_o5), .o6(u_p7_g0_o6));
`endif
  wire u_p7_g1_o5, u_p7_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc309000808e4f344)) u_p7_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g1_o5), .O6(u_p7_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hc309000808e4f344)) u_p7_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g1_o5), .o6(u_p7_g1_o6));
`endif
  wire u_p7_g2_o5, u_p7_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc020a12019810c86)) u_p7_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g2_o5), .O6(u_p7_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'hc020a12019810c86)) u_p7_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g2_o5), .o6(u_p7_g2_o6));
`endif
  wire u_p7_g3_o5, u_p7_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0180c080e2291c14)) u_p7_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g3_o5), .O6(u_p7_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0180c080e2291c14)) u_p7_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g3_o5), .o6(u_p7_g3_o6));
`endif
  wire u_p7_g4_o5, u_p7_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12b0a3ac8c030c11)) u_p7_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g4_o5), .O6(u_p7_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h12b0a3ac8c030c11)) u_p7_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g4_o5), .o6(u_p7_g4_o6));
`endif
  wire u_p7_g5_o5, u_p7_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02e21b05ec1dc08a)) u_p7_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g5_o5), .O6(u_p7_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h02e21b05ec1dc08a)) u_p7_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g5_o5), .o6(u_p7_g5_o6));
`endif
  wire u_p7_g6_o5, u_p7_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h779e0c808820d353)) u_p7_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g6_o5), .O6(u_p7_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h779e0c808820d353)) u_p7_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g6_o5), .o6(u_p7_g6_o6));
`endif
  wire u_p7_g7_o5, u_p7_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6a09a8a805225253)) u_p7_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g7_o5), .O6(u_p7_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h6a09a8a805225253)) u_p7_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g7_o5), .o6(u_p7_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h103a06000681f824)) u_p8_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g0_o5), .O6(u_p8_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h103a06000681f824)) u_p8_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g0_o5), .o6(u_p8_g0_o6));
`endif
  wire u_p8_g1_o5, u_p8_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4ac8a10a04154a51)) u_p8_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g1_o5), .O6(u_p8_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h4ac8a10a04154a51)) u_p8_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g1_o5), .o6(u_p8_g1_o6));
`endif
  wire u_p8_g2_o5, u_p8_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2c28560911122176)) u_p8_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g2_o5), .O6(u_p8_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h2c28560911122176)) u_p8_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g2_o5), .o6(u_p8_g2_o6));
`endif
  wire u_p8_g3_o5, u_p8_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8182c004583d0802)) u_p8_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g3_o5), .O6(u_p8_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h8182c004583d0802)) u_p8_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g3_o5), .o6(u_p8_g3_o6));
`endif
  wire u_p8_g4_o5, u_p8_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8d0a2901008092bc)) u_p8_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g4_o5), .O6(u_p8_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h8d0a2901008092bc)) u_p8_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g4_o5), .o6(u_p8_g4_o6));
`endif
  wire u_p8_g5_o5, u_p8_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h600540190002a342)) u_p8_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g5_o5), .O6(u_p8_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h600540190002a342)) u_p8_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g5_o5), .o6(u_p8_g5_o6));
`endif
  wire u_p8_g6_o5, u_p8_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1e21c24121d41014)) u_p8_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g6_o5), .O6(u_p8_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h1e21c24121d41014)) u_p8_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g6_o5), .o6(u_p8_g6_o6));
`endif
  wire u_p8_g7_o5, u_p8_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h44025246210409a8)) u_p8_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g7_o5), .O6(u_p8_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h44025246210409a8)) u_p8_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g7_o5), .o6(u_p8_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h70a9a83502420240)) u_p9_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g0_o5), .O6(u_p9_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h70a9a83502420240)) u_p9_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g0_o5), .o6(u_p9_g0_o6));
`endif
  wire u_p9_g1_o5, u_p9_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12f056d1e103800a)) u_p9_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g1_o5), .O6(u_p9_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h12f056d1e103800a)) u_p9_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g1_o5), .o6(u_p9_g1_o6));
`endif
  wire u_p9_g2_o5, u_p9_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h100f841244e01321)) u_p9_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g2_o5), .O6(u_p9_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h100f841244e01321)) u_p9_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g2_o5), .o6(u_p9_g2_o6));
`endif
  wire u_p9_g3_o5, u_p9_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h69293a4210908109)) u_p9_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g3_o5), .O6(u_p9_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h69293a4210908109)) u_p9_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g3_o5), .o6(u_p9_g3_o6));
`endif
  wire u_p9_g4_o5, u_p9_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha380a74d080a4890)) u_p9_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g4_o5), .O6(u_p9_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'ha380a74d080a4890)) u_p9_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g4_o5), .o6(u_p9_g4_o6));
`endif
  wire u_p9_g5_o5, u_p9_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h22200c054154a252)) u_p9_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g5_o5), .O6(u_p9_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h22200c054154a252)) u_p9_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g5_o5), .o6(u_p9_g5_o6));
`endif
  wire u_p9_g6_o5, u_p9_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12094a960d269469)) u_p9_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g6_o5), .O6(u_p9_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h12094a960d269469)) u_p9_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g6_o5), .o6(u_p9_g6_o6));
`endif
  wire u_p9_g7_o5, u_p9_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2883232696181889)) u_p9_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g7_o5), .O6(u_p9_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h2883232696181889)) u_p9_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g7_o5), .o6(u_p9_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h2315204610004221)) u_p10_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g0_o5), .O6(u_p10_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h2315204610004221)) u_p10_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g0_o5), .o6(u_p10_g0_o6));
`endif
  wire u_p10_g1_o5, u_p10_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h80930840560c8123)) u_p10_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g1_o5), .O6(u_p10_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h80930840560c8123)) u_p10_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g1_o5), .o6(u_p10_g1_o6));
`endif
  wire u_p10_g2_o5, u_p10_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h90c285a201104809)) u_p10_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g2_o5), .O6(u_p10_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h90c285a201104809)) u_p10_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g2_o5), .o6(u_p10_g2_o6));
`endif
  wire u_p10_g3_o5, u_p10_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h49dd10370422c4c0)) u_p10_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g3_o5), .O6(u_p10_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h49dd10370422c4c0)) u_p10_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g3_o5), .o6(u_p10_g3_o6));
`endif
  wire u_p10_g4_o5, u_p10_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2407200403784911)) u_p10_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g4_o5), .O6(u_p10_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h2407200403784911)) u_p10_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g4_o5), .o6(u_p10_g4_o6));
`endif
  wire u_p10_g5_o5, u_p10_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h002720401858d11b)) u_p10_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g5_o5), .O6(u_p10_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h002720401858d11b)) u_p10_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g5_o5), .o6(u_p10_g5_o6));
`endif
  wire u_p10_g6_o5, u_p10_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h828000126147886d)) u_p10_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g6_o5), .O6(u_p10_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h828000126147886d)) u_p10_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g6_o5), .o6(u_p10_g6_o6));
`endif
  wire u_p10_g7_o5, u_p10_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2243002c042c0241)) u_p10_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g7_o5), .O6(u_p10_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h2243002c042c0241)) u_p10_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g7_o5), .o6(u_p10_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h916012e02a06480f)) u_p11_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g0_o5), .O6(u_p11_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h916012e02a06480f)) u_p11_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g0_o5), .o6(u_p11_g0_o6));
`endif
  wire u_p11_g1_o5, u_p11_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0801652e937002c1)) u_p11_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g1_o5), .O6(u_p11_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0801652e937002c1)) u_p11_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g1_o5), .o6(u_p11_g1_o6));
`endif
  wire u_p11_g2_o5, u_p11_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02ec3c8834134136)) u_p11_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g2_o5), .O6(u_p11_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h02ec3c8834134136)) u_p11_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g2_o5), .o6(u_p11_g2_o6));
`endif
  wire u_p11_g3_o5, u_p11_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf2708214098c400b)) u_p11_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g3_o5), .O6(u_p11_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hf2708214098c400b)) u_p11_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g3_o5), .o6(u_p11_g3_o6));
`endif
  wire u_p11_g4_o5, u_p11_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h08b0804184040038)) u_p11_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g4_o5), .O6(u_p11_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h08b0804184040038)) u_p11_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g4_o5), .o6(u_p11_g4_o6));
`endif
  wire u_p11_g5_o5, u_p11_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h81026b1806291065)) u_p11_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g5_o5), .O6(u_p11_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h81026b1806291065)) u_p11_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g5_o5), .o6(u_p11_g5_o6));
`endif
  wire u_p11_g6_o5, u_p11_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h255744ec80882211)) u_p11_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g6_o5), .O6(u_p11_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h255744ec80882211)) u_p11_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g6_o5), .o6(u_p11_g6_o6));
`endif
  wire u_p11_g7_o5, u_p11_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h043458132143272c)) u_p11_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g7_o5), .O6(u_p11_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h043458132143272c)) u_p11_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g7_o5), .o6(u_p11_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0c442ae041b8c405)) u_p12_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g0_o5), .O6(u_p12_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c442ae041b8c405)) u_p12_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g0_o5), .o6(u_p12_g0_o6));
`endif
  wire u_p12_g1_o5, u_p12_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0035a5ee02404211)) u_p12_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g1_o5), .O6(u_p12_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0035a5ee02404211)) u_p12_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g1_o5), .o6(u_p12_g1_o6));
`endif
  wire u_p12_g2_o5, u_p12_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd44810c020364f11)) u_p12_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g2_o5), .O6(u_p12_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'hd44810c020364f11)) u_p12_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g2_o5), .o6(u_p12_g2_o6));
`endif
  wire u_p12_g3_o5, u_p12_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h80b40c11070be10e)) u_p12_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g3_o5), .O6(u_p12_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h80b40c11070be10e)) u_p12_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g3_o5), .o6(u_p12_g3_o6));
`endif
  wire u_p12_g4_o5, u_p12_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0250932c18822c50)) u_p12_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g4_o5), .O6(u_p12_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0250932c18822c50)) u_p12_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g4_o5), .o6(u_p12_g4_o6));
`endif
  wire u_p12_g5_o5, u_p12_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1e250041c09847bc)) u_p12_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g5_o5), .O6(u_p12_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h1e250041c09847bc)) u_p12_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g5_o5), .o6(u_p12_g5_o6));
`endif
  wire u_p12_g6_o5, u_p12_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3085290249224481)) u_p12_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g6_o5), .O6(u_p12_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h3085290249224481)) u_p12_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g6_o5), .o6(u_p12_g6_o6));
`endif
  wire u_p12_g7_o5, u_p12_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb0292c0004c49215)) u_p12_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g7_o5), .O6(u_p12_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'hb0292c0004c49215)) u_p12_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g7_o5), .o6(u_p12_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h88901d0c07056202)) u_p13_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g0_o5), .O6(u_p13_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h88901d0c07056202)) u_p13_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g0_o5), .o6(u_p13_g0_o6));
`endif
  wire u_p13_g1_o5, u_p13_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5029153a2b908a40)) u_p13_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g1_o5), .O6(u_p13_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h5029153a2b908a40)) u_p13_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g1_o5), .o6(u_p13_g1_o6));
`endif
  wire u_p13_g2_o5, u_p13_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h81e344895c100064)) u_p13_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g2_o5), .O6(u_p13_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h81e344895c100064)) u_p13_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g2_o5), .o6(u_p13_g2_o6));
`endif
  wire u_p13_g3_o5, u_p13_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0e008490f1081049)) u_p13_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g3_o5), .O6(u_p13_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0e008490f1081049)) u_p13_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g3_o5), .o6(u_p13_g3_o6));
`endif
  wire u_p13_g4_o5, u_p13_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2c998294d2406900)) u_p13_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g4_o5), .O6(u_p13_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h2c998294d2406900)) u_p13_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g4_o5), .o6(u_p13_g4_o6));
`endif
  wire u_p13_g5_o5, u_p13_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10a23f246144c00a)) u_p13_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g5_o5), .O6(u_p13_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h10a23f246144c00a)) u_p13_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g5_o5), .o6(u_p13_g5_o6));
`endif
  wire u_p13_g6_o5, u_p13_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h453a0c9e2a812260)) u_p13_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g6_o5), .O6(u_p13_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h453a0c9e2a812260)) u_p13_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g6_o5), .o6(u_p13_g6_o6));
`endif
  wire u_p13_g7_o5, u_p13_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h27058801c05a6008)) u_p13_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g7_o5), .O6(u_p13_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h27058801c05a6008)) u_p13_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g7_o5), .o6(u_p13_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h6980e04284550e9c)) u_p14_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g0_o5), .O6(u_p14_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h6980e04284550e9c)) u_p14_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g0_o5), .o6(u_p14_g0_o6));
`endif
  wire u_p14_g1_o5, u_p14_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00e82091c713012e)) u_p14_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g1_o5), .O6(u_p14_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h00e82091c713012e)) u_p14_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g1_o5), .o6(u_p14_g1_o6));
`endif
  wire u_p14_g2_o5, u_p14_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h68d400b68208e308)) u_p14_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g2_o5), .O6(u_p14_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h68d400b68208e308)) u_p14_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g2_o5), .o6(u_p14_g2_o6));
`endif
  wire u_p14_g3_o5, u_p14_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5380997bac5a6600)) u_p14_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g3_o5), .O6(u_p14_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h5380997bac5a6600)) u_p14_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g3_o5), .o6(u_p14_g3_o6));
`endif
  wire u_p14_g4_o5, u_p14_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h08b0b03ab5484c00)) u_p14_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g4_o5), .O6(u_p14_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h08b0b03ab5484c00)) u_p14_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g4_o5), .o6(u_p14_g4_o6));
`endif
  wire u_p14_g5_o5, u_p14_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h19002a14c2da0003)) u_p14_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g5_o5), .O6(u_p14_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h19002a14c2da0003)) u_p14_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g5_o5), .o6(u_p14_g5_o6));
`endif
  wire u_p14_g6_o5, u_p14_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h300015510d264a20)) u_p14_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g6_o5), .O6(u_p14_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h300015510d264a20)) u_p14_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g6_o5), .o6(u_p14_g6_o6));
`endif
  wire u_p14_g7_o5, u_p14_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0089081838406246)) u_p14_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g7_o5), .O6(u_p14_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0089081838406246)) u_p14_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g7_o5), .o6(u_p14_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'he8a00341124d68a8)) u_p15_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g0_o5), .O6(u_p15_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'he8a00341124d68a8)) u_p15_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g0_o5), .o6(u_p15_g0_o6));
`endif
  wire u_p15_g1_o5, u_p15_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h082ea3f2e6110005)) u_p15_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g1_o5), .O6(u_p15_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h082ea3f2e6110005)) u_p15_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g1_o5), .o6(u_p15_g1_o6));
`endif
  wire u_p15_g2_o5, u_p15_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h24c0108a8028a261)) u_p15_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g2_o5), .O6(u_p15_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h24c0108a8028a261)) u_p15_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g2_o5), .o6(u_p15_g2_o6));
`endif
  wire u_p15_g3_o5, u_p15_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'haac0143a402a41c0)) u_p15_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g3_o5), .O6(u_p15_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'haac0143a402a41c0)) u_p15_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g3_o5), .o6(u_p15_g3_o6));
`endif
  wire u_p15_g4_o5, u_p15_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h84f08a685a063504)) u_p15_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g4_o5), .O6(u_p15_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h84f08a685a063504)) u_p15_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g4_o5), .o6(u_p15_g4_o6));
`endif
  wire u_p15_g5_o5, u_p15_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0608140990b7ca74)) u_p15_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g5_o5), .O6(u_p15_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0608140990b7ca74)) u_p15_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g5_o5), .o6(u_p15_g5_o6));
`endif
  wire u_p15_g6_o5, u_p15_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hddda06b02004394b)) u_p15_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g6_o5), .O6(u_p15_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'hddda06b02004394b)) u_p15_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g6_o5), .o6(u_p15_g6_o6));
`endif
  wire u_p15_g7_o5, u_p15_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20882996c0505209)) u_p15_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g7_o5), .O6(u_p15_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h20882996c0505209)) u_p15_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g7_o5), .o6(u_p15_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h29602e0b4691d180)) u_p16_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g0_o5), .O6(u_p16_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h29602e0b4691d180)) u_p16_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g0_o5), .o6(u_p16_g0_o6));
`endif
  wire u_p16_g1_o5, u_p16_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd10d50d20cb0a72d)) u_p16_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g1_o5), .O6(u_p16_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hd10d50d20cb0a72d)) u_p16_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g1_o5), .o6(u_p16_g1_o6));
`endif
  wire u_p16_g2_o5, u_p16_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a01e74774be18a0)) u_p16_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g2_o5), .O6(u_p16_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a01e74774be18a0)) u_p16_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g2_o5), .o6(u_p16_g2_o6));
`endif
  wire u_p16_g3_o5, u_p16_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4d187116b2a48ca8)) u_p16_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g3_o5), .O6(u_p16_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h4d187116b2a48ca8)) u_p16_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g3_o5), .o6(u_p16_g3_o6));
`endif
  wire u_p16_g4_o5, u_p16_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf5b01e150a4aa160)) u_p16_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g4_o5), .O6(u_p16_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'hf5b01e150a4aa160)) u_p16_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g4_o5), .o6(u_p16_g4_o6));
`endif
  wire u_p16_g5_o5, u_p16_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h97a940916856ab22)) u_p16_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g5_o5), .O6(u_p16_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h97a940916856ab22)) u_p16_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g5_o5), .o6(u_p16_g5_o6));
`endif
  wire u_p16_g6_o5, u_p16_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2807c41d414818e0)) u_p16_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g6_o5), .O6(u_p16_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h2807c41d414818e0)) u_p16_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g6_o5), .o6(u_p16_g6_o6));
`endif
  wire u_p16_g7_o5, u_p16_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h29417452d0b88929)) u_p16_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g7_o5), .O6(u_p16_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h29417452d0b88929)) u_p16_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g7_o5), .o6(u_p16_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h89d2006f16052a80)) u_p17_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g0_o5), .O6(u_p17_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h89d2006f16052a80)) u_p17_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g0_o5), .o6(u_p17_g0_o6));
`endif
  wire u_p17_g1_o5, u_p17_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h192090d060570805)) u_p17_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g1_o5), .O6(u_p17_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h192090d060570805)) u_p17_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g1_o5), .o6(u_p17_g1_o6));
`endif
  wire u_p17_g2_o5, u_p17_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1a413c4f649c00b0)) u_p17_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g2_o5), .O6(u_p17_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h1a413c4f649c00b0)) u_p17_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g2_o5), .o6(u_p17_g2_o6));
`endif
  wire u_p17_g3_o5, u_p17_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01ba098cf800a661)) u_p17_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g3_o5), .O6(u_p17_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h01ba098cf800a661)) u_p17_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g3_o5), .o6(u_p17_g3_o6));
`endif
  wire u_p17_g4_o5, u_p17_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c8d005051503d8d)) u_p17_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g4_o5), .O6(u_p17_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c8d005051503d8d)) u_p17_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g4_o5), .o6(u_p17_g4_o6));
`endif
  wire u_p17_g5_o5, u_p17_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h089cae36f60240c9)) u_p17_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g5_o5), .O6(u_p17_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h089cae36f60240c9)) u_p17_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g5_o5), .o6(u_p17_g5_o6));
`endif
  wire u_p17_g6_o5, u_p17_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h41dc09a980016416)) u_p17_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g6_o5), .O6(u_p17_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h41dc09a980016416)) u_p17_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g6_o5), .o6(u_p17_g6_o6));
`endif
  wire u_p17_g7_o5, u_p17_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h54bb820d0a4464d2)) u_p17_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g7_o5), .O6(u_p17_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h54bb820d0a4464d2)) u_p17_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g7_o5), .o6(u_p17_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'he8720016160ce480)) u_p18_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g0_o5), .O6(u_p18_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'he8720016160ce480)) u_p18_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g0_o5), .o6(u_p18_g0_o6));
`endif
  wire u_p18_g1_o5, u_p18_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0929b05016540d2d)) u_p18_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g1_o5), .O6(u_p18_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0929b05016540d2d)) u_p18_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g1_o5), .o6(u_p18_g1_o6));
`endif
  wire u_p18_g2_o5, u_p18_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a41ed41459c00b0)) u_p18_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g2_o5), .O6(u_p18_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a41ed41459c00b0)) u_p18_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g2_o5), .o6(u_p18_g2_o6));
`endif
  wire u_p18_g3_o5, u_p18_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h07be4304f8009871)) u_p18_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g3_o5), .O6(u_p18_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h07be4304f8009871)) u_p18_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g3_o5), .o6(u_p18_g3_o6));
`endif
  wire u_p18_g4_o5, u_p18_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h540960d8a0520b22)) u_p18_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g4_o5), .O6(u_p18_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h540960d8a0520b22)) u_p18_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g4_o5), .o6(u_p18_g4_o6));
`endif
  wire u_p18_g5_o5, u_p18_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02d031a615238048)) u_p18_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g5_o5), .O6(u_p18_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h02d031a615238048)) u_p18_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g5_o5), .o6(u_p18_g5_o6));
`endif
  wire u_p18_g6_o5, u_p18_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1d0e0c09e281b3f6)) u_p18_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g6_o5), .O6(u_p18_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h1d0e0c09e281b3f6)) u_p18_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g6_o5), .o6(u_p18_g6_o6));
`endif
  wire u_p18_g7_o5, u_p18_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd508944908354322)) u_p18_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g7_o5), .O6(u_p18_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'hd508944908354322)) u_p18_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g7_o5), .o6(u_p18_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'ha9c01c360212e100)) u_p19_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g0_o5), .O6(u_p19_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha9c01c360212e100)) u_p19_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g0_o5), .o6(u_p19_g0_o6));
`endif
  wire u_p19_g1_o5, u_p19_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1121405002420505)) u_p19_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g1_o5), .O6(u_p19_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h1121405002420505)) u_p19_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g1_o5), .o6(u_p19_g1_o6));
`endif
  wire u_p19_g2_o5, u_p19_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8201e547459e18a0)) u_p19_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g2_o5), .O6(u_p19_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h8201e547459e18a0)) u_p19_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g2_o5), .o6(u_p19_g2_o6));
`endif
  wire u_p19_g3_o5, u_p19_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h051b0310c000c4e8)) u_p19_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g3_o5), .O6(u_p19_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h051b0310c000c4e8)) u_p19_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g3_o5), .o6(u_p19_g3_o6));
`endif
  wire u_p19_g4_o5, u_p19_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h079d10b880400c47)) u_p19_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g4_o5), .O6(u_p19_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h079d10b880400c47)) u_p19_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g4_o5), .o6(u_p19_g4_o6));
`endif
  wire u_p19_g5_o5, u_p19_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h168057b5696ba048)) u_p19_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g5_o5), .O6(u_p19_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h168057b5696ba048)) u_p19_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g5_o5), .o6(u_p19_g5_o6));
`endif
  wire u_p19_g6_o5, u_p19_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h487030aab7858f00)) u_p19_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g6_o5), .O6(u_p19_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h487030aab7858f00)) u_p19_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g6_o5), .o6(u_p19_g6_o6));
`endif
  wire u_p19_g7_o5, u_p19_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf500a800002e410f)) u_p19_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g7_o5), .O6(u_p19_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'hf500a800002e410f)) u_p19_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g7_o5), .o6(u_p19_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'ha9c21a621619a480)) u_p20_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g0_o5), .O6(u_p20_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha9c21a621619a480)) u_p20_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g0_o5), .o6(u_p20_g0_o6));
`endif
  wire u_p20_g1_o5, u_p20_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h912460f026d20107)) u_p20_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g1_o5), .O6(u_p20_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h912460f026d20107)) u_p20_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g1_o5), .o6(u_p20_g1_o6));
`endif
  wire u_p20_g2_o5, u_p20_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9241a967441c4208)) u_p20_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g2_o5), .O6(u_p20_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h9241a967441c4208)) u_p20_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g2_o5), .o6(u_p20_g2_o6));
`endif
  wire u_p20_g3_o5, u_p20_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h03b50310b800acc1)) u_p20_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g3_o5), .O6(u_p20_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h03b50310b800acc1)) u_p20_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g3_o5), .o6(u_p20_g3_o6));
`endif
  wire u_p20_g4_o5, u_p20_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc8682a0616154030)) u_p20_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g4_o5), .O6(u_p20_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'hc8682a0616154030)) u_p20_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g4_o5), .o6(u_p20_g4_o6));
`endif
  wire u_p20_g5_o5, u_p20_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h880830f011f10e07)) u_p20_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g5_o5), .O6(u_p20_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h880830f011f10e07)) u_p20_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g5_o5), .o6(u_p20_g5_o6));
`endif
  wire u_p20_g6_o5, u_p20_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0282a1524c3850a1)) u_p20_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g6_o5), .O6(u_p20_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0282a1524c3850a1)) u_p20_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g6_o5), .o6(u_p20_g6_o6));
`endif
  wire u_p20_g7_o5, u_p20_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0b8d01fe60329001)) u_p20_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g7_o5), .O6(u_p20_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0b8d01fe60329001)) u_p20_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g7_o5), .o6(u_p20_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h2244186a9119a415)) u_p21_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g0_o5), .O6(u_p21_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h2244186a9119a415)) u_p21_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g0_o5), .o6(u_p21_g0_o6));
`endif
  wire u_p21_g1_o5, u_p21_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10f404624e08c211)) u_p21_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g1_o5), .O6(u_p21_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h10f404624e08c211)) u_p21_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g1_o5), .o6(u_p21_g1_o6));
`endif
  wire u_p21_g2_o5, u_p21_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h97c230a80805ca05)) u_p21_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g2_o5), .O6(u_p21_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h97c230a80805ca05)) u_p21_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g2_o5), .o6(u_p21_g2_o6));
`endif
  wire u_p21_g3_o5, u_p21_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc09400902f2a1227)) u_p21_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g3_o5), .O6(u_p21_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hc09400902f2a1227)) u_p21_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g3_o5), .o6(u_p21_g3_o6));
`endif
  wire u_p21_g4_o5, u_p21_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he8c40a2216193191)) u_p21_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g4_o5), .O6(u_p21_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'he8c40a2216193191)) u_p21_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g4_o5), .o6(u_p21_g4_o6));
`endif
  wire u_p21_g5_o5, u_p21_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h480be04811d41ea7)) u_p21_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g5_o5), .O6(u_p21_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h480be04811d41ea7)) u_p21_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g5_o5), .o6(u_p21_g5_o6));
`endif
  wire u_p21_g6_o5, u_p21_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h82c0a7505d1e08a8)) u_p21_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g6_o5), .O6(u_p21_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h82c0a7505d1e08a8)) u_p21_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g6_o5), .o6(u_p21_g6_o6));
`endif
  wire u_p21_g7_o5, u_p21_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0993033650089841)) u_p21_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g7_o5), .O6(u_p21_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0993033650089841)) u_p21_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g7_o5), .o6(u_p21_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h803205404d4d3881)) u_p22_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g0_o5), .O6(u_p22_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h803205404d4d3881)) u_p22_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g0_o5), .o6(u_p22_g0_o6));
`endif
  wire u_p22_g1_o5, u_p22_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h68a8800a96476cb1)) u_p22_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g1_o5), .O6(u_p22_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h68a8800a96476cb1)) u_p22_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g1_o5), .o6(u_p22_g1_o6));
`endif
  wire u_p22_g2_o5, u_p22_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hea095f0501260032)) u_p22_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g2_o5), .O6(u_p22_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'hea095f0501260032)) u_p22_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g2_o5), .o6(u_p22_g2_o6));
`endif
  wire u_p22_g3_o5, u_p22_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h07821100784528c0)) u_p22_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g3_o5), .O6(u_p22_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h07821100784528c0)) u_p22_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g3_o5), .o6(u_p22_g3_o6));
`endif
  wire u_p22_g4_o5, u_p22_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h14bde49ca8421b63)) u_p22_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g4_o5), .O6(u_p22_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h14bde49ca8421b63)) u_p22_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g4_o5), .o6(u_p22_g4_o6));
`endif
  wire u_p22_g5_o5, u_p22_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h82c213a7692de450)) u_p22_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g5_o5), .O6(u_p22_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h82c213a7692de450)) u_p22_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g5_o5), .o6(u_p22_g5_o6));
`endif
  wire u_p22_g6_o5, u_p22_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1d1e400882e1b157)) u_p22_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g6_o5), .O6(u_p22_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h1d1e400882e1b157)) u_p22_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g6_o5), .o6(u_p22_g6_o6));
`endif
  wire u_p22_g7_o5, u_p22_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hfc04fc4101bb031c)) u_p22_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g7_o5), .O6(u_p22_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'hfc04fc4101bb031c)) u_p22_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g7_o5), .o6(u_p22_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h441df0b0a8620e4f)) u_p23_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g0_o5), .O6(u_p23_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h441df0b0a8620e4f)) u_p23_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g0_o5), .o6(u_p23_g0_o6));
`endif
  wire u_p23_g1_o5, u_p23_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h06f29627d80d6058)) u_p23_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g1_o5), .O6(u_p23_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h06f29627d80d6058)) u_p23_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g1_o5), .o6(u_p23_g1_o6));
`endif
  wire u_p23_g2_o5, u_p23_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1d9a0e10e224b145)) u_p23_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g2_o5), .O6(u_p23_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h1d9a0e10e224b145)) u_p23_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g2_o5), .o6(u_p23_g2_o6));
`endif
  wire u_p23_g3_o5, u_p23_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf860ac610095408a)) u_p23_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g3_o5), .O6(u_p23_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hf860ac610095408a)) u_p23_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g3_o5), .o6(u_p23_g3_o6));
`endif
  wire u_p23_g4_o5, u_p23_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h184b4901a280a078)) u_p23_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g4_o5), .O6(u_p23_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h184b4901a280a078)) u_p23_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g4_o5), .o6(u_p23_g4_o6));
`endif
  wire u_p23_g5_o5, u_p23_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6101411810a20a45)) u_p23_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g5_o5), .O6(u_p23_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h6101411810a20a45)) u_p23_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g5_o5), .o6(u_p23_g5_o6));
`endif
  wire u_p23_g6_o5, u_p23_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h80012461508c0a98)) u_p23_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g6_o5), .O6(u_p23_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h80012461508c0a98)) u_p23_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g6_o5), .o6(u_p23_g6_o6));
`endif
  wire u_p23_g7_o5, u_p23_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8734129250402c08)) u_p23_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g7_o5), .O6(u_p23_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h8734129250402c08)) u_p23_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g7_o5), .o6(u_p23_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h1c1541a8e1628256)) u_p24_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g0_o5), .O6(u_p24_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h1c1541a8e1628256)) u_p24_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g0_o5), .o6(u_p24_g0_o6));
`endif
  wire u_p24_g1_o5, u_p24_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6e720c240109b298)) u_p24_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g1_o5), .O6(u_p24_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h6e720c240109b298)) u_p24_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g1_o5), .o6(u_p24_g1_o6));
`endif
  wire u_p24_g2_o5, u_p24_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01100a00fa6531ad)) u_p24_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g2_o5), .O6(u_p24_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h01100a00fa6531ad)) u_p24_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g2_o5), .o6(u_p24_g2_o6));
`endif
  wire u_p24_g3_o5, u_p24_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb8260c4101d9900e)) u_p24_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g3_o5), .O6(u_p24_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hb8260c4101d9900e)) u_p24_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g3_o5), .o6(u_p24_g3_o6));
`endif
  wire u_p24_g4_o5, u_p24_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h32503808000604a7)) u_p24_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g4_o5), .O6(u_p24_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h32503808000604a7)) u_p24_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g4_o5), .o6(u_p24_g4_o6));
`endif
  wire u_p24_g5_o5, u_p24_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3814d86042a80311)) u_p24_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g5_o5), .O6(u_p24_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h3814d86042a80311)) u_p24_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g5_o5), .o6(u_p24_g5_o6));
`endif
  wire u_p24_g6_o5, u_p24_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h014219fc96116400)) u_p24_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g6_o5), .O6(u_p24_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h014219fc96116400)) u_p24_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g6_o5), .o6(u_p24_g6_o6));
`endif
  wire u_p24_g7_o5, u_p24_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd0602420080e1203)) u_p24_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g7_o5), .O6(u_p24_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'hd0602420080e1203)) u_p24_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g7_o5), .o6(u_p24_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h1489903068460bc7)) u_p25_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g0_o5), .O6(u_p25_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h1489903068460bc7)) u_p25_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g0_o5), .o6(u_p25_g0_o6));
`endif
  wire u_p25_g1_o5, u_p25_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0ff01706200f28d0)) u_p25_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g1_o5), .O6(u_p25_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0ff01706200f28d0)) u_p25_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g1_o5), .o6(u_p25_g1_o6));
`endif
  wire u_p25_g2_o5, u_p25_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c336c0862c49160)) u_p25_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g2_o5), .O6(u_p25_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c336c0862c49160)) u_p25_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g2_o5), .o6(u_p25_g2_o6));
`endif
  wire u_p25_g3_o5, u_p25_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h74226f41009490ae)) u_p25_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g3_o5), .O6(u_p25_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h74226f41009490ae)) u_p25_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g3_o5), .o6(u_p25_g3_o6));
`endif
  wire u_p25_g4_o5, u_p25_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9d192905220446aa)) u_p25_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g4_o5), .O6(u_p25_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h9d192905220446aa)) u_p25_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g4_o5), .o6(u_p25_g4_o6));
`endif
  wire u_p25_g5_o5, u_p25_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h59200c08840ae3e2)) u_p25_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g5_o5), .O6(u_p25_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h59200c08840ae3e2)) u_p25_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g5_o5), .o6(u_p25_g5_o6));
`endif
  wire u_p25_g6_o5, u_p25_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9c11408060e43920)) u_p25_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g6_o5), .O6(u_p25_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h9c11408060e43920)) u_p25_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g6_o5), .o6(u_p25_g6_o6));
`endif
  wire u_p25_g7_o5, u_p25_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h362c900281416d58)) u_p25_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g7_o5), .O6(u_p25_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h362c900281416d58)) u_p25_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g7_o5), .o6(u_p25_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'ha41019325268a48c)) u_p26_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g0_o5), .O6(u_p26_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha41019325268a48c)) u_p26_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g0_o5), .o6(u_p26_g0_o6));
`endif
  wire u_p26_g1_o5, u_p26_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00309cc0e70e631d)) u_p26_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g1_o5), .O6(u_p26_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h00309cc0e70e631d)) u_p26_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g1_o5), .o6(u_p26_g1_o6));
`endif
  wire u_p26_g2_o5, u_p26_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h98c184b244265308)) u_p26_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g2_o5), .O6(u_p26_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h98c184b244265308)) u_p26_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g2_o5), .o6(u_p26_g2_o6));
`endif
  wire u_p26_g3_o5, u_p26_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha38491b2145b4201)) u_p26_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g3_o5), .O6(u_p26_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'ha38491b2145b4201)) u_p26_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g3_o5), .o6(u_p26_g3_o6));
`endif
  wire u_p26_g4_o5, u_p26_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5b3c810080036418)) u_p26_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g4_o5), .O6(u_p26_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h5b3c810080036418)) u_p26_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g4_o5), .o6(u_p26_g4_o6));
`endif
  wire u_p26_g5_o5, u_p26_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10c4546c47222200)) u_p26_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g5_o5), .O6(u_p26_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h10c4546c47222200)) u_p26_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g5_o5), .o6(u_p26_g5_o6));
`endif
  wire u_p26_g6_o5, u_p26_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc3498e2720004010)) u_p26_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g6_o5), .O6(u_p26_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'hc3498e2720004010)) u_p26_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g6_o5), .o6(u_p26_g6_o6));
`endif
  wire u_p26_g7_o5, u_p26_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h33541122000284cc)) u_p26_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g7_o5), .O6(u_p26_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h33541122000284cc)) u_p26_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g7_o5), .o6(u_p26_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'he41c42480841b8a5)) u_p27_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g0_o5), .O6(u_p27_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'he41c42480841b8a5)) u_p27_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g0_o5), .o6(u_p27_g0_o6));
`endif
  wire u_p27_g1_o5, u_p27_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20c0892203097011)) u_p27_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g1_o5), .O6(u_p27_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h20c0892203097011)) u_p27_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g1_o5), .o6(u_p27_g1_o6));
`endif
  wire u_p27_g2_o5, u_p27_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2fc12e22d02641d8)) u_p27_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g2_o5), .O6(u_p27_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h2fc12e22d02641d8)) u_p27_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g2_o5), .o6(u_p27_g2_o6));
`endif
  wire u_p27_g3_o5, u_p27_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he1c0951c183d6ae0)) u_p27_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g3_o5), .O6(u_p27_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'he1c0951c183d6ae0)) u_p27_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g3_o5), .o6(u_p27_g3_o6));
`endif
  wire u_p27_g4_o5, u_p27_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha00280311469018c)) u_p27_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g4_o5), .O6(u_p27_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'ha00280311469018c)) u_p27_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g4_o5), .o6(u_p27_g4_o6));
`endif
  wire u_p27_g5_o5, u_p27_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7420002100435944)) u_p27_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g5_o5), .O6(u_p27_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h7420002100435944)) u_p27_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g5_o5), .o6(u_p27_g5_o6));
`endif
  wire u_p27_g6_o5, u_p27_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c506252412e84a4)) u_p27_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g6_o5), .O6(u_p27_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c506252412e84a4)) u_p27_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g6_o5), .o6(u_p27_g6_o6));
`endif
  wire u_p27_g7_o5, u_p27_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h440200083a6512a3)) u_p27_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g7_o5), .O6(u_p27_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h440200083a6512a3)) u_p27_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g7_o5), .o6(u_p27_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'ha404545819a22b80)) u_p28_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g0_o5), .O6(u_p28_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha404545819a22b80)) u_p28_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g0_o5), .o6(u_p28_g0_o6));
`endif
  wire u_p28_g1_o5, u_p28_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2090a2ca806d4111)) u_p28_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g1_o5), .O6(u_p28_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h2090a2ca806d4111)) u_p28_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g1_o5), .o6(u_p28_g1_o6));
`endif
  wire u_p28_g2_o5, u_p28_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a006c0041a60309)) u_p28_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g2_o5), .O6(u_p28_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a006c0041a60309)) u_p28_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g2_o5), .o6(u_p28_g2_o6));
`endif
  wire u_p28_g3_o5, u_p28_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h016847803e05a03a)) u_p28_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g3_o5), .O6(u_p28_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h016847803e05a03a)) u_p28_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g3_o5), .o6(u_p28_g3_o6));
`endif
  wire u_p28_g4_o5, u_p28_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc760004528940eb0)) u_p28_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g4_o5), .O6(u_p28_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'hc760004528940eb0)) u_p28_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g4_o5), .o6(u_p28_g4_o6));
`endif
  wire u_p28_g5_o5, u_p28_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb8a81840061024b0)) u_p28_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g5_o5), .O6(u_p28_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hb8a81840061024b0)) u_p28_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g5_o5), .o6(u_p28_g5_o6));
`endif
  wire u_p28_g6_o5, u_p28_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha70029a048e31458)) u_p28_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g6_o5), .O6(u_p28_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'ha70029a048e31458)) u_p28_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g6_o5), .o6(u_p28_g6_o6));
`endif
  wire u_p28_g7_o5, u_p28_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h22e810a751028958)) u_p28_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g7_o5), .O6(u_p28_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h22e810a751028958)) u_p28_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g7_o5), .o6(u_p28_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'hb41c01830b406a6c)) u_p29_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g0_o5), .O6(u_p29_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hb41c01830b406a6c)) u_p29_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g0_o5), .o6(u_p29_g0_o6));
`endif
  wire u_p29_g1_o5, u_p29_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5258d8a08500231b)) u_p29_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g1_o5), .O6(u_p29_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h5258d8a08500231b)) u_p29_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g1_o5), .o6(u_p29_g1_o6));
`endif
  wire u_p29_g2_o5, u_p29_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20198c334526738c)) u_p29_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g2_o5), .O6(u_p29_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h20198c334526738c)) u_p29_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g2_o5), .o6(u_p29_g2_o6));
`endif
  wire u_p29_g3_o5, u_p29_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h058c9212d0514801)) u_p29_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g3_o5), .O6(u_p29_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h058c9212d0514801)) u_p29_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g3_o5), .o6(u_p29_g3_o6));
`endif
  wire u_p29_g4_o5, u_p29_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6400240418349920)) u_p29_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g4_o5), .O6(u_p29_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h6400240418349920)) u_p29_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g4_o5), .o6(u_p29_g4_o6));
`endif
  wire u_p29_g5_o5, u_p29_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a222a242550c40a)) u_p29_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g5_o5), .O6(u_p29_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a222a242550c40a)) u_p29_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g5_o5), .o6(u_p29_g5_o6));
`endif
  wire u_p29_g6_o5, u_p29_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4402091020c5906d)) u_p29_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g6_o5), .O6(u_p29_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h4402091020c5906d)) u_p29_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g6_o5), .o6(u_p29_g6_o6));
`endif
  wire u_p29_g7_o5, u_p29_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6501889710d00100)) u_p29_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g7_o5), .O6(u_p29_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h6501889710d00100)) u_p29_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g7_o5), .o6(u_p29_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h5214410889433064)) u_p30_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g0_o5), .O6(u_p30_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h5214410889433064)) u_p30_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g0_o5), .o6(u_p30_g0_o6));
`endif
  wire u_p30_g1_o5, u_p30_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3244882585930452)) u_p30_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g1_o5), .O6(u_p30_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h3244882585930452)) u_p30_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g1_o5), .o6(u_p30_g1_o6));
`endif
  wire u_p30_g2_o5, u_p30_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h601808008d43742a)) u_p30_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g2_o5), .O6(u_p30_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h601808008d43742a)) u_p30_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g2_o5), .o6(u_p30_g2_o6));
`endif
  wire u_p30_g3_o5, u_p30_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8308c6e818710110)) u_p30_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g3_o5), .O6(u_p30_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h8308c6e818710110)) u_p30_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g3_o5), .o6(u_p30_g3_o6));
`endif
  wire u_p30_g4_o5, u_p30_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12200056281f7b00)) u_p30_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g4_o5), .O6(u_p30_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h12200056281f7b00)) u_p30_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g4_o5), .o6(u_p30_g4_o6));
`endif
  wire u_p30_g5_o5, u_p30_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1ae91804a514601a)) u_p30_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g5_o5), .O6(u_p30_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h1ae91804a514601a)) u_p30_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g5_o5), .o6(u_p30_g5_o6));
`endif
  wire u_p30_g6_o5, u_p30_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hca2a88a030d5210c)) u_p30_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g6_o5), .O6(u_p30_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'hca2a88a030d5210c)) u_p30_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g6_o5), .o6(u_p30_g6_o6));
`endif
  wire u_p30_g7_o5, u_p30_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h608989179d5456e8)) u_p30_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g7_o5), .O6(u_p30_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h608989179d5456e8)) u_p30_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g7_o5), .o6(u_p30_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0207681ad8f012a0)) u_p31_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g0_o5), .O6(u_p31_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0207681ad8f012a0)) u_p31_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g0_o5), .o6(u_p31_g0_o6));
`endif
  wire u_p31_g1_o5, u_p31_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1018008348252734)) u_p31_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g1_o5), .O6(u_p31_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h1018008348252734)) u_p31_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g1_o5), .o6(u_p31_g1_o6));
`endif
  wire u_p31_g2_o5, u_p31_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8911807702ae1c88)) u_p31_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g2_o5), .O6(u_p31_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h8911807702ae1c88)) u_p31_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g2_o5), .o6(u_p31_g2_o6));
`endif
  wire u_p31_g3_o5, u_p31_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h058031927a414e28)) u_p31_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g3_o5), .O6(u_p31_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h058031927a414e28)) u_p31_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g3_o5), .o6(u_p31_g3_o6));
`endif
  wire u_p31_g4_o5, u_p31_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4948c85184a1050a)) u_p31_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g4_o5), .O6(u_p31_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h4948c85184a1050a)) u_p31_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g4_o5), .o6(u_p31_g4_o6));
`endif
  wire u_p31_g5_o5, u_p31_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5324003124c3114c)) u_p31_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g5_o5), .O6(u_p31_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h5324003124c3114c)) u_p31_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g5_o5), .o6(u_p31_g5_o6));
`endif
  wire u_p31_g6_o5, u_p31_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6615294c808806b2)) u_p31_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g6_o5), .O6(u_p31_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h6615294c808806b2)) u_p31_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g6_o5), .o6(u_p31_g6_o6));
`endif
  wire u_p31_g7_o5, u_p31_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc41420290ae11d04)) u_p31_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g7_o5), .O6(u_p31_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'hc41420290ae11d04)) u_p31_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g7_o5), .o6(u_p31_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'hf8d0596b042ba294)) u_p32_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g0_o5), .O6(u_p32_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hf8d0596b042ba294)) u_p32_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g0_o5), .o6(u_p32_g0_o6));
`endif
  wire u_p32_g1_o5, u_p32_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h582bf04002540e35)) u_p32_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g1_o5), .O6(u_p32_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h582bf04002540e35)) u_p32_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g1_o5), .o6(u_p32_g1_o6));
`endif
  wire u_p32_g2_o5, u_p32_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4a081645b597a980)) u_p32_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g2_o5), .O6(u_p32_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h4a081645b597a980)) u_p32_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g2_o5), .o6(u_p32_g2_o6));
`endif
  wire u_p32_g3_o5, u_p32_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c3252b0f1452d08)) u_p32_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g3_o5), .O6(u_p32_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c3252b0f1452d08)) u_p32_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g3_o5), .o6(u_p32_g3_o6));
`endif
  wire u_p32_g4_o5, u_p32_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha949904756146788)) u_p32_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g4_o5), .O6(u_p32_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'ha949904756146788)) u_p32_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g4_o5), .o6(u_p32_g4_o6));
`endif
  wire u_p32_g5_o5, u_p32_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h46384291b180054c)) u_p32_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g5_o5), .O6(u_p32_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h46384291b180054c)) u_p32_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g5_o5), .o6(u_p32_g5_o6));
`endif
  wire u_p32_g6_o5, u_p32_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1926a557e0c948a8)) u_p32_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g6_o5), .O6(u_p32_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h1926a557e0c948a8)) u_p32_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g6_o5), .o6(u_p32_g6_o6));
`endif
  wire u_p32_g7_o5, u_p32_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12e90b26a416b491)) u_p32_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g7_o5), .O6(u_p32_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h12e90b26a416b491)) u_p32_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g7_o5), .o6(u_p32_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h6d08920010166dc5)) u_p33_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g0_o5), .O6(u_p33_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h6d08920010166dc5)) u_p33_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g0_o5), .o6(u_p33_g0_o6));
`endif
  wire u_p33_g1_o5, u_p33_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h128865d760018820)) u_p33_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g1_o5), .O6(u_p33_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h128865d760018820)) u_p33_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g1_o5), .o6(u_p33_g1_o6));
`endif
  wire u_p33_g2_o5, u_p33_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h54a285988a1c3265)) u_p33_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g2_o5), .O6(u_p33_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h54a285988a1c3265)) u_p33_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g2_o5), .o6(u_p33_g2_o6));
`endif
  wire u_p33_g3_o5, u_p33_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1f4160c6a03a1020)) u_p33_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g3_o5), .O6(u_p33_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h1f4160c6a03a1020)) u_p33_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g3_o5), .o6(u_p33_g3_o6));
`endif
  wire u_p33_g4_o5, u_p33_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h598198f22636030c)) u_p33_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g4_o5), .O6(u_p33_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h598198f22636030c)) u_p33_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g4_o5), .o6(u_p33_g4_o6));
`endif
  wire u_p33_g5_o5, u_p33_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c3426b2f1028048)) u_p33_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g5_o5), .O6(u_p33_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c3426b2f1028048)) u_p33_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g5_o5), .o6(u_p33_g5_o6));
`endif
  wire u_p33_g6_o5, u_p33_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h406c081c230347e3)) u_p33_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g6_o5), .O6(u_p33_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h406c081c230347e3)) u_p33_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g6_o5), .o6(u_p33_g6_o6));
`endif
  wire u_p33_g7_o5, u_p33_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h73010ba18c54d014)) u_p33_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g7_o5), .O6(u_p33_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h73010ba18c54d014)) u_p33_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g7_o5), .o6(u_p33_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h022d694ccc509222)) u_p34_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g0_o5), .O6(u_p34_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h022d694ccc509222)) u_p34_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g0_o5), .o6(u_p34_g0_o6));
`endif
  wire u_p34_g1_o5, u_p34_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0240882808aa7583)) u_p34_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g1_o5), .O6(u_p34_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0240882808aa7583)) u_p34_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g1_o5), .o6(u_p34_g1_o6));
`endif
  wire u_p34_g2_o5, u_p34_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h191e0a004460b13e)) u_p34_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g2_o5), .O6(u_p34_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h191e0a004460b13e)) u_p34_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g2_o5), .o6(u_p34_g2_o6));
`endif
  wire u_p34_g3_o5, u_p34_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9004294341f342b4)) u_p34_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g3_o5), .O6(u_p34_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h9004294341f342b4)) u_p34_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g3_o5), .o6(u_p34_g3_o6));
`endif
  wire u_p34_g4_o5, u_p34_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1605a68ce8c21802)) u_p34_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g4_o5), .O6(u_p34_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h1605a68ce8c21802)) u_p34_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g4_o5), .o6(u_p34_g4_o6));
`endif
  wire u_p34_g5_o5, u_p34_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf0c2884c0c2d2492)) u_p34_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g5_o5), .O6(u_p34_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hf0c2884c0c2d2492)) u_p34_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g5_o5), .o6(u_p34_g5_o6));
`endif
  wire u_p34_g6_o5, u_p34_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h678048a00044a155)) u_p34_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g6_o5), .O6(u_p34_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h678048a00044a155)) u_p34_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g6_o5), .o6(u_p34_g6_o6));
`endif
  wire u_p34_g7_o5, u_p34_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hcc401d4601814020)) u_p34_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g7_o5), .O6(u_p34_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'hcc401d4601814020)) u_p34_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g7_o5), .o6(u_p34_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h12b548d8ad40a703)) u_p35_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g0_o5), .O6(u_p35_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h12b548d8ad40a703)) u_p35_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g0_o5), .o6(u_p35_g0_o6));
`endif
  wire u_p35_g1_o5, u_p35_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h14d011a649254011)) u_p35_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g1_o5), .O6(u_p35_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h14d011a649254011)) u_p35_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g1_o5), .o6(u_p35_g1_o6));
`endif
  wire u_p35_g2_o5, u_p35_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h014842015625a9de)) u_p35_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g2_o5), .O6(u_p35_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h014842015625a9de)) u_p35_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g2_o5), .o6(u_p35_g2_o6));
`endif
  wire u_p35_g3_o5, u_p35_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8400fcc000ca0224)) u_p35_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g3_o5), .O6(u_p35_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h8400fcc000ca0224)) u_p35_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g3_o5), .o6(u_p35_g3_o6));
`endif
  wire u_p35_g4_o5, u_p35_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha060010c528dc490)) u_p35_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g4_o5), .O6(u_p35_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'ha060010c528dc490)) u_p35_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g4_o5), .o6(u_p35_g4_o6));
`endif
  wire u_p35_g5_o5, u_p35_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha969806c02902f91)) u_p35_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g5_o5), .O6(u_p35_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'ha969806c02902f91)) u_p35_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g5_o5), .o6(u_p35_g5_o6));
`endif
  wire u_p35_g6_o5, u_p35_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h834236615024489c)) u_p35_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g6_o5), .O6(u_p35_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h834236615024489c)) u_p35_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g6_o5), .o6(u_p35_g6_o6));
`endif
  wire u_p35_g7_o5, u_p35_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h808c040050032161)) u_p35_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g7_o5), .O6(u_p35_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h808c040050032161)) u_p35_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g7_o5), .o6(u_p35_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'hd888894301156604)) u_p36_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g0_o5), .O6(u_p36_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hd888894301156604)) u_p36_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g0_o5), .o6(u_p36_g0_o6));
`endif
  wire u_p36_g1_o5, u_p36_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1504089102f29660)) u_p36_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g1_o5), .O6(u_p36_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h1504089102f29660)) u_p36_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g1_o5), .o6(u_p36_g1_o6));
`endif
  wire u_p36_g2_o5, u_p36_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a61200631861a90)) u_p36_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g2_o5), .O6(u_p36_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a61200631861a90)) u_p36_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g2_o5), .o6(u_p36_g2_o6));
`endif
  wire u_p36_g3_o5, u_p36_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h011013c2e42cc810)) u_p36_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g3_o5), .O6(u_p36_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h011013c2e42cc810)) u_p36_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g3_o5), .o6(u_p36_g3_o6));
`endif
  wire u_p36_g4_o5, u_p36_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h81c219031415a680)) u_p36_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g4_o5), .O6(u_p36_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h81c219031415a680)) u_p36_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g4_o5), .o6(u_p36_g4_o6));
`endif
  wire u_p36_g5_o5, u_p36_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0d2100ca00800b20)) u_p36_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g5_o5), .O6(u_p36_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0d2100ca00800b20)) u_p36_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g5_o5), .o6(u_p36_g5_o6));
`endif
  wire u_p36_g6_o5, u_p36_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8440034770024888)) u_p36_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g6_o5), .O6(u_p36_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8440034770024888)) u_p36_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g6_o5), .o6(u_p36_g6_o6));
`endif
  wire u_p36_g7_o5, u_p36_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01800010b0400869)) u_p36_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g7_o5), .O6(u_p36_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h01800010b0400869)) u_p36_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g7_o5), .o6(u_p36_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h884a3b0343818074)) u_p37_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g0_o5), .O6(u_p37_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h884a3b0343818074)) u_p37_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g0_o5), .o6(u_p37_g0_o6));
`endif
  wire u_p37_g1_o5, u_p37_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h700d08880ec21125)) u_p37_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g1_o5), .O6(u_p37_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h700d08880ec21125)) u_p37_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g1_o5), .o6(u_p37_g1_o6));
`endif
  wire u_p37_g2_o5, u_p37_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hca04944315820024)) u_p37_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g2_o5), .O6(u_p37_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'hca04944315820024)) u_p37_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g2_o5), .o6(u_p37_g2_o6));
`endif
  wire u_p37_g3_o5, u_p37_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01300314e0092c48)) u_p37_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g3_o5), .O6(u_p37_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h01300314e0092c48)) u_p37_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g3_o5), .o6(u_p37_g3_o6));
`endif
  wire u_p37_g4_o5, u_p37_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h202800231005c4c0)) u_p37_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g4_o5), .O6(u_p37_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h202800231005c4c0)) u_p37_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g4_o5), .o6(u_p37_g4_o6));
`endif
  wire u_p37_g5_o5, u_p37_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8c29100f62862400)) u_p37_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g5_o5), .O6(u_p37_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h8c29100f62862400)) u_p37_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g5_o5), .o6(u_p37_g5_o6));
`endif
  wire u_p37_g6_o5, u_p37_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h234020c144220600)) u_p37_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g6_o5), .O6(u_p37_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h234020c144220600)) u_p37_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g6_o5), .o6(u_p37_g6_o6));
`endif
  wire u_p37_g7_o5, u_p37_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h019c8320186050c4)) u_p37_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g7_o5), .O6(u_p37_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h019c8320186050c4)) u_p37_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g7_o5), .o6(u_p37_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h89428f23543c0084)) u_p38_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g0_o5), .O6(u_p38_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h89428f23543c0084)) u_p38_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g0_o5), .o6(u_p38_g0_o6));
`endif
  wire u_p38_g1_o5, u_p38_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h740da01083c21fe5)) u_p38_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g1_o5), .O6(u_p38_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h740da01083c21fe5)) u_p38_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g1_o5), .o6(u_p38_g1_o6));
`endif
  wire u_p38_g2_o5, u_p38_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc201b345200a08b2)) u_p38_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g2_o5), .O6(u_p38_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'hc201b345200a08b2)) u_p38_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g2_o5), .o6(u_p38_g2_o6));
`endif
  wire u_p38_g3_o5, u_p38_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00bb038e7a00bc61)) u_p38_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g3_o5), .O6(u_p38_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h00bb038e7a00bc61)) u_p38_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g3_o5), .o6(u_p38_g3_o6));
`endif
  wire u_p38_g4_o5, u_p38_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5495809ca8420903)) u_p38_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g4_o5), .O6(u_p38_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h5495809ca8420903)) u_p38_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g4_o5), .o6(u_p38_g4_o6));
`endif
  wire u_p38_g5_o5, u_p38_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12d01f07c9214078)) u_p38_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g5_o5), .O6(u_p38_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h12d01f07c9214078)) u_p38_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g5_o5), .o6(u_p38_g5_o6));
`endif
  wire u_p38_g6_o5, u_p38_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h742a488882c0a355)) u_p38_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g6_o5), .O6(u_p38_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h742a488882c0a355)) u_p38_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g6_o5), .o6(u_p38_g6_o6));
`endif
  wire u_p38_g7_o5, u_p38_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hfe20ac6801d90392)) u_p38_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g7_o5), .O6(u_p38_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'hfe20ac6801d90392)) u_p38_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g7_o5), .o6(u_p38_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h48a10254b2180583)) u_p39_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g0_o5), .O6(u_p39_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h48a10254b2180583)) u_p39_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g0_o5), .o6(u_p39_g0_o6));
`endif
  wire u_p39_g1_o5, u_p39_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h080827507055c820)) u_p39_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g1_o5), .O6(u_p39_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h080827507055c820)) u_p39_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g1_o5), .o6(u_p39_g1_o6));
`endif
  wire u_p39_g2_o5, u_p39_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h200284048f591163)) u_p39_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g2_o5), .O6(u_p39_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h200284048f591163)) u_p39_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g2_o5), .o6(u_p39_g2_o6));
`endif
  wire u_p39_g3_o5, u_p39_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6245540810b80940)) u_p39_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g3_o5), .O6(u_p39_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h6245540810b80940)) u_p39_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g3_o5), .o6(u_p39_g3_o6));
`endif
  wire u_p39_g4_o5, u_p39_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h245113a0090eec03)) u_p39_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g4_o5), .O6(u_p39_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h245113a0090eec03)) u_p39_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g4_o5), .o6(u_p39_g4_o6));
`endif
  wire u_p39_g5_o5, u_p39_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hbe74930700894070)) u_p39_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g5_o5), .O6(u_p39_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hbe74930700894070)) u_p39_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g5_o5), .o6(u_p39_g5_o6));
`endif
  wire u_p39_g6_o5, u_p39_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1cce04800101e144)) u_p39_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g6_o5), .O6(u_p39_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h1cce04800101e144)) u_p39_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g6_o5), .o6(u_p39_g6_o6));
`endif
  wire u_p39_g7_o5, u_p39_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hbba0c4e8045b3307)) u_p39_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g7_o5), .O6(u_p39_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'hbba0c4e8045b3307)) u_p39_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g7_o5), .o6(u_p39_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h008032aca5048d02)) u_p40_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g0_o5), .O6(u_p40_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h008032aca5048d02)) u_p40_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g0_o5), .o6(u_p40_g0_o6));
`endif
  wire u_p40_g1_o5, u_p40_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h09761b052489c4aa)) u_p40_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g1_o5), .O6(u_p40_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h09761b052489c4aa)) u_p40_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g1_o5), .o6(u_p40_g1_o6));
`endif
  wire u_p40_g2_o5, u_p40_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h14022f084a614043)) u_p40_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g2_o5), .O6(u_p40_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h14022f084a614043)) u_p40_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g2_o5), .o6(u_p40_g2_o6));
`endif
  wire u_p40_g3_o5, u_p40_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h606f940906004396)) u_p40_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g3_o5), .O6(u_p40_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h606f940906004396)) u_p40_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g3_o5), .o6(u_p40_g3_o6));
`endif
  wire u_p40_g4_o5, u_p40_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha2a01384180ec068)) u_p40_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g4_o5), .O6(u_p40_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'ha2a01384180ec068)) u_p40_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g4_o5), .o6(u_p40_g4_o6));
`endif
  wire u_p40_g5_o5, u_p40_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'had3f920a00806cf1)) u_p40_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g5_o5), .O6(u_p40_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'had3f920a00806cf1)) u_p40_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g5_o5), .o6(u_p40_g5_o6));
`endif
  wire u_p40_g6_o5, u_p40_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h604316808820c84b)) u_p40_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g6_o5), .O6(u_p40_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h604316808820c84b)) u_p40_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g6_o5), .o6(u_p40_g6_o6));
`endif
  wire u_p40_g7_o5, u_p40_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h82a4c404284b1bc2)) u_p40_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g7_o5), .O6(u_p40_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h82a4c404284b1bc2)) u_p40_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g7_o5), .o6(u_p40_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'hc538110310c08668)) u_p41_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g0_o5), .O6(u_p41_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hc538110310c08668)) u_p41_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g0_o5), .o6(u_p41_g0_o6));
`endif
  wire u_p41_g1_o5, u_p41_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h13fc0048480247a4)) u_p41_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g1_o5), .O6(u_p41_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h13fc0048480247a4)) u_p41_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g1_o5), .o6(u_p41_g1_o6));
`endif
  wire u_p41_g2_o5, u_p41_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h081511509062e68c)) u_p41_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g2_o5), .O6(u_p41_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h081511509062e68c)) u_p41_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g2_o5), .o6(u_p41_g2_o6));
`endif
  wire u_p41_g3_o5, u_p41_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9e00435060c5b4a5)) u_p41_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g3_o5), .O6(u_p41_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h9e00435060c5b4a5)) u_p41_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g3_o5), .o6(u_p41_g3_o6));
`endif
  wire u_p41_g4_o5, u_p41_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0281c420c51c0808)) u_p41_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g4_o5), .O6(u_p41_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0281c420c51c0808)) u_p41_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g4_o5), .o6(u_p41_g4_o6));
`endif
  wire u_p41_g5_o5, u_p41_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3d18a803c2624424)) u_p41_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g5_o5), .O6(u_p41_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h3d18a803c2624424)) u_p41_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g5_o5), .o6(u_p41_g5_o6));
`endif
  wire u_p41_g6_o5, u_p41_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4a02f8dc21280503)) u_p41_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g6_o5), .O6(u_p41_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h4a02f8dc21280503)) u_p41_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g6_o5), .o6(u_p41_g6_o6));
`endif
  wire u_p41_g7_o5, u_p41_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h103a43110b04840e)) u_p41_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g7_o5), .O6(u_p41_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h103a43110b04840e)) u_p41_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g7_o5), .o6(u_p41_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h50e4c84905112294)) u_p42_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g0_o5), .O6(u_p42_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h50e4c84905112294)) u_p42_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g0_o5), .o6(u_p42_g0_o6));
`endif
  wire u_p42_g1_o5, u_p42_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h284845c246050a31)) u_p42_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g1_o5), .O6(u_p42_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h284845c246050a31)) u_p42_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g1_o5), .o6(u_p42_g1_o6));
`endif
  wire u_p42_g2_o5, u_p42_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h006866c135111938)) u_p42_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g2_o5), .O6(u_p42_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h006866c135111938)) u_p42_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g2_o5), .o6(u_p42_g2_o6));
`endif
  wire u_p42_g3_o5, u_p42_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h303810108bc32009)) u_p42_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g3_o5), .O6(u_p42_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h303810108bc32009)) u_p42_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g3_o5), .o6(u_p42_g3_o6));
`endif
  wire u_p42_g4_o5, u_p42_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h09000230244aa00e)) u_p42_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g4_o5), .O6(u_p42_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h09000230244aa00e)) u_p42_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g4_o5), .o6(u_p42_g4_o6));
`endif
  wire u_p42_g5_o5, u_p42_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h528028318d189386)) u_p42_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g5_o5), .O6(u_p42_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h528028318d189386)) u_p42_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g5_o5), .o6(u_p42_g5_o6));
`endif
  wire u_p42_g6_o5, u_p42_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8fb04908204fa6a4)) u_p42_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g6_o5), .O6(u_p42_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8fb04908204fa6a4)) u_p42_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g6_o5), .o6(u_p42_g6_o6));
`endif
  wire u_p42_g7_o5, u_p42_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h976345242884b012)) u_p42_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g7_o5), .O6(u_p42_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h976345242884b012)) u_p42_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g7_o5), .o6(u_p42_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h851194b010a20043)) u_p43_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g0_o5), .O6(u_p43_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h851194b010a20043)) u_p43_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g0_o5), .o6(u_p43_g0_o6));
`endif
  wire u_p43_g1_o5, u_p43_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4889042da0027152)) u_p43_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g1_o5), .O6(u_p43_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h4889042da0027152)) u_p43_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g1_o5), .o6(u_p43_g1_o6));
`endif
  wire u_p43_g2_o5, u_p43_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc46041f011060c07)) u_p43_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g2_o5), .O6(u_p43_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'hc46041f011060c07)) u_p43_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g2_o5), .o6(u_p43_g2_o6));
`endif
  wire u_p43_g3_o5, u_p43_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8cd2e0ac11241810)) u_p43_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g3_o5), .O6(u_p43_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h8cd2e0ac11241810)) u_p43_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g3_o5), .o6(u_p43_g3_o6));
`endif
  wire u_p43_g4_o5, u_p43_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h401848581226a720)) u_p43_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g4_o5), .O6(u_p43_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h401848581226a720)) u_p43_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g4_o5), .o6(u_p43_g4_o6));
`endif
  wire u_p43_g5_o5, u_p43_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h206c152b8c038ac4)) u_p43_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g5_o5), .O6(u_p43_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h206c152b8c038ac4)) u_p43_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g5_o5), .o6(u_p43_g5_o6));
`endif
  wire u_p43_g6_o5, u_p43_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h98010701473450fe)) u_p43_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g6_o5), .O6(u_p43_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h98010701473450fe)) u_p43_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g6_o5), .o6(u_p43_g6_o6));
`endif
  wire u_p43_g7_o5, u_p43_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc4c245e4180cba1b)) u_p43_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g7_o5), .O6(u_p43_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'hc4c245e4180cba1b)) u_p43_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g7_o5), .o6(u_p43_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h3515058048a09a19)) u_p44_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g0_o5), .O6(u_p44_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h3515058048a09a19)) u_p44_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g0_o5), .o6(u_p44_g0_o6));
`endif
  wire u_p44_g1_o5, u_p44_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20c290200c2907d8)) u_p44_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g1_o5), .O6(u_p44_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h20c290200c2907d8)) u_p44_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g1_o5), .o6(u_p44_g1_o6));
`endif
  wire u_p44_g2_o5, u_p44_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h48e95c032004a130)) u_p44_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g2_o5), .O6(u_p44_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h48e95c032004a130)) u_p44_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g2_o5), .o6(u_p44_g2_o6));
`endif
  wire u_p44_g3_o5, u_p44_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb168c9500a9510ae)) u_p44_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g3_o5), .O6(u_p44_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hb168c9500a9510ae)) u_p44_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g3_o5), .o6(u_p44_g3_o6));
`endif
  wire u_p44_g4_o5, u_p44_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h594a0242a6013008)) u_p44_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g4_o5), .O6(u_p44_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h594a0242a6013008)) u_p44_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g4_o5), .o6(u_p44_g4_o6));
`endif
  wire u_p44_g5_o5, u_p44_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h40244ab0a51a900e)) u_p44_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g5_o5), .O6(u_p44_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h40244ab0a51a900e)) u_p44_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g5_o5), .o6(u_p44_g5_o6));
`endif
  wire u_p44_g6_o5, u_p44_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h203088380c002440)) u_p44_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g6_o5), .O6(u_p44_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h203088380c002440)) u_p44_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g6_o5), .o6(u_p44_g6_o6));
`endif
  wire u_p44_g7_o5, u_p44_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1f04a10cc0300412)) u_p44_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g7_o5), .O6(u_p44_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h1f04a10cc0300412)) u_p44_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g7_o5), .o6(u_p44_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0780c810a8291040)) u_p45_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g0_o5), .O6(u_p45_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0780c810a8291040)) u_p45_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g0_o5), .o6(u_p45_g0_o6));
`endif
  wire u_p45_g1_o5, u_p45_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4dc0824380366510)) u_p45_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g1_o5), .O6(u_p45_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h4dc0824380366510)) u_p45_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g1_o5), .o6(u_p45_g1_o6));
`endif
  wire u_p45_g2_o5, u_p45_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he062a2c00a850406)) u_p45_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g2_o5), .O6(u_p45_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'he062a2c00a850406)) u_p45_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g2_o5), .o6(u_p45_g2_o6));
`endif
  wire u_p45_g3_o5, u_p45_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he044649801a19046)) u_p45_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g3_o5), .O6(u_p45_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'he044649801a19046)) u_p45_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g3_o5), .o6(u_p45_g3_o6));
`endif
  wire u_p45_g4_o5, u_p45_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h000e000a12c09f20)) u_p45_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g4_o5), .O6(u_p45_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h000e000a12c09f20)) u_p45_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g4_o5), .o6(u_p45_g4_o6));
`endif
  wire u_p45_g5_o5, u_p45_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0118904240064c99)) u_p45_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g5_o5), .O6(u_p45_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0118904240064c99)) u_p45_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g5_o5), .o6(u_p45_g5_o6));
`endif
  wire u_p45_g6_o5, u_p45_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h084ea24122b0189a)) u_p45_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g6_o5), .O6(u_p45_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h084ea24122b0189a)) u_p45_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g6_o5), .o6(u_p45_g6_o6));
`endif
  wire u_p45_g7_o5, u_p45_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h408843c01e02003c)) u_p45_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g7_o5), .O6(u_p45_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h408843c01e02003c)) u_p45_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g7_o5), .o6(u_p45_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0222080261d4d1ed)) u_p46_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g0_o5), .O6(u_p46_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0222080261d4d1ed)) u_p46_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g0_o5), .o6(u_p46_g0_o6));
`endif
  wire u_p46_g1_o5, u_p46_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0e8983e871741014)) u_p46_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g1_o5), .O6(u_p46_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0e8983e871741014)) u_p46_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g1_o5), .o6(u_p46_g1_o6));
`endif
  wire u_p46_g2_o5, u_p46_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h21e2a0bb88014f44)) u_p46_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g2_o5), .O6(u_p46_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h21e2a0bb88014f44)) u_p46_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g2_o5), .o6(u_p46_g2_o6));
`endif
  wire u_p46_g3_o5, u_p46_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1a0c0d5c85b3c000)) u_p46_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g3_o5), .O6(u_p46_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h1a0c0d5c85b3c000)) u_p46_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g3_o5), .o6(u_p46_g3_o6));
`endif
  wire u_p46_g4_o5, u_p46_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h130080000428182d)) u_p46_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g4_o5), .O6(u_p46_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h130080000428182d)) u_p46_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g4_o5), .o6(u_p46_g4_o6));
`endif
  wire u_p46_g5_o5, u_p46_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h488062d01110900e)) u_p46_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g5_o5), .O6(u_p46_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h488062d01110900e)) u_p46_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g5_o5), .o6(u_p46_g5_o6));
`endif
  wire u_p46_g6_o5, u_p46_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h40201a2d94488040)) u_p46_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g6_o5), .O6(u_p46_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h40201a2d94488040)) u_p46_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g6_o5), .o6(u_p46_g6_o6));
`endif
  wire u_p46_g7_o5, u_p46_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00417309080c04b0)) u_p46_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g7_o5), .O6(u_p46_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h00417309080c04b0)) u_p46_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g7_o5), .o6(u_p46_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'ha86089cb16967010)) u_p47_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g0_o5), .O6(u_p47_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha86089cb16967010)) u_p47_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g0_o5), .o6(u_p47_g0_o6));
`endif
  wire u_p47_g1_o5, u_p47_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h73228218040d00e6)) u_p47_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g1_o5), .O6(u_p47_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h73228218040d00e6)) u_p47_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g1_o5), .o6(u_p47_g1_o6));
`endif
  wire u_p47_g2_o5, u_p47_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h200594b24052030c)) u_p47_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g2_o5), .O6(u_p47_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h200594b24052030c)) u_p47_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g2_o5), .o6(u_p47_g2_o6));
`endif
  wire u_p47_g3_o5, u_p47_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h120808046c57b090)) u_p47_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g3_o5), .O6(u_p47_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h120808046c57b090)) u_p47_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g3_o5), .o6(u_p47_g3_o6));
`endif
  wire u_p47_g4_o5, u_p47_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h26a2110041098610)) u_p47_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g4_o5), .O6(u_p47_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h26a2110041098610)) u_p47_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g4_o5), .o6(u_p47_g4_o6));
`endif
  wire u_p47_g5_o5, u_p47_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha839904602406690)) u_p47_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g5_o5), .O6(u_p47_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'ha839904602406690)) u_p47_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g5_o5), .o6(u_p47_g5_o6));
`endif
  wire u_p47_g6_o5, u_p47_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0cd822214020481c)) u_p47_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g6_o5), .O6(u_p47_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0cd822214020481c)) u_p47_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g6_o5), .o6(u_p47_g6_o6));
`endif
  wire u_p47_g7_o5, u_p47_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h009010023843a1c1)) u_p47_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g7_o5), .O6(u_p47_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h009010023843a1c1)) u_p47_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g7_o5), .o6(u_p47_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h153ec530a8410843)) u_p48_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g0_o5), .O6(u_p48_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h153ec530a8410843)) u_p48_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g0_o5), .o6(u_p48_g0_o6));
`endif
  wire u_p48_g1_o5, u_p48_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h60900028920432d5)) u_p48_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g1_o5), .O6(u_p48_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h60900028920432d5)) u_p48_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g1_o5), .o6(u_p48_g1_o6));
`endif
  wire u_p48_g2_o5, u_p48_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha11e4aa040008506)) u_p48_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g2_o5), .O6(u_p48_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'ha11e4aa040008506)) u_p48_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g2_o5), .o6(u_p48_g2_o6));
`endif
  wire u_p48_g3_o5, u_p48_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha2809d004953020f)) u_p48_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g3_o5), .O6(u_p48_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'ha2809d004953020f)) u_p48_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g3_o5), .o6(u_p48_g3_o6));
`endif
  wire u_p48_g4_o5, u_p48_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha0624f0c5889b0b0)) u_p48_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g4_o5), .O6(u_p48_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'ha0624f0c5889b0b0)) u_p48_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g4_o5), .o6(u_p48_g4_o6));
`endif
  wire u_p48_g5_o5, u_p48_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hfd4bc048023435b5)) u_p48_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g5_o5), .O6(u_p48_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hfd4bc048023435b5)) u_p48_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g5_o5), .o6(u_p48_g5_o6));
`endif
  wire u_p48_g6_o5, u_p48_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a4377e3543c0818)) u_p48_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g6_o5), .O6(u_p48_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a4377e3543c0818)) u_p48_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g6_o5), .o6(u_p48_g6_o6));
`endif
  wire u_p48_g7_o5, u_p48_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h04866114d2290a69)) u_p48_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g7_o5), .O6(u_p48_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h04866114d2290a69)) u_p48_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g7_o5), .o6(u_p48_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h28401cc3571fe324)) u_p49_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g0_o5), .O6(u_p49_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h28401cc3571fe324)) u_p49_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g0_o5), .o6(u_p49_g0_o6));
`endif
  wire u_p49_g1_o5, u_p49_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h501f211005e00c08)) u_p49_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g1_o5), .O6(u_p49_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h501f211005e00c08)) u_p49_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g1_o5), .o6(u_p49_g1_o6));
`endif
  wire u_p49_g2_o5, u_p49_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4300bc4ebc9b0091)) u_p49_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g2_o5), .O6(u_p49_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h4300bc4ebc9b0091)) u_p49_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g2_o5), .o6(u_p49_g2_o6));
`endif
  wire u_p49_g3_o5, u_p49_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h047b0386b2846c50)) u_p49_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g3_o5), .O6(u_p49_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h047b0386b2846c50)) u_p49_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g3_o5), .o6(u_p49_g3_o6));
`endif
  wire u_p49_g4_o5, u_p49_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha962146f569de280)) u_p49_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g4_o5), .O6(u_p49_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'ha962146f569de280)) u_p49_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g4_o5), .o6(u_p49_g4_o6));
`endif
  wire u_p49_g5_o5, u_p49_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4809c0ca34a01805)) u_p49_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g5_o5), .O6(u_p49_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h4809c0ca34a01805)) u_p49_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g5_o5), .o6(u_p49_g5_o6));
`endif
  wire u_p49_g6_o5, u_p49_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a42b74774a80888)) u_p49_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g6_o5), .O6(u_p49_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a42b74774a80888)) u_p49_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g6_o5), .o6(u_p49_g6_o6));
`endif
  wire u_p49_g7_o5, u_p49_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01b92504fe0090e1)) u_p49_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g7_o5), .O6(u_p49_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h01b92504fe0090e1)) u_p49_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g7_o5), .o6(u_p49_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'hd514413428421e0b)) u_p50_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g0_o5), .O6(u_p50_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hd514413428421e0b)) u_p50_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g0_o5), .o6(u_p50_g0_o6));
`endif
  wire u_p50_g1_o5, u_p50_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h15a015a5400fca50)) u_p50_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g1_o5), .O6(u_p50_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h15a015a5400fca50)) u_p50_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g1_o5), .o6(u_p50_g1_o6));
`endif
  wire u_p50_g2_o5, u_p50_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3c114022c324b94c)) u_p50_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g2_o5), .O6(u_p50_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h3c114022c324b94c)) u_p50_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g2_o5), .o6(u_p50_g2_o6));
`endif
  wire u_p50_g3_o5, u_p50_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0e847c400179031c)) u_p50_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g3_o5), .O6(u_p50_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0e847c400179031c)) u_p50_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g3_o5), .o6(u_p50_g3_o6));
`endif
  wire u_p50_g4_o5, u_p50_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h579cf280a062047b)) u_p50_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g4_o5), .O6(u_p50_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h579cf280a062047b)) u_p50_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g4_o5), .o6(u_p50_g4_o6));
`endif
  wire u_p50_g5_o5, u_p50_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h027019154009a0c0)) u_p50_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g5_o5), .O6(u_p50_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h027019154009a0c0)) u_p50_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g5_o5), .o6(u_p50_g5_o6));
`endif
  wire u_p50_g6_o5, u_p50_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h448c48088a40a747)) u_p50_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g6_o5), .O6(u_p50_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h448c48088a40a747)) u_p50_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g6_o5), .o6(u_p50_g6_o6));
`endif
  wire u_p50_g7_o5, u_p50_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hfa02982101dd2196)) u_p50_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g7_o5), .O6(u_p50_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'hfa02982101dd2196)) u_p50_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g7_o5), .o6(u_p50_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h411490b4a0424243)) u_p51_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g0_o5), .O6(u_p51_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h411490b4a0424243)) u_p51_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g0_o5), .o6(u_p51_g0_o6));
`endif
  wire u_p51_g1_o5, u_p51_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0fa01525a00fe8d8)) u_p51_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g1_o5), .O6(u_p51_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0fa01525a00fe8d8)) u_p51_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g1_o5), .o6(u_p51_g1_o6));
`endif
  wire u_p51_g2_o5, u_p51_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h14030000c3449d0c)) u_p51_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g2_o5), .O6(u_p51_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h14030000c3449d0c)) u_p51_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g2_o5), .o6(u_p51_g2_o6));
`endif
  wire u_p51_g3_o5, u_p51_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9e840c6800594212)) u_p51_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g3_o5), .O6(u_p51_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h9e840c6800594212)) u_p51_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g3_o5), .o6(u_p51_g3_o6));
`endif
  wire u_p51_g4_o5, u_p51_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5284c2ac80423803)) u_p51_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g4_o5), .O6(u_p51_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h5284c2ac80423803)) u_p51_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g4_o5), .o6(u_p51_g4_o6));
`endif
  wire u_p51_g5_o5, u_p51_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h30c08b2d481c4482)) u_p51_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g5_o5), .O6(u_p51_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h30c08b2d481c4482)) u_p51_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g5_o5), .o6(u_p51_g5_o6));
`endif
  wire u_p51_g6_o5, u_p51_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h259a4a8002458106)) u_p51_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g6_o5), .O6(u_p51_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h259a4a8002458106)) u_p51_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g6_o5), .o6(u_p51_g6_o6));
`endif
  wire u_p51_g7_o5, u_p51_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha200de2801ae2102)) u_p51_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g7_o5), .O6(u_p51_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'ha200de2801ae2102)) u_p51_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g7_o5), .o6(u_p51_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'ha80012a24121494c)) u_p52_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g0_o5), .O6(u_p52_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha80012a24121494c)) u_p52_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g0_o5), .o6(u_p52_g0_o6));
`endif
  wire u_p52_g1_o5, u_p52_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h702980888f461050)) u_p52_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g1_o5), .O6(u_p52_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h702980888f461050)) u_p52_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g1_o5), .o6(u_p52_g1_o6));
`endif
  wire u_p52_g2_o5, u_p52_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hea0cb8f010824002)) u_p52_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g2_o5), .O6(u_p52_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'hea0cb8f010824002)) u_p52_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g2_o5), .o6(u_p52_g2_o6));
`endif
  wire u_p52_g3_o5, u_p52_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h203202b4d8083c49)) u_p52_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g3_o5), .O6(u_p52_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h203202b4d8083c49)) u_p52_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g3_o5), .o6(u_p52_g3_o6));
`endif
  wire u_p52_g4_o5, u_p52_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hbc4249034081b09c)) u_p52_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g4_o5), .O6(u_p52_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'hbc4249034081b09c)) u_p52_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g4_o5), .o6(u_p52_g4_o6));
`endif
  wire u_p52_g5_o5, u_p52_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h24214c4002d23116)) u_p52_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g5_o5), .O6(u_p52_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h24214c4002d23116)) u_p52_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g5_o5), .o6(u_p52_g5_o6));
`endif
  wire u_p52_g6_o5, u_p52_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2b101377048a4400)) u_p52_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g6_o5), .O6(u_p52_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h2b101377048a4400)) u_p52_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g6_o5), .o6(u_p52_g6_o6));
`endif
  wire u_p52_g7_o5, u_p52_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02900328d0288813)) u_p52_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g7_o5), .O6(u_p52_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h02900328d0288813)) u_p52_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g7_o5), .o6(u_p52_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h00c6500dab10a120)) u_p53_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g0_o5), .O6(u_p53_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h00c6500dab10a120)) u_p53_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g0_o5), .o6(u_p53_g0_o6));
`endif
  wire u_p53_g1_o5, u_p53_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h61487c0608810241)) u_p53_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g1_o5), .O6(u_p53_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h61487c0608810241)) u_p53_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g1_o5), .o6(u_p53_g1_o6));
`endif
  wire u_p53_g2_o5, u_p53_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01c606509631012c)) u_p53_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g2_o5), .O6(u_p53_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h01c606509631012c)) u_p53_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g2_o5), .o6(u_p53_g2_o6));
`endif
  wire u_p53_g3_o5, u_p53_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2422a2500b98002a)) u_p53_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g3_o5), .O6(u_p53_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h2422a2500b98002a)) u_p53_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g3_o5), .o6(u_p53_g3_o6));
`endif
  wire u_p53_g4_o5, u_p53_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4b00a685b4861142)) u_p53_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g4_o5), .O6(u_p53_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h4b00a685b4861142)) u_p53_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g4_o5), .o6(u_p53_g4_o6));
`endif
  wire u_p53_g5_o5, u_p53_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8380484804359686)) u_p53_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g5_o5), .O6(u_p53_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h8380484804359686)) u_p53_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g5_o5), .o6(u_p53_g5_o6));
`endif
  wire u_p53_g6_o5, u_p53_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h81204810005f0221)) u_p53_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g6_o5), .O6(u_p53_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h81204810005f0221)) u_p53_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g6_o5), .o6(u_p53_g6_o6));
`endif
  wire u_p53_g7_o5, u_p53_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he45f03750080c008)) u_p53_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g7_o5), .O6(u_p53_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'he45f03750080c008)) u_p53_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g7_o5), .o6(u_p53_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h8100f02a70980040)) u_p54_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g0_o5), .O6(u_p54_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h8100f02a70980040)) u_p54_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g0_o5), .o6(u_p54_g0_o6));
`endif
  wire u_p54_g1_o5, u_p54_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0021063089ca41c6)) u_p54_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g1_o5), .O6(u_p54_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0021063089ca41c6)) u_p54_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g1_o5), .o6(u_p54_g1_o6));
`endif
  wire u_p54_g2_o5, u_p54_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h39949d0142430004)) u_p54_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g2_o5), .O6(u_p54_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h39949d0142430004)) u_p54_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g2_o5), .o6(u_p54_g2_o6));
`endif
  wire u_p54_g3_o5, u_p54_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd2218a2c001631c0)) u_p54_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g3_o5), .O6(u_p54_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hd2218a2c001631c0)) u_p54_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g3_o5), .o6(u_p54_g3_o6));
`endif
  wire u_p54_g4_o5, u_p54_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha8420903560ca488)) u_p54_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g4_o5), .O6(u_p54_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'ha8420903560ca488)) u_p54_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g4_o5), .o6(u_p54_g4_o6));
`endif
  wire u_p54_g5_o5, u_p54_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h440900c002c44d2d)) u_p54_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g5_o5), .O6(u_p54_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h440900c002c44d2d)) u_p54_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g5_o5), .o6(u_p54_g5_o6));
`endif
  wire u_p54_g6_o5, u_p54_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a00804645000880)) u_p54_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g6_o5), .O6(u_p54_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a00804645000880)) u_p54_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g6_o5), .o6(u_p54_g6_o6));
`endif
  wire u_p54_g7_o5, u_p54_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h03194390c4409460)) u_p54_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g7_o5), .O6(u_p54_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h03194390c4409460)) u_p54_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g7_o5), .o6(u_p54_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h55b8204ca8421b23)) u_p55_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g0_o5), .O6(u_p55_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h55b8204ca8421b23)) u_p55_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g0_o5), .o6(u_p55_g0_o6));
`endif
  wire u_p55_g1_o5, u_p55_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02c213156c0de442)) u_p55_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g1_o5), .O6(u_p55_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h02c213156c0de442)) u_p55_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g1_o5), .o6(u_p55_g1_o6));
`endif
  wire u_p55_g2_o5, u_p55_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01920c00c240b1e5)) u_p55_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g2_o5), .O6(u_p55_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h01920c00c240b1e5)) u_p55_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g2_o5), .o6(u_p55_g2_o6));
`endif
  wire u_p55_g3_o5, u_p55_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hfa601c6801930290)) u_p55_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g3_o5), .O6(u_p55_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hfa601c6801930290)) u_p55_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g3_o5), .o6(u_p55_g3_o6));
`endif
  wire u_p55_g4_o5, u_p55_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he9424e4004a93084)) u_p55_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g4_o5), .O6(u_p55_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'he9424e4004a93084)) u_p55_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g4_o5), .o6(u_p55_g4_o6));
`endif
  wire u_p55_g5_o5, u_p55_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6009205016709106)) u_p55_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g5_o5), .O6(u_p55_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h6009205016709106)) u_p55_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g5_o5), .o6(u_p55_g5_o6));
`endif
  wire u_p55_g6_o5, u_p55_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0281cde6055e2000)) u_p55_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g6_o5), .O6(u_p55_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0281cde6055e2000)) u_p55_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g6_o5), .o6(u_p55_g6_o6));
`endif
  wire u_p55_g7_o5, u_p55_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h005303057000c8c0)) u_p55_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g7_o5), .O6(u_p55_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h005303057000c8c0)) u_p55_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g7_o5), .o6(u_p55_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'hb04109c101384002)) u_p56_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g0_o5), .O6(u_p56_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hb04109c101384002)) u_p56_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g0_o5), .o6(u_p56_g0_o6));
`endif
  wire u_p56_g1_o5, u_p56_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd017181807204401)) u_p56_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g1_o5), .O6(u_p56_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hd017181807204401)) u_p56_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g1_o5), .o6(u_p56_g1_o6));
`endif
  wire u_p56_g2_o5, u_p56_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h240c0424823080d1)) u_p56_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g2_o5), .O6(u_p56_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h240c0424823080d1)) u_p56_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g2_o5), .o6(u_p56_g2_o6));
`endif
  wire u_p56_g3_o5, u_p56_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h14f25a228a0c250d)) u_p56_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g3_o5), .O6(u_p56_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h14f25a228a0c250d)) u_p56_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g3_o5), .o6(u_p56_g3_o6));
`endif
  wire u_p56_g4_o5, u_p56_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h505ac002a0811a00)) u_p56_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g4_o5), .O6(u_p56_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h505ac002a0811a00)) u_p56_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g4_o5), .o6(u_p56_g4_o6));
`endif
  wire u_p56_g5_o5, u_p56_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01204e41b493a102)) u_p56_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g5_o5), .O6(u_p56_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h01204e41b493a102)) u_p56_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g5_o5), .o6(u_p56_g5_o6));
`endif
  wire u_p56_g6_o5, u_p56_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2034c9a90cc00044)) u_p56_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g6_o5), .O6(u_p56_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h2034c9a90cc00044)) u_p56_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g6_o5), .o6(u_p56_g6_o6));
`endif
  wire u_p56_g7_o5, u_p56_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c04a10110291c96)) u_p56_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g7_o5), .O6(u_p56_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c04a10110291c96)) u_p56_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g7_o5), .o6(u_p56_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h01206700349110c8)) u_p57_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g0_o5), .O6(u_p57_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h01206700349110c8)) u_p57_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g0_o5), .o6(u_p57_g0_o6));
`endif
  wire u_p57_g1_o5, u_p57_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00696a41d2141036)) u_p57_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g1_o5), .O6(u_p57_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h00696a41d2141036)) u_p57_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g1_o5), .o6(u_p57_g1_o6));
`endif
  wire u_p57_g2_o5, u_p57_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h54e6438888091453)) u_p57_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g2_o5), .O6(u_p57_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h54e6438888091453)) u_p57_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g2_o5), .o6(u_p57_g2_o6));
`endif
  wire u_p57_g3_o5, u_p57_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'haa85042215321940)) u_p57_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g3_o5), .O6(u_p57_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'haa85042215321940)) u_p57_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g3_o5), .o6(u_p57_g3_o6));
`endif
  wire u_p57_g4_o5, u_p57_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h04810afdb87c5100)) u_p57_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g4_o5), .O6(u_p57_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h04810afdb87c5100)) u_p57_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g4_o5), .o6(u_p57_g4_o6));
`endif
  wire u_p57_g5_o5, u_p57_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1ba8338264444820)) u_p57_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g5_o5), .O6(u_p57_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h1ba8338264444820)) u_p57_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g5_o5), .o6(u_p57_g5_o6));
`endif
  wire u_p57_g6_o5, u_p57_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hdc00208421b80023)) u_p57_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g6_o5), .O6(u_p57_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'hdc00208421b80023)) u_p57_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g6_o5), .o6(u_p57_g6_o6));
`endif
  wire u_p57_g7_o5, u_p57_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h45e345c12808b02c)) u_p57_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g7_o5), .O6(u_p57_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h45e345c12808b02c)) u_p57_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g7_o5), .o6(u_p57_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0621a948d8881206)) u_p58_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g0_o5), .O6(u_p58_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0621a948d8881206)) u_p58_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g0_o5), .o6(u_p58_g0_o6));
`endif
  wire u_p58_g1_o5, u_p58_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h201538761ae00189)) u_p58_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g1_o5), .O6(u_p58_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h201538761ae00189)) u_p58_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g1_o5), .o6(u_p58_g1_o6));
`endif
  wire u_p58_g2_o5, u_p58_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h15109724222408d8)) u_p58_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g2_o5), .O6(u_p58_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h15109724222408d8)) u_p58_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g2_o5), .o6(u_p58_g2_o6));
`endif
  wire u_p58_g3_o5, u_p58_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h50634a05200405b8)) u_p58_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g3_o5), .O6(u_p58_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h50634a05200405b8)) u_p58_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g3_o5), .o6(u_p58_g3_o6));
`endif
  wire u_p58_g4_o5, u_p58_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10408a1204a8410c)) u_p58_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g4_o5), .O6(u_p58_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h10408a1204a8410c)) u_p58_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g4_o5), .o6(u_p58_g4_o6));
`endif
  wire u_p58_g5_o5, u_p58_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h44096790a1529007)) u_p58_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g5_o5), .O6(u_p58_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h44096790a1529007)) u_p58_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g5_o5), .o6(u_p58_g5_o6));
`endif
  wire u_p58_g6_o5, u_p58_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h602490bc0d010641)) u_p58_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g6_o5), .O6(u_p58_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h602490bc0d010641)) u_p58_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g6_o5), .o6(u_p58_g6_o6));
`endif
  wire u_p58_g7_o5, u_p58_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3a41a02980284410)) u_p58_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g7_o5), .O6(u_p58_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h3a41a02980284410)) u_p58_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g7_o5), .o6(u_p58_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'hce4163d020a4100a)) u_p59_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g0_o5), .O6(u_p59_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hce4163d020a4100a)) u_p59_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g0_o5), .o6(u_p59_g0_o6));
`endif
  wire u_p59_g1_o5, u_p59_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h418c020130325d8c)) u_p59_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g1_o5), .O6(u_p59_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h418c020130325d8c)) u_p59_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g1_o5), .o6(u_p59_g1_o6));
`endif
  wire u_p59_g2_o5, u_p59_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4d6209c0b2888016)) u_p59_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g2_o5), .O6(u_p59_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h4d6209c0b2888016)) u_p59_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g2_o5), .o6(u_p59_g2_o6));
`endif
  wire u_p59_g3_o5, u_p59_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd4d24287292db430)) u_p59_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g3_o5), .O6(u_p59_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hd4d24287292db430)) u_p59_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g3_o5), .o6(u_p59_g3_o6));
`endif
  wire u_p59_g4_o5, u_p59_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf721a62008c8415b)) u_p59_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g4_o5), .O6(u_p59_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'hf721a62008c8415b)) u_p59_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g4_o5), .o6(u_p59_g4_o6));
`endif
  wire u_p59_g5_o5, u_p59_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hee62a64411105832)) u_p59_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g5_o5), .O6(u_p59_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hee62a64411105832)) u_p59_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g5_o5), .o6(u_p59_g5_o6));
`endif
  wire u_p59_g6_o5, u_p59_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c305290b0cb844a)) u_p59_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g6_o5), .O6(u_p59_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c305290b0cb844a)) u_p59_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g6_o5), .o6(u_p59_g6_o6));
`endif
  wire u_p59_g7_o5, u_p59_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hca50762b210c89c0)) u_p59_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g7_o5), .O6(u_p59_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'hca50762b210c89c0)) u_p59_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g7_o5), .o6(u_p59_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h1505cff8e0201007)) u_p60_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g0_o5), .O6(u_p60_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h1505cff8e0201007)) u_p60_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g0_o5), .o6(u_p60_g0_o6));
`endif
  wire u_p60_g1_o5, u_p60_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc4a1338603428041)) u_p60_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g1_o5), .O6(u_p60_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hc4a1338603428041)) u_p60_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g1_o5), .o6(u_p60_g1_o6));
`endif
  wire u_p60_g2_o5, u_p60_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h555200042aad0cf3)) u_p60_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g2_o5), .O6(u_p60_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h555200042aad0cf3)) u_p60_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g2_o5), .o6(u_p60_g2_o6));
`endif
  wire u_p60_g3_o5, u_p60_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3093608202089520)) u_p60_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g3_o5), .O6(u_p60_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h3093608202089520)) u_p60_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g3_o5), .o6(u_p60_g3_o6));
`endif
  wire u_p60_g4_o5, u_p60_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10432439258483c2)) u_p60_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g4_o5), .O6(u_p60_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h10432439258483c2)) u_p60_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g4_o5), .o6(u_p60_g4_o6));
`endif
  wire u_p60_g5_o5, u_p60_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6c60051b92937a60)) u_p60_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g5_o5), .O6(u_p60_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h6c60051b92937a60)) u_p60_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g5_o5), .o6(u_p60_g5_o6));
`endif
  wire u_p60_g6_o5, u_p60_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a2069d9510f8626)) u_p60_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g6_o5), .O6(u_p60_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a2069d9510f8626)) u_p60_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g6_o5), .o6(u_p60_g6_o6));
`endif
  wire u_p60_g7_o5, u_p60_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6052e0c093041917)) u_p60_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g7_o5), .O6(u_p60_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h6052e0c093041917)) u_p60_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g7_o5), .o6(u_p60_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h59aa204b8411d510)) u_p61_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g0_o5), .O6(u_p61_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h59aa204b8411d510)) u_p61_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g0_o5), .o6(u_p61_g0_o6));
`endif
  wire u_p61_g1_o5, u_p61_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h016159586c808621)) u_p61_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g1_o5), .O6(u_p61_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h016159586c808621)) u_p61_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g1_o5), .o6(u_p61_g1_o6));
`endif
  wire u_p61_g2_o5, u_p61_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3104402c8eb10851)) u_p61_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g2_o5), .O6(u_p61_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h3104402c8eb10851)) u_p61_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g2_o5), .o6(u_p61_g2_o6));
`endif
  wire u_p61_g3_o5, u_p61_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h200598509582408c)) u_p61_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g3_o5), .O6(u_p61_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h200598509582408c)) u_p61_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g3_o5), .o6(u_p61_g3_o6));
`endif
  wire u_p61_g4_o5, u_p61_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6a52a60400805968)) u_p61_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g4_o5), .O6(u_p61_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h6a52a60400805968)) u_p61_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g4_o5), .o6(u_p61_g4_o6));
`endif
  wire u_p61_g5_o5, u_p61_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc262024035193132)) u_p61_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g5_o5), .O6(u_p61_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hc262024035193132)) u_p61_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g5_o5), .o6(u_p61_g5_o6));
`endif
  wire u_p61_g6_o5, u_p61_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha02049501543860c)) u_p61_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g6_o5), .O6(u_p61_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'ha02049501543860c)) u_p61_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g6_o5), .o6(u_p61_g6_o6));
`endif
  wire u_p61_g7_o5, u_p61_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2815a3a002801800)) u_p61_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g7_o5), .O6(u_p61_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h2815a3a002801800)) u_p61_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g7_o5), .o6(u_p61_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h821c59810c210240)) u_p62_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g0_o5), .O6(u_p62_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h821c59810c210240)) u_p62_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g0_o5), .o6(u_p62_g0_o6));
`endif
  wire u_p62_g1_o5, u_p62_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h77329a438009459c)) u_p62_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g1_o5), .O6(u_p62_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h77329a438009459c)) u_p62_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g1_o5), .o6(u_p62_g1_o6));
`endif
  wire u_p62_g2_o5, u_p62_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h003b32720a44440c)) u_p62_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g2_o5), .O6(u_p62_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h003b32720a44440c)) u_p62_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g2_o5), .o6(u_p62_g2_o6));
`endif
  wire u_p62_g3_o5, u_p62_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9d0eac1162311026)) u_p62_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g3_o5), .O6(u_p62_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h9d0eac1162311026)) u_p62_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g3_o5), .o6(u_p62_g3_o6));
`endif
  wire u_p62_g4_o5, u_p62_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h36011020494c2057)) u_p62_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g4_o5), .O6(u_p62_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h36011020494c2057)) u_p62_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g4_o5), .o6(u_p62_g4_o6));
`endif
  wire u_p62_g5_o5, u_p62_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha400a58703720a60)) u_p62_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g5_o5), .O6(u_p62_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'ha400a58703720a60)) u_p62_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g5_o5), .o6(u_p62_g5_o6));
`endif
  wire u_p62_g6_o5, u_p62_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4ec4208c30200573)) u_p62_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g6_o5), .O6(u_p62_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h4ec4208c30200573)) u_p62_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g6_o5), .o6(u_p62_g6_o6));
`endif
  wire u_p62_g7_o5, u_p62_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h95804488680d9844)) u_p62_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g7_o5), .O6(u_p62_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h95804488680d9844)) u_p62_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g7_o5), .o6(u_p62_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'hb4148020482b3283)) u_p63_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g0_o5), .O6(u_p63_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hb4148020482b3283)) u_p63_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g0_o5), .o6(u_p63_g0_o6));
`endif
  wire u_p63_g1_o5, u_p63_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf430c48802041850)) u_p63_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g1_o5), .O6(u_p63_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hf430c48802041850)) u_p63_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g1_o5), .o6(u_p63_g1_o6));
`endif
  wire u_p63_g2_o5, u_p63_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h808c10f129102d08)) u_p63_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g2_o5), .O6(u_p63_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h808c10f129102d08)) u_p63_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g2_o5), .o6(u_p63_g2_o6));
`endif
  wire u_p63_g3_o5, u_p63_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2020c428d04d1942)) u_p63_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g3_o5), .O6(u_p63_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h2020c428d04d1942)) u_p63_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g3_o5), .o6(u_p63_g3_o6));
`endif
  wire u_p63_g4_o5, u_p63_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd0170e042640c1ab)) u_p63_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g4_o5), .O6(u_p63_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'hd0170e042640c1ab)) u_p63_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g4_o5), .o6(u_p63_g4_o6));
`endif
  wire u_p63_g5_o5, u_p63_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0ae2e7e4351c1809)) u_p63_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g5_o5), .O6(u_p63_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0ae2e7e4351c1809)) u_p63_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g5_o5), .o6(u_p63_g5_o6));
`endif
  wire u_p63_g6_o5, u_p63_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01600101de8aa8f4)) u_p63_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g6_o5), .O6(u_p63_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h01600101de8aa8f4)) u_p63_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g6_o5), .o6(u_p63_g6_o6));
`endif
  wire u_p63_g7_o5, u_p63_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0841740610380bc0)) u_p63_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g7_o5), .O6(u_p63_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0841740610380bc0)) u_p63_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g7_o5), .o6(u_p63_g7_o6));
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
