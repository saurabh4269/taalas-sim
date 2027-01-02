#!/usr/bin/env python3
"""RAMB36 INIT_* digests for matched_v2 BRAM post-route witness (donor-qualified routes)."""

from __future__ import annotations

import hashlib
import json
from pathlib import Path
from typing import Any


def _init_param_items(params: dict[str, Any]) -> tuple[tuple[str, str], ...]:
    items: list[tuple[str, str]] = []
    for k, v in sorted(params.items()):
        ku = str(k).upper()
        if ku == "INIT" or ku.startswith("INIT_") or ku.startswith("INITP_"):
            items.append((ku, str(v)))
    return tuple(items)


def ramb36_init_digest(params: dict[str, Any]) -> str:
    payload = "\n".join(f"{k}={v}" for k, v in _init_param_items(params)).encode()
    return hashlib.sha256(payload).hexdigest()


def _collect_ramb36_params(doc: dict[str, Any]) -> list[dict[str, Any]]:
    out: list[tuple[str, dict[str, Any]]] = []
    for mod in (doc.get("modules") or {}).values():
        if not isinstance(mod, dict):
            continue
        for cell_name, cell in (mod.get("cells") or {}).items():
            if not isinstance(cell, dict):
                continue
            if "u_store.mem" not in str(cell_name):
                continue
            if "RAMB36" not in str(cell.get("type", "")):
                continue
            params = cell.get("parameters") or {}
            if not any(str(k).upper().startswith("INIT_") for k in params):
                continue
            out.append((str(cell_name), dict(params)))
    out.sort(key=lambda t: t[0])
    return [p for _n, p in out]


def donor_ramb_digest_path(gen_dir: Path) -> Path:
    return gen_dir / ".ramb36_donor_routed_init_digest.json"


def ensure_donor_ramb_digest(gen_dir: Path, donor_routed: dict[str, Any]) -> dict[str, Any]:
    gen_dir = gen_dir.resolve()
    cache = donor_ramb_digest_path(gen_dir)
    if cache.is_file():
        cached = json.loads(cache.read_text())
        if cached.get("init_digests"):
            return cached
    params_list = _collect_ramb36_params(donor_routed)
    digests = [ramb36_init_digest(p) for p in params_list]
    doc = {
        "n_ramb36": len(params_list),
        "init_digests": digests,
        "label": "measured_eda",
        "method": "Qualified donor post-route RAMB36 INIT_* parameter digest",
    }
    cache.write_text(json.dumps(doc, indent=2) + "\n")
    return doc


def posted_route_matches_donor_bram_init(
    routed_doc: dict[str, Any],
    gen_dir: Path,
    donor_routed: dict[str, Any] | None = None,
) -> dict[str, Any]:
    ref = (
        ensure_donor_ramb_digest(gen_dir, donor_routed)
        if donor_routed is not None
        else json.loads(donor_ramb_digest_path(gen_dir).read_text())
    )
    got = _collect_ramb36_params(routed_doc)
    got_d = [ramb36_init_digest(p) for p in got]
    match = got_d == ref["init_digests"]
    return {
        "ok": match,
        "match": match,
        "donor_digests": ref["init_digests"],
        "routed_digests": got_d,
        "n_ramb36": len(got),
        "label": "measured_eda" if match else "derived",
        "method": "RAMB36 INIT_* digest vs qualified donor routed.json (emit readmemh closure)",
    }