`timescale 1ns/1ps
module smoke_ready_tb;
    localparam int P = 8;
    logic clk, rst_n;
    logic req_valid, req_ready;
    logic [9:0] req_addr;
    logic [15:0] req_tag;
    logic signed [7:0] req_act_op;
    logic signed [8*P-1:0] req_act_ip;
    logic req_first, req_last;
    logic rsp_valid, rsp_ready;
    logic signed [31:0] rsp_partial_ip;
    logic signed [32*P-1:0] rsp_partial_op;
    logic [2*P-1:0] rsp_trits;
    logic [15:0] rsp_tag;
    logic rsp_first, rsp_last, rsp_error;
    logic [3:0] rsp_error_code;
    logic diagnostic_error, fatal_error;

    initial clk = 0;
    always #5 clk = ~clk;

    matched_weight_unit_p #(
        .P(8), .N_TRITS(8000), .DEPTH_WORDS(1000), .ADDR_W(10), .FAMILY(0)
    ) dut (
        .clk(clk), .rst_n(rst_n),
        .req_valid(req_valid), .req_ready(req_ready), .req_addr(req_addr), .req_tag(req_tag),
        .req_act_op(req_act_op), .req_act_ip(req_act_ip), .req_first(req_first), .req_last(req_last),
        .rsp_valid(rsp_valid), .rsp_ready(rsp_ready),
        .rsp_partial_ip(rsp_partial_ip), .rsp_partial_op(rsp_partial_op), .rsp_trits(rsp_trits),
        .rsp_tag(rsp_tag), .rsp_first(rsp_first), .rsp_last(rsp_last),
        .rsp_error(rsp_error), .rsp_error_code(rsp_error_code),
        .diagnostic_error(diagnostic_error), .fatal_error(fatal_error)
    );

    initial begin
        rst_n = 0;
        req_valid = 0;
        rsp_ready = 1;
        #20 rst_n = 1;
        req_addr = 10'd999;
        req_tag = 16'd1;
        req_act_op = 8'sd1;
        req_valid = 1;
        repeat (32) begin
            @(posedge clk);
            $display("t=%0t ready=%b rsp_v=%b err=%b fatal=%b", $time, req_ready, rsp_valid, rsp_error, fatal_error);
        end
        $finish;
    end
endmodule