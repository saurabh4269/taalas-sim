#!/usr/bin/env python3
"""Write Yosys OOC script for one matched_v2 cell (openXC7 revision 68a64b2 target)."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.p_storage.write_synth_ys import (  # noqa: E402
    _abc_lut6_body,
    _abc_lut6_body_memory,
    _read_frontend,
    _xilinx_lib_read_verilog,
)
from fpga.matched_v2.generator.emit_ooc import synth_defines as matched_synth_defines


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--manifest", type=Path, required=True)
    ap.add_argument("--out", type=Path, required=True)
    args = ap.parse_args()
    man = json.loads(args.manifest.read_text())
    family = man["family"]
    style_map = {
        "lutram": "dist",
        "bram": "bram",
        "init_p": "init_p",
        "init_s": "init_s",
        "logic": "logic_inferred",
    }
    legacy_style = style_map[family]
    defs = matched_synth_defines(family)
    read_cmd = _read_frontend(legacy_style, "read_verilog -sv")
    lib = _xilinx_lib_read_verilog()
    inc = [f"-I{p}" for p in man.get("include_dirs", [])]
    define_flags = " ".join(defs)
    inc_flags = " ".join(inc)
    files = man["rtl"] + man["generated"]
    read_files = "\n".join(f"{read_cmd} {define_flags} {inc_flags} {p}" for p in files)
    top = man["ooc_top_module"]
    abc = _abc_lut6_body_memory() if family in ("bram", "lutram") else _abc_lut6_body()
    script = f"""# matched_v2 OOC synthesis — generated from synthesis_manifest.json
{lib}
{read_files}
hierarchy -check -top {top}
proc; opt; fsm; opt; memory; opt
memory_libmap -lib +/xilinx/cells_map.v -tech xilinx -rule +/xilinx/xc7k_xc7v_bram.txt
{abc}
write_verilog {args.out.with_suffix('.v')}
stat
"""
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(script)
    print(f"wrote {args.out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())