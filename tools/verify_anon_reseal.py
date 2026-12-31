#!/usr/bin/env python3
"""Verify export hash-pinned files match originals after deterministic reseal substitutions."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from tools.anon_hash_pinned_paths import sha256_file  # noqa: E402
from tools.anon_reseal_substitutions import apply_file_bytes  # noqa: E402


VERIFY_PREFIXES = (
    "sealed/",
    "results/",
    "paper/track_c/preregistered/",
)


def verify(original_root: Path, export_root: Path) -> list[str]:
    original_root = original_root.resolve()
    export_root = export_root.resolve()
    mapping_path = export_root / "anon" / "RESEAL_MAPPING.json"
    if not mapping_path.is_file():
        return [f"missing {mapping_path}"]
    mapping = json.loads(mapping_path.read_text())
    errors: list[str] = []
    for entry in mapping.get("files") or []:
        rel = str(entry.get("path") or "")
        if not rel or rel.startswith("anon/"):
            continue
        if not rel.startswith(VERIFY_PREFIXES):
            continue
        expected_new = str(entry.get("new_sha256") or "")
        if expected_new.startswith("("):
            continue
        export_path = export_root / rel
        if not export_path.is_file():
            errors.append(f"export missing file: {rel}")
            continue
        actual_new = sha256_file(export_path)
        if actual_new != expected_new:
            errors.append(
                f"export digest mismatch {rel}: file {actual_new[:16]}… "
                f"!= mapping {expected_new[:16]}…"
            )
        orig_path = original_root / rel
        if not orig_path.is_file():
            if rel.startswith("results/"):
                # Mirror of sealed receipt only in export (same basename).
                base = Path(rel).name
                candidates = sorted(original_root.glob(f"sealed/**/{base}"))
                if len(candidates) == 1:
                    orig_path = candidates[0]
                else:
                    continue
            else:
                errors.append(f"original missing file: {rel}")
                continue
        old_sha = sha256_file(orig_path)
        old_expected = str(entry.get("old_sha256") or "")
        if old_expected and not old_expected.startswith("(") and old_sha != old_expected:
            errors.append(
                f"original digest drift {rel}: current {old_sha[:16]}… "
                f"!= mapping record {old_expected[:16]}…"
            )
        transformed, _ = apply_file_bytes(orig_path.read_bytes())
        derived = sha256_file_from_bytes(transformed)
        if derived != actual_new:
            errors.append(
                f"substitution replay mismatch {rel}: derived {derived[:16]}… "
                f"!= export {actual_new[:16]}…"
            )
    return errors


def sha256_file_from_bytes(data: bytes) -> str:
    import hashlib

    return hashlib.sha256(data).hexdigest()


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument(
        "original_root",
        type=Path,
        nargs="?",
        default=ROOT,
        help="Repository with byte-identical sealed/results (default: repo root)",
    )
    ap.add_argument("export_root", type=Path, help="Anonymised export tree")
    args = ap.parse_args()
    errors = verify(args.original_root, args.export_root)
    if errors:
        print(f"verify_anon_reseal FAILED: {len(errors)} error(s)", file=sys.stderr)
        for line in errors[:40]:
            print(line, file=sys.stderr)
        return 1
    print(f"verify_anon_reseal ok: {args.export_root}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())