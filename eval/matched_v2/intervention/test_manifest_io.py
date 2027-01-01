#!/usr/bin/env python3
"""WP09 integration tests for frozen intervention manifests."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT))

from eval.matched_v2.intervention.histogram_regularity import (  # noqa: E402
    EXPECTED_REARRANGED_SHA256,
    histogram_preserving_lane_sort,
    scheduled_stream_sha256,
)
from eval.matched_v2.intervention.manifest_io import (  # noqa: E402
    default_manifest_path,
    load_manifest,
    load_variant_scheduled_stream,
    read_scheduled_codes,
)
from eval.s0_oracle import trit_to_code  # noqa: E402
from eval.matched_v2.intervention.histogram_regularity import (  # noqa: E402
    load_t16_b0_q,
    op_scheduled_coefficients,
    PRIMARY_P,
)


def test_frozen_manifest_loads_and_verifies() -> None:
    manifest_path = default_manifest_path(ROOT)
    if not manifest_path.is_file():
        raise SystemExit("skip manifest_io: run generate.py first")
    manifest = load_manifest(manifest_path)
    original = load_variant_scheduled_stream(ROOT, manifest, "original")
    rearranged = load_variant_scheduled_stream(ROOT, manifest, "rearranged_synthetic")
    assert len(original) == 16_384
    assert scheduled_stream_sha256(rearranged) == EXPECTED_REARRANGED_SHA256
    binding = manifest.get("wp02_generator_binding") or {}
    assert binding.get("schema") == "matched_v2_intervention_generator_binding_v1"


def test_rowmajor_sort_then_op_map_is_wrong_intervention() -> None:
    """Guards the common WP09 failure mode (sort before OP scheduling)."""
    ckpt = ROOT / "model/checkpoint"
    if not ckpt.is_dir():
        raise SystemExit("skip manifest_io: no checkpoint")
    pw = load_t16_b0_q(ckpt)
    row = [trit_to_code(int(pw.weights[a, b])) for a in range(128) for b in range(128)]
    bogus = []
    groups = 128 // PRIMARY_P
    sorted_row = histogram_preserving_lane_sort(row, p=PRIMARY_P)
    for g in range(groups):
        for i in range(128):
            for k in range(PRIMARY_P):
                j = g * PRIMARY_P + k
                bogus.append(sorted_row[i * 128 + j])
    assert scheduled_stream_sha256(bogus) != EXPECTED_REARRANGED_SHA256


def test_codes_bytes_match_file_digest() -> None:
    manifest_path = default_manifest_path(ROOT)
    if not manifest_path.is_file():
        raise SystemExit("skip manifest_io: no manifest")
    manifest = load_manifest(manifest_path)
    for variant in ("original", "rearranged_synthetic"):
        stream = load_variant_scheduled_stream(ROOT, manifest, variant)
        path = ROOT / manifest["variants"][variant]["artifacts"][next(
            k for k in manifest["variants"][variant]["artifacts"] if k.endswith(".codes")
        )]
        assert stream == read_scheduled_codes(path)


def main() -> None:
    test_frozen_manifest_loads_and_verifies()
    test_rowmajor_sort_then_op_map_is_wrong_intervention()
    test_codes_bytes_match_file_digest()
    print("eval/matched_v2/intervention manifest_io ok")


if __name__ == "__main__":
    main()