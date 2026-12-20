// UART frame <-> AXI-stream. One byte is 1 start, 8 data LSB-first, 1 stop.
// CLKS_PER_BIT must be at least 4. The host frame is
//   0xA5, n_new, n_prompt, token[0] .. token[n_prompt-1]
// and every logit beat comes back as four little-endian bytes.
// chip_core asserts m_axis_tlast on the last lane (31) of each logit vector.
// The bridge counts prompt + n_new vectors, then returns to W_A5 for the next frame.
`default_nettype none
module uart_axis #(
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
    localparam int CPB = CLKS_PER_BIT;
    localparam int HLF = CLKS_PER_BIT / 2;

    logic [7:0] rx_data;
    logic rx_valid;
    logic [15:0] rx_cnt;
    logic [2:0] rx_bit;
    logic [7:0] rx_sh;
    typedef enum logic [1:0] {R_IDLE, R_START, R_DATA, R_STOP} rx_st_e;
    rx_st_e rx_st;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rx_st <= R_IDLE;
            rx_valid <= 1'b0;
            rx_cnt <= '0;
            rx_bit <= '0;
            rx_data <= '0;
            rx_sh <= '0;
        end else begin
            rx_valid <= 1'b0;
            case (rx_st)
                R_IDLE: if (!rx) begin
                    rx_st <= R_START;
                    rx_cnt <= '0;
                end
                R_START: if (rx_cnt == HLF - 1) begin
                    rx_cnt <= '0;
                    rx_bit <= '0;
                    if (!rx) rx_st <= R_DATA;
                    else rx_st <= R_IDLE;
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
                    rx_st <= R_IDLE;
                    rx_cnt <= '0;
                end else rx_cnt <= rx_cnt + 16'd1;
                default: rx_st <= R_IDLE;
            endcase
        end
    end

    logic [7:0] tx_data_r;
    logic tx_send, tx_ready, tx_busy;
    logic [15:0] tx_cnt;
    logic [2:0] tx_bit;
    logic [7:0] tx_sh;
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
        end else begin
            case (tx_st)
                T_IDLE: if (tx_send) begin
                    tx_sh <= tx_data_r;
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
                end else tx_cnt <= tx_cnt + 16'd1;
                default: tx_st <= T_IDLE;
            endcase
        end
    end
    assign tx_ready = (tx_st == T_IDLE) && !tx_send;

    typedef enum logic [3:0] {
        W_A5, W_NN, W_NP, W_TOK, W_ACK, W_LOG, W_TX0, W_TX1, W_TX2
    } w_e;
    w_e wst;

    assign transaction_idle = (wst == W_A5) && (rx_st == R_IDLE) && !tx_busy;
    logic [7:0] n_left;
    logic [7:0] n_prompt_q;
    logic [8:0] n_out_vecs;
    logic [1:0] which;
    logic signed [31:0] word;
    logic saw_fall;
    logic vec_tlast;

    function automatic [7:0] byte_at(input logic [1:0] n, input logic signed [31:0] w);
        case (n)
            2'd0: byte_at = w[7:0];
            2'd1: byte_at = w[15:8];
            2'd2: byte_at = w[23:16];
            default: byte_at = w[31:24];
        endcase
    endfunction

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wst <= W_A5;
            s_tdata <= '0;
            s_tvalid <= 1'b0;
            s_tlast <= 1'b0;
            n_new_q <= '0;
            n_prompt_q <= '0;
            n_left <= '0;
            n_out_vecs <= '0;
            m_tready <= 1'b0;
            tx_send <= 1'b0;
            tx_data_r <= '0;
            which <= '0;
            word <= '0;
            saw_fall <= 1'b0;
            vec_tlast <= 1'b0;
        end else begin
            tx_send <= 1'b0;
            case (wst)
                W_A5: if (rx_valid && rx_data == 8'hA5) wst <= W_NN;
                W_NN: if (rx_valid) begin
                    n_new_q <= rx_data;
                    wst <= W_NP;
                end
                W_NP: if (rx_valid) begin
                    n_prompt_q <= rx_data;
                    n_left <= rx_data;
                    wst <= W_TOK;
                end
                W_TOK: if (rx_valid) begin
                    s_tdata <= rx_data;
                    s_tvalid <= 1'b1;
                    s_tlast <= (n_left == 8'd1);
                    wst <= W_ACK;
                end
                W_ACK: if (s_tvalid && s_tready) begin
                    s_tvalid <= 1'b0;
                    if (s_tlast) begin
                        n_out_vecs <= {1'b0, n_prompt_q} + {1'b0, n_new_q};
                        m_tready <= 1'b1;
                        wst <= W_LOG;
                    end else begin
                        n_left <= n_left - 8'd1;
                        wst <= W_TOK;
                    end
                end
                W_LOG: begin
                    m_tready <= 1'b1;
                    if (m_tvalid && m_tready) begin
                        word <= m_tdata;
                        vec_tlast <= m_tlast;
                        m_tready <= 1'b0;
                        which <= '0;
                        wst <= W_TX0;
                    end
                end
                W_TX0: begin
                    tx_data_r <= byte_at(which, word);
                    if (tx_ready) begin
                        tx_send <= 1'b1;
                        saw_fall <= 1'b0;
                        wst <= W_TX1;
                    end
                end
                W_TX1: begin
                    if (tx_busy) saw_fall <= 1'b1;
                    if (saw_fall && tx_ready) wst <= W_TX2;
                end
                W_TX2: begin
                    if (which == 2'd3) begin
                        if (vec_tlast) begin
                            if (n_out_vecs <= 9'd1) begin
                                n_out_vecs <= '0;
                                m_tready <= 1'b0;
                                wst <= W_A5;
                            end else begin
                                n_out_vecs <= n_out_vecs - 9'd1;
                                m_tready <= 1'b1;
                                wst <= W_LOG;
                            end
                        end else begin
                            m_tready <= 1'b1;
                            wst <= W_LOG;
                        end
                    end else begin
                        which <= which + 2'd1;
                        wst <= W_TX0;
                    end
                end
                default: wst <= W_A5;
            endcase
        end
    end
endmodule
`default_nettype wire