// P-wide aligned weight storage (S0 family A: Lr=1, packed words, no padding word).
// Codes: 2'b01=+1, 2'b10=-1, 2'b00=0.
`ifdef WEIGHT_STORAGE_SLICE
  `define WEIGHT_STORAGE_HEX "fpga/sim/weight_slice2048.hex"
`endif
`ifndef WEIGHT_STORAGE_HEX
  `define WEIGHT_STORAGE_HEX "fpga/gen/weights.hex"
`endif
`default_nettype none

module weight_storage_aligned_p #(
    parameter int P = 1,
`ifdef WEIGHT_STORAGE_SLICE
    parameter int DEPTH = 2048,
    parameter int ADDR_W = 11
`else
    parameter int DEPTH = 655360,
    parameter int ADDR_W = 20
`endif
`ifndef WEIGHT_STORAGE_YOSYS_OOC
    ,
    parameter string RAM_ATTR = "block"
`endif
) (
    input  wire              clk,
    input  wire              rst_n,
    input  wire              req_valid,
    output wire              req_ready,
    input  wire [ADDR_W-1:0] base_addr,
    output logic [2*P-1:0]   trit_pack,
    output logic             rsp_valid
);
    localparam int NWORDS = DEPTH / P;
    localparam int WWORD = 2 * P;
    localparam int WORD_AW = (NWORDS <= 1) ? 1 : $clog2(NWORDS);

    wire advance = rst_n && req_valid && req_ready;
    assign req_ready = rst_n;
    assign rsp_valid = advance;

    wire [ADDR_W-1:0] word_trit_base = base_addr;
    wire [WORD_AW-1:0] word_addr =
        WORD_AW'(word_trit_base / P[ADDR_W-1:0]);

`ifdef WEIGHT_STORAGE_YOSYS_OOC
    (* ram_style = "block", rom_style = "block" *)
`else
    (* ram_style = RAM_ATTR, rom_style = RAM_ATTR *)
`endif
    logic [WWORD-1:0] mem [0:NWORDS-1];
`ifdef WEIGHT_STORAGE_LUTRAM_COMB_READ
    logic [WWORD-1:0] mem_rd;
    always_comb mem_rd = mem[word_addr];
`endif

    initial begin
`ifdef WEIGHT_STORAGE_USE_WORD_HEX
        `include "word_hex.svh"
        $readmemh(`WEIGHT_STORAGE_WORD_HEX, mem);
`else
        logic [1:0] raw [0:DEPTH-1];
        integer i, k;
        $readmemh(`WEIGHT_STORAGE_HEX, raw);
        for (i = 0; i < NWORDS; i = i + 1)
            for (k = 0; k < P; k = k + 1)
                mem[i][2*k +: 2] = raw[i * P + k];
`endif
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            trit_pack <= '0;
        end else if (advance) begin
`ifdef WEIGHT_STORAGE_LUTRAM_COMB_READ
            trit_pack <= mem_rd;
`else
            trit_pack <= mem[word_addr];
`endif
        end
    end
endmodule

module weight_storage_legacy_p #(
    parameter int P = 1,
`ifdef WEIGHT_STORAGE_SLICE
    parameter int DEPTH = 2048,
    parameter int ADDR_W = 11
`else
    parameter int DEPTH = 655360,
    parameter int ADDR_W = 20
`endif
`ifndef WEIGHT_STORAGE_YOSYS_OOC
    ,
    parameter string ROM_STYLE = "distributed"
`endif
) (
    input  wire              clk,
    input  wire [ADDR_W-1:0] base_addr,
    output logic [2*P-1:0]   trit_pack
);
    localparam int LG = (P <= 1) ? 0 : $clog2(P);
    localparam int NWORDS = DEPTH / P;
    // padding word so an unaligned read at base in [0, DEPTH-P) never walks off the end
    localparam int NWORDS_PAD = NWORDS + 1;
    localparam int PACK_W = 2 * P;
`ifdef WEIGHT_STORAGE_YOSYS_OOC
    // Xilinx MEMORY_LIBMAP needs width >= 9 for block RAM (P=4 → 8-bit packed words).
    localparam int STORE_W = (PACK_W < 9) ? 9 : PACK_W;
`else
    localparam int STORE_W = PACK_W;
`endif

`ifdef WEIGHT_STORAGE_YOSYS_OOC
`ifdef WEIGHT_STORAGE_FORCE_BLOCK_RAM
    (* ram_style = "block", rom_style = "block" *)
`else
    (* ram_style = "distributed", rom_style = "distributed" *)
`endif
`else
    (* ram_style = ROM_STYLE, rom_style = ROM_STYLE *)
`endif
    logic [STORE_W-1:0] memw [0:NWORDS_PAD-1];

    // slang exhausts --unroll-limit=4000 on the packing loop even at DEPTH=2048
    // (nested part-select). Synth passes -DWEIGHT_STORAGE_WORD_HEX to a pre-packed
    // image from emit.py. Simulation without the define still packs from the trit hex.
`ifdef WEIGHT_STORAGE_USE_WORD_HEX
    `include "word_hex.svh"
    initial $readmemh(`WEIGHT_STORAGE_WORD_HEX, memw);
`else
    initial begin
        logic [1:0] raw [0:DEPTH-1];
        integer i, k;
        $readmemh(`WEIGHT_STORAGE_HEX, raw);
        for (i = 0; i < NWORDS; i = i + 1)
            for (k = 0; k < P; k = k + 1)
                memw[i][2*k +: 2] = raw[i * P + k];
        memw[NWORDS] = '0;
    end
`endif

    // Keep a write port so memory_libmap can bind LUTRAM (prune_rom on Xilinx LUTRAM).
    // The FF is sticky 0, so this never updates architectural state.
    (* keep *) logic dummy_we = 1'b0;
    logic [2*P-1:0] w0, w1;
    logic [2*P-1:0] pack_comb;
    logic [ADDR_W-1:0] word0, word1;
    integer sh;

    function automatic logic [2*P-1:0] trit_window(
        input logic [4*P-1:0] wide,
        input integer       shft
    );
        integer i;
        begin
            trit_window = '0;
            for (i = 0; i < 2 * P; i = i + 1)
                trit_window[i] = wide[shft + i];
        end
    endfunction

    // generate-if so P=1 never elaborates a [LG-1:0] slice with LG=0.
    generate
        if (P == 1) begin : g_aligned
            always_comb begin
                word0 = base_addr;
                word1 = '0;
                sh = 0;
            end
        end else begin : g_unaligned
            always_comb begin
                word0 = base_addr / P;
                word1 = word0 + 1'b1;
                sh = integer'(base_addr % P) * 2;
            end
        end
    endgenerate

    always_comb begin
        w0 = memw[word0];
        w1 = (P == 1) ? '0 : memw[word1];
        pack_comb = (P == 1) ? w0 : trit_window({w1, w0}, sh);
    end

    always_ff @(posedge clk) begin
        dummy_we <= dummy_we;
        if (dummy_we)
            memw[0] <= memw[0];
        trit_pack <= pack_comb;
    end
endmodule

// Compatibility wrapper kept for Brief C weight_unit_p and the legacy testbenches,
// which issue arbitrary legal trit bases (req_addr + P - 1 < DEPTH): same ports and
// one-cycle registered latency as main, backed by the legacy trit-linear reader
// (two-word read plus shift, padding word). Family A aligned reads use
// weight_storage_lutram_p / weight_storage_bram_aligned_p directly.
module weight_storage_mem_p #(
    parameter int P = 1,
    parameter int DEPTH = 2048,
    parameter int ADDR_W = 11
`ifndef WEIGHT_STORAGE_YOSYS_OOC
    ,
    parameter string ROM_STYLE = "distributed"
`endif
) (
    input  wire              clk,
    input  wire [ADDR_W-1:0] base_addr,
    output logic [2*P-1:0]   trit_pack
);
    weight_storage_legacy_p #(
        .P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)
`ifndef WEIGHT_STORAGE_YOSYS_OOC
        , .ROM_STYLE(ROM_STYLE)
`endif
    ) u (
        .clk(clk), .base_addr(base_addr), .trit_pack(trit_pack)
    );
endmodule

module weight_storage_lutram_p #(
    parameter int P = 1,
    parameter int DEPTH = 2048,
    parameter int ADDR_W = 11
) (
    input  wire              clk,
    input  wire              rst_n,
    input  wire              req_valid,
    output wire              req_ready,
    input  wire [ADDR_W-1:0] base_addr,
    output logic [2*P-1:0]   trit_pack,
    output logic             rsp_valid
);
    weight_storage_aligned_p #(
        .P(P),
        .DEPTH(DEPTH),
        .ADDR_W(ADDR_W),
        .RAM_ATTR("distributed")
    ) u (
        .clk(clk),
        .rst_n(rst_n),
        .req_valid(req_valid),
        .req_ready(req_ready),
        .base_addr(base_addr),
        .trit_pack(trit_pack),
        .rsp_valid(rsp_valid)
    );

    // Documented inference hook: enable WEIGHT_STORAGE_LUTRAM_COMB_READ for async
    // distributed read → registered output (see fpga/p_storage/memory.py).
endmodule

module weight_storage_bram_aligned_p #(
    parameter int P = 1,
    parameter int DEPTH = 2048,
    parameter int ADDR_W = 11
) (
    input  wire              clk,
    input  wire              rst_n,
    input  wire              req_valid,
    output wire              req_ready,
    input  wire [ADDR_W-1:0] base_addr,
    output logic [2*P-1:0]   trit_pack,
    output logic             rsp_valid
);
    weight_storage_aligned_p #(
        .P(P),
        .DEPTH(DEPTH),
        .ADDR_W(ADDR_W),
        .RAM_ATTR("block")
    ) u (
        .clk(clk),
        .rst_n(rst_n),
        .req_valid(req_valid),
        .req_ready(req_ready),
        .base_addr(base_addr),
        .trit_pack(trit_pack),
        .rsp_valid(rsp_valid)
    );
endmodule

module weight_storage_const_p #(
    parameter int P = 1,
    parameter int DEPTH = 655360,
    parameter int ADDR_W = 20
) (
    input  wire              clk,
    input  wire [ADDR_W-1:0] base_addr,
    output logic [2*P-1:0]   trit_pack
);
    logic [1:0] mem [0:DEPTH-1];
    initial $readmemh(`WEIGHT_STORAGE_HEX, mem);

    function automatic logic [1:0] trit_at(input logic [ADDR_W-1:0] a);
        trit_at = mem[a];
    endfunction

    integer k;
    logic [ADDR_W-1:0] a;
    always_ff @(posedge clk) begin
        for (k = 0; k < P; k = k + 1) begin
            a = base_addr + k[ADDR_W-1:0];
            trit_pack[2*k +: 2] <= trit_at(a);
        end
    end
endmodule

module weight_storage_dist_p #(
    parameter int P = 1,
    parameter int DEPTH = 655360,
    parameter int ADDR_W = 20
) (
    input  wire              clk,
    input  wire [ADDR_W-1:0] base_addr,
    output logic [2*P-1:0]   trit_pack
);
    // Legacy trit-linear reader (main-branch behaviour) so Brief C weight_unit_p
    // keeps correct results on arbitrary legal bases; family A aligned storage is
    // weight_storage_lutram_p.
    weight_storage_legacy_p #(
        .P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)
`ifndef WEIGHT_STORAGE_YOSYS_OOC
        , .ROM_STYLE("distributed")
`endif
    ) u (
        .clk(clk), .base_addr(base_addr), .trit_pack(trit_pack)
    );
endmodule

module weight_storage_bram_p #(
    parameter int P = 1,
    parameter int DEPTH = 655360,
    parameter int ADDR_W = 20
) (
    input  wire              clk,
    input  wire [ADDR_W-1:0] base_addr,
    output logic [2*P-1:0]   trit_pack
);
    // Legacy trit-linear reader (main-branch behaviour) so Brief C weight_unit_p
    // keeps correct results on arbitrary legal bases; family A aligned storage is
    // weight_storage_bram_aligned_p.
    weight_storage_legacy_p #(
        .P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)
`ifndef WEIGHT_STORAGE_YOSYS_OOC
        , .ROM_STYLE("block")
`endif
    ) u (
        .clk(clk), .base_addr(base_addr), .trit_pack(trit_pack)
    );
endmodule

// LUT-INIT style for simulation (matches hex image). OOC synth uses weight_lut_read_P*.sv (INIT-P).
module weight_storage_lut_p #(
    parameter int P = 1,
    parameter int DEPTH = 655360,
    parameter int ADDR_W = 20
) (
    input  wire              clk,
    input  wire [ADDR_W-1:0] base_addr,
    output logic [2*P-1:0]   trit_pack
);
`ifdef WEIGHT_STORAGE_USE_GEN_LUT
    weight_lut_read_p #(.P(P)) u_gen (
        .clk(clk),
        .base_addr(base_addr[10:0]),
        .trit_pack(trit_pack)
    );
`else
    logic [1:0] mem [0:DEPTH-1];
    initial $readmemh(`WEIGHT_STORAGE_HEX, mem);

    integer k;
    logic [ADDR_W-1:0] a;
    always_ff @(posedge clk) begin
        for (k = 0; k < P; k = k + 1) begin
            a = base_addr + k[ADDR_W-1:0];
            trit_pack[2*k +: 2] <= mem[a];
        end
    end
`endif
endmodule

`default_nettype wire
