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
    return root / "results" / f"p_storage_P{p}_{style.lower()}_s{int(seed)}_{att}.json"