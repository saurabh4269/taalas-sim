// P-wide ternary weight read port for latency-matched ROM comparison (ADR-041).
// Index is a linear address into one compiled weight image (macro_i, addr) flat.
// P trits are read in one registered cycle from base_addr .. base_addr+P-1.
// Simulation loads fpga/gen/weights.hex from repo root (Verilator cwd).
`ifdef WEIGHT_STORAGE_SLICE
  `define WEIGHT_STORAGE_HEX "fpga/sim/weight_slice2048.hex"
`endif
`ifndef WEIGHT_STORAGE_HEX
  `define WEIGHT_STORAGE_HEX "fpga/gen/weights.hex"
`endif
`default_nettype none

module weight_storage_mem_p #(
    parameter int P = 1,
    parameter int DEPTH = 655360,
    parameter int ADDR_W = 20,
    parameter string ROM_STYLE = "distributed"
) (
    input  wire             clk,
    input  wire [ADDR_W-1:0]  base_addr,
    output logic [2*P-1:0]  trit_pack
);
    (* rom_style = ROM_STYLE *) logic [1:0] mem [0:DEPTH-1];
    initial $readmemh(`WEIGHT_STORAGE_HEX, mem);

    integer k;
    always_ff @(posedge clk) begin
        for (k = 0; k < P; k = k + 1)
            trit_pack[2*k +: 2] <= mem[base_addr + k[ADDR_W-1:0]];
    end
endmodule

// Const-folded baseline: same RTL; synthesis may absorb tables differently.
module weight_storage_const_p #(
    parameter int P = 1,
    parameter int DEPTH = 655360,
    parameter int ADDR_W = 20
) (
    input  wire             clk,
    input  wire [ADDR_W-1:0]  base_addr,
    output logic [2*P-1:0]  trit_pack
);
    weight_storage_mem_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W), .ROM_STYLE("distributed")) u (
        .clk(clk), .base_addr(base_addr), .trit_pack(trit_pack)
    );
endmodule

module weight_storage_dist_p #(
    parameter int P = 1,
    parameter int DEPTH = 655360,
    parameter int ADDR_W = 20
) (
    input  wire             clk,
    input  wire [ADDR_W-1:0]  base_addr,
    output logic [2*P-1:0]  trit_pack
);
    weight_storage_mem_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W), .ROM_STYLE("distributed")) u (
        .clk(clk), .base_addr(base_addr), .trit_pack(trit_pack)
    );
endmodule

module weight_storage_bram_p #(
    parameter int P = 1,
    parameter int DEPTH = 655360,
    parameter int ADDR_W = 20
) (
    input  wire             clk,
    input  wire [ADDR_W-1:0]  base_addr,
    output logic [2*P-1:0]  trit_pack
);
    weight_storage_mem_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W), .ROM_STYLE("block")) u (
        .clk(clk), .base_addr(base_addr), .trit_pack(trit_pack)
    );
endmodule

// LUT-INIT style: 32 trits per row (LUT6_2 O5/O6 packing). Wide read gathers rows.
module weight_storage_lut_p #(
    parameter int P = 1,
    parameter int DEPTH = 655360,
    parameter int ADDR_W = 20,
    parameter int LUT_WIDTH = 32
) (
    input  wire             clk,
    input  wire [ADDR_W-1:0]  base_addr,
    output logic [2*P-1:0]  trit_pack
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
            // Same bits as LUT row/col mapping: addr is {row[5:0], col[4:0]} per macro;
            // linear index preserves row-major order used in gen_model.py.
            trit_pack[2*k +: 2] <= trit_at(a);
        end
    end
endmodule

`default_nettype wire