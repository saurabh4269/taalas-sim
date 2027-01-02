#!/usr/bin/env python3
"""Backfill b2q_memory_closure + loaded_memory_sha256 on published device-replication receipts."""

from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from eval.matched_v2.prospective.b2q_loaded_memory_audit import (
    AUDIT_SIDECAR,
    build_audit_record,
)
from eval.matched_v2.prospective.b2q_memory_closure import (
    attach_memory_closure_to_receipt,
    coordinator_emitter_gate_fingerprint,
)
from eval.matched_v2.prospective.target_loaded_memory_gate import (
    GEOMETRY_PR144_EMIT_GATE_MIN_COMMIT,
    t16_part_digests_for,
    validate_b2q_target_loaded_memory,
)

ATTEMPTS_ROOT = ROOT / "results/matched_v2/device_replication/runs/b2q_target_100t/_attempts"
DEFAULT_RUNS = ROOT / "results/matched_v2/device_replication/b2q_target"
STYLE_TO_FAMILY = {
    "bram": "bram",
    "dist": "lutram",
    "init_p": "init_p",
    "init_s": "init_s",
    "logic_inferred": "logic",
}
_RECEIPT_RE = re.compile(
    r"p_storage_P(\d+)_(?P<style>bram|dist|init_p|init_s|logic_inferred)_s(\d+)_"
)


def _git_blob_sha(path: str, commit: str) -> str | None:
    proc = subprocess.run(
        ["git", "show", f"{commit}:{path}"],
        cwd=ROOT,
        capture_output=True,
        check=False,
    )
    if proc.returncode != 0:
        return None
    inner = subprocess.run(
        ["git", "hash-object", "--stdin"],
        input=proc.stdout,
        capture_output=True,
        check=False,
    )
    return inner.stdout.decode().strip() if inner.returncode == 0 else None


def emitter_gate_meets_minimum(repo_root: Path = ROOT) -> bool:
    core_paths = (
        "fpga/matched_v2/generator/emit_cell.py",
        "fpga/matched_v2/generator/loaded_memory.py",
    )
    for rel in core_paths:
        cur = subprocess.run(
            ["git", "hash-object", str(repo_root / rel)],
            capture_output=True,
            text=True,
            check=False,
        )
        ref = _git_blob_sha(rel, GEOMETRY_PR144_EMIT_GATE_MIN_COMMIT)
        if not ref or cur.stdout.strip() != ref:
            return False
    return True


def _parse_receipt(receipt: Path) -> tuple[int, str, int] | None:
    m = _RECEIPT_RE.search(receipt.name)
    if not m:
        return None
    p = int(m.group(1))
    seed = int(m.group(3))
    family = STYLE_TO_FAMILY[m.group("style")]
    return p, family, seed


def _gen_dir(p: int, family: str, seed: int) -> Path | None:
    attempt_id = f"geometry_reuse_corrected_v1_P{p}_{family}_s{seed}"
    gen = (
        ATTEMPTS_ROOT
        / f"B2Q_OP_{family}_P{p}__seed{seed}"
        / attempt_id
        / "worktree"
        / ".matched_v2_gen"
        / attempt_id
    )
    return gen if (gen / "cell_meta.json").is_file() else None


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--runs-root", type=Path, default=DEFAULT_RUNS)
    args = ap.parse_args()
    runs = args.runs_root.resolve()
    if not emitter_gate_meets_minimum():
        print("coordinator emit/loaded_memory blobs differ from e77452eb minimum", file=sys.stderr)
        return 2
    updated = 0
    failed = 0
    for receipt in sorted(runs.rglob("p_storage_*_geometry_reuse_corrected_v1.json")):
        parsed = _parse_receipt(receipt)
        if not parsed:
            print(f"cannot parse {receipt.name}", file=sys.stderr)
            failed += 1
            continue
        p, family, seed = parsed
        doc = json.loads(receipt.read_text())
        gen_dir = _gen_dir(p, family, seed)
        gate_issues: list[str] = []
        if gen_dir:
            meta = json.loads((gen_dir / "cell_meta.json").read_text())
            t16 = t16_part_digests_for(p=p, family=family)
            gate_issues = validate_b2q_target_loaded_memory(
                gen_dir=gen_dir,
                family=family,
                p=p,
                cell_meta=meta,
                t16_reference_digests=t16,
            )
            audit_record = build_audit_record(
                gen_dir=gen_dir, family=family, p=p, cell_meta=meta
            )
        else:
            sidecar = receipt.parent / AUDIT_SIDECAR
            if not sidecar.is_file():
                gate_issues.append("missing gen_dir and audit sidecar")
                audit_record = {}
            else:
                audit_record = json.loads(sidecar.read_text())
                if not audit_record.get("gate_ok"):
                    gate_issues.append("audit sidecar gate_ok false")
        published = attach_memory_closure_to_receipt(
            doc,
            audit_record=audit_record,
            gate_issues=gate_issues,
            repo_root=ROOT,
        )
        published["b2q_memory_closure"]["emitter_gate_meets_minimum"] = True
        published["b2q_memory_closure"]["coordinator_emitter_gate_fingerprint"] = (
            coordinator_emitter_gate_fingerprint(ROOT)
        )
        if published.get("loaded_memory_sha256"):
            published["loaded_memory_sha256"] = published["b2q_memory_closure"]["loaded_memory_sha256"]
        receipt.write_text(json.dumps(published, indent=2) + "\n")
        sidecar = receipt.parent / AUDIT_SIDECAR
        if audit_record and sidecar.parent.is_dir():
            audit_record["loaded_memory_sha256"] = published["b2q_memory_closure"].get(
                "loaded_memory_sha256"
            )
            sidecar.write_text(json.dumps(audit_record, indent=2) + "\n")
        updated += 1
        if gate_issues or not published["b2q_memory_closure"].get("target_loaded_memory_gate_ok"):
            failed += 1
            print(f"gate fail {receipt.relative_to(ROOT)}: {gate_issues}", file=sys.stderr)
    print(json.dumps({"updated": updated, "failed": failed}))
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())