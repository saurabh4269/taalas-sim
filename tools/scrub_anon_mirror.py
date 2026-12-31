#!/usr/bin/env python3
"""Apply scrub_anon_content rules to text files under an export tree."""

from __future__ import annotations

import importlib.util
import sys
from pathlib import Path

_HERE = Path(__file__).resolve().parent
_ROOT = _HERE.parent
if str(_ROOT) not in sys.path:
    sys.path.insert(0, str(_ROOT))

from tools.anon_hash_pinned_paths import collect_hash_pinned_relpaths, should_skip_scrub  # noqa: E402
_spec = importlib.util.spec_from_file_location(
    "scrub_anon_content", _HERE / "scrub_anon_content.py"
)
if _spec is None or _spec.loader is None:
    raise SystemExit("scrub_anon_content.py missing")
_scrub_mod = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(_scrub_mod)
scrub_file_bytes = _scrub_mod.scrub_file_bytes

SKIP_REL = frozenset(
    {
        "tools/scrub_anon_mirror.sh",
        "tools/scrub_anon_mirror.py",
        "tools/scrub_anon_content.py",
        "tools/scan_anon_leaks.py",
        "tools/scan_anon_export_strict.py",
        "tools/anon_scan_allowlist.txt",
        "tools/anon_reseal_substitutions.py",
        "tools/anon_reseal_hash_pinned.py",
        "tools/verify_anon_reseal.py",
        # PDF gate scripts embed literal /home/, /workspace/, iitb needles; scrub eats `;` before `do`.
        "tools/check_track_c_anon_pdf.sh",
        "tools/check_track_c_anon_pdf_body.py",
        "tools/track_c_anon_pdf_checks.py",
        # Keep v2 schema aliases for maintainer parity / reseal until submission sanitize.
        "eval/receipts.py",
    }
)

TEXT_SUFFIXES = {
    ".bbl",
    ".json",
    ".md",
    ".tex",
    ".py",
    ".sh",
    ".yml",
    ".yaml",
    ".txt",
    ".bib",
}


def _should_scrub_file(rel: str, path: Path, export_root: Path, pinned: frozenset[str]) -> bool:
    if rel in SKIP_REL:
        return False
    if should_skip_scrub(rel, export_root, pinned):
        return False
    if path.name == "Makefile":
        return True
    return path.suffix in TEXT_SUFFIXES


def scrub_tree(dest: Path) -> int:
    dest = dest.resolve()
    pinned = collect_hash_pinned_relpaths(dest)
    changed = 0
    for path in dest.rglob("*"):
        if not path.is_file():
            continue
        rel = path.relative_to(dest).as_posix()
        if not _should_scrub_file(rel, path, dest, pinned):
            continue
        raw = path.read_bytes()
        new = scrub_file_bytes(raw)
        if new != raw:
            path.write_bytes(new)
            changed += 1
    return changed


def main() -> None:
    if len(sys.argv) != 2:
        raise SystemExit("usage: scrub_anon_mirror.py DEST_DIR")
    dest = Path(sys.argv[1])
    if not dest.is_dir():
        raise SystemExit(f"missing directory: {dest}")
    scrub_tree(dest)


if __name__ == "__main__":
    main()