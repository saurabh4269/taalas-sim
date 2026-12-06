#!/usr/bin/env python3
"""Bit-blast Yosys JSON ports onto the first prjxray IO_ pins.

These pins let nextpnr pack. They are not a board build.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path


def main() -> None:
    chip, top, csv, dest = sys.argv[1:]
    design = json.loads(Path(chip).read_text())
    mods = design.get("modules", {})
    if top not in mods:
        raise SystemExit(f"{top} not in {chip}")
    ports = []
    for name, spec in mods[top].get("ports", {}).items():
        width = len(spec.get("bits", []))
        if width <= 1:
            ports.append(name)
        else:
            ports.extend(f"{name}[{i}]" for i in range(width))
    pins = []
    for line in Path(csv).read_text().splitlines():
        if line.startswith("pin,"):
            continue
        parts = line.split(",")
        if len(parts) >= 5 and parts[4].startswith("IO_"):
            pins.append(parts[0])
    if len(ports) > len(pins):
        raise SystemExit(f"{len(ports)} ports and only {len(pins)} IO pins")
    lines = [
        "# prjxray IO_ pins so nextpnr will pack. Not a board build.",
    ]
    for port, pin in zip(ports, pins):
        lines.append(f"set_property PACKAGE_PIN {pin} [get_ports {{{port}}}]")
        lines.append(f"set_property IOSTANDARD LVCMOS33 [get_ports {{{port}}}]")
    Path(dest).write_text("\n".join(lines) + "\n")
    print(f"xdc: {len(ports)} ports")


if __name__ == "__main__":
    main()
