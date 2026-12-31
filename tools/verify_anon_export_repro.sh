#!/usr/bin/env bash
# Maintainer CI: reproduction inside export tree plus cross-check against private repo.
set -euo pipefail

_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
_REPO_ROOT="$(cd "$_SCRIPT_DIR/.." && pwd)"
DEST="${1:?usage: verify_anon_export_repro.sh EXPORT_ROOT}"
ORIGINAL="${ANON_ORIGINAL_ROOT:-$_REPO_ROOT}"

if [[ ! -f "$DEST/tools/reproduce_export_analysis.sh" ]]; then
  echo "export missing tools/reproduce_export_analysis.sh: $DEST" >&2
  exit 1
fi

bash "$DEST/tools/reproduce_export_analysis.sh"

if [[ -f "$ORIGINAL/tools/verify_anon_reseal.py" ]]; then
  echo "=== reseal mapping vs maintainer originals ==="
  if [[ -x "$DEST/.venv/bin/python" ]]; then
    PY="$DEST/.venv/bin/python"
  else
    PY="$(command -v python3)"
  fi
  "$PY" "${ORIGINAL}/tools/verify_anon_reseal.py" "$ORIGINAL" "$DEST"
fi

echo "maintainer anon export reproduction ok"