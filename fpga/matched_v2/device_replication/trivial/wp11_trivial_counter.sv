`default_nettype none
module wp11_trivial_counter (
    input  wire clk,
    input  wire rst_n,
    output reg  [7:0] led
);
    always_ff @(posedge clk) begin
        if (!rst_n)
            led <= 8'h00;
        else
            led <= led + 8'd1;
    end
endmodule