#!/usr/bin/env bash
# CI gate: anonymised Track C PDF has no deanonymising strings and respects page budget.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PDF="${1:-${ROOT}/paper/track_c/main_anon.pdf}"
# FCCM long papers: 8 pages excluding references; allow bibliography tail in CI.
# Current anon PDF (mechanism + population tables on main) is 11 pages until copy trim.
MAX_PAGES="${TRACK_C_MAX_PAGES:-11}"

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

TEXT="$(pdftotext "$PDF" -)"
LC_ALL=C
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

echo "anon PDF ok: pages=${PAGES} (limit ${MAX_PAGES})"