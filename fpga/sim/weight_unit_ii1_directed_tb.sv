// Directed II=1 back-to-back burst with distinct bases; tag-ordered scoreboard.
`default_nettype none

module weight_unit_ii1_directed_tb #(
    parameter int P = 8,
    parameter int DEPTH = 2048,
    parameter int ADDR_W = 11,
    parameter int ACT_W = 8
) (input logic clk);
    localparam int LAST_ADDR = DEPTH - P;
    localparam int N_TXN = 8;
    localparam int TAG_W = 8;

    logic rst_n;
    logic req_valid, req_ready;
    logic [ADDR_W-1:0] req_addr;
    logic [TAG_W-1:0] req_tag;
    logic signed [ACT_W-1:0] req_act_op;
    logic signed [ACT_W*P-1:0] req_act_ip;
    logic req_first, req_last;
    logic rsp_valid, rsp_ready;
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
        .rsp_partial_ip(), .rsp_partial_op(rsp_partial_op),
        .rsp_trits(), .rsp_tag(rsp_tag), .rsp_first(), .rsp_last(),
        .rsp_error(rsp_error), .rsp_error_code(),
        .diagnostic_error(), .fatal_error()
    );

    logic [1:0] mem [0:DEPTH-1];
    initial $readmemh("fpga/sim/weight_slice2048.hex", mem);

    function automatic int signed trit_val(input logic [1:0] t);
        case (t)
            2'b01:   trit_val = 1;
            2'b10:   trit_val = -1;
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
                lane = trit_val(mem[base + k]) * $signed(act);
                ref_op[32*k +: 32] = lane;
            end
        end
    endfunction

    typedef struct packed {
        logic [TAG_W-1:0] tag;
        logic signed [32*P-1:0] exp_op;
    } qentry_t;

    localparam int QCAP = 64;
    qentry_t queue [0:QCAP-1];
    int q_head, q_tail, q_count;
    int err_total;

    task automatic note_err;
        err_total = err_total + 1;
    endtask

    task automatic rsp_drain;
        qentry_t e;
        begin
            if (rsp_valid && rsp_ready) begin
                if (q_count == 0)
                    note_err();
                else begin
                    e = queue[q_head];
                    q_head = (q_head + 1) % QCAP;
                    q_count = q_count - 1;
                    if (rsp_tag !== e.tag)
                        note_err();
                    if (rsp_error)
                        note_err();
                    else if (rsp_partial_op !== e.exp_op)
                        note_err();
                end
            end
        end
    endtask

    logic [ADDR_W-1:0] bases [0:N_TXN-1];
    logic signed [ACT_W-1:0] acts [0:N_TXN-1];

    initial begin
        err_total = 0;
        bases[0] = 0;
        bases[1] = 16;
        bases[2] = 32;
        bases[3] = 48;
        bases[4] = LAST_ADDR;
        bases[5] = LAST_ADDR - 16;
        bases[6] = 64;
        bases[7] = 96;
        acts[0] = 3;
        acts[1] = -5;
        acts[2] = 7;
        acts[3] = -11;
        acts[4] = 2;
        acts[5] = -3;
        acts[6] = 13;
        acts[7] = -7;

        rst_n = 0;
        req_valid = 0;
        rsp_ready = 1;
        q_head = 0;
        q_tail = 0;
        q_count = 0;
        repeat (4) @(posedge clk);
        rst_n = 1;
        repeat (2) @(posedge clk);

        req_valid = 1;
        for (int i = 0; i < N_TXN; i = i + 1) begin
            req_addr = bases[i];
            req_act_op = acts[i];
            req_act_ip = '0;
            req_first = (i == 0);
            req_last = (i == N_TXN - 1);
            req_tag = 8'(16 + i);
            @(posedge clk);
            if (req_ready) begin
                queue[q_tail].tag = req_tag;
                queue[q_tail].exp_op = ref_op(req_addr, req_act_op);
                q_tail = (q_tail + 1) % QCAP;
                q_count = q_count + 1;
            end else
                note_err();
            rsp_drain;
        end
        req_valid = 0;

        repeat (N_TXN * 8) begin
            @(posedge clk);
            rsp_drain;
        end
        if (q_count != 0)
            note_err();

        if (err_total != 0)
            $fatal(1, "FAIL directed ii1 err_total=%0d q_left=%0d", err_total, q_count);
        $display("PASS directed ii1 P=%0d n=%0d", P, N_TXN);
        $finish(0);
    end
endmodule

`default_nettype wire