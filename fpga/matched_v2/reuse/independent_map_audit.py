#!/usr/bin/env python3
"""Rescore #3: compare parent-learned BRAM perms to independent maps and bound FASM/bit hashes."""

from __future__ import annotations

import hashlib
import json
from pathlib import Path
from typing import Any

from fpga.matched_v2.reuse.bram_fasm_decode import (
    encode_bram_fasm_from_calibration,
)

COMMITTED_P64_ARBITER_CANDIDATES = (
    "p64_routed_map_arbiter_full.json",
    "p64_routed_map_arbiter_y8.json",
)
ADJUDICATED_BRAM_MAP_FILENAME = "p64_adjudicated_bram_map.json"
ADJUDICATED_BRAM_MAP_CASES_COMPLETE = 64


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


def words_list_sha256(words: list[int]) -> str:
    h = hashlib.sha256()
    for w in words:
        h.update(f"{int(w) & 0xFFFFFFFF:08x}\n".encode())
    return h.hexdigest()


def load_committed_p64_arbiter(committed_dir: Path) -> dict[str, Any]:
    for name in COMMITTED_P64_ARBITER_CANDIDATES:
        p = committed_dir / name
        if p.is_file():
            return json.loads(p.read_text())
    return {}


def load_verified_p64_adjudicated_bram_map(committed_dir: Path) -> dict[str, Any]:
    """Load committed adjudicated BRAM map; verify embedded sha256 over canonical JSON body."""
    path = committed_dir / ADJUDICATED_BRAM_MAP_FILENAME
    if not path.is_file():
        raise FileNotFoundError(f"missing {path}")
    doc = json.loads(path.read_text())
    claimed = doc.pop("sha256", None)
    body = json.dumps(doc, indent=2, sort_keys=True) + "\n"
    actual = hashlib.sha256(body.encode()).hexdigest()
    if not claimed or claimed != actual:
        raise ValueError(
            f"{ADJUDICATED_BRAM_MAP_FILENAME} sha256 mismatch "
            f"(claimed={claimed}, actual={actual})"
        )
    doc["sha256"] = str(claimed)
    doc["committed_path"] = str(path)
    return doc


def pass_path_bram_calibration(
    *,
    adjudicated_map: dict[str, Any],
    learned_parent_cal: dict[str, Any],
    p: int,
) -> tuple[dict[str, Any], str]:
    """Encode/decode calibration for scoring: hash-pinned export at P64, learned parent at other P."""
    import copy

    verdict = str(adjudicated_map.get("arbiter_verdict") or "")
    if not verdict.startswith("learned"):
        raise ValueError(f"adjudicated map verdict {verdict!r} is not pass-path eligible")
    pin = str(adjudicated_map["sha256"])[:16]
    label = f"p64_adjudicated_bram_map_v1@{pin}"
    if p != 64:
        return learned_parent_cal, f"{label}_P{p}_learned_parent"

    cal = copy.deepcopy(learned_parent_cal)
    learned_perms: dict[str, Any] = cal.get("perms") or {}
    adj_perms: dict[str, Any] = adjudicated_map.get("perms") or {}
    for lk, aspec in adj_perms.items():
        if lk not in learned_perms:
            raise KeyError(f"adjudicated key {lk} missing from parent P64 learned calibration")
        merged = dict(learned_perms[lk])
        merged["perm"] = list(aspec.get("perm") or [])
        learned_perms[lk] = merged
    cal["perms"] = learned_perms
    cal["adjudicated_map_sha256"] = adjudicated_map["sha256"]
    cal["adjudicated_map_cases"] = len(adj_perms)
    return cal, label


def bind_artifact_hashes(
    *,
    parent_fasm: Path,
    patched_fasm: Path,
    bitstream: Path | None = None,
    parent_t16_words: list[int] | None = None,
    target_oracle_words: list[int] | None = None,
    decoded_primitive_words: list[int] | None = None,
    test_tag: str | None = None,
) -> dict[str, Any]:
    rep: dict[str, Any] = {
        "label": "measured_eda",
        "parent_template_fasm_sha256": sha256_file(parent_fasm) if parent_fasm.is_file() else None,
        "patched_fasm_sha256": sha256_file(patched_fasm) if patched_fasm.is_file() else None,
        "bitstream_sha256": sha256_file(bitstream) if bitstream and bitstream.is_file() else None,
        "parent_t16_words_sha256": (
            words_list_sha256(parent_t16_words) if parent_t16_words is not None else None
        ),
        "target_oracle_words_sha256": (
            words_list_sha256(target_oracle_words) if target_oracle_words is not None else None
        ),
        "decoded_primitive_words_sha256": (
            words_list_sha256(decoded_primitive_words)
            if decoded_primitive_words is not None
            else None
        ),
        "independent_update_test": test_tag,
    }
    rep["bytes_bound"] = bool(rep["patched_fasm_sha256"])
    return rep