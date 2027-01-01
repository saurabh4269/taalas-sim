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
  (* keep *) LUT6_2 #(.INIT(64'h4c125c87922ca168)) u_p0_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g0_o5), .O6(u_p0_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h4c125c87922ca168)) u_p0_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g0_o5), .o6(u_p0_g0_o6));
`endif
  wire u_p0_g1_o5, u_p0_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc18a40c03875ab31)) u_p0_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g1_o5), .O6(u_p0_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hc18a40c03875ab31)) u_p0_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g1_o5), .o6(u_p0_g1_o6));
`endif
  wire u_p0_g2_o5, u_p0_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0432e01e53cd1aa1)) u_p0_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g2_o5), .O6(u_p0_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0432e01e53cd1aa1)) u_p0_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g2_o5), .o6(u_p0_g2_o6));
`endif
  wire u_p0_g3_o5, u_p0_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2d4556d7d2b88920)) u_p0_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g3_o5), .O6(u_p0_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h2d4556d7d2b88920)) u_p0_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g3_o5), .o6(u_p0_g3_o6));
`endif
  wire u_p0_g4_o5, u_p0_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10c994c0cf14410f)) u_p0_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g4_o5), .O6(u_p0_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h10c994c0cf14410f)) u_p0_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g4_o5), .o6(u_p0_g4_o6));
`endif
  wire u_p0_g5_o5, u_p0_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1db06cb6e24b0008)) u_p0_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g5_o5), .O6(u_p0_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h1db06cb6e24b0008)) u_p0_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g5_o5), .o6(u_p0_g5_o6));
`endif
  wire u_p0_g6_o5, u_p0_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h176f24afc000d350)) u_p0_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g6_o5), .O6(u_p0_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h176f24afc000d350)) u_p0_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g6_o5), .o6(u_p0_g6_o6));
`endif
  wire u_p0_g7_o5, u_p0_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7380882884334747)) u_p0_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g7_o5), .O6(u_p0_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h7380882884334747)) u_p0_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g7_o5), .o6(u_p0_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h926583686c1a7c85)) u_p1_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g0_o5), .O6(u_p1_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h926583686c1a7c85)) u_p1_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g0_o5), .o6(u_p1_g0_o6));
`endif
  wire u_p1_g1_o5, u_p1_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3c750613c38a40c8)) u_p1_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g1_o5), .O6(u_p1_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h3c750613c38a40c8)) u_p1_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g1_o5), .o6(u_p1_g1_o6));
`endif
  wire u_p1_g2_o5, u_p1_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd1c912e10632e01a)) u_p1_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g2_o5), .O6(u_p1_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'hd1c912e10632e01a)) u_p1_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g2_o5), .o6(u_p1_g2_o6));
`endif
  wire u_p1_g3_o5, u_p1_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h92b089206c4574df)) u_p1_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g3_o5), .O6(u_p1_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h92b089206c4574df)) u_p1_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g3_o5), .o6(u_p1_g3_o6));
`endif
  wire u_p1_g4_o5, u_p1_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he5120f2d12a9b0c2)) u_p1_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g4_o5), .O6(u_p1_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'he5120f2d12a9b0c2)) u_p1_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g4_o5), .o6(u_p1_g4_o6));
`endif
  wire u_p1_g5_o5, u_p1_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hec6ba04312144fb4)) u_p1_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g5_o5), .O6(u_p1_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hec6ba04312144fb4)) u_p1_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g5_o5), .o6(u_p1_g5_o6));
`endif
  wire u_p1_g6_o5, u_p1_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8840c743753e38b8)) u_p1_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g6_o5), .O6(u_p1_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8840c743753e38b8)) u_p1_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g6_o5), .o6(u_p1_g6_o6));
`endif
  wire u_p1_g7_o5, u_p1_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8d324715728d9828)) u_p1_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g7_o5), .O6(u_p1_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h8d324715728d9828)) u_p1_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g7_o5), .o6(u_p1_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0c031879638ce704)) u_p2_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g0_o5), .O6(u_p2_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c031879638ce704)) u_p2_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g0_o5), .o6(u_p2_g0_o6));
`endif
  wire u_p2_g1_o5, u_p2_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h198074c3a00e8a30)) u_p2_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g1_o5), .O6(u_p2_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h198074c3a00e8a30)) u_p2_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g1_o5), .o6(u_p2_g1_o6));
`endif
  wire u_p2_g2_o5, u_p2_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0640a45e31311380)) u_p2_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g2_o5), .O6(u_p2_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0640a45e31311380)) u_p2_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g2_o5), .o6(u_p2_g2_o6));
`endif
  wire u_p2_g3_o5, u_p2_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h350c04c08272e82b)) u_p2_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g3_o5), .O6(u_p2_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h350c04c08272e82b)) u_p2_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g3_o5), .o6(u_p2_g3_o6));
`endif
  wire u_p2_g4_o5, u_p2_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8c540f2d3389b0c2)) u_p2_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g4_o5), .O6(u_p2_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h8c540f2d3389b0c2)) u_p2_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g4_o5), .o6(u_p2_g4_o6));
`endif
  wire u_p2_g5_o5, u_p2_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he52b804e12940bb0)) u_p2_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g5_o5), .O6(u_p2_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'he52b804e12940bb0)) u_p2_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g5_o5), .o6(u_p2_g5_o6));
`endif
  wire u_p2_g6_o5, u_p2_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8ac1c743753e1838)) u_p2_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g6_o5), .O6(u_p2_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8ac1c743753e1838)) u_p2_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g6_o5), .o6(u_p2_g6_o6));
`endif
  wire u_p2_g7_o5, u_p2_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8d224417724d1828)) u_p2_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g7_o5), .O6(u_p2_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h8d224417724d1828)) u_p2_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g7_o5), .o6(u_p2_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h6c02160183aca108)) u_p3_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g0_o5), .O6(u_p3_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h6c02160183aca108)) u_p3_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g0_o5), .o6(u_p3_g0_o6));
`endif
  wire u_p3_g1_o5, u_p3_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4588e4c030450330)) u_p3_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g1_o5), .O6(u_p3_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h4588e4c030450330)) u_p3_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g1_o5), .o6(u_p3_g1_o6));
`endif
  wire u_p3_g2_o5, u_p3_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h04b4e09243011201)) u_p3_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g2_o5), .O6(u_p3_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h04b4e09243011201)) u_p3_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g2_o5), .o6(u_p3_g2_o6));
`endif
  wire u_p3_g3_o5, u_p3_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h284744c393b08820)) u_p3_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g3_o5), .O6(u_p3_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h284744c393b08820)) u_p3_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g3_o5), .o6(u_p3_g3_o6));
`endif
  wire u_p3_g4_o5, u_p3_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h52acb060a5520f1d)) u_p3_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g4_o5), .O6(u_p3_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h52acb060a5520f1d)) u_p3_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g4_o5), .o6(u_p3_g4_o6));
`endif
  wire u_p3_g5_o5, u_p3_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h11944f39e002a042)) u_p3_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g5_o5), .O6(u_p3_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h11944f39e002a042)) u_p3_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g5_o5), .o6(u_p3_g5_o6));
`endif
  wire u_p3_g6_o5, u_p3_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h529e18988840e743)) u_p3_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g6_o5), .O6(u_p3_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h529e18988840e743)) u_p3_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g6_o5), .o6(u_p3_g6_o6));
`endif
  wire u_p3_g7_o5, u_p3_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12049888ad624715)) u_p3_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g7_o5), .O6(u_p3_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h12049888ad624715)) u_p3_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g7_o5), .o6(u_p3_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h8224806878924c97)) u_p4_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g0_o5), .O6(u_p4_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h8224806878924c97)) u_p4_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g0_o5), .o6(u_p4_g0_o6));
`endif
  wire u_p4_g1_o5, u_p4_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h78749e34018240ca)) u_p4_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g1_o5), .O6(u_p4_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h78749e34018240ca)) u_p4_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g1_o5), .o6(u_p4_g1_o6));
`endif
  wire u_p4_g2_o5, u_p4_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20801e235622400c)) u_p4_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g2_o5), .O6(u_p4_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h20801e235622400c)) u_p4_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g2_o5), .o6(u_p4_g2_o6));
`endif
  wire u_p4_g3_o5, u_p4_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h88a08908205054f3)) u_p4_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g3_o5), .O6(u_p4_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h88a08908205054f3)) u_p4_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g3_o5), .o6(u_p4_g3_o6));
`endif
  wire u_p4_g4_o5, u_p4_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc182012008080081)) u_p4_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g4_o5), .O6(u_p4_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'hc182012008080081)) u_p4_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g4_o5), .o6(u_p4_g4_o6));
`endif
  wire u_p4_g5_o5, u_p4_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2c09004592900a00)) u_p4_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g5_o5), .O6(u_p4_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h2c09004592900a00)) u_p4_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g5_o5), .o6(u_p4_g5_o6));
`endif
  wire u_p4_g6_o5, u_p4_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h80419705601c2808)) u_p4_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g6_o5), .O6(u_p4_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h80419705601c2808)) u_p4_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g6_o5), .o6(u_p4_g6_o6));
`endif
  wire u_p4_g7_o5, u_p4_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0132600248081cc0)) u_p4_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g7_o5), .O6(u_p4_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0132600248081cc0)) u_p4_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g7_o5), .o6(u_p4_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h05435c550224a32a)) u_p5_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g0_o5), .O6(u_p5_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h05435c550224a32a)) u_p5_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g0_o5), .o6(u_p5_g0_o6));
`endif
  wire u_p5_g1_o5, u_p5_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h808044c4287f1b11)) u_p5_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g1_o5), .O6(u_p5_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h808044c4287f1b11)) u_p5_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g1_o5), .o6(u_p5_g1_o6));
`endif
  wire u_p5_g2_o5, u_p5_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a20e406249d13b1)) u_p5_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g2_o5), .O6(u_p5_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a20e406249d13b1)) u_p5_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g2_o5), .o6(u_p5_g2_o6));
`endif
  wire u_p5_g3_o5, u_p5_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6d4824f002b28800)) u_p5_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g3_o5), .O6(u_p5_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h6d4824f002b28800)) u_p5_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g3_o5), .o6(u_p5_g3_o6));
`endif
  wire u_p5_g4_o5, u_p5_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'had430f1452acb0c1)) u_p5_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g4_o5), .O6(u_p5_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'had430f1452acb0c1)) u_p5_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g4_o5), .o6(u_p5_g4_o6));
`endif
  wire u_p5_g5_o5, u_p5_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc92b80c212500f39)) u_p5_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g5_o5), .O6(u_p5_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hc92b80c212500f39)) u_p5_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g5_o5), .o6(u_p5_g5_o6));
`endif
  wire u_p5_g6_o5, u_p5_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a41e74374be08b8)) u_p5_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g6_o5), .O6(u_p5_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a41e74374be08b8)) u_p5_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g6_o5), .o6(u_p5_g6_o6));
`endif
  wire u_p5_g7_o5, u_p5_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8d636417120c98e8)) u_p5_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g7_o5), .O6(u_p5_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h8d636417120c98e8)) u_p5_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g7_o5), .o6(u_p5_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h12b4a12820020e95)) u_p6_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g0_o5), .O6(u_p6_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h12b4a12820020e95)) u_p6_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g0_o5), .o6(u_p6_g0_o6));
`endif
  wire u_p6_g1_o5, u_p6_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2c580913c286e084)) u_p6_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g1_o5), .O6(u_p6_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h2c580913c286e084)) u_p6_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g1_o5), .o6(u_p6_g1_o6));
`endif
  wire u_p6_g2_o5, u_p6_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h349f1af14300a402)) u_p6_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g2_o5), .O6(u_p6_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h349f1af14300a402)) u_p6_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g2_o5), .o6(u_p6_g2_o6));
`endif
  wire u_p6_g3_o5, u_p6_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h029289004d4954e1)) u_p6_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g3_o5), .O6(u_p6_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h029289004d4954e1)) u_p6_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g3_o5), .o6(u_p6_g3_o6));
`endif
  wire u_p6_g4_o5, u_p6_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h529cf848a5020624)) u_p6_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g4_o5), .O6(u_p6_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h529cf848a5020624)) u_p6_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g4_o5), .o6(u_p6_g4_o6));
`endif
  wire u_p6_g5_o5, u_p6_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20144d3980a8a0c6)) u_p6_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g5_o5), .O6(u_p6_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h20144d3980a8a0c6)) u_p6_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g5_o5), .o6(u_p6_g5_o6));
`endif
  wire u_p6_g6_o5, u_p6_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h75be00b88840a703)) u_p6_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g6_o5), .O6(u_p6_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h75be00b88840a703)) u_p6_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g6_o5), .o6(u_p6_g6_o6));
`endif
  wire u_p6_g7_o5, u_p6_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h120488a88d634455)) u_p6_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g7_o5), .O6(u_p6_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h120488a88d634455)) u_p6_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g7_o5), .o6(u_p6_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h6d035e150224a16a)) u_p7_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g0_o5), .O6(u_p7_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h6d035e150224a16a)) u_p7_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g0_o5), .o6(u_p7_g0_o6));
`endif
  wire u_p7_g1_o5, u_p7_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc08244c438748b30)) u_p7_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g1_o5), .O6(u_p7_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hc08244c438748b30)) u_p7_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g1_o5), .o6(u_p7_g1_o6));
`endif
  wire u_p7_g2_o5, u_p7_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a20e416359c12a9)) u_p7_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g2_o5), .O6(u_p7_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a20e416359c12a9)) u_p7_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g2_o5), .o6(u_p7_g2_o6));
`endif
  wire u_p7_g3_o5, u_p7_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6c4176d702a08808)) u_p7_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g3_o5), .O6(u_p7_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h6c4176d702a08808)) u_p7_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g3_o5), .o6(u_p7_g3_o6));
`endif
  wire u_p7_g4_o5, u_p7_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he000090d100990c0)) u_p7_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g4_o5), .O6(u_p7_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'he000090d100990c0)) u_p7_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g4_o5), .o6(u_p7_g4_o6));
`endif
  wire u_p7_g5_o5, u_p7_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6121004112905300)) u_p7_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g5_o5), .O6(u_p7_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h6121004112905300)) u_p7_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g5_o5), .o6(u_p7_g5_o6));
`endif
  wire u_p7_g6_o5, u_p7_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0240074074130898)) u_p7_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g6_o5), .O6(u_p7_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0240074074130898)) u_p7_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g6_o5), .o6(u_p7_g6_o6));
`endif
  wire u_p7_g7_o5, u_p7_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01324414e0089828)) u_p7_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g7_o5), .O6(u_p7_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h01324414e0089828)) u_p7_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g7_o5), .o6(u_p7_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h550344158068916a)) u_p8_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g0_o5), .O6(u_p8_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h550344158068916a)) u_p8_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g0_o5), .o6(u_p8_g0_o6));
`endif
  wire u_p8_g1_o5, u_p8_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h828242893c651530)) u_p8_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g1_o5), .O6(u_p8_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h828242893c651530)) u_p8_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g1_o5), .o6(u_p8_g1_o6));
`endif
  wire u_p8_g2_o5, u_p8_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0931411014881aeb)) u_p8_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g2_o5), .O6(u_p8_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0931411014881aeb)) u_p8_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g2_o5), .o6(u_p8_g2_o6));
`endif
  wire u_p8_g3_o5, u_p8_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hcc4474f102a88804)) u_p8_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g3_o5), .O6(u_p8_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hcc4474f102a88804)) u_p8_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g3_o5), .o6(u_p8_g3_o6));
`endif
  wire u_p8_g4_o5, u_p8_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha503061612bcb8c8)) u_p8_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g4_o5), .O6(u_p8_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'ha503061612bcb8c8)) u_p8_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g4_o5), .o6(u_p8_g4_o6));
`endif
  wire u_p8_g5_o5, u_p8_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c0ba04211d40d39)) u_p8_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g5_o5), .O6(u_p8_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c0ba04211d40d39)) u_p8_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g5_o5), .o6(u_p8_g5_o6));
`endif
  wire u_p8_g6_o5, u_p8_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8841e741169e0838)) u_p8_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g6_o5), .O6(u_p8_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8841e741169e0838)) u_p8_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g6_o5), .o6(u_p8_g6_o6));
`endif
  wire u_p8_g7_o5, u_p8_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h25616411528c9888)) u_p8_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g7_o5), .O6(u_p8_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h25616411528c9888)) u_p8_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g7_o5), .o6(u_p8_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h69030ed016b49128)) u_p9_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g0_o5), .O6(u_p9_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h69030ed016b49128)) u_p9_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g0_o5), .o6(u_p9_g0_o6));
`endif
  wire u_p9_g1_o5, u_p9_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h028e64c02571991d)) u_p9_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g1_o5), .O6(u_p9_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h028e64c02571991d)) u_p9_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g1_o5), .o6(u_p9_g1_o6));
`endif
  wire u_p9_g2_o5, u_p9_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4a20e50025ca12b1)) u_p9_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g2_o5), .O6(u_p9_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h4a20e50025ca12b1)) u_p9_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g2_o5), .o6(u_p9_g2_o6));
`endif
  wire u_p9_g3_o5, u_p9_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h454b44d322a48908)) u_p9_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g3_o5), .O6(u_p9_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h454b44d322a48908)) u_p9_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g3_o5), .o6(u_p9_g3_o6));
`endif
  wire u_p9_g4_o5, u_p9_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h29086686d4049028)) u_p9_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g4_o5), .O6(u_p9_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h29086686d4049028)) u_p9_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g4_o5), .o6(u_p9_g4_o6));
`endif
  wire u_p9_g5_o5, u_p9_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8266a2004598454f)) u_p9_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g5_o5), .O6(u_p9_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h8266a2004598454f)) u_p9_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g5_o5), .o6(u_p9_g5_o6));
`endif
  wire u_p9_g6_o5, u_p9_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd16014a00e11404e)) u_p9_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g6_o5), .O6(u_p9_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'hd16014a00e11404e)) u_p9_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g6_o5), .o6(u_p9_g6_o6));
`endif
  wire u_p9_g7_o5, u_p9_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4959093d00021000)) u_p9_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g7_o5), .O6(u_p9_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h4959093d00021000)) u_p9_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g7_o5), .o6(u_p9_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h2006849208d0532c)) u_p10_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g0_o5), .O6(u_p10_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h2006849208d0532c)) u_p10_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g0_o5), .o6(u_p10_g0_o6));
`endif
  wire u_p10_g1_o5, u_p10_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a5aab20c5a15415)) u_p10_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g1_o5), .O6(u_p10_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a5aab20c5a15415)) u_p10_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g1_o5), .o6(u_p10_g1_o6));
`endif
  wire u_p10_g2_o5, u_p10_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc13411811081cc6e)) u_p10_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g2_o5), .O6(u_p10_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'hc13411811081cc6e)) u_p10_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g2_o5), .o6(u_p10_g2_o6));
`endif
  wire u_p10_g3_o5, u_p10_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h82005858781b2622)) u_p10_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g3_o5), .O6(u_p10_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h82005858781b2622)) u_p10_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g3_o5), .o6(u_p10_g3_o6));
`endif
  wire u_p10_g4_o5, u_p10_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc29481080d4266d0)) u_p10_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g4_o5), .O6(u_p10_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'hc29481080d4266d0)) u_p10_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g4_o5), .o6(u_p10_g4_o6));
`endif
  wire u_p10_g5_o5, u_p10_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1e12090500a01448)) u_p10_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g5_o5), .O6(u_p10_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h1e12090500a01448)) u_p10_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g5_o5), .o6(u_p10_g5_o6));
`endif
  wire u_p10_g6_o5, u_p10_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4218095890612601)) u_p10_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g6_o5), .O6(u_p10_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h4218095890612601)) u_p10_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g6_o5), .o6(u_p10_g6_o6));
`endif
  wire u_p10_g7_o5, u_p10_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h92167a8129c1000e)) u_p10_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g7_o5), .O6(u_p10_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h92167a8129c1000e)) u_p10_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g7_o5), .o6(u_p10_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h81f046ec14030013)) u_p11_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g0_o5), .O6(u_p11_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h81f046ec14030013)) u_p11_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g0_o5), .o6(u_p11_g0_o6));
`endif
  wire u_p11_g1_o5, u_p11_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb08544580b78a380)) u_p11_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g1_o5), .O6(u_p11_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hb08544580b78a380)) u_p11_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g1_o5), .o6(u_p11_g1_o6));
`endif
  wire u_p11_g2_o5, u_p11_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h52c14c6685140319)) u_p11_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g2_o5), .O6(u_p11_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h52c14c6685140319)) u_p11_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g2_o5), .o6(u_p11_g2_o6));
`endif
  wire u_p11_g3_o5, u_p11_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h019823842e44d859)) u_p11_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g3_o5), .O6(u_p11_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h019823842e44d859)) u_p11_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g3_o5), .o6(u_p11_g3_o6));
`endif
  wire u_p11_g4_o5, u_p11_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5298900821420f16)) u_p11_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g4_o5), .O6(u_p11_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h5298900821420f16)) u_p11_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g4_o5), .o6(u_p11_g4_o6));
`endif
  wire u_p11_g5_o5, u_p11_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h11144f358828a040)) u_p11_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g5_o5), .O6(u_p11_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h11144f358828a040)) u_p11_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g5_o5), .o6(u_p11_g5_o6));
`endif
  wire u_p11_g6_o5, u_p11_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h069c08388061a701)) u_p11_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g6_o5), .O6(u_p11_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h069c08388061a701)) u_p11_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g6_o5), .o6(u_p11_g6_o6));
`endif
  wire u_p11_g7_o5, u_p11_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1008808829416514)) u_p11_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g7_o5), .O6(u_p11_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h1008808829416514)) u_p11_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g7_o5), .o6(u_p11_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h240a84520af4732c)) u_p12_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g0_o5), .O6(u_p12_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h240a84520af4732c)) u_p12_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g0_o5), .o6(u_p12_g0_o6));
`endif
  wire u_p12_g1_o5, u_p12_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a0ca2a245a2105d)) u_p12_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g1_o5), .O6(u_p12_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a0ca2a245a2105d)) u_p12_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g1_o5), .o6(u_p12_g1_o6));
`endif
  wire u_p12_g2_o5, u_p12_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h49208801309140b2)) u_p12_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g2_o5), .O6(u_p12_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h49208801309140b2)) u_p12_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g2_o5), .o6(u_p12_g2_o6));
`endif
  wire u_p12_g3_o5, u_p12_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h86504c801806a001)) u_p12_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g3_o5), .O6(u_p12_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h86504c801806a001)) u_p12_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g3_o5), .o6(u_p12_g3_o6));
`endif
  wire u_p12_g4_o5, u_p12_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha8424d2412a5b000)) u_p12_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g4_o5), .O6(u_p12_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'ha8424d2412a5b000)) u_p12_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g4_o5), .o6(u_p12_g4_o6));
`endif
  wire u_p12_g5_o5, u_p12_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he82b004202104b11)) u_p12_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g5_o5), .O6(u_p12_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'he82b004202104b11)) u_p12_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g5_o5), .o6(u_p12_g5_o6));
`endif
  wire u_p12_g6_o5, u_p12_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8140c64164920838)) u_p12_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g6_o5), .O6(u_p12_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8140c64164920838)) u_p12_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g6_o5), .o6(u_p12_g6_o6));
`endif
  wire u_p12_g7_o5, u_p12_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0820001672069ac8)) u_p12_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g7_o5), .O6(u_p12_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0820001672069ac8)) u_p12_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g7_o5), .o6(u_p12_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0234e08884820a50)) u_p13_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g0_o5), .O6(u_p13_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0234e08884820a50)) u_p13_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g0_o5), .o6(u_p13_g0_o6));
`endif
  wire u_p13_g1_o5, u_p13_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2312090c5405a480)) u_p13_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g1_o5), .O6(u_p13_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h2312090c5405a480)) u_p13_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g1_o5), .o6(u_p13_g1_o6));
`endif
  wire u_p13_g2_o5, u_p13_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h269600808800a10f)) u_p13_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g2_o5), .O6(u_p13_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h269600808800a10f)) u_p13_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g2_o5), .o6(u_p13_g2_o6));
`endif
  wire u_p13_g3_o5, u_p13_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h004c100105230400)) u_p13_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g3_o5), .O6(u_p13_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h004c100105230400)) u_p13_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g3_o5), .o6(u_p13_g3_o6));
`endif
  wire u_p13_g4_o5, u_p13_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h210a468182859008)) u_p13_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g4_o5), .O6(u_p13_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h210a468182859008)) u_p13_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g4_o5), .o6(u_p13_g4_o6));
`endif
  wire u_p13_g5_o5, u_p13_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h92e2009005054504)) u_p13_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g5_o5), .O6(u_p13_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h92e2009005054504)) u_p13_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g5_o5), .o6(u_p13_g5_o6));
`endif
  wire u_p13_g6_o5, u_p13_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c612c2042080258)) u_p13_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g6_o5), .O6(u_p13_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c612c2042080258)) u_p13_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g6_o5), .o6(u_p13_g6_o6));
`endif
  wire u_p13_g7_o5, u_p13_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h49c0111680200281)) u_p13_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g7_o5), .O6(u_p13_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h49c0111680200281)) u_p13_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g7_o5), .o6(u_p13_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h00308181a9805a16)) u_p14_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g0_o5), .O6(u_p14_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h00308181a9805a16)) u_p14_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g0_o5), .o6(u_p14_g0_o6));
`endif
  wire u_p14_g1_o5, u_p14_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a78110424044088)) u_p14_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g1_o5), .O6(u_p14_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a78110424044088)) u_p14_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g1_o5), .o6(u_p14_g1_o6));
`endif
  wire u_p14_g2_o5, u_p14_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h241c1200c0218004)) u_p14_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g2_o5), .O6(u_p14_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h241c1200c0218004)) u_p14_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g2_o5), .o6(u_p14_g2_o6));
`endif
  wire u_p14_g3_o5, u_p14_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a869004805122a0)) u_p14_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g3_o5), .O6(u_p14_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a869004805122a0)) u_p14_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g3_o5), .o6(u_p14_g3_o6));
`endif
  wire u_p14_g4_o5, u_p14_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha942075652a59029)) u_p14_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g4_o5), .O6(u_p14_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'ha942075652a59029)) u_p14_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g4_o5), .o6(u_p14_g4_o6));
`endif
  wire u_p14_g5_o5, u_p14_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8822a04017105115)) u_p14_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g5_o5), .O6(u_p14_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h8822a04017105115)) u_p14_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g5_o5), .o6(u_p14_g5_o6));
`endif
  wire u_p14_g6_o5, u_p14_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h91608700061b0018)) u_p14_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g6_o5), .O6(u_p14_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h91608700061b0018)) u_p14_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g6_o5), .o6(u_p14_g6_o6));
`endif
  wire u_p14_g7_o5, u_p14_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h09614715100610c0)) u_p14_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g7_o5), .O6(u_p14_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h09614715100610c0)) u_p14_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g7_o5), .o6(u_p14_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0324e4c214011b21)) u_p15_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g0_o5), .O6(u_p15_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0324e4c214011b21)) u_p15_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g0_o5), .o6(u_p15_g0_o6));
`endif
  wire u_p15_g1_o5, u_p15_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20040a085d339556)) u_p15_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g1_o5), .O6(u_p15_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h20040a085d339556)) u_p15_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g1_o5), .o6(u_p15_g1_o6));
`endif
  wire u_p15_g2_o5, u_p15_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h632141800880b22e)) u_p15_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g2_o5), .O6(u_p15_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h632141800880b22e)) u_p15_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g2_o5), .o6(u_p15_g2_o6));
`endif
  wire u_p15_g3_o5, u_p15_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h804062450c060000)) u_p15_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g3_o5), .O6(u_p15_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h804062450c060000)) u_p15_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g3_o5), .o6(u_p15_g3_o6));
`endif
  wire u_p15_g4_o5, u_p15_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha502258652948a48)) u_p15_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g4_o5), .O6(u_p15_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'ha502258652948a48)) u_p15_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g4_o5), .o6(u_p15_g4_o6));
`endif
  wire u_p15_g5_o5, u_p15_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h806080461b004d19)) u_p15_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g5_o5), .O6(u_p15_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h806080461b004d19)) u_p15_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g5_o5), .o6(u_p15_g5_o6));
`endif
  wire u_p15_g6_o5, u_p15_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8140960304110878)) u_p15_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g6_o5), .O6(u_p15_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8140960304110878)) u_p15_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g6_o5), .o6(u_p15_g6_o6));
`endif
  wire u_p15_g7_o5, u_p15_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0820441090169040)) u_p15_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g7_o5), .O6(u_p15_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0820441090169040)) u_p15_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g7_o5), .o6(u_p15_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h88449378449a4085)) u_p16_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g0_o5), .O6(u_p16_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h88449378449a4085)) u_p16_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g0_o5), .o6(u_p16_g0_o6));
`endif
  wire u_p16_g1_o5, u_p16_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h28357432c3ca090d)) u_p16_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g1_o5), .O6(u_p16_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h28357432c3ca090d)) u_p16_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g1_o5), .o6(u_p16_g1_o6));
`endif
  wire u_p16_g2_o5, u_p16_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h83c907e36c36f818)) u_p16_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g2_o5), .O6(u_p16_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h83c907e36c36f818)) u_p16_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g2_o5), .o6(u_p16_g2_o6));
`endif
  wire u_p16_g3_o5, u_p16_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10a800006c45f6d6)) u_p16_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g3_o5), .O6(u_p16_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h10a800006c45f6d6)) u_p16_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g3_o5), .o6(u_p16_g3_o6));
`endif
  wire u_p16_g4_o5, u_p16_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4229f080a1c20740)) u_p16_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g4_o5), .O6(u_p16_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h4229f080a1c20740)) u_p16_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g4_o5), .o6(u_p16_g4_o6));
`endif
  wire u_p16_g5_o5, u_p16_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02985b04e467a443)) u_p16_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g5_o5), .O6(u_p16_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h02985b04e467a443)) u_p16_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g5_o5), .o6(u_p16_g5_o6));
`endif
  wire u_p16_g6_o5, u_p16_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h741e39b88ae0c647)) u_p16_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g6_o5), .O6(u_p16_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h741e39b88ae0c647)) u_p16_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g6_o5), .o6(u_p16_g6_o6));
`endif
  wire u_p16_g7_o5, u_p16_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a4c986851904517)) u_p16_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g7_o5), .O6(u_p16_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a4c986851904517)) u_p16_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g7_o5), .o6(u_p16_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h832ca3080c125c85)) u_p17_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g0_o5), .O6(u_p17_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h832ca3080c125c85)) u_p17_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g0_o5), .o6(u_p17_g0_o6));
`endif
  wire u_p17_g1_o5, u_p17_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3a758b30c58254c2)) u_p17_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g1_o5), .O6(u_p17_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h3a758b30c58254c2)) u_p17_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g1_o5), .o6(u_p17_g1_o6));
`endif
  wire u_p17_g2_o5, u_p17_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h40951ba10620e44e)) u_p17_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g2_o5), .O6(u_p17_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h40951ba10620e44e)) u_p17_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g2_o5), .o6(u_p17_g2_o6));
`endif
  wire u_p17_g3_o5, u_p17_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02b28a282d4414d6)) u_p17_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g3_o5), .O6(u_p17_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h02b28a282d4414d6)) u_p17_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g3_o5), .o6(u_p17_g3_o6));
`endif
  wire u_p17_g4_o5, u_p17_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10cd0d2843007007)) u_p17_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g4_o5), .O6(u_p17_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h10cd0d2843007007)) u_p17_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g4_o5), .o6(u_p17_g4_o6));
`endif
  wire u_p17_g5_o5, u_p17_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2500847302841b00)) u_p17_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g5_o5), .O6(u_p17_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h2500847302841b00)) u_p17_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g5_o5), .o6(u_p17_g5_o6));
`endif
  wire u_p17_g6_o5, u_p17_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1a41264764141090)) u_p17_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g6_o5), .O6(u_p17_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h1a41264764141090)) u_p17_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g6_o5), .o6(u_p17_g6_o6));
`endif
  wire u_p17_g7_o5, u_p17_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd180010620750a69)) u_p17_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g7_o5), .O6(u_p17_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'hd180010620750a69)) u_p17_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g7_o5), .o6(u_p17_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'hb22c83280d031c95)) u_p18_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g0_o5), .O6(u_p18_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hb22c83280d031c95)) u_p18_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g0_o5), .o6(u_p18_g0_o6));
`endif
  wire u_p18_g1_o5, u_p18_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h38758330438864cc)) u_p18_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g1_o5), .O6(u_p18_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h38758330438864cc)) u_p18_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g1_o5), .o6(u_p18_g1_o6));
`endif
  wire u_p18_g2_o5, u_p18_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he0cc1a210532e01e)) u_p18_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g2_o5), .O6(u_p18_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'he0cc1a210532e01e)) u_p18_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g2_o5), .o6(u_p18_g2_o6));
`endif
  wire u_p18_g3_o5, u_p18_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02b288202c4554d3)) u_p18_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g3_o5), .O6(u_p18_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h02b288202c4554d3)) u_p18_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g3_o5), .o6(u_p18_g3_o6));
`endif
  wire u_p18_g4_o5, u_p18_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h24d606004228f005)) u_p18_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g4_o5), .O6(u_p18_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h24d606004228f005)) u_p18_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g4_o5), .o6(u_p18_g4_o6));
`endif
  wire u_p18_g5_o5, u_p18_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he48084d002101b28)) u_p18_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g5_o5), .O6(u_p18_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'he48084d002101b28)) u_p18_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g5_o5), .o6(u_p18_g5_o6));
`endif
  wire u_p18_g6_o5, u_p18_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h82614647501e10b8)) u_p18_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g6_o5), .O6(u_p18_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h82614647501e10b8)) u_p18_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g6_o5), .o6(u_p18_g6_o6));
`endif
  wire u_p18_g7_o5, u_p18_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h959225152a0d1ac8)) u_p18_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g7_o5), .O6(u_p18_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h959225152a0d1ac8)) u_p18_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g7_o5), .o6(u_p18_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h222c83684d925c97)) u_p19_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g0_o5), .O6(u_p19_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h222c83684d925c97)) u_p19_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g0_o5), .o6(u_p19_g0_o6));
`endif
  wire u_p19_g1_o5, u_p19_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3c7dab33c18044cc)) u_p19_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g1_o5), .O6(u_p19_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h3c7dab33c18044cc)) u_p19_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g1_o5), .o6(u_p19_g1_o6));
`endif
  wire u_p19_g2_o5, u_p19_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h19dd1ba10622e41e)) u_p19_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g2_o5), .O6(u_p19_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h19dd1ba10622e41e)) u_p19_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g2_o5), .o6(u_p19_g2_o6));
`endif
  wire u_p19_g3_o5, u_p19_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12b28908ad4c36d7)) u_p19_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g3_o5), .O6(u_p19_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h12b28908ad4c36d7)) u_p19_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g3_o5), .o6(u_p19_g3_o6));
`endif
  wire u_p19_g4_o5, u_p19_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0408b0c380c40d28)) u_p19_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g4_o5), .O6(u_p19_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0408b0c380c40d28)) u_p19_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g4_o5), .o6(u_p19_g4_o6));
`endif
  wire u_p19_g5_o5, u_p19_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12145b20ed698447)) u_p19_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g5_o5), .O6(u_p19_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h12145b20ed698447)) u_p19_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g5_o5), .o6(u_p19_g5_o6));
`endif
  wire u_p19_g6_o5, u_p19_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h653e181882c14743)) u_p19_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g6_o5), .O6(u_p19_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h653e181882c14743)) u_p19_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g6_o5), .o6(u_p19_g6_o6));
`endif
  wire u_p19_g7_o5, u_p19_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h620c18e984226416)) u_p19_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g7_o5), .O6(u_p19_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h620c18e984226416)) u_p19_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g7_o5), .o6(u_p19_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'ha224a3284c925c95)) u_p20_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g0_o5), .O6(u_p20_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha224a3284c925c95)) u_p20_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g0_o5), .o6(u_p20_g0_o6));
`endif
  wire u_p20_g1_o5, u_p20_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3877ab30818054cf)) u_p20_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g1_o5), .O6(u_p20_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h3877ab30818054cf)) u_p20_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g1_o5), .o6(u_p20_g1_o6));
`endif
  wire u_p20_g2_o5, u_p20_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha1cd1ba10622e01c)) u_p20_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g2_o5), .O6(u_p20_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'ha1cd1ba10622e01c)) u_p20_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g2_o5), .o6(u_p20_g2_o6));
`endif
  wire u_p20_g3_o5, u_p20_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h82b089282d4d36d7)) u_p20_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g3_o5), .O6(u_p20_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h82b089282d4d36d7)) u_p20_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g3_o5), .o6(u_p20_g3_o6));
`endif
  wire u_p20_g4_o5, u_p20_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12a8f0c284420f0d)) u_p20_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g4_o5), .O6(u_p20_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h12a8f0c284420f0d)) u_p20_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g4_o5), .o6(u_p20_g4_o6));
`endif
  wire u_p20_g5_o5, u_p20_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12141b39ed2ba046)) u_p20_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g5_o5), .O6(u_p20_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h12141b39ed2ba046)) u_p20_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g5_o5), .o6(u_p20_g5_o6));
`endif
  wire u_p20_g6_o5, u_p20_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h753e08b88a41c743)) u_p20_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g6_o5), .O6(u_p20_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h753e08b88a41c743)) u_p20_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g6_o5), .o6(u_p20_g6_o6));
`endif
  wire u_p20_g7_o5, u_p20_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h520c98e885226717)) u_p20_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g7_o5), .O6(u_p20_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h520c98e885226717)) u_p20_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g7_o5), .o6(u_p20_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h8204a2605d935d85)) u_p21_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g0_o5), .O6(u_p21_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h8204a2605d935d85)) u_p21_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g0_o5), .o6(u_p21_g0_o6));
`endif
  wire u_p21_g1_o5, u_p21_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3a3daf20858240cd)) u_p21_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g1_o5), .O6(u_p21_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h3a3daf20858240cd)) u_p21_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g1_o5), .o6(u_p21_g1_o6));
`endif
  wire u_p21_g2_o5, u_p21_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h21c41aa01e31e44a)) u_p21_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g2_o5), .O6(u_p21_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h21c41aa01e31e44a)) u_p21_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g2_o5), .o6(u_p21_g2_o6));
`endif
  wire u_p21_g3_o5, u_p21_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02a08908855836d3)) u_p21_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g3_o5), .O6(u_p21_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h02a08908855836d3)) u_p21_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g3_o5), .o6(u_p21_g3_o6));
`endif
  wire u_p21_g4_o5, u_p21_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h619003169e649c88)) u_p21_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g4_o5), .O6(u_p21_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h619003169e649c88)) u_p21_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g4_o5), .o6(u_p21_g4_o6));
`endif
  wire u_p21_g5_o5, u_p21_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h120020b10538c444)) u_p21_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g5_o5), .O6(u_p21_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h120020b10538c444)) u_p21_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g5_o5), .o6(u_p21_g5_o6));
`endif
  wire u_p21_g6_o5, u_p21_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h03c08810400500c8)) u_p21_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g6_o5), .O6(u_p21_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h03c08810400500c8)) u_p21_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g6_o5), .o6(u_p21_g6_o6));
`endif
  wire u_p21_g7_o5, u_p21_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7142502d06000400)) u_p21_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g7_o5), .O6(u_p21_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h7142502d06000400)) u_p21_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g7_o5), .o6(u_p21_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0c1b0493a3e4836c)) u_p22_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g0_o5), .O6(u_p22_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c1b0493a3e4836c)) u_p22_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g0_o5), .o6(u_p22_g0_o6));
`endif
  wire u_p22_g1_o5, u_p22_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0298438aec250474)) u_p22_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g1_o5), .O6(u_p22_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0298438aec250474)) u_p22_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g1_o5), .o6(u_p22_g1_o6));
`endif
  wire u_p22_g2_o5, u_p22_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6532a01892c11e63)) u_p22_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g2_o5), .O6(u_p22_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h6532a01892c11e63)) u_p22_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g2_o5), .o6(u_p22_g2_o6));
`endif
  wire u_p22_g3_o5, u_p22_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2e4458dbd1b82120)) u_p22_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g3_o5), .O6(u_p22_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h2e4458dbd1b82120)) u_p22_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g3_o5), .o6(u_p22_g3_o6));
`endif
  wire u_p22_g4_o5, u_p22_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h201934c3c8040928)) u_p22_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g4_o5), .O6(u_p22_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h201934c3c8040928)) u_p22_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g4_o5), .o6(u_p22_g4_o6));
`endif
  wire u_p22_g5_o5, u_p22_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h128042006d2d805f)) u_p22_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g5_o5), .O6(u_p22_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h128042006d2d805f)) u_p22_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g5_o5), .o6(u_p22_g5_o6));
`endif
  wire u_p22_g6_o5, u_p22_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2523200880400360)) u_p22_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g6_o5), .O6(u_p22_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h2523200880400360)) u_p22_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g6_o5), .o6(u_p22_g6_o6));
`endif
  wire u_p22_g7_o5, u_p22_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6941116880224a00)) u_p22_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g7_o5), .O6(u_p22_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h6941116880224a00)) u_p22_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g7_o5), .o6(u_p22_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h940fc47a68302385)) u_p23_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g0_o5), .O6(u_p23_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h940fc47a68302385)) u_p23_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g0_o5), .o6(u_p23_g0_o6));
`endif
  wire u_p23_g1_o5, u_p23_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3405669283ea1968)) u_p23_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g1_o5), .O6(u_p23_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h3405669283ea1968)) u_p23_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g1_o5), .o6(u_p23_g1_o6));
`endif
  wire u_p23_g2_o5, u_p23_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h89610a45341eb198)) u_p23_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g2_o5), .O6(u_p23_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h89610a45341eb198)) u_p23_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g2_o5), .o6(u_p23_g2_o6));
`endif
  wire u_p23_g3_o5, u_p23_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd52828000a4552cf)) u_p23_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g3_o5), .O6(u_p23_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hd52828000a4552cf)) u_p23_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g3_o5), .o6(u_p23_g3_o6));
`endif
  wire u_p23_g4_o5, u_p23_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h528cb8caa5420735)) u_p23_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g4_o5), .O6(u_p23_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h528cb8caa5420735)) u_p23_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g4_o5), .o6(u_p23_g4_o6));
`endif
  wire u_p23_g5_o5, u_p23_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12144f39a02880c6)) u_p23_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g5_o5), .O6(u_p23_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h12144f39a02880c6)) u_p23_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g5_o5), .o6(u_p23_g5_o6));
`endif
  wire u_p23_g6_o5, u_p23_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h041e08388a41c701)) u_p23_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g6_o5), .O6(u_p23_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h041e08388a41c701)) u_p23_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g6_o5), .o6(u_p23_g6_o6));
`endif
  wire u_p23_g7_o5, u_p23_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h520c18e829f36517)) u_p23_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g7_o5), .O6(u_p23_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h520c18e829f36517)) u_p23_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g7_o5), .o6(u_p23_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h18059a4080b004a3)) u_p24_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g0_o5), .O6(u_p24_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h18059a4080b004a3)) u_p24_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g0_o5), .o6(u_p24_g0_o6));
`endif
  wire u_p24_g1_o5, u_p24_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4d05c49002400200)) u_p24_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g1_o5), .O6(u_p24_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h4d05c49002400200)) u_p24_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g1_o5), .o6(u_p24_g1_o6));
`endif
  wire u_p24_g2_o5, u_p24_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc861012436002c02)) u_p24_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g2_o5), .O6(u_p24_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'hc861012436002c02)) u_p24_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g2_o5), .o6(u_p24_g2_o6));
`endif
  wire u_p24_g3_o5, u_p24_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1820000020840084)) u_p24_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g3_o5), .O6(u_p24_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h1820000020840084)) u_p24_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g3_o5), .o6(u_p24_g3_o6));
`endif
  wire u_p24_g4_o5, u_p24_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h190a440480901108)) u_p24_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g4_o5), .O6(u_p24_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h190a440480901108)) u_p24_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g4_o5), .o6(u_p24_g4_o6));
`endif
  wire u_p24_g5_o5, u_p24_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0008100006054461)) u_p24_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g5_o5), .O6(u_p24_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0008100006054461)) u_p24_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g5_o5), .o6(u_p24_g5_o6));
`endif
  wire u_p24_g6_o5, u_p24_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h906164000208085a)) u_p24_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g6_o5), .O6(u_p24_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h906164000208085a)) u_p24_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g6_o5), .o6(u_p24_g6_o6));
`endif
  wire u_p24_g7_o5, u_p24_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a402442102c03a0)) u_p24_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g7_o5), .O6(u_p24_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a402442102c03a0)) u_p24_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g7_o5), .o6(u_p24_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h14070210013020cc)) u_p25_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g0_o5), .O6(u_p25_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h14070210013020cc)) u_p25_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g0_o5), .o6(u_p25_g0_o6));
`endif
  wire u_p25_g1_o5, u_p25_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1c00e49220220808)) u_p25_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g1_o5), .O6(u_p25_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h1c00e49220220808)) u_p25_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g1_o5), .o6(u_p25_g1_o6));
`endif
  wire u_p25_g2_o5, u_p25_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8821830532883480)) u_p25_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g2_o5), .O6(u_p25_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h8821830532883480)) u_p25_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g2_o5), .o6(u_p25_g2_o6));
`endif
  wire u_p25_g3_o5, u_p25_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h44007002001c8024)) u_p25_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g3_o5), .O6(u_p25_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h44007002001c8024)) u_p25_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g3_o5), .o6(u_p25_g3_o6));
`endif
  wire u_p25_g4_o5, u_p25_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1295b002e4024e05)) u_p25_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g4_o5), .O6(u_p25_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h1295b002e4024e05)) u_p25_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g4_o5), .o6(u_p25_g4_o6));
`endif
  wire u_p25_g5_o5, u_p25_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12111919c8aa8042)) u_p25_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g5_o5), .O6(u_p25_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h12111919c8aa8042)) u_p25_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g5_o5), .o6(u_p25_g5_o6));
`endif
  wire u_p25_g6_o5, u_p25_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h62ba001880406743)) u_p25_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g6_o5), .O6(u_p25_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h62ba001880406743)) u_p25_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g6_o5), .o6(u_p25_g6_o6));
`endif
  wire u_p25_g7_o5, u_p25_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h120c98a008624502)) u_p25_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g7_o5), .O6(u_p25_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h120c98a008624502)) u_p25_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g7_o5), .o6(u_p25_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h827004e17c078a10)) u_p26_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g0_o5), .O6(u_p26_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h827004e17c078a10)) u_p26_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g0_o5), .o6(u_p26_g0_o6));
`endif
  wire u_p26_g1_o5, u_p26_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h906000284d1c6090)) u_p26_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g1_o5), .O6(u_p26_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h906000284d1c6090)) u_p26_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g1_o5), .o6(u_p26_g1_o6));
`endif
  wire u_p26_g2_o5, u_p26_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2280340208310100)) u_p26_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g2_o5), .O6(u_p26_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h2280340208310100)) u_p26_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g2_o5), .o6(u_p26_g2_o6));
`endif
  wire u_p26_g3_o5, u_p26_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h21880a8406674003)) u_p26_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g3_o5), .O6(u_p26_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h21880a8406674003)) u_p26_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g3_o5), .o6(u_p26_g3_o6));
`endif
  wire u_p26_g4_o5, u_p26_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc840ea4000000001)) u_p26_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g4_o5), .O6(u_p26_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'hc840ea4000000001)) u_p26_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g4_o5), .o6(u_p26_g4_o6));
`endif
  wire u_p26_g5_o5, u_p26_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6515043092e88206)) u_p26_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g5_o5), .O6(u_p26_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h6515043092e88206)) u_p26_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g5_o5), .o6(u_p26_g5_o6));
`endif
  wire u_p26_g6_o5, u_p26_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1000010245064c00)) u_p26_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g6_o5), .O6(u_p26_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h1000010245064c00)) u_p26_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g6_o5), .o6(u_p26_g6_o6));
`endif
  wire u_p26_g7_o5, u_p26_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h922000292c04d144)) u_p26_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g7_o5), .O6(u_p26_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h922000292c04d144)) u_p26_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g7_o5), .o6(u_p26_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h4af07108240b8412)) u_p27_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g0_o5), .O6(u_p27_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h4af07108240b8412)) u_p27_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g0_o5), .o6(u_p27_g0_o6));
`endif
  wire u_p27_g1_o5, u_p27_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2182180d180da2a2)) u_p27_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g1_o5), .O6(u_p27_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h2182180d180da2a2)) u_p27_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g1_o5), .o6(u_p27_g1_o6));
`endif
  wire u_p27_g2_o5, u_p27_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h328b40f2c9308001)) u_p27_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g2_o5), .O6(u_p27_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h328b40f2c9308001)) u_p27_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g2_o5), .o6(u_p27_g2_o6));
`endif
  wire u_p27_g3_o5, u_p27_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h009e8005e6604c90)) u_p27_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g3_o5), .O6(u_p27_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h009e8005e6604c90)) u_p27_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g3_o5), .o6(u_p27_g3_o6));
`endif
  wire u_p27_g4_o5, u_p27_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc2849800050244b2)) u_p27_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g4_o5), .O6(u_p27_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'hc2849800050244b2)) u_p27_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g4_o5), .o6(u_p27_g4_o6));
`endif
  wire u_p27_g5_o5, u_p27_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0114411d80e01080)) u_p27_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g5_o5), .O6(u_p27_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0114411d80e01080)) u_p27_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g5_o5), .o6(u_p27_g5_o6));
`endif
  wire u_p27_g6_o5, u_p27_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h641601b88141c601)) u_p27_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g6_o5), .O6(u_p27_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h641601b88141c601)) u_p27_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g6_o5), .o6(u_p27_g6_o6));
`endif
  wire u_p27_g7_o5, u_p27_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1216088029414418)) u_p27_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g7_o5), .O6(u_p27_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h1216088029414418)) u_p27_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g7_o5), .o6(u_p27_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h08e01228130ae452)) u_p28_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g0_o5), .O6(u_p28_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h08e01228130ae452)) u_p28_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g0_o5), .o6(u_p28_g0_o6));
`endif
  wire u_p28_g1_o5, u_p28_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4d0a54d382c58a00)) u_p28_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g1_o5), .O6(u_p28_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h4d0a54d382c58a00)) u_p28_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g1_o5), .o6(u_p28_g1_o6));
`endif
  wire u_p28_g2_o5, u_p28_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h14cbe47acb040001)) u_p28_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g2_o5), .O6(u_p28_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h14cbe47acb040001)) u_p28_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g2_o5), .o6(u_p28_g2_o6));
`endif
  wire u_p28_g3_o5, u_p28_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02860002a0780af0)) u_p28_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g3_o5), .O6(u_p28_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h02860002a0780af0)) u_p28_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g3_o5), .o6(u_p28_g3_o6));
`endif
  wire u_p28_g4_o5, u_p28_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12bc902921024e16)) u_p28_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g4_o5), .O6(u_p28_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h12bc902921024e16)) u_p28_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g4_o5), .o6(u_p28_g4_o6));
`endif
  wire u_p28_g5_o5, u_p28_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12104d1d0808a040)) u_p28_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g5_o5), .O6(u_p28_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h12104d1d0808a040)) u_p28_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g5_o5), .o6(u_p28_g5_o6));
`endif
  wire u_p28_g6_o5, u_p28_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h448e08188041e703)) u_p28_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g6_o5), .O6(u_p28_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h448e08188041e703)) u_p28_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g6_o5), .o6(u_p28_g6_o6));
`endif
  wire u_p28_g7_o5, u_p28_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h100c988005612413)) u_p28_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g7_o5), .O6(u_p28_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h100c988005612413)) u_p28_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g7_o5), .o6(u_p28_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h6301020484028033)) u_p29_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g0_o5), .O6(u_p29_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h6301020484028033)) u_p29_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g0_o5), .o6(u_p29_g0_o6));
`endif
  wire u_p29_g1_o5, u_p29_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc29a0000104010ab)) u_p29_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g1_o5), .O6(u_p29_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hc29a0000104010ab)) u_p29_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g1_o5), .o6(u_p29_g1_o6));
`endif
  wire u_p29_g2_o5, u_p29_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4003490084100213)) u_p29_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g2_o5), .O6(u_p29_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h4003490084100213)) u_p29_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g2_o5), .o6(u_p29_g2_o6));
`endif
  wire u_p29_g3_o5, u_p29_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9871447021888888)) u_p29_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g3_o5), .O6(u_p29_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h9871447021888888)) u_p29_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g3_o5), .o6(u_p29_g3_o6));
`endif
  wire u_p29_g4_o5, u_p29_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha0000116400442c8)) u_p29_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g4_o5), .O6(u_p29_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'ha0000116400442c8)) u_p29_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g4_o5), .o6(u_p29_g4_o6));
`endif
  wire u_p29_g5_o5, u_p29_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0403820401a0441b)) u_p29_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g5_o5), .O6(u_p29_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0403820401a0441b)) u_p29_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g5_o5), .o6(u_p29_g5_o6));
`endif
  wire u_p29_g6_o5, u_p29_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h422c820004914002)) u_p29_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g6_o5), .O6(u_p29_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h422c820004914002)) u_p29_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g6_o5), .o6(u_p29_g6_o6));
`endif
  wire u_p29_g7_o5, u_p29_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2239022404421040)) u_p29_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g7_o5), .O6(u_p29_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h2239022404421040)) u_p29_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g7_o5), .o6(u_p29_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h027071ac950b8453)) u_p30_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g0_o5), .O6(u_p30_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h027071ac950b8453)) u_p30_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g0_o5), .o6(u_p30_g0_o6));
`endif
  wire u_p30_g1_o5, u_p30_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc932180c1004a282)) u_p30_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g1_o5), .O6(u_p30_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hc932180c1004a282)) u_p30_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g1_o5), .o6(u_p30_g1_o6));
`endif
  wire u_p30_g2_o5, u_p30_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h349e74f289208105)) u_p30_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g2_o5), .O6(u_p30_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h349e74f289208105)) u_p30_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g2_o5), .o6(u_p30_g2_o6));
`endif
  wire u_p30_g3_o5, u_p30_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h688c852095605280)) u_p30_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g3_o5), .O6(u_p30_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h688c852095605280)) u_p30_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g3_o5), .o6(u_p30_g3_o6));
`endif
  wire u_p30_g4_o5, u_p30_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h050302b352fc8c48)) u_p30_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g4_o5), .O6(u_p30_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h050302b352fc8c48)) u_p30_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g4_o5), .o6(u_p30_g4_o6));
`endif
  wire u_p30_g5_o5, u_p30_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00e09080290f4d18)) u_p30_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g5_o5), .O6(u_p30_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h00e09080290f4d18)) u_p30_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g5_o5), .o6(u_p30_g5_o6));
`endif
  wire u_p30_g6_o5, u_p30_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8c50a001428e10e0)) u_p30_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g6_o5), .O6(u_p30_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8c50a001428e10e0)) u_p30_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g6_o5), .o6(u_p30_g6_o6));
`endif
  wire u_p30_g7_o5, u_p30_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6d61545912968806)) u_p30_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g7_o5), .O6(u_p30_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h6d61545912968806)) u_p30_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g7_o5), .o6(u_p30_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0cb49023f10b0e14)) u_p31_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g0_o5), .O6(u_p31_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0cb49023f10b0e14)) u_p31_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g0_o5), .o6(u_p31_g0_o6));
`endif
  wire u_p31_g1_o5, u_p31_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h04401129c207e6c0)) u_p31_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g1_o5), .O6(u_p31_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h04401129c207e6c0)) u_p31_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g1_o5), .o6(u_p31_g1_o6));
`endif
  wire u_p31_g2_o5, u_p31_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h341812134a204d04)) u_p31_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g2_o5), .O6(u_p31_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h341812134a204d04)) u_p31_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g2_o5), .o6(u_p31_g2_o6));
`endif
  wire u_p31_g3_o5, u_p31_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2284900dc4716530)) u_p31_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g3_o5), .O6(u_p31_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h2284900dc4716530)) u_p31_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g3_o5), .o6(u_p31_g3_o6));
`endif
  wire u_p31_g4_o5, u_p31_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6ac00b60140fc481)) u_p31_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g4_o5), .O6(u_p31_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h6ac00b60140fc481)) u_p31_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g4_o5), .o6(u_p31_g4_o6));
`endif
  wire u_p31_g5_o5, u_p31_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6005207102808604)) u_p31_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g5_o5), .O6(u_p31_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h6005207102808604)) u_p31_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g5_o5), .o6(u_p31_g5_o6));
`endif
  wire u_p31_g6_o5, u_p31_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0380a85880154601)) u_p31_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g6_o5), .O6(u_p31_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0380a85880154601)) u_p31_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g6_o5), .o6(u_p31_g6_o6));
`endif
  wire u_p31_g7_o5, u_p31_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h111343a52c809440)) u_p31_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g7_o5), .O6(u_p31_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h111343a52c809440)) u_p31_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g7_o5), .o6(u_p31_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h1234e1e8ecc31c01)) u_p32_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g0_o5), .O6(u_p32_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h1234e1e8ecc31c01)) u_p32_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g0_o5), .o6(u_p32_g0_o6));
`endif
  wire u_p32_g1_o5, u_p32_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3a709929440f64d2)) u_p32_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g1_o5), .O6(u_p32_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h3a709929440f64d2)) u_p32_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g1_o5), .o6(u_p32_g1_o6));
`endif
  wire u_p32_g2_o5, u_p32_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h359d0aa08a60a557)) u_p32_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g2_o5), .O6(u_p32_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h359d0aa08a60a557)) u_p32_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g2_o5), .o6(u_p32_g2_o6));
`endif
  wire u_p32_g3_o5, u_p32_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hda8c9c6805436296)) u_p32_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g3_o5), .O6(u_p32_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hda8c9c6805436296)) u_p32_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g3_o5), .o6(u_p32_g3_o6));
`endif
  wire u_p32_g4_o5, u_p32_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he8e00360141f648f)) u_p32_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g4_o5), .O6(u_p32_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'he8e00360141f648f)) u_p32_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g4_o5), .o6(u_p32_g4_o6));
`endif
  wire u_p32_g5_o5, u_p32_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h38af444406500bb9)) u_p32_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g5_o5), .O6(u_p32_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h38af444406500bb9)) u_p32_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g5_o5), .o6(u_p32_g5_o6));
`endif
  wire u_p32_g6_o5, u_p32_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5ac99fcfa5342010)) u_p32_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g6_o5), .O6(u_p32_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h5ac99fcfa5342010)) u_p32_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g6_o5), .o6(u_p32_g6_o6));
`endif
  wire u_p32_g7_o5, u_p32_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h56bb02a428043859)) u_p32_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g7_o5), .O6(u_p32_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h56bb02a428043859)) u_p32_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g7_o5), .o6(u_p32_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'hed444f0e12b9b0f1)) u_p33_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g0_o5), .O6(u_p33_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hed444f0e12b9b0f1)) u_p33_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g0_o5), .o6(u_p33_g0_o6));
`endif
  wire u_p33_g1_o5, u_p33_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he40f205013f09f2d)) u_p33_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g1_o5), .O6(u_p33_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'he40f205013f09f2d)) u_p33_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g1_o5), .o6(u_p33_g1_o6));
`endif
  wire u_p33_g2_o5, u_p33_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8261c746251e28b8)) u_p33_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g2_o5), .O6(u_p33_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h8261c746251e28b8)) u_p33_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g2_o5), .o6(u_p33_g2_o6));
`endif
  wire u_p33_g3_o5, u_p33_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h813163377a849c48)) u_p33_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g3_o5), .O6(u_p33_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h813163377a849c48)) u_p33_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g3_o5), .o6(u_p33_g3_o6));
`endif
  wire u_p33_g4_o5, u_p33_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he9404b44149bb0bb)) u_p33_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g4_o5), .O6(u_p33_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'he9404b44149bb0bb)) u_p33_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g4_o5), .o6(u_p33_g4_o6));
`endif
  wire u_p33_g5_o5, u_p33_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he4afe042124017ad)) u_p33_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g5_o5), .O6(u_p33_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'he4afe042124017ad)) u_p33_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g5_o5), .o6(u_p33_g5_o6));
`endif
  wire u_p33_g6_o5, u_p33_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h434997c224306818)) u_p33_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g6_o5), .O6(u_p33_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h434997c224306818)) u_p33_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g6_o5), .o6(u_p33_g6_o6));
`endif
  wire u_p33_g7_o5, u_p33_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h907143172d0cbcc8)) u_p33_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g7_o5), .O6(u_p33_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h907143172d0cbcc8)) u_p33_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g7_o5), .o6(u_p33_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h1238b0e0ed420a05)) u_p34_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g0_o5), .O6(u_p34_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h1238b0e0ed420a05)) u_p34_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g0_o5), .o6(u_p34_g0_o6));
`endif
  wire u_p34_g1_o5, u_p34_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12349b24cd0a60d0)) u_p34_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g1_o5), .O6(u_p34_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h12349b24cd0a60d0)) u_p34_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g1_o5), .o6(u_p34_g1_o6));
`endif
  wire u_p34_g2_o5, u_p34_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h741e18a880614757)) u_p34_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g2_o5), .O6(u_p34_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h741e18a880614757)) u_p34_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g2_o5), .o6(u_p34_g2_o6));
`endif
  wire u_p34_g3_o5, u_p34_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h628c8ce885407217)) u_p34_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g3_o5), .O6(u_p34_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h628c8ce885407217)) u_p34_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g3_o5), .o6(u_p34_g3_o6));
`endif
  wire u_p34_g4_o5, u_p34_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha1024c0c0210a2e2)) u_p34_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g4_o5), .O6(u_p34_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'ha1024c0c0210a2e2)) u_p34_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g4_o5), .o6(u_p34_g4_o6));
`endif
  wire u_p34_g5_o5, u_p34_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hec02e0d213f4172d)) u_p34_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g5_o5), .O6(u_p34_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hec02e0d213f4172d)) u_p34_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g5_o5), .o6(u_p34_g5_o6));
`endif
  wire u_p34_g6_o5, u_p34_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h81656507748a18b8)) u_p34_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g6_o5), .O6(u_p34_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h81656507748a18b8)) u_p34_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g6_o5), .o6(u_p34_g6_o6));
`endif
  wire u_p34_g7_o5, u_p34_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h08406113628b98ec)) u_p34_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g7_o5), .O6(u_p34_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h08406113628b98ec)) u_p34_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g7_o5), .o6(u_p34_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'hed420f0412bdb0e0)) u_p35_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g0_o5), .O6(u_p35_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hed420f0412bdb0e0)) u_p35_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g0_o5), .o6(u_p35_g0_o6));
`endif
  wire u_p35_g1_o5, u_p35_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc009804013d01f2c)) u_p35_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g1_o5), .O6(u_p35_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hc009804013d01f2c)) u_p35_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g1_o5), .o6(u_p35_g1_o6));
`endif
  wire u_p35_g2_o5, u_p35_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8b41c745749e08b8)) u_p35_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g2_o5), .O6(u_p35_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h8b41c745749e08b8)) u_p35_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g2_o5), .o6(u_p35_g2_o6));
`endif
  wire u_p35_g3_o5, u_p35_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h05716317728c8ce8)) u_p35_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g3_o5), .O6(u_p35_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h05716317728c8ce8)) u_p35_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g3_o5), .o6(u_p35_g3_o6));
`endif
  wire u_p35_g4_o5, u_p35_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hfd830e5c025cc1a3)) u_p35_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g4_o5), .O6(u_p35_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'hfd830e5c025cc1a3)) u_p35_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g4_o5), .o6(u_p35_g4_o6));
`endif
  wire u_p35_g5_o5, u_p35_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hce0ee41011f10b29)) u_p35_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g5_o5), .O6(u_p35_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hce0ee41011f10b29)) u_p35_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g5_o5), .o6(u_p35_g5_o6));
`endif
  wire u_p35_g6_o5, u_p35_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8121454776da1838)) u_p35_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g6_o5), .O6(u_p35_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8121454776da1838)) u_p35_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g6_o5), .o6(u_p35_g6_o6));
`endif
  wire u_p35_g7_o5, u_p35_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8c606553629b9aac)) u_p35_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g7_o5), .O6(u_p35_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h8c606553629b9aac)) u_p35_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g7_o5), .o6(u_p35_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h12bcb0ea4d030b14)) u_p36_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g0_o5), .O6(u_p36_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h12bcb0ea4d030b14)) u_p36_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g0_o5), .o6(u_p36_g0_o6));
`endif
  wire u_p36_g1_o5, u_p36_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12541b29c508e042)) u_p36_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g1_o5), .O6(u_p36_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h12541b29c508e042)) u_p36_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g1_o5), .o6(u_p36_g1_o6));
`endif
  wire u_p36_g2_o5, u_p36_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h74ae18b88841e747)) u_p36_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g2_o5), .O6(u_p36_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h74ae18b88841e747)) u_p36_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g2_o5), .o6(u_p36_g2_o6));
`endif
  wire u_p36_g3_o5, u_p36_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h528888a82d637357)) u_p36_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g3_o5), .O6(u_p36_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h528888a82d637357)) u_p36_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g3_o5), .o6(u_p36_g3_o6));
`endif
  wire u_p36_g4_o5, u_p36_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02b8f0a3fd420f1c)) u_p36_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g4_o5), .O6(u_p36_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h02b8f0a3fd420f1c)) u_p36_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g4_o5), .o6(u_p36_g4_o6));
`endif
  wire u_p36_g5_o5, u_p36_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10f01b2dcc0be4d0)) u_p36_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g5_o5), .O6(u_p36_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h10f01b2dcc0be4d0)) u_p36_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g5_o5), .o6(u_p36_g5_o6));
`endif
  wire u_p36_g6_o5, u_p36_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7e9e183880216547)) u_p36_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g6_o5), .O6(u_p36_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h7e9e183880216547)) u_p36_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g6_o5), .o6(u_p36_g6_o6));
`endif
  wire u_p36_g7_o5, u_p36_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h609a98288d442717)) u_p36_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g7_o5), .O6(u_p36_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h609a98288d442717)) u_p36_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g7_o5), .o6(u_p36_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h30b894e009030304)) u_p37_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g0_o5), .O6(u_p37_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h30b894e009030304)) u_p37_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g0_o5), .o6(u_p37_g0_o6));
`endif
  wire u_p37_g1_o5, u_p37_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10040220e00b8000)) u_p37_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g1_o5), .O6(u_p37_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h10040220e00b8000)) u_p37_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g1_o5), .o6(u_p37_g1_o6));
`endif
  wire u_p37_g2_o5, u_p37_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h36ae38888101c300)) u_p37_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g2_o5), .O6(u_p37_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h36ae38888101c300)) u_p37_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g2_o5), .o6(u_p37_g2_o6));
`endif
  wire u_p37_g3_o5, u_p37_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h508808a88c655307)) u_p37_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g3_o5), .O6(u_p37_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h508808a88c655307)) u_p37_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g3_o5), .o6(u_p37_g3_o6));
`endif
  wire u_p37_g4_o5, u_p37_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h58b89ce3a0040304)) u_p37_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g4_o5), .O6(u_p37_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h58b89ce3a0040304)) u_p37_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g4_o5), .o6(u_p37_g4_o6));
`endif
  wire u_p37_g5_o5, u_p37_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1180553cac72aa42)) u_p37_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g5_o5), .O6(u_p37_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h1180553cac72aa42)) u_p37_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g5_o5), .o6(u_p37_g5_o6));
`endif
  wire u_p37_g6_o5, u_p37_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5a83c40c814033f2)) u_p37_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g6_o5), .O6(u_p37_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h5a83c40c814033f2)) u_p37_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g6_o5), .o6(u_p37_g6_o6));
`endif
  wire u_p37_g7_o5, u_p37_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h444694c080b06915)) u_p37_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g7_o5), .O6(u_p37_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h444694c080b06915)) u_p37_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g7_o5), .o6(u_p37_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'he9480d04063192f2)) u_p38_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g0_o5), .O6(u_p38_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'he9480d04063192f2)) u_p38_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g0_o5), .o6(u_p38_g0_o6));
`endif
  wire u_p38_g1_o5, u_p38_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he40b005012941f2d)) u_p38_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g1_o5), .O6(u_p38_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'he40b005012941f2d)) u_p38_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g1_o5), .o6(u_p38_g1_o6));
`endif
  wire u_p38_g2_o5, u_p38_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h832145443418281a)) u_p38_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g2_o5), .O6(u_p38_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h832145443418281a)) u_p38_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g2_o5), .o6(u_p38_g2_o6));
`endif
  wire u_p38_g3_o5, u_p38_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8950631772890848)) u_p38_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g3_o5), .O6(u_p38_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h8950631772890848)) u_p38_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g3_o5), .o6(u_p38_g3_o6));
`endif
  wire u_p38_g4_o5, u_p38_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2042090402809003)) u_p38_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g4_o5), .O6(u_p38_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h2042090402809003)) u_p38_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g4_o5), .o6(u_p38_g4_o6));
`endif
  wire u_p38_g5_o5, u_p38_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he0638050169c030b)) u_p38_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g5_o5), .O6(u_p38_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'he0638050169c030b)) u_p38_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g5_o5), .o6(u_p38_g5_o6));
`endif
  wire u_p38_g6_o5, u_p38_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha1040202586a086c)) u_p38_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g6_o5), .O6(u_p38_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'ha1040202586a086c)) u_p38_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g6_o5), .o6(u_p38_g6_o6));
`endif
  wire u_p38_g7_o5, u_p38_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0f445d3240220048)) u_p38_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g7_o5), .O6(u_p38_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0f445d3240220048)) u_p38_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g7_o5), .o6(u_p38_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h8289b0e049564f0b)) u_p39_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g0_o5), .O6(u_p39_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h8289b0e049564f0b)) u_p39_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g0_o5), .o6(u_p39_g0_o6));
`endif
  wire u_p39_g1_o5, u_p39_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1a349f25e04140c8)) u_p39_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g1_o5), .O6(u_p39_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h1a349f25e04140c8)) u_p39_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g1_o5), .o6(u_p39_g1_o6));
`endif
  wire u_p39_g2_o5, u_p39_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7d1e38a88261c442)) u_p39_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g2_o5), .O6(u_p39_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h7d1e38a88261c442)) u_p39_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g2_o5), .o6(u_p39_g2_o6));
`endif
  wire u_p39_g3_o5, u_p39_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h728808288d4055d7)) u_p39_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g3_o5), .O6(u_p39_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h728808288d4055d7)) u_p39_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g3_o5), .o6(u_p39_g3_o6));
`endif
  wire u_p39_g4_o5, u_p39_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h79420d4286257019)) u_p39_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g4_o5), .O6(u_p39_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h79420d4286257019)) u_p39_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g4_o5), .o6(u_p39_g4_o6));
`endif
  wire u_p39_g5_o5, u_p39_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha0a544d00f509a01)) u_p39_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g5_o5), .O6(u_p39_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'ha0a544d00f509a01)) u_p39_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g5_o5), .o6(u_p39_g5_o6));
`endif
  wire u_p39_g6_o5, u_p39_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a00c40614183ab0)) u_p39_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g6_o5), .O6(u_p39_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a00c40614183ab0)) u_p39_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g6_o5), .o6(u_p39_g6_o6));
`endif
  wire u_p39_g7_o5, u_p39_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1b511b9660ae2449)) u_p39_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g7_o5), .O6(u_p39_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h1b511b9660ae2449)) u_p39_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g7_o5), .o6(u_p39_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h00fe9c858300036a)) u_p40_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g0_o5), .O6(u_p40_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h00fe9c858300036a)) u_p40_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g0_o5), .o6(u_p40_g0_o6));
`endif
  wire u_p40_g1_o5, u_p40_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h524c00002c119360)) u_p40_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g1_o5), .O6(u_p40_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h524c00002c119360)) u_p40_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g1_o5), .o6(u_p40_g1_o6));
`endif
  wire u_p40_g2_o5, u_p40_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02024c3288542280)) u_p40_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g2_o5), .O6(u_p40_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h02024c3288542280)) u_p40_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g2_o5), .o6(u_p40_g2_o6));
`endif
  wire u_p40_g3_o5, u_p40_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0982a4c230715b29)) u_p40_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g3_o5), .O6(u_p40_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0982a4c230715b29)) u_p40_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g3_o5), .o6(u_p40_g3_o6));
`endif
  wire u_p40_g4_o5, u_p40_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0734c32ad84a1c05)) u_p40_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g4_o5), .O6(u_p40_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0734c32ad84a1c05)) u_p40_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g4_o5), .o6(u_p40_g4_o6));
`endif
  wire u_p40_g5_o5, u_p40_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20d09b09c60a4492)) u_p40_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g5_o5), .O6(u_p40_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h20d09b09c60a4492)) u_p40_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g5_o5), .o6(u_p40_g5_o6));
`endif
  wire u_p40_g6_o5, u_p40_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h74900a200101c40e)) u_p40_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g6_o5), .O6(u_p40_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h74900a200101c40e)) u_p40_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g6_o5), .o6(u_p40_g6_o6));
`endif
  wire u_p40_g7_o5, u_p40_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf2b88aa80c446556)) u_p40_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g7_o5), .O6(u_p40_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'hf2b88aa80c446556)) u_p40_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g7_o5), .o6(u_p40_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h110205048484d062)) u_p41_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g0_o5), .O6(u_p41_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h110205048484d062)) u_p41_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g0_o5), .o6(u_p41_g0_o6));
`endif
  wire u_p41_g1_o5, u_p41_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc922800110846e40)) u_p41_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g1_o5), .O6(u_p41_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hc922800110846e40)) u_p41_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g1_o5), .o6(u_p41_g1_o6));
`endif
  wire u_p41_g2_o5, u_p41_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8001420812003846)) u_p41_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g2_o5), .O6(u_p41_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h8001420812003846)) u_p41_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g2_o5), .o6(u_p41_g2_o6));
`endif
  wire u_p41_g3_o5, u_p41_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a00900910010a10)) u_p41_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g3_o5), .O6(u_p41_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a00900910010a10)) u_p41_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g3_o5), .o6(u_p41_g3_o6));
`endif
  wire u_p41_g4_o5, u_p41_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h68420f42823df001)) u_p41_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g4_o5), .O6(u_p41_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h68420f42823df001)) u_p41_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g4_o5), .o6(u_p41_g4_o6));
`endif
  wire u_p41_g5_o5, u_p41_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4b61641000901225)) u_p41_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g5_o5), .O6(u_p41_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h4b61641000901225)) u_p41_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g5_o5), .o6(u_p41_g5_o6));
`endif
  wire u_p41_g6_o5, u_p41_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8201c447751e19b8)) u_p41_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g6_o5), .O6(u_p41_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8201c447751e19b8)) u_p41_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g6_o5), .o6(u_p41_g6_o6));
`endif
  wire u_p41_g7_o5, u_p41_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0f45d51170aa2808)) u_p41_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g7_o5), .O6(u_p41_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0f45d51170aa2808)) u_p41_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g7_o5), .o6(u_p41_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'he41204051204b062)) u_p42_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g0_o5), .O6(u_p42_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'he41204051204b062)) u_p42_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g0_o5), .o6(u_p42_g0_o6));
`endif
  wire u_p42_g1_o5, u_p42_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc22a800408146f30)) u_p42_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g1_o5), .O6(u_p42_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hc22a800408146f30)) u_p42_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g1_o5), .o6(u_p42_g1_o6));
`endif
  wire u_p42_g2_o5, u_p42_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000d503357e0088)) u_p42_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g2_o5), .O6(u_p42_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000d503357e0088)) u_p42_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g2_o5), .o6(u_p42_g2_o6));
`endif
  wire u_p42_g3_o5, u_p42_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0d22724772808808)) u_p42_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g3_o5), .O6(u_p42_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0d22724772808808)) u_p42_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g3_o5), .o6(u_p42_g3_o6));
`endif
  wire u_p42_g4_o5, u_p42_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8229500519560f2a)) u_p42_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g4_o5), .O6(u_p42_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h8229500519560f2a)) u_p42_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g4_o5), .o6(u_p42_g4_o6));
`endif
  wire u_p42_g5_o5, u_p42_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h049e0a03e9214418)) u_p42_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g5_o5), .O6(u_p42_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h049e0a03e9214418)) u_p42_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g5_o5), .o6(u_p42_g5_o6));
`endif
  wire u_p42_g6_o5, u_p42_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h453c393880410600)) u_p42_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g6_o5), .O6(u_p42_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h453c393880410600)) u_p42_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g6_o5), .o6(u_p42_g6_o6));
`endif
  wire u_p42_g7_o5, u_p42_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h602a200883059530)) u_p42_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g7_o5), .O6(u_p42_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h602a200883059530)) u_p42_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g7_o5), .o6(u_p42_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0500000702248060)) u_p43_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g0_o5), .O6(u_p43_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0500000702248060)) u_p43_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g0_o5), .o6(u_p43_g0_o6));
`endif
  wire u_p43_g1_o5, u_p43_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8003000919842f30)) u_p43_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g1_o5), .O6(u_p43_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h8003000919842f30)) u_p43_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g1_o5), .o6(u_p43_g1_o6));
`endif
  wire u_p43_g2_o5, u_p43_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0800c101766630ca)) u_p43_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g2_o5), .O6(u_p43_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0800c101766630ca)) u_p43_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g2_o5), .o6(u_p43_g2_o6));
`endif
  wire u_p43_g3_o5, u_p43_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0860520792800810)) u_p43_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g3_o5), .O6(u_p43_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0860520792800810)) u_p43_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g3_o5), .o6(u_p43_g3_o6));
`endif
  wire u_p43_g4_o5, u_p43_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12acb0e8a1020015)) u_p43_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g4_o5), .O6(u_p43_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h12acb0e8a1020015)) u_p43_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g4_o5), .o6(u_p43_g4_o6));
`endif
  wire u_p43_g5_o5, u_p43_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h13001d1cc40e6082)) u_p43_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g5_o5), .O6(u_p43_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h13001d1cc40e6082)) u_p43_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g5_o5), .o6(u_p43_g5_o6));
`endif
  wire u_p43_g6_o5, u_p43_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h508a02c88160c117)) u_p43_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g6_o5), .O6(u_p43_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h508a02c88160c117)) u_p43_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g6_o5), .o6(u_p43_g6_o6));
`endif
  wire u_p43_g7_o5, u_p43_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd28c8ca00d416217)) u_p43_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g7_o5), .O6(u_p43_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'hd28c8ca00d416217)) u_p43_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g7_o5), .o6(u_p43_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'ha480906019004d0e)) u_p44_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g0_o5), .O6(u_p44_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha480906019004d0e)) u_p44_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g0_o5), .o6(u_p44_g0_o6));
`endif
  wire u_p44_g1_o5, u_p44_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h18b42a2262415018)) u_p44_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g1_o5), .O6(u_p44_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h18b42a2262415018)) u_p44_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g1_o5), .o6(u_p44_g1_o6));
`endif
  wire u_p44_g2_o5, u_p44_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c44bd2a80a14004)) u_p44_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g2_o5), .O6(u_p44_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c44bd2a80a14004)) u_p44_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g2_o5), .o6(u_p44_g2_o6));
`endif
  wire u_p44_g3_o5, u_p44_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h40a22800884816b1)) u_p44_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g3_o5), .O6(u_p44_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h40a22800884816b1)) u_p44_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g3_o5), .o6(u_p44_g3_o6));
`endif
  wire u_p44_g4_o5, u_p44_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h009402a0d8480d45)) u_p44_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g4_o5), .O6(u_p44_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h009402a0d8480d45)) u_p44_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g4_o5), .o6(u_p44_g4_o6));
`endif
  wire u_p44_g5_o5, u_p44_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2f00130980014410)) u_p44_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g5_o5), .O6(u_p44_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h2f00130980014410)) u_p44_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g5_o5), .o6(u_p44_g5_o6));
`endif
  wire u_p44_g6_o5, u_p44_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10c81a6000000004)) u_p44_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g6_o5), .O6(u_p44_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h10c81a6000000004)) u_p44_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g6_o5), .o6(u_p44_g6_o6));
`endif
  wire u_p44_g7_o5, u_p44_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00aa000808403650)) u_p44_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g7_o5), .O6(u_p44_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h00aa000808403650)) u_p44_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g7_o5), .o6(u_p44_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h1a25e262e0820005)) u_p45_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g0_o5), .O6(u_p45_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h1a25e262e0820005)) u_p45_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g0_o5), .o6(u_p45_g0_o6));
`endif
  wire u_p45_g1_o5, u_p45_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h29504c30808800c6)) u_p45_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g1_o5), .O6(u_p45_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h29504c30808800c6)) u_p45_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g1_o5), .o6(u_p45_g1_o6));
`endif
  wire u_p45_g2_o5, u_p45_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha11902d00800dd02)) u_p45_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g2_o5), .O6(u_p45_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'ha11902d00800dd02)) u_p45_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g2_o5), .o6(u_p45_g2_o6));
`endif
  wire u_p45_g3_o5, u_p45_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h128818380d626246)) u_p45_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g3_o5), .O6(u_p45_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h128818380d626246)) u_p45_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g3_o5), .o6(u_p45_g3_o6));
`endif
  wire u_p45_g4_o5, u_p45_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h71420d400235a081)) u_p45_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g4_o5), .O6(u_p45_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h71420d400235a081)) u_p45_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g4_o5), .o6(u_p45_g4_o6));
`endif
  wire u_p45_g5_o5, u_p45_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8001e4100098110d)) u_p45_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g5_o5), .O6(u_p45_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h8001e4100098110d)) u_p45_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g5_o5), .o6(u_p45_g5_o6));
`endif
  wire u_p45_g6_o5, u_p45_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8000040255181a28)) u_p45_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g6_o5), .O6(u_p45_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8000040255181a28)) u_p45_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g6_o5), .o6(u_p45_g6_o6));
`endif
  wire u_p45_g7_o5, u_p45_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0d410c1040aa0028)) u_p45_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g7_o5), .O6(u_p45_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0d410c1040aa0028)) u_p45_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g7_o5), .o6(u_p45_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0204d26231820504)) u_p46_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g0_o5), .O6(u_p46_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0204d26231820504)) u_p46_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g0_o5), .o6(u_p46_g0_o6));
`endif
  wire u_p46_g1_o5, u_p46_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h18042f20800b0080)) u_p46_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g1_o5), .O6(u_p46_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h18042f20800b0080)) u_p46_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g1_o5), .o6(u_p46_g1_o6));
`endif
  wire u_p46_g2_o5, u_p46_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h255920024020c800)) u_p46_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g2_o5), .O6(u_p46_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h255920024020c800)) u_p46_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g2_o5), .o6(u_p46_g2_o6));
`endif
  wire u_p46_g3_o5, u_p46_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02a20008c8503687)) u_p46_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g3_o5), .O6(u_p46_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h02a20008c8503687)) u_p46_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g3_o5), .o6(u_p46_g3_o6));
`endif
  wire u_p46_g4_o5, u_p46_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h190a0c0402a4c260)) u_p46_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g4_o5), .O6(u_p46_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h190a0c0402a4c260)) u_p46_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g4_o5), .o6(u_p46_g4_o6));
`endif
  wire u_p46_g5_o5, u_p46_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h802144500a140a01)) u_p46_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g5_o5), .O6(u_p46_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h802144500a140a01)) u_p46_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g5_o5), .o6(u_p46_g5_o6));
`endif
  wire u_p46_g6_o5, u_p46_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8000440204282990)) u_p46_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g6_o5), .O6(u_p46_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8000440204282990)) u_p46_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g6_o5), .o6(u_p46_g6_o6));
`endif
  wire u_p46_g7_o5, u_p46_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0840361000a80800)) u_p46_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g7_o5), .O6(u_p46_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0840361000a80800)) u_p46_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g7_o5), .o6(u_p46_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h1880b0e241124c14)) u_p47_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g0_o5), .O6(u_p47_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h1880b0e241124c14)) u_p47_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g0_o5), .o6(u_p47_g0_o6));
`endif
  wire u_p47_g1_o5, u_p47_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h11140c31c2088000)) u_p47_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g1_o5), .O6(u_p47_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h11140c31c2088000)) u_p47_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g1_o5), .o6(u_p47_g1_o6));
`endif
  wire u_p47_g2_o5, u_p47_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h137c20bc8000c700)) u_p47_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g2_o5), .O6(u_p47_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h137c20bc8000c700)) u_p47_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g2_o5), .o6(u_p47_g2_o6));
`endif
  wire u_p47_g3_o5, u_p47_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h528428088d2256c7)) u_p47_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g3_o5), .O6(u_p47_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h528428088d2256c7)) u_p47_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g3_o5), .o6(u_p47_g3_o6));
`endif
  wire u_p47_g4_o5, u_p47_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h59480c4c02008222)) u_p47_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g4_o5), .O6(u_p47_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h59480c4c02008222)) u_p47_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g4_o5), .o6(u_p47_g4_o6));
`endif
  wire u_p47_g5_o5, u_p47_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc001449006528b05)) u_p47_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g5_o5), .O6(u_p47_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hc001449006528b05)) u_p47_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g5_o5), .o6(u_p47_g5_o6));
`endif
  wire u_p47_g6_o5, u_p47_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0020442604900a18)) u_p47_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g6_o5), .O6(u_p47_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0020442604900a18)) u_p47_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g6_o5), .o6(u_p47_g6_o6));
`endif
  wire u_p47_g7_o5, u_p47_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h98402710000a0000)) u_p47_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g7_o5), .O6(u_p47_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h98402710000a0000)) u_p47_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g7_o5), .o6(u_p47_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h1211b0f3e9440f04)) u_p48_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g0_o5), .O6(u_p48_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h1211b0f3e9440f04)) u_p48_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g0_o5), .o6(u_p48_g0_o6));
`endif
  wire u_p48_g1_o5, u_p48_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5390152ea4664050)) u_p48_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g1_o5), .O6(u_p48_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h5390152ea4664050)) u_p48_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g1_o5), .o6(u_p48_g1_o6));
`endif
  wire u_p48_g2_o5, u_p48_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6c1e20bc81618742)) u_p48_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g2_o5), .O6(u_p48_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h6c1e20bc81618742)) u_p48_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g2_o5), .o6(u_p48_g2_o6));
`endif
  wire u_p48_g3_o5, u_p48_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6acc04c891207117)) u_p48_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g3_o5), .O6(u_p48_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h6acc04c891207117)) u_p48_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g3_o5), .o6(u_p48_g3_o6));
`endif
  wire u_p48_g4_o5, u_p48_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h68b010f2044f4c0c)) u_p48_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g4_o5), .O6(u_p48_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h68b010f2044f4c0c)) u_p48_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g4_o5), .o6(u_p48_g4_o6));
`endif
  wire u_p48_g5_o5, u_p48_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12ac553bed528040)) u_p48_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g5_o5), .O6(u_p48_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h12ac553bed528040)) u_p48_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g5_o5), .o6(u_p48_g5_o6));
`endif
  wire u_p48_g6_o5, u_p48_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7ec88859811442a0)) u_p48_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g6_o5), .O6(u_p48_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h7ec88859811442a0)) u_p48_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g6_o5), .o6(u_p48_g6_o6));
`endif
  wire u_p48_g7_o5, u_p48_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h57b3d28ca8442511)) u_p48_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g7_o5), .O6(u_p48_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h57b3d28ca8442511)) u_p48_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g7_o5), .o6(u_p48_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'ha9420f00109890f3)) u_p49_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g0_o5), .O6(u_p49_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha9420f00109890f3)) u_p49_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g0_o5), .o6(u_p49_g0_o6));
`endif
  wire u_p49_g1_o5, u_p49_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he802005016d41f27)) u_p49_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g1_o5), .O6(u_p49_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'he802005016d41f27)) u_p49_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g1_o5), .o6(u_p49_g1_o6));
`endif
  wire u_p49_g2_o5, u_p49_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8341c746340e3838)) u_p49_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g2_o5), .O6(u_p49_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h8341c746340e3838)) u_p49_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g2_o5), .o6(u_p49_g2_o6));
`endif
  wire u_p49_g3_o5, u_p49_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h95717117688c8ce8)) u_p49_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g3_o5), .O6(u_p49_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h95717117688c8ce8)) u_p49_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g3_o5), .o6(u_p49_g3_o6));
`endif
  wire u_p49_g4_o5, u_p49_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h22506981458b0410)) u_p49_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g4_o5), .O6(u_p49_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h22506981458b0410)) u_p49_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g4_o5), .o6(u_p49_g4_o6));
`endif
  wire u_p49_g5_o5, u_p49_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he1f519600e086616)) u_p49_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g5_o5), .O6(u_p49_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'he1f519600e086616)) u_p49_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g5_o5), .o6(u_p49_g5_o6));
`endif
  wire u_p49_g6_o5, u_p49_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h771a103a88616d41)) u_p49_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g6_o5), .O6(u_p49_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h771a103a88616d41)) u_p49_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g6_o5), .o6(u_p49_g6_o6));
`endif
  wire u_p49_g7_o5, u_p49_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4a80922d15112502)) u_p49_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g7_o5), .O6(u_p49_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h4a80922d15112502)) u_p49_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g7_o5), .o6(u_p49_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'ha9424f0c16a9b0f2)) u_p50_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g0_o5), .O6(u_p50_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha9424f0c16a9b0f2)) u_p50_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g0_o5), .o6(u_p50_g0_o6));
`endif
  wire u_p50_g1_o5, u_p50_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he42b604013d49f2d)) u_p50_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g1_o5), .O6(u_p50_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'he42b604013d49f2d)) u_p50_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g1_o5), .o6(u_p50_g1_o6));
`endif
  wire u_p50_g2_o5, u_p50_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8220d5463d1c08b9)) u_p50_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g2_o5), .O6(u_p50_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h8220d5463d1c08b9)) u_p50_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g2_o5), .o6(u_p50_g2_o6));
`endif
  wire u_p50_g3_o5, u_p50_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8d53631772a09868)) u_p50_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g3_o5), .O6(u_p50_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h8d53631772a09868)) u_p50_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g3_o5), .o6(u_p50_g3_o6));
`endif
  wire u_p50_g4_o5, u_p50_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hcd022e9c22789122)) u_p50_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g4_o5), .O6(u_p50_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'hcd022e9c22789122)) u_p50_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g4_o5), .o6(u_p50_g4_o6));
`endif
  wire u_p50_g5_o5, u_p50_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hee0ad41011f40b2d)) u_p50_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g5_o5), .O6(u_p50_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hee0ad41011f40b2d)) u_p50_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g5_o5), .o6(u_p50_g5_o6));
`endif
  wire u_p50_g6_o5, u_p50_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h812145467ede98b8)) u_p50_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g6_o5), .O6(u_p50_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h812145467ede98b8)) u_p50_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g6_o5), .o6(u_p50_g6_o6));
`endif
  wire u_p50_g7_o5, u_p50_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8d64655370929888)) u_p50_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g7_o5), .O6(u_p50_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h8d64655370929888)) u_p50_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g7_o5), .o6(u_p50_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h12a9b0f269424d0c)) u_p51_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g0_o5), .O6(u_p51_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h12a9b0f269424d0c)) u_p51_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g0_o5), .o6(u_p51_g0_o6));
`endif
  wire u_p51_g1_o5, u_p51_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12549f29ed0b4040)) u_p51_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g1_o5), .O6(u_p51_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h12549f29ed0b4040)) u_p51_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g1_o5), .o6(u_p51_g1_o6));
`endif
  wire u_p51_g2_o5, u_p51_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7d1c08a982415546)) u_p51_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g2_o5), .O6(u_p51_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h7d1c08a982415546)) u_p51_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g2_o5), .o6(u_p51_g2_o6));
`endif
  wire u_p51_g3_o5, u_p51_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h52a888c88d537317)) u_p51_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g3_o5), .O6(u_p51_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h52a888c88d537317)) u_p51_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g3_o5), .o6(u_p51_g3_o6));
`endif
  wire u_p51_g4_o5, u_p51_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h28400360913ff49d)) u_p51_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g4_o5), .O6(u_p51_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h28400360913ff49d)) u_p51_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g4_o5), .o6(u_p51_g4_o6));
`endif
  wire u_p51_g5_o5, u_p51_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha1a5e14052520224)) u_p51_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g5_o5), .O6(u_p51_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'ha1a5e14052520224)) u_p51_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g5_o5), .o6(u_p51_g5_o6));
`endif
  wire u_p51_g6_o5, u_p51_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h42c093c005334018)) u_p51_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g6_o5), .O6(u_p51_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h42c093c005334018)) u_p51_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g6_o5), .o6(u_p51_g6_o6));
`endif
  wire u_p51_g7_o5, u_p51_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1b310334e00c24c8)) u_p51_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g7_o5), .O6(u_p51_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h1b310334e00c24c8)) u_p51_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g7_o5), .o6(u_p51_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'ha9400d0416a990f0)) u_p52_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g0_o5), .O6(u_p52_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha9400d0416a990f0)) u_p52_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g0_o5), .o6(u_p52_g0_o6));
`endif
  wire u_p52_g1_o5, u_p52_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hed0b404012949726)) u_p52_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g1_o5), .O6(u_p52_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hed0b404012949726)) u_p52_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g1_o5), .o6(u_p52_g1_o6));
`endif
  wire u_p52_g2_o5, u_p52_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8361c7447c1e1829)) u_p52_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g2_o5), .O6(u_p52_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h8361c7447c1e1829)) u_p52_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g2_o5), .o6(u_p52_g2_o6));
`endif
  wire u_p52_g3_o5, u_p52_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0851631762888cc8)) u_p52_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g3_o5), .O6(u_p52_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0851631762888cc8)) u_p52_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g3_o5), .o6(u_p52_g3_o6));
`endif
  wire u_p52_g4_o5, u_p52_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd94a3c9d22100322)) u_p52_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g4_o5), .O6(u_p52_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'hd94a3c9d22100322)) u_p52_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g4_o5), .o6(u_p52_g4_o6));
`endif
  wire u_p52_g5_o5, u_p52_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hee0a449011e5ab0d)) u_p52_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g5_o5), .O6(u_p52_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hee0a449011e5ab0d)) u_p52_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g5_o5), .o6(u_p52_g5_o6));
`endif
  wire u_p52_g6_o5, u_p52_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h012564c67cda9a31)) u_p52_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g6_o5), .O6(u_p52_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h012564c67cda9a31)) u_p52_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g6_o5), .o6(u_p52_g6_o6));
`endif
  wire u_p52_g7_o5, u_p52_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8c4c255372b39a2c)) u_p52_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g7_o5), .O6(u_p52_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h8c4c255372b39a2c)) u_p52_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g7_o5), .o6(u_p52_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h69524d869089b060)) u_p53_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g0_o5), .O6(u_p53_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h69524d869089b060)) u_p53_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g0_o5), .o6(u_p53_g0_o6));
`endif
  wire u_p53_g1_o5, u_p53_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h830000c018348f24)) u_p53_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g1_o5), .O6(u_p53_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h830000c018348f24)) u_p53_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g1_o5), .o6(u_p53_g1_o6));
`endif
  wire u_p53_g2_o5, u_p53_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h80a1c3546f1e38aa)) u_p53_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g2_o5), .O6(u_p53_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h80a1c3546f1e38aa)) u_p53_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g2_o5), .o6(u_p53_g2_o6));
`endif
  wire u_p53_g3_o5, u_p53_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0843535740880828)) u_p53_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g3_o5), .O6(u_p53_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0843535740880828)) u_p53_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g3_o5), .o6(u_p53_g3_o6));
`endif
  wire u_p53_g4_o5, u_p53_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h801df00d68400e02)) u_p53_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g4_o5), .O6(u_p53_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h801df00d68400e02)) u_p53_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g4_o5), .o6(u_p53_g4_o6));
`endif
  wire u_p53_g5_o5, u_p53_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h50500a002829c440)) u_p53_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g5_o5), .O6(u_p53_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h50500a002829c440)) u_p53_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g5_o5), .o6(u_p53_g5_o6));
`endif
  wire u_p53_g6_o5, u_p53_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h25161130886186c6)) u_p53_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g6_o5), .O6(u_p53_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h25161130886186c6)) u_p53_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g6_o5), .o6(u_p53_g6_o6));
`endif
  wire u_p53_g7_o5, u_p53_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha08c200813518347)) u_p53_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g7_o5), .O6(u_p53_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'ha08c200813518347)) u_p53_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g7_o5), .o6(u_p53_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h4d03021122bcf4c2)) u_p54_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g0_o5), .O6(u_p54_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h4d03021122bcf4c2)) u_p54_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g0_o5), .o6(u_p54_g0_o6));
`endif
  wire u_p54_g1_o5, u_p54_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8280b4c410140839)) u_p54_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g1_o5), .O6(u_p54_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h8280b4c410140839)) u_p54_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g1_o5), .o6(u_p54_g1_o6));
`endif
  wire u_p54_g2_o5, u_p54_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8c40870773ae18a0)) u_p54_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g2_o5), .O6(u_p54_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h8c40870773ae18a0)) u_p54_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g2_o5), .o6(u_p54_g2_o6));
`endif
  wire u_p54_g3_o5, u_p54_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2d635653129888a0)) u_p54_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g3_o5), .O6(u_p54_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h2d635653129888a0)) u_p54_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g3_o5), .o6(u_p54_g3_o6));
`endif
  wire u_p54_g4_o5, u_p54_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h023df0a9e9420f50)) u_p54_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g4_o5), .O6(u_p54_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h023df0a9e9420f50)) u_p54_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g4_o5), .o6(u_p54_g4_o6));
`endif
  wire u_p54_g5_o5, u_p54_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10d01b2dac2d64d0)) u_p54_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g5_o5), .O6(u_p54_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h10d01b2dac2d64d0)) u_p54_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g5_o5), .o6(u_p54_g5_o6));
`endif
  wire u_p54_g6_o5, u_p54_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h759e18b88a41e747)) u_p54_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g6_o5), .O6(u_p54_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h759e18b88a41e747)) u_p54_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g6_o5), .o6(u_p54_g6_o6));
`endif
  wire u_p54_g7_o5, u_p54_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h688a98c815714717)) u_p54_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g7_o5), .O6(u_p54_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h688a98c815714717)) u_p54_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g7_o5), .o6(u_p54_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h1294b0e0cd020c15)) u_p55_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g0_o5), .O6(u_p55_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h1294b0e0cd020c15)) u_p55_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g0_o5), .o6(u_p55_g0_o6));
`endif
  wire u_p55_g1_o5, u_p55_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1b101d38c00c80c0)) u_p55_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g1_o5), .O6(u_p55_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h1b101d38c00c80c0)) u_p55_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g1_o5), .o6(u_p55_g1_o6));
`endif
  wire u_p55_g2_o5, u_p55_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h779e28288821c743)) u_p55_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g2_o5), .O6(u_p55_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h779e28288821c743)) u_p55_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g2_o5), .o6(u_p55_g2_o6));
`endif
  wire u_p55_g3_o5, u_p55_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h528c08280d626357)) u_p55_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g3_o5), .O6(u_p55_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h528c08280d626357)) u_p55_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g3_o5), .o6(u_p55_g3_o6));
`endif
  wire u_p55_g4_o5, u_p55_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h22b00362dc0b1c1d)) u_p55_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g4_o5), .O6(u_p55_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h22b00362dc0b1c1d)) u_p55_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g4_o5), .o6(u_p55_g4_o6));
`endif
  wire u_p55_g5_o5, u_p55_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10e59b09c70a4490)) u_p55_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g5_o5), .O6(u_p55_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h10e59b09c70a4490)) u_p55_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g5_o5), .o6(u_p55_g5_o6));
`endif
  wire u_p55_g6_o5, u_p55_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7edc1a9001216446)) u_p55_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g6_o5), .O6(u_p55_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h7edc1a9001216446)) u_p55_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g6_o5), .o6(u_p55_g6_o6));
`endif
  wire u_p55_g7_o5, u_p55_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h32b198288c442553)) u_p55_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g7_o5), .O6(u_p55_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h32b198288c442553)) u_p55_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g7_o5), .o6(u_p55_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h25080027086598c0)) u_p56_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g0_o5), .O6(u_p56_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h25080027086598c0)) u_p56_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g0_o5), .o6(u_p56_g0_o6));
`endif
  wire u_p56_g1_o5, u_p56_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h906080004b006510)) u_p56_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g1_o5), .O6(u_p56_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h906080004b006510)) u_p56_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g1_o5), .o6(u_p56_g1_o6));
`endif
  wire u_p56_g2_o5, u_p56_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0880c901000f20c8)) u_p56_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g2_o5), .O6(u_p56_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0880c901000f20c8)) u_p56_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g2_o5), .o6(u_p56_g2_o6));
`endif
  wire u_p56_g3_o5, u_p56_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc8234a87120c0000)) u_p56_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g3_o5), .O6(u_p56_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hc8234a87120c0000)) u_p56_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g3_o5), .o6(u_p56_g3_o6));
`endif
  wire u_p56_g4_o5, u_p56_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0824280804080062)) u_p56_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g4_o5), .O6(u_p56_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0824280804080062)) u_p56_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g4_o5), .o6(u_p56_g4_o6));
`endif
  wire u_p56_g5_o5, u_p56_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0d08184080342530)) u_p56_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g5_o5), .O6(u_p56_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0d08184080342530)) u_p56_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g5_o5), .o6(u_p56_g5_o6));
`endif
  wire u_p56_g6_o5, u_p56_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha000026008008804)) u_p56_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g6_o5), .O6(u_p56_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'ha000026008008804)) u_p56_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g6_o5), .o6(u_p56_g6_o6));
`endif
  wire u_p56_g7_o5, u_p56_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0008001209410a00)) u_p56_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g7_o5), .O6(u_p56_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0008001209410a00)) u_p56_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g7_o5), .o6(u_p56_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'hc0808261104e0d04)) u_p57_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g0_o5), .O6(u_p57_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hc0808261104e0d04)) u_p57_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g0_o5), .o6(u_p57_g0_o6));
`endif
  wire u_p57_g1_o5, u_p57_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10a40221c80b411c)) u_p57_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g1_o5), .O6(u_p57_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h10a40221c80b411c)) u_p57_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g1_o5), .o6(u_p57_g1_o6));
`endif
  wire u_p57_g2_o5, u_p57_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0cc0281a402ec080)) u_p57_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g2_o5), .O6(u_p57_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0cc0281a402ec080)) u_p57_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g2_o5), .o6(u_p57_g2_o6));
`endif
  wire u_p57_g3_o5, u_p57_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h70a30b088a5414d0)) u_p57_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g3_o5), .O6(u_p57_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h70a30b088a5414d0)) u_p57_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g3_o5), .o6(u_p57_g3_o6));
`endif
  wire u_p57_g4_o5, u_p57_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he100000500a480aa)) u_p57_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g4_o5), .O6(u_p57_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'he100000500a480aa)) u_p57_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g4_o5), .o6(u_p57_g4_o6));
`endif
  wire u_p57_g5_o5, u_p57_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he006c0c01b001131)) u_p57_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g5_o5), .O6(u_p57_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'he006c0c01b001131)) u_p57_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g5_o5), .o6(u_p57_g5_o6));
`endif
  wire u_p57_g6_o5, u_p57_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000c10600500288)) u_p57_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g6_o5), .O6(u_p57_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000c10600500288)) u_p57_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g6_o5), .o6(u_p57_g6_o6));
`endif
  wire u_p57_g7_o5, u_p57_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c600217700c8428)) u_p57_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g7_o5), .O6(u_p57_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c600217700c8428)) u_p57_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g7_o5), .o6(u_p57_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'hc10208050224b060)) u_p58_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g0_o5), .O6(u_p58_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hc10208050224b060)) u_p58_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g0_o5), .o6(u_p58_g0_o6));
`endif
  wire u_p58_g1_o5, u_p58_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h808900c439140f30)) u_p58_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g1_o5), .O6(u_p58_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h808900c439140f30)) u_p58_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g1_o5), .o6(u_p58_g1_o6));
`endif
  wire u_p58_g2_o5, u_p58_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8800c501050e2888)) u_p58_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g2_o5), .O6(u_p58_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h8800c501050e2888)) u_p58_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g2_o5), .o6(u_p58_g2_o6));
`endif
  wire u_p58_g3_o5, u_p58_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8d61775752880820)) u_p58_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g3_o5), .O6(u_p58_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h8d61775752880820)) u_p58_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g3_o5), .o6(u_p58_g3_o6));
`endif
  wire u_p58_g4_o5, u_p58_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h79c20d000235d003)) u_p58_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g4_o5), .O6(u_p58_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h79c20d000235d003)) u_p58_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g4_o5), .o6(u_p58_g4_o6));
`endif
  wire u_p58_g5_o5, u_p58_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc023445006900a01)) u_p58_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g5_o5), .O6(u_p58_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hc023445006900a01)) u_p58_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g5_o5), .o6(u_p58_g5_o6));
`endif
  wire u_p58_g6_o5, u_p58_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02c0c4065c100b28)) u_p58_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g6_o5), .O6(u_p58_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h02c0c4065c100b28)) u_p58_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g6_o5), .o6(u_p58_g6_o6));
`endif
  wire u_p58_g7_o5, u_p58_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8d55151610aa0088)) u_p58_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g7_o5), .O6(u_p58_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h8d55151610aa0088)) u_p58_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g7_o5), .o6(u_p58_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0204106029da0c87)) u_p59_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g0_o5), .O6(u_p59_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0204106029da0c87)) u_p59_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g0_o5), .o6(u_p59_g0_o6));
`endif
  wire u_p59_g1_o5, u_p59_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0830a621c20b0080)) u_p59_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g1_o5), .O6(u_p59_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0830a621c20b0080)) u_p59_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g1_o5), .o6(u_p59_g1_o6));
`endif
  wire u_p59_g2_o5, u_p59_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c5c221a42204400)) u_p59_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g2_o5), .O6(u_p59_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c5c221a42204400)) u_p59_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g2_o5), .o6(u_p59_g2_o6));
`endif
  wire u_p59_g3_o5, u_p59_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h70a40008885274d6)) u_p59_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g3_o5), .O6(u_p59_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h70a40008885274d6)) u_p59_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g3_o5), .o6(u_p59_g3_o6));
`endif
  wire u_p59_g4_o5, u_p59_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5c020c150234e2ca)) u_p59_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g4_o5), .O6(u_p59_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h5c020c150234e2ca)) u_p59_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g4_o5), .o6(u_p59_g4_o6));
`endif
  wire u_p59_g5_o5, u_p59_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1508e4a628040908)) u_p59_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g5_o5), .O6(u_p59_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h1508e4a628040908)) u_p59_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g5_o5), .o6(u_p59_g5_o6));
`endif
  wire u_p59_g6_o5, u_p59_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8800801f728e1be0)) u_p59_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g6_o5), .O6(u_p59_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8800801f728e1be0)) u_p59_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g6_o5), .o6(u_p59_g6_o6));
`endif
  wire u_p59_g7_o5, u_p59_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0d007452d0b80920)) u_p59_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g7_o5), .O6(u_p59_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0d007452d0b80920)) u_p59_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g7_o5), .o6(u_p59_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'he902091510a492e0)) u_p60_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g0_o5), .O6(u_p60_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'he902091510a492e0)) u_p60_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g0_o5), .o6(u_p60_g0_o6));
`endif
  wire u_p60_g1_o5, u_p60_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h800b00c519340f30)) u_p60_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g1_o5), .O6(u_p60_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h800b00c519340f30)) u_p60_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g1_o5), .o6(u_p60_g1_o6));
`endif
  wire u_p60_g2_o5, u_p60_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0020c50135932808)) u_p60_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g2_o5), .O6(u_p60_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0020c50135932808)) u_p60_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g2_o5), .o6(u_p60_g2_o6));
`endif
  wire u_p60_g3_o5, u_p60_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8c7373d752808808)) u_p60_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g3_o5), .O6(u_p60_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h8c7373d752808808)) u_p60_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g3_o5), .o6(u_p60_g3_o6));
`endif
  wire u_p60_g4_o5, u_p60_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h584a0c8503b4026a)) u_p60_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g4_o5), .O6(u_p60_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h584a0c8503b4026a)) u_p60_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g4_o5), .o6(u_p60_g4_o6));
`endif
  wire u_p60_g5_o5, u_p60_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h112844b22a042a08)) u_p60_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g5_o5), .O6(u_p60_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h112844b22a042a08)) u_p60_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g5_o5), .o6(u_p60_g5_o6));
`endif
  wire u_p60_g6_o5, u_p60_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0111440e50a81ba0)) u_p60_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g6_o5), .O6(u_p60_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0111440e50a81ba0)) u_p60_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g6_o5), .o6(u_p60_g6_o6));
`endif
  wire u_p60_g7_o5, u_p60_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0d44345610bb0020)) u_p60_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g7_o5), .O6(u_p60_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0d44345610bb0020)) u_p60_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g7_o5), .o6(u_p60_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h1a0198e005020601)) u_p61_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g0_o5), .O6(u_p61_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h1a0198e005020601)) u_p61_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g0_o5), .o6(u_p61_g0_o6));
`endif
  wire u_p61_g1_o5, u_p61_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00905572466d8285)) u_p61_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g1_o5), .O6(u_p61_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h00905572466d8285)) u_p61_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g1_o5), .o6(u_p61_g1_o6));
`endif
  wire u_p61_g2_o5, u_p61_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h138e28ac80000301)) u_p61_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g2_o5), .O6(u_p61_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h138e28ac80000301)) u_p61_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g2_o5), .o6(u_p61_g2_o6));
`endif
  wire u_p61_g3_o5, u_p61_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h105d00200722c445)) u_p61_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g3_o5), .O6(u_p61_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h105d00200722c445)) u_p61_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g3_o5), .o6(u_p61_g3_o6));
`endif
  wire u_p61_g4_o5, u_p61_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hed420d0512bdb2a0)) u_p61_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g4_o5), .O6(u_p61_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'hed420d0512bdb2a0)) u_p61_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g4_o5), .o6(u_p61_g4_o6));
`endif
  wire u_p61_g5_o5, u_p61_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc02b64501b901b2d)) u_p61_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g5_o5), .O6(u_p61_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hc02b64501b901b2d)) u_p61_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g5_o5), .o6(u_p61_g5_o6));
`endif
  wire u_p61_g6_o5, u_p61_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a01c507759e0ab8)) u_p61_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g6_o5), .O6(u_p61_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a01c507759e0ab8)) u_p61_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g6_o5), .o6(u_p61_g6_o6));
`endif
  wire u_p61_g7_o5, u_p61_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0d51431752888808)) u_p61_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g7_o5), .O6(u_p61_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0d51431752888808)) u_p61_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g7_o5), .o6(u_p61_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h808082350b20780a)) u_p62_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g0_o5), .O6(u_p62_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h808082350b20780a)) u_p62_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g0_o5), .o6(u_p62_g0_o6));
`endif
  wire u_p62_g1_o5, u_p62_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1d2420232210100c)) u_p62_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g1_o5), .O6(u_p62_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h1d2420232210100c)) u_p62_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g1_o5), .o6(u_p62_g1_o6));
`endif
  wire u_p62_g2_o5, u_p62_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02409c0a602a0080)) u_p62_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g2_o5), .O6(u_p62_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h02409c0a602a0080)) u_p62_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g2_o5), .o6(u_p62_g2_o6));
`endif
  wire u_p62_g3_o5, u_p62_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4182a8042a5d12e1)) u_p62_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g3_o5), .O6(u_p62_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h4182a8042a5d12e1)) u_p62_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g3_o5), .o6(u_p62_g3_o6));
`endif
  wire u_p62_g4_o5, u_p62_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10090003a0204248)) u_p62_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g4_o5), .O6(u_p62_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h10090003a0204248)) u_p62_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g4_o5), .o6(u_p62_g4_o6));
`endif
  wire u_p62_g5_o5, u_p62_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10c054b46e1aa042)) u_p62_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g5_o5), .O6(u_p62_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h10c054b46e1aa042)) u_p62_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g5_o5), .o6(u_p62_g5_o6));
`endif
  wire u_p62_g6_o5, u_p62_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2410801e90ca3fe0)) u_p62_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g6_o5), .O6(u_p62_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h2410801e90ca3fe0)) u_p62_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g6_o5), .o6(u_p62_g6_o6));
`endif
  wire u_p62_g7_o5, u_p62_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a04b8c240bb0500)) u_p62_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g7_o5), .O6(u_p62_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a04b8c240bb0500)) u_p62_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g7_o5), .o6(u_p62_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0000010508009062)) u_p63_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g0_o5), .O6(u_p63_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000010508009062)) u_p63_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g0_o5), .o6(u_p63_g0_o6));
`endif
  wire u_p63_g1_o5, u_p63_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc96a00c600040510)) u_p63_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g1_o5), .O6(u_p63_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hc96a00c600040510)) u_p63_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g1_o5), .o6(u_p63_g1_o6));
`endif
  wire u_p63_g2_o5, u_p63_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00004202002808c4)) u_p63_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g2_o5), .O6(u_p63_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h00004202002808c4)) u_p63_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g2_o5), .o6(u_p63_g2_o6));
`endif
  wire u_p63_g3_o5, u_p63_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4844160310000800)) u_p63_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g3_o5), .O6(u_p63_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h4844160310000800)) u_p63_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g3_o5), .o6(u_p63_g3_o6));
`endif
  wire u_p63_g4_o5, u_p63_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02a58268ed400c05)) u_p63_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g4_o5), .O6(u_p63_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h02a58268ed400c05)) u_p63_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g4_o5), .o6(u_p63_g4_o6));
`endif
  wire u_p63_g5_o5, u_p63_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1a900b0140284432)) u_p63_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g5_o5), .O6(u_p63_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h1a900b0140284432)) u_p63_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g5_o5), .o6(u_p63_g5_o6));
`endif
  wire u_p63_g6_o5, u_p63_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h709e09a08000c403)) u_p63_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g6_o5), .O6(u_p63_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h709e09a08000c403)) u_p63_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g6_o5), .o6(u_p63_g6_o6));
`endif
  wire u_p63_g7_o5, u_p63_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h503a88000d442657)) u_p63_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g7_o5), .O6(u_p63_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h503a88000d442657)) u_p63_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g7_o5), .o6(u_p63_g7_o6));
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
