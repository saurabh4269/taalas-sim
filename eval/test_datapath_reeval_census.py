"""Guard: datapath reeval sidecar tracks live receipt census (Codex review #5)."""

from __future__ import annotations

import hashlib
import json
from pathlib import Path

from eval.datapath_reeval import (
    DEFAULT_OUT,
    iter_cohort_receipt_paths,
    reeval_receipt,
    run_reeval,
)

ROOT = Path(__file__).resolve().parents[1]


def test_datapath_reeval_sidecar_matches_live_census() -> None:
    paths = iter_cohort_receipt_paths()
    assert paths, "no cohort receipts on disk"
    live_rows = [reeval_receipt(p) for p in paths]
    if not DEFAULT_OUT.is_file():
        run_reeval()
    doc = json.loads(DEFAULT_OUT.read_text())
    committed = doc.get("receipts") or []
    assert len(committed) == len(paths) == len(live_rows)
    assert doc["summary"]["receipt_count"] == len(paths)
    by_path = {str(r["path"]): r for r in committed}
    for live in live_rows:
        rel = live["path"]
        assert rel in by_path, f"missing sidecar row for {rel}"
        row = by_path[rel]
        assert row["sha256"] == live["sha256"]
        assert row["datapath_gate_ok_corrected"] == live["datapath_gate_ok_corrected"]
        assert row["flag_flipped"] == live["flag_flipped"]
    live_flip = sum(1 for r in live_rows if r.get("flag_flipped"))
    assert doc["summary"]["flip_count"] == live_flip


def test_datapath_reeval_flip_count_current_census() -> None:
    """Expected 79 corrected INIT flags on 442-receipt census (post-ADR-115 P64 receipts)."""
    if not DEFAULT_OUT.is_file():
        run_reeval()
    doc = json.loads(DEFAULT_OUT.read_text())
    paths = iter_cohort_receipt_paths()
    assert doc["summary"]["receipt_count"] == len(paths)
    if len(paths) >= 442:
        assert doc["summary"]["flip_count"] == 79