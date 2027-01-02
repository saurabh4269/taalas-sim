#!/usr/bin/env python3
"""Patch INIT features in a nextpnr/prjxray FASM file (coefficient content only).

FASM lines name a tile/site and a set of ``.feature=value`` assignments. For
7-series LUTs, ``INIT[63:0]`` holds the coefficient payload. This module performs
string-level replacement keyed by hierarchical INIT maps produced elsewhere.

This is a feasibility helper; bit-exact FASM regeneration from patched JSON is
preferred when the toolchain exposes it.
"""

from __future__ import annotations

import re
from pathlib import Path
from typing import Iterable

# prjxray-style: SLICE_X12Y34.SLICEL.SLICE_LUTA_CELL ... INIT[63:0]=64'h...
INIT_FEATURE_RE = re.compile(
    r"(INIT\[(?:\d+:\d+|\d+)\])=((?:\d+'h)?[0-9a-fA-F]+|\d+)",
    re.IGNORECASE,
)
SITE_PREFIX_RE = re.compile(r"^(\S+)\s+")


def parse_init_features_line(line: str) -> tuple[str, dict[str, str]] | None:
    line = line.strip()
    if not line or line.startswith("#"):
        return None
    m = SITE_PREFIX_RE.match(line)
    if not m:
        return None
    site = m.group(1)
    features: dict[str, str] = {}
    for fm in INIT_FEATURE_RE.finditer(line):
        features[fm.group(1).upper()] = fm.group(2)
    if not features:
        return None
    return site, features


def patch_fasm_lines(
    lines: Iterable[str],
    site_init_map: dict[str, dict[str, str]],
) -> tuple[list[str], int]:
    out: list[str] = []
    patched = 0
    for raw in lines:
        line = raw.rstrip("\n")
        parsed = parse_init_features_line(line)
        if parsed is None:
            out.append(line)
            continue
        site, existing = parsed
        if site not in site_init_map:
            out.append(line)
            continue
        repl = site_init_map[site]
        new_line = line
        for feat, new_val in repl.items():
            pattern = re.compile(rf"({re.escape(feat)})=((?:\d+'h)?[0-9a-fA-F]+|\d+)", re.I)
            if pattern.search(new_line):
                new_line = pattern.sub(rf"\1={new_val}", new_line, count=1)
                patched += 1
            else:
                new_line = f"{new_line} {feat}={new_val}"
                patched += 1
        out.append(new_line)
    return out, patched


def patch_fasm_file(source: Path, dest: Path, site_init_map: dict[str, dict[str, str]]) -> dict[str, int]:
    lines = source.read_text(errors="replace").splitlines()
    new_lines, n = patch_fasm_lines(lines, site_init_map)
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_text("\n".join(new_lines) + ("\n" if new_lines else ""))
    return {"patched_init_features": n, "lines": len(new_lines)}