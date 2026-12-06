// Weights-to-partial-sums unit: P-wide storage style + ternary_mac_p (2-cycle).
`default_nettype none

module weight_unit_p #(
    parameter int P = 1,
    parameter int DEPTH = 2048,
    parameter int ADDR_W = 11,
    parameter int ACT_W = 8,
    parameter int STYLE = 0 // 0=lut 1=dist 2=bram 3=const (sim uses mem/const stubs)
) (
    input  wire                         clk,
    input  wire [ADDR_W-1:0]            base_addr,
    input  wire signed [ACT_W*P-1:0]    act_pack,
    output wire signed [31:0]           partial_sum,
    output wire                         valid
);
    logic [2*P-1:0] trit_pack;

    generate
        if (STYLE == 0) begin : g_lut
            weight_storage_lut_p #(
                .P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)
            ) u_rom (.clk(clk), .base_addr(base_addr), .trit_pack(trit_pack));
        end else if (STYLE == 1) begin : g_dist
            weight_storage_dist_p #(
                .P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)
            ) u_rom (.clk(clk), .base_addr(base_addr), .trit_pack(trit_pack));
        end else if (STYLE == 2) begin : g_bram
            weight_storage_bram_p #(
                .P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)
            ) u_rom (.clk(clk), .base_addr(base_addr), .trit_pack(trit_pack));
        end else begin : g_const
            weight_storage_const_p #(
                .P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)
            ) u_rom (.clk(clk), .base_addr(base_addr), .trit_pack(trit_pack));
        end
    endgenerate

    ternary_mac_p #(.P(P), .ACT_W(ACT_W)) u_mac (
        .clk(clk),
        .trit_pack(trit_pack),
        .act_pack(act_pack),
        .partial_sum(partial_sum),
        .valid(valid)
    );
endmodule

`default_nettype wire