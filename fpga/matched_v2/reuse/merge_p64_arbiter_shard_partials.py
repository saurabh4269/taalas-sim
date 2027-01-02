#!/usr/bin/env python3
"""Merge y-range partial P64 arbiter shard JSON into one full shard."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.bram_p64_full_arbiter import (  # noqa: E402
    _calibration_for_tile,
    _probe_rows_from_perm,
    aggregate_probe_counts,
    _load_arbiter_calibration,
)
from fpga.matched_v2.reuse.p64_arbiter_shard_identity import check_shard_file  # noqa: E402


def merge_perms(partials: list[dict[str, Any]], *, size: int = 256) -> list[int]:
    out: list[int | None] = [None] * size
    for doc in partials:
        perm = doc.get("perm")
        if not perm:
            raise ValueError(f"missing perm in {doc.get('tile')}:{doc.get('key')}")
        for i, v in enumerate(perm):
            if i >= size:
                break
            if v in (None, -1):
                continue
            ys = doc.get("y_start")
            ye = doc.get("y_end")
            if ys is not None and i < int(ys):
                continue
            if ye is not None and i >= int(ye):
                continue
            if out[i] is not None and out[i] != int(v):
                raise ValueError(f"perm conflict at y={i}: {out[i]} vs {v}")
            out[i] = int(v)
    missing = [i for i, v in enumerate(out) if v is None]
    if missing:
        raise ValueError(f"incomplete perm: missing {len(missing)} y indices (e.g. {missing[:8]})")
    return [int(v) for v in out]


def finalize_shard(
    *,
    tile: str,
    key: str,
    perm: list[int],
    template: dict[str, Any],
    learned_cal: dict[str, Any],
    independent_cal: dict[str, Any],
) -> dict[str, Any]:
    rp: list[int | None] = [None if x in (None, -1) else int(x) for x in perm]
    lk = learned_cal.get("perms", {}).get(f"{tile}:{key}") or learned_cal.get("perms", {}).get(key)
    ik = _calibration_for_tile(independent_cal, tile)["perms"].get(key)
    learned_p = (lk or {}).get("perm") or []
    indep_p = (ik or {}).get("perm") or []
    probes = _probe_rows_from_perm(perm_raw=rp, learned=learned_p, indep_internal=indep_p)
    counts = aggregate_probe_counts(probes)
    rep = {k: v for k, v in template.items() if k not in ("perm", "partial", "probe_counts", "winner")}
    rep.update(
        {
            "tile": tile,
            "key": key,
            "routed_probe_tile": tile,
            "routed_fasm_tile": template.get("routed_fasm_tile") or tile,
            "probe_counts": counts,
            "n_probes": counts["n_probes"],
            "winner": "learned_greedy_subseq"
            if counts["agree_learned"] == counts["n_probes"]
            else template.get("winner", "split"),
            "merged_from_partials": True,
        }
    )
    return rep


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--tile", required=True)
    ap.add_argument("--key", required=True)
    ap.add_argument("--partials", type=Path, nargs="+", required=True)
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--seed", type=int, default=7)
    ap.add_argument("--check-identity", action="store_true")
    args = ap.parse_args()
    partials = [json.loads(p.read_text()) for p in args.partials]
    perm = merge_perms(partials)
    from fpga.matched_v2.reuse.bound_wp02_routes import bound_t16_attempt_dir

    parent = bound_t16_attempt_dir("bram", p=64, seed=args.seed)
    _parent_doc, _pmap, learned, independent, _ = _load_arbiter_calibration(parent)
    row = finalize_shard(
        tile=args.tile,
        key=args.key,
        perm=perm,
        template=partials[0],
        learned_cal=learned,
        independent_cal=independent,
    )
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(row, indent=2) + "\n")
    if args.check_identity:
        work_root = ROOT / "results/matched_v2/reuse/p64_arbiter_full"
        errs = check_shard_file(args.out, work_root=work_root, check_fasm=True)
        if errs:
            for e in errs:
                print(e, file=sys.stderr)
            return 1
    print(json.dumps(row.get("probe_counts"), indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())