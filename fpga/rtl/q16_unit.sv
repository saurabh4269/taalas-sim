`default_nettype none
module q16_unit (
  input  logic                 clk,
  input  logic                 rst_n,
  input  logic signed [31:0]   a,
  input  logic signed [31:0]   b,
  input  logic signed [31:0]   c,
  input  logic signed [63:0]   n64,
  input  logic signed [63:0]   d64,
  input  logic                 sqrt_start,
  input  logic [63:0]          var_q,
  output logic signed [31:0]   y_mul,
  output logic signed [63:0]   y_div,
  output logic signed [31:0]   y_deq,
  output logic signed [7:0]    y_quant,
  output logic signed [31:0]   y_inv,
  output logic [31:0]          y_root,
  output logic                 sqrt_done
);
  `include "q16_funcs.svh"
  assign y_mul = mul_q(a, b);
  assign y_div = div_r64(n64, d64);
  assign y_deq = deq_q(a, b, c);
  assign y_quant = quant_one(a, b);
  q16_sqrt u_sqrt (
    .clk(clk), .rst_n(rst_n), .start(sqrt_start), .var_q(var_q),
    .inv(y_inv), .root(y_root), .done(sqrt_done)
  );
endmodule
`default_nettype wire
