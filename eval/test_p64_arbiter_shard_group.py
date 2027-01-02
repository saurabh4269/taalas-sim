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


@pytest.mark.parametrize("group_index", [9, 10])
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