`default_nettype none
// INIT-P aligned storage: 512 projected LUT6_2 leaves, P=8, Dw=2048.
(* keep_hierarchy = "yes" *)
module weight_init_p_read_p #(
  parameter int P = 1,
  parameter int N_TRITS = 16384,
  parameter int ADDR_W = 11
) (
  input  wire             clk,
  input  wire [ADDR_W-1:0] word_addr,
  output logic [2*P-1:0] trit_pack
);
  logic vcc;
  assign vcc = 1'b1;
  logic [P-1:0] lane_o5;
  logic [P-1:0] lane_o6;
  wire [63:0] grp_sel = word_addr[ADDR_W-1:5];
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
  wire u_p0_g8_o5, u_p0_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g8_o5), .O6(u_p0_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g8_o5), .o6(u_p0_g8_o6));
`endif
  wire u_p0_g9_o5, u_p0_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g9_o5), .O6(u_p0_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g9_o5), .o6(u_p0_g9_o6));
`endif
  wire u_p0_g10_o5, u_p0_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g10_o5), .O6(u_p0_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g10_o5), .o6(u_p0_g10_o6));
`endif
  wire u_p0_g11_o5, u_p0_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g11_o5), .O6(u_p0_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g11_o5), .o6(u_p0_g11_o6));
`endif
  wire u_p0_g12_o5, u_p0_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g12_o5), .O6(u_p0_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g12_o5), .o6(u_p0_g12_o6));
`endif
  wire u_p0_g13_o5, u_p0_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g13_o5), .O6(u_p0_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g13_o5), .o6(u_p0_g13_o6));
`endif
  wire u_p0_g14_o5, u_p0_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g14_o5), .O6(u_p0_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g14_o5), .o6(u_p0_g14_o6));
`endif
  wire u_p0_g15_o5, u_p0_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g15_o5), .O6(u_p0_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g15_o5), .o6(u_p0_g15_o6));
`endif
  wire u_p0_g16_o5, u_p0_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g16_o5), .O6(u_p0_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g16_o5), .o6(u_p0_g16_o6));
`endif
  wire u_p0_g17_o5, u_p0_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g17_o5), .O6(u_p0_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g17_o5), .o6(u_p0_g17_o6));
`endif
  wire u_p0_g18_o5, u_p0_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g18_o5), .O6(u_p0_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g18_o5), .o6(u_p0_g18_o6));
`endif
  wire u_p0_g19_o5, u_p0_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g19_o5), .O6(u_p0_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g19_o5), .o6(u_p0_g19_o6));
`endif
  wire u_p0_g20_o5, u_p0_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g20_o5), .O6(u_p0_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g20_o5), .o6(u_p0_g20_o6));
`endif
  wire u_p0_g21_o5, u_p0_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g21_o5), .O6(u_p0_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g21_o5), .o6(u_p0_g21_o6));
`endif
  wire u_p0_g22_o5, u_p0_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g22_o5), .O6(u_p0_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g22_o5), .o6(u_p0_g22_o6));
`endif
  wire u_p0_g23_o5, u_p0_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g23_o5), .O6(u_p0_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g23_o5), .o6(u_p0_g23_o6));
`endif
  wire u_p0_g24_o5, u_p0_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g24_o5), .O6(u_p0_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g24_o5), .o6(u_p0_g24_o6));
`endif
  wire u_p0_g25_o5, u_p0_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g25_o5), .O6(u_p0_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g25_o5), .o6(u_p0_g25_o6));
`endif
  wire u_p0_g26_o5, u_p0_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g26_o5), .O6(u_p0_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g26_o5), .o6(u_p0_g26_o6));
`endif
  wire u_p0_g27_o5, u_p0_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g27_o5), .O6(u_p0_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g27_o5), .o6(u_p0_g27_o6));
`endif
  wire u_p0_g28_o5, u_p0_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g28_o5), .O6(u_p0_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g28_o5), .o6(u_p0_g28_o6));
`endif
  wire u_p0_g29_o5, u_p0_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g29_o5), .O6(u_p0_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g29_o5), .o6(u_p0_g29_o6));
`endif
  wire u_p0_g30_o5, u_p0_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g30_o5), .O6(u_p0_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g30_o5), .o6(u_p0_g30_o6));
`endif
  wire u_p0_g31_o5, u_p0_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g31_o5), .O6(u_p0_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g31_o5), .o6(u_p0_g31_o6));
`endif
  wire u_p0_g32_o5, u_p0_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g32_o5), .O6(u_p0_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g32_o5), .o6(u_p0_g32_o6));
`endif
  wire u_p0_g33_o5, u_p0_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g33_o5), .O6(u_p0_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g33_o5), .o6(u_p0_g33_o6));
`endif
  wire u_p0_g34_o5, u_p0_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g34_o5), .O6(u_p0_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g34_o5), .o6(u_p0_g34_o6));
`endif
  wire u_p0_g35_o5, u_p0_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g35_o5), .O6(u_p0_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g35_o5), .o6(u_p0_g35_o6));
`endif
  wire u_p0_g36_o5, u_p0_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g36_o5), .O6(u_p0_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g36_o5), .o6(u_p0_g36_o6));
`endif
  wire u_p0_g37_o5, u_p0_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g37_o5), .O6(u_p0_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g37_o5), .o6(u_p0_g37_o6));
`endif
  wire u_p0_g38_o5, u_p0_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g38_o5), .O6(u_p0_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g38_o5), .o6(u_p0_g38_o6));
`endif
  wire u_p0_g39_o5, u_p0_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g39_o5), .O6(u_p0_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g39_o5), .o6(u_p0_g39_o6));
`endif
  wire u_p0_g40_o5, u_p0_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g40_o5), .O6(u_p0_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g40_o5), .o6(u_p0_g40_o6));
`endif
  wire u_p0_g41_o5, u_p0_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g41_o5), .O6(u_p0_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g41_o5), .o6(u_p0_g41_o6));
`endif
  wire u_p0_g42_o5, u_p0_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g42_o5), .O6(u_p0_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g42_o5), .o6(u_p0_g42_o6));
`endif
  wire u_p0_g43_o5, u_p0_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g43_o5), .O6(u_p0_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g43_o5), .o6(u_p0_g43_o6));
`endif
  wire u_p0_g44_o5, u_p0_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g44_o5), .O6(u_p0_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g44_o5), .o6(u_p0_g44_o6));
`endif
  wire u_p0_g45_o5, u_p0_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g45_o5), .O6(u_p0_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g45_o5), .o6(u_p0_g45_o6));
`endif
  wire u_p0_g46_o5, u_p0_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g46_o5), .O6(u_p0_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g46_o5), .o6(u_p0_g46_o6));
`endif
  wire u_p0_g47_o5, u_p0_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g47_o5), .O6(u_p0_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g47_o5), .o6(u_p0_g47_o6));
`endif
  wire u_p0_g48_o5, u_p0_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g48_o5), .O6(u_p0_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g48_o5), .o6(u_p0_g48_o6));
`endif
  wire u_p0_g49_o5, u_p0_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g49_o5), .O6(u_p0_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g49_o5), .o6(u_p0_g49_o6));
`endif
  wire u_p0_g50_o5, u_p0_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g50_o5), .O6(u_p0_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g50_o5), .o6(u_p0_g50_o6));
`endif
  wire u_p0_g51_o5, u_p0_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g51_o5), .O6(u_p0_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g51_o5), .o6(u_p0_g51_o6));
`endif
  wire u_p0_g52_o5, u_p0_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g52_o5), .O6(u_p0_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g52_o5), .o6(u_p0_g52_o6));
`endif
  wire u_p0_g53_o5, u_p0_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g53_o5), .O6(u_p0_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g53_o5), .o6(u_p0_g53_o6));
`endif
  wire u_p0_g54_o5, u_p0_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g54_o5), .O6(u_p0_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g54_o5), .o6(u_p0_g54_o6));
`endif
  wire u_p0_g55_o5, u_p0_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g55_o5), .O6(u_p0_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g55_o5), .o6(u_p0_g55_o6));
`endif
  wire u_p0_g56_o5, u_p0_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g56_o5), .O6(u_p0_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g56_o5), .o6(u_p0_g56_o6));
`endif
  wire u_p0_g57_o5, u_p0_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g57_o5), .O6(u_p0_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g57_o5), .o6(u_p0_g57_o6));
`endif
  wire u_p0_g58_o5, u_p0_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g58_o5), .O6(u_p0_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g58_o5), .o6(u_p0_g58_o6));
`endif
  wire u_p0_g59_o5, u_p0_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g59_o5), .O6(u_p0_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g59_o5), .o6(u_p0_g59_o6));
`endif
  wire u_p0_g60_o5, u_p0_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g60_o5), .O6(u_p0_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g60_o5), .o6(u_p0_g60_o6));
`endif
  wire u_p0_g61_o5, u_p0_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g61_o5), .O6(u_p0_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g61_o5), .o6(u_p0_g61_o6));
`endif
  wire u_p0_g62_o5, u_p0_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g62_o5), .O6(u_p0_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g62_o5), .o6(u_p0_g62_o6));
`endif
  wire u_p0_g63_o5, u_p0_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p0_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g63_o5), .O6(u_p0_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p0_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g63_o5), .o6(u_p0_g63_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      6'd0: begin lane_o5[0] = u_p0_g0_o5; lane_o6[0] = u_p0_g0_o6; end
      6'd1: begin lane_o5[0] = u_p0_g1_o5; lane_o6[0] = u_p0_g1_o6; end
      6'd2: begin lane_o5[0] = u_p0_g2_o5; lane_o6[0] = u_p0_g2_o6; end
      6'd3: begin lane_o5[0] = u_p0_g3_o5; lane_o6[0] = u_p0_g3_o6; end
      6'd4: begin lane_o5[0] = u_p0_g4_o5; lane_o6[0] = u_p0_g4_o6; end
      6'd5: begin lane_o5[0] = u_p0_g5_o5; lane_o6[0] = u_p0_g5_o6; end
      6'd6: begin lane_o5[0] = u_p0_g6_o5; lane_o6[0] = u_p0_g6_o6; end
      6'd7: begin lane_o5[0] = u_p0_g7_o5; lane_o6[0] = u_p0_g7_o6; end
      6'd8: begin lane_o5[0] = u_p0_g8_o5; lane_o6[0] = u_p0_g8_o6; end
      6'd9: begin lane_o5[0] = u_p0_g9_o5; lane_o6[0] = u_p0_g9_o6; end
      6'd10: begin lane_o5[0] = u_p0_g10_o5; lane_o6[0] = u_p0_g10_o6; end
      6'd11: begin lane_o5[0] = u_p0_g11_o5; lane_o6[0] = u_p0_g11_o6; end
      6'd12: begin lane_o5[0] = u_p0_g12_o5; lane_o6[0] = u_p0_g12_o6; end
      6'd13: begin lane_o5[0] = u_p0_g13_o5; lane_o6[0] = u_p0_g13_o6; end
      6'd14: begin lane_o5[0] = u_p0_g14_o5; lane_o6[0] = u_p0_g14_o6; end
      6'd15: begin lane_o5[0] = u_p0_g15_o5; lane_o6[0] = u_p0_g15_o6; end
      6'd16: begin lane_o5[0] = u_p0_g16_o5; lane_o6[0] = u_p0_g16_o6; end
      6'd17: begin lane_o5[0] = u_p0_g17_o5; lane_o6[0] = u_p0_g17_o6; end
      6'd18: begin lane_o5[0] = u_p0_g18_o5; lane_o6[0] = u_p0_g18_o6; end
      6'd19: begin lane_o5[0] = u_p0_g19_o5; lane_o6[0] = u_p0_g19_o6; end
      6'd20: begin lane_o5[0] = u_p0_g20_o5; lane_o6[0] = u_p0_g20_o6; end
      6'd21: begin lane_o5[0] = u_p0_g21_o5; lane_o6[0] = u_p0_g21_o6; end
      6'd22: begin lane_o5[0] = u_p0_g22_o5; lane_o6[0] = u_p0_g22_o6; end
      6'd23: begin lane_o5[0] = u_p0_g23_o5; lane_o6[0] = u_p0_g23_o6; end
      6'd24: begin lane_o5[0] = u_p0_g24_o5; lane_o6[0] = u_p0_g24_o6; end
      6'd25: begin lane_o5[0] = u_p0_g25_o5; lane_o6[0] = u_p0_g25_o6; end
      6'd26: begin lane_o5[0] = u_p0_g26_o5; lane_o6[0] = u_p0_g26_o6; end
      6'd27: begin lane_o5[0] = u_p0_g27_o5; lane_o6[0] = u_p0_g27_o6; end
      6'd28: begin lane_o5[0] = u_p0_g28_o5; lane_o6[0] = u_p0_g28_o6; end
      6'd29: begin lane_o5[0] = u_p0_g29_o5; lane_o6[0] = u_p0_g29_o6; end
      6'd30: begin lane_o5[0] = u_p0_g30_o5; lane_o6[0] = u_p0_g30_o6; end
      6'd31: begin lane_o5[0] = u_p0_g31_o5; lane_o6[0] = u_p0_g31_o6; end
      6'd32: begin lane_o5[0] = u_p0_g32_o5; lane_o6[0] = u_p0_g32_o6; end
      6'd33: begin lane_o5[0] = u_p0_g33_o5; lane_o6[0] = u_p0_g33_o6; end
      6'd34: begin lane_o5[0] = u_p0_g34_o5; lane_o6[0] = u_p0_g34_o6; end
      6'd35: begin lane_o5[0] = u_p0_g35_o5; lane_o6[0] = u_p0_g35_o6; end
      6'd36: begin lane_o5[0] = u_p0_g36_o5; lane_o6[0] = u_p0_g36_o6; end
      6'd37: begin lane_o5[0] = u_p0_g37_o5; lane_o6[0] = u_p0_g37_o6; end
      6'd38: begin lane_o5[0] = u_p0_g38_o5; lane_o6[0] = u_p0_g38_o6; end
      6'd39: begin lane_o5[0] = u_p0_g39_o5; lane_o6[0] = u_p0_g39_o6; end
      6'd40: begin lane_o5[0] = u_p0_g40_o5; lane_o6[0] = u_p0_g40_o6; end
      6'd41: begin lane_o5[0] = u_p0_g41_o5; lane_o6[0] = u_p0_g41_o6; end
      6'd42: begin lane_o5[0] = u_p0_g42_o5; lane_o6[0] = u_p0_g42_o6; end
      6'd43: begin lane_o5[0] = u_p0_g43_o5; lane_o6[0] = u_p0_g43_o6; end
      6'd44: begin lane_o5[0] = u_p0_g44_o5; lane_o6[0] = u_p0_g44_o6; end
      6'd45: begin lane_o5[0] = u_p0_g45_o5; lane_o6[0] = u_p0_g45_o6; end
      6'd46: begin lane_o5[0] = u_p0_g46_o5; lane_o6[0] = u_p0_g46_o6; end
      6'd47: begin lane_o5[0] = u_p0_g47_o5; lane_o6[0] = u_p0_g47_o6; end
      6'd48: begin lane_o5[0] = u_p0_g48_o5; lane_o6[0] = u_p0_g48_o6; end
      6'd49: begin lane_o5[0] = u_p0_g49_o5; lane_o6[0] = u_p0_g49_o6; end
      6'd50: begin lane_o5[0] = u_p0_g50_o5; lane_o6[0] = u_p0_g50_o6; end
      6'd51: begin lane_o5[0] = u_p0_g51_o5; lane_o6[0] = u_p0_g51_o6; end
      6'd52: begin lane_o5[0] = u_p0_g52_o5; lane_o6[0] = u_p0_g52_o6; end
      6'd53: begin lane_o5[0] = u_p0_g53_o5; lane_o6[0] = u_p0_g53_o6; end
      6'd54: begin lane_o5[0] = u_p0_g54_o5; lane_o6[0] = u_p0_g54_o6; end
      6'd55: begin lane_o5[0] = u_p0_g55_o5; lane_o6[0] = u_p0_g55_o6; end
      6'd56: begin lane_o5[0] = u_p0_g56_o5; lane_o6[0] = u_p0_g56_o6; end
      6'd57: begin lane_o5[0] = u_p0_g57_o5; lane_o6[0] = u_p0_g57_o6; end
      6'd58: begin lane_o5[0] = u_p0_g58_o5; lane_o6[0] = u_p0_g58_o6; end
      6'd59: begin lane_o5[0] = u_p0_g59_o5; lane_o6[0] = u_p0_g59_o6; end
      6'd60: begin lane_o5[0] = u_p0_g60_o5; lane_o6[0] = u_p0_g60_o6; end
      6'd61: begin lane_o5[0] = u_p0_g61_o5; lane_o6[0] = u_p0_g61_o6; end
      6'd62: begin lane_o5[0] = u_p0_g62_o5; lane_o6[0] = u_p0_g62_o6; end
      6'd63: begin lane_o5[0] = u_p0_g63_o5; lane_o6[0] = u_p0_g63_o6; end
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
  wire u_p1_g8_o5, u_p1_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g8_o5), .O6(u_p1_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g8_o5), .o6(u_p1_g8_o6));
`endif
  wire u_p1_g9_o5, u_p1_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g9_o5), .O6(u_p1_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g9_o5), .o6(u_p1_g9_o6));
`endif
  wire u_p1_g10_o5, u_p1_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g10_o5), .O6(u_p1_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g10_o5), .o6(u_p1_g10_o6));
`endif
  wire u_p1_g11_o5, u_p1_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g11_o5), .O6(u_p1_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g11_o5), .o6(u_p1_g11_o6));
`endif
  wire u_p1_g12_o5, u_p1_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g12_o5), .O6(u_p1_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g12_o5), .o6(u_p1_g12_o6));
`endif
  wire u_p1_g13_o5, u_p1_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g13_o5), .O6(u_p1_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g13_o5), .o6(u_p1_g13_o6));
`endif
  wire u_p1_g14_o5, u_p1_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g14_o5), .O6(u_p1_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g14_o5), .o6(u_p1_g14_o6));
`endif
  wire u_p1_g15_o5, u_p1_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g15_o5), .O6(u_p1_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g15_o5), .o6(u_p1_g15_o6));
`endif
  wire u_p1_g16_o5, u_p1_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g16_o5), .O6(u_p1_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g16_o5), .o6(u_p1_g16_o6));
`endif
  wire u_p1_g17_o5, u_p1_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g17_o5), .O6(u_p1_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g17_o5), .o6(u_p1_g17_o6));
`endif
  wire u_p1_g18_o5, u_p1_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g18_o5), .O6(u_p1_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g18_o5), .o6(u_p1_g18_o6));
`endif
  wire u_p1_g19_o5, u_p1_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g19_o5), .O6(u_p1_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g19_o5), .o6(u_p1_g19_o6));
`endif
  wire u_p1_g20_o5, u_p1_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g20_o5), .O6(u_p1_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g20_o5), .o6(u_p1_g20_o6));
`endif
  wire u_p1_g21_o5, u_p1_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g21_o5), .O6(u_p1_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g21_o5), .o6(u_p1_g21_o6));
`endif
  wire u_p1_g22_o5, u_p1_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g22_o5), .O6(u_p1_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g22_o5), .o6(u_p1_g22_o6));
`endif
  wire u_p1_g23_o5, u_p1_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g23_o5), .O6(u_p1_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g23_o5), .o6(u_p1_g23_o6));
`endif
  wire u_p1_g24_o5, u_p1_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g24_o5), .O6(u_p1_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g24_o5), .o6(u_p1_g24_o6));
`endif
  wire u_p1_g25_o5, u_p1_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g25_o5), .O6(u_p1_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g25_o5), .o6(u_p1_g25_o6));
`endif
  wire u_p1_g26_o5, u_p1_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g26_o5), .O6(u_p1_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g26_o5), .o6(u_p1_g26_o6));
`endif
  wire u_p1_g27_o5, u_p1_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g27_o5), .O6(u_p1_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g27_o5), .o6(u_p1_g27_o6));
`endif
  wire u_p1_g28_o5, u_p1_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g28_o5), .O6(u_p1_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g28_o5), .o6(u_p1_g28_o6));
`endif
  wire u_p1_g29_o5, u_p1_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g29_o5), .O6(u_p1_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g29_o5), .o6(u_p1_g29_o6));
`endif
  wire u_p1_g30_o5, u_p1_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g30_o5), .O6(u_p1_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g30_o5), .o6(u_p1_g30_o6));
`endif
  wire u_p1_g31_o5, u_p1_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g31_o5), .O6(u_p1_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g31_o5), .o6(u_p1_g31_o6));
`endif
  wire u_p1_g32_o5, u_p1_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g32_o5), .O6(u_p1_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g32_o5), .o6(u_p1_g32_o6));
`endif
  wire u_p1_g33_o5, u_p1_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g33_o5), .O6(u_p1_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g33_o5), .o6(u_p1_g33_o6));
`endif
  wire u_p1_g34_o5, u_p1_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g34_o5), .O6(u_p1_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g34_o5), .o6(u_p1_g34_o6));
`endif
  wire u_p1_g35_o5, u_p1_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g35_o5), .O6(u_p1_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g35_o5), .o6(u_p1_g35_o6));
`endif
  wire u_p1_g36_o5, u_p1_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g36_o5), .O6(u_p1_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g36_o5), .o6(u_p1_g36_o6));
`endif
  wire u_p1_g37_o5, u_p1_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g37_o5), .O6(u_p1_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g37_o5), .o6(u_p1_g37_o6));
`endif
  wire u_p1_g38_o5, u_p1_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g38_o5), .O6(u_p1_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g38_o5), .o6(u_p1_g38_o6));
`endif
  wire u_p1_g39_o5, u_p1_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g39_o5), .O6(u_p1_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g39_o5), .o6(u_p1_g39_o6));
`endif
  wire u_p1_g40_o5, u_p1_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g40_o5), .O6(u_p1_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g40_o5), .o6(u_p1_g40_o6));
`endif
  wire u_p1_g41_o5, u_p1_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g41_o5), .O6(u_p1_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g41_o5), .o6(u_p1_g41_o6));
`endif
  wire u_p1_g42_o5, u_p1_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g42_o5), .O6(u_p1_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g42_o5), .o6(u_p1_g42_o6));
`endif
  wire u_p1_g43_o5, u_p1_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g43_o5), .O6(u_p1_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g43_o5), .o6(u_p1_g43_o6));
`endif
  wire u_p1_g44_o5, u_p1_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g44_o5), .O6(u_p1_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g44_o5), .o6(u_p1_g44_o6));
`endif
  wire u_p1_g45_o5, u_p1_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g45_o5), .O6(u_p1_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g45_o5), .o6(u_p1_g45_o6));
`endif
  wire u_p1_g46_o5, u_p1_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g46_o5), .O6(u_p1_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g46_o5), .o6(u_p1_g46_o6));
`endif
  wire u_p1_g47_o5, u_p1_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g47_o5), .O6(u_p1_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g47_o5), .o6(u_p1_g47_o6));
`endif
  wire u_p1_g48_o5, u_p1_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g48_o5), .O6(u_p1_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g48_o5), .o6(u_p1_g48_o6));
`endif
  wire u_p1_g49_o5, u_p1_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g49_o5), .O6(u_p1_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g49_o5), .o6(u_p1_g49_o6));
`endif
  wire u_p1_g50_o5, u_p1_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g50_o5), .O6(u_p1_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g50_o5), .o6(u_p1_g50_o6));
`endif
  wire u_p1_g51_o5, u_p1_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g51_o5), .O6(u_p1_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g51_o5), .o6(u_p1_g51_o6));
`endif
  wire u_p1_g52_o5, u_p1_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g52_o5), .O6(u_p1_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g52_o5), .o6(u_p1_g52_o6));
`endif
  wire u_p1_g53_o5, u_p1_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g53_o5), .O6(u_p1_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g53_o5), .o6(u_p1_g53_o6));
`endif
  wire u_p1_g54_o5, u_p1_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g54_o5), .O6(u_p1_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g54_o5), .o6(u_p1_g54_o6));
`endif
  wire u_p1_g55_o5, u_p1_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g55_o5), .O6(u_p1_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g55_o5), .o6(u_p1_g55_o6));
`endif
  wire u_p1_g56_o5, u_p1_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g56_o5), .O6(u_p1_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g56_o5), .o6(u_p1_g56_o6));
`endif
  wire u_p1_g57_o5, u_p1_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g57_o5), .O6(u_p1_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g57_o5), .o6(u_p1_g57_o6));
`endif
  wire u_p1_g58_o5, u_p1_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g58_o5), .O6(u_p1_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g58_o5), .o6(u_p1_g58_o6));
`endif
  wire u_p1_g59_o5, u_p1_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g59_o5), .O6(u_p1_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g59_o5), .o6(u_p1_g59_o6));
`endif
  wire u_p1_g60_o5, u_p1_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g60_o5), .O6(u_p1_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g60_o5), .o6(u_p1_g60_o6));
`endif
  wire u_p1_g61_o5, u_p1_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g61_o5), .O6(u_p1_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g61_o5), .o6(u_p1_g61_o6));
`endif
  wire u_p1_g62_o5, u_p1_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g62_o5), .O6(u_p1_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g62_o5), .o6(u_p1_g62_o6));
`endif
  wire u_p1_g63_o5, u_p1_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p1_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g63_o5), .O6(u_p1_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p1_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g63_o5), .o6(u_p1_g63_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      6'd0: begin lane_o5[1] = u_p1_g0_o5; lane_o6[1] = u_p1_g0_o6; end
      6'd1: begin lane_o5[1] = u_p1_g1_o5; lane_o6[1] = u_p1_g1_o6; end
      6'd2: begin lane_o5[1] = u_p1_g2_o5; lane_o6[1] = u_p1_g2_o6; end
      6'd3: begin lane_o5[1] = u_p1_g3_o5; lane_o6[1] = u_p1_g3_o6; end
      6'd4: begin lane_o5[1] = u_p1_g4_o5; lane_o6[1] = u_p1_g4_o6; end
      6'd5: begin lane_o5[1] = u_p1_g5_o5; lane_o6[1] = u_p1_g5_o6; end
      6'd6: begin lane_o5[1] = u_p1_g6_o5; lane_o6[1] = u_p1_g6_o6; end
      6'd7: begin lane_o5[1] = u_p1_g7_o5; lane_o6[1] = u_p1_g7_o6; end
      6'd8: begin lane_o5[1] = u_p1_g8_o5; lane_o6[1] = u_p1_g8_o6; end
      6'd9: begin lane_o5[1] = u_p1_g9_o5; lane_o6[1] = u_p1_g9_o6; end
      6'd10: begin lane_o5[1] = u_p1_g10_o5; lane_o6[1] = u_p1_g10_o6; end
      6'd11: begin lane_o5[1] = u_p1_g11_o5; lane_o6[1] = u_p1_g11_o6; end
      6'd12: begin lane_o5[1] = u_p1_g12_o5; lane_o6[1] = u_p1_g12_o6; end
      6'd13: begin lane_o5[1] = u_p1_g13_o5; lane_o6[1] = u_p1_g13_o6; end
      6'd14: begin lane_o5[1] = u_p1_g14_o5; lane_o6[1] = u_p1_g14_o6; end
      6'd15: begin lane_o5[1] = u_p1_g15_o5; lane_o6[1] = u_p1_g15_o6; end
      6'd16: begin lane_o5[1] = u_p1_g16_o5; lane_o6[1] = u_p1_g16_o6; end
      6'd17: begin lane_o5[1] = u_p1_g17_o5; lane_o6[1] = u_p1_g17_o6; end
      6'd18: begin lane_o5[1] = u_p1_g18_o5; lane_o6[1] = u_p1_g18_o6; end
      6'd19: begin lane_o5[1] = u_p1_g19_o5; lane_o6[1] = u_p1_g19_o6; end
      6'd20: begin lane_o5[1] = u_p1_g20_o5; lane_o6[1] = u_p1_g20_o6; end
      6'd21: begin lane_o5[1] = u_p1_g21_o5; lane_o6[1] = u_p1_g21_o6; end
      6'd22: begin lane_o5[1] = u_p1_g22_o5; lane_o6[1] = u_p1_g22_o6; end
      6'd23: begin lane_o5[1] = u_p1_g23_o5; lane_o6[1] = u_p1_g23_o6; end
      6'd24: begin lane_o5[1] = u_p1_g24_o5; lane_o6[1] = u_p1_g24_o6; end
      6'd25: begin lane_o5[1] = u_p1_g25_o5; lane_o6[1] = u_p1_g25_o6; end
      6'd26: begin lane_o5[1] = u_p1_g26_o5; lane_o6[1] = u_p1_g26_o6; end
      6'd27: begin lane_o5[1] = u_p1_g27_o5; lane_o6[1] = u_p1_g27_o6; end
      6'd28: begin lane_o5[1] = u_p1_g28_o5; lane_o6[1] = u_p1_g28_o6; end
      6'd29: begin lane_o5[1] = u_p1_g29_o5; lane_o6[1] = u_p1_g29_o6; end
      6'd30: begin lane_o5[1] = u_p1_g30_o5; lane_o6[1] = u_p1_g30_o6; end
      6'd31: begin lane_o5[1] = u_p1_g31_o5; lane_o6[1] = u_p1_g31_o6; end
      6'd32: begin lane_o5[1] = u_p1_g32_o5; lane_o6[1] = u_p1_g32_o6; end
      6'd33: begin lane_o5[1] = u_p1_g33_o5; lane_o6[1] = u_p1_g33_o6; end
      6'd34: begin lane_o5[1] = u_p1_g34_o5; lane_o6[1] = u_p1_g34_o6; end
      6'd35: begin lane_o5[1] = u_p1_g35_o5; lane_o6[1] = u_p1_g35_o6; end
      6'd36: begin lane_o5[1] = u_p1_g36_o5; lane_o6[1] = u_p1_g36_o6; end
      6'd37: begin lane_o5[1] = u_p1_g37_o5; lane_o6[1] = u_p1_g37_o6; end
      6'd38: begin lane_o5[1] = u_p1_g38_o5; lane_o6[1] = u_p1_g38_o6; end
      6'd39: begin lane_o5[1] = u_p1_g39_o5; lane_o6[1] = u_p1_g39_o6; end
      6'd40: begin lane_o5[1] = u_p1_g40_o5; lane_o6[1] = u_p1_g40_o6; end
      6'd41: begin lane_o5[1] = u_p1_g41_o5; lane_o6[1] = u_p1_g41_o6; end
      6'd42: begin lane_o5[1] = u_p1_g42_o5; lane_o6[1] = u_p1_g42_o6; end
      6'd43: begin lane_o5[1] = u_p1_g43_o5; lane_o6[1] = u_p1_g43_o6; end
      6'd44: begin lane_o5[1] = u_p1_g44_o5; lane_o6[1] = u_p1_g44_o6; end
      6'd45: begin lane_o5[1] = u_p1_g45_o5; lane_o6[1] = u_p1_g45_o6; end
      6'd46: begin lane_o5[1] = u_p1_g46_o5; lane_o6[1] = u_p1_g46_o6; end
      6'd47: begin lane_o5[1] = u_p1_g47_o5; lane_o6[1] = u_p1_g47_o6; end
      6'd48: begin lane_o5[1] = u_p1_g48_o5; lane_o6[1] = u_p1_g48_o6; end
      6'd49: begin lane_o5[1] = u_p1_g49_o5; lane_o6[1] = u_p1_g49_o6; end
      6'd50: begin lane_o5[1] = u_p1_g50_o5; lane_o6[1] = u_p1_g50_o6; end
      6'd51: begin lane_o5[1] = u_p1_g51_o5; lane_o6[1] = u_p1_g51_o6; end
      6'd52: begin lane_o5[1] = u_p1_g52_o5; lane_o6[1] = u_p1_g52_o6; end
      6'd53: begin lane_o5[1] = u_p1_g53_o5; lane_o6[1] = u_p1_g53_o6; end
      6'd54: begin lane_o5[1] = u_p1_g54_o5; lane_o6[1] = u_p1_g54_o6; end
      6'd55: begin lane_o5[1] = u_p1_g55_o5; lane_o6[1] = u_p1_g55_o6; end
      6'd56: begin lane_o5[1] = u_p1_g56_o5; lane_o6[1] = u_p1_g56_o6; end
      6'd57: begin lane_o5[1] = u_p1_g57_o5; lane_o6[1] = u_p1_g57_o6; end
      6'd58: begin lane_o5[1] = u_p1_g58_o5; lane_o6[1] = u_p1_g58_o6; end
      6'd59: begin lane_o5[1] = u_p1_g59_o5; lane_o6[1] = u_p1_g59_o6; end
      6'd60: begin lane_o5[1] = u_p1_g60_o5; lane_o6[1] = u_p1_g60_o6; end
      6'd61: begin lane_o5[1] = u_p1_g61_o5; lane_o6[1] = u_p1_g61_o6; end
      6'd62: begin lane_o5[1] = u_p1_g62_o5; lane_o6[1] = u_p1_g62_o6; end
      6'd63: begin lane_o5[1] = u_p1_g63_o5; lane_o6[1] = u_p1_g63_o6; end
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
  wire u_p2_g8_o5, u_p2_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g8_o5), .O6(u_p2_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g8_o5), .o6(u_p2_g8_o6));
`endif
  wire u_p2_g9_o5, u_p2_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g9_o5), .O6(u_p2_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g9_o5), .o6(u_p2_g9_o6));
`endif
  wire u_p2_g10_o5, u_p2_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g10_o5), .O6(u_p2_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g10_o5), .o6(u_p2_g10_o6));
`endif
  wire u_p2_g11_o5, u_p2_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g11_o5), .O6(u_p2_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g11_o5), .o6(u_p2_g11_o6));
`endif
  wire u_p2_g12_o5, u_p2_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g12_o5), .O6(u_p2_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g12_o5), .o6(u_p2_g12_o6));
`endif
  wire u_p2_g13_o5, u_p2_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g13_o5), .O6(u_p2_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g13_o5), .o6(u_p2_g13_o6));
`endif
  wire u_p2_g14_o5, u_p2_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g14_o5), .O6(u_p2_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g14_o5), .o6(u_p2_g14_o6));
`endif
  wire u_p2_g15_o5, u_p2_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g15_o5), .O6(u_p2_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g15_o5), .o6(u_p2_g15_o6));
`endif
  wire u_p2_g16_o5, u_p2_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g16_o5), .O6(u_p2_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g16_o5), .o6(u_p2_g16_o6));
`endif
  wire u_p2_g17_o5, u_p2_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g17_o5), .O6(u_p2_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g17_o5), .o6(u_p2_g17_o6));
`endif
  wire u_p2_g18_o5, u_p2_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g18_o5), .O6(u_p2_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g18_o5), .o6(u_p2_g18_o6));
`endif
  wire u_p2_g19_o5, u_p2_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g19_o5), .O6(u_p2_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g19_o5), .o6(u_p2_g19_o6));
`endif
  wire u_p2_g20_o5, u_p2_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g20_o5), .O6(u_p2_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g20_o5), .o6(u_p2_g20_o6));
`endif
  wire u_p2_g21_o5, u_p2_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g21_o5), .O6(u_p2_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g21_o5), .o6(u_p2_g21_o6));
`endif
  wire u_p2_g22_o5, u_p2_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g22_o5), .O6(u_p2_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g22_o5), .o6(u_p2_g22_o6));
`endif
  wire u_p2_g23_o5, u_p2_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g23_o5), .O6(u_p2_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g23_o5), .o6(u_p2_g23_o6));
`endif
  wire u_p2_g24_o5, u_p2_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g24_o5), .O6(u_p2_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g24_o5), .o6(u_p2_g24_o6));
`endif
  wire u_p2_g25_o5, u_p2_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g25_o5), .O6(u_p2_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g25_o5), .o6(u_p2_g25_o6));
`endif
  wire u_p2_g26_o5, u_p2_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g26_o5), .O6(u_p2_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g26_o5), .o6(u_p2_g26_o6));
`endif
  wire u_p2_g27_o5, u_p2_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g27_o5), .O6(u_p2_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g27_o5), .o6(u_p2_g27_o6));
`endif
  wire u_p2_g28_o5, u_p2_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g28_o5), .O6(u_p2_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g28_o5), .o6(u_p2_g28_o6));
`endif
  wire u_p2_g29_o5, u_p2_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g29_o5), .O6(u_p2_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g29_o5), .o6(u_p2_g29_o6));
`endif
  wire u_p2_g30_o5, u_p2_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g30_o5), .O6(u_p2_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g30_o5), .o6(u_p2_g30_o6));
`endif
  wire u_p2_g31_o5, u_p2_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g31_o5), .O6(u_p2_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g31_o5), .o6(u_p2_g31_o6));
`endif
  wire u_p2_g32_o5, u_p2_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g32_o5), .O6(u_p2_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g32_o5), .o6(u_p2_g32_o6));
`endif
  wire u_p2_g33_o5, u_p2_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g33_o5), .O6(u_p2_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g33_o5), .o6(u_p2_g33_o6));
`endif
  wire u_p2_g34_o5, u_p2_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g34_o5), .O6(u_p2_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g34_o5), .o6(u_p2_g34_o6));
`endif
  wire u_p2_g35_o5, u_p2_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g35_o5), .O6(u_p2_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g35_o5), .o6(u_p2_g35_o6));
`endif
  wire u_p2_g36_o5, u_p2_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g36_o5), .O6(u_p2_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g36_o5), .o6(u_p2_g36_o6));
`endif
  wire u_p2_g37_o5, u_p2_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g37_o5), .O6(u_p2_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g37_o5), .o6(u_p2_g37_o6));
`endif
  wire u_p2_g38_o5, u_p2_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g38_o5), .O6(u_p2_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g38_o5), .o6(u_p2_g38_o6));
`endif
  wire u_p2_g39_o5, u_p2_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g39_o5), .O6(u_p2_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g39_o5), .o6(u_p2_g39_o6));
`endif
  wire u_p2_g40_o5, u_p2_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g40_o5), .O6(u_p2_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g40_o5), .o6(u_p2_g40_o6));
`endif
  wire u_p2_g41_o5, u_p2_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g41_o5), .O6(u_p2_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g41_o5), .o6(u_p2_g41_o6));
`endif
  wire u_p2_g42_o5, u_p2_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g42_o5), .O6(u_p2_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g42_o5), .o6(u_p2_g42_o6));
`endif
  wire u_p2_g43_o5, u_p2_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g43_o5), .O6(u_p2_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g43_o5), .o6(u_p2_g43_o6));
`endif
  wire u_p2_g44_o5, u_p2_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g44_o5), .O6(u_p2_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g44_o5), .o6(u_p2_g44_o6));
`endif
  wire u_p2_g45_o5, u_p2_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g45_o5), .O6(u_p2_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g45_o5), .o6(u_p2_g45_o6));
`endif
  wire u_p2_g46_o5, u_p2_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g46_o5), .O6(u_p2_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g46_o5), .o6(u_p2_g46_o6));
`endif
  wire u_p2_g47_o5, u_p2_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g47_o5), .O6(u_p2_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g47_o5), .o6(u_p2_g47_o6));
`endif
  wire u_p2_g48_o5, u_p2_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g48_o5), .O6(u_p2_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g48_o5), .o6(u_p2_g48_o6));
`endif
  wire u_p2_g49_o5, u_p2_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g49_o5), .O6(u_p2_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g49_o5), .o6(u_p2_g49_o6));
`endif
  wire u_p2_g50_o5, u_p2_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g50_o5), .O6(u_p2_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g50_o5), .o6(u_p2_g50_o6));
`endif
  wire u_p2_g51_o5, u_p2_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g51_o5), .O6(u_p2_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g51_o5), .o6(u_p2_g51_o6));
`endif
  wire u_p2_g52_o5, u_p2_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g52_o5), .O6(u_p2_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g52_o5), .o6(u_p2_g52_o6));
`endif
  wire u_p2_g53_o5, u_p2_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g53_o5), .O6(u_p2_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g53_o5), .o6(u_p2_g53_o6));
`endif
  wire u_p2_g54_o5, u_p2_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g54_o5), .O6(u_p2_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g54_o5), .o6(u_p2_g54_o6));
`endif
  wire u_p2_g55_o5, u_p2_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g55_o5), .O6(u_p2_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g55_o5), .o6(u_p2_g55_o6));
`endif
  wire u_p2_g56_o5, u_p2_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g56_o5), .O6(u_p2_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g56_o5), .o6(u_p2_g56_o6));
`endif
  wire u_p2_g57_o5, u_p2_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g57_o5), .O6(u_p2_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g57_o5), .o6(u_p2_g57_o6));
`endif
  wire u_p2_g58_o5, u_p2_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g58_o5), .O6(u_p2_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g58_o5), .o6(u_p2_g58_o6));
`endif
  wire u_p2_g59_o5, u_p2_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g59_o5), .O6(u_p2_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g59_o5), .o6(u_p2_g59_o6));
`endif
  wire u_p2_g60_o5, u_p2_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g60_o5), .O6(u_p2_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g60_o5), .o6(u_p2_g60_o6));
`endif
  wire u_p2_g61_o5, u_p2_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g61_o5), .O6(u_p2_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g61_o5), .o6(u_p2_g61_o6));
`endif
  wire u_p2_g62_o5, u_p2_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g62_o5), .O6(u_p2_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g62_o5), .o6(u_p2_g62_o6));
`endif
  wire u_p2_g63_o5, u_p2_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p2_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g63_o5), .O6(u_p2_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p2_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g63_o5), .o6(u_p2_g63_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      6'd0: begin lane_o5[2] = u_p2_g0_o5; lane_o6[2] = u_p2_g0_o6; end
      6'd1: begin lane_o5[2] = u_p2_g1_o5; lane_o6[2] = u_p2_g1_o6; end
      6'd2: begin lane_o5[2] = u_p2_g2_o5; lane_o6[2] = u_p2_g2_o6; end
      6'd3: begin lane_o5[2] = u_p2_g3_o5; lane_o6[2] = u_p2_g3_o6; end
      6'd4: begin lane_o5[2] = u_p2_g4_o5; lane_o6[2] = u_p2_g4_o6; end
      6'd5: begin lane_o5[2] = u_p2_g5_o5; lane_o6[2] = u_p2_g5_o6; end
      6'd6: begin lane_o5[2] = u_p2_g6_o5; lane_o6[2] = u_p2_g6_o6; end
      6'd7: begin lane_o5[2] = u_p2_g7_o5; lane_o6[2] = u_p2_g7_o6; end
      6'd8: begin lane_o5[2] = u_p2_g8_o5; lane_o6[2] = u_p2_g8_o6; end
      6'd9: begin lane_o5[2] = u_p2_g9_o5; lane_o6[2] = u_p2_g9_o6; end
      6'd10: begin lane_o5[2] = u_p2_g10_o5; lane_o6[2] = u_p2_g10_o6; end
      6'd11: begin lane_o5[2] = u_p2_g11_o5; lane_o6[2] = u_p2_g11_o6; end
      6'd12: begin lane_o5[2] = u_p2_g12_o5; lane_o6[2] = u_p2_g12_o6; end
      6'd13: begin lane_o5[2] = u_p2_g13_o5; lane_o6[2] = u_p2_g13_o6; end
      6'd14: begin lane_o5[2] = u_p2_g14_o5; lane_o6[2] = u_p2_g14_o6; end
      6'd15: begin lane_o5[2] = u_p2_g15_o5; lane_o6[2] = u_p2_g15_o6; end
      6'd16: begin lane_o5[2] = u_p2_g16_o5; lane_o6[2] = u_p2_g16_o6; end
      6'd17: begin lane_o5[2] = u_p2_g17_o5; lane_o6[2] = u_p2_g17_o6; end
      6'd18: begin lane_o5[2] = u_p2_g18_o5; lane_o6[2] = u_p2_g18_o6; end
      6'd19: begin lane_o5[2] = u_p2_g19_o5; lane_o6[2] = u_p2_g19_o6; end
      6'd20: begin lane_o5[2] = u_p2_g20_o5; lane_o6[2] = u_p2_g20_o6; end
      6'd21: begin lane_o5[2] = u_p2_g21_o5; lane_o6[2] = u_p2_g21_o6; end
      6'd22: begin lane_o5[2] = u_p2_g22_o5; lane_o6[2] = u_p2_g22_o6; end
      6'd23: begin lane_o5[2] = u_p2_g23_o5; lane_o6[2] = u_p2_g23_o6; end
      6'd24: begin lane_o5[2] = u_p2_g24_o5; lane_o6[2] = u_p2_g24_o6; end
      6'd25: begin lane_o5[2] = u_p2_g25_o5; lane_o6[2] = u_p2_g25_o6; end
      6'd26: begin lane_o5[2] = u_p2_g26_o5; lane_o6[2] = u_p2_g26_o6; end
      6'd27: begin lane_o5[2] = u_p2_g27_o5; lane_o6[2] = u_p2_g27_o6; end
      6'd28: begin lane_o5[2] = u_p2_g28_o5; lane_o6[2] = u_p2_g28_o6; end
      6'd29: begin lane_o5[2] = u_p2_g29_o5; lane_o6[2] = u_p2_g29_o6; end
      6'd30: begin lane_o5[2] = u_p2_g30_o5; lane_o6[2] = u_p2_g30_o6; end
      6'd31: begin lane_o5[2] = u_p2_g31_o5; lane_o6[2] = u_p2_g31_o6; end
      6'd32: begin lane_o5[2] = u_p2_g32_o5; lane_o6[2] = u_p2_g32_o6; end
      6'd33: begin lane_o5[2] = u_p2_g33_o5; lane_o6[2] = u_p2_g33_o6; end
      6'd34: begin lane_o5[2] = u_p2_g34_o5; lane_o6[2] = u_p2_g34_o6; end
      6'd35: begin lane_o5[2] = u_p2_g35_o5; lane_o6[2] = u_p2_g35_o6; end
      6'd36: begin lane_o5[2] = u_p2_g36_o5; lane_o6[2] = u_p2_g36_o6; end
      6'd37: begin lane_o5[2] = u_p2_g37_o5; lane_o6[2] = u_p2_g37_o6; end
      6'd38: begin lane_o5[2] = u_p2_g38_o5; lane_o6[2] = u_p2_g38_o6; end
      6'd39: begin lane_o5[2] = u_p2_g39_o5; lane_o6[2] = u_p2_g39_o6; end
      6'd40: begin lane_o5[2] = u_p2_g40_o5; lane_o6[2] = u_p2_g40_o6; end
      6'd41: begin lane_o5[2] = u_p2_g41_o5; lane_o6[2] = u_p2_g41_o6; end
      6'd42: begin lane_o5[2] = u_p2_g42_o5; lane_o6[2] = u_p2_g42_o6; end
      6'd43: begin lane_o5[2] = u_p2_g43_o5; lane_o6[2] = u_p2_g43_o6; end
      6'd44: begin lane_o5[2] = u_p2_g44_o5; lane_o6[2] = u_p2_g44_o6; end
      6'd45: begin lane_o5[2] = u_p2_g45_o5; lane_o6[2] = u_p2_g45_o6; end
      6'd46: begin lane_o5[2] = u_p2_g46_o5; lane_o6[2] = u_p2_g46_o6; end
      6'd47: begin lane_o5[2] = u_p2_g47_o5; lane_o6[2] = u_p2_g47_o6; end
      6'd48: begin lane_o5[2] = u_p2_g48_o5; lane_o6[2] = u_p2_g48_o6; end
      6'd49: begin lane_o5[2] = u_p2_g49_o5; lane_o6[2] = u_p2_g49_o6; end
      6'd50: begin lane_o5[2] = u_p2_g50_o5; lane_o6[2] = u_p2_g50_o6; end
      6'd51: begin lane_o5[2] = u_p2_g51_o5; lane_o6[2] = u_p2_g51_o6; end
      6'd52: begin lane_o5[2] = u_p2_g52_o5; lane_o6[2] = u_p2_g52_o6; end
      6'd53: begin lane_o5[2] = u_p2_g53_o5; lane_o6[2] = u_p2_g53_o6; end
      6'd54: begin lane_o5[2] = u_p2_g54_o5; lane_o6[2] = u_p2_g54_o6; end
      6'd55: begin lane_o5[2] = u_p2_g55_o5; lane_o6[2] = u_p2_g55_o6; end
      6'd56: begin lane_o5[2] = u_p2_g56_o5; lane_o6[2] = u_p2_g56_o6; end
      6'd57: begin lane_o5[2] = u_p2_g57_o5; lane_o6[2] = u_p2_g57_o6; end
      6'd58: begin lane_o5[2] = u_p2_g58_o5; lane_o6[2] = u_p2_g58_o6; end
      6'd59: begin lane_o5[2] = u_p2_g59_o5; lane_o6[2] = u_p2_g59_o6; end
      6'd60: begin lane_o5[2] = u_p2_g60_o5; lane_o6[2] = u_p2_g60_o6; end
      6'd61: begin lane_o5[2] = u_p2_g61_o5; lane_o6[2] = u_p2_g61_o6; end
      6'd62: begin lane_o5[2] = u_p2_g62_o5; lane_o6[2] = u_p2_g62_o6; end
      6'd63: begin lane_o5[2] = u_p2_g63_o5; lane_o6[2] = u_p2_g63_o6; end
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
  wire u_p3_g8_o5, u_p3_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g8_o5), .O6(u_p3_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g8_o5), .o6(u_p3_g8_o6));
`endif
  wire u_p3_g9_o5, u_p3_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g9_o5), .O6(u_p3_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g9_o5), .o6(u_p3_g9_o6));
`endif
  wire u_p3_g10_o5, u_p3_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g10_o5), .O6(u_p3_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g10_o5), .o6(u_p3_g10_o6));
`endif
  wire u_p3_g11_o5, u_p3_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g11_o5), .O6(u_p3_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g11_o5), .o6(u_p3_g11_o6));
`endif
  wire u_p3_g12_o5, u_p3_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g12_o5), .O6(u_p3_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g12_o5), .o6(u_p3_g12_o6));
`endif
  wire u_p3_g13_o5, u_p3_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g13_o5), .O6(u_p3_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g13_o5), .o6(u_p3_g13_o6));
`endif
  wire u_p3_g14_o5, u_p3_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g14_o5), .O6(u_p3_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g14_o5), .o6(u_p3_g14_o6));
`endif
  wire u_p3_g15_o5, u_p3_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g15_o5), .O6(u_p3_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g15_o5), .o6(u_p3_g15_o6));
`endif
  wire u_p3_g16_o5, u_p3_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g16_o5), .O6(u_p3_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g16_o5), .o6(u_p3_g16_o6));
`endif
  wire u_p3_g17_o5, u_p3_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g17_o5), .O6(u_p3_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g17_o5), .o6(u_p3_g17_o6));
`endif
  wire u_p3_g18_o5, u_p3_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g18_o5), .O6(u_p3_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g18_o5), .o6(u_p3_g18_o6));
`endif
  wire u_p3_g19_o5, u_p3_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g19_o5), .O6(u_p3_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g19_o5), .o6(u_p3_g19_o6));
`endif
  wire u_p3_g20_o5, u_p3_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g20_o5), .O6(u_p3_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g20_o5), .o6(u_p3_g20_o6));
`endif
  wire u_p3_g21_o5, u_p3_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g21_o5), .O6(u_p3_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g21_o5), .o6(u_p3_g21_o6));
`endif
  wire u_p3_g22_o5, u_p3_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g22_o5), .O6(u_p3_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g22_o5), .o6(u_p3_g22_o6));
`endif
  wire u_p3_g23_o5, u_p3_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g23_o5), .O6(u_p3_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g23_o5), .o6(u_p3_g23_o6));
`endif
  wire u_p3_g24_o5, u_p3_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g24_o5), .O6(u_p3_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g24_o5), .o6(u_p3_g24_o6));
`endif
  wire u_p3_g25_o5, u_p3_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g25_o5), .O6(u_p3_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g25_o5), .o6(u_p3_g25_o6));
`endif
  wire u_p3_g26_o5, u_p3_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g26_o5), .O6(u_p3_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g26_o5), .o6(u_p3_g26_o6));
`endif
  wire u_p3_g27_o5, u_p3_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g27_o5), .O6(u_p3_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g27_o5), .o6(u_p3_g27_o6));
`endif
  wire u_p3_g28_o5, u_p3_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g28_o5), .O6(u_p3_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g28_o5), .o6(u_p3_g28_o6));
`endif
  wire u_p3_g29_o5, u_p3_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g29_o5), .O6(u_p3_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g29_o5), .o6(u_p3_g29_o6));
`endif
  wire u_p3_g30_o5, u_p3_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g30_o5), .O6(u_p3_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g30_o5), .o6(u_p3_g30_o6));
`endif
  wire u_p3_g31_o5, u_p3_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g31_o5), .O6(u_p3_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g31_o5), .o6(u_p3_g31_o6));
`endif
  wire u_p3_g32_o5, u_p3_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g32_o5), .O6(u_p3_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g32_o5), .o6(u_p3_g32_o6));
`endif
  wire u_p3_g33_o5, u_p3_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g33_o5), .O6(u_p3_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g33_o5), .o6(u_p3_g33_o6));
`endif
  wire u_p3_g34_o5, u_p3_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g34_o5), .O6(u_p3_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g34_o5), .o6(u_p3_g34_o6));
`endif
  wire u_p3_g35_o5, u_p3_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g35_o5), .O6(u_p3_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g35_o5), .o6(u_p3_g35_o6));
`endif
  wire u_p3_g36_o5, u_p3_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g36_o5), .O6(u_p3_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g36_o5), .o6(u_p3_g36_o6));
`endif
  wire u_p3_g37_o5, u_p3_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g37_o5), .O6(u_p3_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g37_o5), .o6(u_p3_g37_o6));
`endif
  wire u_p3_g38_o5, u_p3_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g38_o5), .O6(u_p3_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g38_o5), .o6(u_p3_g38_o6));
`endif
  wire u_p3_g39_o5, u_p3_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g39_o5), .O6(u_p3_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g39_o5), .o6(u_p3_g39_o6));
`endif
  wire u_p3_g40_o5, u_p3_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g40_o5), .O6(u_p3_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g40_o5), .o6(u_p3_g40_o6));
`endif
  wire u_p3_g41_o5, u_p3_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g41_o5), .O6(u_p3_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g41_o5), .o6(u_p3_g41_o6));
`endif
  wire u_p3_g42_o5, u_p3_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g42_o5), .O6(u_p3_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g42_o5), .o6(u_p3_g42_o6));
`endif
  wire u_p3_g43_o5, u_p3_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g43_o5), .O6(u_p3_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g43_o5), .o6(u_p3_g43_o6));
`endif
  wire u_p3_g44_o5, u_p3_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g44_o5), .O6(u_p3_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g44_o5), .o6(u_p3_g44_o6));
`endif
  wire u_p3_g45_o5, u_p3_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g45_o5), .O6(u_p3_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g45_o5), .o6(u_p3_g45_o6));
`endif
  wire u_p3_g46_o5, u_p3_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g46_o5), .O6(u_p3_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g46_o5), .o6(u_p3_g46_o6));
`endif
  wire u_p3_g47_o5, u_p3_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g47_o5), .O6(u_p3_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g47_o5), .o6(u_p3_g47_o6));
`endif
  wire u_p3_g48_o5, u_p3_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g48_o5), .O6(u_p3_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g48_o5), .o6(u_p3_g48_o6));
`endif
  wire u_p3_g49_o5, u_p3_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g49_o5), .O6(u_p3_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g49_o5), .o6(u_p3_g49_o6));
`endif
  wire u_p3_g50_o5, u_p3_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g50_o5), .O6(u_p3_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g50_o5), .o6(u_p3_g50_o6));
`endif
  wire u_p3_g51_o5, u_p3_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g51_o5), .O6(u_p3_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g51_o5), .o6(u_p3_g51_o6));
`endif
  wire u_p3_g52_o5, u_p3_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g52_o5), .O6(u_p3_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g52_o5), .o6(u_p3_g52_o6));
`endif
  wire u_p3_g53_o5, u_p3_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g53_o5), .O6(u_p3_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g53_o5), .o6(u_p3_g53_o6));
`endif
  wire u_p3_g54_o5, u_p3_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g54_o5), .O6(u_p3_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g54_o5), .o6(u_p3_g54_o6));
`endif
  wire u_p3_g55_o5, u_p3_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g55_o5), .O6(u_p3_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g55_o5), .o6(u_p3_g55_o6));
`endif
  wire u_p3_g56_o5, u_p3_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g56_o5), .O6(u_p3_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g56_o5), .o6(u_p3_g56_o6));
`endif
  wire u_p3_g57_o5, u_p3_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g57_o5), .O6(u_p3_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g57_o5), .o6(u_p3_g57_o6));
`endif
  wire u_p3_g58_o5, u_p3_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g58_o5), .O6(u_p3_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g58_o5), .o6(u_p3_g58_o6));
`endif
  wire u_p3_g59_o5, u_p3_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g59_o5), .O6(u_p3_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g59_o5), .o6(u_p3_g59_o6));
`endif
  wire u_p3_g60_o5, u_p3_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g60_o5), .O6(u_p3_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g60_o5), .o6(u_p3_g60_o6));
`endif
  wire u_p3_g61_o5, u_p3_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g61_o5), .O6(u_p3_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g61_o5), .o6(u_p3_g61_o6));
`endif
  wire u_p3_g62_o5, u_p3_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g62_o5), .O6(u_p3_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g62_o5), .o6(u_p3_g62_o6));
`endif
  wire u_p3_g63_o5, u_p3_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p3_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g63_o5), .O6(u_p3_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p3_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g63_o5), .o6(u_p3_g63_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      6'd0: begin lane_o5[3] = u_p3_g0_o5; lane_o6[3] = u_p3_g0_o6; end
      6'd1: begin lane_o5[3] = u_p3_g1_o5; lane_o6[3] = u_p3_g1_o6; end
      6'd2: begin lane_o5[3] = u_p3_g2_o5; lane_o6[3] = u_p3_g2_o6; end
      6'd3: begin lane_o5[3] = u_p3_g3_o5; lane_o6[3] = u_p3_g3_o6; end
      6'd4: begin lane_o5[3] = u_p3_g4_o5; lane_o6[3] = u_p3_g4_o6; end
      6'd5: begin lane_o5[3] = u_p3_g5_o5; lane_o6[3] = u_p3_g5_o6; end
      6'd6: begin lane_o5[3] = u_p3_g6_o5; lane_o6[3] = u_p3_g6_o6; end
      6'd7: begin lane_o5[3] = u_p3_g7_o5; lane_o6[3] = u_p3_g7_o6; end
      6'd8: begin lane_o5[3] = u_p3_g8_o5; lane_o6[3] = u_p3_g8_o6; end
      6'd9: begin lane_o5[3] = u_p3_g9_o5; lane_o6[3] = u_p3_g9_o6; end
      6'd10: begin lane_o5[3] = u_p3_g10_o5; lane_o6[3] = u_p3_g10_o6; end
      6'd11: begin lane_o5[3] = u_p3_g11_o5; lane_o6[3] = u_p3_g11_o6; end
      6'd12: begin lane_o5[3] = u_p3_g12_o5; lane_o6[3] = u_p3_g12_o6; end
      6'd13: begin lane_o5[3] = u_p3_g13_o5; lane_o6[3] = u_p3_g13_o6; end
      6'd14: begin lane_o5[3] = u_p3_g14_o5; lane_o6[3] = u_p3_g14_o6; end
      6'd15: begin lane_o5[3] = u_p3_g15_o5; lane_o6[3] = u_p3_g15_o6; end
      6'd16: begin lane_o5[3] = u_p3_g16_o5; lane_o6[3] = u_p3_g16_o6; end
      6'd17: begin lane_o5[3] = u_p3_g17_o5; lane_o6[3] = u_p3_g17_o6; end
      6'd18: begin lane_o5[3] = u_p3_g18_o5; lane_o6[3] = u_p3_g18_o6; end
      6'd19: begin lane_o5[3] = u_p3_g19_o5; lane_o6[3] = u_p3_g19_o6; end
      6'd20: begin lane_o5[3] = u_p3_g20_o5; lane_o6[3] = u_p3_g20_o6; end
      6'd21: begin lane_o5[3] = u_p3_g21_o5; lane_o6[3] = u_p3_g21_o6; end
      6'd22: begin lane_o5[3] = u_p3_g22_o5; lane_o6[3] = u_p3_g22_o6; end
      6'd23: begin lane_o5[3] = u_p3_g23_o5; lane_o6[3] = u_p3_g23_o6; end
      6'd24: begin lane_o5[3] = u_p3_g24_o5; lane_o6[3] = u_p3_g24_o6; end
      6'd25: begin lane_o5[3] = u_p3_g25_o5; lane_o6[3] = u_p3_g25_o6; end
      6'd26: begin lane_o5[3] = u_p3_g26_o5; lane_o6[3] = u_p3_g26_o6; end
      6'd27: begin lane_o5[3] = u_p3_g27_o5; lane_o6[3] = u_p3_g27_o6; end
      6'd28: begin lane_o5[3] = u_p3_g28_o5; lane_o6[3] = u_p3_g28_o6; end
      6'd29: begin lane_o5[3] = u_p3_g29_o5; lane_o6[3] = u_p3_g29_o6; end
      6'd30: begin lane_o5[3] = u_p3_g30_o5; lane_o6[3] = u_p3_g30_o6; end
      6'd31: begin lane_o5[3] = u_p3_g31_o5; lane_o6[3] = u_p3_g31_o6; end
      6'd32: begin lane_o5[3] = u_p3_g32_o5; lane_o6[3] = u_p3_g32_o6; end
      6'd33: begin lane_o5[3] = u_p3_g33_o5; lane_o6[3] = u_p3_g33_o6; end
      6'd34: begin lane_o5[3] = u_p3_g34_o5; lane_o6[3] = u_p3_g34_o6; end
      6'd35: begin lane_o5[3] = u_p3_g35_o5; lane_o6[3] = u_p3_g35_o6; end
      6'd36: begin lane_o5[3] = u_p3_g36_o5; lane_o6[3] = u_p3_g36_o6; end
      6'd37: begin lane_o5[3] = u_p3_g37_o5; lane_o6[3] = u_p3_g37_o6; end
      6'd38: begin lane_o5[3] = u_p3_g38_o5; lane_o6[3] = u_p3_g38_o6; end
      6'd39: begin lane_o5[3] = u_p3_g39_o5; lane_o6[3] = u_p3_g39_o6; end
      6'd40: begin lane_o5[3] = u_p3_g40_o5; lane_o6[3] = u_p3_g40_o6; end
      6'd41: begin lane_o5[3] = u_p3_g41_o5; lane_o6[3] = u_p3_g41_o6; end
      6'd42: begin lane_o5[3] = u_p3_g42_o5; lane_o6[3] = u_p3_g42_o6; end
      6'd43: begin lane_o5[3] = u_p3_g43_o5; lane_o6[3] = u_p3_g43_o6; end
      6'd44: begin lane_o5[3] = u_p3_g44_o5; lane_o6[3] = u_p3_g44_o6; end
      6'd45: begin lane_o5[3] = u_p3_g45_o5; lane_o6[3] = u_p3_g45_o6; end
      6'd46: begin lane_o5[3] = u_p3_g46_o5; lane_o6[3] = u_p3_g46_o6; end
      6'd47: begin lane_o5[3] = u_p3_g47_o5; lane_o6[3] = u_p3_g47_o6; end
      6'd48: begin lane_o5[3] = u_p3_g48_o5; lane_o6[3] = u_p3_g48_o6; end
      6'd49: begin lane_o5[3] = u_p3_g49_o5; lane_o6[3] = u_p3_g49_o6; end
      6'd50: begin lane_o5[3] = u_p3_g50_o5; lane_o6[3] = u_p3_g50_o6; end
      6'd51: begin lane_o5[3] = u_p3_g51_o5; lane_o6[3] = u_p3_g51_o6; end
      6'd52: begin lane_o5[3] = u_p3_g52_o5; lane_o6[3] = u_p3_g52_o6; end
      6'd53: begin lane_o5[3] = u_p3_g53_o5; lane_o6[3] = u_p3_g53_o6; end
      6'd54: begin lane_o5[3] = u_p3_g54_o5; lane_o6[3] = u_p3_g54_o6; end
      6'd55: begin lane_o5[3] = u_p3_g55_o5; lane_o6[3] = u_p3_g55_o6; end
      6'd56: begin lane_o5[3] = u_p3_g56_o5; lane_o6[3] = u_p3_g56_o6; end
      6'd57: begin lane_o5[3] = u_p3_g57_o5; lane_o6[3] = u_p3_g57_o6; end
      6'd58: begin lane_o5[3] = u_p3_g58_o5; lane_o6[3] = u_p3_g58_o6; end
      6'd59: begin lane_o5[3] = u_p3_g59_o5; lane_o6[3] = u_p3_g59_o6; end
      6'd60: begin lane_o5[3] = u_p3_g60_o5; lane_o6[3] = u_p3_g60_o6; end
      6'd61: begin lane_o5[3] = u_p3_g61_o5; lane_o6[3] = u_p3_g61_o6; end
      6'd62: begin lane_o5[3] = u_p3_g62_o5; lane_o6[3] = u_p3_g62_o6; end
      6'd63: begin lane_o5[3] = u_p3_g63_o5; lane_o6[3] = u_p3_g63_o6; end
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
  wire u_p4_g8_o5, u_p4_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g8_o5), .O6(u_p4_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g8_o5), .o6(u_p4_g8_o6));
`endif
  wire u_p4_g9_o5, u_p4_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g9_o5), .O6(u_p4_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g9_o5), .o6(u_p4_g9_o6));
`endif
  wire u_p4_g10_o5, u_p4_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g10_o5), .O6(u_p4_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g10_o5), .o6(u_p4_g10_o6));
`endif
  wire u_p4_g11_o5, u_p4_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g11_o5), .O6(u_p4_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g11_o5), .o6(u_p4_g11_o6));
`endif
  wire u_p4_g12_o5, u_p4_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g12_o5), .O6(u_p4_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g12_o5), .o6(u_p4_g12_o6));
`endif
  wire u_p4_g13_o5, u_p4_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g13_o5), .O6(u_p4_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g13_o5), .o6(u_p4_g13_o6));
`endif
  wire u_p4_g14_o5, u_p4_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g14_o5), .O6(u_p4_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g14_o5), .o6(u_p4_g14_o6));
`endif
  wire u_p4_g15_o5, u_p4_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g15_o5), .O6(u_p4_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g15_o5), .o6(u_p4_g15_o6));
`endif
  wire u_p4_g16_o5, u_p4_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g16_o5), .O6(u_p4_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g16_o5), .o6(u_p4_g16_o6));
`endif
  wire u_p4_g17_o5, u_p4_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g17_o5), .O6(u_p4_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g17_o5), .o6(u_p4_g17_o6));
`endif
  wire u_p4_g18_o5, u_p4_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g18_o5), .O6(u_p4_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g18_o5), .o6(u_p4_g18_o6));
`endif
  wire u_p4_g19_o5, u_p4_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g19_o5), .O6(u_p4_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g19_o5), .o6(u_p4_g19_o6));
`endif
  wire u_p4_g20_o5, u_p4_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g20_o5), .O6(u_p4_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g20_o5), .o6(u_p4_g20_o6));
`endif
  wire u_p4_g21_o5, u_p4_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g21_o5), .O6(u_p4_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g21_o5), .o6(u_p4_g21_o6));
`endif
  wire u_p4_g22_o5, u_p4_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g22_o5), .O6(u_p4_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g22_o5), .o6(u_p4_g22_o6));
`endif
  wire u_p4_g23_o5, u_p4_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g23_o5), .O6(u_p4_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g23_o5), .o6(u_p4_g23_o6));
`endif
  wire u_p4_g24_o5, u_p4_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g24_o5), .O6(u_p4_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g24_o5), .o6(u_p4_g24_o6));
`endif
  wire u_p4_g25_o5, u_p4_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g25_o5), .O6(u_p4_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g25_o5), .o6(u_p4_g25_o6));
`endif
  wire u_p4_g26_o5, u_p4_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g26_o5), .O6(u_p4_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g26_o5), .o6(u_p4_g26_o6));
`endif
  wire u_p4_g27_o5, u_p4_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g27_o5), .O6(u_p4_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g27_o5), .o6(u_p4_g27_o6));
`endif
  wire u_p4_g28_o5, u_p4_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g28_o5), .O6(u_p4_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g28_o5), .o6(u_p4_g28_o6));
`endif
  wire u_p4_g29_o5, u_p4_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g29_o5), .O6(u_p4_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g29_o5), .o6(u_p4_g29_o6));
`endif
  wire u_p4_g30_o5, u_p4_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g30_o5), .O6(u_p4_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g30_o5), .o6(u_p4_g30_o6));
`endif
  wire u_p4_g31_o5, u_p4_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g31_o5), .O6(u_p4_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g31_o5), .o6(u_p4_g31_o6));
`endif
  wire u_p4_g32_o5, u_p4_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g32_o5), .O6(u_p4_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g32_o5), .o6(u_p4_g32_o6));
`endif
  wire u_p4_g33_o5, u_p4_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g33_o5), .O6(u_p4_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g33_o5), .o6(u_p4_g33_o6));
`endif
  wire u_p4_g34_o5, u_p4_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g34_o5), .O6(u_p4_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g34_o5), .o6(u_p4_g34_o6));
`endif
  wire u_p4_g35_o5, u_p4_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g35_o5), .O6(u_p4_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g35_o5), .o6(u_p4_g35_o6));
`endif
  wire u_p4_g36_o5, u_p4_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g36_o5), .O6(u_p4_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g36_o5), .o6(u_p4_g36_o6));
`endif
  wire u_p4_g37_o5, u_p4_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g37_o5), .O6(u_p4_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g37_o5), .o6(u_p4_g37_o6));
`endif
  wire u_p4_g38_o5, u_p4_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g38_o5), .O6(u_p4_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g38_o5), .o6(u_p4_g38_o6));
`endif
  wire u_p4_g39_o5, u_p4_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g39_o5), .O6(u_p4_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g39_o5), .o6(u_p4_g39_o6));
`endif
  wire u_p4_g40_o5, u_p4_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g40_o5), .O6(u_p4_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g40_o5), .o6(u_p4_g40_o6));
`endif
  wire u_p4_g41_o5, u_p4_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g41_o5), .O6(u_p4_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g41_o5), .o6(u_p4_g41_o6));
`endif
  wire u_p4_g42_o5, u_p4_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g42_o5), .O6(u_p4_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g42_o5), .o6(u_p4_g42_o6));
`endif
  wire u_p4_g43_o5, u_p4_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g43_o5), .O6(u_p4_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g43_o5), .o6(u_p4_g43_o6));
`endif
  wire u_p4_g44_o5, u_p4_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g44_o5), .O6(u_p4_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g44_o5), .o6(u_p4_g44_o6));
`endif
  wire u_p4_g45_o5, u_p4_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g45_o5), .O6(u_p4_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g45_o5), .o6(u_p4_g45_o6));
`endif
  wire u_p4_g46_o5, u_p4_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g46_o5), .O6(u_p4_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g46_o5), .o6(u_p4_g46_o6));
`endif
  wire u_p4_g47_o5, u_p4_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g47_o5), .O6(u_p4_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g47_o5), .o6(u_p4_g47_o6));
`endif
  wire u_p4_g48_o5, u_p4_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g48_o5), .O6(u_p4_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g48_o5), .o6(u_p4_g48_o6));
`endif
  wire u_p4_g49_o5, u_p4_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g49_o5), .O6(u_p4_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g49_o5), .o6(u_p4_g49_o6));
`endif
  wire u_p4_g50_o5, u_p4_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g50_o5), .O6(u_p4_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g50_o5), .o6(u_p4_g50_o6));
`endif
  wire u_p4_g51_o5, u_p4_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g51_o5), .O6(u_p4_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g51_o5), .o6(u_p4_g51_o6));
`endif
  wire u_p4_g52_o5, u_p4_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g52_o5), .O6(u_p4_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g52_o5), .o6(u_p4_g52_o6));
`endif
  wire u_p4_g53_o5, u_p4_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g53_o5), .O6(u_p4_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g53_o5), .o6(u_p4_g53_o6));
`endif
  wire u_p4_g54_o5, u_p4_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g54_o5), .O6(u_p4_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g54_o5), .o6(u_p4_g54_o6));
`endif
  wire u_p4_g55_o5, u_p4_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g55_o5), .O6(u_p4_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g55_o5), .o6(u_p4_g55_o6));
`endif
  wire u_p4_g56_o5, u_p4_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g56_o5), .O6(u_p4_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g56_o5), .o6(u_p4_g56_o6));
`endif
  wire u_p4_g57_o5, u_p4_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g57_o5), .O6(u_p4_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g57_o5), .o6(u_p4_g57_o6));
`endif
  wire u_p4_g58_o5, u_p4_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g58_o5), .O6(u_p4_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g58_o5), .o6(u_p4_g58_o6));
`endif
  wire u_p4_g59_o5, u_p4_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g59_o5), .O6(u_p4_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g59_o5), .o6(u_p4_g59_o6));
`endif
  wire u_p4_g60_o5, u_p4_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g60_o5), .O6(u_p4_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g60_o5), .o6(u_p4_g60_o6));
`endif
  wire u_p4_g61_o5, u_p4_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g61_o5), .O6(u_p4_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g61_o5), .o6(u_p4_g61_o6));
`endif
  wire u_p4_g62_o5, u_p4_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g62_o5), .O6(u_p4_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g62_o5), .o6(u_p4_g62_o6));
`endif
  wire u_p4_g63_o5, u_p4_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p4_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g63_o5), .O6(u_p4_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p4_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g63_o5), .o6(u_p4_g63_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      6'd0: begin lane_o5[4] = u_p4_g0_o5; lane_o6[4] = u_p4_g0_o6; end
      6'd1: begin lane_o5[4] = u_p4_g1_o5; lane_o6[4] = u_p4_g1_o6; end
      6'd2: begin lane_o5[4] = u_p4_g2_o5; lane_o6[4] = u_p4_g2_o6; end
      6'd3: begin lane_o5[4] = u_p4_g3_o5; lane_o6[4] = u_p4_g3_o6; end
      6'd4: begin lane_o5[4] = u_p4_g4_o5; lane_o6[4] = u_p4_g4_o6; end
      6'd5: begin lane_o5[4] = u_p4_g5_o5; lane_o6[4] = u_p4_g5_o6; end
      6'd6: begin lane_o5[4] = u_p4_g6_o5; lane_o6[4] = u_p4_g6_o6; end
      6'd7: begin lane_o5[4] = u_p4_g7_o5; lane_o6[4] = u_p4_g7_o6; end
      6'd8: begin lane_o5[4] = u_p4_g8_o5; lane_o6[4] = u_p4_g8_o6; end
      6'd9: begin lane_o5[4] = u_p4_g9_o5; lane_o6[4] = u_p4_g9_o6; end
      6'd10: begin lane_o5[4] = u_p4_g10_o5; lane_o6[4] = u_p4_g10_o6; end
      6'd11: begin lane_o5[4] = u_p4_g11_o5; lane_o6[4] = u_p4_g11_o6; end
      6'd12: begin lane_o5[4] = u_p4_g12_o5; lane_o6[4] = u_p4_g12_o6; end
      6'd13: begin lane_o5[4] = u_p4_g13_o5; lane_o6[4] = u_p4_g13_o6; end
      6'd14: begin lane_o5[4] = u_p4_g14_o5; lane_o6[4] = u_p4_g14_o6; end
      6'd15: begin lane_o5[4] = u_p4_g15_o5; lane_o6[4] = u_p4_g15_o6; end
      6'd16: begin lane_o5[4] = u_p4_g16_o5; lane_o6[4] = u_p4_g16_o6; end
      6'd17: begin lane_o5[4] = u_p4_g17_o5; lane_o6[4] = u_p4_g17_o6; end
      6'd18: begin lane_o5[4] = u_p4_g18_o5; lane_o6[4] = u_p4_g18_o6; end
      6'd19: begin lane_o5[4] = u_p4_g19_o5; lane_o6[4] = u_p4_g19_o6; end
      6'd20: begin lane_o5[4] = u_p4_g20_o5; lane_o6[4] = u_p4_g20_o6; end
      6'd21: begin lane_o5[4] = u_p4_g21_o5; lane_o6[4] = u_p4_g21_o6; end
      6'd22: begin lane_o5[4] = u_p4_g22_o5; lane_o6[4] = u_p4_g22_o6; end
      6'd23: begin lane_o5[4] = u_p4_g23_o5; lane_o6[4] = u_p4_g23_o6; end
      6'd24: begin lane_o5[4] = u_p4_g24_o5; lane_o6[4] = u_p4_g24_o6; end
      6'd25: begin lane_o5[4] = u_p4_g25_o5; lane_o6[4] = u_p4_g25_o6; end
      6'd26: begin lane_o5[4] = u_p4_g26_o5; lane_o6[4] = u_p4_g26_o6; end
      6'd27: begin lane_o5[4] = u_p4_g27_o5; lane_o6[4] = u_p4_g27_o6; end
      6'd28: begin lane_o5[4] = u_p4_g28_o5; lane_o6[4] = u_p4_g28_o6; end
      6'd29: begin lane_o5[4] = u_p4_g29_o5; lane_o6[4] = u_p4_g29_o6; end
      6'd30: begin lane_o5[4] = u_p4_g30_o5; lane_o6[4] = u_p4_g30_o6; end
      6'd31: begin lane_o5[4] = u_p4_g31_o5; lane_o6[4] = u_p4_g31_o6; end
      6'd32: begin lane_o5[4] = u_p4_g32_o5; lane_o6[4] = u_p4_g32_o6; end
      6'd33: begin lane_o5[4] = u_p4_g33_o5; lane_o6[4] = u_p4_g33_o6; end
      6'd34: begin lane_o5[4] = u_p4_g34_o5; lane_o6[4] = u_p4_g34_o6; end
      6'd35: begin lane_o5[4] = u_p4_g35_o5; lane_o6[4] = u_p4_g35_o6; end
      6'd36: begin lane_o5[4] = u_p4_g36_o5; lane_o6[4] = u_p4_g36_o6; end
      6'd37: begin lane_o5[4] = u_p4_g37_o5; lane_o6[4] = u_p4_g37_o6; end
      6'd38: begin lane_o5[4] = u_p4_g38_o5; lane_o6[4] = u_p4_g38_o6; end
      6'd39: begin lane_o5[4] = u_p4_g39_o5; lane_o6[4] = u_p4_g39_o6; end
      6'd40: begin lane_o5[4] = u_p4_g40_o5; lane_o6[4] = u_p4_g40_o6; end
      6'd41: begin lane_o5[4] = u_p4_g41_o5; lane_o6[4] = u_p4_g41_o6; end
      6'd42: begin lane_o5[4] = u_p4_g42_o5; lane_o6[4] = u_p4_g42_o6; end
      6'd43: begin lane_o5[4] = u_p4_g43_o5; lane_o6[4] = u_p4_g43_o6; end
      6'd44: begin lane_o5[4] = u_p4_g44_o5; lane_o6[4] = u_p4_g44_o6; end
      6'd45: begin lane_o5[4] = u_p4_g45_o5; lane_o6[4] = u_p4_g45_o6; end
      6'd46: begin lane_o5[4] = u_p4_g46_o5; lane_o6[4] = u_p4_g46_o6; end
      6'd47: begin lane_o5[4] = u_p4_g47_o5; lane_o6[4] = u_p4_g47_o6; end
      6'd48: begin lane_o5[4] = u_p4_g48_o5; lane_o6[4] = u_p4_g48_o6; end
      6'd49: begin lane_o5[4] = u_p4_g49_o5; lane_o6[4] = u_p4_g49_o6; end
      6'd50: begin lane_o5[4] = u_p4_g50_o5; lane_o6[4] = u_p4_g50_o6; end
      6'd51: begin lane_o5[4] = u_p4_g51_o5; lane_o6[4] = u_p4_g51_o6; end
      6'd52: begin lane_o5[4] = u_p4_g52_o5; lane_o6[4] = u_p4_g52_o6; end
      6'd53: begin lane_o5[4] = u_p4_g53_o5; lane_o6[4] = u_p4_g53_o6; end
      6'd54: begin lane_o5[4] = u_p4_g54_o5; lane_o6[4] = u_p4_g54_o6; end
      6'd55: begin lane_o5[4] = u_p4_g55_o5; lane_o6[4] = u_p4_g55_o6; end
      6'd56: begin lane_o5[4] = u_p4_g56_o5; lane_o6[4] = u_p4_g56_o6; end
      6'd57: begin lane_o5[4] = u_p4_g57_o5; lane_o6[4] = u_p4_g57_o6; end
      6'd58: begin lane_o5[4] = u_p4_g58_o5; lane_o6[4] = u_p4_g58_o6; end
      6'd59: begin lane_o5[4] = u_p4_g59_o5; lane_o6[4] = u_p4_g59_o6; end
      6'd60: begin lane_o5[4] = u_p4_g60_o5; lane_o6[4] = u_p4_g60_o6; end
      6'd61: begin lane_o5[4] = u_p4_g61_o5; lane_o6[4] = u_p4_g61_o6; end
      6'd62: begin lane_o5[4] = u_p4_g62_o5; lane_o6[4] = u_p4_g62_o6; end
      6'd63: begin lane_o5[4] = u_p4_g63_o5; lane_o6[4] = u_p4_g63_o6; end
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
  wire u_p5_g8_o5, u_p5_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g8_o5), .O6(u_p5_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g8_o5), .o6(u_p5_g8_o6));
`endif
  wire u_p5_g9_o5, u_p5_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g9_o5), .O6(u_p5_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g9_o5), .o6(u_p5_g9_o6));
`endif
  wire u_p5_g10_o5, u_p5_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g10_o5), .O6(u_p5_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g10_o5), .o6(u_p5_g10_o6));
`endif
  wire u_p5_g11_o5, u_p5_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g11_o5), .O6(u_p5_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g11_o5), .o6(u_p5_g11_o6));
`endif
  wire u_p5_g12_o5, u_p5_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g12_o5), .O6(u_p5_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g12_o5), .o6(u_p5_g12_o6));
`endif
  wire u_p5_g13_o5, u_p5_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g13_o5), .O6(u_p5_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g13_o5), .o6(u_p5_g13_o6));
`endif
  wire u_p5_g14_o5, u_p5_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g14_o5), .O6(u_p5_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g14_o5), .o6(u_p5_g14_o6));
`endif
  wire u_p5_g15_o5, u_p5_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g15_o5), .O6(u_p5_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g15_o5), .o6(u_p5_g15_o6));
`endif
  wire u_p5_g16_o5, u_p5_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g16_o5), .O6(u_p5_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g16_o5), .o6(u_p5_g16_o6));
`endif
  wire u_p5_g17_o5, u_p5_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g17_o5), .O6(u_p5_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g17_o5), .o6(u_p5_g17_o6));
`endif
  wire u_p5_g18_o5, u_p5_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g18_o5), .O6(u_p5_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g18_o5), .o6(u_p5_g18_o6));
`endif
  wire u_p5_g19_o5, u_p5_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g19_o5), .O6(u_p5_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g19_o5), .o6(u_p5_g19_o6));
`endif
  wire u_p5_g20_o5, u_p5_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g20_o5), .O6(u_p5_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g20_o5), .o6(u_p5_g20_o6));
`endif
  wire u_p5_g21_o5, u_p5_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g21_o5), .O6(u_p5_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g21_o5), .o6(u_p5_g21_o6));
`endif
  wire u_p5_g22_o5, u_p5_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g22_o5), .O6(u_p5_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g22_o5), .o6(u_p5_g22_o6));
`endif
  wire u_p5_g23_o5, u_p5_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g23_o5), .O6(u_p5_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g23_o5), .o6(u_p5_g23_o6));
`endif
  wire u_p5_g24_o5, u_p5_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g24_o5), .O6(u_p5_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g24_o5), .o6(u_p5_g24_o6));
`endif
  wire u_p5_g25_o5, u_p5_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g25_o5), .O6(u_p5_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g25_o5), .o6(u_p5_g25_o6));
`endif
  wire u_p5_g26_o5, u_p5_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g26_o5), .O6(u_p5_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g26_o5), .o6(u_p5_g26_o6));
`endif
  wire u_p5_g27_o5, u_p5_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g27_o5), .O6(u_p5_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g27_o5), .o6(u_p5_g27_o6));
`endif
  wire u_p5_g28_o5, u_p5_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g28_o5), .O6(u_p5_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g28_o5), .o6(u_p5_g28_o6));
`endif
  wire u_p5_g29_o5, u_p5_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g29_o5), .O6(u_p5_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g29_o5), .o6(u_p5_g29_o6));
`endif
  wire u_p5_g30_o5, u_p5_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g30_o5), .O6(u_p5_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g30_o5), .o6(u_p5_g30_o6));
`endif
  wire u_p5_g31_o5, u_p5_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g31_o5), .O6(u_p5_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g31_o5), .o6(u_p5_g31_o6));
`endif
  wire u_p5_g32_o5, u_p5_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g32_o5), .O6(u_p5_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g32_o5), .o6(u_p5_g32_o6));
`endif
  wire u_p5_g33_o5, u_p5_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g33_o5), .O6(u_p5_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g33_o5), .o6(u_p5_g33_o6));
`endif
  wire u_p5_g34_o5, u_p5_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g34_o5), .O6(u_p5_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g34_o5), .o6(u_p5_g34_o6));
`endif
  wire u_p5_g35_o5, u_p5_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g35_o5), .O6(u_p5_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g35_o5), .o6(u_p5_g35_o6));
`endif
  wire u_p5_g36_o5, u_p5_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g36_o5), .O6(u_p5_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g36_o5), .o6(u_p5_g36_o6));
`endif
  wire u_p5_g37_o5, u_p5_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g37_o5), .O6(u_p5_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g37_o5), .o6(u_p5_g37_o6));
`endif
  wire u_p5_g38_o5, u_p5_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g38_o5), .O6(u_p5_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g38_o5), .o6(u_p5_g38_o6));
`endif
  wire u_p5_g39_o5, u_p5_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g39_o5), .O6(u_p5_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g39_o5), .o6(u_p5_g39_o6));
`endif
  wire u_p5_g40_o5, u_p5_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g40_o5), .O6(u_p5_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g40_o5), .o6(u_p5_g40_o6));
`endif
  wire u_p5_g41_o5, u_p5_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g41_o5), .O6(u_p5_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g41_o5), .o6(u_p5_g41_o6));
`endif
  wire u_p5_g42_o5, u_p5_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g42_o5), .O6(u_p5_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g42_o5), .o6(u_p5_g42_o6));
`endif
  wire u_p5_g43_o5, u_p5_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g43_o5), .O6(u_p5_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g43_o5), .o6(u_p5_g43_o6));
`endif
  wire u_p5_g44_o5, u_p5_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g44_o5), .O6(u_p5_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g44_o5), .o6(u_p5_g44_o6));
`endif
  wire u_p5_g45_o5, u_p5_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g45_o5), .O6(u_p5_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g45_o5), .o6(u_p5_g45_o6));
`endif
  wire u_p5_g46_o5, u_p5_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g46_o5), .O6(u_p5_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g46_o5), .o6(u_p5_g46_o6));
`endif
  wire u_p5_g47_o5, u_p5_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g47_o5), .O6(u_p5_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g47_o5), .o6(u_p5_g47_o6));
`endif
  wire u_p5_g48_o5, u_p5_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g48_o5), .O6(u_p5_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g48_o5), .o6(u_p5_g48_o6));
`endif
  wire u_p5_g49_o5, u_p5_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g49_o5), .O6(u_p5_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g49_o5), .o6(u_p5_g49_o6));
`endif
  wire u_p5_g50_o5, u_p5_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g50_o5), .O6(u_p5_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g50_o5), .o6(u_p5_g50_o6));
`endif
  wire u_p5_g51_o5, u_p5_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g51_o5), .O6(u_p5_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g51_o5), .o6(u_p5_g51_o6));
`endif
  wire u_p5_g52_o5, u_p5_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g52_o5), .O6(u_p5_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g52_o5), .o6(u_p5_g52_o6));
`endif
  wire u_p5_g53_o5, u_p5_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g53_o5), .O6(u_p5_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g53_o5), .o6(u_p5_g53_o6));
`endif
  wire u_p5_g54_o5, u_p5_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g54_o5), .O6(u_p5_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g54_o5), .o6(u_p5_g54_o6));
`endif
  wire u_p5_g55_o5, u_p5_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g55_o5), .O6(u_p5_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g55_o5), .o6(u_p5_g55_o6));
`endif
  wire u_p5_g56_o5, u_p5_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g56_o5), .O6(u_p5_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g56_o5), .o6(u_p5_g56_o6));
`endif
  wire u_p5_g57_o5, u_p5_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g57_o5), .O6(u_p5_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g57_o5), .o6(u_p5_g57_o6));
`endif
  wire u_p5_g58_o5, u_p5_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g58_o5), .O6(u_p5_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g58_o5), .o6(u_p5_g58_o6));
`endif
  wire u_p5_g59_o5, u_p5_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g59_o5), .O6(u_p5_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g59_o5), .o6(u_p5_g59_o6));
`endif
  wire u_p5_g60_o5, u_p5_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g60_o5), .O6(u_p5_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g60_o5), .o6(u_p5_g60_o6));
`endif
  wire u_p5_g61_o5, u_p5_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g61_o5), .O6(u_p5_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g61_o5), .o6(u_p5_g61_o6));
`endif
  wire u_p5_g62_o5, u_p5_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g62_o5), .O6(u_p5_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g62_o5), .o6(u_p5_g62_o6));
`endif
  wire u_p5_g63_o5, u_p5_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p5_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g63_o5), .O6(u_p5_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p5_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g63_o5), .o6(u_p5_g63_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      6'd0: begin lane_o5[5] = u_p5_g0_o5; lane_o6[5] = u_p5_g0_o6; end
      6'd1: begin lane_o5[5] = u_p5_g1_o5; lane_o6[5] = u_p5_g1_o6; end
      6'd2: begin lane_o5[5] = u_p5_g2_o5; lane_o6[5] = u_p5_g2_o6; end
      6'd3: begin lane_o5[5] = u_p5_g3_o5; lane_o6[5] = u_p5_g3_o6; end
      6'd4: begin lane_o5[5] = u_p5_g4_o5; lane_o6[5] = u_p5_g4_o6; end
      6'd5: begin lane_o5[5] = u_p5_g5_o5; lane_o6[5] = u_p5_g5_o6; end
      6'd6: begin lane_o5[5] = u_p5_g6_o5; lane_o6[5] = u_p5_g6_o6; end
      6'd7: begin lane_o5[5] = u_p5_g7_o5; lane_o6[5] = u_p5_g7_o6; end
      6'd8: begin lane_o5[5] = u_p5_g8_o5; lane_o6[5] = u_p5_g8_o6; end
      6'd9: begin lane_o5[5] = u_p5_g9_o5; lane_o6[5] = u_p5_g9_o6; end
      6'd10: begin lane_o5[5] = u_p5_g10_o5; lane_o6[5] = u_p5_g10_o6; end
      6'd11: begin lane_o5[5] = u_p5_g11_o5; lane_o6[5] = u_p5_g11_o6; end
      6'd12: begin lane_o5[5] = u_p5_g12_o5; lane_o6[5] = u_p5_g12_o6; end
      6'd13: begin lane_o5[5] = u_p5_g13_o5; lane_o6[5] = u_p5_g13_o6; end
      6'd14: begin lane_o5[5] = u_p5_g14_o5; lane_o6[5] = u_p5_g14_o6; end
      6'd15: begin lane_o5[5] = u_p5_g15_o5; lane_o6[5] = u_p5_g15_o6; end
      6'd16: begin lane_o5[5] = u_p5_g16_o5; lane_o6[5] = u_p5_g16_o6; end
      6'd17: begin lane_o5[5] = u_p5_g17_o5; lane_o6[5] = u_p5_g17_o6; end
      6'd18: begin lane_o5[5] = u_p5_g18_o5; lane_o6[5] = u_p5_g18_o6; end
      6'd19: begin lane_o5[5] = u_p5_g19_o5; lane_o6[5] = u_p5_g19_o6; end
      6'd20: begin lane_o5[5] = u_p5_g20_o5; lane_o6[5] = u_p5_g20_o6; end
      6'd21: begin lane_o5[5] = u_p5_g21_o5; lane_o6[5] = u_p5_g21_o6; end
      6'd22: begin lane_o5[5] = u_p5_g22_o5; lane_o6[5] = u_p5_g22_o6; end
      6'd23: begin lane_o5[5] = u_p5_g23_o5; lane_o6[5] = u_p5_g23_o6; end
      6'd24: begin lane_o5[5] = u_p5_g24_o5; lane_o6[5] = u_p5_g24_o6; end
      6'd25: begin lane_o5[5] = u_p5_g25_o5; lane_o6[5] = u_p5_g25_o6; end
      6'd26: begin lane_o5[5] = u_p5_g26_o5; lane_o6[5] = u_p5_g26_o6; end
      6'd27: begin lane_o5[5] = u_p5_g27_o5; lane_o6[5] = u_p5_g27_o6; end
      6'd28: begin lane_o5[5] = u_p5_g28_o5; lane_o6[5] = u_p5_g28_o6; end
      6'd29: begin lane_o5[5] = u_p5_g29_o5; lane_o6[5] = u_p5_g29_o6; end
      6'd30: begin lane_o5[5] = u_p5_g30_o5; lane_o6[5] = u_p5_g30_o6; end
      6'd31: begin lane_o5[5] = u_p5_g31_o5; lane_o6[5] = u_p5_g31_o6; end
      6'd32: begin lane_o5[5] = u_p5_g32_o5; lane_o6[5] = u_p5_g32_o6; end
      6'd33: begin lane_o5[5] = u_p5_g33_o5; lane_o6[5] = u_p5_g33_o6; end
      6'd34: begin lane_o5[5] = u_p5_g34_o5; lane_o6[5] = u_p5_g34_o6; end
      6'd35: begin lane_o5[5] = u_p5_g35_o5; lane_o6[5] = u_p5_g35_o6; end
      6'd36: begin lane_o5[5] = u_p5_g36_o5; lane_o6[5] = u_p5_g36_o6; end
      6'd37: begin lane_o5[5] = u_p5_g37_o5; lane_o6[5] = u_p5_g37_o6; end
      6'd38: begin lane_o5[5] = u_p5_g38_o5; lane_o6[5] = u_p5_g38_o6; end
      6'd39: begin lane_o5[5] = u_p5_g39_o5; lane_o6[5] = u_p5_g39_o6; end
      6'd40: begin lane_o5[5] = u_p5_g40_o5; lane_o6[5] = u_p5_g40_o6; end
      6'd41: begin lane_o5[5] = u_p5_g41_o5; lane_o6[5] = u_p5_g41_o6; end
      6'd42: begin lane_o5[5] = u_p5_g42_o5; lane_o6[5] = u_p5_g42_o6; end
      6'd43: begin lane_o5[5] = u_p5_g43_o5; lane_o6[5] = u_p5_g43_o6; end
      6'd44: begin lane_o5[5] = u_p5_g44_o5; lane_o6[5] = u_p5_g44_o6; end
      6'd45: begin lane_o5[5] = u_p5_g45_o5; lane_o6[5] = u_p5_g45_o6; end
      6'd46: begin lane_o5[5] = u_p5_g46_o5; lane_o6[5] = u_p5_g46_o6; end
      6'd47: begin lane_o5[5] = u_p5_g47_o5; lane_o6[5] = u_p5_g47_o6; end
      6'd48: begin lane_o5[5] = u_p5_g48_o5; lane_o6[5] = u_p5_g48_o6; end
      6'd49: begin lane_o5[5] = u_p5_g49_o5; lane_o6[5] = u_p5_g49_o6; end
      6'd50: begin lane_o5[5] = u_p5_g50_o5; lane_o6[5] = u_p5_g50_o6; end
      6'd51: begin lane_o5[5] = u_p5_g51_o5; lane_o6[5] = u_p5_g51_o6; end
      6'd52: begin lane_o5[5] = u_p5_g52_o5; lane_o6[5] = u_p5_g52_o6; end
      6'd53: begin lane_o5[5] = u_p5_g53_o5; lane_o6[5] = u_p5_g53_o6; end
      6'd54: begin lane_o5[5] = u_p5_g54_o5; lane_o6[5] = u_p5_g54_o6; end
      6'd55: begin lane_o5[5] = u_p5_g55_o5; lane_o6[5] = u_p5_g55_o6; end
      6'd56: begin lane_o5[5] = u_p5_g56_o5; lane_o6[5] = u_p5_g56_o6; end
      6'd57: begin lane_o5[5] = u_p5_g57_o5; lane_o6[5] = u_p5_g57_o6; end
      6'd58: begin lane_o5[5] = u_p5_g58_o5; lane_o6[5] = u_p5_g58_o6; end
      6'd59: begin lane_o5[5] = u_p5_g59_o5; lane_o6[5] = u_p5_g59_o6; end
      6'd60: begin lane_o5[5] = u_p5_g60_o5; lane_o6[5] = u_p5_g60_o6; end
      6'd61: begin lane_o5[5] = u_p5_g61_o5; lane_o6[5] = u_p5_g61_o6; end
      6'd62: begin lane_o5[5] = u_p5_g62_o5; lane_o6[5] = u_p5_g62_o6; end
      6'd63: begin lane_o5[5] = u_p5_g63_o5; lane_o6[5] = u_p5_g63_o6; end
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
  wire u_p6_g8_o5, u_p6_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g8_o5), .O6(u_p6_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g8_o5), .o6(u_p6_g8_o6));
`endif
  wire u_p6_g9_o5, u_p6_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g9_o5), .O6(u_p6_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g9_o5), .o6(u_p6_g9_o6));
`endif
  wire u_p6_g10_o5, u_p6_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g10_o5), .O6(u_p6_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g10_o5), .o6(u_p6_g10_o6));
`endif
  wire u_p6_g11_o5, u_p6_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g11_o5), .O6(u_p6_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g11_o5), .o6(u_p6_g11_o6));
`endif
  wire u_p6_g12_o5, u_p6_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g12_o5), .O6(u_p6_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g12_o5), .o6(u_p6_g12_o6));
`endif
  wire u_p6_g13_o5, u_p6_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g13_o5), .O6(u_p6_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g13_o5), .o6(u_p6_g13_o6));
`endif
  wire u_p6_g14_o5, u_p6_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g14_o5), .O6(u_p6_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g14_o5), .o6(u_p6_g14_o6));
`endif
  wire u_p6_g15_o5, u_p6_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g15_o5), .O6(u_p6_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g15_o5), .o6(u_p6_g15_o6));
`endif
  wire u_p6_g16_o5, u_p6_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g16_o5), .O6(u_p6_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g16_o5), .o6(u_p6_g16_o6));
`endif
  wire u_p6_g17_o5, u_p6_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g17_o5), .O6(u_p6_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g17_o5), .o6(u_p6_g17_o6));
`endif
  wire u_p6_g18_o5, u_p6_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g18_o5), .O6(u_p6_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g18_o5), .o6(u_p6_g18_o6));
`endif
  wire u_p6_g19_o5, u_p6_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g19_o5), .O6(u_p6_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g19_o5), .o6(u_p6_g19_o6));
`endif
  wire u_p6_g20_o5, u_p6_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g20_o5), .O6(u_p6_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g20_o5), .o6(u_p6_g20_o6));
`endif
  wire u_p6_g21_o5, u_p6_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g21_o5), .O6(u_p6_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g21_o5), .o6(u_p6_g21_o6));
`endif
  wire u_p6_g22_o5, u_p6_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g22_o5), .O6(u_p6_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g22_o5), .o6(u_p6_g22_o6));
`endif
  wire u_p6_g23_o5, u_p6_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g23_o5), .O6(u_p6_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g23_o5), .o6(u_p6_g23_o6));
`endif
  wire u_p6_g24_o5, u_p6_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g24_o5), .O6(u_p6_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g24_o5), .o6(u_p6_g24_o6));
`endif
  wire u_p6_g25_o5, u_p6_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g25_o5), .O6(u_p6_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g25_o5), .o6(u_p6_g25_o6));
`endif
  wire u_p6_g26_o5, u_p6_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g26_o5), .O6(u_p6_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g26_o5), .o6(u_p6_g26_o6));
`endif
  wire u_p6_g27_o5, u_p6_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g27_o5), .O6(u_p6_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g27_o5), .o6(u_p6_g27_o6));
`endif
  wire u_p6_g28_o5, u_p6_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g28_o5), .O6(u_p6_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g28_o5), .o6(u_p6_g28_o6));
`endif
  wire u_p6_g29_o5, u_p6_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g29_o5), .O6(u_p6_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g29_o5), .o6(u_p6_g29_o6));
`endif
  wire u_p6_g30_o5, u_p6_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g30_o5), .O6(u_p6_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g30_o5), .o6(u_p6_g30_o6));
`endif
  wire u_p6_g31_o5, u_p6_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g31_o5), .O6(u_p6_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g31_o5), .o6(u_p6_g31_o6));
`endif
  wire u_p6_g32_o5, u_p6_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g32_o5), .O6(u_p6_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g32_o5), .o6(u_p6_g32_o6));
`endif
  wire u_p6_g33_o5, u_p6_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g33_o5), .O6(u_p6_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g33_o5), .o6(u_p6_g33_o6));
`endif
  wire u_p6_g34_o5, u_p6_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g34_o5), .O6(u_p6_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g34_o5), .o6(u_p6_g34_o6));
`endif
  wire u_p6_g35_o5, u_p6_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g35_o5), .O6(u_p6_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g35_o5), .o6(u_p6_g35_o6));
`endif
  wire u_p6_g36_o5, u_p6_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g36_o5), .O6(u_p6_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g36_o5), .o6(u_p6_g36_o6));
`endif
  wire u_p6_g37_o5, u_p6_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g37_o5), .O6(u_p6_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g37_o5), .o6(u_p6_g37_o6));
`endif
  wire u_p6_g38_o5, u_p6_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g38_o5), .O6(u_p6_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g38_o5), .o6(u_p6_g38_o6));
`endif
  wire u_p6_g39_o5, u_p6_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g39_o5), .O6(u_p6_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g39_o5), .o6(u_p6_g39_o6));
`endif
  wire u_p6_g40_o5, u_p6_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g40_o5), .O6(u_p6_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g40_o5), .o6(u_p6_g40_o6));
`endif
  wire u_p6_g41_o5, u_p6_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g41_o5), .O6(u_p6_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g41_o5), .o6(u_p6_g41_o6));
`endif
  wire u_p6_g42_o5, u_p6_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g42_o5), .O6(u_p6_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g42_o5), .o6(u_p6_g42_o6));
`endif
  wire u_p6_g43_o5, u_p6_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g43_o5), .O6(u_p6_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g43_o5), .o6(u_p6_g43_o6));
`endif
  wire u_p6_g44_o5, u_p6_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g44_o5), .O6(u_p6_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g44_o5), .o6(u_p6_g44_o6));
`endif
  wire u_p6_g45_o5, u_p6_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g45_o5), .O6(u_p6_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g45_o5), .o6(u_p6_g45_o6));
`endif
  wire u_p6_g46_o5, u_p6_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g46_o5), .O6(u_p6_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g46_o5), .o6(u_p6_g46_o6));
`endif
  wire u_p6_g47_o5, u_p6_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g47_o5), .O6(u_p6_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g47_o5), .o6(u_p6_g47_o6));
`endif
  wire u_p6_g48_o5, u_p6_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g48_o5), .O6(u_p6_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g48_o5), .o6(u_p6_g48_o6));
`endif
  wire u_p6_g49_o5, u_p6_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g49_o5), .O6(u_p6_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g49_o5), .o6(u_p6_g49_o6));
`endif
  wire u_p6_g50_o5, u_p6_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g50_o5), .O6(u_p6_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g50_o5), .o6(u_p6_g50_o6));
`endif
  wire u_p6_g51_o5, u_p6_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g51_o5), .O6(u_p6_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g51_o5), .o6(u_p6_g51_o6));
`endif
  wire u_p6_g52_o5, u_p6_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g52_o5), .O6(u_p6_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g52_o5), .o6(u_p6_g52_o6));
`endif
  wire u_p6_g53_o5, u_p6_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g53_o5), .O6(u_p6_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g53_o5), .o6(u_p6_g53_o6));
`endif
  wire u_p6_g54_o5, u_p6_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g54_o5), .O6(u_p6_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g54_o5), .o6(u_p6_g54_o6));
`endif
  wire u_p6_g55_o5, u_p6_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g55_o5), .O6(u_p6_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g55_o5), .o6(u_p6_g55_o6));
`endif
  wire u_p6_g56_o5, u_p6_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g56_o5), .O6(u_p6_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g56_o5), .o6(u_p6_g56_o6));
`endif
  wire u_p6_g57_o5, u_p6_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g57_o5), .O6(u_p6_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g57_o5), .o6(u_p6_g57_o6));
`endif
  wire u_p6_g58_o5, u_p6_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g58_o5), .O6(u_p6_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g58_o5), .o6(u_p6_g58_o6));
`endif
  wire u_p6_g59_o5, u_p6_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g59_o5), .O6(u_p6_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g59_o5), .o6(u_p6_g59_o6));
`endif
  wire u_p6_g60_o5, u_p6_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g60_o5), .O6(u_p6_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g60_o5), .o6(u_p6_g60_o6));
`endif
  wire u_p6_g61_o5, u_p6_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g61_o5), .O6(u_p6_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g61_o5), .o6(u_p6_g61_o6));
`endif
  wire u_p6_g62_o5, u_p6_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g62_o5), .O6(u_p6_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g62_o5), .o6(u_p6_g62_o6));
`endif
  wire u_p6_g63_o5, u_p6_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p6_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g63_o5), .O6(u_p6_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p6_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g63_o5), .o6(u_p6_g63_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      6'd0: begin lane_o5[6] = u_p6_g0_o5; lane_o6[6] = u_p6_g0_o6; end
      6'd1: begin lane_o5[6] = u_p6_g1_o5; lane_o6[6] = u_p6_g1_o6; end
      6'd2: begin lane_o5[6] = u_p6_g2_o5; lane_o6[6] = u_p6_g2_o6; end
      6'd3: begin lane_o5[6] = u_p6_g3_o5; lane_o6[6] = u_p6_g3_o6; end
      6'd4: begin lane_o5[6] = u_p6_g4_o5; lane_o6[6] = u_p6_g4_o6; end
      6'd5: begin lane_o5[6] = u_p6_g5_o5; lane_o6[6] = u_p6_g5_o6; end
      6'd6: begin lane_o5[6] = u_p6_g6_o5; lane_o6[6] = u_p6_g6_o6; end
      6'd7: begin lane_o5[6] = u_p6_g7_o5; lane_o6[6] = u_p6_g7_o6; end
      6'd8: begin lane_o5[6] = u_p6_g8_o5; lane_o6[6] = u_p6_g8_o6; end
      6'd9: begin lane_o5[6] = u_p6_g9_o5; lane_o6[6] = u_p6_g9_o6; end
      6'd10: begin lane_o5[6] = u_p6_g10_o5; lane_o6[6] = u_p6_g10_o6; end
      6'd11: begin lane_o5[6] = u_p6_g11_o5; lane_o6[6] = u_p6_g11_o6; end
      6'd12: begin lane_o5[6] = u_p6_g12_o5; lane_o6[6] = u_p6_g12_o6; end
      6'd13: begin lane_o5[6] = u_p6_g13_o5; lane_o6[6] = u_p6_g13_o6; end
      6'd14: begin lane_o5[6] = u_p6_g14_o5; lane_o6[6] = u_p6_g14_o6; end
      6'd15: begin lane_o5[6] = u_p6_g15_o5; lane_o6[6] = u_p6_g15_o6; end
      6'd16: begin lane_o5[6] = u_p6_g16_o5; lane_o6[6] = u_p6_g16_o6; end
      6'd17: begin lane_o5[6] = u_p6_g17_o5; lane_o6[6] = u_p6_g17_o6; end
      6'd18: begin lane_o5[6] = u_p6_g18_o5; lane_o6[6] = u_p6_g18_o6; end
      6'd19: begin lane_o5[6] = u_p6_g19_o5; lane_o6[6] = u_p6_g19_o6; end
      6'd20: begin lane_o5[6] = u_p6_g20_o5; lane_o6[6] = u_p6_g20_o6; end
      6'd21: begin lane_o5[6] = u_p6_g21_o5; lane_o6[6] = u_p6_g21_o6; end
      6'd22: begin lane_o5[6] = u_p6_g22_o5; lane_o6[6] = u_p6_g22_o6; end
      6'd23: begin lane_o5[6] = u_p6_g23_o5; lane_o6[6] = u_p6_g23_o6; end
      6'd24: begin lane_o5[6] = u_p6_g24_o5; lane_o6[6] = u_p6_g24_o6; end
      6'd25: begin lane_o5[6] = u_p6_g25_o5; lane_o6[6] = u_p6_g25_o6; end
      6'd26: begin lane_o5[6] = u_p6_g26_o5; lane_o6[6] = u_p6_g26_o6; end
      6'd27: begin lane_o5[6] = u_p6_g27_o5; lane_o6[6] = u_p6_g27_o6; end
      6'd28: begin lane_o5[6] = u_p6_g28_o5; lane_o6[6] = u_p6_g28_o6; end
      6'd29: begin lane_o5[6] = u_p6_g29_o5; lane_o6[6] = u_p6_g29_o6; end
      6'd30: begin lane_o5[6] = u_p6_g30_o5; lane_o6[6] = u_p6_g30_o6; end
      6'd31: begin lane_o5[6] = u_p6_g31_o5; lane_o6[6] = u_p6_g31_o6; end
      6'd32: begin lane_o5[6] = u_p6_g32_o5; lane_o6[6] = u_p6_g32_o6; end
      6'd33: begin lane_o5[6] = u_p6_g33_o5; lane_o6[6] = u_p6_g33_o6; end
      6'd34: begin lane_o5[6] = u_p6_g34_o5; lane_o6[6] = u_p6_g34_o6; end
      6'd35: begin lane_o5[6] = u_p6_g35_o5; lane_o6[6] = u_p6_g35_o6; end
      6'd36: begin lane_o5[6] = u_p6_g36_o5; lane_o6[6] = u_p6_g36_o6; end
      6'd37: begin lane_o5[6] = u_p6_g37_o5; lane_o6[6] = u_p6_g37_o6; end
      6'd38: begin lane_o5[6] = u_p6_g38_o5; lane_o6[6] = u_p6_g38_o6; end
      6'd39: begin lane_o5[6] = u_p6_g39_o5; lane_o6[6] = u_p6_g39_o6; end
      6'd40: begin lane_o5[6] = u_p6_g40_o5; lane_o6[6] = u_p6_g40_o6; end
      6'd41: begin lane_o5[6] = u_p6_g41_o5; lane_o6[6] = u_p6_g41_o6; end
      6'd42: begin lane_o5[6] = u_p6_g42_o5; lane_o6[6] = u_p6_g42_o6; end
      6'd43: begin lane_o5[6] = u_p6_g43_o5; lane_o6[6] = u_p6_g43_o6; end
      6'd44: begin lane_o5[6] = u_p6_g44_o5; lane_o6[6] = u_p6_g44_o6; end
      6'd45: begin lane_o5[6] = u_p6_g45_o5; lane_o6[6] = u_p6_g45_o6; end
      6'd46: begin lane_o5[6] = u_p6_g46_o5; lane_o6[6] = u_p6_g46_o6; end
      6'd47: begin lane_o5[6] = u_p6_g47_o5; lane_o6[6] = u_p6_g47_o6; end
      6'd48: begin lane_o5[6] = u_p6_g48_o5; lane_o6[6] = u_p6_g48_o6; end
      6'd49: begin lane_o5[6] = u_p6_g49_o5; lane_o6[6] = u_p6_g49_o6; end
      6'd50: begin lane_o5[6] = u_p6_g50_o5; lane_o6[6] = u_p6_g50_o6; end
      6'd51: begin lane_o5[6] = u_p6_g51_o5; lane_o6[6] = u_p6_g51_o6; end
      6'd52: begin lane_o5[6] = u_p6_g52_o5; lane_o6[6] = u_p6_g52_o6; end
      6'd53: begin lane_o5[6] = u_p6_g53_o5; lane_o6[6] = u_p6_g53_o6; end
      6'd54: begin lane_o5[6] = u_p6_g54_o5; lane_o6[6] = u_p6_g54_o6; end
      6'd55: begin lane_o5[6] = u_p6_g55_o5; lane_o6[6] = u_p6_g55_o6; end
      6'd56: begin lane_o5[6] = u_p6_g56_o5; lane_o6[6] = u_p6_g56_o6; end
      6'd57: begin lane_o5[6] = u_p6_g57_o5; lane_o6[6] = u_p6_g57_o6; end
      6'd58: begin lane_o5[6] = u_p6_g58_o5; lane_o6[6] = u_p6_g58_o6; end
      6'd59: begin lane_o5[6] = u_p6_g59_o5; lane_o6[6] = u_p6_g59_o6; end
      6'd60: begin lane_o5[6] = u_p6_g60_o5; lane_o6[6] = u_p6_g60_o6; end
      6'd61: begin lane_o5[6] = u_p6_g61_o5; lane_o6[6] = u_p6_g61_o6; end
      6'd62: begin lane_o5[6] = u_p6_g62_o5; lane_o6[6] = u_p6_g62_o6; end
      6'd63: begin lane_o5[6] = u_p6_g63_o5; lane_o6[6] = u_p6_g63_o6; end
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
  wire u_p7_g8_o5, u_p7_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g8_o5), .O6(u_p7_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g8_o5), .o6(u_p7_g8_o6));
`endif
  wire u_p7_g9_o5, u_p7_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g9_o5), .O6(u_p7_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g9_o5), .o6(u_p7_g9_o6));
`endif
  wire u_p7_g10_o5, u_p7_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g10_o5), .O6(u_p7_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g10_o5), .o6(u_p7_g10_o6));
`endif
  wire u_p7_g11_o5, u_p7_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g11_o5), .O6(u_p7_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g11_o5), .o6(u_p7_g11_o6));
`endif
  wire u_p7_g12_o5, u_p7_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g12_o5), .O6(u_p7_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g12_o5), .o6(u_p7_g12_o6));
`endif
  wire u_p7_g13_o5, u_p7_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g13_o5), .O6(u_p7_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g13_o5), .o6(u_p7_g13_o6));
`endif
  wire u_p7_g14_o5, u_p7_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g14_o5), .O6(u_p7_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g14_o5), .o6(u_p7_g14_o6));
`endif
  wire u_p7_g15_o5, u_p7_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g15_o5), .O6(u_p7_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g15_o5), .o6(u_p7_g15_o6));
`endif
  wire u_p7_g16_o5, u_p7_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g16_o5), .O6(u_p7_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g16_o5), .o6(u_p7_g16_o6));
`endif
  wire u_p7_g17_o5, u_p7_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g17_o5), .O6(u_p7_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g17_o5), .o6(u_p7_g17_o6));
`endif
  wire u_p7_g18_o5, u_p7_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g18_o5), .O6(u_p7_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g18_o5), .o6(u_p7_g18_o6));
`endif
  wire u_p7_g19_o5, u_p7_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g19_o5), .O6(u_p7_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g19_o5), .o6(u_p7_g19_o6));
`endif
  wire u_p7_g20_o5, u_p7_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g20_o5), .O6(u_p7_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g20_o5), .o6(u_p7_g20_o6));
`endif
  wire u_p7_g21_o5, u_p7_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g21_o5), .O6(u_p7_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g21_o5), .o6(u_p7_g21_o6));
`endif
  wire u_p7_g22_o5, u_p7_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g22_o5), .O6(u_p7_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g22_o5), .o6(u_p7_g22_o6));
`endif
  wire u_p7_g23_o5, u_p7_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g23_o5), .O6(u_p7_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g23_o5), .o6(u_p7_g23_o6));
`endif
  wire u_p7_g24_o5, u_p7_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g24_o5), .O6(u_p7_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g24_o5), .o6(u_p7_g24_o6));
`endif
  wire u_p7_g25_o5, u_p7_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g25_o5), .O6(u_p7_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g25_o5), .o6(u_p7_g25_o6));
`endif
  wire u_p7_g26_o5, u_p7_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g26_o5), .O6(u_p7_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g26_o5), .o6(u_p7_g26_o6));
`endif
  wire u_p7_g27_o5, u_p7_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g27_o5), .O6(u_p7_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g27_o5), .o6(u_p7_g27_o6));
`endif
  wire u_p7_g28_o5, u_p7_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g28_o5), .O6(u_p7_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g28_o5), .o6(u_p7_g28_o6));
`endif
  wire u_p7_g29_o5, u_p7_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g29_o5), .O6(u_p7_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g29_o5), .o6(u_p7_g29_o6));
`endif
  wire u_p7_g30_o5, u_p7_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g30_o5), .O6(u_p7_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g30_o5), .o6(u_p7_g30_o6));
`endif
  wire u_p7_g31_o5, u_p7_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g31_o5), .O6(u_p7_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g31_o5), .o6(u_p7_g31_o6));
`endif
  wire u_p7_g32_o5, u_p7_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g32_o5), .O6(u_p7_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g32_o5), .o6(u_p7_g32_o6));
`endif
  wire u_p7_g33_o5, u_p7_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g33_o5), .O6(u_p7_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g33_o5), .o6(u_p7_g33_o6));
`endif
  wire u_p7_g34_o5, u_p7_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g34_o5), .O6(u_p7_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g34_o5), .o6(u_p7_g34_o6));
`endif
  wire u_p7_g35_o5, u_p7_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g35_o5), .O6(u_p7_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g35_o5), .o6(u_p7_g35_o6));
`endif
  wire u_p7_g36_o5, u_p7_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g36_o5), .O6(u_p7_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g36_o5), .o6(u_p7_g36_o6));
`endif
  wire u_p7_g37_o5, u_p7_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g37_o5), .O6(u_p7_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g37_o5), .o6(u_p7_g37_o6));
`endif
  wire u_p7_g38_o5, u_p7_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g38_o5), .O6(u_p7_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g38_o5), .o6(u_p7_g38_o6));
`endif
  wire u_p7_g39_o5, u_p7_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g39_o5), .O6(u_p7_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g39_o5), .o6(u_p7_g39_o6));
`endif
  wire u_p7_g40_o5, u_p7_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g40_o5), .O6(u_p7_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g40_o5), .o6(u_p7_g40_o6));
`endif
  wire u_p7_g41_o5, u_p7_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g41_o5), .O6(u_p7_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g41_o5), .o6(u_p7_g41_o6));
`endif
  wire u_p7_g42_o5, u_p7_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g42_o5), .O6(u_p7_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g42_o5), .o6(u_p7_g42_o6));
`endif
  wire u_p7_g43_o5, u_p7_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g43_o5), .O6(u_p7_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g43_o5), .o6(u_p7_g43_o6));
`endif
  wire u_p7_g44_o5, u_p7_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g44_o5), .O6(u_p7_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g44_o5), .o6(u_p7_g44_o6));
`endif
  wire u_p7_g45_o5, u_p7_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g45_o5), .O6(u_p7_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g45_o5), .o6(u_p7_g45_o6));
`endif
  wire u_p7_g46_o5, u_p7_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g46_o5), .O6(u_p7_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g46_o5), .o6(u_p7_g46_o6));
`endif
  wire u_p7_g47_o5, u_p7_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g47_o5), .O6(u_p7_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g47_o5), .o6(u_p7_g47_o6));
`endif
  wire u_p7_g48_o5, u_p7_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g48_o5), .O6(u_p7_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g48_o5), .o6(u_p7_g48_o6));
`endif
  wire u_p7_g49_o5, u_p7_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g49_o5), .O6(u_p7_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g49_o5), .o6(u_p7_g49_o6));
`endif
  wire u_p7_g50_o5, u_p7_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g50_o5), .O6(u_p7_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g50_o5), .o6(u_p7_g50_o6));
`endif
  wire u_p7_g51_o5, u_p7_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g51_o5), .O6(u_p7_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g51_o5), .o6(u_p7_g51_o6));
`endif
  wire u_p7_g52_o5, u_p7_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g52_o5), .O6(u_p7_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g52_o5), .o6(u_p7_g52_o6));
`endif
  wire u_p7_g53_o5, u_p7_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g53_o5), .O6(u_p7_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g53_o5), .o6(u_p7_g53_o6));
`endif
  wire u_p7_g54_o5, u_p7_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g54_o5), .O6(u_p7_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g54_o5), .o6(u_p7_g54_o6));
`endif
  wire u_p7_g55_o5, u_p7_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g55_o5), .O6(u_p7_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g55_o5), .o6(u_p7_g55_o6));
`endif
  wire u_p7_g56_o5, u_p7_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g56_o5), .O6(u_p7_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g56_o5), .o6(u_p7_g56_o6));
`endif
  wire u_p7_g57_o5, u_p7_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g57_o5), .O6(u_p7_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g57_o5), .o6(u_p7_g57_o6));
`endif
  wire u_p7_g58_o5, u_p7_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g58_o5), .O6(u_p7_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g58_o5), .o6(u_p7_g58_o6));
`endif
  wire u_p7_g59_o5, u_p7_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g59_o5), .O6(u_p7_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g59_o5), .o6(u_p7_g59_o6));
`endif
  wire u_p7_g60_o5, u_p7_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g60_o5), .O6(u_p7_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g60_o5), .o6(u_p7_g60_o6));
`endif
  wire u_p7_g61_o5, u_p7_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g61_o5), .O6(u_p7_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g61_o5), .o6(u_p7_g61_o6));
`endif
  wire u_p7_g62_o5, u_p7_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g62_o5), .O6(u_p7_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g62_o5), .o6(u_p7_g62_o6));
`endif
  wire u_p7_g63_o5, u_p7_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0000000000000000)) u_p7_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g63_o5), .O6(u_p7_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h0000000000000000)) u_p7_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g63_o5), .o6(u_p7_g63_o6));
`endif
  always_comb begin
    unique case (grp_sel)
      6'd0: begin lane_o5[7] = u_p7_g0_o5; lane_o6[7] = u_p7_g0_o6; end
      6'd1: begin lane_o5[7] = u_p7_g1_o5; lane_o6[7] = u_p7_g1_o6; end
      6'd2: begin lane_o5[7] = u_p7_g2_o5; lane_o6[7] = u_p7_g2_o6; end
      6'd3: begin lane_o5[7] = u_p7_g3_o5; lane_o6[7] = u_p7_g3_o6; end
      6'd4: begin lane_o5[7] = u_p7_g4_o5; lane_o6[7] = u_p7_g4_o6; end
      6'd5: begin lane_o5[7] = u_p7_g5_o5; lane_o6[7] = u_p7_g5_o6; end
      6'd6: begin lane_o5[7] = u_p7_g6_o5; lane_o6[7] = u_p7_g6_o6; end
      6'd7: begin lane_o5[7] = u_p7_g7_o5; lane_o6[7] = u_p7_g7_o6; end
      6'd8: begin lane_o5[7] = u_p7_g8_o5; lane_o6[7] = u_p7_g8_o6; end
      6'd9: begin lane_o5[7] = u_p7_g9_o5; lane_o6[7] = u_p7_g9_o6; end
      6'd10: begin lane_o5[7] = u_p7_g10_o5; lane_o6[7] = u_p7_g10_o6; end
      6'd11: begin lane_o5[7] = u_p7_g11_o5; lane_o6[7] = u_p7_g11_o6; end
      6'd12: begin lane_o5[7] = u_p7_g12_o5; lane_o6[7] = u_p7_g12_o6; end
      6'd13: begin lane_o5[7] = u_p7_g13_o5; lane_o6[7] = u_p7_g13_o6; end
      6'd14: begin lane_o5[7] = u_p7_g14_o5; lane_o6[7] = u_p7_g14_o6; end
      6'd15: begin lane_o5[7] = u_p7_g15_o5; lane_o6[7] = u_p7_g15_o6; end
      6'd16: begin lane_o5[7] = u_p7_g16_o5; lane_o6[7] = u_p7_g16_o6; end
      6'd17: begin lane_o5[7] = u_p7_g17_o5; lane_o6[7] = u_p7_g17_o6; end
      6'd18: begin lane_o5[7] = u_p7_g18_o5; lane_o6[7] = u_p7_g18_o6; end
      6'd19: begin lane_o5[7] = u_p7_g19_o5; lane_o6[7] = u_p7_g19_o6; end
      6'd20: begin lane_o5[7] = u_p7_g20_o5; lane_o6[7] = u_p7_g20_o6; end
      6'd21: begin lane_o5[7] = u_p7_g21_o5; lane_o6[7] = u_p7_g21_o6; end
      6'd22: begin lane_o5[7] = u_p7_g22_o5; lane_o6[7] = u_p7_g22_o6; end
      6'd23: begin lane_o5[7] = u_p7_g23_o5; lane_o6[7] = u_p7_g23_o6; end
      6'd24: begin lane_o5[7] = u_p7_g24_o5; lane_o6[7] = u_p7_g24_o6; end
      6'd25: begin lane_o5[7] = u_p7_g25_o5; lane_o6[7] = u_p7_g25_o6; end
      6'd26: begin lane_o5[7] = u_p7_g26_o5; lane_o6[7] = u_p7_g26_o6; end
      6'd27: begin lane_o5[7] = u_p7_g27_o5; lane_o6[7] = u_p7_g27_o6; end
      6'd28: begin lane_o5[7] = u_p7_g28_o5; lane_o6[7] = u_p7_g28_o6; end
      6'd29: begin lane_o5[7] = u_p7_g29_o5; lane_o6[7] = u_p7_g29_o6; end
      6'd30: begin lane_o5[7] = u_p7_g30_o5; lane_o6[7] = u_p7_g30_o6; end
      6'd31: begin lane_o5[7] = u_p7_g31_o5; lane_o6[7] = u_p7_g31_o6; end
      6'd32: begin lane_o5[7] = u_p7_g32_o5; lane_o6[7] = u_p7_g32_o6; end
      6'd33: begin lane_o5[7] = u_p7_g33_o5; lane_o6[7] = u_p7_g33_o6; end
      6'd34: begin lane_o5[7] = u_p7_g34_o5; lane_o6[7] = u_p7_g34_o6; end
      6'd35: begin lane_o5[7] = u_p7_g35_o5; lane_o6[7] = u_p7_g35_o6; end
      6'd36: begin lane_o5[7] = u_p7_g36_o5; lane_o6[7] = u_p7_g36_o6; end
      6'd37: begin lane_o5[7] = u_p7_g37_o5; lane_o6[7] = u_p7_g37_o6; end
      6'd38: begin lane_o5[7] = u_p7_g38_o5; lane_o6[7] = u_p7_g38_o6; end
      6'd39: begin lane_o5[7] = u_p7_g39_o5; lane_o6[7] = u_p7_g39_o6; end
      6'd40: begin lane_o5[7] = u_p7_g40_o5; lane_o6[7] = u_p7_g40_o6; end
      6'd41: begin lane_o5[7] = u_p7_g41_o5; lane_o6[7] = u_p7_g41_o6; end
      6'd42: begin lane_o5[7] = u_p7_g42_o5; lane_o6[7] = u_p7_g42_o6; end
      6'd43: begin lane_o5[7] = u_p7_g43_o5; lane_o6[7] = u_p7_g43_o6; end
      6'd44: begin lane_o5[7] = u_p7_g44_o5; lane_o6[7] = u_p7_g44_o6; end
      6'd45: begin lane_o5[7] = u_p7_g45_o5; lane_o6[7] = u_p7_g45_o6; end
      6'd46: begin lane_o5[7] = u_p7_g46_o5; lane_o6[7] = u_p7_g46_o6; end
      6'd47: begin lane_o5[7] = u_p7_g47_o5; lane_o6[7] = u_p7_g47_o6; end
      6'd48: begin lane_o5[7] = u_p7_g48_o5; lane_o6[7] = u_p7_g48_o6; end
      6'd49: begin lane_o5[7] = u_p7_g49_o5; lane_o6[7] = u_p7_g49_o6; end
      6'd50: begin lane_o5[7] = u_p7_g50_o5; lane_o6[7] = u_p7_g50_o6; end
      6'd51: begin lane_o5[7] = u_p7_g51_o5; lane_o6[7] = u_p7_g51_o6; end
      6'd52: begin lane_o5[7] = u_p7_g52_o5; lane_o6[7] = u_p7_g52_o6; end
      6'd53: begin lane_o5[7] = u_p7_g53_o5; lane_o6[7] = u_p7_g53_o6; end
      6'd54: begin lane_o5[7] = u_p7_g54_o5; lane_o6[7] = u_p7_g54_o6; end
      6'd55: begin lane_o5[7] = u_p7_g55_o5; lane_o6[7] = u_p7_g55_o6; end
      6'd56: begin lane_o5[7] = u_p7_g56_o5; lane_o6[7] = u_p7_g56_o6; end
      6'd57: begin lane_o5[7] = u_p7_g57_o5; lane_o6[7] = u_p7_g57_o6; end
      6'd58: begin lane_o5[7] = u_p7_g58_o5; lane_o6[7] = u_p7_g58_o6; end
      6'd59: begin lane_o5[7] = u_p7_g59_o5; lane_o6[7] = u_p7_g59_o6; end
      6'd60: begin lane_o5[7] = u_p7_g60_o5; lane_o6[7] = u_p7_g60_o6; end
      6'd61: begin lane_o5[7] = u_p7_g61_o5; lane_o6[7] = u_p7_g61_o6; end
      6'd62: begin lane_o5[7] = u_p7_g62_o5; lane_o6[7] = u_p7_g62_o6; end
      6'd63: begin lane_o5[7] = u_p7_g63_o5; lane_o6[7] = u_p7_g63_o6; end
      default: begin lane_o5[7] = 1'b0; lane_o6[7] = 1'b0; end
    endcase
  end
  integer k;
  always_ff @(posedge clk) begin
    for (k = 0; k < P; k = k + 1)
      trit_pack[2*k +: 2] <= {lane_o6[k], lane_o5[k]};
  end
endmodule
`default_nettype wire
