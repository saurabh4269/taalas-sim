"""Tests for UpdateMEM vs openXC7 baseline receipt generator."""

from __future__ import annotations

import json

from eval.track_c.vendor_updatemem_baseline import (
    build_document,
    write_bundle,
)


def test_lutram_outer_matches_incremental_benefit() -> None:
    doc = build_document()
    lut8 = next(
        r for r in doc["measured_comparisons"] if r["family"] == "lutram" and r["p"] == 8
    )
    outer = lut8["openxc7_fasm_path"]
    assert outer["mean_s"] == 0.572
    assert outer["n"] == 3
    assert outer["label"] == "measured_wall-clock"


def test_bram_openxc7_from_verified_receipt() -> None:
    doc = build_document()
    br8 = next(r for r in doc["measured_comparisons"] if r["family"] == "bram" and r["p"] == 8)
    assert br8["openxc7_fasm_path"]["wall_s"] == 29.413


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
    assert "table.tex" in paths["table_vendor_updatemem_baseline_tex"]
    assert (tmp_path / "table.tex").read_text().find("UpdateMEM") >= 0