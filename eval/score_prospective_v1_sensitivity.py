#!/usr/bin/env python3
"""POST-HOC sensitivity: prospective_v1 scoring with corrected datapath_gate_ok (ADR-118).

Protocol deviation — does not replace primary ``prospective_v1_score.{json,md}``.
"""

from __future__ import annotations

import argparse
import copy
import json
from pathlib import Path
from typing import Any

from eval.datapath_reeval import DEFAULT_OUT as REEVAL_PATH, lookup_corrected_flags, run_reeval
from eval.score_prospective_v1 import (
    DEFAULT_OUT_JSON,
    DEFAULT_OUT_MD,
    DEFAULT_SEALED_COHORT,
    evaluate_prospective_v1,
    load_frozen_artifacts,
    load_prospective_receipts,
    render_markdown,
    verify_sealed_cohort,
)

ROOT = Path(__file__).resolve().parents[1]
SENS_JSON = ROOT / "paper" / "track_c" / "generated" / "prospective_v1_score_sensitivity_initfix.json"
SENS_MD = ROOT / "paper" / "track_c" / "generated" / "prospective_v1_score_sensitivity_initfix.md"


def apply_corrected_datapath_flags(
    receipts: list[dict[str, Any]],
    corrected: dict[str, bool],
) -> list[dict[str, Any]]:
    out: list[dict[str, Any]] = []
    for rec in receipts:
        doc = copy.deepcopy(rec)
        path = str(doc.get("_path") or "")
        rel = ""
        try:
            rel = str(Path(path).relative_to(ROOT))
        except ValueError:
            rel = path
        flag = corrected.get(rel)
        if flag is None and path:
            flag = corrected.get(path)
        if flag is not None:
            res = dict(doc.get("resources") or {})
            res["datapath_gate_ok"] = flag
            doc["resources"] = res
        out.append(doc)
    return out


def render_sensitivity_markdown(report: dict[str, Any]) -> str:
    body = render_markdown(report)
    banner = (
        "# Track C prospective_v1 POST-HOC sensitivity (corrected INIT datapath flags)\n\n"
        "> **Protocol deviation (disclosed):** Same frozen predictions and primary exclusion "
        "rules as phase-2 scoring, but `datapath_gate_ok` is replaced by census-corrected "
        "flags from `results/datapath_reeval_v1.json` (ADR-118). "
        "**Not** the preregistered primary endpoint.\n\n"
    )
    # render_markdown starts with its own H1 — replace first line
    lines = body.splitlines()
    if lines and lines[0].startswith("# "):
        lines = lines[1:]
    while lines and not lines[0].strip():
        lines.pop(0)
    return banner + "\n".join(lines) + "\n"


def run_sensitivity(
    *,
    reeval_path: Path | None = None,
    prereg_dir: Path | None = None,
    out_json: Path | None = None,
    out_md: Path | None = None,
) -> dict[str, Any]:
    sealed_info = verify_sealed_cohort(DEFAULT_SEALED_COHORT)
    manifest, production, mapper = load_frozen_artifacts(prereg_dir)
    receipts = load_prospective_receipts()

    rpath = reeval_path or REEVAL_PATH
    if not rpath.is_file():
        run_reeval(out_path=rpath)
    reeval_doc = json.loads(rpath.read_text())
    corrected = lookup_corrected_flags(reeval_doc.get("receipts") or [])

    patched = apply_corrected_datapath_flags(receipts, corrected)
    report = evaluate_prospective_v1(
        patched, manifest=manifest, production=production, mapper=mapper
    )
    report["analysis_kind"] = "post_hoc_sensitivity_protocol_deviation"
    report["primary_score_artifact"] = str(DEFAULT_OUT_JSON)
    report["evidence_label"] = (
        "observed=measured_eda nextpnr-timed (corrected datapath_gate_ok census); "
        "predicted=frozen production seal"
    )
    report["datapath_reeval_sidecar"] = str(rpath)
    report["sealed_cohort"] = sealed_info
    report["receipt_source"] = sealed_info.get("cohort_dir")
    report["sensitivity_note"] = (
        "INIT datapath_gate_ok false stamps on PR16/T16/T32-sized images reflected "
        "write_receipt.py omitting macro_trits in analyze_ooc_datapath (ADR-117/118); "
        "corrected flags restore leaf census pass without editing sealed receipt bytes."
    )

    jpath = out_json or SENS_JSON
    mpath = out_md or SENS_MD
    jpath.parent.mkdir(parents=True, exist_ok=True)
    jpath.write_text(json.dumps(report, indent=2) + "\n")
    mpath.write_text(render_sensitivity_markdown(report))
    report["output_json"] = str(jpath)
    report["output_markdown"] = str(mpath)
    return report


def main() -> None:
    ap = argparse.ArgumentParser(
        description="POST-HOC prospective_v1 sensitivity with corrected datapath flags"
    )
    ap.add_argument("--reeval", type=Path, default=None)
    ap.add_argument("--prereg", type=Path, default=None)
    ap.add_argument("--out-json", type=Path, default=None)
    ap.add_argument("--out-md", type=Path, default=None)
    args = ap.parse_args()
    summary = run_sensitivity(
        reeval_path=args.reeval,
        prereg_dir=args.prereg,
        out_json=args.out_json,
        out_md=args.out_md,
    )
    keys = (
        "analysis_kind",
        "cohort_receipt_count",
        "scored_count",
        "exclusion_count",
        "exclusion_reason_counts",
        "pooled_holdout_mae",
        "bootstrap_ci",
        "winner_agreement",
        "mapper_calibrated_bounded_regret",
        "output_json",
        "output_markdown",
    )
    print(json.dumps({k: summary[k] for k in keys if k in summary}, indent=2))


if __name__ == "__main__":
    main()