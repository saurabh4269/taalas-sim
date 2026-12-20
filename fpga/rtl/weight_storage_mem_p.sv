// P-wide ternary weight read ports (ADR-041). Codes: 2'b01=+1, 2'b10=-1, 2'b00=0.
// Packed into P-trit words with at most two read ports (word and word+1) plus a
// shift, so Yosys memory_libmap does not explode on a P-port $mem (P=32 BRAM
// synth reached ~12.5 GiB RSS + 6 GiB swap). Dummy write keeps the array a RAM
// so distributed mapping can use LUTRAM (those rules prune ROMs).
`ifdef WEIGHT_STORAGE_SLICE
  `define WEIGHT_STORAGE_HEX "fpga/sim/weight_slice2048.hex"
`endif
`ifndef WEIGHT_STORAGE_HEX
  `define WEIGHT_STORAGE_HEX "fpga/gen/weights.hex"
`endif
`default_nettype none

module weight_storage_mem_p #(
    parameter int P = 1,
`ifdef WEIGHT_STORAGE_SLICE
    parameter int DEPTH = 2048,
    parameter int ADDR_W = 11,
`else
    parameter int DEPTH = 655360,
    parameter int ADDR_W = 20,
`endif
    parameter string ROM_STYLE = "distributed"
) (
    input  wire              clk,
    input  wire [ADDR_W-1:0] base_addr,
    output logic [2*P-1:0]   trit_pack
);
    localparam int LG = (P <= 1) ? 0 : $clog2(P);
    localparam int NWORDS = DEPTH / P;
    // padding word so an unaligned read at base in [0, DEPTH-P) never walks off the end
    localparam int NWORDS_PAD = NWORDS + 1;

    (* ram_style = ROM_STYLE, rom_style = ROM_STYLE *) logic [2*P-1:0] memw [0:NWORDS_PAD-1];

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
    logic [2*P-1:0] pack;
    logic [ADDR_W-1:0] word0, word1;
    integer sh;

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

    always_ff @(posedge clk) begin
        dummy_we <= dummy_we;
        if (dummy_we)
            memw[0] <= memw[0];
        w0 = memw[word0];
        w1 = (P == 1) ? '0 : memw[word1];
        pack = {w1, w0} >> sh;
        trit_pack <= pack[2*P-1:0];
    end
endmodule

// Synthesis may treat this as constant folding; simulation uses explicit trit_at().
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
    weight_storage_mem_p #(
        .P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W), .ROM_STYLE("distributed")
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
    weight_storage_mem_p #(
        .P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W), .ROM_STYLE("block")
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
