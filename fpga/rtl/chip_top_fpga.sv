// Token in, logits out. uart_sel picks the UART frame or the AXI-stream
// ports. Both end at chip_core. CLKS_PER_BIT is 104 at 12 MHz / 115200
// and is overridden to 4 in the Verilator test.
`default_nettype none
module chip_top_fpga #(
    parameter int CLKS_PER_BIT = 104
)(
    input  logic               clk,
    input  logic               rst_n,
    input  logic               uart_rx,
    output logic               uart_tx,
    input  logic               uart_sel,
    input  logic [7:0]         s_axis_tdata,
    input  logic               s_axis_tvalid,
    input  logic               s_axis_tlast,
    output logic               s_axis_tready,
    input  logic [7:0]         n_new,
    output logic signed [31:0] m_axis_tdata,
    output logic               m_axis_tvalid,
    output logic               m_axis_tlast,
    input  logic               m_axis_tready,
    output logic               done,
    output logic [5:0]         dbg_ph,
    output logic [4:0]         dbg_stage,
    output logic [7:0]         dbg_pos,
    output logic [31:0]        dbg_cyc
);
    logic [7:0] u_tdata, u_nnew;
    logic u_tvalid, u_tlast, u_tready_m;
    logic u_rst_n;
    wire s_axis_tready_core;
    wire uart_idle;

    assign u_rst_n = rst_n & uart_sel;

    uart_axis #(.CLKS_PER_BIT(CLKS_PER_BIT)) u_uart (
        .clk(clk),
        .rst_n(u_rst_n),
        .rx(uart_rx),
        .tx(uart_tx),
        .s_tdata(u_tdata),
        .s_tvalid(u_tvalid),
        .s_tlast(u_tlast),
        .s_tready(s_axis_tready_core),
        .n_new_q(u_nnew),
        .transaction_idle(uart_idle),
        .m_tdata(m_axis_tdata),
        .m_tvalid(m_axis_tvalid),
        .m_tlast(m_axis_tlast),
        .m_tready(u_tready_m)
    );

    chip_core u_core (
        .clk(clk),
        .rst_n(rst_n),
        .s_axis_tdata(uart_sel ? u_tdata : s_axis_tdata),
        .s_axis_tvalid(uart_sel ? u_tvalid : s_axis_tvalid),
        .s_axis_tlast(uart_sel ? u_tlast : s_axis_tlast),
        .s_axis_tready(s_axis_tready_core),
        .n_new(uart_sel ? u_nnew : n_new),
        .m_axis_tdata(m_axis_tdata),
        .m_axis_tvalid(m_axis_tvalid),
        .m_axis_tlast(m_axis_tlast),
        .m_axis_tready(uart_sel ? u_tready_m : m_axis_tready),
        .done(done),
        .core_exclusive_sel(),
        .core_output_stall(),
        .core_division_active(),
        .dbg_ph(dbg_ph),
        .dbg_stage(dbg_stage),
        .dbg_pos(dbg_pos),
        .dbg_cyc(dbg_cyc)
    );
    assign s_axis_tready = uart_sel ? 1'b0 : s_axis_tready_core;
endmodule
`default_nettype wire
