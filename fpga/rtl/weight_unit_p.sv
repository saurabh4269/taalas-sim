// Streaming weight read + ternary MAC (S0 trit-linear access, storage L_r=1 + MAC stage).
`default_nettype none

`ifdef WEIGHT_STORAGE_YOSYS_OOC
(* keep_hierarchy = "yes" *)
`endif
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
    assign req_ready = rst_n && advance && !fatal_error;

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

    typedef struct packed {
        logic                    v;
        logic                    req_err;
        logic [ADDR_W-1:0]       base;
        logic [TAG_W-1:0]        tag;
        logic                    first;
        logic                    last;
        logic signed [ACT_W-1:0]     act_op;
        logic signed [ACT_W*P-1:0]   act_ip;
    } rom_meta_t;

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

    rom_meta_t rom_s0, rom_s1;
    mac_meta_t dly_b;

    wire [ADDR_W-1:0] rom_addr =
        rom_s1.v && !rom_s1.req_err ? rom_s1.base :
        rom_s0.v && !rom_s0.req_err ? rom_s0.base : '0;
    logic [2*P-1:0]   trit_pack;

`ifdef WEIGHT_STORAGE_YOSYS_OOC
    `ifdef WEIGHT_STORAGE_USE_GEN_LUT
        weight_lut_read_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_rom (
            .clk(clk), .base_addr(rom_addr), .trit_pack(trit_pack)
        );
    `elsif WEIGHT_STORAGE_USE_GEN_INIT_S
        weight_init_s_trit_read_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_rom (
            .clk(clk), .base_addr(rom_addr), .trit_pack(trit_pack)
        );
    `elsif WEIGHT_STORAGE_USE_GEN_LOGIC
        weight_logic_trit_read_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_rom (
            .clk(clk), .base_addr(rom_addr), .trit_pack(trit_pack)
        );
    `elsif WEIGHT_STORAGE_OOC_DIST_LEGACY
        weight_storage_dist_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_rom (
            .clk(clk), .base_addr(rom_addr), .trit_pack(trit_pack)
        );
    `elsif WEIGHT_STORAGE_USE_GEN_DIST
        weight_dist_trit_read_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_rom (
            .clk(clk), .base_addr(rom_addr), .trit_pack(trit_pack)
        );
    `elsif WEIGHT_STORAGE_OOC_BRAM_LEGACY
        weight_storage_bram_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_rom (
            .clk(clk), .base_addr(rom_addr), .trit_pack(trit_pack)
        );
    `elsif WEIGHT_STORAGE_USE_GEN_BRAM
        weight_bram_trit_read_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_rom (
            .clk(clk), .base_addr(rom_addr), .trit_pack(trit_pack)
        );
    `elsif WEIGHT_STORAGE_OOC_STYLE_FREE
        weight_free_read_p #(.P(P), .ADDR_W(ADDR_W)) u_rom (
            .clk(clk), .base_addr(rom_addr), .trit_pack(trit_pack)
        );
    `else
        initial $error("WEIGHT_STORAGE_YOSYS_OOC: missing storage-family define");
    `endif
`else
    generate
        if (STYLE == 0) begin : g_lut
            weight_storage_lut_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_rom (
                .clk(clk), .base_addr(rom_addr), .trit_pack(trit_pack)
            );
        end else if (STYLE == 1) begin : g_dist
`ifdef WEIGHT_STORAGE_USE_GEN_DIST
            weight_dist_trit_read_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_rom (
                .clk(clk), .base_addr(rom_addr), .trit_pack(trit_pack)
            );
`else
            weight_storage_dist_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_rom (
                .clk(clk), .base_addr(rom_addr), .trit_pack(trit_pack)
            );
`endif
        end else if (STYLE == 2) begin : g_bram
`ifdef WEIGHT_STORAGE_USE_GEN_BRAM
            weight_bram_trit_read_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_rom (
                .clk(clk), .base_addr(rom_addr), .trit_pack(trit_pack)
            );
`else
            weight_storage_bram_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_rom (
                .clk(clk), .base_addr(rom_addr), .trit_pack(trit_pack)
            );
`endif
        end else if (STYLE == 3) begin : g_const
            weight_storage_const_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_rom (
                .clk(clk), .base_addr(rom_addr), .trit_pack(trit_pack)
            );
        end else if (STYLE == 4) begin : g_init_s
`ifdef WEIGHT_STORAGE_USE_GEN_INIT_S
            weight_init_s_trit_read_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_rom (
                .clk(clk), .base_addr(rom_addr), .trit_pack(trit_pack)
            );
`else
            weight_storage_lut_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_rom (
                .clk(clk), .base_addr(rom_addr), .trit_pack(trit_pack)
            );
`endif
        end else if (STYLE == 5) begin : g_logic
`ifdef WEIGHT_STORAGE_USE_GEN_LOGIC
            weight_logic_trit_read_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_rom (
                .clk(clk), .base_addr(rom_addr), .trit_pack(trit_pack)
            );
`else
            weight_storage_lut_p #(.P(P), .DEPTH(DEPTH), .ADDR_W(ADDR_W)) u_rom (
                .clk(clk), .base_addr(rom_addr), .trit_pack(trit_pack)
            );
`endif
        end else begin : g_free
            weight_free_read_p #(.P(P), .ADDR_W(ADDR_W)) u_rom (
                .clk(clk), .base_addr(rom_addr), .trit_pack(trit_pack)
            );
        end
    endgenerate
`endif

    logic mac_out_valid;
    logic signed [OUT_W-1:0] mac_partial_ip;
    logic signed [OUT_W*P-1:0] mac_partial_op;

    wire mac_in_valid = dly_b.v && !dly_b.req_err && !fatal_error;
    wire mac_err_rsp  = dly_b.v && dly_b.req_err;

    ternary_mac_p #(
        .P(P), .ACT_W(ACT_W), .OUT_W(OUT_W), .SCHEDULE_IP(SCHEDULE_IP)
    ) u_mac (
        .clk(clk),
        .rst_n(rst_n),
        .advance(advance),
        .in_valid(mac_in_valid),
        .trit_pack(dly_b.trits),
        .act_op(dly_b.act_op),
        .act_ip(dly_b.act_ip),
        .out_valid(mac_out_valid),
        .partial_sum_ip(mac_partial_ip),
        .partial_lane_op(mac_partial_op)
    );

    mac_meta_t cap_after_rom;
    mac_meta_t rsp_meta;

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            rom_s0.v <= 1'b0;
            rom_s1.v <= 1'b0;
            dly_b.v <= 1'b0;
            cap_after_rom.v <= 1'b0;
            rsp_meta.v <= 1'b0;
            diagnostic_error <= 1'b0;
            fatal_error <= 1'b0;
            rsp_valid <= 1'b0;
            rsp_error <= 1'b0;
            rsp_error_code <= '0;
            rsp_partial_ip <= '0;
            rsp_partial_op <= '0;
            rsp_trits <= '0;
            rsp_tag <= '0;
            rsp_first <= 1'b0;
            rsp_last <= 1'b0;
        end else if (advance) begin
            if (rom_s1.v) begin
                cap_after_rom.v <= 1'b1;
                cap_after_rom.req_err <= rom_s1.req_err;
                cap_after_rom.tag <= rom_s1.tag;
                cap_after_rom.first <= rom_s1.first;
                cap_after_rom.last <= rom_s1.last;
                cap_after_rom.act_op <= rom_s1.act_op;
                cap_after_rom.act_ip <= rom_s1.act_ip;
                cap_after_rom.trits <= trit_pack;
            end else begin
                cap_after_rom.v <= 1'b0;
            end

            rom_s1 <= rom_s0;
            if (req_valid && req_ready) begin
                rom_s0.v <= 1'b1;
                rom_s0.base <= req_addr;
                rom_s0.tag <= req_tag;
                rom_s0.first <= req_first;
                rom_s0.last <= req_last;
                rom_s0.act_op <= req_act_op;
                rom_s0.act_ip <= req_act_ip;
                rom_s0.req_err <= !addr_legal(req_addr);
                if (!addr_legal(req_addr))
                    diagnostic_error <= 1'b1;
            end else begin
                rom_s0.v <= 1'b0;
            end

            dly_b <= cap_after_rom;

            if (mac_in_valid)
                rsp_meta <= dly_b;

            if (dly_b.v && !dly_b.req_err && trit_fatal(dly_b.trits))
                fatal_error <= 1'b1;

            rsp_valid <= mac_out_valid || mac_err_rsp;
            if (mac_err_rsp) begin
                rsp_tag <= dly_b.tag;
                rsp_first <= dly_b.first;
                rsp_last <= dly_b.last;
                rsp_trits <= dly_b.trits;
                rsp_error <= 1'b1;
                rsp_error_code <= ERR_ADDR_ILLEGAL;
                rsp_partial_ip <= '0;
                rsp_partial_op <= '0;
            end else if (mac_out_valid) begin
                rsp_tag <= rsp_meta.tag;
                rsp_first <= rsp_meta.first;
                rsp_last <= rsp_meta.last;
                rsp_trits <= rsp_meta.trits;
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
endmodule

`default_nettype wire