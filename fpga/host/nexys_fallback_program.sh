#!/usr/bin/env bash
# Volatile SRAM programming only for Nexys Video fallback bitstreams (never -f).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
BIT=${1:-}
if [ -z "$BIT" ] || [ ! -f "$BIT" ]; then
  echo "usage: $0 /absolute/path/to/image.bit" >&2
  exit 2
fi
case "$BIT" in
  /*) ;;
  *) echo "refusing relative path; pass absolute bit path" >&2; exit 2 ;;
esac
if ! command -v openFPGALoader >/dev/null 2>&1; then
  echo "openFPGALoader not installed (host unverified)" >&2
  exit 1
fi
# -m SRAM only; do not use -f (persistent flash).
openFPGALoader -b nexysVideo -m "$BIT"
echo "programmed volatile SRAM bitstream: $BIT"