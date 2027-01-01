#!/usr/bin/env python3
"""Append-only ledger correction for a failed prospective v2 routing attempt."""

from __future__ import annotations

import argparse
import json
import sys
from datetime import datetime, timezone
from pathlib import Path

from eval.matched_v2.prospective_v2.hash_ledger import (
    GATED_HASH_LEDGER_PATH,
    cell_key,
    ledger_lock,
    load_ledger,
    write_sha256_sidecar,
)
from eval.matched_v2.prospective_v2.constants import ROOT
from eval.matched_v2.prospective_v2.shard_cells import FAMILY_TO_STYLE


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--image-id", required=True)
    ap.add_argument("--family", required=True)
    ap.add_argument("--p", type=int, required=True)
    ap.add_argument("--seed", type=int, default=7)
    ap.add_argument("--attempt-id", required=True)
    ap.add_argument("--exit-code", type=int, required=True)
    ap.add_argument("--log-path", type=Path, default=None)
    ap.add_argument("--summary", default="")
    args = ap.parse_args()

    if args.exit_code == 0:
        print("refuse: exit_code 0 is not a routing failure", file=sys.stderr)
        return 2
    log_rel = None
    if args.log_path is None or not args.log_path.is_file():
        print("refuse: log_path must exist and be a file", file=sys.stderr)
        return 2

    style = FAMILY_TO_STYLE[args.family]

    key = cell_key(
        image_id=args.image_id, p=args.p, seed=args.seed, style=style
    )
    try:
        log_rel = str(args.log_path.resolve().relative_to(ROOT))
    except ValueError:
        log_rel = str(args.log_path)

    correction = {
        "correction_id": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "action": "routing_attempt_failed",
        "cell_key": key,
        "attempt_id": args.attempt_id,
        "exit_code": args.exit_code,
        "summary": (args.summary or "")[:2000],
        "log_path": log_rel,
    }

    with ledger_lock(GATED_HASH_LEDGER_PATH):
        doc = load_ledger(GATED_HASH_LEDGER_PATH)
        doc.setdefault("corrections", []).append(correction)
        GATED_HASH_LEDGER_PATH.write_text(json.dumps(doc, indent=2) + "\n")
        write_sha256_sidecar(GATED_HASH_LEDGER_PATH)
    print(key)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())