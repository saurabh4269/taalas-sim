#!/usr/bin/env python3
"""Compare t32_logic_banked_v1 receipts to sealed t32_clean_v1 (post-hoc vs blind)."""

from __future__ import annotations

import json
import statistics
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
BANKED_ATTEMPT = "t32_logic_banked_v1"
SEALED_ATTEMPT = "t32_clean_v1"


def _load_attempt(attempt: str, *, results_dir: Path) -> list[dict]:
    if attempt == BANKED_ATTEMPT:
        paths = sorted(results_dir.glob(f"p_storage_P*_logic_inferred_*_{attempt}.json"))
    else:
        paths = sorted(results_dir.glob(f"p_storage_P*_*_{attempt}.json"))
    sealed = ROOT / "sealed" / "t32_clean_v1"
    if attempt == SEALED_ATTEMPT and sealed.is_dir():
        paths.extend(sorted(sealed.glob("seed*/p_storage_P*_*_t32_clean_v1.json")))
    rows: list[dict] = []
    for p in paths:
        rows.append(json.loads(p.read_text()))
    return rows


def _fmax(rec: dict) -> float | None:
    f = (rec.get("resources") or {}).get("routed_fmax_mhz")
    if f is None:
        return None
    try:
        v = float(f)
        return v if v > 0 else None
    except (TypeError, ValueError):
        return None


def _lut(rec: dict) -> float | None:
    r = rec.get("resources") or {}
    for key in ("slice_lutx", "lut_as_logic"):
        if r.get(key) is not None:
            return float(r[key])
    cells = r.get("cells_by_type") or {}
    if cells.get("LUT6") is not None:
        return float(cells["LUT6"])
    return None


def summarize_cohort(rows: list[dict], label: str) -> dict:
    by_style: dict[str, list[dict]] = defaultdict(list)
    for rec in rows:
        style = str(rec.get("storage_style") or "").lower()
        by_style[style].append(rec)
    out: dict = {"label": label, "receipt_count": len(rows), "families": {}}
    routed = timing_met = 0
    for rec in rows:
        if rec.get("route_completed"):
            routed += 1
        if rec.get("timing_met") is True:
            timing_met += 1
    out["routed_count"] = routed
    out["timing_met_count"] = timing_met
    for style, group in sorted(by_style.items()):
        fmaxs = [f for r in group if (f := _fmax(r)) is not None]
        luts = [u for r in group if (u := _lut(r)) is not None]
        out["families"][style] = {
            "count": len(group),
            "routed": sum(1 for r in group if r.get("route_completed")),
            "timing_met": sum(1 for r in group if r.get("timing_met") is True),
            "datapath_pruned": sum(
                1
                for r in group
                if r.get("failure_class") == "datapath_pruned"
                or not r.get("resources", {}).get("datapath_gate_ok", True)
                and not r.get("route_completed")
            ),
            "fmax_mhz_min": min(fmaxs) if fmaxs else None,
            "fmax_mhz_max": max(fmaxs) if fmaxs else None,
            "fmax_mhz_median": statistics.median(fmaxs) if fmaxs else None,
            "lut_min": min(luts) if luts else None,
            "lut_max": max(luts) if luts else None,
            "lut_median": statistics.median(luts) if luts else None,
        }
    return out


def build_report(results_dir: Path | None = None) -> dict:
    results_dir = results_dir or (ROOT / "results")
    banked = _load_attempt(BANKED_ATTEMPT, results_dir=results_dir)
    sealed = _load_attempt(SEALED_ATTEMPT, results_dir=results_dir)
    return {
        "banked": summarize_cohort(banked, BANKED_ATTEMPT),
        "sealed_t32_clean_v1": summarize_cohort(sealed, SEALED_ATTEMPT),
        "note": "Banked cohort is post-hoc under results/; sealed holdout is not rescored.",
    }


def main() -> None:
    report = build_report()
    out = ROOT / "results" / "t32_logic_banked_v1_cohort_report.json"
    out.write_text(json.dumps(report, indent=2, sort_keys=True) + "\n")
    print(out)
    b = report["banked"]
    print(
        f"banked: {b['receipt_count']} receipts, "
        f"routed={b['routed_count']} timing_met={b['timing_met_count']}",
        file=sys.stderr,
    )
    if b["receipt_count"] < 15:
        print("warning: incomplete LOGIC banked grid (expect 15)", file=sys.stderr)


if __name__ == "__main__":
    main()