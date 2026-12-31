#!/usr/bin/env python3
"""Emit body_pages= and references_page= for check_track_c_anon_pdf.sh."""

from __future__ import annotations

import importlib.util
import sys
from pathlib import Path

_HERE = Path(__file__).resolve().parent
_spec = importlib.util.spec_from_file_location(
    "track_c_anon_pdf_checks", _HERE / "track_c_anon_pdf_checks.py"
)
if _spec is None or _spec.loader is None:
    raise SystemExit("track_c_anon_pdf_checks.py missing")
_checks = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(_checks)


def main() -> None:
    if len(sys.argv) != 4:
        raise SystemExit("usage: check_track_c_anon_pdf_body.py PDF TOTAL_PAGES MAX_BODY")
    pdf = Path(sys.argv[1])
    total_pages = int(sys.argv[2])
    max_body = int(sys.argv[3])
    ref_page = _checks.references_page_in_pdf(pdf, total_pages)
    if ref_page is None:
        raise SystemExit(
            "could not locate References section heading in anonymised PDF "
            "(expected a page starting with REFERENCES or References)"
        )
    body_pages = _checks.body_page_count(ref_page)
    if body_pages < 1:
        raise SystemExit(f"invalid references_page={ref_page} for PDF with {total_pages} pages")
    if body_pages > max_body:
        raise SystemExit(
            f"body page count {body_pages} before References (page {ref_page}) exceeds limit {max_body}"
        )
    print(f"body_pages={body_pages}")
    print(f"references_page={ref_page}")


if __name__ == "__main__":
    main()