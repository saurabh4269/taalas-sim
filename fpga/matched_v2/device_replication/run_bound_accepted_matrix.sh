#!/usr/bin/env bash
# WP11 bound 30-cell matrix @ 0a5d430 (resolved_sources + validate_bound_core_receipt).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$ROOT"
unset WP11_OUT_ROOT

WP02_SHA=0a5d4304530de95c5bf3864ae9bb1c7e67f97eea
PROVISIONAL_ROOT=${PROVISIONAL_ARCHIVE:-$ROOT/results/matched_v2/device_replication/runs/wp02_accepted_0a5d430_provisional}
OUT_ROOT=${WP11_OUT_ROOT:-$ROOT/results/matched_v2/device_replication/runs/wp02_accepted_0a5d430_bound}
LABEL=${CANDIDATE_LABEL:-matched_v2_accepted bound (rtl_commit 0a5d430)}

if [ -d "$ROOT/results/matched_v2/device_replication/runs/wp02_accepted_0a5d430" ] && [ ! -d "$PROVISIONAL_ROOT" ]; then
  cp -a "$ROOT/results/matched_v2/device_replication/runs/wp02_accepted_0a5d430" "$PROVISIONAL_ROOT"
fi

mkdir -p "$OUT_ROOT"
cat >"$OUT_ROOT/wp02_source_pin.json" <<EOF
{
  "candidate_label": "$LABEL",
  "rtl_commit": "$WP02_SHA",
  "bound_runner": "run_bound_cell_device.sh",
  "evidence_closure": "resolved_sources",
  "provisional_archive": "$PROVISIONAL_ROOT"
}
EOF

# shellcheck disable=SC1091
source "$ROOT/fpga/matched_v2/device_replication/source_toolchain.sh"
export CHIPDB
CHIPDB=$(bash "$ROOT/fpga/matched_v2/device_replication/resolve_chipdb.sh" "${PART_STEM:-xc7a100tcsg324}")
export CHIPDB
export PATH="${YOSYS_NIX:+$YOSYS_NIX/bin:}$PATH"
export MATCHED_CELL_SCRIPT="$ROOT/fpga/matched_v2/device_replication/run_bound_cell_device.sh"
export OPENXC7_ENV="${OPENXC7_ENV:-$ROOT/env/openxc7.sh}"
export PYTHON="${PYTHON:-$ROOT/.venv/bin/python3}"
export WP02_SOURCE_SHA="$WP02_SHA"
export WP11_OUT_ROOT="$OUT_ROOT"
export CANDIDATE_LABEL="$LABEL"

exec "$PYTHON" "$ROOT/fpga/matched_v2/device_replication/run_p8_matrix.py" \
  --source-sha "$WP02_SHA" \
  --out-root "$OUT_ROOT" \
  --candidate-label "$LABEL" \
  --seeds 7 13 29 \
  --images T16 PR16 \
  --families bram lutram init_p init_s logic