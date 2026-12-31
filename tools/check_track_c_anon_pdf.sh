#!/usr/bin/env bash
# CI gate: anonymised Track C PDF has no deanonymising strings and respects page budget.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PDF="${1:-${ROOT}/paper/track_c/main_anon.pdf}"
# FCCM long papers: 8 pages of body (incl. acknowledgment); allow bibliography pages in CI total.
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
if [[ -z "$PAGES" ]] || [[ "$PAGES" -gt "$MAX_PAGES" ]]; then
  echo "page count ${PAGES:-?} exceeds limit ${MAX_PAGES}" >&2
  exit 1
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

# PDF document properties (Author/Creator/Producer/XMP leaks).
META_BLOCK="$(pdfinfo "$PDF" 2>/dev/null || true)"
META_NEEDLES=(
  saurabh
  gupta
  iitb
  taalas-sim
  cursor
  github.com/saurabh
)
for needle in "${META_NEEDLES[@]}"; do
  if echo "$META_BLOCK" | grep -qiF "$needle"; then
    echo "forbidden metadata in anonymised PDF ($needle)" >&2
    pdfinfo "$PDF" >&2 || true
    exit 1
  fi
done

TEXT="$(pdftotext "$PDF" -)"
LC_ALL=C
FORBIDDEN=(
  saurabh
  gupta
  iitb
  taalas
  taalas-sim
  '/home/'
  '/workspace/'
  'Mumbai'
  'Bombay'
  'Indian Institute'
  '@iitb'
)
for needle in "${FORBIDDEN[@]}"; do
  if echo "$TEXT" | grep -qiF "$needle"; then
    echo "forbidden string in anonymised PDF: $needle" >&2
    exit 1
  fi
done

# IEEE double-blind: no GitHub URLs in body text.
if echo "$TEXT" | grep -qiF 'github.com/'; then
  echo "forbidden github.com URL in anonymised PDF" >&2
  exit 1
fi
if echo "$TEXT" | grep -qiE 'github\.com/[^/]+/taalas'; then
  echo "forbidden github repo URL in anonymised PDF" >&2
  exit 1
fi

# Hyperlink destinations (pdftotext -bbox is heavy; strings on raw PDF is a cheap net).
if command -v strings >/dev/null 2>&1; then
  RAW="$(strings "$PDF")"
  if echo "$RAW" | grep -qiE 'github\.com/saurabh|/home/[^ ]+|/workspace/[^ ]+'; then
    echo "forbidden URL/path in PDF object stream" >&2
    exit 1
  fi
fi

echo "anon PDF ok: pages=${PAGES} (limit ${MAX_PAGES}); body=${BODY_PAGES} (limit ${MAX_BODY_PAGES}, lastbodypage label=${LAST_BODY_AUX}); references_page=${REF_PAGE}"