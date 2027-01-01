#!/usr/bin/env python3
"""Runner-only receipt integrity: run id, generator commit, self-digest."""

from __future__ import annotations

import hashlib
import json
import subprocess
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[2]
ATTESTATION_KEY = "runner_attestation"
SKIP_PATH_MARKERS = (
    "/invalid_wp09_original_rom/",
    "/invalid_pre_fingerprint_v2/",
    "/runner_tests/",
    "/provisional_unbound/",
)


def _canonical_body(doc: dict[str, Any]) -> bytes:
    body = {k: v for k, v in doc.items() if k != ATTESTATION_KEY}
    return json.dumps(body, sort_keys=True, separators=(",", ":")).encode("utf-8")


def receipt_body_sha256(doc: dict[str, Any]) -> str:
    return hashlib.sha256(_canonical_body(doc)).hexdigest()


def git_head(root: Path) -> str:
    try:
        out = subprocess.check_output(
            ["git", "-C", str(root), "rev-parse", "HEAD"],
            text=True,
        ).strip()
        return out
    except (subprocess.CalledProcessError, FileNotFoundError):
        return "unverified"


def stamp_runner_attestation(
    doc: dict[str, Any],
    *,
    run_id: str,
    generator_commit: str | None = None,
) -> dict[str, Any]:
    """Attach runner_attestation after receipt fields are final (before write)."""
    out = dict(doc)
    gen = generator_commit or git_head(ROOT)
    digest = receipt_body_sha256(out)
    out[ATTESTATION_KEY] = {
        "run_id": run_id,
        "generator_commit": gen,
        "receipt_body_sha256": digest,
    }
    return out


def verify_runner_attestation(doc: dict[str, Any]) -> list[str]:
    issues: list[str] = []
    block = doc.get(ATTESTATION_KEY)
    if not isinstance(block, dict):
        return ["missing runner_attestation (receipt not emitted by bound runner)"]
    run_id = block.get("run_id")
    gen = block.get("generator_commit")
    expect = block.get("receipt_body_sha256")
    if not run_id or not gen or not expect:
        issues.append("runner_attestation incomplete (run_id, generator_commit, receipt_body_sha256)")
        return issues
    actual = receipt_body_sha256(doc)
    if actual != expect:
        issues.append(
            f"receipt_body_sha256 mismatch (attestation {expect}, recomputed {actual})"
        )
    return issues


def should_attest_results_path(path: Path) -> bool:
    p = path.as_posix()
    if "/results/matched_v2/" not in p:
        return False
    if not path.name.startswith("p_storage_") or not path.suffix == ".json":
        return False
    return not any(m in p for m in SKIP_PATH_MARKERS)