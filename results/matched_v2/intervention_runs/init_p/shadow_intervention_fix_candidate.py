#!/usr/bin/env python3
"""WP09 INIT-P intervention under fix_candidate_shadow (RTL pin from env)."""

from __future__ import annotations

import hashlib
import json
import os
import subprocess
import sys
from pathlib import Path

COORD = Path("/agent/repos/taalas-sim-wp03")
SHADOW = Path("/agent/repos/taalas-sim")
RTL_SHA = os.environ.get("MATCHED_RTL_SHA", "1266d14bad106f6367b400dde8422bce7d3ae787")
RUNNER_SHA = "fda3e11eb86a0b6cc8ac6129f098693903f9b9a9"
WP04_REF = "origin/cursor/fccm-matched-v2-wp04"
LABEL = os.environ.get("FIX_CANDIDATE_LABEL", "fix_candidate_shadow")
CHIPDB_SHA = os.environ.get("FIX_CANDIDATE_CHIPDB_SHA") or None
EXPECTED_REARRANGED_SHA = "6e4f0c74b2850356340eb1b0ecdbcce3095f8cc7900bbb154658d22f6bf2902c"
OUT = (
    SHADOW
    / "results/matched_v2/intervention_runs/init_p/fix_candidate_shadow/t16_p8_s7_rearranged_synthetic"
)

import importlib.util

_wp09_path = SHADOW / "results/matched_v2/intervention_runs/init_p/shadow_intervention_wp09.py"
_spec = importlib.util.spec_from_file_location("shadow_intervention_wp09", _wp09_path)
assert _spec and _spec.loader
wp09 = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(wp09)
wp09.RTL_SHA = RTL_SHA
emit_intervention_gen = wp09.emit_intervention_gen
load_rearranged_codes = wp09.load_rearranged_codes


def run_pipeline() -> dict:
    codes = load_rearranged_codes()
    attempt_dir = OUT / "attempt"
    gen_dir = attempt_dir / "gen"
    emit_intervention_gen(gen_dir, codes)
    wt = attempt_dir / "worktree"
    subprocess.run(
        ["git", "-C", str(COORD), "worktree", "add", "--detach", "-f", str(wt), RTL_SHA],
        check=True,
    )
    env = os.environ.copy()
    openxc7 = COORD / "env/openxc7.sh"
    proc_env = subprocess.run(
        ["bash", "-c", f"source '{openxc7}' && env -0"],
        capture_output=True,
        check=True,
    )
    for entry in proc_env.stdout.split(b"\0"):
        if b"=" in entry:
            k, _, v = entry.partition(b"=")
            env[k.decode()] = v.decode()
    sbg484 = "/nix/store/aikwnf09py87fy07w2mciwbncncx9cy5-nextpnr-xilinx-chipdb-1.0.0/xc7a200tsbg484.bin"
    yosys = "/home/ubuntu/taalas-ws/yosys-nix/bin"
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
            "PATH": f"{yosys}:{env.get('PATH', '')}",
            "IMPLEMENTATION_ATTEMPT": "fix_candidate_intervention_rearranged_s7",
        }
    )
    script = SHADOW / "results/matched_v2/intervention_runs/init_p/run_eda_from_gen.sh"
    proc = subprocess.run(["bash", str(script)], env=env, capture_output=True, text=True, check=False)
    (attempt_dir / "eda_stdout.log").write_text(proc.stdout)
    (attempt_dir / "eda_stderr.log").write_text(proc.stderr)
    receipt_path = proc.stdout.strip().splitlines()[-1] if proc.stdout.strip() else None
    receipt_data = {}
    if receipt_path and Path(receipt_path).is_file():
        receipt_data = json.loads(Path(receipt_path).read_text())
    terminal = {
        "schema": "matched_v2_shadow_terminal_v1",
        "scope": "intervention",
        "label": LABEL,
        "variant": "rearranged_synthetic",
        "terminal_status": "qualified" if proc.returncode == 0 else "failed",
        "nextpnr_exit": proc.returncode,
        "receipt_path": receipt_path,
        "nextpnr_fmax_mhz": receipt_data.get("routed_fmax_mhz"),
        "legal_route": receipt_data.get("route_legal"),
        "primitive_census": receipt_data.get("yosys_synth_cells"),
        "packed_lutx": receipt_data.get("slice_lutx"),
        "implementation_closure": {
            "label": LABEL,
            "rtl_commit": RTL_SHA,
            "rtl_branch": "codex/wp02-init-rom-replay",
            "generator_commit": RTL_SHA,
            "runner_commit": RUNNER_SHA,
            "wp04_manifest_ref": WP04_REF,
            "constraints": {"part": "xc7a200tsbg484-1", "period_ns": 10.0},
            "openxc7_flake_rev": "68a64b2137d6229599ae149f43c8dfa43235cd26",
            "chipdb_sha256": CHIPDB_SHA,
            "synthesis_recipe": "unchanged matched_v2 init_p (manual gen from WP04 stream)",
            "baseline_rtl_for_delta": "a2707890601b85bfd9ed3d2ec113faa1e48fdaf1",
        },
    }
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "terminal_receipt.json").write_text(json.dumps(terminal, indent=2) + "\n")
    return terminal


if __name__ == "__main__":
    print(json.dumps(run_pipeline(), indent=2))