#!/usr/bin/env bash
# One T16 geometry_reuse_corrected reference cell on XC7A100T (bound closure publish).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$ROOT"

WP02=0a5d4304530de95c5bf3864ae9bb1c7e67f97eea
FAMILY=${FAMILY:?FAMILY required}
P=${P:?P required}
SEED=${SEED:-7}
ATTEMPT_ID=${ATTEMPT_ID:-geometry_reuse_corrected_v1_P${P}_${FAMILY}_s${SEED}}
ATTEMPT_ROOT=${ATTEMPT_ROOT:-$ROOT/results/matched_v2/device_replication/runs/t16_reference_100t/_attempts}
RUNS_ROOT=${RUNS_ROOT:-$ROOT/results/matched_v2/device_replication/t16_reference}
LABEL=${CANDIDATE_LABEL:-measured_eda / nextpnr_timed}

# shellcheck disable=SC1091
source "$ROOT/fpga/matched_v2/device_replication/source_toolchain.sh"
CHIPDB=$(bash "$ROOT/fpga/matched_v2/device_replication/resolve_chipdb.sh" xc7a100tcsg324)
export CHIPDB
export PATH="${YOSYS_NIX:+$YOSYS_NIX/bin:}$PATH"
export MATCHED_CELL_SCRIPT="$ROOT/fpga/matched_v2/device_replication/run_t16_corrected_bound_cell_device.sh"
export OPENXC7_ENV="${OPENXC7_ENV:-$ROOT/env/openxc7.sh}"
export PYTHON="${PYTHON:-$ROOT/.venv/bin/python3}"
export WP02_SOURCE_SHA="$WP02"
export CANDIDATE_LABEL="$LABEL"

"$PYTHON" -m fpga.matched_v2.runner.cli run-single \
  --source-sha "$WP02" \
  --image T16 \
  --family "$FAMILY" \
  --p "$P" \
  --seed "$SEED" \
  --attempt-id "$ATTEMPT_ID" \
  --out-root "$ATTEMPT_ROOT" \
  --candidate-label "$LABEL"

PYTHONPATH="$ROOT" "$PYTHON" fpga/matched_v2/device_replication/publish_t16_reference_receipt.py \
  --attempt-root "$ATTEMPT_ROOT" \
  --attempt-id "$ATTEMPT_ID" \
  --family "$FAMILY" \
  --p "$P" \
  --seed "$SEED" \
  --runs-root "$RUNS_ROOT"