"""INIT-P / INIT-S leaf math and SystemVerilog emission (S0 §§5.2–5.3)."""

from __future__ import annotations

import math
from pathlib import Path

from fpga.lut_trit import decode_lut
from fpga.p_storage.layout import addr_width, trit_at_word


def init_p_groups(depth_words: int) -> int:
    return math.ceil(depth_words / 32)


def init_s_groups(depth_words: int) -> int:
    return math.ceil(depth_words / 64)


def expected_init_p_leaves(p: int, depth_words: int) -> int:
    return p * init_p_groups(depth_words)


def expected_init_s_leaves(p: int, depth_words: int) -> int:
    return 2 * p * init_s_groups(depth_words)


def word_depth(n_trits: int, p: int) -> int:
    return (n_trits + p - 1) // p


def init_p_leaf_init(coeffs: list[int], p: int, n_trits: int, lane: int, group: int) -> int:
    lo = hi = 0
    depth_words = word_depth(n_trits, p)
    for t in range(32):
        w = group * 32 + t
        code = trit_at_word(coeffs, p, w, lane) if w < depth_words else 0
        if code & 1:
            lo |= 1 << t
        if code & 2:
            hi |= 1 << t
    init = (hi << 32) | lo
    if decode_lut(init) != _leaf_codes(coeffs, p, n_trits, lane, group):
        raise ValueError(f"INIT-P round-trip failed lane={lane} group={group}")
    return init


def _leaf_codes(coeffs: list[int], p: int, n_trits: int, lane: int, group: int) -> list[int]:
    depth_words = word_depth(n_trits, p)
    return [
        trit_at_word(coeffs, p, group * 32 + t, lane) if group * 32 + t < depth_words else 0
        for t in range(32)
    ]


def init_s_plane_init(
    coeffs: list[int], p: int, n_trits: int, lane: int, group: int, plane: int
) -> int:
    init = 0
    depth_words = word_depth(n_trits, p)
    for t in range(64):
        w = group * 64 + t
        if w < depth_words:
            bit = (trit_at_word(coeffs, p, w, lane) >> plane) & 1
            if bit:
                init |= 1 << t
    return init & ((1 << 64) - 1)


def emit_init_p_read_sv(coeffs: list[int], p: int, n_trits: int, *, depth_label: str = "DEPTH") -> str:
    dw = word_depth(n_trits, p)
    aw = addr_width(dw)
    groups = init_p_groups(dw)
    leaves = expected_init_p_leaves(p, dw)

    lines: list[str] = [
        "`default_nettype none",
        f"// INIT-P aligned storage: {leaves} projected LUT6_2 leaves, P={p}, Dw={dw}.",
        "(* keep_hierarchy = \"yes\" *)",
        "module weight_init_p_read_p #(",
        "  parameter int P = 1,",
        f"  parameter int {depth_label} = {n_trits},",
        f"  parameter int ADDR_W = {aw}",
        ") (",
        "  input  wire             clk,",
        "  input  wire [ADDR_W-1:0] word_addr,",
        "  output logic [2*P-1:0] trit_pack",
        ");",
        "  logic vcc;",
        "  assign vcc = 1'b1;",
        f"  logic [P-1:0] lane_o5;",
        f"  logic [P-1:0] lane_o6;",
    ]
    if groups > 1:
        lines.append(f"  wire [{groups - 1}:0] grp_sel = word_addr[ADDR_W-1:5];")

    for lane in range(p):
        o5s: list[str] = []
        o6s: list[str] = []
        for group in range(groups):
            init = init_p_leaf_init(coeffs, p, n_trits, lane, group)
            cell = f"u_p{lane}_g{group}"
            lines.append(f"  wire {cell}_o5, {cell}_o6;")
            lines.append(
                f"`ifdef WEIGHT_STORAGE_YOSYS_PRIM\n"
                f"  (* keep *) LUT6_2 #(.INIT(64'h{init:016x})) {cell} (\n"
                f"    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),\n"
                f"    .I3(word_addr[3]), .I4(word_addr[4]), .I5(vcc),\n"
                f"    .O5({cell}_o5), .O6({cell}_o6));\n"
                f"`else\n"
                f"  lut6_trit_cell #(.INIT(64'h{init:016x})) {cell} ("
                f".col(word_addr[4:0]), .vcc(vcc), .o5({cell}_o5), .o6({cell}_o6));\n"
                f"`endif"
            )
            o5s.append(f"{cell}_o5")
            o6s.append(f"{cell}_o6")
        if groups == 1:
            lines.append(f"  assign lane_o5[{lane}] = {o5s[0]};")
            lines.append(f"  assign lane_o6[{lane}] = {o6s[0]};")
        else:
            width = max(1, math.ceil(math.log2(groups)))
            lines.append("  always_comb begin")
            lines.append("    unique case (grp_sel)")
            for g in range(groups):
                lines.append(
                    f"      {width}'d{g}: begin lane_o5[{lane}] = {o5s[g]}; "
                    f"lane_o6[{lane}] = {o6s[g]}; end"
                )
            lines.append(f"      default: begin lane_o5[{lane}] = 1'b0; lane_o6[{lane}] = 1'b0; end")
            lines.append("    endcase")
            lines.append("  end")

    lines += [
        "  integer k;",
        "`ifdef MATCHED_V2_SIM",
        "  always_comb begin",
        "    for (k = 0; k < P; k = k + 1)",
        "      trit_pack[2*k +: 2] = {lane_o6[k], lane_o5[k]};",
        "  end",
        "`else",
        "  always_ff @(posedge clk) begin",
        "    for (k = 0; k < P; k = k + 1)",
        "      trit_pack[2*k +: 2] <= {lane_o6[k], lane_o5[k]};",
        "  end",
        "`endif",
        "endmodule",
        "`default_nettype wire",
        "",
    ]
    return "\n".join(lines)


def emit_init_s_read_sv(coeffs: list[int], p: int, n_trits: int, *, depth_label: str = "DEPTH") -> str:
    dw = word_depth(n_trits, p)
    aw = addr_width(dw)
    groups = init_s_groups(dw)
    leaves = expected_init_s_leaves(p, dw)

    lines: list[str] = [
        "`default_nettype none",
        f"// INIT-S aligned storage: {leaves} projected LUT6 leaves, P={p}, Dw={dw}.",
        "(* keep_hierarchy = \"yes\" *)",
        "module weight_init_s_read_p #(",
        "  parameter int P = 1,",
        f"  parameter int {depth_label} = {n_trits},",
        f"  parameter int ADDR_W = {aw}",
        ") (",
        "  input  wire             clk,",
        "  input  wire [ADDR_W-1:0] word_addr,",
        "  output logic [2*P-1:0] trit_pack",
        ");",
        f"  logic [P-1:0] lane_b0;",
        f"  logic [P-1:0] lane_b1;",
    ]
    if groups > 1:
        lines.append(f"  wire [{groups - 1}:0] grp_sel = word_addr[ADDR_W-1:6];")

    for lane in range(p):
        p0s: list[str] = []
        p1s: list[str] = []
        for group in range(groups):
            init0 = init_s_plane_init(coeffs, p, n_trits, lane, group, 0)
            init1 = init_s_plane_init(coeffs, p, n_trits, lane, group, 1)
            cell0 = f"u_s{lane}_g{group}_p0"
            cell1 = f"u_s{lane}_g{group}_p1"
            lines.append(f"  wire {cell0}_y, {cell1}_y;")
            lines.append(
                f"`ifdef WEIGHT_STORAGE_YOSYS_PRIM\n"
                f"  (* keep *) LUT6 #(.INIT(64'h{init0:016x})) {cell0} (\n"
                f"    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),\n"
                f"    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O({cell0}_y));\n"
                f"  (* keep *) LUT6 #(.INIT(64'h{init1:016x})) {cell1} (\n"
                f"    .I0(word_addr[0]), .I1(word_addr[1]), .I2(word_addr[2]),\n"
                f"    .I3(word_addr[3]), .I4(word_addr[4]), .I5(word_addr[5]), .O({cell1}_y));\n"
                f"`else\n"
                f"  lut6_bit_plane #(.INIT(64'h{init0:016x})) {cell0} ("
                f".addr(word_addr[5:0]), .out({cell0}_y));\n"
                f"  lut6_bit_plane #(.INIT(64'h{init1:016x})) {cell1} ("
                f".addr(word_addr[5:0]), .out({cell1}_y));\n"
                f"`endif"
            )
            p0s.append(f"{cell0}_y")
            p1s.append(f"{cell1}_y")
        if groups == 1:
            lines.append(f"  assign lane_b0[{lane}] = {p0s[0]};")
            lines.append(f"  assign lane_b1[{lane}] = {p1s[0]};")
        else:
            width = max(1, math.ceil(math.log2(groups)))
            lines.append("  always_comb begin")
            lines.append("    unique case (grp_sel)")
            for g in range(groups):
                lines.append(
                    f"      {width}'d{g}: begin lane_b0[{lane}] = {p0s[g]}; "
                    f"lane_b1[{lane}] = {p1s[g]}; end"
                )
            lines.append(f"      default: begin lane_b0[{lane}] = 1'b0; lane_b1[{lane}] = 1'b0; end")
            lines.append("    endcase")
            lines.append("  end")

    lines += [
        "  integer k;",
        "  always_ff @(posedge clk) begin",
        "    for (k = 0; k < P; k = k + 1)",
        "      trit_pack[2*k +: 2] <= {lane_b1[k], lane_b0[k]};",
        "  end",
        "endmodule",
        "`default_nettype wire",
        "",
    ]
    return "\n".join(lines)


# Yosys openXC7 maps monolithic readmemh arrays above roughly 4k×8b words to RAMB36
# despite rom_style=logic (T32 holdout); bank so each logical ROM stays shallow (L-111, ADR-103).
LOGIC_BANK_MAX_DEPTH = 1024


def _logic_bank_plan(dw: int) -> tuple[int, int, int]:
    """Return (bank_depth, n_banks, bank_addr_w) for banked readmemh LOGIC."""
    if dw <= LOGIC_BANK_MAX_DEPTH:
        return dw, 1, addr_width(dw)
    bank_depth = LOGIC_BANK_MAX_DEPTH
    n_banks = (dw + bank_depth - 1) // bank_depth
    return bank_depth, n_banks, addr_width(bank_depth)


def write_logic_bank_hex_files(words: list[int], p: int, gen_dir: Path) -> None:
    """Split packed word hex into per-bank files for banked LOGIC ROM emission."""
    gen_dir = Path(gen_dir)
    gen_dir.mkdir(parents=True, exist_ok=True)
    dw = len(words)
    bank_depth, n_banks, _ = _logic_bank_plan(dw)
    if n_banks <= 1:
        return
    hexw = max(1, (2 * p + 3) // 4)
    for bi in range(n_banks):
        start = bi * bank_depth
        chunk = words[start : start + bank_depth]
        bank_path = gen_dir / f"weight_words_P{p}_logic_bank{bi}.hex"
        lines = [f"{w:0{hexw}x}" for w in chunk]
        bank_path.write_text("\n".join(lines) + "\n")


def emit_logic_inferred_sv(coeffs: list[int], p: int, n_trits: int, *, depth_label: str = "DEPTH") -> str:
    """Behavioral packed-word ROM (LOGIC family); no coefficient LUT primitives."""
    dw = word_depth(n_trits, p)
    aw = addr_width(dw)
    from fpga.p_storage.layout import pack_words

    words = pack_words(coeffs, p)
    width = 2 * p
    hexw = (width + 3) // 4
    # Shallow unique-case ROM on large word counts infers RAMB36 (L-151); T32+ use readmemh only.
    use_case_rom = n_trits <= 2048
    hex_path = f"fpga/gen/p_storage/weight_words_P{p}.hex"
    bank_depth, n_banks, bank_aw = _logic_bank_plan(dw)
    if not use_case_rom:
        if n_banks > 1:
            bank_bits = (n_banks - 1).bit_length()
            lines = [
                "`default_nettype none",
                f"// LOGIC (logic_inferred): banked readmemh ROM, P={p}, Dw={dw}, "
                f"{n_banks}×{bank_depth} (image N={n_trits}).",
                "module weight_logic_inferred_p #(",
                "  parameter int P = 1,",
                f"  parameter int {depth_label} = {n_trits},",
                f"  parameter int ADDR_W = {aw}",
                ") (",
                "  input  wire             clk,",
                "  input  wire [ADDR_W-1:0] word_addr,",
                "  output logic [2*P-1:0] trit_pack",
                ");",
                f"  localparam int BANK_DEPTH = {bank_depth};",
                f"  localparam int BANKS = {n_banks};",
                f"  localparam int BANK_AW = {bank_aw};",
            ]
            for bi in range(n_banks):
                lines.append(
                    f"  (* rom_style = \"logic\" *) logic [{width - 1}:0] rom_bank{bi} "
                    f"[0:BANK_DEPTH-1];"
                )
            lines.append("  initial begin")
            for bi in range(n_banks):
                bank_hex = f"fpga/gen/p_storage/weight_words_P{p}_logic_bank{bi}.hex"
                end_local = min(bank_depth, dw - bi * bank_depth) - 1
                lines.append(
                    f"    $readmemh(\"{bank_hex}\", rom_bank{bi}, 0, {end_local});"
                )
            lines.append("  end")
            lines += [
                f"  wire [BANK_AW-1:0] local_addr = word_addr[BANK_AW-1:0];",
                f"  wire [{bank_bits - 1}:0] bank_sel = word_addr[BANK_AW+:{bank_bits}];",
                f"  logic [{width - 1}:0] word;",
                "  always_comb begin",
                "    unique case (bank_sel)",
            ]
            for bi in range(n_banks):
                lines.append(f"      {bank_bits}'d{bi}: word = rom_bank{bi}[local_addr];")
            lines += [
                f"      default: word = {width}'b0;",
                "    endcase",
                "  end",
                "  always_ff @(posedge clk)",
                "    trit_pack <= word;",
                "endmodule",
                "`default_nettype wire",
                "",
            ]
            return "\n".join(lines)
        lines = [
            "`default_nettype none",
            f"// LOGIC (logic_inferred): readmemh ROM, P={p}, Dw={dw} (image N={n_trits}).",
            "module weight_logic_inferred_p #(",
            "  parameter int P = 1,",
            f"  parameter int {depth_label} = {n_trits},",
            f"  parameter int ADDR_W = {aw}",
            ") (",
            "  input  wire             clk,",
            "  input  wire [ADDR_W-1:0] word_addr,",
            "  output logic [2*P-1:0] trit_pack",
            ");",
            f"  (* rom_style = \"logic\" *) logic [{width - 1}:0] rom [0:{dw - 1}];",
            "  initial begin",
            f"    $readmemh(\"{hex_path}\", rom);",
            "  end",
            "  always_ff @(posedge clk)",
            "    trit_pack <= rom[word_addr];",
            "endmodule",
            "`default_nettype wire",
            "",
        ]
        return "\n".join(lines)
    case_lines = [
        f"        {aw}'d{wi}: word = {width}'h{w:0{hexw}x};" for wi, w in enumerate(words)
    ]
    lines = [
        "`default_nettype none",
        f"// LOGIC (logic_inferred): packed behavioral ROM, P={p}, Dw={dw}.",
        "module weight_logic_inferred_p #(",
        "  parameter int P = 1,",
        f"  parameter int {depth_label} = {n_trits},",
        f"  parameter int ADDR_W = {aw}",
        ") (",
        "  input  wire             clk,",
        "  input  wire [ADDR_W-1:0] word_addr,",
        "  output logic [2*P-1:0] trit_pack",
        ");",
        f"  logic [{width - 1}:0] word;",
        "  always_comb begin",
        "    unique case (word_addr)",
        *case_lines,
        f"      default: word = {width}'b0;",
        "    endcase",
        "  end",
        "  always_ff @(posedge clk)",
        "    trit_pack <= word;",
        "endmodule",
        "`default_nettype wire",
        "",
    ]
    return "\n".join(lines)


def emit_trit_linear_word_wrapper(
    inner: str,
    p: int,
    n_trits: int,
    *,
    module: str,
    read_mod: str,
    depth_label: str = "DEPTH",
) -> str:
    """Trit-linear reader: two packed words + shift (matches weight_storage_legacy_p semantics)."""
    dw = word_depth(n_trits, p)
    aw = addr_width(dw)
    addr_w = max(aw, 11)
    lines = [
        "`default_nettype none",
        f"// Trit-linear wrapper over aligned word reader ({read_mod}), P={p}.",
        f"module {module} #(",
        "  parameter int P = 1,",
        f"  parameter int {depth_label} = {n_trits},",
        f"  parameter int ADDR_W = {addr_w}",
        ") (",
        "  input  wire             clk,",
        "  input  wire [ADDR_W-1:0] base_addr,",
        "  output logic [2*P-1:0] trit_pack",
        ");",
        f"  localparam int WORD_AW = {aw};",
        "  logic [2*P-1:0] pack_comb;",
        "  logic [ADDR_W-1:0] word0, word1;",
        "  integer sh;",
    ]
    if p == 1:
        lines += [
            "  assign word0 = base_addr;",
            "  assign word1 = '0;",
            "  assign sh = 0;",
        ]
    else:
        lines += [
            "  assign word0 = base_addr / P;",
            "  assign word1 = word0 + 1'b1;",
            f"  assign sh = integer'(base_addr %{p}) * 2;",
        ]
    lines += [
        f"  wire [WORD_AW-1:0] wa0 = word0[WORD_AW-1:0];",
        f"  wire [WORD_AW-1:0] wa1 = word1[WORD_AW-1:0];",
        f"  logic [2*P-1:0] tr0, tr1;",
        f"  {read_mod} #(.P(P), .{depth_label}({depth_label}), .ADDR_W(WORD_AW)) u_w0 (",
        "    .clk(clk), .word_addr(wa0), .trit_pack(tr0)",
        "  );",
        f"  {read_mod} #(.P(P), .{depth_label}({depth_label}), .ADDR_W(WORD_AW)) u_w1 (",
        "    .clk(clk), .word_addr(wa1), .trit_pack(tr1)",
        "  );",
        "  logic [4*P-1:0] wide_cat;",
        "  always_comb begin",
        "    wide_cat = {tr1, tr0};",
        "    if (P == 1)",
        "      pack_comb = tr0;",
        "    else",
        "      pack_comb = wide_cat[sh +: 2*P];",
        "  end",
        "  always_ff @(posedge clk)",
        "    trit_pack <= pack_comb;",
        "endmodule",
        "`default_nettype wire",
        "",
    ]
    return inner + "\n" + "\n".join(lines)


def emit_legacy_trit_addr_wrapper(
    inner: str,
    p: int,
    n_trits: int,
    *,
    module: str,
    read_mod: str,
) -> str:
    """Alias for matched trit-linear addressing across OOC families."""
    return emit_trit_linear_word_wrapper(
        inner, p, n_trits, module=module, read_mod=read_mod, depth_label="DEPTH"
    )


def write_text(path: Path, text: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text)