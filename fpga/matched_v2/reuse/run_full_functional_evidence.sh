#!/usr/bin/env bash
set -euo pipefail
ROOT=/agent/repos/taalas-sim
WS=${TAALAS_WS:-$HOME/taalas-ws}
cd "$ROOT"
# shellcheck disable=SC1090
source "$WS/openxc7-cloud.sh"
export FASM2BELS_ALLOW_CONDA=1
# Accept conda ToS for fasm2bels probe when conda is available
if command -v conda >/dev/null; then
  conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/main 2>/dev/null || true
  conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/r 2>/dev/null || true
fi
export PRJXRAY_DB_ROOT="${PRJXRAY_DB_ROOT:-${XRAY_DB_DIR:-}}"
command -v nextpnr-xilinx
command -v yosys
mkdir -p runs/matched_v2_patched_impl_sim logs
# Drop stale per-family sim dirs so a partial run cannot poison swap negatives.
rm -rf runs/matched_v2_patched_impl_sim
mkdir -p runs/matched_v2_patched_impl_sim
LOG=logs/patched_impl_full_run.log
exec > >(tee -a "$LOG") 2>&1
echo "=== patched implementation sim $(date -u +%FT%TZ) ==="
FAMS=lutram,bram,init_s,init_p
.venv/bin/python -m fpga.matched_v2.reuse.run_patched_implementation_sim \
  --bootstrap-parent \
  --families "$FAMS" \
  --ps 8,64 \
  --parallel 1 \
  --out results/matched_v2/reuse/committed/patched_implementation_sim.json
echo "=== verified independent update $(date -u +%FT%TZ) ==="
.venv/bin/python -m fpga.matched_v2.reuse.run_verified_independent_update \
  --bootstrap-parent \
  --families "$FAMS" \
  --ps 8,64 \
  --out results/matched_v2/reuse/committed/verified_independent_update.json
.venv/bin/python -m fpga.matched_v2.reuse.write_functional_evidence_receipt
.venv/bin/python -m fpga.matched_v2.reuse.render_patched_implementation_sim
.venv/bin/python -m fpga.matched_v2.reuse.render_paper_ext2_tables
echo "=== done $(date -u +%FT%TZ) ==="