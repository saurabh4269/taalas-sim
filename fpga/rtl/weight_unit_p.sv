// Streaming weight read + ternary MAC (S0 trit-linear access, storage L_r=1 + MAC stage).
`default_nettype none

module weight_unit_p #(
    parameter int P = 1,
    parameter int DEPTH = 2048,
    parameter int ADDR_W = 11,
    parameter int ACT_W = 8,
    parameter int TAG_W = 8,
    parameter int ERR_W = 4,
    parameter int OUT_W = 32,
    parameter int STYLE = 0,
    parameter bit SCHEDULE_IP = 0,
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
    localparam int LAST_ADDR = DEPTH - P;

    logic advance;
    assign advance = rst_n && (!rsp_valid || rsp_ready);

    // One in-flight transaction until its response handshake completes.
    logic [1:0] inflight;
    wire txn_complete = advance && rsp_valid && rsp_ready;
    assign req_ready = rst_n && advance && !fatal_error && (inflight == 2'd0);

    function automatic logic addr_legal(input logic [ADDR_W-1:0] base);
        addr_legal = (base <= LAST_ADDR[ADDR_W-1:0]);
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

    logic [1:0]                     hold_cnt;
    logic [ADDR_W-1:0]            rom_base;
    wire                          rd_done = hold_cnt == 2'd1;
    logic [TAG_W-1:0]             rd_tag;
    logic                         rd_first;
    logic                         rd_last;
    logic                         rd_err;
    logic signed [ACT_W-1:0]      rd_act_op;
    logic signed [ACT_W*P-1:0]    rd_act_ip;

    logic                         rd_done_d;
    logic                         rd_done_d2;
    logic                         rd_err_d;
    logic [2*P-1:0]               trit_pack;
    logic [2*P-1:0]               trit_aligned;

  wire rom_hold = hold_cnt != 2'd0;
    wire [ADDR_W-1:0] rom_addr = rom_hold && !rd_err ? rom_base : '0;

    generate
        if (STYLE == 0) begin : g_lut
            weight_storage_lut_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_rom (
                .clk(clk), .base_addr(rom_addr), .trit_pack(trit_pack)
            );
        end else if (STYLE == 1) begin : g_dist
            weight_storage_dist_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_rom (
                .clk(clk), .base_addr(rom_addr), .trit_pack(trit_pack)
            );
        end else if (STYLE == 2) begin : g_bram
            weight_storage_bram_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_rom (
                .clk(clk), .base_addr(rom_addr), .trit_pack(trit_pack)
            );
        end else if (STYLE == 3) begin : g_const
            weight_storage_const_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_rom (
                .clk(clk), .base_addr(rom_addr), .trit_pack(trit_pack)
            );
        end else if (STYLE == 4) begin : g_init_s
`ifdef WEIGHT_STORAGE_USE_GEN_INIT_S
            weight_init_s_read_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_rom (
                .clk(clk), .word_addr(rom_addr / P[ADDR_W-1:0]), .trit_pack(trit_pack)
            );
`else
            weight_storage_lut_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_rom (
                .clk(clk), .base_addr(rom_addr), .trit_pack(trit_pack)
            );
`endif
        end else if (STYLE == 5) begin : g_logic
`ifdef WEIGHT_STORAGE_USE_GEN_LOGIC
            weight_logic_inferred_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_rom (
                .clk(clk), .word_addr(rom_addr / P[ADDR_W-1:0]), .trit_pack(trit_pack)
            );
`else
            weight_storage_lut_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_rom (
                .clk(clk), .base_addr(rom_addr), .trit_pack(trit_pack)
            );
`endif
        end else begin : g_free
            weight_storage_free_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_rom (
                .clk(clk), .base_addr(rom_addr), .trit_pack(trit_pack)
            );
        end
    endgenerate

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            hold_cnt <= 2'd0;
            inflight <= 2'd0;
            rd_done_d <= 1'b0;
            rd_done_d2 <= 1'b0;
            trit_aligned <= '0;
            diagnostic_error <= 1'b0;
            fatal_error <= 1'b0;
        end else if (advance) begin
            rd_done_d <= rd_done;
            rd_done_d2 <= rd_done_d;
            rd_err_d <= rd_err;
            if (rd_done)
                trit_aligned <= trit_pack;
            if (req_valid && req_ready)
                inflight <= inflight + 2'd1;
            else if (txn_complete && inflight != 2'd0)
                inflight <= inflight - 2'd1;
            if (req_valid && req_ready) begin
                hold_cnt <= 2'd2;
                rom_base <= req_addr;
                rd_tag <= req_tag;
                rd_first <= req_first;
                rd_last <= req_last;
                rd_act_op <= req_act_op;
                rd_act_ip <= req_act_ip;
                rd_err <= !addr_legal(req_addr);
                if (!addr_legal(req_addr))
                    diagnostic_error <= 1'b1;
            end else if (hold_cnt != 2'd0)
                hold_cnt <= hold_cnt - 2'd1;
        end
    end

    logic mac_out_valid;
    logic signed [OUT_W-1:0] mac_partial_ip;
    logic signed [OUT_W*P-1:0] mac_partial_op;

    wire mac_in_valid = rd_done_d2 && !rd_err_d && !fatal_error;
    wire mac_err_rsp = rd_done_d2 && rd_err_d;

    logic [TAG_W-1:0]             out_tag;
    logic                         out_first;
    logic                         out_last;

    always_ff @(posedge clk) begin
        if (advance && rd_done_d) begin
            out_tag <= rd_tag;
            out_first <= rd_first;
            out_last <= rd_last;
        end
    end

    ternary_mac_p #(
        .P(P), .ACT_W(ACT_W), .OUT_W(OUT_W), .SCHEDULE_IP(SCHEDULE_IP)
    ) u_mac (
        .clk(clk),
        .rst_n(rst_n),
        .advance(advance),
        .in_valid(mac_in_valid),
        .trit_pack(trit_aligned),
        .act_op(rd_act_op),
        .act_ip(rd_act_ip),
        .out_valid(mac_out_valid),
        .partial_sum_ip(mac_partial_ip),
        .partial_lane_op(mac_partial_op)
    );

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            rsp_valid <= 1'b0;
            rsp_error <= 1'b0;
        end else if (advance) begin
            rsp_valid <= mac_out_valid || mac_err_rsp;
            rsp_tag <= out_tag;
            rsp_first <= out_first;
            rsp_last <= out_last;
            rsp_trits <= trit_aligned;
            if (mac_err_rsp) begin
                rsp_error <= 1'b1;
                rsp_error_code <= ERR_ADDR_ILLEGAL;
                rsp_partial_ip <= '0;
                rsp_partial_op <= '0;
            end else if (mac_out_valid) begin
                rsp_error <= 1'b0;
                rsp_error_code <= '0;
                rsp_partial_ip <= mac_partial_ip;
                rsp_partial_op <= mac_partial_op;
            end else begin
                rsp_error <= 1'b0;
                rsp_error_code <= '0;
                rsp_partial_ip <= '0;
                rsp_partial_op <= '0;
            end
        end
    end

    always_ff @(posedge clk) begin
        if (advance && rd_done_d2 && !rd_err_d && trit_fatal(trit_aligned))
            fatal_error <= 1'b1;
    end
endmodule

`default_nettype wire