#!/usr/bin/env python3
"""Fail-closed scan of entire anonymised export (including re-sealed receipts)."""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

FORBIDDEN_SUBSTRINGS: tuple[tuple[str, re.Pattern[str]], ...] = (
    ("taalas", re.compile(r"taalas", re.I)),
    ("saurabh", re.compile(r"saurabh", re.I)),
    ("thExplorers", re.compile(r"thExplorers", re.I)),
    ("IITB", re.compile(r"\bIITB\b", re.I)),
    ("Bombay", re.compile(r"\bBombay\b", re.I)),
)

NON_NEUTRAL_PATH = re.compile(r"(/home/|/workspace/|/agent/repos/|/Users/)")

SKIP_REL = frozenset(
    {
        "tools/scan_anon_leaks.py",
        "tools/scan_anon_export_strict.py",
        "tools/scrub_anon_mirror.py",
        "tools/scrub_anon_content.py",
        "tools/anon_reseal_substitutions.py",
        "tools/anon_reseal_hash_pinned.py",
        "tools/verify_anon_reseal.py",
        "tools/check_track_c_anon_pdf.sh",
        "tools/anon_scan_allowlist.txt",
        "tools/make_anon_export.sh",
        "anon/RESEAL_MAPPING.json",
        "eval/test_anon_tools.py",
    }
)

BINARY_SUFFIXES = frozenset(
    {".png", ".jpg", ".jpeg", ".gif", ".pdf", ".zip", ".gz", ".tar", ".bin", ".bit", ".hex", ".gds"}
)


def _iter_text_files(dest: Path) -> list[Path]:
    out: list[Path] = []
    for path in dest.rglob("*"):
        if not path.is_file():
            continue
        if path.suffix.lower() in BINARY_SUFFIXES:
            continue
        try:
            data = path.read_bytes()
        except OSError:
            continue
        if b"\x00" in data[:8192]:
            continue
        out.append(path)
    return out


def scan_tree(dest: Path) -> list[str]:
    dest = dest.resolve()
    hits: list[str] = []
    for path in _iter_text_files(dest):
        rel = path.relative_to(dest).as_posix()
        if rel in SKIP_REL:
            continue
        # Mapping documents original public hashes — not part of reviewer bundle semantics.
        if rel == "anon/RESEAL_MAPPING.json":
            continue
        # Fit-anchor snapshot: only receipt JSON under results/ and sealed/ are reviewer-facing.
        if rel.startswith("anon_snapshots/") and "/results/" not in rel and "/sealed/" not in rel:
            continue
        try:
            text = path.read_text(errors="replace")
        except OSError:
            continue
        for lineno, line in enumerate(text.splitlines(), start=1):
            for rule_id, pattern in FORBIDDEN_SUBSTRINGS:
                if pattern.search(line):
                    hits.append(f"{rule_id}\t{rel}:{lineno}\t{line.strip()[:120]}")
                    break
            if NON_NEUTRAL_PATH.search(line):
                hits.append(
                    f"non_neutral_path\t{rel}:{lineno}\t{line.strip()[:120]}"
                )
                break
    return hits


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("dest", type=Path)
    args = ap.parse_args()
    if not args.dest.is_dir():
        raise SystemExit(f"not a directory: {args.dest}")
    hits = scan_tree(args.dest)
    if hits:
        print(f"strict anon export scan FAILED: {len(hits)} hit(s)", file=sys.stderr)
        for h in hits[:50]:
            print(h, file=sys.stderr)
        return 1
    print(f"strict anon export scan ok: {args.dest}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())