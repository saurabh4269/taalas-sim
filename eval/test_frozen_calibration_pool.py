"""Regression: production calibration pool ignores extra T16 replication receipts."""

from __future__ import annotations

import json
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from eval.track_c.analysis import (
    assert_frozen_production_calibration_pool,
    load_multi_image_calibration_pool,
    multi_image_calibration_pool_bytes_sha256,
)


def test_production_pool_matches_frozen_hash_on_results() -> None:
    rows = load_multi_image_calibration_pool(ROOT / "results")
    assert len(rows) == 64
    assert_frozen_production_calibration_pool(rows)


def test_extra_t16_p64_replication_receipt_does_not_change_pool(tmp_path: Path) -> None:
    rows = load_multi_image_calibration_pool(ROOT / "results")
    baseline_hash = multi_image_calibration_pool_bytes_sha256(rows)
    for row in rows:
        src = Path(str(row["_path"]))
        shutil.copy2(src, tmp_path / src.name)
    donor = ROOT / "results" / "p_storage_P64_init_s_s1_t16_clean_v1.json"
    fake = tmp_path / "p_storage_P64_init_s_s99_t16_clean_v1.json"
    shutil.copy2(donor, fake)
    doc = json.loads(fake.read_text(encoding="utf-8"))
    doc.setdefault("seed", {})["implementation"] = 99
    fake.write_text(json.dumps(doc, indent=2) + "\n", encoding="utf-8")

    rows_after = load_multi_image_calibration_pool(
        tmp_path, enforce_frozen_production_pool=True
    )
    assert len(rows_after) == 64
    assert multi_image_calibration_pool_bytes_sha256(rows_after) == baseline_hash


if __name__ == "__main__":
    import pytest

    raise SystemExit(pytest.main([__file__, "-q"]))