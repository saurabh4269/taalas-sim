#!/usr/bin/env python3
"""Publish bound INIT-P T16 receipts; archive failures; relocate provisional unbound."""
from __future__ import annotations

import json
import shutil
import subprocess
import sys
from pathlib import Path

REPO = Path("/agent/repos/taalas-sim")
OUT_ROOT = REPO / "results/matched_v2/core/init_p/bound_rerun"
FAIL_ARCHIVE = OUT_ROOT / "archived_failures"
STYLE = "init_p"
EXPORT = REPO / "scripts/export_wp02_core_t16_receipt.py"

sys.path.insert(0, str(REPO))
from eval.matched_v2.prospective.source_closure import validate_bound_core_receipt  # noqa: E402

CELLS = [(8, 7), (8, 13), (8, 29), (64, 7), (64, 13), (64, 29)]


def find_attempt(p: int, seed: int) -> Path | None:
    cell_dir = OUT_ROOT / f"T16_OP_init_p_P{p}__seed{seed}"
    if not cell_dir.is_dir():
        return None
    for ad in sorted(cell_dir.iterdir()):
        if (ad / "status_summary.json").is_file():
            return ad
    return None


def receipt_publish_path(attempt_dir: Path) -> Path | None:
    pub = attempt_dir / "receipt_publish"
    if not pub.is_dir():
        return None
    hits = sorted(pub.glob("p_storage_*.json"))
    return hits[0] if hits else None


def main() -> int:
    summary_rows: list[dict] = []
    for p, seed in CELLS:
        row: dict = {"p": p, "seed": seed, "cell": f"init_p P{p} s{seed}"}
        attempt = find_attempt(p, seed)
        if not attempt:
            row["terminal_status"] = "missing_attempt"
            FAIL_ARCHIVE.mkdir(parents=True, exist_ok=True)
            (FAIL_ARCHIVE / f"missing_P{p}_s{seed}.json").write_text(json.dumps(row, indent=2) + "\n")
            summary_rows.append(row)
            continue
        row["attempt_dir"] = str(attempt)
        row["attempt_id"] = attempt.name
        ss = attempt / "status_summary.json"
        if ss.is_file():
            ev = json.loads(ss.read_text())
            row["runner_terminal"] = ev.get("terminal_status")
        blocked = attempt / "publish_blocked.json"
        if blocked.is_file():
            row["publish_blocked"] = json.loads(blocked.read_text())
        rpath = receipt_publish_path(attempt)
        if not rpath:
            row["terminal_status"] = "no_receipt_publish"
            dest = FAIL_ARCHIVE / f"P{p}_s{seed}__{attempt.name}"
            if dest.exists():
                shutil.rmtree(dest)
            shutil.copytree(attempt, dest, ignore_dangling_symlinks=True)
            (dest / "failure_record.json").write_text(json.dumps(row, indent=2) + "\n")
            summary_rows.append(row)
            continue
        doc = json.loads(rpath.read_text())
        issues = validate_bound_core_receipt(doc)
        row["validate_bound"] = issues
        if issues:
            row["terminal_status"] = "validate_failed"
            dest = FAIL_ARCHIVE / f"P{p}_s{seed}__{attempt.name}"
            if dest.exists():
                shutil.rmtree(dest)
            shutil.copytree(attempt, dest, ignore_dangling_symlinks=True)
            (dest / "failure_record.json").write_text(json.dumps(row, indent=2) + "\n")
            summary_rows.append(row)
            continue
        res = doc.get("resources") or {}
        row.update(
            {
                "terminal_status": "qualified_bound",
                "slice_lutx": res.get("slice_lutx"),
                "slice_ffx": res.get("slice_ff") or res.get("slice_ffx"),
                "ramb36": res.get("ramb36") or res.get("ramb36e1"),
                "routed_fmax_mhz": res.get("routed_fmax_mhz"),
                "receipt_publish": str(rpath),
            }
        )
        canon = REPO / f"results/matched_v2/core/init_p/P{p}/s{seed}/T16/p_storage_P{p}_{STYLE}_s{seed}.json"
        prov_dir = canon.parent / "provisional_unbound"
        if canon.is_file():
            prov_dir.mkdir(parents=True, exist_ok=True)
            dest_prov = prov_dir / canon.name
            if not dest_prov.is_file():
                shutil.move(str(canon), str(dest_prov))
        proc = subprocess.run(
            [sys.executable, str(EXPORT), str(rpath), "--repo", str(REPO)],
            capture_output=True,
            text=True,
            check=False,
        )
        if proc.returncode != 0:
            row["terminal_status"] = "export_failed"
            row["export_stderr"] = proc.stderr
            summary_rows.append(row)
            continue
        out = Path(proc.stdout.strip())
        row["canonical_path"] = str(out)
        post = validate_bound_core_receipt(json.loads(out.read_text()))
        row["validate_canonical"] = post
        summary_rows.append(row)

    OUT_ROOT.mkdir(parents=True, exist_ok=True)
    (OUT_ROOT / "bound_publish_summary.json").write_text(json.dumps({"cells": summary_rows}, indent=2) + "\n")
    bad = [r for r in summary_rows if r.get("terminal_status") != "qualified_bound" or r.get("validate_canonical")]
    return 1 if bad else 0


if __name__ == "__main__":
    raise SystemExit(main())