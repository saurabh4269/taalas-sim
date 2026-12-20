// Bit-exact compare of P-wide storage styles against a reference memory read.
`default_nettype none
module weight_storage_tb #(
    parameter int P = 1,
    parameter int DEPTH = 2048,
    parameter int ADDR_W = 11,
    parameter int NVEC = 256
) (
    input logic clk
);
    logic [ADDR_W-1:0] base_addr;
    logic [2*P-1:0] ref_pack, lut_pack, dist_pack, bram_pack, const_pack;
    integer i, bad;

    weight_storage_lut_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_lut (
        .clk(clk), .base_addr(base_addr), .trit_pack(lut_pack)
    );
    weight_storage_dist_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_dist (
        .clk(clk), .base_addr(base_addr), .trit_pack(dist_pack)
    );
    weight_storage_bram_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_bram (
        .clk(clk), .base_addr(base_addr), .trit_pack(bram_pack)
    );
    weight_storage_const_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_const (
        .clk(clk), .base_addr(base_addr), .trit_pack(const_pack)
    );
    weight_storage_const_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_ref (
        .clk(clk), .base_addr(base_addr), .trit_pack(ref_pack)
    );

    logic [ADDR_W-1:0] rng;
    function automatic logic [ADDR_W-1:0] rand_addr(input logic [ADDR_W-1:0] r);
        integer words;
        words = DEPTH / P;
        rand_addr = (r % words) * P;
    endfunction

    initial begin
        bad = 0;
        rng = 'hACE1;
        base_addr = '0;
        repeat (4) @(posedge clk);
        for (i = 0; i < NVEC; i = i + 1) begin
            rng = {rng[ADDR_W-2:0], rng[ADDR_W-1]} ^ (rng << 3);
            // Primary aligned OP: INIT-P/LOGIC word reads assume base_addr divisible by P.
            base_addr = (rand_addr(rng) / P) * P;
            @(posedge clk);
            @(posedge clk);
            if (lut_pack !== ref_pack) bad = bad + 1;
            if (dist_pack !== ref_pack) bad = bad + 1;
            if (bram_pack !== ref_pack) bad = bad + 1;
            if (const_pack !== ref_pack) bad = bad + 1;
        end
        if (bad != 0) begin
            $display("FAIL P=%0d mismatches=%0d", P, bad);
            $fatal(1);
        end
        $display("PASS P=%0d vectors=%0d", P, NVEC);
        $finish(0);
    end
endmodule
`default_nettype wire