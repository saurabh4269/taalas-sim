#!/usr/bin/env bash
# Scrub deanonymising strings from an exported mirror tree, then run leak scan.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="${1:?usage: scrub_anon_mirror.sh DEST_DIR}"
SKIP_RESULTS_ROOT="${2:-}"

if [[ ! -d "$DEST" ]]; then
  echo "missing destination directory: $DEST" >&2
  exit 1
fi

should_scrub_file() {
  local rel="$1"
  case "$rel" in
    tools/scrub_anon_mirror.sh|tools/scan_anon_leaks.py|tools/anon_scan_allowlist.txt)
      return 1 ;;
  esac
  return 0
}

while IFS= read -r -d '' f; do
  rel="${f#"$DEST/"}"
  should_scrub_file "$rel" || continue
  if [[ -n "$SKIP_RESULTS_ROOT" && "$rel" == results/* ]]; then
    continue
  fi
  sed -i \
    -e 's#/home/[^"<> ]*#[REDACTED_HOME]#g' \
    -e 's#/workspace/[^"<> ]*#[REDACTED_WORKSPACE]#g' \
    -e 's#/agent/repos/[^"<> ]*#[REDACTED_CHECKOUT]#g' \
    -e 's#https://github.com/[^"<> ]*#[REDACTED_REPO_URL]#g' \
    -e 's#https://cursor.com/[^"<> ]*#[REDACTED_AGENT_URL]#g' \
    -e 's/[a-zA-Z0-9._%+-]\+@[a-zA-Z0-9.-]\+\.[a-zA-Z]\{2,\}/[REDACTED_EMAIL]/g' \
    -e 's/saurabh4269/[REDACTED_USER]/gi' \
    -e 's/Saurabh Gupta/[REDACTED_AUTHOR]/g' \
    -e 's/Indian Institute of Technology Bombay/[REDACTED INSTITUTION]/g' \
    -e 's/thExplorers42/[REDACTED_USER]/gi' \
    "$f"
done < <(
  find "$DEST" -type f \( \
    -name '*.json' -o -name '*.md' -o -name '*.tex' -o -name '*.py' -o -name '*.sh' \
    -o -name '*.yml' -o -name '*.yaml' -o -name '*.txt' -o -name '*.bib' -o -name 'Makefile' \
  \) -print0
)

SCANNER="${DEST}/tools/scan_anon_leaks.py"
ALLOWLIST="${DEST}/tools/anon_scan_allowlist.txt"
[[ -f "$SCANNER" ]] || SCANNER="${ROOT}/tools/scan_anon_leaks.py"
[[ -f "$ALLOWLIST" ]] || ALLOWLIST="${ROOT}/tools/anon_scan_allowlist.txt"
scan_args=()
if [[ "${SKIP_RESULTS_ROOT:-}" == "skip-results" ]]; then
  scan_args+=(--skip-results)
fi
python3 "$SCANNER" "$DEST" --allowlist "$ALLOWLIST" "${scan_args[@]}"

echo "scrub ok: $DEST"