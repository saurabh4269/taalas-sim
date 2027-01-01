#!/usr/bin/env python3
"""Verify shard manifest partitions missing ledger keys exactly once."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from eval.matched_v2.prospective_v2.constants import PLANNED_CELLS, ROOT
from eval.matched_v2.prospective_v2.hash_ledger import cell_key, load_ledger
from eval.matched_v2.prospective_v2.shard_cells import FAMILY_TO_STYLE, all_routing_rows

DEFAULT_MANIFEST = (
    ROOT
    / "results/matched_v2/prospective_v2/seals/routing_shard_manifest_2027-01-01T160000Z.json"
)


def missing_keys() -> set[str]:
    doc = load_ledger()
    gated = {e["cell_key"] for e in doc.get("entries", [])}
    out: set[str] = set()
    for image_id, fam, p, seed in all_routing_rows():
        style = FAMILY_TO_STYLE[fam]
        ck = cell_key(image_id=image_id, p=p, seed=seed, style=style)
        if ck not in gated:
            out.add(ck)
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--manifest", type=Path, default=DEFAULT_MANIFEST)
    args = ap.parse_args()
    manifest = json.loads(args.manifest.read_text())
    assigned: list[str] = []
    for shard in manifest.get("shards", []):
        assigned.extend(shard.get("cells") or [])
    missing = missing_keys()
    doc = load_ledger()
    n = len(doc.get("entries", []))
    gated = {e["cell_key"] for e in doc.get("entries", [])}
    dup = {k for k in assigned if assigned.count(k) > 1}
    issues: list[str] = []
    if n >= PLANNED_CELLS:
        print(f"ledger already {n}/{PLANNED_CELLS}; nothing missing")
        return 0
    if dup:
        issues.append(f"duplicate manifest keys: {sorted(dup)}")
    if len(assigned) != 25:
        issues.append(f"manifest assigns {len(assigned)} cells, expected 25 at launch")
    extra = set(assigned) - missing
    not_gated_extra = extra - gated
    if not_gated_extra:
        issues.append(
            f"manifest keys not missing and not gated: {sorted(not_gated_extra)}"
        )
    uncovered = missing - set(assigned)
    if uncovered and not issues:
        print(
            f"note: {len(uncovered)} missing keys outside S5–S9 manifest (other shards)",
            file=sys.stderr,
        )
    if issues:
        for i in issues:
            print(i, file=sys.stderr)
        return 2
    print(f"ok missing={len(missing)} ledger={n}/{PLANNED_CELLS} shards={len(manifest.get('shards', []))}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())