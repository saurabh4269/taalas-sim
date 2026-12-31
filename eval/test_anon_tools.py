#!/usr/bin/env python3
"""Regression tests for FCCM anonymised export and PDF hygiene scripts."""

from __future__ import annotations

import re
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "tools" / "anon_mirror_manifest.txt"
MAKE_MIRROR = ROOT / "tools" / "make_anon_mirror.sh"
SCRUB = ROOT / "tools" / "scrub_anon_mirror.sh"
CHECK_PDF = ROOT / "tools" / "check_track_c_anon_pdf.sh"


def test_anon_manifest_is_allowlist_not_full_tree() -> None:
    lines = [
        ln.split("#", 1)[0].strip()
        for ln in MANIFEST.read_text().splitlines()
        if ln.split("#", 1)[0].strip()
    ]
    assert lines, "manifest must list paths"
    joined = "\n".join(lines)
    assert ".git" not in joined
    assert "fpga/" not in joined and "fpga" not in {Path(p).parts[0] for p in lines}


def test_make_anon_mirror_scrubs_author_and_paths() -> None:
    with tempfile.TemporaryDirectory() as tmp:
        dest = Path(tmp) / "mirror"
        subprocess.check_call([str(MAKE_MIRROR), str(dest)], cwd=ROOT)
        assert not any(dest.rglob(".git"))
        main_tex = dest / "paper" / "track_c" / "main.tex"
        body = main_tex.read_text()
        assert "Saurabh Gupta" not in body
        assert "Indian Institute of Technology Bombay" not in body
        assert "\\ifdefined\\ANON" not in body
        assert "Anonymous submission" in body
        readme = (dest / "README_ANON_MIRROR.txt").read_text()
        assert "no git history" in readme.lower()


def test_scrub_fails_on_residual_identity(tmp_path: Path) -> None:
    leak = tmp_path / "leak.txt"
    leak.write_text("contact saurabh4269@example.com\n")
    proc = subprocess.run([str(SCRUB), str(tmp_path)], cwd=ROOT, capture_output=True, text=True)
    assert proc.returncode != 0
    assert "forbidden" in (proc.stderr + proc.stdout).lower()


def test_check_anon_pdf_script_has_metadata_and_body_needles() -> None:
    text = CHECK_PDF.read_text()
    assert "pdfinfo" in text
    assert "forbidden metadata" in text
    assert "strings" in text
    assert "Mumbai" in text
    assert "lastbodypage" in text
    assert "TRACK_C_ENFORCE_BODY_PAGES" in text


def test_last_body_page_from_aux(tmp_path: Path) -> None:
    import importlib.util

    spec = importlib.util.spec_from_file_location(
        "track_c_anon_pdf_checks",
        ROOT / "tools" / "track_c_anon_pdf_checks.py",
    )
    assert spec and spec.loader
    checks = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(checks)

    aux = tmp_path / "main_anon.aux"
    aux.write_text("\\newlabel{lastbodypage}{{}{8}}\n", encoding="utf-8")
    assert checks.last_body_page_from_aux(aux) == 8