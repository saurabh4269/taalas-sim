#!/usr/bin/env python3
"""Fail-closed deanonymisation scan for exported FCCM review bundles."""

from __future__ import annotations

import argparse
import re
import sys
from fnmatch import fnmatch
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from tools.anon_hash_pinned_paths import collect_hash_pinned_relpaths, should_skip_scrub  # noqa: E402

DEFAULT_ALLOWLIST = ROOT / "tools" / "anon_scan_allowlist.txt"

# (rule_id, compiled regex)
RULES: list[tuple[str, re.Pattern[str]]] = [
    ("saurabh", re.compile(r"saurabh", re.I)),
    ("gupta", re.compile(r"gupta", re.I)),
    ("iitb", re.compile(r"iitb", re.I)),
    ("saurabh4269", re.compile(r"saurabh4269", re.I)),
    ("thExplorers42", re.compile(r"thExplorers42", re.I)),
    ("github.com", re.compile(r"github\.com", re.I)),
    ("cursor.com", re.compile(r"cursor\.com", re.I)),
    ("home_path", re.compile(r"/home/")),
    ("workspace_path", re.compile(r"/workspace/")),
    ("agent_repos", re.compile(r"/agent/repos/")),
    ("email", re.compile(r"[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}")),
]

# Tool sources intentionally name forbidden needles; not shipped for review reading.
SKIP_REL_PATHS = frozenset(
    {
        "tools/scan_anon_leaks.py",
        "tools/scrub_anon_mirror.sh",
        "tools/scrub_anon_mirror.py",
        "tools/scrub_anon_content.py",
        "tools/anon_scan_allowlist.txt",
        "tools/check_track_c_anon_pdf.sh",
        "tools/check_track_c_anon_pdf_body.py",
        "tools/verify_anon_paper_rebuild.sh",
        "tools/verify_anon_reseal.py",
        "tools/anon_reseal_substitutions.py",
        "tools/anon_reseal_hash_pinned.py",
        "tools/scan_anon_export_strict.py",
        "anon/RESEAL_MAPPING.json",
        "eval/test_anon_tools.py",
    }
)

BINARY_SUFFIXES = frozenset(
    {
        ".png",
        ".jpg",
        ".jpeg",
        ".gif",
        ".pdf",
        ".zip",
        ".gz",
        ".tar",
        ".bin",
        ".bit",
        ".hex",
        ".gds",
        ".o",
        ".a",
        ".so",
        ".pyc",
    }
)


def load_allowlist(path: Path) -> list[tuple[str, str]]:
    """Each entry: (glob_relative_path, needle_substring)."""
    out: list[tuple[str, str]] = []
    if not path.is_file():
        return out
    for raw in path.read_text().splitlines():
        line = raw.split("#", 1)[0].strip()
        if not line or "::" not in line:
            continue
        glob_pat, needle = line.split("::", 1)
        out.append((glob_pat.strip(), needle.strip()))
    return out


def allowed(rel: str, line: str, rules: list[tuple[str, str]]) -> bool:
    key = f"{rel}::{line}"
    for glob_pat, needle in rules:
        if needle not in key:
            continue
        if fnmatch(rel, glob_pat) or fnmatch(rel, f"**/{glob_pat}"):
            return True
        if glob_pat == rel or rel.endswith(glob_pat):
            return True
    return False


def iter_text_files(dest: Path) -> list[Path]:
    files: list[Path] = []
    for path in dest.rglob("*"):
        if not path.is_file():
            continue
        if path.name == ".git":
            continue
        if path.suffix.lower() in BINARY_SUFFIXES:
            continue
        try:
            data = path.read_bytes()
        except OSError:
            continue
        if b"\x00" in data[:8192]:
            continue
        files.append(path)
    return files


def scan_tree(dest: Path, allowlist: list[tuple[str, str]]) -> list[str]:
    violations: list[str] = []
    dest = dest.resolve()
    pinned = collect_hash_pinned_relpaths(dest)
    for path in iter_text_files(dest):
        rel = path.relative_to(dest).as_posix()
        if rel in SKIP_REL_PATHS:
            continue
        if should_skip_scrub(rel, dest, pinned):
            continue
        try:
            text = path.read_text(errors="replace")
        except OSError:
            continue
        for lineno, line in enumerate(text.splitlines(), start=1):
            for rule_id, pattern in RULES:
                if not pattern.search(line):
                    continue
                if allowed(rel, line, allowlist):
                    continue
                snippet = line.strip()[:160]
                violations.append(f"{rule_id}\t{rel}:{lineno}\t{snippet}")
                break
    return violations


def main() -> None:
    ap = argparse.ArgumentParser(description="Scan anonymised export for identity leaks")
    ap.add_argument("dest", type=Path, help="Exported tree root")
    ap.add_argument(
        "--allowlist",
        type=Path,
        default=DEFAULT_ALLOWLIST,
        help="Allowlist file (path::needle lines)",
    )
    args = ap.parse_args()
    dest = args.dest
    if not dest.is_dir():
        raise SystemExit(f"not a directory: {dest}")
    allowlist = load_allowlist(args.allowlist)
    violations = scan_tree(dest, allowlist)
    if violations:
        print(f"anon leak scan FAILED: {len(violations)} hit(s)", file=sys.stderr)
        for v in violations[:50]:
            print(v, file=sys.stderr)
        if len(violations) > 50:
            print(f"... and {len(violations) - 50} more", file=sys.stderr)
        raise SystemExit(1)
    print(f"anon leak scan ok: {dest}")


if __name__ == "__main__":
    main()