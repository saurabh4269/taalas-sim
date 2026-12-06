#!/usr/bin/env python3
"""Write JSON receipts for artifact provenance (inputs, tools, command, wall time)."""

from __future__ import annotations

import hashlib
import json
import os
import platform
import socket
import subprocess
import time
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
RECEIPTS = ROOT / "receipts"
PINS = ROOT / "toolchain" / "pins.json"


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for block in iter(lambda: handle.read(1 << 20), b""):
            digest.update(block)
    return digest.hexdigest()


def file_digest(path: Path) -> dict[str, Any]:
    if not path.is_file():
        return {"path": str(path.relative_to(ROOT)), "present": False, "sha256": None}
    return {
        "path": str(path.relative_to(ROOT)),
        "present": True,
        "sha256": sha256_file(path),
        "bytes": path.stat().st_size,
    }


def _tool_line(args: list[str]) -> str:
    try:
        out = subprocess.run(args, check=False, capture_output=True, text=True, timeout=20)
    except (OSError, subprocess.TimeoutExpired) as exc:
        return f"unavailable: {exc}"
    text = (out.stdout or out.stderr or "").strip()
    return text.splitlines()[0] if text else f"exit {out.returncode}"


def tool_versions() -> dict[str, str]:
    return {
        "python": platform.python_version(),
        "verilator": _tool_line(["verilator", "--version"]),
        "yosys": _tool_line(["yosys", "-V"]),
        "nextpnr_xilinx": _tool_line(["nextpnr-xilinx", "--version"]),
        "nextpnr_ecp5": _tool_line(["nextpnr-ecp5", "--version"]),
    }


def git_head(root: Path = ROOT) -> str | None:
    out = subprocess.run(
        ["git", "-C", str(root), "rev-parse", "HEAD"],
        check=False,
        capture_output=True,
        text=True,
    )
    return out.stdout.strip() if out.returncode == 0 else None


def load_pins() -> dict[str, Any]:
    if PINS.is_file():
        return json.loads(PINS.read_text())
    return {}


class ReceiptWriter:
    def __init__(self, stage: str, *, parent: Path | None = None) -> None:
        self.stage = stage
        self.parent = parent
        self.started = time.time()
        self.started_iso = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(self.started))
        self.command: list[str] | None = None
        self.inputs: list[dict[str, Any]] = []
        self.outputs: list[dict[str, Any]] = []
        self.extra: dict[str, Any] = {}

    def set_command(self, argv: list[str] | str) -> None:
        if isinstance(argv, str):
            self.command = argv.split()
        else:
            self.command = list(argv)

    def add_input(self, rel: str | Path) -> None:
        self.inputs.append(file_digest(ROOT / rel))

    def add_output(self, rel: str | Path, *, role: str | None = None) -> None:
        row = file_digest(ROOT / rel)
        if role:
            row["role"] = role
        self.outputs.append(row)

    def finish(self, *, exit_code: int = 0) -> Path:
        finished = time.time()
        RECEIPTS.mkdir(parents=True, exist_ok=True)
        doc: dict[str, Any] = {
            "receipt_version": 1,
            "stage": self.stage,
            "started_at": self.started_iso,
            "finished_at": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(finished)),
            "wall_seconds": round(finished - self.started, 3),
            "exit_code": exit_code,
            "host": socket.gethostname(),
            "uname": platform.platform(),
            "git_head": git_head(),
            "command": self.command,
            "toolchain_pins": load_pins(),
            "tools": tool_versions(),
            "inputs": self.inputs,
            "outputs": self.outputs,
        }
        if self.parent:
            doc["parent_receipt"] = str(self.parent.relative_to(ROOT))
        doc.update(self.extra)
        dest = RECEIPTS / f"{self.stage}_{int(finished)}.json"
        dest.write_text(json.dumps(doc, indent=2) + "\n")
        latest = RECEIPTS / f"{self.stage}.latest.json"
        latest.write_text(dest.read_text())
        return dest


def run_stage(
    stage: str,
    argv: list[str],
    *,
    inputs: list[str],
    outputs: list[tuple[str, str | None]],
    parent: Path | None = None,
    cwd: Path | None = None,
) -> int:
    """Run a subprocess, record a receipt, return exit code (does not raise on failure)."""
    w = ReceiptWriter(stage, parent=parent)
    w.set_command(argv)
    for item in inputs:
        w.add_input(item)
    rc = subprocess.run(argv, cwd=cwd or ROOT, check=False).returncode
    for rel, role in outputs:
        w.add_output(rel, role=role)
    w.finish(exit_code=rc)
    return rc