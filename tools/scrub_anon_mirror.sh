#!/usr/bin/env bash
# Scrub deanonymising strings from an exported mirror tree, then run leak scan (whole tree).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="${1:?usage: scrub_anon_mirror.sh DEST_DIR}"

if [[ ! -d "$DEST" ]]; then
  echo "missing destination directory: $DEST" >&2
  exit 1
fi

should_scrub_file() {
  local rel="$1"
  case "$rel" in
    tools/scrub_anon_mirror.sh|tools/scrub_anon_mirror.py|tools/scrub_anon_content.py|tools/scan_anon_leaks.py|tools/scan_anon_export_strict.py|tools/anon_scan_allowlist.txt|tools/anon_reseal_substitutions.py|tools/anon_reseal_hash_pinned.py|tools/verify_anon_reseal.py|tools/check_track_c_anon_pdf.sh|tools/check_track_c_anon_pdf_body.py|tools/track_c_anon_pdf_checks.py)
      return 1 ;;
  esac
  return 0
}

SCRUB_PY="${ROOT}/tools/scrub_anon_mirror.py"
python3 "$SCRUB_PY" "$DEST"

if [[ "${ANON_SKIP_LEAK_SCAN:-}" != "1" ]]; then
  SCANNER="${DEST}/tools/scan_anon_leaks.py"
  ALLOWLIST="${DEST}/tools/anon_scan_allowlist.txt"
  [[ -f "$SCANNER" ]] || SCANNER="${ROOT}/tools/scan_anon_leaks.py"
  [[ -f "$ALLOWLIST" ]] || ALLOWLIST="${ROOT}/tools/anon_scan_allowlist.txt"
  python3 "$SCANNER" "$DEST" --allowlist "$ALLOWLIST"
fi

echo "scrub ok: $DEST"