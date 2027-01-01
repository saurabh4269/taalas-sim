"""Receipt paths, packed metrics, prediction keys."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

from eval.matched_v2.prospective_v2.constants import COHORT, STYLE_TO_FAMILY


def prediction_key(*, image_id: str, p: int, style: str, seed: int) -> str:
    return f"{image_id}|P{p}|{style}|s{seed}"


def packed_triplet(doc: dict[str, Any]) -> tuple[int, int, float] | None:
    res = doc.get("resources") or {}
    rb = res.get("routed_physical_bels") or {}
    lutx = rb.get("slice_lutx", res.get("slice_lutx"))
    ffx = rb.get("slice_ffx")
    if ffx is None:
        ffx = res.get("ff")
    bram = rb.get("ramb36e1")
    if bram is None:
        bram = res.get("ramb36_equiv")
    if lutx is None or ffx is None or bram is None:
        return None
    return int(lutx), int(ffx), float(bram)


def triplet_dict(t: tuple[int, int, float]) -> dict[str, int | float]:
    return {"slice_lutx": t[0], "slice_ffx": t[1], "ramb36_equiv": t[2]}


def canonical_receipt_name(p: int, style: str, seed: int) -> str:
    return f"p_storage_P{p}_{style}_s{seed}_{COHORT}.json"


def is_canonical_target_receipt(path: Path) -> bool:
    name = path.name
    if not name.startswith("p_storage_") or not name.endswith(f"_{COHORT}.json"):
        return False
    body = name[len("p_storage_") : -len(f"_{COHORT}.json")]
    return f"_{COHORT}" not in body


def t16_reference_receipt_path(root: Path, *, p: int, style: str, seed: int) -> Path:
    return root / "results" / f"p_storage_P{p}_{style}_s{seed}_t16_clean_v1.json"


def load_json(path: Path) -> dict[str, Any]:
    return json.loads(path.read_text())


def family_from_style(style: str) -> str:
    return STYLE_TO_FAMILY.get(style, style)