#!/usr/bin/env python3
"""Verify P64 arbiter group manifests under p64_arbiter_full/groups/."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.p64_arbiter_shard_identity import (
    check_shard_dict,
    check_shard_file,
    expected_from_path,
)

GROUPS = ROOT / "results/matched_v2/reuse/p64_arbiter_full/groups"
SHARDS = ROOT / "results/matched_v2/reuse/p64_arbiter_full/shards"
WORK_ROOT = ROOT / "results/matched_v2/reuse/p64_arbiter_full"
PLAN_PATH = WORK_ROOT / "shard_plan.json"


def _group_totals(doc: object) -> tuple[int, int, int]:
    if isinstance(doc, list):
        n = al = 0
        for row in doc:
            c = row.get("probe_counts") or {}
            n += int(c.get("n_probes", row.get("n_probes", 0)))
            al += int(c.get("agree_learned", 0))
        return n, al, 1
    if not isinstance(doc, dict):
        return 0, 0, 1
    step = int(doc.get("sample_y_step") or doc.get("header", {}).get("sample_y_step") or 1)
    t = doc.get("totals") or {}
    if t:
        return int(t.get("n_probes", 0)), int(t.get("agree_learned", 0)), step
    shards = doc.get("shards") or []
    if shards and shards[0].get("status") == "pending":
        return -1, -1, step
    n = al = 0
    for row in shards:
        c = row.get("probe_counts") or {}
        n += int(c.get("n_probes", row.get("n_probes", 0)))
        al += int(c.get("agree_learned", 0))
    return n, al, step


def _resolve_group_path(gi: int, groups_dir: Path) -> Path | None:
    for rel in (
        groups_dir / f"group_{gi:02d}.json",
        SHARDS / f"group_{gi:02d}.json",
        WORK_ROOT / f"group_{gi:02d}.json",
    ):
        if rel.is_file():
            return rel
    return None


def _shard_plan_pairs(gi: int) -> list[tuple[str, str]]:
    plan = json.loads(PLAN_PATH.read_text())
    return [(str(t), str(k)) for t, k in plan["groups"][gi]]


def _resolve_shard_path(tile: str, key: str, gi: int) -> Path:
    for name in (
        f"{tile}_{key}.json",
        f"g{gi:02d}_{tile}_{key}.json",
    ):
        p = SHARDS / name
        if p.is_file():
            return p
    return SHARDS / f"{tile}_{key}.json"


def _identity_errors_for_group(
    gi: int,
    doc: object,
    *,
    check_fasm: bool,
) -> list[str]:
    errs: list[str] = []
    pairs = _shard_plan_pairs(gi)
    work_root = WORK_ROOT if check_fasm else None

    if isinstance(doc, list):
        if len(doc) != len(pairs):
            errs.append(f"group_{gi:02d}: list len {len(doc)} want {len(pairs)} shard entries")
        for i, (exp_t, exp_k) in enumerate(pairs):
            if i >= len(doc):
                break
            row = doc[i]
            if not isinstance(row, dict):
                errs.append(f"group_{gi:02d}[{i}]: not a dict")
                continue
            errs.extend(
                check_shard_dict(
                    row,
                    expected_tile=exp_t,
                    expected_key=exp_k,
                    label=f"group_{gi:02d}[{i}]",
                    work_root=work_root,
                    check_fasm=check_fasm,
                )
            )
        return errs

    if not isinstance(doc, dict):
        return [f"group_{gi:02d}: unexpected JSON type"]

    if doc.get("shard_paths"):
        for ps in doc["shard_paths"]:
            p = Path(ps)
            if not p.is_file():
                alt = SHARDS / Path(ps).name
                p = alt if alt.is_file() else p
            errs.extend(
                check_shard_file(p, work_root=work_root, check_fasm=check_fasm)
            )
        return errs

    group_pairs = doc.get("group_pairs")
    per_key = doc.get("per_key")
    if group_pairs and per_key:
        for (exp_t, exp_k), row in zip(group_pairs, per_key, strict=False):
            if not isinstance(row, dict):
                continue
            errs.extend(
                check_shard_dict(
                    row,
                    expected_tile=str(exp_t),
                    expected_key=str(exp_k),
                    label=f"group_{gi:02d}:{exp_t}:{exp_k}",
                    work_root=work_root,
                    check_fasm=check_fasm,
                )
            )
        return errs

    per_key = doc.get("per_key")
    if per_key and not group_pairs:
        group_pairs = [[t, k] for t, k in pairs]
    if group_pairs and per_key:
        for (exp_t, exp_k), row in zip(group_pairs, per_key, strict=False):
            if not isinstance(row, dict):
                continue
            errs.extend(
                check_shard_dict(
                    row,
                    expected_tile=str(exp_t),
                    expected_key=str(exp_k),
                    label=f"group_{gi:02d}:per_key:{exp_t}:{exp_k}",
                    work_root=work_root,
                    check_fasm=check_fasm,
                )
            )

    shards = doc.get("shards") or []
    if shards and shards[0].get("status") == "pending":
        return errs
    for i, (exp_t, exp_k) in enumerate(pairs):
        p: Path | None = None
        if i < len(shards) and isinstance(shards[i], dict):
            row = shards[i]
            rp = row.get("result_path")
            if rp:
                cand = Path(rp)
                if not cand.is_file():
                    cand = ROOT / rp if (ROOT / rp).is_file() else SHARDS / cand.name
                if cand.is_file():
                    p = cand
            if p is not None:
                errs.extend(check_shard_file(p, work_root=work_root, check_fasm=check_fasm))
                continue
            if row.get("status") == "complete" and row.keys() <= {
                "tile",
                "key",
                "result_path",
                "status",
            }:
                p = _resolve_shard_path(exp_t, exp_k, gi)
                if p.is_file():
                    errs.extend(
                        check_shard_file(p, work_root=work_root, check_fasm=check_fasm)
                    )
                else:
                    errs.append(f"missing shard {exp_t}_{exp_k}")
                continue
            errs.extend(
                check_shard_dict(
                    row,
                    expected_tile=exp_t,
                    expected_key=exp_k,
                    label=f"group_{gi:02d}[{i}]",
                    work_root=work_root,
                    check_fasm=check_fasm,
                )
            )
            continue
        p = _resolve_shard_path(exp_t, exp_k, gi)
        if not p.is_file():
            errs.append(f"missing shard {exp_t}_{exp_k}")
            continue
        errs.extend(check_shard_file(p, work_root=work_root, check_fasm=check_fasm))
    return errs


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--groups-dir", type=Path, default=GROUPS)
    ap.add_argument("--expect", type=int, nargs="*", default=list(range(0, 16)))
    ap.add_argument("--probes-per-group", type=int, default=1024)
    ap.add_argument("--sample-y-step", type=int, default=1)
    ap.add_argument(
        "--skip-tile-key",
        action="store_true",
        help="Do not check shard tile/key identity (counts only).",
    )
    ap.add_argument(
        "--no-fasm",
        action="store_true",
        help="Skip routed.fasm tile spot-check when work/ exists.",
    )
    args = ap.parse_args()
    failures: list[str] = []
    identity_failures: list[str] = []
    for gi in args.expect:
        path = _resolve_group_path(gi, args.groups_dir)
        if path is None:
            failures.append(f"group_{gi:02d}: missing manifest")
            continue
        doc = json.loads(path.read_text())
        n, al, step = _group_totals(doc)
        if n == -1:
            failures.append(f"group_{gi:02d}: pending manifest")
            continue
        if step != args.sample_y_step:
            failures.append(f"group_{gi:02d}: sample_y_step={step} want {args.sample_y_step}")
        if n != args.probes_per_group or al != n:
            failures.append(
                f"group_{gi:02d}: n_probes={n} agree_learned={al} want {args.probes_per_group}"
            )
        if not args.skip_tile_key:
            id_errs = _identity_errors_for_group(
                gi, doc, check_fasm=not args.no_fasm
            )
            identity_failures.extend(id_errs)

    if failures:
        for f in failures:
            print(f, file=sys.stderr)
    if identity_failures:
        for f in identity_failures:
            print(f"identity: {f}", file=sys.stderr)
    if failures or identity_failures:
        return 1
    print(
        f"OK groups {args.expect} ({args.probes_per_group} probes, step {args.sample_y_step}, tile/key checked)"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())