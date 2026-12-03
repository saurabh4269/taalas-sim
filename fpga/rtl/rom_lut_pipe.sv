// Pipelined mask ROM for the FPGA rebuild of rom_lut.
// Two register stages, which the default controller timing can absorb:
//   * wl_q captures the one-hot wordline
//   * hp/hn capture four 16-input reductions of that wordline
// pre_n still forces both bitlines high. SAMPLE is at least two clocks
// after the wordline rises (one precharge plus one evaluate on the tile,
// longer on the grid), so the bitline the controller captures matches the
// combo ROM. cfg_bypass_pre would remove that slack and is not used.
`default_nettype none
module rom_lut_pipe #(
    parameter int GR = 1,
    parameter int GC = 1,
    parameter int MR = 64,
    parameter int MC = 32,
    parameter logic [GR*MR*GC*MC-1:0] WPOS = '0,
    parameter logic [GR*MR*GC*MC-1:0] WNEG = '0
)(
    input  logic clk,
    input  logic rst_n,
    input  logic [GR*MR-1:0] wl,
    input  logic pre_n,
    output logic [GR*GC*MC-1:0] blp,
    output logic [GR*GC*MC-1:0] bln
);
    localparam int M = GC * MC;
    logic [GR*MR-1:0] wl_q;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) wl_q <= '0;
        else        wl_q <= wl;
    end

    genvar ir, c, r;
    generate
        for (ir = 0; ir < GR; ir = ir + 1) begin : g_r
            for (c = 0; c < M; c = c + 1) begin : g_c
                logic [15:0] mp0, mp1, mp2, mp3;
                logic [15:0] mn0, mn1, mn2, mn3;
                logic [3:0] hp, hn;
                for (r = 0; r < 16; r = r + 1) begin : g_b
                    assign mp0[r] = WPOS[(ir*MR + r)*M + c];
                    assign mp1[r] = WPOS[(ir*MR + 16 + r)*M + c];
                    assign mp2[r] = WPOS[(ir*MR + 32 + r)*M + c];
                    assign mp3[r] = WPOS[(ir*MR + 48 + r)*M + c];
                    assign mn0[r] = WNEG[(ir*MR + r)*M + c];
                    assign mn1[r] = WNEG[(ir*MR + 16 + r)*M + c];
                    assign mn2[r] = WNEG[(ir*MR + 32 + r)*M + c];
                    assign mn3[r] = WNEG[(ir*MR + 48 + r)*M + c];
                end
                always_ff @(posedge clk or negedge rst_n) begin
                    if (!rst_n) begin
                        hp <= '0;
                        hn <= '0;
                    end else begin
                        hp[0] <= |(wl_q[ir*MR +: 16] & mp0);
                        hp[1] <= |(wl_q[ir*MR + 16 +: 16] & mp1);
                        hp[2] <= |(wl_q[ir*MR + 32 +: 16] & mp2);
                        hp[3] <= |(wl_q[ir*MR + 48 +: 16] & mp3);
                        hn[0] <= |(wl_q[ir*MR +: 16] & mn0);
                        hn[1] <= |(wl_q[ir*MR + 16 +: 16] & mn1);
                        hn[2] <= |(wl_q[ir*MR + 32 +: 16] & mn2);
                        hn[3] <= |(wl_q[ir*MR + 48 +: 16] & mn3);
                    end
                end
                assign blp[ir*M + c] = ~(pre_n & (|hp));
                assign bln[ir*M + c] = ~(pre_n & (|hn));
            end
        end
    endgenerate
endmodule
`default_nettype wire
