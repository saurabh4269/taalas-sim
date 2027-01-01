#!/usr/bin/env python3
"""Publish qualified matched_v2 attempt receipt to core/T16 path for WP10 prospective."""
from __future__ import annotations

import argparse
import json
from pathlib import Path

WP02_ACCEPT = "0a5d4304530de95c5bf3864ae9bb1c7e67f97eea"
FAMILY_DIR = {
    "logic_inferred": "logic",
    "dist": "lutram",
    "bram": "bram",
    "init_p": "init_p",
    "init_s": "init_s",
}


def export_receipt(receipt_path: Path, repo: Path, out_name: str | None = None) -> Path:
    doc = json.loads(receipt_path.read_text())
    style = doc["storage_style"]
    p = int(doc["read_parallelism_p"])
    seed = int(doc["seed"]["implementation"])
    fam = FAMILY_DIR.get(style, style)
    name = out_name or f"p_storage_P{p}_{style}_s{seed}.json"
    out = repo / f"results/matched_v2/core/{fam}/P{p}/s{seed}/T16" / name
    out.parent.mkdir(parents=True, exist_ok=True)
    inputs = doc.setdefault("inputs", {})
    inputs["git_head"] = WP02_ACCEPT
    closure = inputs.setdefault("matched_v2_closure", {})
    closure["wp02_acceptance_commit"] = WP02_ACCEPT
    closure["receipt_label"] = doc.get("candidate_label") or "matched_v2_accepted"
    tools = doc.setdefault("tools", {})
    tools["git_head"] = WP02_ACCEPT
    doc["git_sha"] = WP02_ACCEPT
    doc["source"] = str(out)
    doc["_path"] = str(out)
    out.write_text(json.dumps(doc, indent=2) + "\n")
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("receipt", type=Path)
    ap.add_argument("--repo", type=Path, default=Path(__file__).resolve().parents[1])
    ap.add_argument("--name", default=None)
    args = ap.parse_args()
    out = export_receipt(args.receipt.resolve(), args.repo.resolve(), args.name)
    print(out)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())