#!/usr/bin/env python3
"""FASM → configuration frames diff; classify deltas as INIT/BRAM/LUT coefficient frames."""

from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.fasm_coefficient import (  # noqa: E402
    coefficient_map_from_fasm,
    patch_parent_fasm_from_donor_coefficients,
)
from fpga.matched_v2.reuse.fasm_mechanism import noninit_placement_kv_equal  # noqa: E402

PART = "xc7a200tsbg484-1"
INIT_FEATURE_RE = re.compile(
    r"(\.(?:INIT\d*|INITP?\d*|F\d+_INIT)|\.INIT\[|LUT\.INIT|RAMB.*\.INIT)",
    re.IGNORECASE,
)


def _fasm2frames(fasm: Path, *, out: Path, db_root: Path) -> None:
    import os

    env = os.environ.copy()
    openxc7 = ROOT / "env" / "openxc7.sh"
    prjxray = Path(
        os.environ.get(
            "PRJXRAY",
            "/nix/store/9d8r7i2cs9mwy2r97masmgm2yqsi2whv-prjxray-0.9.2",
        )
    )
    fasm_site = Path(
        "/nix/store/4ycq35ighvm51pqjnf1lyy466pbdviyb-python3.12-fasm/lib/python3.12/site-packages"
    )
    prjx_py = prjxray / "usr/share/python3"
    local_py = Path.home() / ".local/lib/python3.12/site-packages"
    py_paths = [p for p in (local_py, fasm_site, prjx_py) if p.is_dir()]
    env["PYTHONPATH"] = ":".join(str(p) for p in py_paths)
    script = prjxray / "usr/share/python3/prjxray/fasm2frames.py"
    cmd = (
        [sys.executable, str(script)]
        if script.is_file()
        else ["fasm2frames"]
    )
    proc = subprocess.run(
        [
            *cmd,
            "--part",
            PART,
            "--db-root",
            str(db_root),
            str(fasm),
        ],
        capture_output=True,
        text=True,
        check=False,
        cwd=str(ROOT),
        env=env,
    )
    if proc.returncode != 0:
        raise RuntimeError(f"fasm2frames failed: {proc.stderr[-2000:]}")
    out.write_text(proc.stdout)


def _frame_lines(path: Path) -> list[str]:
    return [ln.strip() for ln in path.read_text().splitlines() if ln.strip() and not ln.startswith("#")]


def _coeff_only_fasm_delta(parent: Path, patched: Path) -> dict[str, Any]:
    pmap = coefficient_map_from_fasm(parent)
    qmap = coefficient_map_from_fasm(patched)
    changed_keys = sorted(set(pmap) ^ set(qmap)) + sorted(
        k for k in set(pmap) & set(qmap) if pmap[k] != qmap[k]
    )
    initish = []
    routingish = []
    for k in changed_keys:
        if INIT_FEATURE_RE.search(k) or ".INIT" in k.upper():
            initish.append(k)
        else:
            routingish.append(k)
    return {
        "changed_fasm_keys": len(changed_keys),
        "init_or_bram_coeff_keys": len(initish),
        "non_coeff_routing_keys": len(routingish),
        "non_coeff_routing_key_sample": routingish[:8],
        "noninit_placement_kv_equal": noninit_placement_kv_equal(parent, patched),
    }


def audit_pair(
    *,
    parent_fasm: Path,
    donor_fasm: Path,
    patched_fasm: Path,
    work: Path,
    db_root: Path,
) -> dict[str, Any]:
    work.mkdir(parents=True, exist_ok=True)
    parent_frames = work / "parent.frames"
    patched_frames = work / "patched.frames"
    _fasm2frames(parent_fasm, out=parent_frames, db_root=db_root)
    _fasm2frames(patched_fasm, out=patched_frames, db_root=db_root)
    pl = _frame_lines(parent_frames)
    ql = _frame_lines(patched_frames)
    diffs: list[tuple[int, str, str]] = []
    for i, (a, b) in enumerate(zip(pl, ql, strict=False)):
        if a != b:
            diffs.append((i, a, b))
    if len(pl) != len(ql):
        for j in range(min(len(pl), len(ql)), max(len(pl), len(ql))):
            diffs.append((j, pl[j] if j < len(pl) else "", ql[j] if j < len(ql) else ""))
    coeff = _coeff_only_fasm_delta(parent_fasm, patched_fasm)
    all_initish = coeff["non_coeff_routing_keys"] == 0 and coeff["noninit_placement_kv_equal"]
    return {
        "label": "measured_eda",
        "parent_fasm": str(parent_fasm),
        "patched_fasm": str(patched_fasm),
        "frame_line_count_parent": len(pl),
        "frame_line_count_patched": len(ql),
        "differing_frame_lines": len(diffs),
        "fasm_delta": coeff,
        "all_deltas_init_or_bram_coeff_only": all_initish,
        "differing_frame_sample": [
            {"index": i, "parent": a[:120], "patched": b[:120]} for i, a, b in diffs[:5]
        ],
    }


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--parent-run", type=Path, required=True)
    ap.add_argument("--donor-run", type=Path, required=True)
    ap.add_argument("--work-dir", type=Path, required=True)
    ap.add_argument(
        "--prjxray-db",
        type=Path,
        default=None,
        help="artix7 database root (default: PRJXRAY_DB_DIR or nix prjxray)",
    )
    ap.add_argument("--out", type=Path, required=True)
    args = ap.parse_args()

    import os

    openxc7 = ROOT / "env" / "openxc7.sh"
    prjxray_db_dir = os.environ.get("PRJXRAY_DB_DIR")
    if openxc7.is_file() and not prjxray_db_dir:
        for line in openxc7.read_text().splitlines():
            if line.startswith("export PRJXRAY_DB_DIR="):
                prjxray_db_dir = line.split("=", 1)[1].strip().strip('"')
    db = args.prjxray_db
    if db is None:
        if prjxray_db_dir:
            db = Path(prjxray_db_dir) / "artix7"
        else:
            db = Path("/nix/store/9d8r7i2cs9mwy2r97masmgm2yqsi2whv-prjxray-0.9.2/database/artix7")
    parent_run = args.parent_run.resolve()
    donor_run = args.donor_run.resolve()
    patched = args.work_dir / "patched.fasm"
    patch_parent_fasm_from_donor_coefficients(
        parent_run / "routed.fasm",
        donor_run / "routed.fasm",
        patched,
    )
    rep = audit_pair(
        parent_fasm=parent_run / "routed.fasm",
        donor_fasm=donor_run / "routed.fasm",
        patched_fasm=patched,
        work=args.work_dir,
        db_root=db,
    )
    doc = {
        "schema": "matched_v2_bitstream_frame_audit_v1",
        "recorded_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        **rep,
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(doc, indent=2, sort_keys=True) + "\n")
    print(json.dumps({"wrote": str(args.out), **{k: rep[k] for k in ("differing_frame_lines", "all_deltas_init_or_bram_coeff_only")}}))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())