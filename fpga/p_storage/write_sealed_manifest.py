#!/usr/bin/env python3
"""Build manifest.json + manifest.sha256 over a sealed receipt directory."""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def canonical_json(obj: object) -> str:
    return json.dumps(obj, sort_keys=True, separators=(",", ":"))


def build_manifest(cohort_dir: Path, *, attempt: str, image_id: str) -> dict:
    receipts = sorted(cohort_dir.glob("p_storage_*.json"))
    entries: list[dict[str, str]] = []
    for path in receipts:
        rel = path.name
        entries.append({"path": rel, "sha256": sha256_file(path)})
    body = {
        "schema_version": "sealed-receipt-manifest-v1",
        "cohort": attempt,
        "image_id": image_id,
        "created_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "receipt_count": len(entries),
        "receipts": entries,
        "scoring_policy": "receipts_only_no_model_scoring",
    }
    digest = hashlib.sha256(canonical_json(body).encode()).hexdigest()
    body["manifest_sha256"] = digest
    return body


def main() -> int:
    ap = argparse.ArgumentParser(description="Write sealed cohort manifest (ADR-090).")
    ap.add_argument(
        "--dir",
        type=Path,
        default=ROOT / "sealed" / "t32_clean_v1",
        help="Directory containing p_storage_* receipt JSON files",
    )
    ap.add_argument("--attempt", default="t32_clean_v1")
    ap.add_argument("--image-id", default="T32")
    args = ap.parse_args()
    cohort = args.dir if args.dir.is_absolute() else ROOT / args.dir
    if not cohort.is_dir():
        print(f"missing cohort directory {cohort}", file=sys.stderr)
        return 2
    doc = build_manifest(cohort, attempt=args.attempt, image_id=args.image_id)
    manifest = cohort / "manifest.json"
    manifest.write_text(json.dumps(doc, indent=2) + "\n")
    (cohort / "manifest.sha256").write_text(doc["manifest_sha256"] + "\n")
    print(f"wrote {manifest} ({doc['receipt_count']} receipts, manifest_sha256={doc['manifest_sha256'][:16]}…)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())