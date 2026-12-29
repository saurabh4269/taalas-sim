// Nexys Video fallback board wrapper (sim / board hierarchy).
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
    wire [7:0] led_unused;

    nexys_fallback_core #(
        .P(P),
        .DEPTH(DEPTH),
        .ADDR_W(ADDR_W),
        .STYLE(STYLE),
        .BUILD_ID(BUILD_ID)
    ) u_core (
        .board_clk(board_clk),
        .cpu_resetn(cpu_resetn),
        .uart_rx(uart_rx),
        .uart_tx(uart_tx),
        .status_led(led_unused)
    );
endmodule

`default_nettype wire