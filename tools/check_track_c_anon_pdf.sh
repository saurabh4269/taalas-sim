#!/usr/bin/env bash
# CI gate: anonymised Track C PDF has no deanonymising strings and respects page budget.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PDF="${1:-${ROOT}/paper/track_c/main_anon.pdf}"
# FCCM long papers: 8 pages excluding references; allow two pages for bibliography in CI.
MAX_PAGES="${TRACK_C_MAX_PAGES:-10}"
MAX_BODY_PAGES="${TRACK_C_MAX_BODY_PAGES:-8}"
ENFORCE_BODY="${TRACK_C_ENFORCE_BODY_PAGES:-0}"

if [[ ! -f "$PDF" ]]; then
  echo "missing PDF: $PDF" >&2
  exit 1
fi

for bin in pdftotext pdfinfo; do
  if ! command -v "$bin" >/dev/null 2>&1; then
    echo "required command not found: $bin" >&2
    exit 1
  fi
done

PAGES="$(pdfinfo "$PDF" | awk '/^Pages:/ {print $2}')"
# Temporary: verify_anon_paper_rebuild.sh sets SKIP=1 until PR #115 lands (see comment there).
SKIP_TOTAL="${TRACK_C_SKIP_TOTAL_PAGE_CAP:-0}"
if [[ "$SKIP_TOTAL" != "1" ]]; then
  if [[ -z "$PAGES" ]] || [[ "$PAGES" -gt "$MAX_PAGES" ]]; then
    echo "page count ${PAGES:-?} exceeds limit ${MAX_PAGES}" >&2
    exit 1
  fi
elif [[ -z "$PAGES" ]]; then
  echo "could not read PDF page count" >&2
  exit 1
elif [[ "$PAGES" -gt "$MAX_PAGES" ]]; then
  echo "WARNING: page count ${PAGES} exceeds limit ${MAX_PAGES} (TRACK_C_SKIP_TOTAL_PAGE_CAP=1; paper.yml still enforces cap)" >&2
fi

AUX="${PDF%.pdf}.aux"
if [[ ! -f "$AUX" ]]; then
  echo "missing aux for anon PDF body gate: $AUX (build with make -C paper/track_c anon)" >&2
  exit 1
fi

BODY_RESULT="$(python3 "${ROOT}/tools/check_track_c_anon_pdf_body.py" "$PDF" "$PAGES" "$MAX_BODY_PAGES" "$AUX")"
BODY_PAGES="$(printf '%s' "$BODY_RESULT" | awk -F= '/^body_pages=/ {print $2}')"
REF_PAGE="$(printf '%s' "$BODY_RESULT" | awk -F= '/^references_page=/ {print $2}')"
LAST_BODY_AUX="$(printf '%s' "$BODY_RESULT" | awk -F= '/^last_body_page_aux=/ {print $2}')"
if [[ -z "$BODY_PAGES" ]]; then
  echo "could not read body_pages from ${AUX}" >&2
  exit 1
fi
if [[ "$BODY_PAGES" -gt "$MAX_BODY_PAGES" ]]; then
  if [[ "$ENFORCE_BODY" == "1" ]]; then
    echo "body page count ${BODY_PAGES} (\\label{lastbodypage} in ${AUX}) exceeds limit ${MAX_BODY_PAGES}" >&2
    exit 1
  fi
  echo "WARNING: body page count ${BODY_PAGES} (\\label{lastbodypage} in ${AUX}) exceeds limit ${MAX_BODY_PAGES}; TRACK_C_ENFORCE_BODY_PAGES=0 (report-only)" >&2
fi

TEXT="$(pdftotext "$PDF" -)"
export LC_ALL=C
for needle in saurabh gupta iitb taalas-sim /home/ /workspace/; do
  if echo "$TEXT" | grep -qiF "$needle"; then
    echo "forbidden string in anonymised PDF: $needle" >&2
    exit 1
  fi
done

# IEEE double-blind: no github.com author repo URLs in body text.
if echo "$TEXT" | grep -qiE 'github\.com/[^/]+/taalas'; then
  echo "forbidden github repo URL in anonymised PDF" >&2
  exit 1
fi

echo "anon PDF ok: pages=${PAGES} (limit ${MAX_PAGES}); body=${BODY_PAGES} (limit ${MAX_BODY_PAGES}, lastbodypage label=${LAST_BODY_AUX}); references_page=${REF_PAGE}"