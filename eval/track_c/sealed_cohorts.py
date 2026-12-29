#!/usr/bin/env python3
"""Preregistered sealed cohort manifests (predictions frozen before receipts)."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

from fpga.p_storage.memory import T32_N, image_n_trits

ROOT = Path(__file__).resolve().parents[2]
SEALED_DIR = ROOT / "sealed"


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