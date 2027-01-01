`timescale 1ns/1ps
module smoke_ready;
    localparam int P = 8;
    logic clk, rst_n;
    initial clk = 0;
    always #5 clk = ~clk;
    // duplicate ports minimal...
endmodule
