#!/usr/bin/env python3
"""Emit fpga/gen/fpga_<block>_top.sv: the same controller RTL as the ASIC flow,
with the mask ROM replaced by a constant LUT array (what nextpnr maps to LUT4s).

The default write, with no arguments, is the historical proxy: every grid
reuses runs/tiny/bundle/b0_down/r0_c0.wmat, rolled by (chunk_row*8+chunk_col)
rows. That is what results/fpga_proj.json measured. It is not b0_gate.

  python3 fpga/gen_rom.py --real-gate --bram --dest runs/box_queue/ecp5_real

reads the 16 trained b0_gate chunks (2x8 of 64x32) and can also write a
block-ROM with the same 2-cycle bitline contract as fpga/rtl/rom_lut_pipe.sv.
Bitline contract: +1 pulls blp low, -1 pulls bln low, pre_n=0 leaves both high.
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


def matrix_rolled(gr, gc, base):
    """One chunk, shifted by (ir*8+ic) rows. The historical proj proxy."""
    rows = []
    for ir in range(gr):
        for r in range(MR):
            line = ""
            for ic in range(gc):
                line += base[(r + ir * 8 + ic) % MR]
            rows.append(line)
    return rows


def matrix_real(gr, gc, chunks):
    """chunks[(ir, ic)] is MR strings of length MC. No rolling."""
    rows = []
    for ir in range(gr):
        for r in range(MR):
            line = ""
            for ic in range(gc):
                got = chunks[(ir, ic)]
                if len(got) != MR or len(got[r]) != MC:
                    raise SystemExit(f"chunk {(ir, ic)} is not {MR}x{MC}")
                line += got[r]
            rows.append(line)
    return rows


def load_chunk(path):
    rows = [ln.strip() for ln in Path(path).read_text().splitlines() if ln.strip()]
    if len(rows) != MR or any(len(r) != MC for r in rows):
        raise SystemExit(f"{path} is not {MR}x{MC}")
    return rows


def load_grid(directory, gr, gc):
    chunks = {}
    missing = []
    root = Path(directory)
    for ir in range(gr):
        for ic in range(gc):
            path = root / f"r{ir}_c{ic}.wmat"
            if not path.is_file():
                missing.append(str(path))
            else:
                chunks[(ir, ic)] = load_chunk(path)
    if missing:
        raise SystemExit("missing weight chunks: " + ", ".join(missing))
    return chunks


def matrix(gr, gc):
    return matrix_rolled(gr, gc, chunk())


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


def top(name, gr, gc, acc_w, act_w, rows):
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


def tile(rows):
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


def _pattern(line, polarity):
    # Bit 0 of the bus is the first column. A 'b literal's rightmost digit is bit 0.
    return "".join("0" if line[c] == polarity else "1" for c in range(len(line) - 1, -1, -1))


def bram_sv(rows):
    """2-cycle block ROM. blp/bln match rom_lut_pipe's sample window.

    Cycle 0 presents wl. Cycle 1 captures the row index. Cycle 2 presents
    the bitlines. pre_n=0 forces both bitlines high on the output cycle.
    """
    nrows = len(rows)
    ncols = len(rows[0]) if rows else 0
    if any(len(line) != ncols for line in rows):
        raise SystemExit("BRAM rows are not rectangular")
    init_p = "\n".join(
        f"    mem_p[{i}] = {ncols}'b{_pattern(line, '+')};" for i, line in enumerate(rows)
    )
    init_n = "\n".join(
        f"    mem_n[{i}] = {ncols}'b{_pattern(line, '-')};" for i, line in enumerate(rows)
    )
    return f"""`default_nettype none
// Trained-weight block ROM. 2-cycle bitline contract, same as rom_lut_pipe.
// Not the rolled single-chunk proxy.
module rom_bram (
    input  logic clk,
    input  logic rst_n,
    input  logic [{nrows}-1:0] wl,
    input  logic pre_n,
    output logic [{ncols}-1:0] blp,
    output logic [{ncols}-1:0] bln
);
  (* rom_style = "block" *) logic [{ncols}-1:0] mem_p [0:{nrows}-1];
  (* rom_style = "block" *) logic [{ncols}-1:0] mem_n [0:{nrows}-1];
  logic [$clog2({nrows})-1:0] row_d, row_q;
  integer k;
  initial begin
{init_p}
{init_n}
  end
  always_comb begin
    row_d = '0;
    for (k = 0; k < {nrows}; k = k + 1)
      if (wl[k]) row_d = k[$bits(row_d)-1:0];
  end
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      row_q <= '0;
      blp <= '1;
      bln <= '1;
    end else begin
      row_q <= row_d;
      if (!pre_n) begin
        blp <= '1;
        bln <= '1;
      end else begin
        blp <= mem_p[row_q];
        bln <= mem_n[row_q];
      end
    end
  end
endmodule
`default_nettype wire
"""


def bram_top():
    return """`default_nettype none
module fpga_proj_bram_top (input logic clk, rst_n, input logic [7:0] ui, input logic act_wr, start,
  output logic [7:0] result, output logic result_valid, busy, done);
  localparam int N = 128, M = 256;
  logic [N-1:0] wl; logic pre_n;
  logic [M-1:0] blp, bln;
  rom_bram u_rom (.clk(clk), .rst_n(rst_n), .wl(wl), .pre_n(pre_n), .blp(blp), .bln(bln));
  cirom_grid_ctrl #(.GRID_R(2), .GRID_C(8), .MR(64), .MC(32), .ACT_W(8), .ACC_W(16)) u_ctrl (
    .clk(clk), .rst_n(rst_n), .ui(ui), .act_wr(act_wr), .start(start),
    .wl(wl), .pre_n(pre_n), .blp(blp), .bln(bln),
    .result(result), .result_valid(result_valid), .busy(busy), .done(done));
endmodule
`default_nettype wire
"""


def write_set(dest, proj_rows, *, bram=False, slice_and_tile=False):
    dest = Path(dest)
    dest.mkdir(parents=True, exist_ok=True)
    (dest / "rom_lut.sv").write_text(ROM)
    (dest / "fpga_proj_top.sv").write_text(top("fpga_proj_top", 2, 8, 16, 8, proj_rows))
    if bram:
        (dest / "rom_bram.sv").write_text(bram_sv(proj_rows))
        (dest / "fpga_proj_bram_top.sv").write_text(bram_top())
    if slice_and_tile:
        one = matrix(1, 1)
        (dest / "fpga_slice_top.sv").write_text(top("fpga_slice_top", 1, 1, 16, 8, one))
        (dest / "fpga_tile_top.sv").write_text(tile(one))
    return dest


def proj_rows(real_gate):
    if real_gate:
        gate = ROOT / "runs/tiny/bundle/b0_gate"
        return matrix_real(2, 8, load_grid(gate, 2, 8)), "b0_gate 16 chunks"
    return matrix(2, 8), "rolled b0_down/r0_c0 proxy"


def main(argv=None):
    import argparse

    parser = argparse.ArgumentParser(description="Emit ECP5 ROM tops.")
    parser.add_argument("--real-gate", action="store_true", help="use the 16 trained b0_gate chunks")
    parser.add_argument("--bram", action="store_true", help="also write rom_bram.sv for those rows")
    parser.add_argument("--dest", default=None, help="output directory (default fpga/gen)")
    args = parser.parse_args(argv)
    rows, kind = proj_rows(args.real_gate)
    dest = Path(args.dest) if args.dest else OUT
    historical = args.dest is None and not args.real_gate and not args.bram
    write_set(dest, rows, bram=args.bram, slice_and_tile=historical)
    print(f"generated {kind} under {dest}")


if __name__ == "__main__":
    main()
