#!/usr/bin/env bash
# CI gate: anonymised Track C PDF has no deanonymising strings and respects FCCM page budget.
# FCCM 2027 long papers: at most 8 pages EXCLUDING references
# (https://www.fccm.org/call-for-papers-2027/, https://fccm27.hotcrp.com/).
# The CFP does not cap reference length; optional TRACK_C_ENFORCE_TOTAL_PAGE_CAP=1 keeps a
# legacy total-PDF cap for experiments (default off).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PDF="${1:-${ROOT}/paper/track_c/main_anon.pdf}"
MAX_BODY_PAGES="${TRACK_C_MAX_BODY_PAGES:-8}"
ENFORCE_BODY="${TRACK_C_ENFORCE_BODY_PAGES:-1}"
ENFORCE_TOTAL="${TRACK_C_ENFORCE_TOTAL_PAGE_CAP:-0}"
MAX_PAGES="${TRACK_C_MAX_PAGES:-10}"
SKIP_TOTAL="${TRACK_C_SKIP_TOTAL_PAGE_CAP:-0}"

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
if [[ -z "$PAGES" ]]; then
  echo "could not read PDF page count" >&2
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

REF_PAGES=0
if [[ -n "$REF_PAGE" ]] && [[ "$REF_PAGE" =~ ^[0-9]+$ ]] && (( REF_PAGE <= PAGES )); then
  REF_PAGES=$((PAGES - REF_PAGE + 1))
fi
BODY_OVER=$((BODY_PAGES > MAX_BODY_PAGES ? BODY_PAGES - MAX_BODY_PAGES : 0))

echo "FCCM page budget: total=${PAGES} body=${BODY_PAGES}/${MAX_BODY_PAGES} (lastbodypage=${LAST_BODY_AUX}) references~${REF_PAGES}p from pdf p${REF_PAGE:-?} body_overflow=${BODY_OVER}"

if [[ "$ENFORCE_BODY" == "1" ]] && [[ "$BODY_PAGES" -gt "$MAX_BODY_PAGES" ]]; then
  echo "body page count ${BODY_PAGES} (\\label{lastbodypage} in ${AUX}) exceeds FCCM limit ${MAX_BODY_PAGES} (excluding references)" >&2
  exit 1
elif [[ "$BODY_PAGES" -gt "$MAX_BODY_PAGES" ]]; then
  echo "WARNING: body ${BODY_PAGES} exceeds ${MAX_BODY_PAGES}; TRACK_C_ENFORCE_BODY_PAGES=0" >&2
fi

if [[ "$ENFORCE_TOTAL" == "1" ]]; then
  if [[ "$SKIP_TOTAL" == "1" ]] && [[ "$PAGES" -gt "$MAX_PAGES" ]]; then
    echo "WARNING: total ${PAGES} exceeds legacy cap ${MAX_PAGES} (TRACK_C_SKIP_TOTAL_PAGE_CAP=1)" >&2
  elif [[ "$PAGES" -gt "$MAX_PAGES" ]]; then
    echo "total page count ${PAGES} exceeds legacy cap ${MAX_PAGES}" >&2
    exit 1
  fi
fi

TEXT="$(pdftotext "$PDF" -)"
export LC_ALL=C
for needle in saurabh gupta iitb taalas-sim /home/ /workspace/; do
  if echo "$TEXT" | grep -qiF "$needle"; then
    echo "forbidden string in anonymised PDF: $needle" >&2
    exit 1
  fi
done

if echo "$TEXT" | grep -qiE 'github\.com/[^/]+/taalas'; then
  echo "forbidden github repo URL in anonymised PDF" >&2
  exit 1
fi

echo "anon PDF ok: pages=${PAGES}; body=${BODY_PAGES} (FCCM limit ${MAX_BODY_PAGES} excl. refs); references_page=${REF_PAGE}"