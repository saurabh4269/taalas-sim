// Matched v2 streaming weight read + OP ternary MAC (aligned packed-word index).
// Contract: II=1 when unstalled; one registered storage stage + one MAC stage;
// global backpressure via advance; req_addr is word index in [0, DEPTH_WORDS).
`default_nettype none

`ifdef MATCHED_V2_OOC
(* keep_hierarchy = "yes" *)
`endif
module matched_weight_unit_p #(
    parameter int P = 8,
    parameter int N_TRITS = 16384,
    parameter int DEPTH_WORDS = 2048,
    parameter int ADDR_W = 11,
    parameter int ACT_W = 8,
    parameter int TAG_W = 16,
    parameter int ERR_W = 4,
    parameter int OUT_W = 32,
    parameter int FAMILY = 0, // 0 lutram 1 bram 2 init_p 3 init_s 4 logic
    parameter logic [ERR_W-1:0] ERR_ADDR_ILLEGAL = 4'h1
) (
    input  wire                         clk,
    input  wire                         rst_n,

    input  wire                         req_valid,
    output logic                        req_ready,
    input  wire [ADDR_W-1:0]            req_addr,
    input  wire [TAG_W-1:0]             req_tag,
    input  wire signed [ACT_W-1:0]      req_act_op,
    input  wire signed [ACT_W*P-1:0]    req_act_ip,
    input  wire                         req_first,
    input  wire                         req_last,

    output logic                        rsp_valid,
    input  wire                         rsp_ready,
    output logic signed [OUT_W-1:0]     rsp_partial_ip,
    output logic signed [OUT_W*P-1:0]   rsp_partial_op,
    output logic [2*P-1:0]              rsp_trits,
    output logic [TAG_W-1:0]            rsp_tag,
    output logic                        rsp_first,
    output logic                        rsp_last,
    output logic                        rsp_error,
    output logic [ERR_W-1:0]            rsp_error_code,

    output logic                        diagnostic_error,
    output logic                        fatal_error
);
    localparam int LAST_WORD = DEPTH_WORDS - 1;

    function automatic logic addr_legal(input logic [ADDR_W-1:0] word);
        addr_legal = (word <= LAST_WORD[ADDR_W-1:0]);
    endfunction

    function automatic logic trit_fatal(input logic [2*P-1:0] trits);
        integer k;
        begin
            trit_fatal = 1'b0;
            for (k = 0; k < P; k = k + 1)
                if (trits[2*k +: 2] == 2'b11)
                    trit_fatal = 1'b1;
        end
    endfunction

    typedef struct packed {
        logic                    v;
        logic                    req_err;
        logic [ADDR_W-1:0]       word;
        logic [TAG_W-1:0]        tag;
        logic                    first;
        logic                    last;
        logic signed [ACT_W-1:0]     act_op;
        logic signed [ACT_W*P-1:0]   act_ip;
        logic [2*P-1:0]          trits;
    } store_meta_t;

    typedef struct packed {
        logic                    v;
        logic                    req_err;
        logic [TAG_W-1:0]        tag;
        logic                    first;
        logic                    last;
        logic signed [ACT_W-1:0]     act_op;
        logic signed [ACT_W*P-1:0]   act_ip;
        logic [2*P-1:0]          trits;
    } mac_meta_t;

    // Stage S0: accepted request (can accept every cycle when advance).
    store_meta_t s0, s1, s2;
    // Storage launched on s1; metadata/word align on s2 (explicit INIT registers on clk).
    store_meta_t cap_word;
    logic [2*P-1:0] trit_pack_raw;
    mac_meta_t dly_mac;
    mac_meta_t mac_line_in;

    wire [ADDR_W-1:0] store_addr = s1.v ? s1.word : '0;
    wire store_advance = advance && s1.v;

    generate
        if (FAMILY == 1) begin : g_bram
            matched_storage_bram_p #(
                .P(P), .N_TRITS(N_TRITS), .DEPTH_WORDS(DEPTH_WORDS), .ADDR_W(ADDR_W)
            ) u_store (
                .clk(clk), .rst_n(rst_n), .advance(store_advance),
                .word_addr(store_addr), .trit_pack(trit_pack_raw)
            );
        end else if (FAMILY == 2) begin : g_init_p
            matched_storage_init_p_p #(
                .P(P), .N_TRITS(N_TRITS), .DEPTH_WORDS(DEPTH_WORDS), .ADDR_W(ADDR_W)
            ) u_store (
                .clk(clk), .rst_n(rst_n), .advance(store_advance),
                .word_addr(store_addr), .trit_pack(trit_pack_raw)
            );
        end else if (FAMILY == 3) begin : g_init_s
            matched_storage_init_s_p #(
                .P(P), .N_TRITS(N_TRITS), .DEPTH_WORDS(DEPTH_WORDS), .ADDR_W(ADDR_W)
            ) u_store (
                .clk(clk), .rst_n(rst_n), .advance(store_advance),
                .word_addr(store_addr), .trit_pack(trit_pack_raw)
            );
        end else if (FAMILY == 4) begin : g_logic
            matched_storage_logic_p #(
                .P(P), .N_TRITS(N_TRITS), .DEPTH_WORDS(DEPTH_WORDS), .ADDR_W(ADDR_W)
            ) u_store (
                .clk(clk), .rst_n(rst_n), .advance(store_advance),
                .word_addr(store_addr), .trit_pack(trit_pack_raw)
            );
        end else begin : g_lutram
            matched_storage_lutram_p #(
                .P(P), .N_TRITS(N_TRITS), .DEPTH_WORDS(DEPTH_WORDS), .ADDR_W(ADDR_W)
            ) u_store (
                .clk(clk), .rst_n(rst_n), .advance(store_advance),
                .word_addr(store_addr), .trit_pack(trit_pack_raw)
            );
        end
    endgenerate

    logic mac_out_valid;
    logic signed [OUT_W-1:0] mac_partial_ip;
    logic signed [OUT_W*P-1:0] mac_partial_op;

    wire mac_in_valid = dly_mac.v && !dly_mac.req_err && !fatal_error;
    wire mac_err_rsp  = dly_mac.v && dly_mac.req_err;
    ternary_mac_p #(
        .P(P), .ACT_W(ACT_W), .OUT_W(OUT_W), .SCHEDULE_IP(0)
    ) u_mac (
        .clk(clk),
        .rst_n(rst_n),
        .advance(advance),
        .in_valid(mac_in_valid),
        .trit_pack(dly_mac.trits),
        .act_op(dly_mac.act_op),
        .act_ip(dly_mac.act_ip),
        .out_valid(mac_out_valid),
        .partial_sum_ip(mac_partial_ip),
        .partial_lane_op(mac_partial_op)
    );

    typedef struct packed {
        logic [TAG_W-1:0]              tag;
        logic                          first;
        logic                          last;
        logic [2*P-1:0]                trits;
        logic                          error;
        logic [ERR_W-1:0]              error_code;
        logic signed [OUT_W-1:0]       partial_ip;
        logic signed [OUT_W*P-1:0]     partial_op;
    } rsp_beat_t;

    rsp_beat_t fifo_mem [0:1];
    logic        fifo_head;
    logic        fifo_tail;
    logic [1:0]  fifo_cnt;
    rsp_beat_t   rsp_hold;
    logic        rsp_hold_valid;
    rsp_beat_t   pending_mac_beat;
    logic        pending_mac_valid;

    wire mac_beat = mac_out_valid || mac_err_rsp;
    wire rsp_hold_fire = rsp_hold_valid && rsp_ready;
    wire fifo_full = (fifo_cnt == 2'd2);
    wire rsp_drain_slot = !rsp_hold_valid || rsp_ready;
    wire fifo_pop = (fifo_cnt != 2'd0) && rsp_drain_slot;
    wire fifo_room = (fifo_cnt < 2'd2) || fifo_pop;
    wire push_from_pending = pending_mac_valid;
    wire push_from_live = !pending_mac_valid && mac_beat;
    wire fifo_push = (push_from_pending || push_from_live) && fifo_room;
    wire mac_push_stall = mac_beat && !pending_mac_valid && fifo_full && !fifo_pop;

    logic advance;
    // Never block an rsp handshake when rsp_ready is asserted (TB scores valid&&ready before posedge).
    assign advance = rst_n && !fatal_error
        && (!rsp_hold_valid || rsp_ready)
        && (!mac_push_stall || rsp_hold_fire);
    assign req_ready = advance;

    assign rsp_valid = rsp_hold_valid;
    assign rsp_tag = rsp_hold.tag;
    assign rsp_first = rsp_hold.first;
    assign rsp_last = rsp_hold.last;
    assign rsp_trits = rsp_hold.trits;
    assign rsp_error = rsp_hold.error;
    assign rsp_error_code = rsp_hold.error_code;
    assign rsp_partial_ip = rsp_hold.partial_ip;
    assign rsp_partial_op = rsp_hold.partial_op;

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            s0.v <= 1'b0;
            s1.v <= 1'b0;
            s2.v <= 1'b0;
            cap_word.v <= 1'b0;
            dly_mac.v <= 1'b0;
            diagnostic_error <= 1'b0;
            fatal_error <= 1'b0;
            fifo_cnt <= 2'd0;
            fifo_head <= 1'b0;
            fifo_tail <= 1'b0;
            rsp_hold_valid <= 1'b0;
            rsp_hold <= '0;
            pending_mac_valid <= 1'b0;
            pending_mac_beat <= '0;
        end else if (advance) begin
            // Capture storage output aligned with s1 metadata.
            s2 <= s1;
            if (s2.v) begin
                cap_word <= s2;
                cap_word.v <= 1'b1;
                cap_word.trits <= trit_pack_raw;
            end else begin
                cap_word.v <= 1'b0;
            end

            s1 <= s0;
            if (req_valid && req_ready) begin
                s0.v <= 1'b1;
                s0.word <= req_addr;
                s0.tag <= req_tag;
                s0.first <= req_first;
                s0.last <= req_last;
                s0.act_op <= req_act_op;
                s0.act_ip <= req_act_ip;
                s0.req_err <= !addr_legal(req_addr);
                if (!addr_legal(req_addr))
                    diagnostic_error <= 1'b1;
            end else
                s0.v <= 1'b0;

            dly_mac.v <= cap_word.v;
            dly_mac.req_err <= cap_word.req_err;
            dly_mac.tag <= cap_word.tag;
            dly_mac.first <= cap_word.first;
            dly_mac.last <= cap_word.last;
            dly_mac.act_op <= cap_word.act_op;
            dly_mac.act_ip <= cap_word.act_ip;
            dly_mac.trits <= cap_word.trits;

            if (mac_in_valid)
                mac_line_in <= dly_mac;

            if (dly_mac.v && !dly_mac.req_err && trit_fatal(dly_mac.trits))
                fatal_error <= 1'b1;

            begin : rsp_skid
                rsp_beat_t live_beat;
                rsp_beat_t push_beat;
                logic [1:0] cnt_next;

                live_beat = '0;
                if (mac_err_rsp) begin
                    live_beat.tag = dly_mac.tag;
                    live_beat.first = dly_mac.first;
                    live_beat.last = dly_mac.last;
                    live_beat.trits = dly_mac.trits;
                    live_beat.error = 1'b1;
                    live_beat.error_code = ERR_ADDR_ILLEGAL;
                end else begin
                    live_beat.tag = mac_line_in.tag;
                    live_beat.first = mac_line_in.first;
                    live_beat.last = mac_line_in.last;
                    live_beat.trits = mac_line_in.trits;
                    live_beat.error = 1'b0;
                    live_beat.error_code = '0;
                    live_beat.partial_ip = mac_partial_ip;
                    live_beat.partial_op = mac_partial_op;
                end

                push_beat = push_from_pending ? pending_mac_beat : live_beat;

                if (fifo_pop) begin
                    rsp_hold <= fifo_mem[fifo_head];
                    rsp_hold_valid <= 1'b1;
                    fifo_head <= fifo_head ^ 1'b1;
                end else if (rsp_hold_fire)
                    rsp_hold_valid <= 1'b0;

                if (fifo_push) begin
                    fifo_mem[fifo_tail] <= push_beat;
                    fifo_tail <= fifo_tail ^ 1'b1;
                end

                cnt_next = fifo_cnt;
                if (fifo_pop)
                    cnt_next = cnt_next - 2'd1;
                if (fifo_push)
                    cnt_next = cnt_next + 2'd1;
                fifo_cnt <= cnt_next;

                if (fifo_push && push_from_pending)
                    pending_mac_valid <= 1'b0;

                if (mac_beat) begin
                    if (push_from_live && fifo_push)
                        pending_mac_valid <= 1'b0;
                    else if (push_from_live && !fifo_push) begin
                        pending_mac_beat <= live_beat;
                        pending_mac_valid <= 1'b1;
                    end else if (!push_from_live && fifo_push && !push_from_pending)
                        pending_mac_valid <= 1'b0;
                    else if (!push_from_live && fifo_push && push_from_pending) begin
                        pending_mac_beat <= live_beat;
                        pending_mac_valid <= 1'b1;
                    end
                end else
                    pending_mac_valid <= 1'b0;
            end
        end
    end
endmodule

`default_nettype wire