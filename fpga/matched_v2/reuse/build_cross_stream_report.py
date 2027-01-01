#!/usr/bin/env python3
"""Aggregate stream-reuse P8/P64 report (full route + FASM diagnostics)."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.fasm_coefficient import (
    coefficient_map_from_fasm,
    patch_parent_fasm_from_donor_coefficients,
)
from fpga.matched_v2.reuse.run_stream_reuse_eval import _timing_from_run
from fpga.matched_v2.reuse.structural import CROSS_IMAGE_EXCLUDE_CELLS, fingerprints_match
from fpga.matched_v2.reuse.wp03_runner import attempt_dir_for


def build_report(*, p: int, seed: int, parent_image: str = "T16") -> dict:
    parent = attempt_dir_for(
        ROOT / "results/matched_v2/reuse/eda_runs_wp03/init_p",
        parent_image,
        "init_p",
        f"ext2_t16_init_p_s{seed}",
        p=p,
        seed=seed,
    )
    targets = {
        "B2Q": f"ext2_target_b2q_s{seed}",
        "REARRANGED_SYNTHETIC": f"ext2_target_rearranged_synthetic_s{seed}",
    }
    out: dict = {
        "schema": "matched_v2_ext2_stream_reuse_report_v1",
        "p": p,
        "seed": seed,
        "parent_run": str(parent),
        "parent_full_route": _timing_from_run(parent),
        "label": "measured_eda",
        "targets": {},
    }
    for image, attempt in targets.items():
        dr = attempt_dir_for(
            ROOT / "results/matched_v2/reuse/eda_stream_targets/init_p",
            image,
            "init_p",
            attempt,
            p=p,
            seed=seed,
        )
        if not (dr / "routed.fasm").is_file():
            out["targets"][image] = {"status": "missing_target_route", "donor_run": str(dr)}
            continue
        meta = json.loads((dr / "cell_meta.json").read_text())
        sm, _, _ = fingerprints_match(
            parent / "netlist.json", dr / "netlist.json", exclude_cells=CROSS_IMAGE_EXCLUDE_CELLS
        )
        pm = coefficient_map_from_fasm(parent / "routed.fasm")
        dm = coefficient_map_from_fasm(dr / "routed.fasm")
        common = set(pm) & set(dm)
        patched_fasm = dr.parent / f"diagnostic_patched_T16_to_{image}.fasm"
        fr = patch_parent_fasm_from_donor_coefficients(
            parent / "routed.fasm", dr / "routed.fasm", patched_fasm
        )
        out["targets"][image] = {
            "donor_run": str(dr),
            "full_route": _timing_from_run(dr),
            "op_stream_digest": meta.get("op_stream_digest"),
            "synthesis_netlist_structural_match_vs_t16_parent": sm,
            "fasm_coefficient_keys_parent": len(pm),
            "fasm_coefficient_keys_donor": len(dm),
            "fasm_common_site_keys": len(common),
            "fasm_common_keys_requiring_edit": sum(1 for k in common if pm[k] != dm[k]),
            "fasm_patch_on_parent_route": fr,
            "coefficient_reuse_ok": bool(sm and fr.get("target_coefficient_readback_ok")),
            "patch_status": "ok" if sm and fr.get("target_coefficient_readback_ok") else "failure_receipt",
        }
    return out


if __name__ == "__main__":
    p = int(sys.argv[1]) if len(sys.argv) > 1 else 8
    seed = int(sys.argv[2]) if len(sys.argv) > 2 else 7
    doc = build_report(p=p, seed=seed)
    dest = ROOT / "results/matched_v2/reuse/stream_reuse_eval" / f"P{p}_seed{seed}_cross_stream_report.json"
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")
    print(json.dumps({"wrote": str(dest)}, indent=2))