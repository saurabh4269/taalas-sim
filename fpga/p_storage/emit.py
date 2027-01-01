#!/usr/bin/env python3
"""Common P-storage emitter API: INIT-P, INIT-S, LOGIC and legacy sweep tops."""

from __future__ import annotations

import argparse
import json
import math
import sys
from pathlib import Path
from typing import Sequence

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.p_storage.explicit_init import (
    write_logic_bank_hex_files,  # noqa: E402
    emit_init_p_read_sv,
    emit_init_s_read_sv,
    emit_legacy_trit_addr_wrapper,
    emit_logic_inferred_sv,
    expected_init_p_leaves,
    expected_init_s_leaves,
    word_depth,
    write_text,
)
from fpga.p_storage.layout import PRIMARY_P_VALUES, build_bank_layout, pack_words  # noqa: E402
from fpga.p_storage.memory import (  # noqa: E402
    PILOT7_N,
    T16_IMAGE_ID,
    T16_N,
    T32_IMAGE_ID,
    T32_N,
    T2_IMAGE_ID,
    T2_N,
    emit_bank_hex,
    pilot7_digest,
    pilot7_trits,
    t16_trits,
    t32_trits,
    t2_trits,
    write_pilot7_hex,
    write_pilot7_manifest,
    write_pr16_hex,
    write_b2q_hex,
    write_t16_hex,
    write_t32_hex,
    write_t2_hex,
    pr16_trits,
    b2q_trits,
    PR16_N,
    PR16_IMAGE_ID,
    B2Q_N,
    B2Q_IMAGE_ID,
)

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
STYLE_FREE = "free"
EXPLICIT_STYLES = (STYLE_INIT_P, STYLE_INIT_S, STYLE_LOGIC)
SWEEP_STYLES = (STYLE_LUT, STYLE_DIST, STYLE_BRAM, STYLE_CONST)
OOC_STORAGE_FAMILIES = (
    STYLE_INIT_P,
    STYLE_INIT_S,
    STYLE_LOGIC,
    STYLE_DIST,
    STYLE_BRAM,
    STYLE_FREE,
)
OOC_STORAGE_STYLES = SWEEP_STYLES + (STYLE_FREE,)
P_VALUES = PRIMARY_P_VALUES
RTL = ROOT / "fpga" / "rtl"

# weight_unit_p STYLE parameter (see docs/fpga-streaming-mac-interface.md).
STYLE_INDEX = {
    STYLE_LUT: 0,
    STYLE_INIT_P: 0,
    STYLE_DIST: 1,
    STYLE_BRAM: 2,
    STYLE_CONST: 3,
    STYLE_INIT_S: 4,
    STYLE_LOGIC: 5,
    STYLE_FREE: 6,
}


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


def load_image_trits(*, image: str = "pilot7", macro: int = 0) -> list[int]:
    """Default matched storage study image is canonical PILOT7 (seed-7); macro selects checkpoint M0."""
    if image == "pilot7":
        trits = pilot7_trits()
        if len(trits) != PILOT7_N:
            raise SystemExit("PILOT7 trit length mismatch")
        return trits
    if image == "t2":
        trits = t2_trits()
        if len(trits) != T2_N:
            raise SystemExit("T2 trit length mismatch")
        return trits
    if image == "t16":
        trits = t16_trits()
        if len(trits) != T16_N:
            raise SystemExit("T16 trit length mismatch")
        return trits
    if image == "pr16":
        trits = pr16_trits()
        if len(trits) != PR16_N:
            raise SystemExit("PR16 trit length mismatch")
        return trits
    if image == "b2q":
        trits = b2q_trits()
        if len(trits) != B2Q_N:
            raise SystemExit("B2Q trit length mismatch")
        return trits
    if image == "t32":
        trits = t32_trits()
        if len(trits) != T32_N:
            raise SystemExit("T32 trit length mismatch")
        return trits
    if image == "macro":
        return load_macro_trits(macro)
    raise SystemExit(f"unknown image {image!r}; use pilot7, t2, t16, t32, or macro")


def emit_explicit_family(trits: list[int], p: int, gen_dir: Path) -> dict:
    layout = build_bank_layout(trits, p)
    dw = layout.depth_words
    init_p = emit_init_p_read_sv(trits, p, len(trits))
    init_s = emit_init_s_read_sv(trits, p, len(trits))
    logic = emit_logic_inferred_sv(trits, p, len(trits))
    write_text(gen_dir / f"weight_init_p_P{p}.sv", init_p)
    lut_wrap = emit_legacy_trit_addr_wrapper(
        "",
        p,
        len(trits),
        module="weight_lut_read_p",
        read_mod="weight_init_p_read_p",
    )
    init_s_wrap = emit_legacy_trit_addr_wrapper(
        "",
        p,
        len(trits),
        module="weight_init_s_trit_read_p",
        read_mod="weight_init_s_read_p",
    )
    logic_wrap = emit_legacy_trit_addr_wrapper(
        "",
        p,
        len(trits),
        module="weight_logic_trit_read_p",
        read_mod="weight_logic_inferred_p",
    )
    write_text(gen_dir / f"weight_init_s_P{p}.sv", init_s)
    write_text(gen_dir / f"weight_init_s_read_P{p}.sv", init_s_wrap)
    write_text(gen_dir / f"weight_logic_inferred_P{p}.sv", logic)
    write_text(gen_dir / f"weight_logic_trit_read_P{p}.sv", logic_wrap)
    write_text(gen_dir / f"weight_lut_read_P{p}.sv", lut_wrap)
    return {
        "p": p,
        "depth_words": dw,
        "init_p_leaves_projected": expected_init_p_leaves(p, dw),
        "init_s_leaves_projected": expected_init_s_leaves(p, dw),
        "logical_digest": layout.logical_digest,
        "word_digest": layout.word_digest,
    }


def _addr_width(n_trits: int) -> int:
    if n_trits <= 1:
        return 1
    return max(1, math.ceil(math.log2(n_trits)))


def emit_const_fold_p(trits: list[int], p: int, path: Path) -> None:
    addr_w = _addr_width(len(trits))
    addr_param = f"{addr_w - 1}:0"
    lit_w = max(addr_w, 1)
    case_lines = [f"        {lit_w}'d{ix}: trit_at = 2'b{code:02b};" for ix, code in enumerate(trits)]
    lines = [
        "`default_nettype none",
        f"// Const-folded literals ({len(trits)} trits), read width P={p}.",
        "module weight_const_fold_p #(",
        "  parameter int P = 1",
        ") (",
        "  input  wire             clk,",
        f"  input  wire [{addr_param}]      base_addr,",
        "  output logic [2*P-1:0]  trit_pack",
        ");",
        f"  function automatic logic [1:0] trit_at(input logic [{addr_param}] a);",
        "    unique case (a)",
        *case_lines,
        "      default: trit_at = 2'b00;",
        "    endcase",
        "  endfunction",
        "  integer k;",
        f"  logic [{addr_param}] a;",
        "  always_ff @(posedge clk) begin",
        "    for (k = 0; k < P; k = k + 1) begin",
        f"      a = base_addr + k[{addr_param}];",
        "      trit_pack[2*k +: 2] <= trit_at(a);",
        "    end",
        "  end",
        "endmodule",
        "`default_nettype wire",
        "",
    ]
    path.write_text("\n".join(lines))


def ooc_verilator_defines(style: str) -> list[str]:
    defs = ["-DWEIGHT_STORAGE_SLICE"]
    if style in (STYLE_LUT, STYLE_INIT_P):
        defs.append("-DWEIGHT_STORAGE_USE_GEN_LUT")
    if style in (STYLE_LUT, STYLE_INIT_P, STYLE_INIT_S):
        defs.append("-DWEIGHT_STORAGE_YOSYS_PRIM")
    if style == STYLE_INIT_S:
        defs.append("-DWEIGHT_STORAGE_USE_GEN_INIT_S")
    elif style == STYLE_DIST:
        defs.append("-DWEIGHT_STORAGE_USE_WORD_HEX")
    elif style == STYLE_BRAM:
        defs.extend(["-DWEIGHT_STORAGE_USE_WORD_HEX", "-DWEIGHT_STORAGE_FORCE_BLOCK_RAM"])
    elif style == STYLE_LOGIC:
        defs.append("-DWEIGHT_STORAGE_USE_GEN_LOGIC")
    return defs


def ooc_verilator_sources(style: str, p: int) -> list[Path]:
    """Elaboration closure for one OOC storage family (Verilator lint / sim)."""
    if style not in STYLE_INDEX:
        raise ValueError(f"unknown OOC style {style!r}")
    gen = GEN
    if style == STYLE_FREE:
        return [
            RTL / "lut6_trit_cell.sv",
            RTL / "ternary_mac_p.sv",
            RTL / "weight_free_read_p.sv",
            RTL / "weight_unit_p.sv",
            RTL / "weight_storage_mem_p.sv",
            gen / f"weight_const_fold_P{p}.sv",
            gen / f"top_{style}_P{p}.sv",
        ]
    files = [
        RTL / "lut6_trit_cell.sv",
        RTL / "ternary_mac_p.sv",
        RTL / "weight_free_read_p.sv",
        RTL / "weight_unit_p.sv",
        RTL / "weight_storage_mem_p.sv",
        gen / f"weight_const_fold_P{p}.sv",
        gen / f"top_{style}_P{p}.sv",
    ]
    if style in (STYLE_LUT, STYLE_INIT_P):
        files.insert(5, gen / f"weight_init_p_P{p}.sv")
        files.insert(6, gen / f"weight_lut_read_P{p}.sv")
    elif style == STYLE_INIT_S:
        files.insert(5, gen / f"weight_init_s_P{p}.sv")
        files.insert(6, gen / f"weight_init_s_read_P{p}.sv")
    elif style == STYLE_LOGIC:
        files.insert(5, gen / f"weight_logic_inferred_P{p}.sv")
        files.insert(6, gen / f"weight_logic_trit_read_P{p}.sv")
    elif style == STYLE_CONST:
        pass
    return files


def _ooc_top_sv(mod: str, p: int, style_ix: int, *, depth: int, addr_w: int) -> str:
    return f"""`default_nettype none
// OOC probe top: matched six-family closure through weight_unit_p (OP primary, A8).
module {mod} (
  input  wire       clk,
  input  wire       rst_n,
  input  wire       stim,
  output logic [7:0] probe
);
  localparam int P = {p};
  localparam int STYLE_IX = {style_ix};

  (* keep *) logic req_valid;
  (* keep *) wire  req_ready;
  (* keep *) logic [{addr_w - 1}:0] req_addr;
  (* keep *) logic [7:0] req_tag;
  (* keep *) logic signed [7:0] req_act_op;
  (* keep *) logic signed [8*P-1:0] req_act_ip;
  (* keep *) logic req_first;
  (* keep *) logic req_last;

  logic rsp_valid;
  wire  rsp_ready;
  logic signed [32*P-1:0] rsp_partial_op;
  logic signed [31:0] rsp_partial_ip;
  logic [2*P-1:0] rsp_trits;
  logic [7:0] rsp_tag;
  logic rsp_first;
  logic rsp_last;
  logic rsp_error;
  logic [3:0] rsp_error_code;
  logic diagnostic_error;
  logic fatal_error;

  assign rsp_ready = 1'b1;

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      req_valid <= 1'b0;
      req_addr <= '0;
      req_act_op <= '0;
      req_act_ip <= '0;
      req_tag <= '0;
      req_first <= 1'b0;
      req_last <= 1'b0;
    end else begin
      req_valid <= !fatal_error;
      if (req_valid && req_ready) begin
        req_addr <= {{req_addr[9:0], stim}};
        req_act_op <= {{req_act_op[6:0], stim}};
        req_act_ip <= {{req_act_ip[8*P-2:0], stim}};
        req_tag <= {{req_tag[6:0], stim}};
      end
      req_first <= (req_addr == '0);
      req_last  <= stim;
    end
  end

  weight_unit_p #(
    .P(P),
    .DEPTH({depth}),
    .ADDR_W({addr_w}),
    .ACT_W(8),
    .STYLE(STYLE_IX),
    .SCHEDULE_IP(0)
  ) u_unit (
    .clk(clk),
    .rst_n(rst_n),
    .req_valid(req_valid),
    .req_ready(req_ready),
    .req_addr(req_addr),
    .req_tag(req_tag),
    .req_act_op(req_act_op),
    .req_act_ip(req_act_ip),
    .req_first(req_first),
    .req_last(req_last),
    .rsp_valid(rsp_valid),
    .rsp_ready(rsp_ready),
    .rsp_partial_ip(rsp_partial_ip),
    .rsp_partial_op(rsp_partial_op),
    .rsp_trits(rsp_trits),
    .rsp_tag(rsp_tag),
    .rsp_first(rsp_first),
    .rsp_last(rsp_last),
    .rsp_error(rsp_error),
    .rsp_error_code(rsp_error_code),
    .diagnostic_error(diagnostic_error),
    .fatal_error(fatal_error)
  );

  logic [7:0] trit_obs;
  always_comb trit_obs = 8'(rsp_trits);

  integer ki;
  logic [31:0] fold_op;
  always_comb begin
    fold_op = 32'd0;
    for (ki = 0; ki < P; ki = ki + 1)
      fold_op ^= rsp_partial_op[32*ki +: 32];
  end

  always_ff @(posedge clk) begin
    if (!rst_n)
      probe <= '0;
    else
      probe <= fold_op[7:0]
             ^ fold_op[15:8]
             ^ fold_op[23:16]
             ^ fold_op[31:24]
             ^ rsp_partial_ip[7:0]
             ^ rsp_partial_ip[15:8]
             ^ trit_obs
             ^ {{7'b0, rsp_valid}}
             ^ {{7'b0, rsp_error}}
             ^ {{7'b0, stim}};
  end
endmodule
`default_nettype wire
"""


def emit_ooc_top(style: str, p: int, path: Path, *, depth: int) -> None:
    """Tiny-IO OOC top driving S0 weight_unit_p (Brief C req/rsp, Brief D storage)."""
    mod = f"p_storage_{style}_P{p}"
    if style not in STYLE_INDEX:
        raise SystemExit(f"unknown OOC style {style!r}")
    addr_w = _addr_width(depth)
    path.write_text(_ooc_top_sv(mod, p, STYLE_INDEX[style], depth=depth, addr_w=addr_w))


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
        write_logic_bank_hex_files(pack_words(trits, p), p, GEN)
        depth = len(trits)
        ooc_styles = dict.fromkeys([*styles, *OOC_STORAGE_FAMILIES])
        for st in ooc_styles:
            emit_ooc_top(st, p, GEN / f"top_{st}_P{p}.sv", depth=depth)
        meta["banks"].append(bank)
    return meta


def manifest(trits: list[int], banks: list[dict], *, image: str, image_meta: dict) -> dict:
    hist = {0: trits.count(0), 1: trits.count(1), 2: trits.count(2)}
    base = {
        "image": image,
        "trits": len(trits),
        "code_histogram": hist,
        "p_values": list(P_VALUES),
        "explicit_families": list(EXPLICIT_STYLES),
        "sweep_styles": list(SWEEP_STYLES),
        "ooc_families": list(OOC_STORAGE_FAMILIES),
        "banks": banks,
    }
    if image == "pilot7":
        base["image_id"] = "PILOT7"
        base["sha256"] = image_meta.get("sha256", pilot7_digest())
        base.update({k: image_meta[k] for k in ("generation_seed", "zero_fraction", "pattern") if k in image_meta})
    elif image == "t2":
        base["image_id"] = T2_IMAGE_ID
        base["sha256"] = image_meta.get("sha256")
        base.update({k: image_meta[k] for k in ("projection", "inputs", "outputs", "zero_fraction", "pattern") if k in image_meta})
    elif image == "t16":
        base["image_id"] = T16_IMAGE_ID
        base["sha256"] = image_meta.get("sha256")
        base.update({k: image_meta[k] for k in ("projection", "inputs", "outputs", "zero_fraction", "pattern") if k in image_meta})
    elif image == "pr16":
        base["image_id"] = PR16_IMAGE_ID
        base["sha256"] = image_meta.get("sha256")
        base.update(
            {
                k: image_meta[k]
                for k in (
                    "projection",
                    "inputs",
                    "outputs",
                    "zero_fraction",
                    "pattern",
                    "controller_weights_hex_sha256",
                    "logical_trits_sha256",
                )
                if k in image_meta
            }
        )
    elif image == "b2q":
        base["image_id"] = B2Q_IMAGE_ID
        base["sha256"] = image_meta.get("sha256")
        base.update(
            {
                k: image_meta[k]
                for k in (
                    "projection",
                    "inputs",
                    "outputs",
                    "zero_fraction",
                    "pattern",
                    "controller_weights_hex_sha256",
                    "logical_trits_sha256",
                )
                if k in image_meta
            }
        )
    elif image == "t32":
        base["image_id"] = T32_IMAGE_ID
        base["sha256"] = image_meta.get("sha256")
        base.update(
            {
                k: image_meta[k]
                for k in (
                    "projection",
                    "inputs",
                    "outputs",
                    "zero_fraction",
                    "pattern",
                    "controller_weights_hex_sha256",
                )
                if k in image_meta
            }
        )
    else:
        base["macro_index"] = image_meta.get("macro_index", 0)
        base["image_id"] = "M0"
    return base


def main() -> None:
    ap = argparse.ArgumentParser(description="Emit matched P-storage RTL (Brief D/W05 API).")
    ap.add_argument(
        "--image",
        choices=("pilot7", "t2", "t16", "t32", "pr16", "b2q", "macro"),
        default="pilot7",
        help="S0 PILOT7, trained T2/T16/T32/PR16/B2Q, or checkpoint macro",
    )
    ap.add_argument("--macro", type=int, default=0)
    ap.add_argument("--p", type=int, nargs="*", default=list(P_VALUES))
    ap.add_argument("--styles", nargs="*", default=list(SWEEP_STYLES))
    args = ap.parse_args()
    image_meta: dict = {}
    if args.image == "pilot7":
        image_meta = write_pilot7_hex(GEN / "pilot7_trits.hex")
    elif args.image == "t2":
        image_meta = write_t2_hex(GEN / "t2_trits.hex")
    elif args.image == "t16":
        image_meta = write_t16_hex(GEN / "t16_trits.hex")
    elif args.image == "pr16":
        image_meta = write_pr16_hex(GEN / "pr16_trits.hex")
    elif args.image == "b2q":
        image_meta = write_b2q_hex(GEN / "b2q_trits.hex")
    elif args.image == "t32":
        image_meta = write_t32_hex(GEN / "t32_trits.hex")
    else:
        image_meta = {"macro_index": args.macro}
    trits = load_image_trits(image=args.image, macro=args.macro)
    meta = emit_all(trits, args.p, args.styles)
    # Brief E (W06): even/odd bank images for family U and projected PILOT7 plan.
    for p in args.p:
        emit_bank_hex(
            trits,
            p,
            GEN / f"weight_words_P{p}_even.hex",
            GEN / f"weight_words_P{p}_odd.hex",
        )
    write_pilot7_manifest(GEN / "pilot7_bram_plan.json")
    (GEN / "manifest.json").write_text(
        json.dumps(manifest(trits, meta["banks"], image=args.image, image_meta=image_meta), indent=2) + "\n"
    )
    print("wrote", GEN)


if __name__ == "__main__":
    main()