#!/usr/bin/env python3
"""Synthetic-only tests for eval/score_prospective_v1.py (no real EDA receipts)."""

from __future__ import annotations

import copy
import json
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

TEMPLATE = ROOT / "eval" / "track_c" / "fixtures" / "calibration_receipt_template.json"


def _synth_base(**overrides: object) -> dict:
    doc = copy.deepcopy(json.loads(TEMPLATE.read_text()))
    lt_sha = (
        "5a00a0a154ef4f1d86b16f7ddde044ee73d570a4860a542622acaae01276032f"
    )
    doc.update(
        {
            "image_id": "PR16",
            "partition": "holdout_content",
            "macro_trits": 16_384,
            "attempt_tag": "pr16_prospective_v1",
            "logical_trits_sha256": lt_sha,
            "inputs": {"logical_trits_sha256": lt_sha},
            "timing_met": True,
            "route_completed": True,
            "resources": doc["resources"],
        }
    )
    res = doc["resources"]
    res["wire_overuse"] = 0
    res["datapath_gate_ok"] = True
    res["init_gate_ok"] = True
    doc.update(overrides)
    return doc


def _synth_receipt(
    *,
    p: int,
    style: str,
    seed: int,
    lutx: float,
    fmax: float,
    timing_met: bool = True,
    route_completed: bool = True,
) -> dict:
    cid = f"SYNTH_PR16_OP_{style}_P{p}_s{seed}"
    doc = _synth_base(
        configuration_id=cid,
        storage_style=style,
        read_parallelism_p=p,
        timing_met=timing_met,
        route_completed=route_completed,
    )
    doc["seed"] = {"implementation": seed}
    res = doc["resources"]
    res["slice_lutx"] = lutx
    res["routed_fmax_mhz"] = fmax
    bel = res["routed_physical_bels"]
    bel["slice_lutx"] = lutx
    if style == "bram":
        cells = {"LUT6": 200, "RAMB18E1": 1, "FDRE": 80}
        res["cells_by_type"] = cells
        res["yosys_synth_cells"]["cells_by_type"] = cells
    return doc


def test_verify_frozen_bundle_matches_main() -> None:
    from eval.score_prospective_v1 import (
        EXPECTED_PROSPECTIVE_BUNDLE_SHA256,
        verify_frozen_bundle,
    )

    info = verify_frozen_bundle()
    assert info["prospective_bundle_sha256"] == EXPECTED_PROSPECTIVE_BUNDLE_SHA256


def test_score_synthetic_fixture_mae_and_exclusions() -> None:
    from eval.score_prospective_v1 import (
        evaluate_prospective_v1,
        load_frozen_artifacts,
    )

    manifest, production, mapper = load_frozen_artifacts()

    pred_bram = next(
        r
        for r in production["predictions"]
        if r["read_parallelism_p"] == 4
        and r["storage_style"] == "bram"
        and r["implementation_seed"] == 7
    )
    pred_init = next(
        r
        for r in production["predictions"]
        if r["read_parallelism_p"] == 4
        and r["storage_style"] == "init_p"
        and r["implementation_seed"] == 7
    )

    receipts = [
        _synth_receipt(
            p=4,
            style="bram",
            seed=7,
            lutx=float(pred_bram["slice_lutx"]),
            fmax=float(pred_bram["routed_fmax_mhz"]),
        ),
        _synth_receipt(
            p=4,
            style="init_p",
            seed=7,
            lutx=float(pred_init["slice_lutx"]) + 5.0,
            fmax=float(pred_init["routed_fmax_mhz"]) - 2.0,
        ),
        _synth_receipt(
            p=4,
            style="dist",
            seed=7,
            lutx=float(
                next(
                    r["slice_lutx"]
                    for r in production["predictions"]
                    if r["read_parallelism_p"] == 4
                    and r["storage_style"] == "dist"
                    and r["implementation_seed"] == 7
                )
            ),
            fmax=float(
                next(
                    r["routed_fmax_mhz"]
                    for r in production["predictions"]
                    if r["read_parallelism_p"] == 4
                    and r["storage_style"] == "dist"
                    and r["implementation_seed"] == 7
                )
            ),
        ),
        _synth_receipt(
            p=4,
            style="init_s",
            seed=7,
            lutx=1600.0,
            fmax=175.0,
            timing_met=False,
        ),
        _synth_receipt(
            p=4,
            style="logic_inferred",
            seed=7,
            lutx=1700.0,
            fmax=0.0,
            route_completed=False,
        ),
        _synth_receipt(
            p=4,
            style="free",
            seed=7,
            lutx=900.0,
            fmax=220.0,
        ),
    ]
    for rec in receipts:
        rec["_path"] = f"/tmp/SYNTH_{rec['configuration_id']}_pr16_prospective_v1.json"

    report = evaluate_prospective_v1(
        receipts, manifest=manifest, production=production, mapper=mapper
    )
    assert report["scored_count"] == 3
    assert report["timing_miss_count"] == 1
    assert report["route_failure_count"] == 1
    assert report["exclusion_reason_counts"]["free_diagnostic_excluded"] == 1
    assert report["pooled_holdout_mae"]["slice_lutx_mae"] == 5.0 / 3
    assert report["bootstrap_ci"]["slice_lutx_mae"]["n"] == 3
    assert report["winner_agreement"]["n_evaluable_workloads"] >= 1
    assert report["mapper_calibrated_bounded_regret"]["n_workloads"] == 15


def test_default_sealed_cohort_finds_88_receipts() -> None:
    sealed = ROOT / "sealed" / "prospective_v1"
    if not sealed.is_dir():
        return
    from eval.score_prospective_v1 import (
        EXPECTED_COHORT_RECEIPT_COUNT,
        load_prospective_receipts,
        verify_sealed_cohort,
    )

    info = verify_sealed_cohort(sealed)
    assert info["receipt_count"] == EXPECTED_COHORT_RECEIPT_COUNT == 88
    receipts = load_prospective_receipts()
    assert len(receipts) == 88


def test_bundle_tamper_refuses() -> None:
    from eval.score_prospective_v1 import ProspectiveFreezeError, verify_frozen_bundle

    with tempfile.TemporaryDirectory() as td:
        prereg = Path(td) / "prospective_v1"
        src = ROOT / "paper" / "track_c" / "preregistered" / "prospective_v1"
        prereg.mkdir()
        for name in src.iterdir():
            if name.is_file():
                prereg.joinpath(name.name).write_bytes(name.read_bytes())
        tampered = prereg / "manifest.json"
        tampered.write_text(tampered.read_text() + "\n")
        try:
            verify_frozen_bundle(prereg)
            assert False, "expected freeze error"
        except ProspectiveFreezeError:
            pass


def main() -> None:
    test_verify_frozen_bundle_matches_main()
    test_score_synthetic_fixture_mae_and_exclusions()
    test_default_sealed_cohort_finds_88_receipts()
    test_bundle_tamper_refuses()
    print("test_score_prospective_v1 passed")


if __name__ == "__main__":
    main()