// Independent scoreboard: streaming OP/IP transactions vs canonical weight image.
// Evidence label: simulated (Verilator).
`default_nettype none

module weight_unit_tb #(
    parameter int P = 1,
    parameter int DEPTH = 2048,
    parameter int ADDR_W = 11,
    parameter int ACT_W = 8,
    parameter bit SCHEDULE_IP = 0,
    parameter int N_CONSEC = 4096,
    parameter int N_RANDOM = 10000,
    parameter int SEED = 101,
    parameter int RSP_LAT = 4
) (
    input logic clk
);
    localparam int TAG_W = 8;
    localparam int QCAP = 8192;
    localparam int LAST_ADDR = DEPTH - P;

    logic rst_n;
    logic req_valid, req_ready;
    logic [ADDR_W-1:0] req_addr;
    logic [TAG_W-1:0] req_tag;
    logic signed [ACT_W-1:0] req_act_op;
    logic signed [ACT_W*P-1:0] req_act_ip;
    logic req_first, req_last;

    logic rsp_valid, rsp_ready;
    logic signed [31:0] rsp_partial_ip;
    logic signed [32*P-1:0] rsp_partial_op;
    logic [2*P-1:0] rsp_trits;
    logic [TAG_W-1:0] rsp_tag;
    logic rsp_first, rsp_last;
    logic rsp_error;
    logic [3:0] rsp_error_code;
    logic diagnostic_error, fatal_error;

    weight_unit_p #(
        .P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W), .ACT_W(ACT_W), .STYLE(0),
        .SCHEDULE_IP(SCHEDULE_IP)
    ) u_lut (
        .clk(clk), .rst_n(rst_n),
        .req_valid(req_valid), .req_ready(req_ready),
        .req_addr(req_addr), .req_tag(req_tag),
        .req_act_op(req_act_op), .req_act_ip(req_act_ip),
        .req_first(req_first), .req_last(req_last),
        .rsp_valid(rsp_valid), .rsp_ready(rsp_ready),
        .rsp_partial_ip(rsp_partial_ip), .rsp_partial_op(rsp_partial_op),
        .rsp_trits(rsp_trits), .rsp_tag(rsp_tag),
        .rsp_first(rsp_first), .rsp_last(rsp_last),
        .rsp_error(rsp_error), .rsp_error_code(rsp_error_code),
        .diagnostic_error(diagnostic_error), .fatal_error(fatal_error)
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

    function automatic logic signed [31:0] ref_ip(
        input logic [ADDR_W-1:0] base,
        input logic signed [ACT_W*P-1:0] acts
    );
        integer k;
        logic [ADDR_W-1:0] a;
        int signed acc;
        begin
            acc = 0;
            for (k = 0; k < P; k = k + 1) begin
                a = base + k[ADDR_W-1:0];
                acc = acc + trit_val(mem[a]) * $signed(acts[ACT_W*k +: ACT_W]);
            end
            ref_ip = acc;
        end
    endfunction

    function automatic logic signed [32*P-1:0] ref_op(
        input logic [ADDR_W-1:0] base,
        input logic signed [ACT_W-1:0] act
    );
        integer k;
        logic [ADDR_W-1:0] a;
        logic signed [31:0] lane;
        begin
            ref_op = '0;
            for (k = 0; k < P; k = k + 1) begin
                a = base + k[ADDR_W-1:0];
                lane = trit_val(mem[a]) * $signed(act);
                ref_op[32*k +: 32] = lane;
            end
        end
    endfunction

    function automatic logic signed [ACT_W-1:0] act_ext(input int val);
        logic signed [ACT_W-1:0] v;
        begin
            v = val[ACT_W-1:0];
            act_ext = v;
        end
    endfunction

    function automatic logic signed [ACT_W*P-1:0] pack_acts(input int seed);
        integer k;
        logic signed [ACT_W-1:0] a;
        begin
            pack_acts = '0;
            for (k = 0; k < P; k = k + 1) begin
                a = act_ext(seed ^ (k * 17));
                pack_acts[ACT_W*k +: ACT_W] = a;
            end
        end
    endfunction

    typedef struct packed {
        logic               pending;
        logic               expect_err;
        logic [TAG_W-1:0]   tag;
        logic signed [31:0] exp_ip;
        logic signed [32*P-1:0] exp_op;
    } qentry_t;

    qentry_t queue [0:QCAP-1];
    int q_head, q_tail, q_count;
    integer bad;

    function automatic logic [31:0] lcg(input logic [31:0] s);
        lcg = s * 32'h41C64E6D + 32'h00003039;
    endfunction

    task automatic reset_dut;
        begin
            rst_n = 1'b0;
            req_valid = 1'b0;
            rsp_ready = 1'b1;
            q_head = 0;
            q_tail = 0;
            q_count = 0;
            repeat (4) @(posedge clk);
            rst_n = 1'b1;
            repeat (2) @(posedge clk);
        end
    endtask

    task automatic queue_push(
        input logic expect_err,
        input logic [TAG_W-1:0] tag,
        input logic signed [31:0] exp_ip,
        input logic signed [32*P-1:0] exp_op
    );
        begin
            if (q_count >= QCAP) begin
                $display("FAIL queue overflow");
                $fatal(1);
            end
            queue[q_tail].pending = 1'b1;
            queue[q_tail].expect_err = expect_err;
            queue[q_tail].tag = tag;
            queue[q_tail].exp_ip = exp_ip;
            queue[q_tail].exp_op = exp_op;
            q_tail = (q_tail + 1) % QCAP;
            q_count = q_count + 1;
        end
    endtask

    task automatic try_accept(
        input logic valid,
        input logic [ADDR_W-1:0] addr,
        input logic [TAG_W-1:0] tag,
        input logic signed [ACT_W-1:0] act_op,
        input logic signed [ACT_W*P-1:0] act_ip,
        input logic first,
        input logic last
    );
        logic addr_ok;
        begin
            addr_ok = (addr <= LAST_ADDR);
            req_valid = valid;
            req_addr = addr;
            req_tag = tag;
            req_act_op = act_op;
            req_act_ip = act_ip;
            req_first = first;
            req_last = last;
            if (!valid) begin
                req_valid = 1'b0;
                return;
            end
            while (!(req_valid && req_ready))
                @(posedge clk);
            if (!addr_ok)
                queue_push(1'b1, tag, '0, '0);
            else if (SCHEDULE_IP)
                queue_push(1'b0, tag, ref_ip(addr, act_ip), '0);
            else
                queue_push(1'b0, tag, '0, ref_op(addr, act_op));
            @(posedge clk);
            req_valid = 1'b0;
        end
    endtask

    task automatic drain_one;
        qentry_t e;
        begin
            @(posedge clk);
            if (rsp_valid && rsp_ready) begin
                if (q_count == 0) begin
                    $display("FAIL unexpected response");
                    bad = bad + 1;
                end else begin
                    e = queue[q_head];
                    q_head = (q_head + 1) % QCAP;
                    q_count = q_count - 1;
                    if (e.expect_err) begin
                        if (!rsp_error) bad = bad + 1;
                    end else if (rsp_error) begin
                        bad = bad + 1;
                    end else if (SCHEDULE_IP) begin
                        if (rsp_partial_ip !== e.exp_ip) bad = bad + 1;
                    end else begin
                        if (rsp_partial_op !== e.exp_op) bad = bad + 1;
                    end
                    if (rsp_tag !== e.tag) bad = bad + 1;
                end
            end
        end
    endtask

    task automatic drain_all;
        integer guard;
        begin
            guard = 0;
            rsp_ready = 1'b1;
            while ((q_count > 0 || rsp_valid) && guard < (N_CONSEC + N_RANDOM) * 8) begin
                drain_one;
                guard = guard + 1;
            end
            if (q_count != 0) begin
                $display("FAIL queue not empty after drain count=%0d", q_count);
                bad = bad + 1;
            end
        end
    endtask

    logic [31:0] rng;
    integer i;

    initial begin
        bad = 0;
        reset_dut();

        // Consecutive A/B/C (different addresses and activations) without holding two cycles.
        try_accept(1'b1, 10, 8'hA1, act_ext(3), pack_acts(1), 1'b1, 1'b0);
        try_accept(1'b1, 20, 8'hA2, act_ext(-5), pack_acts(2), 1'b0, 1'b0);
        try_accept(1'b1, 30, 8'hA3, act_ext(7), pack_acts(3), 1'b0, 1'b1);
        repeat (RSP_LAT * 2) drain_one;
        drain_all;

        // Long consecutive stream.
        for (i = 0; i < N_CONSEC; i = i + 1) begin
            try_accept(
                1'b1,
                (i * 3) % (LAST_ADDR + 1),
                i[7:0],
                act_ext($signed(i)),
                pack_acts(i),
                (i == 0),
                (i == N_CONSEC - 1)
            );
            repeat (RSP_LAT + 2) drain_one;
        end
        drain_all;

        // Randomized traffic with bubbles, stalls and tag checks.
        rng = SEED;
        for (i = 0; i < N_RANDOM; i = i + 1) begin
            rng = lcg(rng);
            rsp_ready = rng[0];
            if (rng[1])
                try_accept(1'b0, '0, '0, '0, '0, 1'b0, 1'b0);
            else
                try_accept(
                    1'b1,
                    rng[ADDR_W+1:2] % (LAST_ADDR + 1),
                    rng[15:8],
                    act_ext($signed(rng[23:16])),
                    pack_acts(rng),
                    rng[24],
                    rng[25]
                );
            repeat (2) drain_one;
        end
        rsp_ready = 1'b1;
        drain_all;

        // Invalid address then recovery.
        try_accept(1'b1, LAST_ADDR + 1, 8'hEE, act_ext(1), pack_acts(9), 1'b0, 1'b0);
        try_accept(1'b1, 0, 8'hEF, act_ext(2), pack_acts(10), 1'b0, 1'b0);
        repeat (8) drain_one;
        drain_all;

        // Reset during in-flight traffic.
        try_accept(1'b1, 40, 8'hB1, act_ext(11), pack_acts(4), 1'b0, 1'b0);
        try_accept(1'b1, 50, 8'hB2, act_ext(-11), pack_acts(5), 1'b0, 1'b0);
        rst_n = 1'b0;
        @(posedge clk);
        rst_n = 1'b1;
        q_head = 0;
        q_tail = 0;
        q_count = 0;
        repeat (4) @(posedge clk);
        if (rsp_valid) bad = bad + 1;
        try_accept(1'b1, 60, 8'hB3, act_ext(4), pack_acts(6), 1'b0, 1'b0);
        repeat (6) drain_one;
        drain_all;

        if (bad != 0) begin
            $display(
                "FAIL unit P=%0d A=%0d sched_ip=%0d seed=%0d errors=%0d",
                P, ACT_W, SCHEDULE_IP, SEED, bad
            );
            $fatal(1);
        end
        $display(
            "PASS unit P=%0d A=%0d sched_ip=%0d seed=%0d consec=%0d rand=%0d",
            P, ACT_W, SCHEDULE_IP, SEED, N_CONSEC, N_RANDOM
        );
        $finish(0);
    end
endmodule

`default_nettype wire