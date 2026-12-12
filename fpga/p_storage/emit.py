#!/usr/bin/env python3
"""Common P-storage emitter API: INIT-P, INIT-S, LOGIC and legacy sweep tops."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from typing import Sequence

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.p_storage.explicit_init import (  # noqa: E402
    emit_init_p_read_sv,
    emit_init_s_read_sv,
    emit_legacy_trit_addr_wrapper,
    emit_logic_inferred_sv,
    expected_init_p_leaves,
    expected_init_s_leaves,
    word_depth,
    write_text,
)
from fpga.p_storage.layout import PRIMARY_P_VALUES, build_bank_layout  # noqa: E402

GEN = ROOT / "fpga" / "gen" / "p_storage"
TRITS_PER_MACRO = 2048

# Public storage-family identifiers (distinct; no silent substitution).
STYLE_INIT_P = "init_p"
STYLE_INIT_S = "init_s"
STYLE_LOGIC = "logic_inferred"
STYLE_LUT = "lut"  # box receipt alias → INIT-P
STYLE_DIST = "dist"
STYLE_BRAM = "bram"
STYLE_CONST = "const"
EXPLICIT_STYLES = (STYLE_INIT_P, STYLE_INIT_S, STYLE_LOGIC)
SWEEP_STYLES = (STYLE_LUT, STYLE_DIST, STYLE_BRAM, STYLE_CONST)
P_VALUES = PRIMARY_P_VALUES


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


def emit_explicit_family(trits: list[int], p: int, gen_dir: Path) -> dict:
    layout = build_bank_layout(trits, p)
    dw = layout.depth_words
    init_p = emit_init_p_read_sv(trits, p, len(trits))
    init_s = emit_init_s_read_sv(trits, p, len(trits))
    logic = emit_logic_inferred_sv(trits, p, len(trits))
    lut_wrap = emit_legacy_trit_addr_wrapper(
        init_p,
        p,
        len(trits),
        module="weight_lut_read_p",
        read_mod="weight_init_p_read_p",
    )
    write_text(gen_dir / f"weight_init_p_P{p}.sv", init_p)
    write_text(gen_dir / f"weight_init_s_P{p}.sv", init_s)
    write_text(gen_dir / f"weight_logic_inferred_P{p}.sv", logic)
    write_text(gen_dir / f"weight_lut_read_P{p}.sv", lut_wrap)
    return {
        "p": p,
        "depth_words": dw,
        "init_p_leaves_projected": expected_init_p_leaves(p, dw),
        "init_s_leaves_projected": expected_init_s_leaves(p, dw),
        "logical_digest": layout.logical_digest,
        "word_digest": layout.word_digest,
    }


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
    if style in (STYLE_LUT, STYLE_INIT_P):
        rom_inst = (
            f"  weight_lut_read_p #(.P({p})) u_rom ("
            f".clk(clk), .base_addr(base_addr), .trit_pack(trit_pack));\n"
        )
    elif style == STYLE_INIT_S:
        rom_inst = (
            f"  weight_init_s_read_p #(.P({p})) u_rom ("
            f".clk(clk), .word_addr(base_addr[10:0]), .trit_pack(trit_pack));\n"
        )
    elif style == STYLE_LOGIC:
        rom_inst = (
            f"  weight_logic_inferred_p #(.P({p})) u_rom ("
            f".clk(clk), .word_addr(base_addr[10:0]), .trit_pack(trit_pack));\n"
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


def emit_all(trits: list[int], p_list: Sequence[int], styles: Sequence[str]) -> dict:
    GEN.mkdir(parents=True, exist_ok=True)
    meta: dict = {"macro_trits": len(trits), "banks": []}
    for p in p_list:
        bank = emit_explicit_family(trits, p, GEN)
        emit_const_fold_p(trits, p, GEN / f"weight_const_fold_P{p}.sv")
        emit_word_hex(trits, p, GEN / f"weight_words_P{p}.hex")
        for st in styles:
            emit_ooc_top(st, p, GEN / f"top_{st}_P{p}.sv")
        meta["banks"].append(bank)
    return meta


def manifest(trits: list[int], banks: list[dict]) -> dict:
    hist = {0: trits.count(0), 1: trits.count(1), 2: trits.count(2)}
    return {
        "macro_index": 0,
        "trits": TRITS_PER_MACRO,
        "code_histogram": hist,
        "p_values": list(P_VALUES),
        "explicit_families": list(EXPLICIT_STYLES),
        "sweep_styles": list(SWEEP_STYLES),
        "banks": banks,
    }


def main() -> None:
    ap = argparse.ArgumentParser(description="Emit matched P-storage RTL (Brief D/W05 API).")
    ap.add_argument("--macro", type=int, default=0)
    ap.add_argument("--p", type=int, nargs="*", default=list(P_VALUES))
    ap.add_argument("--styles", nargs="*", default=list(SWEEP_STYLES))
    args = ap.parse_args()
    trits = load_macro_trits(args.macro)
    meta = emit_all(trits, args.p, args.styles)
    (GEN / "manifest.json").write_text(json.dumps(manifest(trits, meta["banks"]), indent=2) + "\n")
    print("wrote", GEN)


if __name__ == "__main__":
    main()