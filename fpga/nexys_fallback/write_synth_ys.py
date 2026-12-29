#!/usr/bin/env python3
"""Yosys script for Nexys fallback board (one projection + golden checker)."""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.p_storage.emit import (  # noqa: E402
    STYLE_BRAM,
    STYLE_INIT_S,
    ooc_verilator_defines,
    ooc_verilator_sources,
)
from fpga.p_storage.write_synth_ys import (  # noqa: E402
    _abc_lut6_body,
    _abc_lut6_body_memory,
    _xilinx_lib_read_verilog,
)

RTL = ROOT / "fpga" / "rtl"
FB_GEN = ROOT / "fpga" / "gen" / "nexys_fallback"
STYLE_MAP = {"bram": STYLE_BRAM, "init_s": STYLE_INIT_S}
TOP = "nexys_fallback_core"


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--storage", choices=tuple(STYLE_MAP), required=True)
    ap.add_argument("--p", type=int, default=16)
    ap.add_argument("--out", type=Path, required=True)
    args = ap.parse_args()
    style = STYLE_MAP[args.storage]
    defs = list(ooc_verilator_defines(style))
    if "-DWEIGHT_STORAGE_YOSYS_OOC" not in defs:
        defs.append("-DWEIGHT_STORAGE_YOSYS_OOC")
    defs.append("-DNEXYS_FALLBACK_FLAT")
    sources = [
        p
        for p in ooc_verilator_sources(style, args.p)
        if not p.name.startswith("top_")
    ]
    sources.extend(
        [
            RTL / "nexys_fallback_uart_tx.sv",
            RTL / "nexys_fallback_core.sv",
        ]
    )
    missing = [p for p in sources if not p.is_file()]
    if missing:
        raise SystemExit(f"missing source {missing[0]}")

    define_s = " ".join(defs)
    p_gen = ROOT / "fpga" / "gen" / "p_storage"
    inc = f"-I {FB_GEN} -I {p_gen}"
    read_files = " \\\n  ".join(
        str(p.relative_to(ROOT)) if p.is_relative_to(ROOT) else str(p) for p in sources
    )
    if style == STYLE_BRAM:
        abc = _abc_lut6_body_memory()
    else:
        abc = _abc_lut6_body()
    synth_body = f"""synth_xilinx -top {TOP} -family xc7 -flatten -run begin:map_luts
{abc}
synth_xilinx -top {TOP} -family xc7 -flatten -run finalize:"""

    text = f"""{_xilinx_lib_read_verilog()}read_verilog -sv {inc} {define_s} \\
  {read_files}
hierarchy -check -top {TOP}
{synth_body}
"""
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(text)
    print(args.out)


if __name__ == "__main__":
    main()