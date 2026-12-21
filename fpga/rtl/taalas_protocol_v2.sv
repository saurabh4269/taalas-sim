// Taalas UART protocol v2 (S0 section 11.6). Inference modes stream core AXI after full validation.
`default_nettype none
module taalas_protocol_v2 #(
    parameter int CLKS_PER_BIT = 217,
    parameter logic [31:0] BUILD_ID = 32'h2026_1213,
    parameter logic [7:0] CLOCK_COHORT = 8'd0,
    parameter int BYTE_TIMEOUT_CYCLES = 500_000,
    parameter bit SIM_TX_TAP = 1'b0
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
    input  logic division_active,
    output logic sim_uart_tx_valid,
    output logic [7:0] sim_uart_tx_data,
    output logic [11:0] sim_uart_tap_count
);
    localparam logic [7:0] REQ_MAGIC = 8'hA6;
    localparam logic [7:0] RSP_MAGIC = 8'h5A;
    localparam logic [7:0] PROTO_VER = 8'd2;
    localparam logic [7:0] MODE_VERIFY = 8'd0;
    localparam logic [7:0] MODE_BENCH = 8'd1;
    localparam logic [7:0] MODE_STATUS = 8'd2;
    localparam logic [7:0] REC_ACCEPT = 8'd1;
    localparam logic [7:0] REC_LOGITS = 8'd2;
    localparam logic [7:0] REC_GENID = 8'd3;
    localparam logic [7:0] REC_DONE = 8'd4;
    localparam logic [7:0] REC_ERROR = 8'd5;
    localparam logic [7:0] REC_STATUS = 8'd6;
    localparam int VOCAB = 32;
    localparam int PAYLOAD_LOGITS = 2 + 4 * VOCAB;

    logic [7:0] rx_byte;
    logic rx_valid;
    logic frame_err;
    logic byte_timeout;
    logic tx_busy;
    logic [7:0] tx_byte;
    logic tx_send;

    uart_phy #(
        .CLKS_PER_BIT(CLKS_PER_BIT),
        .BYTE_TIMEOUT_CYCLES(BYTE_TIMEOUT_CYCLES),
        .SIM_TX_TAP(SIM_TX_TAP)
    ) u_phy (
        .clk(clk), .rst_n(rst_n), .rx_async(uart_rx), .tx(uart_tx),
        .rx_data(rx_byte), .rx_valid(rx_valid), .framing_error(frame_err),
        .timeout_pulse(byte_timeout), .tx_data(tx_byte), .tx_send(tx_send), .tx_busy(tx_busy),
        .sim_tx_valid(sim_uart_tx_valid), .sim_tx_data(sim_uart_tx_data),
        .sim_tap_count(sim_uart_tap_count)
    );

    logic crc_init, crc_en;
    logic [7:0] crc_byte;
    logic [31:0] crc_running, crc_expected;
    always_comb crc_expected = ~crc_running;

    function automatic logic [31:0] crc32_step(input logic [31:0] c, input logic [7:0] b);
        logic [31:0] x;
        logic lsb;
        x = c;
        for (int i = 0; i < 8; i++) begin
            lsb = x[0] ^ b[i];
            x = {1'b0, x[31:1]};
            if (lsb)
                x ^= 32'hEDB8_8320;
        end
        crc32_step = x;
    endfunction

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            crc_running <= 32'hFFFF_FFFF;
        else if (crc_init)
            crc_running <= 32'hFFFF_FFFF;
        else if (crc_en)
            crc_running <= crc32_step(crc_running, crc_byte);
    end

    logic counting_en;
    logic [3:0] exclusive_sel;
    logic pulse_uart_rx, pulse_uart_tx, pulse_frame, pulse_proto;
    logic pulse_acc_prompt, pulse_proc_pos, pulse_gen_char, pulse_digest;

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

    logic [7:0] schema_version;
    logic [63:0] cnt_total, cnt_in, cnt_emb, cnt_norm, cnt_quant;
    logic [63:0] cnt_piss, cnt_poth, cnt_wb, cnt_attn, cnt_div;
    logic [63:0] cnt_mlp, cnt_head, cnt_outsvc, cnt_outstl, cnt_other;
    logic [63:0] cnt_accpr, cnt_proc, cnt_gen, cnt_urx, cnt_utx;
    logic [63:0] cnt_frame, cnt_proto, cnt_digest;
    logic cnt_overflow;

    taalas_counters u_cnt (
        .clk(clk), .rst_n(rst_n), .counting_en(counting_en), .exclusive_sel(exclusive_sel),
        .inc_accepted_prompt(pulse_acc_prompt), .inc_processed_position(pulse_proc_pos),
        .inc_generated_char(pulse_gen_char), .inc_uart_rx(pulse_uart_rx), .inc_uart_tx(pulse_uart_tx),
        .inc_framing_err(pulse_frame), .inc_protocol_err(pulse_proto), .inc_digested_logit(pulse_digest),
        .schema_version_out(schema_version),
        .total_core_cycles(cnt_total), .input_cycles(cnt_in), .embedding_cycles(cnt_emb),
        .norm_cycles(cnt_norm), .quant_cycles(cnt_quant), .projection_issue_cycles(cnt_piss),
        .projection_other_cycles(cnt_poth), .writeback_cycles(cnt_wb), .attention_kv_cycles(cnt_attn),
        .division_cycles(cnt_div), .mlp_residual_cycles(cnt_mlp), .head_cycles(cnt_head),
        .output_service_cycles(cnt_outsvc), .output_stall_cycles(cnt_outstl), .other_cycles(cnt_other),
        .accepted_prompt_positions(cnt_accpr), .processed_positions(cnt_proc),
        .generated_characters(cnt_gen), .uart_rx_bytes(cnt_urx), .uart_tx_bytes(cnt_utx),
        .framing_errors(cnt_frame), .protocol_errors(cnt_proto), .digested_logits(cnt_digest),
        .overflow_any(cnt_overflow)
    );

    typedef enum logic [4:0] {
        P_IDLE, P_VER, P_MODE, P_RID, P_NP, P_NN, P_PROMPT, P_CRC, P_GO, P_FEED, P_RECV, P_TX, P_FAIL
    } pst_e;
    pst_e pst;

    logic [2:0] sub;
    logic [7:0] mode_b, np_b, nn_b, np_hold, nn_hold, mode_hold;
    logic [31:0] req_id_b, req_id_hold, rx_crc_b;
    logic fail_active;
    logic [7:0] prompt [0:159];
    logic [7:0] prompt_wr;
    logic [7:0] feed_rem;
    logic busy;
    logic [15:0] vec_rem;
    logic [7:0] err_code, err_field;
    logic [15:0] err_pos;
    logic [31:0] bench_crc;
    logic [7:0] tx_q [0:511];
    logic [9:0] tx_len, tx_pos, pack_len_r;
    logic tx_arm;
    logic tx_xmit_pending;

    logic [5:0] lane_idx;
    logic [15:0] vec_idx, pending_pos;
    logic signed [31:0] vec_buf [0:VOCAB-1];

    task push_byte_t(input logic [9:0] n, input logic [7:0] b, output logic [9:0] nout);
        tx_q[n] = b;
        nout = n + 10'd1;
    endtask

    task push_u16_le_t(input logic [9:0] n, input logic [15:0] v, output logic [9:0] nout);
        logic [9:0] o;
        push_byte_t(n, v[7:0], o);
        push_byte_t(o, v[15:8], nout);
    endtask

    task push_u32_le_t(input logic [9:0] n, input logic [31:0] v, output logic [9:0] nout);
        logic [9:0] o;
        push_byte_t(n, v[7:0], o);
        push_byte_t(o, v[15:8], o);
        push_byte_t(o, v[23:16], o);
        push_byte_t(o, v[31:24], nout);
    endtask

    task push_u64_le_t(input logic [9:0] n, input logic [63:0] v, output logic [9:0] nout);
        logic [9:0] o;
        push_u32_le_t(n, v[31:0], o);
        push_u32_le_t(o, v[63:32], nout);
    endtask

    function automatic logic [31:0] bench_update(input logic [31:0] c, input logic signed [31:0] word);
        logic [31:0] x;
        logic [7:0] bs [0:3];
        x = c;
        bs[0] = word[7:0];
        bs[1] = word[15:8];
        bs[2] = word[23:16];
        bs[3] = word[31:24];
        for (int k = 0; k < 4; k++)
            x = crc32_step(x, bs[k]);
        bench_update = x;
    endfunction

    function automatic logic [4:0] argmax_vec;
        logic signed [31:0] best_v;
        logic [4:0] best_i;
        best_v = vec_buf[0];
        best_i = 5'd0;
        for (int j = 1; j < VOCAB; j++) begin
            if (vec_buf[j] > best_v) begin
                best_v = vec_buf[j];
                best_i = j[4:0];
            end
        end
        argmax_vec = best_i;
    endfunction

    function automatic logic [4:0] argmax_vec_last(input logic [4:0] last_i, input signed [31:0] last_v);
        logic signed [31:0] best_v;
        logic [4:0] best_i;
        logic signed [31:0] vj;
        best_v = (last_i == 5'd0) ? last_v : vec_buf[0];
        best_i = 5'd0;
        for (int j = 1; j < VOCAB; j++) begin
            vj = (j[4:0] == last_i) ? last_v : vec_buf[j];
            if (vj > best_v) begin
                best_v = vj;
                best_i = j[4:0];
            end
        end
        argmax_vec_last = best_i;
    endfunction

    function automatic logic [31:0] finalize_rsp_crc(input logic [9:0] n);
        logic [31:0] c;
        c = 32'hFFFF_FFFF;
        for (int i = 1; i < 512; i++) begin
            if (i < n)
                c = crc32_step(c, tx_q[i]);
        end
        finalize_rsp_crc = ~c;
    endfunction

    task frame_header_t(
        input logic [7:0] rec_type, input logic [15:0] payload_len, output logic [9:0] nout
    );
        logic [9:0] n;
        n = '0;
        push_byte_t(n, RSP_MAGIC, n);
        push_byte_t(n, PROTO_VER, n);
        push_byte_t(n, rec_type, n);
        push_u32_le_t(n, req_id_hold, n);
        push_u16_le_t(n, payload_len, n);
        push_byte_t(n, 8'd0, n);
        push_byte_t(n, 8'd0, nout);
    endtask

    task frame_seal_t(input logic [9:0] body_end, output logic [9:0] nout);
        logic [31:0] fcrc;
        fcrc = finalize_rsp_crc(body_end);
        push_u32_le_t(body_end, fcrc, nout);
    endtask

    task pack_accept_frame_t(output logic [9:0] nout);
        logic [9:0] n;
        frame_header_t(REC_ACCEPT, 16'd5, n);
        push_byte_t(n, mode_hold, n);
        push_u32_le_t(n, req_id_hold, n);
        frame_seal_t(n, nout);
    endtask

    task pack_logits_frame_t(input logic [15:0] pos_idx, output logic [9:0] nout);
        logic [9:0] n;
        logic [31:0] w;
        frame_header_t(REC_LOGITS, 16'(PAYLOAD_LOGITS), n);
        push_u16_le_t(n, pos_idx, n);
        for (int j = 0; j < VOCAB; j++) begin
            w = vec_buf[j];
            push_byte_t(n, w[7:0], n);
            push_byte_t(n, w[15:8], n);
            push_byte_t(n, w[23:16], n);
            push_byte_t(n, w[31:24], n);
        end
        frame_seal_t(n, nout);
    endtask

    task pack_genid_frame_t(
        input logic [7:0] gen_idx, input logic [4:0] tok_id, output logic [9:0] nout
    );
        logic [9:0] n;
        frame_header_t(REC_GENID, 16'd2, n);
        push_byte_t(n, gen_idx, n);
        push_byte_t(n, {3'b0, tok_id}, n);
        frame_seal_t(n, nout);
    endtask

    task pack_done_frame_t(output logic [9:0] nout);
        logic [9:0] n;
        logic [31:0] lrc;
        lrc = ~bench_crc;
        frame_header_t(REC_DONE, 16'd192, n);
        push_byte_t(n, mode_hold, n);
        push_byte_t(n, schema_version, n);
        push_byte_t(n, {7'b0, cnt_overflow}, n);
        push_byte_t(n, 8'd0, n);
        push_u32_le_t(n, (mode_hold == MODE_BENCH) ? lrc : 32'd0, n);
        push_u64_le_t(n, cnt_total, n);
        push_u64_le_t(n, cnt_in, n);
        push_u64_le_t(n, cnt_emb, n);
        push_u64_le_t(n, cnt_norm, n);
        push_u64_le_t(n, cnt_quant, n);
        push_u64_le_t(n, cnt_piss, n);
        push_u64_le_t(n, cnt_poth, n);
        push_u64_le_t(n, cnt_wb, n);
        push_u64_le_t(n, cnt_attn, n);
        push_u64_le_t(n, cnt_div, n);
        push_u64_le_t(n, cnt_mlp, n);
        push_u64_le_t(n, cnt_head, n);
        push_u64_le_t(n, cnt_outsvc, n);
        push_u64_le_t(n, cnt_outstl, n);
        push_u64_le_t(n, cnt_other, n);
        push_u64_le_t(n, cnt_accpr, n);
        push_u64_le_t(n, cnt_proc, n);
        push_u64_le_t(n, cnt_gen, n);
        push_u64_le_t(n, cnt_digest, n);
        push_u64_le_t(n, cnt_urx, n);
        push_u64_le_t(n, cnt_utx, n);
        push_u64_le_t(n, cnt_frame, n);
        push_u64_le_t(n, cnt_proto, n);
        frame_seal_t(n, nout);
    endtask

    task pack_error_frame_t(output logic [9:0] nout);
        logic [9:0] n;
        frame_header_t(REC_ERROR, 16'd4, n);
        push_byte_t(n, err_code, n);
        push_byte_t(n, err_field, n);
        push_u16_le_t(n, err_pos, n);
        frame_seal_t(n, nout);
    endtask

    task pack_status_frame_t(output logic [9:0] nout);
        logic [9:0] n;
        frame_header_t(REC_STATUS, 16'd7, n);
        push_byte_t(n, 8'd0, n);
        push_byte_t(n, 8'd0, n);
        push_u32_le_t(n, BUILD_ID, n);
        push_byte_t(n, PROTO_VER, n);
        push_byte_t(n, CLOCK_COHORT, n);
        push_u16_le_t(n, CLKS_PER_BIT[15:0], n);
        frame_seal_t(n, nout);
    endtask

    logic pending_done;
    logic pending_logits;
    logic pending_gen;
    logic [7:0] pending_gen_idx;
    logic [4:0] pending_tok;

    always_comb begin
        s_axis_tdata = '0;
        s_axis_tvalid = 1'b0;
        s_axis_tlast = 1'b0;
        if (pst == P_FEED) begin
            s_axis_tdata = prompt[{8'd0, np_hold} - {8'd0, feed_rem}];
            s_axis_tvalid = 1'b1;
            s_axis_tlast = (feed_rem == 8'd1);
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pst <= P_IDLE;
            busy <= 1'b0;
            counting_en <= 1'b0;
            m_axis_tready <= 1'b0;
            feed_rem <= '0;
            prompt_wr <= '0;
            vec_rem <= '0;
            vec_idx <= '0;
            n_new_q <= '0;
            tx_send <= 1'b0;
            crc_init <= 1'b0;
            crc_en <= 1'b0;
            pulse_uart_rx <= 1'b0;
            pulse_uart_tx <= 1'b0;
            pulse_frame <= 1'b0;
            pulse_proto <= 1'b0;
            pulse_acc_prompt <= 1'b0;
            pulse_proc_pos <= 1'b0;
            pulse_gen_char <= 1'b0;
            pulse_digest <= 1'b0;
            bench_crc <= 32'hFFFF_FFFF;
            tx_arm <= 1'b0;
            tx_xmit_pending <= 1'b0;
            tx_len <= '0;
            tx_pos <= '0;
            pending_done <= 1'b0;
            pending_logits <= 1'b0;
            pending_gen <= 1'b0;
            fail_active <= 1'b0;
            rx_crc_b <= '0;
        end else begin
            tx_send <= 1'b0;
            crc_init <= 1'b0;
            crc_en <= 1'b0;
            pulse_uart_rx <= 1'b0;
            pulse_uart_tx <= 1'b0;
            pulse_frame <= 1'b0;
            pulse_proto <= 1'b0;
            pulse_acc_prompt <= 1'b0;
            pulse_proc_pos <= 1'b0;
            pulse_gen_char <= 1'b0;
            pulse_digest <= 1'b0;

            if (rx_valid) begin
                pulse_uart_rx <= 1'b1;
                if (frame_err)
                    pulse_frame <= 1'b1;
            end
            if (byte_timeout
                    && ((pst == P_VER) || (pst == P_MODE) || (pst == P_RID) || (pst == P_NP)
                        || (pst == P_NN) || (pst == P_PROMPT) || (pst == P_CRC))) begin
                err_code <= 8'd7;
                err_field <= 8'd0;
                err_pos <= '0;
                pst <= P_FAIL;
            end

            case (pst)
                P_IDLE: begin
                    counting_en <= 1'b0;
                    m_axis_tready <= 1'b0;
                    pending_done <= 1'b0;
                    pending_logits <= 1'b0;
                    pending_gen <= 1'b0;
                    if (rx_valid && rx_byte == REQ_MAGIC) begin
                        if (busy) begin
                            err_code <= 8'd8;
                            err_field <= 8'd2;
                            err_pos <= '0;
                            pst <= P_FAIL;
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
                        err_field <= 8'd1;
                        pst <= P_FAIL;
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
                            err_field <= 8'd7;
                            pst <= P_FAIL;
                        end else begin
                            sub <= '0;
                            pst <= P_CRC;
                        end
                    end else if ((np_b == 8'd0 && nn_b == 8'd0)
                            || ({1'b0, np_b} + {1'b0, nn_b}) > 9'd160) begin
                        err_code <= 8'd3;
                        err_field <= 8'd7;
                        pst <= P_FAIL;
                    end else begin
                        prompt_wr <= '0;
                        sub <= '0;
                        pst <= (np_b == 0) ? P_CRC : P_PROMPT;
                    end
                end
                P_PROMPT: if (rx_valid) begin
                    crc_byte <= rx_byte;
                    crc_en <= 1'b1;
                    if (rx_byte >= 8'd32) begin
                        err_code <= 8'd4;
                        err_field <= 8'd9;
                        err_pos <= {8'd0, prompt_wr};
                        pst <= P_FAIL;
                    end else begin
                        prompt[prompt_wr] <= rx_byte;
                        if (prompt_wr + 8'd1 >= np_b)
                            pst <= P_CRC;
                        else
                            prompt_wr <= prompt_wr + 8'd1;
                    end
                end
                P_CRC: if (rx_valid) begin
                    logic [31:0] rx_crc_tmp;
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
                                err_field <= 8'd0;
                                pst <= P_FAIL;
                            end else if (mode_b > MODE_STATUS) begin
                                err_code <= 8'd2;
                                err_field <= 8'd2;
                                pst <= P_FAIL;
                            end else begin
                                req_id_hold <= req_id_b;
                                mode_hold <= mode_b;
                                np_hold <= np_b;
                                nn_hold <= nn_b;
                                pst <= P_GO;
                            end
                        end else
                        sub <= sub + 3'd1;
                end
                P_GO: begin
                    if (mode_hold == MODE_STATUS) begin
                        pack_status_frame_t(pack_len_r);
                        tx_len <= pack_len_r;
                        tx_pos <= '0;
                        tx_arm <= 1'b1;
                        pst <= P_TX;
                    end else begin
                        busy <= 1'b1;
                        n_new_q <= nn_hold;
                        vec_rem <= {8'd0, np_hold} + {8'd0, nn_hold};
                        vec_idx <= '0;
                        lane_idx <= '0;
                        feed_rem <= np_hold;
                        bench_crc <= 32'hFFFF_FFFF;
                        counting_en <= 1'b1;
                        pack_accept_frame_t(pack_len_r);
                        tx_len <= pack_len_r;
                        tx_pos <= '0;
                        tx_arm <= 1'b1;
                        pst <= P_TX;
                    end
                end
                P_FEED: begin
                    m_axis_tready <= 1'b0;
                    if (s_axis_tvalid && s_axis_tready) begin
                        pulse_acc_prompt <= 1'b1;
                        if (feed_rem == 8'd1) begin
                            pst <= P_RECV;
                            m_axis_tready <= 1'b1;
                        end else
                            feed_rem <= feed_rem - 8'd1;
                    end
                end
                P_RECV: begin
                    m_axis_tready <= 1'b1;
                    if (m_axis_tvalid && m_axis_tready) begin
                        pulse_digest <= 1'b1;
                        bench_crc <= bench_update(bench_crc, m_axis_tdata);
                        vec_buf[lane_idx[4:0]] <= m_axis_tdata;
                        if (m_axis_tlast) begin
                            pulse_proc_pos <= 1'b1;
                            lane_idx <= '0;
                            m_axis_tready <= 1'b0;
                            pending_pos <= vec_idx;
                            pending_logits <= (mode_hold == MODE_VERIFY);
                            if (nn_hold != 0 && vec_idx >= {8'd0, np_hold}
                                    && vec_idx < {8'd0, np_hold} + {8'd0, nn_hold}) begin
                                pending_gen <= 1'b1;
                                pending_gen_idx <= vec_idx - {8'd0, np_hold} + 16'd1;
                                pending_tok <= argmax_vec_last(lane_idx[4:0], m_axis_tdata);
                                pulse_gen_char <= 1'b1;
                            end
                            if (vec_rem <= 16'd1) begin
                                counting_en <= 1'b0;
                                pending_done <= 1'b1;
                            end else begin
                                vec_rem <= vec_rem - 16'd1;
                                vec_idx <= vec_idx + 16'd1;
                            end
                            pst <= P_TX;
                        end else
                            lane_idx <= lane_idx + 6'd1;
                    end
                end
                P_TX: begin
                    m_axis_tready <= 1'b0;
                    if (!tx_busy && tx_len == '0 && !tx_xmit_pending) begin
                        if (pending_logits) begin
                            pending_logits <= 1'b0;
                            pack_logits_frame_t(pending_pos, pack_len_r);
                            tx_len <= pack_len_r;
                            tx_pos <= '0;
                        end else if (pending_gen) begin
                            pending_gen <= 1'b0;
                            pack_genid_frame_t(pending_gen_idx[7:0], pending_tok, pack_len_r);
                            tx_len <= pack_len_r;
                            tx_pos <= '0;
                        end else if (pending_done) begin
                            pending_done <= 1'b0;
                            pack_done_frame_t(pack_len_r);
                            tx_len <= pack_len_r;
                            tx_pos <= '0;
                            busy <= 1'b0;
                        end
                    end else if (!tx_busy && tx_len != '0 && tx_pos < tx_len && !tx_xmit_pending) begin
                        tx_byte <= tx_q[tx_pos];
                        tx_send <= 1'b1;
                        tx_xmit_pending <= 1'b1;
                        pulse_uart_tx <= 1'b1;
                    end else if (tx_xmit_pending && tx_busy) begin
                        tx_xmit_pending <= 1'b0;
                        tx_pos <= tx_pos + 10'd1;
                    end else if (!tx_busy && tx_len != '0 && tx_pos >= tx_len && !tx_xmit_pending) begin
                        if (pending_logits) begin
                            pending_logits <= 1'b0;
                            pack_logits_frame_t(pending_pos, pack_len_r);
                            tx_len <= pack_len_r;
                            tx_pos <= '0;
                        end else if (pending_gen) begin
                            pending_gen <= 1'b0;
                            pack_genid_frame_t(pending_gen_idx[7:0], pending_tok, pack_len_r);
                            tx_len <= pack_len_r;
                            tx_pos <= '0;
                        end else if (pending_done) begin
                            pending_done <= 1'b0;
                            pack_done_frame_t(pack_len_r);
                            tx_len <= pack_len_r;
                            tx_pos <= '0;
                            busy <= 1'b0;
                        end else begin
                            tx_arm <= 1'b0;
                            tx_len <= '0;
                            tx_pos <= '0;
                            if (fail_active) begin
                                fail_active <= 1'b0;
                                pst <= P_IDLE;
                                busy <= 1'b0;
                            end else if (busy && vec_rem == ({8'd0, np_hold} + {8'd0, nn_hold}) && vec_idx == '0) begin
                                pst <= P_FEED;
                            end else if (busy) begin
                                pst <= P_RECV;
                            end else begin
                                pst <= P_IDLE;
                                busy <= 1'b0;
                            end
                        end
                    end else if (!tx_busy && tx_len == '0 && tx_pos == '0 && !tx_arm) begin
                        if (busy && vec_rem == ({8'd0, np_hold} + {8'd0, nn_hold}) && vec_idx == '0)
                            pst <= P_FEED;
                        else if (busy)
                            pst <= P_RECV;
                        else
                            pst <= P_IDLE;
                    end
                end
                P_FAIL: begin
                    counting_en <= 1'b0;
                    m_axis_tready <= 1'b0;
                    pulse_proto <= 1'b1;
                    fail_active <= 1'b1;
                    pack_error_frame_t(pack_len_r);
                    tx_len <= pack_len_r;
                    tx_pos <= '0;
                    tx_arm <= 1'b1;
                    pst <= P_TX;
                    busy <= 1'b0;
                end
                default: pst <= P_IDLE;
            endcase
        end
    end
endmodule
`default_nettype wire