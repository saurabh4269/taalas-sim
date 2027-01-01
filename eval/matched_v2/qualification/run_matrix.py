#!/usr/bin/env python3
"""WP05 qualification matrix: emit WP02 cells (read-only) and run all checks."""

from __future__ import annotations

import argparse
import json
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.qualification.netlist_sim import attempt_netlist_sim  # noqa: E402
from eval.matched_v2.qualification.wp03_synth import emit_cell_wp03_closure  # noqa: E402
from eval.matched_v2.qualification.oracle_audit import audit_cell  # noqa: E402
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
from eval.matched_v2.qualification.scoreboard_suite import run_op_stream_directed  # noqa: E402
from eval.matched_v2.qualification.inflight_cosim import run_inflight_suite  # noqa: E402
from eval.matched_v2.qualification.latency_check import check_uniform_latency  # noqa: E402
from eval.matched_v2.qualification.init_s_topology import (
    audit_init_s_emitter,
    audit_init_s_netlist,
)  # noqa: E402
from eval.matched_v2.qualification.wp02_synth_reference import reference_lut6_checks  # noqa: E402
from eval.matched_v2.qualification.source_sim import run_all_scenarios  # noqa: E402

RESULTS = ROOT / "results" / "matched_v2" / "qualification"
CELL_ROOT = ROOT / "runs" / "matched_v2" / "qualification_cells"


def emit_cell(*, image: str, p: int, family: str) -> Path:
    """Private cell dir via WP03 closure (absolute weight_words.hex for Yosys readmemh)."""
    out = CELL_ROOT / f"{image}_P{p}_{family}"
    svh = out / "word_hex.svh"
    from fpga.matched_v2.generator.emit_ooc import synth_defines

    needs_emit = not (out / "cell_meta.json").is_file()
    if (out / "cell_meta.json").is_file():
        meta = json.loads((out / "cell_meta.json").read_text())
        if not str(meta.get("source_commit", "")).startswith(WP02_RTL_SHA[:8]):
            needs_emit = True
        man_path = out / "synthesis_manifest.json"
        if man_path.is_file():
            raw = json.loads(man_path.read_text()).get("synthesis_defines", [])
            got = [f"-D{d}" if not str(d).startswith("-D") else str(d) for d in raw]
            if set(got) != set(synth_defines(family)):
                needs_emit = True
    if svh.is_file() and '"/' not in svh.read_text():
        needs_emit = True
    if needs_emit:
        if out.exists():
            import shutil

            shutil.rmtree(out)
        emit_cell_wp03_closure(
            worktree_sha=WP03_RUNNER_SHA,
            wp02_sha=WP02_RTL_SHA,
            image=image,
            p=p,
            family=family,
            out_dir=out,
        )
    return out


def qualify_one(*, image: str, p: int, family: str, full_sim: bool, netlist: bool = True) -> dict:
    t0 = time.monotonic()
    cell = emit_cell(image=image, p=p, family=family)
    report: dict = {
        "image": image,
        "p": p,
        "family": family,
        "cell_dir": str(cell),
        "checks": [],
        "verdict": "pass",
    }
    for r in audit_cell(cell_dir=cell, family=family, p=p):
        report["checks"].append(
            {
                "name": r.name,
                "passed": r.passed,
                "label": r.label,
                "detail": r.detail,
                "counterexample": r.counterexample,
            }
        )
    for r in run_op_stream_directed(
        image=image, p=p, max_txns=None if full_sim or p <= 16 else 64
    ):
        report["checks"].append(
            {"name": r.name, "passed": r.passed, "label": r.label, "detail": r.detail}
        )
    for r in run_all_scenarios(cell_dir=cell, family=family, p=p, full=full_sim):
        report["checks"].append(
            {
                "name": f"source_sim_{r.name}",
                "passed": r.passed,
                "label": r.label,
                "detail": r.detail,
                "counterexample": r.counterexample,
            }
        )
    if p == 8:
        lr = check_uniform_latency(
            cell_dir=cell, family=family, p=p, wp02_sha=WP02_RTL_SHA, expected=6
        )
        report["checks"].append(
            {
                "name": lr.name,
                "passed": lr.passed,
                "label": lr.label,
                "detail": lr.detail,
                "counterexample": lr.counterexample,
            }
        )
    if full_sim:
        for r in run_inflight_suite(
            cell_dir=cell, family=family, p=p, wp02_sha=WP02_RTL_SHA, image=image
        ):
            report["checks"].append(
                {
                    "name": f"inflight_{r.name}",
                    "passed": r.passed,
                    "label": r.label,
                    "detail": r.detail,
                    "counterexample": r.counterexample,
                }
            )
    if netlist:
        nr = attempt_netlist_sim(cell_dir=cell, family=family, p=p)
        report["checks"].append(
            {
                "name": nr.name,
                "passed": nr.passed,
                "label": nr.label,
                "detail": nr.detail,
                "unsupported_primitives": nr.unsupported_primitives,
                "counterexample": nr.counterexample,
            }
        )
        if family == "init_s" and image == "t16" and p == 8:
            meta = json.loads((cell / "cell_meta.json").read_text())
            er = audit_init_s_emitter(
                cell / f"weight_init_s_P{p}.sv", init_s_leaves=int(meta.get("init_s_leaves", 512))
            )
            report["checks"].append(
                {
                    "name": er.name,
                    "passed": er.passed,
                    "label": er.label,
                    "detail": er.detail,
                    "counterexample": er.counterexample,
                }
            )
            for tr in audit_init_s_netlist(netlist_json=cell / "netlist.json", p=p):
                report["checks"].append(
                    {
                        "name": tr.name,
                        "passed": tr.passed,
                        "label": tr.label,
                        "detail": tr.detail,
                        "counterexample": tr.counterexample,
                    }
                )
    if image == "t16" and p == 8 and family == "init_s":
        for tr in reference_lut6_checks(wp02_sha=WP02_RTL_SHA, image=image, p=p):
            report["checks"].append(
                {
                    "name": tr.name,
                    "passed": tr.passed,
                    "label": tr.label,
                    "detail": tr.detail,
                    "counterexample": tr.counterexample,
                }
            )
    netlist_only_names = {
        "mapped_netlist_sim",
        "init_s_lut6_count",
        "init_s_not_logic_rom",
        "init_s_init_planes_present",
        "init_s_near_logic_but_distinct",
        "init_s_lut6_inventory",
    }
    # WP02 synth_matrix rollups at acceptance SHA (topology audit); not a live sim gate.
    wp02_synth_audit_names = {
        "wp02_init_s_lut6_reference",
        "wp02_logic_lut6_reference",
        "wp02_init_s_no_bram",
        "wp02_logic_no_bram",
    }
    functional = [
        c
        for c in report["checks"]
        if c["name"] not in netlist_only_names and c["name"] not in wp02_synth_audit_names
    ]
    report["functional_verdict"] = "pass" if all(c["passed"] for c in functional) else "fail"
    if any(not c["passed"] for c in report["checks"]):
        report["verdict"] = "fail"
    elif report["functional_verdict"] == "pass":
        report["verdict"] = "pass_functional"
    report["wall_s"] = round(time.monotonic() - t0, 2)
    return report


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="WP05 qualification matrix")
    ap.add_argument("--image", default=PRIMARY_IMAGE)
    ap.add_argument("--p", type=int, action="append", dest="widths")
    ap.add_argument("--family", action="append", dest="families")
    ap.add_argument("--full-sim", action="store_true", help="all scenario IDs at each width")
    ap.add_argument("--skip-netlist", action="store_true", help="skip yosys mapped-netlist attempt")
    ap.add_argument("--p8-verdict", action="store_true", help="T16 P8 all families only")
    ap.add_argument(
        "--forty-config",
        action="store_true",
        help="all 40 sim configs: t16+pr16 x P8-64 x 5 families",
    )
    args = ap.parse_args(argv)

    image_list = [args.image]
    widths = args.widths or (list(WIDTHS) if not args.p8_verdict else [8])
    families = args.families or list(FAMILIES)
    if args.p8_verdict:
        widths = [8]
        image_list = ["t16"]
        if not args.families:
            families = list(FAMILIES)
        if not args.full_sim:
            args.full_sim = True
    if args.forty_config:
        image_list = list(IMAGES)
        widths = list(WIDTHS)
        families = list(FAMILIES)
        args.full_sim = True
        args.skip_netlist = True

    RESULTS.mkdir(parents=True, exist_ok=True)
    matrix = {
        "package": "WP05",
        "pins": {
            "wp01_oracle": WP01_ORACLE_SHA,
            "wp02_rtl": WP02_RTL_SHA,
            "wp03_runner": WP03_RUNNER_SHA,
            "wp05_base": WP05_BASE_SHA,
            "historical_exact_path": {
                "pr": HISTORICAL_EXACT_PATH_PR,
                "branch": HISTORICAL_EXACT_PATH_BRANCH,
            },
            "openxc7_rev": OPENXC7_TOOLCHAIN_REV,
        },
        "cells": [],
    }
    failed = []
    for image in image_list:
        for family in families:
            for p in widths:
                rep = qualify_one(
                    image=image,
                    p=p,
                    family=family,
                    full_sim=args.full_sim,
                    netlist=not args.skip_netlist,
                )
                matrix["cells"].append(rep)
                key = f"{image}_P{p}_{family}"
                out_path = RESULTS / f"{key}.json"
                out_path.write_text(json.dumps(rep, indent=2) + "\n")
                if rep["functional_verdict"] == "fail":
                    failed.append(key)

    summary_path = RESULTS / "matrix_summary.json"
    matrix["failed"] = failed
    matrix["functional_failed"] = [
        f"{rep['image']}_P{rep['p']}_{rep['family']}"
        for rep in matrix["cells"]
        if rep.get("functional_verdict") == "fail"
    ]
    if matrix["functional_failed"]:
        matrix["overall"] = "fail"
    elif failed:
        matrix["overall"] = "pass_functional"
    else:
        matrix["overall"] = "pass"
    summary_path.write_text(json.dumps(matrix, indent=2) + "\n")
    print(json.dumps({"overall": matrix["overall"], "failed": failed}, indent=2))
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())