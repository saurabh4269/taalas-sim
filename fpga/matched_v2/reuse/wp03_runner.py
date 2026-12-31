#!/usr/bin/env python3
"""Invoke WP03 matched_v2 runner (fda3e11) with cloud openXC7 toolchain."""

from __future__ import annotations

import json
import os
import subprocess
import sys
from pathlib import Path
from typing import Any

EXT2_ROOT = Path(__file__).resolve().parents[3]
WP03_SHA = "fda3e11eb86a0b6cc8ac6129f098693903f9b9a9"
WP03_WORKTREE = Path(os.environ.get("WP03_WORKTREE", "/tmp/wp03-fda3e11"))
YOSYS_NIX = Path(os.environ.get("YOSYS_NIX", "/home/ubuntu/taalas-ws/yosys-nix"))

FEASIBILITY_P = 8
FEASIBILITY_SEED = 7


def ensure_wp03_worktree() -> Path:
    if not (WP03_WORKTREE / "fpga/matched_v2/runner/run_matched_cell.sh").is_file():
        subprocess.run(
            ["git", "worktree", "add", str(WP03_WORKTREE), WP03_SHA],
            cwd=EXT2_ROOT,
            check=True,
        )
    env_dir = WP03_WORKTREE / "env"
    env_dir.mkdir(exist_ok=True)
    src_oc = EXT2_ROOT / "env" / "openxc7.sh"
    dst_oc = env_dir / "openxc7.sh"
    if src_oc.is_file() and (not dst_oc.exists() or src_oc.read_text() != dst_oc.read_text()):
        dst_oc.write_text(src_oc.read_text())
    return WP03_WORKTREE


def toolchain_env() -> dict[str, str]:
    ensure_wp03_worktree()
    env = os.environ.copy()
    if YOSYS_NIX.joinpath("bin/yosys").is_file():
        env["PATH"] = f"{YOSYS_NIX}/bin:" + env.get("PATH", "")
    env["OPENXC7_ENV"] = str(WP03_WORKTREE / "env/openxc7.sh")
    env["PYTHONPATH"] = str(WP03_WORKTREE) + (":" + env["PYTHONPATH"] if env.get("PYTHONPATH") else "")
    # SBG484 OOC cohort (Nexys Video), not default FBG676 in openxc7.sh.
    proc = subprocess.run(
        ["bash", "-lc", f"source {env['OPENXC7_ENV']} && echo $ARTIX7_CHIPDB"],
        capture_output=True,
        text=True,
        check=False,
    )
    artix = proc.stdout.strip().splitlines()[-1] if proc.stdout.strip() else ""
    if artix:
        env["CHIPDB"] = f"{artix}/xc7a200tsbg484.bin"
    return env


def attempt_dir_for(
    out_root: Path,
    image_id: str,
    family: str,
    attempt_id: str,
    *,
    p: int = FEASIBILITY_P,
    seed: int = FEASIBILITY_SEED,
) -> Path:
    cell_id = f"{image_id}_OP_{family}_P{p}::seed{seed}"
    return out_root / cell_id.replace("::", "__") / attempt_id


def run_wp03_single(
    *,
    image_id: str,
    family: str,
    out_root: Path,
    attempt_id: str,
    candidate_label: str = "EXT2 coefficient-reuse feasibility",
    p: int = FEASIBILITY_P,
    seed: int = FEASIBILITY_SEED,
) -> dict[str, Any]:
    """Run one matched_v2 cell via WP03 CLI; return status_summary fields + paths."""
    wt = ensure_wp03_worktree()
    out_abs = out_root if out_root.is_absolute() else (EXT2_ROOT / out_root).resolve()
    out_abs.mkdir(parents=True, exist_ok=True)
    env = toolchain_env()
    cmd = [
        sys.executable,
        "-m",
        "fpga.matched_v2.runner.cli",
        "run-single",
        "--source-sha",
        WP03_SHA,
        "--image",
        image_id,
        "--family",
        family,
        "--p",
        str(p),
        "--seed",
        str(seed),
        "--attempt-id",
        attempt_id,
        "--candidate-label",
        candidate_label,
        "--out-root",
        str(out_abs),
    ]
    proc = subprocess.run(cmd, cwd=wt, env=env, capture_output=True, text=True)
    adir = attempt_dir_for(out_abs, image_id, family, attempt_id, p=p, seed=seed)
    summary_path = adir / "status_summary.json"
    summary: dict[str, Any] = {}
    if summary_path.is_file():
        summary = json.loads(summary_path.read_text())
    stages = {s["name"]: s for s in summary.get("stages", [])}
    yosys_s = stages.get("yosys", {}).get("wall_s")
    nxt_s = stages.get("nextpnr", {}).get("wall_s")
    impl_wall = None
    if yosys_s is not None and nxt_s is not None:
        impl_wall = float(yosys_s) + float(nxt_s)
    return {
        "image_id": image_id,
        "family": family,
        "wp03_sha": WP03_SHA,
        "closure": "matched_v2",
        "attempt_dir": str(adir),
        "exit_code": proc.returncode,
        "terminal_status": summary.get("terminal_status"),
        "yosys": stages.get("yosys", {}),
        "nextpnr": stages.get("nextpnr", {}),
        "implementation_wall_s": impl_wall,
        "implementation_wall_s_label": "measured_eda",
        "receipt_path": summary.get("receipt_path"),
        "label": "measured_eda" if summary.get("terminal_status") == "qualified" else "unverified",
        "cli_stdout_tail": (proc.stdout or "")[-2000:],
        "cli_stderr_tail": (proc.stderr or "")[-2000:],
    }