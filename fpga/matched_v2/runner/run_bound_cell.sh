#!/usr/bin/env bash
# One matched_v2 bound cell: WP02 worktree @ 0a5d430, qualified receipt or hard fail.
set -euo pipefail

REPO_ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$REPO_ROOT"

WP02=0a5d4304530de95c5bf3864ae9bb1c7e67f97eea
PROTOTYPE=bfaa8c9fd979547c6488d31fec908bd5f2688f19
IMAGE=${IMAGE:-T16}
FAMILY=${FAMILY:?FAMILY required: logic|bram|lutram|init_p|init_s}
P=${P:?P required}
SEED=${SEED:-7}
ATTEMPT_ID=${ATTEMPT_ID:-bound_${FAMILY}_P${P}_s${SEED}}
OUT_ROOT=${OUT_ROOT:-results/matched_v2/runner_tests/bound_cells}
SOURCE_SHA=${SOURCE_SHA:-$WP02}
EXTRA_ARGS=()
if [ "${PROTOTYPE_RTL:-0}" = "1" ]; then
  SOURCE_SHA="$PROTOTYPE"
  EXTRA_ARGS+=(--prototype-rtl)
fi

export PATH="/home/ubuntu/taalas-ws/yosys-nix/bin:${PATH:-}"
if [ -f "$REPO_ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  set -a
  source "$REPO_ROOT/env/openxc7.sh"
  set +a
elif [ -z "${CHIPDB:-}" ] && [ -f /home/ubuntu/taalas-ws/openxc7-cloud.sh ]; then
  # shellcheck disable=SC1091
  set -a
  source /home/ubuntu/taalas-ws/openxc7-cloud.sh
  set +a
fi

python3 -m fpga.matched_v2.runner.cli run-single \
  --source-sha "$SOURCE_SHA" \
  --image "$IMAGE" \
  --family "$FAMILY" \
  --p "$P" \
  --seed "$SEED" \
  --attempt-id "$ATTEMPT_ID" \
  --out-root "$OUT_ROOT" \
  "${EXTRA_ARGS[@]}"