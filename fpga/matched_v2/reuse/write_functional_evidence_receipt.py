#!/usr/bin/env python3
"""Nest verified-update and patched-impl sim receipts for EXT2 functional evidence."""

from __future__ import annotations

import argparse
import json
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
COMMITTED = ROOT / "results/matched_v2/reuse/committed"


def nest_receipt(
    *,
    verified: dict[str, Any],
    patched: dict[str, Any],
    recorded_at: str | None = None,
) -> dict[str, Any]:
    ts = recorded_at or datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    return {
        "schema": "matched_v2_functional_evidence_nested_v1",
        "recorded_at_utc": ts,
        "label": "simulated_and_measured_eda",
        "verified_independent_update": verified,
        "patched_implementation_sim": patched,
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--verified", type=Path, default=COMMITTED / "verified_independent_update.json")
    ap.add_argument("--patched", type=Path, default=COMMITTED / "patched_implementation_sim.json")
    ap.add_argument("--out", type=Path, default=COMMITTED / "functional_evidence_receipt.json")
    args = ap.parse_args()
    verified = json.loads(args.verified.read_text())
    patched = json.loads(args.patched.read_text())
    doc = nest_receipt(verified=verified, patched=patched)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")
    print(json.dumps({"wrote": str(args.out)}, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())