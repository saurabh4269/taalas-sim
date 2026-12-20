// Softmax exponential scratchpack (160×32). Canonical 1W1R LUTRAM pattern for Yosys.
// Production `chip_core` inlines the same structure as `exps_mem` (Verilator timing).
`default_nettype none

module exps_lutram (
    input  logic                 clk,
    input  logic                 we,
    input  logic [7:0]           waddr,
    input  logic signed [31:0]  wdata,
    input  logic [7:0]           raddr,
    output logic signed [31:0]  rdata
);
    (* ram_style = "distributed" *)
    logic signed [31:0] mem [0:159];

    assign rdata = mem[raddr];

    always_ff @(posedge clk) begin
        if (we)
            mem[waddr] <= wdata;
    end
endmodule

`default_nettype wire