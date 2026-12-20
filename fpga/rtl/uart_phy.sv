// UART 8N1 byte PHY with metastability sync, stop-bit check and optional idle timeout.
`default_nettype none
module uart_phy #(
    parameter int CLKS_PER_BIT = 217,
    parameter int BYTE_TIMEOUT_CYCLES = 500_000, // ~20 ms at 25 MHz (projected)
    parameter bit SIM_TX_TAP = 1'b0
)(
    input  logic clk,
    input  logic rst_n,
    input  logic rx_async,
    output logic tx,
    output logic [7:0] rx_data,
    output logic rx_valid,
    output logic framing_error,
    output logic timeout_pulse,
    input  logic [7:0] tx_data,
    input  logic tx_send,
    output logic tx_busy,
    output logic sim_tx_valid,
    output logic [7:0] sim_tx_data,
    output logic [11:0] sim_tap_count
);
    logic [7:0] sim_tap_mem [0:4095];
    logic [11:0] sim_tap_w;
    assign sim_tap_count = sim_tap_w;
    localparam int CPB = CLKS_PER_BIT;
    localparam int HLF = CLKS_PER_BIT / 2;

    logic rx_sync1, rx_sync2;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rx_sync1 <= 1'b1;
            rx_sync2 <= 1'b1;
        end else begin
            rx_sync1 <= rx_async;
            rx_sync2 <= rx_sync1;
        end
    end
    wire rx = rx_sync2;

    logic [15:0] rx_cnt;
    logic [2:0] rx_bit;
    logic [7:0] rx_sh;
    logic frame_err_r;
    typedef enum logic [1:0] {R_IDLE, R_START, R_DATA, R_STOP} rx_st_e;
    rx_st_e rx_st;

    logic [31:0] idle_cnt;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            idle_cnt <= '0;
            timeout_pulse <= 1'b0;
        end else begin
            timeout_pulse <= 1'b0;
            if (rx_st == R_IDLE) begin
                if (idle_cnt >= BYTE_TIMEOUT_CYCLES) begin
                    timeout_pulse <= 1'b1;
                    idle_cnt <= '0;
                end else
                    idle_cnt <= idle_cnt + 32'd1;
            end else
                idle_cnt <= '0;
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rx_st <= R_IDLE;
            rx_valid <= 1'b0;
            rx_cnt <= '0;
            rx_bit <= '0;
            rx_data <= '0;
            rx_sh <= '0;
            frame_err_r <= 1'b0;
            framing_error <= 1'b0;
        end else begin
            rx_valid <= 1'b0;
            framing_error <= 1'b0;
            case (rx_st)
                R_IDLE: if (!rx) begin
                    rx_st <= R_START;
                    rx_cnt <= '0;
                    frame_err_r <= 1'b0;
                end
                R_START: if (rx_cnt == HLF - 1) begin
                    rx_cnt <= '0;
                    rx_bit <= '0;
                    rx_st <= rx ? R_IDLE : R_DATA;
                end else rx_cnt <= rx_cnt + 16'd1;
                R_DATA: if (rx_cnt == CPB - 1) begin
                    rx_cnt <= '0;
                    rx_sh <= {rx, rx_sh[7:1]};
                    if (rx_bit == 3'd7) rx_st <= R_STOP;
                    else rx_bit <= rx_bit + 3'd1;
                end else rx_cnt <= rx_cnt + 16'd1;
                R_STOP: if (rx_cnt == CPB - 1) begin
                    rx_data <= rx_sh;
                    rx_valid <= 1'b1;
                    framing_error <= frame_err_r | rx;
                    rx_st <= R_IDLE;
                end else rx_cnt <= rx_cnt + 16'd1;
                default: rx_st <= R_IDLE;
            endcase
        end
    end

    logic [15:0] tx_cnt;
    logic [2:0] tx_bit;
    logic [7:0] tx_sh;
    logic tx_arm;
    typedef enum logic [1:0] {T_IDLE, T_START, T_DATA, T_STOP} tx_st_e;
    tx_st_e tx_st;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            tx_st <= T_IDLE;
            tx <= 1'b1;
            tx_cnt <= '0;
            tx_bit <= '0;
            tx_sh <= '0;
            tx_busy <= 1'b0;
            tx_arm <= 1'b0;
            sim_tx_valid <= 1'b0;
            sim_tx_data <= '0;
            sim_tap_w <= '0;
        end else begin
            sim_tx_valid <= 1'b0;
            if (tx_send && tx_st == T_IDLE && !tx_busy)
                tx_arm <= 1'b1;
            case (tx_st)
                T_IDLE: if (tx_arm) begin
                    tx_sh <= tx_data;
                    if (SIM_TX_TAP) begin
                        sim_tap_mem[sim_tap_w] <= tx_data;
                        sim_tap_w <= sim_tap_w + 12'd1;
                    end
                    tx_arm <= 1'b0;
                    tx <= 1'b0;
                    tx_cnt <= '0;
                    tx_st <= T_START;
                    tx_busy <= 1'b1;
                end else tx <= 1'b1;
                T_START: if (tx_cnt == CPB - 1) begin
                    tx_cnt <= '0;
                    tx_bit <= '0;
                    tx <= tx_sh[0];
                    tx_st <= T_DATA;
                end else tx_cnt <= tx_cnt + 16'd1;
                T_DATA: if (tx_cnt == CPB - 1) begin
                    tx_cnt <= '0;
                    if (tx_bit == 3'd7) begin
                        tx <= 1'b1;
                        tx_st <= T_STOP;
                    end else begin
                        tx_bit <= tx_bit + 3'd1;
                        tx <= tx_sh[tx_bit + 3'd1];
                    end
                end else tx_cnt <= tx_cnt + 16'd1;
                T_STOP: if (tx_cnt == CPB - 1) begin
                    tx_st <= T_IDLE;
                    tx_busy <= 1'b0;
                    tx <= 1'b1;
                    tx_cnt <= '0;
                    if (SIM_TX_TAP) begin
                        sim_tx_data <= tx_sh;
                        sim_tx_valid <= 1'b1;
                    end
                end else tx_cnt <= tx_cnt + 16'd1;
                default: tx_st <= T_IDLE;
            endcase
        end
    end
endmodule
`default_nettype wire