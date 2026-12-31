"""Uniform response latency via WP02 cosim LAT command (simulated)."""

from __future__ import annotations

import json
import subprocess
from dataclasses import dataclass
from pathlib import Path

from eval.matched_v2.qualification.inflight_cosim import _build_cosim


@dataclass
class LatencyResult:
    name: str
    passed: bool
    label: str
    detail: str
    counterexample: dict | None = None


def _cmd(proc: subprocess.Popen[str], line: str) -> list[str]:
    assert proc.stdin and proc.stdout
    proc.stdin.write(line + "\n")
    proc.stdin.flush()
    return proc.stdout.readline().strip().split()


def check_uniform_latency(
    *,
    cell_dir: Path,
    family: str,
    p: int,
    wp02_sha: str,
    expected: int = 6,
) -> LatencyResult:
    label = "simulated"
    try:
        exe = _build_cosim(cell_dir=cell_dir, family=family, p=p, wp02_sha=wp02_sha)
    except RuntimeError as exc:
        return LatencyResult("uniform_latency_cycles", False, label, str(exc))
    meta = json.loads((cell_dir / "cell_meta.json").read_text())
    depth = int(meta["depth_words"])
    proc = subprocess.Popen(
        [str(exe)],
        cwd=cell_dir,
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        text=True,
        bufsize=1,
    )
    lats: list[int] = []
    for w in (0, 1, depth // 2, depth - 1):
        parts = _cmd(proc, f"LAT {w}")
        if parts[0] == "LAT" and parts[1] != "-1":
            lats.append(int(parts[1]))
    proc.stdin.write("QUIT\n")
    proc.stdin.flush()
    proc.wait(timeout=20)
    uniq = set(lats)
    ok = len(uniq) == 1 and (expected in uniq if lats else False)
    return LatencyResult(
        "uniform_latency_cycles",
        ok,
        label,
        f"probe LAT cycles {lats} (expect uniform {expected})",
        None if ok else {"lats": lats},
    )