"""Launcher/publisher gate: ledger hash vs canonical receipt path."""

from __future__ import annotations

from pathlib import Path

from eval.matched_v2.prospective_v2.constants import ROOT, RUNS_ROOT, STYLE_TO_FAMILY
from eval.matched_v2.prospective_v2.hash_ledger import cell_key, load_ledger, sha256_file

FAMILY_TO_STYLE = {v: k for k, v in STYLE_TO_FAMILY.items()}


def canonical_receipt_path(
    *, image_id: str, family: str, p: int, seed: int, runs_root: Path = RUNS_ROOT
) -> Path:
    style = FAMILY_TO_STYLE[family]
    return (
        runs_root
        / image_id
        / f"P{p}"
        / f"s{seed}"
        / f"p_storage_P{p}_{style}_s{seed}_prospective_multi_image_v2.json"
    )


def ledger_row_for_key(key: str) -> dict | None:
    for row in load_ledger().get("entries", []):
        if row.get("cell_key") == key:
            return row
    return None


def dispatch_action(
    *,
    image_id: str,
    family: str,
    p: int,
    seed: int,
    runs_root: Path = RUNS_ROOT,
) -> str:
    """Return skip | run | refuse_ledger_mismatch."""
    style = FAMILY_TO_STYLE[family]
    key = cell_key(image_id=image_id, p=p, seed=seed, style=style)
    published = canonical_receipt_path(
        image_id=image_id, family=family, p=p, seed=seed, runs_root=runs_root
    )
    row = ledger_row_for_key(key)
    if row is None:
        if not published.is_file():
            return "run"
        return "skip_published_no_ledger"
    if not published.is_file():
        return "skip"
    on_disk = sha256_file(published)
    if on_disk == row.get("receipt_sha256"):
        return "skip"
    return "refuse_ledger_mismatch"


def main() -> int:
    import argparse
    import sys

    ap = argparse.ArgumentParser()
    ap.add_argument("--image-id", required=True)
    ap.add_argument("--family", required=True)
    ap.add_argument("--p", type=int, required=True)
    ap.add_argument("--seed", type=int, default=7)
    args = ap.parse_args()
    action = dispatch_action(
        image_id=args.image_id,
        family=args.family,
        p=args.p,
        seed=args.seed,
    )
    print(action)
    if action == "refuse_ledger_mismatch":
        return 3
    return 0


if __name__ == "__main__":
    raise SystemExit(main())