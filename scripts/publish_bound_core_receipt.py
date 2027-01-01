#!/usr/bin/env python3
"""Publish bound attempt receipt to flat core/T16 path; retire provisional export."""
from __future__ import annotations

import argparse
import json
import shutil
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.prospective.source_closure import validate_bound_core_receipt

STYLE_BY_FAMILY = {
    "logic": "logic_inferred",
    "lutram": "dist",
    "bram": "bram",
    "init_p": "init_p",
    "init_s": "init_s",
}
DIR_BY_FAMILY = {
    "logic": "logic",
    "lutram": "lutram",
    "bram": "bram",
    "init_p": "init_p",
    "init_s": "init_s",
}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--attempt-dir", type=Path, required=True)
    ap.add_argument("--family", default="logic")
    ap.add_argument("--p", type=int, required=True)
    ap.add_argument("--seed", type=int, required=True)
    args = ap.parse_args()
    attempt = args.attempt_dir.resolve()
    style = STYLE_BY_FAMILY[args.family]
    fam_dir = DIR_BY_FAMILY[args.family]
    flat_name = f"p_storage_P{args.p}_{style}_s{args.seed}.json"
    t16_dir = ROOT / f"results/matched_v2/core/{fam_dir}/P{args.p}/s{args.seed}/T16"
    flat_path = t16_dir / flat_name
    prov_dir = t16_dir / "provisional_unbound"
    prov_dir.mkdir(parents=True, exist_ok=True)

    pubs = list((attempt / "receipt_publish").glob("*.json"))
    if not pubs:
        print("no receipt_publish", file=sys.stderr)
        return 2
    receipt = json.loads(pubs[0].read_text())
    issues = validate_bound_core_receipt(receipt)
    if issues:
        for i in issues:
            print(i, file=sys.stderr)
        return 3

    if flat_path.is_file():
        stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
        dest = prov_dir / f"{flat_path.stem}_provisional_{stamp}.json"
        shutil.move(str(flat_path), dest)
        print(f"moved provisional to {dest.relative_to(ROOT)}")

    doc = dict(receipt)
    doc["source"] = str(flat_path)
    doc["_path"] = str(flat_path)
    doc["bound_publish"] = {
        "attempt_dir": str(attempt.relative_to(ROOT)),
        "published_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
    }
    flat_path.write_text(json.dumps(doc, indent=2) + "\n")
    print(flat_path)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())