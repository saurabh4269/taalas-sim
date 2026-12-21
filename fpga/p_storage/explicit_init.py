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
        "  always_ff @(posedge clk) begin",
        "    for (k = 0; k < P; k = k + 1)",
        "      trit_pack[2*k +: 2] <= {lane_o6[k], lane_o5[k]};",
        "  end",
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


def emit_lutram_word_sv(coeffs: list[int], p: int, n_trits: int, *, depth_label: str = "DEPTH") -> str:
    """One packed word / distributed LUTRAM (async read, sticky-0 write for libmap)."""
    dw = word_depth(n_trits, p)
    aw = addr_width(dw)
    width = 2 * p
    lines = [
        "`default_nettype none",
        f"// LUTRAM word ROM: P={p}, Dw={dw} (pre-packed word hex at synth).",
        "module weight_lutram_word_p #(",
        "  parameter int P = 1,",
        f"  parameter int {depth_label} = {n_trits},",
        f"  parameter int ADDR_W = {aw}",
        ") (",
        "  input  wire              clk,",
        "  input  wire [ADDR_W-1:0] word_addr,",
        "  output logic [2*P-1:0]   trit_pack",
        ");",
        f"  localparam int NWORDS = {dw};",
        f"  localparam int WWORD = {width};",
    ]
    if dw <= 1:
        lines.append("  localparam int WORD_AW = 1;")
    else:
        lines.append(f"  localparam int WORD_AW = {aw};")
    lines += [
        "`ifdef WEIGHT_STORAGE_YOSYS_OOC",
        '  (* ram_style = "distributed", rom_style = "distributed" *)',
        "`else",
        '  (* ram_style = "distributed", rom_style = "distributed" *)',
        "`endif",
        "  logic [WWORD-1:0] mem [0:NWORDS-1];",
        "  logic [WWORD-1:0] mem_rd;",
        "  wire [WORD_AW-1:0] ra = word_addr[WORD_AW-1:0];",
        "  (* keep *) wire [WORD_AW-1:0] ra_live = ra;",
        "  always_comb mem_rd = mem[ra_live];",
        "  initial begin",
        "`ifdef WEIGHT_STORAGE_USE_WORD_HEX",
        '    `include "word_hex.svh"',
        "    $readmemh(`WEIGHT_STORAGE_WORD_HEX, mem);",
        "`else",
        "    mem[0] = '0;",
        "`endif",
        "  end",
        "  (* keep *) logic dummy_we = 1'b0;",
        "  always_ff @(posedge clk) begin",
        "    dummy_we <= dummy_we;",
        "    if (dummy_we)",
        "      mem[0] <= mem[0];",
        "    trit_pack <= mem_rd;",
        "  end",
        "endmodule",
        "`default_nettype wire",
        "",
    ]
    return "\n".join(lines)


def emit_bram_word_sv(coeffs: list[int], p: int, n_trits: int, *, depth_label: str = "DEPTH") -> str:
    """Synchronous block-ROM word reader (maps to RAMB18/36 under Yosys memory_libmap)."""
    dw = word_depth(n_trits, p)
    aw = addr_width(dw)
    width = 2 * p
    lines = [
        "`default_nettype none",
        f"// BRAM word ROM: P={p}, Dw={dw} (pre-packed word hex at synth).",
        "module weight_bram_word_p #(",
        "  parameter int P = 1,",
        f"  parameter int {depth_label} = {n_trits},",
        f"  parameter int ADDR_W = {aw}",
        ") (",
        "  input  wire              clk,",
        "  input  wire [ADDR_W-1:0] word_addr,",
        "  output logic [2*P-1:0]   trit_pack",
        ");",
        f"  localparam int NWORDS = {dw};",
        f"  localparam int WWORD = {width};",
        f"  localparam int WORD_AW = {max(aw, 1)};",
        "  (* keep *) wire [WORD_AW-1:0] ra_live = word_addr[WORD_AW-1:0];",
        "`ifdef WEIGHT_STORAGE_YOSYS_OOC",
        '  (* ram_style = "block", rom_style = "block" *)',
        "`else",
        '  (* ram_style = "block", rom_style = "block" *)',
        "`endif",
        "  logic [WWORD-1:0] mem [0:NWORDS-1];",
        "  initial begin",
        "`ifdef WEIGHT_STORAGE_USE_WORD_HEX",
        '    `include "word_hex.svh"',
        "    $readmemh(`WEIGHT_STORAGE_WORD_HEX, mem);",
        "`else",
        "    mem[0] = '0;",
        "`endif",
        "  end",
        "  always_ff @(posedge clk)",
        "    trit_pack <= mem[ra_live];",
        "endmodule",
        "`default_nettype wire",
        "",
    ]
    return "\n".join(lines)


def emit_logic_inferred_sv(coeffs: list[int], p: int, n_trits: int, *, depth_label: str = "DEPTH") -> str:
    """Behavioral packed-word ROM (LOGIC family); no coefficient LUT primitives."""
    dw = word_depth(n_trits, p)
    aw = addr_width(dw)
    from fpga.p_storage.layout import pack_words

    words = pack_words(coeffs, p)
    width = 2 * p
    hexw = (width + 3) // 4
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


def _trit_shift_comb_lines(p: int) -> list[str]:
    """Yosys 0.72-safe trit-linear concat+shift (no variable [sh +: 2*P] part-select)."""
    if p == 1:
        return ["  assign pack_comb = tr0[2*P-1:0];"]
    hi = 4 * p - 1
    lines = [
        f"  logic [{hi}:0] wide_cat;",
        "  assign wide_cat = {tr1, tr0};",
        "  always_comb unique case (sh)",
    ]
    for sh in range(0, 2 * p, 2):
        msb = sh + 2 * p - 1
        lines.append(f"    {sh}: pack_comb = wide_cat[{msb}:{sh}];")
    lines += ["    default: pack_comb = '0;", "  endcase"]
    return lines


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
        "  (* keep *) wire [ADDR_W-1:0] base_live = base_addr;",
        "  logic [2*P-1:0] pack_comb;",
        "  logic [ADDR_W-1:0] word0, word1;",
        "  integer sh;",
    ]
    if p == 1:
        lines += [
            "  assign word0 = base_live;",
            "  assign word1 = '0;",
            "  assign sh = 0;",
        ]
    else:
        lines += [
            "  assign word0 = base_live / P;",
            "  assign word1 = word0 + 1'b1;",
            f"  assign sh = integer'(base_live %{p}) * 2;",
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
        *_trit_shift_comb_lines(p),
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