#!/usr/bin/env python3
"""Write results/p_storage_P{P}_{style}.json (taalas-experiment-v2)."""

from __future__ import annotations

import argparse
import json
import re
import sys
import uuid
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))

from eval.receipts import SCHEMA_V2, count_distributed_and_srl, validate_receipt  # noqa: E402
from fpga.box_queue.clock_manifest import target_mhz_from_period_ns  # noqa: E402
from fpga.box_queue.manifest import build as input_manifest  # noqa: E402
from fpga.box_queue.route_log import analyze_nextpnr_files  # noqa: E402
from fpga.parse_xilinx_stat import load_cells  # noqa: E402
from eval.experiment_integrity import (  # noqa: E402
    apply_integrity_fields,
    enrich_inputs_manifest,
    infer_pack_completed,
    tool_binaries_record,
)
from fpga.p_storage.experiment_paths import assert_receipt_dest_unused  # noqa: E402
from fpga.p_storage.physical_census import analyze_run_artifacts  # noqa: E402
from fpga.p_storage.verify_ooc_datapath import analyze_ooc_datapath  # noqa: E402

MACRO_TRITS = 2048
LUT_CELLS = ("LUT1", "LUT2", "LUT3", "LUT4", "LUT5", "LUT6", "LUT6_2")
FF_CELLS = ("FDRE", "FDCE", "FDPE", "FDSE", "FDRECE", "FDE")


def _read_time_txt(path: Path) -> dict[str, Any]:
    if not path.is_file():
        return {}
    text = path.read_text(errors="replace")
    out: dict[str, Any] = {}
    m = re.search(r"Elapsed \(wall clock\) time.*?: ([0-9:]+)", text)
    if m:
        parts = [int(x) for x in m.group(1).split(":")]
        while len(parts) < 3:
            parts.insert(0, 0)
        h, mn, s = parts[-3], parts[-2], parts[-1]
        out["wall_s"] = h * 3600 + mn * 60 + s
    m = re.search(r"Maximum resident set size \(kbytes\): (\d+)", text)
    if m:
        out["peak_rss_kib"] = int(m.group(1))
    return out


def _pack_lutx(nextpnr_log: Path | None) -> tuple[int | None, str]:
    if nextpnr_log is None or not nextpnr_log.is_file():
        return None, "unverified"
    text = nextpnr_log.read_text(errors="replace")
    m = re.search(r"SLICE_LUTX:\s*(\d+)", text)
    if m:
        return int(m.group(1)), "measured_eda"
    m = re.search(r"Slice LUTs\*?\s+(\d+)", text)
    if m:
        return int(m.group(1)), "measured_eda"
    return None, "unverified"


def build_receipt(
    *,
    style: str,
    p: int,
    dest: Path,
    out_dir: Path,
    synth_exit: int,
    nextpnr_exit: int | None,
    period_ns: float,
    image_id: str,
    partition: str,
    experiment_id: str = "E01",
    implementation_seed: int = 1,
    attempt_id: str | None = None,
    wire_overuse: int | None = None,
    failure_class: str | None = None,
    macro_trits: int | None = None,
    device: str = "xc7a200t-sbg484-1",
    series_id: str = "openxc7_sbg484_p_sweep",
    inputs_root: Path | None = None,
) -> dict[str, Any]:
    out_dir = Path(out_dir)
    manifest_root = (inputs_root or ROOT).resolve()
    cells, parse_how = load_cells(out_dir)
    lut_cells = sum(cells.get(c, 0) for c in LUT_CELLS)
    ff = sum(cells.get(c, 0) for c in FF_CELLS)
    r36 = cells.get("RAMB36E1", 0)
    r18 = cells.get("RAMB18E1", 0)
    slice_lutx, lutx_label = _pack_lutx(out_dir / "nextpnr.log")
    target_mhz = target_mhz_from_period_ns(period_ns)

    from fpga.p_storage.memory import image_n_trits  # noqa: WPS433

    macro_n_datapath = int(macro_trits if macro_trits is not None else image_n_trits(image_id))

    datapath_metrics: dict[str, Any] = {}
    netlist_path = out_dir / "netlist.json"
    if netlist_path.is_file():
        try:
            design = json.loads(netlist_path.read_text())
            dp = analyze_ooc_datapath(
                design, style=style, p=p, n_trits=macro_n_datapath
            )
            datapath_metrics = {
                "weight_init_leaves": dp.weight_init_leaves,
                "expected_weight_init_leaves": dp.expected_weight_init_leaves,
                "lut6_total_yosys": dp.lut6_total,
                "lut6_2_total_yosys": dp.lut6_2_total,
                "ramb18_yosys_gate": dp.ramb18_total,
                "ramb36_yosys_gate": dp.ramb36_total,
                "distributed_ram_yosys_gate": dp.distributed_ram_total,
                "datapath_gate_ok": dp.ok,
            }
        except (json.JSONDecodeError, OSError):
            pass

    route_evidence: dict[str, Any] = {}
    np_exit = nextpnr_exit if nextpnr_exit is not None else synth_exit
    if (out_dir / "nextpnr.log").is_file():
        route_evidence = analyze_nextpnr_files(
            out_dir / "nextpnr.log",
            target_mhz=target_mhz,
            routed_json=out_dir / "routed.json",
            exit_code=np_exit,
        )
    elif wire_overuse is not None:
        route_evidence["wire_overuse"] = wire_overuse

    if wire_overuse is not None and route_evidence.get("wire_overuse") is None:
        route_evidence["wire_overuse"] = wire_overuse

    synth_time = _read_time_txt(out_dir / "yosys.time")
    route_time = _read_time_txt(out_dir / "nextpnr.time")

    synth_completed = synth_exit == 0 and (out_dir / "netlist.json").is_file()
    route_completed = bool(route_evidence.get("route_completed"))
    pack_completed = infer_pack_completed(
        out_dir,
        synth_completed=synth_completed,
        route_completed=route_completed,
    )
    route_legal = route_evidence.get("route_legal")
    timing_met = route_evidence.get("timing_met")

    fc = failure_class or route_evidence.get("failure_class")
    if not synth_completed:
        fc = fc or ("mapping_failure" if style == "bram" and synth_exit != 0 else "synthesis_failure")
    elif failure_class == "memory_cap":
        fc = "memory_cap"
    elif route_completed and timing_met is False:
        fc = "timing_miss"
    elif route_completed and fc in (None, "tooling_failure"):
        fc = None if timing_met else fc

    exit_code = np_exit if nextpnr_exit is not None else synth_exit

    if fc in ("memory_cap", "synthesis_failure", "mapping_failure"):
        run_label = "censored"
    elif route_completed:
        run_label = "measured_eda"
    elif synth_completed and slice_lutx is not None:
        run_label = "measured_eda"
    else:
        run_label = "unverified"

    census = analyze_run_artifacts(
        out_dir,
        synth_completed=synth_completed,
        route_completed=route_completed,
        wire_overuse=route_evidence.get("wire_overuse") if route_evidence else wire_overuse,
    )

    dist_srl = count_distributed_and_srl(cells)
    rel_source = str(dest.relative_to(ROOT)) if dest.is_relative_to(ROOT) else str(dest)
    from eval.s0_matrix import s0_configuration_id  # noqa: WPS433
    from fpga.p_storage.memory import image_logical_digest, image_n_trits  # noqa: WPS433

    macro_n = int(macro_trits if macro_trits is not None else image_n_trits(image_id))
    cfg_id = s0_configuration_id(image_id=image_id, style=style, p=p)
    cell_meta_path = out_dir / "cell_meta.json"
    cell_meta: dict[str, Any] = {}
    if cell_meta_path.is_file():
        cell_meta = json.loads(cell_meta_path.read_text())
    logical_digest = image_logical_digest(image_id)
    if cell_meta.get("loaded_memory_sha256"):
        logical_digest = str(cell_meta["loaded_memory_sha256"])
    elif cell_meta.get("word_digest"):
        logical_digest = str(cell_meta["word_digest"])
    if attempt_id is None:
        attempt_id = f"{cfg_id}::seed{implementation_seed}::{uuid.uuid4().hex[:12]}"

    preroute = route_evidence.get("preroute_fmax_mhz")
    routed_fmax = route_evidence.get("routed_fmax_mhz")

    stages: dict[str, Any] = {
        "synthesis": {
            "status": "pass" if synth_completed else "fail",
            "completed": synth_completed,
            "valid": synth_completed,
            "exit_code": synth_exit,
            "wall_s": synth_time.get("wall_s"),
            "peak_rss_kib": synth_time.get("peak_rss_kib"),
        },
        "routing": {
            "status": "pass" if route_completed else ("not_applicable" if not synth_completed else "fail"),
            "completed": route_completed,
            "valid": route_completed and route_legal is True,
            "exit_code": nextpnr_exit,
            "wall_s": route_time.get("wall_s"),
            "peak_rss_kib": route_time.get("peak_rss_kib"),
        },
        "timing": {
            "status": (
                "pass"
                if timing_met
                else "fail"
                if timing_met is False
                else "not_applicable"
                if not route_completed
                else "censored"
            ),
            "completed": route_completed,
            "valid": timing_met is not None,
            "exit_code": nextpnr_exit,
        },
    }

    receipt: dict[str, Any] = {
        "schema_version": SCHEMA_V2,
        "series_id": series_id,
        "experiment_id": experiment_id,
        "configuration_id": cfg_id,
        "configuration_sha256": None,
        "config_digest": None,
        "image_id": image_id,
        "image_sha256": logical_digest,
        "logical_trits_sha256": logical_digest,
        "loaded_memory_sha256": cell_meta.get("loaded_memory_sha256"),
        "word_digest": cell_meta.get("word_digest"),
        "op_stream_digest": cell_meta.get("op_stream_digest"),
        "attempt_id": attempt_id,
        "parent_attempt_id": None,
        "partition": partition,
        "source_partition": None,
        "fit_eligible": False,
        "fit_rejection_reason": None,
        "clock_cohort": "OOC_100MHz",
        "created_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "seed": {"implementation": implementation_seed},
        "strategy_id": "openxc7_ooc_default",
        "storage_style": style,
        "read_parallelism_p": p,
        "macro_trits": macro_n,
        "device": device,
        "label": run_label,
        "source": rel_source,
        "inputs": enrich_inputs_manifest(input_manifest(manifest_root), root=manifest_root),
        "tools": (_tools := tool_binaries_record()),
        "git_sha": _tools.get("git_head"),
        "clock": {
            "period_ns": period_ns,
            "target_mhz": target_mhz,
            "constraint_origin": "generated_manifest",
            "evidence": "projected",
        },
        "exit_code": exit_code,
        "raw_exit_code": exit_code,
        "synth_completed": synth_completed,
        "pack_completed": pack_completed,
        "place_completed": route_completed,
        "route_completed": route_completed,
        "route_legal": route_legal,
        "timing_met": timing_met,
        "timing_constraint_mhz": target_mhz,
        "timing_evidence": route_evidence.get("timing_evidence", "unverified"),
        "failure_class": fc,
        "board_verified": False,
        "stages": stages,
        "timing": {"synthesis": synth_time, "nextpnr": route_time},
        "resources": {
            "slice_lutx": slice_lutx,
            "slice_lutx_label": lutx_label if route_completed or slice_lutx else "unverified",
            "lut6_2": cells.get("LUT6_2"),
            "weight_init_leaves": datapath_metrics.get("weight_init_leaves"),
            "expected_weight_init_leaves": datapath_metrics.get("expected_weight_init_leaves"),
            "lut6_total_yosys": datapath_metrics.get("lut6_total_yosys"),
            "lut6_2_total_yosys": datapath_metrics.get("lut6_2_total_yosys"),
            "datapath_gate_ok": datapath_metrics.get("datapath_gate_ok"),
            "lut_cells_yosys": lut_cells,
            "lut_cells_yosys_label": "measured_eda" if synth_completed else "unverified",
            "ff": ff or None,
            "ff_label": "measured_eda" if synth_completed else "unverified",
            "ramb36_equiv": (r36 + 0.5 * r18) if (r36 or r18) else None,
            "ramb36_equiv_label": "measured_eda" if synth_completed else "unverified",
            "carry4": cells.get("CARRY4"),
            "preroute_fmax_mhz": preroute,
            "preroute_fmax_mhz_label": "preroute_estimate" if preroute else "unverified",
            "routed_fmax_mhz": routed_fmax,
            "routed_fmax_mhz_label": "nextpnr_timed" if routed_fmax else "unverified",
            "wire_overuse": route_evidence.get("wire_overuse"),
            "wire_overuse_label": "measured_eda"
            if route_evidence.get("wire_overuse") is not None
            else "unverified",
            "architecture_failures": route_evidence.get("architecture_failures"),
            "cells_by_type": cells,
            "cells_by_type_label": "measured_eda" if synth_completed else "unverified",
            "cells_parse": parse_how,
            **dist_srl,
            "yosys_synth_cells": census["yosys_synth_cells"],
            "routed_physical_bels": census["routed_physical_bels"],
            "critical_path_breakdown": census["critical_path_breakdown"],
        },
        "route_analysis": {
            k: route_evidence.get(k)
            for k in (
                "router2_final",
                "router2_iterations",
                "clocks",
                "placement_only",
                "routed_json_present",
            )
        },
        "notes": (
            "Yosys synth counts are measured_eda at synthesis (see yosys_synth_cells). "
            "slice_lutx is measured_eda when nextpnr reports utilisation; "
            "routed_physical_bels adds BEL census from routed.json when route_completed. "
            "routed_fmax is nextpnr_timed, not board-measured."
        ),
    }
    if fc == "memory_cap":
        stamp = out_dir / "memory_cap"
        cap_note = stamp.read_text().strip() if stamp.is_file() else ""
        receipt["failure_class"] = "memory_cap"
        receipt["censor_reason"] = "memory_cap"
        receipt["notes"] = f"CENSORED (memory_cap). {cap_note} " + receipt["notes"]
        receipt["resources"]["slice_lutx_label"] = "unverified"
    receipt = apply_integrity_fields(receipt, out_dir=out_dir, period_ns=period_ns)
    return validate_receipt(receipt, path=dest)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out-dir", type=Path, required=True)
    ap.add_argument("--dest", type=Path, required=True)
    ap.add_argument("--style", required=True)
    ap.add_argument("--p", type=int, required=True)
    ap.add_argument("--period-ns", type=float, default=10.0)
    ap.add_argument("--implementation-seed", type=int, default=1)
    ap.add_argument("--attempt-id", default=None)
    ap.add_argument("--image-id", required=True)
    ap.add_argument("--partition", required=True)
    ap.add_argument("--macro-trits", type=int, default=None)
    ap.add_argument("--experiment-id", default="E01")
    ap.add_argument("--synth-exit", type=int, default=0)
    ap.add_argument("--nextpnr-exit", type=int, default=None)
    ap.add_argument("--routed", choices=("true", "false"), default=None)  # legacy; ignored
    ap.add_argument("--exit-code", type=int, default=None)  # legacy alias
    ap.add_argument("--wire-overuse", type=int, default=None)
    ap.add_argument("--failure-class", default=None)
    ap.add_argument(
        "--force-overwrite",
        action="store_true",
        help="Allow replacing an existing receipt path (default: immutable attempts)",
    )
    ap.add_argument("--device", default="xc7a200t-sbg484-1")
    ap.add_argument("--series-id", default="openxc7_sbg484_p_sweep")
    ap.add_argument(
        "--inputs-root",
        type=Path,
        default=None,
        help="Git root for inputs manifest (bound worktree; default: repo root)",
    )
    args = ap.parse_args()
    if not args.force_overwrite:
        assert_receipt_dest_unused(args.dest)
    synth_exit = args.synth_exit
    nextpnr_exit = args.nextpnr_exit
    if args.exit_code is not None and nextpnr_exit is None:
        nextpnr_exit = args.exit_code
    doc = build_receipt(
        style=args.style,
        p=args.p,
        dest=args.dest,
        out_dir=args.out_dir,
        synth_exit=synth_exit,
        nextpnr_exit=nextpnr_exit,
        period_ns=args.period_ns,
        implementation_seed=args.implementation_seed,
        attempt_id=args.attempt_id,
        image_id=args.image_id,
        partition=args.partition,
        experiment_id=args.experiment_id,
        wire_overuse=args.wire_overuse,
        failure_class=args.failure_class,
        macro_trits=args.macro_trits,
        device=args.device,
        series_id=args.series_id,
        inputs_root=args.inputs_root,
    )
    run_id = __import__("os").environ.get("MATCHED_V2_RUNNER_RUN_ID")
    if run_id:
        from eval.matched_v2.receipt_runner_attestation import stamp_runner_attestation  # noqa: WPS433

        gen_sha = __import__("os").environ.get("MATCHED_V2_GENERATOR_COMMIT")
        doc = stamp_runner_attestation(doc, run_id=run_id, generator_commit=gen_sha or None)
    args.dest.parent.mkdir(parents=True, exist_ok=True)
    args.dest.write_text(json.dumps(doc, indent=2) + "\n")
    validate_receipt(json.loads(args.dest.read_text()), path=args.dest)


if __name__ == "__main__":
    main()