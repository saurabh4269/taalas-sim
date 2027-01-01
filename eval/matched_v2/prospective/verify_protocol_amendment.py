#!/usr/bin/env python3
"""Verify frozen protocol amendment matches committed scorer bytes."""

from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
SEALS_DIR = ROOT / "results/matched_v2/prospective/seals"
DEFAULT_AMENDMENT = (
    SEALS_DIR / "geometry_reuse_corrected_v1_protocol_amendment_2027-01-01T051500Z.json"
)
DEFAULT_SIDECAR = DEFAULT_AMENDMENT.with_suffix(".sha256")


def effective_analysis_script_amendment() -> Path | None:
    """Newest frozen amendment that pins analysis_script_sha256."""
    candidates: list[tuple[str, Path]] = []
    for path in sorted(SEALS_DIR.glob("geometry_reuse_corrected_v1_protocol_amendment_*.json")):
        body = json.loads(path.read_text())
        if body.get("supersedes_field") == "analysis_script_sha256" and body.get("analysis_script"):
            candidates.append((str(body.get("created_at_utc", "")), path))
    if not candidates:
        return None
    candidates.sort(key=lambda x: x[0])
    return candidates[-1][1]


def sha256_file(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def load_expected_amendment_digest(sidecar: Path) -> str | None:
    if not sidecar.is_file():
        return None
    line = sidecar.read_text().strip().split()[0]
    return line.lower()


def verify_protocol_amendment(
    *,
    amendment_path: Path = DEFAULT_AMENDMENT,
    sidecar_path: Path = DEFAULT_SIDECAR,
) -> list[str]:
    issues: list[str] = []
    if not amendment_path.is_file():
        issues.append(f"missing amendment {amendment_path}")
        return issues
    body = json.loads(amendment_path.read_text())
    expected_sidecar = load_expected_amendment_digest(sidecar_path)
    actual_file = sha256_file(amendment_path)
    if expected_sidecar and actual_file != expected_sidecar:
        issues.append(
            f"amendment file sha256 {actual_file} != sidecar {expected_sidecar}"
        )
    effective = effective_analysis_script_amendment()
    pin = json.loads(effective.read_text()) if effective else body
    script_rel = pin.get("analysis_script")
    if not script_rel:
        issues.append("amendment missing analysis_script")
        return issues
    script_path = ROOT / str(script_rel)
    if not script_path.is_file():
        issues.append(f"analysis_script missing: {script_path}")
        return issues
    expected_script = pin.get("analysis_script_sha256")
    actual_script = sha256_file(script_path)
    if expected_script != actual_script:
        issues.append(
            f"analysis_script_sha256 expected {expected_script}, got {actual_script}"
        )
    prior = body.get("prior_value")
    sealed_protocol = ROOT / str(
        body.get("amends_protocol_path", "results/matched_v2/prospective/seals/geometry_reuse_corrected_v1_protocol.json")
    )
    if sealed_protocol.is_file():
        proto = json.loads(sealed_protocol.read_text())
        if proto.get("analysis_script_sha256") != prior:
            issues.append(
                "sealed protocol analysis_script_sha256 does not match amendment prior_value"
            )
    return issues


def main() -> int:
    issues = verify_protocol_amendment()
    for i in issues:
        print(i, file=sys.stderr)
    return 1 if issues else 0


if __name__ == "__main__":
    raise SystemExit(main())