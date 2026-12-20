#!/usr/bin/env python3
"""Write one out-of-context Yosys script for a P-storage family (matched closure)."""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.p_storage.emit import (  # noqa: E402
    STYLE_INIT_P,
    STYLE_INIT_S,
    STYLE_LOGIC,
    STYLE_LUT,
    ooc_verilator_defines,
    ooc_verilator_sources,
)

# -flatten + abc9 folds INIT leaves into glue (L-70). INIT-P/S/LUT use the Nexys-style map_luts split.
_NO_FLATTEN = {STYLE_LUT, STYLE_INIT_P, STYLE_INIT_S, STYLE_LOGIC}
_LUT_LEAF_STYLES = {STYLE_LUT, STYLE_INIT_P, STYLE_INIT_S}
_PRIM_SELECT = (
    "t:LUT6_2 t:LUT6 t:LUT5 t:LUT4 t:LUT3 t:LUT2 t:LUT1 t:VCC t:GND t:INV "
    "t:IBUF t:IBUFG t:OBUF t:OBUFT t:BUFG t:FDRE t:FDSE t:FDCE t:FDPE "
    "t:CARRY4 t:DSP48E1 t:MUXF7 t:MUXF8 t:XORCY t:MUXCY %n"
)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--style", required=True)
    ap.add_argument("--p", type=int, required=True)
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--read-cmd", required=True, help="read_verilog -sv or read_slang")
    ap.add_argument("--slang-top", default="", help="e.g. --top p_storage_bram_P8")
    ap.add_argument("--top", required=True)
    ap.add_argument("--word-hex-inc", type=Path, help="Include dir with word_hex.svh")
    args = ap.parse_args()

    defs = ooc_verilator_defines(args.style)
    wanted = ooc_verilator_sources(args.style, args.p)
    missing = [p for p in wanted if not p.is_file()]
    sources = [p for p in wanted if p.is_file()]
    if missing:
        raise SystemExit(f"missing RTL for {args.style} P{args.p}: {missing[0]}")

    inc = f"-I {args.word_hex_inc}" if args.word_hex_inc else ""
    define_s = " ".join(defs)
    gen_root = ROOT / "fpga" / "gen" / "p_storage"
    verilog_gen = [
        p
        for p in sources
        if p.parent.resolve() == gen_root.resolve()
        and p.name.startswith(("weight_init_", "weight_lut_", "weight_logic_"))
    ]
    slang_sources = [p for p in sources if p not in verilog_gen]
    read_verilog_lines = ""
    if verilog_gen and "-DWEIGHT_STORAGE_YOSYS_PRIM" in defs:
        vfiles = " \\\n  ".join(
            str(p.relative_to(ROOT)) if p.is_relative_to(ROOT) else str(p) for p in verilog_gen
        )
        read_verilog_lines = f"read_verilog -sv {define_s} \\\n  {vfiles}\n"
    read_slang_files = " \\\n  ".join(
        str(p.relative_to(ROOT)) if p.is_relative_to(ROOT) else str(p) for p in slang_sources
    )

    flat = "-flatten " if args.style not in _NO_FLATTEN else ""
    if args.style in _LUT_LEAF_STYLES:
        synth_body = f"""synth_xilinx -top {args.top} {flat}-family xc7 -run begin:map_luts
select {_PRIM_SELECT}
abc -lut 6
select -clear
clean
techmap -map +/xilinx/lut_map.v -map +/xilinx/cells_map.v -D LUT_WIDTH=6
xilinx_dffopt
opt_lut_ins -tech xilinx
synth_xilinx -top {args.top} -family xc7 -run finalize:"""
    else:
        synth_body = f"synth_xilinx {flat}-abc9 -family xc7 -top {args.top}"
    slang_line = f"{args.read_cmd} {args.slang_top} {inc} {define_s} \\\n  {read_slang_files}"
    if not slang_sources:
        slang_line = ""
    elif verilog_gen and "-DWEIGHT_STORAGE_YOSYS_PRIM" in defs:
        slang_define_s = " ".join(d for d in defs if d != "-DWEIGHT_STORAGE_YOSYS_PRIM")
        slang_line = f"{args.read_cmd} {args.slang_top} {inc} {slang_define_s} \\\n  {read_slang_files}"
    text = f"""read_verilog -lib +/xilinx/cells_sim.v
{read_verilog_lines}{slang_line}
hierarchy -check -top {args.top}
{synth_body}
write_json -noscopeinfo {args.out.parent}/netlist.json
stat -json
"""
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(text)
    print(args.out)


if __name__ == "__main__":
    main()