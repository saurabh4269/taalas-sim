#!/usr/bin/env python3
"""Stage receipt: hashes, tool revisions, wall time, optional board capture id."""

from __future__ import annotations

import json
import os
import socket
import subprocess
import sys
import time
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]

if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.box_queue.manifest import build as input_manifest
from model.checkpoint_hash import checkpoint_manifest


def _tool_line(cmd: list[str]) -> str:
    try:
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=20, check=False)
        text = (out.stdout or out.stderr or "").strip()
        return text.splitlines()[0] if text else f"exit {out.returncode}"
    except OSError as exc:
        return f"unavailable: {exc}"


def tool_revisions() -> dict[str, str]:
    return {
        "git_head": _tool_line(["git", "-C", str(ROOT), "rev-parse", "HEAD"]),
        "python": sys.version.split()[0],
        "verilator": _tool_line(["verilator", "--version"]),
        "yosys": _tool_line(["yosys", "-V"]),
        "nextpnr_xilinx": _tool_line(["nextpnr-xilinx", "--version"]),
    }


def receipts_dir() -> Path:
    d = ROOT / "results" / "stage_receipts"
    d.mkdir(parents=True, exist_ok=True)
    return d


def new_receipt(stage: str, *, experiment: str | None = None) -> dict[str, Any]:
    return {
        "stage": stage,
        "experiment": experiment or stage,
        "host": socket.gethostname(),
        "started_at": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        "board_capture_id": os.environ.get("BOARD_CAPTURE_ID"),
        "tools": tool_revisions(),
        "inputs": input_manifest(ROOT),
        "checkpoint": checkpoint_manifest(ROOT / "model" / "checkpoint"),
        "timing": {},
        "artifacts": [],
    }


class StageTimer:
    def __init__(self, receipt: dict[str, Any]) -> None:
        self.receipt = receipt
        self._t0 = time.perf_counter()

    def mark(self, name: str) -> None:
        self.receipt.setdefault("timing", {})[name] = round(time.perf_counter() - self._t0, 6)

    def finish(self, path: Path | None = None, **extra: Any) -> Path:
        self.mark("wall_s")
        self.receipt["finished_at"] = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())
        self.receipt.update(extra)
        out = path or receipts_dir() / f"{self.receipt['stage']}.json"
        out.parent.mkdir(parents=True, exist_ok=True)
        out.write_text(json.dumps(self.receipt, indent=2) + "\n")
        return out


def attach_artifact(receipt: dict[str, Any], rel_path: str) -> None:
    p = ROOT / rel_path
    entry = {"path": rel_path, "present": p.is_file()}
    if p.is_file():
        import hashlib

        entry["sha256"] = hashlib.sha256(p.read_bytes()).hexdigest()
        entry["bytes"] = p.stat().st_size
    receipt.setdefault("artifacts", []).append(entry)