// q16_div against the combinational div_r64, and against unsigned `/`.
`default_nettype none
module div_tb (
  input logic clk
);
  logic rst_n, start, round, busy, done;
  logic signed [63:0] n, d, q;

  q16_div dut (
    .clk(clk), .rst_n(rst_n), .start(start), .round(round),
    .n(n), .d(d), .q(q), .busy(busy), .done(done)
  );

  function automatic signed [63:0] div_r64(input signed [63:0] n, input signed [63:0] d);
    logic signed [63:0] nn, dd, half;
    begin
      if (d == 0) begin
        div_r64 = 0;
      end else begin
        nn = n;
        dd = d;
        if (dd < 0) begin
          dd = -dd;
          nn = -nn;
        end
        half = dd >>> 1;
        if (nn >= 0)
          div_r64 = (nn + half) / dd;
        else
          div_r64 = -(((-nn) + half) / dd);
      end
    end
  endfunction

  logic [63:0] rng;
  integer i, guard, nvec, bad;
  logic signed [63:0] exp;
  logic [63:0] uexp;

  task automatic run_one(input logic rnd, input logic signed [63:0] nv, input logic signed [63:0] dv);
    begin
      n = nv;
      d = dv;
      round = rnd;
      start = 1'b1;
      @(posedge clk);
      start = 1'b0;
      guard = 0;
      while (!done && guard < 40) begin
        @(posedge clk);
        guard = guard + 1;
      end
      if (!done) begin
        $display("ERR timeout round %0d n %0d d %0d", rnd, nv, dv);
        $fatal(1);
      end
      if (rnd) begin
        exp = div_r64(nv, dv);
        if (q !== exp) begin
          bad = bad + 1;
          if (bad < 12)
            $display("ERR round n %0d d %0d got %0d exp %0d", nv, dv, q, exp);
        end
      end else if (dv != 0) begin
        uexp = $unsigned(nv) / $unsigned(dv);
        if ($unsigned(q) !== uexp) begin
          bad = bad + 1;
          if (bad < 12)
            $display("ERR udiv n %h d %h got %h exp %h", nv, dv, q, uexp);
        end
      end else if (q !== 0) begin
        bad = bad + 1;
      end
      nvec = nvec + 1;
      @(posedge clk);
    end
  endtask

  initial begin
    rst_n = 1'b0;
    start = 1'b0;
    round = 1'b1;
    n = '0;
    d = '0;
    rng = 64'h1234_5678_9abc_def1;
    nvec = 0;
    bad = 0;
    repeat (4) @(posedge clk);
    rst_n = 1'b1;
    @(posedge clk);

    run_one(1'b1, 64'sd0, 64'sd0);
    run_one(1'b1, 64'sd100, 64'sd0);
    run_one(1'b1, 64'sd0, 64'sd7);
    run_one(1'b1, 64'sd100, 64'sd7);
    run_one(1'b1, -64'sd100, 64'sd7);
    run_one(1'b1, 64'sd100, -64'sd7);
    run_one(1'b1, -64'sd100, -64'sd7);
    run_one(1'b1, 64'sd1, 64'sd1);
    run_one(1'b1, -64'sd1, 64'sd2);
    run_one(1'b1, 64'h1_0000_0000, 64'sd3);
    run_one(1'b1, 64'sh7fff_ffff_ffff_ffff, 64'sd3);
    run_one(1'b1, 64'sh8000_0000_0000_0000, 64'sd1);
    run_one(1'b1, 64'sh8000_0000_0000_0000, -64'sd1);
    run_one(1'b1, 64'sh8000_0000_0000_0000, 64'sd2);
    run_one(1'b1, 64'sh7fff_ffff_ffff_ffff, 64'sh4000_0000_0000_0000);
    run_one(1'b1, -64'sd127, 64'sd127);
    run_one(1'b0, 64'hffff_ffff_ffff_ffff, 64'h10);
    run_one(1'b0, 64'h8000_0000_0000_0000, 64'h3);
    run_one(1'b0, 64'h1_0000_0000, 64'h5);
    run_one(1'b0, 64'h0, 64'h1);
    run_one(1'b0, 64'h1234, 64'h0);

    for (i = 0; i < 400; i = i + 1) begin
      rng = rng ^ (rng << 13);
      rng = rng ^ (rng >> 7);
      rng = rng ^ (rng << 17);
      run_one(1'b1, $signed(rng), $signed(rng ^ 64'h9e37_79b9_7f4a_7c15));
      rng = rng ^ (rng << 13);
      rng = rng ^ (rng >> 7);
      rng = rng ^ (rng << 17);
      run_one(1'b0, $signed(rng), $signed(rng[31:0] == 0 ? 64'h1 : {32'b0, rng[31:0]}));
    end

    if (bad != 0) begin
      $display("FAIL %0d / %0d", bad, nvec);
      $fatal(1);
    end
    $display("div ok %0d", nvec);
    $finish;
  end
endmodule
`default_nettype wire
