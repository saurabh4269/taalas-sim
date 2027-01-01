#!/usr/bin/env python3
"""Append invalid_failure_record corrections (append-only; originals retained)."""

from __future__ import annotations

import argparse
import json
from datetime import datetime, timezone
from pathlib import Path

from eval.matched_v2.prospective_v2.hash_ledger import (
    GATED_HASH_LEDGER_PATH,
    ledger_lock,
    load_ledger,
    write_sha256_sidecar,
)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument(
        "--spec",
        type=Path,
        help="JSON list of {correction_id, cell_key, reason}",
    )
    ap.add_argument("--dry-run", action="store_true")
    args = ap.parse_args()
    if not args.spec or not args.spec.is_file():
        raise SystemExit("--spec required")
    items = json.loads(args.spec.read_text())
    if not isinstance(items, list):
        raise SystemExit("spec must be a JSON list")
    now = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    with ledger_lock(GATED_HASH_LEDGER_PATH):
        doc = load_ledger(GATED_HASH_LEDGER_PATH)
        corrections = doc.setdefault("corrections", [])
        existing = {
            (x.get("invalidates_correction_id"), x.get("cell_key"))
            for x in corrections
            if x.get("action") == "invalid_failure_record"
        }
        added = 0
        for item in items:
            cid = item.get("correction_id")
            cell_key = item.get("cell_key")
            reason = item.get("reason")
            if not cid or not cell_key or not reason:
                raise SystemExit(f"incomplete item: {item!r}")
            key = (cid, cell_key)
            if key in existing:
                continue
            corrections.append(
                {
                    "correction_id": now,
                    "action": "invalid_failure_record",
                    "invalidates_correction_id": cid,
                    "cell_key": cell_key,
                    "reason": reason,
                }
            )
            existing.add(key)
            added += 1
        if args.dry_run:
            print(f"would append {added} invalid_failure_record rows")
            return 0
        GATED_HASH_LEDGER_PATH.write_text(json.dumps(doc, indent=2) + "\n")
        write_sha256_sidecar(GATED_HASH_LEDGER_PATH)
        print(f"appended {added} invalid_failure_record rows")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())