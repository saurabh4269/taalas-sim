#!/usr/bin/env python3
"""Append invalid_failure_record corrections for spurious routing_attempt_failed rows."""

from __future__ import annotations

import argparse
import json
from datetime import datetime, timezone

from eval.matched_v2.prospective_v2.hash_ledger import (
    GATED_HASH_LEDGER_PATH,
    ledger_lock,
    load_ledger,
    write_sha256_sidecar,
)

REASON = (
    "Spurious record: launcher bash bug set exit_code=0 after failed if-test; "
    "and/or missing log_path (log redirect failed, /usr/bin/time missing on coordinator VM). "
    "Coordinator tmux prospective-v2-missing-s1 ONLY_MISSING launcher stopped 2027-01-01T16:10Z."
)

# Ten cells from commits 00d0007d..d6ea91cf (ledger may have been rebased; mark by correction_id).
ARCHIVED_SPIRIOUS = [
    ("2027-01-01T15:46:00Z", "MI2_SYN_BLK/P64/s7/bram"),
    ("2027-01-01T15:46:01Z", "MI2_SYN_BLK/P64/s7/dist"),
    ("2027-01-01T15:46:02Z", "MI2_SYN_BLK/P64/s7/logic_inferred"),
    ("2027-01-01T15:48:30Z", "MI2_B0K/P64/s7/logic_inferred"),
    ("2027-01-01T15:57:02Z", "MI2_B3Q/P64/s7/dist"),
    ("2027-01-01T15:57:04Z", "MI2_B3Q/P64/s7/init_p"),
    ("2027-01-01T15:57:05Z", "MI2_B3Q/P64/s7/logic_inferred"),
    ("2027-01-01T15:57:07Z", "MI2_B3Q/P8/s7/bram"),
    ("2027-01-01T15:57:08Z", "MI2_DEG_Z/P64/s7/bram"),
    ("2027-01-01T15:57:10Z", "MI2_DEG_Z/P64/s7/init_s"),
]


def is_spurious(c: dict) -> bool:
    if c.get("action") != "routing_attempt_failed":
        return False
    if c.get("exit_code") == 0:
        return True
    if not c.get("log_path"):
        return True
    return False


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--dry-run", action="store_true")
    args = ap.parse_args()
    with ledger_lock(GATED_HASH_LEDGER_PATH):
        doc = load_ledger(GATED_HASH_LEDGER_PATH)
        corrections = doc.setdefault("corrections", [])
        existing_inv = {
            (x.get("invalidates_correction_id"), x.get("cell_key"))
            for x in corrections
            if x.get("action") == "invalid_failure_record"
        }
        added = 0
        now = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
        for c in corrections:
            if not is_spurious(c):
                continue
            cid = c.get("correction_id")
            key = (cid, c.get("cell_key"))
            if key in existing_inv:
                continue
            corrections.append(
                {
                    "correction_id": now,
                    "action": "invalid_failure_record",
                    "invalidates_correction_id": cid,
                    "cell_key": c.get("cell_key"),
                    "reason": REASON,
                }
            )
            added += 1
        for cid, cell_key in ARCHIVED_SPIRIOUS:
            if any(
                x.get("action") == "invalid_failure_record"
                and x.get("invalidates_correction_id") == cid
                for x in corrections
            ):
                continue
            corrections.append(
                {
                    "correction_id": now,
                    "action": "invalid_failure_record",
                    "invalidates_correction_id": cid,
                    "cell_key": cell_key,
                    "reason": REASON
                    + (
                        " (original routing_attempt_failed absent after rebase)"
                        if not any(
                            x.get("correction_id") == cid
                            for x in corrections
                            if x.get("action") == "routing_attempt_failed"
                        )
                        else ""
                    ),
                }
            )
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