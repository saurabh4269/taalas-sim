#!/usr/bin/env python3
"""CLI: regenerate Track C model, tables, and FCCM figures."""

from __future__ import annotations

import argparse
import json
from pathlib import Path
from typing import Any

from eval.track_c.analysis import discover_all_receipts, load_calibration_pool, load_policy_receipts
from eval.track_c.figures import render_publication_bundle
from eval.track_c.model import fit_predictive_model, try_fit_or_pending, write_model_json
from eval.track_c.tables import write_tables

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_OUT = ROOT / "paper" / "track_c" / "generated"


def run_all(
    *,
    results_dir: Path | None = None,
    out_dir: Path | None = None,
) -> dict[str, Any]:
    results_dir = results_dir or (ROOT / "results")
    out_dir = out_dir or DEFAULT_OUT
    cal = load_calibration_pool(results_dir)
    policy = load_policy_receipts(results_dir)
    summary = discover_all_receipts(results_dir)

    table_paths = write_tables(
        calibration_receipts=cal,
        policy_receipts=policy,
        out_dir=out_dir,
    )
    fig_paths = render_publication_bundle(cal, policy, out_dir=out_dir / "figures")

    model_path = out_dir / "track_c_model.json"
    fit_doc = try_fit_or_pending(cal)
    if fit_doc.get("model"):
        from eval.track_c.model import TrackCPredictiveModel

        write_model_json(model_path, TrackCPredictiveModel.from_dict(fit_doc["model"]))
    else:
        model_path.write_text(json.dumps(fit_doc, indent=2) + "\n")

    def _rel(p: Path) -> str:
        try:
            return str(p.relative_to(ROOT))
        except ValueError:
            return str(p)

    manifest = {
        "status": fit_doc.get("status"),
        "eligible_calibration_count": len(cal),
        "policy_receipt_count": len(policy),
        "receipt_summary": summary,
        "outputs": {
            "model": _rel(model_path),
            "tables": {k: _rel(v) for k, v in table_paths.items()},
            "figures": [_rel(p) for p in fig_paths],
        },
    }
    manifest_path = out_dir / "manifest.json"
    manifest_path.write_text(json.dumps(manifest, indent=2) + "\n")
    return manifest


def main() -> None:
    ap = argparse.ArgumentParser(description="Track C FCCM tables/figures/model pipeline")
    ap.add_argument("--results", type=Path, default=None, help="Receipt directory (default: results/)")
    ap.add_argument("--out", type=Path, default=None, help="Output directory under paper/track_c/generated")
    ap.add_argument("--fit-only", action="store_true", help="Fit model and exit (requires calibration pool)")
    args = ap.parse_args()

    if args.fit_only:
        cal = load_calibration_pool(args.results)
        model = fit_predictive_model(cal)
        out = args.out or DEFAULT_OUT
        write_model_json(out / "track_c_model.json", model)
        print(out / "track_c_model.json")
        return

    doc = run_all(results_dir=args.results, out_dir=args.out)
    print(json.dumps(doc, indent=2))


if __name__ == "__main__":
    main()