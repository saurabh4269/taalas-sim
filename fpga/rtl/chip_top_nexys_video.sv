// Nexys Video top. Core and UART run at board_clk/4 (25 MHz from 100 MHz pin).
`default_nettype none
module chip_top_nexys_video (
    input  wire board_clk,
    input  wire cpu_resetn,
    input  wire uart_rx,
    output wire uart_tx
);
    // CPU_RESETN is active-low on the Nexys Video; board_clk_div.rst is active-high.
    wire rst = ~cpu_resetn;
    wire core_clk;
    wire rst_n = cpu_resetn;
    board_clk_div u_div (
        .board_clk(board_clk),
        .rst(rst),
        .core_clk(core_clk)
    );

    wire [7:0] u_tdata, u_nnew;
    wire u_tvalid, u_tlast, u_tready;
    wire signed [31:0] m_tdata;
    wire m_tvalid, m_tlast, m_tready;

    uart_axis_rearm #(.CLKS_PER_BIT(217)) u_uart (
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
        .dbg_ph(),
        .dbg_stage(),
        .dbg_pos(),
        .dbg_cyc()
    );
endmodule
`default_nettype wire