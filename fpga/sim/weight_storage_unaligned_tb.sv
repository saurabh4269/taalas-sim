// Exhaustive legal-base check for unaligned family U vs software oracle (const_p).
`default_nettype none
module weight_storage_unaligned_tb #(
    parameter int P = 8,
    parameter int DEPTH = 2048,
    parameter int ADDR_W = 11
) (
    input logic clk
);
    logic rst_n;
    logic req_valid;
    logic req_ready;
    logic [ADDR_W-1:0] base_addr;
    logic [2*P-1:0] dut_pack, ref_pack;
    logic dut_valid;
    logic addr_illegal;

    weight_storage_unaligned_p #(
        .P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W), .USE_BRAM(0)
    ) u_dut (
        .clk(clk),
        .rst_n(rst_n),
        .req_valid(req_valid),
        .req_ready(req_ready),
        .base_addr(base_addr),
        .trit_pack(dut_pack),
        .rsp_valid(dut_valid),
        .addr_illegal(addr_illegal)
    );
    weight_storage_const_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_ref (
        .clk(clk), .base_addr(base_addr), .trit_pack(ref_pack)
    );

    integer a, bad;
    logic [2*P-1:0] ref_hold;

    initial begin
        bad = 0;
        rst_n = 0;
        req_valid = 0;
        base_addr = '0;
        repeat (4) @(posedge clk);
        rst_n = 1;
        @(posedge clk);

        for (a = 0; a <= DEPTH - P; a = a + 1) begin
            integer cycle;
            base_addr = a[ADDR_W-1:0];
            req_valid = 1'b1;
            @(posedge clk);
            @(posedge clk);
            ref_hold = ref_pack;
            cycle = 0;
            while (cycle < 8) begin
                @(posedge clk);
                cycle = cycle + 1;
                if (dut_valid) begin
                    if (dut_pack !== ref_hold)
                        bad = bad + 1;
                    break;
                end
            end
            if (!dut_valid)
                bad = bad + 1;
        end

        base_addr = DEPTH - P + 1;
        @(posedge clk);
        if (!addr_illegal)
            bad = bad + 1;

        if (bad != 0) begin
            $display("FAIL unaligned P=%0d mismatches=%0d", P, bad);
            $fatal(1);
        end
        $display("PASS unaligned exhaustive P=%0d bases=%0d", P, DEPTH - P + 1);
        $finish(0);
    end
endmodule
`default_nettype wire