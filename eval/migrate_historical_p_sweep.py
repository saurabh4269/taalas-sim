#!/usr/bin/env python3
"""Reclassify committed legacy p-sweep receipts into v2 historical views (S0 §10.12)."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from eval.receipts import SCHEMA_V2, canonical_receipt, load_receipt  # noqa: E402
from fpga.box_queue.route_log import analyze_nextpnr_files  # noqa: E402
from fpga.box_queue.clock_manifest import target_mhz_from_period_ns  # noqa: E402

RESULTS = ROOT / "results"
RUNS = ROOT / "runs" / "fpga"


def _run_dir(p: int, style: str) -> Path:
    return RUNS / f"p_storage_P{p}_{style}"


def migrate_one(path: Path, *, period_ns: float = 10.0, write: bool = False) -> dict:
    raw = json.loads(path.read_text())
    if raw.get("schema_version") == SCHEMA_V2:
        return load_receipt(path)

    p = int(raw["read_parallelism_p"])
    style = str(raw["storage_style"])
    run = _run_dir(p, style)
    target_mhz = target_mhz_from_period_ns(period_ns)
    log_analysis = None
    if (run / "nextpnr.log").is_file():
        log_analysis = analyze_nextpnr_files(
            run / "nextpnr.log",
            target_mhz=target_mhz,
            routed_json=run / "routed.json",
            exit_code=int(raw.get("exit_code", 0)),
        )

    out = canonical_receipt(raw, path=path)
    if log_analysis:
        out["route_completed"] = log_analysis.get("route_completed")
        out["route_legal"] = log_analysis.get("route_legal")
        out["timing_met"] = log_analysis.get("timing_met")
        fc = log_analysis.get("failure_class")
        if fc == "timing_miss":
            out["failure_class"] = "timing_miss"
        elif fc == "illegal_route":
            out["failure_class"] = "illegal_route"
        out["migration_log_evidence"] = {
            "source_log": str(run / "nextpnr.log"),
            "analysis": log_analysis,
            "evidence": "nextpnr_timed" if log_analysis.get("route_completed") else "unverified",
        }
        res = out.setdefault("resources", {})
        if log_analysis.get("routed_fmax_mhz") is not None:
            res["routed_fmax_mhz"] = log_analysis["routed_fmax_mhz"]
            res["routed_fmax_mhz_label"] = "nextpnr_timed"
        if log_analysis.get("wire_overuse") is not None:
            res["wire_overuse"] = log_analysis["wire_overuse"]

    # Four P>=8 BRAM mapping failures stay outside valid storage results.
    if style == "bram" and p >= 8 and int(raw.get("exit_code", 0)) != 0:
        out["failure_class"] = "mapping_failure"
        out["route_completed"] = False
        out["timing_met"] = None
        out["fit_eligible"] = False
        out["notes"] = (
            (out.get("notes") or "")
            + " Historical BRAM mapping failure; censored from storage comparisons."
        ).strip()

    if write:
        path.write_text(json.dumps(out, indent=2) + "\n")
    return out


def summary(directory: Path) -> dict:
    rows = []
    for path in sorted(directory.glob("p_storage_P*_*.json")):
        doc = migrate_one(path)
        rows.append(
            {
                "file": path.name,
                "p": doc.get("read_parallelism_p"),
                "style": doc.get("storage_style"),
                "route_completed": doc.get("route_completed"),
                "timing_met": doc.get("timing_met"),
                "failure_class": doc.get("failure_class"),
            }
        )
    completed = sum(1 for r in rows if r["route_completed"])
    timing_miss = sum(1 for r in rows if r["failure_class"] == "timing_miss")
    mapping = sum(1 for r in rows if r["failure_class"] == "mapping_failure")
    timing_pass = sum(1 for r in rows if r["route_completed"] and r["timing_met"] is True)
    return {
        "corners": len(rows),
        "route_completed": completed,
        "timing_pass": timing_pass,
        "timing_miss": timing_miss,
        "mapping_failure": mapping,
        "rows": rows,
    }


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--directory", type=Path, default=RESULTS)
    ap.add_argument("--write", action="store_true", help="overwrite with v2 (default: report only)")
    ap.add_argument("--summary", action="store_true")
    args = ap.parse_args()
    if args.summary:
        print(json.dumps(summary(args.directory), indent=2))
        return
    for path in sorted(args.directory.glob("p_storage_P*_*.json")):
        migrate_one(path, write=args.write)
        print(path.name)


if __name__ == "__main__":
    main()