#!/usr/bin/env bash
# Rebuild anonymised Track C PDF from the export bundle only (no maintainer scrub scripts).
set -euo pipefail

_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$_SCRIPT_DIR/.." && pwd)"
cd "$ROOT"
export PYTHONPATH="${ROOT}"

for bin in make pdflatex bibtex python3; do
  if ! command -v "$bin" >/dev/null 2>&1; then
    echo "paper reproduction requires: $bin" >&2
    exit 1
  fi
done

required=(
  paper/track_c/main.tex
  paper/track_c/Makefile
  paper/refs.bib
  eval/track_c/pipeline.py
  eval/lint_paper_numbers.py
  eval/lint_track_c_manifest.py
  tools/check_track_c_anon_pdf.sh
  Makefile
  requirements.txt
)
for path in "${required[@]}"; do
  if [[ ! -e "$path" ]]; then
    echo "paper reproduction missing: $path" >&2
    exit 1
  fi
done

if [[ ! -x .venv/bin/python ]]; then
  python3 -m venv .venv
  .venv/bin/pip install -r requirements.txt
fi
PY="${ROOT}/.venv/bin/python"

echo "=== track C pipeline (bundle tree) ==="
PYTHONPATH="$ROOT" "$PY" -m eval.track_c.pipeline

echo "=== anonymised PDF build ==="
make -C paper/track_c anon

echo "=== lint committed numbers ==="
PYTHONPATH="$ROOT" "$PY" eval/lint_paper_numbers.py
PYTHONPATH="$ROOT" "$PY" eval/lint_track_c_manifest.py

echo "=== PDF hygiene ==="
TRACK_C_SKIP_TOTAL_PAGE_CAP="${TRACK_C_SKIP_TOTAL_PAGE_CAP:-1}" \
  bash tools/check_track_c_anon_pdf.sh paper/track_c/main_anon.pdf

echo "paper reproduction ok: $ROOT/paper/track_c/main_anon.pdf"