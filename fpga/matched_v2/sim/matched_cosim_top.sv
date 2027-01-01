// Top for C++ cosim: full ADDR_W on req_addr (12b) for alias tests.
`default_nettype none

module matched_cosim_top #(
    parameter int P = 8,
    parameter int N_TRITS = 16384,
    parameter int DEPTH_WORDS = 2048,
    parameter int ADDR_W = 11,
    parameter int FAMILY = 0
) (
    input  logic clk,
    input  logic rst_n,
    input  logic req_valid,
    output logic req_ready,
    input  logic [ADDR_W-1:0] req_addr,
    input  logic [15:0] req_tag,
    input  logic signed [7:0] req_act_op,
    input  logic req_first,
    input  logic req_last,
    input  logic rsp_ready,
    output logic rsp_valid,
    output logic signed [32*P-1:0] rsp_partial_op,
    output logic [2*P-1:0] rsp_trits,
    output logic [15:0] rsp_tag,
    output logic rsp_first,
    output logic rsp_last,
    output logic rsp_error,
    output logic fatal_error
);
    matched_weight_unit_p #(
        .P(P), .N_TRITS(N_TRITS), .DEPTH_WORDS(DEPTH_WORDS), .ADDR_W(ADDR_W),
        .ACT_W(8), .FAMILY(FAMILY)
    ) u (
        .clk(clk), .rst_n(rst_n),
        .req_valid(req_valid), .req_ready(req_ready),
        .req_addr(req_addr), .req_tag(req_tag),
        .req_act_op(req_act_op), .req_act_ip('0),
        .req_first(req_first), .req_last(req_last),
        .rsp_valid(rsp_valid), .rsp_ready(rsp_ready),
        .rsp_partial_ip(), .rsp_partial_op(rsp_partial_op),
        .rsp_trits(rsp_trits), .rsp_tag(rsp_tag),
        .rsp_first(rsp_first), .rsp_last(rsp_last),
        .rsp_error(rsp_error), .rsp_error_code(),
        .diagnostic_error(), .fatal_error(fatal_error)
    );
endmodule

`default_nettype wire