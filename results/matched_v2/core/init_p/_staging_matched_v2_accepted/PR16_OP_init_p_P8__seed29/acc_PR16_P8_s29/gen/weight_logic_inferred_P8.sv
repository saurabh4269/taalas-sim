`default_nettype none
// LOGIC (logic_inferred): banked readmemh ROM, P=8, Dw=2048, 2×1024 (image N=16384).
module weight_logic_inferred_p #(
  parameter int P = 1,
  parameter int N_TRITS = 16384,
  parameter int ADDR_W = 11
) (
  input  wire             clk,
  input  wire [ADDR_W-1:0] word_addr,
  output logic [2*P-1:0] trit_pack
);
  localparam int BANK_DEPTH = 1024;
  localparam int BANKS = 2;
  localparam int BANK_AW = 10;
  (* rom_style = "logic" *) logic [15:0] rom_bank0 [0:BANK_DEPTH-1];
  (* rom_style = "logic" *) logic [15:0] rom_bank1 [0:BANK_DEPTH-1];
  initial begin
    $readmemh("/agent/repos/taalas-sim/results/matched_v2/core/init_p/_staging_matched_v2_accepted/PR16_OP_init_p_P8__seed29/acc_PR16_P8_s29/gen/weight_words_P8_logic_bank0.hex", rom_bank0, 0, 1023);
    $readmemh("/agent/repos/taalas-sim/results/matched_v2/core/init_p/_staging_matched_v2_accepted/PR16_OP_init_p_P8__seed29/acc_PR16_P8_s29/gen/weight_words_P8_logic_bank1.hex", rom_bank1, 0, 1023);
  end
  wire [BANK_AW-1:0] local_addr = word_addr[BANK_AW-1:0];
  wire [0:0] bank_sel = word_addr[BANK_AW+:1];
  logic [15:0] word;
  always_comb begin
    unique case (bank_sel)
      1'd0: word = rom_bank0[local_addr];
      1'd1: word = rom_bank1[local_addr];
      default: word = 16'b0;
    endcase
  end
  always_ff @(posedge clk)
    trit_pack <= word;
endmodule
`default_nettype wire
