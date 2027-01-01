`default_nettype none
// LOGIC (logic_inferred): readmemh ROM, P=64, Dw=256 (image N=16384).
module weight_logic_inferred_p #(
  parameter int P = 1,
  parameter int N_TRITS = 16384,
  parameter int ADDR_W = 8
) (
  input  wire             clk,
  input  wire [ADDR_W-1:0] word_addr,
  output logic [2*P-1:0] trit_pack
);
  (* rom_style = "logic" *) logic [127:0] rom [0:255];
  initial begin
    $readmemh("/agent/repos/taalas-sim/results/matched_v2/core/init_p/_staging_matched_v2_accepted/PR16_OP_init_p_P64__seed29/acc_PR16_P64_s29/gen/weight_words_P64.hex", rom);
  end
  always_ff @(posedge clk)
    trit_pack <= rom[word_addr];
endmodule
`default_nettype wire
