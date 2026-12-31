#!/usr/bin/env bash
# Source openXC7 @ 68a64b2 (cloud install or box restore).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
WS=${TAALAS_WS:-/home/ubuntu/taalas-ws}
if [ -f "$WS/openxc7-cloud.sh" ]; then
  # shellcheck disable=SC1091
  source "$WS/openxc7-cloud.sh"
elif [ -f "$ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
else
  echo "openXC7 not installed; run fpga/cloud_nexys_toolchain_install.sh" >&2
  exit 1
fi
export YOSYS_NIX=${YOSYS_NIX:-}
if [ -n "$YOSYS_NIX" ] && [ -d "$YOSYS_NIX/bin" ]; then
  export PATH="$YOSYS_NIX/bin:$PATH"
fi
command -v yosys >/dev/null
command -v nextpnr-xilinx >/dev/null
test -n "${ARTIX7_CHIPDB:-}"
test -n "${PRJXRAY_DB_DIR:-}"