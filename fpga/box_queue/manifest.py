#!/usr/bin/env python3
"""Hashes and tool versions for a box-queue report.

Every report written by this directory embeds the dict from `build`.
A missing file is recorded as null. This script does not start EDA.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import socket
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

FILES = [
    "model/checkpoint/train_meta.json",
    "model/checkpoint/config.json",
    "model/checkpoint/vocab.json",
    "model/checkpoint/model.safetensors",
    "model/checkpoint_regression/train_meta.json",
    "model/checkpoint_regression/vocab.json",
    "model/checkpoint_sparse/train_meta.json",
    "model/checkpoint_sparse/vocab.json",
    "fpga/gen/weights.hex",
    "fpga/gen/weight_rom_lut.sv",
    "fpga/gen/const.svh",
]

WMAT_GLOBS = [
    "runs/tiny/bundle/b0_gate/r*_c*.wmat",
    "runs/tiny/bundle/b0_down/r0_c0.wmat",
]


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for block in iter(lambda: handle.read(1 << 20), b""):
            digest.update(block)
    return digest.hexdigest()


def file_record(root: Path, rel: str) -> dict:
    path = root / rel
    if not path.is_file():
        return {"path": rel, "sha256": None, "bytes": None, "present": False}
    return {
        "path": rel,
        "sha256": sha256(path),
        "bytes": path.stat().st_size,
        "present": True,
    }


def _cmd(args: list[str]) -> str:
    try:
        out = subprocess.run(args, check=False, capture_output=True, text=True, timeout=15)
    except (OSError, subprocess.TimeoutExpired) as exc:
        return f"unavailable: {exc}"
    text = (out.stdout or out.stderr or "").strip()
    return text.splitlines()[0] if text else f"exit {out.returncode}"


def git_head(root: Path) -> str | None:
    out = subprocess.run(
        ["git", "-C", str(root), "rev-parse", "HEAD"],
        check=False,
        capture_output=True,
        text=True,
    )
    if out.returncode != 0:
        return None
    return out.stdout.strip()


def build(root: Path | None = None) -> dict:
    root = root or ROOT
    files = [file_record(root, rel) for rel in FILES]
    for pattern in WMAT_GLOBS:
        matches = sorted((root).glob(pattern))
        if not matches:
            files.append({"path": pattern, "sha256": None, "bytes": None, "present": False})
        for path in matches:
            files.append(file_record(root, str(path.relative_to(root))))
    return {
        "kind": "input manifest",
        "host": socket.gethostname(),
        "git_head": git_head(root),
        "files": files,
        "tools": {
            "yosys": _cmd(["yosys", "-V"]),
            "nextpnr_xilinx": _cmd(["nextpnr-xilinx", "--version"]),
            "nextpnr_ecp5": _cmd(["nextpnr-ecp5", "--version"]),
        },
    }


def attach(report: dict, root: Path | None = None, exit_code: int | None = None) -> dict:
    report = dict(report)
    report["manifest"] = build(root)
    report["exit_code"] = exit_code
    report["evidence"] = report.get("evidence", "not run")
    return report


def main() -> None:
    parser = argparse.ArgumentParser(description="Write an input manifest. Does not start EDA.")
    parser.add_argument("--write", type=Path, default=None)
    parser.add_argument("--exit", type=int, default=None)
    args = parser.parse_args()
    doc = attach({}, exit_code=args.exit)
    text = json.dumps(doc, indent=2) + "\n"
    if args.write:
        args.write.parent.mkdir(parents=True, exist_ok=True)
        args.write.write_text(text)
        print(args.write)
    else:
        sys.stdout.write(text)


if __name__ == "__main__":
    main()
