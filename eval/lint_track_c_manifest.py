#!/usr/bin/env python3
"""Cross-check key Track C generated numbers against paper/track_c/main.tex."""

from __future__ import annotations

import json
import math
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GEN = ROOT / "paper" / "track_c" / "generated"
MAIN = ROOT / "paper" / "track_c" / "main.tex"


def _fmt_num(x: float, *, decimals: int = 1) -> str:
    if decimals == 0:
        return str(int(round(x)))
    s = f"{x:.{decimals}f}"
    return s.rstrip("0").rstrip(".")


def _tex_contains(tex: str, needle: str) -> bool:
    return needle in tex or needle.replace(".", "") in tex.replace(",", "")


def main() -> int:
    errs: list[str] = []
    if not MAIN.is_file():
        print("missing main.tex", file=sys.stderr)
        return 1
    tex = MAIN.read_text()
    report_path = GEN / "tournament_report.json"
    balanced_path = GEN / "balanced_model_sensitivity.json"
    if not report_path.is_file():
        print("skip track_c manifest lint (no tournament_report.json)")
        return 0
    report = json.loads(report_path.read_text())
    baseline_id = report.get("baseline_scenario_id")
    scenarios = report.get("scenarios") or {}
    base = scenarios.get(baseline_id or "") or {}
    mp = (base.get("policy_summary") or {}).get("mapper_calibrated") or {}
    med_bl = mp.get("median_bounded_loss")
    if med_bl is not None:
        for d in (3, 2, 1):
            if _tex_contains(tex, _fmt_num(float(med_bl), decimals=d)):
                break
        else:
            errs.append(
                f"main.tex missing mapper median bounded loss ~{_fmt_num(float(med_bl), decimals=3)}"
            )
    med_reg = mp.get("median_finite_regret")
    if med_reg is not None and med_reg > 1e-6:
        if not _tex_contains(tex, _fmt_num(float(med_reg * 100), decimals=1)):
            errs.append(f"main.tex missing mapper median regret ~{med_reg * 100:.1f}%")

    infeas = mp.get("infeasible_recommendations")
    if infeas is not None and int(infeas) > 0:
        if str(infeas) not in tex:
            errs.append(f"main.tex should mention {infeas} infeasible mapper recommendations")

    if balanced_path.is_file():
        bal = json.loads(balanced_path.read_text())
        n_rows = bal.get("n_calibration_rows")
        if n_rows is not None and str(n_rows) not in tex:
            errs.append(f"main.tex missing balanced calibration row count {n_rows}")

    if errs:
        print("track_c manifest lint failed:", file=sys.stderr)
        for e in errs:
            print(e, file=sys.stderr)
        return 1
    print("track_c manifest lint ok")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())