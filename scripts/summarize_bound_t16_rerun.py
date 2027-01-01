#!/usr/bin/env python3
"""Summarize bound T16 LOGIC rerun vs provisional flat receipts."""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.prospective.source_closure import validate_bound_core_receipt

JOBS = [(8, s) for s in (7, 13, 29)] + [(64, s) for s in (7, 13, 29)]


def load_metrics(path: Path) -> dict:
    if not path.is_file():
        return {}
    d = json.loads(path.read_text())
    r = d.get("resources") or {}
    bel = r.get("routed_physical_bels") or {}
    return {
        "slice_lutx": bel.get("slice_lutx", r.get("slice_lutx")),
        "slice_ffx": bel.get("slice_ffx"),
        "ramb36": bel.get("ramb36e1", r.get("ramb36_equiv")),
        "routed_fmax_mhz": r.get("routed_fmax_mhz"),
        "provisional_unbound": d.get("bound_publish") is None
        and d.get("inputs", {}).get("git_head") == "0a5d4304530de95c5bf3864ae9bb1c7e67f97eea",
    }


def attempt_count(t16_dir: Path) -> int:
    n = 0
    for d in t16_dir.iterdir():
        if not d.is_dir():
            continue
        if d.name.startswith(("bound_", "accept_")):
            n += 1
        elif d.name.startswith("T16_OP"):
            for ad in d.iterdir():
                if ad.is_dir() and ad.name.startswith(("bound_", "accept_")):
                    n += 1
    return n


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--write", type=Path, default=None)
    args = ap.parse_args()
    rows = []
    for p, seed in JOBS:
        t16 = ROOT / f"results/matched_v2/core/logic/P{p}/s{seed}/T16"
        flat = t16 / f"p_storage_P{p}_logic_inferred_s{seed}.json"
        aid = f"bound_logic_P{p}_s{seed}"
        attempt = t16 / f"T16_OP_logic_P{p}__seed{seed}" / aid
        prov_dir = t16 / "provisional_unbound"
        prov_files = sorted(prov_dir.glob("*.json")) if prov_dir.is_dir() else []
        prov_path = prov_files[-1] if prov_files else None
        # If flat still provisional (export script), treat as provisional source for delta
        prov_metrics = load_metrics(prov_path) if prov_path else {}
        if not prov_metrics and flat.is_file():
            cur = load_metrics(flat)
            if cur and not cur.get("bound_publish"):
                prov_metrics = cur
        bound_metrics = load_metrics(flat) if flat.is_file() else {}
        issues = []
        if flat.is_file():
            issues = validate_bound_core_receipt(json.loads(flat.read_text()))
        row = {
            "cell": f"T16 logic P{p} s{seed}",
            "p": p,
            "seed": seed,
            "attempt_id": aid,
            "attempt_path": str(attempt.relative_to(ROOT)),
            "flat_receipt": str(flat.relative_to(ROOT)) if flat.is_file() else None,
            "validate_issues": issues,
            "ok": flat.is_file() and not issues,
            "attempt_count": attempt_count(t16),
            "provisional_source": str(prov_path.relative_to(ROOT)) if prov_path else None,
            **{f"bound_{k}": v for k, v in bound_metrics.items() if k != "provisional_unbound"},
            **{
                f"provisional_{k}": v
                for k, v in prov_metrics.items()
                if k != "provisional_unbound"
            },
        }
        for k in ("slice_lutx", "slice_ffx", "ramb36", "routed_fmax_mhz"):
            b = row.get(f"bound_{k}")
            o = row.get(f"provisional_{k}")
            if b is not None and o is not None and isinstance(b, (int, float)) and isinstance(o, (int, float)):
                row[f"delta_{k}"] = round(b - o, 4) if isinstance(b, float) or isinstance(o, float) else b - o
        if (attempt / "publish_blocked.json").is_file():
            row["publish_blocked"] = json.loads((attempt / "publish_blocked.json").read_text())
        rows.append(row)

    out = {
        "campaign": "bound_logic_t16_wp02",
        "wp02_acceptance_sha": "0a5d4304530de95c5bf3864ae9bb1c7e67f97eea",
        "qualified": sum(1 for r in rows if r["ok"]),
        "total": len(rows),
        "cells": rows,
    }
    text = json.dumps(out, indent=2) + "\n"
    if args.write:
        args.write.parent.mkdir(parents=True, exist_ok=True)
        args.write.write_text(text)
    print(text)
    return 0 if out["qualified"] == out["total"] else 1


if __name__ == "__main__":
    raise SystemExit(main())