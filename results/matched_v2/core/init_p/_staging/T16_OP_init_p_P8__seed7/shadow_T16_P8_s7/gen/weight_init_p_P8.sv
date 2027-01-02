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
  (* keep *) LUT6_2 #(.INIT(64'h538da41820521b21)) u_p0_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g4_o5), .O6(u_p0_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h538da41820521b21)) u_p0_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g4_o5), .o6(u_p0_g4_o6));
`endif
  wire u_p0_g5_o5, u_p0_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02004ca9c1a58042)) u_p0_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g5_o5), .O6(u_p0_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h02004ca9c1a58042)) u_p0_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g5_o5), .o6(u_p0_g5_o6));
`endif
  wire u_p0_g6_o5, u_p0_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h003100307a4ab3ca)) u_p0_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g6_o5), .O6(u_p0_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h003100307a4ab3ca)) u_p0_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g6_o5), .o6(u_p0_g6_o6));
`endif
  wire u_p0_g7_o5, u_p0_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5408304102074200)) u_p0_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g7_o5), .O6(u_p0_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h5408304102074200)) u_p0_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g7_o5), .o6(u_p0_g7_o6));
`endif
  wire u_p0_g8_o5, u_p0_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hea640b2c158be4d3)) u_p0_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g8_o5), .O6(u_p0_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'hea640b2c158be4d3)) u_p0_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g8_o5), .o6(u_p0_g8_o6));
`endif
  wire u_p0_g9_o5, u_p0_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hed7ba07312845b8c)) u_p0_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g9_o5), .O6(u_p0_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'hed7ba07312845b8c)) u_p0_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g9_o5), .o6(u_p0_g9_o6));
`endif
  wire u_p0_g10_o5, u_p0_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8ac717f37528e80c)) u_p0_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g10_o5), .O6(u_p0_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h8ac717f37528e80c)) u_p0_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g10_o5), .o6(u_p0_g10_o6));
`endif
  wire u_p0_g11_o5, u_p0_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1ab6c312e14934e9)) u_p0_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g11_o5), .O6(u_p0_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h1ab6c312e14934e9)) u_p0_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g11_o5), .o6(u_p0_g11_o6));
`endif
  wire u_p0_g12_o5, u_p0_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01898252c0020005)) u_p0_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g12_o5), .O6(u_p0_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'h01898252c0020005)) u_p0_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g12_o5), .o6(u_p0_g12_o6));
`endif
  wire u_p0_g13_o5, u_p0_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02904400c46020e0)) u_p0_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g13_o5), .O6(u_p0_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h02904400c46020e0)) u_p0_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g13_o5), .o6(u_p0_g13_o6));
`endif
  wire u_p0_g14_o5, u_p0_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5a23c80c24001133)) u_p0_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g14_o5), .O6(u_p0_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h5a23c80c24001133)) u_p0_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g14_o5), .o6(u_p0_g14_o6));
`endif
  wire u_p0_g15_o5, u_p0_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h507915e00a04e816)) u_p0_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g15_o5), .O6(u_p0_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h507915e00a04e816)) u_p0_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g15_o5), .o6(u_p0_g15_o6));
`endif
  wire u_p0_g16_o5, u_p0_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h014b2f1d46b09020)) u_p0_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g16_o5), .O6(u_p0_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h014b2f1d46b09020)) u_p0_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g16_o5), .o6(u_p0_g16_o6));
`endif
  wire u_p0_g17_o5, u_p0_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf809b0c404804713)) u_p0_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g17_o5), .O6(u_p0_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'hf809b0c404804713)) u_p0_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g17_o5), .o6(u_p0_g17_o6));
`endif
  wire u_p0_g18_o5, u_p0_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc32092042cd72979)) u_p0_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g18_o5), .O6(u_p0_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'hc32092042cd72979)) u_p0_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g18_o5), .o6(u_p0_g18_o6));
`endif
  wire u_p0_g19_o5, u_p0_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc1f834f32006c808)) u_p0_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g19_o5), .O6(u_p0_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'hc1f834f32006c808)) u_p0_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g19_o5), .o6(u_p0_g19_o6));
`endif
  wire u_p0_g20_o5, u_p0_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h410b300528640a4a)) u_p0_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g20_o5), .O6(u_p0_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'h410b300528640a4a)) u_p0_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g20_o5), .o6(u_p0_g20_o6));
`endif
  wire u_p0_g21_o5, u_p0_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h55101801282364e4)) u_p0_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g21_o5), .O6(u_p0_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h55101801282364e4)) u_p0_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g21_o5), .o6(u_p0_g21_o6));
`endif
  wire u_p0_g22_o5, u_p0_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2d10e01e52cc16e1)) u_p0_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g22_o5), .O6(u_p0_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h2d10e01e52cc16e1)) u_p0_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g22_o5), .o6(u_p0_g22_o6));
`endif
  wire u_p0_g23_o5, u_p0_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h260340c359d88134)) u_p0_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g23_o5), .O6(u_p0_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h260340c359d88134)) u_p0_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g23_o5), .o6(u_p0_g23_o6));
`endif
  wire u_p0_g24_o5, u_p0_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10624400ec18a222)) u_p0_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g24_o5), .O6(u_p0_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'h10624400ec18a222)) u_p0_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g24_o5), .o6(u_p0_g24_o6));
`endif
  wire u_p0_g25_o5, u_p0_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h98a041ce6755ae31)) u_p0_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g25_o5), .O6(u_p0_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h98a041ce6755ae31)) u_p0_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g25_o5), .o6(u_p0_g25_o6));
`endif
  wire u_p0_g26_o5, u_p0_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2201648510ba8b72)) u_p0_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g26_o5), .O6(u_p0_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'h2201648510ba8b72)) u_p0_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g26_o5), .o6(u_p0_g26_o6));
`endif
  wire u_p0_g27_o5, u_p0_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2d80b45ed2754aa1)) u_p0_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g27_o5), .O6(u_p0_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h2d80b45ed2754aa1)) u_p0_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g27_o5), .o6(u_p0_g27_o6));
`endif
  wire u_p0_g28_o5, u_p0_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0010402519cf8812)) u_p0_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g28_o5), .O6(u_p0_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'h0010402519cf8812)) u_p0_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g28_o5), .o6(u_p0_g28_o6));
`endif
  wire u_p0_g29_o5, u_p0_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h82e00b0d0c187092)) u_p0_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g29_o5), .O6(u_p0_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'h82e00b0d0c187092)) u_p0_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g29_o5), .o6(u_p0_g29_o6));
`endif
  wire u_p0_g30_o5, u_p0_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3a984b000121008c)) u_p0_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g30_o5), .O6(u_p0_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h3a984b000121008c)) u_p0_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g30_o5), .o6(u_p0_g30_o6));
`endif
  wire u_p0_g31_o5, u_p0_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h600a460898003110)) u_p0_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g31_o5), .O6(u_p0_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h600a460898003110)) u_p0_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g31_o5), .o6(u_p0_g31_o6));
`endif
  wire u_p0_g32_o5, u_p0_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h14a312f0eb58c80f)) u_p0_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g32_o5), .O6(u_p0_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'h14a312f0eb58c80f)) u_p0_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g32_o5), .o6(u_p0_g32_o6));
`endif
  wire u_p0_g33_o5, u_p0_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1f98fdbfe0470040)) u_p0_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g33_o5), .O6(u_p0_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'h1f98fdbfe0470040)) u_p0_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g33_o5), .o6(u_p0_g33_o6));
`endif
  wire u_p0_g34_o5, u_p0_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hac55229952aad544)) u_p0_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g34_o5), .O6(u_p0_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'hac55229952aad544)) u_p0_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g34_o5), .o6(u_p0_g34_o6));
`endif
  wire u_p0_g35_o5, u_p0_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h57869848a87967b7)) u_p0_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g35_o5), .O6(u_p0_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'h57869848a87967b7)) u_p0_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g35_o5), .o6(u_p0_g35_o6));
`endif
  wire u_p0_g36_o5, u_p0_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8511011618201a40)) u_p0_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g36_o5), .O6(u_p0_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h8511011618201a40)) u_p0_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g36_o5), .o6(u_p0_g36_o6));
`endif
  wire u_p0_g37_o5, u_p0_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h004722801d880511)) u_p0_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g37_o5), .O6(u_p0_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h004722801d880511)) u_p0_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g37_o5), .o6(u_p0_g37_o6));
`endif
  wire u_p0_g38_o5, u_p0_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he3000301042760ce)) u_p0_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g38_o5), .O6(u_p0_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'he3000301042760ce)) u_p0_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g38_o5), .o6(u_p0_g38_o6));
`endif
  wire u_p0_g39_o5, u_p0_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h81486e2910048102)) u_p0_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g39_o5), .O6(u_p0_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'h81486e2910048102)) u_p0_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g39_o5), .o6(u_p0_g39_o6));
`endif
  wire u_p0_g40_o5, u_p0_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0becf2aaa4030104)) u_p0_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g40_o5), .O6(u_p0_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h0becf2aaa4030104)) u_p0_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g40_o5), .o6(u_p0_g40_o6));
`endif
  wire u_p0_g41_o5, u_p0_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h32c44908cd3ba064)) u_p0_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g41_o5), .O6(u_p0_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h32c44908cd3ba064)) u_p0_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g41_o5), .o6(u_p0_g41_o6));
`endif
  wire u_p0_g42_o5, u_p0_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h70f208808b04a717)) u_p0_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g42_o5), .O6(u_p0_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h70f208808b04a717)) u_p0_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g42_o5), .o6(u_p0_g42_o6));
`endif
  wire u_p0_g43_o5, u_p0_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha00a08c00fa44203)) u_p0_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g43_o5), .O6(u_p0_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'ha00a08c00fa44203)) u_p0_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g43_o5), .o6(u_p0_g43_o6));
`endif
  wire u_p0_g44_o5, u_p0_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h053fa09740801260)) u_p0_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g44_o5), .O6(u_p0_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h053fa09740801260)) u_p0_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g44_o5), .o6(u_p0_g44_o6));
`endif
  wire u_p0_g45_o5, u_p0_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h024382801d8c0453)) u_p0_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g45_o5), .O6(u_p0_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h024382801d8c0453)) u_p0_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g45_o5), .o6(u_p0_g45_o6));
`endif
  wire u_p0_g46_o5, u_p0_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h512802000ac62876)) u_p0_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g46_o5), .O6(u_p0_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'h512802000ac62876)) u_p0_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g46_o5), .o6(u_p0_g46_o6));
`endif
  wire u_p0_g47_o5, u_p0_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8c68b46910064000)) u_p0_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g47_o5), .O6(u_p0_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h8c68b46910064000)) u_p0_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g47_o5), .o6(u_p0_g47_o6));
`endif
  wire u_p0_g48_o5, u_p0_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h81b0094026006480)) u_p0_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g48_o5), .O6(u_p0_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h81b0094026006480)) u_p0_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g48_o5), .o6(u_p0_g48_o6));
`endif
  wire u_p0_g49_o5, u_p0_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5905454820d28ab0)) u_p0_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g49_o5), .O6(u_p0_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'h5905454820d28ab0)) u_p0_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g49_o5), .o6(u_p0_g49_o6));
`endif
  wire u_p0_g50_o5, u_p0_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h42c1e40e151e02a0)) u_p0_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g50_o5), .O6(u_p0_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h42c1e40e151e02a0)) u_p0_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g50_o5), .o6(u_p0_g50_o6));
`endif
  wire u_p0_g51_o5, u_p0_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h653347a408cc1808)) u_p0_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g51_o5), .O6(u_p0_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'h653347a408cc1808)) u_p0_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g51_o5), .o6(u_p0_g51_o6));
`endif
  wire u_p0_g52_o5, u_p0_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h002110300a44e90a)) u_p0_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g52_o5), .O6(u_p0_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h002110300a44e90a)) u_p0_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g52_o5), .o6(u_p0_g52_o6));
`endif
  wire u_p0_g53_o5, u_p0_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0828902620026899)) u_p0_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g53_o5), .O6(u_p0_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h0828902620026899)) u_p0_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g53_o5), .o6(u_p0_g53_o6));
`endif
  wire u_p0_g54_o5, u_p0_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a412e8805b60030)) u_p0_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g54_o5), .O6(u_p0_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a412e8805b60030)) u_p0_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g54_o5), .o6(u_p0_g54_o6));
`endif
  wire u_p0_g55_o5, u_p0_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h65a805001a103806)) u_p0_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g55_o5), .O6(u_p0_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h65a805001a103806)) u_p0_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g55_o5), .o6(u_p0_g55_o6));
`endif
  wire u_p0_g56_o5, u_p0_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h070fe49bf8501b00)) u_p0_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g56_o5), .O6(u_p0_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'h070fe49bf8501b00)) u_p0_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g56_o5), .o6(u_p0_g56_o6));
`endif
  wire u_p0_g57_o5, u_p0_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0e508fafc1af6050)) u_p0_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g57_o5), .O6(u_p0_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'h0e508fafc1af6050)) u_p0_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g57_o5), .o6(u_p0_g57_o6));
`endif
  wire u_p0_g58_o5, u_p0_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1d702a10628b95a9)) u_p0_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g58_o5), .O6(u_p0_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h1d702a10628b95a9)) u_p0_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g58_o5), .o6(u_p0_g58_o6));
`endif
  wire u_p0_g59_o5, u_p0_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb18c2dc90e73d236)) u_p0_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g59_o5), .O6(u_p0_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'hb18c2dc90e73d236)) u_p0_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g59_o5), .o6(u_p0_g59_o6));
`endif
  wire u_p0_g60_o5, u_p0_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h900300306b502d02)) u_p0_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g60_o5), .O6(u_p0_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h900300306b502d02)) u_p0_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g60_o5), .o6(u_p0_g60_o6));
`endif
  wire u_p0_g61_o5, u_p0_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h54a8d506000408d9)) u_p0_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g61_o5), .O6(u_p0_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h54a8d506000408d9)) u_p0_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g61_o5), .o6(u_p0_g61_o6));
`endif
  wire u_p0_g62_o5, u_p0_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4c01360810ba0050)) u_p0_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g62_o5), .O6(u_p0_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h4c01360810ba0050)) u_p0_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g62_o5), .o6(u_p0_g62_o6));
`endif
  wire u_p0_g63_o5, u_p0_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h05aa040810552397)) u_p0_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g63_o5), .O6(u_p0_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h05aa040810552397)) u_p0_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g63_o5), .o6(u_p0_g63_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h008d900c08424a03)) u_p1_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g4_o5), .O6(u_p1_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h008d900c08424a03)) u_p1_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g4_o5), .o6(u_p1_g4_o6));
`endif
  wire u_p1_g5_o5, u_p1_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h180104944188a042)) u_p1_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g5_o5), .O6(u_p1_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h180104944188a042)) u_p1_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g5_o5), .o6(u_p1_g5_o6));
`endif
  wire u_p1_g6_o5, u_p1_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5209cc0ca5103192)) u_p1_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g6_o5), .O6(u_p1_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h5209cc0ca5103192)) u_p1_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g6_o5), .o6(u_p1_g6_o6));
`endif
  wire u_p1_g7_o5, u_p1_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5098352028044040)) u_p1_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g7_o5), .O6(u_p1_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h5098352028044040)) u_p1_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g7_o5), .o6(u_p1_g7_o6));
`endif
  wire u_p1_g8_o5, u_p1_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hcb644928109b14d3)) u_p1_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g8_o5), .O6(u_p1_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'hcb644928109b14d3)) u_p1_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g8_o5), .o6(u_p1_g8_o6));
`endif
  wire u_p1_g9_o5, u_p1_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he97bb94812844491)) u_p1_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g9_o5), .O6(u_p1_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'he97bb94812844491)) u_p1_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g9_o5), .o6(u_p1_g9_o6));
`endif
  wire u_p1_g10_o5, u_p1_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h809413e15623ec0e)) u_p1_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g10_o5), .O6(u_p1_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h809413e15623ec0e)) u_p1_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g10_o5), .o6(u_p1_g10_o6));
`endif
  wire u_p1_g11_o5, u_p1_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0eb6ca12710924e8)) u_p1_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g11_o5), .O6(u_p1_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h0eb6ca12710924e8)) u_p1_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g11_o5), .o6(u_p1_g11_o6));
`endif
  wire u_p1_g12_o5, u_p1_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5089b03a28504a81)) u_p1_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g12_o5), .O6(u_p1_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'h5089b03a28504a81)) u_p1_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g12_o5), .o6(u_p1_g12_o6));
`endif
  wire u_p1_g13_o5, u_p1_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a015195c0a62840)) u_p1_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g13_o5), .O6(u_p1_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a015195c0a62840)) u_p1_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g13_o5), .o6(u_p1_g13_o6));
`endif
  wire u_p1_g14_o5, u_p1_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4001821d214011a2)) u_p1_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g14_o5), .O6(u_p1_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h4001821d214011a2)) u_p1_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g14_o5), .o6(u_p1_g14_o6));
`endif
  wire u_p1_g15_o5, u_p1_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h503834a00804800e)) u_p1_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g15_o5), .O6(u_p1_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h503834a00804800e)) u_p1_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g15_o5), .o6(u_p1_g15_o6));
`endif
  wire u_p1_g16_o5, u_p1_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h46b03022914e445d)) u_p1_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g16_o5), .O6(u_p1_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h46b03022914e445d)) u_p1_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g16_o5), .o6(u_p1_g16_o6));
`endif
  wire u_p1_g17_o5, u_p1_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h07004f93f0658040)) u_p1_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g17_o5), .O6(u_p1_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h07004f93f0658040)) u_p1_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g17_o5), .o6(u_p1_g17_o6));
`endif
  wire u_p1_g18_o5, u_p1_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3cfe389bc3008404)) u_p1_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g18_o5), .O6(u_p1_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'h3cfe389bc3008404)) u_p1_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g18_o5), .o6(u_p1_g18_o6));
`endif
  wire u_p1_g19_o5, u_p1_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12878828cd7826d5)) u_p1_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g19_o5), .O6(u_p1_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h12878828cd7826d5)) u_p1_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g19_o5), .o6(u_p1_g19_o6));
`endif
  wire u_p1_g20_o5, u_p1_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h73a9c0048800124a)) u_p1_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g20_o5), .O6(u_p1_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'h73a9c0048800124a)) u_p1_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g20_o5), .o6(u_p1_g20_o6));
`endif
  wire u_p1_g21_o5, u_p1_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01285a8df4472060)) u_p1_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g21_o5), .O6(u_p1_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h01285a8df4472060)) u_p1_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g21_o5), .o6(u_p1_g21_o6));
`endif
  wire u_p1_g22_o5, u_p1_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h786741a183001242)) u_p1_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g22_o5), .O6(u_p1_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h786741a183001242)) u_p1_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g22_o5), .o6(u_p1_g22_o6));
`endif
  wire u_p1_g23_o5, u_p1_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4210b02601000011)) u_p1_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g23_o5), .O6(u_p1_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h4210b02601000011)) u_p1_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g23_o5), .o6(u_p1_g23_o6));
`endif
  wire u_p1_g24_o5, u_p1_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he69090a21163445d)) u_p1_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g24_o5), .O6(u_p1_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'he69090a21163445d)) u_p1_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g24_o5), .o6(u_p1_g24_o6));
`endif
  wire u_p1_g25_o5, u_p1_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h07510f33b8a4d0cc)) u_p1_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g25_o5), .O6(u_p1_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h07510f33b8a4d0cc)) u_p1_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g25_o5), .o6(u_p1_g25_o6));
`endif
  wire u_p1_g26_o5, u_p1_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20fe1a7acb014405)) u_p1_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g26_o5), .O6(u_p1_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'h20fe1a7acb014405)) u_p1_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g26_o5), .o6(u_p1_g26_o6));
`endif
  wire u_p1_g27_o5, u_p1_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7a174b8885c81457)) u_p1_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g27_o5), .O6(u_p1_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h7a174b8885c81457)) u_p1_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g27_o5), .o6(u_p1_g27_o6));
`endif
  wire u_p1_g28_o5, u_p1_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8410136013a86002)) u_p1_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g28_o5), .O6(u_p1_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'h8410136013a86002)) u_p1_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g28_o5), .o6(u_p1_g28_o6));
`endif
  wire u_p1_g29_o5, u_p1_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10254500090a0a88)) u_p1_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g29_o5), .O6(u_p1_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'h10254500090a0a88)) u_p1_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g29_o5), .o6(u_p1_g29_o6));
`endif
  wire u_p1_g30_o5, u_p1_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00889f02207660d0)) u_p1_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g30_o5), .O6(u_p1_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h00889f02207660d0)) u_p1_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g30_o5), .o6(u_p1_g30_o6));
`endif
  wire u_p1_g31_o5, u_p1_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h09220220265060d1)) u_p1_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g31_o5), .O6(u_p1_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h09220220265060d1)) u_p1_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g31_o5), .o6(u_p1_g31_o6));
`endif
  wire u_p1_g32_o5, u_p1_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he55aed0510251270)) u_p1_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g32_o5), .O6(u_p1_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'he55aed0510251270)) u_p1_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g32_o5), .o6(u_p1_g32_o6));
`endif
  wire u_p1_g33_o5, u_p1_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he04700481f38fd33)) u_p1_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g33_o5), .O6(u_p1_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'he04700481f38fd33)) u_p1_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g33_o5), .o6(u_p1_g33_o6));
`endif
  wire u_p1_g34_o5, u_p1_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hdaaa454405552abb)) u_p1_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g34_o5), .O6(u_p1_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'hdaaa454405552abb)) u_p1_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g34_o5), .o6(u_p1_g34_o6));
`endif
  wire u_p1_g35_o5, u_p1_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha87966d757849908)) u_p1_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g35_o5), .O6(u_p1_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'ha87966d757849908)) u_p1_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g35_o5), .o6(u_p1_g35_o6));
`endif
  wire u_p1_g36_o5, u_p1_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha90022d71284c928)) u_p1_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g36_o5), .O6(u_p1_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'ha90022d71284c928)) u_p1_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g36_o5), .o6(u_p1_g36_o6));
`endif
  wire u_p1_g37_o5, u_p1_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h641a188010e0454f)) u_p1_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g37_o5), .O6(u_p1_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h641a188010e0454f)) u_p1_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g37_o5), .o6(u_p1_g37_o6));
`endif
  wire u_p1_g38_o5, u_p1_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb528b1a40ac10002)) u_p1_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g38_o5), .O6(u_p1_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'hb528b1a40ac10002)) u_p1_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g38_o5), .o6(u_p1_g38_o6));
`endif
  wire u_p1_g39_o5, u_p1_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0229026b25003410)) u_p1_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g39_o5), .O6(u_p1_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'h0229026b25003410)) u_p1_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g39_o5), .o6(u_p1_g39_o6));
`endif
  wire u_p1_g40_o5, u_p1_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h840309244aa4e6ca)) u_p1_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g40_o5), .O6(u_p1_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h840309244aa4e6ca)) u_p1_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g40_o5), .o6(u_p1_g40_o6));
`endif
  wire u_p1_g41_o5, u_p1_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0d2b904402c46a08)) u_p1_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g41_o5), .O6(u_p1_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h0d2b904402c46a08)) u_p1_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g41_o5), .o6(u_p1_g41_o6));
`endif
  wire u_p1_g42_o5, u_p1_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8801e20570aa1880)) u_p1_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g42_o5), .O6(u_p1_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h8801e20570aa1880)) u_p1_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g42_o5), .o6(u_p1_g42_o6));
`endif
  wire u_p1_g43_o5, u_p1_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1d008023000a09c8)) u_p1_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g43_o5), .O6(u_p1_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'h1d008023000a09c8)) u_p1_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g43_o5), .o6(u_p1_g43_o6));
`endif
  wire u_p1_g44_o5, u_p1_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00201260051a8416)) u_p1_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g44_o5), .O6(u_p1_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h00201260051a8416)) u_p1_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g44_o5), .o6(u_p1_g44_o6));
`endif
  wire u_p1_g45_o5, u_p1_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1b88111280458084)) u_p1_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g45_o5), .O6(u_p1_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h1b88111280458084)) u_p1_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g45_o5), .o6(u_p1_g45_o6));
`endif
  wire u_p1_g46_o5, u_p1_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0846688482000013)) u_p1_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g46_o5), .O6(u_p1_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'h0846688482000013)) u_p1_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g46_o5), .o6(u_p1_g46_o6));
`endif
  wire u_p1_g47_o5, u_p1_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h501401008d08a6c9)) u_p1_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g47_o5), .O6(u_p1_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h501401008d08a6c9)) u_p1_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g47_o5), .o6(u_p1_g47_o6));
`endif
  wire u_p1_g48_o5, u_p1_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h84674bb803902443)) u_p1_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g48_o5), .O6(u_p1_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h84674bb803902443)) u_p1_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g48_o5), .o6(u_p1_g48_o6));
`endif
  wire u_p1_g49_o5, u_p1_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc0edf3c615000c29)) u_p1_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g49_o5), .O6(u_p1_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'hc0edf3c615000c29)) u_p1_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g49_o5), .o6(u_p1_g49_o6));
`endif
  wire u_p1_g50_o5, u_p1_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he400958119f36a5e)) u_p1_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g50_o5), .O6(u_p1_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'he400958119f36a5e)) u_p1_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g50_o5), .o6(u_p1_g50_o6));
`endif
  wire u_p1_g51_o5, u_p1_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0d6216907004a105)) u_p1_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g51_o5), .O6(u_p1_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'h0d6216907004a105)) u_p1_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g51_o5), .o6(u_p1_g51_o6));
`endif
  wire u_p1_g52_o5, u_p1_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0144698a90011221)) u_p1_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g52_o5), .O6(u_p1_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h0144698a90011221)) u_p1_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g52_o5), .o6(u_p1_g52_o6));
`endif
  wire u_p1_g53_o5, u_p1_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0003041158a41106)) u_p1_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g53_o5), .O6(u_p1_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h0003041158a41106)) u_p1_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g53_o5), .o6(u_p1_g53_o6));
`endif
  wire u_p1_g54_o5, u_p1_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h92e600d00400b422)) u_p1_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g54_o5), .O6(u_p1_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h92e600d00400b422)) u_p1_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g54_o5), .o6(u_p1_g54_o6));
`endif
  wire u_p1_g55_o5, u_p1_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h131481b52c220440)) u_p1_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g55_o5), .O6(u_p1_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h131481b52c220440)) u_p1_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g55_o5), .o6(u_p1_g55_o6));
`endif
  wire u_p1_g56_o5, u_p1_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h88070e3e57b030c0)) u_p1_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g56_o5), .O6(u_p1_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'h88070e3e57b030c0)) u_p1_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g56_o5), .o6(u_p1_g56_o6));
`endif
  wire u_p1_g57_o5, u_p1_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hef19b0d210a04e0d)) u_p1_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g57_o5), .O6(u_p1_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'hef19b0d210a04e0d)) u_p1_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g57_o5), .o6(u_p1_g57_o6));
`endif
  wire u_p1_g58_o5, u_p1_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8020b3663c9f4c99)) u_p1_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g58_o5), .O6(u_p1_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h8020b3663c9f4c99)) u_p1_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g58_o5), .o6(u_p1_g58_o6));
`endif
  wire u_p1_g59_o5, u_p1_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h812645513e809a0e)) u_p1_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g59_o5), .O6(u_p1_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'h812645513e809a0e)) u_p1_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g59_o5), .o6(u_p1_g59_o6));
`endif
  wire u_p1_g60_o5, u_p1_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6050610194230430)) u_p1_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g60_o5), .O6(u_p1_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h6050610194230430)) u_p1_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g60_o5), .o6(u_p1_g60_o6));
`endif
  wire u_p1_g61_o5, u_p1_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h82e14a181c00b526)) u_p1_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g61_o5), .O6(u_p1_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h82e14a181c00b526)) u_p1_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g61_o5), .o6(u_p1_g61_o6));
`endif
  wire u_p1_g62_o5, u_p1_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h741e412080402242)) u_p1_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g62_o5), .O6(u_p1_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h741e412080402242)) u_p1_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g62_o5), .o6(u_p1_g62_o6));
`endif
  wire u_p1_g63_o5, u_p1_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1a500a1705a02400)) u_p1_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g63_o5), .O6(u_p1_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h1a500a1705a02400)) u_p1_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g63_o5), .o6(u_p1_g63_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h000b24d346901000)) u_p2_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g4_o5), .O6(u_p2_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h000b24d346901000)) u_p2_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g4_o5), .o6(u_p2_g4_o6));
`endif
  wire u_p2_g5_o5, u_p2_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hca18aba025044441)) u_p2_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g5_o5), .O6(u_p2_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hca18aba025044441)) u_p2_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g5_o5), .o6(u_p2_g5_o6));
`endif
  wire u_p2_g6_o5, u_p2_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0100108018c3cc5e)) u_p2_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g6_o5), .O6(u_p2_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0100108018c3cc5e)) u_p2_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g6_o5), .o6(u_p2_g6_o6));
`endif
  wire u_p2_g7_o5, u_p2_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a8c1842151383a0)) u_p2_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g7_o5), .O6(u_p2_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a8c1842151383a0)) u_p2_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g7_o5), .o6(u_p2_g7_o6));
`endif
  wire u_p2_g8_o5, u_p2_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he2540b00118ba4f7)) u_p2_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g8_o5), .O6(u_p2_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'he2540b00118ba4f7)) u_p2_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g8_o5), .o6(u_p2_g8_o6));
`endif
  wire u_p2_g9_o5, u_p2_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he57f204012005c8d)) u_p2_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g9_o5), .O6(u_p2_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'he57f204012005c8d)) u_p2_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g9_o5), .o6(u_p2_g9_o6));
`endif
  wire u_p2_g10_o5, u_p2_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20d617f35921e80c)) u_p2_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g10_o5), .O6(u_p2_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h20d617f35921e80c)) u_p2_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g10_o5), .o6(u_p2_g10_o6));
`endif
  wire u_p2_g11_o5, u_p2_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a86c812f15904e1)) u_p2_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g11_o5), .O6(u_p2_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a86c812f15904e1)) u_p2_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g11_o5), .o6(u_p2_g11_o6));
`endif
  wire u_p2_g12_o5, u_p2_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h28420c41578db030)) u_p2_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g12_o5), .O6(u_p2_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'h28420c41578db030)) u_p2_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g12_o5), .o6(u_p2_g12_o6));
`endif
  wire u_p2_g13_o5, u_p2_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h852428482a105411)) u_p2_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g13_o5), .O6(u_p2_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h852428482a105411)) u_p2_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g13_o5), .o6(u_p2_g13_o6));
`endif
  wire u_p2_g14_o5, u_p2_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'haa4030820003c804)) u_p2_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g14_o5), .O6(u_p2_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'haa4030820003c804)) u_p2_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g14_o5), .o6(u_p2_g14_o6));
`endif
  wire u_p2_g15_o5, u_p2_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01004018d47130a0)) u_p2_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g15_o5), .O6(u_p2_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h01004018d47130a0)) u_p2_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g15_o5), .o6(u_p2_g15_o6));
`endif
  wire u_p2_g16_o5, u_p2_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h194f4c1de69031a2)) u_p2_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g16_o5), .O6(u_p2_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h194f4c1de69031a2)) u_p2_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g16_o5), .o6(u_p2_g16_o6));
`endif
  wire u_p2_g17_o5, u_p2_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf88580c807521f31)) u_p2_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g17_o5), .O6(u_p2_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'hf88580c807521f31)) u_p2_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g17_o5), .o6(u_p2_g17_o6));
`endif
  wire u_p2_g18_o5, u_p2_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc300d40434ff08f8)) u_p2_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g18_o5), .O6(u_p2_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'hc300d40434ff08f8)) u_p2_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g18_o5), .o6(u_p2_g18_o6));
`endif
  wire u_p2_g19_o5, u_p2_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8d68345712078aa8)) u_p2_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g19_o5), .O6(u_p2_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h8d68345712078aa8)) u_p2_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g19_o5), .o6(u_p2_g19_o6));
`endif
  wire u_p2_g20_o5, u_p2_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he2300025094c6c1a)) u_p2_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g20_o5), .O6(u_p2_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'he2300025094c6c1a)) u_p2_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g20_o5), .o6(u_p2_g20_o6));
`endif
  wire u_p2_g21_o5, u_p2_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9024090d684120f0)) u_p2_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g21_o5), .O6(u_p2_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h9024090d684120f0)) u_p2_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g21_o5), .o6(u_p2_g21_o6));
`endif
  wire u_p2_g22_o5, u_p2_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0e98081091210400)) u_p2_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g22_o5), .O6(u_p2_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h0e98081091210400)) u_p2_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g22_o5), .o6(u_p2_g22_o6));
`endif
  wire u_p2_g23_o5, u_p2_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20b2848890403110)) u_p2_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g23_o5), .O6(u_p2_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h20b2848890403110)) u_p2_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g23_o5), .o6(u_p2_g23_o6));
`endif
  wire u_p2_g24_o5, u_p2_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h42b03320a94f4c9c)) u_p2_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g24_o5), .O6(u_p2_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'h42b03320a94f4c9c)) u_p2_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g24_o5), .o6(u_p2_g24_o6));
`endif
  wire u_p2_g25_o5, u_p2_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h07001f3dd021c0c0)) u_p2_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g25_o5), .O6(u_p2_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h07001f3dd021c0c0)) u_p2_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g25_o5), .o6(u_p2_g25_o6));
`endif
  wire u_p2_g26_o5, u_p2_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3cde2998c3009405)) u_p2_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g26_o5), .O6(u_p2_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'h3cde2998c3009405)) u_p2_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g26_o5), .o6(u_p2_g26_o6));
`endif
  wire u_p2_g27_o5, u_p2_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1607c00889682256)) u_p2_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g27_o5), .O6(u_p2_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h1607c00889682256)) u_p2_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g27_o5), .o6(u_p2_g27_o6));
`endif
  wire u_p2_g28_o5, u_p2_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2210106519452d18)) u_p2_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g28_o5), .O6(u_p2_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'h2210106519452d18)) u_p2_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g28_o5), .o6(u_p2_g28_o6));
`endif
  wire u_p2_g29_o5, u_p2_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h15008b0d680050d0)) u_p2_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g29_o5), .O6(u_p2_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'h15008b0d680050d0)) u_p2_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g29_o5), .o6(u_p2_g29_o6));
`endif
  wire u_p2_g30_o5, u_p2_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2e9e380a80210104)) u_p2_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g30_o5), .O6(u_p2_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h2e9e380a80210104)) u_p2_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g30_o5), .o6(u_p2_g30_o6));
`endif
  wire u_p2_g31_o5, u_p2_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20268c8881413115)) u_p2_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g31_o5), .O6(u_p2_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h20268c8881413115)) u_p2_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g31_o5), .o6(u_p2_g31_o6));
`endif
  wire u_p2_g32_o5, u_p2_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he1daec8506241368)) u_p2_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g32_o5), .O6(u_p2_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'he1daec8506241368)) u_p2_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g32_o5), .o6(u_p2_g32_o6));
`endif
  wire u_p2_g33_o5, u_p2_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h004700cc1eb87513)) u_p2_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g33_o5), .O6(u_p2_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'h004700cc1eb87513)) u_p2_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g33_o5), .o6(u_p2_g33_o6));
`endif
  wire u_p2_g34_o5, u_p2_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd22ac50005153a1e)) u_p2_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g34_o5), .O6(u_p2_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'hd22ac50005153a1e)) u_p2_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g34_o5), .o6(u_p2_g34_o6));
`endif
  wire u_p2_g35_o5, u_p2_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha948669616a69900)) u_p2_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g35_o5), .O6(u_p2_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'ha948669616a69900)) u_p2_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g35_o5), .o6(u_p2_g35_o6));
`endif
  wire u_p2_g36_o5, u_p2_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h42a41828054826d2)) u_p2_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g36_o5), .O6(u_p2_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h42a41828054826d2)) u_p2_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g36_o5), .o6(u_p2_g36_o6));
`endif
  wire u_p2_g37_o5, u_p2_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h350a410b00459620)) u_p2_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g37_o5), .O6(u_p2_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h350a410b00459620)) u_p2_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g37_o5), .o6(u_p2_g37_o6));
`endif
  wire u_p2_g38_o5, u_p2_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00066c1081000020)) u_p2_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g38_o5), .O6(u_p2_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h00066c1081000020)) u_p2_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g38_o5), .o6(u_p2_g38_o6));
`endif
  wire u_p2_g39_o5, u_p2_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h001649029bc186f9)) u_p2_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g39_o5), .O6(u_p2_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'h001649029bc186f9)) u_p2_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g39_o5), .o6(u_p2_g39_o6));
`endif
  wire u_p2_g40_o5, u_p2_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc51341151aac94ea)) u_p2_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g40_o5), .O6(u_p2_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'hc51341151aac94ea)) u_p2_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g40_o5), .o6(u_p2_g40_o6));
`endif
  wire u_p2_g41_o5, u_p2_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h41b100c416404e29)) u_p2_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g41_o5), .O6(u_p2_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h41b100c416404e29)) u_p2_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g41_o5), .o6(u_p2_g41_o6));
`endif
  wire u_p2_g42_o5, u_p2_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2c01110501ce28f8)) u_p2_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g42_o5), .O6(u_p2_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h2c01110501ce28f8)) u_p2_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g42_o5), .o6(u_p2_g42_o6));
`endif
  wire u_p2_g43_o5, u_p2_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hac636203530899e0)) u_p2_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g43_o5), .O6(u_p2_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'hac636203530899e0)) u_p2_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g43_o5), .o6(u_p2_g43_o6));
`endif
  wire u_p2_g44_o5, u_p2_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h08409860239a6485)) u_p2_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g44_o5), .O6(u_p2_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h08409860239a6485)) u_p2_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g44_o5), .o6(u_p2_g44_o6));
`endif
  wire u_p2_g45_o5, u_p2_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4d09e43210c20a00)) u_p2_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g45_o5), .O6(u_p2_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h4d09e43210c20a00)) u_p2_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g45_o5), .o6(u_p2_g45_o6));
`endif
  wire u_p2_g46_o5, u_p2_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h88212086671a4c00)) u_p2_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g46_o5), .O6(u_p2_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'h88212086671a4c00)) u_p2_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g46_o5), .o6(u_p2_g46_o6));
`endif
  wire u_p2_g47_o5, u_p2_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12b401026800b6e9)) u_p2_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g47_o5), .O6(u_p2_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h12b401026800b6e9)) u_p2_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g47_o5), .o6(u_p2_g47_o6));
`endif
  wire u_p2_g48_o5, u_p2_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6fb47c8310018234)) u_p2_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g48_o5), .O6(u_p2_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h6fb47c8310018234)) u_p2_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g48_o5), .o6(u_p2_g48_o6));
`endif
  wire u_p2_g49_o5, u_p2_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02c24a995d29b566)) u_p2_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g49_o5), .O6(u_p2_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'h02c24a995d29b566)) u_p2_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g49_o5), .o6(u_p2_g49_o6));
`endif
  wire u_p2_g50_o5, u_p2_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h25160912ca40f64d)) u_p2_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g50_o5), .O6(u_p2_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h25160912ca40f64d)) u_p2_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g50_o5), .o6(u_p2_g50_o6));
`endif
  wire u_p2_g51_o5, u_p2_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h08445adad5a30500)) u_p2_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g51_o5), .O6(u_p2_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'h08445adad5a30500)) u_p2_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g51_o5), .o6(u_p2_g51_o6));
`endif
  wire u_p2_g52_o5, u_p2_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h801143210f60a082)) u_p2_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g52_o5), .O6(u_p2_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h801143210f60a082)) u_p2_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g52_o5), .o6(u_p2_g52_o6));
`endif
  wire u_p2_g53_o5, u_p2_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h58e4a851011847a8)) u_p2_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g53_o5), .O6(u_p2_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h58e4a851011847a8)) u_p2_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g53_o5), .o6(u_p2_g53_o6));
`endif
  wire u_p2_g54_o5, u_p2_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4510992e00ee46c0)) u_p2_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g54_o5), .O6(u_p2_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h4510992e00ee46c0)) u_p2_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g54_o5), .o6(u_p2_g54_o6));
`endif
  wire u_p2_g55_o5, u_p2_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h40a240008214b964)) u_p2_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g55_o5), .O6(u_p2_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h40a240008214b964)) u_p2_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g55_o5), .o6(u_p2_g55_o6));
`endif
  wire u_p2_g56_o5, u_p2_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6b146f9790019060)) u_p2_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g56_o5), .O6(u_p2_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'h6b146f9790019060)) u_p2_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g56_o5), .o6(u_p2_g56_o6));
`endif
  wire u_p2_g57_o5, u_p2_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20420ad01f080526)) u_p2_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g57_o5), .O6(u_p2_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'h20420ad01f080526)) u_p2_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g57_o5), .o6(u_p2_g57_o6));
`endif
  wire u_p2_g58_o5, u_p2_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h35b101104a40ba4f)) u_p2_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g58_o5), .O6(u_p2_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h35b101104a40ba4f)) u_p2_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g58_o5), .o6(u_p2_g58_o6));
`endif
  wire u_p2_g59_o5, u_p2_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a5170b575aa8500)) u_p2_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g59_o5), .O6(u_p2_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a5170b575aa8500)) u_p2_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g59_o5), .o6(u_p2_g59_o6));
`endif
  wire u_p2_g60_o5, u_p2_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0d48e0c880901630)) u_p2_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g60_o5), .O6(u_p2_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h0d48e0c880901630)) u_p2_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g60_o5), .o6(u_p2_g60_o6));
`endif
  wire u_p2_g61_o5, u_p2_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h021040006c80b005)) u_p2_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g61_o5), .O6(u_p2_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h021040006c80b005)) u_p2_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g61_o5), .o6(u_p2_g61_o6));
`endif
  wire u_p2_g62_o5, u_p2_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10ae40f002009002)) u_p2_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g62_o5), .O6(u_p2_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h10ae40f002009002)) u_p2_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g62_o5), .o6(u_p2_g62_o6));
`endif
  wire u_p2_g63_o5, u_p2_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1a54801400a24480)) u_p2_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g63_o5), .O6(u_p2_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h1a54801400a24480)) u_p2_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g63_o5), .o6(u_p2_g63_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'ha8d0c04002032013)) u_p3_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g4_o5), .O6(u_p3_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'ha8d0c04002032013)) u_p3_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g4_o5), .o6(u_p3_g4_o6));
`endif
  wire u_p3_g5_o5, u_p3_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h04a440424a119bb4)) u_p3_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g5_o5), .O6(u_p3_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h04a440424a119bb4)) u_p3_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g5_o5), .o6(u_p3_g5_o6));
`endif
  wire u_p3_g6_o5, u_p3_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1ac3ec4725141090)) u_p3_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g6_o5), .O6(u_p3_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h1ac3ec4725141090)) u_p3_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g6_o5), .o6(u_p3_g6_o6));
`endif
  wire u_p3_g7_o5, u_p3_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5192800626445c60)) u_p3_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g7_o5), .O6(u_p3_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h5192800626445c60)) u_p3_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g7_o5), .o6(u_p3_g7_o6));
`endif
  wire u_p3_g8_o5, u_p3_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h66440b001189b4d5)) u_p3_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g8_o5), .O6(u_p3_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'h66440b001189b4d5)) u_p3_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g8_o5), .o6(u_p3_g8_o6));
`endif
  wire u_p3_g9_o5, u_p3_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he57ba0401000469d)) u_p3_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g9_o5), .O6(u_p3_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'he57ba0401000469d)) u_p3_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g9_o5), .o6(u_p3_g9_o6));
`endif
  wire u_p3_g10_o5, u_p3_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha09413f25a61cc0d)) u_p3_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g10_o5), .O6(u_p3_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'ha09413f25a61cc0d)) u_p3_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g10_o5), .o6(u_p3_g10_o6));
`endif
  wire u_p3_g11_o5, u_p3_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0e665212511824e0)) u_p3_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g11_o5), .O6(u_p3_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h0e665212511824e0)) u_p3_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g11_o5), .o6(u_p3_g11_o6));
`endif
  wire u_p3_g12_o5, u_p3_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6c44490080192412)) u_p3_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g12_o5), .O6(u_p3_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'h6c44490080192412)) u_p3_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g12_o5), .o6(u_p3_g12_o6));
`endif
  wire u_p3_g13_o5, u_p3_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h84e6c04218011bb8)) u_p3_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g13_o5), .O6(u_p3_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h84e6c04218011bb8)) u_p3_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g13_o5), .o6(u_p3_g13_o6));
`endif
  wire u_p3_g14_o5, u_p3_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h05c14d7210280005)) u_p3_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g14_o5), .O6(u_p3_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h05c14d7210280005)) u_p3_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g14_o5), .o6(u_p3_g14_o6));
`endif
  wire u_p3_g15_o5, u_p3_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0d00c014d0c83ca0)) u_p3_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g15_o5), .O6(u_p3_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h0d00c014d0c83ca0)) u_p3_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g15_o5), .o6(u_p3_g15_o6));
`endif
  wire u_p3_g16_o5, u_p3_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h66b030e0914b4c1d)) u_p3_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g16_o5), .O6(u_p3_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h66b030e0914b4c1d)) u_p3_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g16_o5), .o6(u_p3_g16_o6));
`endif
  wire u_p3_g17_o5, u_p3_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h07120f31d885c0c0)) u_p3_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g17_o5), .O6(u_p3_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h07120f31d885c0c0)) u_p3_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g17_o5), .o6(u_p3_g17_o6));
`endif
  wire u_p3_g18_o5, u_p3_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3cfe08fac300c404)) u_p3_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g18_o5), .O6(u_p3_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'h3cfe08fac300c404)) u_p3_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g18_o5), .o6(u_p3_g18_o6));
`endif
  wire u_p3_g19_o5, u_p3_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1207cb08ad683477)) u_p3_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g19_o5), .O6(u_p3_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h1207cb08ad683477)) u_p3_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g19_o5), .o6(u_p3_g19_o6));
`endif
  wire u_p3_g20_o5, u_p3_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02b0110509438418)) u_p3_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g20_o5), .O6(u_p3_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'h02b0110509438418)) u_p3_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g20_o5), .o6(u_p3_g20_o6));
`endif
  wire u_p3_g21_o5, u_p3_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10004d0c285900f0)) u_p3_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g21_o5), .O6(u_p3_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h10004d0c285900f0)) u_p3_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g21_o5), .o6(u_p3_g21_o6));
`endif
  wire u_p3_g22_o5, u_p3_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6e1e180881612004)) u_p3_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g22_o5), .O6(u_p3_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h6e1e180881612004)) u_p3_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g22_o5), .o6(u_p3_g22_o6));
`endif
  wire u_p3_g23_o5, u_p3_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h40228ea896407110)) u_p3_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g23_o5), .O6(u_p3_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h40228ea896407110)) u_p3_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g23_o5), .o6(u_p3_g23_o6));
`endif
  wire u_p3_g24_o5, u_p3_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h894ec40842b03120)) u_p3_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g24_o5), .O6(u_p3_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'h894ec40842b03120)) u_p3_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g24_o5), .o6(u_p3_g24_o6));
`endif
  wire u_p3_g25_o5, u_p3_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha861404007040b09)) u_p3_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g25_o5), .O6(u_p3_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'ha861404007040b09)) u_p3_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g25_o5), .o6(u_p3_g25_o6));
`endif
  wire u_p3_g26_o5, u_p3_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc20096043cde2998)) u_p3_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g26_o5), .O6(u_p3_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'hc20096043cde2998)) u_p3_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g26_o5), .o6(u_p3_g26_o6));
`endif
  wire u_p3_g27_o5, u_p3_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h89a8231452064009)) u_p3_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g27_o5), .O6(u_p3_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h89a8231452064009)) u_p3_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g27_o5), .o6(u_p3_g27_o6));
`endif
  wire u_p3_g28_o5, u_p3_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb044005803222007)) u_p3_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g28_o5), .O6(u_p3_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'hb044005803222007)) u_p3_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g28_o5), .o6(u_p3_g28_o6));
`endif
  wire u_p3_g29_o5, u_p3_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he0616480010a1b0b)) u_p3_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g29_o5), .O6(u_p3_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'he0616480010a1b0b)) u_p3_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g29_o5), .o6(u_p3_g29_o6));
`endif
  wire u_p3_g30_o5, u_p3_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00059522ae306888)) u_p3_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g30_o5), .O6(u_p3_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h00059522ae306888)) u_p3_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g30_o5), .o6(u_p3_g30_o6));
`endif
  wire u_p3_g31_o5, u_p3_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h19809006005740c1)) u_p3_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g31_o5), .O6(u_p3_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h19809006005740c1)) u_p3_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g31_o5), .o6(u_p3_g31_o6));
`endif
  wire u_p3_g32_o5, u_p3_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12a41060851a6987)) u_p3_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g32_o5), .O6(u_p3_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'h12a41060851a6987)) u_p3_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g32_o5), .o6(u_p3_g32_o6));
`endif
  wire u_p3_g33_o5, u_p3_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1d385437e047a2c0)) u_p3_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g33_o5), .O6(u_p3_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'h1d385437e047a2c0)) u_p3_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g33_o5), .o6(u_p3_g33_o6));
`endif
  wire u_p3_g34_o5, u_p3_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h08c5288af1281100)) u_p3_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g34_o5), .O6(u_p3_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'h08c5288af1281100)) u_p3_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g34_o5), .o6(u_p3_g34_o6));
`endif
  wire u_p3_g35_o5, u_p3_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h50849900a86166f7)) u_p3_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g35_o5), .O6(u_p3_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'h50849900a86166f7)) u_p3_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g35_o5), .o6(u_p3_g35_o6));
`endif
  wire u_p3_g36_o5, u_p3_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0820106005102797)) u_p3_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g36_o5), .O6(u_p3_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h0820106005102797)) u_p3_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g36_o5), .o6(u_p3_g36_o6));
`endif
  wire u_p3_g37_o5, u_p3_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0588440700410a80)) u_p3_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g37_o5), .O6(u_p3_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h0588440700410a80)) u_p3_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g37_o5), .o6(u_p3_g37_o6));
`endif
  wire u_p3_g38_o5, u_p3_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0086684ea1201180)) u_p3_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g38_o5), .O6(u_p3_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h0086684ea1201180)) u_p3_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g38_o5), .o6(u_p3_g38_o6));
`endif
  wire u_p3_g39_o5, u_p3_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0010010680206251)) u_p3_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g39_o5), .O6(u_p3_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'h0010010680206251)) u_p3_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g39_o5), .o6(u_p3_g39_o6));
`endif
  wire u_p3_g40_o5, u_p3_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h128492eae15a4c15)) u_p3_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g40_o5), .O6(u_p3_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h128492eae15a4c15)) u_p3_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g40_o5), .o6(u_p3_g40_o6));
`endif
  wire u_p3_g41_o5, u_p3_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1e507533c00f00c0)) u_p3_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g41_o5), .O6(u_p3_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h1e507533c00f00c0)) u_p3_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g41_o5), .o6(u_p3_g41_o6));
`endif
  wire u_p3_g42_o5, u_p3_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0597281aca20d585)) u_p3_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g42_o5), .O6(u_p3_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h0597281aca20d585)) u_p3_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g42_o5), .o6(u_p3_g42_o6));
`endif
  wire u_p3_g43_o5, u_p3_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h52849828a0716616)) u_p3_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g43_o5), .O6(u_p3_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'h52849828a0716616)) u_p3_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g43_o5), .o6(u_p3_g43_o6));
`endif
  wire u_p3_g44_o5, u_p3_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10840020a5136793)) u_p3_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g44_o5), .O6(u_p3_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h10840020a5136793)) u_p3_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g44_o5), .o6(u_p3_g44_o6));
`endif
  wire u_p3_g45_o5, u_p3_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1d086107c0558200)) u_p3_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g45_o5), .O6(u_p3_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h1d086107c0558200)) u_p3_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g45_o5), .o6(u_p3_g45_o6));
`endif
  wire u_p3_g46_o5, u_p3_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h086420c0c5100210)) u_p3_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g46_o5), .O6(u_p3_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'h086420c0c5100210)) u_p3_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g46_o5), .o6(u_p3_g46_o6));
`endif
  wire u_p3_g47_o5, u_p3_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h44020102a80806b9)) u_p3_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g47_o5), .O6(u_p3_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h44020102a80806b9)) u_p3_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g47_o5), .o6(u_p3_g47_o6));
`endif
  wire u_p3_g48_o5, u_p3_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6bf065838403103c)) u_p3_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g48_o5), .O6(u_p3_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h6bf065838403103c)) u_p3_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g48_o5), .o6(u_p3_g48_o6));
`endif
  wire u_p3_g49_o5, u_p3_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00c24a195c19a546)) u_p3_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g49_o5), .O6(u_p3_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'h00c24a195c19a546)) u_p3_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g49_o5), .o6(u_p3_g49_o6));
`endif
  wire u_p3_g50_o5, u_p3_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h35be49b08a40b24f)) u_p3_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g50_o5), .O6(u_p3_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h35be49b08a40b24f)) u_p3_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g50_o5), .o6(u_p3_g50_o6));
`endif
  wire u_p3_g51_o5, u_p3_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1a559a6d45aa2400)) u_p3_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g51_o5), .O6(u_p3_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'h1a559a6d45aa2400)) u_p3_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g51_o5), .o6(u_p3_g51_o6));
`endif
  wire u_p3_g52_o5, u_p3_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9423903063d46302)) u_p3_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g52_o5), .O6(u_p3_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h9423903063d46302)) u_p3_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g52_o5), .o6(u_p3_g52_o6));
`endif
  wire u_p3_g53_o5, u_p3_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5808952620434a99)) u_p3_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g53_o5), .O6(u_p3_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h5808952620434a99)) u_p3_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g53_o5), .o6(u_p3_g53_o6));
`endif
  wire u_p3_g54_o5, u_p3_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0841a64a712a0030)) u_p3_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g54_o5), .O6(u_p3_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h0841a64a712a0030)) u_p3_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g54_o5), .o6(u_p3_g54_o6));
`endif
  wire u_p3_g55_o5, u_p3_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h642104401a501a25)) u_p3_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g55_o5), .O6(u_p3_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h642104401a501a25)) u_p3_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g55_o5), .o6(u_p3_g55_o6));
`endif
  wire u_p3_g56_o5, u_p3_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h822032d8001f0807)) u_p3_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g56_o5), .O6(u_p3_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'h822032d8001f0807)) u_p3_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g56_o5), .o6(u_p3_g56_o6));
`endif
  wire u_p3_g57_o5, u_p3_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00acd4600d42088b)) u_p3_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g57_o5), .O6(u_p3_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'h00acd4600d42088b)) u_p3_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g57_o5), .o6(u_p3_g57_o6));
`endif
  wire u_p3_g58_o5, u_p3_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h680f2c8900700056)) u_p3_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g58_o5), .O6(u_p3_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h680f2c8900700056)) u_p3_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g58_o5), .o6(u_p3_g58_o6));
`endif
  wire u_p3_g59_o5, u_p3_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a29822880066882)) u_p3_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g59_o5), .O6(u_p3_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a29822880066882)) u_p3_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g59_o5), .o6(u_p3_g59_o6));
`endif
  wire u_p3_g60_o5, u_p3_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2adc6d0204230078)) u_p3_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g60_o5), .O6(u_p3_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h2adc6d0204230078)) u_p3_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g60_o5), .o6(u_p3_g60_o6));
`endif
  wire u_p3_g61_o5, u_p3_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h200308b90eb8d706)) u_p3_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g61_o5), .O6(u_p3_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h200308b90eb8d706)) u_p3_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g61_o5), .o6(u_p3_g61_o6));
`endif
  wire u_p3_g62_o5, u_p3_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h13a8003008053e80)) u_p3_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g62_o5), .O6(u_p3_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h13a8003008053e80)) u_p3_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g62_o5), .o6(u_p3_g62_o6));
`endif
  wire u_p3_g63_o5, u_p3_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1210b0a564290440)) u_p3_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g63_o5), .O6(u_p3_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h1210b0a564290440)) u_p3_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g63_o5), .o6(u_p3_g63_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h901928164c004380)) u_p4_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g4_o5), .O6(u_p4_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h901928164c004380)) u_p4_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g4_o5), .o6(u_p4_g4_o6));
`endif
  wire u_p4_g5_o5, u_p4_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h78018bbc84804041)) u_p4_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g5_o5), .O6(u_p4_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h78018bbc84804041)) u_p4_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g5_o5), .o6(u_p4_g5_o6));
`endif
  wire u_p4_g6_o5, u_p4_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5828808127934d7a)) u_p4_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g6_o5), .O6(u_p4_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h5828808127934d7a)) u_p4_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g6_o5), .o6(u_p4_g6_o6));
`endif
  wire u_p4_g7_o5, u_p4_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h009814a00d038304)) u_p4_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g7_o5), .O6(u_p4_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h009814a00d038304)) u_p4_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g7_o5), .o6(u_p4_g7_o6));
`endif
  wire u_p4_g8_o5, u_p4_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he2644b08108bb4d3)) u_p4_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g8_o5), .O6(u_p4_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'he2644b08108bb4d3)) u_p4_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g8_o5), .o6(u_p4_g8_o6));
`endif
  wire u_p4_g9_o5, u_p4_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he97ba940120456af)) u_p4_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g9_o5), .O6(u_p4_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'he97ba940120456af)) u_p4_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g9_o5), .o6(u_p4_g9_o6));
`endif
  wire u_p4_g10_o5, u_p4_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha09413e25e23ec0d)) u_p4_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g10_o5), .O6(u_p4_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'ha09413e25e23ec0d)) u_p4_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g10_o5), .o6(u_p4_g10_o6));
`endif
  wire u_p4_g11_o5, u_p4_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a765b12710924e8)) u_p4_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g11_o5), .O6(u_p4_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a765b12710924e8)) u_p4_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g11_o5), .o6(u_p4_g11_o6));
`endif
  wire u_p4_g12_o5, u_p4_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hac901324126cec4a)) u_p4_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g12_o5), .O6(u_p4_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'hac901324126cec4a)) u_p4_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g12_o5), .o6(u_p4_g12_o6));
`endif
  wire u_p4_g13_o5, u_p4_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h474b905308846fac)) u_p4_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g13_o5), .O6(u_p4_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h474b905308846fac)) u_p4_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g13_o5), .o6(u_p4_g13_o6));
`endif
  wire u_p4_g14_o5, u_p4_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0e82c458606011a0)) u_p4_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g14_o5), .O6(u_p4_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h0e82c458606011a0)) u_p4_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g14_o5), .o6(u_p4_g14_o6));
`endif
  wire u_p4_g15_o5, u_p4_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0f5346b030809949)) u_p4_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g15_o5), .O6(u_p4_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h0f5346b030809949)) u_p4_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g15_o5), .o6(u_p4_g15_o6));
`endif
  wire u_p4_g16_o5, u_p4_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h094b4e1e66b01020)) u_p4_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g16_o5), .O6(u_p4_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h094b4e1e66b01020)) u_p4_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g16_o5), .o6(u_p4_g16_o6));
`endif
  wire u_p4_g17_o5, u_p4_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he80520c007781f3f)) u_p4_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g17_o5), .O6(u_p4_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'he80520c007781f3f)) u_p4_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g17_o5), .o6(u_p4_g17_o6));
`endif
  wire u_p4_g18_o5, u_p4_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc361d4042c9e2a18)) u_p4_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g18_o5), .O6(u_p4_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'hc361d4042c9e2a18)) u_p4_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g18_o5), .o6(u_p4_g18_o6));
`endif
  wire u_p4_g19_o5, u_p4_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8978205742868808)) u_p4_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g19_o5), .O6(u_p4_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h8978205742868808)) u_p4_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g19_o5), .o6(u_p4_g19_o6));
`endif
  wire u_p4_g20_o5, u_p4_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha41003610b24ec9a)) u_p4_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g20_o5), .O6(u_p4_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'ha41003610b24ec9a)) u_p4_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g20_o5), .o6(u_p4_g20_o6));
`endif
  wire u_p4_g21_o5, u_p4_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd42581000b0210bb)) u_p4_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g21_o5), .O6(u_p4_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'hd42581000b0210bb)) u_p4_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g21_o5), .o6(u_p4_g21_o6));
`endif
  wire u_p4_g22_o5, u_p4_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4a009f0b903660c0)) u_p4_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g22_o5), .O6(u_p4_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h4a009f0b903660c0)) u_p4_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g22_o5), .o6(u_p4_g22_o6));
`endif
  wire u_p4_g23_o5, u_p4_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h29a38226104c30d9)) u_p4_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g23_o5), .O6(u_p4_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h29a38226104c30d9)) u_p4_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g23_o5), .o6(u_p4_g23_o6));
`endif
  wire u_p4_g24_o5, u_p4_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4690302298430e1d)) u_p4_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g24_o5), .O6(u_p4_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'h4690302298430e1d)) u_p4_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g24_o5), .o6(u_p4_g24_o6));
`endif
  wire u_p4_g25_o5, u_p4_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h07000b2dd829c0c0)) u_p4_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g25_o5), .O6(u_p4_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h07000b2dd829c0c0)) u_p4_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g25_o5), .o6(u_p4_g25_o6));
`endif
  wire u_p4_g26_o5, u_p4_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3cfe0990c301c606)) u_p4_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g26_o5), .O6(u_p4_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'h3cfe0990c301c606)) u_p4_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g26_o5), .o6(u_p4_g26_o6));
`endif
  wire u_p4_g27_o5, u_p4_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1217c8088d283414)) u_p4_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g27_o5), .O6(u_p4_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h1217c8088d283414)) u_p4_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g27_o5), .o6(u_p4_g27_o6));
`endif
  wire u_p4_g28_o5, u_p4_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h229011a10947cc18)) u_p4_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g28_o5), .O6(u_p4_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'h229011a10947cc18)) u_p4_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g28_o5), .o6(u_p4_g28_o6));
`endif
  wire u_p4_g29_o5, u_p4_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1140890d601810d0)) u_p4_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g29_o5), .O6(u_p4_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'h1140890d601810d0)) u_p4_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g29_o5), .o6(u_p4_g29_o6));
`endif
  wire u_p4_g30_o5, u_p4_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6a9e289881210304)) u_p4_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g30_o5), .O6(u_p4_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h6a9e289881210304)) u_p4_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g30_o5), .o6(u_p4_g30_o6));
`endif
  wire u_p4_g31_o5, u_p4_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h400d8ca894603013)) u_p4_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g31_o5), .O6(u_p4_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h400d8ca894603013)) u_p4_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g31_o5), .o6(u_p4_g31_o6));
`endif
  wire u_p4_g32_o5, u_p4_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc40b08052aa4a78a)) u_p4_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g32_o5), .O6(u_p4_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'hc40b08052aa4a78a)) u_p4_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g32_o5), .o6(u_p4_g32_o6));
`endif
  wire u_p4_g33_o5, u_p4_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h089ea2c692405518)) u_p4_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g33_o5), .O6(u_p4_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'h089ea2c692405518)) u_p4_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g33_o5), .o6(u_p4_g33_o6));
`endif
  wire u_p4_g34_o5, u_p4_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5b04210584830850)) u_p4_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g34_o5), .O6(u_p4_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'h5b04210584830850)) u_p4_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g34_o5), .o6(u_p4_g34_o6));
`endif
  wire u_p4_g35_o5, u_p4_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha0d0200213249f6c)) u_p4_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g35_o5), .O6(u_p4_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'ha0d0200213249f6c)) u_p4_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g35_o5), .o6(u_p4_g35_o6));
`endif
  wire u_p4_g36_o5, u_p4_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8d12240602285040)) u_p4_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g36_o5), .O6(u_p4_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h8d12240602285040)) u_p4_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g36_o5), .o6(u_p4_g36_o6));
`endif
  wire u_p4_g37_o5, u_p4_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h404580a802985002)) u_p4_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g37_o5), .O6(u_p4_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h404580a802985002)) u_p4_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g37_o5), .o6(u_p4_g37_o6));
`endif
  wire u_p4_g38_o5, u_p4_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8200020104942c00)) u_p4_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g38_o5), .O6(u_p4_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h8200020104942c00)) u_p4_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g38_o5), .o6(u_p4_g38_o6));
`endif
  wire u_p4_g39_o5, u_p4_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8140668170101100)) u_p4_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g39_o5), .O6(u_p4_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'h8140668170101100)) u_p4_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g39_o5), .o6(u_p4_g39_o6));
`endif
  wire u_p4_g40_o5, u_p4_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02a11260e15a6d05)) u_p4_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g40_o5), .O6(u_p4_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h02a11260e15a6d05)) u_p4_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g40_o5), .o6(u_p4_g40_o6));
`endif
  wire u_p4_g41_o5, u_p4_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1e985533e04700cc)) u_p4_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g41_o5), .O6(u_p4_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h1e985533e04700cc)) u_p4_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g41_o5), .o6(u_p4_g41_o6));
`endif
  wire u_p4_g42_o5, u_p4_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h05d528bcc2204100)) u_p4_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g42_o5), .O6(u_p4_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h05d528bcc2204100)) u_p4_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g42_o5), .o6(u_p4_g42_o6));
`endif
  wire u_p4_g43_o5, u_p4_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h16a49908a84066b6)) u_p4_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g43_o5), .O6(u_p4_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'h16a49908a84066b6)) u_p4_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g43_o5), .o6(u_p4_g43_o6));
`endif
  wire u_p4_g44_o5, u_p4_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10a0104005120416)) u_p4_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g44_o5), .O6(u_p4_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h10a0104005120416)) u_p4_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g44_o5), .o6(u_p4_g44_o6));
`endif
  wire u_p4_g45_o5, u_p4_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h159804150045a240)) u_p4_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g45_o5), .O6(u_p4_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h159804150045a240)) u_p4_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g45_o5), .o6(u_p4_g45_o6));
`endif
  wire u_p4_g46_o5, u_p4_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00c76cc081000200)) u_p4_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g46_o5), .O6(u_p4_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'h00c76cc081000200)) u_p4_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g46_o5), .o6(u_p4_g46_o6));
`endif
  wire u_p4_g47_o5, u_p4_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h50040102a0603649)) u_p4_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g47_o5), .O6(u_p4_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h50040102a0603649)) u_p4_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g47_o5), .o6(u_p4_g47_o6));
`endif
  wire u_p4_g48_o5, u_p4_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h800b927c6b746582)) u_p4_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g48_o5), .O6(u_p4_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h800b927c6b746582)) u_p4_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g48_o5), .o6(u_p4_g48_o6));
`endif
  wire u_p4_g49_o5, u_p4_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5f3c9526a0c24a98)) u_p4_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g49_o5), .O6(u_p4_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'h5f3c9526a0c24a98)) u_p4_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g49_o5), .o6(u_p4_g49_o6));
`endif
  wire u_p4_g50_o5, u_p4_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a40b24e35be40b0)) u_p4_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g50_o5), .O6(u_p4_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a40b24e35be40b0)) u_p4_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g50_o5), .o6(u_p4_g50_o6));
`endif
  wire u_p4_g51_o5, u_p4_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h45aa24000a449b2c)) u_p4_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g51_o5), .O6(u_p4_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'h45aa24000a449b2c)) u_p4_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g51_o5), .o6(u_p4_g51_o6));
`endif
  wire u_p4_g52_o5, u_p4_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00b20530804ce0ca)) u_p4_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g52_o5), .O6(u_p4_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h00b20530804ce0ca)) u_p4_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g52_o5), .o6(u_p4_g52_o6));
`endif
  wire u_p4_g53_o5, u_p4_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0988100f00104530)) u_p4_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g53_o5), .O6(u_p4_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h0988100f00104530)) u_p4_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g53_o5), .o6(u_p4_g53_o6));
`endif
  wire u_p4_g54_o5, u_p4_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h80009803201e408c)) u_p4_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g54_o5), .O6(u_p4_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h80009803201e408c)) u_p4_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g54_o5), .o6(u_p4_g54_o6));
`endif
  wire u_p4_g55_o5, u_p4_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h45a3c00082500130)) u_p4_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g55_o5), .O6(u_p4_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h45a3c00082500130)) u_p4_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g55_o5), .o6(u_p4_g55_o6));
`endif
  wire u_p4_g56_o5, u_p4_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4a5c688b94210274)) u_p4_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g56_o5), .O6(u_p4_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'h4a5c688b94210274)) u_p4_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g56_o5), .o6(u_p4_g56_o6));
`endif
  wire u_p4_g57_o5, u_p4_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h22524a984c2d9526)) u_p4_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g57_o5), .O6(u_p4_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'h22524a984c2d9526)) u_p4_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g57_o5), .o6(u_p4_g57_o6));
`endif
  wire u_p4_g58_o5, u_p4_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h05364030ca409e49)) u_p4_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g58_o5), .O6(u_p4_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h05364030ca409e49)) u_p4_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g58_o5), .o6(u_p4_g58_o6));
`endif
  wire u_p4_g59_o5, u_p4_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10443857c5a18500)) u_p4_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g59_o5), .O6(u_p4_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'h10443857c5a18500)) u_p4_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g59_o5), .o6(u_p4_g59_o6));
`endif
  wire u_p4_g60_o5, u_p4_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h18dcb80200210230)) u_p4_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g60_o5), .O6(u_p4_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h18dcb80200210230)) u_p4_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g60_o5), .o6(u_p4_g60_o6));
`endif
  wire u_p4_g61_o5, u_p4_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h604548b908a89206)) u_p4_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g61_o5), .O6(u_p4_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h604548b908a89206)) u_p4_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g61_o5), .o6(u_p4_g61_o6));
`endif
  wire u_p4_g62_o5, u_p4_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h023a001008003a80)) u_p4_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g62_o5), .O6(u_p4_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h023a001008003a80)) u_p4_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g62_o5), .o6(u_p4_g62_o6));
`endif
  wire u_p4_g63_o5, u_p4_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h121230b064210400)) u_p4_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g63_o5), .O6(u_p4_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h121230b064210400)) u_p4_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g63_o5), .o6(u_p4_g63_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h4046400102998040)) u_p5_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g4_o5), .O6(u_p5_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h4046400102998040)) u_p5_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g4_o5), .o6(u_p5_g4_o6));
`endif
  wire u_p5_g5_o5, u_p5_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8286c84028210432)) u_p5_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g5_o5), .O6(u_p5_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h8286c84028210432)) u_p5_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g5_o5), .o6(u_p5_g5_o6));
`endif
  wire u_p5_g6_o5, u_p5_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h211021b05a08880d)) u_p5_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g6_o5), .O6(u_p5_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h211021b05a08880d)) u_p5_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g6_o5), .o6(u_p5_g6_o6));
`endif
  wire u_p5_g7_o5, u_p5_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2c044040503b13a0)) u_p5_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g7_o5), .O6(u_p5_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h2c044040503b13a0)) u_p5_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g7_o5), .o6(u_p5_g7_o6));
`endif
  wire u_p5_g8_o5, u_p5_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha0420b45008d9082)) u_p5_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g8_o5), .O6(u_p5_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'ha0420b45008d9082)) u_p5_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g8_o5), .o6(u_p5_g8_o6));
`endif
  wire u_p5_g9_o5, u_p5_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc92e800c20404011)) u_p5_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g9_o5), .O6(u_p5_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'hc92e800c20404011)) u_p5_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g9_o5), .o6(u_p5_g9_o6));
`endif
  wire u_p5_g10_o5, u_p5_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h885c31a110238a4c)) u_p5_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g10_o5), .O6(u_p5_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h885c31a110238a4c)) u_p5_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g10_o5), .o6(u_p5_g10_o6));
`endif
  wire u_p5_g11_o5, u_p5_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0aa4c008551a24e0)) u_p5_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g11_o5), .O6(u_p5_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h0aa4c008551a24e0)) u_p5_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g11_o5), .o6(u_p5_g11_o6));
`endif
  wire u_p5_g12_o5, u_p5_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd294e00c00030961)) u_p5_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g12_o5), .O6(u_p5_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'hd294e00c00030961)) u_p5_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g12_o5), .o6(u_p5_g12_o6));
`endif
  wire u_p5_g13_o5, u_p5_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h120040094d20a202)) u_p5_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g13_o5), .O6(u_p5_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h120040094d20a202)) u_p5_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g13_o5), .o6(u_p5_g13_o6));
`endif
  wire u_p5_g14_o5, u_p5_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01834c241a401182)) u_p5_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g14_o5), .O6(u_p5_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h01834c241a401182)) u_p5_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g14_o5), .o6(u_p5_g14_o6));
`endif
  wire u_p5_g15_o5, u_p5_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7838b0208284489a)) u_p5_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g15_o5), .O6(u_p5_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h7838b0208284489a)) u_p5_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g15_o5), .o6(u_p5_g15_o6));
`endif
  wire u_p5_g16_o5, u_p5_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h88074f4542a09020)) u_p5_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g16_o5), .O6(u_p5_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h88074f4542a09020)) u_p5_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g16_o5), .o6(u_p5_g16_o6));
`endif
  wire u_p5_g17_o5, u_p5_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf047a0400a08573d)) u_p5_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g17_o5), .O6(u_p5_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'hf047a0400a08573d)) u_p5_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g17_o5), .o6(u_p5_g17_o6));
`endif
  wire u_p5_g18_o5, u_p5_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc10094663a9f0890)) u_p5_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g18_o5), .O6(u_p5_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'hc10094663a9f0890)) u_p5_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g18_o5), .o6(u_p5_g18_o6));
`endif
  wire u_p5_g19_o5, u_p5_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8860641112878068)) u_p5_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g19_o5), .O6(u_p5_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h8860641112878068)) u_p5_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g19_o5), .o6(u_p5_g19_o6));
`endif
  wire u_p5_g20_o5, u_p5_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h09054c9ae2100325)) u_p5_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g20_o5), .O6(u_p5_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'h09054c9ae2100325)) u_p5_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g20_o5), .o6(u_p5_g20_o6));
`endif
  wire u_p5_g21_o5, u_p5_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h28022090d6640b01)) u_p5_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g21_o5), .O6(u_p5_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h28022090d6640b01)) u_p5_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g21_o5), .o6(u_p5_g21_o6));
`endif
  wire u_p5_g22_o5, u_p5_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h916100a02e9a991a)) u_p5_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g22_o5), .O6(u_p5_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h916100a02e9a991a)) u_p5_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g22_o5), .o6(u_p5_g22_o6));
`endif
  wire u_p5_g23_o5, u_p5_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h94c831112026ce88)) u_p5_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g23_o5), .O6(u_p5_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h94c831112026ce88)) u_p5_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g23_o5), .o6(u_p5_g23_o6));
`endif
  wire u_p5_g24_o5, u_p5_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h423070a511438e42)) u_p5_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g24_o5), .O6(u_p5_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'h423070a511438e42)) u_p5_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g24_o5), .o6(u_p5_g24_o6));
`endif
  wire u_p5_g25_o5, u_p5_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h03800b2d5428c090)) u_p5_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g25_o5), .O6(u_p5_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h03800b2d5428c090)) u_p5_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g25_o5), .o6(u_p5_g25_o6));
`endif
  wire u_p5_g26_o5, u_p5_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h741a60908101000c)) u_p5_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g26_o5), .O6(u_p5_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'h741a60908101000c)) u_p5_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g26_o5), .o6(u_p5_g26_o6));
`endif
  wire u_p5_g27_o5, u_p5_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h400800889b20a314)) u_p5_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g27_o5), .O6(u_p5_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h400800889b20a314)) u_p5_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g27_o5), .o6(u_p5_g27_o6));
`endif
  wire u_p5_g28_o5, u_p5_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h08c43b0a0418c085)) u_p5_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g28_o5), .O6(u_p5_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'h08c43b0a0418c085)) u_p5_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g28_o5), .o6(u_p5_g28_o6));
`endif
  wire u_p5_g29_o5, u_p5_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc81b50d012240e0d)) u_p5_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g29_o5), .O6(u_p5_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'hc81b50d012240e0d)) u_p5_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g29_o5), .o6(u_p5_g29_o6));
`endif
  wire u_p5_g30_o5, u_p5_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc302308c3c508f01)) u_p5_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g30_o5), .O6(u_p5_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'hc302308c3c508f01)) u_p5_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g30_o5), .o6(u_p5_g30_o6));
`endif
  wire u_p5_g31_o5, u_p5_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h924521304802cc0a)) u_p5_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g31_o5), .O6(u_p5_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h924521304802cc0a)) u_p5_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g31_o5), .o6(u_p5_g31_o6));
`endif
  wire u_p5_g32_o5, u_p5_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha11b6d171aa41068)) u_p5_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g32_o5), .O6(u_p5_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'ha11b6d171aa41068)) u_p5_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g32_o5), .o6(u_p5_g32_o6));
`endif
  wire u_p5_g33_o5, u_p5_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he067a2881f985533)) u_p5_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g33_o5), .O6(u_p5_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'he067a2881f985533)) u_p5_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g33_o5), .o6(u_p5_g33_o6));
`endif
  wire u_p5_g34_o5, u_p5_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he100010000c728de)) u_p5_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g34_o5), .O6(u_p5_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'he100010000c728de)) u_p5_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g34_o5), .o6(u_p5_g34_o6));
`endif
  wire u_p5_g35_o5, u_p5_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha961667152940100)) u_p5_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g35_o5), .O6(u_p5_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'ha961667152940100)) u_p5_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g35_o5), .o6(u_p5_g35_o6));
`endif
  wire u_p5_g36_o5, u_p5_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0519e28300240948)) u_p5_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g36_o5), .O6(u_p5_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h0519e28300240948)) u_p5_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g36_o5), .o6(u_p5_g36_o6));
`endif
  wire u_p5_g37_o5, u_p5_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h004440810928800e)) u_p5_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g37_o5), .O6(u_p5_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h004440810928800e)) u_p5_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g37_o5), .o6(u_p5_g37_o6));
`endif
  wire u_p5_g38_o5, u_p5_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h210100340a442040)) u_p5_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g38_o5), .O6(u_p5_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h210100340a442040)) u_p5_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g38_o5), .o6(u_p5_g38_o6));
`endif
  wire u_p5_g39_o5, u_p5_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha900a24114100800)) u_p5_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g39_o5), .O6(u_p5_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'ha900a24114100800)) u_p5_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g39_o5), .o6(u_p5_g39_o6));
`endif
  wire u_p5_g40_o5, u_p5_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha51b124502e481a8)) u_p5_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g40_o5), .O6(u_p5_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'ha51b124502e481a8)) u_p5_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g40_o5), .o6(u_p5_g40_o6));
`endif
  wire u_p5_g41_o5, u_p5_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h409400810a69100c)) u_p5_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g41_o5), .O6(u_p5_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h409400810a69100c)) u_p5_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g41_o5), .o6(u_p5_g41_o6));
`endif
  wire u_p5_g42_o5, u_p5_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0d10890e820f0480)) u_p5_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g42_o5), .O6(u_p5_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h0d10890e820f0480)) u_p5_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g42_o5), .o6(u_p5_g42_o6));
`endif
  wire u_p5_g43_o5, u_p5_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20734202860ca5e0)) u_p5_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g43_o5), .O6(u_p5_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'h20734202860ca5e0)) u_p5_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g43_o5), .o6(u_p5_g43_o6));
`endif
  wire u_p5_g44_o5, u_p5_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha01004045c444018)) u_p5_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g44_o5), .O6(u_p5_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'ha01004045c444018)) u_p5_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g44_o5), .o6(u_p5_g44_o6));
`endif
  wire u_p5_g45_o5, u_p5_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4c18aa2000e04482)) u_p5_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g45_o5), .O6(u_p5_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h4c18aa2000e04482)) u_p5_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g45_o5), .o6(u_p5_g45_o6));
`endif
  wire u_p5_g46_o5, u_p5_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h32a4bba209100004)) u_p5_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g46_o5), .O6(u_p5_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'h32a4bba209100004)) u_p5_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g46_o5), .o6(u_p5_g46_o6));
`endif
  wire u_p5_g47_o5, u_p5_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02a4482905021050)) u_p5_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g47_o5), .O6(u_p5_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h02a4482905021050)) u_p5_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g47_o5), .o6(u_p5_g47_o6));
`endif
  wire u_p5_g48_o5, u_p5_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0088384524660332)) u_p5_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g48_o5), .O6(u_p5_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h0088384524660332)) u_p5_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g48_o5), .o6(u_p5_g48_o6));
`endif
  wire u_p5_g49_o5, u_p5_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1d004c2800f3b243)) u_p5_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g49_o5), .O6(u_p5_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'h1d004c2800f3b243)) u_p5_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g49_o5), .o6(u_p5_g49_o6));
`endif
  wire u_p5_g50_o5, u_p5_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1220601ee50413a1)) u_p5_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g50_o5), .O6(u_p5_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h1220601ee50413a1)) u_p5_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g50_o5), .o6(u_p5_g50_o6));
`endif
  wire u_p5_g51_o5, u_p5_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h600525e20e209a10)) u_p5_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g51_o5), .O6(u_p5_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'h600525e20e209a10)) u_p5_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g51_o5), .o6(u_p5_g51_o6));
`endif
  wire u_p5_g52_o5, u_p5_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0344210214131231)) u_p5_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g52_o5), .O6(u_p5_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h0344210214131231)) u_p5_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g52_o5), .o6(u_p5_g52_o6));
`endif
  wire u_p5_g53_o5, u_p5_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0006289058289006)) u_p5_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g53_o5), .O6(u_p5_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h0006289058289006)) u_p5_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g53_o5), .o6(u_p5_g53_o6));
`endif
  wire u_p5_g54_o5, u_p5_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h103a00900800b408)) u_p5_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g54_o5), .O6(u_p5_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h103a00900800b408)) u_p5_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g54_o5), .o6(u_p5_g54_o6));
`endif
  wire u_p5_g55_o5, u_p5_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1010911f64a04440)) u_p5_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g55_o5), .O6(u_p5_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h1010911f64a04440)) u_p5_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g55_o5), .o6(u_p5_g55_o6));
`endif
  wire u_p5_g56_o5, u_p5_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8407423c7bf82d82)) u_p5_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g56_o5), .O6(u_p5_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'h8407423c7bf82d82)) u_p5_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g56_o5), .o6(u_p5_g56_o6));
`endif
  wire u_p5_g57_o5, u_p5_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7c90a24701204d38)) u_p5_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g57_o5), .O6(u_p5_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'h7c90a24701204d38)) u_p5_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g57_o5), .o6(u_p5_g57_o6));
`endif
  wire u_p5_g58_o5, u_p5_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8d003b2132aec498)) u_p5_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g58_o5), .O6(u_p5_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h8d003b2132aec498)) u_p5_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g58_o5), .o6(u_p5_g58_o6));
`endif
  wire u_p5_g59_o5, u_p5_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h64aa64001a559bfe)) u_p5_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g59_o5), .O6(u_p5_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'h64aa64001a559bfe)) u_p5_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g59_o5), .o6(u_p5_g59_o6));
`endif
  wire u_p5_g60_o5, u_p5_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6b5ce18000031435)) u_p5_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g60_o5), .O6(u_p5_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h6b5ce18000031435)) u_p5_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g60_o5), .o6(u_p5_g60_o6));
`endif
  wire u_p5_g61_o5, u_p5_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h200348185c089026)) u_p5_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g61_o5), .O6(u_p5_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h200348185c089026)) u_p5_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g61_o5), .o6(u_p5_g61_o6));
`endif
  wire u_p5_g62_o5, u_p5_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h719e41908800b60f)) u_p5_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g62_o5), .O6(u_p5_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h719e41908800b60f)) u_p5_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g62_o5), .o6(u_p5_g62_o6));
`endif
  wire u_p5_g63_o5, u_p5_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9a540bb724a34440)) u_p5_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g63_o5), .O6(u_p5_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h9a540bb724a34440)) u_p5_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g63_o5), .o6(u_p5_g63_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0022008180998004)) u_p6_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g4_o5), .O6(u_p6_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0022008180998004)) u_p6_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g4_o5), .o6(u_p6_g4_o6));
`endif
  wire u_p6_g5_o5, u_p6_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc0c0a90020004411)) u_p6_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g5_o5), .O6(u_p6_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hc0c0a90020004411)) u_p6_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g5_o5), .o6(u_p6_g5_o6));
`endif
  wire u_p6_g6_o5, u_p6_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2d1031a210e1c804)) u_p6_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g6_o5), .O6(u_p6_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h2d1031a210e1c804)) u_p6_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g6_o5), .o6(u_p6_g6_o6));
`endif
  wire u_p6_g7_o5, u_p6_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2e04c05050193121)) u_p6_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g7_o5), .O6(u_p6_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h2e04c05050193121)) u_p6_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g7_o5), .o6(u_p6_g7_o6));
`endif
  wire u_p6_g8_o5, u_p6_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h140b34936b744328)) u_p6_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g8_o5), .O6(u_p6_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'h140b34936b744328)) u_p6_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g8_o5), .o6(u_p6_g8_o6));
`endif
  wire u_p6_g9_o5, u_p6_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4a10bbb085a0404b)) u_p6_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g9_o5), .O6(u_p6_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'h4a10bbb085a0404b)) u_p6_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g9_o5), .o6(u_p6_g9_o6));
`endif
  wire u_p6_g10_o5, u_p6_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h213430214ac34e42)) u_p6_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g10_o5), .O6(u_p6_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h213430214ac34e42)) u_p6_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g10_o5), .o6(u_p6_g10_o6));
`endif
  wire u_p6_g11_o5, u_p6_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h22c83ce841328306)) u_p6_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g11_o5), .O6(u_p6_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h22c83ce841328306)) u_p6_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g11_o5), .o6(u_p6_g11_o6));
`endif
  wire u_p6_g12_o5, u_p6_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h606043811009a012)) u_p6_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g12_o5), .O6(u_p6_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'h606043811009a012)) u_p6_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g12_o5), .o6(u_p6_g12_o6));
`endif
  wire u_p6_g13_o5, u_p6_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc482c840382114b8)) u_p6_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g13_o5), .O6(u_p6_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'hc482c840382114b8)) u_p6_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g13_o5), .o6(u_p6_g13_o6));
`endif
  wire u_p6_g14_o5, u_p6_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h23907df248658005)) u_p6_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g14_o5), .O6(u_p6_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h23907df248658005)) u_p6_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g14_o5), .o6(u_p6_g14_o6));
`endif
  wire u_p6_g15_o5, u_p6_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2c04c05452b83028)) u_p6_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g15_o5), .O6(u_p6_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h2c04c05452b83028)) u_p6_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g15_o5), .o6(u_p6_g15_o6));
`endif
  wire u_p6_g16_o5, u_p6_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6b80b30284470cdd)) u_p6_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g16_o5), .O6(u_p6_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h6b80b30284470cdd)) u_p6_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g16_o5), .o6(u_p6_g16_o6));
`endif
  wire u_p6_g17_o5, u_p6_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h25022b3bd0e1c400)) u_p6_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g17_o5), .O6(u_p6_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h25022b3bd0e1c400)) u_p6_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g17_o5), .o6(u_p6_g17_o6));
`endif
  wire u_p6_g18_o5, u_p6_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3cfe09d801006602)) u_p6_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g18_o5), .O6(u_p6_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'h3cfe09d801006602)) u_p6_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g18_o5), .o6(u_p6_g18_o6));
`endif
  wire u_p6_g19_o5, u_p6_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12536888ed881452)) u_p6_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g19_o5), .O6(u_p6_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h12536888ed881452)) u_p6_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g19_o5), .o6(u_p6_g19_o6));
`endif
  wire u_p6_g20_o5, u_p6_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8c44005822203385)) u_p6_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g20_o5), .O6(u_p6_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'h8c44005822203385)) u_p6_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g20_o5), .o6(u_p6_g20_o6));
`endif
  wire u_p6_g21_o5, u_p6_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h000124b041001809)) u_p6_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g21_o5), .O6(u_p6_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h000124b041001809)) u_p6_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g21_o5), .o6(u_p6_g21_o6));
`endif
  wire u_p6_g22_o5, u_p6_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h000107013c1e6088)) u_p6_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g22_o5), .O6(u_p6_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h000107013c1e6088)) u_p6_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g22_o5), .o6(u_p6_g22_o6));
`endif
  wire u_p6_g23_o5, u_p6_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h05003802205040a8)) u_p6_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g23_o5), .O6(u_p6_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h05003802205040a8)) u_p6_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g23_o5), .o6(u_p6_g23_o6));
`endif
  wire u_p6_g24_o5, u_p6_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0610912019e26e17)) u_p6_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g24_o5), .O6(u_p6_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'h0610912019e26e17)) u_p6_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g24_o5), .o6(u_p6_g24_o6));
`endif
  wire u_p6_g25_o5, u_p6_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h06708725e00410c0)) u_p6_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g25_o5), .O6(u_p6_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h06708725e00410c0)) u_p6_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g25_o5), .o6(u_p6_g25_o6));
`endif
  wire u_p6_g26_o5, u_p6_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h209e0a19c32061c4)) u_p6_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g26_o5), .O6(u_p6_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'h209e0a19c32061c4)) u_p6_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g26_o5), .o6(u_p6_g26_o6));
`endif
  wire u_p6_g27_o5, u_p6_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h72848a08817865d5)) u_p6_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g27_o5), .O6(u_p6_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h72848a08817865d5)) u_p6_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g27_o5), .o6(u_p6_g27_o6));
`endif
  wire u_p6_g28_o5, u_p6_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha410116103646c92)) u_p6_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g28_o5), .O6(u_p6_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'ha410116103646c92)) u_p6_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g28_o5), .o6(u_p6_g28_o6));
`endif
  wire u_p6_g29_o5, u_p6_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb434c4040b080088)) u_p6_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g29_o5), .O6(u_p6_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'hb434c4040b080088)) u_p6_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g29_o5), .o6(u_p6_g29_o6));
`endif
  wire u_p6_g30_o5, u_p6_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h08908b02506200d0)) u_p6_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g30_o5), .O6(u_p6_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h08908b02506200d0)) u_p6_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g30_o5), .o6(u_p6_g30_o6));
`endif
  wire u_p6_g31_o5, u_p6_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h08228206104430d8)) u_p6_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g31_o5), .O6(u_p6_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h08228206104430d8)) u_p6_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g31_o5), .o6(u_p6_g31_o6));
`endif
  wire u_p6_g32_o5, u_p6_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h08209868a51a6797)) u_p6_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g32_o5), .O6(u_p6_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'h08209868a51a6797)) u_p6_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g32_o5), .o6(u_p6_g32_o6));
`endif
  wire u_p6_g33_o5, u_p6_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3d98453b80458280)) u_p6_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g33_o5), .O6(u_p6_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'h3d98453b80458280)) u_p6_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g33_o5), .o6(u_p6_g33_o6));
`endif
  wire u_p6_g34_o5, u_p6_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h18c720e4e1008100)) u_p6_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g34_o5), .O6(u_p6_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'h18c720e4e1008100)) u_p6_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g34_o5), .o6(u_p6_g34_o6));
`endif
  wire u_p6_g35_o5, u_p6_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12960102ac686e61)) u_p6_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g35_o5), .O6(u_p6_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'h12960102ac686e61)) u_p6_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g35_o5), .o6(u_p6_g35_o6));
`endif
  wire u_p6_g36_o5, u_p6_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8513231610241828)) u_p6_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g36_o5), .O6(u_p6_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h8513231610241828)) u_p6_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g36_o5), .o6(u_p6_g36_o6));
`endif
  wire u_p6_g37_o5, u_p6_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4004aaa010a0410e)) u_p6_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g37_o5), .O6(u_p6_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h4004aaa010a0410e)) u_p6_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g37_o5), .o6(u_p6_g37_o6));
`endif
  wire u_p6_g38_o5, u_p6_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb120832008962448)) u_p6_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g38_o5), .O6(u_p6_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'hb120832008962448)) u_p6_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g38_o5), .o6(u_p6_g38_o6));
`endif
  wire u_p6_g39_o5, u_p6_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha225020140129000)) u_p6_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g39_o5), .O6(u_p6_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'ha225020140129000)) u_p6_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g39_o5), .o6(u_p6_g39_o6));
`endif
  wire u_p6_g40_o5, u_p6_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00913332a0428840)) u_p6_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g40_o5), .O6(u_p6_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h00913332a0428840)) u_p6_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g40_o5), .o6(u_p6_g40_o6));
`endif
  wire u_p6_g41_o5, u_p6_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h52f010900c0d2048)) u_p6_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g41_o5), .O6(u_p6_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h52f010900c0d2048)) u_p6_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g41_o5), .o6(u_p6_g41_o6));
`endif
  wire u_p6_g42_o5, u_p6_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h251700888800b363)) u_p6_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g42_o5), .O6(u_p6_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h251700888800b363)) u_p6_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g42_o5), .o6(u_p6_g42_o6));
`endif
  wire u_p6_g43_o5, u_p6_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5a05106000320016)) u_p6_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g43_o5), .O6(u_p6_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'h5a05106000320016)) u_p6_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g43_o5), .o6(u_p6_g43_o6));
`endif
  wire u_p6_g44_o5, u_p6_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0612449f18e01800)) u_p6_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g44_o5), .O6(u_p6_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h0612449f18e01800)) u_p6_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g44_o5), .o6(u_p6_g44_o6));
`endif
  wire u_p6_g45_o5, u_p6_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc0d592000d0a653b)) u_p6_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g45_o5), .O6(u_p6_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'hc0d592000d0a653b)) u_p6_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g45_o5), .o6(u_p6_g45_o6));
`endif
  wire u_p6_g46_o5, u_p6_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha108160008e760c0)) u_p6_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g46_o5), .O6(u_p6_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'ha108160008e760c0)) u_p6_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g46_o5), .o6(u_p6_g46_o6));
`endif
  wire u_p6_g47_o5, u_p6_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha968167012108106)) u_p6_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g47_o5), .O6(u_p6_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'ha968167012108106)) u_p6_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g47_o5), .o6(u_p6_g47_o6));
`endif
  wire u_p6_g48_o5, u_p6_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7778e48280010035)) u_p6_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g48_o5), .O6(u_p6_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h7778e48280010035)) u_p6_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g48_o5), .o6(u_p6_g48_o6));
`endif
  wire u_p6_g49_o5, u_p6_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h82805b0c2d0c2443)) u_p6_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g49_o5), .O6(u_p6_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'h82805b0c2d0c2443)) u_p6_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g49_o5), .o6(u_p6_g49_o6));
`endif
  wire u_p6_g50_o5, u_p6_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h601f548182608156)) u_p6_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g50_o5), .O6(u_p6_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h601f548182608156)) u_p6_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g50_o5), .o6(u_p6_g50_o6));
`endif
  wire u_p6_g51_o5, u_p6_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0e0d926c51926001)) u_p6_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g51_o5), .O6(u_p6_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'h0e0d926c51926001)) u_p6_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g51_o5), .o6(u_p6_g51_o6));
`endif
  wire u_p6_g52_o5, u_p6_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h41dce08e80220430)) u_p6_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g52_o5), .O6(u_p6_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h41dce08e80220430)) u_p6_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g52_o5), .o6(u_p6_g52_o6));
`endif
  wire u_p6_g53_o5, u_p6_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0041419848a0b046)) u_p6_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g53_o5), .O6(u_p6_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h0041419848a0b046)) u_p6_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g53_o5), .o6(u_p6_g53_o6));
`endif
  wire u_p6_g54_o5, u_p6_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h60aa40100840b006)) u_p6_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g54_o5), .O6(u_p6_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h60aa40100840b006)) u_p6_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g54_o5), .o6(u_p6_g54_o6));
`endif
  wire u_p6_g55_o5, u_p6_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0200a82621a20400)) u_p6_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g55_o5), .O6(u_p6_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h0200a82621a20400)) u_p6_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g55_o5), .o6(u_p6_g55_o6));
`endif
  wire u_p6_g56_o5, u_p6_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h840312347bf4a982)) u_p6_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g56_o5), .O6(u_p6_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'h840312347bf4a982)) u_p6_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g56_o5), .o6(u_p6_g56_o6));
`endif
  wire u_p6_g57_o5, u_p6_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4c1cb34601004839)) u_p6_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g57_o5), .O6(u_p6_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'h4c1cb34601004839)) u_p6_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g57_o5), .o6(u_p6_g57_o6));
`endif
  wire u_p6_g58_o5, u_p6_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8d00330332bf40d8)) u_p6_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g58_o5), .O6(u_p6_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h8d00330332bf40d8)) u_p6_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g58_o5), .o6(u_p6_g58_o6));
`endif
  wire u_p6_g59_o5, u_p6_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h65aa440012559ba7)) u_p6_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g59_o5), .O6(u_p6_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'h65aa440012559ba7)) u_p6_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g59_o5), .o6(u_p6_g59_o6));
`endif
  wire u_p6_g60_o5, u_p6_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10d4250244220270)) u_p6_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g60_o5), .O6(u_p6_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h10d4250244220270)) u_p6_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g60_o5), .o6(u_p6_g60_o6));
`endif
  wire u_p6_g61_o5, u_p6_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h394129b082b8d246)) u_p6_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g61_o5), .O6(u_p6_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h394129b082b8d246)) u_p6_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g61_o5), .o6(u_p6_g61_o6));
`endif
  wire u_p6_g62_o5, u_p6_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h13a800564c05fd80)) u_p6_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g62_o5), .O6(u_p6_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h13a800564c05fd80)) u_p6_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g62_o5), .o6(u_p6_g62_o6));
`endif
  wire u_p6_g63_o5, u_p6_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h930431ac2c200202)) u_p6_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g63_o5), .O6(u_p6_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h930431ac2c200202)) u_p6_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g63_o5), .o6(u_p6_g63_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h094eec4860901320)) u_p7_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g4_o5), .O6(u_p7_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h094eec4860901320)) u_p7_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g4_o5), .o6(u_p7_g4_o6));
`endif
  wire u_p7_g5_o5, u_p7_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20144a8003489150)) u_p7_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g5_o5), .O6(u_p7_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h20144a8003489150)) u_p7_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g5_o5), .o6(u_p7_g5_o6));
`endif
  wire u_p7_g6_o5, u_p7_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h000105250a8ee84a)) u_p7_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g6_o5), .O6(u_p7_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h000105250a8ee84a)) u_p7_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g6_o5), .o6(u_p7_g6_o6));
`endif
  wire u_p7_g7_o5, u_p7_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h09a02107360706e0)) u_p7_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g7_o5), .O6(u_p7_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h09a02107360706e0)) u_p7_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g7_o5), .o6(u_p7_g7_o6));
`endif
  wire u_p7_g8_o5, u_p7_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h004b8458f2247100)) u_p7_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g8_o5), .O6(u_p7_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'h004b8458f2247100)) u_p7_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g8_o5), .o6(u_p7_g8_o6));
`endif
  wire u_p7_g9_o5, u_p7_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0b00140ee0de0810)) u_p7_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g9_o5), .O6(u_p7_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'h0b00140ee0de0810)) u_p7_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g9_o5), .o6(u_p7_g9_o6));
`endif
  wire u_p7_g10_o5, u_p7_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5a61e00d259e1130)) u_p7_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g10_o5), .O6(u_p7_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h5a61e00d259e1130)) u_p7_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g10_o5), .o6(u_p7_g10_o6));
`endif
  wire u_p7_g11_o5, u_p7_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd10905c00a26520c)) u_p7_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g11_o5), .O6(u_p7_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'hd10905c00a26520c)) u_p7_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g11_o5), .o6(u_p7_g11_o6));
`endif
  wire u_p7_g12_o5, u_p7_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h24020a01139ce48a)) u_p7_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g12_o5), .O6(u_p7_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'h24020a01139ce48a)) u_p7_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g12_o5), .o6(u_p7_g12_o6));
`endif
  wire u_p7_g13_o5, u_p7_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4570a24012004009)) u_p7_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g13_o5), .O6(u_p7_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h4570a24012004009)) u_p7_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g13_o5), .o6(u_p7_g13_o6));
`endif
  wire u_p7_g14_o5, u_p7_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8c1011220223cc04)) u_p7_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g14_o5), .O6(u_p7_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h8c1011220223cc04)) u_p7_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g14_o5), .o6(u_p7_g14_o6));
`endif
  wire u_p7_g15_o5, u_p7_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a054018505ab124)) u_p7_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g15_o5), .O6(u_p7_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a054018505ab124)) u_p7_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g15_o5), .o6(u_p7_g15_o6));
`endif
  wire u_p7_g16_o5, u_p7_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h09440e02001210b0)) u_p7_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g16_o5), .O6(u_p7_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h09440e02001210b0)) u_p7_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g16_o5), .o6(u_p7_g16_o6));
`endif
  wire u_p7_g17_o5, u_p7_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he00b405010209b2f)) u_p7_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g17_o5), .O6(u_p7_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'he00b405010209b2f)) u_p7_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g17_o5), .o6(u_p7_g17_o6));
`endif
  wire u_p7_g18_o5, u_p7_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc02044042c142821)) u_p7_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g18_o5), .O6(u_p7_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'hc02044042c142821)) u_p7_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g18_o5), .o6(u_p7_g18_o6));
`endif
  wire u_p7_g19_o5, u_p7_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8141331500800808)) u_p7_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g19_o5), .O6(u_p7_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h8141331500800808)) u_p7_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g19_o5), .o6(u_p7_g19_o6));
`endif
  wire u_p7_g20_o5, u_p7_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h19450a4a42000005)) u_p7_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g20_o5), .O6(u_p7_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'h19450a4a42000005)) u_p7_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g20_o5), .o6(u_p7_g20_o6));
`endif
  wire u_p7_g21_o5, u_p7_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h649160900b288a0d)) u_p7_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g21_o5), .O6(u_p7_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h649160900b288a0d)) u_p7_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g21_o5), .o6(u_p7_g21_o6));
`endif
  wire u_p7_g22_o5, u_p7_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h410180062ed01a11)) u_p7_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g22_o5), .O6(u_p7_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h410180062ed01a11)) u_p7_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g22_o5), .o6(u_p7_g22_o6));
`endif
  wire u_p7_g23_o5, u_p7_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h88412211408ac488)) u_p7_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g23_o5), .O6(u_p7_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h88412211408ac488)) u_p7_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g23_o5), .o6(u_p7_g23_o6));
`endif
  wire u_p7_g24_o5, u_p7_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h194f4e1c629010e1)) u_p7_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g24_o5), .O6(u_p7_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'h194f4e1c629010e1)) u_p7_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g24_o5), .o6(u_p7_g24_o6));
`endif
  wire u_p7_g25_o5, u_p7_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf80960c007500f2f)) u_p7_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g25_o5), .O6(u_p7_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'hf80960c007500f2f)) u_p7_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g25_o5), .o6(u_p7_g25_o6));
`endif
  wire u_p7_g26_o5, u_p7_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc10104043cfe09fb)) u_p7_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g26_o5), .O6(u_p7_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'hc10104043cfe09fb)) u_p7_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g26_o5), .o6(u_p7_g26_o6));
`endif
  wire u_p7_g27_o5, u_p7_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8d7835776207c808)) u_p7_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g27_o5), .O6(u_p7_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h8d7835776207c808)) u_p7_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g27_o5), .o6(u_p7_g27_o6));
`endif
  wire u_p7_g28_o5, u_p7_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h66900300882838da)) u_p7_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g28_o5), .O6(u_p7_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'h66900300882838da)) u_p7_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g28_o5), .o6(u_p7_g28_o6));
`endif
  wire u_p7_g29_o5, u_p7_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h902c8b0c200020b2)) u_p7_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g29_o5), .O6(u_p7_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'h902c8b0c200020b2)) u_p7_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g29_o5), .o6(u_p7_g29_o6));
`endif
  wire u_p7_g30_o5, u_p7_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4c0c0a8881200446)) u_p7_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g30_o5), .O6(u_p7_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h4c0c0a8881200446)) u_p7_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g30_o5), .o6(u_p7_g30_o6));
`endif
  wire u_p7_g31_o5, u_p7_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6633c02a00083051)) u_p7_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g31_o5), .O6(u_p7_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h6633c02a00083051)) u_p7_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g31_o5), .o6(u_p7_g31_o6));
`endif
  wire u_p7_g32_o5, u_p7_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he943ee5712241028)) u_p7_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g32_o5), .O6(u_p7_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'he943ee5712241028)) u_p7_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g32_o5), .o6(u_p7_g32_o6));
`endif
  wire u_p7_g33_o5, u_p7_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h61052ae012f0511f)) u_p7_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g33_o5), .O6(u_p7_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'h61052ae012f0511f)) u_p7_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g33_o5), .o6(u_p7_g33_o6));
`endif
  wire u_p7_g34_o5, u_p7_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc028912620072898)) u_p7_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g34_o5), .O6(u_p7_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'hc028912620072898)) u_p7_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g34_o5), .o6(u_p7_g34_o6));
`endif
  wire u_p7_g35_o5, u_p7_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8061620f5c1c9120)) u_p7_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g35_o5), .O6(u_p7_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'h8061620f5c1c9120)) u_p7_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g35_o5), .o6(u_p7_g35_o6));
`endif
  wire u_p7_g36_o5, u_p7_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha411259610641840)) u_p7_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g36_o5), .O6(u_p7_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'ha411259610641840)) u_p7_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g36_o5), .o6(u_p7_g36_o6));
`endif
  wire u_p7_g37_o5, u_p7_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4044828009885512)) u_p7_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g37_o5), .O6(u_p7_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h4044828009885512)) u_p7_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g37_o5), .o6(u_p7_g37_o6));
`endif
  wire u_p7_g38_o5, u_p7_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9000062300856044)) u_p7_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g38_o5), .O6(u_p7_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h9000062300856044)) u_p7_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g38_o5), .o6(u_p7_g38_o6));
`endif
  wire u_p7_g39_o5, u_p7_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h892866a900061102)) u_p7_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g39_o5), .O6(u_p7_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'h892866a900061102)) u_p7_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g39_o5), .o6(u_p7_g39_o6));
`endif
  wire u_p7_g40_o5, u_p7_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02201860251a2515)) u_p7_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g40_o5), .O6(u_p7_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h02201860251a2515)) u_p7_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g40_o5), .o6(u_p7_g40_o6));
`endif
  wire u_p7_g41_o5, u_p7_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1c98550280650288)) u_p7_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g41_o5), .O6(u_p7_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h1c98550280650288)) u_p7_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g41_o5), .o6(u_p7_g41_o6));
`endif
  wire u_p7_g42_o5, u_p7_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h084728d891008101)) u_p7_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g42_o5), .O6(u_p7_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h084728d891008101)) u_p7_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g42_o5), .o6(u_p7_g42_o6));
`endif
  wire u_p7_g43_o5, u_p7_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1404010281483430)) u_p7_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g43_o5), .O6(u_p7_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'h1404010281483430)) u_p7_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g43_o5), .o6(u_p7_g43_o6));
`endif
  wire u_p7_g44_o5, u_p7_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h48c01a40251e4591)) u_p7_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g44_o5), .O6(u_p7_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h48c01a40251e4591)) u_p7_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g44_o5), .o6(u_p7_g44_o6));
`endif
  wire u_p7_g45_o5, u_p7_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4d14485380608204)) u_p7_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g45_o5), .O6(u_p7_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h4d14485380608204)) u_p7_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g45_o5), .o6(u_p7_g45_o6));
`endif
  wire u_p7_g46_o5, u_p7_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0120a8c6400e0211)) u_p7_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g46_o5), .O6(u_p7_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'h0120a8c6400e0211)) u_p7_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g46_o5), .o6(u_p7_g46_o6));
`endif
  wire u_p7_g47_o5, u_p7_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10914106cc08b6f0)) u_p7_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g47_o5), .O6(u_p7_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h10914106cc08b6f0)) u_p7_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g47_o5), .o6(u_p7_g47_o6));
`endif
  wire u_p7_g48_o5, u_p7_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4b48e08b84031234)) u_p7_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g48_o5), .O6(u_p7_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h4b48e08b84031234)) u_p7_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g48_o5), .o6(u_p7_g48_o6));
`endif
  wire u_p7_g49_o5, u_p7_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00524c101ca9b007)) u_p7_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g49_o5), .O6(u_p7_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'h00524c101ca9b007)) u_p7_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g49_o5), .o6(u_p7_g49_o6));
`endif
  wire u_p7_g50_o5, u_p7_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h75be40908a40bb07)) u_p7_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g50_o5), .O6(u_p7_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h75be40908a40bb07)) u_p7_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g50_o5), .o6(u_p7_g50_o6));
`endif
  wire u_p7_g51_o5, u_p7_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a45997c45aa4480)) u_p7_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g51_o5), .O6(u_p7_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a45997c45aa4480)) u_p7_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g51_o5), .o6(u_p7_g51_o6));
`endif
  wire u_p7_g52_o5, u_p7_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4800f88001900722)) u_p7_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g52_o5), .O6(u_p7_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h4800f88001900722)) u_p7_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g52_o5), .o6(u_p7_g52_o6));
`endif
  wire u_p7_g53_o5, u_p7_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h86b04f02684530b1)) u_p7_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g53_o5), .O6(u_p7_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h86b04f02684530b1)) u_p7_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g53_o5), .o6(u_p7_g53_o6));
`endif
  wire u_p7_g54_o5, u_p7_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0014208093208217)) u_p7_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g54_o5), .O6(u_p7_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h0014208093208217)) u_p7_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g54_o5), .o6(u_p7_g54_o6));
`endif
  wire u_p7_g55_o5, u_p7_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2a440140018a84a1)) u_p7_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g55_o5), .O6(u_p7_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h2a440140018a84a1)) u_p7_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g55_o5), .o6(u_p7_g55_o6));
`endif
  wire u_p7_g56_o5, u_p7_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00f002504c0ee00f)) u_p7_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g56_o5), .O6(u_p7_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'h00f002504c0ee00f)) u_p7_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g56_o5), .o6(u_p7_g56_o6));
`endif
  wire u_p7_g57_o5, u_p7_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h182814442452089a)) u_p7_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g57_o5), .O6(u_p7_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'h182814442452089a)) u_p7_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g57_o5), .o6(u_p7_g57_o6));
`endif
  wire u_p7_g58_o5, u_p7_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hda48960904100030)) u_p7_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g58_o5), .O6(u_p7_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'hda48960904100030)) u_p7_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g58_o5), .o6(u_p7_g58_o6));
`endif
  wire u_p7_g59_o5, u_p7_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h45a1012400442091)) u_p7_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g59_o5), .O6(u_p7_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'h45a1012400442091)) u_p7_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g59_o5), .o6(u_p7_g59_o6));
`endif
  wire u_p7_g60_o5, u_p7_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0023123048d42182)) u_p7_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g60_o5), .O6(u_p7_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h0023123048d42182)) u_p7_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g60_o5), .o6(u_p7_g60_o6));
`endif
  wire u_p7_g61_o5, u_p7_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0828b02221020899)) u_p7_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g61_o5), .O6(u_p7_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h0828b02221020899)) u_p7_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g61_o5), .o6(u_p7_g61_o6));
`endif
  wire u_p7_g62_o5, u_p7_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0b403a07402a4030)) u_p7_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g62_o5), .O6(u_p7_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h0b403a07402a4030)) u_p7_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g62_o5), .o6(u_p7_g62_o6));
`endif
  wire u_p7_g63_o5, u_p7_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h602004400a18b89f)) u_p7_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g63_o5), .O6(u_p7_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h602004400a18b89f)) u_p7_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g63_o5), .o6(u_p7_g63_o6));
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
