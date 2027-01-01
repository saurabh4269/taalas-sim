#!/usr/bin/env python3
"""Archive failed/incomplete EDA attempts without deleting evidence."""

from __future__ import annotations

import json
import re
import shutil
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ARCHIVE_DIRNAME = "attempts"


def _utc_stamp() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H%M%SZ")


def list_archived_attempts(attempt_dir: Path) -> list[dict[str, Any]]:
    root = attempt_dir / ARCHIVE_DIRNAME
    if not root.is_dir():
        return []
    out: list[dict[str, Any]] = []
    for sub in sorted(root.iterdir()):
        if not sub.is_dir():
            continue
        rec = sub / "failure_record.json"
        row: dict[str, Any] = {"archive_dir": str(sub), "name": sub.name}
        if rec.is_file():
            row.update(json.loads(rec.read_text()))
        out.append(row)
    return out


def next_attempt_index(attempt_dir: Path) -> int:
    root = attempt_dir / ARCHIVE_DIRNAME
    if not root.is_dir():
        return 1
    nums: list[int] = []
    for sub in root.iterdir():
        m = re.match(r"attempt_(\d+)_", sub.name)
        if m:
            nums.append(int(m.group(1)))
    return max(nums, default=0) + 1


def diagnose_attempt(attempt_dir: Path) -> dict[str, Any]:
    """Classify failure from logs + status_summary (infra vs route)."""
    attempt_dir = attempt_dir.resolve()
    summary: dict[str, Any] = {}
    sp = attempt_dir / "status_summary.json"
    if sp.is_file():
        summary = json.loads(sp.read_text())
    stages = {s["name"]: s for s in summary.get("stages", [])}
    nxt = stages.get("nextpnr", {})
    nxt_rc = nxt.get("exit_code")
    terminal = summary.get("terminal_status")
    terminal_class = summary.get("terminal_classification")
    checks = summary.get("integrity_checks") or []
    check_map = {c["check"]: c for c in checks}

    stderr = ""
    se = attempt_dir / "runner_stderr.log"
    if se.is_file():
        stderr = se.read_text(errors="replace")[-8000:]
    nlog = ""
    nl = attempt_dir / "nextpnr.log"
    if nl.is_file():
        nlog = nl.read_text(errors="replace")
    nxt_errors = [ln.strip() for ln in nlog.splitlines() if "ERROR" in ln][:10]
    nextpnr_finished = "Program finished normally" in nlog

    category = "unknown"
    summary_text = terminal_class or "unclassified"
    infra_hints: list[str] = []
    route_hints: list[str] = []

    if "FileExistsError" in stderr and "receipt" in stderr.lower():
        category = "infra"
        summary_text = "receipt_dest_already_exists (immutable attempts)"
        infra_hints.append("write_receipt.py refused overwrite; stale receipt_publish/")
    if "Killed" in stderr or "out of memory" in stderr.lower():
        category = "infra"
        summary_text = "oom_or_killed"
        infra_hints.append("process killed or OOM")
    if "No such file" in stderr and "netlist.json" in stderr:
        category = "infra"
        infra_hints.append("missing netlist path")
    if nxt_rc == 125 or "CHIPDB missing" in stderr:
        category = "infra"
        summary_text = "toolchain_missing"
    if terminal_class and terminal_class.startswith("nextpnr_exit_"):
        rc = int(terminal_class.rsplit("_", 1)[-1])
        if category == "unknown":
            if check_map.get("legal_routing", {}).get("ok") and (
                attempt_dir / "routed.json"
            ).is_file():
                if infra_hints:
                    category = "infra"
                elif rc != 0 and nextpnr_finished and not nxt_errors:
                    category = "infra"
                    summary_text = (
                        f"nextpnr_exit_{rc} after normal finish "
                        "(check post-route receipt/script)"
                    )
                else:
                    category = "route"
                    summary_text = terminal_class
                    route_hints.append("nextpnr non-zero with routing artifacts present")
            elif not (attempt_dir / "routed.json").is_file():
                category = "route"
                summary_text = terminal_class
                route_hints.append("no routed.json")
            else:
                category = "route"
                summary_text = terminal_class
    if terminal == "qualified":
        category = "success"
        summary_text = "qualified"

    over = None
    routed = attempt_dir / "routed.json"
    if routed.is_file():
        try:
            over = json.loads(routed.read_text()).get("overutilized")
        except json.JSONDecodeError:
            pass

    return {
        "attempt_dir": str(attempt_dir),
        "terminal_status": terminal,
        "terminal_classification": terminal_class,
        "nextpnr_exit_code": nxt_rc,
        "failure_category": category,
        "failure_summary": summary_text,
        "infra_hints": infra_hints,
        "route_hints": route_hints,
        "nextpnr_error_lines": nxt_errors,
        "nextpnr_finished_normally": nextpnr_finished,
        "legal_routing_ok": check_map.get("legal_routing", {}).get("ok"),
        "routed_json_present": routed.is_file(),
        "overutilized": over,
        "runner_stderr_tail": stderr[-2000:] if stderr else None,
    }


def prepare_attempt_for_rerun(attempt_dir: Path, *, reason: str = "matrix_retry") -> dict[str, Any]:
    """Archive a non-qualified attempt_dir in place before starting a new run."""
    attempt_dir = attempt_dir.resolve()
    if not attempt_dir.is_dir():
        return {"archived": [], "prior_status": None}
    sp = attempt_dir / "status_summary.json"
    prior_status = None
    if sp.is_file():
        prior_status = json.loads(sp.read_text()).get("terminal_status")
        if prior_status == "qualified":
            return {"archived": [], "prior_status": prior_status, "skipped": True}
    archive_path = archive_attempt(attempt_dir, reason=reason)
    return {
        "archived": [str(archive_path)],
        "prior_status": prior_status,
        "archive_dir": str(archive_path),
    }


def archive_attempt(
    attempt_dir: Path,
    *,
    reason: str,
    extra: dict[str, Any] | None = None,
) -> Path:
    """Move attempt_dir contents into attempts/attempt_NNN_<stamp>_<reason>."""
    attempt_dir = attempt_dir.resolve()
    attempt_dir.mkdir(parents=True, exist_ok=True)
    idx = next_attempt_index(attempt_dir)
    stamp = _utc_stamp()
    safe_reason = re.sub(r"[^a-zA-Z0-9]+", "_", reason).strip("_")[:48] or "archived"
    dest = attempt_dir / ARCHIVE_DIRNAME / f"attempt_{idx:03d}_{stamp}_{safe_reason}"
    dest.mkdir(parents=True, exist_ok=True)

    diagnosis = diagnose_attempt(attempt_dir)
    record = {
        "archived_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "attempt_index": idx,
        "archive_reason": reason,
        "diagnosis": diagnosis,
    }
    if extra:
        record["extra"] = extra

    skip = {ARCHIVE_DIRNAME, "worktree"}
    for child in list(attempt_dir.iterdir()):
        if child.name in skip or child.name == dest.name:
            continue
        target = dest / child.name
        if child.is_dir():
            if target.exists():
                shutil.rmtree(target)
            shutil.move(str(child), str(target))
        elif child.is_file():
            shutil.move(str(child), str(target))
    (dest / "failure_record.json").write_text(json.dumps(record, indent=2, sort_keys=True) + "\n")
    return dest