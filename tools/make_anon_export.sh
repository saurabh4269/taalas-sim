#!/usr/bin/env bash
# FCCM double-blind export (maintainer repo only): allowlist, scrub, reseal, tarball, external scan.
# Usage: tools/make_anon_export.sh [DEST_DIR] [--tarball PATH]
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="${1:-${ROOT}/../fccm-anon-bundle}"
TARBALL=""
if [[ "${2:-}" == "--tarball" ]]; then
  TARBALL="${3:?missing tarball path}"
elif [[ "${1:-}" == "--tarball" ]]; then
  TARBALL="${2:?missing tarball path}"
  DEST="${ROOT}/../fccm-anon-bundle"
fi
if [[ -z "$TARBALL" ]]; then
  TARBALL="$(dirname "$DEST")/$(basename "$DEST").tar.gz"
fi

FIT_ANCHOR="${MASK_T32_FIT_ANCHOR:-${TAALAS_T32_FIT_ANCHOR:-ce734aa}}"
SNAPSHOT_SUBDIR="anon_snapshots/t32_fit_anchor_${FIT_ANCHOR}"
HASH_MAP="${ROOT}/tools/anon_fit_anchor_hash_map.json"

bash "${ROOT}/tools/make_anon_mirror.sh" "$DEST"

if git -C "$ROOT" rev-parse --verify "${FIT_ANCHOR}^{commit}" >/dev/null 2>&1; then
  snap="${DEST}/${SNAPSHOT_SUBDIR}"
  mkdir -p "$snap"
  git -C "$ROOT" archive "${FIT_ANCHOR}" eval results fpga \
    2>/dev/null | tar -x -C "$snap"
  find "$snap/fpga" -type f ! -name '*.py' -delete 2>/dev/null || true
  find "$snap/fpga" -type d -empty -delete 2>/dev/null || true
  if [[ -f "$ROOT/sealed/t32_clean_v1.json" ]]; then
    mkdir -p "$snap/sealed"
    cp -f "$ROOT/sealed/t32_clean_v1.json" "$snap/sealed/"
  fi
  bash "${ROOT}/tools/prune_export_results.sh" "$snap/results"
  python3 "${ROOT}/tools/patch_fit_anchor_schema_aliases.py" "$snap"
  python3 "${ROOT}/tools/scrub_snapshot_python.py" "$snap"
else
  echo "warning: git anchor ${FIT_ANCHOR} missing; T32 export replay will not run" >&2
fi

ANON_SKIP_LEAK_SCAN=1 bash "${ROOT}/tools/scrub_anon_mirror.sh" "$DEST"
python3 "${ROOT}/tools/anon_reseal_hash_pinned.py" "$DEST"
# Analysis requirements must stay valid after scrub.
cp -f "${ROOT}/requirements-analysis.txt" "$DEST/requirements.txt"

if [[ -d "${DEST}/${SNAPSHOT_SUBDIR}/results" ]] && git -C "$ROOT" rev-parse --verify "${FIT_ANCHOR}^{commit}" >/dev/null 2>&1; then
  PARITY_VENV="$(mktemp -d "${TMPDIR:-/tmp}/anon-parity-venv.XXXXXX")"
  python3 -m venv "$PARITY_VENV"
  "${PARITY_VENV}/bin/pip" install -q -r "${ROOT}/requirements-analysis.txt"
  export PYTHONHASHSEED="${PYTHONHASHSEED:-0}"
  export OMP_NUM_THREADS="${OMP_NUM_THREADS:-1}"
  export OPENBLAS_NUM_THREADS="${OPENBLAS_NUM_THREADS:-1}"
  export MKL_NUM_THREADS="${MKL_NUM_THREADS:-1}"
  export OPENBLAS_CORETYPE="${OPENBLAS_CORETYPE:-Zen3}"
  export NPY_DISABLE_CPU_FEATURES="${NPY_DISABLE_CPU_FEATURES:-AVX512F,AVX512CD,AVX512_SKX,AVX512_CLX,AVX512_CNL,AVX512_ICL,AVX512_SPR,AVX512_BF16,AVX512_VBMI,AVX512_VBMI2,AVX512_VNNI,AVX512_BITALG,AVX512_VPOPCNTDQ,AVX512_IFMA,AVX512_VP2INTERSECT}"
  parity_json="$("${PARITY_VENV}/bin/python" "${ROOT}/tools/check_export_t32_reseal_parity.py" "$DEST" --git-cwd "$ROOT")"
  "${PARITY_VENV}/bin/python" -c "
import json, sys
from pathlib import Path
export = Path(sys.argv[1])
parity = json.loads(sys.argv[2])
mp = export / 'anon' / 'RESEAL_MAPPING.json'
doc = json.loads(mp.read_text())
doc.update(parity)
mp.write_text(json.dumps(doc, indent=2) + '\n')
" "$DEST" "$parity_json"
  rm -rf "$PARITY_VENV"
fi

python3 "${ROOT}/tools/verify_anon_reseal.py" "$ROOT" "$DEST"

if [[ -d "${DEST}/${SNAPSHOT_SUBDIR}/results" ]] && [[ -f "$HASH_MAP" ]]; then
  reseal_map="${DEST}/anon/RESEAL_MAPPING.json"
  if [[ -f "$reseal_map" ]]; then
    export_hash="$(python3 -c "import json; print(json.load(open('$reseal_map'))['calibration_pool_bytes_sha256_export'])")"
  else
    pool_json="$(python3 "${ROOT}/tools/compute_fit_anchor_pool_hash.py" "${DEST}/${SNAPSHOT_SUBDIR}")"
    export_hash="$(echo "$pool_json" | python3 -c "import json,sys; print(json.load(sys.stdin)['calibration_pool_bytes_sha256'])")"
  fi
  expected="$(python3 -c "import json; print(json.load(open('$HASH_MAP'))['calibration_pool_bytes_sha256_export'])")"
  if [[ "$export_hash" != "$expected" ]]; then
    echo "fit-anchor export pool hash mismatch: got ${export_hash:0:16}… expected ${expected:0:16}…" >&2
    echo "update tools/anon_fit_anchor_hash_map.json from a fresh export if scrub rules changed" >&2
    exit 1
  fi
fi

mkdir -p "$DEST/paper/track_c/generated"

cat >"$DEST/README_ANON_EXPORT.txt" <<'EOF'
FCCM anonymised analysis reproduction bundle (no git history).

This artifact reproduces table scorers and integrity checks from the extracted tree only.
It does not include mask-ROM RTL, place-and-route, or full hardware implementation closure.

  bash tools/reproduce_export_analysis.sh

Optional PDF rebuild (needs TeX):

  bash tools/reproduce_export_paper.sh

Do not publish this bundle to a public repository.
EOF

python3 "${ROOT}/tools/sanitize_export_submission.py" "$DEST"
python3 "${ROOT}/tools/scan_anon_export_strict.py" "$DEST"

parent="$(dirname "$DEST")"
mkdir -p "$parent"
rm -f "$TARBALL"
tar -C "$parent" -czf "$TARBALL" "$(basename "$DEST")"
python3 "${ROOT}/tools/scan_submitted_export_tarball.py" "$TARBALL"

du -sh "$DEST" "$TARBALL"
printf 'Anonymised export ready: %s (%s)\n' "$DEST" "$TARBALL"