#!/usr/bin/env python3
"""Regression tests for FCCM anonymised export tooling."""

from __future__ import annotations

import importlib.util
import re
import subprocess

import pytest
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def _load_tool_module(filename: str, modname: str):
    path = ROOT / "tools" / filename
    spec = importlib.util.spec_from_file_location(modname, path)
    assert spec and spec.loader
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod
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


def test_scrub_institution_without_re_backslash_escape() -> None:
    scrub = _load_tool_module("scrub_anon_content.py", "scrub_anon_content")
    raw = (
        "Indian Institute of Technology Bombay campus\n"
        "also IIT Bombay and IITB mailbox\n"
    )
    out = scrub.scrub_text(raw)
    assert "Indian Institute" not in out
    assert "IIT Bombay" not in out
    assert "IITB" not in out
    assert "[REDACTED INSTITUTION]" in out
    with pytest.raises(re.error, match=r"bad escape"):
        re.sub(r"IIT", r"\Institute", "IIT")


def test_references_page_detection() -> None:
    checks = _load_tool_module("track_c_anon_pdf_checks.py", "track_c_anon_pdf_checks")
    texts = ["Abstract\n", "Section body\n", "Conclusion\n", "REFERENCES\n[1] x\n"]
    assert checks.references_page_from_page_texts(texts) == 4
    assert checks.body_page_count(4) == 3
    ieee_bib = [
        "Intro\n",
        "Middle\n",
        "More\n",
        "Conclusion fig\nsee inline cite [8] in text\n",
        "[1] A. Author, ``Title,'' journal, 2024.\n[2] B. Author, ``Other,'' 2023.\n",
        "[3] C. Author, ``More,'' 2022.\n",
    ]
    assert checks.references_page_from_page_texts(ieee_bib) == 5


def test_references_page_ieeetran_without_heading() -> None:
    checks = _load_tool_module("track_c_anon_pdf_checks.py", "track_c_anon_pdf_checks")
    texts = [f"Body page {i}\n" for i in range(1, 8)]
    texts.append("[1] Taalas, ``Blog,'' 2024.\n[2] Next platform, 2026.\n")
    texts.append("Conference Paper boilerplate\n")
    assert checks.references_page_from_page_texts(texts) == 8
    assert checks.body_page_count(8) == 7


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