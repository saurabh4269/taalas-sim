#!/usr/bin/env bash
# TASK B: BRAM + INIT-S verified independent update (P8/P64 seed 7).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
cd "$ROOT"
export PYTHONPATH="$ROOT${PYTHONPATH:+:$PYTHONPATH}"
export YOSYS_NIX="${YOSYS_NIX:-/home/ubuntu/taalas-ws/yosys-nix}"
source "${OPENXC7_ENV:-$ROOT/env/openxc7.sh}" 2>/dev/null || true
OUT="${1:-$ROOT/results/matched_v2/reuse/committed/verified_independent_update_bram_init_s.json}"
exec python3 -m fpga.matched_v2.reuse.run_verified_independent_update \
  --families bram,init_s \
  --ps 8,64 \
  --seed 7 \
  --bootstrap-parent \
  --out "$OUT"