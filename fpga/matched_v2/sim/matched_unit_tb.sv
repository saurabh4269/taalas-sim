// Exhaustive legal packed-word transactions vs OP-layout scoreboard (simulated).
`default_nettype none

module matched_unit_tb #(
    parameter int P = 8,
    parameter int N_TRITS = 16384,
    parameter int DEPTH_WORDS = 2048,
    parameter int ADDR_W = 11,
    parameter int ACT_W = 8,
    parameter int FAMILY = 0,
    parameter int RSP_LAT = 12,
`ifdef MATCHED_V2_UNIT_SMOKE
    parameter int RSP_GUARD_EXTRA = 24
`else
    parameter int RSP_GUARD_EXTRA = 0
`endif
) (
    input  logic clk,
    output logic [31:0] errors
);
    localparam int LAST_WORD = DEPTH_WORDS - 1;

    logic rst_n;
    logic req_valid, req_ready;
    logic [ADDR_W-1:0] req_addr;
    logic [15:0] req_tag;
    logic signed [ACT_W-1:0] req_act_op;
    logic signed [ACT_W*P-1:0] req_act_ip;
    logic req_first, req_last;
    logic rsp_valid, rsp_ready;
    logic signed [31:0] rsp_partial_ip;
    logic signed [32*P-1:0] rsp_partial_op;
    logic [2*P-1:0] rsp_trits;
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
        .rsp_trits(rsp_trits), .rsp_tag(), .rsp_first(), .rsp_last(),
        .rsp_error(rsp_error), .rsp_error_code(),
        .diagnostic_error(), .fatal_error(fatal_error)
    );

    localparam int WWORD = 2 * P;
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

    task automatic send_txn(input int word, input logic signed [ACT_W-1:0] act);
        begin
            req_addr = word[ADDR_W-1:0];
            req_act_op = act;
            req_act_ip = '0;
            req_tag = 8'hA5;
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
        input logic [2*P-1:0] exp_trits
    );
        integer guard;
        begin
            guard = 0;
            rsp_ready = 1'b1;
            while (guard < RSP_LAT + 32 + RSP_GUARD_EXTRA) begin
                @(posedge clk);
                if (rsp_valid && rsp_ready) begin
                    if (rsp_error || fatal_error)
                        errors = errors + 32'd1;
                    if (rsp_partial_op !== exp_op)
                        errors = errors + 32'd1;
                    if (rsp_trits !== exp_trits)
                        errors = errors + 32'd1;
                    return;
                end
                guard = guard + 1;
            end
            errors = errors + 1;
        end
    endtask

    int word;
    logic signed [ACT_W-1:0] actv;

    initial begin
        errors = 32'd0;
        rst_n = 0;
        req_valid = 0;
        rsp_ready = 1;
        repeat (4) @(posedge clk);
        rst_n = 1;
        repeat (2) @(posedge clk);

`ifdef MATCHED_V2_UNIT_SMOKE
        for (word = 0; word < 32; word = word + 1) begin
            actv = $signed(8'(word[7:0])) - 8'sd16;
`else
        for (word = 0; word < DEPTH_WORDS; word = word + 1) begin
            actv = $signed(8'($urandom_range(254, 0))) - 8'd127;
`endif
            send_txn(word, actv);
            await_rsp(ref_op(word, actv), ref_trits(word));
        end

        // NOTE: when ADDR_W == $clog2(DEPTH_WORDS), illegal indices are not representable
        // on the bus (ADR-WP02). Out-of-range checks are covered by oracle scoreboard tests.

        if (errors == 0)
            $display("matched_unit_tb: PASS P=%0d family=%0d", P, FAMILY);
        else
            $display("matched_unit_tb: FAIL errors=%0d", errors);
        $finish;
    end
endmodule

`default_nettype wire