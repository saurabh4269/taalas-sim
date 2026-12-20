// S0 FREE control: dynamic legal trit producer (OOC/Vivado fileset closure).
`default_nettype none

module weight_free_read_p #(
    parameter int P = 1,
    parameter int ADDR_W = 11,
    parameter int SEED = 16'hACE1
) (
    input  wire              clk,
    input  wire [ADDR_W-1:0] base_addr,
    output logic [2*P-1:0]   trit_pack
);
    logic [15:0] lfsr;
    integer k;

    logic [15:0] addr_mix;
    always_comb
        addr_mix = {{(16 - ADDR_W) {1'b0}}, base_addr};

    always_ff @(posedge clk) begin
        lfsr <= ({lfsr[14:0], lfsr[15] ^ lfsr[13] ^ lfsr[12] ^ lfsr[10]}) ^ addr_mix ^ SEED;
        for (k = 0; k < P; k = k + 1) begin
            logic [15:0] lane_mix;
            logic [1:0] raw;
            lane_mix = lfsr ^ SEED ^ (16'(k) * 16'd131) ^ (base_addr + k[ADDR_W-1:0]);
            raw = lane_mix[1:0];
            trit_pack[2*k +: 2] <= (raw == 2'b11) ? 2'b10 : raw;
        end
    end
endmodule

`default_nettype wire