// Sequential stand-in for div_r64 in q16_funcs.svh.
//
// The combinational 64-bit divider is what blew the xc7a200t pack:
// Yosys turns `/` into an array of CARRY4s, and nextpnr-xilinx then
// adds a LUT1 for every carry S/DI it cannot absorb (L-30, L-31).
// One restoring divider does the same arithmetic in eight cycles.
//
// round=1 matches div_r64 (ties away from zero, d==0 yields 0).
// round=0 is an unsigned divide of the bit patterns. d==0 yields 0
// there too; the sqrt caller never divides by zero.
`default_nettype none
module q16_div (
  input  logic                 clk,
  input  logic                 rst_n,
  input  logic                 start,
  input  logic                 round,
  input  logic signed [63:0]   n,
  input  logic signed [63:0]   d,
  output logic signed [63:0]   q,
  output logic                 busy,
  output logic                 done
);
  logic [63:0] num_r, den_r, quot;
  logic [64:0] rem;
  logic        neg_r;
  logic [6:0]  left;

  always_ff @(posedge clk or negedge rst_n) begin
    logic signed [63:0] nn, dd, half, num;
    logic signed [63:0] ua, ub;
    logic neg, op_neg;
    logic [64:0] rem_b, sh;
    logic [63:0] num_b, quot_b;
    integer k;
    if (!rst_n) begin
      q <= '0;
      busy <= 1'b0;
      done <= 1'b0;
      num_r <= '0;
      den_r <= '0;
      quot <= '0;
      rem <= '0;
      neg_r <= 1'b0;
      left <= '0;
    end else begin
      done <= 1'b0;
      if (start && !busy) begin
        nn = n;
        dd = d;
        neg = 1'b0;
        if (round && d != 0) begin
          if (dd < 0) begin
            dd = -dd;
            nn = -nn;
          end
          half = dd >>> 1;
          if (nn >= 0) begin
            num = nn + half;
            neg = 1'b0;
          end else begin
            num = (-nn) + half;
            neg = 1'b1;
          end
          // Signed truncating division of num/dd, then the sign from above.
          // Absolute value wraps at 64'h8000_0000_0000_0000, matching `-`.
          op_neg = neg ^ (num < 0) ^ (dd < 0);
          ua = (num < 0) ? -num : num;
          ub = (dd < 0) ? -dd : dd;
        end else begin
          op_neg = 1'b0;
          ua = n;
          ub = d;
        end
        if (d == 0 || ub == 0) begin
          q <= '0;
          done <= 1'b1;
          busy <= 1'b0;
        end else begin
          num_r <= ua;
          den_r <= ub;
          neg_r <= op_neg;
          rem <= '0;
          quot <= '0;
          left <= 7'd64;
          busy <= 1'b1;
        end
      end else if (busy) begin
        rem_b = rem;
        num_b = num_r;
        quot_b = quot;
        for (k = 0; k < 8; k = k + 1) begin
          sh = {rem_b[63:0], num_b[63]};
          num_b = num_b << 1;
          if (sh >= {1'b0, den_r}) begin
            rem_b = sh - {1'b0, den_r};
            quot_b = {quot_b[62:0], 1'b1};
          end else begin
            rem_b = sh;
            quot_b = {quot_b[62:0], 1'b0};
          end
        end
        rem <= rem_b;
        num_r <= num_b;
        quot <= quot_b;
        if (left <= 7'd8) begin
          q <= neg_r ? -$signed(quot_b) : $signed(quot_b);
          busy <= 1'b0;
          done <= 1'b1;
          left <= '0;
        end else begin
          left <= left - 7'd8;
        end
      end
    end
  end
endmodule
`default_nettype wire
