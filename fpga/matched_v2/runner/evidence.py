#!/usr/bin/env python3
"""Additive matched_v2 evidence manifest (does not replace taalas-experiment-v2 receipts)."""

from __future__ import annotations

import hashlib
import json
import platform
import shutil
import subprocess
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

from fpga.matched_v2.runner.cell import CellSpec

SCHEMA = "matched-v2-evidence-v1"


def _utc_now() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def sha256_file(path: Path) -> str | None:
    if not path.is_file():
        return None
    h = hashlib.sha256()
    with path.open("rb") as fh:
        for block in iter(lambda: fh.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def git_head(root: Path) -> str | None:
    proc = subprocess.run(
        ["git", "-C", str(root), "rev-parse", "HEAD"],
        capture_output=True,
        text=True,
        check=False,
    )
    return proc.stdout.strip() if proc.returncode == 0 else None


def tool_versions() -> dict[str, Any]:
    out: dict[str, Any] = {"platform": platform.platform()}
    for binary, key in (
        ("yosys", "yosys"),
        ("nextpnr-xilinx", "nextpnr_xilinx"),
    ):
        if not shutil.which(binary):
            out[key] = None
            continue
        flag = "-V" if binary == "yosys" else "--version"
        proc = subprocess.run([binary, flag], capture_output=True, text=True, check=False)
        if proc.returncode == 0:
            out[key] = (proc.stdout or proc.stderr).strip().splitlines()[0]
        else:
            out[key] = None
    chipdb = __import__("os").environ.get("CHIPDB")
    if chipdb:
        out["chipdb"] = {"path": chipdb, "sha256": sha256_file(Path(chipdb))}
    return out


def read_time_v(path: Path) -> dict[str, Any]:
    if not path.is_file():
        return {}
    import re

    text = path.read_text(errors="replace")
    out: dict[str, Any] = {}
    m = re.search(r"Elapsed \(wall clock\) time.*?: ([0-9:]+)", text)
    if m:
        parts = [int(x) for x in m.group(1).split(":")]
        while len(parts) < 3:
            parts.insert(0, 0)
        h, mn, s = parts[-3], parts[-2], parts[-1]
        out["wall_s"] = h * 3600 + mn * 60 + s
    m = re.search(r"Maximum resident set size \(kbytes\): (\d+)", text)
    if m:
        out["peak_rss_kib"] = int(m.group(1))
    return out


def build_evidence_skeleton(
    cell: CellSpec,
    *,
    attempt_id: str,
    source_sha: str,
    attempt_dir: Path,
    worktree_root: Path | None = None,
) -> dict[str, Any]:
    return {
        "schema_version": SCHEMA,
        "created_at_utc": _utc_now(),
        "series": cell.series,
        "cell_id": cell.cell_id,
        "attempt_id": attempt_id,
        "source_git_sha": source_sha,
        "scientific_inputs": cell.to_dict(),
        "paths": {
            "attempt_dir": str(attempt_dir.resolve()),
            "worktree_root": str(worktree_root.resolve()) if worktree_root else None,
        },
        "device": {
            "part": "xc7a200tsbg484-1",
            "clock_ns": 10.0,
            "constraint_label": "OOC_100MHz",
        },
        "toolchain": tool_versions(),
        "stages": [],
        "terminal_status": "in_progress",
        "terminal_classification": None,
        "integrity_checks": [],
        "artifact_index": {},
        "receipt_path": None,
        "raw_archive": None,
    }


def attach_stage(evidence: dict[str, Any], name: str, rc: int, time_path: Path | None) -> None:
    timing = read_time_v(time_path) if time_path else {}
    evidence.setdefault("stages", []).append(
        {
            "name": name,
            "exit_code": rc,
            "wall_s": timing.get("wall_s"),
            "peak_rss_kib": timing.get("peak_rss_kib"),
            "time_log": str(time_path) if time_path else None,
        }
    )


def finalize_evidence(
    evidence: dict[str, Any],
    *,
    terminal_status: str,
    terminal_classification: str | None,
    integrity_checks: list[dict[str, Any]],
    artifact_index: dict[str, Any],
    receipt_path: Path | None = None,
) -> dict[str, Any]:
    evidence["terminal_status"] = terminal_status
    evidence["terminal_classification"] = terminal_classification
    evidence["integrity_checks"] = integrity_checks
    evidence["artifact_index"] = artifact_index
    if receipt_path and receipt_path.is_file():
        evidence["receipt_path"] = str(receipt_path)
        evidence["receipt_sha256"] = sha256_file(receipt_path)
    evidence["finished_at_utc"] = _utc_now()
    return evidence


def write_status_summary(attempt_dir: Path, evidence: dict[str, Any]) -> Path:
    path = attempt_dir / "status_summary.json"
    path.write_text(json.dumps(evidence, indent=2) + "\n")
    return path


def maybe_archive_raw(attempt_dir: Path, evidence: dict[str, Any]) -> None:
    """Tar+zstd large routable artifacts when zstd is available."""
    candidates = ["routed.json", "routed.fasm", "netlist.json"]
    present = [attempt_dir / name for name in candidates if (attempt_dir / name).is_file()]
    if not present:
        return
    if not shutil.which("zstd"):
        for p in present:
            evidence["artifact_index"][p.name] = {
                "path": str(p),
                "sha256": sha256_file(p),
                "bytes": p.stat().st_size,
            }
        return
    archive = attempt_dir / "raw_artifacts.tar.zst"
    import tarfile
    import tempfile

    with tempfile.NamedTemporaryFile(suffix=".tar", delete=False) as tmp:
        tar_path = Path(tmp.name)
    with tarfile.open(tar_path, "w") as tar:
        for p in present:
            tar.add(p, arcname=p.name)
    subprocess.run(["zstd", "-f", "-q", str(tar_path), "-o", str(archive)], check=False)
    tar_path.unlink(missing_ok=True)
    evidence["raw_archive"] = {
        "path": str(archive),
        "sha256": sha256_file(archive),
        "bytes": archive.stat().st_size if archive.is_file() else None,
        "members": [p.name for p in present],
    }