// Legacy board_clk/4 divider (Verilator and non-Nexys wrappers).
// Nexys Video production images use nexys_clk_shell (MMCM B25/B20/B12P5, S0 §11.2).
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
