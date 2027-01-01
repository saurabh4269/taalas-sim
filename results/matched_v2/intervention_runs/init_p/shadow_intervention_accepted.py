#!/usr/bin/env python3
"""WP09 INIT-P intervention at WP02 acceptance 0a5d430."""

from __future__ import annotations

import hashlib
import importlib.util
import json
import os
import subprocess
import sys
from pathlib import Path

COORD = Path("/agent/repos/taalas-sim")
REPO = Path("/agent/repos/taalas-sim")
RTL_SHA = os.environ.get("MATCHED_RTL_SHA", "0a5d4304530de95c5bf3864ae9bb1c7e67f97eea")
RUNNER_SHA = "fda3e11eb86a0b6cc8ac6129f098693903f9b9a9"
LABEL = "matched_v2_accepted"
OUT = REPO / "results/matched_v2/intervention_runs/init_p/matched_v2_accepted/t16_p8_s7_rearranged_synthetic"
WP04_REF = "origin/cursor/fccm-matched-v2-wp04"

_wp09 = REPO / "results/matched_v2/intervention_runs/init_p/shadow_intervention_wp09.py"
spec = importlib.util.spec_from_file_location("wp09", _wp09)
assert spec and spec.loader
wp09 = importlib.util.module_from_spec(spec)
spec.loader.exec_module(wp09)
wp09.RTL_SHA = RTL_SHA


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        for block in iter(lambda: fh.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def main() -> int:
    codes = wp09.load_rearranged_codes()
    attempt_dir = OUT / "attempt"
    gen_dir = attempt_dir / "gen"
    wp09.emit_intervention_gen(gen_dir, codes)
    top = gen_dir / "top_init_p_P8.sv"
    top_text = top.read_text()
    if "[7:0] req_tag" in top_text:
        raise SystemExit("intervention OOC top has 8-bit tags")
    if "[15:0] req_tag" not in top_text and not (
        "localparam int TAG_W = 16" in top_text and "[TAG_W-1:0] req_tag" in top_text
    ):
        raise SystemExit("intervention OOC top missing 16-bit tags")
    wt = attempt_dir / "worktree"
    subprocess.run(["git", "-C", str(COORD), "worktree", "add", "--detach", "-f", str(wt), RTL_SHA], check=True)
    openxc7 = COORD / "env/openxc7.sh"
    if not openxc7.is_file():
        openxc7 = Path("/agent/repos/taalas-sim-wp03/env/openxc7.sh")
    proc_env = subprocess.run(["bash", "-c", f"source '{openxc7}' && env -0"], capture_output=True, check=True)
    env = os.environ.copy()
    for entry in proc_env.stdout.split(b"\0"):
        if b"=" in entry:
            k, _, v = entry.partition(b"=")
            env[k.decode()] = v.decode()
    sbg484 = "/nix/store/aikwnf09py87fy07w2mciwbncncx9cy5-nextpnr-xilinx-chipdb-1.0.0/xc7a200tsbg484.bin"
    env.update(
        {
            "WORKTREE_ROOT": str(wt),
            "COORDINATOR_ROOT": str(COORD),
            "CELL_ATTEMPT_DIR": str(attempt_dir),
            "P": "8",
            "IMPLEMENTATION_SEED": "7",
            "S0_IMAGE_ID": "T16",
            "MATCHED_FAMILY": "init_p",
            "CANDIDATE_LABEL": LABEL,
            "OPENXC7_ENV": str(openxc7),
            "CHIPDB": sbg484,
            "PATH": f"/home/ubuntu/taalas-ws/yosys-nix/bin:{env.get('PATH', '')}",
            "IMPLEMENTATION_ATTEMPT": "matched_v2_accepted_intervention_s7",
        }
    )
    script = REPO / "results/matched_v2/intervention_runs/init_p/run_eda_from_gen.sh"
    proc = subprocess.run(["bash", str(script)], env=env, capture_output=True, text=True)
    receipt_path = proc.stdout.strip().splitlines()[-1] if proc.stdout.strip() else None
    receipt = json.loads(Path(receipt_path).read_text()) if receipt_path and Path(receipt_path).is_file() else {}
    res = receipt.get("resources") or {}
    terminal = {
        "schema": "matched_v2_accepted_terminal_v1",
        "scope": "intervention",
        "label": LABEL,
        "terminal_status": "qualified" if proc.returncode == 0 else "failed",
        "attempt_count": 1,
        "receipt_path": receipt_path,
        "nextpnr_fmax_mhz": res.get("routed_fmax_mhz"),
        "legal_route": (receipt.get("route") or {}).get("legal"),
        "implementation_closure": {
            "label": LABEL,
            "rtl_commit": RTL_SHA,
            "runner_commit": RUNNER_SHA,
            "wp04_manifest_ref": WP04_REF,
            "ooc_top_sha256": sha256_file(top),
        },
    }
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "terminal_receipt.json").write_text(json.dumps(terminal, indent=2) + "\n")
    if receipt_path and Path(receipt_path).is_file():
        (OUT / Path(receipt_path).name).write_text(Path(receipt_path).read_text())
    print(json.dumps(terminal, indent=2))
    return 0 if terminal["terminal_status"] == "qualified" else 1


if __name__ == "__main__":
    raise SystemExit(main())