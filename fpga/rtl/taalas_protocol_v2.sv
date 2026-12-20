// Taalas UART protocol v2 (S0 §11.6). Inference modes stream core AXI after full validation.
`default_nettype none
module taalas_protocol_v2 #(
    parameter int CLKS_PER_BIT = 217,
    parameter logic [31:0] BUILD_ID = 32'h2026_1213,
    parameter logic [7:0] CLOCK_COHORT = 8'd0,
    parameter int BYTE_TIMEOUT_CYCLES = 500_000
)(
    input  logic clk,
    input  logic rst_n,
    input  logic uart_rx,
    output logic uart_tx,
    output logic [7:0] s_axis_tdata,
    output logic s_axis_tvalid,
    output logic s_axis_tlast,
    input  logic s_axis_tready,
    output logic [7:0] n_new_q,
    input  logic signed [31:0] m_axis_tdata,
    input  logic m_axis_tvalid,
    input  logic m_axis_tlast,
    output logic m_axis_tready,
    input  logic [3:0] core_exclusive_sel,
    input  logic output_stall,
    input  logic division_active
);
    localparam logic [7:0] REQ_MAGIC = 8'hA6;
    localparam logic [7:0] RSP_MAGIC = 8'h5A;
    localparam logic [7:0] PROTO_VER = 8'd2;
    localparam logic [7:0] MODE_VERIFY = 8'd0;
    localparam logic [7:0] MODE_BENCH = 8'd1;
    localparam logic [7:0] MODE_STATUS = 8'd2;

    logic [7:0] rx_byte;
    logic rx_valid;
    logic frame_err;
    logic byte_timeout;
    logic tx_busy;
    logic [7:0] tx_byte;
    logic tx_send;

    uart_phy #(.CLKS_PER_BIT(CLKS_PER_BIT), .BYTE_TIMEOUT_CYCLES(BYTE_TIMEOUT_CYCLES)) u_phy (
        .clk(clk), .rst_n(rst_n), .rx_async(uart_rx), .tx(uart_tx),
        .rx_data(rx_byte), .rx_valid(rx_valid), .framing_error(frame_err),
        .timeout_pulse(byte_timeout), .tx_data(tx_byte), .tx_send(tx_send), .tx_busy(tx_busy)
    );

    logic crc_init, crc_en;
    logic [7:0] crc_byte;
    logic [31:0] crc_running, crc_expected;
    always_comb crc_expected = ~crc_running;

    logic [31:0] crc_step_c;
    logic [7:0] crc_step_b;
    logic crc_step_lsb;
    integer crc_i;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            crc_running <= 32'hFFFF_FFFF;
        else if (crc_init)
            crc_running <= 32'hFFFF_FFFF;
        else if (crc_en) begin
            crc_step_c = crc_running;
            crc_step_b = crc_byte;
            for (crc_i = 0; crc_i < 8; crc_i = crc_i + 1) begin
                crc_step_lsb = crc_step_c[0] ^ crc_step_b[crc_i];
                crc_step_c = {1'b0, crc_step_c[31:1]};
                if (crc_step_lsb)
                    crc_step_c = crc_step_c ^ 32'hEDB8_8320;
            end
            crc_running <= crc_step_c;
        end
    end

    logic counting_en;
    logic [3:0] exclusive_sel;
    logic pulse_uart_rx, pulse_uart_tx, pulse_frame, pulse_proto;

    always_comb begin
        exclusive_sel = 4'd13;
        if (output_stall)
            exclusive_sel = 4'd12;
        else if (division_active)
            exclusive_sel = 4'd8;
        else if (core_exclusive_sel != 4'd0)
            exclusive_sel = core_exclusive_sel;
        else if (s_axis_tvalid && s_axis_tready)
            exclusive_sel = 4'd0;
        else if (m_axis_tvalid && !m_axis_tready)
            exclusive_sel = 4'd12;
        else if (m_axis_tvalid || tx_busy)
            exclusive_sel = 4'd11;
    end

    taalas_counters u_cnt (
        .clk(clk), .rst_n(rst_n), .counting_en(counting_en), .exclusive_sel(exclusive_sel),
        .inc_accepted_prompt(1'b0), .inc_processed_position(1'b0), .inc_generated_char(1'b0),
        .inc_uart_rx(pulse_uart_rx), .inc_uart_tx(pulse_uart_tx),
        .inc_framing_err(pulse_frame), .inc_protocol_err(pulse_proto), .inc_digested_logit(1'b0),
        .schema_version_out(),
        .total_core_cycles(), .input_cycles(), .embedding_cycles(), .norm_cycles(), .quant_cycles(),
        .projection_issue_cycles(), .projection_other_cycles(), .writeback_cycles(),
        .attention_kv_cycles(), .division_cycles(), .mlp_residual_cycles(), .head_cycles(),
        .output_service_cycles(), .output_stall_cycles(), .other_cycles(),
        .accepted_prompt_positions(), .processed_positions(), .generated_characters(),
        .uart_rx_bytes(), .uart_tx_bytes(), .framing_errors(), .protocol_errors(),
        .digested_logits(), .overflow_any()
    );

    typedef enum logic [3:0] {
        P_IDLE, P_VER, P_MODE, P_RID, P_NP, P_NN, P_PROMPT, P_CRC, P_GO, P_SEND, P_FEED, P_RECV, P_DONE
    } pst_e;
    pst_e pst;

    logic [2:0] sub;
    logic [7:0] mode_b, np_b, nn_b;
    logic [31:0] req_id_b, rx_crc_b;
    logic [7:0] prompt [0:159];
    logic [7:0] tok_idx;
    logic busy;
    logic [31:0] req_id_hold;
    logic [7:0] mode_hold;
    logic [15:0] vec_rem;
    logic [7:0] err_code;
    logic [31:0] bench_crc;
    logic [7:0] tx_q [0:511];
    logic [9:0] tx_len, tx_pos;
    logic [9:0] status_tx_len;
    logic [31:0] rx_crc_tmp;

    function automatic logic [31:0] bench_update(input logic [31:0] c, input logic signed [31:0] word);
        logic [31:0] x;
        logic [7:0] bs [0:3];
        logic lsb;
        integer k;
        integer i;
        x = c;
        bs[0] = word[7:0];
        bs[1] = word[15:8];
        bs[2] = word[23:16];
        bs[3] = word[31:24];
        for (k = 0; k < 4; k = k + 1)
            for (i = 0; i < 8; i = i + 1) begin
                lsb = x[0] ^ bs[k][i];
                x = {1'b0, x[31:1]};
                if (lsb)
                    x = x ^ 32'hEDB8_8320;
            end
        bench_update = x;
    endfunction

    task automatic queue_status_response(output logic [9:0] out_len);
        logic [9:0] n;
        logic [31:0] fcrc;
        logic [31:0] c;
        logic [7:0] b;
        logic lsb;
        integer i;
        integer j;
        n = '0;
        tx_q[n] = RSP_MAGIC;
        n = n + 10'd1;
        tx_q[n] = PROTO_VER;
        n = n + 10'd1;
        tx_q[n] = 8'd6;
        n = n + 10'd1;
        tx_q[n] = req_id_hold[7:0];
        n = n + 10'd1;
        tx_q[n] = req_id_hold[15:8];
        n = n + 10'd1;
        tx_q[n] = req_id_hold[23:16];
        n = n + 10'd1;
        tx_q[n] = req_id_hold[31:24];
        n = n + 10'd1;
        tx_q[n] = 8'd7;
        n = n + 10'd1;
        tx_q[n] = 8'd0;
        n = n + 10'd1;
        tx_q[n] = BUILD_ID[7:0];
        n = n + 10'd1;
        tx_q[n] = BUILD_ID[15:8];
        n = n + 10'd1;
        tx_q[n] = BUILD_ID[23:16];
        n = n + 10'd1;
        tx_q[n] = BUILD_ID[31:24];
        n = n + 10'd1;
        tx_q[n] = PROTO_VER;
        n = n + 10'd1;
        tx_q[n] = CLOCK_COHORT;
        n = n + 10'd1;
        tx_q[n] = CLKS_PER_BIT[7:0];
        n = n + 10'd1;
        tx_q[n] = CLKS_PER_BIT[15:8];
        n = n + 10'd1;
        fcrc = 32'hFFFF_FFFF;
        for (i = 1; i < 32; i = i + 1) begin
            if (i < n) begin
                c = fcrc;
                b = tx_q[i];
                for (j = 0; j < 8; j = j + 1) begin
                    lsb = c[0] ^ b[j];
                    c = {1'b0, c[31:1]};
                    if (lsb)
                        c = c ^ 32'hEDB8_8320;
                end
                fcrc = c;
            end
        end
        fcrc = ~fcrc;
        tx_q[n] = fcrc[7:0];
        n = n + 10'd1;
        tx_q[n] = fcrc[15:8];
        n = n + 10'd1;
        tx_q[n] = fcrc[23:16];
        n = n + 10'd1;
        tx_q[n] = fcrc[31:24];
        n = n + 10'd1;
        out_len = n;
    endtask

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pst <= P_IDLE;
            busy <= 1'b0;
            counting_en <= 1'b0;
            s_axis_tvalid <= 1'b0;
            s_axis_tlast <= 1'b0;
            s_axis_tdata <= '0;
            m_axis_tready <= 1'b0;
            n_new_q <= '0;
            tx_send <= 1'b0;
            crc_init <= 1'b0;
            crc_en <= 1'b0;
            pulse_uart_rx <= 1'b0;
            pulse_uart_tx <= 1'b0;
            pulse_frame <= 1'b0;
            pulse_proto <= 1'b0;
            bench_crc <= 32'hFFFF_FFFF;
        end else begin
            tx_send <= 1'b0;
            crc_init <= 1'b0;
            crc_en <= 1'b0;
            pulse_uart_rx <= 1'b0;
            pulse_uart_tx <= 1'b0;
            pulse_frame <= 1'b0;
            pulse_proto <= 1'b0;

            if (rx_valid) begin
                pulse_uart_rx <= 1'b1;
                if (frame_err)
                    pulse_frame <= 1'b1;
            end

            if (byte_timeout && pst != P_IDLE) begin
                err_code <= 8'd7;
                pst <= P_DONE;
            end

            case (pst)
                P_IDLE: begin
                    counting_en <= 1'b0;
                    m_axis_tready <= 1'b0;
                    if (rx_valid && rx_byte == REQ_MAGIC) begin
                        if (busy) begin
                            err_code <= 8'd8;
                            pst <= P_DONE;
                        end else begin
                            crc_init <= 1'b1;
                            pst <= P_VER;
                        end
                    end
                end
                P_VER: if (rx_valid) begin
                    crc_byte <= rx_byte;
                    crc_en <= 1'b1;
                    if (rx_byte != PROTO_VER) begin
                        err_code <= 8'd1;
                        pst <= P_DONE;
                    end else
                        pst <= P_MODE;
                end
                P_MODE: if (rx_valid) begin
                    crc_byte <= rx_byte;
                    crc_en <= 1'b1;
                    mode_b <= rx_byte;
                    sub <= '0;
                    pst <= P_RID;
                end
                P_RID: if (rx_valid) begin
                    crc_byte <= rx_byte;
                    crc_en <= 1'b1;
                    case (sub)
                        3'd0: req_id_b[7:0] <= rx_byte;
                        3'd1: req_id_b[15:8] <= rx_byte;
                        3'd2: req_id_b[23:16] <= rx_byte;
                        default: req_id_b[31:24] <= rx_byte;
                    endcase
                    if (sub == 3'd3)
                        pst <= P_NP;
                    sub <= sub + 3'd1;
                end
                P_NP: if (rx_valid) begin
                    crc_byte <= rx_byte;
                    crc_en <= 1'b1;
                    np_b <= rx_byte;
                    pst <= P_NN;
                end
                P_NN: if (rx_valid) begin
                    crc_byte <= rx_byte;
                    crc_en <= 1'b1;
                    nn_b <= rx_byte;
                    if (mode_b == MODE_STATUS) begin
                        if (np_b != 0 || nn_b != 0) begin
                            err_code <= 8'd3;
                            pst <= P_DONE;
                        end else begin
                            sub <= '0;
                            pst <= P_CRC;
                        end
                    end else if (np_b == 0 ||
                        (({8'd0, np_b} + {8'd0, nn_b}) > 16'd160) ||
                        (np_b == 8'd0 && nn_b == 8'd0)) begin
                        err_code <= 8'd3;
                        pst <= P_DONE;
                    end else begin
                        tok_idx <= np_b;
                        sub <= '0;
                        pst <= (np_b == 0) ? P_CRC : P_PROMPT;
                    end
                end
                P_PROMPT: if (rx_valid) begin
                    crc_byte <= rx_byte;
                    crc_en <= 1'b1;
                    if (rx_byte >= 8'd32) begin
                        err_code <= 8'd4;
                        pst <= P_DONE;
                    end else begin
                        prompt[np_b - tok_idx] <= rx_byte;
                        if (tok_idx == 8'd1)
                            pst <= P_CRC;
                        else
                            tok_idx <= tok_idx - 8'd1;
                    end
                end
                P_CRC: if (rx_valid) begin
                    rx_crc_tmp = rx_crc_b;
                    case (sub)
                        3'd0: rx_crc_tmp[7:0] = rx_byte;
                        3'd1: rx_crc_tmp[15:8] = rx_byte;
                        3'd2: rx_crc_tmp[23:16] = rx_byte;
                        default: rx_crc_tmp[31:24] = rx_byte;
                    endcase
                    rx_crc_b <= rx_crc_tmp;
                    if (sub == 3'd3) begin
                        if (rx_crc_tmp != crc_expected) begin
                            err_code <= 8'd5;
                            pst <= P_DONE;
                        end else if (mode_b > MODE_STATUS) begin
                            err_code <= 8'd2;
                            pst <= P_DONE;
                        end else begin
                            req_id_hold <= req_id_b;
                            mode_hold <= mode_b;
                            pst <= P_GO;
                        end
                    end else
                        sub <= sub + 3'd1;
                end
                P_GO: begin
                    busy <= 1'b1;
                    if (mode_hold == MODE_STATUS) begin
                        queue_status_response(status_tx_len);
                        tx_len <= status_tx_len;
                        tx_pos <= '0;
                        pst <= P_SEND;
                    end else begin
                        n_new_q <= nn_b;
                        vec_rem <= {8'd0, np_b} + {8'd0, nn_b};
                        tok_idx <= np_b;
                        bench_crc <= 32'hFFFF_FFFF;
                        counting_en <= 1'b1;
                        pst <= P_FEED;
                    end
                end
                P_FEED: begin
                    s_axis_tdata <= prompt[np_b - tok_idx];
                    s_axis_tvalid <= 1'b1;
                    s_axis_tlast <= (tok_idx == 8'd1);
                    m_axis_tready <= 1'b0;
                    if (s_axis_tvalid && s_axis_tready) begin
                        if (tok_idx == 8'd1) begin
                            s_axis_tvalid <= 1'b0;
                            pst <= P_RECV;
                            m_axis_tready <= 1'b1;
                        end else
                            tok_idx <= tok_idx - 8'd1;
                    end
                end
                P_RECV: begin
                    m_axis_tready <= 1'b1;
                    if (m_axis_tvalid && m_axis_tready) begin
                        bench_crc <= bench_update(bench_crc, m_axis_tdata);
                        if (vec_rem <= 16'd1) begin
                            counting_en <= 1'b0;
                            busy <= 1'b0;
                            pst <= P_DONE;
                        end else
                            vec_rem <= vec_rem - 16'd1;
                    end
                end
                P_DONE: begin
                    queue_status_response(status_tx_len);
                    tx_len <= status_tx_len;
                    tx_pos <= '0;
                    pst <= P_SEND;
                end
                P_SEND: begin
                    if (!tx_busy && tx_pos < tx_len) begin
                        tx_byte <= tx_q[tx_pos];
                        tx_send <= 1'b1;
                        pulse_uart_tx <= 1'b1;
                        tx_pos <= tx_pos + 10'd1;
                    end else if (!tx_busy && tx_pos >= tx_len) begin
                        pst <= P_IDLE;
                        busy <= 1'b0;
                    end
                end
                default: pst <= P_IDLE;
            endcase
        end
    end
endmodule
`default_nettype wire