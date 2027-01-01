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
  (* keep *) LUT6_2 #(.INIT(64'h103a06000681f824)) u_p0_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g4_o5), .O6(u_p0_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h103a06000681f824)) u_p0_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g4_o5), .o6(u_p0_g4_o6));
`endif
  wire u_p0_g5_o5, u_p0_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4ac8a10a04154a51)) u_p0_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g5_o5), .O6(u_p0_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h4ac8a10a04154a51)) u_p0_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g5_o5), .o6(u_p0_g5_o6));
`endif
  wire u_p0_g6_o5, u_p0_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2c28560911122176)) u_p0_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g6_o5), .O6(u_p0_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h2c28560911122176)) u_p0_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g6_o5), .o6(u_p0_g6_o6));
`endif
  wire u_p0_g7_o5, u_p0_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8182c004583d0802)) u_p0_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g7_o5), .O6(u_p0_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h8182c004583d0802)) u_p0_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g7_o5), .o6(u_p0_g7_o6));
`endif
  wire u_p0_g8_o5, u_p0_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h29602e0b4691d180)) u_p0_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g8_o5), .O6(u_p0_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'h29602e0b4691d180)) u_p0_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g8_o5), .o6(u_p0_g8_o6));
`endif
  wire u_p0_g9_o5, u_p0_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd10d50d20cb0a72d)) u_p0_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g9_o5), .O6(u_p0_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'hd10d50d20cb0a72d)) u_p0_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g9_o5), .o6(u_p0_g9_o6));
`endif
  wire u_p0_g10_o5, u_p0_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a01e74774be18a0)) u_p0_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g10_o5), .O6(u_p0_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a01e74774be18a0)) u_p0_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g10_o5), .o6(u_p0_g10_o6));
`endif
  wire u_p0_g11_o5, u_p0_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4d187116b2a48ca8)) u_p0_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g11_o5), .O6(u_p0_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h4d187116b2a48ca8)) u_p0_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g11_o5), .o6(u_p0_g11_o6));
`endif
  wire u_p0_g12_o5, u_p0_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1c1541a8e1628256)) u_p0_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g12_o5), .O6(u_p0_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'h1c1541a8e1628256)) u_p0_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g12_o5), .o6(u_p0_g12_o6));
`endif
  wire u_p0_g13_o5, u_p0_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6e720c240109b298)) u_p0_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g13_o5), .O6(u_p0_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h6e720c240109b298)) u_p0_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g13_o5), .o6(u_p0_g13_o6));
`endif
  wire u_p0_g14_o5, u_p0_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01100a00fa6531ad)) u_p0_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g14_o5), .O6(u_p0_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h01100a00fa6531ad)) u_p0_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g14_o5), .o6(u_p0_g14_o6));
`endif
  wire u_p0_g15_o5, u_p0_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb8260c4101d9900e)) u_p0_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g15_o5), .O6(u_p0_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'hb8260c4101d9900e)) u_p0_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g15_o5), .o6(u_p0_g15_o6));
`endif
  wire u_p0_g16_o5, u_p0_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf8d0596b042ba294)) u_p0_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g16_o5), .O6(u_p0_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'hf8d0596b042ba294)) u_p0_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g16_o5), .o6(u_p0_g16_o6));
`endif
  wire u_p0_g17_o5, u_p0_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h582bf04002540e35)) u_p0_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g17_o5), .O6(u_p0_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h582bf04002540e35)) u_p0_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g17_o5), .o6(u_p0_g17_o6));
`endif
  wire u_p0_g18_o5, u_p0_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4a081645b597a980)) u_p0_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g18_o5), .O6(u_p0_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'h4a081645b597a980)) u_p0_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g18_o5), .o6(u_p0_g18_o6));
`endif
  wire u_p0_g19_o5, u_p0_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c3252b0f1452d08)) u_p0_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g19_o5), .O6(u_p0_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c3252b0f1452d08)) u_p0_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g19_o5), .o6(u_p0_g19_o6));
`endif
  wire u_p0_g20_o5, u_p0_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h008032aca5048d02)) u_p0_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g20_o5), .O6(u_p0_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'h008032aca5048d02)) u_p0_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g20_o5), .o6(u_p0_g20_o6));
`endif
  wire u_p0_g21_o5, u_p0_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h09761b052489c4aa)) u_p0_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g21_o5), .O6(u_p0_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h09761b052489c4aa)) u_p0_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g21_o5), .o6(u_p0_g21_o6));
`endif
  wire u_p0_g22_o5, u_p0_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h14022f084a614043)) u_p0_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g22_o5), .O6(u_p0_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h14022f084a614043)) u_p0_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g22_o5), .o6(u_p0_g22_o6));
`endif
  wire u_p0_g23_o5, u_p0_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h606f940906004396)) u_p0_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g23_o5), .O6(u_p0_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h606f940906004396)) u_p0_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g23_o5), .o6(u_p0_g23_o6));
`endif
  wire u_p0_g24_o5, u_p0_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h153ec530a8410843)) u_p0_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g24_o5), .O6(u_p0_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'h153ec530a8410843)) u_p0_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g24_o5), .o6(u_p0_g24_o6));
`endif
  wire u_p0_g25_o5, u_p0_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h60900028920432d5)) u_p0_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g25_o5), .O6(u_p0_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h60900028920432d5)) u_p0_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g25_o5), .o6(u_p0_g25_o6));
`endif
  wire u_p0_g26_o5, u_p0_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha11e4aa040008506)) u_p0_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g26_o5), .O6(u_p0_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'ha11e4aa040008506)) u_p0_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g26_o5), .o6(u_p0_g26_o6));
`endif
  wire u_p0_g27_o5, u_p0_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha2809d004953020f)) u_p0_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g27_o5), .O6(u_p0_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'ha2809d004953020f)) u_p0_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g27_o5), .o6(u_p0_g27_o6));
`endif
  wire u_p0_g28_o5, u_p0_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb04109c101384002)) u_p0_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g28_o5), .O6(u_p0_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'hb04109c101384002)) u_p0_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g28_o5), .o6(u_p0_g28_o6));
`endif
  wire u_p0_g29_o5, u_p0_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd017181807204401)) u_p0_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g29_o5), .O6(u_p0_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'hd017181807204401)) u_p0_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g29_o5), .o6(u_p0_g29_o6));
`endif
  wire u_p0_g30_o5, u_p0_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h240c0424823080d1)) u_p0_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g30_o5), .O6(u_p0_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h240c0424823080d1)) u_p0_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g30_o5), .o6(u_p0_g30_o6));
`endif
  wire u_p0_g31_o5, u_p0_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h14f25a228a0c250d)) u_p0_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g31_o5), .O6(u_p0_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h14f25a228a0c250d)) u_p0_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g31_o5), .o6(u_p0_g31_o6));
`endif
  wire u_p0_g32_o5, u_p0_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h581fc48ca5802a73)) u_p0_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g32_o5), .O6(u_p0_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'h581fc48ca5802a73)) u_p0_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g32_o5), .o6(u_p0_g32_o6));
`endif
  wire u_p0_g33_o5, u_p0_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb1c010040c0e2969)) u_p0_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g33_o5), .O6(u_p0_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'hb1c010040c0e2969)) u_p0_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g33_o5), .o6(u_p0_g33_o6));
`endif
  wire u_p0_g34_o5, u_p0_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h30094004ce94aaf2)) u_p0_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g34_o5), .O6(u_p0_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'h30094004ce94aaf2)) u_p0_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g34_o5), .o6(u_p0_g34_o6));
`endif
  wire u_p0_g35_o5, u_p0_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc2c2d86908112304)) u_p0_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g35_o5), .O6(u_p0_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'hc2c2d86908112304)) u_p0_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g35_o5), .o6(u_p0_g35_o6));
`endif
  wire u_p0_g36_o5, u_p0_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8d0a2901008092bc)) u_p0_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g36_o5), .O6(u_p0_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h8d0a2901008092bc)) u_p0_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g36_o5), .o6(u_p0_g36_o6));
`endif
  wire u_p0_g37_o5, u_p0_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h600540190002a342)) u_p0_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g37_o5), .O6(u_p0_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h600540190002a342)) u_p0_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g37_o5), .o6(u_p0_g37_o6));
`endif
  wire u_p0_g38_o5, u_p0_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1e21c24121d41014)) u_p0_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g38_o5), .O6(u_p0_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h1e21c24121d41014)) u_p0_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g38_o5), .o6(u_p0_g38_o6));
`endif
  wire u_p0_g39_o5, u_p0_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h44025246210409a8)) u_p0_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g39_o5), .O6(u_p0_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'h44025246210409a8)) u_p0_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g39_o5), .o6(u_p0_g39_o6));
`endif
  wire u_p0_g40_o5, u_p0_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf5b01e150a4aa160)) u_p0_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g40_o5), .O6(u_p0_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'hf5b01e150a4aa160)) u_p0_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g40_o5), .o6(u_p0_g40_o6));
`endif
  wire u_p0_g41_o5, u_p0_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h97a940916856ab22)) u_p0_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g41_o5), .O6(u_p0_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h97a940916856ab22)) u_p0_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g41_o5), .o6(u_p0_g41_o6));
`endif
  wire u_p0_g42_o5, u_p0_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2807c41d414818e0)) u_p0_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g42_o5), .O6(u_p0_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h2807c41d414818e0)) u_p0_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g42_o5), .o6(u_p0_g42_o6));
`endif
  wire u_p0_g43_o5, u_p0_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h29417452d0b88929)) u_p0_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g43_o5), .O6(u_p0_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'h29417452d0b88929)) u_p0_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g43_o5), .o6(u_p0_g43_o6));
`endif
  wire u_p0_g44_o5, u_p0_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h32503808000604a7)) u_p0_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g44_o5), .O6(u_p0_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h32503808000604a7)) u_p0_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g44_o5), .o6(u_p0_g44_o6));
`endif
  wire u_p0_g45_o5, u_p0_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3814d86042a80311)) u_p0_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g45_o5), .O6(u_p0_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h3814d86042a80311)) u_p0_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g45_o5), .o6(u_p0_g45_o6));
`endif
  wire u_p0_g46_o5, u_p0_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h014219fc96116400)) u_p0_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g46_o5), .O6(u_p0_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'h014219fc96116400)) u_p0_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g46_o5), .o6(u_p0_g46_o6));
`endif
  wire u_p0_g47_o5, u_p0_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd0602420080e1203)) u_p0_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g47_o5), .O6(u_p0_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'hd0602420080e1203)) u_p0_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g47_o5), .o6(u_p0_g47_o6));
`endif
  wire u_p0_g48_o5, u_p0_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha949904756146788)) u_p0_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g48_o5), .O6(u_p0_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'ha949904756146788)) u_p0_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g48_o5), .o6(u_p0_g48_o6));
`endif
  wire u_p0_g49_o5, u_p0_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h46384291b180054c)) u_p0_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g49_o5), .O6(u_p0_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'h46384291b180054c)) u_p0_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g49_o5), .o6(u_p0_g49_o6));
`endif
  wire u_p0_g50_o5, u_p0_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1926a557e0c948a8)) u_p0_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g50_o5), .O6(u_p0_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h1926a557e0c948a8)) u_p0_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g50_o5), .o6(u_p0_g50_o6));
`endif
  wire u_p0_g51_o5, u_p0_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12e90b26a416b491)) u_p0_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g51_o5), .O6(u_p0_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'h12e90b26a416b491)) u_p0_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g51_o5), .o6(u_p0_g51_o6));
`endif
  wire u_p0_g52_o5, u_p0_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha2a01384180ec068)) u_p0_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g52_o5), .O6(u_p0_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'ha2a01384180ec068)) u_p0_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g52_o5), .o6(u_p0_g52_o6));
`endif
  wire u_p0_g53_o5, u_p0_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'had3f920a00806cf1)) u_p0_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g53_o5), .O6(u_p0_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'had3f920a00806cf1)) u_p0_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g53_o5), .o6(u_p0_g53_o6));
`endif
  wire u_p0_g54_o5, u_p0_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h604316808820c84b)) u_p0_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g54_o5), .O6(u_p0_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h604316808820c84b)) u_p0_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g54_o5), .o6(u_p0_g54_o6));
`endif
  wire u_p0_g55_o5, u_p0_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h82a4c404284b1bc2)) u_p0_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g55_o5), .O6(u_p0_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h82a4c404284b1bc2)) u_p0_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g55_o5), .o6(u_p0_g55_o6));
`endif
  wire u_p0_g56_o5, u_p0_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha0624f0c5889b0b0)) u_p0_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g56_o5), .O6(u_p0_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'ha0624f0c5889b0b0)) u_p0_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g56_o5), .o6(u_p0_g56_o6));
`endif
  wire u_p0_g57_o5, u_p0_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hfd4bc048023435b5)) u_p0_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g57_o5), .O6(u_p0_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'hfd4bc048023435b5)) u_p0_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g57_o5), .o6(u_p0_g57_o6));
`endif
  wire u_p0_g58_o5, u_p0_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a4377e3543c0818)) u_p0_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g58_o5), .O6(u_p0_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a4377e3543c0818)) u_p0_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g58_o5), .o6(u_p0_g58_o6));
`endif
  wire u_p0_g59_o5, u_p0_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h04866114d2290a69)) u_p0_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g59_o5), .O6(u_p0_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'h04866114d2290a69)) u_p0_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g59_o5), .o6(u_p0_g59_o6));
`endif
  wire u_p0_g60_o5, u_p0_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h505ac002a0811a00)) u_p0_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g60_o5), .O6(u_p0_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h505ac002a0811a00)) u_p0_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g60_o5), .o6(u_p0_g60_o6));
`endif
  wire u_p0_g61_o5, u_p0_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01204e41b493a102)) u_p0_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g61_o5), .O6(u_p0_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h01204e41b493a102)) u_p0_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g61_o5), .o6(u_p0_g61_o6));
`endif
  wire u_p0_g62_o5, u_p0_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2034c9a90cc00044)) u_p0_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g62_o5), .O6(u_p0_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h2034c9a90cc00044)) u_p0_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g62_o5), .o6(u_p0_g62_o6));
`endif
  wire u_p0_g63_o5, u_p0_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c04a10110291c96)) u_p0_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p0_g63_o5), .O6(u_p0_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c04a10110291c96)) u_p0_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p0_g63_o5), .o6(u_p0_g63_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h70a9a83502420240)) u_p1_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g4_o5), .O6(u_p1_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h70a9a83502420240)) u_p1_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g4_o5), .o6(u_p1_g4_o6));
`endif
  wire u_p1_g5_o5, u_p1_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12f056d1e103800a)) u_p1_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g5_o5), .O6(u_p1_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h12f056d1e103800a)) u_p1_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g5_o5), .o6(u_p1_g5_o6));
`endif
  wire u_p1_g6_o5, u_p1_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h100f841244e01321)) u_p1_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g6_o5), .O6(u_p1_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h100f841244e01321)) u_p1_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g6_o5), .o6(u_p1_g6_o6));
`endif
  wire u_p1_g7_o5, u_p1_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h69293a4210908109)) u_p1_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g7_o5), .O6(u_p1_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h69293a4210908109)) u_p1_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g7_o5), .o6(u_p1_g7_o6));
`endif
  wire u_p1_g8_o5, u_p1_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h89d2006f16052a80)) u_p1_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g8_o5), .O6(u_p1_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'h89d2006f16052a80)) u_p1_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g8_o5), .o6(u_p1_g8_o6));
`endif
  wire u_p1_g9_o5, u_p1_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h192090d060570805)) u_p1_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g9_o5), .O6(u_p1_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'h192090d060570805)) u_p1_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g9_o5), .o6(u_p1_g9_o6));
`endif
  wire u_p1_g10_o5, u_p1_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1a413c4f649c00b0)) u_p1_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g10_o5), .O6(u_p1_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h1a413c4f649c00b0)) u_p1_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g10_o5), .o6(u_p1_g10_o6));
`endif
  wire u_p1_g11_o5, u_p1_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01ba098cf800a661)) u_p1_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g11_o5), .O6(u_p1_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h01ba098cf800a661)) u_p1_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g11_o5), .o6(u_p1_g11_o6));
`endif
  wire u_p1_g12_o5, u_p1_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1489903068460bc7)) u_p1_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g12_o5), .O6(u_p1_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'h1489903068460bc7)) u_p1_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g12_o5), .o6(u_p1_g12_o6));
`endif
  wire u_p1_g13_o5, u_p1_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0ff01706200f28d0)) u_p1_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g13_o5), .O6(u_p1_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h0ff01706200f28d0)) u_p1_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g13_o5), .o6(u_p1_g13_o6));
`endif
  wire u_p1_g14_o5, u_p1_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c336c0862c49160)) u_p1_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g14_o5), .O6(u_p1_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c336c0862c49160)) u_p1_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g14_o5), .o6(u_p1_g14_o6));
`endif
  wire u_p1_g15_o5, u_p1_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h74226f41009490ae)) u_p1_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g15_o5), .O6(u_p1_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h74226f41009490ae)) u_p1_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g15_o5), .o6(u_p1_g15_o6));
`endif
  wire u_p1_g16_o5, u_p1_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6d08920010166dc5)) u_p1_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g16_o5), .O6(u_p1_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h6d08920010166dc5)) u_p1_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g16_o5), .o6(u_p1_g16_o6));
`endif
  wire u_p1_g17_o5, u_p1_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h128865d760018820)) u_p1_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g17_o5), .O6(u_p1_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h128865d760018820)) u_p1_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g17_o5), .o6(u_p1_g17_o6));
`endif
  wire u_p1_g18_o5, u_p1_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h54a285988a1c3265)) u_p1_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g18_o5), .O6(u_p1_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'h54a285988a1c3265)) u_p1_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g18_o5), .o6(u_p1_g18_o6));
`endif
  wire u_p1_g19_o5, u_p1_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1f4160c6a03a1020)) u_p1_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g19_o5), .O6(u_p1_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h1f4160c6a03a1020)) u_p1_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g19_o5), .o6(u_p1_g19_o6));
`endif
  wire u_p1_g20_o5, u_p1_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc538110310c08668)) u_p1_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g20_o5), .O6(u_p1_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'hc538110310c08668)) u_p1_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g20_o5), .o6(u_p1_g20_o6));
`endif
  wire u_p1_g21_o5, u_p1_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h13fc0048480247a4)) u_p1_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g21_o5), .O6(u_p1_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h13fc0048480247a4)) u_p1_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g21_o5), .o6(u_p1_g21_o6));
`endif
  wire u_p1_g22_o5, u_p1_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h081511509062e68c)) u_p1_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g22_o5), .O6(u_p1_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h081511509062e68c)) u_p1_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g22_o5), .o6(u_p1_g22_o6));
`endif
  wire u_p1_g23_o5, u_p1_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9e00435060c5b4a5)) u_p1_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g23_o5), .O6(u_p1_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h9e00435060c5b4a5)) u_p1_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g23_o5), .o6(u_p1_g23_o6));
`endif
  wire u_p1_g24_o5, u_p1_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h28401cc3571fe324)) u_p1_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g24_o5), .O6(u_p1_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'h28401cc3571fe324)) u_p1_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g24_o5), .o6(u_p1_g24_o6));
`endif
  wire u_p1_g25_o5, u_p1_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h501f211005e00c08)) u_p1_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g25_o5), .O6(u_p1_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h501f211005e00c08)) u_p1_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g25_o5), .o6(u_p1_g25_o6));
`endif
  wire u_p1_g26_o5, u_p1_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4300bc4ebc9b0091)) u_p1_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g26_o5), .O6(u_p1_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'h4300bc4ebc9b0091)) u_p1_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g26_o5), .o6(u_p1_g26_o6));
`endif
  wire u_p1_g27_o5, u_p1_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h047b0386b2846c50)) u_p1_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g27_o5), .O6(u_p1_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h047b0386b2846c50)) u_p1_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g27_o5), .o6(u_p1_g27_o6));
`endif
  wire u_p1_g28_o5, u_p1_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01206700349110c8)) u_p1_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g28_o5), .O6(u_p1_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'h01206700349110c8)) u_p1_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g28_o5), .o6(u_p1_g28_o6));
`endif
  wire u_p1_g29_o5, u_p1_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00696a41d2141036)) u_p1_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g29_o5), .O6(u_p1_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'h00696a41d2141036)) u_p1_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g29_o5), .o6(u_p1_g29_o6));
`endif
  wire u_p1_g30_o5, u_p1_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h54e6438888091453)) u_p1_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g30_o5), .O6(u_p1_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h54e6438888091453)) u_p1_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g30_o5), .o6(u_p1_g30_o6));
`endif
  wire u_p1_g31_o5, u_p1_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'haa85042215321940)) u_p1_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g31_o5), .O6(u_p1_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'haa85042215321940)) u_p1_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g31_o5), .o6(u_p1_g31_o6));
`endif
  wire u_p1_g32_o5, u_p1_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h068712324068ad0d)) u_p1_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g32_o5), .O6(u_p1_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'h068712324068ad0d)) u_p1_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g32_o5), .o6(u_p1_g32_o6));
`endif
  wire u_p1_g33_o5, u_p1_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0cb343f363441008)) u_p1_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g33_o5), .O6(u_p1_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'h0cb343f363441008)) u_p1_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g33_o5), .o6(u_p1_g33_o6));
`endif
  wire u_p1_g34_o5, u_p1_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h441478b930cb0506)) u_p1_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g34_o5), .O6(u_p1_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'h441478b930cb0506)) u_p1_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g34_o5), .o6(u_p1_g34_o6));
`endif
  wire u_p1_g35_o5, u_p1_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h30112a01cd4c846e)) u_p1_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g35_o5), .O6(u_p1_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'h30112a01cd4c846e)) u_p1_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g35_o5), .o6(u_p1_g35_o6));
`endif
  wire u_p1_g36_o5, u_p1_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha380a74d080a4890)) u_p1_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g36_o5), .O6(u_p1_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'ha380a74d080a4890)) u_p1_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g36_o5), .o6(u_p1_g36_o6));
`endif
  wire u_p1_g37_o5, u_p1_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h22200c054154a252)) u_p1_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g37_o5), .O6(u_p1_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h22200c054154a252)) u_p1_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g37_o5), .o6(u_p1_g37_o6));
`endif
  wire u_p1_g38_o5, u_p1_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12094a960d269469)) u_p1_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g38_o5), .O6(u_p1_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h12094a960d269469)) u_p1_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g38_o5), .o6(u_p1_g38_o6));
`endif
  wire u_p1_g39_o5, u_p1_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2883232696181889)) u_p1_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g39_o5), .O6(u_p1_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'h2883232696181889)) u_p1_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g39_o5), .o6(u_p1_g39_o6));
`endif
  wire u_p1_g40_o5, u_p1_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c8d005051503d8d)) u_p1_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g40_o5), .O6(u_p1_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c8d005051503d8d)) u_p1_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g40_o5), .o6(u_p1_g40_o6));
`endif
  wire u_p1_g41_o5, u_p1_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h089cae36f60240c9)) u_p1_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g41_o5), .O6(u_p1_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h089cae36f60240c9)) u_p1_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g41_o5), .o6(u_p1_g41_o6));
`endif
  wire u_p1_g42_o5, u_p1_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h41dc09a980016416)) u_p1_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g42_o5), .O6(u_p1_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h41dc09a980016416)) u_p1_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g42_o5), .o6(u_p1_g42_o6));
`endif
  wire u_p1_g43_o5, u_p1_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h54bb820d0a4464d2)) u_p1_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g43_o5), .O6(u_p1_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'h54bb820d0a4464d2)) u_p1_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g43_o5), .o6(u_p1_g43_o6));
`endif
  wire u_p1_g44_o5, u_p1_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9d192905220446aa)) u_p1_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g44_o5), .O6(u_p1_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h9d192905220446aa)) u_p1_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g44_o5), .o6(u_p1_g44_o6));
`endif
  wire u_p1_g45_o5, u_p1_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h59200c08840ae3e2)) u_p1_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g45_o5), .O6(u_p1_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h59200c08840ae3e2)) u_p1_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g45_o5), .o6(u_p1_g45_o6));
`endif
  wire u_p1_g46_o5, u_p1_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9c11408060e43920)) u_p1_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g46_o5), .O6(u_p1_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'h9c11408060e43920)) u_p1_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g46_o5), .o6(u_p1_g46_o6));
`endif
  wire u_p1_g47_o5, u_p1_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h362c900281416d58)) u_p1_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g47_o5), .O6(u_p1_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h362c900281416d58)) u_p1_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g47_o5), .o6(u_p1_g47_o6));
`endif
  wire u_p1_g48_o5, u_p1_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h598198f22636030c)) u_p1_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g48_o5), .O6(u_p1_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h598198f22636030c)) u_p1_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g48_o5), .o6(u_p1_g48_o6));
`endif
  wire u_p1_g49_o5, u_p1_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c3426b2f1028048)) u_p1_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g49_o5), .O6(u_p1_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c3426b2f1028048)) u_p1_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g49_o5), .o6(u_p1_g49_o6));
`endif
  wire u_p1_g50_o5, u_p1_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h406c081c230347e3)) u_p1_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g50_o5), .O6(u_p1_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h406c081c230347e3)) u_p1_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g50_o5), .o6(u_p1_g50_o6));
`endif
  wire u_p1_g51_o5, u_p1_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h73010ba18c54d014)) u_p1_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g51_o5), .O6(u_p1_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'h73010ba18c54d014)) u_p1_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g51_o5), .o6(u_p1_g51_o6));
`endif
  wire u_p1_g52_o5, u_p1_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0281c420c51c0808)) u_p1_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g52_o5), .O6(u_p1_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h0281c420c51c0808)) u_p1_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g52_o5), .o6(u_p1_g52_o6));
`endif
  wire u_p1_g53_o5, u_p1_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3d18a803c2624424)) u_p1_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g53_o5), .O6(u_p1_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h3d18a803c2624424)) u_p1_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g53_o5), .o6(u_p1_g53_o6));
`endif
  wire u_p1_g54_o5, u_p1_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4a02f8dc21280503)) u_p1_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g54_o5), .O6(u_p1_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h4a02f8dc21280503)) u_p1_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g54_o5), .o6(u_p1_g54_o6));
`endif
  wire u_p1_g55_o5, u_p1_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h103a43110b04840e)) u_p1_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g55_o5), .O6(u_p1_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h103a43110b04840e)) u_p1_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g55_o5), .o6(u_p1_g55_o6));
`endif
  wire u_p1_g56_o5, u_p1_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha962146f569de280)) u_p1_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g56_o5), .O6(u_p1_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'ha962146f569de280)) u_p1_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g56_o5), .o6(u_p1_g56_o6));
`endif
  wire u_p1_g57_o5, u_p1_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4809c0ca34a01805)) u_p1_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g57_o5), .O6(u_p1_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'h4809c0ca34a01805)) u_p1_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g57_o5), .o6(u_p1_g57_o6));
`endif
  wire u_p1_g58_o5, u_p1_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a42b74774a80888)) u_p1_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g58_o5), .O6(u_p1_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a42b74774a80888)) u_p1_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g58_o5), .o6(u_p1_g58_o6));
`endif
  wire u_p1_g59_o5, u_p1_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01b92504fe0090e1)) u_p1_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g59_o5), .O6(u_p1_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'h01b92504fe0090e1)) u_p1_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g59_o5), .o6(u_p1_g59_o6));
`endif
  wire u_p1_g60_o5, u_p1_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h04810afdb87c5100)) u_p1_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g60_o5), .O6(u_p1_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h04810afdb87c5100)) u_p1_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g60_o5), .o6(u_p1_g60_o6));
`endif
  wire u_p1_g61_o5, u_p1_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1ba8338264444820)) u_p1_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g61_o5), .O6(u_p1_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h1ba8338264444820)) u_p1_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g61_o5), .o6(u_p1_g61_o6));
`endif
  wire u_p1_g62_o5, u_p1_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hdc00208421b80023)) u_p1_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g62_o5), .O6(u_p1_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'hdc00208421b80023)) u_p1_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g62_o5), .o6(u_p1_g62_o6));
`endif
  wire u_p1_g63_o5, u_p1_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h45e345c12808b02c)) u_p1_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p1_g63_o5), .O6(u_p1_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h45e345c12808b02c)) u_p1_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p1_g63_o5), .o6(u_p1_g63_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h2315204610004221)) u_p2_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g4_o5), .O6(u_p2_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h2315204610004221)) u_p2_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g4_o5), .o6(u_p2_g4_o6));
`endif
  wire u_p2_g5_o5, u_p2_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h80930840560c8123)) u_p2_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g5_o5), .O6(u_p2_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h80930840560c8123)) u_p2_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g5_o5), .o6(u_p2_g5_o6));
`endif
  wire u_p2_g6_o5, u_p2_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h90c285a201104809)) u_p2_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g6_o5), .O6(u_p2_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h90c285a201104809)) u_p2_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g6_o5), .o6(u_p2_g6_o6));
`endif
  wire u_p2_g7_o5, u_p2_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h49dd10370422c4c0)) u_p2_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g7_o5), .O6(u_p2_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h49dd10370422c4c0)) u_p2_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g7_o5), .o6(u_p2_g7_o6));
`endif
  wire u_p2_g8_o5, u_p2_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he8720016160ce480)) u_p2_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g8_o5), .O6(u_p2_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'he8720016160ce480)) u_p2_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g8_o5), .o6(u_p2_g8_o6));
`endif
  wire u_p2_g9_o5, u_p2_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0929b05016540d2d)) u_p2_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g9_o5), .O6(u_p2_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'h0929b05016540d2d)) u_p2_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g9_o5), .o6(u_p2_g9_o6));
`endif
  wire u_p2_g10_o5, u_p2_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a41ed41459c00b0)) u_p2_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g10_o5), .O6(u_p2_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a41ed41459c00b0)) u_p2_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g10_o5), .o6(u_p2_g10_o6));
`endif
  wire u_p2_g11_o5, u_p2_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h07be4304f8009871)) u_p2_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g11_o5), .O6(u_p2_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h07be4304f8009871)) u_p2_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g11_o5), .o6(u_p2_g11_o6));
`endif
  wire u_p2_g12_o5, u_p2_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha41019325268a48c)) u_p2_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g12_o5), .O6(u_p2_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'ha41019325268a48c)) u_p2_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g12_o5), .o6(u_p2_g12_o6));
`endif
  wire u_p2_g13_o5, u_p2_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00309cc0e70e631d)) u_p2_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g13_o5), .O6(u_p2_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h00309cc0e70e631d)) u_p2_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g13_o5), .o6(u_p2_g13_o6));
`endif
  wire u_p2_g14_o5, u_p2_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h98c184b244265308)) u_p2_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g14_o5), .O6(u_p2_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h98c184b244265308)) u_p2_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g14_o5), .o6(u_p2_g14_o6));
`endif
  wire u_p2_g15_o5, u_p2_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha38491b2145b4201)) u_p2_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g15_o5), .O6(u_p2_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'ha38491b2145b4201)) u_p2_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g15_o5), .o6(u_p2_g15_o6));
`endif
  wire u_p2_g16_o5, u_p2_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h022d694ccc509222)) u_p2_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g16_o5), .O6(u_p2_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h022d694ccc509222)) u_p2_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g16_o5), .o6(u_p2_g16_o6));
`endif
  wire u_p2_g17_o5, u_p2_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0240882808aa7583)) u_p2_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g17_o5), .O6(u_p2_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h0240882808aa7583)) u_p2_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g17_o5), .o6(u_p2_g17_o6));
`endif
  wire u_p2_g18_o5, u_p2_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h191e0a004460b13e)) u_p2_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g18_o5), .O6(u_p2_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'h191e0a004460b13e)) u_p2_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g18_o5), .o6(u_p2_g18_o6));
`endif
  wire u_p2_g19_o5, u_p2_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9004294341f342b4)) u_p2_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g19_o5), .O6(u_p2_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h9004294341f342b4)) u_p2_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g19_o5), .o6(u_p2_g19_o6));
`endif
  wire u_p2_g20_o5, u_p2_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h50e4c84905112294)) u_p2_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g20_o5), .O6(u_p2_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'h50e4c84905112294)) u_p2_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g20_o5), .o6(u_p2_g20_o6));
`endif
  wire u_p2_g21_o5, u_p2_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h284845c246050a31)) u_p2_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g21_o5), .O6(u_p2_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h284845c246050a31)) u_p2_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g21_o5), .o6(u_p2_g21_o6));
`endif
  wire u_p2_g22_o5, u_p2_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h006866c135111938)) u_p2_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g22_o5), .O6(u_p2_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h006866c135111938)) u_p2_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g22_o5), .o6(u_p2_g22_o6));
`endif
  wire u_p2_g23_o5, u_p2_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h303810108bc32009)) u_p2_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g23_o5), .O6(u_p2_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h303810108bc32009)) u_p2_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g23_o5), .o6(u_p2_g23_o6));
`endif
  wire u_p2_g24_o5, u_p2_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd514413428421e0b)) u_p2_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g24_o5), .O6(u_p2_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'hd514413428421e0b)) u_p2_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g24_o5), .o6(u_p2_g24_o6));
`endif
  wire u_p2_g25_o5, u_p2_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h15a015a5400fca50)) u_p2_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g25_o5), .O6(u_p2_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h15a015a5400fca50)) u_p2_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g25_o5), .o6(u_p2_g25_o6));
`endif
  wire u_p2_g26_o5, u_p2_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3c114022c324b94c)) u_p2_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g26_o5), .O6(u_p2_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'h3c114022c324b94c)) u_p2_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g26_o5), .o6(u_p2_g26_o6));
`endif
  wire u_p2_g27_o5, u_p2_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0e847c400179031c)) u_p2_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g27_o5), .O6(u_p2_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h0e847c400179031c)) u_p2_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g27_o5), .o6(u_p2_g27_o6));
`endif
  wire u_p2_g28_o5, u_p2_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0621a948d8881206)) u_p2_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g28_o5), .O6(u_p2_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'h0621a948d8881206)) u_p2_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g28_o5), .o6(u_p2_g28_o6));
`endif
  wire u_p2_g29_o5, u_p2_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h201538761ae00189)) u_p2_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g29_o5), .O6(u_p2_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'h201538761ae00189)) u_p2_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g29_o5), .o6(u_p2_g29_o6));
`endif
  wire u_p2_g30_o5, u_p2_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h15109724222408d8)) u_p2_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g30_o5), .O6(u_p2_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h15109724222408d8)) u_p2_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g30_o5), .o6(u_p2_g30_o6));
`endif
  wire u_p2_g31_o5, u_p2_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h50634a05200405b8)) u_p2_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g31_o5), .O6(u_p2_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h50634a05200405b8)) u_p2_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g31_o5), .o6(u_p2_g31_o6));
`endif
  wire u_p2_g32_o5, u_p2_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a828052f1256d05)) u_p2_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g32_o5), .O6(u_p2_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a828052f1256d05)) u_p2_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g32_o5), .o6(u_p2_g32_o6));
`endif
  wire u_p2_g33_o5, u_p2_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1995a672e62a1084)) u_p2_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g33_o5), .O6(u_p2_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'h1995a672e62a1084)) u_p2_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g33_o5), .o6(u_p2_g33_o6));
`endif
  wire u_p2_g34_o5, u_p2_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h85fa38e91201c400)) u_p2_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g34_o5), .O6(u_p2_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'h85fa38e91201c400)) u_p2_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g34_o5), .o6(u_p2_g34_o6));
`endif
  wire u_p2_g35_o5, u_p2_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h50100a898f4e7456)) u_p2_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g35_o5), .O6(u_p2_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'h50100a898f4e7456)) u_p2_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g35_o5), .o6(u_p2_g35_o6));
`endif
  wire u_p2_g36_o5, u_p2_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2407200403784911)) u_p2_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g36_o5), .O6(u_p2_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h2407200403784911)) u_p2_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g36_o5), .o6(u_p2_g36_o6));
`endif
  wire u_p2_g37_o5, u_p2_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h002720401858d11b)) u_p2_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g37_o5), .O6(u_p2_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h002720401858d11b)) u_p2_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g37_o5), .o6(u_p2_g37_o6));
`endif
  wire u_p2_g38_o5, u_p2_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h828000126147886d)) u_p2_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g38_o5), .O6(u_p2_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h828000126147886d)) u_p2_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g38_o5), .o6(u_p2_g38_o6));
`endif
  wire u_p2_g39_o5, u_p2_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2243002c042c0241)) u_p2_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g39_o5), .O6(u_p2_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'h2243002c042c0241)) u_p2_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g39_o5), .o6(u_p2_g39_o6));
`endif
  wire u_p2_g40_o5, u_p2_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h540960d8a0520b22)) u_p2_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g40_o5), .O6(u_p2_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h540960d8a0520b22)) u_p2_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g40_o5), .o6(u_p2_g40_o6));
`endif
  wire u_p2_g41_o5, u_p2_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02d031a615238048)) u_p2_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g41_o5), .O6(u_p2_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h02d031a615238048)) u_p2_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g41_o5), .o6(u_p2_g41_o6));
`endif
  wire u_p2_g42_o5, u_p2_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1d0e0c09e281b3f6)) u_p2_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g42_o5), .O6(u_p2_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h1d0e0c09e281b3f6)) u_p2_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g42_o5), .o6(u_p2_g42_o6));
`endif
  wire u_p2_g43_o5, u_p2_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd508944908354322)) u_p2_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g43_o5), .O6(u_p2_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'hd508944908354322)) u_p2_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g43_o5), .o6(u_p2_g43_o6));
`endif
  wire u_p2_g44_o5, u_p2_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5b3c810080036418)) u_p2_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g44_o5), .O6(u_p2_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h5b3c810080036418)) u_p2_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g44_o5), .o6(u_p2_g44_o6));
`endif
  wire u_p2_g45_o5, u_p2_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10c4546c47222200)) u_p2_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g45_o5), .O6(u_p2_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h10c4546c47222200)) u_p2_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g45_o5), .o6(u_p2_g45_o6));
`endif
  wire u_p2_g46_o5, u_p2_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc3498e2720004010)) u_p2_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g46_o5), .O6(u_p2_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'hc3498e2720004010)) u_p2_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g46_o5), .o6(u_p2_g46_o6));
`endif
  wire u_p2_g47_o5, u_p2_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h33541122000284cc)) u_p2_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g47_o5), .O6(u_p2_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h33541122000284cc)) u_p2_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g47_o5), .o6(u_p2_g47_o6));
`endif
  wire u_p2_g48_o5, u_p2_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1605a68ce8c21802)) u_p2_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g48_o5), .O6(u_p2_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h1605a68ce8c21802)) u_p2_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g48_o5), .o6(u_p2_g48_o6));
`endif
  wire u_p2_g49_o5, u_p2_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf0c2884c0c2d2492)) u_p2_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g49_o5), .O6(u_p2_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'hf0c2884c0c2d2492)) u_p2_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g49_o5), .o6(u_p2_g49_o6));
`endif
  wire u_p2_g50_o5, u_p2_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h678048a00044a155)) u_p2_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g50_o5), .O6(u_p2_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h678048a00044a155)) u_p2_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g50_o5), .o6(u_p2_g50_o6));
`endif
  wire u_p2_g51_o5, u_p2_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hcc401d4601814020)) u_p2_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g51_o5), .O6(u_p2_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'hcc401d4601814020)) u_p2_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g51_o5), .o6(u_p2_g51_o6));
`endif
  wire u_p2_g52_o5, u_p2_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h09000230244aa00e)) u_p2_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g52_o5), .O6(u_p2_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h09000230244aa00e)) u_p2_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g52_o5), .o6(u_p2_g52_o6));
`endif
  wire u_p2_g53_o5, u_p2_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h528028318d189386)) u_p2_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g53_o5), .O6(u_p2_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h528028318d189386)) u_p2_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g53_o5), .o6(u_p2_g53_o6));
`endif
  wire u_p2_g54_o5, u_p2_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8fb04908204fa6a4)) u_p2_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g54_o5), .O6(u_p2_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h8fb04908204fa6a4)) u_p2_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g54_o5), .o6(u_p2_g54_o6));
`endif
  wire u_p2_g55_o5, u_p2_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h976345242884b012)) u_p2_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g55_o5), .O6(u_p2_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h976345242884b012)) u_p2_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g55_o5), .o6(u_p2_g55_o6));
`endif
  wire u_p2_g56_o5, u_p2_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h579cf280a062047b)) u_p2_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g56_o5), .O6(u_p2_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'h579cf280a062047b)) u_p2_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g56_o5), .o6(u_p2_g56_o6));
`endif
  wire u_p2_g57_o5, u_p2_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h027019154009a0c0)) u_p2_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g57_o5), .O6(u_p2_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'h027019154009a0c0)) u_p2_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g57_o5), .o6(u_p2_g57_o6));
`endif
  wire u_p2_g58_o5, u_p2_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h448c48088a40a747)) u_p2_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g58_o5), .O6(u_p2_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h448c48088a40a747)) u_p2_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g58_o5), .o6(u_p2_g58_o6));
`endif
  wire u_p2_g59_o5, u_p2_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hfa02982101dd2196)) u_p2_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g59_o5), .O6(u_p2_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'hfa02982101dd2196)) u_p2_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g59_o5), .o6(u_p2_g59_o6));
`endif
  wire u_p2_g60_o5, u_p2_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10408a1204a8410c)) u_p2_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g60_o5), .O6(u_p2_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h10408a1204a8410c)) u_p2_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g60_o5), .o6(u_p2_g60_o6));
`endif
  wire u_p2_g61_o5, u_p2_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h44096790a1529007)) u_p2_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g61_o5), .O6(u_p2_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h44096790a1529007)) u_p2_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g61_o5), .o6(u_p2_g61_o6));
`endif
  wire u_p2_g62_o5, u_p2_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h602490bc0d010641)) u_p2_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g62_o5), .O6(u_p2_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h602490bc0d010641)) u_p2_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g62_o5), .o6(u_p2_g62_o6));
`endif
  wire u_p2_g63_o5, u_p2_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3a41a02980284410)) u_p2_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p2_g63_o5), .O6(u_p2_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h3a41a02980284410)) u_p2_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p2_g63_o5), .o6(u_p2_g63_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h916012e02a06480f)) u_p3_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g4_o5), .O6(u_p3_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h916012e02a06480f)) u_p3_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g4_o5), .o6(u_p3_g4_o6));
`endif
  wire u_p3_g5_o5, u_p3_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0801652e937002c1)) u_p3_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g5_o5), .O6(u_p3_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0801652e937002c1)) u_p3_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g5_o5), .o6(u_p3_g5_o6));
`endif
  wire u_p3_g6_o5, u_p3_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02ec3c8834134136)) u_p3_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g6_o5), .O6(u_p3_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h02ec3c8834134136)) u_p3_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g6_o5), .o6(u_p3_g6_o6));
`endif
  wire u_p3_g7_o5, u_p3_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf2708214098c400b)) u_p3_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g7_o5), .O6(u_p3_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'hf2708214098c400b)) u_p3_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g7_o5), .o6(u_p3_g7_o6));
`endif
  wire u_p3_g8_o5, u_p3_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha9c01c360212e100)) u_p3_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g8_o5), .O6(u_p3_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'ha9c01c360212e100)) u_p3_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g8_o5), .o6(u_p3_g8_o6));
`endif
  wire u_p3_g9_o5, u_p3_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1121405002420505)) u_p3_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g9_o5), .O6(u_p3_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'h1121405002420505)) u_p3_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g9_o5), .o6(u_p3_g9_o6));
`endif
  wire u_p3_g10_o5, u_p3_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8201e547459e18a0)) u_p3_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g10_o5), .O6(u_p3_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h8201e547459e18a0)) u_p3_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g10_o5), .o6(u_p3_g10_o6));
`endif
  wire u_p3_g11_o5, u_p3_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h051b0310c000c4e8)) u_p3_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g11_o5), .O6(u_p3_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h051b0310c000c4e8)) u_p3_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g11_o5), .o6(u_p3_g11_o6));
`endif
  wire u_p3_g12_o5, u_p3_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he41c42480841b8a5)) u_p3_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g12_o5), .O6(u_p3_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'he41c42480841b8a5)) u_p3_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g12_o5), .o6(u_p3_g12_o6));
`endif
  wire u_p3_g13_o5, u_p3_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20c0892203097011)) u_p3_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g13_o5), .O6(u_p3_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h20c0892203097011)) u_p3_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g13_o5), .o6(u_p3_g13_o6));
`endif
  wire u_p3_g14_o5, u_p3_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2fc12e22d02641d8)) u_p3_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g14_o5), .O6(u_p3_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h2fc12e22d02641d8)) u_p3_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g14_o5), .o6(u_p3_g14_o6));
`endif
  wire u_p3_g15_o5, u_p3_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he1c0951c183d6ae0)) u_p3_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g15_o5), .O6(u_p3_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'he1c0951c183d6ae0)) u_p3_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g15_o5), .o6(u_p3_g15_o6));
`endif
  wire u_p3_g16_o5, u_p3_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12b548d8ad40a703)) u_p3_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g16_o5), .O6(u_p3_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h12b548d8ad40a703)) u_p3_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g16_o5), .o6(u_p3_g16_o6));
`endif
  wire u_p3_g17_o5, u_p3_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h14d011a649254011)) u_p3_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g17_o5), .O6(u_p3_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h14d011a649254011)) u_p3_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g17_o5), .o6(u_p3_g17_o6));
`endif
  wire u_p3_g18_o5, u_p3_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h014842015625a9de)) u_p3_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g18_o5), .O6(u_p3_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'h014842015625a9de)) u_p3_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g18_o5), .o6(u_p3_g18_o6));
`endif
  wire u_p3_g19_o5, u_p3_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8400fcc000ca0224)) u_p3_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g19_o5), .O6(u_p3_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h8400fcc000ca0224)) u_p3_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g19_o5), .o6(u_p3_g19_o6));
`endif
  wire u_p3_g20_o5, u_p3_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h851194b010a20043)) u_p3_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g20_o5), .O6(u_p3_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'h851194b010a20043)) u_p3_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g20_o5), .o6(u_p3_g20_o6));
`endif
  wire u_p3_g21_o5, u_p3_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4889042da0027152)) u_p3_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g21_o5), .O6(u_p3_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h4889042da0027152)) u_p3_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g21_o5), .o6(u_p3_g21_o6));
`endif
  wire u_p3_g22_o5, u_p3_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc46041f011060c07)) u_p3_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g22_o5), .O6(u_p3_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'hc46041f011060c07)) u_p3_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g22_o5), .o6(u_p3_g22_o6));
`endif
  wire u_p3_g23_o5, u_p3_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8cd2e0ac11241810)) u_p3_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g23_o5), .O6(u_p3_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h8cd2e0ac11241810)) u_p3_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g23_o5), .o6(u_p3_g23_o6));
`endif
  wire u_p3_g24_o5, u_p3_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h411490b4a0424243)) u_p3_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g24_o5), .O6(u_p3_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'h411490b4a0424243)) u_p3_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g24_o5), .o6(u_p3_g24_o6));
`endif
  wire u_p3_g25_o5, u_p3_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0fa01525a00fe8d8)) u_p3_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g25_o5), .O6(u_p3_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h0fa01525a00fe8d8)) u_p3_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g25_o5), .o6(u_p3_g25_o6));
`endif
  wire u_p3_g26_o5, u_p3_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h14030000c3449d0c)) u_p3_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g26_o5), .O6(u_p3_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'h14030000c3449d0c)) u_p3_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g26_o5), .o6(u_p3_g26_o6));
`endif
  wire u_p3_g27_o5, u_p3_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9e840c6800594212)) u_p3_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g27_o5), .O6(u_p3_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h9e840c6800594212)) u_p3_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g27_o5), .o6(u_p3_g27_o6));
`endif
  wire u_p3_g28_o5, u_p3_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hce4163d020a4100a)) u_p3_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g28_o5), .O6(u_p3_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'hce4163d020a4100a)) u_p3_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g28_o5), .o6(u_p3_g28_o6));
`endif
  wire u_p3_g29_o5, u_p3_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h418c020130325d8c)) u_p3_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g29_o5), .O6(u_p3_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'h418c020130325d8c)) u_p3_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g29_o5), .o6(u_p3_g29_o6));
`endif
  wire u_p3_g30_o5, u_p3_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4d6209c0b2888016)) u_p3_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g30_o5), .O6(u_p3_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h4d6209c0b2888016)) u_p3_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g30_o5), .o6(u_p3_g30_o6));
`endif
  wire u_p3_g31_o5, u_p3_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd4d24287292db430)) u_p3_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g31_o5), .O6(u_p3_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'hd4d24287292db430)) u_p3_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g31_o5), .o6(u_p3_g31_o6));
`endif
  wire u_p3_g32_o5, u_p3_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5049fd0da6800072)) u_p3_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g32_o5), .O6(u_p3_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'h5049fd0da6800072)) u_p3_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g32_o5), .o6(u_p3_g32_o6));
`endif
  wire u_p3_g33_o5, u_p3_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he703508018d08637)) u_p3_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g33_o5), .O6(u_p3_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'he703508018d08637)) u_p3_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g33_o5), .o6(u_p3_g33_o6));
`endif
  wire u_p3_g34_o5, u_p3_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h210244069ef529c9)) u_p3_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g34_o5), .O6(u_p3_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'h210244069ef529c9)) u_p3_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g34_o5), .o6(u_p3_g34_o6));
`endif
  wire u_p3_g35_o5, u_p3_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8864655671928a29)) u_p3_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g35_o5), .O6(u_p3_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'h8864655671928a29)) u_p3_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g35_o5), .o6(u_p3_g35_o6));
`endif
  wire u_p3_g36_o5, u_p3_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h08b0804184040038)) u_p3_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g36_o5), .O6(u_p3_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h08b0804184040038)) u_p3_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g36_o5), .o6(u_p3_g36_o6));
`endif
  wire u_p3_g37_o5, u_p3_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h81026b1806291065)) u_p3_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g37_o5), .O6(u_p3_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h81026b1806291065)) u_p3_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g37_o5), .o6(u_p3_g37_o6));
`endif
  wire u_p3_g38_o5, u_p3_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h255744ec80882211)) u_p3_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g38_o5), .O6(u_p3_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h255744ec80882211)) u_p3_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g38_o5), .o6(u_p3_g38_o6));
`endif
  wire u_p3_g39_o5, u_p3_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h043458132143272c)) u_p3_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g39_o5), .O6(u_p3_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'h043458132143272c)) u_p3_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g39_o5), .o6(u_p3_g39_o6));
`endif
  wire u_p3_g40_o5, u_p3_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h079d10b880400c47)) u_p3_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g40_o5), .O6(u_p3_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h079d10b880400c47)) u_p3_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g40_o5), .o6(u_p3_g40_o6));
`endif
  wire u_p3_g41_o5, u_p3_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h168057b5696ba048)) u_p3_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g41_o5), .O6(u_p3_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h168057b5696ba048)) u_p3_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g41_o5), .o6(u_p3_g41_o6));
`endif
  wire u_p3_g42_o5, u_p3_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h487030aab7858f00)) u_p3_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g42_o5), .O6(u_p3_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h487030aab7858f00)) u_p3_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g42_o5), .o6(u_p3_g42_o6));
`endif
  wire u_p3_g43_o5, u_p3_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf500a800002e410f)) u_p3_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g43_o5), .O6(u_p3_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'hf500a800002e410f)) u_p3_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g43_o5), .o6(u_p3_g43_o6));
`endif
  wire u_p3_g44_o5, u_p3_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha00280311469018c)) u_p3_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g44_o5), .O6(u_p3_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'ha00280311469018c)) u_p3_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g44_o5), .o6(u_p3_g44_o6));
`endif
  wire u_p3_g45_o5, u_p3_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7420002100435944)) u_p3_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g45_o5), .O6(u_p3_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h7420002100435944)) u_p3_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g45_o5), .o6(u_p3_g45_o6));
`endif
  wire u_p3_g46_o5, u_p3_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c506252412e84a4)) u_p3_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g46_o5), .O6(u_p3_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c506252412e84a4)) u_p3_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g46_o5), .o6(u_p3_g46_o6));
`endif
  wire u_p3_g47_o5, u_p3_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h440200083a6512a3)) u_p3_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g47_o5), .O6(u_p3_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h440200083a6512a3)) u_p3_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g47_o5), .o6(u_p3_g47_o6));
`endif
  wire u_p3_g48_o5, u_p3_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha060010c528dc490)) u_p3_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g48_o5), .O6(u_p3_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'ha060010c528dc490)) u_p3_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g48_o5), .o6(u_p3_g48_o6));
`endif
  wire u_p3_g49_o5, u_p3_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha969806c02902f91)) u_p3_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g49_o5), .O6(u_p3_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'ha969806c02902f91)) u_p3_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g49_o5), .o6(u_p3_g49_o6));
`endif
  wire u_p3_g50_o5, u_p3_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h834236615024489c)) u_p3_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g50_o5), .O6(u_p3_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h834236615024489c)) u_p3_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g50_o5), .o6(u_p3_g50_o6));
`endif
  wire u_p3_g51_o5, u_p3_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h808c040050032161)) u_p3_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g51_o5), .O6(u_p3_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'h808c040050032161)) u_p3_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g51_o5), .o6(u_p3_g51_o6));
`endif
  wire u_p3_g52_o5, u_p3_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h401848581226a720)) u_p3_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g52_o5), .O6(u_p3_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h401848581226a720)) u_p3_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g52_o5), .o6(u_p3_g52_o6));
`endif
  wire u_p3_g53_o5, u_p3_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h206c152b8c038ac4)) u_p3_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g53_o5), .O6(u_p3_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h206c152b8c038ac4)) u_p3_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g53_o5), .o6(u_p3_g53_o6));
`endif
  wire u_p3_g54_o5, u_p3_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h98010701473450fe)) u_p3_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g54_o5), .O6(u_p3_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h98010701473450fe)) u_p3_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g54_o5), .o6(u_p3_g54_o6));
`endif
  wire u_p3_g55_o5, u_p3_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc4c245e4180cba1b)) u_p3_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g55_o5), .O6(u_p3_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'hc4c245e4180cba1b)) u_p3_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g55_o5), .o6(u_p3_g55_o6));
`endif
  wire u_p3_g56_o5, u_p3_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5284c2ac80423803)) u_p3_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g56_o5), .O6(u_p3_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'h5284c2ac80423803)) u_p3_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g56_o5), .o6(u_p3_g56_o6));
`endif
  wire u_p3_g57_o5, u_p3_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h30c08b2d481c4482)) u_p3_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g57_o5), .O6(u_p3_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'h30c08b2d481c4482)) u_p3_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g57_o5), .o6(u_p3_g57_o6));
`endif
  wire u_p3_g58_o5, u_p3_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h259a4a8002458106)) u_p3_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g58_o5), .O6(u_p3_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h259a4a8002458106)) u_p3_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g58_o5), .o6(u_p3_g58_o6));
`endif
  wire u_p3_g59_o5, u_p3_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha200de2801ae2102)) u_p3_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g59_o5), .O6(u_p3_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'ha200de2801ae2102)) u_p3_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g59_o5), .o6(u_p3_g59_o6));
`endif
  wire u_p3_g60_o5, u_p3_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf721a62008c8415b)) u_p3_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g60_o5), .O6(u_p3_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'hf721a62008c8415b)) u_p3_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g60_o5), .o6(u_p3_g60_o6));
`endif
  wire u_p3_g61_o5, u_p3_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hee62a64411105832)) u_p3_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g61_o5), .O6(u_p3_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'hee62a64411105832)) u_p3_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g61_o5), .o6(u_p3_g61_o6));
`endif
  wire u_p3_g62_o5, u_p3_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0c305290b0cb844a)) u_p3_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g62_o5), .O6(u_p3_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c305290b0cb844a)) u_p3_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g62_o5), .o6(u_p3_g62_o6));
`endif
  wire u_p3_g63_o5, u_p3_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hca50762b210c89c0)) u_p3_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p3_g63_o5), .O6(u_p3_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'hca50762b210c89c0)) u_p3_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p3_g63_o5), .o6(u_p3_g63_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h0c442ae041b8c405)) u_p4_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g4_o5), .O6(u_p4_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h0c442ae041b8c405)) u_p4_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g4_o5), .o6(u_p4_g4_o6));
`endif
  wire u_p4_g5_o5, u_p4_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0035a5ee02404211)) u_p4_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g5_o5), .O6(u_p4_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h0035a5ee02404211)) u_p4_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g5_o5), .o6(u_p4_g5_o6));
`endif
  wire u_p4_g6_o5, u_p4_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd44810c020364f11)) u_p4_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g6_o5), .O6(u_p4_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'hd44810c020364f11)) u_p4_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g6_o5), .o6(u_p4_g6_o6));
`endif
  wire u_p4_g7_o5, u_p4_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h80b40c11070be10e)) u_p4_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g7_o5), .O6(u_p4_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h80b40c11070be10e)) u_p4_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g7_o5), .o6(u_p4_g7_o6));
`endif
  wire u_p4_g8_o5, u_p4_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha9c21a621619a480)) u_p4_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g8_o5), .O6(u_p4_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'ha9c21a621619a480)) u_p4_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g8_o5), .o6(u_p4_g8_o6));
`endif
  wire u_p4_g9_o5, u_p4_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h912460f026d20107)) u_p4_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g9_o5), .O6(u_p4_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'h912460f026d20107)) u_p4_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g9_o5), .o6(u_p4_g9_o6));
`endif
  wire u_p4_g10_o5, u_p4_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9241a967441c4208)) u_p4_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g10_o5), .O6(u_p4_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h9241a967441c4208)) u_p4_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g10_o5), .o6(u_p4_g10_o6));
`endif
  wire u_p4_g11_o5, u_p4_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h03b50310b800acc1)) u_p4_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g11_o5), .O6(u_p4_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h03b50310b800acc1)) u_p4_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g11_o5), .o6(u_p4_g11_o6));
`endif
  wire u_p4_g12_o5, u_p4_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha404545819a22b80)) u_p4_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g12_o5), .O6(u_p4_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'ha404545819a22b80)) u_p4_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g12_o5), .o6(u_p4_g12_o6));
`endif
  wire u_p4_g13_o5, u_p4_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2090a2ca806d4111)) u_p4_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g13_o5), .O6(u_p4_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h2090a2ca806d4111)) u_p4_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g13_o5), .o6(u_p4_g13_o6));
`endif
  wire u_p4_g14_o5, u_p4_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a006c0041a60309)) u_p4_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g14_o5), .O6(u_p4_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a006c0041a60309)) u_p4_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g14_o5), .o6(u_p4_g14_o6));
`endif
  wire u_p4_g15_o5, u_p4_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h016847803e05a03a)) u_p4_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g15_o5), .O6(u_p4_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h016847803e05a03a)) u_p4_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g15_o5), .o6(u_p4_g15_o6));
`endif
  wire u_p4_g16_o5, u_p4_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd888894301156604)) u_p4_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g16_o5), .O6(u_p4_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'hd888894301156604)) u_p4_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g16_o5), .o6(u_p4_g16_o6));
`endif
  wire u_p4_g17_o5, u_p4_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1504089102f29660)) u_p4_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g17_o5), .O6(u_p4_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h1504089102f29660)) u_p4_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g17_o5), .o6(u_p4_g17_o6));
`endif
  wire u_p4_g18_o5, u_p4_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a61200631861a90)) u_p4_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g18_o5), .O6(u_p4_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a61200631861a90)) u_p4_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g18_o5), .o6(u_p4_g18_o6));
`endif
  wire u_p4_g19_o5, u_p4_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h011013c2e42cc810)) u_p4_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g19_o5), .O6(u_p4_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h011013c2e42cc810)) u_p4_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g19_o5), .o6(u_p4_g19_o6));
`endif
  wire u_p4_g20_o5, u_p4_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3515058048a09a19)) u_p4_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g20_o5), .O6(u_p4_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'h3515058048a09a19)) u_p4_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g20_o5), .o6(u_p4_g20_o6));
`endif
  wire u_p4_g21_o5, u_p4_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20c290200c2907d8)) u_p4_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g21_o5), .O6(u_p4_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h20c290200c2907d8)) u_p4_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g21_o5), .o6(u_p4_g21_o6));
`endif
  wire u_p4_g22_o5, u_p4_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h48e95c032004a130)) u_p4_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g22_o5), .O6(u_p4_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h48e95c032004a130)) u_p4_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g22_o5), .o6(u_p4_g22_o6));
`endif
  wire u_p4_g23_o5, u_p4_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb168c9500a9510ae)) u_p4_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g23_o5), .O6(u_p4_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'hb168c9500a9510ae)) u_p4_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g23_o5), .o6(u_p4_g23_o6));
`endif
  wire u_p4_g24_o5, u_p4_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha80012a24121494c)) u_p4_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g24_o5), .O6(u_p4_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'ha80012a24121494c)) u_p4_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g24_o5), .o6(u_p4_g24_o6));
`endif
  wire u_p4_g25_o5, u_p4_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h702980888f461050)) u_p4_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g25_o5), .O6(u_p4_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h702980888f461050)) u_p4_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g25_o5), .o6(u_p4_g25_o6));
`endif
  wire u_p4_g26_o5, u_p4_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hea0cb8f010824002)) u_p4_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g26_o5), .O6(u_p4_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'hea0cb8f010824002)) u_p4_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g26_o5), .o6(u_p4_g26_o6));
`endif
  wire u_p4_g27_o5, u_p4_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h203202b4d8083c49)) u_p4_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g27_o5), .O6(u_p4_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h203202b4d8083c49)) u_p4_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g27_o5), .o6(u_p4_g27_o6));
`endif
  wire u_p4_g28_o5, u_p4_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1505cff8e0201007)) u_p4_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g28_o5), .O6(u_p4_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'h1505cff8e0201007)) u_p4_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g28_o5), .o6(u_p4_g28_o6));
`endif
  wire u_p4_g29_o5, u_p4_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc4a1338603428041)) u_p4_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g29_o5), .O6(u_p4_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'hc4a1338603428041)) u_p4_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g29_o5), .o6(u_p4_g29_o6));
`endif
  wire u_p4_g30_o5, u_p4_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h555200042aad0cf3)) u_p4_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g30_o5), .O6(u_p4_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h555200042aad0cf3)) u_p4_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g30_o5), .o6(u_p4_g30_o6));
`endif
  wire u_p4_g31_o5, u_p4_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3093608202089520)) u_p4_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g31_o5), .O6(u_p4_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h3093608202089520)) u_p4_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g31_o5), .o6(u_p4_g31_o6));
`endif
  wire u_p4_g32_o5, u_p4_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h248010f0d140ed0d)) u_p4_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g32_o5), .O6(u_p4_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'h248010f0d140ed0d)) u_p4_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g32_o5), .o6(u_p4_g32_o6));
`endif
  wire u_p4_g33_o5, u_p4_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00908361f6690884)) u_p4_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g33_o5), .O6(u_p4_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'h00908361f6690884)) u_p4_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g33_o5), .o6(u_p4_g33_o6));
`endif
  wire u_p4_g34_o5, u_p4_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h069b390b80208440)) u_p4_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g34_o5), .O6(u_p4_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'h069b390b80208440)) u_p4_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g34_o5), .o6(u_p4_g34_o6));
`endif
  wire u_p4_g35_o5, u_p4_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h31c100888626e752)) u_p4_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g35_o5), .O6(u_p4_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'h31c100888626e752)) u_p4_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g35_o5), .o6(u_p4_g35_o6));
`endif
  wire u_p4_g36_o5, u_p4_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0250932c18822c50)) u_p4_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g36_o5), .O6(u_p4_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h0250932c18822c50)) u_p4_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g36_o5), .o6(u_p4_g36_o6));
`endif
  wire u_p4_g37_o5, u_p4_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1e250041c09847bc)) u_p4_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g37_o5), .O6(u_p4_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h1e250041c09847bc)) u_p4_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g37_o5), .o6(u_p4_g37_o6));
`endif
  wire u_p4_g38_o5, u_p4_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3085290249224481)) u_p4_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g38_o5), .O6(u_p4_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h3085290249224481)) u_p4_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g38_o5), .o6(u_p4_g38_o6));
`endif
  wire u_p4_g39_o5, u_p4_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb0292c0004c49215)) u_p4_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g39_o5), .O6(u_p4_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'hb0292c0004c49215)) u_p4_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g39_o5), .o6(u_p4_g39_o6));
`endif
  wire u_p4_g40_o5, u_p4_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc8682a0616154030)) u_p4_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g40_o5), .O6(u_p4_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'hc8682a0616154030)) u_p4_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g40_o5), .o6(u_p4_g40_o6));
`endif
  wire u_p4_g41_o5, u_p4_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h880830f011f10e07)) u_p4_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g41_o5), .O6(u_p4_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h880830f011f10e07)) u_p4_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g41_o5), .o6(u_p4_g41_o6));
`endif
  wire u_p4_g42_o5, u_p4_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0282a1524c3850a1)) u_p4_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g42_o5), .O6(u_p4_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h0282a1524c3850a1)) u_p4_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g42_o5), .o6(u_p4_g42_o6));
`endif
  wire u_p4_g43_o5, u_p4_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0b8d01fe60329001)) u_p4_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g43_o5), .O6(u_p4_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'h0b8d01fe60329001)) u_p4_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g43_o5), .o6(u_p4_g43_o6));
`endif
  wire u_p4_g44_o5, u_p4_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc760004528940eb0)) u_p4_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g44_o5), .O6(u_p4_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'hc760004528940eb0)) u_p4_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g44_o5), .o6(u_p4_g44_o6));
`endif
  wire u_p4_g45_o5, u_p4_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb8a81840061024b0)) u_p4_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g45_o5), .O6(u_p4_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'hb8a81840061024b0)) u_p4_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g45_o5), .o6(u_p4_g45_o6));
`endif
  wire u_p4_g46_o5, u_p4_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha70029a048e31458)) u_p4_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g46_o5), .O6(u_p4_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'ha70029a048e31458)) u_p4_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g46_o5), .o6(u_p4_g46_o6));
`endif
  wire u_p4_g47_o5, u_p4_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h22e810a751028958)) u_p4_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g47_o5), .O6(u_p4_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h22e810a751028958)) u_p4_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g47_o5), .o6(u_p4_g47_o6));
`endif
  wire u_p4_g48_o5, u_p4_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h81c219031415a680)) u_p4_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g48_o5), .O6(u_p4_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h81c219031415a680)) u_p4_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g48_o5), .o6(u_p4_g48_o6));
`endif
  wire u_p4_g49_o5, u_p4_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0d2100ca00800b20)) u_p4_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g49_o5), .O6(u_p4_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'h0d2100ca00800b20)) u_p4_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g49_o5), .o6(u_p4_g49_o6));
`endif
  wire u_p4_g50_o5, u_p4_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8440034770024888)) u_p4_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g50_o5), .O6(u_p4_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h8440034770024888)) u_p4_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g50_o5), .o6(u_p4_g50_o6));
`endif
  wire u_p4_g51_o5, u_p4_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01800010b0400869)) u_p4_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g51_o5), .O6(u_p4_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'h01800010b0400869)) u_p4_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g51_o5), .o6(u_p4_g51_o6));
`endif
  wire u_p4_g52_o5, u_p4_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h594a0242a6013008)) u_p4_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g52_o5), .O6(u_p4_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h594a0242a6013008)) u_p4_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g52_o5), .o6(u_p4_g52_o6));
`endif
  wire u_p4_g53_o5, u_p4_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h40244ab0a51a900e)) u_p4_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g53_o5), .O6(u_p4_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h40244ab0a51a900e)) u_p4_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g53_o5), .o6(u_p4_g53_o6));
`endif
  wire u_p4_g54_o5, u_p4_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h203088380c002440)) u_p4_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g54_o5), .O6(u_p4_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h203088380c002440)) u_p4_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g54_o5), .o6(u_p4_g54_o6));
`endif
  wire u_p4_g55_o5, u_p4_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1f04a10cc0300412)) u_p4_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g55_o5), .O6(u_p4_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h1f04a10cc0300412)) u_p4_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g55_o5), .o6(u_p4_g55_o6));
`endif
  wire u_p4_g56_o5, u_p4_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hbc4249034081b09c)) u_p4_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g56_o5), .O6(u_p4_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'hbc4249034081b09c)) u_p4_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g56_o5), .o6(u_p4_g56_o6));
`endif
  wire u_p4_g57_o5, u_p4_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h24214c4002d23116)) u_p4_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g57_o5), .O6(u_p4_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'h24214c4002d23116)) u_p4_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g57_o5), .o6(u_p4_g57_o6));
`endif
  wire u_p4_g58_o5, u_p4_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2b101377048a4400)) u_p4_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g58_o5), .O6(u_p4_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h2b101377048a4400)) u_p4_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g58_o5), .o6(u_p4_g58_o6));
`endif
  wire u_p4_g59_o5, u_p4_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02900328d0288813)) u_p4_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g59_o5), .O6(u_p4_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'h02900328d0288813)) u_p4_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g59_o5), .o6(u_p4_g59_o6));
`endif
  wire u_p4_g60_o5, u_p4_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10432439258483c2)) u_p4_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g60_o5), .O6(u_p4_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h10432439258483c2)) u_p4_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g60_o5), .o6(u_p4_g60_o6));
`endif
  wire u_p4_g61_o5, u_p4_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6c60051b92937a60)) u_p4_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g61_o5), .O6(u_p4_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h6c60051b92937a60)) u_p4_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g61_o5), .o6(u_p4_g61_o6));
`endif
  wire u_p4_g62_o5, u_p4_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a2069d9510f8626)) u_p4_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g62_o5), .O6(u_p4_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a2069d9510f8626)) u_p4_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g62_o5), .o6(u_p4_g62_o6));
`endif
  wire u_p4_g63_o5, u_p4_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6052e0c093041917)) u_p4_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p4_g63_o5), .O6(u_p4_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h6052e0c093041917)) u_p4_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p4_g63_o5), .o6(u_p4_g63_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h88901d0c07056202)) u_p5_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g4_o5), .O6(u_p5_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h88901d0c07056202)) u_p5_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g4_o5), .o6(u_p5_g4_o6));
`endif
  wire u_p5_g5_o5, u_p5_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5029153a2b908a40)) u_p5_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g5_o5), .O6(u_p5_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h5029153a2b908a40)) u_p5_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g5_o5), .o6(u_p5_g5_o6));
`endif
  wire u_p5_g6_o5, u_p5_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h81e344895c100064)) u_p5_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g6_o5), .O6(u_p5_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h81e344895c100064)) u_p5_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g6_o5), .o6(u_p5_g6_o6));
`endif
  wire u_p5_g7_o5, u_p5_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0e008490f1081049)) u_p5_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g7_o5), .O6(u_p5_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h0e008490f1081049)) u_p5_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g7_o5), .o6(u_p5_g7_o6));
`endif
  wire u_p5_g8_o5, u_p5_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2244186a9119a415)) u_p5_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g8_o5), .O6(u_p5_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'h2244186a9119a415)) u_p5_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g8_o5), .o6(u_p5_g8_o6));
`endif
  wire u_p5_g9_o5, u_p5_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10f404624e08c211)) u_p5_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g9_o5), .O6(u_p5_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'h10f404624e08c211)) u_p5_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g9_o5), .o6(u_p5_g9_o6));
`endif
  wire u_p5_g10_o5, u_p5_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h97c230a80805ca05)) u_p5_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g10_o5), .O6(u_p5_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h97c230a80805ca05)) u_p5_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g10_o5), .o6(u_p5_g10_o6));
`endif
  wire u_p5_g11_o5, u_p5_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc09400902f2a1227)) u_p5_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g11_o5), .O6(u_p5_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'hc09400902f2a1227)) u_p5_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g11_o5), .o6(u_p5_g11_o6));
`endif
  wire u_p5_g12_o5, u_p5_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb41c01830b406a6c)) u_p5_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g12_o5), .O6(u_p5_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'hb41c01830b406a6c)) u_p5_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g12_o5), .o6(u_p5_g12_o6));
`endif
  wire u_p5_g13_o5, u_p5_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5258d8a08500231b)) u_p5_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g13_o5), .O6(u_p5_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h5258d8a08500231b)) u_p5_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g13_o5), .o6(u_p5_g13_o6));
`endif
  wire u_p5_g14_o5, u_p5_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20198c334526738c)) u_p5_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g14_o5), .O6(u_p5_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h20198c334526738c)) u_p5_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g14_o5), .o6(u_p5_g14_o6));
`endif
  wire u_p5_g15_o5, u_p5_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h058c9212d0514801)) u_p5_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g15_o5), .O6(u_p5_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h058c9212d0514801)) u_p5_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g15_o5), .o6(u_p5_g15_o6));
`endif
  wire u_p5_g16_o5, u_p5_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h884a3b0343818074)) u_p5_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g16_o5), .O6(u_p5_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h884a3b0343818074)) u_p5_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g16_o5), .o6(u_p5_g16_o6));
`endif
  wire u_p5_g17_o5, u_p5_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h700d08880ec21125)) u_p5_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g17_o5), .O6(u_p5_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h700d08880ec21125)) u_p5_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g17_o5), .o6(u_p5_g17_o6));
`endif
  wire u_p5_g18_o5, u_p5_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hca04944315820024)) u_p5_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g18_o5), .O6(u_p5_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'hca04944315820024)) u_p5_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g18_o5), .o6(u_p5_g18_o6));
`endif
  wire u_p5_g19_o5, u_p5_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01300314e0092c48)) u_p5_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g19_o5), .O6(u_p5_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h01300314e0092c48)) u_p5_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g19_o5), .o6(u_p5_g19_o6));
`endif
  wire u_p5_g20_o5, u_p5_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0780c810a8291040)) u_p5_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g20_o5), .O6(u_p5_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'h0780c810a8291040)) u_p5_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g20_o5), .o6(u_p5_g20_o6));
`endif
  wire u_p5_g21_o5, u_p5_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4dc0824380366510)) u_p5_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g21_o5), .O6(u_p5_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h4dc0824380366510)) u_p5_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g21_o5), .o6(u_p5_g21_o6));
`endif
  wire u_p5_g22_o5, u_p5_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he062a2c00a850406)) u_p5_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g22_o5), .O6(u_p5_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'he062a2c00a850406)) u_p5_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g22_o5), .o6(u_p5_g22_o6));
`endif
  wire u_p5_g23_o5, u_p5_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he044649801a19046)) u_p5_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g23_o5), .O6(u_p5_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'he044649801a19046)) u_p5_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g23_o5), .o6(u_p5_g23_o6));
`endif
  wire u_p5_g24_o5, u_p5_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00c6500dab10a120)) u_p5_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g24_o5), .O6(u_p5_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'h00c6500dab10a120)) u_p5_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g24_o5), .o6(u_p5_g24_o6));
`endif
  wire u_p5_g25_o5, u_p5_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h61487c0608810241)) u_p5_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g25_o5), .O6(u_p5_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h61487c0608810241)) u_p5_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g25_o5), .o6(u_p5_g25_o6));
`endif
  wire u_p5_g26_o5, u_p5_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01c606509631012c)) u_p5_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g26_o5), .O6(u_p5_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'h01c606509631012c)) u_p5_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g26_o5), .o6(u_p5_g26_o6));
`endif
  wire u_p5_g27_o5, u_p5_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2422a2500b98002a)) u_p5_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g27_o5), .O6(u_p5_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'h2422a2500b98002a)) u_p5_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g27_o5), .o6(u_p5_g27_o6));
`endif
  wire u_p5_g28_o5, u_p5_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h59aa204b8411d510)) u_p5_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g28_o5), .O6(u_p5_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'h59aa204b8411d510)) u_p5_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g28_o5), .o6(u_p5_g28_o6));
`endif
  wire u_p5_g29_o5, u_p5_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h016159586c808621)) u_p5_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g29_o5), .O6(u_p5_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'h016159586c808621)) u_p5_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g29_o5), .o6(u_p5_g29_o6));
`endif
  wire u_p5_g30_o5, u_p5_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3104402c8eb10851)) u_p5_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g30_o5), .O6(u_p5_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h3104402c8eb10851)) u_p5_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g30_o5), .o6(u_p5_g30_o6));
`endif
  wire u_p5_g31_o5, u_p5_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h200598509582408c)) u_p5_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g31_o5), .O6(u_p5_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h200598509582408c)) u_p5_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g31_o5), .o6(u_p5_g31_o6));
`endif
  wire u_p5_g32_o5, u_p5_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h22b681a649484e49)) u_p5_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g32_o5), .O6(u_p5_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'h22b681a649484e49)) u_p5_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g32_o5), .o6(u_p5_g32_o6));
`endif
  wire u_p5_g33_o5, u_p5_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h010100007a5c38ec)) u_p5_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g33_o5), .O6(u_p5_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'h010100007a5c38ec)) u_p5_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g33_o5), .o6(u_p5_g33_o6));
`endif
  wire u_p5_g34_o5, u_p5_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h7681480501000010)) u_p5_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g34_o5), .O6(u_p5_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'h7681480501000010)) u_p5_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g34_o5), .o6(u_p5_g34_o6));
`endif
  wire u_p5_g35_o5, u_p5_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00939118f6604cc6)) u_p5_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g35_o5), .O6(u_p5_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'h00939118f6604cc6)) u_p5_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g35_o5), .o6(u_p5_g35_o6));
`endif
  wire u_p5_g36_o5, u_p5_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2c998294d2406900)) u_p5_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g36_o5), .O6(u_p5_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h2c998294d2406900)) u_p5_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g36_o5), .o6(u_p5_g36_o6));
`endif
  wire u_p5_g37_o5, u_p5_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h10a23f246144c00a)) u_p5_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g37_o5), .O6(u_p5_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h10a23f246144c00a)) u_p5_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g37_o5), .o6(u_p5_g37_o6));
`endif
  wire u_p5_g38_o5, u_p5_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h453a0c9e2a812260)) u_p5_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g38_o5), .O6(u_p5_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h453a0c9e2a812260)) u_p5_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g38_o5), .o6(u_p5_g38_o6));
`endif
  wire u_p5_g39_o5, u_p5_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h27058801c05a6008)) u_p5_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g39_o5), .O6(u_p5_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'h27058801c05a6008)) u_p5_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g39_o5), .o6(u_p5_g39_o6));
`endif
  wire u_p5_g40_o5, u_p5_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he8c40a2216193191)) u_p5_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g40_o5), .O6(u_p5_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'he8c40a2216193191)) u_p5_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g40_o5), .o6(u_p5_g40_o6));
`endif
  wire u_p5_g41_o5, u_p5_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h480be04811d41ea7)) u_p5_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g41_o5), .O6(u_p5_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h480be04811d41ea7)) u_p5_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g41_o5), .o6(u_p5_g41_o6));
`endif
  wire u_p5_g42_o5, u_p5_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h82c0a7505d1e08a8)) u_p5_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g42_o5), .O6(u_p5_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h82c0a7505d1e08a8)) u_p5_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g42_o5), .o6(u_p5_g42_o6));
`endif
  wire u_p5_g43_o5, u_p5_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0993033650089841)) u_p5_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g43_o5), .O6(u_p5_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'h0993033650089841)) u_p5_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g43_o5), .o6(u_p5_g43_o6));
`endif
  wire u_p5_g44_o5, u_p5_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6400240418349920)) u_p5_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g44_o5), .O6(u_p5_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h6400240418349920)) u_p5_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g44_o5), .o6(u_p5_g44_o6));
`endif
  wire u_p5_g45_o5, u_p5_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0a222a242550c40a)) u_p5_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g45_o5), .O6(u_p5_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h0a222a242550c40a)) u_p5_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g45_o5), .o6(u_p5_g45_o6));
`endif
  wire u_p5_g46_o5, u_p5_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4402091020c5906d)) u_p5_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g46_o5), .O6(u_p5_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'h4402091020c5906d)) u_p5_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g46_o5), .o6(u_p5_g46_o6));
`endif
  wire u_p5_g47_o5, u_p5_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6501889710d00100)) u_p5_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g47_o5), .O6(u_p5_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h6501889710d00100)) u_p5_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g47_o5), .o6(u_p5_g47_o6));
`endif
  wire u_p5_g48_o5, u_p5_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h202800231005c4c0)) u_p5_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g48_o5), .O6(u_p5_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h202800231005c4c0)) u_p5_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g48_o5), .o6(u_p5_g48_o6));
`endif
  wire u_p5_g49_o5, u_p5_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8c29100f62862400)) u_p5_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g49_o5), .O6(u_p5_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'h8c29100f62862400)) u_p5_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g49_o5), .o6(u_p5_g49_o6));
`endif
  wire u_p5_g50_o5, u_p5_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h234020c144220600)) u_p5_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g50_o5), .O6(u_p5_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h234020c144220600)) u_p5_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g50_o5), .o6(u_p5_g50_o6));
`endif
  wire u_p5_g51_o5, u_p5_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h019c8320186050c4)) u_p5_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g51_o5), .O6(u_p5_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'h019c8320186050c4)) u_p5_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g51_o5), .o6(u_p5_g51_o6));
`endif
  wire u_p5_g52_o5, u_p5_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h000e000a12c09f20)) u_p5_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g52_o5), .O6(u_p5_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h000e000a12c09f20)) u_p5_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g52_o5), .o6(u_p5_g52_o6));
`endif
  wire u_p5_g53_o5, u_p5_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0118904240064c99)) u_p5_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g53_o5), .O6(u_p5_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h0118904240064c99)) u_p5_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g53_o5), .o6(u_p5_g53_o6));
`endif
  wire u_p5_g54_o5, u_p5_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h084ea24122b0189a)) u_p5_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g54_o5), .O6(u_p5_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h084ea24122b0189a)) u_p5_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g54_o5), .o6(u_p5_g54_o6));
`endif
  wire u_p5_g55_o5, u_p5_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h408843c01e02003c)) u_p5_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g55_o5), .O6(u_p5_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h408843c01e02003c)) u_p5_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g55_o5), .o6(u_p5_g55_o6));
`endif
  wire u_p5_g56_o5, u_p5_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4b00a685b4861142)) u_p5_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g56_o5), .O6(u_p5_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'h4b00a685b4861142)) u_p5_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g56_o5), .o6(u_p5_g56_o6));
`endif
  wire u_p5_g57_o5, u_p5_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8380484804359686)) u_p5_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g57_o5), .O6(u_p5_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'h8380484804359686)) u_p5_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g57_o5), .o6(u_p5_g57_o6));
`endif
  wire u_p5_g58_o5, u_p5_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h81204810005f0221)) u_p5_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g58_o5), .O6(u_p5_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h81204810005f0221)) u_p5_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g58_o5), .o6(u_p5_g58_o6));
`endif
  wire u_p5_g59_o5, u_p5_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he45f03750080c008)) u_p5_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g59_o5), .O6(u_p5_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'he45f03750080c008)) u_p5_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g59_o5), .o6(u_p5_g59_o6));
`endif
  wire u_p5_g60_o5, u_p5_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6a52a60400805968)) u_p5_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g60_o5), .O6(u_p5_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h6a52a60400805968)) u_p5_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g60_o5), .o6(u_p5_g60_o6));
`endif
  wire u_p5_g61_o5, u_p5_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc262024035193132)) u_p5_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g61_o5), .O6(u_p5_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'hc262024035193132)) u_p5_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g61_o5), .o6(u_p5_g61_o6));
`endif
  wire u_p5_g62_o5, u_p5_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha02049501543860c)) u_p5_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g62_o5), .O6(u_p5_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'ha02049501543860c)) u_p5_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g62_o5), .o6(u_p5_g62_o6));
`endif
  wire u_p5_g63_o5, u_p5_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2815a3a002801800)) u_p5_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p5_g63_o5), .O6(u_p5_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h2815a3a002801800)) u_p5_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p5_g63_o5), .o6(u_p5_g63_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'h6980e04284550e9c)) u_p6_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g4_o5), .O6(u_p6_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'h6980e04284550e9c)) u_p6_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g4_o5), .o6(u_p6_g4_o6));
`endif
  wire u_p6_g5_o5, u_p6_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00e82091c713012e)) u_p6_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g5_o5), .O6(u_p6_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h00e82091c713012e)) u_p6_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g5_o5), .o6(u_p6_g5_o6));
`endif
  wire u_p6_g6_o5, u_p6_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h68d400b68208e308)) u_p6_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g6_o5), .O6(u_p6_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h68d400b68208e308)) u_p6_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g6_o5), .o6(u_p6_g6_o6));
`endif
  wire u_p6_g7_o5, u_p6_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5380997bac5a6600)) u_p6_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g7_o5), .O6(u_p6_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'h5380997bac5a6600)) u_p6_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g7_o5), .o6(u_p6_g7_o6));
`endif
  wire u_p6_g8_o5, u_p6_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h803205404d4d3881)) u_p6_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g8_o5), .O6(u_p6_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'h803205404d4d3881)) u_p6_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g8_o5), .o6(u_p6_g8_o6));
`endif
  wire u_p6_g9_o5, u_p6_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h68a8800a96476cb1)) u_p6_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g9_o5), .O6(u_p6_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'h68a8800a96476cb1)) u_p6_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g9_o5), .o6(u_p6_g9_o6));
`endif
  wire u_p6_g10_o5, u_p6_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hea095f0501260032)) u_p6_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g10_o5), .O6(u_p6_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'hea095f0501260032)) u_p6_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g10_o5), .o6(u_p6_g10_o6));
`endif
  wire u_p6_g11_o5, u_p6_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h07821100784528c0)) u_p6_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g11_o5), .O6(u_p6_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'h07821100784528c0)) u_p6_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g11_o5), .o6(u_p6_g11_o6));
`endif
  wire u_p6_g12_o5, u_p6_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5214410889433064)) u_p6_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g12_o5), .O6(u_p6_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'h5214410889433064)) u_p6_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g12_o5), .o6(u_p6_g12_o6));
`endif
  wire u_p6_g13_o5, u_p6_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h3244882585930452)) u_p6_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g13_o5), .O6(u_p6_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h3244882585930452)) u_p6_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g13_o5), .o6(u_p6_g13_o6));
`endif
  wire u_p6_g14_o5, u_p6_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h601808008d43742a)) u_p6_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g14_o5), .O6(u_p6_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h601808008d43742a)) u_p6_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g14_o5), .o6(u_p6_g14_o6));
`endif
  wire u_p6_g15_o5, u_p6_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8308c6e818710110)) u_p6_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g15_o5), .O6(u_p6_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h8308c6e818710110)) u_p6_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g15_o5), .o6(u_p6_g15_o6));
`endif
  wire u_p6_g16_o5, u_p6_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h89428f23543c0084)) u_p6_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g16_o5), .O6(u_p6_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h89428f23543c0084)) u_p6_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g16_o5), .o6(u_p6_g16_o6));
`endif
  wire u_p6_g17_o5, u_p6_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h740da01083c21fe5)) u_p6_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g17_o5), .O6(u_p6_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h740da01083c21fe5)) u_p6_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g17_o5), .o6(u_p6_g17_o6));
`endif
  wire u_p6_g18_o5, u_p6_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc201b345200a08b2)) u_p6_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g18_o5), .O6(u_p6_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'hc201b345200a08b2)) u_p6_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g18_o5), .o6(u_p6_g18_o6));
`endif
  wire u_p6_g19_o5, u_p6_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00bb038e7a00bc61)) u_p6_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g19_o5), .O6(u_p6_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h00bb038e7a00bc61)) u_p6_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g19_o5), .o6(u_p6_g19_o6));
`endif
  wire u_p6_g20_o5, u_p6_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0222080261d4d1ed)) u_p6_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g20_o5), .O6(u_p6_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'h0222080261d4d1ed)) u_p6_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g20_o5), .o6(u_p6_g20_o6));
`endif
  wire u_p6_g21_o5, u_p6_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0e8983e871741014)) u_p6_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g21_o5), .O6(u_p6_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h0e8983e871741014)) u_p6_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g21_o5), .o6(u_p6_g21_o6));
`endif
  wire u_p6_g22_o5, u_p6_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h21e2a0bb88014f44)) u_p6_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g22_o5), .O6(u_p6_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h21e2a0bb88014f44)) u_p6_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g22_o5), .o6(u_p6_g22_o6));
`endif
  wire u_p6_g23_o5, u_p6_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1a0c0d5c85b3c000)) u_p6_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g23_o5), .O6(u_p6_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h1a0c0d5c85b3c000)) u_p6_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g23_o5), .o6(u_p6_g23_o6));
`endif
  wire u_p6_g24_o5, u_p6_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8100f02a70980040)) u_p6_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g24_o5), .O6(u_p6_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'h8100f02a70980040)) u_p6_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g24_o5), .o6(u_p6_g24_o6));
`endif
  wire u_p6_g25_o5, u_p6_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0021063089ca41c6)) u_p6_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g25_o5), .O6(u_p6_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h0021063089ca41c6)) u_p6_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g25_o5), .o6(u_p6_g25_o6));
`endif
  wire u_p6_g26_o5, u_p6_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h39949d0142430004)) u_p6_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g26_o5), .O6(u_p6_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'h39949d0142430004)) u_p6_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g26_o5), .o6(u_p6_g26_o6));
`endif
  wire u_p6_g27_o5, u_p6_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd2218a2c001631c0)) u_p6_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g27_o5), .O6(u_p6_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'hd2218a2c001631c0)) u_p6_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g27_o5), .o6(u_p6_g27_o6));
`endif
  wire u_p6_g28_o5, u_p6_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h821c59810c210240)) u_p6_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g28_o5), .O6(u_p6_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'h821c59810c210240)) u_p6_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g28_o5), .o6(u_p6_g28_o6));
`endif
  wire u_p6_g29_o5, u_p6_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h77329a438009459c)) u_p6_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g29_o5), .O6(u_p6_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'h77329a438009459c)) u_p6_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g29_o5), .o6(u_p6_g29_o6));
`endif
  wire u_p6_g30_o5, u_p6_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h003b32720a44440c)) u_p6_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g30_o5), .O6(u_p6_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h003b32720a44440c)) u_p6_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g30_o5), .o6(u_p6_g30_o6));
`endif
  wire u_p6_g31_o5, u_p6_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9d0eac1162311026)) u_p6_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g31_o5), .O6(u_p6_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h9d0eac1162311026)) u_p6_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g31_o5), .o6(u_p6_g31_o6));
`endif
  wire u_p6_g32_o5, u_p6_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4849108123100332)) u_p6_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g32_o5), .O6(u_p6_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'h4849108123100332)) u_p6_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g32_o5), .o6(u_p6_g32_o6));
`endif
  wire u_p6_g33_o5, u_p6_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5140606a04210215)) u_p6_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g33_o5), .O6(u_p6_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'h5140606a04210215)) u_p6_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g33_o5), .o6(u_p6_g33_o6));
`endif
  wire u_p6_g34_o5, u_p6_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h048202304225b9c0)) u_p6_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g34_o5), .O6(u_p6_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'h048202304225b9c0)) u_p6_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g34_o5), .o6(u_p6_g34_o6));
`endif
  wire u_p6_g35_o5, u_p6_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h9546944400394300)) u_p6_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g35_o5), .O6(u_p6_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'h9546944400394300)) u_p6_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g35_o5), .o6(u_p6_g35_o6));
`endif
  wire u_p6_g36_o5, u_p6_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h08b0b03ab5484c00)) u_p6_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g36_o5), .O6(u_p6_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h08b0b03ab5484c00)) u_p6_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g36_o5), .o6(u_p6_g36_o6));
`endif
  wire u_p6_g37_o5, u_p6_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h19002a14c2da0003)) u_p6_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g37_o5), .O6(u_p6_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h19002a14c2da0003)) u_p6_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g37_o5), .o6(u_p6_g37_o6));
`endif
  wire u_p6_g38_o5, u_p6_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h300015510d264a20)) u_p6_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g38_o5), .O6(u_p6_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'h300015510d264a20)) u_p6_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g38_o5), .o6(u_p6_g38_o6));
`endif
  wire u_p6_g39_o5, u_p6_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0089081838406246)) u_p6_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g39_o5), .O6(u_p6_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'h0089081838406246)) u_p6_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g39_o5), .o6(u_p6_g39_o6));
`endif
  wire u_p6_g40_o5, u_p6_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h14bde49ca8421b63)) u_p6_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g40_o5), .O6(u_p6_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h14bde49ca8421b63)) u_p6_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g40_o5), .o6(u_p6_g40_o6));
`endif
  wire u_p6_g41_o5, u_p6_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h82c213a7692de450)) u_p6_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g41_o5), .O6(u_p6_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h82c213a7692de450)) u_p6_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g41_o5), .o6(u_p6_g41_o6));
`endif
  wire u_p6_g42_o5, u_p6_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1d1e400882e1b157)) u_p6_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g42_o5), .O6(u_p6_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h1d1e400882e1b157)) u_p6_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g42_o5), .o6(u_p6_g42_o6));
`endif
  wire u_p6_g43_o5, u_p6_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hfc04fc4101bb031c)) u_p6_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g43_o5), .O6(u_p6_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'hfc04fc4101bb031c)) u_p6_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g43_o5), .o6(u_p6_g43_o6));
`endif
  wire u_p6_g44_o5, u_p6_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12200056281f7b00)) u_p6_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g44_o5), .O6(u_p6_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h12200056281f7b00)) u_p6_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g44_o5), .o6(u_p6_g44_o6));
`endif
  wire u_p6_g45_o5, u_p6_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1ae91804a514601a)) u_p6_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g45_o5), .O6(u_p6_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h1ae91804a514601a)) u_p6_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g45_o5), .o6(u_p6_g45_o6));
`endif
  wire u_p6_g46_o5, u_p6_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hca2a88a030d5210c)) u_p6_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g46_o5), .O6(u_p6_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'hca2a88a030d5210c)) u_p6_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g46_o5), .o6(u_p6_g46_o6));
`endif
  wire u_p6_g47_o5, u_p6_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h608989179d5456e8)) u_p6_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g47_o5), .O6(u_p6_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'h608989179d5456e8)) u_p6_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g47_o5), .o6(u_p6_g47_o6));
`endif
  wire u_p6_g48_o5, u_p6_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5495809ca8420903)) u_p6_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g48_o5), .O6(u_p6_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h5495809ca8420903)) u_p6_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g48_o5), .o6(u_p6_g48_o6));
`endif
  wire u_p6_g49_o5, u_p6_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12d01f07c9214078)) u_p6_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g49_o5), .O6(u_p6_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'h12d01f07c9214078)) u_p6_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g49_o5), .o6(u_p6_g49_o6));
`endif
  wire u_p6_g50_o5, u_p6_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h742a488882c0a355)) u_p6_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g50_o5), .O6(u_p6_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h742a488882c0a355)) u_p6_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g50_o5), .o6(u_p6_g50_o6));
`endif
  wire u_p6_g51_o5, u_p6_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hfe20ac6801d90392)) u_p6_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g51_o5), .O6(u_p6_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'hfe20ac6801d90392)) u_p6_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g51_o5), .o6(u_p6_g51_o6));
`endif
  wire u_p6_g52_o5, u_p6_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h130080000428182d)) u_p6_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g52_o5), .O6(u_p6_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h130080000428182d)) u_p6_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g52_o5), .o6(u_p6_g52_o6));
`endif
  wire u_p6_g53_o5, u_p6_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h488062d01110900e)) u_p6_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g53_o5), .O6(u_p6_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'h488062d01110900e)) u_p6_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g53_o5), .o6(u_p6_g53_o6));
`endif
  wire u_p6_g54_o5, u_p6_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h40201a2d94488040)) u_p6_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g54_o5), .O6(u_p6_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h40201a2d94488040)) u_p6_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g54_o5), .o6(u_p6_g54_o6));
`endif
  wire u_p6_g55_o5, u_p6_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h00417309080c04b0)) u_p6_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g55_o5), .O6(u_p6_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h00417309080c04b0)) u_p6_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g55_o5), .o6(u_p6_g55_o6));
`endif
  wire u_p6_g56_o5, u_p6_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha8420903560ca488)) u_p6_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g56_o5), .O6(u_p6_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'ha8420903560ca488)) u_p6_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g56_o5), .o6(u_p6_g56_o6));
`endif
  wire u_p6_g57_o5, u_p6_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h440900c002c44d2d)) u_p6_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g57_o5), .O6(u_p6_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'h440900c002c44d2d)) u_p6_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g57_o5), .o6(u_p6_g57_o6));
`endif
  wire u_p6_g58_o5, u_p6_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8a00804645000880)) u_p6_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g58_o5), .O6(u_p6_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h8a00804645000880)) u_p6_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g58_o5), .o6(u_p6_g58_o6));
`endif
  wire u_p6_g59_o5, u_p6_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h03194390c4409460)) u_p6_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g59_o5), .O6(u_p6_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'h03194390c4409460)) u_p6_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g59_o5), .o6(u_p6_g59_o6));
`endif
  wire u_p6_g60_o5, u_p6_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h36011020494c2057)) u_p6_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g60_o5), .O6(u_p6_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'h36011020494c2057)) u_p6_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g60_o5), .o6(u_p6_g60_o6));
`endif
  wire u_p6_g61_o5, u_p6_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha400a58703720a60)) u_p6_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g61_o5), .O6(u_p6_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'ha400a58703720a60)) u_p6_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g61_o5), .o6(u_p6_g61_o6));
`endif
  wire u_p6_g62_o5, u_p6_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4ec4208c30200573)) u_p6_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g62_o5), .O6(u_p6_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h4ec4208c30200573)) u_p6_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g62_o5), .o6(u_p6_g62_o6));
`endif
  wire u_p6_g63_o5, u_p6_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h95804488680d9844)) u_p6_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p6_g63_o5), .O6(u_p6_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h95804488680d9844)) u_p6_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p6_g63_o5), .o6(u_p6_g63_o6));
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
  (* keep *) LUT6_2 #(.INIT(64'he8a00341124d68a8)) u_p7_g4 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g4_o5), .O6(u_p7_g4_o6));
`else
  lut6_trit_cell #(.INIT(64'he8a00341124d68a8)) u_p7_g4 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g4_o5), .o6(u_p7_g4_o6));
`endif
  wire u_p7_g5_o5, u_p7_g5_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h082ea3f2e6110005)) u_p7_g5 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g5_o5), .O6(u_p7_g5_o6));
`else
  lut6_trit_cell #(.INIT(64'h082ea3f2e6110005)) u_p7_g5 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g5_o5), .o6(u_p7_g5_o6));
`endif
  wire u_p7_g6_o5, u_p7_g6_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h24c0108a8028a261)) u_p7_g6 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g6_o5), .O6(u_p7_g6_o6));
`else
  lut6_trit_cell #(.INIT(64'h24c0108a8028a261)) u_p7_g6 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g6_o5), .o6(u_p7_g6_o6));
`endif
  wire u_p7_g7_o5, u_p7_g7_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'haac0143a402a41c0)) u_p7_g7 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g7_o5), .O6(u_p7_g7_o6));
`else
  lut6_trit_cell #(.INIT(64'haac0143a402a41c0)) u_p7_g7 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g7_o5), .o6(u_p7_g7_o6));
`endif
  wire u_p7_g8_o5, u_p7_g8_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h441df0b0a8620e4f)) u_p7_g8 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g8_o5), .O6(u_p7_g8_o6));
`else
  lut6_trit_cell #(.INIT(64'h441df0b0a8620e4f)) u_p7_g8 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g8_o5), .o6(u_p7_g8_o6));
`endif
  wire u_p7_g9_o5, u_p7_g9_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h06f29627d80d6058)) u_p7_g9 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g9_o5), .O6(u_p7_g9_o6));
`else
  lut6_trit_cell #(.INIT(64'h06f29627d80d6058)) u_p7_g9 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g9_o5), .o6(u_p7_g9_o6));
`endif
  wire u_p7_g10_o5, u_p7_g10_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1d9a0e10e224b145)) u_p7_g10 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g10_o5), .O6(u_p7_g10_o6));
`else
  lut6_trit_cell #(.INIT(64'h1d9a0e10e224b145)) u_p7_g10 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g10_o5), .o6(u_p7_g10_o6));
`endif
  wire u_p7_g11_o5, u_p7_g11_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf860ac610095408a)) u_p7_g11 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g11_o5), .O6(u_p7_g11_o6));
`else
  lut6_trit_cell #(.INIT(64'hf860ac610095408a)) u_p7_g11 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g11_o5), .o6(u_p7_g11_o6));
`endif
  wire u_p7_g12_o5, u_p7_g12_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0207681ad8f012a0)) u_p7_g12 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g12_o5), .O6(u_p7_g12_o6));
`else
  lut6_trit_cell #(.INIT(64'h0207681ad8f012a0)) u_p7_g12 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g12_o5), .o6(u_p7_g12_o6));
`endif
  wire u_p7_g13_o5, u_p7_g13_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1018008348252734)) u_p7_g13 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g13_o5), .O6(u_p7_g13_o6));
`else
  lut6_trit_cell #(.INIT(64'h1018008348252734)) u_p7_g13 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g13_o5), .o6(u_p7_g13_o6));
`endif
  wire u_p7_g14_o5, u_p7_g14_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8911807702ae1c88)) u_p7_g14 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g14_o5), .O6(u_p7_g14_o6));
`else
  lut6_trit_cell #(.INIT(64'h8911807702ae1c88)) u_p7_g14 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g14_o5), .o6(u_p7_g14_o6));
`endif
  wire u_p7_g15_o5, u_p7_g15_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h058031927a414e28)) u_p7_g15 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g15_o5), .O6(u_p7_g15_o6));
`else
  lut6_trit_cell #(.INIT(64'h058031927a414e28)) u_p7_g15 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g15_o5), .o6(u_p7_g15_o6));
`endif
  wire u_p7_g16_o5, u_p7_g16_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h48a10254b2180583)) u_p7_g16 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g16_o5), .O6(u_p7_g16_o6));
`else
  lut6_trit_cell #(.INIT(64'h48a10254b2180583)) u_p7_g16 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g16_o5), .o6(u_p7_g16_o6));
`endif
  wire u_p7_g17_o5, u_p7_g17_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h080827507055c820)) u_p7_g17 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g17_o5), .O6(u_p7_g17_o6));
`else
  lut6_trit_cell #(.INIT(64'h080827507055c820)) u_p7_g17 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g17_o5), .o6(u_p7_g17_o6));
`endif
  wire u_p7_g18_o5, u_p7_g18_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h200284048f591163)) u_p7_g18 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g18_o5), .O6(u_p7_g18_o6));
`else
  lut6_trit_cell #(.INIT(64'h200284048f591163)) u_p7_g18 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g18_o5), .o6(u_p7_g18_o6));
`endif
  wire u_p7_g19_o5, u_p7_g19_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6245540810b80940)) u_p7_g19 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g19_o5), .O6(u_p7_g19_o6));
`else
  lut6_trit_cell #(.INIT(64'h6245540810b80940)) u_p7_g19 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g19_o5), .o6(u_p7_g19_o6));
`endif
  wire u_p7_g20_o5, u_p7_g20_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha86089cb16967010)) u_p7_g20 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g20_o5), .O6(u_p7_g20_o6));
`else
  lut6_trit_cell #(.INIT(64'ha86089cb16967010)) u_p7_g20 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g20_o5), .o6(u_p7_g20_o6));
`endif
  wire u_p7_g21_o5, u_p7_g21_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h73228218040d00e6)) u_p7_g21 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g21_o5), .O6(u_p7_g21_o6));
`else
  lut6_trit_cell #(.INIT(64'h73228218040d00e6)) u_p7_g21 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g21_o5), .o6(u_p7_g21_o6));
`endif
  wire u_p7_g22_o5, u_p7_g22_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h200594b24052030c)) u_p7_g22 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g22_o5), .O6(u_p7_g22_o6));
`else
  lut6_trit_cell #(.INIT(64'h200594b24052030c)) u_p7_g22 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g22_o5), .o6(u_p7_g22_o6));
`endif
  wire u_p7_g23_o5, u_p7_g23_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h120808046c57b090)) u_p7_g23 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g23_o5), .O6(u_p7_g23_o6));
`else
  lut6_trit_cell #(.INIT(64'h120808046c57b090)) u_p7_g23 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g23_o5), .o6(u_p7_g23_o6));
`endif
  wire u_p7_g24_o5, u_p7_g24_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h55b8204ca8421b23)) u_p7_g24 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g24_o5), .O6(u_p7_g24_o6));
`else
  lut6_trit_cell #(.INIT(64'h55b8204ca8421b23)) u_p7_g24 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g24_o5), .o6(u_p7_g24_o6));
`endif
  wire u_p7_g25_o5, u_p7_g25_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02c213156c0de442)) u_p7_g25 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g25_o5), .O6(u_p7_g25_o6));
`else
  lut6_trit_cell #(.INIT(64'h02c213156c0de442)) u_p7_g25 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g25_o5), .o6(u_p7_g25_o6));
`endif
  wire u_p7_g26_o5, u_p7_g26_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01920c00c240b1e5)) u_p7_g26 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g26_o5), .O6(u_p7_g26_o6));
`else
  lut6_trit_cell #(.INIT(64'h01920c00c240b1e5)) u_p7_g26 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g26_o5), .o6(u_p7_g26_o6));
`endif
  wire u_p7_g27_o5, u_p7_g27_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hfa601c6801930290)) u_p7_g27 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g27_o5), .O6(u_p7_g27_o6));
`else
  lut6_trit_cell #(.INIT(64'hfa601c6801930290)) u_p7_g27 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g27_o5), .o6(u_p7_g27_o6));
`endif
  wire u_p7_g28_o5, u_p7_g28_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hb4148020482b3283)) u_p7_g28 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g28_o5), .O6(u_p7_g28_o6));
`else
  lut6_trit_cell #(.INIT(64'hb4148020482b3283)) u_p7_g28 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g28_o5), .o6(u_p7_g28_o6));
`endif
  wire u_p7_g29_o5, u_p7_g29_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hf430c48802041850)) u_p7_g29 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g29_o5), .O6(u_p7_g29_o6));
`else
  lut6_trit_cell #(.INIT(64'hf430c48802041850)) u_p7_g29 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g29_o5), .o6(u_p7_g29_o6));
`endif
  wire u_p7_g30_o5, u_p7_g30_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h808c10f129102d08)) u_p7_g30 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g30_o5), .O6(u_p7_g30_o6));
`else
  lut6_trit_cell #(.INIT(64'h808c10f129102d08)) u_p7_g30 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g30_o5), .o6(u_p7_g30_o6));
`endif
  wire u_p7_g31_o5, u_p7_g31_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h2020c428d04d1942)) u_p7_g31 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g31_o5), .O6(u_p7_g31_o6));
`else
  lut6_trit_cell #(.INIT(64'h2020c428d04d1942)) u_p7_g31 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g31_o5), .o6(u_p7_g31_o6));
`endif
  wire u_p7_g32_o5, u_p7_g32_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h12b0a3ac8c030c11)) u_p7_g32 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g32_o5), .O6(u_p7_g32_o6));
`else
  lut6_trit_cell #(.INIT(64'h12b0a3ac8c030c11)) u_p7_g32 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g32_o5), .o6(u_p7_g32_o6));
`endif
  wire u_p7_g33_o5, u_p7_g33_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h02e21b05ec1dc08a)) u_p7_g33 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g33_o5), .O6(u_p7_g33_o6));
`else
  lut6_trit_cell #(.INIT(64'h02e21b05ec1dc08a)) u_p7_g33 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g33_o5), .o6(u_p7_g33_o6));
`endif
  wire u_p7_g34_o5, u_p7_g34_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h779e0c808820d353)) u_p7_g34 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g34_o5), .O6(u_p7_g34_o6));
`else
  lut6_trit_cell #(.INIT(64'h779e0c808820d353)) u_p7_g34 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g34_o5), .o6(u_p7_g34_o6));
`endif
  wire u_p7_g35_o5, u_p7_g35_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6a09a8a805225253)) u_p7_g35 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g35_o5), .O6(u_p7_g35_o6));
`else
  lut6_trit_cell #(.INIT(64'h6a09a8a805225253)) u_p7_g35 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g35_o5), .o6(u_p7_g35_o6));
`endif
  wire u_p7_g36_o5, u_p7_g36_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h84f08a685a063504)) u_p7_g36 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g36_o5), .O6(u_p7_g36_o6));
`else
  lut6_trit_cell #(.INIT(64'h84f08a685a063504)) u_p7_g36 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g36_o5), .o6(u_p7_g36_o6));
`endif
  wire u_p7_g37_o5, u_p7_g37_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0608140990b7ca74)) u_p7_g37 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g37_o5), .O6(u_p7_g37_o6));
`else
  lut6_trit_cell #(.INIT(64'h0608140990b7ca74)) u_p7_g37 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g37_o5), .o6(u_p7_g37_o6));
`endif
  wire u_p7_g38_o5, u_p7_g38_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hddda06b02004394b)) u_p7_g38 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g38_o5), .O6(u_p7_g38_o6));
`else
  lut6_trit_cell #(.INIT(64'hddda06b02004394b)) u_p7_g38 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g38_o5), .o6(u_p7_g38_o6));
`endif
  wire u_p7_g39_o5, u_p7_g39_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h20882996c0505209)) u_p7_g39 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g39_o5), .O6(u_p7_g39_o6));
`else
  lut6_trit_cell #(.INIT(64'h20882996c0505209)) u_p7_g39 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g39_o5), .o6(u_p7_g39_o6));
`endif
  wire u_p7_g40_o5, u_p7_g40_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h184b4901a280a078)) u_p7_g40 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g40_o5), .O6(u_p7_g40_o6));
`else
  lut6_trit_cell #(.INIT(64'h184b4901a280a078)) u_p7_g40 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g40_o5), .o6(u_p7_g40_o6));
`endif
  wire u_p7_g41_o5, u_p7_g41_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6101411810a20a45)) u_p7_g41 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g41_o5), .O6(u_p7_g41_o6));
`else
  lut6_trit_cell #(.INIT(64'h6101411810a20a45)) u_p7_g41 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g41_o5), .o6(u_p7_g41_o6));
`endif
  wire u_p7_g42_o5, u_p7_g42_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h80012461508c0a98)) u_p7_g42 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g42_o5), .O6(u_p7_g42_o6));
`else
  lut6_trit_cell #(.INIT(64'h80012461508c0a98)) u_p7_g42 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g42_o5), .o6(u_p7_g42_o6));
`endif
  wire u_p7_g43_o5, u_p7_g43_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h8734129250402c08)) u_p7_g43 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g43_o5), .O6(u_p7_g43_o6));
`else
  lut6_trit_cell #(.INIT(64'h8734129250402c08)) u_p7_g43 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g43_o5), .o6(u_p7_g43_o6));
`endif
  wire u_p7_g44_o5, u_p7_g44_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h4948c85184a1050a)) u_p7_g44 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g44_o5), .O6(u_p7_g44_o6));
`else
  lut6_trit_cell #(.INIT(64'h4948c85184a1050a)) u_p7_g44 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g44_o5), .o6(u_p7_g44_o6));
`endif
  wire u_p7_g45_o5, u_p7_g45_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h5324003124c3114c)) u_p7_g45 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g45_o5), .O6(u_p7_g45_o6));
`else
  lut6_trit_cell #(.INIT(64'h5324003124c3114c)) u_p7_g45 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g45_o5), .o6(u_p7_g45_o6));
`endif
  wire u_p7_g46_o5, u_p7_g46_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6615294c808806b2)) u_p7_g46 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g46_o5), .O6(u_p7_g46_o6));
`else
  lut6_trit_cell #(.INIT(64'h6615294c808806b2)) u_p7_g46 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g46_o5), .o6(u_p7_g46_o6));
`endif
  wire u_p7_g47_o5, u_p7_g47_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hc41420290ae11d04)) u_p7_g47 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g47_o5), .O6(u_p7_g47_o6));
`else
  lut6_trit_cell #(.INIT(64'hc41420290ae11d04)) u_p7_g47 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g47_o5), .o6(u_p7_g47_o6));
`endif
  wire u_p7_g48_o5, u_p7_g48_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h245113a0090eec03)) u_p7_g48 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g48_o5), .O6(u_p7_g48_o6));
`else
  lut6_trit_cell #(.INIT(64'h245113a0090eec03)) u_p7_g48 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g48_o5), .o6(u_p7_g48_o6));
`endif
  wire u_p7_g49_o5, u_p7_g49_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hbe74930700894070)) u_p7_g49 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g49_o5), .O6(u_p7_g49_o6));
`else
  lut6_trit_cell #(.INIT(64'hbe74930700894070)) u_p7_g49 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g49_o5), .o6(u_p7_g49_o6));
`endif
  wire u_p7_g50_o5, u_p7_g50_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h1cce04800101e144)) u_p7_g50 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g50_o5), .O6(u_p7_g50_o6));
`else
  lut6_trit_cell #(.INIT(64'h1cce04800101e144)) u_p7_g50 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g50_o5), .o6(u_p7_g50_o6));
`endif
  wire u_p7_g51_o5, u_p7_g51_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hbba0c4e8045b3307)) u_p7_g51 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g51_o5), .O6(u_p7_g51_o6));
`else
  lut6_trit_cell #(.INIT(64'hbba0c4e8045b3307)) u_p7_g51 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g51_o5), .o6(u_p7_g51_o6));
`endif
  wire u_p7_g52_o5, u_p7_g52_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h26a2110041098610)) u_p7_g52 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g52_o5), .O6(u_p7_g52_o6));
`else
  lut6_trit_cell #(.INIT(64'h26a2110041098610)) u_p7_g52 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g52_o5), .o6(u_p7_g52_o6));
`endif
  wire u_p7_g53_o5, u_p7_g53_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'ha839904602406690)) u_p7_g53 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g53_o5), .O6(u_p7_g53_o6));
`else
  lut6_trit_cell #(.INIT(64'ha839904602406690)) u_p7_g53 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g53_o5), .o6(u_p7_g53_o6));
`endif
  wire u_p7_g54_o5, u_p7_g54_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0cd822214020481c)) u_p7_g54 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g54_o5), .O6(u_p7_g54_o6));
`else
  lut6_trit_cell #(.INIT(64'h0cd822214020481c)) u_p7_g54 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g54_o5), .o6(u_p7_g54_o6));
`endif
  wire u_p7_g55_o5, u_p7_g55_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h009010023843a1c1)) u_p7_g55 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g55_o5), .O6(u_p7_g55_o6));
`else
  lut6_trit_cell #(.INIT(64'h009010023843a1c1)) u_p7_g55 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g55_o5), .o6(u_p7_g55_o6));
`endif
  wire u_p7_g56_o5, u_p7_g56_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'he9424e4004a93084)) u_p7_g56 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g56_o5), .O6(u_p7_g56_o6));
`else
  lut6_trit_cell #(.INIT(64'he9424e4004a93084)) u_p7_g56 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g56_o5), .o6(u_p7_g56_o6));
`endif
  wire u_p7_g57_o5, u_p7_g57_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h6009205016709106)) u_p7_g57 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g57_o5), .O6(u_p7_g57_o6));
`else
  lut6_trit_cell #(.INIT(64'h6009205016709106)) u_p7_g57 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g57_o5), .o6(u_p7_g57_o6));
`endif
  wire u_p7_g58_o5, u_p7_g58_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0281cde6055e2000)) u_p7_g58 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g58_o5), .O6(u_p7_g58_o6));
`else
  lut6_trit_cell #(.INIT(64'h0281cde6055e2000)) u_p7_g58 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g58_o5), .o6(u_p7_g58_o6));
`endif
  wire u_p7_g59_o5, u_p7_g59_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h005303057000c8c0)) u_p7_g59 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g59_o5), .O6(u_p7_g59_o6));
`else
  lut6_trit_cell #(.INIT(64'h005303057000c8c0)) u_p7_g59 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g59_o5), .o6(u_p7_g59_o6));
`endif
  wire u_p7_g60_o5, u_p7_g60_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'hd0170e042640c1ab)) u_p7_g60 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g60_o5), .O6(u_p7_g60_o6));
`else
  lut6_trit_cell #(.INIT(64'hd0170e042640c1ab)) u_p7_g60 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g60_o5), .o6(u_p7_g60_o6));
`endif
  wire u_p7_g61_o5, u_p7_g61_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0ae2e7e4351c1809)) u_p7_g61 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g61_o5), .O6(u_p7_g61_o6));
`else
  lut6_trit_cell #(.INIT(64'h0ae2e7e4351c1809)) u_p7_g61 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g61_o5), .o6(u_p7_g61_o6));
`endif
  wire u_p7_g62_o5, u_p7_g62_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h01600101de8aa8f4)) u_p7_g62 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g62_o5), .O6(u_p7_g62_o6));
`else
  lut6_trit_cell #(.INIT(64'h01600101de8aa8f4)) u_p7_g62 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g62_o5), .o6(u_p7_g62_o6));
`endif
  wire u_p7_g63_o5, u_p7_g63_o6;
`ifdef WEIGHT_STORAGE_YOSYS_PRIM
  (* keep *) LUT6_2 #(.INIT(64'h0841740610380bc0)) u_p7_g63 (
    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),
    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),
    .O5(u_p7_g63_o5), .O6(u_p7_g63_o6));
`else
  lut6_trit_cell #(.INIT(64'h0841740610380bc0)) u_p7_g63 (.col(word_addr[4:0]), .vcc(vcc), .o5(u_p7_g63_o5), .o6(u_p7_g63_o6));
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
