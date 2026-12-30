#!/usr/bin/env python3
"""Summarize parallel matrix probe JSON artifacts (20 shards, strict digests)."""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

from eval.track_c.verify_t32_freeze_replay import (
    EXPECTED_BUNDLE_SHA256,
    EXPECTED_MODEL_DIGEST_SHA256,
)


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
        rows.append(
            {
                "shard": shard,
                "digest_ok": doc.get("digest_ok")
                if doc.get("digest_ok") is not None
                else doc.get("model_digest_sha256") == EXPECTED_MODEL_DIGEST_SHA256,
                "bundle_ok": doc.get("bundle_ok")
                if doc.get("bundle_ok") is not None
                else doc.get("replayed_bundle_sha256") == EXPECTED_BUNDLE_SHA256,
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
    print("T32 replay parallel matrix summary")
    print(f"probe_files={len(paths)} missing_shards={missing or 'none'}")
    print("shard\tok\tdigest\tbundle\tcpu")
    bad = False
    for r in rows:
        ok = r["digest_ok"] and r["bundle_ok"]
        if not ok:
            bad = True
        dig = (r["model_digest_sha256"] or "")[:16]
        bun = (r["replayed_bundle_sha256"] or "")[:16]
        print(
            f"{r['shard']}\t{ok}\t{dig}\t{bun}\t{r['processor']}"
        )
    if missing:
        bad = True
    if bad:
        raise SystemExit("matrix summary: not all 20 shards passed strict digest+bundle")
    print("matrix summary: 20/20 strict c6cfb23b… / ad7e0db…")


if __name__ == "__main__":
    main()