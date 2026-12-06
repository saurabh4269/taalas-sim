#!/usr/bin/env bash
# Synth/pack/place/route for Nexys Video (XC7A200T-1SBG484C) via openXC7.
# Heavy steps belong on the box; this script exits early if tools or chipdb are missing.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HERE="$ROOT/fpga"
OUT="$ROOT/runs/fpga/nexys_video"
TOP=chip_top_nexys_video
PART=xc7a200tsbg484-1

if [[ -f "$ROOT/env/openxc7.sh" ]]; then
  # shellcheck source=/dev/null
  source "$ROOT/env/openxc7.sh"
fi

CHIPDB_BIN="${CHIPDB:-}"
for cand in \
  "${CHIPDB_BIN%/*}/xc7a200tsbg484.bin" \
  "${CHIPDB_BIN%/*}/xc7a200tsbg484-1.bin" \
  "${CHIPDB_BIN%/*}/chipdb-xc7a200t.bin"; do
  if [[ -n "$cand" && -f "$cand" ]]; then
    export CHIPDB="$cand"
    break
  fi
done

mkdir -p "$OUT"
if [[ ! -f "$HERE/gen/weights.hex" ]]; then
  python3 "$HERE/gen_model.py"
fi

if ! command -v nextpnr-xilinx >/dev/null 2>&1; then
  echo "nextpnr-xilinx not installed; use fpga/vivado/nexys_video.tcl on a Vivado host" >&2
  exit 0
fi

if [[ -z "${CHIPDB:-}" || ! -f "${CHIPDB}" ]]; then
  echo "no SBG484 chipdb found; box must build openXC7 chipdb or use Vivado fallback" >&2
  exit 0
fi

export FPGA_RUN=nexys_video
exec "$HERE/run_xc7_box.sh" pack