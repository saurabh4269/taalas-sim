#!/usr/bin/env python3
"""Emit P-storage macro RTL and out-of-context tops from fpga/gen/weights.hex."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.gen_model import decode_lut, lut6_pair  # noqa: E402

GEN = ROOT / "fpga" / "gen" / "p_storage"
TRITS_PER_LUT = 32
LUTS_PER_MACRO = 64
TRITS_PER_MACRO = 2048

STYLE_LUT = "lut"
STYLE_DIST = "dist"
STYLE_BRAM = "bram"
STYLE_CONST = "const"
STYLES = (STYLE_LUT, STYLE_DIST, STYLE_BRAM, STYLE_CONST)
P_VALUES = (1, 8, 32, 64, 128)


def load_macro_trits(macro_index: int = 0) -> list[int]:
    weights = ROOT / "fpga" / "gen" / "weights.hex"
    if not weights.is_file():
        raise SystemExit(f"missing {weights}; run fpga/gen_model.py")
    lines = weights.read_text().splitlines()
    base = macro_index * TRITS_PER_MACRO
    chunk = lines[base : base + TRITS_PER_MACRO]
    if len(chunk) < TRITS_PER_MACRO:
        raise SystemExit(f"weights.hex short for macro {macro_index}")
    codes: list[int] = []
    for ln in chunk:
        c = int(ln.strip(), 16) & 3
        if c > 2:
            raise SystemExit(f"bad code {c}")
        codes.append(c)
    return codes


def emit_lut_macro(trits: list[int], path: Path) -> None:
    inits: list[int] = []
    for li in range(LUTS_PER_MACRO):
        group = trits[li * TRITS_PER_LUT : (li + 1) * TRITS_PER_LUT]
        init = lut6_pair(group)
        if decode_lut(init) != group:
            raise SystemExit(f"LUT round-trip failed lut {li}")
        inits.append(init)
    lines = [
        "`default_nettype none",
        "// One 64x32 macro: 64 LUT6_2 cells, 32 trits each (generated).",
        "module weight_lut_macro_0 (",
        "  input  wire [10:0] addr,",
        "  output wire [1:0]  trit",
        ");",
        "  wire vcc;",
        "  wire [63:0] b0, b1;",
        "  (* keep *) VCC u_vcc (.P(vcc));",
    ]
    for li, init in enumerate(inits):
        lines.append(
            f"  lut6_trit_cell #(.INIT(64'h{init:016x})) u{li:02d} ("
            f".col(addr[4:0]), .vcc(vcc), .o5(b0[{li}]), .o6(b1[{li}]));"
        )
    lines += [
        "  assign trit = {b1[addr[10:5]], b0[addr[10:5]]};",
        "endmodule",
        "",
        "module weight_lut_read_p #(",
        "  parameter int P = 1",
        ") (",
        "  input  wire             clk,",
        "  input  wire [10:0]      base_addr,",
        "  output logic [2*P-1:0]  trit_pack",
        ");",
        "  wire [10:0] a_lane [0:P-1];",
        "  wire [1:0]  t_lane [0:P-1];",
        "  genvar g;",
        "  generate",
        "    for (g = 0; g < P; g = g + 1) begin : g_lane",
        "      assign a_lane[g] = base_addr + g[10:0];",
        "      weight_lut_macro_0 u_macro (.addr(a_lane[g]), .trit(t_lane[g]));",
        "    end",
        "  endgenerate",
        "  integer k;",
        "  always_ff @(posedge clk) begin",
        "    for (k = 0; k < P; k = k + 1)",
        "      trit_pack[2*k +: 2] <= t_lane[k];",
        "  end",
        "endmodule",
        "`default_nettype wire",
        "",
    ]
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(lines))


def emit_const_fold_p(trits: list[int], p: int, path: Path) -> None:
    case_lines = [f"        11'd{ix}: trit_at = 2'b{code:02b};" for ix, code in enumerate(trits)]
    lines = [
        "`default_nettype none",
        f"// Const-folded literals for one macro, read width P={p}.",
        "module weight_const_fold_p #(",
        "  parameter int P = 1",
        ") (",
        "  input  wire             clk,",
        "  input  wire [10:0]      base_addr,",
        "  output logic [2*P-1:0]  trit_pack",
        ");",
        "  function automatic logic [1:0] trit_at(input logic [10:0] a);",
        "    unique case (a)",
        *case_lines,
        "      default: trit_at = 2'b00;",
        "    endcase",
        "  endfunction",
        "  integer k;",
        "  logic [10:0] a;",
        "  always_ff @(posedge clk) begin",
        "    for (k = 0; k < P; k = k + 1) begin",
        "      a = base_addr + k[10:0];",
        "      trit_pack[2*k +: 2] <= trit_at(a);",
        "    end",
        "  end",
        "endmodule",
        "`default_nettype wire",
        "",
    ]
    path.write_text("\n".join(lines))


def emit_ooc_top(style: str, p: int, path: Path) -> None:
    mod = f"p_storage_{style}_P{p}"
    if style == STYLE_LUT:
        rom_inst = (
            f"  weight_lut_read_p #(.P({p})) u_rom ("
            f".clk(clk), .base_addr(base_addr), .trit_pack(trit_pack));\n"
        )
    elif style == STYLE_DIST:
        rom_inst = (
            f"  weight_storage_dist_p #(.P({p}), .DEPTH({TRITS_PER_MACRO}), .ADDR_W(11)) "
            f"u_rom (.clk(clk), .base_addr(base_addr), .trit_pack(trit_pack));\n"
        )
    elif style == STYLE_BRAM:
        rom_inst = (
            f"  weight_storage_bram_p #(.P({p}), .DEPTH({TRITS_PER_MACRO}), .ADDR_W(11)) "
            f"u_rom (.clk(clk), .base_addr(base_addr), .trit_pack(trit_pack));\n"
        )
    else:
        rom_inst = (
            f"  weight_const_fold_p #(.P({p})) u_rom ("
            f".clk(clk), .base_addr(base_addr), .trit_pack(trit_pack));\n"
        )
    # Tiny IO so nextpnr-himbaechel can place (it errors on unconstrained IO).
    # The wide core stays inside; stim/probe are the only board pins.
    path.write_text(
        f"""`default_nettype none
module {mod} (
  input  wire       clk,
  input  wire       stim,
  output logic [7:0] probe
);
  (* keep *) logic [10:0] base_addr;
  (* keep *) logic signed [8*{p}-1:0] act_pack;
  logic [2*{p}-1:0] trit_pack;
  (* keep *) wire signed [31:0] partial_sum;
  (* keep *) wire valid;

  always_ff @(posedge clk) begin
    base_addr <= {{base_addr[9:0], stim}};
    act_pack  <= {{act_pack[8*{p}-2:0], stim}};
  end

{rom_inst}  ternary_mac_p #(.P({p}), .ACT_W(8)) u_mac (
    .clk(clk), .trit_pack(trit_pack), .act_pack(act_pack),
    .partial_sum(partial_sum), .valid(valid)
  );

  // 8'() zero-extends when 2*P < 8 (P=1 is two bits) and truncates when wider.
  logic [7:0] trit_obs;
  always_comb trit_obs = 8'(trit_pack);

  always_ff @(posedge clk) begin
    probe <= partial_sum[7:0]
           ^ partial_sum[15:8]
           ^ partial_sum[23:16]
           ^ partial_sum[31:24]
           ^ {{7'b0, valid}}
           ^ trit_obs
           ^ {{7'b0, stim}};
  end
endmodule
`default_nettype wire
"""
    )


def emit_word_hex(trits: list[int], p: int, path: Path) -> None:
    """Pack P trits per word (plus a zero padding word) for $readmemh into memw.

    slang will not unroll a DEPTH-sized packing loop; this file is the image.
    """
    if len(trits) % p != 0:
        raise SystemExit(f"macro length {len(trits)} is not a multiple of P={p}")
    nwords = len(trits) // p
    width = 2 * p
    hexwidth = (width + 3) // 4
    lines: list[str] = []
    for i in range(nwords):
        bits = 0
        for k in range(p):
            bits |= (int(trits[i * p + k]) & 3) << (2 * k)
        lines.append(f"{bits:0{hexwidth}X}")
    lines.append("0" * hexwidth)
    path.write_text("\n".join(lines) + "\n")


def manifest(trits: list[int]) -> dict:
    hist = {0: trits.count(0), 1: trits.count(1), 2: trits.count(2)}
    return {
        "macro_index": 0,
        "trits": TRITS_PER_MACRO,
        "lut_cells": LUTS_PER_MACRO,
        "code_histogram": hist,
        "p_values": list(P_VALUES),
        "styles": list(STYLES),
    }


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--macro", type=int, default=0)
    ap.add_argument("--p", type=int, nargs="*", default=list(P_VALUES))
    ap.add_argument("--styles", nargs="*", default=list(STYLES))
    args = ap.parse_args()
    trits = load_macro_trits(args.macro)
    GEN.mkdir(parents=True, exist_ok=True)
    emit_lut_macro(trits, GEN / "weight_lut_macro0.sv")
    for p in args.p:
        emit_const_fold_p(trits, p, GEN / f"weight_const_fold_P{p}.sv")
        emit_word_hex(trits, p, GEN / f"weight_words_P{p}.hex")
        for st in args.styles:
            emit_ooc_top(st, p, GEN / f"top_{st}_P{p}.sv")
    (GEN / "manifest.json").write_text(json.dumps(manifest(trits), indent=2) + "\n")
    print("wrote", GEN)


if __name__ == "__main__":
    main()