#!/usr/bin/env python3
"""SHA256 over synthesized ROM / readmemh inputs actually loaded into the netlist."""

from __future__ import annotations

import hashlib
from pathlib import Path


def loaded_memory_paths(*, family: str, gen_dir: Path, p: int) -> list[Path]:
    gen_dir = gen_dir.resolve()
    paths: list[Path] = []
    if family == "init_s":
        paths.append(gen_dir / f"weight_init_s_P{p}.sv")
    elif family == "init_p":
        paths.append(gen_dir / f"weight_init_p_P{p}.sv")
    elif family == "logic":
        paths.append(gen_dir / f"weight_logic_inferred_P{p}.sv")
        paths.append(gen_dir / f"weight_words_P{p}.hex")
        for bi in range(8):
            hp = gen_dir / f"weight_words_P{p}_logic_bank{bi}.hex"
            if hp.is_file():
                paths.append(hp)
    elif family in ("bram", "lutram"):
        paths.append(gen_dir / f"weight_words_P{p}.hex")
        wh = gen_dir / "weight_words.hex"
        if wh.is_file():
            paths.append(wh)
    else:
        raise SystemExit(f"unknown family for loaded memory digest: {family!r}")
    return [p for p in paths if p.is_file()]


def loaded_memory_sha256(*, family: str, gen_dir: Path, p: int) -> str | None:
    paths = loaded_memory_paths(family=family, gen_dir=gen_dir, p=p)
    if not paths:
        return None
    h = hashlib.sha256()
    for pth in sorted(paths, key=lambda x: x.name):
        h.update(pth.name.encode("utf-8"))
        h.update(b"\0")
        h.update(pth.read_bytes())
        h.update(b"\0")
    return h.hexdigest()