// Aligned packed-word storage backends (matched_v2). Word index in [0, DEPTH_WORDS).
// No trit-linear two-word wrapper; full ADDR_W on every family.
`default_nettype none

`ifdef MATCHED_V2_WEIGHT_OPAQUE
(* keep_hierarchy = "yes" *)
`endif
module matched_storage_bram_p #(
    parameter int P = 8,
    parameter int N_TRITS = 16384,
    parameter int DEPTH_WORDS = 2048,
    parameter int ADDR_W = 11
) (
    input  wire              clk,
    input  wire              rst_n,
    input  wire              advance,
    input  wire [ADDR_W-1:0]   word_addr,
    output logic [2*P-1:0]     trit_pack
);
    localparam int WWORD = 2 * P;
    localparam int STORE_W = (WWORD < 9) ? 9 : WWORD;

    (* ram_style = "block", rom_style = "block" *)
    logic [STORE_W-1:0] mem [0:DEPTH_WORDS-1];

`ifdef MATCHED_V2_WEIGHT_OPAQUE
    initial begin
        for (int i = 0; i < DEPTH_WORDS; i++)
            mem[i] = '0;
    end
`elsif MATCHED_V2_USE_WORD_HEX
`include "word_hex.svh"
    initial $readmemh(`MATCHED_V2_WORD_HEX, mem);
`endif

    always_ff @(posedge clk) begin
        if (!rst_n)
            trit_pack <= '0;
        else if (advance)
            trit_pack <= mem[word_addr][WWORD-1:0];
    end
endmodule

`ifdef MATCHED_V2_WEIGHT_OPAQUE
(* keep_hierarchy = "yes" *)
`endif
module matched_storage_lutram_p #(
    parameter int P = 8,
    parameter int N_TRITS = 16384,
    parameter int DEPTH_WORDS = 2048,
    parameter int ADDR_W = 11
) (
    input  wire              clk,
    input  wire              rst_n,
    input  wire              advance,
    input  wire [ADDR_W-1:0]   word_addr,
    output logic [2*P-1:0]     trit_pack
);
    localparam int WWORD = 2 * P;
    // 32-bit word packing matches p_storage dist mapping (Yosys RAM32x1d); payload is WWORD.
    localparam int STORE_W = (WWORD < 32) ? 32 : WWORD;

    (* ram_style = "distributed", rom_style = "distributed" *)
    logic [STORE_W-1:0] mem [0:DEPTH_WORDS-1];

`ifdef MATCHED_V2_WEIGHT_OPAQUE
    initial begin
        for (int i = 0; i < DEPTH_WORDS; i++)
            mem[i] = '0;
    end
`elsif MATCHED_V2_USE_WORD_HEX
`include "word_hex.svh"
    initial $readmemh(`MATCHED_V2_WORD_HEX, mem);
`endif

    // Sticky-false write so Xilinx MEMORY mapping accepts distributed RAM (p_storage dist).
    (* keep *) logic dummy_we = 1'b0;
    always_ff @(posedge clk) begin
        if (!rst_n)
            trit_pack <= '0;
        else begin
            dummy_we <= dummy_we;
            if (dummy_we)
                mem[word_addr] <= mem[word_addr];
            if (advance)
                trit_pack <= mem[word_addr][WWORD-1:0];
        end
    end
endmodule

// Explicit INIT-P / INIT-S / LOGIC aligned readers (generated per cell).
`ifdef MATCHED_V2_WEIGHT_OPAQUE
(* keep_hierarchy = "yes" *)
`endif
module matched_storage_init_p_p #(
    parameter int P = 8,
    parameter int N_TRITS = 16384,
    parameter int DEPTH_WORDS = 2048,
    parameter int ADDR_W = 11
) (
    input  wire              clk,
    input  wire              rst_n,
    input  wire              advance,
    input  wire [ADDR_W-1:0]   word_addr,
    output logic [2*P-1:0]     trit_pack
);
    weight_init_p_read_p #(.P(P), .N_TRITS(N_TRITS), .ADDR_W(ADDR_W)) u (
        .clk(clk), .advance(advance), .word_addr(word_addr), .trit_pack(trit_pack)
    );
endmodule

module matched_storage_init_s_p #(
    parameter int P = 8,
    parameter int N_TRITS = 16384,
    parameter int DEPTH_WORDS = 2048,
    parameter int ADDR_W = 11
) (
    input  wire              clk,
    input  wire              rst_n,
    input  wire              advance,
    input  wire [ADDR_W-1:0]   word_addr,
    output logic [2*P-1:0]     trit_pack
);
    weight_init_s_read_p #(.P(P), .N_TRITS(N_TRITS), .ADDR_W(ADDR_W)) u (
        .clk(clk), .advance(advance), .word_addr(word_addr), .trit_pack(trit_pack)
    );
endmodule

module matched_storage_logic_p #(
    parameter int P = 8,
    parameter int N_TRITS = 16384,
    parameter int DEPTH_WORDS = 2048,
    parameter int ADDR_W = 11
) (
    input  wire              clk,
    input  wire              rst_n,
    input  wire              advance,
    input  wire [ADDR_W-1:0]   word_addr,
    output logic [2*P-1:0]     trit_pack
);
    weight_logic_inferred_p #(.P(P), .N_TRITS(N_TRITS), .ADDR_W(ADDR_W)) u (
        .clk(clk), .word_addr(word_addr), .trit_pack(trit_pack)
    );
endmodule

`default_nettype wire