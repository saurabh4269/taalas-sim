// Synchronize active-low async reset release into a clock domain (S0 §11.2).
`default_nettype none
module reset_sync #(
    parameter int STAGES = 2
)(
    input  logic clk,
    input  logic async_rst_n,
    output logic sync_rst_n
);
    logic [STAGES-1:0] pipe;
    always_ff @(posedge clk or negedge async_rst_n) begin
        if (!async_rst_n)
            pipe <= '0;
        else
            pipe <= {pipe[STAGES-2:0], 1'b1};
    end
    assign sync_rst_n = pipe[STAGES-1];
endmodule
`default_nettype wire