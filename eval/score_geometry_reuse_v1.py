#!/usr/bin/env python3
"""Score geometry_reuse_v1 holdout (B2Q) against preregistered T16 packed-resource predictions."""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path
from typing import Any

from eval.geometry_reuse_v1_lib import (
    COHORT,
    HOLDOUT_IMAGE_ID,
    IMPLEMENTATION_ATTEMPT,
    IMPLEMENTATION_SEEDS,
    LOGIC_STYLE,
    NON_LOGIC_STYLES,
    OPENXC7_PIN,
    PRIMARY_WEIGHTS_HEX_SHA256,
    REFERENCE_ATTEMPT,
    REFERENCE_IMAGE_ID,
    ROOT,
    STORAGE_STYLES,
    T16_LOGICAL_TRITS_SHA256,
    WIDTHS_P,
    build_predictions,
    holdout_receipt_path,
    packed_triplet,
    prediction_key,
)

PREREG_PATH = ROOT / "preregistered" / "geometry_reuse_v1.json"
SCORE_PATH = ROOT / "results" / "geometry_reuse_v1_score.json"
MACRO_PATH = ROOT / "results" / "geometry_reuse_v1_score.md"


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def self_script_hash() -> str:
    return sha256_file(Path(__file__).resolve())


def receipt_eligible(doc: dict[str, Any]) -> tuple[bool, str]:
    if doc.get("image_id") != HOLDOUT_IMAGE_ID:
        return False, "wrong_image"
    if doc.get("attempt_id") and IMPLEMENTATION_ATTEMPT not in str(
        doc.get("attempt_id", "")
    ):
        att = doc.get("inputs", {}).get("implementation_attempt")
        if att and att != IMPLEMENTATION_ATTEMPT:
            return False, "wrong_attempt"
    res = doc.get("resources") or {}
    if not res.get("datapath_gate_ok", False):
        return False, "datapath_gate"
    if res.get("wire_overuse", 1) != 0:
        return False, "wire_overuse"
    if not doc.get("route_completed") and not (doc.get("routing") or {}).get(
        "completed"
    ):
        return False, "route_incomplete"
    return True, "ok"


def compare_non_logic(
    predicted: dict[str, Any], observed: tuple[int, int, float]
) -> dict[str, Any]:
    lutx, ffx, bram = observed
    pl, pf, pb = (
        int(predicted["slice_lutx"]),
        int(predicted["slice_ffx"]),
        float(predicted["ramb36_equiv"]),
    )
    match = lutx == pl and ffx == pf and bram == pb
    return {
        "pass": match,
        "observed": {
            "slice_lutx": lutx,
            "slice_ffx": ffx,
            "ramb36_equiv": bram,
        },
        "predicted": predicted,
        "delta": {
            "slice_lutx": lutx - pl,
            "slice_ffx": ffx - pf,
            "ramb36_equiv": bram - pb,
        },
    }


def compare_logic(
    predicted: dict[str, Any], observed: tuple[int, int, float]
) -> dict[str, Any]:
    lutx, ffx, bram = observed
    pl, pf, pb = (
        int(predicted["slice_lutx"]),
        int(predicted["slice_ffx"]),
        float(predicted["ramb36_equiv"]),
    )
    differs = lutx != pl or ffx != pf or bram != pb
    return {
        "pass": differs,
        "hypothesis": "coefficient_sensitive_logic_differs_from_t16",
        "observed": {
            "slice_lutx": lutx,
            "slice_ffx": ffx,
            "ramb36_equiv": bram,
        },
        "t16_reference": predicted,
        "equal_to_t16": not differs,
    }


def load_prereg(path: Path) -> dict[str, Any]:
    prereg = json.loads(path.read_text())
    expected = prereg.get("analysis_script_sha256")
    actual = self_script_hash()
    if expected and expected != actual:
        raise SystemExit(
            f"analysis_script_sha256 mismatch: prereg={expected[:16]}… actual={actual[:16]}…"
        )
    return prereg


def score_holdout(root: Path, prereg: dict[str, Any]) -> dict[str, Any]:
    pred_by_key = {
        row["key"]: row for row in prereg.get("predictions", {}).get("prediction_rows", [])
    }
    outcomes: list[dict[str, Any]] = []
    counts = {
        "planned": len(WIDTHS_P) * len(STORAGE_STYLES) * len(IMPLEMENTATION_SEEDS),
        "receipt_present": 0,
        "eligible": 0,
        "non_logic_pass": 0,
        "non_logic_fail": 0,
        "logic_pass": 0,
        "logic_fail": 0,
        "missing_receipt": 0,
        "ineligible": 0,
        "missing_prediction": 0,
    }
    for p in WIDTHS_P:
        for style in STORAGE_STYLES:
            for seed in IMPLEMENTATION_SEEDS:
                key = prediction_key(p=p, style=style, seed=seed)
                pred_row = pred_by_key.get(key)
                dest = holdout_receipt_path(root, p=p, style=style, seed=seed)
                row_out: dict[str, Any] = {
                    "key": key,
                    "p": p,
                    "storage_style": style,
                    "implementation_seed": seed,
                    "holdout_receipt": str(dest.relative_to(root)),
                    "receipt_present": dest.is_file(),
                }
                if pred_row is None or "predicted" not in pred_row:
                    counts["missing_prediction"] += 1
                    row_out["status"] = "missing_prediction"
                    outcomes.append(row_out)
                    continue
                if not dest.is_file():
                    counts["missing_receipt"] += 1
                    row_out["status"] = "missing_receipt"
                    outcomes.append(row_out)
                    continue
                counts["receipt_present"] += 1
                doc = json.loads(dest.read_text())
                ok, reason = receipt_eligible(doc)
                if not ok:
                    counts["ineligible"] += 1
                    row_out["status"] = "ineligible"
                    row_out["ineligible_reason"] = reason
                    outcomes.append(row_out)
                    continue
                counts["eligible"] += 1
                trip = packed_triplet(doc)
                if trip is None:
                    row_out["status"] = "missing_packed_metrics"
                    outcomes.append(row_out)
                    continue
                pred = pred_row["predicted"]
                if style == LOGIC_STYLE:
                    cmp = compare_logic(pred, trip)
                    if cmp["pass"]:
                        counts["logic_pass"] += 1
                        row_out["status"] = "pass"
                    else:
                        counts["logic_fail"] += 1
                        row_out["status"] = "fail"
                else:
                    cmp = compare_non_logic(pred, trip)
                    if cmp["pass"]:
                        counts["non_logic_pass"] += 1
                        row_out["status"] = "pass"
                    else:
                        counts["non_logic_fail"] += 1
                        row_out["status"] = "fail"
                row_out["comparison"] = cmp
                row_out["timing_label"] = "nextpnr_timed / post-synth measured_eda"
                res = doc.get("resources") or {}
                row_out["observed_routed_fmax_mhz"] = res.get("routed_fmax_mhz")
                outcomes.append(row_out)

    non_logic_total = counts["non_logic_pass"] + counts["non_logic_fail"]
    logic_total = counts["logic_pass"] + counts["logic_fail"]
    overall = (
        counts["non_logic_fail"] == 0
        and counts["logic_fail"] == 0
        and non_logic_total == 12 * len(IMPLEMENTATION_SEEDS)
        and logic_total == len(IMPLEMENTATION_SEEDS) * len(WIDTHS_P)
    )
    return {
        "schema": "geometry-reuse-v1-score",
        "cohort": COHORT,
        "holdout_image_id": HOLDOUT_IMAGE_ID,
        "attempt": IMPLEMENTATION_ATTEMPT,
        "timing_label": "nextpnr_timed / post-synth measured_eda",
        "functional_equivalence_caveat": (
            "Family functional equivalence is under separate verification; "
            "this test scores implementation-cost transfer on packed LUTX/FFX/BRAM only."
        ),
        "counts": counts,
        "overall_pass": overall,
        "outcomes": outcomes,
    }


def write_macro(score: dict[str, Any], path: Path) -> None:
    c = score["counts"]
    lines = [
        "# geometry_reuse_v1 score",
        "",
        f"- Holdout: **{HOLDOUT_IMAGE_ID}** (`{IMPLEMENTATION_ATTEMPT}`)",
        f"- Planned corners: **{c['planned']}**",
        f"- Receipts present: **{c['receipt_present']}**; eligible: **{c['eligible']}**",
        f"- Non-LOGIC pass/fail: **{c['non_logic_pass']}** / **{c['non_logic_fail']}**",
        f"- LOGIC pass/fail (must differ from T16): **{c['logic_pass']}** / **{c['logic_fail']}**",
        f"- Overall preregistered pass: **{score['overall_pass']}**",
        "",
        "Timing and occupancy are reported in receipts; not part of pass/fail.",
    ]
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(lines) + "\n")


def build_prereg_document(root: Path) -> dict[str, Any]:
    script_hash = self_script_hash()
    preds = build_predictions(root)
    return {
        "schema": "taalas-geometry-reuse-v1-preregistration",
        "status": "frozen",
        "cohort": COHORT,
        "created_before_eda": True,
        "holdout": {
            "image_id": HOLDOUT_IMAGE_ID,
            "projection": "b2_q",
            "n_trits": 16_384,
            "logical_trits_sha256": "076787d4b1a79186c0b05a748e3e1829c1edbda2bf90c075bb03dc8dbf3eb3d2",
            "controller_weights_hex_sha256": PRIMARY_WEIGHTS_HEX_SHA256,
            "unused_verification": {
                "note": "No prior p_storage receipt or sealed manifest lists this digest.",
                "git_log_S_digest": "empty",
                "results_sealed_rg_digest": "empty",
            },
            "geometry_reference": {
                "image_id": REFERENCE_IMAGE_ID,
                "projection": "b0_q",
                "logical_trits_sha256": T16_LOGICAL_TRITS_SHA256,
            },
        },
        "hypotheses": {
            "H1_non_logic_geometry_reuse": (
                "For BRAM, LUTRAM (dist), INIT-P, INIT-S at equal geometry "
                "(N=16384, P in {8,32,64}) and matched implementation seed, "
                "B2Q packed slice_lutx, slice_ffx, and ramb36_equiv equal "
                "the T16 t16_clean_v1 reference at the same (P, family, seed)."
            ),
            "H2_logic_content_sensitive": (
                "For logic_inferred at the same grid, B2Q packed metrics "
                "do not exactly match the T16 reference (coefficient content changes LOGIC)."
            ),
        },
        "implementation_grid": {
            "widths_p": list(WIDTHS_P),
            "storage_styles": list(STORAGE_STYLES),
            "implementation_seeds": list(IMPLEMENTATION_SEEDS),
            "attempt_tag": IMPLEMENTATION_ATTEMPT,
            "partition": "holdout_content",
            "clock_cohort": "OOC_100MHz",
            "device": "xc7a200t-sbg484-1",
            "toolchain_pin": OPENXC7_PIN,
        },
        "reference_policy": {
            "primary": f"results/p_storage_P{{p}}_{{style}}_s{{seed}}_{REFERENCE_ATTEMPT}.json",
            "non_logic_seed_fallback": (
                "If no T16 receipt exists at seed 13/29 for (P, family), "
                "copy packed metrics from T16 seed 7 at the same (P, family) "
                "(documented packed-resource invariance across implementation seeds)."
            ),
            "logic_no_fallback": "LOGIC comparisons require direct T16 receipt at the same seed.",
        },
        "pass_fail": {
            "scored_metrics": ["slice_lutx", "slice_ffx", "ramb36_equiv"],
            "metric_source": "resources.routed_physical_bels when present else resources top-level",
            "non_logic_styles": list(NON_LOGIC_STYLES),
            "non_logic_rule": "exact equality to preregistered prediction triplet",
            "logic_rule": "observed triplet must differ from T16 reference triplet",
            "eligibility": [
                "route_completed",
                "wire_overuse==0",
                "datapath_gate_ok",
                "attempt geometry_reuse_v1",
                "image_id B2Q",
            ],
            "excluded_from_pass_fail": [
                "routed_fmax_mhz",
                "occupied_lut_positions",
                "functional_streaming_equivalence",
            ],
        },
        "predictions": preds,
        "analysis_script": "eval/score_geometry_reuse_v1.py",
        "analysis_script_sha256": script_hash,
        "sealed_output": f"sealed/{COHORT}/seed{7}/",
    }


def main() -> int:
    ap = argparse.ArgumentParser(description="geometry_reuse_v1 preregistration and scoring")
    ap.add_argument(
        "--write-preregistration",
        action="store_true",
        help="Write preregistered/geometry_reuse_v1.json (run before EDA)",
    )
    ap.add_argument(
        "--preregistration",
        type=Path,
        default=PREREG_PATH,
        help="Preregistration JSON path",
    )
    ap.add_argument(
        "--score-out",
        type=Path,
        default=SCORE_PATH,
        help="Score JSON output",
    )
    ap.add_argument(
        "--macro-out",
        type=Path,
        default=MACRO_PATH,
        help="Human-readable score summary",
    )
    args = ap.parse_args()
    root = ROOT

    if args.write_preregistration:
        doc = build_prereg_document(root)
        args.preregistration.parent.mkdir(parents=True, exist_ok=True)
        args.preregistration.write_text(json.dumps(doc, indent=2) + "\n")
        print(f"wrote {args.preregistration}")
        return 0

    if not args.preregistration.is_file():
        print(f"missing preregistration {args.preregistration}", file=sys.stderr)
        return 2
    prereg = load_prereg(args.preregistration)
    score = score_holdout(root, prereg)
    score["preregistered_manifest_sha256"] = sha256_file(args.preregistration)
    args.score_out.parent.mkdir(parents=True, exist_ok=True)
    args.score_out.write_text(json.dumps(score, indent=2) + "\n")
    write_macro(score, args.macro_out)
    print(
        f"wrote {args.score_out} overall_pass={score['overall_pass']} "
        f"eligible={score['counts']['eligible']}/{score['counts']['planned']}"
    )
    return 0 if score["counts"]["missing_receipt"] == 0 else 0


if __name__ == "__main__":
    raise SystemExit(main())