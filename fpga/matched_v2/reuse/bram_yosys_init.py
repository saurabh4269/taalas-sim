#!/usr/bin/env python3
"""Derive RAMB36 INIT/INITP parameters from packed words via Yosys (emit closure, not donor route)."""

from __future__ import annotations

import json
import os
import re
import subprocess
import tempfile
from pathlib import Path
from typing import Any

_INIT_PARAM_RE = re.compile(
    r"\.(INITP?_[0-9A-F]+)\s*\(\s*([0-9]+'[bh][0-9a-fA-F_x]+)\s*\)",
    re.IGNORECASE,
)

ROOT = Path(__file__).resolve().parents[3]


def _yosys_bin() -> str:
    cand = os.environ.get("YOSYS_NIX", "/home/ubuntu/taalas-ws/yosys-nix")
    exe = Path(cand) / "bin" / "yosys"
    try:
        if exe.is_file():
            return str(exe)
    except OSError:
        pass
    w = subprocess.run(["which", "yosys"], capture_output=True, text=True, check=False)
    if w.returncode == 0:
        return w.stdout.strip()
    raise FileNotFoundError("yosys not found (set YOSYS_NIX or install toolchain)")


def yosys_bram_init_params_from_words(
    words: list[int],
    *,
    p: int,
    work_dir: Path | None = None,
) -> dict[str, str]:
    """Return INIT_xx / INITP_xx Yosys bitstrings for one RAMB36 block (2048x(2P) typ.)."""
    wword = 2 * p
    mask = (1 << wword) - 1
    depth = len(words)
    store_w = wword if wword >= 9 else 9

    td_obj = tempfile.TemporaryDirectory(prefix="bram_yosys_")
    td = work_dir if work_dir is not None else Path(td_obj.name)
    if work_dir is None:
        td.mkdir(parents=True, exist_ok=True)
    hex_path = td / "words.hex"
    hex_path.write_text("\n".join(f"{int(w) & mask:0{max(1, (wword + 3) // 4)}x}" for w in words) + "\n")

    v_path = td / "rom.v"
    addr_w = max(1, (depth - 1).bit_length())
    v_path.write_text(
        f"""module rom #(
    parameter DEPTH = {depth},
    parameter STORE_W = {store_w},
    parameter ADDR_W = {addr_w}
) (
    input wire clk,
    input wire [ADDR_W-1:0] addr,
    output reg [STORE_W-1:0] dout
);
    (* ram_style = "block", rom_style = "block" *)
    reg [STORE_W-1:0] mem [0:DEPTH-1];
    initial $readmemh("{hex_path.as_posix()}", mem);
    always @(posedge clk) dout <= mem[addr];
endmodule
"""
    )

    script = td / "run.ys"
    if str(ROOT) not in __import__("sys").path:
        __import__("sys").path.insert(0, str(ROOT))
    from fpga.p_storage.write_synth_ys import _abc_lut6_body_memory, _xilinx_lib_read_verilog

    xlib = _xilinx_lib_read_verilog()
    abc = _abc_lut6_body_memory()
    script.write_text(
        f"""{xlib}
read_verilog {v_path.as_posix()}
hierarchy -top rom
synth_xilinx -top rom -family xc7 -run begin:map_luts
{abc}
synth_xilinx -top rom -family xc7 -run finalize:
write_verilog -noattr -nohex -defparam {(td / "mapped.v").as_posix()}
write_json {(td / "netlist.json").as_posix()}
"""
    )
    proc = subprocess.run(
        [_yosys_bin(), "-q", script.as_posix()],
        cwd=str(td),
        capture_output=True,
        text=True,
        check=False,
    )
    if proc.returncode != 0:
        raise RuntimeError(f"yosys bram init extract failed:\n{proc.stderr[-4000:]}")

    mapped_v = td / "mapped.v"
    params: dict[str, str] = {}
    if mapped_v.is_file():
        blob = mapped_v.read_text(errors="replace")
        for m in _INIT_PARAM_RE.finditer(blob):
            key = m.group(1).upper()
            literal = m.group(2)
            if "h" in literal.lower():
                width_s, _, hx = literal.partition("'h")
                width = int(width_s)
                bits = bin(int(hx.replace("_", ""), 16))[2:].zfill(width)
            else:
                width_s, _, bx = literal.partition("'b")
                width = int(width_s)
                bits = bx.replace("_", "").zfill(width)
            params[key] = bits
    if not params:
        doc = json.loads((td / "netlist.json").read_text())
        for mod in (doc.get("modules") or {}).values():
            if not isinstance(mod, dict):
                continue
            for cell in (mod.get("cells") or {}).values():
                if not isinstance(cell, dict):
                    continue
                ctype = str(cell.get("type", ""))
                if "RAMB36" not in ctype and "RAMB18" not in ctype:
                    continue
                for k, v in (cell.get("parameters") or {}).items():
                    ku = str(k).upper()
                    if ku.startswith("INIT"):
                        params[str(k)] = str(v)
    if not params:
        raise RuntimeError("yosys mapping missing RAMB INIT parameters")
    if work_dir is None:
        td_obj.cleanup()
    return params


def init_params_for_ramb_cells(
    words: list[int],
    *,
    p: int,
    n_cells: int,
) -> list[dict[str, str]]:
    """Split depth across sorted RAMB36 cells (same order as ram_post_route)."""
    if n_cells <= 1:
        return [yosys_bram_init_params_from_words(words, p=p)]
    per = len(words) // n_cells
    out: list[dict[str, str]] = []
    for i in range(n_cells):
        chunk = words[i * per : (i + 1) * per]
        out.append(yosys_bram_init_params_from_words(chunk, p=p))
    return out