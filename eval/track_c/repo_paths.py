#!/usr/bin/env python3
"""Normalize artifact paths for generated Track C JSON/Markdown (no absolute VM prefixes)."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def as_repo_relative(path: str | Path) -> str:
    p = Path(path)
    try:
        return str(p.resolve().relative_to(ROOT.resolve())).replace("\\", "/")
    except ValueError:
        s = str(p).replace("\\", "/")
        marker = "/taalas-sim/"
        if marker in s:
            return s.split(marker, 1)[-1]
        if s.startswith("/agent/repos/"):
            parts = s.split("/")
            if len(parts) >= 3:
                return "/".join(parts[3:])
        return s.lstrip("/")


def strip_abs_paths_in_obj(obj: object) -> object:
    if isinstance(obj, dict):
        return {k: strip_abs_paths_in_obj(v) for k, v in obj.items()}
    if isinstance(obj, list):
        return [strip_abs_paths_in_obj(v) for v in obj]
    if isinstance(obj, str) and (obj.startswith(str(ROOT)) or "/agent/repos/" in obj):
        return as_repo_relative(obj)
    return obj


def write_generated_json(
    path: Path,
    doc: object,
    *,
    strip_paths: bool = True,
    indent: int = 2,
) -> None:
    """Write Track C generated JSON; strip VM absolute prefixes from string fields."""
    if strip_paths:
        doc = strip_abs_paths_in_obj(doc)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(doc, indent=indent) + "\n")