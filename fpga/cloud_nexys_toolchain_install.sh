#!/usr/bin/env bash
# Cloud VM entry point for openXC7 + Yosys 0.72 (Nexys A7-200T SBG484 OOC).
# Pins toolchain-nix rev 68a64b2137d6229599ae149f43c8dfa43235cd26 via restore_box_toolchain.sh.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
export TAALAS_WS=${TAALAS_WS:-/home/ubuntu/taalas-research}
export SWAPFILE=${SWAPFILE:-$TAALAS_WS/swapfile}
export YOSYS_NIX=${YOSYS_NIX:-$TAALAS_WS/yosys-nix}
exec bash "$ROOT/fpga/restore_box_toolchain.sh" "$@"