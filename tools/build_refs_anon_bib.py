#!/usr/bin/env python3
"""Emit paper/refs_anon.bib: same keys as refs.bib but safe for double-blind PDF text."""

from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "paper" / "refs.bib"
RELATED = ROOT / "paper" / "track_c" / "refs_related.bib"
DST = ROOT / "paper" / "refs_anon.bib"

DROP_KEYS = frozenset({"taalas-blog", "taalas-eetimes", "taalas-nextplatform"})
ANON_GITHUB_KEYS = frozenset({"gategpt", "zybogpt", "bakedweights"})

ENTRY_START = re.compile(r"^@\w+\{([^,\s]+)", re.I)


def _split_entries(text: str) -> list[tuple[str, str]]:
    entries: list[tuple[str, str]] = []
    cur_key = ""
    cur_lines: list[str] = []
    depth = 0
    for line in text.splitlines():
        if depth == 0:
            m = ENTRY_START.match(line.strip())
            if m:
                if cur_key:
                    entries.append((cur_key, "\n".join(cur_lines).rstrip() + "\n"))
                cur_key = m.group(1)
                cur_lines = [line]
                depth = line.count("{") - line.count("}")
                continue
        else:
            cur_lines.append(line)
            depth += line.count("{") - line.count("}")
            if depth <= 0:
                entries.append((cur_key, "\n".join(cur_lines).rstrip() + "\n"))
                cur_key = ""
                cur_lines = []
                depth = 0
    if cur_key:
        entries.append((cur_key, "\n".join(cur_lines).rstrip() + "\n"))
    return entries


def _scrub_entry(key: str, body: str) -> str | None:
    if key in DROP_KEYS:
        return None
    if key == "taalas-patent":
        key = "hardwired-patent"
        body = re.sub(r"^@\w+\{taalas-patent,", "@misc{hardwired-patent,", body, count=1)
    out_lines: list[str] = []
    for line in body.splitlines():
        low = line.lower()
        if "url =" in low and "github.com" in low:
            continue
        if "howpublished" in low and "\\url{" in low and "taalas" in low:
            continue
        if "url =" in low and "taalas" in low:
            continue
        out_lines.append(line)
    body = "\n".join(out_lines)
    if key in ANON_GITHUB_KEYS:
        body = re.sub(
            r"howpublished\s*=\s*\{GitHub repository\}",
            "howpublished = {Open-source software repository}",
            body,
            flags=re.I,
        )
    # Titles that deanonymise vendor in anon PDF.
    body = re.sub(
        r"title\s*=\s*\{Taalas[^}]*\}",
        "title = {Commercial hardwired inference (press report)}",
        body,
        flags=re.I,
    )
    body = re.sub(r"author\s*=\s*\{\{Taalas\}\}", "author = {{Anonymous vendor}}", body)
    return body.rstrip() + "\n"


def main() -> None:
    text = SRC.read_text(encoding="utf-8")
    if RELATED.is_file():
        text = text.rstrip() + "\n\n" + RELATED.read_text(encoding="utf-8")
    blocks: list[str] = []
    for key, block in _split_entries(text):
        scrubbed = _scrub_entry(key, block)
        if scrubbed:
            blocks.append(scrubbed)
    DST.write_text("\n".join(blocks) + ("\n" if blocks else ""), encoding="utf-8")


if __name__ == "__main__":
    main()