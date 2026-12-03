// Q16.16 helpers shared by q16_unit and chip_core.
// Rounding matches fpga/fixed.py: ties away from zero, arithmetic shift
// done on a non-negative magnitude.

function automatic signed [63:0] sx64(input signed [31:0] v);
  sx64 = {{32{v[31]}}, v};
endfunction

function automatic signed [31:0] shr16(input signed [63:0] n);
  logic [63:0] mag;
  logic [63:0] shifted;
  begin
    if (n >= 0) mag = n + 64'sd32768;
    else mag = (-n) + 64'sd32768;
    shifted = mag >> 16;
    if (n >= 0) shr16 = signed'(shifted[31:0]);
    else shr16 = -signed'(shifted[31:0]);
  end
endfunction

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

function automatic signed [31:0] div_r32(input signed [63:0] n, input signed [63:0] d);
  logic signed [63:0] q;
  begin
    q = div_r64(n, d);
    div_r32 = q[31:0];
  end
endfunction

function automatic signed [31:0] mul_q(input signed [31:0] a, input signed [31:0] b);
  mul_q = shr16(sx64(a) * sx64(b));
endfunction

function automatic signed [31:0] deq_q(
  input signed [31:0] acc,
  input signed [31:0] wscale,
  input signed [31:0] amax
);
  logic signed [63:0] prod;
  begin
    prod = sx64(acc) * sx64(wscale);
    prod = prod * sx64(amax);
    deq_q = shr16(div_r64(prod, 64'sd127));
  end
endfunction

function automatic signed [7:0] quant_one(input signed [31:0] v, input signed [31:0] amax);
  logic signed [63:0] q;
  begin
    if (amax == 0) begin
      quant_one = 0;
    end else begin
      q = div_r64(sx64(v) * 64'sd127, sx64(amax));
      if (q > 64'sd127) q = 64'sd127;
      else if (q < -64'sd127) q = -64'sd127;
      quant_one = q[7:0];
    end
  end
endfunction
