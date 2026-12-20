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
    parameter int ADDR_W = 11,
`else
    parameter int DEPTH = 655360,
    parameter int ADDR_W = 20,
`endif
    parameter string RAM_ATTR = "block"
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

    (* ram_style = RAM_ATTR, rom_style = RAM_ATTR *)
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

module weight_storage_mem_p #(
    parameter int P = 1,
    parameter int DEPTH = 2048,
    parameter int ADDR_W = 11,
    parameter string ROM_STYLE = "distributed"
) (
    input  wire              clk,
    input  wire [ADDR_W-1:0] base_addr,
    output logic [2*P-1:0]   trit_pack
);
    // Backward-compatible adapter: aligned storage only; base must satisfy base % P == 0.
    wire req_valid = 1'b1;
    wire req_ready;
    wire rsp_valid;
    wire rst_n = 1'b1;
    generate
        if (ROM_STYLE == "distributed") begin : g_lutram
            weight_storage_lutram_p #(
                .P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)
            ) u (
                .clk(clk), .rst_n(rst_n), .req_valid(req_valid), .req_ready(req_ready),
                .base_addr(base_addr), .trit_pack(trit_pack), .rsp_valid(rsp_valid)
            );
        end else begin : g_bram
            weight_storage_bram_aligned_p #(
                .P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)
            ) u (
                .clk(clk), .rst_n(rst_n), .req_valid(req_valid), .req_ready(req_ready),
                .base_addr(base_addr), .trit_pack(trit_pack), .rsp_valid(rsp_valid)
            );
        end
    endgenerate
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
    weight_storage_lutram_p #(
        .P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)
    ) u (
        .clk(clk),
        .rst_n(1'b1),
        .req_valid(1'b1),
        .req_ready(),
        .base_addr(base_addr),
        .trit_pack(trit_pack),
        .rsp_valid()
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
    weight_storage_bram_aligned_p #(
        .P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)
    ) u (
        .clk(clk),
        .rst_n(1'b1),
        .req_valid(1'b1),
        .req_ready(),
        .base_addr(base_addr),
        .trit_pack(trit_pack),
        .rsp_valid()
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
