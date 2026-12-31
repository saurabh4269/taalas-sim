#!/usr/bin/env python3
"""Emit body_pages= from main_anon.aux \\label{lastbodypage}; heuristic cross-check only."""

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
    if len(sys.argv) not in (4, 5):
        raise SystemExit(
            "usage: check_track_c_anon_pdf_body.py PDF TOTAL_PAGES MAX_BODY [AUX_PATH]"
        )
    pdf = Path(sys.argv[1])
    total_pages = int(sys.argv[2])
    max_body = int(sys.argv[3])
    aux = Path(sys.argv[4]) if len(sys.argv) == 5 else pdf.with_suffix(".aux")

    try:
        body_pages = _checks.last_body_page_from_aux(aux)
    except ValueError as exc:
        raise SystemExit(str(exc)) from exc

    if body_pages > max_body:
        raise SystemExit(
            f"body page count {body_pages} from \\label{{{_checks.LAST_BODY_PAGE_LABEL}}} "
            f"in {aux} exceeds limit {max_body}"
        )
    if body_pages > total_pages:
        raise SystemExit(
            f"body page count {body_pages} from aux exceeds PDF page count {total_pages}"
        )

    heuristic_ref = _checks.references_page_in_pdf(pdf, total_pages)
    _checks.warn_if_heuristic_disagrees(body_pages, heuristic_ref)

    # Bibliography may start on last body page or the next page.
    references_page = (
        heuristic_ref if heuristic_ref is not None else min(body_pages + 1, total_pages)
    )

    print(f"body_pages={body_pages}")
    print(f"last_body_page_aux={body_pages}")
    print(f"references_page_heuristic={heuristic_ref if heuristic_ref is not None else ''}")
    print(f"references_page={references_page}")
    print(f"aux_path={aux}")


if __name__ == "__main__":
    main()