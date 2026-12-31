#!/usr/bin/env python3
"""Emit Tcl variables from matched_v2 synthesis_manifest.json for Vivado batch."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
PRIMARY_PART = "xc7a200tsbg484-1"
XDC = ROOT / "fpga" / "constraints" / "p_storage_ooc.xdc"


def _q(s: str) -> str:
    return s.replace("\\", "\\\\").replace("{", "\\{").replace("}", "\\}")


def main() -> None:
    if len(sys.argv) != 3:
        raise SystemExit(f"usage: {sys.argv[0]} synthesis_manifest.json OUT.tclvars")
    manifest_path = Path(sys.argv[1]).resolve()
    out_path = Path(sys.argv[2])
    doc = json.loads(manifest_path.read_text())
    top = doc["ooc_top_module"]
    raw_sources = doc.get("generated", []) + doc.get("rtl", [])
    sources = [
        str(Path(p).resolve())
        for p in raw_sources
        if str(p).endswith(".sv") and Path(p).is_file()
    ]
    for p in sources:
        if not Path(p).is_file():
            raise SystemExit(f"missing source {p}")
    defines = []
    for d in doc.get("synthesis_defines") or []:
        defines.append(d[2:] if d.startswith("-D") else d)
    inc = [str(Path(p).resolve()) for p in doc.get("include_dirs", [])]

    lines = [
        "# Generated from matched_v2 synthesis_manifest.json",
        f'set M_PART "{_q(PRIMARY_PART)}"',
        f'set M_TOP "{_q(top)}"',
        "set M_BOARD_PART {}",
        'set M_STRATEGY_ID "vivado_default"',
        "set M_SOURCES {",
    ]
    lines.extend(f'  "{_q(s)}"' for s in sources)
    lines.append("}")
    lines.append("set M_CONSTRAINTS {")
    lines.append(f'  "{_q(str(XDC.resolve()))}"')
    lines.append("}")
    if defines:
        lines.append("set M_DEFINES {" + " ".join(defines) + "}")
    else:
        lines.append("set M_DEFINES {}")
    lines.append("set M_INCLUDE_DIRS {")
    lines.extend(f'  "{_q(d)}"' for d in inc)
    lines.append("}")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text("\n".join(lines) + "\n")


if __name__ == "__main__":
    main()