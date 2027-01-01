#!/usr/bin/env python3
"""Gate matched_v2 receipt publish on successful legal route."""

from __future__ import annotations

import argparse
import json
import shutil
import sys
from pathlib import Path
from typing import Any

from fpga.box_queue.route_log import analyze_nextpnr_files
from fpga.matched_v2.runner.evidence import maybe_archive_raw


def analyze_route(attempt_dir: Path, *, nextpnr_exit: int, target_mhz: float = 100.0) -> dict[str, Any]:
    log = attempt_dir / "nextpnr.log"
    if not log.is_file():
        return {"route_completed": False, "wire_overuse": None}
    return analyze_nextpnr_files(
        log,
        target_mhz=target_mhz,
        routed_json=attempt_dir / "routed.json",
        exit_code=nextpnr_exit,
    )


def publish_blockers(
    *,
    attempt_dir: Path,
    yosys_exit: int,
    nextpnr_exit: int,
    target_mhz: float = 100.0,
) -> list[str]:
    issues: list[str] = []
    if yosys_exit != 0:
        issues.append(f"yosys exit {yosys_exit}")
    route = analyze_route(attempt_dir, nextpnr_exit=nextpnr_exit, target_mhz=target_mhz)
    if nextpnr_exit not in (0, 1):
        issues.append(f"nextpnr exit {nextpnr_exit}")
    elif nextpnr_exit == 1 and route.get("route_completed") is not True:
        issues.append(f"nextpnr exit {nextpnr_exit}")
    if not (attempt_dir / "netlist.json").is_file():
        issues.append("missing netlist.json in attempt_dir")
    if route.get("route_completed") is not True:
        issues.append("route_completed is not true")
    wo = route.get("wire_overuse")
    if wo not in (0, None):
        issues.append(f"wire_overuse={wo!r}")
    elif wo is None and route.get("route_completed"):
        issues.append("wire_overuse unknown after completed route")
    return issues


def strip_unpublished_receipts(attempt_dir: Path) -> None:
    pub = attempt_dir / "receipt_publish"
    if pub.is_dir():
        shutil.rmtree(pub)
    for name in ("resolved_sources.json",):
        p = attempt_dir / name
        if p.is_file():
            p.unlink()


def archive_failed_attempt(
    attempt_dir: Path,
    *,
    classification: str,
    issues: list[str],
) -> Path:
    attempt_dir = attempt_dir.resolve()
    strip_unpublished_receipts(attempt_dir)
    marker = {
        "terminal_status": "failed",
        "terminal_classification": classification,
        "publish_blocked": True,
        "issues": issues,
    }
    path = attempt_dir / "publish_blocked.json"
    path.write_text(json.dumps(marker, indent=2) + "\n")
    evidence: dict[str, Any] = {"artifact_index": {}}
    maybe_archive_raw(attempt_dir, evidence)
    return path


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--attempt-dir", type=Path, required=True)
    ap.add_argument("--yosys-exit", type=int, required=True)
    ap.add_argument("--nextpnr-exit", type=int, required=True)
    ap.add_argument("--target-mhz", type=float, default=100.0)
    ap.add_argument(
        "--archive-on-fail",
        action="store_true",
        help="write publish_blocked.json and remove receipt_publish/",
    )
    args = ap.parse_args()
    issues = publish_blockers(
        attempt_dir=args.attempt_dir,
        yosys_exit=args.yosys_exit,
        nextpnr_exit=args.nextpnr_exit,
        target_mhz=args.target_mhz,
    )
    if issues:
        for line in issues:
            print(line, file=sys.stderr)
        if args.archive_on_fail:
            archive_failed_attempt(
                args.attempt_dir,
                classification=issues[0].split()[0].replace("_", "-"),
                issues=issues,
            )
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())