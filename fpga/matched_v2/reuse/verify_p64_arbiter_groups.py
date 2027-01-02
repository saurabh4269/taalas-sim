#!/usr/bin/env python3
"""Verify P64 arbiter group manifests under p64_arbiter_full/groups/."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
GROUPS = ROOT / "results/matched_v2/reuse/p64_arbiter_full/groups"
SHARDS = ROOT / "results/matched_v2/reuse/p64_arbiter_full/shards"


def _group_totals(doc: object) -> tuple[int, int, int]:
    if isinstance(doc, list):
        n = al = 0
        for row in doc:
            c = row.get("probe_counts") or {}
            n += int(c.get("n_probes", row.get("n_probes", 0)))
            al += int(c.get("agree_learned", 0))
        return n, al, 1
    if not isinstance(doc, dict):
        return 0, 0, 1
    step = int(doc.get("sample_y_step") or doc.get("header", {}).get("sample_y_step") or 1)
    t = doc.get("totals") or {}
    if t:
        return int(t.get("n_probes", 0)), int(t.get("agree_learned", 0)), step
    shards = doc.get("shards") or []
    if shards and shards[0].get("status") == "pending":
        return -1, -1, step
    n = al = 0
    for row in shards:
        c = row.get("probe_counts") or {}
        n += int(c.get("n_probes", row.get("n_probes", 0)))
        al += int(c.get("agree_learned", 0))
    return n, al, step


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--groups-dir", type=Path, default=GROUPS)
    ap.add_argument("--expect", type=int, nargs="*", default=list(range(0, 16)))
    ap.add_argument("--probes-per-group", type=int, default=1024)
    ap.add_argument("--sample-y-step", type=int, default=1)
    args = ap.parse_args()
    failures: list[str] = []
    for gi in args.expect:
        path = args.groups_dir / f"group_{gi:02d}.json"
        alt = SHARDS / f"group_{gi:02d}.json"
        if not path.is_file() and alt.is_file():
            path = alt
        if not path.is_file():
            failures.append(f"group_{gi:02d}: missing {path}")
            continue
        doc = json.loads(path.read_text())
        n, al, step = _group_totals(doc)
        if n == -1:
            failures.append(f"group_{gi:02d}: pending manifest")
            continue
        if step != args.sample_y_step:
            failures.append(f"group_{gi:02d}: sample_y_step={step} want {args.sample_y_step}")
        if n != args.probes_per_group or al != n:
            failures.append(f"group_{gi:02d}: n_probes={n} agree_learned={al} want {args.probes_per_group}")
    if failures:
        for f in failures:
            print(f, file=sys.stderr)
        return 1
    print(f"OK groups {args.expect} ({args.probes_per_group} probes, step {args.sample_y_step})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())