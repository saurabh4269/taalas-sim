// Dynamic coefficient producer for S0 FREE control (no stored weights).
`default_nettype none

module weight_storage_free_p #(
    parameter int P = 1,
    parameter int DEPTH = 2048,
    parameter int ADDR_W = 11,
    parameter int SEED = 32'h9E3779B9
) (
    input  wire                     clk,
    input  wire [ADDR_W-1:0]        base_addr,
    output logic [2*P-1:0]            trit_pack
);
    logic [31:0] state;

    function automatic logic [1:0] trit_from(input logic [31:0] x, input int lane);
        logic [1:0] raw;
        begin
            raw = x[2*lane+1 -: 2] ^ x[2*lane+9 -: 2];
            unique case (raw)
                2'b00: trit_from = 2'b00;
                2'b01: trit_from = 2'b01;
                2'b10: trit_from = 2'b10;
                default: trit_from = 2'b01;
            endcase
        end
    endfunction

    integer k;

    always_ff @(posedge clk) begin
        state <= state * 32'h41C64E6D + 32'h00003039 + SEED + base_addr;
        for (k = 0; k < P; k = k + 1)
            trit_pack[2*k +: 2] <= trit_from(state ^ (base_addr + k[ADDR_W-1:0]), k);
    end
endmodule

`default_nettype wire