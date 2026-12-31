#!/usr/bin/env python3
"""Hash-pinned export paths that must not be scrubbed (byte identity is evidence)."""

from __future__ import annotations

import hashlib
import json
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

# Entire trees: manifests, receipts, preregistered bytes, fit-anchor archive.
NO_SCRUB_PREFIXES: tuple[str, ...] = (
    "sealed/",
    "paper/track_c/preregistered/",
    "anon_snapshots/",
)


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def _read_json(path: Path) -> dict:
    return json.loads(path.read_text())


def _manifest_receipt_relpaths(manifest_path: Path, export_root: Path) -> set[str]:
    """Paths relative to export_root listed in a sealed-receipt-manifest-v1."""
    out: set[str] = set()
    cohort_dir = manifest_path.parent
    rel_cohort = cohort_dir.relative_to(export_root).as_posix()
    doc = _read_json(manifest_path)
    for entry in doc.get("receipts") or []:
        rel = str(entry.get("path") or "").strip()
        if not rel:
            continue
        pinned = f"{rel_cohort}/{rel}".replace("//", "/")
        out.add(pinned)
        expected = str(entry.get("sha256") or "")
        if expected:
            out.add(pinned)  # key is path; digest checked separately
        base = Path(rel).name
        results_pin = f"results/{base}"
        if (export_root / results_pin).is_file():
            out.add(results_pin)
    pin_file = f"{rel_cohort}/manifest.sha256"
    if (export_root / pin_file).is_file():
        out.add(pin_file)
    out.add(cohort_dir.relative_to(export_root).as_posix() + "/manifest.json")
    for extra in (
        "preregistered_manifest.sha256",
        "prospective_preregistered_manifest.sha256",
    ):
        p = cohort_dir / extra
        if p.is_file():
            out.add(f"{rel_cohort}/{extra}")
    return out


def _sha256sums_relpaths(export_root: Path) -> set[str]:
    out: set[str] = set()
    prereg_root = export_root / "paper" / "track_c" / "preregistered"
    if not prereg_root.is_dir():
        return out
    for sums_path in prereg_root.rglob("SHA256SUMS.json"):
        rel_dir = sums_path.parent.relative_to(export_root).as_posix()
        out.add(f"{rel_dir}/SHA256SUMS.json")
        doc = _read_json(sums_path)
        for name in (doc.get("files") or {}):
            out.add(f"{rel_dir}/{name}")
    return out


def calibration_pool_relpaths(export_root: Path) -> set[str]:
    """Same receipt files as load_multi_image_calibration_pool (frozen pool bytes)."""
    results_dir = export_root / "results"
    if not results_dir.is_dir():
        return set()
    script = """
import json
from pathlib import Path
from eval.track_c.analysis import load_multi_image_calibration_pool
results = Path(%r)
cal = load_multi_image_calibration_pool(
    results, enforce_frozen_production_pool=False
)
print(json.dumps([Path(r['_path']).name for r in cal]))
""" % (
        str(results_dir),
    )
    env = {**os.environ, "PYTHONPATH": str(export_root)}
    out = subprocess.check_output(
        [sys.executable, "-c", script],
        cwd=export_root,
        env=env,
        text=True,
    )
    names = json.loads(out.strip())
    return {f"results/{n}" for n in names if (export_root / "results" / n).is_file()}


def collect_hash_pinned_relpaths(export_root: Path) -> frozenset[str]:
    export_root = export_root.resolve()
    pinned: set[str] = set()
    # Prefix trees are skipped in should_scrub via NO_SCRUB_PREFIXES; still list pool members under results/.
    sealed = export_root / "sealed"
    if sealed.is_dir():
        for manifest_path in sealed.rglob("manifest.json"):
            pinned |= _manifest_receipt_relpaths(manifest_path, export_root)
    pinned |= _sha256sums_relpaths(export_root)
    pinned |= calibration_pool_relpaths(export_root)
    return frozenset(pinned)


def verify_manifest_pinned_digests(export_root: Path) -> list[str]:
    """Return list of error messages; empty if every pinned file matches its manifest digest."""
    export_root = export_root.resolve()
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
                        f"preregistered SHA256SUMS mismatch {rel_dir / name}: "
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


def should_skip_scrub(rel_posix: str, export_root: Path, pinned: frozenset[str] | None = None) -> bool:
    rel_posix = rel_posix.replace("\\", "/")
    if any(rel_posix.startswith(p) for p in NO_SCRUB_PREFIXES):
        return True
    if pinned is None:
        pinned = collect_hash_pinned_relpaths(export_root)
    return rel_posix in pinned