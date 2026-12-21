#!/usr/bin/env python3
"""Write one out-of-context Yosys script for a P-storage family (matched closure)."""

from __future__ import annotations

import argparse
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.p_storage.emit import (  # noqa: E402
    OOC_STORAGE_FAMILIES,
    STYLE_BRAM,
    STYLE_DIST,
    STYLE_INIT_P,
    STYLE_INIT_S,
    STYLE_LUT,
    ooc_verilator_defines,
    ooc_verilator_sources,
)

# -flatten + abc9 constant-folds the OOC probe (L-70); matched six-family uses map_luts + abc -lut 6.
_LUT_LEAF_STYLES = {STYLE_LUT, STYLE_INIT_P, STYLE_INIT_S}
_MAP_LUTS_STYLES = frozenset(OOC_STORAGE_FAMILIES) | {STYLE_LUT}
_XILINX_MAPPED_PRIMS = (
    "t:LUT6_2 t:LUT6 t:LUT5 t:LUT4 t:LUT3 t:LUT2 t:LUT1 t:VCC t:GND t:INV "
    "t:IBUF t:IBUFG t:OBUF t:OBUFT t:BUFG t:FDRE t:FDSE t:FDCE t:FDPE "
    "t:CARRY4 t:DSP48E1 t:MUXF7 t:MUXF8 t:XORCY t:MUXCY"
)
_RAM_MAPPED_PRIMS = (
    "t:RAMB18E1 t:RAMB36E1 t:RAM32M t:RAM64M t:RAM32X1D t:RAM64X1D "
    "t:RAM128X1D t:RAM256X1S t:RAMD64E t:RAMD64E1 t:RAMS32 t:RAMS64 "
    "t:RAMS128 t:RAMS256"
)
_PRIM_SELECT = f"{_XILINX_MAPPED_PRIMS} %n"
_MEMORY_ABC_SELECT = f"{_XILINX_MAPPED_PRIMS} {_RAM_MAPPED_PRIMS} %n"
_MEMORY_STYLES = frozenset({STYLE_BRAM, STYLE_DIST})


def _abc_lut6_body() -> str:
    return f"""select {_PRIM_SELECT}
abc -lut 6
select -clear
clean
techmap -map +/xilinx/lut_map.v -map +/xilinx/cells_map.v -D LUT_WIDTH=6
xilinx_dffopt
opt_lut_ins -tech xilinx"""


def _abc_lut6_body_memory() -> str:
    return f"""select {_MEMORY_ABC_SELECT}
abc -lut 6
select -clear
clean
techmap -map +/xilinx/lut_map.v -map +/xilinx/cells_map.v -D LUT_WIDTH=6
xilinx_dffopt
opt_lut_ins -tech xilinx"""


def _xilinx_lib_read_verilog() -> str:
    """Match fpga/box_queue/run_nexys_video.sh: cells_sim + cells_xtra (LUT6_2, VCC, …)."""
    script = ROOT / "fpga" / "yosys" / "xilinx_libs.sh"
    proc = subprocess.run(
        [
            "bash",
            "-lc",
            f"set -eu; . {script}; printf '%s\\n' \"$CELLS_SIM\"; printf '%s\\n' \"${{CELLS_XTRA:-}}\"",
        ],
        cwd=ROOT,
        capture_output=True,
        text=True,
        check=False,
    )
    lines = [ln for ln in proc.stdout.splitlines() if ln.strip()] if proc.returncode == 0 else []
    if not lines:
        return "read_verilog -lib +/xilinx/cells_sim.v\nread_verilog -lib +/xilinx/cells_xtra.v\n"
    out = [f"read_verilog -lib {lines[0]}"]
    if len(lines) > 1 and lines[1]:
        out.append(f"read_verilog -lib {lines[1]}")
    return "\n".join(out) + "\n"


def _synth_defines(style: str) -> list[str]:
    defs = list(ooc_verilator_defines(style))
    if "-DWEIGHT_STORAGE_YOSYS_OOC" not in defs:
        defs.append("-DWEIGHT_STORAGE_YOSYS_OOC")
    if style in _LUT_LEAF_STYLES:
        if "-DWEIGHT_STORAGE_YOSYS_PRIM" not in defs:
            defs.append("-DWEIGHT_STORAGE_YOSYS_PRIM")
        return defs
    return [d for d in defs if d != "-DWEIGHT_STORAGE_YOSYS_PRIM"]


def _read_frontend(style: str, read_cmd: str) -> str:
    if style in _MAP_LUTS_STYLES:
        return "read_verilog -sv"
    return read_cmd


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

    defs = _synth_defines(args.style)
    wanted = ooc_verilator_sources(args.style, args.p)
    missing = [p for p in wanted if not p.is_file()]
    sources = [p for p in wanted if p.is_file()]
    if missing:
        raise SystemExit(f"missing RTL for {args.style} P{args.p}: {missing[0]}")

    inc = f"-I {args.word_hex_inc}" if args.word_hex_inc else ""
    define_s = " ".join(defs)
    frontend = _read_frontend(args.style, args.read_cmd)
    slang_top = args.slang_top if frontend == "read_slang" else ""
    read_files = " \\\n  ".join(
        str(p.relative_to(ROOT)) if p.is_relative_to(ROOT) else str(p) for p in sources
    )
    read_line = f"{frontend} {slang_top} {inc} {define_s} \\\n  {read_files}"

    if args.style in _MAP_LUTS_STYLES and args.style in _LUT_LEAF_STYLES:
        abc_body = _abc_lut6_body()
        synth_body = f"""synth_xilinx -top {args.top} -family xc7 -run begin:map_luts
{abc_body}
synth_xilinx -top {args.top} -family xc7 -run finalize:"""
    elif args.style in _MAP_LUTS_STYLES:
        if args.style in _MEMORY_STYLES:
            abc_body = _abc_lut6_body_memory()
        else:
            abc_body = """abc -lut 6
techmap -map +/xilinx/lut_map.v -map +/xilinx/cells_map.v -D LUT_WIDTH=6
xilinx_dffopt
opt_lut_ins -tech xilinx"""
        dist_nosrl = "-nosrl -widemux 0 " if args.style == STYLE_DIST else ""
        synth_body = f"""synth_xilinx {dist_nosrl}-top {args.top} -family xc7 -run begin:map_luts
{abc_body}
synth_xilinx -top {args.top} -family xc7 -run finalize:"""
    else:
        synth_body = f"synth_xilinx -flatten -abc9 -family xc7 -top {args.top}"
    lib_lines = _xilinx_lib_read_verilog()
    text = f"""{lib_lines}{read_line}
hierarchy -check -top {args.top}
{synth_body}
write_json -noscopeinfo {args.out.parent}/netlist.json
stat -json
"""
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(text)
    from fpga.p_storage.synthesis_manifest import build_manifest, write_manifest  # noqa: WPS433

    manifest = build_manifest(
        style=args.style,
        p=args.p,
        top=args.top,
        read_cmd=frontend,
        verilog_defines=defs,
        synth_ys=args.out,
        word_hex_inc=args.word_hex_inc,
    )
    write_manifest(args.out.parent / "synthesis_manifest.json", manifest)
    print(args.out)


if __name__ == "__main__":
    main()