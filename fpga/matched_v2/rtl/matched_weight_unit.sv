// Matched v2 streaming weight read + OP ternary MAC (aligned packed-word index).
// Contract: II=1 and six cycles to rsp_valid when unstalled;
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

    // The second response slot absorbs one completion before the pipeline stops.
    logic skid_valid;
    wire advance = rst_n && !fatal_error && !skid_valid;
    assign req_ready = advance;

    wire [ADDR_W-1:0] store_addr = s1.v ? s1.word : '0;
    wire store_advance = advance && s1.v;
    // Generated ROMs clock their outputs unconditionally. Replay the address
    // owning trit_pack_raw while s2 is frozen, including when s1 is a bubble.
    wire [ADDR_W-1:0] rom_addr = advance ? store_addr : (s2.v ? s2.word : '0);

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
                .word_addr(rom_addr), .trit_pack(trit_pack_raw)
            );
        end else if (FAMILY == 3) begin : g_init_s
            matched_storage_init_s_p #(
                .P(P), .N_TRITS(N_TRITS), .DEPTH_WORDS(DEPTH_WORDS), .ADDR_W(ADDR_W)
            ) u_store (
                .clk(clk), .rst_n(rst_n), .advance(store_advance),
                .word_addr(rom_addr), .trit_pack(trit_pack_raw)
            );
        end else if (FAMILY == 4) begin : g_logic
            matched_storage_logic_p #(
                .P(P), .N_TRITS(N_TRITS), .DEPTH_WORDS(DEPTH_WORDS), .ADDR_W(ADDR_W)
            ) u_store (
                .clk(clk), .rst_n(rst_n), .advance(store_advance),
                .word_addr(rom_addr), .trit_pack(trit_pack_raw)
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
    // Illegal requests bypass arithmetic but take the same registered stage.
    wire mac_err_rsp = mac_line_in.v && mac_line_in.req_err;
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

    rsp_beat_t rsp_hold, skid_beat, live_beat;
    logic rsp_hold_valid;
    wire take_mac = advance && (mac_out_valid || mac_err_rsp);

    always_comb begin
        live_beat.tag = mac_line_in.tag;
        live_beat.first = mac_line_in.first;
        live_beat.last = mac_line_in.last;
        live_beat.trits = mac_err_rsp ? '0 : mac_line_in.trits;
        live_beat.error = mac_err_rsp;
        live_beat.error_code = mac_err_rsp ? ERR_ADDR_ILLEGAL : '0;
        live_beat.partial_ip = mac_err_rsp ? '0 : mac_partial_ip;
        live_beat.partial_op = mac_err_rsp ? '0 : mac_partial_op;
    end

    assign rsp_valid = rsp_hold_valid;
    assign rsp_tag = rsp_hold.tag;
    assign rsp_first = rsp_hold.first;
    assign rsp_last = rsp_hold.last;
    assign rsp_trits = rsp_hold.trits;
    assign rsp_error = rsp_hold.error;
    assign rsp_error_code = rsp_hold.error_code;
    assign rsp_partial_ip = rsp_hold.partial_ip;
    assign rsp_partial_op = rsp_hold.partial_op;

    // Output and one spill slot. A full skid can drain even while advance
    // is low. The held MAC result is consumed only on the next advance.
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            rsp_hold_valid <= 1'b0;
            rsp_hold <= '0;
            skid_valid <= 1'b0;
        end else if (!rsp_hold_valid || rsp_ready) begin
            rsp_hold_valid <= skid_valid || take_mac;
            if (skid_valid)
                rsp_hold <= skid_beat;
            else if (take_mac)
                rsp_hold <= live_beat;
            skid_valid <= 1'b0;
        end else if (take_mac) begin
            skid_beat <= live_beat;
            skid_valid <= 1'b1;
        end
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            s0.v <= 1'b0;
            s1.v <= 1'b0;
            s2.v <= 1'b0;
            cap_word.v <= 1'b0;
            dly_mac.v <= 1'b0;
            diagnostic_error <= 1'b0;
            fatal_error <= 1'b0;
            mac_line_in.v <= 1'b0;
        end else if (advance) begin
            // Capture the previous registered read with its s2 metadata.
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

            mac_line_in <= dly_mac;

            if (dly_mac.v && !dly_mac.req_err && trit_fatal(dly_mac.trits))
                fatal_error <= 1'b1;
        end
    end
endmodule

`default_nettype wire
