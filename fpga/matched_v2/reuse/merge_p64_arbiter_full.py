#!/usr/bin/env python3
"""Merge group shard JSON files into p64_routed_map_arbiter_full.json receipt."""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.bram_p64_full_arbiter import (  # noqa: E402
    COMMITTED,
    explain_prjxray_zip_mismatch,
    representative_init_keys,
)
from fpga.matched_v2.reuse.p64_arbiter_coverage import coverage_attestation  # noqa: E402

SHARDS = ROOT / "results/matched_v2/reuse/p64_arbiter_full/shards"
GROUPS = ROOT / "results/matched_v2/reuse/p64_arbiter_full/groups"


def _probe_n(pk: dict) -> int:
    c = pk.get("probe_counts") or {}
    return int(c.get("n_probes", pk.get("n_probes", 0)))


def _case_id(pk: dict) -> tuple[str, str] | None:
    tile, key = pk.get("tile"), pk.get("key")
    if tile and key:
        return str(tile), str(key)
    return None


def _ingest_group_doc(doc: object, sink: dict[tuple[str, str], dict]) -> None:
    if isinstance(doc, list):
        for pk in doc:
            if isinstance(pk, dict):
                _maybe_add(sink, pk)
        return
    if not isinstance(doc, dict):
        return
    schema = doc.get("schema")
    if schema == "p64_arbiter_shard_group_v1":
        for pk in doc.get("shards") or []:
            _maybe_add(sink, pk)
        return
    if doc.get("per_key"):
        for pk in doc["per_key"]:
            _maybe_add(sink, pk)
        return
    if schema == "p64_arbiter_shard_group_manifest_v1" and doc.get("per_key"):
        for pk in doc["per_key"]:
            _maybe_add(sink, pk)


def _maybe_add(sink: dict[tuple[str, str], dict], pk: dict) -> None:
    cid = _case_id(pk)
    if cid is None:
        return
    prev = sink.get(cid)
    if prev is None or _probe_n(pk) > _probe_n(prev):
        sink[cid] = pk


def merge_from_verified_groups_only(
    groups_dir: Path,
    *,
    group_indices: list[int] | None = None,
) -> dict:
    """Merge receipt totals only from group_XX.json manifests (no loose shard glob)."""
    indices = group_indices if group_indices is not None else list(range(16))
    by_case: dict[tuple[str, str], dict] = {}
    for gi in indices:
        path = groups_dir / f"group_{gi:02d}.json"
        if not path.is_file():
            continue
        doc = json.loads(path.read_text())
        if doc.get("pending"):
            continue
        shards = doc.get("shards") or []
        if shards and any(s.get("status") == "pending" for s in shards if isinstance(s, dict)):
            continue
        if shards and not (doc.get("per_key") or doc.get("totals")):
            continue
        _ingest_group_doc(doc, by_case)
    return _finalize_receipt(by_case, sources={"groups_only": [str(groups_dir)], "group_indices": indices})


def merge_groups(
    shard_dir: Path,
    groups_dir: Path | None = None,
    *,
    groups_only: bool = False,
    group_indices: list[int] | None = None,
) -> dict:
    groups_dir = groups_dir or shard_dir.parent / "groups"
    if groups_only:
        return merge_from_verified_groups_only(groups_dir, group_indices=group_indices)

    by_case: dict[tuple[str, str], dict] = {}

    for path in sorted(shard_dir.glob("s_*.json")):
        _maybe_add(by_case, json.loads(path.read_text()))
    for path in sorted(shard_dir.glob("BRAM_R_*.json")):
        _maybe_add(by_case, json.loads(path.read_text()))
    for path in sorted(shard_dir.glob("g[0-9][0-9]_*.json")):
        _maybe_add(by_case, json.loads(path.read_text()))
    for path in sorted(shard_dir.glob("group_*.json")):
        _ingest_group_doc(json.loads(path.read_text()), by_case)
    if groups_dir.is_dir():
        for path in sorted(groups_dir.glob("group_*.json")):
            _ingest_group_doc(json.loads(path.read_text()), by_case)
    return _finalize_receipt(by_case, sources={"merged_from_shards_and_groups": True})


def _finalize_receipt(
    by_case: dict[tuple[str, str], dict],
    *,
    sources: dict,
) -> dict:

    per_key = sorted(by_case.values(), key=lambda x: (_case_id(x) or ("", "")))
    tot = {
        "n_probes": 0,
        "agree_learned": 0,
        "agree_indep_internal": 0,
        "agree_indep_routed_convention": 0,
        "agree_both_maps": 0,
        "agree_neither": 0,
    }
    for pk in per_key:
        c = pk.get("probe_counts") or {}
        n = int(c.get("n_probes", pk.get("n_probes", 0)))
        al = int(c.get("agree_learned", 0))
        ai = int(c.get("agree_indep_routed_convention", 0))
        aii = int(c.get("agree_indep_internal", 0))
        if n and not c:
            yc = int((pk.get("vs_learned") or {}).get("y_indices_compared", n))
            lm = int((pk.get("vs_learned") or {}).get("bit_mismatches", 0))
            im = int((pk.get("vs_independent") or {}).get("bit_mismatches", 0))
            al = max(0, yc - lm) if yc else 0
            ai = max(0, yc - im) if yc else 0
            tot["n_probes"] += yc or n
        else:
            tot["n_probes"] += n
        tot["agree_learned"] += al
        tot["agree_indep_routed_convention"] += ai
        tot["agree_indep_internal"] += aii
        tot["agree_both_maps"] += min(al, ai)
        tot["agree_neither"] += max(0, n - al - ai + min(al, ai))
    expected_cases = 64
    full_y = all(_probe_n(pk) >= 256 for pk in per_key)
    complete = len(per_key) >= expected_cases and full_y and tot["n_probes"] >= expected_cases * 256
    verdict = "split_or_inconclusive"
    if tot["n_probes"] and tot["agree_learned"] == tot["n_probes"]:
        verdict = "learned_greedy_subseq"
    elif tot["n_probes"] and tot["agree_indep_routed_convention"] == tot["n_probes"]:
        verdict = "independent_routed_convention"
    elif tot["agree_learned"] > tot["agree_indep_routed_convention"]:
        verdict = "lean_learned"
    elif tot["agree_indep_routed_convention"] > tot["agree_learned"]:
        verdict = "lean_independent_routed_convention"
    return {
        "schema": "bram_p64_routed_map_arbiter_full_v1",
        "label": "measured_eda",
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "p": 64,
        "sample_y_step": 1,
        "init_keys": representative_init_keys(),
        "independent_map_explanation": explain_prjxray_zip_mismatch(),
        "coverage_attestation": coverage_attestation(
            n_walks=tot["n_probes"], n_cases=len(per_key), sample_y_step=1
        ),
        "merge_sources": sources,
        "per_key": per_key,
        "totals": tot,
        "verdict": verdict,
        "n_tile_key_cases": len(per_key),
        "expected_tile_key_cases": expected_cases,
        "arbiter_complete": complete,
        "expected_total_probes": expected_cases * 256,
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--shard-dir", type=Path, default=SHARDS)
    ap.add_argument("--groups-dir", type=Path, default=GROUPS)
    ap.add_argument(
        "--groups-only",
        action=argparse.BooleanOptionalAction,
        default=True,
        help="Merge only from groups/group_XX.json (never loose shards/ old totals).",
    )
    ap.add_argument(
        "--allow-incomplete",
        action="store_true",
        help="Exit 0 even when arbiter_complete is false.",
    )
    ap.add_argument("--out", type=Path, default=COMMITTED / "p64_routed_map_arbiter_full.json")
    args = ap.parse_args()
    rep = merge_groups(
        args.shard_dir,
        args.groups_dir,
        groups_only=args.groups_only,
    )
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(rep, indent=2, sort_keys=True) + "\n")
    sha = hashlib.sha256(args.out.read_bytes()).hexdigest()
    print(f"ARBITER_FULL_SHA256={sha}")
    print(f"totals={rep['totals']} verdict={rep['verdict']} cases={len(rep['per_key'])} complete={rep['arbiter_complete']}")
    if rep.get("arbiter_complete"):
        return 0
    return 0 if args.allow_incomplete else 2


if __name__ == "__main__":
    raise SystemExit(main())