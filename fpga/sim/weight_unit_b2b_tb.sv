// Back-to-back II=1 accepts (10k+), random rsp stalls, and reset mid-stream.
`default_nettype none

module weight_unit_b2b_tb #(
    parameter int P = 8,
    parameter int DEPTH = 2048,
    parameter int ADDR_W = 11,
    parameter int ACT_W = 8,
    parameter int N_TXN = 10000,
    parameter int SEED = 71,
    parameter int RSP_LAT = 4
) (
    input logic clk
);
    localparam int LAST_ADDR = DEPTH - P;
    localparam int TAG_W = 8;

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
    logic [TAG_W-1:0] rsp_tag;
    logic rsp_error;

    weight_unit_p #(
        .P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W), .ACT_W(ACT_W), .STYLE(0),
        .SCHEDULE_IP(0)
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

    function automatic logic signed [32*P-1:0] ref_op(
        input logic [ADDR_W-1:0] base,
        input logic signed [ACT_W-1:0] act
    );
        integer k;
        logic signed [31:0] lane;
        begin
            ref_op = '0;
            for (k = 0; k < P; k = k + 1) begin
                lane = trit_val(mem[base + k[ADDR_W-1:0]]) * $signed(act);
                ref_op[32*k +: 32] = lane;
            end
        end
    endfunction

    function automatic logic [31:0] lcg(input logic [31:0] s);
        lcg = s * 32'h41C64E6D + 32'h00003039;
    endfunction

    typedef struct packed {
        logic [TAG_W-1:0]     tag;
        logic signed [32*P-1:0] exp_op;
    } qentry_t;

    localparam int QCAP = 16384;
    qentry_t queue [0:QCAP-1];
    int q_head, q_tail, q_count;
    int bad;
    int issued;
    logic [31:0] rng;

    task automatic reset_all;
        begin
            rst_n = 0;
            req_valid = 0;
            rsp_ready = 1;
            q_head = 0;
            q_tail = 0;
            q_count = 0;
            bad = 0;
            issued = 0;
            rng = SEED;
            repeat (4) @(posedge clk);
            rst_n = 1;
            repeat (2) @(posedge clk);
        end
    endtask

    task automatic rsp_drain;
        qentry_t e;
        begin
            if (rsp_valid && rsp_ready) begin
                if (q_count == 0) begin
                    bad = bad + 1;
                    return;
                end
                e = queue[q_head];
                q_head = (q_head + 1) % QCAP;
                q_count = q_count - 1;
                if (rsp_tag !== e.tag)
                    bad = bad + 1;
                if (rsp_error)
                    bad = bad + 1;
                else if (rsp_partial_op !== e.exp_op)
                    bad = bad + 1;
            end
        end
    endtask

    task automatic run_full_ready_stream;
        int i;
        int guard;
        begin
            rsp_ready = 1'b1;
            req_valid = 1'b1;
            for (i = 0; i < N_TXN; i = i + 1) begin
                rng = lcg(rng);
                req_addr = (16 * i + 3) % (LAST_ADDR + 1);
                req_tag = 8'(i) ^ 8'hC3;
                req_act_op = $signed(rng[ACT_W-1:0]);
                req_act_ip = '0;
                req_first = (i == 0);
                req_last = (i == N_TXN - 1);
                @(posedge clk);
                if (req_ready) begin
                    if (q_count >= QCAP) begin
                        bad = bad + 1;
                        $fatal(1);
                    end
                    queue[q_tail].tag = req_tag;
                    queue[q_tail].exp_op = ref_op(req_addr, req_act_op);
                    q_tail = (q_tail + 1) % QCAP;
                    q_count = q_count + 1;
                    issued = issued + 1;
                end else begin
                    bad = bad + 1;
                end
                rsp_drain;
            end
            req_valid = 1'b0;
            guard = 0;
            while ((q_count > 0 || rsp_valid) && guard < N_TXN * 2) begin
                @(posedge clk);
                rsp_drain;
                guard = guard + 1;
            end
            if (issued != N_TXN || q_count != 0)
                bad = bad + 1;
        end
    endtask

    task automatic run_stall_stream;
        int i;
        int guard;
        begin
            guard = 0;
            req_valid = 1'b0;
            for (i = 0; i < N_TXN; i = i + 1) begin
                rng = lcg(rng);
                rsp_ready = rng[0] | rng[2];
                req_valid = 1'b1;
                req_addr = rng[ADDR_W+1:2] % (LAST_ADDR + 1);
                req_tag = rng[15:8];
                req_act_op = $signed(rng[23:16]);
                req_act_ip = '0;
                req_first = rng[24];
                req_last = rng[25];
                @(posedge clk);
                if (req_ready) begin
                    queue[q_tail].tag = req_tag;
                    queue[q_tail].exp_op = ref_op(req_addr, req_act_op);
                    q_tail = (q_tail + 1) % QCAP;
                    q_count = q_count + 1;
                    issued = issued + 1;
                end
                rsp_drain;
            end
            req_valid = 1'b0;
            rsp_ready = 1'b1;
            guard = 0;
            while ((q_count > 0 || rsp_valid) && guard < N_TXN * 2) begin
                @(posedge clk);
                rsp_drain;
                guard = guard + 1;
            end
        end
    endtask

    task automatic run_reset_recovery;
        int i;
        begin
            rsp_ready = 1'b1;
            req_valid = 1'b1;
            for (i = 0; i < 16; i = i + 1) begin
                req_addr = i;
                req_tag = 8'(i);
                req_act_op = 8'(i);
                @(posedge clk);
            end
            rst_n = 1'b0;
            req_valid = 1'b0;
            @(posedge clk);
            rst_n = 1'b1;
            q_head = 0;
            q_tail = 0;
            q_count = 0;
            issued = 0;
            repeat (4) @(posedge clk);
            if (rsp_valid)
                bad = bad + 1;
            req_valid = 1'b1;
            req_addr = 77;
            req_tag = 8'h77;
            req_act_op = -3;
            @(posedge clk);
            while (!req_ready)
                @(posedge clk);
            queue[q_tail].tag = req_tag;
            queue[q_tail].exp_op = ref_op(req_addr, req_act_op);
            q_tail = (q_tail + 1) % QCAP;
            q_count = q_count + 1;
            req_valid = 1'b0;
            repeat (RSP_LAT + 4) begin
                @(posedge clk);
                rsp_drain;
            end
        end
    endtask

    initial begin
        reset_all();
        run_full_ready_stream();
        reset_all();
        rng = SEED ^ 32'hA55A5AA5;
        run_stall_stream();
        reset_all();
        run_reset_recovery();

        if (bad != 0) begin
            $display("FAIL b2b P=%0d bad=%0d issued=%0d", P, bad, issued);
            $fatal(1);
        end
        $display("PASS b2b P=%0d n_txn=%0d seed=%0d II1", P, N_TXN, SEED);
        $finish(0);
    end
endmodule

`default_nettype wire