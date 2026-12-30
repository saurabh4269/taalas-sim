#!/usr/bin/env bash
# Keep only receipt JSON needed for track_c loaders (drop logs / aggregate reports).
set -euo pipefail
DIR="${1:?usage: prune_export_results.sh RESULTS_DIR}"
[[ -d "$DIR" ]] || exit 0
find "$DIR" -maxdepth 1 -type f -name '*.json' ! -name 'p_storage_P*.json' ! -name '*_OP_*_P*.json' -delete
rm -rf "$DIR/fpga_logs" 2>/dev/null || true