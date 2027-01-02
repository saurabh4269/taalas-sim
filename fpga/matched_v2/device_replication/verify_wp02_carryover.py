#!/usr/bin/env python3
"""Verify 5ac4cf6 device matrix synth closure matches WP02 acceptance SHA 0a5d430."""

from __future__ import annotations

import hashlib
import json
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
ACCEPT_SHA = "0a5d4304530de95c5bf3864ae9bb1c7e67f97eea"
MATRIX = ROOT / "results/matched_v2/device_replication/runs/wp02_single_slot_5ac4cf6/matrix_summary.json"
OUT_RECORD = ROOT / "results/matched_v2/qualification/wp02_carryover_5ac4cf6.json"

sys.path.insert(0, str(ROOT))


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def sha256_text(path: Path, *, normalize_svh: bool = False) -> str:
    text = path.read_text(encoding="utf-8", errors="replace")
    if normalize_svh and path.name == "word_hex.svh":
        lines = []
        for line in text.splitlines():
            if line.startswith("`define MATCHED_V2_WORD_HEX"):
                lines.append('`define MATCHED_V2_WORD_HEX "<normalized>"')
            else:
                lines.append(line)
        text = "\n".join(lines) + ("\n" if text.endswith("\n") else "")
    return hashlib.sha256(text.encode()).hexdigest()


def ensure_accept_worktree(dest: Path) -> Path:
    dest = dest.resolve()
    head = subprocess.run(
        ["git", "-C", str(dest), "rev-parse", "HEAD"],
        capture_output=True,
        text=True,
    )
    if head.returncode == 0 and head.stdout.strip() == ACCEPT_SHA:
        return dest
    if dest.exists():
        subprocess.run(["rm", "-rf", str(dest)], check=True)
    subprocess.run(
        ["git", "worktree", "add", "--detach", str(dest), ACCEPT_SHA],
        cwd=ROOT,
        check=True,
    )
    return dest


def regenerate(wt: Path, image: str, family: str, out_dir: Path) -> None:
    out_dir.mkdir(parents=True, exist_ok=True)
    subprocess.run(
        [
            sys.executable,
            "-m",
            "fpga.matched_v2.generator.generate",
            "--image",
            image,
            "--p",
            "8",
            "--family",
            family,
            "--out-dir",
            str(out_dir),
            "--source-commit",
            ACCEPT_SHA,
        ],
        cwd=wt,
        check=True,
    )


def synth_closure_hashes(
    *,
    manifest: dict,
    gen_dir: Path,
    rtl_root: Path,
) -> dict[str, str]:
    """Hashes for files actually listed in the archived synthesis manifest (synth input)."""
    out: dict[str, str] = {}
    for rel in manifest.get("generated") or []:
        name = Path(rel).name
        p = gen_dir / name
        if not p.is_file():
            out[f"generated/{name}"] = "missing"
            continue
        out[f"generated/{name}"] = sha256_text(p, normalize_svh=(name == "word_hex.svh"))
    for rtl in manifest.get("rtl") or []:
        name = Path(rtl).name
        src = rtl_root / "fpga/matched_v2/rtl" / name
        if not src.is_file():
            src = rtl_root / "fpga/rtl" / name
        out[f"rtl/{name}"] = sha256_file(src) if src.is_file() else "missing"
    return out


def main() -> int:
    rows = json.loads(MATRIX.read_text())
    with tempfile.TemporaryDirectory(prefix="wp02_accept_") as td:
        wt = ensure_accept_worktree(Path(td) / "worktree_accept")
        results = []
        all_ok = True
        ref_emit_ooc = sha256_file(wt / "fpga/matched_v2/generator/emit_ooc.py")
        ref_unit = sha256_file(wt / "fpga/matched_v2/rtl/matched_weight_unit.sv")
        for ent in rows:
            img, fam, seed = ent["image"], ent["family"], ent["seed"]
            attempt = Path(ent["receipt_path"]).parent.parent
            gen_dir = attempt / "gen"
            run_wt = attempt / "worktree"
            arch_man = json.loads((gen_dir / "synthesis_manifest.json").read_text())
            ref_dir = Path(td) / f"ref_{img}_{fam}"
            regenerate(wt, img, fam, ref_dir)
            arch_h = synth_closure_hashes(
                manifest=arch_man, gen_dir=gen_dir, rtl_root=run_wt if run_wt.is_dir() else wt
            )
            ref_h = synth_closure_hashes(manifest=arch_man, gen_dir=ref_dir, rtl_root=wt)
            cell_ok = arch_h == ref_h
            mism = [] if cell_ok else [k for k in sorted(set(arch_h) | set(ref_h)) if arch_h.get(k) != ref_h.get(k)]
            if not cell_ok:
                all_ok = False
            results.append(
                {
                    "image": img,
                    "family": fam,
                    "seed": seed,
                    "receipt_path": ent["receipt_path"],
                    "carryover_ok": cell_ok,
                    "mismatched_closure_keys": mism,
                    "synth_closure_sha256": arch_h if cell_ok else {"archived": arch_h, "reference_0a5d430": ref_h},
                }
            )

    payload = {
        "acceptance_git_sha": ACCEPT_SHA,
        "acceptance_emit_ooc_sha256": ref_emit_ooc,
        "acceptance_matched_weight_unit_sha256": ref_unit,
        "source_matrix": str(MATRIX.relative_to(ROOT)),
        "carryover_source_sha": rows[0].get("source_sha") if rows else None,
        "rule": "Synth-effective closure from archived synthesis_manifest.json vs regenerate at 0a5d430",
        "all_cells_carryover_ok": all_ok,
        "cells": results,
    }
    OUT_RECORD.parent.mkdir(parents=True, exist_ok=True)
    OUT_RECORD.write_text(json.dumps(payload, indent=2) + "\n")
    print(json.dumps({"all_ok": all_ok, "record": str(OUT_RECORD)}, indent=2))
    return 0 if all_ok else 1


if __name__ == "__main__":
    raise SystemExit(main())