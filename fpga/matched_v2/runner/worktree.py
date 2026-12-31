#!/usr/bin/env python3
"""Private git worktree at a pinned SHA for isolated generation."""

from __future__ import annotations

import shutil
import subprocess
from pathlib import Path


def ensure_worktree(
    repo_root: Path,
    *,
    source_sha: str,
    dest: Path,
) -> Path:
    """Create or reuse a detached worktree at source_sha under dest."""
    dest = dest.resolve()
    if dest.is_dir() and (dest / ".git").exists() or (dest / "fpga").is_dir():
        head = subprocess.run(
            ["git", "-C", str(dest), "rev-parse", "HEAD"],
            capture_output=True,
            text=True,
            check=False,
        )
        if head.returncode == 0 and head.stdout.strip() == source_sha:
            return dest
        shutil.rmtree(dest)
    dest.parent.mkdir(parents=True, exist_ok=True)
    proc = subprocess.run(
        ["git", "-C", str(repo_root), "worktree", "add", "--detach", str(dest), source_sha],
        capture_output=True,
        text=True,
        check=False,
    )
    if proc.returncode != 0:
        raise RuntimeError(f"git worktree add failed: {proc.stderr or proc.stdout}")
    return dest


def remove_worktree(repo_root: Path, path: Path) -> None:
    if not path.is_dir():
        return
    subprocess.run(
        ["git", "-C", str(repo_root), "worktree", "remove", "--force", str(path)],
        capture_output=True,
        check=False,
    )