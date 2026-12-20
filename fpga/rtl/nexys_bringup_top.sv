// Nexys Video D1 smoke shell: clock/reset, NEXY\\n bootstrap, heartbeat, UART echo (S0 §11.4).
`default_nettype none
module nexys_bringup_top #(
    parameter logic [31:0] BUILD_ID = 32'h2026_1213,
    parameter int COHORT = 0
)(
    input  wire board_clk,
    input  wire rst,
    input  wire uart_rx,
    output reg  uart_tx,
    output wire [15:0] led
);
    wire core_clk;
    wire locked;
    wire [15:0] cpb;
    wire core_rst_n;

    nexys_clk_shell #(.COHORT(COHORT)) u_clk (
        .board_clk(board_clk),
        .rst(rst),
        .core_clk(core_clk),
        .locked(locked),
        .clks_per_bit(cpb)
    );
    nexys_reset_ctrl u_rst (
        .core_clk(core_clk),
        .board_rst(rst),
        .locked(locked),
        .core_rst_n(core_rst_n)
    );

    wire [15:0] cpb_uart;
    assign cpb_uart = cpb;
    localparam logic [7:0] BOOT [0:4] = '{8'h4e, 8'h45, 8'h58, 8'h59, 8'h0a};

    logic [25:0] hb;
    always_ff @(posedge core_clk or negedge core_rst_n) begin
        if (!core_rst_n)
            hb <= '0;
        else
            hb <= hb + 26'd1;
    end
    assign led[0] = hb[24];
    assign led[1] = locked;
    assign led[7:2] = BUILD_ID[5:0] ^ BUILD_ID[11:6];

    logic [15:0] tx_cnt, rx_cnt;
    logic [2:0] tx_bit, rx_bit;
    logic [7:0] tx_sh, rx_sh;
    logic tx_busy, rx_valid;
    logic [7:0] rx_data;
    logic [2:0] boot_i;
    logic echo_armed;

    typedef enum logic [1:0] {TX_IDLE, TX_START, TX_DATA, TX_STOP} txst_e;
    txst_e txst;

    always_ff @(posedge core_clk or negedge core_rst_n) begin
        if (!core_rst_n) begin
            uart_tx <= 1'b1;
            txst <= TX_IDLE;
            tx_cnt <= '0;
            tx_bit <= '0;
            tx_busy <= 1'b0;
            boot_i <= '0;
            echo_armed <= 1'b0;
        end else begin
            case (txst)
                TX_IDLE: if (!tx_busy && core_rst_n) begin
                    if (boot_i < 3'd5) begin
                        tx_sh <= BOOT[boot_i];
                        boot_i <= boot_i + 3'd1;
                        uart_tx <= 1'b0;
                        tx_cnt <= '0;
                        tx_bit <= '0;
                        txst <= TX_START;
                        tx_busy <= 1'b1;
                    end
                end
                TX_START: if (tx_cnt == cpb_uart - 16'd1) begin
                    tx_cnt <= '0;
                    uart_tx <= tx_sh[0];
                    txst <= TX_DATA;
                end else tx_cnt <= tx_cnt + 16'd1;
                TX_DATA: if (tx_cnt == cpb_uart - 16'd1) begin
                    tx_cnt <= '0;
                    if (tx_bit == 3'd7) begin
                        uart_tx <= 1'b1;
                        txst <= TX_STOP;
                    end else begin
                        tx_bit <= tx_bit + 3'd1;
                        uart_tx <= tx_sh[tx_bit + 3'd1];
                    end
                end else tx_cnt <= tx_cnt + 16'd1;
                TX_STOP: if (tx_cnt == cpb_uart - 16'd1) begin
                    txst <= TX_IDLE;
                    tx_busy <= 1'b0;
                    uart_tx <= 1'b1;
                    tx_cnt <= '0;
                end else tx_cnt <= tx_cnt + 16'd1;
                default: txst <= TX_IDLE;
            endcase
            if (rx_valid && rx_data == 8'hE0) echo_armed <= 1'b1;
            if (rx_valid && echo_armed && rx_data != 8'hE1 && txst == TX_IDLE && !tx_busy) begin
                tx_sh <= rx_data;
                uart_tx <= 1'b0;
                txst <= TX_START;
                tx_busy <= 1'b1;
                tx_cnt <= '0;
                tx_bit <= '0;
            end
            if (rx_valid && rx_data == 8'hE1) echo_armed <= 1'b0;
        end
    end

    logic rx_sync1, rx_sync2;
    always_ff @(posedge core_clk or negedge core_rst_n) begin
        if (!core_rst_n) begin
            rx_sync1 <= 1'b1;
            rx_sync2 <= 1'b1;
        end else begin
            rx_sync1 <= uart_rx;
            rx_sync2 <= rx_sync1;
        end
    end

    typedef enum logic [1:0] {RX_IDLE, RX_START, RX_DATA, RX_STOP} rxst_e;
    rxst_e rxst;
    always_ff @(posedge core_clk or negedge core_rst_n) begin
        if (!core_rst_n) begin
            rxst <= RX_IDLE;
            rx_cnt <= '0;
            rx_bit <= '0;
            rx_valid <= 1'b0;
            rx_data <= '0;
        end else begin
            rx_valid <= 1'b0;
            case (rxst)
                RX_IDLE: if (!rx_sync2) begin
                    rxst <= RX_START;
                    rx_cnt <= '0;
                end
                RX_START: if (rx_cnt == (cpb_uart >> 1) - 16'd1) begin
                    rx_cnt <= '0;
                    rx_bit <= '0;
                    rxst <= RX_DATA;
                end else rx_cnt <= rx_cnt + 16'd1;
                RX_DATA: if (rx_cnt == cpb_uart - 16'd1) begin
                    rx_cnt <= '0;
                    rx_sh <= {rx_sync2, rx_sh[7:1]};
                    if (rx_bit == 3'd7) rxst <= RX_STOP;
                    else rx_bit <= rx_bit + 3'd1;
                end else rx_cnt <= rx_cnt + 16'd1;
                RX_STOP: if (rx_cnt == cpb_uart - 16'd1) begin
                    rx_data <= rx_sh;
                    rx_valid <= 1'b1;
                    rxst <= RX_IDLE;
                    rx_cnt <= '0;
                end else rx_cnt <= rx_cnt + 16'd1;
                default: rxst <= RX_IDLE;
            endcase
        end
    end
endmodule
`default_nettype wire