#!/usr/bin/env python3
"""Emit fpga/gen/fpga_<block>_top.sv: the same controller RTL as the ASIC flow,
with the mask ROM replaced by a constant LUT array (what nextpnr maps to LUT4s).

Weights: the real 64x32 ternary chunk compiled from the trained tiny model
(runs/tiny/bundle/b0_down/r0_c0.wmat). Larger grids reuse that chunk, rolled
by (chunk_row*8+chunk_col) rows, so every chunk differs. This is a synthesis
vehicle for area/fmax, not the bit-exact model; bit-exactness is the Verilator run.
Bitline contract matches cirom_array_beh: +1 pulls blp low, -1 pulls bln low,
pre_n=0 leaves everything high.
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
WMAT = ROOT / "runs/tiny/bundle/b0_down/r0_c0.wmat"
OUT = Path(__file__).resolve().parent / "gen"
MR, MC = 64, 32


def chunk():
    rows = [l.strip() for l in WMAT.read_text().splitlines() if l.strip()]
    assert len(rows) == MR and all(len(r) == MC for r in rows), (len(rows), len(rows[0]))
    return rows


def matrix(gr, gc):
    base = chunk()
    rows = []
    for ir in range(gr):
        for r in range(MR):
            line = ""
            for ic in range(gc):
                line += base[(r + ir * 8 + ic) % MR]
            rows.append(line)
    return rows  # (gr*MR) rows x (gc*MC) cols


def bits(rows, ch):
    # flat index (row*M + col) -> bit; emitted MSB-first so index 0 is the LSB
    s = "".join("1" if c == ch else "0" for r in rows for c in r)
    return s[::-1]


ROM = """`default_nettype none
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
"""


def lit(n, s):
    return f"{n}'b{s}"


def top(name, gr, gc, acc_w, act_w):
    rows = matrix(gr, gc)
    n = gr * MR * gc * MC
    return f"""`default_nettype none
module {name} (input logic clk, rst_n, input logic [7:0] ui, input logic act_wr, start,
  output logic [7:0] result, output logic result_valid, busy, done);
  localparam int N = {gr*MR}, M = {gc*MC};
  logic [N-1:0] wl; logic pre_n;
  logic [{gr*gc*MC}-1:0] blp, bln;
  rom_lut #(.GR({gr}), .GC({gc}), .MR({MR}), .MC({MC}),
    .WPOS({lit(n, bits(rows, '+'))}),
    .WNEG({lit(n, bits(rows, '-'))})) u_rom (.wl(wl), .pre_n(pre_n), .blp(blp), .bln(bln));
  cirom_grid_ctrl #(.GRID_R({gr}), .GRID_C({gc}), .MR({MR}), .MC({MC}), .ACT_W({act_w}), .ACC_W({acc_w})) u_ctrl (
    .clk(clk), .rst_n(rst_n), .ui(ui), .act_wr(act_wr), .start(start),
    .wl(wl), .pre_n(pre_n), .blp(blp), .bln(bln),
    .result(result), .result_valid(result_valid), .busy(busy), .done(done));
endmodule
`default_nettype wire
"""


def tile():
    rows = matrix(1, 1)
    n = MR * MC
    return f"""`default_nettype none
module fpga_tile_top (input logic clk, rst_n, input logic [7:0] ui, input logic act_wr, start,
  output logic [7:0] result, output logic result_valid, busy, done);
  logic [{MR-1}:0] wl; logic pre_n; logic [{MC-1}:0] blp, bln;
  rom_lut #(.GR(1), .GC(1), .MR({MR}), .MC({MC}),
    .WPOS({lit(n, bits(rows, '+'))}),
    .WNEG({lit(n, bits(rows, '-'))})) u_rom (.wl(wl), .pre_n(pre_n), .blp(blp), .bln(bln));
  cirom_dig_ctrl #(.N_ROWS({MR}), .N_COLS({MC}), .N_ACC(4), .ACC_W(12), .ACT_W(4), .STORE_ACTS(0)) u_ctrl (
    .clk(clk), .rst_n(rst_n), .ui(ui), .act_wr(act_wr), .start(start),
    .mode(1'b0), .cfg_mode(1'b0), .cfg_in(1'b0),
    .wl(wl), .pre_n(pre_n), .blp(blp), .bln(bln),
    .result(result), .result_valid(result_valid), .busy(busy), .done(done));
endmodule
`default_nettype wire
"""


OUT.mkdir(exist_ok=True)
(OUT / "rom_lut.sv").write_text(ROM)
(OUT / "fpga_slice_top.sv").write_text(top("fpga_slice_top", 1, 1, 16, 8))
(OUT / "fpga_proj_top.sv").write_text(top("fpga_proj_top", 2, 8, 16, 8))
(OUT / "fpga_tile_top.sv").write_text(tile())
print("generated", sorted(p.name for p in OUT.iterdir()))
