#!/usr/bin/env python3
"""Page-budget helpers for tools/check_track_c_anon_pdf.sh."""

from __future__ import annotations

import re
import subprocess
from pathlib import Path

# IEEEtran sometimes omits an extractable REFERENCES line; numbered bib items still appear.
REFERENCES_HEADING = re.compile(r"^\s*(?:\d+\s+)?REFERENCES\s*$", re.I)
IEEE_BIB_LINE = re.compile(r"^\[\d+\]\s+\S")


def _line_is_references_heading(line: str) -> bool:
    stripped = line.strip()
    if not stripped:
        return False
    collapsed = re.sub(r"\s+", " ", stripped)
    if REFERENCES_HEADING.match(collapsed):
        return True
    if collapsed.upper() == "REFERENCES":
        return True
    return False


def bibliography_line_count(text: str) -> int:
    return sum(1 for line in text.splitlines() if IEEE_BIB_LINE.match(line.strip()))


def references_page_from_page_texts(page_texts: list[str]) -> int | None:
    """1-based page index where the bibliography section starts, or None."""
    for index, text in enumerate(page_texts, start=1):
        for line in text.splitlines():
            if _line_is_references_heading(line):
                return index
    for index, text in enumerate(page_texts, start=1):
        if index < 4:
            continue
        if bibliography_line_count(text) >= 2:
            return index
    for index, text in enumerate(page_texts, start=1):
        if index < 6:
            continue
        if bibliography_line_count(text) >= 1:
            return index
    return None


def references_page_in_pdf(pdf: Path, total_pages: int) -> int | None:
    texts: list[str] = []
    for page in range(1, total_pages + 1):
        proc = subprocess.run(
            [
                "pdftotext",
                "-layout",
                "-f",
                str(page),
                "-l",
                str(page),
                str(pdf),
                "-",
            ],
            capture_output=True,
            text=True,
            check=False,
        )
        texts.append(proc.stdout if proc.returncode == 0 else "")
    return references_page_from_page_texts(texts)


def body_page_count(references_page: int) -> int:
    """Manuscript pages before the References section (FCCM: exclude references)."""
    return references_page - 1