#!/usr/bin/env python3
"""Guard active P64 arbiter work trees from accidental cleanup."""

from __future__ import annotations

import os
import signal
import subprocess
from pathlib import Path

LOCK_NAME = ".p64_arbiter_active"


def write_work_lock(work_dir: Path, *, label: str) -> Path:
    work_dir = work_dir.resolve()
    work_dir.mkdir(parents=True, exist_ok=True)
    lock = work_dir / LOCK_NAME
    lock.write_text(f"pid={os.getpid()}\nlabel={label}\n")
    return lock


def _pid_alive(pid: int) -> bool:
    if pid <= 0:
        return False
    try:
        os.kill(pid, 0)
    except OSError:
        return False
    return True


def work_dir_is_active(work_dir: Path) -> bool:
    work_dir = work_dir.resolve()
    lock = work_dir / LOCK_NAME
    if lock.is_file():
        for line in lock.read_text().splitlines():
            if line.startswith("pid="):
                try:
                    if _pid_alive(int(line.split("=", 1)[1])):
                        return True
                except ValueError:
                    pass
    try:
        out = subprocess.run(
            ["pgrep", "-f", str(work_dir)],
            capture_output=True,
            text=True,
            check=False,
        )
        if out.stdout.strip():
            return True
    except OSError:
        pass
    return False


def safe_remove_probe_tree(path: Path) -> bool:
    """Remove a stale probe tree only when no arbiter process holds it."""
    path = path.resolve()
    if work_dir_is_active(path):
        return False
    for parent in [path, *path.parents]:
        if parent.name == "work" and parent.parent.name == "p64_arbiter_full":
            if work_dir_is_active(parent):
                return False
            break
    import shutil

    if path.is_dir():
        shutil.rmtree(path)
        return True
    return False