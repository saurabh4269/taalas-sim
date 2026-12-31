#!/usr/bin/env python3
"""Identity-neutral integrity checks inside an export tree only."""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def _read_json(path: Path) -> dict:
    return json.loads(path.read_text())


def verify_preregistered_and_sealed(export_root: Path) -> list[str]:
    errors: list[str] = []
    sums_root = export_root / "paper" / "track_c" / "preregistered"
    if sums_root.is_dir():
        for sums_path in sums_root.rglob("SHA256SUMS.json"):
            rel_dir = sums_path.parent.relative_to(export_root)
            doc = _read_json(sums_path)
            for name, expected in (doc.get("files") or {}).items():
                if name == "SHA256SUMS.json":
                    continue
                fpath = export_root / rel_dir / name
                if not fpath.is_file():
                    errors.append(f"missing preregistered file: {rel_dir / name}")
                    continue
                actual = sha256_file(fpath)
                if actual != expected:
                    errors.append(
                        f"preregistered digest mismatch {rel_dir / name}: "
                        f"{actual[:16]}… != {expected[:16]}…"
                    )

    sealed = export_root / "sealed"
    if sealed.is_dir():
        for manifest_path in sealed.rglob("manifest.json"):
            doc = _read_json(manifest_path)
            cohort_dir = manifest_path.parent
            rel_cohort = cohort_dir.relative_to(export_root)
            for entry in doc.get("receipts") or []:
                rel = str(entry.get("path") or "")
                expected = str(entry.get("sha256") or "")
                rpath = export_root / rel_cohort / rel
                if not rpath.is_file():
                    errors.append(f"missing sealed receipt: {rel_cohort / rel}")
                    continue
                actual = sha256_file(rpath)
                if actual != expected:
                    errors.append(
                        f"sealed receipt digest mismatch {rel_cohort / rel}: "
                        f"{actual[:16]}… != {expected[:16]}…"
                    )
    return errors


def verify_reseal_mapping(export_root: Path) -> list[str]:
    mapping_path = export_root / "anon" / "RESEAL_MAPPING.json"
    if not mapping_path.is_file():
        return [f"missing {mapping_path.relative_to(export_root)}"]
    mapping = _read_json(mapping_path)
    errors: list[str] = []
    for entry in mapping.get("files") or []:
        rel = str(entry.get("path") or "")
        expected = str(entry.get("new_sha256") or "")
        if not rel or not expected or expected.startswith("("):
            continue
        fpath = export_root / rel
        if not fpath.is_file():
            errors.append(f"reseal mapping lists missing file: {rel}")
            continue
        actual = sha256_file(fpath)
        if actual != expected:
            errors.append(
                f"reseal mapping digest mismatch {rel}: "
                f"{actual[:16]}… != {expected[:16]}…"
            )
    pool = str(mapping.get("calibration_pool_bytes_sha256_export") or "")
    if pool and pool.startswith("("):
        errors.append("calibration_pool_bytes_sha256_export not pinned")
    return errors


def verify(export_root: Path) -> list[str]:
    export_root = export_root.resolve()
    errors: list[str] = []
    errors.extend(verify_preregistered_and_sealed(export_root))
    errors.extend(verify_reseal_mapping(export_root))
    return errors


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("export_root", type=Path)
    args = parser.parse_args(argv)
    errors = verify(args.export_root)
    if errors:
        print("export bundle verification failed:", file=sys.stderr)
        for err in errors:
            print(f"  {err}", file=sys.stderr)
        return 1
    print(f"export bundle ok: {args.export_root.resolve()}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())