// Back-to-back accepted transactions with tag/order checks (Defect A regression).
`default_nettype none

module weight_unit_b2b_tb #(
    parameter int P = 8,
    parameter int DEPTH = 2048,
    parameter int ADDR_W = 11,
    parameter int ACT_W = 8,
    parameter int N_TXN = 8,
    parameter int SEED = 71,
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

    int bad;
    logic [31:0] rng;

    task automatic reset_all;
        begin
            rst_n = 0;
            req_valid = 0;
            rsp_ready = 1;
            bad = 0;
            rng = SEED;
            repeat (4) @(posedge clk);
            rst_n = 1;
            repeat (2) @(posedge clk);
        end
    endtask

    task automatic one_txn(
        input logic [ADDR_W-1:0] addr,
        input logic [7:0] tag,
        input logic signed [ACT_W-1:0] act,
        input logic first,
        input logic last,
        input bit random_stalls
    );
        logic signed [32*P-1:0] exp_op;
        integer guard;
        begin
            exp_op = ref_op(addr, act);
            req_addr = addr;
            req_tag = tag;
            req_act_op = act;
            req_act_ip = '0;
            req_first = first;
            req_last = last;
            req_valid = 1'b1;
            if (random_stalls) begin
                while (!req_ready) begin
                    rng = lcg(rng);
                    rsp_ready = rng[0] | rng[2];
                    @(posedge clk);
                end
            end else begin
                while (!req_ready)
                    @(posedge clk);
            end
            @(posedge clk);
            req_valid = 1'b0;
            guard = 0;
            while (guard < RSP_LAT + 16) begin
                rng = lcg(rng);
                rsp_ready = random_stalls ? (rng[0] | rng[2]) : 1'b1;
                if (random_stalls && rng[1])
                    req_valid = 1'b0;
                @(posedge clk);
                if (rsp_valid && rsp_ready) begin
                    if (rsp_tag !== tag)
                        bad = bad + 1;
                    if (rsp_error)
                        bad = bad + 1;
                    else if (rsp_partial_op !== exp_op)
                        bad = bad + 1;
                    return;
                end
                guard = guard + 1;
            end
            bad = bad + 1;
        end
    endtask

    task automatic run_stream(input bit random_stalls);
        integer i;
        logic [ADDR_W-1:0] addr;
        logic [7:0] tag;
        logic signed [ACT_W-1:0] act;
        begin
            for (i = 0; i < N_TXN; i = i + 1) begin
                rng = lcg(rng);
                addr = (16 * i + 3) % (LAST_ADDR + 1);
                tag = 8'(i) ^ 8'hC3;
                act = $signed(rng[ACT_W-1:0]);
                one_txn(addr, tag, act, (i == 0), (i == N_TXN - 1), random_stalls);
            end
        end
    endtask

    initial begin
        reset_all();
        run_stream(1'b0);
        reset_all();
        rng = SEED ^ 32'hA55A5AA5;
        run_stream(1'b1);

        if (bad != 0) begin
            $display("FAIL b2b P=%0d errors=%0d", P, bad);
            $fatal(1);
        end
        $display("PASS b2b P=%0d n_txn=%0d seed=%0d", P, N_TXN, SEED);
        $finish(0);
    end
endmodule

`default_nettype wire