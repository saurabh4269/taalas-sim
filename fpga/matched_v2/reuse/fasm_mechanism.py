#!/usr/bin/env python3
"""Compare full-route FASM between two implementations (mechanism: seed-only vs content)."""

from __future__ import annotations

from pathlib import Path
from typing import Any

def strip_content_fasm_features(line: str) -> str:
    """Remove INIT/INITP prjxray feature assignments from a FASM line."""
    parts = line.strip().split()
    if not parts:
        return ""
    site = parts[0]
    kept: list[str] = []
    for tok in parts[1:]:
        t = tok.split("=")[0].upper()
        if t == "INIT" or t.startswith("INIT[") or t.startswith("INIT_") or t.startswith("INITP_"):
            continue
        kept.append(tok)
    return site + (" " + " ".join(kept) if kept else "")


def noninit_fasm_lines(fasm_path: Path) -> list[str]:
    lines: list[str] = []
    for raw in fasm_path.read_text(errors="replace").splitlines():
        s = raw.strip()
        if not s:
            continue
        phys = strip_content_fasm_features(s)
        if phys:
            lines.append(phys)
    return lines


def compare_full_route_fasm(
    *,
    image_a_run: Path,
    image_b_run: Path,
    label_a: str = "T16",
    label_b: str = "PR16",
) -> dict[str, Any]:
    """At the same seed, are non-INIT FASM features byte-identical across full routes?"""
    fa = image_a_run / "routed.fasm"
    fb = image_b_run / "routed.fasm"
    if not fa.is_file() or not fb.is_file():
        return {
            "ok": False,
            "label": "unverified",
            "error": "missing routed.fasm on one or both runs",
        }
    la = noninit_fasm_lines(fa)
    lb = noninit_fasm_lines(fb)
    multiset_a = sorted(la)
    multiset_b = sorted(lb)
    symdiff = sorted(set(multiset_a) ^ set(multiset_b))
    positional_match = la == lb
    return {
        "ok": positional_match,
        "label_a": label_a,
        "label_b": label_b,
        "noninit_line_count_a": len(la),
        "noninit_line_count_b": len(lb),
        "noninit_positional_byte_identical": positional_match,
        "noninit_multiset_symmetric_difference_count": len(symdiff),
        "noninit_multiset_symmetric_difference_sample": symdiff[:12],
        "method": "strip INIT/INITP prjxray tokens; compare placement+routing FASM lines",
        "label": "measured_eda",
    }