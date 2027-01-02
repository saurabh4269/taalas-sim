#!/usr/bin/env python3
"""Merge group shard JSON files into p64_routed_map_arbiter_full.json receipt."""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.bram_p64_full_arbiter import (  # noqa: E402
    COMMITTED,
    explain_prjxray_zip_mismatch,
    representative_init_keys,
)

SHARDS = ROOT / "results/matched_v2/reuse/p64_arbiter_full/shards"


def merge_groups(shard_dir: Path) -> dict:
    per_key: list[dict] = []
    for path in sorted(shard_dir.glob("s_*.json")):
        per_key.append(json.loads(path.read_text()))
    for path in sorted(shard_dir.glob("group_*.json")):
        chunk = json.loads(path.read_text())
        if isinstance(chunk, list):
            per_key.extend(chunk)
        elif isinstance(chunk, dict) and chunk.get("schema") == "p64_arbiter_shard_group_manifest_v1":
            continue
        else:
            per_key.append(chunk)
    for path in sorted(shard_dir.glob("g*_*.json")):
        per_key.append(json.loads(path.read_text()))
    tot = {
        "n_probes": 0,
        "agree_learned": 0,
        "agree_indep_internal": 0,
        "agree_indep_routed_convention": 0,
        "agree_both_maps": 0,
        "agree_neither": 0,
    }
    for pk in per_key:
        c = pk.get("probe_counts") or {}
        n = int(c.get("n_probes", 0))
        al = int(c.get("agree_learned", 0))
        ai = int(c.get("agree_indep_routed_convention", 0))
        aii = int(c.get("agree_indep_internal", 0))
        tot["n_probes"] += n
        tot["agree_learned"] += al
        tot["agree_indep_routed_convention"] += ai
        tot["agree_indep_internal"] += aii
        tot["agree_both_maps"] += min(al, ai)
        tot["agree_neither"] += max(0, n - al - ai + min(al, ai))
    expected_cases = 64
    complete = len(per_key) >= expected_cases
    verdict = "split_or_inconclusive"
    if tot["n_probes"] and tot["agree_learned"] == tot["n_probes"]:
        verdict = "learned_greedy_subseq"
    elif tot["n_probes"] and tot["agree_indep_routed_convention"] == tot["n_probes"]:
        verdict = "independent_routed_convention"
    elif tot["agree_learned"] > tot["agree_indep_routed_convention"]:
        verdict = "lean_learned"
    elif tot["agree_indep_routed_convention"] > tot["agree_learned"]:
        verdict = "lean_independent_routed_convention"
    return {
        "schema": "bram_p64_routed_map_arbiter_full_v1",
        "label": "measured_eda",
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "p": 64,
        "sample_y_step": 1,
        "init_keys": representative_init_keys(),
        "independent_map_explanation": explain_prjxray_zip_mismatch(),
        "per_key": per_key,
        "totals": tot,
        "verdict": verdict,
        "n_tile_key_cases": len(per_key),
        "expected_tile_key_cases": expected_cases,
        "arbiter_complete": complete,
        "expected_total_probes": expected_cases * 256,
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--shard-dir", type=Path, default=SHARDS)
    ap.add_argument("--out", type=Path, default=COMMITTED / "p64_routed_map_arbiter_full.json")
    args = ap.parse_args()
    rep = merge_groups(args.shard_dir)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(rep, indent=2, sort_keys=True) + "\n")
    sha = hashlib.sha256(args.out.read_bytes()).hexdigest()
    print(f"ARBITER_FULL_SHA256={sha}")
    print(f"totals={rep['totals']} verdict={rep['verdict']} cases={len(rep['per_key'])}")
    return 0 if rep.get("arbiter_complete") else 2


if __name__ == "__main__":
    raise SystemExit(main())