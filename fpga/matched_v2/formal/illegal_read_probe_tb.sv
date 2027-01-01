// Audit §3: illegal address must not X the interface; ADDR_ILLEGAL response.
`timescale 1ns/1ps
module illegal_read_probe_tb;
    localparam int P = 8;
    localparam int DEPTH = 1000;
    localparam int ADDR_W = 10;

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
        .P(P), .N_TRITS(8000), .DEPTH_WORDS(DEPTH), .ADDR_W(ADDR_W), .FAMILY(0)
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

    function automatic void check_no_x;
        if ($isunknown(rsp_trits) || $isunknown(rsp_partial_op)) begin
            $display("FAIL X on response payload tag=%h", rsp_tag);
            $fatal(1);
        end
    endfunction

    task pulse_req(input [ADDR_W-1:0] addr, input [15:0] tag);
        begin
            req_addr = addr;
            req_tag = tag;
            repeat (3) begin
                req_valid = 1;
                @(posedge clk);
            end
            req_valid = 0;
        end
    endtask

    initial begin
        int cyc;
        int saw_oob;
        int saw_legal;
        rst_n = 0;
        req_valid = 0;
        rsp_ready = 1;
        req_act_op = 8'sd1;
        req_act_ip = '0;
        req_first = 0;
        req_last = 0;
        saw_oob = 0;
        saw_legal = 0;
        #20 rst_n = 1;
        #10;
        pulse_req(10'd1000, 16'd2);
        pulse_req(10'd0, 16'd4);
        for (cyc = 0; cyc < 120; cyc = cyc + 1) begin
            @(posedge clk);
            if (rsp_valid && rsp_ready) begin
                check_no_x();
                if (rsp_tag == 16'd2) begin
                    if (!rsp_error || rsp_error_code !== 4'h1) begin
                        $display("FAIL OOB tag2 err=%b code=%h", rsp_error, rsp_error_code);
                        $fatal(1);
                    end
                    saw_oob = 1;
                end else if (rsp_tag == 16'd4) begin
                    if (rsp_error) begin
                        $display("FAIL legal tag4 unexpected err code=%h", rsp_error_code);
                        $fatal(1);
                    end
                    saw_legal = 1;
                end
            end
        end
        if (!saw_oob || !saw_legal) begin
            $display("FAIL missing responses oob=%0d legal=%0d", saw_oob, saw_legal);
            $fatal(1);
        end
        if (fatal_error) begin
            $display("FAIL unexpected fatal");
            $fatal(1);
        end
        $display("PASS illegal_read_probe: OOB error code 1, legal beat clean, no payload X");
        $finish;
    end
endmodule