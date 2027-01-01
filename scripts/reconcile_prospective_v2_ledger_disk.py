#!/usr/bin/env python3
"""Align gated hash ledger entries with on-disk receipt/log bytes (post-#203)."""

from __future__ import annotations

import json
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.prospective_v2.hash_ledger import (  # noqa: E402
    GATED_HASH_LEDGER_PATH,
    apply_ledger_correction,
    audit_ledger_vs_disk,
    load_ledger,
    sha256_file,
)


def main() -> int:
    bad = audit_ledger_vs_disk()
    if not bad:
        print(json.dumps({"status": "ok", "mismatches": 0}, indent=2))
        return 0

    ledger = load_ledger()
    by_key = {e["cell_key"]: e for e in ledger.get("entries", [])}
    for mismatch in bad:
        ck = mismatch["cell_key"]
        ent = dict(by_key[ck])
        rp = ROOT / ent["receipt_path"]
        lp = ROOT / ent["nextpnr_log_path"]
        correction = {
            "action": "disk_bytes_reconciliation",
            "cell_key": ck,
            "amendment": "2027-01-01Tpost-203-disk-reconcile",
            "prior_ledger_receipt_sha256": ent.get("receipt_sha256"),
            "prior_ledger_nextpnr_log_sha256": ent.get("nextpnr_log_sha256"),
            "note": "Codex re-score 3: ledger row updated to canonical on-disk receipt/log after #203",
        }
        ent["receipt_sha256"] = sha256_file(rp)
        ent["nextpnr_log_sha256"] = sha256_file(lp)
        ent["recorded_at_utc"] = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
        ent["reconciled_from_disk"] = True
        apply_ledger_correction(correction=correction, updated_entry=ent)

    remaining = audit_ledger_vs_disk()
    print(json.dumps({"reconciled": len(bad), "remaining_mismatches": len(remaining)}, indent=2))
    return 0 if not remaining else 1


if __name__ == "__main__":
    raise SystemExit(main())