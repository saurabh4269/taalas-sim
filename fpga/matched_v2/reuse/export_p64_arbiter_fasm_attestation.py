#!/usr/bin/env python3
"""Per-probe routed.fasm SHA256 + BRAM tile site lines for external attestation."""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
import tarfile
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from fpga.matched_v2.reuse.p64_arbiter_coverage import coverage_attestation  # noqa: E402
from fpga.matched_v2.reuse.p64_arbiter_shard_group import load_shard_plan, group_pairs  # noqa: E402
from fpga.matched_v2.reuse.p64_arbiter_shard_identity import (  # noqa: E402
    FASM_TILE,
    _shard_work_dirs,
)

WORK_ROOT = ROOT / "results/matched_v2/reuse/p64_arbiter_full"
PROBE_DIR = re.compile(r"probe_(INITP?_[0-9A-F]{2})_(\d+)$")


def _y_from_path(probe_dir: Path) -> int | None:
    m = PROBE_DIR.search(probe_dir.name)
    return int(m.group(2)) if m else None


def _key_from_path(probe_dir: Path) -> str | None:
    m = PROBE_DIR.search(probe_dir.name)
    return m.group(1) if m else None


def collect_probes(work_root: Path, tile: str, key: str) -> list[dict]:
    rows: list[dict] = []
    for base in _shard_work_dirs(work_root, tile, key):
        for probe in sorted(base.rglob("probe_*")):
            if not probe.is_dir():
                continue
            fasm = probe / "routed.fasm"
            if not fasm.is_file():
                continue
            raw = fasm.read_text()
            sites = sorted(set(FASM_TILE.findall(raw)))
            y = _y_from_path(probe)
            k = _key_from_path(probe) or key
            rows.append(
                {
                    "tile": tile,
                    "key": k,
                    "y": y,
                    "probe_dir": str(probe.relative_to(work_root)),
                    "fasm_sha256": hashlib.sha256(raw.encode()).hexdigest(),
                    "fasm_bytes": len(raw),
                    "bram_sites": sites,
                }
            )
    return rows


def bundle_tar(probes: list[dict], work_root: Path, out_tar: Path) -> None:
    out_tar.parent.mkdir(parents=True, exist_ok=True)
    with tarfile.open(out_tar, "w:xz") as tar:
        for row in probes:
            rel = row["probe_dir"]
            fasm = work_root / rel / "routed.fasm"
            if fasm.is_file():
                tar.add(fasm, arcname=f"{rel}/routed.fasm")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--work-root", type=Path, default=WORK_ROOT)
    ap.add_argument(
        "--out",
        type=Path,
        default=ROOT / "results/matched_v2/reuse/committed/p64_arbiter_fasm_attestation.json",
    )
    ap.add_argument(
        "--bundle-tar",
        type=Path,
        default=None,
        help="Optional .tar.xz of routed.fasm files (may be large; often a release asset)",
    )
    ap.add_argument("--plan", type=Path, default=WORK_ROOT / "shard_plan.json")
    args = ap.parse_args()
    plan = load_shard_plan(args.plan)
    all_probes: list[dict] = []
    cases: set[tuple[str, str]] = set()
    for gi in range(16):
        for tile, key in group_pairs(plan, gi):
            cases.add((tile, key))
            all_probes.extend(collect_probes(args.work_root, tile, key))
    all_probes.sort(key=lambda r: (r["tile"], r["key"], r["y"] if r["y"] is not None else -1))
    doc = {
        "schema": "p64_arbiter_fasm_attestation_v1",
        "label": "measured_eda",
        "generated_at": datetime.now(timezone.utc).isoformat(),
        "work_root": str(args.work_root.relative_to(ROOT)),
        "n_probes_indexed": len(all_probes),
        "coverage": coverage_attestation(n_walks=len(all_probes), n_cases=len(cases)),
        "probes": all_probes,
    }
    body = json.dumps(doc, indent=2, sort_keys=True) + "\n"
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(body)
    sha = hashlib.sha256(body.encode()).hexdigest()
    print(f"FASM_ATTESTATION_SHA256={sha} probes={len(all_probes)}")
    if args.bundle_tar and all_probes:
        bundle_tar(all_probes, args.work_root, args.bundle_tar)
        print(f"bundle={args.bundle_tar} bytes={args.bundle_tar.stat().st_size}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())