#!/usr/bin/env python3
"""Run EXT2 feasibility: full reimplementation vs INIT patch on historical cells."""

from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys
import time
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.content_patch import (  # noqa: E402
    patch_file,
    verify_lut_family_against_hex,
)
from fpga.matched_v2.reuse.eligibility import eligibility_check_overhead_us, eligibility_for_family  # noqa: E402
from fpga.matched_v2.reuse.historical_cells import (  # noqa: E402
    FEASIBILITY_P,
    FEASIBILITY_SEED,
    coefficient_pair_for_family,
    write_manifest,
)
from fpga.matched_v2.reuse.oracle_bridge import (  # noqa: E402
    emit_image_arg,
    expected_logical_trits_sha256,
    weights_hex_path,
)
from fpga.matched_v2.reuse.structural import fingerprints_match  # noqa: E402
from fpga.p_storage.experiment_paths import run_dir  # noqa: E402
from fpga.p_storage.memory import image_n_trits  # noqa: E402

RESULTS = ROOT / "results" / "matched_v2" / "reuse"


def _tool_check() -> dict[str, Any]:
    tools: dict[str, Any] = {}
    for name in ("yosys", "nextpnr-xilinx"):
        proc = subprocess.run(["bash", "-lc", f"command -v {name}"], capture_output=True, text=True)
        tools[name] = {"available": proc.returncode == 0, "path": proc.stdout.strip() or None}
    openxc7 = ROOT / "env" / "openxc7.sh"
    tools["openxc7_env"] = {"available": openxc7.is_file(), "path": str(openxc7)}
    return tools


def _run_one_cell(
    root: Path,
    *,
    image_id: str,
    family: str,
    attempt: str,
    private_out: Path | None,
) -> dict[str, Any]:
    style = eligibility_for_family(family)
    legacy = {
        "bram": "bram",
        "lutram": "dist",
        "init_p": "init_p",
        "init_s": "init_s",
        "logic": "logic_inferred",
    }[family]
    out = private_out or run_dir(
        root,
        p=FEASIBILITY_P,
        style=legacy,
        seed=FEASIBILITY_SEED,
        attempt=f"{attempt}_ext2",
    )
    env = os.environ.copy()
    env.update(
        {
            "S0_IMAGE_ID": image_id,
            "IMPLEMENTATION_SEED": str(FEASIBILITY_SEED),
            "IMPLEMENTATION_ATTEMPT": f"{attempt}_ext2",
            "P_SWEEP": str(FEASIBILITY_P),
            "STYLE_SWEEP": legacy,
            "RECEIPT_FORCE_OVERWRITE": "1",
            "RECEIPT_DIR": str(private_out or (RESULTS / "private_receipts")),
        }
    )
    t0 = time.perf_counter()
    log_path = out / "ext2_full_impl.log"
    out.mkdir(parents=True, exist_ok=True)
    cmd = ["bash", "-lc", f"cd {root} && fpga/box_queue/run_storage_width.sh"]
    if openxc7 := root / "env" / "openxc7.sh":
        if openxc7.is_file():
            cmd = [
                "bash",
                "-lc",
                f"cd {root} && source env/eda.sh 2>/dev/null; source env/openxc7.sh && "
                f"python3 fpga/p_storage/emit.py --image {emit_image_arg(image_id)} --p {FEASIBILITY_P} && "
                "fpga/box_queue/run_storage_width.sh",
            ]
    proc = subprocess.run(cmd, env=env, capture_output=True, text=True)
    wall = time.perf_counter() - t0
    log_path.write_text(proc.stdout + "\n--- stderr ---\n" + proc.stderr)
    routed = out / "routed.json"
    netlist = out / "netlist.json"
    return {
        "image_id": image_id,
        "family": family,
        "attempt": attempt,
        "run_dir": str(out),
        "exit_code": proc.returncode,
        "wall_s": wall,
        "label": "measured_eda" if proc.returncode == 0 and routed.is_file() else "unverified",
        "artifacts": {
            "routed_json": routed.is_file(),
            "netlist_json": netlist.is_file(),
            "fasm": (out / "routed.fasm").is_file() or (out / "chip.fasm").is_file(),
        },
    }


def compare_pair(
    root: Path,
    family: str,
    *,
    source_run: Path,
    donor_run: Path,
    report_dir: Path,
) -> dict[str, Any]:
    elig = eligibility_for_family(family)
    legacy_style = {
        "bram": "bram",
        "lutram": "dist",
        "init_p": "init_p",
        "init_s": "init_s",
    }.get(family)
    pair_report: dict[str, Any] = {
        "family": family,
        "eligibility": elig.__dict__,
        "source_run": str(source_run),
        "donor_run": str(donor_run),
    }
    src_routed = source_run / "routed.json"
    don_net = donor_run / "netlist.json"
    if not src_routed.is_file() or not don_net.is_file():
        pair_report["status"] = "blocked_missing_artifacts"
        pair_report["label"] = "unverified"
        return pair_report

    match, fa, fb = fingerprints_match(src_routed, don_net)
    pair_report["structural_match_pre_patch"] = {
        "match": match,
        "source_fp": fa,
        "donor_fp": fb,
        "label": "derived",
    }

    if not elig.eligible_for_init_patch():
        pair_report["status"] = "expected_unsupported"
        pair_report["patch_skipped"] = elig.rationale
        pair_report["label"] = "derived"
        return pair_report

    if not match:
        pair_report["status"] = "structural_mismatch"
        pair_report["label"] = "derived"
        return pair_report

    patched_path = report_dir / f"patched_{family}_P{FEASIBILITY_P}.json"
    try:
        patch_report = patch_file(src_routed, don_net, patched_path, family=family)
    except ValueError as exc:
        pair_report["status"] = "patch_failed"
        pair_report["error"] = str(exc)
        pair_report["label"] = "derived"
        return pair_report

    overhead = eligibility_check_overhead_us(
        patch_report["structural_compare_ns"],
        patch_report["patch_ns"],
    )
    pair_report["patch"] = {**patch_report, "overhead": overhead, "label": "derived"}

    n_trits = image_n_trits("PR16")
    wh = weights_hex_path("PR16")
    if family in ("init_p", "init_s", "lutram") and wh.is_file():
        try:
            gate = verify_lut_family_against_hex(
                patched_path,
                family=family,
                weights_hex=wh,
                p=FEASIBILITY_P,
                n_trits=n_trits,
            )
            pair_report["functional_init_gate"] = {**gate, "label": "measured_eda"}
            pair_report["functional_ok"] = True
        except SystemExit as exc:
            pair_report["functional_init_gate"] = {"ok": False, "error": str(exc), "label": "measured_eda"}
            pair_report["functional_ok"] = False
    else:
        pair_report["functional_init_gate"] = {
            "skipped": True,
            "reason": "BRAM/LOGIC use separate INIT decode in EXT2 phase 1",
            "label": "derived",
        }
        pair_report["functional_ok"] = None

    pair_report["donor_oracle"] = expected_logical_trits_sha256("PR16")
    pair_report["status"] = "patched"
    pair_report["label"] = "measured_eda" if pair_report.get("functional_ok") else "derived"
    return pair_report


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument(
        "--families",
        default="init_p,init_s,bram,lutram,logic",
        help="Comma-separated storage families",
    )
    ap.add_argument("--run-eda", action="store_true", help="Run full openXC7 implementation (needs toolchain)")
    ap.add_argument("--report-only", action="store_true", help="Analyze existing run dirs only")
    ap.add_argument("--source-run", type=Path, help="T16 routed attempt directory")
    ap.add_argument("--donor-run", type=Path, help="PR16 netlist attempt directory")
    args = ap.parse_args()

    RESULTS.mkdir(parents=True, exist_ok=True)
    write_manifest(ROOT / "fpga" / "matched_v2" / "reuse" / "historical_cells.json")

    families = [f.strip() for f in args.families.split(",") if f.strip()]
    report: dict[str, Any] = {
        "schema": "matched_v2_ext2_feasibility_v1",
        "toolchain": _tool_check(),
        "families": {},
        "notes": [
            "Historical linear coefficient layout; not corrected WP02 OP schedule.",
            "Never claim board measurements from this report.",
        ],
    }

    for family in families:
        src_cell, don_cell = coefficient_pair_for_family(family)
        fam_rep: dict[str, Any] = {"cells": [src_cell.to_dict(), don_cell.to_dict()]}
        if args.run_eda:
            fam_rep["full_impl"] = {
                "T16": _run_one_cell(ROOT, image_id="T16", family=family, attempt=src_cell.attempt, private_out=None),
                "PR16": _run_one_cell(ROOT, image_id="PR16", family=family, attempt=don_cell.attempt, private_out=None),
            }
        src_run = args.source_run
        don_run = args.donor_run
        if args.run_eda and "full_impl" in fam_rep:
            src_run = Path(fam_rep["full_impl"]["T16"]["run_dir"])
            don_run = Path(fam_rep["full_impl"]["PR16"]["run_dir"])
        if src_run and don_run:
            fam_rep["comparison"] = compare_pair(
                ROOT,
                family,
                source_run=src_run,
                donor_run=don_run,
                report_dir=RESULTS / "patched",
            )
        else:
            fam_rep["comparison"] = {
                "status": "pending_artifacts",
                "repro": (
                    f"python3 -m fpga.matched_v2.reuse.run_feasibility --run-eda --families {family}"
                ),
                "label": "unverified",
            }
        report["families"][family] = fam_rep

    out_path = RESULTS / "feasibility_report.json"
    out_path.write_text(json.dumps(report, indent=2, sort_keys=True) + "\n")
    print(json.dumps({"wrote": str(out_path), "tools": report["toolchain"]}, indent=2))


if __name__ == "__main__":
    main()