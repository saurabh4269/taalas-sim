#!/usr/bin/env bash
# Detached batch: bound root-cause grid (measured_eda). One heavy route at a time.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$ROOT"
export CHIPDB="${CHIPDB:-/nix/store/aikwnf09py87fy07w2mciwbncncx9cy5-nextpnr-xilinx-chipdb-1.0.0/xc7a200tsbg484.bin}"
LOG="$ROOT/logs/bound_root_cause_grid.log"
exec >>"$LOG" 2>&1
echo "=== bound grid start $(date -u +%FT%TZ) CHIPDB=$CHIPDB ==="
python3 -m fpga.matched_v2.reuse.run_bound_root_cause_grid \
  --ps 8,64 \
  --seeds 7,13,29 \
  --families bram,lutram,init_p,init_s,logic \
  --targets B2Q,REARRANGED_SYNTHETIC \
  --bootstrap-missing-parents \
  --run-missing-donors
python3 -m fpga.matched_v2.reuse.render_root_cause_grid \
  --in results/matched_v2/reuse/committed/root_cause_bound_wp02_0a5d430_grid.json \
  --out docs/matched_v2/root_cause_bound_grid.md
echo "=== bound grid done $(date -u +%FT%TZ) ==="