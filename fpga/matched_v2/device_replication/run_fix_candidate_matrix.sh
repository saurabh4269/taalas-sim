#!/usr/bin/env bash
# WP11 100T matrix on WP02 stall-fix candidate (codex/wp02-init-rom-replay @ 1266d14).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$ROOT"

WP02_SHA=$(cd "$ROOT" && git rev-parse "${WP02_SOURCE_SHA:-1266d14}^{commit}")
OUT_ROOT=${WP11_OUT_ROOT:-$ROOT/results/matched_v2/device_replication/runs/wp02_fix_1266d14}
LABEL=${CANDIDATE_LABEL:-fix_candidate (WP02 1266d14)}

mkdir -p "$OUT_ROOT"
cat >"$OUT_ROOT/wp02_source_pin.json" <<EOF
{
  "candidate_label": "$LABEL",
  "source_git_sha": "$WP02_SHA",
  "parent_sha": "8095c4c",
  "branch": "codex/wp02-init-rom-replay",
  "rtl_delta": "fpga/matched_v2/rtl/matched_weight_unit.sv only",
  "baseline_compare": "results/matched_v2/device_replication/runs/wp02_preaccept (a270789)"
}
EOF

export WP02_SOURCE_SHA="$WP02_SHA"
export WP11_OUT_ROOT="$OUT_ROOT"
export CANDIDATE_LABEL="$LABEL"
bash "$ROOT/fpga/matched_v2/device_replication/run_p8_matrix.sh"