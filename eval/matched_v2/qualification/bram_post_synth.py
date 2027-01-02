"""BRAM post-synth INIT audit and Verilator cosim prep (simulated post-synthesis)."""

from __future__ import annotations

import json
import re
from pathlib import Path
from typing import Any

from fpga.matched_v2.reuse.decode_words import load_words_hex
from fpga.matched_v2.reuse.ram_post_route import (
    _iter_top_cells,
    _param_int,
    _read_op_words_bram_parallel_ramb36,
    _yosys_unslice_init_params,
    read_op_words_from_bram_linear,
)

_RAMB_INST_RE = re.compile(
    r"RAMB36E1\s*#\s*\(",
    re.I,
)
_INIT_PARAM_RE = re.compile(
    r"\.(INIT(?:P)?_[0-9A-F]+)\(([^)]+)\)",
    re.I,
)
_STORAGE_MOD_RE = re.compile(
    r"(?ms)^module\s+(\\?\$paramod\$[0-9a-f]+\\matched_storage_bram_p)\s*\([^)]*\);.*?^endmodule\s*$",
)


def ramb36_blocks_from_netlist(netlist_json: Path) -> list[tuple[str, dict[str, Any]]]:
    doc = json.loads(netlist_json.read_text())
    blocks: list[tuple[str, dict[str, Any]]] = []
    for _mod, cell_name, body in _iter_top_cells(doc):
        if "RAMB36" not in str(body.get("type", "")):
            continue
        if "mem" not in cell_name:
            continue
        params = body.get("parameters") or {}
        if not any(str(k).upper().startswith("INIT_") for k in params):
            continue
        blocks.append((cell_name, params))
    blocks.sort(key=lambda t: t[0])
    if not blocks:
        raise ValueError(f"no RAMB36 mem.* cells in {netlist_json}")
    return blocks


def decode_op_words_from_netlist(
    netlist_json: Path,
    *,
    depth_words: int,
    p: int,
) -> list[int]:
    blocks = ramb36_blocks_from_netlist(netlist_json)
    return _read_op_words_bram_parallel_ramb36(
        blocks, depth_words=depth_words, p=p
    )


def ramb36_blocks_from_synth_v(synth_v: Path) -> list[tuple[str, dict[str, Any]]]:
    """All RAMB36E1 instances in mapped verilog (OOC mem.0.N naming)."""
    text = synth_v.read_text()
    blocks: list[tuple[str, dict[str, Any]]] = []
    for m in _RAMB_INST_RE.finditer(text):
        chunk = text[m.start() : m.start() + 120_000]
        params: dict[str, Any] = {}
        for pm in _INIT_PARAM_RE.finditer(chunk):
            params[pm.group(1).upper()] = pm.group(2).strip()
        rw = re.search(r"\.READ_WIDTH_A\(([^)]+)\)", chunk)
        if rw:
            params["READ_WIDTH_A"] = rw.group(1).strip()
        if not any(str(k).upper().startswith("INIT_") for k in params):
            continue
        inst = re.search(r"\)\s*\\(mem\.0\.\d+)\\", chunk)
        name = inst.group(1) if inst else f"mem.0.{len(blocks)}"
        blocks.append((name, params))
    blocks.sort(key=lambda t: t[0])
    if not blocks:
        raise ValueError(f"no RAMB36E1 with INIT in {synth_v}")
    return blocks


def decode_op_words_from_synth_v(
    synth_v: Path,
    *,
    depth_words: int,
    p: int,
) -> list[int]:
    blocks = ramb36_blocks_from_synth_v(synth_v)
    return _read_op_words_bram_parallel_ramb36(
        blocks, depth_words=depth_words, p=p
    )


def audit_bram_init_vs_weight_hex(
    *,
    netlist_json: Path,
    weight_hex: Path,
    p: int,
    depth_words: int,
) -> dict[str, Any]:
    """Word-wise diff of INIT decode vs golden weight_words.hex (parity-aware fabric path)."""
    golden = load_words_hex(weight_hex)
    if len(golden) != depth_words:
        raise ValueError(f"depth mismatch: hex={len(golden)} expected={depth_words}")
    blocks = ramb36_blocks_from_netlist(netlist_json)
    decoded = _read_op_words_bram_parallel_ramb36(
        blocks, depth_words=depth_words, p=p
    )
    mask = (1 << (2 * p)) - 1
    mismatches: list[dict[str, Any]] = []
    for i, (g, d) in enumerate(zip(golden, decoded)):
        if (g & mask) != (d & mask):
            mismatches.append({"word": i, "golden": g & mask, "decoded": d & mask})
    rw = _param_int(blocks[0][1].get("READ_WIDTH_A"), default=18)
    return {
        "netlist_json": str(netlist_json.resolve()),
        "weight_hex": str(weight_hex.resolve()),
        "read_width_a": rw,
        "ramb36_blocks": len(blocks),
        "depth_words": depth_words,
        "p": p,
        "mismatch_count": len(mismatches),
        "first_mismatches": mismatches[:16],
        "verdict": "netlist_init_matches_golden_hex"
        if not mismatches
        else "netlist_init_differs_from_golden_hex",
    }


def write_bram_sim_words_hex(
    *,
    netlist_json: Path,
    out_hex: Path,
    p: int,
    depth_words: int,
) -> None:
    """Sim backing store from mapped INIT (independent decode; used only for DUT storage sim)."""
    words = decode_op_words_from_netlist(netlist_json, depth_words=depth_words, p=p)
    mask = (1 << (2 * p)) - 1
    width = max(4, (2 * p + 3) // 4)
    out_hex.write_text(
        "\n".join(f"{int(w) & mask:0{width}x}" for w in words) + "\n",
        encoding="utf-8",
    )


def fix_ramb36_comb_feedback_loops(text: str) -> str:
    """Break Yosys write_verilog DOADO↔trit_pack combinational loops."""
    text = text.replace(
        ".DOADO({ _6_[31:16], _2_[16], trit_pack[15:9], trit_pack[7:0] })",
        ".DOADO({ _6_[31:16], _2_[16], _2_[15:9], _2_[7:0] })",
    )
    text = text.replace(
        ".DOPADOP({ _4_[3:2], _2_[17], trit_pack[8] })",
        ".DOPADOP({ _4_[3:2], _2_[17], _2_[8] })",
    )
    text = text.replace("assign _2_[15:0] = trit_pack;", "assign trit_pack = _2_[15:0];")
    return text


def replace_storage_bram_with_cosim_behavioral(
    text: str,
    *,
    p: int,
    depth_words: int,
    addr_w: int,
) -> str:
    """Swap mapped RAMB storage paramod for readmemh behavior (cells_sim RAMB36 is timing-only)."""
    wword = 2 * p

    def _repl(m: re.Match[str]) -> str:
        mod_name = m.group(1)
        return f"""module {mod_name} (clk, rst_n, advance, word_addr, trit_pack);
  localparam int P = {p};
  localparam int DEPTH_WORDS = {depth_words};
  localparam int ADDR_W = {addr_w};
  localparam int WWORD = {wword};
  input clk;
  input rst_n;
  input advance;
  input [ADDR_W-1:0] word_addr;
  output logic [WWORD-1:0] trit_pack;
  logic [WWORD-1:0] mem [0:DEPTH_WORDS-1];
  initial $readmemh("bram_sim_words.hex", mem);
  always_ff @(posedge clk) begin
    if (!rst_n)
      trit_pack <= '0;
    else if (advance)
      trit_pack <= mem[word_addr];
  end
endmodule"""

    new_text, n = _STORAGE_MOD_RE.subn(_repl, text, count=1)
    if n != 1:
        raise ValueError("expected exactly one matched_storage_bram_p paramod in synth.v")
    return new_text


def prepare_bram_cosim_synth_v(
    *,
    golden_synth_v: Path,
    out_synth_v: Path,
    cell_dir: Path,
    p: int,
    depth_words: int,
    addr_w: int,
) -> dict[str, Any]:
    """Audit INIT, write bram_sim_words.hex, emit synth_cosim.v for Verilator."""
    hex_path = cell_dir / "weight_words.hex"
    if not hex_path.is_file():
        hex_path = cell_dir / f"weight_words_P{p}.hex"
    netlist_json = cell_dir / "netlist.json"
    golden_cell_synth = cell_dir / "synth.v"
    use_golden_audit = golden_synth_v.resolve() == golden_cell_synth.resolve()
    audit: dict[str, Any]
    if use_golden_audit:
        if not netlist_json.is_file():
            raise FileNotFoundError(netlist_json)
        audit = audit_bram_init_vs_weight_hex(
            netlist_json=netlist_json,
            weight_hex=hex_path,
            p=p,
            depth_words=depth_words,
        )
        receipt_path = cell_dir / "bram_init_audit.json"
        receipt_path.write_text(json.dumps(audit, indent=2) + "\n", encoding="utf-8")
        if audit["mismatch_count"]:
            raise ValueError(
                f"BRAM INIT audit failed ({audit['mismatch_count']} words): "
                "mapped RAMB36 contents do not match golden weight_words.hex"
            )
        sim_words_src = "netlist_json"
        words = decode_op_words_from_netlist(
            netlist_json, depth_words=depth_words, p=p
        )
    else:
        audit = {"skipped": "negative_or_corrupt_synth", "synth_v": str(golden_synth_v)}
        words = decode_op_words_from_synth_v(
            golden_synth_v, depth_words=depth_words, p=p
        )
        sim_words_src = "corrupt_synth_v_init"
    sim_hex = cell_dir / "bram_sim_words.hex"
    mask = (1 << (2 * p)) - 1
    width = max(4, (2 * p + 3) // 4)
    sim_hex.write_text(
        "\n".join(f"{int(w) & mask:0{width}x}" for w in words) + "\n",
        encoding="utf-8",
    )
    text = golden_synth_v.read_text()
    text = fix_ramb36_comb_feedback_loops(text)
    text = replace_storage_bram_with_cosim_behavioral(
        text, p=p, depth_words=depth_words, addr_w=addr_w
    )
    out_synth_v.write_text(text, encoding="utf-8")
    mem_file = "bram_sim_words.hex"
    audit["cosim_synth_v"] = str(out_synth_v.resolve())
    audit["bram_sim_words_hex"] = str(sim_hex.resolve())
    audit["sim_words_source"] = sim_words_src
    audit["sim_storage"] = (
        f"matched_storage_bram_p paramod replaced with $readmemh({mem_file}); "
        "words from fabric-layout INIT decode; cells_sim RAMB36E1 is timing-only."
    )
    return audit