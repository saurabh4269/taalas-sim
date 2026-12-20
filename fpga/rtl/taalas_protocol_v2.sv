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
    logic [7:0] tok_idx;
    logic busy;
    logic [15:0] vec_rem;
    logic [7:0] err_code, err_field;
    logic [15:0] err_pos;
    logic [31:0] bench_crc;
    logic [7:0] tx_q [0:511];
    logic [9:0] tx_len, tx_pos;
    logic tx_arm;
    logic tx_xmit_pending;

    logic [5:0] lane_idx;
    logic [15:0] vec_idx, pending_pos;
    logic signed [31:0] vec_buf [0:VOCAB-1];

    function automatic logic [9:0] push_byte(
        input logic [9:0] n, input logic [7:0] b,
        ref logic [7:0] mem[0:511]
    );
        mem[n] = b;
        push_byte = n + 10'd1;
    endfunction

    function automatic logic [9:0] push_u16_le(
        input logic [9:0] n, input logic [15:0] v, ref logic [7:0] mem[0:511]
    );
        logic [9:0] o;
        o = push_byte(n, v[7:0], mem);
        push_u16_le = push_byte(o, v[15:8], mem);
    endfunction

    function automatic logic [9:0] push_u32_le(
        input logic [9:0] n, input logic [31:0] v, ref logic [7:0] mem[0:511]
    );
        logic [9:0] o;
        o = push_byte(n, v[7:0], mem);
        o = push_byte(o, v[15:8], mem);
        o = push_byte(o, v[23:16], mem);
        push_u32_le = push_byte(o, v[31:24], mem);
    endfunction

    function automatic logic [9:0] push_u64_le(
        input logic [9:0] n, input logic [63:0] v, ref logic [7:0] mem[0:511]
    );
        logic [9:0] o;
        o = push_u32_le(n, v[31:0], mem);
        push_u64_le = push_u32_le(o, v[63:32], mem);
    endfunction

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

    function automatic logic [4:0] argmax32(input signed [31:0] words [0:VOCAB-1]);
        logic signed [31:0] best_v;
        logic [4:0] best_i;
        best_v = words[0];
        best_i = 5'd0;
        for (int j = 1; j < VOCAB; j++) begin
            if (words[j] > best_v) begin
                best_v = words[j];
                best_i = j[4:0];
            end
        end
        argmax32 = best_i;
    endfunction

    function automatic logic [31:0] finalize_rsp_crc(input logic [9:0] n, input logic [7:0] mem[0:511]);
        logic [31:0] c;
        c = 32'hFFFF_FFFF;
        for (int i = 1; i < int'(n); i++)
            c = crc32_step(c, mem[i]);
        finalize_rsp_crc = ~c;
    endfunction

    function automatic logic [9:0] frame_header(
        ref logic [7:0] mem[0:511], input logic [7:0] rec_type, input logic [15:0] payload_len
    );
        logic [9:0] n;
        n = '0;
        n = push_byte(n, RSP_MAGIC, mem);
        n = push_byte(n, PROTO_VER, mem);
        n = push_byte(n, rec_type, mem);
        n = push_u32_le(n, req_id_hold, mem);
        n = push_u16_le(n, payload_len, mem);
        n = push_byte(n, 8'd0, mem);
        n = push_byte(n, 8'd0, mem);
        return n;
    endfunction

    function automatic logic [9:0] frame_seal(ref logic [7:0] mem[0:511], input logic [9:0] body_end);
        logic [31:0] fcrc;
        return push_u32_le(body_end, finalize_rsp_crc(body_end, mem), mem);
    endfunction

    function automatic logic [9:0] pack_accept_frame(ref logic [7:0] mem[0:511]);
        logic [9:0] n;
        n = frame_header(mem, REC_ACCEPT, 16'd5);
        n = push_byte(n, mode_hold, mem);
        n = push_u32_le(n, req_id_hold, mem);
        return frame_seal(mem, n);
    endfunction

    function automatic logic [9:0] pack_logits_frame(
        ref logic [7:0] mem[0:511], input logic [15:0] pos_idx
    );
        logic [9:0] n;
        logic [31:0] w;
        n = frame_header(mem, REC_LOGITS, 16'(PAYLOAD_LOGITS));
        n = push_u16_le(n, pos_idx, mem);
        for (int j = 0; j < VOCAB; j++) begin
            w = vec_buf[j];
            n = push_byte(n, w[7:0], mem);
            n = push_byte(n, w[15:8], mem);
            n = push_byte(n, w[23:16], mem);
            n = push_byte(n, w[31:24], mem);
        end
        return frame_seal(mem, n);
    endfunction

    function automatic logic [9:0] pack_genid_frame(
        ref logic [7:0] mem[0:511], input logic [7:0] gen_idx, input logic [4:0] tok_id
    );
        logic [9:0] n;
        n = frame_header(mem, REC_GENID, 16'd2);
        n = push_byte(n, gen_idx, mem);
        n = push_byte(n, {3'b0, tok_id}, mem);
        return frame_seal(mem, n);
    endfunction

    function automatic logic [9:0] pack_done_frame(ref logic [7:0] mem[0:511]);
        logic [9:0] n;
        logic [31:0] lrc;
        lrc = ~bench_crc;
        n = frame_header(mem, REC_DONE, 16'd192);
        n = push_byte(n, mode_hold, mem);
        n = push_byte(n, schema_version, mem);
        n = push_byte(n, {7'b0, cnt_overflow}, mem);
        n = push_byte(n, 8'd0, mem);
        n = push_u32_le(n, (mode_hold == MODE_BENCH) ? lrc : 32'd0, mem);
        n = push_u64_le(n, cnt_total, mem);
        n = push_u64_le(n, cnt_in, mem);
        n = push_u64_le(n, cnt_emb, mem);
        n = push_u64_le(n, cnt_norm, mem);
        n = push_u64_le(n, cnt_quant, mem);
        n = push_u64_le(n, cnt_piss, mem);
        n = push_u64_le(n, cnt_poth, mem);
        n = push_u64_le(n, cnt_wb, mem);
        n = push_u64_le(n, cnt_attn, mem);
        n = push_u64_le(n, cnt_div, mem);
        n = push_u64_le(n, cnt_mlp, mem);
        n = push_u64_le(n, cnt_head, mem);
        n = push_u64_le(n, cnt_outsvc, mem);
        n = push_u64_le(n, cnt_outstl, mem);
        n = push_u64_le(n, cnt_other, mem);
        n = push_u64_le(n, cnt_accpr, mem);
        n = push_u64_le(n, cnt_proc, mem);
        n = push_u64_le(n, cnt_gen, mem);
        n = push_u64_le(n, cnt_digest, mem);
        n = push_u64_le(n, cnt_urx, mem);
        n = push_u64_le(n, cnt_utx, mem);
        n = push_u64_le(n, cnt_frame, mem);
        n = push_u64_le(n, cnt_proto, mem);
        return frame_seal(mem, n);
    endfunction

    function automatic logic [9:0] pack_error_frame(ref logic [7:0] mem[0:511]);
        logic [9:0] n;
        n = frame_header(mem, REC_ERROR, 16'd4);
        n = push_byte(n, err_code, mem);
        n = push_byte(n, err_field, mem);
        n = push_u16_le(n, err_pos, mem);
        return frame_seal(mem, n);
    endfunction

    function automatic logic [9:0] pack_status_frame(ref logic [7:0] mem[0:511]);
        logic [9:0] n;
        n = frame_header(mem, REC_STATUS, 16'd7);
        n = push_byte(n, 8'd0, mem);
        n = push_byte(n, 8'd0, mem);
        n = push_u32_le(n, BUILD_ID, mem);
        n = push_byte(n, PROTO_VER, mem);
        n = push_byte(n, CLOCK_COHORT, mem);
        n = push_u16_le(n, CLKS_PER_BIT[15:0], mem);
        return frame_seal(mem, n);
    endfunction

    logic pending_done;
    logic pending_logits;
    logic pending_gen;
    logic [7:0] pending_gen_idx;
    logic [4:0] pending_tok;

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
            if (byte_timeout && (pst inside {P_VER, P_MODE, P_RID, P_NP, P_NN, P_PROMPT, P_CRC})) begin
                err_code <= 8'd7;
                err_field <= 8'd0;
                err_pos <= '0;
                pst <= P_FAIL;
            end

            unique case (pst)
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
                    end else if ((np_b == 8'd0 && nn_b == 8'd0) || (int'(np_b) + int'(nn_b) > 160)) begin
                        err_code <= 8'd3;
                        err_field <= 8'd7;
                        pst <= P_FAIL;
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
                        err_field <= 8'd9;
                        err_pos <= {8'd0, np_b} - {8'd0, tok_idx};
                        pst <= P_FAIL;
                    end else begin
                        prompt[np_b - tok_idx] <= rx_byte;
                        if (tok_idx == 8'd1)
                            pst <= P_CRC;
                        else
                            tok_idx <= tok_idx - 8'd1;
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
                        tx_len <= pack_status_frame(tx_q);
                        tx_pos <= '0;
                        tx_arm <= 1'b1;
                        pst <= P_TX;
                    end else begin
                        busy <= 1'b1;
                        n_new_q <= nn_hold;
                        vec_rem <= {8'd0, np_hold} + {8'd0, nn_hold};
                        vec_idx <= '0;
                        lane_idx <= '0;
                        tok_idx <= np_hold;
                        bench_crc <= 32'hFFFF_FFFF;
                        counting_en <= 1'b1;
                        tx_len <= pack_accept_frame(tx_q);
                        tx_pos <= '0;
                        tx_arm <= 1'b1;
                        pst <= P_TX;
                    end
                end
                P_FEED: begin
                    s_axis_tdata <= prompt[np_hold - tok_idx];
                    s_axis_tvalid <= 1'b1;
                    s_axis_tlast <= (tok_idx == 8'd1);
                    m_axis_tready <= 1'b0;
                    if (s_axis_tvalid && s_axis_tready) begin
                        if (tok_idx == 8'd1) begin
                            s_axis_tvalid <= 1'b0;
                            pulse_acc_prompt <= 1'b1;
                            pst <= P_RECV;
                            m_axis_tready <= 1'b1;
                        end else
                            tok_idx <= tok_idx - 8'd1;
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
                            if (nn_hold != 0 && vec_idx >= {8'd0, np_hold} - 16'd1
                                    && vec_idx <= ({8'd0, np_hold} + {8'd0, nn_hold}) - 16'd2) begin
                                pending_gen <= 1'b1;
                                pending_gen_idx <= vec_idx - ({8'd0, np_hold} - 16'd1) + 16'd1;
                                pending_tok <= argmax32(vec_buf);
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
                            tx_len <= pack_logits_frame(tx_q, pending_pos);
                            tx_pos <= '0;
                        end else if (pending_gen) begin
                            pending_gen <= 1'b0;
                            tx_len <= pack_genid_frame(tx_q, pending_gen_idx[7:0], pending_tok);
                            tx_pos <= '0;
                        end else if (pending_done) begin
                            pending_done <= 1'b0;
                            tx_len <= pack_done_frame(tx_q);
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
                            tx_len <= pack_logits_frame(tx_q, pending_pos);
                            tx_pos <= '0;
                        end else if (pending_gen) begin
                            pending_gen <= 1'b0;
                            tx_len <= pack_genid_frame(tx_q, pending_gen_idx[7:0], pending_tok);
                            tx_pos <= '0;
                        end else if (pending_done) begin
                            pending_done <= 1'b0;
                            tx_len <= pack_done_frame(tx_q);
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
                    s_axis_tvalid <= 1'b0;
                    pulse_proto <= 1'b1;
                    fail_active <= 1'b1;
                    tx_len <= pack_error_frame(tx_q);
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