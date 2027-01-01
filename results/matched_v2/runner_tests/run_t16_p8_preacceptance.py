#!/usr/bin/env python3
"""Run five T16 P8 matched_v2 families (pre-acceptance candidate labels)."""

from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

FAMILIES = ("bram", "lutram", "init_p", "init_s", "logic")
OUT = ROOT / "results/matched_v2/runner_tests/preacceptance_t16_p8"


def main() -> int:
    sha = subprocess.check_output(["git", "-C", str(ROOT), "rev-parse", "HEAD"], text=True).strip()
    rows = []
    for fam in FAMILIES:
        attempt = f"preaccept_{fam}_s7"
        print(f"=== T16 P8 {fam} ===", flush=True)
        proc = subprocess.run(
            [
                sys.executable,
                "-m",
                "fpga.matched_v2.runner.cli",
                "run-single",
                "--source-sha",
                sha,
                "--image",
                "T16",
                "--family",
                fam,
                "--p",
                "8",
                "--seed",
                "7",
                "--candidate-label",
                "pre-acceptance candidate",
                "--out-root",
                str(OUT),
                "--attempt-id",
                attempt,
            ],
            cwd=ROOT,
            check=False,
        )
        summary = (
            OUT
            / f"T16_OP_{fam}_P8__seed7"
            / attempt
            / "status_summary.json"
        )
        if not summary.is_file():
            rows.append({"family": fam, "error": f"missing {summary}", "exit_code": proc.returncode})
            continue
        ev = json.loads(summary.read_text())
        stages = {s["name"]: s for s in ev.get("stages", [])}
        timing_evidence = None
        receipt_path = ev.get("receipt_path")
        if receipt_path and Path(receipt_path).is_file():
            receipt = json.loads(Path(receipt_path).read_text())
            timing_evidence = receipt.get("timing_evidence")
            eda_label = receipt.get("label")
        else:
            eda_label = None
        rows.append(
            {
                "family": fam,
                "terminal_status": ev.get("terminal_status"),
                "candidate_label": ev.get("candidate_label"),
                "yosys_wall_s": stages.get("yosys", {}).get("wall_s"),
                "yosys_peak_rss_kib": stages.get("yosys", {}).get("peak_rss_kib"),
                "nextpnr_wall_s": stages.get("nextpnr", {}).get("wall_s"),
                "nextpnr_peak_rss_kib": stages.get("nextpnr", {}).get("peak_rss_kib"),
                "eda_label": eda_label,
                "timing_evidence": timing_evidence,
            }
        )
    out_path = OUT / "preacceptance_summary.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(rows, indent=2) + "\n")
    print(json.dumps(rows, indent=2))
    return 0 if all(r.get("terminal_status") == "qualified" for r in rows) else 1


if __name__ == "__main__":
    raise SystemExit(main())