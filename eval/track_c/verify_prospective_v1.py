#!/usr/bin/env python3
"""CI gate: prospective_v1 artifacts match deterministic regeneration (phase 1)."""

from __future__ import annotations

import json
import math
import sys
from pathlib import Path

# CI Zen3 replay vs committed bundle peaked ~3.6e-12 on slice_ffx (PR16 P64 dist seed 7).
PREDICTION_NUMERIC_ATOL = 4e-12
PREDICTION_NUMERIC_RTOL = 0.0
EXPECTED_PRODUCTION_PREDICTION_ROWS = 75
EXPECTED_RIDGE_PREDICTION_ROWS = 25
PRODUCTION_PREDICTION_NUMERIC_FIELDS = (
    "slice_lutx",
    "ramb36_equiv",
    "slice_ffx",
    "routed_fmax_mhz",
    "df_max",
)
# Compared exactly on each committed row (replay supplies the ridge subset).
RIDGE_IDENTIFIER_FIELDS = (
    "configuration_id",
    "image_id",
    "read_parallelism_p",
    "storage_style",
    "evidence",
    "label",
)
COMMITTED_ONLY_IDENTIFIER_FIELDS = (
    "implementation_seed",
    "attempt_tag",
    "partition",
)
EXPECTED_ATTEMPT_TAG = "pr16_prospective_v1"
EXPECTED_PARTITION = "holdout_content"
IMPLEMENTATION_SEEDS = (7, 13, 29)

ROOT = Path(__file__).resolve().parents[2]
DIR = ROOT / "paper" / "track_c" / "preregistered" / "prospective_v1"


def _ridge_key(row: dict) -> tuple[str, int, str]:
    return (
        str(row.get("image_id") or ""),
        int(row.get("read_parallelism_p") or 0),
        str(row.get("storage_style") or "").lower(),
    )


def compare_production_predictions_to_replay(
    committed_rows: list[dict],
    replay_rows: list[dict],
) -> None:
    """Recompute-vs-frozen: exact identifiers/cardinality; numeric atol only."""
    if len(committed_rows) != EXPECTED_PRODUCTION_PREDICTION_ROWS:
        raise ValueError(
            f"production prediction row count {len(committed_rows)}, "
            f"expected {EXPECTED_PRODUCTION_PREDICTION_ROWS}"
        )
    if len(replay_rows) != EXPECTED_RIDGE_PREDICTION_ROWS:
        raise ValueError(
            f"ridge replay row count {len(replay_rows)}, "
            f"expected {EXPECTED_RIDGE_PREDICTION_ROWS}"
        )
    replay_by_ridge = {_ridge_key(r): r for r in replay_rows}
    if len(replay_by_ridge) != EXPECTED_RIDGE_PREDICTION_ROWS:
        raise ValueError("replay ridge keys are not unique")
    seen_cells: set[tuple[str, int, str, int]] = set()
    for row in committed_rows:
        ridge_k = _ridge_key(row)
        seed = int(row.get("implementation_seed") or 0)
        cell = (*ridge_k, seed)
        if cell in seen_cells:
            raise ValueError(f"duplicate committed prediction cell {cell}")
        seen_cells.add(cell)
        if seed not in IMPLEMENTATION_SEEDS:
            raise ValueError(f"unexpected implementation_seed {seed} for {ridge_k}")
        if str(row.get("attempt_tag") or "") != EXPECTED_ATTEMPT_TAG:
            raise ValueError(
                f"attempt_tag mismatch {row.get('attempt_tag')!r} for {cell}"
            )
        if str(row.get("partition") or "") != EXPECTED_PARTITION:
            raise ValueError(
                f"partition mismatch {row.get('partition')!r} for {cell}"
            )
        base = replay_by_ridge.get(ridge_k)
        if not base:
            raise ValueError(f"replay missing ridge cell {ridge_k}")
        for field in RIDGE_IDENTIFIER_FIELDS:
            if field == "read_parallelism_p":
                cv, rv = int(row.get(field) or 0), int(base.get(field) or 0)
            elif field == "storage_style":
                cv, rv = str(row.get(field) or "").lower(), str(base.get(field) or "").lower()
            else:
                cv, rv = row.get(field), base.get(field)
            if cv != rv:
                raise ValueError(
                    f"identifier mismatch {cell} field {field}: {cv!r} vs {rv!r}"
                )
        for field in PRODUCTION_PREDICTION_NUMERIC_FIELDS:
            left = float(row.get(field) or 0)
            right = float(base.get(field) or 0)
            if not math.isfinite(left) or not math.isfinite(right):
                raise ValueError(f"non-finite prediction {cell} {field}")
            if not math.isclose(
                left, right, rel_tol=PREDICTION_NUMERIC_RTOL, abs_tol=PREDICTION_NUMERIC_ATOL
            ):
                raise ValueError(
                    f"prediction numeric mismatch {cell} {field}: {left} vs {right}"
                )
    expected_cells = len(IMPLEMENTATION_SEEDS) * EXPECTED_RIDGE_PREDICTION_ROWS
    if len(seen_cells) != expected_cells:
        raise ValueError(f"committed cell cardinality {len(seen_cells)} != {expected_cells}")


def verify() -> dict[str, object]:
    from eval.score_prospective_v1 import EXPECTED_PROSPECTIVE_BUNDLE_SHA256
    from eval.track_c.prospective_v1 import OUT_DIR, sha256_file

    required = [
        "manifest.json",
        "predictions_production.json",
        "predictions_balanced_sensitivity.json",
        "mapper_choices.json",
        "SHA256SUMS.json",
    ]
    out = OUT_DIR
    for name in required:
        if not (out / name).is_file():
            raise SystemExit(f"missing prospective_v1 artifact: {out / name}")

    sums = json.loads((out / "SHA256SUMS.json").read_text())
    bundle_claim = str(sums.get("prospective_bundle_sha256") or "")
    if bundle_claim != EXPECTED_PROSPECTIVE_BUNDLE_SHA256:
        raise SystemExit(
            f"prospective_bundle_sha256 mismatch: {bundle_claim[:16]}… "
            f"!= {EXPECTED_PROSPECTIVE_BUNDLE_SHA256[:16]}…"
        )
    for name, expected in (sums.get("files") or {}).items():
        if name == "SHA256SUMS.json":
            continue
        actual = sha256_file(out / name)
        if actual != expected:
            raise SystemExit(f"SHA256 mismatch for {name}: {actual[:16]}… != {expected[:16]}…")

    manifest = json.loads((out / "manifest.json").read_text())
    if not manifest.get("untouched_verification", {}).get("untouched_ok"):
        raise SystemExit("manifest untouched_verification.untouched_ok is false")

    prod = json.loads((out / "predictions_production.json").read_text())
    from eval.track_c.sealed_cohorts import compute_freeze_bundle_sha256

    for doc, label in (
        (prod, "production"),
        (
            json.loads((out / "predictions_balanced_sensitivity.json").read_text()),
            "balanced",
        ),
        (json.loads((out / "mapper_choices.json").read_text()), "mapper"),
    ):
        actual = compute_freeze_bundle_sha256(doc)
        claimed = str(doc.get("bundle_sha256") or "")
        if actual != claimed:
            raise SystemExit(f"{label} bundle_sha256 mismatch")

    from eval.track_c.analysis import load_multi_image_calibration_pool
    from eval.track_c.model import fit_production_model
    from eval.track_c.prospective_v1 import prospective_workloads
    from eval.track_c.tournament import freeze_mapper_predictions

    cal_prod = load_multi_image_calibration_pool(ROOT / "results")
    replay_model, _ = fit_production_model(cal_prod)
    replay_freeze, _ = freeze_mapper_predictions(
        replay_model, prospective_workloads(), cohort="prospective_v1_replay"
    )
    try:
        compare_production_predictions_to_replay(
            prod.get("predictions") or [],
            replay_freeze.get("predictions") or [],
        )
    except ValueError as exc:
        raise SystemExit(str(exc)) from exc

    regen_git_head = str(manifest.get("git_head") or "")

    return {
        "status": "ok",
        "prospective_bundle_sha256": bundle_claim,
        "production_bundle_sha256": prod.get("bundle_sha256"),
        "git_head_manifest": manifest.get("git_head"),
        "logical_trits_sha256": manifest.get("logical_trits_sha256"),
        "regen_git_head": regen_git_head,
    }


def main() -> None:
    from eval.track_c.verify_t32_freeze_replay import apply_deterministic_replay_env

    apply_deterministic_replay_env()
    print(json.dumps(verify(), indent=2))


if __name__ == "__main__":
    try:
        main()
    except SystemExit as exc:
        print(str(exc), file=sys.stderr)
        raise SystemExit(1) from exc