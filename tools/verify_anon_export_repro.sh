#!/usr/bin/env bash
# Run inside an anonymised export tree (or pass DEST as argv[1]).
set -euo pipefail

DEST="${1:-$(cd "$(dirname "$0")/.." && pwd)}"
cd "$DEST"

export PYTHONPATH="${DEST}"
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1
export MKL_DYNAMIC=FALSE OMP_DYNAMIC=FALSE VECLIB_MAXIMUM_THREADS=1
export NUMEXPR_NUM_THREADS=1 BLIS_NUM_THREADS=1 OMP_MAX_ACTIVE_LEVELS=1

PY="${ANON_REPRO_PYTHON:-}"
if [[ -z "$PY" ]]; then
  if [[ -x .venv/bin/python ]]; then
    PY="${DEST}/.venv/bin/python"
  elif command -v python3 >/dev/null 2>&1; then
    PY="$(command -v python3)"
    "$PY" -m pip install -q --user -r requirements.txt 2>/dev/null || true
  else
    echo "python3 not found" >&2
    exit 1
  fi
fi

echo "=== leak scan (post-scrub) ==="
"$PY" tools/scan_anon_leaks.py "$DEST" --allowlist tools/anon_scan_allowlist.txt

echo "=== make prospective-v1-score ==="
if make -C "$DEST" prospective-v1-score 2>/dev/null; then
  :
else
  PYTHONPATH="$DEST" "$PY" eval/score_prospective_v1.py
fi

echo "=== T32 freeze replay (export snapshot) ==="
"$PY" eval/track_c/verify_t32_freeze_replay_export.py

echo "anon export reproduction ok"