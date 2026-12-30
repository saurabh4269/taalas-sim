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

FIT_ANCHOR="${TAALAS_T32_FIT_ANCHOR:-ce734aa}"
SNAPSHOT_SUBDIR="anon_snapshots/t32_fit_anchor_${FIT_ANCHOR}"

bash "${ROOT}/tools/make_anon_mirror.sh" "$DEST"
bash "${ROOT}/tools/scrub_anon_mirror.sh" "$DEST"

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
  rm -rf "$snap/results/fpga_logs" "$snap/results/nexys_"* 2>/dev/null || true
  # Fit-anchor results bytes are hashed for T32 replay; do not mutate receipt JSON.
  bash "${ROOT}/tools/scrub_anon_mirror.sh" "$snap" skip-results
  python3 "${ROOT}/tools/scan_anon_leaks.py" "$snap" --allowlist "${ROOT}/tools/anon_scan_allowlist.txt" \
    --skip-results
else
  echo "warning: git anchor ${FIT_ANCHOR} missing; T32 export replay will not run" >&2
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