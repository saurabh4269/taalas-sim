#!/usr/bin/env bash
# Rebuild anonymised Track C PDF from an exported tree only (fail-closed on missing deps).
set -euo pipefail

_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
_REPO_ROOT="$(cd "$_SCRIPT_DIR/.." && pwd)"
DEST="${1:?usage: verify_anon_paper_rebuild.sh EXPORT_ROOT}"
ORIGINAL="${ANON_ORIGINAL_ROOT:-$_REPO_ROOT}"

cd "$DEST"
export PYTHONPATH="${DEST}"

ROOT_MANIFEST="${DEST}/tools/anon_mirror_manifest.txt"
if [[ ! -f "$ROOT_MANIFEST" ]]; then
  echo "missing manifest in export: $ROOT_MANIFEST" >&2
  exit 1
fi

required=(
  paper/track_c/main.tex
  paper/track_c/Makefile
  paper/refs.bib
  paper/sections/fccm_related_work.tex
  paper/sections/logic_exclusion_and_equiv.tex
  eval/track_c/pipeline.py
  eval/lint_paper_numbers.py
  eval/lint_track_c_manifest.py
  tools/check_track_c_anon_pdf.sh
  tools/scrub_anon_mirror.sh
  Makefile
  requirements.txt
)
for path in "${required[@]}"; do
  if [[ ! -e "$path" ]]; then
    echo "anon paper rebuild missing dependency: $path" >&2
    exit 1
  fi
done

for bin in make pdflatex bibtex python3; do
  if ! command -v "$bin" >/dev/null 2>&1; then
    echo "anon paper rebuild requires: $bin" >&2
    exit 1
  fi
done

echo "=== make track-c-pipeline (export tree) ==="
make track-c-pipeline

echo "=== make -C paper/track_c anon ==="
make -C paper/track_c anon

echo "=== re-scrub + re-seal after pipeline (host paths in generated/) ==="
ANON_SKIP_LEAK_SCAN=1 bash tools/scrub_anon_mirror.sh "$DEST"
python3 "${ORIGINAL}/tools/anon_reseal_hash_pinned.py" "$DEST"
python3 "${ORIGINAL}/tools/scan_anon_export_strict.py" "$DEST"

echo "=== lint paper numbers ==="
make lint-paper
python3 eval/lint_track_c_manifest.py

echo "=== anon PDF hygiene ==="
# Leaks + body (report-only via caller env).
# TODO(#115): drop TRACK_C_SKIP_TOTAL_PAGE_CAP once PR #115 merges (8-page anon PDF on main).
# Measured 2026-12-31 (eb852e9): export rebuild matches #115 track-c-anon (8 total, 7 body).
# Pre-#115 manuscript on #124: paper.yml ~10 pp; export rebuild ~11 pp because make anon
# re-runs the pipeline against the export results/ mirror (differs from full checkout).
# paper.yml track-c-anon still enforces TRACK_C_MAX_PAGES=10 fatally.
TRACK_C_SKIP_TOTAL_PAGE_CAP=1 bash tools/check_track_c_anon_pdf.sh paper/track_c/main_anon.pdf

echo "anon paper rebuild ok: $DEST/paper/track_c/main_anon.pdf"