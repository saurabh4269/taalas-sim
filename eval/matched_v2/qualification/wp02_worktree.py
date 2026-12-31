"""Read-only WP02 RTL/sim checkout at pinned release candidate."""

from __future__ import annotations

import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]


def ensure_wp02_worktree(sha: str) -> Path:
    wt = ROOT / "runs" / "matched_v2" / "wp02_worktree"
    if (wt / "fpga/matched_v2/rtl/matched_weight_unit.sv").is_file():
        head = subprocess.check_output(
            ["git", "-C", str(wt), "rev-parse", "HEAD"], text=True
        ).strip()
        if head.startswith(sha[:8]) or sha.startswith(head[:8]):
            return wt
    wt.parent.mkdir(parents=True, exist_ok=True)
    if wt.is_dir():
        subprocess.run(["git", "-C", str(ROOT), "worktree", "remove", "-f", str(wt)], check=False)
    subprocess.run(
        ["git", "-C", str(ROOT), "worktree", "add", "--detach", str(wt), sha],
        check=True,
    )
    return wt


def wp02_env(worktree: Path) -> dict[str, str]:
    env = dict(os.environ)
    env["PYTHONPATH"] = str(worktree) + os.pathsep + str(ROOT)
    return env