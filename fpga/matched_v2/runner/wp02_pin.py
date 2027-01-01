#!/usr/bin/env python3
"""WP02 acceptance commit pin for matched_v2 bound runs (0a5d430)."""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path
from typing import Any

from fpga.p_storage.synthesis_manifest import sha256_file

WP02_ACCEPTANCE_SHA = "0a5d4304530de95c5bf3864ae9bb1c7e67f97eea"
# Prototype audit fix side branch (fatal tag + legal-only RAM reads); generator unchanged.
WP02_PROTOTYPE_RTL_SHA = "bfaa8c9fd979547c6488d31fec908bd5f2688f19"
PROTOTYPE_MATCHED_WEIGHT_UNIT_SHA256 = (
    "694e3a25f255cd38795cc79b15ee733be02591549045faddd6d9b580ec277cb2"
)

# fpga/matched_v2/{rtl,generator} blobs at WP02_ACCEPTANCE_SHA (git show | sha256).
WP02_TREE_DIGESTS: dict[str, str] = {
    "fpga/matched_v2/generator/__init__.py": (
        "033f01b6d2fc7b4bce03195a51062baf37743ef7773938011fae091170310736"
    ),
    "fpga/matched_v2/generator/emit_cell.py": (
        "2cf944fc80151f609138f9fd9d9f1a1e56721e7fbe612a57d08c80cf27717e2d"
    ),
    "fpga/matched_v2/generator/emit_ooc.py": (
        "37436edcd19ea7a6a8513752790af0f769bfe58825ccd33d539f94f8acdab5ca"
    ),
    "fpga/matched_v2/generator/families.py": (
        "3370891f1b216d8282591b0688294f54bd060f91d31ac601bd47924ddae1d707"
    ),
    "fpga/matched_v2/generator/generate.py": (
        "d25cfe37a5cff46ee73c072fb43e84df2d3ef6973a061d42b7097969d51af46f"
    ),
    "fpga/matched_v2/generator/images.py": (
        "bbe962fc84f1d1a5a856f3d4aa779a0a56e67bd1f009b00453883b044d58cfbd"
    ),
    "fpga/matched_v2/generator/manifest.py": (
        "7c33fb07058d79d926c86aed922618f18c7fe90c5db93944952e27c880685db2"
    ),
    "fpga/matched_v2/generator/op_layout.py": (
        "bc2c5e20f1c3a1d61f70f9580d9b84d0638b29e381fa82060915bb4de66fa4cd"
    ),
    "fpga/matched_v2/generator/test_emit_ooc_tagw.py": (
        "bd0f7c0cadc88fc1e74b7f52e856868adc24aa83358597068201adfd737d155b"
    ),
    "fpga/matched_v2/generator/write_synth_ys.py": (
        "caca4b4ffe03d6aa54bc44d6f7aa065efdc247da32d548bc841ed2c53859d87b"
    ),
    "fpga/matched_v2/rtl/matched_weight_storage.sv": (
        "27f94fb96c60b84766d55dd41b3e86519c581d0b2eb880e56036cca1e68aa09c"
    ),
    "fpga/matched_v2/rtl/matched_weight_unit.sv": (
        "986ed8b29849349a65bcb7b9c6d5f6d9ca24dc491552c647db94ba80608d486d"
    ),
}


def wp02_digest_from_git(repo: Path, rel: str) -> str | None:
    proc = subprocess.run(
        ["git", "-C", str(repo), "show", f"{WP02_ACCEPTANCE_SHA}:{rel}"],
        capture_output=True,
        check=False,
    )
    if proc.returncode != 0:
        return None
    import hashlib

    return hashlib.sha256(proc.stdout).hexdigest()


def assert_wp02_rtl_generator_tree(checkout_root: Path) -> list[str]:
    """Return issues; empty means on-disk tree matches WP02 acceptance blobs."""
    checkout_root = checkout_root.resolve()
    issues: list[str] = []
    head = subprocess.run(
        ["git", "-C", str(checkout_root), "rev-parse", "HEAD"],
        capture_output=True,
        text=True,
        check=False,
    )
    head_s = head.stdout.strip() if head.returncode == 0 else None
    if head_s != WP02_ACCEPTANCE_SHA:
        issues.append(
            f"worktree HEAD {head_s!r} != wp02_acceptance_sha {WP02_ACCEPTANCE_SHA}"
        )
    for rel, expected in sorted(WP02_TREE_DIGESTS.items()):
        path = checkout_root / rel
        if not path.is_file():
            issues.append(f"missing {rel}")
            continue
        got = sha256_file(path)
        if got != expected:
            issues.append(f"{rel} sha256 expected {expected}, got {got}")
    return issues


def assert_wp02_rtl_generator_tree_or_exit(checkout_root: Path) -> None:
    issues = assert_wp02_rtl_generator_tree(checkout_root)
    if issues:
        for line in issues:
            print(line, file=sys.stderr)
        raise SystemExit(3)


def assert_prototype_rtl_generator_tree(checkout_root: Path) -> list[str]:
    """Prototype pin: only matched_weight_unit.sv differs from WP02 acceptance."""
    checkout_root = checkout_root.resolve()
    issues: list[str] = []
    head = subprocess.run(
        ["git", "-C", str(checkout_root), "rev-parse", "HEAD"],
        capture_output=True,
        text=True,
        check=False,
    )
    head_s = head.stdout.strip() if head.returncode == 0 else None
    if head_s != WP02_PROTOTYPE_RTL_SHA:
        issues.append(
            f"worktree HEAD {head_s!r} != prototype_rtl_sha {WP02_PROTOTYPE_RTL_SHA}"
        )
    unit_rel = "fpga/matched_v2/rtl/matched_weight_unit.sv"
    for rel, expected in sorted(WP02_TREE_DIGESTS.items()):
        path = checkout_root / rel
        if rel == unit_rel:
            expected = PROTOTYPE_MATCHED_WEIGHT_UNIT_SHA256
        if not path.is_file():
            issues.append(f"missing {rel}")
            continue
        got = sha256_file(path)
        if got != expected:
            issues.append(f"{rel} sha256 expected {expected}, got {got}")
    return issues


def assert_prototype_rtl_generator_tree_or_exit(checkout_root: Path) -> None:
    issues = assert_prototype_rtl_generator_tree(checkout_root)
    if issues:
        for line in issues:
            print(line, file=sys.stderr)
        raise SystemExit(3)