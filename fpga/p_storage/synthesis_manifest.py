#!/usr/bin/env python3
"""Record the exact RTL closure fed to Yosys for one OOC P-storage attempt."""

from __future__ import annotations

import hashlib
import json
import re
import subprocess
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[2]


def sha256_file(path: Path) -> str | None:
    if not path.is_file():
        return None
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for block in iter(lambda: handle.read(1 << 20), b""):
            digest.update(block)
    return digest.hexdigest()


def git_worktree_status(root: Path | None = None) -> dict[str, Any]:
    root = root or ROOT
    head_proc = subprocess.run(
        ["git", "-C", str(root), "rev-parse", "HEAD"],
        capture_output=True,
        text=True,
        check=False,
    )
    head = head_proc.stdout.strip() if head_proc.returncode == 0 else None
    dirty_proc = subprocess.run(
        ["git", "-C", str(root), "status", "--porcelain"],
        capture_output=True,
        text=True,
        check=False,
    )
    lines = [ln for ln in (dirty_proc.stdout or "").splitlines() if ln.strip()]
    return {
        "git_head": head,
        "git_dirty": bool(lines),
        "git_dirty_paths": [ln[3:].strip() for ln in lines] if lines else [],
    }


def _rel(path: Path, root: Path) -> str:
    path = path.resolve()
    return str(path.relative_to(root)) if path.is_relative_to(root) else str(path)


def file_record(path: Path, *, root: Path) -> dict[str, Any]:
    path = path.resolve()
    row: dict[str, Any] = {
        "path": _rel(path, root),
        "present": path.is_file(),
        "sha256": sha256_file(path) if path.is_file() else None,
    }
    if path.is_file():
        row["bytes"] = path.stat().st_size
    return row


def yosys_verilog_sources(
    style: str,
    p: int,
    *,
    root: Path | None = None,
    word_hex_inc: Path | None = None,
) -> list[dict[str, Any]]:
    """Same file list as fpga/p_storage/write_synth_ys.py / ooc_verilator_sources."""
    from fpga.p_storage.emit import ooc_verilator_sources  # noqa: WPS433

    root = root or ROOT
    out: list[dict[str, Any]] = []
    for raw in ooc_verilator_sources(style, p):
        out.append(file_record(raw, root=root))
    if word_hex_inc is not None:
        svh = Path(word_hex_inc) / "word_hex.svh"
        if svh.is_file():
            out.append(file_record(svh, root=root))
    return out


_READ_VERILOG_RE = re.compile(
    r"^\s*read_(?:verilog|slang)(?:\s+-sv)?.*?\\\s*$", re.MULTILINE
)
_VERILOG_PATH_RE = re.compile(r"^\s+(\S+\.sv)\s*\\?\s*$", re.MULTILINE)


def parse_verilog_paths_from_synth_ys(synth_ys: Path, *, root: Path | None = None) -> list[dict[str, Any]]:
    """Parse RTL paths from a generated synth.ys (ground truth for the attempt)."""
    root = root or ROOT
    text = synth_ys.read_text(encoding="utf-8")
    paths: list[str] = []
    in_read = False
    for line in text.splitlines():
        if re.match(r"^\s*read_(?:verilog|slang)", line):
            in_read = True
            tail = line.split("\\", 1)[0]
            for tok in tail.split():
                if tok.endswith(".sv") and "/" in tok:
                    paths.append(tok)
            continue
        if in_read:
            m = _VERILOG_PATH_RE.match(line)
            if m:
                paths.append(m.group(1))
            elif line.strip() and not line.strip().endswith("\\"):
                in_read = False
    if not paths:
        for m in re.finditer(r"(\S+\.sv)", text):
            rel = m.group(1)
            if rel.startswith("fpga/"):
                paths.append(rel)
    uniq: list[dict[str, Any]] = []
    seen: set[str] = set()
    for rel in paths:
        if rel in seen:
            continue
        seen.add(rel)
        uniq.append(file_record(root / rel, root=root))
    return uniq


def build_manifest(
    *,
    style: str,
    p: int,
    top: str,
    read_cmd: str,
    verilog_defines: list[str],
    synth_ys: Path,
    root: Path | None = None,
    word_hex_inc: Path | None = None,
) -> dict[str, Any]:
    root = root or ROOT
    sources = parse_verilog_paths_from_synth_ys(synth_ys, root=root)
    if not sources:
        sources = yosys_verilog_sources(style, p, root=root, word_hex_inc=word_hex_inc)
    git = git_worktree_status(root)
    return {
        "kind": "yosys_synthesis_manifest",
        "style": style,
        "read_parallelism_p": p,
        "top": top,
        "read_cmd": read_cmd,
        "verilog_defines": verilog_defines,
        "synth_script": _rel(synth_ys, root),
        "synth_script_sha256": sha256_file(synth_ys),
        "sources": sources,
        **git,
    }


def write_manifest(path: Path, manifest: dict[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")


def load_manifest(path: Path) -> dict[str, Any] | None:
    if not path.is_file():
        return None
    return json.loads(path.read_text(encoding="utf-8"))


def assert_sources_match_manifest(manifest: dict[str, Any], *, root: Path | None = None) -> None:
    root = root or ROOT
    for rec in manifest.get("sources") or []:
        rel = rec.get("path")
        if not rel:
            continue
        path = root / str(rel)
        if not path.is_file():
            raise ValueError(f"synthesis source missing on disk: {rel}")
        digest = sha256_file(path)
        recorded = rec.get("sha256")
        if recorded and digest != recorded:
            raise ValueError(f"sha256 mismatch for {rel}: manifest {recorded} vs disk {digest}")