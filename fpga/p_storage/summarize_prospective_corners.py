#!/usr/bin/env python3
"""Count prospective_v1 sealed receipts (no scoring / no MAE)."""

from __future__ import annotations

import argparse
import json
from pathlib import Path

EXPECTED_LOGICAL = "5a00a0a154ef4f1d86b16f7ddde044ee73d570a4860a542622acaae01276032f"
ATTEMPT_SUFFIX = "pr16_prospective_v1"


def _wire_overuse(doc: dict) -> int | None:
    for block in (doc.get("resources"), doc, doc.get("critical_path") or {}):
        if not isinstance(block, dict):
            continue
        raw = block.get("wire_overuse")
        if raw is not None:
            return int(raw)
    return None


def summarize(cohort_dir: Path) -> dict:
    receipts: list[dict] = []
    for path in sorted(cohort_dir.glob("p_storage_*.json")):
        if ATTEMPT_SUFFIX not in path.name:
            continue
        doc = json.loads(path.read_text())
        receipts.append(doc)

    def bucket(key: str) -> dict[str, int]:
        out: dict[str, int] = {}
        for r in receipts:
            v = str(r.get(key) or "missing")
            out[v] = out.get(v, 0) + 1
        return out

    routed_clean = 0
    for r in receipts:
        if not r.get("route_completed") or r.get("route_legal") is not True:
            continue
        wo = _wire_overuse(r)
        if wo == 0:
            routed_clean += 1

    digest_ok = sum(
        1 for r in receipts if str(r.get("logical_trits_sha256") or "") == EXPECTED_LOGICAL
    )

    dp_ok = 0
    for r in receipts:
        if r.get("datapath_gate_ok") is True:
            dp_ok += 1
            continue
        res = r.get("resources") or {}
        if res.get("datapath_gate_ok") is True:
            dp_ok += 1
            continue
        if (r.get("datapath") or {}).get("datapath_gate_ok") is True:
            dp_ok += 1

    return {
        "receipt_total": len(receipts),
        "logical_trits_sha256_match": digest_ok,
        "partition": bucket("partition"),
        "storage_style": bucket("storage_style"),
        "failure_class": {
            k if k != "None" else "null": v for k, v in bucket("failure_class").items()
        },
        "route_completed": sum(1 for r in receipts if r.get("route_completed")),
        "route_legal_wire_overuse_0": routed_clean,
        "datapath_gate_ok": dp_ok,
    }


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--dir", type=Path, required=True)
    args = ap.parse_args()
    print(json.dumps(summarize(args.dir.resolve()), indent=2))


if __name__ == "__main__":
    main()