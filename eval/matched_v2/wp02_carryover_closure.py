#!/usr/bin/env python3
"""Byte-compare synthesized closure: candidate gen dirs vs acceptance-commit generator."""

from __future__ import annotations

import argparse
import hashlib
import json
import shutil
import subprocess
import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[2]


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def manifest_sources(manifest: dict[str, Any], *, dynamic: bool) -> list[tuple[str, Path]]:
    """Return (logical_name, path) for each synthesized .sv/.svh in closure."""
    mdir = Path(manifest["_manifest_dir"])
    family = manifest["family"]
    p = manifest["p"]
    out: list[tuple[str, Path]] = []
    for pth in manifest.get("generated") or []:
        path = Path(pth)
        if not path.is_file():
            path = mdir / Path(pth).name
        if path.suffix not in (".sv", ".svh"):
            continue
        name = path.name
        if dynamic:
            if name == f"top_{family}_P{p}.sv":
                continue
            if name == f"top_{family}_P{p}_dynready.sv":
                name = f"top_{family}_P{p}.sv"
        else:
            if name.endswith("_dynready.sv"):
                continue
        out.append((name, path))
    for pth in manifest.get("rtl") or []:
        path = Path(pth)
        out.append((f"rtl/{path.name}", path))
    return out


def closure_hashes(manifest_path: Path, *, dynamic: bool) -> dict[str, str]:
    manifest = json.loads(manifest_path.read_text())
    manifest["_manifest_dir"] = str(manifest_path.parent)
    return {k: sha256_file(v) for k, v in manifest_sources(manifest, dynamic=dynamic)}


def regenerate_at_acceptance(
    worktree: Path,
    accept_sha: str,
    out_dir: Path,
    *,
    image: str,
    p: int,
    family: str,
) -> None:
    out_dir = out_dir.resolve()
    out_dir.mkdir(parents=True, exist_ok=True)
    subprocess.run(
        [
            sys.executable,
            "-m",
            "fpga.matched_v2.generator.generate",
            "--image",
            image,
            "--p",
            str(p),
            "--family",
            family,
            "--out-dir",
            str(out_dir),
            "--source-commit",
            accept_sha,
        ],
        cwd=worktree,
        check=True,
    )


def compare_cell(
    worktree: Path,
    accept_sha: str,
    candidate_dir: Path,
    regen_dir: Path,
) -> dict[str, Any]:
    meta = json.loads((candidate_dir / "cell_meta.json").read_text())
    dynamic = meta.get("ooc_rsp_mode") == "dynamic_ready"
    cand_h = closure_hashes(candidate_dir / "synthesis_manifest.json", dynamic=dynamic)

    if regen_dir.exists():
        shutil.rmtree(regen_dir)
    regenerate_at_acceptance(
        worktree,
        accept_sha,
        regen_dir,
        image=str(meta["image"]).lower(),
        p=int(meta["p"]),
        family=str(meta["family"]),
    )
    acc_h = closure_hashes(regen_dir / "synthesis_manifest.json", dynamic=dynamic)

    keys = sorted(set(cand_h) | set(acc_h))
    mismatches = [
        {
            "file": k,
            "candidate_sha256": cand_h.get(k),
            "acceptance_sha256": acc_h.get(k),
        }
        for k in keys
        if cand_h.get(k) != acc_h.get(k)
    ]
    return {
        "cell": candidate_dir.name,
        "ooc_rsp_mode": meta.get("ooc_rsp_mode", "tied_high"),
        "candidate_source_commit": meta.get("source_commit"),
        "carryover_ok": len(mismatches) == 0,
        "acceptance_closure_sha256": acc_h,
        "mismatches": mismatches,
    }


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--accept-sha", required=True)
    ap.add_argument("--worktree", type=Path, required=True)
    ap.add_argument("--candidate-gen", type=Path, action="append", required=True)
    ap.add_argument("--regen-root", type=Path, required=True)
    ap.add_argument("--out", type=Path, required=True)
    args = ap.parse_args()

    rows = []
    for gen_root in args.candidate_gen:
        for cell_dir in sorted(gen_root.iterdir()):
            if not cell_dir.is_dir() or not (cell_dir / "synthesis_manifest.json").is_file():
                continue
            regen = args.regen_root / gen_root.name / cell_dir.name
            rows.append(compare_cell(args.worktree, args.accept_sha, cell_dir, regen))

    doc = {
        "schema_version": "matched_v2_wp02_carryover_closure_v1",
        "acceptance_sha": args.accept_sha,
        "worktree": str(args.worktree),
        "candidate_gen_roots": [str(p) for p in args.candidate_gen],
        "carry_over_rule": (
            "5ac4cf6 Vivado receipts count toward matched_v2_accepted only if generated OOC "
            "top and every synthesized source are byte-identical to 0a5d430 generator output."
        ),
        "all_carryover_ok": all(r["carryover_ok"] for r in rows),
        "cells": rows,
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(doc, indent=2) + "\n")
    n_ok = sum(1 for r in rows if r["carryover_ok"])
    print(json.dumps({"out": str(args.out), "ok": n_ok, "total": len(rows)}, indent=2))


if __name__ == "__main__":
    main()