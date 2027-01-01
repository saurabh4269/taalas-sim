"""Prospective multi-image v2 seals and scorer fixtures."""

from __future__ import annotations

import hashlib
import json
import subprocess
from pathlib import Path

import pytest

from eval.matched_v2.prospective_v2.constants import (
    ANALYSIS_SCRIPT,
    COHORT,
    PLANNED_CELLS,
    PREDICTIONS_PATH,
    PROTOCOL_PATH,
    ROOT,
    SEALS_DIR,
)
from eval.matched_v2.prospective_v2.score import canonical_predictions_body_sha

FIXTURE_DIR = ROOT / "eval/matched_v2/prospective_v2/fixtures"


def _run_freeze_seals() -> None:
    subprocess.check_call(
        ["python3", str(ROOT / "eval/matched_v2/prospective_v2/freeze_seals.py")],
        cwd=ROOT,
    )


def test_seals_frozen_and_predict_row_count() -> None:
    assert PROTOCOL_PATH.is_file(), "run freeze_seals first in CI setup"
    assert PREDICTIONS_PATH.is_file()
    proto = json.loads(PROTOCOL_PATH.read_text())
    preds = json.loads(PREDICTIONS_PATH.read_text())
    assert proto["status"] == "frozen"
    assert preds["status"] == "frozen"
    assert preds["created_before_target_eda"] is True
    assert len(preds["prediction_rows"]) == PLANNED_CELLS
    assert len(proto["holdout_images"]) == 5
    expected_body = canonical_predictions_body_sha(PREDICTIONS_PATH)
    assert preds["predictions_sha256"] == expected_body
    assert proto["analysis_script_sha256"] == hashlib.sha256(
        ANALYSIS_SCRIPT.read_bytes()
    ).hexdigest()


def test_reroute_integrity_records_three_orphan_retractions() -> None:
    from eval.matched_v2.prospective_v2.hash_ledger import (
        REROUTE_REASON_ARCHIVE_LOSS,
        reroute_integrity_records,
    )

    rows = reroute_integrity_records()
    keys = {r["cell_key"] for r in rows}
    assert keys == {
        "MI2_B3Q/P64/s7/init_s",
        "MI2_B3Q/P8/s7/dist",
        "MI2_B3Q/P8/s7/init_s",
    }
    for r in rows:
        assert r.get("prior_ledger_receipt_sha256")
        assert r.get("reroute_reason") == REROUTE_REASON_ARCHIVE_LOSS


def test_scorer_on_synthetic_fixtures() -> None:
    assert PROTOCOL_PATH.is_file()
    subprocess.check_call(
        ["python3", str(FIXTURE_DIR / "make_fixture_receipt.py")],
        cwd=ROOT,
    )
    receipts = sorted((FIXTURE_DIR / "receipts").glob(f"*_{COHORT}.json"))
    assert len(receipts) >= 4
    out = SEALS_DIR / "test_fixture_score.json"
    argv = [
        "score",
        "--fixtures-only",
        "--score-out",
        str(out),
    ]
    # invoke via module
    import sys

    old = sys.argv
    try:
        sys.argv = ["score.py", *[f"--fixture-receipt={r}" for r in receipts], "--fixtures-only", "--score-out", str(out)]
        from eval.matched_v2.prospective_v2 import score as score_mod

        rc = score_mod.main()
    finally:
        sys.argv = old
    assert rc == 0
    doc = json.loads(out.read_text())
    by_verdict = {r["receipt_path"]: r["verdict"] for r in doc["rows"]}
    assert any(v == "h1_match" for v in by_verdict.values())
    assert any(v == "h1_mismatch" for v in by_verdict.values())
    assert any(v == "h2_any_difference" for v in by_verdict.values())
    assert any(v == "h2_failed_exact_match" for v in by_verdict.values())


@pytest.mark.skipif(not (ROOT / ".git").is_dir(), reason="needs git for pickaxe audit")
def test_prior_routing_audit_declares_unrouted_holdouts() -> None:
    audit_path = SEALS_DIR / "prospective_multi_image_v2_prior_routing_audit.json"
    if not audit_path.is_file():
        pytest.skip("seals not generated")
    audit = json.loads(audit_path.read_text())
    for image_id, block in audit["v2_holdout_images"].items():
        assert block["declared_unrouted_prior_to_v2"] in (True, False)