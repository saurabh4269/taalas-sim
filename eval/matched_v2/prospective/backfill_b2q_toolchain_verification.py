#!/usr/bin/env python3
"""Persist toolchain_verification.nextpnr_log_device from local attempt nextpnr.log."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from eval.matched_v2.prospective.b2q_loaded_memory_audit import load_audit_sidecar
from eval.matched_v2.prospective.toolchain_parity import (
    ROOT,
    inject_toolchain_verification,
    nextpnr_log_device_from_doc,
)

RUNS_B2Q = ROOT / "results/matched_v2/prospective/runs/B2Q"
DEVICE_B2Q = ROOT / "results/matched_v2/device_replication/b2q_target/B2Q"


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--gated-only", action="store_true", default=True)
    ap.add_argument("--dry-run", action="store_true")
    args = ap.parse_args()

    updated = 0
    skipped = 0
    failed = 0
    for rec in sorted(RUNS_B2Q.rglob("p_storage_*_geometry_reuse_corrected_v1.json")):
        if rec.name.count("_geometry_reuse_corrected_v1") > 1:
            continue
        if args.gated_only:
            audit = load_audit_sidecar(rec)
            if not audit or not audit.get("gate_ok"):
                continue
        doc = json.loads(rec.read_text())
        if nextpnr_log_device_from_doc(doc):
            skipped += 1
            continue
        new_doc, err = inject_toolchain_verification(doc, receipt_path=rec)
        if err:
            print(f"skip {rec.relative_to(ROOT)}: {err}", file=sys.stderr)
            failed += 1
            continue
        if not args.dry_run:
            rec.write_text(json.dumps(new_doc, indent=2) + "\n")
        print(f"stamp {rec.relative_to(ROOT)} -> {new_doc['toolchain_verification']['nextpnr_log_device']}")
        updated += 1

    print(f"updated={updated} skipped={skipped} failed={failed}")
    return 0 if failed == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())