#!/usr/bin/env python3
"""Summarize parallel matrix probe JSON artifacts (20 shards, ADR-116 replay contract)."""

from __future__ import annotations

import json
import re
import sys
from collections import Counter
from pathlib import Path


def _probe_files(root: Path) -> list[Path]:
    paths = sorted(root.glob("t32_replay_probe_*.json"))
    if paths:
        return paths
    return sorted(root.rglob("t32_replay_probe_*.json"))


def main() -> None:
    root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path.cwd()
    paths = _probe_files(root)
    rows: list[dict] = []
    for path in paths:
        m = re.search(r"t32_replay_probe_(\d+)\.json$", path.name)
        shard = int(m.group(1)) if m else -1
        doc = json.loads(path.read_text())
        cpu = doc.get("cpu") or {}
        ok = bool(doc.get("contract_ok"))
        if doc.get("status") == "error":
            ok = False
        rows.append(
            {
                "shard": shard,
                "contract_ok": ok,
                "replay_variant": doc.get("replay_variant"),
                "model_digest_sha256": doc.get("model_digest_sha256"),
                "replayed_bundle_sha256": doc.get("replayed_bundle_sha256"),
                "processor": cpu.get("processor") or "unknown",
                "openblas_coretype": cpu.get("env_openblas_coretype"),
                "npy_disable": cpu.get("env_npy_disable_cpu_features"),
            }
        )
    rows.sort(key=lambda r: r["shard"])
    expected_shards = set(range(1, 21))
    seen = {r["shard"] for r in rows if r["shard"] > 0}
    missing = sorted(expected_shards - seen)
    variants = Counter(r.get("replay_variant") or "?" for r in rows if r["contract_ok"])
    print("T32 replay parallel matrix summary (ADR-116)")
    print(f"probe_files={len(paths)} missing_shards={missing or 'none'}")
    print(f"variant_counts={dict(variants)}")
    print("shard\tok\tvariant\tdigest\tbundle\tcpu")
    bad = False
    for r in rows:
        ok = r["contract_ok"]
        if not ok:
            bad = True
        dig = (r["model_digest_sha256"] or "")[:16]
        bun = (r["replayed_bundle_sha256"] or "")[:16]
        print(
            f"{r['shard']}\t{ok}\t{r.get('replay_variant')}\t{dig}\t{bun}\t{r['processor']}"
        )
    if missing:
        bad = True
    if bad:
        raise SystemExit("matrix summary: not all 20 shards passed ADR-116 replay contract")
    print("matrix summary: 20/20 ADR-116 replay contract")


if __name__ == "__main__":
    main()