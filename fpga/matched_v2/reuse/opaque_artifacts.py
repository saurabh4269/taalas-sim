#!/usr/bin/env python3
"""Digest bundles and timing proof lines for opaque eval receipts."""

from __future__ import annotations

import hashlib
import json
import re
from pathlib import Path
from typing import Any

from fpga.box_queue.route_log import analyze_nextpnr_log
from fpga.matched_v2.runner.evidence import sha256_file

FMAX_LINE = re.compile(
    r"Max frequency for clock [^:]+:\s*([\d.]+)\s*MHz\s*\((PASS|FAIL)",
    re.I,
)


def sha256_path(path: Path) -> dict[str, Any]:
    if not path.is_file():
        return {"path": str(path), "present": False}
    return {
        "path": str(path),
        "present": True,
        "sha256": sha256_file(path),
        "bytes": path.stat().st_size,
    }


def timing_proof_from_run(run_dir: Path, *, target_mhz: float = 100.0) -> dict[str, Any]:
    log = run_dir / "nextpnr.log"
    out: dict[str, Any] = {
        "run_dir": str(run_dir),
        "label": "nextpnr_timed",
        "nextpnr_log": sha256_path(log),
    }
    if not log.is_file():
        out["label"] = "unverified"
        return out
    text = log.read_text(errors="replace")
    hits = list(FMAX_LINE.finditer(text))
    out["fmax_report_lines"] = [
        {"line_no": text[: m.start()].count("\n") + 1, "text": m.group(0)}
        for m in hits
    ]
    analyzed = analyze_nextpnr_log(
        text,
        target_mhz=target_mhz,
        routed_json_path=run_dir / "routed.json",
        exit_code=0,
    )
    out["routed_fmax_mhz"] = analyzed.get("routed_fmax_mhz")
    out["preroute_fmax_mhz"] = analyzed.get("preroute_fmax_mhz")
    out["route_completed"] = analyzed.get("route_completed")
    out["wire_overuse"] = analyzed.get("wire_overuse")
    return out


def artifact_bundle(run_dir: Path) -> dict[str, Any]:
    return {
        "attempt_dir": str(run_dir),
        "netlist.json": sha256_path(run_dir / "netlist.json"),
        "routed.json": sha256_path(run_dir / "routed.json"),
        "routed.fasm": sha256_path(run_dir / "routed.fasm"),
        "nextpnr.log": sha256_path(run_dir / "nextpnr.log"),
        "yosys.time": sha256_path(run_dir / "yosys.time"),
        "nextpnr.time": sha256_path(run_dir / "nextpnr.time"),
        "receipt_publish": sha256_path(
            next(
                (run_dir / "receipt_publish").glob("*.json"),
                Path(),
            )
        )
        if (run_dir / "receipt_publish").is_dir()
        else sha256_path(run_dir / "receipt_publish"),
    }


def _resource_from_receipt(run_dir: Path, key: str) -> int | None:
    pub = run_dir / "receipt_publish"
    if not pub.is_dir():
        return None
    for rp in pub.glob("*.json"):
        try:
            doc = json.loads(rp.read_text())
        except (OSError, json.JSONDecodeError):
            continue
        val = (doc.get("resources") or {}).get(key)
        if val is not None:
            return int(val)
    return None


def slice_lutx_from_receipt(run_dir: Path) -> int | None:
    return _resource_from_receipt(run_dir, "slice_lutx")


def slice_ffx_from_receipt(run_dir: Path) -> int | None:
    """Slice FFX from published receipt (`resources.ff` on matched_v2 receipts)."""
    return _resource_from_receipt(run_dir, "ff")