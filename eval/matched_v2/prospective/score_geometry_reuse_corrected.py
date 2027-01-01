#!/usr/bin/env python3
"""Score corrected-series B2Q holdout against sealed protocol + prediction artifacts."""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path
from typing import Any

from eval.matched_v2.prospective.geometry_reuse_protocol import (
    CORRECTED_COHORT,
    HOLDOUT_IMAGE_ID,
    PREDICTIONS_PATH,
    PROTOCOL_PATH,
    ROOT,
    STORAGE_STYLES,
    WIDTHS_P_CORRECTED,
    IMPLEMENTATION_SEEDS,
)

SCORE_DIR = ROOT / "results/matched_v2/prospective/score"


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def load_predictions(path: Path) -> dict[str, Any]:
    doc = json.loads(path.read_text())
    if doc.get("phase") != "predictions":
        raise SystemExit(f"{path} is not a predictions seal (phase={doc.get('phase')!r})")
    return doc


def assert_predictions_ordering(protocol: dict[str, Any], predictions: dict[str, Any]) -> None:
    expected_proto = predictions.get("protocol_sha256")
    actual_proto = protocol.get("protocol_sha256")
    if expected_proto and actual_proto and expected_proto != actual_proto:
        raise SystemExit("predictions seal protocol_sha256 mismatch")
    if predictions.get("created_before_target_eda") is not True:
        raise SystemExit("predictions seal must assert created_before_target_eda")


def main() -> int:
    ap = argparse.ArgumentParser(description="Corrected prospective geometry-reuse scoring")
    ap.add_argument("--write-protocol", action="store_true")
    ap.add_argument("--protocol", type=Path, default=PROTOCOL_PATH)
    ap.add_argument("--predictions", type=Path, default=PREDICTIONS_PATH)
    ap.add_argument("--score-out", type=Path, default=SCORE_DIR / "geometry_reuse_corrected_v1_score.json")
    args = ap.parse_args()

    if args.write_protocol:
        from eval.matched_v2.prospective.geometry_reuse_protocol import write_corrected_protocol

        out = write_corrected_protocol(args.protocol)
        print(f"wrote {out}")
        return 0

    if not args.predictions.is_file():
        print(
            f"missing predictions seal {args.predictions}; "
            "target EDA must not run",
            file=sys.stderr,
        )
        return 2
    if not args.protocol.is_file():
        print(f"missing protocol {args.protocol}", file=sys.stderr)
        return 2

    protocol = json.loads(args.protocol.read_text())
    predictions = load_predictions(args.predictions)
    assert_predictions_ordering(protocol, predictions)

    score: dict[str, Any] = {
        "schema": "geometry-reuse-corrected-v1-score",
        "cohort": CORRECTED_COHORT,
        "holdout_image_id": HOLDOUT_IMAGE_ID,
        "protocol_sha256": protocol.get("protocol_sha256"),
        "predictions_sha256": sha256_file(args.predictions),
        "timing_label": "nextpnr_timed / post-synth measured_eda",
        "status": "scoring_stub_until_target_receipts",
        "planned_cells": len(WIDTHS_P_CORRECTED)
        * len(STORAGE_STYLES)
        * len(IMPLEMENTATION_SEEDS),
        "receipts_found": 0,
        "note": (
            "Full score aggregation runs when results/matched_v2/prospective/runs/ "
            "receipts exist; reuse eval/geometry_reuse_v1_lib packed_triplet helpers."
        ),
    }
    args.score_out.parent.mkdir(parents=True, exist_ok=True)
    args.score_out.write_text(json.dumps(score, indent=2) + "\n")
    print(f"wrote {args.score_out} (stub)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())