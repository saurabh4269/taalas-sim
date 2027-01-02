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


def _resolve_source(path: str, repo_root: Path) -> str:
    p = Path(path)
    if p.is_absolute():
        return str(p.resolve())
    return str((repo_root / p).resolve())


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--manifest", type=Path, required=True)
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--repo-root", type=Path, default=None)
    args = ap.parse_args()
    man = json.loads(args.manifest.read_text())
    repo_root = (args.repo_root or ROOT).resolve()
    family = man["family"]
    synth_profile = str(man.get("synthesis_profile") or "canonical")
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
    files = man["rtl"] + man["generated"]
    # Hex memory images are loaded via readmemh in generated SV, not Yosys frontends.
    yosys_files = [p for p in files if not str(p).lower().endswith(".hex")]
    read_files = "\n".join(
        f"{read_cmd} {define_flags} {inc_flags} {_resolve_source(p, repo_root)}" for p in yosys_files
    )
    top = man["ooc_top_module"]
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
    else:
        synth_body = f"synth_xilinx -flatten -abc9 -family xc7 -top {top}"
    storage_keep = ""
    if synth_profile == "opaque":
        storage_modules = {
            "init_p": ("weight_init_p_read_p", "matched_storage_init_p_p"),
            "init_s": ("weight_init_s_read_p", "matched_storage_init_s_p"),
            "lutram": ("matched_storage_lutram_p",),
            "bram": ("matched_storage_bram_p",),
        }.get(family, ())
        lines = []
        for mod in storage_modules:
            lines.append(f"setattr -mod -set keep_hierarchy 1 {mod}")
        storage_keep = "\n".join(lines) + "\n"

    out_ys = args.out.resolve()
    out_dir = out_ys.parent
    out_dir.mkdir(parents=True, exist_ok=True)
    synth_v = (out_dir / "synth.v").resolve().as_posix()
    netlist_json = (out_dir / "netlist.json").resolve().as_posix()
    script = f"""# matched_v2 OOC synthesis — generated from synthesis_manifest.json
{lib}
{read_files}
hierarchy -check -top {top}
{storage_keep}{synth_body}
write_verilog {synth_v}
write_json {netlist_json}
stat
"""
    out_ys.write_text(script)
    print(f"wrote {out_ys}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())