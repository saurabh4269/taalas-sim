// Board oscillator to the core clock.
//
// The AC701 EMCCLK pin is 90 MHz (11.111 ns). This divides it by 4, so
// the core clock is 22.5 MHz and its period is 44.444 ns. 90/25 is not
// an integer, so this is not a 40 ns clock. The 40 ns period used by the
// ROM comparison is a timing constraint, not this pin.
`default_nettype none
module board_clk_div (
    input  logic board_clk,
    input  logic rst,
    output logic core_clk
);
    logic [1:0] phase;
    always_ff @(posedge board_clk or posedge rst) begin
        if (rst) begin
            phase <= 2'd0;
            core_clk <= 1'b0;
        end else if (phase == 2'd1) begin
            phase <= 2'd0;
            core_clk <= ~core_clk;
        end else begin
            phase <= phase + 2'd1;
        end
    end
endmodule
`default_nettype wire
