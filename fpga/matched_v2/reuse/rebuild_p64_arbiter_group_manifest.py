#!/usr/bin/env python3
"""Rebuild group_NN.json manifest from on-disk shard JSON files (no nextpnr)."""

from __future__ import annotations

import argparse
import json
import re
import sys
import time
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.p64_arbiter_shard_group import (  # noqa: E402
    build_manifest_header,
    group_pairs,
    load_shard_plan,
    shard_result_path,
)

SHARD_NAME = re.compile(
    r"^(?:g\d{2}_)?(?P<tile>BRAM_R_X\d+Y\d+)_(?P<key>INITP?_[0-9A-F]{2})\.json$"
)


def resolve_shard(work: Path, tile: str, key: str, group_index: int) -> Path:
    primary = shard_result_path(work, tile, key)
    if primary.is_file():
        return primary
    alt = work / "shards" / f"g{group_index:02d}_{tile}_{key}.json"
    if alt.is_file():
        return alt
    return primary


def load_shard_doc(path: Path) -> dict:
    doc = json.loads(path.read_text())
    m = SHARD_NAME.match(path.name)
    if m:
        doc["tile"] = m.group("tile")
        doc["key"] = m.group("key")
    return doc


def rebuild(
    *,
    group_index: int,
    plan_path: Path,
    work: Path,
    seed: int,
    sample_y_step: int,
    wall_s: float | None = None,
) -> dict:
    plan = load_shard_plan(plan_path)
    pairs = group_pairs(plan, group_index)
    per_key: list[dict] = []
    shard_entries: list[dict] = []
    for tile, key in pairs:
        sp = resolve_shard(work, tile, key, group_index)
        if not sp.is_file():
            raise FileNotFoundError(sp)
        row = load_shard_doc(sp)
        rel = sp.relative_to(ROOT)
        shard_entries.append(
            {
                "tile": tile,
                "key": key,
                "result_path": str(rel),
                "status": "complete",
            }
        )
        per_key.append(row)

    totals = {
        "n_probes": 0,
        "agree_learned": 0,
        "agree_indep_routed_convention": 0,
        "agree_indep_internal": 0,
    }
    for pk in per_key:
        c = pk.get("probe_counts") or {}
        totals["n_probes"] += int(c.get("n_probes", pk.get("n_probes", 0)))
        totals["agree_learned"] += int(c.get("agree_learned", 0))
        totals["agree_indep_routed_convention"] += int(c.get("agree_indep_routed_convention", 0))
        totals["agree_indep_internal"] += int(c.get("agree_indep_internal", 0))

    manifest = {
        "schema": "p64_arbiter_shard_group_manifest_v1",
        "group_index": group_index,
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "header": build_manifest_header(
            seed=seed, sample_y_step=sample_y_step, plan_path=plan_path
        ),
        "shards": shard_entries,
        "wall_s": wall_s if wall_s is not None else 0.0,
        "totals": totals,
        "per_key": per_key,
    }
    out = work / "groups" / f"group_{group_index:02d}.json"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(manifest, indent=2) + "\n")
    return manifest


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--group", type=int, required=True)
    ap.add_argument("--plan", type=Path, default=ROOT / "results/matched_v2/reuse/p64_arbiter_full/shard_plan.json")
    ap.add_argument("--work", type=Path, default=ROOT / "results/matched_v2/reuse/p64_arbiter_full")
    ap.add_argument("--seed", type=int, default=7)
    ap.add_argument("--sample-y-step", type=int, default=1)
    ap.add_argument("--wall-s", type=float, default=None)
    args = ap.parse_args()
    t0 = time.perf_counter()
    manifest = rebuild(
        group_index=args.group,
        plan_path=args.plan,
        work=args.work,
        seed=args.seed,
        sample_y_step=args.sample_y_step,
        wall_s=args.wall_s if args.wall_s is not None else round(time.perf_counter() - t0, 3),
    )
    print(json.dumps(manifest["totals"], indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())