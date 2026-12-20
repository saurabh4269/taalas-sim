// FREE (STYLE=6) must produce varying, legal, non-collapsed MAC outputs at P=8 (simulated).
`default_nettype none

module weight_unit_free_nonzero_tb #(
    parameter int P = 8,
    parameter int DEPTH = 2048,
    parameter int ADDR_W = 11,
    parameter int RSP_LAT = 8
) (
    input logic clk
);
    localparam int LAST_ADDR = DEPTH - P;

    logic rst_n;
    logic req_valid, req_ready;
    logic [ADDR_W-1:0] req_addr;
    logic signed [7:0] req_act_op;
    logic signed [8*P-1:0] req_act_ip;
    logic rsp_valid, rsp_ready;
    logic signed [32*P-1:0] rsp_partial_op;
    logic [2*P-1:0] rsp_trits;
    logic rsp_error;

    weight_unit_p #(
        .P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W), .STYLE(6), .SCHEDULE_IP(0)
    ) u (
        .clk(clk), .rst_n(rst_n),
        .req_valid(req_valid), .req_ready(req_ready),
        .req_addr(req_addr), .req_tag(), .req_act_op(req_act_op), .req_act_ip(req_act_ip),
        .req_first(), .req_last(),
        .rsp_valid(rsp_valid), .rsp_ready(rsp_ready),
        .rsp_partial_ip(), .rsp_partial_op(rsp_partial_op), .rsp_trits(rsp_trits),
        .rsp_tag(), .rsp_first(), .rsp_last(),
        .rsp_error(rsp_error), .rsp_error_code(),
        .diagnostic_error(), .fatal_error()
    );

    task automatic one_req(
        input logic [ADDR_W-1:0] addr,
        output logic signed [32*P-1:0] pop,
        output logic [2*P-1:0] trits
    );
        integer guard;
        begin
            req_addr = addr;
            req_act_op = 8'sd3;
            req_act_ip = '0;
            req_valid = 1'b1;
            while (!req_ready) @(posedge clk);
            @(posedge clk);
            req_valid = 1'b0;
            guard = 0;
            rsp_ready = 1'b1;
            pop = '0;
            trits = '0;
            while (guard < RSP_LAT + 16) begin
                @(posedge clk);
                if (rsp_valid && rsp_ready) begin
                    pop = rsp_partial_op;
                    trits = rsp_trits;
                    return;
                end
                guard = guard + 1;
            end
            $fatal(1, "FREE response timeout");
        end
    endtask

    logic signed [32*P-1:0] p0, p1;
    logic [2*P-1:0] t0, t1;
    integer k;
    integer illegal;

    initial begin
        illegal = 0;
        rst_n = 0;
        req_valid = 0;
        rsp_ready = 1;
        repeat (6) @(posedge clk);
        rst_n = 1;
        repeat (2) @(posedge clk);

        one_req('0, p0, t0);
        one_req(11'd1, p1, t1);

        if (p0 === p1)
            $fatal(1, "FREE outputs identical at base 0 and 1");

        for (k = 0; k < P; k = k + 1) begin
            if (t0[2*k +: 2] == 2'b11)
                illegal = illegal + 1;
            if (t1[2*k +: 2] == 2'b11)
                illegal = illegal + 1;
        end

        if (illegal != 0)
            $fatal(1, "FREE emitted illegal trit codes");

        $display("PASS FREE nonzero P=%0d", P);
        $finish(0);
    end
endmodule

`default_nettype wire