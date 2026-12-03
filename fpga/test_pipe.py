#!/usr/bin/env python3
"""Pipelined controllers and the split ROM match the integer product."""

from __future__ import annotations

import random
import subprocess
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from model.reference import signed_mvm, unsigned_mvm

HERE = Path(__file__).resolve().parent
WMAT = ROOT / "runs" / "tiny" / "bundle" / "b0_q" / "r0_c0.wmat"
WORK = ROOT / "runs" / "fpga" / "pipe"


def wheel_grid() -> Path:
    import ankhdjet
    return Path(ankhdjet.__file__).resolve().parent / "_rtl" / "grid" / "cirom_grid_ctrl.sv"


def dig_ctrl() -> Path:
    return ROOT / "runs" / "fpga" / "rtl_cache" / "cirom_dig_ctrl.sv"


def matrix() -> np.ndarray:
    rows = [ln.strip() for ln in WMAT.read_text().splitlines() if ln.strip()]
    code = {"+": 1, "-": -1, "0": 0}
    w = np.zeros((64, 32), dtype=np.int8)
    for r, row in enumerate(rows):
        for c, ch in enumerate(row):
            w[r, c] = code[ch]
    return w


def bits(w: np.ndarray, val: int) -> str:
    s = "".join("1" if int(w[r, c]) == val else "0" for r in range(64) for c in range(32))
    return s[::-1]


def write_grid(path: Path, w: np.ndarray, pipe_rom: bool) -> None:
    rom = "rom_lut_pipe" if pipe_rom else "rom_lut"
    clk = ".clk(clk), .rst_n(rst_n), " if pipe_rom else ""
    path.write_text(f"""`default_nettype none
module layer_dut (
  input logic clk, rst_n,
  input logic [7:0] ui,
  input logic act_wr, start,
  output logic [7:0] result,
  output logic result_valid, busy, done
);
  logic [63:0] wl;
  logic pre_n;
  logic [31:0] blp, bln;
  {rom} #(.GR(1), .GC(1), .MR(64), .MC(32),
    .WPOS(2048'b{bits(w, 1)}),
    .WNEG(2048'b{bits(w, -1)})) u_rom (
      {clk}.wl(wl), .pre_n(pre_n), .blp(blp), .bln(bln));
  cirom_grid_ctrl #(.GRID_R(1), .GRID_C(1), .MR(64), .MC(32), .ACT_W(8), .ACC_W(16)) u (
    .clk(clk), .rst_n(rst_n), .ui(ui), .act_wr(act_wr), .start(start),
    .wl(wl), .pre_n(pre_n), .blp(blp), .bln(bln),
    .result(result), .result_valid(result_valid), .busy(busy), .done(done)
  );
endmodule
`default_nettype wire
""")


def write_tile(path: Path, w: np.ndarray, pipe_rom: bool) -> None:
    rom = "rom_lut_pipe" if pipe_rom else "rom_lut"
    clk = ".clk(clk), .rst_n(rst_n), " if pipe_rom else ""
    path.write_text(f"""`default_nettype none
module layer_dut (
  input logic clk, rst_n,
  input logic [7:0] ui,
  input logic act_wr, start,
  output logic [7:0] result,
  output logic result_valid, busy, done
);
  logic [63:0] wl;
  logic pre_n;
  logic [31:0] blp, bln;
  {rom} #(.GR(1), .GC(1), .MR(64), .MC(32),
    .WPOS(2048'b{bits(w, 1)}),
    .WNEG(2048'b{bits(w, -1)})) u_rom (
      {clk}.wl(wl), .pre_n(pre_n), .blp(blp), .bln(bln));
  cirom_dig_ctrl #(
    .N_ROWS(64), .N_COLS(32), .N_ACC(4), .ACC_W(12), .ACT_W(4), .STORE_ACTS(0)
  ) u (
    .clk(clk), .rst_n(rst_n), .ui(ui), .act_wr(act_wr), .start(start),
    .mode(1'b0), .cfg_mode(1'b0), .cfg_in(1'b0),
    .wl(wl), .pre_n(pre_n), .blp(blp), .bln(bln),
    .result(result), .result_valid(result_valid), .busy(busy), .done(done)
  );
endmodule
`default_nettype wire
""")


def build(name: str, ctrl: Path, wrapper: Path, rom: Path, harness: Path) -> Path:
    obj = WORK / name
    binary = obj / "layer_sim"
    cmd = [
        "verilator", "--cc", "--exe", "--build",
        "-O2", "--x-assign", "fast", "--x-initial", "fast",
        "-Wno-fatal", "-Wno-WIDTHEXPAND", "-Wno-WIDTHTRUNC", "-Wno-UNOPTFLAT",
        "--build-jobs", "4",
        "--top-module", "layer_dut",
        "-o", "layer_sim",
        "--Mdir", str(obj),
        str(ctrl), str(rom), str(wrapper), str(harness),
        "-CFLAGS", "-O2",
    ]
    subprocess.check_call(cmd)
    return binary


def run_line(binary: Path, args: list[str], line: str) -> list[int]:
    proc = subprocess.run(
        [str(binary), *args],
        input=line + "\nQUIT\n",
        text=True, capture_output=True, check=True,
    )
    ok = next((ln for ln in proc.stdout.splitlines() if ln.startswith("OK ")), None)
    if ok is None:
        raise SystemExit(proc.stdout + proc.stderr)
    return [int(x) for x in ok.split()[3:]]


def main() -> None:
    if not WMAT.is_file():
        raise SystemExit(f"missing {WMAT}; run make compile")
    if not dig_ctrl().is_file():
        raise SystemExit(f"missing {dig_ctrl()}; run fpga/run_ecp5_local.sh once")
    WORK.mkdir(parents=True, exist_ok=True)
    w = matrix()
    grid_pipe = WORK / "grid_pipe.sv"
    grid_comb = WORK / "grid_comb.sv"
    tile_pipe = WORK / "tile_pipe.sv"
    tile_comb = WORK / "tile_comb.sv"
    write_grid(grid_pipe, w, True)
    write_grid(grid_comb, w, False)
    write_tile(tile_pipe, w, True)
    write_tile(tile_comb, w, False)
    b_pipe = build(
        "grid_pipe", HERE / "rtl" / "cirom_grid_ctrl_pipe.sv", grid_pipe,
        HERE / "rtl" / "rom_lut_pipe.sv", ROOT / "sim" / "harness.cpp",
    )
    b_orig = build(
        "grid_orig", wheel_grid(), grid_comb,
        HERE / "gen" / "rom_lut.sv", ROOT / "sim" / "harness.cpp",
    )
    b_tile = build(
        "tile_pipe", HERE / "rtl" / "cirom_dig_ctrl_pipe.sv", tile_pipe,
        HERE / "rtl" / "rom_lut_pipe.sv", HERE / "sim" / "tile_harness.cpp",
    )
    b_tdig = build(
        "tile_orig", dig_ctrl(), tile_comb,
        HERE / "gen" / "rom_lut.sv", HERE / "sim" / "tile_harness.cpp",
    )

    rng = random.Random(2)
    vectors = [
        [0] * 64,
        [1] * 64,
        [127] * 64,
        list(range(64)),
        [rng.randrange(256) for _ in range(64)],
        [rng.randrange(256) for _ in range(64)],
    ]
    for acts in vectors:
        exp = [int(v) for v in unsigned_mvm(w, np.array(acts, dtype=np.int64))]
        line = "LOAD " + "".join(f"{a & 0xFF:02x}" for a in acts)
        for name, binary in (("pipe", b_pipe), ("orig", b_orig)):
            got = run_line(binary, ["64", "32"], line)
            if got != exp:
                raise SystemExit(f"grid {name} mismatch\n exp {exp}\n got {got}")
    q = np.array([rng.randint(-127, 127) for _ in range(64)], dtype=np.int64)
    pos = run_line(b_pipe, ["64", "32"], "LOAD " + "".join(f"{int(max(v, 0)):02x}" for v in q))
    neg = run_line(b_pipe, ["64", "32"], "LOAD " + "".join(f"{int(max(-v, 0)):02x}" for v in q))
    diff = [a - b for a, b in zip(pos, neg)]
    signed = [int(v) for v in signed_mvm(w, q)]
    if diff != signed:
        raise SystemExit("two-pass pipe != signed_mvm")

    nibbles = [rng.randrange(16) for _ in range(64)]
    raw = []
    for i in range(0, 64, 2):
        raw.append(nibbles[i] | (nibbles[i + 1] << 4))
    exp_t = [int(v) for v in (np.array(nibbles, dtype=np.int64) @ w.astype(np.int64))]
    tline = "LOAD " + "".join(f"{b:02x}" for b in raw)
    for name, binary in (("tile-pipe", b_tile), ("tile-orig", b_tdig)):
        got = run_line(binary, [], tline)
        if got != exp_t:
            raise SystemExit(f"{name} mismatch\n exp {exp_t}\n got {got}")
    print(f"pipe ok ({len(vectors)} grid vectors, two-pass, tile 4-bit)")


if __name__ == "__main__":
    main()
