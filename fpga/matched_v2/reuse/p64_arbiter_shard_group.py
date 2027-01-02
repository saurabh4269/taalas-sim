#!/usr/bin/env python3
"""Run one P64 full-arbiter shard group from ``shard_plan.json``."""

from __future__ import annotations

import argparse
import json
import sys
import time
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.bound_wp02_routes import bound_t16_attempt_dir  # noqa: E402
from fpga.matched_v2.reuse.bram_fasm_decode import (  # noqa: E402
    bram_tiles_for_store_blocks,
    calibrate_bram_yosys_perms,
)
from fpga.matched_v2.reuse.bram_independent_perm import build_independent_bram_calibration  # noqa: E402
from fpga.matched_v2.reuse.bram_p64_full_arbiter import run_tile_key_full  # noqa: E402
from fpga.matched_v2.reuse.fasm_coefficient import coefficient_map_from_fasm  # noqa: E402
from fpga.matched_v2.reuse.verified_update_template import extract_template  # noqa: E402

DEFAULT_PLAN = ROOT / "results/matched_v2/reuse/p64_arbiter_full/shard_plan.json"
DEFAULT_WORK = ROOT / "results/matched_v2/reuse/p64_arbiter_full"


def load_shard_plan(path: Path) -> dict[str, Any]:
    doc = json.loads(path.read_text())
    if doc.get("schema") != "p64_arbiter_shard_plan_v1":
        raise ValueError(f"unexpected shard plan schema: {doc.get('schema')}")
    return doc


def group_pairs(plan: dict[str, Any], group_index: int) -> list[tuple[str, str]]:
    groups = plan.get("groups") or []
    if group_index < 0 or group_index >= len(groups):
        raise IndexError(f"group_index {group_index} out of range [0, {len(groups)})")
    out: list[tuple[str, str]] = []
    for pair in groups[group_index]:
        if not isinstance(pair, (list, tuple)) or len(pair) != 2:
            raise ValueError(f"bad pair in group {group_index}: {pair!r}")
        out.append((str(pair[0]), str(pair[1])))
    return out


def shard_result_path(work: Path, tile: str, key: str) -> Path:
    return work / "shards" / f"{tile}_{key}.json"


def build_manifest_header(*, seed: int, sample_y_step: int, plan_path: Path) -> dict[str, Any]:
    return {
        "schema": "bram_p64_routed_map_arbiter_full_v1",
        "label": "measured_eda",
        "p": 64,
        "seed": seed,
        "sample_y_step": sample_y_step,
        "shard_plan": str(plan_path.relative_to(ROOT)),
    }


def run_group(
    *,
    group_index: int,
    plan_path: Path,
    work: Path,
    seed: int,
    sample_y_step: int,
    manifest_only: bool = False,
) -> dict[str, Any]:
    plan = load_shard_plan(plan_path)
    pairs = group_pairs(plan, group_index)
    shard_dir = work / "shards"
    shard_dir.mkdir(parents=True, exist_ok=True)
    groups_dir = work / "groups"
    groups_dir.mkdir(parents=True, exist_ok=True)

    shard_entries: list[dict[str, Any]] = []
    for tile, key in pairs:
        rel = shard_result_path(work, tile, key).relative_to(ROOT)
        entry: dict[str, Any] = {
            "tile": tile,
            "key": key,
            "result_path": str(rel),
            "status": "pending",
        }
        shard_entries.append(entry)

    manifest: dict[str, Any] = {
        "schema": "p64_arbiter_shard_group_manifest_v1",
        "group_index": group_index,
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "header": build_manifest_header(seed=seed, sample_y_step=sample_y_step, plan_path=plan_path),
        "shards": shard_entries,
    }

    if manifest_only:
        out = groups_dir / f"group_{group_index:02d}.json"
        out.write_text(json.dumps(manifest, indent=2) + "\n")
        return manifest

    parent = bound_t16_attempt_dir("bram", p=64, seed=seed)
    parent_doc = json.loads((parent / "routed.json").read_text())
    pmap = coefficient_map_from_fasm(parent / "routed.fasm")
    learned = calibrate_bram_yosys_perms(parent, extract_template(parent, family="bram")["entries"])
    tiles = bram_tiles_for_store_blocks(parent_doc, pmap)
    independent: dict[str, Any] = {"perms": {}, "tiles": tiles}
    for t in tiles:
        sub = build_independent_bram_calibration(
            pmap, tile=t, depth_words=2048, read_width=72, store_width=128
        )
        for k, v in sub["perms"].items():
            independent["perms"][k] = v

    t0 = time.perf_counter()
    per_key: list[dict[str, Any]] = []
    for entry, (tile, key) in zip(shard_entries, pairs, strict=True):
        out_path = ROOT / entry["result_path"]
        row = run_tile_key_full(
            parent_run=parent,
            parent_doc=parent_doc,
            pmap=pmap,
            tile=tile,
            key=key,
            learned_cal=learned,
            independent_cal=independent,
            work=work / f"{tile}_{key}",
            sample_y_step=sample_y_step,
        )
        row = {"tile": tile, "key": key, **row}
        out_path.parent.mkdir(parents=True, exist_ok=True)
        out_path.write_text(json.dumps(row, indent=2) + "\n")
        entry["status"] = "complete"
        per_key.append(row)

    totals: dict[str, int] = {
        "n_probes": 0,
        "agree_learned": 0,
        "agree_indep_routed_convention": 0,
        "agree_indep_internal": 0,
    }
    for pk in per_key:
        c = pk.get("probe_counts") or {}
        totals["n_probes"] += int(c.get("n_probes", 0))
        totals["agree_learned"] += int(c.get("agree_learned", 0))
        totals["agree_indep_routed_convention"] += int(c.get("agree_indep_routed_convention", 0))
        totals["agree_indep_internal"] += int(c.get("agree_indep_internal", 0))

    manifest["wall_s"] = round(time.perf_counter() - t0, 3)
    manifest["totals"] = totals
    manifest["per_key"] = per_key
    manifest["parent_run"] = str(parent)

    out = groups_dir / f"group_{group_index:02d}.json"
    out.write_text(json.dumps(manifest, indent=2) + "\n")
    return manifest


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--group", type=int, required=True, help="0-based group index in shard_plan")
    ap.add_argument("--plan", type=Path, default=DEFAULT_PLAN)
    ap.add_argument("--work", type=Path, default=DEFAULT_WORK)
    ap.add_argument("--seed", type=int, default=7)
    ap.add_argument("--sample-y-step", type=int, default=1)
    ap.add_argument(
        "--manifest-only",
        action="store_true",
        help="Write group manifest with shard paths only (no nextpnr)",
    )
    args = ap.parse_args()
    manifest = run_group(
        group_index=args.group,
        plan_path=args.plan,
        work=args.work,
        seed=args.seed,
        sample_y_step=args.sample_y_step,
        manifest_only=args.manifest_only,
    )
    print(json.dumps(manifest.get("totals") or {"status": "manifest_only"}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())