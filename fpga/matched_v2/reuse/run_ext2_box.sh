#!/usr/bin/env bash
# Box-facing entry: historical linear T16→PR16 INIT reuse feasibility.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
cd "$ROOT"
FAMILIES=${FAMILIES:-init_p,init_s,bram,lutram,logic}
if [ ! -f "$ROOT/env/openxc7.sh" ]; then
  echo "env/openxc7.sh missing; run fpga/restore_box_toolchain.sh (openXC7 rev 68a64b2)" >&2
  exit 2
fi
# shellcheck disable=SC1091
source "$ROOT/env/eda.sh" 2>/dev/null || true
source "$ROOT/env/openxc7.sh"
python3 fpga/p_storage/emit.py --image t16 --p 8
python3 fpga/p_storage/emit.py --image pr16 --p 8
exec python3 -m fpga.matched_v2.reuse.run_feasibility --run-eda --families "$FAMILIES"