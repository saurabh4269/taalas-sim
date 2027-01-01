#!/usr/bin/env bash
# One matched_v2 bound cell: WP02 worktree @ 0a5d430, qualified receipt or hard fail.
set -euo pipefail

REPO_ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$REPO_ROOT"

WP02=0a5d4304530de95c5bf3864ae9bb1c7e67f97eea
IMAGE=${IMAGE:-T16}
FAMILY=${FAMILY:?FAMILY required: logic|bram|lutram|init_p|init_s}
P=${P:?P required}
SEED=${SEED:-7}
# WP03: series/kind selects matrix vs replication vs intervention publish semantics.
SERIES=${SERIES:-matched_v2_core}
SCHEDULED_CODES_FILE=${SCHEDULED_CODES_FILE:-}
INTERVENTION_VARIANT=${INTERVENTION_VARIANT:-}
ATTEMPT_ID=${ATTEMPT_ID:-bound_${FAMILY}_P${P}_s${SEED}}
OUT_ROOT=${OUT_ROOT:-results/matched_v2/runner_tests/bound_cells}

if [ -f "$REPO_ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  source "$REPO_ROOT/env/openxc7.sh"
fi
export PATH="/home/ubuntu/taalas-ws/yosys-nix/bin:${PATH:-}"
PYTHON=${PYTHON:-$REPO_ROOT/.venv/bin/python}
export PYTHON

EXTRA=()
if [ -n "$SCHEDULED_CODES_FILE" ]; then
  EXTRA+=(--scheduled-codes-file "$SCHEDULED_CODES_FILE")
fi
if [ -n "$INTERVENTION_VARIANT" ]; then
  EXTRA+=(--intervention-variant "$INTERVENTION_VARIANT")
fi

"$PYTHON" -m fpga.matched_v2.runner.cli run-single \
  --source-sha "$WP02" \
  --image "$IMAGE" \
  --family "$FAMILY" \
  --p "$P" \
  --seed "$SEED" \
  --series "$SERIES" \
  --attempt-id "$ATTEMPT_ID" \
  --out-root "$OUT_ROOT" \
  "${EXTRA[@]+"${EXTRA[@]}"}"