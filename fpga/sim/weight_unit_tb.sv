// Compare four storage styles + ternary MAC against integer reference partial sums.
`default_nettype none
module weight_unit_tb #(
    parameter int P = 1,
    parameter int DEPTH = 2048,
    parameter int ADDR_W = 11,
    parameter int NVEC = 64
) (
    input logic clk
);
    logic [ADDR_W-1:0] base_addr;
    logic signed [8*P-1:0] act_pack;
    logic signed [31:0] sum_lut, sum_dist, sum_bram, sum_const, expected_sum;
    logic v_lut, v_dist, v_bram, v_const;

    weight_unit_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W), .STYLE(0)) u_lut (
        .clk(clk), .base_addr(base_addr), .act_pack(act_pack),
        .partial_sum(sum_lut), .valid(v_lut)
    );
    weight_unit_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W), .STYLE(1)) u_dist (
        .clk(clk), .base_addr(base_addr), .act_pack(act_pack),
        .partial_sum(sum_dist), .valid(v_dist)
    );
    weight_unit_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W), .STYLE(2)) u_bram (
        .clk(clk), .base_addr(base_addr), .act_pack(act_pack),
        .partial_sum(sum_bram), .valid(v_bram)
    );
    weight_unit_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W), .STYLE(3)) u_const (
        .clk(clk), .base_addr(base_addr), .act_pack(act_pack),
        .partial_sum(sum_const), .valid(v_const)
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

    function automatic logic signed [31:0] ref_sum(
        input logic [ADDR_W-1:0] base,
        input logic signed [8*P-1:0] acts
    );
        integer k;
        logic [ADDR_W-1:0] a;
        int signed acc;
        acc = 0;
        for (k = 0; k < P; k = k + 1) begin
            a = base + k[ADDR_W-1:0];
            acc = acc + trit_val(mem[a]) * $signed(acts[8*k +: 8]);
        end
        ref_sum = acc;
    endfunction

    logic [ADDR_W-1:0] rng;
    integer i, bad, layer_acc;

    function automatic logic [ADDR_W-1:0] rand_base(input logic [ADDR_W-1:0] r);
        integer words;
        words = DEPTH / P;
        rand_base = (r % words) * P;
    endfunction

    function automatic logic signed [7:0] rand_act(input logic [15:0] r);
        rand_act = (r[7:0] == 8'h00) ? 8'sd1 : $signed(r[7:0]);
    endfunction

    initial begin
        bad = 0;
        rng = 'h1C0D;
        base_addr = '0;
        act_pack = '0;
        repeat (3) @(posedge clk);
        for (i = 0; i < NVEC; i = i + 1) begin
            integer k;
            rng = {rng[ADDR_W-2:0], rng[ADDR_W-1]} ^ (rng << 5);
            base_addr = rand_base(rng);
            for (k = 0; k < P; k = k + 1)
                act_pack[8*k +: 8] = rand_act(rng ^ k[15:0]);
            expected_sum = ref_sum(base_addr, act_pack);
            @(posedge clk);
            @(posedge clk);
            if (sum_lut !== expected_sum) bad = bad + 1;
            if (sum_dist !== expected_sum) bad = bad + 1;
            if (sum_bram !== expected_sum) bad = bad + 1;
            if (sum_const !== expected_sum) bad = bad + 1;
        end
        if (bad != 0) begin
            $display("FAIL unit P=%0d errors=%0d", P, bad);
            $fatal(1);
        end
        $display("PASS unit P=%0d random=%0d", P, NVEC);
        $finish(0);
    end
endmodule
`default_nettype wire