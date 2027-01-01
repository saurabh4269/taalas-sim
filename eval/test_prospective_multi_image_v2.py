"""Prospective multi-image v2 seals and scorer fixtures."""

from __future__ import annotations

import hashlib
import json
import os
import subprocess
import sys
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


def _subprocess_env() -> dict[str, str]:
    env = os.environ.copy()
    env["PYTHONPATH"] = str(ROOT) + os.pathsep + env.get("PYTHONPATH", "")
    return env


def _run_freeze_seals() -> None:
    subprocess.check_call(
        [sys.executable, str(ROOT / "eval/matched_v2/prospective_v2/freeze_seals.py")],
        cwd=ROOT,
        env=_subprocess_env(),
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


def test_reroute_integrity_records_empty_after_b3q_restore() -> None:
    from eval.matched_v2.prospective_v2.hash_ledger import reroute_integrity_records

    assert reroute_integrity_records() == []


def test_frozen_score_py_matches_protocol_pin() -> None:
    expected = "5824116d33cb7b0881a1418edced3d0af050d2523feba83d38b22a4b8622468b"
    actual = hashlib.sha256(ANALYSIS_SCRIPT.read_bytes()).hexdigest()
    assert actual == expected
    proto = json.loads(PROTOCOL_PATH.read_text())
    assert proto["analysis_script_sha256"] == expected


def test_record_routing_failure_refuses_exit_zero() -> None:
    r = subprocess.run(
        [
            sys.executable,
            "-m",
            "eval.matched_v2.prospective_v2.record_routing_failure",
            "--image-id",
            "MI2_B0K",
            "--family",
            "bram",
            "--p",
            "8",
            "--seed",
            "7",
            "--attempt-id",
            "test",
            "--exit-code",
            "0",
            "--log-path",
            str(ROOT / "eval/test_prospective_multi_image_v2.py"),
        ],
        cwd=ROOT,
        env=_subprocess_env(),
        capture_output=True,
    )
    assert r.returncode == 2


def test_routing_shard_manifest_covers_missing_ledger_keys() -> None:
    from eval.matched_v2.prospective_v2.verify_routing_shard_manifest import missing_keys
    import json
    from eval.matched_v2.prospective_v2.verify_routing_shard_manifest import DEFAULT_MANIFEST

    from eval.matched_v2.prospective_v2.hash_ledger import load_ledger

    manifest = json.loads(DEFAULT_MANIFEST.read_text())
    assigned = [k for s in manifest["shards"] for k in s["cells"]]
    assert len(assigned) == len(set(assigned)) == 25
    missing = missing_keys()
    gated = {e["cell_key"] for e in load_ledger().get("entries", [])}
    for key in assigned:
        assert key in missing or key in gated, key


def test_scorer_sidecar_annotates_without_changing_verdicts() -> None:
    from eval.matched_v2.prospective_v2.score_integrity_sidecar import annotate_score

    sample = {
        "rows": [
            {"key": "MI2_B0K|P8|bram|s7", "verdict": "h1_mismatch"},
                {
                    "key": "MI2_DEG_Z|P8|bram|s7",
                    "image_id": "MI2_DEG_Z",
                    "hypothesis": "H1_non_logic_packed_reuse",
                    "boundary_image": True,
                    "verdict": "h1_match",
                },
        ]
    }
    out = annotate_score(dict(sample))
    assert out["rows"][0]["verdict"] == "h1_mismatch"
    assert out["prediction_reference_mismatch_disclosed"] is True
    assert out["boundary_degenerate_image_id"] == "MI2_DEG_Z"
    assert len(out["boundary_degenerate_rows"]) == 1
    sample["h1_boundary_degenerate"] = {"count": 0}
    sample["rows"].append(
        {
            "key": "MI2_DEG_Z|P8|logic_inferred|s7",
            "image_id": "MI2_DEG_Z",
            "hypothesis": "H2_logic_content_sensitive",
            "boundary_image": True,
            "verdict": "h2_any_difference",
        }
    )
    out2 = annotate_score(dict(sample))
    assert out2["boundary_degenerate_report"]["all_mi2_deg_z_scored_rows"] == 2
    assert out2["boundary_degenerate_report"]["h1_boundary_non_logic_rows"] == 1
    assert out2["boundary_degenerate_report"]["h2_boundary_logic_rows"] == 1


def test_scorer_on_synthetic_fixtures() -> None:
    assert PROTOCOL_PATH.is_file()
    subprocess.check_call(
        [sys.executable, str(FIXTURE_DIR / "make_fixture_receipt.py")],
        cwd=ROOT,
        env=_subprocess_env(),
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