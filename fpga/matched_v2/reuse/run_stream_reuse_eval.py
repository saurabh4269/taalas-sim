#!/usr/bin/env python3
"""Nonzero-edit cross-stream reuse: patch T16 parent route to target images (B2Q, WP04)."""

from __future__ import annotations

import argparse
import json
import sys
import time
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.box_queue.route_log import analyze_nextpnr_log
from fpga.matched_v2.reuse.content_patch import patch_file
from fpga.matched_v2.reuse.decode_words import digest_words_canonical, load_words_hex
from fpga.matched_v2.reuse.fasm_coefficient import (
    patch_parent_fasm_from_donor_coefficients,
)
from fpga.matched_v2.reuse.patched_hardware import read_op_words_from_patched_routed
from fpga.matched_v2.reuse.patched_timing import retime_patched_netlist
from fpga.matched_v2.reuse.wp03_runner import (
    FEASIBILITY_SEED as DEFAULT_SEED,
    attempt_dir_for,
    run_wp03_single,
)

RESULTS = ROOT / "results" / "matched_v2" / "reuse"
PARENT_IMAGE = "T16"
FAMILY = "init_p"
DEFAULT_TARGETS: dict[str, dict[int, str]] = {
    "B2Q": {
        8: "a242315882c3f03792b31f1f8e54d27eebd7f149877639107ecdecb747ace93c",
        64: "6615e052424415b776e0a12e2bfbcd711ca3f5304c25d27d392c705f2c158673",
    },
    "REARRANGED_SYNTHETIC": {
        8: "6e4f0c74b2850356340eb1b0ecdbcce3095f8cc7900bbb154658d22f6bf2902c",
        64: "76b1f1f39609e5bed6969f685f0622c096bb66eda2ca50dae46a50aca8f50e36",
    },
}


def _failure_receipt(out: Path, *, reason: str, detail: dict[str, Any]) -> dict[str, Any]:
    doc = {
        "schema": "matched_v2_ext2_stream_reuse_failure_v1",
        "status": "failed",
        "reason": reason,
        "detail": detail,
        "recorded_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "label": "measured_eda",
    }
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")
    return doc


def _timing_from_run(run_dir: Path) -> dict[str, Any]:
    log = run_dir / "nextpnr.log"
    rec: dict[str, Any] = {"label": "unverified"}
    if not log.is_file():
        return rec
    analyzed = analyze_nextpnr_log(
        log.read_text(errors="replace"),
        target_mhz=100.0,
        routed_json_path=run_dir / "routed.json",
        exit_code=0,
    )
    rec.update(
        {
            "routed_fmax_mhz": analyzed.get("routed_fmax_mhz"),
            "timing_met": analyzed.get("timing_met"),
            "slice_lutx": analyzed.get("slice_lutx"),
            "label": "nextpnr_timed",
        }
    )
    summary = run_dir / "status_summary.json"
    if summary.is_file():
        stages = {s["name"]: s for s in json.loads(summary.read_text()).get("stages", [])}
        y = stages.get("yosys", {}).get("wall_s")
        n = stages.get("nextpnr", {}).get("wall_s")
        if y is not None and n is not None:
            rec["full_route_wall_s"] = round(float(y) + float(n), 3)
            rec["full_route_wall_s_label"] = "measured_eda"
    return rec


def evaluate_target(
    *,
    target_image: str,
    expected_op_digest: str,
    p: int,
    seed: int,
    parent_run: Path,
    out_root: Path,
    run_full_route: bool,
    run_reroute: bool,
) -> dict[str, Any]:
    family = FAMILY
    out_root.mkdir(parents=True, exist_ok=True)
    result_path = out_root / f"stream_reuse_{target_image}_P{p}_s{seed}.json"
    fail_path = out_root / f"stream_reuse_{target_image}_P{p}_s{seed}_FAILURE.json"

    donor_attempt = f"ext2_target_{target_image.lower()}_s{seed}"
    donor_root = RESULTS / "eda_stream_targets" / family
    donor_run = attempt_dir_for(donor_root, target_image, family, donor_attempt, p=p, seed=seed)

    t_full = time.perf_counter()
    if run_full_route or not (donor_run / "routed.json").is_file():
        route_rep = run_wp03_single(
            image_id=target_image,
            family=family,
            out_root=donor_root,
            attempt_id=donor_attempt,
            candidate_label=f"EXT2 stream reuse target {target_image}",
            p=p,
            seed=seed,
            source_sha=None,
        )
        if route_rep.get("terminal_status") != "qualified":
            return _failure_receipt(
                fail_path,
                reason="target_full_route_not_qualified",
                detail={"route": route_rep},
            )
    full_route_wall = time.perf_counter() - t_full
    donor_timing = _timing_from_run(donor_run)

    meta = json.loads((donor_run / "cell_meta.json").read_text())
    depth = int(meta["depth_words"])
    donor_hex = donor_run / "gen" / "weight_words.hex"
    if not donor_hex.is_file():
        return _failure_receipt(fail_path, reason="missing_donor_hex", detail={"donor_run": str(donor_run)})

    t_patch = time.perf_counter()
    report_dir = out_root / "artifacts" / f"{target_image}_P{p}_s{seed}"
    report_dir.mkdir(parents=True, exist_ok=True)
    patched_json = report_dir / f"patched_T16_to_{target_image}_P{p}.json"
    patched_fasm = report_dir / f"patched_T16_to_{target_image}_P{p}.fasm"
    try:
        patch_rep = patch_file(
            parent_run / "routed.json",
            donor_run / "routed.json",
            patched_json,
            family=family,
            source_netlist=parent_run / "netlist.json",
            donor_netlist=donor_run / "netlist.json",
        )
    except ValueError as exc:
        return _failure_receipt(
            fail_path,
            reason="json_patch_failed",
            detail={
                "error": str(exc),
                "timing": {
                    "parent_full_route": _timing_from_run(parent_run),
                    "target_full_route": donor_timing,
                    "target_full_route_wall_measured_s": round(full_route_wall, 3),
                },
            },
        )
    patch_wall = time.perf_counter() - t_patch

    fasm_rep = patch_parent_fasm_from_donor_coefficients(
        parent_run / "routed.fasm",
        donor_run / "routed.fasm",
        patched_fasm,
    )
    writes = int(fasm_rep.get("patched_init_feature_writes") or 0)
    if writes == 0:
        return _failure_receipt(
            fail_path,
            reason="zero_fasm_feature_writes",
            detail={"fasm": fasm_rep, "json_patch": patch_rep},
        )
    if not fasm_rep.get("target_coefficient_readback_ok"):
        return _failure_receipt(
            fail_path,
            reason="fasm_readback_mismatch",
            detail={"fasm": fasm_rep},
        )

    words_rep = read_op_words_from_patched_routed(
        patched_json, family=family, p=p, depth_words=depth
    )
    hex_words = load_words_hex(donor_hex)[:depth]
    decoded = words_rep.get("words") or []
    stream_ok = (
        words_rep.get("ok")
        and len(decoded) >= depth
        and decoded[:depth] == hex_words
    )
    op_digest_ok = digest_words_canonical(decoded[:depth], p) == meta.get("word_digest")
    if not stream_ok or not op_digest_ok:
        return _failure_receipt(
            fail_path,
            reason="patched_primitive_readback_mismatch",
            detail={
                "words_rep": words_rep,
                "word_digest_match": op_digest_ok,
                "first_mismatch_word": next(
                    (i for i, (a, b) in enumerate(zip(decoded[:depth], hex_words)) if a != b),
                    None,
                ),
            },
        )

    donor_op_digest = str(meta.get("op_stream_digest") or "")
    if not donor_op_digest:
        return _failure_receipt(fail_path, reason="missing_op_stream_digest", detail={"meta": meta})
    digest_match = (
        expected_op_digest == "unverified"
        or donor_op_digest == expected_op_digest
        or donor_op_digest.startswith(expected_op_digest[:8])
    )
    if not digest_match:
        return _failure_receipt(
            fail_path,
            reason="scheduled_op_digest_mismatch",
            detail={"expected": expected_op_digest, "donor": donor_op_digest},
        )

    reroute: dict[str, Any] = {"skipped": True, "label": "derived"}
    if run_reroute:
        t_reroute = time.perf_counter()
        reroute = retime_patched_netlist(
            parent_run=parent_run,
            donor_run=donor_run,
            family=family,
            out_dir=report_dir / "patched_timing",
        )
        reroute["patched_netlist_reroute_wall_s_measured"] = round(time.perf_counter() - t_reroute, 3)

    parent_timing = _timing_from_run(parent_run)
    doc: dict[str, Any] = {
        "schema": "matched_v2_ext2_stream_reuse_v1",
        "status": "ok",
        "label": "measured_eda",
        "parent_image": PARENT_IMAGE,
        "target_image": target_image,
        "family": family,
        "p": p,
        "seed": seed,
        "expected_scheduled_op_digest_prefix": expected_op_digest[:16],
        "expected_scheduled_op_digest_match": digest_match,
        "parent_run": str(parent_run),
        "donor_full_route_run": str(donor_run),
        "patch": {
            **patch_rep,
            "patch_wall_s": round(patch_wall, 4),
            "patched_json": str(patched_json),
            "patched_fasm": str(patched_fasm),
            "label": "measured_eda",
        },
        "fasm": {**fasm_rep, "label": "measured_eda"},
        "primitive_readback": {
            "ok": True,
            "word_digest": meta.get("word_digest"),
            "method": words_rep.get("method"),
            "label": "simulated",
        },
        "timing": {
            "parent_full_route": parent_timing,
            "target_full_route": donor_timing,
            "target_full_route_wall_measured_s": round(full_route_wall, 3),
            "patched_netlist_reroute": reroute,
            "label": "nextpnr_timed",
        },
        "recorded_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
    }
    result_path.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")
    return doc


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--p", type=int, default=8)
    ap.add_argument("--seed", type=int, default=DEFAULT_SEED)
    ap.add_argument("--targets", default=",".join(DEFAULT_TARGETS))
    ap.add_argument("--skip-full-route", action="store_true")
    ap.add_argument("--skip-reroute", action="store_true")
    ap.add_argument("--p64-if-p8-ok", action="store_true", default=True)
    args = ap.parse_args()

    parent_run = attempt_dir_for(
        RESULTS / "eda_runs_wp03" / FAMILY,
        PARENT_IMAGE,
        FAMILY,
        f"ext2_t16_{FAMILY}_s{args.seed}",
        p=args.p,
        seed=args.seed,
    )
    if not (parent_run / "routed.fasm").is_file():
        print(json.dumps({"error": "missing T16 parent artifacts", "path": str(parent_run)}), file=sys.stderr)
        sys.exit(2)

    out_root = RESULTS / "stream_reuse_eval"
    targets: list[tuple[str, str]] = []
    for raw in args.targets.split(","):
        name = raw.strip().upper()
        if name not in DEFAULT_TARGETS:
            raise SystemExit(f"unknown target {name!r}")
        dig = DEFAULT_TARGETS[name].get(args.p, "unverified")
        targets.append((name, dig))

    summary: dict[str, Any] = {"p": args.p, "seed": args.seed, "cells": {}}
    all_ok = True
    for name, dig in targets:
        rep = evaluate_target(
            target_image=name,
            expected_op_digest=dig,
            p=args.p,
            seed=args.seed,
            parent_run=parent_run,
            out_root=out_root,
            run_full_route=not args.skip_full_route,
            run_reroute=not args.skip_reroute,
        )
        summary["cells"][name] = {"status": rep.get("status"), "fasm_writes": (rep.get("fasm") or {}).get("patched_init_feature_writes")}
        if rep.get("status") != "ok":
            all_ok = False

    if args.p64_if_p8_ok and all_ok and args.p == 8:
        parent64 = attempt_dir_for(
            RESULTS / "eda_runs_wp03" / FAMILY,
            PARENT_IMAGE,
            FAMILY,
            f"ext2_t16_{FAMILY}_s{args.seed}",
            p=64,
            seed=args.seed,
        )
        if (parent64 / "routed.fasm").is_file():
            summary["p64"] = {}
            for name, _dig in targets:
                dig64 = DEFAULT_TARGETS[name].get(64, "unverified")
                rep = evaluate_target(
                    target_image=name,
                    expected_op_digest=dig64,
                    p=64,
                    seed=args.seed,
                    parent_run=parent64,
                    out_root=out_root / "P64",
                    run_full_route=not args.skip_full_route,
                    run_reroute=not args.skip_reroute,
                )
                summary["p64"][name] = rep.get("status")
                if rep.get("status") != "ok":
                    all_ok = False
        else:
            summary["p64"] = {"status": "skipped_missing_parent_p64"}

    summary_path = out_root / f"stream_reuse_summary_P{args.p}_s{args.seed}.json"
    summary["all_ok"] = all_ok
    summary_path.write_text(json.dumps(summary, indent=2) + "\n")
    print(json.dumps({"wrote": str(summary_path), "summary": summary}, indent=2))
    sys.exit(0 if all_ok else 1)


if __name__ == "__main__":
    main()