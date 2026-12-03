// FPGA timing derivative of Ankhdjet rtl/grid/cirom_grid_ctrl.sv
// Apache-2.0 © Mohnish Pai. The ASIC flow keeps the original file.
//
// Two changes, both cycle-count only: the byte stream values and order match
// the original controller.
//   * S_ACC walks groups of 8 columns. Each column's add/sub is a low-byte
//     add (with carry/borrow) followed by a high-byte add, so the carry
//     chain is 8 bits instead of ACC_W.
//   * result, result_valid, busy, and done are registered, so the result
//     byte mux is not a single-cycle path to the pin.
`default_nettype none

module cirom_grid_ctrl #(
    parameter int GRID_R = 2,
    parameter int GRID_C = 2,
    parameter int MR     = 8,
    parameter int MC     = 4,
    parameter int ACT_W  = 4,
    parameter int ACC_W  = 16,
    parameter int OUT_W  = 8
)(
    input  logic                 clk,
    input  logic                 rst_n,
    input  logic [7:0]           ui,
    input  logic                 act_wr,
    input  logic                 start,
    output logic [GRID_R*MR-1:0] wl,
    output logic                 pre_n,
    input  logic [GRID_R*(GRID_C*MC)-1:0] blp,
    input  logic [GRID_R*(GRID_C*MC)-1:0] bln,
    output logic [OUT_W-1:0]     result,
    output logic                 result_valid,
    output logic                 busy,
    output logic                 done
);
    localparam int N     = GRID_R * MR;
    localparam int M     = GRID_C * MC;
    localparam int NB    = 2 * M;
    localparam int MB    = (N > 1) ? $clog2(N) : 1;
    localparam int GRP   = 8;
    localparam int NGRP  = (M + GRP - 1) / GRP;

    typedef enum logic [2:0] {
        S_IDLE, S_PRECHG, S_EVAL, S_SAMPLE, S_ACC, S_NEXT, S_SHIFT, S_DONE
    } state_t;
    state_t state, next;

    logic [N*ACT_W-1:0] act_mem;
    logic [MB-1:0]      act_ptr;
    integer w;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) act_ptr <= '0;
        else if (act_wr && state == S_IDLE) begin
            for (w = 0; w < N; w = w + 1)
                if (act_ptr == w[MB-1:0])
                    act_mem[w*ACT_W +: ACT_W] <= ui[ACT_W-1:0];
            act_ptr <= act_ptr + 1'b1;
        end else if (start && state == S_IDLE) act_ptr <= '0;
    end

    logic [MB-1:0]           row_g;
    logic [$clog2(GRID_R+1)-1:0] ir;
    logic [$clog2(MR)-1:0]   r_loc;
    logic [$clog2(M*GRID_R+1)-1:0] bl_base;
    logic [3:0]              cnt;
    logic [M-1:0]            pos_hit, neg_hit;
    logic signed [ACC_W-1:0] acc [0:M-1];
    logic [$clog2(NB)-1:0]   byte_q;
    wire  [ACT_W-1:0]        act_cur = act_mem[row_g*ACT_W +: ACT_W];
    wire                     last_row = (row_g == N[MB-1:0] - 1'b1);
    wire                     last_b   = (byte_q == NB[$clog2(NB)-1:0] - 1'b1);

    logic        acc_phase;
    logic [7:0]  acc_grp;
    logic [7:0]  lo_pipe [0:GRP-1];
    logic        cy_pipe [0:GRP-1];
    logic        sub_pipe [0:GRP-1];
    logic        active_pipe [0:GRP-1];
    wire [7:0] act8;
    generate
        if (ACT_W >= 8) begin : g_act8
            assign act8 = act_cur[7:0];
        end else begin : g_act8n
            assign act8 = {{(8 - ACT_W){1'b0}}, act_cur};
        end
    endgenerate

    function automatic [8:0] add9(input [7:0] a, input [7:0] b);
        add9 = {1'b0, a} + {1'b0, b};
    endfunction
    function automatic [8:0] sub9(input [7:0] a, input [7:0] b);
        sub9 = {1'b0, a} - {1'b0, b};
    endfunction
    function automatic [ACC_W-1:0] apply_hi(
        input logic [ACC_W-1:0] old,
        input logic [7:0] lo,
        input logic cy,
        input logic sub
    );
        logic [ACC_W-8-1:0] hi;
        begin
            hi = old[ACC_W-1:8];
            if (!sub) apply_hi = {hi + cy, lo};
            else      apply_hi = {hi - cy, lo};
        end
    endfunction

    integer i;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= S_IDLE; row_g <= '0; ir <= '0; r_loc <= '0;
            bl_base <= '0; cnt <= '0; byte_q <= '0;
            pos_hit <= '0; neg_hit <= '0;
            acc_phase <= 1'b0; acc_grp <= '0;
            for (i = 0; i < M; i = i + 1) acc[i] <= '0;
            for (i = 0; i < GRP; i = i + 1) active_pipe[i] <= 1'b0;
        end else begin
            state <= next;
            case (state)
                S_IDLE: if (start) begin
                    row_g <= '0; ir <= '0; r_loc <= '0; bl_base <= '0;
                    byte_q <= '0; cnt <= 4'd2;
                    acc_phase <= 1'b0; acc_grp <= '0;
                    for (i = 0; i < M; i = i + 1) acc[i] <= '0;
                end
                S_PRECHG: if (cnt == 0) cnt <= 4'd2; else cnt <= cnt - 1'b1;
                S_EVAL:   if (cnt != 0) cnt <= cnt - 1'b1;
                S_SAMPLE: begin
                    for (i = 0; i < M; i = i + 1) begin
                        pos_hit[i] <= ~blp[bl_base + i];
                        neg_hit[i] <= ~bln[bl_base + i];
                    end
                    acc_phase <= 1'b0;
                    acc_grp <= '0;
                end
                S_ACC: begin
                    if (acc_phase == 1'b0) begin
                        for (i = 0; i < GRP; i = i + 1) begin
                            if ((acc_grp * GRP + i) < M && pos_hit[acc_grp * GRP + i]) begin
                                {cy_pipe[i], lo_pipe[i]} <= add9(acc[acc_grp * GRP + i][7:0], act8);
                                sub_pipe[i] <= 1'b0;
                                active_pipe[i] <= 1'b1;
                            end else if ((acc_grp * GRP + i) < M && neg_hit[acc_grp * GRP + i]) begin
                                {cy_pipe[i], lo_pipe[i]} <= sub9(acc[acc_grp * GRP + i][7:0], act8);
                                sub_pipe[i] <= 1'b1;
                                active_pipe[i] <= 1'b1;
                            end else begin
                                active_pipe[i] <= 1'b0;
                            end
                        end
                        acc_phase <= 1'b1;
                    end else begin
                        for (i = 0; i < GRP; i = i + 1) begin
                            if (active_pipe[i] && (acc_grp * GRP + i) < M)
                                acc[acc_grp * GRP + i] <= apply_hi(
                                    acc[acc_grp * GRP + i], lo_pipe[i], cy_pipe[i], sub_pipe[i]);
                        end
                        acc_phase <= 1'b0;
                        if (acc_grp + 8'd1 < NGRP) acc_grp <= acc_grp + 8'd1;
                    end
                end
                S_NEXT: begin
                    row_g <= row_g + 1'b1;
                    cnt   <= 4'd2;
                    if (r_loc == MR[$clog2(MR)-1:0] - 1'b1) begin
                        r_loc   <= '0;
                        ir      <= ir + 1'b1;
                        bl_base <= bl_base + M[$clog2(M*GRID_R+1)-1:0];
                    end else begin
                        r_loc <= r_loc + 1'b1;
                    end
                end
                S_SHIFT: byte_q <= byte_q + 1'b1;
                default: ;
            endcase
        end
    end

    always_comb begin
        next = state;
        case (state)
            S_IDLE:   if (start) next = S_PRECHG;
            S_PRECHG: if (cnt == 0) next = S_EVAL;
            S_EVAL:   if (cnt == 0) next = S_SAMPLE;
            S_SAMPLE: next = S_ACC;
            S_ACC:    if (!(acc_phase == 1'b1 && acc_grp == NGRP - 1)) next = S_ACC;
                      else next = S_NEXT;
            S_NEXT:   if (last_row) next = S_SHIFT; else next = S_PRECHG;
            S_SHIFT:  if (last_b) next = S_DONE;
            S_DONE:   next = S_IDLE;
            default:  next = S_IDLE;
        endcase
    end

    wire reading = (state == S_PRECHG) || (state == S_EVAL) || (state == S_SAMPLE);
    always_comb begin
        wl = '0;
        if (reading) wl[row_g] = 1'b1;
    end
    assign pre_n = (state == S_PRECHG) ? 1'b0 : 1'b1;

    wire [$clog2(M)-1:0] acc_idx = byte_q[$clog2(NB)-1:1];
    wire                 acc_hi  = byte_q[0];
    wire signed [ACC_W-1:0] acc_sel = acc[acc_idx];
    wire [OUT_W-1:0] acc_lo_b = acc_sel[7:0];
    wire [OUT_W-1:0] acc_hi_b = {{(16-ACC_W){acc_sel[ACC_W-1]}}, acc_sel[ACC_W-1:8]};
    wire [OUT_W-1:0] result_c = acc_hi ? acc_hi_b : acc_lo_b;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            result <= '0;
            result_valid <= 1'b0;
            busy <= 1'b0;
            done <= 1'b0;
        end else begin
            result <= result_c;
            result_valid <= (state == S_SHIFT);
            busy <= (state != S_IDLE);
            done <= (state == S_DONE);
        end
    end
endmodule

`default_nettype wire
