#!/usr/bin/env python3
"""Fail if paper/*.tex quantitative claims lack an evidence label or source.

Rules:
- Every \\caption{...} must contain an evidence keyword.
- The abstract must contain an evidence keyword somewhere in the block.
- Lines that assert hardware/tool quantities must contain an evidence keyword
  on the same line or use \\evid{value}{label}{source}.
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PAPER = ROOT / "paper"

EVIDENCE_WORDS = re.compile(
    r"\b(measured|simulated|estimated|projected|published|press|unmeasured|"
    r"unverified|derived|descriptive|archived|model-dependent|reported|"
    r"planned|not yet|tool estimate|post-route)\b",
    re.I,
)

EVID_MACRO = re.compile(r"\\evid\s*\{")

NUMBER = re.compile(r"\d[\d,{}\.]*\d|\d{2,}")

# Quantitative hardware / tool claim triggers (not bare architecture dimensions).
CLAIM = re.compile(
    r"(SLICE[_\\]LUT|LUT4|LUT6|RAMB|BRAM|MHz|mW|mm\^?\{?2\}?|tok/s|tokens/s|"
    r"RSS|overused|bitstream|utilization|slack|power|violation|Yosys|nextpnr|"
    r"OpenSTA|LibreLane|peak|wall|pack|route|fmax|GHz|TOPS/W)",
    re.I,
)

EXEMPT_LINE = re.compile(
    r"\\(cite|ref|label|bibitem|usepackage|documentclass|ifdefined|else|fi|"
    r"input|includegraphics|href|texttt\{b9e3643|footnote)"
)


def strip_comments(text: str) -> str:
    out = []
    for line in text.splitlines():
        if SECTION_LABEL.search(line):
            out.append(line)
            continue
        if line.strip().startswith("%"):
            continue
        out.append(re.sub(r"(?<!\\)%.*", "", line))
    return "\n".join(out)


def extract_caption_blocks(tex: str) -> list[str]:
    return re.findall(r"\\caption\{([^}]*)\}", tex, re.S)


def extract_abstract(tex: str) -> str | None:
    m = re.search(r"\\begin\{abstract\}(.*?)\\end\{abstract\}", tex, re.S)
    return m.group(1) if m else None


SECTION_LABEL = re.compile(r"%\s*evidence-label:\s*(\w+)", re.I)


def lint_file(path: Path) -> list[str]:
    raw = strip_comments(path.read_text())
    errors: list[str] = []
    section_scope: str | None = None

    for cap in extract_caption_blocks(raw):
        if not EVIDENCE_WORDS.search(cap):
            errors.append(f"{path}: caption missing evidence keyword: {cap[:90]!r}")

    abstract = extract_abstract(raw)
    if abstract is not None and not EVIDENCE_WORDS.search(abstract):
        errors.append(f"{path}: abstract lacks any evidence keyword")

    in_tabular = False
    in_abstract = False
    for lineno, line in enumerate(raw.splitlines(), start=1):
        m_scope = SECTION_LABEL.search(line)
        if m_scope:
            section_scope = m_scope.group(1).lower()
            continue
        if re.match(r"\\section", line.strip()):
            section_scope = None
        if EXEMPT_LINE.search(line):
            continue
        if "\\begin{abstract}" in line:
            in_abstract = True
        if "\\end{abstract}" in line:
            in_abstract = False
            continue
        if "\\begin{tabular" in line:
            in_tabular = True
        if "\\end{tabular" in line:
            in_tabular = False
        if in_tabular or in_abstract:
            continue
        if "\\begin{abstract}" in line or "\\end{abstract}" in line:
            continue
        if not NUMBER.search(line) or not CLAIM.search(line):
            continue
        if section_scope in {
            "archived",
            "estimated",
            "architectural",
            "published",
            "simulated",
            "projected",
            "measured",
            "measured_eda",
            "descriptive",
        }:
            continue
        if EVID_MACRO.search(line) or EVIDENCE_WORDS.search(line):
            continue
        errors.append(
            f"{path}:{lineno}: quantitative claim without evidence label: {line.strip()[:110]}"
        )

    return errors


def lint_headline_claim_manifest() -> list[str]:
    """Every committed headline claim must resolve to a generated macro value."""
    errors: list[str] = []
    manifest_path = ROOT / "paper" / "track_c" / "generated" / "headline_claims.json"
    tex_path = ROOT / "paper" / "track_c" / "generated" / "macros_headline_claims.tex"
    if not manifest_path.is_file() or not tex_path.is_file():
        return [
            f"{manifest_path}: missing (run make track-c-pipeline / headline_claims.py)"
        ]
    doc = json.loads(manifest_path.read_text())
    tex = tex_path.read_text()
    macro_claim_ids = {
        "production_calibration_rows",
        "t16_all_seed_row_count",
        "t16_all_seed_lut_mae",
        "t16_all_seed_fmax_mae",
        "tournament_scorer_receipts",
        "tournament_primary_workloads",
        "geometry_nonlogic_matches",
        "negative_bram_predictions",
    }
    for claim in doc.get("claims") or []:
        cid = claim.get("id")
        value = claim.get("value")
        if value is None:
            errors.append(f"claim {cid}: unresolved value ({claim.get('source')})")
            continue
        if cid not in macro_claim_ids:
            continue
        if isinstance(value, float):
            needle = f"{value:.2f}"
            if needle not in tex and str(int(value)) not in tex:
                errors.append(f"claim {cid}: macro file missing formatted value {value}")
        elif str(value) not in tex:
            errors.append(f"claim {cid}: macro file missing value {value}")
    return errors


def lint_track_c_manifest_alignment() -> list[str]:
    """Cross-check headline Track C counts and denominators against canonical manifest."""
    errors: list[str] = []
    manifest_path = ROOT / "paper" / "track_c" / "generated" / "population_manifest.json"
    tex_path = PAPER / "track_c" / "main.tex"
    if not manifest_path.is_file():
        results = ROOT / "results"
        if results.is_dir() and any(results.glob("p_storage_*.json")):
            try:
                root_s = str(ROOT)
                if root_s not in sys.path:
                    sys.path.insert(0, root_s)
                from eval.track_c.population_manifest import write_population_manifest

                write_population_manifest()
            except Exception as exc:
                return [f"{manifest_path}: could not be built from results/: {exc}"]
        else:
            return [
                f"{manifest_path}: missing (run make track-c-pipeline before paper lint)"
            ]
    if not tex_path.is_file():
        return []
    doc = json.loads(manifest_path.read_text())
    tex = strip_comments(tex_path.read_text())
    prod = doc["pools"]["production_multi_image_calibration"]["count"]
    bal = doc["pools"]["balanced_seed_calibration"]["count"]
    groups = doc["tournament_workload_groups"]
    if str(prod) not in tex:
        errors.append(f"{tex_path}: missing production calibration count {prod}")
    if str(bal) not in tex:
        errors.append(f"{tex_path}: missing balanced calibration count {bal} (sensitivity pool)")
    if str(groups["fit_disjoint_workload_group_count"]) not in tex:
        errors.append(
            f"{tex_path}: missing fit-disjoint workload group count "
            f"{groups['fit_disjoint_workload_group_count']}"
        )
    if re.search(r"/\{?740\}?|,600\},\s*\n.*740", tex):
        errors.append(f"{tex_path}: erroneous RAMB36 denominator 740 (use 365 per DS180)")
    if not re.search(r"RAMB36.*365|/365", tex):
        errors.append(f"{tex_path}: DF_max block should cite 365 RAMB36-equiv capacity (DS180)")
    if re.search(r"twelve\s+independent", tex, re.I):
        errors.append(f"{tex_path}: drop 'twelve independent' workload wording (A5)")
    return errors


def main() -> int:
    paths = (
        sorted(PAPER.glob("*.tex"))
        + sorted((PAPER / "sections").glob("*.tex"))
        + sorted((PAPER / "track_c").glob("*.tex"))
    )
    if not paths:
        print("no paper tex files", file=sys.stderr)
        return 1
    all_err: list[str] = []
    for path in paths:
        all_err.extend(lint_file(path))
    all_err.extend(lint_track_c_manifest_alignment())
    all_err.extend(lint_headline_claim_manifest())
    if all_err:
        print("paper number lint failed:", file=sys.stderr)
        for e in all_err:
            print(e, file=sys.stderr)
        return 1
    print(f"paper number lint ok ({len(paths)} files)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())