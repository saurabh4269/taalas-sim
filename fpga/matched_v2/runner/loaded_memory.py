#!/usr/bin/env python3
"""Runner shim: synthesis-loaded memory fingerprint lives in generator.loaded_memory."""

from __future__ import annotations

from pathlib import Path

from fpga.matched_v2.generator.loaded_memory import fingerprint_loaded_memory

__all__ = ["fingerprint_loaded_memory", "loaded_memory_sha256", "loaded_memory_paths"]


def loaded_memory_sha256(*, family: str, gen_dir: Path, p: int) -> str | None:
    fp = fingerprint_loaded_memory(gen_dir=gen_dir, family=family, p=p)
    parts = fp.get("loaded_memory_parts") or []
    if not parts:
        return None
    return str(fp["loaded_memory_sha256"])


def loaded_memory_paths(*, family: str, gen_dir: Path, p: int) -> list[Path]:
    """Best-effort paths for closure attachment (not used for digest)."""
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
    return [p for p in paths if p.is_file()]