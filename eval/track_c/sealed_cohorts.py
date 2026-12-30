#!/usr/bin/env python3
"""Preregistered sealed cohort manifests (predictions frozen before receipts)."""

from __future__ import annotations

import hashlib
import json
from pathlib import Path
from typing import Any

from fpga.p_storage.memory import T32_N, image_n_trits

ROOT = Path(__file__).resolve().parents[2]
SEALED_DIR = ROOT / "sealed"
T32_SEALED_ROOT = SEALED_DIR / "t32_clean_v1"
COMMITTED_T32_FREEZE = (
    ROOT / "paper" / "track_c" / "preregistered" / "tournament_predictions_t32_sealed.json"
)
# Withdrawn ephemeral PR #99 pipeline hash (not reproducible); do not use for scoring.
WITHDRAWN_EPHEMERAL_T32_BUNDLE_SHA256 = (
    "9ad4d4f64e511ef3e177a695d0bf1d88635d8d2d329a7f389387cef48b17c574"
)
CANONICAL_T32_BUNDLE_SHA256 = (
    "80d22d516a57d95e4ff9a429b58eb58c54e4d6639679ad05bced3f453970ef9e"
)
T32_FIT_ANCHOR_GIT = "ce734aab4c63e5a3ad3ce082165f3102014457c2"
# Back-compat alias (path dirname is historical).
PREREGISTERED_T32_FREEZE = COMMITTED_T32_FREEZE
ADR099_PAPER_T32_BUNDLE_SHA256 = WITHDRAWN_EPHEMERAL_T32_BUNDLE_SHA256


def load_sealed_manifest(name: str) -> dict[str, Any]:
    path = SEALED_DIR / f"{name}.json"
    if not path.is_file():
        raise FileNotFoundError(path)
    return json.loads(path.read_text())


def t32_clean_v1_workloads() -> list[tuple[str, int, int]]:
    doc = load_sealed_manifest("t32_clean_v1")
    image = str(doc["image_id"])
    n_trits = int(doc.get("n_trits") or image_n_trits(image))
    widths = tuple(int(p) for p in doc["widths_p"])
    return [(image, p, n_trits) for p in widths]


def compute_freeze_bundle_sha256(doc: dict[str, Any]) -> str:
    payload = {k: v for k, v in doc.items() if k != "bundle_sha256"}
    return hashlib.sha256(
        json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    ).hexdigest()


def verify_t32_freeze_bundle(doc: dict[str, Any]) -> None:
    claimed = str(doc.get("bundle_sha256") or "")
    if not claimed:
        raise ValueError("t32 freeze document missing bundle_sha256")
    actual = compute_freeze_bundle_sha256(doc)
    if actual != claimed:
        raise ValueError(f"bundle_sha256 mismatch: claimed {claimed[:16]}… actual {actual[:16]}…")


def load_committed_t32_freeze(
    path: Path | None = None,
) -> tuple[dict[str, Any], dict[tuple[str, int, str], dict[str, Any]]]:
    p = path or COMMITTED_T32_FREEZE
    if not p.is_file():
        raise FileNotFoundError(
            f"missing committed T32 freeze at {p}; run verify_t32_freeze_replay.py"
        )
    doc = json.loads(p.read_text())
    verify_t32_freeze_bundle(doc)
    frozen: dict[tuple[str, int, str], dict[str, Any]] = {}
    for row in doc.get("predictions") or []:
        key = (
            str(row.get("image_id") or ""),
            int(row.get("read_parallelism_p") or 0),
            str(row.get("storage_style") or "").lower(),
        )
        frozen[key] = row
    return doc, frozen


load_preregistered_t32_freeze = load_committed_t32_freeze


def first_git_commit_touching(path: str) -> str | None:
    import subprocess

    try:
        out = subprocess.check_output(
            ["git", "log", "--reverse", "--format=%H", "--", path],
            cwd=ROOT,
            stderr=subprocess.DEVNULL,
            text=True,
        ).strip()
    except (subprocess.CalledProcessError, OSError):
        return None
    if not out:
        return None
    return out.splitlines()[0].strip()