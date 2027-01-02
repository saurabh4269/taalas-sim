#!/usr/bin/env python3
"""FCCM long-paper page budget check for anonymised Track C PDF.

FCCM 2027 long papers: at most 8 pages excluding references
(https://www.fccm.org/call-for-papers-2027/, HotCRP https://fccm27.hotcrp.com/).
References are not counted toward the 8-page body limit; the CFP does not cap
reference length. Body extent is taken from \\label{lastbodypage} in main_anon.aux.
"""

from __future__ import annotations

import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PDF = ROOT / "paper" / "track_c" / "main_anon.pdf"
AUX = ROOT / "paper" / "track_c" / "main_anon.aux"
GATE = ROOT / "tools" / "check_track_c_anon_pdf.sh"
REPORT = ROOT / "paper" / "track_c" / "generated" / "fccm_page_budget_report.md"
MAX_BODY = int(os.environ.get("TRACK_C_MAX_BODY_PAGES", "8"))


def _parse_body_output(text: str) -> dict[str, str]:
    out: dict[str, str] = {}
    for line in text.splitlines():
        if "=" in line:
            k, v = line.split("=", 1)
            out[k.strip()] = v.strip()
    return out


def main() -> int:
    if not PDF.is_file():
        print(
            "track_c anon page lint: skip (no paper/track_c/main_anon.pdf; "
            "build with make track-c-pipeline && make -C paper/track_c anon)",
            file=sys.stderr,
        )
        return 0

    env = os.environ.copy()
    env.setdefault("TRACK_C_ENFORCE_BODY_PAGES", "1")
    env.setdefault("TRACK_C_ENFORCE_TOTAL_PAGE_CAP", "0")

    proc = subprocess.run(
        ["bash", str(GATE), str(PDF)],
        cwd=ROOT,
        env=env,
        capture_output=True,
        text=True,
    )
    stderr = proc.stderr or ""
    stdout = proc.stdout or ""

    pages_line = ""
    for line in (stdout + "\n" + stderr).splitlines():
        if line.startswith("FCCM page budget:") or "anon PDF ok:" in line:
            pages_line = line
            break

    # Re-read body metrics for report file
    body_proc = subprocess.run(
        [
            sys.executable,
            str(ROOT / "tools" / "check_track_c_anon_pdf_body.py"),
            str(PDF),
            str(_pdf_pages(PDF)),
            str(MAX_BODY),
            str(AUX),
        ],
        cwd=ROOT,
        capture_output=True,
        text=True,
    )
    metrics = _parse_body_output(body_proc.stdout)
    total = _pdf_pages(PDF)
    body = int(metrics.get("body_pages", "0") or "0")
    ref_page = metrics.get("references_page", "")
    try:
        ref_start = int(ref_page) if ref_page else body + 1
    except ValueError:
        ref_start = body + 1
    ref_pages = max(0, total - ref_start + 1) if ref_start <= total else 0
    body_over = max(0, body - MAX_BODY)

    lines = [
        "# FCCM 2027 Track C anon PDF page budget",
        "",
        "Source: [FCCM 2027 CFP](https://www.fccm.org/call-for-papers-2027/) — "
        "long papers **at most 8 pages (excluding references)**; appendix not "
        "mentioned as a separate submission category.",
        "",
        f"| Metric | Count | Limit |",
        f"|--------|------:|------:|",
        f"| Total PDF pages | {total} | (references uncapped by CFP) |",
        f"| Body pages (`\\\\label{{lastbodypage}}`) | {body} | {MAX_BODY} |",
        f"| Reference pages (heuristic from page {ref_start}) | {ref_pages} | — |",
        f"| Body overflow | {body_over} | must be 0 for submission |",
        "",
    ]
    if body_over > 0:
        lines.append(
            f"**Overflow:** body exceeds FCCM long-paper budget by **{body_over}** page(s). "
            "Trim or restructure body content; do not count bibliography toward the 8-page cap."
        )
    else:
        lines.append("**Body fits** the FCCM 8-page excluding-references limit.")
    lines.append("")
    REPORT.parent.mkdir(parents=True, exist_ok=True)
    REPORT.write_text("\n".join(lines))

    print("\n".join(lines))
    if pages_line:
        print(pages_line)
    if proc.returncode != 0:
        print(stderr, file=sys.stderr)
        print(stdout, file=sys.stderr)
        return proc.returncode
    print(f"track_c anon page lint ok (report: {REPORT.relative_to(ROOT)})")
    return 0


def _pdf_pages(pdf: Path) -> int:
    r = subprocess.run(
        ["pdfinfo", str(pdf)],
        capture_output=True,
        text=True,
        check=True,
    )
    for line in r.stdout.splitlines():
        if line.startswith("Pages:"):
            return int(line.split()[-1])
    raise SystemExit(f"could not read page count from {pdf}")


if __name__ == "__main__":
    raise SystemExit(main())