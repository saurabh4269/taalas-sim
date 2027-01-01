#!/usr/bin/env bash
# WP11 100T matrix on accepted WP02 0a5d430.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$ROOT"

WP02_SHA=$(cd "$ROOT" && git rev-parse "${WP02_SOURCE_SHA:-0a5d4304530de95c5bf3864ae9bb1c7e67f97eea}^{commit}")
OUT_ROOT=${WP11_OUT_ROOT:-$ROOT/results/matched_v2/device_replication/runs/wp02_accepted_0a5d430}
LABEL=${CANDIDATE_LABEL:-matched_v2_accepted (rtl_commit 0a5d430)}

mkdir -p "$OUT_ROOT"
cat >"$OUT_ROOT/wp02_source_pin.json" <<EOF
{
  "candidate_label": "$LABEL",
  "rtl_commit": "$WP02_SHA",
  "branch": "cursor/fccm-matched-v2-wp02",
  "pr": 147,
  "emit_ooc_sha256": "37436edcd19ea7a6a8513752790af0f769bfe58825ccd33d539f94f8acdab5ca",
  "matched_weight_unit_sha256": "986ed8b29849349a65bcb7b9c6d5f6d9ca24dc491552c647db94ba80608d486d"
}
EOF

export WP02_SOURCE_SHA="$WP02_SHA"
export WP11_OUT_ROOT="$OUT_ROOT"
export CANDIDATE_LABEL="$LABEL"
bash "$ROOT/fpga/matched_v2/device_replication/run_p8_matrix.sh"