#!/usr/bin/env bash
# Cloud VM: install openXC7 (toolchain-nix 68a64b21…) + Yosys 0.72 for Nexys Video SBG484.
# Thin wrapper around fpga/restore_box_toolchain.sh (see docs/box-toolchain-restore.md).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
export OPENXC7_FLAKE="${OPENXC7_FLAKE:-git+https://github.com/openXC7/toolchain-nix?rev=68a64b2137d6229599ae149f43c8dfa43235cd26}"
exec bash "$ROOT/fpga/restore_box_toolchain.sh"