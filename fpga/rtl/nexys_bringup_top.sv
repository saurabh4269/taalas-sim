// Minimal Nexys Video bring-up before full chip P&R: heartbeat LED + UART echo shell.
// 25 MHz core from 100 MHz / 4. After reset, transmits ASCII N,E,X,Y,\\n once.
// Host may send 0xE0 ... 0xE1 to echo bytes (FTDI USB-UART on A16/A17).
`default_nettype none
module nexys_bringup_top #(
    parameter logic [31:0] ROM_SIG = 32'h0000_0000
)(
    input  wire board_clk,
    input  wire rst,
    input  wire uart_rx,
    output reg  uart_tx,
    output wire [15:0] led
);
    wire core_clk;
    wire rst_n = ~rst;
    board_clk_div u_div (.board_clk(board_clk), .rst(rst), .core_clk(core_clk));

    localparam int CPB = 217;
    localparam logic [7:0] BOOT [0:4] = '{8'h4e, 8'h45, 8'h58, 8'h59, 8'h0a};

    logic [25:0] hb;
    always_ff @(posedge core_clk or negedge rst_n) begin
        if (!rst_n)
            hb <= '0;
        else
            hb <= hb + 26'd1;
    end
    assign led[0] = hb[24];
    assign led[15:1] = ROM_SIG[14:0] ^ ROM_SIG[30:16];

    logic [15:0] tx_cnt, rx_cnt;
    logic [2:0] tx_bit, rx_bit;
    logic [7:0] tx_sh, rx_sh;
    logic tx_busy, rx_valid;
    logic [7:0] rx_data;
    logic [2:0] boot_i;
    logic echo_armed;

    typedef enum logic [1:0] {TX_IDLE, TX_START, TX_DATA, TX_STOP} txst_e;
    txst_e txst;

    always_ff @(posedge core_clk or negedge rst_n) begin
        if (!rst_n) begin
            uart_tx <= 1'b1;
            txst <= TX_IDLE;
            tx_cnt <= '0;
            tx_bit <= '0;
            tx_busy <= 1'b0;
            boot_i <= '0;
            echo_armed <= 1'b0;
        end else begin
            case (txst)
                TX_IDLE: if (!tx_busy) begin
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
                TX_START: if (tx_cnt == CPB - 1) begin
                    tx_cnt <= '0;
                    uart_tx <= tx_sh[0];
                    txst <= TX_DATA;
                end else tx_cnt <= tx_cnt + 16'd1;
                TX_DATA: if (tx_cnt == CPB - 1) begin
                    tx_cnt <= '0;
                    if (tx_bit == 3'd7) begin
                        uart_tx <= 1'b1;
                        txst <= TX_STOP;
                    end else begin
                        tx_bit <= tx_bit + 3'd1;
                        uart_tx <= tx_sh[tx_bit + 3'd1];
                    end
                end else tx_cnt <= tx_cnt + 16'd1;
                TX_STOP: if (tx_cnt == CPB - 1) begin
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

    typedef enum logic [1:0] {RX_IDLE, RX_START, RX_DATA, RX_STOP} rxst_e;
    rxst_e rxst;
    always_ff @(posedge core_clk or negedge rst_n) begin
        if (!rst_n) begin
            rxst <= RX_IDLE;
            rx_cnt <= '0;
            rx_bit <= '0;
            rx_valid <= 1'b0;
            rx_data <= '0;
        end else begin
            rx_valid <= 1'b0;
            case (rxst)
                RX_IDLE: if (!uart_rx) begin
                    rxst <= RX_START;
                    rx_cnt <= '0;
                end
                RX_START: if (rx_cnt == CPB / 2 - 1) begin
                    rx_cnt <= '0;
                    rx_bit <= '0;
                    rxst <= RX_DATA;
                end else rx_cnt <= rx_cnt + 16'd1;
                RX_DATA: if (rx_cnt == CPB - 1) begin
                    rx_cnt <= '0;
                    rx_sh <= {uart_rx, rx_sh[7:1]};
                    if (rx_bit == 3'd7) rxst <= RX_STOP;
                    else rx_bit <= rx_bit + 3'd1;
                end else rx_cnt <= rx_cnt + 16'd1;
                RX_STOP: if (rx_cnt == CPB - 1) begin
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