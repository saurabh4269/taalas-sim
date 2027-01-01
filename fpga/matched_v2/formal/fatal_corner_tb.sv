// Audit §1 reproduction: corrupt stored word → tagged fatal error (P8 LUTRAM).
`timescale 1ns/1ps
module fatal_corner_tb;
    localparam int P = 8;
    localparam int DEPTH = 2048;
    localparam int ADDR_W = 11;
    localparam logic [15:0] TAG_BEEF = 16'hBEEF;

    logic clk, rst_n;
    logic req_valid, req_ready;
    logic [ADDR_W-1:0] req_addr;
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
        .P(P), .N_TRITS(16384), .DEPTH_WORDS(DEPTH), .ADDR_W(ADDR_W), .FAMILY(0),
        .ERR_STORED_FATAL(4'h2)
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
        int cycles;
        rst_n = 0;
        req_valid = 0;
        rsp_ready = 1;
        req_addr = 2047;
        req_tag = TAG_BEEF;
        req_act_op = 8'sd1;
        req_act_ip = '0;
        req_first = 1;
        req_last = 1;
        #20 rst_n = 1;
        #10;
        repeat (3) begin
            req_valid = 1;
            @(posedge clk);
        end
        req_valid = 0;
        cycles = 0;
        while (cycles < 40) begin
            @(posedge clk);
            cycles++;
            if (rsp_valid && rsp_ready) begin
                if (rsp_tag !== TAG_BEEF) begin
                    $display("FAIL tag %h expected %h", rsp_tag, TAG_BEEF);
                    $fatal(1);
                end
                if (!rsp_error || rsp_error_code !== 4'h2) begin
                    $display("FAIL err=%b code=%h", rsp_error, rsp_error_code);
                    $fatal(1);
                end
                $display("PASS fatal_corner: BEEF fatal error code 2");
                $finish;
            end
        end
        $display("FAIL no fatal response within deadline");
        $fatal(1);
    end
endmodule