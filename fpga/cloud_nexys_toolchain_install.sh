#!/usr/bin/env bash
# Cloud VM openXC7 + Yosys for Nexys SBG484 OOC sweeps (pin in toolchain/pins.json).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
WS=${TAALAS_WS:-/home/ubuntu/taalas-research}
mkdir -p "$WS"
export TAALAS_WS="$WS"
REV=$(python3 -c "import json; print(json.load(open('toolchain/pins.json'))['openxc7_toolchain_nix']['rev'])")
export OPENXC7_FLAKE="git+https://github.com/openXC7/toolchain-nix?rev=${REV}"
echo "=== openXC7 flake rev ${REV} ==="
bash "$ROOT/fpga/install_openxc7.sh"
if command -v nix >/dev/null 2>&1; then
  export NIX_CONFIG="${NIX_CONFIG:-experimental-features = nix-command flakes}"
  if [ ! -x "$WS/yosys-nix/bin/yosys" ]; then
    echo "=== building Yosys (read_slang) into $WS/yosys-nix ==="
    NIX_NO_SUDO=1 nix build --out-link "$WS/yosys-nix" nixpkgs#yosys
  fi
  export PATH="$WS/yosys-nix/bin:$PATH"
fi
if [ -f "$ROOT/env/openxc7.sh" ]; then
  set +u
  # shellcheck disable=SC1091
  source "$ROOT/env/openxc7.sh"
  set -u
fi
if [ -n "${ARTIX7_CHIPDB:-}" ] && [ -f "$ARTIX7_CHIPDB/xc7a200tsbg484.bin" ]; then
  export CHIPDB="$ARTIX7_CHIPDB/xc7a200tsbg484.bin"
fi
echo "yosys: $(command -v yosys 2>/dev/null || echo missing)"
echo "nextpnr-xilinx: $(command -v nextpnr-xilinx 2>/dev/null || echo missing)"
echo "CHIPDB=${CHIPDB:-unset}"
yosys -V 2>&1 | head -1 || true
nextpnr-xilinx --version 2>&1 | head -2 || true