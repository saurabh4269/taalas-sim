`default_nettype none
// INIT-P aligned storage: 512 projected LUT6_2 leaves, P=8, Dw=2048.
(* keep_hierarchy = "yes" *)
module weight_init_p_read_p #(
  parameter int P = 1,
  parameter int N_TRITS = 16384,
  parameter int ADDR_W = 11
) (
  input  wire             clk,
  input  wire             advance,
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
  (* keep *) LUT6_2 #(.INIT(64'h1691a3a0e96e5c1f)) u_p0_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g0_o5), .O6(u_p0_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h1691a3a0e96e5c1f)) u_p0_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g0_o5), .o6(u_p0_g0_o6));
`endif
  wire u_p0_g1_o5, u_p0_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5fe09725800f60da)) u_p0_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g1_o5), .O6(u_p0_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h5fe09725800f60da)) u_p0_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g1_o5), .o6(u_p0_g1_o6));
`endif
  wire u_p0_g2_o5, u_p0_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hbd990a184260b546)) u_p0_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g2_o5), .O6(u_p0_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'hbd990a184260b546)) u_p0_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g2_o5), .o6(u_p0_g2_o6));
`endif
  wire u_p0_g3_o5, u_p0_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h76a68829015977d6)) u_p0_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g3_o5), .O6(u_p0_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h76a68829015977d6)) u_p0_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g3_o5), .o6(u_p0_g3_o6));
`endif
  wire u_p0_g4_o5, u_p0_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h227af508d5800270)) u_p0_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g4_o5), .O6(u_p0_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h227af508d5800270)) u_p0_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g4_o5), .o6(u_p0_g4_o6));
`endif
  wire u_p0_g5_o5, u_p0_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd5d4500502292ad8)) u_p0_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g5_o5), .O6(u_p0_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hd5d4500502292ad8)) u_p0_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g5_o5), .o6(u_p0_g5_o6));
`endif
  wire u_p0_g6_o5, u_p0_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h314d41abc6a00a44)) u_p0_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g6_o5), .O6(u_p0_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h314d41abc6a00a44)) u_p0_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g6_o5), .o6(u_p0_g6_o6));
`endif
  wire u_p0_g7_o5, u_p0_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8508b04b28774a84)) u_p0_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g7_o5), .O6(u_p0_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h8508b04b28774a84)) u_p0_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g7_o5), .o6(u_p0_g7_o6));
`endif
  wire u_p0_g8_o5, u_p0_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h349300208b6ceccc)) u_p0_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g8_o5), .O6(u_p0_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'h349300208b6ceccc)) u_p0_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g8_o5), .o6(u_p0_g8_o6));
`endif
  wire u_p0_g9_o5, u_p0_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c608004a30f1868)) u_p0_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g9_o5), .O6(u_p0_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c608004a30f1868)) u_p0_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g9_o5), .o6(u_p0_g9_o6));
`endif
  wire u_p0_g10_o5, u_p0_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha8d08b19532234c4)) u_p0_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g10_o5), .O6(u_p0_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'ha8d08b19532234c4)) u_p0_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g10_o5), .o6(u_p0_g10_o6));
`endif
  wire u_p0_g11_o5, u_p0_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h27a24009d05d17d2)) u_p0_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g11_o5), .O6(u_p0_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h27a24009d05d17d2)) u_p0_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g11_o5), .o6(u_p0_g11_o6));
`endif
  wire u_p0_g12_o5, u_p0_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd44400600128f118)) u_p0_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g12_o5), .O6(u_p0_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'hd44400600128f118)) u_p0_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g12_o5), .o6(u_p0_g12_o6));
`endif
  wire u_p0_g13_o5, u_p0_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h09c8a1d096140a28)) u_p0_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g13_o5), .O6(u_p0_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h09c8a1d096140a28)) u_p0_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g13_o5), .o6(u_p0_g13_o6));
`endif
  wire u_p0_g14_o5, u_p0_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha28004e000049802)) u_p0_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g14_o5), .O6(u_p0_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'ha28004e000049802)) u_p0_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g14_o5), .o6(u_p0_g14_o6));
`endif
  wire u_p0_g15_o5, u_p0_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0281d046d4082b00)) u_p0_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g15_o5), .O6(u_p0_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h0281d046d4082b00)) u_p0_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g15_o5), .o6(u_p0_g15_o6));
`endif
  wire u_p0_g16_o5, u_p0_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h65ba709618440c69)) u_p0_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g16_o5), .O6(u_p0_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h65ba709618440c69)) u_p0_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g16_o5), .o6(u_p0_g16_o6));
`endif
  wire u_p0_g17_o5, u_p0_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02046220fd1b844e)) u_p0_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g17_o5), .O6(u_p0_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h02046220fd1b844e)) u_p0_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g17_o5), .o6(u_p0_g17_o6));
`endif
  wire u_p0_g18_o5, u_p0_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb437c1ba4a883a45)) u_p0_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g18_o5), .O6(u_p0_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'hb437c1ba4a883a45)) u_p0_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g18_o5), .o6(u_p0_g18_o6));
`endif
  wire u_p0_g19_o5, u_p0_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0b45a96ac03a4680)) u_p0_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g19_o5), .O6(u_p0_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h0b45a96ac03a4680)) u_p0_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g19_o5), .o6(u_p0_g19_o6));
`endif
  wire u_p0_g20_o5, u_p0_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb002408043a0183c)) u_p0_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g20_o5), .O6(u_p0_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'hb002408043a0183c)) u_p0_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g20_o5), .o6(u_p0_g20_o6));
`endif
  wire u_p0_g21_o5, u_p0_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6413a32089e45c1b)) u_p0_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g21_o5), .O6(u_p0_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h6413a32089e45c1b)) u_p0_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g21_o5), .o6(u_p0_g21_o6));
`endif
  wire u_p0_g22_o5, u_p0_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1e1c330400e140c8)) u_p0_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g22_o5), .O6(u_p0_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h1e1c330400e140c8)) u_p0_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g22_o5), .o6(u_p0_g22_o6));
`endif
  wire u_p0_g23_o5, u_p0_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h08dc1302d020ac61)) u_p0_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g23_o5), .O6(u_p0_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h08dc1302d020ac61)) u_p0_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g23_o5), .o6(u_p0_g23_o6));
`endif
  wire u_p0_g24_o5, u_p0_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2af8bbc2d407440d)) u_p0_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g24_o5), .O6(u_p0_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'h2af8bbc2d407440d)) u_p0_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g24_o5), .o6(u_p0_g24_o6));
`endif
  wire u_p0_g25_o5, u_p0_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h18052fb0e6da904f)) u_p0_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g25_o5), .O6(u_p0_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h18052fb0e6da904f)) u_p0_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g25_o5), .o6(u_p0_g25_o6));
`endif
  wire u_p0_g26_o5, u_p0_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h31b991988a046443)) u_p0_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g26_o5), .O6(u_p0_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'h31b991988a046443)) u_p0_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g26_o5), .o6(u_p0_g26_o6));
`endif
  wire u_p0_g27_o5, u_p0_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h32018a2a8c6654d4)) u_p0_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g27_o5), .O6(u_p0_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h32018a2a8c6654d4)) u_p0_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g27_o5), .o6(u_p0_g27_o6));
`endif
  wire u_p0_g28_o5, u_p0_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5142e244a03d1939)) u_p0_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g28_o5), .O6(u_p0_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'h5142e244a03d1939)) u_p0_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g28_o5), .o6(u_p0_g28_o6));
`endif
  wire u_p0_g29_o5, u_p0_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h06c06b00183d946c)) u_p0_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g29_o5), .O6(u_p0_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'h06c06b00183d946c)) u_p0_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g29_o5), .o6(u_p0_g29_o6));
`endif
  wire u_p0_g30_o5, u_p0_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h053e049082c18347)) u_p0_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g30_o5), .O6(u_p0_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h053e049082c18347)) u_p0_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g30_o5), .o6(u_p0_g30_o6));
`endif
  wire u_p0_g31_o5, u_p0_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2046a84981894690)) u_p0_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g31_o5), .O6(u_p0_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h2046a84981894690)) u_p0_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g31_o5), .o6(u_p0_g31_o6));
`endif
  wire u_p0_g32_o5, u_p0_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6d0ccd9810e31227)) u_p0_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g32_o5), .O6(u_p0_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'h6d0ccd9810e31227)) u_p0_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g32_o5), .o6(u_p0_g32_o6));
`endif
  wire u_p0_g33_o5, u_p0_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h34156c8c0bc00362)) u_p0_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g33_o5), .O6(u_p0_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'h34156c8c0bc00362)) u_p0_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g33_o5), .o6(u_p0_g33_o6));
`endif
  wire u_p0_g34_o5, u_p0_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10ab41448454b2b2)) u_p0_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g34_o5), .O6(u_p0_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'h10ab41448454b2b2)) u_p0_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g34_o5), .o6(u_p0_g34_o6));
`endif
  wire u_p0_g35_o5, u_p0_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd57804e72a866110)) u_p0_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g35_o5), .O6(u_p0_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'hd57804e72a866110)) u_p0_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g35_o5), .o6(u_p0_g35_o6));
`endif
  wire u_p0_g36_o5, u_p0_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4300029290100d0d)) u_p0_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g36_o5), .O6(u_p0_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h4300029290100d0d)) u_p0_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g36_o5), .o6(u_p0_g36_o6));
`endif
  wire u_p0_g37_o5, u_p0_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8280410079211080)) u_p0_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g37_o5), .O6(u_p0_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h8280410079211080)) u_p0_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g37_o5), .o6(u_p0_g37_o6));
`endif
  wire u_p0_g38_o5, u_p0_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h012221180a191447)) u_p0_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g38_o5), .O6(u_p0_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h012221180a191447)) u_p0_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g38_o5), .o6(u_p0_g38_o6));
`endif
  wire u_p0_g39_o5, u_p0_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hbd45210400a21411)) u_p0_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g39_o5), .O6(u_p0_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'hbd45210400a21411)) u_p0_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g39_o5), .o6(u_p0_g39_o6));
`endif
  wire u_p0_g40_o5, u_p0_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h84740d0d7189b2b2)) u_p0_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g40_o5), .O6(u_p0_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h84740d0d7189b2b2)) u_p0_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g40_o5), .o6(u_p0_g40_o6));
`endif
  wire u_p0_g41_o5, u_p0_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf34b00480494e7b3)) u_p0_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g41_o5), .O6(u_p0_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'hf34b00480494e7b3)) u_p0_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g41_o5), .o6(u_p0_g41_o6));
`endif
  wire u_p0_g42_o5, u_p0_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc28156622574a11c)) u_p0_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g42_o5), .O6(u_p0_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'hc28156622574a11c)) u_p0_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g42_o5), .o6(u_p0_g42_o6));
`endif
  wire u_p0_g43_o5, u_p0_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h883e149422412a28)) u_p0_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g43_o5), .O6(u_p0_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'h883e149422412a28)) u_p0_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g43_o5), .o6(u_p0_g43_o6));
`endif
  wire u_p0_g44_o5, u_p0_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h102ae08acd501040)) u_p0_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g44_o5), .O6(u_p0_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h102ae08acd501040)) u_p0_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g44_o5), .o6(u_p0_g44_o6));
`endif
  wire u_p0_g45_o5, u_p0_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc2040ae02ca96416)) u_p0_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g45_o5), .O6(u_p0_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'hc2040ae02ca96416)) u_p0_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g45_o5), .o6(u_p0_g45_o6));
`endif
  wire u_p0_g46_o5, u_p0_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb11253320a8c0cc0)) u_p0_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g46_o5), .O6(u_p0_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'hb11253320a8c0cc0)) u_p0_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g46_o5), .o6(u_p0_g46_o6));
`endif
  wire u_p0_g47_o5, u_p0_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8d0c294852f106a7)) u_p0_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g47_o5), .O6(u_p0_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h8d0c294852f106a7)) u_p0_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g47_o5), .o6(u_p0_g47_o6));
`endif
  wire u_p0_g48_o5, u_p0_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h64108301134a44f8)) u_p0_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g48_o5), .O6(u_p0_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h64108301134a44f8)) u_p0_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g48_o5), .o6(u_p0_g48_o6));
`endif
  wire u_p0_g49_o5, u_p0_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'habe2e2040419198a)) u_p0_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g49_o5), .O6(u_p0_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'habe2e2040419198a)) u_p0_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g49_o5), .o6(u_p0_g49_o6));
`endif
  wire u_p0_g50_o5, u_p0_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha6042ad409514021)) u_p0_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g50_o5), .O6(u_p0_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'ha6042ad409514021)) u_p0_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g50_o5), .o6(u_p0_g50_o6));
`endif
  wire u_p0_g51_o5, u_p0_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hbb3d63a244021059)) u_p0_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g51_o5), .O6(u_p0_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'hbb3d63a244021059)) u_p0_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g51_o5), .o6(u_p0_g51_o6));
`endif
  wire u_p0_g52_o5, u_p0_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h81024019483935c0)) u_p0_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g52_o5), .O6(u_p0_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h81024019483935c0)) u_p0_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g52_o5), .o6(u_p0_g52_o6));
`endif
  wire u_p0_g53_o5, u_p0_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h540ec2a009201900)) u_p0_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g53_o5), .O6(u_p0_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h540ec2a009201900)) u_p0_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g53_o5), .o6(u_p0_g53_o6));
`endif
  wire u_p0_g54_o5, u_p0_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8191d376504e0481)) u_p0_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g54_o5), .O6(u_p0_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h8191d376504e0481)) u_p0_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g54_o5), .o6(u_p0_g54_o6));
`endif
  wire u_p0_g55_o5, u_p0_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1800728a22118444)) u_p0_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g55_o5), .O6(u_p0_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h1800728a22118444)) u_p0_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g55_o5), .o6(u_p0_g55_o6));
`endif
  wire u_p0_g56_o5, u_p0_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h166e010cc8909873)) u_p0_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g56_o5), .O6(u_p0_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'h166e010cc8909873)) u_p0_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g56_o5), .o6(u_p0_g56_o6));
`endif
  wire u_p0_g57_o5, u_p0_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf352894c082566b1)) u_p0_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g57_o5), .O6(u_p0_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'hf352894c082566b1)) u_p0_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g57_o5), .o6(u_p0_g57_o6));
`endif
  wire u_p0_g58_o5, u_p0_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc10e56a136f1a95e)) u_p0_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g58_o5), .O6(u_p0_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'hc10e56a136f1a95e)) u_p0_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g58_o5), .o6(u_p0_g58_o6));
`endif
  wire u_p0_g59_o5, u_p0_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he818949413672a0b)) u_p0_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g59_o5), .O6(u_p0_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'he818949413672a0b)) u_p0_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g59_o5), .o6(u_p0_g59_o6));
`endif
  wire u_p0_g60_o5, u_p0_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6810600280091064)) u_p0_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g60_o5), .O6(u_p0_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h6810600280091064)) u_p0_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g60_o5), .o6(u_p0_g60_o6));
`endif
  wire u_p0_g61_o5, u_p0_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2024080207c8a6b0)) u_p0_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g61_o5), .O6(u_p0_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h2024080207c8a6b0)) u_p0_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g61_o5), .o6(u_p0_g61_o6));
`endif
  wire u_p0_g62_o5, u_p0_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h504c490101810492)) u_p0_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g62_o5), .O6(u_p0_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h504c490101810492)) u_p0_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g62_o5), .o6(u_p0_g62_o6));
`endif
  wire u_p0_g63_o5, u_p0_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb41f400402a09811)) u_p0_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g63_o5), .O6(u_p0_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'hb41f400402a09811)) u_p0_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g63_o5), .o6(u_p0_g63_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h9169781f06148160)) u_p1_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g0_o5), .O6(u_p1_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h9169781f06148160)) u_p1_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g0_o5), .o6(u_p1_g0_o6));
`endif
  wire u_p1_g1_o5, u_p1_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h810650802c608925)) u_p1_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g1_o5), .O6(u_p1_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h810650802c608925)) u_p1_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g1_o5), .o6(u_p1_g1_o6));
`endif
  wire u_p1_g2_o5, u_p1_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5222e5caac1c0a20)) u_p1_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g2_o5), .O6(u_p1_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h5222e5caac1c0a20)) u_p1_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g2_o5), .o6(u_p1_g2_o6));
`endif
  wire u_p1_g3_o5, u_p1_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h055026d2e2a68901)) u_p1_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g3_o5), .O6(u_p1_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h055026d2e2a68901)) u_p1_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g3_o5), .o6(u_p1_g3_o6));
`endif
  wire u_p1_g4_o5, u_p1_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1a400140208018bc)) u_p1_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g4_o5), .O6(u_p1_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h1a400140208018bc)) u_p1_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g4_o5), .o6(u_p1_g4_o6));
`endif
  wire u_p1_g5_o5, u_p1_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6fc92000001410c3)) u_p1_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g5_o5), .O6(u_p1_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h6fc92000001410c3)) u_p1_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g5_o5), .o6(u_p1_g5_o6));
`endif
  wire u_p1_g6_o5, u_p1_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h41200240a846a10b)) u_p1_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g6_o5), .O6(u_p1_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h41200240a846a10b)) u_p1_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g6_o5), .o6(u_p1_g6_o6));
`endif
  wire u_p1_g7_o5, u_p1_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h202411020d188088)) u_p1_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g7_o5), .O6(u_p1_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h202411020d188088)) u_p1_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g7_o5), .o6(u_p1_g7_o6));
`endif
  wire u_p1_g8_o5, u_p1_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1214a3e0ecc21c0b)) u_p1_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g8_o5), .O6(u_p1_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'h1214a3e0ecc21c0b)) u_p1_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g8_o5), .o6(u_p1_g8_o6));
`endif
  wire u_p1_g9_o5, u_p1_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h63511325048860da)) u_p1_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g9_o5), .O6(u_p1_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'h63511325048860da)) u_p1_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g9_o5), .o6(u_p1_g9_o6));
`endif
  wire u_p1_g10_o5, u_p1_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h751e02a00a40e15f)) u_p1_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g10_o5), .O6(u_p1_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h751e02a00a40e15f)) u_p1_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g10_o5), .o6(u_p1_g10_o6));
`endif
  wire u_p1_g11_o5, u_p1_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf2248929054376d4)) u_p1_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g11_o5), .O6(u_p1_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'hf2248929054376d4)) u_p1_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g11_o5), .o6(u_p1_g11_o6));
`endif
  wire u_p1_g12_o5, u_p1_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8b78f36250830405)) u_p1_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g12_o5), .O6(u_p1_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'h8b78f36250830405)) u_p1_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g12_o5), .o6(u_p1_g12_o6));
`endif
  wire u_p1_g13_o5, u_p1_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2124001842427882)) u_p1_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g13_o5), .O6(u_p1_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h2124001842427882)) u_p1_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g13_o5), .o6(u_p1_g13_o6));
`endif
  wire u_p1_g14_o5, u_p1_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3cc111a181164810)) u_p1_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g14_o5), .O6(u_p1_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h3cc111a181164810)) u_p1_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g14_o5), .o6(u_p1_g14_o6));
`endif
  wire u_p1_g15_o5, u_p1_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9291808c24247631)) u_p1_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g15_o5), .O6(u_p1_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h9291808c24247631)) u_p1_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g15_o5), .o6(u_p1_g15_o6));
`endif
  wire u_p1_g16_o5, u_p1_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4af2b3c20104042c)) u_p1_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g16_o5), .O6(u_p1_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h4af2b3c20104042c)) u_p1_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g16_o5), .o6(u_p1_g16_o6));
`endif
  wire u_p1_g17_o5, u_p1_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01140791c2eb404a)) u_p1_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g17_o5), .O6(u_p1_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h01140791c2eb404a)) u_p1_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g17_o5), .o6(u_p1_g17_o6));
`endif
  wire u_p1_g18_o5, u_p1_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h343081304a80444d)) u_p1_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g18_o5), .O6(u_p1_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'h343081304a80444d)) u_p1_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g18_o5), .o6(u_p1_g18_o6));
`endif
  wire u_p1_g19_o5, u_p1_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0205a80aac6a0234)) u_p1_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g19_o5), .O6(u_p1_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h0205a80aac6a0234)) u_p1_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g19_o5), .o6(u_p1_g19_o6));
`endif
  wire u_p1_g20_o5, u_p1_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h11a0a05424001108)) u_p1_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g20_o5), .O6(u_p1_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'h11a0a05424001108)) u_p1_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g20_o5), .o6(u_p1_g20_o6));
`endif
  wire u_p1_g21_o5, u_p1_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1a000418013252c3)) u_p1_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g21_o5), .O6(u_p1_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h1a000418013252c3)) u_p1_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g21_o5), .o6(u_p1_g21_o6));
`endif
  wire u_p1_g22_o5, u_p1_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00854400805ab052)) u_p1_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g22_o5), .O6(u_p1_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h00854400805ab052)) u_p1_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g22_o5), .o6(u_p1_g22_o6));
`endif
  wire u_p1_g23_o5, u_p1_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc8a8202900475380)) u_p1_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g23_o5), .O6(u_p1_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'hc8a8202900475380)) u_p1_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g23_o5), .o6(u_p1_g23_o6));
`endif
  wire u_p1_g24_o5, u_p1_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h96640168299bd696)) u_p1_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g24_o5), .O6(u_p1_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'h96640168299bd696)) u_p1_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g24_o5), .o6(u_p1_g24_o6));
`endif
  wire u_p1_g25_o5, u_p1_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hfd79912e02806291)) u_p1_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g25_o5), .O6(u_p1_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'hfd79912e02806291)) u_p1_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g25_o5), .o6(u_p1_g25_o6));
`endif
  wire u_p1_g26_o5, u_p1_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hcacc7ee13133811e)) u_p1_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g26_o5), .O6(u_p1_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'hcacc7ee13133811e)) u_p1_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g26_o5), .o6(u_p1_g26_o6));
`endif
  wire u_p1_g27_o5, u_p1_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc0b8c4a41f45395b)) u_p1_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g27_o5), .O6(u_p1_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'hc0b8c4a41f45395b)) u_p1_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g27_o5), .o6(u_p1_g27_o6));
`endif
  wire u_p1_g28_o5, u_p1_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5819340405a08388)) u_p1_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g28_o5), .O6(u_p1_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'h5819340405a08388)) u_p1_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g28_o5), .o6(u_p1_g28_o6));
`endif
  wire u_p1_g29_o5, u_p1_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3f042015002112a2)) u_p1_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g29_o5), .O6(u_p1_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'h3f042015002112a2)) u_p1_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g29_o5), .o6(u_p1_g29_o6));
`endif
  wire u_p1_g30_o5, u_p1_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0008111048d1484a)) u_p1_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g30_o5), .O6(u_p1_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h0008111048d1484a)) u_p1_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g30_o5), .o6(u_p1_g30_o6));
`endif
  wire u_p1_g31_o5, u_p1_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8008704c30640811)) u_p1_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g31_o5), .O6(u_p1_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h8008704c30640811)) u_p1_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g31_o5), .o6(u_p1_g31_o6));
`endif
  wire u_p1_g32_o5, u_p1_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0289b2b2dc560d0c)) u_p1_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g32_o5), .O6(u_p1_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'h0289b2b2dc560d0c)) u_p1_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g32_o5), .o6(u_p1_g32_o6));
`endif
  wire u_p1_g33_o5, u_p1_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a942bb1f52bc04c)) u_p1_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g33_o5), .O6(u_p1_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a942bb1f52bc04c)) u_p1_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g33_o5), .o6(u_p1_g33_o6));
`endif
  wire u_p1_g34_o5, u_p1_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h351629b8cac9c643)) u_p1_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g34_o5), .O6(u_p1_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'h351629b8cac9c643)) u_p1_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g34_o5), .o6(u_p1_g34_o6));
`endif
  wire u_p1_g35_o5, u_p1_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2a85a909c47a56d6)) u_p1_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g35_o5), .O6(u_p1_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'h2a85a909c47a56d6)) u_p1_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g35_o5), .o6(u_p1_g35_o6));
`endif
  wire u_p1_g36_o5, u_p1_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5d60020000101168)) u_p1_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g36_o5), .O6(u_p1_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h5d60020000101168)) u_p1_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g36_o5), .o6(u_p1_g36_o6));
`endif
  wire u_p1_g37_o5, u_p1_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8288440c75110823)) u_p1_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g37_o5), .O6(u_p1_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h8288440c75110823)) u_p1_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g37_o5), .o6(u_p1_g37_o6));
`endif
  wire u_p1_g38_o5, u_p1_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00a0c0808e193027)) u_p1_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g38_o5), .O6(u_p1_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h00a0c0808e193027)) u_p1_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g38_o5), .o6(u_p1_g38_o6));
`endif
  wire u_p1_g39_o5, u_p1_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'had45a16400820000)) u_p1_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g39_o5), .O6(u_p1_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'had45a16400820000)) u_p1_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g39_o5), .o6(u_p1_g39_o6));
`endif
  wire u_p1_g40_o5, u_p1_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h590d602080e00a0f)) u_p1_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g40_o5), .O6(u_p1_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h590d602080e00a0f)) u_p1_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g40_o5), .o6(u_p1_g40_o6));
`endif
  wire u_p1_g41_o5, u_p1_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h14f9c6340b0010c2)) u_p1_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g41_o5), .O6(u_p1_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h14f9c6340b0010c2)) u_p1_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g41_o5), .o6(u_p1_g41_o6));
`endif
  wire u_p1_g42_o5, u_p1_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4c0300089240a317)) u_p1_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g42_o5), .O6(u_p1_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h4c0300089240a317)) u_p1_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g42_o5), .o6(u_p1_g42_o6));
`endif
  wire u_p1_g43_o5, u_p1_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he4710e63098c4118)) u_p1_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g43_o5), .O6(u_p1_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'he4710e63098c4118)) u_p1_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g43_o5), .o6(u_p1_g43_o6));
`endif
  wire u_p1_g44_o5, u_p1_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h088016d31204410c)) u_p1_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g44_o5), .O6(u_p1_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h088016d31204410c)) u_p1_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g44_o5), .o6(u_p1_g44_o6));
`endif
  wire u_p1_g45_o5, u_p1_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c1532b091e08148)) u_p1_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g45_o5), .O6(u_p1_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c1532b091e08148)) u_p1_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g45_o5), .o6(u_p1_g45_o6));
`endif
  wire u_p1_g46_o5, u_p1_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0014b91e48880480)) u_p1_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g46_o5), .O6(u_p1_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'h0014b91e48880480)) u_p1_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g46_o5), .o6(u_p1_g46_o6));
`endif
  wire u_p1_g47_o5, u_p1_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10850a08c1308435)) u_p1_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g47_o5), .O6(u_p1_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h10850a08c1308435)) u_p1_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g47_o5), .o6(u_p1_g47_o6));
`endif
  wire u_p1_g48_o5, u_p1_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h60108403932e600c)) u_p1_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g48_o5), .O6(u_p1_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h60108403932e600c)) u_p1_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g48_o5), .o6(u_p1_g48_o6));
`endif
  wire u_p1_g49_o5, u_p1_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0b8566b0945a084a)) u_p1_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g49_o5), .O6(u_p1_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'h0b8566b0945a084a)) u_p1_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g49_o5), .o6(u_p1_g49_o6));
`endif
  wire u_p1_g50_o5, u_p1_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h22958956590a6021)) u_p1_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g50_o5), .O6(u_p1_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h22958956590a6021)) u_p1_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g50_o5), .o6(u_p1_g50_o6));
`endif
  wire u_p1_g51_o5, u_p1_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3a4563a385889418)) u_p1_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g51_o5), .O6(u_p1_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'h3a4563a385889418)) u_p1_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g51_o5), .o6(u_p1_g51_o6));
`endif
  wire u_p1_g52_o5, u_p1_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4960360002150020)) u_p1_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g52_o5), .O6(u_p1_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h4960360002150020)) u_p1_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g52_o5), .o6(u_p1_g52_o6));
`endif
  wire u_p1_g53_o5, u_p1_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hca241000308129a5)) u_p1_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g53_o5), .O6(u_p1_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'hca241000308129a5)) u_p1_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g53_o5), .o6(u_p1_g53_o6));
`endif
  wire u_p1_g54_o5, u_p1_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00003002a2490184)) u_p1_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g54_o5), .O6(u_p1_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h00003002a2490184)) u_p1_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g54_o5), .o6(u_p1_g54_o6));
`endif
  wire u_p1_g55_o5, u_p1_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1822044603411209)) u_p1_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g55_o5), .O6(u_p1_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h1822044603411209)) u_p1_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g55_o5), .o6(u_p1_g55_o6));
`endif
  wire u_p1_g56_o5, u_p1_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5664090c2991f2f2)) u_p1_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g56_o5), .O6(u_p1_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'h5664090c2991f2f2)) u_p1_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g56_o5), .o6(u_p1_g56_o6));
`endif
  wire u_p1_g57_o5, u_p1_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hfb52914e000c2cb0)) u_p1_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g57_o5), .O6(u_p1_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'hfb52914e000c2cb0)) u_p1_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g57_o5), .o6(u_p1_g57_o6));
`endif
  wire u_p1_g58_o5, u_p1_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc20c32e01df3891e)) u_p1_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g58_o5), .O6(u_p1_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'hc20c32e01df3891e)) u_p1_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g58_o5), .o6(u_p1_g58_o6));
`endif
  wire u_p1_g59_o5, u_p1_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h848cc49413430361)) u_p1_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g59_o5), .O6(u_p1_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'h848cc49413430361)) u_p1_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g59_o5), .o6(u_p1_g59_o6));
`endif
  wire u_p1_g60_o5, u_p1_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h28a0914014430201)) u_p1_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g60_o5), .O6(u_p1_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h28a0914014430201)) u_p1_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g60_o5), .o6(u_p1_g60_o6));
`endif
  wire u_p1_g61_o5, u_p1_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h001a000800806601)) u_p1_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g61_o5), .O6(u_p1_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h001a000800806601)) u_p1_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g61_o5), .o6(u_p1_g61_o6));
`endif
  wire u_p1_g62_o5, u_p1_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h724e04a10191c316)) u_p1_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g62_o5), .O6(u_p1_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h724e04a10191c316)) u_p1_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g62_o5), .o6(u_p1_g62_o6));
`endif
  wire u_p1_g63_o5, u_p1_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0718849c68226a43)) u_p1_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g63_o5), .O6(u_p1_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h0718849c68226a43)) u_p1_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g63_o5), .o6(u_p1_g63_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h1041225500908000)) u_p2_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g0_o5), .O6(u_p2_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h1041225500908000)) u_p2_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g0_o5), .o6(u_p2_g0_o6));
`endif
  wire u_p2_g1_o5, u_p2_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he18734100400080f)) u_p2_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g1_o5), .O6(u_p2_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'he18734100400080f)) u_p2_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g1_o5), .o6(u_p2_g1_o6));
`endif
  wire u_p2_g2_o5, u_p2_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02a040a3345c3b00)) u_p2_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g2_o5), .O6(u_p2_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h02a040a3345c3b00)) u_p2_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g2_o5), .o6(u_p2_g2_o6));
`endif
  wire u_p2_g3_o5, u_p2_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4541e4f000b80801)) u_p2_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g3_o5), .O6(u_p2_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h4541e4f000b80801)) u_p2_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g3_o5), .o6(u_p2_g3_o6));
`endif
  wire u_p2_g4_o5, u_p2_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4081368501404938)) u_p2_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g4_o5), .O6(u_p2_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h4081368501404938)) u_p2_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g4_o5), .o6(u_p2_g4_o6));
`endif
  wire u_p2_g5_o5, u_p2_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1201688481108452)) u_p2_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g5_o5), .O6(u_p2_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h1201688481108452)) u_p2_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g5_o5), .o6(u_p2_g5_o6));
`endif
  wire u_p2_g6_o5, u_p2_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h010400188ae07123)) u_p2_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g6_o5), .O6(u_p2_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h010400188ae07123)) u_p2_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g6_o5), .o6(u_p2_g6_o6));
`endif
  wire u_p2_g7_o5, u_p2_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8c0426271240c010)) u_p2_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g7_o5), .O6(u_p2_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h8c0426271240c010)) u_p2_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g7_o5), .o6(u_p2_g7_o6));
`endif
  wire u_p2_g8_o5, u_p2_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0214a1e0f5c21c15)) u_p2_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g8_o5), .O6(u_p2_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'h0214a1e0f5c21c15)) u_p2_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g8_o5), .o6(u_p2_g8_o6));
`endif
  wire u_p2_g9_o5, u_p2_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2b719d01000e60d6)) u_p2_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g9_o5), .O6(u_p2_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'h2b719d01000e60d6)) u_p2_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g9_o5), .o6(u_p2_g9_o6));
`endif
  wire u_p2_g10_o5, u_p2_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h753d12208a40e55f)) u_p2_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g10_o5), .O6(u_p2_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h753d12208a40e55f)) u_p2_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g10_o5), .o6(u_p2_g10_o6));
`endif
  wire u_p2_g11_o5, u_p2_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf0ec8929050176d6)) u_p2_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g11_o5), .O6(u_p2_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'hf0ec8929050176d6)) u_p2_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g11_o5), .o6(u_p2_g11_o6));
`endif
  wire u_p2_g12_o5, u_p2_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb06410d402002000)) u_p2_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g12_o5), .O6(u_p2_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'hb06410d402002000)) u_p2_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g12_o5), .o6(u_p2_g12_o6));
`endif
  wire u_p2_g13_o5, u_p2_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h04549102c80024c5)) u_p2_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g13_o5), .O6(u_p2_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h04549102c80024c5)) u_p2_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g13_o5), .o6(u_p2_g13_o6));
`endif
  wire u_p2_g14_o5, u_p2_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h984940090116aa50)) u_p2_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g14_o5), .O6(u_p2_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h984940090116aa50)) u_p2_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g14_o5), .o6(u_p2_g14_o6));
`endif
  wire u_p2_g15_o5, u_p2_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h11cb00004620744c)) u_p2_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g15_o5), .O6(u_p2_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h11cb00004620744c)) u_p2_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g15_o5), .o6(u_p2_g15_o6));
`endif
  wire u_p2_g16_o5, u_p2_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9870117b030fe004)) u_p2_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g16_o5), .O6(u_p2_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h9870117b030fe004)) u_p2_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g16_o5), .o6(u_p2_g16_o6));
`endif
  wire u_p2_g17_o5, u_p2_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5975b57b82824a00)) u_p2_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g17_o5), .O6(u_p2_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h5975b57b82824a00)) u_p2_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g17_o5), .o6(u_p2_g17_o6));
`endif
  wire u_p2_g18_o5, u_p2_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9eccb2e10133011c)) u_p2_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g18_o5), .O6(u_p2_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'h9eccb2e10133011c)) u_p2_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g18_o5), .o6(u_p2_g18_o6));
`endif
  wire u_p2_g19_o5, u_p2_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h43bfc48898403a57)) u_p2_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g19_o5), .O6(u_p2_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h43bfc48898403a57)) u_p2_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g19_o5), .o6(u_p2_g19_o6));
`endif
  wire u_p2_g20_o5, u_p2_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc00034010521c896)) u_p2_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g20_o5), .O6(u_p2_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'hc00034010521c896)) u_p2_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g20_o5), .o6(u_p2_g20_o6));
`endif
  wire u_p2_g21_o5, u_p2_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4c266c350091814a)) u_p2_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g21_o5), .O6(u_p2_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h4c266c350091814a)) u_p2_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g21_o5), .o6(u_p2_g21_o6));
`endif
  wire u_p2_g22_o5, u_p2_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01a21a1ade1065a1)) u_p2_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g22_o5), .O6(u_p2_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h01a21a1ade1065a1)) u_p2_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g22_o5), .o6(u_p2_g22_o6));
`endif
  wire u_p2_g23_o5, u_p2_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0803130482f808c1)) u_p2_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g23_o5), .O6(u_p2_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h0803130482f808c1)) u_p2_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g23_o5), .o6(u_p2_g23_o6));
`endif
  wire u_p2_g24_o5, u_p2_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc018180122066182)) u_p2_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g24_o5), .O6(u_p2_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'hc018180122066182)) u_p2_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g24_o5), .o6(u_p2_g24_o6));
`endif
  wire u_p2_g25_o5, u_p2_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5b7e803424000d01)) u_p2_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g25_o5), .O6(u_p2_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h5b7e803424000d01)) u_p2_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g25_o5), .o6(u_p2_g25_o6));
`endif
  wire u_p2_g26_o5, u_p2_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h428c540a90220135)) u_p2_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g26_o5), .O6(u_p2_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'h428c540a90220135)) u_p2_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g26_o5), .o6(u_p2_g26_o6));
`endif
  wire u_p2_g27_o5, u_p2_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h882806d422155921)) u_p2_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g27_o5), .O6(u_p2_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h882806d422155921)) u_p2_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g27_o5), .o6(u_p2_g27_o6));
`endif
  wire u_p2_g28_o5, u_p2_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4834853983c242c0)) u_p2_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g28_o5), .O6(u_p2_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'h4834853983c242c0)) u_p2_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g28_o5), .o6(u_p2_g28_o6));
`endif
  wire u_p2_g29_o5, u_p2_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h08b855d610010000)) u_p2_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g29_o5), .O6(u_p2_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'h08b855d610010000)) u_p2_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g29_o5), .o6(u_p2_g29_o6));
`endif
  wire u_p2_g30_o5, u_p2_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0046808dc6800030)) u_p2_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g30_o5), .O6(u_p2_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h0046808dc6800030)) u_p2_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g30_o5), .o6(u_p2_g30_o6));
`endif
  wire u_p2_g31_o5, u_p2_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd6655e42289000a1)) u_p2_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g31_o5), .O6(u_p2_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'hd6655e42289000a1)) u_p2_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g31_o5), .o6(u_p2_g31_o6));
`endif
  wire u_p2_g32_o5, u_p2_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc85ccd4804a13202)) u_p2_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g32_o5), .O6(u_p2_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'hc85ccd4804a13202)) u_p2_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g32_o5), .o6(u_p2_g32_o6));
`endif
  wire u_p2_g33_o5, u_p2_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf57bc40800040ac2)) u_p2_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g33_o5), .O6(u_p2_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'hf57bc40800040ac2)) u_p2_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g33_o5), .o6(u_p2_g33_o6));
`endif
  wire u_p2_g34_o5, u_p2_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hca8946402576a91e)) u_p2_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g34_o5), .O6(u_p2_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'hca8946402576a91e)) u_p2_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g34_o5), .o6(u_p2_g34_o6));
`endif
  wire u_p2_g35_o5, u_p2_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc03a04b622853909)) u_p2_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g35_o5), .O6(u_p2_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'hc03a04b622853909)) u_p2_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g35_o5), .o6(u_p2_g35_o6));
`endif
  wire u_p2_g36_o5, u_p2_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4283108a8800a865)) u_p2_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g36_o5), .O6(u_p2_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h4283108a8800a865)) u_p2_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g36_o5), .o6(u_p2_g36_o6));
`endif
  wire u_p2_g37_o5, u_p2_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h40100042b048040c)) u_p2_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g37_o5), .O6(u_p2_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h40100042b048040c)) u_p2_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g37_o5), .o6(u_p2_g37_o6));
`endif
  wire u_p2_g38_o5, u_p2_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00543b01138804c0)) u_p2_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g38_o5), .O6(u_p2_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h00543b01138804c0)) u_p2_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g38_o5), .o6(u_p2_g38_o6));
`endif
  wire u_p2_g39_o5, u_p2_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h100a20098ba400a6)) u_p2_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g39_o5), .O6(u_p2_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'h100a20098ba400a6)) u_p2_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g39_o5), .o6(u_p2_g39_o6));
`endif
  wire u_p2_g40_o5, u_p2_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h88500d4d1229b202)) u_p2_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g40_o5), .O6(u_p2_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h88500d4d1229b202)) u_p2_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g40_o5), .o6(u_p2_g40_o6));
`endif
  wire u_p2_g41_o5, u_p2_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hfa2b104c00d42fb1)) u_p2_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g41_o5), .O6(u_p2_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'hfa2b104c00d42fb1)) u_p2_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g41_o5), .o6(u_p2_g41_o6));
`endif
  wire u_p2_g42_o5, u_p2_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5248546325300918)) u_p2_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g42_o5), .O6(u_p2_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h5248546325300918)) u_p2_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g42_o5), .o6(u_p2_g42_o6));
`endif
  wire u_p2_g43_o5, u_p2_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd43a049622018829)) u_p2_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g43_o5), .O6(u_p2_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'hd43a049622018829)) u_p2_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g43_o5), .o6(u_p2_g43_o6));
`endif
  wire u_p2_g44_o5, u_p2_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1002045165048200)) u_p2_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g44_o5), .O6(u_p2_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h1002045165048200)) u_p2_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g44_o5), .o6(u_p2_g44_o6));
`endif
  wire u_p2_g45_o5, u_p2_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7c0101338236080c)) u_p2_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g45_o5), .O6(u_p2_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h7c0101338236080c)) u_p2_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g45_o5), .o6(u_p2_g45_o6));
`endif
  wire u_p2_g46_o5, u_p2_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a09140161b24212)) u_p2_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g46_o5), .O6(u_p2_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a09140161b24212)) u_p2_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g46_o5), .o6(u_p2_g46_o6));
`endif
  wire u_p2_g47_o5, u_p2_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h008a02009f41e104)) u_p2_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g47_o5), .O6(u_p2_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h008a02009f41e104)) u_p2_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g47_o5), .o6(u_p2_g47_o6));
`endif
  wire u_p2_g48_o5, u_p2_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12064d0829b1a2f3)) u_p2_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g48_o5), .O6(u_p2_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h12064d0829b1a2f3)) u_p2_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g48_o5), .o6(u_p2_g48_o6));
`endif
  wire u_p2_g49_o5, u_p2_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf55281460a247e30)) u_p2_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g49_o5), .O6(u_p2_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'hf55281460a247e30)) u_p2_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g49_o5), .o6(u_p2_g49_o6));
`endif
  wire u_p2_g50_o5, u_p2_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc02060e115d58316)) u_p2_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g50_o5), .O6(u_p2_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'hc02060e115d58316)) u_p2_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g50_o5), .o6(u_p2_g50_o6));
`endif
  wire u_p2_g51_o5, u_p2_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc51a85003ac12a6f)) u_p2_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g51_o5), .O6(u_p2_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'hc51a85003ac12a6f)) u_p2_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g51_o5), .o6(u_p2_g51_o6));
`endif
  wire u_p2_g52_o5, u_p2_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10c2472065398081)) u_p2_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g52_o5), .O6(u_p2_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h10c2472065398081)) u_p2_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g52_o5), .o6(u_p2_g52_o6));
`endif
  wire u_p2_g53_o5, u_p2_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h28a2024291101c3c)) u_p2_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g53_o5), .O6(u_p2_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h28a2024291101c3c)) u_p2_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g53_o5), .o6(u_p2_g53_o6));
`endif
  wire u_p2_g54_o5, u_p2_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hcc3038812109803c)) u_p2_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g54_o5), .O6(u_p2_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'hcc3038812109803c)) u_p2_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g54_o5), .o6(u_p2_g54_o6));
`endif
  wire u_p2_g55_o5, u_p2_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h209a00008865a303)) u_p2_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g55_o5), .O6(u_p2_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h209a00008865a303)) u_p2_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g55_o5), .o6(u_p2_g55_o6));
`endif
  wire u_p2_g56_o5, u_p2_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h09a8b29214040104)) u_p2_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g56_o5), .O6(u_p2_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'h09a8b29214040104)) u_p2_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g56_o5), .o6(u_p2_g56_o6));
`endif
  wire u_p2_g57_o5, u_p2_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0004689af3c38325)) u_p2_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g57_o5), .O6(u_p2_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'h0004689af3c38325)) u_p2_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g57_o5), .o6(u_p2_g57_o6));
`endif
  wire u_p2_g58_o5, u_p2_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3cf3811c820c3440)) u_p2_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g58_o5), .O6(u_p2_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h3cf3811c820c3440)) u_p2_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g58_o5), .o6(u_p2_g58_o6));
`endif
  wire u_p2_g59_o5, u_p2_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10030148e80c8422)) u_p2_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g59_o5), .O6(u_p2_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'h10030148e80c8422)) u_p2_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g59_o5), .o6(u_p2_g59_o6));
`endif
  wire u_p2_g60_o5, u_p2_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01600040340dc028)) u_p2_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g60_o5), .O6(u_p2_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h01600040340dc028)) u_p2_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g60_o5), .o6(u_p2_g60_o6));
`endif
  wire u_p2_g61_o5, u_p2_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h29c40808c6100520)) u_p2_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g61_o5), .O6(u_p2_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h29c40808c6100520)) u_p2_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g61_o5), .o6(u_p2_g61_o6));
`endif
  wire u_p2_g62_o5, u_p2_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h28800003c14fa17c)) u_p2_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g62_o5), .O6(u_p2_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h28800003c14fa17c)) u_p2_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g62_o5), .o6(u_p2_g62_o6));
`endif
  wire u_p2_g63_o5, u_p2_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h126a0821c9040112)) u_p2_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g63_o5), .O6(u_p2_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h126a0821c9040112)) u_p2_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g63_o5), .o6(u_p2_g63_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h54921c01026ca1c2)) u_p3_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g0_o5), .O6(u_p3_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h54921c01026ca1c2)) u_p3_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g0_o5), .o6(u_p3_g0_o6));
`endif
  wire u_p3_g1_o5, u_p3_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h048c618311118a20)) u_p3_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g1_o5), .O6(u_p3_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h048c618311118a20)) u_p3_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g1_o5), .o6(u_p3_g1_o6));
`endif
  wire u_p3_g2_o5, u_p3_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h084040ca50011a20)) u_p3_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g2_o5), .O6(u_p3_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h084040ca50011a20)) u_p3_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g2_o5), .o6(u_p3_g2_o6));
`endif
  wire u_p3_g3_o5, u_p3_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c026442109c0100)) u_p3_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g3_o5), .O6(u_p3_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c026442109c0100)) u_p3_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g3_o5), .o6(u_p3_g3_o6));
`endif
  wire u_p3_g4_o5, u_p3_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h801a09044ae074d8)) u_p3_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g4_o5), .O6(u_p3_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h801a09044ae074d8)) u_p3_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g4_o5), .o6(u_p3_g4_o6));
`endif
  wire u_p3_g5_o5, u_p3_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc128004432857d02)) u_p3_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g5_o5), .O6(u_p3_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hc128004432857d02)) u_p3_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g5_o5), .o6(u_p3_g5_o6));
`endif
  wire u_p3_g6_o5, u_p3_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h04148703d2a940c8)) u_p3_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g6_o5), .O6(u_p3_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h04148703d2a940c8)) u_p3_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g6_o5), .o6(u_p3_g6_o6));
`endif
  wire u_p3_g7_o5, u_p3_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4db03096024d0161)) u_p3_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g7_o5), .O6(u_p3_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h4db03096024d0161)) u_p3_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g7_o5), .o6(u_p3_g7_o6));
`endif
  wire u_p3_g8_o5, u_p3_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hfd024c13023ca1e0)) u_p3_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g8_o5), .O6(u_p3_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'hfd024c13023ca1e0)) u_p3_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g8_o5), .o6(u_p3_g8_o6));
`endif
  wire u_p3_g9_o5, u_p3_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h100e60d00b709f0c)) u_p3_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g9_o5), .O6(u_p3_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'h100e60d00b709f0c)) u_p3_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g9_o5), .o6(u_p3_g9_o6));
`endif
  wire u_p3_g10_o5, u_p3_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a60c5de251d1a20)) u_p3_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g10_o5), .O6(u_p3_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a60c5de251d1a20)) u_p3_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g10_o5), .o6(u_p3_g10_o6));
`endif
  wire u_p3_g11_o5, u_p3_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h051476d6f0a88801)) u_p3_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g11_o5), .O6(u_p3_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h051476d6f0a88801)) u_p3_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g11_o5), .o6(u_p3_g11_o6));
`endif
  wire u_p3_g12_o5, u_p3_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00084080d730b421)) u_p3_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g12_o5), .O6(u_p3_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'h00084080d730b421)) u_p3_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g12_o5), .o6(u_p3_g12_o6));
`endif
  wire u_p3_g13_o5, u_p3_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1010436222ac0410)) u_p3_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g13_o5), .O6(u_p3_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h1010436222ac0410)) u_p3_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g13_o5), .o6(u_p3_g13_o6));
`endif
  wire u_p3_g14_o5, u_p3_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h96033126016000d0)) u_p3_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g14_o5), .O6(u_p3_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h96033126016000d0)) u_p3_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g14_o5), .o6(u_p3_g14_o6));
`endif
  wire u_p3_g15_o5, u_p3_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00dc01014420b6ca)) u_p3_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g15_o5), .O6(u_p3_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h00dc01014420b6ca)) u_p3_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g15_o5), .o6(u_p3_g15_o6));
`endif
  wire u_p3_g16_o5, u_p3_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h410b0804aa70127a)) u_p3_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g16_o5), .O6(u_p3_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h410b0804aa70127a)) u_p3_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g16_o5), .o6(u_p3_g16_o6));
`endif
  wire u_p3_g17_o5, u_p3_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h82004a803dd1b53f)) u_p3_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g17_o5), .O6(u_p3_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h82004a803dd1b53f)) u_p3_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g17_o5), .o6(u_p3_g17_o6));
`endif
  wire u_p3_g18_o5, u_p3_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0132121e9ecc28e0)) u_p3_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g18_o5), .O6(u_p3_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'h0132121e9ecc28e0)) u_p3_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g18_o5), .o6(u_p3_g18_o6));
`endif
  wire u_p3_g19_o5, u_p3_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9940395262b0c2a8)) u_p3_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g19_o5), .O6(u_p3_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h9940395262b0c2a8)) u_p3_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g19_o5), .o6(u_p3_g19_o6));
`endif
  wire u_p3_g20_o5, u_p3_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h540314e18aa82b02)) u_p3_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g20_o5), .O6(u_p3_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'h540314e18aa82b02)) u_p3_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g20_o5), .o6(u_p3_g20_o6));
`endif
  wire u_p3_g21_o5, u_p3_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h069004a790254010)) u_p3_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g21_o5), .O6(u_p3_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h069004a790254010)) u_p3_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g21_o5), .o6(u_p3_g21_o6));
`endif
  wire u_p3_g22_o5, u_p3_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8c72206411899009)) u_p3_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g22_o5), .O6(u_p3_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h8c72206411899009)) u_p3_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g22_o5), .o6(u_p3_g22_o6));
`endif
  wire u_p3_g23_o5, u_p3_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h440ed1c890200433)) u_p3_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g23_o5), .O6(u_p3_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h440ed1c890200433)) u_p3_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g23_o5), .o6(u_p3_g23_o6));
`endif
  wire u_p3_g24_o5, u_p3_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'haa6af24354140124)) u_p3_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g24_o5), .O6(u_p3_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'haa6af24354140124)) u_p3_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g24_o5), .o6(u_p3_g24_o6));
`endif
  wire u_p3_g25_o5, u_p3_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10140ca1ab61b14c)) u_p3_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g25_o5), .O6(u_p3_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h10140ca1ab61b14c)) u_p3_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g25_o5), .o6(u_p3_g25_o6));
`endif
  wire u_p3_g26_o5, u_p3_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2073913e8a8c4280)) u_p3_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g26_o5), .O6(u_p3_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'h2073913e8a8c4280)) u_p3_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g26_o5), .o6(u_p3_g26_o6));
`endif
  wire u_p3_g27_o5, u_p3_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0304181aec20c6e4)) u_p3_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g27_o5), .O6(u_p3_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h0304181aec20c6e4)) u_p3_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g27_o5), .o6(u_p3_g27_o6));
`endif
  wire u_p3_g28_o5, u_p3_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h509404a9a5093306)) u_p3_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g28_o5), .O6(u_p3_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'h509404a9a5093306)) u_p3_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g28_o5), .o6(u_p3_g28_o6));
`endif
  wire u_p3_g29_o5, u_p3_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h29d0945704240280)) u_p3_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g29_o5), .O6(u_p3_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'h29d0945704240280)) u_p3_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g29_o5), .o6(u_p3_g29_o6));
`endif
  wire u_p3_g30_o5, u_p3_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00204248510eb514)) u_p3_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g30_o5), .O6(u_p3_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h00204248510eb514)) u_p3_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g30_o5), .o6(u_p3_g30_o6));
`endif
  wire u_p3_g31_o5, u_p3_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc44711011a280852)) u_p3_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g31_o5), .O6(u_p3_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'hc44711011a280852)) u_p3_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g31_o5), .o6(u_p3_g31_o6));
`endif
  wire u_p3_g32_o5, u_p3_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h23820293c8540d6c)) u_p3_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g32_o5), .O6(u_p3_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'h23820293c8540d6c)) u_p3_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g32_o5), .o6(u_p3_g32_o6));
`endif
  wire u_p3_g33_o5, u_p3_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00043bb275ebc408)) u_p3_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g33_o5), .O6(u_p3_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'h00043bb275ebc408)) u_p3_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g33_o5), .o6(u_p3_g33_o6));
`endif
  wire u_p3_g34_o5, u_p3_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2076a91f4a8846c0)) u_p3_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g34_o5), .O6(u_p3_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'h2076a91f4a8846c0)) u_p3_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g34_o5), .o6(u_p3_g34_o6));
`endif
  wire u_p3_g35_o5, u_p3_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h23057908c87a06b3)) u_p3_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g35_o5), .O6(u_p3_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'h23057908c87a06b3)) u_p3_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g35_o5), .o6(u_p3_g35_o6));
`endif
  wire u_p3_g36_o5, u_p3_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h841a011559a51640)) u_p3_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g36_o5), .O6(u_p3_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h841a011559a51640)) u_p3_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g36_o5), .o6(u_p3_g36_o6));
`endif
  wire u_p3_g37_o5, u_p3_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5c148085a0836410)) u_p3_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g37_o5), .O6(u_p3_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h5c148085a0836410)) u_p3_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g37_o5), .o6(u_p3_g37_o6));
`endif
  wire u_p3_g38_o5, u_p3_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8c11022700a090c8)) u_p3_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g38_o5), .O6(u_p3_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h8c11022700a090c8)) u_p3_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g38_o5), .o6(u_p3_g38_o6));
`endif
  wire u_p3_g39_o5, u_p3_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h018a0008c0517330)) u_p3_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g39_o5), .O6(u_p3_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'h018a0008c0517330)) u_p3_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g39_o5), .o6(u_p3_g39_o6));
`endif
  wire u_p3_g40_o5, u_p3_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h16abf20289500d2d)) u_p3_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g40_o5), .O6(u_p3_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h16abf20289500d2d)) u_p3_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g40_o5), .o6(u_p3_g40_o6));
`endif
  wire u_p3_g41_o5, u_p3_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0094abb2f12b504c)) u_p3_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g41_o5), .O6(u_p3_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h0094abb2f12b504c)) u_p3_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g41_o5), .o6(u_p3_g41_o6));
`endif
  wire u_p3_g42_o5, u_p3_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2576091c428956c3)) u_p3_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g42_o5), .O6(u_p3_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h2576091c428956c3)) u_p3_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g42_o5), .o6(u_p3_g42_o6));
`endif
  wire u_p3_g43_o5, u_p3_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20416809c5b884b6)) u_p3_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g43_o5), .O6(u_p3_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'h20416809c5b884b6)) u_p3_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g43_o5), .o6(u_p3_g43_o6));
`endif
  wire u_p3_g44_o5, u_p3_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2200a96044aa1083)) u_p3_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g44_o5), .O6(u_p3_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h2200a96044aa1083)) u_p3_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g44_o5), .o6(u_p3_g44_o6));
`endif
  wire u_p3_g45_o5, u_p3_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb18404080450d086)) u_p3_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g45_o5), .O6(u_p3_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'hb18404080450d086)) u_p3_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g45_o5), .o6(u_p3_g45_o6));
`endif
  wire u_p3_g46_o5, u_p3_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2989049800042301)) u_p3_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g46_o5), .O6(u_p3_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'h2989049800042301)) u_p3_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g46_o5), .o6(u_p3_g46_o6));
`endif
  wire u_p3_g47_o5, u_p3_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha0204881018e2200)) u_p3_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g47_o5), .O6(u_p3_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'ha0204881018e2200)) u_p3_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g47_o5), .o6(u_p3_g47_o6));
`endif
  wire u_p3_g48_o5, u_p3_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h826445002989b2d3)) u_p3_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g48_o5), .O6(u_p3_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h826445002989b2d3)) u_p3_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g48_o5), .o6(u_p3_g48_o6));
`endif
  wire u_p3_g49_o5, u_p3_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he9a2804402041cb1)) u_p3_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g49_o5), .O6(u_p3_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'he9a2804402041cb1)) u_p3_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g49_o5), .o6(u_p3_g49_o6));
`endif
  wire u_p3_g50_o5, u_p3_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h020430e03533c11c)) u_p3_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g50_o5), .O6(u_p3_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h020430e03533c11c)) u_p3_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g50_o5), .o6(u_p3_g50_o6));
`endif
  wire u_p3_g51_o5, u_p3_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he818452003050849)) u_p3_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g51_o5), .O6(u_p3_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'he818452003050849)) u_p3_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g51_o5), .o6(u_p3_g51_o6));
`endif
  wire u_p3_g52_o5, u_p3_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb9d0120d422a8920)) u_p3_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g52_o5), .O6(u_p3_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'hb9d0120d422a8920)) u_p3_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g52_o5), .o6(u_p3_g52_o6));
`endif
  wire u_p3_g53_o5, u_p3_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h28c6e00091381409)) u_p3_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g53_o5), .O6(u_p3_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h28c6e00091381409)) u_p3_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g53_o5), .o6(u_p3_g53_o6));
`endif
  wire u_p3_g54_o5, u_p3_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc62348023150a7bd)) u_p3_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g54_o5), .O6(u_p3_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'hc62348023150a7bd)) u_p3_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g54_o5), .o6(u_p3_g54_o6));
`endif
  wire u_p3_g55_o5, u_p3_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h005b002d4020c142)) u_p3_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g55_o5), .O6(u_p3_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h005b002d4020c142)) u_p3_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g55_o5), .o6(u_p3_g55_o6));
`endif
  wire u_p3_g56_o5, u_p3_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h564649082989b2f3)) u_p3_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g56_o5), .O6(u_p3_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'h564649082989b2f3)) u_p3_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g56_o5), .o6(u_p3_g56_o6));
`endif
  wire u_p3_g57_o5, u_p3_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf9d2810e000d3eb0)) u_p3_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g57_o5), .O6(u_p3_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'hf9d2810e000d3eb0)) u_p3_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g57_o5), .o6(u_p3_g57_o6));
`endif
  wire u_p3_g58_o5, u_p3_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h428c42e035738916)) u_p3_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g58_o5), .O6(u_p3_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h428c42e035738916)) u_p3_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g58_o5), .o6(u_p3_g58_o6));
`endif
  wire u_p3_g59_o5, u_p3_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc41cc4101a430b61)) u_p3_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g59_o5), .O6(u_p3_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'hc41cc4101a430b61)) u_p3_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g59_o5), .o6(u_p3_g59_o6));
`endif
  wire u_p3_g60_o5, u_p3_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8360226014074198)) u_p3_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g60_o5), .O6(u_p3_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h8360226014074198)) u_p3_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g60_o5), .o6(u_p3_g60_o6));
`endif
  wire u_p3_g61_o5, u_p3_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h28c4181002190183)) u_p3_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g61_o5), .O6(u_p3_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h28c4181002190183)) u_p3_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g61_o5), .o6(u_p3_g61_o6));
`endif
  wire u_p3_g62_o5, u_p3_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2080140788422010)) u_p3_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g62_o5), .O6(u_p3_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h2080140788422010)) u_p3_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g62_o5), .o6(u_p3_g62_o6));
`endif
  wire u_p3_g63_o5, u_p3_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10aa0804c514c080)) u_p3_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g63_o5), .O6(u_p3_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h10aa0804c514c080)) u_p3_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g63_o5), .o6(u_p3_g63_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'ha802105a1579a6a4)) u_p4_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g0_o5), .O6(u_p4_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'ha802105a1579a6a4)) u_p4_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g0_o5), .o6(u_p4_g0_o6));
`endif
  wire u_p4_g1_o5, u_p4_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h740c60bb82e01744)) u_p4_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g1_o5), .O6(u_p4_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h740c60bb82e01744)) u_p4_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g1_o5), .o6(u_p4_g1_o6));
`endif
  wire u_p4_g2_o5, u_p4_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a61b1e981844200)) u_p4_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g2_o5), .O6(u_p4_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a61b1e981844200)) u_p4_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g2_o5), .o6(u_p4_g2_o6));
`endif
  wire u_p4_g3_o5, u_p4_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h041a0306b965ec69)) u_p4_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g3_o5), .O6(u_p4_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h041a0306b965ec69)) u_p4_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g3_o5), .o6(u_p4_g3_o6));
`endif
  wire u_p4_g4_o5, u_p4_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h026bf0011480025c)) u_p4_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g4_o5), .O6(u_p4_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h026bf0011480025c)) u_p4_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g4_o5), .o6(u_p4_g4_o6));
`endif
  wire u_p4_g5_o5, u_p4_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h140448004b201042)) u_p4_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g5_o5), .O6(u_p4_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h140448004b201042)) u_p4_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g5_o5), .o6(u_p4_g5_o6));
`endif
  wire u_p4_g6_o5, u_p4_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h710101ac8a004041)) u_p4_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g6_o5), .O6(u_p4_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h710101ac8a004041)) u_p4_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g6_o5), .o6(u_p4_g6_o6));
`endif
  wire u_p4_g7_o5, u_p4_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0098a0480c044c90)) u_p4_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g7_o5), .O6(u_p4_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0098a0480c044c90)) u_p4_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g7_o5), .o6(u_p4_g7_o6));
`endif
  wire u_p4_g8_o5, u_p4_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb0830e050e54c0e2)) u_p4_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g8_o5), .O6(u_p4_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'hb0830e050e54c0e2)) u_p4_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g8_o5), .o6(u_p4_g8_o6));
`endif
  wire u_p4_g9_o5, u_p4_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8002609233b50909)) u_p4_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g9_o5), .O6(u_p4_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'h8002609233b50909)) u_p4_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g9_o5), .o6(u_p4_g9_o6));
`endif
  wire u_p4_g10_o5, u_p4_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8144e5595c900220)) u_p4_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g10_o5), .O6(u_p4_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h8144e5595c900220)) u_p4_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g10_o5), .o6(u_p4_g10_o6));
`endif
  wire u_p4_g11_o5, u_p4_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h05007496f29c0809)) u_p4_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g11_o5), .O6(u_p4_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h05007496f29c0809)) u_p4_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g11_o5), .o6(u_p4_g11_o6));
`endif
  wire u_p4_g12_o5, u_p4_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0264056001883883)) u_p4_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g12_o5), .O6(u_p4_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'h0264056001883883)) u_p4_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g12_o5), .o6(u_p4_g12_o6));
`endif
  wire u_p4_g13_o5, u_p4_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6241c900000002a0)) u_p4_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g13_o5), .O6(u_p4_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h6241c900000002a0)) u_p4_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g13_o5), .o6(u_p4_g13_o6));
`endif
  wire u_p4_g14_o5, u_p4_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he08d00e008208102)) u_p4_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g14_o5), .O6(u_p4_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'he08d00e008208102)) u_p4_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g14_o5), .o6(u_p4_g14_o6));
`endif
  wire u_p4_g15_o5, u_p4_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20e4853054182a86)) u_p4_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g15_o5), .O6(u_p4_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h20e4853054182a86)) u_p4_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g15_o5), .o6(u_p4_g15_o6));
`endif
  wire u_p4_g16_o5, u_p4_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2280b6c3d0044828)) u_p4_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g16_o5), .O6(u_p4_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h2280b6c3d0044828)) u_p4_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g16_o5), .o6(u_p4_g16_o6));
`endif
  wire u_p4_g17_o5, u_p4_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h148427236171104c)) u_p4_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g17_o5), .O6(u_p4_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h148427236171104c)) u_p4_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g17_o5), .o6(u_p4_g17_o6));
`endif
  wire u_p4_g18_o5, u_p4_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h64bf893090004041)) u_p4_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g18_o5), .O6(u_p4_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'h64bf893090004041)) u_p4_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g18_o5), .o6(u_p4_g18_o6));
`endif
  wire u_p4_g19_o5, u_p4_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1242681a89a805e0)) u_p4_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g19_o5), .O6(u_p4_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h1242681a89a805e0)) u_p4_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g19_o5), .o6(u_p4_g19_o6));
`endif
  wire u_p4_g20_o5, u_p4_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb0840701440ab8f8)) u_p4_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g20_o5), .O6(u_p4_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'hb0840701440ab8f8)) u_p4_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g20_o5), .o6(u_p4_g20_o6));
`endif
  wire u_p4_g21_o5, u_p4_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h32c0502104080718)) u_p4_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g21_o5), .O6(u_p4_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h32c0502104080718)) u_p4_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g21_o5), .o6(u_p4_g21_o6));
`endif
  wire u_p4_g22_o5, u_p4_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8c1802283004c510)) u_p4_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g22_o5), .O6(u_p4_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h8c1802283004c510)) u_p4_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g22_o5), .o6(u_p4_g22_o6));
`endif
  wire u_p4_g23_o5, u_p4_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h334771140408084a)) u_p4_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g23_o5), .O6(u_p4_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h334771140408084a)) u_p4_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g23_o5), .o6(u_p4_g23_o6));
`endif
  wire u_p4_g24_o5, u_p4_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd05401780b8b3c84)) u_p4_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g24_o5), .O6(u_p4_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'hd05401780b8b3c84)) u_p4_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g24_o5), .o6(u_p4_g24_o6));
`endif
  wire u_p4_g25_o5, u_p4_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7d61a10e02164aa0)) u_p4_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g25_o5), .O6(u_p4_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h7d61a10e02164aa0)) u_p4_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g25_o5), .o6(u_p4_g25_o6));
`endif
  wire u_p4_g26_o5, u_p4_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hdac866e00133011a)) u_p4_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g26_o5), .O6(u_p4_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'hdac866e00133011a)) u_p4_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g26_o5), .o6(u_p4_g26_o6));
`endif
  wire u_p4_g27_o5, u_p4_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h60b2c2a01d44385e)) u_p4_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g27_o5), .O6(u_p4_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h60b2c2a01d44385e)) u_p4_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g27_o5), .o6(u_p4_g27_o6));
`endif
  wire u_p4_g28_o5, u_p4_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha01442000a481045)) u_p4_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g28_o5), .O6(u_p4_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'ha01442000a481045)) u_p4_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g28_o5), .o6(u_p4_g28_o6));
`endif
  wire u_p4_g29_o5, u_p4_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h207311280b040640)) u_p4_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g29_o5), .O6(u_p4_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'h207311280b040640)) u_p4_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g29_o5), .o6(u_p4_g29_o6));
`endif
  wire u_p4_g30_o5, u_p4_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hde2840a000023413)) u_p4_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g30_o5), .O6(u_p4_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'hde2840a000023413)) u_p4_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g30_o5), .o6(u_p4_g30_o6));
`endif
  wire u_p4_g31_o5, u_p4_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00f282811008194a)) u_p4_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g31_o5), .O6(u_p4_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h00f282811008194a)) u_p4_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g31_o5), .o6(u_p4_g31_o6));
`endif
  wire u_p4_g32_o5, u_p4_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha802405344152124)) u_p4_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g32_o5), .O6(u_p4_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'ha802405344152124)) u_p4_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g32_o5), .o6(u_p4_g32_o6));
`endif
  wire u_p4_g33_o5, u_p4_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h081820e2a6e20405)) u_p4_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g33_o5), .O6(u_p4_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'h081820e2a6e20405)) u_p4_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g33_o5), .o6(u_p4_g33_o6));
`endif
  wire u_p4_g34_o5, u_p4_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2055b1164daa4608)) u_p4_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g34_o5), .O6(u_p4_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'h2055b1164daa4608)) u_p4_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g34_o5), .o6(u_p4_g34_o6));
`endif
  wire u_p4_g35_o5, u_p4_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h018d218cf8200c51)) u_p4_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g35_o5), .O6(u_p4_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'h018d218cf8200c51)) u_p4_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g35_o5), .o6(u_p4_g35_o6));
`endif
  wire u_p4_g36_o5, u_p4_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8238a05d41820280)) u_p4_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g36_o5), .O6(u_p4_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h8238a05d41820280)) u_p4_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g36_o5), .o6(u_p4_g36_o6));
`endif
  wire u_p4_g37_o5, u_p4_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h598501030020e8b0)) u_p4_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g37_o5), .O6(u_p4_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h598501030020e8b0)) u_p4_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g37_o5), .o6(u_p4_g37_o6));
`endif
  wire u_p4_g38_o5, u_p4_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hda0944a321222850)) u_p4_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g38_o5), .O6(u_p4_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'hda0944a321222850)) u_p4_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g38_o5), .o6(u_p4_g38_o6));
`endif
  wire u_p4_g39_o5, u_p4_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc09a000216057800)) u_p4_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g39_o5), .O6(u_p4_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'hc09a000216057800)) u_p4_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g39_o5), .o6(u_p4_g39_o6));
`endif
  wire u_p4_g40_o5, u_p4_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h72833202895c894c)) u_p4_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g40_o5), .O6(u_p4_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h72833202895c894c)) u_p4_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g40_o5), .o6(u_p4_g40_o6));
`endif
  wire u_p4_g41_o5, u_p4_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00842bb1f56b504c)) u_p4_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g41_o5), .O6(u_p4_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h00842bb1f56b504c)) u_p4_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g41_o5), .o6(u_p4_g41_o6));
`endif
  wire u_p4_g42_o5, u_p4_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2476091cda8956e1)) u_p4_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g42_o5), .O6(u_p4_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h2476091cda8956e1)) u_p4_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g42_o5), .o6(u_p4_g42_o6));
`endif
  wire u_p4_g43_o5, u_p4_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h22412908d53a0496)) u_p4_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g43_o5), .O6(u_p4_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'h22412908d53a0496)) u_p4_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g43_o5), .o6(u_p4_g43_o6));
`endif
  wire u_p4_g44_o5, u_p4_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0040a12448800001)) u_p4_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g44_o5), .O6(u_p4_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h0040a12448800001)) u_p4_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g44_o5), .o6(u_p4_g44_o6));
`endif
  wire u_p4_g45_o5, u_p4_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5904840020101094)) u_p4_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g45_o5), .O6(u_p4_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h5904840020101094)) u_p4_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g45_o5), .o6(u_p4_g45_o6));
`endif
  wire u_p4_g46_o5, u_p4_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hca00008000644b04)) u_p4_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g46_o5), .O6(u_p4_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'hca00008000644b04)) u_p4_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g46_o5), .o6(u_p4_g46_o6));
`endif
  wire u_p4_g47_o5, u_p4_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h60288cc101045004)) u_p4_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g47_o5), .O6(u_p4_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h60288cc101045004)) u_p4_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g47_o5), .o6(u_p4_g47_o6));
`endif
  wire u_p4_g48_o5, u_p4_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha90890f35404040c)) u_p4_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g48_o5), .O6(u_p4_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'ha90890f35404040c)) u_p4_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g48_o5), .o6(u_p4_g48_o6));
`endif
  wire u_p4_g49_o5, u_p4_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h203c38b1cbc2004c)) u_p4_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g49_o5), .O6(u_p4_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'h203c38b1cbc2004c)) u_p4_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g49_o5), .o6(u_p4_g49_o6));
`endif
  wire u_p4_g50_o5, u_p4_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5063b12c86844440)) u_p4_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g50_o5), .O6(u_p4_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h5063b12c86844440)) u_p4_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g50_o5), .o6(u_p4_g50_o6));
`endif
  wire u_p4_g51_o5, u_p4_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01090b09e8605420)) u_p4_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g51_o5), .O6(u_p4_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'h01090b09e8605420)) u_p4_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g51_o5), .o6(u_p4_g51_o6));
`endif
  wire u_p4_g52_o5, u_p4_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h25044828085b25c2)) u_p4_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g52_o5), .O6(u_p4_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h25044828085b25c2)) u_p4_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g52_o5), .o6(u_p4_g52_o6));
`endif
  wire u_p4_g53_o5, u_p4_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h820aa0e045e01111)) u_p4_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g53_o5), .O6(u_p4_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h820aa0e045e01111)) u_p4_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g53_o5), .o6(u_p4_g53_o6));
`endif
  wire u_p4_g54_o5, u_p4_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h82c201501c215c8d)) u_p4_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g54_o5), .O6(u_p4_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h82c201501c215c8d)) u_p4_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g54_o5), .o6(u_p4_g54_o6));
`endif
  wire u_p4_g55_o5, u_p4_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h05107288108b0905)) u_p4_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g55_o5), .O6(u_p4_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h05107288108b0905)) u_p4_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g55_o5), .o6(u_p4_g55_o6));
`endif
  wire u_p4_g56_o5, u_p4_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he183b273167c4d0c)) u_p4_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g56_o5), .O6(u_p4_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'he183b273167c4d0c)) u_p4_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g56_o5), .o6(u_p4_g56_o6));
`endif
  wire u_p4_g57_o5, u_p4_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h022c3a90edc2814e)) u_p4_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g57_o5), .O6(u_p4_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'h022c3a90edc2814e)) u_p4_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g57_o5), .o6(u_p4_g57_o6));
`endif
  wire u_p4_g58_o5, u_p4_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h18318156a04e04a1)) u_p4_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g58_o5), .O6(u_p4_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h18318156a04e04a1)) u_p4_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g58_o5), .o6(u_p4_g58_o6));
`endif
  wire u_p4_g59_o5, u_p4_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h06434b90e0108424)) u_p4_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g59_o5), .O6(u_p4_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'h06434b90e0108424)) u_p4_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g59_o5), .o6(u_p4_g59_o6));
`endif
  wire u_p4_g60_o5, u_p4_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01600241181f4500)) u_p4_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g60_o5), .O6(u_p4_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h01600241181f4500)) u_p4_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g60_o5), .o6(u_p4_g60_o6));
`endif
  wire u_p4_g61_o5, u_p4_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h80241470071b0183)) u_p4_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g61_o5), .O6(u_p4_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h80241470071b0183)) u_p4_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g61_o5), .o6(u_p4_g61_o6));
`endif
  wire u_p4_g62_o5, u_p4_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20d0208ac02b0800)) u_p4_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g62_o5), .O6(u_p4_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h20d0208ac02b0800)) u_p4_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g62_o5), .o6(u_p4_g62_o6));
`endif
  wire u_p4_g63_o5, u_p4_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0caa0802e1540105)) u_p4_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g63_o5), .O6(u_p4_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h0caa0802e1540105)) u_p4_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g63_o5), .o6(u_p4_g63_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0e34d132618b2c84)) u_p5_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g0_o5), .O6(u_p5_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h0e34d132618b2c84)) u_p5_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g0_o5), .o6(u_p5_g0_o6));
`endif
  wire u_p5_g1_o5, u_p5_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h691804630082d880)) u_p5_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g1_o5), .O6(u_p5_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h691804630082d880)) u_p5_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g1_o5), .o6(u_p5_g1_o6));
`endif
  wire u_p5_g2_o5, u_p5_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20d43a70590a440e)) u_p5_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g2_o5), .O6(u_p5_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h20d43a70590a440e)) u_p5_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g2_o5), .o6(u_p5_g2_o6));
`endif
  wire u_p5_g3_o5, u_p5_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h30bc0928014230d4)) u_p5_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g3_o5), .O6(u_p5_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h30bc0928014230d4)) u_p5_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g3_o5), .o6(u_p5_g3_o6));
`endif
  wire u_p5_g4_o5, u_p5_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8071c5050f002ad8)) u_p5_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g4_o5), .O6(u_p5_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h8071c5050f002ad8)) u_p5_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g4_o5), .o6(u_p5_g4_o6));
`endif
  wire u_p5_g5_o5, u_p5_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5072f000aa04021d)) u_p5_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g5_o5), .O6(u_p5_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h5072f000aa04021d)) u_p5_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g5_o5), .o6(u_p5_g5_o6));
`endif
  wire u_p5_g6_o5, u_p5_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2109862e88202090)) u_p5_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g6_o5), .O6(u_p5_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h2109862e88202090)) u_p5_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g6_o5), .o6(u_p5_g6_o6));
`endif
  wire u_p5_g7_o5, u_p5_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h29ae3202d440c8cd)) u_p5_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g7_o5), .O6(u_p5_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h29ae3202d440c8cd)) u_p5_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g7_o5), .o6(u_p5_g7_o6));
`endif
  wire u_p5_g8_o5, u_p5_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h74810c040b60c312)) u_p5_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g8_o5), .O6(u_p5_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'h74810c040b60c312)) u_p5_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g8_o5), .o6(u_p5_g8_o6));
`endif
  wire u_p5_g9_o5, u_p5_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h84c2379672180000)) u_p5_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g9_o5), .O6(u_p5_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'h84c2379672180000)) u_p5_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g9_o5), .o6(u_p5_g9_o6));
`endif
  wire u_p5_g10_o5, u_p5_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8940409956111b20)) u_p5_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g10_o5), .O6(u_p5_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h8940409956111b20)) u_p5_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g10_o5), .o6(u_p5_g10_o6));
`endif
  wire u_p5_g11_o5, u_p5_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4e217ed2909c0120)) u_p5_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g11_o5), .O6(u_p5_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h4e217ed2909c0120)) u_p5_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g11_o5), .o6(u_p5_g11_o6));
`endif
  wire u_p5_g12_o5, u_p5_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02658439b4902804)) u_p5_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g12_o5), .O6(u_p5_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'h02658439b4902804)) u_p5_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g12_o5), .o6(u_p5_g12_o6));
`endif
  wire u_p5_g13_o5, u_p5_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3d90518a40042a70)) u_p5_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g13_o5), .O6(u_p5_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h3d90518a40042a70)) u_p5_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g13_o5), .o6(u_p5_g13_o6));
`endif
  wire u_p5_g14_o5, u_p5_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf05960c800821303)) u_p5_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g14_o5), .O6(u_p5_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'hf05960c800821303)) u_p5_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g14_o5), .o6(u_p5_g14_o6));
`endif
  wire u_p5_g15_o5, u_p5_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00c010405420660e)) u_p5_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g15_o5), .O6(u_p5_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h00c010405420660e)) u_p5_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g15_o5), .o6(u_p5_g15_o6));
`endif
  wire u_p5_g16_o5, u_p5_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h805440785e2b3801)) u_p5_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g16_o5), .O6(u_p5_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h805440785e2b3801)) u_p5_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g16_o5), .o6(u_p5_g16_o6));
`endif
  wire u_p5_g17_o5, u_p5_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3d2ba06800804a90)) u_p5_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g17_o5), .O6(u_p5_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h3d2ba06800804a90)) u_p5_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g17_o5), .o6(u_p5_g17_o6));
`endif
  wire u_p5_g18_o5, u_p5_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h828c2ee02132001a)) u_p5_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g18_o5), .O6(u_p5_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'h828c2ee02132001a)) u_p5_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g18_o5), .o6(u_p5_g18_o6));
`endif
  wire u_p5_g19_o5, u_p5_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h60b843a01444385b)) u_p5_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g19_o5), .O6(u_p5_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h60b843a01444385b)) u_p5_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g19_o5), .o6(u_p5_g19_o6));
`endif
  wire u_p5_g20_o5, u_p5_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha731050910425862)) u_p5_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g20_o5), .O6(u_p5_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'ha731050910425862)) u_p5_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g20_o5), .o6(u_p5_g20_o6));
`endif
  wire u_p5_g21_o5, u_p5_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h42e418e70d012108)) u_p5_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g21_o5), .O6(u_p5_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h42e418e70d012108)) u_p5_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g21_o5), .o6(u_p5_g21_o6));
`endif
  wire u_p5_g22_o5, u_p5_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h29d1085fd6220080)) u_p5_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g22_o5), .O6(u_p5_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h29d1085fd6220080)) u_p5_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g22_o5), .o6(u_p5_g22_o6));
`endif
  wire u_p5_g23_o5, u_p5_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1f65534660920880)) u_p5_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g23_o5), .O6(u_p5_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h1f65534660920880)) u_p5_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g23_o5), .o6(u_p5_g23_o6));
`endif
  wire u_p5_g24_o5, u_p5_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h54104024a822bb93)) u_p5_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g24_o5), .O6(u_p5_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'h54104024a822bb93)) u_p5_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g24_o5), .o6(u_p5_g24_o6));
`endif
  wire u_p5_g25_o5, u_p5_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hafe0404c101c32a2)) u_p5_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g25_o5), .O6(u_p5_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'hafe0404c101c32a2)) u_p5_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g25_o5), .o6(u_p5_g25_o6));
`endif
  wire u_p5_g26_o5, u_p5_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h41204800221981df)) u_p5_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g26_o5), .O6(u_p5_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'h41204800221981df)) u_p5_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g26_o5), .o6(u_p5_g26_o6));
`endif
  wire u_p5_g27_o5, u_p5_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he8a08c61074f4388)) u_p5_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g27_o5), .O6(u_p5_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'he8a08c61074f4388)) u_p5_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g27_o5), .o6(u_p5_g27_o6));
`endif
  wire u_p5_g28_o5, u_p5_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c0b109bb3e04644)) u_p5_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g28_o5), .O6(u_p5_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c0b109bb3e04644)) u_p5_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g28_o5), .o6(u_p5_g28_o6));
`endif
  wire u_p5_g29_o5, u_p5_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h041873f2a1c00800)) u_p5_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g29_o5), .O6(u_p5_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'h041873f2a1c00800)) u_p5_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g29_o5), .o6(u_p5_g29_o6));
`endif
  wire u_p5_g30_o5, u_p5_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0013bb4786a044a0)) u_p5_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g30_o5), .O6(u_p5_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h0013bb4786a044a0)) u_p5_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g30_o5), .o6(u_p5_g30_o6));
`endif
  wire u_p5_g31_o5, u_p5_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h050f5b92e0e0a425)) u_p5_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g31_o5), .O6(u_p5_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h050f5b92e0e0a425)) u_p5_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g31_o5), .o6(u_p5_g31_o6));
`endif
  wire u_p5_g32_o5, u_p5_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8474497912833282)) u_p5_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g32_o5), .O6(u_p5_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'h8474497912833282)) u_p5_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g32_o5), .o6(u_p5_g32_o6));
`endif
  wire u_p5_g33_o5, u_p5_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf13b144802842bb1)) u_p5_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g33_o5), .O6(u_p5_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'hf13b144802842bb1)) u_p5_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g33_o5), .o6(u_p5_g33_o6));
`endif
  wire u_p5_g34_o5, u_p5_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hca81c6413536091a)) u_p5_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g34_o5), .O6(u_p5_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'hca81c6413536091a)) u_p5_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g34_o5), .o6(u_p5_g34_o6));
`endif
  wire u_p5_g35_o5, u_p5_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h80ba06962b012029)) u_p5_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g35_o5), .O6(u_p5_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'h80ba06962b012029)) u_p5_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g35_o5), .o6(u_p5_g35_o6));
`endif
  wire u_p5_g36_o5, u_p5_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h38819613424a01c4)) u_p5_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g36_o5), .O6(u_p5_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h38819613424a01c4)) u_p5_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g36_o5), .o6(u_p5_g36_o6));
`endif
  wire u_p5_g37_o5, u_p5_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0d00728862a20032)) u_p5_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g37_o5), .O6(u_p5_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h0d00728862a20032)) u_p5_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g37_o5), .o6(u_p5_g37_o6));
`endif
  wire u_p5_g38_o5, u_p5_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8011ca1643023468)) u_p5_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g38_o5), .O6(u_p5_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h8011ca1643023468)) u_p5_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g38_o5), .o6(u_p5_g38_o6));
`endif
  wire u_p5_g39_o5, u_p5_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h28cc480b42002104)) u_p5_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g39_o5), .O6(u_p5_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'h28cc480b42002104)) u_p5_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g39_o5), .o6(u_p5_g39_o6));
`endif
  wire u_p5_g40_o5, u_p5_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h21809292d0550444)) u_p5_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g40_o5), .O6(u_p5_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h21809292d0550444)) u_p5_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g40_o5), .o6(u_p5_g40_o6));
`endif
  wire u_p5_g41_o5, u_p5_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0004129065e3890c)) u_p5_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g41_o5), .O6(u_p5_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h0004129065e3890c)) u_p5_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g41_o5), .o6(u_p5_g41_o6));
`endif
  wire u_p5_g42_o5, u_p5_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9072a91e4d880620)) u_p5_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g42_o5), .O6(u_p5_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h9072a91e4d880620)) u_p5_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g42_o5), .o6(u_p5_g42_o6));
`endif
  wire u_p5_g43_o5, u_p5_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h07042188c0721651)) u_p5_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g43_o5), .O6(u_p5_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'h07042188c0721651)) u_p5_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g43_o5), .o6(u_p5_g43_o6));
`endif
  wire u_p5_g44_o5, u_p5_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h004c10b145904344)) u_p5_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g44_o5), .O6(u_p5_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h004c10b145904344)) u_p5_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g44_o5), .o6(u_p5_g44_o6));
`endif
  wire u_p5_g45_o5, u_p5_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5d17a00780804480)) u_p5_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g45_o5), .O6(u_p5_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h5d17a00780804480)) u_p5_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g45_o5), .o6(u_p5_g45_o6));
`endif
  wire u_p5_g46_o5, u_p5_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4004322320e1cc18)) u_p5_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g46_o5), .O6(u_p5_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'h4004322320e1cc18)) u_p5_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g46_o5), .o6(u_p5_g46_o6));
`endif
  wire u_p5_g47_o5, u_p5_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h108a0c80ae016317)) u_p5_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g47_o5), .O6(u_p5_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h108a0c80ae016317)) u_p5_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g47_o5), .o6(u_p5_g47_o6));
`endif
  wire u_p5_g48_o5, u_p5_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4581a6fdba464902)) u_p5_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g48_o5), .O6(u_p5_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h4581a6fdba464902)) u_p5_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g48_o5), .o6(u_p5_g48_o6));
`endif
  wire u_p5_g49_o5, u_p5_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02e05eb571078048)) u_p5_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g49_o5), .O6(u_p5_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'h02e05eb571078048)) u_p5_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g49_o5), .o6(u_p5_g49_o6));
`endif
  wire u_p5_g50_o5, u_p5_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1d36021ee248b1e0)) u_p5_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g50_o5), .O6(u_p5_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h1d36021ee248b1e0)) u_p5_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g50_o5), .o6(u_p5_g50_o6));
`endif
  wire u_p5_g51_o5, u_p5_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3c21ba53c15e41a8)) u_p5_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g51_o5), .O6(u_p5_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'h3c21ba53c15e41a8)) u_p5_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g51_o5), .o6(u_p5_g51_o6));
`endif
  wire u_p5_g52_o5, u_p5_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h91011ec862004102)) u_p5_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g52_o5), .O6(u_p5_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h91011ec862004102)) u_p5_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g52_o5), .o6(u_p5_g52_o6));
`endif
  wire u_p5_g53_o5, u_p5_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h180f009022700323)) u_p5_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g53_o5), .O6(u_p5_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h180f009022700323)) u_p5_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g53_o5), .o6(u_p5_g53_o6));
`endif
  wire u_p5_g54_o5, u_p5_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01c0c0424c0e1220)) u_p5_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g54_o5), .O6(u_p5_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h01c0c0424c0e1220)) u_p5_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g54_o5), .o6(u_p5_g54_o6));
`endif
  wire u_p5_g55_o5, u_p5_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc020143934850900)) u_p5_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g55_o5), .O6(u_p5_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'hc020143934850900)) u_p5_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g55_o5), .o6(u_p5_g55_o6));
`endif
  wire u_p5_g56_o5, u_p5_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h161405048909b2d3)) u_p5_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g56_o5), .O6(u_p5_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'h161405048909b2d3)) u_p5_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g56_o5), .o6(u_p5_g56_o6));
`endif
  wire u_p5_g57_o5, u_p5_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf8d2c947002c30b0)) u_p5_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g57_o5), .O6(u_p5_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'hf8d2c947002c30b0)) u_p5_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g57_o5), .o6(u_p5_g57_o6));
`endif
  wire u_p5_g58_o5, u_p5_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha28802211070a10e)) u_p5_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g58_o5), .O6(u_p5_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'ha28802211070a10e)) u_p5_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g58_o5), .o6(u_p5_g58_o6));
`endif
  wire u_p5_g59_o5, u_p5_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha940c01506090382)) u_p5_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g59_o5), .O6(u_p5_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'ha940c01506090382)) u_p5_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g59_o5), .o6(u_p5_g59_o6));
`endif
  wire u_p5_g60_o5, u_p5_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2000c000840114a0)) u_p5_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g60_o5), .O6(u_p5_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h2000c000840114a0)) u_p5_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g60_o5), .o6(u_p5_g60_o6));
`endif
  wire u_p5_g61_o5, u_p5_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3044c929052b2612)) u_p5_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g61_o5), .O6(u_p5_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h3044c929052b2612)) u_p5_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g61_o5), .o6(u_p5_g61_o6));
`endif
  wire u_p5_g62_o5, u_p5_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha2a9482a1014a090)) u_p5_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g62_o5), .O6(u_p5_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'ha2a9482a1014a090)) u_p5_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g62_o5), .o6(u_p5_g62_o6));
`endif
  wire u_p5_g63_o5, u_p5_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h99c9420d20201052)) u_p5_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g63_o5), .O6(u_p5_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h99c9420d20201052)) u_p5_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g63_o5), .o6(u_p5_g63_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'he9821c050238a120)) u_p6_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g0_o5), .O6(u_p6_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'he9821c050238a120)) u_p6_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g0_o5), .o6(u_p6_g0_o6));
`endif
  wire u_p6_g1_o5, u_p6_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h140c609222509c05)) u_p6_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g1_o5), .O6(u_p6_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h140c609222509c05)) u_p6_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g1_o5), .o6(u_p6_g1_o6));
`endif
  wire u_p6_g2_o5, u_p6_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a4165dc759a0a20)) u_p6_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g2_o5), .O6(u_p6_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a4165dc759a0a20)) u_p6_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g2_o5), .o6(u_p6_g2_o6));
`endif
  wire u_p6_g3_o5, u_p6_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h07407096f8288800)) u_p6_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g3_o5), .O6(u_p6_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h07407096f8288800)) u_p6_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g3_o5), .o6(u_p6_g3_o6));
`endif
  wire u_p6_g4_o5, u_p6_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h000241000e6080c0)) u_p6_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g4_o5), .O6(u_p6_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h000241000e6080c0)) u_p6_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g4_o5), .o6(u_p6_g4_o6));
`endif
  wire u_p6_g5_o5, u_p6_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc052d04013840118)) u_p6_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g5_o5), .O6(u_p6_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'hc052d04013840118)) u_p6_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g5_o5), .o6(u_p6_g5_o6));
`endif
  wire u_p6_g6_o5, u_p6_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0114a940d8c84480)) u_p6_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g6_o5), .O6(u_p6_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h0114a940d8c84480)) u_p6_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g6_o5), .o6(u_p6_g6_o6));
`endif
  wire u_p6_g7_o5, u_p6_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h24287e1008458008)) u_p6_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g7_o5), .O6(u_p6_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h24287e1008458008)) u_p6_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g7_o5), .o6(u_p6_g7_o6));
`endif
  wire u_p6_g8_o5, u_p6_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha9e85e0304150020)) u_p6_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g8_o5), .O6(u_p6_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'ha9e85e0304150020)) u_p6_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g8_o5), .o6(u_p6_g8_o6));
`endif
  wire u_p6_g9_o5, u_p6_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h800c40902ff09947)) u_p6_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g9_o5), .O6(u_p6_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'h800c40902ff09947)) u_p6_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g9_o5), .o6(u_p6_g9_o6));
`endif
  wire u_p6_g10_o5, u_p6_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9260b5c925150a00)) u_p6_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g10_o5), .O6(u_p6_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h9260b5c925150a00)) u_p6_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g10_o5), .o6(u_p6_g10_o6));
`endif
  wire u_p6_g11_o5, u_p6_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0518219ef8229c01)) u_p6_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g11_o5), .O6(u_p6_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h0518219ef8229c01)) u_p6_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g11_o5), .o6(u_p6_g11_o6));
`endif
  wire u_p6_g12_o5, u_p6_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00090450a4304200)) u_p6_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g12_o5), .O6(u_p6_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'h00090450a4304200)) u_p6_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g12_o5), .o6(u_p6_g12_o6));
`endif
  wire u_p6_g13_o5, u_p6_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1b0d2850e4000101)) u_p6_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g13_o5), .O6(u_p6_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h1b0d2850e4000101)) u_p6_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g13_o5), .o6(u_p6_g13_o6));
`endif
  wire u_p6_g14_o5, u_p6_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5232024000442c08)) u_p6_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g14_o5), .O6(u_p6_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h5232024000442c08)) u_p6_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g14_o5), .o6(u_p6_g14_o6));
`endif
  wire u_p6_g15_o5, u_p6_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02013106c9124a00)) u_p6_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g15_o5), .O6(u_p6_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h02013106c9124a00)) u_p6_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g15_o5), .o6(u_p6_g15_o6));
`endif
  wire u_p6_g16_o5, u_p6_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha9ea5a131615a52c)) u_p6_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g16_o5), .O6(u_p6_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'ha9ea5a131615a52c)) u_p6_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g16_o5), .o6(u_p6_g16_o6));
`endif
  wire u_p6_g17_o5, u_p6_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h001c4af2ffe19505)) u_p6_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g17_o5), .O6(u_p6_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h001c4af2ffe19505)) u_p6_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g17_o5), .o6(u_p6_g17_o6));
`endif
  wire u_p6_g18_o5, u_p6_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2173b17ecc8c4680)) u_p6_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g18_o5), .O6(u_p6_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'h2173b17ecc8c4680)) u_p6_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g18_o5), .o6(u_p6_g18_o6));
`endif
  wire u_p6_g19_o5, u_p6_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h134d1b9ee8228421)) u_p6_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g19_o5), .O6(u_p6_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h134d1b9ee8228421)) u_p6_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g19_o5), .o6(u_p6_g19_o6));
`endif
  wire u_p6_g20_o5, u_p6_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h44b49451800a2980)) u_p6_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g20_o5), .O6(u_p6_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'h44b49451800a2980)) u_p6_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g20_o5), .o6(u_p6_g20_o6));
`endif
  wire u_p6_g21_o5, u_p6_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0380840320216300)) u_p6_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g21_o5), .O6(u_p6_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h0380840320216300)) u_p6_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g21_o5), .o6(u_p6_g21_o6));
`endif
  wire u_p6_g22_o5, u_p6_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8c9100425126bb80)) u_p6_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g22_o5), .O6(u_p6_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h8c9100425126bb80)) u_p6_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g22_o5), .o6(u_p6_g22_o6));
`endif
  wire u_p6_g23_o5, u_p6_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8604210d00008830)) u_p6_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g23_o5), .O6(u_p6_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h8604210d00008830)) u_p6_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g23_o5), .o6(u_p6_g23_o6));
`endif
  wire u_p6_g24_o5, u_p6_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1795a4a488425853)) u_p6_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g24_o5), .O6(u_p6_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'h1795a4a488425853)) u_p6_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g24_o5), .o6(u_p6_g24_o6));
`endif
  wire u_p6_g25_o5, u_p6_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8ee0a506201c00f8)) u_p6_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g25_o5), .O6(u_p6_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h8ee0a506201c00f8)) u_p6_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g25_o5), .o6(u_p6_g25_o6));
`endif
  wire u_p6_g26_o5, u_p6_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4c8e06800231b16e)) u_p6_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g26_o5), .O6(u_p6_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'h4c8e06800231b16e)) u_p6_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g26_o5), .o6(u_p6_g26_o6));
`endif
  wire u_p6_g27_o5, u_p6_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6862ec61038d038e)) u_p6_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g27_o5), .O6(u_p6_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h6862ec61038d038e)) u_p6_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g27_o5), .o6(u_p6_g27_o6));
`endif
  wire u_p6_g28_o5, u_p6_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0221248070c04057)) u_p6_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g28_o5), .O6(u_p6_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'h0221248070c04057)) u_p6_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g28_o5), .o6(u_p6_g28_o6));
`endif
  wire u_p6_g29_o5, u_p6_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h701311610520640a)) u_p6_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g29_o5), .O6(u_p6_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'h701311610520640a)) u_p6_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g29_o5), .o6(u_p6_g29_o6));
`endif
  wire u_p6_g30_o5, u_p6_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h07103968d06a0610)) u_p6_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g30_o5), .O6(u_p6_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h07103968d06a0610)) u_p6_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g30_o5), .o6(u_p6_g30_o6));
`endif
  wire u_p6_g31_o5, u_p6_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hda28564505022810)) u_p6_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g31_o5), .O6(u_p6_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'hda28564505022810)) u_p6_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g31_o5), .o6(u_p6_g31_o6));
`endif
  wire u_p6_g32_o5, u_p6_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h07992088a8644803)) u_p6_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g32_o5), .O6(u_p6_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'h07992088a8644803)) u_p6_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g32_o5), .o6(u_p6_g32_o6));
`endif
  wire u_p6_g33_o5, u_p6_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0ac05907712fa468)) u_p6_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g33_o5), .O6(u_p6_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'h0ac05907712fa468)) u_p6_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g33_o5), .o6(u_p6_g33_o6));
`endif
  wire u_p6_g34_o5, u_p6_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h343608100a809565)) u_p6_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g34_o5), .O6(u_p6_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'h343608100a809565)) u_p6_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g34_o5), .o6(u_p6_g34_o6));
`endif
  wire u_p6_g35_o5, u_p6_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb900ac6900390390)) u_p6_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g35_o5), .O6(u_p6_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'hb900ac6900390390)) u_p6_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g35_o5), .o6(u_p6_g35_o6));
`endif
  wire u_p6_g36_o5, u_p6_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h788306008748c149)) u_p6_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g36_o5), .O6(u_p6_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h788306008748c149)) u_p6_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g36_o5), .o6(u_p6_g36_o6));
`endif
  wire u_p6_g37_o5, u_p6_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0442e09030200865)) u_p6_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g37_o5), .O6(u_p6_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h0442e09030200865)) u_p6_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g37_o5), .o6(u_p6_g37_o6));
`endif
  wire u_p6_g38_o5, u_p6_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h80a00910505b0062)) u_p6_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g38_o5), .O6(u_p6_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h80a00910505b0062)) u_p6_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g38_o5), .o6(u_p6_g38_o6));
`endif
  wire u_p6_g39_o5, u_p6_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c43400040988846)) u_p6_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g39_o5), .O6(u_p6_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c43400040988846)) u_p6_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g39_o5), .o6(u_p6_g39_o6));
`endif
  wire u_p6_g40_o5, u_p6_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h16813080a864cc59)) u_p6_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g40_o5), .O6(u_p6_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h16813080a864cc59)) u_p6_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g40_o5), .o6(u_p6_g40_o6));
`endif
  wire u_p6_g41_o5, u_p6_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h06d0bb17392f0468)) u_p6_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g41_o5), .O6(u_p6_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h06d0bb17392f0468)) u_p6_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g41_o5), .o6(u_p6_g41_o6));
`endif
  wire u_p6_g42_o5, u_p6_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h243e0218d241f5e6)) u_p6_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g42_o5), .O6(u_p6_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h243e0218d241f5e6)) u_p6_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g42_o5), .o6(u_p6_g42_o6));
`endif
  wire u_p6_g43_o5, u_p6_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3a00f02901780796)) u_p6_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g43_o5), .O6(u_p6_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'h3a00f02901780796)) u_p6_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g43_o5), .o6(u_p6_g43_o6));
`endif
  wire u_p6_g44_o5, u_p6_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10a7402d0a10b192)) u_p6_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g44_o5), .O6(u_p6_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h10a7402d0a10b192)) u_p6_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g44_o5), .o6(u_p6_g44_o6));
`endif
  wire u_p6_g45_o5, u_p6_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h504001c0213a3614)) u_p6_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g45_o5), .O6(u_p6_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h504001c0213a3614)) u_p6_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g45_o5), .o6(u_p6_g45_o6));
`endif
  wire u_p6_g46_o5, u_p6_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8b000505200ef870)) u_p6_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g46_o5), .O6(u_p6_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'h8b000505200ef870)) u_p6_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g46_o5), .o6(u_p6_g46_o6));
`endif
  wire u_p6_g47_o5, u_p6_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h21c000055c109842)) u_p6_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g47_o5), .O6(u_p6_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h21c000055c109842)) u_p6_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g47_o5), .o6(u_p6_g47_o6));
`endif
  wire u_p6_g48_o5, u_p6_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0591a2e0a8664902)) u_p6_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g48_o5), .O6(u_p6_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h0591a2e0a8664902)) u_p6_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g48_o5), .o6(u_p6_g48_o6));
`endif
  wire u_p6_g49_o5, u_p6_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02e07595f91e804a)) u_p6_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g49_o5), .O6(u_p6_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'h02e07595f91e804a)) u_p6_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g49_o5), .o6(u_p6_g49_o6));
`endif
  wire u_p6_g50_o5, u_p6_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3533021cc20c3163)) u_p6_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g50_o5), .O6(u_p6_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h3533021cc20c3163)) u_p6_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g50_o5), .o6(u_p6_g50_o6));
`endif
  wire u_p6_g51_o5, u_p6_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2a20bc49019c0180)) u_p6_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g51_o5), .O6(u_p6_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'h2a20bc49019c0180)) u_p6_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g51_o5), .o6(u_p6_g51_o6));
`endif
  wire u_p6_g52_o5, u_p6_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha038040515810220)) u_p6_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g52_o5), .O6(u_p6_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'ha038040515810220)) u_p6_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g52_o5), .o6(u_p6_g52_o6));
`endif
  wire u_p6_g53_o5, u_p6_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hdc12103820a04a41)) u_p6_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g53_o5), .O6(u_p6_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'hdc12103820a04a41)) u_p6_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g53_o5), .o6(u_p6_g53_o6));
`endif
  wire u_p6_g54_o5, u_p6_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01021432c8f0a800)) u_p6_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g54_o5), .O6(u_p6_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h01021432c8f0a800)) u_p6_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g54_o5), .o6(u_p6_g54_o6));
`endif
  wire u_p6_g55_o5, u_p6_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h008ca10661735a00)) u_p6_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g55_o5), .O6(u_p6_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h008ca10661735a00)) u_p6_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g55_o5), .o6(u_p6_g55_o6));
`endif
  wire u_p6_g56_o5, u_p6_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hac424b0042a9a069)) u_p6_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g56_o5), .O6(u_p6_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'hac424b0042a9a069)) u_p6_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g56_o5), .o6(u_p6_g56_o6));
`endif
  wire u_p6_g57_o5, u_p6_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h740f80008ae05d2c)) u_p6_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g57_o5), .O6(u_p6_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'h740f80008ae05d2c)) u_p6_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g57_o5), .o6(u_p6_g57_o6));
`endif
  wire u_p6_g58_o5, u_p6_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8af1b95631060080)) u_p6_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g58_o5), .O6(u_p6_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h8af1b95631060080)) u_p6_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g58_o5), .o6(u_p6_g58_o6));
`endif
  wire u_p6_g59_o5, u_p6_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h011243883800bc40)) u_p6_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g59_o5), .O6(u_p6_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'h011243883800bc40)) u_p6_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g59_o5), .o6(u_p6_g59_o6));
`endif
  wire u_p6_g60_o5, u_p6_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h541b1d840840402b)) u_p6_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g60_o5), .O6(u_p6_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h541b1d840840402b)) u_p6_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g60_o5), .o6(u_p6_g60_o6));
`endif
  wire u_p6_g61_o5, u_p6_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h44420154a0141000)) u_p6_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g61_o5), .O6(u_p6_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h44420154a0141000)) u_p6_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g61_o5), .o6(u_p6_g61_o6));
`endif
  wire u_p6_g62_o5, u_p6_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1525480902c032c0)) u_p6_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g62_o5), .O6(u_p6_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h1525480902c032c0)) u_p6_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g62_o5), .o6(u_p6_g62_o6));
`endif
  wire u_p6_g63_o5, u_p6_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4300200010300980)) u_p6_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g63_o5), .O6(u_p6_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h4300200010300980)) u_p6_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g63_o5), .o6(u_p6_g63_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h8a00485210090484)) u_p7_g0 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g0_o5), .O6(u_p7_g0_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a00485210090484)) u_p7_g0 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g0_o5), .o6(u_p7_g0_o6));
`endif
  wire u_p7_g1_o5, u_p7_g1_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h681d040316c01904)) u_p7_g1 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g1_o5), .O6(u_p7_g1_o6));
`else
  lut6_trit_cell #(.INIT(64'h681d040316c01904)) u_p7_g1 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g1_o5), .o6(u_p7_g1_o6));
`endif
  wire u_p7_g2_o5, u_p7_g2_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha2f0a17001040408)) u_p7_g2 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g2_o5), .O6(u_p7_g2_o6));
`else
  lut6_trit_cell #(.INIT(64'ha2f0a17001040408)) u_p7_g2 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g2_o5), .o6(u_p7_g2_o6));
`endif
  wire u_p7_g3_o5, u_p7_g3_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h16354380a9c03013)) u_p7_g3 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g3_o5), .O6(u_p7_g3_o6));
`else
  lut6_trit_cell #(.INIT(64'h16354380a9c03013)) u_p7_g3 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g3_o5), .o6(u_p7_g3_o6));
`endif
  wire u_p7_g4_o5, u_p7_g4_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5120a8a808020140)) u_p7_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g4_o5), .O6(u_p7_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h5120a8a808020140)) u_p7_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g4_o5), .o6(u_p7_g4_o6));
`endif
  wire u_p7_g5_o5, u_p7_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0200058870518840)) u_p7_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g5_o5), .O6(u_p7_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0200058870518840)) u_p7_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g5_o5), .o6(u_p7_g5_o6));
`endif
  wire u_p7_g6_o5, u_p7_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8044208054330836)) u_p7_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g6_o5), .O6(u_p7_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h8044208054330836)) u_p7_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g6_o5), .o6(u_p7_g6_o6));
`endif
  wire u_p7_g7_o5, u_p7_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c20b0e600c30101)) u_p7_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g7_o5), .O6(u_p7_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c20b0e600c30101)) u_p7_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g7_o5), .o6(u_p7_g7_o6));
`endif
  wire u_p7_g8_o5, u_p7_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h558008a0aa0cd11b)) u_p7_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g8_o5), .O6(u_p7_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'h558008a0aa0cd11b)) u_p7_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g8_o5), .o6(u_p7_g8_o6));
`endif
  wire u_p7_g9_o5, u_p7_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h03c027ce781d8800)) u_p7_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g9_o5), .O6(u_p7_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'h03c027ce781d8800)) u_p7_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g9_o5), .o6(u_p7_g9_o6));
`endif
  wire u_p7_g10_o5, u_p7_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h886244885009bb62)) u_p7_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g10_o5), .O6(u_p7_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h886244885009bb62)) u_p7_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g10_o5), .o6(u_p7_g10_o6));
`endif
  wire u_p7_g11_o5, u_p7_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6e217cc0119e0108)) u_p7_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g11_o5), .O6(u_p7_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h6e217cc0119e0108)) u_p7_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g11_o5), .o6(u_p7_g11_o6));
`endif
  wire u_p7_g12_o5, u_p7_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h49802efc205b4103)) u_p7_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g12_o5), .O6(u_p7_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'h49802efc205b4103)) u_p7_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g12_o5), .o6(u_p7_g12_o6));
`endif
  wire u_p7_g13_o5, u_p7_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h012d113844504800)) u_p7_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g13_o5), .O6(u_p7_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h012d113844504800)) u_p7_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g13_o5), .o6(u_p7_g13_o6));
`endif
  wire u_p7_g14_o5, u_p7_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8888508061028c72)) u_p7_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g14_o5), .O6(u_p7_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h8888508061028c72)) u_p7_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g14_o5), .o6(u_p7_g14_o6));
`endif
  wire u_p7_g15_o5, u_p7_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h504180e920bc3b02)) u_p7_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g15_o5), .O6(u_p7_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h504180e920bc3b02)) u_p7_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g15_o5), .o6(u_p7_g15_o6));
`endif
  wire u_p7_g16_o5, u_p7_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha8109332470a60c4)) u_p7_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g16_o5), .O6(u_p7_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'ha8109332470a60c4)) u_p7_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g16_o5), .o6(u_p7_g16_o6));
`endif
  wire u_p7_g17_o5, u_p7_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1c3db1b082c04804)) u_p7_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g17_o5), .O6(u_p7_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h1c3db1b082c04804)) u_p7_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g17_o5), .o6(u_p7_g17_o6));
`endif
  wire u_p7_g18_o5, u_p7_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hbac181c701261020)) u_p7_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g18_o5), .O6(u_p7_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'hbac181c701261020)) u_p7_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g18_o5), .o6(u_p7_g18_o6));
`endif
  wire u_p7_g19_o5, u_p7_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h03ab43a098003c55)) u_p7_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g19_o5), .O6(u_p7_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h03ab43a098003c55)) u_p7_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g19_o5), .o6(u_p7_g19_o6));
`endif
  wire u_p7_g20_o5, u_p7_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00830010e624a001)) u_p7_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g20_o5), .O6(u_p7_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'h00830010e624a001)) u_p7_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g20_o5), .o6(u_p7_g20_o6));
`endif
  wire u_p7_g21_o5, u_p7_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4030330020808840)) u_p7_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g21_o5), .O6(u_p7_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h4030330020808840)) u_p7_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g21_o5), .o6(u_p7_g21_o6));
`endif
  wire u_p7_g22_o5, u_p7_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1101421704a404a0)) u_p7_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g22_o5), .O6(u_p7_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h1101421704a404a0)) u_p7_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g22_o5), .o6(u_p7_g22_o6));
`endif
  wire u_p7_g23_o5, u_p7_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h010601304060e60c)) u_p7_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g23_o5), .O6(u_p7_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h010601304060e60c)) u_p7_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g23_o5), .o6(u_p7_g23_o6));
`endif
  wire u_p7_g24_o5, u_p7_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h814f402c6a90a1c2)) u_p7_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g24_o5), .O6(u_p7_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'h814f402c6a90a1c2)) u_p7_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g24_o5), .o6(u_p7_g24_o6));
`endif
  wire u_p7_g25_o5, u_p7_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h842a806c18907793)) u_p7_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g25_o5), .O6(u_p7_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h842a806c18907793)) u_p7_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g25_o5), .o6(u_p7_g25_o6));
`endif
  wire u_p7_g26_o5, u_p7_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h80e03b60741b8098)) u_p7_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g26_o5), .O6(u_p7_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'h80e03b60741b8098)) u_p7_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g26_o5), .o6(u_p7_g26_o6));
`endif
  wire u_p7_g27_o5, u_p7_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h29b844648047880b)) u_p7_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g27_o5), .O6(u_p7_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h29b844648047880b)) u_p7_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g27_o5), .o6(u_p7_g27_o6));
`endif
  wire u_p7_g28_o5, u_p7_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4848400000b50484)) u_p7_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g28_o5), .O6(u_p7_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'h4848400000b50484)) u_p7_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g28_o5), .o6(u_p7_g28_o6));
`endif
  wire u_p7_g29_o5, u_p7_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4606020120911832)) u_p7_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g29_o5), .O6(u_p7_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'h4606020120911832)) u_p7_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g29_o5), .o6(u_p7_g29_o6));
`endif
  wire u_p7_g30_o5, u_p7_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2810011202e4cae9)) u_p7_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g30_o5), .O6(u_p7_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h2810011202e4cae9)) u_p7_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g30_o5), .o6(u_p7_g30_o6));
`endif
  wire u_p7_g31_o5, u_p7_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0508000ef2652510)) u_p7_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g31_o5), .O6(u_p7_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h0508000ef2652510)) u_p7_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g31_o5), .o6(u_p7_g31_o6));
`endif
  wire u_p7_g32_o5, u_p7_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00821062404cac0c)) u_p7_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g32_o5), .O6(u_p7_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'h00821062404cac0c)) u_p7_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g32_o5), .o6(u_p7_g32_o6));
`endif
  wire u_p7_g33_o5, u_p7_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h401403a2b22b504c)) u_p7_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g33_o5), .O6(u_p7_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'h401403a2b22b504c)) u_p7_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g33_o5), .o6(u_p7_g33_o6));
`endif
  wire u_p7_g34_o5, u_p7_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h26100b1440004440)) u_p7_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g34_o5), .O6(u_p7_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'h26100b1440004440)) u_p7_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g34_o5), .o6(u_p7_g34_o6));
`endif
  wire u_p7_g35_o5, u_p7_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00800009d8306a54)) u_p7_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g35_o5), .O6(u_p7_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'h00800009d8306a54)) u_p7_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g35_o5), .o6(u_p7_g35_o6));
`endif
  wire u_p7_g36_o5, u_p7_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h458216420261e114)) u_p7_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g36_o5), .O6(u_p7_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h458216420261e114)) u_p7_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g36_o5), .o6(u_p7_g36_o6));
`endif
  wire u_p7_g37_o5, u_p7_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h04212092530c8008)) u_p7_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g37_o5), .O6(u_p7_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h04212092530c8008)) u_p7_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g37_o5), .o6(u_p7_g37_o6));
`endif
  wire u_p7_g38_o5, u_p7_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0044281842011420)) u_p7_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g38_o5), .O6(u_p7_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h0044281842011420)) u_p7_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g38_o5), .o6(u_p7_g38_o6));
`endif
  wire u_p7_g39_o5, u_p7_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h018742088038a120)) u_p7_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g39_o5), .O6(u_p7_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'h018742088038a120)) u_p7_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g39_o5), .o6(u_p7_g39_o6));
`endif
  wire u_p7_g40_o5, u_p7_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h69e0f252141605ac)) u_p7_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g40_o5), .O6(u_p7_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h69e0f252141605ac)) u_p7_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g40_o5), .o6(u_p7_g40_o6));
`endif
  wire u_p7_g41_o5, u_p7_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h000c62b0ff728147)) u_p7_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g41_o5), .O6(u_p7_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h000c62b0ff728147)) u_p7_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g41_o5), .o6(u_p7_g41_o6));
`endif
  wire u_p7_g42_o5, u_p7_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2172b9becc094641)) u_p7_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g42_o5), .O6(u_p7_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h2172b9becc094641)) u_p7_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g42_o5), .o6(u_p7_g42_o6));
`endif
  wire u_p7_g43_o5, u_p7_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h03452b08c0aa9441)) u_p7_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g43_o5), .O6(u_p7_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'h03452b08c0aa9441)) u_p7_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g43_o5), .o6(u_p7_g43_o6));
`endif
  wire u_p7_g44_o5, u_p7_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8c824a282068b190)) u_p7_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g44_o5), .O6(u_p7_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h8c824a282068b190)) u_p7_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g44_o5), .o6(u_p7_g44_o6));
`endif
  wire u_p7_g45_o5, u_p7_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb402458109399a44)) u_p7_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g45_o5), .O6(u_p7_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'hb402458109399a44)) u_p7_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g45_o5), .o6(u_p7_g45_o6));
`endif
  wire u_p7_g46_o5, u_p7_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h85a0405e624f1a21)) u_p7_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g46_o5), .O6(u_p7_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'h85a0405e624f1a21)) u_p7_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g46_o5), .o6(u_p7_g46_o6));
`endif
  wire u_p7_g47_o5, u_p7_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0e404910d01a0208)) u_p7_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g47_o5), .O6(u_p7_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h0e404910d01a0208)) u_p7_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g47_o5), .o6(u_p7_g47_o6));
`endif
  wire u_p7_g48_o5, u_p7_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h141d0184e960525b)) u_p7_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g48_o5), .O6(u_p7_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h141d0184e960525b)) u_p7_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g48_o5), .o6(u_p7_g48_o6));
`endif
  wire u_p7_g49_o5, u_p7_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8653c905080c2092)) u_p7_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g49_o5), .O6(u_p7_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'h8653c905080c2092)) u_p7_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g49_o5), .o6(u_p7_g49_o6));
`endif
  wire u_p7_g50_o5, u_p7_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h850a0a010ac0b166)) u_p7_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g50_o5), .O6(u_p7_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h850a0a010ac0b166)) u_p7_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g50_o5), .o6(u_p7_g50_o6));
`endif
  wire u_p7_g51_o5, u_p7_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'heb44e42104aa018a)) u_p7_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g51_o5), .O6(u_p7_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'heb44e42104aa018a)) u_p7_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g51_o5), .o6(u_p7_g51_o6));
`endif
  wire u_p7_g52_o5, u_p7_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h412d345f10528b00)) u_p7_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g52_o5), .O6(u_p7_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h412d345f10528b00)) u_p7_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g52_o5), .o6(u_p7_g52_o6));
`endif
  wire u_p7_g53_o5, u_p7_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0af0195cf40080a0)) u_p7_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g53_o5), .O6(u_p7_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h0af0195cf40080a0)) u_p7_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g53_o5), .o6(u_p7_g53_o6));
`endif
  wire u_p7_g54_o5, u_p7_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4306248080e14012)) u_p7_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g54_o5), .O6(u_p7_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h4306248080e14012)) u_p7_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g54_o5), .o6(u_p7_g54_o6));
`endif
  wire u_p7_g55_o5, u_p7_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c69104041860021)) u_p7_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g55_o5), .O6(u_p7_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c69104041860021)) u_p7_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g55_o5), .o6(u_p7_g55_o6));
`endif
  wire u_p7_g56_o5, u_p7_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0d9bb2b312644508)) u_p7_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g56_o5), .O6(u_p7_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'h0d9bb2b312644508)) u_p7_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g56_o5), .o6(u_p7_g56_o6));
`endif
  wire u_p7_g57_o5, u_p7_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h04043491e8d3894e)) u_p7_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g57_o5), .O6(u_p7_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'h04043491e8d3894e)) u_p7_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g57_o5), .o6(u_p7_g57_o6));
`endif
  wire u_p7_g58_o5, u_p7_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3551891ec20c32e1)) u_p7_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g58_o5), .O6(u_p7_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h3551891ec20c32e1)) u_p7_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g58_o5), .o6(u_p7_g58_o6));
`endif
  wire u_p7_g59_o5, u_p7_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2b030a49901cc414)) u_p7_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g59_o5), .O6(u_p7_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'h2b030a49901cc414)) u_p7_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g59_o5), .o6(u_p7_g59_o6));
`endif
  wire u_p7_g60_o5, u_p7_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6369208180000814)) u_p7_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g60_o5), .O6(u_p7_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h6369208180000814)) u_p7_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g60_o5), .o6(u_p7_g60_o6));
`endif
  wire u_p7_g61_o5, u_p7_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4604090831b206a1)) u_p7_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g61_o5), .O6(u_p7_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h4604090831b206a1)) u_p7_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g61_o5), .o6(u_p7_g61_o6));
`endif
  wire u_p7_g62_o5, u_p7_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h036a086000101216)) u_p7_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g62_o5), .O6(u_p7_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h036a086000101216)) u_p7_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g62_o5), .o6(u_p7_g62_o6));
`endif
  wire u_p7_g63_o5, u_p7_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha43c234058001004)) u_p7_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g63_o5), .O6(u_p7_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'ha43c234058001004)) u_p7_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g63_o5), .o6(u_p7_g63_o6));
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
    if (advance)
      for (k = 0; k < P; k = k + 1)
        trit_pack[2*k +: 2] <= {lane_o6[k], lane_o5[k]};
  end
endmodule
`default_nettype wire
