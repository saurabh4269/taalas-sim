#!/usr/bin/env python3
"""Publish 23 bound matched_v2_accepted cells; relocate unbound to provisional_unbound/."""

from __future__ import annotations

import json
import os
import shutil
import sys
from pathlib import Path

REPO = Path("/agent/repos/taalas-sim")
OUT_ROOT = REPO / "results/matched_v2/core/init_p/bound_accepted"
FAIL_ARCHIVE = OUT_ROOT / "archived_failures"
sys.path.insert(0, str(REPO))
from eval.matched_v2.prospective.source_closure import validate_bound_core_receipt  # noqa: E402

CORE_PR16 = [(p, s) for p in (8, 32, 64) for s in (7, 13, 29)]
CORE_T16_P32 = [(32, s) for s in (7, 13, 29)]
WP08 = [(16, s) for s in (1, 2, 3, 5, 7, 11, 13, 17, 23, 29)]


def cell_dir(image: str, p: int, seed: int) -> Path:
    return OUT_ROOT / f"{image}_OP_init_p_P{p}__seed{seed}"


def attempt_path(image: str, p: int, seed: int, attempt_id: str) -> Path:
    return cell_dir(image, p, seed) / attempt_id


def receipt_in_attempt(attempt: Path) -> Path | None:
    pub = attempt / "receipt_publish"
    if not pub.is_dir():
        return None
    hits = sorted(pub.glob("p_storage_*.json"))
    return hits[0] if hits else None


def publish_dest(scope: str, image: str, p: int, seed: int) -> Path:
    if scope == "core_pr16":
        return REPO / f"results/matched_v2/core/init_p/matched_v2_accepted/P{p}/s{seed}/PR16"
    if scope == "core_t16_p32":
        return REPO / f"results/matched_v2/core/init_p/matched_v2_accepted/P{p}/s{seed}/T16"
    if scope == "wp08":
        return REPO / f"results/matched_v2/replication/P16/init_p/matched_v2_accepted/s{seed}/T16"
    return REPO / "results/matched_v2/intervention_runs/init_p/matched_v2_accepted/t16_p8_s7_rearranged_synthetic"


def relocate_unbound(dest_dir: Path) -> None:
    if not dest_dir.is_dir():
        return
    prov = dest_dir / "provisional_unbound"
    prov.mkdir(parents=True, exist_ok=True)
    for name in (
        "terminal_receipt.json",
        "p_storage_*.json",
        "status_summary.json",
        "cell_meta.json",
        "wp02_synthesis_manifest.json",
        "nextpnr.log",
        "nextpnr.time",
        "yosys.time",
    ):
        for src in dest_dir.glob(name):
            if src.is_file() and src.parent == dest_dir:
                tgt = prov / src.name
                if not tgt.exists():
                    shutil.move(str(src), str(tgt))


def copy_bundle(attempt: Path, dest_dir: Path, receipt: Path) -> None:
    dest_dir.mkdir(parents=True, exist_ok=True)
    relocate_unbound(dest_dir)
    for name in ("terminal_receipt.json", "status_summary.json", "cell_meta.json", "wp02_synthesis_manifest.json"):
        src = attempt / name
        if src.is_file():
            (dest_dir / name).write_text(src.read_text(errors="replace"))
    for name in ("yosys.time", "nextpnr.time", "nextpnr.log"):
        src = attempt / name
        if src.is_file():
            (dest_dir / name).write_text(src.read_text(errors="replace"))
    dest_receipt = dest_dir / receipt.name
    dest_receipt.write_text(receipt.read_text())
    term = json.loads((dest_dir / "terminal_receipt.json").read_text()) if (dest_dir / "terminal_receipt.json").is_file() else {}
    if not term:
        doc = json.loads(receipt.read_text())
        res = doc.get("resources") or {}
        term = {
            "schema": "matched_v2_accepted_terminal_v1",
            "scope": "bound",
            "terminal_status": "qualified",
            "receipt_path": str(dest_receipt),
            "nextpnr_fmax_mhz": res.get("routed_fmax_mhz"),
            "bound": True,
        }
        (dest_dir / "terminal_receipt.json").write_text(json.dumps(term, indent=2) + "\n")


def publish_core(image: str, p: int, seed: int, scope: str, attempt_id: str) -> dict:
    attempt = attempt_path(image, p, seed, attempt_id)
    row: dict = {"scope": scope, "image": image, "p": p, "seed": seed, "attempt_id": attempt_id}
    receipt = receipt_in_attempt(attempt)
    if not receipt:
        row["terminal_status"] = "no_receipt"
        FAIL_ARCHIVE.mkdir(parents=True, exist_ok=True)
        if attempt.is_dir():
            dest = FAIL_ARCHIVE / f"{scope}_P{p}_s{seed}"
            if dest.exists():
                shutil.rmtree(dest)
            shutil.copytree(attempt, dest, ignore_dangling_symlinks=True)
        summary_path = OUT_ROOT / "intervention_t16_p8_s7" / attempt_id / "bound_cell_summary.json"
        if summary_path.is_file():
            row.update(json.loads(summary_path.read_text()))
        return row
    doc = json.loads(receipt.read_text())
    issues = validate_bound_core_receipt(doc)
    row["validate_bound"] = issues
    if issues:
        row["terminal_status"] = "validate_failed"
        return row
    dest = publish_dest(scope, image, p, seed)
    copy_bundle(attempt, dest, receipt)
    post = validate_bound_core_receipt(json.loads((dest / receipt.name).read_text()))
    row["terminal_status"] = "qualified_bound" if not post else "canonical_validate_failed"
    row["canonical"] = str(dest / receipt.name)
    row["slice_lutx"] = (doc.get("resources") or {}).get("slice_lutx")
    row["routed_fmax_mhz"] = (doc.get("resources") or {}).get("routed_fmax_mhz")
    return row


def hold_intervention_publish(dest_dir: Path) -> None:
    """Move prior bound WP09 publish to provisional_unbound/ while rerun is held."""
    dest_dir.mkdir(parents=True, exist_ok=True)
    prov = dest_dir / "provisional_unbound"
    prov.mkdir(parents=True, exist_ok=True)
    for src in dest_dir.glob("p_storage_*bound_mva_intervention*.json"):
        if src.is_file() and src.parent == dest_dir:
            tgt = prov / src.name
            if not tgt.exists():
                shutil.move(str(src), str(tgt))
    hold = dest_dir / "WP09_HELD.json"
    hold.write_text(
        json.dumps(
            {
                "status": "held",
                "reason": "WP09 intervention bound rerun paused; compare word_digest vs T16 P8 s7 control",
                "control_word_digest": "ef7aab84398b27c256b30c1f6df26b83a6f0c49fb5f4dd572967f01303167734",
            },
            indent=2,
        )
        + "\n"
    )


def publish_intervention() -> dict:
    attempt_id = "bound_mva_intervention_p8_s7"
    root = OUT_ROOT / "intervention_t16_p8_s7" / attempt_id
    attempt = root / "attempt"
    summary_path = root / "bound_cell_summary.json"
    row: dict = {"scope": "intervention", "attempt_id": attempt_id}
    if summary_path.is_file():
        row.update(json.loads(summary_path.read_text()))
    receipt = receipt_in_attempt(attempt)
    if not receipt:
        row["terminal_status"] = "no_receipt"
        return row
    doc = json.loads(receipt.read_text())
    issues = validate_bound_core_receipt(doc)
    row["validate_bound"] = issues
    if issues:
        row["terminal_status"] = "validate_failed"
        return row
    dest = publish_dest("intervention", "T16", 8, 7)
    dest.mkdir(parents=True, exist_ok=True)
    relocate_unbound(dest)
    (dest / receipt.name).write_text(receipt.read_text())
    (dest / "terminal_receipt.json").write_text(
        json.dumps(
            {
                "schema": "matched_v2_accepted_terminal_v1",
                "scope": "intervention",
                "terminal_status": "qualified",
                "receipt_path": str(dest / receipt.name),
                "bound": True,
            },
            indent=2,
        )
        + "\n"
    )
    row["terminal_status"] = "qualified_bound"
    row["canonical"] = str(dest / receipt.name)
    return row


def main() -> int:
    rows: list[dict] = []
    for p, s in CORE_PR16:
        rows.append(publish_core("PR16", p, s, "core_pr16", f"bound_mva_PR16_P{p}_s{s}"))
    for p, s in CORE_T16_P32:
        rows.append(publish_core("T16", p, s, "core_t16_p32", f"bound_mva_T16_P{p}_s{s}"))
    for p, s in WP08:
        rows.append(publish_core("T16", p, s, "wp08", f"bound_mva_wp08_P16_s{s}"))
    hold_wp09 = os.environ.get("HOLD_WP09", "0") == "1"  # set HOLD_WP09=1 to skip WP09 publish
    if hold_wp09:
        dest = publish_dest("intervention", "T16", 8, 7)
        hold_intervention_publish(dest)
        rows.append(
            {
                "scope": "intervention",
                "attempt_id": "bound_mva_intervention_p8_s7",
                "terminal_status": "held_wp09",
                "note": "bound rerun paused; canonical under provisional_unbound/ if present",
            }
        )
    else:
        rows.append(publish_intervention())
    qualified = sum(1 for r in rows if r.get("terminal_status") == "qualified_bound")
    summary = {
        "label": "matched_v2_accepted_bound",
        "cell_count": len(rows),
        "qualified_bound": qualified,
        "wp09_held": hold_wp09,
        "cells": rows,
    }
    OUT_ROOT.mkdir(parents=True, exist_ok=True)
    (OUT_ROOT / "bound_accepted_summary.json").write_text(json.dumps(summary, indent=2) + "\n")
    print(f"qualified {qualified}/{len(rows)}")
    if hold_wp09:
        return 0 if qualified == len(rows) - 1 else 1
    return 0 if qualified == len(rows) else 1


if __name__ == "__main__":
    raise SystemExit(main())