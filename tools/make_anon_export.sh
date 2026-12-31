#!/usr/bin/env bash
# FCCM double-blind export: allowlisted tree, no git history, scrub + leak scan + optional tarball.
# Usage: tools/make_anon_export.sh [DEST_DIR] [--tarball PATH]
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="${1:-${ROOT}/../taalas-sim-anon-export}"
TARBALL=""
if [[ "${2:-}" == "--tarball" ]]; then
  TARBALL="${3:?missing tarball path}"
fi

FIT_ANCHOR="${MASK_T32_FIT_ANCHOR:-${TAALAS_T32_FIT_ANCHOR:-ce734aa}}"
SNAPSHOT_SUBDIR="anon_snapshots/t32_fit_anchor_${FIT_ANCHOR}"
HASH_MAP="${ROOT}/tools/anon_fit_anchor_hash_map.json"

bash "${ROOT}/tools/make_anon_mirror.sh" "$DEST"

# Fit-anchor snapshot for T32 freeze replay without git (export-only verifier).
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
else
  echo "warning: git anchor ${FIT_ANCHOR} missing; T32 export replay will not run" >&2
fi

# One scrub over non-hash-pinned text, then re-seal pinned receipts + manifest pins.
ANON_SKIP_LEAK_SCAN=1 bash "${ROOT}/tools/scrub_anon_mirror.sh" "$DEST"
python3 "${ROOT}/tools/anon_reseal_hash_pinned.py" "$DEST"

python3 "${ROOT}/tools/scan_anon_export_strict.py" "$DEST"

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
Anonymised FCCM review export (no git history).

Reproduce table scorers from this tree only:
  python3 -m venv .venv && .venv/bin/pip install -r requirements.txt
  PYTHONPATH=. make prospective-v1-score
  OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1 \
    PYTHONPATH=. python3 eval/track_c/verify_t32_freeze_replay_export.py

Or: bash tools/verify_anon_export_repro.sh

Do not publish this bundle to a public repository; use an approved anonymous review mirror.
EOF

if [[ -n "$TARBALL" ]]; then
  parent="$(dirname "$TARBALL")"
  mkdir -p "$parent"
  tar -C "$(dirname "$DEST")" -czf "$TARBALL" "$(basename "$DEST")"
  du -sh "$DEST" "$TARBALL"
else
  du -sh "$DEST"
fi

printf 'Anonymised export ready: %s\n' "$DEST"