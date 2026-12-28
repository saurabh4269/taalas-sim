// Nexys Video fallback board top: one trained projection + on-chip golden checker.
`default_nettype none

module nexys_fallback_board #(
    parameter int COHORT = 0,
    parameter int P = 16,
    parameter int DEPTH = 16384,
    parameter int ADDR_W = 14,
    parameter int STYLE = 2,
    parameter logic [31:0] BUILD_ID = 32'hFB16_0001
)(
    input  wire board_clk,
    input  wire cpu_resetn,
    input  wire uart_rx,
    output wire uart_tx
);
    wire board_rst = ~cpu_resetn;
    wire core_clk;
    wire locked;
    wire core_rst_n;
    wire [7:0] led_unused;

    nexys_clk_shell #(.COHORT(COHORT)) u_clk (
        .board_clk(board_clk),
        .rst(board_rst),
        .core_clk(core_clk),
        .locked(locked),
        .clks_per_bit()
    );
    nexys_reset_ctrl u_rst (
        .core_clk(core_clk),
        .board_rst(board_rst),
        .locked(locked),
        .core_rst_n(core_rst_n)
    );

    nexys_fallback_core #(
        .P(P),
        .DEPTH(DEPTH),
        .ADDR_W(ADDR_W),
        .STYLE(STYLE),
        .BUILD_ID(BUILD_ID)
    ) u_core (
        .core_clk(core_clk),
        .core_rst_n(core_rst_n),
        .uart_rx(uart_rx),
        .uart_tx(uart_tx),
        .status_led(led_unused)
    );
endmodule

`default_nettype wire