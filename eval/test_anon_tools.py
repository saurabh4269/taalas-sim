#!/usr/bin/env python3
"""Regression tests for FCCM anonymised export tooling."""

from __future__ import annotations

import importlib.util
import os
import re
import subprocess
import sys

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
MANIFEST = ROOT / "tools" / "anon_mirror_manifest.txt"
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
    assert "paper/track_c/" in joined
    assert "paper/refs.bib" in joined
    assert "paper/sections/" in joined
    assert "tools/verify_anon_paper_rebuild.sh" in joined
    assert "eval/" in joined
    assert ".git" not in joined


def test_make_anon_export_scrubs_and_scans() -> None:
    STRICT = ROOT / "tools" / "scan_anon_export_strict.py"
    with tempfile.TemporaryDirectory() as tmp:
        dest = Path(tmp) / "export"
        subprocess.check_call([str(MAKE_EXPORT), str(dest)], cwd=ROOT)
        assert not any(dest.rglob(".git"))
        assert (dest / "anon" / "RESEAL_MAPPING.json").is_file()
        subprocess.check_call([sys.executable, str(STRICT), str(dest)])
        subprocess.check_call(
            [str(SCAN), str(dest), "--allowlist", str(ROOT / "tools" / "anon_scan_allowlist.txt")]
        )
        readme = (dest / "README_ANON_EXPORT.txt").read_text()
        assert "no git history" in readme.lower()
        snap = dest / "anon_snapshots" / "t32_fit_anchor_ce734aa"
        assert snap.is_dir(), "fit-anchor snapshot missing (git anchor unavailable?)"
        assert not (dest / "tools" / "anon_fit_anchor_hash_map.json").exists()


def test_scrub_refs_bib_preserves_braces() -> None:
    scrub = _load_tool_module("scrub_anon_content.py", "scrub_anon_content")
    entry = (
        "@misc{gategpt,\n"
        "  url = {https://github.com/fguzman82/gateGPT},\n"
        "  note = {ok}\n"
        "}\n"
    )
    out = scrub.scrub_text(entry)
    assert "url = {[REDACTED_REPO_URL]}," in out
    assert "@misc{zybogpt" not in out  # structure intact
    assert out.count("{") == out.count("}")


def test_scrub_cloud_agent_paths() -> None:
    scrub = _load_tool_module("scrub_anon_content.py", "scrub_anon_content")
    raw = (
        "log: /agent/repos/taalas-sim/paper/track_c/generated/x.json\n"
        "box: /workspace/taalas-research/logs/foo.log\n"
        "home: /home/ubuntu/foo\n"
    )
    out = scrub.scrub_text(raw)
    assert "/agent/repos/taalas-sim" not in out
    assert "/workspace/" not in out
    assert "/home/ubuntu" not in out
    assert "[REDACTED_CHECKOUT]" in out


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


def test_last_body_page_from_aux(tmp_path: Path) -> None:
    checks = _load_tool_module("track_c_anon_pdf_checks.py", "track_c_anon_pdf_checks")
    aux = tmp_path / "main_anon.aux"
    aux.write_text(
        "\\newlabel{sec:intro}{{1}{1}}\n"
        "\\newlabel{lastbodypage}{{}{8}}\n"
    )
    assert checks.last_body_page_from_aux(aux) == 8


def test_last_body_page_aux_missing_label(tmp_path: Path) -> None:
    checks = _load_tool_module("track_c_anon_pdf_checks.py", "track_c_anon_pdf_checks")
    aux = tmp_path / "main_anon.aux"
    aux.write_text("\\newlabel{other}{{1}{2}}\n")
    with pytest.raises(ValueError, match="lastbodypage"):
        checks.last_body_page_from_aux(aux)


def test_heuristic_cross_check_warns(capfd) -> None:
    checks = _load_tool_module("track_c_anon_pdf_checks.py", "track_c_anon_pdf_checks")
    checks.warn_if_heuristic_disagrees(8, 6, stream=sys.stderr)
    captured = capfd.readouterr()
    assert "disagrees" in captured.err


def test_export_hash_pinned_files_match_manifest_after_reseal() -> None:
    pins_mod = _load_tool_module("anon_hash_pinned_paths.py", "anon_hash_pinned_paths")
    verify_reseal = ROOT / "tools" / "verify_anon_reseal.py"
    with tempfile.TemporaryDirectory() as tmp:
        dest = Path(tmp) / "export"
        subprocess.check_call([str(MAKE_EXPORT), str(dest)], cwd=ROOT)
        errors = pins_mod.verify_manifest_pinned_digests(dest)
        assert errors == [], "\n".join(errors)
        subprocess.check_call([sys.executable, str(verify_reseal), str(ROOT), str(dest)])


def test_reseal_substitution_replay_roundtrip() -> None:
    subs = _load_tool_module("anon_reseal_substitutions.py", "anon_reseal_substitutions")
    raw = (
        '{"schema_version":"taalas-experiment-v2",'
        '"tools":{"yosys":{"path":"/home/ubuntu/taalas-research/bin/yosys"}},'
        '"_path":"/agent/repos/taalas-sim/results/x.json"}'
    )
    out, recs = subs.apply_text(raw)
    assert "taalas" not in out.lower()
    assert "/home/ubuntu" not in out
    assert "/agent/repos" not in out
    assert recs


def test_scrub_skips_sealed_receipt_bytes() -> None:
    scrub_py = ROOT / "tools" / "scrub_anon_mirror.py"
    pins_mod = _load_tool_module("anon_hash_pinned_paths.py", "anon_hash_pinned_paths")
    sample = ROOT / "sealed/prospective_v1/seed7/p_storage_P16_bram_s7_pr16_prospective_v1.json"
    if not sample.is_file():
        pytest.skip("sealed prospective receipt missing")
    with tempfile.TemporaryDirectory() as tmp:
        dest = Path(tmp)
        rel = "sealed/prospective_v1/seed7/p_storage_P16_bram_s7_pr16_prospective_v1.json"
        out = dest / rel
        out.parent.mkdir(parents=True)
        out.write_bytes(sample.read_bytes())
        before = out.read_bytes()
        subprocess.check_call([sys.executable, str(scrub_py), str(dest)])
        assert out.read_bytes() == before
        assert pins_mod.should_skip_scrub(rel, dest)


def test_scrub_leaves_pdf_check_script_valid_bash() -> None:
    scrub_py = ROOT / "tools" / "scrub_anon_mirror.py"
    gate = ROOT / "tools" / "check_track_c_anon_pdf.sh"
    with tempfile.TemporaryDirectory() as tmp:
        dest = Path(tmp)
        (dest / "tools").mkdir(parents=True)
        (dest / "tools" / "check_track_c_anon_pdf.sh").write_bytes(gate.read_bytes())
        subprocess.check_call([sys.executable, str(scrub_py), str(dest)])
        copied = dest / "tools" / "check_track_c_anon_pdf.sh"
        assert copied.read_text() == gate.read_text()
        subprocess.check_call(["bash", "-n", str(copied)])


def test_verify_export_repro_resolves_repo_before_cd_dest() -> None:
    """CI passes DEST outside checkout; script must not resolve ORIGINAL after cd DEST."""
    repro = ROOT / "tools" / "verify_anon_export_repro.sh"
    with tempfile.TemporaryDirectory() as tmp:
        dest = Path(tmp) / "export"
        subprocess.check_call([str(MAKE_EXPORT), str(dest)], cwd=ROOT)
        env = {**os.environ, "ANON_REPRO_PYTHON": sys.executable}
        subprocess.check_call(["bash", str(repro), str(dest)], cwd=ROOT, env=env)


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