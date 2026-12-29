#!/usr/bin/env python3
"""Seed- and attempt-safe directories for P-storage experiment runs."""

from __future__ import annotations

from pathlib import Path


def sanitize_attempt(attempt: str | int) -> str:
    text = str(attempt).strip()
    if not text:
        raise ValueError("attempt must be non-empty")
    safe = "".join(c if c.isalnum() or c in "-_" else "_" for c in text)
    if not safe:
        raise ValueError(f"attempt {attempt!r} has no safe characters")
    return safe


def run_dir(
    root: Path,
    *,
    p: int,
    style: str,
    seed: int,
    attempt: str | int,
) -> Path:
    """Scratch directory for one implementation attempt (never reused across seeds)."""
    tag = f"P{p}_{style.lower()}"
    return root / "runs" / "fpga" / "p_storage" / tag / f"seed-{int(seed)}" / sanitize_attempt(attempt)


def receipt_dir(root: Path) -> Path:
    """Directory for published receipt JSON (default results/; sealed cohorts override via env)."""
    import os

    rel = os.environ.get("RECEIPT_DIR", "results").strip() or "results"
    path = Path(rel)
    if path.is_absolute():
        return path
    return root / path


def receipt_path(
    root: Path,
    *,
    p: int,
    style: str,
    seed: int,
    attempt: str | int,
) -> Path:
    """Published receipt JSON for one attempt."""
    att = sanitize_attempt(attempt)
    return receipt_dir(root) / f"p_storage_P{p}_{style.lower()}_s{int(seed)}_{att}.json"


_RUN_MARKERS = ("netlist.json", "yosys.log", "nextpnr.log", "routed.json", "memory_cap")


def run_dir_has_artifacts(path: Path) -> bool:
    return path.is_dir() and any((path / name).exists() for name in _RUN_MARKERS)


def assert_run_dir_unused(path: Path) -> None:
    """Refuse to silently reuse a scratch directory that already holds attempt outputs."""
    if run_dir_has_artifacts(path):
        raise FileExistsError(
            f"run directory {path} already contains attempt artifacts; "
            "bump IMPLEMENTATION_ATTEMPT or remove the directory explicitly"
        )


def assert_receipt_dest_unused(dest: Path) -> None:
    if dest.is_file():
        raise FileExistsError(
            f"receipt {dest} already exists; use a new attempt id (immutable attempts)"
        )