"""Held-out split provenance and disjointness (CPU only)."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))


def test_official_manifest_is_held_out() -> None:
    from model.val_windows import MANIFEST, build_manifest, load_manifest

    data = load_manifest()
    assert data.get("held_out_claim_valid") is True
    assert data.get("split_mode") == "official_hf_validation"
    assert data.get("dataset_revision")
    assert len(data["windows"]) == 4
    rebuild = build_manifest(seed=data["seed"], val_char_budget=data["val_char_budget"])
    assert rebuild["manifest_sha256"] == data["manifest_sha256"], "manifest not reproducible"
    on_disk = json.loads(MANIFEST.read_text())
    assert on_disk["manifest_sha256"] == data["manifest_sha256"]
    print("held-out manifest ok", data["manifest_sha256"][:12])


def test_train_val_story_disjoint() -> None:
    from model.dataset_tinystories import (
        DATASET_REVISION,
        load_tinystories_official,
    )

    corpus = load_tinystories_official(
        train_char_budget=200_000,
        val_char_budget=100_000,
    )
    assert corpus.provenance["story_hash_disjoint"] is True
    assert corpus.provenance["dataset_revision"] == DATASET_REVISION
    print("story disjoint ok", corpus.val_chars)


def test_legacy_manifest_preserved() -> None:
    legacy = ROOT / "model" / "val_windows_manifest_legacy.json"
    assert legacy.is_file(), "legacy manifest required for numerical regression reference"
    data = json.loads(legacy.read_text())
    assert "windows" in data and len(data["windows"]) == 4
    print("legacy manifest preserved")


def main() -> None:
    test_official_manifest_is_held_out()
    test_train_val_story_disjoint()
    test_legacy_manifest_preserved()
    print("held_out_split tests passed")


if __name__ == "__main__":
    main()