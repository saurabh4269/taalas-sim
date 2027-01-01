#!/usr/bin/env python3
"""WP02 continuous stress grid: 40 cells × 3 seeds × default + verilator seed replay (simulated)."""

from __future__ import annotations

import json
import subprocess
import sys
from dataclasses import asdict, dataclass
from itertools import product
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.qualification.continuous_req_stress import (  # noqa: E402
    OBJ,
    StressResult,
    _cell,
    run_one,
)

IMAGES = ("t16", "pr16")
P_VALUES = (8, 16, 32, 64)
FAMILIES = ("lutram", "bram", "init_p", "init_s", "logic")
STRESS_SEEDS = (41, 7, 99)
RESULTS = ROOT / "results/matched_v2/qualification"


@dataclass
class SweepRow:
    image: str
    p: int
    family: str
    seed: int
    phase: str
    passed: bool
    errors: int
    accepted: int
    drained: int
    lost_rsp_pulse: bool


def _parse_stress_stdout(out: str) -> tuple[int, int, int, bool]:
    errors = accepted = drained = -1
    lost = False
    for line in out.splitlines():
        if line.startswith("continuous_stress:"):
            tail = line.replace("continuous_stress:", "").strip().split()
            parts = dict(
                p.split("=", 1) for p in tail if "=" in p and len(p.split("=", 1)) == 2
            )
            errors = int(parts.get("errors", -1))
            accepted = int(parts.get("accepted", 0))
            drained = int(parts.get("drained", 0))
            lost = int(parts.get("lost_pulse", 0)) != 0
    return errors, accepted, drained, lost


def run_verilator_replay(*, image: str, p: int, family: str, seed: int) -> StressResult:
    tag = f"{image}_P{p}_{family}"
    mdir = OBJ / tag
    exe = mdir / "Vcontinuous_req_stress_tb"
    cell = _cell(image, p, family)
    if not exe.is_file():
        return StressResult(
            family,
            p,
            False,
            -1,
            0,
            0,
            False,
            "simulated",
            {"reason": f"missing {exe}; run stock build first"},
        )
    sim = subprocess.run(
        [str(exe), f"+verilator+seed+{seed}"],
        cwd=cell,
        capture_output=True,
        text=True,
    )
    out = sim.stdout + sim.stderr
    errors, accepted, drained, lost = _parse_stress_stdout(out)
    passed = sim.returncode == 0 and errors == 0
    return StressResult(
        family, p, passed, errors, accepted, drained, lost, "simulated", {"stdout_tail": out[-2000:]}
    )


def ok(r: StressResult) -> bool:
    return (
        r.passed
        and r.errors == 0
        and r.accepted == 128
        and r.drained == 128
        and not r.lost_rsp_pulse
    )


def main() -> int:
    RESULTS.mkdir(parents=True, exist_ok=True)
    head = subprocess.check_output(["git", "-C", str(ROOT), "rev-parse", "HEAD"], text=True).strip()
    rows: list[SweepRow] = []
    failed: list[SweepRow] = []
    for image, p, family, seed in product(IMAGES, P_VALUES, FAMILIES, STRESS_SEEDS):
        stock = run_one(image=image, p=p, family=family, seed=seed)
        srow = SweepRow(image, p, family, seed, "stock", ok(stock), stock.errors, stock.accepted, stock.drained, stock.lost_rsp_pulse)
        rows.append(srow)
        if not srow.passed:
            failed.append(srow)
        replay = run_verilator_replay(image=image, p=p, family=family, seed=seed)
        rrow = SweepRow(
            image, p, family, seed, "verilator_replay", ok(replay), replay.errors, replay.accepted, replay.drained, replay.lost_rsp_pulse
        )
        rows.append(rrow)
        if not rrow.passed:
            failed.append(rrow)
        print(
            f"{image} P{p} {family} seed={seed} stock={srow.passed} replay={rrow.passed}",
            flush=True,
        )
    report = {
        "label": "simulated",
        "git_head": head,
        "total_runs": len(rows),
        "passed_runs": sum(1 for r in rows if r.passed),
        "failed": [asdict(r) for r in failed],
        "drained_total": 128 * (len(rows) // 2) if rows else 0,
    }
    out = RESULTS / f"wp02_stress_sweep_240_{head[:8]}.json"
    out.write_text(json.dumps(report, indent=2) + "\n")
    print(
        json.dumps(
            {
                "passed_runs": report["passed_runs"],
                "total_runs": report["total_runs"],
                "out": str(out),
            }
        )
    )
    return 0 if not failed else 1


if __name__ == "__main__":
    raise SystemExit(main())