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
  (* keep *) LUT6_2 #(.INIT(64'h109b14c3eb244808)) u_p0_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g0_o5), .O6(u_p0_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h109b14c3eb244808)) u_p0_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g0_o5), .o6(u_p0_g0_o6));
`endif
  wire u_p0_g1_o5, u_p0_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12805480ed6d2869)) u_p0_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g1_o5), .O6(u_p0_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h12805480ed6d2869)) u_p0_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g1_o5), .o6(u_p0_g1_o6));
`endif
  wire u_p0_g2_o5, u_p0_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7f23ec0e80c413f1)) u_p0_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g2_o5), .O6(u_p0_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h7f23ec0e80c413f1)) u_p0_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g2_o5), .o6(u_p0_g2_o6));
`endif
  wire u_p0_g3_o5, u_p0_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h710914e882b2c906)) u_p0_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g3_o5), .O6(u_p0_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h710914e882b2c906)) u_p0_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g3_o5), .o6(u_p0_g3_o6));
`endif
  wire u_p0_g4_o5, u_p0_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h14a312f0eb58c80f)) u_p0_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g4_o5), .O6(u_p0_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h14a312f0eb58c80f)) u_p0_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g4_o5), .o6(u_p0_g4_o6));
`endif
  wire u_p0_g5_o5, u_p0_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1f98fdbfe0470040)) u_p0_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g5_o5), .O6(u_p0_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h1f98fdbfe0470040)) u_p0_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g5_o5), .o6(u_p0_g5_o6));
`endif
  wire u_p0_g6_o5, u_p0_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hac55229952aad544)) u_p0_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g6_o5), .O6(u_p0_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'hac55229952aad544)) u_p0_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g6_o5), .o6(u_p0_g6_o6));
`endif
  wire u_p0_g7_o5, u_p0_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h57869848a87967b7)) u_p0_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g7_o5), .O6(u_p0_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h57869848a87967b7)) u_p0_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g7_o5), .o6(u_p0_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'he2540b20118b74d7)) u_p1_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g0_o5), .O6(u_p1_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'he2540b20118b74d7)) u_p1_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g0_o5), .o6(u_p1_g0_o6));
`endif
  wire u_p1_g1_o5, u_p1_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hcd7b207212045e8d)) u_p1_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g1_o5), .O6(u_p1_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hcd7b207212045e8d)) u_p1_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g1_o5), .o6(u_p1_g1_o6));
`endif
  wire u_p1_g2_o5, u_p1_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h80de13f25f21cc0c)) u_p1_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g2_o5), .O6(u_p1_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h80de13f25f21cc0c)) u_p1_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g2_o5), .o6(u_p1_g2_o6));
`endif
  wire u_p1_g3_o5, u_p1_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a86c112e14934e9)) u_p1_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g3_o5), .O6(u_p1_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a86c112e14934e9)) u_p1_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g3_o5), .o6(u_p1_g3_o6));
`endif
  wire u_p1_g4_o5, u_p1_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he55aed0510251270)) u_p1_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g4_o5), .O6(u_p1_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'he55aed0510251270)) u_p1_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g4_o5), .o6(u_p1_g4_o6));
`endif
  wire u_p1_g5_o5, u_p1_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he04700481f38fd33)) u_p1_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g5_o5), .O6(u_p1_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'he04700481f38fd33)) u_p1_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g5_o5), .o6(u_p1_g5_o6));
`endif
  wire u_p1_g6_o5, u_p1_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hdaaa454405552abb)) u_p1_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g6_o5), .O6(u_p1_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'hdaaa454405552abb)) u_p1_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g6_o5), .o6(u_p1_g6_o6));
`endif
  wire u_p1_g7_o5, u_p1_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha87966d757849908)) u_p1_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g7_o5), .O6(u_p1_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'ha87966d757849908)) u_p1_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g7_o5), .o6(u_p1_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h10831121ef14e21a)) u_p2_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g0_o5), .O6(u_p2_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h10831121ef14e21a)) u_p2_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g0_o5), .o6(u_p2_g0_o6));
`endif
  wire u_p2_g1_o5, u_p2_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5da8946720562a90)) u_p2_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g1_o5), .O6(u_p2_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h5da8946720562a90)) u_p2_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g1_o5), .o6(u_p2_g1_o6));
`endif
  wire u_p2_g2_o5, u_p2_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1acae44a61251920)) u_p2_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g2_o5), .O6(u_p2_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h1acae44a61251920)) u_p2_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g2_o5), .o6(u_p2_g2_o6));
`endif
  wire u_p2_g3_o5, u_p2_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7186848088717a23)) u_p2_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g3_o5), .O6(u_p2_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h7186848088717a23)) u_p2_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g3_o5), .o6(u_p2_g3_o6));
`endif
  wire u_p2_g4_o5, u_p2_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he1daec8506241368)) u_p2_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g4_o5), .O6(u_p2_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'he1daec8506241368)) u_p2_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g4_o5), .o6(u_p2_g4_o6));
`endif
  wire u_p2_g5_o5, u_p2_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h004700cc1eb87513)) u_p2_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g5_o5), .O6(u_p2_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h004700cc1eb87513)) u_p2_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g5_o5), .o6(u_p2_g5_o6));
`endif
  wire u_p2_g6_o5, u_p2_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd22ac50005153a1e)) u_p2_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g6_o5), .O6(u_p2_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'hd22ac50005153a1e)) u_p2_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g6_o5), .o6(u_p2_g6_o6));
`endif
  wire u_p2_g7_o5, u_p2_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha948669616a69900)) u_p2_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g7_o5), .O6(u_p2_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'ha948669616a69900)) u_p2_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g7_o5), .o6(u_p2_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h209236d7c244c928)) u_p3_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g0_o5), .O6(u_p3_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h209236d7c244c928)) u_p3_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g0_o5), .o6(u_p3_g0_o6));
`endif
  wire u_p3_g1_o5, u_p3_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1200d0016d792040)) u_p3_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g1_o5), .O6(u_p3_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h1200d0016d792040)) u_p3_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g1_o5), .o6(u_p3_g1_o6));
`endif
  wire u_p3_g2_o5, u_p3_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1f20ec0c40c013a1)) u_p3_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g2_o5), .O6(u_p3_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h1f20ec0c40c013a1)) u_p3_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g2_o5), .o6(u_p3_g2_o6));
`endif
  wire u_p3_g3_o5, u_p3_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h750904e98a922912)) u_p3_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g3_o5), .O6(u_p3_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h750904e98a922912)) u_p3_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g3_o5), .o6(u_p3_g3_o6));
`endif
  wire u_p3_g4_o5, u_p3_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12a41060851a6987)) u_p3_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g4_o5), .O6(u_p3_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h12a41060851a6987)) u_p3_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g4_o5), .o6(u_p3_g4_o6));
`endif
  wire u_p3_g5_o5, u_p3_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1d385437e047a2c0)) u_p3_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g5_o5), .O6(u_p3_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h1d385437e047a2c0)) u_p3_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g5_o5), .o6(u_p3_g5_o6));
`endif
  wire u_p3_g6_o5, u_p3_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h08c5288af1281100)) u_p3_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g6_o5), .O6(u_p3_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h08c5288af1281100)) u_p3_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g6_o5), .o6(u_p3_g6_o6));
`endif
  wire u_p3_g7_o5, u_p3_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h50849900a86166f7)) u_p3_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g7_o5), .O6(u_p3_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h50849900a86166f7)) u_p3_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g7_o5), .o6(u_p3_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h224009000c8df496)) u_p4_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g0_o5), .O6(u_p4_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h224009000c8df496)) u_p4_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g0_o5), .o6(u_p4_g0_o6));
`endif
  wire u_p4_g1_o5, u_p4_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hcd28886430144281)) u_p4_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g1_o5), .O6(u_p4_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hcd28886430144281)) u_p4_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g1_o5), .o6(u_p4_g1_o6));
`endif
  wire u_p4_g2_o5, u_p4_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h088033a251228805)) u_p4_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g2_o5), .O6(u_p4_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h088033a251228805)) u_p4_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g2_o5), .o6(u_p4_g2_o6));
`endif
  wire u_p4_g3_o5, u_p4_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0aa40100505822c0)) u_p4_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g3_o5), .O6(u_p4_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0aa40100505822c0)) u_p4_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g3_o5), .o6(u_p4_g3_o6));
`endif
  wire u_p4_g4_o5, u_p4_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc40b08052aa4a78a)) u_p4_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g4_o5), .O6(u_p4_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'hc40b08052aa4a78a)) u_p4_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g4_o5), .o6(u_p4_g4_o6));
`endif
  wire u_p4_g5_o5, u_p4_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h089ea2c692405518)) u_p4_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g5_o5), .O6(u_p4_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h089ea2c692405518)) u_p4_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g5_o5), .o6(u_p4_g5_o6));
`endif
  wire u_p4_g6_o5, u_p4_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5b04210584830850)) u_p4_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g6_o5), .O6(u_p4_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h5b04210584830850)) u_p4_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g6_o5), .o6(u_p4_g6_o6));
`endif
  wire u_p4_g7_o5, u_p4_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha0d0200213249f6c)) u_p4_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g7_o5), .O6(u_p4_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'ha0d0200213249f6c)) u_p4_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g7_o5), .o6(u_p4_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h1099b4d5ec464b22)) u_p5_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g0_o5), .O6(u_p5_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h1099b4d5ec464b22)) u_p5_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g0_o5), .o6(u_p5_g0_o6));
`endif
  wire u_p5_g1_o5, u_p5_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1a004cbde4fba040)) u_p5_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g1_o5), .O6(u_p5_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h1a004cbde4fba040)) u_p5_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g1_o5), .o6(u_p5_g1_o6));
`endif
  wire u_p5_g2_o5, u_p5_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5a61cc0ca5941360)) u_p5_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g2_o5), .O6(u_p5_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h5a61cc0ca5941360)) u_p5_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g2_o5), .o6(u_p5_g2_o6));
`endif
  wire u_p5_g3_o5, u_p5_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd108a5c00a734a30)) u_p5_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g3_o5), .O6(u_p5_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hd108a5c00a734a30)) u_p5_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g3_o5), .o6(u_p5_g3_o6));
`endif
  wire u_p5_g4_o5, u_p5_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha11b6d171aa41068)) u_p5_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g4_o5), .O6(u_p5_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'ha11b6d171aa41068)) u_p5_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g4_o5), .o6(u_p5_g4_o6));
`endif
  wire u_p5_g5_o5, u_p5_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he067a2881f985533)) u_p5_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g5_o5), .O6(u_p5_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'he067a2881f985533)) u_p5_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g5_o5), .o6(u_p5_g5_o6));
`endif
  wire u_p5_g6_o5, u_p5_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he100010000c728de)) u_p5_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g6_o5), .O6(u_p5_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'he100010000c728de)) u_p5_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g6_o5), .o6(u_p5_g6_o6));
`endif
  wire u_p5_g7_o5, u_p5_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha961667152940100)) u_p5_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g7_o5), .O6(u_p5_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'ha961667152940100)) u_p5_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g7_o5), .o6(u_p5_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'hec021b281009a4d1)) u_p6_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g0_o5), .O6(u_p6_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hec021b281009a4d1)) u_p6_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g0_o5), .o6(u_p6_g0_o6));
`endif
  wire u_p6_g1_o5, u_p6_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h653b22521a804c2c)) u_p6_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g1_o5), .O6(u_p6_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h653b22521a804c2c)) u_p6_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g1_o5), .o6(u_p6_g1_o6));
`endif
  wire u_p6_g2_o5, u_p6_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h80d2b17273004408)) u_p6_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g2_o5), .O6(u_p6_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h80d2b17273004408)) u_p6_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g2_o5), .o6(u_p6_g2_o6));
`endif
  wire u_p6_g3_o5, u_p6_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2e7742125188b5ed)) u_p6_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g3_o5), .O6(u_p6_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h2e7742125188b5ed)) u_p6_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g3_o5), .o6(u_p6_g3_o6));
`endif
  wire u_p6_g4_o5, u_p6_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h08209868a51a6797)) u_p6_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g4_o5), .O6(u_p6_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h08209868a51a6797)) u_p6_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g4_o5), .o6(u_p6_g4_o6));
`endif
  wire u_p6_g5_o5, u_p6_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3d98453b80458280)) u_p6_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g5_o5), .O6(u_p6_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h3d98453b80458280)) u_p6_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g5_o5), .o6(u_p6_g5_o6));
`endif
  wire u_p6_g6_o5, u_p6_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h18c720e4e1008100)) u_p6_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g6_o5), .O6(u_p6_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h18c720e4e1008100)) u_p6_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g6_o5), .o6(u_p6_g6_o6));
`endif
  wire u_p6_g7_o5, u_p6_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12960102ac686e61)) u_p6_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g7_o5), .O6(u_p6_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h12960102ac686e61)) u_p6_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g7_o5), .o6(u_p6_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h1199f4c2a0420a0d)) u_p7_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g0_o5), .O6(u_p7_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h1199f4c2a0420a0d)) u_p7_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g0_o5), .o6(u_p7_g0_o6));
`endif
  wire u_p7_g1_o5, u_p7_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12804439cd2ba040)) u_p7_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g1_o5), .O6(u_p7_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h12804439cd2ba040)) u_p7_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g1_o5), .o6(u_p7_g1_o6));
`endif
  wire u_p7_g2_o5, u_p7_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1223480d800411a0)) u_p7_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g2_o5), .O6(u_p7_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h1223480d800411a0)) u_p7_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g2_o5), .o6(u_p7_g2_o6));
`endif
  wire u_p7_g3_o5, u_p7_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h500b35200ae44016)) u_p7_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g3_o5), .O6(u_p7_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h500b35200ae44016)) u_p7_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g3_o5), .o6(u_p7_g3_o6));
`endif
  wire u_p7_g4_o5, u_p7_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he943ee5712241028)) u_p7_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g4_o5), .O6(u_p7_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'he943ee5712241028)) u_p7_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g4_o5), .o6(u_p7_g4_o6));
`endif
  wire u_p7_g5_o5, u_p7_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h61052ae012f0511f)) u_p7_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g5_o5), .O6(u_p7_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h61052ae012f0511f)) u_p7_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g5_o5), .o6(u_p7_g5_o6));
`endif
  wire u_p7_g6_o5, u_p7_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc028912620072898)) u_p7_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g6_o5), .O6(u_p7_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'hc028912620072898)) u_p7_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g6_o5), .o6(u_p7_g6_o6));
`endif
  wire u_p7_g7_o5, u_p7_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8061620f5c1c9120)) u_p7_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g7_o5), .O6(u_p7_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h8061620f5c1c9120)) u_p7_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g7_o5), .o6(u_p7_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h538da41820521b21)) u_p8_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g0_o5), .O6(u_p8_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h538da41820521b21)) u_p8_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g0_o5), .o6(u_p8_g0_o6));
`endif
  wire u_p8_g1_o5, u_p8_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02004ca9c1a58042)) u_p8_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g1_o5), .O6(u_p8_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h02004ca9c1a58042)) u_p8_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g1_o5), .o6(u_p8_g1_o6));
`endif
  wire u_p8_g2_o5, u_p8_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h003100307a4ab3ca)) u_p8_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g2_o5), .O6(u_p8_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h003100307a4ab3ca)) u_p8_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g2_o5), .o6(u_p8_g2_o6));
`endif
  wire u_p8_g3_o5, u_p8_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5408304102074200)) u_p8_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g3_o5), .O6(u_p8_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h5408304102074200)) u_p8_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g3_o5), .o6(u_p8_g3_o6));
`endif
  wire u_p8_g4_o5, u_p8_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8511011618201a40)) u_p8_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g4_o5), .O6(u_p8_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h8511011618201a40)) u_p8_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g4_o5), .o6(u_p8_g4_o6));
`endif
  wire u_p8_g5_o5, u_p8_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h004722801d880511)) u_p8_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g5_o5), .O6(u_p8_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h004722801d880511)) u_p8_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g5_o5), .o6(u_p8_g5_o6));
`endif
  wire u_p8_g6_o5, u_p8_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he3000301042760ce)) u_p8_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g6_o5), .O6(u_p8_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'he3000301042760ce)) u_p8_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g6_o5), .o6(u_p8_g6_o6));
`endif
  wire u_p8_g7_o5, u_p8_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h81486e2910048102)) u_p8_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p8_g7_o5), .O6(u_p8_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h81486e2910048102)) u_p8_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p8_g7_o5), .o6(u_p8_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h008d900c08424a03)) u_p9_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g0_o5), .O6(u_p9_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h008d900c08424a03)) u_p9_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g0_o5), .o6(u_p9_g0_o6));
`endif
  wire u_p9_g1_o5, u_p9_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h180104944188a042)) u_p9_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g1_o5), .O6(u_p9_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h180104944188a042)) u_p9_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g1_o5), .o6(u_p9_g1_o6));
`endif
  wire u_p9_g2_o5, u_p9_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5209cc0ca5103192)) u_p9_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g2_o5), .O6(u_p9_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h5209cc0ca5103192)) u_p9_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g2_o5), .o6(u_p9_g2_o6));
`endif
  wire u_p9_g3_o5, u_p9_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5098352028044040)) u_p9_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g3_o5), .O6(u_p9_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h5098352028044040)) u_p9_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g3_o5), .o6(u_p9_g3_o6));
`endif
  wire u_p9_g4_o5, u_p9_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha90022d71284c928)) u_p9_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g4_o5), .O6(u_p9_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'ha90022d71284c928)) u_p9_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g4_o5), .o6(u_p9_g4_o6));
`endif
  wire u_p9_g5_o5, u_p9_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h641a188010e0454f)) u_p9_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g5_o5), .O6(u_p9_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h641a188010e0454f)) u_p9_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g5_o5), .o6(u_p9_g5_o6));
`endif
  wire u_p9_g6_o5, u_p9_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb528b1a40ac10002)) u_p9_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g6_o5), .O6(u_p9_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'hb528b1a40ac10002)) u_p9_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g6_o5), .o6(u_p9_g6_o6));
`endif
  wire u_p9_g7_o5, u_p9_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0229026b25003410)) u_p9_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p9_g7_o5), .O6(u_p9_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0229026b25003410)) u_p9_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p9_g7_o5), .o6(u_p9_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h000b24d346901000)) u_p10_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g0_o5), .O6(u_p10_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h000b24d346901000)) u_p10_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g0_o5), .o6(u_p10_g0_o6));
`endif
  wire u_p10_g1_o5, u_p10_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hca18aba025044441)) u_p10_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g1_o5), .O6(u_p10_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hca18aba025044441)) u_p10_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g1_o5), .o6(u_p10_g1_o6));
`endif
  wire u_p10_g2_o5, u_p10_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0100108018c3cc5e)) u_p10_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g2_o5), .O6(u_p10_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0100108018c3cc5e)) u_p10_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g2_o5), .o6(u_p10_g2_o6));
`endif
  wire u_p10_g3_o5, u_p10_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a8c1842151383a0)) u_p10_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g3_o5), .O6(u_p10_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a8c1842151383a0)) u_p10_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g3_o5), .o6(u_p10_g3_o6));
`endif
  wire u_p10_g4_o5, u_p10_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h42a41828054826d2)) u_p10_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g4_o5), .O6(u_p10_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h42a41828054826d2)) u_p10_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g4_o5), .o6(u_p10_g4_o6));
`endif
  wire u_p10_g5_o5, u_p10_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h350a410b00459620)) u_p10_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g5_o5), .O6(u_p10_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h350a410b00459620)) u_p10_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g5_o5), .o6(u_p10_g5_o6));
`endif
  wire u_p10_g6_o5, u_p10_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00066c1081000020)) u_p10_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g6_o5), .O6(u_p10_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h00066c1081000020)) u_p10_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g6_o5), .o6(u_p10_g6_o6));
`endif
  wire u_p10_g7_o5, u_p10_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h001649029bc186f9)) u_p10_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p10_g7_o5), .O6(u_p10_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h001649029bc186f9)) u_p10_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p10_g7_o5), .o6(u_p10_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'ha8d0c04002032013)) u_p11_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g0_o5), .O6(u_p11_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha8d0c04002032013)) u_p11_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g0_o5), .o6(u_p11_g0_o6));
`endif
  wire u_p11_g1_o5, u_p11_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h04a440424a119bb4)) u_p11_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g1_o5), .O6(u_p11_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h04a440424a119bb4)) u_p11_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g1_o5), .o6(u_p11_g1_o6));
`endif
  wire u_p11_g2_o5, u_p11_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1ac3ec4725141090)) u_p11_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g2_o5), .O6(u_p11_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h1ac3ec4725141090)) u_p11_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g2_o5), .o6(u_p11_g2_o6));
`endif
  wire u_p11_g3_o5, u_p11_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5192800626445c60)) u_p11_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g3_o5), .O6(u_p11_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h5192800626445c60)) u_p11_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g3_o5), .o6(u_p11_g3_o6));
`endif
  wire u_p11_g4_o5, u_p11_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0820106005102797)) u_p11_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g4_o5), .O6(u_p11_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0820106005102797)) u_p11_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g4_o5), .o6(u_p11_g4_o6));
`endif
  wire u_p11_g5_o5, u_p11_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0588440700410a80)) u_p11_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g5_o5), .O6(u_p11_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0588440700410a80)) u_p11_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g5_o5), .o6(u_p11_g5_o6));
`endif
  wire u_p11_g6_o5, u_p11_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0086684ea1201180)) u_p11_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g6_o5), .O6(u_p11_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0086684ea1201180)) u_p11_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g6_o5), .o6(u_p11_g6_o6));
`endif
  wire u_p11_g7_o5, u_p11_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0010010680206251)) u_p11_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p11_g7_o5), .O6(u_p11_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0010010680206251)) u_p11_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p11_g7_o5), .o6(u_p11_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h901928164c004380)) u_p12_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g0_o5), .O6(u_p12_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h901928164c004380)) u_p12_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g0_o5), .o6(u_p12_g0_o6));
`endif
  wire u_p12_g1_o5, u_p12_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h78018bbc84804041)) u_p12_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g1_o5), .O6(u_p12_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h78018bbc84804041)) u_p12_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g1_o5), .o6(u_p12_g1_o6));
`endif
  wire u_p12_g2_o5, u_p12_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5828808127934d7a)) u_p12_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g2_o5), .O6(u_p12_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h5828808127934d7a)) u_p12_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g2_o5), .o6(u_p12_g2_o6));
`endif
  wire u_p12_g3_o5, u_p12_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h009814a00d038304)) u_p12_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g3_o5), .O6(u_p12_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h009814a00d038304)) u_p12_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g3_o5), .o6(u_p12_g3_o6));
`endif
  wire u_p12_g4_o5, u_p12_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8d12240602285040)) u_p12_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g4_o5), .O6(u_p12_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h8d12240602285040)) u_p12_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g4_o5), .o6(u_p12_g4_o6));
`endif
  wire u_p12_g5_o5, u_p12_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h404580a802985002)) u_p12_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g5_o5), .O6(u_p12_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h404580a802985002)) u_p12_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g5_o5), .o6(u_p12_g5_o6));
`endif
  wire u_p12_g6_o5, u_p12_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8200020104942c00)) u_p12_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g6_o5), .O6(u_p12_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8200020104942c00)) u_p12_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g6_o5), .o6(u_p12_g6_o6));
`endif
  wire u_p12_g7_o5, u_p12_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8140668170101100)) u_p12_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p12_g7_o5), .O6(u_p12_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h8140668170101100)) u_p12_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p12_g7_o5), .o6(u_p12_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h4046400102998040)) u_p13_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g0_o5), .O6(u_p13_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h4046400102998040)) u_p13_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g0_o5), .o6(u_p13_g0_o6));
`endif
  wire u_p13_g1_o5, u_p13_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8286c84028210432)) u_p13_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g1_o5), .O6(u_p13_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h8286c84028210432)) u_p13_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g1_o5), .o6(u_p13_g1_o6));
`endif
  wire u_p13_g2_o5, u_p13_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h211021b05a08880d)) u_p13_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g2_o5), .O6(u_p13_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h211021b05a08880d)) u_p13_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g2_o5), .o6(u_p13_g2_o6));
`endif
  wire u_p13_g3_o5, u_p13_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2c044040503b13a0)) u_p13_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g3_o5), .O6(u_p13_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h2c044040503b13a0)) u_p13_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g3_o5), .o6(u_p13_g3_o6));
`endif
  wire u_p13_g4_o5, u_p13_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0519e28300240948)) u_p13_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g4_o5), .O6(u_p13_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0519e28300240948)) u_p13_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g4_o5), .o6(u_p13_g4_o6));
`endif
  wire u_p13_g5_o5, u_p13_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h004440810928800e)) u_p13_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g5_o5), .O6(u_p13_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h004440810928800e)) u_p13_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g5_o5), .o6(u_p13_g5_o6));
`endif
  wire u_p13_g6_o5, u_p13_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h210100340a442040)) u_p13_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g6_o5), .O6(u_p13_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h210100340a442040)) u_p13_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g6_o5), .o6(u_p13_g6_o6));
`endif
  wire u_p13_g7_o5, u_p13_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha900a24114100800)) u_p13_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p13_g7_o5), .O6(u_p13_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'ha900a24114100800)) u_p13_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p13_g7_o5), .o6(u_p13_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0022008180998004)) u_p14_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g0_o5), .O6(u_p14_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0022008180998004)) u_p14_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g0_o5), .o6(u_p14_g0_o6));
`endif
  wire u_p14_g1_o5, u_p14_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc0c0a90020004411)) u_p14_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g1_o5), .O6(u_p14_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hc0c0a90020004411)) u_p14_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g1_o5), .o6(u_p14_g1_o6));
`endif
  wire u_p14_g2_o5, u_p14_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2d1031a210e1c804)) u_p14_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g2_o5), .O6(u_p14_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h2d1031a210e1c804)) u_p14_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g2_o5), .o6(u_p14_g2_o6));
`endif
  wire u_p14_g3_o5, u_p14_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2e04c05050193121)) u_p14_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g3_o5), .O6(u_p14_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h2e04c05050193121)) u_p14_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g3_o5), .o6(u_p14_g3_o6));
`endif
  wire u_p14_g4_o5, u_p14_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8513231610241828)) u_p14_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g4_o5), .O6(u_p14_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h8513231610241828)) u_p14_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g4_o5), .o6(u_p14_g4_o6));
`endif
  wire u_p14_g5_o5, u_p14_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4004aaa010a0410e)) u_p14_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g5_o5), .O6(u_p14_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h4004aaa010a0410e)) u_p14_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g5_o5), .o6(u_p14_g5_o6));
`endif
  wire u_p14_g6_o5, u_p14_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb120832008962448)) u_p14_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g6_o5), .O6(u_p14_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'hb120832008962448)) u_p14_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g6_o5), .o6(u_p14_g6_o6));
`endif
  wire u_p14_g7_o5, u_p14_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha225020140129000)) u_p14_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p14_g7_o5), .O6(u_p14_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'ha225020140129000)) u_p14_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p14_g7_o5), .o6(u_p14_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h094eec4860901320)) u_p15_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g0_o5), .O6(u_p15_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h094eec4860901320)) u_p15_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g0_o5), .o6(u_p15_g0_o6));
`endif
  wire u_p15_g1_o5, u_p15_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20144a8003489150)) u_p15_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g1_o5), .O6(u_p15_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h20144a8003489150)) u_p15_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g1_o5), .o6(u_p15_g1_o6));
`endif
  wire u_p15_g2_o5, u_p15_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h000105250a8ee84a)) u_p15_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g2_o5), .O6(u_p15_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h000105250a8ee84a)) u_p15_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g2_o5), .o6(u_p15_g2_o6));
`endif
  wire u_p15_g3_o5, u_p15_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h09a02107360706e0)) u_p15_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g3_o5), .O6(u_p15_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h09a02107360706e0)) u_p15_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g3_o5), .o6(u_p15_g3_o6));
`endif
  wire u_p15_g4_o5, u_p15_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha411259610641840)) u_p15_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g4_o5), .O6(u_p15_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'ha411259610641840)) u_p15_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g4_o5), .o6(u_p15_g4_o6));
`endif
  wire u_p15_g5_o5, u_p15_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4044828009885512)) u_p15_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g5_o5), .O6(u_p15_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h4044828009885512)) u_p15_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g5_o5), .o6(u_p15_g5_o6));
`endif
  wire u_p15_g6_o5, u_p15_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9000062300856044)) u_p15_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g6_o5), .O6(u_p15_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h9000062300856044)) u_p15_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g6_o5), .o6(u_p15_g6_o6));
`endif
  wire u_p15_g7_o5, u_p15_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h892866a900061102)) u_p15_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p15_g7_o5), .O6(u_p15_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h892866a900061102)) u_p15_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p15_g7_o5), .o6(u_p15_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'hea640b2c158be4d3)) u_p16_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g0_o5), .O6(u_p16_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hea640b2c158be4d3)) u_p16_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g0_o5), .o6(u_p16_g0_o6));
`endif
  wire u_p16_g1_o5, u_p16_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hed7ba07312845b8c)) u_p16_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g1_o5), .O6(u_p16_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hed7ba07312845b8c)) u_p16_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g1_o5), .o6(u_p16_g1_o6));
`endif
  wire u_p16_g2_o5, u_p16_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8ac717f37528e80c)) u_p16_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g2_o5), .O6(u_p16_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h8ac717f37528e80c)) u_p16_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g2_o5), .o6(u_p16_g2_o6));
`endif
  wire u_p16_g3_o5, u_p16_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1ab6c312e14934e9)) u_p16_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g3_o5), .O6(u_p16_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h1ab6c312e14934e9)) u_p16_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g3_o5), .o6(u_p16_g3_o6));
`endif
  wire u_p16_g4_o5, u_p16_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0becf2aaa4030104)) u_p16_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g4_o5), .O6(u_p16_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0becf2aaa4030104)) u_p16_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g4_o5), .o6(u_p16_g4_o6));
`endif
  wire u_p16_g5_o5, u_p16_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h32c44908cd3ba064)) u_p16_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g5_o5), .O6(u_p16_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h32c44908cd3ba064)) u_p16_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g5_o5), .o6(u_p16_g5_o6));
`endif
  wire u_p16_g6_o5, u_p16_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h70f208808b04a717)) u_p16_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g6_o5), .O6(u_p16_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h70f208808b04a717)) u_p16_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g6_o5), .o6(u_p16_g6_o6));
`endif
  wire u_p16_g7_o5, u_p16_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha00a08c00fa44203)) u_p16_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p16_g7_o5), .O6(u_p16_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'ha00a08c00fa44203)) u_p16_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p16_g7_o5), .o6(u_p16_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'hcb644928109b14d3)) u_p17_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g0_o5), .O6(u_p17_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hcb644928109b14d3)) u_p17_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g0_o5), .o6(u_p17_g0_o6));
`endif
  wire u_p17_g1_o5, u_p17_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he97bb94812844491)) u_p17_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g1_o5), .O6(u_p17_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'he97bb94812844491)) u_p17_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g1_o5), .o6(u_p17_g1_o6));
`endif
  wire u_p17_g2_o5, u_p17_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h809413e15623ec0e)) u_p17_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g2_o5), .O6(u_p17_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h809413e15623ec0e)) u_p17_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g2_o5), .o6(u_p17_g2_o6));
`endif
  wire u_p17_g3_o5, u_p17_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0eb6ca12710924e8)) u_p17_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g3_o5), .O6(u_p17_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0eb6ca12710924e8)) u_p17_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g3_o5), .o6(u_p17_g3_o6));
`endif
  wire u_p17_g4_o5, u_p17_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h840309244aa4e6ca)) u_p17_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g4_o5), .O6(u_p17_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h840309244aa4e6ca)) u_p17_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g4_o5), .o6(u_p17_g4_o6));
`endif
  wire u_p17_g5_o5, u_p17_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0d2b904402c46a08)) u_p17_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g5_o5), .O6(u_p17_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0d2b904402c46a08)) u_p17_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g5_o5), .o6(u_p17_g5_o6));
`endif
  wire u_p17_g6_o5, u_p17_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8801e20570aa1880)) u_p17_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g6_o5), .O6(u_p17_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8801e20570aa1880)) u_p17_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g6_o5), .o6(u_p17_g6_o6));
`endif
  wire u_p17_g7_o5, u_p17_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1d008023000a09c8)) u_p17_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p17_g7_o5), .O6(u_p17_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h1d008023000a09c8)) u_p17_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p17_g7_o5), .o6(u_p17_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'he2540b00118ba4f7)) u_p18_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g0_o5), .O6(u_p18_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'he2540b00118ba4f7)) u_p18_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g0_o5), .o6(u_p18_g0_o6));
`endif
  wire u_p18_g1_o5, u_p18_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he57f204012005c8d)) u_p18_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g1_o5), .O6(u_p18_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'he57f204012005c8d)) u_p18_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g1_o5), .o6(u_p18_g1_o6));
`endif
  wire u_p18_g2_o5, u_p18_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20d617f35921e80c)) u_p18_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g2_o5), .O6(u_p18_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h20d617f35921e80c)) u_p18_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g2_o5), .o6(u_p18_g2_o6));
`endif
  wire u_p18_g3_o5, u_p18_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a86c812f15904e1)) u_p18_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g3_o5), .O6(u_p18_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a86c812f15904e1)) u_p18_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g3_o5), .o6(u_p18_g3_o6));
`endif
  wire u_p18_g4_o5, u_p18_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc51341151aac94ea)) u_p18_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g4_o5), .O6(u_p18_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'hc51341151aac94ea)) u_p18_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g4_o5), .o6(u_p18_g4_o6));
`endif
  wire u_p18_g5_o5, u_p18_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h41b100c416404e29)) u_p18_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g5_o5), .O6(u_p18_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h41b100c416404e29)) u_p18_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g5_o5), .o6(u_p18_g5_o6));
`endif
  wire u_p18_g6_o5, u_p18_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2c01110501ce28f8)) u_p18_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g6_o5), .O6(u_p18_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h2c01110501ce28f8)) u_p18_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g6_o5), .o6(u_p18_g6_o6));
`endif
  wire u_p18_g7_o5, u_p18_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hac636203530899e0)) u_p18_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p18_g7_o5), .O6(u_p18_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'hac636203530899e0)) u_p18_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p18_g7_o5), .o6(u_p18_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h66440b001189b4d5)) u_p19_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g0_o5), .O6(u_p19_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h66440b001189b4d5)) u_p19_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g0_o5), .o6(u_p19_g0_o6));
`endif
  wire u_p19_g1_o5, u_p19_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he57ba0401000469d)) u_p19_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g1_o5), .O6(u_p19_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'he57ba0401000469d)) u_p19_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g1_o5), .o6(u_p19_g1_o6));
`endif
  wire u_p19_g2_o5, u_p19_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha09413f25a61cc0d)) u_p19_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g2_o5), .O6(u_p19_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'ha09413f25a61cc0d)) u_p19_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g2_o5), .o6(u_p19_g2_o6));
`endif
  wire u_p19_g3_o5, u_p19_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0e665212511824e0)) u_p19_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g3_o5), .O6(u_p19_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0e665212511824e0)) u_p19_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g3_o5), .o6(u_p19_g3_o6));
`endif
  wire u_p19_g4_o5, u_p19_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h128492eae15a4c15)) u_p19_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g4_o5), .O6(u_p19_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h128492eae15a4c15)) u_p19_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g4_o5), .o6(u_p19_g4_o6));
`endif
  wire u_p19_g5_o5, u_p19_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1e507533c00f00c0)) u_p19_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g5_o5), .O6(u_p19_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h1e507533c00f00c0)) u_p19_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g5_o5), .o6(u_p19_g5_o6));
`endif
  wire u_p19_g6_o5, u_p19_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0597281aca20d585)) u_p19_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g6_o5), .O6(u_p19_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0597281aca20d585)) u_p19_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g6_o5), .o6(u_p19_g6_o6));
`endif
  wire u_p19_g7_o5, u_p19_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h52849828a0716616)) u_p19_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p19_g7_o5), .O6(u_p19_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h52849828a0716616)) u_p19_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p19_g7_o5), .o6(u_p19_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'he2644b08108bb4d3)) u_p20_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g0_o5), .O6(u_p20_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'he2644b08108bb4d3)) u_p20_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g0_o5), .o6(u_p20_g0_o6));
`endif
  wire u_p20_g1_o5, u_p20_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he97ba940120456af)) u_p20_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g1_o5), .O6(u_p20_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'he97ba940120456af)) u_p20_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g1_o5), .o6(u_p20_g1_o6));
`endif
  wire u_p20_g2_o5, u_p20_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha09413e25e23ec0d)) u_p20_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g2_o5), .O6(u_p20_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'ha09413e25e23ec0d)) u_p20_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g2_o5), .o6(u_p20_g2_o6));
`endif
  wire u_p20_g3_o5, u_p20_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a765b12710924e8)) u_p20_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g3_o5), .O6(u_p20_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a765b12710924e8)) u_p20_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g3_o5), .o6(u_p20_g3_o6));
`endif
  wire u_p20_g4_o5, u_p20_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02a11260e15a6d05)) u_p20_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g4_o5), .O6(u_p20_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h02a11260e15a6d05)) u_p20_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g4_o5), .o6(u_p20_g4_o6));
`endif
  wire u_p20_g5_o5, u_p20_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1e985533e04700cc)) u_p20_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g5_o5), .O6(u_p20_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h1e985533e04700cc)) u_p20_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g5_o5), .o6(u_p20_g5_o6));
`endif
  wire u_p20_g6_o5, u_p20_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h05d528bcc2204100)) u_p20_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g6_o5), .O6(u_p20_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h05d528bcc2204100)) u_p20_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g6_o5), .o6(u_p20_g6_o6));
`endif
  wire u_p20_g7_o5, u_p20_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h16a49908a84066b6)) u_p20_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p20_g7_o5), .O6(u_p20_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h16a49908a84066b6)) u_p20_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p20_g7_o5), .o6(u_p20_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'ha0420b45008d9082)) u_p21_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g0_o5), .O6(u_p21_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha0420b45008d9082)) u_p21_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g0_o5), .o6(u_p21_g0_o6));
`endif
  wire u_p21_g1_o5, u_p21_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc92e800c20404011)) u_p21_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g1_o5), .O6(u_p21_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hc92e800c20404011)) u_p21_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g1_o5), .o6(u_p21_g1_o6));
`endif
  wire u_p21_g2_o5, u_p21_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h885c31a110238a4c)) u_p21_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g2_o5), .O6(u_p21_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h885c31a110238a4c)) u_p21_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g2_o5), .o6(u_p21_g2_o6));
`endif
  wire u_p21_g3_o5, u_p21_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0aa4c008551a24e0)) u_p21_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g3_o5), .O6(u_p21_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0aa4c008551a24e0)) u_p21_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g3_o5), .o6(u_p21_g3_o6));
`endif
  wire u_p21_g4_o5, u_p21_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha51b124502e481a8)) u_p21_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g4_o5), .O6(u_p21_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'ha51b124502e481a8)) u_p21_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g4_o5), .o6(u_p21_g4_o6));
`endif
  wire u_p21_g5_o5, u_p21_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h409400810a69100c)) u_p21_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g5_o5), .O6(u_p21_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h409400810a69100c)) u_p21_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g5_o5), .o6(u_p21_g5_o6));
`endif
  wire u_p21_g6_o5, u_p21_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0d10890e820f0480)) u_p21_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g6_o5), .O6(u_p21_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0d10890e820f0480)) u_p21_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g6_o5), .o6(u_p21_g6_o6));
`endif
  wire u_p21_g7_o5, u_p21_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20734202860ca5e0)) u_p21_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p21_g7_o5), .O6(u_p21_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h20734202860ca5e0)) u_p21_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p21_g7_o5), .o6(u_p21_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h140b34936b744328)) u_p22_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g0_o5), .O6(u_p22_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h140b34936b744328)) u_p22_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g0_o5), .o6(u_p22_g0_o6));
`endif
  wire u_p22_g1_o5, u_p22_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4a10bbb085a0404b)) u_p22_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g1_o5), .O6(u_p22_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h4a10bbb085a0404b)) u_p22_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g1_o5), .o6(u_p22_g1_o6));
`endif
  wire u_p22_g2_o5, u_p22_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h213430214ac34e42)) u_p22_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g2_o5), .O6(u_p22_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h213430214ac34e42)) u_p22_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g2_o5), .o6(u_p22_g2_o6));
`endif
  wire u_p22_g3_o5, u_p22_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h22c83ce841328306)) u_p22_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g3_o5), .O6(u_p22_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h22c83ce841328306)) u_p22_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g3_o5), .o6(u_p22_g3_o6));
`endif
  wire u_p22_g4_o5, u_p22_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00913332a0428840)) u_p22_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g4_o5), .O6(u_p22_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h00913332a0428840)) u_p22_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g4_o5), .o6(u_p22_g4_o6));
`endif
  wire u_p22_g5_o5, u_p22_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h52f010900c0d2048)) u_p22_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g5_o5), .O6(u_p22_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h52f010900c0d2048)) u_p22_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g5_o5), .o6(u_p22_g5_o6));
`endif
  wire u_p22_g6_o5, u_p22_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h251700888800b363)) u_p22_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g6_o5), .O6(u_p22_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h251700888800b363)) u_p22_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g6_o5), .o6(u_p22_g6_o6));
`endif
  wire u_p22_g7_o5, u_p22_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5a05106000320016)) u_p22_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p22_g7_o5), .O6(u_p22_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h5a05106000320016)) u_p22_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p22_g7_o5), .o6(u_p22_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h004b8458f2247100)) u_p23_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g0_o5), .O6(u_p23_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h004b8458f2247100)) u_p23_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g0_o5), .o6(u_p23_g0_o6));
`endif
  wire u_p23_g1_o5, u_p23_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0b00140ee0de0810)) u_p23_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g1_o5), .O6(u_p23_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0b00140ee0de0810)) u_p23_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g1_o5), .o6(u_p23_g1_o6));
`endif
  wire u_p23_g2_o5, u_p23_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5a61e00d259e1130)) u_p23_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g2_o5), .O6(u_p23_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h5a61e00d259e1130)) u_p23_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g2_o5), .o6(u_p23_g2_o6));
`endif
  wire u_p23_g3_o5, u_p23_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd10905c00a26520c)) u_p23_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g3_o5), .O6(u_p23_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hd10905c00a26520c)) u_p23_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g3_o5), .o6(u_p23_g3_o6));
`endif
  wire u_p23_g4_o5, u_p23_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02201860251a2515)) u_p23_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g4_o5), .O6(u_p23_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h02201860251a2515)) u_p23_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g4_o5), .o6(u_p23_g4_o6));
`endif
  wire u_p23_g5_o5, u_p23_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1c98550280650288)) u_p23_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g5_o5), .O6(u_p23_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h1c98550280650288)) u_p23_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g5_o5), .o6(u_p23_g5_o6));
`endif
  wire u_p23_g6_o5, u_p23_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h084728d891008101)) u_p23_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g6_o5), .O6(u_p23_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h084728d891008101)) u_p23_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g6_o5), .o6(u_p23_g6_o6));
`endif
  wire u_p23_g7_o5, u_p23_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1404010281483430)) u_p23_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p23_g7_o5), .O6(u_p23_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h1404010281483430)) u_p23_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p23_g7_o5), .o6(u_p23_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h01898252c0020005)) u_p24_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g0_o5), .O6(u_p24_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h01898252c0020005)) u_p24_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g0_o5), .o6(u_p24_g0_o6));
`endif
  wire u_p24_g1_o5, u_p24_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02904400c46020e0)) u_p24_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g1_o5), .O6(u_p24_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h02904400c46020e0)) u_p24_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g1_o5), .o6(u_p24_g1_o6));
`endif
  wire u_p24_g2_o5, u_p24_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5a23c80c24001133)) u_p24_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g2_o5), .O6(u_p24_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h5a23c80c24001133)) u_p24_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g2_o5), .o6(u_p24_g2_o6));
`endif
  wire u_p24_g3_o5, u_p24_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h507915e00a04e816)) u_p24_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g3_o5), .O6(u_p24_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h507915e00a04e816)) u_p24_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g3_o5), .o6(u_p24_g3_o6));
`endif
  wire u_p24_g4_o5, u_p24_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h053fa09740801260)) u_p24_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g4_o5), .O6(u_p24_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h053fa09740801260)) u_p24_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g4_o5), .o6(u_p24_g4_o6));
`endif
  wire u_p24_g5_o5, u_p24_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h024382801d8c0453)) u_p24_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g5_o5), .O6(u_p24_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h024382801d8c0453)) u_p24_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g5_o5), .o6(u_p24_g5_o6));
`endif
  wire u_p24_g6_o5, u_p24_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h512802000ac62876)) u_p24_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g6_o5), .O6(u_p24_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h512802000ac62876)) u_p24_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g6_o5), .o6(u_p24_g6_o6));
`endif
  wire u_p24_g7_o5, u_p24_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8c68b46910064000)) u_p24_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p24_g7_o5), .O6(u_p24_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h8c68b46910064000)) u_p24_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p24_g7_o5), .o6(u_p24_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h5089b03a28504a81)) u_p25_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g0_o5), .O6(u_p25_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h5089b03a28504a81)) u_p25_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g0_o5), .o6(u_p25_g0_o6));
`endif
  wire u_p25_g1_o5, u_p25_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a015195c0a62840)) u_p25_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g1_o5), .O6(u_p25_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a015195c0a62840)) u_p25_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g1_o5), .o6(u_p25_g1_o6));
`endif
  wire u_p25_g2_o5, u_p25_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4001821d214011a2)) u_p25_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g2_o5), .O6(u_p25_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h4001821d214011a2)) u_p25_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g2_o5), .o6(u_p25_g2_o6));
`endif
  wire u_p25_g3_o5, u_p25_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h503834a00804800e)) u_p25_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g3_o5), .O6(u_p25_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h503834a00804800e)) u_p25_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g3_o5), .o6(u_p25_g3_o6));
`endif
  wire u_p25_g4_o5, u_p25_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00201260051a8416)) u_p25_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g4_o5), .O6(u_p25_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h00201260051a8416)) u_p25_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g4_o5), .o6(u_p25_g4_o6));
`endif
  wire u_p25_g5_o5, u_p25_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1b88111280458084)) u_p25_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g5_o5), .O6(u_p25_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h1b88111280458084)) u_p25_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g5_o5), .o6(u_p25_g5_o6));
`endif
  wire u_p25_g6_o5, u_p25_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0846688482000013)) u_p25_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g6_o5), .O6(u_p25_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0846688482000013)) u_p25_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g6_o5), .o6(u_p25_g6_o6));
`endif
  wire u_p25_g7_o5, u_p25_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h501401008d08a6c9)) u_p25_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p25_g7_o5), .O6(u_p25_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h501401008d08a6c9)) u_p25_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p25_g7_o5), .o6(u_p25_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h28420c41578db030)) u_p26_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g0_o5), .O6(u_p26_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h28420c41578db030)) u_p26_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g0_o5), .o6(u_p26_g0_o6));
`endif
  wire u_p26_g1_o5, u_p26_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h852428482a105411)) u_p26_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g1_o5), .O6(u_p26_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h852428482a105411)) u_p26_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g1_o5), .o6(u_p26_g1_o6));
`endif
  wire u_p26_g2_o5, u_p26_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'haa4030820003c804)) u_p26_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g2_o5), .O6(u_p26_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'haa4030820003c804)) u_p26_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g2_o5), .o6(u_p26_g2_o6));
`endif
  wire u_p26_g3_o5, u_p26_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01004018d47130a0)) u_p26_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g3_o5), .O6(u_p26_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h01004018d47130a0)) u_p26_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g3_o5), .o6(u_p26_g3_o6));
`endif
  wire u_p26_g4_o5, u_p26_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h08409860239a6485)) u_p26_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g4_o5), .O6(u_p26_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h08409860239a6485)) u_p26_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g4_o5), .o6(u_p26_g4_o6));
`endif
  wire u_p26_g5_o5, u_p26_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4d09e43210c20a00)) u_p26_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g5_o5), .O6(u_p26_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h4d09e43210c20a00)) u_p26_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g5_o5), .o6(u_p26_g5_o6));
`endif
  wire u_p26_g6_o5, u_p26_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h88212086671a4c00)) u_p26_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g6_o5), .O6(u_p26_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h88212086671a4c00)) u_p26_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g6_o5), .o6(u_p26_g6_o6));
`endif
  wire u_p26_g7_o5, u_p26_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12b401026800b6e9)) u_p26_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p26_g7_o5), .O6(u_p26_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h12b401026800b6e9)) u_p26_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p26_g7_o5), .o6(u_p26_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h6c44490080192412)) u_p27_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g0_o5), .O6(u_p27_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h6c44490080192412)) u_p27_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g0_o5), .o6(u_p27_g0_o6));
`endif
  wire u_p27_g1_o5, u_p27_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h84e6c04218011bb8)) u_p27_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g1_o5), .O6(u_p27_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h84e6c04218011bb8)) u_p27_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g1_o5), .o6(u_p27_g1_o6));
`endif
  wire u_p27_g2_o5, u_p27_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h05c14d7210280005)) u_p27_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g2_o5), .O6(u_p27_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h05c14d7210280005)) u_p27_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g2_o5), .o6(u_p27_g2_o6));
`endif
  wire u_p27_g3_o5, u_p27_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0d00c014d0c83ca0)) u_p27_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g3_o5), .O6(u_p27_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0d00c014d0c83ca0)) u_p27_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g3_o5), .o6(u_p27_g3_o6));
`endif
  wire u_p27_g4_o5, u_p27_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10840020a5136793)) u_p27_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g4_o5), .O6(u_p27_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h10840020a5136793)) u_p27_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g4_o5), .o6(u_p27_g4_o6));
`endif
  wire u_p27_g5_o5, u_p27_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1d086107c0558200)) u_p27_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g5_o5), .O6(u_p27_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h1d086107c0558200)) u_p27_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g5_o5), .o6(u_p27_g5_o6));
`endif
  wire u_p27_g6_o5, u_p27_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h086420c0c5100210)) u_p27_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g6_o5), .O6(u_p27_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h086420c0c5100210)) u_p27_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g6_o5), .o6(u_p27_g6_o6));
`endif
  wire u_p27_g7_o5, u_p27_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h44020102a80806b9)) u_p27_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p27_g7_o5), .O6(u_p27_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h44020102a80806b9)) u_p27_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p27_g7_o5), .o6(u_p27_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'hac901324126cec4a)) u_p28_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g0_o5), .O6(u_p28_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hac901324126cec4a)) u_p28_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g0_o5), .o6(u_p28_g0_o6));
`endif
  wire u_p28_g1_o5, u_p28_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h474b905308846fac)) u_p28_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g1_o5), .O6(u_p28_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h474b905308846fac)) u_p28_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g1_o5), .o6(u_p28_g1_o6));
`endif
  wire u_p28_g2_o5, u_p28_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0e82c458606011a0)) u_p28_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g2_o5), .O6(u_p28_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0e82c458606011a0)) u_p28_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g2_o5), .o6(u_p28_g2_o6));
`endif
  wire u_p28_g3_o5, u_p28_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0f5346b030809949)) u_p28_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g3_o5), .O6(u_p28_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0f5346b030809949)) u_p28_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g3_o5), .o6(u_p28_g3_o6));
`endif
  wire u_p28_g4_o5, u_p28_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10a0104005120416)) u_p28_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g4_o5), .O6(u_p28_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h10a0104005120416)) u_p28_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g4_o5), .o6(u_p28_g4_o6));
`endif
  wire u_p28_g5_o5, u_p28_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h159804150045a240)) u_p28_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g5_o5), .O6(u_p28_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h159804150045a240)) u_p28_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g5_o5), .o6(u_p28_g5_o6));
`endif
  wire u_p28_g6_o5, u_p28_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00c76cc081000200)) u_p28_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g6_o5), .O6(u_p28_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h00c76cc081000200)) u_p28_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g6_o5), .o6(u_p28_g6_o6));
`endif
  wire u_p28_g7_o5, u_p28_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h50040102a0603649)) u_p28_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p28_g7_o5), .O6(u_p28_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h50040102a0603649)) u_p28_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p28_g7_o5), .o6(u_p28_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'hd294e00c00030961)) u_p29_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g0_o5), .O6(u_p29_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hd294e00c00030961)) u_p29_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g0_o5), .o6(u_p29_g0_o6));
`endif
  wire u_p29_g1_o5, u_p29_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h120040094d20a202)) u_p29_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g1_o5), .O6(u_p29_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h120040094d20a202)) u_p29_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g1_o5), .o6(u_p29_g1_o6));
`endif
  wire u_p29_g2_o5, u_p29_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01834c241a401182)) u_p29_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g2_o5), .O6(u_p29_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h01834c241a401182)) u_p29_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g2_o5), .o6(u_p29_g2_o6));
`endif
  wire u_p29_g3_o5, u_p29_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7838b0208284489a)) u_p29_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g3_o5), .O6(u_p29_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h7838b0208284489a)) u_p29_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g3_o5), .o6(u_p29_g3_o6));
`endif
  wire u_p29_g4_o5, u_p29_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha01004045c444018)) u_p29_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g4_o5), .O6(u_p29_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'ha01004045c444018)) u_p29_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g4_o5), .o6(u_p29_g4_o6));
`endif
  wire u_p29_g5_o5, u_p29_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4c18aa2000e04482)) u_p29_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g5_o5), .O6(u_p29_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h4c18aa2000e04482)) u_p29_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g5_o5), .o6(u_p29_g5_o6));
`endif
  wire u_p29_g6_o5, u_p29_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h32a4bba209100004)) u_p29_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g6_o5), .O6(u_p29_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h32a4bba209100004)) u_p29_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g6_o5), .o6(u_p29_g6_o6));
`endif
  wire u_p29_g7_o5, u_p29_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02a4482905021050)) u_p29_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p29_g7_o5), .O6(u_p29_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h02a4482905021050)) u_p29_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p29_g7_o5), .o6(u_p29_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h606043811009a012)) u_p30_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g0_o5), .O6(u_p30_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h606043811009a012)) u_p30_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g0_o5), .o6(u_p30_g0_o6));
`endif
  wire u_p30_g1_o5, u_p30_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc482c840382114b8)) u_p30_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g1_o5), .O6(u_p30_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hc482c840382114b8)) u_p30_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g1_o5), .o6(u_p30_g1_o6));
`endif
  wire u_p30_g2_o5, u_p30_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h23907df248658005)) u_p30_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g2_o5), .O6(u_p30_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h23907df248658005)) u_p30_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g2_o5), .o6(u_p30_g2_o6));
`endif
  wire u_p30_g3_o5, u_p30_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2c04c05452b83028)) u_p30_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g3_o5), .O6(u_p30_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h2c04c05452b83028)) u_p30_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g3_o5), .o6(u_p30_g3_o6));
`endif
  wire u_p30_g4_o5, u_p30_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0612449f18e01800)) u_p30_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g4_o5), .O6(u_p30_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0612449f18e01800)) u_p30_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g4_o5), .o6(u_p30_g4_o6));
`endif
  wire u_p30_g5_o5, u_p30_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc0d592000d0a653b)) u_p30_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g5_o5), .O6(u_p30_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hc0d592000d0a653b)) u_p30_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g5_o5), .o6(u_p30_g5_o6));
`endif
  wire u_p30_g6_o5, u_p30_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha108160008e760c0)) u_p30_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g6_o5), .O6(u_p30_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'ha108160008e760c0)) u_p30_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g6_o5), .o6(u_p30_g6_o6));
`endif
  wire u_p30_g7_o5, u_p30_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha968167012108106)) u_p30_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p30_g7_o5), .O6(u_p30_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'ha968167012108106)) u_p30_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p30_g7_o5), .o6(u_p30_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h24020a01139ce48a)) u_p31_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g0_o5), .O6(u_p31_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h24020a01139ce48a)) u_p31_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g0_o5), .o6(u_p31_g0_o6));
`endif
  wire u_p31_g1_o5, u_p31_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4570a24012004009)) u_p31_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g1_o5), .O6(u_p31_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h4570a24012004009)) u_p31_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g1_o5), .o6(u_p31_g1_o6));
`endif
  wire u_p31_g2_o5, u_p31_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8c1011220223cc04)) u_p31_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g2_o5), .O6(u_p31_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h8c1011220223cc04)) u_p31_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g2_o5), .o6(u_p31_g2_o6));
`endif
  wire u_p31_g3_o5, u_p31_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a054018505ab124)) u_p31_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g3_o5), .O6(u_p31_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a054018505ab124)) u_p31_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g3_o5), .o6(u_p31_g3_o6));
`endif
  wire u_p31_g4_o5, u_p31_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h48c01a40251e4591)) u_p31_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g4_o5), .O6(u_p31_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h48c01a40251e4591)) u_p31_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g4_o5), .o6(u_p31_g4_o6));
`endif
  wire u_p31_g5_o5, u_p31_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4d14485380608204)) u_p31_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g5_o5), .O6(u_p31_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h4d14485380608204)) u_p31_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g5_o5), .o6(u_p31_g5_o6));
`endif
  wire u_p31_g6_o5, u_p31_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0120a8c6400e0211)) u_p31_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g6_o5), .O6(u_p31_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0120a8c6400e0211)) u_p31_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g6_o5), .o6(u_p31_g6_o6));
`endif
  wire u_p31_g7_o5, u_p31_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10914106cc08b6f0)) u_p31_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p31_g7_o5), .O6(u_p31_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h10914106cc08b6f0)) u_p31_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p31_g7_o5), .o6(u_p31_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h014b2f1d46b09020)) u_p32_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g0_o5), .O6(u_p32_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h014b2f1d46b09020)) u_p32_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g0_o5), .o6(u_p32_g0_o6));
`endif
  wire u_p32_g1_o5, u_p32_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf809b0c404804713)) u_p32_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g1_o5), .O6(u_p32_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hf809b0c404804713)) u_p32_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g1_o5), .o6(u_p32_g1_o6));
`endif
  wire u_p32_g2_o5, u_p32_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc32092042cd72979)) u_p32_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g2_o5), .O6(u_p32_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'hc32092042cd72979)) u_p32_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g2_o5), .o6(u_p32_g2_o6));
`endif
  wire u_p32_g3_o5, u_p32_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc1f834f32006c808)) u_p32_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g3_o5), .O6(u_p32_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'hc1f834f32006c808)) u_p32_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g3_o5), .o6(u_p32_g3_o6));
`endif
  wire u_p32_g4_o5, u_p32_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h81b0094026006480)) u_p32_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g4_o5), .O6(u_p32_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h81b0094026006480)) u_p32_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g4_o5), .o6(u_p32_g4_o6));
`endif
  wire u_p32_g5_o5, u_p32_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5905454820d28ab0)) u_p32_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g5_o5), .O6(u_p32_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h5905454820d28ab0)) u_p32_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g5_o5), .o6(u_p32_g5_o6));
`endif
  wire u_p32_g6_o5, u_p32_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h42c1e40e151e02a0)) u_p32_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g6_o5), .O6(u_p32_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h42c1e40e151e02a0)) u_p32_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g6_o5), .o6(u_p32_g6_o6));
`endif
  wire u_p32_g7_o5, u_p32_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h653347a408cc1808)) u_p32_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p32_g7_o5), .O6(u_p32_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h653347a408cc1808)) u_p32_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p32_g7_o5), .o6(u_p32_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h46b03022914e445d)) u_p33_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g0_o5), .O6(u_p33_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h46b03022914e445d)) u_p33_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g0_o5), .o6(u_p33_g0_o6));
`endif
  wire u_p33_g1_o5, u_p33_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h07004f93f0658040)) u_p33_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g1_o5), .O6(u_p33_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h07004f93f0658040)) u_p33_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g1_o5), .o6(u_p33_g1_o6));
`endif
  wire u_p33_g2_o5, u_p33_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3cfe389bc3008404)) u_p33_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g2_o5), .O6(u_p33_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h3cfe389bc3008404)) u_p33_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g2_o5), .o6(u_p33_g2_o6));
`endif
  wire u_p33_g3_o5, u_p33_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12878828cd7826d5)) u_p33_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g3_o5), .O6(u_p33_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h12878828cd7826d5)) u_p33_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g3_o5), .o6(u_p33_g3_o6));
`endif
  wire u_p33_g4_o5, u_p33_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h84674bb803902443)) u_p33_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g4_o5), .O6(u_p33_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h84674bb803902443)) u_p33_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g4_o5), .o6(u_p33_g4_o6));
`endif
  wire u_p33_g5_o5, u_p33_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc0edf3c615000c29)) u_p33_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g5_o5), .O6(u_p33_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hc0edf3c615000c29)) u_p33_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g5_o5), .o6(u_p33_g5_o6));
`endif
  wire u_p33_g6_o5, u_p33_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he400958119f36a5e)) u_p33_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g6_o5), .O6(u_p33_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'he400958119f36a5e)) u_p33_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g6_o5), .o6(u_p33_g6_o6));
`endif
  wire u_p33_g7_o5, u_p33_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0d6216907004a105)) u_p33_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p33_g7_o5), .O6(u_p33_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0d6216907004a105)) u_p33_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p33_g7_o5), .o6(u_p33_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h194f4c1de69031a2)) u_p34_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g0_o5), .O6(u_p34_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h194f4c1de69031a2)) u_p34_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g0_o5), .o6(u_p34_g0_o6));
`endif
  wire u_p34_g1_o5, u_p34_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf88580c807521f31)) u_p34_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g1_o5), .O6(u_p34_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hf88580c807521f31)) u_p34_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g1_o5), .o6(u_p34_g1_o6));
`endif
  wire u_p34_g2_o5, u_p34_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc300d40434ff08f8)) u_p34_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g2_o5), .O6(u_p34_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'hc300d40434ff08f8)) u_p34_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g2_o5), .o6(u_p34_g2_o6));
`endif
  wire u_p34_g3_o5, u_p34_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8d68345712078aa8)) u_p34_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g3_o5), .O6(u_p34_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h8d68345712078aa8)) u_p34_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g3_o5), .o6(u_p34_g3_o6));
`endif
  wire u_p34_g4_o5, u_p34_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6fb47c8310018234)) u_p34_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g4_o5), .O6(u_p34_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h6fb47c8310018234)) u_p34_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g4_o5), .o6(u_p34_g4_o6));
`endif
  wire u_p34_g5_o5, u_p34_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02c24a995d29b566)) u_p34_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g5_o5), .O6(u_p34_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h02c24a995d29b566)) u_p34_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g5_o5), .o6(u_p34_g5_o6));
`endif
  wire u_p34_g6_o5, u_p34_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h25160912ca40f64d)) u_p34_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g6_o5), .O6(u_p34_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h25160912ca40f64d)) u_p34_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g6_o5), .o6(u_p34_g6_o6));
`endif
  wire u_p34_g7_o5, u_p34_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h08445adad5a30500)) u_p34_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p34_g7_o5), .O6(u_p34_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h08445adad5a30500)) u_p34_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p34_g7_o5), .o6(u_p34_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h66b030e0914b4c1d)) u_p35_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g0_o5), .O6(u_p35_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h66b030e0914b4c1d)) u_p35_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g0_o5), .o6(u_p35_g0_o6));
`endif
  wire u_p35_g1_o5, u_p35_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h07120f31d885c0c0)) u_p35_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g1_o5), .O6(u_p35_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h07120f31d885c0c0)) u_p35_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g1_o5), .o6(u_p35_g1_o6));
`endif
  wire u_p35_g2_o5, u_p35_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3cfe08fac300c404)) u_p35_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g2_o5), .O6(u_p35_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h3cfe08fac300c404)) u_p35_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g2_o5), .o6(u_p35_g2_o6));
`endif
  wire u_p35_g3_o5, u_p35_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1207cb08ad683477)) u_p35_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g3_o5), .O6(u_p35_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h1207cb08ad683477)) u_p35_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g3_o5), .o6(u_p35_g3_o6));
`endif
  wire u_p35_g4_o5, u_p35_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6bf065838403103c)) u_p35_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g4_o5), .O6(u_p35_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h6bf065838403103c)) u_p35_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g4_o5), .o6(u_p35_g4_o6));
`endif
  wire u_p35_g5_o5, u_p35_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00c24a195c19a546)) u_p35_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g5_o5), .O6(u_p35_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h00c24a195c19a546)) u_p35_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g5_o5), .o6(u_p35_g5_o6));
`endif
  wire u_p35_g6_o5, u_p35_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h35be49b08a40b24f)) u_p35_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g6_o5), .O6(u_p35_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h35be49b08a40b24f)) u_p35_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g6_o5), .o6(u_p35_g6_o6));
`endif
  wire u_p35_g7_o5, u_p35_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1a559a6d45aa2400)) u_p35_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p35_g7_o5), .O6(u_p35_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h1a559a6d45aa2400)) u_p35_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p35_g7_o5), .o6(u_p35_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h094b4e1e66b01020)) u_p36_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g0_o5), .O6(u_p36_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h094b4e1e66b01020)) u_p36_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g0_o5), .o6(u_p36_g0_o6));
`endif
  wire u_p36_g1_o5, u_p36_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he80520c007781f3f)) u_p36_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g1_o5), .O6(u_p36_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'he80520c007781f3f)) u_p36_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g1_o5), .o6(u_p36_g1_o6));
`endif
  wire u_p36_g2_o5, u_p36_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc361d4042c9e2a18)) u_p36_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g2_o5), .O6(u_p36_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'hc361d4042c9e2a18)) u_p36_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g2_o5), .o6(u_p36_g2_o6));
`endif
  wire u_p36_g3_o5, u_p36_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8978205742868808)) u_p36_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g3_o5), .O6(u_p36_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h8978205742868808)) u_p36_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g3_o5), .o6(u_p36_g3_o6));
`endif
  wire u_p36_g4_o5, u_p36_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h800b927c6b746582)) u_p36_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g4_o5), .O6(u_p36_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h800b927c6b746582)) u_p36_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g4_o5), .o6(u_p36_g4_o6));
`endif
  wire u_p36_g5_o5, u_p36_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5f3c9526a0c24a98)) u_p36_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g5_o5), .O6(u_p36_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h5f3c9526a0c24a98)) u_p36_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g5_o5), .o6(u_p36_g5_o6));
`endif
  wire u_p36_g6_o5, u_p36_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a40b24e35be40b0)) u_p36_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g6_o5), .O6(u_p36_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a40b24e35be40b0)) u_p36_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g6_o5), .o6(u_p36_g6_o6));
`endif
  wire u_p36_g7_o5, u_p36_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h45aa24000a449b2c)) u_p36_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p36_g7_o5), .O6(u_p36_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h45aa24000a449b2c)) u_p36_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p36_g7_o5), .o6(u_p36_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h88074f4542a09020)) u_p37_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g0_o5), .O6(u_p37_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h88074f4542a09020)) u_p37_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g0_o5), .o6(u_p37_g0_o6));
`endif
  wire u_p37_g1_o5, u_p37_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf047a0400a08573d)) u_p37_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g1_o5), .O6(u_p37_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hf047a0400a08573d)) u_p37_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g1_o5), .o6(u_p37_g1_o6));
`endif
  wire u_p37_g2_o5, u_p37_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc10094663a9f0890)) u_p37_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g2_o5), .O6(u_p37_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'hc10094663a9f0890)) u_p37_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g2_o5), .o6(u_p37_g2_o6));
`endif
  wire u_p37_g3_o5, u_p37_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8860641112878068)) u_p37_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g3_o5), .O6(u_p37_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h8860641112878068)) u_p37_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g3_o5), .o6(u_p37_g3_o6));
`endif
  wire u_p37_g4_o5, u_p37_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0088384524660332)) u_p37_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g4_o5), .O6(u_p37_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0088384524660332)) u_p37_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g4_o5), .o6(u_p37_g4_o6));
`endif
  wire u_p37_g5_o5, u_p37_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1d004c2800f3b243)) u_p37_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g5_o5), .O6(u_p37_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h1d004c2800f3b243)) u_p37_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g5_o5), .o6(u_p37_g5_o6));
`endif
  wire u_p37_g6_o5, u_p37_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1220601ee50413a1)) u_p37_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g6_o5), .O6(u_p37_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h1220601ee50413a1)) u_p37_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g6_o5), .o6(u_p37_g6_o6));
`endif
  wire u_p37_g7_o5, u_p37_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h600525e20e209a10)) u_p37_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p37_g7_o5), .O6(u_p37_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h600525e20e209a10)) u_p37_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p37_g7_o5), .o6(u_p37_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h6b80b30284470cdd)) u_p38_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g0_o5), .O6(u_p38_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h6b80b30284470cdd)) u_p38_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g0_o5), .o6(u_p38_g0_o6));
`endif
  wire u_p38_g1_o5, u_p38_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h25022b3bd0e1c400)) u_p38_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g1_o5), .O6(u_p38_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h25022b3bd0e1c400)) u_p38_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g1_o5), .o6(u_p38_g1_o6));
`endif
  wire u_p38_g2_o5, u_p38_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3cfe09d801006602)) u_p38_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g2_o5), .O6(u_p38_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h3cfe09d801006602)) u_p38_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g2_o5), .o6(u_p38_g2_o6));
`endif
  wire u_p38_g3_o5, u_p38_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12536888ed881452)) u_p38_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g3_o5), .O6(u_p38_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h12536888ed881452)) u_p38_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g3_o5), .o6(u_p38_g3_o6));
`endif
  wire u_p38_g4_o5, u_p38_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7778e48280010035)) u_p38_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g4_o5), .O6(u_p38_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h7778e48280010035)) u_p38_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g4_o5), .o6(u_p38_g4_o6));
`endif
  wire u_p38_g5_o5, u_p38_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h82805b0c2d0c2443)) u_p38_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g5_o5), .O6(u_p38_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h82805b0c2d0c2443)) u_p38_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g5_o5), .o6(u_p38_g5_o6));
`endif
  wire u_p38_g6_o5, u_p38_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h601f548182608156)) u_p38_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g6_o5), .O6(u_p38_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h601f548182608156)) u_p38_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g6_o5), .o6(u_p38_g6_o6));
`endif
  wire u_p38_g7_o5, u_p38_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0e0d926c51926001)) u_p38_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p38_g7_o5), .O6(u_p38_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0e0d926c51926001)) u_p38_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p38_g7_o5), .o6(u_p38_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h09440e02001210b0)) u_p39_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g0_o5), .O6(u_p39_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h09440e02001210b0)) u_p39_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g0_o5), .o6(u_p39_g0_o6));
`endif
  wire u_p39_g1_o5, u_p39_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he00b405010209b2f)) u_p39_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g1_o5), .O6(u_p39_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'he00b405010209b2f)) u_p39_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g1_o5), .o6(u_p39_g1_o6));
`endif
  wire u_p39_g2_o5, u_p39_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc02044042c142821)) u_p39_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g2_o5), .O6(u_p39_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'hc02044042c142821)) u_p39_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g2_o5), .o6(u_p39_g2_o6));
`endif
  wire u_p39_g3_o5, u_p39_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8141331500800808)) u_p39_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g3_o5), .O6(u_p39_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h8141331500800808)) u_p39_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g3_o5), .o6(u_p39_g3_o6));
`endif
  wire u_p39_g4_o5, u_p39_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4b48e08b84031234)) u_p39_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g4_o5), .O6(u_p39_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h4b48e08b84031234)) u_p39_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g4_o5), .o6(u_p39_g4_o6));
`endif
  wire u_p39_g5_o5, u_p39_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00524c101ca9b007)) u_p39_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g5_o5), .O6(u_p39_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h00524c101ca9b007)) u_p39_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g5_o5), .o6(u_p39_g5_o6));
`endif
  wire u_p39_g6_o5, u_p39_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h75be40908a40bb07)) u_p39_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g6_o5), .O6(u_p39_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h75be40908a40bb07)) u_p39_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g6_o5), .o6(u_p39_g6_o6));
`endif
  wire u_p39_g7_o5, u_p39_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a45997c45aa4480)) u_p39_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p39_g7_o5), .O6(u_p39_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a45997c45aa4480)) u_p39_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p39_g7_o5), .o6(u_p39_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h410b300528640a4a)) u_p40_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g0_o5), .O6(u_p40_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h410b300528640a4a)) u_p40_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g0_o5), .o6(u_p40_g0_o6));
`endif
  wire u_p40_g1_o5, u_p40_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h55101801282364e4)) u_p40_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g1_o5), .O6(u_p40_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h55101801282364e4)) u_p40_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g1_o5), .o6(u_p40_g1_o6));
`endif
  wire u_p40_g2_o5, u_p40_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2d10e01e52cc16e1)) u_p40_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g2_o5), .O6(u_p40_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h2d10e01e52cc16e1)) u_p40_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g2_o5), .o6(u_p40_g2_o6));
`endif
  wire u_p40_g3_o5, u_p40_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h260340c359d88134)) u_p40_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g3_o5), .O6(u_p40_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h260340c359d88134)) u_p40_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g3_o5), .o6(u_p40_g3_o6));
`endif
  wire u_p40_g4_o5, u_p40_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h002110300a44e90a)) u_p40_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g4_o5), .O6(u_p40_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h002110300a44e90a)) u_p40_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g4_o5), .o6(u_p40_g4_o6));
`endif
  wire u_p40_g5_o5, u_p40_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0828902620026899)) u_p40_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g5_o5), .O6(u_p40_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0828902620026899)) u_p40_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g5_o5), .o6(u_p40_g5_o6));
`endif
  wire u_p40_g6_o5, u_p40_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a412e8805b60030)) u_p40_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g6_o5), .O6(u_p40_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a412e8805b60030)) u_p40_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g6_o5), .o6(u_p40_g6_o6));
`endif
  wire u_p40_g7_o5, u_p40_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h65a805001a103806)) u_p40_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p40_g7_o5), .O6(u_p40_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h65a805001a103806)) u_p40_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p40_g7_o5), .o6(u_p40_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h73a9c0048800124a)) u_p41_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g0_o5), .O6(u_p41_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h73a9c0048800124a)) u_p41_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g0_o5), .o6(u_p41_g0_o6));
`endif
  wire u_p41_g1_o5, u_p41_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01285a8df4472060)) u_p41_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g1_o5), .O6(u_p41_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h01285a8df4472060)) u_p41_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g1_o5), .o6(u_p41_g1_o6));
`endif
  wire u_p41_g2_o5, u_p41_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h786741a183001242)) u_p41_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g2_o5), .O6(u_p41_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h786741a183001242)) u_p41_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g2_o5), .o6(u_p41_g2_o6));
`endif
  wire u_p41_g3_o5, u_p41_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4210b02601000011)) u_p41_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g3_o5), .O6(u_p41_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h4210b02601000011)) u_p41_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g3_o5), .o6(u_p41_g3_o6));
`endif
  wire u_p41_g4_o5, u_p41_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0144698a90011221)) u_p41_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g4_o5), .O6(u_p41_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0144698a90011221)) u_p41_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g4_o5), .o6(u_p41_g4_o6));
`endif
  wire u_p41_g5_o5, u_p41_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0003041158a41106)) u_p41_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g5_o5), .O6(u_p41_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0003041158a41106)) u_p41_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g5_o5), .o6(u_p41_g5_o6));
`endif
  wire u_p41_g6_o5, u_p41_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h92e600d00400b422)) u_p41_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g6_o5), .O6(u_p41_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h92e600d00400b422)) u_p41_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g6_o5), .o6(u_p41_g6_o6));
`endif
  wire u_p41_g7_o5, u_p41_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h131481b52c220440)) u_p41_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p41_g7_o5), .O6(u_p41_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h131481b52c220440)) u_p41_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p41_g7_o5), .o6(u_p41_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'he2300025094c6c1a)) u_p42_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g0_o5), .O6(u_p42_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'he2300025094c6c1a)) u_p42_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g0_o5), .o6(u_p42_g0_o6));
`endif
  wire u_p42_g1_o5, u_p42_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9024090d684120f0)) u_p42_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g1_o5), .O6(u_p42_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h9024090d684120f0)) u_p42_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g1_o5), .o6(u_p42_g1_o6));
`endif
  wire u_p42_g2_o5, u_p42_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0e98081091210400)) u_p42_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g2_o5), .O6(u_p42_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0e98081091210400)) u_p42_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g2_o5), .o6(u_p42_g2_o6));
`endif
  wire u_p42_g3_o5, u_p42_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20b2848890403110)) u_p42_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g3_o5), .O6(u_p42_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h20b2848890403110)) u_p42_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g3_o5), .o6(u_p42_g3_o6));
`endif
  wire u_p42_g4_o5, u_p42_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h801143210f60a082)) u_p42_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g4_o5), .O6(u_p42_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h801143210f60a082)) u_p42_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g4_o5), .o6(u_p42_g4_o6));
`endif
  wire u_p42_g5_o5, u_p42_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h58e4a851011847a8)) u_p42_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g5_o5), .O6(u_p42_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h58e4a851011847a8)) u_p42_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g5_o5), .o6(u_p42_g5_o6));
`endif
  wire u_p42_g6_o5, u_p42_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4510992e00ee46c0)) u_p42_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g6_o5), .O6(u_p42_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h4510992e00ee46c0)) u_p42_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g6_o5), .o6(u_p42_g6_o6));
`endif
  wire u_p42_g7_o5, u_p42_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h40a240008214b964)) u_p42_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p42_g7_o5), .O6(u_p42_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h40a240008214b964)) u_p42_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p42_g7_o5), .o6(u_p42_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h02b0110509438418)) u_p43_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g0_o5), .O6(u_p43_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h02b0110509438418)) u_p43_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g0_o5), .o6(u_p43_g0_o6));
`endif
  wire u_p43_g1_o5, u_p43_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10004d0c285900f0)) u_p43_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g1_o5), .O6(u_p43_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h10004d0c285900f0)) u_p43_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g1_o5), .o6(u_p43_g1_o6));
`endif
  wire u_p43_g2_o5, u_p43_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6e1e180881612004)) u_p43_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g2_o5), .O6(u_p43_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h6e1e180881612004)) u_p43_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g2_o5), .o6(u_p43_g2_o6));
`endif
  wire u_p43_g3_o5, u_p43_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h40228ea896407110)) u_p43_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g3_o5), .O6(u_p43_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h40228ea896407110)) u_p43_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g3_o5), .o6(u_p43_g3_o6));
`endif
  wire u_p43_g4_o5, u_p43_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9423903063d46302)) u_p43_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g4_o5), .O6(u_p43_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h9423903063d46302)) u_p43_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g4_o5), .o6(u_p43_g4_o6));
`endif
  wire u_p43_g5_o5, u_p43_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5808952620434a99)) u_p43_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g5_o5), .O6(u_p43_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h5808952620434a99)) u_p43_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g5_o5), .o6(u_p43_g5_o6));
`endif
  wire u_p43_g6_o5, u_p43_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0841a64a712a0030)) u_p43_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g6_o5), .O6(u_p43_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0841a64a712a0030)) u_p43_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g6_o5), .o6(u_p43_g6_o6));
`endif
  wire u_p43_g7_o5, u_p43_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h642104401a501a25)) u_p43_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p43_g7_o5), .O6(u_p43_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h642104401a501a25)) u_p43_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p43_g7_o5), .o6(u_p43_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'ha41003610b24ec9a)) u_p44_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g0_o5), .O6(u_p44_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha41003610b24ec9a)) u_p44_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g0_o5), .o6(u_p44_g0_o6));
`endif
  wire u_p44_g1_o5, u_p44_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd42581000b0210bb)) u_p44_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g1_o5), .O6(u_p44_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hd42581000b0210bb)) u_p44_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g1_o5), .o6(u_p44_g1_o6));
`endif
  wire u_p44_g2_o5, u_p44_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4a009f0b903660c0)) u_p44_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g2_o5), .O6(u_p44_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h4a009f0b903660c0)) u_p44_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g2_o5), .o6(u_p44_g2_o6));
`endif
  wire u_p44_g3_o5, u_p44_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h29a38226104c30d9)) u_p44_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g3_o5), .O6(u_p44_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h29a38226104c30d9)) u_p44_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g3_o5), .o6(u_p44_g3_o6));
`endif
  wire u_p44_g4_o5, u_p44_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00b20530804ce0ca)) u_p44_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g4_o5), .O6(u_p44_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h00b20530804ce0ca)) u_p44_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g4_o5), .o6(u_p44_g4_o6));
`endif
  wire u_p44_g5_o5, u_p44_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0988100f00104530)) u_p44_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g5_o5), .O6(u_p44_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0988100f00104530)) u_p44_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g5_o5), .o6(u_p44_g5_o6));
`endif
  wire u_p44_g6_o5, u_p44_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h80009803201e408c)) u_p44_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g6_o5), .O6(u_p44_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h80009803201e408c)) u_p44_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g6_o5), .o6(u_p44_g6_o6));
`endif
  wire u_p44_g7_o5, u_p44_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h45a3c00082500130)) u_p44_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p44_g7_o5), .O6(u_p44_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h45a3c00082500130)) u_p44_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p44_g7_o5), .o6(u_p44_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h09054c9ae2100325)) u_p45_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g0_o5), .O6(u_p45_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h09054c9ae2100325)) u_p45_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g0_o5), .o6(u_p45_g0_o6));
`endif
  wire u_p45_g1_o5, u_p45_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h28022090d6640b01)) u_p45_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g1_o5), .O6(u_p45_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h28022090d6640b01)) u_p45_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g1_o5), .o6(u_p45_g1_o6));
`endif
  wire u_p45_g2_o5, u_p45_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h916100a02e9a991a)) u_p45_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g2_o5), .O6(u_p45_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h916100a02e9a991a)) u_p45_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g2_o5), .o6(u_p45_g2_o6));
`endif
  wire u_p45_g3_o5, u_p45_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h94c831112026ce88)) u_p45_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g3_o5), .O6(u_p45_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h94c831112026ce88)) u_p45_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g3_o5), .o6(u_p45_g3_o6));
`endif
  wire u_p45_g4_o5, u_p45_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0344210214131231)) u_p45_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g4_o5), .O6(u_p45_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0344210214131231)) u_p45_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g4_o5), .o6(u_p45_g4_o6));
`endif
  wire u_p45_g5_o5, u_p45_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0006289058289006)) u_p45_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g5_o5), .O6(u_p45_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0006289058289006)) u_p45_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g5_o5), .o6(u_p45_g5_o6));
`endif
  wire u_p45_g6_o5, u_p45_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h103a00900800b408)) u_p45_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g6_o5), .O6(u_p45_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h103a00900800b408)) u_p45_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g6_o5), .o6(u_p45_g6_o6));
`endif
  wire u_p45_g7_o5, u_p45_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1010911f64a04440)) u_p45_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p45_g7_o5), .O6(u_p45_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h1010911f64a04440)) u_p45_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p45_g7_o5), .o6(u_p45_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h8c44005822203385)) u_p46_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g0_o5), .O6(u_p46_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h8c44005822203385)) u_p46_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g0_o5), .o6(u_p46_g0_o6));
`endif
  wire u_p46_g1_o5, u_p46_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h000124b041001809)) u_p46_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g1_o5), .O6(u_p46_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h000124b041001809)) u_p46_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g1_o5), .o6(u_p46_g1_o6));
`endif
  wire u_p46_g2_o5, u_p46_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h000107013c1e6088)) u_p46_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g2_o5), .O6(u_p46_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h000107013c1e6088)) u_p46_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g2_o5), .o6(u_p46_g2_o6));
`endif
  wire u_p46_g3_o5, u_p46_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h05003802205040a8)) u_p46_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g3_o5), .O6(u_p46_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h05003802205040a8)) u_p46_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g3_o5), .o6(u_p46_g3_o6));
`endif
  wire u_p46_g4_o5, u_p46_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h41dce08e80220430)) u_p46_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g4_o5), .O6(u_p46_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h41dce08e80220430)) u_p46_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g4_o5), .o6(u_p46_g4_o6));
`endif
  wire u_p46_g5_o5, u_p46_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0041419848a0b046)) u_p46_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g5_o5), .O6(u_p46_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0041419848a0b046)) u_p46_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g5_o5), .o6(u_p46_g5_o6));
`endif
  wire u_p46_g6_o5, u_p46_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h60aa40100840b006)) u_p46_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g6_o5), .O6(u_p46_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h60aa40100840b006)) u_p46_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g6_o5), .o6(u_p46_g6_o6));
`endif
  wire u_p46_g7_o5, u_p46_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0200a82621a20400)) u_p46_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p46_g7_o5), .O6(u_p46_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0200a82621a20400)) u_p46_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p46_g7_o5), .o6(u_p46_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h19450a4a42000005)) u_p47_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g0_o5), .O6(u_p47_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h19450a4a42000005)) u_p47_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g0_o5), .o6(u_p47_g0_o6));
`endif
  wire u_p47_g1_o5, u_p47_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h649160900b288a0d)) u_p47_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g1_o5), .O6(u_p47_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h649160900b288a0d)) u_p47_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g1_o5), .o6(u_p47_g1_o6));
`endif
  wire u_p47_g2_o5, u_p47_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h410180062ed01a11)) u_p47_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g2_o5), .O6(u_p47_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h410180062ed01a11)) u_p47_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g2_o5), .o6(u_p47_g2_o6));
`endif
  wire u_p47_g3_o5, u_p47_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h88412211408ac488)) u_p47_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g3_o5), .O6(u_p47_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h88412211408ac488)) u_p47_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g3_o5), .o6(u_p47_g3_o6));
`endif
  wire u_p47_g4_o5, u_p47_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4800f88001900722)) u_p47_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g4_o5), .O6(u_p47_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h4800f88001900722)) u_p47_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g4_o5), .o6(u_p47_g4_o6));
`endif
  wire u_p47_g5_o5, u_p47_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h86b04f02684530b1)) u_p47_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g5_o5), .O6(u_p47_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h86b04f02684530b1)) u_p47_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g5_o5), .o6(u_p47_g5_o6));
`endif
  wire u_p47_g6_o5, u_p47_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0014208093208217)) u_p47_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g6_o5), .O6(u_p47_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0014208093208217)) u_p47_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g6_o5), .o6(u_p47_g6_o6));
`endif
  wire u_p47_g7_o5, u_p47_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2a440140018a84a1)) u_p47_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p47_g7_o5), .O6(u_p47_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h2a440140018a84a1)) u_p47_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p47_g7_o5), .o6(u_p47_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h10624400ec18a222)) u_p48_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g0_o5), .O6(u_p48_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h10624400ec18a222)) u_p48_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g0_o5), .o6(u_p48_g0_o6));
`endif
  wire u_p48_g1_o5, u_p48_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h98a041ce6755ae31)) u_p48_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g1_o5), .O6(u_p48_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h98a041ce6755ae31)) u_p48_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g1_o5), .o6(u_p48_g1_o6));
`endif
  wire u_p48_g2_o5, u_p48_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2201648510ba8b72)) u_p48_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g2_o5), .O6(u_p48_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h2201648510ba8b72)) u_p48_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g2_o5), .o6(u_p48_g2_o6));
`endif
  wire u_p48_g3_o5, u_p48_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2d80b45ed2754aa1)) u_p48_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g3_o5), .O6(u_p48_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h2d80b45ed2754aa1)) u_p48_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g3_o5), .o6(u_p48_g3_o6));
`endif
  wire u_p48_g4_o5, u_p48_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h070fe49bf8501b00)) u_p48_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g4_o5), .O6(u_p48_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h070fe49bf8501b00)) u_p48_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g4_o5), .o6(u_p48_g4_o6));
`endif
  wire u_p48_g5_o5, u_p48_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0e508fafc1af6050)) u_p48_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g5_o5), .O6(u_p48_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0e508fafc1af6050)) u_p48_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g5_o5), .o6(u_p48_g5_o6));
`endif
  wire u_p48_g6_o5, u_p48_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1d702a10628b95a9)) u_p48_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g6_o5), .O6(u_p48_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h1d702a10628b95a9)) u_p48_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g6_o5), .o6(u_p48_g6_o6));
`endif
  wire u_p48_g7_o5, u_p48_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb18c2dc90e73d236)) u_p48_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p48_g7_o5), .O6(u_p48_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'hb18c2dc90e73d236)) u_p48_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p48_g7_o5), .o6(u_p48_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'he69090a21163445d)) u_p49_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g0_o5), .O6(u_p49_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'he69090a21163445d)) u_p49_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g0_o5), .o6(u_p49_g0_o6));
`endif
  wire u_p49_g1_o5, u_p49_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h07510f33b8a4d0cc)) u_p49_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g1_o5), .O6(u_p49_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h07510f33b8a4d0cc)) u_p49_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g1_o5), .o6(u_p49_g1_o6));
`endif
  wire u_p49_g2_o5, u_p49_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20fe1a7acb014405)) u_p49_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g2_o5), .O6(u_p49_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h20fe1a7acb014405)) u_p49_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g2_o5), .o6(u_p49_g2_o6));
`endif
  wire u_p49_g3_o5, u_p49_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7a174b8885c81457)) u_p49_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g3_o5), .O6(u_p49_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h7a174b8885c81457)) u_p49_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g3_o5), .o6(u_p49_g3_o6));
`endif
  wire u_p49_g4_o5, u_p49_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h88070e3e57b030c0)) u_p49_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g4_o5), .O6(u_p49_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h88070e3e57b030c0)) u_p49_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g4_o5), .o6(u_p49_g4_o6));
`endif
  wire u_p49_g5_o5, u_p49_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hef19b0d210a04e0d)) u_p49_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g5_o5), .O6(u_p49_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hef19b0d210a04e0d)) u_p49_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g5_o5), .o6(u_p49_g5_o6));
`endif
  wire u_p49_g6_o5, u_p49_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8020b3663c9f4c99)) u_p49_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g6_o5), .O6(u_p49_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8020b3663c9f4c99)) u_p49_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g6_o5), .o6(u_p49_g6_o6));
`endif
  wire u_p49_g7_o5, u_p49_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h812645513e809a0e)) u_p49_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p49_g7_o5), .O6(u_p49_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h812645513e809a0e)) u_p49_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p49_g7_o5), .o6(u_p49_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h42b03320a94f4c9c)) u_p50_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g0_o5), .O6(u_p50_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h42b03320a94f4c9c)) u_p50_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g0_o5), .o6(u_p50_g0_o6));
`endif
  wire u_p50_g1_o5, u_p50_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h07001f3dd021c0c0)) u_p50_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g1_o5), .O6(u_p50_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h07001f3dd021c0c0)) u_p50_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g1_o5), .o6(u_p50_g1_o6));
`endif
  wire u_p50_g2_o5, u_p50_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3cde2998c3009405)) u_p50_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g2_o5), .O6(u_p50_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h3cde2998c3009405)) u_p50_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g2_o5), .o6(u_p50_g2_o6));
`endif
  wire u_p50_g3_o5, u_p50_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1607c00889682256)) u_p50_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g3_o5), .O6(u_p50_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h1607c00889682256)) u_p50_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g3_o5), .o6(u_p50_g3_o6));
`endif
  wire u_p50_g4_o5, u_p50_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6b146f9790019060)) u_p50_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g4_o5), .O6(u_p50_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h6b146f9790019060)) u_p50_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g4_o5), .o6(u_p50_g4_o6));
`endif
  wire u_p50_g5_o5, u_p50_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20420ad01f080526)) u_p50_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g5_o5), .O6(u_p50_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h20420ad01f080526)) u_p50_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g5_o5), .o6(u_p50_g5_o6));
`endif
  wire u_p50_g6_o5, u_p50_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h35b101104a40ba4f)) u_p50_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g6_o5), .O6(u_p50_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h35b101104a40ba4f)) u_p50_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g6_o5), .o6(u_p50_g6_o6));
`endif
  wire u_p50_g7_o5, u_p50_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a5170b575aa8500)) u_p50_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p50_g7_o5), .O6(u_p50_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a5170b575aa8500)) u_p50_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p50_g7_o5), .o6(u_p50_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h894ec40842b03120)) u_p51_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g0_o5), .O6(u_p51_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h894ec40842b03120)) u_p51_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g0_o5), .o6(u_p51_g0_o6));
`endif
  wire u_p51_g1_o5, u_p51_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha861404007040b09)) u_p51_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g1_o5), .O6(u_p51_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'ha861404007040b09)) u_p51_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g1_o5), .o6(u_p51_g1_o6));
`endif
  wire u_p51_g2_o5, u_p51_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc20096043cde2998)) u_p51_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g2_o5), .O6(u_p51_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'hc20096043cde2998)) u_p51_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g2_o5), .o6(u_p51_g2_o6));
`endif
  wire u_p51_g3_o5, u_p51_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h89a8231452064009)) u_p51_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g3_o5), .O6(u_p51_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h89a8231452064009)) u_p51_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g3_o5), .o6(u_p51_g3_o6));
`endif
  wire u_p51_g4_o5, u_p51_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h822032d8001f0807)) u_p51_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g4_o5), .O6(u_p51_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h822032d8001f0807)) u_p51_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g4_o5), .o6(u_p51_g4_o6));
`endif
  wire u_p51_g5_o5, u_p51_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00acd4600d42088b)) u_p51_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g5_o5), .O6(u_p51_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h00acd4600d42088b)) u_p51_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g5_o5), .o6(u_p51_g5_o6));
`endif
  wire u_p51_g6_o5, u_p51_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h680f2c8900700056)) u_p51_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g6_o5), .O6(u_p51_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h680f2c8900700056)) u_p51_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g6_o5), .o6(u_p51_g6_o6));
`endif
  wire u_p51_g7_o5, u_p51_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a29822880066882)) u_p51_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p51_g7_o5), .O6(u_p51_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a29822880066882)) u_p51_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p51_g7_o5), .o6(u_p51_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h4690302298430e1d)) u_p52_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g0_o5), .O6(u_p52_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h4690302298430e1d)) u_p52_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g0_o5), .o6(u_p52_g0_o6));
`endif
  wire u_p52_g1_o5, u_p52_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h07000b2dd829c0c0)) u_p52_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g1_o5), .O6(u_p52_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h07000b2dd829c0c0)) u_p52_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g1_o5), .o6(u_p52_g1_o6));
`endif
  wire u_p52_g2_o5, u_p52_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3cfe0990c301c606)) u_p52_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g2_o5), .O6(u_p52_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h3cfe0990c301c606)) u_p52_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g2_o5), .o6(u_p52_g2_o6));
`endif
  wire u_p52_g3_o5, u_p52_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1217c8088d283414)) u_p52_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g3_o5), .O6(u_p52_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h1217c8088d283414)) u_p52_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g3_o5), .o6(u_p52_g3_o6));
`endif
  wire u_p52_g4_o5, u_p52_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4a5c688b94210274)) u_p52_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g4_o5), .O6(u_p52_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h4a5c688b94210274)) u_p52_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g4_o5), .o6(u_p52_g4_o6));
`endif
  wire u_p52_g5_o5, u_p52_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h22524a984c2d9526)) u_p52_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g5_o5), .O6(u_p52_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h22524a984c2d9526)) u_p52_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g5_o5), .o6(u_p52_g5_o6));
`endif
  wire u_p52_g6_o5, u_p52_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h05364030ca409e49)) u_p52_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g6_o5), .O6(u_p52_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h05364030ca409e49)) u_p52_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g6_o5), .o6(u_p52_g6_o6));
`endif
  wire u_p52_g7_o5, u_p52_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10443857c5a18500)) u_p52_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p52_g7_o5), .O6(u_p52_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h10443857c5a18500)) u_p52_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p52_g7_o5), .o6(u_p52_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h423070a511438e42)) u_p53_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g0_o5), .O6(u_p53_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h423070a511438e42)) u_p53_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g0_o5), .o6(u_p53_g0_o6));
`endif
  wire u_p53_g1_o5, u_p53_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h03800b2d5428c090)) u_p53_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g1_o5), .O6(u_p53_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h03800b2d5428c090)) u_p53_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g1_o5), .o6(u_p53_g1_o6));
`endif
  wire u_p53_g2_o5, u_p53_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h741a60908101000c)) u_p53_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g2_o5), .O6(u_p53_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h741a60908101000c)) u_p53_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g2_o5), .o6(u_p53_g2_o6));
`endif
  wire u_p53_g3_o5, u_p53_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h400800889b20a314)) u_p53_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g3_o5), .O6(u_p53_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h400800889b20a314)) u_p53_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g3_o5), .o6(u_p53_g3_o6));
`endif
  wire u_p53_g4_o5, u_p53_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8407423c7bf82d82)) u_p53_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g4_o5), .O6(u_p53_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h8407423c7bf82d82)) u_p53_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g4_o5), .o6(u_p53_g4_o6));
`endif
  wire u_p53_g5_o5, u_p53_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7c90a24701204d38)) u_p53_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g5_o5), .O6(u_p53_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h7c90a24701204d38)) u_p53_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g5_o5), .o6(u_p53_g5_o6));
`endif
  wire u_p53_g6_o5, u_p53_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8d003b2132aec498)) u_p53_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g6_o5), .O6(u_p53_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8d003b2132aec498)) u_p53_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g6_o5), .o6(u_p53_g6_o6));
`endif
  wire u_p53_g7_o5, u_p53_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h64aa64001a559bfe)) u_p53_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p53_g7_o5), .O6(u_p53_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h64aa64001a559bfe)) u_p53_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p53_g7_o5), .o6(u_p53_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0610912019e26e17)) u_p54_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g0_o5), .O6(u_p54_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0610912019e26e17)) u_p54_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g0_o5), .o6(u_p54_g0_o6));
`endif
  wire u_p54_g1_o5, u_p54_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h06708725e00410c0)) u_p54_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g1_o5), .O6(u_p54_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h06708725e00410c0)) u_p54_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g1_o5), .o6(u_p54_g1_o6));
`endif
  wire u_p54_g2_o5, u_p54_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h209e0a19c32061c4)) u_p54_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g2_o5), .O6(u_p54_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h209e0a19c32061c4)) u_p54_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g2_o5), .o6(u_p54_g2_o6));
`endif
  wire u_p54_g3_o5, u_p54_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h72848a08817865d5)) u_p54_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g3_o5), .O6(u_p54_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h72848a08817865d5)) u_p54_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g3_o5), .o6(u_p54_g3_o6));
`endif
  wire u_p54_g4_o5, u_p54_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h840312347bf4a982)) u_p54_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g4_o5), .O6(u_p54_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h840312347bf4a982)) u_p54_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g4_o5), .o6(u_p54_g4_o6));
`endif
  wire u_p54_g5_o5, u_p54_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4c1cb34601004839)) u_p54_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g5_o5), .O6(u_p54_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h4c1cb34601004839)) u_p54_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g5_o5), .o6(u_p54_g5_o6));
`endif
  wire u_p54_g6_o5, u_p54_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8d00330332bf40d8)) u_p54_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g6_o5), .O6(u_p54_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8d00330332bf40d8)) u_p54_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g6_o5), .o6(u_p54_g6_o6));
`endif
  wire u_p54_g7_o5, u_p54_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h65aa440012559ba7)) u_p54_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p54_g7_o5), .O6(u_p54_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h65aa440012559ba7)) u_p54_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p54_g7_o5), .o6(u_p54_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h194f4e1c629010e1)) u_p55_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g0_o5), .O6(u_p55_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h194f4e1c629010e1)) u_p55_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g0_o5), .o6(u_p55_g0_o6));
`endif
  wire u_p55_g1_o5, u_p55_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf80960c007500f2f)) u_p55_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g1_o5), .O6(u_p55_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hf80960c007500f2f)) u_p55_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g1_o5), .o6(u_p55_g1_o6));
`endif
  wire u_p55_g2_o5, u_p55_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc10104043cfe09fb)) u_p55_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g2_o5), .O6(u_p55_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'hc10104043cfe09fb)) u_p55_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g2_o5), .o6(u_p55_g2_o6));
`endif
  wire u_p55_g3_o5, u_p55_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8d7835776207c808)) u_p55_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g3_o5), .O6(u_p55_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h8d7835776207c808)) u_p55_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g3_o5), .o6(u_p55_g3_o6));
`endif
  wire u_p55_g4_o5, u_p55_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00f002504c0ee00f)) u_p55_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g4_o5), .O6(u_p55_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h00f002504c0ee00f)) u_p55_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g4_o5), .o6(u_p55_g4_o6));
`endif
  wire u_p55_g5_o5, u_p55_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h182814442452089a)) u_p55_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g5_o5), .O6(u_p55_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h182814442452089a)) u_p55_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g5_o5), .o6(u_p55_g5_o6));
`endif
  wire u_p55_g6_o5, u_p55_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hda48960904100030)) u_p55_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g6_o5), .O6(u_p55_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'hda48960904100030)) u_p55_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g6_o5), .o6(u_p55_g6_o6));
`endif
  wire u_p55_g7_o5, u_p55_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h45a1012400442091)) u_p55_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p55_g7_o5), .O6(u_p55_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h45a1012400442091)) u_p55_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p55_g7_o5), .o6(u_p55_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0010402519cf8812)) u_p56_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g0_o5), .O6(u_p56_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0010402519cf8812)) u_p56_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g0_o5), .o6(u_p56_g0_o6));
`endif
  wire u_p56_g1_o5, u_p56_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h82e00b0d0c187092)) u_p56_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g1_o5), .O6(u_p56_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h82e00b0d0c187092)) u_p56_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g1_o5), .o6(u_p56_g1_o6));
`endif
  wire u_p56_g2_o5, u_p56_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3a984b000121008c)) u_p56_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g2_o5), .O6(u_p56_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h3a984b000121008c)) u_p56_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g2_o5), .o6(u_p56_g2_o6));
`endif
  wire u_p56_g3_o5, u_p56_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h600a460898003110)) u_p56_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g3_o5), .O6(u_p56_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h600a460898003110)) u_p56_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g3_o5), .o6(u_p56_g3_o6));
`endif
  wire u_p56_g4_o5, u_p56_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h900300306b502d02)) u_p56_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g4_o5), .O6(u_p56_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h900300306b502d02)) u_p56_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g4_o5), .o6(u_p56_g4_o6));
`endif
  wire u_p56_g5_o5, u_p56_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h54a8d506000408d9)) u_p56_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g5_o5), .O6(u_p56_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h54a8d506000408d9)) u_p56_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g5_o5), .o6(u_p56_g5_o6));
`endif
  wire u_p56_g6_o5, u_p56_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4c01360810ba0050)) u_p56_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g6_o5), .O6(u_p56_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h4c01360810ba0050)) u_p56_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g6_o5), .o6(u_p56_g6_o6));
`endif
  wire u_p56_g7_o5, u_p56_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h05aa040810552397)) u_p56_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p56_g7_o5), .O6(u_p56_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h05aa040810552397)) u_p56_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p56_g7_o5), .o6(u_p56_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h8410136013a86002)) u_p57_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g0_o5), .O6(u_p57_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h8410136013a86002)) u_p57_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g0_o5), .o6(u_p57_g0_o6));
`endif
  wire u_p57_g1_o5, u_p57_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10254500090a0a88)) u_p57_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g1_o5), .O6(u_p57_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h10254500090a0a88)) u_p57_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g1_o5), .o6(u_p57_g1_o6));
`endif
  wire u_p57_g2_o5, u_p57_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00889f02207660d0)) u_p57_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g2_o5), .O6(u_p57_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h00889f02207660d0)) u_p57_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g2_o5), .o6(u_p57_g2_o6));
`endif
  wire u_p57_g3_o5, u_p57_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h09220220265060d1)) u_p57_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g3_o5), .O6(u_p57_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h09220220265060d1)) u_p57_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g3_o5), .o6(u_p57_g3_o6));
`endif
  wire u_p57_g4_o5, u_p57_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6050610194230430)) u_p57_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g4_o5), .O6(u_p57_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h6050610194230430)) u_p57_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g4_o5), .o6(u_p57_g4_o6));
`endif
  wire u_p57_g5_o5, u_p57_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h82e14a181c00b526)) u_p57_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g5_o5), .O6(u_p57_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h82e14a181c00b526)) u_p57_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g5_o5), .o6(u_p57_g5_o6));
`endif
  wire u_p57_g6_o5, u_p57_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h741e412080402242)) u_p57_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g6_o5), .O6(u_p57_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h741e412080402242)) u_p57_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g6_o5), .o6(u_p57_g6_o6));
`endif
  wire u_p57_g7_o5, u_p57_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1a500a1705a02400)) u_p57_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p57_g7_o5), .O6(u_p57_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h1a500a1705a02400)) u_p57_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p57_g7_o5), .o6(u_p57_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h2210106519452d18)) u_p58_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g0_o5), .O6(u_p58_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h2210106519452d18)) u_p58_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g0_o5), .o6(u_p58_g0_o6));
`endif
  wire u_p58_g1_o5, u_p58_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h15008b0d680050d0)) u_p58_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g1_o5), .O6(u_p58_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h15008b0d680050d0)) u_p58_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g1_o5), .o6(u_p58_g1_o6));
`endif
  wire u_p58_g2_o5, u_p58_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2e9e380a80210104)) u_p58_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g2_o5), .O6(u_p58_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h2e9e380a80210104)) u_p58_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g2_o5), .o6(u_p58_g2_o6));
`endif
  wire u_p58_g3_o5, u_p58_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20268c8881413115)) u_p58_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g3_o5), .O6(u_p58_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h20268c8881413115)) u_p58_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g3_o5), .o6(u_p58_g3_o6));
`endif
  wire u_p58_g4_o5, u_p58_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0d48e0c880901630)) u_p58_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g4_o5), .O6(u_p58_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0d48e0c880901630)) u_p58_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g4_o5), .o6(u_p58_g4_o6));
`endif
  wire u_p58_g5_o5, u_p58_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h021040006c80b005)) u_p58_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g5_o5), .O6(u_p58_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h021040006c80b005)) u_p58_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g5_o5), .o6(u_p58_g5_o6));
`endif
  wire u_p58_g6_o5, u_p58_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10ae40f002009002)) u_p58_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g6_o5), .O6(u_p58_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h10ae40f002009002)) u_p58_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g6_o5), .o6(u_p58_g6_o6));
`endif
  wire u_p58_g7_o5, u_p58_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1a54801400a24480)) u_p58_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p58_g7_o5), .O6(u_p58_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h1a54801400a24480)) u_p58_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p58_g7_o5), .o6(u_p58_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'hb044005803222007)) u_p59_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g0_o5), .O6(u_p59_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'hb044005803222007)) u_p59_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g0_o5), .o6(u_p59_g0_o6));
`endif
  wire u_p59_g1_o5, u_p59_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he0616480010a1b0b)) u_p59_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g1_o5), .O6(u_p59_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'he0616480010a1b0b)) u_p59_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g1_o5), .o6(u_p59_g1_o6));
`endif
  wire u_p59_g2_o5, u_p59_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00059522ae306888)) u_p59_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g2_o5), .O6(u_p59_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h00059522ae306888)) u_p59_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g2_o5), .o6(u_p59_g2_o6));
`endif
  wire u_p59_g3_o5, u_p59_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h19809006005740c1)) u_p59_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g3_o5), .O6(u_p59_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h19809006005740c1)) u_p59_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g3_o5), .o6(u_p59_g3_o6));
`endif
  wire u_p59_g4_o5, u_p59_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2adc6d0204230078)) u_p59_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g4_o5), .O6(u_p59_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h2adc6d0204230078)) u_p59_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g4_o5), .o6(u_p59_g4_o6));
`endif
  wire u_p59_g5_o5, u_p59_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h200308b90eb8d706)) u_p59_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g5_o5), .O6(u_p59_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h200308b90eb8d706)) u_p59_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g5_o5), .o6(u_p59_g5_o6));
`endif
  wire u_p59_g6_o5, u_p59_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h13a8003008053e80)) u_p59_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g6_o5), .O6(u_p59_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h13a8003008053e80)) u_p59_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g6_o5), .o6(u_p59_g6_o6));
`endif
  wire u_p59_g7_o5, u_p59_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1210b0a564290440)) u_p59_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p59_g7_o5), .O6(u_p59_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h1210b0a564290440)) u_p59_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p59_g7_o5), .o6(u_p59_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h229011a10947cc18)) u_p60_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g0_o5), .O6(u_p60_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h229011a10947cc18)) u_p60_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g0_o5), .o6(u_p60_g0_o6));
`endif
  wire u_p60_g1_o5, u_p60_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1140890d601810d0)) u_p60_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g1_o5), .O6(u_p60_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h1140890d601810d0)) u_p60_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g1_o5), .o6(u_p60_g1_o6));
`endif
  wire u_p60_g2_o5, u_p60_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6a9e289881210304)) u_p60_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g2_o5), .O6(u_p60_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h6a9e289881210304)) u_p60_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g2_o5), .o6(u_p60_g2_o6));
`endif
  wire u_p60_g3_o5, u_p60_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h400d8ca894603013)) u_p60_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g3_o5), .O6(u_p60_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h400d8ca894603013)) u_p60_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g3_o5), .o6(u_p60_g3_o6));
`endif
  wire u_p60_g4_o5, u_p60_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h18dcb80200210230)) u_p60_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g4_o5), .O6(u_p60_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h18dcb80200210230)) u_p60_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g4_o5), .o6(u_p60_g4_o6));
`endif
  wire u_p60_g5_o5, u_p60_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h604548b908a89206)) u_p60_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g5_o5), .O6(u_p60_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h604548b908a89206)) u_p60_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g5_o5), .o6(u_p60_g5_o6));
`endif
  wire u_p60_g6_o5, u_p60_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h023a001008003a80)) u_p60_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g6_o5), .O6(u_p60_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h023a001008003a80)) u_p60_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g6_o5), .o6(u_p60_g6_o6));
`endif
  wire u_p60_g7_o5, u_p60_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h121230b064210400)) u_p60_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p60_g7_o5), .O6(u_p60_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h121230b064210400)) u_p60_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p60_g7_o5), .o6(u_p60_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h08c43b0a0418c085)) u_p61_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g0_o5), .O6(u_p61_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h08c43b0a0418c085)) u_p61_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g0_o5), .o6(u_p61_g0_o6));
`endif
  wire u_p61_g1_o5, u_p61_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc81b50d012240e0d)) u_p61_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g1_o5), .O6(u_p61_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hc81b50d012240e0d)) u_p61_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g1_o5), .o6(u_p61_g1_o6));
`endif
  wire u_p61_g2_o5, u_p61_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc302308c3c508f01)) u_p61_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g2_o5), .O6(u_p61_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'hc302308c3c508f01)) u_p61_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g2_o5), .o6(u_p61_g2_o6));
`endif
  wire u_p61_g3_o5, u_p61_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h924521304802cc0a)) u_p61_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g3_o5), .O6(u_p61_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h924521304802cc0a)) u_p61_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g3_o5), .o6(u_p61_g3_o6));
`endif
  wire u_p61_g4_o5, u_p61_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6b5ce18000031435)) u_p61_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g4_o5), .O6(u_p61_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h6b5ce18000031435)) u_p61_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g4_o5), .o6(u_p61_g4_o6));
`endif
  wire u_p61_g5_o5, u_p61_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h200348185c089026)) u_p61_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g5_o5), .O6(u_p61_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h200348185c089026)) u_p61_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g5_o5), .o6(u_p61_g5_o6));
`endif
  wire u_p61_g6_o5, u_p61_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h719e41908800b60f)) u_p61_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g6_o5), .O6(u_p61_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h719e41908800b60f)) u_p61_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g6_o5), .o6(u_p61_g6_o6));
`endif
  wire u_p61_g7_o5, u_p61_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9a540bb724a34440)) u_p61_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p61_g7_o5), .O6(u_p61_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h9a540bb724a34440)) u_p61_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p61_g7_o5), .o6(u_p61_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'ha410116103646c92)) u_p62_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g0_o5), .O6(u_p62_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha410116103646c92)) u_p62_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g0_o5), .o6(u_p62_g0_o6));
`endif
  wire u_p62_g1_o5, u_p62_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb434c4040b080088)) u_p62_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g1_o5), .O6(u_p62_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'hb434c4040b080088)) u_p62_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g1_o5), .o6(u_p62_g1_o6));
`endif
  wire u_p62_g2_o5, u_p62_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h08908b02506200d0)) u_p62_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g2_o5), .O6(u_p62_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h08908b02506200d0)) u_p62_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g2_o5), .o6(u_p62_g2_o6));
`endif
  wire u_p62_g3_o5, u_p62_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h08228206104430d8)) u_p62_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g3_o5), .O6(u_p62_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h08228206104430d8)) u_p62_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g3_o5), .o6(u_p62_g3_o6));
`endif
  wire u_p62_g4_o5, u_p62_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10d4250244220270)) u_p62_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g4_o5), .O6(u_p62_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h10d4250244220270)) u_p62_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g4_o5), .o6(u_p62_g4_o6));
`endif
  wire u_p62_g5_o5, u_p62_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h394129b082b8d246)) u_p62_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g5_o5), .O6(u_p62_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h394129b082b8d246)) u_p62_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g5_o5), .o6(u_p62_g5_o6));
`endif
  wire u_p62_g6_o5, u_p62_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h13a800564c05fd80)) u_p62_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g6_o5), .O6(u_p62_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h13a800564c05fd80)) u_p62_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g6_o5), .o6(u_p62_g6_o6));
`endif
  wire u_p62_g7_o5, u_p62_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h930431ac2c200202)) u_p62_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p62_g7_o5), .O6(u_p62_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h930431ac2c200202)) u_p62_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p62_g7_o5), .o6(u_p62_g7_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h66900300882838da)) u_p63_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g0_o5), .O6(u_p63_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h66900300882838da)) u_p63_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g0_o5), .o6(u_p63_g0_o6));
`endif
  wire u_p63_g1_o5, u_p63_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h902c8b0c200020b2)) u_p63_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g1_o5), .O6(u_p63_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h902c8b0c200020b2)) u_p63_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g1_o5), .o6(u_p63_g1_o6));
`endif
  wire u_p63_g2_o5, u_p63_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4c0c0a8881200446)) u_p63_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g2_o5), .O6(u_p63_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h4c0c0a8881200446)) u_p63_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g2_o5), .o6(u_p63_g2_o6));
`endif
  wire u_p63_g3_o5, u_p63_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6633c02a00083051)) u_p63_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g3_o5), .O6(u_p63_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h6633c02a00083051)) u_p63_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g3_o5), .o6(u_p63_g3_o6));
`endif
  wire u_p63_g4_o5, u_p63_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0023123048d42182)) u_p63_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g4_o5), .O6(u_p63_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0023123048d42182)) u_p63_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g4_o5), .o6(u_p63_g4_o6));
`endif
  wire u_p63_g5_o5, u_p63_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0828b02221020899)) u_p63_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g5_o5), .O6(u_p63_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0828b02221020899)) u_p63_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g5_o5), .o6(u_p63_g5_o6));
`endif
  wire u_p63_g6_o5, u_p63_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0b403a07402a4030)) u_p63_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g6_o5), .O6(u_p63_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0b403a07402a4030)) u_p63_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g6_o5), .o6(u_p63_g6_o6));
`endif
  wire u_p63_g7_o5, u_p63_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h602004400a18b89f)) u_p63_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p63_g7_o5), .O6(u_p63_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h602004400a18b89f)) u_p63_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p63_g7_o5), .o6(u_p63_g7_o6));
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
