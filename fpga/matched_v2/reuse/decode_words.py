#!/usr/bin/env python3
"""Decode matched_v2 OP packed words from routed/nextpnr JSON (INIT content only)."""

from __future__ import annotations

import hashlib
import json
import re
from pathlib import Path
from typing import Any

from fpga.init_decode import _parse_init_value, decode_lut_init  # noqa: E402


def digest_words_canonical(words: list[int], p: int) -> str:
    width = 2 * p
    hexw = (width + 3) // 4
    payload = b"".join(
        f"{w & ((1 << width) - 1):0{hexw}X}\n".encode() for w in words
    )
    return hashlib.sha256(payload).hexdigest()

_INIT_JSON_RE = re.compile(r"INITP?_[0-9A-F]+|INIT(_[0-9A-F]+)?", re.I)
_LUT_TYPES = ("LUT6", "LUT6_2", "LUT5", "LUT4", "SLICE_LUTX")
_STORAGE_CELL_P = re.compile(r"u_p(\d+)_g(\d+)")
_STORAGE_CELL_S = re.compile(r"u_s(\d+)_g(\d+)_p([01])")


def _iter_cells(doc: dict[str, Any]):
    for mod_name, mod in (doc.get("modules") or {}).items():
        if not isinstance(mod, dict):
            continue
        cells = mod.get("cells") or {}
        if not isinstance(cells, dict):
            continue
        for cell_name, cell in cells.items():
            if isinstance(cell, dict):
                yield str(mod_name), str(cell_name), cell


def _init_params(cell: dict[str, Any]) -> dict[str, Any]:
    params = cell.get("parameters") or cell.get("attributes") or {}
    if not isinstance(params, dict):
        return {}
    out: dict[str, Any] = {}
    for k, v in params.items():
        ku = str(k).upper()
        if ku == "INIT" or ku.startswith("INIT_") or ku.startswith("INITP_"):
            out[str(k)] = v
    return out


def load_words_hex(path: Path) -> list[int]:
    words: list[int] = []
    for line in path.read_text().splitlines():
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        if line.startswith("@"):
            continue
        words.append(int(line, 16))
    return words


def _pack_trits_to_words(trits: list[int], p: int) -> list[int]:
    width = 2 * p
    mask = (1 << width) - 1
    need = (len(trits) + p - 1) // p
    words: list[int] = []
    for w in range(need):
        val = 0
        for k in range(p):
            idx = w * p + k
            if idx >= len(trits):
                break
            val |= (int(trits[idx]) & 3) << (2 * k)
        words.append(val & mask)
    return words


def decode_lut_init_leaves(
    doc: dict[str, Any],
    *,
    mod_markers: tuple[str, ...] | None = None,
    family: str | None = None,
) -> list[int]:
    """Collect LUT INIT leaves in deterministic (mod, cell) order."""
    rows: list[tuple[tuple[int, ...], str, str, int]] = []
    for mod, cell, body in _iter_cells(doc):
        if mod_markers and not any(m in mod for m in mod_markers):
            continue
        ctype = str(body.get("type", ""))
        if not any(t in ctype for t in _LUT_TYPES):
            continue
        if not (
            _STORAGE_CELL_P.search(cell)
            or _STORAGE_CELL_S.search(cell)
            or "matched_storage" in mod
        ):
            continue
        if family == "init_p" and "$LUT6" not in cell:
            continue
        if "$LUT5" in cell or "$LUT4" in cell:
            continue
        params = _init_params(body)
        if "INIT" not in params:
            continue
        init_val = _parse_init_value(params["INIT"])
        if init_val is None:
            continue
        sort_key: tuple[int, ...]
        mp = _STORAGE_CELL_P.search(cell)
        ms = _STORAGE_CELL_S.search(cell)
        if mp:
            sort_key = (int(mp.group(2)), int(mp.group(1)), 0)
        elif ms:
            sort_key = (int(ms.group(2)), int(ms.group(1)), int(ms.group(3)))
        else:
            sort_key = (9999, 9999, 9)
        rows.append((sort_key, mod, cell, init_val))
    rows.sort(key=lambda r: r[0])
    flat: list[int] = []
    for _, _, _, init_val in rows:
        flat.extend(decode_lut_init(init_val))
    return flat


def decode_op_words_from_routed(
    path: Path,
    *,
    family: str,
    p: int,
    depth_words: int,
) -> list[int]:
    doc = json.loads(path.read_text())
    fam = family.lower()
    if fam in ("init_p", "init-p"):
        trits = decode_lut_init_leaves(doc, mod_markers=None, family="init_p")
    elif fam in ("init_s", "init-s"):
        trits = decode_lut_init_leaves(doc, mod_markers=None, family="init_s")
    elif fam == "lutram":
        from fpga.matched_v2.reuse.ram_post_route import read_op_words_lutram

        words = read_op_words_lutram(doc, depth_words=depth_words, p=p)
        return words
    elif fam == "bram":
        from fpga.matched_v2.reuse.ram_post_route import read_op_words_bram

        return read_op_words_bram(doc, depth_words=depth_words, p=p)
    else:
        raise ValueError(f"unsupported family {family!r}")
    words = _pack_trits_to_words(trits, p)
    return words[:depth_words] if len(words) >= depth_words else words


def verify_words_against_hex(
    words: list[int],
    hex_path: Path,
    *,
    p: int,
    depth_words: int,
) -> dict[str, Any]:
    want = load_words_hex(hex_path)[:depth_words]
    got = words[:depth_words]
    digest_got = digest_words_canonical(got, p)
    digest_want = digest_words_canonical(want, p)
    return {
        "match": got == want,
        "digest_match": digest_got == digest_want,
        "digest_got": digest_got,
        "digest_want": digest_want,
        "n_words": len(got),
        "label": "measured_eda" if got == want else "derived",
    }


def trit_mismatch_words(
    words_a: list[int],
    words_b: list[int],
    *,
    p: int,
    depth: int,
) -> int:
    """Compare OP packed ``words_*`` using lane bits within each word (not a flat trit stream)."""
    from fpga.p_storage.layout import trit_at_packed_word

    if len(words_a) != len(words_b):
        raise ValueError(
            f"trit_mismatch_words: length mismatch {len(words_a)} vs {len(words_b)}"
        )
    if depth != len(words_a):
        raise ValueError(
            f"trit_mismatch_words: depth={depth} must equal len(words)={len(words_a)}"
        )

    mm = 0
    for addr in range(depth):
        for lane in range(p):
            try:
                ca = trit_at_packed_word(words_a, p, addr, lane)
                cb = trit_at_packed_word(words_b, p, addr, lane)
            except ValueError:
                ca, cb = -1, -2
            if ca != cb:
                mm += 1
    return mm