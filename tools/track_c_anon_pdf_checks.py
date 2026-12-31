#!/usr/bin/env python3
"""Page-budget helpers for tools/check_track_c_anon_pdf.sh."""

from __future__ import annotations

import re
import subprocess
from pathlib import Path

REFERENCES_HEADING = re.compile(r"^REFERENCES$|^References$")


def references_page_from_page_texts(page_texts: list[str]) -> int | None:
    """1-based page index where the bibliography section starts, or None."""
    for index, text in enumerate(page_texts, start=1):
        for line in text.splitlines():
            stripped = line.strip()
            if not stripped:
                continue
            if REFERENCES_HEADING.match(stripped):
                return index
    return None


def references_page_in_pdf(pdf: Path, total_pages: int) -> int | None:
    texts: list[str] = []
    for page in range(1, total_pages + 1):
        proc = subprocess.run(
            ["pdftotext", "-f", str(page), "-l", str(page), str(pdf), "-"],
            capture_output=True,
            text=True,
            check=False,
        )
        texts.append(proc.stdout if proc.returncode == 0 else "")
    return references_page_from_page_texts(texts)


def body_page_count(references_page: int) -> int:
    """Manuscript pages before the References section (FCCM: exclude references)."""
    return references_page - 1