#!/usr/bin/env python3
"""WP09 intervention cell with bound resolved_sources (paired with run_bound_from_gen.sh)."""

from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys
from pathlib import Path

WP02 = "0a5d4304530de95c5bf3864ae9bb1c7e67f97eea"
CHIPDB = "/nix/store/aikwnf09py87fy07w2mciwbncncx9cy5-nextpnr-xilinx-chipdb-1.0.0/xc7a200tsbg484.bin"
YOSYS_BIN = "/home/ubuntu/taalas-ws/yosys-nix/bin"


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--repo", type=Path, required=True)
    ap.add_argument("--out-root", type=Path, required=True)
    ap.add_argument("--attempt-id", required=True)
    ap.add_argument("--family", default="init_p")
    ap.add_argument("--intervention-variant", default="rearranged_synthetic")
    args = ap.parse_args()
    repo = args.repo.resolve()
    sys.path.insert(0, str(repo))
    os.environ["COORDINATOR_ROOT"] = str(repo)

    from fpga.matched_v2.generator.emit_cell import emit_one_cell

    cell_dir = (args.out_root / "intervention_t16_p8_s7" / args.attempt_id).resolve()
    attempt_dir = (cell_dir / "attempt").resolve()
    wt = attempt_dir / "worktree"
    subprocess.run(["git", "-C", str(repo), "worktree", "add", "--detach", "-f", str(wt), WP02], check=True)
    gen_dir = (wt / ".matched_v2_gen" / args.attempt_id).resolve()
    gen_dir.mkdir(parents=True, exist_ok=True)
    os.environ["SYNTH_REPO_ROOT"] = str(wt)
    meta = emit_one_cell(
        image="t16",
        p=8,
        family=args.family,
        out_dir=gen_dir,
        source_commit=WP02,
        intervention_variant=args.intervention_variant,
    )

    openxc7 = repo / "env/openxc7.sh"
    if not openxc7.is_file():
        openxc7 = Path("/agent/repos/taalas-sim-wp03/env/openxc7.sh")
    proc_env = subprocess.run(["bash", "-c", f"source '{openxc7}' && env -0"], capture_output=True, check=True)
    env = os.environ.copy()
    for entry in proc_env.stdout.split(b"\0"):
        if b"=" in entry:
            k, _, v = entry.partition(b"=")
            env[k.decode()] = v.decode()
    env.update(
        {
            "WORKTREE_ROOT": str(wt),
            "COORDINATOR_ROOT": str(repo),
            "CELL_ATTEMPT_DIR": str(attempt_dir),
            "GEN_DIR": str(gen_dir),
            "MATCHED_FAMILY": args.family,
            "P": "8",
            "IMPLEMENTATION_SEED": "7",
            "S0_IMAGE_ID": "T16",
            "IMPLEMENTATION_ATTEMPT": args.attempt_id,
            "CANDIDATE_LABEL": "matched_v2_accepted_bound",
            "OPENXC7_ENV": str(openxc7),
            "CHIPDB": CHIPDB,
            "PATH": f"{YOSYS_BIN}:{env.get('PATH', '')}",
        }
    )
    script = repo / "fpga/matched_v2/runner/run_bound_from_gen.sh"
    proc = subprocess.run(["bash", str(script)], env=env, capture_output=True, text=True)
    receipt_path = None
    for line in reversed((proc.stdout or "").strip().splitlines()):
        line = line.strip()
        if line.endswith(".json") and "/" in line:
            receipt_path = Path(line)
            break
    row = {
        "scope": "intervention",
        "attempt_id": args.attempt_id,
        "attempt_dir": str(attempt_dir),
        "runner_exit": proc.returncode,
        "receipt_path": str(receipt_path) if receipt_path else None,
        "word_digest": meta.get("word_digest"),
        "loaded_memory_sha256": meta.get("loaded_memory_sha256"),
        "stderr_tail": (proc.stderr or "")[-3000:],
    }
    if proc.returncode == 0 and receipt_path and receipt_path.is_file():
        from eval.matched_v2.prospective.source_closure import validate_bound_core_receipt
        from eval.matched_v2.intervention_validation import validate_intervention_receipt

        doc = json.loads(receipt_path.read_text())
        row["validate_bound"] = validate_bound_core_receipt(doc)
        row["validate_intervention"] = validate_intervention_receipt(doc, path=receipt_path)
        ok = not row["validate_bound"] and not row["validate_intervention"]
        row["terminal_status"] = "qualified" if ok else "validate_failed"
    else:
        row["terminal_status"] = "failed"
    (cell_dir / "bound_cell_summary.json").write_text(json.dumps(row, indent=2) + "\n")
    if row["terminal_status"] != "qualified":
        print(proc.stderr, file=sys.stderr)
        print(json.dumps(row, indent=2))
        return 1
    print(json.dumps(row, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())