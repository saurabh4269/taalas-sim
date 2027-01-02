#!/usr/bin/env python3
"""Invoke WP03 matched_v2 runner (fda3e11) with cloud openXC7 toolchain."""

from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys
from pathlib import Path
from typing import Any

EXT2_ROOT = Path(__file__).resolve().parents[3]
DEFAULT_RUNNER_SHA = "fda3e11eb86a0b6cc8ac6129f098693903f9b9a9"  # WP03 runner CLI + scripts
DEFAULT_WP03_SHA = DEFAULT_RUNNER_SHA
DRY_RUN_WP02_SHA = os.environ.get(
    "WP02_DRY_RUN_SHA",
    "1266d14bad106f6367b400dde8422bce7d3ae787",
)  # codex/wp02-init-rom-replay @ 1266d14 (pre-acceptance)
SINGLE_SLOT_WP02_SHA = os.environ.get(
    "WP02_SINGLE_SLOT_SHA",
    "5ac4cf63f32954251e6b462a64df86587f4fdaa5",
)  # codex/wp02-single-slot @ 5ac4cf6
WP02_ACCEPTANCE_SHA = os.environ.get(
    "WP02_ACCEPTANCE_SHA",
    "0a5d4304530de95c5bf3864ae9bb1c7e67f97eea",
)  # cursor/fccm-matched-v2-wp02 @ 0a5d430 (PR #147)


def active_wp03_sha() -> str:
    raw = os.environ.get("WP03_SOURCE_SHA", os.environ.get("WP03_SHA", DEFAULT_WP03_SHA))
    return raw.strip()


def runner_sha() -> str:
    return os.environ.get("WP03_RUNNER_SHA", DEFAULT_RUNNER_SHA).strip()


def worktree_for_sha(sha: str, *, prefix: str = "wp03") -> Path:
    short = sha.strip()[:12]
    override = os.environ.get("WP03_WORKTREE")
    if override and prefix == "wp03-runner" and sha.strip() == runner_sha():
        return Path(override)
    if override and prefix == "wp03" and sha.strip() in (DEFAULT_WP03_SHA, os.environ.get("WP03_SHA", "")):
        return Path(override)
    return Path(os.environ.get("WP03_WORKTREE_BASE", "/tmp")) / f"{prefix}-{short}"


WP03_SHA = active_wp03_sha()
WP03_WORKTREE = worktree_for_sha(runner_sha(), prefix="wp03-runner")
YOSYS_NIX = Path(os.environ.get("YOSYS_NIX", "/home/ubuntu/taalas-ws/yosys-nix"))

FEASIBILITY_P = 8
FEASIBILITY_SEED = 7


def _git_worktree_add(dest: Path, rev: str) -> None:
    dest = dest.resolve()
    marker = dest / "fpga/matched_v2/runner/cli.py"
    if marker.is_file():
        head = subprocess.run(
            ["git", "-C", str(dest), "rev-parse", "HEAD"],
            capture_output=True,
            text=True,
            check=False,
        )
        if head.returncode == 0 and head.stdout.strip() == rev:
            return
    if dest.is_dir():
        subprocess.run(
            ["git", "worktree", "remove", "--force", str(dest)],
            cwd=EXT2_ROOT,
            capture_output=True,
            check=False,
        )
        if dest.is_dir():
            shutil.rmtree(dest, ignore_errors=True)
    subprocess.run(
        ["git", "worktree", "add", "--detach", str(dest), rev],
        cwd=EXT2_ROOT,
        check=True,
    )


def sync_matched_v2_generator_closure(coordinator: Path, runner_wt: Path) -> None:
    """Overlay coordinator matched_v2 generator/rtl/runner onto runner checkout."""
    for part in ("generator", "rtl", "runner"):
        src = coordinator / "fpga/matched_v2" / part
        dst = runner_wt / "fpga/matched_v2" / part
        if src.is_dir():
            shutil.copytree(src, dst, dirs_exist_ok=True)
    eval_src = coordinator / "eval"
    eval_dst = runner_wt / "eval"
    if eval_src.is_dir():
        shutil.copytree(eval_src, eval_dst, dirs_exist_ok=True)


def ensure_runner_worktree() -> Path:
    """Checkout with WP03 runner; RTL/generator pin is per-cell via --source-sha."""
    pin = runner_sha()
    wt = worktree_for_sha(pin, prefix="wp03-runner")
    if not (wt / "fpga/matched_v2/runner/cli.py").is_file():
        _git_worktree_add(wt, pin)
    env_dir = wt / "env"
    env_dir.mkdir(exist_ok=True)
    src_oc = EXT2_ROOT / "env" / "openxc7.sh"
    dst_oc = env_dir / "openxc7.sh"
    if src_oc.is_file() and (not dst_oc.exists() or src_oc.read_text() != dst_oc.read_text()):
        dst_oc.write_text(src_oc.read_text())
    return wt


def toolchain_env(sha: str | None = None) -> dict[str, str]:
    wt = ensure_runner_worktree()
    env = os.environ.copy()
    if YOSYS_NIX.joinpath("bin/yosys").is_file():
        env["PATH"] = f"{YOSYS_NIX}/bin:" + env.get("PATH", "")
    env["OPENXC7_ENV"] = str(wt / "env/openxc7.sh")
    py_paths = [str(EXT2_ROOT), str(wt)]
    venv_site = EXT2_ROOT / ".venv/lib/python3.12/site-packages"
    if venv_site.is_dir():
        py_paths.append(str(venv_site))
    env["PYTHONPATH"] = ":".join(py_paths) + (
        ":" + env["PYTHONPATH"] if env.get("PYTHONPATH") else ""
    )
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
    source_sha: str | None = None,
) -> dict[str, Any]:
    """Run one matched_v2 cell via WP03 CLI; return status_summary fields + paths."""
    pin = (source_sha or active_wp03_sha()).strip()
    wt = ensure_runner_worktree()
    sync_matched_v2_generator_closure(EXT2_ROOT, wt)
    out_abs = out_root if out_root.is_absolute() else (EXT2_ROOT / out_root).resolve()
    out_abs.mkdir(parents=True, exist_ok=True)
    env = toolchain_env(pin)
    cmd = [
        sys.executable,
        "-m",
        "fpga.matched_v2.runner.cli",
        "run-single",
        "--source-sha",
        pin,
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
    env["COORDINATOR_ROOT"] = str(EXT2_ROOT.resolve())
    if os.environ.get("MATCHED_SYNTH_PROFILE"):
        env["MATCHED_SYNTH_PROFILE"] = os.environ["MATCHED_SYNTH_PROFILE"]
    # cwd must be coordinator: Python prepends cwd to sys.path for -m, which would
    # shadow eval/ and other coordinator-only packages if cwd were the runner wt.
    proc = subprocess.run(cmd, cwd=str(EXT2_ROOT.resolve()), env=env, capture_output=True, text=True)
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
        "wp03_sha": pin,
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