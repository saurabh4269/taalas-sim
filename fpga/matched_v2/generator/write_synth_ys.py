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
    ap.add_argument(
        "--top-module",
        default=None,
        help="Override manifest ooc_top_module (e.g. matched_v2_*_dynready)",
    )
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
    top = args.top_module or man["ooc_top_module"]
    if family in ("init_p", "init_s"):
        abc = _abc_lut6_body()
        synth_body = f"""synth_xilinx -top {top} -family xc7 -run begin:map_luts
{abc}
synth_xilinx -top {top} -family xc7 -run finalize:"""
    elif family in ("bram", "lutram"):
        abc = _abc_lut6_body_memory()
        dist_nosrl = "-nosrl -widemux 0 " if family == "lutram" else ""
        synth_body = f"""synth_xilinx {dist_nosrl}-top {top} -family xc7 -run begin:map_luts
{abc}
synth_xilinx -top {top} -family xc7 -run finalize:"""
    elif family == "logic":
        abc = _abc_lut6_body()
        synth_body = f"""synth_xilinx -top {top} -family xc7 -run begin:map_luts
{abc}
synth_xilinx -top {top} -family xc7 -run finalize:"""
    else:
        synth_body = f"synth_xilinx -flatten -abc9 -family xc7 -top {top}"
    out_ys = args.out.resolve()
    out_dir = out_ys.parent
    out_dir.mkdir(parents=True, exist_ok=True)
    netlist_json = out_dir / "netlist.json"
    script = f"""# matched_v2 OOC synthesis — generated from synthesis_manifest.json
{lib}
{read_files}
hierarchy -check -top {top}
{synth_body}
write_verilog {out_dir / "synth.v"}
write_json -noscopeinfo {netlist_json.as_posix()}
stat
"""
    out_ys.write_text(script)
    print(f"wrote {out_ys}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())