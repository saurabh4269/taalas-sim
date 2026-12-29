#!/usr/bin/env python3
"""Gate nexys_fallback checker JSON before nextpnr (L-121)."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--json", type=Path, required=True)
    ap.add_argument("--top", default="nexys_fallback_core")
    args = ap.parse_args()
    if not args.json.is_file():
        print(f"missing {args.json}", file=sys.stderr)
        return 1
    doc = json.loads(args.json.read_text())
    modules = doc.get("modules") or {}
    if args.top not in modules:
        print(f"top {args.top!r} not in JSON modules", file=sys.stderr)
        return 1
    bad_attrs = []
    missing_mod = []
    for mod_name, mod in modules.items():
        attrs = mod.get("attributes") or {}
        if attrs.get("module_not_derived"):
            bad_attrs.append(mod_name)
        for cell in (mod.get("cells") or {}).values():
            ctype = cell.get("type", "")
            if ctype.startswith("$") or ctype in ("IBUF", "OBUF", "BUFG", "MMCME2_BASE"):
                continue
            if ctype not in modules and not ctype.startswith("$"):
                missing_mod.append(f"{mod_name}/{cell.get('hide_name', ctype)}->{ctype}")
    if bad_attrs:
        print("module_not_derived on:", ", ".join(sorted(bad_attrs)), file=sys.stderr)
        return 1
    if missing_mod:
        print("hierarchical cells without module bodies:", file=sys.stderr)
        for line in missing_mod[:20]:
            print(f"  {line}", file=sys.stderr)
        if len(missing_mod) > 20:
            print(f"  ... and {len(missing_mod) - 20} more", file=sys.stderr)
        return 1
    print(f"checker netlist ok: top={args.top}, modules={len(modules)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())