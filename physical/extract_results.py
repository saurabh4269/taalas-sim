"""Read LibreLane metrics.json files and write a results table.

Missing fields stay "not reported". Nothing in this file is invented.
The implied fmax is 1000 / (period_ns - setup_slack_ns) at the constraint
that was run. It is not a re-characterized timing sweep.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

KEYS = (
    "design__die__area",
    "design__instance__area",
    "design__instance__count",
    "timing__setup__ws",
    "timing__hold__ws",
    "timing__setup__wns",
    "timing__hold__wns",
    "power__total",
    "power__internal__total",
    "power__switching__total",
    "power__leakage__total",
    "magic__drc_error__count",
    "klayout__drc_error__count",
    "design__lvs_error__count",
    "design__lvs_device_difference__count",
    "design__lvs_net_difference__count",
    "antenna__violating__nets",
    "antenna__violating__pins",
    "route__antenna_violation__count",
)


def _newest(paths: list[Path]) -> Path | None:
    if not paths:
        return None
    return max(paths, key=lambda p: p.stat().st_mtime)


def extract(run_dir: Path, period_ns: float | None, png: Path | None) -> dict:
    metrics_files = [p for p in run_dir.rglob("metrics.json") if p.is_file()]
    gds_files = list(run_dir.rglob("*.gds"))
    metrics_path = _newest(metrics_files)
    gds_path = _newest(gds_files)
    raw = {}
    if metrics_path is not None:
        raw = json.loads(metrics_path.read_text())
    row = {}
    for key in KEYS:
        value = raw.get(key, "not reported") if isinstance(raw, dict) else "not reported"
        row[key] = value
    implied = "not reported"
    slack = row["timing__setup__ws"]
    if isinstance(slack, (int, float)) and period_ns:
        remain = period_ns - float(slack)
        if remain > 0:
            implied = 1000.0 / remain
        else:
            implied = "constraint slack meets or exceeds the period"
    return {
        "metrics_json": str(metrics_path) if metrics_path else "not reported",
        "gds": str(gds_path) if gds_path else "not reported",
        "png": str(png) if png and png.is_file() else "not reported",
        "clock_period_ns": period_ns if period_ns is not None else "not reported",
        "fmax_mhz_slack_implied": implied,
        "fmax_note": "slack-implied at the applied clock constraint, not a frequency sweep",
        "metrics": row,
    }


def main() -> None:
    if len(sys.argv) < 3:
        raise SystemExit("usage: extract_results.py <run-dir> <out.json> [period_ns] [png]")
    run_dir = Path(sys.argv[1])
    out = Path(sys.argv[2])
    period = float(sys.argv[3]) if len(sys.argv) > 3 and sys.argv[3] else None
    png = Path(sys.argv[4]) if len(sys.argv) > 4 else None
    report = extract(run_dir, period, png)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    main()
