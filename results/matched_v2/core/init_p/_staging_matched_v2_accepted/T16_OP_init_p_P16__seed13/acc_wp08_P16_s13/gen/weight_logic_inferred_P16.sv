`default_nettype none
// LOGIC (logic_inferred): readmemh ROM, P=16, Dw=1024 (image N=16384).
module weight_logic_inferred_p #(
  parameter int P = 1,
  parameter int N_TRITS = 16384,
  parameter int ADDR_W = 10
) (
  input  wire             clk,
  input  wire [ADDR_W-1:0] word_addr,
  output logic [2*P-1:0] trit_pack
);
  (* rom_style = "logic" *) logic [31:0] rom [0:1023];
  initial begin
    $readmemh("/agent/repos/taalas-sim/results/matched_v2/core/init_p/_staging_matched_v2_accepted/T16_OP_init_p_P16__seed13/acc_wp08_P16_s13/gen/weight_words_P16.hex", rom);
  end
  always_ff @(posedge clk)
    trit_pack <= rom[word_addr];
endmodule
`default_nettype wire
