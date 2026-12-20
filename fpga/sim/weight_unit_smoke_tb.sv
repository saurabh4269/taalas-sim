// Streaming MAC smoke + randomized transaction checks (simulated).
`default_nettype none

module weight_unit_smoke_tb #(
    parameter int P = 1,
    parameter int DEPTH = 2048,
    parameter int ADDR_W = 11,
    parameter int ACT_W = 8,
    parameter bit SCHEDULE_IP = 0,
    parameter int N_RANDOM = 256,
    parameter int SEED = 101,
    parameter int RSP_LAT = 4
) (
    input logic clk
);
    localparam int LAST_ADDR = DEPTH - P;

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
    logic [7:0] rsp_tag;
    logic rsp_error;

    weight_unit_p #(
        .P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W), .ACT_W(ACT_W), .STYLE(0),
        .SCHEDULE_IP(SCHEDULE_IP)
    ) u (
        .clk(clk), .rst_n(rst_n),
        .req_valid(req_valid), .req_ready(req_ready),
        .req_addr(req_addr), .req_tag(req_tag),
        .req_act_op(req_act_op), .req_act_ip(req_act_ip),
        .req_first(req_first), .req_last(req_last),
        .rsp_valid(rsp_valid), .rsp_ready(rsp_ready),
        .rsp_partial_ip(rsp_partial_ip), .rsp_partial_op(rsp_partial_op),
        .rsp_trits(), .rsp_tag(rsp_tag), .rsp_first(), .rsp_last(),
        .rsp_error(rsp_error), .rsp_error_code(),
        .diagnostic_error(), .fatal_error()
    );

    logic [1:0] mem [0:DEPTH-1];
    initial $readmemh("fpga/sim/weight_slice2048.hex", mem);

    function automatic int signed trit_val(input logic [1:0] t);
        case (t)
            2'b01: trit_val = 1;
            2'b10: trit_val = -1;
            default: trit_val = 0;
        endcase
    endfunction

    function automatic logic signed [ACT_W-1:0] act_ext(input int val);
        act_ext = val[ACT_W-1:0];
    endfunction

    function automatic logic signed [ACT_W*P-1:0] pack_acts(input int seed);
        integer k;
        begin
            pack_acts = '0;
            for (k = 0; k < P; k = k + 1)
                pack_acts[ACT_W*k +: ACT_W] = act_ext(seed ^ (k * 13));
        end
    endfunction

    function automatic logic signed [31:0] ref_ip(input int base, input logic signed [ACT_W*P-1:0] acts);
        integer k;
        int acc;
        begin
            acc = 0;
            for (k = 0; k < P; k = k + 1)
                acc = acc + trit_val(mem[base + k]) * $signed(acts[ACT_W*k +: ACT_W]);
            ref_ip = acc;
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

    function automatic logic [31:0] lcg(input logic [31:0] s);
        lcg = s * 32'h41C64E6D + 32'h00003039;
    endfunction

    task automatic send_txn(
        input logic [ADDR_W-1:0] addr,
        input logic [7:0] tag,
        input logic signed [ACT_W-1:0] act_op,
        input logic signed [ACT_W*P-1:0] act_ip,
        output logic signed [31:0] exp_ip,
        output logic signed [32*P-1:0] exp_op
    );
        begin
            if (SCHEDULE_IP)
                exp_ip = ref_ip(addr, act_ip);
            else
                exp_op = ref_op(addr, act_op);
            req_addr = addr;
            req_tag = tag;
            req_act_op = act_op;
            req_act_ip = act_ip;
            req_valid = 1'b1;
            while (!req_ready) @(posedge clk);
            @(posedge clk);
            req_valid = 1'b0;
        end
    endtask

    task automatic await_rsp(
        input logic signed [31:0] exp_ip,
        input logic signed [32*P-1:0] exp_op,
        input logic [7:0] exp_tag,
        inout integer bad
    );
        integer guard;
        begin
            guard = 0;
            rsp_ready = 1'b1;
            rsp_ready = 1'b1;
            while (guard < RSP_LAT + 12) begin
                @(posedge clk);
                if (rsp_valid && rsp_ready) begin
                    if (rsp_tag !== exp_tag) bad = bad + 1;
                    if (rsp_error) bad = bad + 1;
                    else if (SCHEDULE_IP) begin
                        if (rsp_partial_ip !== exp_ip) bad = bad + 1;
                    end else if (rsp_partial_op !== exp_op)
                        bad = bad + 1;
                    return;
                end
                guard = guard + 1;
            end
            bad = bad + 1;
        end
    endtask

    logic signed [31:0] exp_ip;
    logic signed [32*P-1:0] exp_op;
    logic [31:0] rng;
    integer i, bad;

    initial begin
        bad = 0;
        rst_n = 0;
        req_valid = 0;
        rsp_ready = 1;
        repeat (4) @(posedge clk);
        rst_n = 1;
        repeat (2) @(posedge clk);

        send_txn(42, 8'h5A, act_ext(9), pack_acts(1), exp_ip, exp_op);
        await_rsp(exp_ip, exp_op, 8'h5A, bad);

        rng = SEED;
        for (i = 0; i < N_RANDOM; i = i + 1) begin
            int base;
            logic [7:0] tag;
            logic signed [ACT_W-1:0] aop;
            logic signed [ACT_W*P-1:0] aip;
            rng = lcg(rng);
            base = rng % (LAST_ADDR + 1);
            tag = rng[15:8];
            aop = act_ext($signed(rng[ACT_W-1:0]));
            aip = pack_acts(rng);
            send_txn(base, tag, aop, aip, exp_ip, exp_op);
            await_rsp(exp_ip, exp_op, tag, bad);
        end

        if (bad != 0) begin
            $display("FAIL smoke P=%0d A=%0d sched_ip=%0d seed=%0d errors=%0d",
                     P, ACT_W, SCHEDULE_IP, SEED, bad);
            $fatal(1);
        end
        $display("PASS smoke P=%0d A=%0d sched_ip=%0d seed=%0d rand=%0d",
                 P, ACT_W, SCHEDULE_IP, SEED, N_RANDOM);
        $finish(0);
    end
endmodule

`default_nettype wire