#!/usr/bin/env python3
"""CI gate: prospective_v1 artifacts match deterministic regeneration (phase 1)."""

from __future__ import annotations

import json
import math
import sys
from pathlib import Path

PREDICTION_NUMERIC_ATOL = 2e-12
PREDICTION_NUMERIC_RTOL = 0.0

ROOT = Path(__file__).resolve().parents[2]
DIR = ROOT / "paper" / "track_c" / "preregistered" / "prospective_v1"


def verify() -> dict[str, object]:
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

    # Replay production predictions (determinism); skip manifest rewrite.
    from eval.track_c.analysis import (
        load_balanced_multi_image_calibration_pool,
        load_multi_image_calibration_pool,
    )
    from eval.track_c.model import fit_balanced_sensitivity_model, fit_production_model
    from eval.track_c.prospective_v1 import prospective_workloads
    from eval.track_c.tournament import freeze_mapper_predictions

    cal_prod = load_multi_image_calibration_pool(ROOT / "results")
    replay_model, _ = fit_production_model(cal_prod)
    replay_freeze, _ = freeze_mapper_predictions(
        replay_model, prospective_workloads(), cohort="prospective_v1_replay"
    )
    replay_rows = {
        (
            str(r.get("image_id")),
            int(r.get("read_parallelism_p")),
            str(r.get("storage_style")),
        ): r
        for r in replay_freeze.get("predictions") or []
    }
    for row in prod.get("predictions") or []:
        key = (
            str(row.get("image_id")),
            int(row.get("read_parallelism_p") or 0),
            str(row.get("storage_style") or ""),
        )
        base = replay_rows.get(key)
        if not base:
            raise SystemExit(f"replay missing prediction cell {key}")
        for field in (
            "slice_lutx",
            "ramb36_equiv",
            "slice_ffx",
            "routed_fmax_mhz",
            "df_max",
        ):
            left = float(row.get(field) or 0)
            right = float(base.get(field) or 0)
            if not math.isclose(
                left, right, rel_tol=PREDICTION_NUMERIC_RTOL, abs_tol=PREDICTION_NUMERIC_ATOL
            ):
                raise SystemExit(
                    f"prediction mismatch {key} field {field}: {left} vs {right}"
                )

    regen_git_head = str(manifest.get("git_head") or "")

    return {
        "status": "ok",
        "prospective_bundle_sha256": sums.get("prospective_bundle_sha256"),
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