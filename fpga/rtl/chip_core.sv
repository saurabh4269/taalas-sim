// Whole-model FPGA core. Tokens in, Q16.16 logits out.
//
// The 320 mask-ROM macros are one shared weight_rom (combo, so one MAC
// per clock). Attention, RMSNorm, RoPE and squared ReLU are the Q16.16
// operations in fpga/fixed.py, which is the twin that matches the float
// reference on the trained checkpoint. This is not the ASIC fabric: the
// ASIC keeps those steps in the Python reference and only the ternary
// product in the mask ROM. The product here is the signed MAC, the same
// integer the two-pass int16 grid produces.
//
// KV and the table ROMs are synchronous so synthesis can map them to
// block RAM. A read is issued, waited, then used (three phases).
`default_nettype none
module chip_core #(
    parameter int PROJ_P = 1, // 1=historical serial; 8/16/32=output-parallel integration (Brief N)
    parameter int PROJ_STORAGE_STYLE = 0 // proj_layer_store: 0=INIT, 1=distributed, 2=block (P>1 only)
) (
    input  logic                 clk,
    input  logic                 rst_n,
    input  logic [7:0]           s_axis_tdata,
    input  logic                 s_axis_tvalid,
    input  logic                 s_axis_tlast,
    output logic                 s_axis_tready,
    input  logic [7:0]           n_new,
    output logic signed [31:0]   m_axis_tdata,
    output logic                 m_axis_tvalid,
    output logic                 m_axis_tlast,
    input  logic                 m_axis_tready,
    output logic                 done,
    output logic [3:0]           core_exclusive_sel,
    output logic                 core_output_stall,
    output logic                 core_division_active,
    output logic [5:0]           dbg_ph,
    output logic [4:0]           dbg_stage,
    output logic [7:0]           dbg_pos,
    output logic [31:0]          dbg_cyc
);
    `include "const.svh"
    `include "q16_funcs.svh"

    // Unset, this is the 4-layer model the token test checks. The slice
    // flow defines FPGA_LAYERS (1 or 2) and ships a ROM with only those
    // layers' macros. A slice bitstream is not the 4-layer result.
`ifdef FPGA_LAYERS
    localparam int NLAY = `FPGA_LAYERS;
`else
    localparam int NLAY = 4;
`endif

    typedef enum logic [5:0] {
        S_LOAD, S_EMB0, S_EMB1, S_EMB2,
        S_SUM, S_VAR, S_SQRTGO, S_SQRTW, S_SCL0, S_SCL1, S_SCL2,
        S_AMAX, S_QUANT, S_QWAIT, S_MVM, S_OPWAIT, S_DEQ, S_DWAIT,
        S_RP0, S_RP1, S_RP2, S_V0,
        S_DOT0, S_DOT1, S_DOT2, S_EXP,
        S_MIX0, S_MIX1, S_MWAIT, S_MIX2,
        S_ADD, S_SQR,
        S_LOG0, S_LOG1, S_LOG2,
        S_OUT, S_STEP, S_LAYER, S_LAYER2
    } st_e;

    st_e micro;
    logic [4:0] stage;
    logic [31:0] cyc;
    logic [7:0] prompt_mem [0:159];
    logic [8:0] n_prompt, n_prompt_r;
    logic [7:0] n_new_r, gen_count, pos, tok;
    logic [1:0] layer;
    logic [8:0] i, j;
    logic [8:0] nlen, n_in, n_out;
    logic [11:0] norm_base;
    logic [8:0] mbase;
    logic gc8;
    logic [2:0] which;
    logic [1:0] rms_src;
    logic deq_xc;
    logic [3:0] sh;
    logic signed [63:0] sumsq;
    logic [63:0] var64;
    logic sqrt_start;
    logic signed [31:0] amax, acc, dot, mx, den, best;
    logic [4:0] argmax;
    logic [1:0] head;
    logic [4:0] lane;
    logic [7:0] t;
    logic [7:0] out_i;

    logic signed [31:0] xa [0:127];
    logic signed [31:0] xb [0:255];
    logic signed [31:0] xc [0:255];
    logic signed [31:0] xd [0:127];
    logic signed [31:0] hb [0:255];
    logic signed [31:0] acc_mem [0:255];
    logic signed [7:0]  qmem [0:255];
    logic signed [31:0] scores [0:159];
    // 1W1R softmax exp buffer — `ram_style` steers synth to LUTRAM (see exps_lutram.sv).
    (* ram_style = "distributed" *) logic signed [31:0] exps_mem [0:159];
    logic signed [31:0]    logits [0:31];

    logic [31:0] embed_mem [0:4095];
    logic [31:0] norm_mem [0:2687];
    logic [31:0] cos_mem [0:2559];
    logic [31:0] sin_mem [0:2559];
    logic [31:0] exp_mem [0:256];
    logic [31:0] scale_mem [0:27];
    (* ram_style = "block" *) logic [31:0] kmem [0:81919];
    (* ram_style = "block" *) logic [31:0] vmem [0:81919];

    logic [11:0] embed_raddr, norm_raddr, cos_raddr, sin_raddr;
    logic [16:0] k_raddr, v_raddr, k_waddr, v_waddr;
    logic [31:0] embed_q, norm_q, cos_q, sin_q, k_q, v_q;
    logic k_we, v_we;
    logic signed [31:0] k_wdata, v_wdata;

    initial begin
        `include "rom_init.svh"
    end

    always_ff @(posedge clk) begin
        embed_q <= embed_mem[embed_raddr];
        norm_q  <= norm_mem[norm_raddr];
        cos_q   <= cos_mem[cos_raddr];
        sin_q   <= sin_mem[sin_raddr];
        if (k_we) kmem[k_waddr] <= k_wdata;
        k_q <= kmem[k_raddr];
        if (v_we) vmem[v_waddr] <= v_wdata;
        v_q <= vmem[v_raddr];
    end

    logic signed [31:0] inv_r;
    logic sqrt_done;
    q16_sqrt u_sqrt (
        .clk(clk), .rst_n(rst_n), .start(sqrt_start), .var_q(var64),
        .inv(inv_r), .root(), .done(sqrt_done)
    );

    // One divider, shared by quant, dequant and the softmax weight.
    // Each used to inline div_r64, and each of those is a combinational
    // 64-bit divider (L-31). Operands are registered on the start cycle;
    // q16_div samples them the cycle after start.
    logic                 cdiv_start, cdiv_round, cdiv_done, cdiv_busy;
    logic signed [63:0]   cdiv_n, cdiv_d, cdiv_q;
    q16_div u_div (
        .clk(clk), .rst_n(rst_n), .start(cdiv_start), .round(cdiv_round),
        .n(cdiv_n), .d(cdiv_d), .q(cdiv_q), .busy(cdiv_busy), .done(cdiv_done)
    );

    // Serial weight read: one trit per cycle (P=1). LUT vs BRAM studies use
    // P-wide storage (weight_storage_*_p.sv) at matched read parallelism (ADR-041).
    wire [1:0] trit;
    wire [2:0] ir3 = i[8:6];
    wire [8:0] ir_gc = gc8 ? {3'b0, ir3, 3'b0} : {4'b0, ir3, 2'b0};
    wire [8:0] macro_i = mbase + ir_gc + {5'b0, j[7:5]};
    wire [10:0] waddr = {i[5:0], j[4:0]};
    weight_rom u_w (.macro_i(macro_i), .addr(waddr), .trit(trit));

    logic op_start, op_busy, op_done;
    logic [31:0] op_issue_cycles, op_drain_cycles;
    localparam bit USE_OP_ENGINE = (PROJ_P > 1);
    generate
        if (PROJ_P > 1) begin : g_op_eng
            proj_op_engine #(
                .P(PROJ_P),
                .MAX_IO(256),
                .STORAGE_STYLE(PROJ_STORAGE_STYLE)
            ) u_proj_op (
                .clk(clk),
                .rst_n(rst_n),
                .start(op_start),
                .busy(op_busy),
                .done(op_done),
                .mbase(mbase),
                .gc8(gc8),
                .n_in(n_in),
                .n_out(n_out),
                .qmem(qmem),
                .acc_mem(acc_mem),
                .op_issue_cycles(op_issue_cycles),
                .op_drain_cycles(op_drain_cycles)
            );
        end else begin : g_no_op_eng
            assign op_busy = 1'b0;
            assign op_done = 1'b0;
            assign op_issue_cycles = '0;
            assign op_drain_cycles = '0;
        end
    endgenerate

    wire signed [31:0] q_sx = {{24{qmem[i[7:0]][7]}}, qmem[i[7:0]]};
    wire signed [31:0] acc_next =
        (trit == 2'b01) ? (acc + q_sx) :
        (trit == 2'b10) ? (acc - q_sx) : acc;

    wire [11:0] layer640 = {10'd0, layer} * 12'd640;
    wire [8:0] layer80 = ({7'd0, layer} << 6) + ({7'd0, layer} << 4);
    wire [8:0] pos_next = {1'b0, pos} + 9'd1;
    wire [4:0] scale_idx = {3'b0, layer} * 5'd7 + {2'b0, which};
    wire signed [31:0] scale_q = signed'(scale_mem[scale_idx]);

    function automatic signed [31:0] qabs(input signed [31:0] v);
        qabs = (v < 0) ? -v : v;
    endfunction

    function automatic signed [31:0] src_at(input logic [8:0] idx);
        if (rms_src == 2'd0) src_at = xa[idx[6:0]];
        else if (rms_src == 2'd1) src_at = xb[idx[6:0]];
        else src_at = hb[idx[7:0]];
    endfunction

    function automatic [6:0] rot_idx(input logic [6:0] idx);
        logic [6:0] base;
        begin
            base = {idx[6:5], 5'b0};
            if (idx[4]) rot_idx = base + {2'b0, idx[3:0]};
            else        rot_idx = base + 7'd16 + {2'b0, idx[3:0]};
        end
    endfunction

    function automatic [16:0] kv_addr(
        input logic [1:0] ly,
        input logic [7:0] tp,
        input logic [6:0] elem
    );
        kv_addr = (({15'd0, ly} * 17'd160 + {9'd0, tp}) * 17'd128) + {10'd0, elem};
    endfunction

    function automatic signed [31:0] expq(input signed [31:0] x);
        logic [8:0] eidx;
        begin
            if (x >= 0) expq = ONE_Q;
            else if (x <= NEG_EXP_LIM) expq = '0;
            else begin
                eidx = (-x) >> 12;
                if (eidx > 9'd256) eidx = 9'd256;
                expq = signed'(exp_mem[eidx]);
            end
        end
    endfunction

    wire signed [31:0] rope_x = xb[i[6:0]];
    wire signed [31:0] rope_other = xb[rot_idx(i[6:0])];
    wire signed [31:0] rope_rot = i[4] ? rope_other : -rope_other;
    wire signed [31:0] rope_val = mul_q(rope_x, signed'(cos_q)) + mul_q(rope_rot, signed'(sin_q));
    wire signed [31:0] dot_plus = dot + mul_q(xd[{head, lane}], signed'(k_q));
    wire signed [31:0] den_use = (den == 0) ? 32'sd1 : den;
    // p_now used to be div_r32(exps[t]*ONE_Q, den). That quotient is cdiv_q
    // by the time S_MIX2 runs.
    wire signed [31:0] mix_plus = acc + mul_q(signed'(cdiv_q[31:0]), signed'(v_q));
    wire signed [31:0] log_plus = acc + mul_q(hb[i[6:0]], signed'(embed_q));
    wire signed [31:0] exp_now = expq(scores[i[7:0]] - mx);

    task automatic go_stage(input logic [4:0] stg);
        begin
            stage <= stg;
            i <= '0;
            j <= '0;
            case (stg)
                5'd0: micro <= S_EMB0;
                5'd1: begin
                    nlen <= 9'd128; rms_src <= 2'd0; sh <= 4'd7;
                    norm_base <= layer640; sumsq <= '0; micro <= S_SUM;
                end
                5'd2: begin
                    n_in <= 9'd128; n_out <= 9'd128; mbase <= layer80;
                    gc8 <= 1'b0; which <= 3'd0; deq_xc <= 1'b0; amax <= '0; micro <= S_AMAX;
                end
                5'd3: micro <= S_RP0;
                5'd4: begin
                    n_in <= 9'd128; n_out <= 9'd128; mbase <= layer80 + 9'd8;
                    gc8 <= 1'b0; which <= 3'd1; deq_xc <= 1'b0; amax <= '0; micro <= S_AMAX;
                end
                5'd5: micro <= S_RP0;
                5'd6: begin
                    n_in <= 9'd128; n_out <= 9'd128; mbase <= layer80 + 9'd16;
                    gc8 <= 1'b0; which <= 3'd2; deq_xc <= 1'b0; amax <= '0; micro <= S_AMAX;
                end
                5'd7: micro <= S_V0;
                5'd8: begin
                    head <= '0; t <= '0; lane <= '0; dot <= '0; micro <= S_DOT0;
                end
                5'd9: begin
                    nlen <= 9'd128; rms_src <= 2'd1; sh <= 4'd7;
                    norm_base <= layer640 + 12'd128; sumsq <= '0; micro <= S_SUM;
                end
                5'd10: begin
                    n_in <= 9'd128; n_out <= 9'd128; mbase <= layer80 + 9'd24;
                    gc8 <= 1'b0; which <= 3'd3; deq_xc <= 1'b0; amax <= '0; micro <= S_AMAX;
                end
                5'd11: micro <= S_ADD;
                5'd12: begin
                    nlen <= 9'd128; rms_src <= 2'd0; sh <= 4'd7;
                    norm_base <= layer640 + 12'd256; sumsq <= '0; micro <= S_SUM;
                end
                5'd13: begin
                    n_in <= 9'd128; n_out <= 9'd256; mbase <= layer80 + 9'd32;
                    gc8 <= 1'b1; which <= 3'd4; deq_xc <= 1'b0; amax <= '0; micro <= S_AMAX;
                end
                5'd14: begin
                    n_in <= 9'd128; n_out <= 9'd256; mbase <= layer80 + 9'd48;
                    gc8 <= 1'b1; which <= 3'd5; deq_xc <= 1'b1; amax <= '0; micro <= S_AMAX;
                end
                5'd15: micro <= S_SQR;
                5'd16: begin
                    nlen <= 9'd256; rms_src <= 2'd2; sh <= 4'd8;
                    norm_base <= layer640 + 12'd384; sumsq <= '0; micro <= S_SUM;
                end
                5'd17: begin
                    n_in <= 9'd256; n_out <= 9'd128; mbase <= layer80 + 9'd64;
                    gc8 <= 1'b0; which <= 3'd6; deq_xc <= 1'b1; amax <= '0; micro <= S_AMAX;
                end
                5'd18: micro <= S_ADD;
                5'd19: micro <= S_LAYER;
                5'd20: begin
                    nlen <= 9'd128; rms_src <= 2'd0; sh <= 4'd7;
                    norm_base <= 12'd2560; sumsq <= '0; micro <= S_SUM;
                end
                5'd21: begin
                    acc <= '0; micro <= S_LOG0;
                end
                default: micro <= S_OUT;
            endcase
        end
    endtask

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            micro <= S_LOAD;
            stage <= '0;
            cyc <= '0;
            n_prompt <= '0;
            n_prompt_r <= '0;
            n_new_r <= '0;
            gen_count <= '0;
            pos <= '0;
            tok <= '0;
            layer <= '0;
            i <= '0;
            j <= '0;
            done <= 1'b0;
            s_axis_tready <= 1'b0;
            m_axis_tvalid <= 1'b0;
            m_axis_tlast <= 1'b0;
            m_axis_tdata <= '0;
            sqrt_start <= 1'b0;
            cdiv_start <= 1'b0;
            op_start <= 1'b0;
            k_we <= 1'b0;
            v_we <= 1'b0;
            out_i <= '0;
        end else begin
            cyc <= cyc + 32'd1;
            sqrt_start <= 1'b0;
            cdiv_start <= 1'b0;
            s_axis_tready <= 1'b0;
            k_we <= 1'b0;
            v_we <= 1'b0;
            case (micro)
                S_LOAD: begin
                    s_axis_tready <= 1'b1;
                    if (s_axis_tvalid && s_axis_tready && n_prompt < 9'd160) begin
                        prompt_mem[n_prompt[7:0]] <= s_axis_tdata;
                        done <= 1'b0;
                        if (s_axis_tlast) begin
                            s_axis_tready <= 1'b0;
                            n_prompt_r <= n_prompt + 9'd1;
                            n_new_r <= n_new;
                            tok <= (n_prompt == 0) ? s_axis_tdata : prompt_mem[0];
                            pos <= '0;
                            gen_count <= '0;
                            layer <= '0;
                            n_prompt <= '0;
                            go_stage(5'd0);
                        end else begin
                            n_prompt <= n_prompt + 9'd1;
                        end
                    end
                end
                S_EMB0: begin
                    embed_raddr <= {tok[4:0], i[6:0]};
                    micro <= S_EMB1;
                end
                S_EMB1: micro <= S_EMB2;
                S_EMB2: begin
                    xa[i[6:0]] <= signed'(embed_q);
                    if (i == 9'd127) go_stage(5'd1);
                    else begin
                        i <= i + 9'd1;
                        micro <= S_EMB0;
                    end
                end
                S_SUM: begin
                    sumsq <= sumsq + sx64(src_at(i)) * sx64(src_at(i));
                    if (i + 9'd1 == nlen) begin
                        i <= '0;
                        micro <= S_VAR;
                    end else i <= i + 9'd1;
                end
                S_VAR: begin
                    var64 <= (sumsq >> sh) + EPS_Q64;
                    micro <= S_SQRTGO;
                end
                S_SQRTGO: begin
                    sqrt_start <= 1'b1;
                    micro <= S_SQRTW;
                end
                S_SQRTW: if (sqrt_done) begin
                    i <= '0;
                    micro <= S_SCL0;
                end
                S_SCL0: begin
                    norm_raddr <= norm_base + {3'b0, i};
                    micro <= S_SCL1;
                end
                S_SCL1: micro <= S_SCL2;
                S_SCL2: begin
                    hb[i[7:0]] <= mul_q(mul_q(src_at(i), inv_r), signed'(norm_q));
                    if (i + 9'd1 == nlen) go_stage(stage + 5'd1);
                    else begin
                        i <= i + 9'd1;
                        micro <= S_SCL0;
                    end
                end
                S_AMAX: begin
                    if (qabs(hb[i[7:0]]) > amax) amax <= qabs(hb[i[7:0]]);
                    if (i + 9'd1 == n_in) begin
                        i <= '0;
                        micro <= S_QUANT;
                    end else i <= i + 9'd1;
                end
                S_QUANT: begin
                    if (amax == 0) begin
                        qmem[i[7:0]] <= '0;
                        if (i + 9'd1 == n_in) begin
                            i <= '0;
                            j <= '0;
                            acc <= '0;
                            if (USE_OP_ENGINE) begin
                                op_start <= 1'b1;
                                micro <= S_OPWAIT;
                            end else
                                micro <= S_MVM;
                        end else i <= i + 9'd1;
                    end else begin
                        cdiv_n <= sx64(hb[i[7:0]]) * 64'sd127;
                        cdiv_d <= sx64(amax);
                        cdiv_round <= 1'b1;
                        cdiv_start <= 1'b1;
                        micro <= S_QWAIT;
                    end
                end
                S_QWAIT: if (cdiv_done) begin
                    if (cdiv_q > 64'sd127) qmem[i[7:0]] <= 8'sd127;
                    else if (cdiv_q < -64'sd127) qmem[i[7:0]] <= -8'sd127;
                    else qmem[i[7:0]] <= cdiv_q[7:0];
                    if (i + 9'd1 == n_in) begin
                        i <= '0;
                        j <= '0;
                        acc <= '0;
                        if (USE_OP_ENGINE) begin
                            op_start <= 1'b1;
                            micro <= S_OPWAIT;
                        end else
                            micro <= S_MVM;
                    end else begin
                        i <= i + 9'd1;
                        micro <= S_QUANT;
                    end
                end
                S_OPWAIT: begin
                    op_start <= 1'b0;
                    if (op_done) micro <= S_DEQ;
                end
                S_MVM: begin
                    if (i + 9'd1 == n_in) begin
                        acc_mem[j[7:0]] <= acc_next;
                        acc <= '0;
                        i <= '0;
                        if (j + 9'd1 == n_out) begin
                            j <= '0;
                            micro <= S_DEQ;
                        end else j <= j + 9'd1;
                    end else begin
                        acc <= acc_next;
                        i <= i + 9'd1;
                    end
                end
                S_DEQ: begin
                    cdiv_n <= sx64(acc_mem[j[7:0]]) * sx64(scale_q) * sx64(amax);
                    cdiv_d <= 64'sd127;
                    cdiv_round <= 1'b1;
                    cdiv_start <= 1'b1;
                    micro <= S_DWAIT;
                end
                S_DWAIT: if (cdiv_done) begin
                    if (deq_xc) xc[j[7:0]] <= shr16(cdiv_q);
                    else        xb[j[7:0]] <= shr16(cdiv_q);
                    if (j + 9'd1 == n_out) go_stage(stage + 5'd1);
                    else begin
                        j <= j + 9'd1;
                        micro <= S_DEQ;
                    end
                end
                S_RP0: begin
                    cos_raddr <= {pos, 4'b0} + {8'b0, i[3:0]};
                    sin_raddr <= {pos, 4'b0} + {8'b0, i[3:0]};
                    micro <= S_RP1;
                end
                S_RP1: micro <= S_RP2;
                S_RP2: begin
                    if (stage == 5'd5) begin
                        k_we <= 1'b1;
                        k_waddr <= kv_addr(layer, pos, i[6:0]);
                        k_wdata <= rope_val;
                    end else xd[i[6:0]] <= rope_val;
                    if (i == 9'd127) go_stage(stage + 5'd1);
                    else begin
                        i <= i + 9'd1;
                        micro <= S_RP0;
                    end
                end
                S_V0: begin
                    v_we <= 1'b1;
                    v_waddr <= kv_addr(layer, pos, i[6:0]);
                    v_wdata <= xb[i[6:0]];
                    if (i == 9'd127) go_stage(stage + 5'd1);
                    else i <= i + 9'd1;
                end
                S_DOT0: begin
                    k_raddr <= kv_addr(layer, t, {head, lane});
                    micro <= S_DOT1;
                end
                S_DOT1: micro <= S_DOT2;
                S_DOT2: begin
                    if (lane == 5'd31) begin
                        scores[t] <= mul_q(dot_plus, ATTN_SCALE);
                        if (t == 8'd0 || mul_q(dot_plus, ATTN_SCALE) > mx)
                            mx <= mul_q(dot_plus, ATTN_SCALE);
                        dot <= '0;
                        lane <= '0;
                    if (t == pos) begin
                        i <= '0;
                        den <= '0;
                        t <= '0;
                        lane <= '0;
                        micro <= S_EXP;
                    end else begin
                            t <= t + 8'd1;
                            micro <= S_DOT0;
                        end
                    end else begin
                        dot <= dot_plus;
                        lane <= lane + 5'd1;
                        micro <= S_DOT0;
                    end
                end
                S_EXP: begin
                    exps_mem[i[7:0]] <= exp_now;
                    den <= den + exp_now;
                    // head stays: the next head's dot already advanced it, and
                    // this softmax belongs to that head.
                    if (i == {1'b0, pos}) begin
                        t <= '0;
                        lane <= '0;
                        acc <= '0;
                        micro <= S_MIX0;
                    end else i <= i + 9'd1;
                end
                S_MIX0: begin
                    v_raddr <= kv_addr(layer, t, {head, lane});
                    cdiv_n <= sx64(exps_mem[t]) * sx64(ONE_Q);
                    cdiv_d <= sx64(den_use);
                    cdiv_round <= 1'b1;
                    cdiv_start <= 1'b1;
                    micro <= S_MIX1;
                end
                S_MIX1: micro <= S_MWAIT;
                S_MWAIT: if (cdiv_done) micro <= S_MIX2;
                S_MIX2: begin
                    if (t == pos) begin
                        xb[{head, lane}] <= mix_plus;
                        acc <= '0;
                        t <= '0;
                        if (lane == 5'd31) begin
                            lane <= '0;
                            if (head == 2'd3) go_stage(5'd9);
                            else begin
                                head <= head + 2'd1;
                                dot <= '0;
                                micro <= S_DOT0;
                            end
                        end else begin
                            lane <= lane + 5'd1;
                            micro <= S_MIX0;
                        end
                    end else begin
                        acc <= mix_plus;
                        t <= t + 8'd1;
                        micro <= S_MIX0;
                    end
                end
                S_ADD: begin
                    if (stage == 5'd18) xa[i[6:0]] <= xa[i[6:0]] + xc[i[6:0]];
                    else                 xa[i[6:0]] <= xa[i[6:0]] + xb[i[6:0]];
                    if (i == 9'd127) go_stage(stage + 5'd1);
                    else i <= i + 9'd1;
                end
                S_SQR: begin
                    if (xb[i[7:0]] < 0) hb[i[7:0]] <= '0;
                    else hb[i[7:0]] <= mul_q(mul_q(xb[i[7:0]], xb[i[7:0]]), xc[i[7:0]]);
                    if (i == 9'd255) go_stage(5'd16);
                    else i <= i + 9'd1;
                end
                S_LOG0: begin
                    embed_raddr <= {j[4:0], i[6:0]};
                    micro <= S_LOG1;
                end
                S_LOG1: micro <= S_LOG2;
                S_LOG2: begin
                    if (i == 9'd127) begin
                        logits[j[4:0]] <= log_plus;
                        if (j == 0 || log_plus > best) begin
                            best <= log_plus;
                            argmax <= j[4:0];
                        end
                        acc <= '0;
                        i <= '0;
                        if (j == 9'd31) begin
                            j <= '0;
                            out_i <= '0;
                            micro <= S_OUT;
                        end else begin
                            j <= j + 9'd1;
                            micro <= S_LOG0;
                        end
                    end else begin
                        acc <= log_plus;
                        i <= i + 9'd1;
                        micro <= S_LOG0;
                    end
                end
                S_OUT: begin
                    if (!m_axis_tvalid) begin
                        m_axis_tdata <= logits[out_i[4:0]];
                        m_axis_tvalid <= 1'b1;
                        m_axis_tlast <= (out_i == 8'd31);
                    end else if (m_axis_tready) begin
                        m_axis_tvalid <= 1'b0;
                        if (out_i == 8'd31) begin
                            out_i <= '0;
                            micro <= S_STEP;
                        end else out_i <= out_i + 8'd1;
                    end
                end
                S_STEP: begin
                    if (pos_next < n_prompt_r) begin
                        pos <= pos_next[7:0];
                        tok <= prompt_mem[pos_next[7:0]];
                        layer <= '0;
                        go_stage(5'd0);
                    end else if (gen_count < n_new_r && pos_next < 9'd160) begin
                        pos <= pos_next[7:0];
                        tok <= {3'b0, argmax};
                        gen_count <= gen_count + 8'd1;
                        layer <= '0;
                        go_stage(5'd0);
                    end else begin
                        done <= 1'b1;
                        n_prompt <= '0;
                        micro <= S_LOAD;
                    end
                end
                S_LAYER: begin
                    if (int'(layer) == NLAY - 1) go_stage(5'd20);
                    else begin
                        layer <= layer + 2'd1;
                        micro <= S_LAYER2;
                    end
                end
                S_LAYER2: go_stage(5'd1);
                default: micro <= S_LOAD;
            endcase
        end
    end

    assign dbg_ph = micro;
    assign dbg_stage = stage;
    assign dbg_pos = pos;
    assign dbg_cyc = cyc;

    assign core_output_stall = m_axis_tvalid && !m_axis_tready;
    assign core_division_active =
        (micro == S_SQRTW && !sqrt_done) ||
        (micro == S_QWAIT && !cdiv_done) ||
        (micro == S_DWAIT && !cdiv_done) ||
        (micro == S_MWAIT && !cdiv_done) ||
        cdiv_busy;

    always_comb begin
        core_exclusive_sel = 4'd13;
        case (micro)
            S_LOAD: core_exclusive_sel = 4'd0;
            S_EMB0, S_EMB1, S_EMB2: core_exclusive_sel = 4'd1;
            S_SUM, S_VAR, S_SQRTGO, S_SCL0, S_SCL1, S_SCL2: core_exclusive_sel = 4'd2;
            S_AMAX, S_QUANT: core_exclusive_sel = 4'd3;
            S_MVM: core_exclusive_sel = 4'd4;
            S_OPWAIT: core_exclusive_sel = 4'd5;
            S_DEQ: core_exclusive_sel = 4'd6;
            S_RP0, S_RP1, S_RP2, S_V0, S_DOT0, S_DOT1, S_DOT2, S_EXP,
            S_MIX0, S_MIX1, S_MIX2: core_exclusive_sel = 4'd7;
            S_ADD, S_SQR: core_exclusive_sel = 4'd9;
            S_LOG0, S_LOG1, S_LOG2: core_exclusive_sel = 4'd10;
            S_OUT: core_exclusive_sel = 4'd11;
            S_STEP, S_LAYER, S_LAYER2: core_exclusive_sel = 4'd13;
            default: core_exclusive_sel = 4'd13;
        endcase
    end

`ifdef VERILATOR
    st_e micro_q;
    logic [4:0] stage_q;
    always_ff @(posedge clk) begin
        if (rst_n && $test$plusargs("trace")) begin
            if (stage != stage_q)
                $display("STAGE %0d cyc %0d xa0 %0d hb0 %0d xb0 %0d xc0 %0d amax %0d tok %0d",
                    stage, cyc, xa[0], hb[0], xb[0], xc[0], amax, tok);
        end
        micro_q <= micro;
        stage_q <= stage;
    end
`endif
endmodule
`default_nettype wire
