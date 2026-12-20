// Nexys Video Rev. A board wrapper for the bring-up smoke image.
// CPU_RESETN (G4) is active-low; nexys_bringup_top.rst is active-high.
// The board has 8 LEDs (LVCMOS25), not 16. led[0] is the heartbeat;
// led[1:7] show the low bits of BUILD_ID (manifest-bound).
`default_nettype none
module nexys_bringup_board #(
    parameter logic [31:0] BUILD_ID = 32'h2026_1213
)(
    input  wire board_clk,
    input  wire cpu_resetn,
    input  wire uart_rx,
    output wire uart_tx,
    output wire [7:0] led
);
    wire rst = ~cpu_resetn;
    wire [15:0] led16;
    nexys_bringup_top #(.BUILD_ID(BUILD_ID)) u_top (
        .board_clk(board_clk),
        .rst(rst),
        .uart_rx(uart_rx),
        .uart_tx(uart_tx),
        .led(led16)
    );
    assign led = led16[7:0];
endmodule
`default_nettype wire
