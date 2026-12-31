#!/usr/bin/env bash
# Fresh-clone prep for fpga/cloud_nexys_full_flow.sh: venv + compile bundle + wmat digest gate.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"

BUNDLE_MARKER="$ROOT/runs/tiny/bundle/b0_q/r0_c0.wmat"
PINNED_WMAT_SHA256="83fe78f07fc4f5a32d93094580d0002a8ccd17a4697bc48f770f925e1810beaa"
ANKHDJET_PIN="b9e364327afff441051560daf61434af6e3d95b2"
CKPT="$ROOT/model/checkpoint/model.safetensors"

fail() { echo "cloud_nexys_prepare: $*" >&2; exit 1; }

ensure_venv() {
  rm -rf "$ROOT/.venv"
  if python3 -m venv "$ROOT/.venv"; then
    return 0
  fi
  echo "cloud_nexys_prepare: python3 -m venv failed; installing python3-venv (sudo -n apt)" >&2
  py_mm=$(python3 -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')
  if ! sudo -n apt-get update -qq; then
    fail "sudo -n apt-get update failed (install python3-venv or grant passwordless apt on the VM)"
  fi
  if ! sudo -n DEBIAN_FRONTEND=noninteractive apt-get install -y -qq \
    "python${py_mm}-venv" python3-venv; then
    fail "apt install python3-venv failed after venv error"
  fi
  rm -rf "$ROOT/.venv"
  if ! python3 -m venv "$ROOT/.venv"; then
    fail "python3 -m venv still failed after apt install python3-venv"
  fi
}

if [ ! -f "$CKPT" ]; then
  fail "missing $CKPT (checkpoint must be in git; never train a substitute)"
fi

pick_python() {
  if [ -n "${PYTHON:-}" ] && "$PYTHON" -c "import numpy, safetensors, ankhdjet" 2>/dev/null; then
    return 0
  fi
  for cand in "$ROOT/.venv/bin/python" python3; do
    if [ -x "$cand" ] && "$cand" -c "import numpy, safetensors, ankhdjet" 2>/dev/null; then
      PYTHON=$cand
      export PYTHON
      return 0
    fi
  done
  return 1
}

if ! pick_python; then
  echo "cloud_nexys_prepare: creating .venv and installing requirements.txt"
  ensure_venv
  "$ROOT/.venv/bin/pip" install -q -U pip
  "$ROOT/.venv/bin/pip" install -q -r "$ROOT/requirements.txt"
  PYTHON=$ROOT/.venv/bin/python
  export PYTHON
fi

echo "cloud_nexys_prepare: PYTHON=$PYTHON"
"$PYTHON" -c "
import importlib.metadata as m
pin = '${ANKHDJET_PIN}'
got = m.version('ankhdjet')
print(f'ankhdjet {got} (pip pin {pin[:12]}…)')
"

if [ ! -f "$BUNDLE_MARKER" ]; then
  echo "cloud_nexys_prepare: bundle missing; running compile/compile_tiny.py"
  "$PYTHON" "$ROOT/compile/compile_tiny.py"
else
  echo "cloud_nexys_prepare: bundle present ($BUNDLE_MARKER)"
fi

"$PYTHON" - "$ROOT" "$PINNED_WMAT_SHA256" <<'PY'
import hashlib
import sys
from pathlib import Path

root = Path(sys.argv[1])
want_wmat = sys.argv[2]
wmat = root / "runs/tiny/bundle/b0_down/r0_c0.wmat"
if not wmat.is_file():
    raise SystemExit(f"missing {wmat} after compile")
got = hashlib.sha256(wmat.read_bytes()).hexdigest()
if got != want_wmat:
    raise SystemExit(
        f"representative wmat digest mismatch\n  got:  {got}\n  want: {want_wmat}"
    )
print(f"ok representative_wmat sha256 {got[:12]}…")
PY

echo "cloud_nexys_prepare: ok"