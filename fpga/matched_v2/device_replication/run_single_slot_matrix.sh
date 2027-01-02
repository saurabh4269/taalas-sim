#!/usr/bin/env bash
# WP11 100T matrix on WP02 single-slot candidate (codex/wp02-single-slot @ 5ac4cf6).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$ROOT"

WP02_SHA=$(cd "$ROOT" && git rev-parse "${WP02_SOURCE_SHA:-5ac4cf6}^{commit}")
OUT_ROOT=${WP11_OUT_ROOT:-$ROOT/results/matched_v2/device_replication/runs/wp02_single_slot_5ac4cf6}
LABEL=${CANDIDATE_LABEL:-single_slot_candidate (WP02 5ac4cf6)}

mkdir -p "$OUT_ROOT"
cat >"$OUT_ROOT/wp02_source_pin.json" <<EOF
{
  "candidate_label": "$LABEL",
  "source_git_sha": "$WP02_SHA",
  "branch": "codex/wp02-single-slot",
  "rtl_note": "single clock-enabled response register; coordinator OOC top TAG_W=16 explicit",
  "baseline_compare": "results/matched_v2/device_replication/runs/wp02_preaccept (a270789)"
}
EOF

export WP02_SOURCE_SHA="$WP02_SHA"
export WP11_OUT_ROOT="$OUT_ROOT"
export CANDIDATE_LABEL="$LABEL"
bash "$ROOT/fpga/matched_v2/device_replication/run_p8_matrix.sh"