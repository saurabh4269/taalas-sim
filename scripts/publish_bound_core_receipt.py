#!/usr/bin/env python3
"""Publish bound qualified receipt to canonical T16 flat path."""
from __future__ import annotations

import json
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from eval.matched_v2.prospective.source_closure import validate_bound_core_receipt
from scripts.export_wp02_core_t16_receipt import export_receipt

FAMILY_STYLE = {
    "logic": "logic_inferred",
    "lutram": "dist",
    "bram": "bram",
    "init_p": "init_p",
    "init_s": "init_s",
}
FAMILY_DIR = {
    "logic": "logic",
    "lutram": "lutram",
    "bram": "bram",
    "init_p": "init_p",
    "init_s": "init_s",
}


def publish(receipt: Path, family: str, p: int, seed: int) -> Path:
    doc = json.loads(receipt.read_text())
    issues = validate_bound_core_receipt(doc)
    if issues:
        raise SystemExit("validate_bound_core_receipt: " + "; ".join(issues))
    style = FAMILY_STYLE[family]
    fam_dir = FAMILY_DIR[family]
    t16 = ROOT / f"results/matched_v2/core/{fam_dir}/P{p}/s{seed}/T16"
    flat = t16 / f"p_storage_P{p}_{style}_s{seed}.json"
    prov = t16 / "provisional_unbound"
    if flat.is_file():
        prov.mkdir(parents=True, exist_ok=True)
        dest = prov / flat.name
        if dest.exists():
            dest = prov / f"{flat.stem}_replaced.json"
        shutil.move(str(flat), str(dest))
    out = export_receipt(receipt, ROOT)
    if out != flat:
        shutil.move(str(out), str(flat))
    return flat


def main() -> int:
    import argparse

    ap = argparse.ArgumentParser()
    ap.add_argument("receipt", type=Path)
    ap.add_argument("--family", required=True)
    ap.add_argument("--p", type=int, required=True)
    ap.add_argument("--seed", type=int, required=True)
    args = ap.parse_args()
    p = publish(args.receipt.resolve(), args.family, args.p, args.seed)
    print(p)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())