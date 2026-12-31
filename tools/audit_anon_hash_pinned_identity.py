#!/usr/bin/env python3
"""Report deanonymising strings in hash-pinned (no-scrub) export paths. Stdout only."""

from __future__ import annotations

import re
import sys
from pathlib import Path

from tools.anon_hash_pinned_paths import NO_SCRUB_PREFIXES, collect_hash_pinned_relpaths

# Author / affiliation / account identifiers only (not generic runner paths).
IDENTITY_PATTERNS: list[tuple[str, re.Pattern[str]]] = [
    ("author_name", re.compile(r"Saurabh\s+Gupta", re.I)),
    ("github_user", re.compile(r"saurabh4269", re.I)),
    ("github_user_alt", re.compile(r"thExplorers42", re.I)),
    ("iit_bombay", re.compile(r"Indian\s+Institute\s+of\s+Technology\s+Bombay", re.I)),
    ("iitb_token", re.compile(r"\bIITB\b", re.I)),
    ("iit_bombay_short", re.compile(r"IIT\s+Bombay", re.I)),
    ("email", re.compile(r"[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}")),
]


def _paths_to_audit(export_root: Path) -> list[Path]:
    export_root = export_root.resolve()
    rels: set[str] = set()
    for prefix in NO_SCRUB_PREFIXES:
        base = export_root / prefix.rstrip("/")
        if base.is_dir():
            for p in base.rglob("*"):
                if p.is_file():
                    rels.add(p.relative_to(export_root).as_posix())
    for rel in collect_hash_pinned_relpaths(export_root):
        if (export_root / rel).is_file():
            rels.add(rel)
    return sorted(export_root / r for r in rels)


def audit_export(export_root: Path) -> list[str]:
    """Human-readable findings (path, rule, excerpt line)."""
    findings: list[str] = []
    for path in _paths_to_audit(export_root):
        try:
            text = path.read_text(encoding="utf-8", errors="replace")
        except OSError:
            continue
        if "\0" in text:
            continue
        for line_no, line in enumerate(text.splitlines(), 1):
            for label, pattern in IDENTITY_PATTERNS:
                if pattern.search(line):
                    excerpt = line.strip()[:120]
                    findings.append(f"{path.relative_to(export_root)}:{line_no}\t{label}\t{excerpt}")
    return findings


def main() -> None:
    if len(sys.argv) != 2:
        raise SystemExit("usage: audit_anon_hash_pinned_identity.py EXPORT_ROOT")
    root = Path(sys.argv[1])
    for row in audit_export(root):
        print(row)


if __name__ == "__main__":
    main()