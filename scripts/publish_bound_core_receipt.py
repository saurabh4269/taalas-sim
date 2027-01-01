#!/usr/bin/env python3
"""Publish bound attempt receipt to flat path; retire provisional export."""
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
CONTROL_OP_DIGEST = "8350bedf0f50f3bad6d510f2b97bc74ca1d84d5c2c860c36c9b73c26fa8558b9"


def flat_path_for(*, kind: str, image: str, p: int, seed: int, family: str) -> Path:
    style = STYLE_BY_FAMILY[family]
    name = f"p_storage_P{p}_{style}_s{seed}.json"
    image = image.upper()
    if kind == "wp08":
        return ROOT / f"results/matched_v2/replication/P{p}/logic/s{seed}/{image}" / name
    if kind == "wp09_intervention":
        return (
            ROOT
            / f"results/matched_v2/intervention_runs/logic/T16_OP_logic_P{p}__seed{seed}"
            / name
        )
    return ROOT / f"results/matched_v2/core/{family}/P{p}/s{seed}/{image}" / name


def assert_intervention_digests(receipt: dict, attempt_dir: Path, *, p: int) -> list[str]:
    issues: list[str] = []
    meta_path = attempt_dir / "cell_meta.json"
    if meta_path.is_file():
        meta = json.loads(meta_path.read_text())
        op = meta.get("op_stream_digest")
        if op == CONTROL_OP_DIGEST:
            issues.append("intervention op_stream_digest matches control T16 P8 ROM")
        variant = meta.get("intervention_variant") or meta.get("variant")
        if variant != "rearranged_synthetic":
            issues.append(f"intervention variant expected rearranged_synthetic, got {variant!r}")
    gen = attempt_dir / "worktree" / ".matched_v2_gen" / attempt_dir.name
    if not gen.is_dir():
        gen = attempt_dir / "gen"
    if not (gen / "weight_words_P8_logic_bank0.hex").is_file():
        issues.append("missing rearranged logic_bank0 hex under gen")
    if not (gen / f"weight_words_P{p}.hex").is_file():
        issues.append(f"missing rearranged weight_words_P{p}.hex under gen")
    return issues


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--attempt-dir", type=Path, required=True)
    ap.add_argument("--family", default="logic")
    ap.add_argument("--p", type=int, required=True)
    ap.add_argument("--seed", type=int, required=True)
    ap.add_argument("--image", default="T16")
    ap.add_argument("--kind", default="core", choices=("core", "wp08", "wp09_intervention"))
    args = ap.parse_args()
    attempt = args.attempt_dir.resolve()
    flat_path = flat_path_for(
        kind=args.kind,
        image=args.image,
        p=args.p,
        seed=args.seed,
        family=args.family,
    )
    prov_dir = flat_path.parent / "provisional_unbound"
    prov_dir.mkdir(parents=True, exist_ok=True)

    pubs = list((attempt / "receipt_publish").glob("*.json"))
    if not pubs:
        print("no receipt_publish", file=sys.stderr)
        return 2
    receipt = json.loads(pubs[0].read_text())
    issues = validate_bound_core_receipt(receipt)
    if args.kind == "wp09_intervention":
        issues.extend(assert_intervention_digests(receipt, attempt, p=args.p))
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
    meta_path = attempt / "cell_meta.json"
    if meta_path.is_file():
        meta = json.loads(meta_path.read_text())
        if meta.get("intervention_variant"):
            doc["intervention_variant"] = meta["intervention_variant"]
            inputs = dict(doc.get("inputs") or {})
            inputs["intervention_variant"] = meta["intervention_variant"]
            inputs["intervention_id"] = "histogram_preserving_regularity_v1"
            doc["inputs"] = inputs
    doc["source"] = str(flat_path)
    doc["_path"] = str(flat_path)
    doc["bound_publish"] = {
        "attempt_dir": str(attempt.relative_to(ROOT)),
        "published_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "kind": args.kind,
        "image": args.image.upper(),
    }
    flat_path.parent.mkdir(parents=True, exist_ok=True)
    flat_path.write_text(json.dumps(doc, indent=2) + "\n")
    print(flat_path)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())