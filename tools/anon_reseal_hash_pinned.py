#!/usr/bin/env python3
"""Re-seal hash-pinned export files: scrub identity, refresh manifests and SHA256 pins."""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from collections.abc import Iterable
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from tools.anon_hash_pinned_paths import (  # noqa: E402
    collect_hash_pinned_relpaths,
    sha256_file,
)
from tools.anon_reseal_substitutions import (  # noqa: E402
    SubstitutionRecord,
    apply_file_bytes,
    substitution_catalog,
)

# Cohort roots that carry sealed-receipt-manifest-v1 (per-seed or combined).
SEALED_MANIFEST_ROOTS: tuple[tuple[Path, bool], ...] = (
    (Path("sealed/prospective_v1/seed7"), False),
    (Path("sealed/prospective_v1/seed13"), False),
    (Path("sealed/prospective_v1/seed29"), False),
    (Path("sealed/t32_clean_v1"), True),
    (Path("sealed/t32_clean_v1/seed7"), False),
    (Path("sealed/t32_clean_v1/seed13"), False),
    (Path("sealed/t32_clean_v1/seed29"), False),
)

PREREG_SHA256SUMS_GLOBS = ("paper/track_c/preregistered/**/SHA256SUMS.json",)


def _records_to_json(records: list[SubstitutionRecord]) -> list[dict[str, object]]:
    out: list[dict[str, object]] = []
    for rec in records:
        out.append({"old": rec.old, "new": rec.new, "count": rec.count})
    return out


def _bundle_sha256_doc(doc: dict) -> str:
    payload = {k: v for k, v in doc.items() if k != "bundle_sha256"}
    return hashlib.sha256(
        json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    ).hexdigest()


def _refresh_bundle_sha256_fields(path: Path) -> bool:
    if path.suffix != ".json" or not path.is_file():
        return False
    try:
        doc = json.loads(path.read_text())
    except (json.JSONDecodeError, OSError):
        return False
    if not isinstance(doc, dict) or "bundle_sha256" not in doc:
        return False
    new_digest = _bundle_sha256_doc(doc)
    if doc.get("bundle_sha256") == new_digest:
        return False
    doc["bundle_sha256"] = new_digest
    path.write_text(json.dumps(doc, indent=2) + "\n")
    return True


def _write_sha256sums(prereg_dir: Path, names: Iterable[str]) -> None:
    from eval.track_c.prospective_v1 import sha256_file as _sha256_file

    rel_hashes: dict[str, str] = {}
    for name in names:
        rel_hashes[name] = _sha256_file(prereg_dir / name)
    sums_path = prereg_dir / "SHA256SUMS.json"
    doc = {
        "algorithm": "sha256",
        "files": dict(rel_hashes),
        "prospective_bundle_sha256": hashlib.sha256(
            json.dumps(rel_hashes, sort_keys=True, separators=(",", ":")).encode(
                "utf-8"
            )
        ).hexdigest(),
    }
    sums_path.write_text(json.dumps(doc, indent=2) + "\n")
    rel_hashes["SHA256SUMS.json"] = _sha256_file(sums_path)


def _regenerate_sealed_manifest(export_root: Path, rel_cohort: Path, *, combine: bool) -> None:
    from fpga.p_storage.write_sealed_manifest import build_manifest, write_manifest

    cohort_dir = export_root / rel_cohort
    if not cohort_dir.is_dir():
        return
    old = json.loads((cohort_dir / "manifest.json").read_text())
    attempt = str(old.get("cohort") or rel_cohort.name)
    image_id = str(old.get("image_id") or "UNKNOWN")
    prereg_sha = old.get("preregistered_manifest_sha256")
    prereg_sha_str = str(prereg_sha) if prereg_sha else None
    note = old.get("note")
    doc = build_manifest(
        cohort_dir,
        attempt=attempt,
        image_id=image_id,
        combine_subseeds=combine,
        manifest_note=str(note) if note else None,
        preregistered_manifest_sha256=prereg_sha_str,
    )
    write_manifest(cohort_dir, doc)


def reseal_export(export_root: Path) -> dict[str, object]:
    export_root = export_root.resolve()
    pinned = sorted(collect_hash_pinned_relpaths(export_root))
    TEXT_SUFFIXES = {".json", ".md", ".txt", ".py", ".sh", ".yml", ".yaml", ".tex", ".bib", ".bbl"}
    SKIP_RESEAL_REL = frozenset(
        {
            "tools/scan_anon_leaks.py",
            "tools/scan_anon_export_strict.py",
            "tools/check_track_c_anon_pdf.sh",
            "tools/anon_scan_allowlist.txt",
            "anon/RESEAL_MAPPING.json",
        }
    )
    tree_files: set[str] = set(pinned)
    for p in export_root.rglob("*"):
        if not p.is_file():
            continue
        rel = p.relative_to(export_root).as_posix()
        if rel in SKIP_RESEAL_REL:
            continue
        if p.name == "Makefile" or p.suffix.lower() in TEXT_SUFFIXES:
            tree_files.add(rel)
    targets = sorted(tree_files)

    file_entries: list[dict[str, object]] = []
    changed_count = 0
    for rel in targets:
        path = export_root / rel
        if not path.is_file():
            continue
        raw = path.read_bytes()
        old_sha = sha256_file(path)
        new_bytes, subs = apply_file_bytes(raw)
        changed = new_bytes != raw
        if changed:
            path.write_bytes(new_bytes)
            changed_count += 1
        new_sha = sha256_file(path)
        if subs or old_sha != new_sha:
            file_entries.append(
                {
                    "path": rel,
                    "old_sha256": old_sha,
                    "new_sha256": new_sha,
                    "changed": changed,
                    "substitutions": _records_to_json(subs),
                }
            )

    # bundle_sha256 fields inside preregistered JSON payloads
    prereg_root = export_root / "paper" / "track_c" / "preregistered"
    if prereg_root.is_dir():
        for jpath in prereg_root.rglob("*.json"):
            if jpath.name == "SHA256SUMS.json":
                continue
            if _refresh_bundle_sha256_fields(jpath):
                rel = jpath.relative_to(export_root).as_posix()
                file_entries.append(
                    {
                        "path": rel,
                        "old_sha256": "(bundle_sha256 field refreshed)",
                        "new_sha256": sha256_file(jpath),
                        "changed": True,
                        "substitutions": [],
                    }
                )

    # Refresh SHA256SUMS for each preregistered bundle
    prospective_bundle_export: str | None = None
    if prereg_root.is_dir():
        for sums_path in prereg_root.rglob("SHA256SUMS.json"):
            bundle_dir = sums_path.parent
            old_sums = json.loads(sums_path.read_text())
            names = [n for n in (old_sums.get("files") or {}) if n != "SHA256SUMS.json"]
            _write_sha256sums(bundle_dir, names)
            new_sums = json.loads(sums_path.read_text())
            prospective_bundle_export = str(new_sums.get("prospective_bundle_sha256") or "")

    # Regenerate sealed cohort manifests (receipt digests may have changed).
    for rel_cohort, combine in SEALED_MANIFEST_ROOTS:
        if not (export_root / rel_cohort / "manifest.json").is_file():
            continue
        _regenerate_sealed_manifest(export_root, rel_cohort, combine=combine)

    # Calibration pool hash after reseal (export snapshot + top-level results if present).
    pool_hash_export: str | None = None
    from tools.compute_fit_anchor_pool_hash import pool_bytes_sha256

    snap_glob = list(export_root.glob("anon_snapshots/t32_fit_anchor_*/"))
    for snap in snap_glob:
        if (snap / "results").is_dir():
            _, pool_hash_export = pool_bytes_sha256(snap, pythonpath=export_root)
            break

    t32_pins: dict[str, object] = {}
    if snap_glob and pool_hash_export:
        import subprocess

        pins_script = ROOT / "tools" / "compute_export_t32_replay_pins.py"
        try:
            env = {
                **dict(__import__("os").environ),
                "ANON_EXPORT_CALIBRATION_POOL_SHA256": pool_hash_export,
            }
            out = subprocess.check_output(
                [sys.executable, str(pins_script), str(export_root)],
                text=True,
                env=env,
            )
            t32_pins = json.loads(out)
        except (subprocess.CalledProcessError, json.JSONDecodeError) as exc:
            print(f"warning: export T32 replay pins unavailable: {exc}", file=sys.stderr)
            t32_pins = {}

    mapping = {
        "schema_version": "anon-reseal-mapping-v1",
        "created_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "substitution_rules": substitution_catalog(),
        "prospective_bundle_sha256_original": (
            "ecb0b0c2a186140239bbf895648177d86b97c4c1c95d2a1f9d5d634dfffe3744"
        ),
        "prospective_bundle_sha256_export": prospective_bundle_export,
        "calibration_pool_bytes_sha256_original": (
            "c3e7ef55e2d15013fe92b2b78b5b60856d0349bcec6137eb841cfe68df23b3e4"
        ),
        "calibration_pool_bytes_sha256_export": pool_hash_export,
        **t32_pins,
        "files_resealed": changed_count,
        "files": file_entries,
    }
    anon_dir = export_root / "anon"
    anon_dir.mkdir(parents=True, exist_ok=True)
    (anon_dir / "RESEAL_MAPPING.json").write_text(
        json.dumps(mapping, indent=2) + "\n"
    )
    return mapping


def main() -> int:
    ap = argparse.ArgumentParser(description="Re-seal hash-pinned paths in anonymised export")
    ap.add_argument("export_root", type=Path)
    args = ap.parse_args()
    if not args.export_root.is_dir():
        print(f"not a directory: {args.export_root}", file=sys.stderr)
        return 2
    mapping = reseal_export(args.export_root)
    print(
        f"reseal ok: {mapping['files_resealed']} file(s) changed, "
        f"prospective_bundle={str(mapping.get('prospective_bundle_sha256_export') or '')[:16]}…"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())