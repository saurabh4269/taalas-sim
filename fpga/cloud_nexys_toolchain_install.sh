#!/usr/bin/env bash
# Cloud VM entry point for Nexys/SBG484 openXC7 toolchain (FCCM artifact audits).
# Pin: toolchain/pins.json → openxc7_toolchain_nix.rev (default 68a64b21…).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
REV=${OPENXC7_REV:-68a64b2137d6229599ae149f43c8dfa43235cd26}
export OPENXC7_FLAKE="git+https://github.com/openXC7/toolchain-nix?rev=${REV}"
exec bash "$ROOT/fpga/restore_box_toolchain.sh" "$@"