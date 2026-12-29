// P-lane signed ternary partial products (S0 OP/IP schedules).
// Registers outputs one advancing stage after aligned {trit_pack, activation}
// for the same accepted transaction. Parent supplies stall via advance.
`default_nettype none

`ifdef WEIGHT_STORAGE_YOSYS_OOC
`ifndef NEXYS_FALLBACK_FLAT
(* keep_hierarchy = "yes" *)
`endif
`endif
module ternary_mac_p #(
    parameter int P = 1,
    parameter int ACT_W = 8,
    parameter int OUT_W = 32,
    parameter bit SCHEDULE_IP = 0
) (
    input  wire                          clk,
    input  wire                          rst_n,
    input  wire                          advance,
    input  wire                          in_valid,
    input  wire [2*P-1:0]                trit_pack,
    input  wire signed [ACT_W-1:0]       act_op,
    input  wire signed [ACT_W*P-1:0]     act_ip,
    output logic                         out_valid,
    output logic signed [OUT_W-1:0]      partial_sum_ip,
    output logic signed [OUT_W*P-1:0]    partial_lane_op
);
    function automatic logic signed [OUT_W-1:0] trit_contrib(
        input logic [1:0] trit,
        input logic signed [ACT_W-1:0] act
    );
        case (trit)
            2'b01:   trit_contrib = $signed(act);
            2'b10:   trit_contrib = -$signed(act);
            default: trit_contrib = '0;
        endcase
    endfunction

    function automatic logic signed [OUT_W*P-1:0] mac_op(
        input logic [2*P-1:0] trits,
        input logic signed [ACT_W-1:0] act
    );
        integer k;
        logic signed [OUT_W-1:0] lanes [0:P-1];
        begin
            for (k = 0; k < P; k = k + 1)
                lanes[k] = trit_contrib(trits[2*k +: 2], act);
            for (k = 0; k < P; k = k + 1)
                mac_op[OUT_W*k +: OUT_W] = lanes[k];
        end
    endfunction

    function automatic logic signed [OUT_W-1:0] mac_ip(
        input logic [2*P-1:0] trits,
        input logic signed [ACT_W*P-1:0] acts
    );
        integer k;
        logic signed [OUT_W-1:0] acc;
        begin
            acc = '0;
            for (k = 0; k < P; k = k + 1)
                acc = acc + trit_contrib(trits[2*k +: 2], acts[ACT_W*k +: ACT_W]);
            mac_ip = acc;
        end
    endfunction

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            out_valid <= 1'b0;
            partial_sum_ip <= '0;
            partial_lane_op <= '0;
        end else if (advance) begin
            out_valid <= in_valid;
            if (in_valid) begin
                if (SCHEDULE_IP) begin
                    partial_sum_ip <= mac_ip(trit_pack, act_ip);
                    partial_lane_op <= '0;
                end else begin
                    partial_sum_ip <= '0;
                    partial_lane_op <= mac_op(trit_pack, act_op);
                end
            end
        end
    end
endmodule

`default_nettype wire