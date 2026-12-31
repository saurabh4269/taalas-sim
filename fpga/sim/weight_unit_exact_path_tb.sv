// Exact-path functional regression: OOC/synth-matched generated storage + weight_unit_p (simulated).
`default_nettype none

module weight_unit_exact_path_tb #(
    parameter int P = 8,
    parameter int DEPTH = 16384,
    parameter int ADDR_W = 14,
    parameter int ACT_W = 8,
    parameter int STYLE = 0,
    parameter int SCHEDULE_IP = 0,
    parameter int N_B2B = 4096,
    parameter int SEED = 7,
    parameter int RUN_EXHAUSTIVE = 1,
    parameter int RUN_B2B = 1,
    parameter int RUN_STALL = 1,
    parameter int N_STALL = 2048,
    parameter int RUN_LATENCY = 1,
    parameter string WEIGHT_HEX = "fpga/gen/p_storage/t16_trits.hex"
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
    logic [2*P-1:0] rsp_trits;
    logic rsp_error;

    weight_unit_p #(
        .P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W), .ACT_W(ACT_W), .STYLE(STYLE),
        .SCHEDULE_IP(SCHEDULE_IP != 0)
    ) u (
        .clk(clk), .rst_n(rst_n),
        .req_valid(req_valid), .req_ready(req_ready),
        .req_addr(req_addr), .req_tag(req_tag),
        .req_act_op(req_act_op), .req_act_ip(req_act_ip),
        .req_first(req_first), .req_last(req_last),
        .rsp_valid(rsp_valid), .rsp_ready(rsp_ready),
        .rsp_partial_ip(rsp_partial_ip), .rsp_partial_op(rsp_partial_op),
        .rsp_trits(rsp_trits), .rsp_tag(rsp_tag), .rsp_first(), .rsp_last(),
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

    function automatic logic signed [32*P-1:0] ref_op(
        input int base,
        input logic signed [ACT_W-1:0] act
    );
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

    integer bad_exh;
    integer bad_b2b;
    integer bad_lat;
    integer bad_stall;
    integer lat_cycles;
    integer first_fail_base;
    bit first_fail_reported;
    integer lat_samples;
    integer lat_sum;
    integer exh_count;

    task automatic pulse_reset;
        begin
            rst_n = 0;
            req_valid = 0;
            rsp_ready = 1;
            repeat (4) @(posedge clk);
            rst_n = 1;
            repeat (2) @(posedge clk);
        end
    endtask

    task automatic run_exhaustive;
        integer base;
        integer guard;
        logic signed [ACT_W-1:0] act;
        logic signed [32*P-1:0] exp_op;
        logic [2*P-1:0] exp_t;
        begin
            bad_exh = 0;
            exh_count = 0;
            act = 8'sd7;
            pulse_reset;
            for (base = 0; base <= LAST_ADDR; base = base + 1) begin
                exp_op = ref_op(base, act);
                exp_t = ref_trits(base);
                req_addr = base[ADDR_W-1:0];
                req_act_op = act;
                req_act_ip = '0;
                req_tag = 8'(base[7:0]);
                req_first = (base == 0);
                req_last = (base == LAST_ADDR);
                req_valid = 1'b1;
                @(posedge clk);
                while (!req_ready) @(posedge clk);
                req_valid = 1'b0;
                guard = 0;
                rsp_ready = 1'b1;
                while (guard < 64) begin
                    @(posedge clk);
                    if (rsp_valid && rsp_ready) begin
                        if (rsp_error || rsp_partial_op !== exp_op || rsp_trits !== exp_t) begin
                            if (!first_fail_reported) begin
                                first_fail_reported = 1'b1;
                                first_fail_base = base;
                                $display(
                                    "EXACT_PATH first_fail base=%0d exp_op=%0h got_op=%0h exp_trits=%0h got_trits=%0h style=%0d",
                                    base, exp_op, rsp_partial_op, exp_t, rsp_trits, STYLE
                                );
                            end
                            if (rsp_error)
                                bad_exh = bad_exh + 1;
                            else if (rsp_partial_op !== exp_op)
                                bad_exh = bad_exh + 1;
                            if (rsp_trits !== exp_t)
                                bad_exh = bad_exh + 1;
                        end
                        guard = 64;
                    end else
                        guard = guard + 1;
                end
                if (guard < 64)
                    bad_exh = bad_exh + 1;
                exh_count = exh_count + 1;
            end
            $display("EXACT_PATH metric=exhaustive pass=%0d errors=%0d bases=%0d",
                (bad_exh == 0), bad_exh, exh_count);
        end
    endtask

    // II=1 back-to-back with tag scoreboard (matches Brief E04 semantics).
    typedef struct packed {
        logic [TAG_W-1:0] tag;
        logic signed [32*P-1:0] exp_op;
    } qentry_t;

    localparam int QCAP = 8192;
    qentry_t bq [0:QCAP-1];
    integer bq_head, bq_tail, bq_count;

    task automatic push_bq;
        begin
            bq[bq_tail].tag = req_tag;
            bq[bq_tail].exp_op = ref_op(req_addr, req_act_op);
            bq_tail = (bq_tail + 1) % QCAP;
            bq_count = bq_count + 1;
        end
    endtask

    task automatic drain_bq;
        begin
            if (rsp_valid && rsp_ready && bq_count > 0) begin
                if (rsp_tag !== bq[bq_head].tag)
                    bad_b2b = bad_b2b + 1;
                if (rsp_error)
                    bad_b2b = bad_b2b + 1;
                else if (rsp_partial_op !== bq[bq_head].exp_op)
                    bad_b2b = bad_b2b + 1;
                bq_head = (bq_head + 1) % QCAP;
                bq_count = bq_count - 1;
            end
        end
    endtask

    task automatic run_b2b_scoreboard;
        integer i;
        integer guard;
        logic [31:0] rng;
        begin
            bad_b2b = 0;
            bq_head = 0;
            bq_tail = 0;
            bq_count = 0;
            pulse_reset;
            rng = SEED;
            rsp_ready = 1'b1;
            req_valid = 1'b1;
            for (i = 0; i < N_B2B; i = i + 1) begin
                rng = lcg(rng);
                req_addr = (rng[ADDR_W+5:0] % (LAST_ADDR + 1));
                req_tag = rng[15:8] ^ 8'(i);
                req_act_op = $signed(rng[23:16]);
                req_act_ip = '0;
                req_first = (i == 0);
                req_last = (i == N_B2B - 1);
                @(posedge clk);
                if (req_ready) begin
                    if (bq_count >= QCAP)
                        bad_b2b = bad_b2b + 1;
                    push_bq();
                end else
                    bad_b2b = bad_b2b + 1;
                drain_bq();
            end
            req_valid = 1'b0;
            guard = 0;
            while ((bq_count > 0 || rsp_valid) && guard < N_B2B * 4) begin
                @(posedge clk);
                drain_bq();
                guard = guard + 1;
            end
            if (bq_count != 0)
                bad_b2b = bad_b2b + bq_count;
            $display("EXACT_PATH metric=b2b pass=%0d errors=%0d txns=%0d",
                (bad_b2b == 0), bad_b2b, N_B2B);
        end
    endtask

    task automatic run_stall_stream;
        int accepted;
        int guard;
        logic [31:0] rng;
        begin
            bad_stall = 0;
            bq_head = 0;
            bq_tail = 0;
            bq_count = 0;
            pulse_reset;
            rng = SEED ^ 32'h9E3779B9;
            accepted = 0;
            req_valid = 1'b0;
            guard = 0;
            while (accepted < N_STALL && guard < N_STALL * 48) begin
                guard = guard + 1;
                if (!req_valid) begin
                    rng = lcg(rng);
                    req_addr = rng[ADDR_W+3:0] % (LAST_ADDR + 1);
                    req_tag = rng[15:8] ^ 8'(accepted);
                    req_act_op = $signed(rng[23:16]);
                    req_act_ip = '0;
                    req_first = (accepted == 0);
                    req_last = (accepted == N_STALL - 1);
                    req_valid = 1'b1;
                end
                rsp_ready = (rng[0] | rng[1]);
                @(posedge clk);
                if (req_ready) begin
                    if (bq_count >= QCAP)
                        bad_stall = bad_stall + 1;
                    else
                        push_bq();
                    accepted = accepted + 1;
                    req_valid = 1'b0;
                end
                drain_bq();
            end
            if (accepted != N_STALL)
                bad_stall = bad_stall + 1;
            req_valid = 1'b0;
            rsp_ready = 1'b1;
            guard = 0;
            while ((bq_count > 0 || rsp_valid) && guard < N_STALL * 4) begin
                @(posedge clk);
                drain_bq();
                guard = guard + 1;
            end
            if (bq_count != 0)
                bad_stall = bad_stall + bq_count;
            $display("EXACT_PATH metric=stall pass=%0d errors=%0d txns=%0d",
                (bad_stall == 0), bad_stall, N_STALL);
        end
    endtask

    task automatic run_latency;
        integer c;
        integer guard;
        logic signed [32*P-1:0] exp_op;
        begin
            lat_sum = 0;
            lat_samples = 0;
            lat_cycles = -1;
            pulse_reset;
            exp_op = ref_op(0, 8'sd3);
            req_addr = '0;
            req_act_op = 8'sd3;
            req_act_ip = '0;
            req_tag = 8'h01;
            req_first = 1'b1;
            req_last = 1'b1;
            req_valid = 1'b1;
            rsp_ready = 1'b1;
            c = 0;
            @(posedge clk);
            if (!(req_valid && req_ready))
                bad_lat = bad_lat + 1;
            req_valid = 1'b0;
            guard = 0;
            while (guard < 64) begin
                @(posedge clk);
                c = c + 1;
                if (rsp_valid && rsp_ready) begin
                    lat_cycles = c;
                    if (rsp_error || rsp_partial_op !== exp_op)
                        bad_lat = bad_lat + 1;
                    guard = 64;
                end else
                    guard = guard + 1;
            end
            if (lat_cycles < 0)
                bad_lat = bad_lat + 1;
            lat_sum = lat_cycles;
            lat_samples = 1;
            $display("EXACT_PATH metric=latency cycles=%0d samples=%0d",
                lat_cycles, lat_samples);
        end
    endtask

    initial begin
        bad_exh = 0;
        bad_b2b = 0;
        bad_stall = 0;
        bad_lat = 0;
        lat_cycles = -1;
        first_fail_base = -1;
        first_fail_reported = 1'b0;
        if (RUN_EXHAUSTIVE)
            run_exhaustive();
        if (RUN_B2B)
            run_b2b_scoreboard();
        if (RUN_STALL)
            run_stall_stream();
        if (RUN_LATENCY)
            run_latency();
        if (bad_exh != 0 || bad_b2b != 0 || bad_stall != 0 || bad_lat != 0) begin
            $display("EXACT_PATH metric=summary pass=0 style=%0d P=%0d", STYLE, P);
            $fatal(1);
        end
        $display("EXACT_PATH metric=summary pass=1 style=%0d P=%0d lat=%0d", STYLE, P, lat_cycles);
        $finish(0);
    end
endmodule

`default_nettype wire