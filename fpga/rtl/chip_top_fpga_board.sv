// AC701 top. The core and the UART run on core_clk, which is the 90 MHz
// pin divided by 4. They are not clocked by the pin.
// CLKS_PER_BIT 195 is 22.5 MHz / ~115200. See fpga/constraints/chip_board.xdc.
`default_nettype none
module chip_top_fpga_board (
    input  wire board_clk,
    input  wire rst,
    input  wire uart_rx,
    output wire uart_tx
);
    wire core_clk;
    wire rst_n = ~rst;
    board_clk_div u_div (
        .board_clk(board_clk),
        .rst(rst),
        .core_clk(core_clk)
    );

    wire [7:0] u_tdata, u_nnew;
    wire u_tvalid, u_tlast, u_tready;
    wire signed [31:0] m_tdata;
    wire m_tvalid, m_tlast, m_tready;

    uart_axis_rearm #(.CLKS_PER_BIT(195)) u_uart (
        .clk(core_clk),
        .rst_n(rst_n),
        .rx(uart_rx),
        .tx(uart_tx),
        .s_tdata(u_tdata),
        .s_tvalid(u_tvalid),
        .s_tlast(u_tlast),
        .s_tready(u_tready),
        .n_new_q(u_nnew),
        .m_tdata(m_tdata),
        .m_tvalid(m_tvalid),
        .m_tlast(m_tlast),
        .m_tready(m_tready)
    );

    chip_core u_core (
        .clk(core_clk),
        .rst_n(rst_n),
        .s_axis_tdata(u_tdata),
        .s_axis_tvalid(u_tvalid),
        .s_axis_tlast(u_tlast),
        .s_axis_tready(u_tready),
        .n_new(u_nnew),
        .m_axis_tdata(m_tdata),
        .m_axis_tvalid(m_tvalid),
        .m_axis_tlast(m_tlast),
        .m_axis_tready(m_tready),
        .done(),
        .core_exclusive_sel(),
        .core_output_stall(),
        .core_division_active(),
        .dbg_ph(),
        .dbg_stage(),
        .dbg_pos(),
        .dbg_cyc()
    );
endmodule
`default_nettype wire
