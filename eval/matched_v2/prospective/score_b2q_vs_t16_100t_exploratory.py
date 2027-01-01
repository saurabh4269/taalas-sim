#!/usr/bin/env python3
"""Exploratory 100T score: B2Q holdout vs T16 reference (same cohort as sealed 200T scorer criteria)."""

from __future__ import annotations

import argparse
import json
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

from eval.geometry_reuse_v1_lib import packed_triplet, prediction_key
from eval.matched_v2.prospective.geometry_reuse_protocol import (
    IMPLEMENTATION_SEEDS,
    STORAGE_STYLES,
    WIDTHS_P_CORRECTED,
)
from eval.matched_v2.prospective.source_closure import validate_bound_core_receipt

ROOT = Path(__file__).resolve().parents[3]
LABEL = (
    "exploratory replication (not preregistered; 100T B2Q results were generated before "
    "200T scoring and disclosed in amendment 073000Z)"
)
SEALED_SCORER_REF = "eval/matched_v2/prospective/score_geometry_reuse_corrected.py @ #144 8911dea5"
STYLE_MAP = {
    "bram": "bram",
    "lutram": "dist",
    "init_p": "init_p",
    "init_s": "init_s",
    "logic": "logic_inferred",
}
LOGIC_STYLE = "logic_inferred"


def compare_row(
    *,
    key: str,
    predicted: dict[str, Any],
    observed: dict[str, Any],
    storage_style: str,
) -> dict[str, Any]:
    """Same H1/H2 rules as sealed `score_geometry_reuse_corrected.py` (#144 8911dea5)."""
    pred_triplet = predicted.get("predicted") or {}
    obs_tuple = packed_triplet(observed)
    if obs_tuple is None:
        raise ValueError(f"cannot read packed triplet from observed receipt {key}")
    obs_triplet = {
        "slice_lutx": obs_tuple[0],
        "slice_ffx": obs_tuple[1],
        "ramb36_equiv": obs_tuple[2],
    }
    out: dict[str, Any] = {
        "key": key,
        "storage_style": storage_style,
        "predicted": pred_triplet,
        "observed": obs_triplet,
        "delta": {
            k: obs_triplet[k] - (pred_triplet.get(k) or 0)
            for k in ("slice_lutx", "slice_ffx", "ramb36_equiv")
        },
    }
    if storage_style == LOGIC_STYLE:
        out["hypothesis"] = "H2_logic_content_sensitive"
        out["criterion"] = "reject_exact_match"
        out["h1_exact_reuse"] = False
        out["eligible"] = any(
            pred_triplet.get(k) != obs_triplet[k]
            for k in ("slice_lutx", "slice_ffx", "ramb36_equiv")
        )
        out["verdict"] = "h2_any_difference" if out["eligible"] else "h2_failed_exact_match"
    else:
        out["hypothesis"] = "H1_non_logic_packed_reuse"
        out["criterion"] = "exact_triplet_match"
        out["h1_exact_reuse"] = all(
            pred_triplet.get(k) == obs_triplet[k]
            for k in ("slice_lutx", "slice_ffx", "ramb36_equiv")
        )
        out["eligible"] = True
        out["verdict"] = "h1_match" if out["h1_exact_reuse"] else "h1_mismatch"
    return out


def load_receipt(path: Path) -> dict[str, Any]:
    return json.loads(path.read_text())


def receipt_paths(runs_root: Path, image: str, p: int, seed: int, family: str) -> Path:
    style = STYLE_MAP[family]
    return (
        runs_root
        / image
        / f"P{p}"
        / f"s{seed}"
        / image
        / f"p_storage_P{p}_{style}_s{seed}_geometry_reuse_corrected_v1.json"
    )


def triplet_dict(doc: dict[str, Any]) -> dict[str, int]:
    t = packed_triplet(doc)
    if t is None:
        raise ValueError("missing packed triplet")
    return {"slice_lutx": t[0], "slice_ffx": t[1], "ramb36_equiv": t[2]}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument(
        "--b2q-root",
        type=Path,
        default=ROOT / "results/matched_v2/device_replication/b2q_target",
    )
    ap.add_argument(
        "--t16-root",
        type=Path,
        default=ROOT / "results/matched_v2/device_replication/t16_reference",
    )
    ap.add_argument(
        "--out-json",
        type=Path,
        default=ROOT
        / "results/matched_v2/device_replication/score/b2q_vs_t16_100t_exploratory.json",
    )
    ap.add_argument(
        "--out-md",
        type=Path,
        default=ROOT
        / "results/matched_v2/device_replication/score/b2q_vs_t16_100t_exploratory.md",
    )
    args = ap.parse_args()

    rows: list[dict[str, Any]] = []
    missing: list[dict[str, Any]] = []
    invalid: list[dict[str, Any]] = []

    for seed in IMPLEMENTATION_SEEDS:
        for p in WIDTHS_P_CORRECTED:
            for family, style in [
                ("bram", "bram"),
                ("lutram", "dist"),
                ("init_p", "init_p"),
                ("init_s", "init_s"),
                ("logic", "logic_inferred"),
            ]:
                key = prediction_key(p=p, style=style, seed=seed)
                t16_p = receipt_paths(args.t16_root, "T16", p, seed, family)
                b2q_p = receipt_paths(args.b2q_root, "B2Q", p, seed, family)
                if not t16_p.is_file() or not b2q_p.is_file():
                    missing.append(
                        {
                            "key": key,
                            "family": family,
                            "p": p,
                            "seed": seed,
                            "t16": t16_p.is_file(),
                            "b2q": b2q_p.is_file(),
                        }
                    )
                    continue
                t16_doc = load_receipt(t16_p)
                b2q_doc = load_receipt(b2q_p)
                cell_invalid = False
                for path, doc in ((t16_p, t16_doc), (b2q_p, b2q_doc)):
                    issues = validate_bound_core_receipt(doc)
                    if issues:
                        invalid.append(
                            {
                                "key": key,
                                "path": str(path.relative_to(ROOT)),
                                "issues": issues,
                            }
                        )
                        cell_invalid = True
                if cell_invalid:
                    continue
                pred_wrap = {"predicted": triplet_dict(t16_doc)}
                row = compare_row(
                    key=key,
                    predicted=pred_wrap,
                    observed=b2q_doc,
                    storage_style=style,
                )
                row["t16_receipt_path"] = str(t16_p.relative_to(ROOT))
                row["b2q_receipt_path"] = str(b2q_p.relative_to(ROOT))
                row["t16_triplet"] = pred_wrap["predicted"]
                row["b2q_triplet"] = triplet_dict(b2q_doc)
                rows.append(row)

    planned = len(WIDTHS_P_CORRECTED) * len(STORAGE_STYLES) * len(IMPLEMENTATION_SEEDS)
    complete = len(rows) == planned and not missing and not invalid
    h1 = [r for r in rows if r["hypothesis"] == "H1_non_logic_packed_reuse"]
    h2 = [r for r in rows if r["hypothesis"] == "H2_logic_content_sensitive"]

    score: dict[str, Any] = {
        "schema": "b2q-vs-t16-100t-exploratory-score",
        "label": LABEL,
        "scoring_criteria_ref": SEALED_SCORER_REF,
        "device": "xc7a100t-csg324-1",
        "cohort": "geometry_reuse_corrected_v1",
        "comparison": "B2Q observed vs T16 reference (same cell keys)",
        "h1_rule": "exact_triplet_match on non-logic (B2Q packed == T16 packed)",
        "h2_rule": "any_difference on logic_inferred (B2Q packed != T16 packed)",
        "scored_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "status": "scored_cohort_complete" if complete else "incomplete",
        "planned_cells": planned,
        "scored_rows": len(rows),
        "missing_cells": missing,
        "invalid_receipts": invalid,
        "h1_non_logic": {
            "count": len(h1),
            "exact_matches": sum(1 for r in h1 if r.get("h1_exact_reuse")),
            "mismatches": sum(1 for r in h1 if not r.get("h1_exact_reuse")),
        },
        "h2_logic": {
            "count": len(h2),
            "any_difference": sum(1 for r in h2 if r.get("eligible")),
            "exact_match_failures": sum(1 for r in h2 if not r.get("eligible")),
        },
        "rows": rows,
        "mismatches": [
            r
            for r in rows
            if (r["hypothesis"] == "H1_non_logic_packed_reuse" and not r.get("h1_exact_reuse"))
            or (r["hypothesis"] == "H2_logic_content_sensitive" and not r.get("eligible"))
        ],
    }

    args.out_json.parent.mkdir(parents=True, exist_ok=True)
    args.out_json.write_text(json.dumps(score, indent=2) + "\n")

    md = [
        "# B2Q vs T16 on XC7A100T (exploratory)",
        "",
        LABEL,
        "",
        f"Criteria: same as sealed 200T scorer (`{SEALED_SCORER_REF}`).",
        "",
        "## Headline counts",
        "",
        f"- **H1 (non-logic):** {score['h1_non_logic']['exact_matches']}/"
        f"{score['h1_non_logic']['count']} exact triplet match",
        f"- **H2 (logic):** {score['h2_logic']['any_difference']}/"
        f"{score['h2_logic']['count']} any-difference",
        "",
        f"Status: `{score['status']}` ({len(rows)}/{planned} cells scored).",
        "",
        "Full per-cell table: `b2q_vs_t16_100t_exploratory.json`.",
    ]
    args.out_md.write_text("\n".join(md) + "\n")

    print(
        f"H1 exact {score['h1_non_logic']['exact_matches']}/{score['h1_non_logic']['count']} "
        f"H2 differ {score['h2_logic']['any_difference']}/{score['h2_logic']['count']}"
    )
    return 0 if complete else 2


if __name__ == "__main__":
    raise SystemExit(main())