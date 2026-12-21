`default_nettype none
module protocol_v2_chip_tb #(
    parameter int CLKS_PER_BIT = 4
)(
    input  wire clk,
    input  wire rst_n,
    input  wire uart_rx,
    output wire uart_tx,
    output wire sim_uart_tx_valid,
    output wire [7:0] sim_uart_tx_data,
    output wire [11:0] sim_tap_count
);
    wire [11:0] sim_uart_tap_count;
    wire [3:0] core_exclusive_sel;
    wire core_output_stall;
    wire core_division_active;
    assign sim_tap_count = sim_uart_tap_count;
    wire [7:0] u_tdata, u_nnew;
    wire u_tvalid, u_tlast, u_tready;
    wire signed [31:0] m_tdata;
    wire m_tvalid, m_tlast, m_tready;

    taalas_protocol_v2 #(
        .CLKS_PER_BIT(CLKS_PER_BIT),
        .BUILD_ID(32'h2026_1213),
        .CLOCK_COHORT(8'd0),
        .BYTE_TIMEOUT_CYCLES(500_000),
        .SIM_TX_TAP(1'b0)
    ) u_proto (
        .clk(clk),
        .rst_n(rst_n),
        .uart_rx(uart_rx),
        .uart_tx(uart_tx),
        .s_axis_tdata(u_tdata),
        .s_axis_tvalid(u_tvalid),
        .s_axis_tlast(u_tlast),
        .s_axis_tready(u_tready),
        .n_new_q(u_nnew),
        .m_axis_tdata(m_tdata),
        .m_axis_tvalid(m_tvalid),
        .m_axis_tlast(m_tlast),
        .m_axis_tready(m_tready),
        .core_exclusive_sel(core_exclusive_sel),
        .output_stall(core_output_stall),
        .division_active(core_division_active),
        .sim_uart_tx_valid(sim_uart_tx_valid),
        .sim_uart_tx_data(sim_uart_tx_data),
        .sim_uart_tap_count(sim_uart_tap_count)
    );

    chip_core u_core (
        .clk(clk),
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
        .core_exclusive_sel(core_exclusive_sel),
        .core_output_stall(core_output_stall),
        .core_division_active(core_division_active),
        .dbg_ph(),
        .dbg_stage(),
        .dbg_pos(),
        .dbg_cyc()
    );
endmodule
`default_nettype wire