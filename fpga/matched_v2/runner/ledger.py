#!/usr/bin/env python3
"""Mechanical campaign ledger: planned / dispatched / qualified / failed / invalid / pending."""

from __future__ import annotations

import json
from datetime import datetime, timezone
from enum import Enum
from pathlib import Path
from typing import Any

from fpga.matched_v2.runner.cell import STORAGE_FAMILIES, CellSpec

LEDGER_STATES = ("planned", "dispatched", "qualified", "failed", "invalid", "pending")


class LedgerState(str, Enum):
    PLANNED = "planned"
    DISPATCHED = "dispatched"
    QUALIFIED = "qualified"
    FAILED = "failed"
    INVALID = "invalid"
    PENDING = "pending"


def _utc_now() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


class Ledger:
    """Mutable ledger file updated after each cell attempt."""

    def __init__(self, path: Path):
        self.path = path
        self._doc: dict[str, Any] | None = None

    def load(self) -> dict[str, Any]:
        if self._doc is not None:
            return self._doc
        if self.path.is_file():
            self._doc = json.loads(self.path.read_text())
            return self._doc
        self._doc = {
            "schema_version": "matched-v2-ledger-v1",
            "campaign": "matched_v2_core",
            "updated_at_utc": _utc_now(),
            "counts_by_state": {s: 0 for s in LEDGER_STATES},
            "by_family_width": {},
            "cells": {},
        }
        return self._doc

    def save(self) -> None:
        doc = self.load()
        doc["updated_at_utc"] = _utc_now()
        self._recompute_aggregates(doc)
        self.path.parent.mkdir(parents=True, exist_ok=True)
        self.path.write_text(json.dumps(doc, indent=2) + "\n")

    @staticmethod
    def _recompute_aggregates(doc: dict[str, Any]) -> None:
        counts = {s: 0 for s in LEDGER_STATES}
        by_fw: dict[str, dict[str, int]] = {}
        for row in doc.get("cells", {}).values():
            state = str(row.get("state", "pending"))
            if state not in counts:
                state = "invalid"
            counts[state] += 1
            fam = row.get("storage_family", "?")
            p = row.get("read_parallelism_p", "?")
            fw = f"{fam}_P{p}"
            bucket = by_fw.setdefault(fw, {s: 0 for s in LEDGER_STATES})
            bucket[state] = bucket.get(state, 0) + 1
        doc["counts_by_state"] = counts
        doc["by_family_width"] = by_fw

    def seed_planned(self, cells: list[CellSpec]) -> None:
        doc = self.load()
        for cell in cells:
            key = cell.cell_id
            if key in doc["cells"]:
                continue
            doc["cells"][key] = {
                **cell.to_dict(),
                "state": LedgerState.PLANNED.value,
                "last_attempt_id": None,
                "evidence_path": None,
            }
        self.save()

    def record(
        self,
        cell: CellSpec,
        *,
        state: LedgerState,
        attempt_id: str,
        evidence_path: Path | None = None,
        note: str | None = None,
    ) -> None:
        doc = self.load()
        row = doc["cells"].setdefault(
            cell.cell_id,
            {**cell.to_dict(), "state": LedgerState.PENDING.value},
        )
        row["state"] = state.value
        row["last_attempt_id"] = attempt_id
        row["evidence_path"] = str(evidence_path) if evidence_path else row.get("evidence_path")
        row["updated_at_utc"] = _utc_now()
        if note:
            row["note"] = note
        self.save()

    def summary(self) -> dict[str, Any]:
        doc = self.load()
        return {
            "path": str(self.path),
            "counts_by_state": doc.get("counts_by_state"),
            "cell_count": len(doc.get("cells", {})),
        }


def empty_family_width_template() -> dict[str, dict[str, int]]:
    return {fam: {f"P{p}": {s: 0 for s in LEDGER_STATES} for p in (8, 32, 64)} for fam in STORAGE_FAMILIES}