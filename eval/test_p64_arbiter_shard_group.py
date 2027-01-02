"""Shard group manifest shape vs ``shard_plan.json``."""

from __future__ import annotations

import json
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[1]
PLAN = ROOT / "results/matched_v2/reuse/p64_arbiter_full/shard_plan.json"
GROUP_DIR = ROOT / "results/matched_v2/reuse/p64_arbiter_full/groups"


def _load_plan():
    return json.loads(PLAN.read_text())


def test_shard_plan_group_9_keys():
    plan = _load_plan()
    group = plan["groups"][9]
    keys = {p[1] for p in group}
    tiles = {p[0] for p in group}
    assert keys == {"INIT_48", "INITP_09"}
    assert tiles == {"BRAM_R_X51Y130", "BRAM_R_X51Y125"}
    assert len(group) == 4


def test_shard_plan_group_10_keys():
    plan = _load_plan()
    group = plan["groups"][10]
    keys = {p[1] for p in group}
    tiles = {p[0] for p in group}
    assert keys == {"INIT_50", "INITP_0A"}
    assert tiles == {"BRAM_R_X51Y130", "BRAM_R_X51Y125"}
    assert len(group) == 4


def test_shard_plan_group_15_keys():
    plan = _load_plan()
    group = plan["groups"][15]
    keys = {p[1] for p in group}
    tiles = {p[0] for p in group}
    assert keys == {"INIT_78", "INITP_0F"}
    assert tiles == {"BRAM_R_X51Y130", "BRAM_R_X51Y125"}
    assert len(group) == 4


def test_shard_plan_group_11_keys():
    plan = _load_plan()
    group = plan["groups"][11]
    keys = {p[1] for p in group}
    tiles = {p[0] for p in group}
    assert keys == {"INIT_58", "INITP_0B"}
    assert tiles == {"BRAM_R_X51Y130", "BRAM_R_X51Y125"}
    assert len(group) == 4


@pytest.mark.parametrize("group_index", [8, 9, 10, 11, 15])
def test_group_manifest_matches_plan(group_index: int):
    path = GROUP_DIR / f"group_{group_index:02d}.json"
    if not path.is_file():
        pytest.skip(f"missing {path}")
    doc = json.loads(path.read_text())
    plan = _load_plan()
    expected = {(t, k) for t, k in plan["groups"][group_index]}
    got = {(s["tile"], s["key"]) for s in doc["shards"]}
    assert got == expected
    assert doc["schema"] == "p64_arbiter_shard_group_manifest_v1"
    assert doc["group_index"] == group_index


def test_group_15_measured_totals():
    path = GROUP_DIR / "group_15.json"
    if not path.is_file():
        pytest.skip(f"missing {path}")
    doc = json.loads(path.read_text())
    totals = doc.get("totals") or {}
    assert totals.get("n_probes") == 1024
    assert totals.get("agree_learned") == 1024
    assert all(s.get("status") == "complete" for s in doc.get("shards") or [])
    got = {(pk["tile"], pk["key"]) for pk in doc.get("per_key") or []}
    assert got == {
        ("BRAM_R_X51Y130", "INIT_78"),
        ("BRAM_R_X51Y130", "INITP_0F"),
        ("BRAM_R_X51Y125", "INIT_78"),
        ("BRAM_R_X51Y125", "INITP_0F"),
    }


def test_group_9_measured_totals():
    path = GROUP_DIR / "group_09.json"
    if not path.is_file():
        pytest.skip(f"missing {path}")
    doc = json.loads(path.read_text())
    totals = doc.get("totals") or {}
    assert totals.get("n_probes") == 1024
    assert totals.get("agree_learned") == 1024
    assert all(s.get("status") == "complete" for s in doc.get("shards") or [])
    got = {(pk["tile"], pk["key"]) for pk in doc.get("per_key") or []}
    assert got == {
        ("BRAM_R_X51Y130", "INIT_48"),
        ("BRAM_R_X51Y130", "INITP_09"),
        ("BRAM_R_X51Y125", "INIT_48"),
        ("BRAM_R_X51Y125", "INITP_09"),
    }


def test_group_8_measured_totals():
    path = GROUP_DIR / "group_08.json"
    if not path.is_file():
        pytest.skip(f"missing {path}")
    doc = json.loads(path.read_text())
    totals = doc.get("totals") or {}
    assert totals.get("n_probes") == 1024
    assert totals.get("agree_learned") == 1024
    assert all(s.get("status") == "complete" for s in doc.get("shards") or [])
    got = {(pk["tile"], pk["key"]) for pk in doc.get("per_key") or []}
    assert got == {
        ("BRAM_R_X51Y130", "INIT_40"),
        ("BRAM_R_X51Y130", "INITP_08"),
        ("BRAM_R_X51Y125", "INIT_40"),
        ("BRAM_R_X51Y125", "INITP_08"),
    }


def test_group_11_measured_totals():
    path = GROUP_DIR / "group_11.json"
    if not path.is_file():
        pytest.skip(f"missing {path}")
    doc = json.loads(path.read_text())
    totals = doc.get("totals") or {}
    assert totals.get("n_probes") == 1024
    assert totals.get("agree_learned") == 1024
    assert doc.get("header", {}).get("sample_y_step") == 1
    assert all(s.get("status") == "complete" for s in doc.get("shards") or [])