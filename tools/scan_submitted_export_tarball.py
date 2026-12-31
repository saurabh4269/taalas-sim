#!/usr/bin/env python3
"""Scan a submitted export tarball from outside the archive (maintainer / CI only)."""

from __future__ import annotations

import argparse
import json
import re
import shutil
import subprocess
import sys
import tarfile
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_NEEDLES = ROOT / "tools" / "anon_identity_private.json"

try:
    from tools.build_export_needle_list import load_needles
except ImportError:
    sys.path.insert(0, str(ROOT))
    from tools.build_export_needle_list import load_needles


def _pdf_text(path: Path) -> str:
    chunks: list[str] = []
    try:
        info = subprocess.run(
            ["pdfinfo", str(path)],
            capture_output=True,
            text=True,
            check=False,
        )
        if info.stdout:
            chunks.append(info.stdout)
    except OSError:
        pass
    try:
        txt = subprocess.run(
            ["pdftotext", str(path), "-"],
            capture_output=True,
            text=True,
            check=False,
        )
        if txt.stdout:
            chunks.append(txt.stdout)
    except OSError:
        pass
    return "\n".join(chunks)


def _iter_members(root: Path) -> list[tuple[str, Path]]:
    out: list[tuple[str, Path]] = []
    for path in sorted(root.rglob("*")):
        if path.is_file():
            rel = path.relative_to(root).as_posix()
            out.append((rel, path))
    return out


def scan_extracted(root: Path, needles: list[str]) -> list[str]:
    root = root.resolve()
    # Single top-level directory from tar extract.
    children = [p for p in root.iterdir() if p.name not in {".", ".."}]
    if len(children) == 1 and children[0].is_dir():
        bundle = children[0]
    else:
        bundle = root

    patterns = [(n, re.compile(re.escape(n), re.I)) for n in needles if n]
    path_markers = ("/home/", "/workspace/", "/agent/repos/")
    path_patterns = [(m, re.compile(re.escape(m), re.I)) for m in path_markers]
    text_only_self_check = frozenset(
        {
            "tools/check_track_c_anon_pdf.sh",
        }
    )
    hits: list[str] = []

    for rel, path in _iter_members(bundle):
        for needle, _pat in patterns:
            if needle.lower() in rel.lower():
                hits.append(f"path {rel}: contains needle {needle!r}")

        suffix = path.suffix.lower()
        if suffix == ".pdf":
            blob = _pdf_text(path)
            for needle, pat in patterns:
                if pat.search(blob):
                    hits.append(f"pdf {rel}: needle {needle!r}")
            continue

        try:
            data = path.read_bytes()
        except OSError as exc:
            hits.append(f"unreadable {rel}: {exc}")
            continue
        if b"\x00" in data[:8192]:
            continue
        try:
            text = data.decode("utf-8")
        except UnicodeDecodeError:
            continue
        if rel not in text_only_self_check:
            for needle, pat in patterns:
                if pat.search(text):
                    lineno = next(
                        (i for i, line in enumerate(text.splitlines(), 1) if pat.search(line)),
                        0,
                    )
                    hits.append(f"file {rel}:{lineno}: needle {needle!r}")
            for needle, pat in path_patterns:
                if pat.search(text):
                    lineno = next(
                        (i for i, line in enumerate(text.splitlines(), 1) if pat.search(line)),
                        0,
                    )
                    hits.append(f"file {rel}:{lineno}: path marker {needle!r}")

    forbidden_ship_tools = (
        "tools/scrub_anon_mirror.py",
        "tools/scrub_anon_content.py",
        "tools/scan_anon_leaks.py",
        "tools/anon_mirror_manifest.txt",
        "tools/anon_ship_manifest.txt",
        "tools/make_anon_export.sh",
        "tools/anon_reseal_substitutions.py",
    )
    for rel in forbidden_ship_tools:
        if (bundle / rel).is_file():
            hits.append(f"forbidden maintainer tool shipped: {rel}")

    return hits


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("tarball", type=Path, help="gzipped tar of the export bundle")
    parser.add_argument(
        "--needles-file",
        type=Path,
        default=DEFAULT_NEEDLES,
        help="Maintainer-only JSON needles list (not part of export)",
    )
    args = parser.parse_args(argv)
    tarball = args.tarball.resolve()
    if not tarball.is_file():
        print(f"missing tarball: {tarball}", file=sys.stderr)
        return 2
    needles = load_needles(args.needles_file.resolve())
    with tempfile.TemporaryDirectory(prefix="anon-export-scan-") as tmp:
        tmp_path = Path(tmp)
        with tarfile.open(tarball, "r:gz") as tf:
            tf.extractall(tmp_path)
        hits = scan_extracted(tmp_path, needles)
    if hits:
        print("identity / policy violations in submitted export:", file=sys.stderr)
        for h in hits[:200]:
            print(f"  {h}", file=sys.stderr)
        if len(hits) > 200:
            print(f"  … and {len(hits) - 200} more", file=sys.stderr)
        return 1
    print(f"tarball scan ok: {tarball}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())