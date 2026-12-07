#!/usr/bin/env python3
"""Bit-blast Yosys JSON ports onto the first prjxray IO_ pins.

These pins let nextpnr pack. They are not a board build.
The package CSV must match the CHIPDB package (SBG484 vs FBG676):
an FBG676 CSV assigns balls such as A22/A17/U19 that do not exist on
xc7a200tsbg484.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path


def package_csv_for_chipdb(chipdb: str | Path, prjxray_db: str | Path) -> Path:
    """Return artix7/<package>-1/package_pins.csv matching a CHIPDB filename."""
    stem = Path(chipdb).name
    if stem.endswith(".bin"):
        stem = stem[:-4]
    db = Path(prjxray_db)
    family = db / "artix7"
    candidates = [
        family / stem / "package_pins.csv",
        family / f"{stem}-1" / "package_pins.csv",
    ]
    for cand in candidates:
        if cand.is_file():
            return cand
    raise SystemExit(f"no package_pins.csv for CHIPDB {chipdb} under {prjxray_db}")


def io_pins_from_csv(csv: Path) -> list[str]:
    pins: list[str] = []
    for line in Path(csv).read_text().splitlines():
        if line.startswith("pin,"):
            continue
        parts = line.split(",")
        if len(parts) >= 5 and parts[4].startswith("IO_"):
            pins.append(parts[0])
    return pins


def ports_from_json(chip: Path, top: str) -> list[str]:
    design = json.loads(Path(chip).read_text())
    mods = design.get("modules", {})
    if top not in mods:
        raise SystemExit(f"{top} not in {chip}")
    ports: list[str] = []
    for name, spec in mods[top].get("ports", {}).items():
        width = len(spec.get("bits", []))
        if width <= 1:
            ports.append(name)
        else:
            ports.extend(f"{name}[{i}]" for i in range(width))
    return ports


def write_xdc(ports: list[str], pins: list[str], dest: Path) -> None:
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


def main() -> None:
    if len(sys.argv) >= 2 and sys.argv[1] == "--package-csv":
        chipdb, prjxray_db = sys.argv[2], sys.argv[3]
        print(package_csv_for_chipdb(chipdb, prjxray_db))
        return
    chip, top, csv, dest = sys.argv[1:]
    ports = ports_from_json(Path(chip), top)
    pins = io_pins_from_csv(Path(csv))
    write_xdc(ports, pins, Path(dest))


if __name__ == "__main__":
    main()
