// Application reset: hold core in reset until MMCM lock, with synchronized release (S0 §11.2).
`default_nettype none
module nexys_reset_ctrl (
    input  logic core_clk,
    input  logic board_rst,   // active high
    input  logic locked,
    output logic core_rst_n
);
    logic raw_rst_n;
    assign raw_rst_n = !board_rst && locked;

    reset_sync u_sync (
        .clk(core_clk),
        .async_rst_n(raw_rst_n),
        .sync_rst_n(core_rst_n)
    );
endmodule
`default_nettype wire