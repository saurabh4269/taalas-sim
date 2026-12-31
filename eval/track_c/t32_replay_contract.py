"""T32 freeze replay contract (ADR-116): constants, prediction checks, policy selections."""

from __future__ import annotations

import hashlib
import json
import math
from pathlib import Path
from typing import Any

from eval.track_c.sealed_cohorts import (
    CANONICAL_T32_BUNDLE_SHA256,
    compute_freeze_bundle_sha256,
    t32_clean_v1_workloads,
)
from eval.track_c.tournament import POLICIES, baseline_scenario

REFERENCE_PATH = Path(__file__).resolve().parent / "t32_replay_reference.json"


def load_replay_reference() -> dict[str, Any]:
    return json.loads(REFERENCE_PATH.read_text())


REF = load_replay_reference()
COMMITTED_MODEL_DIGEST_SHA256 = str(REF["committed_model_digest_sha256"])
COMMITTED_BUNDLE_SHA256 = str(REF["committed_bundle_sha256"])
ALTERNATE_MODEL_DIGEST_SHA256 = str(REF["alternate_replay_model_digest_sha256"])
ALTERNATE_REPLAY_BUNDLE_SHA256 = str(REF["alternate_replay_bundle_sha256"])
ROUNDED_MODEL_DIGEST_SHA256 = str(REF["rounded_model_digest_sha256"])
PREDICTION_ATOL = float(REF["prediction_numeric_atol"])
PREDICTION_RTOL = float(REF["prediction_numeric_rtol"])
EXPECTED_PREDICTION_ROWS = int(REF["prediction_row_count"])

ALLOWED_REPLAY_PAIRS: frozenset[tuple[str, str]] = frozenset(
    {
        (COMMITTED_MODEL_DIGEST_SHA256, COMMITTED_BUNDLE_SHA256),
        (ALTERNATE_MODEL_DIGEST_SHA256, ALTERNATE_REPLAY_BUNDLE_SHA256),
    }
)

PREDICTION_NUMERIC_FIELDS = (
    "slice_lutx",
    "ramb36_equiv",
    "slice_ffx",
    "routed_fmax_mhz",
    "df_max",
)
PREDICTION_IDENTIFIER_FIELDS = (
    "configuration_id",
    "image_id",
    "read_parallelism_p",
    "storage_style",
    "evidence",
    "label",
)


PINNED_REFERENCE_FILE_SHA256 = (
    "fe6bac08067c358b2cec5f056ae9bc9db57f38e7f12f5d40b08798b07b36b534"
)


def assert_reference_file_integrity() -> None:
    actual = hashlib.sha256(REFERENCE_PATH.read_bytes()).hexdigest()
    if actual != PINNED_REFERENCE_FILE_SHA256:
        raise AssertionError(
            f"t32_replay_reference.json sha256 mismatch: {actual} vs pinned "
            f"{PINNED_REFERENCE_FILE_SHA256}"
        )


def verify_committed_freeze_payload(committed: dict[str, Any]) -> None:
    if committed.get("model_digest_sha256") != COMMITTED_MODEL_DIGEST_SHA256:
        raise ValueError(
            "committed freeze model_digest must remain canonical c6cfb23b… only"
        )
    recomputed = compute_freeze_bundle_sha256(committed)
    if recomputed != COMMITTED_BUNDLE_SHA256:
        raise ValueError(
            f"committed freeze recomputed bundle {recomputed[:16]}… "
            f"!= {COMMITTED_BUNDLE_SHA256[:16]}…"
        )
    stored = str(committed.get("bundle_sha256") or "")
    if stored != recomputed:
        raise ValueError(
            "committed freeze stored bundle_sha256 does not match payload recompute"
        )


def classify_replay_pair(
    model_digest: str,
    bundle_sha256: str,
    *,
    extra_pairs: frozenset[tuple[str, str]] | None = None,
) -> str:
    pair = (model_digest, bundle_sha256)
    allowed = ALLOWED_REPLAY_PAIRS | (extra_pairs or frozenset())
    if pair not in allowed:
        raise ValueError(f"replay digest pair not allowed: {model_digest} / {bundle_sha256}")
    if pair == (COMMITTED_MODEL_DIGEST_SHA256, COMMITTED_BUNDLE_SHA256):
        return "canonical"
    if pair == (ALTERNATE_MODEL_DIGEST_SHA256, ALTERNATE_REPLAY_BUNDLE_SHA256):
        return "alternate"
    return "export_reseal"


def predictions_to_map(rows: list[dict[str, Any]]) -> dict[tuple[str, int, str], dict[str, Any]]:
    out: dict[tuple[str, int, str], dict[str, Any]] = {}
    for row in rows:
        key = (
            str(row.get("image_id") or ""),
            int(row.get("read_parallelism_p") or 0),
            str(row.get("storage_style") or "").lower(),
        )
        out[key] = row
    return out


def _prediction_row_key(row: dict[str, Any]) -> tuple[str, int, str]:
    return (
        str(row.get("image_id") or ""),
        int(row.get("read_parallelism_p") or 0),
        str(row.get("storage_style") or "").lower(),
    )


def compare_predictions_to_committed(
    committed_rows: list[dict[str, Any]],
    replayed_rows: list[dict[str, Any]],
    *,
    numeric_atol: float | None = None,
    numeric_rtol: float | None = None,
) -> None:
    atol = PREDICTION_ATOL if numeric_atol is None else numeric_atol
    rtol = PREDICTION_RTOL if numeric_rtol is None else numeric_rtol
    if len(committed_rows) != EXPECTED_PREDICTION_ROWS:
        raise ValueError(f"committed prediction row count {len(committed_rows)}")
    if len(replayed_rows) != EXPECTED_PREDICTION_ROWS:
        raise ValueError(f"replayed prediction row count {len(replayed_rows)}")
    committed_by = {_prediction_row_key(r): r for r in committed_rows}
    replayed_by = {_prediction_row_key(r): r for r in replayed_rows}
    if set(committed_by) != set(replayed_by):
        raise ValueError("prediction workload keys differ between committed and replay")
    max_abs = 0.0
    for key in committed_by:
        c_row = committed_by[key]
        r_row = replayed_by[key]
        for field in PREDICTION_IDENTIFIER_FIELDS:
            if c_row.get(field) != r_row.get(field):
                raise ValueError(
                    f"prediction identifier mismatch {key} field {field}: "
                    f"{c_row.get(field)!r} vs {r_row.get(field)!r}"
                )
        for field in PREDICTION_NUMERIC_FIELDS:
            cv = c_row.get(field)
            rv = r_row.get(field)
            if not (math.isfinite(float(cv)) and math.isfinite(float(rv))):
                raise ValueError(f"non-finite prediction {key} {field}")
            cvf, rvf = float(cv), float(rv)
            if not math.isclose(cvf, rvf, rel_tol=rtol, abs_tol=atol):
                raise ValueError(
                    f"prediction numeric mismatch {key} {field}: {cvf} vs {rvf}"
                )
            max_abs = max(max_abs, abs(cvf - rvf))


def policy_selections(
    frozen_map: dict[tuple[str, int, str], dict[str, Any]],
    *,
    swing_by_p: dict[int, float],
) -> dict[str, dict[str, str | None]]:
    scenario = baseline_scenario()
    ctx = {"scenario": scenario, "seed_swing_by_p": swing_by_p}
    out: dict[str, dict[str, str | None]] = {}
    for image, p, n_trits in t32_clean_v1_workloads():
        wk = f"{image}|P{p}"
        out[wk] = {}
        for policy_name, policy_fn in POLICIES.items():
            fam, _label, _row = policy_fn(image, p, n_trits, frozen_map, ctx)
            out[wk][policy_name] = fam
    return out


def compare_policy_selections(
    committed_rows: list[dict[str, Any]],
    replayed_rows: list[dict[str, Any]],
    *,
    swing_by_p: dict[int, float],
) -> None:
    c_map = predictions_to_map(committed_rows)
    r_map = predictions_to_map(replayed_rows)
    c_sel = policy_selections(c_map, swing_by_p=swing_by_p)
    r_sel = policy_selections(r_map, swing_by_p=swing_by_p)
    if c_sel != r_sel:
        raise ValueError(
            f"tournament policy selections differ committed vs replay: "
            f"{json.dumps({'committed': c_sel, 'replayed': r_sel}, sort_keys=True)[:800]}"
        )