#!/usr/bin/env python3
"""Write results/matched_v2/vivado pre-acceptance P8 Vivado receipt."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--gen-root", type=Path, required=True)
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--wp02-commit", default="a2707890601b85bfd9ed3d2ec113faa1e48fdaf1")
    ap.add_argument(
        "--release-label",
        default="matched_v2_pre_acceptance_candidate",
    )
    ap.add_argument(
        "--run-tag",
        default="p8",
        help="Vivado run_tag suffix (directory name contains {cell}_{run_tag}_*)",
    )
    args = ap.parse_args()
    runs_root = ROOT / "runs" / "matched_v2_vivado"
    tag = args.run_tag
    runs = sorted(runs_root.glob(f"*_{tag}_*")) if runs_root.is_dir() else []

    rows = []
    failures = []
    for cell_dir in sorted(args.gen_root.iterdir()):
        if not cell_dir.is_dir():
            continue
        meta_p = cell_dir / "cell_meta.json"
        meta = json.loads(meta_p.read_text()) if meta_p.is_file() else {}
        prefix = f"{cell_dir.name}_{tag}_"
        candidates = [p for p in runs if p.name.startswith(prefix)]
        vivado = None
        gate_doc: dict | None = None
        if candidates:
            run_dir = candidates[-1]
            util = run_dir / "reports" / "util.rpt"
            timing = run_dir / "reports" / "timing_summary.rpt"
            if util.is_file() and timing.is_file():
                from fpga.vivado.parse_reports import (
                    parse_stall_rsp_ready_to_req_ready,
                    parse_timing_fmax_mhz,
                    parse_utilization,
                )

                u = parse_utilization(util)
                t = parse_timing_fmax_mhz(timing)
                from fpga.vivado.parse_reports import parse_stall_backpressure_reports

                stall = parse_stall_backpressure_reports(run_dir / "reports")
                if not stall.get("present"):
                    stall_p = run_dir / "reports" / "stall_rsp_ready_to_req_ready.rpt"
                    stall = parse_stall_rsp_ready_to_req_ready(stall_p)
                gate_json_p = run_dir / "reports" / "acceptance_gates.json"
                synth_p = run_dir / "reports" / "synth_util.rpt"
                if gate_json_p.is_file():
                    gate_doc = json.loads(gate_json_p.read_text())
                elif synth_p.is_file():
                    from eval.matched_v2.vivado_acceptance_gates import run_gates

                    manifest_p = cell_dir / "synthesis_manifest.json"
                    dynamic = json.loads(manifest_p.read_text()).get("ooc_top_module", "").endswith(
                        "_dynready"
                    )
                    gate_doc = run_gates(
                        manifest_path=manifest_p,
                        synth_util_path=synth_p,
                        dynamic=dynamic,
                        wp02_commit=args.wp02_commit,
                        release_label=args.release_label,
                        acceptance_sha=args.wp02_commit,
                        acceptance_rtl_dir=None,
                    )
                elif args.release_label == "matched_v2_accepted":
                    failures.append({"cell": cell_dir.name, "kind": "missing_acceptance_gates"})
                    vivado = None
                    rows.append(
                        {
                            "image": meta.get("image"),
                            "family": meta.get("family"),
                            "p": meta.get("p"),
                            "op_stream_digest": meta.get("op_stream_digest"),
                            "word_digest": meta.get("word_digest"),
                            "source_commit": meta.get("source_commit"),
                            "vivado": vivado,
                            "acceptance_gates": None,
                        }
                    )
                    continue
                if gate_doc and not gate_doc.get("ok"):
                    failures.append(
                        {"cell": cell_dir.name, "kind": "acceptance_gates_failed", "errors": gate_doc.get("errors")}
                    )
                    vivado = None
                else:
                    vivado = {
                        "run_dir": str(run_dir.relative_to(ROOT)),
                        "slice_lutx": u.slice_luts,
                        "ff": u.slice_ff,
                        "ramb36": u.ramb36,
                        "ramb18": u.ramb18,
                        "lut_as_memory": u.lut_as_memory,
                        "fmax_mhz": t.get("postroute_fmax_mhz"),
                        "wns_ns": t.get("wns_ns"),
                        "timing_met": t.get("timing_met"),
                        "fmax_label": "vivado_timed",
                        "label": "measured_eda",
                        "measurement_kind": "vivado_postroute_sta",
                        "stall_rsp_ready_to_req_ready": stall if stall.get("present") else None,
                        "stall_backpressure": stall if stall.get("present") else None,
                    }
            else:
                failures.append({"cell": cell_dir.name, "kind": "incomplete_reports"})
        else:
            failures.append({"cell": cell_dir.name, "kind": "missing_vivado_run"})
        row = {
            "image": meta.get("image"),
            "family": meta.get("family"),
            "p": meta.get("p"),
            "op_stream_digest": meta.get("op_stream_digest"),
            "word_digest": meta.get("word_digest"),
            "source_commit": meta.get("source_commit"),
            "vivado": vivado,
        }
        if gate_doc is not None:
            row["acceptance_gates"] = gate_doc
        rows.append(row)

    doc = {
        "schema_version": "matched_v2_vivado_pre_acceptance_v1",
        "release_label": args.release_label,
        "wp02_generator_commit": args.wp02_commit,
        "rtl_commit": args.wp02_commit,
        "evidence_label": "measured_eda",
        "measurement_kind": "vivado_postroute_sta",
        "timing_label": "vivado_timed",
        "part": "xc7a200tsbg484-1",
        "clock_cohort": "OOC_100MHz",
        "cells": rows,
        "failures": failures,
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(doc, indent=2) + "\n")
    print(json.dumps({"out": str(args.out), "cells": len(rows), "failures": len(failures)}, indent=2))


if __name__ == "__main__":
    main()