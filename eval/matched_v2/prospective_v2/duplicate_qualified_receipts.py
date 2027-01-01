"""Detect archive-branch receipt hash collisions / duplicate qualified publishes per cell."""

from __future__ import annotations

import hashlib
import json
import re
import subprocess
from pathlib import Path
from typing import Any

from eval.matched_v2.prospective_v2.constants import ROOT
from eval.matched_v2.prospective_v2.hash_ledger import load_ledger
from eval.matched_v2.prospective_v2.receipt_io import packed_triplet

RECEIPT_RE = re.compile(
    r"results/matched_v2/prospective_v2/runs/"
    r"(?P<img>MI2_[^/]+)/P(?P<p>\d+)/s(?P<seed>\d+)/"
    r"p_storage_P\d+_(?P<style>.+)_s\d+_prospective_multi_image_v2\.json$"
)


def _cell_key_from_receipt_path(path: str) -> str | None:
    m = RECEIPT_RE.match(path)
    if not m:
        return None
    return f"{m.group('img')}/P{m.group('p')}/s{m.group('seed')}/{m.group('style')}"


def _metrics(doc: dict[str, Any]) -> dict[str, Any]:
    res = doc.get("resources") or {}
    rb = res.get("routed_physical_bels") or {}
    trip = packed_triplet(doc)
    return {
        "terminal_status": doc.get("terminal_status"),
        "route_completed": doc.get("route_completed"),
        "wire_overuse": res.get("wire_overuse", rb.get("wire_overuse")),
        "packed_triplet": trip,
        "routed_fmax_mhz": res.get("routed_fmax_mhz"),
        "attempt_id": doc.get("attempt_id"),
        "created_at_utc": doc.get("created_at_utc"),
    }


def scan_archive_duplicate_qualified(
    *,
    archive_ref: str = "origin/cursor/prospective-v2-receipt-archive",
) -> list[dict[str, Any]]:
    log = subprocess.check_output(
        [
            "git",
            "log",
            "--format=%H",
            archive_ref,
            "--",
            "results/matched_v2/prospective_v2/runs/",
        ],
        cwd=ROOT,
        text=True,
    ).splitlines()
    seen: dict[str, dict[str, dict[str, Any]]] = {}
    for commit in log:
        if not commit:
            continue
        try:
            files = subprocess.check_output(
                ["git", "diff-tree", "--no-commit-id", "--name-only", "-r", commit],
                cwd=ROOT,
                text=True,
            ).splitlines()
        except subprocess.CalledProcessError:
            continue
        for rel in files:
            ck = _cell_key_from_receipt_path(rel)
            if not ck:
                continue
            try:
                blob = subprocess.check_output(
                    ["git", "show", f"{commit}:{rel}"],
                    cwd=ROOT,
                    text=True,
                )
            except subprocess.CalledProcessError:
                continue
            sha = hashlib.sha256(blob.encode()).hexdigest()
            doc = json.loads(blob)
            if doc.get("terminal_status") != "qualified":
                continue
            bucket = seen.setdefault(ck, {})
            if sha not in bucket:
                bucket[sha] = {
                    "receipt_sha256": sha,
                    "git_commits": [commit],
                    "receipt_path": rel,
                    "metrics": _metrics(doc),
                }
            else:
                bucket[sha]["git_commits"].append(commit)

    ledger = {e["cell_key"]: e for e in load_ledger().get("entries", [])}
    report: list[dict[str, Any]] = []
    for ck, hashes in sorted(seen.items()):
        if len(hashes) < 2:
            continue
        canonical_sha = ledger.get(ck, {}).get("receipt_sha256")
        variants = list(hashes.values())
        def route_fingerprint(m: dict[str, Any]) -> str:
            return json.dumps(
                {
                    "packed_triplet": m.get("packed_triplet"),
                    "wire_overuse": m.get("wire_overuse"),
                    "routed_fmax_mhz": m.get("routed_fmax_mhz"),
                    "route_completed": m.get("route_completed"),
                },
                sort_keys=True,
            )

        route_sets = {route_fingerprint(v["metrics"]) for v in variants}
        report.append(
            {
                "cell_key": ck,
                "canonical_receipt_sha256": canonical_sha,
                "variant_count": len(variants),
                "receipt_sha256s": sorted(hashes.keys()),
                "route_metrics_materially_differ": len(route_sets) > 1,
                "variants": variants,
            }
        )
    return report


def main() -> int:
    import argparse
    import sys

    ap = argparse.ArgumentParser()
    ap.add_argument(
        "--out",
        type=Path,
        default=ROOT
        / "results/matched_v2/prospective_v2/seals/duplicate_qualified_archive_report.json",
    )
    args = ap.parse_args()
    report = scan_archive_duplicate_qualified()
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(
        json.dumps({"cells": report, "cell_count": len(report)}, indent=2) + "\n"
    )
    print(f"wrote {args.out} duplicate_cells={len(report)}", file=sys.stderr)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())