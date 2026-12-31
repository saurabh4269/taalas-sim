#!/usr/bin/env bash
# Run inside an anonymised export tree (or pass DEST as argv[1]).
set -euo pipefail

_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
_REPO_ROOT="$(cd "$_SCRIPT_DIR/.." && pwd)"
DEST="${1:-$_REPO_ROOT}"
ORIGINAL="${ANON_ORIGINAL_ROOT:-$_REPO_ROOT}"

cd "$DEST"

export PYTHONPATH="${DEST}"
export PYTHONHASHSEED=0
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1
export MKL_DYNAMIC=FALSE OMP_DYNAMIC=FALSE VECLIB_MAXIMUM_THREADS=1
export NUMEXPR_NUM_THREADS=1 BLIS_NUM_THREADS=1 OMP_MAX_ACTIVE_LEVELS=1
export OPENBLAS_CORETYPE="${OPENBLAS_CORETYPE:-Zen3}"
export NPY_DISABLE_CPU_FEATURES="${NPY_DISABLE_CPU_FEATURES:-AVX512F,AVX512CD,AVX512_SKX,AVX512_CLX,AVX512_CNL,AVX512_ICL,AVX512_SPR,AVX512_BF16,AVX512_VBMI,AVX512_VBMI2,AVX512_VNNI,AVX512_BITALG,AVX512_VPOPCNTDQ,AVX512_IFMA,AVX512_VP2INTERSECT}"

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

echo "=== strict export identity scan ==="
"$PY" "${ORIGINAL}/tools/scan_anon_export_strict.py" "$DEST"

echo "=== leak scan (non-pinned scrub paths) ==="
"$PY" tools/scan_anon_leaks.py "$DEST" --allowlist tools/anon_scan_allowlist.txt

echo "=== reseal mapping verifier ==="
"$PY" "${ORIGINAL}/tools/verify_anon_reseal.py" "$ORIGINAL" "$DEST"

echo "=== make prospective-v1-score ==="
if make -C "$DEST" prospective-v1-score 2>/dev/null; then
  :
else
  PYTHONPATH="$DEST" "$PY" eval/score_prospective_v1.py
fi

echo "=== T32 freeze replay (export snapshot) ==="
"$PY" eval/track_c/verify_t32_freeze_replay_export.py

echo "anon export reproduction ok"