#!/usr/bin/env python3
"""Regression tests for FCCM anonymised export tooling."""

from __future__ import annotations

import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "tools" / "anon_export_manifest.txt"
MAKE_EXPORT = ROOT / "tools" / "make_anon_export.sh"
SCAN = ROOT / "tools" / "scan_anon_leaks.py"


def test_anon_manifest_includes_repro_paths() -> None:
    lines = [
        ln.split("#", 1)[0].strip()
        for ln in MANIFEST.read_text().splitlines()
        if ln.split("#", 1)[0].strip()
    ]
    joined = "\n".join(lines)
    assert "sealed/" in joined
    assert "paper/track_c/preregistered/" in joined
    assert "eval/" in joined
    assert ".git" not in joined


def test_make_anon_export_scrubs_and_scans() -> None:
    with tempfile.TemporaryDirectory() as tmp:
        dest = Path(tmp) / "export"
        subprocess.check_call([str(MAKE_EXPORT), str(dest)], cwd=ROOT)
        assert not any(dest.rglob(".git"))
        subprocess.check_call(
            [str(SCAN), str(dest), "--allowlist", str(ROOT / "tools" / "anon_scan_allowlist.txt")]
        )
        readme = (dest / "README_ANON_EXPORT.txt").read_text()
        assert "no git history" in readme.lower()
        snap = dest / "anon_snapshots" / "t32_fit_anchor_ce734aa"
        assert snap.is_dir(), "fit-anchor snapshot missing (git anchor unavailable?)"
        assert not (dest / "tools" / "anon_fit_anchor_hash_map.json").exists()


def test_scan_fails_on_residual_identity(tmp_path: Path) -> None:
    leak = tmp_path / "leak.txt"
    leak.write_text("contact saurabh4269@example.com\n")
    proc = subprocess.run(
        [str(SCAN), str(tmp_path), "--allowlist", str(ROOT / "tools" / "anon_scan_allowlist.txt")],
        capture_output=True,
        text=True,
    )
    assert proc.returncode != 0
    assert "saurabh" in (proc.stderr + proc.stdout).lower()


if __name__ == "__main__":
    test_anon_manifest_includes_repro_paths()
    test_make_anon_export_scrubs_and_scans()
    with tempfile.TemporaryDirectory() as tmp:
        test_scan_fails_on_residual_identity(Path(tmp))
    print("test_anon_tools passed")