// WP05 qualification scenarios vs OP word ROM (simulated).
`default_nettype none

module qualification_scenarios_tb #(
    parameter int P = 8,
    parameter int N_TRITS = 16384,
    parameter int DEPTH_WORDS = 2048,
    parameter int ADDR_W = 11,
    parameter int ACT_W = 8,
    parameter int FAMILY = 0,
    parameter int SCENARIO = 0,
    parameter int TAG_W = 16,
    parameter int RSP_GUARD = 32
) (
    input  logic clk,
    output logic [31:0] errors,
    output logic [7:0]  scenario_id
);
    localparam int LAST_WORD = DEPTH_WORDS - 1;
    localparam int WWORD = 2 * P;
    localparam int QDEPTH = 64;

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
        .rsp_partial_ip(rsp_partial_ip), .rsp_partial_op(rsp_partial_op),
        .rsp_trits(rsp_trits), .rsp_tag(rsp_tag), .rsp_first(rsp_first), .rsp_last(rsp_last),
        .rsp_error(rsp_error), .rsp_error_code(),
        .diagnostic_error(), .fatal_error(fatal_error)
    );

    logic [WWORD-1:0] mem [0:DEPTH_WORDS-1];
    initial $readmemh("weight_words.hex", mem);

    function automatic int signed trit_val(input logic [1:0] t);
        case (t)
            2'b01: trit_val = 1;
            2'b10: trit_val = -1;
            default: trit_val = 0;
        endcase
    endfunction

    function automatic logic [2*P-1:0] ref_trits(input int word);
        ref_trits = mem[word];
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

    logic signed [32*P-1:0] q_op [0:QDEPTH-1];
    logic [2*P-1:0] q_trits [0:QDEPTH-1];
    logic [TAG_W-1:0] q_tag [0:QDEPTH-1];
    logic q_first [0:QDEPTH-1];
    logic q_last [0:QDEPTH-1];
    int q_head, q_tail, q_count;
    logic signed [32*P-1:0] held_op;
    logic [2*P-1:0] held_trits;
    logic [TAG_W-1:0] held_tag;
    logic held_snap;

    task automatic push_expect(
        input int word,
        input logic signed [ACT_W-1:0] act,
        input logic [TAG_W-1:0] tag
    );
        begin
            q_op[q_tail] = ref_op(word, act);
            q_trits[q_tail] = ref_trits(word);
            q_tag[q_tail] = tag;
            q_first[q_tail] = (word == 0);
            q_last[q_tail] = (word == LAST_WORD);
            q_tail = (q_tail + 1) % QDEPTH;
            q_count = q_count + 1;
        end
    endtask

    task automatic rsp_drain_one;
        begin
            if (rsp_valid && rsp_ready && q_count > 0) begin
                if (rsp_error || fatal_error)
                    errors = errors + 1;
                if (rsp_partial_op !== q_op[q_head])
                    errors = errors + 1;
                if (rsp_trits !== q_trits[q_head])
                    errors = errors + 1;
                if (rsp_tag !== q_tag[q_head])
                    errors = errors + 1;
                if (rsp_first !== q_first[q_head])
                    errors = errors + 1;
                if (rsp_last !== q_last[q_head])
                    errors = errors + 1;
                q_head = (q_head + 1) % QDEPTH;
                q_count = q_count - 1;
            end
        end
    endtask

    task automatic send_txn(
        input int word,
        input logic signed [ACT_W-1:0] act,
        input logic [TAG_W-1:0] tag
    );
        begin
            req_addr = word[ADDR_W-1:0];
            req_act_op = act;
            req_act_ip = '0;
            req_tag = tag;
            req_first = (word == 0);
            req_last = (word == LAST_WORD);
            req_valid = 1'b1;
            while (!req_ready) @(posedge clk);
            @(posedge clk);
            req_valid = 1'b0;
        end
    endtask

    task automatic await_rsp(
        input logic signed [32*P-1:0] exp_op,
        input logic [2*P-1:0] exp_trits,
        input logic [TAG_W-1:0] exp_tag,
        input logic exp_first,
        input logic exp_last
    );
        integer guard;
        logic signed [32*P-1:0] held_op;
        logic [2*P-1:0] held_trits;
        logic [TAG_W-1:0] held_tag;
        begin
            guard = 0;
            while (guard < RSP_GUARD + 64) begin
                @(posedge clk);
                if (rsp_valid) begin
                    if (!rsp_ready) begin
                        held_op = rsp_partial_op;
                        held_trits = rsp_trits;
                        held_tag = rsp_tag;
                        if (held_op !== rsp_partial_op || held_trits !== rsp_trits || held_tag !== rsp_tag)
                            errors = errors + 1;
                    end else begin
                        if (rsp_error || fatal_error)
                            errors = errors + 1;
                        if (rsp_partial_op !== exp_op)
                            errors = errors + 1;
                        if (rsp_trits !== exp_trits)
                            errors = errors + 1;
                        if (rsp_tag !== exp_tag)
                            errors = errors + 1;
                        if (rsp_first !== exp_first)
                            errors = errors + 1;
                        if (rsp_last !== exp_last)
                            errors = errors + 1;
                        return;
                    end
                end
                guard = guard + 1;
            end
            errors = errors + 1;
        end
    endtask

    task automatic scenario_exhaustive;
        integer word;
        logic signed [ACT_W-1:0] actv;
        begin
            for (word = 0; word < DEPTH_WORDS; word = word + 1) begin
                if (word == 0 || word == LAST_WORD)
                    actv = -8'sd128;
                else if (word == 1)
                    actv = 8'sd127;
                else
                    actv = $signed(8'($urandom_range(254, 0))) - 8'd127;
                send_txn(word, actv, 16'h00A5);
                await_rsp(ref_op(word, actv), ref_trits(word), 16'h00A5,
                          (word == 0), (word == LAST_WORD));
            end
        end
    endtask

    task automatic scenario_sustained;
        integer i;
        logic signed [ACT_W-1:0] actv;
        begin
            for (i = 0; i < 96; i = i + 1) begin
                actv = $signed(i[7:0] - 8'd32);
                send_txn(i % DEPTH_WORDS, actv, {8'h40, i[7:0]});
                while (!req_ready) @(posedge clk);
                await_rsp(ref_op(i % DEPTH_WORDS, actv), ref_trits(i % DEPTH_WORDS),
                          {8'h40, i[7:0]}, (i % DEPTH_WORDS == 0), (i % DEPTH_WORDS == LAST_WORD));
            end
        end
    endtask

    task automatic scenario_boundary;
        integer b;
        int addrs[$];
        begin
            addrs = '{0, 1, 31, 32, 63, 64, 127, 128, 255, 256, 1023, 1024, LAST_WORD};
            foreach (addrs[b]) begin
                send_txn(addrs[b], 8'sd7, {8'hB0, b[7:0]});
                await_rsp(ref_op(addrs[b], 8'sd7), ref_trits(addrs[b]), {8'hB0, b[7:0]},
                          (addrs[b] == 0), (addrs[b] == LAST_WORD));
            end
        end
    endtask

    task automatic scenario_stalls;
        integer i;
        logic signed [ACT_W-1:0] actv;
        int word;
        begin
            rsp_ready = 1'b1;
            for (i = 0; i < 48; i = i + 1) begin
                word = (i * 19 + $urandom_range(0, 255)) % DEPTH_WORDS;
                actv = $signed(8'($urandom_range(254, 0))) - 8'd127;
                send_txn(word, actv, {8'hC0, 8'(i[7:0])});
                rsp_ready = 1'b0;
                repeat (8) @(posedge clk);
                rsp_ready = $urandom_range(1, 0);
                await_rsp(ref_op(word, actv), ref_trits(word), {8'hC0, 8'(i[7:0])},
                          (word == 0), (word == LAST_WORD));
            end
            rsp_ready = 1'b1;
        end
    endtask

    task automatic scenario_reset;
        integer i;
        begin
            q_head = 0;
            q_tail = 0;
            q_count = 0;
            rsp_ready = 1'b1;
            req_valid = 1'b1;
            for (i = 0; i < 20; i = i + 1) begin
                req_addr = (10 + i) % DEPTH_WORDS;
                req_act_op = 8'sd5 + i[3:0];
                req_act_ip = '0;
                req_tag = 16'hD000 | 16'(i);
                req_first = 1'b0;
                req_last = 1'b0;
                @(posedge clk);
            end
            req_valid = 1'b0;
            repeat (2) @(posedge clk);
            if (rsp_valid) begin
                rsp_ready = 1'b0;
                repeat (6) @(posedge clk);
            end
            rst_n = 1'b0;
            req_valid = 1'b0;
            rsp_ready = 1'b1;
            repeat (4) @(posedge clk);
            rst_n = 1'b1;
            q_head = 0;
            q_tail = 0;
            q_count = 0;
            repeat (4) @(posedge clk);
            if (rsp_valid)
                errors = errors + 1;
            send_txn(11, 8'sd6, 16'hD201);
            await_rsp(ref_op(11, 8'sd6), ref_trits(11), 16'hD201, 1'b0, 1'b0);
        end
    endtask

    initial begin
        errors = 0;
        scenario_id = SCENARIO[7:0];
        rst_n = 0;
        req_valid = 0;
        rsp_ready = 1;
        repeat (4) @(posedge clk);
        rst_n = 1;
        repeat (2) @(posedge clk);

        case (SCENARIO)
            0: scenario_exhaustive();
            1: scenario_sustained();
            2: scenario_boundary();
            3: scenario_stalls();
            4: scenario_reset();
            default: errors = errors + 1;
        endcase

        if (errors == 0)
            $display("qual_tb: PASS scenario=%0d P=%0d family=%0d", SCENARIO, P, FAMILY);
        else
            $display("qual_tb: FAIL scenario=%0d errors=%0d", SCENARIO, errors);
        $finish;
    end
endmodule

`default_nettype wire