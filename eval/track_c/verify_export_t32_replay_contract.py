"""Export-only T32 replay checks (reseal parity pin; not canonical digest pair)."""

from __future__ import annotations

import hashlib
import json
from pathlib import Path
from typing import Any

from eval.track_c.t32_replay_contract import (
    ROUNDED_MODEL_DIGEST_SHA256,
    compare_policy_selections,
    verify_committed_freeze_payload,
)
from eval.track_c.t32_rounded_model_digest import rounded_model_digest_sha256_from_dict
from eval.track_c.verify_t32_freeze_replay import load_t2_clean_replication, seed_swing_table


def _predictions_digest(predictions: list[dict[str, Any]]) -> str:
    payload = json.dumps(predictions, sort_keys=True, separators=(",", ":"))
    return hashlib.sha256(payload.encode("utf-8")).hexdigest()


def verify_export_replay_contract(
    committed: dict[str, Any],
    replayed: dict[str, Any],
    model_dict: dict[str, Any],
    *,
    results_dir: Path,
    export_root: Path,
) -> dict[str, str]:
    verify_committed_freeze_payload(committed)
    rounded = rounded_model_digest_sha256_from_dict(model_dict)
    if rounded != ROUNDED_MODEL_DIGEST_SHA256:
        raise SystemExit(
            f"rounded_model_digest_sha256 {rounded} != expected {ROUNDED_MODEL_DIGEST_SHA256}"
        )
    mapping_path = export_root / "anon" / "RESEAL_MAPPING.json"
    if not mapping_path.is_file():
        raise SystemExit(f"missing {mapping_path}")
    mapping = json.loads(mapping_path.read_text())
    expected_pin = str(mapping.get("export_t32_predictions_sha256") or "")
    max_diff = mapping.get("export_t32_reseal_prediction_max_abs_diff")
    if not expected_pin:
        raise SystemExit("RESEAL_MAPPING missing export_t32_predictions_sha256")
    if max_diff not in (0, 0.0):
        raise SystemExit(
            f"export build recorded non-zero reseal prediction drift: {max_diff}"
        )
    actual = _predictions_digest(replayed.get("predictions") or [])
    if actual != expected_pin:
        raise SystemExit(
            f"T32 export replay predictions sha256 mismatch: {actual[:16]}… "
            f"!= mapping {expected_pin[:16]}…"
        )
    swing_by_p = seed_swing_table(load_t2_clean_replication(results_dir))
    compare_policy_selections(
        committed.get("predictions") or [],
        replayed.get("predictions") or [],
        swing_by_p=swing_by_p,
    )
    return {
        "replay_variant": "export_reseal_parity",
        "rounded_model_digest_sha256": rounded,
    }