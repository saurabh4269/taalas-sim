// Place-and-route top for xc7a200tfbg676. The only ports are the ones
// fpga/constraints/chip.xdc places: clk, an active-high reset, and UART.
// chip_top_fpga still has AXI-stream and the wide dbg_* ports for the
// Verilator harness. They are tied off here so nextpnr never sees them.
`default_nettype none
module chip_top_fpga_io (
    input  wire clk,
    input  wire rst,
    input  wire uart_rx,
    output wire uart_tx
);
    chip_top_fpga u (
        .clk(clk),
        .rst_n(~rst),
        .uart_rx(uart_rx),
        .uart_tx(uart_tx),
        .uart_sel(1'b1),
        .s_axis_tdata(8'd0),
        .s_axis_tvalid(1'b0),
        .s_axis_tlast(1'b0),
        .s_axis_tready(),
        .n_new(8'd0),
        .m_axis_tdata(),
        .m_axis_tvalid(),
        .m_axis_tlast(),
        .m_axis_tready(1'b1),
        .done(),
        .dbg_ph(),
        .dbg_stage(),
        .dbg_pos(),
        .dbg_cyc()
    );
endmodule
`default_nettype wire
