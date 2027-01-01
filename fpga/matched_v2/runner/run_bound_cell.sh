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
ATTEMPT_ID=${ATTEMPT_ID:-bound_${FAMILY}_P${P}_s${SEED}}
OUT_ROOT=${OUT_ROOT:-results/matched_v2/runner_tests/bound_cells}

if [ -f "$REPO_ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  source "$REPO_ROOT/env/openxc7.sh"
elif [ -f "/agent/repos/taalas-sim-wp03/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  source "/agent/repos/taalas-sim-wp03/env/openxc7.sh"
fi
export CHIPDB="${CHIPDB:-/nix/store/aikwnf09py87fy07w2mciwbncncx9cy5-nextpnr-xilinx-chipdb-1.0.0/xc7a200tsbg484.bin}"
export PATH="/home/ubuntu/taalas-ws/yosys-nix/bin:${PATH:-}"

python3 -m fpga.matched_v2.runner.cli run-single \
  --source-sha "$WP02" \
  --image "$IMAGE" \
  --family "$FAMILY" \
  --p "$P" \
  --seed "$SEED" \
  --attempt-id "$ATTEMPT_ID" \
  --out-root "$OUT_ROOT"