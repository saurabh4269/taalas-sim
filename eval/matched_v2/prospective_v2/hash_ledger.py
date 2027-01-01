"""Blinded hash-only ledger for gated prospective_multi_image_v2 target receipts."""

from __future__ import annotations

import fcntl
import hashlib
import json
from contextlib import contextmanager
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Iterator

from eval.matched_v2.prospective_v2.constants import COHORT, GATED_HASH_LEDGER_PATH, ROOT

LOCK_PATH = GATED_HASH_LEDGER_PATH.with_suffix(".lock")


def sha256_file(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def write_sha256_sidecar(path: Path) -> str:
    digest = sha256_file(path)
    path.with_suffix(path.suffix + ".sha256").write_text(digest + "\n")
    return digest


def cell_key(*, image_id: str, p: int, seed: int, style: str) -> str:
    return f"{image_id}/P{p}/s{seed}/{style}"


def _empty_ledger() -> dict[str, Any]:
    return {
        "cohort": COHORT,
        "purpose": (
            "Hash-only continuity ledger after each gated target publish "
            "(receipt + nextpnr.log sha256). No P&R metrics — blinded until 50/50."
        ),
        "entries": [],
        "corrections": [],
        "canonical_rule_doc": "docs/matched_v2/prospective_v2_canonical_gated_receipt.md",
    }


def load_ledger(path: Path = GATED_HASH_LEDGER_PATH) -> dict[str, Any]:
    if not path.is_file():
        return _empty_ledger()
    doc = json.loads(path.read_text())
    if doc.get("cohort") != COHORT:
        raise ValueError(f"unexpected cohort in {path}")
    return doc


@contextmanager
def ledger_lock(path: Path = GATED_HASH_LEDGER_PATH) -> Iterator[None]:
    LOCK_PATH.parent.mkdir(parents=True, exist_ok=True)
    with LOCK_PATH.open("w") as lock_f:
        fcntl.flock(lock_f.fileno(), fcntl.LOCK_EX)
        try:
            yield
        finally:
            fcntl.flock(lock_f.fileno(), fcntl.LOCK_UN)


def append_gated_hashes(
    *,
    image_id: str,
    p: int,
    seed: int,
    style: str,
    receipt_path: Path,
    nextpnr_log_path: Path,
    ledger_path: Path = GATED_HASH_LEDGER_PATH,
) -> tuple[bool, str]:
    """Append one entry. Returns (added_new, cell_key). Idempotent on same hashes."""
    key = cell_key(image_id=image_id, p=p, seed=seed, style=style)
    receipt_rel = str(receipt_path.resolve().relative_to(ROOT))
    log_rel = str(nextpnr_log_path.resolve().relative_to(ROOT))
    receipt_sha = sha256_file(receipt_path)
    log_sha = sha256_file(nextpnr_log_path)

    with ledger_lock(ledger_path):
        doc = load_ledger(ledger_path)
        entries = doc.setdefault("entries", [])
        for row in entries:
            if row.get("cell_key") == key:
                if (
                    row.get("receipt_sha256") == receipt_sha
                    and row.get("nextpnr_log_sha256") == log_sha
                ):
                    return False, key
                raise ValueError(
                    f"ledger cell_key {key} already recorded with different hashes"
                )
        entries.append(
            {
                "cell_key": key,
                "receipt_path": receipt_rel,
                "receipt_sha256": receipt_sha,
                "nextpnr_log_path": log_rel,
                "nextpnr_log_sha256": log_sha,
                "recorded_at_utc": datetime.now(timezone.utc).strftime(
                    "%Y-%m-%dT%H:%M:%SZ"
                ),
            }
        )
        entries.sort(key=lambda r: r["cell_key"])
        doc["entry_count"] = len(entries)
        ledger_path.parent.mkdir(parents=True, exist_ok=True)
        ledger_path.write_text(json.dumps(doc, indent=2) + "\n")
        write_sha256_sidecar(ledger_path)
    return True, key


def apply_ledger_correction(
    *,
    correction: dict[str, Any],
    updated_entry: dict[str, Any],
    ledger_path: Path = GATED_HASH_LEDGER_PATH,
) -> None:
    """Append correction row and replace matching entry (same cell_key)."""
    key = updated_entry["cell_key"]
    with ledger_lock(ledger_path):
        doc = load_ledger(ledger_path)
        corrections = doc.setdefault("corrections", [])
        corrections.append(correction)
        entries = doc.setdefault("entries", [])
        replaced = False
        for i, row in enumerate(entries):
            if row.get("cell_key") == key:
                entries[i] = updated_entry
                replaced = True
                break
        if not replaced:
            entries.append(updated_entry)
        entries.sort(key=lambda r: r["cell_key"])
        doc["entry_count"] = len(entries)
        ledger_path.write_text(json.dumps(doc, indent=2) + "\n")
        write_sha256_sidecar(ledger_path)


REROUTE_REASON_ARCHIVE_LOSS = (
    "receipt lost before archive existed, no metrics inspected"
)


def reroute_integrity_records(
    ledger_path: Path = GATED_HASH_LEDGER_PATH,
) -> list[dict[str, Any]]:
    """Active re-route disclosures only (append-only ledger; restores/supersedes win)."""
    doc = load_ledger(ledger_path)
    suppressed: set[str] = set()
    by_key: dict[str, dict[str, Any]] = {}
    for correction in doc.get("corrections", []):
        action = correction.get("action")
        if action == "supersede_reroute_disclosure":
            for ck in correction.get("cell_keys") or []:
                suppressed.add(str(ck))
        elif action == "restore_original_receipt":
            for cell in correction.get("cells") or []:
                ck = cell.get("cell_key")
                if ck:
                    suppressed.add(str(ck))
    for correction in doc.get("corrections", []):
        action = correction.get("action")
        if action == "reroute_disclosure":
            for cell in correction.get("cells") or []:
                ck = cell.get("cell_key")
                if not ck or str(ck) in suppressed:
                    continue
                by_key[str(ck)] = dict(cell)
        elif action == "retract_orphan_ledger_row":
            ck = correction.get("cell_key")
            if not ck or str(ck) in suppressed or str(ck) in by_key:
                continue
            by_key[str(ck)] = {
                "cell_key": ck,
                "prior_ledger_receipt_sha256": correction.get(
                    "prior_ledger_receipt_sha256"
                ),
                "prior_ledger_nextpnr_log_sha256": correction.get(
                    "prior_ledger_nextpnr_log_sha256"
                ),
                "reroute_reason": correction.get("reroute_reason")
                or correction.get("note"),
            }
    for cell in by_key.values():
        if not cell.get("reroute_reason"):
            cell["reroute_reason"] = REROUTE_REASON_ARCHIVE_LOSS
    return [by_key[k] for k in sorted(by_key)]


def audit_ledger_vs_disk(ledger_path: Path = GATED_HASH_LEDGER_PATH) -> list[dict[str, str]]:
    """Return mismatch rows (empty if all on-disk files match ledger)."""
    doc = load_ledger(ledger_path)
    bad: list[dict[str, str]] = []
    for row in doc.get("entries", []):
        rp = ROOT / row["receipt_path"]
        lp = ROOT / row["nextpnr_log_path"]
        rs = sha256_file(rp) if rp.is_file() else "MISSING"
        ls = sha256_file(lp) if lp.is_file() else "MISSING"
        if rs != row.get("receipt_sha256") or ls != row.get("nextpnr_log_sha256"):
            bad.append(
                {
                    "cell_key": row["cell_key"],
                    "ledger_receipt_sha256": row.get("receipt_sha256", ""),
                    "disk_receipt_sha256": rs,
                    "ledger_log_sha256": row.get("nextpnr_log_sha256", ""),
                    "disk_log_sha256": ls,
                }
            )
    return bad