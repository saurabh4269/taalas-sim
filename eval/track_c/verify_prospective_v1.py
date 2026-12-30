#!/usr/bin/env python3
"""CI gate: prospective_v1 artifacts match deterministic regeneration (phase 1)."""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DIR = ROOT / "paper" / "track_c" / "preregistered" / "prospective_v1"


def verify() -> dict[str, object]:
    from eval.track_c.prospective_v1 import (
        OUT_DIR,
        generate,
        sha256_file,
    )

    required = [
        "manifest.json",
        "predictions_production.json",
        "predictions_balanced_sensitivity.json",
        "mapper_choices.json",
        "SHA256SUMS.json",
    ]
    out = OUT_DIR
    for name in required:
        if not (out / name).is_file():
            raise SystemExit(f"missing prospective_v1 artifact: {out / name}")

    sums = json.loads((out / "SHA256SUMS.json").read_text())
    for name, expected in (sums.get("files") or {}).items():
        if name == "SHA256SUMS.json":
            continue
        actual = sha256_file(out / name)
        if actual != expected:
            raise SystemExit(f"SHA256 mismatch for {name}: {actual[:16]}… != {expected[:16]}…")

    manifest = json.loads((out / "manifest.json").read_text())
    if not manifest.get("untouched_verification", {}).get("untouched_ok"):
        raise SystemExit("manifest untouched_verification.untouched_ok is false")

    prod = json.loads((out / "predictions_production.json").read_text())
    from eval.track_c.sealed_cohorts import compute_freeze_bundle_sha256

    for doc, label in (
        (prod, "production"),
        (
            json.loads((out / "predictions_balanced_sensitivity.json").read_text()),
            "balanced",
        ),
        (json.loads((out / "mapper_choices.json").read_text()), "mapper"),
    ):
        actual = compute_freeze_bundle_sha256(doc)
        claimed = str(doc.get("bundle_sha256") or "")
        if actual != claimed:
            raise SystemExit(f"{label} bundle_sha256 mismatch")

    # Regenerate into a temp dir and compare production bundle (determinism).
    import tempfile

    regen_git_head: str | None = None
    with tempfile.TemporaryDirectory() as td:
        regen = generate(out_dir=Path(td))
        regen_git_head = str(regen.get("git_head") or "")
        regen_prod = json.loads((Path(td) / "predictions_production.json").read_text())
        if regen_prod["bundle_sha256"] != prod["bundle_sha256"]:
            raise SystemExit("production predictions not reproducible from current main")

    return {
        "status": "ok",
        "prospective_bundle_sha256": sums.get("prospective_bundle_sha256"),
        "production_bundle_sha256": prod.get("bundle_sha256"),
        "git_head_manifest": manifest.get("git_head"),
        "logical_trits_sha256": manifest.get("logical_trits_sha256"),
        "regen_git_head": regen_git_head,
    }


def main() -> None:
    print(json.dumps(verify(), indent=2))


if __name__ == "__main__":
    try:
        main()
    except SystemExit as exc:
        print(str(exc), file=sys.stderr)
        raise SystemExit(1) from exc