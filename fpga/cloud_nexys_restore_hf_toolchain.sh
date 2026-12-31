#!/usr/bin/env bash
# Restore pinned openXC7 Nix closure from HF dataset (faster than flake build on cold VM).
# Dataset: saurabh4269/taalas-sim-runs toolchain-cache/openxc7-68a64b2-ubuntu-nix.tar.zst
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
WS=${TAALAS_WS:-/home/ubuntu/taalas-ws}
ARCHIVE="${CLOUD_NEXYS_HF_TOOLCHAIN_ARCHIVE:-toolchain-cache/openxc7-68a64b2-ubuntu-nix.tar.zst}"
REPO_ID="${CLOUD_NEXYS_HF_DATASET:-saurabh4269/taalas-sim-runs}"
PIN_REV="68a64b2137d6229599ae149f43c8dfa43235cd26"

if [ -f "$ROOT/env/openxc7.sh" ]; then
  # shellcheck disable=SC1091
  set +u
  source "$ROOT/env/openxc7.sh"
  set -u
  if command -v nextpnr-xilinx >/dev/null 2>&1 && [ -n "${CHIPDB:-}" ] && [ -f "${CHIPDB}" ]; then
    echo "openXC7 already present; skip HF restore"
    exit 0
  fi
fi

PY=${PYTHON:-python3}
TAR="$WS/$(basename "$ARCHIVE")"
mkdir -p "$WS"

if [ ! -f "$TAR" ]; then
  echo "HF download $REPO_ID:$ARCHIVE -> $TAR"
  TOKEN="${HF_TOKEN:-}"
  if [ -z "$TOKEN" ] && command -v gh >/dev/null 2>&1; then
    TOKEN=$(gh auth token 2>/dev/null || true)
  fi
  "$PY" - "$REPO_ID" "$ARCHIVE" "$TAR" "$TOKEN" <<'PY'
import os
import sys

repo_id, filename, dest, token = sys.argv[1:5]
try:
    from huggingface_hub import hf_hub_download
except ImportError:
    raise SystemExit("huggingface_hub not installed; run cloud_nexys_toolchain_install.sh (nix build)")

kwargs = dict(repo_id=repo_id, filename=filename, repo_type="dataset", local_dir=os.path.dirname(dest))
if token:
    kwargs["token"] = token
path = hf_hub_download(**kwargs)
# hf_hub_download may nest under local_dir/repo_id/...
import shutil
from pathlib import Path

got = Path(path)
dest_p = Path(dest)
if got.resolve() != dest_p.resolve():
    dest_p.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(got, dest_p)
print("ok", dest_p)
PY
fi

command -v zstd >/dev/null || { sudo apt-get update -qq && sudo apt-get install -y -qq zstd; }
sudo mkdir -p /nix/store
echo "unpacking $TAR into / (requires sudo for /nix/store)"
sudo zstd -dc "$TAR" | sudo tar -C / -xf -

OPENXC7_FLAKE="git+https://github.com/openXC7/toolchain-nix?rev=$PIN_REV" \
  NIX_NO_SUDO=1 bash "$ROOT/fpga/install_openxc7.sh"
echo "HF toolchain restore ok"