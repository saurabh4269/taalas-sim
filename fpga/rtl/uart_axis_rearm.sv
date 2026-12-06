// UART frame bridge for board builds. Logic matches uart_axis (vector counting).
`default_nettype none
module uart_axis_rearm #(
    parameter int CLKS_PER_BIT = 104
)(
    input  logic               clk,
    input  logic               rst_n,
    input  logic               rx,
    output logic               tx,
    output logic [7:0]         s_tdata,
    output logic               s_tvalid,
    output logic               s_tlast,
    input  logic               s_tready,
    output logic [7:0]         n_new_q,
    output logic               transaction_idle,
    input  logic signed [31:0] m_tdata,
    input  logic               m_tvalid,
    input  logic               m_tlast,
    output logic               m_tready
);
    uart_axis #(.CLKS_PER_BIT(CLKS_PER_BIT)) u (
        .clk(clk),
        .rst_n(rst_n),
        .rx(rx),
        .tx(tx),
        .s_tdata(s_tdata),
        .s_tvalid(s_tvalid),
        .s_tlast(s_tlast),
        .s_tready(s_tready),
        .n_new_q(n_new_q),
        .transaction_idle(transaction_idle),
        .m_tdata(m_tdata),
        .m_tvalid(m_tvalid),
        .m_tlast(m_tlast),
        .m_tready(m_tready)
    );
endmodule
`default_nettype wire