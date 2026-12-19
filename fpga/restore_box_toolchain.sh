#!/usr/bin/env bash
# Recreate the box FPGA toolchain after a box replace. Safe to re-run.
# See docs/box-toolchain-restore.md. Does not start the FPGA queue.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
WS=${TAALAS_WS:-/workspace/taalas-research}
SWAPFILE=${SWAPFILE:-$WS/swapfile}
YOSYS_LINK=${YOSYS_NIX:-$WS/yosys-nix}
VENV_FASM=${VENV_FASM:-$WS/venv-fasm}
PY312_LINK=${PY312_NIX:-$WS/python312-nix}
OPENXC7_FLAKE=${OPENXC7_FLAKE:-git+https://github.com/openXC7/toolchain-nix?rev=68a64b2137d6229599ae149f43c8dfa43235cd26}

log() { echo "restore: $*"; }

# 1. Re-enable the existing 8 GB swapfile. Never delete it.
if [ -f "$SWAPFILE" ]; then
  if ! /sbin/swapon --show | grep -q "$SWAPFILE"; then
    log "enabling swap $SWAPFILE"
    sudo /sbin/swapon "$SWAPFILE"
  else
    log "swap already active: $SWAPFILE"
  fi
else
  log "WARNING: no swapfile at $SWAPFILE (not creating one here)"
fi

# 2. Single-user Nix on /nix (root disk). systemd is typically offline.
if ! command -v nix >/dev/null 2>&1 && [ ! -x "$HOME/.nix-profile/bin/nix" ]; then
  if ! command -v xz >/dev/null 2>&1; then
    log "installing xz-utils (needed to unpack the Nix tarball)"
    sudo apt-get update -qq
    sudo apt-get install -y xz-utils
  fi
  log "installing single-user Nix  (needs sudo only to create /nix)"
  curl -fsSL https://nixos.org/nix/install -o /tmp/nix-install.sh
  printf 'y\n' | sh /tmp/nix-install.sh --no-daemon
fi
# shellcheck disable=SC1091
[ -e "$HOME/.nix-profile/etc/profile.d/nix.sh" ] && . "$HOME/.nix-profile/etc/profile.d/nix.sh"
export PATH="$HOME/.nix-profile/bin:$PATH"
command -v nix >/dev/null
export NIX_NO_SUDO=1

# Token stays in NIX_CONFIG, never on argv.
if command -v gh >/dev/null 2>&1; then
  TOKEN=$(gh auth token 2>/dev/null || true)
else
  TOKEN=${GITHUB_TOKEN:-}
fi
export NIX_CONFIG="experimental-features = nix-command flakes"
if [ -n "${TOKEN:-}" ]; then
  export NIX_CONFIG="access-tokens = github.com=${TOKEN}
experimental-features = nix-command flakes"
fi

# 3. openXC7 (nextpnr-xilinx, artix7 chipdb, prjxray, fasm)
log "installing openXC7 from $OPENXC7_FLAKE"
OPENXC7_FLAKE="$OPENXC7_FLAKE" NIX_NO_SUDO=1 bash "$ROOT/fpga/install_openxc7.sh"

# 4. Yosys with read_slang (nixpkgs current; the flake's 24.11 pin may be too old)
log "building Yosys gc-root at $YOSYS_LINK"
rm -f "$YOSYS_LINK"
nix build --out-link "$YOSYS_LINK" nixpkgs#yosys
if [ ! -x "$YOSYS_LINK/bin/yosys" ]; then
  echo "restore: $YOSYS_LINK/bin/yosys missing" >&2
  exit 1
fi
if ! "$YOSYS_LINK/bin/yosys" -q -p "help read_slang" >/dev/null 2>&1; then
  echo "restore: Yosys at $YOSYS_LINK has no read_slang" >&2
  exit 1
fi
log "Yosys OK: $("$YOSYS_LINK/bin/yosys" -V 2>&1 | head -1)"

# 5. Python 3.12 venv for fasm2frames. Do not export this venv onto PYTHONPATH.
log "building python3.12 gc-root at $PY312_LINK"
rm -f "$PY312_LINK"
nix build --out-link "$PY312_LINK" nixpkgs#python312
if [ ! -d "$VENV_FASM" ] || [ ! -x "$VENV_FASM/bin/python" ]; then
  rm -rf "$VENV_FASM"
  "$PY312_LINK/bin/python3" -m venv "$VENV_FASM"
fi
# A venv copied back after a box replace can be missing packages or hold
# zero-byte files (13 Dec 2026: fasm was gone and pip itself failed to
# import). pip cannot repair itself, so rebuild such a venv from scratch.
# "pip --version" can pass while "pip install" fails on a missing submodule,
# so probe the install command itself.
if ! "$VENV_FASM/bin/python" -m pip install --help >/dev/null 2>&1; then
  log "venv-fasm at $VENV_FASM has a broken pip; recreating it"
  rm -rf "$VENV_FASM"
  "$PY312_LINK/bin/python3" -m venv "$VENV_FASM"
fi
"$VENV_FASM/bin/pip" install -U pip wheel
"$VENV_FASM/bin/pip" install cython pyyaml simplejson intervaltree fasm
# The wrap script in the repo execs this venv. Do not 'export PYTHONPATH=...'.
if ! "$VENV_FASM/bin/python" -c "import fasm, yaml, cython, simplejson, intervaltree"; then
  echo "restore: venv-fasm imports failed" >&2
  exit 1
fi
log "venv-fasm OK at $VENV_FASM (keep it off the global PYTHONPATH)"

# 6. Confirm the SBG484 chipdb exists (queue overrides CHIPDB).
# shellcheck disable=SC1091
set +u
source "$ROOT/env/openxc7.sh"
set -u
if [ -z "${ARTIX7_CHIPDB:-}" ] || [ ! -e "$ARTIX7_CHIPDB/xc7a200tsbg484.bin" ]; then
  echo "restore: missing $ARTIX7_CHIPDB/xc7a200tsbg484.bin" >&2
  exit 1
fi
command -v nextpnr-xilinx >/dev/null
log "nextpnr-xilinx=$(command -v nextpnr-xilinx)"
log "chipdb FBG676 default in env/openxc7.sh; queue must use $ARTIX7_CHIPDB/xc7a200tsbg484.bin"
log "toolchain restore complete. Start the queue with fpga/box_queue/run_reset_queue.sh (one 200T job at a time)."
