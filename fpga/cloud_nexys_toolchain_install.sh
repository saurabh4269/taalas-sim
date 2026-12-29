#!/usr/bin/env bash
# Cloud VM entry point for Nexys/openXC7 toolchain (same as box restore driver).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
exec bash "$ROOT/fpga/restore_box_toolchain.sh" "$@"