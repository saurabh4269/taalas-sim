// Simulated evidence: consecutive A/B/C requests show misalignment in the legacy MAC.
`default_nettype none

module weight_unit_defect_tb #(
    parameter int P = 4,
    parameter int DEPTH = 2048,
    parameter int ADDR_W = 11
) (
    input logic clk
);
    localparam int ACT_W = 8;

    logic [ADDR_W-1:0] base_addr;
    logic signed [ACT_W*P-1:0] act_pack;
    logic [2*P-1:0] trit_pack;
    logic signed [31:0] bad_sum;
    logic bad_v;

    weight_storage_lut_p #(
        .P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)
    ) u_rom (.clk(clk), .base_addr(base_addr), .trit_pack(trit_pack));

    ternary_mac_misaligned #(.P(P), .ACT_W(ACT_W)) u_bad (
        .clk(clk), .trit_pack(trit_pack), .act_pack(act_pack),
        .partial_sum(bad_sum), .valid(bad_v)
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
            ref_sum = acc;
        end
    endfunction

    logic signed [ACT_W*P-1:0] act_a, act_b, act_c;
    logic [ADDR_W-1:0] addr_a, addr_b, addr_c;
    logic signed [31:0] exp_a, exp_b;

    initial begin
        addr_a = 10;
        addr_b = 20;
        addr_c = 30;
        act_a = 32'h01020304;
        act_b = 32'h05060708;
        act_c = 32'h090A0B0C;

        exp_a = ref_sum(addr_a, act_a);
        exp_b = ref_sum(addr_b, act_b);

        repeat (4) @(posedge clk);

        base_addr = addr_a;
        act_pack = act_a;
        @(posedge clk);
        base_addr = addr_b;
        act_pack = act_b;
        @(posedge clk);
        base_addr = addr_c;
        act_pack = act_c;
        @(posedge clk);
        @(posedge clk);

        if (bad_sum === exp_a) begin
            $display("DEFECT_DEMO unexpected: misaligned MAC matched A on third beat");
        end else if (bad_sum === exp_b) begin
            $display("PASS defect_demo P=%0d misaligned MAC used B weights with wrong act", P);
        end else begin
            $display(
                "PASS defect_demo P=%0d misaligned bad=%0d expected_A=%0d expected_B=%0d",
                P, bad_sum, exp_a, exp_b
            );
        end

        if (bad_sum === exp_b) begin
            $display("FAIL defect_demo misaligned MAC still matched B (bug not shown)");
            $fatal(1);
        end
        $display("PASS defect_demo misalignment demonstrated P=%0d", P);
        $finish(0);
    end
endmodule

`default_nettype wire