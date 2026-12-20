// Exhaustive P=8 matched-family MAC equivalence vs PILOT7 trit-linear oracle (simulated).
`default_nettype none

module weight_unit_matched_families_tb #(
    parameter int P = 8,
    parameter int DEPTH = 2048,
    parameter int ADDR_W = 11,
    parameter int ACT_W = 8,
    parameter int STYLE = 2,
    parameter int RSP_LAT = 8
) (
    input logic clk
);
    localparam int LAST_ADDR = DEPTH - P;
    localparam string WEIGHT_HEX = "fpga/gen/p_storage/pilot7_trits.hex";

    logic rst_n;
    logic req_valid, req_ready;
    logic [ADDR_W-1:0] req_addr;
    logic [7:0] req_tag;
    logic signed [ACT_W-1:0] req_act_op;
    logic signed [ACT_W*P-1:0] req_act_ip;
    logic req_first, req_last;
    logic rsp_valid, rsp_ready;
    logic signed [31:0] rsp_partial_ip;
    logic signed [32*P-1:0] rsp_partial_op;
    logic [2*P-1:0] rsp_trits;
    logic rsp_error;

    weight_unit_p #(
        .P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W), .ACT_W(ACT_W), .STYLE(STYLE),
        .SCHEDULE_IP(0)
    ) u (
        .clk(clk), .rst_n(rst_n),
        .req_valid(req_valid), .req_ready(req_ready),
        .req_addr(req_addr), .req_tag(req_tag),
        .req_act_op(req_act_op), .req_act_ip(req_act_ip),
        .req_first(req_first), .req_last(req_last),
        .rsp_valid(rsp_valid), .rsp_ready(rsp_ready),
        .rsp_partial_ip(rsp_partial_ip), .rsp_partial_op(rsp_partial_op),
        .rsp_trits(rsp_trits), .rsp_tag(), .rsp_first(), .rsp_last(),
        .rsp_error(rsp_error), .rsp_error_code(),
        .diagnostic_error(), .fatal_error()
    );

    logic [1:0] mem [0:DEPTH-1];
    initial $readmemh(WEIGHT_HEX, mem);

    function automatic int signed trit_val(input logic [1:0] t);
        case (t)
            2'b01: trit_val = 1;
            2'b10: trit_val = -1;
            default: trit_val = 0;
        endcase
    endfunction

    function automatic logic [2*P-1:0] ref_trits(input int base);
        integer k;
        begin
            ref_trits = '0;
            for (k = 0; k < P; k = k + 1)
                ref_trits[2*k +: 2] = mem[base + k];
        end
    endfunction

    function automatic logic signed [32*P-1:0] ref_op(input int base, input logic signed [ACT_W-1:0] act);
        integer k;
        logic signed [31:0] lane;
        begin
            ref_op = '0;
            for (k = 0; k < P; k = k + 1) begin
                lane = trit_val(mem[base + k]) * $signed(act);
                ref_op[32*k +: 32] = lane;
            end
        end
    endfunction

    task automatic send_txn(input logic [ADDR_W-1:0] addr, input logic signed [ACT_W-1:0] act);
        begin
            req_addr = addr;
            req_act_op = act;
            req_act_ip = '0;
            req_tag = 8'hA5;
            req_first = (addr == 0);
            req_last = 1'b1;
            req_valid = 1'b1;
            while (!req_ready) @(posedge clk);
            @(posedge clk);
            req_valid = 1'b0;
        end
    endtask

    task automatic await_rsp(
        input logic signed [32*P-1:0] exp_op,
        input logic [2*P-1:0] exp_trits,
        inout integer bad
    );
        integer guard;
        begin
            guard = 0;
            rsp_ready = 1'b1;
            while (guard < RSP_LAT + 16) begin
                @(posedge clk);
                if (rsp_valid && rsp_ready) begin
                    if (rsp_error)
                        bad = bad + 1;
                    if (rsp_partial_op !== exp_op)
                        bad = bad + 1;
                    if (rsp_trits !== exp_trits)
                        bad = bad + 1;
                    return;
                end
                guard = guard + 1;
            end
            bad = bad + 1;
        end
    endtask

    integer base;
    integer bad;
    logic signed [ACT_W-1:0] fixed_act;

    initial begin
        bad = 0;
        fixed_act = 8'sd7;
        rst_n = 0;
        req_valid = 0;
        rsp_ready = 1;
        repeat (6) @(posedge clk);
        rst_n = 1;
        repeat (2) @(posedge clk);

        for (base = 0; base <= LAST_ADDR; base = base + 1) begin
            logic signed [32*P-1:0] exp_op;
            logic [2*P-1:0] exp_t;
            exp_op = ref_op(base, fixed_act);
            exp_t = ref_trits(base);
            send_txn(base[ADDR_W-1:0], fixed_act);
            await_rsp(exp_op, exp_t, bad);
        end

        if (bad != 0) begin
            $display("FAIL matched families STYLE=%0d P=%0d errors=%0d", STYLE, P, bad);
            $fatal(1);
        end
        $display("PASS matched families STYLE=%0d P=%0d bases=%0d", STYLE, P, LAST_ADDR + 1);
        $finish(0);
    end
endmodule

`default_nettype wire