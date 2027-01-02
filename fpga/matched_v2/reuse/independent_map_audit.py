#!/usr/bin/env python3
"""Rescore #3: compare parent-learned BRAM perms to independent maps and bound FASM/bit hashes."""

from __future__ import annotations

import hashlib
from pathlib import Path
from typing import Any

from fpga.matched_v2.reuse.bram_fasm_decode import (
    encode_bram_fasm_from_calibration,
)


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def _perm_entries(cal: dict[str, Any], *, tile: str | None = None) -> dict[str, dict[str, Any]]:
    perms = cal.get("perms") or {}
    out: dict[str, dict[str, Any]] = {}
    for k, spec in perms.items():
        if ":" in k:
            t, param = k.split(":", 1)
            if tile and t != tile:
                continue
            out[param] = spec
        else:
            if tile and cal.get("tile") and cal.get("tile") != tile:
                continue
            out[k] = spec
    return out


def compare_learned_vs_independent_calibration(
    learned: dict[str, Any],
    independent: dict[str, Any],
    *,
    tiles: list[str] | None = None,
) -> dict[str, Any]:
    """Per INIT/INITP key: greedy parent perm vs independent (prjxray / routed probes)."""
    rep: dict[str, Any] = {
        "label": "measured_eda",
        "keys_compared": 0,
        "keys_perm_equal": 0,
        "keys_perm_mismatch": [],
        "keys_missing_learned": [],
        "keys_missing_independent": [],
        "bit_mismatch_total": 0,
        "pass": False,
    }
    tile_list = tiles or []
    if not tile_list:
        t0 = learned.get("tile") or independent.get("tile")
        if t0:
            tile_list = [t0]
        elif learned.get("tiles"):
            tile_list = list(learned["tiles"])
        elif independent.get("tiles"):
            tile_list = list(independent["tiles"])
        else:
            tile_list = [""]

    for tile in tile_list:
        lperms = _perm_entries(learned, tile=tile or None)
        iperms = _perm_entries(independent, tile=tile or None)
        all_keys = sorted(set(lperms) | set(iperms))
        for key in all_keys:
            rep["keys_compared"] += 1
            ls = lperms.get(key)
            is_ = iperms.get(key)
            if ls is None:
                rep["keys_missing_learned"].append(f"{tile}:{key}" if tile else key)
                continue
            if is_ is None:
                rep["keys_missing_independent"].append(f"{tile}:{key}" if tile else key)
                continue
            lp = ls.get("perm")
            ip = is_.get("perm")
            if lp == ip:
                rep["keys_perm_equal"] += 1
            else:
                bit_mm = sum(1 for a, b in zip(lp or [], ip or []) if a != b) if lp and ip else 256
                rep["bit_mismatch_total"] += bit_mm
                rep["keys_perm_mismatch"].append(
                    {
                        "tile": tile,
                        "key": key,
                        "learned_perm_sample": (lp or [])[:8],
                        "indep_perm_sample": (ip or [])[:8],
                    }
                )
    rep["keys_perm_mismatch"] = rep["keys_perm_mismatch"][:32]
    rep["pass"] = (
        rep["keys_compared"] > 0
        and not rep["keys_missing_learned"]
        and not rep["keys_missing_independent"]
        and not rep["keys_perm_mismatch"]
    )
    return rep


def compare_encoded_fasm_literals(
    *,
    words: list[int],
    p: int,
    learned: dict[str, Any],
    independent: dict[str, Any],
    parent_fasm_map: dict[str, str],
    template_entries: list[dict[str, Any]],
) -> dict[str, Any]:
    """Same oracle words: parent-greedy cal vs independent cal must produce identical coeff literals."""
    enc_l = encode_bram_fasm_from_calibration(
        words=words,
        p=p,
        calibration=learned,
        parent_fasm_map=parent_fasm_map,
        template_entries=template_entries,
    )
    enc_i = encode_bram_fasm_from_calibration(
        words=words,
        p=p,
        calibration=independent,
        parent_fasm_map=parent_fasm_map,
        template_entries=template_entries,
    )
    keys = sorted(set(enc_l) | set(enc_i))
    mism: list[str] = []
    for k in keys:
        if enc_l.get(k) != enc_i.get(k):
            mism.append(k)
    return {
        "label": "measured_eda",
        "literal_sites": len(keys),
        "literal_mismatch_count": len(mism),
        "literal_mismatch_sample": mism[:16],
        "pass": len(mism) == 0,
    }


def bind_artifact_hashes(
    *,
    parent_fasm: Path,
    patched_fasm: Path,
    bitstream: Path | None = None,
) -> dict[str, Any]:
    rep: dict[str, Any] = {
        "label": "measured_eda",
        "parent_template_fasm_sha256": sha256_file(parent_fasm) if parent_fasm.is_file() else None,
        "patched_fasm_sha256": sha256_file(patched_fasm) if patched_fasm.is_file() else None,
        "bitstream_sha256": sha256_file(bitstream) if bitstream and bitstream.is_file() else None,
    }
    rep["bytes_bound"] = bool(rep["patched_fasm_sha256"])
    return rep