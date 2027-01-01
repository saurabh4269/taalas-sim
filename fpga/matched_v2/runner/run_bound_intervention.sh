#!/usr/bin/env bash
# INIT-P WP09 intervention with bound resolved_sources (WP02 worktree @ 0a5d430).
set -euo pipefail

REPO_ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$REPO_ROOT"

if [ -f "$REPO_ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  source "$REPO_ROOT/env/openxc7.sh"
elif [ -f "/agent/repos/taalas-sim-wp03/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  source "/agent/repos/taalas-sim-wp03/env/openxc7.sh"
fi
export CHIPDB="${CHIPDB:-/nix/store/aikwnf09py87fy07w2mciwbncncx9cy5-nextpnr-xilinx-chipdb-1.0.0/xc7a200tsbg484.bin}"
export PATH="/home/ubuntu/taalas-ws/yosys-nix/bin:${PATH:-}"

OUT_ROOT=${OUT_ROOT:-results/matched_v2/core/init_p/bound_accepted}
ATTEMPT_ID=${ATTEMPT_ID:-bound_init_p_intervention_p8_s7}
FAMILY=${FAMILY:-init_p}

exec python3 -m fpga.matched_v2.runner.intervention_bound \
  --repo "$REPO_ROOT" \
  --out-root "$OUT_ROOT" \
  --attempt-id "$ATTEMPT_ID" \
  --family "$FAMILY"