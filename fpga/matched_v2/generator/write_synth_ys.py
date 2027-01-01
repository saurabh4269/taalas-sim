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

from fpga.matched_v2.generator.emit_ooc import synth_defines as matched_synth_defines
from fpga.p_storage.write_synth_ys import (  # noqa: E402
    STYLE_DIST,
    _LUT_LEAF_STYLES,
    _MAP_LUTS_STYLES,
    _MEMORY_STYLES,
    _abc_lut6_body,
    _abc_lut6_body_memory,
    _read_frontend,
    _xilinx_lib_read_verilog,
)


def _resolve_source(path: str, repo_root: Path) -> str:
    p = Path(path)
    if p.is_absolute():
        return str(p.resolve())
    return str((repo_root / p).resolve())


def write_synth_script(
    *,
    man: dict,
    out_ys: Path,
    repo_root: Path | None = None,
    top_module: str | None = None,
) -> Path:
    repo_root = (repo_root or ROOT).resolve()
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
    inc = [f"-I{_resolve_source(p, repo_root)}" for p in man.get("include_dirs", [])]
    define_flags = " ".join(defs)
    inc_flags = " ".join(inc)
    gen = [p for p in man["generated"] if Path(p).suffix.lower() in {".sv", ".svh", ".v"}]
    files = man["rtl"] + gen
    read_files = "\n".join(
        f"{read_cmd} {define_flags} {inc_flags} {_resolve_source(p, repo_root)}" for p in files
    )
    top = top_module or man["ooc_top_module"]
    out_dir = out_ys.parent
    netlist_json = out_dir / "netlist.json"

    if legacy_style in _MAP_LUTS_STYLES and legacy_style in _LUT_LEAF_STYLES:
        abc_body = _abc_lut6_body()
        synth_body = f"""synth_xilinx -top {top} -family xc7 -run begin:map_luts
{abc_body}
synth_xilinx -top {top} -family xc7 -run finalize:"""
    elif legacy_style in _MAP_LUTS_STYLES:
        if legacy_style in _MEMORY_STYLES:
            abc_body = _abc_lut6_body_memory()
        else:
            abc_body = """abc -lut 6
techmap -map +/xilinx/lut_map.v -map +/xilinx/cells_map.v -D LUT_WIDTH=6
xilinx_dffopt
opt_lut_ins -tech xilinx"""
        dist_nosrl = "-nosrl -widemux 0 " if legacy_style == STYLE_DIST else ""
        synth_body = f"""synth_xilinx {dist_nosrl}-top {top} -family xc7 -run begin:map_luts
{abc_body}
synth_xilinx -top {top} -family xc7 -run finalize:"""
    else:
        synth_body = f"synth_xilinx -flatten -abc9 -family xc7 -top {top}"

    script = f"""# matched_v2 OOC synthesis — generated from synthesis_manifest.json
{lib}
{read_files}
hierarchy -check -top {top}
{synth_body}
write_json -noscopeinfo {netlist_json}
stat -json
"""
    out_ys.parent.mkdir(parents=True, exist_ok=True)
    out_ys.write_text(script)
    return out_ys


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--manifest", type=Path, required=True)
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--repo-root", type=Path, default=None)
    ap.add_argument(
        "--top-module",
        default=None,
        help="Override manifest ooc_top_module (e.g. matched_v2_*_dynready)",
    )
    args = ap.parse_args()
    man = json.loads(args.manifest.read_text())
    root = args.repo_root
    if root is None:
        proc = __import__("subprocess").run(
            ["git", "-C", str(args.manifest.parent), "rev-parse", "--show-toplevel"],
            capture_output=True,
            text=True,
            check=False,
        )
        root = Path(proc.stdout.strip()) if proc.returncode == 0 else ROOT
    write_synth_script(
        man=man,
        out_ys=args.out,
        repo_root=root,
        top_module=args.top_module,
    )
    print(f"wrote {args.out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())