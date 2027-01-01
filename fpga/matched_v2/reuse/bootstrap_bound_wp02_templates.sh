#!/usr/bin/env bash
# Route T16 template parents @ WP02 0a5d430 for verified fixed-template updates.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
cd "$ROOT"
export PYTHONPATH="$ROOT${PYTHONPATH:+:$PYTHONPATH}"
export YOSYS_NIX="${YOSYS_NIX:-/home/ubuntu/taalas-ws/yosys-nix}"
# shellcheck disable=SC1091
source "${OPENXC7_ENV:-$ROOT/env/openxc7.sh}" 2>/dev/null || true
LOG_DIR="$ROOT/logs"
mkdir -p "$LOG_DIR"
FAMS="${FAMS:-bram,lutram,init_p,init_s}"
PS="${PS:-8,64}"
SEED="${SEED:-7}"
for p in ${PS//,/ }; do
  for fam in ${FAMS//,/ }; do
    tag="bound_wp02_${fam}_P${p}_s${SEED}"
  setsid nohup /usr/bin/time -v -o "$LOG_DIR/${tag}.time" \
    python3 -m fpga.matched_v2.reuse.run_bound_wp02_t16 \
    --families "$fam" --p "$p" --seed "$SEED" \
    > "$LOG_DIR/${tag}.log" 2>&1 &
    echo "started $tag pid=$!"
    wait
  done
done
echo "bootstrap complete"