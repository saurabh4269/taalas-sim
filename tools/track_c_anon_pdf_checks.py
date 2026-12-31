#!/usr/bin/env python3
"""Page-budget helpers for tools/check_track_c_anon_pdf.sh."""

from __future__ import annotations

import re
import subprocess
import sys
from pathlib import Path

LAST_BODY_PAGE_LABEL = "lastbodypage"
AUX_LABEL_RE = re.compile(
    rf"\\newlabel\{{{re.escape(LAST_BODY_PAGE_LABEL)}\}}\{{\{{[^{{}}]*\}}\{{(\d+)"
)

# Cross-check only (IEEEtran often omits an extractable REFERENCES heading).
REFERENCES_HEADING = re.compile(r"^\s*(?:\d+\s+)?REFERENCES\s*$", re.I)
IEEE_BIB_LINE = re.compile(r"^\[\d+\]\s+\S")


def last_body_page_from_aux(aux_path: Path) -> int:
    if not aux_path.is_file():
        raise ValueError(f"missing LaTeX aux file: {aux_path}")
    text = aux_path.read_text(errors="replace")
    match = AUX_LABEL_RE.search(text)
    if not match:
        raise ValueError(
            f"missing \\newlabel{{{LAST_BODY_PAGE_LABEL}}} in {aux_path} "
            f"(add \\label{{{LAST_BODY_PAGE_LABEL}}} immediately before \\bibliography in "
            "paper/track_c/main.tex)"
        )
    page = int(match.group(1))
    if page < 1:
        raise ValueError(f"invalid last body page {page} in {aux_path}")
    return page


def _line_is_references_heading(line: str) -> bool:
    stripped = line.strip()
    if not stripped:
        return False
    collapsed = re.sub(r"\s+", " ", stripped)
    if REFERENCES_HEADING.match(collapsed):
        return True
    return collapsed.upper() == "REFERENCES"


def bibliography_line_count(text: str) -> int:
    return sum(1 for line in text.splitlines() if IEEE_BIB_LINE.match(line.strip()))


def references_page_from_page_texts(page_texts: list[str]) -> int | None:
    """Heuristic bibliography start page (1-based); None if uncertain."""
    for index, text in enumerate(page_texts, start=1):
        for line in text.splitlines():
            if _line_is_references_heading(line):
                return index
    for index, text in enumerate(page_texts, start=1):
        if index < 4:
            continue
        if bibliography_line_count(text) >= 2:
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


def warn_if_heuristic_disagrees(
    body_pages: int,
    heuristic_ref_page: int | None,
    *,
    stream: object = sys.stderr,
) -> None:
    if heuristic_ref_page is None:
        print(
            "anon PDF warning: pdftotext heuristic could not locate References "
            f"(aux body_pages={body_pages})",
            file=stream,
        )
        return
    allowed = {body_pages, body_pages + 1}
    if heuristic_ref_page not in allowed:
        print(
            "anon PDF warning: References heuristic page "
            f"{heuristic_ref_page} disagrees with aux lastbodypage body "
            f"{body_pages} (expected references on page {body_pages} or "
            f"{body_pages + 1})",
            file=stream,
        )


def body_page_count(references_page: int) -> int:
    """Legacy helper: body pages before a detected References page."""
    return references_page - 1