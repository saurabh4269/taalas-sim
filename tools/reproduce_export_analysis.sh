#!/usr/bin/env bash
# Run table scorers and export self-checks from inside the extracted bundle only.
set -euo pipefail

_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$_SCRIPT_DIR/.." && pwd)"
cd "$ROOT"

export PYTHONPATH="${ROOT}"
export PYTHONHASHSEED=0
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1
export MKL_DYNAMIC=FALSE OMP_DYNAMIC=FALSE VECLIB_MAXIMUM_THREADS=1
export NUMEXPR_NUM_THREADS=1 BLIS_NUM_THREADS=1 OMP_MAX_ACTIVE_LEVELS=1
export OPENBLAS_CORETYPE="${OPENBLAS_CORETYPE:-Zen3}"
export NPY_DISABLE_CPU_FEATURES="${NPY_DISABLE_CPU_FEATURES:-AVX512F,AVX512CD,AVX512_SKX,AVX512_CLX,AVX512_CNL,AVX512_ICL,AVX512_SPR,AVX512_BF16,AVX512_VBMI,AVX512_VBMI2,AVX512_VNNI,AVX512_BITALG,AVX512_VPOPCNTDQ,AVX512_IFMA,AVX512_VP2INTERSECT}"

REQ=requirements.txt
if [[ ! -f "$REQ" && -f requirements-analysis.txt ]]; then
  cp requirements-analysis.txt "$REQ"
fi
if [[ ! -f "$REQ" ]]; then
  echo "missing $REQ in export bundle" >&2
  exit 1
fi

if [[ ! -x .venv/bin/python ]]; then
  python3 -m venv .venv
fi
PY="${ROOT}/.venv/bin/python"
"${ROOT}/.venv/bin/pip" install -r "$REQ"

echo "=== export bundle integrity (neutral verifier) ==="
"$PY" tools/verify_export_bundle.py "$ROOT"

echo "=== prospective v1 score ==="
PYTHONPATH="$ROOT" "$PY" eval/score_prospective_v1.py

echo "=== T32 freeze replay (export snapshot) ==="
"$PY" eval/track_c/verify_t32_freeze_replay_export.py

echo "analysis reproduction ok"