#!/usr/bin/env python3
"""Aggregate Vivado OOC cross-check runs vs openXC7 receipts (historical T16/PR16 matrix)."""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

STORAGE_TO_STYLE = {
    "INIT-P": "init_p",
    "INIT-S": "init_s",
    "LOGIC": "logic_inferred",
    "LUTRAM": "dist",
    "BRAM": "bram",
}
PLACEMENT_DIRECTIVES = ("Default", "ExtraNetDelay_high", "SpreadLogic_high")
# tools/vivado_crosscheck.sh passes RUN_SUFFIX d0/d1/d2 (not directive slugs).
DIRECTIVE_RUN_SUFFIX = {
    "Default": "d0",
    "ExtraNetDelay_high": "d1",
    "SpreadLogic_high": "d2",
}
OPENXC7_SEEDS = (7, 13, 29)
WITHDRAWN_STORAGE_P16 = frozenset({"LOGIC", "LUTRAM", "BRAM"})


def _sha256_file(path: Path) -> str | None:
    if not path.is_file():
        return None
    return hashlib.sha256(path.read_bytes()).hexdigest()


def openxc7_path(image: str, storage: str, p: int, seed: int, attempt: str) -> Path:
    style = STORAGE_TO_STYLE[storage]
    if image == "PR16":
        return (
            ROOT
            / "sealed"
            / "prospective_v1"
            / f"seed{seed}"
            / f"p_storage_P{p}_{style}_s{seed}_pr16_prospective_v1.json"
        )
    return ROOT / "results" / f"p_storage_P{p}_{style}_s{seed}_{attempt}.json"


def load_openxc7(path: Path) -> dict[str, Any] | None:
    if not path.is_file():
        return None
    doc = json.loads(path.read_text())
    res = doc.get("resources") or {}
    return {
        "path": str(path.relative_to(ROOT)),
        "image_sha256": doc.get("image_sha256"),
        "configuration_sha256": doc.get("configuration_sha256"),
        "slice_lutx": res.get("slice_lutx"),
        "ff": res.get("slice_ffx") or res.get("ff"),
        "ramb36_equiv": res.get("ramb36_equiv"),
        "distributed_ram": res.get("distributed_ram_cells"),
        "fmax_mhz": res.get("routed_fmax_mhz"),
        "fmax_label": res.get("routed_fmax_mhz_label", "nextpnr_timed"),
        "timing_met": doc.get("timing_met"),
        "label": doc.get("label", "measured_eda"),
        "implementation_seed": (doc.get("seed") or {}).get("implementation"),
    }


def vivado_run_dirs(root: Path, manifest_base: str, directive: str) -> list[Path]:
    run_suffix = DIRECTIVE_RUN_SUFFIX.get(directive, directive.lower())
    pat = f"{manifest_base}_{run_suffix}_*"
    return sorted(root.glob(pat), key=lambda p: p.stat().st_mtime)


def load_vivado_run(run_dir: Path) -> dict[str, Any] | None:
    report_dir = run_dir / "reports"
    util_p = report_dir / "util.rpt"
    timing_p = report_dir / "timing_summary.rpt"
    if not util_p.is_file() or not timing_p.is_file():
        return None
    from fpga.vivado.parse_reports import (  # noqa: WPS433
        parse_timing_fmax_mhz,
        parse_utilization,
        primitive_counts_from_util,
    )
    from fpga.vivado.post_synth_datapath_gate import is_empty_shell  # noqa: WPS433

    util = parse_utilization(util_p)
    timing = parse_timing_fmax_mhz(timing_p)
    prim = primitive_counts_from_util(util)
    meta: dict[str, Any] = {}
    meta_p = run_dir / "run_meta.json"
    if meta_p.is_file():
        try:
            meta = json.loads(meta_p.read_text())
        except json.JSONDecodeError:
            meta = {}
    return {
        "run_dir": str(run_dir.relative_to(ROOT)),
        "slice_lutx": util.slice_luts,
        "ff": util.slice_ff,
        "ramb36_equiv": util.ramb36 + (util.ramb18 + 1) // 2,
        "distributed_ram": util.distributed_ram_cells,
        "lut_as_memory": util.lut_as_memory,
        "primitives": prim,
        "fmax_mhz": timing.get("postroute_fmax_mhz"),
        "wns_ns": timing.get("wns_ns"),
        "timing_met": timing.get("timing_met"),
        "fmax_label": "vivado_timed",
        "label": "measured_eda",
        "measurement_kind": "vivado_postroute_sta",
        "place_directive": meta.get("place_directive"),
        "empty_shell": is_empty_shell(util),
    }


def manifest_slug(image: str, storage: str, p: int) -> str:
    slug = storage.lower().replace("-", "")
    return f"ooc_{image.lower()}_{slug}_P{p}.json"


def manifest_run_base(image: str, storage: str, p: int) -> str:
    return manifest_slug(image, storage, p).replace(".json", "")


def build(
    *,
    images: list[str],
    p_widths: list[int],
    vivado_runs_root: Path,
    t16_attempt: str,
) -> dict[str, Any]:
    rows: list[dict[str, Any]] = []
    failures: list[dict[str, Any]] = []
    withdrawn: list[dict[str, Any]] = []

    for image in images:
        for p in p_widths:
            for storage in STORAGE_TO_STYLE:
                mbase = manifest_run_base(image, storage, p)
                vivado_by_directive: dict[str, Any] = {}
                for directive in PLACEMENT_DIRECTIVES:
                    candidates = vivado_run_dirs(vivado_runs_root, mbase, directive)
                    if not candidates:
                        failures.append(
                            {
                                "kind": "missing_vivado_run",
                                "image_id": image,
                                "storage": storage,
                                "p": p,
                                "place_directive": directive,
                            }
                        )
                        continue
                    row = load_vivado_run(candidates[-1])
                    if row:
                        if row.get("empty_shell"):
                            failures.append(
                                {
                                    "kind": "empty_datapath_shell",
                                    "image_id": image,
                                    "storage": storage,
                                    "p": p,
                                    "place_directive": directive,
                                    "run_dir": row.get("run_dir"),
                                    "slice_lutx": row.get("slice_lutx"),
                                    "ff": row.get("ff"),
                                    "fmax_mhz": row.get("fmax_mhz"),
                                }
                            )
                            continue
                        vivado_by_directive[directive] = row
                    else:
                        failures.append(
                            {
                                "kind": "incomplete_vivado_reports",
                                "run_dir": str(candidates[-1].relative_to(ROOT)),
                            }
                        )

                openxc7_by_seed: dict[str, Any] = {}
                for seed in OPENXC7_SEEDS:
                    attempt = t16_attempt if image == "T16" else "pr16_prospective_v1"
                    o_path = openxc7_path(image, storage, p, seed, attempt)
                    o_row = load_openxc7(o_path)
                    if o_row:
                        openxc7_by_seed[str(seed)] = o_row
                    else:
                        failures.append(
                            {
                                "kind": "missing_openxc7_receipt",
                                "path": str(o_path.relative_to(ROOT)),
                            }
                        )

                lut_v = [r["slice_lutx"] for r in vivado_by_directive.values() if r.get("slice_lutx") is not None]
                lut_o = [
                    r["slice_lutx"]
                    for r in openxc7_by_seed.values()
                    if r.get("slice_lutx") is not None
                ]
                fmax_v = [r["fmax_mhz"] for r in vivado_by_directive.values() if r.get("fmax_mhz")]
                fmax_o = [r["fmax_mhz"] for r in openxc7_by_seed.values() if r.get("fmax_mhz")]

                comparison: dict[str, Any] = {
                    "image_id": image,
                    "storage_realization": storage,
                    "read_parallelism_p": p,
                    "vivado_place_directives": vivado_by_directive,
                    "openxc7_implementation_seeds": openxc7_by_seed,
                    "derived": {
                        "vivado_lutx_invariant_across_directives": len(set(lut_v)) <= 1 if lut_v else None,
                        "openxc7_lutx_invariant_across_seeds": len(set(lut_o)) <= 1 if lut_o else None,
                        "vivado_fmax_spread_mhz": (max(fmax_v) - min(fmax_v)) if len(fmax_v) >= 2 else None,
                        "openxc7_fmax_spread_mhz": (max(fmax_o) - min(fmax_o)) if len(fmax_o) >= 2 else None,
                    },
                }
                if p == 16 and storage in WITHDRAWN_STORAGE_P16 and not vivado_by_directive:
                    comparison["comparison_status"] = "withdrawn"
                    comparison["withdrawn_reason"] = (
                        "PR #177 §4: Vivado P16 LOGIC/LUTRAM/BRAM routed empty shells "
                        "(~3 LUT / ~9 FF / 0 memory / ~821 MHz WNS-implied); root cause relative "
                        "WEIGHT_STORAGE_WORD_HEX in fpga/vivado/s0_filesets.py (fixed: absolute hex path)"
                    )
                    withdrawn.append(
                        {
                            "image_id": image,
                            "storage_realization": storage,
                            "read_parallelism_p": p,
                        }
                    )
                rows.append(comparison)

    return {
        "schema_version": "vivado_crosscheck_v1",
        "title": "vivado-timed (post-route, OOC) vs nextpnr_timed openXC7",
        "evidence_label": "measured_eda",
        "measurement_kind": "vivado_postroute_sta",
        "openxc7_timing_label": "nextpnr_timed",
        "vivado_timing_label": "vivado_timed",
        "placement_directives": list(PLACEMENT_DIRECTIVES),
        "openxc7_seeds_compared": list(OPENXC7_SEEDS),
        "part": "xc7a200tsbg484-1",
        "clock_cohort": "OOC_100MHz",
        "comparisons": rows,
        "withdrawn_comparisons": withdrawn,
        "failures": failures,
    }


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--images", nargs="+", default=["T16", "PR16"])
    ap.add_argument("--p-widths", nargs="+", type=int, default=[16])
    ap.add_argument("--vivado-runs-root", type=Path, default=ROOT / "runs" / "vivado_crosscheck")
    ap.add_argument("--t16-attempt", default="t16_clean_v1")
    ap.add_argument("--out", type=Path, default=ROOT / "results" / "vivado_crosscheck_v1.json")
    args = ap.parse_args()
    doc = build(
        images=args.images,
        p_widths=args.p_widths,
        vivado_runs_root=args.vivado_runs_root,
        t16_attempt=args.t16_attempt,
    )
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(doc, indent=2) + "\n")
    print(json.dumps({"out": str(args.out), "rows": len(doc["comparisons"]), "failures": len(doc["failures"])}, indent=2))


if __name__ == "__main__":
    main()