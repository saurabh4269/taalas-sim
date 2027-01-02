"""Tests for UpdateMEM vs openXC7 baseline receipt generator."""

from __future__ import annotations

import json

from eval.track_c.vendor_updatemem_baseline import (
    INCREMENTAL_BENEFIT_SCHEMA,
    build_document,
    write_bundle,
)


def test_lutram_outer_matches_v3_median() -> None:
    doc = build_document()
    lut8 = next(
        r for r in doc["measured_comparisons"] if r["family"] == "lutram" and r["p"] == 8
    )
    outer = lut8["openxc7_fasm_path"]
    assert outer["median_s"] == 0.655
    assert outer["n"] == 5
    assert outer["label"] == "measured_wall-clock"
    assert outer["receipt_schema"] == INCREMENTAL_BENEFIT_SCHEMA


def test_bram_openxc7_from_v3_median() -> None:
    doc = build_document()
    br8 = next(r for r in doc["measured_comparisons"] if r["family"] == "bram" and r["p"] == 8)
    br64 = next(r for r in doc["measured_comparisons"] if r["family"] == "bram" and r["p"] == 64)
    assert br8["openxc7_fasm_path"]["median_s"] == 5.782
    assert br64["openxc7_fasm_path"]["median_s"] == 4.238


def test_init_families_present() -> None:
    doc = build_document()
    families = {r["family"] for r in doc["measured_comparisons"]}
    assert families == {"lutram", "bram", "init_s", "init_p"}


def test_updatemem_not_measured_without_vivado() -> None:
    doc = build_document()
    assert doc["vivado_tooling"]["available"] is False
    assert doc["updatemem_timed"]["label"] == "not_measured"
    assert doc["capability_rows"][0]["needs_mmi"] is True


def test_write_bundle_roundtrip(tmp_path) -> None:
    paths = write_bundle(
        out_tex=tmp_path / "table.tex",
        committed_json=tmp_path / "baseline.json",
        doc_md=tmp_path / "baseline.md",
    )
    doc = json.loads((tmp_path / "baseline.json").read_text())
    assert doc["schema"] == "vendor_updatemem_baseline_v1"
    assert doc["openxc7_timing_source"]["schema"] == INCREMENTAL_BENEFIT_SCHEMA
    assert "table.tex" in paths["table_vendor_updatemem_baseline_tex"]
    assert (tmp_path / "table.tex").read_text().find("INIT-S") >= 0