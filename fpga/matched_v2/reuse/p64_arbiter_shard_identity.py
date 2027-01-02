"""Shard filename vs document / FASM tile identity (L-224)."""

from __future__ import annotations

import json
import re
from pathlib import Path

SHARD_NAME = re.compile(
    r"^(?:g\d{2}_)?(?P<tile>BRAM_R_X\d+Y\d+)_(?P<key>INITP?_[0-9A-F]{2})\.json$"
)
FASM_TILE = re.compile(r"(BRAM_R_X51Y\d+)\.")


def expected_from_path(path: Path) -> tuple[str, str] | None:
    m = SHARD_NAME.match(path.name)
    if not m:
        return None
    return m.group("tile"), m.group("key")


def _check_shard_doc(
    doc: dict,
    *,
    expected_tile: str,
    expected_key: str,
    label: str,
) -> list[str]:
    errs: list[str] = []
    tile, key = doc.get("tile"), doc.get("key")
    if tile != expected_tile:
        errs.append(f"{label}: tile={tile!r} want {expected_tile}")
    if key != expected_key:
        errs.append(f"{label}: key={key!r} want {expected_key}")
    for fld in ("routed_probe_tile", "routed_fasm_tile"):
        v = doc.get(fld)
        if v is not None and v != expected_tile:
            errs.append(f"{label}: {fld}={v!r} want {expected_tile}")
    for i, pr in enumerate(doc.get("probes") or []):
        if not isinstance(pr, dict):
            continue
        if pr.get("tile") is not None and pr.get("tile") != expected_tile:
            errs.append(f"{label}: probes[{i}].tile={pr.get('tile')!r}")
        if pr.get("key") is not None and pr.get("key") != expected_key:
            errs.append(f"{label}: probes[{i}].key mismatch")
    return errs


def _shard_work_dirs(work_root: Path, expected_tile: str, expected_key: str) -> list[Path]:
    safe = f"{expected_tile}_{expected_key}"
    candidates = [
        work_root / "work" / safe,
        work_root / "work" / safe / safe,
        work_root / f"{safe}_y0_64",
        work_root / f"{safe}_y64_128",
        work_root / f"{safe}_y128_192",
        work_root / f"{safe}_y192_256",
        work_root / "work" / f"{safe}_y0_64",
        work_root / "work" / f"{safe}_y64_128",
        work_root / "work" / f"{safe}_y128_192",
        work_root / "work" / f"{safe}_y192_256",
        work_root / safe / safe,
        work_root / safe,
    ]
    seen: list[Path] = []
    for p in candidates:
        if p.is_dir() and p not in seen:
            seen.append(p)
    # L-224: mislabeled top-level trees must not shadow work/work/ evidence.
    canonical = work_root / "work" / safe
    if canonical.is_dir():
        stale = {work_root / safe, work_root / safe / safe}
        seen = [p for p in seen if p not in stale]
    return seen


def fasm_tiles_for_shard(work_root: Path, expected_tile: str, expected_key: str) -> list[str]:
    tiles: set[str] = set()
    for work in _shard_work_dirs(work_root, expected_tile, expected_key):
        for fasm in work.rglob("routed.fasm"):
            tiles.update(FASM_TILE.findall(fasm.read_text()))
    return sorted(tiles)


def fasm_errors(
    work_root: Path,
    expected_tile: str,
    expected_key: str,
    *,
    label: str,
) -> list[str]:
    fasms: list[Path] = []
    for work in _shard_work_dirs(work_root, expected_tile, expected_key):
        fasms.extend(sorted(work.rglob("routed.fasm")))
    if not fasms:
        return []
    bad: list[str] = []
    for fasm in fasms:
        tiles = set(FASM_TILE.findall(fasm.read_text()))
        if expected_tile not in tiles:
            bad.append(f"{label}: {fasm.relative_to(work_root)} lacks {expected_tile} (saw {sorted(tiles)})")
        elif len(tiles) > 1:
            bad.append(
                f"{label}: {fasm.relative_to(work_root)} mixes tiles {sorted(tiles)}"
            )
    if len(bad) > 12:
        return bad[:12] + [f"{label}: … and {len(bad) - 12} more FASM probe failures"]
    return bad


def check_shard_file(
    path: Path,
    *,
    work_root: Path | None = None,
    check_fasm: bool = True,
) -> list[str]:
    exp = expected_from_path(path)
    if not exp:
        return [f"{path.name}: unparseable shard filename"]
    expected_tile, expected_key = exp
    label = path.name
    if not path.is_file():
        return [f"missing {path}"]
    doc = json.loads(path.read_text())
    errs = _check_shard_doc(
        doc, expected_tile=expected_tile, expected_key=expected_key, label=label
    )
    if check_fasm and work_root is not None:
        errs.extend(
            fasm_errors(
                work_root,
                expected_tile,
                expected_key,
                label=label,
            )
        )
    return errs


def check_shard_dict(
    doc: dict,
    *,
    expected_tile: str,
    expected_key: str,
    label: str,
    work_root: Path | None = None,
    check_fasm: bool = True,
) -> list[str]:
    errs = _check_shard_doc(
        doc, expected_tile=expected_tile, expected_key=expected_key, label=label
    )
    if check_fasm and work_root is not None:
        errs.extend(
            fasm_errors(work_root, expected_tile, expected_key, label=label)
        )
    return errs