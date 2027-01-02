#!/usr/bin/env python3
"""Full P64 BRAM routed-map arbiter: probe-level counts vs learned / independent perms."""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
import time
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.bound_wp02_routes import bound_t16_attempt_dir  # noqa: E402
from fpga.matched_v2.reuse.bram_fasm_decode import (  # noqa: E402
    _calibration_for_tile,
    bram_tiles_for_store_blocks,
    calibrate_bram_yosys_perms,
)
from fpga.matched_v2.reuse.bram_independent_perm import (  # noqa: E402
    build_independent_bram_calibration,
)
from fpga.matched_v2.reuse.bram_routed_map_arbiter import arbiter_tile_key  # noqa: E402
from fpga.matched_v2.reuse.fasm_coefficient import coefficient_map_from_fasm  # noqa: E402
from fpga.matched_v2.reuse.verified_update_template import extract_template  # noqa: E402

COMMITTED = ROOT / "results/matched_v2/reuse/committed"
SEG_WIDTH = 256


def fasm_j_to_routed_segment_index(j: int, *, width: int = SEG_WIDTH) -> int:
    """Match ``physical_routed_probes._f_seg_from_fasm`` (256-bit half, reversed)."""
    return (width - 1) - j


def independent_perm_routed_convention(perm: list[int]) -> list[int]:
    return [fasm_j_to_routed_segment_index(int(p)) for p in perm]


def representative_init_keys() -> list[str]:
    """INIT_00 plus one INIT per 8-key band; all INITP parity rows (128 INIT + 16 INITP family)."""
    keys = ["INIT_00"]
    for band in range(1, 16):
        keys.append(f"INIT_{band * 8:02X}")
    keys.extend(f"INITP_{p:02X}" for p in range(16))
    return keys


def explain_prjxray_zip_mismatch() -> str:
    return (
        "The zero-baseline prjxray-zip independent map builds perms by pulsing fabric bit index j "
        "with ``probe_z[seg_start + (255 - j)]`` (BYU/prjxray MSB-left half literal) but records "
        "``perm[y] = j``. Routed walking-one probes read FASM through the same half as "
        "``zipped[seg:seg+256][::-1]`` and report the one-hot index in that **reversed** "
        "256-bit segment (LSB index 0 = fabric bit 255 of the prjxray half). For identity wiring "
        "``y_k → f_k`` that is ``perm[y]=k`` in routed convention, while the stored independent "
        "perm appears as ``255-k`` (bit reversal within the INIT half), not a different Y0|Y1 zip "
        "or RW72 word order. RW72 parity-hole pairing only affects unresolved (y,j) slots after "
        "differential probes; the systematic 255−k offset remains on the resolved entries. "
        "``independent_perm_routed_convention()`` applies ``perm'[y]=255-j`` to align with probes; "
        "full keyed arbiter checks whether that correction matches every measured Y."
    )


def _probe_rows_from_perm(
    *,
    perm_raw: list[int],
    learned: list[int],
    indep_internal: list[int],
) -> list[dict[str, Any]]:
    indep_routed = independent_perm_routed_convention(indep_internal)
    rows: list[dict[str, Any]] = []
    for yi in range(SEG_WIDTH):
        rf = perm_raw[yi] if yi < len(perm_raw) else None
        if rf is None or rf < 0:
            continue
        ll = learned[yi] if yi < len(learned) else None
        il = indep_routed[yi] if yi < len(indep_routed) else None
        il_raw = indep_internal[yi] if yi < len(indep_internal) else None
        rows.append(
            {
                "y": yi,
                "routed_f": rf,
                "learned_f": ll,
                "indep_f_internal": il_raw,
                "indep_f_routed_convention": il,
                "agree_learned": ll == rf,
                "agree_indep_internal": il_raw == rf,
                "agree_indep_routed_convention": il == rf,
            }
        )
    return rows


def aggregate_probe_counts(probes: list[dict[str, Any]]) -> dict[str, int]:
    n = len(probes)
    return {
        "n_probes": n,
        "agree_learned": sum(1 for p in probes if p.get("agree_learned")),
        "agree_indep_internal": sum(1 for p in probes if p.get("agree_indep_internal")),
        "agree_indep_routed_convention": sum(1 for p in probes if p.get("agree_indep_routed_convention")),
        "agree_neither": sum(
            1
            for p in probes
            if not p.get("agree_learned") and not p.get("agree_indep_routed_convention")
        ),
        "disagree_both_maps": sum(
            1
            for p in probes
            if not p.get("agree_learned") and not p.get("agree_indep_routed_convention")
        ),
    }


def run_tile_key_full(
    *,
    parent_run: Path,
    parent_doc: dict[str, Any],
    pmap: dict[str, str],
    tile: str,
    key: str,
    learned_cal: dict[str, Any],
    independent_cal: dict[str, Any],
    work: Path,
    sample_y_step: int = 1,
) -> dict[str, Any]:
    rep = arbiter_tile_key(
        parent_run=parent_run,
        parent_doc=parent_doc,
        pmap=pmap,
        tile=tile,
        key=key,
        read_width=72,
        store_width=128,
        depth_words=2048,
        work=work,
        learned_cal=learned_cal,
        independent_cal=independent_cal,
        sample_y_step=sample_y_step,
    )
    rp = [None if x in (None, -1) else int(x) for x in rep.get("perm", [])]
    lk = learned_cal.get("perms", {}).get(f"{tile}:{key}") or learned_cal.get("perms", {}).get(key)
    ik = _calibration_for_tile(independent_cal, tile)["perms"].get(key)
    learned_p = (lk or {}).get("perm") or []
    indep_p = (ik or {}).get("perm") or []
    probes = _probe_rows_from_perm(perm_raw=rp, learned=learned_p, indep_internal=indep_p)
    counts = aggregate_probe_counts(probes)
    mism = [p for p in probes if not p.get("agree_learned")][:24]
    mism_indep = [p for p in probes if not p.get("agree_indep_routed_convention")][:24]
    winner = "learned_greedy_subseq"
    if counts["agree_indep_routed_convention"] > counts["agree_learned"]:
        winner = "independent_routed_convention"
    elif counts["agree_learned"] == counts["n_probes"] and counts["n_probes"] > 0:
        winner = "learned_greedy_subseq"
    elif counts["agree_indep_routed_convention"] == counts["n_probes"] and counts["n_probes"] > 0:
        winner = "independent_routed_convention"
    elif counts["agree_learned"] > counts["agree_indep_routed_convention"]:
        winner = "lean_learned"
    elif counts["agree_indep_routed_convention"] > counts["agree_learned"]:
        winner = "lean_independent_routed_convention"
    else:
        winner = "split"
    rep["probe_counts"] = counts
    rep["winner"] = winner
    rep["disagreement_sample_learned"] = mism
    rep["disagreement_sample_indep_routed"] = mism_indep
    rep.pop("perm", None)  # keep receipt smaller; full perm in shard cache dir
    return rep


def run_full_arbiter(
    *,
    parent_run: Path,
    keys: list[str],
    work: Path,
    sample_y_step: int = 1,
    seed: int = 7,
) -> dict[str, Any]:
    parent_run = Path(parent_run)
    parent_doc = json.loads((parent_run / "routed.json").read_text())
    pmap = coefficient_map_from_fasm(parent_run / "routed.fasm")
    learned = calibrate_bram_yosys_perms(parent_run, extract_template(parent_run, family="bram")["entries"])
    tiles = bram_tiles_for_store_blocks(parent_doc, pmap)
    independent: dict[str, Any] = {"perms": {}, "tiles": tiles}
    for tile in tiles:
        sub = build_independent_bram_calibration(
            pmap, tile=tile, depth_words=2048, read_width=72, store_width=128
        )
        for k, v in sub["perms"].items():
            independent["perms"][k] = v
    per_key: list[dict[str, Any]] = []
    t0 = time.perf_counter()
    for tile in tiles:
        for key in keys:
            slot = run_tile_key_full(
                parent_run=parent_run,
                parent_doc=parent_doc,
                pmap=pmap,
                tile=tile,
                key=key,
                learned_cal=learned,
                independent_cal=independent,
                work=work / f"{tile}_{key}",
                sample_y_step=sample_y_step,
            )
            per_key.append({"tile": tile, "key": key, **slot})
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
        n = int(c.get("n_probes", 0))
        al = int(c.get("agree_learned", 0))
        ai = int(c.get("agree_indep_routed_convention", 0))
        aii = int(c.get("agree_indep_internal", 0))
        tot["n_probes"] += n
        tot["agree_learned"] += al
        tot["agree_indep_routed_convention"] += ai
        tot["agree_indep_internal"] += aii
        tot["agree_both_maps"] += min(al, ai)
        tot["agree_neither"] += max(0, n - al - ai + min(al, ai))
    lw = sum(1 for pk in per_key if (pk.get("winner") or "").startswith("learned") or pk.get("winner") == "lean_learned")
    iw = sum(1 for pk in per_key if "independent" in (pk.get("winner") or ""))
    return {
        "schema": "bram_p64_routed_map_arbiter_full_v1",
        "label": "measured_eda",
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "p": 64,
        "seed": seed,
        "parent_run": str(parent_run),
        "read_width": 72,
        "ramb_mode": "SDP",
        "tiles": tiles,
        "init_keys": keys,
        "sample_y_step": sample_y_step,
        "wall_s": round(time.perf_counter() - t0, 3),
        "independent_map_explanation": explain_prjxray_zip_mismatch(),
        "per_key": per_key,
        "totals": tot,
        "summary": {
            "n_tile_key_cases": len(per_key),
            "learned_case_wins": lw,
            "independent_case_wins": iw,
        },
        "verdict": (
            "learned_greedy_subseq"
            if tot["agree_learned"] == tot["n_probes"] and tot["n_probes"] > 0
            else (
                "independent_routed_convention"
                if tot["agree_indep_routed_convention"] == tot["n_probes"] and tot["n_probes"] > 0
                else (
                    "lean_learned"
                    if tot["agree_learned"] > tot["agree_indep_routed_convention"]
                    else "split_or_inconclusive"
                )
            )
        ),
    }


def load_shard_plan(path: Path) -> dict[str, Any]:
    doc = json.loads(path.read_text())
    if doc.get("schema") != "p64_arbiter_shard_plan_v1":
        raise ValueError(f"unexpected shard plan schema: {doc.get('schema')}")
    return doc


def _load_arbiter_calibration(
    parent: Path,
) -> tuple[dict[str, Any], dict[str, str], dict[str, Any], dict[str, Any], list[str]]:
    parent_doc = json.loads((parent / "routed.json").read_text())
    pmap = coefficient_map_from_fasm(parent / "routed.fasm")
    learned = calibrate_bram_yosys_perms(parent, extract_template(parent, family="bram")["entries"])
    tiles = bram_tiles_for_store_blocks(parent_doc, pmap)
    independent: dict[str, Any] = {"perms": {}, "tiles": tiles}
    for tile in tiles:
        sub = build_independent_bram_calibration(
            pmap, tile=tile, depth_words=2048, read_width=72, store_width=128
        )
        for k, v in sub["perms"].items():
            independent["perms"][k] = v
    return parent_doc, pmap, learned, independent, tiles


def _sum_probe_totals(per_key: list[dict[str, Any]]) -> dict[str, int]:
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
        n = int(c.get("n_probes", 0))
        al = int(c.get("agree_learned", 0))
        ai = int(c.get("agree_indep_routed_convention", 0))
        aii = int(c.get("agree_indep_internal", 0))
        tot["n_probes"] += n
        tot["agree_learned"] += al
        tot["agree_indep_routed_convention"] += ai
        tot["agree_indep_internal"] += aii
        tot["agree_both_maps"] += min(al, ai)
        tot["agree_neither"] += max(0, n - al - ai + min(al, ai))
    return tot


def run_group_arbiter(
    *,
    group_index: int,
    shard_plan_path: Path,
    work: Path,
    sample_y_step: int = 8,
    seed: int = 7,
) -> dict[str, Any]:
    """Run one shard-plan group (four tile×INIT pairs) and return a group receipt."""
    plan = load_shard_plan(shard_plan_path)
    groups = plan["groups"]
    if group_index < 0 or group_index >= len(groups):
        raise ValueError(f"group_index {group_index} out of range [0, {len(groups)})")
    pairs: list[list[str]] = groups[group_index]
    parent = bound_t16_attempt_dir("bram", p=64, seed=seed)
    parent_doc, pmap, learned, independent, tiles = _load_arbiter_calibration(parent)
    per_key: list[dict[str, Any]] = []
    t0 = time.perf_counter()
    for tile, key in pairs:
        slot = run_tile_key_full(
            parent_run=parent,
            parent_doc=parent_doc,
            pmap=pmap,
            tile=tile,
            key=key,
            learned_cal=learned,
            independent_cal=independent,
            work=work / f"{tile}_{key}",
            sample_y_step=sample_y_step,
        )
        per_key.append({"tile": tile, "key": key, **slot})
    tot = _sum_probe_totals(per_key)
    lw = sum(
        1
        for pk in per_key
        if (pk.get("winner") or "").startswith("learned") or pk.get("winner") == "lean_learned"
    )
    iw = sum(1 for pk in per_key if "independent" in (pk.get("winner") or ""))
    try:
        rel_plan = str(shard_plan_path.relative_to(ROOT))
    except ValueError:
        rel_plan = str(shard_plan_path)
    return {
        "schema": "bram_p64_routed_map_arbiter_group_v1",
        "label": "measured_eda",
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "group_index": group_index,
        "shard_plan": rel_plan,
        "pairs": pairs,
        "p": 64,
        "seed": seed,
        "parent_run": str(parent),
        "read_width": 72,
        "ramb_mode": "SDP",
        "tiles": tiles,
        "sample_y_step": sample_y_step,
        "wall_s": round(time.perf_counter() - t0, 3),
        "independent_map_explanation": explain_prjxray_zip_mismatch(),
        "per_key": per_key,
        "totals": tot,
        "summary": {
            "n_tile_key_cases": len(per_key),
            "learned_case_wins": lw,
            "independent_case_wins": iw,
        },
        "verdict": (
            "learned_greedy_subseq"
            if tot["agree_learned"] == tot["n_probes"] and tot["n_probes"] > 0
            else (
                "independent_routed_convention"
                if tot["agree_indep_routed_convention"] == tot["n_probes"] and tot["n_probes"] > 0
                else (
                    "lean_learned"
                    if tot["agree_learned"] > tot["agree_indep_routed_convention"]
                    else "split_or_inconclusive"
                )
            )
        ),
    }


def merge_shard_manifest(manifest_path: Path) -> dict[str, Any]:
    manifest = json.loads(manifest_path.read_text())
    per_key = []
    for shard in manifest.get("shards", []):
        p = Path(shard["result_path"])
        if p.is_file():
            per_key.append(json.loads(p.read_text()))
    totals = {"n_probes": 0, "agree_learned": 0, "agree_indep_routed_convention": 0, "agree_indep_internal": 0}
    for pk in per_key:
        c = pk.get("probe_counts") or {}
        for k in totals:
            totals[k] += int(c.get(k, 0))
    out = {
        **manifest.get("header", {}),
        "per_key": per_key,
        "totals": totals,
        "merged_from": str(manifest_path),
    }
    return out


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--seed", type=int, default=7)
    ap.add_argument("--sample-y-step", type=int, default=1)
    ap.add_argument("--keys", default="", help="Comma-separated INIT keys; default=representative set")
    ap.add_argument("--tile", default="", help="Shard: single tile")
    ap.add_argument("--key", default="", help="Shard: single key")
    ap.add_argument("--shard-out", type=Path, default=None)
    ap.add_argument("--merge-manifest", type=Path, default=None)
    ap.add_argument("--group", type=int, default=None, help="Shard-plan group index (four tile×key pairs)")
    ap.add_argument(
        "--shard-plan",
        type=Path,
        default=ROOT / "results/matched_v2/reuse/p64_arbiter_full/shard_plan.json",
    )
    ap.add_argument("--group-out", type=Path, default=None, help="Default: work/groups/group_NN.json")
    ap.add_argument(
        "--out",
        type=Path,
        default=COMMITTED / "p64_routed_map_arbiter_full.json",
    )
    ap.add_argument("--work", type=Path, default=ROOT / "results/matched_v2/reuse/p64_arbiter_full")
    args = ap.parse_args()
    if args.group is not None:
        if args.tile or args.key:
            ap.error("--group cannot be combined with --tile/--key")
        out = args.group_out or (
            args.work / "groups" / f"group_{args.group:02d}.json"
        )
        rep = run_group_arbiter(
            group_index=args.group,
            shard_plan_path=args.shard_plan,
            work=args.work / f"group_{args.group:02d}",
            sample_y_step=args.sample_y_step,
            seed=args.seed,
        )
        out.parent.mkdir(parents=True, exist_ok=True)
        out.write_text(json.dumps(rep, indent=2, sort_keys=True) + "\n")
        sha = hashlib.sha256(out.read_bytes()).hexdigest()
        print(f"GROUP_SHA256={sha}")
        print(f"Wrote {out}")
        print(f"totals={rep.get('totals')} verdict={rep.get('verdict')}")
        return 0
    if args.merge_manifest:
        merged = merge_shard_manifest(args.merge_manifest)
        args.out.parent.mkdir(parents=True, exist_ok=True)
        args.out.write_text(json.dumps(merged, indent=2, sort_keys=True) + "\n")
        print(f"Wrote {args.out}")
        return 0
    parent = bound_t16_attempt_dir("bram", p=64, seed=args.seed)
    keys = [k.strip() for k in args.keys.split(",") if k.strip()] if args.keys else representative_init_keys()
    if args.tile and args.key:
        parent_doc, pmap, learned, independent, _tiles = _load_arbiter_calibration(parent)
        work = args.work / f"{args.tile}_{args.key}"
        row = run_tile_key_full(
            parent_run=parent,
            parent_doc=parent_doc,
            pmap=pmap,
            tile=args.tile,
            key=args.key,
            learned_cal=learned,
            independent_cal=independent,
            work=work,
            sample_y_step=args.sample_y_step,
        )
        row = {"tile": args.tile, "key": args.key, **row}
        out = args.shard_out or args.work / f"shard_{args.tile}_{args.key}.json"
        out.parent.mkdir(parents=True, exist_ok=True)
        out.write_text(json.dumps(row, indent=2) + "\n")
        print(json.dumps(row.get("probe_counts"), indent=2))
        return 0
    rep = run_full_arbiter(
        parent_run=parent,
        keys=keys,
        work=args.work,
        sample_y_step=args.sample_y_step,
        seed=args.seed,
    )
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(rep, indent=2, sort_keys=True) + "\n")
    sha = hashlib.sha256(args.out.read_bytes()).hexdigest()
    print(f"ARBITER_FULL_SHA256={sha}")
    print(f"totals={rep.get('totals')} verdict={rep.get('verdict')}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())