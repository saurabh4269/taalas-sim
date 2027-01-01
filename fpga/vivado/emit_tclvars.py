#!/usr/bin/env python3
"""Write Tcl variable assignments from a validated Vivado manifest."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.vivado.s0_manifest import load_manifest  # noqa: E402


def _tcl_quote(s: str) -> str:
    return s.replace("\\", "\\\\").replace("{", "\\{").replace("}", "\\}")


def emit(manifest_path: Path, out_path: Path) -> None:
    doc = load_manifest(manifest_path)
    lines = [
        "# Generated from manifest; do not edit.",
        f'set M_REPO "{_tcl_quote(str(ROOT))}"',
        f'set M_PART "{_tcl_quote(doc["part"])}"',
        f'set M_TOP "{_tcl_quote(doc["top"])}"',
        f'set M_BITSTREAM_ALLOWED {1 if doc.get("bitstream_allowed") else 0}',
    ]
    if doc.get("board_part"):
        lines.append(f'set M_BOARD_PART "{_tcl_quote(doc["board_part"])}"')
    else:
        lines.append("set M_BOARD_PART {}")
    strat = doc.get("strategy_id", "vivado_default")
    lines.append(f'set M_STRATEGY_ID "{_tcl_quote(strat)}"')
    sources = doc.get("sources_verilog") or doc.get("sources") or []
    lines.append("set M_SOURCES {")
    for src in sources:
        lines.append(f'  "{_tcl_quote(src)}"')
    lines.append("}")
    lines.append("set M_CONSTRAINTS {")
    for xdc in doc.get("constraints") or []:
        lines.append(f'  "{_tcl_quote(xdc)}"')
    lines.append("}")
    defines = doc.get("verilog_defines") or []
    if defines:
        lines.append("set M_DEFINES {" + " ".join(defines) + "}")
    else:
        lines.append("set M_DEFINES {}")
    mem = doc.get("memory_files") or []
    lines.append("set M_MEMORY_FILES {")
    for mf in mem:
        lines.append(f'  "{_tcl_quote(str(mf))}"')
    lines.append("}")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text("\n".join(lines) + "\n")


def main() -> None:
    if len(sys.argv) != 3:
        raise SystemExit(f"usage: {sys.argv[0]} MANIFEST.json OUT.tclvars")
    emit(Path(sys.argv[1]), Path(sys.argv[2]))


if __name__ == "__main__":
    main()