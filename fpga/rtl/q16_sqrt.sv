// 32-step integer sqrt of a Q32.32 variance, then one Newton step, then
// round-to-nearest 1/s2. Same sequence as fpga/fixed.py rsqrt_q32.
// The two divisions are q16_div (unsigned var/s, then div_r64). A
// combinational 64-bit `/` here is what packed to extra LUT1s (L-31).
`default_nettype none
module q16_sqrt (
  input  logic                 clk,
  input  logic                 rst_n,
  input  logic                 start,
  input  logic [63:0]          var_q,
  output logic signed [31:0]   inv,
  output logic [31:0]          root,
  output logic                 done
);
  logic                 running;
  logic [5:0]           scnt;
  logic [31:0]          res, bitv, s_r;
  logic [63:0]          var_r;
  logic [1:0]           phase;
  logic                 sd_start, sd_round, div_done;
  logic signed [63:0]   sd_n, sd_d, div_q;

  q16_div u_div (
    .clk(clk), .rst_n(rst_n), .start(sd_start), .round(sd_round),
    .n(sd_n), .d(sd_d), .q(div_q), .busy(), .done(div_done)
  );

  always_ff @(posedge clk or negedge rst_n) begin
    logic [32:0] trial;
    logic [63:0] prod, s2;
    logic [31:0] s_calc;
    if (!rst_n) begin
      running <= 1'b0;
      done <= 1'b0;
      scnt <= '0;
      res <= '0;
      bitv <= '0;
      var_r <= '0;
      s_r <= '0;
      phase <= '0;
      sd_start <= 1'b0;
      sd_round <= 1'b0;
      sd_n <= '0;
      sd_d <= '0;
      inv <= '0;
      root <= '0;
    end else begin
      done <= 1'b0;
      sd_start <= 1'b0;
      if (start && !running) begin
        running <= 1'b1;
        res <= '0;
        bitv <= 32'h8000_0000;
        scnt <= '0;
        phase <= '0;
        var_r <= (var_q == 0) ? 64'd1 : var_q;
      end else if (running && scnt < 6'd32) begin
        trial = {1'b0, res} + {1'b0, bitv};
        prod = {32'b0, trial[31:0]} * {32'b0, trial[31:0]};
        if (trial != 0 && !trial[32] && prod <= var_r)
          res <= trial[31:0];
        bitv <= bitv >> 1;
        scnt <= scnt + 6'd1;
      end else if (running && phase == 2'd0) begin
        s_calc = (res == 0) ? 32'd1 : res;
        s_r <= s_calc;
        sd_n <= var_r;
        sd_d <= {32'b0, s_calc};
        sd_round <= 1'b0;
        sd_start <= 1'b1;
        phase <= 2'd1;
      end else if (running && phase == 2'd1 && div_done) begin
        s2 = ({32'b0, s_r} + div_q) >> 1;
        if (s2 == 0) s2 = 64'd1;
        sd_n <= 64'h1_0000_0000;
        sd_d <= signed'(s2);
        sd_round <= 1'b1;
        sd_start <= 1'b1;
        phase <= 2'd2;
      end else if (running && phase == 2'd2 && div_done) begin
        inv <= div_q[31:0];
        root <= s_r;
        running <= 1'b0;
        done <= 1'b1;
        phase <= 2'd0;
      end
    end
  end
endmodule
`default_nettype wire
