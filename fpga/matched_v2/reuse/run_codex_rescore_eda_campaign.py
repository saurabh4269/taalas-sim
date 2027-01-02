#!/usr/bin/env python3
"""Bootstrap routes and rerun legacy/template + Task C benefit (Codex re-score)."""

from __future__ import annotations

import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.wp03_runner import (  # noqa: E402
    WP02_ACCEPTANCE_SHA,
    attempt_dir_for,
    run_wp03_single,
)

CASES = (
    ("lutram", 8),
    ("lutram", 64),
)


def _route_once(*, image: str, family: str, p: int, seed: int, out_root: Path, attempt_id: str) -> None:
    adir = attempt_dir_for(out_root, image, family, attempt_id, p=p, seed=seed)
    parent = adir / "routed.json"
    if parent.is_file():
        print(f"skip existing {parent}")
        return
    summary = run_wp03_single(
        image_id=image,
        family=family,
        out_root=out_root,
        attempt_id=attempt_id,
        candidate_label=f"codex rescore {image} {family} P{p} @ {WP02_ACCEPTANCE_SHA[:12]}",
        p=p,
        seed=seed,
        source_sha=WP02_ACCEPTANCE_SHA,
    )
    if summary.get("terminal_status") != "qualified":
        raise RuntimeError(f"route not qualified: {adir} ({summary.get('terminal_status')})")


def main() -> int:
    os.environ["COORDINATOR_ROOT"] = str(ROOT.resolve())
    for family, p in CASES:
        _route_once(
            image="T16",
            family=family,
            p=p,
            seed=7,
            out_root=ROOT / "results/matched_v2/reuse/bound_wp02_0a5d430" / family,
            attempt_id=f"bound_wp02_t16_{family}_s7",
        )
        _route_once(
            image="B2Q",
            family=family,
            p=p,
            seed=7,
            out_root=ROOT / "results/matched_v2/reuse/verified_update_oracle_routes" / family,
            attempt_id="oracle_full_b2q_s7",
        )

    for family, p in CASES:
        adir = attempt_dir_for(
            ROOT / "results/matched_v2/reuse/bound_wp02_0a5d430" / family,
            "T16",
            family,
            f"bound_wp02_t16_{family}_s7",
            p=p,
            seed=7,
        )
        if not (adir / "routed.json").is_file():
            raise FileNotFoundError(f"missing parent route {adir / 'routed.json'}")

    legacy = subprocess.run(
        [sys.executable, "-m", "fpga.matched_v2.reuse.run_legacy_vs_template_compare", "--families", "lutram", "--ps", "8,64", "--seed", "7"],
        cwd=ROOT,
        env={**os.environ, "COORDINATOR_ROOT": str(ROOT.resolve())},
    )
    if legacy.returncode != 0:
        raise SystemExit(f"legacy_vs_template_compare exit {legacy.returncode}")
    subprocess.check_call(
        [
            sys.executable,
            "-m",
            "fpga.matched_v2.reuse.run_incremental_benefit_measure",
            "--families",
            "lutram",
            "--ps",
            "8,64",
            "--seed",
            "7",
            "--reps",
            "3",
        ],
        cwd=ROOT,
        env={**os.environ, "COORDINATOR_ROOT": str(ROOT.resolve())},
    )
    subprocess.check_call(
        [
            sys.executable,
            str(ROOT / "fpga/matched_v2/reuse/render_incremental_benefit.py"),
            "--in",
            str(ROOT / "results/matched_v2/reuse/committed/incremental_benefit_measure.json"),
            "--out",
            str(ROOT / "docs/matched_v2/incremental_benefit_table.md"),
        ],
        cwd=ROOT,
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())