// Output-parallel (OP) projection multiply: broadcast activation x_i to P accumulators.
// P=1 matches chip_core serial scheduling (one weight per cycle, combinational ROM).
// P>1 uses registered proj_layer_store (one extra cycle per input row per group).
`default_nettype none

module proj_op_engine #(
    parameter int P = 1,
    parameter int MAX_IO = 256,
    parameter int STORAGE_STYLE = 0
) (
    input  wire                     clk,
    input  wire                     rst_n,
    input  wire                     start,
    output logic                    busy,
    output logic                    done,
    input  wire [8:0]               mbase,
    input  wire                     gc8,
    input  wire [8:0]               n_in,
    input  wire [8:0]               n_out,
    input  wire signed [7:0]        qmem [0:MAX_IO-1],
    output logic signed [31:0]      acc_mem [0:MAX_IO-1],
    output logic [31:0]             op_issue_cycles,
    output logic [31:0]             op_drain_cycles
);
    if (P < 1) begin : g_p0
        initial $fatal(1, "proj_op_engine: P must be >= 1");
    end
    if (MAX_IO % P != 0) begin : g_align
        initial $fatal(1, "proj_op_engine: MAX_IO must divide P");
    end

    typedef enum logic [2:0] {
        ST_IDLE,
        ST_INIT_GRP,
        ST_ROW,
        ST_WAIT, // P>1 only: wait for registered trit_pack
        ST_COMMIT,
        ST_FINISH
    } st_e;

    st_e state;
    logic [8:0] gi, ii;
    logic [8:0] n_groups;
    logic signed [31:0] acc_lane [0:127];
    logic [2*P-1:0] trit_pack_r;
    logic [8:0] act_i;
    logic [8:0] j_base;

    integer lane;

    function automatic logic signed [31:0] trit_contrib(
        input logic [1:0] trit,
        input logic signed [7:0] act
    );
        case (trit)
            2'b01:   trit_contrib = act;
            2'b10:   trit_contrib = -act;
            default: trit_contrib = '0;
        endcase
    endfunction

    function automatic logic signed [7:0] q_at(input logic [8:0] idx);
        q_at = qmem[idx[8:0]];
    endfunction

    wire [8:0] col0 = gi * P;
    wire [2:0] ir3 = act_i[8:6];
    wire [8:0] ir_gc = gc8 ? {3'b0, ir3, 3'b0} : {4'b0, ir3, 2'b0};
    wire [8:0] serial_macro = mbase + ir_gc + {5'b0, col0[7:5]};
    wire [10:0] serial_waddr = {act_i[5:0], col0[4:0]};
    wire [1:0] serial_trit;

    weight_rom u_serial_rom (
        .macro_i(P == 1 ? serial_macro : 9'd0),
        .addr(P == 1 ? serial_waddr : 11'd0),
        .trit(serial_trit)
    );

    wire [2*P-1:0] trit_pack_comb;
    logic store_valid;

    proj_layer_store #(.P(P), .STORAGE_STYLE(STORAGE_STYLE)) u_store (
        .clk(clk),
        .mbase(mbase),
        .gc8(gc8),
        .n_in(n_in),
        .i_row(act_i),
        .g_grp(gi),
        .trit_pack(trit_pack_comb),
        .valid(store_valid)
    );

    always_ff @(posedge clk) begin
        trit_pack_r <= trit_pack_comb;
    end

    always_comb begin
        n_groups = n_out / P;
        j_base = gi * P;
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= ST_IDLE;
            busy <= 1'b0;
            done <= 1'b0;
            gi <= '0;
            ii <= '0;
            act_i <= '0;
            op_issue_cycles <= '0;
            op_drain_cycles <= '0;
            for (lane = 0; lane < MAX_IO; lane = lane + 1)
                acc_mem[lane] <= '0;
            for (lane = 0; lane < 128; lane = lane + 1)
                acc_lane[lane] <= '0;
        end else begin
            done <= 1'b0;
            if (start && state == ST_IDLE) begin
                state <= ST_INIT_GRP;
                busy <= 1'b1;
                gi <= '0;
                ii <= '0;
                act_i <= '0;
                op_issue_cycles <= '0;
                op_drain_cycles <= '0;
            end else if (busy) begin
                unique case (state)
                    ST_INIT_GRP: begin
                        for (lane = 0; lane < P; lane = lane + 1)
                            acc_lane[lane] <= '0;
                        ii <= '0;
                        act_i <= '0;
                        state <= ST_ROW;
                    end
                    ST_ROW: begin
                        op_issue_cycles <= op_issue_cycles + 32'd1;
                        if (P == 1) begin
                            acc_lane[0] <= acc_lane[0] + trit_contrib(serial_trit, q_at(act_i));
                            if (ii + 9'd1 == n_in) begin
                                ii <= '0;
                                state <= ST_COMMIT;
                            end else begin
                                ii <= ii + 9'd1;
                                act_i <= act_i + 9'd1;
                            end
                        end else begin
                            state <= ST_WAIT;
                        end
                    end
                    ST_WAIT: begin
                        for (lane = 0; lane < P; lane = lane + 1)
                            acc_lane[lane] <= acc_lane[lane] +
                                trit_contrib(trit_pack_r[2*lane +: 2], q_at(act_i));
                        if (ii + 9'd1 == n_in) begin
                            ii <= '0;
                            state <= ST_COMMIT;
                        end else begin
                            ii <= ii + 9'd1;
                            act_i <= act_i + 9'd1;
                            state <= ST_ROW;
                        end
                    end
                    ST_COMMIT: begin
                        op_drain_cycles <= op_drain_cycles + 32'd1;
                        for (lane = 0; lane < P; lane = lane + 1)
                            acc_mem[j_base + lane] <= acc_lane[lane];
                        if (gi + 9'd1 == n_groups) begin
                            state <= ST_FINISH;
                        end else begin
                            gi <= gi + 9'd1;
                            state <= ST_INIT_GRP;
                        end
                    end
                    ST_FINISH: begin
                        busy <= 1'b0;
                        done <= 1'b1;
                        state <= ST_IDLE;
                    end
                    default: state <= ST_IDLE;
                endcase
            end
        end
    end
endmodule

`default_nettype wire