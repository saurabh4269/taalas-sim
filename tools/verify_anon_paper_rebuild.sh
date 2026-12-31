#!/usr/bin/env bash
# Maintainer wrapper: paper rebuild from export tree only.
set -euo pipefail

_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
_REPO_ROOT="$(cd "$_SCRIPT_DIR/.." && pwd)"
DEST="${1:?usage: verify_anon_paper_rebuild.sh EXPORT_ROOT}"

if [[ ! -f "$DEST/tools/reproduce_export_paper.sh" ]]; then
  echo "export missing tools/reproduce_export_paper.sh" >&2
  exit 1
fi

cd "$DEST"
bash tools/reproduce_export_paper.sh