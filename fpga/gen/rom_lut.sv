`default_nettype none
module rom_lut #(parameter int GR=1, GC=1, MR=64, MC=32,
                 parameter logic [GR*MR*GC*MC-1:0] WPOS = '0,
                 parameter logic [GR*MR*GC*MC-1:0] WNEG = '0)
(input logic [GR*MR-1:0] wl, input logic pre_n,
 output logic [GR*GC*MC-1:0] blp, output logic [GR*GC*MC-1:0] bln);
  localparam int M = GC*MC;
  for (genvar ir = 0; ir < GR; ir++) begin : g_r
    for (genvar c = 0; c < M; c++) begin : g_c
      logic [MR-1:0] cp, cn;
      for (genvar r = 0; r < MR; r++) begin : g_m
        assign cp[r] = WPOS[(ir*MR+r)*M + c];
        assign cn[r] = WNEG[(ir*MR+r)*M + c];
      end
      assign blp[ir*M+c] = ~(pre_n & |(wl[ir*MR +: MR] & cp));
      assign bln[ir*M+c] = ~(pre_n & |(wl[ir*MR +: MR] & cn));
    end
  end
endmodule
`default_nettype wire
