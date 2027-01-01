// Suspected defect probe: continuous req_valid=1 with randomized rsp_ready.
// Does NOT wait for rsp_valid=0 before presenting the next request (WP02 L-167 workaround).
`default_nettype none

module continuous_req_stress_tb #(
    parameter int P = 8,
    parameter int N_TRITS = 16384,
    parameter int DEPTH_WORDS = 2048,
    parameter int ADDR_W = 11,
    parameter int ACT_W = 8,
    parameter int FAMILY = 0,
    parameter int TAG_W = 16,
    parameter int N_TXN = 128,
    parameter int SEED = 41
) (
    input logic clk,
    output logic [31:0] errors,
    output logic [31:0] accepted_count,
    output logic [31:0] drained_count,
    output logic lost_rsp_pulse
);
    localparam int LAST_WORD = DEPTH_WORDS - 1;
    localparam int WWORD = 2 * P;
    localparam int QDEPTH = 256;

    logic rst_n;
    logic req_valid, req_ready;
    logic [ADDR_W-1:0] req_addr;
    logic [TAG_W-1:0] req_tag;
    logic signed [ACT_W-1:0] req_act_op;
    logic signed [ACT_W*P-1:0] req_act_ip;
    logic req_first, req_last;
    logic rsp_valid, rsp_ready;
    logic signed [32*P-1:0] rsp_partial_op;
    logic [2*P-1:0] rsp_trits;
    logic [TAG_W-1:0] rsp_tag;
    logic rsp_first, rsp_last;
    logic rsp_error;
    logic fatal_error;

    matched_weight_unit_p #(
        .P(P), .N_TRITS(N_TRITS), .DEPTH_WORDS(DEPTH_WORDS), .ADDR_W(ADDR_W),
        .ACT_W(ACT_W), .FAMILY(FAMILY)
    ) u (
        .clk(clk), .rst_n(rst_n),
        .req_valid(req_valid), .req_ready(req_ready),
        .req_addr(req_addr), .req_tag(req_tag),
        .req_act_op(req_act_op), .req_act_ip(req_act_ip),
        .req_first(req_first), .req_last(req_last),
        .rsp_valid(rsp_valid), .rsp_ready(rsp_ready),
        .rsp_partial_ip(), .rsp_partial_op(rsp_partial_op),
        .rsp_trits(rsp_trits), .rsp_tag(rsp_tag), .rsp_first(rsp_first), .rsp_last(rsp_last),
        .rsp_error(rsp_error), .rsp_error_code(),
        .diagnostic_error(), .fatal_error(fatal_error)
    );

    logic [WWORD-1:0] mem [0:DEPTH_WORDS-1];
    initial $readmemh("weight_words.hex", mem);

    logic signed [32*P-1:0] q_op [0:QDEPTH-1];
    logic [2*P-1:0] q_trits [0:QDEPTH-1];
    logic [TAG_W-1:0] q_tag [0:QDEPTH-1];
    logic q_first [0:QDEPTH-1];
    logic q_last [0:QDEPTH-1];
    int q_head, q_tail, q_count;

    logic rsp_valid_d;
    logic saw_valid_without_drain;

    function automatic int signed trit_val(input logic [1:0] t);
        case (t)
            2'b01:   trit_val = 1;
            2'b10:   trit_val = -1;
            default: trit_val = 0;
        endcase
    endfunction

    function automatic logic signed [32*P-1:0] ref_op(input int word, input logic signed [ACT_W-1:0] act);
        integer k;
        logic signed [31:0] lane;
        begin
            ref_op = '0;
            for (k = 0; k < P; k = k + 1) begin
                lane = trit_val(mem[word][2*k +: 2]) * $signed(act);
                ref_op[32*k +: 32] = lane;
            end
        end
    endfunction

    task automatic push_expect(input int word, input logic signed [ACT_W-1:0] act, input logic [TAG_W-1:0] tag);
        begin
            if (q_count >= QDEPTH) begin
                errors = errors + 1;
                return;
            end
            q_op[q_tail] = ref_op(word, act);
            q_trits[q_tail] = mem[word];
            q_tag[q_tail] = tag;
            q_first[q_tail] = (word == 0);
            q_last[q_tail] = (word == LAST_WORD);
            q_tail = (q_tail + 1) % QDEPTH;
            q_count = q_count + 1;
        end
    endtask

    task automatic load_req(input int idx);
        int word;
        logic signed [ACT_W-1:0] actv;
        begin
            word = (idx * 23 + SEED) % DEPTH_WORDS;
            actv = $signed(8'((idx + SEED) % 255)) - 8'd64;
            req_addr = word[ADDR_W-1:0];
            req_act_op = actv;
            req_act_ip = '0;
            req_tag = {8'hE0, 8'(idx[7:0])};
            req_first = (word == 0);
            req_last = (word == LAST_WORD);
        end
    endtask

    int next_idx;
    int accepted;
    int drained;
    int guard;

    initial begin
        errors = 0;
        accepted = 0;
        drained = 0;
        lost_rsp_pulse = 1'b0;
        q_head = 0;
        q_tail = 0;
        q_count = 0;
        rsp_valid_d = 1'b0;
        saw_valid_without_drain = 1'b0;
        rst_n = 0;
        req_valid = 0;
        rsp_ready = 1;
        repeat (4) @(posedge clk);
        rst_n = 1;
        repeat (2) @(posedge clk);

        // Seed the ready stream once. SEED also selects request data in load_req.
        void'($urandom(SEED));
        next_idx = 0;
        req_valid = 1'b1;
        load_req(0);
        guard = 0;
        while (accepted < N_TXN || q_count > 0 || rsp_valid) begin
            @(negedge clk);
            guard = guard + 1;
            if (guard > N_TXN * 64) begin
                errors = errors + 1;
                $display(
                    "continuous_stress: TIMEOUT guard=%0d accepted=%0d drained=%0d q_count=%0d rsp_valid=%b",
                    guard, accepted, drained, q_count, rsp_valid
                );
                $finish;
            end
            rsp_ready = $urandom_range(1, 0);
            if (rsp_valid && !rsp_ready)
                saw_valid_without_drain = 1'b1;
            // Score on rsp_valid&&rsp_ready before edge (cosim BEAT sample point).
            if (rsp_valid && rsp_ready && q_count > 0) begin
                if (rsp_error || fatal_error) begin
                    errors = errors + 1;
                    if (errors == 1)
                        $display("CEX first_error=rsp_flags tag=%0d q_tag=%0d", rsp_tag, q_tag[q_head]);
                end
                if (rsp_partial_op !== q_op[q_head]) begin
                    errors = errors + 1;
                    if (errors == 1)
                        $display(
                            "CEX payload_op tag=%0d expect_tag=%0d rsp_trits=%h expect_trits=%h",
                            rsp_tag, q_tag[q_head], rsp_trits, q_trits[q_head]
                        );
                end
                if (rsp_trits !== q_trits[q_head])
                    errors = errors + 1;
                if (rsp_first !== q_first[q_head] || rsp_last !== q_last[q_head])
                    errors = errors + 1;
                if (rsp_tag !== q_tag[q_head])
                    errors = errors + 1;
                q_head = (q_head + 1) % QDEPTH;
                q_count = q_count - 1;
                drained = drained + 1;
                saw_valid_without_drain = 1'b0;
            end else if (rsp_valid && rsp_ready && q_count == 0)
                errors = errors + 1;
            @(posedge clk); // handshake samples above were at clk=0 (cosim BEAT)
            if (rsp_valid_d && !rsp_valid && saw_valid_without_drain) begin
                errors = errors + 1;
                lost_rsp_pulse = 1'b1;
                saw_valid_without_drain = 1'b0;
            end
            rsp_valid_d = rsp_valid;
            if (req_valid && req_ready) begin
                push_expect(int'(req_addr), req_act_op, req_tag);
                accepted = accepted + 1;
                if (accepted < N_TXN) begin
                    next_idx = accepted;
                    load_req(next_idx);
                end else begin
                    req_valid = 1'b0;
                end
            end
        end
        if (accepted != N_TXN)
            errors = errors + 1;
        if (drained != N_TXN)
            errors = errors + 1;
        accepted_count = accepted[31:0];
        drained_count = drained[31:0];
        $display(
            "continuous_stress: errors=%0d accepted=%0d drained=%0d lost_pulse=%0d",
            errors, accepted, drained, lost_rsp_pulse
        );
        $finish;
    end
endmodule

`default_nettype wire
