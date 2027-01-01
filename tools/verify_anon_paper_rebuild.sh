#!/usr/bin/env bash
# Rebuild anonymised Track C PDF from an exported tree only (fail-closed on missing deps).
set -euo pipefail

DEST="${1:?usage: verify_anon_paper_rebuild.sh EXPORT_ROOT}"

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

echo "=== re-scrub after pipeline (host paths in generated/) ==="
bash tools/scrub_anon_mirror.sh "$DEST"

echo "=== lint paper numbers ==="
python3 eval/lint_paper_numbers.py
# FCCM body cap (8 pp excl. refs): report-only here until manuscript trim lands.
# Fatal enforcement: repo `make lint-paper` and `paper.yml` job `track-c-anon`.
TRACK_C_ENFORCE_BODY_PAGES=0 TRACK_C_ENFORCE_TOTAL_PAGE_CAP=0 \
  python3 eval/lint_track_c_anon_pages.py
python3 eval/lint_track_c_manifest.py

echo "=== anon PDF hygiene ==="
TRACK_C_ENFORCE_BODY_PAGES=0 TRACK_C_ENFORCE_TOTAL_PAGE_CAP=0 \
  bash tools/check_track_c_anon_pdf.sh paper/track_c/main_anon.pdf

echo "anon paper rebuild ok: $DEST/paper/track_c/main_anon.pdf"