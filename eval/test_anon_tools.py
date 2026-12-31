#!/usr/bin/env python3
"""Regression tests for FCCM anonymised export tooling."""

from __future__ import annotations

import importlib.util
import json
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
SHIP_MANIFEST = ROOT / "tools" / "anon_ship_manifest.txt"
MAKE_EXPORT = ROOT / "tools" / "make_anon_export.sh"
SCAN = ROOT / "tools" / "scan_anon_leaks.py"
SCAN_TARBALL = ROOT / "tools" / "scan_submitted_export_tarball.py"
FORBIDDEN_IN_SHIP = (
    "tools/scrub_anon_mirror.py",
    "tools/scrub_anon_content.py",
    "tools/scan_anon_leaks.py",
    "tools/anon_mirror_manifest.txt",
    "tools/make_anon_export.sh",
    "tools/anon_reseal_substitutions.py",
)


def _manifest_lines(path: Path) -> list[str]:
    return [
        ln.split("#", 1)[0].strip()
        for ln in path.read_text().splitlines()
        if ln.split("#", 1)[0].strip()
    ]


def test_anon_ship_manifest_includes_repro_paths() -> None:
    joined = "\n".join(_manifest_lines(SHIP_MANIFEST))
    assert "sealed/" in joined
    assert "paper/track_c/main.tex" in joined
    assert "paper/refs.bib" in joined
    assert "tools/reproduce_export_analysis.sh" in joined
    assert "tools/verify_export_bundle.py" in joined
    assert "eval/" in joined
    assert ".git" not in joined
    for banned in FORBIDDEN_IN_SHIP:
        assert banned not in joined


def test_make_anon_export_builds_tarball_without_identity_tooling() -> None:
    STRICT = ROOT / "tools" / "scan_anon_export_strict.py"
    with tempfile.TemporaryDirectory() as tmp:
        dest = Path(tmp) / "fccm-anon-bundle"
        tarball = Path(tmp) / "fccm-anon-bundle.tar.gz"
        subprocess.check_call([str(MAKE_EXPORT), str(dest), "--tarball", str(tarball)], cwd=ROOT)
        assert tarball.is_file()
        assert not any(dest.rglob(".git"))
        assert (dest / "anon" / "RESEAL_MAPPING.json").is_file()
        subprocess.check_call([sys.executable, str(STRICT), str(dest)])
        subprocess.check_call([sys.executable, str(SCAN_TARBALL), str(tarball)], cwd=ROOT)
        for banned in FORBIDDEN_IN_SHIP:
            assert not (dest / banned).exists(), banned
        req = (dest / "requirements.txt").read_text()
        assert "git+" not in req or "REDACTED" not in req
        assert "ankhdjet" not in req
        readme = (dest / "README_ANON_EXPORT.txt").read_text()
        assert "no git history" in readme.lower() or "extracted tree" in readme.lower()
        snap = dest / "anon_snapshots" / "t32_fit_anchor_ce734aa"
        assert snap.is_dir(), "fit-anchor snapshot missing (git anchor unavailable?)"
        assert not (dest / "tools" / "anon_fit_anchor_hash_map.json").exists()


def test_export_tarball_extract_self_contained_repro() -> None:
    with tempfile.TemporaryDirectory() as tmp:
        dest = Path(tmp) / "fccm-anon-bundle"
        tarball = Path(tmp) / "fccm-anon-bundle.tar.gz"
        subprocess.check_call([str(MAKE_EXPORT), str(dest), "--tarball", str(tarball)], cwd=ROOT)
        extract = Path(tmp) / "extracted"
        extract.mkdir()
        subprocess.check_call(["tar", "-xzf", str(tarball), "-C", str(extract)])
        roots = [p for p in extract.iterdir() if p.is_dir()]
        assert len(roots) == 1
        bundle = roots[0]
        subprocess.check_call(["bash", str(bundle / "tools/reproduce_export_analysis.sh")])
        subprocess.check_call([sys.executable, str(SCAN_TARBALL), str(tarball)], cwd=ROOT)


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
    verify_reseal = ROOT / "tools" / "verify_anon_reseal.py"
    repro_header = (ROOT / "tools" / "verify_anon_export_repro.sh").read_text()
    assert "_SCRIPT_DIR=" in repro_header and "_REPO_ROOT=" in repro_header
    with tempfile.TemporaryDirectory() as tmp:
        dest = Path(tmp) / "export"
        subprocess.check_call([str(MAKE_EXPORT), str(dest)], cwd=ROOT)
        subprocess.check_call([sys.executable, str(verify_reseal), str(ROOT), str(dest)])


def test_reseal_does_not_change_t32_predictions() -> None:
    with tempfile.TemporaryDirectory() as tmp:
        dest = Path(tmp) / "fccm-anon-bundle"
        tarball = Path(tmp) / "fccm-anon-bundle.tar.gz"
        subprocess.check_call(
            [str(MAKE_EXPORT), str(dest), "--tarball", str(tarball)], cwd=ROOT
        )
        mapping = json.loads((dest / "anon" / "RESEAL_MAPPING.json").read_text())
        assert mapping.get("export_t32_reseal_prediction_max_abs_diff") == 0.0
        assert mapping.get("export_t32_predictions_sha256")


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
    test_anon_ship_manifest_includes_repro_paths()
    test_make_anon_export_builds_tarball_without_identity_tooling()
    with tempfile.TemporaryDirectory() as tmp:
        test_scan_fails_on_residual_identity(Path(tmp))
    print("test_anon_tools passed")