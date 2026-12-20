// Reference model of the pre-W04 defect: registered trits paired with undelayed activations.
`default_nettype none

module ternary_mac_misaligned #(
    parameter int P = 1,
    parameter int ACT_W = 8,
    parameter int OUT_W = 32
) (
    input  wire                          clk,
    input  wire [2*P-1:0]                trit_pack,
    input  wire signed [ACT_W*P-1:0]     act_pack,
    output logic signed [OUT_W-1:0]      partial_sum,
    output logic                         valid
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

    integer k;
    logic signed [OUT_W-1:0] acc;

    always_ff @(posedge clk) begin
        acc = '0;
        for (k = 0; k < P; k = k + 1)
            acc = acc + trit_contrib(trit_pack[2*k +: 2], act_pack[ACT_W*k +: ACT_W]);
        partial_sum <= acc;
        valid <= 1'b1;
    end
endmodule

`default_nettype wire