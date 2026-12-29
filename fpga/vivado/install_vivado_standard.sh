#!/usr/bin/env bash
# Headless Vivado ML Standard (WebPACK-class Artix-7) install for the cloud VM.
# Does not commit vendor binaries or licence files. Requires AMD account auth.
#
# Prerequisites:
#   1. Place the Linux unified web installer .bin on this host (AMD download; login required).
#   2. Export AMD_INSTALLER_BIN=/path/to/FPGAs_AdaptiveSoCs_Unified_*_Lin64.bin
#   3. Auth: run ./xsetup -b AuthTokenGen once (interactive), or set AMD_EMAIL + AMD_PASSWORD.
#
# Usage:
#   AMD_INSTALLER_BIN=~/Downloads/FPGAs_....bin bash fpga/vivado/install_vivado_standard.sh
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/../.." && pwd)
INSTALLER_BIN=${AMD_INSTALLER_BIN:-}
DEST=${XILINX_DEST:-/opt/Xilinx}
CONFIG=${VIVADO_INSTALL_CONFIG:-$ROOT/fpga/vivado/install_config_artix7_ooc.txt}
STAGE=${XILINX_STAGE_DIR:-/home/ubuntu/xilinx-stage}
LOG_DIR=${XILINX_INSTALL_LOG_DIR:-$ROOT/logs/vivado_install}

if [ -z "$INSTALLER_BIN" ] || [ ! -f "$INSTALLER_BIN" ]; then
  echo "ERROR: set AMD_INSTALLER_BIN to the Linux unified web installer .bin (AMD login download)." >&2
  echo "See docs/vivado-host.md and UG973 Web Installer / AuthTokenGen." >&2
  exit 2
fi

mkdir -p "$STAGE" "$LOG_DIR"
chmod +x "$INSTALLER_BIN"

echo "=== extract web installer client ==="
rm -rf "$STAGE/xsetup_bundle"
mkdir -p "$STAGE/xsetup_bundle"
"$INSTALLER_BIN" --keep --noexec --target "$STAGE/xsetup_bundle" 2>&1 | tee "$LOG_DIR/extract.log"
XSETUP=$(find "$STAGE/xsetup_bundle" -name xsetup -type f | head -1)
if [ -z "$XSETUP" ]; then
  echo "ERROR: xsetup not found after extract" >&2
  exit 1
fi
chmod +x "$XSETUP"
XDIR=$(dirname "$XSETUP")
cd "$XDIR"

if [ ! -f "$HOME/.Xilinx/auth_token" ] && [ -n "${AMD_EMAIL:-}" ] && [ -n "${AMD_PASSWORD:-}" ]; then
  echo "=== AuthTokenGen (env credentials) ==="
  printf '%s\n%s\n' "$AMD_EMAIL" "$AMD_PASSWORD" | ./xsetup -b AuthTokenGen 2>&1 | tee "$LOG_DIR/auth.log"
fi

if [ ! -f "$HOME/.Xilinx/auth_token" ]; then
  echo "ERROR: no ~/.Xilinx/auth_token — run AuthTokenGen (./xsetup -b AuthTokenGen) or set AMD_EMAIL/AMD_PASSWORD." >&2
  exit 3
fi

echo "=== batch Install (Standard edition, Artix-7 trimmed) ==="
setsid nohup /usr/bin/time -v -o "$LOG_DIR/install.time" \
  ./xsetup -b Install -a XilinxEULA,3rdPartyEULA -c "$CONFIG" --location "$DEST" \
  >"$LOG_DIR/install.log" 2>&1 &
echo $! >"$LOG_DIR/install.pid"
echo "Install PID $(cat "$LOG_DIR/install.pid"); log $LOG_DIR/install.log"