// P-wide ternary weight read ports (ADR-041). Codes: 2'b01=+1, 2'b10=-1, 2'b00=0.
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
    input  wire              clk,
    input  wire [ADDR_W-1:0] base_addr,
    output logic [2*P-1:0]   trit_pack
);
    (* rom_style = ROM_STYLE *) logic [1:0] mem [0:DEPTH-1];
    initial $readmemh(`WEIGHT_STORAGE_HEX, mem);

    integer k;
    always_ff @(posedge clk) begin
        for (k = 0; k < P; k = k + 1)
            trit_pack[2*k +: 2] <= mem[base_addr + k[ADDR_W-1:0]];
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

// LUT-INIT style for simulation (matches hex image). OOC synth uses weight_lut_macro0.sv.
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