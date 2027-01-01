#!/usr/bin/env python3
"""Audit B2Q receipt device gate (chipdb sha + nextpnr.log device) for reporting."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from eval.matched_v2.prospective.b2q_loaded_memory_audit import load_audit_sidecar
from eval.matched_v2.prospective.toolchain_parity import ROOT, device_check_row

RUNS_B2Q = ROOT / "results/matched_v2/prospective/runs/B2Q"
REPLICATION_B2Q = ROOT / "results/matched_v2/device_replication/b2q_target/B2Q"


def iter_gated_scored_receipts() -> list[Path]:
    out: list[Path] = []
    for rec in sorted(RUNS_B2Q.rglob("p_storage_*_geometry_reuse_corrected_v1.json")):
        if rec.name.count("_geometry_reuse_corrected_v1") > 1:
            continue
        audit = load_audit_sidecar(rec)
        if audit and audit.get("gate_ok"):
            out.append(rec)
    return out


def iter_replication_receipts() -> list[Path]:
    if not REPLICATION_B2Q.is_dir():
        return []
    return sorted(REPLICATION_B2Q.rglob("p_storage_*_geometry_reuse_corrected_v1.json"))


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument(
        "--cohort",
        choices=("gated_scored", "replication_100t", "all"),
        default="all",
    )
    ap.add_argument("--json-out", type=Path, default=None)
    args = ap.parse_args()

    paths: list[Path] = []
    if args.cohort in ("gated_scored", "all"):
        paths.extend(iter_gated_scored_receipts())
    if args.cohort in ("replication_100t", "all"):
        paths.extend(iter_replication_receipts())

    rows = []
    for p in paths:
        doc = json.loads(p.read_text())
        rows.append(device_check_row(doc, p))

    if args.json_out:
        args.json_out.parent.mkdir(parents=True, exist_ok=True)
        args.json_out.write_text(json.dumps(rows, indent=2) + "\n")

    ok = sum(1 for r in rows if r["ok"])
    print(f"device_gate_audit rows={len(rows)} ok={ok} fail={len(rows) - ok}")
    print(
        "receipt | cell | chipdb_sha ok | nextpnr_device | ok",
    )
    for r in rows:
        sha_ok = r["chipdb_sha256"] == r["expected_chipdb_sha256"]
        print(
            f"{r['receipt']} | {r['cell']} | {sha_ok} | "
            f"{r['nextpnr_log_device']!r} (exp {r['expected_nextpnr_device']!r}) | {r['ok']}"
        )
        if not r["ok"]:
            for iss in r["issues"]:
                print(f"  - {iss}", file=sys.stderr)

    return 0 if ok == len(rows) else 1


if __name__ == "__main__":
    raise SystemExit(main())