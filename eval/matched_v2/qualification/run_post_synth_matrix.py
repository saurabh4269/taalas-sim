#!/usr/bin/env python3
"""Run WP05 40-cell post-synthesis mapped-netlist cosim (simulated post-synthesis)."""

from __future__ import annotations

import argparse
import json
import os
import sys
import time
from concurrent.futures import ProcessPoolExecutor, as_completed
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.qualification.pins import (  # noqa: E402
    FAMILIES,
    HISTORICAL_EXACT_PATH_BRANCH,
    HISTORICAL_EXACT_PATH_PR,
    IMAGES,
    OPENXC7_TOOLCHAIN_REV,
    PRIMARY_IMAGE,
    WIDTHS,
    WP01_ORACLE_SHA,
    WP02_RTL_SHA,
    WP03_RUNNER_SHA,
    WP05_BASE_SHA,
)
from eval.matched_v2.qualification.post_synth_netlist_cosim import (  # noqa: E402
    POST_SYNTH_LABEL,
    run_post_synth_suite,
)
from eval.matched_v2.qualification.run_matrix import emit_cell  # noqa: E402

RESULTS = ROOT / "results" / "matched_v2" / "qualification"


def _work_one(*, image: str, p: int, family: str, full: bool) -> dict:
    os.environ["PATH"] = f"/home/ubuntu/taalas-ws/yosys-nix/bin:{os.environ.get('PATH', '')}"
    cell = emit_cell(image=image, p=p, family=family)
    r = run_post_synth_suite(cell_dir=cell, family=family, p=p, full=full, negative=True)
    return {
        "image": image,
        "p": p,
        "family": family,
        "cell_dir": str(cell),
        "post_synth_pass": r.passed,
        "label": r.label,
        "detail": r.detail,
        "synth_v": r.synth_v,
        "bram_sim_model": r.bram_sim_model,
        "scenarios": r.scenarios,
        "latency": r.latency,
        "negative_control": r.negative_control,
        "counterexample": r.counterexample,
        "verdict": "pass" if r.passed else "fail",
    }


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="WP05 post-synthesis netlist matrix")
    ap.add_argument("--image", action="append", dest="images")
    ap.add_argument("--p", type=int, action="append", dest="widths")
    ap.add_argument("--family", action="append", dest="families")
    ap.add_argument("--forty-config", action="store_true")
    ap.add_argument("--full-sim", action="store_true", default=True)
    ap.add_argument("--jobs", type=int, default=min(8, os.cpu_count() or 4))
    args = ap.parse_args(argv)

    images = args.images or (list(IMAGES) if args.forty_config else [PRIMARY_IMAGE])
    widths = args.widths or (list(WIDTHS) if args.forty_config else list(WIDTHS))
    if args.forty_config:
        images = list(IMAGES)
        widths = list(WIDTHS)
        families = list(args.families or FAMILIES)
    else:
        images = args.images or [PRIMARY_IMAGE]
        widths = args.widths or list(WIDTHS)
        families = args.families or list(FAMILIES)

    jobs = []
    for image in images:
        for p in widths:
            for family in families:
                jobs.append((image, p, family))

    t0 = time.monotonic()
    rows: list[dict] = []
    with ProcessPoolExecutor(max_workers=args.jobs) as pool:
        futs = {
            pool.submit(_work_one, image=im, p=p, family=fa, full=args.full_sim): (im, p, fa)
            for im, p, fa in jobs
        }
        for fut in as_completed(futs):
            im, p, fa = futs[fut]
            try:
                row = fut.result()
            except Exception as exc:  # noqa: BLE001
                row = {
                    "image": im,
                    "p": p,
                    "family": fa,
                    "post_synth_pass": False,
                    "label": POST_SYNTH_LABEL,
                    "detail": str(exc)[-600:],
                    "verdict": "fail",
                    "counterexample": {"exception": str(exc)},
                }
            rows.append(row)
            key = f"{row['image']}_P{row['p']}_{row['family']}"
            out = RESULTS / f"{key}_post_synth.json"
            out.parent.mkdir(parents=True, exist_ok=True)
            out.write_text(json.dumps(row, indent=2) + "\n")

    rows.sort(key=lambda r: (r["image"], r["p"], r["family"]))
    failed = [f"{r['image']}_P{r['p']}_{r['family']}" for r in rows if not r.get("post_synth_pass")]
    summary = {
        "package": "WP05_post_synth_checkpoint",
        "label": POST_SYNTH_LABEL,
        "pins": {
            "wp01_oracle": WP01_ORACLE_SHA,
            "wp02_rtl": WP02_RTL_SHA,
            "wp03_runner": WP03_RUNNER_SHA,
            "wp05_base": WP05_BASE_SHA,
            "historical_exact_path": {
                "pr": HISTORICAL_EXACT_PATH_PR,
                "branch": HISTORICAL_EXACT_PATH_BRANCH,
                "note": "Historical failures preserved; not re-executed in this pass.",
            },
            "openxc7_rev": OPENXC7_TOOLCHAIN_REV,
            "yosys": "nixpkgs yosys 0.72 (Nix)",
        },
        "cells": rows,
        "passed": len(rows) - len(failed),
        "total": len(rows),
        "failed": failed,
        "wall_s": round(time.monotonic() - t0, 2),
    }
    out_path = RESULTS / "post_synth_matrix_summary.json"
    out_path.write_text(json.dumps(summary, indent=2) + "\n")
    print(json.dumps({"passed": summary["passed"], "total": summary["total"], "failed": failed}, indent=2))
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())