#!/usr/bin/env python3
"""Build manifest.json + manifest.sha256 over sealed receipt directories."""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

T32_COHORT_ROOT = ROOT / "sealed" / "t32_clean_v1"
T32_SEED_SUBDIRS = ("seed7", "seed13", "seed29")


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def canonical_json(obj: object) -> str:
    return json.dumps(obj, sort_keys=True, separators=(",", ":"))


def collect_receipt_entries(cohort_dir: Path, *, combine_subseeds: bool = False) -> list[dict[str, str]]:
    """List receipt files with manifest-relative paths."""
    entries: list[tuple[str, Path]] = []
    if combine_subseeds:
        for subname in T32_SEED_SUBDIRS:
            sub = cohort_dir / subname
            if not sub.is_dir():
                continue
            prefix = f"{subname}/"
            for path in sorted(sub.glob("p_storage_*.json")):
                entries.append((prefix + path.name, path))
    else:
        for path in sorted(cohort_dir.glob("p_storage_*.json")):
            entries.append((path.name, path))
    out: list[dict[str, str]] = []
    for rel, path in entries:
        out.append({"path": rel, "sha256": sha256_file(path)})
    return out


def build_manifest(
    cohort_dir: Path,
    *,
    attempt: str,
    image_id: str,
    combine_subseeds: bool = False,
    manifest_note: str | None = None,
    preregistered_manifest_sha256: str | None = None,
) -> dict:
    entries = collect_receipt_entries(cohort_dir, combine_subseeds=combine_subseeds)
    body: dict = {
        "schema_version": "sealed-receipt-manifest-v1",
        "cohort": attempt,
        "image_id": image_id,
        "created_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "receipt_count": len(entries),
        "receipts": entries,
        "scoring_policy": "receipts_only_no_model_scoring",
    }
    if combine_subseeds:
        body["layout"] = "per_seed_subdirs"
        body["seed_subdirs"] = list(T32_SEED_SUBDIRS)
    if manifest_note:
        body["note"] = manifest_note
    if preregistered_manifest_sha256:
        body["preregistered_manifest_sha256"] = preregistered_manifest_sha256
    digest = hashlib.sha256(canonical_json(body).encode()).hexdigest()
    body["manifest_sha256"] = digest
    return body


def write_manifest(cohort_dir: Path, doc: dict) -> None:
    manifest = cohort_dir / "manifest.json"
    manifest.write_text(json.dumps(doc, indent=2) + "\n")
    (cohort_dir / "manifest.sha256").write_text(doc["manifest_sha256"] + "\n")


def main() -> int:
    ap = argparse.ArgumentParser(description="Write sealed cohort manifest (ADR-090).")
    ap.add_argument(
        "--dir",
        type=Path,
        default=T32_COHORT_ROOT,
        help="Cohort root (for --combine) or a seed subdir (e.g. sealed/t32_clean_v1/seed7)",
    )
    ap.add_argument("--attempt", default="t32_clean_v1")
    ap.add_argument("--image-id", default="T32")
    ap.add_argument(
        "--combine",
        action="store_true",
        help="At t32_clean_v1 root: include seed7/ seed13/ seed29/ receipts",
    )
    ap.add_argument(
        "--preregistered-manifest",
        type=Path,
        default=None,
        help="Frozen phase-1 manifest.json; records sha256 on sealed receipt manifest",
    )
    args = ap.parse_args()
    cohort = args.dir if args.dir.is_absolute() else ROOT / args.dir
    if not cohort.is_dir():
        print(f"missing cohort directory {cohort}", file=sys.stderr)
        return 2

    if args.combine:
        if cohort.resolve() != T32_COHORT_ROOT.resolve():
            print("--combine requires --dir sealed/t32_clean_v1", file=sys.stderr)
            return 2
        doc = build_manifest(
            cohort,
            attempt=args.attempt,
            image_id=args.image_id,
            combine_subseeds=True,
            manifest_note="Combined across seed7/seed13/seed29 subdirs.",
        )
        write_manifest(cohort, doc)
        print(
            f"wrote {cohort / 'manifest.json'} ({doc['receipt_count']} receipts combined, "
            f"manifest_sha256={doc['manifest_sha256'][:16]}…)"
        )
        return 0

    is_subseed = cohort.name.startswith("seed") and cohort.parent.name in (
        "t32_clean_v1",
        "prospective_v1",
        "geometry_reuse_v1",
    )
    prereg_sha: str | None = None
    if args.preregistered_manifest is not None:
        prereg_path = (
            args.preregistered_manifest
            if args.preregistered_manifest.is_absolute()
            else ROOT / args.preregistered_manifest
        )
        if not prereg_path.is_file():
            print(f"missing preregistered manifest {prereg_path}", file=sys.stderr)
            return 2
        prereg_sha = sha256_file(prereg_path)
    doc = build_manifest(
        cohort,
        attempt=args.attempt,
        image_id=args.image_id,
        combine_subseeds=False,
        manifest_note=f"implementation_seed={cohort.name}" if is_subseed else None,
        preregistered_manifest_sha256=prereg_sha,
    )
    write_manifest(cohort, doc)
    print(f"wrote {cohort / 'manifest.json'} ({doc['receipt_count']} receipts, manifest_sha256={doc['manifest_sha256'][:16]}…)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())