#!/usr/bin/env python3
"""Run EXT2 feasibility: WP03 full route vs INIT patch (T16 parent, PR16 donor)."""

from __future__ import annotations

import argparse
import json
import subprocess
import sys
import time
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.content_patch import content_maps_equal, patch_file  # noqa: E402
from fpga.matched_v2.reuse.eligibility import eligibility_check_overhead_us, eligibility_for_family  # noqa: E402
from fpga.matched_v2.reuse.historical_cells import FEASIBILITY_P, FEASIBILITY_SEED, write_manifest  # noqa: E402
from fpga.matched_v2.reuse.oracle_bridge import expected_logical_trits_sha256  # noqa: E402
from fpga.matched_v2.reuse.structural import (  # noqa: E402
    CROSS_IMAGE_EXCLUDE_CELLS,
    fingerprints_match,
    load_json,
)
from fpga.matched_v2.reuse.time_parse import parse_time_verbose, read_receipt_timing  # noqa: E402
from fpga.matched_v2.reuse.wp03_runner import (  # noqa: E402
    FEASIBILITY_P as P,
    run_wp03_single,
    toolchain_env,
    WP03_SHA,
)

RESULTS = ROOT / "results" / "matched_v2" / "reuse"
RUNS = RESULTS / "eda_runs_wp03"
FAMILIES_DEFAULT = ("bram", "lutram", "init_p", "init_s", "logic")


def _tool_check() -> dict[str, Any]:
    env = toolchain_env()
    proc = subprocess.run(
        ["bash", "-lc", "source \"$OPENXC7_ENV\" && command -v yosys && command -v nextpnr-xilinx && test -f \"$CHIPDB\" && echo ok"],
        env=env,
        capture_output=True,
        text=True,
    )
    lines = [ln for ln in proc.stdout.strip().splitlines() if ln]
    return {
        "wp03_worktree_sha": WP03_SHA,
        "closure": "matched_v2",
        "yosys": lines[0] if len(lines) > 0 else None,
        "nextpnr_xilinx": lines[1] if len(lines) > 1 else None,
        "chipdb_ok": lines[2] == "ok" if len(lines) > 2 else False,
        "openxc7_rev": "68a64b2137d6229599ae149f43c8dfa43235cd26",
        "label": "measured_eda" if proc.returncode == 0 else "unverified",
    }


def _verify_functional(
    patched_path: Path,
    donor_netlist: Path,
    *,
    family: str,
    patch_report: dict[str, Any],
) -> dict[str, Any]:
    """INIT fields on patched (mod,cell) keys must match donor synthesis netlist."""
    from fpga.matched_v2.reuse.content_patch import _content_map  # noqa: WPS433

    patched = load_json(patched_path)
    donor = load_json(donor_netlist)
    pa = _content_map(patched)
    pb = _content_map(donor)
    missing = patch_report.get("missing_donor_cells_in_source") or []
    mismatches: list[str] = []
    for key in sorted(pb):
        if key not in pa:
            continue
        if pa[key] != pb[key]:
            mismatches.append(f"{key[0]}.{key[1]}")
    patched_keys = patch_report.get("patched_cells", 0)
    ok = not mismatches and not missing
    return {
        "patched_init_fields": patch_report.get("patched_init_fields"),
        "donor_cells_with_init": patch_report.get("donor_cells_with_init"),
        "missing_donor_cells_in_routed_parent": len(missing),
        "missing_sample": missing[:20],
        "content_mismatch_on_shared_cells": mismatches[:20],
        "content_mismatch_count": len(mismatches),
        "functional_ok": ok if family != "logic" else None,
        "donor_oracle": expected_logical_trits_sha256("PR16", layout="matched_v2_wp02"),
        "note": "shared (mod,cell) INIT keys in PR16 routed.json must match T16-after-patch",
        "label": "measured_eda",
    }


def _wall_s_from_status_summary(run_dir: Path) -> float | None:
    summary_path = run_dir / "status_summary.json"
    if not summary_path.is_file():
        return None
    summary = json.loads(summary_path.read_text())
    stages = {s["name"]: s for s in summary.get("stages", [])}
    y = stages.get("yosys", {}).get("wall_s")
    n = stages.get("nextpnr", {}).get("wall_s")
    if y is None or n is None:
        return None
    return float(y) + float(n)


def compare_pair(
    family: str,
    *,
    source_run: Path,
    donor_run: Path,
    pr16_full: dict[str, Any],
    t16_full: dict[str, Any],
    report_dir: Path,
    rerun_patched_timing: bool = True,
) -> dict[str, Any]:
    elig = eligibility_for_family(family)
    pair: dict[str, Any] = {
        "family": family,
        "eligibility": {
            "reuse_class": elig.reuse_class,
            "eligible": elig.eligible_for_init_patch(),
            "rationale": elig.rationale,
        },
        "source_run": str(source_run),
        "donor_run": str(donor_run),
    }
    src_routed = source_run / "routed.json"
    src_net = source_run / "netlist.json"
    don_net = donor_run / "netlist.json"
    don_routed = donor_run / "routed.json"
    if not src_routed.is_file() or not don_net.is_file() or not src_net.is_file() or not don_routed.is_file():
        pair["status"] = "blocked_missing_artifacts"
        pair["label"] = "unverified"
        return pair

    match, fa, fb = fingerprints_match(
        src_net, don_net, exclude_cells=CROSS_IMAGE_EXCLUDE_CELLS
    )
    pair["structural_compare_artifact"] = (
        "synthesis_netlist.json (INIT/content scrubbed; excludes cells "
        f"{list(CROSS_IMAGE_EXCLUDE_CELLS)})"
    )
    pair["structural_match_pre_patch"] = {
        "match": match,
        "source_fp": fa,
        "donor_fp": fb,
        "label": "derived",
    }

    if not elig.eligible_for_init_patch():
        pair["status"] = "expected_unsupported"
        pair["label"] = "derived"
        return pair
    if not match:
        pair["status"] = "structural_mismatch"
        pair["label"] = "derived"
        return pair

    p_run = FEASIBILITY_P
    meta_path = donor_run / "cell_meta.json"
    if meta_path.is_file():
        meta_doc = json.loads(meta_path.read_text())
        p_run = int(meta_doc.get("p", p_run))
    pair["p"] = p_run

    patched_path = report_dir / f"patched_{family}_T16_to_PR16_P{p_run}.json"
    t_patch = time.perf_counter()
    try:
        patch_report = patch_file(
            src_routed,
            don_routed,
            patched_path,
            family=family,
            source_netlist=src_net,
            donor_netlist=don_net,
        )
    except ValueError as exc:
        pair["status"] = "patch_failed"
        pair["error"] = str(exc)
        pair["label"] = "derived"
        return pair
    patch_wall = time.perf_counter() - t_patch
    from fpga.matched_v2.reuse.reviewer_verify import run_full_reviewer_suite  # noqa: E402

    reviewer = run_full_reviewer_suite(
        parent_run=source_run,
        donor_run=donor_run,
        family=family,
        p=p_run,
        parent_image="T16",
        donor_image="PR16",
        out_dir=report_dir / "reviewer",
        rerun_patched_timing=rerun_patched_timing,
    )
    overhead = eligibility_check_overhead_us(
        patch_report["structural_compare_ns"],
        patch_report["patch_ns"],
    )

    def _route_wall(run: Path, meta: dict[str, Any]) -> float | None:
        w = meta.get("implementation_wall_s")
        if w is not None:
            return float(w)
        y = parse_time_verbose(run / "yosys.time").get("wall_s")
        n = parse_time_verbose(run / "nextpnr.time").get("wall_s")
        if y is not None or n is not None:
            return round((y or 0) + (n or 0), 3)
        return None

    pr16_wall = _route_wall(donor_run, pr16_full)
    t16_wall = _route_wall(source_run, t16_full)
    verify_wall = float(reviewer.get("verification_wall_s") or 0)
    patched_reroute = (reviewer.get("timing") or {}).get("patched_netlist_reroute") or {}
    reroute_wall = patched_reroute.get("patched_netlist_reroute_wall_s")
    if reroute_wall is None and patched_reroute.get("reroute_reused_from_cache"):
        reroute_wall = 0.0
    end_to_end_reuse = round(patch_wall + verify_wall + float(reroute_wall or 0), 3)
    saved = round(pr16_wall - end_to_end_reuse, 3) if pr16_wall is not None else None

    t16_rec = Path(t16_full["receipt_path"]) if t16_full.get("receipt_path") else None
    pr16_rec = Path(pr16_full["receipt_path"]) if pr16_full.get("receipt_path") else None
    t16_timing = read_receipt_timing(t16_rec) if t16_rec and t16_rec.is_file() else {}
    pr16_timing = read_receipt_timing(pr16_rec) if pr16_rec and pr16_rec.is_file() else {}

    pair["patch"] = {
        **patch_report,
        "patch_wall_s": round(patch_wall, 4),
        "patch_wall_s_label": "measured_eda",
        "overhead_us": overhead,
        "patched_json": str(patched_path),
        "label": "measured_eda",
    }
    pair["reviewer_verification"] = reviewer
    pair["functional"] = {
        "functional_ok": reviewer.get("functional_ok"),
        "method": "FASM placement+INIT, WP01 checkpoint chain, scoreboard (see reviewer_verification)",
        "label": reviewer.get("label", "derived"),
    }
    pair["wall_time_compare"] = {
        "t16_full_route_s": t16_wall,
        "pr16_full_route_s": pr16_wall,
        "init_patch_only_s": round(patch_wall, 4),
        "reviewer_verification_s": round(verify_wall, 4),
        "patched_netlist_reroute_s": reroute_wall,
        "end_to_end_reuse_s": end_to_end_reuse,
        "time_saved_vs_pr16_full_s": saved,
        "savings_note": "PR16 full synth+route minus patch + reviewer verify + optional INIT-patched netlist reroute",
        "label": "measured_eda",
    }
    pair["timing_compare"] = {
        "t16_routed_fmax_mhz": t16_timing.get("routed_fmax_mhz"),
        "pr16_routed_fmax_mhz": pr16_timing.get("routed_fmax_mhz"),
        "fmax_delta_mhz": (
            round(float(pr16_timing["routed_fmax_mhz"]) - float(t16_timing["routed_fmax_mhz"]), 3)
            if t16_timing.get("routed_fmax_mhz") and pr16_timing.get("routed_fmax_mhz")
            else None
        ),
        "label": "nextpnr_timed",
    }
    pair["resource_compare"] = {
        "t16_slice_lutx": t16_timing.get("slice_lutx"),
        "pr16_slice_lutx": pr16_timing.get("slice_lutx"),
        "label": "measured_eda",
    }
    pair["status"] = "ok" if reviewer.get("functional_ok") else "functional_mismatch"
    pair["label"] = "measured_eda"
    return pair


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--families", default=",".join(FAMILIES_DEFAULT))
    ap.add_argument("--run-eda", action="store_true")
    ap.add_argument("--report-only", action="store_true")
    args = ap.parse_args()

    RESULTS.mkdir(parents=True, exist_ok=True)
    write_manifest(ROOT / "fpga/matched_v2/reuse/historical_cells.json")

    tools = _tool_check()
    if args.run_eda and not tools.get("chipdb_ok"):
        print(json.dumps({"error": "toolchain missing", "tools": tools}, indent=2), file=sys.stderr)
        sys.exit(2)

    families = [f.strip() for f in args.families.split(",") if f.strip()]
    report: dict[str, Any] = {
        "schema": "matched_v2_ext2_feasibility_v2",
        "recorded_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "toolchain": tools,
        "runner": {
            "wp03_commit": WP03_SHA,
            "script": "fpga/matched_v2/runner/run_matched_cell.sh",
            "closure": "matched_v2 WP02",
            "candidate_label": "EXT2 coefficient-reuse feasibility",
            "p": P,
            "seed": FEASIBILITY_SEED,
            "device": "xc7a200tsbg484-1",
        },
        "families": {},
        "verdict_summary": {},
    }

    for family in families:
        fam: dict[str, Any] = {"family": family}
        if args.run_eda:
            out = RUNS / family
            fam["t16_route"] = run_wp03_single(
                image_id="T16",
                family=family,
                out_root=out,
                attempt_id=f"ext2_t16_{family}_s{FEASIBILITY_SEED}",
            )
            fam["pr16_full"] = run_wp03_single(
                image_id="PR16",
                family=family,
                out_root=out,
                attempt_id=f"ext2_pr16_{family}_s{FEASIBILITY_SEED}",
            )
            src_run = Path(fam["t16_route"]["attempt_dir"])
            don_run = Path(fam["pr16_full"]["attempt_dir"])
            fam["comparison"] = compare_pair(
                family,
                source_run=src_run,
                donor_run=don_run,
                pr16_full=fam["pr16_full"],
                t16_full=fam["t16_route"],
                report_dir=RESULTS / "patched_wp03",
            )
        elif args.report_only:
            out = RUNS / family
            src = out / f"T16_OP_{family}_P{P}__seed{FEASIBILITY_SEED}" / f"ext2_t16_{family}_s{FEASIBILITY_SEED}"
            don = out / f"PR16_OP_{family}_P{P}__seed{FEASIBILITY_SEED}" / f"ext2_pr16_{family}_s{FEASIBILITY_SEED}"
            if src.is_dir() and don.is_dir():
                t16_wall = _wall_s_from_status_summary(src)
                pr16_wall = _wall_s_from_status_summary(don)
                fam["comparison"] = compare_pair(
                    family,
                    source_run=src,
                    donor_run=don,
                    pr16_full={"implementation_wall_s": pr16_wall},
                    t16_full={
                        "implementation_wall_s": t16_wall,
                        "receipt_path": str(
                            src / "receipt_publish" / f"p_storage_P8_{family}_s7_ext2_t16_{family}_s7.json"
                        ),
                    },
                    report_dir=RESULTS / "patched_wp03",
                )
            else:
                fam["comparison"] = {"status": "pending_artifacts", "label": "unverified"}
        report["families"][family] = fam
        cmp = fam.get("comparison") or {}
        report["verdict_summary"][family] = {
            "status": cmp.get("status"),
            "structural_match": (cmp.get("structural_match_pre_patch") or {}).get("match"),
            "functional_ok": (cmp.get("functional") or {}).get("functional_ok"),
            "time_saved_vs_pr16_full_s": (cmp.get("wall_time_compare") or {}).get(
                "time_saved_vs_pr16_full_s"
            ),
            "label": cmp.get("label", "unverified"),
        }

    out_path = RESULTS / "feasibility_report.json"
    out_path.write_text(json.dumps(report, indent=2, sort_keys=True) + "\n")
    print(json.dumps({"wrote": str(out_path), "verdict_summary": report["verdict_summary"]}, indent=2))


if __name__ == "__main__":
    main()