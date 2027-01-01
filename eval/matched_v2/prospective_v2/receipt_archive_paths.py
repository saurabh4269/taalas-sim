"""Paths to push for one gated cell (receipt bundle + memory archives)."""

from __future__ import annotations

import re
from pathlib import Path

from eval.matched_v2.prospective_v2.constants import ROOT, RUNS_ROOT
from eval.matched_v2.prospective_v2.hash_ledger import cell_key, load_ledger
from eval.matched_v2.prospective_v2.ledger_publish_gate import FAMILY_TO_STYLE, canonical_receipt_path
from eval.matched_v2.prospective_v2.memory_archive import audit_sidecar_path

_RECEIPT_RE = re.compile(
    r"^p_storage_P(?P<p>\d+)_(?P<style>bram|dist|init_p|init_s|logic_inferred)_s(?P<seed>\d+)_prospective_multi_image_v2\.json$"
)


def parse_cell_key(key: str) -> tuple[str, int, int, str]:
    image, rest = key.split("/", 1)
    p_part, s_part, style = rest.split("/")
    assert p_part.startswith("P") and s_part.startswith("s")
    return image, int(p_part[1:]), int(s_part[1:]), style


def receipt_bundle_paths(receipt_path: Path) -> list[Path]:
    """Receipt JSON, nextpnr log, loaded_memory audit sidecar."""
    if not receipt_path.is_file():
        raise FileNotFoundError(receipt_path)
    stem = receipt_path.with_suffix("")
    paths = [receipt_path, receipt_path.parent / f"{receipt_path.stem}.nextpnr.log"]
    audit = audit_sidecar_path(receipt_path)
    if audit.is_file():
        paths.append(audit)
    return [p for p in paths if p.is_file()]


def memory_archive_paths_for_receipt(receipt_path: Path) -> list[Path]:
    import json

    audit_p = audit_sidecar_path(receipt_path)
    if not audit_p.is_file():
        return []
    audit = json.loads(audit_p.read_text())
    out: list[Path] = []
    for entry in audit.get("archived_memory_files") or []:
        rel = entry.get("repo_rel")
        if not rel:
            continue
        p = ROOT / rel
        if p.is_file():
            out.append(p)
    return out


def all_paths_for_cell_key(key: str) -> list[Path]:
    image, p, seed, style = parse_cell_key(key)
    family = {v: k for k, v in FAMILY_TO_STYLE.items()}[style]
    receipt = canonical_receipt_path(image_id=image, family=family, p=p, seed=seed)
    paths = list(receipt_bundle_paths(receipt))
    paths.extend(memory_archive_paths_for_receipt(receipt))
    return paths


def published_cell_keys() -> list[str]:
    keys: list[str] = []
    for path in sorted(RUNS_ROOT.rglob("p_storage_*_prospective_multi_image_v2.json")):
        if "_attempts" in path.parts:
            continue
        m = _RECEIPT_RE.match(path.name)
        if not m or len(path.relative_to(RUNS_ROOT).parts) < 4:
            continue
        image_id = path.relative_to(RUNS_ROOT).parts[0]
        keys.append(
            cell_key(
                image_id=image_id,
                p=int(m.group("p")),
                seed=int(m.group("seed")),
                style=m.group("style"),
            )
        )
    return keys


def ledger_cell_keys() -> list[str]:
    return [r["cell_key"] for r in load_ledger().get("entries", [])]