#!/usr/bin/env bash
# Copy measured_eda init_p T16 routes into bound_wp02 template slots (same 0a5d430 acceptance).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
SEED="${SEED:-7}"
for P in 8 64; do
  SRC="$ROOT/results/matched_v2/core/init_p/bound_rerun/T16_OP_init_p_P${P}__seed${SEED}/bound_init_p_P${P}_s${SEED}"
  DST="$ROOT/results/matched_v2/reuse/bound_wp02_0a5d430/init_p/T16_OP_init_p_P${P}__seed${SEED}/bound_wp02_t16_init_p_s${SEED}"
  if [ ! -f "$SRC/routed.json" ]; then
    echo "missing $SRC/routed.json" >&2
    exit 1
  fi
  mkdir -p "$DST"
  for f in routed.json routed.fasm netlist.json; do
    cp -a "$SRC/$f" "$DST/$f"
  done
  echo "hydrated init_p P${P} -> $DST"
done