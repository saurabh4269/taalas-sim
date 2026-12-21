// Nexys Video integrated top: S0 clock shell + protocol v2 or legacy A5 UART (parameter).
`default_nettype none
module chip_top_nexys_video #(
    parameter int COHORT = 0,
    parameter bit USE_PROTOCOL_V2 = 1'b1,
    parameter logic [31:0] BUILD_ID = 32'h2026_1213,
    parameter int CLKS_PER_BIT = 217
)(
    input  wire board_clk,
    input  wire cpu_resetn,
    input  wire uart_rx,
    output wire uart_tx
);
    wire board_rst = ~cpu_resetn;
    wire core_clk;
    wire locked;
    wire [15:0] cpb_shell;
    wire core_rst_n;
    localparam int UART_CPB =
        (COHORT == 0) ? 217 :
        (COHORT == 1) ? 174 :
        109;

    nexys_clk_shell #(.COHORT(COHORT)) u_clk (
        .board_clk(board_clk),
        .rst(board_rst),
        .core_clk(core_clk),
        .locked(locked),
        .clks_per_bit(cpb_shell)
    );
    nexys_reset_ctrl u_rst (
        .core_clk(core_clk),
        .board_rst(board_rst),
        .locked(locked),
        .core_rst_n(core_rst_n)
    );

    wire [7:0] u_tdata, u_nnew;
    wire u_tvalid, u_tlast, u_tready;
    wire signed [31:0] m_tdata;
    wire m_tvalid, m_tlast, m_tready;
    wire sim_uart_tx_valid;
    wire [7:0] sim_uart_tx_data;
    wire [11:0] sim_uart_tap_count;
    wire [3:0] core_exclusive_sel;
    wire core_output_stall;
    wire core_division_active;

    if (USE_PROTOCOL_V2) begin : gen_v2
        taalas_protocol_v2 #(
            .CLKS_PER_BIT(UART_CPB),
            .BUILD_ID(BUILD_ID),
            .CLOCK_COHORT(COHORT[7:0]),
            .BYTE_TIMEOUT_CYCLES(500_000)
        ) u_proto (
            .clk(core_clk),
            .rst_n(core_rst_n),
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
    end else begin : gen_legacy
        uart_axis_rearm #(.CLKS_PER_BIT(CLKS_PER_BIT)) u_uart (
            .clk(core_clk),
            .rst_n(core_rst_n),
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
    end

    chip_core u_core (
        .clk(core_clk),
        .rst_n(core_rst_n),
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

    // Silence unused shell divisor read when using UART_CPB localparam (cohort table matches clks_per_bit).
    logic _cpb_unused;
    assign _cpb_unused = |cpb_shell;
endmodule
`default_nettype wire