#!/usr/bin/env python3
"""Compare route artifact digests: opaque T16 vs bound WP02 vs legacy WP03 EXT2."""

from __future__ import annotations

import argparse
import json
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.bound_wp02_routes import (  # noqa: E402
    BOUND_METRICS_RECEIPTS,
    bound_t16_attempt_dir,
    legacy_wp03_ext2_t16_dir,
)
from fpga.matched_v2.reuse.opaque_artifacts import artifact_bundle, slice_lutx_from_receipt  # noqa: E402
from fpga.matched_v2.reuse.wp03_runner import FEASIBILITY_P, FEASIBILITY_SEED  # noqa: E402

OPAQUE_RESULTS = ROOT / "results" / "matched_v2" / "reuse" / "opaque_eval"
COMMITTED = OPAQUE_RESULTS / "committed"


def _opaque_t16_dir(family: str, *, p: int, seed: int) -> Path:
    return (
        OPAQUE_RESULTS
        / "eda_opaque"
        / f"T16_OP_{family}_P{p}__seed{seed}"
        / f"opaque_parent_t16_s{seed}"
    )


def _row(label: str, run_dir: Path | None, *, metrics: dict[str, Any] | None = None) -> dict[str, Any]:
    out: dict[str, Any] = {"label": label, "attempt_dir": str(run_dir) if run_dir else None}
    if metrics:
        out["published_metrics"] = metrics
    if run_dir and (run_dir / "routed.json").is_file():
        out["artifacts"] = artifact_bundle(run_dir)
        out["slice_lutx"] = slice_lutx_from_receipt(run_dir)
        out["route_present"] = True
    else:
        out["route_present"] = False
        out["missing_note"] = "unverified on this checkout; run run_bound_wp02_t16.py"
    return out


def compare_family(family: str, *, p: int, seed: int) -> dict[str, Any]:
    opaque = _opaque_t16_dir(family, p=p, seed=seed)
    bound = bound_t16_attempt_dir(family, p=p, seed=seed)
    legacy = legacy_wp03_ext2_t16_dir(family, p=p, seed=seed)
    pub = BOUND_METRICS_RECEIPTS[family]

    legs = {
        "opaque_t16": _row("opaque_t16_parent", opaque if opaque.is_dir() else None),
        "wp02_bound_t16_0a5d430": _row(
            "wp02_bound_t16_0a5d430",
            bound if bound.is_dir() else None,
            metrics={
                "acceptance_sha": "0a5d4304530de95c5bf3864ae9bb1c7e67f97eea",
                "pr": pub["pr"],
                "receipt_ref": pub["receipt_ref"],
                "slice_lutx": pub["slice_lutx"],
                "routed_fmax_mhz": pub["routed_fmax_mhz"],
            },
        ),
        "legacy_wp03_ext2_t16": _row(
            "legacy_wp03_ext2_t16_pre_acceptance",
            legacy if legacy.is_dir() else None,
            metrics={
                "note": "WP03-era EXT2 cohort (not 0a5d430 bound); prior opaque_eval mislabeled wp02_ext2",
            },
        ),
    }

    sha_pairs: dict[str, Any] = {}
    if legs["opaque_t16"].get("route_present") and legs["wp02_bound_t16_0a5d430"].get("route_present"):
        for key in ("netlist.json", "routed.json", "routed.fasm"):
            oa = legs["opaque_t16"]["artifacts"][key]["sha256"]
            ba = legs["wp02_bound_t16_0a5d430"]["artifacts"][key]["sha256"]
            sha_pairs[key] = {
                "opaque": oa,
                "bound": ba,
                "identical": oa == ba,
            }
        sha_pairs["verdict"] = (
            "opaque_route_byte_identical_to_bound_wp02"
            if all(sha_pairs[k]["identical"] for k in ("netlist.json", "routed.json", "routed.fasm"))
            else "opaque_route_differs_from_bound_wp02"
        )
    elif legs["opaque_t16"].get("route_present"):
        sha_pairs["verdict"] = "bound_route_missing_compare_metrics_only"

    return {"family": family, "p": p, "seed": seed, "legs": legs, "sha_compare_opaque_vs_bound": sha_pairs}


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--p", type=int, default=FEASIBILITY_P)
    ap.add_argument("--seed", type=int, default=FEASIBILITY_SEED)
    ap.add_argument("--families", default="init_p,lutram,bram")
    ap.add_argument(
        "--out",
        type=Path,
        default=COMMITTED / f"digest_compare_P{FEASIBILITY_P}_s{FEASIBILITY_SEED}.json",
    )
    args = ap.parse_args()
    families = [x.strip() for x in args.families.split(",") if x.strip()]
    doc = {
        "schema": "matched_v2_digest_compare_v1",
        "label": "measured_eda",
        "p": args.p,
        "seed": args.seed,
        "families": {fam: compare_family(fam, p=args.p, seed=args.seed) for fam in families},
        "recorded_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")
    print(json.dumps({"wrote": str(args.out)}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())