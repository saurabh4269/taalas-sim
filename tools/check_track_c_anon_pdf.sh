#!/usr/bin/env bash
# CI gate: anonymised Track C PDF has no deanonymising strings and respects page budget.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PDF="${1:-${ROOT}/paper/track_c/main_anon.pdf}"
# FCCM: 8 pp body excluding references; allow bibliography pages in CI total.
MAX_PAGES="${TRACK_C_MAX_PAGES:-10}"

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

# IEEE double-blind: no author repo URLs in body text.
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

echo "anon PDF ok: pages=${PAGES} (limit ${MAX_PAGES})"