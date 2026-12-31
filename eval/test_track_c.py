#!/usr/bin/env python3
"""Track C predictive model, receipt gates, attribution, and figure pipeline."""

from __future__ import annotations

import copy
import json
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

TEMPLATE = ROOT / "eval" / "track_c" / "fixtures" / "calibration_receipt_template.json"


def _base() -> dict:
    return json.loads(TEMPLATE.read_text())


def _calib(
    *,
    image: str,
    p: int,
    style: str,
    lutx: int,
    fmax: float,
    ramb18: int = 0,
    dist_ram: int = 0,
) -> dict:
    doc = copy.deepcopy(_base())
    cid = f"{image}_OP_{style}_P{p}"
    doc.update(
        {
            "configuration_id": cid,
            "image_id": image,
            "partition": "calibration",
            "storage_style": style,
            "read_parallelism_p": p,
        }
    )
    cells = {"LUT6_2": 64, "LUT6": 120, "FDRE": 80}
    if style == "bram":
        cells = {"LUT6": 200, "RAMB18E1": max(1, ramb18), "FDRE": 80}
    elif style == "dist":
        cells = {"LUT6": 180, "FDRE": 80}
        if dist_ram > 0:
            cells["RAM64M"] = dist_ram
    doc["seed"] = {"implementation": 7}
    res = doc["resources"]
    res["slice_lutx"] = lutx
    res["routed_fmax_mhz"] = fmax
    res["cells_by_type"] = cells
    res["yosys_synth_cells"]["cells_by_type"] = cells
    res["routed_physical_bels"]["slice_lutx"] = lutx
    res["routed_physical_bels"]["ramb18e1"] = cells.get("RAMB18E1", 0)
    res["lut_cells_yosys"] = int(cells.get("LUT6_2", 0) + cells.get("LUT6", 0))
    return doc


def test_pilot7_free_historical_rejected_from_fit() -> None:
    from eval.track_c.receipt_gate import ReceiptGateError, assert_pool_receipt

    pilot7 = _calib(image="PILOT7", p=8, style="init_p", lutx=300, fmax=180.0)
    pilot7["partition"] = "development"
    pilot7["image_id"] = "PILOT7"
    try:
        assert_pool_receipt(pilot7, "calibration_fit")
        assert False, "expected PILOT7 rejection"
    except ReceiptGateError as exc:
        assert "PILOT7" in str(exc) or "development" in str(exc)

    free = _calib(image="T2", p=8, style="free", lutx=200, fmax=210.0)
    free["storage_style"] = "free"
    try:
        assert_pool_receipt(free, "calibration_fit")
        assert False, "expected FREE rejection"
    except ReceiptGateError as exc:
        assert "FREE" in str(exc)

    hist = _calib(image="T2", p=8, style="init_p", lutx=300, fmax=180.0)
    hist["partition"] = "historical"
    try:
        assert_pool_receipt(hist, "calibration_fit")
        assert False
    except ReceiptGateError as exc:
        assert "historical" in str(exc)


def test_pre_adr080_zero_ramb_bram_rejected() -> None:
    from eval.track_c.receipt_gate import post_adr081_verified

    bad = _calib(image="T2", p=8, style="bram", lutx=250, fmax=200.0, ramb18=0)
    bad["resources"]["cells_by_type"] = {"LUT6": 300, "FDRE": 70}
    bad["resources"]["yosys_synth_cells"]["cells_by_type"] = bad["resources"]["cells_by_type"]
    ok, reason = post_adr081_verified(bad)
    assert not ok
    assert reason == "pre_adr080_bram_lut_fallback"

    bad_dist = _calib(image="T2", p=8, style="dist", lutx=200, fmax=220.0, dist_ram=0)
    ok2, reason2 = post_adr081_verified(bad_dist)
    assert not ok2
    assert "dist_lut_fallback" in (reason2 or "")


def test_fit_raises_on_mixed_pool() -> None:
    from eval.track_c.model import fit_predictive_model
    from eval.track_c.receipt_gate import ReceiptGateError

    good = _calib(image="T2", p=8, style="init_p", lutx=320, fmax=185.0)
    pilot7 = copy.deepcopy(good)
    pilot7["partition"] = "development"
    pilot7["image_id"] = "PILOT7"
    try:
        fit_predictive_model([good, pilot7])
        assert False
    except ReceiptGateError:
        pass


def test_timing_miss_rejected_from_calibration_fit() -> None:
    from eval.track_c.receipt_gate import ReceiptGateError, assert_pool_receipt

    miss = _calib(image="T2", p=64, style="logic_inferred", lutx=4200, fmax=94.8)
    miss["timing_met"] = False
    miss["failure_class"] = "timing_miss"
    try:
        assert_pool_receipt(miss, "calibration_fit")
        assert False, "expected timing_miss rejection"
    except ReceiptGateError as exc:
        assert "timing_miss" in str(exc)


def test_blind_holdout_allows_fit_eligible_false() -> None:
    from eval.track_c.receipt_gate import blind_validation_eligible

    hold = _calib(image="T2", p=4, style="init_p", lutx=900, fmax=190.0)
    hold["partition"] = "holdout_width"
    hold["fit_eligible"] = False
    hold["fit_rejection_reason"] = "holdout_partition"
    ok, reason = blind_validation_eligible(hold)
    assert ok, reason

    t16 = _calib(image="T16", p=8, style="bram", lutx=2000, fmax=200.0, ramb18=1)
    t16["partition"] = "holdout_size"
    t16["fit_eligible"] = False
    t16["fit_rejection_reason"] = "holdout_partition"
    t16["macro_trits"] = 16384
    ok16, reason16 = blind_validation_eligible(t16)
    assert ok16, reason16


def test_predict_denormalizes_targets() -> None:
    from eval.track_c.model import TrackCPredictiveModel, fit_predictive_model
    import numpy as np

    cal = []
    for p in (8, 32, 64):
        for style, lutx, fmax in (
            ("init_p", 300 + p, 185.0),
            ("bram", 150, 240.0),
            ("dist", 200, 225.0),
        ):
            row = _calib(image="T2", p=p, style=style, lutx=lutx, fmax=fmax)
            if style == "bram":
                row = _calib(image="T2", p=p, style=style, lutx=lutx, fmax=fmax, ramb18=1)
            if style == "dist":
                row = _calib(image="T2", p=p, style=style, lutx=lutx, fmax=fmax, dist_ram=8)
            cal.append(row)
    cal.append(_calib(image="T2", p=8, style="init_s", lutx=310, fmax=180.0))
    cal.append(_calib(image="T2", p=32, style="init_s", lutx=420, fmax=180.0))
    cal.append(_calib(image="T2", p=32, style="logic_inferred", lutx=800, fmax=175.0))
    cal.append(_calib(image="T2", p=64, style="init_s", lutx=520, fmax=165.0))
    cal.append(_calib(image="T2", p=64, style="logic_inferred", lutx=950, fmax=155.0))
    model = fit_predictive_model(cal, pool="t2_only")
    pred = model.predict(cal[0])["coordinates"]["slice_lutx"]["value"]
    assert pred > 100.0
    assert not np.isclose(pred, 0.0)


def _synthetic_multi_calibration() -> list[dict]:
    rows: list[dict] = []
    for image, n_trits, path_tag in (("T2", 2048, "t2_clean_v1"), ("T16", 16384, "t16_clean_v1")):
        for p in (8, 32, 64):
            for style in ("init_p", "bram", "dist"):
                row = _calib(image=image, p=p, style=style, lutx=200 + p, fmax=180.0 + p * 0.1)
                if image == "T16":
                    row["partition"] = "holdout_size"
                    row["macro_trits"] = n_trits
                row["_path"] = f"results/p_storage_P{p}_{style}_s7_{path_tag}.json"
                if style == "bram":
                    row = _calib(
                        image=image, p=p, style=style, lutx=200 + p, fmax=200.0, ramb18=1
                    )
                    if image == "T16":
                        row["partition"] = "holdout_size"
                        row["macro_trits"] = n_trits
                    row["_path"] = f"results/p_storage_P{p}_{style}_s7_{path_tag}.json"
                if style == "dist":
                    row = _calib(
                        image=image, p=p, style=style, lutx=210 + p, fmax=220.0, dist_ram=8
                    )
                    if image == "T16":
                        row["partition"] = "holdout_size"
                        row["macro_trits"] = n_trits
                    row["_path"] = f"results/p_storage_P{p}_{style}_s7_{path_tag}.json"
                rows.append(row)
    return rows


def test_grouped_ridge_fit_and_blind_eval() -> None:
    from eval.track_c.model import (
        MODEL_ID,
        TrackCPredictiveModel,
        evaluate_blind,
        fit_predictive_model,
        structural_feature_vector,
    )

    cal = _synthetic_multi_calibration()
    model = fit_predictive_model(cal)
    assert model.lambda_ in {0.0, 0.01, 0.1, 1.0, 10.0, 100.0}
    assert model.n_calibration == len(cal)
    assert model.to_dict()["model_id"] == MODEL_ID
    assert structural_feature_vector(cal[0]).shape[0] < len(cal)

    hold = copy.deepcopy(cal[0])
    hold["partition"] = "holdout_width"
    hold["read_parallelism_p"] = 16
    hold["configuration_id"] = "T2_OP_init_p_P16"
    report = evaluate_blind(model, [hold])
    assert report["evaluations"][0]["partition"] == "holdout_width"

    roundtrip = TrackCPredictiveModel.from_dict(model.to_dict())
    pred = roundtrip.predict(cal[0])
    assert "slice_lutx" in pred["coordinates"]


def test_pareto_and_matched_seed() -> None:
    from eval.track_c.matched_seed_report import aggregate_seed_delta_medians, matched_seed_fmax_deltas
    from eval.track_c.pareto_analysis import pareto_points_at_p

    bram = _calib(image="T2", p=8, style="bram", lutx=1100, fmax=173.0, ramb18=1)
    dist = _calib(image="T2", p=8, style="dist", lutx=1200, fmax=222.0)
    bram["seed"] = {"implementation": 7}
    dist["seed"] = {"implementation": 7}
    pts = pareto_points_at_p([bram, dist], image_id="T2", read_parallelism_p=8, seed=7)
    assert any(p.get("on_pareto_lut_fmax") for p in pts)
    deltas = matched_seed_fmax_deltas([bram, dist], pairs=[("bram", "dist")], seeds=[7])
    assert deltas and deltas[0]["delta_a_minus_b_mhz"] < 0
    agg = aggregate_seed_delta_medians(deltas)
    assert agg[0]["n_seeds"] == 1


def test_cost_decomposition() -> None:
    from eval.track_c.attribution import incremental_vs_free, match_free_control
    from eval.track_c.mechanism import cost_decomposition_rows, winner_margin_row

    free = _calib(image="T2", p=8, style="free", lutx=1122, fmax=232.0)
    bram = _calib(image="T2", p=8, style="bram", lutx=1101, fmax=173.4, ramb18=1)
    init_p = _calib(image="T2", p=8, style="init_p", lutx=1499, fmax=203.0)
    assert match_free_control(bram, [free]) is free
    inc = incremental_vs_free(bram, free)
    assert inc["free_matched"] is True
    assert inc["storage_lut_leaves_yosys"] == 200
    assert inc["common_mac_lutx_proxy"] == 1101 - 200
    rows = cost_decomposition_rows([bram, init_p], [free])
    assert len(rows) == 2
    margin = winner_margin_row([bram, init_p], fmax_mhz=100.0)
    assert margin and margin["winner"] == "bram"
    assert margin["df_max_margin_pp"] is not None and margin["df_max_margin_pp"] > 0


def test_mechanism_and_crossover() -> None:
    from eval.track_c.mechanism import crossover_regime_table, mechanism_row

    rec = _calib(image="T2", p=8, style="bram", lutx=200, fmax=220.0, ramb18=1)
    rec["resources"]["routed_physical_bels"]["occupied_lut_positions"] = 1500
    rec["resources"]["routed_physical_bels"]["ramb18e1"] = 1
    row = mechanism_row(rec)
    assert row["bram_fragmentation"] == "ramb18_fragmented"
    assert row["max_fanout_label"] == "unverified"

    rec2 = _calib(image="T2", p=32, style="init_p", lutx=2500, fmax=190.0)
    rec2["read_parallelism_p"] = 32
    regime = crossover_regime_table([rec, rec2])
    assert regime["scenarios"]["baseline"]


def test_evaluation_membership_manifest() -> None:
    from eval.track_c.evaluation_membership import (
        assert_membership_file,
        build_evaluation_membership,
        load_membership_docs,
        write_evaluation_membership,
    )

    with tempfile.TemporaryDirectory() as td:
        out = Path(td) / "evaluation_membership.json"
        write_evaluation_membership(results_dir=ROOT / "results", out_path=out)
        assert_membership_file(out)
        doc = build_evaluation_membership(ROOT / "results")
        loo = doc["populations"]["loo_train_t2_test_t16"]["receipts"]
        assert loo
        assert all(r["seed"] == 7 for r in loo)
        assert len(loo) == 25
        loaded = load_membership_docs("loo_train_t2_test_t16", manifest_path=out)
        assert len(loaded) == len(loo)

    from eval.track_c.population_manifest import build_population_manifest, receipt_row_key

    pop = build_population_manifest(ROOT / "results")
    holdout_rows = pop["pools"]["t16_holdout_size"]["rows"]
    holdout_s7 = {r["row_key"] for r in holdout_rows if int(r.get("implementation_seed") or 0) == 7}
    loo_keys = {receipt_row_key(d) for d in loaded}
    assert holdout_s7 == loo_keys


def test_mapper_policy_t2_seed7_isolation() -> None:
    from eval.track_c.attribution import mapper_policy_table

    if not (ROOT / "results/p_storage_P16_bram_s7_t2_clean_v1.json").is_file():
        return
    import json

    t2 = json.loads((ROOT / "results/p_storage_P16_bram_s7_t2_clean_v1.json").read_text())
    t16 = json.loads((ROOT / "results/p_storage_P16_bram_s11_t16_clean_v1.json").read_text())
    t2["_path"] = str(ROOT / "results/p_storage_P16_bram_s7_t2_clean_v1.json")
    t16["_path"] = str(ROOT / "results/p_storage_P16_bram_s11_t16_clean_v1.json")
    rows = mapper_policy_table(
        [t2, t16], fmax_mhz=100.0, image_id="T2", implementation_seed=7
    )
    p16 = next(r for r in rows if r["read_parallelism_p"] == 16)
    cand = next(c for c in p16["candidates"] if c["storage_style"] == "bram")
    assert int(cand["slice_lutx"]) == 2037
    assert abs(cand["routed_fmax_mhz"] - 210.0) < 0.01


def test_pilot7_wilcoxon_exact() -> None:
    from eval.track_c.paired_family_replication import build_paired_report

    if not (ROOT / "results/pilot7_p8_bram_lutram_paired.json").is_file():
        report = build_paired_report()
    else:
        report = json.loads((ROOT / "results/pilot7_p8_bram_lutram_paired.json").read_text())
    p = report["summary"]["wilcoxon"]["p_value_two_sided"]
    assert abs(p - 0.08398) < 0.0001


def test_attribution_and_mapper_policy() -> None:
    from eval.track_c.attribution import (
        classify_critical_path,
        decompose_storage_overhead,
        mapper_policy_table,
    )

    rec = _calib(image="T2", p=8, style="init_p", lutx=320, fmax=185.0)
    dec = decompose_storage_overhead(rec)
    assert dec["storage_lut_leaves_yosys"] == 64
    assert dec["overhead_slice_lutx"] == 320 - 64
    cp = classify_critical_path(rec)
    assert cp["bottleneck_class"] in ("routing_limited", "logic_limited")

    rows = mapper_policy_table(
        [
            _calib(image="T2", p=8, style="init_p", lutx=400, fmax=180.0),
            _calib(image="T2", p=8, style="bram", lutx=150, fmax=250.0, ramb18=1),
        ],
        fmax_mhz=100.0,
    )
    assert rows[0]["winner"] == "bram"


def test_pipeline_pending_and_tables() -> None:
    from eval.track_c.pipeline import run_all

    with tempfile.TemporaryDirectory() as td:
        empty_results = Path(td) / "results"
        empty_results.mkdir()
        out = Path(td) / "out"
        manifest = run_all(results_dir=empty_results, out_dir=out)
        assert manifest["status"] == "pending_clean_calibration_receipts"
        assert (out / "table_calibration_status.tex").is_file()
        assert (out / "figures" / "figure_status.json").is_file()
        st = json.loads((out / "figures" / "figure_status.json").read_text())
        assert st["pending_calibration"] is True


def test_tournament_bounded_loss_counts_missing_as_one() -> None:
    from eval.track_c.tournament import score_tournament_scenario, tournament_scenarios

    scenario = tournament_scenarios()[0]
    workloads = {
        "T2|P4": {
            "image_id": "T2",
            "read_parallelism_p": 4,
            "macro_trits": 2048,
        }
    }
    measured = {
        ("T2", 4, "bram"): {
            "label": "measured_eda",
            "slice_lutx": 100.0,
            "ramb36_equiv": 1.0,
            "slice_ffx": 50.0,
            "routed_fmax_mhz": 250.0,
            "routed_fmax_mhz_conservative": 250.0,
        }
    }
    frozen = {
        ("T2", 4, "logic_inferred"): {
            "label": "projected",
            "slice_lutx": 50.0,
            "ramb36_equiv": 0.0,
            "slice_ffx": 10.0,
            "routed_fmax_mhz": 300.0,
        }
    }

    doc = score_tournament_scenario(
        workloads=workloads,
        measured=measured,
        frozen_map=frozen,
        scenario=scenario,
        swing_by_p={},
        holdout_nonempty=True,
    )
    mp = doc["workloads"][0]["policies"]["mapper_calibrated"]
    assert mp["bounded_loss"] == 1.0
    stats = doc["policy_summary"]["mapper_calibrated"]
    assert stats["median_bounded_loss"] == 1.0


def test_tournament_population_manifest() -> None:
    from eval.track_c.tournament import (
        POPULATION_PRIMARY,
        POPULATION_RETROSPECTIVE,
        classify_tournament_workload,
        workloads_for_population,
    )

    workloads = {
        "T2|P4": {"image_id": "T2", "read_parallelism_p": 4, "partition": "holdout_width"},
        "T16|P8": {"image_id": "T16", "read_parallelism_p": 8, "partition": "holdout_size"},
        "T32|P64": {"image_id": "T32", "read_parallelism_p": 64, "partition": "holdout_size"},
    }
    pri = workloads_for_population(workloads, POPULATION_PRIMARY)
    assert len(pri) == 2
    assert classify_tournament_workload("T16|P8", workloads["T16|P8"])["overlaps_production_fit"]
    retro = workloads_for_population(workloads, POPULATION_RETROSPECTIVE)
    assert len(retro) == 3


def test_tournament_comparator_wtl() -> None:
    from eval.track_c.tournament import _mapper_vs_comparator

    rows = [
        {
            "oracle_family": "bram",
            "policies": {
                "mapper_calibrated": {"bounded_loss": 0.0},
                "always_bram": {"bounded_loss": 0.0},
            },
        },
        {
            "oracle_family": "bram",
            "policies": {
                "mapper_calibrated": {"bounded_loss": 0.5},
                "always_bram": {"bounded_loss": 0.0},
            },
        },
    ]
    counts = _mapper_vs_comparator(rows, "always_bram")
    assert counts == {"strict_wins": 0, "ties": 1, "strict_losses": 1, "skipped": 0}


def test_tournament_freeze_and_regret() -> None:
    from eval.track_c.model import fit_predictive_model
    from eval.track_c.tournament import (
        aggregate_measured_by_family,
        freeze_mapper_predictions,
        run_tournament,
    )

    cal = _synthetic_multi_calibration()
    model = fit_predictive_model(cal)

    hold = _calib(image="T2", p=4, style="init_p", lutx=400, fmax=190.0)
    hold["partition"] = "holdout_width"
    hold_bram = _calib(image="T2", p=4, style="bram", lutx=120, fmax=260.0, ramb18=1)
    hold_bram["partition"] = "holdout_width"
    freeze_doc, frozen = freeze_mapper_predictions(model, [("T2", 4, 2048)])
    assert freeze_doc["bundle_sha256"]
    assert ("T2", 4, "init_p") in frozen

    measured = aggregate_measured_by_family([hold, hold_bram])
    assert measured[("T2", 4, "bram")]["df_max"] < measured[("T2", 4, "init_p")]["df_max"]

    with tempfile.TemporaryDirectory() as td:
        results = Path(td) / "results"
        results.mkdir()
        out = Path(td) / "out"
        for doc in cal + [hold, hold_bram]:
            p = doc["read_parallelism_p"]
            style = doc["storage_style"]
            part = doc["partition"]
            tag = "t16_clean_v1" if doc.get("image_id") == "T16" else "t2_clean_v1"
            name = f"p_storage_P{p}_{style}_s7_{tag}.json"
            doc = copy.deepcopy(doc)
            doc["_path"] = str(results / name)
            if part == "calibration" or doc.get("image_id") == "T2":
                doc.setdefault("fit_eligible", True)
            (results / name).write_text(json.dumps(doc))

        rep = run_tournament(results_dir=results, out_dir=out, replication_receipts=[])
        assert rep["status"] == "scored"
        acct = rep.get("population_receipt_accounting") or {}
        assert acct.get("PRIMARY", {}).get("workload_count", 0) >= 1
        assert (out / "tournament_report.json").is_file()
        assert (out / "tournament_predictions_t32_sealed.json").is_file()


def test_committed_t32_freeze_bundle() -> None:
    from eval.track_c.sealed_cohorts import (
        CANONICAL_T32_BUNDLE_SHA256,
        COMMITTED_T32_FREEZE,
        load_committed_t32_freeze,
        verify_t32_freeze_bundle,
    )

    assert COMMITTED_T32_FREEZE.is_file(), "commit T32 freeze JSON before scoring"
    doc, frozen = load_committed_t32_freeze()
    verify_t32_freeze_bundle(doc)
    assert doc["bundle_sha256"] == CANONICAL_T32_BUNDLE_SHA256
    assert doc["cohort"] == "t32_clean_v1_sealed"
    assert len(frozen) == 25


def test_t32_freeze_replay_ce734aa() -> None:
    import os

    from eval.track_c.verify_t32_freeze_replay import (
        EXPECTED_BUNDLE_SHA256,
        deterministic_replay_env,
        verify,
    )

    env = deterministic_replay_env()
    assert env["OMP_NUM_THREADS"] == "1"
    assert env["PYTHONHASHSEED"] == "0"
    if os.environ.get("T32_REPLAY_STRICT_CI") != "1":
        return
    summary = verify()
    assert summary["bundle_sha256"] == EXPECTED_BUNDLE_SHA256
    assert summary["replay_variant"] in ("canonical", "alternate")
    assert summary["rounded_model_digest_sha256"] == (
        "7da22608cd43a5d355066c8cfb8196a342fdd09ec33c534660ee45cb97bb944a"
    )
    assert summary["t32_rows_in_calibration"] == 0


def test_prospective_v1_seal() -> None:
    from eval.track_c.prospective_v1 import (
        IMAGE_ID,
        LOGICAL_TRITS_SHA256,
        N_TRITS,
        PROJECTION,
        prospective_workloads,
    )
    from eval.track_c.verify_prospective_v1 import verify

    assert IMAGE_ID == "PR16"
    assert PROJECTION == "b1_q"
    assert N_TRITS == 16_384
    assert len(prospective_workloads()) == 5
    summary = verify()
    assert summary["status"] == "ok"
    assert summary["logical_trits_sha256"] == LOGICAL_TRITS_SHA256


def test_sealed_t32_freeze_manifest() -> None:
    from eval.track_c.model import fit_predictive_model
    from eval.track_c.sealed_cohorts import t32_clean_v1_workloads
    from eval.track_c.tournament import freeze_mapper_predictions

    cal = [
        _calib(image="T2", p=8, style="init_p", lutx=320, fmax=185.0),
        _calib(image="T2", p=16, style="dist", lutx=280, fmax=200.0, dist_ram=24),
        _calib(image="T2", p=32, style="bram", lutx=150, fmax=250.0, ramb18=1),
    ]
    model = fit_predictive_model(
        cal,
        pool="t2_only",
        feature_names=("log2_p", "fam_bram"),
    )
    workloads = t32_clean_v1_workloads()
    assert workloads[0][0] == "T32"
    doc, frozen = freeze_mapper_predictions(model, workloads, cohort="t32_clean_v1_sealed")
    assert doc["cohort"] == "t32_clean_v1_sealed"
    assert frozen[("T32", 64, "bram")]["configuration_id"]


def test_tournament_holdout_accounting_snapshot() -> None:
    from eval.track_c.tournament_accounting import (
        EXPECTED_SNAPSHOT_HOLDOUT_COUNT,
        build_tournament_holdout_accounting,
    )

    doc = build_tournament_holdout_accounting()
    auth = doc["authority"]
    assert auth["manuscript_must_use"] == 130
    assert auth["scorer_receipt_count"] == 130
    gap = doc["gap_vs_commit_41811b1"]
    assert gap["old_results_holdout_count"] == EXPECTED_SNAPSHOT_HOLDOUT_COUNT
    assert "snapshot_path" in gap
    assert gap["excluded_row_count"] == 14
    assert gap["added_row_count"] == 11


def test_frozen_calibration_pool_hash() -> None:
    from eval.track_c.analysis import load_multi_image_calibration_pool
    from eval.track_c.calibration_pool import assert_frozen_calibration_pool

    cal = load_multi_image_calibration_pool()
    assert_frozen_calibration_pool(cal, label="pytest")


def test_population_manifest_invariants() -> None:
    from eval.track_c.analysis import (
        load_calibration_pool,
        load_t16_calibration_fit_rows,
        load_t16_size_holdout_pool,
    )
    from eval.track_c.model import leave_one_image_size_cv
    from eval.track_c.population_manifest import (
        assert_loo_train_t2_test_t16_invariants,
        assert_manifest_invariants,
        build_population_manifest,
    )

    doc = build_population_manifest()
    assert doc["pools"]["production_multi_image_calibration"]["count"] == 64
    assert doc["pools"]["balanced_seed_calibration"]["count"] == 57
    assert doc["pools"]["t2_seed7_mapper_census"]["count"] == 25
    assert_manifest_invariants(doc)
    t16_blind_loo = [
        r
        for r in load_t16_size_holdout_pool()
        if int((r.get("seed") or {}).get("implementation") or 0) == 7
    ]
    loo_doc = leave_one_image_size_cv(
        t2_calibration=load_calibration_pool(),
        t16_calibration=load_t16_calibration_fit_rows(),
        t16_blind=t16_blind_loo,
    )
    assert_loo_train_t2_test_t16_invariants(loo_doc)


def test_pipeline_fit_with_synthetic_dir() -> None:
    from eval.track_c.pipeline import run_all

    with tempfile.TemporaryDirectory() as td:
        results = Path(td) / "results"
        results.mkdir()
        for doc in _synthetic_multi_calibration():
            p = doc["read_parallelism_p"]
            style = doc["storage_style"]
            tag = "t16_clean_v1" if doc["image_id"] == "T16" else "t2_clean_v1"
            name = f"p_storage_P{p}_{style}_s7_{tag}.json"
            row = copy.deepcopy(doc)
            if row["image_id"] == "T2":
                row["partition"] = "calibration"
            (results / name).write_text(json.dumps(row))
        out = Path(td) / "out"
        manifest = run_all(results_dir=results, out_dir=out)
        assert manifest["eligible_calibration_count"] == 18
        assert (out / "track_c_model.json").is_file()


def test_t32_frozen_holdout_exclusions() -> None:
    from eval.track_c.t32_holdout import evaluate_t32_frozen_holdout
    from eval.track_c.sealed_cohorts import load_preregistered_t32_freeze

    freeze_doc, _ = load_preregistered_t32_freeze()
    ok = _calib(image="T32", p=8, style="bram", lutx=900, fmax=120.0, ramb18=2)
    ok["partition"] = "holdout_size"
    ok["image_id"] = "T32"
    ok["macro_trits"] = 32768
    ok["timing_met"] = True
    ok["route_completed"] = True
    ok["_path"] = "sealed/t32_clean_v1/seed7/p_storage_P8_bram_s7_t32_clean_v1.json"
    bad = copy.deepcopy(ok)
    bad["storage_style"] = "logic_inferred"
    bad["route_completed"] = False
    report = evaluate_t32_frozen_holdout(freeze_doc, [ok, bad])
    assert report["scored_count"] == 1
    assert report["exclusion_count"] == 1
    assert report["exclusion_reason_counts"]["logic_inferred_datapath_pruned"] == 1


def main() -> None:
    test_pilot7_free_historical_rejected_from_fit()
    test_pre_adr080_zero_ramb_bram_rejected()
    test_fit_raises_on_mixed_pool()
    test_timing_miss_rejected_from_calibration_fit()
    test_blind_holdout_allows_fit_eligible_false()
    test_predict_denormalizes_targets()
    test_grouped_ridge_fit_and_blind_eval()
    test_pareto_and_matched_seed()
    test_cost_decomposition()
    test_mechanism_and_crossover()
    test_evaluation_membership_manifest()
    test_mapper_policy_t2_seed7_isolation()
    test_pilot7_wilcoxon_exact()
    test_attribution_and_mapper_policy()
    test_tournament_bounded_loss_counts_missing_as_one()
    test_tournament_freeze_and_regret()
    test_committed_t32_freeze_bundle()
    test_t32_freeze_replay_ce734aa()
    test_prospective_v1_seal()
    test_sealed_t32_freeze_manifest()
    test_t32_frozen_holdout_exclusions()
    test_pipeline_pending_and_tables()
    test_tournament_holdout_accounting_snapshot()
    test_frozen_calibration_pool_hash()
    test_population_manifest_invariants()
    test_pipeline_fit_with_synthetic_dir()
    test_tournament_population_manifest()
    test_tournament_comparator_wtl()
    print("track_c tests passed (22 cases)")


if __name__ == "__main__":
    main()