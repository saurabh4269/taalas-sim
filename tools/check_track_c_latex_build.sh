#!/usr/bin/env bash
# Fail CI when LaTeX/BibTeX produced undefined refs/cites or multiply-defined labels.
set -euo pipefail

LOG="${1:?usage: check_track_c_latex_build.sh main.log [main_anon.log ...]}"
fail=0

check_log() {
  local f="$1"
  [[ -f "$f" ]] || { echo "missing log: $f" >&2; fail=1; return; }
  if grep -q '^!' "$f" 2>/dev/null; then
    echo "LaTeX error lines in $f:" >&2
    grep '^!' "$f" | head -5 >&2
    fail=1
  fi
  if grep -qiE 'LaTeX Warning:.*(Reference|Citation).*(undefined|multiply defined)' "$f"; then
    echo "undefined references/citations or multiply-defined labels in $f:" >&2
    grep -iE 'LaTeX Warning:.*(Reference|Citation).*(undefined|multiply defined)' "$f" | sort -u >&2
    fail=1
  fi
  if grep -qiE 'Citation `[^']+' on page .* undefined|Warning--I didn.t find a database entry' "$f" 2>/dev/null; then
    grep -iE 'Citation `[^']+' on page .* undefined|Warning--I didn.t find a database entry' "$f" | sort -u >&2
    fail=1
  fi
}

check_log "$LOG"
shift || true
for extra in "$@"; do
  check_log "$extra"
done

if [[ "$fail" -ne 0 ]]; then
  exit 1
fi
echo "latex log ok: $LOG"