#!/usr/bin/env python3
"""Real compiled weights and the fixed-point tables for the FPGA model.

Emits fpga/gen/*.hex and the include files chip_core reads. With --lut, also
emits weight_rom_lut.sv: one kept LUT6_2 per 32 ternary weights (2 bits in
O5/O6, I5 driven by a kept VCC cell). The behavioral weight_rom used by
Verilator is the same trit encoding.

Checks every mask-ROM chunk against the checkpoint before writing.
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from model.arch import D_MODEL, N_LAYERS, PROJECTIONS
from model.reference import TinyModel

from fpga.fixed import ATTN_SCALE, COS, EPS_Q32, EXP, ONE, SIN, T_MAX, FixedModel, toq

GEN = Path(__file__).resolve().parent / "gen"
BUNDLE = ROOT / "runs" / "tiny" / "bundle"
CODE = {1: 1, -1: 2, 0: 0}  # 2'b01 = +1, 2'b10 = -1, 2'b00 = 0


def hex32(v: int) -> str:
    return f"{v & 0xFFFFFFFF:08x}"


def lut6_pair(trits: list[int]) -> int:
    """32 trits -> LUT6_2 INIT. Bit k of the low half is trit bit0 (O5)."""
    if len(trits) != 32:
        raise ValueError(len(trits))
    lo = hi = 0
    for k, trit in enumerate(trits):
        if trit & 1:
            lo |= 1 << k
        if trit & 2:
            hi |= 1 << k
    return (hi << 32) | lo


def decode_lut(init: int) -> list[int]:
    out = []
    for k in range(32):
        bit0 = (init >> k) & 1
        bit1 = (init >> (32 + k)) & 1
        out.append(bit0 | (bit1 << 1))
    return out


def macros(model: TinyModel) -> list[tuple[str, int, int, list[int]]]:
    """(name, ir, ic, 2048 trit codes) in controller address order."""
    found = []
    for layer in range(N_LAYERS):
        for suffix, _path, n_in, n_out in PROJECTIONS:
            name = f"b{layer}_{suffix}"
            W = model.W[name]
            gr, gc = n_in // 64, n_out // 32
            for ir in range(gr):
                for ic in range(gc):
                    path = BUNDLE / name / f"r{ir}_c{ic}.wmat"
                    if not path.is_file():
                        raise SystemExit(f"missing {path}; run make compile")
                    rows = [ln.strip() for ln in path.read_text().splitlines() if ln.strip()]
                    if len(rows) != 64 or any(len(r) != 32 for r in rows):
                        raise SystemExit(f"{path} is not 64x32")
                    trits = []
                    for r in range(64):
                        for c in range(32):
                            ch = rows[r][c]
                            got = {"+": 1, "-": -1, "0": 0}.get(ch)
                            if got is None:
                                raise SystemExit(f"{path} bad char {ch!r}")
                            exp = int(W[ir * 64 + r, ic * 32 + c])
                            if got != exp:
                                raise SystemExit(
                                    f"{path} r{r}c{c} wmat {got} != checkpoint {exp}"
                                )
                            trits.append(CODE[got])
                    found.append((name, ir, ic, trits))
    if len(found) != 320:
        raise SystemExit(f"expected 320 macros, got {len(found)}")
    return found


def write_words(path: Path, words: list[int], width_hex: int) -> None:
    mask = (1 << (width_hex * 4)) - 1
    path.write_text("".join(f"{w & mask:0{width_hex}x}\n" for w in words))


def emit_lut(found: list[tuple[str, int, int, list[int]]], path: Path) -> None:
    n = len(found)
    if n < 1:
        raise SystemExit("no macros to emit")
    parts = [
        "`default_nettype none",
        "// 2-bit ternary packing: 32 weights per LUT6_2.",
        "// I5 is driven by a kept VCC cell. O6 = INIT[32+addr], O5 = INIT[addr].",
        "// A bare 1'b1 is not a VCC cell, so nextpnr splits the pair into two",
        "// counted LUTs (L-31). trit {O6,O5}: 00 = 0, 01 = +1, 10 = -1.",
        f"// {n} macros. The full model is 320; a slice file has the first layers only.",
        "module weight_rom (",
        "  input  logic [8:0]  macro_i,",
        "  input  logic [10:0] addr,",
        "  output logic [1:0]  trit",
        ");",
        f"  logic [1:0] chunk [0:{n - 1}];",
    ]
    bad = 0
    for mi, (name, ir, ic, trits) in enumerate(found):
        parts.append(f"  (* keep_hierarchy = \"yes\" *)")
        parts.append(f"  wmacro_{mi:03d} u_{mi:03d} (.addr(addr), .trit(chunk[{mi}]));")
        # decode check is done by the caller via lut6_pair; the body is below
        _ = (name, ir, ic)
    parts += [
        "  assign trit = chunk[macro_i];",
        "endmodule",
        "",
    ]
    bodies = ["`default_nettype none"]
    for mi, (name, ir, ic, trits) in enumerate(found):
        bodies.append(f"(* keep_hierarchy = \"yes\" *)")
        bodies.append(f"module wmacro_{mi:03d} (")
        bodies.append("  input  logic [10:0] addr,")
        bodies.append("  output logic [1:0]  trit")
        bodies.append(");")
        bodies.append(f"  // {name} r{ir}_c{ic}")
        bodies.append("  wire [63:0] b0, b1;")
        bodies.append("  wire vcc;")
        bodies.append("  (* keep *) VCC u_vcc (.P(vcc));")
        for lut in range(64):
            group = trits[lut * 32:(lut + 1) * 32]
            init = lut6_pair(group)
            if decode_lut(init) != group:
                bad += 1
            bodies.append(
                f"  (* keep *) LUT6_2 #(.INIT(64'h{init:016x})) u{lut:02d} ("
                f".I0(addr[0]), .I1(addr[1]), .I2(addr[2]), .I3(addr[3]), "
                f".I4(addr[4]), .I5(vcc), .O5(b0[{lut}]), .O6(b1[{lut}]));"
            )
        bodies.append("  assign trit = {b1[addr[10:5]], b0[addr[10:5]]};")
        bodies.append("endmodule")
        bodies.append("")
    if bad:
        raise SystemExit(f"LUT round-trip failed on {bad} groups")
    text = "\n".join(bodies + parts) + "\n"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--lut", action="store_true", help="also write weight_rom_lut.sv")
    ap.add_argument("--layers", type=int, default=4, help="ROM layers to emit with --lut (1..4)")
    ap.add_argument("--lut-out", type=Path, default=None, help="LUT ROM path (required when --layers is not 4)")
    args = ap.parse_args()
    if args.layers not in (1, 2, 3, 4):
        raise SystemExit("--layers must be 1, 2, 3, or 4")
    GEN.mkdir(exist_ok=True)
    model = TinyModel.from_checkpoint(ROOT / "model" / "checkpoint")
    fx = FixedModel(model)
    found = macros(model)
    flat = [t for _n, _ir, _ic, trits in found for t in trits]
    if len(flat) != 655360:
        raise SystemExit(f"weight count {len(flat)}")
    # Every LUT decodes back to the compiled trits, even when the file is not written.
    for trits in (item[3] for item in found):
        for lut in range(64):
            group = trits[lut * 32:(lut + 1) * 32]
            if decode_lut(lut6_pair(group)) != group:
                raise SystemExit("LUT pack/decode mismatch")
    write_words(GEN / "weights.hex", flat, 1)

    # fx.embed is already Q16.16. toq() again would shift it by 16 bits.
    embed = [v for row in fx.embed for v in row]
    vocab_n = len(model.itos)
    if len(embed) != vocab_n * D_MODEL:
        raise SystemExit(f"embed length {len(embed)} != {vocab_n} * {D_MODEL}")
    write_words(GEN / "embed.hex", embed, 8)

    norm: list[int] = []
    for block in fx.norms:
        for key, n in (("in", 128), ("attn_sub", 128), ("post", 128), ("ffn_sub", 256)):
            vec = block[key]
            if len(vec) != n:
                raise SystemExit(f"norm {key} {len(vec)}")
            norm.extend(vec)
    if len(fx.final) != 128:
        raise SystemExit("final norm")
    norm.extend(fx.final)
    if len(norm) != 4 * 640 + 128:
        raise SystemExit(len(norm))
    write_words(GEN / "norm.hex", norm, 8)

    if len(COS) != T_MAX or any(len(c) != 16 for c in COS):
        raise SystemExit("rope table shape")
    write_words(GEN / "cos.hex", [c for row in COS for c in row], 8)
    write_words(GEN / "sin.hex", [s for row in SIN for s in row], 8)
    if len(EXP) != 257:
        raise SystemExit("exp lut")
    write_words(GEN / "exp.hex", EXP, 8)

    scales = []
    for layer in range(N_LAYERS):
        for suffix, _p, _n, _m in PROJECTIONS:
            scales.append(fx.scales[f"b{layer}_{suffix}"])
    if len(scales) != 28:
        raise SystemExit("scales")
    write_words(GEN / "scale.hex", scales, 8)

    (GEN / "const.svh").write_text(
        "\n".join([
            f"localparam signed [31:0] ONE_Q = 32'sd{ONE};",
            f"localparam signed [31:0] ATTN_SCALE = 32'sd{ATTN_SCALE};",
            f"localparam signed [31:0] NEG_EXP_LIM = -32'sd{16 * ONE};",
            f"localparam signed [63:0] EPS_Q64 = 64'sd{EPS_Q32};",
            f"localparam int T_MAX_P = {T_MAX};",
            "",
        ])
    )
    tables = {
        "embed_mem": GEN / "embed.hex",
        "norm_mem": GEN / "norm.hex",
        "cos_mem": GEN / "cos.hex",
        "sin_mem": GEN / "sin.hex",
        "exp_mem": GEN / "exp.hex",
        "scale_mem": GEN / "scale.hex",
    }
    (GEN / "rom_init.svh").write_text(
        "\n".join(f'$readmemh("{p}", {name});' for name, p in tables.items()) + "\n"
    )
    (GEN / "weights_init.svh").write_text(
        f'$readmemh("{GEN / "weights.hex"}", weight_mem);\n'
    )
    if args.lut:
        if args.layers == 4:
            dest = args.lut_out or (GEN / "weight_rom_lut.sv")
            emit_lut(found, dest)
            print("lut", dest, "macros", len(found))
        else:
            if args.lut_out is None:
                raise SystemExit("--layers other than 4 needs --lut-out (refusing to replace the 320-macro ROM)")
            kept = [m for m in found if int(m[0][1]) < args.layers]
            expect = 320 * args.layers // 4
            if len(kept) != expect:
                raise SystemExit(f"expected {expect} macros for {args.layers} layers, got {len(kept)}")
            emit_lut(kept, args.lut_out)
            print("lut", args.lut_out, "macros", len(kept), "layers", args.layers)
    hist = {0: flat.count(0), 1: flat.count(1), 2: flat.count(2)}
    print(f"macros 320  weights {len(flat)}  codes {hist}  attn {ATTN_SCALE} eps {EPS_Q32}")


if __name__ == "__main__":
    main()
